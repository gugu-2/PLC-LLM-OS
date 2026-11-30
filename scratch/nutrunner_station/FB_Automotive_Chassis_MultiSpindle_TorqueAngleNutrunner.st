FUNCTION_BLOCK FB_Automotive_Chassis_MultiSpindle_TorqueAngleNutrunner
(* ============================================================================ *)
(* FUNCTION BLOCK : FB_Automotive_Chassis_MultiSpindle_TorqueAngleNutrunner     *)
(* DOMAIN         : Automotive & Commercial Vehicles — Subframe Chassis Assembly*)
(* ASSET          : 8-Spindle Synchronous 400 Nm DC Electric Servo Nutrunners   *)
(* STANDARDS      : IEC 61131-3, ISA-TR88.00.02 (PackML), ANSI/ISA-18.2,        *)
(*                  ISO 13849-1 Cat 4 PL e, VDI/VDE 2862 Class A Fastening      *)
(* DESCRIPTION    : Cyber-physical multi-spindle fastening controller with      *)
(*                  2oo3 TMR sensor voting, 8x8 discrete state-space & bolt     *)
(*                  clamp-load/stick-slip observer, N=8 unrolled receding-      *)
(*                  horizon MPC torque-balance optimizer, 17-state PackML FSM,  *)
(*                  automated vision socket engagement & cross-thread guard,    *)
(*                  ISA-18.2 alarm matrix, Cat 4 PL e SIF, and 50-chassis SPC   *)
(* ============================================================================ *)

VAR_INPUT
    (* --- Scan & Execution Timing --- *)
    rScanTime_ms                  : REAL := 2.0;        (* Deterministic PLC task cycle time [ms] *)
    bEnableStation                : BOOL := FALSE;      (* Master station software enable command [bool] *)
    bSimulationMode               : BOOL := FALSE;      (* Virtual commissioning plant-model bypass flag [bool] *)

    (* --- PackML Operator & MES Supervisory Commands --- *)
    bCmdStart                     : BOOL := FALSE;      (* PackML Start cycle command [bool] *)
    bCmdStop                      : BOOL := FALSE;      (* PackML Controlled Stop command [bool] *)
    bCmdHold                      : BOOL := FALSE;      (* PackML Hold production command [bool] *)
    bCmdUnhold                    : BOOL := FALSE;      (* PackML Unhold resume command [bool] *)
    bCmdSuspend                   : BOOL := FALSE;      (* PackML External starve/block Suspend command [bool] *)
    bCmdUnsuspend                 : BOOL := FALSE;      (* PackML Unsuspend resume command [bool] *)
    bCmdReset                     : BOOL := FALSE;      (* PackML Reset from Stopped/Complete/Aborted [bool] *)
    bCmdAbort                     : BOOL := FALSE;      (* PackML Immediate Abort command [bool] *)
    bCmdClear                     : BOOL := FALSE;      (* PackML Clear Aborted state command [bool] *)
    bAckAllAlarms                 : BOOL := FALSE;      (* ISA-18.2 global operator alarm acknowledge [bool] *)
    bManualResetSafety            : BOOL := FALSE;      (* Cat 4 PL e rising-edge safety relay reset [bool] *)

    (* --- Subframe Chassis Identification & Fixture Interlocks --- *)
    bChassisInPosition            : BOOL := FALSE;      (* Subframe AGV/skid datum pin lock confirmed [bool] *)
    bPartPresentLeftRail          : BOOL := FALSE;      (* Inductive proximity left subframe rail [bool] *)
    bPartPresentRightRail         : BOOL := FALSE;      (* Inductive proximity right subframe rail [bool] *)
    bFixtureClampedFeedback       : BOOL := FALSE;      (* Hydraulic swing-clamp closed limit switch [bool] *)
    bFixtureUnclampedFeedback     : BOOL := FALSE;      (* Hydraulic swing-clamp open limit switch [bool] *)
    bSpindleHeadLowered           : BOOL := FALSE;      (* Linear servo Z-slide at fastening datum [bool] *)
    bSpindleHeadRetracted         : BOOL := FALSE;      (* Linear servo Z-slide at upper park [bool] *)
    rZSlidePosition_mm            : REAL := 0.0;        (* Multi-spindle head Z-axis linear encoder [mm] *)
    rZSlideForce_kN               : REAL := 0.0;        (* Axial spindle head engagement thrust [kN] *)
    udiChassisVINHash             : UDINT := 0;         (* 32-bit MES chassis VIN traceability hash [id] *)
    iRecipeVariantID              : INT := 1;           (* Chassis powertrain variant recipe selector [id] *)

    (* --- Tightening Recipe Targets & Multi-Stage Process Parameters --- *)
    rTargetTorque_Nm              : REAL := 320.0;      (* Nominal final joint tightening torque [Nm] *)
    rTorqueTolPlus_Nm             : REAL := 16.0;       (* Upper final torque tolerance (+5%) [Nm] *)
    rTorqueTolMinus_Nm            : REAL := 16.0;       (* Lower final torque tolerance (-5%) [Nm] *)
    rSnugTorque_Nm                : REAL := 95.0;       (* Snug-threshold alignment torque [Nm] *)
    rTargetAngleAfterSnug_deg     : REAL := 135.0;      (* Plastic/yield target turn angle post-snug [deg] *)
    rAngleTolPlus_deg             : REAL := 18.0;       (* Upper turn angle tolerance window [deg] *)
    rAngleTolMinus_deg            : REAL := 15.0;       (* Lower turn angle tolerance window [deg] *)
    rRundownSpeed_rpm             : REAL := 380.0;      (* High-speed free-rundown spindle speed [rpm] *)
    rFinalTightenSpeed_rpm        : REAL := 35.0;       (* Final torque/angle precision ramp speed [rpm] *)
    rTargetClampLoad_kN           : REAL := 112.0;      (* Target axial bolt preload clamp force [kN] *)
    rMaxCycleTime_ms              : REAL := 14500.0;    (* Station takt time watchdog ceiling [ms] *)

    (* --- 2oo3 TMR Triad 1: Hydraulic Fixture Clamping Pressure [bar] --- *)
    rClampPress_ChA_bar           : REAL := 165.0;      (* Hydraulic clamp manifold pressure sensor A [bar] *)
    rClampPress_ChB_bar           : REAL := 165.0;      (* Hydraulic clamp manifold pressure sensor B [bar] *)
    rClampPress_ChC_bar           : REAL := 165.0;      (* Hydraulic clamp manifold pressure sensor C [bar] *)

    (* --- 2oo3 TMR Triad 2: Spindle Gearbox & Drive Cooling Temperature [deg C] --- *)
    rSpindleTemp_ChA_degC         : REAL := 38.0;       (* Multi-spindle manifold RTD transmitter A [deg C] *)
    rSpindleTemp_ChB_degC         : REAL := 38.0;       (* Multi-spindle manifold RTD transmitter B [deg C] *)
    rSpindleTemp_ChC_degC         : REAL := 38.0;       (* Multi-spindle manifold RTD transmitter C [deg C] *)

    (* --- 2oo3 TMR Triad 3: Common DC Servo Bus Load Utilization [%] --- *)
    rDCBusLoad_ChA_pct            : REAL := 42.0;       (* Common DC bus regenerative load monitor A [%] *)
    rDCBusLoad_ChB_pct            : REAL := 42.0;       (* Common DC bus regenerative load monitor B [%] *)
    rDCBusLoad_ChC_pct            : REAL := 42.0;       (* Common DC bus regenerative load monitor C [%] *)

    (* --- 2oo3 TMR Triad 4: Subframe Fixture Datum Seating Load Cell [kN] --- *)
    rDatumForce_ChA_kN            : REAL := 28.0;       (* Datum nest axial preload strain gauge A [kN] *)
    rDatumForce_ChB_kN            : REAL := 28.0;       (* Datum nest axial preload strain gauge B [kN] *)
    rDatumForce_ChC_kN            : REAL := 28.0;       (* Datum nest axial preload strain gauge C [kN] *)

    (* --- Per-Spindle (1..8) Redundant Torque, Angle, Current, Vibration & Vision Inputs --- *)
    (* Spindle 1 Sensors & Vision Engagement *)
    rSp1_TorquePri_Nm          : REAL := 0.0;        (* Sp1 primary strain-gauge reaction torque [Nm] *)
    rSp1_TorqueSec_Nm          : REAL := 0.0;        (* Sp1 redundant check transducer torque [Nm] *)
    rSp1_TorqueObsMotor_Nm     : REAL := 0.0;        (* Sp1 servo Iq current-derived torque [Nm] *)
    rSp1_AnglePri_deg          : REAL := 0.0;        (* Sp1 primary dual-speed resolver angle [deg] *)
    rSp1_AngleSec_deg          : REAL := 0.0;        (* Sp1 redundant optical encoder angle [deg] *)
    rSp1_AngleMotor_deg        : REAL := 0.0;        (* Sp1 gearbox-scaled motor resolver angle [deg] *)
    rSp1_Speed_rpm             : REAL := 0.0;        (* Sp1 instantaneous spindle speed [rpm] *)
    rSp1_MotorTemp_degC        : REAL := 40.0;       (* Sp1 stator winding Pt1000 temperature [deg C] *)
    rSp1_SocketDepth_mm        : REAL := 0.0;        (* Sp1 spring-loaded socket telescopic stroke [mm] *)
    rSp1_VisionConf_pct        : REAL := 99.0;       (* Sp1 3D structured-light socket align score [%] *)
    rSp1_VisionOffset_mm       : REAL := 0.1;        (* Sp1 radial bolt-head coaxial eccentricity [mm] *)
    bSp1_DriveReady            : BOOL := TRUE;       (* Sp1 servo drive power stage healthy [bool] *)
    bSp1_DriveFault            : BOOL := FALSE;      (* Sp1 servo drive hardware fault active [bool] *)
    (* Spindle 2 Sensors & Vision Engagement *)
    rSp2_TorquePri_Nm          : REAL := 0.0;        (* Sp2 primary strain-gauge reaction torque [Nm] *)
    rSp2_TorqueSec_Nm          : REAL := 0.0;        (* Sp2 redundant check transducer torque [Nm] *)
    rSp2_TorqueObsMotor_Nm     : REAL := 0.0;        (* Sp2 servo Iq current-derived torque [Nm] *)
    rSp2_AnglePri_deg          : REAL := 0.0;        (* Sp2 primary dual-speed resolver angle [deg] *)
    rSp2_AngleSec_deg          : REAL := 0.0;        (* Sp2 redundant optical encoder angle [deg] *)
    rSp2_AngleMotor_deg        : REAL := 0.0;        (* Sp2 gearbox-scaled motor resolver angle [deg] *)
    rSp2_Speed_rpm             : REAL := 0.0;        (* Sp2 instantaneous spindle speed [rpm] *)
    rSp2_MotorTemp_degC        : REAL := 40.0;       (* Sp2 stator winding Pt1000 temperature [deg C] *)
    rSp2_SocketDepth_mm        : REAL := 0.0;        (* Sp2 spring-loaded socket telescopic stroke [mm] *)
    rSp2_VisionConf_pct        : REAL := 99.0;       (* Sp2 3D structured-light socket align score [%] *)
    rSp2_VisionOffset_mm       : REAL := 0.1;        (* Sp2 radial bolt-head coaxial eccentricity [mm] *)
    bSp2_DriveReady            : BOOL := TRUE;       (* Sp2 servo drive power stage healthy [bool] *)
    bSp2_DriveFault            : BOOL := FALSE;      (* Sp2 servo drive hardware fault active [bool] *)
    (* Spindle 3 Sensors & Vision Engagement *)
    rSp3_TorquePri_Nm          : REAL := 0.0;        (* Sp3 primary strain-gauge reaction torque [Nm] *)
    rSp3_TorqueSec_Nm          : REAL := 0.0;        (* Sp3 redundant check transducer torque [Nm] *)
    rSp3_TorqueObsMotor_Nm     : REAL := 0.0;        (* Sp3 servo Iq current-derived torque [Nm] *)
    rSp3_AnglePri_deg          : REAL := 0.0;        (* Sp3 primary dual-speed resolver angle [deg] *)
    rSp3_AngleSec_deg          : REAL := 0.0;        (* Sp3 redundant optical encoder angle [deg] *)
    rSp3_AngleMotor_deg        : REAL := 0.0;        (* Sp3 gearbox-scaled motor resolver angle [deg] *)
    rSp3_Speed_rpm             : REAL := 0.0;        (* Sp3 instantaneous spindle speed [rpm] *)
    rSp3_MotorTemp_degC        : REAL := 40.0;       (* Sp3 stator winding Pt1000 temperature [deg C] *)
    rSp3_SocketDepth_mm        : REAL := 0.0;        (* Sp3 spring-loaded socket telescopic stroke [mm] *)
    rSp3_VisionConf_pct        : REAL := 99.0;       (* Sp3 3D structured-light socket align score [%] *)
    rSp3_VisionOffset_mm       : REAL := 0.1;        (* Sp3 radial bolt-head coaxial eccentricity [mm] *)
    bSp3_DriveReady            : BOOL := TRUE;       (* Sp3 servo drive power stage healthy [bool] *)
    bSp3_DriveFault            : BOOL := FALSE;      (* Sp3 servo drive hardware fault active [bool] *)
    (* Spindle 4 Sensors & Vision Engagement *)
    rSp4_TorquePri_Nm          : REAL := 0.0;        (* Sp4 primary strain-gauge reaction torque [Nm] *)
    rSp4_TorqueSec_Nm          : REAL := 0.0;        (* Sp4 redundant check transducer torque [Nm] *)
    rSp4_TorqueObsMotor_Nm     : REAL := 0.0;        (* Sp4 servo Iq current-derived torque [Nm] *)
    rSp4_AnglePri_deg          : REAL := 0.0;        (* Sp4 primary dual-speed resolver angle [deg] *)
    rSp4_AngleSec_deg          : REAL := 0.0;        (* Sp4 redundant optical encoder angle [deg] *)
    rSp4_AngleMotor_deg        : REAL := 0.0;        (* Sp4 gearbox-scaled motor resolver angle [deg] *)
    rSp4_Speed_rpm             : REAL := 0.0;        (* Sp4 instantaneous spindle speed [rpm] *)
    rSp4_MotorTemp_degC        : REAL := 40.0;       (* Sp4 stator winding Pt1000 temperature [deg C] *)
    rSp4_SocketDepth_mm        : REAL := 0.0;        (* Sp4 spring-loaded socket telescopic stroke [mm] *)
    rSp4_VisionConf_pct        : REAL := 99.0;       (* Sp4 3D structured-light socket align score [%] *)
    rSp4_VisionOffset_mm       : REAL := 0.1;        (* Sp4 radial bolt-head coaxial eccentricity [mm] *)
    bSp4_DriveReady            : BOOL := TRUE;       (* Sp4 servo drive power stage healthy [bool] *)
    bSp4_DriveFault            : BOOL := FALSE;      (* Sp4 servo drive hardware fault active [bool] *)
    (* Spindle 5 Sensors & Vision Engagement *)
    rSp5_TorquePri_Nm          : REAL := 0.0;        (* Sp5 primary strain-gauge reaction torque [Nm] *)
    rSp5_TorqueSec_Nm          : REAL := 0.0;        (* Sp5 redundant check transducer torque [Nm] *)
    rSp5_TorqueObsMotor_Nm     : REAL := 0.0;        (* Sp5 servo Iq current-derived torque [Nm] *)
    rSp5_AnglePri_deg          : REAL := 0.0;        (* Sp5 primary dual-speed resolver angle [deg] *)
    rSp5_AngleSec_deg          : REAL := 0.0;        (* Sp5 redundant optical encoder angle [deg] *)
    rSp5_AngleMotor_deg        : REAL := 0.0;        (* Sp5 gearbox-scaled motor resolver angle [deg] *)
    rSp5_Speed_rpm             : REAL := 0.0;        (* Sp5 instantaneous spindle speed [rpm] *)
    rSp5_MotorTemp_degC        : REAL := 40.0;       (* Sp5 stator winding Pt1000 temperature [deg C] *)
    rSp5_SocketDepth_mm        : REAL := 0.0;        (* Sp5 spring-loaded socket telescopic stroke [mm] *)
    rSp5_VisionConf_pct        : REAL := 99.0;       (* Sp5 3D structured-light socket align score [%] *)
    rSp5_VisionOffset_mm       : REAL := 0.1;        (* Sp5 radial bolt-head coaxial eccentricity [mm] *)
    bSp5_DriveReady            : BOOL := TRUE;       (* Sp5 servo drive power stage healthy [bool] *)
    bSp5_DriveFault            : BOOL := FALSE;      (* Sp5 servo drive hardware fault active [bool] *)
    (* Spindle 6 Sensors & Vision Engagement *)
    rSp6_TorquePri_Nm          : REAL := 0.0;        (* Sp6 primary strain-gauge reaction torque [Nm] *)
    rSp6_TorqueSec_Nm          : REAL := 0.0;        (* Sp6 redundant check transducer torque [Nm] *)
    rSp6_TorqueObsMotor_Nm     : REAL := 0.0;        (* Sp6 servo Iq current-derived torque [Nm] *)
    rSp6_AnglePri_deg          : REAL := 0.0;        (* Sp6 primary dual-speed resolver angle [deg] *)
    rSp6_AngleSec_deg          : REAL := 0.0;        (* Sp6 redundant optical encoder angle [deg] *)
    rSp6_AngleMotor_deg        : REAL := 0.0;        (* Sp6 gearbox-scaled motor resolver angle [deg] *)
    rSp6_Speed_rpm             : REAL := 0.0;        (* Sp6 instantaneous spindle speed [rpm] *)
    rSp6_MotorTemp_degC        : REAL := 40.0;       (* Sp6 stator winding Pt1000 temperature [deg C] *)
    rSp6_SocketDepth_mm        : REAL := 0.0;        (* Sp6 spring-loaded socket telescopic stroke [mm] *)
    rSp6_VisionConf_pct        : REAL := 99.0;       (* Sp6 3D structured-light socket align score [%] *)
    rSp6_VisionOffset_mm       : REAL := 0.1;        (* Sp6 radial bolt-head coaxial eccentricity [mm] *)
    bSp6_DriveReady            : BOOL := TRUE;       (* Sp6 servo drive power stage healthy [bool] *)
    bSp6_DriveFault            : BOOL := FALSE;      (* Sp6 servo drive hardware fault active [bool] *)
    (* Spindle 7 Sensors & Vision Engagement *)
    rSp7_TorquePri_Nm          : REAL := 0.0;        (* Sp7 primary strain-gauge reaction torque [Nm] *)
    rSp7_TorqueSec_Nm          : REAL := 0.0;        (* Sp7 redundant check transducer torque [Nm] *)
    rSp7_TorqueObsMotor_Nm     : REAL := 0.0;        (* Sp7 servo Iq current-derived torque [Nm] *)
    rSp7_AnglePri_deg          : REAL := 0.0;        (* Sp7 primary dual-speed resolver angle [deg] *)
    rSp7_AngleSec_deg          : REAL := 0.0;        (* Sp7 redundant optical encoder angle [deg] *)
    rSp7_AngleMotor_deg        : REAL := 0.0;        (* Sp7 gearbox-scaled motor resolver angle [deg] *)
    rSp7_Speed_rpm             : REAL := 0.0;        (* Sp7 instantaneous spindle speed [rpm] *)
    rSp7_MotorTemp_degC        : REAL := 40.0;       (* Sp7 stator winding Pt1000 temperature [deg C] *)
    rSp7_SocketDepth_mm        : REAL := 0.0;        (* Sp7 spring-loaded socket telescopic stroke [mm] *)
    rSp7_VisionConf_pct        : REAL := 99.0;       (* Sp7 3D structured-light socket align score [%] *)
    rSp7_VisionOffset_mm       : REAL := 0.1;        (* Sp7 radial bolt-head coaxial eccentricity [mm] *)
    bSp7_DriveReady            : BOOL := TRUE;       (* Sp7 servo drive power stage healthy [bool] *)
    bSp7_DriveFault            : BOOL := FALSE;      (* Sp7 servo drive hardware fault active [bool] *)
    (* Spindle 8 Sensors & Vision Engagement *)
    rSp8_TorquePri_Nm          : REAL := 0.0;        (* Sp8 primary strain-gauge reaction torque [Nm] *)
    rSp8_TorqueSec_Nm          : REAL := 0.0;        (* Sp8 redundant check transducer torque [Nm] *)
    rSp8_TorqueObsMotor_Nm     : REAL := 0.0;        (* Sp8 servo Iq current-derived torque [Nm] *)
    rSp8_AnglePri_deg          : REAL := 0.0;        (* Sp8 primary dual-speed resolver angle [deg] *)
    rSp8_AngleSec_deg          : REAL := 0.0;        (* Sp8 redundant optical encoder angle [deg] *)
    rSp8_AngleMotor_deg        : REAL := 0.0;        (* Sp8 gearbox-scaled motor resolver angle [deg] *)
    rSp8_Speed_rpm             : REAL := 0.0;        (* Sp8 instantaneous spindle speed [rpm] *)
    rSp8_MotorTemp_degC        : REAL := 40.0;       (* Sp8 stator winding Pt1000 temperature [deg C] *)
    rSp8_SocketDepth_mm        : REAL := 0.0;        (* Sp8 spring-loaded socket telescopic stroke [mm] *)
    rSp8_VisionConf_pct        : REAL := 99.0;       (* Sp8 3D structured-light socket align score [%] *)
    rSp8_VisionOffset_mm       : REAL := 0.1;        (* Sp8 radial bolt-head coaxial eccentricity [mm] *)
    bSp8_DriveReady            : BOOL := TRUE;       (* Sp8 servo drive power stage healthy [bool] *)
    bSp8_DriveFault            : BOOL := FALSE;      (* Sp8 servo drive hardware fault active [bool] *)

    (* --- ISO 13849-1 Category 4 PL e Dual-Channel Safety Inputs --- *)
    bSIF_EStop_ChA                : BOOL := TRUE;       (* Dual-channel E-Stop loop A (TRUE=Healthy) [bool] *)
    bSIF_EStop_ChB                : BOOL := TRUE;       (* Dual-channel E-Stop loop B (TRUE=Healthy) [bool] *)
    bSIF_LightCurtain_OSSD1       : BOOL := TRUE;       (* Front operator load light curtain OSSD1 [bool] *)
    bSIF_LightCurtain_OSSD2       : BOOL := TRUE;       (* Front operator load light curtain OSSD2 [bool] *)
    bSIF_GateLock_ChA             : BOOL := TRUE;       (* Maintenance perimeter door interlock Ch A [bool] *)
    bSIF_GateLock_ChB             : BOOL := TRUE;       (* Maintenance perimeter door interlock Ch B [bool] *)
    bSIF_TwoHandRun_ChA           : BOOL := TRUE;       (* Operator cycle-initiation / safe-enable Ch A [bool] *)
    bSIF_TwoHandRun_ChB           : BOOL := TRUE;       (* Operator cycle-initiation / safe-enable Ch B [bool] *)
    bSIF_EDM_ContactorFbk         : BOOL := TRUE;       (* External Device Monitoring NC mirror contact [bool] *)
    bSIF_STO_Confirmed_ChA        : BOOL := FALSE;      (* Safe Torque Off drive status feedback Ch A [bool] *)
    bSIF_STO_Confirmed_ChB        : BOOL := FALSE;      (* Safe Torque Off drive status feedback Ch B [bool] *)
END_VAR

VAR_OUTPUT
    (* --- PackML State & Execution Outputs --- *)
    iPackML_State                 : INT := 2;           (* Current ISA-TR88 PackML state ID [enum] *)
    iStationSubStep               : INT := 0;           (* Deterministic fastening sequence step [enum] *)
    bStationReady                 : BOOL := FALSE;      (* Station Idle & primed for chassis cycle [bool] *)
    bCycleActive                  : BOOL := FALSE;      (* Fastening sequence currently executing [bool] *)
    bCyclePassOK                  : BOOL := FALSE;      (* All 8 spindles passed VDI/VDE 2862 Class A [bool] *)
    bCycleFailNOK                 : BOOL := FALSE;      (* One or more joints failed fastening audit [bool] *)
    rActualCycleTime_ms           : REAL := 0.0;        (* Measured chassis fastening cycle time [ms] *)
    udiCompletedChassisCount      : UDINT := 0;         (* Cumulative subframe assemblies processed [cnt] *)

    (* --- Physical Station & Fixture Actuator Commands --- *)
    bCmdFixtureClamp              : BOOL := FALSE;      (* Command hydraulic subframe clamp valve [bool] *)
    bCmdFixtureUnclamp            : BOOL := FALSE;      (* Command hydraulic subframe unclamp valve [bool] *)
    rCmdZSlidePos_mm              : REAL := 0.0;        (* Multi-spindle Z-head position setpoint [mm] *)
    rCmdZSlideSpeed_mm_s          : REAL := 0.0;        (* Multi-spindle Z-head velocity setpoint [mm/s] *)
    rCmdClampPress_bar            : REAL := 165.0;      (* Proportional hydraulic clamp pressure command [bar] *)

    (* --- Per-Spindle (1..8) Servo Commands & Final Joint Metrics --- *)
    rCmdSp1_TorqueLimit_Nm       : REAL := 0.0;        (* Sp1 MPC-computed torque limit command [Nm] *)
    rCmdSp1_Speed_rpm            : REAL := 0.0;        (* Sp1 velocity reference command [rpm] *)
    bCmdSp1_DriveEnable          : BOOL := FALSE;      (* Sp1 servo drive run enable [bool] *)
    rOutSp1_FinalTorque_Nm       : REAL := 0.0;        (* Sp1 latched final peak torque [Nm] *)
    rOutSp1_FinalAngle_deg       : REAL := 0.0;        (* Sp1 latched post-snug turn angle [deg] *)
    rOutSp1_EstClampLoad_kN      : REAL := 0.0;        (* Sp1 observer-estimated bolt preload [kN] *)
    rOutSp1_SPC_Cpk              : REAL := 0.0;        (* Sp1 rolling 50-chassis Cpk capability [idx] *)
    bOutSp1_JointOK              : BOOL := FALSE;      (* Sp1 individual joint OK verdict [bool] *)
    bOutSp1_JointNOK             : BOOL := FALSE;      (* Sp1 individual joint NOK verdict [bool] *)
    rCmdSp2_TorqueLimit_Nm       : REAL := 0.0;        (* Sp2 MPC-computed torque limit command [Nm] *)
    rCmdSp2_Speed_rpm            : REAL := 0.0;        (* Sp2 velocity reference command [rpm] *)
    bCmdSp2_DriveEnable          : BOOL := FALSE;      (* Sp2 servo drive run enable [bool] *)
    rOutSp2_FinalTorque_Nm       : REAL := 0.0;        (* Sp2 latched final peak torque [Nm] *)
    rOutSp2_FinalAngle_deg       : REAL := 0.0;        (* Sp2 latched post-snug turn angle [deg] *)
    rOutSp2_EstClampLoad_kN      : REAL := 0.0;        (* Sp2 observer-estimated bolt preload [kN] *)
    rOutSp2_SPC_Cpk              : REAL := 0.0;        (* Sp2 rolling 50-chassis Cpk capability [idx] *)
    bOutSp2_JointOK              : BOOL := FALSE;      (* Sp2 individual joint OK verdict [bool] *)
    bOutSp2_JointNOK             : BOOL := FALSE;      (* Sp2 individual joint NOK verdict [bool] *)
    rCmdSp3_TorqueLimit_Nm       : REAL := 0.0;        (* Sp3 MPC-computed torque limit command [Nm] *)
    rCmdSp3_Speed_rpm            : REAL := 0.0;        (* Sp3 velocity reference command [rpm] *)
    bCmdSp3_DriveEnable          : BOOL := FALSE;      (* Sp3 servo drive run enable [bool] *)
    rOutSp3_FinalTorque_Nm       : REAL := 0.0;        (* Sp3 latched final peak torque [Nm] *)
    rOutSp3_FinalAngle_deg       : REAL := 0.0;        (* Sp3 latched post-snug turn angle [deg] *)
    rOutSp3_EstClampLoad_kN      : REAL := 0.0;        (* Sp3 observer-estimated bolt preload [kN] *)
    rOutSp3_SPC_Cpk              : REAL := 0.0;        (* Sp3 rolling 50-chassis Cpk capability [idx] *)
    bOutSp3_JointOK              : BOOL := FALSE;      (* Sp3 individual joint OK verdict [bool] *)
    bOutSp3_JointNOK             : BOOL := FALSE;      (* Sp3 individual joint NOK verdict [bool] *)
    rCmdSp4_TorqueLimit_Nm       : REAL := 0.0;        (* Sp4 MPC-computed torque limit command [Nm] *)
    rCmdSp4_Speed_rpm            : REAL := 0.0;        (* Sp4 velocity reference command [rpm] *)
    bCmdSp4_DriveEnable          : BOOL := FALSE;      (* Sp4 servo drive run enable [bool] *)
    rOutSp4_FinalTorque_Nm       : REAL := 0.0;        (* Sp4 latched final peak torque [Nm] *)
    rOutSp4_FinalAngle_deg       : REAL := 0.0;        (* Sp4 latched post-snug turn angle [deg] *)
    rOutSp4_EstClampLoad_kN      : REAL := 0.0;        (* Sp4 observer-estimated bolt preload [kN] *)
    rOutSp4_SPC_Cpk              : REAL := 0.0;        (* Sp4 rolling 50-chassis Cpk capability [idx] *)
    bOutSp4_JointOK              : BOOL := FALSE;      (* Sp4 individual joint OK verdict [bool] *)
    bOutSp4_JointNOK             : BOOL := FALSE;      (* Sp4 individual joint NOK verdict [bool] *)
    rCmdSp5_TorqueLimit_Nm       : REAL := 0.0;        (* Sp5 MPC-computed torque limit command [Nm] *)
    rCmdSp5_Speed_rpm            : REAL := 0.0;        (* Sp5 velocity reference command [rpm] *)
    bCmdSp5_DriveEnable          : BOOL := FALSE;      (* Sp5 servo drive run enable [bool] *)
    rOutSp5_FinalTorque_Nm       : REAL := 0.0;        (* Sp5 latched final peak torque [Nm] *)
    rOutSp5_FinalAngle_deg       : REAL := 0.0;        (* Sp5 latched post-snug turn angle [deg] *)
    rOutSp5_EstClampLoad_kN      : REAL := 0.0;        (* Sp5 observer-estimated bolt preload [kN] *)
    rOutSp5_SPC_Cpk              : REAL := 0.0;        (* Sp5 rolling 50-chassis Cpk capability [idx] *)
    bOutSp5_JointOK              : BOOL := FALSE;      (* Sp5 individual joint OK verdict [bool] *)
    bOutSp5_JointNOK             : BOOL := FALSE;      (* Sp5 individual joint NOK verdict [bool] *)
    rCmdSp6_TorqueLimit_Nm       : REAL := 0.0;        (* Sp6 MPC-computed torque limit command [Nm] *)
    rCmdSp6_Speed_rpm            : REAL := 0.0;        (* Sp6 velocity reference command [rpm] *)
    bCmdSp6_DriveEnable          : BOOL := FALSE;      (* Sp6 servo drive run enable [bool] *)
    rOutSp6_FinalTorque_Nm       : REAL := 0.0;        (* Sp6 latched final peak torque [Nm] *)
    rOutSp6_FinalAngle_deg       : REAL := 0.0;        (* Sp6 latched post-snug turn angle [deg] *)
    rOutSp6_EstClampLoad_kN      : REAL := 0.0;        (* Sp6 observer-estimated bolt preload [kN] *)
    rOutSp6_SPC_Cpk              : REAL := 0.0;        (* Sp6 rolling 50-chassis Cpk capability [idx] *)
    bOutSp6_JointOK              : BOOL := FALSE;      (* Sp6 individual joint OK verdict [bool] *)
    bOutSp6_JointNOK             : BOOL := FALSE;      (* Sp6 individual joint NOK verdict [bool] *)
    rCmdSp7_TorqueLimit_Nm       : REAL := 0.0;        (* Sp7 MPC-computed torque limit command [Nm] *)
    rCmdSp7_Speed_rpm            : REAL := 0.0;        (* Sp7 velocity reference command [rpm] *)
    bCmdSp7_DriveEnable          : BOOL := FALSE;      (* Sp7 servo drive run enable [bool] *)
    rOutSp7_FinalTorque_Nm       : REAL := 0.0;        (* Sp7 latched final peak torque [Nm] *)
    rOutSp7_FinalAngle_deg       : REAL := 0.0;        (* Sp7 latched post-snug turn angle [deg] *)
    rOutSp7_EstClampLoad_kN      : REAL := 0.0;        (* Sp7 observer-estimated bolt preload [kN] *)
    rOutSp7_SPC_Cpk              : REAL := 0.0;        (* Sp7 rolling 50-chassis Cpk capability [idx] *)
    bOutSp7_JointOK              : BOOL := FALSE;      (* Sp7 individual joint OK verdict [bool] *)
    bOutSp7_JointNOK             : BOOL := FALSE;      (* Sp7 individual joint NOK verdict [bool] *)
    rCmdSp8_TorqueLimit_Nm       : REAL := 0.0;        (* Sp8 MPC-computed torque limit command [Nm] *)
    rCmdSp8_Speed_rpm            : REAL := 0.0;        (* Sp8 velocity reference command [rpm] *)
    bCmdSp8_DriveEnable          : BOOL := FALSE;      (* Sp8 servo drive run enable [bool] *)
    rOutSp8_FinalTorque_Nm       : REAL := 0.0;        (* Sp8 latched final peak torque [Nm] *)
    rOutSp8_FinalAngle_deg       : REAL := 0.0;        (* Sp8 latched post-snug turn angle [deg] *)
    rOutSp8_EstClampLoad_kN      : REAL := 0.0;        (* Sp8 observer-estimated bolt preload [kN] *)
    rOutSp8_SPC_Cpk              : REAL := 0.0;        (* Sp8 rolling 50-chassis Cpk capability [idx] *)
    bOutSp8_JointOK              : BOOL := FALSE;      (* Sp8 individual joint OK verdict [bool] *)
    bOutSp8_JointNOK             : BOOL := FALSE;      (* Sp8 individual joint NOK verdict [bool] *)

    (* --- Safety, Alarm & 32-Bit Telemetry Registers --- *)
    bSafeStop_STO_Cmd             : BOOL := FALSE;      (* Cat 4 PL e dual-channel STO output (FALSE=Trip) [bool] *)
    bSafeStop_SS1_Cmd             : BOOL := FALSE;      (* Cat 4 PL e controlled ramp-stop SS1 request [bool] *)
    bSafetyHealthy                : BOOL := FALSE;      (* Overall SIS Cat 4 PL e interlock healthy [bool] *)
    bAlarmActiveAny               : BOOL := FALSE;      (* Any ISA-18.2 alarm active [bool] *)
    bAlarmCriticalTrip            : BOOL := FALSE;      (* Priority 1/2 critical trip active [bool] *)
    dwStationStatus               : DWORD := 16#0;      (* 32-bit packed PackML & station status word [bits] *)
    dwSafetyDiag                  : DWORD := 16#0;      (* 32-bit packed Cat 4 PL e SIF diagnostic word [bits] *)
    dwTMRHealth                   : DWORD := 16#0;      (* 32-bit packed 2oo3 TMR triad health word [bits] *)
    dwSpindleStatus1_4            : DWORD := 16#0;      (* 32-bit packed spindles 1..4 pass/fail/fault [bits] *)
    dwSpindleStatus5_8            : DWORD := 16#0;      (* 32-bit packed spindles 5..8 pass/fail/fault [bits] *)
    dwAlarmSummary1               : DWORD := 16#0;      (* 32-bit packed ISA-18.2 alarm register 1 [bits] *)
    dwAlarmSummary2               : DWORD := 16#0;      (* 32-bit packed ISA-18.2 alarm register 2 [bits] *)
    dwSPCStatus                   : DWORD := 16#0;      (* 32-bit packed rolling SPC capability status [bits] *)
END_VAR

VAR
    (* === 1. Initialization & Scan Time Conversion === *)
    bInitialized                  : BOOL := FALSE;      (* Cold-start matrix & parameter init flag [bool] *)
    rDt_s                         : REAL := 0.002;      (* Discrete sample step Ts [s] *)
    iIdx                          : INT := 0;           (* Generic loop index [cnt] *)
    jIdx                          : INT := 0;           (* Generic inner loop index [cnt] *)
    kIdx                          : INT := 0;           (* Generic third loop index [cnt] *)

    (* === 2. 2oo3 TMR Voting Structures (4 Station Triads + 8 Spindle Triads) === *)
    (* Triad: ClampPress [bar] *)
    rTMR_ClampPress_Voted          : REAL := 0.0;        (* 2oo3 median/mean voted value [bar] *)
    rTMR_ClampPress_Tol            : REAL := 5.0;        (* Discrepancy threshold [bar] *)
    rTMR_ClampPress_DiscrepTmr_ms  : REAL := 0.0;        (* Discrepancy persistence timer [ms] *)
    iTMR_ClampPress_Mode           : INT := 3;           (* 3=3oo3, 2=2oo2_Degraded, 1=1oo1_Crit, 0=Fault [enum] *)
    bTMR_ClampPress_FaultA         : BOOL := FALSE;      (* Channel A isolated fault [bool] *)
    bTMR_ClampPress_FaultB         : BOOL := FALSE;      (* Channel B isolated fault [bool] *)
    bTMR_ClampPress_FaultC         : BOOL := FALSE;      (* Channel C isolated fault [bool] *)
    bTMR_ClampPress_Trip           : BOOL := FALSE;      (* Triad total loss of redundancy trip [bool] *)
    rTMR_ClampPress_DiffAB         : REAL := 0.0;        (* |ChA - ChB| discrepancy [bar] *)
    rTMR_ClampPress_DiffBC         : REAL := 0.0;        (* |ChB - ChC| discrepancy [bar] *)
    rTMR_ClampPress_DiffAC         : REAL := 0.0;        (* |ChA - ChC| discrepancy [bar] *)
    rTMR_ClampPress_PrevVoted      : REAL := 0.0;        (* Previous scan voted value for bumpless slew [bar] *)
    (* Triad: SpindleTemp [deg C] *)
    rTMR_SpindleTemp_Voted          : REAL := 0.0;        (* 2oo3 median/mean voted value [deg C] *)
    rTMR_SpindleTemp_Tol            : REAL := 5.0;        (* Discrepancy threshold [deg C] *)
    rTMR_SpindleTemp_DiscrepTmr_ms  : REAL := 0.0;        (* Discrepancy persistence timer [ms] *)
    iTMR_SpindleTemp_Mode           : INT := 3;           (* 3=3oo3, 2=2oo2_Degraded, 1=1oo1_Crit, 0=Fault [enum] *)
    bTMR_SpindleTemp_FaultA         : BOOL := FALSE;      (* Channel A isolated fault [bool] *)
    bTMR_SpindleTemp_FaultB         : BOOL := FALSE;      (* Channel B isolated fault [bool] *)
    bTMR_SpindleTemp_FaultC         : BOOL := FALSE;      (* Channel C isolated fault [bool] *)
    bTMR_SpindleTemp_Trip           : BOOL := FALSE;      (* Triad total loss of redundancy trip [bool] *)
    rTMR_SpindleTemp_DiffAB         : REAL := 0.0;        (* |ChA - ChB| discrepancy [deg C] *)
    rTMR_SpindleTemp_DiffBC         : REAL := 0.0;        (* |ChB - ChC| discrepancy [deg C] *)
    rTMR_SpindleTemp_DiffAC         : REAL := 0.0;        (* |ChA - ChC| discrepancy [deg C] *)
    rTMR_SpindleTemp_PrevVoted      : REAL := 0.0;        (* Previous scan voted value for bumpless slew [deg C] *)
    (* Triad: DCBusLoad [pct] *)
    rTMR_DCBusLoad_Voted          : REAL := 0.0;        (* 2oo3 median/mean voted value [pct] *)
    rTMR_DCBusLoad_Tol            : REAL := 5.0;        (* Discrepancy threshold [pct] *)
    rTMR_DCBusLoad_DiscrepTmr_ms  : REAL := 0.0;        (* Discrepancy persistence timer [ms] *)
    iTMR_DCBusLoad_Mode           : INT := 3;           (* 3=3oo3, 2=2oo2_Degraded, 1=1oo1_Crit, 0=Fault [enum] *)
    bTMR_DCBusLoad_FaultA         : BOOL := FALSE;      (* Channel A isolated fault [bool] *)
    bTMR_DCBusLoad_FaultB         : BOOL := FALSE;      (* Channel B isolated fault [bool] *)
    bTMR_DCBusLoad_FaultC         : BOOL := FALSE;      (* Channel C isolated fault [bool] *)
    bTMR_DCBusLoad_Trip           : BOOL := FALSE;      (* Triad total loss of redundancy trip [bool] *)
    rTMR_DCBusLoad_DiffAB         : REAL := 0.0;        (* |ChA - ChB| discrepancy [pct] *)
    rTMR_DCBusLoad_DiffBC         : REAL := 0.0;        (* |ChB - ChC| discrepancy [pct] *)
    rTMR_DCBusLoad_DiffAC         : REAL := 0.0;        (* |ChA - ChC| discrepancy [pct] *)
    rTMR_DCBusLoad_PrevVoted      : REAL := 0.0;        (* Previous scan voted value for bumpless slew [pct] *)
    (* Triad: DatumForce [kN] *)
    rTMR_DatumForce_Voted          : REAL := 0.0;        (* 2oo3 median/mean voted value [kN] *)
    rTMR_DatumForce_Tol            : REAL := 5.0;        (* Discrepancy threshold [kN] *)
    rTMR_DatumForce_DiscrepTmr_ms  : REAL := 0.0;        (* Discrepancy persistence timer [ms] *)
    iTMR_DatumForce_Mode           : INT := 3;           (* 3=3oo3, 2=2oo2_Degraded, 1=1oo1_Crit, 0=Fault [enum] *)
    bTMR_DatumForce_FaultA         : BOOL := FALSE;      (* Channel A isolated fault [bool] *)
    bTMR_DatumForce_FaultB         : BOOL := FALSE;      (* Channel B isolated fault [bool] *)
    bTMR_DatumForce_FaultC         : BOOL := FALSE;      (* Channel C isolated fault [bool] *)
    bTMR_DatumForce_Trip           : BOOL := FALSE;      (* Triad total loss of redundancy trip [bool] *)
    rTMR_DatumForce_DiffAB         : REAL := 0.0;        (* |ChA - ChB| discrepancy [kN] *)
    rTMR_DatumForce_DiffBC         : REAL := 0.0;        (* |ChB - ChC| discrepancy [kN] *)
    rTMR_DatumForce_DiffAC         : REAL := 0.0;        (* |ChA - ChC| discrepancy [kN] *)
    rTMR_DatumForce_PrevVoted      : REAL := 0.0;        (* Previous scan voted value for bumpless slew [kN] *)

    (* Per-Spindle Torque & Angle 2oo3 Voting & Vision Engagement Buffers *)
    rSp1_Torq_Voted_Nm         : REAL := 0.0;        (* Sp1 2oo3 voted tightening torque [Nm] *)
    rSp1_Ang_Voted_deg         : REAL := 0.0;        (* Sp1 2oo3 voted rotation angle [deg] *)
    rSp1_Torq_DiscrepTmr_ms    : REAL := 0.0;        (* Sp1 torque discrepancy timer [ms] *)
    rSp1_Ang_DiscrepTmr_ms     : REAL := 0.0;        (* Sp1 angle discrepancy timer [ms] *)
    iSp1_Torq_TMR_Mode         : INT := 3;           (* Sp1 torque redundancy mode (3/2/1/0) [enum] *)
    iSp1_Ang_TMR_Mode          : INT := 3;           (* Sp1 angle redundancy mode (3/2/1/0) [enum] *)
    bSp1_Torq_TMR_Trip         : BOOL := FALSE;      (* Sp1 torque sensor loss trip [bool] *)
    bSp1_Ang_TMR_Trip          : BOOL := FALSE;      (* Sp1 angle sensor loss trip [bool] *)
    bSp1_SocketEngaged         : BOOL := FALSE;      (* Sp1 mechanical+vision socket seat OK [bool] *)
    bSp1_CrossThreadFault      : BOOL := FALSE;      (* Sp1 cross-thread / galling fault latched [bool] *)
    rSp1_VisionDebTmr_ms       : REAL := 0.0;        (* Sp1 vision alignment stability timer [ms] *)
    rSp2_Torq_Voted_Nm         : REAL := 0.0;        (* Sp2 2oo3 voted tightening torque [Nm] *)
    rSp2_Ang_Voted_deg         : REAL := 0.0;        (* Sp2 2oo3 voted rotation angle [deg] *)
    rSp2_Torq_DiscrepTmr_ms    : REAL := 0.0;        (* Sp2 torque discrepancy timer [ms] *)
    rSp2_Ang_DiscrepTmr_ms     : REAL := 0.0;        (* Sp2 angle discrepancy timer [ms] *)
    iSp2_Torq_TMR_Mode         : INT := 3;           (* Sp2 torque redundancy mode (3/2/1/0) [enum] *)
    iSp2_Ang_TMR_Mode          : INT := 3;           (* Sp2 angle redundancy mode (3/2/1/0) [enum] *)
    bSp2_Torq_TMR_Trip         : BOOL := FALSE;      (* Sp2 torque sensor loss trip [bool] *)
    bSp2_Ang_TMR_Trip          : BOOL := FALSE;      (* Sp2 angle sensor loss trip [bool] *)
    bSp2_SocketEngaged         : BOOL := FALSE;      (* Sp2 mechanical+vision socket seat OK [bool] *)
    bSp2_CrossThreadFault      : BOOL := FALSE;      (* Sp2 cross-thread / galling fault latched [bool] *)
    rSp2_VisionDebTmr_ms       : REAL := 0.0;        (* Sp2 vision alignment stability timer [ms] *)
    rSp3_Torq_Voted_Nm         : REAL := 0.0;        (* Sp3 2oo3 voted tightening torque [Nm] *)
    rSp3_Ang_Voted_deg         : REAL := 0.0;        (* Sp3 2oo3 voted rotation angle [deg] *)
    rSp3_Torq_DiscrepTmr_ms    : REAL := 0.0;        (* Sp3 torque discrepancy timer [ms] *)
    rSp3_Ang_DiscrepTmr_ms     : REAL := 0.0;        (* Sp3 angle discrepancy timer [ms] *)
    iSp3_Torq_TMR_Mode         : INT := 3;           (* Sp3 torque redundancy mode (3/2/1/0) [enum] *)
    iSp3_Ang_TMR_Mode          : INT := 3;           (* Sp3 angle redundancy mode (3/2/1/0) [enum] *)
    bSp3_Torq_TMR_Trip         : BOOL := FALSE;      (* Sp3 torque sensor loss trip [bool] *)
    bSp3_Ang_TMR_Trip          : BOOL := FALSE;      (* Sp3 angle sensor loss trip [bool] *)
    bSp3_SocketEngaged         : BOOL := FALSE;      (* Sp3 mechanical+vision socket seat OK [bool] *)
    bSp3_CrossThreadFault      : BOOL := FALSE;      (* Sp3 cross-thread / galling fault latched [bool] *)
    rSp3_VisionDebTmr_ms       : REAL := 0.0;        (* Sp3 vision alignment stability timer [ms] *)
    rSp4_Torq_Voted_Nm         : REAL := 0.0;        (* Sp4 2oo3 voted tightening torque [Nm] *)
    rSp4_Ang_Voted_deg         : REAL := 0.0;        (* Sp4 2oo3 voted rotation angle [deg] *)
    rSp4_Torq_DiscrepTmr_ms    : REAL := 0.0;        (* Sp4 torque discrepancy timer [ms] *)
    rSp4_Ang_DiscrepTmr_ms     : REAL := 0.0;        (* Sp4 angle discrepancy timer [ms] *)
    iSp4_Torq_TMR_Mode         : INT := 3;           (* Sp4 torque redundancy mode (3/2/1/0) [enum] *)
    iSp4_Ang_TMR_Mode          : INT := 3;           (* Sp4 angle redundancy mode (3/2/1/0) [enum] *)
    bSp4_Torq_TMR_Trip         : BOOL := FALSE;      (* Sp4 torque sensor loss trip [bool] *)
    bSp4_Ang_TMR_Trip          : BOOL := FALSE;      (* Sp4 angle sensor loss trip [bool] *)
    bSp4_SocketEngaged         : BOOL := FALSE;      (* Sp4 mechanical+vision socket seat OK [bool] *)
    bSp4_CrossThreadFault      : BOOL := FALSE;      (* Sp4 cross-thread / galling fault latched [bool] *)
    rSp4_VisionDebTmr_ms       : REAL := 0.0;        (* Sp4 vision alignment stability timer [ms] *)
    rSp5_Torq_Voted_Nm         : REAL := 0.0;        (* Sp5 2oo3 voted tightening torque [Nm] *)
    rSp5_Ang_Voted_deg         : REAL := 0.0;        (* Sp5 2oo3 voted rotation angle [deg] *)
    rSp5_Torq_DiscrepTmr_ms    : REAL := 0.0;        (* Sp5 torque discrepancy timer [ms] *)
    rSp5_Ang_DiscrepTmr_ms     : REAL := 0.0;        (* Sp5 angle discrepancy timer [ms] *)
    iSp5_Torq_TMR_Mode         : INT := 3;           (* Sp5 torque redundancy mode (3/2/1/0) [enum] *)
    iSp5_Ang_TMR_Mode          : INT := 3;           (* Sp5 angle redundancy mode (3/2/1/0) [enum] *)
    bSp5_Torq_TMR_Trip         : BOOL := FALSE;      (* Sp5 torque sensor loss trip [bool] *)
    bSp5_Ang_TMR_Trip          : BOOL := FALSE;      (* Sp5 angle sensor loss trip [bool] *)
    bSp5_SocketEngaged         : BOOL := FALSE;      (* Sp5 mechanical+vision socket seat OK [bool] *)
    bSp5_CrossThreadFault      : BOOL := FALSE;      (* Sp5 cross-thread / galling fault latched [bool] *)
    rSp5_VisionDebTmr_ms       : REAL := 0.0;        (* Sp5 vision alignment stability timer [ms] *)
    rSp6_Torq_Voted_Nm         : REAL := 0.0;        (* Sp6 2oo3 voted tightening torque [Nm] *)
    rSp6_Ang_Voted_deg         : REAL := 0.0;        (* Sp6 2oo3 voted rotation angle [deg] *)
    rSp6_Torq_DiscrepTmr_ms    : REAL := 0.0;        (* Sp6 torque discrepancy timer [ms] *)
    rSp6_Ang_DiscrepTmr_ms     : REAL := 0.0;        (* Sp6 angle discrepancy timer [ms] *)
    iSp6_Torq_TMR_Mode         : INT := 3;           (* Sp6 torque redundancy mode (3/2/1/0) [enum] *)
    iSp6_Ang_TMR_Mode          : INT := 3;           (* Sp6 angle redundancy mode (3/2/1/0) [enum] *)
    bSp6_Torq_TMR_Trip         : BOOL := FALSE;      (* Sp6 torque sensor loss trip [bool] *)
    bSp6_Ang_TMR_Trip          : BOOL := FALSE;      (* Sp6 angle sensor loss trip [bool] *)
    bSp6_SocketEngaged         : BOOL := FALSE;      (* Sp6 mechanical+vision socket seat OK [bool] *)
    bSp6_CrossThreadFault      : BOOL := FALSE;      (* Sp6 cross-thread / galling fault latched [bool] *)
    rSp6_VisionDebTmr_ms       : REAL := 0.0;        (* Sp6 vision alignment stability timer [ms] *)
    rSp7_Torq_Voted_Nm         : REAL := 0.0;        (* Sp7 2oo3 voted tightening torque [Nm] *)
    rSp7_Ang_Voted_deg         : REAL := 0.0;        (* Sp7 2oo3 voted rotation angle [deg] *)
    rSp7_Torq_DiscrepTmr_ms    : REAL := 0.0;        (* Sp7 torque discrepancy timer [ms] *)
    rSp7_Ang_DiscrepTmr_ms     : REAL := 0.0;        (* Sp7 angle discrepancy timer [ms] *)
    iSp7_Torq_TMR_Mode         : INT := 3;           (* Sp7 torque redundancy mode (3/2/1/0) [enum] *)
    iSp7_Ang_TMR_Mode          : INT := 3;           (* Sp7 angle redundancy mode (3/2/1/0) [enum] *)
    bSp7_Torq_TMR_Trip         : BOOL := FALSE;      (* Sp7 torque sensor loss trip [bool] *)
    bSp7_Ang_TMR_Trip          : BOOL := FALSE;      (* Sp7 angle sensor loss trip [bool] *)
    bSp7_SocketEngaged         : BOOL := FALSE;      (* Sp7 mechanical+vision socket seat OK [bool] *)
    bSp7_CrossThreadFault      : BOOL := FALSE;      (* Sp7 cross-thread / galling fault latched [bool] *)
    rSp7_VisionDebTmr_ms       : REAL := 0.0;        (* Sp7 vision alignment stability timer [ms] *)
    rSp8_Torq_Voted_Nm         : REAL := 0.0;        (* Sp8 2oo3 voted tightening torque [Nm] *)
    rSp8_Ang_Voted_deg         : REAL := 0.0;        (* Sp8 2oo3 voted rotation angle [deg] *)
    rSp8_Torq_DiscrepTmr_ms    : REAL := 0.0;        (* Sp8 torque discrepancy timer [ms] *)
    rSp8_Ang_DiscrepTmr_ms     : REAL := 0.0;        (* Sp8 angle discrepancy timer [ms] *)
    iSp8_Torq_TMR_Mode         : INT := 3;           (* Sp8 torque redundancy mode (3/2/1/0) [enum] *)
    iSp8_Ang_TMR_Mode          : INT := 3;           (* Sp8 angle redundancy mode (3/2/1/0) [enum] *)
    bSp8_Torq_TMR_Trip         : BOOL := FALSE;      (* Sp8 torque sensor loss trip [bool] *)
    bSp8_Ang_TMR_Trip          : BOOL := FALSE;      (* Sp8 angle sensor loss trip [bool] *)
    bSp8_SocketEngaged         : BOOL := FALSE;      (* Sp8 mechanical+vision socket seat OK [bool] *)
    bSp8_CrossThreadFault      : BOOL := FALSE;      (* Sp8 cross-thread / galling fault latched [bool] *)
    rSp8_VisionDebTmr_ms       : REAL := 0.0;        (* Sp8 vision alignment stability timer [ms] *)

    (* === 3. 8x8 Discrete Cyber-Physical State-Space Matrices (A, B, C, D, L_obs) === *)
    (* State vector x[1..8]: Spindles 1..8 coupled elastic preload & torsional torque states [Nm] *)
    (* Input vector u[1..8]: Spindles 1..8 servo electromagnetic torque commands [Nm] *)
    (* Output vector y[1..8]: Spindles 1..8 predicted joint reaction torques [Nm] *)
    aMat_A                        : ARRAY[1..8, 1..8] OF REAL;
    aMat_B                        : ARRAY[1..8, 1..8] OF REAL;
    aMat_C                        : ARRAY[1..8, 1..8] OF REAL;
    aMat_D                        : ARRAY[1..8, 1..8] OF REAL;
    aMat_L_Obs                    : ARRAY[1..8, 1..8] OF REAL;  (* Luenberger observer correction gain *)
    aVec_X                        : ARRAY[1..8] OF REAL;        (* Current state estimate x[k] [Nm] *)
    aVec_X_Next                   : ARRAY[1..8] OF REAL;        (* Propagated state x[k+1] [Nm] *)
    aVec_U                        : ARRAY[1..8] OF REAL;        (* Applied control torque u[k] [Nm] *)
    aVec_Y_Hat                    : ARRAY[1..8] OF REAL;        (* Observer output prediction y_hat[k] [Nm] *)
    aVec_Y_Meas                   : ARRAY[1..8] OF REAL;        (* 2oo3 voted measured torque y[k] [Nm] *)
    aVec_Innov                    : ARRAY[1..8] OF REAL;        (* Observer innovation y - y_hat [Nm] *)
    rObserverResidualNorm_Nm      : REAL := 0.0;                (* L2 norm of state-space innovation [Nm] *)

    (* === 4. Dynamic Stick-Slip Friction & Bolt Clamp Load Observer (Spindles 1..8) === *)
    rSp1_MuThread              : REAL := 0.125;      (* Sp1 estimated thread friction coeff [ratio] *)
    rSp1_MuUnderhead           : REAL := 0.130;      (* Sp1 estimated bearing-face friction [ratio] *)
    rSp1_StribeckFactor        : REAL := 1.0;        (* Sp1 Stribeck stick-slip velocity multiplier [ratio] *)
    rSp1_EstClampLoad_kN       : REAL := 0.0;        (* Sp1 real-time bolt axial tension [kN] *)
    rSp1_PrevTorque_Nm         : REAL := 0.0;        (* Sp1 previous scan torque for dT/dTheta [Nm] *)
    rSp1_PrevAngle_deg         : REAL := 0.0;        (* Sp1 previous scan angle for dT/dTheta [deg] *)
    rSp1_TorqueRate_Nm_deg     : REAL := 0.0;        (* Sp1 instantaneous gradient dT/dTheta [Nm/deg] *)
    rSp1_PrevTorqueRate_Nm_deg : REAL := 0.0;        (* Sp1 prior gradient for yield detection [Nm/deg] *)
    rSp1_TorqueAccel_Nm_deg2   : REAL := 0.0;        (* Sp1 second derivative d2T/dTheta2 [Nm/deg2] *)
    rSp1_PrevailingTorq_Nm     : REAL := 0.0;        (* Sp1 rundown prevailing torque baseline [Nm] *)
    rSp1_StickSlipIndex        : REAL := 0.0;        (* Sp1 high-freq torque chatter index [Nm] *)
    rSp1_SnugAngleSnapshot_deg : REAL := 0.0;        (* Sp1 absolute angle captured at snug [deg] *)
    rSp1_AnglePostSnug_deg     : REAL := 0.0;        (* Sp1 net angle turned after snug threshold [deg] *)
    bSp1_SnugReached           : BOOL := FALSE;      (* Sp1 snug torque threshold reached [bool] *)
    bSp1_YieldDetected         : BOOL := FALSE;      (* Sp1 bolt elastic-plastic yield detected [bool] *)
    bSp1_StageComplete         : BOOL := FALSE;      (* Sp1 individual tightening complete [bool] *)
    iSp1_TightenStage          : INT := 0;           (* 0=Idle,1=Engage,2=Rundown,3=SnugWait,4=AngleYield,5=Hold,6=Done,9=NOK [enum] *)
    rSp2_MuThread              : REAL := 0.125;      (* Sp2 estimated thread friction coeff [ratio] *)
    rSp2_MuUnderhead           : REAL := 0.130;      (* Sp2 estimated bearing-face friction [ratio] *)
    rSp2_StribeckFactor        : REAL := 1.0;        (* Sp2 Stribeck stick-slip velocity multiplier [ratio] *)
    rSp2_EstClampLoad_kN       : REAL := 0.0;        (* Sp2 real-time bolt axial tension [kN] *)
    rSp2_PrevTorque_Nm         : REAL := 0.0;        (* Sp2 previous scan torque for dT/dTheta [Nm] *)
    rSp2_PrevAngle_deg         : REAL := 0.0;        (* Sp2 previous scan angle for dT/dTheta [deg] *)
    rSp2_TorqueRate_Nm_deg     : REAL := 0.0;        (* Sp2 instantaneous gradient dT/dTheta [Nm/deg] *)
    rSp2_PrevTorqueRate_Nm_deg : REAL := 0.0;        (* Sp2 prior gradient for yield detection [Nm/deg] *)
    rSp2_TorqueAccel_Nm_deg2   : REAL := 0.0;        (* Sp2 second derivative d2T/dTheta2 [Nm/deg2] *)
    rSp2_PrevailingTorq_Nm     : REAL := 0.0;        (* Sp2 rundown prevailing torque baseline [Nm] *)
    rSp2_StickSlipIndex        : REAL := 0.0;        (* Sp2 high-freq torque chatter index [Nm] *)
    rSp2_SnugAngleSnapshot_deg : REAL := 0.0;        (* Sp2 absolute angle captured at snug [deg] *)
    rSp2_AnglePostSnug_deg     : REAL := 0.0;        (* Sp2 net angle turned after snug threshold [deg] *)
    bSp2_SnugReached           : BOOL := FALSE;      (* Sp2 snug torque threshold reached [bool] *)
    bSp2_YieldDetected         : BOOL := FALSE;      (* Sp2 bolt elastic-plastic yield detected [bool] *)
    bSp2_StageComplete         : BOOL := FALSE;      (* Sp2 individual tightening complete [bool] *)
    iSp2_TightenStage          : INT := 0;           (* 0=Idle,1=Engage,2=Rundown,3=SnugWait,4=AngleYield,5=Hold,6=Done,9=NOK [enum] *)
    rSp3_MuThread              : REAL := 0.125;      (* Sp3 estimated thread friction coeff [ratio] *)
    rSp3_MuUnderhead           : REAL := 0.130;      (* Sp3 estimated bearing-face friction [ratio] *)
    rSp3_StribeckFactor        : REAL := 1.0;        (* Sp3 Stribeck stick-slip velocity multiplier [ratio] *)
    rSp3_EstClampLoad_kN       : REAL := 0.0;        (* Sp3 real-time bolt axial tension [kN] *)
    rSp3_PrevTorque_Nm         : REAL := 0.0;        (* Sp3 previous scan torque for dT/dTheta [Nm] *)
    rSp3_PrevAngle_deg         : REAL := 0.0;        (* Sp3 previous scan angle for dT/dTheta [deg] *)
    rSp3_TorqueRate_Nm_deg     : REAL := 0.0;        (* Sp3 instantaneous gradient dT/dTheta [Nm/deg] *)
    rSp3_PrevTorqueRate_Nm_deg : REAL := 0.0;        (* Sp3 prior gradient for yield detection [Nm/deg] *)
    rSp3_TorqueAccel_Nm_deg2   : REAL := 0.0;        (* Sp3 second derivative d2T/dTheta2 [Nm/deg2] *)
    rSp3_PrevailingTorq_Nm     : REAL := 0.0;        (* Sp3 rundown prevailing torque baseline [Nm] *)
    rSp3_StickSlipIndex        : REAL := 0.0;        (* Sp3 high-freq torque chatter index [Nm] *)
    rSp3_SnugAngleSnapshot_deg : REAL := 0.0;        (* Sp3 absolute angle captured at snug [deg] *)
    rSp3_AnglePostSnug_deg     : REAL := 0.0;        (* Sp3 net angle turned after snug threshold [deg] *)
    bSp3_SnugReached           : BOOL := FALSE;      (* Sp3 snug torque threshold reached [bool] *)
    bSp3_YieldDetected         : BOOL := FALSE;      (* Sp3 bolt elastic-plastic yield detected [bool] *)
    bSp3_StageComplete         : BOOL := FALSE;      (* Sp3 individual tightening complete [bool] *)
    iSp3_TightenStage          : INT := 0;           (* 0=Idle,1=Engage,2=Rundown,3=SnugWait,4=AngleYield,5=Hold,6=Done,9=NOK [enum] *)
    rSp4_MuThread              : REAL := 0.125;      (* Sp4 estimated thread friction coeff [ratio] *)
    rSp4_MuUnderhead           : REAL := 0.130;      (* Sp4 estimated bearing-face friction [ratio] *)
    rSp4_StribeckFactor        : REAL := 1.0;        (* Sp4 Stribeck stick-slip velocity multiplier [ratio] *)
    rSp4_EstClampLoad_kN       : REAL := 0.0;        (* Sp4 real-time bolt axial tension [kN] *)
    rSp4_PrevTorque_Nm         : REAL := 0.0;        (* Sp4 previous scan torque for dT/dTheta [Nm] *)
    rSp4_PrevAngle_deg         : REAL := 0.0;        (* Sp4 previous scan angle for dT/dTheta [deg] *)
    rSp4_TorqueRate_Nm_deg     : REAL := 0.0;        (* Sp4 instantaneous gradient dT/dTheta [Nm/deg] *)
    rSp4_PrevTorqueRate_Nm_deg : REAL := 0.0;        (* Sp4 prior gradient for yield detection [Nm/deg] *)
    rSp4_TorqueAccel_Nm_deg2   : REAL := 0.0;        (* Sp4 second derivative d2T/dTheta2 [Nm/deg2] *)
    rSp4_PrevailingTorq_Nm     : REAL := 0.0;        (* Sp4 rundown prevailing torque baseline [Nm] *)
    rSp4_StickSlipIndex        : REAL := 0.0;        (* Sp4 high-freq torque chatter index [Nm] *)
    rSp4_SnugAngleSnapshot_deg : REAL := 0.0;        (* Sp4 absolute angle captured at snug [deg] *)
    rSp4_AnglePostSnug_deg     : REAL := 0.0;        (* Sp4 net angle turned after snug threshold [deg] *)
    bSp4_SnugReached           : BOOL := FALSE;      (* Sp4 snug torque threshold reached [bool] *)
    bSp4_YieldDetected         : BOOL := FALSE;      (* Sp4 bolt elastic-plastic yield detected [bool] *)
    bSp4_StageComplete         : BOOL := FALSE;      (* Sp4 individual tightening complete [bool] *)
    iSp4_TightenStage          : INT := 0;           (* 0=Idle,1=Engage,2=Rundown,3=SnugWait,4=AngleYield,5=Hold,6=Done,9=NOK [enum] *)
    rSp5_MuThread              : REAL := 0.125;      (* Sp5 estimated thread friction coeff [ratio] *)
    rSp5_MuUnderhead           : REAL := 0.130;      (* Sp5 estimated bearing-face friction [ratio] *)
    rSp5_StribeckFactor        : REAL := 1.0;        (* Sp5 Stribeck stick-slip velocity multiplier [ratio] *)
    rSp5_EstClampLoad_kN       : REAL := 0.0;        (* Sp5 real-time bolt axial tension [kN] *)
    rSp5_PrevTorque_Nm         : REAL := 0.0;        (* Sp5 previous scan torque for dT/dTheta [Nm] *)
    rSp5_PrevAngle_deg         : REAL := 0.0;        (* Sp5 previous scan angle for dT/dTheta [deg] *)
    rSp5_TorqueRate_Nm_deg     : REAL := 0.0;        (* Sp5 instantaneous gradient dT/dTheta [Nm/deg] *)
    rSp5_PrevTorqueRate_Nm_deg : REAL := 0.0;        (* Sp5 prior gradient for yield detection [Nm/deg] *)
    rSp5_TorqueAccel_Nm_deg2   : REAL := 0.0;        (* Sp5 second derivative d2T/dTheta2 [Nm/deg2] *)
    rSp5_PrevailingTorq_Nm     : REAL := 0.0;        (* Sp5 rundown prevailing torque baseline [Nm] *)
    rSp5_StickSlipIndex        : REAL := 0.0;        (* Sp5 high-freq torque chatter index [Nm] *)
    rSp5_SnugAngleSnapshot_deg : REAL := 0.0;        (* Sp5 absolute angle captured at snug [deg] *)
    rSp5_AnglePostSnug_deg     : REAL := 0.0;        (* Sp5 net angle turned after snug threshold [deg] *)
    bSp5_SnugReached           : BOOL := FALSE;      (* Sp5 snug torque threshold reached [bool] *)
    bSp5_YieldDetected         : BOOL := FALSE;      (* Sp5 bolt elastic-plastic yield detected [bool] *)
    bSp5_StageComplete         : BOOL := FALSE;      (* Sp5 individual tightening complete [bool] *)
    iSp5_TightenStage          : INT := 0;           (* 0=Idle,1=Engage,2=Rundown,3=SnugWait,4=AngleYield,5=Hold,6=Done,9=NOK [enum] *)
    rSp6_MuThread              : REAL := 0.125;      (* Sp6 estimated thread friction coeff [ratio] *)
    rSp6_MuUnderhead           : REAL := 0.130;      (* Sp6 estimated bearing-face friction [ratio] *)
    rSp6_StribeckFactor        : REAL := 1.0;        (* Sp6 Stribeck stick-slip velocity multiplier [ratio] *)
    rSp6_EstClampLoad_kN       : REAL := 0.0;        (* Sp6 real-time bolt axial tension [kN] *)
    rSp6_PrevTorque_Nm         : REAL := 0.0;        (* Sp6 previous scan torque for dT/dTheta [Nm] *)
    rSp6_PrevAngle_deg         : REAL := 0.0;        (* Sp6 previous scan angle for dT/dTheta [deg] *)
    rSp6_TorqueRate_Nm_deg     : REAL := 0.0;        (* Sp6 instantaneous gradient dT/dTheta [Nm/deg] *)
    rSp6_PrevTorqueRate_Nm_deg : REAL := 0.0;        (* Sp6 prior gradient for yield detection [Nm/deg] *)
    rSp6_TorqueAccel_Nm_deg2   : REAL := 0.0;        (* Sp6 second derivative d2T/dTheta2 [Nm/deg2] *)
    rSp6_PrevailingTorq_Nm     : REAL := 0.0;        (* Sp6 rundown prevailing torque baseline [Nm] *)
    rSp6_StickSlipIndex        : REAL := 0.0;        (* Sp6 high-freq torque chatter index [Nm] *)
    rSp6_SnugAngleSnapshot_deg : REAL := 0.0;        (* Sp6 absolute angle captured at snug [deg] *)
    rSp6_AnglePostSnug_deg     : REAL := 0.0;        (* Sp6 net angle turned after snug threshold [deg] *)
    bSp6_SnugReached           : BOOL := FALSE;      (* Sp6 snug torque threshold reached [bool] *)
    bSp6_YieldDetected         : BOOL := FALSE;      (* Sp6 bolt elastic-plastic yield detected [bool] *)
    bSp6_StageComplete         : BOOL := FALSE;      (* Sp6 individual tightening complete [bool] *)
    iSp6_TightenStage          : INT := 0;           (* 0=Idle,1=Engage,2=Rundown,3=SnugWait,4=AngleYield,5=Hold,6=Done,9=NOK [enum] *)
    rSp7_MuThread              : REAL := 0.125;      (* Sp7 estimated thread friction coeff [ratio] *)
    rSp7_MuUnderhead           : REAL := 0.130;      (* Sp7 estimated bearing-face friction [ratio] *)
    rSp7_StribeckFactor        : REAL := 1.0;        (* Sp7 Stribeck stick-slip velocity multiplier [ratio] *)
    rSp7_EstClampLoad_kN       : REAL := 0.0;        (* Sp7 real-time bolt axial tension [kN] *)
    rSp7_PrevTorque_Nm         : REAL := 0.0;        (* Sp7 previous scan torque for dT/dTheta [Nm] *)
    rSp7_PrevAngle_deg         : REAL := 0.0;        (* Sp7 previous scan angle for dT/dTheta [deg] *)
    rSp7_TorqueRate_Nm_deg     : REAL := 0.0;        (* Sp7 instantaneous gradient dT/dTheta [Nm/deg] *)
    rSp7_PrevTorqueRate_Nm_deg : REAL := 0.0;        (* Sp7 prior gradient for yield detection [Nm/deg] *)
    rSp7_TorqueAccel_Nm_deg2   : REAL := 0.0;        (* Sp7 second derivative d2T/dTheta2 [Nm/deg2] *)
    rSp7_PrevailingTorq_Nm     : REAL := 0.0;        (* Sp7 rundown prevailing torque baseline [Nm] *)
    rSp7_StickSlipIndex        : REAL := 0.0;        (* Sp7 high-freq torque chatter index [Nm] *)
    rSp7_SnugAngleSnapshot_deg : REAL := 0.0;        (* Sp7 absolute angle captured at snug [deg] *)
    rSp7_AnglePostSnug_deg     : REAL := 0.0;        (* Sp7 net angle turned after snug threshold [deg] *)
    bSp7_SnugReached           : BOOL := FALSE;      (* Sp7 snug torque threshold reached [bool] *)
    bSp7_YieldDetected         : BOOL := FALSE;      (* Sp7 bolt elastic-plastic yield detected [bool] *)
    bSp7_StageComplete         : BOOL := FALSE;      (* Sp7 individual tightening complete [bool] *)
    iSp7_TightenStage          : INT := 0;           (* 0=Idle,1=Engage,2=Rundown,3=SnugWait,4=AngleYield,5=Hold,6=Done,9=NOK [enum] *)
    rSp8_MuThread              : REAL := 0.125;      (* Sp8 estimated thread friction coeff [ratio] *)
    rSp8_MuUnderhead           : REAL := 0.130;      (* Sp8 estimated bearing-face friction [ratio] *)
    rSp8_StribeckFactor        : REAL := 1.0;        (* Sp8 Stribeck stick-slip velocity multiplier [ratio] *)
    rSp8_EstClampLoad_kN       : REAL := 0.0;        (* Sp8 real-time bolt axial tension [kN] *)
    rSp8_PrevTorque_Nm         : REAL := 0.0;        (* Sp8 previous scan torque for dT/dTheta [Nm] *)
    rSp8_PrevAngle_deg         : REAL := 0.0;        (* Sp8 previous scan angle for dT/dTheta [deg] *)
    rSp8_TorqueRate_Nm_deg     : REAL := 0.0;        (* Sp8 instantaneous gradient dT/dTheta [Nm/deg] *)
    rSp8_PrevTorqueRate_Nm_deg : REAL := 0.0;        (* Sp8 prior gradient for yield detection [Nm/deg] *)
    rSp8_TorqueAccel_Nm_deg2   : REAL := 0.0;        (* Sp8 second derivative d2T/dTheta2 [Nm/deg2] *)
    rSp8_PrevailingTorq_Nm     : REAL := 0.0;        (* Sp8 rundown prevailing torque baseline [Nm] *)
    rSp8_StickSlipIndex        : REAL := 0.0;        (* Sp8 high-freq torque chatter index [Nm] *)
    rSp8_SnugAngleSnapshot_deg : REAL := 0.0;        (* Sp8 absolute angle captured at snug [deg] *)
    rSp8_AnglePostSnug_deg     : REAL := 0.0;        (* Sp8 net angle turned after snug threshold [deg] *)
    bSp8_SnugReached           : BOOL := FALSE;      (* Sp8 snug torque threshold reached [bool] *)
    bSp8_YieldDetected         : BOOL := FALSE;      (* Sp8 bolt elastic-plastic yield detected [bool] *)
    bSp8_StageComplete         : BOOL := FALSE;      (* Sp8 individual tightening complete [bool] *)
    iSp8_TightenStage          : INT := 0;           (* 0=Idle,1=Engage,2=Rundown,3=SnugWait,4=AngleYield,5=Hold,6=Done,9=NOK [enum] *)

    (* === 5. Receding-Horizon MPC (N=8) Cost Matrices & Unrolled Trajectory Arrays === *)
    aMat_MPC_Q                    : ARRAY[1..8, 1..8] OF REAL;  (* Stage tracking error penalty Q *)
    aMat_MPC_R                    : ARRAY[1..8, 1..8] OF REAL;  (* Control effort penalty R *)
    aMat_MPC_P                    : ARRAY[1..8, 1..8] OF REAL;  (* Terminal state penalty P *)
    aMPC_Y_Ref                    : ARRAY[1..8, 1..8] OF REAL;  (* Reference trajectory [horizon 1..8, ch 1..8] [Nm] *)
    aMPC_X_Pred                   : ARRAY[0..8, 1..8] OF REAL;  (* Predicted state trajectory [0..8, 1..8] [Nm] *)
    aMPC_Y_Pred                   : ARRAY[1..8, 1..8] OF REAL;  (* Predicted output trajectory [1..8, 1..8] [Nm] *)
    aMPC_U_Plan                   : ARRAY[1..8, 1..8] OF REAL;  (* Planned control sequence [1..8, 1..8] [Nm] *)
    aMPC_U_Prev                   : ARRAY[1..8] OF REAL;        (* Prior scan applied control u[k-1] [Nm] *)
    aMPC_Grad_U                   : ARRAY[1..8, 1..8] OF REAL;  (* PGD objective gradient dJ/dU [Nm] *)
    aMPC_Lambda                   : ARRAY[1..8, 1..8] OF REAL;  (* Adjoint co-state sensitivity vector *)
    rMPC_TotalCost_J              : REAL := 0.0;                (* Evaluated quadratic MPC cost J *)
    rMPC_StepSize_Alpha           : REAL := 0.045;              (* PGD gradient descent step alpha *)
    rMPC_U_Min_Nm                 : REAL := 0.0;                (* Minimum spindle torque constraint [Nm] *)
    rMPC_U_Max_Nm                 : REAL := 400.0;              (* Maximum spindle torque rating [Nm] *)
    rMPC_DeltaU_Max_Nm            : REAL := 18.0;               (* Per-scan actuator torque slew limit [Nm] *)
    rMPC_SubframeTwistErr_Nm      : REAL := 0.0;                (* Cross-diagonal subframe torque imbalance [Nm] *)

    (* === 6. 17-State PackML FSM & Production Sequence Timers === *)
    iPrevPackML_State             : INT := 2;           (* Previous scan PackML state [enum] *)
    rPackML_StateDwell_ms         : REAL := 0.0;        (* Time spent in current PackML state [ms] *)
    rSubStepDwell_ms              : REAL := 0.0;        (* Time spent in current Execute sub-step [ms] *)
    rCycleTimer_ms                : REAL := 0.0;        (* Active chassis fastening cycle stopwatch [ms] *)
    rPostHoldDwell_ms             : REAL := 0.0;        (* Relaxation torque hold verification timer [ms] *)
    bAllSpindlesSnug              : BOOL := FALSE;      (* Synchronous barrier: all 8 at snug torque [bool] *)
    bAllSpindlesDone              : BOOL := FALSE;      (* Synchronous barrier: all 8 finished [bool] *)
    bAnySpindleNOK                : BOOL := FALSE;      (* Synchronous fault: any spindle failed [bool] *)
    bCmdStartPrev                 : BOOL := FALSE;      (* Edge detect previous Start cmd [bool] *)
    bCmdResetPrev                 : BOOL := FALSE;      (* Edge detect previous Reset cmd [bool] *)

    (* === 7. ANSI/ISA-18.2 Alarm Matrix Variables === *)
    (* ISA-18.2 Station Alarm Group: Hydraulic Clamp Pressure [bar] *)
    rALM_ClampPress_HH_Lim              : REAL := 0.0;        (* Hi-Hi trip setpoint [bar] *)
    rALM_ClampPress_H_Lim               : REAL := 0.0;        (* High advisory setpoint [bar] *)
    rALM_ClampPress_L_Lim               : REAL := 0.0;        (* Low advisory setpoint [bar] *)
    rALM_ClampPress_LL_Lim              : REAL := 0.0;        (* Lo-Lo trip setpoint [bar] *)
    rALM_ClampPress_Deadband            : REAL := 1.0;        (* Hysteresis recovery deadband [bar] *)
    rALM_ClampPress_DebTmr_ms           : REAL := 0.0;        (* On-delay alarm debounce timer [ms] *)
    bALM_ClampPress_HH_Act              : BOOL := FALSE;      (* Hi-Hi active flag [bool] *)
    bALM_ClampPress_H_Act               : BOOL := FALSE;      (* High active flag [bool] *)
    bALM_ClampPress_L_Act               : BOOL := FALSE;      (* Low active flag [bool] *)
    bALM_ClampPress_LL_Act              : BOOL := FALSE;      (* Lo-Lo active flag [bool] *)
    bALM_ClampPress_Acked               : BOOL := TRUE;       (* Operator acknowledged flag [bool] *)
    iALM_ClampPress_Priority            : INT := 0;           (* 0=None,1=Crit,2=High,3=Med,4=Low [enum] *)
    (* ISA-18.2 Station Alarm Group: Spindle Manifold Temperature [deg C] *)
    rALM_SpindleTemp_HH_Lim              : REAL := 0.0;        (* Hi-Hi trip setpoint [deg C] *)
    rALM_SpindleTemp_H_Lim               : REAL := 0.0;        (* High advisory setpoint [deg C] *)
    rALM_SpindleTemp_L_Lim               : REAL := 0.0;        (* Low advisory setpoint [deg C] *)
    rALM_SpindleTemp_LL_Lim              : REAL := 0.0;        (* Lo-Lo trip setpoint [deg C] *)
    rALM_SpindleTemp_Deadband            : REAL := 1.0;        (* Hysteresis recovery deadband [deg C] *)
    rALM_SpindleTemp_DebTmr_ms           : REAL := 0.0;        (* On-delay alarm debounce timer [ms] *)
    bALM_SpindleTemp_HH_Act              : BOOL := FALSE;      (* Hi-Hi active flag [bool] *)
    bALM_SpindleTemp_H_Act               : BOOL := FALSE;      (* High active flag [bool] *)
    bALM_SpindleTemp_L_Act               : BOOL := FALSE;      (* Low active flag [bool] *)
    bALM_SpindleTemp_LL_Act              : BOOL := FALSE;      (* Lo-Lo active flag [bool] *)
    bALM_SpindleTemp_Acked               : BOOL := TRUE;       (* Operator acknowledged flag [bool] *)
    iALM_SpindleTemp_Priority            : INT := 0;           (* 0=None,1=Crit,2=High,3=Med,4=Low [enum] *)
    (* ISA-18.2 Station Alarm Group: Common DC Servo Bus Load [pct] *)
    rALM_DCBusLoad_HH_Lim              : REAL := 0.0;        (* Hi-Hi trip setpoint [pct] *)
    rALM_DCBusLoad_H_Lim               : REAL := 0.0;        (* High advisory setpoint [pct] *)
    rALM_DCBusLoad_L_Lim               : REAL := 0.0;        (* Low advisory setpoint [pct] *)
    rALM_DCBusLoad_LL_Lim              : REAL := 0.0;        (* Lo-Lo trip setpoint [pct] *)
    rALM_DCBusLoad_Deadband            : REAL := 1.0;        (* Hysteresis recovery deadband [pct] *)
    rALM_DCBusLoad_DebTmr_ms           : REAL := 0.0;        (* On-delay alarm debounce timer [ms] *)
    bALM_DCBusLoad_HH_Act              : BOOL := FALSE;      (* Hi-Hi active flag [bool] *)
    bALM_DCBusLoad_H_Act               : BOOL := FALSE;      (* High active flag [bool] *)
    bALM_DCBusLoad_L_Act               : BOOL := FALSE;      (* Low active flag [bool] *)
    bALM_DCBusLoad_LL_Act              : BOOL := FALSE;      (* Lo-Lo active flag [bool] *)
    bALM_DCBusLoad_Acked               : BOOL := TRUE;       (* Operator acknowledged flag [bool] *)
    iALM_DCBusLoad_Priority            : INT := 0;           (* 0=None,1=Crit,2=High,3=Med,4=Low [enum] *)
    (* ISA-18.2 Station Alarm Group: Subframe Datum Seating Force [kN] *)
    rALM_DatumForce_HH_Lim              : REAL := 0.0;        (* Hi-Hi trip setpoint [kN] *)
    rALM_DatumForce_H_Lim               : REAL := 0.0;        (* High advisory setpoint [kN] *)
    rALM_DatumForce_L_Lim               : REAL := 0.0;        (* Low advisory setpoint [kN] *)
    rALM_DatumForce_LL_Lim              : REAL := 0.0;        (* Lo-Lo trip setpoint [kN] *)
    rALM_DatumForce_Deadband            : REAL := 1.0;        (* Hysteresis recovery deadband [kN] *)
    rALM_DatumForce_DebTmr_ms           : REAL := 0.0;        (* On-delay alarm debounce timer [ms] *)
    bALM_DatumForce_HH_Act              : BOOL := FALSE;      (* Hi-Hi active flag [bool] *)
    bALM_DatumForce_H_Act               : BOOL := FALSE;      (* High active flag [bool] *)
    bALM_DatumForce_L_Act               : BOOL := FALSE;      (* Low active flag [bool] *)
    bALM_DatumForce_LL_Act              : BOOL := FALSE;      (* Lo-Lo active flag [bool] *)
    bALM_DatumForce_Acked               : BOOL := TRUE;       (* Operator acknowledged flag [bool] *)
    iALM_DatumForce_Priority            : INT := 0;           (* 0=None,1=Crit,2=High,3=Med,4=Low [enum] *)
    (* ISA-18.2 Station Alarm Group: Station Takt Cycle Overrun [ms] *)
    rALM_CycleTime_HH_Lim              : REAL := 0.0;        (* Hi-Hi trip setpoint [ms] *)
    rALM_CycleTime_H_Lim               : REAL := 0.0;        (* High advisory setpoint [ms] *)
    rALM_CycleTime_L_Lim               : REAL := 0.0;        (* Low advisory setpoint [ms] *)
    rALM_CycleTime_LL_Lim              : REAL := 0.0;        (* Lo-Lo trip setpoint [ms] *)
    rALM_CycleTime_Deadband            : REAL := 1.0;        (* Hysteresis recovery deadband [ms] *)
    rALM_CycleTime_DebTmr_ms           : REAL := 0.0;        (* On-delay alarm debounce timer [ms] *)
    bALM_CycleTime_HH_Act              : BOOL := FALSE;      (* Hi-Hi active flag [bool] *)
    bALM_CycleTime_H_Act               : BOOL := FALSE;      (* High active flag [bool] *)
    bALM_CycleTime_L_Act               : BOOL := FALSE;      (* Low active flag [bool] *)
    bALM_CycleTime_LL_Act              : BOOL := FALSE;      (* Lo-Lo active flag [bool] *)
    bALM_CycleTime_Acked               : BOOL := TRUE;       (* Operator acknowledged flag [bool] *)
    iALM_CycleTime_Priority            : INT := 0;           (* 0=None,1=Crit,2=High,3=Med,4=Low [enum] *)
    (* ISA-18.2 Station Alarm Group: State-Space Observer Residual [Nm] *)
    rALM_ObsResidual_HH_Lim              : REAL := 0.0;        (* Hi-Hi trip setpoint [Nm] *)
    rALM_ObsResidual_H_Lim               : REAL := 0.0;        (* High advisory setpoint [Nm] *)
    rALM_ObsResidual_L_Lim               : REAL := 0.0;        (* Low advisory setpoint [Nm] *)
    rALM_ObsResidual_LL_Lim              : REAL := 0.0;        (* Lo-Lo trip setpoint [Nm] *)
    rALM_ObsResidual_Deadband            : REAL := 1.0;        (* Hysteresis recovery deadband [Nm] *)
    rALM_ObsResidual_DebTmr_ms           : REAL := 0.0;        (* On-delay alarm debounce timer [ms] *)
    bALM_ObsResidual_HH_Act              : BOOL := FALSE;      (* Hi-Hi active flag [bool] *)
    bALM_ObsResidual_H_Act               : BOOL := FALSE;      (* High active flag [bool] *)
    bALM_ObsResidual_L_Act               : BOOL := FALSE;      (* Low active flag [bool] *)
    bALM_ObsResidual_LL_Act              : BOOL := FALSE;      (* Lo-Lo active flag [bool] *)
    bALM_ObsResidual_Acked               : BOOL := TRUE;       (* Operator acknowledged flag [bool] *)
    iALM_ObsResidual_Priority            : INT := 0;           (* 0=None,1=Crit,2=High,3=Med,4=Low [enum] *)
    (* ISA-18.2 Station Alarm Group: Subframe Diagonal Torque Twist [Nm] *)
    rALM_TwistImbal_HH_Lim              : REAL := 0.0;        (* Hi-Hi trip setpoint [Nm] *)
    rALM_TwistImbal_H_Lim               : REAL := 0.0;        (* High advisory setpoint [Nm] *)
    rALM_TwistImbal_L_Lim               : REAL := 0.0;        (* Low advisory setpoint [Nm] *)
    rALM_TwistImbal_LL_Lim              : REAL := 0.0;        (* Lo-Lo trip setpoint [Nm] *)
    rALM_TwistImbal_Deadband            : REAL := 1.0;        (* Hysteresis recovery deadband [Nm] *)
    rALM_TwistImbal_DebTmr_ms           : REAL := 0.0;        (* On-delay alarm debounce timer [ms] *)
    bALM_TwistImbal_HH_Act              : BOOL := FALSE;      (* Hi-Hi active flag [bool] *)
    bALM_TwistImbal_H_Act               : BOOL := FALSE;      (* High active flag [bool] *)
    bALM_TwistImbal_L_Act               : BOOL := FALSE;      (* Low active flag [bool] *)
    bALM_TwistImbal_LL_Act              : BOOL := FALSE;      (* Lo-Lo active flag [bool] *)
    bALM_TwistImbal_Acked               : BOOL := TRUE;       (* Operator acknowledged flag [bool] *)
    iALM_TwistImbal_Priority            : INT := 0;           (* 0=None,1=Crit,2=High,3=Med,4=Low [enum] *)
    (* ISA-18.2 Station Alarm Group: 2oo3 Redundant Sensor Triad Loss [cnt] *)
    rALM_TMR_Loss_HH_Lim              : REAL := 0.0;        (* Hi-Hi trip setpoint [cnt] *)
    rALM_TMR_Loss_H_Lim               : REAL := 0.0;        (* High advisory setpoint [cnt] *)
    rALM_TMR_Loss_L_Lim               : REAL := 0.0;        (* Low advisory setpoint [cnt] *)
    rALM_TMR_Loss_LL_Lim              : REAL := 0.0;        (* Lo-Lo trip setpoint [cnt] *)
    rALM_TMR_Loss_Deadband            : REAL := 1.0;        (* Hysteresis recovery deadband [cnt] *)
    rALM_TMR_Loss_DebTmr_ms           : REAL := 0.0;        (* On-delay alarm debounce timer [ms] *)
    bALM_TMR_Loss_HH_Act              : BOOL := FALSE;      (* Hi-Hi active flag [bool] *)
    bALM_TMR_Loss_H_Act               : BOOL := FALSE;      (* High active flag [bool] *)
    bALM_TMR_Loss_L_Act               : BOOL := FALSE;      (* Low active flag [bool] *)
    bALM_TMR_Loss_LL_Act              : BOOL := FALSE;      (* Lo-Lo active flag [bool] *)
    bALM_TMR_Loss_Acked               : BOOL := TRUE;       (* Operator acknowledged flag [bool] *)
    iALM_TMR_Loss_Priority            : INT := 0;           (* 0=None,1=Crit,2=High,3=Med,4=Low [enum] *)

    (* ISA-18.2 Spindle 1 Alarm Group *)
    rALM_Sp1_TorqDeb_ms         : REAL := 0.0;        (* Sp1 torque window alarm debounce [ms] *)
    rALM_Sp1_TempDeb_ms         : REAL := 0.0;        (* Sp1 stator overtemp debounce [ms] *)
    bALM_Sp1_OverTorque_HH      : BOOL := FALSE;      (* Sp1 Hi-Hi torque trip [bool] *)
    bALM_Sp1_UnderTorque_LL     : BOOL := FALSE;      (* Sp1 Lo-Lo torque trip [bool] *)
    bALM_Sp1_MotorOverTemp_H    : BOOL := FALSE;      (* Sp1 stator temp High alarm [bool] *)
    bALM_Sp1_MotorOverTemp_HH   : BOOL := FALSE;      (* Sp1 stator temp Hi-Hi trip [bool] *)
    bALM_Sp1_StickSlip_H        : BOOL := FALSE;      (* Sp1 stick-slip chatter alarm [bool] *)
    bALM_Sp1_VisionAlign_H      : BOOL := FALSE;      (* Sp1 socket vision offset alarm [bool] *)
    bALM_Sp1_Acked              : BOOL := TRUE;       (* Sp1 alarm acknowledge state [bool] *)
    (* ISA-18.2 Spindle 2 Alarm Group *)
    rALM_Sp2_TorqDeb_ms         : REAL := 0.0;        (* Sp2 torque window alarm debounce [ms] *)
    rALM_Sp2_TempDeb_ms         : REAL := 0.0;        (* Sp2 stator overtemp debounce [ms] *)
    bALM_Sp2_OverTorque_HH      : BOOL := FALSE;      (* Sp2 Hi-Hi torque trip [bool] *)
    bALM_Sp2_UnderTorque_LL     : BOOL := FALSE;      (* Sp2 Lo-Lo torque trip [bool] *)
    bALM_Sp2_MotorOverTemp_H    : BOOL := FALSE;      (* Sp2 stator temp High alarm [bool] *)
    bALM_Sp2_MotorOverTemp_HH   : BOOL := FALSE;      (* Sp2 stator temp Hi-Hi trip [bool] *)
    bALM_Sp2_StickSlip_H        : BOOL := FALSE;      (* Sp2 stick-slip chatter alarm [bool] *)
    bALM_Sp2_VisionAlign_H      : BOOL := FALSE;      (* Sp2 socket vision offset alarm [bool] *)
    bALM_Sp2_Acked              : BOOL := TRUE;       (* Sp2 alarm acknowledge state [bool] *)
    (* ISA-18.2 Spindle 3 Alarm Group *)
    rALM_Sp3_TorqDeb_ms         : REAL := 0.0;        (* Sp3 torque window alarm debounce [ms] *)
    rALM_Sp3_TempDeb_ms         : REAL := 0.0;        (* Sp3 stator overtemp debounce [ms] *)
    bALM_Sp3_OverTorque_HH      : BOOL := FALSE;      (* Sp3 Hi-Hi torque trip [bool] *)
    bALM_Sp3_UnderTorque_LL     : BOOL := FALSE;      (* Sp3 Lo-Lo torque trip [bool] *)
    bALM_Sp3_MotorOverTemp_H    : BOOL := FALSE;      (* Sp3 stator temp High alarm [bool] *)
    bALM_Sp3_MotorOverTemp_HH   : BOOL := FALSE;      (* Sp3 stator temp Hi-Hi trip [bool] *)
    bALM_Sp3_StickSlip_H        : BOOL := FALSE;      (* Sp3 stick-slip chatter alarm [bool] *)
    bALM_Sp3_VisionAlign_H      : BOOL := FALSE;      (* Sp3 socket vision offset alarm [bool] *)
    bALM_Sp3_Acked              : BOOL := TRUE;       (* Sp3 alarm acknowledge state [bool] *)
    (* ISA-18.2 Spindle 4 Alarm Group *)
    rALM_Sp4_TorqDeb_ms         : REAL := 0.0;        (* Sp4 torque window alarm debounce [ms] *)
    rALM_Sp4_TempDeb_ms         : REAL := 0.0;        (* Sp4 stator overtemp debounce [ms] *)
    bALM_Sp4_OverTorque_HH      : BOOL := FALSE;      (* Sp4 Hi-Hi torque trip [bool] *)
    bALM_Sp4_UnderTorque_LL     : BOOL := FALSE;      (* Sp4 Lo-Lo torque trip [bool] *)
    bALM_Sp4_MotorOverTemp_H    : BOOL := FALSE;      (* Sp4 stator temp High alarm [bool] *)
    bALM_Sp4_MotorOverTemp_HH   : BOOL := FALSE;      (* Sp4 stator temp Hi-Hi trip [bool] *)
    bALM_Sp4_StickSlip_H        : BOOL := FALSE;      (* Sp4 stick-slip chatter alarm [bool] *)
    bALM_Sp4_VisionAlign_H      : BOOL := FALSE;      (* Sp4 socket vision offset alarm [bool] *)
    bALM_Sp4_Acked              : BOOL := TRUE;       (* Sp4 alarm acknowledge state [bool] *)
    (* ISA-18.2 Spindle 5 Alarm Group *)
    rALM_Sp5_TorqDeb_ms         : REAL := 0.0;        (* Sp5 torque window alarm debounce [ms] *)
    rALM_Sp5_TempDeb_ms         : REAL := 0.0;        (* Sp5 stator overtemp debounce [ms] *)
    bALM_Sp5_OverTorque_HH      : BOOL := FALSE;      (* Sp5 Hi-Hi torque trip [bool] *)
    bALM_Sp5_UnderTorque_LL     : BOOL := FALSE;      (* Sp5 Lo-Lo torque trip [bool] *)
    bALM_Sp5_MotorOverTemp_H    : BOOL := FALSE;      (* Sp5 stator temp High alarm [bool] *)
    bALM_Sp5_MotorOverTemp_HH   : BOOL := FALSE;      (* Sp5 stator temp Hi-Hi trip [bool] *)
    bALM_Sp5_StickSlip_H        : BOOL := FALSE;      (* Sp5 stick-slip chatter alarm [bool] *)
    bALM_Sp5_VisionAlign_H      : BOOL := FALSE;      (* Sp5 socket vision offset alarm [bool] *)
    bALM_Sp5_Acked              : BOOL := TRUE;       (* Sp5 alarm acknowledge state [bool] *)
    (* ISA-18.2 Spindle 6 Alarm Group *)
    rALM_Sp6_TorqDeb_ms         : REAL := 0.0;        (* Sp6 torque window alarm debounce [ms] *)
    rALM_Sp6_TempDeb_ms         : REAL := 0.0;        (* Sp6 stator overtemp debounce [ms] *)
    bALM_Sp6_OverTorque_HH      : BOOL := FALSE;      (* Sp6 Hi-Hi torque trip [bool] *)
    bALM_Sp6_UnderTorque_LL     : BOOL := FALSE;      (* Sp6 Lo-Lo torque trip [bool] *)
    bALM_Sp6_MotorOverTemp_H    : BOOL := FALSE;      (* Sp6 stator temp High alarm [bool] *)
    bALM_Sp6_MotorOverTemp_HH   : BOOL := FALSE;      (* Sp6 stator temp Hi-Hi trip [bool] *)
    bALM_Sp6_StickSlip_H        : BOOL := FALSE;      (* Sp6 stick-slip chatter alarm [bool] *)
    bALM_Sp6_VisionAlign_H      : BOOL := FALSE;      (* Sp6 socket vision offset alarm [bool] *)
    bALM_Sp6_Acked              : BOOL := TRUE;       (* Sp6 alarm acknowledge state [bool] *)
    (* ISA-18.2 Spindle 7 Alarm Group *)
    rALM_Sp7_TorqDeb_ms         : REAL := 0.0;        (* Sp7 torque window alarm debounce [ms] *)
    rALM_Sp7_TempDeb_ms         : REAL := 0.0;        (* Sp7 stator overtemp debounce [ms] *)
    bALM_Sp7_OverTorque_HH      : BOOL := FALSE;      (* Sp7 Hi-Hi torque trip [bool] *)
    bALM_Sp7_UnderTorque_LL     : BOOL := FALSE;      (* Sp7 Lo-Lo torque trip [bool] *)
    bALM_Sp7_MotorOverTemp_H    : BOOL := FALSE;      (* Sp7 stator temp High alarm [bool] *)
    bALM_Sp7_MotorOverTemp_HH   : BOOL := FALSE;      (* Sp7 stator temp Hi-Hi trip [bool] *)
    bALM_Sp7_StickSlip_H        : BOOL := FALSE;      (* Sp7 stick-slip chatter alarm [bool] *)
    bALM_Sp7_VisionAlign_H      : BOOL := FALSE;      (* Sp7 socket vision offset alarm [bool] *)
    bALM_Sp7_Acked              : BOOL := TRUE;       (* Sp7 alarm acknowledge state [bool] *)
    (* ISA-18.2 Spindle 8 Alarm Group *)
    rALM_Sp8_TorqDeb_ms         : REAL := 0.0;        (* Sp8 torque window alarm debounce [ms] *)
    rALM_Sp8_TempDeb_ms         : REAL := 0.0;        (* Sp8 stator overtemp debounce [ms] *)
    bALM_Sp8_OverTorque_HH      : BOOL := FALSE;      (* Sp8 Hi-Hi torque trip [bool] *)
    bALM_Sp8_UnderTorque_LL     : BOOL := FALSE;      (* Sp8 Lo-Lo torque trip [bool] *)
    bALM_Sp8_MotorOverTemp_H    : BOOL := FALSE;      (* Sp8 stator temp High alarm [bool] *)
    bALM_Sp8_MotorOverTemp_HH   : BOOL := FALSE;      (* Sp8 stator temp Hi-Hi trip [bool] *)
    bALM_Sp8_StickSlip_H        : BOOL := FALSE;      (* Sp8 stick-slip chatter alarm [bool] *)
    bALM_Sp8_VisionAlign_H      : BOOL := FALSE;      (* Sp8 socket vision offset alarm [bool] *)
    bALM_Sp8_Acked              : BOOL := TRUE;       (* Sp8 alarm acknowledge state [bool] *)

    (* === 8. ISO 13849-1 Category 4 PL e SIF Internal Monitors === *)
    rSIF_EStop_Discrep_ms         : REAL := 0.0;        (* E-Stop Ch A/B discrepancy timer [ms] *)
    rSIF_LightCurt_Discrep_ms     : REAL := 0.0;        (* OSSD 1/2 discrepancy timer [ms] *)
    rSIF_Gate_Discrep_ms          : REAL := 0.0;        (* Guard lock Ch A/B discrepancy timer [ms] *)
    rSIF_TwoHand_Discrep_ms       : REAL := 0.0;        (* Two-hand Ch A/B discrepancy timer [ms] *)
    rSIF_SS1_RampTimer_ms         : REAL := 0.0;        (* Safe Stop 1 controlled ramp window [ms] *)
    rSIF_EDM_FeedbackTmr_ms       : REAL := 0.0;        (* Contactor EDM verification timer [ms] *)
    bSIF_EStop_DiscrepFault       : BOOL := FALSE;      (* Latched E-Stop cross-channel fault [bool] *)
    bSIF_LightCurt_DiscrepFault   : BOOL := FALSE;      (* Latched OSSD cross-channel fault [bool] *)
    bSIF_Gate_DiscrepFault        : BOOL := FALSE;      (* Latched Guard Lock discrepancy fault [bool] *)
    bSIF_TwoHand_DiscrepFault     : BOOL := FALSE;      (* Latched Two-hand discrepancy fault [bool] *)
    bSIF_EDM_Fault                : BOOL := FALSE;      (* Latched Contactor EDM weld fault [bool] *)
    bSIF_LatchedTrip              : BOOL := FALSE;      (* Latched Cat 4 PL e safety trip [bool] *)
    bSIF_ResetPrev                : BOOL := FALSE;      (* Previous scan manual safety reset [bool] *)
    bSIF_ResetRisingEdge          : BOOL := FALSE;      (* Qualified rising-edge reset pulse [bool] *)

    (* === 9. Rolling 50-Chassis SPC Capability Buffers (Spindles 1..8) === *)
    aSPC_Torque_Hist              : ARRAY[1..8, 1..50] OF REAL; (* 50-chassis final torque ring buffer [Nm] *)
    aSPC_Angle_Hist               : ARRAY[1..8, 1..50] OF REAL; (* 50-chassis final angle ring buffer [deg] *)
    aSPC_Clamp_Hist               : ARRAY[1..8, 1..50] OF REAL; (* 50-chassis clamp load ring buffer [kN] *)
    iSPC_WritePtr                 : INT := 1;           (* Circular buffer write index (1..50) [idx] *)
    iSPC_SampleCount              : INT := 0;           (* Valid samples in buffer (0..50) [cnt] *)
    bSPC_TriggerLogPrev           : BOOL := FALSE;      (* Edge detect for cycle completion logging [bool] *)
    rSPC_Sp1_MeanTorq_Nm        : REAL := 0.0;        (* Sp1 rolling mean torque Xbar [Nm] *)
    rSPC_Sp1_StdDevTorq_Nm      : REAL := 0.0;        (* Sp1 rolling sample sigma [Nm] *)
    rSPC_Sp1_Cp                 : REAL := 0.0;        (* Sp1 process potential Cp [idx] *)
    rSPC_Sp1_Cpk                : REAL := 0.0;        (* Sp1 process capability Cpk [idx] *)
    rSPC_Sp1_MeanAngle_deg      : REAL := 0.0;        (* Sp1 rolling mean angle [deg] *)
    rSPC_Sp1_MeanClamp_kN       : REAL := 0.0;        (* Sp1 rolling mean clamp load [kN] *)
    rSPC_Sp2_MeanTorq_Nm        : REAL := 0.0;        (* Sp2 rolling mean torque Xbar [Nm] *)
    rSPC_Sp2_StdDevTorq_Nm      : REAL := 0.0;        (* Sp2 rolling sample sigma [Nm] *)
    rSPC_Sp2_Cp                 : REAL := 0.0;        (* Sp2 process potential Cp [idx] *)
    rSPC_Sp2_Cpk                : REAL := 0.0;        (* Sp2 process capability Cpk [idx] *)
    rSPC_Sp2_MeanAngle_deg      : REAL := 0.0;        (* Sp2 rolling mean angle [deg] *)
    rSPC_Sp2_MeanClamp_kN       : REAL := 0.0;        (* Sp2 rolling mean clamp load [kN] *)
    rSPC_Sp3_MeanTorq_Nm        : REAL := 0.0;        (* Sp3 rolling mean torque Xbar [Nm] *)
    rSPC_Sp3_StdDevTorq_Nm      : REAL := 0.0;        (* Sp3 rolling sample sigma [Nm] *)
    rSPC_Sp3_Cp                 : REAL := 0.0;        (* Sp3 process potential Cp [idx] *)
    rSPC_Sp3_Cpk                : REAL := 0.0;        (* Sp3 process capability Cpk [idx] *)
    rSPC_Sp3_MeanAngle_deg      : REAL := 0.0;        (* Sp3 rolling mean angle [deg] *)
    rSPC_Sp3_MeanClamp_kN       : REAL := 0.0;        (* Sp3 rolling mean clamp load [kN] *)
    rSPC_Sp4_MeanTorq_Nm        : REAL := 0.0;        (* Sp4 rolling mean torque Xbar [Nm] *)
    rSPC_Sp4_StdDevTorq_Nm      : REAL := 0.0;        (* Sp4 rolling sample sigma [Nm] *)
    rSPC_Sp4_Cp                 : REAL := 0.0;        (* Sp4 process potential Cp [idx] *)
    rSPC_Sp4_Cpk                : REAL := 0.0;        (* Sp4 process capability Cpk [idx] *)
    rSPC_Sp4_MeanAngle_deg      : REAL := 0.0;        (* Sp4 rolling mean angle [deg] *)
    rSPC_Sp4_MeanClamp_kN       : REAL := 0.0;        (* Sp4 rolling mean clamp load [kN] *)
    rSPC_Sp5_MeanTorq_Nm        : REAL := 0.0;        (* Sp5 rolling mean torque Xbar [Nm] *)
    rSPC_Sp5_StdDevTorq_Nm      : REAL := 0.0;        (* Sp5 rolling sample sigma [Nm] *)
    rSPC_Sp5_Cp                 : REAL := 0.0;        (* Sp5 process potential Cp [idx] *)
    rSPC_Sp5_Cpk                : REAL := 0.0;        (* Sp5 process capability Cpk [idx] *)
    rSPC_Sp5_MeanAngle_deg      : REAL := 0.0;        (* Sp5 rolling mean angle [deg] *)
    rSPC_Sp5_MeanClamp_kN       : REAL := 0.0;        (* Sp5 rolling mean clamp load [kN] *)
    rSPC_Sp6_MeanTorq_Nm        : REAL := 0.0;        (* Sp6 rolling mean torque Xbar [Nm] *)
    rSPC_Sp6_StdDevTorq_Nm      : REAL := 0.0;        (* Sp6 rolling sample sigma [Nm] *)
    rSPC_Sp6_Cp                 : REAL := 0.0;        (* Sp6 process potential Cp [idx] *)
    rSPC_Sp6_Cpk                : REAL := 0.0;        (* Sp6 process capability Cpk [idx] *)
    rSPC_Sp6_MeanAngle_deg      : REAL := 0.0;        (* Sp6 rolling mean angle [deg] *)
    rSPC_Sp6_MeanClamp_kN       : REAL := 0.0;        (* Sp6 rolling mean clamp load [kN] *)
    rSPC_Sp7_MeanTorq_Nm        : REAL := 0.0;        (* Sp7 rolling mean torque Xbar [Nm] *)
    rSPC_Sp7_StdDevTorq_Nm      : REAL := 0.0;        (* Sp7 rolling sample sigma [Nm] *)
    rSPC_Sp7_Cp                 : REAL := 0.0;        (* Sp7 process potential Cp [idx] *)
    rSPC_Sp7_Cpk                : REAL := 0.0;        (* Sp7 process capability Cpk [idx] *)
    rSPC_Sp7_MeanAngle_deg      : REAL := 0.0;        (* Sp7 rolling mean angle [deg] *)
    rSPC_Sp7_MeanClamp_kN       : REAL := 0.0;        (* Sp7 rolling mean clamp load [kN] *)
    rSPC_Sp8_MeanTorq_Nm        : REAL := 0.0;        (* Sp8 rolling mean torque Xbar [Nm] *)
    rSPC_Sp8_StdDevTorq_Nm      : REAL := 0.0;        (* Sp8 rolling sample sigma [Nm] *)
    rSPC_Sp8_Cp                 : REAL := 0.0;        (* Sp8 process potential Cp [idx] *)
    rSPC_Sp8_Cpk                : REAL := 0.0;        (* Sp8 process capability Cpk [idx] *)
    rSPC_Sp8_MeanAngle_deg      : REAL := 0.0;        (* Sp8 rolling mean angle [deg] *)
    rSPC_Sp8_MeanClamp_kN       : REAL := 0.0;        (* Sp8 rolling mean clamp load [kN] *)
END_VAR

(* ============================================================================ *)
(* PHASE 0: COLD-START MATRIX, MPC WEIGHT & ALARM THRESHOLD INITIALIZATION      *)
(* ============================================================================ *)
IF rScanTime_ms > 0.1 THEN
    rDt_s := rScanTime_ms * 0.001;
ELSE
    rDt_s := 0.002;
END_IF;

IF NOT bInitialized THEN
    (* Populate 8x8 Coupled Subframe Torsional State-Space Matrices A, B, C, D, L_Obs *)
    (* Diagonal represents per-spindle joint stiffness retention; off-diagonal represents subframe cross-coupling *)
    aMat_A[1,1] := 0.9450; aMat_B[1,1] := 0.0550; aMat_C[1,1] := 1.0000; aMat_D[1,1] := 0.0120; aMat_L_Obs[1,1] := 0.3800;
    aMat_A[1,2] := 0.0085; aMat_B[1,2] := 0.0025; aMat_C[1,2] := 0.0000; aMat_D[1,2] := 0.0000; aMat_L_Obs[1,2] := 0.0250;
    aMat_A[1,3] := 0.0015; aMat_B[1,3] := 0.0005; aMat_C[1,3] := 0.0000; aMat_D[1,3] := 0.0000; aMat_L_Obs[1,3] := 0.0050;
    aMat_A[1,4] := 0.0015; aMat_B[1,4] := 0.0005; aMat_C[1,4] := 0.0000; aMat_D[1,4] := 0.0000; aMat_L_Obs[1,4] := 0.0050;
    aMat_A[1,5] := 0.0085; aMat_B[1,5] := 0.0025; aMat_C[1,5] := 0.0000; aMat_D[1,5] := 0.0000; aMat_L_Obs[1,5] := 0.0250;
    aMat_A[1,6] := 0.0015; aMat_B[1,6] := 0.0005; aMat_C[1,6] := 0.0000; aMat_D[1,6] := 0.0000; aMat_L_Obs[1,6] := 0.0050;
    aMat_A[1,7] := 0.0015; aMat_B[1,7] := 0.0005; aMat_C[1,7] := 0.0000; aMat_D[1,7] := 0.0000; aMat_L_Obs[1,7] := 0.0050;
    aMat_A[1,8] := 0.0015; aMat_B[1,8] := 0.0005; aMat_C[1,8] := 0.0000; aMat_D[1,8] := 0.0000; aMat_L_Obs[1,8] := 0.0050;
    aMat_A[2,1] := 0.0085; aMat_B[2,1] := 0.0025; aMat_C[2,1] := 0.0000; aMat_D[2,1] := 0.0000; aMat_L_Obs[2,1] := 0.0250;
    aMat_A[2,2] := 0.9450; aMat_B[2,2] := 0.0550; aMat_C[2,2] := 1.0000; aMat_D[2,2] := 0.0120; aMat_L_Obs[2,2] := 0.3800;
    aMat_A[2,3] := 0.0085; aMat_B[2,3] := 0.0025; aMat_C[2,3] := 0.0000; aMat_D[2,3] := 0.0000; aMat_L_Obs[2,3] := 0.0250;
    aMat_A[2,4] := 0.0015; aMat_B[2,4] := 0.0005; aMat_C[2,4] := 0.0000; aMat_D[2,4] := 0.0000; aMat_L_Obs[2,4] := 0.0050;
    aMat_A[2,5] := 0.0015; aMat_B[2,5] := 0.0005; aMat_C[2,5] := 0.0000; aMat_D[2,5] := 0.0000; aMat_L_Obs[2,5] := 0.0050;
    aMat_A[2,6] := 0.0085; aMat_B[2,6] := 0.0025; aMat_C[2,6] := 0.0000; aMat_D[2,6] := 0.0000; aMat_L_Obs[2,6] := 0.0250;
    aMat_A[2,7] := 0.0015; aMat_B[2,7] := 0.0005; aMat_C[2,7] := 0.0000; aMat_D[2,7] := 0.0000; aMat_L_Obs[2,7] := 0.0050;
    aMat_A[2,8] := 0.0015; aMat_B[2,8] := 0.0005; aMat_C[2,8] := 0.0000; aMat_D[2,8] := 0.0000; aMat_L_Obs[2,8] := 0.0050;
    aMat_A[3,1] := 0.0015; aMat_B[3,1] := 0.0005; aMat_C[3,1] := 0.0000; aMat_D[3,1] := 0.0000; aMat_L_Obs[3,1] := 0.0050;
    aMat_A[3,2] := 0.0085; aMat_B[3,2] := 0.0025; aMat_C[3,2] := 0.0000; aMat_D[3,2] := 0.0000; aMat_L_Obs[3,2] := 0.0250;
    aMat_A[3,3] := 0.9450; aMat_B[3,3] := 0.0550; aMat_C[3,3] := 1.0000; aMat_D[3,3] := 0.0120; aMat_L_Obs[3,3] := 0.3800;
    aMat_A[3,4] := 0.0085; aMat_B[3,4] := 0.0025; aMat_C[3,4] := 0.0000; aMat_D[3,4] := 0.0000; aMat_L_Obs[3,4] := 0.0250;
    aMat_A[3,5] := 0.0015; aMat_B[3,5] := 0.0005; aMat_C[3,5] := 0.0000; aMat_D[3,5] := 0.0000; aMat_L_Obs[3,5] := 0.0050;
    aMat_A[3,6] := 0.0015; aMat_B[3,6] := 0.0005; aMat_C[3,6] := 0.0000; aMat_D[3,6] := 0.0000; aMat_L_Obs[3,6] := 0.0050;
    aMat_A[3,7] := 0.0085; aMat_B[3,7] := 0.0025; aMat_C[3,7] := 0.0000; aMat_D[3,7] := 0.0000; aMat_L_Obs[3,7] := 0.0250;
    aMat_A[3,8] := 0.0015; aMat_B[3,8] := 0.0005; aMat_C[3,8] := 0.0000; aMat_D[3,8] := 0.0000; aMat_L_Obs[3,8] := 0.0050;
    aMat_A[4,1] := 0.0015; aMat_B[4,1] := 0.0005; aMat_C[4,1] := 0.0000; aMat_D[4,1] := 0.0000; aMat_L_Obs[4,1] := 0.0050;
    aMat_A[4,2] := 0.0015; aMat_B[4,2] := 0.0005; aMat_C[4,2] := 0.0000; aMat_D[4,2] := 0.0000; aMat_L_Obs[4,2] := 0.0050;
    aMat_A[4,3] := 0.0085; aMat_B[4,3] := 0.0025; aMat_C[4,3] := 0.0000; aMat_D[4,3] := 0.0000; aMat_L_Obs[4,3] := 0.0250;
    aMat_A[4,4] := 0.9450; aMat_B[4,4] := 0.0550; aMat_C[4,4] := 1.0000; aMat_D[4,4] := 0.0120; aMat_L_Obs[4,4] := 0.3800;
    aMat_A[4,5] := 0.0085; aMat_B[4,5] := 0.0025; aMat_C[4,5] := 0.0000; aMat_D[4,5] := 0.0000; aMat_L_Obs[4,5] := 0.0250;
    aMat_A[4,6] := 0.0015; aMat_B[4,6] := 0.0005; aMat_C[4,6] := 0.0000; aMat_D[4,6] := 0.0000; aMat_L_Obs[4,6] := 0.0050;
    aMat_A[4,7] := 0.0015; aMat_B[4,7] := 0.0005; aMat_C[4,7] := 0.0000; aMat_D[4,7] := 0.0000; aMat_L_Obs[4,7] := 0.0050;
    aMat_A[4,8] := 0.0085; aMat_B[4,8] := 0.0025; aMat_C[4,8] := 0.0000; aMat_D[4,8] := 0.0000; aMat_L_Obs[4,8] := 0.0250;
    aMat_A[5,1] := 0.0085; aMat_B[5,1] := 0.0025; aMat_C[5,1] := 0.0000; aMat_D[5,1] := 0.0000; aMat_L_Obs[5,1] := 0.0250;
    aMat_A[5,2] := 0.0015; aMat_B[5,2] := 0.0005; aMat_C[5,2] := 0.0000; aMat_D[5,2] := 0.0000; aMat_L_Obs[5,2] := 0.0050;
    aMat_A[5,3] := 0.0015; aMat_B[5,3] := 0.0005; aMat_C[5,3] := 0.0000; aMat_D[5,3] := 0.0000; aMat_L_Obs[5,3] := 0.0050;
    aMat_A[5,4] := 0.0085; aMat_B[5,4] := 0.0025; aMat_C[5,4] := 0.0000; aMat_D[5,4] := 0.0000; aMat_L_Obs[5,4] := 0.0250;
    aMat_A[5,5] := 0.9450; aMat_B[5,5] := 0.0550; aMat_C[5,5] := 1.0000; aMat_D[5,5] := 0.0120; aMat_L_Obs[5,5] := 0.3800;
    aMat_A[5,6] := 0.0085; aMat_B[5,6] := 0.0025; aMat_C[5,6] := 0.0000; aMat_D[5,6] := 0.0000; aMat_L_Obs[5,6] := 0.0250;
    aMat_A[5,7] := 0.0015; aMat_B[5,7] := 0.0005; aMat_C[5,7] := 0.0000; aMat_D[5,7] := 0.0000; aMat_L_Obs[5,7] := 0.0050;
    aMat_A[5,8] := 0.0015; aMat_B[5,8] := 0.0005; aMat_C[5,8] := 0.0000; aMat_D[5,8] := 0.0000; aMat_L_Obs[5,8] := 0.0050;
    aMat_A[6,1] := 0.0015; aMat_B[6,1] := 0.0005; aMat_C[6,1] := 0.0000; aMat_D[6,1] := 0.0000; aMat_L_Obs[6,1] := 0.0050;
    aMat_A[6,2] := 0.0085; aMat_B[6,2] := 0.0025; aMat_C[6,2] := 0.0000; aMat_D[6,2] := 0.0000; aMat_L_Obs[6,2] := 0.0250;
    aMat_A[6,3] := 0.0015; aMat_B[6,3] := 0.0005; aMat_C[6,3] := 0.0000; aMat_D[6,3] := 0.0000; aMat_L_Obs[6,3] := 0.0050;
    aMat_A[6,4] := 0.0015; aMat_B[6,4] := 0.0005; aMat_C[6,4] := 0.0000; aMat_D[6,4] := 0.0000; aMat_L_Obs[6,4] := 0.0050;
    aMat_A[6,5] := 0.0085; aMat_B[6,5] := 0.0025; aMat_C[6,5] := 0.0000; aMat_D[6,5] := 0.0000; aMat_L_Obs[6,5] := 0.0250;
    aMat_A[6,6] := 0.9450; aMat_B[6,6] := 0.0550; aMat_C[6,6] := 1.0000; aMat_D[6,6] := 0.0120; aMat_L_Obs[6,6] := 0.3800;
    aMat_A[6,7] := 0.0085; aMat_B[6,7] := 0.0025; aMat_C[6,7] := 0.0000; aMat_D[6,7] := 0.0000; aMat_L_Obs[6,7] := 0.0250;
    aMat_A[6,8] := 0.0015; aMat_B[6,8] := 0.0005; aMat_C[6,8] := 0.0000; aMat_D[6,8] := 0.0000; aMat_L_Obs[6,8] := 0.0050;
    aMat_A[7,1] := 0.0015; aMat_B[7,1] := 0.0005; aMat_C[7,1] := 0.0000; aMat_D[7,1] := 0.0000; aMat_L_Obs[7,1] := 0.0050;
    aMat_A[7,2] := 0.0015; aMat_B[7,2] := 0.0005; aMat_C[7,2] := 0.0000; aMat_D[7,2] := 0.0000; aMat_L_Obs[7,2] := 0.0050;
    aMat_A[7,3] := 0.0085; aMat_B[7,3] := 0.0025; aMat_C[7,3] := 0.0000; aMat_D[7,3] := 0.0000; aMat_L_Obs[7,3] := 0.0250;
    aMat_A[7,4] := 0.0015; aMat_B[7,4] := 0.0005; aMat_C[7,4] := 0.0000; aMat_D[7,4] := 0.0000; aMat_L_Obs[7,4] := 0.0050;
    aMat_A[7,5] := 0.0015; aMat_B[7,5] := 0.0005; aMat_C[7,5] := 0.0000; aMat_D[7,5] := 0.0000; aMat_L_Obs[7,5] := 0.0050;
    aMat_A[7,6] := 0.0085; aMat_B[7,6] := 0.0025; aMat_C[7,6] := 0.0000; aMat_D[7,6] := 0.0000; aMat_L_Obs[7,6] := 0.0250;
    aMat_A[7,7] := 0.9450; aMat_B[7,7] := 0.0550; aMat_C[7,7] := 1.0000; aMat_D[7,7] := 0.0120; aMat_L_Obs[7,7] := 0.3800;
    aMat_A[7,8] := 0.0085; aMat_B[7,8] := 0.0025; aMat_C[7,8] := 0.0000; aMat_D[7,8] := 0.0000; aMat_L_Obs[7,8] := 0.0250;
    aMat_A[8,1] := 0.0015; aMat_B[8,1] := 0.0005; aMat_C[8,1] := 0.0000; aMat_D[8,1] := 0.0000; aMat_L_Obs[8,1] := 0.0050;
    aMat_A[8,2] := 0.0015; aMat_B[8,2] := 0.0005; aMat_C[8,2] := 0.0000; aMat_D[8,2] := 0.0000; aMat_L_Obs[8,2] := 0.0050;
    aMat_A[8,3] := 0.0015; aMat_B[8,3] := 0.0005; aMat_C[8,3] := 0.0000; aMat_D[8,3] := 0.0000; aMat_L_Obs[8,3] := 0.0050;
    aMat_A[8,4] := 0.0085; aMat_B[8,4] := 0.0025; aMat_C[8,4] := 0.0000; aMat_D[8,4] := 0.0000; aMat_L_Obs[8,4] := 0.0250;
    aMat_A[8,5] := 0.0015; aMat_B[8,5] := 0.0005; aMat_C[8,5] := 0.0000; aMat_D[8,5] := 0.0000; aMat_L_Obs[8,5] := 0.0050;
    aMat_A[8,6] := 0.0015; aMat_B[8,6] := 0.0005; aMat_C[8,6] := 0.0000; aMat_D[8,6] := 0.0000; aMat_L_Obs[8,6] := 0.0050;
    aMat_A[8,7] := 0.0085; aMat_B[8,7] := 0.0025; aMat_C[8,7] := 0.0000; aMat_D[8,7] := 0.0000; aMat_L_Obs[8,7] := 0.0250;
    aMat_A[8,8] := 0.9450; aMat_B[8,8] := 0.0550; aMat_C[8,8] := 1.0000; aMat_D[8,8] := 0.0120; aMat_L_Obs[8,8] := 0.3800;

    (* Populate 8x8 MPC Quadratic Cost Matrices Q, R, P *)
    aMat_MPC_Q[1,1] := 12.500; aMat_MPC_R[1,1] := 0.3500; aMat_MPC_P[1,1] := 28.000;
    aMat_MPC_Q[1,2] := 0.4500; aMat_MPC_R[1,2] := 0.0000; aMat_MPC_P[1,2] := 0.9000;
    aMat_MPC_Q[1,3] := 1.2500; aMat_MPC_R[1,3] := 0.0000; aMat_MPC_P[1,3] := 2.5000;
    aMat_MPC_Q[1,4] := 0.4500; aMat_MPC_R[1,4] := 0.0000; aMat_MPC_P[1,4] := 0.9000;
    aMat_MPC_Q[1,5] := 1.2500; aMat_MPC_R[1,5] := 0.0000; aMat_MPC_P[1,5] := 2.5000;
    aMat_MPC_Q[1,6] := 0.4500; aMat_MPC_R[1,6] := 0.0000; aMat_MPC_P[1,6] := 0.9000;
    aMat_MPC_Q[1,7] := 1.2500; aMat_MPC_R[1,7] := 0.0000; aMat_MPC_P[1,7] := 2.5000;
    aMat_MPC_Q[1,8] := 0.4500; aMat_MPC_R[1,8] := 0.0000; aMat_MPC_P[1,8] := 0.9000;
    aMat_MPC_Q[2,1] := 0.4500; aMat_MPC_R[2,1] := 0.0000; aMat_MPC_P[2,1] := 0.9000;
    aMat_MPC_Q[2,2] := 12.500; aMat_MPC_R[2,2] := 0.3500; aMat_MPC_P[2,2] := 28.000;
    aMat_MPC_Q[2,3] := 0.4500; aMat_MPC_R[2,3] := 0.0000; aMat_MPC_P[2,3] := 0.9000;
    aMat_MPC_Q[2,4] := 1.2500; aMat_MPC_R[2,4] := 0.0000; aMat_MPC_P[2,4] := 2.5000;
    aMat_MPC_Q[2,5] := 0.4500; aMat_MPC_R[2,5] := 0.0000; aMat_MPC_P[2,5] := 0.9000;
    aMat_MPC_Q[2,6] := 1.2500; aMat_MPC_R[2,6] := 0.0000; aMat_MPC_P[2,6] := 2.5000;
    aMat_MPC_Q[2,7] := 0.4500; aMat_MPC_R[2,7] := 0.0000; aMat_MPC_P[2,7] := 0.9000;
    aMat_MPC_Q[2,8] := 1.2500; aMat_MPC_R[2,8] := 0.0000; aMat_MPC_P[2,8] := 2.5000;
    aMat_MPC_Q[3,1] := 1.2500; aMat_MPC_R[3,1] := 0.0000; aMat_MPC_P[3,1] := 2.5000;
    aMat_MPC_Q[3,2] := 0.4500; aMat_MPC_R[3,2] := 0.0000; aMat_MPC_P[3,2] := 0.9000;
    aMat_MPC_Q[3,3] := 12.500; aMat_MPC_R[3,3] := 0.3500; aMat_MPC_P[3,3] := 28.000;
    aMat_MPC_Q[3,4] := 0.4500; aMat_MPC_R[3,4] := 0.0000; aMat_MPC_P[3,4] := 0.9000;
    aMat_MPC_Q[3,5] := 1.2500; aMat_MPC_R[3,5] := 0.0000; aMat_MPC_P[3,5] := 2.5000;
    aMat_MPC_Q[3,6] := 0.4500; aMat_MPC_R[3,6] := 0.0000; aMat_MPC_P[3,6] := 0.9000;
    aMat_MPC_Q[3,7] := 1.2500; aMat_MPC_R[3,7] := 0.0000; aMat_MPC_P[3,7] := 2.5000;
    aMat_MPC_Q[3,8] := 0.4500; aMat_MPC_R[3,8] := 0.0000; aMat_MPC_P[3,8] := 0.9000;
    aMat_MPC_Q[4,1] := 0.4500; aMat_MPC_R[4,1] := 0.0000; aMat_MPC_P[4,1] := 0.9000;
    aMat_MPC_Q[4,2] := 1.2500; aMat_MPC_R[4,2] := 0.0000; aMat_MPC_P[4,2] := 2.5000;
    aMat_MPC_Q[4,3] := 0.4500; aMat_MPC_R[4,3] := 0.0000; aMat_MPC_P[4,3] := 0.9000;
    aMat_MPC_Q[4,4] := 12.500; aMat_MPC_R[4,4] := 0.3500; aMat_MPC_P[4,4] := 28.000;
    aMat_MPC_Q[4,5] := 0.4500; aMat_MPC_R[4,5] := 0.0000; aMat_MPC_P[4,5] := 0.9000;
    aMat_MPC_Q[4,6] := 1.2500; aMat_MPC_R[4,6] := 0.0000; aMat_MPC_P[4,6] := 2.5000;
    aMat_MPC_Q[4,7] := 0.4500; aMat_MPC_R[4,7] := 0.0000; aMat_MPC_P[4,7] := 0.9000;
    aMat_MPC_Q[4,8] := 1.2500; aMat_MPC_R[4,8] := 0.0000; aMat_MPC_P[4,8] := 2.5000;
    aMat_MPC_Q[5,1] := 1.2500; aMat_MPC_R[5,1] := 0.0000; aMat_MPC_P[5,1] := 2.5000;
    aMat_MPC_Q[5,2] := 0.4500; aMat_MPC_R[5,2] := 0.0000; aMat_MPC_P[5,2] := 0.9000;
    aMat_MPC_Q[5,3] := 1.2500; aMat_MPC_R[5,3] := 0.0000; aMat_MPC_P[5,3] := 2.5000;
    aMat_MPC_Q[5,4] := 0.4500; aMat_MPC_R[5,4] := 0.0000; aMat_MPC_P[5,4] := 0.9000;
    aMat_MPC_Q[5,5] := 12.500; aMat_MPC_R[5,5] := 0.3500; aMat_MPC_P[5,5] := 28.000;
    aMat_MPC_Q[5,6] := 0.4500; aMat_MPC_R[5,6] := 0.0000; aMat_MPC_P[5,6] := 0.9000;
    aMat_MPC_Q[5,7] := 1.2500; aMat_MPC_R[5,7] := 0.0000; aMat_MPC_P[5,7] := 2.5000;
    aMat_MPC_Q[5,8] := 0.4500; aMat_MPC_R[5,8] := 0.0000; aMat_MPC_P[5,8] := 0.9000;
    aMat_MPC_Q[6,1] := 0.4500; aMat_MPC_R[6,1] := 0.0000; aMat_MPC_P[6,1] := 0.9000;
    aMat_MPC_Q[6,2] := 1.2500; aMat_MPC_R[6,2] := 0.0000; aMat_MPC_P[6,2] := 2.5000;
    aMat_MPC_Q[6,3] := 0.4500; aMat_MPC_R[6,3] := 0.0000; aMat_MPC_P[6,3] := 0.9000;
    aMat_MPC_Q[6,4] := 1.2500; aMat_MPC_R[6,4] := 0.0000; aMat_MPC_P[6,4] := 2.5000;
    aMat_MPC_Q[6,5] := 0.4500; aMat_MPC_R[6,5] := 0.0000; aMat_MPC_P[6,5] := 0.9000;
    aMat_MPC_Q[6,6] := 12.500; aMat_MPC_R[6,6] := 0.3500; aMat_MPC_P[6,6] := 28.000;
    aMat_MPC_Q[6,7] := 0.4500; aMat_MPC_R[6,7] := 0.0000; aMat_MPC_P[6,7] := 0.9000;
    aMat_MPC_Q[6,8] := 1.2500; aMat_MPC_R[6,8] := 0.0000; aMat_MPC_P[6,8] := 2.5000;
    aMat_MPC_Q[7,1] := 1.2500; aMat_MPC_R[7,1] := 0.0000; aMat_MPC_P[7,1] := 2.5000;
    aMat_MPC_Q[7,2] := 0.4500; aMat_MPC_R[7,2] := 0.0000; aMat_MPC_P[7,2] := 0.9000;
    aMat_MPC_Q[7,3] := 1.2500; aMat_MPC_R[7,3] := 0.0000; aMat_MPC_P[7,3] := 2.5000;
    aMat_MPC_Q[7,4] := 0.4500; aMat_MPC_R[7,4] := 0.0000; aMat_MPC_P[7,4] := 0.9000;
    aMat_MPC_Q[7,5] := 1.2500; aMat_MPC_R[7,5] := 0.0000; aMat_MPC_P[7,5] := 2.5000;
    aMat_MPC_Q[7,6] := 0.4500; aMat_MPC_R[7,6] := 0.0000; aMat_MPC_P[7,6] := 0.9000;
    aMat_MPC_Q[7,7] := 12.500; aMat_MPC_R[7,7] := 0.3500; aMat_MPC_P[7,7] := 28.000;
    aMat_MPC_Q[7,8] := 0.4500; aMat_MPC_R[7,8] := 0.0000; aMat_MPC_P[7,8] := 0.9000;
    aMat_MPC_Q[8,1] := 0.4500; aMat_MPC_R[8,1] := 0.0000; aMat_MPC_P[8,1] := 0.9000;
    aMat_MPC_Q[8,2] := 1.2500; aMat_MPC_R[8,2] := 0.0000; aMat_MPC_P[8,2] := 2.5000;
    aMat_MPC_Q[8,3] := 0.4500; aMat_MPC_R[8,3] := 0.0000; aMat_MPC_P[8,3] := 0.9000;
    aMat_MPC_Q[8,4] := 1.2500; aMat_MPC_R[8,4] := 0.0000; aMat_MPC_P[8,4] := 2.5000;
    aMat_MPC_Q[8,5] := 0.4500; aMat_MPC_R[8,5] := 0.0000; aMat_MPC_P[8,5] := 0.9000;
    aMat_MPC_Q[8,6] := 1.2500; aMat_MPC_R[8,6] := 0.0000; aMat_MPC_P[8,6] := 2.5000;
    aMat_MPC_Q[8,7] := 0.4500; aMat_MPC_R[8,7] := 0.0000; aMat_MPC_P[8,7] := 0.9000;
    aMat_MPC_Q[8,8] := 12.500; aMat_MPC_R[8,8] := 0.3500; aMat_MPC_P[8,8] := 28.000;

    (* Initialize Station ISA-18.2 Alarm Trip Points & Deadbands *)
    rALM_ClampPress_HH_Lim := 210.0; rALM_ClampPress_H_Lim := 190.0; rALM_ClampPress_L_Lim := 145.0; rALM_ClampPress_LL_Lim := 130.0; rALM_ClampPress_Deadband := 3.0;
    rALM_SpindleTemp_HH_Lim := 85.0; rALM_SpindleTemp_H_Lim := 72.0; rALM_SpindleTemp_L_Lim := 10.0; rALM_SpindleTemp_LL_Lim := 5.0; rALM_SpindleTemp_Deadband := 2.0;
    rALM_DCBusLoad_HH_Lim := 95.0; rALM_DCBusLoad_H_Lim := 85.0; rALM_DCBusLoad_L_Lim := 5.0; rALM_DCBusLoad_LL_Lim := 0.0; rALM_DCBusLoad_Deadband := 2.5;
    rALM_DatumForce_HH_Lim := 45.0; rALM_DatumForce_H_Lim := 38.0; rALM_DatumForce_L_Lim := 18.0; rALM_DatumForce_LL_Lim := 12.0; rALM_DatumForce_Deadband := 1.5;
    rALM_CycleTime_HH_Lim := 15500.0; rALM_CycleTime_H_Lim := 14000.0; rALM_CycleTime_L_Lim := 0.0; rALM_CycleTime_LL_Lim := 0.0; rALM_CycleTime_Deadband := 200.0;
    rALM_ObsResidual_HH_Lim := 45.0; rALM_ObsResidual_H_Lim := 28.0; rALM_ObsResidual_L_Lim := 0.0; rALM_ObsResidual_LL_Lim := 0.0; rALM_ObsResidual_Deadband := 2.0;
    rALM_TwistImbal_HH_Lim := 35.0; rALM_TwistImbal_H_Lim := 22.0; rALM_TwistImbal_L_Lim := 0.0; rALM_TwistImbal_LL_Lim := 0.0; rALM_TwistImbal_Deadband := 1.5;
    rALM_TMR_Loss_HH_Lim := 2.0; rALM_TMR_Loss_H_Lim := 1.0; rALM_TMR_Loss_L_Lim := 0.0; rALM_TMR_Loss_LL_Lim := 0.0; rALM_TMR_Loss_Deadband := 0.1;

    (* Initialize 2oo3 Triad Discrepancy Tolerances *)
    rTMR_ClampPress_Tol  := 6.5;    (* Tolerance [bar] *)
    rTMR_SpindleTemp_Tol := 3.5;    (* Tolerance [deg C] *)
    rTMR_DCBusLoad_Tol   := 5.0;    (* Tolerance [%] *)
    rTMR_DatumForce_Tol  := 2.5;    (* Tolerance [kN] *)

    (* Zero-initialize State-Space, MPC & Rolling 50-Chassis SPC Buffers *)
    aVec_X[1] := 0.0; aVec_X_Next[1] := 0.0; aVec_U[1] := 0.0; aVec_Y_Hat[1] := 0.0; aMPC_U_Prev[1] := 0.0;
    aVec_X[2] := 0.0; aVec_X_Next[2] := 0.0; aVec_U[2] := 0.0; aVec_Y_Hat[2] := 0.0; aMPC_U_Prev[2] := 0.0;
    aVec_X[3] := 0.0; aVec_X_Next[3] := 0.0; aVec_U[3] := 0.0; aVec_Y_Hat[3] := 0.0; aMPC_U_Prev[3] := 0.0;
    aVec_X[4] := 0.0; aVec_X_Next[4] := 0.0; aVec_U[4] := 0.0; aVec_Y_Hat[4] := 0.0; aMPC_U_Prev[4] := 0.0;
    aVec_X[5] := 0.0; aVec_X_Next[5] := 0.0; aVec_U[5] := 0.0; aVec_Y_Hat[5] := 0.0; aMPC_U_Prev[5] := 0.0;
    aVec_X[6] := 0.0; aVec_X_Next[6] := 0.0; aVec_U[6] := 0.0; aVec_Y_Hat[6] := 0.0; aMPC_U_Prev[6] := 0.0;
    aVec_X[7] := 0.0; aVec_X_Next[7] := 0.0; aVec_U[7] := 0.0; aVec_Y_Hat[7] := 0.0; aMPC_U_Prev[7] := 0.0;
    aVec_X[8] := 0.0; aVec_X_Next[8] := 0.0; aVec_U[8] := 0.0; aVec_Y_Hat[8] := 0.0; aMPC_U_Prev[8] := 0.0;
    FOR iIdx := 1 TO 8 DO
        FOR jIdx := 1 TO 50 DO
            aSPC_Torque_Hist[iIdx, jIdx] := 0.0;
            aSPC_Angle_Hist[iIdx, jIdx]  := 0.0;
            aSPC_Clamp_Hist[iIdx, jIdx]  := 0.0;
        END_FOR;
    END_FOR;
    bInitialized := TRUE;
END_IF;

(* ============================================================================ *)
(* PHASE 1: MULTI-CHANNEL 2oo3 TMR SENSOR VOTING WITH DISCREPANCY TIMERS,       *)
(*          BUMPLESS DEGRADATION & VISION SOCKET ENGAGEMENT VERIFICATION        *)
(* ============================================================================ *)

(* --- 2oo3 TMR Triad: ClampPress [bar] (Range: 0.0..260.0 bar) --- *)
rTMR_ClampPress_PrevVoted := rTMR_ClampPress_Voted;
rTMR_ClampPress_DiffAB := ABS(rClampPress_ChA_bar - rClampPress_ChB_bar);
rTMR_ClampPress_DiffBC := ABS(rClampPress_ChB_bar - rClampPress_ChC_bar);
rTMR_ClampPress_DiffAC := ABS(rClampPress_ChA_bar - rClampPress_ChC_bar);

(* Out-of-range hardware wire-break / short-circuit channel qualification *)
IF (rClampPress_ChA_bar < 0.0) OR (rClampPress_ChA_bar > 260.0) THEN
    bTMR_ClampPress_FaultA := TRUE;
ELSE
    bTMR_ClampPress_FaultA := FALSE;
END_IF;
IF (rClampPress_ChB_bar < 0.0) OR (rClampPress_ChB_bar > 260.0) THEN
    bTMR_ClampPress_FaultB := TRUE;
ELSE
    bTMR_ClampPress_FaultB := FALSE;
END_IF;
IF (rClampPress_ChC_bar < 0.0) OR (rClampPress_ChC_bar > 260.0) THEN
    bTMR_ClampPress_FaultC := TRUE;
ELSE
    bTMR_ClampPress_FaultC := FALSE;
END_IF;

(* Pairwise discrepancy persistence timer [150.0 ms qualification] *)
IF (rTMR_ClampPress_DiffAB > rTMR_ClampPress_Tol) OR (rTMR_ClampPress_DiffBC > rTMR_ClampPress_Tol) OR (rTMR_ClampPress_DiffAC > rTMR_ClampPress_Tol) THEN
    rTMR_ClampPress_DiscrepTmr_ms := rTMR_ClampPress_DiscrepTmr_ms + rScanTime_ms;
ELSE
    IF rTMR_ClampPress_DiscrepTmr_ms > rScanTime_ms THEN
        rTMR_ClampPress_DiscrepTmr_ms := rTMR_ClampPress_DiscrepTmr_ms - rScanTime_ms;
    ELSE
        rTMR_ClampPress_DiscrepTmr_ms := 0.0;
    END_IF;
END_IF;

(* Outlier isolation after discrepancy persistence *)
IF rTMR_ClampPress_DiscrepTmr_ms >= 150.0 THEN
    IF (rTMR_ClampPress_DiffBC <= rTMR_ClampPress_Tol) AND (rTMR_ClampPress_DiffAB > rTMR_ClampPress_Tol) AND (rTMR_ClampPress_DiffAC > rTMR_ClampPress_Tol) THEN
        bTMR_ClampPress_FaultA := TRUE;
    END_IF;
    IF (rTMR_ClampPress_DiffAC <= rTMR_ClampPress_Tol) AND (rTMR_ClampPress_DiffAB > rTMR_ClampPress_Tol) AND (rTMR_ClampPress_DiffBC > rTMR_ClampPress_Tol) THEN
        bTMR_ClampPress_FaultB := TRUE;
    END_IF;
    IF (rTMR_ClampPress_DiffAB <= rTMR_ClampPress_Tol) AND (rTMR_ClampPress_DiffAC > rTMR_ClampPress_Tol) AND (rTMR_ClampPress_DiffBC > rTMR_ClampPress_Tol) THEN
        bTMR_ClampPress_FaultC := TRUE;
    END_IF;
END_IF;

(* 3oo3 Median / 2oo2 Mean / 1oo1 Bumpless Degradation Voting *)
IF (NOT bTMR_ClampPress_FaultA) AND (NOT bTMR_ClampPress_FaultB) AND (NOT bTMR_ClampPress_FaultC) THEN
    iTMR_ClampPress_Mode := 3;
    bTMR_ClampPress_Trip := FALSE;
    (* Exact 3-channel median selection *)
    IF ((rClampPress_ChA_bar >= rClampPress_ChB_bar) AND (rClampPress_ChA_bar <= rClampPress_ChC_bar)) OR ((rClampPress_ChA_bar <= rClampPress_ChB_bar) AND (rClampPress_ChA_bar >= rClampPress_ChC_bar)) THEN
        rTMR_ClampPress_Voted := rClampPress_ChA_bar;
    ELSIF ((rClampPress_ChB_bar >= rClampPress_ChA_bar) AND (rClampPress_ChB_bar <= rClampPress_ChC_bar)) OR ((rClampPress_ChB_bar <= rClampPress_ChA_bar) AND (rClampPress_ChB_bar >= rClampPress_ChC_bar)) THEN
        rTMR_ClampPress_Voted := rClampPress_ChB_bar;
    ELSE
        rTMR_ClampPress_Voted := rClampPress_ChC_bar;
    END_IF;
ELSIF (NOT bTMR_ClampPress_FaultA) AND (NOT bTMR_ClampPress_FaultB) AND bTMR_ClampPress_FaultC THEN
    iTMR_ClampPress_Mode := 2;
    bTMR_ClampPress_Trip := (rTMR_ClampPress_DiffAB > (rTMR_ClampPress_Tol * 1.5));
    rTMR_ClampPress_Voted := 0.5 * (rClampPress_ChA_bar + rClampPress_ChB_bar);
ELSIF (NOT bTMR_ClampPress_FaultA) AND bTMR_ClampPress_FaultB AND (NOT bTMR_ClampPress_FaultC) THEN
    iTMR_ClampPress_Mode := 2;
    bTMR_ClampPress_Trip := (rTMR_ClampPress_DiffAC > (rTMR_ClampPress_Tol * 1.5));
    rTMR_ClampPress_Voted := 0.5 * (rClampPress_ChA_bar + rClampPress_ChC_bar);
ELSIF bTMR_ClampPress_FaultA AND (NOT bTMR_ClampPress_FaultB) AND (NOT bTMR_ClampPress_FaultC) THEN
    iTMR_ClampPress_Mode := 2;
    bTMR_ClampPress_Trip := (rTMR_ClampPress_DiffBC > (rTMR_ClampPress_Tol * 1.5));
    rTMR_ClampPress_Voted := 0.5 * (rClampPress_ChB_bar + rClampPress_ChC_bar);
ELSIF (NOT bTMR_ClampPress_FaultA) AND bTMR_ClampPress_FaultB AND bTMR_ClampPress_FaultC THEN
    iTMR_ClampPress_Mode := 1;
    bTMR_ClampPress_Trip := FALSE;
    rTMR_ClampPress_Voted := (0.25 * rClampPress_ChA_bar) + (0.75 * rTMR_ClampPress_PrevVoted);
ELSIF bTMR_ClampPress_FaultA AND (NOT bTMR_ClampPress_FaultB) AND bTMR_ClampPress_FaultC THEN
    iTMR_ClampPress_Mode := 1;
    bTMR_ClampPress_Trip := FALSE;
    rTMR_ClampPress_Voted := (0.25 * rClampPress_ChB_bar) + (0.75 * rTMR_ClampPress_PrevVoted);
ELSIF bTMR_ClampPress_FaultA AND bTMR_ClampPress_FaultB AND (NOT bTMR_ClampPress_FaultC) THEN
    iTMR_ClampPress_Mode := 1;
    bTMR_ClampPress_Trip := FALSE;
    rTMR_ClampPress_Voted := (0.25 * rClampPress_ChC_bar) + (0.75 * rTMR_ClampPress_PrevVoted);
ELSE
    iTMR_ClampPress_Mode := 0;
    bTMR_ClampPress_Trip := TRUE;
    rTMR_ClampPress_Voted := rTMR_ClampPress_PrevVoted;
END_IF;

(* --- 2oo3 TMR Triad: SpindleTemp [deg C] (Range: -10.0..140.0 deg C) --- *)
rTMR_SpindleTemp_PrevVoted := rTMR_SpindleTemp_Voted;
rTMR_SpindleTemp_DiffAB := ABS(rSpindleTemp_ChA_degC - rSpindleTemp_ChB_degC);
rTMR_SpindleTemp_DiffBC := ABS(rSpindleTemp_ChB_degC - rSpindleTemp_ChC_degC);
rTMR_SpindleTemp_DiffAC := ABS(rSpindleTemp_ChA_degC - rSpindleTemp_ChC_degC);

(* Out-of-range hardware wire-break / short-circuit channel qualification *)
IF (rSpindleTemp_ChA_degC < -10.0) OR (rSpindleTemp_ChA_degC > 140.0) THEN
    bTMR_SpindleTemp_FaultA := TRUE;
ELSE
    bTMR_SpindleTemp_FaultA := FALSE;
END_IF;
IF (rSpindleTemp_ChB_degC < -10.0) OR (rSpindleTemp_ChB_degC > 140.0) THEN
    bTMR_SpindleTemp_FaultB := TRUE;
ELSE
    bTMR_SpindleTemp_FaultB := FALSE;
END_IF;
IF (rSpindleTemp_ChC_degC < -10.0) OR (rSpindleTemp_ChC_degC > 140.0) THEN
    bTMR_SpindleTemp_FaultC := TRUE;
ELSE
    bTMR_SpindleTemp_FaultC := FALSE;
END_IF;

(* Pairwise discrepancy persistence timer [200.0 ms qualification] *)
IF (rTMR_SpindleTemp_DiffAB > rTMR_SpindleTemp_Tol) OR (rTMR_SpindleTemp_DiffBC > rTMR_SpindleTemp_Tol) OR (rTMR_SpindleTemp_DiffAC > rTMR_SpindleTemp_Tol) THEN
    rTMR_SpindleTemp_DiscrepTmr_ms := rTMR_SpindleTemp_DiscrepTmr_ms + rScanTime_ms;
ELSE
    IF rTMR_SpindleTemp_DiscrepTmr_ms > rScanTime_ms THEN
        rTMR_SpindleTemp_DiscrepTmr_ms := rTMR_SpindleTemp_DiscrepTmr_ms - rScanTime_ms;
    ELSE
        rTMR_SpindleTemp_DiscrepTmr_ms := 0.0;
    END_IF;
END_IF;

(* Outlier isolation after discrepancy persistence *)
IF rTMR_SpindleTemp_DiscrepTmr_ms >= 200.0 THEN
    IF (rTMR_SpindleTemp_DiffBC <= rTMR_SpindleTemp_Tol) AND (rTMR_SpindleTemp_DiffAB > rTMR_SpindleTemp_Tol) AND (rTMR_SpindleTemp_DiffAC > rTMR_SpindleTemp_Tol) THEN
        bTMR_SpindleTemp_FaultA := TRUE;
    END_IF;
    IF (rTMR_SpindleTemp_DiffAC <= rTMR_SpindleTemp_Tol) AND (rTMR_SpindleTemp_DiffAB > rTMR_SpindleTemp_Tol) AND (rTMR_SpindleTemp_DiffBC > rTMR_SpindleTemp_Tol) THEN
        bTMR_SpindleTemp_FaultB := TRUE;
    END_IF;
    IF (rTMR_SpindleTemp_DiffAB <= rTMR_SpindleTemp_Tol) AND (rTMR_SpindleTemp_DiffAC > rTMR_SpindleTemp_Tol) AND (rTMR_SpindleTemp_DiffBC > rTMR_SpindleTemp_Tol) THEN
        bTMR_SpindleTemp_FaultC := TRUE;
    END_IF;
END_IF;

(* 3oo3 Median / 2oo2 Mean / 1oo1 Bumpless Degradation Voting *)
IF (NOT bTMR_SpindleTemp_FaultA) AND (NOT bTMR_SpindleTemp_FaultB) AND (NOT bTMR_SpindleTemp_FaultC) THEN
    iTMR_SpindleTemp_Mode := 3;
    bTMR_SpindleTemp_Trip := FALSE;
    (* Exact 3-channel median selection *)
    IF ((rSpindleTemp_ChA_degC >= rSpindleTemp_ChB_degC) AND (rSpindleTemp_ChA_degC <= rSpindleTemp_ChC_degC)) OR ((rSpindleTemp_ChA_degC <= rSpindleTemp_ChB_degC) AND (rSpindleTemp_ChA_degC >= rSpindleTemp_ChC_degC)) THEN
        rTMR_SpindleTemp_Voted := rSpindleTemp_ChA_degC;
    ELSIF ((rSpindleTemp_ChB_degC >= rSpindleTemp_ChA_degC) AND (rSpindleTemp_ChB_degC <= rSpindleTemp_ChC_degC)) OR ((rSpindleTemp_ChB_degC <= rSpindleTemp_ChA_degC) AND (rSpindleTemp_ChB_degC >= rSpindleTemp_ChC_degC)) THEN
        rTMR_SpindleTemp_Voted := rSpindleTemp_ChB_degC;
    ELSE
        rTMR_SpindleTemp_Voted := rSpindleTemp_ChC_degC;
    END_IF;
ELSIF (NOT bTMR_SpindleTemp_FaultA) AND (NOT bTMR_SpindleTemp_FaultB) AND bTMR_SpindleTemp_FaultC THEN
    iTMR_SpindleTemp_Mode := 2;
    bTMR_SpindleTemp_Trip := (rTMR_SpindleTemp_DiffAB > (rTMR_SpindleTemp_Tol * 1.5));
    rTMR_SpindleTemp_Voted := 0.5 * (rSpindleTemp_ChA_degC + rSpindleTemp_ChB_degC);
ELSIF (NOT bTMR_SpindleTemp_FaultA) AND bTMR_SpindleTemp_FaultB AND (NOT bTMR_SpindleTemp_FaultC) THEN
    iTMR_SpindleTemp_Mode := 2;
    bTMR_SpindleTemp_Trip := (rTMR_SpindleTemp_DiffAC > (rTMR_SpindleTemp_Tol * 1.5));
    rTMR_SpindleTemp_Voted := 0.5 * (rSpindleTemp_ChA_degC + rSpindleTemp_ChC_degC);
ELSIF bTMR_SpindleTemp_FaultA AND (NOT bTMR_SpindleTemp_FaultB) AND (NOT bTMR_SpindleTemp_FaultC) THEN
    iTMR_SpindleTemp_Mode := 2;
    bTMR_SpindleTemp_Trip := (rTMR_SpindleTemp_DiffBC > (rTMR_SpindleTemp_Tol * 1.5));
    rTMR_SpindleTemp_Voted := 0.5 * (rSpindleTemp_ChB_degC + rSpindleTemp_ChC_degC);
ELSIF (NOT bTMR_SpindleTemp_FaultA) AND bTMR_SpindleTemp_FaultB AND bTMR_SpindleTemp_FaultC THEN
    iTMR_SpindleTemp_Mode := 1;
    bTMR_SpindleTemp_Trip := FALSE;
    rTMR_SpindleTemp_Voted := (0.25 * rSpindleTemp_ChA_degC) + (0.75 * rTMR_SpindleTemp_PrevVoted);
ELSIF bTMR_SpindleTemp_FaultA AND (NOT bTMR_SpindleTemp_FaultB) AND bTMR_SpindleTemp_FaultC THEN
    iTMR_SpindleTemp_Mode := 1;
    bTMR_SpindleTemp_Trip := FALSE;
    rTMR_SpindleTemp_Voted := (0.25 * rSpindleTemp_ChB_degC) + (0.75 * rTMR_SpindleTemp_PrevVoted);
ELSIF bTMR_SpindleTemp_FaultA AND bTMR_SpindleTemp_FaultB AND (NOT bTMR_SpindleTemp_FaultC) THEN
    iTMR_SpindleTemp_Mode := 1;
    bTMR_SpindleTemp_Trip := FALSE;
    rTMR_SpindleTemp_Voted := (0.25 * rSpindleTemp_ChC_degC) + (0.75 * rTMR_SpindleTemp_PrevVoted);
ELSE
    iTMR_SpindleTemp_Mode := 0;
    bTMR_SpindleTemp_Trip := TRUE;
    rTMR_SpindleTemp_Voted := rTMR_SpindleTemp_PrevVoted;
END_IF;

(* --- 2oo3 TMR Triad: DCBusLoad [%] (Range: 0.0..125.0 %) --- *)
rTMR_DCBusLoad_PrevVoted := rTMR_DCBusLoad_Voted;
rTMR_DCBusLoad_DiffAB := ABS(rDCBusLoad_ChA_pct - rDCBusLoad_ChB_pct);
rTMR_DCBusLoad_DiffBC := ABS(rDCBusLoad_ChB_pct - rDCBusLoad_ChC_pct);
rTMR_DCBusLoad_DiffAC := ABS(rDCBusLoad_ChA_pct - rDCBusLoad_ChC_pct);

(* Out-of-range hardware wire-break / short-circuit channel qualification *)
IF (rDCBusLoad_ChA_pct < 0.0) OR (rDCBusLoad_ChA_pct > 125.0) THEN
    bTMR_DCBusLoad_FaultA := TRUE;
ELSE
    bTMR_DCBusLoad_FaultA := FALSE;
END_IF;
IF (rDCBusLoad_ChB_pct < 0.0) OR (rDCBusLoad_ChB_pct > 125.0) THEN
    bTMR_DCBusLoad_FaultB := TRUE;
ELSE
    bTMR_DCBusLoad_FaultB := FALSE;
END_IF;
IF (rDCBusLoad_ChC_pct < 0.0) OR (rDCBusLoad_ChC_pct > 125.0) THEN
    bTMR_DCBusLoad_FaultC := TRUE;
ELSE
    bTMR_DCBusLoad_FaultC := FALSE;
END_IF;

(* Pairwise discrepancy persistence timer [120.0 ms qualification] *)
IF (rTMR_DCBusLoad_DiffAB > rTMR_DCBusLoad_Tol) OR (rTMR_DCBusLoad_DiffBC > rTMR_DCBusLoad_Tol) OR (rTMR_DCBusLoad_DiffAC > rTMR_DCBusLoad_Tol) THEN
    rTMR_DCBusLoad_DiscrepTmr_ms := rTMR_DCBusLoad_DiscrepTmr_ms + rScanTime_ms;
ELSE
    IF rTMR_DCBusLoad_DiscrepTmr_ms > rScanTime_ms THEN
        rTMR_DCBusLoad_DiscrepTmr_ms := rTMR_DCBusLoad_DiscrepTmr_ms - rScanTime_ms;
    ELSE
        rTMR_DCBusLoad_DiscrepTmr_ms := 0.0;
    END_IF;
END_IF;

(* Outlier isolation after discrepancy persistence *)
IF rTMR_DCBusLoad_DiscrepTmr_ms >= 120.0 THEN
    IF (rTMR_DCBusLoad_DiffBC <= rTMR_DCBusLoad_Tol) AND (rTMR_DCBusLoad_DiffAB > rTMR_DCBusLoad_Tol) AND (rTMR_DCBusLoad_DiffAC > rTMR_DCBusLoad_Tol) THEN
        bTMR_DCBusLoad_FaultA := TRUE;
    END_IF;
    IF (rTMR_DCBusLoad_DiffAC <= rTMR_DCBusLoad_Tol) AND (rTMR_DCBusLoad_DiffAB > rTMR_DCBusLoad_Tol) AND (rTMR_DCBusLoad_DiffBC > rTMR_DCBusLoad_Tol) THEN
        bTMR_DCBusLoad_FaultB := TRUE;
    END_IF;
    IF (rTMR_DCBusLoad_DiffAB <= rTMR_DCBusLoad_Tol) AND (rTMR_DCBusLoad_DiffAC > rTMR_DCBusLoad_Tol) AND (rTMR_DCBusLoad_DiffBC > rTMR_DCBusLoad_Tol) THEN
        bTMR_DCBusLoad_FaultC := TRUE;
    END_IF;
END_IF;

(* 3oo3 Median / 2oo2 Mean / 1oo1 Bumpless Degradation Voting *)
IF (NOT bTMR_DCBusLoad_FaultA) AND (NOT bTMR_DCBusLoad_FaultB) AND (NOT bTMR_DCBusLoad_FaultC) THEN
    iTMR_DCBusLoad_Mode := 3;
    bTMR_DCBusLoad_Trip := FALSE;
    (* Exact 3-channel median selection *)
    IF ((rDCBusLoad_ChA_pct >= rDCBusLoad_ChB_pct) AND (rDCBusLoad_ChA_pct <= rDCBusLoad_ChC_pct)) OR ((rDCBusLoad_ChA_pct <= rDCBusLoad_ChB_pct) AND (rDCBusLoad_ChA_pct >= rDCBusLoad_ChC_pct)) THEN
        rTMR_DCBusLoad_Voted := rDCBusLoad_ChA_pct;
    ELSIF ((rDCBusLoad_ChB_pct >= rDCBusLoad_ChA_pct) AND (rDCBusLoad_ChB_pct <= rDCBusLoad_ChC_pct)) OR ((rDCBusLoad_ChB_pct <= rDCBusLoad_ChA_pct) AND (rDCBusLoad_ChB_pct >= rDCBusLoad_ChC_pct)) THEN
        rTMR_DCBusLoad_Voted := rDCBusLoad_ChB_pct;
    ELSE
        rTMR_DCBusLoad_Voted := rDCBusLoad_ChC_pct;
    END_IF;
ELSIF (NOT bTMR_DCBusLoad_FaultA) AND (NOT bTMR_DCBusLoad_FaultB) AND bTMR_DCBusLoad_FaultC THEN
    iTMR_DCBusLoad_Mode := 2;
    bTMR_DCBusLoad_Trip := (rTMR_DCBusLoad_DiffAB > (rTMR_DCBusLoad_Tol * 1.5));
    rTMR_DCBusLoad_Voted := 0.5 * (rDCBusLoad_ChA_pct + rDCBusLoad_ChB_pct);
ELSIF (NOT bTMR_DCBusLoad_FaultA) AND bTMR_DCBusLoad_FaultB AND (NOT bTMR_DCBusLoad_FaultC) THEN
    iTMR_DCBusLoad_Mode := 2;
    bTMR_DCBusLoad_Trip := (rTMR_DCBusLoad_DiffAC > (rTMR_DCBusLoad_Tol * 1.5));
    rTMR_DCBusLoad_Voted := 0.5 * (rDCBusLoad_ChA_pct + rDCBusLoad_ChC_pct);
ELSIF bTMR_DCBusLoad_FaultA AND (NOT bTMR_DCBusLoad_FaultB) AND (NOT bTMR_DCBusLoad_FaultC) THEN
    iTMR_DCBusLoad_Mode := 2;
    bTMR_DCBusLoad_Trip := (rTMR_DCBusLoad_DiffBC > (rTMR_DCBusLoad_Tol * 1.5));
    rTMR_DCBusLoad_Voted := 0.5 * (rDCBusLoad_ChB_pct + rDCBusLoad_ChC_pct);
ELSIF (NOT bTMR_DCBusLoad_FaultA) AND bTMR_DCBusLoad_FaultB AND bTMR_DCBusLoad_FaultC THEN
    iTMR_DCBusLoad_Mode := 1;
    bTMR_DCBusLoad_Trip := FALSE;
    rTMR_DCBusLoad_Voted := (0.25 * rDCBusLoad_ChA_pct) + (0.75 * rTMR_DCBusLoad_PrevVoted);
ELSIF bTMR_DCBusLoad_FaultA AND (NOT bTMR_DCBusLoad_FaultB) AND bTMR_DCBusLoad_FaultC THEN
    iTMR_DCBusLoad_Mode := 1;
    bTMR_DCBusLoad_Trip := FALSE;
    rTMR_DCBusLoad_Voted := (0.25 * rDCBusLoad_ChB_pct) + (0.75 * rTMR_DCBusLoad_PrevVoted);
ELSIF bTMR_DCBusLoad_FaultA AND bTMR_DCBusLoad_FaultB AND (NOT bTMR_DCBusLoad_FaultC) THEN
    iTMR_DCBusLoad_Mode := 1;
    bTMR_DCBusLoad_Trip := FALSE;
    rTMR_DCBusLoad_Voted := (0.25 * rDCBusLoad_ChC_pct) + (0.75 * rTMR_DCBusLoad_PrevVoted);
ELSE
    iTMR_DCBusLoad_Mode := 0;
    bTMR_DCBusLoad_Trip := TRUE;
    rTMR_DCBusLoad_Voted := rTMR_DCBusLoad_PrevVoted;
END_IF;

(* --- 2oo3 TMR Triad: DatumForce [kN] (Range: 0.0..65.0 kN) --- *)
rTMR_DatumForce_PrevVoted := rTMR_DatumForce_Voted;
rTMR_DatumForce_DiffAB := ABS(rDatumForce_ChA_kN - rDatumForce_ChB_kN);
rTMR_DatumForce_DiffBC := ABS(rDatumForce_ChB_kN - rDatumForce_ChC_kN);
rTMR_DatumForce_DiffAC := ABS(rDatumForce_ChA_kN - rDatumForce_ChC_kN);

(* Out-of-range hardware wire-break / short-circuit channel qualification *)
IF (rDatumForce_ChA_kN < 0.0) OR (rDatumForce_ChA_kN > 65.0) THEN
    bTMR_DatumForce_FaultA := TRUE;
ELSE
    bTMR_DatumForce_FaultA := FALSE;
END_IF;
IF (rDatumForce_ChB_kN < 0.0) OR (rDatumForce_ChB_kN > 65.0) THEN
    bTMR_DatumForce_FaultB := TRUE;
ELSE
    bTMR_DatumForce_FaultB := FALSE;
END_IF;
IF (rDatumForce_ChC_kN < 0.0) OR (rDatumForce_ChC_kN > 65.0) THEN
    bTMR_DatumForce_FaultC := TRUE;
ELSE
    bTMR_DatumForce_FaultC := FALSE;
END_IF;

(* Pairwise discrepancy persistence timer [150.0 ms qualification] *)
IF (rTMR_DatumForce_DiffAB > rTMR_DatumForce_Tol) OR (rTMR_DatumForce_DiffBC > rTMR_DatumForce_Tol) OR (rTMR_DatumForce_DiffAC > rTMR_DatumForce_Tol) THEN
    rTMR_DatumForce_DiscrepTmr_ms := rTMR_DatumForce_DiscrepTmr_ms + rScanTime_ms;
ELSE
    IF rTMR_DatumForce_DiscrepTmr_ms > rScanTime_ms THEN
        rTMR_DatumForce_DiscrepTmr_ms := rTMR_DatumForce_DiscrepTmr_ms - rScanTime_ms;
    ELSE
        rTMR_DatumForce_DiscrepTmr_ms := 0.0;
    END_IF;
END_IF;

(* Outlier isolation after discrepancy persistence *)
IF rTMR_DatumForce_DiscrepTmr_ms >= 150.0 THEN
    IF (rTMR_DatumForce_DiffBC <= rTMR_DatumForce_Tol) AND (rTMR_DatumForce_DiffAB > rTMR_DatumForce_Tol) AND (rTMR_DatumForce_DiffAC > rTMR_DatumForce_Tol) THEN
        bTMR_DatumForce_FaultA := TRUE;
    END_IF;
    IF (rTMR_DatumForce_DiffAC <= rTMR_DatumForce_Tol) AND (rTMR_DatumForce_DiffAB > rTMR_DatumForce_Tol) AND (rTMR_DatumForce_DiffBC > rTMR_DatumForce_Tol) THEN
        bTMR_DatumForce_FaultB := TRUE;
    END_IF;
    IF (rTMR_DatumForce_DiffAB <= rTMR_DatumForce_Tol) AND (rTMR_DatumForce_DiffAC > rTMR_DatumForce_Tol) AND (rTMR_DatumForce_DiffBC > rTMR_DatumForce_Tol) THEN
        bTMR_DatumForce_FaultC := TRUE;
    END_IF;
END_IF;

(* 3oo3 Median / 2oo2 Mean / 1oo1 Bumpless Degradation Voting *)
IF (NOT bTMR_DatumForce_FaultA) AND (NOT bTMR_DatumForce_FaultB) AND (NOT bTMR_DatumForce_FaultC) THEN
    iTMR_DatumForce_Mode := 3;
    bTMR_DatumForce_Trip := FALSE;
    (* Exact 3-channel median selection *)
    IF ((rDatumForce_ChA_kN >= rDatumForce_ChB_kN) AND (rDatumForce_ChA_kN <= rDatumForce_ChC_kN)) OR ((rDatumForce_ChA_kN <= rDatumForce_ChB_kN) AND (rDatumForce_ChA_kN >= rDatumForce_ChC_kN)) THEN
        rTMR_DatumForce_Voted := rDatumForce_ChA_kN;
    ELSIF ((rDatumForce_ChB_kN >= rDatumForce_ChA_kN) AND (rDatumForce_ChB_kN <= rDatumForce_ChC_kN)) OR ((rDatumForce_ChB_kN <= rDatumForce_ChA_kN) AND (rDatumForce_ChB_kN >= rDatumForce_ChC_kN)) THEN
        rTMR_DatumForce_Voted := rDatumForce_ChB_kN;
    ELSE
        rTMR_DatumForce_Voted := rDatumForce_ChC_kN;
    END_IF;
ELSIF (NOT bTMR_DatumForce_FaultA) AND (NOT bTMR_DatumForce_FaultB) AND bTMR_DatumForce_FaultC THEN
    iTMR_DatumForce_Mode := 2;
    bTMR_DatumForce_Trip := (rTMR_DatumForce_DiffAB > (rTMR_DatumForce_Tol * 1.5));
    rTMR_DatumForce_Voted := 0.5 * (rDatumForce_ChA_kN + rDatumForce_ChB_kN);
ELSIF (NOT bTMR_DatumForce_FaultA) AND bTMR_DatumForce_FaultB AND (NOT bTMR_DatumForce_FaultC) THEN
    iTMR_DatumForce_Mode := 2;
    bTMR_DatumForce_Trip := (rTMR_DatumForce_DiffAC > (rTMR_DatumForce_Tol * 1.5));
    rTMR_DatumForce_Voted := 0.5 * (rDatumForce_ChA_kN + rDatumForce_ChC_kN);
ELSIF bTMR_DatumForce_FaultA AND (NOT bTMR_DatumForce_FaultB) AND (NOT bTMR_DatumForce_FaultC) THEN
    iTMR_DatumForce_Mode := 2;
    bTMR_DatumForce_Trip := (rTMR_DatumForce_DiffBC > (rTMR_DatumForce_Tol * 1.5));
    rTMR_DatumForce_Voted := 0.5 * (rDatumForce_ChB_kN + rDatumForce_ChC_kN);
ELSIF (NOT bTMR_DatumForce_FaultA) AND bTMR_DatumForce_FaultB AND bTMR_DatumForce_FaultC THEN
    iTMR_DatumForce_Mode := 1;
    bTMR_DatumForce_Trip := FALSE;
    rTMR_DatumForce_Voted := (0.25 * rDatumForce_ChA_kN) + (0.75 * rTMR_DatumForce_PrevVoted);
ELSIF bTMR_DatumForce_FaultA AND (NOT bTMR_DatumForce_FaultB) AND bTMR_DatumForce_FaultC THEN
    iTMR_DatumForce_Mode := 1;
    bTMR_DatumForce_Trip := FALSE;
    rTMR_DatumForce_Voted := (0.25 * rDatumForce_ChB_kN) + (0.75 * rTMR_DatumForce_PrevVoted);
ELSIF bTMR_DatumForce_FaultA AND bTMR_DatumForce_FaultB AND (NOT bTMR_DatumForce_FaultC) THEN
    iTMR_DatumForce_Mode := 1;
    bTMR_DatumForce_Trip := FALSE;
    rTMR_DatumForce_Voted := (0.25 * rDatumForce_ChC_kN) + (0.75 * rTMR_DatumForce_PrevVoted);
ELSE
    iTMR_DatumForce_Mode := 0;
    bTMR_DatumForce_Trip := TRUE;
    rTMR_DatumForce_Voted := rTMR_DatumForce_PrevVoted;
END_IF;

(* --- Per-Spindle (1..8) 2oo3 Digital Torque/Angle Resolver Verification & Vision Socket Check --- *)
(* Spindle 1: Torque 2oo3 Voting (Primary Strain Gauge, Secondary Check Transducer, Motor Iq Torque) [Nm] *)
IF (ABS(rSp1_TorquePri_Nm - rSp1_TorqueSec_Nm) > 8.5) OR (ABS(rSp1_TorqueSec_Nm - rSp1_TorqueObsMotor_Nm) > 14.0) OR (ABS(rSp1_TorquePri_Nm - rSp1_TorqueObsMotor_Nm) > 14.0) THEN
    rSp1_Torq_DiscrepTmr_ms := rSp1_Torq_DiscrepTmr_ms + rScanTime_ms;
ELSE
    rSp1_Torq_DiscrepTmr_ms := 0.0;
END_IF;
IF (rSp1_TorquePri_Nm < -20.0) OR (rSp1_TorquePri_Nm > 460.0) THEN
    iSp1_Torq_TMR_Mode := 2;
    IF (rSp1_TorqueSec_Nm >= -20.0) AND (rSp1_TorqueSec_Nm <= 460.0) THEN
        rSp1_Torq_Voted_Nm := (0.70 * rSp1_TorqueSec_Nm) + (0.30 * rSp1_TorqueObsMotor_Nm);
        bSp1_Torq_TMR_Trip := (ABS(rSp1_TorqueSec_Nm - rSp1_TorqueObsMotor_Nm) > 22.0) AND (rSp1_Torq_DiscrepTmr_ms > 40.0);
    ELSE
        iSp1_Torq_TMR_Mode := 0;
        bSp1_Torq_TMR_Trip := TRUE;
        rSp1_Torq_Voted_Nm := rSp1_TorqueObsMotor_Nm;
    END_IF;
ELSIF (rSp1_TorqueSec_Nm < -20.0) OR (rSp1_TorqueSec_Nm > 460.0) THEN
    iSp1_Torq_TMR_Mode := 2;
    rSp1_Torq_Voted_Nm := (0.70 * rSp1_TorquePri_Nm) + (0.30 * rSp1_TorqueObsMotor_Nm);
    bSp1_Torq_TMR_Trip := (ABS(rSp1_TorquePri_Nm - rSp1_TorqueObsMotor_Nm) > 22.0) AND (rSp1_Torq_DiscrepTmr_ms > 40.0);
ELSE
    iSp1_Torq_TMR_Mode := 3;
    (* 2oo3 median across Primary, Secondary, and Motor-Iq torque channels [Nm] *)
    IF ((rSp1_TorquePri_Nm >= rSp1_TorqueSec_Nm) AND (rSp1_TorquePri_Nm <= rSp1_TorqueObsMotor_Nm)) OR ((rSp1_TorquePri_Nm <= rSp1_TorqueSec_Nm) AND (rSp1_TorquePri_Nm >= rSp1_TorqueObsMotor_Nm)) THEN
        rSp1_Torq_Voted_Nm := rSp1_TorquePri_Nm;
    ELSIF ((rSp1_TorqueSec_Nm >= rSp1_TorquePri_Nm) AND (rSp1_TorqueSec_Nm <= rSp1_TorqueObsMotor_Nm)) OR ((rSp1_TorqueSec_Nm <= rSp1_TorquePri_Nm) AND (rSp1_TorqueSec_Nm >= rSp1_TorqueObsMotor_Nm)) THEN
        rSp1_Torq_Voted_Nm := rSp1_TorqueSec_Nm;
    ELSE
        rSp1_Torq_Voted_Nm := rSp1_TorqueObsMotor_Nm;
    END_IF;
    bSp1_Torq_TMR_Trip := (rSp1_Torq_DiscrepTmr_ms > 60.0) AND (ABS(rSp1_TorquePri_Nm - rSp1_TorqueSec_Nm) > 15.0);
END_IF;

(* Spindle 1: Angle 2oo3 Resolver Verification (Primary Resolver, Secondary Optical, Motor Resolver) [deg] *)
IF (ABS(rSp1_AnglePri_deg - rSp1_AngleSec_deg) > 4.0) OR (ABS(rSp1_AnglePri_deg - rSp1_AngleMotor_deg) > 6.5) THEN
    rSp1_Ang_DiscrepTmr_ms := rSp1_Ang_DiscrepTmr_ms + rScanTime_ms;
ELSE
    rSp1_Ang_DiscrepTmr_ms := 0.0;
END_IF;
IF ((rSp1_AnglePri_deg >= rSp1_AngleSec_deg) AND (rSp1_AnglePri_deg <= rSp1_AngleMotor_deg)) OR ((rSp1_AnglePri_deg <= rSp1_AngleSec_deg) AND (rSp1_AnglePri_deg >= rSp1_AngleMotor_deg)) THEN
    rSp1_Ang_Voted_deg := rSp1_AnglePri_deg;
ELSIF ((rSp1_AngleSec_deg >= rSp1_AnglePri_deg) AND (rSp1_AngleSec_deg <= rSp1_AngleMotor_deg)) OR ((rSp1_AngleSec_deg <= rSp1_AnglePri_deg) AND (rSp1_AngleSec_deg >= rSp1_AngleMotor_deg)) THEN
    rSp1_Ang_Voted_deg := rSp1_AngleSec_deg;
ELSE
    rSp1_Ang_Voted_deg := rSp1_AngleMotor_deg;
END_IF;
IF rSp1_Ang_DiscrepTmr_ms > 50.0 THEN
    iSp1_Ang_TMR_Mode := 1;
    bSp1_Ang_TMR_Trip := (ABS(rSp1_AnglePri_deg - rSp1_AngleSec_deg) > 12.0);
ELSE
    iSp1_Ang_TMR_Mode := 3;
    bSp1_Ang_TMR_Trip := FALSE;
END_IF;

(* Spindle 1: Automated 3D Vision Socket Alignment & Telescopic Depth Engagement *)
IF (rSp1_VisionConf_pct >= 88.0) AND (rSp1_VisionOffset_mm <= 0.85) AND (rSp1_SocketDepth_mm >= 14.5) AND (rSp1_SocketDepth_mm <= 26.0) THEN
    rSp1_VisionDebTmr_ms := rSp1_VisionDebTmr_ms + rScanTime_ms;
    IF rSp1_VisionDebTmr_ms >= 24.0 THEN
        bSp1_SocketEngaged := TRUE;
    END_IF;
ELSE
    rSp1_VisionDebTmr_ms := 0.0;
    bSp1_SocketEngaged := FALSE;
END_IF;

(* Spindle 2: Torque 2oo3 Voting (Primary Strain Gauge, Secondary Check Transducer, Motor Iq Torque) [Nm] *)
IF (ABS(rSp2_TorquePri_Nm - rSp2_TorqueSec_Nm) > 8.5) OR (ABS(rSp2_TorqueSec_Nm - rSp2_TorqueObsMotor_Nm) > 14.0) OR (ABS(rSp2_TorquePri_Nm - rSp2_TorqueObsMotor_Nm) > 14.0) THEN
    rSp2_Torq_DiscrepTmr_ms := rSp2_Torq_DiscrepTmr_ms + rScanTime_ms;
ELSE
    rSp2_Torq_DiscrepTmr_ms := 0.0;
END_IF;
IF (rSp2_TorquePri_Nm < -20.0) OR (rSp2_TorquePri_Nm > 460.0) THEN
    iSp2_Torq_TMR_Mode := 2;
    IF (rSp2_TorqueSec_Nm >= -20.0) AND (rSp2_TorqueSec_Nm <= 460.0) THEN
        rSp2_Torq_Voted_Nm := (0.70 * rSp2_TorqueSec_Nm) + (0.30 * rSp2_TorqueObsMotor_Nm);
        bSp2_Torq_TMR_Trip := (ABS(rSp2_TorqueSec_Nm - rSp2_TorqueObsMotor_Nm) > 22.0) AND (rSp2_Torq_DiscrepTmr_ms > 40.0);
    ELSE
        iSp2_Torq_TMR_Mode := 0;
        bSp2_Torq_TMR_Trip := TRUE;
        rSp2_Torq_Voted_Nm := rSp2_TorqueObsMotor_Nm;
    END_IF;
ELSIF (rSp2_TorqueSec_Nm < -20.0) OR (rSp2_TorqueSec_Nm > 460.0) THEN
    iSp2_Torq_TMR_Mode := 2;
    rSp2_Torq_Voted_Nm := (0.70 * rSp2_TorquePri_Nm) + (0.30 * rSp2_TorqueObsMotor_Nm);
    bSp2_Torq_TMR_Trip := (ABS(rSp2_TorquePri_Nm - rSp2_TorqueObsMotor_Nm) > 22.0) AND (rSp2_Torq_DiscrepTmr_ms > 40.0);
ELSE
    iSp2_Torq_TMR_Mode := 3;
    (* 2oo3 median across Primary, Secondary, and Motor-Iq torque channels [Nm] *)
    IF ((rSp2_TorquePri_Nm >= rSp2_TorqueSec_Nm) AND (rSp2_TorquePri_Nm <= rSp2_TorqueObsMotor_Nm)) OR ((rSp2_TorquePri_Nm <= rSp2_TorqueSec_Nm) AND (rSp2_TorquePri_Nm >= rSp2_TorqueObsMotor_Nm)) THEN
        rSp2_Torq_Voted_Nm := rSp2_TorquePri_Nm;
    ELSIF ((rSp2_TorqueSec_Nm >= rSp2_TorquePri_Nm) AND (rSp2_TorqueSec_Nm <= rSp2_TorqueObsMotor_Nm)) OR ((rSp2_TorqueSec_Nm <= rSp2_TorquePri_Nm) AND (rSp2_TorqueSec_Nm >= rSp2_TorqueObsMotor_Nm)) THEN
        rSp2_Torq_Voted_Nm := rSp2_TorqueSec_Nm;
    ELSE
        rSp2_Torq_Voted_Nm := rSp2_TorqueObsMotor_Nm;
    END_IF;
    bSp2_Torq_TMR_Trip := (rSp2_Torq_DiscrepTmr_ms > 60.0) AND (ABS(rSp2_TorquePri_Nm - rSp2_TorqueSec_Nm) > 15.0);
END_IF;

(* Spindle 2: Angle 2oo3 Resolver Verification (Primary Resolver, Secondary Optical, Motor Resolver) [deg] *)
IF (ABS(rSp2_AnglePri_deg - rSp2_AngleSec_deg) > 4.0) OR (ABS(rSp2_AnglePri_deg - rSp2_AngleMotor_deg) > 6.5) THEN
    rSp2_Ang_DiscrepTmr_ms := rSp2_Ang_DiscrepTmr_ms + rScanTime_ms;
ELSE
    rSp2_Ang_DiscrepTmr_ms := 0.0;
END_IF;
IF ((rSp2_AnglePri_deg >= rSp2_AngleSec_deg) AND (rSp2_AnglePri_deg <= rSp2_AngleMotor_deg)) OR ((rSp2_AnglePri_deg <= rSp2_AngleSec_deg) AND (rSp2_AnglePri_deg >= rSp2_AngleMotor_deg)) THEN
    rSp2_Ang_Voted_deg := rSp2_AnglePri_deg;
ELSIF ((rSp2_AngleSec_deg >= rSp2_AnglePri_deg) AND (rSp2_AngleSec_deg <= rSp2_AngleMotor_deg)) OR ((rSp2_AngleSec_deg <= rSp2_AnglePri_deg) AND (rSp2_AngleSec_deg >= rSp2_AngleMotor_deg)) THEN
    rSp2_Ang_Voted_deg := rSp2_AngleSec_deg;
ELSE
    rSp2_Ang_Voted_deg := rSp2_AngleMotor_deg;
END_IF;
IF rSp2_Ang_DiscrepTmr_ms > 50.0 THEN
    iSp2_Ang_TMR_Mode := 1;
    bSp2_Ang_TMR_Trip := (ABS(rSp2_AnglePri_deg - rSp2_AngleSec_deg) > 12.0);
ELSE
    iSp2_Ang_TMR_Mode := 3;
    bSp2_Ang_TMR_Trip := FALSE;
END_IF;

(* Spindle 2: Automated 3D Vision Socket Alignment & Telescopic Depth Engagement *)
IF (rSp2_VisionConf_pct >= 88.0) AND (rSp2_VisionOffset_mm <= 0.85) AND (rSp2_SocketDepth_mm >= 14.5) AND (rSp2_SocketDepth_mm <= 26.0) THEN
    rSp2_VisionDebTmr_ms := rSp2_VisionDebTmr_ms + rScanTime_ms;
    IF rSp2_VisionDebTmr_ms >= 24.0 THEN
        bSp2_SocketEngaged := TRUE;
    END_IF;
ELSE
    rSp2_VisionDebTmr_ms := 0.0;
    bSp2_SocketEngaged := FALSE;
END_IF;

(* Spindle 3: Torque 2oo3 Voting (Primary Strain Gauge, Secondary Check Transducer, Motor Iq Torque) [Nm] *)
IF (ABS(rSp3_TorquePri_Nm - rSp3_TorqueSec_Nm) > 8.5) OR (ABS(rSp3_TorqueSec_Nm - rSp3_TorqueObsMotor_Nm) > 14.0) OR (ABS(rSp3_TorquePri_Nm - rSp3_TorqueObsMotor_Nm) > 14.0) THEN
    rSp3_Torq_DiscrepTmr_ms := rSp3_Torq_DiscrepTmr_ms + rScanTime_ms;
ELSE
    rSp3_Torq_DiscrepTmr_ms := 0.0;
END_IF;
IF (rSp3_TorquePri_Nm < -20.0) OR (rSp3_TorquePri_Nm > 460.0) THEN
    iSp3_Torq_TMR_Mode := 2;
    IF (rSp3_TorqueSec_Nm >= -20.0) AND (rSp3_TorqueSec_Nm <= 460.0) THEN
        rSp3_Torq_Voted_Nm := (0.70 * rSp3_TorqueSec_Nm) + (0.30 * rSp3_TorqueObsMotor_Nm);
        bSp3_Torq_TMR_Trip := (ABS(rSp3_TorqueSec_Nm - rSp3_TorqueObsMotor_Nm) > 22.0) AND (rSp3_Torq_DiscrepTmr_ms > 40.0);
    ELSE
        iSp3_Torq_TMR_Mode := 0;
        bSp3_Torq_TMR_Trip := TRUE;
        rSp3_Torq_Voted_Nm := rSp3_TorqueObsMotor_Nm;
    END_IF;
ELSIF (rSp3_TorqueSec_Nm < -20.0) OR (rSp3_TorqueSec_Nm > 460.0) THEN
    iSp3_Torq_TMR_Mode := 2;
    rSp3_Torq_Voted_Nm := (0.70 * rSp3_TorquePri_Nm) + (0.30 * rSp3_TorqueObsMotor_Nm);
    bSp3_Torq_TMR_Trip := (ABS(rSp3_TorquePri_Nm - rSp3_TorqueObsMotor_Nm) > 22.0) AND (rSp3_Torq_DiscrepTmr_ms > 40.0);
ELSE
    iSp3_Torq_TMR_Mode := 3;
    (* 2oo3 median across Primary, Secondary, and Motor-Iq torque channels [Nm] *)
    IF ((rSp3_TorquePri_Nm >= rSp3_TorqueSec_Nm) AND (rSp3_TorquePri_Nm <= rSp3_TorqueObsMotor_Nm)) OR ((rSp3_TorquePri_Nm <= rSp3_TorqueSec_Nm) AND (rSp3_TorquePri_Nm >= rSp3_TorqueObsMotor_Nm)) THEN
        rSp3_Torq_Voted_Nm := rSp3_TorquePri_Nm;
    ELSIF ((rSp3_TorqueSec_Nm >= rSp3_TorquePri_Nm) AND (rSp3_TorqueSec_Nm <= rSp3_TorqueObsMotor_Nm)) OR ((rSp3_TorqueSec_Nm <= rSp3_TorquePri_Nm) AND (rSp3_TorqueSec_Nm >= rSp3_TorqueObsMotor_Nm)) THEN
        rSp3_Torq_Voted_Nm := rSp3_TorqueSec_Nm;
    ELSE
        rSp3_Torq_Voted_Nm := rSp3_TorqueObsMotor_Nm;
    END_IF;
    bSp3_Torq_TMR_Trip := (rSp3_Torq_DiscrepTmr_ms > 60.0) AND (ABS(rSp3_TorquePri_Nm - rSp3_TorqueSec_Nm) > 15.0);
END_IF;

(* Spindle 3: Angle 2oo3 Resolver Verification (Primary Resolver, Secondary Optical, Motor Resolver) [deg] *)
IF (ABS(rSp3_AnglePri_deg - rSp3_AngleSec_deg) > 4.0) OR (ABS(rSp3_AnglePri_deg - rSp3_AngleMotor_deg) > 6.5) THEN
    rSp3_Ang_DiscrepTmr_ms := rSp3_Ang_DiscrepTmr_ms + rScanTime_ms;
ELSE
    rSp3_Ang_DiscrepTmr_ms := 0.0;
END_IF;
IF ((rSp3_AnglePri_deg >= rSp3_AngleSec_deg) AND (rSp3_AnglePri_deg <= rSp3_AngleMotor_deg)) OR ((rSp3_AnglePri_deg <= rSp3_AngleSec_deg) AND (rSp3_AnglePri_deg >= rSp3_AngleMotor_deg)) THEN
    rSp3_Ang_Voted_deg := rSp3_AnglePri_deg;
ELSIF ((rSp3_AngleSec_deg >= rSp3_AnglePri_deg) AND (rSp3_AngleSec_deg <= rSp3_AngleMotor_deg)) OR ((rSp3_AngleSec_deg <= rSp3_AnglePri_deg) AND (rSp3_AngleSec_deg >= rSp3_AngleMotor_deg)) THEN
    rSp3_Ang_Voted_deg := rSp3_AngleSec_deg;
ELSE
    rSp3_Ang_Voted_deg := rSp3_AngleMotor_deg;
END_IF;
IF rSp3_Ang_DiscrepTmr_ms > 50.0 THEN
    iSp3_Ang_TMR_Mode := 1;
    bSp3_Ang_TMR_Trip := (ABS(rSp3_AnglePri_deg - rSp3_AngleSec_deg) > 12.0);
ELSE
    iSp3_Ang_TMR_Mode := 3;
    bSp3_Ang_TMR_Trip := FALSE;
END_IF;

(* Spindle 3: Automated 3D Vision Socket Alignment & Telescopic Depth Engagement *)
IF (rSp3_VisionConf_pct >= 88.0) AND (rSp3_VisionOffset_mm <= 0.85) AND (rSp3_SocketDepth_mm >= 14.5) AND (rSp3_SocketDepth_mm <= 26.0) THEN
    rSp3_VisionDebTmr_ms := rSp3_VisionDebTmr_ms + rScanTime_ms;
    IF rSp3_VisionDebTmr_ms >= 24.0 THEN
        bSp3_SocketEngaged := TRUE;
    END_IF;
ELSE
    rSp3_VisionDebTmr_ms := 0.0;
    bSp3_SocketEngaged := FALSE;
END_IF;

(* Spindle 4: Torque 2oo3 Voting (Primary Strain Gauge, Secondary Check Transducer, Motor Iq Torque) [Nm] *)
IF (ABS(rSp4_TorquePri_Nm - rSp4_TorqueSec_Nm) > 8.5) OR (ABS(rSp4_TorqueSec_Nm - rSp4_TorqueObsMotor_Nm) > 14.0) OR (ABS(rSp4_TorquePri_Nm - rSp4_TorqueObsMotor_Nm) > 14.0) THEN
    rSp4_Torq_DiscrepTmr_ms := rSp4_Torq_DiscrepTmr_ms + rScanTime_ms;
ELSE
    rSp4_Torq_DiscrepTmr_ms := 0.0;
END_IF;
IF (rSp4_TorquePri_Nm < -20.0) OR (rSp4_TorquePri_Nm > 460.0) THEN
    iSp4_Torq_TMR_Mode := 2;
    IF (rSp4_TorqueSec_Nm >= -20.0) AND (rSp4_TorqueSec_Nm <= 460.0) THEN
        rSp4_Torq_Voted_Nm := (0.70 * rSp4_TorqueSec_Nm) + (0.30 * rSp4_TorqueObsMotor_Nm);
        bSp4_Torq_TMR_Trip := (ABS(rSp4_TorqueSec_Nm - rSp4_TorqueObsMotor_Nm) > 22.0) AND (rSp4_Torq_DiscrepTmr_ms > 40.0);
    ELSE
        iSp4_Torq_TMR_Mode := 0;
        bSp4_Torq_TMR_Trip := TRUE;
        rSp4_Torq_Voted_Nm := rSp4_TorqueObsMotor_Nm;
    END_IF;
ELSIF (rSp4_TorqueSec_Nm < -20.0) OR (rSp4_TorqueSec_Nm > 460.0) THEN
    iSp4_Torq_TMR_Mode := 2;
    rSp4_Torq_Voted_Nm := (0.70 * rSp4_TorquePri_Nm) + (0.30 * rSp4_TorqueObsMotor_Nm);
    bSp4_Torq_TMR_Trip := (ABS(rSp4_TorquePri_Nm - rSp4_TorqueObsMotor_Nm) > 22.0) AND (rSp4_Torq_DiscrepTmr_ms > 40.0);
ELSE
    iSp4_Torq_TMR_Mode := 3;
    (* 2oo3 median across Primary, Secondary, and Motor-Iq torque channels [Nm] *)
    IF ((rSp4_TorquePri_Nm >= rSp4_TorqueSec_Nm) AND (rSp4_TorquePri_Nm <= rSp4_TorqueObsMotor_Nm)) OR ((rSp4_TorquePri_Nm <= rSp4_TorqueSec_Nm) AND (rSp4_TorquePri_Nm >= rSp4_TorqueObsMotor_Nm)) THEN
        rSp4_Torq_Voted_Nm := rSp4_TorquePri_Nm;
    ELSIF ((rSp4_TorqueSec_Nm >= rSp4_TorquePri_Nm) AND (rSp4_TorqueSec_Nm <= rSp4_TorqueObsMotor_Nm)) OR ((rSp4_TorqueSec_Nm <= rSp4_TorquePri_Nm) AND (rSp4_TorqueSec_Nm >= rSp4_TorqueObsMotor_Nm)) THEN
        rSp4_Torq_Voted_Nm := rSp4_TorqueSec_Nm;
    ELSE
        rSp4_Torq_Voted_Nm := rSp4_TorqueObsMotor_Nm;
    END_IF;
    bSp4_Torq_TMR_Trip := (rSp4_Torq_DiscrepTmr_ms > 60.0) AND (ABS(rSp4_TorquePri_Nm - rSp4_TorqueSec_Nm) > 15.0);
END_IF;

(* Spindle 4: Angle 2oo3 Resolver Verification (Primary Resolver, Secondary Optical, Motor Resolver) [deg] *)
IF (ABS(rSp4_AnglePri_deg - rSp4_AngleSec_deg) > 4.0) OR (ABS(rSp4_AnglePri_deg - rSp4_AngleMotor_deg) > 6.5) THEN
    rSp4_Ang_DiscrepTmr_ms := rSp4_Ang_DiscrepTmr_ms + rScanTime_ms;
ELSE
    rSp4_Ang_DiscrepTmr_ms := 0.0;
END_IF;
IF ((rSp4_AnglePri_deg >= rSp4_AngleSec_deg) AND (rSp4_AnglePri_deg <= rSp4_AngleMotor_deg)) OR ((rSp4_AnglePri_deg <= rSp4_AngleSec_deg) AND (rSp4_AnglePri_deg >= rSp4_AngleMotor_deg)) THEN
    rSp4_Ang_Voted_deg := rSp4_AnglePri_deg;
ELSIF ((rSp4_AngleSec_deg >= rSp4_AnglePri_deg) AND (rSp4_AngleSec_deg <= rSp4_AngleMotor_deg)) OR ((rSp4_AngleSec_deg <= rSp4_AnglePri_deg) AND (rSp4_AngleSec_deg >= rSp4_AngleMotor_deg)) THEN
    rSp4_Ang_Voted_deg := rSp4_AngleSec_deg;
ELSE
    rSp4_Ang_Voted_deg := rSp4_AngleMotor_deg;
END_IF;
IF rSp4_Ang_DiscrepTmr_ms > 50.0 THEN
    iSp4_Ang_TMR_Mode := 1;
    bSp4_Ang_TMR_Trip := (ABS(rSp4_AnglePri_deg - rSp4_AngleSec_deg) > 12.0);
ELSE
    iSp4_Ang_TMR_Mode := 3;
    bSp4_Ang_TMR_Trip := FALSE;
END_IF;

(* Spindle 4: Automated 3D Vision Socket Alignment & Telescopic Depth Engagement *)
IF (rSp4_VisionConf_pct >= 88.0) AND (rSp4_VisionOffset_mm <= 0.85) AND (rSp4_SocketDepth_mm >= 14.5) AND (rSp4_SocketDepth_mm <= 26.0) THEN
    rSp4_VisionDebTmr_ms := rSp4_VisionDebTmr_ms + rScanTime_ms;
    IF rSp4_VisionDebTmr_ms >= 24.0 THEN
        bSp4_SocketEngaged := TRUE;
    END_IF;
ELSE
    rSp4_VisionDebTmr_ms := 0.0;
    bSp4_SocketEngaged := FALSE;
END_IF;

(* Spindle 5: Torque 2oo3 Voting (Primary Strain Gauge, Secondary Check Transducer, Motor Iq Torque) [Nm] *)
IF (ABS(rSp5_TorquePri_Nm - rSp5_TorqueSec_Nm) > 8.5) OR (ABS(rSp5_TorqueSec_Nm - rSp5_TorqueObsMotor_Nm) > 14.0) OR (ABS(rSp5_TorquePri_Nm - rSp5_TorqueObsMotor_Nm) > 14.0) THEN
    rSp5_Torq_DiscrepTmr_ms := rSp5_Torq_DiscrepTmr_ms + rScanTime_ms;
ELSE
    rSp5_Torq_DiscrepTmr_ms := 0.0;
END_IF;
IF (rSp5_TorquePri_Nm < -20.0) OR (rSp5_TorquePri_Nm > 460.0) THEN
    iSp5_Torq_TMR_Mode := 2;
    IF (rSp5_TorqueSec_Nm >= -20.0) AND (rSp5_TorqueSec_Nm <= 460.0) THEN
        rSp5_Torq_Voted_Nm := (0.70 * rSp5_TorqueSec_Nm) + (0.30 * rSp5_TorqueObsMotor_Nm);
        bSp5_Torq_TMR_Trip := (ABS(rSp5_TorqueSec_Nm - rSp5_TorqueObsMotor_Nm) > 22.0) AND (rSp5_Torq_DiscrepTmr_ms > 40.0);
    ELSE
        iSp5_Torq_TMR_Mode := 0;
        bSp5_Torq_TMR_Trip := TRUE;
        rSp5_Torq_Voted_Nm := rSp5_TorqueObsMotor_Nm;
    END_IF;
ELSIF (rSp5_TorqueSec_Nm < -20.0) OR (rSp5_TorqueSec_Nm > 460.0) THEN
    iSp5_Torq_TMR_Mode := 2;
    rSp5_Torq_Voted_Nm := (0.70 * rSp5_TorquePri_Nm) + (0.30 * rSp5_TorqueObsMotor_Nm);
    bSp5_Torq_TMR_Trip := (ABS(rSp5_TorquePri_Nm - rSp5_TorqueObsMotor_Nm) > 22.0) AND (rSp5_Torq_DiscrepTmr_ms > 40.0);
ELSE
    iSp5_Torq_TMR_Mode := 3;
    (* 2oo3 median across Primary, Secondary, and Motor-Iq torque channels [Nm] *)
    IF ((rSp5_TorquePri_Nm >= rSp5_TorqueSec_Nm) AND (rSp5_TorquePri_Nm <= rSp5_TorqueObsMotor_Nm)) OR ((rSp5_TorquePri_Nm <= rSp5_TorqueSec_Nm) AND (rSp5_TorquePri_Nm >= rSp5_TorqueObsMotor_Nm)) THEN
        rSp5_Torq_Voted_Nm := rSp5_TorquePri_Nm;
    ELSIF ((rSp5_TorqueSec_Nm >= rSp5_TorquePri_Nm) AND (rSp5_TorqueSec_Nm <= rSp5_TorqueObsMotor_Nm)) OR ((rSp5_TorqueSec_Nm <= rSp5_TorquePri_Nm) AND (rSp5_TorqueSec_Nm >= rSp5_TorqueObsMotor_Nm)) THEN
        rSp5_Torq_Voted_Nm := rSp5_TorqueSec_Nm;
    ELSE
        rSp5_Torq_Voted_Nm := rSp5_TorqueObsMotor_Nm;
    END_IF;
    bSp5_Torq_TMR_Trip := (rSp5_Torq_DiscrepTmr_ms > 60.0) AND (ABS(rSp5_TorquePri_Nm - rSp5_TorqueSec_Nm) > 15.0);
END_IF;

(* Spindle 5: Angle 2oo3 Resolver Verification (Primary Resolver, Secondary Optical, Motor Resolver) [deg] *)
IF (ABS(rSp5_AnglePri_deg - rSp5_AngleSec_deg) > 4.0) OR (ABS(rSp5_AnglePri_deg - rSp5_AngleMotor_deg) > 6.5) THEN
    rSp5_Ang_DiscrepTmr_ms := rSp5_Ang_DiscrepTmr_ms + rScanTime_ms;
ELSE
    rSp5_Ang_DiscrepTmr_ms := 0.0;
END_IF;
IF ((rSp5_AnglePri_deg >= rSp5_AngleSec_deg) AND (rSp5_AnglePri_deg <= rSp5_AngleMotor_deg)) OR ((rSp5_AnglePri_deg <= rSp5_AngleSec_deg) AND (rSp5_AnglePri_deg >= rSp5_AngleMotor_deg)) THEN
    rSp5_Ang_Voted_deg := rSp5_AnglePri_deg;
ELSIF ((rSp5_AngleSec_deg >= rSp5_AnglePri_deg) AND (rSp5_AngleSec_deg <= rSp5_AngleMotor_deg)) OR ((rSp5_AngleSec_deg <= rSp5_AnglePri_deg) AND (rSp5_AngleSec_deg >= rSp5_AngleMotor_deg)) THEN
    rSp5_Ang_Voted_deg := rSp5_AngleSec_deg;
ELSE
    rSp5_Ang_Voted_deg := rSp5_AngleMotor_deg;
END_IF;
IF rSp5_Ang_DiscrepTmr_ms > 50.0 THEN
    iSp5_Ang_TMR_Mode := 1;
    bSp5_Ang_TMR_Trip := (ABS(rSp5_AnglePri_deg - rSp5_AngleSec_deg) > 12.0);
ELSE
    iSp5_Ang_TMR_Mode := 3;
    bSp5_Ang_TMR_Trip := FALSE;
END_IF;

(* Spindle 5: Automated 3D Vision Socket Alignment & Telescopic Depth Engagement *)
IF (rSp5_VisionConf_pct >= 88.0) AND (rSp5_VisionOffset_mm <= 0.85) AND (rSp5_SocketDepth_mm >= 14.5) AND (rSp5_SocketDepth_mm <= 26.0) THEN
    rSp5_VisionDebTmr_ms := rSp5_VisionDebTmr_ms + rScanTime_ms;
    IF rSp5_VisionDebTmr_ms >= 24.0 THEN
        bSp5_SocketEngaged := TRUE;
    END_IF;
ELSE
    rSp5_VisionDebTmr_ms := 0.0;
    bSp5_SocketEngaged := FALSE;
END_IF;

(* Spindle 6: Torque 2oo3 Voting (Primary Strain Gauge, Secondary Check Transducer, Motor Iq Torque) [Nm] *)
IF (ABS(rSp6_TorquePri_Nm - rSp6_TorqueSec_Nm) > 8.5) OR (ABS(rSp6_TorqueSec_Nm - rSp6_TorqueObsMotor_Nm) > 14.0) OR (ABS(rSp6_TorquePri_Nm - rSp6_TorqueObsMotor_Nm) > 14.0) THEN
    rSp6_Torq_DiscrepTmr_ms := rSp6_Torq_DiscrepTmr_ms + rScanTime_ms;
ELSE
    rSp6_Torq_DiscrepTmr_ms := 0.0;
END_IF;
IF (rSp6_TorquePri_Nm < -20.0) OR (rSp6_TorquePri_Nm > 460.0) THEN
    iSp6_Torq_TMR_Mode := 2;
    IF (rSp6_TorqueSec_Nm >= -20.0) AND (rSp6_TorqueSec_Nm <= 460.0) THEN
        rSp6_Torq_Voted_Nm := (0.70 * rSp6_TorqueSec_Nm) + (0.30 * rSp6_TorqueObsMotor_Nm);
        bSp6_Torq_TMR_Trip := (ABS(rSp6_TorqueSec_Nm - rSp6_TorqueObsMotor_Nm) > 22.0) AND (rSp6_Torq_DiscrepTmr_ms > 40.0);
    ELSE
        iSp6_Torq_TMR_Mode := 0;
        bSp6_Torq_TMR_Trip := TRUE;
        rSp6_Torq_Voted_Nm := rSp6_TorqueObsMotor_Nm;
    END_IF;
ELSIF (rSp6_TorqueSec_Nm < -20.0) OR (rSp6_TorqueSec_Nm > 460.0) THEN
    iSp6_Torq_TMR_Mode := 2;
    rSp6_Torq_Voted_Nm := (0.70 * rSp6_TorquePri_Nm) + (0.30 * rSp6_TorqueObsMotor_Nm);
    bSp6_Torq_TMR_Trip := (ABS(rSp6_TorquePri_Nm - rSp6_TorqueObsMotor_Nm) > 22.0) AND (rSp6_Torq_DiscrepTmr_ms > 40.0);
ELSE
    iSp6_Torq_TMR_Mode := 3;
    (* 2oo3 median across Primary, Secondary, and Motor-Iq torque channels [Nm] *)
    IF ((rSp6_TorquePri_Nm >= rSp6_TorqueSec_Nm) AND (rSp6_TorquePri_Nm <= rSp6_TorqueObsMotor_Nm)) OR ((rSp6_TorquePri_Nm <= rSp6_TorqueSec_Nm) AND (rSp6_TorquePri_Nm >= rSp6_TorqueObsMotor_Nm)) THEN
        rSp6_Torq_Voted_Nm := rSp6_TorquePri_Nm;
    ELSIF ((rSp6_TorqueSec_Nm >= rSp6_TorquePri_Nm) AND (rSp6_TorqueSec_Nm <= rSp6_TorqueObsMotor_Nm)) OR ((rSp6_TorqueSec_Nm <= rSp6_TorquePri_Nm) AND (rSp6_TorqueSec_Nm >= rSp6_TorqueObsMotor_Nm)) THEN
        rSp6_Torq_Voted_Nm := rSp6_TorqueSec_Nm;
    ELSE
        rSp6_Torq_Voted_Nm := rSp6_TorqueObsMotor_Nm;
    END_IF;
    bSp6_Torq_TMR_Trip := (rSp6_Torq_DiscrepTmr_ms > 60.0) AND (ABS(rSp6_TorquePri_Nm - rSp6_TorqueSec_Nm) > 15.0);
END_IF;

(* Spindle 6: Angle 2oo3 Resolver Verification (Primary Resolver, Secondary Optical, Motor Resolver) [deg] *)
IF (ABS(rSp6_AnglePri_deg - rSp6_AngleSec_deg) > 4.0) OR (ABS(rSp6_AnglePri_deg - rSp6_AngleMotor_deg) > 6.5) THEN
    rSp6_Ang_DiscrepTmr_ms := rSp6_Ang_DiscrepTmr_ms + rScanTime_ms;
ELSE
    rSp6_Ang_DiscrepTmr_ms := 0.0;
END_IF;
IF ((rSp6_AnglePri_deg >= rSp6_AngleSec_deg) AND (rSp6_AnglePri_deg <= rSp6_AngleMotor_deg)) OR ((rSp6_AnglePri_deg <= rSp6_AngleSec_deg) AND (rSp6_AnglePri_deg >= rSp6_AngleMotor_deg)) THEN
    rSp6_Ang_Voted_deg := rSp6_AnglePri_deg;
ELSIF ((rSp6_AngleSec_deg >= rSp6_AnglePri_deg) AND (rSp6_AngleSec_deg <= rSp6_AngleMotor_deg)) OR ((rSp6_AngleSec_deg <= rSp6_AnglePri_deg) AND (rSp6_AngleSec_deg >= rSp6_AngleMotor_deg)) THEN
    rSp6_Ang_Voted_deg := rSp6_AngleSec_deg;
ELSE
    rSp6_Ang_Voted_deg := rSp6_AngleMotor_deg;
END_IF;
IF rSp6_Ang_DiscrepTmr_ms > 50.0 THEN
    iSp6_Ang_TMR_Mode := 1;
    bSp6_Ang_TMR_Trip := (ABS(rSp6_AnglePri_deg - rSp6_AngleSec_deg) > 12.0);
ELSE
    iSp6_Ang_TMR_Mode := 3;
    bSp6_Ang_TMR_Trip := FALSE;
END_IF;

(* Spindle 6: Automated 3D Vision Socket Alignment & Telescopic Depth Engagement *)
IF (rSp6_VisionConf_pct >= 88.0) AND (rSp6_VisionOffset_mm <= 0.85) AND (rSp6_SocketDepth_mm >= 14.5) AND (rSp6_SocketDepth_mm <= 26.0) THEN
    rSp6_VisionDebTmr_ms := rSp6_VisionDebTmr_ms + rScanTime_ms;
    IF rSp6_VisionDebTmr_ms >= 24.0 THEN
        bSp6_SocketEngaged := TRUE;
    END_IF;
ELSE
    rSp6_VisionDebTmr_ms := 0.0;
    bSp6_SocketEngaged := FALSE;
END_IF;

(* Spindle 7: Torque 2oo3 Voting (Primary Strain Gauge, Secondary Check Transducer, Motor Iq Torque) [Nm] *)
IF (ABS(rSp7_TorquePri_Nm - rSp7_TorqueSec_Nm) > 8.5) OR (ABS(rSp7_TorqueSec_Nm - rSp7_TorqueObsMotor_Nm) > 14.0) OR (ABS(rSp7_TorquePri_Nm - rSp7_TorqueObsMotor_Nm) > 14.0) THEN
    rSp7_Torq_DiscrepTmr_ms := rSp7_Torq_DiscrepTmr_ms + rScanTime_ms;
ELSE
    rSp7_Torq_DiscrepTmr_ms := 0.0;
END_IF;
IF (rSp7_TorquePri_Nm < -20.0) OR (rSp7_TorquePri_Nm > 460.0) THEN
    iSp7_Torq_TMR_Mode := 2;
    IF (rSp7_TorqueSec_Nm >= -20.0) AND (rSp7_TorqueSec_Nm <= 460.0) THEN
        rSp7_Torq_Voted_Nm := (0.70 * rSp7_TorqueSec_Nm) + (0.30 * rSp7_TorqueObsMotor_Nm);
        bSp7_Torq_TMR_Trip := (ABS(rSp7_TorqueSec_Nm - rSp7_TorqueObsMotor_Nm) > 22.0) AND (rSp7_Torq_DiscrepTmr_ms > 40.0);
    ELSE
        iSp7_Torq_TMR_Mode := 0;
        bSp7_Torq_TMR_Trip := TRUE;
        rSp7_Torq_Voted_Nm := rSp7_TorqueObsMotor_Nm;
    END_IF;
ELSIF (rSp7_TorqueSec_Nm < -20.0) OR (rSp7_TorqueSec_Nm > 460.0) THEN
    iSp7_Torq_TMR_Mode := 2;
    rSp7_Torq_Voted_Nm := (0.70 * rSp7_TorquePri_Nm) + (0.30 * rSp7_TorqueObsMotor_Nm);
    bSp7_Torq_TMR_Trip := (ABS(rSp7_TorquePri_Nm - rSp7_TorqueObsMotor_Nm) > 22.0) AND (rSp7_Torq_DiscrepTmr_ms > 40.0);
ELSE
    iSp7_Torq_TMR_Mode := 3;
    (* 2oo3 median across Primary, Secondary, and Motor-Iq torque channels [Nm] *)
    IF ((rSp7_TorquePri_Nm >= rSp7_TorqueSec_Nm) AND (rSp7_TorquePri_Nm <= rSp7_TorqueObsMotor_Nm)) OR ((rSp7_TorquePri_Nm <= rSp7_TorqueSec_Nm) AND (rSp7_TorquePri_Nm >= rSp7_TorqueObsMotor_Nm)) THEN
        rSp7_Torq_Voted_Nm := rSp7_TorquePri_Nm;
    ELSIF ((rSp7_TorqueSec_Nm >= rSp7_TorquePri_Nm) AND (rSp7_TorqueSec_Nm <= rSp7_TorqueObsMotor_Nm)) OR ((rSp7_TorqueSec_Nm <= rSp7_TorquePri_Nm) AND (rSp7_TorqueSec_Nm >= rSp7_TorqueObsMotor_Nm)) THEN
        rSp7_Torq_Voted_Nm := rSp7_TorqueSec_Nm;
    ELSE
        rSp7_Torq_Voted_Nm := rSp7_TorqueObsMotor_Nm;
    END_IF;
    bSp7_Torq_TMR_Trip := (rSp7_Torq_DiscrepTmr_ms > 60.0) AND (ABS(rSp7_TorquePri_Nm - rSp7_TorqueSec_Nm) > 15.0);
END_IF;

(* Spindle 7: Angle 2oo3 Resolver Verification (Primary Resolver, Secondary Optical, Motor Resolver) [deg] *)
IF (ABS(rSp7_AnglePri_deg - rSp7_AngleSec_deg) > 4.0) OR (ABS(rSp7_AnglePri_deg - rSp7_AngleMotor_deg) > 6.5) THEN
    rSp7_Ang_DiscrepTmr_ms := rSp7_Ang_DiscrepTmr_ms + rScanTime_ms;
ELSE
    rSp7_Ang_DiscrepTmr_ms := 0.0;
END_IF;
IF ((rSp7_AnglePri_deg >= rSp7_AngleSec_deg) AND (rSp7_AnglePri_deg <= rSp7_AngleMotor_deg)) OR ((rSp7_AnglePri_deg <= rSp7_AngleSec_deg) AND (rSp7_AnglePri_deg >= rSp7_AngleMotor_deg)) THEN
    rSp7_Ang_Voted_deg := rSp7_AnglePri_deg;
ELSIF ((rSp7_AngleSec_deg >= rSp7_AnglePri_deg) AND (rSp7_AngleSec_deg <= rSp7_AngleMotor_deg)) OR ((rSp7_AngleSec_deg <= rSp7_AnglePri_deg) AND (rSp7_AngleSec_deg >= rSp7_AngleMotor_deg)) THEN
    rSp7_Ang_Voted_deg := rSp7_AngleSec_deg;
ELSE
    rSp7_Ang_Voted_deg := rSp7_AngleMotor_deg;
END_IF;
IF rSp7_Ang_DiscrepTmr_ms > 50.0 THEN
    iSp7_Ang_TMR_Mode := 1;
    bSp7_Ang_TMR_Trip := (ABS(rSp7_AnglePri_deg - rSp7_AngleSec_deg) > 12.0);
ELSE
    iSp7_Ang_TMR_Mode := 3;
    bSp7_Ang_TMR_Trip := FALSE;
END_IF;

(* Spindle 7: Automated 3D Vision Socket Alignment & Telescopic Depth Engagement *)
IF (rSp7_VisionConf_pct >= 88.0) AND (rSp7_VisionOffset_mm <= 0.85) AND (rSp7_SocketDepth_mm >= 14.5) AND (rSp7_SocketDepth_mm <= 26.0) THEN
    rSp7_VisionDebTmr_ms := rSp7_VisionDebTmr_ms + rScanTime_ms;
    IF rSp7_VisionDebTmr_ms >= 24.0 THEN
        bSp7_SocketEngaged := TRUE;
    END_IF;
ELSE
    rSp7_VisionDebTmr_ms := 0.0;
    bSp7_SocketEngaged := FALSE;
END_IF;

(* Spindle 8: Torque 2oo3 Voting (Primary Strain Gauge, Secondary Check Transducer, Motor Iq Torque) [Nm] *)
IF (ABS(rSp8_TorquePri_Nm - rSp8_TorqueSec_Nm) > 8.5) OR (ABS(rSp8_TorqueSec_Nm - rSp8_TorqueObsMotor_Nm) > 14.0) OR (ABS(rSp8_TorquePri_Nm - rSp8_TorqueObsMotor_Nm) > 14.0) THEN
    rSp8_Torq_DiscrepTmr_ms := rSp8_Torq_DiscrepTmr_ms + rScanTime_ms;
ELSE
    rSp8_Torq_DiscrepTmr_ms := 0.0;
END_IF;
IF (rSp8_TorquePri_Nm < -20.0) OR (rSp8_TorquePri_Nm > 460.0) THEN
    iSp8_Torq_TMR_Mode := 2;
    IF (rSp8_TorqueSec_Nm >= -20.0) AND (rSp8_TorqueSec_Nm <= 460.0) THEN
        rSp8_Torq_Voted_Nm := (0.70 * rSp8_TorqueSec_Nm) + (0.30 * rSp8_TorqueObsMotor_Nm);
        bSp8_Torq_TMR_Trip := (ABS(rSp8_TorqueSec_Nm - rSp8_TorqueObsMotor_Nm) > 22.0) AND (rSp8_Torq_DiscrepTmr_ms > 40.0);
    ELSE
        iSp8_Torq_TMR_Mode := 0;
        bSp8_Torq_TMR_Trip := TRUE;
        rSp8_Torq_Voted_Nm := rSp8_TorqueObsMotor_Nm;
    END_IF;
ELSIF (rSp8_TorqueSec_Nm < -20.0) OR (rSp8_TorqueSec_Nm > 460.0) THEN
    iSp8_Torq_TMR_Mode := 2;
    rSp8_Torq_Voted_Nm := (0.70 * rSp8_TorquePri_Nm) + (0.30 * rSp8_TorqueObsMotor_Nm);
    bSp8_Torq_TMR_Trip := (ABS(rSp8_TorquePri_Nm - rSp8_TorqueObsMotor_Nm) > 22.0) AND (rSp8_Torq_DiscrepTmr_ms > 40.0);
ELSE
    iSp8_Torq_TMR_Mode := 3;
    (* 2oo3 median across Primary, Secondary, and Motor-Iq torque channels [Nm] *)
    IF ((rSp8_TorquePri_Nm >= rSp8_TorqueSec_Nm) AND (rSp8_TorquePri_Nm <= rSp8_TorqueObsMotor_Nm)) OR ((rSp8_TorquePri_Nm <= rSp8_TorqueSec_Nm) AND (rSp8_TorquePri_Nm >= rSp8_TorqueObsMotor_Nm)) THEN
        rSp8_Torq_Voted_Nm := rSp8_TorquePri_Nm;
    ELSIF ((rSp8_TorqueSec_Nm >= rSp8_TorquePri_Nm) AND (rSp8_TorqueSec_Nm <= rSp8_TorqueObsMotor_Nm)) OR ((rSp8_TorqueSec_Nm <= rSp8_TorquePri_Nm) AND (rSp8_TorqueSec_Nm >= rSp8_TorqueObsMotor_Nm)) THEN
        rSp8_Torq_Voted_Nm := rSp8_TorqueSec_Nm;
    ELSE
        rSp8_Torq_Voted_Nm := rSp8_TorqueObsMotor_Nm;
    END_IF;
    bSp8_Torq_TMR_Trip := (rSp8_Torq_DiscrepTmr_ms > 60.0) AND (ABS(rSp8_TorquePri_Nm - rSp8_TorqueSec_Nm) > 15.0);
END_IF;

(* Spindle 8: Angle 2oo3 Resolver Verification (Primary Resolver, Secondary Optical, Motor Resolver) [deg] *)
IF (ABS(rSp8_AnglePri_deg - rSp8_AngleSec_deg) > 4.0) OR (ABS(rSp8_AnglePri_deg - rSp8_AngleMotor_deg) > 6.5) THEN
    rSp8_Ang_DiscrepTmr_ms := rSp8_Ang_DiscrepTmr_ms + rScanTime_ms;
ELSE
    rSp8_Ang_DiscrepTmr_ms := 0.0;
END_IF;
IF ((rSp8_AnglePri_deg >= rSp8_AngleSec_deg) AND (rSp8_AnglePri_deg <= rSp8_AngleMotor_deg)) OR ((rSp8_AnglePri_deg <= rSp8_AngleSec_deg) AND (rSp8_AnglePri_deg >= rSp8_AngleMotor_deg)) THEN
    rSp8_Ang_Voted_deg := rSp8_AnglePri_deg;
ELSIF ((rSp8_AngleSec_deg >= rSp8_AnglePri_deg) AND (rSp8_AngleSec_deg <= rSp8_AngleMotor_deg)) OR ((rSp8_AngleSec_deg <= rSp8_AnglePri_deg) AND (rSp8_AngleSec_deg >= rSp8_AngleMotor_deg)) THEN
    rSp8_Ang_Voted_deg := rSp8_AngleSec_deg;
ELSE
    rSp8_Ang_Voted_deg := rSp8_AngleMotor_deg;
END_IF;
IF rSp8_Ang_DiscrepTmr_ms > 50.0 THEN
    iSp8_Ang_TMR_Mode := 1;
    bSp8_Ang_TMR_Trip := (ABS(rSp8_AnglePri_deg - rSp8_AngleSec_deg) > 12.0);
ELSE
    iSp8_Ang_TMR_Mode := 3;
    bSp8_Ang_TMR_Trip := FALSE;
END_IF;

(* Spindle 8: Automated 3D Vision Socket Alignment & Telescopic Depth Engagement *)
IF (rSp8_VisionConf_pct >= 88.0) AND (rSp8_VisionOffset_mm <= 0.85) AND (rSp8_SocketDepth_mm >= 14.5) AND (rSp8_SocketDepth_mm <= 26.0) THEN
    rSp8_VisionDebTmr_ms := rSp8_VisionDebTmr_ms + rScanTime_ms;
    IF rSp8_VisionDebTmr_ms >= 24.0 THEN
        bSp8_SocketEngaged := TRUE;
    END_IF;
ELSE
    rSp8_VisionDebTmr_ms := 0.0;
    bSp8_SocketEngaged := FALSE;
END_IF;

(* ============================================================================ *)
(* PHASE 2: FIRST-PRINCIPLES CYBER-PHYSICAL 8x8 STATE-SPACE ESTIMATION &        *)
(*          DYNAMIC STICK-SLIP FRICTION / BOLT CLAMP LOAD OBSERVER (VDI 2230)   *)
(* ============================================================================ *)

(* Map 2oo3 voted spindle torques [Nm] and previous actuator commands [Nm] into state-space vectors *)
aVec_Y_Meas[1] := rSp1_Torq_Voted_Nm;
aVec_U[1]      := aMPC_U_Prev[1];
aVec_Y_Meas[2] := rSp2_Torq_Voted_Nm;
aVec_U[2]      := aMPC_U_Prev[2];
aVec_Y_Meas[3] := rSp3_Torq_Voted_Nm;
aVec_U[3]      := aMPC_U_Prev[3];
aVec_Y_Meas[4] := rSp4_Torq_Voted_Nm;
aVec_U[4]      := aMPC_U_Prev[4];
aVec_Y_Meas[5] := rSp5_Torq_Voted_Nm;
aVec_U[5]      := aMPC_U_Prev[5];
aVec_Y_Meas[6] := rSp6_Torq_Voted_Nm;
aVec_U[6]      := aMPC_U_Prev[6];
aVec_Y_Meas[7] := rSp7_Torq_Voted_Nm;
aVec_U[7]      := aMPC_U_Prev[7];
aVec_Y_Meas[8] := rSp8_Torq_Voted_Nm;
aVec_U[8]      := aMPC_U_Prev[8];

(* Step 2A: Unrolled Output Prediction y_hat[k] = C*x[k] + D*u[k] [Nm] *)
aVec_Y_Hat[1] := (aMat_C[1,1] * aVec_X[1]) + (aMat_C[1,2] * aVec_X[2]) + (aMat_C[1,3] * aVec_X[3]) + (aMat_C[1,4] * aVec_X[4]) + (aMat_C[1,5] * aVec_X[5]) + (aMat_C[1,6] * aVec_X[6]) + (aMat_C[1,7] * aVec_X[7]) + (aMat_C[1,8] * aVec_X[8]) + (aMat_D[1,1] * aVec_U[1]) + (aMat_D[1,2] * aVec_U[2]) + (aMat_D[1,3] * aVec_U[3]) + (aMat_D[1,4] * aVec_U[4]) + (aMat_D[1,5] * aVec_U[5]) + (aMat_D[1,6] * aVec_U[6]) + (aMat_D[1,7] * aVec_U[7]) + (aMat_D[1,8] * aVec_U[8]);
aVec_Innov[1] := aVec_Y_Meas[1] - aVec_Y_Hat[1];
aVec_Y_Hat[2] := (aMat_C[2,1] * aVec_X[1]) + (aMat_C[2,2] * aVec_X[2]) + (aMat_C[2,3] * aVec_X[3]) + (aMat_C[2,4] * aVec_X[4]) + (aMat_C[2,5] * aVec_X[5]) + (aMat_C[2,6] * aVec_X[6]) + (aMat_C[2,7] * aVec_X[7]) + (aMat_C[2,8] * aVec_X[8]) + (aMat_D[2,1] * aVec_U[1]) + (aMat_D[2,2] * aVec_U[2]) + (aMat_D[2,3] * aVec_U[3]) + (aMat_D[2,4] * aVec_U[4]) + (aMat_D[2,5] * aVec_U[5]) + (aMat_D[2,6] * aVec_U[6]) + (aMat_D[2,7] * aVec_U[7]) + (aMat_D[2,8] * aVec_U[8]);
aVec_Innov[2] := aVec_Y_Meas[2] - aVec_Y_Hat[2];
aVec_Y_Hat[3] := (aMat_C[3,1] * aVec_X[1]) + (aMat_C[3,2] * aVec_X[2]) + (aMat_C[3,3] * aVec_X[3]) + (aMat_C[3,4] * aVec_X[4]) + (aMat_C[3,5] * aVec_X[5]) + (aMat_C[3,6] * aVec_X[6]) + (aMat_C[3,7] * aVec_X[7]) + (aMat_C[3,8] * aVec_X[8]) + (aMat_D[3,1] * aVec_U[1]) + (aMat_D[3,2] * aVec_U[2]) + (aMat_D[3,3] * aVec_U[3]) + (aMat_D[3,4] * aVec_U[4]) + (aMat_D[3,5] * aVec_U[5]) + (aMat_D[3,6] * aVec_U[6]) + (aMat_D[3,7] * aVec_U[7]) + (aMat_D[3,8] * aVec_U[8]);
aVec_Innov[3] := aVec_Y_Meas[3] - aVec_Y_Hat[3];
aVec_Y_Hat[4] := (aMat_C[4,1] * aVec_X[1]) + (aMat_C[4,2] * aVec_X[2]) + (aMat_C[4,3] * aVec_X[3]) + (aMat_C[4,4] * aVec_X[4]) + (aMat_C[4,5] * aVec_X[5]) + (aMat_C[4,6] * aVec_X[6]) + (aMat_C[4,7] * aVec_X[7]) + (aMat_C[4,8] * aVec_X[8]) + (aMat_D[4,1] * aVec_U[1]) + (aMat_D[4,2] * aVec_U[2]) + (aMat_D[4,3] * aVec_U[3]) + (aMat_D[4,4] * aVec_U[4]) + (aMat_D[4,5] * aVec_U[5]) + (aMat_D[4,6] * aVec_U[6]) + (aMat_D[4,7] * aVec_U[7]) + (aMat_D[4,8] * aVec_U[8]);
aVec_Innov[4] := aVec_Y_Meas[4] - aVec_Y_Hat[4];
aVec_Y_Hat[5] := (aMat_C[5,1] * aVec_X[1]) + (aMat_C[5,2] * aVec_X[2]) + (aMat_C[5,3] * aVec_X[3]) + (aMat_C[5,4] * aVec_X[4]) + (aMat_C[5,5] * aVec_X[5]) + (aMat_C[5,6] * aVec_X[6]) + (aMat_C[5,7] * aVec_X[7]) + (aMat_C[5,8] * aVec_X[8]) + (aMat_D[5,1] * aVec_U[1]) + (aMat_D[5,2] * aVec_U[2]) + (aMat_D[5,3] * aVec_U[3]) + (aMat_D[5,4] * aVec_U[4]) + (aMat_D[5,5] * aVec_U[5]) + (aMat_D[5,6] * aVec_U[6]) + (aMat_D[5,7] * aVec_U[7]) + (aMat_D[5,8] * aVec_U[8]);
aVec_Innov[5] := aVec_Y_Meas[5] - aVec_Y_Hat[5];
aVec_Y_Hat[6] := (aMat_C[6,1] * aVec_X[1]) + (aMat_C[6,2] * aVec_X[2]) + (aMat_C[6,3] * aVec_X[3]) + (aMat_C[6,4] * aVec_X[4]) + (aMat_C[6,5] * aVec_X[5]) + (aMat_C[6,6] * aVec_X[6]) + (aMat_C[6,7] * aVec_X[7]) + (aMat_C[6,8] * aVec_X[8]) + (aMat_D[6,1] * aVec_U[1]) + (aMat_D[6,2] * aVec_U[2]) + (aMat_D[6,3] * aVec_U[3]) + (aMat_D[6,4] * aVec_U[4]) + (aMat_D[6,5] * aVec_U[5]) + (aMat_D[6,6] * aVec_U[6]) + (aMat_D[6,7] * aVec_U[7]) + (aMat_D[6,8] * aVec_U[8]);
aVec_Innov[6] := aVec_Y_Meas[6] - aVec_Y_Hat[6];
aVec_Y_Hat[7] := (aMat_C[7,1] * aVec_X[1]) + (aMat_C[7,2] * aVec_X[2]) + (aMat_C[7,3] * aVec_X[3]) + (aMat_C[7,4] * aVec_X[4]) + (aMat_C[7,5] * aVec_X[5]) + (aMat_C[7,6] * aVec_X[6]) + (aMat_C[7,7] * aVec_X[7]) + (aMat_C[7,8] * aVec_X[8]) + (aMat_D[7,1] * aVec_U[1]) + (aMat_D[7,2] * aVec_U[2]) + (aMat_D[7,3] * aVec_U[3]) + (aMat_D[7,4] * aVec_U[4]) + (aMat_D[7,5] * aVec_U[5]) + (aMat_D[7,6] * aVec_U[6]) + (aMat_D[7,7] * aVec_U[7]) + (aMat_D[7,8] * aVec_U[8]);
aVec_Innov[7] := aVec_Y_Meas[7] - aVec_Y_Hat[7];
aVec_Y_Hat[8] := (aMat_C[8,1] * aVec_X[1]) + (aMat_C[8,2] * aVec_X[2]) + (aMat_C[8,3] * aVec_X[3]) + (aMat_C[8,4] * aVec_X[4]) + (aMat_C[8,5] * aVec_X[5]) + (aMat_C[8,6] * aVec_X[6]) + (aMat_C[8,7] * aVec_X[7]) + (aMat_C[8,8] * aVec_X[8]) + (aMat_D[8,1] * aVec_U[1]) + (aMat_D[8,2] * aVec_U[2]) + (aMat_D[8,3] * aVec_U[3]) + (aMat_D[8,4] * aVec_U[4]) + (aMat_D[8,5] * aVec_U[5]) + (aMat_D[8,6] * aVec_U[6]) + (aMat_D[8,7] * aVec_U[7]) + (aMat_D[8,8] * aVec_U[8]);
aVec_Innov[8] := aVec_Y_Meas[8] - aVec_Y_Hat[8];

(* Compute L2 norm of state-space innovation vector [Nm] *)
rObserverResidualNorm_Nm := SQRT((aVec_Innov[1] * aVec_Innov[1]) + (aVec_Innov[2] * aVec_Innov[2]) + (aVec_Innov[3] * aVec_Innov[3]) + (aVec_Innov[4] * aVec_Innov[4]) + (aVec_Innov[5] * aVec_Innov[5]) + (aVec_Innov[6] * aVec_Innov[6]) + (aVec_Innov[7] * aVec_Innov[7]) + (aVec_Innov[8] * aVec_Innov[8]) + 0.0001);

(* Step 2B: Unrolled Luenberger State Propagation x[k+1] = A*x[k] + B*u[k] + L_obs*(y[k] - y_hat[k]) [Nm] *)
aVec_X_Next[1] := (aMat_A[1,1] * aVec_X[1]) + (aMat_A[1,2] * aVec_X[2]) + (aMat_A[1,3] * aVec_X[3]) + (aMat_A[1,4] * aVec_X[4]) + (aMat_A[1,5] * aVec_X[5]) + (aMat_A[1,6] * aVec_X[6]) + (aMat_A[1,7] * aVec_X[7]) + (aMat_A[1,8] * aVec_X[8])
                  + (aMat_B[1,1] * aVec_U[1]) + (aMat_B[1,2] * aVec_U[2]) + (aMat_B[1,3] * aVec_U[3]) + (aMat_B[1,4] * aVec_U[4]) + (aMat_B[1,5] * aVec_U[5]) + (aMat_B[1,6] * aVec_U[6]) + (aMat_B[1,7] * aVec_U[7]) + (aMat_B[1,8] * aVec_U[8])
                  + (aMat_L_Obs[1,1] * aVec_Innov[1]) + (aMat_L_Obs[1,2] * aVec_Innov[2]) + (aMat_L_Obs[1,3] * aVec_Innov[3]) + (aMat_L_Obs[1,4] * aVec_Innov[4]) + (aMat_L_Obs[1,5] * aVec_Innov[5]) + (aMat_L_Obs[1,6] * aVec_Innov[6]) + (aMat_L_Obs[1,7] * aVec_Innov[7]) + (aMat_L_Obs[1,8] * aVec_Innov[8]);
IF aVec_X_Next[1] < -50.0 THEN aVec_X_Next[1] := -50.0; END_IF;
IF aVec_X_Next[1] > 450.0 THEN aVec_X_Next[1] := 450.0; END_IF;
aVec_X_Next[2] := (aMat_A[2,1] * aVec_X[1]) + (aMat_A[2,2] * aVec_X[2]) + (aMat_A[2,3] * aVec_X[3]) + (aMat_A[2,4] * aVec_X[4]) + (aMat_A[2,5] * aVec_X[5]) + (aMat_A[2,6] * aVec_X[6]) + (aMat_A[2,7] * aVec_X[7]) + (aMat_A[2,8] * aVec_X[8])
                  + (aMat_B[2,1] * aVec_U[1]) + (aMat_B[2,2] * aVec_U[2]) + (aMat_B[2,3] * aVec_U[3]) + (aMat_B[2,4] * aVec_U[4]) + (aMat_B[2,5] * aVec_U[5]) + (aMat_B[2,6] * aVec_U[6]) + (aMat_B[2,7] * aVec_U[7]) + (aMat_B[2,8] * aVec_U[8])
                  + (aMat_L_Obs[2,1] * aVec_Innov[1]) + (aMat_L_Obs[2,2] * aVec_Innov[2]) + (aMat_L_Obs[2,3] * aVec_Innov[3]) + (aMat_L_Obs[2,4] * aVec_Innov[4]) + (aMat_L_Obs[2,5] * aVec_Innov[5]) + (aMat_L_Obs[2,6] * aVec_Innov[6]) + (aMat_L_Obs[2,7] * aVec_Innov[7]) + (aMat_L_Obs[2,8] * aVec_Innov[8]);
IF aVec_X_Next[2] < -50.0 THEN aVec_X_Next[2] := -50.0; END_IF;
IF aVec_X_Next[2] > 450.0 THEN aVec_X_Next[2] := 450.0; END_IF;
aVec_X_Next[3] := (aMat_A[3,1] * aVec_X[1]) + (aMat_A[3,2] * aVec_X[2]) + (aMat_A[3,3] * aVec_X[3]) + (aMat_A[3,4] * aVec_X[4]) + (aMat_A[3,5] * aVec_X[5]) + (aMat_A[3,6] * aVec_X[6]) + (aMat_A[3,7] * aVec_X[7]) + (aMat_A[3,8] * aVec_X[8])
                  + (aMat_B[3,1] * aVec_U[1]) + (aMat_B[3,2] * aVec_U[2]) + (aMat_B[3,3] * aVec_U[3]) + (aMat_B[3,4] * aVec_U[4]) + (aMat_B[3,5] * aVec_U[5]) + (aMat_B[3,6] * aVec_U[6]) + (aMat_B[3,7] * aVec_U[7]) + (aMat_B[3,8] * aVec_U[8])
                  + (aMat_L_Obs[3,1] * aVec_Innov[1]) + (aMat_L_Obs[3,2] * aVec_Innov[2]) + (aMat_L_Obs[3,3] * aVec_Innov[3]) + (aMat_L_Obs[3,4] * aVec_Innov[4]) + (aMat_L_Obs[3,5] * aVec_Innov[5]) + (aMat_L_Obs[3,6] * aVec_Innov[6]) + (aMat_L_Obs[3,7] * aVec_Innov[7]) + (aMat_L_Obs[3,8] * aVec_Innov[8]);
IF aVec_X_Next[3] < -50.0 THEN aVec_X_Next[3] := -50.0; END_IF;
IF aVec_X_Next[3] > 450.0 THEN aVec_X_Next[3] := 450.0; END_IF;
aVec_X_Next[4] := (aMat_A[4,1] * aVec_X[1]) + (aMat_A[4,2] * aVec_X[2]) + (aMat_A[4,3] * aVec_X[3]) + (aMat_A[4,4] * aVec_X[4]) + (aMat_A[4,5] * aVec_X[5]) + (aMat_A[4,6] * aVec_X[6]) + (aMat_A[4,7] * aVec_X[7]) + (aMat_A[4,8] * aVec_X[8])
                  + (aMat_B[4,1] * aVec_U[1]) + (aMat_B[4,2] * aVec_U[2]) + (aMat_B[4,3] * aVec_U[3]) + (aMat_B[4,4] * aVec_U[4]) + (aMat_B[4,5] * aVec_U[5]) + (aMat_B[4,6] * aVec_U[6]) + (aMat_B[4,7] * aVec_U[7]) + (aMat_B[4,8] * aVec_U[8])
                  + (aMat_L_Obs[4,1] * aVec_Innov[1]) + (aMat_L_Obs[4,2] * aVec_Innov[2]) + (aMat_L_Obs[4,3] * aVec_Innov[3]) + (aMat_L_Obs[4,4] * aVec_Innov[4]) + (aMat_L_Obs[4,5] * aVec_Innov[5]) + (aMat_L_Obs[4,6] * aVec_Innov[6]) + (aMat_L_Obs[4,7] * aVec_Innov[7]) + (aMat_L_Obs[4,8] * aVec_Innov[8]);
IF aVec_X_Next[4] < -50.0 THEN aVec_X_Next[4] := -50.0; END_IF;
IF aVec_X_Next[4] > 450.0 THEN aVec_X_Next[4] := 450.0; END_IF;
aVec_X_Next[5] := (aMat_A[5,1] * aVec_X[1]) + (aMat_A[5,2] * aVec_X[2]) + (aMat_A[5,3] * aVec_X[3]) + (aMat_A[5,4] * aVec_X[4]) + (aMat_A[5,5] * aVec_X[5]) + (aMat_A[5,6] * aVec_X[6]) + (aMat_A[5,7] * aVec_X[7]) + (aMat_A[5,8] * aVec_X[8])
                  + (aMat_B[5,1] * aVec_U[1]) + (aMat_B[5,2] * aVec_U[2]) + (aMat_B[5,3] * aVec_U[3]) + (aMat_B[5,4] * aVec_U[4]) + (aMat_B[5,5] * aVec_U[5]) + (aMat_B[5,6] * aVec_U[6]) + (aMat_B[5,7] * aVec_U[7]) + (aMat_B[5,8] * aVec_U[8])
                  + (aMat_L_Obs[5,1] * aVec_Innov[1]) + (aMat_L_Obs[5,2] * aVec_Innov[2]) + (aMat_L_Obs[5,3] * aVec_Innov[3]) + (aMat_L_Obs[5,4] * aVec_Innov[4]) + (aMat_L_Obs[5,5] * aVec_Innov[5]) + (aMat_L_Obs[5,6] * aVec_Innov[6]) + (aMat_L_Obs[5,7] * aVec_Innov[7]) + (aMat_L_Obs[5,8] * aVec_Innov[8]);
IF aVec_X_Next[5] < -50.0 THEN aVec_X_Next[5] := -50.0; END_IF;
IF aVec_X_Next[5] > 450.0 THEN aVec_X_Next[5] := 450.0; END_IF;
aVec_X_Next[6] := (aMat_A[6,1] * aVec_X[1]) + (aMat_A[6,2] * aVec_X[2]) + (aMat_A[6,3] * aVec_X[3]) + (aMat_A[6,4] * aVec_X[4]) + (aMat_A[6,5] * aVec_X[5]) + (aMat_A[6,6] * aVec_X[6]) + (aMat_A[6,7] * aVec_X[7]) + (aMat_A[6,8] * aVec_X[8])
                  + (aMat_B[6,1] * aVec_U[1]) + (aMat_B[6,2] * aVec_U[2]) + (aMat_B[6,3] * aVec_U[3]) + (aMat_B[6,4] * aVec_U[4]) + (aMat_B[6,5] * aVec_U[5]) + (aMat_B[6,6] * aVec_U[6]) + (aMat_B[6,7] * aVec_U[7]) + (aMat_B[6,8] * aVec_U[8])
                  + (aMat_L_Obs[6,1] * aVec_Innov[1]) + (aMat_L_Obs[6,2] * aVec_Innov[2]) + (aMat_L_Obs[6,3] * aVec_Innov[3]) + (aMat_L_Obs[6,4] * aVec_Innov[4]) + (aMat_L_Obs[6,5] * aVec_Innov[5]) + (aMat_L_Obs[6,6] * aVec_Innov[6]) + (aMat_L_Obs[6,7] * aVec_Innov[7]) + (aMat_L_Obs[6,8] * aVec_Innov[8]);
IF aVec_X_Next[6] < -50.0 THEN aVec_X_Next[6] := -50.0; END_IF;
IF aVec_X_Next[6] > 450.0 THEN aVec_X_Next[6] := 450.0; END_IF;
aVec_X_Next[7] := (aMat_A[7,1] * aVec_X[1]) + (aMat_A[7,2] * aVec_X[2]) + (aMat_A[7,3] * aVec_X[3]) + (aMat_A[7,4] * aVec_X[4]) + (aMat_A[7,5] * aVec_X[5]) + (aMat_A[7,6] * aVec_X[6]) + (aMat_A[7,7] * aVec_X[7]) + (aMat_A[7,8] * aVec_X[8])
                  + (aMat_B[7,1] * aVec_U[1]) + (aMat_B[7,2] * aVec_U[2]) + (aMat_B[7,3] * aVec_U[3]) + (aMat_B[7,4] * aVec_U[4]) + (aMat_B[7,5] * aVec_U[5]) + (aMat_B[7,6] * aVec_U[6]) + (aMat_B[7,7] * aVec_U[7]) + (aMat_B[7,8] * aVec_U[8])
                  + (aMat_L_Obs[7,1] * aVec_Innov[1]) + (aMat_L_Obs[7,2] * aVec_Innov[2]) + (aMat_L_Obs[7,3] * aVec_Innov[3]) + (aMat_L_Obs[7,4] * aVec_Innov[4]) + (aMat_L_Obs[7,5] * aVec_Innov[5]) + (aMat_L_Obs[7,6] * aVec_Innov[6]) + (aMat_L_Obs[7,7] * aVec_Innov[7]) + (aMat_L_Obs[7,8] * aVec_Innov[8]);
IF aVec_X_Next[7] < -50.0 THEN aVec_X_Next[7] := -50.0; END_IF;
IF aVec_X_Next[7] > 450.0 THEN aVec_X_Next[7] := 450.0; END_IF;
aVec_X_Next[8] := (aMat_A[8,1] * aVec_X[1]) + (aMat_A[8,2] * aVec_X[2]) + (aMat_A[8,3] * aVec_X[3]) + (aMat_A[8,4] * aVec_X[4]) + (aMat_A[8,5] * aVec_X[5]) + (aMat_A[8,6] * aVec_X[6]) + (aMat_A[8,7] * aVec_X[7]) + (aMat_A[8,8] * aVec_X[8])
                  + (aMat_B[8,1] * aVec_U[1]) + (aMat_B[8,2] * aVec_U[2]) + (aMat_B[8,3] * aVec_U[3]) + (aMat_B[8,4] * aVec_U[4]) + (aMat_B[8,5] * aVec_U[5]) + (aMat_B[8,6] * aVec_U[6]) + (aMat_B[8,7] * aVec_U[7]) + (aMat_B[8,8] * aVec_U[8])
                  + (aMat_L_Obs[8,1] * aVec_Innov[1]) + (aMat_L_Obs[8,2] * aVec_Innov[2]) + (aMat_L_Obs[8,3] * aVec_Innov[3]) + (aMat_L_Obs[8,4] * aVec_Innov[4]) + (aMat_L_Obs[8,5] * aVec_Innov[5]) + (aMat_L_Obs[8,6] * aVec_Innov[6]) + (aMat_L_Obs[8,7] * aVec_Innov[7]) + (aMat_L_Obs[8,8] * aVec_Innov[8]);
IF aVec_X_Next[8] < -50.0 THEN aVec_X_Next[8] := -50.0; END_IF;
IF aVec_X_Next[8] > 450.0 THEN aVec_X_Next[8] := 450.0; END_IF;

(* Commit state update x[k] <- x[k+1] *)
aVec_X[1] := aVec_X_Next[1];
aVec_X[2] := aVec_X_Next[2];
aVec_X[3] := aVec_X_Next[3];
aVec_X[4] := aVec_X_Next[4];
aVec_X[5] := aVec_X_Next[5];
aVec_X[6] := aVec_X_Next[6];
aVec_X[7] := aVec_X_Next[7];
aVec_X[8] := aVec_X_Next[8];

(* Step 2C: Per-Spindle (1..8) Dynamic Stick-Slip Stribeck Friction, VDI 2230 Clamp Load & Yield Observer *)
(* Geometry Constants (M16x1.5 Class 10.9 Subframe Mounting Bolt):                                       *)
(*   Pitch P = 1.5 mm = 0.0015 m; Pitch Diameter d2 = 15.026 mm = 0.015026 m;                           *)
(*   Thread Half-Angle alpha = 30 deg -> cos(30) = 0.8660254; Bearing Mean Diameter Dw = 22.4 mm        *)
(*   Effective Pitch Term = P / (2*pi) = 0.00023873 m; Thread Term = d2 / (2*cos30) = 0.00867527 m      *)
(*   Underhead Bearing Term = Dw / 2 = 0.0112000 m                                                      *)

(* --- Spindle 1 Stick-Slip Stribeck & Clamp-Load Observer --- *)
(* 1. Instantaneous Torque-Angle Gradient dT/dTheta [Nm/deg] & Second Derivative d2T/dTheta2 [Nm/deg2] *)
IF ABS(rSp1_Ang_Voted_deg - rSp1_PrevAngle_deg) > 0.08 THEN
    rSp1_TorqueRate_Nm_deg := (rSp1_Torq_Voted_Nm - rSp1_PrevTorque_Nm) / (rSp1_Ang_Voted_deg - rSp1_PrevAngle_deg);
    rSp1_TorqueAccel_Nm_deg2 := (rSp1_TorqueRate_Nm_deg - rSp1_PrevTorqueRate_Nm_deg) / ABS(rSp1_Ang_Voted_deg - rSp1_PrevAngle_deg);
    rSp1_PrevTorqueRate_Nm_deg := (0.35 * rSp1_TorqueRate_Nm_deg) + (0.65 * rSp1_PrevTorqueRate_Nm_deg);
ELSE
    rSp1_TorqueRate_Nm_deg := rSp1_PrevTorqueRate_Nm_deg * 0.96;
    rSp1_TorqueAccel_Nm_deg2 := 0.0;
END_IF;

(* 2. Stribeck Velocity-Weakening Stick-Slip Multiplier: mu_eff = mu_c + (mu_s - mu_c)*exp(-(v/v_s)^2) *)
(* Approximated cleanly with bounded rational Stribeck decay around critical speed v_s = 12.0 [rpm] *)
rSp1_StribeckFactor := 1.0 + (0.28 / (1.0 + ((ABS(rSp1_Speed_rpm) / 12.0) * (ABS(rSp1_Speed_rpm) / 12.0))));
IF rSp1_MotorTemp_degC > 55.0 THEN
    (* Thermal lubricant viscosity thinning increases micro-asperity friction [ratio] *)
    rSp1_MuThread := (0.125 * rSp1_StribeckFactor) + ((rSp1_MotorTemp_degC - 55.0) * 0.00025);
ELSE
    rSp1_MuThread := 0.125 * rSp1_StribeckFactor;
END_IF;
rSp1_MuUnderhead := 0.130 * rSp1_StribeckFactor;

(* 3. High-Frequency Stick-Slip Chatter Index via Innovation & Gradient Oscillation [Nm] *)
rSp1_StickSlipIndex := (0.80 * rSp1_StickSlipIndex) + (0.20 * ABS(aVec_Innov[1]));

(* 4. Prevailing Rundown Torque Baseline & Cross-Thread / Galling Detection *)
IF (iSp1_TightenStage = 2) AND (rSp1_Torq_Voted_Nm > 2.0) THEN
    rSp1_PrevailingTorq_Nm := (0.90 * rSp1_PrevailingTorq_Nm) + (0.10 * rSp1_Torq_Voted_Nm);
    IF (rSp1_Torq_Voted_Nm > (rSnugTorque_Nm * 0.55)) AND (rSp1_TorqueRate_Nm_deg > 4.2) AND (rSp1_Ang_Voted_deg < 180.0) THEN
        (* Early torque spike before minimum rundown turns indicates cross-threading or burred nut [Nm/deg] *)
        bSp1_CrossThreadFault := TRUE;
    END_IF;
END_IF;

(* 5. VDI 2230 Motosh Axial Bolt Clamp Load Calculation [kN]: F = (T - T_prevail) / (K_geom * 1000) *)
IF (rSp1_Torq_Voted_Nm > rSp1_PrevailingTorq_Nm) AND bSp1_SnugReached THEN
    rSp1_EstClampLoad_kN := (rSp1_Torq_Voted_Nm - rSp1_PrevailingTorq_Nm) / ((0.00023873 + (rSp1_MuThread * 0.00867527) + (rSp1_MuUnderhead * 0.0112000)) * 1000.0);
ELSE
    rSp1_EstClampLoad_kN := 0.0;
END_IF;
IF rSp1_EstClampLoad_kN < 0.0 THEN rSp1_EstClampLoad_kN := 0.0; END_IF;
IF rSp1_EstClampLoad_kN > 180.0 THEN rSp1_EstClampLoad_kN := 180.0; END_IF;

(* 6. Snug-Threshold Capture & Elastic-Plastic Yield-Point Detection *)
IF (NOT bSp1_SnugReached) AND (rSp1_Torq_Voted_Nm >= rSnugTorque_Nm) AND (iSp1_TightenStage >= 2) THEN
    bSp1_SnugReached := TRUE;
    rSp1_SnugAngleSnapshot_deg := rSp1_Ang_Voted_deg;
END_IF;
IF bSp1_SnugReached THEN
    rSp1_AnglePostSnug_deg := rSp1_Ang_Voted_deg - rSp1_SnugAngleSnapshot_deg;
    IF rSp1_AnglePostSnug_deg < 0.0 THEN rSp1_AnglePostSnug_deg := 0.0; END_IF;
    (* Yield detected when gradient drops below 45% of elastic slope after 45 deg post-snug *)
    IF (rSp1_AnglePostSnug_deg > 45.0) AND (rSp1_TorqueRate_Nm_deg < 1.15) AND (rSp1_TorqueAccel_Nm_deg2 < -0.04) THEN
        bSp1_YieldDetected := TRUE;
    END_IF;
ELSE
    rSp1_AnglePostSnug_deg := 0.0;
END_IF;

(* Latch previous scan snapshots for Spindle 1 *)
rSp1_PrevTorque_Nm := rSp1_Torq_Voted_Nm;
rSp1_PrevAngle_deg  := rSp1_Ang_Voted_deg;

(* --- Spindle 2 Stick-Slip Stribeck & Clamp-Load Observer --- *)
(* 1. Instantaneous Torque-Angle Gradient dT/dTheta [Nm/deg] & Second Derivative d2T/dTheta2 [Nm/deg2] *)
IF ABS(rSp2_Ang_Voted_deg - rSp2_PrevAngle_deg) > 0.08 THEN
    rSp2_TorqueRate_Nm_deg := (rSp2_Torq_Voted_Nm - rSp2_PrevTorque_Nm) / (rSp2_Ang_Voted_deg - rSp2_PrevAngle_deg);
    rSp2_TorqueAccel_Nm_deg2 := (rSp2_TorqueRate_Nm_deg - rSp2_PrevTorqueRate_Nm_deg) / ABS(rSp2_Ang_Voted_deg - rSp2_PrevAngle_deg);
    rSp2_PrevTorqueRate_Nm_deg := (0.35 * rSp2_TorqueRate_Nm_deg) + (0.65 * rSp2_PrevTorqueRate_Nm_deg);
ELSE
    rSp2_TorqueRate_Nm_deg := rSp2_PrevTorqueRate_Nm_deg * 0.96;
    rSp2_TorqueAccel_Nm_deg2 := 0.0;
END_IF;

(* 2. Stribeck Velocity-Weakening Stick-Slip Multiplier: mu_eff = mu_c + (mu_s - mu_c)*exp(-(v/v_s)^2) *)
(* Approximated cleanly with bounded rational Stribeck decay around critical speed v_s = 12.0 [rpm] *)
rSp2_StribeckFactor := 1.0 + (0.28 / (1.0 + ((ABS(rSp2_Speed_rpm) / 12.0) * (ABS(rSp2_Speed_rpm) / 12.0))));
IF rSp2_MotorTemp_degC > 55.0 THEN
    (* Thermal lubricant viscosity thinning increases micro-asperity friction [ratio] *)
    rSp2_MuThread := (0.125 * rSp2_StribeckFactor) + ((rSp2_MotorTemp_degC - 55.0) * 0.00025);
ELSE
    rSp2_MuThread := 0.125 * rSp2_StribeckFactor;
END_IF;
rSp2_MuUnderhead := 0.130 * rSp2_StribeckFactor;

(* 3. High-Frequency Stick-Slip Chatter Index via Innovation & Gradient Oscillation [Nm] *)
rSp2_StickSlipIndex := (0.80 * rSp2_StickSlipIndex) + (0.20 * ABS(aVec_Innov[2]));

(* 4. Prevailing Rundown Torque Baseline & Cross-Thread / Galling Detection *)
IF (iSp2_TightenStage = 2) AND (rSp2_Torq_Voted_Nm > 2.0) THEN
    rSp2_PrevailingTorq_Nm := (0.90 * rSp2_PrevailingTorq_Nm) + (0.10 * rSp2_Torq_Voted_Nm);
    IF (rSp2_Torq_Voted_Nm > (rSnugTorque_Nm * 0.55)) AND (rSp2_TorqueRate_Nm_deg > 4.2) AND (rSp2_Ang_Voted_deg < 180.0) THEN
        (* Early torque spike before minimum rundown turns indicates cross-threading or burred nut [Nm/deg] *)
        bSp2_CrossThreadFault := TRUE;
    END_IF;
END_IF;

(* 5. VDI 2230 Motosh Axial Bolt Clamp Load Calculation [kN]: F = (T - T_prevail) / (K_geom * 1000) *)
IF (rSp2_Torq_Voted_Nm > rSp2_PrevailingTorq_Nm) AND bSp2_SnugReached THEN
    rSp2_EstClampLoad_kN := (rSp2_Torq_Voted_Nm - rSp2_PrevailingTorq_Nm) / ((0.00023873 + (rSp2_MuThread * 0.00867527) + (rSp2_MuUnderhead * 0.0112000)) * 1000.0);
ELSE
    rSp2_EstClampLoad_kN := 0.0;
END_IF;
IF rSp2_EstClampLoad_kN < 0.0 THEN rSp2_EstClampLoad_kN := 0.0; END_IF;
IF rSp2_EstClampLoad_kN > 180.0 THEN rSp2_EstClampLoad_kN := 180.0; END_IF;

(* 6. Snug-Threshold Capture & Elastic-Plastic Yield-Point Detection *)
IF (NOT bSp2_SnugReached) AND (rSp2_Torq_Voted_Nm >= rSnugTorque_Nm) AND (iSp2_TightenStage >= 2) THEN
    bSp2_SnugReached := TRUE;
    rSp2_SnugAngleSnapshot_deg := rSp2_Ang_Voted_deg;
END_IF;
IF bSp2_SnugReached THEN
    rSp2_AnglePostSnug_deg := rSp2_Ang_Voted_deg - rSp2_SnugAngleSnapshot_deg;
    IF rSp2_AnglePostSnug_deg < 0.0 THEN rSp2_AnglePostSnug_deg := 0.0; END_IF;
    (* Yield detected when gradient drops below 45% of elastic slope after 45 deg post-snug *)
    IF (rSp2_AnglePostSnug_deg > 45.0) AND (rSp2_TorqueRate_Nm_deg < 1.15) AND (rSp2_TorqueAccel_Nm_deg2 < -0.04) THEN
        bSp2_YieldDetected := TRUE;
    END_IF;
ELSE
    rSp2_AnglePostSnug_deg := 0.0;
END_IF;

(* Latch previous scan snapshots for Spindle 2 *)
rSp2_PrevTorque_Nm := rSp2_Torq_Voted_Nm;
rSp2_PrevAngle_deg  := rSp2_Ang_Voted_deg;

(* --- Spindle 3 Stick-Slip Stribeck & Clamp-Load Observer --- *)
(* 1. Instantaneous Torque-Angle Gradient dT/dTheta [Nm/deg] & Second Derivative d2T/dTheta2 [Nm/deg2] *)
IF ABS(rSp3_Ang_Voted_deg - rSp3_PrevAngle_deg) > 0.08 THEN
    rSp3_TorqueRate_Nm_deg := (rSp3_Torq_Voted_Nm - rSp3_PrevTorque_Nm) / (rSp3_Ang_Voted_deg - rSp3_PrevAngle_deg);
    rSp3_TorqueAccel_Nm_deg2 := (rSp3_TorqueRate_Nm_deg - rSp3_PrevTorqueRate_Nm_deg) / ABS(rSp3_Ang_Voted_deg - rSp3_PrevAngle_deg);
    rSp3_PrevTorqueRate_Nm_deg := (0.35 * rSp3_TorqueRate_Nm_deg) + (0.65 * rSp3_PrevTorqueRate_Nm_deg);
ELSE
    rSp3_TorqueRate_Nm_deg := rSp3_PrevTorqueRate_Nm_deg * 0.96;
    rSp3_TorqueAccel_Nm_deg2 := 0.0;
END_IF;

(* 2. Stribeck Velocity-Weakening Stick-Slip Multiplier: mu_eff = mu_c + (mu_s - mu_c)*exp(-(v/v_s)^2) *)
(* Approximated cleanly with bounded rational Stribeck decay around critical speed v_s = 12.0 [rpm] *)
rSp3_StribeckFactor := 1.0 + (0.28 / (1.0 + ((ABS(rSp3_Speed_rpm) / 12.0) * (ABS(rSp3_Speed_rpm) / 12.0))));
IF rSp3_MotorTemp_degC > 55.0 THEN
    (* Thermal lubricant viscosity thinning increases micro-asperity friction [ratio] *)
    rSp3_MuThread := (0.125 * rSp3_StribeckFactor) + ((rSp3_MotorTemp_degC - 55.0) * 0.00025);
ELSE
    rSp3_MuThread := 0.125 * rSp3_StribeckFactor;
END_IF;
rSp3_MuUnderhead := 0.130 * rSp3_StribeckFactor;

(* 3. High-Frequency Stick-Slip Chatter Index via Innovation & Gradient Oscillation [Nm] *)
rSp3_StickSlipIndex := (0.80 * rSp3_StickSlipIndex) + (0.20 * ABS(aVec_Innov[3]));

(* 4. Prevailing Rundown Torque Baseline & Cross-Thread / Galling Detection *)
IF (iSp3_TightenStage = 2) AND (rSp3_Torq_Voted_Nm > 2.0) THEN
    rSp3_PrevailingTorq_Nm := (0.90 * rSp3_PrevailingTorq_Nm) + (0.10 * rSp3_Torq_Voted_Nm);
    IF (rSp3_Torq_Voted_Nm > (rSnugTorque_Nm * 0.55)) AND (rSp3_TorqueRate_Nm_deg > 4.2) AND (rSp3_Ang_Voted_deg < 180.0) THEN
        (* Early torque spike before minimum rundown turns indicates cross-threading or burred nut [Nm/deg] *)
        bSp3_CrossThreadFault := TRUE;
    END_IF;
END_IF;

(* 5. VDI 2230 Motosh Axial Bolt Clamp Load Calculation [kN]: F = (T - T_prevail) / (K_geom * 1000) *)
IF (rSp3_Torq_Voted_Nm > rSp3_PrevailingTorq_Nm) AND bSp3_SnugReached THEN
    rSp3_EstClampLoad_kN := (rSp3_Torq_Voted_Nm - rSp3_PrevailingTorq_Nm) / ((0.00023873 + (rSp3_MuThread * 0.00867527) + (rSp3_MuUnderhead * 0.0112000)) * 1000.0);
ELSE
    rSp3_EstClampLoad_kN := 0.0;
END_IF;
IF rSp3_EstClampLoad_kN < 0.0 THEN rSp3_EstClampLoad_kN := 0.0; END_IF;
IF rSp3_EstClampLoad_kN > 180.0 THEN rSp3_EstClampLoad_kN := 180.0; END_IF;

(* 6. Snug-Threshold Capture & Elastic-Plastic Yield-Point Detection *)
IF (NOT bSp3_SnugReached) AND (rSp3_Torq_Voted_Nm >= rSnugTorque_Nm) AND (iSp3_TightenStage >= 2) THEN
    bSp3_SnugReached := TRUE;
    rSp3_SnugAngleSnapshot_deg := rSp3_Ang_Voted_deg;
END_IF;
IF bSp3_SnugReached THEN
    rSp3_AnglePostSnug_deg := rSp3_Ang_Voted_deg - rSp3_SnugAngleSnapshot_deg;
    IF rSp3_AnglePostSnug_deg < 0.0 THEN rSp3_AnglePostSnug_deg := 0.0; END_IF;
    (* Yield detected when gradient drops below 45% of elastic slope after 45 deg post-snug *)
    IF (rSp3_AnglePostSnug_deg > 45.0) AND (rSp3_TorqueRate_Nm_deg < 1.15) AND (rSp3_TorqueAccel_Nm_deg2 < -0.04) THEN
        bSp3_YieldDetected := TRUE;
    END_IF;
ELSE
    rSp3_AnglePostSnug_deg := 0.0;
END_IF;

(* Latch previous scan snapshots for Spindle 3 *)
rSp3_PrevTorque_Nm := rSp3_Torq_Voted_Nm;
rSp3_PrevAngle_deg  := rSp3_Ang_Voted_deg;

(* --- Spindle 4 Stick-Slip Stribeck & Clamp-Load Observer --- *)
(* 1. Instantaneous Torque-Angle Gradient dT/dTheta [Nm/deg] & Second Derivative d2T/dTheta2 [Nm/deg2] *)
IF ABS(rSp4_Ang_Voted_deg - rSp4_PrevAngle_deg) > 0.08 THEN
    rSp4_TorqueRate_Nm_deg := (rSp4_Torq_Voted_Nm - rSp4_PrevTorque_Nm) / (rSp4_Ang_Voted_deg - rSp4_PrevAngle_deg);
    rSp4_TorqueAccel_Nm_deg2 := (rSp4_TorqueRate_Nm_deg - rSp4_PrevTorqueRate_Nm_deg) / ABS(rSp4_Ang_Voted_deg - rSp4_PrevAngle_deg);
    rSp4_PrevTorqueRate_Nm_deg := (0.35 * rSp4_TorqueRate_Nm_deg) + (0.65 * rSp4_PrevTorqueRate_Nm_deg);
ELSE
    rSp4_TorqueRate_Nm_deg := rSp4_PrevTorqueRate_Nm_deg * 0.96;
    rSp4_TorqueAccel_Nm_deg2 := 0.0;
END_IF;

(* 2. Stribeck Velocity-Weakening Stick-Slip Multiplier: mu_eff = mu_c + (mu_s - mu_c)*exp(-(v/v_s)^2) *)
(* Approximated cleanly with bounded rational Stribeck decay around critical speed v_s = 12.0 [rpm] *)
rSp4_StribeckFactor := 1.0 + (0.28 / (1.0 + ((ABS(rSp4_Speed_rpm) / 12.0) * (ABS(rSp4_Speed_rpm) / 12.0))));
IF rSp4_MotorTemp_degC > 55.0 THEN
    (* Thermal lubricant viscosity thinning increases micro-asperity friction [ratio] *)
    rSp4_MuThread := (0.125 * rSp4_StribeckFactor) + ((rSp4_MotorTemp_degC - 55.0) * 0.00025);
ELSE
    rSp4_MuThread := 0.125 * rSp4_StribeckFactor;
END_IF;
rSp4_MuUnderhead := 0.130 * rSp4_StribeckFactor;

(* 3. High-Frequency Stick-Slip Chatter Index via Innovation & Gradient Oscillation [Nm] *)
rSp4_StickSlipIndex := (0.80 * rSp4_StickSlipIndex) + (0.20 * ABS(aVec_Innov[4]));

(* 4. Prevailing Rundown Torque Baseline & Cross-Thread / Galling Detection *)
IF (iSp4_TightenStage = 2) AND (rSp4_Torq_Voted_Nm > 2.0) THEN
    rSp4_PrevailingTorq_Nm := (0.90 * rSp4_PrevailingTorq_Nm) + (0.10 * rSp4_Torq_Voted_Nm);
    IF (rSp4_Torq_Voted_Nm > (rSnugTorque_Nm * 0.55)) AND (rSp4_TorqueRate_Nm_deg > 4.2) AND (rSp4_Ang_Voted_deg < 180.0) THEN
        (* Early torque spike before minimum rundown turns indicates cross-threading or burred nut [Nm/deg] *)
        bSp4_CrossThreadFault := TRUE;
    END_IF;
END_IF;

(* 5. VDI 2230 Motosh Axial Bolt Clamp Load Calculation [kN]: F = (T - T_prevail) / (K_geom * 1000) *)
IF (rSp4_Torq_Voted_Nm > rSp4_PrevailingTorq_Nm) AND bSp4_SnugReached THEN
    rSp4_EstClampLoad_kN := (rSp4_Torq_Voted_Nm - rSp4_PrevailingTorq_Nm) / ((0.00023873 + (rSp4_MuThread * 0.00867527) + (rSp4_MuUnderhead * 0.0112000)) * 1000.0);
ELSE
    rSp4_EstClampLoad_kN := 0.0;
END_IF;
IF rSp4_EstClampLoad_kN < 0.0 THEN rSp4_EstClampLoad_kN := 0.0; END_IF;
IF rSp4_EstClampLoad_kN > 180.0 THEN rSp4_EstClampLoad_kN := 180.0; END_IF;

(* 6. Snug-Threshold Capture & Elastic-Plastic Yield-Point Detection *)
IF (NOT bSp4_SnugReached) AND (rSp4_Torq_Voted_Nm >= rSnugTorque_Nm) AND (iSp4_TightenStage >= 2) THEN
    bSp4_SnugReached := TRUE;
    rSp4_SnugAngleSnapshot_deg := rSp4_Ang_Voted_deg;
END_IF;
IF bSp4_SnugReached THEN
    rSp4_AnglePostSnug_deg := rSp4_Ang_Voted_deg - rSp4_SnugAngleSnapshot_deg;
    IF rSp4_AnglePostSnug_deg < 0.0 THEN rSp4_AnglePostSnug_deg := 0.0; END_IF;
    (* Yield detected when gradient drops below 45% of elastic slope after 45 deg post-snug *)
    IF (rSp4_AnglePostSnug_deg > 45.0) AND (rSp4_TorqueRate_Nm_deg < 1.15) AND (rSp4_TorqueAccel_Nm_deg2 < -0.04) THEN
        bSp4_YieldDetected := TRUE;
    END_IF;
ELSE
    rSp4_AnglePostSnug_deg := 0.0;
END_IF;

(* Latch previous scan snapshots for Spindle 4 *)
rSp4_PrevTorque_Nm := rSp4_Torq_Voted_Nm;
rSp4_PrevAngle_deg  := rSp4_Ang_Voted_deg;

(* --- Spindle 5 Stick-Slip Stribeck & Clamp-Load Observer --- *)
(* 1. Instantaneous Torque-Angle Gradient dT/dTheta [Nm/deg] & Second Derivative d2T/dTheta2 [Nm/deg2] *)
IF ABS(rSp5_Ang_Voted_deg - rSp5_PrevAngle_deg) > 0.08 THEN
    rSp5_TorqueRate_Nm_deg := (rSp5_Torq_Voted_Nm - rSp5_PrevTorque_Nm) / (rSp5_Ang_Voted_deg - rSp5_PrevAngle_deg);
    rSp5_TorqueAccel_Nm_deg2 := (rSp5_TorqueRate_Nm_deg - rSp5_PrevTorqueRate_Nm_deg) / ABS(rSp5_Ang_Voted_deg - rSp5_PrevAngle_deg);
    rSp5_PrevTorqueRate_Nm_deg := (0.35 * rSp5_TorqueRate_Nm_deg) + (0.65 * rSp5_PrevTorqueRate_Nm_deg);
ELSE
    rSp5_TorqueRate_Nm_deg := rSp5_PrevTorqueRate_Nm_deg * 0.96;
    rSp5_TorqueAccel_Nm_deg2 := 0.0;
END_IF;

(* 2. Stribeck Velocity-Weakening Stick-Slip Multiplier: mu_eff = mu_c + (mu_s - mu_c)*exp(-(v/v_s)^2) *)
(* Approximated cleanly with bounded rational Stribeck decay around critical speed v_s = 12.0 [rpm] *)
rSp5_StribeckFactor := 1.0 + (0.28 / (1.0 + ((ABS(rSp5_Speed_rpm) / 12.0) * (ABS(rSp5_Speed_rpm) / 12.0))));
IF rSp5_MotorTemp_degC > 55.0 THEN
    (* Thermal lubricant viscosity thinning increases micro-asperity friction [ratio] *)
    rSp5_MuThread := (0.125 * rSp5_StribeckFactor) + ((rSp5_MotorTemp_degC - 55.0) * 0.00025);
ELSE
    rSp5_MuThread := 0.125 * rSp5_StribeckFactor;
END_IF;
rSp5_MuUnderhead := 0.130 * rSp5_StribeckFactor;

(* 3. High-Frequency Stick-Slip Chatter Index via Innovation & Gradient Oscillation [Nm] *)
rSp5_StickSlipIndex := (0.80 * rSp5_StickSlipIndex) + (0.20 * ABS(aVec_Innov[5]));

(* 4. Prevailing Rundown Torque Baseline & Cross-Thread / Galling Detection *)
IF (iSp5_TightenStage = 2) AND (rSp5_Torq_Voted_Nm > 2.0) THEN
    rSp5_PrevailingTorq_Nm := (0.90 * rSp5_PrevailingTorq_Nm) + (0.10 * rSp5_Torq_Voted_Nm);
    IF (rSp5_Torq_Voted_Nm > (rSnugTorque_Nm * 0.55)) AND (rSp5_TorqueRate_Nm_deg > 4.2) AND (rSp5_Ang_Voted_deg < 180.0) THEN
        (* Early torque spike before minimum rundown turns indicates cross-threading or burred nut [Nm/deg] *)
        bSp5_CrossThreadFault := TRUE;
    END_IF;
END_IF;

(* 5. VDI 2230 Motosh Axial Bolt Clamp Load Calculation [kN]: F = (T - T_prevail) / (K_geom * 1000) *)
IF (rSp5_Torq_Voted_Nm > rSp5_PrevailingTorq_Nm) AND bSp5_SnugReached THEN
    rSp5_EstClampLoad_kN := (rSp5_Torq_Voted_Nm - rSp5_PrevailingTorq_Nm) / ((0.00023873 + (rSp5_MuThread * 0.00867527) + (rSp5_MuUnderhead * 0.0112000)) * 1000.0);
ELSE
    rSp5_EstClampLoad_kN := 0.0;
END_IF;
IF rSp5_EstClampLoad_kN < 0.0 THEN rSp5_EstClampLoad_kN := 0.0; END_IF;
IF rSp5_EstClampLoad_kN > 180.0 THEN rSp5_EstClampLoad_kN := 180.0; END_IF;

(* 6. Snug-Threshold Capture & Elastic-Plastic Yield-Point Detection *)
IF (NOT bSp5_SnugReached) AND (rSp5_Torq_Voted_Nm >= rSnugTorque_Nm) AND (iSp5_TightenStage >= 2) THEN
    bSp5_SnugReached := TRUE;
    rSp5_SnugAngleSnapshot_deg := rSp5_Ang_Voted_deg;
END_IF;
IF bSp5_SnugReached THEN
    rSp5_AnglePostSnug_deg := rSp5_Ang_Voted_deg - rSp5_SnugAngleSnapshot_deg;
    IF rSp5_AnglePostSnug_deg < 0.0 THEN rSp5_AnglePostSnug_deg := 0.0; END_IF;
    (* Yield detected when gradient drops below 45% of elastic slope after 45 deg post-snug *)
    IF (rSp5_AnglePostSnug_deg > 45.0) AND (rSp5_TorqueRate_Nm_deg < 1.15) AND (rSp5_TorqueAccel_Nm_deg2 < -0.04) THEN
        bSp5_YieldDetected := TRUE;
    END_IF;
ELSE
    rSp5_AnglePostSnug_deg := 0.0;
END_IF;

(* Latch previous scan snapshots for Spindle 5 *)
rSp5_PrevTorque_Nm := rSp5_Torq_Voted_Nm;
rSp5_PrevAngle_deg  := rSp5_Ang_Voted_deg;

(* --- Spindle 6 Stick-Slip Stribeck & Clamp-Load Observer --- *)
(* 1. Instantaneous Torque-Angle Gradient dT/dTheta [Nm/deg] & Second Derivative d2T/dTheta2 [Nm/deg2] *)
IF ABS(rSp6_Ang_Voted_deg - rSp6_PrevAngle_deg) > 0.08 THEN
    rSp6_TorqueRate_Nm_deg := (rSp6_Torq_Voted_Nm - rSp6_PrevTorque_Nm) / (rSp6_Ang_Voted_deg - rSp6_PrevAngle_deg);
    rSp6_TorqueAccel_Nm_deg2 := (rSp6_TorqueRate_Nm_deg - rSp6_PrevTorqueRate_Nm_deg) / ABS(rSp6_Ang_Voted_deg - rSp6_PrevAngle_deg);
    rSp6_PrevTorqueRate_Nm_deg := (0.35 * rSp6_TorqueRate_Nm_deg) + (0.65 * rSp6_PrevTorqueRate_Nm_deg);
ELSE
    rSp6_TorqueRate_Nm_deg := rSp6_PrevTorqueRate_Nm_deg * 0.96;
    rSp6_TorqueAccel_Nm_deg2 := 0.0;
END_IF;

(* 2. Stribeck Velocity-Weakening Stick-Slip Multiplier: mu_eff = mu_c + (mu_s - mu_c)*exp(-(v/v_s)^2) *)
(* Approximated cleanly with bounded rational Stribeck decay around critical speed v_s = 12.0 [rpm] *)
rSp6_StribeckFactor := 1.0 + (0.28 / (1.0 + ((ABS(rSp6_Speed_rpm) / 12.0) * (ABS(rSp6_Speed_rpm) / 12.0))));
IF rSp6_MotorTemp_degC > 55.0 THEN
    (* Thermal lubricant viscosity thinning increases micro-asperity friction [ratio] *)
    rSp6_MuThread := (0.125 * rSp6_StribeckFactor) + ((rSp6_MotorTemp_degC - 55.0) * 0.00025);
ELSE
    rSp6_MuThread := 0.125 * rSp6_StribeckFactor;
END_IF;
rSp6_MuUnderhead := 0.130 * rSp6_StribeckFactor;

(* 3. High-Frequency Stick-Slip Chatter Index via Innovation & Gradient Oscillation [Nm] *)
rSp6_StickSlipIndex := (0.80 * rSp6_StickSlipIndex) + (0.20 * ABS(aVec_Innov[6]));

(* 4. Prevailing Rundown Torque Baseline & Cross-Thread / Galling Detection *)
IF (iSp6_TightenStage = 2) AND (rSp6_Torq_Voted_Nm > 2.0) THEN
    rSp6_PrevailingTorq_Nm := (0.90 * rSp6_PrevailingTorq_Nm) + (0.10 * rSp6_Torq_Voted_Nm);
    IF (rSp6_Torq_Voted_Nm > (rSnugTorque_Nm * 0.55)) AND (rSp6_TorqueRate_Nm_deg > 4.2) AND (rSp6_Ang_Voted_deg < 180.0) THEN
        (* Early torque spike before minimum rundown turns indicates cross-threading or burred nut [Nm/deg] *)
        bSp6_CrossThreadFault := TRUE;
    END_IF;
END_IF;

(* 5. VDI 2230 Motosh Axial Bolt Clamp Load Calculation [kN]: F = (T - T_prevail) / (K_geom * 1000) *)
IF (rSp6_Torq_Voted_Nm > rSp6_PrevailingTorq_Nm) AND bSp6_SnugReached THEN
    rSp6_EstClampLoad_kN := (rSp6_Torq_Voted_Nm - rSp6_PrevailingTorq_Nm) / ((0.00023873 + (rSp6_MuThread * 0.00867527) + (rSp6_MuUnderhead * 0.0112000)) * 1000.0);
ELSE
    rSp6_EstClampLoad_kN := 0.0;
END_IF;
IF rSp6_EstClampLoad_kN < 0.0 THEN rSp6_EstClampLoad_kN := 0.0; END_IF;
IF rSp6_EstClampLoad_kN > 180.0 THEN rSp6_EstClampLoad_kN := 180.0; END_IF;

(* 6. Snug-Threshold Capture & Elastic-Plastic Yield-Point Detection *)
IF (NOT bSp6_SnugReached) AND (rSp6_Torq_Voted_Nm >= rSnugTorque_Nm) AND (iSp6_TightenStage >= 2) THEN
    bSp6_SnugReached := TRUE;
    rSp6_SnugAngleSnapshot_deg := rSp6_Ang_Voted_deg;
END_IF;
IF bSp6_SnugReached THEN
    rSp6_AnglePostSnug_deg := rSp6_Ang_Voted_deg - rSp6_SnugAngleSnapshot_deg;
    IF rSp6_AnglePostSnug_deg < 0.0 THEN rSp6_AnglePostSnug_deg := 0.0; END_IF;
    (* Yield detected when gradient drops below 45% of elastic slope after 45 deg post-snug *)
    IF (rSp6_AnglePostSnug_deg > 45.0) AND (rSp6_TorqueRate_Nm_deg < 1.15) AND (rSp6_TorqueAccel_Nm_deg2 < -0.04) THEN
        bSp6_YieldDetected := TRUE;
    END_IF;
ELSE
    rSp6_AnglePostSnug_deg := 0.0;
END_IF;

(* Latch previous scan snapshots for Spindle 6 *)
rSp6_PrevTorque_Nm := rSp6_Torq_Voted_Nm;
rSp6_PrevAngle_deg  := rSp6_Ang_Voted_deg;

(* --- Spindle 7 Stick-Slip Stribeck & Clamp-Load Observer --- *)
(* 1. Instantaneous Torque-Angle Gradient dT/dTheta [Nm/deg] & Second Derivative d2T/dTheta2 [Nm/deg2] *)
IF ABS(rSp7_Ang_Voted_deg - rSp7_PrevAngle_deg) > 0.08 THEN
    rSp7_TorqueRate_Nm_deg := (rSp7_Torq_Voted_Nm - rSp7_PrevTorque_Nm) / (rSp7_Ang_Voted_deg - rSp7_PrevAngle_deg);
    rSp7_TorqueAccel_Nm_deg2 := (rSp7_TorqueRate_Nm_deg - rSp7_PrevTorqueRate_Nm_deg) / ABS(rSp7_Ang_Voted_deg - rSp7_PrevAngle_deg);
    rSp7_PrevTorqueRate_Nm_deg := (0.35 * rSp7_TorqueRate_Nm_deg) + (0.65 * rSp7_PrevTorqueRate_Nm_deg);
ELSE
    rSp7_TorqueRate_Nm_deg := rSp7_PrevTorqueRate_Nm_deg * 0.96;
    rSp7_TorqueAccel_Nm_deg2 := 0.0;
END_IF;

(* 2. Stribeck Velocity-Weakening Stick-Slip Multiplier: mu_eff = mu_c + (mu_s - mu_c)*exp(-(v/v_s)^2) *)
(* Approximated cleanly with bounded rational Stribeck decay around critical speed v_s = 12.0 [rpm] *)
rSp7_StribeckFactor := 1.0 + (0.28 / (1.0 + ((ABS(rSp7_Speed_rpm) / 12.0) * (ABS(rSp7_Speed_rpm) / 12.0))));
IF rSp7_MotorTemp_degC > 55.0 THEN
    (* Thermal lubricant viscosity thinning increases micro-asperity friction [ratio] *)
    rSp7_MuThread := (0.125 * rSp7_StribeckFactor) + ((rSp7_MotorTemp_degC - 55.0) * 0.00025);
ELSE
    rSp7_MuThread := 0.125 * rSp7_StribeckFactor;
END_IF;
rSp7_MuUnderhead := 0.130 * rSp7_StribeckFactor;

(* 3. High-Frequency Stick-Slip Chatter Index via Innovation & Gradient Oscillation [Nm] *)
rSp7_StickSlipIndex := (0.80 * rSp7_StickSlipIndex) + (0.20 * ABS(aVec_Innov[7]));

(* 4. Prevailing Rundown Torque Baseline & Cross-Thread / Galling Detection *)
IF (iSp7_TightenStage = 2) AND (rSp7_Torq_Voted_Nm > 2.0) THEN
    rSp7_PrevailingTorq_Nm := (0.90 * rSp7_PrevailingTorq_Nm) + (0.10 * rSp7_Torq_Voted_Nm);
    IF (rSp7_Torq_Voted_Nm > (rSnugTorque_Nm * 0.55)) AND (rSp7_TorqueRate_Nm_deg > 4.2) AND (rSp7_Ang_Voted_deg < 180.0) THEN
        (* Early torque spike before minimum rundown turns indicates cross-threading or burred nut [Nm/deg] *)
        bSp7_CrossThreadFault := TRUE;
    END_IF;
END_IF;

(* 5. VDI 2230 Motosh Axial Bolt Clamp Load Calculation [kN]: F = (T - T_prevail) / (K_geom * 1000) *)
IF (rSp7_Torq_Voted_Nm > rSp7_PrevailingTorq_Nm) AND bSp7_SnugReached THEN
    rSp7_EstClampLoad_kN := (rSp7_Torq_Voted_Nm - rSp7_PrevailingTorq_Nm) / ((0.00023873 + (rSp7_MuThread * 0.00867527) + (rSp7_MuUnderhead * 0.0112000)) * 1000.0);
ELSE
    rSp7_EstClampLoad_kN := 0.0;
END_IF;
IF rSp7_EstClampLoad_kN < 0.0 THEN rSp7_EstClampLoad_kN := 0.0; END_IF;
IF rSp7_EstClampLoad_kN > 180.0 THEN rSp7_EstClampLoad_kN := 180.0; END_IF;

(* 6. Snug-Threshold Capture & Elastic-Plastic Yield-Point Detection *)
IF (NOT bSp7_SnugReached) AND (rSp7_Torq_Voted_Nm >= rSnugTorque_Nm) AND (iSp7_TightenStage >= 2) THEN
    bSp7_SnugReached := TRUE;
    rSp7_SnugAngleSnapshot_deg := rSp7_Ang_Voted_deg;
END_IF;
IF bSp7_SnugReached THEN
    rSp7_AnglePostSnug_deg := rSp7_Ang_Voted_deg - rSp7_SnugAngleSnapshot_deg;
    IF rSp7_AnglePostSnug_deg < 0.0 THEN rSp7_AnglePostSnug_deg := 0.0; END_IF;
    (* Yield detected when gradient drops below 45% of elastic slope after 45 deg post-snug *)
    IF (rSp7_AnglePostSnug_deg > 45.0) AND (rSp7_TorqueRate_Nm_deg < 1.15) AND (rSp7_TorqueAccel_Nm_deg2 < -0.04) THEN
        bSp7_YieldDetected := TRUE;
    END_IF;
ELSE
    rSp7_AnglePostSnug_deg := 0.0;
END_IF;

(* Latch previous scan snapshots for Spindle 7 *)
rSp7_PrevTorque_Nm := rSp7_Torq_Voted_Nm;
rSp7_PrevAngle_deg  := rSp7_Ang_Voted_deg;

(* --- Spindle 8 Stick-Slip Stribeck & Clamp-Load Observer --- *)
(* 1. Instantaneous Torque-Angle Gradient dT/dTheta [Nm/deg] & Second Derivative d2T/dTheta2 [Nm/deg2] *)
IF ABS(rSp8_Ang_Voted_deg - rSp8_PrevAngle_deg) > 0.08 THEN
    rSp8_TorqueRate_Nm_deg := (rSp8_Torq_Voted_Nm - rSp8_PrevTorque_Nm) / (rSp8_Ang_Voted_deg - rSp8_PrevAngle_deg);
    rSp8_TorqueAccel_Nm_deg2 := (rSp8_TorqueRate_Nm_deg - rSp8_PrevTorqueRate_Nm_deg) / ABS(rSp8_Ang_Voted_deg - rSp8_PrevAngle_deg);
    rSp8_PrevTorqueRate_Nm_deg := (0.35 * rSp8_TorqueRate_Nm_deg) + (0.65 * rSp8_PrevTorqueRate_Nm_deg);
ELSE
    rSp8_TorqueRate_Nm_deg := rSp8_PrevTorqueRate_Nm_deg * 0.96;
    rSp8_TorqueAccel_Nm_deg2 := 0.0;
END_IF;

(* 2. Stribeck Velocity-Weakening Stick-Slip Multiplier: mu_eff = mu_c + (mu_s - mu_c)*exp(-(v/v_s)^2) *)
(* Approximated cleanly with bounded rational Stribeck decay around critical speed v_s = 12.0 [rpm] *)
rSp8_StribeckFactor := 1.0 + (0.28 / (1.0 + ((ABS(rSp8_Speed_rpm) / 12.0) * (ABS(rSp8_Speed_rpm) / 12.0))));
IF rSp8_MotorTemp_degC > 55.0 THEN
    (* Thermal lubricant viscosity thinning increases micro-asperity friction [ratio] *)
    rSp8_MuThread := (0.125 * rSp8_StribeckFactor) + ((rSp8_MotorTemp_degC - 55.0) * 0.00025);
ELSE
    rSp8_MuThread := 0.125 * rSp8_StribeckFactor;
END_IF;
rSp8_MuUnderhead := 0.130 * rSp8_StribeckFactor;

(* 3. High-Frequency Stick-Slip Chatter Index via Innovation & Gradient Oscillation [Nm] *)
rSp8_StickSlipIndex := (0.80 * rSp8_StickSlipIndex) + (0.20 * ABS(aVec_Innov[8]));

(* 4. Prevailing Rundown Torque Baseline & Cross-Thread / Galling Detection *)
IF (iSp8_TightenStage = 2) AND (rSp8_Torq_Voted_Nm > 2.0) THEN
    rSp8_PrevailingTorq_Nm := (0.90 * rSp8_PrevailingTorq_Nm) + (0.10 * rSp8_Torq_Voted_Nm);
    IF (rSp8_Torq_Voted_Nm > (rSnugTorque_Nm * 0.55)) AND (rSp8_TorqueRate_Nm_deg > 4.2) AND (rSp8_Ang_Voted_deg < 180.0) THEN
        (* Early torque spike before minimum rundown turns indicates cross-threading or burred nut [Nm/deg] *)
        bSp8_CrossThreadFault := TRUE;
    END_IF;
END_IF;

(* 5. VDI 2230 Motosh Axial Bolt Clamp Load Calculation [kN]: F = (T - T_prevail) / (K_geom * 1000) *)
IF (rSp8_Torq_Voted_Nm > rSp8_PrevailingTorq_Nm) AND bSp8_SnugReached THEN
    rSp8_EstClampLoad_kN := (rSp8_Torq_Voted_Nm - rSp8_PrevailingTorq_Nm) / ((0.00023873 + (rSp8_MuThread * 0.00867527) + (rSp8_MuUnderhead * 0.0112000)) * 1000.0);
ELSE
    rSp8_EstClampLoad_kN := 0.0;
END_IF;
IF rSp8_EstClampLoad_kN < 0.0 THEN rSp8_EstClampLoad_kN := 0.0; END_IF;
IF rSp8_EstClampLoad_kN > 180.0 THEN rSp8_EstClampLoad_kN := 180.0; END_IF;

(* 6. Snug-Threshold Capture & Elastic-Plastic Yield-Point Detection *)
IF (NOT bSp8_SnugReached) AND (rSp8_Torq_Voted_Nm >= rSnugTorque_Nm) AND (iSp8_TightenStage >= 2) THEN
    bSp8_SnugReached := TRUE;
    rSp8_SnugAngleSnapshot_deg := rSp8_Ang_Voted_deg;
END_IF;
IF bSp8_SnugReached THEN
    rSp8_AnglePostSnug_deg := rSp8_Ang_Voted_deg - rSp8_SnugAngleSnapshot_deg;
    IF rSp8_AnglePostSnug_deg < 0.0 THEN rSp8_AnglePostSnug_deg := 0.0; END_IF;
    (* Yield detected when gradient drops below 45% of elastic slope after 45 deg post-snug *)
    IF (rSp8_AnglePostSnug_deg > 45.0) AND (rSp8_TorqueRate_Nm_deg < 1.15) AND (rSp8_TorqueAccel_Nm_deg2 < -0.04) THEN
        bSp8_YieldDetected := TRUE;
    END_IF;
ELSE
    rSp8_AnglePostSnug_deg := 0.0;
END_IF;

(* Latch previous scan snapshots for Spindle 8 *)
rSp8_PrevTorque_Nm := rSp8_Torq_Voted_Nm;
rSp8_PrevAngle_deg  := rSp8_Ang_Voted_deg;

(* ============================================================================ *)
(* PHASE 3: RECEDING-HORIZON MPC OPTIMIZATION (N=8) WITH UNROLLED REAL-TIME   *)
(*          ITERATION PGD (RTI-PGD), CROSS-RAIL TWIST BALANCING & SLEW LIMITS   *)
(* ============================================================================ *)

(* Compute subframe diagonal reaction torque imbalance (Left-Front+Right-Rear vs Right-Front+Left-Rear) [Nm] *)
rMPC_SubframeTwistErr_Nm := (rSp1_Torq_Voted_Nm + rSp3_Torq_Voted_Nm + rSp6_Torq_Voted_Nm + rSp8_Torq_Voted_Nm)
                          - (rSp2_Torq_Voted_Nm + rSp4_Torq_Voted_Nm + rSp5_Torq_Voted_Nm + rSp7_Torq_Voted_Nm);

(* Step 3A: Synthesize 8-Step Reference Trajectory aMPC_Y_Ref[k, i] [Nm] per Spindle Tightening Stage *)
(* Spindle 1 Stage-Aware Horizon Reference Trajectory [Nm] *)
CASE iSp1_TightenStage OF
    1: (* Stage 1: Soft Socket Engagement & Reverse-Click Thread Search [Nm] *)
        aMPC_Y_Ref[1,1] := 12.0;
        aMPC_Y_Ref[2,1] := 12.0;
        aMPC_Y_Ref[3,1] := 12.0;
        aMPC_Y_Ref[4,1] := 12.0;
        aMPC_Y_Ref[5,1] := 12.0;
        aMPC_Y_Ref[6,1] := 12.0;
        aMPC_Y_Ref[7,1] := 12.0;
        aMPC_Y_Ref[8,1] := 12.0;
    2: (* Stage 2: High-Speed Rundown to Snug Alignment Threshold [Nm] *)
        aMPC_Y_Ref[1,1] := rSnugTorque_Nm * 0.6937;
        aMPC_Y_Ref[2,1] := rSnugTorque_Nm * 0.7375;
        aMPC_Y_Ref[3,1] := rSnugTorque_Nm * 0.7812;
        aMPC_Y_Ref[4,1] := rSnugTorque_Nm * 0.8250;
        aMPC_Y_Ref[5,1] := rSnugTorque_Nm * 0.8688;
        aMPC_Y_Ref[6,1] := rSnugTorque_Nm * 0.9125;
        aMPC_Y_Ref[7,1] := rSnugTorque_Nm * 0.9563;
        aMPC_Y_Ref[8,1] := rSnugTorque_Nm * 1.0000;
    3: (* Stage 3: Synchronous Snug Barrier Hold (Wait for All 8 Spindles) [Nm] *)
        aMPC_Y_Ref[1,1] := rSnugTorque_Nm;
        aMPC_Y_Ref[2,1] := rSnugTorque_Nm;
        aMPC_Y_Ref[3,1] := rSnugTorque_Nm;
        aMPC_Y_Ref[4,1] := rSnugTorque_Nm;
        aMPC_Y_Ref[5,1] := rSnugTorque_Nm;
        aMPC_Y_Ref[6,1] := rSnugTorque_Nm;
        aMPC_Y_Ref[7,1] := rSnugTorque_Nm;
        aMPC_Y_Ref[8,1] := rSnugTorque_Nm;
    4: (* Stage 4: Simultaneous Yield-Point Angle & Final Torque Ramp [Nm] *)
        aMPC_Y_Ref[1,1] := rSnugTorque_Nm + ((rTargetTorque_Nm - rSnugTorque_Nm) * 0.1250);
        aMPC_Y_Ref[2,1] := rSnugTorque_Nm + ((rTargetTorque_Nm - rSnugTorque_Nm) * 0.2500);
        aMPC_Y_Ref[3,1] := rSnugTorque_Nm + ((rTargetTorque_Nm - rSnugTorque_Nm) * 0.3750);
        aMPC_Y_Ref[4,1] := rSnugTorque_Nm + ((rTargetTorque_Nm - rSnugTorque_Nm) * 0.5000);
        aMPC_Y_Ref[5,1] := rSnugTorque_Nm + ((rTargetTorque_Nm - rSnugTorque_Nm) * 0.6250);
        aMPC_Y_Ref[6,1] := rSnugTorque_Nm + ((rTargetTorque_Nm - rSnugTorque_Nm) * 0.7500);
        aMPC_Y_Ref[7,1] := rSnugTorque_Nm + ((rTargetTorque_Nm - rSnugTorque_Nm) * 0.8750);
        aMPC_Y_Ref[8,1] := rSnugTorque_Nm + ((rTargetTorque_Nm - rSnugTorque_Nm) * 1.0000);
    5: (* Stage 5: Post-Tightening Elastic Relaxation & Clamp Audit Hold [Nm] *)
        aMPC_Y_Ref[1,1] := rTargetTorque_Nm;
        aMPC_Y_Ref[2,1] := rTargetTorque_Nm;
        aMPC_Y_Ref[3,1] := rTargetTorque_Nm;
        aMPC_Y_Ref[4,1] := rTargetTorque_Nm;
        aMPC_Y_Ref[5,1] := rTargetTorque_Nm;
        aMPC_Y_Ref[6,1] := rTargetTorque_Nm;
        aMPC_Y_Ref[7,1] := rTargetTorque_Nm;
        aMPC_Y_Ref[8,1] := rTargetTorque_Nm;
    ELSE (* Stage 0/6/9: Idle, Complete, or NOK Zero-Torque Safe Reference [Nm] *)
        aMPC_Y_Ref[1,1] := 0.0;
        aMPC_Y_Ref[2,1] := 0.0;
        aMPC_Y_Ref[3,1] := 0.0;
        aMPC_Y_Ref[4,1] := 0.0;
        aMPC_Y_Ref[5,1] := 0.0;
        aMPC_Y_Ref[6,1] := 0.0;
        aMPC_Y_Ref[7,1] := 0.0;
        aMPC_Y_Ref[8,1] := 0.0;
END_CASE;
(* Spindle 2 Stage-Aware Horizon Reference Trajectory [Nm] *)
CASE iSp2_TightenStage OF
    1: (* Stage 1: Soft Socket Engagement & Reverse-Click Thread Search [Nm] *)
        aMPC_Y_Ref[1,2] := 12.0;
        aMPC_Y_Ref[2,2] := 12.0;
        aMPC_Y_Ref[3,2] := 12.0;
        aMPC_Y_Ref[4,2] := 12.0;
        aMPC_Y_Ref[5,2] := 12.0;
        aMPC_Y_Ref[6,2] := 12.0;
        aMPC_Y_Ref[7,2] := 12.0;
        aMPC_Y_Ref[8,2] := 12.0;
    2: (* Stage 2: High-Speed Rundown to Snug Alignment Threshold [Nm] *)
        aMPC_Y_Ref[1,2] := rSnugTorque_Nm * 0.6937;
        aMPC_Y_Ref[2,2] := rSnugTorque_Nm * 0.7375;
        aMPC_Y_Ref[3,2] := rSnugTorque_Nm * 0.7812;
        aMPC_Y_Ref[4,2] := rSnugTorque_Nm * 0.8250;
        aMPC_Y_Ref[5,2] := rSnugTorque_Nm * 0.8688;
        aMPC_Y_Ref[6,2] := rSnugTorque_Nm * 0.9125;
        aMPC_Y_Ref[7,2] := rSnugTorque_Nm * 0.9563;
        aMPC_Y_Ref[8,2] := rSnugTorque_Nm * 1.0000;
    3: (* Stage 3: Synchronous Snug Barrier Hold (Wait for All 8 Spindles) [Nm] *)
        aMPC_Y_Ref[1,2] := rSnugTorque_Nm;
        aMPC_Y_Ref[2,2] := rSnugTorque_Nm;
        aMPC_Y_Ref[3,2] := rSnugTorque_Nm;
        aMPC_Y_Ref[4,2] := rSnugTorque_Nm;
        aMPC_Y_Ref[5,2] := rSnugTorque_Nm;
        aMPC_Y_Ref[6,2] := rSnugTorque_Nm;
        aMPC_Y_Ref[7,2] := rSnugTorque_Nm;
        aMPC_Y_Ref[8,2] := rSnugTorque_Nm;
    4: (* Stage 4: Simultaneous Yield-Point Angle & Final Torque Ramp [Nm] *)
        aMPC_Y_Ref[1,2] := rSnugTorque_Nm + ((rTargetTorque_Nm - rSnugTorque_Nm) * 0.1250);
        aMPC_Y_Ref[2,2] := rSnugTorque_Nm + ((rTargetTorque_Nm - rSnugTorque_Nm) * 0.2500);
        aMPC_Y_Ref[3,2] := rSnugTorque_Nm + ((rTargetTorque_Nm - rSnugTorque_Nm) * 0.3750);
        aMPC_Y_Ref[4,2] := rSnugTorque_Nm + ((rTargetTorque_Nm - rSnugTorque_Nm) * 0.5000);
        aMPC_Y_Ref[5,2] := rSnugTorque_Nm + ((rTargetTorque_Nm - rSnugTorque_Nm) * 0.6250);
        aMPC_Y_Ref[6,2] := rSnugTorque_Nm + ((rTargetTorque_Nm - rSnugTorque_Nm) * 0.7500);
        aMPC_Y_Ref[7,2] := rSnugTorque_Nm + ((rTargetTorque_Nm - rSnugTorque_Nm) * 0.8750);
        aMPC_Y_Ref[8,2] := rSnugTorque_Nm + ((rTargetTorque_Nm - rSnugTorque_Nm) * 1.0000);
    5: (* Stage 5: Post-Tightening Elastic Relaxation & Clamp Audit Hold [Nm] *)
        aMPC_Y_Ref[1,2] := rTargetTorque_Nm;
        aMPC_Y_Ref[2,2] := rTargetTorque_Nm;
        aMPC_Y_Ref[3,2] := rTargetTorque_Nm;
        aMPC_Y_Ref[4,2] := rTargetTorque_Nm;
        aMPC_Y_Ref[5,2] := rTargetTorque_Nm;
        aMPC_Y_Ref[6,2] := rTargetTorque_Nm;
        aMPC_Y_Ref[7,2] := rTargetTorque_Nm;
        aMPC_Y_Ref[8,2] := rTargetTorque_Nm;
    ELSE (* Stage 0/6/9: Idle, Complete, or NOK Zero-Torque Safe Reference [Nm] *)
        aMPC_Y_Ref[1,2] := 0.0;
        aMPC_Y_Ref[2,2] := 0.0;
        aMPC_Y_Ref[3,2] := 0.0;
        aMPC_Y_Ref[4,2] := 0.0;
        aMPC_Y_Ref[5,2] := 0.0;
        aMPC_Y_Ref[6,2] := 0.0;
        aMPC_Y_Ref[7,2] := 0.0;
        aMPC_Y_Ref[8,2] := 0.0;
END_CASE;
(* Spindle 3 Stage-Aware Horizon Reference Trajectory [Nm] *)
CASE iSp3_TightenStage OF
    1: (* Stage 1: Soft Socket Engagement & Reverse-Click Thread Search [Nm] *)
        aMPC_Y_Ref[1,3] := 12.0;
        aMPC_Y_Ref[2,3] := 12.0;
        aMPC_Y_Ref[3,3] := 12.0;
        aMPC_Y_Ref[4,3] := 12.0;
        aMPC_Y_Ref[5,3] := 12.0;
        aMPC_Y_Ref[6,3] := 12.0;
        aMPC_Y_Ref[7,3] := 12.0;
        aMPC_Y_Ref[8,3] := 12.0;
    2: (* Stage 2: High-Speed Rundown to Snug Alignment Threshold [Nm] *)
        aMPC_Y_Ref[1,3] := rSnugTorque_Nm * 0.6937;
        aMPC_Y_Ref[2,3] := rSnugTorque_Nm * 0.7375;
        aMPC_Y_Ref[3,3] := rSnugTorque_Nm * 0.7812;
        aMPC_Y_Ref[4,3] := rSnugTorque_Nm * 0.8250;
        aMPC_Y_Ref[5,3] := rSnugTorque_Nm * 0.8688;
        aMPC_Y_Ref[6,3] := rSnugTorque_Nm * 0.9125;
        aMPC_Y_Ref[7,3] := rSnugTorque_Nm * 0.9563;
        aMPC_Y_Ref[8,3] := rSnugTorque_Nm * 1.0000;
    3: (* Stage 3: Synchronous Snug Barrier Hold (Wait for All 8 Spindles) [Nm] *)
        aMPC_Y_Ref[1,3] := rSnugTorque_Nm;
        aMPC_Y_Ref[2,3] := rSnugTorque_Nm;
        aMPC_Y_Ref[3,3] := rSnugTorque_Nm;
        aMPC_Y_Ref[4,3] := rSnugTorque_Nm;
        aMPC_Y_Ref[5,3] := rSnugTorque_Nm;
        aMPC_Y_Ref[6,3] := rSnugTorque_Nm;
        aMPC_Y_Ref[7,3] := rSnugTorque_Nm;
        aMPC_Y_Ref[8,3] := rSnugTorque_Nm;
    4: (* Stage 4: Simultaneous Yield-Point Angle & Final Torque Ramp [Nm] *)
        aMPC_Y_Ref[1,3] := rSnugTorque_Nm + ((rTargetTorque_Nm - rSnugTorque_Nm) * 0.1250);
        aMPC_Y_Ref[2,3] := rSnugTorque_Nm + ((rTargetTorque_Nm - rSnugTorque_Nm) * 0.2500);
        aMPC_Y_Ref[3,3] := rSnugTorque_Nm + ((rTargetTorque_Nm - rSnugTorque_Nm) * 0.3750);
        aMPC_Y_Ref[4,3] := rSnugTorque_Nm + ((rTargetTorque_Nm - rSnugTorque_Nm) * 0.5000);
        aMPC_Y_Ref[5,3] := rSnugTorque_Nm + ((rTargetTorque_Nm - rSnugTorque_Nm) * 0.6250);
        aMPC_Y_Ref[6,3] := rSnugTorque_Nm + ((rTargetTorque_Nm - rSnugTorque_Nm) * 0.7500);
        aMPC_Y_Ref[7,3] := rSnugTorque_Nm + ((rTargetTorque_Nm - rSnugTorque_Nm) * 0.8750);
        aMPC_Y_Ref[8,3] := rSnugTorque_Nm + ((rTargetTorque_Nm - rSnugTorque_Nm) * 1.0000);
    5: (* Stage 5: Post-Tightening Elastic Relaxation & Clamp Audit Hold [Nm] *)
        aMPC_Y_Ref[1,3] := rTargetTorque_Nm;
        aMPC_Y_Ref[2,3] := rTargetTorque_Nm;
        aMPC_Y_Ref[3,3] := rTargetTorque_Nm;
        aMPC_Y_Ref[4,3] := rTargetTorque_Nm;
        aMPC_Y_Ref[5,3] := rTargetTorque_Nm;
        aMPC_Y_Ref[6,3] := rTargetTorque_Nm;
        aMPC_Y_Ref[7,3] := rTargetTorque_Nm;
        aMPC_Y_Ref[8,3] := rTargetTorque_Nm;
    ELSE (* Stage 0/6/9: Idle, Complete, or NOK Zero-Torque Safe Reference [Nm] *)
        aMPC_Y_Ref[1,3] := 0.0;
        aMPC_Y_Ref[2,3] := 0.0;
        aMPC_Y_Ref[3,3] := 0.0;
        aMPC_Y_Ref[4,3] := 0.0;
        aMPC_Y_Ref[5,3] := 0.0;
        aMPC_Y_Ref[6,3] := 0.0;
        aMPC_Y_Ref[7,3] := 0.0;
        aMPC_Y_Ref[8,3] := 0.0;
END_CASE;
(* Spindle 4 Stage-Aware Horizon Reference Trajectory [Nm] *)
CASE iSp4_TightenStage OF
    1: (* Stage 1: Soft Socket Engagement & Reverse-Click Thread Search [Nm] *)
        aMPC_Y_Ref[1,4] := 12.0;
        aMPC_Y_Ref[2,4] := 12.0;
        aMPC_Y_Ref[3,4] := 12.0;
        aMPC_Y_Ref[4,4] := 12.0;
        aMPC_Y_Ref[5,4] := 12.0;
        aMPC_Y_Ref[6,4] := 12.0;
        aMPC_Y_Ref[7,4] := 12.0;
        aMPC_Y_Ref[8,4] := 12.0;
    2: (* Stage 2: High-Speed Rundown to Snug Alignment Threshold [Nm] *)
        aMPC_Y_Ref[1,4] := rSnugTorque_Nm * 0.6937;
        aMPC_Y_Ref[2,4] := rSnugTorque_Nm * 0.7375;
        aMPC_Y_Ref[3,4] := rSnugTorque_Nm * 0.7812;
        aMPC_Y_Ref[4,4] := rSnugTorque_Nm * 0.8250;
        aMPC_Y_Ref[5,4] := rSnugTorque_Nm * 0.8688;
        aMPC_Y_Ref[6,4] := rSnugTorque_Nm * 0.9125;
        aMPC_Y_Ref[7,4] := rSnugTorque_Nm * 0.9563;
        aMPC_Y_Ref[8,4] := rSnugTorque_Nm * 1.0000;
    3: (* Stage 3: Synchronous Snug Barrier Hold (Wait for All 8 Spindles) [Nm] *)
        aMPC_Y_Ref[1,4] := rSnugTorque_Nm;
        aMPC_Y_Ref[2,4] := rSnugTorque_Nm;
        aMPC_Y_Ref[3,4] := rSnugTorque_Nm;
        aMPC_Y_Ref[4,4] := rSnugTorque_Nm;
        aMPC_Y_Ref[5,4] := rSnugTorque_Nm;
        aMPC_Y_Ref[6,4] := rSnugTorque_Nm;
        aMPC_Y_Ref[7,4] := rSnugTorque_Nm;
        aMPC_Y_Ref[8,4] := rSnugTorque_Nm;
    4: (* Stage 4: Simultaneous Yield-Point Angle & Final Torque Ramp [Nm] *)
        aMPC_Y_Ref[1,4] := rSnugTorque_Nm + ((rTargetTorque_Nm - rSnugTorque_Nm) * 0.1250);
        aMPC_Y_Ref[2,4] := rSnugTorque_Nm + ((rTargetTorque_Nm - rSnugTorque_Nm) * 0.2500);
        aMPC_Y_Ref[3,4] := rSnugTorque_Nm + ((rTargetTorque_Nm - rSnugTorque_Nm) * 0.3750);
        aMPC_Y_Ref[4,4] := rSnugTorque_Nm + ((rTargetTorque_Nm - rSnugTorque_Nm) * 0.5000);
        aMPC_Y_Ref[5,4] := rSnugTorque_Nm + ((rTargetTorque_Nm - rSnugTorque_Nm) * 0.6250);
        aMPC_Y_Ref[6,4] := rSnugTorque_Nm + ((rTargetTorque_Nm - rSnugTorque_Nm) * 0.7500);
        aMPC_Y_Ref[7,4] := rSnugTorque_Nm + ((rTargetTorque_Nm - rSnugTorque_Nm) * 0.8750);
        aMPC_Y_Ref[8,4] := rSnugTorque_Nm + ((rTargetTorque_Nm - rSnugTorque_Nm) * 1.0000);
    5: (* Stage 5: Post-Tightening Elastic Relaxation & Clamp Audit Hold [Nm] *)
        aMPC_Y_Ref[1,4] := rTargetTorque_Nm;
        aMPC_Y_Ref[2,4] := rTargetTorque_Nm;
        aMPC_Y_Ref[3,4] := rTargetTorque_Nm;
        aMPC_Y_Ref[4,4] := rTargetTorque_Nm;
        aMPC_Y_Ref[5,4] := rTargetTorque_Nm;
        aMPC_Y_Ref[6,4] := rTargetTorque_Nm;
        aMPC_Y_Ref[7,4] := rTargetTorque_Nm;
        aMPC_Y_Ref[8,4] := rTargetTorque_Nm;
    ELSE (* Stage 0/6/9: Idle, Complete, or NOK Zero-Torque Safe Reference [Nm] *)
        aMPC_Y_Ref[1,4] := 0.0;
        aMPC_Y_Ref[2,4] := 0.0;
        aMPC_Y_Ref[3,4] := 0.0;
        aMPC_Y_Ref[4,4] := 0.0;
        aMPC_Y_Ref[5,4] := 0.0;
        aMPC_Y_Ref[6,4] := 0.0;
        aMPC_Y_Ref[7,4] := 0.0;
        aMPC_Y_Ref[8,4] := 0.0;
END_CASE;
(* Spindle 5 Stage-Aware Horizon Reference Trajectory [Nm] *)
CASE iSp5_TightenStage OF
    1: (* Stage 1: Soft Socket Engagement & Reverse-Click Thread Search [Nm] *)
        aMPC_Y_Ref[1,5] := 12.0;
        aMPC_Y_Ref[2,5] := 12.0;
        aMPC_Y_Ref[3,5] := 12.0;
        aMPC_Y_Ref[4,5] := 12.0;
        aMPC_Y_Ref[5,5] := 12.0;
        aMPC_Y_Ref[6,5] := 12.0;
        aMPC_Y_Ref[7,5] := 12.0;
        aMPC_Y_Ref[8,5] := 12.0;
    2: (* Stage 2: High-Speed Rundown to Snug Alignment Threshold [Nm] *)
        aMPC_Y_Ref[1,5] := rSnugTorque_Nm * 0.6937;
        aMPC_Y_Ref[2,5] := rSnugTorque_Nm * 0.7375;
        aMPC_Y_Ref[3,5] := rSnugTorque_Nm * 0.7812;
        aMPC_Y_Ref[4,5] := rSnugTorque_Nm * 0.8250;
        aMPC_Y_Ref[5,5] := rSnugTorque_Nm * 0.8688;
        aMPC_Y_Ref[6,5] := rSnugTorque_Nm * 0.9125;
        aMPC_Y_Ref[7,5] := rSnugTorque_Nm * 0.9563;
        aMPC_Y_Ref[8,5] := rSnugTorque_Nm * 1.0000;
    3: (* Stage 3: Synchronous Snug Barrier Hold (Wait for All 8 Spindles) [Nm] *)
        aMPC_Y_Ref[1,5] := rSnugTorque_Nm;
        aMPC_Y_Ref[2,5] := rSnugTorque_Nm;
        aMPC_Y_Ref[3,5] := rSnugTorque_Nm;
        aMPC_Y_Ref[4,5] := rSnugTorque_Nm;
        aMPC_Y_Ref[5,5] := rSnugTorque_Nm;
        aMPC_Y_Ref[6,5] := rSnugTorque_Nm;
        aMPC_Y_Ref[7,5] := rSnugTorque_Nm;
        aMPC_Y_Ref[8,5] := rSnugTorque_Nm;
    4: (* Stage 4: Simultaneous Yield-Point Angle & Final Torque Ramp [Nm] *)
        aMPC_Y_Ref[1,5] := rSnugTorque_Nm + ((rTargetTorque_Nm - rSnugTorque_Nm) * 0.1250);
        aMPC_Y_Ref[2,5] := rSnugTorque_Nm + ((rTargetTorque_Nm - rSnugTorque_Nm) * 0.2500);
        aMPC_Y_Ref[3,5] := rSnugTorque_Nm + ((rTargetTorque_Nm - rSnugTorque_Nm) * 0.3750);
        aMPC_Y_Ref[4,5] := rSnugTorque_Nm + ((rTargetTorque_Nm - rSnugTorque_Nm) * 0.5000);
        aMPC_Y_Ref[5,5] := rSnugTorque_Nm + ((rTargetTorque_Nm - rSnugTorque_Nm) * 0.6250);
        aMPC_Y_Ref[6,5] := rSnugTorque_Nm + ((rTargetTorque_Nm - rSnugTorque_Nm) * 0.7500);
        aMPC_Y_Ref[7,5] := rSnugTorque_Nm + ((rTargetTorque_Nm - rSnugTorque_Nm) * 0.8750);
        aMPC_Y_Ref[8,5] := rSnugTorque_Nm + ((rTargetTorque_Nm - rSnugTorque_Nm) * 1.0000);
    5: (* Stage 5: Post-Tightening Elastic Relaxation & Clamp Audit Hold [Nm] *)
        aMPC_Y_Ref[1,5] := rTargetTorque_Nm;
        aMPC_Y_Ref[2,5] := rTargetTorque_Nm;
        aMPC_Y_Ref[3,5] := rTargetTorque_Nm;
        aMPC_Y_Ref[4,5] := rTargetTorque_Nm;
        aMPC_Y_Ref[5,5] := rTargetTorque_Nm;
        aMPC_Y_Ref[6,5] := rTargetTorque_Nm;
        aMPC_Y_Ref[7,5] := rTargetTorque_Nm;
        aMPC_Y_Ref[8,5] := rTargetTorque_Nm;
    ELSE (* Stage 0/6/9: Idle, Complete, or NOK Zero-Torque Safe Reference [Nm] *)
        aMPC_Y_Ref[1,5] := 0.0;
        aMPC_Y_Ref[2,5] := 0.0;
        aMPC_Y_Ref[3,5] := 0.0;
        aMPC_Y_Ref[4,5] := 0.0;
        aMPC_Y_Ref[5,5] := 0.0;
        aMPC_Y_Ref[6,5] := 0.0;
        aMPC_Y_Ref[7,5] := 0.0;
        aMPC_Y_Ref[8,5] := 0.0;
END_CASE;
(* Spindle 6 Stage-Aware Horizon Reference Trajectory [Nm] *)
CASE iSp6_TightenStage OF
    1: (* Stage 1: Soft Socket Engagement & Reverse-Click Thread Search [Nm] *)
        aMPC_Y_Ref[1,6] := 12.0;
        aMPC_Y_Ref[2,6] := 12.0;
        aMPC_Y_Ref[3,6] := 12.0;
        aMPC_Y_Ref[4,6] := 12.0;
        aMPC_Y_Ref[5,6] := 12.0;
        aMPC_Y_Ref[6,6] := 12.0;
        aMPC_Y_Ref[7,6] := 12.0;
        aMPC_Y_Ref[8,6] := 12.0;
    2: (* Stage 2: High-Speed Rundown to Snug Alignment Threshold [Nm] *)
        aMPC_Y_Ref[1,6] := rSnugTorque_Nm * 0.6937;
        aMPC_Y_Ref[2,6] := rSnugTorque_Nm * 0.7375;
        aMPC_Y_Ref[3,6] := rSnugTorque_Nm * 0.7812;
        aMPC_Y_Ref[4,6] := rSnugTorque_Nm * 0.8250;
        aMPC_Y_Ref[5,6] := rSnugTorque_Nm * 0.8688;
        aMPC_Y_Ref[6,6] := rSnugTorque_Nm * 0.9125;
        aMPC_Y_Ref[7,6] := rSnugTorque_Nm * 0.9563;
        aMPC_Y_Ref[8,6] := rSnugTorque_Nm * 1.0000;
    3: (* Stage 3: Synchronous Snug Barrier Hold (Wait for All 8 Spindles) [Nm] *)
        aMPC_Y_Ref[1,6] := rSnugTorque_Nm;
        aMPC_Y_Ref[2,6] := rSnugTorque_Nm;
        aMPC_Y_Ref[3,6] := rSnugTorque_Nm;
        aMPC_Y_Ref[4,6] := rSnugTorque_Nm;
        aMPC_Y_Ref[5,6] := rSnugTorque_Nm;
        aMPC_Y_Ref[6,6] := rSnugTorque_Nm;
        aMPC_Y_Ref[7,6] := rSnugTorque_Nm;
        aMPC_Y_Ref[8,6] := rSnugTorque_Nm;
    4: (* Stage 4: Simultaneous Yield-Point Angle & Final Torque Ramp [Nm] *)
        aMPC_Y_Ref[1,6] := rSnugTorque_Nm + ((rTargetTorque_Nm - rSnugTorque_Nm) * 0.1250);
        aMPC_Y_Ref[2,6] := rSnugTorque_Nm + ((rTargetTorque_Nm - rSnugTorque_Nm) * 0.2500);
        aMPC_Y_Ref[3,6] := rSnugTorque_Nm + ((rTargetTorque_Nm - rSnugTorque_Nm) * 0.3750);
        aMPC_Y_Ref[4,6] := rSnugTorque_Nm + ((rTargetTorque_Nm - rSnugTorque_Nm) * 0.5000);
        aMPC_Y_Ref[5,6] := rSnugTorque_Nm + ((rTargetTorque_Nm - rSnugTorque_Nm) * 0.6250);
        aMPC_Y_Ref[6,6] := rSnugTorque_Nm + ((rTargetTorque_Nm - rSnugTorque_Nm) * 0.7500);
        aMPC_Y_Ref[7,6] := rSnugTorque_Nm + ((rTargetTorque_Nm - rSnugTorque_Nm) * 0.8750);
        aMPC_Y_Ref[8,6] := rSnugTorque_Nm + ((rTargetTorque_Nm - rSnugTorque_Nm) * 1.0000);
    5: (* Stage 5: Post-Tightening Elastic Relaxation & Clamp Audit Hold [Nm] *)
        aMPC_Y_Ref[1,6] := rTargetTorque_Nm;
        aMPC_Y_Ref[2,6] := rTargetTorque_Nm;
        aMPC_Y_Ref[3,6] := rTargetTorque_Nm;
        aMPC_Y_Ref[4,6] := rTargetTorque_Nm;
        aMPC_Y_Ref[5,6] := rTargetTorque_Nm;
        aMPC_Y_Ref[6,6] := rTargetTorque_Nm;
        aMPC_Y_Ref[7,6] := rTargetTorque_Nm;
        aMPC_Y_Ref[8,6] := rTargetTorque_Nm;
    ELSE (* Stage 0/6/9: Idle, Complete, or NOK Zero-Torque Safe Reference [Nm] *)
        aMPC_Y_Ref[1,6] := 0.0;
        aMPC_Y_Ref[2,6] := 0.0;
        aMPC_Y_Ref[3,6] := 0.0;
        aMPC_Y_Ref[4,6] := 0.0;
        aMPC_Y_Ref[5,6] := 0.0;
        aMPC_Y_Ref[6,6] := 0.0;
        aMPC_Y_Ref[7,6] := 0.0;
        aMPC_Y_Ref[8,6] := 0.0;
END_CASE;
(* Spindle 7 Stage-Aware Horizon Reference Trajectory [Nm] *)
CASE iSp7_TightenStage OF
    1: (* Stage 1: Soft Socket Engagement & Reverse-Click Thread Search [Nm] *)
        aMPC_Y_Ref[1,7] := 12.0;
        aMPC_Y_Ref[2,7] := 12.0;
        aMPC_Y_Ref[3,7] := 12.0;
        aMPC_Y_Ref[4,7] := 12.0;
        aMPC_Y_Ref[5,7] := 12.0;
        aMPC_Y_Ref[6,7] := 12.0;
        aMPC_Y_Ref[7,7] := 12.0;
        aMPC_Y_Ref[8,7] := 12.0;
    2: (* Stage 2: High-Speed Rundown to Snug Alignment Threshold [Nm] *)
        aMPC_Y_Ref[1,7] := rSnugTorque_Nm * 0.6937;
        aMPC_Y_Ref[2,7] := rSnugTorque_Nm * 0.7375;
        aMPC_Y_Ref[3,7] := rSnugTorque_Nm * 0.7812;
        aMPC_Y_Ref[4,7] := rSnugTorque_Nm * 0.8250;
        aMPC_Y_Ref[5,7] := rSnugTorque_Nm * 0.8688;
        aMPC_Y_Ref[6,7] := rSnugTorque_Nm * 0.9125;
        aMPC_Y_Ref[7,7] := rSnugTorque_Nm * 0.9563;
        aMPC_Y_Ref[8,7] := rSnugTorque_Nm * 1.0000;
    3: (* Stage 3: Synchronous Snug Barrier Hold (Wait for All 8 Spindles) [Nm] *)
        aMPC_Y_Ref[1,7] := rSnugTorque_Nm;
        aMPC_Y_Ref[2,7] := rSnugTorque_Nm;
        aMPC_Y_Ref[3,7] := rSnugTorque_Nm;
        aMPC_Y_Ref[4,7] := rSnugTorque_Nm;
        aMPC_Y_Ref[5,7] := rSnugTorque_Nm;
        aMPC_Y_Ref[6,7] := rSnugTorque_Nm;
        aMPC_Y_Ref[7,7] := rSnugTorque_Nm;
        aMPC_Y_Ref[8,7] := rSnugTorque_Nm;
    4: (* Stage 4: Simultaneous Yield-Point Angle & Final Torque Ramp [Nm] *)
        aMPC_Y_Ref[1,7] := rSnugTorque_Nm + ((rTargetTorque_Nm - rSnugTorque_Nm) * 0.1250);
        aMPC_Y_Ref[2,7] := rSnugTorque_Nm + ((rTargetTorque_Nm - rSnugTorque_Nm) * 0.2500);
        aMPC_Y_Ref[3,7] := rSnugTorque_Nm + ((rTargetTorque_Nm - rSnugTorque_Nm) * 0.3750);
        aMPC_Y_Ref[4,7] := rSnugTorque_Nm + ((rTargetTorque_Nm - rSnugTorque_Nm) * 0.5000);
        aMPC_Y_Ref[5,7] := rSnugTorque_Nm + ((rTargetTorque_Nm - rSnugTorque_Nm) * 0.6250);
        aMPC_Y_Ref[6,7] := rSnugTorque_Nm + ((rTargetTorque_Nm - rSnugTorque_Nm) * 0.7500);
        aMPC_Y_Ref[7,7] := rSnugTorque_Nm + ((rTargetTorque_Nm - rSnugTorque_Nm) * 0.8750);
        aMPC_Y_Ref[8,7] := rSnugTorque_Nm + ((rTargetTorque_Nm - rSnugTorque_Nm) * 1.0000);
    5: (* Stage 5: Post-Tightening Elastic Relaxation & Clamp Audit Hold [Nm] *)
        aMPC_Y_Ref[1,7] := rTargetTorque_Nm;
        aMPC_Y_Ref[2,7] := rTargetTorque_Nm;
        aMPC_Y_Ref[3,7] := rTargetTorque_Nm;
        aMPC_Y_Ref[4,7] := rTargetTorque_Nm;
        aMPC_Y_Ref[5,7] := rTargetTorque_Nm;
        aMPC_Y_Ref[6,7] := rTargetTorque_Nm;
        aMPC_Y_Ref[7,7] := rTargetTorque_Nm;
        aMPC_Y_Ref[8,7] := rTargetTorque_Nm;
    ELSE (* Stage 0/6/9: Idle, Complete, or NOK Zero-Torque Safe Reference [Nm] *)
        aMPC_Y_Ref[1,7] := 0.0;
        aMPC_Y_Ref[2,7] := 0.0;
        aMPC_Y_Ref[3,7] := 0.0;
        aMPC_Y_Ref[4,7] := 0.0;
        aMPC_Y_Ref[5,7] := 0.0;
        aMPC_Y_Ref[6,7] := 0.0;
        aMPC_Y_Ref[7,7] := 0.0;
        aMPC_Y_Ref[8,7] := 0.0;
END_CASE;
(* Spindle 8 Stage-Aware Horizon Reference Trajectory [Nm] *)
CASE iSp8_TightenStage OF
    1: (* Stage 1: Soft Socket Engagement & Reverse-Click Thread Search [Nm] *)
        aMPC_Y_Ref[1,8] := 12.0;
        aMPC_Y_Ref[2,8] := 12.0;
        aMPC_Y_Ref[3,8] := 12.0;
        aMPC_Y_Ref[4,8] := 12.0;
        aMPC_Y_Ref[5,8] := 12.0;
        aMPC_Y_Ref[6,8] := 12.0;
        aMPC_Y_Ref[7,8] := 12.0;
        aMPC_Y_Ref[8,8] := 12.0;
    2: (* Stage 2: High-Speed Rundown to Snug Alignment Threshold [Nm] *)
        aMPC_Y_Ref[1,8] := rSnugTorque_Nm * 0.6937;
        aMPC_Y_Ref[2,8] := rSnugTorque_Nm * 0.7375;
        aMPC_Y_Ref[3,8] := rSnugTorque_Nm * 0.7812;
        aMPC_Y_Ref[4,8] := rSnugTorque_Nm * 0.8250;
        aMPC_Y_Ref[5,8] := rSnugTorque_Nm * 0.8688;
        aMPC_Y_Ref[6,8] := rSnugTorque_Nm * 0.9125;
        aMPC_Y_Ref[7,8] := rSnugTorque_Nm * 0.9563;
        aMPC_Y_Ref[8,8] := rSnugTorque_Nm * 1.0000;
    3: (* Stage 3: Synchronous Snug Barrier Hold (Wait for All 8 Spindles) [Nm] *)
        aMPC_Y_Ref[1,8] := rSnugTorque_Nm;
        aMPC_Y_Ref[2,8] := rSnugTorque_Nm;
        aMPC_Y_Ref[3,8] := rSnugTorque_Nm;
        aMPC_Y_Ref[4,8] := rSnugTorque_Nm;
        aMPC_Y_Ref[5,8] := rSnugTorque_Nm;
        aMPC_Y_Ref[6,8] := rSnugTorque_Nm;
        aMPC_Y_Ref[7,8] := rSnugTorque_Nm;
        aMPC_Y_Ref[8,8] := rSnugTorque_Nm;
    4: (* Stage 4: Simultaneous Yield-Point Angle & Final Torque Ramp [Nm] *)
        aMPC_Y_Ref[1,8] := rSnugTorque_Nm + ((rTargetTorque_Nm - rSnugTorque_Nm) * 0.1250);
        aMPC_Y_Ref[2,8] := rSnugTorque_Nm + ((rTargetTorque_Nm - rSnugTorque_Nm) * 0.2500);
        aMPC_Y_Ref[3,8] := rSnugTorque_Nm + ((rTargetTorque_Nm - rSnugTorque_Nm) * 0.3750);
        aMPC_Y_Ref[4,8] := rSnugTorque_Nm + ((rTargetTorque_Nm - rSnugTorque_Nm) * 0.5000);
        aMPC_Y_Ref[5,8] := rSnugTorque_Nm + ((rTargetTorque_Nm - rSnugTorque_Nm) * 0.6250);
        aMPC_Y_Ref[6,8] := rSnugTorque_Nm + ((rTargetTorque_Nm - rSnugTorque_Nm) * 0.7500);
        aMPC_Y_Ref[7,8] := rSnugTorque_Nm + ((rTargetTorque_Nm - rSnugTorque_Nm) * 0.8750);
        aMPC_Y_Ref[8,8] := rSnugTorque_Nm + ((rTargetTorque_Nm - rSnugTorque_Nm) * 1.0000);
    5: (* Stage 5: Post-Tightening Elastic Relaxation & Clamp Audit Hold [Nm] *)
        aMPC_Y_Ref[1,8] := rTargetTorque_Nm;
        aMPC_Y_Ref[2,8] := rTargetTorque_Nm;
        aMPC_Y_Ref[3,8] := rTargetTorque_Nm;
        aMPC_Y_Ref[4,8] := rTargetTorque_Nm;
        aMPC_Y_Ref[5,8] := rTargetTorque_Nm;
        aMPC_Y_Ref[6,8] := rTargetTorque_Nm;
        aMPC_Y_Ref[7,8] := rTargetTorque_Nm;
        aMPC_Y_Ref[8,8] := rTargetTorque_Nm;
    ELSE (* Stage 0/6/9: Idle, Complete, or NOK Zero-Torque Safe Reference [Nm] *)
        aMPC_Y_Ref[1,8] := 0.0;
        aMPC_Y_Ref[2,8] := 0.0;
        aMPC_Y_Ref[3,8] := 0.0;
        aMPC_Y_Ref[4,8] := 0.0;
        aMPC_Y_Ref[5,8] := 0.0;
        aMPC_Y_Ref[6,8] := 0.0;
        aMPC_Y_Ref[7,8] := 0.0;
        aMPC_Y_Ref[8,8] := 0.0;
END_CASE;

(* Step 3B: Initialize Horizon State x_0 = aVec_X and Warm-Start Shift Control Sequence U_Plan *)
aMPC_X_Pred[0,1] := aVec_X[1];
aMPC_X_Pred[0,2] := aVec_X[2];
aMPC_X_Pred[0,3] := aVec_X[3];
aMPC_X_Pred[0,4] := aVec_X[4];
aMPC_X_Pred[0,5] := aVec_X[5];
aMPC_X_Pred[0,6] := aVec_X[6];
aMPC_X_Pred[0,7] := aVec_X[7];
aMPC_X_Pred[0,8] := aVec_X[8];
aMPC_U_Plan[1,1] := aMPC_U_Plan[2,1];
aMPC_U_Plan[1,2] := aMPC_U_Plan[2,2];
aMPC_U_Plan[1,3] := aMPC_U_Plan[2,3];
aMPC_U_Plan[1,4] := aMPC_U_Plan[2,4];
aMPC_U_Plan[1,5] := aMPC_U_Plan[2,5];
aMPC_U_Plan[1,6] := aMPC_U_Plan[2,6];
aMPC_U_Plan[1,7] := aMPC_U_Plan[2,7];
aMPC_U_Plan[1,8] := aMPC_U_Plan[2,8];
aMPC_U_Plan[2,1] := aMPC_U_Plan[3,1];
aMPC_U_Plan[2,2] := aMPC_U_Plan[3,2];
aMPC_U_Plan[2,3] := aMPC_U_Plan[3,3];
aMPC_U_Plan[2,4] := aMPC_U_Plan[3,4];
aMPC_U_Plan[2,5] := aMPC_U_Plan[3,5];
aMPC_U_Plan[2,6] := aMPC_U_Plan[3,6];
aMPC_U_Plan[2,7] := aMPC_U_Plan[3,7];
aMPC_U_Plan[2,8] := aMPC_U_Plan[3,8];
aMPC_U_Plan[3,1] := aMPC_U_Plan[4,1];
aMPC_U_Plan[3,2] := aMPC_U_Plan[4,2];
aMPC_U_Plan[3,3] := aMPC_U_Plan[4,3];
aMPC_U_Plan[3,4] := aMPC_U_Plan[4,4];
aMPC_U_Plan[3,5] := aMPC_U_Plan[4,5];
aMPC_U_Plan[3,6] := aMPC_U_Plan[4,6];
aMPC_U_Plan[3,7] := aMPC_U_Plan[4,7];
aMPC_U_Plan[3,8] := aMPC_U_Plan[4,8];
aMPC_U_Plan[4,1] := aMPC_U_Plan[5,1];
aMPC_U_Plan[4,2] := aMPC_U_Plan[5,2];
aMPC_U_Plan[4,3] := aMPC_U_Plan[5,3];
aMPC_U_Plan[4,4] := aMPC_U_Plan[5,4];
aMPC_U_Plan[4,5] := aMPC_U_Plan[5,5];
aMPC_U_Plan[4,6] := aMPC_U_Plan[5,6];
aMPC_U_Plan[4,7] := aMPC_U_Plan[5,7];
aMPC_U_Plan[4,8] := aMPC_U_Plan[5,8];
aMPC_U_Plan[5,1] := aMPC_U_Plan[6,1];
aMPC_U_Plan[5,2] := aMPC_U_Plan[6,2];
aMPC_U_Plan[5,3] := aMPC_U_Plan[6,3];
aMPC_U_Plan[5,4] := aMPC_U_Plan[6,4];
aMPC_U_Plan[5,5] := aMPC_U_Plan[6,5];
aMPC_U_Plan[5,6] := aMPC_U_Plan[6,6];
aMPC_U_Plan[5,7] := aMPC_U_Plan[6,7];
aMPC_U_Plan[5,8] := aMPC_U_Plan[6,8];
aMPC_U_Plan[6,1] := aMPC_U_Plan[7,1];
aMPC_U_Plan[6,2] := aMPC_U_Plan[7,2];
aMPC_U_Plan[6,3] := aMPC_U_Plan[7,3];
aMPC_U_Plan[6,4] := aMPC_U_Plan[7,4];
aMPC_U_Plan[6,5] := aMPC_U_Plan[7,5];
aMPC_U_Plan[6,6] := aMPC_U_Plan[7,6];
aMPC_U_Plan[6,7] := aMPC_U_Plan[7,7];
aMPC_U_Plan[6,8] := aMPC_U_Plan[7,8];
aMPC_U_Plan[7,1] := aMPC_U_Plan[8,1];
aMPC_U_Plan[7,2] := aMPC_U_Plan[8,2];
aMPC_U_Plan[7,3] := aMPC_U_Plan[8,3];
aMPC_U_Plan[7,4] := aMPC_U_Plan[8,4];
aMPC_U_Plan[7,5] := aMPC_U_Plan[8,5];
aMPC_U_Plan[7,6] := aMPC_U_Plan[8,6];
aMPC_U_Plan[7,7] := aMPC_U_Plan[8,7];
aMPC_U_Plan[7,8] := aMPC_U_Plan[8,8];
aMPC_U_Plan[8,1] := aMPC_U_Plan[7,1];
aMPC_U_Plan[8,2] := aMPC_U_Plan[7,2];
aMPC_U_Plan[8,3] := aMPC_U_Plan[7,3];
aMPC_U_Plan[8,4] := aMPC_U_Plan[7,4];
aMPC_U_Plan[8,5] := aMPC_U_Plan[7,5];
aMPC_U_Plan[8,6] := aMPC_U_Plan[7,6];
aMPC_U_Plan[8,7] := aMPC_U_Plan[7,7];
aMPC_U_Plan[8,8] := aMPC_U_Plan[7,8];

(* ---------------------------------------------------------------------------- *)
(* Step 3C: Unrolled N=8 Dense 8x8 Forward Rollout, Adjoint Backward & RTI-PGD  *)
(* ---------------------------------------------------------------------------- *)
(* Horizon Step k=1: State Propagation X[1] = A*X[0] + B*U[1] and Output Y[1] = C*X[1] + D*U[1] [Nm] *)
aMPC_X_Pred[1,1] := aMat_A[1,1]*aMPC_X_Pred[0,1]+aMat_A[1,2]*aMPC_X_Pred[0,2]+aMat_A[1,3]*aMPC_X_Pred[0,3]+aMat_A[1,4]*aMPC_X_Pred[0,4]+aMat_A[1,5]*aMPC_X_Pred[0,5]+aMat_A[1,6]*aMPC_X_Pred[0,6]+aMat_A[1,7]*aMPC_X_Pred[0,7]+aMat_A[1,8]*aMPC_X_Pred[0,8] + aMat_B[1,1]*aMPC_U_Plan[1,1]+aMat_B[1,2]*aMPC_U_Plan[1,2]+aMat_B[1,3]*aMPC_U_Plan[1,3]+aMat_B[1,4]*aMPC_U_Plan[1,4]+aMat_B[1,5]*aMPC_U_Plan[1,5]+aMat_B[1,6]*aMPC_U_Plan[1,6]+aMat_B[1,7]*aMPC_U_Plan[1,7]+aMat_B[1,8]*aMPC_U_Plan[1,8];
aMPC_X_Pred[1,2] := aMat_A[2,1]*aMPC_X_Pred[0,1]+aMat_A[2,2]*aMPC_X_Pred[0,2]+aMat_A[2,3]*aMPC_X_Pred[0,3]+aMat_A[2,4]*aMPC_X_Pred[0,4]+aMat_A[2,5]*aMPC_X_Pred[0,5]+aMat_A[2,6]*aMPC_X_Pred[0,6]+aMat_A[2,7]*aMPC_X_Pred[0,7]+aMat_A[2,8]*aMPC_X_Pred[0,8] + aMat_B[2,1]*aMPC_U_Plan[1,1]+aMat_B[2,2]*aMPC_U_Plan[1,2]+aMat_B[2,3]*aMPC_U_Plan[1,3]+aMat_B[2,4]*aMPC_U_Plan[1,4]+aMat_B[2,5]*aMPC_U_Plan[1,5]+aMat_B[2,6]*aMPC_U_Plan[1,6]+aMat_B[2,7]*aMPC_U_Plan[1,7]+aMat_B[2,8]*aMPC_U_Plan[1,8];
aMPC_X_Pred[1,3] := aMat_A[3,1]*aMPC_X_Pred[0,1]+aMat_A[3,2]*aMPC_X_Pred[0,2]+aMat_A[3,3]*aMPC_X_Pred[0,3]+aMat_A[3,4]*aMPC_X_Pred[0,4]+aMat_A[3,5]*aMPC_X_Pred[0,5]+aMat_A[3,6]*aMPC_X_Pred[0,6]+aMat_A[3,7]*aMPC_X_Pred[0,7]+aMat_A[3,8]*aMPC_X_Pred[0,8] + aMat_B[3,1]*aMPC_U_Plan[1,1]+aMat_B[3,2]*aMPC_U_Plan[1,2]+aMat_B[3,3]*aMPC_U_Plan[1,3]+aMat_B[3,4]*aMPC_U_Plan[1,4]+aMat_B[3,5]*aMPC_U_Plan[1,5]+aMat_B[3,6]*aMPC_U_Plan[1,6]+aMat_B[3,7]*aMPC_U_Plan[1,7]+aMat_B[3,8]*aMPC_U_Plan[1,8];
aMPC_X_Pred[1,4] := aMat_A[4,1]*aMPC_X_Pred[0,1]+aMat_A[4,2]*aMPC_X_Pred[0,2]+aMat_A[4,3]*aMPC_X_Pred[0,3]+aMat_A[4,4]*aMPC_X_Pred[0,4]+aMat_A[4,5]*aMPC_X_Pred[0,5]+aMat_A[4,6]*aMPC_X_Pred[0,6]+aMat_A[4,7]*aMPC_X_Pred[0,7]+aMat_A[4,8]*aMPC_X_Pred[0,8] + aMat_B[4,1]*aMPC_U_Plan[1,1]+aMat_B[4,2]*aMPC_U_Plan[1,2]+aMat_B[4,3]*aMPC_U_Plan[1,3]+aMat_B[4,4]*aMPC_U_Plan[1,4]+aMat_B[4,5]*aMPC_U_Plan[1,5]+aMat_B[4,6]*aMPC_U_Plan[1,6]+aMat_B[4,7]*aMPC_U_Plan[1,7]+aMat_B[4,8]*aMPC_U_Plan[1,8];
aMPC_X_Pred[1,5] := aMat_A[5,1]*aMPC_X_Pred[0,1]+aMat_A[5,2]*aMPC_X_Pred[0,2]+aMat_A[5,3]*aMPC_X_Pred[0,3]+aMat_A[5,4]*aMPC_X_Pred[0,4]+aMat_A[5,5]*aMPC_X_Pred[0,5]+aMat_A[5,6]*aMPC_X_Pred[0,6]+aMat_A[5,7]*aMPC_X_Pred[0,7]+aMat_A[5,8]*aMPC_X_Pred[0,8] + aMat_B[5,1]*aMPC_U_Plan[1,1]+aMat_B[5,2]*aMPC_U_Plan[1,2]+aMat_B[5,3]*aMPC_U_Plan[1,3]+aMat_B[5,4]*aMPC_U_Plan[1,4]+aMat_B[5,5]*aMPC_U_Plan[1,5]+aMat_B[5,6]*aMPC_U_Plan[1,6]+aMat_B[5,7]*aMPC_U_Plan[1,7]+aMat_B[5,8]*aMPC_U_Plan[1,8];
aMPC_X_Pred[1,6] := aMat_A[6,1]*aMPC_X_Pred[0,1]+aMat_A[6,2]*aMPC_X_Pred[0,2]+aMat_A[6,3]*aMPC_X_Pred[0,3]+aMat_A[6,4]*aMPC_X_Pred[0,4]+aMat_A[6,5]*aMPC_X_Pred[0,5]+aMat_A[6,6]*aMPC_X_Pred[0,6]+aMat_A[6,7]*aMPC_X_Pred[0,7]+aMat_A[6,8]*aMPC_X_Pred[0,8] + aMat_B[6,1]*aMPC_U_Plan[1,1]+aMat_B[6,2]*aMPC_U_Plan[1,2]+aMat_B[6,3]*aMPC_U_Plan[1,3]+aMat_B[6,4]*aMPC_U_Plan[1,4]+aMat_B[6,5]*aMPC_U_Plan[1,5]+aMat_B[6,6]*aMPC_U_Plan[1,6]+aMat_B[6,7]*aMPC_U_Plan[1,7]+aMat_B[6,8]*aMPC_U_Plan[1,8];
aMPC_X_Pred[1,7] := aMat_A[7,1]*aMPC_X_Pred[0,1]+aMat_A[7,2]*aMPC_X_Pred[0,2]+aMat_A[7,3]*aMPC_X_Pred[0,3]+aMat_A[7,4]*aMPC_X_Pred[0,4]+aMat_A[7,5]*aMPC_X_Pred[0,5]+aMat_A[7,6]*aMPC_X_Pred[0,6]+aMat_A[7,7]*aMPC_X_Pred[0,7]+aMat_A[7,8]*aMPC_X_Pred[0,8] + aMat_B[7,1]*aMPC_U_Plan[1,1]+aMat_B[7,2]*aMPC_U_Plan[1,2]+aMat_B[7,3]*aMPC_U_Plan[1,3]+aMat_B[7,4]*aMPC_U_Plan[1,4]+aMat_B[7,5]*aMPC_U_Plan[1,5]+aMat_B[7,6]*aMPC_U_Plan[1,6]+aMat_B[7,7]*aMPC_U_Plan[1,7]+aMat_B[7,8]*aMPC_U_Plan[1,8];
aMPC_X_Pred[1,8] := aMat_A[8,1]*aMPC_X_Pred[0,1]+aMat_A[8,2]*aMPC_X_Pred[0,2]+aMat_A[8,3]*aMPC_X_Pred[0,3]+aMat_A[8,4]*aMPC_X_Pred[0,4]+aMat_A[8,5]*aMPC_X_Pred[0,5]+aMat_A[8,6]*aMPC_X_Pred[0,6]+aMat_A[8,7]*aMPC_X_Pred[0,7]+aMat_A[8,8]*aMPC_X_Pred[0,8] + aMat_B[8,1]*aMPC_U_Plan[1,1]+aMat_B[8,2]*aMPC_U_Plan[1,2]+aMat_B[8,3]*aMPC_U_Plan[1,3]+aMat_B[8,4]*aMPC_U_Plan[1,4]+aMat_B[8,5]*aMPC_U_Plan[1,5]+aMat_B[8,6]*aMPC_U_Plan[1,6]+aMat_B[8,7]*aMPC_U_Plan[1,7]+aMat_B[8,8]*aMPC_U_Plan[1,8];
aMPC_Y_Pred[1,1] := aMat_C[1,1]*aMPC_X_Pred[1,1] + aMat_D[1,1]*aMPC_U_Plan[1,1];
aMPC_Y_Pred[1,2] := aMat_C[2,2]*aMPC_X_Pred[1,2] + aMat_D[2,2]*aMPC_U_Plan[1,2];
aMPC_Y_Pred[1,3] := aMat_C[3,3]*aMPC_X_Pred[1,3] + aMat_D[3,3]*aMPC_U_Plan[1,3];
aMPC_Y_Pred[1,4] := aMat_C[4,4]*aMPC_X_Pred[1,4] + aMat_D[4,4]*aMPC_U_Plan[1,4];
aMPC_Y_Pred[1,5] := aMat_C[5,5]*aMPC_X_Pred[1,5] + aMat_D[5,5]*aMPC_U_Plan[1,5];
aMPC_Y_Pred[1,6] := aMat_C[6,6]*aMPC_X_Pred[1,6] + aMat_D[6,6]*aMPC_U_Plan[1,6];
aMPC_Y_Pred[1,7] := aMat_C[7,7]*aMPC_X_Pred[1,7] + aMat_D[7,7]*aMPC_U_Plan[1,7];
aMPC_Y_Pred[1,8] := aMat_C[8,8]*aMPC_X_Pred[1,8] + aMat_D[8,8]*aMPC_U_Plan[1,8];
(* Horizon Step k=2: State Propagation X[2] = A*X[1] + B*U[2] and Output Y[2] = C*X[2] + D*U[2] [Nm] *)
aMPC_X_Pred[2,1] := aMat_A[1,1]*aMPC_X_Pred[1,1]+aMat_A[1,2]*aMPC_X_Pred[1,2]+aMat_A[1,3]*aMPC_X_Pred[1,3]+aMat_A[1,4]*aMPC_X_Pred[1,4]+aMat_A[1,5]*aMPC_X_Pred[1,5]+aMat_A[1,6]*aMPC_X_Pred[1,6]+aMat_A[1,7]*aMPC_X_Pred[1,7]+aMat_A[1,8]*aMPC_X_Pred[1,8] + aMat_B[1,1]*aMPC_U_Plan[2,1]+aMat_B[1,2]*aMPC_U_Plan[2,2]+aMat_B[1,3]*aMPC_U_Plan[2,3]+aMat_B[1,4]*aMPC_U_Plan[2,4]+aMat_B[1,5]*aMPC_U_Plan[2,5]+aMat_B[1,6]*aMPC_U_Plan[2,6]+aMat_B[1,7]*aMPC_U_Plan[2,7]+aMat_B[1,8]*aMPC_U_Plan[2,8];
aMPC_X_Pred[2,2] := aMat_A[2,1]*aMPC_X_Pred[1,1]+aMat_A[2,2]*aMPC_X_Pred[1,2]+aMat_A[2,3]*aMPC_X_Pred[1,3]+aMat_A[2,4]*aMPC_X_Pred[1,4]+aMat_A[2,5]*aMPC_X_Pred[1,5]+aMat_A[2,6]*aMPC_X_Pred[1,6]+aMat_A[2,7]*aMPC_X_Pred[1,7]+aMat_A[2,8]*aMPC_X_Pred[1,8] + aMat_B[2,1]*aMPC_U_Plan[2,1]+aMat_B[2,2]*aMPC_U_Plan[2,2]+aMat_B[2,3]*aMPC_U_Plan[2,3]+aMat_B[2,4]*aMPC_U_Plan[2,4]+aMat_B[2,5]*aMPC_U_Plan[2,5]+aMat_B[2,6]*aMPC_U_Plan[2,6]+aMat_B[2,7]*aMPC_U_Plan[2,7]+aMat_B[2,8]*aMPC_U_Plan[2,8];
aMPC_X_Pred[2,3] := aMat_A[3,1]*aMPC_X_Pred[1,1]+aMat_A[3,2]*aMPC_X_Pred[1,2]+aMat_A[3,3]*aMPC_X_Pred[1,3]+aMat_A[3,4]*aMPC_X_Pred[1,4]+aMat_A[3,5]*aMPC_X_Pred[1,5]+aMat_A[3,6]*aMPC_X_Pred[1,6]+aMat_A[3,7]*aMPC_X_Pred[1,7]+aMat_A[3,8]*aMPC_X_Pred[1,8] + aMat_B[3,1]*aMPC_U_Plan[2,1]+aMat_B[3,2]*aMPC_U_Plan[2,2]+aMat_B[3,3]*aMPC_U_Plan[2,3]+aMat_B[3,4]*aMPC_U_Plan[2,4]+aMat_B[3,5]*aMPC_U_Plan[2,5]+aMat_B[3,6]*aMPC_U_Plan[2,6]+aMat_B[3,7]*aMPC_U_Plan[2,7]+aMat_B[3,8]*aMPC_U_Plan[2,8];
aMPC_X_Pred[2,4] := aMat_A[4,1]*aMPC_X_Pred[1,1]+aMat_A[4,2]*aMPC_X_Pred[1,2]+aMat_A[4,3]*aMPC_X_Pred[1,3]+aMat_A[4,4]*aMPC_X_Pred[1,4]+aMat_A[4,5]*aMPC_X_Pred[1,5]+aMat_A[4,6]*aMPC_X_Pred[1,6]+aMat_A[4,7]*aMPC_X_Pred[1,7]+aMat_A[4,8]*aMPC_X_Pred[1,8] + aMat_B[4,1]*aMPC_U_Plan[2,1]+aMat_B[4,2]*aMPC_U_Plan[2,2]+aMat_B[4,3]*aMPC_U_Plan[2,3]+aMat_B[4,4]*aMPC_U_Plan[2,4]+aMat_B[4,5]*aMPC_U_Plan[2,5]+aMat_B[4,6]*aMPC_U_Plan[2,6]+aMat_B[4,7]*aMPC_U_Plan[2,7]+aMat_B[4,8]*aMPC_U_Plan[2,8];
aMPC_X_Pred[2,5] := aMat_A[5,1]*aMPC_X_Pred[1,1]+aMat_A[5,2]*aMPC_X_Pred[1,2]+aMat_A[5,3]*aMPC_X_Pred[1,3]+aMat_A[5,4]*aMPC_X_Pred[1,4]+aMat_A[5,5]*aMPC_X_Pred[1,5]+aMat_A[5,6]*aMPC_X_Pred[1,6]+aMat_A[5,7]*aMPC_X_Pred[1,7]+aMat_A[5,8]*aMPC_X_Pred[1,8] + aMat_B[5,1]*aMPC_U_Plan[2,1]+aMat_B[5,2]*aMPC_U_Plan[2,2]+aMat_B[5,3]*aMPC_U_Plan[2,3]+aMat_B[5,4]*aMPC_U_Plan[2,4]+aMat_B[5,5]*aMPC_U_Plan[2,5]+aMat_B[5,6]*aMPC_U_Plan[2,6]+aMat_B[5,7]*aMPC_U_Plan[2,7]+aMat_B[5,8]*aMPC_U_Plan[2,8];
aMPC_X_Pred[2,6] := aMat_A[6,1]*aMPC_X_Pred[1,1]+aMat_A[6,2]*aMPC_X_Pred[1,2]+aMat_A[6,3]*aMPC_X_Pred[1,3]+aMat_A[6,4]*aMPC_X_Pred[1,4]+aMat_A[6,5]*aMPC_X_Pred[1,5]+aMat_A[6,6]*aMPC_X_Pred[1,6]+aMat_A[6,7]*aMPC_X_Pred[1,7]+aMat_A[6,8]*aMPC_X_Pred[1,8] + aMat_B[6,1]*aMPC_U_Plan[2,1]+aMat_B[6,2]*aMPC_U_Plan[2,2]+aMat_B[6,3]*aMPC_U_Plan[2,3]+aMat_B[6,4]*aMPC_U_Plan[2,4]+aMat_B[6,5]*aMPC_U_Plan[2,5]+aMat_B[6,6]*aMPC_U_Plan[2,6]+aMat_B[6,7]*aMPC_U_Plan[2,7]+aMat_B[6,8]*aMPC_U_Plan[2,8];
aMPC_X_Pred[2,7] := aMat_A[7,1]*aMPC_X_Pred[1,1]+aMat_A[7,2]*aMPC_X_Pred[1,2]+aMat_A[7,3]*aMPC_X_Pred[1,3]+aMat_A[7,4]*aMPC_X_Pred[1,4]+aMat_A[7,5]*aMPC_X_Pred[1,5]+aMat_A[7,6]*aMPC_X_Pred[1,6]+aMat_A[7,7]*aMPC_X_Pred[1,7]+aMat_A[7,8]*aMPC_X_Pred[1,8] + aMat_B[7,1]*aMPC_U_Plan[2,1]+aMat_B[7,2]*aMPC_U_Plan[2,2]+aMat_B[7,3]*aMPC_U_Plan[2,3]+aMat_B[7,4]*aMPC_U_Plan[2,4]+aMat_B[7,5]*aMPC_U_Plan[2,5]+aMat_B[7,6]*aMPC_U_Plan[2,6]+aMat_B[7,7]*aMPC_U_Plan[2,7]+aMat_B[7,8]*aMPC_U_Plan[2,8];
aMPC_X_Pred[2,8] := aMat_A[8,1]*aMPC_X_Pred[1,1]+aMat_A[8,2]*aMPC_X_Pred[1,2]+aMat_A[8,3]*aMPC_X_Pred[1,3]+aMat_A[8,4]*aMPC_X_Pred[1,4]+aMat_A[8,5]*aMPC_X_Pred[1,5]+aMat_A[8,6]*aMPC_X_Pred[1,6]+aMat_A[8,7]*aMPC_X_Pred[1,7]+aMat_A[8,8]*aMPC_X_Pred[1,8] + aMat_B[8,1]*aMPC_U_Plan[2,1]+aMat_B[8,2]*aMPC_U_Plan[2,2]+aMat_B[8,3]*aMPC_U_Plan[2,3]+aMat_B[8,4]*aMPC_U_Plan[2,4]+aMat_B[8,5]*aMPC_U_Plan[2,5]+aMat_B[8,6]*aMPC_U_Plan[2,6]+aMat_B[8,7]*aMPC_U_Plan[2,7]+aMat_B[8,8]*aMPC_U_Plan[2,8];
aMPC_Y_Pred[2,1] := aMat_C[1,1]*aMPC_X_Pred[2,1] + aMat_D[1,1]*aMPC_U_Plan[2,1];
aMPC_Y_Pred[2,2] := aMat_C[2,2]*aMPC_X_Pred[2,2] + aMat_D[2,2]*aMPC_U_Plan[2,2];
aMPC_Y_Pred[2,3] := aMat_C[3,3]*aMPC_X_Pred[2,3] + aMat_D[3,3]*aMPC_U_Plan[2,3];
aMPC_Y_Pred[2,4] := aMat_C[4,4]*aMPC_X_Pred[2,4] + aMat_D[4,4]*aMPC_U_Plan[2,4];
aMPC_Y_Pred[2,5] := aMat_C[5,5]*aMPC_X_Pred[2,5] + aMat_D[5,5]*aMPC_U_Plan[2,5];
aMPC_Y_Pred[2,6] := aMat_C[6,6]*aMPC_X_Pred[2,6] + aMat_D[6,6]*aMPC_U_Plan[2,6];
aMPC_Y_Pred[2,7] := aMat_C[7,7]*aMPC_X_Pred[2,7] + aMat_D[7,7]*aMPC_U_Plan[2,7];
aMPC_Y_Pred[2,8] := aMat_C[8,8]*aMPC_X_Pred[2,8] + aMat_D[8,8]*aMPC_U_Plan[2,8];
(* Horizon Step k=3: State Propagation X[3] = A*X[2] + B*U[3] and Output Y[3] = C*X[3] + D*U[3] [Nm] *)
aMPC_X_Pred[3,1] := aMat_A[1,1]*aMPC_X_Pred[2,1]+aMat_A[1,2]*aMPC_X_Pred[2,2]+aMat_A[1,3]*aMPC_X_Pred[2,3]+aMat_A[1,4]*aMPC_X_Pred[2,4]+aMat_A[1,5]*aMPC_X_Pred[2,5]+aMat_A[1,6]*aMPC_X_Pred[2,6]+aMat_A[1,7]*aMPC_X_Pred[2,7]+aMat_A[1,8]*aMPC_X_Pred[2,8] + aMat_B[1,1]*aMPC_U_Plan[3,1]+aMat_B[1,2]*aMPC_U_Plan[3,2]+aMat_B[1,3]*aMPC_U_Plan[3,3]+aMat_B[1,4]*aMPC_U_Plan[3,4]+aMat_B[1,5]*aMPC_U_Plan[3,5]+aMat_B[1,6]*aMPC_U_Plan[3,6]+aMat_B[1,7]*aMPC_U_Plan[3,7]+aMat_B[1,8]*aMPC_U_Plan[3,8];
aMPC_X_Pred[3,2] := aMat_A[2,1]*aMPC_X_Pred[2,1]+aMat_A[2,2]*aMPC_X_Pred[2,2]+aMat_A[2,3]*aMPC_X_Pred[2,3]+aMat_A[2,4]*aMPC_X_Pred[2,4]+aMat_A[2,5]*aMPC_X_Pred[2,5]+aMat_A[2,6]*aMPC_X_Pred[2,6]+aMat_A[2,7]*aMPC_X_Pred[2,7]+aMat_A[2,8]*aMPC_X_Pred[2,8] + aMat_B[2,1]*aMPC_U_Plan[3,1]+aMat_B[2,2]*aMPC_U_Plan[3,2]+aMat_B[2,3]*aMPC_U_Plan[3,3]+aMat_B[2,4]*aMPC_U_Plan[3,4]+aMat_B[2,5]*aMPC_U_Plan[3,5]+aMat_B[2,6]*aMPC_U_Plan[3,6]+aMat_B[2,7]*aMPC_U_Plan[3,7]+aMat_B[2,8]*aMPC_U_Plan[3,8];
aMPC_X_Pred[3,3] := aMat_A[3,1]*aMPC_X_Pred[2,1]+aMat_A[3,2]*aMPC_X_Pred[2,2]+aMat_A[3,3]*aMPC_X_Pred[2,3]+aMat_A[3,4]*aMPC_X_Pred[2,4]+aMat_A[3,5]*aMPC_X_Pred[2,5]+aMat_A[3,6]*aMPC_X_Pred[2,6]+aMat_A[3,7]*aMPC_X_Pred[2,7]+aMat_A[3,8]*aMPC_X_Pred[2,8] + aMat_B[3,1]*aMPC_U_Plan[3,1]+aMat_B[3,2]*aMPC_U_Plan[3,2]+aMat_B[3,3]*aMPC_U_Plan[3,3]+aMat_B[3,4]*aMPC_U_Plan[3,4]+aMat_B[3,5]*aMPC_U_Plan[3,5]+aMat_B[3,6]*aMPC_U_Plan[3,6]+aMat_B[3,7]*aMPC_U_Plan[3,7]+aMat_B[3,8]*aMPC_U_Plan[3,8];
aMPC_X_Pred[3,4] := aMat_A[4,1]*aMPC_X_Pred[2,1]+aMat_A[4,2]*aMPC_X_Pred[2,2]+aMat_A[4,3]*aMPC_X_Pred[2,3]+aMat_A[4,4]*aMPC_X_Pred[2,4]+aMat_A[4,5]*aMPC_X_Pred[2,5]+aMat_A[4,6]*aMPC_X_Pred[2,6]+aMat_A[4,7]*aMPC_X_Pred[2,7]+aMat_A[4,8]*aMPC_X_Pred[2,8] + aMat_B[4,1]*aMPC_U_Plan[3,1]+aMat_B[4,2]*aMPC_U_Plan[3,2]+aMat_B[4,3]*aMPC_U_Plan[3,3]+aMat_B[4,4]*aMPC_U_Plan[3,4]+aMat_B[4,5]*aMPC_U_Plan[3,5]+aMat_B[4,6]*aMPC_U_Plan[3,6]+aMat_B[4,7]*aMPC_U_Plan[3,7]+aMat_B[4,8]*aMPC_U_Plan[3,8];
aMPC_X_Pred[3,5] := aMat_A[5,1]*aMPC_X_Pred[2,1]+aMat_A[5,2]*aMPC_X_Pred[2,2]+aMat_A[5,3]*aMPC_X_Pred[2,3]+aMat_A[5,4]*aMPC_X_Pred[2,4]+aMat_A[5,5]*aMPC_X_Pred[2,5]+aMat_A[5,6]*aMPC_X_Pred[2,6]+aMat_A[5,7]*aMPC_X_Pred[2,7]+aMat_A[5,8]*aMPC_X_Pred[2,8] + aMat_B[5,1]*aMPC_U_Plan[3,1]+aMat_B[5,2]*aMPC_U_Plan[3,2]+aMat_B[5,3]*aMPC_U_Plan[3,3]+aMat_B[5,4]*aMPC_U_Plan[3,4]+aMat_B[5,5]*aMPC_U_Plan[3,5]+aMat_B[5,6]*aMPC_U_Plan[3,6]+aMat_B[5,7]*aMPC_U_Plan[3,7]+aMat_B[5,8]*aMPC_U_Plan[3,8];
aMPC_X_Pred[3,6] := aMat_A[6,1]*aMPC_X_Pred[2,1]+aMat_A[6,2]*aMPC_X_Pred[2,2]+aMat_A[6,3]*aMPC_X_Pred[2,3]+aMat_A[6,4]*aMPC_X_Pred[2,4]+aMat_A[6,5]*aMPC_X_Pred[2,5]+aMat_A[6,6]*aMPC_X_Pred[2,6]+aMat_A[6,7]*aMPC_X_Pred[2,7]+aMat_A[6,8]*aMPC_X_Pred[2,8] + aMat_B[6,1]*aMPC_U_Plan[3,1]+aMat_B[6,2]*aMPC_U_Plan[3,2]+aMat_B[6,3]*aMPC_U_Plan[3,3]+aMat_B[6,4]*aMPC_U_Plan[3,4]+aMat_B[6,5]*aMPC_U_Plan[3,5]+aMat_B[6,6]*aMPC_U_Plan[3,6]+aMat_B[6,7]*aMPC_U_Plan[3,7]+aMat_B[6,8]*aMPC_U_Plan[3,8];
aMPC_X_Pred[3,7] := aMat_A[7,1]*aMPC_X_Pred[2,1]+aMat_A[7,2]*aMPC_X_Pred[2,2]+aMat_A[7,3]*aMPC_X_Pred[2,3]+aMat_A[7,4]*aMPC_X_Pred[2,4]+aMat_A[7,5]*aMPC_X_Pred[2,5]+aMat_A[7,6]*aMPC_X_Pred[2,6]+aMat_A[7,7]*aMPC_X_Pred[2,7]+aMat_A[7,8]*aMPC_X_Pred[2,8] + aMat_B[7,1]*aMPC_U_Plan[3,1]+aMat_B[7,2]*aMPC_U_Plan[3,2]+aMat_B[7,3]*aMPC_U_Plan[3,3]+aMat_B[7,4]*aMPC_U_Plan[3,4]+aMat_B[7,5]*aMPC_U_Plan[3,5]+aMat_B[7,6]*aMPC_U_Plan[3,6]+aMat_B[7,7]*aMPC_U_Plan[3,7]+aMat_B[7,8]*aMPC_U_Plan[3,8];
aMPC_X_Pred[3,8] := aMat_A[8,1]*aMPC_X_Pred[2,1]+aMat_A[8,2]*aMPC_X_Pred[2,2]+aMat_A[8,3]*aMPC_X_Pred[2,3]+aMat_A[8,4]*aMPC_X_Pred[2,4]+aMat_A[8,5]*aMPC_X_Pred[2,5]+aMat_A[8,6]*aMPC_X_Pred[2,6]+aMat_A[8,7]*aMPC_X_Pred[2,7]+aMat_A[8,8]*aMPC_X_Pred[2,8] + aMat_B[8,1]*aMPC_U_Plan[3,1]+aMat_B[8,2]*aMPC_U_Plan[3,2]+aMat_B[8,3]*aMPC_U_Plan[3,3]+aMat_B[8,4]*aMPC_U_Plan[3,4]+aMat_B[8,5]*aMPC_U_Plan[3,5]+aMat_B[8,6]*aMPC_U_Plan[3,6]+aMat_B[8,7]*aMPC_U_Plan[3,7]+aMat_B[8,8]*aMPC_U_Plan[3,8];
aMPC_Y_Pred[3,1] := aMat_C[1,1]*aMPC_X_Pred[3,1] + aMat_D[1,1]*aMPC_U_Plan[3,1];
aMPC_Y_Pred[3,2] := aMat_C[2,2]*aMPC_X_Pred[3,2] + aMat_D[2,2]*aMPC_U_Plan[3,2];
aMPC_Y_Pred[3,3] := aMat_C[3,3]*aMPC_X_Pred[3,3] + aMat_D[3,3]*aMPC_U_Plan[3,3];
aMPC_Y_Pred[3,4] := aMat_C[4,4]*aMPC_X_Pred[3,4] + aMat_D[4,4]*aMPC_U_Plan[3,4];
aMPC_Y_Pred[3,5] := aMat_C[5,5]*aMPC_X_Pred[3,5] + aMat_D[5,5]*aMPC_U_Plan[3,5];
aMPC_Y_Pred[3,6] := aMat_C[6,6]*aMPC_X_Pred[3,6] + aMat_D[6,6]*aMPC_U_Plan[3,6];
aMPC_Y_Pred[3,7] := aMat_C[7,7]*aMPC_X_Pred[3,7] + aMat_D[7,7]*aMPC_U_Plan[3,7];
aMPC_Y_Pred[3,8] := aMat_C[8,8]*aMPC_X_Pred[3,8] + aMat_D[8,8]*aMPC_U_Plan[3,8];
(* Horizon Step k=4: State Propagation X[4] = A*X[3] + B*U[4] and Output Y[4] = C*X[4] + D*U[4] [Nm] *)
aMPC_X_Pred[4,1] := aMat_A[1,1]*aMPC_X_Pred[3,1]+aMat_A[1,2]*aMPC_X_Pred[3,2]+aMat_A[1,3]*aMPC_X_Pred[3,3]+aMat_A[1,4]*aMPC_X_Pred[3,4]+aMat_A[1,5]*aMPC_X_Pred[3,5]+aMat_A[1,6]*aMPC_X_Pred[3,6]+aMat_A[1,7]*aMPC_X_Pred[3,7]+aMat_A[1,8]*aMPC_X_Pred[3,8] + aMat_B[1,1]*aMPC_U_Plan[4,1]+aMat_B[1,2]*aMPC_U_Plan[4,2]+aMat_B[1,3]*aMPC_U_Plan[4,3]+aMat_B[1,4]*aMPC_U_Plan[4,4]+aMat_B[1,5]*aMPC_U_Plan[4,5]+aMat_B[1,6]*aMPC_U_Plan[4,6]+aMat_B[1,7]*aMPC_U_Plan[4,7]+aMat_B[1,8]*aMPC_U_Plan[4,8];
aMPC_X_Pred[4,2] := aMat_A[2,1]*aMPC_X_Pred[3,1]+aMat_A[2,2]*aMPC_X_Pred[3,2]+aMat_A[2,3]*aMPC_X_Pred[3,3]+aMat_A[2,4]*aMPC_X_Pred[3,4]+aMat_A[2,5]*aMPC_X_Pred[3,5]+aMat_A[2,6]*aMPC_X_Pred[3,6]+aMat_A[2,7]*aMPC_X_Pred[3,7]+aMat_A[2,8]*aMPC_X_Pred[3,8] + aMat_B[2,1]*aMPC_U_Plan[4,1]+aMat_B[2,2]*aMPC_U_Plan[4,2]+aMat_B[2,3]*aMPC_U_Plan[4,3]+aMat_B[2,4]*aMPC_U_Plan[4,4]+aMat_B[2,5]*aMPC_U_Plan[4,5]+aMat_B[2,6]*aMPC_U_Plan[4,6]+aMat_B[2,7]*aMPC_U_Plan[4,7]+aMat_B[2,8]*aMPC_U_Plan[4,8];
aMPC_X_Pred[4,3] := aMat_A[3,1]*aMPC_X_Pred[3,1]+aMat_A[3,2]*aMPC_X_Pred[3,2]+aMat_A[3,3]*aMPC_X_Pred[3,3]+aMat_A[3,4]*aMPC_X_Pred[3,4]+aMat_A[3,5]*aMPC_X_Pred[3,5]+aMat_A[3,6]*aMPC_X_Pred[3,6]+aMat_A[3,7]*aMPC_X_Pred[3,7]+aMat_A[3,8]*aMPC_X_Pred[3,8] + aMat_B[3,1]*aMPC_U_Plan[4,1]+aMat_B[3,2]*aMPC_U_Plan[4,2]+aMat_B[3,3]*aMPC_U_Plan[4,3]+aMat_B[3,4]*aMPC_U_Plan[4,4]+aMat_B[3,5]*aMPC_U_Plan[4,5]+aMat_B[3,6]*aMPC_U_Plan[4,6]+aMat_B[3,7]*aMPC_U_Plan[4,7]+aMat_B[3,8]*aMPC_U_Plan[4,8];
aMPC_X_Pred[4,4] := aMat_A[4,1]*aMPC_X_Pred[3,1]+aMat_A[4,2]*aMPC_X_Pred[3,2]+aMat_A[4,3]*aMPC_X_Pred[3,3]+aMat_A[4,4]*aMPC_X_Pred[3,4]+aMat_A[4,5]*aMPC_X_Pred[3,5]+aMat_A[4,6]*aMPC_X_Pred[3,6]+aMat_A[4,7]*aMPC_X_Pred[3,7]+aMat_A[4,8]*aMPC_X_Pred[3,8] + aMat_B[4,1]*aMPC_U_Plan[4,1]+aMat_B[4,2]*aMPC_U_Plan[4,2]+aMat_B[4,3]*aMPC_U_Plan[4,3]+aMat_B[4,4]*aMPC_U_Plan[4,4]+aMat_B[4,5]*aMPC_U_Plan[4,5]+aMat_B[4,6]*aMPC_U_Plan[4,6]+aMat_B[4,7]*aMPC_U_Plan[4,7]+aMat_B[4,8]*aMPC_U_Plan[4,8];
aMPC_X_Pred[4,5] := aMat_A[5,1]*aMPC_X_Pred[3,1]+aMat_A[5,2]*aMPC_X_Pred[3,2]+aMat_A[5,3]*aMPC_X_Pred[3,3]+aMat_A[5,4]*aMPC_X_Pred[3,4]+aMat_A[5,5]*aMPC_X_Pred[3,5]+aMat_A[5,6]*aMPC_X_Pred[3,6]+aMat_A[5,7]*aMPC_X_Pred[3,7]+aMat_A[5,8]*aMPC_X_Pred[3,8] + aMat_B[5,1]*aMPC_U_Plan[4,1]+aMat_B[5,2]*aMPC_U_Plan[4,2]+aMat_B[5,3]*aMPC_U_Plan[4,3]+aMat_B[5,4]*aMPC_U_Plan[4,4]+aMat_B[5,5]*aMPC_U_Plan[4,5]+aMat_B[5,6]*aMPC_U_Plan[4,6]+aMat_B[5,7]*aMPC_U_Plan[4,7]+aMat_B[5,8]*aMPC_U_Plan[4,8];
aMPC_X_Pred[4,6] := aMat_A[6,1]*aMPC_X_Pred[3,1]+aMat_A[6,2]*aMPC_X_Pred[3,2]+aMat_A[6,3]*aMPC_X_Pred[3,3]+aMat_A[6,4]*aMPC_X_Pred[3,4]+aMat_A[6,5]*aMPC_X_Pred[3,5]+aMat_A[6,6]*aMPC_X_Pred[3,6]+aMat_A[6,7]*aMPC_X_Pred[3,7]+aMat_A[6,8]*aMPC_X_Pred[3,8] + aMat_B[6,1]*aMPC_U_Plan[4,1]+aMat_B[6,2]*aMPC_U_Plan[4,2]+aMat_B[6,3]*aMPC_U_Plan[4,3]+aMat_B[6,4]*aMPC_U_Plan[4,4]+aMat_B[6,5]*aMPC_U_Plan[4,5]+aMat_B[6,6]*aMPC_U_Plan[4,6]+aMat_B[6,7]*aMPC_U_Plan[4,7]+aMat_B[6,8]*aMPC_U_Plan[4,8];
aMPC_X_Pred[4,7] := aMat_A[7,1]*aMPC_X_Pred[3,1]+aMat_A[7,2]*aMPC_X_Pred[3,2]+aMat_A[7,3]*aMPC_X_Pred[3,3]+aMat_A[7,4]*aMPC_X_Pred[3,4]+aMat_A[7,5]*aMPC_X_Pred[3,5]+aMat_A[7,6]*aMPC_X_Pred[3,6]+aMat_A[7,7]*aMPC_X_Pred[3,7]+aMat_A[7,8]*aMPC_X_Pred[3,8] + aMat_B[7,1]*aMPC_U_Plan[4,1]+aMat_B[7,2]*aMPC_U_Plan[4,2]+aMat_B[7,3]*aMPC_U_Plan[4,3]+aMat_B[7,4]*aMPC_U_Plan[4,4]+aMat_B[7,5]*aMPC_U_Plan[4,5]+aMat_B[7,6]*aMPC_U_Plan[4,6]+aMat_B[7,7]*aMPC_U_Plan[4,7]+aMat_B[7,8]*aMPC_U_Plan[4,8];
aMPC_X_Pred[4,8] := aMat_A[8,1]*aMPC_X_Pred[3,1]+aMat_A[8,2]*aMPC_X_Pred[3,2]+aMat_A[8,3]*aMPC_X_Pred[3,3]+aMat_A[8,4]*aMPC_X_Pred[3,4]+aMat_A[8,5]*aMPC_X_Pred[3,5]+aMat_A[8,6]*aMPC_X_Pred[3,6]+aMat_A[8,7]*aMPC_X_Pred[3,7]+aMat_A[8,8]*aMPC_X_Pred[3,8] + aMat_B[8,1]*aMPC_U_Plan[4,1]+aMat_B[8,2]*aMPC_U_Plan[4,2]+aMat_B[8,3]*aMPC_U_Plan[4,3]+aMat_B[8,4]*aMPC_U_Plan[4,4]+aMat_B[8,5]*aMPC_U_Plan[4,5]+aMat_B[8,6]*aMPC_U_Plan[4,6]+aMat_B[8,7]*aMPC_U_Plan[4,7]+aMat_B[8,8]*aMPC_U_Plan[4,8];
aMPC_Y_Pred[4,1] := aMat_C[1,1]*aMPC_X_Pred[4,1] + aMat_D[1,1]*aMPC_U_Plan[4,1];
aMPC_Y_Pred[4,2] := aMat_C[2,2]*aMPC_X_Pred[4,2] + aMat_D[2,2]*aMPC_U_Plan[4,2];
aMPC_Y_Pred[4,3] := aMat_C[3,3]*aMPC_X_Pred[4,3] + aMat_D[3,3]*aMPC_U_Plan[4,3];
aMPC_Y_Pred[4,4] := aMat_C[4,4]*aMPC_X_Pred[4,4] + aMat_D[4,4]*aMPC_U_Plan[4,4];
aMPC_Y_Pred[4,5] := aMat_C[5,5]*aMPC_X_Pred[4,5] + aMat_D[5,5]*aMPC_U_Plan[4,5];
aMPC_Y_Pred[4,6] := aMat_C[6,6]*aMPC_X_Pred[4,6] + aMat_D[6,6]*aMPC_U_Plan[4,6];
aMPC_Y_Pred[4,7] := aMat_C[7,7]*aMPC_X_Pred[4,7] + aMat_D[7,7]*aMPC_U_Plan[4,7];
aMPC_Y_Pred[4,8] := aMat_C[8,8]*aMPC_X_Pred[4,8] + aMat_D[8,8]*aMPC_U_Plan[4,8];
(* Horizon Step k=5: State Propagation X[5] = A*X[4] + B*U[5] and Output Y[5] = C*X[5] + D*U[5] [Nm] *)
aMPC_X_Pred[5,1] := aMat_A[1,1]*aMPC_X_Pred[4,1]+aMat_A[1,2]*aMPC_X_Pred[4,2]+aMat_A[1,3]*aMPC_X_Pred[4,3]+aMat_A[1,4]*aMPC_X_Pred[4,4]+aMat_A[1,5]*aMPC_X_Pred[4,5]+aMat_A[1,6]*aMPC_X_Pred[4,6]+aMat_A[1,7]*aMPC_X_Pred[4,7]+aMat_A[1,8]*aMPC_X_Pred[4,8] + aMat_B[1,1]*aMPC_U_Plan[5,1]+aMat_B[1,2]*aMPC_U_Plan[5,2]+aMat_B[1,3]*aMPC_U_Plan[5,3]+aMat_B[1,4]*aMPC_U_Plan[5,4]+aMat_B[1,5]*aMPC_U_Plan[5,5]+aMat_B[1,6]*aMPC_U_Plan[5,6]+aMat_B[1,7]*aMPC_U_Plan[5,7]+aMat_B[1,8]*aMPC_U_Plan[5,8];
aMPC_X_Pred[5,2] := aMat_A[2,1]*aMPC_X_Pred[4,1]+aMat_A[2,2]*aMPC_X_Pred[4,2]+aMat_A[2,3]*aMPC_X_Pred[4,3]+aMat_A[2,4]*aMPC_X_Pred[4,4]+aMat_A[2,5]*aMPC_X_Pred[4,5]+aMat_A[2,6]*aMPC_X_Pred[4,6]+aMat_A[2,7]*aMPC_X_Pred[4,7]+aMat_A[2,8]*aMPC_X_Pred[4,8] + aMat_B[2,1]*aMPC_U_Plan[5,1]+aMat_B[2,2]*aMPC_U_Plan[5,2]+aMat_B[2,3]*aMPC_U_Plan[5,3]+aMat_B[2,4]*aMPC_U_Plan[5,4]+aMat_B[2,5]*aMPC_U_Plan[5,5]+aMat_B[2,6]*aMPC_U_Plan[5,6]+aMat_B[2,7]*aMPC_U_Plan[5,7]+aMat_B[2,8]*aMPC_U_Plan[5,8];
aMPC_X_Pred[5,3] := aMat_A[3,1]*aMPC_X_Pred[4,1]+aMat_A[3,2]*aMPC_X_Pred[4,2]+aMat_A[3,3]*aMPC_X_Pred[4,3]+aMat_A[3,4]*aMPC_X_Pred[4,4]+aMat_A[3,5]*aMPC_X_Pred[4,5]+aMat_A[3,6]*aMPC_X_Pred[4,6]+aMat_A[3,7]*aMPC_X_Pred[4,7]+aMat_A[3,8]*aMPC_X_Pred[4,8] + aMat_B[3,1]*aMPC_U_Plan[5,1]+aMat_B[3,2]*aMPC_U_Plan[5,2]+aMat_B[3,3]*aMPC_U_Plan[5,3]+aMat_B[3,4]*aMPC_U_Plan[5,4]+aMat_B[3,5]*aMPC_U_Plan[5,5]+aMat_B[3,6]*aMPC_U_Plan[5,6]+aMat_B[3,7]*aMPC_U_Plan[5,7]+aMat_B[3,8]*aMPC_U_Plan[5,8];
aMPC_X_Pred[5,4] := aMat_A[4,1]*aMPC_X_Pred[4,1]+aMat_A[4,2]*aMPC_X_Pred[4,2]+aMat_A[4,3]*aMPC_X_Pred[4,3]+aMat_A[4,4]*aMPC_X_Pred[4,4]+aMat_A[4,5]*aMPC_X_Pred[4,5]+aMat_A[4,6]*aMPC_X_Pred[4,6]+aMat_A[4,7]*aMPC_X_Pred[4,7]+aMat_A[4,8]*aMPC_X_Pred[4,8] + aMat_B[4,1]*aMPC_U_Plan[5,1]+aMat_B[4,2]*aMPC_U_Plan[5,2]+aMat_B[4,3]*aMPC_U_Plan[5,3]+aMat_B[4,4]*aMPC_U_Plan[5,4]+aMat_B[4,5]*aMPC_U_Plan[5,5]+aMat_B[4,6]*aMPC_U_Plan[5,6]+aMat_B[4,7]*aMPC_U_Plan[5,7]+aMat_B[4,8]*aMPC_U_Plan[5,8];
aMPC_X_Pred[5,5] := aMat_A[5,1]*aMPC_X_Pred[4,1]+aMat_A[5,2]*aMPC_X_Pred[4,2]+aMat_A[5,3]*aMPC_X_Pred[4,3]+aMat_A[5,4]*aMPC_X_Pred[4,4]+aMat_A[5,5]*aMPC_X_Pred[4,5]+aMat_A[5,6]*aMPC_X_Pred[4,6]+aMat_A[5,7]*aMPC_X_Pred[4,7]+aMat_A[5,8]*aMPC_X_Pred[4,8] + aMat_B[5,1]*aMPC_U_Plan[5,1]+aMat_B[5,2]*aMPC_U_Plan[5,2]+aMat_B[5,3]*aMPC_U_Plan[5,3]+aMat_B[5,4]*aMPC_U_Plan[5,4]+aMat_B[5,5]*aMPC_U_Plan[5,5]+aMat_B[5,6]*aMPC_U_Plan[5,6]+aMat_B[5,7]*aMPC_U_Plan[5,7]+aMat_B[5,8]*aMPC_U_Plan[5,8];
aMPC_X_Pred[5,6] := aMat_A[6,1]*aMPC_X_Pred[4,1]+aMat_A[6,2]*aMPC_X_Pred[4,2]+aMat_A[6,3]*aMPC_X_Pred[4,3]+aMat_A[6,4]*aMPC_X_Pred[4,4]+aMat_A[6,5]*aMPC_X_Pred[4,5]+aMat_A[6,6]*aMPC_X_Pred[4,6]+aMat_A[6,7]*aMPC_X_Pred[4,7]+aMat_A[6,8]*aMPC_X_Pred[4,8] + aMat_B[6,1]*aMPC_U_Plan[5,1]+aMat_B[6,2]*aMPC_U_Plan[5,2]+aMat_B[6,3]*aMPC_U_Plan[5,3]+aMat_B[6,4]*aMPC_U_Plan[5,4]+aMat_B[6,5]*aMPC_U_Plan[5,5]+aMat_B[6,6]*aMPC_U_Plan[5,6]+aMat_B[6,7]*aMPC_U_Plan[5,7]+aMat_B[6,8]*aMPC_U_Plan[5,8];
aMPC_X_Pred[5,7] := aMat_A[7,1]*aMPC_X_Pred[4,1]+aMat_A[7,2]*aMPC_X_Pred[4,2]+aMat_A[7,3]*aMPC_X_Pred[4,3]+aMat_A[7,4]*aMPC_X_Pred[4,4]+aMat_A[7,5]*aMPC_X_Pred[4,5]+aMat_A[7,6]*aMPC_X_Pred[4,6]+aMat_A[7,7]*aMPC_X_Pred[4,7]+aMat_A[7,8]*aMPC_X_Pred[4,8] + aMat_B[7,1]*aMPC_U_Plan[5,1]+aMat_B[7,2]*aMPC_U_Plan[5,2]+aMat_B[7,3]*aMPC_U_Plan[5,3]+aMat_B[7,4]*aMPC_U_Plan[5,4]+aMat_B[7,5]*aMPC_U_Plan[5,5]+aMat_B[7,6]*aMPC_U_Plan[5,6]+aMat_B[7,7]*aMPC_U_Plan[5,7]+aMat_B[7,8]*aMPC_U_Plan[5,8];
aMPC_X_Pred[5,8] := aMat_A[8,1]*aMPC_X_Pred[4,1]+aMat_A[8,2]*aMPC_X_Pred[4,2]+aMat_A[8,3]*aMPC_X_Pred[4,3]+aMat_A[8,4]*aMPC_X_Pred[4,4]+aMat_A[8,5]*aMPC_X_Pred[4,5]+aMat_A[8,6]*aMPC_X_Pred[4,6]+aMat_A[8,7]*aMPC_X_Pred[4,7]+aMat_A[8,8]*aMPC_X_Pred[4,8] + aMat_B[8,1]*aMPC_U_Plan[5,1]+aMat_B[8,2]*aMPC_U_Plan[5,2]+aMat_B[8,3]*aMPC_U_Plan[5,3]+aMat_B[8,4]*aMPC_U_Plan[5,4]+aMat_B[8,5]*aMPC_U_Plan[5,5]+aMat_B[8,6]*aMPC_U_Plan[5,6]+aMat_B[8,7]*aMPC_U_Plan[5,7]+aMat_B[8,8]*aMPC_U_Plan[5,8];
aMPC_Y_Pred[5,1] := aMat_C[1,1]*aMPC_X_Pred[5,1] + aMat_D[1,1]*aMPC_U_Plan[5,1];
aMPC_Y_Pred[5,2] := aMat_C[2,2]*aMPC_X_Pred[5,2] + aMat_D[2,2]*aMPC_U_Plan[5,2];
aMPC_Y_Pred[5,3] := aMat_C[3,3]*aMPC_X_Pred[5,3] + aMat_D[3,3]*aMPC_U_Plan[5,3];
aMPC_Y_Pred[5,4] := aMat_C[4,4]*aMPC_X_Pred[5,4] + aMat_D[4,4]*aMPC_U_Plan[5,4];
aMPC_Y_Pred[5,5] := aMat_C[5,5]*aMPC_X_Pred[5,5] + aMat_D[5,5]*aMPC_U_Plan[5,5];
aMPC_Y_Pred[5,6] := aMat_C[6,6]*aMPC_X_Pred[5,6] + aMat_D[6,6]*aMPC_U_Plan[5,6];
aMPC_Y_Pred[5,7] := aMat_C[7,7]*aMPC_X_Pred[5,7] + aMat_D[7,7]*aMPC_U_Plan[5,7];
aMPC_Y_Pred[5,8] := aMat_C[8,8]*aMPC_X_Pred[5,8] + aMat_D[8,8]*aMPC_U_Plan[5,8];
(* Horizon Step k=6: State Propagation X[6] = A*X[5] + B*U[6] and Output Y[6] = C*X[6] + D*U[6] [Nm] *)
aMPC_X_Pred[6,1] := aMat_A[1,1]*aMPC_X_Pred[5,1]+aMat_A[1,2]*aMPC_X_Pred[5,2]+aMat_A[1,3]*aMPC_X_Pred[5,3]+aMat_A[1,4]*aMPC_X_Pred[5,4]+aMat_A[1,5]*aMPC_X_Pred[5,5]+aMat_A[1,6]*aMPC_X_Pred[5,6]+aMat_A[1,7]*aMPC_X_Pred[5,7]+aMat_A[1,8]*aMPC_X_Pred[5,8] + aMat_B[1,1]*aMPC_U_Plan[6,1]+aMat_B[1,2]*aMPC_U_Plan[6,2]+aMat_B[1,3]*aMPC_U_Plan[6,3]+aMat_B[1,4]*aMPC_U_Plan[6,4]+aMat_B[1,5]*aMPC_U_Plan[6,5]+aMat_B[1,6]*aMPC_U_Plan[6,6]+aMat_B[1,7]*aMPC_U_Plan[6,7]+aMat_B[1,8]*aMPC_U_Plan[6,8];
aMPC_X_Pred[6,2] := aMat_A[2,1]*aMPC_X_Pred[5,1]+aMat_A[2,2]*aMPC_X_Pred[5,2]+aMat_A[2,3]*aMPC_X_Pred[5,3]+aMat_A[2,4]*aMPC_X_Pred[5,4]+aMat_A[2,5]*aMPC_X_Pred[5,5]+aMat_A[2,6]*aMPC_X_Pred[5,6]+aMat_A[2,7]*aMPC_X_Pred[5,7]+aMat_A[2,8]*aMPC_X_Pred[5,8] + aMat_B[2,1]*aMPC_U_Plan[6,1]+aMat_B[2,2]*aMPC_U_Plan[6,2]+aMat_B[2,3]*aMPC_U_Plan[6,3]+aMat_B[2,4]*aMPC_U_Plan[6,4]+aMat_B[2,5]*aMPC_U_Plan[6,5]+aMat_B[2,6]*aMPC_U_Plan[6,6]+aMat_B[2,7]*aMPC_U_Plan[6,7]+aMat_B[2,8]*aMPC_U_Plan[6,8];
aMPC_X_Pred[6,3] := aMat_A[3,1]*aMPC_X_Pred[5,1]+aMat_A[3,2]*aMPC_X_Pred[5,2]+aMat_A[3,3]*aMPC_X_Pred[5,3]+aMat_A[3,4]*aMPC_X_Pred[5,4]+aMat_A[3,5]*aMPC_X_Pred[5,5]+aMat_A[3,6]*aMPC_X_Pred[5,6]+aMat_A[3,7]*aMPC_X_Pred[5,7]+aMat_A[3,8]*aMPC_X_Pred[5,8] + aMat_B[3,1]*aMPC_U_Plan[6,1]+aMat_B[3,2]*aMPC_U_Plan[6,2]+aMat_B[3,3]*aMPC_U_Plan[6,3]+aMat_B[3,4]*aMPC_U_Plan[6,4]+aMat_B[3,5]*aMPC_U_Plan[6,5]+aMat_B[3,6]*aMPC_U_Plan[6,6]+aMat_B[3,7]*aMPC_U_Plan[6,7]+aMat_B[3,8]*aMPC_U_Plan[6,8];
aMPC_X_Pred[6,4] := aMat_A[4,1]*aMPC_X_Pred[5,1]+aMat_A[4,2]*aMPC_X_Pred[5,2]+aMat_A[4,3]*aMPC_X_Pred[5,3]+aMat_A[4,4]*aMPC_X_Pred[5,4]+aMat_A[4,5]*aMPC_X_Pred[5,5]+aMat_A[4,6]*aMPC_X_Pred[5,6]+aMat_A[4,7]*aMPC_X_Pred[5,7]+aMat_A[4,8]*aMPC_X_Pred[5,8] + aMat_B[4,1]*aMPC_U_Plan[6,1]+aMat_B[4,2]*aMPC_U_Plan[6,2]+aMat_B[4,3]*aMPC_U_Plan[6,3]+aMat_B[4,4]*aMPC_U_Plan[6,4]+aMat_B[4,5]*aMPC_U_Plan[6,5]+aMat_B[4,6]*aMPC_U_Plan[6,6]+aMat_B[4,7]*aMPC_U_Plan[6,7]+aMat_B[4,8]*aMPC_U_Plan[6,8];
aMPC_X_Pred[6,5] := aMat_A[5,1]*aMPC_X_Pred[5,1]+aMat_A[5,2]*aMPC_X_Pred[5,2]+aMat_A[5,3]*aMPC_X_Pred[5,3]+aMat_A[5,4]*aMPC_X_Pred[5,4]+aMat_A[5,5]*aMPC_X_Pred[5,5]+aMat_A[5,6]*aMPC_X_Pred[5,6]+aMat_A[5,7]*aMPC_X_Pred[5,7]+aMat_A[5,8]*aMPC_X_Pred[5,8] + aMat_B[5,1]*aMPC_U_Plan[6,1]+aMat_B[5,2]*aMPC_U_Plan[6,2]+aMat_B[5,3]*aMPC_U_Plan[6,3]+aMat_B[5,4]*aMPC_U_Plan[6,4]+aMat_B[5,5]*aMPC_U_Plan[6,5]+aMat_B[5,6]*aMPC_U_Plan[6,6]+aMat_B[5,7]*aMPC_U_Plan[6,7]+aMat_B[5,8]*aMPC_U_Plan[6,8];
aMPC_X_Pred[6,6] := aMat_A[6,1]*aMPC_X_Pred[5,1]+aMat_A[6,2]*aMPC_X_Pred[5,2]+aMat_A[6,3]*aMPC_X_Pred[5,3]+aMat_A[6,4]*aMPC_X_Pred[5,4]+aMat_A[6,5]*aMPC_X_Pred[5,5]+aMat_A[6,6]*aMPC_X_Pred[5,6]+aMat_A[6,7]*aMPC_X_Pred[5,7]+aMat_A[6,8]*aMPC_X_Pred[5,8] + aMat_B[6,1]*aMPC_U_Plan[6,1]+aMat_B[6,2]*aMPC_U_Plan[6,2]+aMat_B[6,3]*aMPC_U_Plan[6,3]+aMat_B[6,4]*aMPC_U_Plan[6,4]+aMat_B[6,5]*aMPC_U_Plan[6,5]+aMat_B[6,6]*aMPC_U_Plan[6,6]+aMat_B[6,7]*aMPC_U_Plan[6,7]+aMat_B[6,8]*aMPC_U_Plan[6,8];
aMPC_X_Pred[6,7] := aMat_A[7,1]*aMPC_X_Pred[5,1]+aMat_A[7,2]*aMPC_X_Pred[5,2]+aMat_A[7,3]*aMPC_X_Pred[5,3]+aMat_A[7,4]*aMPC_X_Pred[5,4]+aMat_A[7,5]*aMPC_X_Pred[5,5]+aMat_A[7,6]*aMPC_X_Pred[5,6]+aMat_A[7,7]*aMPC_X_Pred[5,7]+aMat_A[7,8]*aMPC_X_Pred[5,8] + aMat_B[7,1]*aMPC_U_Plan[6,1]+aMat_B[7,2]*aMPC_U_Plan[6,2]+aMat_B[7,3]*aMPC_U_Plan[6,3]+aMat_B[7,4]*aMPC_U_Plan[6,4]+aMat_B[7,5]*aMPC_U_Plan[6,5]+aMat_B[7,6]*aMPC_U_Plan[6,6]+aMat_B[7,7]*aMPC_U_Plan[6,7]+aMat_B[7,8]*aMPC_U_Plan[6,8];
aMPC_X_Pred[6,8] := aMat_A[8,1]*aMPC_X_Pred[5,1]+aMat_A[8,2]*aMPC_X_Pred[5,2]+aMat_A[8,3]*aMPC_X_Pred[5,3]+aMat_A[8,4]*aMPC_X_Pred[5,4]+aMat_A[8,5]*aMPC_X_Pred[5,5]+aMat_A[8,6]*aMPC_X_Pred[5,6]+aMat_A[8,7]*aMPC_X_Pred[5,7]+aMat_A[8,8]*aMPC_X_Pred[5,8] + aMat_B[8,1]*aMPC_U_Plan[6,1]+aMat_B[8,2]*aMPC_U_Plan[6,2]+aMat_B[8,3]*aMPC_U_Plan[6,3]+aMat_B[8,4]*aMPC_U_Plan[6,4]+aMat_B[8,5]*aMPC_U_Plan[6,5]+aMat_B[8,6]*aMPC_U_Plan[6,6]+aMat_B[8,7]*aMPC_U_Plan[6,7]+aMat_B[8,8]*aMPC_U_Plan[6,8];
aMPC_Y_Pred[6,1] := aMat_C[1,1]*aMPC_X_Pred[6,1] + aMat_D[1,1]*aMPC_U_Plan[6,1];
aMPC_Y_Pred[6,2] := aMat_C[2,2]*aMPC_X_Pred[6,2] + aMat_D[2,2]*aMPC_U_Plan[6,2];
aMPC_Y_Pred[6,3] := aMat_C[3,3]*aMPC_X_Pred[6,3] + aMat_D[3,3]*aMPC_U_Plan[6,3];
aMPC_Y_Pred[6,4] := aMat_C[4,4]*aMPC_X_Pred[6,4] + aMat_D[4,4]*aMPC_U_Plan[6,4];
aMPC_Y_Pred[6,5] := aMat_C[5,5]*aMPC_X_Pred[6,5] + aMat_D[5,5]*aMPC_U_Plan[6,5];
aMPC_Y_Pred[6,6] := aMat_C[6,6]*aMPC_X_Pred[6,6] + aMat_D[6,6]*aMPC_U_Plan[6,6];
aMPC_Y_Pred[6,7] := aMat_C[7,7]*aMPC_X_Pred[6,7] + aMat_D[7,7]*aMPC_U_Plan[6,7];
aMPC_Y_Pred[6,8] := aMat_C[8,8]*aMPC_X_Pred[6,8] + aMat_D[8,8]*aMPC_U_Plan[6,8];
(* Horizon Step k=7: State Propagation X[7] = A*X[6] + B*U[7] and Output Y[7] = C*X[7] + D*U[7] [Nm] *)
aMPC_X_Pred[7,1] := aMat_A[1,1]*aMPC_X_Pred[6,1]+aMat_A[1,2]*aMPC_X_Pred[6,2]+aMat_A[1,3]*aMPC_X_Pred[6,3]+aMat_A[1,4]*aMPC_X_Pred[6,4]+aMat_A[1,5]*aMPC_X_Pred[6,5]+aMat_A[1,6]*aMPC_X_Pred[6,6]+aMat_A[1,7]*aMPC_X_Pred[6,7]+aMat_A[1,8]*aMPC_X_Pred[6,8] + aMat_B[1,1]*aMPC_U_Plan[7,1]+aMat_B[1,2]*aMPC_U_Plan[7,2]+aMat_B[1,3]*aMPC_U_Plan[7,3]+aMat_B[1,4]*aMPC_U_Plan[7,4]+aMat_B[1,5]*aMPC_U_Plan[7,5]+aMat_B[1,6]*aMPC_U_Plan[7,6]+aMat_B[1,7]*aMPC_U_Plan[7,7]+aMat_B[1,8]*aMPC_U_Plan[7,8];
aMPC_X_Pred[7,2] := aMat_A[2,1]*aMPC_X_Pred[6,1]+aMat_A[2,2]*aMPC_X_Pred[6,2]+aMat_A[2,3]*aMPC_X_Pred[6,3]+aMat_A[2,4]*aMPC_X_Pred[6,4]+aMat_A[2,5]*aMPC_X_Pred[6,5]+aMat_A[2,6]*aMPC_X_Pred[6,6]+aMat_A[2,7]*aMPC_X_Pred[6,7]+aMat_A[2,8]*aMPC_X_Pred[6,8] + aMat_B[2,1]*aMPC_U_Plan[7,1]+aMat_B[2,2]*aMPC_U_Plan[7,2]+aMat_B[2,3]*aMPC_U_Plan[7,3]+aMat_B[2,4]*aMPC_U_Plan[7,4]+aMat_B[2,5]*aMPC_U_Plan[7,5]+aMat_B[2,6]*aMPC_U_Plan[7,6]+aMat_B[2,7]*aMPC_U_Plan[7,7]+aMat_B[2,8]*aMPC_U_Plan[7,8];
aMPC_X_Pred[7,3] := aMat_A[3,1]*aMPC_X_Pred[6,1]+aMat_A[3,2]*aMPC_X_Pred[6,2]+aMat_A[3,3]*aMPC_X_Pred[6,3]+aMat_A[3,4]*aMPC_X_Pred[6,4]+aMat_A[3,5]*aMPC_X_Pred[6,5]+aMat_A[3,6]*aMPC_X_Pred[6,6]+aMat_A[3,7]*aMPC_X_Pred[6,7]+aMat_A[3,8]*aMPC_X_Pred[6,8] + aMat_B[3,1]*aMPC_U_Plan[7,1]+aMat_B[3,2]*aMPC_U_Plan[7,2]+aMat_B[3,3]*aMPC_U_Plan[7,3]+aMat_B[3,4]*aMPC_U_Plan[7,4]+aMat_B[3,5]*aMPC_U_Plan[7,5]+aMat_B[3,6]*aMPC_U_Plan[7,6]+aMat_B[3,7]*aMPC_U_Plan[7,7]+aMat_B[3,8]*aMPC_U_Plan[7,8];
aMPC_X_Pred[7,4] := aMat_A[4,1]*aMPC_X_Pred[6,1]+aMat_A[4,2]*aMPC_X_Pred[6,2]+aMat_A[4,3]*aMPC_X_Pred[6,3]+aMat_A[4,4]*aMPC_X_Pred[6,4]+aMat_A[4,5]*aMPC_X_Pred[6,5]+aMat_A[4,6]*aMPC_X_Pred[6,6]+aMat_A[4,7]*aMPC_X_Pred[6,7]+aMat_A[4,8]*aMPC_X_Pred[6,8] + aMat_B[4,1]*aMPC_U_Plan[7,1]+aMat_B[4,2]*aMPC_U_Plan[7,2]+aMat_B[4,3]*aMPC_U_Plan[7,3]+aMat_B[4,4]*aMPC_U_Plan[7,4]+aMat_B[4,5]*aMPC_U_Plan[7,5]+aMat_B[4,6]*aMPC_U_Plan[7,6]+aMat_B[4,7]*aMPC_U_Plan[7,7]+aMat_B[4,8]*aMPC_U_Plan[7,8];
aMPC_X_Pred[7,5] := aMat_A[5,1]*aMPC_X_Pred[6,1]+aMat_A[5,2]*aMPC_X_Pred[6,2]+aMat_A[5,3]*aMPC_X_Pred[6,3]+aMat_A[5,4]*aMPC_X_Pred[6,4]+aMat_A[5,5]*aMPC_X_Pred[6,5]+aMat_A[5,6]*aMPC_X_Pred[6,6]+aMat_A[5,7]*aMPC_X_Pred[6,7]+aMat_A[5,8]*aMPC_X_Pred[6,8] + aMat_B[5,1]*aMPC_U_Plan[7,1]+aMat_B[5,2]*aMPC_U_Plan[7,2]+aMat_B[5,3]*aMPC_U_Plan[7,3]+aMat_B[5,4]*aMPC_U_Plan[7,4]+aMat_B[5,5]*aMPC_U_Plan[7,5]+aMat_B[5,6]*aMPC_U_Plan[7,6]+aMat_B[5,7]*aMPC_U_Plan[7,7]+aMat_B[5,8]*aMPC_U_Plan[7,8];
aMPC_X_Pred[7,6] := aMat_A[6,1]*aMPC_X_Pred[6,1]+aMat_A[6,2]*aMPC_X_Pred[6,2]+aMat_A[6,3]*aMPC_X_Pred[6,3]+aMat_A[6,4]*aMPC_X_Pred[6,4]+aMat_A[6,5]*aMPC_X_Pred[6,5]+aMat_A[6,6]*aMPC_X_Pred[6,6]+aMat_A[6,7]*aMPC_X_Pred[6,7]+aMat_A[6,8]*aMPC_X_Pred[6,8] + aMat_B[6,1]*aMPC_U_Plan[7,1]+aMat_B[6,2]*aMPC_U_Plan[7,2]+aMat_B[6,3]*aMPC_U_Plan[7,3]+aMat_B[6,4]*aMPC_U_Plan[7,4]+aMat_B[6,5]*aMPC_U_Plan[7,5]+aMat_B[6,6]*aMPC_U_Plan[7,6]+aMat_B[6,7]*aMPC_U_Plan[7,7]+aMat_B[6,8]*aMPC_U_Plan[7,8];
aMPC_X_Pred[7,7] := aMat_A[7,1]*aMPC_X_Pred[6,1]+aMat_A[7,2]*aMPC_X_Pred[6,2]+aMat_A[7,3]*aMPC_X_Pred[6,3]+aMat_A[7,4]*aMPC_X_Pred[6,4]+aMat_A[7,5]*aMPC_X_Pred[6,5]+aMat_A[7,6]*aMPC_X_Pred[6,6]+aMat_A[7,7]*aMPC_X_Pred[6,7]+aMat_A[7,8]*aMPC_X_Pred[6,8] + aMat_B[7,1]*aMPC_U_Plan[7,1]+aMat_B[7,2]*aMPC_U_Plan[7,2]+aMat_B[7,3]*aMPC_U_Plan[7,3]+aMat_B[7,4]*aMPC_U_Plan[7,4]+aMat_B[7,5]*aMPC_U_Plan[7,5]+aMat_B[7,6]*aMPC_U_Plan[7,6]+aMat_B[7,7]*aMPC_U_Plan[7,7]+aMat_B[7,8]*aMPC_U_Plan[7,8];
aMPC_X_Pred[7,8] := aMat_A[8,1]*aMPC_X_Pred[6,1]+aMat_A[8,2]*aMPC_X_Pred[6,2]+aMat_A[8,3]*aMPC_X_Pred[6,3]+aMat_A[8,4]*aMPC_X_Pred[6,4]+aMat_A[8,5]*aMPC_X_Pred[6,5]+aMat_A[8,6]*aMPC_X_Pred[6,6]+aMat_A[8,7]*aMPC_X_Pred[6,7]+aMat_A[8,8]*aMPC_X_Pred[6,8] + aMat_B[8,1]*aMPC_U_Plan[7,1]+aMat_B[8,2]*aMPC_U_Plan[7,2]+aMat_B[8,3]*aMPC_U_Plan[7,3]+aMat_B[8,4]*aMPC_U_Plan[7,4]+aMat_B[8,5]*aMPC_U_Plan[7,5]+aMat_B[8,6]*aMPC_U_Plan[7,6]+aMat_B[8,7]*aMPC_U_Plan[7,7]+aMat_B[8,8]*aMPC_U_Plan[7,8];
aMPC_Y_Pred[7,1] := aMat_C[1,1]*aMPC_X_Pred[7,1] + aMat_D[1,1]*aMPC_U_Plan[7,1];
aMPC_Y_Pred[7,2] := aMat_C[2,2]*aMPC_X_Pred[7,2] + aMat_D[2,2]*aMPC_U_Plan[7,2];
aMPC_Y_Pred[7,3] := aMat_C[3,3]*aMPC_X_Pred[7,3] + aMat_D[3,3]*aMPC_U_Plan[7,3];
aMPC_Y_Pred[7,4] := aMat_C[4,4]*aMPC_X_Pred[7,4] + aMat_D[4,4]*aMPC_U_Plan[7,4];
aMPC_Y_Pred[7,5] := aMat_C[5,5]*aMPC_X_Pred[7,5] + aMat_D[5,5]*aMPC_U_Plan[7,5];
aMPC_Y_Pred[7,6] := aMat_C[6,6]*aMPC_X_Pred[7,6] + aMat_D[6,6]*aMPC_U_Plan[7,6];
aMPC_Y_Pred[7,7] := aMat_C[7,7]*aMPC_X_Pred[7,7] + aMat_D[7,7]*aMPC_U_Plan[7,7];
aMPC_Y_Pred[7,8] := aMat_C[8,8]*aMPC_X_Pred[7,8] + aMat_D[8,8]*aMPC_U_Plan[7,8];
(* Horizon Step k=8: State Propagation X[8] = A*X[7] + B*U[8] and Output Y[8] = C*X[8] + D*U[8] [Nm] *)
aMPC_X_Pred[8,1] := aMat_A[1,1]*aMPC_X_Pred[7,1]+aMat_A[1,2]*aMPC_X_Pred[7,2]+aMat_A[1,3]*aMPC_X_Pred[7,3]+aMat_A[1,4]*aMPC_X_Pred[7,4]+aMat_A[1,5]*aMPC_X_Pred[7,5]+aMat_A[1,6]*aMPC_X_Pred[7,6]+aMat_A[1,7]*aMPC_X_Pred[7,7]+aMat_A[1,8]*aMPC_X_Pred[7,8] + aMat_B[1,1]*aMPC_U_Plan[8,1]+aMat_B[1,2]*aMPC_U_Plan[8,2]+aMat_B[1,3]*aMPC_U_Plan[8,3]+aMat_B[1,4]*aMPC_U_Plan[8,4]+aMat_B[1,5]*aMPC_U_Plan[8,5]+aMat_B[1,6]*aMPC_U_Plan[8,6]+aMat_B[1,7]*aMPC_U_Plan[8,7]+aMat_B[1,8]*aMPC_U_Plan[8,8];
aMPC_X_Pred[8,2] := aMat_A[2,1]*aMPC_X_Pred[7,1]+aMat_A[2,2]*aMPC_X_Pred[7,2]+aMat_A[2,3]*aMPC_X_Pred[7,3]+aMat_A[2,4]*aMPC_X_Pred[7,4]+aMat_A[2,5]*aMPC_X_Pred[7,5]+aMat_A[2,6]*aMPC_X_Pred[7,6]+aMat_A[2,7]*aMPC_X_Pred[7,7]+aMat_A[2,8]*aMPC_X_Pred[7,8] + aMat_B[2,1]*aMPC_U_Plan[8,1]+aMat_B[2,2]*aMPC_U_Plan[8,2]+aMat_B[2,3]*aMPC_U_Plan[8,3]+aMat_B[2,4]*aMPC_U_Plan[8,4]+aMat_B[2,5]*aMPC_U_Plan[8,5]+aMat_B[2,6]*aMPC_U_Plan[8,6]+aMat_B[2,7]*aMPC_U_Plan[8,7]+aMat_B[2,8]*aMPC_U_Plan[8,8];
aMPC_X_Pred[8,3] := aMat_A[3,1]*aMPC_X_Pred[7,1]+aMat_A[3,2]*aMPC_X_Pred[7,2]+aMat_A[3,3]*aMPC_X_Pred[7,3]+aMat_A[3,4]*aMPC_X_Pred[7,4]+aMat_A[3,5]*aMPC_X_Pred[7,5]+aMat_A[3,6]*aMPC_X_Pred[7,6]+aMat_A[3,7]*aMPC_X_Pred[7,7]+aMat_A[3,8]*aMPC_X_Pred[7,8] + aMat_B[3,1]*aMPC_U_Plan[8,1]+aMat_B[3,2]*aMPC_U_Plan[8,2]+aMat_B[3,3]*aMPC_U_Plan[8,3]+aMat_B[3,4]*aMPC_U_Plan[8,4]+aMat_B[3,5]*aMPC_U_Plan[8,5]+aMat_B[3,6]*aMPC_U_Plan[8,6]+aMat_B[3,7]*aMPC_U_Plan[8,7]+aMat_B[3,8]*aMPC_U_Plan[8,8];
aMPC_X_Pred[8,4] := aMat_A[4,1]*aMPC_X_Pred[7,1]+aMat_A[4,2]*aMPC_X_Pred[7,2]+aMat_A[4,3]*aMPC_X_Pred[7,3]+aMat_A[4,4]*aMPC_X_Pred[7,4]+aMat_A[4,5]*aMPC_X_Pred[7,5]+aMat_A[4,6]*aMPC_X_Pred[7,6]+aMat_A[4,7]*aMPC_X_Pred[7,7]+aMat_A[4,8]*aMPC_X_Pred[7,8] + aMat_B[4,1]*aMPC_U_Plan[8,1]+aMat_B[4,2]*aMPC_U_Plan[8,2]+aMat_B[4,3]*aMPC_U_Plan[8,3]+aMat_B[4,4]*aMPC_U_Plan[8,4]+aMat_B[4,5]*aMPC_U_Plan[8,5]+aMat_B[4,6]*aMPC_U_Plan[8,6]+aMat_B[4,7]*aMPC_U_Plan[8,7]+aMat_B[4,8]*aMPC_U_Plan[8,8];
aMPC_X_Pred[8,5] := aMat_A[5,1]*aMPC_X_Pred[7,1]+aMat_A[5,2]*aMPC_X_Pred[7,2]+aMat_A[5,3]*aMPC_X_Pred[7,3]+aMat_A[5,4]*aMPC_X_Pred[7,4]+aMat_A[5,5]*aMPC_X_Pred[7,5]+aMat_A[5,6]*aMPC_X_Pred[7,6]+aMat_A[5,7]*aMPC_X_Pred[7,7]+aMat_A[5,8]*aMPC_X_Pred[7,8] + aMat_B[5,1]*aMPC_U_Plan[8,1]+aMat_B[5,2]*aMPC_U_Plan[8,2]+aMat_B[5,3]*aMPC_U_Plan[8,3]+aMat_B[5,4]*aMPC_U_Plan[8,4]+aMat_B[5,5]*aMPC_U_Plan[8,5]+aMat_B[5,6]*aMPC_U_Plan[8,6]+aMat_B[5,7]*aMPC_U_Plan[8,7]+aMat_B[5,8]*aMPC_U_Plan[8,8];
aMPC_X_Pred[8,6] := aMat_A[6,1]*aMPC_X_Pred[7,1]+aMat_A[6,2]*aMPC_X_Pred[7,2]+aMat_A[6,3]*aMPC_X_Pred[7,3]+aMat_A[6,4]*aMPC_X_Pred[7,4]+aMat_A[6,5]*aMPC_X_Pred[7,5]+aMat_A[6,6]*aMPC_X_Pred[7,6]+aMat_A[6,7]*aMPC_X_Pred[7,7]+aMat_A[6,8]*aMPC_X_Pred[7,8] + aMat_B[6,1]*aMPC_U_Plan[8,1]+aMat_B[6,2]*aMPC_U_Plan[8,2]+aMat_B[6,3]*aMPC_U_Plan[8,3]+aMat_B[6,4]*aMPC_U_Plan[8,4]+aMat_B[6,5]*aMPC_U_Plan[8,5]+aMat_B[6,6]*aMPC_U_Plan[8,6]+aMat_B[6,7]*aMPC_U_Plan[8,7]+aMat_B[6,8]*aMPC_U_Plan[8,8];
aMPC_X_Pred[8,7] := aMat_A[7,1]*aMPC_X_Pred[7,1]+aMat_A[7,2]*aMPC_X_Pred[7,2]+aMat_A[7,3]*aMPC_X_Pred[7,3]+aMat_A[7,4]*aMPC_X_Pred[7,4]+aMat_A[7,5]*aMPC_X_Pred[7,5]+aMat_A[7,6]*aMPC_X_Pred[7,6]+aMat_A[7,7]*aMPC_X_Pred[7,7]+aMat_A[7,8]*aMPC_X_Pred[7,8] + aMat_B[7,1]*aMPC_U_Plan[8,1]+aMat_B[7,2]*aMPC_U_Plan[8,2]+aMat_B[7,3]*aMPC_U_Plan[8,3]+aMat_B[7,4]*aMPC_U_Plan[8,4]+aMat_B[7,5]*aMPC_U_Plan[8,5]+aMat_B[7,6]*aMPC_U_Plan[8,6]+aMat_B[7,7]*aMPC_U_Plan[8,7]+aMat_B[7,8]*aMPC_U_Plan[8,8];
aMPC_X_Pred[8,8] := aMat_A[8,1]*aMPC_X_Pred[7,1]+aMat_A[8,2]*aMPC_X_Pred[7,2]+aMat_A[8,3]*aMPC_X_Pred[7,3]+aMat_A[8,4]*aMPC_X_Pred[7,4]+aMat_A[8,5]*aMPC_X_Pred[7,5]+aMat_A[8,6]*aMPC_X_Pred[7,6]+aMat_A[8,7]*aMPC_X_Pred[7,7]+aMat_A[8,8]*aMPC_X_Pred[7,8] + aMat_B[8,1]*aMPC_U_Plan[8,1]+aMat_B[8,2]*aMPC_U_Plan[8,2]+aMat_B[8,3]*aMPC_U_Plan[8,3]+aMat_B[8,4]*aMPC_U_Plan[8,4]+aMat_B[8,5]*aMPC_U_Plan[8,5]+aMat_B[8,6]*aMPC_U_Plan[8,6]+aMat_B[8,7]*aMPC_U_Plan[8,7]+aMat_B[8,8]*aMPC_U_Plan[8,8];
aMPC_Y_Pred[8,1] := aMat_C[1,1]*aMPC_X_Pred[8,1] + aMat_D[1,1]*aMPC_U_Plan[8,1];
aMPC_Y_Pred[8,2] := aMat_C[2,2]*aMPC_X_Pred[8,2] + aMat_D[2,2]*aMPC_U_Plan[8,2];
aMPC_Y_Pred[8,3] := aMat_C[3,3]*aMPC_X_Pred[8,3] + aMat_D[3,3]*aMPC_U_Plan[8,3];
aMPC_Y_Pred[8,4] := aMat_C[4,4]*aMPC_X_Pred[8,4] + aMat_D[4,4]*aMPC_U_Plan[8,4];
aMPC_Y_Pred[8,5] := aMat_C[5,5]*aMPC_X_Pred[8,5] + aMat_D[5,5]*aMPC_U_Plan[8,5];
aMPC_Y_Pred[8,6] := aMat_C[6,6]*aMPC_X_Pred[8,6] + aMat_D[6,6]*aMPC_U_Plan[8,6];
aMPC_Y_Pred[8,7] := aMat_C[7,7]*aMPC_X_Pred[8,7] + aMat_D[7,7]*aMPC_U_Plan[8,7];
aMPC_Y_Pred[8,8] := aMat_C[8,8]*aMPC_X_Pred[8,8] + aMat_D[8,8]*aMPC_U_Plan[8,8];

(* Terminal Co-State Adjoint Lambda[8, 1..8] = P * (Y_Pred[8] - Y_Ref[8]) *)
aMPC_Lambda[8,1] := aMat_MPC_P[1,1]*(aMPC_Y_Pred[8,1]-aMPC_Y_Ref[8,1])+aMat_MPC_P[1,2]*(aMPC_Y_Pred[8,2]-aMPC_Y_Ref[8,2])+aMat_MPC_P[1,3]*(aMPC_Y_Pred[8,3]-aMPC_Y_Ref[8,3])+aMat_MPC_P[1,4]*(aMPC_Y_Pred[8,4]-aMPC_Y_Ref[8,4])+aMat_MPC_P[1,5]*(aMPC_Y_Pred[8,5]-aMPC_Y_Ref[8,5])+aMat_MPC_P[1,6]*(aMPC_Y_Pred[8,6]-aMPC_Y_Ref[8,6])+aMat_MPC_P[1,7]*(aMPC_Y_Pred[8,7]-aMPC_Y_Ref[8,7])+aMat_MPC_P[1,8]*(aMPC_Y_Pred[8,8]-aMPC_Y_Ref[8,8]);
aMPC_Lambda[8,2] := aMat_MPC_P[2,1]*(aMPC_Y_Pred[8,1]-aMPC_Y_Ref[8,1])+aMat_MPC_P[2,2]*(aMPC_Y_Pred[8,2]-aMPC_Y_Ref[8,2])+aMat_MPC_P[2,3]*(aMPC_Y_Pred[8,3]-aMPC_Y_Ref[8,3])+aMat_MPC_P[2,4]*(aMPC_Y_Pred[8,4]-aMPC_Y_Ref[8,4])+aMat_MPC_P[2,5]*(aMPC_Y_Pred[8,5]-aMPC_Y_Ref[8,5])+aMat_MPC_P[2,6]*(aMPC_Y_Pred[8,6]-aMPC_Y_Ref[8,6])+aMat_MPC_P[2,7]*(aMPC_Y_Pred[8,7]-aMPC_Y_Ref[8,7])+aMat_MPC_P[2,8]*(aMPC_Y_Pred[8,8]-aMPC_Y_Ref[8,8]);
aMPC_Lambda[8,3] := aMat_MPC_P[3,1]*(aMPC_Y_Pred[8,1]-aMPC_Y_Ref[8,1])+aMat_MPC_P[3,2]*(aMPC_Y_Pred[8,2]-aMPC_Y_Ref[8,2])+aMat_MPC_P[3,3]*(aMPC_Y_Pred[8,3]-aMPC_Y_Ref[8,3])+aMat_MPC_P[3,4]*(aMPC_Y_Pred[8,4]-aMPC_Y_Ref[8,4])+aMat_MPC_P[3,5]*(aMPC_Y_Pred[8,5]-aMPC_Y_Ref[8,5])+aMat_MPC_P[3,6]*(aMPC_Y_Pred[8,6]-aMPC_Y_Ref[8,6])+aMat_MPC_P[3,7]*(aMPC_Y_Pred[8,7]-aMPC_Y_Ref[8,7])+aMat_MPC_P[3,8]*(aMPC_Y_Pred[8,8]-aMPC_Y_Ref[8,8]);
aMPC_Lambda[8,4] := aMat_MPC_P[4,1]*(aMPC_Y_Pred[8,1]-aMPC_Y_Ref[8,1])+aMat_MPC_P[4,2]*(aMPC_Y_Pred[8,2]-aMPC_Y_Ref[8,2])+aMat_MPC_P[4,3]*(aMPC_Y_Pred[8,3]-aMPC_Y_Ref[8,3])+aMat_MPC_P[4,4]*(aMPC_Y_Pred[8,4]-aMPC_Y_Ref[8,4])+aMat_MPC_P[4,5]*(aMPC_Y_Pred[8,5]-aMPC_Y_Ref[8,5])+aMat_MPC_P[4,6]*(aMPC_Y_Pred[8,6]-aMPC_Y_Ref[8,6])+aMat_MPC_P[4,7]*(aMPC_Y_Pred[8,7]-aMPC_Y_Ref[8,7])+aMat_MPC_P[4,8]*(aMPC_Y_Pred[8,8]-aMPC_Y_Ref[8,8]);
aMPC_Lambda[8,5] := aMat_MPC_P[5,1]*(aMPC_Y_Pred[8,1]-aMPC_Y_Ref[8,1])+aMat_MPC_P[5,2]*(aMPC_Y_Pred[8,2]-aMPC_Y_Ref[8,2])+aMat_MPC_P[5,3]*(aMPC_Y_Pred[8,3]-aMPC_Y_Ref[8,3])+aMat_MPC_P[5,4]*(aMPC_Y_Pred[8,4]-aMPC_Y_Ref[8,4])+aMat_MPC_P[5,5]*(aMPC_Y_Pred[8,5]-aMPC_Y_Ref[8,5])+aMat_MPC_P[5,6]*(aMPC_Y_Pred[8,6]-aMPC_Y_Ref[8,6])+aMat_MPC_P[5,7]*(aMPC_Y_Pred[8,7]-aMPC_Y_Ref[8,7])+aMat_MPC_P[5,8]*(aMPC_Y_Pred[8,8]-aMPC_Y_Ref[8,8]);
aMPC_Lambda[8,6] := aMat_MPC_P[6,1]*(aMPC_Y_Pred[8,1]-aMPC_Y_Ref[8,1])+aMat_MPC_P[6,2]*(aMPC_Y_Pred[8,2]-aMPC_Y_Ref[8,2])+aMat_MPC_P[6,3]*(aMPC_Y_Pred[8,3]-aMPC_Y_Ref[8,3])+aMat_MPC_P[6,4]*(aMPC_Y_Pred[8,4]-aMPC_Y_Ref[8,4])+aMat_MPC_P[6,5]*(aMPC_Y_Pred[8,5]-aMPC_Y_Ref[8,5])+aMat_MPC_P[6,6]*(aMPC_Y_Pred[8,6]-aMPC_Y_Ref[8,6])+aMat_MPC_P[6,7]*(aMPC_Y_Pred[8,7]-aMPC_Y_Ref[8,7])+aMat_MPC_P[6,8]*(aMPC_Y_Pred[8,8]-aMPC_Y_Ref[8,8]);
aMPC_Lambda[8,7] := aMat_MPC_P[7,1]*(aMPC_Y_Pred[8,1]-aMPC_Y_Ref[8,1])+aMat_MPC_P[7,2]*(aMPC_Y_Pred[8,2]-aMPC_Y_Ref[8,2])+aMat_MPC_P[7,3]*(aMPC_Y_Pred[8,3]-aMPC_Y_Ref[8,3])+aMat_MPC_P[7,4]*(aMPC_Y_Pred[8,4]-aMPC_Y_Ref[8,4])+aMat_MPC_P[7,5]*(aMPC_Y_Pred[8,5]-aMPC_Y_Ref[8,5])+aMat_MPC_P[7,6]*(aMPC_Y_Pred[8,6]-aMPC_Y_Ref[8,6])+aMat_MPC_P[7,7]*(aMPC_Y_Pred[8,7]-aMPC_Y_Ref[8,7])+aMat_MPC_P[7,8]*(aMPC_Y_Pred[8,8]-aMPC_Y_Ref[8,8]);
aMPC_Lambda[8,8] := aMat_MPC_P[8,1]*(aMPC_Y_Pred[8,1]-aMPC_Y_Ref[8,1])+aMat_MPC_P[8,2]*(aMPC_Y_Pred[8,2]-aMPC_Y_Ref[8,2])+aMat_MPC_P[8,3]*(aMPC_Y_Pred[8,3]-aMPC_Y_Ref[8,3])+aMat_MPC_P[8,4]*(aMPC_Y_Pred[8,4]-aMPC_Y_Ref[8,4])+aMat_MPC_P[8,5]*(aMPC_Y_Pred[8,5]-aMPC_Y_Ref[8,5])+aMat_MPC_P[8,6]*(aMPC_Y_Pred[8,6]-aMPC_Y_Ref[8,6])+aMat_MPC_P[8,7]*(aMPC_Y_Pred[8,7]-aMPC_Y_Ref[8,7])+aMat_MPC_P[8,8]*(aMPC_Y_Pred[8,8]-aMPC_Y_Ref[8,8]);

(* Backward Adjoint Sensitivity Propagation k = 7..1: Lambda[k] = Q*e[k] + A^T*Lambda[k+1] *)
aMPC_Lambda[7,1] := aMat_MPC_Q[1,1]*(aMPC_Y_Pred[7,1]-aMPC_Y_Ref[7,1])+aMat_MPC_Q[1,2]*(aMPC_Y_Pred[7,2]-aMPC_Y_Ref[7,2])+aMat_MPC_Q[1,3]*(aMPC_Y_Pred[7,3]-aMPC_Y_Ref[7,3])+aMat_MPC_Q[1,4]*(aMPC_Y_Pred[7,4]-aMPC_Y_Ref[7,4])+aMat_MPC_Q[1,5]*(aMPC_Y_Pred[7,5]-aMPC_Y_Ref[7,5])+aMat_MPC_Q[1,6]*(aMPC_Y_Pred[7,6]-aMPC_Y_Ref[7,6])+aMat_MPC_Q[1,7]*(aMPC_Y_Pred[7,7]-aMPC_Y_Ref[7,7])+aMat_MPC_Q[1,8]*(aMPC_Y_Pred[7,8]-aMPC_Y_Ref[7,8]) + aMat_A[1,1]*aMPC_Lambda[8,1]+aMat_A[2,1]*aMPC_Lambda[8,2]+aMat_A[3,1]*aMPC_Lambda[8,3]+aMat_A[4,1]*aMPC_Lambda[8,4]+aMat_A[5,1]*aMPC_Lambda[8,5]+aMat_A[6,1]*aMPC_Lambda[8,6]+aMat_A[7,1]*aMPC_Lambda[8,7]+aMat_A[8,1]*aMPC_Lambda[8,8];
aMPC_Lambda[7,2] := aMat_MPC_Q[2,1]*(aMPC_Y_Pred[7,1]-aMPC_Y_Ref[7,1])+aMat_MPC_Q[2,2]*(aMPC_Y_Pred[7,2]-aMPC_Y_Ref[7,2])+aMat_MPC_Q[2,3]*(aMPC_Y_Pred[7,3]-aMPC_Y_Ref[7,3])+aMat_MPC_Q[2,4]*(aMPC_Y_Pred[7,4]-aMPC_Y_Ref[7,4])+aMat_MPC_Q[2,5]*(aMPC_Y_Pred[7,5]-aMPC_Y_Ref[7,5])+aMat_MPC_Q[2,6]*(aMPC_Y_Pred[7,6]-aMPC_Y_Ref[7,6])+aMat_MPC_Q[2,7]*(aMPC_Y_Pred[7,7]-aMPC_Y_Ref[7,7])+aMat_MPC_Q[2,8]*(aMPC_Y_Pred[7,8]-aMPC_Y_Ref[7,8]) + aMat_A[1,2]*aMPC_Lambda[8,1]+aMat_A[2,2]*aMPC_Lambda[8,2]+aMat_A[3,2]*aMPC_Lambda[8,3]+aMat_A[4,2]*aMPC_Lambda[8,4]+aMat_A[5,2]*aMPC_Lambda[8,5]+aMat_A[6,2]*aMPC_Lambda[8,6]+aMat_A[7,2]*aMPC_Lambda[8,7]+aMat_A[8,2]*aMPC_Lambda[8,8];
aMPC_Lambda[7,3] := aMat_MPC_Q[3,1]*(aMPC_Y_Pred[7,1]-aMPC_Y_Ref[7,1])+aMat_MPC_Q[3,2]*(aMPC_Y_Pred[7,2]-aMPC_Y_Ref[7,2])+aMat_MPC_Q[3,3]*(aMPC_Y_Pred[7,3]-aMPC_Y_Ref[7,3])+aMat_MPC_Q[3,4]*(aMPC_Y_Pred[7,4]-aMPC_Y_Ref[7,4])+aMat_MPC_Q[3,5]*(aMPC_Y_Pred[7,5]-aMPC_Y_Ref[7,5])+aMat_MPC_Q[3,6]*(aMPC_Y_Pred[7,6]-aMPC_Y_Ref[7,6])+aMat_MPC_Q[3,7]*(aMPC_Y_Pred[7,7]-aMPC_Y_Ref[7,7])+aMat_MPC_Q[3,8]*(aMPC_Y_Pred[7,8]-aMPC_Y_Ref[7,8]) + aMat_A[1,3]*aMPC_Lambda[8,1]+aMat_A[2,3]*aMPC_Lambda[8,2]+aMat_A[3,3]*aMPC_Lambda[8,3]+aMat_A[4,3]*aMPC_Lambda[8,4]+aMat_A[5,3]*aMPC_Lambda[8,5]+aMat_A[6,3]*aMPC_Lambda[8,6]+aMat_A[7,3]*aMPC_Lambda[8,7]+aMat_A[8,3]*aMPC_Lambda[8,8];
aMPC_Lambda[7,4] := aMat_MPC_Q[4,1]*(aMPC_Y_Pred[7,1]-aMPC_Y_Ref[7,1])+aMat_MPC_Q[4,2]*(aMPC_Y_Pred[7,2]-aMPC_Y_Ref[7,2])+aMat_MPC_Q[4,3]*(aMPC_Y_Pred[7,3]-aMPC_Y_Ref[7,3])+aMat_MPC_Q[4,4]*(aMPC_Y_Pred[7,4]-aMPC_Y_Ref[7,4])+aMat_MPC_Q[4,5]*(aMPC_Y_Pred[7,5]-aMPC_Y_Ref[7,5])+aMat_MPC_Q[4,6]*(aMPC_Y_Pred[7,6]-aMPC_Y_Ref[7,6])+aMat_MPC_Q[4,7]*(aMPC_Y_Pred[7,7]-aMPC_Y_Ref[7,7])+aMat_MPC_Q[4,8]*(aMPC_Y_Pred[7,8]-aMPC_Y_Ref[7,8]) + aMat_A[1,4]*aMPC_Lambda[8,1]+aMat_A[2,4]*aMPC_Lambda[8,2]+aMat_A[3,4]*aMPC_Lambda[8,3]+aMat_A[4,4]*aMPC_Lambda[8,4]+aMat_A[5,4]*aMPC_Lambda[8,5]+aMat_A[6,4]*aMPC_Lambda[8,6]+aMat_A[7,4]*aMPC_Lambda[8,7]+aMat_A[8,4]*aMPC_Lambda[8,8];
aMPC_Lambda[7,5] := aMat_MPC_Q[5,1]*(aMPC_Y_Pred[7,1]-aMPC_Y_Ref[7,1])+aMat_MPC_Q[5,2]*(aMPC_Y_Pred[7,2]-aMPC_Y_Ref[7,2])+aMat_MPC_Q[5,3]*(aMPC_Y_Pred[7,3]-aMPC_Y_Ref[7,3])+aMat_MPC_Q[5,4]*(aMPC_Y_Pred[7,4]-aMPC_Y_Ref[7,4])+aMat_MPC_Q[5,5]*(aMPC_Y_Pred[7,5]-aMPC_Y_Ref[7,5])+aMat_MPC_Q[5,6]*(aMPC_Y_Pred[7,6]-aMPC_Y_Ref[7,6])+aMat_MPC_Q[5,7]*(aMPC_Y_Pred[7,7]-aMPC_Y_Ref[7,7])+aMat_MPC_Q[5,8]*(aMPC_Y_Pred[7,8]-aMPC_Y_Ref[7,8]) + aMat_A[1,5]*aMPC_Lambda[8,1]+aMat_A[2,5]*aMPC_Lambda[8,2]+aMat_A[3,5]*aMPC_Lambda[8,3]+aMat_A[4,5]*aMPC_Lambda[8,4]+aMat_A[5,5]*aMPC_Lambda[8,5]+aMat_A[6,5]*aMPC_Lambda[8,6]+aMat_A[7,5]*aMPC_Lambda[8,7]+aMat_A[8,5]*aMPC_Lambda[8,8];
aMPC_Lambda[7,6] := aMat_MPC_Q[6,1]*(aMPC_Y_Pred[7,1]-aMPC_Y_Ref[7,1])+aMat_MPC_Q[6,2]*(aMPC_Y_Pred[7,2]-aMPC_Y_Ref[7,2])+aMat_MPC_Q[6,3]*(aMPC_Y_Pred[7,3]-aMPC_Y_Ref[7,3])+aMat_MPC_Q[6,4]*(aMPC_Y_Pred[7,4]-aMPC_Y_Ref[7,4])+aMat_MPC_Q[6,5]*(aMPC_Y_Pred[7,5]-aMPC_Y_Ref[7,5])+aMat_MPC_Q[6,6]*(aMPC_Y_Pred[7,6]-aMPC_Y_Ref[7,6])+aMat_MPC_Q[6,7]*(aMPC_Y_Pred[7,7]-aMPC_Y_Ref[7,7])+aMat_MPC_Q[6,8]*(aMPC_Y_Pred[7,8]-aMPC_Y_Ref[7,8]) + aMat_A[1,6]*aMPC_Lambda[8,1]+aMat_A[2,6]*aMPC_Lambda[8,2]+aMat_A[3,6]*aMPC_Lambda[8,3]+aMat_A[4,6]*aMPC_Lambda[8,4]+aMat_A[5,6]*aMPC_Lambda[8,5]+aMat_A[6,6]*aMPC_Lambda[8,6]+aMat_A[7,6]*aMPC_Lambda[8,7]+aMat_A[8,6]*aMPC_Lambda[8,8];
aMPC_Lambda[7,7] := aMat_MPC_Q[7,1]*(aMPC_Y_Pred[7,1]-aMPC_Y_Ref[7,1])+aMat_MPC_Q[7,2]*(aMPC_Y_Pred[7,2]-aMPC_Y_Ref[7,2])+aMat_MPC_Q[7,3]*(aMPC_Y_Pred[7,3]-aMPC_Y_Ref[7,3])+aMat_MPC_Q[7,4]*(aMPC_Y_Pred[7,4]-aMPC_Y_Ref[7,4])+aMat_MPC_Q[7,5]*(aMPC_Y_Pred[7,5]-aMPC_Y_Ref[7,5])+aMat_MPC_Q[7,6]*(aMPC_Y_Pred[7,6]-aMPC_Y_Ref[7,6])+aMat_MPC_Q[7,7]*(aMPC_Y_Pred[7,7]-aMPC_Y_Ref[7,7])+aMat_MPC_Q[7,8]*(aMPC_Y_Pred[7,8]-aMPC_Y_Ref[7,8]) + aMat_A[1,7]*aMPC_Lambda[8,1]+aMat_A[2,7]*aMPC_Lambda[8,2]+aMat_A[3,7]*aMPC_Lambda[8,3]+aMat_A[4,7]*aMPC_Lambda[8,4]+aMat_A[5,7]*aMPC_Lambda[8,5]+aMat_A[6,7]*aMPC_Lambda[8,6]+aMat_A[7,7]*aMPC_Lambda[8,7]+aMat_A[8,7]*aMPC_Lambda[8,8];
aMPC_Lambda[7,8] := aMat_MPC_Q[8,1]*(aMPC_Y_Pred[7,1]-aMPC_Y_Ref[7,1])+aMat_MPC_Q[8,2]*(aMPC_Y_Pred[7,2]-aMPC_Y_Ref[7,2])+aMat_MPC_Q[8,3]*(aMPC_Y_Pred[7,3]-aMPC_Y_Ref[7,3])+aMat_MPC_Q[8,4]*(aMPC_Y_Pred[7,4]-aMPC_Y_Ref[7,4])+aMat_MPC_Q[8,5]*(aMPC_Y_Pred[7,5]-aMPC_Y_Ref[7,5])+aMat_MPC_Q[8,6]*(aMPC_Y_Pred[7,6]-aMPC_Y_Ref[7,6])+aMat_MPC_Q[8,7]*(aMPC_Y_Pred[7,7]-aMPC_Y_Ref[7,7])+aMat_MPC_Q[8,8]*(aMPC_Y_Pred[7,8]-aMPC_Y_Ref[7,8]) + aMat_A[1,8]*aMPC_Lambda[8,1]+aMat_A[2,8]*aMPC_Lambda[8,2]+aMat_A[3,8]*aMPC_Lambda[8,3]+aMat_A[4,8]*aMPC_Lambda[8,4]+aMat_A[5,8]*aMPC_Lambda[8,5]+aMat_A[6,8]*aMPC_Lambda[8,6]+aMat_A[7,8]*aMPC_Lambda[8,7]+aMat_A[8,8]*aMPC_Lambda[8,8];
aMPC_Lambda[6,1] := aMat_MPC_Q[1,1]*(aMPC_Y_Pred[6,1]-aMPC_Y_Ref[6,1])+aMat_MPC_Q[1,2]*(aMPC_Y_Pred[6,2]-aMPC_Y_Ref[6,2])+aMat_MPC_Q[1,3]*(aMPC_Y_Pred[6,3]-aMPC_Y_Ref[6,3])+aMat_MPC_Q[1,4]*(aMPC_Y_Pred[6,4]-aMPC_Y_Ref[6,4])+aMat_MPC_Q[1,5]*(aMPC_Y_Pred[6,5]-aMPC_Y_Ref[6,5])+aMat_MPC_Q[1,6]*(aMPC_Y_Pred[6,6]-aMPC_Y_Ref[6,6])+aMat_MPC_Q[1,7]*(aMPC_Y_Pred[6,7]-aMPC_Y_Ref[6,7])+aMat_MPC_Q[1,8]*(aMPC_Y_Pred[6,8]-aMPC_Y_Ref[6,8]) + aMat_A[1,1]*aMPC_Lambda[7,1]+aMat_A[2,1]*aMPC_Lambda[7,2]+aMat_A[3,1]*aMPC_Lambda[7,3]+aMat_A[4,1]*aMPC_Lambda[7,4]+aMat_A[5,1]*aMPC_Lambda[7,5]+aMat_A[6,1]*aMPC_Lambda[7,6]+aMat_A[7,1]*aMPC_Lambda[7,7]+aMat_A[8,1]*aMPC_Lambda[7,8];
aMPC_Lambda[6,2] := aMat_MPC_Q[2,1]*(aMPC_Y_Pred[6,1]-aMPC_Y_Ref[6,1])+aMat_MPC_Q[2,2]*(aMPC_Y_Pred[6,2]-aMPC_Y_Ref[6,2])+aMat_MPC_Q[2,3]*(aMPC_Y_Pred[6,3]-aMPC_Y_Ref[6,3])+aMat_MPC_Q[2,4]*(aMPC_Y_Pred[6,4]-aMPC_Y_Ref[6,4])+aMat_MPC_Q[2,5]*(aMPC_Y_Pred[6,5]-aMPC_Y_Ref[6,5])+aMat_MPC_Q[2,6]*(aMPC_Y_Pred[6,6]-aMPC_Y_Ref[6,6])+aMat_MPC_Q[2,7]*(aMPC_Y_Pred[6,7]-aMPC_Y_Ref[6,7])+aMat_MPC_Q[2,8]*(aMPC_Y_Pred[6,8]-aMPC_Y_Ref[6,8]) + aMat_A[1,2]*aMPC_Lambda[7,1]+aMat_A[2,2]*aMPC_Lambda[7,2]+aMat_A[3,2]*aMPC_Lambda[7,3]+aMat_A[4,2]*aMPC_Lambda[7,4]+aMat_A[5,2]*aMPC_Lambda[7,5]+aMat_A[6,2]*aMPC_Lambda[7,6]+aMat_A[7,2]*aMPC_Lambda[7,7]+aMat_A[8,2]*aMPC_Lambda[7,8];
aMPC_Lambda[6,3] := aMat_MPC_Q[3,1]*(aMPC_Y_Pred[6,1]-aMPC_Y_Ref[6,1])+aMat_MPC_Q[3,2]*(aMPC_Y_Pred[6,2]-aMPC_Y_Ref[6,2])+aMat_MPC_Q[3,3]*(aMPC_Y_Pred[6,3]-aMPC_Y_Ref[6,3])+aMat_MPC_Q[3,4]*(aMPC_Y_Pred[6,4]-aMPC_Y_Ref[6,4])+aMat_MPC_Q[3,5]*(aMPC_Y_Pred[6,5]-aMPC_Y_Ref[6,5])+aMat_MPC_Q[3,6]*(aMPC_Y_Pred[6,6]-aMPC_Y_Ref[6,6])+aMat_MPC_Q[3,7]*(aMPC_Y_Pred[6,7]-aMPC_Y_Ref[6,7])+aMat_MPC_Q[3,8]*(aMPC_Y_Pred[6,8]-aMPC_Y_Ref[6,8]) + aMat_A[1,3]*aMPC_Lambda[7,1]+aMat_A[2,3]*aMPC_Lambda[7,2]+aMat_A[3,3]*aMPC_Lambda[7,3]+aMat_A[4,3]*aMPC_Lambda[7,4]+aMat_A[5,3]*aMPC_Lambda[7,5]+aMat_A[6,3]*aMPC_Lambda[7,6]+aMat_A[7,3]*aMPC_Lambda[7,7]+aMat_A[8,3]*aMPC_Lambda[7,8];
aMPC_Lambda[6,4] := aMat_MPC_Q[4,1]*(aMPC_Y_Pred[6,1]-aMPC_Y_Ref[6,1])+aMat_MPC_Q[4,2]*(aMPC_Y_Pred[6,2]-aMPC_Y_Ref[6,2])+aMat_MPC_Q[4,3]*(aMPC_Y_Pred[6,3]-aMPC_Y_Ref[6,3])+aMat_MPC_Q[4,4]*(aMPC_Y_Pred[6,4]-aMPC_Y_Ref[6,4])+aMat_MPC_Q[4,5]*(aMPC_Y_Pred[6,5]-aMPC_Y_Ref[6,5])+aMat_MPC_Q[4,6]*(aMPC_Y_Pred[6,6]-aMPC_Y_Ref[6,6])+aMat_MPC_Q[4,7]*(aMPC_Y_Pred[6,7]-aMPC_Y_Ref[6,7])+aMat_MPC_Q[4,8]*(aMPC_Y_Pred[6,8]-aMPC_Y_Ref[6,8]) + aMat_A[1,4]*aMPC_Lambda[7,1]+aMat_A[2,4]*aMPC_Lambda[7,2]+aMat_A[3,4]*aMPC_Lambda[7,3]+aMat_A[4,4]*aMPC_Lambda[7,4]+aMat_A[5,4]*aMPC_Lambda[7,5]+aMat_A[6,4]*aMPC_Lambda[7,6]+aMat_A[7,4]*aMPC_Lambda[7,7]+aMat_A[8,4]*aMPC_Lambda[7,8];
aMPC_Lambda[6,5] := aMat_MPC_Q[5,1]*(aMPC_Y_Pred[6,1]-aMPC_Y_Ref[6,1])+aMat_MPC_Q[5,2]*(aMPC_Y_Pred[6,2]-aMPC_Y_Ref[6,2])+aMat_MPC_Q[5,3]*(aMPC_Y_Pred[6,3]-aMPC_Y_Ref[6,3])+aMat_MPC_Q[5,4]*(aMPC_Y_Pred[6,4]-aMPC_Y_Ref[6,4])+aMat_MPC_Q[5,5]*(aMPC_Y_Pred[6,5]-aMPC_Y_Ref[6,5])+aMat_MPC_Q[5,6]*(aMPC_Y_Pred[6,6]-aMPC_Y_Ref[6,6])+aMat_MPC_Q[5,7]*(aMPC_Y_Pred[6,7]-aMPC_Y_Ref[6,7])+aMat_MPC_Q[5,8]*(aMPC_Y_Pred[6,8]-aMPC_Y_Ref[6,8]) + aMat_A[1,5]*aMPC_Lambda[7,1]+aMat_A[2,5]*aMPC_Lambda[7,2]+aMat_A[3,5]*aMPC_Lambda[7,3]+aMat_A[4,5]*aMPC_Lambda[7,4]+aMat_A[5,5]*aMPC_Lambda[7,5]+aMat_A[6,5]*aMPC_Lambda[7,6]+aMat_A[7,5]*aMPC_Lambda[7,7]+aMat_A[8,5]*aMPC_Lambda[7,8];
aMPC_Lambda[6,6] := aMat_MPC_Q[6,1]*(aMPC_Y_Pred[6,1]-aMPC_Y_Ref[6,1])+aMat_MPC_Q[6,2]*(aMPC_Y_Pred[6,2]-aMPC_Y_Ref[6,2])+aMat_MPC_Q[6,3]*(aMPC_Y_Pred[6,3]-aMPC_Y_Ref[6,3])+aMat_MPC_Q[6,4]*(aMPC_Y_Pred[6,4]-aMPC_Y_Ref[6,4])+aMat_MPC_Q[6,5]*(aMPC_Y_Pred[6,5]-aMPC_Y_Ref[6,5])+aMat_MPC_Q[6,6]*(aMPC_Y_Pred[6,6]-aMPC_Y_Ref[6,6])+aMat_MPC_Q[6,7]*(aMPC_Y_Pred[6,7]-aMPC_Y_Ref[6,7])+aMat_MPC_Q[6,8]*(aMPC_Y_Pred[6,8]-aMPC_Y_Ref[6,8]) + aMat_A[1,6]*aMPC_Lambda[7,1]+aMat_A[2,6]*aMPC_Lambda[7,2]+aMat_A[3,6]*aMPC_Lambda[7,3]+aMat_A[4,6]*aMPC_Lambda[7,4]+aMat_A[5,6]*aMPC_Lambda[7,5]+aMat_A[6,6]*aMPC_Lambda[7,6]+aMat_A[7,6]*aMPC_Lambda[7,7]+aMat_A[8,6]*aMPC_Lambda[7,8];
aMPC_Lambda[6,7] := aMat_MPC_Q[7,1]*(aMPC_Y_Pred[6,1]-aMPC_Y_Ref[6,1])+aMat_MPC_Q[7,2]*(aMPC_Y_Pred[6,2]-aMPC_Y_Ref[6,2])+aMat_MPC_Q[7,3]*(aMPC_Y_Pred[6,3]-aMPC_Y_Ref[6,3])+aMat_MPC_Q[7,4]*(aMPC_Y_Pred[6,4]-aMPC_Y_Ref[6,4])+aMat_MPC_Q[7,5]*(aMPC_Y_Pred[6,5]-aMPC_Y_Ref[6,5])+aMat_MPC_Q[7,6]*(aMPC_Y_Pred[6,6]-aMPC_Y_Ref[6,6])+aMat_MPC_Q[7,7]*(aMPC_Y_Pred[6,7]-aMPC_Y_Ref[6,7])+aMat_MPC_Q[7,8]*(aMPC_Y_Pred[6,8]-aMPC_Y_Ref[6,8]) + aMat_A[1,7]*aMPC_Lambda[7,1]+aMat_A[2,7]*aMPC_Lambda[7,2]+aMat_A[3,7]*aMPC_Lambda[7,3]+aMat_A[4,7]*aMPC_Lambda[7,4]+aMat_A[5,7]*aMPC_Lambda[7,5]+aMat_A[6,7]*aMPC_Lambda[7,6]+aMat_A[7,7]*aMPC_Lambda[7,7]+aMat_A[8,7]*aMPC_Lambda[7,8];
aMPC_Lambda[6,8] := aMat_MPC_Q[8,1]*(aMPC_Y_Pred[6,1]-aMPC_Y_Ref[6,1])+aMat_MPC_Q[8,2]*(aMPC_Y_Pred[6,2]-aMPC_Y_Ref[6,2])+aMat_MPC_Q[8,3]*(aMPC_Y_Pred[6,3]-aMPC_Y_Ref[6,3])+aMat_MPC_Q[8,4]*(aMPC_Y_Pred[6,4]-aMPC_Y_Ref[6,4])+aMat_MPC_Q[8,5]*(aMPC_Y_Pred[6,5]-aMPC_Y_Ref[6,5])+aMat_MPC_Q[8,6]*(aMPC_Y_Pred[6,6]-aMPC_Y_Ref[6,6])+aMat_MPC_Q[8,7]*(aMPC_Y_Pred[6,7]-aMPC_Y_Ref[6,7])+aMat_MPC_Q[8,8]*(aMPC_Y_Pred[6,8]-aMPC_Y_Ref[6,8]) + aMat_A[1,8]*aMPC_Lambda[7,1]+aMat_A[2,8]*aMPC_Lambda[7,2]+aMat_A[3,8]*aMPC_Lambda[7,3]+aMat_A[4,8]*aMPC_Lambda[7,4]+aMat_A[5,8]*aMPC_Lambda[7,5]+aMat_A[6,8]*aMPC_Lambda[7,6]+aMat_A[7,8]*aMPC_Lambda[7,7]+aMat_A[8,8]*aMPC_Lambda[7,8];
aMPC_Lambda[5,1] := aMat_MPC_Q[1,1]*(aMPC_Y_Pred[5,1]-aMPC_Y_Ref[5,1])+aMat_MPC_Q[1,2]*(aMPC_Y_Pred[5,2]-aMPC_Y_Ref[5,2])+aMat_MPC_Q[1,3]*(aMPC_Y_Pred[5,3]-aMPC_Y_Ref[5,3])+aMat_MPC_Q[1,4]*(aMPC_Y_Pred[5,4]-aMPC_Y_Ref[5,4])+aMat_MPC_Q[1,5]*(aMPC_Y_Pred[5,5]-aMPC_Y_Ref[5,5])+aMat_MPC_Q[1,6]*(aMPC_Y_Pred[5,6]-aMPC_Y_Ref[5,6])+aMat_MPC_Q[1,7]*(aMPC_Y_Pred[5,7]-aMPC_Y_Ref[5,7])+aMat_MPC_Q[1,8]*(aMPC_Y_Pred[5,8]-aMPC_Y_Ref[5,8]) + aMat_A[1,1]*aMPC_Lambda[6,1]+aMat_A[2,1]*aMPC_Lambda[6,2]+aMat_A[3,1]*aMPC_Lambda[6,3]+aMat_A[4,1]*aMPC_Lambda[6,4]+aMat_A[5,1]*aMPC_Lambda[6,5]+aMat_A[6,1]*aMPC_Lambda[6,6]+aMat_A[7,1]*aMPC_Lambda[6,7]+aMat_A[8,1]*aMPC_Lambda[6,8];
aMPC_Lambda[5,2] := aMat_MPC_Q[2,1]*(aMPC_Y_Pred[5,1]-aMPC_Y_Ref[5,1])+aMat_MPC_Q[2,2]*(aMPC_Y_Pred[5,2]-aMPC_Y_Ref[5,2])+aMat_MPC_Q[2,3]*(aMPC_Y_Pred[5,3]-aMPC_Y_Ref[5,3])+aMat_MPC_Q[2,4]*(aMPC_Y_Pred[5,4]-aMPC_Y_Ref[5,4])+aMat_MPC_Q[2,5]*(aMPC_Y_Pred[5,5]-aMPC_Y_Ref[5,5])+aMat_MPC_Q[2,6]*(aMPC_Y_Pred[5,6]-aMPC_Y_Ref[5,6])+aMat_MPC_Q[2,7]*(aMPC_Y_Pred[5,7]-aMPC_Y_Ref[5,7])+aMat_MPC_Q[2,8]*(aMPC_Y_Pred[5,8]-aMPC_Y_Ref[5,8]) + aMat_A[1,2]*aMPC_Lambda[6,1]+aMat_A[2,2]*aMPC_Lambda[6,2]+aMat_A[3,2]*aMPC_Lambda[6,3]+aMat_A[4,2]*aMPC_Lambda[6,4]+aMat_A[5,2]*aMPC_Lambda[6,5]+aMat_A[6,2]*aMPC_Lambda[6,6]+aMat_A[7,2]*aMPC_Lambda[6,7]+aMat_A[8,2]*aMPC_Lambda[6,8];
aMPC_Lambda[5,3] := aMat_MPC_Q[3,1]*(aMPC_Y_Pred[5,1]-aMPC_Y_Ref[5,1])+aMat_MPC_Q[3,2]*(aMPC_Y_Pred[5,2]-aMPC_Y_Ref[5,2])+aMat_MPC_Q[3,3]*(aMPC_Y_Pred[5,3]-aMPC_Y_Ref[5,3])+aMat_MPC_Q[3,4]*(aMPC_Y_Pred[5,4]-aMPC_Y_Ref[5,4])+aMat_MPC_Q[3,5]*(aMPC_Y_Pred[5,5]-aMPC_Y_Ref[5,5])+aMat_MPC_Q[3,6]*(aMPC_Y_Pred[5,6]-aMPC_Y_Ref[5,6])+aMat_MPC_Q[3,7]*(aMPC_Y_Pred[5,7]-aMPC_Y_Ref[5,7])+aMat_MPC_Q[3,8]*(aMPC_Y_Pred[5,8]-aMPC_Y_Ref[5,8]) + aMat_A[1,3]*aMPC_Lambda[6,1]+aMat_A[2,3]*aMPC_Lambda[6,2]+aMat_A[3,3]*aMPC_Lambda[6,3]+aMat_A[4,3]*aMPC_Lambda[6,4]+aMat_A[5,3]*aMPC_Lambda[6,5]+aMat_A[6,3]*aMPC_Lambda[6,6]+aMat_A[7,3]*aMPC_Lambda[6,7]+aMat_A[8,3]*aMPC_Lambda[6,8];
aMPC_Lambda[5,4] := aMat_MPC_Q[4,1]*(aMPC_Y_Pred[5,1]-aMPC_Y_Ref[5,1])+aMat_MPC_Q[4,2]*(aMPC_Y_Pred[5,2]-aMPC_Y_Ref[5,2])+aMat_MPC_Q[4,3]*(aMPC_Y_Pred[5,3]-aMPC_Y_Ref[5,3])+aMat_MPC_Q[4,4]*(aMPC_Y_Pred[5,4]-aMPC_Y_Ref[5,4])+aMat_MPC_Q[4,5]*(aMPC_Y_Pred[5,5]-aMPC_Y_Ref[5,5])+aMat_MPC_Q[4,6]*(aMPC_Y_Pred[5,6]-aMPC_Y_Ref[5,6])+aMat_MPC_Q[4,7]*(aMPC_Y_Pred[5,7]-aMPC_Y_Ref[5,7])+aMat_MPC_Q[4,8]*(aMPC_Y_Pred[5,8]-aMPC_Y_Ref[5,8]) + aMat_A[1,4]*aMPC_Lambda[6,1]+aMat_A[2,4]*aMPC_Lambda[6,2]+aMat_A[3,4]*aMPC_Lambda[6,3]+aMat_A[4,4]*aMPC_Lambda[6,4]+aMat_A[5,4]*aMPC_Lambda[6,5]+aMat_A[6,4]*aMPC_Lambda[6,6]+aMat_A[7,4]*aMPC_Lambda[6,7]+aMat_A[8,4]*aMPC_Lambda[6,8];
aMPC_Lambda[5,5] := aMat_MPC_Q[5,1]*(aMPC_Y_Pred[5,1]-aMPC_Y_Ref[5,1])+aMat_MPC_Q[5,2]*(aMPC_Y_Pred[5,2]-aMPC_Y_Ref[5,2])+aMat_MPC_Q[5,3]*(aMPC_Y_Pred[5,3]-aMPC_Y_Ref[5,3])+aMat_MPC_Q[5,4]*(aMPC_Y_Pred[5,4]-aMPC_Y_Ref[5,4])+aMat_MPC_Q[5,5]*(aMPC_Y_Pred[5,5]-aMPC_Y_Ref[5,5])+aMat_MPC_Q[5,6]*(aMPC_Y_Pred[5,6]-aMPC_Y_Ref[5,6])+aMat_MPC_Q[5,7]*(aMPC_Y_Pred[5,7]-aMPC_Y_Ref[5,7])+aMat_MPC_Q[5,8]*(aMPC_Y_Pred[5,8]-aMPC_Y_Ref[5,8]) + aMat_A[1,5]*aMPC_Lambda[6,1]+aMat_A[2,5]*aMPC_Lambda[6,2]+aMat_A[3,5]*aMPC_Lambda[6,3]+aMat_A[4,5]*aMPC_Lambda[6,4]+aMat_A[5,5]*aMPC_Lambda[6,5]+aMat_A[6,5]*aMPC_Lambda[6,6]+aMat_A[7,5]*aMPC_Lambda[6,7]+aMat_A[8,5]*aMPC_Lambda[6,8];
aMPC_Lambda[5,6] := aMat_MPC_Q[6,1]*(aMPC_Y_Pred[5,1]-aMPC_Y_Ref[5,1])+aMat_MPC_Q[6,2]*(aMPC_Y_Pred[5,2]-aMPC_Y_Ref[5,2])+aMat_MPC_Q[6,3]*(aMPC_Y_Pred[5,3]-aMPC_Y_Ref[5,3])+aMat_MPC_Q[6,4]*(aMPC_Y_Pred[5,4]-aMPC_Y_Ref[5,4])+aMat_MPC_Q[6,5]*(aMPC_Y_Pred[5,5]-aMPC_Y_Ref[5,5])+aMat_MPC_Q[6,6]*(aMPC_Y_Pred[5,6]-aMPC_Y_Ref[5,6])+aMat_MPC_Q[6,7]*(aMPC_Y_Pred[5,7]-aMPC_Y_Ref[5,7])+aMat_MPC_Q[6,8]*(aMPC_Y_Pred[5,8]-aMPC_Y_Ref[5,8]) + aMat_A[1,6]*aMPC_Lambda[6,1]+aMat_A[2,6]*aMPC_Lambda[6,2]+aMat_A[3,6]*aMPC_Lambda[6,3]+aMat_A[4,6]*aMPC_Lambda[6,4]+aMat_A[5,6]*aMPC_Lambda[6,5]+aMat_A[6,6]*aMPC_Lambda[6,6]+aMat_A[7,6]*aMPC_Lambda[6,7]+aMat_A[8,6]*aMPC_Lambda[6,8];
aMPC_Lambda[5,7] := aMat_MPC_Q[7,1]*(aMPC_Y_Pred[5,1]-aMPC_Y_Ref[5,1])+aMat_MPC_Q[7,2]*(aMPC_Y_Pred[5,2]-aMPC_Y_Ref[5,2])+aMat_MPC_Q[7,3]*(aMPC_Y_Pred[5,3]-aMPC_Y_Ref[5,3])+aMat_MPC_Q[7,4]*(aMPC_Y_Pred[5,4]-aMPC_Y_Ref[5,4])+aMat_MPC_Q[7,5]*(aMPC_Y_Pred[5,5]-aMPC_Y_Ref[5,5])+aMat_MPC_Q[7,6]*(aMPC_Y_Pred[5,6]-aMPC_Y_Ref[5,6])+aMat_MPC_Q[7,7]*(aMPC_Y_Pred[5,7]-aMPC_Y_Ref[5,7])+aMat_MPC_Q[7,8]*(aMPC_Y_Pred[5,8]-aMPC_Y_Ref[5,8]) + aMat_A[1,7]*aMPC_Lambda[6,1]+aMat_A[2,7]*aMPC_Lambda[6,2]+aMat_A[3,7]*aMPC_Lambda[6,3]+aMat_A[4,7]*aMPC_Lambda[6,4]+aMat_A[5,7]*aMPC_Lambda[6,5]+aMat_A[6,7]*aMPC_Lambda[6,6]+aMat_A[7,7]*aMPC_Lambda[6,7]+aMat_A[8,7]*aMPC_Lambda[6,8];
aMPC_Lambda[5,8] := aMat_MPC_Q[8,1]*(aMPC_Y_Pred[5,1]-aMPC_Y_Ref[5,1])+aMat_MPC_Q[8,2]*(aMPC_Y_Pred[5,2]-aMPC_Y_Ref[5,2])+aMat_MPC_Q[8,3]*(aMPC_Y_Pred[5,3]-aMPC_Y_Ref[5,3])+aMat_MPC_Q[8,4]*(aMPC_Y_Pred[5,4]-aMPC_Y_Ref[5,4])+aMat_MPC_Q[8,5]*(aMPC_Y_Pred[5,5]-aMPC_Y_Ref[5,5])+aMat_MPC_Q[8,6]*(aMPC_Y_Pred[5,6]-aMPC_Y_Ref[5,6])+aMat_MPC_Q[8,7]*(aMPC_Y_Pred[5,7]-aMPC_Y_Ref[5,7])+aMat_MPC_Q[8,8]*(aMPC_Y_Pred[5,8]-aMPC_Y_Ref[5,8]) + aMat_A[1,8]*aMPC_Lambda[6,1]+aMat_A[2,8]*aMPC_Lambda[6,2]+aMat_A[3,8]*aMPC_Lambda[6,3]+aMat_A[4,8]*aMPC_Lambda[6,4]+aMat_A[5,8]*aMPC_Lambda[6,5]+aMat_A[6,8]*aMPC_Lambda[6,6]+aMat_A[7,8]*aMPC_Lambda[6,7]+aMat_A[8,8]*aMPC_Lambda[6,8];
aMPC_Lambda[4,1] := aMat_MPC_Q[1,1]*(aMPC_Y_Pred[4,1]-aMPC_Y_Ref[4,1])+aMat_MPC_Q[1,2]*(aMPC_Y_Pred[4,2]-aMPC_Y_Ref[4,2])+aMat_MPC_Q[1,3]*(aMPC_Y_Pred[4,3]-aMPC_Y_Ref[4,3])+aMat_MPC_Q[1,4]*(aMPC_Y_Pred[4,4]-aMPC_Y_Ref[4,4])+aMat_MPC_Q[1,5]*(aMPC_Y_Pred[4,5]-aMPC_Y_Ref[4,5])+aMat_MPC_Q[1,6]*(aMPC_Y_Pred[4,6]-aMPC_Y_Ref[4,6])+aMat_MPC_Q[1,7]*(aMPC_Y_Pred[4,7]-aMPC_Y_Ref[4,7])+aMat_MPC_Q[1,8]*(aMPC_Y_Pred[4,8]-aMPC_Y_Ref[4,8]) + aMat_A[1,1]*aMPC_Lambda[5,1]+aMat_A[2,1]*aMPC_Lambda[5,2]+aMat_A[3,1]*aMPC_Lambda[5,3]+aMat_A[4,1]*aMPC_Lambda[5,4]+aMat_A[5,1]*aMPC_Lambda[5,5]+aMat_A[6,1]*aMPC_Lambda[5,6]+aMat_A[7,1]*aMPC_Lambda[5,7]+aMat_A[8,1]*aMPC_Lambda[5,8];
aMPC_Lambda[4,2] := aMat_MPC_Q[2,1]*(aMPC_Y_Pred[4,1]-aMPC_Y_Ref[4,1])+aMat_MPC_Q[2,2]*(aMPC_Y_Pred[4,2]-aMPC_Y_Ref[4,2])+aMat_MPC_Q[2,3]*(aMPC_Y_Pred[4,3]-aMPC_Y_Ref[4,3])+aMat_MPC_Q[2,4]*(aMPC_Y_Pred[4,4]-aMPC_Y_Ref[4,4])+aMat_MPC_Q[2,5]*(aMPC_Y_Pred[4,5]-aMPC_Y_Ref[4,5])+aMat_MPC_Q[2,6]*(aMPC_Y_Pred[4,6]-aMPC_Y_Ref[4,6])+aMat_MPC_Q[2,7]*(aMPC_Y_Pred[4,7]-aMPC_Y_Ref[4,7])+aMat_MPC_Q[2,8]*(aMPC_Y_Pred[4,8]-aMPC_Y_Ref[4,8]) + aMat_A[1,2]*aMPC_Lambda[5,1]+aMat_A[2,2]*aMPC_Lambda[5,2]+aMat_A[3,2]*aMPC_Lambda[5,3]+aMat_A[4,2]*aMPC_Lambda[5,4]+aMat_A[5,2]*aMPC_Lambda[5,5]+aMat_A[6,2]*aMPC_Lambda[5,6]+aMat_A[7,2]*aMPC_Lambda[5,7]+aMat_A[8,2]*aMPC_Lambda[5,8];
aMPC_Lambda[4,3] := aMat_MPC_Q[3,1]*(aMPC_Y_Pred[4,1]-aMPC_Y_Ref[4,1])+aMat_MPC_Q[3,2]*(aMPC_Y_Pred[4,2]-aMPC_Y_Ref[4,2])+aMat_MPC_Q[3,3]*(aMPC_Y_Pred[4,3]-aMPC_Y_Ref[4,3])+aMat_MPC_Q[3,4]*(aMPC_Y_Pred[4,4]-aMPC_Y_Ref[4,4])+aMat_MPC_Q[3,5]*(aMPC_Y_Pred[4,5]-aMPC_Y_Ref[4,5])+aMat_MPC_Q[3,6]*(aMPC_Y_Pred[4,6]-aMPC_Y_Ref[4,6])+aMat_MPC_Q[3,7]*(aMPC_Y_Pred[4,7]-aMPC_Y_Ref[4,7])+aMat_MPC_Q[3,8]*(aMPC_Y_Pred[4,8]-aMPC_Y_Ref[4,8]) + aMat_A[1,3]*aMPC_Lambda[5,1]+aMat_A[2,3]*aMPC_Lambda[5,2]+aMat_A[3,3]*aMPC_Lambda[5,3]+aMat_A[4,3]*aMPC_Lambda[5,4]+aMat_A[5,3]*aMPC_Lambda[5,5]+aMat_A[6,3]*aMPC_Lambda[5,6]+aMat_A[7,3]*aMPC_Lambda[5,7]+aMat_A[8,3]*aMPC_Lambda[5,8];
aMPC_Lambda[4,4] := aMat_MPC_Q[4,1]*(aMPC_Y_Pred[4,1]-aMPC_Y_Ref[4,1])+aMat_MPC_Q[4,2]*(aMPC_Y_Pred[4,2]-aMPC_Y_Ref[4,2])+aMat_MPC_Q[4,3]*(aMPC_Y_Pred[4,3]-aMPC_Y_Ref[4,3])+aMat_MPC_Q[4,4]*(aMPC_Y_Pred[4,4]-aMPC_Y_Ref[4,4])+aMat_MPC_Q[4,5]*(aMPC_Y_Pred[4,5]-aMPC_Y_Ref[4,5])+aMat_MPC_Q[4,6]*(aMPC_Y_Pred[4,6]-aMPC_Y_Ref[4,6])+aMat_MPC_Q[4,7]*(aMPC_Y_Pred[4,7]-aMPC_Y_Ref[4,7])+aMat_MPC_Q[4,8]*(aMPC_Y_Pred[4,8]-aMPC_Y_Ref[4,8]) + aMat_A[1,4]*aMPC_Lambda[5,1]+aMat_A[2,4]*aMPC_Lambda[5,2]+aMat_A[3,4]*aMPC_Lambda[5,3]+aMat_A[4,4]*aMPC_Lambda[5,4]+aMat_A[5,4]*aMPC_Lambda[5,5]+aMat_A[6,4]*aMPC_Lambda[5,6]+aMat_A[7,4]*aMPC_Lambda[5,7]+aMat_A[8,4]*aMPC_Lambda[5,8];
aMPC_Lambda[4,5] := aMat_MPC_Q[5,1]*(aMPC_Y_Pred[4,1]-aMPC_Y_Ref[4,1])+aMat_MPC_Q[5,2]*(aMPC_Y_Pred[4,2]-aMPC_Y_Ref[4,2])+aMat_MPC_Q[5,3]*(aMPC_Y_Pred[4,3]-aMPC_Y_Ref[4,3])+aMat_MPC_Q[5,4]*(aMPC_Y_Pred[4,4]-aMPC_Y_Ref[4,4])+aMat_MPC_Q[5,5]*(aMPC_Y_Pred[4,5]-aMPC_Y_Ref[4,5])+aMat_MPC_Q[5,6]*(aMPC_Y_Pred[4,6]-aMPC_Y_Ref[4,6])+aMat_MPC_Q[5,7]*(aMPC_Y_Pred[4,7]-aMPC_Y_Ref[4,7])+aMat_MPC_Q[5,8]*(aMPC_Y_Pred[4,8]-aMPC_Y_Ref[4,8]) + aMat_A[1,5]*aMPC_Lambda[5,1]+aMat_A[2,5]*aMPC_Lambda[5,2]+aMat_A[3,5]*aMPC_Lambda[5,3]+aMat_A[4,5]*aMPC_Lambda[5,4]+aMat_A[5,5]*aMPC_Lambda[5,5]+aMat_A[6,5]*aMPC_Lambda[5,6]+aMat_A[7,5]*aMPC_Lambda[5,7]+aMat_A[8,5]*aMPC_Lambda[5,8];
aMPC_Lambda[4,6] := aMat_MPC_Q[6,1]*(aMPC_Y_Pred[4,1]-aMPC_Y_Ref[4,1])+aMat_MPC_Q[6,2]*(aMPC_Y_Pred[4,2]-aMPC_Y_Ref[4,2])+aMat_MPC_Q[6,3]*(aMPC_Y_Pred[4,3]-aMPC_Y_Ref[4,3])+aMat_MPC_Q[6,4]*(aMPC_Y_Pred[4,4]-aMPC_Y_Ref[4,4])+aMat_MPC_Q[6,5]*(aMPC_Y_Pred[4,5]-aMPC_Y_Ref[4,5])+aMat_MPC_Q[6,6]*(aMPC_Y_Pred[4,6]-aMPC_Y_Ref[4,6])+aMat_MPC_Q[6,7]*(aMPC_Y_Pred[4,7]-aMPC_Y_Ref[4,7])+aMat_MPC_Q[6,8]*(aMPC_Y_Pred[4,8]-aMPC_Y_Ref[4,8]) + aMat_A[1,6]*aMPC_Lambda[5,1]+aMat_A[2,6]*aMPC_Lambda[5,2]+aMat_A[3,6]*aMPC_Lambda[5,3]+aMat_A[4,6]*aMPC_Lambda[5,4]+aMat_A[5,6]*aMPC_Lambda[5,5]+aMat_A[6,6]*aMPC_Lambda[5,6]+aMat_A[7,6]*aMPC_Lambda[5,7]+aMat_A[8,6]*aMPC_Lambda[5,8];
aMPC_Lambda[4,7] := aMat_MPC_Q[7,1]*(aMPC_Y_Pred[4,1]-aMPC_Y_Ref[4,1])+aMat_MPC_Q[7,2]*(aMPC_Y_Pred[4,2]-aMPC_Y_Ref[4,2])+aMat_MPC_Q[7,3]*(aMPC_Y_Pred[4,3]-aMPC_Y_Ref[4,3])+aMat_MPC_Q[7,4]*(aMPC_Y_Pred[4,4]-aMPC_Y_Ref[4,4])+aMat_MPC_Q[7,5]*(aMPC_Y_Pred[4,5]-aMPC_Y_Ref[4,5])+aMat_MPC_Q[7,6]*(aMPC_Y_Pred[4,6]-aMPC_Y_Ref[4,6])+aMat_MPC_Q[7,7]*(aMPC_Y_Pred[4,7]-aMPC_Y_Ref[4,7])+aMat_MPC_Q[7,8]*(aMPC_Y_Pred[4,8]-aMPC_Y_Ref[4,8]) + aMat_A[1,7]*aMPC_Lambda[5,1]+aMat_A[2,7]*aMPC_Lambda[5,2]+aMat_A[3,7]*aMPC_Lambda[5,3]+aMat_A[4,7]*aMPC_Lambda[5,4]+aMat_A[5,7]*aMPC_Lambda[5,5]+aMat_A[6,7]*aMPC_Lambda[5,6]+aMat_A[7,7]*aMPC_Lambda[5,7]+aMat_A[8,7]*aMPC_Lambda[5,8];
aMPC_Lambda[4,8] := aMat_MPC_Q[8,1]*(aMPC_Y_Pred[4,1]-aMPC_Y_Ref[4,1])+aMat_MPC_Q[8,2]*(aMPC_Y_Pred[4,2]-aMPC_Y_Ref[4,2])+aMat_MPC_Q[8,3]*(aMPC_Y_Pred[4,3]-aMPC_Y_Ref[4,3])+aMat_MPC_Q[8,4]*(aMPC_Y_Pred[4,4]-aMPC_Y_Ref[4,4])+aMat_MPC_Q[8,5]*(aMPC_Y_Pred[4,5]-aMPC_Y_Ref[4,5])+aMat_MPC_Q[8,6]*(aMPC_Y_Pred[4,6]-aMPC_Y_Ref[4,6])+aMat_MPC_Q[8,7]*(aMPC_Y_Pred[4,7]-aMPC_Y_Ref[4,7])+aMat_MPC_Q[8,8]*(aMPC_Y_Pred[4,8]-aMPC_Y_Ref[4,8]) + aMat_A[1,8]*aMPC_Lambda[5,1]+aMat_A[2,8]*aMPC_Lambda[5,2]+aMat_A[3,8]*aMPC_Lambda[5,3]+aMat_A[4,8]*aMPC_Lambda[5,4]+aMat_A[5,8]*aMPC_Lambda[5,5]+aMat_A[6,8]*aMPC_Lambda[5,6]+aMat_A[7,8]*aMPC_Lambda[5,7]+aMat_A[8,8]*aMPC_Lambda[5,8];
aMPC_Lambda[3,1] := aMat_MPC_Q[1,1]*(aMPC_Y_Pred[3,1]-aMPC_Y_Ref[3,1])+aMat_MPC_Q[1,2]*(aMPC_Y_Pred[3,2]-aMPC_Y_Ref[3,2])+aMat_MPC_Q[1,3]*(aMPC_Y_Pred[3,3]-aMPC_Y_Ref[3,3])+aMat_MPC_Q[1,4]*(aMPC_Y_Pred[3,4]-aMPC_Y_Ref[3,4])+aMat_MPC_Q[1,5]*(aMPC_Y_Pred[3,5]-aMPC_Y_Ref[3,5])+aMat_MPC_Q[1,6]*(aMPC_Y_Pred[3,6]-aMPC_Y_Ref[3,6])+aMat_MPC_Q[1,7]*(aMPC_Y_Pred[3,7]-aMPC_Y_Ref[3,7])+aMat_MPC_Q[1,8]*(aMPC_Y_Pred[3,8]-aMPC_Y_Ref[3,8]) + aMat_A[1,1]*aMPC_Lambda[4,1]+aMat_A[2,1]*aMPC_Lambda[4,2]+aMat_A[3,1]*aMPC_Lambda[4,3]+aMat_A[4,1]*aMPC_Lambda[4,4]+aMat_A[5,1]*aMPC_Lambda[4,5]+aMat_A[6,1]*aMPC_Lambda[4,6]+aMat_A[7,1]*aMPC_Lambda[4,7]+aMat_A[8,1]*aMPC_Lambda[4,8];
aMPC_Lambda[3,2] := aMat_MPC_Q[2,1]*(aMPC_Y_Pred[3,1]-aMPC_Y_Ref[3,1])+aMat_MPC_Q[2,2]*(aMPC_Y_Pred[3,2]-aMPC_Y_Ref[3,2])+aMat_MPC_Q[2,3]*(aMPC_Y_Pred[3,3]-aMPC_Y_Ref[3,3])+aMat_MPC_Q[2,4]*(aMPC_Y_Pred[3,4]-aMPC_Y_Ref[3,4])+aMat_MPC_Q[2,5]*(aMPC_Y_Pred[3,5]-aMPC_Y_Ref[3,5])+aMat_MPC_Q[2,6]*(aMPC_Y_Pred[3,6]-aMPC_Y_Ref[3,6])+aMat_MPC_Q[2,7]*(aMPC_Y_Pred[3,7]-aMPC_Y_Ref[3,7])+aMat_MPC_Q[2,8]*(aMPC_Y_Pred[3,8]-aMPC_Y_Ref[3,8]) + aMat_A[1,2]*aMPC_Lambda[4,1]+aMat_A[2,2]*aMPC_Lambda[4,2]+aMat_A[3,2]*aMPC_Lambda[4,3]+aMat_A[4,2]*aMPC_Lambda[4,4]+aMat_A[5,2]*aMPC_Lambda[4,5]+aMat_A[6,2]*aMPC_Lambda[4,6]+aMat_A[7,2]*aMPC_Lambda[4,7]+aMat_A[8,2]*aMPC_Lambda[4,8];
aMPC_Lambda[3,3] := aMat_MPC_Q[3,1]*(aMPC_Y_Pred[3,1]-aMPC_Y_Ref[3,1])+aMat_MPC_Q[3,2]*(aMPC_Y_Pred[3,2]-aMPC_Y_Ref[3,2])+aMat_MPC_Q[3,3]*(aMPC_Y_Pred[3,3]-aMPC_Y_Ref[3,3])+aMat_MPC_Q[3,4]*(aMPC_Y_Pred[3,4]-aMPC_Y_Ref[3,4])+aMat_MPC_Q[3,5]*(aMPC_Y_Pred[3,5]-aMPC_Y_Ref[3,5])+aMat_MPC_Q[3,6]*(aMPC_Y_Pred[3,6]-aMPC_Y_Ref[3,6])+aMat_MPC_Q[3,7]*(aMPC_Y_Pred[3,7]-aMPC_Y_Ref[3,7])+aMat_MPC_Q[3,8]*(aMPC_Y_Pred[3,8]-aMPC_Y_Ref[3,8]) + aMat_A[1,3]*aMPC_Lambda[4,1]+aMat_A[2,3]*aMPC_Lambda[4,2]+aMat_A[3,3]*aMPC_Lambda[4,3]+aMat_A[4,3]*aMPC_Lambda[4,4]+aMat_A[5,3]*aMPC_Lambda[4,5]+aMat_A[6,3]*aMPC_Lambda[4,6]+aMat_A[7,3]*aMPC_Lambda[4,7]+aMat_A[8,3]*aMPC_Lambda[4,8];
aMPC_Lambda[3,4] := aMat_MPC_Q[4,1]*(aMPC_Y_Pred[3,1]-aMPC_Y_Ref[3,1])+aMat_MPC_Q[4,2]*(aMPC_Y_Pred[3,2]-aMPC_Y_Ref[3,2])+aMat_MPC_Q[4,3]*(aMPC_Y_Pred[3,3]-aMPC_Y_Ref[3,3])+aMat_MPC_Q[4,4]*(aMPC_Y_Pred[3,4]-aMPC_Y_Ref[3,4])+aMat_MPC_Q[4,5]*(aMPC_Y_Pred[3,5]-aMPC_Y_Ref[3,5])+aMat_MPC_Q[4,6]*(aMPC_Y_Pred[3,6]-aMPC_Y_Ref[3,6])+aMat_MPC_Q[4,7]*(aMPC_Y_Pred[3,7]-aMPC_Y_Ref[3,7])+aMat_MPC_Q[4,8]*(aMPC_Y_Pred[3,8]-aMPC_Y_Ref[3,8]) + aMat_A[1,4]*aMPC_Lambda[4,1]+aMat_A[2,4]*aMPC_Lambda[4,2]+aMat_A[3,4]*aMPC_Lambda[4,3]+aMat_A[4,4]*aMPC_Lambda[4,4]+aMat_A[5,4]*aMPC_Lambda[4,5]+aMat_A[6,4]*aMPC_Lambda[4,6]+aMat_A[7,4]*aMPC_Lambda[4,7]+aMat_A[8,4]*aMPC_Lambda[4,8];
aMPC_Lambda[3,5] := aMat_MPC_Q[5,1]*(aMPC_Y_Pred[3,1]-aMPC_Y_Ref[3,1])+aMat_MPC_Q[5,2]*(aMPC_Y_Pred[3,2]-aMPC_Y_Ref[3,2])+aMat_MPC_Q[5,3]*(aMPC_Y_Pred[3,3]-aMPC_Y_Ref[3,3])+aMat_MPC_Q[5,4]*(aMPC_Y_Pred[3,4]-aMPC_Y_Ref[3,4])+aMat_MPC_Q[5,5]*(aMPC_Y_Pred[3,5]-aMPC_Y_Ref[3,5])+aMat_MPC_Q[5,6]*(aMPC_Y_Pred[3,6]-aMPC_Y_Ref[3,6])+aMat_MPC_Q[5,7]*(aMPC_Y_Pred[3,7]-aMPC_Y_Ref[3,7])+aMat_MPC_Q[5,8]*(aMPC_Y_Pred[3,8]-aMPC_Y_Ref[3,8]) + aMat_A[1,5]*aMPC_Lambda[4,1]+aMat_A[2,5]*aMPC_Lambda[4,2]+aMat_A[3,5]*aMPC_Lambda[4,3]+aMat_A[4,5]*aMPC_Lambda[4,4]+aMat_A[5,5]*aMPC_Lambda[4,5]+aMat_A[6,5]*aMPC_Lambda[4,6]+aMat_A[7,5]*aMPC_Lambda[4,7]+aMat_A[8,5]*aMPC_Lambda[4,8];
aMPC_Lambda[3,6] := aMat_MPC_Q[6,1]*(aMPC_Y_Pred[3,1]-aMPC_Y_Ref[3,1])+aMat_MPC_Q[6,2]*(aMPC_Y_Pred[3,2]-aMPC_Y_Ref[3,2])+aMat_MPC_Q[6,3]*(aMPC_Y_Pred[3,3]-aMPC_Y_Ref[3,3])+aMat_MPC_Q[6,4]*(aMPC_Y_Pred[3,4]-aMPC_Y_Ref[3,4])+aMat_MPC_Q[6,5]*(aMPC_Y_Pred[3,5]-aMPC_Y_Ref[3,5])+aMat_MPC_Q[6,6]*(aMPC_Y_Pred[3,6]-aMPC_Y_Ref[3,6])+aMat_MPC_Q[6,7]*(aMPC_Y_Pred[3,7]-aMPC_Y_Ref[3,7])+aMat_MPC_Q[6,8]*(aMPC_Y_Pred[3,8]-aMPC_Y_Ref[3,8]) + aMat_A[1,6]*aMPC_Lambda[4,1]+aMat_A[2,6]*aMPC_Lambda[4,2]+aMat_A[3,6]*aMPC_Lambda[4,3]+aMat_A[4,6]*aMPC_Lambda[4,4]+aMat_A[5,6]*aMPC_Lambda[4,5]+aMat_A[6,6]*aMPC_Lambda[4,6]+aMat_A[7,6]*aMPC_Lambda[4,7]+aMat_A[8,6]*aMPC_Lambda[4,8];
aMPC_Lambda[3,7] := aMat_MPC_Q[7,1]*(aMPC_Y_Pred[3,1]-aMPC_Y_Ref[3,1])+aMat_MPC_Q[7,2]*(aMPC_Y_Pred[3,2]-aMPC_Y_Ref[3,2])+aMat_MPC_Q[7,3]*(aMPC_Y_Pred[3,3]-aMPC_Y_Ref[3,3])+aMat_MPC_Q[7,4]*(aMPC_Y_Pred[3,4]-aMPC_Y_Ref[3,4])+aMat_MPC_Q[7,5]*(aMPC_Y_Pred[3,5]-aMPC_Y_Ref[3,5])+aMat_MPC_Q[7,6]*(aMPC_Y_Pred[3,6]-aMPC_Y_Ref[3,6])+aMat_MPC_Q[7,7]*(aMPC_Y_Pred[3,7]-aMPC_Y_Ref[3,7])+aMat_MPC_Q[7,8]*(aMPC_Y_Pred[3,8]-aMPC_Y_Ref[3,8]) + aMat_A[1,7]*aMPC_Lambda[4,1]+aMat_A[2,7]*aMPC_Lambda[4,2]+aMat_A[3,7]*aMPC_Lambda[4,3]+aMat_A[4,7]*aMPC_Lambda[4,4]+aMat_A[5,7]*aMPC_Lambda[4,5]+aMat_A[6,7]*aMPC_Lambda[4,6]+aMat_A[7,7]*aMPC_Lambda[4,7]+aMat_A[8,7]*aMPC_Lambda[4,8];
aMPC_Lambda[3,8] := aMat_MPC_Q[8,1]*(aMPC_Y_Pred[3,1]-aMPC_Y_Ref[3,1])+aMat_MPC_Q[8,2]*(aMPC_Y_Pred[3,2]-aMPC_Y_Ref[3,2])+aMat_MPC_Q[8,3]*(aMPC_Y_Pred[3,3]-aMPC_Y_Ref[3,3])+aMat_MPC_Q[8,4]*(aMPC_Y_Pred[3,4]-aMPC_Y_Ref[3,4])+aMat_MPC_Q[8,5]*(aMPC_Y_Pred[3,5]-aMPC_Y_Ref[3,5])+aMat_MPC_Q[8,6]*(aMPC_Y_Pred[3,6]-aMPC_Y_Ref[3,6])+aMat_MPC_Q[8,7]*(aMPC_Y_Pred[3,7]-aMPC_Y_Ref[3,7])+aMat_MPC_Q[8,8]*(aMPC_Y_Pred[3,8]-aMPC_Y_Ref[3,8]) + aMat_A[1,8]*aMPC_Lambda[4,1]+aMat_A[2,8]*aMPC_Lambda[4,2]+aMat_A[3,8]*aMPC_Lambda[4,3]+aMat_A[4,8]*aMPC_Lambda[4,4]+aMat_A[5,8]*aMPC_Lambda[4,5]+aMat_A[6,8]*aMPC_Lambda[4,6]+aMat_A[7,8]*aMPC_Lambda[4,7]+aMat_A[8,8]*aMPC_Lambda[4,8];
aMPC_Lambda[2,1] := aMat_MPC_Q[1,1]*(aMPC_Y_Pred[2,1]-aMPC_Y_Ref[2,1])+aMat_MPC_Q[1,2]*(aMPC_Y_Pred[2,2]-aMPC_Y_Ref[2,2])+aMat_MPC_Q[1,3]*(aMPC_Y_Pred[2,3]-aMPC_Y_Ref[2,3])+aMat_MPC_Q[1,4]*(aMPC_Y_Pred[2,4]-aMPC_Y_Ref[2,4])+aMat_MPC_Q[1,5]*(aMPC_Y_Pred[2,5]-aMPC_Y_Ref[2,5])+aMat_MPC_Q[1,6]*(aMPC_Y_Pred[2,6]-aMPC_Y_Ref[2,6])+aMat_MPC_Q[1,7]*(aMPC_Y_Pred[2,7]-aMPC_Y_Ref[2,7])+aMat_MPC_Q[1,8]*(aMPC_Y_Pred[2,8]-aMPC_Y_Ref[2,8]) + aMat_A[1,1]*aMPC_Lambda[3,1]+aMat_A[2,1]*aMPC_Lambda[3,2]+aMat_A[3,1]*aMPC_Lambda[3,3]+aMat_A[4,1]*aMPC_Lambda[3,4]+aMat_A[5,1]*aMPC_Lambda[3,5]+aMat_A[6,1]*aMPC_Lambda[3,6]+aMat_A[7,1]*aMPC_Lambda[3,7]+aMat_A[8,1]*aMPC_Lambda[3,8];
aMPC_Lambda[2,2] := aMat_MPC_Q[2,1]*(aMPC_Y_Pred[2,1]-aMPC_Y_Ref[2,1])+aMat_MPC_Q[2,2]*(aMPC_Y_Pred[2,2]-aMPC_Y_Ref[2,2])+aMat_MPC_Q[2,3]*(aMPC_Y_Pred[2,3]-aMPC_Y_Ref[2,3])+aMat_MPC_Q[2,4]*(aMPC_Y_Pred[2,4]-aMPC_Y_Ref[2,4])+aMat_MPC_Q[2,5]*(aMPC_Y_Pred[2,5]-aMPC_Y_Ref[2,5])+aMat_MPC_Q[2,6]*(aMPC_Y_Pred[2,6]-aMPC_Y_Ref[2,6])+aMat_MPC_Q[2,7]*(aMPC_Y_Pred[2,7]-aMPC_Y_Ref[2,7])+aMat_MPC_Q[2,8]*(aMPC_Y_Pred[2,8]-aMPC_Y_Ref[2,8]) + aMat_A[1,2]*aMPC_Lambda[3,1]+aMat_A[2,2]*aMPC_Lambda[3,2]+aMat_A[3,2]*aMPC_Lambda[3,3]+aMat_A[4,2]*aMPC_Lambda[3,4]+aMat_A[5,2]*aMPC_Lambda[3,5]+aMat_A[6,2]*aMPC_Lambda[3,6]+aMat_A[7,2]*aMPC_Lambda[3,7]+aMat_A[8,2]*aMPC_Lambda[3,8];
aMPC_Lambda[2,3] := aMat_MPC_Q[3,1]*(aMPC_Y_Pred[2,1]-aMPC_Y_Ref[2,1])+aMat_MPC_Q[3,2]*(aMPC_Y_Pred[2,2]-aMPC_Y_Ref[2,2])+aMat_MPC_Q[3,3]*(aMPC_Y_Pred[2,3]-aMPC_Y_Ref[2,3])+aMat_MPC_Q[3,4]*(aMPC_Y_Pred[2,4]-aMPC_Y_Ref[2,4])+aMat_MPC_Q[3,5]*(aMPC_Y_Pred[2,5]-aMPC_Y_Ref[2,5])+aMat_MPC_Q[3,6]*(aMPC_Y_Pred[2,6]-aMPC_Y_Ref[2,6])+aMat_MPC_Q[3,7]*(aMPC_Y_Pred[2,7]-aMPC_Y_Ref[2,7])+aMat_MPC_Q[3,8]*(aMPC_Y_Pred[2,8]-aMPC_Y_Ref[2,8]) + aMat_A[1,3]*aMPC_Lambda[3,1]+aMat_A[2,3]*aMPC_Lambda[3,2]+aMat_A[3,3]*aMPC_Lambda[3,3]+aMat_A[4,3]*aMPC_Lambda[3,4]+aMat_A[5,3]*aMPC_Lambda[3,5]+aMat_A[6,3]*aMPC_Lambda[3,6]+aMat_A[7,3]*aMPC_Lambda[3,7]+aMat_A[8,3]*aMPC_Lambda[3,8];
aMPC_Lambda[2,4] := aMat_MPC_Q[4,1]*(aMPC_Y_Pred[2,1]-aMPC_Y_Ref[2,1])+aMat_MPC_Q[4,2]*(aMPC_Y_Pred[2,2]-aMPC_Y_Ref[2,2])+aMat_MPC_Q[4,3]*(aMPC_Y_Pred[2,3]-aMPC_Y_Ref[2,3])+aMat_MPC_Q[4,4]*(aMPC_Y_Pred[2,4]-aMPC_Y_Ref[2,4])+aMat_MPC_Q[4,5]*(aMPC_Y_Pred[2,5]-aMPC_Y_Ref[2,5])+aMat_MPC_Q[4,6]*(aMPC_Y_Pred[2,6]-aMPC_Y_Ref[2,6])+aMat_MPC_Q[4,7]*(aMPC_Y_Pred[2,7]-aMPC_Y_Ref[2,7])+aMat_MPC_Q[4,8]*(aMPC_Y_Pred[2,8]-aMPC_Y_Ref[2,8]) + aMat_A[1,4]*aMPC_Lambda[3,1]+aMat_A[2,4]*aMPC_Lambda[3,2]+aMat_A[3,4]*aMPC_Lambda[3,3]+aMat_A[4,4]*aMPC_Lambda[3,4]+aMat_A[5,4]*aMPC_Lambda[3,5]+aMat_A[6,4]*aMPC_Lambda[3,6]+aMat_A[7,4]*aMPC_Lambda[3,7]+aMat_A[8,4]*aMPC_Lambda[3,8];
aMPC_Lambda[2,5] := aMat_MPC_Q[5,1]*(aMPC_Y_Pred[2,1]-aMPC_Y_Ref[2,1])+aMat_MPC_Q[5,2]*(aMPC_Y_Pred[2,2]-aMPC_Y_Ref[2,2])+aMat_MPC_Q[5,3]*(aMPC_Y_Pred[2,3]-aMPC_Y_Ref[2,3])+aMat_MPC_Q[5,4]*(aMPC_Y_Pred[2,4]-aMPC_Y_Ref[2,4])+aMat_MPC_Q[5,5]*(aMPC_Y_Pred[2,5]-aMPC_Y_Ref[2,5])+aMat_MPC_Q[5,6]*(aMPC_Y_Pred[2,6]-aMPC_Y_Ref[2,6])+aMat_MPC_Q[5,7]*(aMPC_Y_Pred[2,7]-aMPC_Y_Ref[2,7])+aMat_MPC_Q[5,8]*(aMPC_Y_Pred[2,8]-aMPC_Y_Ref[2,8]) + aMat_A[1,5]*aMPC_Lambda[3,1]+aMat_A[2,5]*aMPC_Lambda[3,2]+aMat_A[3,5]*aMPC_Lambda[3,3]+aMat_A[4,5]*aMPC_Lambda[3,4]+aMat_A[5,5]*aMPC_Lambda[3,5]+aMat_A[6,5]*aMPC_Lambda[3,6]+aMat_A[7,5]*aMPC_Lambda[3,7]+aMat_A[8,5]*aMPC_Lambda[3,8];
aMPC_Lambda[2,6] := aMat_MPC_Q[6,1]*(aMPC_Y_Pred[2,1]-aMPC_Y_Ref[2,1])+aMat_MPC_Q[6,2]*(aMPC_Y_Pred[2,2]-aMPC_Y_Ref[2,2])+aMat_MPC_Q[6,3]*(aMPC_Y_Pred[2,3]-aMPC_Y_Ref[2,3])+aMat_MPC_Q[6,4]*(aMPC_Y_Pred[2,4]-aMPC_Y_Ref[2,4])+aMat_MPC_Q[6,5]*(aMPC_Y_Pred[2,5]-aMPC_Y_Ref[2,5])+aMat_MPC_Q[6,6]*(aMPC_Y_Pred[2,6]-aMPC_Y_Ref[2,6])+aMat_MPC_Q[6,7]*(aMPC_Y_Pred[2,7]-aMPC_Y_Ref[2,7])+aMat_MPC_Q[6,8]*(aMPC_Y_Pred[2,8]-aMPC_Y_Ref[2,8]) + aMat_A[1,6]*aMPC_Lambda[3,1]+aMat_A[2,6]*aMPC_Lambda[3,2]+aMat_A[3,6]*aMPC_Lambda[3,3]+aMat_A[4,6]*aMPC_Lambda[3,4]+aMat_A[5,6]*aMPC_Lambda[3,5]+aMat_A[6,6]*aMPC_Lambda[3,6]+aMat_A[7,6]*aMPC_Lambda[3,7]+aMat_A[8,6]*aMPC_Lambda[3,8];
aMPC_Lambda[2,7] := aMat_MPC_Q[7,1]*(aMPC_Y_Pred[2,1]-aMPC_Y_Ref[2,1])+aMat_MPC_Q[7,2]*(aMPC_Y_Pred[2,2]-aMPC_Y_Ref[2,2])+aMat_MPC_Q[7,3]*(aMPC_Y_Pred[2,3]-aMPC_Y_Ref[2,3])+aMat_MPC_Q[7,4]*(aMPC_Y_Pred[2,4]-aMPC_Y_Ref[2,4])+aMat_MPC_Q[7,5]*(aMPC_Y_Pred[2,5]-aMPC_Y_Ref[2,5])+aMat_MPC_Q[7,6]*(aMPC_Y_Pred[2,6]-aMPC_Y_Ref[2,6])+aMat_MPC_Q[7,7]*(aMPC_Y_Pred[2,7]-aMPC_Y_Ref[2,7])+aMat_MPC_Q[7,8]*(aMPC_Y_Pred[2,8]-aMPC_Y_Ref[2,8]) + aMat_A[1,7]*aMPC_Lambda[3,1]+aMat_A[2,7]*aMPC_Lambda[3,2]+aMat_A[3,7]*aMPC_Lambda[3,3]+aMat_A[4,7]*aMPC_Lambda[3,4]+aMat_A[5,7]*aMPC_Lambda[3,5]+aMat_A[6,7]*aMPC_Lambda[3,6]+aMat_A[7,7]*aMPC_Lambda[3,7]+aMat_A[8,7]*aMPC_Lambda[3,8];
aMPC_Lambda[2,8] := aMat_MPC_Q[8,1]*(aMPC_Y_Pred[2,1]-aMPC_Y_Ref[2,1])+aMat_MPC_Q[8,2]*(aMPC_Y_Pred[2,2]-aMPC_Y_Ref[2,2])+aMat_MPC_Q[8,3]*(aMPC_Y_Pred[2,3]-aMPC_Y_Ref[2,3])+aMat_MPC_Q[8,4]*(aMPC_Y_Pred[2,4]-aMPC_Y_Ref[2,4])+aMat_MPC_Q[8,5]*(aMPC_Y_Pred[2,5]-aMPC_Y_Ref[2,5])+aMat_MPC_Q[8,6]*(aMPC_Y_Pred[2,6]-aMPC_Y_Ref[2,6])+aMat_MPC_Q[8,7]*(aMPC_Y_Pred[2,7]-aMPC_Y_Ref[2,7])+aMat_MPC_Q[8,8]*(aMPC_Y_Pred[2,8]-aMPC_Y_Ref[2,8]) + aMat_A[1,8]*aMPC_Lambda[3,1]+aMat_A[2,8]*aMPC_Lambda[3,2]+aMat_A[3,8]*aMPC_Lambda[3,3]+aMat_A[4,8]*aMPC_Lambda[3,4]+aMat_A[5,8]*aMPC_Lambda[3,5]+aMat_A[6,8]*aMPC_Lambda[3,6]+aMat_A[7,8]*aMPC_Lambda[3,7]+aMat_A[8,8]*aMPC_Lambda[3,8];
aMPC_Lambda[1,1] := aMat_MPC_Q[1,1]*(aMPC_Y_Pred[1,1]-aMPC_Y_Ref[1,1])+aMat_MPC_Q[1,2]*(aMPC_Y_Pred[1,2]-aMPC_Y_Ref[1,2])+aMat_MPC_Q[1,3]*(aMPC_Y_Pred[1,3]-aMPC_Y_Ref[1,3])+aMat_MPC_Q[1,4]*(aMPC_Y_Pred[1,4]-aMPC_Y_Ref[1,4])+aMat_MPC_Q[1,5]*(aMPC_Y_Pred[1,5]-aMPC_Y_Ref[1,5])+aMat_MPC_Q[1,6]*(aMPC_Y_Pred[1,6]-aMPC_Y_Ref[1,6])+aMat_MPC_Q[1,7]*(aMPC_Y_Pred[1,7]-aMPC_Y_Ref[1,7])+aMat_MPC_Q[1,8]*(aMPC_Y_Pred[1,8]-aMPC_Y_Ref[1,8]) + aMat_A[1,1]*aMPC_Lambda[2,1]+aMat_A[2,1]*aMPC_Lambda[2,2]+aMat_A[3,1]*aMPC_Lambda[2,3]+aMat_A[4,1]*aMPC_Lambda[2,4]+aMat_A[5,1]*aMPC_Lambda[2,5]+aMat_A[6,1]*aMPC_Lambda[2,6]+aMat_A[7,1]*aMPC_Lambda[2,7]+aMat_A[8,1]*aMPC_Lambda[2,8];
aMPC_Lambda[1,2] := aMat_MPC_Q[2,1]*(aMPC_Y_Pred[1,1]-aMPC_Y_Ref[1,1])+aMat_MPC_Q[2,2]*(aMPC_Y_Pred[1,2]-aMPC_Y_Ref[1,2])+aMat_MPC_Q[2,3]*(aMPC_Y_Pred[1,3]-aMPC_Y_Ref[1,3])+aMat_MPC_Q[2,4]*(aMPC_Y_Pred[1,4]-aMPC_Y_Ref[1,4])+aMat_MPC_Q[2,5]*(aMPC_Y_Pred[1,5]-aMPC_Y_Ref[1,5])+aMat_MPC_Q[2,6]*(aMPC_Y_Pred[1,6]-aMPC_Y_Ref[1,6])+aMat_MPC_Q[2,7]*(aMPC_Y_Pred[1,7]-aMPC_Y_Ref[1,7])+aMat_MPC_Q[2,8]*(aMPC_Y_Pred[1,8]-aMPC_Y_Ref[1,8]) + aMat_A[1,2]*aMPC_Lambda[2,1]+aMat_A[2,2]*aMPC_Lambda[2,2]+aMat_A[3,2]*aMPC_Lambda[2,3]+aMat_A[4,2]*aMPC_Lambda[2,4]+aMat_A[5,2]*aMPC_Lambda[2,5]+aMat_A[6,2]*aMPC_Lambda[2,6]+aMat_A[7,2]*aMPC_Lambda[2,7]+aMat_A[8,2]*aMPC_Lambda[2,8];
aMPC_Lambda[1,3] := aMat_MPC_Q[3,1]*(aMPC_Y_Pred[1,1]-aMPC_Y_Ref[1,1])+aMat_MPC_Q[3,2]*(aMPC_Y_Pred[1,2]-aMPC_Y_Ref[1,2])+aMat_MPC_Q[3,3]*(aMPC_Y_Pred[1,3]-aMPC_Y_Ref[1,3])+aMat_MPC_Q[3,4]*(aMPC_Y_Pred[1,4]-aMPC_Y_Ref[1,4])+aMat_MPC_Q[3,5]*(aMPC_Y_Pred[1,5]-aMPC_Y_Ref[1,5])+aMat_MPC_Q[3,6]*(aMPC_Y_Pred[1,6]-aMPC_Y_Ref[1,6])+aMat_MPC_Q[3,7]*(aMPC_Y_Pred[1,7]-aMPC_Y_Ref[1,7])+aMat_MPC_Q[3,8]*(aMPC_Y_Pred[1,8]-aMPC_Y_Ref[1,8]) + aMat_A[1,3]*aMPC_Lambda[2,1]+aMat_A[2,3]*aMPC_Lambda[2,2]+aMat_A[3,3]*aMPC_Lambda[2,3]+aMat_A[4,3]*aMPC_Lambda[2,4]+aMat_A[5,3]*aMPC_Lambda[2,5]+aMat_A[6,3]*aMPC_Lambda[2,6]+aMat_A[7,3]*aMPC_Lambda[2,7]+aMat_A[8,3]*aMPC_Lambda[2,8];
aMPC_Lambda[1,4] := aMat_MPC_Q[4,1]*(aMPC_Y_Pred[1,1]-aMPC_Y_Ref[1,1])+aMat_MPC_Q[4,2]*(aMPC_Y_Pred[1,2]-aMPC_Y_Ref[1,2])+aMat_MPC_Q[4,3]*(aMPC_Y_Pred[1,3]-aMPC_Y_Ref[1,3])+aMat_MPC_Q[4,4]*(aMPC_Y_Pred[1,4]-aMPC_Y_Ref[1,4])+aMat_MPC_Q[4,5]*(aMPC_Y_Pred[1,5]-aMPC_Y_Ref[1,5])+aMat_MPC_Q[4,6]*(aMPC_Y_Pred[1,6]-aMPC_Y_Ref[1,6])+aMat_MPC_Q[4,7]*(aMPC_Y_Pred[1,7]-aMPC_Y_Ref[1,7])+aMat_MPC_Q[4,8]*(aMPC_Y_Pred[1,8]-aMPC_Y_Ref[1,8]) + aMat_A[1,4]*aMPC_Lambda[2,1]+aMat_A[2,4]*aMPC_Lambda[2,2]+aMat_A[3,4]*aMPC_Lambda[2,3]+aMat_A[4,4]*aMPC_Lambda[2,4]+aMat_A[5,4]*aMPC_Lambda[2,5]+aMat_A[6,4]*aMPC_Lambda[2,6]+aMat_A[7,4]*aMPC_Lambda[2,7]+aMat_A[8,4]*aMPC_Lambda[2,8];
aMPC_Lambda[1,5] := aMat_MPC_Q[5,1]*(aMPC_Y_Pred[1,1]-aMPC_Y_Ref[1,1])+aMat_MPC_Q[5,2]*(aMPC_Y_Pred[1,2]-aMPC_Y_Ref[1,2])+aMat_MPC_Q[5,3]*(aMPC_Y_Pred[1,3]-aMPC_Y_Ref[1,3])+aMat_MPC_Q[5,4]*(aMPC_Y_Pred[1,4]-aMPC_Y_Ref[1,4])+aMat_MPC_Q[5,5]*(aMPC_Y_Pred[1,5]-aMPC_Y_Ref[1,5])+aMat_MPC_Q[5,6]*(aMPC_Y_Pred[1,6]-aMPC_Y_Ref[1,6])+aMat_MPC_Q[5,7]*(aMPC_Y_Pred[1,7]-aMPC_Y_Ref[1,7])+aMat_MPC_Q[5,8]*(aMPC_Y_Pred[1,8]-aMPC_Y_Ref[1,8]) + aMat_A[1,5]*aMPC_Lambda[2,1]+aMat_A[2,5]*aMPC_Lambda[2,2]+aMat_A[3,5]*aMPC_Lambda[2,3]+aMat_A[4,5]*aMPC_Lambda[2,4]+aMat_A[5,5]*aMPC_Lambda[2,5]+aMat_A[6,5]*aMPC_Lambda[2,6]+aMat_A[7,5]*aMPC_Lambda[2,7]+aMat_A[8,5]*aMPC_Lambda[2,8];
aMPC_Lambda[1,6] := aMat_MPC_Q[6,1]*(aMPC_Y_Pred[1,1]-aMPC_Y_Ref[1,1])+aMat_MPC_Q[6,2]*(aMPC_Y_Pred[1,2]-aMPC_Y_Ref[1,2])+aMat_MPC_Q[6,3]*(aMPC_Y_Pred[1,3]-aMPC_Y_Ref[1,3])+aMat_MPC_Q[6,4]*(aMPC_Y_Pred[1,4]-aMPC_Y_Ref[1,4])+aMat_MPC_Q[6,5]*(aMPC_Y_Pred[1,5]-aMPC_Y_Ref[1,5])+aMat_MPC_Q[6,6]*(aMPC_Y_Pred[1,6]-aMPC_Y_Ref[1,6])+aMat_MPC_Q[6,7]*(aMPC_Y_Pred[1,7]-aMPC_Y_Ref[1,7])+aMat_MPC_Q[6,8]*(aMPC_Y_Pred[1,8]-aMPC_Y_Ref[1,8]) + aMat_A[1,6]*aMPC_Lambda[2,1]+aMat_A[2,6]*aMPC_Lambda[2,2]+aMat_A[3,6]*aMPC_Lambda[2,3]+aMat_A[4,6]*aMPC_Lambda[2,4]+aMat_A[5,6]*aMPC_Lambda[2,5]+aMat_A[6,6]*aMPC_Lambda[2,6]+aMat_A[7,6]*aMPC_Lambda[2,7]+aMat_A[8,6]*aMPC_Lambda[2,8];
aMPC_Lambda[1,7] := aMat_MPC_Q[7,1]*(aMPC_Y_Pred[1,1]-aMPC_Y_Ref[1,1])+aMat_MPC_Q[7,2]*(aMPC_Y_Pred[1,2]-aMPC_Y_Ref[1,2])+aMat_MPC_Q[7,3]*(aMPC_Y_Pred[1,3]-aMPC_Y_Ref[1,3])+aMat_MPC_Q[7,4]*(aMPC_Y_Pred[1,4]-aMPC_Y_Ref[1,4])+aMat_MPC_Q[7,5]*(aMPC_Y_Pred[1,5]-aMPC_Y_Ref[1,5])+aMat_MPC_Q[7,6]*(aMPC_Y_Pred[1,6]-aMPC_Y_Ref[1,6])+aMat_MPC_Q[7,7]*(aMPC_Y_Pred[1,7]-aMPC_Y_Ref[1,7])+aMat_MPC_Q[7,8]*(aMPC_Y_Pred[1,8]-aMPC_Y_Ref[1,8]) + aMat_A[1,7]*aMPC_Lambda[2,1]+aMat_A[2,7]*aMPC_Lambda[2,2]+aMat_A[3,7]*aMPC_Lambda[2,3]+aMat_A[4,7]*aMPC_Lambda[2,4]+aMat_A[5,7]*aMPC_Lambda[2,5]+aMat_A[6,7]*aMPC_Lambda[2,6]+aMat_A[7,7]*aMPC_Lambda[2,7]+aMat_A[8,7]*aMPC_Lambda[2,8];
aMPC_Lambda[1,8] := aMat_MPC_Q[8,1]*(aMPC_Y_Pred[1,1]-aMPC_Y_Ref[1,1])+aMat_MPC_Q[8,2]*(aMPC_Y_Pred[1,2]-aMPC_Y_Ref[1,2])+aMat_MPC_Q[8,3]*(aMPC_Y_Pred[1,3]-aMPC_Y_Ref[1,3])+aMat_MPC_Q[8,4]*(aMPC_Y_Pred[1,4]-aMPC_Y_Ref[1,4])+aMat_MPC_Q[8,5]*(aMPC_Y_Pred[1,5]-aMPC_Y_Ref[1,5])+aMat_MPC_Q[8,6]*(aMPC_Y_Pred[1,6]-aMPC_Y_Ref[1,6])+aMat_MPC_Q[8,7]*(aMPC_Y_Pred[1,7]-aMPC_Y_Ref[1,7])+aMat_MPC_Q[8,8]*(aMPC_Y_Pred[1,8]-aMPC_Y_Ref[1,8]) + aMat_A[1,8]*aMPC_Lambda[2,1]+aMat_A[2,8]*aMPC_Lambda[2,2]+aMat_A[3,8]*aMPC_Lambda[2,3]+aMat_A[4,8]*aMPC_Lambda[2,4]+aMat_A[5,8]*aMPC_Lambda[2,5]+aMat_A[6,8]*aMPC_Lambda[2,6]+aMat_A[7,8]*aMPC_Lambda[2,7]+aMat_A[8,8]*aMPC_Lambda[2,8];

(* Unrolled Control Gradient Grad_U = R*U + D^T*Q*e + B^T*Lambda & Box Constraint Projection [0..400 Nm] *)
aMPC_Grad_U[1,1] := aMat_MPC_R[1,1]*aMPC_U_Plan[1,1] + aMat_D[1,1]*aMat_MPC_Q[1,1]*(aMPC_Y_Pred[1,1]-aMPC_Y_Ref[1,1]) + aMat_B[1,1]*aMPC_Lambda[1,1]+aMat_B[2,1]*aMPC_Lambda[1,2]+aMat_B[3,1]*aMPC_Lambda[1,3]+aMat_B[4,1]*aMPC_Lambda[1,4]+aMat_B[5,1]*aMPC_Lambda[1,5]+aMat_B[6,1]*aMPC_Lambda[1,6]+aMat_B[7,1]*aMPC_Lambda[1,7]+aMat_B[8,1]*aMPC_Lambda[1,8];
aMPC_U_Plan[1,1] := aMPC_U_Plan[1,1] - rMPC_StepSize_Alpha*aMPC_Grad_U[1,1];
IF aMPC_U_Plan[1,1] < rMPC_U_Min_Nm THEN aMPC_U_Plan[1,1] := rMPC_U_Min_Nm; END_IF;
IF aMPC_U_Plan[1,1] > rMPC_U_Max_Nm THEN aMPC_U_Plan[1,1] := rMPC_U_Max_Nm; END_IF;
aMPC_Grad_U[1,2] := aMat_MPC_R[2,2]*aMPC_U_Plan[1,2] + aMat_D[2,2]*aMat_MPC_Q[2,2]*(aMPC_Y_Pred[1,2]-aMPC_Y_Ref[1,2]) + aMat_B[1,2]*aMPC_Lambda[1,1]+aMat_B[2,2]*aMPC_Lambda[1,2]+aMat_B[3,2]*aMPC_Lambda[1,3]+aMat_B[4,2]*aMPC_Lambda[1,4]+aMat_B[5,2]*aMPC_Lambda[1,5]+aMat_B[6,2]*aMPC_Lambda[1,6]+aMat_B[7,2]*aMPC_Lambda[1,7]+aMat_B[8,2]*aMPC_Lambda[1,8];
aMPC_U_Plan[1,2] := aMPC_U_Plan[1,2] - rMPC_StepSize_Alpha*aMPC_Grad_U[1,2];
IF aMPC_U_Plan[1,2] < rMPC_U_Min_Nm THEN aMPC_U_Plan[1,2] := rMPC_U_Min_Nm; END_IF;
IF aMPC_U_Plan[1,2] > rMPC_U_Max_Nm THEN aMPC_U_Plan[1,2] := rMPC_U_Max_Nm; END_IF;
aMPC_Grad_U[1,3] := aMat_MPC_R[3,3]*aMPC_U_Plan[1,3] + aMat_D[3,3]*aMat_MPC_Q[3,3]*(aMPC_Y_Pred[1,3]-aMPC_Y_Ref[1,3]) + aMat_B[1,3]*aMPC_Lambda[1,1]+aMat_B[2,3]*aMPC_Lambda[1,2]+aMat_B[3,3]*aMPC_Lambda[1,3]+aMat_B[4,3]*aMPC_Lambda[1,4]+aMat_B[5,3]*aMPC_Lambda[1,5]+aMat_B[6,3]*aMPC_Lambda[1,6]+aMat_B[7,3]*aMPC_Lambda[1,7]+aMat_B[8,3]*aMPC_Lambda[1,8];
aMPC_U_Plan[1,3] := aMPC_U_Plan[1,3] - rMPC_StepSize_Alpha*aMPC_Grad_U[1,3];
IF aMPC_U_Plan[1,3] < rMPC_U_Min_Nm THEN aMPC_U_Plan[1,3] := rMPC_U_Min_Nm; END_IF;
IF aMPC_U_Plan[1,3] > rMPC_U_Max_Nm THEN aMPC_U_Plan[1,3] := rMPC_U_Max_Nm; END_IF;
aMPC_Grad_U[1,4] := aMat_MPC_R[4,4]*aMPC_U_Plan[1,4] + aMat_D[4,4]*aMat_MPC_Q[4,4]*(aMPC_Y_Pred[1,4]-aMPC_Y_Ref[1,4]) + aMat_B[1,4]*aMPC_Lambda[1,1]+aMat_B[2,4]*aMPC_Lambda[1,2]+aMat_B[3,4]*aMPC_Lambda[1,3]+aMat_B[4,4]*aMPC_Lambda[1,4]+aMat_B[5,4]*aMPC_Lambda[1,5]+aMat_B[6,4]*aMPC_Lambda[1,6]+aMat_B[7,4]*aMPC_Lambda[1,7]+aMat_B[8,4]*aMPC_Lambda[1,8];
aMPC_U_Plan[1,4] := aMPC_U_Plan[1,4] - rMPC_StepSize_Alpha*aMPC_Grad_U[1,4];
IF aMPC_U_Plan[1,4] < rMPC_U_Min_Nm THEN aMPC_U_Plan[1,4] := rMPC_U_Min_Nm; END_IF;
IF aMPC_U_Plan[1,4] > rMPC_U_Max_Nm THEN aMPC_U_Plan[1,4] := rMPC_U_Max_Nm; END_IF;
aMPC_Grad_U[1,5] := aMat_MPC_R[5,5]*aMPC_U_Plan[1,5] + aMat_D[5,5]*aMat_MPC_Q[5,5]*(aMPC_Y_Pred[1,5]-aMPC_Y_Ref[1,5]) + aMat_B[1,5]*aMPC_Lambda[1,1]+aMat_B[2,5]*aMPC_Lambda[1,2]+aMat_B[3,5]*aMPC_Lambda[1,3]+aMat_B[4,5]*aMPC_Lambda[1,4]+aMat_B[5,5]*aMPC_Lambda[1,5]+aMat_B[6,5]*aMPC_Lambda[1,6]+aMat_B[7,5]*aMPC_Lambda[1,7]+aMat_B[8,5]*aMPC_Lambda[1,8];
aMPC_U_Plan[1,5] := aMPC_U_Plan[1,5] - rMPC_StepSize_Alpha*aMPC_Grad_U[1,5];
IF aMPC_U_Plan[1,5] < rMPC_U_Min_Nm THEN aMPC_U_Plan[1,5] := rMPC_U_Min_Nm; END_IF;
IF aMPC_U_Plan[1,5] > rMPC_U_Max_Nm THEN aMPC_U_Plan[1,5] := rMPC_U_Max_Nm; END_IF;
aMPC_Grad_U[1,6] := aMat_MPC_R[6,6]*aMPC_U_Plan[1,6] + aMat_D[6,6]*aMat_MPC_Q[6,6]*(aMPC_Y_Pred[1,6]-aMPC_Y_Ref[1,6]) + aMat_B[1,6]*aMPC_Lambda[1,1]+aMat_B[2,6]*aMPC_Lambda[1,2]+aMat_B[3,6]*aMPC_Lambda[1,3]+aMat_B[4,6]*aMPC_Lambda[1,4]+aMat_B[5,6]*aMPC_Lambda[1,5]+aMat_B[6,6]*aMPC_Lambda[1,6]+aMat_B[7,6]*aMPC_Lambda[1,7]+aMat_B[8,6]*aMPC_Lambda[1,8];
aMPC_U_Plan[1,6] := aMPC_U_Plan[1,6] - rMPC_StepSize_Alpha*aMPC_Grad_U[1,6];
IF aMPC_U_Plan[1,6] < rMPC_U_Min_Nm THEN aMPC_U_Plan[1,6] := rMPC_U_Min_Nm; END_IF;
IF aMPC_U_Plan[1,6] > rMPC_U_Max_Nm THEN aMPC_U_Plan[1,6] := rMPC_U_Max_Nm; END_IF;
aMPC_Grad_U[1,7] := aMat_MPC_R[7,7]*aMPC_U_Plan[1,7] + aMat_D[7,7]*aMat_MPC_Q[7,7]*(aMPC_Y_Pred[1,7]-aMPC_Y_Ref[1,7]) + aMat_B[1,7]*aMPC_Lambda[1,1]+aMat_B[2,7]*aMPC_Lambda[1,2]+aMat_B[3,7]*aMPC_Lambda[1,3]+aMat_B[4,7]*aMPC_Lambda[1,4]+aMat_B[5,7]*aMPC_Lambda[1,5]+aMat_B[6,7]*aMPC_Lambda[1,6]+aMat_B[7,7]*aMPC_Lambda[1,7]+aMat_B[8,7]*aMPC_Lambda[1,8];
aMPC_U_Plan[1,7] := aMPC_U_Plan[1,7] - rMPC_StepSize_Alpha*aMPC_Grad_U[1,7];
IF aMPC_U_Plan[1,7] < rMPC_U_Min_Nm THEN aMPC_U_Plan[1,7] := rMPC_U_Min_Nm; END_IF;
IF aMPC_U_Plan[1,7] > rMPC_U_Max_Nm THEN aMPC_U_Plan[1,7] := rMPC_U_Max_Nm; END_IF;
aMPC_Grad_U[1,8] := aMat_MPC_R[8,8]*aMPC_U_Plan[1,8] + aMat_D[8,8]*aMat_MPC_Q[8,8]*(aMPC_Y_Pred[1,8]-aMPC_Y_Ref[1,8]) + aMat_B[1,8]*aMPC_Lambda[1,1]+aMat_B[2,8]*aMPC_Lambda[1,2]+aMat_B[3,8]*aMPC_Lambda[1,3]+aMat_B[4,8]*aMPC_Lambda[1,4]+aMat_B[5,8]*aMPC_Lambda[1,5]+aMat_B[6,8]*aMPC_Lambda[1,6]+aMat_B[7,8]*aMPC_Lambda[1,7]+aMat_B[8,8]*aMPC_Lambda[1,8];
aMPC_U_Plan[1,8] := aMPC_U_Plan[1,8] - rMPC_StepSize_Alpha*aMPC_Grad_U[1,8];
IF aMPC_U_Plan[1,8] < rMPC_U_Min_Nm THEN aMPC_U_Plan[1,8] := rMPC_U_Min_Nm; END_IF;
IF aMPC_U_Plan[1,8] > rMPC_U_Max_Nm THEN aMPC_U_Plan[1,8] := rMPC_U_Max_Nm; END_IF;
aMPC_Grad_U[2,1] := aMat_MPC_R[1,1]*aMPC_U_Plan[2,1] + aMat_D[1,1]*aMat_MPC_Q[1,1]*(aMPC_Y_Pred[2,1]-aMPC_Y_Ref[2,1]) + aMat_B[1,1]*aMPC_Lambda[2,1]+aMat_B[2,1]*aMPC_Lambda[2,2]+aMat_B[3,1]*aMPC_Lambda[2,3]+aMat_B[4,1]*aMPC_Lambda[2,4]+aMat_B[5,1]*aMPC_Lambda[2,5]+aMat_B[6,1]*aMPC_Lambda[2,6]+aMat_B[7,1]*aMPC_Lambda[2,7]+aMat_B[8,1]*aMPC_Lambda[2,8];
aMPC_U_Plan[2,1] := aMPC_U_Plan[2,1] - rMPC_StepSize_Alpha*aMPC_Grad_U[2,1];
IF aMPC_U_Plan[2,1] < rMPC_U_Min_Nm THEN aMPC_U_Plan[2,1] := rMPC_U_Min_Nm; END_IF;
IF aMPC_U_Plan[2,1] > rMPC_U_Max_Nm THEN aMPC_U_Plan[2,1] := rMPC_U_Max_Nm; END_IF;
aMPC_Grad_U[2,2] := aMat_MPC_R[2,2]*aMPC_U_Plan[2,2] + aMat_D[2,2]*aMat_MPC_Q[2,2]*(aMPC_Y_Pred[2,2]-aMPC_Y_Ref[2,2]) + aMat_B[1,2]*aMPC_Lambda[2,1]+aMat_B[2,2]*aMPC_Lambda[2,2]+aMat_B[3,2]*aMPC_Lambda[2,3]+aMat_B[4,2]*aMPC_Lambda[2,4]+aMat_B[5,2]*aMPC_Lambda[2,5]+aMat_B[6,2]*aMPC_Lambda[2,6]+aMat_B[7,2]*aMPC_Lambda[2,7]+aMat_B[8,2]*aMPC_Lambda[2,8];
aMPC_U_Plan[2,2] := aMPC_U_Plan[2,2] - rMPC_StepSize_Alpha*aMPC_Grad_U[2,2];
IF aMPC_U_Plan[2,2] < rMPC_U_Min_Nm THEN aMPC_U_Plan[2,2] := rMPC_U_Min_Nm; END_IF;
IF aMPC_U_Plan[2,2] > rMPC_U_Max_Nm THEN aMPC_U_Plan[2,2] := rMPC_U_Max_Nm; END_IF;
aMPC_Grad_U[2,3] := aMat_MPC_R[3,3]*aMPC_U_Plan[2,3] + aMat_D[3,3]*aMat_MPC_Q[3,3]*(aMPC_Y_Pred[2,3]-aMPC_Y_Ref[2,3]) + aMat_B[1,3]*aMPC_Lambda[2,1]+aMat_B[2,3]*aMPC_Lambda[2,2]+aMat_B[3,3]*aMPC_Lambda[2,3]+aMat_B[4,3]*aMPC_Lambda[2,4]+aMat_B[5,3]*aMPC_Lambda[2,5]+aMat_B[6,3]*aMPC_Lambda[2,6]+aMat_B[7,3]*aMPC_Lambda[2,7]+aMat_B[8,3]*aMPC_Lambda[2,8];
aMPC_U_Plan[2,3] := aMPC_U_Plan[2,3] - rMPC_StepSize_Alpha*aMPC_Grad_U[2,3];
IF aMPC_U_Plan[2,3] < rMPC_U_Min_Nm THEN aMPC_U_Plan[2,3] := rMPC_U_Min_Nm; END_IF;
IF aMPC_U_Plan[2,3] > rMPC_U_Max_Nm THEN aMPC_U_Plan[2,3] := rMPC_U_Max_Nm; END_IF;
aMPC_Grad_U[2,4] := aMat_MPC_R[4,4]*aMPC_U_Plan[2,4] + aMat_D[4,4]*aMat_MPC_Q[4,4]*(aMPC_Y_Pred[2,4]-aMPC_Y_Ref[2,4]) + aMat_B[1,4]*aMPC_Lambda[2,1]+aMat_B[2,4]*aMPC_Lambda[2,2]+aMat_B[3,4]*aMPC_Lambda[2,3]+aMat_B[4,4]*aMPC_Lambda[2,4]+aMat_B[5,4]*aMPC_Lambda[2,5]+aMat_B[6,4]*aMPC_Lambda[2,6]+aMat_B[7,4]*aMPC_Lambda[2,7]+aMat_B[8,4]*aMPC_Lambda[2,8];
aMPC_U_Plan[2,4] := aMPC_U_Plan[2,4] - rMPC_StepSize_Alpha*aMPC_Grad_U[2,4];
IF aMPC_U_Plan[2,4] < rMPC_U_Min_Nm THEN aMPC_U_Plan[2,4] := rMPC_U_Min_Nm; END_IF;
IF aMPC_U_Plan[2,4] > rMPC_U_Max_Nm THEN aMPC_U_Plan[2,4] := rMPC_U_Max_Nm; END_IF;
aMPC_Grad_U[2,5] := aMat_MPC_R[5,5]*aMPC_U_Plan[2,5] + aMat_D[5,5]*aMat_MPC_Q[5,5]*(aMPC_Y_Pred[2,5]-aMPC_Y_Ref[2,5]) + aMat_B[1,5]*aMPC_Lambda[2,1]+aMat_B[2,5]*aMPC_Lambda[2,2]+aMat_B[3,5]*aMPC_Lambda[2,3]+aMat_B[4,5]*aMPC_Lambda[2,4]+aMat_B[5,5]*aMPC_Lambda[2,5]+aMat_B[6,5]*aMPC_Lambda[2,6]+aMat_B[7,5]*aMPC_Lambda[2,7]+aMat_B[8,5]*aMPC_Lambda[2,8];
aMPC_U_Plan[2,5] := aMPC_U_Plan[2,5] - rMPC_StepSize_Alpha*aMPC_Grad_U[2,5];
IF aMPC_U_Plan[2,5] < rMPC_U_Min_Nm THEN aMPC_U_Plan[2,5] := rMPC_U_Min_Nm; END_IF;
IF aMPC_U_Plan[2,5] > rMPC_U_Max_Nm THEN aMPC_U_Plan[2,5] := rMPC_U_Max_Nm; END_IF;
aMPC_Grad_U[2,6] := aMat_MPC_R[6,6]*aMPC_U_Plan[2,6] + aMat_D[6,6]*aMat_MPC_Q[6,6]*(aMPC_Y_Pred[2,6]-aMPC_Y_Ref[2,6]) + aMat_B[1,6]*aMPC_Lambda[2,1]+aMat_B[2,6]*aMPC_Lambda[2,2]+aMat_B[3,6]*aMPC_Lambda[2,3]+aMat_B[4,6]*aMPC_Lambda[2,4]+aMat_B[5,6]*aMPC_Lambda[2,5]+aMat_B[6,6]*aMPC_Lambda[2,6]+aMat_B[7,6]*aMPC_Lambda[2,7]+aMat_B[8,6]*aMPC_Lambda[2,8];
aMPC_U_Plan[2,6] := aMPC_U_Plan[2,6] - rMPC_StepSize_Alpha*aMPC_Grad_U[2,6];
IF aMPC_U_Plan[2,6] < rMPC_U_Min_Nm THEN aMPC_U_Plan[2,6] := rMPC_U_Min_Nm; END_IF;
IF aMPC_U_Plan[2,6] > rMPC_U_Max_Nm THEN aMPC_U_Plan[2,6] := rMPC_U_Max_Nm; END_IF;
aMPC_Grad_U[2,7] := aMat_MPC_R[7,7]*aMPC_U_Plan[2,7] + aMat_D[7,7]*aMat_MPC_Q[7,7]*(aMPC_Y_Pred[2,7]-aMPC_Y_Ref[2,7]) + aMat_B[1,7]*aMPC_Lambda[2,1]+aMat_B[2,7]*aMPC_Lambda[2,2]+aMat_B[3,7]*aMPC_Lambda[2,3]+aMat_B[4,7]*aMPC_Lambda[2,4]+aMat_B[5,7]*aMPC_Lambda[2,5]+aMat_B[6,7]*aMPC_Lambda[2,6]+aMat_B[7,7]*aMPC_Lambda[2,7]+aMat_B[8,7]*aMPC_Lambda[2,8];
aMPC_U_Plan[2,7] := aMPC_U_Plan[2,7] - rMPC_StepSize_Alpha*aMPC_Grad_U[2,7];
IF aMPC_U_Plan[2,7] < rMPC_U_Min_Nm THEN aMPC_U_Plan[2,7] := rMPC_U_Min_Nm; END_IF;
IF aMPC_U_Plan[2,7] > rMPC_U_Max_Nm THEN aMPC_U_Plan[2,7] := rMPC_U_Max_Nm; END_IF;
aMPC_Grad_U[2,8] := aMat_MPC_R[8,8]*aMPC_U_Plan[2,8] + aMat_D[8,8]*aMat_MPC_Q[8,8]*(aMPC_Y_Pred[2,8]-aMPC_Y_Ref[2,8]) + aMat_B[1,8]*aMPC_Lambda[2,1]+aMat_B[2,8]*aMPC_Lambda[2,2]+aMat_B[3,8]*aMPC_Lambda[2,3]+aMat_B[4,8]*aMPC_Lambda[2,4]+aMat_B[5,8]*aMPC_Lambda[2,5]+aMat_B[6,8]*aMPC_Lambda[2,6]+aMat_B[7,8]*aMPC_Lambda[2,7]+aMat_B[8,8]*aMPC_Lambda[2,8];
aMPC_U_Plan[2,8] := aMPC_U_Plan[2,8] - rMPC_StepSize_Alpha*aMPC_Grad_U[2,8];
IF aMPC_U_Plan[2,8] < rMPC_U_Min_Nm THEN aMPC_U_Plan[2,8] := rMPC_U_Min_Nm; END_IF;
IF aMPC_U_Plan[2,8] > rMPC_U_Max_Nm THEN aMPC_U_Plan[2,8] := rMPC_U_Max_Nm; END_IF;
aMPC_Grad_U[3,1] := aMat_MPC_R[1,1]*aMPC_U_Plan[3,1] + aMat_D[1,1]*aMat_MPC_Q[1,1]*(aMPC_Y_Pred[3,1]-aMPC_Y_Ref[3,1]) + aMat_B[1,1]*aMPC_Lambda[3,1]+aMat_B[2,1]*aMPC_Lambda[3,2]+aMat_B[3,1]*aMPC_Lambda[3,3]+aMat_B[4,1]*aMPC_Lambda[3,4]+aMat_B[5,1]*aMPC_Lambda[3,5]+aMat_B[6,1]*aMPC_Lambda[3,6]+aMat_B[7,1]*aMPC_Lambda[3,7]+aMat_B[8,1]*aMPC_Lambda[3,8];
aMPC_U_Plan[3,1] := aMPC_U_Plan[3,1] - rMPC_StepSize_Alpha*aMPC_Grad_U[3,1];
IF aMPC_U_Plan[3,1] < rMPC_U_Min_Nm THEN aMPC_U_Plan[3,1] := rMPC_U_Min_Nm; END_IF;
IF aMPC_U_Plan[3,1] > rMPC_U_Max_Nm THEN aMPC_U_Plan[3,1] := rMPC_U_Max_Nm; END_IF;
aMPC_Grad_U[3,2] := aMat_MPC_R[2,2]*aMPC_U_Plan[3,2] + aMat_D[2,2]*aMat_MPC_Q[2,2]*(aMPC_Y_Pred[3,2]-aMPC_Y_Ref[3,2]) + aMat_B[1,2]*aMPC_Lambda[3,1]+aMat_B[2,2]*aMPC_Lambda[3,2]+aMat_B[3,2]*aMPC_Lambda[3,3]+aMat_B[4,2]*aMPC_Lambda[3,4]+aMat_B[5,2]*aMPC_Lambda[3,5]+aMat_B[6,2]*aMPC_Lambda[3,6]+aMat_B[7,2]*aMPC_Lambda[3,7]+aMat_B[8,2]*aMPC_Lambda[3,8];
aMPC_U_Plan[3,2] := aMPC_U_Plan[3,2] - rMPC_StepSize_Alpha*aMPC_Grad_U[3,2];
IF aMPC_U_Plan[3,2] < rMPC_U_Min_Nm THEN aMPC_U_Plan[3,2] := rMPC_U_Min_Nm; END_IF;
IF aMPC_U_Plan[3,2] > rMPC_U_Max_Nm THEN aMPC_U_Plan[3,2] := rMPC_U_Max_Nm; END_IF;
aMPC_Grad_U[3,3] := aMat_MPC_R[3,3]*aMPC_U_Plan[3,3] + aMat_D[3,3]*aMat_MPC_Q[3,3]*(aMPC_Y_Pred[3,3]-aMPC_Y_Ref[3,3]) + aMat_B[1,3]*aMPC_Lambda[3,1]+aMat_B[2,3]*aMPC_Lambda[3,2]+aMat_B[3,3]*aMPC_Lambda[3,3]+aMat_B[4,3]*aMPC_Lambda[3,4]+aMat_B[5,3]*aMPC_Lambda[3,5]+aMat_B[6,3]*aMPC_Lambda[3,6]+aMat_B[7,3]*aMPC_Lambda[3,7]+aMat_B[8,3]*aMPC_Lambda[3,8];
aMPC_U_Plan[3,3] := aMPC_U_Plan[3,3] - rMPC_StepSize_Alpha*aMPC_Grad_U[3,3];
IF aMPC_U_Plan[3,3] < rMPC_U_Min_Nm THEN aMPC_U_Plan[3,3] := rMPC_U_Min_Nm; END_IF;
IF aMPC_U_Plan[3,3] > rMPC_U_Max_Nm THEN aMPC_U_Plan[3,3] := rMPC_U_Max_Nm; END_IF;
aMPC_Grad_U[3,4] := aMat_MPC_R[4,4]*aMPC_U_Plan[3,4] + aMat_D[4,4]*aMat_MPC_Q[4,4]*(aMPC_Y_Pred[3,4]-aMPC_Y_Ref[3,4]) + aMat_B[1,4]*aMPC_Lambda[3,1]+aMat_B[2,4]*aMPC_Lambda[3,2]+aMat_B[3,4]*aMPC_Lambda[3,3]+aMat_B[4,4]*aMPC_Lambda[3,4]+aMat_B[5,4]*aMPC_Lambda[3,5]+aMat_B[6,4]*aMPC_Lambda[3,6]+aMat_B[7,4]*aMPC_Lambda[3,7]+aMat_B[8,4]*aMPC_Lambda[3,8];
aMPC_U_Plan[3,4] := aMPC_U_Plan[3,4] - rMPC_StepSize_Alpha*aMPC_Grad_U[3,4];
IF aMPC_U_Plan[3,4] < rMPC_U_Min_Nm THEN aMPC_U_Plan[3,4] := rMPC_U_Min_Nm; END_IF;
IF aMPC_U_Plan[3,4] > rMPC_U_Max_Nm THEN aMPC_U_Plan[3,4] := rMPC_U_Max_Nm; END_IF;
aMPC_Grad_U[3,5] := aMat_MPC_R[5,5]*aMPC_U_Plan[3,5] + aMat_D[5,5]*aMat_MPC_Q[5,5]*(aMPC_Y_Pred[3,5]-aMPC_Y_Ref[3,5]) + aMat_B[1,5]*aMPC_Lambda[3,1]+aMat_B[2,5]*aMPC_Lambda[3,2]+aMat_B[3,5]*aMPC_Lambda[3,3]+aMat_B[4,5]*aMPC_Lambda[3,4]+aMat_B[5,5]*aMPC_Lambda[3,5]+aMat_B[6,5]*aMPC_Lambda[3,6]+aMat_B[7,5]*aMPC_Lambda[3,7]+aMat_B[8,5]*aMPC_Lambda[3,8];
aMPC_U_Plan[3,5] := aMPC_U_Plan[3,5] - rMPC_StepSize_Alpha*aMPC_Grad_U[3,5];
IF aMPC_U_Plan[3,5] < rMPC_U_Min_Nm THEN aMPC_U_Plan[3,5] := rMPC_U_Min_Nm; END_IF;
IF aMPC_U_Plan[3,5] > rMPC_U_Max_Nm THEN aMPC_U_Plan[3,5] := rMPC_U_Max_Nm; END_IF;
aMPC_Grad_U[3,6] := aMat_MPC_R[6,6]*aMPC_U_Plan[3,6] + aMat_D[6,6]*aMat_MPC_Q[6,6]*(aMPC_Y_Pred[3,6]-aMPC_Y_Ref[3,6]) + aMat_B[1,6]*aMPC_Lambda[3,1]+aMat_B[2,6]*aMPC_Lambda[3,2]+aMat_B[3,6]*aMPC_Lambda[3,3]+aMat_B[4,6]*aMPC_Lambda[3,4]+aMat_B[5,6]*aMPC_Lambda[3,5]+aMat_B[6,6]*aMPC_Lambda[3,6]+aMat_B[7,6]*aMPC_Lambda[3,7]+aMat_B[8,6]*aMPC_Lambda[3,8];
aMPC_U_Plan[3,6] := aMPC_U_Plan[3,6] - rMPC_StepSize_Alpha*aMPC_Grad_U[3,6];
IF aMPC_U_Plan[3,6] < rMPC_U_Min_Nm THEN aMPC_U_Plan[3,6] := rMPC_U_Min_Nm; END_IF;
IF aMPC_U_Plan[3,6] > rMPC_U_Max_Nm THEN aMPC_U_Plan[3,6] := rMPC_U_Max_Nm; END_IF;
aMPC_Grad_U[3,7] := aMat_MPC_R[7,7]*aMPC_U_Plan[3,7] + aMat_D[7,7]*aMat_MPC_Q[7,7]*(aMPC_Y_Pred[3,7]-aMPC_Y_Ref[3,7]) + aMat_B[1,7]*aMPC_Lambda[3,1]+aMat_B[2,7]*aMPC_Lambda[3,2]+aMat_B[3,7]*aMPC_Lambda[3,3]+aMat_B[4,7]*aMPC_Lambda[3,4]+aMat_B[5,7]*aMPC_Lambda[3,5]+aMat_B[6,7]*aMPC_Lambda[3,6]+aMat_B[7,7]*aMPC_Lambda[3,7]+aMat_B[8,7]*aMPC_Lambda[3,8];
aMPC_U_Plan[3,7] := aMPC_U_Plan[3,7] - rMPC_StepSize_Alpha*aMPC_Grad_U[3,7];
IF aMPC_U_Plan[3,7] < rMPC_U_Min_Nm THEN aMPC_U_Plan[3,7] := rMPC_U_Min_Nm; END_IF;
IF aMPC_U_Plan[3,7] > rMPC_U_Max_Nm THEN aMPC_U_Plan[3,7] := rMPC_U_Max_Nm; END_IF;
aMPC_Grad_U[3,8] := aMat_MPC_R[8,8]*aMPC_U_Plan[3,8] + aMat_D[8,8]*aMat_MPC_Q[8,8]*(aMPC_Y_Pred[3,8]-aMPC_Y_Ref[3,8]) + aMat_B[1,8]*aMPC_Lambda[3,1]+aMat_B[2,8]*aMPC_Lambda[3,2]+aMat_B[3,8]*aMPC_Lambda[3,3]+aMat_B[4,8]*aMPC_Lambda[3,4]+aMat_B[5,8]*aMPC_Lambda[3,5]+aMat_B[6,8]*aMPC_Lambda[3,6]+aMat_B[7,8]*aMPC_Lambda[3,7]+aMat_B[8,8]*aMPC_Lambda[3,8];
aMPC_U_Plan[3,8] := aMPC_U_Plan[3,8] - rMPC_StepSize_Alpha*aMPC_Grad_U[3,8];
IF aMPC_U_Plan[3,8] < rMPC_U_Min_Nm THEN aMPC_U_Plan[3,8] := rMPC_U_Min_Nm; END_IF;
IF aMPC_U_Plan[3,8] > rMPC_U_Max_Nm THEN aMPC_U_Plan[3,8] := rMPC_U_Max_Nm; END_IF;
aMPC_Grad_U[4,1] := aMat_MPC_R[1,1]*aMPC_U_Plan[4,1] + aMat_D[1,1]*aMat_MPC_Q[1,1]*(aMPC_Y_Pred[4,1]-aMPC_Y_Ref[4,1]) + aMat_B[1,1]*aMPC_Lambda[4,1]+aMat_B[2,1]*aMPC_Lambda[4,2]+aMat_B[3,1]*aMPC_Lambda[4,3]+aMat_B[4,1]*aMPC_Lambda[4,4]+aMat_B[5,1]*aMPC_Lambda[4,5]+aMat_B[6,1]*aMPC_Lambda[4,6]+aMat_B[7,1]*aMPC_Lambda[4,7]+aMat_B[8,1]*aMPC_Lambda[4,8];
aMPC_U_Plan[4,1] := aMPC_U_Plan[4,1] - rMPC_StepSize_Alpha*aMPC_Grad_U[4,1];
IF aMPC_U_Plan[4,1] < rMPC_U_Min_Nm THEN aMPC_U_Plan[4,1] := rMPC_U_Min_Nm; END_IF;
IF aMPC_U_Plan[4,1] > rMPC_U_Max_Nm THEN aMPC_U_Plan[4,1] := rMPC_U_Max_Nm; END_IF;
aMPC_Grad_U[4,2] := aMat_MPC_R[2,2]*aMPC_U_Plan[4,2] + aMat_D[2,2]*aMat_MPC_Q[2,2]*(aMPC_Y_Pred[4,2]-aMPC_Y_Ref[4,2]) + aMat_B[1,2]*aMPC_Lambda[4,1]+aMat_B[2,2]*aMPC_Lambda[4,2]+aMat_B[3,2]*aMPC_Lambda[4,3]+aMat_B[4,2]*aMPC_Lambda[4,4]+aMat_B[5,2]*aMPC_Lambda[4,5]+aMat_B[6,2]*aMPC_Lambda[4,6]+aMat_B[7,2]*aMPC_Lambda[4,7]+aMat_B[8,2]*aMPC_Lambda[4,8];
aMPC_U_Plan[4,2] := aMPC_U_Plan[4,2] - rMPC_StepSize_Alpha*aMPC_Grad_U[4,2];
IF aMPC_U_Plan[4,2] < rMPC_U_Min_Nm THEN aMPC_U_Plan[4,2] := rMPC_U_Min_Nm; END_IF;
IF aMPC_U_Plan[4,2] > rMPC_U_Max_Nm THEN aMPC_U_Plan[4,2] := rMPC_U_Max_Nm; END_IF;
aMPC_Grad_U[4,3] := aMat_MPC_R[3,3]*aMPC_U_Plan[4,3] + aMat_D[3,3]*aMat_MPC_Q[3,3]*(aMPC_Y_Pred[4,3]-aMPC_Y_Ref[4,3]) + aMat_B[1,3]*aMPC_Lambda[4,1]+aMat_B[2,3]*aMPC_Lambda[4,2]+aMat_B[3,3]*aMPC_Lambda[4,3]+aMat_B[4,3]*aMPC_Lambda[4,4]+aMat_B[5,3]*aMPC_Lambda[4,5]+aMat_B[6,3]*aMPC_Lambda[4,6]+aMat_B[7,3]*aMPC_Lambda[4,7]+aMat_B[8,3]*aMPC_Lambda[4,8];
aMPC_U_Plan[4,3] := aMPC_U_Plan[4,3] - rMPC_StepSize_Alpha*aMPC_Grad_U[4,3];
IF aMPC_U_Plan[4,3] < rMPC_U_Min_Nm THEN aMPC_U_Plan[4,3] := rMPC_U_Min_Nm; END_IF;
IF aMPC_U_Plan[4,3] > rMPC_U_Max_Nm THEN aMPC_U_Plan[4,3] := rMPC_U_Max_Nm; END_IF;
aMPC_Grad_U[4,4] := aMat_MPC_R[4,4]*aMPC_U_Plan[4,4] + aMat_D[4,4]*aMat_MPC_Q[4,4]*(aMPC_Y_Pred[4,4]-aMPC_Y_Ref[4,4]) + aMat_B[1,4]*aMPC_Lambda[4,1]+aMat_B[2,4]*aMPC_Lambda[4,2]+aMat_B[3,4]*aMPC_Lambda[4,3]+aMat_B[4,4]*aMPC_Lambda[4,4]+aMat_B[5,4]*aMPC_Lambda[4,5]+aMat_B[6,4]*aMPC_Lambda[4,6]+aMat_B[7,4]*aMPC_Lambda[4,7]+aMat_B[8,4]*aMPC_Lambda[4,8];
aMPC_U_Plan[4,4] := aMPC_U_Plan[4,4] - rMPC_StepSize_Alpha*aMPC_Grad_U[4,4];
IF aMPC_U_Plan[4,4] < rMPC_U_Min_Nm THEN aMPC_U_Plan[4,4] := rMPC_U_Min_Nm; END_IF;
IF aMPC_U_Plan[4,4] > rMPC_U_Max_Nm THEN aMPC_U_Plan[4,4] := rMPC_U_Max_Nm; END_IF;
aMPC_Grad_U[4,5] := aMat_MPC_R[5,5]*aMPC_U_Plan[4,5] + aMat_D[5,5]*aMat_MPC_Q[5,5]*(aMPC_Y_Pred[4,5]-aMPC_Y_Ref[4,5]) + aMat_B[1,5]*aMPC_Lambda[4,1]+aMat_B[2,5]*aMPC_Lambda[4,2]+aMat_B[3,5]*aMPC_Lambda[4,3]+aMat_B[4,5]*aMPC_Lambda[4,4]+aMat_B[5,5]*aMPC_Lambda[4,5]+aMat_B[6,5]*aMPC_Lambda[4,6]+aMat_B[7,5]*aMPC_Lambda[4,7]+aMat_B[8,5]*aMPC_Lambda[4,8];
aMPC_U_Plan[4,5] := aMPC_U_Plan[4,5] - rMPC_StepSize_Alpha*aMPC_Grad_U[4,5];
IF aMPC_U_Plan[4,5] < rMPC_U_Min_Nm THEN aMPC_U_Plan[4,5] := rMPC_U_Min_Nm; END_IF;
IF aMPC_U_Plan[4,5] > rMPC_U_Max_Nm THEN aMPC_U_Plan[4,5] := rMPC_U_Max_Nm; END_IF;
aMPC_Grad_U[4,6] := aMat_MPC_R[6,6]*aMPC_U_Plan[4,6] + aMat_D[6,6]*aMat_MPC_Q[6,6]*(aMPC_Y_Pred[4,6]-aMPC_Y_Ref[4,6]) + aMat_B[1,6]*aMPC_Lambda[4,1]+aMat_B[2,6]*aMPC_Lambda[4,2]+aMat_B[3,6]*aMPC_Lambda[4,3]+aMat_B[4,6]*aMPC_Lambda[4,4]+aMat_B[5,6]*aMPC_Lambda[4,5]+aMat_B[6,6]*aMPC_Lambda[4,6]+aMat_B[7,6]*aMPC_Lambda[4,7]+aMat_B[8,6]*aMPC_Lambda[4,8];
aMPC_U_Plan[4,6] := aMPC_U_Plan[4,6] - rMPC_StepSize_Alpha*aMPC_Grad_U[4,6];
IF aMPC_U_Plan[4,6] < rMPC_U_Min_Nm THEN aMPC_U_Plan[4,6] := rMPC_U_Min_Nm; END_IF;
IF aMPC_U_Plan[4,6] > rMPC_U_Max_Nm THEN aMPC_U_Plan[4,6] := rMPC_U_Max_Nm; END_IF;
aMPC_Grad_U[4,7] := aMat_MPC_R[7,7]*aMPC_U_Plan[4,7] + aMat_D[7,7]*aMat_MPC_Q[7,7]*(aMPC_Y_Pred[4,7]-aMPC_Y_Ref[4,7]) + aMat_B[1,7]*aMPC_Lambda[4,1]+aMat_B[2,7]*aMPC_Lambda[4,2]+aMat_B[3,7]*aMPC_Lambda[4,3]+aMat_B[4,7]*aMPC_Lambda[4,4]+aMat_B[5,7]*aMPC_Lambda[4,5]+aMat_B[6,7]*aMPC_Lambda[4,6]+aMat_B[7,7]*aMPC_Lambda[4,7]+aMat_B[8,7]*aMPC_Lambda[4,8];
aMPC_U_Plan[4,7] := aMPC_U_Plan[4,7] - rMPC_StepSize_Alpha*aMPC_Grad_U[4,7];
IF aMPC_U_Plan[4,7] < rMPC_U_Min_Nm THEN aMPC_U_Plan[4,7] := rMPC_U_Min_Nm; END_IF;
IF aMPC_U_Plan[4,7] > rMPC_U_Max_Nm THEN aMPC_U_Plan[4,7] := rMPC_U_Max_Nm; END_IF;
aMPC_Grad_U[4,8] := aMat_MPC_R[8,8]*aMPC_U_Plan[4,8] + aMat_D[8,8]*aMat_MPC_Q[8,8]*(aMPC_Y_Pred[4,8]-aMPC_Y_Ref[4,8]) + aMat_B[1,8]*aMPC_Lambda[4,1]+aMat_B[2,8]*aMPC_Lambda[4,2]+aMat_B[3,8]*aMPC_Lambda[4,3]+aMat_B[4,8]*aMPC_Lambda[4,4]+aMat_B[5,8]*aMPC_Lambda[4,5]+aMat_B[6,8]*aMPC_Lambda[4,6]+aMat_B[7,8]*aMPC_Lambda[4,7]+aMat_B[8,8]*aMPC_Lambda[4,8];
aMPC_U_Plan[4,8] := aMPC_U_Plan[4,8] - rMPC_StepSize_Alpha*aMPC_Grad_U[4,8];
IF aMPC_U_Plan[4,8] < rMPC_U_Min_Nm THEN aMPC_U_Plan[4,8] := rMPC_U_Min_Nm; END_IF;
IF aMPC_U_Plan[4,8] > rMPC_U_Max_Nm THEN aMPC_U_Plan[4,8] := rMPC_U_Max_Nm; END_IF;
aMPC_Grad_U[5,1] := aMat_MPC_R[1,1]*aMPC_U_Plan[5,1] + aMat_D[1,1]*aMat_MPC_Q[1,1]*(aMPC_Y_Pred[5,1]-aMPC_Y_Ref[5,1]) + aMat_B[1,1]*aMPC_Lambda[5,1]+aMat_B[2,1]*aMPC_Lambda[5,2]+aMat_B[3,1]*aMPC_Lambda[5,3]+aMat_B[4,1]*aMPC_Lambda[5,4]+aMat_B[5,1]*aMPC_Lambda[5,5]+aMat_B[6,1]*aMPC_Lambda[5,6]+aMat_B[7,1]*aMPC_Lambda[5,7]+aMat_B[8,1]*aMPC_Lambda[5,8];
aMPC_U_Plan[5,1] := aMPC_U_Plan[5,1] - rMPC_StepSize_Alpha*aMPC_Grad_U[5,1];
IF aMPC_U_Plan[5,1] < rMPC_U_Min_Nm THEN aMPC_U_Plan[5,1] := rMPC_U_Min_Nm; END_IF;
IF aMPC_U_Plan[5,1] > rMPC_U_Max_Nm THEN aMPC_U_Plan[5,1] := rMPC_U_Max_Nm; END_IF;
aMPC_Grad_U[5,2] := aMat_MPC_R[2,2]*aMPC_U_Plan[5,2] + aMat_D[2,2]*aMat_MPC_Q[2,2]*(aMPC_Y_Pred[5,2]-aMPC_Y_Ref[5,2]) + aMat_B[1,2]*aMPC_Lambda[5,1]+aMat_B[2,2]*aMPC_Lambda[5,2]+aMat_B[3,2]*aMPC_Lambda[5,3]+aMat_B[4,2]*aMPC_Lambda[5,4]+aMat_B[5,2]*aMPC_Lambda[5,5]+aMat_B[6,2]*aMPC_Lambda[5,6]+aMat_B[7,2]*aMPC_Lambda[5,7]+aMat_B[8,2]*aMPC_Lambda[5,8];
aMPC_U_Plan[5,2] := aMPC_U_Plan[5,2] - rMPC_StepSize_Alpha*aMPC_Grad_U[5,2];
IF aMPC_U_Plan[5,2] < rMPC_U_Min_Nm THEN aMPC_U_Plan[5,2] := rMPC_U_Min_Nm; END_IF;
IF aMPC_U_Plan[5,2] > rMPC_U_Max_Nm THEN aMPC_U_Plan[5,2] := rMPC_U_Max_Nm; END_IF;
aMPC_Grad_U[5,3] := aMat_MPC_R[3,3]*aMPC_U_Plan[5,3] + aMat_D[3,3]*aMat_MPC_Q[3,3]*(aMPC_Y_Pred[5,3]-aMPC_Y_Ref[5,3]) + aMat_B[1,3]*aMPC_Lambda[5,1]+aMat_B[2,3]*aMPC_Lambda[5,2]+aMat_B[3,3]*aMPC_Lambda[5,3]+aMat_B[4,3]*aMPC_Lambda[5,4]+aMat_B[5,3]*aMPC_Lambda[5,5]+aMat_B[6,3]*aMPC_Lambda[5,6]+aMat_B[7,3]*aMPC_Lambda[5,7]+aMat_B[8,3]*aMPC_Lambda[5,8];
aMPC_U_Plan[5,3] := aMPC_U_Plan[5,3] - rMPC_StepSize_Alpha*aMPC_Grad_U[5,3];
IF aMPC_U_Plan[5,3] < rMPC_U_Min_Nm THEN aMPC_U_Plan[5,3] := rMPC_U_Min_Nm; END_IF;
IF aMPC_U_Plan[5,3] > rMPC_U_Max_Nm THEN aMPC_U_Plan[5,3] := rMPC_U_Max_Nm; END_IF;
aMPC_Grad_U[5,4] := aMat_MPC_R[4,4]*aMPC_U_Plan[5,4] + aMat_D[4,4]*aMat_MPC_Q[4,4]*(aMPC_Y_Pred[5,4]-aMPC_Y_Ref[5,4]) + aMat_B[1,4]*aMPC_Lambda[5,1]+aMat_B[2,4]*aMPC_Lambda[5,2]+aMat_B[3,4]*aMPC_Lambda[5,3]+aMat_B[4,4]*aMPC_Lambda[5,4]+aMat_B[5,4]*aMPC_Lambda[5,5]+aMat_B[6,4]*aMPC_Lambda[5,6]+aMat_B[7,4]*aMPC_Lambda[5,7]+aMat_B[8,4]*aMPC_Lambda[5,8];
aMPC_U_Plan[5,4] := aMPC_U_Plan[5,4] - rMPC_StepSize_Alpha*aMPC_Grad_U[5,4];
IF aMPC_U_Plan[5,4] < rMPC_U_Min_Nm THEN aMPC_U_Plan[5,4] := rMPC_U_Min_Nm; END_IF;
IF aMPC_U_Plan[5,4] > rMPC_U_Max_Nm THEN aMPC_U_Plan[5,4] := rMPC_U_Max_Nm; END_IF;
aMPC_Grad_U[5,5] := aMat_MPC_R[5,5]*aMPC_U_Plan[5,5] + aMat_D[5,5]*aMat_MPC_Q[5,5]*(aMPC_Y_Pred[5,5]-aMPC_Y_Ref[5,5]) + aMat_B[1,5]*aMPC_Lambda[5,1]+aMat_B[2,5]*aMPC_Lambda[5,2]+aMat_B[3,5]*aMPC_Lambda[5,3]+aMat_B[4,5]*aMPC_Lambda[5,4]+aMat_B[5,5]*aMPC_Lambda[5,5]+aMat_B[6,5]*aMPC_Lambda[5,6]+aMat_B[7,5]*aMPC_Lambda[5,7]+aMat_B[8,5]*aMPC_Lambda[5,8];
aMPC_U_Plan[5,5] := aMPC_U_Plan[5,5] - rMPC_StepSize_Alpha*aMPC_Grad_U[5,5];
IF aMPC_U_Plan[5,5] < rMPC_U_Min_Nm THEN aMPC_U_Plan[5,5] := rMPC_U_Min_Nm; END_IF;
IF aMPC_U_Plan[5,5] > rMPC_U_Max_Nm THEN aMPC_U_Plan[5,5] := rMPC_U_Max_Nm; END_IF;
aMPC_Grad_U[5,6] := aMat_MPC_R[6,6]*aMPC_U_Plan[5,6] + aMat_D[6,6]*aMat_MPC_Q[6,6]*(aMPC_Y_Pred[5,6]-aMPC_Y_Ref[5,6]) + aMat_B[1,6]*aMPC_Lambda[5,1]+aMat_B[2,6]*aMPC_Lambda[5,2]+aMat_B[3,6]*aMPC_Lambda[5,3]+aMat_B[4,6]*aMPC_Lambda[5,4]+aMat_B[5,6]*aMPC_Lambda[5,5]+aMat_B[6,6]*aMPC_Lambda[5,6]+aMat_B[7,6]*aMPC_Lambda[5,7]+aMat_B[8,6]*aMPC_Lambda[5,8];
aMPC_U_Plan[5,6] := aMPC_U_Plan[5,6] - rMPC_StepSize_Alpha*aMPC_Grad_U[5,6];
IF aMPC_U_Plan[5,6] < rMPC_U_Min_Nm THEN aMPC_U_Plan[5,6] := rMPC_U_Min_Nm; END_IF;
IF aMPC_U_Plan[5,6] > rMPC_U_Max_Nm THEN aMPC_U_Plan[5,6] := rMPC_U_Max_Nm; END_IF;
aMPC_Grad_U[5,7] := aMat_MPC_R[7,7]*aMPC_U_Plan[5,7] + aMat_D[7,7]*aMat_MPC_Q[7,7]*(aMPC_Y_Pred[5,7]-aMPC_Y_Ref[5,7]) + aMat_B[1,7]*aMPC_Lambda[5,1]+aMat_B[2,7]*aMPC_Lambda[5,2]+aMat_B[3,7]*aMPC_Lambda[5,3]+aMat_B[4,7]*aMPC_Lambda[5,4]+aMat_B[5,7]*aMPC_Lambda[5,5]+aMat_B[6,7]*aMPC_Lambda[5,6]+aMat_B[7,7]*aMPC_Lambda[5,7]+aMat_B[8,7]*aMPC_Lambda[5,8];
aMPC_U_Plan[5,7] := aMPC_U_Plan[5,7] - rMPC_StepSize_Alpha*aMPC_Grad_U[5,7];
IF aMPC_U_Plan[5,7] < rMPC_U_Min_Nm THEN aMPC_U_Plan[5,7] := rMPC_U_Min_Nm; END_IF;
IF aMPC_U_Plan[5,7] > rMPC_U_Max_Nm THEN aMPC_U_Plan[5,7] := rMPC_U_Max_Nm; END_IF;
aMPC_Grad_U[5,8] := aMat_MPC_R[8,8]*aMPC_U_Plan[5,8] + aMat_D[8,8]*aMat_MPC_Q[8,8]*(aMPC_Y_Pred[5,8]-aMPC_Y_Ref[5,8]) + aMat_B[1,8]*aMPC_Lambda[5,1]+aMat_B[2,8]*aMPC_Lambda[5,2]+aMat_B[3,8]*aMPC_Lambda[5,3]+aMat_B[4,8]*aMPC_Lambda[5,4]+aMat_B[5,8]*aMPC_Lambda[5,5]+aMat_B[6,8]*aMPC_Lambda[5,6]+aMat_B[7,8]*aMPC_Lambda[5,7]+aMat_B[8,8]*aMPC_Lambda[5,8];
aMPC_U_Plan[5,8] := aMPC_U_Plan[5,8] - rMPC_StepSize_Alpha*aMPC_Grad_U[5,8];
IF aMPC_U_Plan[5,8] < rMPC_U_Min_Nm THEN aMPC_U_Plan[5,8] := rMPC_U_Min_Nm; END_IF;
IF aMPC_U_Plan[5,8] > rMPC_U_Max_Nm THEN aMPC_U_Plan[5,8] := rMPC_U_Max_Nm; END_IF;
aMPC_Grad_U[6,1] := aMat_MPC_R[1,1]*aMPC_U_Plan[6,1] + aMat_D[1,1]*aMat_MPC_Q[1,1]*(aMPC_Y_Pred[6,1]-aMPC_Y_Ref[6,1]) + aMat_B[1,1]*aMPC_Lambda[6,1]+aMat_B[2,1]*aMPC_Lambda[6,2]+aMat_B[3,1]*aMPC_Lambda[6,3]+aMat_B[4,1]*aMPC_Lambda[6,4]+aMat_B[5,1]*aMPC_Lambda[6,5]+aMat_B[6,1]*aMPC_Lambda[6,6]+aMat_B[7,1]*aMPC_Lambda[6,7]+aMat_B[8,1]*aMPC_Lambda[6,8];
aMPC_U_Plan[6,1] := aMPC_U_Plan[6,1] - rMPC_StepSize_Alpha*aMPC_Grad_U[6,1];
IF aMPC_U_Plan[6,1] < rMPC_U_Min_Nm THEN aMPC_U_Plan[6,1] := rMPC_U_Min_Nm; END_IF;
IF aMPC_U_Plan[6,1] > rMPC_U_Max_Nm THEN aMPC_U_Plan[6,1] := rMPC_U_Max_Nm; END_IF;
aMPC_Grad_U[6,2] := aMat_MPC_R[2,2]*aMPC_U_Plan[6,2] + aMat_D[2,2]*aMat_MPC_Q[2,2]*(aMPC_Y_Pred[6,2]-aMPC_Y_Ref[6,2]) + aMat_B[1,2]*aMPC_Lambda[6,1]+aMat_B[2,2]*aMPC_Lambda[6,2]+aMat_B[3,2]*aMPC_Lambda[6,3]+aMat_B[4,2]*aMPC_Lambda[6,4]+aMat_B[5,2]*aMPC_Lambda[6,5]+aMat_B[6,2]*aMPC_Lambda[6,6]+aMat_B[7,2]*aMPC_Lambda[6,7]+aMat_B[8,2]*aMPC_Lambda[6,8];
aMPC_U_Plan[6,2] := aMPC_U_Plan[6,2] - rMPC_StepSize_Alpha*aMPC_Grad_U[6,2];
IF aMPC_U_Plan[6,2] < rMPC_U_Min_Nm THEN aMPC_U_Plan[6,2] := rMPC_U_Min_Nm; END_IF;
IF aMPC_U_Plan[6,2] > rMPC_U_Max_Nm THEN aMPC_U_Plan[6,2] := rMPC_U_Max_Nm; END_IF;
aMPC_Grad_U[6,3] := aMat_MPC_R[3,3]*aMPC_U_Plan[6,3] + aMat_D[3,3]*aMat_MPC_Q[3,3]*(aMPC_Y_Pred[6,3]-aMPC_Y_Ref[6,3]) + aMat_B[1,3]*aMPC_Lambda[6,1]+aMat_B[2,3]*aMPC_Lambda[6,2]+aMat_B[3,3]*aMPC_Lambda[6,3]+aMat_B[4,3]*aMPC_Lambda[6,4]+aMat_B[5,3]*aMPC_Lambda[6,5]+aMat_B[6,3]*aMPC_Lambda[6,6]+aMat_B[7,3]*aMPC_Lambda[6,7]+aMat_B[8,3]*aMPC_Lambda[6,8];
aMPC_U_Plan[6,3] := aMPC_U_Plan[6,3] - rMPC_StepSize_Alpha*aMPC_Grad_U[6,3];
IF aMPC_U_Plan[6,3] < rMPC_U_Min_Nm THEN aMPC_U_Plan[6,3] := rMPC_U_Min_Nm; END_IF;
IF aMPC_U_Plan[6,3] > rMPC_U_Max_Nm THEN aMPC_U_Plan[6,3] := rMPC_U_Max_Nm; END_IF;
aMPC_Grad_U[6,4] := aMat_MPC_R[4,4]*aMPC_U_Plan[6,4] + aMat_D[4,4]*aMat_MPC_Q[4,4]*(aMPC_Y_Pred[6,4]-aMPC_Y_Ref[6,4]) + aMat_B[1,4]*aMPC_Lambda[6,1]+aMat_B[2,4]*aMPC_Lambda[6,2]+aMat_B[3,4]*aMPC_Lambda[6,3]+aMat_B[4,4]*aMPC_Lambda[6,4]+aMat_B[5,4]*aMPC_Lambda[6,5]+aMat_B[6,4]*aMPC_Lambda[6,6]+aMat_B[7,4]*aMPC_Lambda[6,7]+aMat_B[8,4]*aMPC_Lambda[6,8];
aMPC_U_Plan[6,4] := aMPC_U_Plan[6,4] - rMPC_StepSize_Alpha*aMPC_Grad_U[6,4];
IF aMPC_U_Plan[6,4] < rMPC_U_Min_Nm THEN aMPC_U_Plan[6,4] := rMPC_U_Min_Nm; END_IF;
IF aMPC_U_Plan[6,4] > rMPC_U_Max_Nm THEN aMPC_U_Plan[6,4] := rMPC_U_Max_Nm; END_IF;
aMPC_Grad_U[6,5] := aMat_MPC_R[5,5]*aMPC_U_Plan[6,5] + aMat_D[5,5]*aMat_MPC_Q[5,5]*(aMPC_Y_Pred[6,5]-aMPC_Y_Ref[6,5]) + aMat_B[1,5]*aMPC_Lambda[6,1]+aMat_B[2,5]*aMPC_Lambda[6,2]+aMat_B[3,5]*aMPC_Lambda[6,3]+aMat_B[4,5]*aMPC_Lambda[6,4]+aMat_B[5,5]*aMPC_Lambda[6,5]+aMat_B[6,5]*aMPC_Lambda[6,6]+aMat_B[7,5]*aMPC_Lambda[6,7]+aMat_B[8,5]*aMPC_Lambda[6,8];
aMPC_U_Plan[6,5] := aMPC_U_Plan[6,5] - rMPC_StepSize_Alpha*aMPC_Grad_U[6,5];
IF aMPC_U_Plan[6,5] < rMPC_U_Min_Nm THEN aMPC_U_Plan[6,5] := rMPC_U_Min_Nm; END_IF;
IF aMPC_U_Plan[6,5] > rMPC_U_Max_Nm THEN aMPC_U_Plan[6,5] := rMPC_U_Max_Nm; END_IF;
aMPC_Grad_U[6,6] := aMat_MPC_R[6,6]*aMPC_U_Plan[6,6] + aMat_D[6,6]*aMat_MPC_Q[6,6]*(aMPC_Y_Pred[6,6]-aMPC_Y_Ref[6,6]) + aMat_B[1,6]*aMPC_Lambda[6,1]+aMat_B[2,6]*aMPC_Lambda[6,2]+aMat_B[3,6]*aMPC_Lambda[6,3]+aMat_B[4,6]*aMPC_Lambda[6,4]+aMat_B[5,6]*aMPC_Lambda[6,5]+aMat_B[6,6]*aMPC_Lambda[6,6]+aMat_B[7,6]*aMPC_Lambda[6,7]+aMat_B[8,6]*aMPC_Lambda[6,8];
aMPC_U_Plan[6,6] := aMPC_U_Plan[6,6] - rMPC_StepSize_Alpha*aMPC_Grad_U[6,6];
IF aMPC_U_Plan[6,6] < rMPC_U_Min_Nm THEN aMPC_U_Plan[6,6] := rMPC_U_Min_Nm; END_IF;
IF aMPC_U_Plan[6,6] > rMPC_U_Max_Nm THEN aMPC_U_Plan[6,6] := rMPC_U_Max_Nm; END_IF;
aMPC_Grad_U[6,7] := aMat_MPC_R[7,7]*aMPC_U_Plan[6,7] + aMat_D[7,7]*aMat_MPC_Q[7,7]*(aMPC_Y_Pred[6,7]-aMPC_Y_Ref[6,7]) + aMat_B[1,7]*aMPC_Lambda[6,1]+aMat_B[2,7]*aMPC_Lambda[6,2]+aMat_B[3,7]*aMPC_Lambda[6,3]+aMat_B[4,7]*aMPC_Lambda[6,4]+aMat_B[5,7]*aMPC_Lambda[6,5]+aMat_B[6,7]*aMPC_Lambda[6,6]+aMat_B[7,7]*aMPC_Lambda[6,7]+aMat_B[8,7]*aMPC_Lambda[6,8];
aMPC_U_Plan[6,7] := aMPC_U_Plan[6,7] - rMPC_StepSize_Alpha*aMPC_Grad_U[6,7];
IF aMPC_U_Plan[6,7] < rMPC_U_Min_Nm THEN aMPC_U_Plan[6,7] := rMPC_U_Min_Nm; END_IF;
IF aMPC_U_Plan[6,7] > rMPC_U_Max_Nm THEN aMPC_U_Plan[6,7] := rMPC_U_Max_Nm; END_IF;
aMPC_Grad_U[6,8] := aMat_MPC_R[8,8]*aMPC_U_Plan[6,8] + aMat_D[8,8]*aMat_MPC_Q[8,8]*(aMPC_Y_Pred[6,8]-aMPC_Y_Ref[6,8]) + aMat_B[1,8]*aMPC_Lambda[6,1]+aMat_B[2,8]*aMPC_Lambda[6,2]+aMat_B[3,8]*aMPC_Lambda[6,3]+aMat_B[4,8]*aMPC_Lambda[6,4]+aMat_B[5,8]*aMPC_Lambda[6,5]+aMat_B[6,8]*aMPC_Lambda[6,6]+aMat_B[7,8]*aMPC_Lambda[6,7]+aMat_B[8,8]*aMPC_Lambda[6,8];
aMPC_U_Plan[6,8] := aMPC_U_Plan[6,8] - rMPC_StepSize_Alpha*aMPC_Grad_U[6,8];
IF aMPC_U_Plan[6,8] < rMPC_U_Min_Nm THEN aMPC_U_Plan[6,8] := rMPC_U_Min_Nm; END_IF;
IF aMPC_U_Plan[6,8] > rMPC_U_Max_Nm THEN aMPC_U_Plan[6,8] := rMPC_U_Max_Nm; END_IF;
aMPC_Grad_U[7,1] := aMat_MPC_R[1,1]*aMPC_U_Plan[7,1] + aMat_D[1,1]*aMat_MPC_Q[1,1]*(aMPC_Y_Pred[7,1]-aMPC_Y_Ref[7,1]) + aMat_B[1,1]*aMPC_Lambda[7,1]+aMat_B[2,1]*aMPC_Lambda[7,2]+aMat_B[3,1]*aMPC_Lambda[7,3]+aMat_B[4,1]*aMPC_Lambda[7,4]+aMat_B[5,1]*aMPC_Lambda[7,5]+aMat_B[6,1]*aMPC_Lambda[7,6]+aMat_B[7,1]*aMPC_Lambda[7,7]+aMat_B[8,1]*aMPC_Lambda[7,8];
aMPC_U_Plan[7,1] := aMPC_U_Plan[7,1] - rMPC_StepSize_Alpha*aMPC_Grad_U[7,1];
IF aMPC_U_Plan[7,1] < rMPC_U_Min_Nm THEN aMPC_U_Plan[7,1] := rMPC_U_Min_Nm; END_IF;
IF aMPC_U_Plan[7,1] > rMPC_U_Max_Nm THEN aMPC_U_Plan[7,1] := rMPC_U_Max_Nm; END_IF;
aMPC_Grad_U[7,2] := aMat_MPC_R[2,2]*aMPC_U_Plan[7,2] + aMat_D[2,2]*aMat_MPC_Q[2,2]*(aMPC_Y_Pred[7,2]-aMPC_Y_Ref[7,2]) + aMat_B[1,2]*aMPC_Lambda[7,1]+aMat_B[2,2]*aMPC_Lambda[7,2]+aMat_B[3,2]*aMPC_Lambda[7,3]+aMat_B[4,2]*aMPC_Lambda[7,4]+aMat_B[5,2]*aMPC_Lambda[7,5]+aMat_B[6,2]*aMPC_Lambda[7,6]+aMat_B[7,2]*aMPC_Lambda[7,7]+aMat_B[8,2]*aMPC_Lambda[7,8];
aMPC_U_Plan[7,2] := aMPC_U_Plan[7,2] - rMPC_StepSize_Alpha*aMPC_Grad_U[7,2];
IF aMPC_U_Plan[7,2] < rMPC_U_Min_Nm THEN aMPC_U_Plan[7,2] := rMPC_U_Min_Nm; END_IF;
IF aMPC_U_Plan[7,2] > rMPC_U_Max_Nm THEN aMPC_U_Plan[7,2] := rMPC_U_Max_Nm; END_IF;
aMPC_Grad_U[7,3] := aMat_MPC_R[3,3]*aMPC_U_Plan[7,3] + aMat_D[3,3]*aMat_MPC_Q[3,3]*(aMPC_Y_Pred[7,3]-aMPC_Y_Ref[7,3]) + aMat_B[1,3]*aMPC_Lambda[7,1]+aMat_B[2,3]*aMPC_Lambda[7,2]+aMat_B[3,3]*aMPC_Lambda[7,3]+aMat_B[4,3]*aMPC_Lambda[7,4]+aMat_B[5,3]*aMPC_Lambda[7,5]+aMat_B[6,3]*aMPC_Lambda[7,6]+aMat_B[7,3]*aMPC_Lambda[7,7]+aMat_B[8,3]*aMPC_Lambda[7,8];
aMPC_U_Plan[7,3] := aMPC_U_Plan[7,3] - rMPC_StepSize_Alpha*aMPC_Grad_U[7,3];
IF aMPC_U_Plan[7,3] < rMPC_U_Min_Nm THEN aMPC_U_Plan[7,3] := rMPC_U_Min_Nm; END_IF;
IF aMPC_U_Plan[7,3] > rMPC_U_Max_Nm THEN aMPC_U_Plan[7,3] := rMPC_U_Max_Nm; END_IF;
aMPC_Grad_U[7,4] := aMat_MPC_R[4,4]*aMPC_U_Plan[7,4] + aMat_D[4,4]*aMat_MPC_Q[4,4]*(aMPC_Y_Pred[7,4]-aMPC_Y_Ref[7,4]) + aMat_B[1,4]*aMPC_Lambda[7,1]+aMat_B[2,4]*aMPC_Lambda[7,2]+aMat_B[3,4]*aMPC_Lambda[7,3]+aMat_B[4,4]*aMPC_Lambda[7,4]+aMat_B[5,4]*aMPC_Lambda[7,5]+aMat_B[6,4]*aMPC_Lambda[7,6]+aMat_B[7,4]*aMPC_Lambda[7,7]+aMat_B[8,4]*aMPC_Lambda[7,8];
aMPC_U_Plan[7,4] := aMPC_U_Plan[7,4] - rMPC_StepSize_Alpha*aMPC_Grad_U[7,4];
IF aMPC_U_Plan[7,4] < rMPC_U_Min_Nm THEN aMPC_U_Plan[7,4] := rMPC_U_Min_Nm; END_IF;
IF aMPC_U_Plan[7,4] > rMPC_U_Max_Nm THEN aMPC_U_Plan[7,4] := rMPC_U_Max_Nm; END_IF;
aMPC_Grad_U[7,5] := aMat_MPC_R[5,5]*aMPC_U_Plan[7,5] + aMat_D[5,5]*aMat_MPC_Q[5,5]*(aMPC_Y_Pred[7,5]-aMPC_Y_Ref[7,5]) + aMat_B[1,5]*aMPC_Lambda[7,1]+aMat_B[2,5]*aMPC_Lambda[7,2]+aMat_B[3,5]*aMPC_Lambda[7,3]+aMat_B[4,5]*aMPC_Lambda[7,4]+aMat_B[5,5]*aMPC_Lambda[7,5]+aMat_B[6,5]*aMPC_Lambda[7,6]+aMat_B[7,5]*aMPC_Lambda[7,7]+aMat_B[8,5]*aMPC_Lambda[7,8];
aMPC_U_Plan[7,5] := aMPC_U_Plan[7,5] - rMPC_StepSize_Alpha*aMPC_Grad_U[7,5];
IF aMPC_U_Plan[7,5] < rMPC_U_Min_Nm THEN aMPC_U_Plan[7,5] := rMPC_U_Min_Nm; END_IF;
IF aMPC_U_Plan[7,5] > rMPC_U_Max_Nm THEN aMPC_U_Plan[7,5] := rMPC_U_Max_Nm; END_IF;
aMPC_Grad_U[7,6] := aMat_MPC_R[6,6]*aMPC_U_Plan[7,6] + aMat_D[6,6]*aMat_MPC_Q[6,6]*(aMPC_Y_Pred[7,6]-aMPC_Y_Ref[7,6]) + aMat_B[1,6]*aMPC_Lambda[7,1]+aMat_B[2,6]*aMPC_Lambda[7,2]+aMat_B[3,6]*aMPC_Lambda[7,3]+aMat_B[4,6]*aMPC_Lambda[7,4]+aMat_B[5,6]*aMPC_Lambda[7,5]+aMat_B[6,6]*aMPC_Lambda[7,6]+aMat_B[7,6]*aMPC_Lambda[7,7]+aMat_B[8,6]*aMPC_Lambda[7,8];
aMPC_U_Plan[7,6] := aMPC_U_Plan[7,6] - rMPC_StepSize_Alpha*aMPC_Grad_U[7,6];
IF aMPC_U_Plan[7,6] < rMPC_U_Min_Nm THEN aMPC_U_Plan[7,6] := rMPC_U_Min_Nm; END_IF;
IF aMPC_U_Plan[7,6] > rMPC_U_Max_Nm THEN aMPC_U_Plan[7,6] := rMPC_U_Max_Nm; END_IF;
aMPC_Grad_U[7,7] := aMat_MPC_R[7,7]*aMPC_U_Plan[7,7] + aMat_D[7,7]*aMat_MPC_Q[7,7]*(aMPC_Y_Pred[7,7]-aMPC_Y_Ref[7,7]) + aMat_B[1,7]*aMPC_Lambda[7,1]+aMat_B[2,7]*aMPC_Lambda[7,2]+aMat_B[3,7]*aMPC_Lambda[7,3]+aMat_B[4,7]*aMPC_Lambda[7,4]+aMat_B[5,7]*aMPC_Lambda[7,5]+aMat_B[6,7]*aMPC_Lambda[7,6]+aMat_B[7,7]*aMPC_Lambda[7,7]+aMat_B[8,7]*aMPC_Lambda[7,8];
aMPC_U_Plan[7,7] := aMPC_U_Plan[7,7] - rMPC_StepSize_Alpha*aMPC_Grad_U[7,7];
IF aMPC_U_Plan[7,7] < rMPC_U_Min_Nm THEN aMPC_U_Plan[7,7] := rMPC_U_Min_Nm; END_IF;
IF aMPC_U_Plan[7,7] > rMPC_U_Max_Nm THEN aMPC_U_Plan[7,7] := rMPC_U_Max_Nm; END_IF;
aMPC_Grad_U[7,8] := aMat_MPC_R[8,8]*aMPC_U_Plan[7,8] + aMat_D[8,8]*aMat_MPC_Q[8,8]*(aMPC_Y_Pred[7,8]-aMPC_Y_Ref[7,8]) + aMat_B[1,8]*aMPC_Lambda[7,1]+aMat_B[2,8]*aMPC_Lambda[7,2]+aMat_B[3,8]*aMPC_Lambda[7,3]+aMat_B[4,8]*aMPC_Lambda[7,4]+aMat_B[5,8]*aMPC_Lambda[7,5]+aMat_B[6,8]*aMPC_Lambda[7,6]+aMat_B[7,8]*aMPC_Lambda[7,7]+aMat_B[8,8]*aMPC_Lambda[7,8];
aMPC_U_Plan[7,8] := aMPC_U_Plan[7,8] - rMPC_StepSize_Alpha*aMPC_Grad_U[7,8];
IF aMPC_U_Plan[7,8] < rMPC_U_Min_Nm THEN aMPC_U_Plan[7,8] := rMPC_U_Min_Nm; END_IF;
IF aMPC_U_Plan[7,8] > rMPC_U_Max_Nm THEN aMPC_U_Plan[7,8] := rMPC_U_Max_Nm; END_IF;
aMPC_Grad_U[8,1] := aMat_MPC_R[1,1]*aMPC_U_Plan[8,1] + aMat_D[1,1]*aMat_MPC_Q[1,1]*(aMPC_Y_Pred[8,1]-aMPC_Y_Ref[8,1]) + aMat_B[1,1]*aMPC_Lambda[8,1]+aMat_B[2,1]*aMPC_Lambda[8,2]+aMat_B[3,1]*aMPC_Lambda[8,3]+aMat_B[4,1]*aMPC_Lambda[8,4]+aMat_B[5,1]*aMPC_Lambda[8,5]+aMat_B[6,1]*aMPC_Lambda[8,6]+aMat_B[7,1]*aMPC_Lambda[8,7]+aMat_B[8,1]*aMPC_Lambda[8,8];
aMPC_U_Plan[8,1] := aMPC_U_Plan[8,1] - rMPC_StepSize_Alpha*aMPC_Grad_U[8,1];
IF aMPC_U_Plan[8,1] < rMPC_U_Min_Nm THEN aMPC_U_Plan[8,1] := rMPC_U_Min_Nm; END_IF;
IF aMPC_U_Plan[8,1] > rMPC_U_Max_Nm THEN aMPC_U_Plan[8,1] := rMPC_U_Max_Nm; END_IF;
aMPC_Grad_U[8,2] := aMat_MPC_R[2,2]*aMPC_U_Plan[8,2] + aMat_D[2,2]*aMat_MPC_Q[2,2]*(aMPC_Y_Pred[8,2]-aMPC_Y_Ref[8,2]) + aMat_B[1,2]*aMPC_Lambda[8,1]+aMat_B[2,2]*aMPC_Lambda[8,2]+aMat_B[3,2]*aMPC_Lambda[8,3]+aMat_B[4,2]*aMPC_Lambda[8,4]+aMat_B[5,2]*aMPC_Lambda[8,5]+aMat_B[6,2]*aMPC_Lambda[8,6]+aMat_B[7,2]*aMPC_Lambda[8,7]+aMat_B[8,2]*aMPC_Lambda[8,8];
aMPC_U_Plan[8,2] := aMPC_U_Plan[8,2] - rMPC_StepSize_Alpha*aMPC_Grad_U[8,2];
IF aMPC_U_Plan[8,2] < rMPC_U_Min_Nm THEN aMPC_U_Plan[8,2] := rMPC_U_Min_Nm; END_IF;
IF aMPC_U_Plan[8,2] > rMPC_U_Max_Nm THEN aMPC_U_Plan[8,2] := rMPC_U_Max_Nm; END_IF;
aMPC_Grad_U[8,3] := aMat_MPC_R[3,3]*aMPC_U_Plan[8,3] + aMat_D[3,3]*aMat_MPC_Q[3,3]*(aMPC_Y_Pred[8,3]-aMPC_Y_Ref[8,3]) + aMat_B[1,3]*aMPC_Lambda[8,1]+aMat_B[2,3]*aMPC_Lambda[8,2]+aMat_B[3,3]*aMPC_Lambda[8,3]+aMat_B[4,3]*aMPC_Lambda[8,4]+aMat_B[5,3]*aMPC_Lambda[8,5]+aMat_B[6,3]*aMPC_Lambda[8,6]+aMat_B[7,3]*aMPC_Lambda[8,7]+aMat_B[8,3]*aMPC_Lambda[8,8];
aMPC_U_Plan[8,3] := aMPC_U_Plan[8,3] - rMPC_StepSize_Alpha*aMPC_Grad_U[8,3];
IF aMPC_U_Plan[8,3] < rMPC_U_Min_Nm THEN aMPC_U_Plan[8,3] := rMPC_U_Min_Nm; END_IF;
IF aMPC_U_Plan[8,3] > rMPC_U_Max_Nm THEN aMPC_U_Plan[8,3] := rMPC_U_Max_Nm; END_IF;
aMPC_Grad_U[8,4] := aMat_MPC_R[4,4]*aMPC_U_Plan[8,4] + aMat_D[4,4]*aMat_MPC_Q[4,4]*(aMPC_Y_Pred[8,4]-aMPC_Y_Ref[8,4]) + aMat_B[1,4]*aMPC_Lambda[8,1]+aMat_B[2,4]*aMPC_Lambda[8,2]+aMat_B[3,4]*aMPC_Lambda[8,3]+aMat_B[4,4]*aMPC_Lambda[8,4]+aMat_B[5,4]*aMPC_Lambda[8,5]+aMat_B[6,4]*aMPC_Lambda[8,6]+aMat_B[7,4]*aMPC_Lambda[8,7]+aMat_B[8,4]*aMPC_Lambda[8,8];
aMPC_U_Plan[8,4] := aMPC_U_Plan[8,4] - rMPC_StepSize_Alpha*aMPC_Grad_U[8,4];
IF aMPC_U_Plan[8,4] < rMPC_U_Min_Nm THEN aMPC_U_Plan[8,4] := rMPC_U_Min_Nm; END_IF;
IF aMPC_U_Plan[8,4] > rMPC_U_Max_Nm THEN aMPC_U_Plan[8,4] := rMPC_U_Max_Nm; END_IF;
aMPC_Grad_U[8,5] := aMat_MPC_R[5,5]*aMPC_U_Plan[8,5] + aMat_D[5,5]*aMat_MPC_Q[5,5]*(aMPC_Y_Pred[8,5]-aMPC_Y_Ref[8,5]) + aMat_B[1,5]*aMPC_Lambda[8,1]+aMat_B[2,5]*aMPC_Lambda[8,2]+aMat_B[3,5]*aMPC_Lambda[8,3]+aMat_B[4,5]*aMPC_Lambda[8,4]+aMat_B[5,5]*aMPC_Lambda[8,5]+aMat_B[6,5]*aMPC_Lambda[8,6]+aMat_B[7,5]*aMPC_Lambda[8,7]+aMat_B[8,5]*aMPC_Lambda[8,8];
aMPC_U_Plan[8,5] := aMPC_U_Plan[8,5] - rMPC_StepSize_Alpha*aMPC_Grad_U[8,5];
IF aMPC_U_Plan[8,5] < rMPC_U_Min_Nm THEN aMPC_U_Plan[8,5] := rMPC_U_Min_Nm; END_IF;
IF aMPC_U_Plan[8,5] > rMPC_U_Max_Nm THEN aMPC_U_Plan[8,5] := rMPC_U_Max_Nm; END_IF;
aMPC_Grad_U[8,6] := aMat_MPC_R[6,6]*aMPC_U_Plan[8,6] + aMat_D[6,6]*aMat_MPC_Q[6,6]*(aMPC_Y_Pred[8,6]-aMPC_Y_Ref[8,6]) + aMat_B[1,6]*aMPC_Lambda[8,1]+aMat_B[2,6]*aMPC_Lambda[8,2]+aMat_B[3,6]*aMPC_Lambda[8,3]+aMat_B[4,6]*aMPC_Lambda[8,4]+aMat_B[5,6]*aMPC_Lambda[8,5]+aMat_B[6,6]*aMPC_Lambda[8,6]+aMat_B[7,6]*aMPC_Lambda[8,7]+aMat_B[8,6]*aMPC_Lambda[8,8];
aMPC_U_Plan[8,6] := aMPC_U_Plan[8,6] - rMPC_StepSize_Alpha*aMPC_Grad_U[8,6];
IF aMPC_U_Plan[8,6] < rMPC_U_Min_Nm THEN aMPC_U_Plan[8,6] := rMPC_U_Min_Nm; END_IF;
IF aMPC_U_Plan[8,6] > rMPC_U_Max_Nm THEN aMPC_U_Plan[8,6] := rMPC_U_Max_Nm; END_IF;
aMPC_Grad_U[8,7] := aMat_MPC_R[7,7]*aMPC_U_Plan[8,7] + aMat_D[7,7]*aMat_MPC_Q[7,7]*(aMPC_Y_Pred[8,7]-aMPC_Y_Ref[8,7]) + aMat_B[1,7]*aMPC_Lambda[8,1]+aMat_B[2,7]*aMPC_Lambda[8,2]+aMat_B[3,7]*aMPC_Lambda[8,3]+aMat_B[4,7]*aMPC_Lambda[8,4]+aMat_B[5,7]*aMPC_Lambda[8,5]+aMat_B[6,7]*aMPC_Lambda[8,6]+aMat_B[7,7]*aMPC_Lambda[8,7]+aMat_B[8,7]*aMPC_Lambda[8,8];
aMPC_U_Plan[8,7] := aMPC_U_Plan[8,7] - rMPC_StepSize_Alpha*aMPC_Grad_U[8,7];
IF aMPC_U_Plan[8,7] < rMPC_U_Min_Nm THEN aMPC_U_Plan[8,7] := rMPC_U_Min_Nm; END_IF;
IF aMPC_U_Plan[8,7] > rMPC_U_Max_Nm THEN aMPC_U_Plan[8,7] := rMPC_U_Max_Nm; END_IF;
aMPC_Grad_U[8,8] := aMat_MPC_R[8,8]*aMPC_U_Plan[8,8] + aMat_D[8,8]*aMat_MPC_Q[8,8]*(aMPC_Y_Pred[8,8]-aMPC_Y_Ref[8,8]) + aMat_B[1,8]*aMPC_Lambda[8,1]+aMat_B[2,8]*aMPC_Lambda[8,2]+aMat_B[3,8]*aMPC_Lambda[8,3]+aMat_B[4,8]*aMPC_Lambda[8,4]+aMat_B[5,8]*aMPC_Lambda[8,5]+aMat_B[6,8]*aMPC_Lambda[8,6]+aMat_B[7,8]*aMPC_Lambda[8,7]+aMat_B[8,8]*aMPC_Lambda[8,8];
aMPC_U_Plan[8,8] := aMPC_U_Plan[8,8] - rMPC_StepSize_Alpha*aMPC_Grad_U[8,8];
IF aMPC_U_Plan[8,8] < rMPC_U_Min_Nm THEN aMPC_U_Plan[8,8] := rMPC_U_Min_Nm; END_IF;
IF aMPC_U_Plan[8,8] > rMPC_U_Max_Nm THEN aMPC_U_Plan[8,8] := rMPC_U_Max_Nm; END_IF;

(* Step 3D: Re-propagate Post-Update Horizon k=1..8 and Evaluate Total Quadratic Cost J *)
rMPC_TotalCost_J := 0.0;
FOR kIdx := 1 TO 8 DO
    FOR iIdx := 1 TO 8 DO
        aMPC_X_Pred[kIdx, iIdx] := 0.0;
        FOR jIdx := 1 TO 8 DO
            aMPC_X_Pred[kIdx, iIdx] := aMPC_X_Pred[kIdx, iIdx] + aMat_A[iIdx, jIdx]*aMPC_X_Pred[kIdx - 1, jIdx] + aMat_B[iIdx, jIdx]*aMPC_U_Plan[kIdx, jIdx];
        END_FOR;
        aMPC_Y_Pred[kIdx, iIdx] := aMat_C[iIdx, iIdx]*aMPC_X_Pred[kIdx, iIdx] + aMat_D[iIdx, iIdx]*aMPC_U_Plan[kIdx, iIdx];
        rMPC_TotalCost_J := rMPC_TotalCost_J + aMat_MPC_Q[iIdx, iIdx]*(aMPC_Y_Pred[kIdx, iIdx] - aMPC_Y_Ref[kIdx, iIdx])*(aMPC_Y_Pred[kIdx, iIdx] - aMPC_Y_Ref[kIdx, iIdx]) + aMat_MPC_R[iIdx, iIdx]*aMPC_U_Plan[kIdx, iIdx]*aMPC_U_Plan[kIdx, iIdx];
    END_FOR;
END_FOR;
rMPC_TotalCost_J := rMPC_TotalCost_J + aMat_MPC_P[1,1]*(aMPC_Y_Pred[8,1]-aMPC_Y_Ref[8,1])*(aMPC_Y_Pred[8,1]-aMPC_Y_Ref[8,1]);
rMPC_TotalCost_J := rMPC_TotalCost_J + aMat_MPC_P[2,2]*(aMPC_Y_Pred[8,2]-aMPC_Y_Ref[8,2])*(aMPC_Y_Pred[8,2]-aMPC_Y_Ref[8,2]);
rMPC_TotalCost_J := rMPC_TotalCost_J + aMat_MPC_P[3,3]*(aMPC_Y_Pred[8,3]-aMPC_Y_Ref[8,3])*(aMPC_Y_Pred[8,3]-aMPC_Y_Ref[8,3]);
rMPC_TotalCost_J := rMPC_TotalCost_J + aMat_MPC_P[4,4]*(aMPC_Y_Pred[8,4]-aMPC_Y_Ref[8,4])*(aMPC_Y_Pred[8,4]-aMPC_Y_Ref[8,4]);
rMPC_TotalCost_J := rMPC_TotalCost_J + aMat_MPC_P[5,5]*(aMPC_Y_Pred[8,5]-aMPC_Y_Ref[8,5])*(aMPC_Y_Pred[8,5]-aMPC_Y_Ref[8,5]);
rMPC_TotalCost_J := rMPC_TotalCost_J + aMat_MPC_P[6,6]*(aMPC_Y_Pred[8,6]-aMPC_Y_Ref[8,6])*(aMPC_Y_Pred[8,6]-aMPC_Y_Ref[8,6]);
rMPC_TotalCost_J := rMPC_TotalCost_J + aMat_MPC_P[7,7]*(aMPC_Y_Pred[8,7]-aMPC_Y_Ref[8,7])*(aMPC_Y_Pred[8,7]-aMPC_Y_Ref[8,7]);
rMPC_TotalCost_J := rMPC_TotalCost_J + aMat_MPC_P[8,8]*(aMPC_Y_Pred[8,8]-aMPC_Y_Ref[8,8])*(aMPC_Y_Pred[8,8]-aMPC_Y_Ref[8,8]);

(* Step 3E: Apply Receding-Horizon U_Plan[1, 1..8] with Actuator Slew-Rate Limits & Stage Speed Profiles *)
(* Spindle 1 Slew-Rate Clamping (|Delta_U| <= rMPC_DeltaU_Max_Nm) [Nm] *)
IF (aMPC_U_Plan[1,1] - aMPC_U_Prev[1]) > rMPC_DeltaU_Max_Nm THEN
    aMPC_U_Plan[1,1] := aMPC_U_Prev[1] + rMPC_DeltaU_Max_Nm;
ELSIF (aMPC_U_Prev[1] - aMPC_U_Plan[1,1]) > rMPC_DeltaU_Max_Nm THEN
    aMPC_U_Plan[1,1] := aMPC_U_Prev[1] - rMPC_DeltaU_Max_Nm;
END_IF;
IF aMPC_U_Plan[1,1] < 0.0 THEN aMPC_U_Plan[1,1] := 0.0; END_IF;
IF aMPC_U_Plan[1,1] > 400.0 THEN aMPC_U_Plan[1,1] := 400.0; END_IF;

(* Spindle 1 Stage-Gated Torque Limit [Nm], Velocity [rpm] & Drive Enable Synthesis *)
IF bSafetyHealthy AND (iPackML_State = 6) THEN
    CASE iSp1_TightenStage OF
        1: (* Socket Engagement Search [rpm] / [Nm] *)
            bCmdSp1_DriveEnable := TRUE;
            rCmdSp1_Speed_rpm := 25.0;
            rCmdSp1_TorqueLimit_Nm := 18.0;
        2: (* High-Speed Rundown to Snug [rpm] / [Nm] *)
            bCmdSp1_DriveEnable := TRUE;
            rCmdSp1_Speed_rpm := rRundownSpeed_rpm;
            rCmdSp1_TorqueLimit_Nm := aMPC_U_Plan[1,1];
        3: (* Synchronous Wait-At-Snug Barrier [rpm] / [Nm] *)
            bCmdSp1_DriveEnable := TRUE;
            rCmdSp1_Speed_rpm := 0.0;
            rCmdSp1_TorqueLimit_Nm := rSnugTorque_Nm + 5.0;
        4: (* Yield-Point Angle & Final Torque Control [rpm] / [Nm] *)
            bCmdSp1_DriveEnable := TRUE;
            rCmdSp1_Speed_rpm := rFinalTightenSpeed_rpm;
            rCmdSp1_TorqueLimit_Nm := aMPC_U_Plan[1,1];
        5: (* Post-Tightening Torque-Decay Audit Hold [rpm] / [Nm] *)
            bCmdSp1_DriveEnable := TRUE;
            rCmdSp1_Speed_rpm := 0.0;
            rCmdSp1_TorqueLimit_Nm := rTargetTorque_Nm + rTorqueTolPlus_Nm;
        ELSE (* Stage 0/6/9: Safe Torque Zero Hold [Nm] *)
            bCmdSp1_DriveEnable := FALSE;
            rCmdSp1_Speed_rpm := 0.0;
            rCmdSp1_TorqueLimit_Nm := 0.0;
    END_CASE;
ELSE
    bCmdSp1_DriveEnable := FALSE;
    rCmdSp1_Speed_rpm := 0.0;
    rCmdSp1_TorqueLimit_Nm := 0.0;
END_IF;
aMPC_U_Prev[1] := rCmdSp1_TorqueLimit_Nm;

(* Spindle 2 Slew-Rate Clamping (|Delta_U| <= rMPC_DeltaU_Max_Nm) [Nm] *)
IF (aMPC_U_Plan[1,2] - aMPC_U_Prev[2]) > rMPC_DeltaU_Max_Nm THEN
    aMPC_U_Plan[1,2] := aMPC_U_Prev[2] + rMPC_DeltaU_Max_Nm;
ELSIF (aMPC_U_Prev[2] - aMPC_U_Plan[1,2]) > rMPC_DeltaU_Max_Nm THEN
    aMPC_U_Plan[1,2] := aMPC_U_Prev[2] - rMPC_DeltaU_Max_Nm;
END_IF;
IF aMPC_U_Plan[1,2] < 0.0 THEN aMPC_U_Plan[1,2] := 0.0; END_IF;
IF aMPC_U_Plan[1,2] > 400.0 THEN aMPC_U_Plan[1,2] := 400.0; END_IF;

(* Spindle 2 Stage-Gated Torque Limit [Nm], Velocity [rpm] & Drive Enable Synthesis *)
IF bSafetyHealthy AND (iPackML_State = 6) THEN
    CASE iSp2_TightenStage OF
        1: (* Socket Engagement Search [rpm] / [Nm] *)
            bCmdSp2_DriveEnable := TRUE;
            rCmdSp2_Speed_rpm := 25.0;
            rCmdSp2_TorqueLimit_Nm := 18.0;
        2: (* High-Speed Rundown to Snug [rpm] / [Nm] *)
            bCmdSp2_DriveEnable := TRUE;
            rCmdSp2_Speed_rpm := rRundownSpeed_rpm;
            rCmdSp2_TorqueLimit_Nm := aMPC_U_Plan[1,2];
        3: (* Synchronous Wait-At-Snug Barrier [rpm] / [Nm] *)
            bCmdSp2_DriveEnable := TRUE;
            rCmdSp2_Speed_rpm := 0.0;
            rCmdSp2_TorqueLimit_Nm := rSnugTorque_Nm + 5.0;
        4: (* Yield-Point Angle & Final Torque Control [rpm] / [Nm] *)
            bCmdSp2_DriveEnable := TRUE;
            rCmdSp2_Speed_rpm := rFinalTightenSpeed_rpm;
            rCmdSp2_TorqueLimit_Nm := aMPC_U_Plan[1,2];
        5: (* Post-Tightening Torque-Decay Audit Hold [rpm] / [Nm] *)
            bCmdSp2_DriveEnable := TRUE;
            rCmdSp2_Speed_rpm := 0.0;
            rCmdSp2_TorqueLimit_Nm := rTargetTorque_Nm + rTorqueTolPlus_Nm;
        ELSE (* Stage 0/6/9: Safe Torque Zero Hold [Nm] *)
            bCmdSp2_DriveEnable := FALSE;
            rCmdSp2_Speed_rpm := 0.0;
            rCmdSp2_TorqueLimit_Nm := 0.0;
    END_CASE;
ELSE
    bCmdSp2_DriveEnable := FALSE;
    rCmdSp2_Speed_rpm := 0.0;
    rCmdSp2_TorqueLimit_Nm := 0.0;
END_IF;
aMPC_U_Prev[2] := rCmdSp2_TorqueLimit_Nm;

(* Spindle 3 Slew-Rate Clamping (|Delta_U| <= rMPC_DeltaU_Max_Nm) [Nm] *)
IF (aMPC_U_Plan[1,3] - aMPC_U_Prev[3]) > rMPC_DeltaU_Max_Nm THEN
    aMPC_U_Plan[1,3] := aMPC_U_Prev[3] + rMPC_DeltaU_Max_Nm;
ELSIF (aMPC_U_Prev[3] - aMPC_U_Plan[1,3]) > rMPC_DeltaU_Max_Nm THEN
    aMPC_U_Plan[1,3] := aMPC_U_Prev[3] - rMPC_DeltaU_Max_Nm;
END_IF;
IF aMPC_U_Plan[1,3] < 0.0 THEN aMPC_U_Plan[1,3] := 0.0; END_IF;
IF aMPC_U_Plan[1,3] > 400.0 THEN aMPC_U_Plan[1,3] := 400.0; END_IF;

(* Spindle 3 Stage-Gated Torque Limit [Nm], Velocity [rpm] & Drive Enable Synthesis *)
IF bSafetyHealthy AND (iPackML_State = 6) THEN
    CASE iSp3_TightenStage OF
        1: (* Socket Engagement Search [rpm] / [Nm] *)
            bCmdSp3_DriveEnable := TRUE;
            rCmdSp3_Speed_rpm := 25.0;
            rCmdSp3_TorqueLimit_Nm := 18.0;
        2: (* High-Speed Rundown to Snug [rpm] / [Nm] *)
            bCmdSp3_DriveEnable := TRUE;
            rCmdSp3_Speed_rpm := rRundownSpeed_rpm;
            rCmdSp3_TorqueLimit_Nm := aMPC_U_Plan[1,3];
        3: (* Synchronous Wait-At-Snug Barrier [rpm] / [Nm] *)
            bCmdSp3_DriveEnable := TRUE;
            rCmdSp3_Speed_rpm := 0.0;
            rCmdSp3_TorqueLimit_Nm := rSnugTorque_Nm + 5.0;
        4: (* Yield-Point Angle & Final Torque Control [rpm] / [Nm] *)
            bCmdSp3_DriveEnable := TRUE;
            rCmdSp3_Speed_rpm := rFinalTightenSpeed_rpm;
            rCmdSp3_TorqueLimit_Nm := aMPC_U_Plan[1,3];
        5: (* Post-Tightening Torque-Decay Audit Hold [rpm] / [Nm] *)
            bCmdSp3_DriveEnable := TRUE;
            rCmdSp3_Speed_rpm := 0.0;
            rCmdSp3_TorqueLimit_Nm := rTargetTorque_Nm + rTorqueTolPlus_Nm;
        ELSE (* Stage 0/6/9: Safe Torque Zero Hold [Nm] *)
            bCmdSp3_DriveEnable := FALSE;
            rCmdSp3_Speed_rpm := 0.0;
            rCmdSp3_TorqueLimit_Nm := 0.0;
    END_CASE;
ELSE
    bCmdSp3_DriveEnable := FALSE;
    rCmdSp3_Speed_rpm := 0.0;
    rCmdSp3_TorqueLimit_Nm := 0.0;
END_IF;
aMPC_U_Prev[3] := rCmdSp3_TorqueLimit_Nm;

(* Spindle 4 Slew-Rate Clamping (|Delta_U| <= rMPC_DeltaU_Max_Nm) [Nm] *)
IF (aMPC_U_Plan[1,4] - aMPC_U_Prev[4]) > rMPC_DeltaU_Max_Nm THEN
    aMPC_U_Plan[1,4] := aMPC_U_Prev[4] + rMPC_DeltaU_Max_Nm;
ELSIF (aMPC_U_Prev[4] - aMPC_U_Plan[1,4]) > rMPC_DeltaU_Max_Nm THEN
    aMPC_U_Plan[1,4] := aMPC_U_Prev[4] - rMPC_DeltaU_Max_Nm;
END_IF;
IF aMPC_U_Plan[1,4] < 0.0 THEN aMPC_U_Plan[1,4] := 0.0; END_IF;
IF aMPC_U_Plan[1,4] > 400.0 THEN aMPC_U_Plan[1,4] := 400.0; END_IF;

(* Spindle 4 Stage-Gated Torque Limit [Nm], Velocity [rpm] & Drive Enable Synthesis *)
IF bSafetyHealthy AND (iPackML_State = 6) THEN
    CASE iSp4_TightenStage OF
        1: (* Socket Engagement Search [rpm] / [Nm] *)
            bCmdSp4_DriveEnable := TRUE;
            rCmdSp4_Speed_rpm := 25.0;
            rCmdSp4_TorqueLimit_Nm := 18.0;
        2: (* High-Speed Rundown to Snug [rpm] / [Nm] *)
            bCmdSp4_DriveEnable := TRUE;
            rCmdSp4_Speed_rpm := rRundownSpeed_rpm;
            rCmdSp4_TorqueLimit_Nm := aMPC_U_Plan[1,4];
        3: (* Synchronous Wait-At-Snug Barrier [rpm] / [Nm] *)
            bCmdSp4_DriveEnable := TRUE;
            rCmdSp4_Speed_rpm := 0.0;
            rCmdSp4_TorqueLimit_Nm := rSnugTorque_Nm + 5.0;
        4: (* Yield-Point Angle & Final Torque Control [rpm] / [Nm] *)
            bCmdSp4_DriveEnable := TRUE;
            rCmdSp4_Speed_rpm := rFinalTightenSpeed_rpm;
            rCmdSp4_TorqueLimit_Nm := aMPC_U_Plan[1,4];
        5: (* Post-Tightening Torque-Decay Audit Hold [rpm] / [Nm] *)
            bCmdSp4_DriveEnable := TRUE;
            rCmdSp4_Speed_rpm := 0.0;
            rCmdSp4_TorqueLimit_Nm := rTargetTorque_Nm + rTorqueTolPlus_Nm;
        ELSE (* Stage 0/6/9: Safe Torque Zero Hold [Nm] *)
            bCmdSp4_DriveEnable := FALSE;
            rCmdSp4_Speed_rpm := 0.0;
            rCmdSp4_TorqueLimit_Nm := 0.0;
    END_CASE;
ELSE
    bCmdSp4_DriveEnable := FALSE;
    rCmdSp4_Speed_rpm := 0.0;
    rCmdSp4_TorqueLimit_Nm := 0.0;
END_IF;
aMPC_U_Prev[4] := rCmdSp4_TorqueLimit_Nm;

(* Spindle 5 Slew-Rate Clamping (|Delta_U| <= rMPC_DeltaU_Max_Nm) [Nm] *)
IF (aMPC_U_Plan[1,5] - aMPC_U_Prev[5]) > rMPC_DeltaU_Max_Nm THEN
    aMPC_U_Plan[1,5] := aMPC_U_Prev[5] + rMPC_DeltaU_Max_Nm;
ELSIF (aMPC_U_Prev[5] - aMPC_U_Plan[1,5]) > rMPC_DeltaU_Max_Nm THEN
    aMPC_U_Plan[1,5] := aMPC_U_Prev[5] - rMPC_DeltaU_Max_Nm;
END_IF;
IF aMPC_U_Plan[1,5] < 0.0 THEN aMPC_U_Plan[1,5] := 0.0; END_IF;
IF aMPC_U_Plan[1,5] > 400.0 THEN aMPC_U_Plan[1,5] := 400.0; END_IF;

(* Spindle 5 Stage-Gated Torque Limit [Nm], Velocity [rpm] & Drive Enable Synthesis *)
IF bSafetyHealthy AND (iPackML_State = 6) THEN
    CASE iSp5_TightenStage OF
        1: (* Socket Engagement Search [rpm] / [Nm] *)
            bCmdSp5_DriveEnable := TRUE;
            rCmdSp5_Speed_rpm := 25.0;
            rCmdSp5_TorqueLimit_Nm := 18.0;
        2: (* High-Speed Rundown to Snug [rpm] / [Nm] *)
            bCmdSp5_DriveEnable := TRUE;
            rCmdSp5_Speed_rpm := rRundownSpeed_rpm;
            rCmdSp5_TorqueLimit_Nm := aMPC_U_Plan[1,5];
        3: (* Synchronous Wait-At-Snug Barrier [rpm] / [Nm] *)
            bCmdSp5_DriveEnable := TRUE;
            rCmdSp5_Speed_rpm := 0.0;
            rCmdSp5_TorqueLimit_Nm := rSnugTorque_Nm + 5.0;
        4: (* Yield-Point Angle & Final Torque Control [rpm] / [Nm] *)
            bCmdSp5_DriveEnable := TRUE;
            rCmdSp5_Speed_rpm := rFinalTightenSpeed_rpm;
            rCmdSp5_TorqueLimit_Nm := aMPC_U_Plan[1,5];
        5: (* Post-Tightening Torque-Decay Audit Hold [rpm] / [Nm] *)
            bCmdSp5_DriveEnable := TRUE;
            rCmdSp5_Speed_rpm := 0.0;
            rCmdSp5_TorqueLimit_Nm := rTargetTorque_Nm + rTorqueTolPlus_Nm;
        ELSE (* Stage 0/6/9: Safe Torque Zero Hold [Nm] *)
            bCmdSp5_DriveEnable := FALSE;
            rCmdSp5_Speed_rpm := 0.0;
            rCmdSp5_TorqueLimit_Nm := 0.0;
    END_CASE;
ELSE
    bCmdSp5_DriveEnable := FALSE;
    rCmdSp5_Speed_rpm := 0.0;
    rCmdSp5_TorqueLimit_Nm := 0.0;
END_IF;
aMPC_U_Prev[5] := rCmdSp5_TorqueLimit_Nm;

(* Spindle 6 Slew-Rate Clamping (|Delta_U| <= rMPC_DeltaU_Max_Nm) [Nm] *)
IF (aMPC_U_Plan[1,6] - aMPC_U_Prev[6]) > rMPC_DeltaU_Max_Nm THEN
    aMPC_U_Plan[1,6] := aMPC_U_Prev[6] + rMPC_DeltaU_Max_Nm;
ELSIF (aMPC_U_Prev[6] - aMPC_U_Plan[1,6]) > rMPC_DeltaU_Max_Nm THEN
    aMPC_U_Plan[1,6] := aMPC_U_Prev[6] - rMPC_DeltaU_Max_Nm;
END_IF;
IF aMPC_U_Plan[1,6] < 0.0 THEN aMPC_U_Plan[1,6] := 0.0; END_IF;
IF aMPC_U_Plan[1,6] > 400.0 THEN aMPC_U_Plan[1,6] := 400.0; END_IF;

(* Spindle 6 Stage-Gated Torque Limit [Nm], Velocity [rpm] & Drive Enable Synthesis *)
IF bSafetyHealthy AND (iPackML_State = 6) THEN
    CASE iSp6_TightenStage OF
        1: (* Socket Engagement Search [rpm] / [Nm] *)
            bCmdSp6_DriveEnable := TRUE;
            rCmdSp6_Speed_rpm := 25.0;
            rCmdSp6_TorqueLimit_Nm := 18.0;
        2: (* High-Speed Rundown to Snug [rpm] / [Nm] *)
            bCmdSp6_DriveEnable := TRUE;
            rCmdSp6_Speed_rpm := rRundownSpeed_rpm;
            rCmdSp6_TorqueLimit_Nm := aMPC_U_Plan[1,6];
        3: (* Synchronous Wait-At-Snug Barrier [rpm] / [Nm] *)
            bCmdSp6_DriveEnable := TRUE;
            rCmdSp6_Speed_rpm := 0.0;
            rCmdSp6_TorqueLimit_Nm := rSnugTorque_Nm + 5.0;
        4: (* Yield-Point Angle & Final Torque Control [rpm] / [Nm] *)
            bCmdSp6_DriveEnable := TRUE;
            rCmdSp6_Speed_rpm := rFinalTightenSpeed_rpm;
            rCmdSp6_TorqueLimit_Nm := aMPC_U_Plan[1,6];
        5: (* Post-Tightening Torque-Decay Audit Hold [rpm] / [Nm] *)
            bCmdSp6_DriveEnable := TRUE;
            rCmdSp6_Speed_rpm := 0.0;
            rCmdSp6_TorqueLimit_Nm := rTargetTorque_Nm + rTorqueTolPlus_Nm;
        ELSE (* Stage 0/6/9: Safe Torque Zero Hold [Nm] *)
            bCmdSp6_DriveEnable := FALSE;
            rCmdSp6_Speed_rpm := 0.0;
            rCmdSp6_TorqueLimit_Nm := 0.0;
    END_CASE;
ELSE
    bCmdSp6_DriveEnable := FALSE;
    rCmdSp6_Speed_rpm := 0.0;
    rCmdSp6_TorqueLimit_Nm := 0.0;
END_IF;
aMPC_U_Prev[6] := rCmdSp6_TorqueLimit_Nm;

(* Spindle 7 Slew-Rate Clamping (|Delta_U| <= rMPC_DeltaU_Max_Nm) [Nm] *)
IF (aMPC_U_Plan[1,7] - aMPC_U_Prev[7]) > rMPC_DeltaU_Max_Nm THEN
    aMPC_U_Plan[1,7] := aMPC_U_Prev[7] + rMPC_DeltaU_Max_Nm;
ELSIF (aMPC_U_Prev[7] - aMPC_U_Plan[1,7]) > rMPC_DeltaU_Max_Nm THEN
    aMPC_U_Plan[1,7] := aMPC_U_Prev[7] - rMPC_DeltaU_Max_Nm;
END_IF;
IF aMPC_U_Plan[1,7] < 0.0 THEN aMPC_U_Plan[1,7] := 0.0; END_IF;
IF aMPC_U_Plan[1,7] > 400.0 THEN aMPC_U_Plan[1,7] := 400.0; END_IF;

(* Spindle 7 Stage-Gated Torque Limit [Nm], Velocity [rpm] & Drive Enable Synthesis *)
IF bSafetyHealthy AND (iPackML_State = 6) THEN
    CASE iSp7_TightenStage OF
        1: (* Socket Engagement Search [rpm] / [Nm] *)
            bCmdSp7_DriveEnable := TRUE;
            rCmdSp7_Speed_rpm := 25.0;
            rCmdSp7_TorqueLimit_Nm := 18.0;
        2: (* High-Speed Rundown to Snug [rpm] / [Nm] *)
            bCmdSp7_DriveEnable := TRUE;
            rCmdSp7_Speed_rpm := rRundownSpeed_rpm;
            rCmdSp7_TorqueLimit_Nm := aMPC_U_Plan[1,7];
        3: (* Synchronous Wait-At-Snug Barrier [rpm] / [Nm] *)
            bCmdSp7_DriveEnable := TRUE;
            rCmdSp7_Speed_rpm := 0.0;
            rCmdSp7_TorqueLimit_Nm := rSnugTorque_Nm + 5.0;
        4: (* Yield-Point Angle & Final Torque Control [rpm] / [Nm] *)
            bCmdSp7_DriveEnable := TRUE;
            rCmdSp7_Speed_rpm := rFinalTightenSpeed_rpm;
            rCmdSp7_TorqueLimit_Nm := aMPC_U_Plan[1,7];
        5: (* Post-Tightening Torque-Decay Audit Hold [rpm] / [Nm] *)
            bCmdSp7_DriveEnable := TRUE;
            rCmdSp7_Speed_rpm := 0.0;
            rCmdSp7_TorqueLimit_Nm := rTargetTorque_Nm + rTorqueTolPlus_Nm;
        ELSE (* Stage 0/6/9: Safe Torque Zero Hold [Nm] *)
            bCmdSp7_DriveEnable := FALSE;
            rCmdSp7_Speed_rpm := 0.0;
            rCmdSp7_TorqueLimit_Nm := 0.0;
    END_CASE;
ELSE
    bCmdSp7_DriveEnable := FALSE;
    rCmdSp7_Speed_rpm := 0.0;
    rCmdSp7_TorqueLimit_Nm := 0.0;
END_IF;
aMPC_U_Prev[7] := rCmdSp7_TorqueLimit_Nm;

(* Spindle 8 Slew-Rate Clamping (|Delta_U| <= rMPC_DeltaU_Max_Nm) [Nm] *)
IF (aMPC_U_Plan[1,8] - aMPC_U_Prev[8]) > rMPC_DeltaU_Max_Nm THEN
    aMPC_U_Plan[1,8] := aMPC_U_Prev[8] + rMPC_DeltaU_Max_Nm;
ELSIF (aMPC_U_Prev[8] - aMPC_U_Plan[1,8]) > rMPC_DeltaU_Max_Nm THEN
    aMPC_U_Plan[1,8] := aMPC_U_Prev[8] - rMPC_DeltaU_Max_Nm;
END_IF;
IF aMPC_U_Plan[1,8] < 0.0 THEN aMPC_U_Plan[1,8] := 0.0; END_IF;
IF aMPC_U_Plan[1,8] > 400.0 THEN aMPC_U_Plan[1,8] := 400.0; END_IF;

(* Spindle 8 Stage-Gated Torque Limit [Nm], Velocity [rpm] & Drive Enable Synthesis *)
IF bSafetyHealthy AND (iPackML_State = 6) THEN
    CASE iSp8_TightenStage OF
        1: (* Socket Engagement Search [rpm] / [Nm] *)
            bCmdSp8_DriveEnable := TRUE;
            rCmdSp8_Speed_rpm := 25.0;
            rCmdSp8_TorqueLimit_Nm := 18.0;
        2: (* High-Speed Rundown to Snug [rpm] / [Nm] *)
            bCmdSp8_DriveEnable := TRUE;
            rCmdSp8_Speed_rpm := rRundownSpeed_rpm;
            rCmdSp8_TorqueLimit_Nm := aMPC_U_Plan[1,8];
        3: (* Synchronous Wait-At-Snug Barrier [rpm] / [Nm] *)
            bCmdSp8_DriveEnable := TRUE;
            rCmdSp8_Speed_rpm := 0.0;
            rCmdSp8_TorqueLimit_Nm := rSnugTorque_Nm + 5.0;
        4: (* Yield-Point Angle & Final Torque Control [rpm] / [Nm] *)
            bCmdSp8_DriveEnable := TRUE;
            rCmdSp8_Speed_rpm := rFinalTightenSpeed_rpm;
            rCmdSp8_TorqueLimit_Nm := aMPC_U_Plan[1,8];
        5: (* Post-Tightening Torque-Decay Audit Hold [rpm] / [Nm] *)
            bCmdSp8_DriveEnable := TRUE;
            rCmdSp8_Speed_rpm := 0.0;
            rCmdSp8_TorqueLimit_Nm := rTargetTorque_Nm + rTorqueTolPlus_Nm;
        ELSE (* Stage 0/6/9: Safe Torque Zero Hold [Nm] *)
            bCmdSp8_DriveEnable := FALSE;
            rCmdSp8_Speed_rpm := 0.0;
            rCmdSp8_TorqueLimit_Nm := 0.0;
    END_CASE;
ELSE
    bCmdSp8_DriveEnable := FALSE;
    rCmdSp8_Speed_rpm := 0.0;
    rCmdSp8_TorqueLimit_Nm := 0.0;
END_IF;
aMPC_U_Prev[8] := rCmdSp8_TorqueLimit_Nm;

(* ============================================================================ *)
(* PHASE 4: 17-STATE DETERMINISTIC PRODUCTION PACKML FINITE STATE MACHINE       *)
(*          (ISA-TR88.00.02) WITH SYNCHRONOUS 8-SPINDLE FASTENING SEQUENCE      *)
(* ============================================================================ *)

(* Update state dwell timers [ms] *)
IF iPackML_State <> iPrevPackML_State THEN
    rPackML_StateDwell_ms := 0.0;
    iPrevPackML_State := iPackML_State;
ELSE
    rPackML_StateDwell_ms := rPackML_StateDwell_ms + rScanTime_ms;
END_IF;

(* Global Safety & Critical Alarm Abort Override — Highest PackML Priority *)
IF (NOT bSafetyHealthy) OR bAlarmCriticalTrip OR bCmdAbort THEN
    IF (iPackML_State <> 8) AND (iPackML_State <> 9) AND (iPackML_State <> 1) THEN
        iPackML_State := 8; (* Transition -> Aborting *)
        rPackML_StateDwell_ms := 0.0;
    END_IF;
END_IF;

(* Evaluate Synchronous 8-Spindle Snug, Completion & NOK Barriers *)
bAllSpindlesSnug := bSp1_SnugReached AND bSp2_SnugReached AND bSp3_SnugReached AND bSp4_SnugReached AND bSp5_SnugReached AND bSp6_SnugReached AND bSp7_SnugReached AND bSp8_SnugReached;
bAllSpindlesDone := bSp1_StageComplete AND bSp2_StageComplete AND bSp3_StageComplete AND bSp4_StageComplete AND bSp5_StageComplete AND bSp6_StageComplete AND bSp7_StageComplete AND bSp8_StageComplete;
bAnySpindleNOK   := bOutSp1_JointNOK OR bSp1_CrossThreadFault OR bSp1_Torq_TMR_Trip OR bSp1_Ang_TMR_Trip OR bSp1_DriveFault OR bOutSp2_JointNOK OR bSp2_CrossThreadFault OR bSp2_Torq_TMR_Trip OR bSp2_Ang_TMR_Trip OR bSp2_DriveFault OR bOutSp3_JointNOK OR bSp3_CrossThreadFault OR bSp3_Torq_TMR_Trip OR bSp3_Ang_TMR_Trip OR bSp3_DriveFault OR bOutSp4_JointNOK OR bSp4_CrossThreadFault OR bSp4_Torq_TMR_Trip OR bSp4_Ang_TMR_Trip OR bSp4_DriveFault OR bOutSp5_JointNOK OR bSp5_CrossThreadFault OR bSp5_Torq_TMR_Trip OR bSp5_Ang_TMR_Trip OR bSp5_DriveFault OR bOutSp6_JointNOK OR bSp6_CrossThreadFault OR bSp6_Torq_TMR_Trip OR bSp6_Ang_TMR_Trip OR bSp6_DriveFault OR bOutSp7_JointNOK OR bSp7_CrossThreadFault OR bSp7_Torq_TMR_Trip OR bSp7_Ang_TMR_Trip OR bSp7_DriveFault OR bOutSp8_JointNOK OR bSp8_CrossThreadFault OR bSp8_Torq_TMR_Trip OR bSp8_Ang_TMR_Trip OR bSp8_DriveFault;

CASE iPackML_State OF
    0: (* UNDEFINED — Cold-boot recovery to Stopped [enum] *)
        bStationReady := FALSE;
        bCycleActive := FALSE;
        rCmdZSlidePos_mm := 0.0;
        rCmdZSlideSpeed_mm_s := 0.0;
        IF bInitialized THEN
            iPackML_State := 2; (* Stopped *)
        END_IF;

    1: (* CLEARING — Clear Aborted faults and verify Cat 4 PL e Safety & Drives [enum] *)
        bStationReady := FALSE;
        bCycleActive := FALSE;
        bCmdFixtureClamp := FALSE;
        bCmdFixtureUnclamp := TRUE;
        rCmdZSlidePos_mm := 0.0;
        rCmdZSlideSpeed_mm_s := 50.0;
        iSp1_TightenStage := 0; bSp1_CrossThreadFault := FALSE; bOutSp1_JointNOK := FALSE;
        iSp2_TightenStage := 0; bSp2_CrossThreadFault := FALSE; bOutSp2_JointNOK := FALSE;
        iSp3_TightenStage := 0; bSp3_CrossThreadFault := FALSE; bOutSp3_JointNOK := FALSE;
        iSp4_TightenStage := 0; bSp4_CrossThreadFault := FALSE; bOutSp4_JointNOK := FALSE;
        iSp5_TightenStage := 0; bSp5_CrossThreadFault := FALSE; bOutSp5_JointNOK := FALSE;
        iSp6_TightenStage := 0; bSp6_CrossThreadFault := FALSE; bOutSp6_JointNOK := FALSE;
        iSp7_TightenStage := 0; bSp7_CrossThreadFault := FALSE; bOutSp7_JointNOK := FALSE;
        iSp8_TightenStage := 0; bSp8_CrossThreadFault := FALSE; bOutSp8_JointNOK := FALSE;
        IF bSafetyHealthy AND (NOT bAlarmCriticalTrip) AND bSpindleHeadRetracted AND bFixtureUnclampedFeedback AND (rPackML_StateDwell_ms >= 200.0) THEN
            iPackML_State := 2; (* Stopped *)
        END_IF;

    2: (* STOPPED — Safe stationary park awaiting Reset command [enum] *)
        bStationReady := FALSE;
        bCycleActive := FALSE;
        bCmdFixtureClamp := FALSE;
        bCmdFixtureUnclamp := FALSE;
        rCmdZSlidePos_mm := 0.0;
        rCmdZSlideSpeed_mm_s := 0.0;
        iSp1_TightenStage := 0;
        iSp2_TightenStage := 0;
        iSp3_TightenStage := 0;
        iSp4_TightenStage := 0;
        iSp5_TightenStage := 0;
        iSp6_TightenStage := 0;
        iSp7_TightenStage := 0;
        iSp8_TightenStage := 0;
        IF bCmdReset AND (NOT bCmdResetPrev) AND bEnableStation AND bSafetyHealthy AND (NOT bAlarmCriticalTrip) THEN
            iPackML_State := 15; (* Resetting *)
        END_IF;

    15: (* RESETTING — Home Z-slide, unclamp fixture, prime 8x8 observer & recipe limits [enum] *)
        bStationReady := FALSE;
        bCycleActive := FALSE;
        bCyclePassOK := FALSE;
        bCycleFailNOK := FALSE;
        bCmdFixtureClamp := FALSE;
        bCmdFixtureUnclamp := TRUE;
        rCmdZSlidePos_mm := 0.0;
        rCmdZSlideSpeed_mm_s := 120.0;
        rCycleTimer_ms := 0.0;
        iStationSubStep := 0;
        iSp1_TightenStage := 0; bSp1_SnugReached := FALSE; bSp1_YieldDetected := FALSE; bSp1_StageComplete := FALSE;
        bOutSp1_JointOK := FALSE; bOutSp1_JointNOK := FALSE; rSp1_PrevailingTorq_Nm := 0.0; rSp1_AnglePostSnug_deg := 0.0;
        iSp2_TightenStage := 0; bSp2_SnugReached := FALSE; bSp2_YieldDetected := FALSE; bSp2_StageComplete := FALSE;
        bOutSp2_JointOK := FALSE; bOutSp2_JointNOK := FALSE; rSp2_PrevailingTorq_Nm := 0.0; rSp2_AnglePostSnug_deg := 0.0;
        iSp3_TightenStage := 0; bSp3_SnugReached := FALSE; bSp3_YieldDetected := FALSE; bSp3_StageComplete := FALSE;
        bOutSp3_JointOK := FALSE; bOutSp3_JointNOK := FALSE; rSp3_PrevailingTorq_Nm := 0.0; rSp3_AnglePostSnug_deg := 0.0;
        iSp4_TightenStage := 0; bSp4_SnugReached := FALSE; bSp4_YieldDetected := FALSE; bSp4_StageComplete := FALSE;
        bOutSp4_JointOK := FALSE; bOutSp4_JointNOK := FALSE; rSp4_PrevailingTorq_Nm := 0.0; rSp4_AnglePostSnug_deg := 0.0;
        iSp5_TightenStage := 0; bSp5_SnugReached := FALSE; bSp5_YieldDetected := FALSE; bSp5_StageComplete := FALSE;
        bOutSp5_JointOK := FALSE; bOutSp5_JointNOK := FALSE; rSp5_PrevailingTorq_Nm := 0.0; rSp5_AnglePostSnug_deg := 0.0;
        iSp6_TightenStage := 0; bSp6_SnugReached := FALSE; bSp6_YieldDetected := FALSE; bSp6_StageComplete := FALSE;
        bOutSp6_JointOK := FALSE; bOutSp6_JointNOK := FALSE; rSp6_PrevailingTorq_Nm := 0.0; rSp6_AnglePostSnug_deg := 0.0;
        iSp7_TightenStage := 0; bSp7_SnugReached := FALSE; bSp7_YieldDetected := FALSE; bSp7_StageComplete := FALSE;
        bOutSp7_JointOK := FALSE; bOutSp7_JointNOK := FALSE; rSp7_PrevailingTorq_Nm := 0.0; rSp7_AnglePostSnug_deg := 0.0;
        iSp8_TightenStage := 0; bSp8_SnugReached := FALSE; bSp8_YieldDetected := FALSE; bSp8_StageComplete := FALSE;
        bOutSp8_JointOK := FALSE; bOutSp8_JointNOK := FALSE; rSp8_PrevailingTorq_Nm := 0.0; rSp8_AnglePostSnug_deg := 0.0;
        IF bCmdStop THEN
            iPackML_State := 7; (* Stopping *)
        ELSIF bSpindleHeadRetracted AND bFixtureUnclampedFeedback AND bSp1_DriveReady AND bSp2_DriveReady AND bSp3_DriveReady AND bSp4_DriveReady AND bSp5_DriveReady AND bSp6_DriveReady AND bSp7_DriveReady AND bSp8_DriveReady AND (rPackML_StateDwell_ms >= 150.0) THEN
            iPackML_State := 4; (* Idle *)
        END_IF;

    4: (* IDLE — Station primed & ready for subframe chassis arrival & Start command [enum] *)
        bStationReady := TRUE;
        bCycleActive := FALSE;
        bCmdFixtureClamp := FALSE;
        bCmdFixtureUnclamp := FALSE;
        IF bCmdStop THEN
            iPackML_State := 7; (* Stopping *)
        ELSIF bCmdSuspend THEN
            iPackML_State := 13; (* Suspending *)
        ELSIF bCmdStart AND (NOT bCmdStartPrev) AND bChassisInPosition AND bPartPresentLeftRail AND bPartPresentRightRail AND bSafetyHealthy THEN
            iPackML_State := 3; (* Starting *)
        END_IF;

    3: (* STARTING — Verify VIN handshake, hydraulic clamp pressure & servo readiness [enum] *)
        bStationReady := FALSE;
        bCycleActive := TRUE;
        bCyclePassOK := FALSE;
        bCycleFailNOK := FALSE;
        bCmdFixtureClamp := TRUE;
        bCmdFixtureUnclamp := FALSE;
        rCmdClampPress_bar := 165.0;
        IF bCmdStop THEN
            iPackML_State := 7; (* Stopping *)
        ELSIF bCmdHold THEN
            iPackML_State := 10; (* Holding *)
        ELSIF bFixtureClampedFeedback AND (rTMR_ClampPress_Voted >= 150.0) AND (rTMR_DatumForce_Voted >= 20.0) AND (rPackML_StateDwell_ms >= 100.0) THEN
            iStationSubStep := 10;
            rSubStepDwell_ms := 0.0;
            rCycleTimer_ms := 0.0;
            iPackML_State := 6; (* Execute *)
        END_IF;

    6: (* EXECUTE — Deterministic Multi-Stage 8-Spindle Fastening Sequence [enum] *)
        bStationReady := FALSE;
        bCycleActive := TRUE;
        rCycleTimer_ms := rCycleTimer_ms + rScanTime_ms;
        rSubStepDwell_ms := rSubStepDwell_ms + rScanTime_ms;
        rActualCycleTime_ms := rCycleTimer_ms;

        IF bCmdStop THEN
            iPackML_State := 7; (* Stopping *)
        ELSIF bCmdHold THEN
            iPackML_State := 10; (* Holding *)
        ELSIF bCmdSuspend THEN
            iPackML_State := 13; (* Suspending *)
        ELSE
            CASE iStationSubStep OF
                10: (* SubStep 10: Lower Multi-Spindle Z-Head to Engagement Datum [mm] *)
                    rCmdZSlidePos_mm := 285.0;
                    rCmdZSlideSpeed_mm_s := 180.0;
                    IF bSpindleHeadLowered AND (rZSlidePosition_mm >= 282.0) AND (rZSlideForce_kN >= 1.2) THEN
                        iStationSubStep := 20;
                        rSubStepDwell_ms := 0.0;
                    ELSIF rSubStepDwell_ms > 3500.0 THEN
                        iStationSubStep := 90; (* Z-Head Travel Timeout Fault *)
                        rSubStepDwell_ms := 0.0;
                    END_IF;

                20: (* SubStep 20: Vision Socket Alignment & Slow-RPM Telescopic Socket Engagement *)
                    rCmdZSlidePos_mm := 292.0;
                    rCmdZSlideSpeed_mm_s := 25.0;
                    iSp1_TightenStage := 1;
                    iSp2_TightenStage := 1;
                    iSp3_TightenStage := 1;
                    iSp4_TightenStage := 1;
                    iSp5_TightenStage := 1;
                    iSp6_TightenStage := 1;
                    iSp7_TightenStage := 1;
                    iSp8_TightenStage := 1;
                    IF bSp1_SocketEngaged AND bSp2_SocketEngaged AND bSp3_SocketEngaged AND bSp4_SocketEngaged AND bSp5_SocketEngaged AND bSp6_SocketEngaged AND bSp7_SocketEngaged AND bSp8_SocketEngaged THEN
                        iStationSubStep := 30;
                        rSubStepDwell_ms := 0.0;
                    ELSIF rSubStepDwell_ms > 2200.0 THEN
                        iStationSubStep := 90; (* Vision Socket Engagement Timeout *)
                        rSubStepDwell_ms := 0.0;
                    END_IF;

                30: (* SubStep 30: Synchronous High-Speed Rundown to Snug-Torque Threshold [Nm] *)
                    IF bSp1_SnugReached THEN
                        iSp1_TightenStage := 3; (* Wait-at-Snug *)
                    ELSE
                        iSp1_TightenStage := 2; (* Active Rundown *)
                    END_IF;
                    IF bSp2_SnugReached THEN
                        iSp2_TightenStage := 3; (* Wait-at-Snug *)
                    ELSE
                        iSp2_TightenStage := 2; (* Active Rundown *)
                    END_IF;
                    IF bSp3_SnugReached THEN
                        iSp3_TightenStage := 3; (* Wait-at-Snug *)
                    ELSE
                        iSp3_TightenStage := 2; (* Active Rundown *)
                    END_IF;
                    IF bSp4_SnugReached THEN
                        iSp4_TightenStage := 3; (* Wait-at-Snug *)
                    ELSE
                        iSp4_TightenStage := 2; (* Active Rundown *)
                    END_IF;
                    IF bSp5_SnugReached THEN
                        iSp5_TightenStage := 3; (* Wait-at-Snug *)
                    ELSE
                        iSp5_TightenStage := 2; (* Active Rundown *)
                    END_IF;
                    IF bSp6_SnugReached THEN
                        iSp6_TightenStage := 3; (* Wait-at-Snug *)
                    ELSE
                        iSp6_TightenStage := 2; (* Active Rundown *)
                    END_IF;
                    IF bSp7_SnugReached THEN
                        iSp7_TightenStage := 3; (* Wait-at-Snug *)
                    ELSE
                        iSp7_TightenStage := 2; (* Active Rundown *)
                    END_IF;
                    IF bSp8_SnugReached THEN
                        iSp8_TightenStage := 3; (* Wait-at-Snug *)
                    ELSE
                        iSp8_TightenStage := 2; (* Active Rundown *)
                    END_IF;
                    IF bAnySpindleNOK THEN
                        iStationSubStep := 90;
                        rSubStepDwell_ms := 0.0;
                    ELSIF bAllSpindlesSnug THEN
                        iStationSubStep := 40;
                        rSubStepDwell_ms := 0.0;
                    ELSIF rSubStepDwell_ms > 4500.0 THEN
                        iStationSubStep := 90; (* Rundown Snug Barrier Timeout *)
                        rSubStepDwell_ms := 0.0;
                    END_IF;

                40: (* SubStep 40: Simultaneous Yield-Point Angle & Final Torque Control *)
                    IF ((rSp1_AnglePostSnug_deg >= rTargetAngleAfterSnug_deg) AND (rSp1_Torq_Voted_Nm >= (rTargetTorque_Nm - rTorqueTolMinus_Nm))) OR bSp1_YieldDetected THEN
                        iSp1_TightenStage := 5; (* Hold Audit *)
                        bSp1_StageComplete := TRUE;
                        rOutSp1_FinalTorque_Nm := rSp1_Torq_Voted_Nm;
                        rOutSp1_FinalAngle_deg := rSp1_AnglePostSnug_deg;
                        rOutSp1_EstClampLoad_kN := rSp1_EstClampLoad_kN;
                    ELSE
                        iSp1_TightenStage := 4; (* Active Angle/Yield Ramp *)
                    END_IF;
                    IF ((rSp2_AnglePostSnug_deg >= rTargetAngleAfterSnug_deg) AND (rSp2_Torq_Voted_Nm >= (rTargetTorque_Nm - rTorqueTolMinus_Nm))) OR bSp2_YieldDetected THEN
                        iSp2_TightenStage := 5; (* Hold Audit *)
                        bSp2_StageComplete := TRUE;
                        rOutSp2_FinalTorque_Nm := rSp2_Torq_Voted_Nm;
                        rOutSp2_FinalAngle_deg := rSp2_AnglePostSnug_deg;
                        rOutSp2_EstClampLoad_kN := rSp2_EstClampLoad_kN;
                    ELSE
                        iSp2_TightenStage := 4; (* Active Angle/Yield Ramp *)
                    END_IF;
                    IF ((rSp3_AnglePostSnug_deg >= rTargetAngleAfterSnug_deg) AND (rSp3_Torq_Voted_Nm >= (rTargetTorque_Nm - rTorqueTolMinus_Nm))) OR bSp3_YieldDetected THEN
                        iSp3_TightenStage := 5; (* Hold Audit *)
                        bSp3_StageComplete := TRUE;
                        rOutSp3_FinalTorque_Nm := rSp3_Torq_Voted_Nm;
                        rOutSp3_FinalAngle_deg := rSp3_AnglePostSnug_deg;
                        rOutSp3_EstClampLoad_kN := rSp3_EstClampLoad_kN;
                    ELSE
                        iSp3_TightenStage := 4; (* Active Angle/Yield Ramp *)
                    END_IF;
                    IF ((rSp4_AnglePostSnug_deg >= rTargetAngleAfterSnug_deg) AND (rSp4_Torq_Voted_Nm >= (rTargetTorque_Nm - rTorqueTolMinus_Nm))) OR bSp4_YieldDetected THEN
                        iSp4_TightenStage := 5; (* Hold Audit *)
                        bSp4_StageComplete := TRUE;
                        rOutSp4_FinalTorque_Nm := rSp4_Torq_Voted_Nm;
                        rOutSp4_FinalAngle_deg := rSp4_AnglePostSnug_deg;
                        rOutSp4_EstClampLoad_kN := rSp4_EstClampLoad_kN;
                    ELSE
                        iSp4_TightenStage := 4; (* Active Angle/Yield Ramp *)
                    END_IF;
                    IF ((rSp5_AnglePostSnug_deg >= rTargetAngleAfterSnug_deg) AND (rSp5_Torq_Voted_Nm >= (rTargetTorque_Nm - rTorqueTolMinus_Nm))) OR bSp5_YieldDetected THEN
                        iSp5_TightenStage := 5; (* Hold Audit *)
                        bSp5_StageComplete := TRUE;
                        rOutSp5_FinalTorque_Nm := rSp5_Torq_Voted_Nm;
                        rOutSp5_FinalAngle_deg := rSp5_AnglePostSnug_deg;
                        rOutSp5_EstClampLoad_kN := rSp5_EstClampLoad_kN;
                    ELSE
                        iSp5_TightenStage := 4; (* Active Angle/Yield Ramp *)
                    END_IF;
                    IF ((rSp6_AnglePostSnug_deg >= rTargetAngleAfterSnug_deg) AND (rSp6_Torq_Voted_Nm >= (rTargetTorque_Nm - rTorqueTolMinus_Nm))) OR bSp6_YieldDetected THEN
                        iSp6_TightenStage := 5; (* Hold Audit *)
                        bSp6_StageComplete := TRUE;
                        rOutSp6_FinalTorque_Nm := rSp6_Torq_Voted_Nm;
                        rOutSp6_FinalAngle_deg := rSp6_AnglePostSnug_deg;
                        rOutSp6_EstClampLoad_kN := rSp6_EstClampLoad_kN;
                    ELSE
                        iSp6_TightenStage := 4; (* Active Angle/Yield Ramp *)
                    END_IF;
                    IF ((rSp7_AnglePostSnug_deg >= rTargetAngleAfterSnug_deg) AND (rSp7_Torq_Voted_Nm >= (rTargetTorque_Nm - rTorqueTolMinus_Nm))) OR bSp7_YieldDetected THEN
                        iSp7_TightenStage := 5; (* Hold Audit *)
                        bSp7_StageComplete := TRUE;
                        rOutSp7_FinalTorque_Nm := rSp7_Torq_Voted_Nm;
                        rOutSp7_FinalAngle_deg := rSp7_AnglePostSnug_deg;
                        rOutSp7_EstClampLoad_kN := rSp7_EstClampLoad_kN;
                    ELSE
                        iSp7_TightenStage := 4; (* Active Angle/Yield Ramp *)
                    END_IF;
                    IF ((rSp8_AnglePostSnug_deg >= rTargetAngleAfterSnug_deg) AND (rSp8_Torq_Voted_Nm >= (rTargetTorque_Nm - rTorqueTolMinus_Nm))) OR bSp8_YieldDetected THEN
                        iSp8_TightenStage := 5; (* Hold Audit *)
                        bSp8_StageComplete := TRUE;
                        rOutSp8_FinalTorque_Nm := rSp8_Torq_Voted_Nm;
                        rOutSp8_FinalAngle_deg := rSp8_AnglePostSnug_deg;
                        rOutSp8_EstClampLoad_kN := rSp8_EstClampLoad_kN;
                    ELSE
                        iSp8_TightenStage := 4; (* Active Angle/Yield Ramp *)
                    END_IF;
                    IF bAnySpindleNOK THEN
                        iStationSubStep := 90;
                        rSubStepDwell_ms := 0.0;
                    ELSIF bAllSpindlesDone THEN
                        iStationSubStep := 50;
                        rSubStepDwell_ms := 0.0;
                        rPostHoldDwell_ms := 0.0;
                    ELSIF rSubStepDwell_ms > 5000.0 THEN
                        iStationSubStep := 90;
                        rSubStepDwell_ms := 0.0;
                    END_IF;

                50: (* SubStep 50: Post-Tightening Torque-Decay & Clamp-Load VDI/VDE 2862 Class A Audit *)
                    rPostHoldDwell_ms := rPostHoldDwell_ms + rScanTime_ms;
                    iSp1_TightenStage := 5;
                    iSp2_TightenStage := 5;
                    iSp3_TightenStage := 5;
                    iSp4_TightenStage := 5;
                    iSp5_TightenStage := 5;
                    iSp6_TightenStage := 5;
                    iSp7_TightenStage := 5;
                    iSp8_TightenStage := 5;
                    IF rPostHoldDwell_ms >= 180.0 THEN
                        IF (rOutSp1_FinalTorque_Nm >= (rTargetTorque_Nm - rTorqueTolMinus_Nm)) AND (rOutSp1_FinalTorque_Nm <= (rTargetTorque_Nm + rTorqueTolPlus_Nm)) AND (rOutSp1_FinalAngle_deg >= (rTargetAngleAfterSnug_deg - rAngleTolMinus_deg)) AND (rOutSp1_FinalAngle_deg <= (rTargetAngleAfterSnug_deg + rAngleTolPlus_deg)) AND (rOutSp1_EstClampLoad_kN >= (rTargetClampLoad_kN * 0.90)) THEN
                            bOutSp1_JointOK := TRUE;
                            bOutSp1_JointNOK := FALSE;
                        ELSE
                            bOutSp1_JointOK := FALSE;
                            bOutSp1_JointNOK := TRUE;
                        END_IF;
                        IF (rOutSp2_FinalTorque_Nm >= (rTargetTorque_Nm - rTorqueTolMinus_Nm)) AND (rOutSp2_FinalTorque_Nm <= (rTargetTorque_Nm + rTorqueTolPlus_Nm)) AND (rOutSp2_FinalAngle_deg >= (rTargetAngleAfterSnug_deg - rAngleTolMinus_deg)) AND (rOutSp2_FinalAngle_deg <= (rTargetAngleAfterSnug_deg + rAngleTolPlus_deg)) AND (rOutSp2_EstClampLoad_kN >= (rTargetClampLoad_kN * 0.90)) THEN
                            bOutSp2_JointOK := TRUE;
                            bOutSp2_JointNOK := FALSE;
                        ELSE
                            bOutSp2_JointOK := FALSE;
                            bOutSp2_JointNOK := TRUE;
                        END_IF;
                        IF (rOutSp3_FinalTorque_Nm >= (rTargetTorque_Nm - rTorqueTolMinus_Nm)) AND (rOutSp3_FinalTorque_Nm <= (rTargetTorque_Nm + rTorqueTolPlus_Nm)) AND (rOutSp3_FinalAngle_deg >= (rTargetAngleAfterSnug_deg - rAngleTolMinus_deg)) AND (rOutSp3_FinalAngle_deg <= (rTargetAngleAfterSnug_deg + rAngleTolPlus_deg)) AND (rOutSp3_EstClampLoad_kN >= (rTargetClampLoad_kN * 0.90)) THEN
                            bOutSp3_JointOK := TRUE;
                            bOutSp3_JointNOK := FALSE;
                        ELSE
                            bOutSp3_JointOK := FALSE;
                            bOutSp3_JointNOK := TRUE;
                        END_IF;
                        IF (rOutSp4_FinalTorque_Nm >= (rTargetTorque_Nm - rTorqueTolMinus_Nm)) AND (rOutSp4_FinalTorque_Nm <= (rTargetTorque_Nm + rTorqueTolPlus_Nm)) AND (rOutSp4_FinalAngle_deg >= (rTargetAngleAfterSnug_deg - rAngleTolMinus_deg)) AND (rOutSp4_FinalAngle_deg <= (rTargetAngleAfterSnug_deg + rAngleTolPlus_deg)) AND (rOutSp4_EstClampLoad_kN >= (rTargetClampLoad_kN * 0.90)) THEN
                            bOutSp4_JointOK := TRUE;
                            bOutSp4_JointNOK := FALSE;
                        ELSE
                            bOutSp4_JointOK := FALSE;
                            bOutSp4_JointNOK := TRUE;
                        END_IF;
                        IF (rOutSp5_FinalTorque_Nm >= (rTargetTorque_Nm - rTorqueTolMinus_Nm)) AND (rOutSp5_FinalTorque_Nm <= (rTargetTorque_Nm + rTorqueTolPlus_Nm)) AND (rOutSp5_FinalAngle_deg >= (rTargetAngleAfterSnug_deg - rAngleTolMinus_deg)) AND (rOutSp5_FinalAngle_deg <= (rTargetAngleAfterSnug_deg + rAngleTolPlus_deg)) AND (rOutSp5_EstClampLoad_kN >= (rTargetClampLoad_kN * 0.90)) THEN
                            bOutSp5_JointOK := TRUE;
                            bOutSp5_JointNOK := FALSE;
                        ELSE
                            bOutSp5_JointOK := FALSE;
                            bOutSp5_JointNOK := TRUE;
                        END_IF;
                        IF (rOutSp6_FinalTorque_Nm >= (rTargetTorque_Nm - rTorqueTolMinus_Nm)) AND (rOutSp6_FinalTorque_Nm <= (rTargetTorque_Nm + rTorqueTolPlus_Nm)) AND (rOutSp6_FinalAngle_deg >= (rTargetAngleAfterSnug_deg - rAngleTolMinus_deg)) AND (rOutSp6_FinalAngle_deg <= (rTargetAngleAfterSnug_deg + rAngleTolPlus_deg)) AND (rOutSp6_EstClampLoad_kN >= (rTargetClampLoad_kN * 0.90)) THEN
                            bOutSp6_JointOK := TRUE;
                            bOutSp6_JointNOK := FALSE;
                        ELSE
                            bOutSp6_JointOK := FALSE;
                            bOutSp6_JointNOK := TRUE;
                        END_IF;
                        IF (rOutSp7_FinalTorque_Nm >= (rTargetTorque_Nm - rTorqueTolMinus_Nm)) AND (rOutSp7_FinalTorque_Nm <= (rTargetTorque_Nm + rTorqueTolPlus_Nm)) AND (rOutSp7_FinalAngle_deg >= (rTargetAngleAfterSnug_deg - rAngleTolMinus_deg)) AND (rOutSp7_FinalAngle_deg <= (rTargetAngleAfterSnug_deg + rAngleTolPlus_deg)) AND (rOutSp7_EstClampLoad_kN >= (rTargetClampLoad_kN * 0.90)) THEN
                            bOutSp7_JointOK := TRUE;
                            bOutSp7_JointNOK := FALSE;
                        ELSE
                            bOutSp7_JointOK := FALSE;
                            bOutSp7_JointNOK := TRUE;
                        END_IF;
                        IF (rOutSp8_FinalTorque_Nm >= (rTargetTorque_Nm - rTorqueTolMinus_Nm)) AND (rOutSp8_FinalTorque_Nm <= (rTargetTorque_Nm + rTorqueTolPlus_Nm)) AND (rOutSp8_FinalAngle_deg >= (rTargetAngleAfterSnug_deg - rAngleTolMinus_deg)) AND (rOutSp8_FinalAngle_deg <= (rTargetAngleAfterSnug_deg + rAngleTolPlus_deg)) AND (rOutSp8_EstClampLoad_kN >= (rTargetClampLoad_kN * 0.90)) THEN
                            bOutSp8_JointOK := TRUE;
                            bOutSp8_JointNOK := FALSE;
                        ELSE
                            bOutSp8_JointOK := FALSE;
                            bOutSp8_JointNOK := TRUE;
                        END_IF;
                        iStationSubStep := 60;
                        rSubStepDwell_ms := 0.0;
                    END_IF;

                60: (* SubStep 60: Retract Multi-Spindle Head & Unclamp Subframe Fixture *)
                    iSp1_TightenStage := 6;
                    iSp2_TightenStage := 6;
                    iSp3_TightenStage := 6;
                    iSp4_TightenStage := 6;
                    iSp5_TightenStage := 6;
                    iSp6_TightenStage := 6;
                    iSp7_TightenStage := 6;
                    iSp8_TightenStage := 6;
                    rCmdZSlidePos_mm := 0.0;
                    rCmdZSlideSpeed_mm_s := 200.0;
                    bCmdFixtureClamp := FALSE;
                    bCmdFixtureUnclamp := TRUE;
                    IF bSpindleHeadRetracted AND bFixtureUnclampedFeedback THEN
                        IF bOutSp1_JointOK AND bOutSp2_JointOK AND bOutSp3_JointOK AND bOutSp4_JointOK AND bOutSp5_JointOK AND bOutSp6_JointOK AND bOutSp7_JointOK AND bOutSp8_JointOK THEN
                            bCyclePassOK := TRUE;
                            bCycleFailNOK := FALSE;
                        ELSE
                            bCyclePassOK := FALSE;
                            bCycleFailNOK := TRUE;
                        END_IF;
                        udiCompletedChassisCount := udiCompletedChassisCount + 1;
                        iPackML_State := 16; (* Completing *)
                    END_IF;

                90: (* SubStep 90: Faulted Fastening Abort — Zero Spindle Torques & Safe Retract *)
                    iSp1_TightenStage := 9;
                    IF NOT bOutSp1_JointOK THEN bOutSp1_JointNOK := TRUE; END_IF;
                    iSp2_TightenStage := 9;
                    IF NOT bOutSp2_JointOK THEN bOutSp2_JointNOK := TRUE; END_IF;
                    iSp3_TightenStage := 9;
                    IF NOT bOutSp3_JointOK THEN bOutSp3_JointNOK := TRUE; END_IF;
                    iSp4_TightenStage := 9;
                    IF NOT bOutSp4_JointOK THEN bOutSp4_JointNOK := TRUE; END_IF;
                    iSp5_TightenStage := 9;
                    IF NOT bOutSp5_JointOK THEN bOutSp5_JointNOK := TRUE; END_IF;
                    iSp6_TightenStage := 9;
                    IF NOT bOutSp6_JointOK THEN bOutSp6_JointNOK := TRUE; END_IF;
                    iSp7_TightenStage := 9;
                    IF NOT bOutSp7_JointOK THEN bOutSp7_JointNOK := TRUE; END_IF;
                    iSp8_TightenStage := 9;
                    IF NOT bOutSp8_JointOK THEN bOutSp8_JointNOK := TRUE; END_IF;
                    bCyclePassOK := FALSE;
                    bCycleFailNOK := TRUE;
                    rCmdZSlidePos_mm := 0.0;
                    rCmdZSlideSpeed_mm_s := 150.0;
                    bCmdFixtureClamp := FALSE;
                    bCmdFixtureUnclamp := TRUE;
                    IF bSpindleHeadRetracted AND bFixtureUnclampedFeedback THEN
                        iPackML_State := 16; (* Completing with NOK verdict *)
                    END_IF;

                ELSE
                    iStationSubStep := 90;
            END_CASE;
        END_IF;

    16: (* COMPLETING — Finalize MES traceability & transition to Complete [enum] *)
        bStationReady := FALSE;
        bCycleActive := FALSE;
        IF rPackML_StateDwell_ms >= 80.0 THEN
            iPackML_State := 17; (* Complete *)
        END_IF;

    17: (* COMPLETE — Hold chassis Pass/NOK verdict until Reset or chassis departure [enum] *)
        bStationReady := FALSE;
        bCycleActive := FALSE;
        IF bCmdStop THEN
            iPackML_State := 7; (* Stopping *)
        ELSIF (bCmdReset AND (NOT bCmdResetPrev)) OR (NOT bChassisInPosition) THEN
            iPackML_State := 15; (* Resetting *)
        END_IF;

    10: (* HOLDING — Bumpless torque ramp-down & Z-slide pause [enum] *)
        bStationReady := FALSE;
        bCycleActive := TRUE;
        rCmdZSlideSpeed_mm_s := 0.0;
        IF rPackML_StateDwell_ms >= 120.0 THEN
            iPackML_State := 11; (* Held *)
        END_IF;

    11: (* HELD — Maintain hydraulic clamp & await Unhold or Stop [enum] *)
        bStationReady := FALSE;
        bCycleActive := FALSE;
        IF bCmdStop THEN
            iPackML_State := 7; (* Stopping *)
        ELSIF bCmdUnhold AND bSafetyHealthy AND (NOT bAlarmCriticalTrip) THEN
            iPackML_State := 12; (* Unholding *)
        END_IF;

    12: (* UNHOLDING — Re-verify clamp pressure & resume Execute sub-step [enum] *)
        bStationReady := FALSE;
        bCycleActive := TRUE;
        IF bFixtureClampedFeedback AND (rTMR_ClampPress_Voted >= 150.0) AND (rPackML_StateDwell_ms >= 100.0) THEN
            iPackML_State := 6; (* Execute *)
        END_IF;

    13: (* SUSPENDING — Upstream AGV / downstream buffer starve pause [enum] *)
        bStationReady := FALSE;
        bCycleActive := FALSE;
        rCmdZSlideSpeed_mm_s := 0.0;
        IF rPackML_StateDwell_ms >= 100.0 THEN
            iPackML_State := 5; (* Suspended *)
        END_IF;

    5: (* SUSPENDED — Waiting for upstream/downstream line clearance [enum] *)
        bStationReady := FALSE;
        bCycleActive := FALSE;
        IF bCmdStop THEN
            iPackML_State := 7; (* Stopping *)
        ELSIF bCmdUnsuspend AND (NOT bCmdSuspend) THEN
            iPackML_State := 14; (* Unsuspending *)
        END_IF;

    14: (* UNSUSPENDING — Resume station readiness or active execution [enum] *)
        bStationReady := FALSE;
        IF rPackML_StateDwell_ms >= 100.0 THEN
            IF iStationSubStep >= 10 THEN
                iPackML_State := 6; (* Execute *)
            ELSE
                iPackML_State := 4; (* Idle *)
            END_IF;
        END_IF;

    7: (* STOPPING — Controlled stop, retract Z-head & release hydraulic clamps [enum] *)
        bStationReady := FALSE;
        bCycleActive := FALSE;
        rCmdZSlidePos_mm := 0.0;
        rCmdZSlideSpeed_mm_s := 100.0;
        bCmdFixtureClamp := FALSE;
        bCmdFixtureUnclamp := TRUE;
        iSp1_TightenStage := 0;
        iSp2_TightenStage := 0;
        iSp3_TightenStage := 0;
        iSp4_TightenStage := 0;
        iSp5_TightenStage := 0;
        iSp6_TightenStage := 0;
        iSp7_TightenStage := 0;
        iSp8_TightenStage := 0;
        IF bSpindleHeadRetracted AND bFixtureUnclampedFeedback AND (rPackML_StateDwell_ms >= 150.0) THEN
            iPackML_State := 2; (* Stopped *)
        END_IF;

    8: (* ABORTING — Immediate energy removal, STO/SS1 engagement & latch fault [enum] *)
        bStationReady := FALSE;
        bCycleActive := FALSE;
        rCmdZSlideSpeed_mm_s := 0.0;
        bCmdFixtureClamp := FALSE;
        bCmdFixtureUnclamp := FALSE;
        iSp1_TightenStage := 9;
        iSp2_TightenStage := 9;
        iSp3_TightenStage := 9;
        iSp4_TightenStage := 9;
        iSp5_TightenStage := 9;
        iSp6_TightenStage := 9;
        iSp7_TightenStage := 9;
        iSp8_TightenStage := 9;
        IF rPackML_StateDwell_ms >= 80.0 THEN
            iPackML_State := 9; (* Aborted *)
        END_IF;

    9: (* ABORTED — Safe energy-isolated state awaiting Clear command [enum] *)
        bStationReady := FALSE;
        bCycleActive := FALSE;
        IF bCmdClear AND bSafetyHealthy AND (NOT bAlarmCriticalTrip) THEN
            iPackML_State := 1; (* Clearing *)
        END_IF;

    ELSE
        iPackML_State := 8; (* Invalid State -> Aborting *)
END_CASE;

bCmdStartPrev := bCmdStart;
bCmdResetPrev := bCmdReset;

(* ============================================================================ *)
(* PHASE 5: ANSI/ISA-18.2 MULTI-TIER PROCESS ALARMS WITH DEADBAND HYSTERESIS,   *)
(*          DEBOUNCE TIMERS, OPERATOR ACKNOWLEDGEMENT & PRIORITY ESCALATION     *)
(* ============================================================================ *)

(* --- ISA-18.2 Station Group: ALM_ClampPress [bar] --- *)
IF (rTMR_ClampPress_Voted >= rALM_ClampPress_H_Lim) OR (rTMR_ClampPress_Voted <= rALM_ClampPress_L_Lim) THEN
    rALM_ClampPress_DebTmr_ms := rALM_ClampPress_DebTmr_ms + rScanTime_ms;
ELSE
    IF rALM_ClampPress_DebTmr_ms > rScanTime_ms THEN
        rALM_ClampPress_DebTmr_ms := rALM_ClampPress_DebTmr_ms - rScanTime_ms;
    ELSE
        rALM_ClampPress_DebTmr_ms := 0.0;
    END_IF;
END_IF;

(* Hi-Hi Alarm Evaluation with Deadband Hysteresis [bar] *)
IF (NOT bALM_ClampPress_HH_Act) AND (rTMR_ClampPress_Voted >= rALM_ClampPress_HH_Lim) AND (rALM_ClampPress_DebTmr_ms >= 120.0) THEN
    bALM_ClampPress_HH_Act := TRUE;
    bALM_ClampPress_Acked := FALSE;
ELSIF bALM_ClampPress_HH_Act AND (rTMR_ClampPress_Voted < (rALM_ClampPress_HH_Lim - rALM_ClampPress_Deadband)) THEN
    bALM_ClampPress_HH_Act := FALSE;
END_IF;

(* High Advisory Alarm Evaluation with Deadband Hysteresis [bar] *)
IF (NOT bALM_ClampPress_H_Act) AND (rTMR_ClampPress_Voted >= rALM_ClampPress_H_Lim) AND (rALM_ClampPress_DebTmr_ms >= 120.0) THEN
    bALM_ClampPress_H_Act := TRUE;
    bALM_ClampPress_Acked := FALSE;
ELSIF bALM_ClampPress_H_Act AND (rTMR_ClampPress_Voted < (rALM_ClampPress_H_Lim - rALM_ClampPress_Deadband)) THEN
    bALM_ClampPress_H_Act := FALSE;
END_IF;

(* Low Advisory Alarm Evaluation with Deadband Hysteresis [bar] *)
IF (rALM_ClampPress_L_Lim > 0.0) THEN
    IF (NOT bALM_ClampPress_L_Act) AND (rTMR_ClampPress_Voted <= rALM_ClampPress_L_Lim) AND (rALM_ClampPress_DebTmr_ms >= 120.0) THEN
        bALM_ClampPress_L_Act := TRUE;
        bALM_ClampPress_Acked := FALSE;
    ELSIF bALM_ClampPress_L_Act AND (rTMR_ClampPress_Voted > (rALM_ClampPress_L_Lim + rALM_ClampPress_Deadband)) THEN
        bALM_ClampPress_L_Act := FALSE;
    END_IF;
ELSE
    bALM_ClampPress_L_Act := FALSE;
END_IF;

(* Lo-Lo Alarm Evaluation with Deadband Hysteresis [bar] *)
IF (rALM_ClampPress_LL_Lim > 0.0) THEN
    IF (NOT bALM_ClampPress_LL_Act) AND (rTMR_ClampPress_Voted <= rALM_ClampPress_LL_Lim) AND (rALM_ClampPress_DebTmr_ms >= 120.0) THEN
        bALM_ClampPress_LL_Act := TRUE;
        bALM_ClampPress_Acked := FALSE;
    ELSIF bALM_ClampPress_LL_Act AND (rTMR_ClampPress_Voted > (rALM_ClampPress_LL_Lim + rALM_ClampPress_Deadband)) THEN
        bALM_ClampPress_LL_Act := FALSE;
    END_IF;
ELSE
    bALM_ClampPress_LL_Act := FALSE;
END_IF;

(* ISA-18.2 Operator Acknowledge & Priority Escalation *)
IF bAckAllAlarms THEN bALM_ClampPress_Acked := TRUE; END_IF;
IF bALM_ClampPress_HH_Act OR bALM_ClampPress_LL_Act THEN
    iALM_ClampPress_Priority := 1; (* Priority 1: Critical Trip *)
ELSIF bALM_ClampPress_H_Act OR bALM_ClampPress_L_Act THEN
    iALM_ClampPress_Priority := 2; (* Priority 2: High Advisory *)
ELSE
    iALM_ClampPress_Priority := 0;
END_IF;

(* --- ISA-18.2 Station Group: ALM_SpindleTemp [deg C] --- *)
IF (rTMR_SpindleTemp_Voted >= rALM_SpindleTemp_H_Lim) OR (rTMR_SpindleTemp_Voted <= rALM_SpindleTemp_L_Lim) THEN
    rALM_SpindleTemp_DebTmr_ms := rALM_SpindleTemp_DebTmr_ms + rScanTime_ms;
ELSE
    IF rALM_SpindleTemp_DebTmr_ms > rScanTime_ms THEN
        rALM_SpindleTemp_DebTmr_ms := rALM_SpindleTemp_DebTmr_ms - rScanTime_ms;
    ELSE
        rALM_SpindleTemp_DebTmr_ms := 0.0;
    END_IF;
END_IF;

(* Hi-Hi Alarm Evaluation with Deadband Hysteresis [deg C] *)
IF (NOT bALM_SpindleTemp_HH_Act) AND (rTMR_SpindleTemp_Voted >= rALM_SpindleTemp_HH_Lim) AND (rALM_SpindleTemp_DebTmr_ms >= 250.0) THEN
    bALM_SpindleTemp_HH_Act := TRUE;
    bALM_SpindleTemp_Acked := FALSE;
ELSIF bALM_SpindleTemp_HH_Act AND (rTMR_SpindleTemp_Voted < (rALM_SpindleTemp_HH_Lim - rALM_SpindleTemp_Deadband)) THEN
    bALM_SpindleTemp_HH_Act := FALSE;
END_IF;

(* High Advisory Alarm Evaluation with Deadband Hysteresis [deg C] *)
IF (NOT bALM_SpindleTemp_H_Act) AND (rTMR_SpindleTemp_Voted >= rALM_SpindleTemp_H_Lim) AND (rALM_SpindleTemp_DebTmr_ms >= 250.0) THEN
    bALM_SpindleTemp_H_Act := TRUE;
    bALM_SpindleTemp_Acked := FALSE;
ELSIF bALM_SpindleTemp_H_Act AND (rTMR_SpindleTemp_Voted < (rALM_SpindleTemp_H_Lim - rALM_SpindleTemp_Deadband)) THEN
    bALM_SpindleTemp_H_Act := FALSE;
END_IF;

(* Low Advisory Alarm Evaluation with Deadband Hysteresis [deg C] *)
IF (rALM_SpindleTemp_L_Lim > 0.0) THEN
    IF (NOT bALM_SpindleTemp_L_Act) AND (rTMR_SpindleTemp_Voted <= rALM_SpindleTemp_L_Lim) AND (rALM_SpindleTemp_DebTmr_ms >= 250.0) THEN
        bALM_SpindleTemp_L_Act := TRUE;
        bALM_SpindleTemp_Acked := FALSE;
    ELSIF bALM_SpindleTemp_L_Act AND (rTMR_SpindleTemp_Voted > (rALM_SpindleTemp_L_Lim + rALM_SpindleTemp_Deadband)) THEN
        bALM_SpindleTemp_L_Act := FALSE;
    END_IF;
ELSE
    bALM_SpindleTemp_L_Act := FALSE;
END_IF;

(* Lo-Lo Alarm Evaluation with Deadband Hysteresis [deg C] *)
IF (rALM_SpindleTemp_LL_Lim > 0.0) THEN
    IF (NOT bALM_SpindleTemp_LL_Act) AND (rTMR_SpindleTemp_Voted <= rALM_SpindleTemp_LL_Lim) AND (rALM_SpindleTemp_DebTmr_ms >= 250.0) THEN
        bALM_SpindleTemp_LL_Act := TRUE;
        bALM_SpindleTemp_Acked := FALSE;
    ELSIF bALM_SpindleTemp_LL_Act AND (rTMR_SpindleTemp_Voted > (rALM_SpindleTemp_LL_Lim + rALM_SpindleTemp_Deadband)) THEN
        bALM_SpindleTemp_LL_Act := FALSE;
    END_IF;
ELSE
    bALM_SpindleTemp_LL_Act := FALSE;
END_IF;

(* ISA-18.2 Operator Acknowledge & Priority Escalation *)
IF bAckAllAlarms THEN bALM_SpindleTemp_Acked := TRUE; END_IF;
IF bALM_SpindleTemp_HH_Act OR bALM_SpindleTemp_LL_Act THEN
    iALM_SpindleTemp_Priority := 1; (* Priority 1: Critical Trip *)
ELSIF bALM_SpindleTemp_H_Act OR bALM_SpindleTemp_L_Act THEN
    iALM_SpindleTemp_Priority := 2; (* Priority 2: High Advisory *)
ELSE
    iALM_SpindleTemp_Priority := 0;
END_IF;

(* --- ISA-18.2 Station Group: ALM_DCBusLoad [%] --- *)
IF (rTMR_DCBusLoad_Voted >= rALM_DCBusLoad_H_Lim) OR (rTMR_DCBusLoad_Voted <= rALM_DCBusLoad_L_Lim) THEN
    rALM_DCBusLoad_DebTmr_ms := rALM_DCBusLoad_DebTmr_ms + rScanTime_ms;
ELSE
    IF rALM_DCBusLoad_DebTmr_ms > rScanTime_ms THEN
        rALM_DCBusLoad_DebTmr_ms := rALM_DCBusLoad_DebTmr_ms - rScanTime_ms;
    ELSE
        rALM_DCBusLoad_DebTmr_ms := 0.0;
    END_IF;
END_IF;

(* Hi-Hi Alarm Evaluation with Deadband Hysteresis [%] *)
IF (NOT bALM_DCBusLoad_HH_Act) AND (rTMR_DCBusLoad_Voted >= rALM_DCBusLoad_HH_Lim) AND (rALM_DCBusLoad_DebTmr_ms >= 100.0) THEN
    bALM_DCBusLoad_HH_Act := TRUE;
    bALM_DCBusLoad_Acked := FALSE;
ELSIF bALM_DCBusLoad_HH_Act AND (rTMR_DCBusLoad_Voted < (rALM_DCBusLoad_HH_Lim - rALM_DCBusLoad_Deadband)) THEN
    bALM_DCBusLoad_HH_Act := FALSE;
END_IF;

(* High Advisory Alarm Evaluation with Deadband Hysteresis [%] *)
IF (NOT bALM_DCBusLoad_H_Act) AND (rTMR_DCBusLoad_Voted >= rALM_DCBusLoad_H_Lim) AND (rALM_DCBusLoad_DebTmr_ms >= 100.0) THEN
    bALM_DCBusLoad_H_Act := TRUE;
    bALM_DCBusLoad_Acked := FALSE;
ELSIF bALM_DCBusLoad_H_Act AND (rTMR_DCBusLoad_Voted < (rALM_DCBusLoad_H_Lim - rALM_DCBusLoad_Deadband)) THEN
    bALM_DCBusLoad_H_Act := FALSE;
END_IF;

(* Low Advisory Alarm Evaluation with Deadband Hysteresis [%] *)
IF (rALM_DCBusLoad_L_Lim > 0.0) THEN
    IF (NOT bALM_DCBusLoad_L_Act) AND (rTMR_DCBusLoad_Voted <= rALM_DCBusLoad_L_Lim) AND (rALM_DCBusLoad_DebTmr_ms >= 100.0) THEN
        bALM_DCBusLoad_L_Act := TRUE;
        bALM_DCBusLoad_Acked := FALSE;
    ELSIF bALM_DCBusLoad_L_Act AND (rTMR_DCBusLoad_Voted > (rALM_DCBusLoad_L_Lim + rALM_DCBusLoad_Deadband)) THEN
        bALM_DCBusLoad_L_Act := FALSE;
    END_IF;
ELSE
    bALM_DCBusLoad_L_Act := FALSE;
END_IF;

(* Lo-Lo Alarm Evaluation with Deadband Hysteresis [%] *)
IF (rALM_DCBusLoad_LL_Lim > 0.0) THEN
    IF (NOT bALM_DCBusLoad_LL_Act) AND (rTMR_DCBusLoad_Voted <= rALM_DCBusLoad_LL_Lim) AND (rALM_DCBusLoad_DebTmr_ms >= 100.0) THEN
        bALM_DCBusLoad_LL_Act := TRUE;
        bALM_DCBusLoad_Acked := FALSE;
    ELSIF bALM_DCBusLoad_LL_Act AND (rTMR_DCBusLoad_Voted > (rALM_DCBusLoad_LL_Lim + rALM_DCBusLoad_Deadband)) THEN
        bALM_DCBusLoad_LL_Act := FALSE;
    END_IF;
ELSE
    bALM_DCBusLoad_LL_Act := FALSE;
END_IF;

(* ISA-18.2 Operator Acknowledge & Priority Escalation *)
IF bAckAllAlarms THEN bALM_DCBusLoad_Acked := TRUE; END_IF;
IF bALM_DCBusLoad_HH_Act OR bALM_DCBusLoad_LL_Act THEN
    iALM_DCBusLoad_Priority := 1; (* Priority 1: Critical Trip *)
ELSIF bALM_DCBusLoad_H_Act OR bALM_DCBusLoad_L_Act THEN
    iALM_DCBusLoad_Priority := 2; (* Priority 2: High Advisory *)
ELSE
    iALM_DCBusLoad_Priority := 0;
END_IF;

(* --- ISA-18.2 Station Group: ALM_DatumForce [kN] --- *)
IF (rTMR_DatumForce_Voted >= rALM_DatumForce_H_Lim) OR (rTMR_DatumForce_Voted <= rALM_DatumForce_L_Lim) THEN
    rALM_DatumForce_DebTmr_ms := rALM_DatumForce_DebTmr_ms + rScanTime_ms;
ELSE
    IF rALM_DatumForce_DebTmr_ms > rScanTime_ms THEN
        rALM_DatumForce_DebTmr_ms := rALM_DatumForce_DebTmr_ms - rScanTime_ms;
    ELSE
        rALM_DatumForce_DebTmr_ms := 0.0;
    END_IF;
END_IF;

(* Hi-Hi Alarm Evaluation with Deadband Hysteresis [kN] *)
IF (NOT bALM_DatumForce_HH_Act) AND (rTMR_DatumForce_Voted >= rALM_DatumForce_HH_Lim) AND (rALM_DatumForce_DebTmr_ms >= 150.0) THEN
    bALM_DatumForce_HH_Act := TRUE;
    bALM_DatumForce_Acked := FALSE;
ELSIF bALM_DatumForce_HH_Act AND (rTMR_DatumForce_Voted < (rALM_DatumForce_HH_Lim - rALM_DatumForce_Deadband)) THEN
    bALM_DatumForce_HH_Act := FALSE;
END_IF;

(* High Advisory Alarm Evaluation with Deadband Hysteresis [kN] *)
IF (NOT bALM_DatumForce_H_Act) AND (rTMR_DatumForce_Voted >= rALM_DatumForce_H_Lim) AND (rALM_DatumForce_DebTmr_ms >= 150.0) THEN
    bALM_DatumForce_H_Act := TRUE;
    bALM_DatumForce_Acked := FALSE;
ELSIF bALM_DatumForce_H_Act AND (rTMR_DatumForce_Voted < (rALM_DatumForce_H_Lim - rALM_DatumForce_Deadband)) THEN
    bALM_DatumForce_H_Act := FALSE;
END_IF;

(* Low Advisory Alarm Evaluation with Deadband Hysteresis [kN] *)
IF (rALM_DatumForce_L_Lim > 0.0) THEN
    IF (NOT bALM_DatumForce_L_Act) AND (rTMR_DatumForce_Voted <= rALM_DatumForce_L_Lim) AND (rALM_DatumForce_DebTmr_ms >= 150.0) THEN
        bALM_DatumForce_L_Act := TRUE;
        bALM_DatumForce_Acked := FALSE;
    ELSIF bALM_DatumForce_L_Act AND (rTMR_DatumForce_Voted > (rALM_DatumForce_L_Lim + rALM_DatumForce_Deadband)) THEN
        bALM_DatumForce_L_Act := FALSE;
    END_IF;
ELSE
    bALM_DatumForce_L_Act := FALSE;
END_IF;

(* Lo-Lo Alarm Evaluation with Deadband Hysteresis [kN] *)
IF (rALM_DatumForce_LL_Lim > 0.0) THEN
    IF (NOT bALM_DatumForce_LL_Act) AND (rTMR_DatumForce_Voted <= rALM_DatumForce_LL_Lim) AND (rALM_DatumForce_DebTmr_ms >= 150.0) THEN
        bALM_DatumForce_LL_Act := TRUE;
        bALM_DatumForce_Acked := FALSE;
    ELSIF bALM_DatumForce_LL_Act AND (rTMR_DatumForce_Voted > (rALM_DatumForce_LL_Lim + rALM_DatumForce_Deadband)) THEN
        bALM_DatumForce_LL_Act := FALSE;
    END_IF;
ELSE
    bALM_DatumForce_LL_Act := FALSE;
END_IF;

(* ISA-18.2 Operator Acknowledge & Priority Escalation *)
IF bAckAllAlarms THEN bALM_DatumForce_Acked := TRUE; END_IF;
IF bALM_DatumForce_HH_Act OR bALM_DatumForce_LL_Act THEN
    iALM_DatumForce_Priority := 1; (* Priority 1: Critical Trip *)
ELSIF bALM_DatumForce_H_Act OR bALM_DatumForce_L_Act THEN
    iALM_DatumForce_Priority := 2; (* Priority 2: High Advisory *)
ELSE
    iALM_DatumForce_Priority := 0;
END_IF;

(* --- ISA-18.2 Station Group: ALM_CycleTime [ms] --- *)
IF (rActualCycleTime_ms >= rALM_CycleTime_H_Lim) OR (rActualCycleTime_ms <= rALM_CycleTime_L_Lim) THEN
    rALM_CycleTime_DebTmr_ms := rALM_CycleTime_DebTmr_ms + rScanTime_ms;
ELSE
    IF rALM_CycleTime_DebTmr_ms > rScanTime_ms THEN
        rALM_CycleTime_DebTmr_ms := rALM_CycleTime_DebTmr_ms - rScanTime_ms;
    ELSE
        rALM_CycleTime_DebTmr_ms := 0.0;
    END_IF;
END_IF;

(* Hi-Hi Alarm Evaluation with Deadband Hysteresis [ms] *)
IF (NOT bALM_CycleTime_HH_Act) AND (rActualCycleTime_ms >= rALM_CycleTime_HH_Lim) AND (rALM_CycleTime_DebTmr_ms >= 100.0) THEN
    bALM_CycleTime_HH_Act := TRUE;
    bALM_CycleTime_Acked := FALSE;
ELSIF bALM_CycleTime_HH_Act AND (rActualCycleTime_ms < (rALM_CycleTime_HH_Lim - rALM_CycleTime_Deadband)) THEN
    bALM_CycleTime_HH_Act := FALSE;
END_IF;

(* High Advisory Alarm Evaluation with Deadband Hysteresis [ms] *)
IF (NOT bALM_CycleTime_H_Act) AND (rActualCycleTime_ms >= rALM_CycleTime_H_Lim) AND (rALM_CycleTime_DebTmr_ms >= 100.0) THEN
    bALM_CycleTime_H_Act := TRUE;
    bALM_CycleTime_Acked := FALSE;
ELSIF bALM_CycleTime_H_Act AND (rActualCycleTime_ms < (rALM_CycleTime_H_Lim - rALM_CycleTime_Deadband)) THEN
    bALM_CycleTime_H_Act := FALSE;
END_IF;

(* Low Advisory Alarm Evaluation with Deadband Hysteresis [ms] *)
IF (rALM_CycleTime_L_Lim > 0.0) THEN
    IF (NOT bALM_CycleTime_L_Act) AND (rActualCycleTime_ms <= rALM_CycleTime_L_Lim) AND (rALM_CycleTime_DebTmr_ms >= 100.0) THEN
        bALM_CycleTime_L_Act := TRUE;
        bALM_CycleTime_Acked := FALSE;
    ELSIF bALM_CycleTime_L_Act AND (rActualCycleTime_ms > (rALM_CycleTime_L_Lim + rALM_CycleTime_Deadband)) THEN
        bALM_CycleTime_L_Act := FALSE;
    END_IF;
ELSE
    bALM_CycleTime_L_Act := FALSE;
END_IF;

(* Lo-Lo Alarm Evaluation with Deadband Hysteresis [ms] *)
IF (rALM_CycleTime_LL_Lim > 0.0) THEN
    IF (NOT bALM_CycleTime_LL_Act) AND (rActualCycleTime_ms <= rALM_CycleTime_LL_Lim) AND (rALM_CycleTime_DebTmr_ms >= 100.0) THEN
        bALM_CycleTime_LL_Act := TRUE;
        bALM_CycleTime_Acked := FALSE;
    ELSIF bALM_CycleTime_LL_Act AND (rActualCycleTime_ms > (rALM_CycleTime_LL_Lim + rALM_CycleTime_Deadband)) THEN
        bALM_CycleTime_LL_Act := FALSE;
    END_IF;
ELSE
    bALM_CycleTime_LL_Act := FALSE;
END_IF;

(* ISA-18.2 Operator Acknowledge & Priority Escalation *)
IF bAckAllAlarms THEN bALM_CycleTime_Acked := TRUE; END_IF;
IF bALM_CycleTime_HH_Act OR bALM_CycleTime_LL_Act THEN
    iALM_CycleTime_Priority := 1; (* Priority 1: Critical Trip *)
ELSIF bALM_CycleTime_H_Act OR bALM_CycleTime_L_Act THEN
    iALM_CycleTime_Priority := 2; (* Priority 2: High Advisory *)
ELSE
    iALM_CycleTime_Priority := 0;
END_IF;

(* --- ISA-18.2 Station Group: ALM_ObsResidual [Nm] --- *)
IF (rObserverResidualNorm_Nm >= rALM_ObsResidual_H_Lim) OR (rObserverResidualNorm_Nm <= rALM_ObsResidual_L_Lim) THEN
    rALM_ObsResidual_DebTmr_ms := rALM_ObsResidual_DebTmr_ms + rScanTime_ms;
ELSE
    IF rALM_ObsResidual_DebTmr_ms > rScanTime_ms THEN
        rALM_ObsResidual_DebTmr_ms := rALM_ObsResidual_DebTmr_ms - rScanTime_ms;
    ELSE
        rALM_ObsResidual_DebTmr_ms := 0.0;
    END_IF;
END_IF;

(* Hi-Hi Alarm Evaluation with Deadband Hysteresis [Nm] *)
IF (NOT bALM_ObsResidual_HH_Act) AND (rObserverResidualNorm_Nm >= rALM_ObsResidual_HH_Lim) AND (rALM_ObsResidual_DebTmr_ms >= 80.0) THEN
    bALM_ObsResidual_HH_Act := TRUE;
    bALM_ObsResidual_Acked := FALSE;
ELSIF bALM_ObsResidual_HH_Act AND (rObserverResidualNorm_Nm < (rALM_ObsResidual_HH_Lim - rALM_ObsResidual_Deadband)) THEN
    bALM_ObsResidual_HH_Act := FALSE;
END_IF;

(* High Advisory Alarm Evaluation with Deadband Hysteresis [Nm] *)
IF (NOT bALM_ObsResidual_H_Act) AND (rObserverResidualNorm_Nm >= rALM_ObsResidual_H_Lim) AND (rALM_ObsResidual_DebTmr_ms >= 80.0) THEN
    bALM_ObsResidual_H_Act := TRUE;
    bALM_ObsResidual_Acked := FALSE;
ELSIF bALM_ObsResidual_H_Act AND (rObserverResidualNorm_Nm < (rALM_ObsResidual_H_Lim - rALM_ObsResidual_Deadband)) THEN
    bALM_ObsResidual_H_Act := FALSE;
END_IF;

(* Low Advisory Alarm Evaluation with Deadband Hysteresis [Nm] *)
IF (rALM_ObsResidual_L_Lim > 0.0) THEN
    IF (NOT bALM_ObsResidual_L_Act) AND (rObserverResidualNorm_Nm <= rALM_ObsResidual_L_Lim) AND (rALM_ObsResidual_DebTmr_ms >= 80.0) THEN
        bALM_ObsResidual_L_Act := TRUE;
        bALM_ObsResidual_Acked := FALSE;
    ELSIF bALM_ObsResidual_L_Act AND (rObserverResidualNorm_Nm > (rALM_ObsResidual_L_Lim + rALM_ObsResidual_Deadband)) THEN
        bALM_ObsResidual_L_Act := FALSE;
    END_IF;
ELSE
    bALM_ObsResidual_L_Act := FALSE;
END_IF;

(* Lo-Lo Alarm Evaluation with Deadband Hysteresis [Nm] *)
IF (rALM_ObsResidual_LL_Lim > 0.0) THEN
    IF (NOT bALM_ObsResidual_LL_Act) AND (rObserverResidualNorm_Nm <= rALM_ObsResidual_LL_Lim) AND (rALM_ObsResidual_DebTmr_ms >= 80.0) THEN
        bALM_ObsResidual_LL_Act := TRUE;
        bALM_ObsResidual_Acked := FALSE;
    ELSIF bALM_ObsResidual_LL_Act AND (rObserverResidualNorm_Nm > (rALM_ObsResidual_LL_Lim + rALM_ObsResidual_Deadband)) THEN
        bALM_ObsResidual_LL_Act := FALSE;
    END_IF;
ELSE
    bALM_ObsResidual_LL_Act := FALSE;
END_IF;

(* ISA-18.2 Operator Acknowledge & Priority Escalation *)
IF bAckAllAlarms THEN bALM_ObsResidual_Acked := TRUE; END_IF;
IF bALM_ObsResidual_HH_Act OR bALM_ObsResidual_LL_Act THEN
    iALM_ObsResidual_Priority := 1; (* Priority 1: Critical Trip *)
ELSIF bALM_ObsResidual_H_Act OR bALM_ObsResidual_L_Act THEN
    iALM_ObsResidual_Priority := 2; (* Priority 2: High Advisory *)
ELSE
    iALM_ObsResidual_Priority := 0;
END_IF;

(* --- ISA-18.2 Station Group: ALM_TwistImbal [Nm] --- *)
IF (ABS(rMPC_SubframeTwistErr_Nm) >= rALM_TwistImbal_H_Lim) OR (ABS(rMPC_SubframeTwistErr_Nm) <= rALM_TwistImbal_L_Lim) THEN
    rALM_TwistImbal_DebTmr_ms := rALM_TwistImbal_DebTmr_ms + rScanTime_ms;
ELSE
    IF rALM_TwistImbal_DebTmr_ms > rScanTime_ms THEN
        rALM_TwistImbal_DebTmr_ms := rALM_TwistImbal_DebTmr_ms - rScanTime_ms;
    ELSE
        rALM_TwistImbal_DebTmr_ms := 0.0;
    END_IF;
END_IF;

(* Hi-Hi Alarm Evaluation with Deadband Hysteresis [Nm] *)
IF (NOT bALM_TwistImbal_HH_Act) AND (ABS(rMPC_SubframeTwistErr_Nm) >= rALM_TwistImbal_HH_Lim) AND (rALM_TwistImbal_DebTmr_ms >= 60.0) THEN
    bALM_TwistImbal_HH_Act := TRUE;
    bALM_TwistImbal_Acked := FALSE;
ELSIF bALM_TwistImbal_HH_Act AND (ABS(rMPC_SubframeTwistErr_Nm) < (rALM_TwistImbal_HH_Lim - rALM_TwistImbal_Deadband)) THEN
    bALM_TwistImbal_HH_Act := FALSE;
END_IF;

(* High Advisory Alarm Evaluation with Deadband Hysteresis [Nm] *)
IF (NOT bALM_TwistImbal_H_Act) AND (ABS(rMPC_SubframeTwistErr_Nm) >= rALM_TwistImbal_H_Lim) AND (rALM_TwistImbal_DebTmr_ms >= 60.0) THEN
    bALM_TwistImbal_H_Act := TRUE;
    bALM_TwistImbal_Acked := FALSE;
ELSIF bALM_TwistImbal_H_Act AND (ABS(rMPC_SubframeTwistErr_Nm) < (rALM_TwistImbal_H_Lim - rALM_TwistImbal_Deadband)) THEN
    bALM_TwistImbal_H_Act := FALSE;
END_IF;

(* Low Advisory Alarm Evaluation with Deadband Hysteresis [Nm] *)
IF (rALM_TwistImbal_L_Lim > 0.0) THEN
    IF (NOT bALM_TwistImbal_L_Act) AND (ABS(rMPC_SubframeTwistErr_Nm) <= rALM_TwistImbal_L_Lim) AND (rALM_TwistImbal_DebTmr_ms >= 60.0) THEN
        bALM_TwistImbal_L_Act := TRUE;
        bALM_TwistImbal_Acked := FALSE;
    ELSIF bALM_TwistImbal_L_Act AND (ABS(rMPC_SubframeTwistErr_Nm) > (rALM_TwistImbal_L_Lim + rALM_TwistImbal_Deadband)) THEN
        bALM_TwistImbal_L_Act := FALSE;
    END_IF;
ELSE
    bALM_TwistImbal_L_Act := FALSE;
END_IF;

(* Lo-Lo Alarm Evaluation with Deadband Hysteresis [Nm] *)
IF (rALM_TwistImbal_LL_Lim > 0.0) THEN
    IF (NOT bALM_TwistImbal_LL_Act) AND (ABS(rMPC_SubframeTwistErr_Nm) <= rALM_TwistImbal_LL_Lim) AND (rALM_TwistImbal_DebTmr_ms >= 60.0) THEN
        bALM_TwistImbal_LL_Act := TRUE;
        bALM_TwistImbal_Acked := FALSE;
    ELSIF bALM_TwistImbal_LL_Act AND (ABS(rMPC_SubframeTwistErr_Nm) > (rALM_TwistImbal_LL_Lim + rALM_TwistImbal_Deadband)) THEN
        bALM_TwistImbal_LL_Act := FALSE;
    END_IF;
ELSE
    bALM_TwistImbal_LL_Act := FALSE;
END_IF;

(* ISA-18.2 Operator Acknowledge & Priority Escalation *)
IF bAckAllAlarms THEN bALM_TwistImbal_Acked := TRUE; END_IF;
IF bALM_TwistImbal_HH_Act OR bALM_TwistImbal_LL_Act THEN
    iALM_TwistImbal_Priority := 1; (* Priority 1: Critical Trip *)
ELSIF bALM_TwistImbal_H_Act OR bALM_TwistImbal_L_Act THEN
    iALM_TwistImbal_Priority := 2; (* Priority 2: High Advisory *)
ELSE
    iALM_TwistImbal_Priority := 0;
END_IF;

(* --- ISA-18.2 Station Group: ALM_TMR_Loss [cnt] --- *)
IF (INT_TO_REAL(BOOL_TO_INT(bTMR_ClampPress_Trip) + BOOL_TO_INT(bTMR_SpindleTemp_Trip) + BOOL_TO_INT(bTMR_DCBusLoad_Trip) + BOOL_TO_INT(bTMR_DatumForce_Trip)) >= rALM_TMR_Loss_H_Lim) OR (INT_TO_REAL(BOOL_TO_INT(bTMR_ClampPress_Trip) + BOOL_TO_INT(bTMR_SpindleTemp_Trip) + BOOL_TO_INT(bTMR_DCBusLoad_Trip) + BOOL_TO_INT(bTMR_DatumForce_Trip)) <= rALM_TMR_Loss_L_Lim) THEN
    rALM_TMR_Loss_DebTmr_ms := rALM_TMR_Loss_DebTmr_ms + rScanTime_ms;
ELSE
    IF rALM_TMR_Loss_DebTmr_ms > rScanTime_ms THEN
        rALM_TMR_Loss_DebTmr_ms := rALM_TMR_Loss_DebTmr_ms - rScanTime_ms;
    ELSE
        rALM_TMR_Loss_DebTmr_ms := 0.0;
    END_IF;
END_IF;

(* Hi-Hi Alarm Evaluation with Deadband Hysteresis [cnt] *)
IF (NOT bALM_TMR_Loss_HH_Act) AND (INT_TO_REAL(BOOL_TO_INT(bTMR_ClampPress_Trip) + BOOL_TO_INT(bTMR_SpindleTemp_Trip) + BOOL_TO_INT(bTMR_DCBusLoad_Trip) + BOOL_TO_INT(bTMR_DatumForce_Trip)) >= rALM_TMR_Loss_HH_Lim) AND (rALM_TMR_Loss_DebTmr_ms >= 40.0) THEN
    bALM_TMR_Loss_HH_Act := TRUE;
    bALM_TMR_Loss_Acked := FALSE;
ELSIF bALM_TMR_Loss_HH_Act AND (INT_TO_REAL(BOOL_TO_INT(bTMR_ClampPress_Trip) + BOOL_TO_INT(bTMR_SpindleTemp_Trip) + BOOL_TO_INT(bTMR_DCBusLoad_Trip) + BOOL_TO_INT(bTMR_DatumForce_Trip)) < (rALM_TMR_Loss_HH_Lim - rALM_TMR_Loss_Deadband)) THEN
    bALM_TMR_Loss_HH_Act := FALSE;
END_IF;

(* High Advisory Alarm Evaluation with Deadband Hysteresis [cnt] *)
IF (NOT bALM_TMR_Loss_H_Act) AND (INT_TO_REAL(BOOL_TO_INT(bTMR_ClampPress_Trip) + BOOL_TO_INT(bTMR_SpindleTemp_Trip) + BOOL_TO_INT(bTMR_DCBusLoad_Trip) + BOOL_TO_INT(bTMR_DatumForce_Trip)) >= rALM_TMR_Loss_H_Lim) AND (rALM_TMR_Loss_DebTmr_ms >= 40.0) THEN
    bALM_TMR_Loss_H_Act := TRUE;
    bALM_TMR_Loss_Acked := FALSE;
ELSIF bALM_TMR_Loss_H_Act AND (INT_TO_REAL(BOOL_TO_INT(bTMR_ClampPress_Trip) + BOOL_TO_INT(bTMR_SpindleTemp_Trip) + BOOL_TO_INT(bTMR_DCBusLoad_Trip) + BOOL_TO_INT(bTMR_DatumForce_Trip)) < (rALM_TMR_Loss_H_Lim - rALM_TMR_Loss_Deadband)) THEN
    bALM_TMR_Loss_H_Act := FALSE;
END_IF;

(* Low Advisory Alarm Evaluation with Deadband Hysteresis [cnt] *)
IF (rALM_TMR_Loss_L_Lim > 0.0) THEN
    IF (NOT bALM_TMR_Loss_L_Act) AND (INT_TO_REAL(BOOL_TO_INT(bTMR_ClampPress_Trip) + BOOL_TO_INT(bTMR_SpindleTemp_Trip) + BOOL_TO_INT(bTMR_DCBusLoad_Trip) + BOOL_TO_INT(bTMR_DatumForce_Trip)) <= rALM_TMR_Loss_L_Lim) AND (rALM_TMR_Loss_DebTmr_ms >= 40.0) THEN
        bALM_TMR_Loss_L_Act := TRUE;
        bALM_TMR_Loss_Acked := FALSE;
    ELSIF bALM_TMR_Loss_L_Act AND (INT_TO_REAL(BOOL_TO_INT(bTMR_ClampPress_Trip) + BOOL_TO_INT(bTMR_SpindleTemp_Trip) + BOOL_TO_INT(bTMR_DCBusLoad_Trip) + BOOL_TO_INT(bTMR_DatumForce_Trip)) > (rALM_TMR_Loss_L_Lim + rALM_TMR_Loss_Deadband)) THEN
        bALM_TMR_Loss_L_Act := FALSE;
    END_IF;
ELSE
    bALM_TMR_Loss_L_Act := FALSE;
END_IF;

(* Lo-Lo Alarm Evaluation with Deadband Hysteresis [cnt] *)
IF (rALM_TMR_Loss_LL_Lim > 0.0) THEN
    IF (NOT bALM_TMR_Loss_LL_Act) AND (INT_TO_REAL(BOOL_TO_INT(bTMR_ClampPress_Trip) + BOOL_TO_INT(bTMR_SpindleTemp_Trip) + BOOL_TO_INT(bTMR_DCBusLoad_Trip) + BOOL_TO_INT(bTMR_DatumForce_Trip)) <= rALM_TMR_Loss_LL_Lim) AND (rALM_TMR_Loss_DebTmr_ms >= 40.0) THEN
        bALM_TMR_Loss_LL_Act := TRUE;
        bALM_TMR_Loss_Acked := FALSE;
    ELSIF bALM_TMR_Loss_LL_Act AND (INT_TO_REAL(BOOL_TO_INT(bTMR_ClampPress_Trip) + BOOL_TO_INT(bTMR_SpindleTemp_Trip) + BOOL_TO_INT(bTMR_DCBusLoad_Trip) + BOOL_TO_INT(bTMR_DatumForce_Trip)) > (rALM_TMR_Loss_LL_Lim + rALM_TMR_Loss_Deadband)) THEN
        bALM_TMR_Loss_LL_Act := FALSE;
    END_IF;
ELSE
    bALM_TMR_Loss_LL_Act := FALSE;
END_IF;

(* ISA-18.2 Operator Acknowledge & Priority Escalation *)
IF bAckAllAlarms THEN bALM_TMR_Loss_Acked := TRUE; END_IF;
IF bALM_TMR_Loss_HH_Act OR bALM_TMR_Loss_LL_Act THEN
    iALM_TMR_Loss_Priority := 1; (* Priority 1: Critical Trip *)
ELSIF bALM_TMR_Loss_H_Act OR bALM_TMR_Loss_L_Act THEN
    iALM_TMR_Loss_Priority := 2; (* Priority 2: High Advisory *)
ELSE
    iALM_TMR_Loss_Priority := 0;
END_IF;

(* --- Per-Spindle (1..8) ISA-18.2 Fastening & Drive Alarm Evaluations --- *)
(* Spindle 1 Torque Envelope, Thermal, Stick-Slip & Vision Alarms *)
IF (rSp1_Torq_Voted_Nm > (rTargetTorque_Nm + rTorqueTolPlus_Nm + 10.0)) OR ((iSp1_TightenStage = 5) AND (rSp1_Torq_Voted_Nm < (rTargetTorque_Nm - rTorqueTolMinus_Nm))) THEN
    rALM_Sp1_TorqDeb_ms := rALM_Sp1_TorqDeb_ms + rScanTime_ms;
ELSE
    rALM_Sp1_TorqDeb_ms := 0.0;
END_IF;
IF rSp1_Torq_Voted_Nm > (rTargetTorque_Nm + rTorqueTolPlus_Nm + 20.0) THEN
    bALM_Sp1_OverTorque_HH := TRUE;
    bALM_Sp1_Acked := FALSE;
ELSIF rSp1_Torq_Voted_Nm < (rTargetTorque_Nm + rTorqueTolPlus_Nm) THEN
    bALM_Sp1_OverTorque_HH := FALSE;
END_IF;
IF (iSp1_TightenStage = 5) AND (rALM_Sp1_TorqDeb_ms >= 50.0) AND (rSp1_Torq_Voted_Nm < (rTargetTorque_Nm - rTorqueTolMinus_Nm)) THEN
    bALM_Sp1_UnderTorque_LL := TRUE;
    bALM_Sp1_Acked := FALSE;
ELSIF iSp1_TightenStage = 0 THEN
    bALM_Sp1_UnderTorque_LL := FALSE;
END_IF;

(* Spindle 1 Stator Winding Thermal Protection [deg C] *)
IF rSp1_MotorTemp_degC >= 95.0 THEN
    rALM_Sp1_TempDeb_ms := rALM_Sp1_TempDeb_ms + rScanTime_ms;
ELSE
    rALM_Sp1_TempDeb_ms := 0.0;
END_IF;
IF (rSp1_MotorTemp_degC >= 115.0) AND (rALM_Sp1_TempDeb_ms >= 200.0) THEN
    bALM_Sp1_MotorOverTemp_HH := TRUE;
    bALM_Sp1_Acked := FALSE;
ELSIF rSp1_MotorTemp_degC < 105.0 THEN
    bALM_Sp1_MotorOverTemp_HH := FALSE;
END_IF;
IF (rSp1_MotorTemp_degC >= 95.0) AND (rALM_Sp1_TempDeb_ms >= 200.0) THEN
    bALM_Sp1_MotorOverTemp_H := TRUE;
ELSIF rSp1_MotorTemp_degC < 88.0 THEN
    bALM_Sp1_MotorOverTemp_H := FALSE;
END_IF;

(* Spindle 1 Stick-Slip Chatter & Vision Socket Alignment Alarms *)
bALM_Sp1_StickSlip_H := (rSp1_StickSlipIndex > 18.0) AND (iSp1_TightenStage >= 2) AND (iSp1_TightenStage <= 4);
bALM_Sp1_VisionAlign_H := (iStationSubStep = 20) AND ((rSp1_VisionConf_pct < 88.0) OR (rSp1_VisionOffset_mm > 0.85));
IF bAckAllAlarms THEN bALM_Sp1_Acked := TRUE; END_IF;

(* Spindle 2 Torque Envelope, Thermal, Stick-Slip & Vision Alarms *)
IF (rSp2_Torq_Voted_Nm > (rTargetTorque_Nm + rTorqueTolPlus_Nm + 10.0)) OR ((iSp2_TightenStage = 5) AND (rSp2_Torq_Voted_Nm < (rTargetTorque_Nm - rTorqueTolMinus_Nm))) THEN
    rALM_Sp2_TorqDeb_ms := rALM_Sp2_TorqDeb_ms + rScanTime_ms;
ELSE
    rALM_Sp2_TorqDeb_ms := 0.0;
END_IF;
IF rSp2_Torq_Voted_Nm > (rTargetTorque_Nm + rTorqueTolPlus_Nm + 20.0) THEN
    bALM_Sp2_OverTorque_HH := TRUE;
    bALM_Sp2_Acked := FALSE;
ELSIF rSp2_Torq_Voted_Nm < (rTargetTorque_Nm + rTorqueTolPlus_Nm) THEN
    bALM_Sp2_OverTorque_HH := FALSE;
END_IF;
IF (iSp2_TightenStage = 5) AND (rALM_Sp2_TorqDeb_ms >= 50.0) AND (rSp2_Torq_Voted_Nm < (rTargetTorque_Nm - rTorqueTolMinus_Nm)) THEN
    bALM_Sp2_UnderTorque_LL := TRUE;
    bALM_Sp2_Acked := FALSE;
ELSIF iSp2_TightenStage = 0 THEN
    bALM_Sp2_UnderTorque_LL := FALSE;
END_IF;

(* Spindle 2 Stator Winding Thermal Protection [deg C] *)
IF rSp2_MotorTemp_degC >= 95.0 THEN
    rALM_Sp2_TempDeb_ms := rALM_Sp2_TempDeb_ms + rScanTime_ms;
ELSE
    rALM_Sp2_TempDeb_ms := 0.0;
END_IF;
IF (rSp2_MotorTemp_degC >= 115.0) AND (rALM_Sp2_TempDeb_ms >= 200.0) THEN
    bALM_Sp2_MotorOverTemp_HH := TRUE;
    bALM_Sp2_Acked := FALSE;
ELSIF rSp2_MotorTemp_degC < 105.0 THEN
    bALM_Sp2_MotorOverTemp_HH := FALSE;
END_IF;
IF (rSp2_MotorTemp_degC >= 95.0) AND (rALM_Sp2_TempDeb_ms >= 200.0) THEN
    bALM_Sp2_MotorOverTemp_H := TRUE;
ELSIF rSp2_MotorTemp_degC < 88.0 THEN
    bALM_Sp2_MotorOverTemp_H := FALSE;
END_IF;

(* Spindle 2 Stick-Slip Chatter & Vision Socket Alignment Alarms *)
bALM_Sp2_StickSlip_H := (rSp2_StickSlipIndex > 18.0) AND (iSp2_TightenStage >= 2) AND (iSp2_TightenStage <= 4);
bALM_Sp2_VisionAlign_H := (iStationSubStep = 20) AND ((rSp2_VisionConf_pct < 88.0) OR (rSp2_VisionOffset_mm > 0.85));
IF bAckAllAlarms THEN bALM_Sp2_Acked := TRUE; END_IF;

(* Spindle 3 Torque Envelope, Thermal, Stick-Slip & Vision Alarms *)
IF (rSp3_Torq_Voted_Nm > (rTargetTorque_Nm + rTorqueTolPlus_Nm + 10.0)) OR ((iSp3_TightenStage = 5) AND (rSp3_Torq_Voted_Nm < (rTargetTorque_Nm - rTorqueTolMinus_Nm))) THEN
    rALM_Sp3_TorqDeb_ms := rALM_Sp3_TorqDeb_ms + rScanTime_ms;
ELSE
    rALM_Sp3_TorqDeb_ms := 0.0;
END_IF;
IF rSp3_Torq_Voted_Nm > (rTargetTorque_Nm + rTorqueTolPlus_Nm + 20.0) THEN
    bALM_Sp3_OverTorque_HH := TRUE;
    bALM_Sp3_Acked := FALSE;
ELSIF rSp3_Torq_Voted_Nm < (rTargetTorque_Nm + rTorqueTolPlus_Nm) THEN
    bALM_Sp3_OverTorque_HH := FALSE;
END_IF;
IF (iSp3_TightenStage = 5) AND (rALM_Sp3_TorqDeb_ms >= 50.0) AND (rSp3_Torq_Voted_Nm < (rTargetTorque_Nm - rTorqueTolMinus_Nm)) THEN
    bALM_Sp3_UnderTorque_LL := TRUE;
    bALM_Sp3_Acked := FALSE;
ELSIF iSp3_TightenStage = 0 THEN
    bALM_Sp3_UnderTorque_LL := FALSE;
END_IF;

(* Spindle 3 Stator Winding Thermal Protection [deg C] *)
IF rSp3_MotorTemp_degC >= 95.0 THEN
    rALM_Sp3_TempDeb_ms := rALM_Sp3_TempDeb_ms + rScanTime_ms;
ELSE
    rALM_Sp3_TempDeb_ms := 0.0;
END_IF;
IF (rSp3_MotorTemp_degC >= 115.0) AND (rALM_Sp3_TempDeb_ms >= 200.0) THEN
    bALM_Sp3_MotorOverTemp_HH := TRUE;
    bALM_Sp3_Acked := FALSE;
ELSIF rSp3_MotorTemp_degC < 105.0 THEN
    bALM_Sp3_MotorOverTemp_HH := FALSE;
END_IF;
IF (rSp3_MotorTemp_degC >= 95.0) AND (rALM_Sp3_TempDeb_ms >= 200.0) THEN
    bALM_Sp3_MotorOverTemp_H := TRUE;
ELSIF rSp3_MotorTemp_degC < 88.0 THEN
    bALM_Sp3_MotorOverTemp_H := FALSE;
END_IF;

(* Spindle 3 Stick-Slip Chatter & Vision Socket Alignment Alarms *)
bALM_Sp3_StickSlip_H := (rSp3_StickSlipIndex > 18.0) AND (iSp3_TightenStage >= 2) AND (iSp3_TightenStage <= 4);
bALM_Sp3_VisionAlign_H := (iStationSubStep = 20) AND ((rSp3_VisionConf_pct < 88.0) OR (rSp3_VisionOffset_mm > 0.85));
IF bAckAllAlarms THEN bALM_Sp3_Acked := TRUE; END_IF;

(* Spindle 4 Torque Envelope, Thermal, Stick-Slip & Vision Alarms *)
IF (rSp4_Torq_Voted_Nm > (rTargetTorque_Nm + rTorqueTolPlus_Nm + 10.0)) OR ((iSp4_TightenStage = 5) AND (rSp4_Torq_Voted_Nm < (rTargetTorque_Nm - rTorqueTolMinus_Nm))) THEN
    rALM_Sp4_TorqDeb_ms := rALM_Sp4_TorqDeb_ms + rScanTime_ms;
ELSE
    rALM_Sp4_TorqDeb_ms := 0.0;
END_IF;
IF rSp4_Torq_Voted_Nm > (rTargetTorque_Nm + rTorqueTolPlus_Nm + 20.0) THEN
    bALM_Sp4_OverTorque_HH := TRUE;
    bALM_Sp4_Acked := FALSE;
ELSIF rSp4_Torq_Voted_Nm < (rTargetTorque_Nm + rTorqueTolPlus_Nm) THEN
    bALM_Sp4_OverTorque_HH := FALSE;
END_IF;
IF (iSp4_TightenStage = 5) AND (rALM_Sp4_TorqDeb_ms >= 50.0) AND (rSp4_Torq_Voted_Nm < (rTargetTorque_Nm - rTorqueTolMinus_Nm)) THEN
    bALM_Sp4_UnderTorque_LL := TRUE;
    bALM_Sp4_Acked := FALSE;
ELSIF iSp4_TightenStage = 0 THEN
    bALM_Sp4_UnderTorque_LL := FALSE;
END_IF;

(* Spindle 4 Stator Winding Thermal Protection [deg C] *)
IF rSp4_MotorTemp_degC >= 95.0 THEN
    rALM_Sp4_TempDeb_ms := rALM_Sp4_TempDeb_ms + rScanTime_ms;
ELSE
    rALM_Sp4_TempDeb_ms := 0.0;
END_IF;
IF (rSp4_MotorTemp_degC >= 115.0) AND (rALM_Sp4_TempDeb_ms >= 200.0) THEN
    bALM_Sp4_MotorOverTemp_HH := TRUE;
    bALM_Sp4_Acked := FALSE;
ELSIF rSp4_MotorTemp_degC < 105.0 THEN
    bALM_Sp4_MotorOverTemp_HH := FALSE;
END_IF;
IF (rSp4_MotorTemp_degC >= 95.0) AND (rALM_Sp4_TempDeb_ms >= 200.0) THEN
    bALM_Sp4_MotorOverTemp_H := TRUE;
ELSIF rSp4_MotorTemp_degC < 88.0 THEN
    bALM_Sp4_MotorOverTemp_H := FALSE;
END_IF;

(* Spindle 4 Stick-Slip Chatter & Vision Socket Alignment Alarms *)
bALM_Sp4_StickSlip_H := (rSp4_StickSlipIndex > 18.0) AND (iSp4_TightenStage >= 2) AND (iSp4_TightenStage <= 4);
bALM_Sp4_VisionAlign_H := (iStationSubStep = 20) AND ((rSp4_VisionConf_pct < 88.0) OR (rSp4_VisionOffset_mm > 0.85));
IF bAckAllAlarms THEN bALM_Sp4_Acked := TRUE; END_IF;

(* Spindle 5 Torque Envelope, Thermal, Stick-Slip & Vision Alarms *)
IF (rSp5_Torq_Voted_Nm > (rTargetTorque_Nm + rTorqueTolPlus_Nm + 10.0)) OR ((iSp5_TightenStage = 5) AND (rSp5_Torq_Voted_Nm < (rTargetTorque_Nm - rTorqueTolMinus_Nm))) THEN
    rALM_Sp5_TorqDeb_ms := rALM_Sp5_TorqDeb_ms + rScanTime_ms;
ELSE
    rALM_Sp5_TorqDeb_ms := 0.0;
END_IF;
IF rSp5_Torq_Voted_Nm > (rTargetTorque_Nm + rTorqueTolPlus_Nm + 20.0) THEN
    bALM_Sp5_OverTorque_HH := TRUE;
    bALM_Sp5_Acked := FALSE;
ELSIF rSp5_Torq_Voted_Nm < (rTargetTorque_Nm + rTorqueTolPlus_Nm) THEN
    bALM_Sp5_OverTorque_HH := FALSE;
END_IF;
IF (iSp5_TightenStage = 5) AND (rALM_Sp5_TorqDeb_ms >= 50.0) AND (rSp5_Torq_Voted_Nm < (rTargetTorque_Nm - rTorqueTolMinus_Nm)) THEN
    bALM_Sp5_UnderTorque_LL := TRUE;
    bALM_Sp5_Acked := FALSE;
ELSIF iSp5_TightenStage = 0 THEN
    bALM_Sp5_UnderTorque_LL := FALSE;
END_IF;

(* Spindle 5 Stator Winding Thermal Protection [deg C] *)
IF rSp5_MotorTemp_degC >= 95.0 THEN
    rALM_Sp5_TempDeb_ms := rALM_Sp5_TempDeb_ms + rScanTime_ms;
ELSE
    rALM_Sp5_TempDeb_ms := 0.0;
END_IF;
IF (rSp5_MotorTemp_degC >= 115.0) AND (rALM_Sp5_TempDeb_ms >= 200.0) THEN
    bALM_Sp5_MotorOverTemp_HH := TRUE;
    bALM_Sp5_Acked := FALSE;
ELSIF rSp5_MotorTemp_degC < 105.0 THEN
    bALM_Sp5_MotorOverTemp_HH := FALSE;
END_IF;
IF (rSp5_MotorTemp_degC >= 95.0) AND (rALM_Sp5_TempDeb_ms >= 200.0) THEN
    bALM_Sp5_MotorOverTemp_H := TRUE;
ELSIF rSp5_MotorTemp_degC < 88.0 THEN
    bALM_Sp5_MotorOverTemp_H := FALSE;
END_IF;

(* Spindle 5 Stick-Slip Chatter & Vision Socket Alignment Alarms *)
bALM_Sp5_StickSlip_H := (rSp5_StickSlipIndex > 18.0) AND (iSp5_TightenStage >= 2) AND (iSp5_TightenStage <= 4);
bALM_Sp5_VisionAlign_H := (iStationSubStep = 20) AND ((rSp5_VisionConf_pct < 88.0) OR (rSp5_VisionOffset_mm > 0.85));
IF bAckAllAlarms THEN bALM_Sp5_Acked := TRUE; END_IF;

(* Spindle 6 Torque Envelope, Thermal, Stick-Slip & Vision Alarms *)
IF (rSp6_Torq_Voted_Nm > (rTargetTorque_Nm + rTorqueTolPlus_Nm + 10.0)) OR ((iSp6_TightenStage = 5) AND (rSp6_Torq_Voted_Nm < (rTargetTorque_Nm - rTorqueTolMinus_Nm))) THEN
    rALM_Sp6_TorqDeb_ms := rALM_Sp6_TorqDeb_ms + rScanTime_ms;
ELSE
    rALM_Sp6_TorqDeb_ms := 0.0;
END_IF;
IF rSp6_Torq_Voted_Nm > (rTargetTorque_Nm + rTorqueTolPlus_Nm + 20.0) THEN
    bALM_Sp6_OverTorque_HH := TRUE;
    bALM_Sp6_Acked := FALSE;
ELSIF rSp6_Torq_Voted_Nm < (rTargetTorque_Nm + rTorqueTolPlus_Nm) THEN
    bALM_Sp6_OverTorque_HH := FALSE;
END_IF;
IF (iSp6_TightenStage = 5) AND (rALM_Sp6_TorqDeb_ms >= 50.0) AND (rSp6_Torq_Voted_Nm < (rTargetTorque_Nm - rTorqueTolMinus_Nm)) THEN
    bALM_Sp6_UnderTorque_LL := TRUE;
    bALM_Sp6_Acked := FALSE;
ELSIF iSp6_TightenStage = 0 THEN
    bALM_Sp6_UnderTorque_LL := FALSE;
END_IF;

(* Spindle 6 Stator Winding Thermal Protection [deg C] *)
IF rSp6_MotorTemp_degC >= 95.0 THEN
    rALM_Sp6_TempDeb_ms := rALM_Sp6_TempDeb_ms + rScanTime_ms;
ELSE
    rALM_Sp6_TempDeb_ms := 0.0;
END_IF;
IF (rSp6_MotorTemp_degC >= 115.0) AND (rALM_Sp6_TempDeb_ms >= 200.0) THEN
    bALM_Sp6_MotorOverTemp_HH := TRUE;
    bALM_Sp6_Acked := FALSE;
ELSIF rSp6_MotorTemp_degC < 105.0 THEN
    bALM_Sp6_MotorOverTemp_HH := FALSE;
END_IF;
IF (rSp6_MotorTemp_degC >= 95.0) AND (rALM_Sp6_TempDeb_ms >= 200.0) THEN
    bALM_Sp6_MotorOverTemp_H := TRUE;
ELSIF rSp6_MotorTemp_degC < 88.0 THEN
    bALM_Sp6_MotorOverTemp_H := FALSE;
END_IF;

(* Spindle 6 Stick-Slip Chatter & Vision Socket Alignment Alarms *)
bALM_Sp6_StickSlip_H := (rSp6_StickSlipIndex > 18.0) AND (iSp6_TightenStage >= 2) AND (iSp6_TightenStage <= 4);
bALM_Sp6_VisionAlign_H := (iStationSubStep = 20) AND ((rSp6_VisionConf_pct < 88.0) OR (rSp6_VisionOffset_mm > 0.85));
IF bAckAllAlarms THEN bALM_Sp6_Acked := TRUE; END_IF;

(* Spindle 7 Torque Envelope, Thermal, Stick-Slip & Vision Alarms *)
IF (rSp7_Torq_Voted_Nm > (rTargetTorque_Nm + rTorqueTolPlus_Nm + 10.0)) OR ((iSp7_TightenStage = 5) AND (rSp7_Torq_Voted_Nm < (rTargetTorque_Nm - rTorqueTolMinus_Nm))) THEN
    rALM_Sp7_TorqDeb_ms := rALM_Sp7_TorqDeb_ms + rScanTime_ms;
ELSE
    rALM_Sp7_TorqDeb_ms := 0.0;
END_IF;
IF rSp7_Torq_Voted_Nm > (rTargetTorque_Nm + rTorqueTolPlus_Nm + 20.0) THEN
    bALM_Sp7_OverTorque_HH := TRUE;
    bALM_Sp7_Acked := FALSE;
ELSIF rSp7_Torq_Voted_Nm < (rTargetTorque_Nm + rTorqueTolPlus_Nm) THEN
    bALM_Sp7_OverTorque_HH := FALSE;
END_IF;
IF (iSp7_TightenStage = 5) AND (rALM_Sp7_TorqDeb_ms >= 50.0) AND (rSp7_Torq_Voted_Nm < (rTargetTorque_Nm - rTorqueTolMinus_Nm)) THEN
    bALM_Sp7_UnderTorque_LL := TRUE;
    bALM_Sp7_Acked := FALSE;
ELSIF iSp7_TightenStage = 0 THEN
    bALM_Sp7_UnderTorque_LL := FALSE;
END_IF;

(* Spindle 7 Stator Winding Thermal Protection [deg C] *)
IF rSp7_MotorTemp_degC >= 95.0 THEN
    rALM_Sp7_TempDeb_ms := rALM_Sp7_TempDeb_ms + rScanTime_ms;
ELSE
    rALM_Sp7_TempDeb_ms := 0.0;
END_IF;
IF (rSp7_MotorTemp_degC >= 115.0) AND (rALM_Sp7_TempDeb_ms >= 200.0) THEN
    bALM_Sp7_MotorOverTemp_HH := TRUE;
    bALM_Sp7_Acked := FALSE;
ELSIF rSp7_MotorTemp_degC < 105.0 THEN
    bALM_Sp7_MotorOverTemp_HH := FALSE;
END_IF;
IF (rSp7_MotorTemp_degC >= 95.0) AND (rALM_Sp7_TempDeb_ms >= 200.0) THEN
    bALM_Sp7_MotorOverTemp_H := TRUE;
ELSIF rSp7_MotorTemp_degC < 88.0 THEN
    bALM_Sp7_MotorOverTemp_H := FALSE;
END_IF;

(* Spindle 7 Stick-Slip Chatter & Vision Socket Alignment Alarms *)
bALM_Sp7_StickSlip_H := (rSp7_StickSlipIndex > 18.0) AND (iSp7_TightenStage >= 2) AND (iSp7_TightenStage <= 4);
bALM_Sp7_VisionAlign_H := (iStationSubStep = 20) AND ((rSp7_VisionConf_pct < 88.0) OR (rSp7_VisionOffset_mm > 0.85));
IF bAckAllAlarms THEN bALM_Sp7_Acked := TRUE; END_IF;

(* Spindle 8 Torque Envelope, Thermal, Stick-Slip & Vision Alarms *)
IF (rSp8_Torq_Voted_Nm > (rTargetTorque_Nm + rTorqueTolPlus_Nm + 10.0)) OR ((iSp8_TightenStage = 5) AND (rSp8_Torq_Voted_Nm < (rTargetTorque_Nm - rTorqueTolMinus_Nm))) THEN
    rALM_Sp8_TorqDeb_ms := rALM_Sp8_TorqDeb_ms + rScanTime_ms;
ELSE
    rALM_Sp8_TorqDeb_ms := 0.0;
END_IF;
IF rSp8_Torq_Voted_Nm > (rTargetTorque_Nm + rTorqueTolPlus_Nm + 20.0) THEN
    bALM_Sp8_OverTorque_HH := TRUE;
    bALM_Sp8_Acked := FALSE;
ELSIF rSp8_Torq_Voted_Nm < (rTargetTorque_Nm + rTorqueTolPlus_Nm) THEN
    bALM_Sp8_OverTorque_HH := FALSE;
END_IF;
IF (iSp8_TightenStage = 5) AND (rALM_Sp8_TorqDeb_ms >= 50.0) AND (rSp8_Torq_Voted_Nm < (rTargetTorque_Nm - rTorqueTolMinus_Nm)) THEN
    bALM_Sp8_UnderTorque_LL := TRUE;
    bALM_Sp8_Acked := FALSE;
ELSIF iSp8_TightenStage = 0 THEN
    bALM_Sp8_UnderTorque_LL := FALSE;
END_IF;

(* Spindle 8 Stator Winding Thermal Protection [deg C] *)
IF rSp8_MotorTemp_degC >= 95.0 THEN
    rALM_Sp8_TempDeb_ms := rALM_Sp8_TempDeb_ms + rScanTime_ms;
ELSE
    rALM_Sp8_TempDeb_ms := 0.0;
END_IF;
IF (rSp8_MotorTemp_degC >= 115.0) AND (rALM_Sp8_TempDeb_ms >= 200.0) THEN
    bALM_Sp8_MotorOverTemp_HH := TRUE;
    bALM_Sp8_Acked := FALSE;
ELSIF rSp8_MotorTemp_degC < 105.0 THEN
    bALM_Sp8_MotorOverTemp_HH := FALSE;
END_IF;
IF (rSp8_MotorTemp_degC >= 95.0) AND (rALM_Sp8_TempDeb_ms >= 200.0) THEN
    bALM_Sp8_MotorOverTemp_H := TRUE;
ELSIF rSp8_MotorTemp_degC < 88.0 THEN
    bALM_Sp8_MotorOverTemp_H := FALSE;
END_IF;

(* Spindle 8 Stick-Slip Chatter & Vision Socket Alignment Alarms *)
bALM_Sp8_StickSlip_H := (rSp8_StickSlipIndex > 18.0) AND (iSp8_TightenStage >= 2) AND (iSp8_TightenStage <= 4);
bALM_Sp8_VisionAlign_H := (iStationSubStep = 20) AND ((rSp8_VisionConf_pct < 88.0) OR (rSp8_VisionOffset_mm > 0.85));
IF bAckAllAlarms THEN bALM_Sp8_Acked := TRUE; END_IF;

(* Global ISA-18.2 Station Critical Trip & Any-Alarm Aggregation *)
bAlarmCriticalTrip := bALM_ClampPress_LL_Act OR bALM_ClampPress_HH_Act OR bALM_SpindleTemp_HH_Act OR bALM_DCBusLoad_HH_Act OR bALM_DatumForce_LL_Act OR bALM_TMR_Loss_HH_Act OR bALM_Sp1_OverTorque_HH OR bALM_Sp1_MotorOverTemp_HH OR bALM_Sp2_OverTorque_HH OR bALM_Sp2_MotorOverTemp_HH OR bALM_Sp3_OverTorque_HH OR bALM_Sp3_MotorOverTemp_HH OR bALM_Sp4_OverTorque_HH OR bALM_Sp4_MotorOverTemp_HH OR bALM_Sp5_OverTorque_HH OR bALM_Sp5_MotorOverTemp_HH OR bALM_Sp6_OverTorque_HH OR bALM_Sp6_MotorOverTemp_HH OR bALM_Sp7_OverTorque_HH OR bALM_Sp7_MotorOverTemp_HH OR bALM_Sp8_OverTorque_HH OR bALM_Sp8_MotorOverTemp_HH;
bAlarmActiveAny := bAlarmCriticalTrip OR bALM_ClampPress_H_Act OR bALM_ClampPress_L_Act OR bALM_SpindleTemp_H_Act OR bALM_DCBusLoad_H_Act OR bALM_DatumForce_H_Act OR bALM_DatumForce_L_Act OR bALM_CycleTime_H_Act OR bALM_ObsResidual_H_Act OR bALM_TwistImbal_H_Act OR bALM_Sp1_UnderTorque_LL OR bALM_Sp1_MotorOverTemp_H OR bALM_Sp1_StickSlip_H OR bALM_Sp1_VisionAlign_H OR bALM_Sp2_UnderTorque_LL OR bALM_Sp2_MotorOverTemp_H OR bALM_Sp2_StickSlip_H OR bALM_Sp2_VisionAlign_H OR bALM_Sp3_UnderTorque_LL OR bALM_Sp3_MotorOverTemp_H OR bALM_Sp3_StickSlip_H OR bALM_Sp3_VisionAlign_H OR bALM_Sp4_UnderTorque_LL OR bALM_Sp4_MotorOverTemp_H OR bALM_Sp4_StickSlip_H OR bALM_Sp4_VisionAlign_H OR bALM_Sp5_UnderTorque_LL OR bALM_Sp5_MotorOverTemp_H OR bALM_Sp5_StickSlip_H OR bALM_Sp5_VisionAlign_H OR bALM_Sp6_UnderTorque_LL OR bALM_Sp6_MotorOverTemp_H OR bALM_Sp6_StickSlip_H OR bALM_Sp6_VisionAlign_H OR bALM_Sp7_UnderTorque_LL OR bALM_Sp7_MotorOverTemp_H OR bALM_Sp7_StickSlip_H OR bALM_Sp7_VisionAlign_H OR bALM_Sp8_UnderTorque_LL OR bALM_Sp8_MotorOverTemp_H OR bALM_Sp8_StickSlip_H OR bALM_Sp8_VisionAlign_H;

(* ============================================================================ *)
(* PHASE 6: SAFETY INSTRUMENTED SYSTEM (SIS / SIF) ISO 13849-1 CATEGORY 4 PL e  *)
(*          DUAL-CHANNEL PERIMETER INTERLOCKS, DISCREPANCY, EDM & STO/SS1     *)
(* ============================================================================ *)

(* 1. Rising-edge qualification of manual Cat 4 PL e safety reset push-button *)
bSIF_ResetRisingEdge := bManualResetSafety AND (NOT bSIF_ResetPrev);
bSIF_ResetPrev := bManualResetSafety;

(* 2. Dual-Channel E-Stop Cross-Monitoring (Max discrepancy window: 400.0 [ms]) *)
IF bSIF_EStop_ChA <> bSIF_EStop_ChB THEN
    rSIF_EStop_Discrep_ms := rSIF_EStop_Discrep_ms + rScanTime_ms;
    IF rSIF_EStop_Discrep_ms >= 400.0 THEN
        bSIF_EStop_DiscrepFault := TRUE;
    END_IF;
ELSE
    rSIF_EStop_Discrep_ms := 0.0;
END_IF;

(* 3. Dual-Channel Safety Light Curtain OSSD1/OSSD2 Cross-Monitoring (Max: 250.0 [ms]) *)
IF bSIF_LightCurtain_OSSD1 <> bSIF_LightCurtain_OSSD2 THEN
    rSIF_LightCurt_Discrep_ms := rSIF_LightCurt_Discrep_ms + rScanTime_ms;
    IF rSIF_LightCurt_Discrep_ms >= 250.0 THEN
        bSIF_LightCurt_DiscrepFault := TRUE;
    END_IF;
ELSE
    rSIF_LightCurt_Discrep_ms := 0.0;
END_IF;

(* 4. Dual-Channel Rear Maintenance Guard Lock Cross-Monitoring (Max: 500.0 [ms]) *)
IF bSIF_GateLock_ChA <> bSIF_GateLock_ChB THEN
    rSIF_Gate_Discrep_ms := rSIF_Gate_Discrep_ms + rScanTime_ms;
    IF rSIF_Gate_Discrep_ms >= 500.0 THEN
        bSIF_Gate_DiscrepFault := TRUE;
    END_IF;
ELSE
    rSIF_Gate_Discrep_ms := 0.0;
END_IF;

(* 5. Dual-Channel Two-Hand / Safe-Enable Simultaneity Monitor (Max: 500.0 [ms]) *)
IF bSIF_TwoHandRun_ChA <> bSIF_TwoHandRun_ChB THEN
    rSIF_TwoHand_Discrep_ms := rSIF_TwoHand_Discrep_ms + rScanTime_ms;
    IF rSIF_TwoHand_Discrep_ms >= 500.0 THEN
        bSIF_TwoHand_DiscrepFault := TRUE;
    END_IF;
ELSE
    rSIF_TwoHand_Discrep_ms := 0.0;
END_IF;

(* 6. External Device Monitoring (EDM) & Dual-Channel STO Feedback Verification *)
IF (NOT bSafeStop_STO_Cmd) AND ((NOT bSIF_EDM_ContactorFbk) OR (NOT bSIF_STO_Confirmed_ChA) OR (NOT bSIF_STO_Confirmed_ChB)) THEN
    rSIF_EDM_FeedbackTmr_ms := rSIF_EDM_FeedbackTmr_ms + rScanTime_ms;
    IF rSIF_EDM_FeedbackTmr_ms >= 120.0 THEN
        bSIF_EDM_Fault := TRUE; (* Welded contactor or dual-channel STO relay failure [ms] *)
    END_IF;
ELSE
    rSIF_EDM_FeedbackTmr_ms := 0.0;
END_IF;

(* 7. Category 4 PL e Latching Trip & Manual Reset Interlock *)
IF (NOT bSIF_EStop_ChA) OR (NOT bSIF_EStop_ChB) OR
   (NOT bSIF_LightCurtain_OSSD1) OR (NOT bSIF_LightCurtain_OSSD2) OR
   (NOT bSIF_GateLock_ChA) OR (NOT bSIF_GateLock_ChB) OR
   (NOT bSIF_TwoHandRun_ChA) OR (NOT bSIF_TwoHandRun_ChB) OR
   bSIF_EStop_DiscrepFault OR bSIF_LightCurt_DiscrepFault OR
   bSIF_Gate_DiscrepFault OR bSIF_TwoHand_DiscrepFault OR bSIF_EDM_Fault THEN
    bSIF_LatchedTrip := TRUE;
END_IF;

IF bSIF_ResetRisingEdge AND
   bSIF_EStop_ChA AND bSIF_EStop_ChB AND
   bSIF_LightCurtain_OSSD1 AND bSIF_LightCurtain_OSSD2 AND
   bSIF_GateLock_ChA AND bSIF_GateLock_ChB AND
   bSIF_TwoHandRun_ChA AND bSIF_TwoHandRun_ChB AND
   bSIF_EDM_ContactorFbk THEN
    bSIF_EStop_DiscrepFault := FALSE;
    bSIF_LightCurt_DiscrepFault := FALSE;
    bSIF_Gate_DiscrepFault := FALSE;
    bSIF_TwoHand_DiscrepFault := FALSE;
    bSIF_EDM_Fault := FALSE;
    bSIF_LatchedTrip := FALSE;
    rSIF_SS1_RampTimer_ms := 0.0;
END_IF;

(* 8. Safe Stop 1 (SS1-t) Controlled Ramp-Down -> Safe Torque Off (STO) & Z-Slide Safe Brake Output *)
IF bSIF_LatchedTrip THEN
    bSafetyHealthy := FALSE;
    bSafeStop_SS1_Cmd := TRUE;
    rSIF_SS1_RampTimer_ms := rSIF_SS1_RampTimer_ms + rScanTime_ms;
    IF (rSIF_SS1_RampTimer_ms >= 150.0) OR (NOT bSIF_EStop_ChA) OR (NOT bSIF_EStop_ChB) THEN
        (* Immediate STO on E-Stop or after 150 ms SS1 deceleration window *)
        bSafeStop_STO_Cmd := FALSE; (* Active-low dual-channel STO trip *)
        rCmdZSlideSpeed_mm_s := 0.0;
        bCmdSp1_DriveEnable := FALSE; rCmdSp1_Speed_rpm := 0.0; rCmdSp1_TorqueLimit_Nm := 0.0;
        bCmdSp2_DriveEnable := FALSE; rCmdSp2_Speed_rpm := 0.0; rCmdSp2_TorqueLimit_Nm := 0.0;
        bCmdSp3_DriveEnable := FALSE; rCmdSp3_Speed_rpm := 0.0; rCmdSp3_TorqueLimit_Nm := 0.0;
        bCmdSp4_DriveEnable := FALSE; rCmdSp4_Speed_rpm := 0.0; rCmdSp4_TorqueLimit_Nm := 0.0;
        bCmdSp5_DriveEnable := FALSE; rCmdSp5_Speed_rpm := 0.0; rCmdSp5_TorqueLimit_Nm := 0.0;
        bCmdSp6_DriveEnable := FALSE; rCmdSp6_Speed_rpm := 0.0; rCmdSp6_TorqueLimit_Nm := 0.0;
        bCmdSp7_DriveEnable := FALSE; rCmdSp7_Speed_rpm := 0.0; rCmdSp7_TorqueLimit_Nm := 0.0;
        bCmdSp8_DriveEnable := FALSE; rCmdSp8_Speed_rpm := 0.0; rCmdSp8_TorqueLimit_Nm := 0.0;
    ELSE
        bSafeStop_STO_Cmd := TRUE;
    END_IF;
ELSE
    bSafetyHealthy := TRUE;
    bSafeStop_SS1_Cmd := FALSE;
    bSafeStop_STO_Cmd := TRUE;
    rSIF_SS1_RampTimer_ms := 0.0;
END_IF;

(* ============================================================================ *)
(* PHASE 7: ROLLING 50-CHASSIS SPC CAPABILITY (Cp / Cpk) BUFFERS &              *)
(*          32-BIT BIT-PACKED INDUSTRIAL TELEMETRY & DIAGNOSTIC REGISTERS       *)
(* ============================================================================ *)

(* Step 7A: Latch New Chassis Sample into 50-Chassis Circular Ring Buffer on Completing (State 16) *)
IF (iPackML_State = 16) AND (NOT bSPC_TriggerLogPrev) THEN
    aSPC_Torque_Hist[1, iSPC_WritePtr] := rOutSp1_FinalTorque_Nm;
    aSPC_Angle_Hist[1, iSPC_WritePtr]  := rOutSp1_FinalAngle_deg;
    aSPC_Clamp_Hist[1, iSPC_WritePtr]  := rOutSp1_EstClampLoad_kN;
    aSPC_Torque_Hist[2, iSPC_WritePtr] := rOutSp2_FinalTorque_Nm;
    aSPC_Angle_Hist[2, iSPC_WritePtr]  := rOutSp2_FinalAngle_deg;
    aSPC_Clamp_Hist[2, iSPC_WritePtr]  := rOutSp2_EstClampLoad_kN;
    aSPC_Torque_Hist[3, iSPC_WritePtr] := rOutSp3_FinalTorque_Nm;
    aSPC_Angle_Hist[3, iSPC_WritePtr]  := rOutSp3_FinalAngle_deg;
    aSPC_Clamp_Hist[3, iSPC_WritePtr]  := rOutSp3_EstClampLoad_kN;
    aSPC_Torque_Hist[4, iSPC_WritePtr] := rOutSp4_FinalTorque_Nm;
    aSPC_Angle_Hist[4, iSPC_WritePtr]  := rOutSp4_FinalAngle_deg;
    aSPC_Clamp_Hist[4, iSPC_WritePtr]  := rOutSp4_EstClampLoad_kN;
    aSPC_Torque_Hist[5, iSPC_WritePtr] := rOutSp5_FinalTorque_Nm;
    aSPC_Angle_Hist[5, iSPC_WritePtr]  := rOutSp5_FinalAngle_deg;
    aSPC_Clamp_Hist[5, iSPC_WritePtr]  := rOutSp5_EstClampLoad_kN;
    aSPC_Torque_Hist[6, iSPC_WritePtr] := rOutSp6_FinalTorque_Nm;
    aSPC_Angle_Hist[6, iSPC_WritePtr]  := rOutSp6_FinalAngle_deg;
    aSPC_Clamp_Hist[6, iSPC_WritePtr]  := rOutSp6_EstClampLoad_kN;
    aSPC_Torque_Hist[7, iSPC_WritePtr] := rOutSp7_FinalTorque_Nm;
    aSPC_Angle_Hist[7, iSPC_WritePtr]  := rOutSp7_FinalAngle_deg;
    aSPC_Clamp_Hist[7, iSPC_WritePtr]  := rOutSp7_EstClampLoad_kN;
    aSPC_Torque_Hist[8, iSPC_WritePtr] := rOutSp8_FinalTorque_Nm;
    aSPC_Angle_Hist[8, iSPC_WritePtr]  := rOutSp8_FinalAngle_deg;
    aSPC_Clamp_Hist[8, iSPC_WritePtr]  := rOutSp8_EstClampLoad_kN;
    IF iSPC_SampleCount < 50 THEN
        iSPC_SampleCount := iSPC_SampleCount + 1;
    END_IF;
    iSPC_WritePtr := iSPC_WritePtr + 1;
    IF iSPC_WritePtr > 50 THEN
        iSPC_WritePtr := 1;
    END_IF;

    (* Recompute Rolling Sample Mean Xbar, StdDev Sigma, Cp & Cpk for All 8 Spindles *)
    IF iSPC_SampleCount >= 5 THEN
        (* Spindle 1 Rolling 50-Chassis Statistical Process Control (SPC) *)
        rSPC_Sp1_MeanTorq_Nm := 0.0;
        rSPC_Sp1_MeanAngle_deg := 0.0;
        rSPC_Sp1_MeanClamp_kN := 0.0;
        FOR iIdx := 1 TO iSPC_SampleCount DO
            rSPC_Sp1_MeanTorq_Nm := rSPC_Sp1_MeanTorq_Nm + aSPC_Torque_Hist[1, iIdx];
            rSPC_Sp1_MeanAngle_deg := rSPC_Sp1_MeanAngle_deg + aSPC_Angle_Hist[1, iIdx];
            rSPC_Sp1_MeanClamp_kN := rSPC_Sp1_MeanClamp_kN + aSPC_Clamp_Hist[1, iIdx];
        END_FOR;
        rSPC_Sp1_MeanTorq_Nm := rSPC_Sp1_MeanTorq_Nm / INT_TO_REAL(iSPC_SampleCount);
        rSPC_Sp1_MeanAngle_deg := rSPC_Sp1_MeanAngle_deg / INT_TO_REAL(iSPC_SampleCount);
        rSPC_Sp1_MeanClamp_kN := rSPC_Sp1_MeanClamp_kN / INT_TO_REAL(iSPC_SampleCount);

        rSPC_Sp1_StdDevTorq_Nm := 0.0;
        FOR iIdx := 1 TO iSPC_SampleCount DO
            rSPC_Sp1_StdDevTorq_Nm := rSPC_Sp1_StdDevTorq_Nm + ((aSPC_Torque_Hist[1, iIdx] - rSPC_Sp1_MeanTorq_Nm) * (aSPC_Torque_Hist[1, iIdx] - rSPC_Sp1_MeanTorq_Nm));
        END_FOR;
        rSPC_Sp1_StdDevTorq_Nm := SQRT((rSPC_Sp1_StdDevTorq_Nm / INT_TO_REAL(iSPC_SampleCount - 1)) + 0.0001);
        rSPC_Sp1_Cp := (rTorqueTolPlus_Nm + rTorqueTolMinus_Nm) / (6.0 * rSPC_Sp1_StdDevTorq_Nm);
        IF (((rTargetTorque_Nm + rTorqueTolPlus_Nm) - rSPC_Sp1_MeanTorq_Nm) / (3.0 * rSPC_Sp1_StdDevTorq_Nm)) < ((rSPC_Sp1_MeanTorq_Nm - (rTargetTorque_Nm - rTorqueTolMinus_Nm)) / (3.0 * rSPC_Sp1_StdDevTorq_Nm)) THEN
            rSPC_Sp1_Cpk := ((rTargetTorque_Nm + rTorqueTolPlus_Nm) - rSPC_Sp1_MeanTorq_Nm) / (3.0 * rSPC_Sp1_StdDevTorq_Nm);
        ELSE
            rSPC_Sp1_Cpk := (rSPC_Sp1_MeanTorq_Nm - (rTargetTorque_Nm - rTorqueTolMinus_Nm)) / (3.0 * rSPC_Sp1_StdDevTorq_Nm);
        END_IF;
        IF rSPC_Sp1_Cpk < 0.0 THEN rSPC_Sp1_Cpk := 0.0; END_IF;
        rOutSp1_SPC_Cpk := rSPC_Sp1_Cpk;

        (* Spindle 2 Rolling 50-Chassis Statistical Process Control (SPC) *)
        rSPC_Sp2_MeanTorq_Nm := 0.0;
        rSPC_Sp2_MeanAngle_deg := 0.0;
        rSPC_Sp2_MeanClamp_kN := 0.0;
        FOR iIdx := 1 TO iSPC_SampleCount DO
            rSPC_Sp2_MeanTorq_Nm := rSPC_Sp2_MeanTorq_Nm + aSPC_Torque_Hist[2, iIdx];
            rSPC_Sp2_MeanAngle_deg := rSPC_Sp2_MeanAngle_deg + aSPC_Angle_Hist[2, iIdx];
            rSPC_Sp2_MeanClamp_kN := rSPC_Sp2_MeanClamp_kN + aSPC_Clamp_Hist[2, iIdx];
        END_FOR;
        rSPC_Sp2_MeanTorq_Nm := rSPC_Sp2_MeanTorq_Nm / INT_TO_REAL(iSPC_SampleCount);
        rSPC_Sp2_MeanAngle_deg := rSPC_Sp2_MeanAngle_deg / INT_TO_REAL(iSPC_SampleCount);
        rSPC_Sp2_MeanClamp_kN := rSPC_Sp2_MeanClamp_kN / INT_TO_REAL(iSPC_SampleCount);

        rSPC_Sp2_StdDevTorq_Nm := 0.0;
        FOR iIdx := 1 TO iSPC_SampleCount DO
            rSPC_Sp2_StdDevTorq_Nm := rSPC_Sp2_StdDevTorq_Nm + ((aSPC_Torque_Hist[2, iIdx] - rSPC_Sp2_MeanTorq_Nm) * (aSPC_Torque_Hist[2, iIdx] - rSPC_Sp2_MeanTorq_Nm));
        END_FOR;
        rSPC_Sp2_StdDevTorq_Nm := SQRT((rSPC_Sp2_StdDevTorq_Nm / INT_TO_REAL(iSPC_SampleCount - 1)) + 0.0001);
        rSPC_Sp2_Cp := (rTorqueTolPlus_Nm + rTorqueTolMinus_Nm) / (6.0 * rSPC_Sp2_StdDevTorq_Nm);
        IF (((rTargetTorque_Nm + rTorqueTolPlus_Nm) - rSPC_Sp2_MeanTorq_Nm) / (3.0 * rSPC_Sp2_StdDevTorq_Nm)) < ((rSPC_Sp2_MeanTorq_Nm - (rTargetTorque_Nm - rTorqueTolMinus_Nm)) / (3.0 * rSPC_Sp2_StdDevTorq_Nm)) THEN
            rSPC_Sp2_Cpk := ((rTargetTorque_Nm + rTorqueTolPlus_Nm) - rSPC_Sp2_MeanTorq_Nm) / (3.0 * rSPC_Sp2_StdDevTorq_Nm);
        ELSE
            rSPC_Sp2_Cpk := (rSPC_Sp2_MeanTorq_Nm - (rTargetTorque_Nm - rTorqueTolMinus_Nm)) / (3.0 * rSPC_Sp2_StdDevTorq_Nm);
        END_IF;
        IF rSPC_Sp2_Cpk < 0.0 THEN rSPC_Sp2_Cpk := 0.0; END_IF;
        rOutSp2_SPC_Cpk := rSPC_Sp2_Cpk;

        (* Spindle 3 Rolling 50-Chassis Statistical Process Control (SPC) *)
        rSPC_Sp3_MeanTorq_Nm := 0.0;
        rSPC_Sp3_MeanAngle_deg := 0.0;
        rSPC_Sp3_MeanClamp_kN := 0.0;
        FOR iIdx := 1 TO iSPC_SampleCount DO
            rSPC_Sp3_MeanTorq_Nm := rSPC_Sp3_MeanTorq_Nm + aSPC_Torque_Hist[3, iIdx];
            rSPC_Sp3_MeanAngle_deg := rSPC_Sp3_MeanAngle_deg + aSPC_Angle_Hist[3, iIdx];
            rSPC_Sp3_MeanClamp_kN := rSPC_Sp3_MeanClamp_kN + aSPC_Clamp_Hist[3, iIdx];
        END_FOR;
        rSPC_Sp3_MeanTorq_Nm := rSPC_Sp3_MeanTorq_Nm / INT_TO_REAL(iSPC_SampleCount);
        rSPC_Sp3_MeanAngle_deg := rSPC_Sp3_MeanAngle_deg / INT_TO_REAL(iSPC_SampleCount);
        rSPC_Sp3_MeanClamp_kN := rSPC_Sp3_MeanClamp_kN / INT_TO_REAL(iSPC_SampleCount);

        rSPC_Sp3_StdDevTorq_Nm := 0.0;
        FOR iIdx := 1 TO iSPC_SampleCount DO
            rSPC_Sp3_StdDevTorq_Nm := rSPC_Sp3_StdDevTorq_Nm + ((aSPC_Torque_Hist[3, iIdx] - rSPC_Sp3_MeanTorq_Nm) * (aSPC_Torque_Hist[3, iIdx] - rSPC_Sp3_MeanTorq_Nm));
        END_FOR;
        rSPC_Sp3_StdDevTorq_Nm := SQRT((rSPC_Sp3_StdDevTorq_Nm / INT_TO_REAL(iSPC_SampleCount - 1)) + 0.0001);
        rSPC_Sp3_Cp := (rTorqueTolPlus_Nm + rTorqueTolMinus_Nm) / (6.0 * rSPC_Sp3_StdDevTorq_Nm);
        IF (((rTargetTorque_Nm + rTorqueTolPlus_Nm) - rSPC_Sp3_MeanTorq_Nm) / (3.0 * rSPC_Sp3_StdDevTorq_Nm)) < ((rSPC_Sp3_MeanTorq_Nm - (rTargetTorque_Nm - rTorqueTolMinus_Nm)) / (3.0 * rSPC_Sp3_StdDevTorq_Nm)) THEN
            rSPC_Sp3_Cpk := ((rTargetTorque_Nm + rTorqueTolPlus_Nm) - rSPC_Sp3_MeanTorq_Nm) / (3.0 * rSPC_Sp3_StdDevTorq_Nm);
        ELSE
            rSPC_Sp3_Cpk := (rSPC_Sp3_MeanTorq_Nm - (rTargetTorque_Nm - rTorqueTolMinus_Nm)) / (3.0 * rSPC_Sp3_StdDevTorq_Nm);
        END_IF;
        IF rSPC_Sp3_Cpk < 0.0 THEN rSPC_Sp3_Cpk := 0.0; END_IF;
        rOutSp3_SPC_Cpk := rSPC_Sp3_Cpk;

        (* Spindle 4 Rolling 50-Chassis Statistical Process Control (SPC) *)
        rSPC_Sp4_MeanTorq_Nm := 0.0;
        rSPC_Sp4_MeanAngle_deg := 0.0;
        rSPC_Sp4_MeanClamp_kN := 0.0;
        FOR iIdx := 1 TO iSPC_SampleCount DO
            rSPC_Sp4_MeanTorq_Nm := rSPC_Sp4_MeanTorq_Nm + aSPC_Torque_Hist[4, iIdx];
            rSPC_Sp4_MeanAngle_deg := rSPC_Sp4_MeanAngle_deg + aSPC_Angle_Hist[4, iIdx];
            rSPC_Sp4_MeanClamp_kN := rSPC_Sp4_MeanClamp_kN + aSPC_Clamp_Hist[4, iIdx];
        END_FOR;
        rSPC_Sp4_MeanTorq_Nm := rSPC_Sp4_MeanTorq_Nm / INT_TO_REAL(iSPC_SampleCount);
        rSPC_Sp4_MeanAngle_deg := rSPC_Sp4_MeanAngle_deg / INT_TO_REAL(iSPC_SampleCount);
        rSPC_Sp4_MeanClamp_kN := rSPC_Sp4_MeanClamp_kN / INT_TO_REAL(iSPC_SampleCount);

        rSPC_Sp4_StdDevTorq_Nm := 0.0;
        FOR iIdx := 1 TO iSPC_SampleCount DO
            rSPC_Sp4_StdDevTorq_Nm := rSPC_Sp4_StdDevTorq_Nm + ((aSPC_Torque_Hist[4, iIdx] - rSPC_Sp4_MeanTorq_Nm) * (aSPC_Torque_Hist[4, iIdx] - rSPC_Sp4_MeanTorq_Nm));
        END_FOR;
        rSPC_Sp4_StdDevTorq_Nm := SQRT((rSPC_Sp4_StdDevTorq_Nm / INT_TO_REAL(iSPC_SampleCount - 1)) + 0.0001);
        rSPC_Sp4_Cp := (rTorqueTolPlus_Nm + rTorqueTolMinus_Nm) / (6.0 * rSPC_Sp4_StdDevTorq_Nm);
        IF (((rTargetTorque_Nm + rTorqueTolPlus_Nm) - rSPC_Sp4_MeanTorq_Nm) / (3.0 * rSPC_Sp4_StdDevTorq_Nm)) < ((rSPC_Sp4_MeanTorq_Nm - (rTargetTorque_Nm - rTorqueTolMinus_Nm)) / (3.0 * rSPC_Sp4_StdDevTorq_Nm)) THEN
            rSPC_Sp4_Cpk := ((rTargetTorque_Nm + rTorqueTolPlus_Nm) - rSPC_Sp4_MeanTorq_Nm) / (3.0 * rSPC_Sp4_StdDevTorq_Nm);
        ELSE
            rSPC_Sp4_Cpk := (rSPC_Sp4_MeanTorq_Nm - (rTargetTorque_Nm - rTorqueTolMinus_Nm)) / (3.0 * rSPC_Sp4_StdDevTorq_Nm);
        END_IF;
        IF rSPC_Sp4_Cpk < 0.0 THEN rSPC_Sp4_Cpk := 0.0; END_IF;
        rOutSp4_SPC_Cpk := rSPC_Sp4_Cpk;

        (* Spindle 5 Rolling 50-Chassis Statistical Process Control (SPC) *)
        rSPC_Sp5_MeanTorq_Nm := 0.0;
        rSPC_Sp5_MeanAngle_deg := 0.0;
        rSPC_Sp5_MeanClamp_kN := 0.0;
        FOR iIdx := 1 TO iSPC_SampleCount DO
            rSPC_Sp5_MeanTorq_Nm := rSPC_Sp5_MeanTorq_Nm + aSPC_Torque_Hist[5, iIdx];
            rSPC_Sp5_MeanAngle_deg := rSPC_Sp5_MeanAngle_deg + aSPC_Angle_Hist[5, iIdx];
            rSPC_Sp5_MeanClamp_kN := rSPC_Sp5_MeanClamp_kN + aSPC_Clamp_Hist[5, iIdx];
        END_FOR;
        rSPC_Sp5_MeanTorq_Nm := rSPC_Sp5_MeanTorq_Nm / INT_TO_REAL(iSPC_SampleCount);
        rSPC_Sp5_MeanAngle_deg := rSPC_Sp5_MeanAngle_deg / INT_TO_REAL(iSPC_SampleCount);
        rSPC_Sp5_MeanClamp_kN := rSPC_Sp5_MeanClamp_kN / INT_TO_REAL(iSPC_SampleCount);

        rSPC_Sp5_StdDevTorq_Nm := 0.0;
        FOR iIdx := 1 TO iSPC_SampleCount DO
            rSPC_Sp5_StdDevTorq_Nm := rSPC_Sp5_StdDevTorq_Nm + ((aSPC_Torque_Hist[5, iIdx] - rSPC_Sp5_MeanTorq_Nm) * (aSPC_Torque_Hist[5, iIdx] - rSPC_Sp5_MeanTorq_Nm));
        END_FOR;
        rSPC_Sp5_StdDevTorq_Nm := SQRT((rSPC_Sp5_StdDevTorq_Nm / INT_TO_REAL(iSPC_SampleCount - 1)) + 0.0001);
        rSPC_Sp5_Cp := (rTorqueTolPlus_Nm + rTorqueTolMinus_Nm) / (6.0 * rSPC_Sp5_StdDevTorq_Nm);
        IF (((rTargetTorque_Nm + rTorqueTolPlus_Nm) - rSPC_Sp5_MeanTorq_Nm) / (3.0 * rSPC_Sp5_StdDevTorq_Nm)) < ((rSPC_Sp5_MeanTorq_Nm - (rTargetTorque_Nm - rTorqueTolMinus_Nm)) / (3.0 * rSPC_Sp5_StdDevTorq_Nm)) THEN
            rSPC_Sp5_Cpk := ((rTargetTorque_Nm + rTorqueTolPlus_Nm) - rSPC_Sp5_MeanTorq_Nm) / (3.0 * rSPC_Sp5_StdDevTorq_Nm);
        ELSE
            rSPC_Sp5_Cpk := (rSPC_Sp5_MeanTorq_Nm - (rTargetTorque_Nm - rTorqueTolMinus_Nm)) / (3.0 * rSPC_Sp5_StdDevTorq_Nm);
        END_IF;
        IF rSPC_Sp5_Cpk < 0.0 THEN rSPC_Sp5_Cpk := 0.0; END_IF;
        rOutSp5_SPC_Cpk := rSPC_Sp5_Cpk;

        (* Spindle 6 Rolling 50-Chassis Statistical Process Control (SPC) *)
        rSPC_Sp6_MeanTorq_Nm := 0.0;
        rSPC_Sp6_MeanAngle_deg := 0.0;
        rSPC_Sp6_MeanClamp_kN := 0.0;
        FOR iIdx := 1 TO iSPC_SampleCount DO
            rSPC_Sp6_MeanTorq_Nm := rSPC_Sp6_MeanTorq_Nm + aSPC_Torque_Hist[6, iIdx];
            rSPC_Sp6_MeanAngle_deg := rSPC_Sp6_MeanAngle_deg + aSPC_Angle_Hist[6, iIdx];
            rSPC_Sp6_MeanClamp_kN := rSPC_Sp6_MeanClamp_kN + aSPC_Clamp_Hist[6, iIdx];
        END_FOR;
        rSPC_Sp6_MeanTorq_Nm := rSPC_Sp6_MeanTorq_Nm / INT_TO_REAL(iSPC_SampleCount);
        rSPC_Sp6_MeanAngle_deg := rSPC_Sp6_MeanAngle_deg / INT_TO_REAL(iSPC_SampleCount);
        rSPC_Sp6_MeanClamp_kN := rSPC_Sp6_MeanClamp_kN / INT_TO_REAL(iSPC_SampleCount);

        rSPC_Sp6_StdDevTorq_Nm := 0.0;
        FOR iIdx := 1 TO iSPC_SampleCount DO
            rSPC_Sp6_StdDevTorq_Nm := rSPC_Sp6_StdDevTorq_Nm + ((aSPC_Torque_Hist[6, iIdx] - rSPC_Sp6_MeanTorq_Nm) * (aSPC_Torque_Hist[6, iIdx] - rSPC_Sp6_MeanTorq_Nm));
        END_FOR;
        rSPC_Sp6_StdDevTorq_Nm := SQRT((rSPC_Sp6_StdDevTorq_Nm / INT_TO_REAL(iSPC_SampleCount - 1)) + 0.0001);
        rSPC_Sp6_Cp := (rTorqueTolPlus_Nm + rTorqueTolMinus_Nm) / (6.0 * rSPC_Sp6_StdDevTorq_Nm);
        IF (((rTargetTorque_Nm + rTorqueTolPlus_Nm) - rSPC_Sp6_MeanTorq_Nm) / (3.0 * rSPC_Sp6_StdDevTorq_Nm)) < ((rSPC_Sp6_MeanTorq_Nm - (rTargetTorque_Nm - rTorqueTolMinus_Nm)) / (3.0 * rSPC_Sp6_StdDevTorq_Nm)) THEN
            rSPC_Sp6_Cpk := ((rTargetTorque_Nm + rTorqueTolPlus_Nm) - rSPC_Sp6_MeanTorq_Nm) / (3.0 * rSPC_Sp6_StdDevTorq_Nm);
        ELSE
            rSPC_Sp6_Cpk := (rSPC_Sp6_MeanTorq_Nm - (rTargetTorque_Nm - rTorqueTolMinus_Nm)) / (3.0 * rSPC_Sp6_StdDevTorq_Nm);
        END_IF;
        IF rSPC_Sp6_Cpk < 0.0 THEN rSPC_Sp6_Cpk := 0.0; END_IF;
        rOutSp6_SPC_Cpk := rSPC_Sp6_Cpk;

        (* Spindle 7 Rolling 50-Chassis Statistical Process Control (SPC) *)
        rSPC_Sp7_MeanTorq_Nm := 0.0;
        rSPC_Sp7_MeanAngle_deg := 0.0;
        rSPC_Sp7_MeanClamp_kN := 0.0;
        FOR iIdx := 1 TO iSPC_SampleCount DO
            rSPC_Sp7_MeanTorq_Nm := rSPC_Sp7_MeanTorq_Nm + aSPC_Torque_Hist[7, iIdx];
            rSPC_Sp7_MeanAngle_deg := rSPC_Sp7_MeanAngle_deg + aSPC_Angle_Hist[7, iIdx];
            rSPC_Sp7_MeanClamp_kN := rSPC_Sp7_MeanClamp_kN + aSPC_Clamp_Hist[7, iIdx];
        END_FOR;
        rSPC_Sp7_MeanTorq_Nm := rSPC_Sp7_MeanTorq_Nm / INT_TO_REAL(iSPC_SampleCount);
        rSPC_Sp7_MeanAngle_deg := rSPC_Sp7_MeanAngle_deg / INT_TO_REAL(iSPC_SampleCount);
        rSPC_Sp7_MeanClamp_kN := rSPC_Sp7_MeanClamp_kN / INT_TO_REAL(iSPC_SampleCount);

        rSPC_Sp7_StdDevTorq_Nm := 0.0;
        FOR iIdx := 1 TO iSPC_SampleCount DO
            rSPC_Sp7_StdDevTorq_Nm := rSPC_Sp7_StdDevTorq_Nm + ((aSPC_Torque_Hist[7, iIdx] - rSPC_Sp7_MeanTorq_Nm) * (aSPC_Torque_Hist[7, iIdx] - rSPC_Sp7_MeanTorq_Nm));
        END_FOR;
        rSPC_Sp7_StdDevTorq_Nm := SQRT((rSPC_Sp7_StdDevTorq_Nm / INT_TO_REAL(iSPC_SampleCount - 1)) + 0.0001);
        rSPC_Sp7_Cp := (rTorqueTolPlus_Nm + rTorqueTolMinus_Nm) / (6.0 * rSPC_Sp7_StdDevTorq_Nm);
        IF (((rTargetTorque_Nm + rTorqueTolPlus_Nm) - rSPC_Sp7_MeanTorq_Nm) / (3.0 * rSPC_Sp7_StdDevTorq_Nm)) < ((rSPC_Sp7_MeanTorq_Nm - (rTargetTorque_Nm - rTorqueTolMinus_Nm)) / (3.0 * rSPC_Sp7_StdDevTorq_Nm)) THEN
            rSPC_Sp7_Cpk := ((rTargetTorque_Nm + rTorqueTolPlus_Nm) - rSPC_Sp7_MeanTorq_Nm) / (3.0 * rSPC_Sp7_StdDevTorq_Nm);
        ELSE
            rSPC_Sp7_Cpk := (rSPC_Sp7_MeanTorq_Nm - (rTargetTorque_Nm - rTorqueTolMinus_Nm)) / (3.0 * rSPC_Sp7_StdDevTorq_Nm);
        END_IF;
        IF rSPC_Sp7_Cpk < 0.0 THEN rSPC_Sp7_Cpk := 0.0; END_IF;
        rOutSp7_SPC_Cpk := rSPC_Sp7_Cpk;

        (* Spindle 8 Rolling 50-Chassis Statistical Process Control (SPC) *)
        rSPC_Sp8_MeanTorq_Nm := 0.0;
        rSPC_Sp8_MeanAngle_deg := 0.0;
        rSPC_Sp8_MeanClamp_kN := 0.0;
        FOR iIdx := 1 TO iSPC_SampleCount DO
            rSPC_Sp8_MeanTorq_Nm := rSPC_Sp8_MeanTorq_Nm + aSPC_Torque_Hist[8, iIdx];
            rSPC_Sp8_MeanAngle_deg := rSPC_Sp8_MeanAngle_deg + aSPC_Angle_Hist[8, iIdx];
            rSPC_Sp8_MeanClamp_kN := rSPC_Sp8_MeanClamp_kN + aSPC_Clamp_Hist[8, iIdx];
        END_FOR;
        rSPC_Sp8_MeanTorq_Nm := rSPC_Sp8_MeanTorq_Nm / INT_TO_REAL(iSPC_SampleCount);
        rSPC_Sp8_MeanAngle_deg := rSPC_Sp8_MeanAngle_deg / INT_TO_REAL(iSPC_SampleCount);
        rSPC_Sp8_MeanClamp_kN := rSPC_Sp8_MeanClamp_kN / INT_TO_REAL(iSPC_SampleCount);

        rSPC_Sp8_StdDevTorq_Nm := 0.0;
        FOR iIdx := 1 TO iSPC_SampleCount DO
            rSPC_Sp8_StdDevTorq_Nm := rSPC_Sp8_StdDevTorq_Nm + ((aSPC_Torque_Hist[8, iIdx] - rSPC_Sp8_MeanTorq_Nm) * (aSPC_Torque_Hist[8, iIdx] - rSPC_Sp8_MeanTorq_Nm));
        END_FOR;
        rSPC_Sp8_StdDevTorq_Nm := SQRT((rSPC_Sp8_StdDevTorq_Nm / INT_TO_REAL(iSPC_SampleCount - 1)) + 0.0001);
        rSPC_Sp8_Cp := (rTorqueTolPlus_Nm + rTorqueTolMinus_Nm) / (6.0 * rSPC_Sp8_StdDevTorq_Nm);
        IF (((rTargetTorque_Nm + rTorqueTolPlus_Nm) - rSPC_Sp8_MeanTorq_Nm) / (3.0 * rSPC_Sp8_StdDevTorq_Nm)) < ((rSPC_Sp8_MeanTorq_Nm - (rTargetTorque_Nm - rTorqueTolMinus_Nm)) / (3.0 * rSPC_Sp8_StdDevTorq_Nm)) THEN
            rSPC_Sp8_Cpk := ((rTargetTorque_Nm + rTorqueTolPlus_Nm) - rSPC_Sp8_MeanTorq_Nm) / (3.0 * rSPC_Sp8_StdDevTorq_Nm);
        ELSE
            rSPC_Sp8_Cpk := (rSPC_Sp8_MeanTorq_Nm - (rTargetTorque_Nm - rTorqueTolMinus_Nm)) / (3.0 * rSPC_Sp8_StdDevTorq_Nm);
        END_IF;
        IF rSPC_Sp8_Cpk < 0.0 THEN rSPC_Sp8_Cpk := 0.0; END_IF;
        rOutSp8_SPC_Cpk := rSPC_Sp8_Cpk;

    END_IF;
END_IF;
bSPC_TriggerLogPrev := (iPackML_State = 16);

(* Step 7B: 32-Bit Bit-Packed Industrial Telemetry Registers (MES / SCADA / Safety HMI) *)
(* Register 1: dwStationStatus — PackML State (Bits 0..4), SubStep (Bits 8..15), Handshakes (Bits 16..23) *)
dwStationStatus := INT_TO_DWORD(iPackML_State) AND 16#0000001F;
dwStationStatus := dwStationStatus OR SHL(INT_TO_DWORD(iStationSubStep) AND 16#000000FF, 8);
IF bStationReady           THEN dwStationStatus := dwStationStatus OR 16#00010000; END_IF;
IF bCycleActive            THEN dwStationStatus := dwStationStatus OR 16#00020000; END_IF;
IF bCyclePassOK            THEN dwStationStatus := dwStationStatus OR 16#00040000; END_IF;
IF bCycleFailNOK           THEN dwStationStatus := dwStationStatus OR 16#00080000; END_IF;
IF bChassisInPosition      THEN dwStationStatus := dwStationStatus OR 16#00100000; END_IF;
IF bFixtureClampedFeedback THEN dwStationStatus := dwStationStatus OR 16#00200000; END_IF;
IF bSpindleHeadLowered     THEN dwStationStatus := dwStationStatus OR 16#00400000; END_IF;
IF bAllSpindlesSnug        THEN dwStationStatus := dwStationStatus OR 16#00800000; END_IF;
IF bAllSpindlesDone        THEN dwStationStatus := dwStationStatus OR 16#01000000; END_IF;
IF bAlarmActiveAny         THEN dwStationStatus := dwStationStatus OR 16#02000000; END_IF;
IF bAlarmCriticalTrip      THEN dwStationStatus := dwStationStatus OR 16#04000000; END_IF;
IF bSimulationMode         THEN dwStationStatus := dwStationStatus OR 16#80000000; END_IF;

(* Register 2: dwSafetyDiag — Cat 4 PL e Channel Status, Discrepancies & STO/SS1 *)
dwSafetyDiag := 16#0;
IF bSafetyHealthy             THEN dwSafetyDiag := dwSafetyDiag OR 16#00000001; END_IF;
IF bSafeStop_STO_Cmd          THEN dwSafetyDiag := dwSafetyDiag OR 16#00000002; END_IF;
IF bSafeStop_SS1_Cmd          THEN dwSafetyDiag := dwSafetyDiag OR 16#00000004; END_IF;
IF bSIF_LatchedTrip           THEN dwSafetyDiag := dwSafetyDiag OR 16#00000008; END_IF;
IF bSIF_EStop_ChA             THEN dwSafetyDiag := dwSafetyDiag OR 16#00000010; END_IF;
IF bSIF_EStop_ChB             THEN dwSafetyDiag := dwSafetyDiag OR 16#00000020; END_IF;
IF bSIF_LightCurtain_OSSD1    THEN dwSafetyDiag := dwSafetyDiag OR 16#00000040; END_IF;
IF bSIF_LightCurtain_OSSD2    THEN dwSafetyDiag := dwSafetyDiag OR 16#00000080; END_IF;
IF bSIF_GateLock_ChA          THEN dwSafetyDiag := dwSafetyDiag OR 16#00000100; END_IF;
IF bSIF_GateLock_ChB          THEN dwSafetyDiag := dwSafetyDiag OR 16#00000200; END_IF;
IF bSIF_EDM_ContactorFbk      THEN dwSafetyDiag := dwSafetyDiag OR 16#00000400; END_IF;
IF bSIF_EStop_DiscrepFault    THEN dwSafetyDiag := dwSafetyDiag OR 16#00010000; END_IF;
IF bSIF_LightCurt_DiscrepFault THEN dwSafetyDiag := dwSafetyDiag OR 16#00020000; END_IF;
IF bSIF_Gate_DiscrepFault     THEN dwSafetyDiag := dwSafetyDiag OR 16#00040000; END_IF;
IF bSIF_TwoHand_DiscrepFault  THEN dwSafetyDiag := dwSafetyDiag OR 16#00080000; END_IF;
IF bSIF_EDM_Fault             THEN dwSafetyDiag := dwSafetyDiag OR 16#00100000; END_IF;

(* Register 3: dwTMRHealth — 4 Station Triad Modes & Channel Fault Flags *)
dwTMRHealth := (INT_TO_DWORD(iTMR_ClampPress_Mode) AND 16#00000003);
dwTMRHealth := dwTMRHealth OR SHL(INT_TO_DWORD(iTMR_SpindleTemp_Mode) AND 16#00000003, 2);
dwTMRHealth := dwTMRHealth OR SHL(INT_TO_DWORD(iTMR_DCBusLoad_Mode) AND 16#00000003, 4);
dwTMRHealth := dwTMRHealth OR SHL(INT_TO_DWORD(iTMR_DatumForce_Mode) AND 16#00000003, 6);
IF bTMR_ClampPress_Trip  THEN dwTMRHealth := dwTMRHealth OR 16#00000100; END_IF;
IF bTMR_SpindleTemp_Trip THEN dwTMRHealth := dwTMRHealth OR 16#00000200; END_IF;
IF bTMR_DCBusLoad_Trip   THEN dwTMRHealth := dwTMRHealth OR 16#00000400; END_IF;
IF bTMR_DatumForce_Trip  THEN dwTMRHealth := dwTMRHealth OR 16#00000800; END_IF;

(* Registers 4 & 5: dwSpindleStatus1_4 & dwSpindleStatus5_8 (8 bits per spindle) *)
dwSpindleStatus1_4 := 16#0;
IF bOutSp1_JointOK        THEN dwSpindleStatus1_4 := dwSpindleStatus1_4 OR SHL(DWORD#16#01, 0); END_IF;
IF bOutSp1_JointNOK       THEN dwSpindleStatus1_4 := dwSpindleStatus1_4 OR SHL(DWORD#16#02, 0); END_IF;
IF bSp1_SnugReached       THEN dwSpindleStatus1_4 := dwSpindleStatus1_4 OR SHL(DWORD#16#04, 0); END_IF;
IF bSp1_YieldDetected     THEN dwSpindleStatus1_4 := dwSpindleStatus1_4 OR SHL(DWORD#16#08, 0); END_IF;
IF bSp1_SocketEngaged     THEN dwSpindleStatus1_4 := dwSpindleStatus1_4 OR SHL(DWORD#16#10, 0); END_IF;
IF bSp1_CrossThreadFault  THEN dwSpindleStatus1_4 := dwSpindleStatus1_4 OR SHL(DWORD#16#20, 0); END_IF;
IF bSp1_Torq_TMR_Trip     THEN dwSpindleStatus1_4 := dwSpindleStatus1_4 OR SHL(DWORD#16#40, 0); END_IF;
IF bSp1_DriveFault        THEN dwSpindleStatus1_4 := dwSpindleStatus1_4 OR SHL(DWORD#16#80, 0); END_IF;
IF bOutSp2_JointOK        THEN dwSpindleStatus1_4 := dwSpindleStatus1_4 OR SHL(DWORD#16#01, 8); END_IF;
IF bOutSp2_JointNOK       THEN dwSpindleStatus1_4 := dwSpindleStatus1_4 OR SHL(DWORD#16#02, 8); END_IF;
IF bSp2_SnugReached       THEN dwSpindleStatus1_4 := dwSpindleStatus1_4 OR SHL(DWORD#16#04, 8); END_IF;
IF bSp2_YieldDetected     THEN dwSpindleStatus1_4 := dwSpindleStatus1_4 OR SHL(DWORD#16#08, 8); END_IF;
IF bSp2_SocketEngaged     THEN dwSpindleStatus1_4 := dwSpindleStatus1_4 OR SHL(DWORD#16#10, 8); END_IF;
IF bSp2_CrossThreadFault  THEN dwSpindleStatus1_4 := dwSpindleStatus1_4 OR SHL(DWORD#16#20, 8); END_IF;
IF bSp2_Torq_TMR_Trip     THEN dwSpindleStatus1_4 := dwSpindleStatus1_4 OR SHL(DWORD#16#40, 8); END_IF;
IF bSp2_DriveFault        THEN dwSpindleStatus1_4 := dwSpindleStatus1_4 OR SHL(DWORD#16#80, 8); END_IF;
IF bOutSp3_JointOK        THEN dwSpindleStatus1_4 := dwSpindleStatus1_4 OR SHL(DWORD#16#01, 16); END_IF;
IF bOutSp3_JointNOK       THEN dwSpindleStatus1_4 := dwSpindleStatus1_4 OR SHL(DWORD#16#02, 16); END_IF;
IF bSp3_SnugReached       THEN dwSpindleStatus1_4 := dwSpindleStatus1_4 OR SHL(DWORD#16#04, 16); END_IF;
IF bSp3_YieldDetected     THEN dwSpindleStatus1_4 := dwSpindleStatus1_4 OR SHL(DWORD#16#08, 16); END_IF;
IF bSp3_SocketEngaged     THEN dwSpindleStatus1_4 := dwSpindleStatus1_4 OR SHL(DWORD#16#10, 16); END_IF;
IF bSp3_CrossThreadFault  THEN dwSpindleStatus1_4 := dwSpindleStatus1_4 OR SHL(DWORD#16#20, 16); END_IF;
IF bSp3_Torq_TMR_Trip     THEN dwSpindleStatus1_4 := dwSpindleStatus1_4 OR SHL(DWORD#16#40, 16); END_IF;
IF bSp3_DriveFault        THEN dwSpindleStatus1_4 := dwSpindleStatus1_4 OR SHL(DWORD#16#80, 16); END_IF;
IF bOutSp4_JointOK        THEN dwSpindleStatus1_4 := dwSpindleStatus1_4 OR SHL(DWORD#16#01, 24); END_IF;
IF bOutSp4_JointNOK       THEN dwSpindleStatus1_4 := dwSpindleStatus1_4 OR SHL(DWORD#16#02, 24); END_IF;
IF bSp4_SnugReached       THEN dwSpindleStatus1_4 := dwSpindleStatus1_4 OR SHL(DWORD#16#04, 24); END_IF;
IF bSp4_YieldDetected     THEN dwSpindleStatus1_4 := dwSpindleStatus1_4 OR SHL(DWORD#16#08, 24); END_IF;
IF bSp4_SocketEngaged     THEN dwSpindleStatus1_4 := dwSpindleStatus1_4 OR SHL(DWORD#16#10, 24); END_IF;
IF bSp4_CrossThreadFault  THEN dwSpindleStatus1_4 := dwSpindleStatus1_4 OR SHL(DWORD#16#20, 24); END_IF;
IF bSp4_Torq_TMR_Trip     THEN dwSpindleStatus1_4 := dwSpindleStatus1_4 OR SHL(DWORD#16#40, 24); END_IF;
IF bSp4_DriveFault        THEN dwSpindleStatus1_4 := dwSpindleStatus1_4 OR SHL(DWORD#16#80, 24); END_IF;

dwSpindleStatus5_8 := 16#0;
IF bOutSp5_JointOK        THEN dwSpindleStatus5_8 := dwSpindleStatus5_8 OR SHL(DWORD#16#01, 0); END_IF;
IF bOutSp5_JointNOK       THEN dwSpindleStatus5_8 := dwSpindleStatus5_8 OR SHL(DWORD#16#02, 0); END_IF;
IF bSp5_SnugReached       THEN dwSpindleStatus5_8 := dwSpindleStatus5_8 OR SHL(DWORD#16#04, 0); END_IF;
IF bSp5_YieldDetected     THEN dwSpindleStatus5_8 := dwSpindleStatus5_8 OR SHL(DWORD#16#08, 0); END_IF;
IF bSp5_SocketEngaged     THEN dwSpindleStatus5_8 := dwSpindleStatus5_8 OR SHL(DWORD#16#10, 0); END_IF;
IF bSp5_CrossThreadFault  THEN dwSpindleStatus5_8 := dwSpindleStatus5_8 OR SHL(DWORD#16#20, 0); END_IF;
IF bSp5_Torq_TMR_Trip     THEN dwSpindleStatus5_8 := dwSpindleStatus5_8 OR SHL(DWORD#16#40, 0); END_IF;
IF bSp5_DriveFault        THEN dwSpindleStatus5_8 := dwSpindleStatus5_8 OR SHL(DWORD#16#80, 0); END_IF;
IF bOutSp6_JointOK        THEN dwSpindleStatus5_8 := dwSpindleStatus5_8 OR SHL(DWORD#16#01, 8); END_IF;
IF bOutSp6_JointNOK       THEN dwSpindleStatus5_8 := dwSpindleStatus5_8 OR SHL(DWORD#16#02, 8); END_IF;
IF bSp6_SnugReached       THEN dwSpindleStatus5_8 := dwSpindleStatus5_8 OR SHL(DWORD#16#04, 8); END_IF;
IF bSp6_YieldDetected     THEN dwSpindleStatus5_8 := dwSpindleStatus5_8 OR SHL(DWORD#16#08, 8); END_IF;
IF bSp6_SocketEngaged     THEN dwSpindleStatus5_8 := dwSpindleStatus5_8 OR SHL(DWORD#16#10, 8); END_IF;
IF bSp6_CrossThreadFault  THEN dwSpindleStatus5_8 := dwSpindleStatus5_8 OR SHL(DWORD#16#20, 8); END_IF;
IF bSp6_Torq_TMR_Trip     THEN dwSpindleStatus5_8 := dwSpindleStatus5_8 OR SHL(DWORD#16#40, 8); END_IF;
IF bSp6_DriveFault        THEN dwSpindleStatus5_8 := dwSpindleStatus5_8 OR SHL(DWORD#16#80, 8); END_IF;
IF bOutSp7_JointOK        THEN dwSpindleStatus5_8 := dwSpindleStatus5_8 OR SHL(DWORD#16#01, 16); END_IF;
IF bOutSp7_JointNOK       THEN dwSpindleStatus5_8 := dwSpindleStatus5_8 OR SHL(DWORD#16#02, 16); END_IF;
IF bSp7_SnugReached       THEN dwSpindleStatus5_8 := dwSpindleStatus5_8 OR SHL(DWORD#16#04, 16); END_IF;
IF bSp7_YieldDetected     THEN dwSpindleStatus5_8 := dwSpindleStatus5_8 OR SHL(DWORD#16#08, 16); END_IF;
IF bSp7_SocketEngaged     THEN dwSpindleStatus5_8 := dwSpindleStatus5_8 OR SHL(DWORD#16#10, 16); END_IF;
IF bSp7_CrossThreadFault  THEN dwSpindleStatus5_8 := dwSpindleStatus5_8 OR SHL(DWORD#16#20, 16); END_IF;
IF bSp7_Torq_TMR_Trip     THEN dwSpindleStatus5_8 := dwSpindleStatus5_8 OR SHL(DWORD#16#40, 16); END_IF;
IF bSp7_DriveFault        THEN dwSpindleStatus5_8 := dwSpindleStatus5_8 OR SHL(DWORD#16#80, 16); END_IF;
IF bOutSp8_JointOK        THEN dwSpindleStatus5_8 := dwSpindleStatus5_8 OR SHL(DWORD#16#01, 24); END_IF;
IF bOutSp8_JointNOK       THEN dwSpindleStatus5_8 := dwSpindleStatus5_8 OR SHL(DWORD#16#02, 24); END_IF;
IF bSp8_SnugReached       THEN dwSpindleStatus5_8 := dwSpindleStatus5_8 OR SHL(DWORD#16#04, 24); END_IF;
IF bSp8_YieldDetected     THEN dwSpindleStatus5_8 := dwSpindleStatus5_8 OR SHL(DWORD#16#08, 24); END_IF;
IF bSp8_SocketEngaged     THEN dwSpindleStatus5_8 := dwSpindleStatus5_8 OR SHL(DWORD#16#10, 24); END_IF;
IF bSp8_CrossThreadFault  THEN dwSpindleStatus5_8 := dwSpindleStatus5_8 OR SHL(DWORD#16#20, 24); END_IF;
IF bSp8_Torq_TMR_Trip     THEN dwSpindleStatus5_8 := dwSpindleStatus5_8 OR SHL(DWORD#16#40, 24); END_IF;
IF bSp8_DriveFault        THEN dwSpindleStatus5_8 := dwSpindleStatus5_8 OR SHL(DWORD#16#80, 24); END_IF;

(* Registers 6 & 7: dwAlarmSummary1 & dwAlarmSummary2 *)
dwAlarmSummary1 := 16#0;
IF bALM_ClampPress_HH_Act  THEN dwAlarmSummary1 := dwAlarmSummary1 OR 16#00000001; END_IF;
IF bALM_ClampPress_H_Act   THEN dwAlarmSummary1 := dwAlarmSummary1 OR 16#00000002; END_IF;
IF bALM_ClampPress_L_Act   THEN dwAlarmSummary1 := dwAlarmSummary1 OR 16#00000004; END_IF;
IF bALM_ClampPress_LL_Act  THEN dwAlarmSummary1 := dwAlarmSummary1 OR 16#00000008; END_IF;
IF bALM_SpindleTemp_HH_Act THEN dwAlarmSummary1 := dwAlarmSummary1 OR 16#00000010; END_IF;
IF bALM_SpindleTemp_H_Act  THEN dwAlarmSummary1 := dwAlarmSummary1 OR 16#00000020; END_IF;
IF bALM_DCBusLoad_HH_Act   THEN dwAlarmSummary1 := dwAlarmSummary1 OR 16#00000040; END_IF;
IF bALM_DCBusLoad_H_Act    THEN dwAlarmSummary1 := dwAlarmSummary1 OR 16#00000080; END_IF;
IF bALM_DatumForce_LL_Act  THEN dwAlarmSummary1 := dwAlarmSummary1 OR 16#00000100; END_IF;
IF bALM_CycleTime_H_Act    THEN dwAlarmSummary1 := dwAlarmSummary1 OR 16#00000200; END_IF;
IF bALM_ObsResidual_H_Act  THEN dwAlarmSummary1 := dwAlarmSummary1 OR 16#00000400; END_IF;
IF bALM_TwistImbal_H_Act   THEN dwAlarmSummary1 := dwAlarmSummary1 OR 16#00000800; END_IF;

dwAlarmSummary2 := 16#0;
IF bALM_Sp1_OverTorque_HH    THEN dwAlarmSummary2 := dwAlarmSummary2 OR SHL(DWORD#16#01, 0); END_IF;
IF bALM_Sp1_UnderTorque_LL   THEN dwAlarmSummary2 := dwAlarmSummary2 OR SHL(DWORD#16#02, 0); END_IF;
IF bALM_Sp1_MotorOverTemp_HH THEN dwAlarmSummary2 := dwAlarmSummary2 OR SHL(DWORD#16#04, 0); END_IF;
IF bALM_Sp1_StickSlip_H      THEN dwAlarmSummary2 := dwAlarmSummary2 OR SHL(DWORD#16#08, 0); END_IF;
IF bALM_Sp2_OverTorque_HH    THEN dwAlarmSummary2 := dwAlarmSummary2 OR SHL(DWORD#16#01, 4); END_IF;
IF bALM_Sp2_UnderTorque_LL   THEN dwAlarmSummary2 := dwAlarmSummary2 OR SHL(DWORD#16#02, 4); END_IF;
IF bALM_Sp2_MotorOverTemp_HH THEN dwAlarmSummary2 := dwAlarmSummary2 OR SHL(DWORD#16#04, 4); END_IF;
IF bALM_Sp2_StickSlip_H      THEN dwAlarmSummary2 := dwAlarmSummary2 OR SHL(DWORD#16#08, 4); END_IF;
IF bALM_Sp3_OverTorque_HH    THEN dwAlarmSummary2 := dwAlarmSummary2 OR SHL(DWORD#16#01, 8); END_IF;
IF bALM_Sp3_UnderTorque_LL   THEN dwAlarmSummary2 := dwAlarmSummary2 OR SHL(DWORD#16#02, 8); END_IF;
IF bALM_Sp3_MotorOverTemp_HH THEN dwAlarmSummary2 := dwAlarmSummary2 OR SHL(DWORD#16#04, 8); END_IF;
IF bALM_Sp3_StickSlip_H      THEN dwAlarmSummary2 := dwAlarmSummary2 OR SHL(DWORD#16#08, 8); END_IF;
IF bALM_Sp4_OverTorque_HH    THEN dwAlarmSummary2 := dwAlarmSummary2 OR SHL(DWORD#16#01, 12); END_IF;
IF bALM_Sp4_UnderTorque_LL   THEN dwAlarmSummary2 := dwAlarmSummary2 OR SHL(DWORD#16#02, 12); END_IF;
IF bALM_Sp4_MotorOverTemp_HH THEN dwAlarmSummary2 := dwAlarmSummary2 OR SHL(DWORD#16#04, 12); END_IF;
IF bALM_Sp4_StickSlip_H      THEN dwAlarmSummary2 := dwAlarmSummary2 OR SHL(DWORD#16#08, 12); END_IF;
IF bALM_Sp5_OverTorque_HH    THEN dwAlarmSummary2 := dwAlarmSummary2 OR SHL(DWORD#16#01, 16); END_IF;
IF bALM_Sp5_UnderTorque_LL   THEN dwAlarmSummary2 := dwAlarmSummary2 OR SHL(DWORD#16#02, 16); END_IF;
IF bALM_Sp5_MotorOverTemp_HH THEN dwAlarmSummary2 := dwAlarmSummary2 OR SHL(DWORD#16#04, 16); END_IF;
IF bALM_Sp5_StickSlip_H      THEN dwAlarmSummary2 := dwAlarmSummary2 OR SHL(DWORD#16#08, 16); END_IF;
IF bALM_Sp6_OverTorque_HH    THEN dwAlarmSummary2 := dwAlarmSummary2 OR SHL(DWORD#16#01, 20); END_IF;
IF bALM_Sp6_UnderTorque_LL   THEN dwAlarmSummary2 := dwAlarmSummary2 OR SHL(DWORD#16#02, 20); END_IF;
IF bALM_Sp6_MotorOverTemp_HH THEN dwAlarmSummary2 := dwAlarmSummary2 OR SHL(DWORD#16#04, 20); END_IF;
IF bALM_Sp6_StickSlip_H      THEN dwAlarmSummary2 := dwAlarmSummary2 OR SHL(DWORD#16#08, 20); END_IF;
IF bALM_Sp7_OverTorque_HH    THEN dwAlarmSummary2 := dwAlarmSummary2 OR SHL(DWORD#16#01, 24); END_IF;
IF bALM_Sp7_UnderTorque_LL   THEN dwAlarmSummary2 := dwAlarmSummary2 OR SHL(DWORD#16#02, 24); END_IF;
IF bALM_Sp7_MotorOverTemp_HH THEN dwAlarmSummary2 := dwAlarmSummary2 OR SHL(DWORD#16#04, 24); END_IF;
IF bALM_Sp7_StickSlip_H      THEN dwAlarmSummary2 := dwAlarmSummary2 OR SHL(DWORD#16#08, 24); END_IF;
IF bALM_Sp8_OverTorque_HH    THEN dwAlarmSummary2 := dwAlarmSummary2 OR SHL(DWORD#16#01, 28); END_IF;
IF bALM_Sp8_UnderTorque_LL   THEN dwAlarmSummary2 := dwAlarmSummary2 OR SHL(DWORD#16#02, 28); END_IF;
IF bALM_Sp8_MotorOverTemp_HH THEN dwAlarmSummary2 := dwAlarmSummary2 OR SHL(DWORD#16#04, 28); END_IF;
IF bALM_Sp8_StickSlip_H      THEN dwAlarmSummary2 := dwAlarmSummary2 OR SHL(DWORD#16#08, 28); END_IF;

(* Register 8: dwSPCStatus — Sample Count (Bits 0..7) & Per-Spindle Cpk >= 1.33 Flags (Bits 8..15) *)
dwSPCStatus := INT_TO_DWORD(iSPC_SampleCount) AND 16#000000FF;
IF rSPC_Sp1_Cpk >= 1.33 THEN dwSPCStatus := dwSPCStatus OR SHL(DWORD#16#01, 8); END_IF;
IF rSPC_Sp1_Cpk >= 1.67 THEN dwSPCStatus := dwSPCStatus OR SHL(DWORD#16#01, 16); END_IF;
IF rSPC_Sp2_Cpk >= 1.33 THEN dwSPCStatus := dwSPCStatus OR SHL(DWORD#16#01, 9); END_IF;
IF rSPC_Sp2_Cpk >= 1.67 THEN dwSPCStatus := dwSPCStatus OR SHL(DWORD#16#01, 17); END_IF;
IF rSPC_Sp3_Cpk >= 1.33 THEN dwSPCStatus := dwSPCStatus OR SHL(DWORD#16#01, 10); END_IF;
IF rSPC_Sp3_Cpk >= 1.67 THEN dwSPCStatus := dwSPCStatus OR SHL(DWORD#16#01, 18); END_IF;
IF rSPC_Sp4_Cpk >= 1.33 THEN dwSPCStatus := dwSPCStatus OR SHL(DWORD#16#01, 11); END_IF;
IF rSPC_Sp4_Cpk >= 1.67 THEN dwSPCStatus := dwSPCStatus OR SHL(DWORD#16#01, 19); END_IF;
IF rSPC_Sp5_Cpk >= 1.33 THEN dwSPCStatus := dwSPCStatus OR SHL(DWORD#16#01, 12); END_IF;
IF rSPC_Sp5_Cpk >= 1.67 THEN dwSPCStatus := dwSPCStatus OR SHL(DWORD#16#01, 20); END_IF;
IF rSPC_Sp6_Cpk >= 1.33 THEN dwSPCStatus := dwSPCStatus OR SHL(DWORD#16#01, 13); END_IF;
IF rSPC_Sp6_Cpk >= 1.67 THEN dwSPCStatus := dwSPCStatus OR SHL(DWORD#16#01, 21); END_IF;
IF rSPC_Sp7_Cpk >= 1.33 THEN dwSPCStatus := dwSPCStatus OR SHL(DWORD#16#01, 14); END_IF;
IF rSPC_Sp7_Cpk >= 1.67 THEN dwSPCStatus := dwSPCStatus OR SHL(DWORD#16#01, 22); END_IF;
IF rSPC_Sp8_Cpk >= 1.33 THEN dwSPCStatus := dwSPCStatus OR SHL(DWORD#16#01, 15); END_IF;
IF rSPC_Sp8_Cpk >= 1.67 THEN dwSPCStatus := dwSPCStatus OR SHL(DWORD#16#01, 23); END_IF;

END_FUNCTION_BLOCK