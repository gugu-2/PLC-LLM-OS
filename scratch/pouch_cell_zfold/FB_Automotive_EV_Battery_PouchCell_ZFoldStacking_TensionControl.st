FUNCTION_BLOCK FB_Automotive_EV_Battery_PouchCell_ZFoldStacking_TensionControl
(* ========================================================================================= *)
(* LUMINA ADVANCED AUTOMATION ARCHITECTURE — CYBER-PHYSICAL SYSTEM CLASS DEFINITION           *)
(* ASSET IDENTIFIER : ASS-EV-POUCH-ZFOLD-STACK-007                                           *)
(* SYSTEM TITLE     : High-Speed EV Battery Pouch Cell Automated Z-Fold Stacking & Continuous*)
(*                    Separator Film Dynamic Tension Levelling Machine                        *)
(* INDUSTRY DOMAIN  : Automotive & EV Battery Tech (Cell Stacking, Tension, & Quality Engine)*)
(* TECHNICAL SPECIFICATION MATRIX:                                                          *)
(*  - Dual-Arm Direct-Drive Linear Motor Pick-and-Place: 0.15s / sheet high-speed cycling,   *)
(*    anode copper foil (graphite/silicon) & cathode aluminum foil (NMC811/LFP) handling    *)
(*  - Continuous Zigzag Separator Web (9-16 um polyolefin/ceramic coated) dynamic dancer-roll*)
(*    compensating tension balancing (3.0 N to 6.5 N setpoint, +/- 0.15 N regulation band)  *)
(*  - Sub-Millimeter Vision Edge Alignment: Tri-axis CCD line-scan edge inspection (<5 um)  *)
(*  - Ultrasonic Multi-Point Tab Foil Spot Tacking: 20/40 kHz piezoceramic stack, sonotrode   *)
(*    closed-loop acoustic energy [J] and displacement [um] welding control                   *)
(*  - Confocal Laser Triangulation Height Profiling: real-time layer-by-layer stack height,   *)
(*    mechanical compaction press force [kN], and spring-back thickness verification        *)
(*  - Cyber-Physical Core: 8x8 State-Space (A,B,C,D) observer with Luenberger Gain Matrix L   *)
(*  - Model Predictive Control: Unrolled Receding Horizon (N=8) PGD with box & slew bounds   *)
(*  - High-Reliability TMR: 4x 2oo3 voting triads with 50ms discrepancy timers & degradation  *)
(*  - Machine State Machine: 17-State OMAC PackML with 16-Recipe Battery Product Matrix       *)
(*  - Alarm Management: ANSI/ISA-18.2 multi-tier alarms (HH, H, L, LL, deadband, debounce)  *)
(*  - Safety Architecture: ISO 13849-1 Category 4 / PL e dual-channel redundant interlocks   *)
(*  - Quality Analytics: Rolling 50-cell statistical SPC buffers computing Cp and Cpk indices *)
(* ========================================================================================= *)

VAR_INPUT
    (* --- System Control & Operator Interface Commands --- *)
    bPowerOn                            : BOOL;     (* Main Automation Control Power Bus Status [TRUE=Energized] *)
    bSafety_Circuit_Healthy             : BOOL;     (* ISO 13849-1 Cat 4 PL e Master Safety Bus Permissive [TRUE=Healthy] *)
    bCmd_Start                          : BOOL;     (* Operator HMI Cycle Automatic Production Start Pushbutton *)
    bCmd_Stop                           : BOOL;     (* Operator HMI Controlled Controlled Stop Pushbutton *)
    bCmd_Reset                          : BOOL;     (* Operator HMI Fault Reset / Alarm Acknowledge Pushbutton *)
    bCmd_Abort                          : BOOL;     (* Operator HMI Emergency Abort / Immediate Shutdown Pushbutton *)
    bCmd_Hold                           : BOOL;     (* Operator HMI Production Process Pause / Hold Command *)
    bCmd_Unhold                         : BOOL;     (* Operator HMI Production Process Resume / Unhold Command *)
    bCmd_Suspend                        : BOOL;     (* External Cell Line Upstream/Downstream Interlock Suspend Command *)
    bCmd_Unsuspend                      : BOOL;     (* External Cell Line Interlock Cleared / Unsuspend Command *)
    bCmd_ManualMode                     : BOOL;     (* Manual Machine Jogging & Maintenance Calibration Mode Enable *)
    bCmd_AutoMode                       : BOOL;     (* Automatic Continuous High-Speed Production Mode Enable *)
    iRecipeSelect                       : INT;      (* Active Battery Pouch Cell Product Recipe Selection Index [1..16] *)
    rSampleTime_s                       : REAL;     (* Fast PLC Synchronous Task Scan Interval [0.001..0.005 s] *)

    (* --- Recipe Target Setpoints & Physical Tolerances --- *)
    rTargetSeparatorTension_N           : REAL;     (* Target Separator Film Longitudinal Transport Tension [N] *)
    rTargetStackLayerCount              : REAL;     (* Target Total Number of Stacking Layers per Finished Cell [layers] *)
    rTargetStackThickness_mm            : REAL;     (* Target Finished Pouch Cell Stack Nominal Height / Thickness [mm] *)
    rTargetClampForce_kN                : REAL;     (* Layer Compaction Press Bar Mechanical Clamping Force [kN] *)
    rTargetTackEnergy_J                 : REAL;     (* Ultrasonic Tab Spot Tacking Acoustic Energy Setpoint [J] *)
    rTargetTackWeldTime_ms              : REAL;     (* Ultrasonic Tab Spot Tacking Maximum Weld Pulse Time [ms] *)
    rSeparatorRoll_NominalWidth_mm      : REAL;     (* Separator Continuous Polyolefin Web Nominal Roll Width [mm] *)
    rSeparatorRoll_WebSpeed_m_min       : REAL;     (* Separator Web Linear Transport Speed Setpoint [m/min] *)
    rSeparatorRoll_Diameter_mm          : REAL;     (* Current Unwind Separator Reel Measured Core Diameter [mm] *)

    (* --- Sensor Triad 1: 2oo3 Separator Web Tension Load Cells [N] --- *)
    rSeparatorTension_Raw_ChA_N         : REAL;     (* Separator Web Tension Measuring Roll Transducer Channel A [N] *)
    rSeparatorTension_Raw_ChB_N         : REAL;     (* Separator Web Tension Measuring Roll Transducer Channel B [N] *)
    rSeparatorTension_Raw_ChC_N         : REAL;     (* Separator Web Tension Measuring Roll Transducer Channel C [N] *)

    (* --- Sensor Triad 2: 2oo3 Dynamic Dancer Roll Linear Displacement LVDTs [mm] --- *)
    rDancerPos_Raw_ChA_mm               : REAL;     (* Dynamic Dancer Roll Linear Displacement Sensor Channel A [mm] *)
    rDancerPos_Raw_ChB_mm               : REAL;     (* Dynamic Dancer Roll Linear Displacement Sensor Channel B [mm] *)
    rDancerPos_Raw_ChC_mm               : REAL;     (* Dynamic Dancer Roll Linear Displacement Sensor Channel C [mm] *)

    (* --- Sensor Triad 3: 2oo3 Compaction Press Bar Force Load Cells [kN] --- *)
    rPressForce_Raw_ChA_kN              : REAL;     (* Stacking Press Bar Compaction Piezoelectric Load Cell Ch A [kN] *)
    rPressForce_Raw_ChB_kN              : REAL;     (* Stacking Press Bar Compaction Piezoelectric Load Cell Ch B [kN] *)
    rPressForce_Raw_ChC_kN              : REAL;     (* Stacking Press Bar Compaction Piezoelectric Load Cell Ch C [kN] *)

    (* --- Sensor Triad 4: 2oo3 Stack Thickness Confocal Laser Profilers [mm] --- *)
    rLaserStackHeight_Raw_ChA_mm        : REAL;     (* Multi-Point Confocal Optical Laser Height Profiler Ch A [mm] *)
    rLaserStackHeight_Raw_ChB_mm        : REAL;     (* Multi-Point Confocal Optical Laser Height Profiler Ch B [mm] *)
    rLaserStackHeight_Raw_ChC_mm        : REAL;     (* Multi-Point Confocal Optical Laser Height Profiler Ch C [mm] *)

    (* --- Sub-Millimeter Vision Inspection & Edge Alignment Transducers [um, mrad] --- *)
    rVision_AnodeOffset_X_um            : REAL;     (* CCD Line-Scan Vision Anode Sheet Lateral Edge Position Deviation [um] *)
    rVision_AnodeOffset_Y_um            : REAL;     (* CCD Line-Scan Vision Anode Sheet Longitudinal Feed Deviation [um] *)
    rVision_AnodeAngle_mrad             : REAL;     (* CCD Vision Anode Sheet In-Plane Theta Angular Skew [mrad] *)
    rVision_CathodeOffset_X_um          : REAL;     (* CCD Line-Scan Vision Cathode Sheet Lateral Edge Deviation [um] *)
    rVision_CathodeOffset_Y_um          : REAL;     (* CCD Line-Scan Vision Cathode Sheet Longitudinal Feed Deviation [um] *)
    rVision_CathodeAngle_mrad           : REAL;     (* CCD Vision Cathode Sheet In-Plane Theta Angular Skew [mrad] *)
    rVision_SeparatorWebOffset_um       : REAL;     (* Continuous Separator Film Edge Sensor Lateral Centerline Drift [um] *)
    bVision_InspectionValid             : BOOL;     (* Vision System Camera Strobe & Image Processing Data Valid Flag *)

    (* --- Ultrasonic Tab Spot Tacking Feedback Transducers [deg C, W, um, kHz] --- *)
    rUltrasonic_SonotrodeTemp_degC      : REAL;     (* Ultrasonic Sonotrode Horn Non-Contact IR Pyrometer Temp [deg C] *)
    rUltrasonic_AnvilTemp_degC          : REAL;     (* Ultrasonic Lower Stacking Anvil Base Embedded RTD Temp [deg C] *)
    rUltrasonic_ActualPower_W           : REAL;     (* Ultrasonic Generator Instantaneous Delivered Acoustic Power [W] *)
    rUltrasonic_ActualCollapse_um       : REAL;     (* Ultrasonic Sonotrode Penetration / Foil Tab Collapse Height [um] *)
    rUltrasonic_GeneratorFreq_kHz       : REAL;     (* Ultrasonic Piezoceramic Resonant Operating Frequency [kHz] *)

    (* --- Actuator & Motion Drive Diagnostics [deg C, m/s^2, mm] --- *)
    rMotorTemp_AnodeArm_degC            : REAL;     (* Left Linear Motor Direct-Drive Primary Stator Winding Temp [deg C] *)
    rMotorTemp_CathodeArm_degC          : REAL;     (* Right Linear Motor Direct-Drive Primary Stator Winding Temp [deg C] *)
    rMotorTemp_StackTable_degC          : REAL;     (* Reciprocating Z-Fold Table Direct-Drive Linear Motor Temp [deg C] *)
    rAnodeArm_ActualPos_mm              : REAL;     (* Left Anode Linear Arm Absolute Linear Optical Scale Position [mm] *)
    rCathodeArm_ActualPos_mm            : REAL;     (* Right Cathode Linear Arm Absolute Linear Optical Scale Pos [mm] *)
    rStackTable_ActualPos_mm            : REAL;     (* Reciprocating Z-Fold Stacking Table Linear Scale Position [mm] *)

    (* --- Pneumatics & Fluidics Feedback [bar, mbar] --- *)
    rPneumaticSupplyPressure_bar        : REAL;     (* Factory Dry Compressed Air Main Header Line Pressure [bar] *)
    rVacuumLevel_AnodeArm_mbar          : REAL;     (* Left Anode Vacuum Suction End-Effector Venturi Pressure [mbar] *)
    rVacuumLevel_CathodeArm_mbar        : REAL;     (* Right Cathode Vacuum Suction End-Effector Venturi Pressure [mbar] *)

    (* --- ISO 13849-1 Cat 4 PL e Safety Hardware Inputs --- *)
    bSafety_EStop_ChA                   : BOOL;     (* Dual-Channel Emergency Stop Pushbutton Circuit A Contact *)
    bSafety_EStop_ChB                   : BOOL;     (* Dual-Channel Emergency Stop Pushbutton Circuit B Contact *)
    bSafety_LightCurtain_OSSD1          : BOOL;     (* Front Optical Safety Light Curtain Active OSSD Channel 1 *)
    bSafety_LightCurtain_OSSD2          : BOOL;     (* Front Optical Safety Light Curtain Active OSSD Channel 2 *)
    bSafety_GuardDoor_ChA               : BOOL;     (* Interlocked Enclosure Access Maintenance Door Safety Switch Ch A *)
    bSafety_GuardDoor_ChB               : BOOL;     (* Interlocked Enclosure Access Maintenance Door Safety Switch Ch B *)
    bSafety_PneumaticDump_EDM           : BOOL;     (* Dual-Channel Safety Pneumatic Exhaust Dump Valve Spool Monitor EDM *)
    bSafety_ServoSTO_EDM                : BOOL;     (* Linear Motor Safe Torque Off (STO) Contactor Diagnostic EDM *)
    bSafety_UltrasonicCutoff_EDM        : BOOL;     (* Ultrasonic Generator Safety Power Isolation Relay Auxiliary EDM *)
END_VAR

VAR_OUTPUT
    (* --- Cell Operating Status & Ready Indications --- *)
    bStatus_Ready                       : BOOL;     (* Automated Z-Fold Stacking Machine In Ready State for Run Cycle *)
    bStatus_Running                     : BOOL;     (* Machine Active High-Speed Production Cycling In Progress *)
    bStatus_HoldActive                  : BOOL;     (* Machine In PackML HELD State (Awaiting Material / User Action) *)
    bStatus_Suspended                   : BOOL;     (* Machine In PackML SUSPENDED State (Line Interlock Active) *)
    bStatus_FaultActive                 : BOOL;     (* Critical Process Alarm Interlock Active — Machine Tripped *)
    bStatus_WarningActive               : BOOL;     (* Moderate Process Warning Active (Non-Tripping Degraded Mode) *)
    iStatus_PackML_State                : INT;      (* OMAC PackML Machine State Register Enumeration [0..17] *)
    iStatus_PackML_SubState             : INT;      (* Stacking Process Production Execution Sub-State Phase [0..8] *)

    (* --- Cyber-Physical Actuator Control Commands [Nm, bar, mm/s, %, mm] --- *)
    rCmd_UnwindMotorTorque_Nm           : REAL;     (* Continuous Separator Film Unwind Servo Motor Braking Torque [Nm] *)
    rCmd_DancerActuatorPress_bar        : REAL;     (* Dynamic Dancer Low-Friction Voice Coil / Cylinder Air Pressure [bar] *)
    rCmd_EPC_LateralVelocity_mm_s       : REAL;     (* Edge Position Controller (EPC) Steering Guide Traverse Speed [mm/s] *)
    rCmd_UltrasonicPower_pct            : REAL;     (* Ultrasonic Acoustic Generator Power Amplitude Modulation Trim [%] *)
    rCmd_PressBarPosition_mm            : REAL;     (* Stacking Press Bar Dynamic Compression Gap Target Setpoint [mm] *)
    rCmd_AnodeLinearMotorVel_mm_s       : REAL;     (* Left Anode Linear Motor Arm Dynamic Velocity Feedforward [mm/s] *)
    rCmd_CathodeLinearMotorVel_mm_s     : REAL;     (* Right Cathode Linear Motor Arm Dynamic Velocity Feedforward [mm/s] *)
    rCmd_StackTableVelocity_mm_s        : REAL;     (* Reciprocating Z-Fold Stacking Table Dynamic Traverse Speed [mm/s] *)

    (* --- Solenoid Actuators & Digital Triggers --- *)
    bCmd_AnodeSuction_Valve             : BOOL;     (* Left Anode Vacuum Suction Multi-Zone Solenoid Energize Command *)
    bCmd_AnodeBlowOff_Valve             : BOOL;     (* Left Anode Vacuum Break / Positive Air Pulse Solenoid Trigger *)
    bCmd_CathodeSuction_Valve           : BOOL;     (* Right Cathode Vacuum Suction Multi-Zone Solenoid Energize Command *)
    bCmd_CathodeBlowOff_Valve           : BOOL;     (* Right Cathode Vacuum Break / Positive Air Pulse Solenoid Trigger *)
    bCmd_UltrasonicTrigger              : BOOL;     (* Ultrasonic Generator Acoustic Weld Pulse Gate Trigger Output *)
    bCmd_CompactionPress_Clamp          : BOOL;     (* Compaction Press Bar Pneumatic Clamping Down-Stroke Solenoid *)
    bCmd_SeparatorCutter_Trigger        : BOOL;     (* Finished Cell Separator Guillotine Knife Cut Solenoid Trigger *)
    bCmd_MagazineEject_Advance          : BOOL;     (* Completed Cell Core Magazine Eject Transfer Cylinder Solenoid *)

    (* --- High-Reliability 2oo3 TMR Voted Process Variables --- *)
    rAct_VotedSeparatorTension_N        : REAL;     (* 2oo3 Voted Separator Film Longitudinal Transport Tension [N] *)
    rAct_VotedDancerPosition_mm         : REAL;     (* 2oo3 Voted Dynamic Dancer Roll Linear Displacement [mm] *)
    rAct_VotedPressForce_kN             : REAL;     (* 2oo3 Voted Compaction Press Clamping Bar Mechanical Force [kN] *)
    rAct_VotedStackHeight_mm            : REAL;     (* 2oo3 Voted Finished Battery Cell Stack Total Thickness [mm] *)

    (* --- Cyber-Physical Observer Estimated States --- *)
    rAct_EstimatedTension_N             : REAL;     (* Observer Model Estimated Separator Web Dynamic Tension [N] *)
    rAct_EstimatedDancerError_mm        : REAL;     (* Observer Model Estimated Dancer Roll Position Deviation [mm] *)
    rAct_EstimatedWebVelocity_m_min     : REAL;     (* Observer Model Estimated Separator Film Line Transport Speed [m/min] *)
    rAct_EstimatedTablePos_mm           : REAL;     (* Observer Model Estimated Stacking Table Reciprocating Position [mm] *)
    rAct_EstimatedAnodeEdge_um          : REAL;     (* Observer Model Estimated Anode Foil Lateral Edge Offset [um] *)
    rAct_EstimatedCathodeEdge_um        : REAL;     (* Observer Model Estimated Cathode Foil Lateral Edge Offset [um] *)
    rAct_EstimatedStackThickness_um     : REAL;     (* Observer Model Estimated Layer Compaction Height Deviation [um] *)
    rAct_EstimatedWeldTemp_degC         : REAL;     (* Observer Model Estimated Tab Ultrasonic Interface Temp [deg C] *)

    (* --- Production Counters & Quality Metrics --- *)
    rAct_CurrentLayerCount              : REAL;     (* Current Completed Foil Layers in Active Stacking Nest [layers] *)
    rAct_TotalCellsProduced             : REAL;     (* Total Verified Good Pouch Cell Stacks Produced in Batch [units] *)
    rAct_TotalCellsRejected             : REAL;     (* Total Defective Rejected Pouch Cells Diverted to Reject Bin [units] *)
    rAct_OverhangMargin_Anode_um        : REAL;     (* Measured Anode-to-Cathode Foil Overhang Safety Margin [um] *)
    rAct_OverhangMargin_Cathode_um      : REAL;     (* Measured Cathode-to-Separator Web Overhang Safety Margin [um] *)
    rAct_LastCycleTime_s                : REAL;     (* Measured Stacking Cycle Duration for Preceding Single Sheet [s] *)

    (* --- Rolling 50-Cell Statistical Process Control (SPC) Capability Indices --- *)
    rSPC_Cpk_Thickness                  : REAL;     (* Rolling 50-Cell Process Capability Index Cpk for Stack Thickness *)
    rSPC_Cpk_Overhang                   : REAL;     (* Rolling 50-Cell Process Capability Index Cpk for Anode Overhang *)
    rSPC_Cpk_Tension                    : REAL;     (* Rolling 50-Cell Process Capability Index Cpk for Web Tension Stability *)
    rSPC_Cpk_TackEnergy                 : REAL;     (* Rolling 50-Cell Process Capability Index Cpk for Ultrasonic Energy *)

    (* --- Safety System Actuation Permissives --- *)
    bCmd_SafetyPneumaticDump_Energize   : BOOL;     (* Dual-Channel Safety Pneumatic Exhaust Valve Permissive [TRUE=Energized] *)
    bCmd_ServoSTO_Permissive            : BOOL;     (* Linear Motor Safe Torque Off (STO) Safety Permissive [TRUE=Released] *)
    bCmd_UltrasonicSafetyCutoff_Release : BOOL;     (* Ultrasonic Generator Acoustic Power Safety Relay Permissive *)

    (* --- 32-Bit Bit-Packed Industrial Telemetry Registers --- *)
    dwStatus_MachineRegister            : DWORD;    (* Bit-Packed Overall Machine Operational Status Register *)
    dwStatus_SafetyRegister             : DWORD;    (* Bit-Packed ISO 13849-1 Cat 4 PL e Safety System Register *)
    dwStatus_AlarmRegister_Crit         : DWORD;    (* Bit-Packed ANSI/ISA-18.2 Critical Emergency Alarm Register *)
    dwStatus_AlarmRegister_Warn         : DWORD;    (* Bit-Packed ANSI/ISA-18.2 Warning & Advisory Alarm Register *)
    dwStatus_MPC_Diagnostics            : DWORD;    (* Bit-Packed Model Predictive Control Performance Diagnostics Register *)
END_VAR

VAR
    (* ========================================================================================= *)
    (* INTERNAL STATE VARIABLES — FIRST-PRINCIPLES CYBER-PHYSICAL SYSTEM MATRICES (8x8, 8x4, 4x8) *)
    (* ========================================================================================= *)
    (* Discrete State Space: x[k+1] = A * x[k] + B * u[k] + L * (y[k] - C * x[k] - D * u[k])   *)
    (* State Vector x[1..8]:                                                                     *)
    (*   x[1] : Separator Web Longitudinal Tension T_sep [N]                                     *)
    (*   x[2] : Dynamic Dancer Roll Position Error y_dancer [mm]                                *)
    (*   x[3] : Separator Film Web Line Velocity v_web [m/min]                                   *)
    (*   x[4] : Reciprocating Z-Fold Table Position Error p_table [mm]                           *)
    (*   x[5] : Anode Sheet Lateral Edge Alignment Offset delta_anode [um]                      *)
    (*   x[6] : Cathode Sheet Lateral Edge Alignment Offset delta_cathode [um]                  *)
    (*   x[7] : Cell Stack Layer Compaction Thickness Deviation Delta_h [um]                    *)
    (*   x[8] : Tab Ultrasonic Spot Tack Interface Temp T_weld [deg C]                           *)
    (* Control Input Vector u[1..4]:                                                             *)
    (*   u[1] : Separator Unwind Reel Servo Torque Trim M_unwind [Nm]                            *)
    (*   u[2] : Dynamic Dancer Voice Coil / Cylinder Pressure Trim P_dancer [bar]                *)
    (*   u[3] : Web Edge Guide (EPC) Steering Traverse Speed v_epc [mm/s]                       *)
    (*   u[4] : Ultrasonic Tab Tack Generator Power Amplitude Modulation Trim A_us [%]           *)
    (* Output Vector y[1..4]:                                                                    *)
    (*   y[1] : 2oo3 Voted Separator Web Tension T_voted [N]                                     *)
    (*   y[2] : 2oo3 Voted Dancer Roll Displacement y_voted [mm]                                 *)
    (*   y[3] : CCD Vision Measured Foil Overhang Edge Alignment Offset delta_voted [um]         *)
    (*   y[4] : 2oo3 Voted Finished Cell Stack Thickness h_voted [um]                            *)
    (* ========================================================================================= *)

    (* 8x8 Discrete State-Space System Dynamic Transition Matrix A *)
    rA_1_1 : REAL := 0.950000; (* Plant State Dynamic Coupling A[1,1] *)
    rA_1_2 : REAL := 0.082000; (* Plant State Dynamic Coupling A[1,2] *)
    rA_1_3 : REAL := -0.058000; (* Plant State Dynamic Coupling A[1,3] *)
    rA_1_4 : REAL := 0.001200; (* Plant State Dynamic Coupling A[1,4] *)
    rA_1_5 : REAL := 0.003600; (* Plant State Dynamic Coupling A[1,5] *)
    rA_1_6 : REAL := 0.000000; (* Plant State Dynamic Coupling A[1,6] *)
    rA_1_7 : REAL := 0.002400; (* Plant State Dynamic Coupling A[1,7] *)
    rA_1_8 : REAL := 0.004800; (* Plant State Dynamic Coupling A[1,8] *)
    rA_2_1 : REAL := -0.045000; (* Plant State Dynamic Coupling A[2,1] *)
    rA_2_2 : REAL := 0.935000; (* Plant State Dynamic Coupling A[2,2] *)
    rA_2_3 : REAL := 0.002400; (* Plant State Dynamic Coupling A[2,3] *)
    rA_2_4 : REAL := 0.034000; (* Plant State Dynamic Coupling A[2,4] *)
    rA_2_5 : REAL := 0.001200; (* Plant State Dynamic Coupling A[2,5] *)
    rA_2_6 : REAL := 0.003600; (* Plant State Dynamic Coupling A[2,6] *)
    rA_2_7 : REAL := 0.000000; (* Plant State Dynamic Coupling A[2,7] *)
    rA_2_8 : REAL := 0.002400; (* Plant State Dynamic Coupling A[2,8] *)
    rA_3_1 : REAL := 0.001200; (* Plant State Dynamic Coupling A[3,1] *)
    rA_3_2 : REAL := 0.003600; (* Plant State Dynamic Coupling A[3,2] *)
    rA_3_3 : REAL := 0.920000; (* Plant State Dynamic Coupling A[3,3] *)
    rA_3_4 : REAL := 0.002400; (* Plant State Dynamic Coupling A[3,4] *)
    rA_3_5 : REAL := 0.004800; (* Plant State Dynamic Coupling A[3,5] *)
    rA_3_6 : REAL := 0.001200; (* Plant State Dynamic Coupling A[3,6] *)
    rA_3_7 : REAL := 0.003600; (* Plant State Dynamic Coupling A[3,7] *)
    rA_3_8 : REAL := 0.000000; (* Plant State Dynamic Coupling A[3,8] *)
    rA_4_1 : REAL := 0.004800; (* Plant State Dynamic Coupling A[4,1] *)
    rA_4_2 : REAL := 0.001200; (* Plant State Dynamic Coupling A[4,2] *)
    rA_4_3 : REAL := 0.003600; (* Plant State Dynamic Coupling A[4,3] *)
    rA_4_4 : REAL := 0.905000; (* Plant State Dynamic Coupling A[4,4] *)
    rA_4_5 : REAL := 0.002400; (* Plant State Dynamic Coupling A[4,5] *)
    rA_4_6 : REAL := 0.004800; (* Plant State Dynamic Coupling A[4,6] *)
    rA_4_7 : REAL := 0.001200; (* Plant State Dynamic Coupling A[4,7] *)
    rA_4_8 : REAL := 0.003600; (* Plant State Dynamic Coupling A[4,8] *)
    rA_5_1 : REAL := 0.002400; (* Plant State Dynamic Coupling A[5,1] *)
    rA_5_2 : REAL := 0.004800; (* Plant State Dynamic Coupling A[5,2] *)
    rA_5_3 : REAL := 0.021000; (* Plant State Dynamic Coupling A[5,3] *)
    rA_5_4 : REAL := 0.003600; (* Plant State Dynamic Coupling A[5,4] *)
    rA_5_5 : REAL := 0.890000; (* Plant State Dynamic Coupling A[5,5] *)
    rA_5_6 : REAL := 0.002400; (* Plant State Dynamic Coupling A[5,6] *)
    rA_5_7 : REAL := 0.004800; (* Plant State Dynamic Coupling A[5,7] *)
    rA_5_8 : REAL := 0.001200; (* Plant State Dynamic Coupling A[5,8] *)
    rA_6_1 : REAL := 0.000000; (* Plant State Dynamic Coupling A[6,1] *)
    rA_6_2 : REAL := 0.002400; (* Plant State Dynamic Coupling A[6,2] *)
    rA_6_3 : REAL := 0.019000; (* Plant State Dynamic Coupling A[6,3] *)
    rA_6_4 : REAL := 0.001200; (* Plant State Dynamic Coupling A[6,4] *)
    rA_6_5 : REAL := 0.003600; (* Plant State Dynamic Coupling A[6,5] *)
    rA_6_6 : REAL := 0.875000; (* Plant State Dynamic Coupling A[6,6] *)
    rA_6_7 : REAL := 0.002400; (* Plant State Dynamic Coupling A[6,7] *)
    rA_6_8 : REAL := 0.004800; (* Plant State Dynamic Coupling A[6,8] *)
    rA_7_1 : REAL := 0.003600; (* Plant State Dynamic Coupling A[7,1] *)
    rA_7_2 : REAL := 0.000000; (* Plant State Dynamic Coupling A[7,2] *)
    rA_7_3 : REAL := 0.002400; (* Plant State Dynamic Coupling A[7,3] *)
    rA_7_4 : REAL := 0.012000; (* Plant State Dynamic Coupling A[7,4] *)
    rA_7_5 : REAL := 0.001200; (* Plant State Dynamic Coupling A[7,5] *)
    rA_7_6 : REAL := 0.003600; (* Plant State Dynamic Coupling A[7,6] *)
    rA_7_7 : REAL := 0.860000; (* Plant State Dynamic Coupling A[7,7] *)
    rA_7_8 : REAL := 0.002400; (* Plant State Dynamic Coupling A[7,8] *)
    rA_8_1 : REAL := 0.001200; (* Plant State Dynamic Coupling A[8,1] *)
    rA_8_2 : REAL := 0.003600; (* Plant State Dynamic Coupling A[8,2] *)
    rA_8_3 : REAL := 0.000000; (* Plant State Dynamic Coupling A[8,3] *)
    rA_8_4 : REAL := 0.002400; (* Plant State Dynamic Coupling A[8,4] *)
    rA_8_5 : REAL := 0.004800; (* Plant State Dynamic Coupling A[8,5] *)
    rA_8_6 : REAL := 0.001200; (* Plant State Dynamic Coupling A[8,6] *)
    rA_8_7 : REAL := 0.027000; (* Plant State Dynamic Coupling A[8,7] *)
    rA_8_8 : REAL := 0.845000; (* Plant State Dynamic Coupling A[8,8] *)

    (* 8x4 Discrete State-Space Control Input Actuation Matrix B *)
    rB_1_1 : REAL := -0.342000; (* Actuator Coupling Matrix B[1,1] *)
    rB_1_2 : REAL := 0.178000; (* Actuator Coupling Matrix B[1,2] *)
    rB_1_3 : REAL := 0.001500; (* Actuator Coupling Matrix B[1,3] *)
    rB_1_4 : REAL := 0.001000; (* Actuator Coupling Matrix B[1,4] *)
    rB_2_1 : REAL := 0.001500; (* Actuator Coupling Matrix B[2,1] *)
    rB_2_2 : REAL := 0.485000; (* Actuator Coupling Matrix B[2,2] *)
    rB_2_3 : REAL := 0.000500; (* Actuator Coupling Matrix B[2,3] *)
    rB_2_4 : REAL := 0.000000; (* Actuator Coupling Matrix B[2,4] *)
    rB_3_1 : REAL := 0.092000; (* Actuator Coupling Matrix B[3,1] *)
    rB_3_2 : REAL := 0.000000; (* Actuator Coupling Matrix B[3,2] *)
    rB_3_3 : REAL := 0.001500; (* Actuator Coupling Matrix B[3,3] *)
    rB_3_4 : REAL := 0.001000; (* Actuator Coupling Matrix B[3,4] *)
    rB_4_1 : REAL := 0.001500; (* Actuator Coupling Matrix B[4,1] *)
    rB_4_2 : REAL := 0.001000; (* Actuator Coupling Matrix B[4,2] *)
    rB_4_3 : REAL := 0.000500; (* Actuator Coupling Matrix B[4,3] *)
    rB_4_4 : REAL := 0.000000; (* Actuator Coupling Matrix B[4,4] *)
    rB_5_1 : REAL := 0.000500; (* Actuator Coupling Matrix B[5,1] *)
    rB_5_2 : REAL := 0.000000; (* Actuator Coupling Matrix B[5,2] *)
    rB_5_3 : REAL := 0.620000; (* Actuator Coupling Matrix B[5,3] *)
    rB_5_4 : REAL := 0.001000; (* Actuator Coupling Matrix B[5,4] *)
    rB_6_1 : REAL := 0.001500; (* Actuator Coupling Matrix B[6,1] *)
    rB_6_2 : REAL := 0.001000; (* Actuator Coupling Matrix B[6,2] *)
    rB_6_3 : REAL := 0.585000; (* Actuator Coupling Matrix B[6,3] *)
    rB_6_4 : REAL := 0.000000; (* Actuator Coupling Matrix B[6,4] *)
    rB_7_1 : REAL := 0.000500; (* Actuator Coupling Matrix B[7,1] *)
    rB_7_2 : REAL := 0.035000; (* Actuator Coupling Matrix B[7,2] *)
    rB_7_3 : REAL := 0.001500; (* Actuator Coupling Matrix B[7,3] *)
    rB_7_4 : REAL := 0.001000; (* Actuator Coupling Matrix B[7,4] *)
    rB_8_1 : REAL := 0.001500; (* Actuator Coupling Matrix B[8,1] *)
    rB_8_2 : REAL := 0.001000; (* Actuator Coupling Matrix B[8,2] *)
    rB_8_3 : REAL := 0.000500; (* Actuator Coupling Matrix B[8,3] *)
    rB_8_4 : REAL := 1.250000; (* Actuator Coupling Matrix B[8,4] *)

    (* 4x8 Discrete State-Space Measurement Mapping Matrix C *)
    rC_1_1 : REAL := 1.000000; (* Measurement Coupling Matrix C[1,1] *)
    rC_1_2 : REAL := 0.000000; (* Measurement Coupling Matrix C[1,2] *)
    rC_1_3 : REAL := 0.000000; (* Measurement Coupling Matrix C[1,3] *)
    rC_1_4 : REAL := 0.000000; (* Measurement Coupling Matrix C[1,4] *)
    rC_1_5 : REAL := 0.000000; (* Measurement Coupling Matrix C[1,5] *)
    rC_1_6 : REAL := 0.000000; (* Measurement Coupling Matrix C[1,6] *)
    rC_1_7 : REAL := 0.000000; (* Measurement Coupling Matrix C[1,7] *)
    rC_1_8 : REAL := 0.000000; (* Measurement Coupling Matrix C[1,8] *)
    rC_2_1 : REAL := 0.000000; (* Measurement Coupling Matrix C[2,1] *)
    rC_2_2 : REAL := 1.000000; (* Measurement Coupling Matrix C[2,2] *)
    rC_2_3 : REAL := 0.000000; (* Measurement Coupling Matrix C[2,3] *)
    rC_2_4 : REAL := 0.000000; (* Measurement Coupling Matrix C[2,4] *)
    rC_2_5 : REAL := 0.000000; (* Measurement Coupling Matrix C[2,5] *)
    rC_2_6 : REAL := 0.000000; (* Measurement Coupling Matrix C[2,6] *)
    rC_2_7 : REAL := 0.000000; (* Measurement Coupling Matrix C[2,7] *)
    rC_2_8 : REAL := 0.000000; (* Measurement Coupling Matrix C[2,8] *)
    rC_3_1 : REAL := 0.000000; (* Measurement Coupling Matrix C[3,1] *)
    rC_3_2 : REAL := 0.000000; (* Measurement Coupling Matrix C[3,2] *)
    rC_3_3 : REAL := 0.000000; (* Measurement Coupling Matrix C[3,3] *)
    rC_3_4 : REAL := 0.000000; (* Measurement Coupling Matrix C[3,4] *)
    rC_3_5 : REAL := 0.500000; (* Measurement Coupling Matrix C[3,5] *)
    rC_3_6 : REAL := 0.500000; (* Measurement Coupling Matrix C[3,6] *)
    rC_3_7 : REAL := 0.000000; (* Measurement Coupling Matrix C[3,7] *)
    rC_3_8 : REAL := 0.000000; (* Measurement Coupling Matrix C[3,8] *)
    rC_4_1 : REAL := 0.000000; (* Measurement Coupling Matrix C[4,1] *)
    rC_4_2 : REAL := 0.000000; (* Measurement Coupling Matrix C[4,2] *)
    rC_4_3 : REAL := 0.000000; (* Measurement Coupling Matrix C[4,3] *)
    rC_4_4 : REAL := 0.000000; (* Measurement Coupling Matrix C[4,4] *)
    rC_4_5 : REAL := 0.000000; (* Measurement Coupling Matrix C[4,5] *)
    rC_4_6 : REAL := 0.000000; (* Measurement Coupling Matrix C[4,6] *)
    rC_4_7 : REAL := 1.000000; (* Measurement Coupling Matrix C[4,7] *)
    rC_4_8 : REAL := 0.000000; (* Measurement Coupling Matrix C[4,8] *)

    (* 4x4 Discrete State-Space Direct Feedthrough Matrix D *)
    rD_1_1 : REAL := 0.000000; (* Feedthrough Matrix D[1,1] *)
    rD_1_2 : REAL := 0.000000; (* Feedthrough Matrix D[1,2] *)
    rD_1_3 : REAL := 0.000000; (* Feedthrough Matrix D[1,3] *)
    rD_1_4 : REAL := 0.000000; (* Feedthrough Matrix D[1,4] *)
    rD_2_1 : REAL := 0.000000; (* Feedthrough Matrix D[2,1] *)
    rD_2_2 : REAL := 0.000000; (* Feedthrough Matrix D[2,2] *)
    rD_2_3 : REAL := 0.000000; (* Feedthrough Matrix D[2,3] *)
    rD_2_4 : REAL := 0.000000; (* Feedthrough Matrix D[2,4] *)
    rD_3_1 : REAL := 0.000000; (* Feedthrough Matrix D[3,1] *)
    rD_3_2 : REAL := 0.000000; (* Feedthrough Matrix D[3,2] *)
    rD_3_3 : REAL := 0.000000; (* Feedthrough Matrix D[3,3] *)
    rD_3_4 : REAL := 0.000000; (* Feedthrough Matrix D[3,4] *)
    rD_4_1 : REAL := 0.000000; (* Feedthrough Matrix D[4,1] *)
    rD_4_2 : REAL := 0.000000; (* Feedthrough Matrix D[4,2] *)
    rD_4_3 : REAL := 0.000000; (* Feedthrough Matrix D[4,3] *)
    rD_4_4 : REAL := 0.000000; (* Feedthrough Matrix D[4,4] *)

    (* 8x4 Cyber-Physical Luenberger Observer Pole-Placement Gain Matrix L *)
    rL_1_1 : REAL := 0.285000; (* Observer Gain L[1,1] *)
    rL_1_2 : REAL := 0.000000; (* Observer Gain L[1,2] *)
    rL_1_3 : REAL := 0.003000; (* Observer Gain L[1,3] *)
    rL_1_4 : REAL := 0.001500; (* Observer Gain L[1,4] *)
    rL_2_1 : REAL := 0.000000; (* Observer Gain L[2,1] *)
    rL_2_2 : REAL := 0.312000; (* Observer Gain L[2,2] *)
    rL_2_3 : REAL := 0.001500; (* Observer Gain L[2,3] *)
    rL_2_4 : REAL := 0.000000; (* Observer Gain L[2,4] *)
    rL_3_1 : REAL := 0.045000; (* Observer Gain L[3,1] *)
    rL_3_2 : REAL := 0.001500; (* Observer Gain L[3,2] *)
    rL_3_3 : REAL := 0.000000; (* Observer Gain L[3,3] *)
    rL_3_4 : REAL := 0.003000; (* Observer Gain L[3,4] *)
    rL_4_1 : REAL := 0.001500; (* Observer Gain L[4,1] *)
    rL_4_2 : REAL := 0.038000; (* Observer Gain L[4,2] *)
    rL_4_3 : REAL := 0.003000; (* Observer Gain L[4,3] *)
    rL_4_4 : REAL := 0.001500; (* Observer Gain L[4,4] *)
    rL_5_1 : REAL := 0.000000; (* Observer Gain L[5,1] *)
    rL_5_2 : REAL := 0.003000; (* Observer Gain L[5,2] *)
    rL_5_3 : REAL := 0.295000; (* Observer Gain L[5,3] *)
    rL_5_4 : REAL := 0.000000; (* Observer Gain L[5,4] *)
    rL_6_1 : REAL := 0.003000; (* Observer Gain L[6,1] *)
    rL_6_2 : REAL := 0.001500; (* Observer Gain L[6,2] *)
    rL_6_3 : REAL := 0.280000; (* Observer Gain L[6,3] *)
    rL_6_4 : REAL := 0.003000; (* Observer Gain L[6,4] *)
    rL_7_1 : REAL := 0.001500; (* Observer Gain L[7,1] *)
    rL_7_2 : REAL := 0.000000; (* Observer Gain L[7,2] *)
    rL_7_3 : REAL := 0.003000; (* Observer Gain L[7,3] *)
    rL_7_4 : REAL := 0.340000; (* Observer Gain L[7,4] *)
    rL_8_1 : REAL := 0.000000; (* Observer Gain L[8,1] *)
    rL_8_2 : REAL := 0.003000; (* Observer Gain L[8,2] *)
    rL_8_3 : REAL := 0.001500; (* Observer Gain L[8,3] *)
    rL_8_4 : REAL := 0.065000; (* Observer Gain L[8,4] *)

    (* Cyber-Physical Observer State Estimation Registers *)
    rX_State_1                        : REAL := 0.0;     (* Plant Internal State Register x[1] *)
    rX_Hat_1                          : REAL := 0.0;     (* Observer Estimated State Register x_hat[1] *)
    rX_Hat_Prior_1                    : REAL := 0.0;     (* Prior Time Step Estimated State Register x_hat_prior[1] *)
    rX_State_2                        : REAL := 0.0;     (* Plant Internal State Register x[2] *)
    rX_Hat_2                          : REAL := 0.0;     (* Observer Estimated State Register x_hat[2] *)
    rX_Hat_Prior_2                    : REAL := 0.0;     (* Prior Time Step Estimated State Register x_hat_prior[2] *)
    rX_State_3                        : REAL := 0.0;     (* Plant Internal State Register x[3] *)
    rX_Hat_3                          : REAL := 0.0;     (* Observer Estimated State Register x_hat[3] *)
    rX_Hat_Prior_3                    : REAL := 0.0;     (* Prior Time Step Estimated State Register x_hat_prior[3] *)
    rX_State_4                        : REAL := 0.0;     (* Plant Internal State Register x[4] *)
    rX_Hat_4                          : REAL := 0.0;     (* Observer Estimated State Register x_hat[4] *)
    rX_Hat_Prior_4                    : REAL := 0.0;     (* Prior Time Step Estimated State Register x_hat_prior[4] *)
    rX_State_5                        : REAL := 0.0;     (* Plant Internal State Register x[5] *)
    rX_Hat_5                          : REAL := 0.0;     (* Observer Estimated State Register x_hat[5] *)
    rX_Hat_Prior_5                    : REAL := 0.0;     (* Prior Time Step Estimated State Register x_hat_prior[5] *)
    rX_State_6                        : REAL := 0.0;     (* Plant Internal State Register x[6] *)
    rX_Hat_6                          : REAL := 0.0;     (* Observer Estimated State Register x_hat[6] *)
    rX_Hat_Prior_6                    : REAL := 0.0;     (* Prior Time Step Estimated State Register x_hat_prior[6] *)
    rX_State_7                        : REAL := 0.0;     (* Plant Internal State Register x[7] *)
    rX_Hat_7                          : REAL := 0.0;     (* Observer Estimated State Register x_hat[7] *)
    rX_Hat_Prior_7                    : REAL := 0.0;     (* Prior Time Step Estimated State Register x_hat_prior[7] *)
    rX_State_8                        : REAL := 0.0;     (* Plant Internal State Register x[8] *)
    rX_Hat_8                          : REAL := 0.0;     (* Observer Estimated State Register x_hat[8] *)
    rX_Hat_Prior_8                    : REAL := 0.0;     (* Prior Time Step Estimated State Register x_hat_prior[8] *)
    rY_Est_1                          : REAL := 0.0;     (* Observer Model Synthesized Output y_hat[1] *)
    rY_Err_1                          : REAL := 0.0;     (* Innovation Residual Error y[1] - y_hat[1] *)
    rU_Prev_1                         : REAL := 0.0;     (* Prior Cycle Actuator Command Register u_prev[1] *)
    rY_Est_2                          : REAL := 0.0;     (* Observer Model Synthesized Output y_hat[2] *)
    rY_Err_2                          : REAL := 0.0;     (* Innovation Residual Error y[2] - y_hat[2] *)
    rU_Prev_2                         : REAL := 0.0;     (* Prior Cycle Actuator Command Register u_prev[2] *)
    rY_Est_3                          : REAL := 0.0;     (* Observer Model Synthesized Output y_hat[3] *)
    rY_Err_3                          : REAL := 0.0;     (* Innovation Residual Error y[3] - y_hat[3] *)
    rU_Prev_3                         : REAL := 0.0;     (* Prior Cycle Actuator Command Register u_prev[3] *)
    rY_Est_4                          : REAL := 0.0;     (* Observer Model Synthesized Output y_hat[4] *)
    rY_Err_4                          : REAL := 0.0;     (* Innovation Residual Error y[4] - y_hat[4] *)
    rU_Prev_4                         : REAL := 0.0;     (* Prior Cycle Actuator Command Register u_prev[4] *)

    (* ========================================================================================= *)
    (* MODEL PREDICTIVE CONTROL (MPC) RECEDING-HORIZON INTERNAL REGISTERS (N=8, nx=8, nu=4)     *)
    (* ========================================================================================= *)
    (* Dynamic State Reference Targets x_ref[1..8] *)
    rMPC_Ref_1                        : REAL := 0.0;     (* Trajectory Target Reference Setpoint x_ref[1] *)
    rMPC_Ref_2                        : REAL := 0.0;     (* Trajectory Target Reference Setpoint x_ref[2] *)
    rMPC_Ref_3                        : REAL := 0.0;     (* Trajectory Target Reference Setpoint x_ref[3] *)
    rMPC_Ref_4                        : REAL := 0.0;     (* Trajectory Target Reference Setpoint x_ref[4] *)
    rMPC_Ref_5                        : REAL := 0.0;     (* Trajectory Target Reference Setpoint x_ref[5] *)
    rMPC_Ref_6                        : REAL := 0.0;     (* Trajectory Target Reference Setpoint x_ref[6] *)
    rMPC_Ref_7                        : REAL := 0.0;     (* Trajectory Target Reference Setpoint x_ref[7] *)
    rMPC_Ref_8                        : REAL := 0.0;     (* Trajectory Target Reference Setpoint x_ref[8] *)

    (* Horizon Prediction State Rollout Registers x_pred[h, 1..8] across h=1..8 *)
    rMPC_X_1_1                      : REAL := 0.0;     (* Predicted State x_pred[h=1, i=1] *)
    rMPC_E_1_1                      : REAL := 0.0;     (* Predicted State Error e[h=1, i=1] *)
    rMPC_X_1_2                      : REAL := 0.0;     (* Predicted State x_pred[h=1, i=2] *)
    rMPC_E_1_2                      : REAL := 0.0;     (* Predicted State Error e[h=1, i=2] *)
    rMPC_X_1_3                      : REAL := 0.0;     (* Predicted State x_pred[h=1, i=3] *)
    rMPC_E_1_3                      : REAL := 0.0;     (* Predicted State Error e[h=1, i=3] *)
    rMPC_X_1_4                      : REAL := 0.0;     (* Predicted State x_pred[h=1, i=4] *)
    rMPC_E_1_4                      : REAL := 0.0;     (* Predicted State Error e[h=1, i=4] *)
    rMPC_X_1_5                      : REAL := 0.0;     (* Predicted State x_pred[h=1, i=5] *)
    rMPC_E_1_5                      : REAL := 0.0;     (* Predicted State Error e[h=1, i=5] *)
    rMPC_X_1_6                      : REAL := 0.0;     (* Predicted State x_pred[h=1, i=6] *)
    rMPC_E_1_6                      : REAL := 0.0;     (* Predicted State Error e[h=1, i=6] *)
    rMPC_X_1_7                      : REAL := 0.0;     (* Predicted State x_pred[h=1, i=7] *)
    rMPC_E_1_7                      : REAL := 0.0;     (* Predicted State Error e[h=1, i=7] *)
    rMPC_X_1_8                      : REAL := 0.0;     (* Predicted State x_pred[h=1, i=8] *)
    rMPC_E_1_8                      : REAL := 0.0;     (* Predicted State Error e[h=1, i=8] *)
    rMPC_X_2_1                      : REAL := 0.0;     (* Predicted State x_pred[h=2, i=1] *)
    rMPC_E_2_1                      : REAL := 0.0;     (* Predicted State Error e[h=2, i=1] *)
    rMPC_X_2_2                      : REAL := 0.0;     (* Predicted State x_pred[h=2, i=2] *)
    rMPC_E_2_2                      : REAL := 0.0;     (* Predicted State Error e[h=2, i=2] *)
    rMPC_X_2_3                      : REAL := 0.0;     (* Predicted State x_pred[h=2, i=3] *)
    rMPC_E_2_3                      : REAL := 0.0;     (* Predicted State Error e[h=2, i=3] *)
    rMPC_X_2_4                      : REAL := 0.0;     (* Predicted State x_pred[h=2, i=4] *)
    rMPC_E_2_4                      : REAL := 0.0;     (* Predicted State Error e[h=2, i=4] *)
    rMPC_X_2_5                      : REAL := 0.0;     (* Predicted State x_pred[h=2, i=5] *)
    rMPC_E_2_5                      : REAL := 0.0;     (* Predicted State Error e[h=2, i=5] *)
    rMPC_X_2_6                      : REAL := 0.0;     (* Predicted State x_pred[h=2, i=6] *)
    rMPC_E_2_6                      : REAL := 0.0;     (* Predicted State Error e[h=2, i=6] *)
    rMPC_X_2_7                      : REAL := 0.0;     (* Predicted State x_pred[h=2, i=7] *)
    rMPC_E_2_7                      : REAL := 0.0;     (* Predicted State Error e[h=2, i=7] *)
    rMPC_X_2_8                      : REAL := 0.0;     (* Predicted State x_pred[h=2, i=8] *)
    rMPC_E_2_8                      : REAL := 0.0;     (* Predicted State Error e[h=2, i=8] *)
    rMPC_X_3_1                      : REAL := 0.0;     (* Predicted State x_pred[h=3, i=1] *)
    rMPC_E_3_1                      : REAL := 0.0;     (* Predicted State Error e[h=3, i=1] *)
    rMPC_X_3_2                      : REAL := 0.0;     (* Predicted State x_pred[h=3, i=2] *)
    rMPC_E_3_2                      : REAL := 0.0;     (* Predicted State Error e[h=3, i=2] *)
    rMPC_X_3_3                      : REAL := 0.0;     (* Predicted State x_pred[h=3, i=3] *)
    rMPC_E_3_3                      : REAL := 0.0;     (* Predicted State Error e[h=3, i=3] *)
    rMPC_X_3_4                      : REAL := 0.0;     (* Predicted State x_pred[h=3, i=4] *)
    rMPC_E_3_4                      : REAL := 0.0;     (* Predicted State Error e[h=3, i=4] *)
    rMPC_X_3_5                      : REAL := 0.0;     (* Predicted State x_pred[h=3, i=5] *)
    rMPC_E_3_5                      : REAL := 0.0;     (* Predicted State Error e[h=3, i=5] *)
    rMPC_X_3_6                      : REAL := 0.0;     (* Predicted State x_pred[h=3, i=6] *)
    rMPC_E_3_6                      : REAL := 0.0;     (* Predicted State Error e[h=3, i=6] *)
    rMPC_X_3_7                      : REAL := 0.0;     (* Predicted State x_pred[h=3, i=7] *)
    rMPC_E_3_7                      : REAL := 0.0;     (* Predicted State Error e[h=3, i=7] *)
    rMPC_X_3_8                      : REAL := 0.0;     (* Predicted State x_pred[h=3, i=8] *)
    rMPC_E_3_8                      : REAL := 0.0;     (* Predicted State Error e[h=3, i=8] *)
    rMPC_X_4_1                      : REAL := 0.0;     (* Predicted State x_pred[h=4, i=1] *)
    rMPC_E_4_1                      : REAL := 0.0;     (* Predicted State Error e[h=4, i=1] *)
    rMPC_X_4_2                      : REAL := 0.0;     (* Predicted State x_pred[h=4, i=2] *)
    rMPC_E_4_2                      : REAL := 0.0;     (* Predicted State Error e[h=4, i=2] *)
    rMPC_X_4_3                      : REAL := 0.0;     (* Predicted State x_pred[h=4, i=3] *)
    rMPC_E_4_3                      : REAL := 0.0;     (* Predicted State Error e[h=4, i=3] *)
    rMPC_X_4_4                      : REAL := 0.0;     (* Predicted State x_pred[h=4, i=4] *)
    rMPC_E_4_4                      : REAL := 0.0;     (* Predicted State Error e[h=4, i=4] *)
    rMPC_X_4_5                      : REAL := 0.0;     (* Predicted State x_pred[h=4, i=5] *)
    rMPC_E_4_5                      : REAL := 0.0;     (* Predicted State Error e[h=4, i=5] *)
    rMPC_X_4_6                      : REAL := 0.0;     (* Predicted State x_pred[h=4, i=6] *)
    rMPC_E_4_6                      : REAL := 0.0;     (* Predicted State Error e[h=4, i=6] *)
    rMPC_X_4_7                      : REAL := 0.0;     (* Predicted State x_pred[h=4, i=7] *)
    rMPC_E_4_7                      : REAL := 0.0;     (* Predicted State Error e[h=4, i=7] *)
    rMPC_X_4_8                      : REAL := 0.0;     (* Predicted State x_pred[h=4, i=8] *)
    rMPC_E_4_8                      : REAL := 0.0;     (* Predicted State Error e[h=4, i=8] *)
    rMPC_X_5_1                      : REAL := 0.0;     (* Predicted State x_pred[h=5, i=1] *)
    rMPC_E_5_1                      : REAL := 0.0;     (* Predicted State Error e[h=5, i=1] *)
    rMPC_X_5_2                      : REAL := 0.0;     (* Predicted State x_pred[h=5, i=2] *)
    rMPC_E_5_2                      : REAL := 0.0;     (* Predicted State Error e[h=5, i=2] *)
    rMPC_X_5_3                      : REAL := 0.0;     (* Predicted State x_pred[h=5, i=3] *)
    rMPC_E_5_3                      : REAL := 0.0;     (* Predicted State Error e[h=5, i=3] *)
    rMPC_X_5_4                      : REAL := 0.0;     (* Predicted State x_pred[h=5, i=4] *)
    rMPC_E_5_4                      : REAL := 0.0;     (* Predicted State Error e[h=5, i=4] *)
    rMPC_X_5_5                      : REAL := 0.0;     (* Predicted State x_pred[h=5, i=5] *)
    rMPC_E_5_5                      : REAL := 0.0;     (* Predicted State Error e[h=5, i=5] *)
    rMPC_X_5_6                      : REAL := 0.0;     (* Predicted State x_pred[h=5, i=6] *)
    rMPC_E_5_6                      : REAL := 0.0;     (* Predicted State Error e[h=5, i=6] *)
    rMPC_X_5_7                      : REAL := 0.0;     (* Predicted State x_pred[h=5, i=7] *)
    rMPC_E_5_7                      : REAL := 0.0;     (* Predicted State Error e[h=5, i=7] *)
    rMPC_X_5_8                      : REAL := 0.0;     (* Predicted State x_pred[h=5, i=8] *)
    rMPC_E_5_8                      : REAL := 0.0;     (* Predicted State Error e[h=5, i=8] *)
    rMPC_X_6_1                      : REAL := 0.0;     (* Predicted State x_pred[h=6, i=1] *)
    rMPC_E_6_1                      : REAL := 0.0;     (* Predicted State Error e[h=6, i=1] *)
    rMPC_X_6_2                      : REAL := 0.0;     (* Predicted State x_pred[h=6, i=2] *)
    rMPC_E_6_2                      : REAL := 0.0;     (* Predicted State Error e[h=6, i=2] *)
    rMPC_X_6_3                      : REAL := 0.0;     (* Predicted State x_pred[h=6, i=3] *)
    rMPC_E_6_3                      : REAL := 0.0;     (* Predicted State Error e[h=6, i=3] *)
    rMPC_X_6_4                      : REAL := 0.0;     (* Predicted State x_pred[h=6, i=4] *)
    rMPC_E_6_4                      : REAL := 0.0;     (* Predicted State Error e[h=6, i=4] *)
    rMPC_X_6_5                      : REAL := 0.0;     (* Predicted State x_pred[h=6, i=5] *)
    rMPC_E_6_5                      : REAL := 0.0;     (* Predicted State Error e[h=6, i=5] *)
    rMPC_X_6_6                      : REAL := 0.0;     (* Predicted State x_pred[h=6, i=6] *)
    rMPC_E_6_6                      : REAL := 0.0;     (* Predicted State Error e[h=6, i=6] *)
    rMPC_X_6_7                      : REAL := 0.0;     (* Predicted State x_pred[h=6, i=7] *)
    rMPC_E_6_7                      : REAL := 0.0;     (* Predicted State Error e[h=6, i=7] *)
    rMPC_X_6_8                      : REAL := 0.0;     (* Predicted State x_pred[h=6, i=8] *)
    rMPC_E_6_8                      : REAL := 0.0;     (* Predicted State Error e[h=6, i=8] *)
    rMPC_X_7_1                      : REAL := 0.0;     (* Predicted State x_pred[h=7, i=1] *)
    rMPC_E_7_1                      : REAL := 0.0;     (* Predicted State Error e[h=7, i=1] *)
    rMPC_X_7_2                      : REAL := 0.0;     (* Predicted State x_pred[h=7, i=2] *)
    rMPC_E_7_2                      : REAL := 0.0;     (* Predicted State Error e[h=7, i=2] *)
    rMPC_X_7_3                      : REAL := 0.0;     (* Predicted State x_pred[h=7, i=3] *)
    rMPC_E_7_3                      : REAL := 0.0;     (* Predicted State Error e[h=7, i=3] *)
    rMPC_X_7_4                      : REAL := 0.0;     (* Predicted State x_pred[h=7, i=4] *)
    rMPC_E_7_4                      : REAL := 0.0;     (* Predicted State Error e[h=7, i=4] *)
    rMPC_X_7_5                      : REAL := 0.0;     (* Predicted State x_pred[h=7, i=5] *)
    rMPC_E_7_5                      : REAL := 0.0;     (* Predicted State Error e[h=7, i=5] *)
    rMPC_X_7_6                      : REAL := 0.0;     (* Predicted State x_pred[h=7, i=6] *)
    rMPC_E_7_6                      : REAL := 0.0;     (* Predicted State Error e[h=7, i=6] *)
    rMPC_X_7_7                      : REAL := 0.0;     (* Predicted State x_pred[h=7, i=7] *)
    rMPC_E_7_7                      : REAL := 0.0;     (* Predicted State Error e[h=7, i=7] *)
    rMPC_X_7_8                      : REAL := 0.0;     (* Predicted State x_pred[h=7, i=8] *)
    rMPC_E_7_8                      : REAL := 0.0;     (* Predicted State Error e[h=7, i=8] *)
    rMPC_X_8_1                      : REAL := 0.0;     (* Predicted State x_pred[h=8, i=1] *)
    rMPC_E_8_1                      : REAL := 0.0;     (* Predicted State Error e[h=8, i=1] *)
    rMPC_X_8_2                      : REAL := 0.0;     (* Predicted State x_pred[h=8, i=2] *)
    rMPC_E_8_2                      : REAL := 0.0;     (* Predicted State Error e[h=8, i=2] *)
    rMPC_X_8_3                      : REAL := 0.0;     (* Predicted State x_pred[h=8, i=3] *)
    rMPC_E_8_3                      : REAL := 0.0;     (* Predicted State Error e[h=8, i=3] *)
    rMPC_X_8_4                      : REAL := 0.0;     (* Predicted State x_pred[h=8, i=4] *)
    rMPC_E_8_4                      : REAL := 0.0;     (* Predicted State Error e[h=8, i=4] *)
    rMPC_X_8_5                      : REAL := 0.0;     (* Predicted State x_pred[h=8, i=5] *)
    rMPC_E_8_5                      : REAL := 0.0;     (* Predicted State Error e[h=8, i=5] *)
    rMPC_X_8_6                      : REAL := 0.0;     (* Predicted State x_pred[h=8, i=6] *)
    rMPC_E_8_6                      : REAL := 0.0;     (* Predicted State Error e[h=8, i=6] *)
    rMPC_X_8_7                      : REAL := 0.0;     (* Predicted State x_pred[h=8, i=7] *)
    rMPC_E_8_7                      : REAL := 0.0;     (* Predicted State Error e[h=8, i=7] *)
    rMPC_X_8_8                      : REAL := 0.0;     (* Predicted State x_pred[h=8, i=8] *)
    rMPC_E_8_8                      : REAL := 0.0;     (* Predicted State Error e[h=8, i=8] *)

    (* Horizon Control Sequence u_seq[h, 1..4] across h=0..7 *)
    rMPC_U_0_1                      : REAL := 0.0;     (* Receding Control Trajectory u[h=0, j=1] *)
    rMPC_DU_0_1                     : REAL := 0.0;     (* Receding Control Delta Slew du[h=0, j=1] *)
    rMPC_GradU_0_1                  : REAL := 0.0;     (* Adjoint Sensitivity Gradient grad_J[h=0, j=1] *)
    rMPC_U_0_2                      : REAL := 0.0;     (* Receding Control Trajectory u[h=0, j=2] *)
    rMPC_DU_0_2                     : REAL := 0.0;     (* Receding Control Delta Slew du[h=0, j=2] *)
    rMPC_GradU_0_2                  : REAL := 0.0;     (* Adjoint Sensitivity Gradient grad_J[h=0, j=2] *)
    rMPC_U_0_3                      : REAL := 0.0;     (* Receding Control Trajectory u[h=0, j=3] *)
    rMPC_DU_0_3                     : REAL := 0.0;     (* Receding Control Delta Slew du[h=0, j=3] *)
    rMPC_GradU_0_3                  : REAL := 0.0;     (* Adjoint Sensitivity Gradient grad_J[h=0, j=3] *)
    rMPC_U_0_4                      : REAL := 0.0;     (* Receding Control Trajectory u[h=0, j=4] *)
    rMPC_DU_0_4                     : REAL := 0.0;     (* Receding Control Delta Slew du[h=0, j=4] *)
    rMPC_GradU_0_4                  : REAL := 0.0;     (* Adjoint Sensitivity Gradient grad_J[h=0, j=4] *)
    rMPC_U_1_1                      : REAL := 0.0;     (* Receding Control Trajectory u[h=1, j=1] *)
    rMPC_DU_1_1                     : REAL := 0.0;     (* Receding Control Delta Slew du[h=1, j=1] *)
    rMPC_GradU_1_1                  : REAL := 0.0;     (* Adjoint Sensitivity Gradient grad_J[h=1, j=1] *)
    rMPC_U_1_2                      : REAL := 0.0;     (* Receding Control Trajectory u[h=1, j=2] *)
    rMPC_DU_1_2                     : REAL := 0.0;     (* Receding Control Delta Slew du[h=1, j=2] *)
    rMPC_GradU_1_2                  : REAL := 0.0;     (* Adjoint Sensitivity Gradient grad_J[h=1, j=2] *)
    rMPC_U_1_3                      : REAL := 0.0;     (* Receding Control Trajectory u[h=1, j=3] *)
    rMPC_DU_1_3                     : REAL := 0.0;     (* Receding Control Delta Slew du[h=1, j=3] *)
    rMPC_GradU_1_3                  : REAL := 0.0;     (* Adjoint Sensitivity Gradient grad_J[h=1, j=3] *)
    rMPC_U_1_4                      : REAL := 0.0;     (* Receding Control Trajectory u[h=1, j=4] *)
    rMPC_DU_1_4                     : REAL := 0.0;     (* Receding Control Delta Slew du[h=1, j=4] *)
    rMPC_GradU_1_4                  : REAL := 0.0;     (* Adjoint Sensitivity Gradient grad_J[h=1, j=4] *)
    rMPC_U_2_1                      : REAL := 0.0;     (* Receding Control Trajectory u[h=2, j=1] *)
    rMPC_DU_2_1                     : REAL := 0.0;     (* Receding Control Delta Slew du[h=2, j=1] *)
    rMPC_GradU_2_1                  : REAL := 0.0;     (* Adjoint Sensitivity Gradient grad_J[h=2, j=1] *)
    rMPC_U_2_2                      : REAL := 0.0;     (* Receding Control Trajectory u[h=2, j=2] *)
    rMPC_DU_2_2                     : REAL := 0.0;     (* Receding Control Delta Slew du[h=2, j=2] *)
    rMPC_GradU_2_2                  : REAL := 0.0;     (* Adjoint Sensitivity Gradient grad_J[h=2, j=2] *)
    rMPC_U_2_3                      : REAL := 0.0;     (* Receding Control Trajectory u[h=2, j=3] *)
    rMPC_DU_2_3                     : REAL := 0.0;     (* Receding Control Delta Slew du[h=2, j=3] *)
    rMPC_GradU_2_3                  : REAL := 0.0;     (* Adjoint Sensitivity Gradient grad_J[h=2, j=3] *)
    rMPC_U_2_4                      : REAL := 0.0;     (* Receding Control Trajectory u[h=2, j=4] *)
    rMPC_DU_2_4                     : REAL := 0.0;     (* Receding Control Delta Slew du[h=2, j=4] *)
    rMPC_GradU_2_4                  : REAL := 0.0;     (* Adjoint Sensitivity Gradient grad_J[h=2, j=4] *)
    rMPC_U_3_1                      : REAL := 0.0;     (* Receding Control Trajectory u[h=3, j=1] *)
    rMPC_DU_3_1                     : REAL := 0.0;     (* Receding Control Delta Slew du[h=3, j=1] *)
    rMPC_GradU_3_1                  : REAL := 0.0;     (* Adjoint Sensitivity Gradient grad_J[h=3, j=1] *)
    rMPC_U_3_2                      : REAL := 0.0;     (* Receding Control Trajectory u[h=3, j=2] *)
    rMPC_DU_3_2                     : REAL := 0.0;     (* Receding Control Delta Slew du[h=3, j=2] *)
    rMPC_GradU_3_2                  : REAL := 0.0;     (* Adjoint Sensitivity Gradient grad_J[h=3, j=2] *)
    rMPC_U_3_3                      : REAL := 0.0;     (* Receding Control Trajectory u[h=3, j=3] *)
    rMPC_DU_3_3                     : REAL := 0.0;     (* Receding Control Delta Slew du[h=3, j=3] *)
    rMPC_GradU_3_3                  : REAL := 0.0;     (* Adjoint Sensitivity Gradient grad_J[h=3, j=3] *)
    rMPC_U_3_4                      : REAL := 0.0;     (* Receding Control Trajectory u[h=3, j=4] *)
    rMPC_DU_3_4                     : REAL := 0.0;     (* Receding Control Delta Slew du[h=3, j=4] *)
    rMPC_GradU_3_4                  : REAL := 0.0;     (* Adjoint Sensitivity Gradient grad_J[h=3, j=4] *)
    rMPC_U_4_1                      : REAL := 0.0;     (* Receding Control Trajectory u[h=4, j=1] *)
    rMPC_DU_4_1                     : REAL := 0.0;     (* Receding Control Delta Slew du[h=4, j=1] *)
    rMPC_GradU_4_1                  : REAL := 0.0;     (* Adjoint Sensitivity Gradient grad_J[h=4, j=1] *)
    rMPC_U_4_2                      : REAL := 0.0;     (* Receding Control Trajectory u[h=4, j=2] *)
    rMPC_DU_4_2                     : REAL := 0.0;     (* Receding Control Delta Slew du[h=4, j=2] *)
    rMPC_GradU_4_2                  : REAL := 0.0;     (* Adjoint Sensitivity Gradient grad_J[h=4, j=2] *)
    rMPC_U_4_3                      : REAL := 0.0;     (* Receding Control Trajectory u[h=4, j=3] *)
    rMPC_DU_4_3                     : REAL := 0.0;     (* Receding Control Delta Slew du[h=4, j=3] *)
    rMPC_GradU_4_3                  : REAL := 0.0;     (* Adjoint Sensitivity Gradient grad_J[h=4, j=3] *)
    rMPC_U_4_4                      : REAL := 0.0;     (* Receding Control Trajectory u[h=4, j=4] *)
    rMPC_DU_4_4                     : REAL := 0.0;     (* Receding Control Delta Slew du[h=4, j=4] *)
    rMPC_GradU_4_4                  : REAL := 0.0;     (* Adjoint Sensitivity Gradient grad_J[h=4, j=4] *)
    rMPC_U_5_1                      : REAL := 0.0;     (* Receding Control Trajectory u[h=5, j=1] *)
    rMPC_DU_5_1                     : REAL := 0.0;     (* Receding Control Delta Slew du[h=5, j=1] *)
    rMPC_GradU_5_1                  : REAL := 0.0;     (* Adjoint Sensitivity Gradient grad_J[h=5, j=1] *)
    rMPC_U_5_2                      : REAL := 0.0;     (* Receding Control Trajectory u[h=5, j=2] *)
    rMPC_DU_5_2                     : REAL := 0.0;     (* Receding Control Delta Slew du[h=5, j=2] *)
    rMPC_GradU_5_2                  : REAL := 0.0;     (* Adjoint Sensitivity Gradient grad_J[h=5, j=2] *)
    rMPC_U_5_3                      : REAL := 0.0;     (* Receding Control Trajectory u[h=5, j=3] *)
    rMPC_DU_5_3                     : REAL := 0.0;     (* Receding Control Delta Slew du[h=5, j=3] *)
    rMPC_GradU_5_3                  : REAL := 0.0;     (* Adjoint Sensitivity Gradient grad_J[h=5, j=3] *)
    rMPC_U_5_4                      : REAL := 0.0;     (* Receding Control Trajectory u[h=5, j=4] *)
    rMPC_DU_5_4                     : REAL := 0.0;     (* Receding Control Delta Slew du[h=5, j=4] *)
    rMPC_GradU_5_4                  : REAL := 0.0;     (* Adjoint Sensitivity Gradient grad_J[h=5, j=4] *)
    rMPC_U_6_1                      : REAL := 0.0;     (* Receding Control Trajectory u[h=6, j=1] *)
    rMPC_DU_6_1                     : REAL := 0.0;     (* Receding Control Delta Slew du[h=6, j=1] *)
    rMPC_GradU_6_1                  : REAL := 0.0;     (* Adjoint Sensitivity Gradient grad_J[h=6, j=1] *)
    rMPC_U_6_2                      : REAL := 0.0;     (* Receding Control Trajectory u[h=6, j=2] *)
    rMPC_DU_6_2                     : REAL := 0.0;     (* Receding Control Delta Slew du[h=6, j=2] *)
    rMPC_GradU_6_2                  : REAL := 0.0;     (* Adjoint Sensitivity Gradient grad_J[h=6, j=2] *)
    rMPC_U_6_3                      : REAL := 0.0;     (* Receding Control Trajectory u[h=6, j=3] *)
    rMPC_DU_6_3                     : REAL := 0.0;     (* Receding Control Delta Slew du[h=6, j=3] *)
    rMPC_GradU_6_3                  : REAL := 0.0;     (* Adjoint Sensitivity Gradient grad_J[h=6, j=3] *)
    rMPC_U_6_4                      : REAL := 0.0;     (* Receding Control Trajectory u[h=6, j=4] *)
    rMPC_DU_6_4                     : REAL := 0.0;     (* Receding Control Delta Slew du[h=6, j=4] *)
    rMPC_GradU_6_4                  : REAL := 0.0;     (* Adjoint Sensitivity Gradient grad_J[h=6, j=4] *)
    rMPC_U_7_1                      : REAL := 0.0;     (* Receding Control Trajectory u[h=7, j=1] *)
    rMPC_DU_7_1                     : REAL := 0.0;     (* Receding Control Delta Slew du[h=7, j=1] *)
    rMPC_GradU_7_1                  : REAL := 0.0;     (* Adjoint Sensitivity Gradient grad_J[h=7, j=1] *)
    rMPC_U_7_2                      : REAL := 0.0;     (* Receding Control Trajectory u[h=7, j=2] *)
    rMPC_DU_7_2                     : REAL := 0.0;     (* Receding Control Delta Slew du[h=7, j=2] *)
    rMPC_GradU_7_2                  : REAL := 0.0;     (* Adjoint Sensitivity Gradient grad_J[h=7, j=2] *)
    rMPC_U_7_3                      : REAL := 0.0;     (* Receding Control Trajectory u[h=7, j=3] *)
    rMPC_DU_7_3                     : REAL := 0.0;     (* Receding Control Delta Slew du[h=7, j=3] *)
    rMPC_GradU_7_3                  : REAL := 0.0;     (* Adjoint Sensitivity Gradient grad_J[h=7, j=3] *)
    rMPC_U_7_4                      : REAL := 0.0;     (* Receding Control Trajectory u[h=7, j=4] *)
    rMPC_DU_7_4                     : REAL := 0.0;     (* Receding Control Delta Slew du[h=7, j=4] *)
    rMPC_GradU_7_4                  : REAL := 0.0;     (* Adjoint Sensitivity Gradient grad_J[h=7, j=4] *)

    (* Quadratic Cost Weighting Matrices Q[1..8], R[1..4], P[1..8] *)
    rMPC_Q_1                          : REAL := 12.50;     (* State Quadratic Tracking Penalty Q[1] *)
    rMPC_Q_2                          : REAL := 8.40;     (* State Quadratic Tracking Penalty Q[2] *)
    rMPC_Q_3                          : REAL := 4.20;     (* State Quadratic Tracking Penalty Q[3] *)
    rMPC_Q_4                          : REAL := 5.00;     (* State Quadratic Tracking Penalty Q[4] *)
    rMPC_Q_5                          : REAL := 15.00;     (* State Quadratic Tracking Penalty Q[5] *)
    rMPC_Q_6                          : REAL := 14.50;     (* State Quadratic Tracking Penalty Q[6] *)
    rMPC_Q_7                          : REAL := 18.00;     (* State Quadratic Tracking Penalty Q[7] *)
    rMPC_Q_8                          : REAL := 3.50;     (* State Quadratic Tracking Penalty Q[8] *)
    rMPC_R_1                          : REAL := 2.80;     (* Control Slew-Rate Quadratic Penalty R[1] *)
    rMPC_R_2                          : REAL := 1.90;     (* Control Slew-Rate Quadratic Penalty R[2] *)
    rMPC_R_3                          : REAL := 3.20;     (* Control Slew-Rate Quadratic Penalty R[3] *)
    rMPC_R_4                          : REAL := 0.85;     (* Control Slew-Rate Quadratic Penalty R[4] *)
    rMPC_P_1                          : REAL := 28.00;     (* Terminal Horizon Penalty Weight P[1] *)
    rMPC_P_2                          : REAL := 19.50;     (* Terminal Horizon Penalty Weight P[2] *)
    rMPC_P_3                          : REAL := 9.80;     (* Terminal Horizon Penalty Weight P[3] *)
    rMPC_P_4                          : REAL := 12.00;     (* Terminal Horizon Penalty Weight P[4] *)
    rMPC_P_5                          : REAL := 35.00;     (* Terminal Horizon Penalty Weight P[5] *)
    rMPC_P_6                          : REAL := 34.00;     (* Terminal Horizon Penalty Weight P[6] *)
    rMPC_P_7                          : REAL := 42.00;     (* Terminal Horizon Penalty Weight P[7] *)
    rMPC_P_8                          : REAL := 8.20;     (* Terminal Horizon Penalty Weight P[8] *)

    (* Projected Gradient Descent (PGD) Step Sizes alpha[1..4] *)
    rMPC_StepAlpha_1                  : REAL := 0.00420;   (* PGD Convergence Gradient Step Size alpha[1] *)
    rMPC_StepAlpha_2                  : REAL := 0.00350;   (* PGD Convergence Gradient Step Size alpha[2] *)
    rMPC_StepAlpha_3                  : REAL := 0.00280;   (* PGD Convergence Gradient Step Size alpha[3] *)
    rMPC_StepAlpha_4                  : REAL := 0.00550;   (* PGD Convergence Gradient Step Size alpha[4] *)

    (* Control Box Constraints & Slew-Rate Saturation Bounds *)
    rMPC_Umin_1                       : REAL := -15.00;     (* Actuator Minimum Lower Box Bound u_min[1] *)
    rMPC_Umax_1                       : REAL := 15.00;     (* Actuator Maximum Upper Box Bound u_max[1] *)
    rMPC_DUmax_1                      : REAL := 2.50;     (* Actuator Maximum Slew-Rate Bound du_max[1] *)
    rMPC_Umin_2                       : REAL := 0.50;     (* Actuator Minimum Lower Box Bound u_min[2] *)
    rMPC_Umax_2                       : REAL := 7.50;     (* Actuator Maximum Upper Box Bound u_max[2] *)
    rMPC_DUmax_2                      : REAL := 0.80;     (* Actuator Maximum Slew-Rate Bound du_max[2] *)
    rMPC_Umin_3                       : REAL := -80.00;     (* Actuator Minimum Lower Box Bound u_min[3] *)
    rMPC_Umax_3                       : REAL := 80.00;     (* Actuator Maximum Upper Box Bound u_max[3] *)
    rMPC_DUmax_3                      : REAL := 15.00;     (* Actuator Maximum Slew-Rate Bound du_max[3] *)
    rMPC_Umin_4                       : REAL := 0.00;     (* Actuator Minimum Lower Box Bound u_min[4] *)
    rMPC_Umax_4                       : REAL := 100.00;     (* Actuator Maximum Upper Box Bound u_max[4] *)
    rMPC_DUmax_4                      : REAL := 10.00;     (* Actuator Maximum Slew-Rate Bound du_max[4] *)

    (* MPC Objective Cost Functional Evaluators *)
    rMPC_StageCostAccum                 : REAL := 0.0;     (* Horizon Stage Quadratic Cost Sum J_stage *)
    rMPC_ControlCostAccum               : REAL := 0.0;     (* Horizon Actuator Slew Energy Quadratic Sum J_control *)
    rMPC_TerminalCost                   : REAL := 0.0;     (* Horizon Terminal State Tracking Penalty J_terminal *)
    rMPC_CostObjective                  : REAL := 0.0;     (* Total Scaled Receding Horizon Cost Functional J_total *)

    (* ========================================================================================= *)
    (* TRIPLE MODULAR REDUNDANCY (2oo3 TMR) SENSOR VOTING STRUCTURES ACROSS 4 PROCESS CHANNELS  *)
    (* ========================================================================================= *)
    (* --- Triad Tension: Separator Film Longitudinal Tension Transducers [N] --- *)
    rTMR_Tension_Filt_ChA          : REAL := 0.0;     (* First-Order Low-Pass Filtered Signal ChA [N] *)
    bTMR_Tension_ChA_Healthy        : BOOL := TRUE;    (* Operational Integrity Health Bit ChA *)
    rTMR_Tension_ChA_DiscrepTimer   : REAL := 0.0;     (* Persistence Qualification Timer for Channel Fault ChA [s] *)
    rTMR_Tension_Filt_ChB          : REAL := 0.0;     (* First-Order Low-Pass Filtered Signal ChB [N] *)
    bTMR_Tension_ChB_Healthy        : BOOL := TRUE;    (* Operational Integrity Health Bit ChB *)
    rTMR_Tension_ChB_DiscrepTimer   : REAL := 0.0;     (* Persistence Qualification Timer for Channel Fault ChB [s] *)
    rTMR_Tension_Filt_ChC          : REAL := 0.0;     (* First-Order Low-Pass Filtered Signal ChC [N] *)
    bTMR_Tension_ChC_Healthy        : BOOL := TRUE;    (* Operational Integrity Health Bit ChC *)
    rTMR_Tension_ChC_DiscrepTimer   : REAL := 0.0;     (* Persistence Qualification Timer for Channel Fault ChC [s] *)
    rTMR_Tension_DevAB                 : REAL := 0.0;     (* Inter-Channel Deviation Magnitude |ChA - ChB| [N] *)
    rTMR_Tension_DevBC                 : REAL := 0.0;     (* Inter-Channel Deviation Magnitude |ChB - ChC| [N] *)
    rTMR_Tension_DevCA                 : REAL := 0.0;     (* Inter-Channel Deviation Magnitude |ChC - ChA| [N] *)
    rTMR_Tension_DevThreshold          : REAL := 0.3500;   (* Maximum Permissible Inter-Channel Deviation [N] *)
    iTMR_Tension_HealthyCount          : INT := 3;        (* Active Healthy Sensor Count [0..3] *)
    iTMR_Tension_DegradedMode          : INT := 0;        (* Degradation State: 0=3oo3, 1=1oo2(Degraded), 2=Single, 3=Fault *)
    rTMR_Tension_Voted                 : REAL := 0.0;     (* Raw Mathematical Voted Output Result [N] *)
    rTMR_Tension_Voted_Prev            : REAL := 0.0;     (* Preceding Scan Cycle Output for Slew Rate Limiting [N] *)
    rTMR_Tension_MaxSlewRate           : REAL := 1.4000;   (* Slew Rate Clamping Limit per Execution Scan [N/scan] *)
    bTMR_Tension_TotalFailure          : BOOL := FALSE;   (* Catastrophic Sensor Loss Trip Permissive Interlock *)

    (* --- Triad Dancer: Dynamic Dancer Roll Linear Displacement LVDTs [mm] --- *)
    rTMR_Dancer_Filt_ChA          : REAL := 0.0;     (* First-Order Low-Pass Filtered Signal ChA [mm] *)
    bTMR_Dancer_ChA_Healthy        : BOOL := TRUE;    (* Operational Integrity Health Bit ChA *)
    rTMR_Dancer_ChA_DiscrepTimer   : REAL := 0.0;     (* Persistence Qualification Timer for Channel Fault ChA [s] *)
    rTMR_Dancer_Filt_ChB          : REAL := 0.0;     (* First-Order Low-Pass Filtered Signal ChB [mm] *)
    bTMR_Dancer_ChB_Healthy        : BOOL := TRUE;    (* Operational Integrity Health Bit ChB *)
    rTMR_Dancer_ChB_DiscrepTimer   : REAL := 0.0;     (* Persistence Qualification Timer for Channel Fault ChB [s] *)
    rTMR_Dancer_Filt_ChC          : REAL := 0.0;     (* First-Order Low-Pass Filtered Signal ChC [mm] *)
    bTMR_Dancer_ChC_Healthy        : BOOL := TRUE;    (* Operational Integrity Health Bit ChC *)
    rTMR_Dancer_ChC_DiscrepTimer   : REAL := 0.0;     (* Persistence Qualification Timer for Channel Fault ChC [s] *)
    rTMR_Dancer_DevAB                 : REAL := 0.0;     (* Inter-Channel Deviation Magnitude |ChA - ChB| [mm] *)
    rTMR_Dancer_DevBC                 : REAL := 0.0;     (* Inter-Channel Deviation Magnitude |ChB - ChC| [mm] *)
    rTMR_Dancer_DevCA                 : REAL := 0.0;     (* Inter-Channel Deviation Magnitude |ChC - ChA| [mm] *)
    rTMR_Dancer_DevThreshold          : REAL := 1.2500;   (* Maximum Permissible Inter-Channel Deviation [mm] *)
    iTMR_Dancer_HealthyCount          : INT := 3;        (* Active Healthy Sensor Count [0..3] *)
    iTMR_Dancer_DegradedMode          : INT := 0;        (* Degradation State: 0=3oo3, 1=1oo2(Degraded), 2=Single, 3=Fault *)
    rTMR_Dancer_Voted                 : REAL := 0.0;     (* Raw Mathematical Voted Output Result [mm] *)
    rTMR_Dancer_Voted_Prev            : REAL := 0.0;     (* Preceding Scan Cycle Output for Slew Rate Limiting [mm] *)
    rTMR_Dancer_MaxSlewRate           : REAL := 5.0000;   (* Slew Rate Clamping Limit per Execution Scan [mm/scan] *)
    bTMR_Dancer_TotalFailure          : BOOL := FALSE;   (* Catastrophic Sensor Loss Trip Permissive Interlock *)

    (* --- Triad PressForce: Compaction Press Bar Clamping Piezo Load Cells [kN] --- *)
    rTMR_PressForce_Filt_ChA          : REAL := 0.0;     (* First-Order Low-Pass Filtered Signal ChA [kN] *)
    bTMR_PressForce_ChA_Healthy        : BOOL := TRUE;    (* Operational Integrity Health Bit ChA *)
    rTMR_PressForce_ChA_DiscrepTimer   : REAL := 0.0;     (* Persistence Qualification Timer for Channel Fault ChA [s] *)
    rTMR_PressForce_Filt_ChB          : REAL := 0.0;     (* First-Order Low-Pass Filtered Signal ChB [kN] *)
    bTMR_PressForce_ChB_Healthy        : BOOL := TRUE;    (* Operational Integrity Health Bit ChB *)
    rTMR_PressForce_ChB_DiscrepTimer   : REAL := 0.0;     (* Persistence Qualification Timer for Channel Fault ChB [s] *)
    rTMR_PressForce_Filt_ChC          : REAL := 0.0;     (* First-Order Low-Pass Filtered Signal ChC [kN] *)
    bTMR_PressForce_ChC_Healthy        : BOOL := TRUE;    (* Operational Integrity Health Bit ChC *)
    rTMR_PressForce_ChC_DiscrepTimer   : REAL := 0.0;     (* Persistence Qualification Timer for Channel Fault ChC [s] *)
    rTMR_PressForce_DevAB                 : REAL := 0.0;     (* Inter-Channel Deviation Magnitude |ChA - ChB| [kN] *)
    rTMR_PressForce_DevBC                 : REAL := 0.0;     (* Inter-Channel Deviation Magnitude |ChB - ChC| [kN] *)
    rTMR_PressForce_DevCA                 : REAL := 0.0;     (* Inter-Channel Deviation Magnitude |ChC - ChA| [kN] *)
    rTMR_PressForce_DevThreshold          : REAL := 0.4000;   (* Maximum Permissible Inter-Channel Deviation [kN] *)
    iTMR_PressForce_HealthyCount          : INT := 3;        (* Active Healthy Sensor Count [0..3] *)
    iTMR_PressForce_DegradedMode          : INT := 0;        (* Degradation State: 0=3oo3, 1=1oo2(Degraded), 2=Single, 3=Fault *)
    rTMR_PressForce_Voted                 : REAL := 0.0;     (* Raw Mathematical Voted Output Result [kN] *)
    rTMR_PressForce_Voted_Prev            : REAL := 0.0;     (* Preceding Scan Cycle Output for Slew Rate Limiting [kN] *)
    rTMR_PressForce_MaxSlewRate           : REAL := 1.6000;   (* Slew Rate Clamping Limit per Execution Scan [kN/scan] *)
    bTMR_PressForce_TotalFailure          : BOOL := FALSE;   (* Catastrophic Sensor Loss Trip Permissive Interlock *)

    (* --- Triad LaserHeight: Confocal Optical Laser Height Profilers [mm] --- *)
    rTMR_LaserHeight_Filt_ChA          : REAL := 0.0;     (* First-Order Low-Pass Filtered Signal ChA [mm] *)
    bTMR_LaserHeight_ChA_Healthy        : BOOL := TRUE;    (* Operational Integrity Health Bit ChA *)
    rTMR_LaserHeight_ChA_DiscrepTimer   : REAL := 0.0;     (* Persistence Qualification Timer for Channel Fault ChA [s] *)
    rTMR_LaserHeight_Filt_ChB          : REAL := 0.0;     (* First-Order Low-Pass Filtered Signal ChB [mm] *)
    bTMR_LaserHeight_ChB_Healthy        : BOOL := TRUE;    (* Operational Integrity Health Bit ChB *)
    rTMR_LaserHeight_ChB_DiscrepTimer   : REAL := 0.0;     (* Persistence Qualification Timer for Channel Fault ChB [s] *)
    rTMR_LaserHeight_Filt_ChC          : REAL := 0.0;     (* First-Order Low-Pass Filtered Signal ChC [mm] *)
    bTMR_LaserHeight_ChC_Healthy        : BOOL := TRUE;    (* Operational Integrity Health Bit ChC *)
    rTMR_LaserHeight_ChC_DiscrepTimer   : REAL := 0.0;     (* Persistence Qualification Timer for Channel Fault ChC [s] *)
    rTMR_LaserHeight_DevAB                 : REAL := 0.0;     (* Inter-Channel Deviation Magnitude |ChA - ChB| [mm] *)
    rTMR_LaserHeight_DevBC                 : REAL := 0.0;     (* Inter-Channel Deviation Magnitude |ChB - ChC| [mm] *)
    rTMR_LaserHeight_DevCA                 : REAL := 0.0;     (* Inter-Channel Deviation Magnitude |ChC - ChA| [mm] *)
    rTMR_LaserHeight_DevThreshold          : REAL := 0.0800;   (* Maximum Permissible Inter-Channel Deviation [mm] *)
    iTMR_LaserHeight_HealthyCount          : INT := 3;        (* Active Healthy Sensor Count [0..3] *)
    iTMR_LaserHeight_DegradedMode          : INT := 0;        (* Degradation State: 0=3oo3, 1=1oo2(Degraded), 2=Single, 3=Fault *)
    rTMR_LaserHeight_Voted                 : REAL := 0.0;     (* Raw Mathematical Voted Output Result [mm] *)
    rTMR_LaserHeight_Voted_Prev            : REAL := 0.0;     (* Preceding Scan Cycle Output for Slew Rate Limiting [mm] *)
    rTMR_LaserHeight_MaxSlewRate           : REAL := 0.3200;   (* Slew Rate Clamping Limit per Execution Scan [mm/scan] *)
    bTMR_LaserHeight_TotalFailure          : BOOL := FALSE;   (* Catastrophic Sensor Loss Trip Permissive Interlock *)

    (* ========================================================================================= *)
    (* DETERMINISTIC 17-STATE OMAC PackML PRODUCTION FINITE STATE MACHINE (ISA-TR88.00.02)       *)
    (* ========================================================================================= *)
    iFSM_State                          : INT := 0;        (* Primary PackML Operational State Index [0..17] *)
    iFSM_PrevState                      : INT := 0;        (* Previous Scan PackML State Index for Transition Edge Detection *)
    iFSM_ExecSubState                   : INT := 0;        (* High-Speed Stacking Sequence Execution Sub-State [0..8] *)
    rFSM_StateTimer_s                   : REAL := 0.0;     (* Continuous State Dwell Elapsed Timer [s] *)
    rFSM_SubStateTimer_s                : REAL := 0.0;     (* Continuous Sub-State Dwell Elapsed Timer [s] *)
    rFSM_RampFactor                     : REAL := 0.0;     (* Normalized Bumpless Process Activation Ramp Factor [0.0..1.0] *)
    bFSM_SubStateComplete               : BOOL := FALSE;   (* Current Stacking Sequence Step Handshake Completed *)
    bFSM_CycleComplete                  : BOOL := FALSE;   (* Single Pouch Cell Full Foil Stacking Cycle Done Flag *)
    iActiveRecipeIndex                  : INT := 1;        (* Currently Latched Product Recipe Parameter Set Index [1..16] *)

    (* 16-Recipe Battery Pouch Cell Operational Parameter Storage Matrix *)
    (* Recipe 01 Configuration Parameters *)
    rRecipe_01_TargetLayers        : REAL := 44.0; (* Nominal Layer Count [layers] *)
    rRecipe_01_TargetTension_N     : REAL := 3.38; (* Separator Web Target Tension [N] *)
    rRecipe_01_NominalThickness_mm : REAL := 11.15; (* Total Stack Finished Height [mm] *)
    rRecipe_01_PressForce_kN       : REAL := 3.72; (* Mechanical Compaction Clamping Force [kN] *)
    rRecipe_01_TackEnergy_J        : REAL := 128.5; (* Ultrasonic Tab Tack Energy [J] *)
    rRecipe_01_TackWeldTime_ms     : REAL := 145.0; (* Maximum Weld Pulse Time [ms] *)
    rRecipe_01_MaxOverhangErr_um   : REAL := 118.0; (* Maximum Allowable Edge Overhang Error [um] *)
    (* Recipe 02 Configuration Parameters *)
    rRecipe_02_TargetLayers        : REAL := 48.0; (* Nominal Layer Count [layers] *)
    rRecipe_02_TargetTension_N     : REAL := 3.56; (* Separator Web Target Tension [N] *)
    rRecipe_02_NominalThickness_mm : REAL := 11.80; (* Total Stack Finished Height [mm] *)
    rRecipe_02_PressForce_kN       : REAL := 3.94; (* Mechanical Compaction Clamping Force [kN] *)
    rRecipe_02_TackEnergy_J        : REAL := 137.0; (* Ultrasonic Tab Tack Energy [J] *)
    rRecipe_02_TackWeldTime_ms     : REAL := 150.0; (* Maximum Weld Pulse Time [ms] *)
    rRecipe_02_MaxOverhangErr_um   : REAL := 116.0; (* Maximum Allowable Edge Overhang Error [um] *)
    (* Recipe 03 Configuration Parameters *)
    rRecipe_03_TargetLayers        : REAL := 52.0; (* Nominal Layer Count [layers] *)
    rRecipe_03_TargetTension_N     : REAL := 3.74; (* Separator Web Target Tension [N] *)
    rRecipe_03_NominalThickness_mm : REAL := 12.45; (* Total Stack Finished Height [mm] *)
    rRecipe_03_PressForce_kN       : REAL := 4.16; (* Mechanical Compaction Clamping Force [kN] *)
    rRecipe_03_TackEnergy_J        : REAL := 145.5; (* Ultrasonic Tab Tack Energy [J] *)
    rRecipe_03_TackWeldTime_ms     : REAL := 155.0; (* Maximum Weld Pulse Time [ms] *)
    rRecipe_03_MaxOverhangErr_um   : REAL := 114.0; (* Maximum Allowable Edge Overhang Error [um] *)
    (* Recipe 04 Configuration Parameters *)
    rRecipe_04_TargetLayers        : REAL := 56.0; (* Nominal Layer Count [layers] *)
    rRecipe_04_TargetTension_N     : REAL := 3.92; (* Separator Web Target Tension [N] *)
    rRecipe_04_NominalThickness_mm : REAL := 13.10; (* Total Stack Finished Height [mm] *)
    rRecipe_04_PressForce_kN       : REAL := 4.38; (* Mechanical Compaction Clamping Force [kN] *)
    rRecipe_04_TackEnergy_J        : REAL := 154.0; (* Ultrasonic Tab Tack Energy [J] *)
    rRecipe_04_TackWeldTime_ms     : REAL := 160.0; (* Maximum Weld Pulse Time [ms] *)
    rRecipe_04_MaxOverhangErr_um   : REAL := 112.0; (* Maximum Allowable Edge Overhang Error [um] *)
    (* Recipe 05 Configuration Parameters *)
    rRecipe_05_TargetLayers        : REAL := 60.0; (* Nominal Layer Count [layers] *)
    rRecipe_05_TargetTension_N     : REAL := 4.10; (* Separator Web Target Tension [N] *)
    rRecipe_05_NominalThickness_mm : REAL := 13.75; (* Total Stack Finished Height [mm] *)
    rRecipe_05_PressForce_kN       : REAL := 4.60; (* Mechanical Compaction Clamping Force [kN] *)
    rRecipe_05_TackEnergy_J        : REAL := 162.5; (* Ultrasonic Tab Tack Energy [J] *)
    rRecipe_05_TackWeldTime_ms     : REAL := 165.0; (* Maximum Weld Pulse Time [ms] *)
    rRecipe_05_MaxOverhangErr_um   : REAL := 110.0; (* Maximum Allowable Edge Overhang Error [um] *)
    (* Recipe 06 Configuration Parameters *)
    rRecipe_06_TargetLayers        : REAL := 64.0; (* Nominal Layer Count [layers] *)
    rRecipe_06_TargetTension_N     : REAL := 4.28; (* Separator Web Target Tension [N] *)
    rRecipe_06_NominalThickness_mm : REAL := 14.40; (* Total Stack Finished Height [mm] *)
    rRecipe_06_PressForce_kN       : REAL := 4.82; (* Mechanical Compaction Clamping Force [kN] *)
    rRecipe_06_TackEnergy_J        : REAL := 171.0; (* Ultrasonic Tab Tack Energy [J] *)
    rRecipe_06_TackWeldTime_ms     : REAL := 170.0; (* Maximum Weld Pulse Time [ms] *)
    rRecipe_06_MaxOverhangErr_um   : REAL := 108.0; (* Maximum Allowable Edge Overhang Error [um] *)
    (* Recipe 07 Configuration Parameters *)
    rRecipe_07_TargetLayers        : REAL := 68.0; (* Nominal Layer Count [layers] *)
    rRecipe_07_TargetTension_N     : REAL := 4.46; (* Separator Web Target Tension [N] *)
    rRecipe_07_NominalThickness_mm : REAL := 15.05; (* Total Stack Finished Height [mm] *)
    rRecipe_07_PressForce_kN       : REAL := 5.04; (* Mechanical Compaction Clamping Force [kN] *)
    rRecipe_07_TackEnergy_J        : REAL := 179.5; (* Ultrasonic Tab Tack Energy [J] *)
    rRecipe_07_TackWeldTime_ms     : REAL := 175.0; (* Maximum Weld Pulse Time [ms] *)
    rRecipe_07_MaxOverhangErr_um   : REAL := 106.0; (* Maximum Allowable Edge Overhang Error [um] *)
    (* Recipe 08 Configuration Parameters *)
    rRecipe_08_TargetLayers        : REAL := 72.0; (* Nominal Layer Count [layers] *)
    rRecipe_08_TargetTension_N     : REAL := 4.64; (* Separator Web Target Tension [N] *)
    rRecipe_08_NominalThickness_mm : REAL := 15.70; (* Total Stack Finished Height [mm] *)
    rRecipe_08_PressForce_kN       : REAL := 5.26; (* Mechanical Compaction Clamping Force [kN] *)
    rRecipe_08_TackEnergy_J        : REAL := 188.0; (* Ultrasonic Tab Tack Energy [J] *)
    rRecipe_08_TackWeldTime_ms     : REAL := 180.0; (* Maximum Weld Pulse Time [ms] *)
    rRecipe_08_MaxOverhangErr_um   : REAL := 104.0; (* Maximum Allowable Edge Overhang Error [um] *)
    (* Recipe 09 Configuration Parameters *)
    rRecipe_09_TargetLayers        : REAL := 76.0; (* Nominal Layer Count [layers] *)
    rRecipe_09_TargetTension_N     : REAL := 4.82; (* Separator Web Target Tension [N] *)
    rRecipe_09_NominalThickness_mm : REAL := 16.35; (* Total Stack Finished Height [mm] *)
    rRecipe_09_PressForce_kN       : REAL := 5.48; (* Mechanical Compaction Clamping Force [kN] *)
    rRecipe_09_TackEnergy_J        : REAL := 196.5; (* Ultrasonic Tab Tack Energy [J] *)
    rRecipe_09_TackWeldTime_ms     : REAL := 185.0; (* Maximum Weld Pulse Time [ms] *)
    rRecipe_09_MaxOverhangErr_um   : REAL := 102.0; (* Maximum Allowable Edge Overhang Error [um] *)
    (* Recipe 10 Configuration Parameters *)
    rRecipe_10_TargetLayers        : REAL := 80.0; (* Nominal Layer Count [layers] *)
    rRecipe_10_TargetTension_N     : REAL := 5.00; (* Separator Web Target Tension [N] *)
    rRecipe_10_NominalThickness_mm : REAL := 17.00; (* Total Stack Finished Height [mm] *)
    rRecipe_10_PressForce_kN       : REAL := 5.70; (* Mechanical Compaction Clamping Force [kN] *)
    rRecipe_10_TackEnergy_J        : REAL := 205.0; (* Ultrasonic Tab Tack Energy [J] *)
    rRecipe_10_TackWeldTime_ms     : REAL := 190.0; (* Maximum Weld Pulse Time [ms] *)
    rRecipe_10_MaxOverhangErr_um   : REAL := 100.0; (* Maximum Allowable Edge Overhang Error [um] *)
    (* Recipe 11 Configuration Parameters *)
    rRecipe_11_TargetLayers        : REAL := 84.0; (* Nominal Layer Count [layers] *)
    rRecipe_11_TargetTension_N     : REAL := 5.18; (* Separator Web Target Tension [N] *)
    rRecipe_11_NominalThickness_mm : REAL := 17.65; (* Total Stack Finished Height [mm] *)
    rRecipe_11_PressForce_kN       : REAL := 5.92; (* Mechanical Compaction Clamping Force [kN] *)
    rRecipe_11_TackEnergy_J        : REAL := 213.5; (* Ultrasonic Tab Tack Energy [J] *)
    rRecipe_11_TackWeldTime_ms     : REAL := 195.0; (* Maximum Weld Pulse Time [ms] *)
    rRecipe_11_MaxOverhangErr_um   : REAL := 98.0; (* Maximum Allowable Edge Overhang Error [um] *)
    (* Recipe 12 Configuration Parameters *)
    rRecipe_12_TargetLayers        : REAL := 88.0; (* Nominal Layer Count [layers] *)
    rRecipe_12_TargetTension_N     : REAL := 5.36; (* Separator Web Target Tension [N] *)
    rRecipe_12_NominalThickness_mm : REAL := 18.30; (* Total Stack Finished Height [mm] *)
    rRecipe_12_PressForce_kN       : REAL := 6.14; (* Mechanical Compaction Clamping Force [kN] *)
    rRecipe_12_TackEnergy_J        : REAL := 222.0; (* Ultrasonic Tab Tack Energy [J] *)
    rRecipe_12_TackWeldTime_ms     : REAL := 200.0; (* Maximum Weld Pulse Time [ms] *)
    rRecipe_12_MaxOverhangErr_um   : REAL := 96.0; (* Maximum Allowable Edge Overhang Error [um] *)
    (* Recipe 13 Configuration Parameters *)
    rRecipe_13_TargetLayers        : REAL := 92.0; (* Nominal Layer Count [layers] *)
    rRecipe_13_TargetTension_N     : REAL := 5.54; (* Separator Web Target Tension [N] *)
    rRecipe_13_NominalThickness_mm : REAL := 18.95; (* Total Stack Finished Height [mm] *)
    rRecipe_13_PressForce_kN       : REAL := 6.36; (* Mechanical Compaction Clamping Force [kN] *)
    rRecipe_13_TackEnergy_J        : REAL := 230.5; (* Ultrasonic Tab Tack Energy [J] *)
    rRecipe_13_TackWeldTime_ms     : REAL := 205.0; (* Maximum Weld Pulse Time [ms] *)
    rRecipe_13_MaxOverhangErr_um   : REAL := 94.0; (* Maximum Allowable Edge Overhang Error [um] *)
    (* Recipe 14 Configuration Parameters *)
    rRecipe_14_TargetLayers        : REAL := 96.0; (* Nominal Layer Count [layers] *)
    rRecipe_14_TargetTension_N     : REAL := 5.72; (* Separator Web Target Tension [N] *)
    rRecipe_14_NominalThickness_mm : REAL := 19.60; (* Total Stack Finished Height [mm] *)
    rRecipe_14_PressForce_kN       : REAL := 6.58; (* Mechanical Compaction Clamping Force [kN] *)
    rRecipe_14_TackEnergy_J        : REAL := 239.0; (* Ultrasonic Tab Tack Energy [J] *)
    rRecipe_14_TackWeldTime_ms     : REAL := 210.0; (* Maximum Weld Pulse Time [ms] *)
    rRecipe_14_MaxOverhangErr_um   : REAL := 92.0; (* Maximum Allowable Edge Overhang Error [um] *)
    (* Recipe 15 Configuration Parameters *)
    rRecipe_15_TargetLayers        : REAL := 100.0; (* Nominal Layer Count [layers] *)
    rRecipe_15_TargetTension_N     : REAL := 5.90; (* Separator Web Target Tension [N] *)
    rRecipe_15_NominalThickness_mm : REAL := 20.25; (* Total Stack Finished Height [mm] *)
    rRecipe_15_PressForce_kN       : REAL := 6.80; (* Mechanical Compaction Clamping Force [kN] *)
    rRecipe_15_TackEnergy_J        : REAL := 247.5; (* Ultrasonic Tab Tack Energy [J] *)
    rRecipe_15_TackWeldTime_ms     : REAL := 215.0; (* Maximum Weld Pulse Time [ms] *)
    rRecipe_15_MaxOverhangErr_um   : REAL := 90.0; (* Maximum Allowable Edge Overhang Error [um] *)
    (* Recipe 16 Configuration Parameters *)
    rRecipe_16_TargetLayers        : REAL := 104.0; (* Nominal Layer Count [layers] *)
    rRecipe_16_TargetTension_N     : REAL := 6.08; (* Separator Web Target Tension [N] *)
    rRecipe_16_NominalThickness_mm : REAL := 20.90; (* Total Stack Finished Height [mm] *)
    rRecipe_16_PressForce_kN       : REAL := 7.02; (* Mechanical Compaction Clamping Force [kN] *)
    rRecipe_16_TackEnergy_J        : REAL := 256.0; (* Ultrasonic Tab Tack Energy [J] *)
    rRecipe_16_TackWeldTime_ms     : REAL := 220.0; (* Maximum Weld Pulse Time [ms] *)
    rRecipe_16_MaxOverhangErr_um   : REAL := 88.0; (* Maximum Allowable Edge Overhang Error [um] *)

    (* ========================================================================================= *)
    (* ANSI/ISA-18.2 MULTI-TIER PROCESS ALARM DEFINITIONS (HH, H, L, LL, DEADBAND, DEBOUNCE)    *)
    (* ========================================================================================= *)
    (* --- Alarm Set: Tension (Separator Film Web Tension [N]) --- *)
    rAlarm_Tension_Lim_LL                : REAL := 2.20;     (* Low-Low Trip Limit [N] *)
    rAlarm_Tension_Lim_L                 : REAL := 2.80;     (* Low Advisory Limit [N] *)
    rAlarm_Tension_Lim_H                 : REAL := 6.20;     (* High Advisory Limit [N] *)
    rAlarm_Tension_Lim_HH                : REAL := 7.50;     (* High-High Trip Limit [N] *)
    rAlarm_Tension_Deadband              : REAL := 0.25;     (* Clearance Hysteresis Deadband [N] *)
    rAlarm_Tension_Debounce_s            : REAL := 0.080;   (* Trip Persistence Debounce Filter Time [s] *)
    rAlarm_Tension_Timer_LL              : REAL := 0.0;     (* Elapsed Debounce Counter Low-Low [s] *)
    rAlarm_Tension_Timer_L               : REAL := 0.0;     (* Elapsed Debounce Counter Low [s] *)
    rAlarm_Tension_Timer_H               : REAL := 0.0;     (* Elapsed Debounce Counter High [s] *)
    rAlarm_Tension_Timer_HH              : REAL := 0.0;     (* Elapsed Debounce Counter High-High [s] *)
    bAlarm_Tension_Active_LL             : BOOL := FALSE;   (* Qualified Latched Trip Condition Low-Low *)
    bAlarm_Tension_Active_L              : BOOL := FALSE;   (* Qualified Advisory Condition Low *)
    bAlarm_Tension_Active_H              : BOOL := FALSE;   (* Qualified Advisory Condition High *)
    bAlarm_Tension_Active_HH             : BOOL := FALSE;   (* Qualified Latched Trip Condition High-High *)
    bAlarm_Tension_Ack_LL                : BOOL := FALSE;   (* Operator Acknowledged Flag Low-Low *)
    bAlarm_Tension_Ack_L                 : BOOL := FALSE;   (* Operator Acknowledged Flag Low *)
    bAlarm_Tension_Ack_H                 : BOOL := FALSE;   (* Operator Acknowledged Flag High *)
    bAlarm_Tension_Ack_HH                : BOOL := FALSE;   (* Operator Acknowledged Flag High-High *)
    bAlarm_Tension_Shelved               : BOOL := FALSE;   (* Maintenance Suppressed / Shelved Bypass Flag *)

    (* --- Alarm Set: DancerPos (Dynamic Dancer Roll Displacement [mm]) --- *)
    rAlarm_DancerPos_Lim_LL                : REAL := -18.00;     (* Low-Low Trip Limit [mm] *)
    rAlarm_DancerPos_Lim_L                 : REAL := -12.00;     (* Low Advisory Limit [mm] *)
    rAlarm_DancerPos_Lim_H                 : REAL := 12.00;     (* High Advisory Limit [mm] *)
    rAlarm_DancerPos_Lim_HH                : REAL := 18.00;     (* High-High Trip Limit [mm] *)
    rAlarm_DancerPos_Deadband              : REAL := 1.00;     (* Clearance Hysteresis Deadband [mm] *)
    rAlarm_DancerPos_Debounce_s            : REAL := 0.080;   (* Trip Persistence Debounce Filter Time [s] *)
    rAlarm_DancerPos_Timer_LL              : REAL := 0.0;     (* Elapsed Debounce Counter Low-Low [s] *)
    rAlarm_DancerPos_Timer_L               : REAL := 0.0;     (* Elapsed Debounce Counter Low [s] *)
    rAlarm_DancerPos_Timer_H               : REAL := 0.0;     (* Elapsed Debounce Counter High [s] *)
    rAlarm_DancerPos_Timer_HH              : REAL := 0.0;     (* Elapsed Debounce Counter High-High [s] *)
    bAlarm_DancerPos_Active_LL             : BOOL := FALSE;   (* Qualified Latched Trip Condition Low-Low *)
    bAlarm_DancerPos_Active_L              : BOOL := FALSE;   (* Qualified Advisory Condition Low *)
    bAlarm_DancerPos_Active_H              : BOOL := FALSE;   (* Qualified Advisory Condition High *)
    bAlarm_DancerPos_Active_HH             : BOOL := FALSE;   (* Qualified Latched Trip Condition High-High *)
    bAlarm_DancerPos_Ack_LL                : BOOL := FALSE;   (* Operator Acknowledged Flag Low-Low *)
    bAlarm_DancerPos_Ack_L                 : BOOL := FALSE;   (* Operator Acknowledged Flag Low *)
    bAlarm_DancerPos_Ack_H                 : BOOL := FALSE;   (* Operator Acknowledged Flag High *)
    bAlarm_DancerPos_Ack_HH                : BOOL := FALSE;   (* Operator Acknowledged Flag High-High *)
    bAlarm_DancerPos_Shelved               : BOOL := FALSE;   (* Maintenance Suppressed / Shelved Bypass Flag *)

    (* --- Alarm Set: AnodeOverhang (Anode Sheet Lateral Edge Overhang [um]) --- *)
    rAlarm_AnodeOverhang_Lim_LL                : REAL := -150.00;     (* Low-Low Trip Limit [um] *)
    rAlarm_AnodeOverhang_Lim_L                 : REAL := -90.00;     (* Low Advisory Limit [um] *)
    rAlarm_AnodeOverhang_Lim_H                 : REAL := 90.00;     (* High Advisory Limit [um] *)
    rAlarm_AnodeOverhang_Lim_HH                : REAL := 150.00;     (* High-High Trip Limit [um] *)
    rAlarm_AnodeOverhang_Deadband              : REAL := 10.00;     (* Clearance Hysteresis Deadband [um] *)
    rAlarm_AnodeOverhang_Debounce_s            : REAL := 0.080;   (* Trip Persistence Debounce Filter Time [s] *)
    rAlarm_AnodeOverhang_Timer_LL              : REAL := 0.0;     (* Elapsed Debounce Counter Low-Low [s] *)
    rAlarm_AnodeOverhang_Timer_L               : REAL := 0.0;     (* Elapsed Debounce Counter Low [s] *)
    rAlarm_AnodeOverhang_Timer_H               : REAL := 0.0;     (* Elapsed Debounce Counter High [s] *)
    rAlarm_AnodeOverhang_Timer_HH              : REAL := 0.0;     (* Elapsed Debounce Counter High-High [s] *)
    bAlarm_AnodeOverhang_Active_LL             : BOOL := FALSE;   (* Qualified Latched Trip Condition Low-Low *)
    bAlarm_AnodeOverhang_Active_L              : BOOL := FALSE;   (* Qualified Advisory Condition Low *)
    bAlarm_AnodeOverhang_Active_H              : BOOL := FALSE;   (* Qualified Advisory Condition High *)
    bAlarm_AnodeOverhang_Active_HH             : BOOL := FALSE;   (* Qualified Latched Trip Condition High-High *)
    bAlarm_AnodeOverhang_Ack_LL                : BOOL := FALSE;   (* Operator Acknowledged Flag Low-Low *)
    bAlarm_AnodeOverhang_Ack_L                 : BOOL := FALSE;   (* Operator Acknowledged Flag Low *)
    bAlarm_AnodeOverhang_Ack_H                 : BOOL := FALSE;   (* Operator Acknowledged Flag High *)
    bAlarm_AnodeOverhang_Ack_HH                : BOOL := FALSE;   (* Operator Acknowledged Flag High-High *)
    bAlarm_AnodeOverhang_Shelved               : BOOL := FALSE;   (* Maintenance Suppressed / Shelved Bypass Flag *)

    (* --- Alarm Set: CathodeOverhang (Cathode Sheet Lateral Edge Overhang [um]) --- *)
    rAlarm_CathodeOverhang_Lim_LL                : REAL := -140.00;     (* Low-Low Trip Limit [um] *)
    rAlarm_CathodeOverhang_Lim_L                 : REAL := -85.00;     (* Low Advisory Limit [um] *)
    rAlarm_CathodeOverhang_Lim_H                 : REAL := 85.00;     (* High Advisory Limit [um] *)
    rAlarm_CathodeOverhang_Lim_HH                : REAL := 140.00;     (* High-High Trip Limit [um] *)
    rAlarm_CathodeOverhang_Deadband              : REAL := 10.00;     (* Clearance Hysteresis Deadband [um] *)
    rAlarm_CathodeOverhang_Debounce_s            : REAL := 0.080;   (* Trip Persistence Debounce Filter Time [s] *)
    rAlarm_CathodeOverhang_Timer_LL              : REAL := 0.0;     (* Elapsed Debounce Counter Low-Low [s] *)
    rAlarm_CathodeOverhang_Timer_L               : REAL := 0.0;     (* Elapsed Debounce Counter Low [s] *)
    rAlarm_CathodeOverhang_Timer_H               : REAL := 0.0;     (* Elapsed Debounce Counter High [s] *)
    rAlarm_CathodeOverhang_Timer_HH              : REAL := 0.0;     (* Elapsed Debounce Counter High-High [s] *)
    bAlarm_CathodeOverhang_Active_LL             : BOOL := FALSE;   (* Qualified Latched Trip Condition Low-Low *)
    bAlarm_CathodeOverhang_Active_L              : BOOL := FALSE;   (* Qualified Advisory Condition Low *)
    bAlarm_CathodeOverhang_Active_H              : BOOL := FALSE;   (* Qualified Advisory Condition High *)
    bAlarm_CathodeOverhang_Active_HH             : BOOL := FALSE;   (* Qualified Latched Trip Condition High-High *)
    bAlarm_CathodeOverhang_Ack_LL                : BOOL := FALSE;   (* Operator Acknowledged Flag Low-Low *)
    bAlarm_CathodeOverhang_Ack_L                 : BOOL := FALSE;   (* Operator Acknowledged Flag Low *)
    bAlarm_CathodeOverhang_Ack_H                 : BOOL := FALSE;   (* Operator Acknowledged Flag High *)
    bAlarm_CathodeOverhang_Ack_HH                : BOOL := FALSE;   (* Operator Acknowledged Flag High-High *)
    bAlarm_CathodeOverhang_Shelved               : BOOL := FALSE;   (* Maintenance Suppressed / Shelved Bypass Flag *)

    (* --- Alarm Set: PressForce (Stack Compaction Bar Clamping Force [kN]) --- *)
    rAlarm_PressForce_Lim_LL                : REAL := 1.80;     (* Low-Low Trip Limit [kN] *)
    rAlarm_PressForce_Lim_L                 : REAL := 2.60;     (* Low Advisory Limit [kN] *)
    rAlarm_PressForce_Lim_H                 : REAL := 7.80;     (* High Advisory Limit [kN] *)
    rAlarm_PressForce_Lim_HH                : REAL := 8.80;     (* High-High Trip Limit [kN] *)
    rAlarm_PressForce_Deadband              : REAL := 0.30;     (* Clearance Hysteresis Deadband [kN] *)
    rAlarm_PressForce_Debounce_s            : REAL := 0.080;   (* Trip Persistence Debounce Filter Time [s] *)
    rAlarm_PressForce_Timer_LL              : REAL := 0.0;     (* Elapsed Debounce Counter Low-Low [s] *)
    rAlarm_PressForce_Timer_L               : REAL := 0.0;     (* Elapsed Debounce Counter Low [s] *)
    rAlarm_PressForce_Timer_H               : REAL := 0.0;     (* Elapsed Debounce Counter High [s] *)
    rAlarm_PressForce_Timer_HH              : REAL := 0.0;     (* Elapsed Debounce Counter High-High [s] *)
    bAlarm_PressForce_Active_LL             : BOOL := FALSE;   (* Qualified Latched Trip Condition Low-Low *)
    bAlarm_PressForce_Active_L              : BOOL := FALSE;   (* Qualified Advisory Condition Low *)
    bAlarm_PressForce_Active_H              : BOOL := FALSE;   (* Qualified Advisory Condition High *)
    bAlarm_PressForce_Active_HH             : BOOL := FALSE;   (* Qualified Latched Trip Condition High-High *)
    bAlarm_PressForce_Ack_LL                : BOOL := FALSE;   (* Operator Acknowledged Flag Low-Low *)
    bAlarm_PressForce_Ack_L                 : BOOL := FALSE;   (* Operator Acknowledged Flag Low *)
    bAlarm_PressForce_Ack_H                 : BOOL := FALSE;   (* Operator Acknowledged Flag High *)
    bAlarm_PressForce_Ack_HH                : BOOL := FALSE;   (* Operator Acknowledged Flag High-High *)
    bAlarm_PressForce_Shelved               : BOOL := FALSE;   (* Maintenance Suppressed / Shelved Bypass Flag *)

    (* --- Alarm Set: StackThickness (Cell Stack Finished Thickness Deviation [um]) --- *)
    rAlarm_StackThickness_Lim_LL                : REAL := -350.00;     (* Low-Low Trip Limit [um] *)
    rAlarm_StackThickness_Lim_L                 : REAL := -200.00;     (* Low Advisory Limit [um] *)
    rAlarm_StackThickness_Lim_H                 : REAL := 200.00;     (* High Advisory Limit [um] *)
    rAlarm_StackThickness_Lim_HH                : REAL := 350.00;     (* High-High Trip Limit [um] *)
    rAlarm_StackThickness_Deadband              : REAL := 25.00;     (* Clearance Hysteresis Deadband [um] *)
    rAlarm_StackThickness_Debounce_s            : REAL := 0.080;   (* Trip Persistence Debounce Filter Time [s] *)
    rAlarm_StackThickness_Timer_LL              : REAL := 0.0;     (* Elapsed Debounce Counter Low-Low [s] *)
    rAlarm_StackThickness_Timer_L               : REAL := 0.0;     (* Elapsed Debounce Counter Low [s] *)
    rAlarm_StackThickness_Timer_H               : REAL := 0.0;     (* Elapsed Debounce Counter High [s] *)
    rAlarm_StackThickness_Timer_HH              : REAL := 0.0;     (* Elapsed Debounce Counter High-High [s] *)
    bAlarm_StackThickness_Active_LL             : BOOL := FALSE;   (* Qualified Latched Trip Condition Low-Low *)
    bAlarm_StackThickness_Active_L              : BOOL := FALSE;   (* Qualified Advisory Condition Low *)
    bAlarm_StackThickness_Active_H              : BOOL := FALSE;   (* Qualified Advisory Condition High *)
    bAlarm_StackThickness_Active_HH             : BOOL := FALSE;   (* Qualified Latched Trip Condition High-High *)
    bAlarm_StackThickness_Ack_LL                : BOOL := FALSE;   (* Operator Acknowledged Flag Low-Low *)
    bAlarm_StackThickness_Ack_L                 : BOOL := FALSE;   (* Operator Acknowledged Flag Low *)
    bAlarm_StackThickness_Ack_H                 : BOOL := FALSE;   (* Operator Acknowledged Flag High *)
    bAlarm_StackThickness_Ack_HH                : BOOL := FALSE;   (* Operator Acknowledged Flag High-High *)
    bAlarm_StackThickness_Shelved               : BOOL := FALSE;   (* Maintenance Suppressed / Shelved Bypass Flag *)

    (* --- Alarm Set: TackEnergy (Ultrasonic Tab Tacking Acoustic Energy [J]) --- *)
    rAlarm_TackEnergy_Lim_LL                : REAL := 60.00;     (* Low-Low Trip Limit [J] *)
    rAlarm_TackEnergy_Lim_L                 : REAL := 90.00;     (* Low Advisory Limit [J] *)
    rAlarm_TackEnergy_Lim_H                 : REAL := 280.00;     (* High Advisory Limit [J] *)
    rAlarm_TackEnergy_Lim_HH                : REAL := 340.00;     (* High-High Trip Limit [J] *)
    rAlarm_TackEnergy_Deadband              : REAL := 10.00;     (* Clearance Hysteresis Deadband [J] *)
    rAlarm_TackEnergy_Debounce_s            : REAL := 0.080;   (* Trip Persistence Debounce Filter Time [s] *)
    rAlarm_TackEnergy_Timer_LL              : REAL := 0.0;     (* Elapsed Debounce Counter Low-Low [s] *)
    rAlarm_TackEnergy_Timer_L               : REAL := 0.0;     (* Elapsed Debounce Counter Low [s] *)
    rAlarm_TackEnergy_Timer_H               : REAL := 0.0;     (* Elapsed Debounce Counter High [s] *)
    rAlarm_TackEnergy_Timer_HH              : REAL := 0.0;     (* Elapsed Debounce Counter High-High [s] *)
    bAlarm_TackEnergy_Active_LL             : BOOL := FALSE;   (* Qualified Latched Trip Condition Low-Low *)
    bAlarm_TackEnergy_Active_L              : BOOL := FALSE;   (* Qualified Advisory Condition Low *)
    bAlarm_TackEnergy_Active_H              : BOOL := FALSE;   (* Qualified Advisory Condition High *)
    bAlarm_TackEnergy_Active_HH             : BOOL := FALSE;   (* Qualified Latched Trip Condition High-High *)
    bAlarm_TackEnergy_Ack_LL                : BOOL := FALSE;   (* Operator Acknowledged Flag Low-Low *)
    bAlarm_TackEnergy_Ack_L                 : BOOL := FALSE;   (* Operator Acknowledged Flag Low *)
    bAlarm_TackEnergy_Ack_H                 : BOOL := FALSE;   (* Operator Acknowledged Flag High *)
    bAlarm_TackEnergy_Ack_HH                : BOOL := FALSE;   (* Operator Acknowledged Flag High-High *)
    bAlarm_TackEnergy_Shelved               : BOOL := FALSE;   (* Maintenance Suppressed / Shelved Bypass Flag *)

    (* --- Alarm Set: SonotrodeTemp (Ultrasonic Horn Sonotrode IR Temperature [deg C]) --- *)
    rAlarm_SonotrodeTemp_Lim_LL                : REAL := 10.00;     (* Low-Low Trip Limit [deg C] *)
    rAlarm_SonotrodeTemp_Lim_L                 : REAL := 18.00;     (* Low Advisory Limit [deg C] *)
    rAlarm_SonotrodeTemp_Lim_H                 : REAL := 75.00;     (* High Advisory Limit [deg C] *)
    rAlarm_SonotrodeTemp_Lim_HH                : REAL := 95.00;     (* High-High Trip Limit [deg C] *)
    rAlarm_SonotrodeTemp_Deadband              : REAL := 3.00;     (* Clearance Hysteresis Deadband [deg C] *)
    rAlarm_SonotrodeTemp_Debounce_s            : REAL := 0.080;   (* Trip Persistence Debounce Filter Time [s] *)
    rAlarm_SonotrodeTemp_Timer_LL              : REAL := 0.0;     (* Elapsed Debounce Counter Low-Low [s] *)
    rAlarm_SonotrodeTemp_Timer_L               : REAL := 0.0;     (* Elapsed Debounce Counter Low [s] *)
    rAlarm_SonotrodeTemp_Timer_H               : REAL := 0.0;     (* Elapsed Debounce Counter High [s] *)
    rAlarm_SonotrodeTemp_Timer_HH              : REAL := 0.0;     (* Elapsed Debounce Counter High-High [s] *)
    bAlarm_SonotrodeTemp_Active_LL             : BOOL := FALSE;   (* Qualified Latched Trip Condition Low-Low *)
    bAlarm_SonotrodeTemp_Active_L              : BOOL := FALSE;   (* Qualified Advisory Condition Low *)
    bAlarm_SonotrodeTemp_Active_H              : BOOL := FALSE;   (* Qualified Advisory Condition High *)
    bAlarm_SonotrodeTemp_Active_HH             : BOOL := FALSE;   (* Qualified Latched Trip Condition High-High *)
    bAlarm_SonotrodeTemp_Ack_LL                : BOOL := FALSE;   (* Operator Acknowledged Flag Low-Low *)
    bAlarm_SonotrodeTemp_Ack_L                 : BOOL := FALSE;   (* Operator Acknowledged Flag Low *)
    bAlarm_SonotrodeTemp_Ack_H                 : BOOL := FALSE;   (* Operator Acknowledged Flag High *)
    bAlarm_SonotrodeTemp_Ack_HH                : BOOL := FALSE;   (* Operator Acknowledged Flag High-High *)
    bAlarm_SonotrodeTemp_Shelved               : BOOL := FALSE;   (* Maintenance Suppressed / Shelved Bypass Flag *)

    (* --- Alarm Set: MotorTemp (Linear Motor Stator Direct-Drive Winding Temp [deg C]) --- *)
    rAlarm_MotorTemp_Lim_LL                : REAL := 15.00;     (* Low-Low Trip Limit [deg C] *)
    rAlarm_MotorTemp_Lim_L                 : REAL := 22.00;     (* Low Advisory Limit [deg C] *)
    rAlarm_MotorTemp_Lim_H                 : REAL := 80.00;     (* High Advisory Limit [deg C] *)
    rAlarm_MotorTemp_Lim_HH                : REAL := 105.00;     (* High-High Trip Limit [deg C] *)
    rAlarm_MotorTemp_Deadband              : REAL := 4.00;     (* Clearance Hysteresis Deadband [deg C] *)
    rAlarm_MotorTemp_Debounce_s            : REAL := 0.080;   (* Trip Persistence Debounce Filter Time [s] *)
    rAlarm_MotorTemp_Timer_LL              : REAL := 0.0;     (* Elapsed Debounce Counter Low-Low [s] *)
    rAlarm_MotorTemp_Timer_L               : REAL := 0.0;     (* Elapsed Debounce Counter Low [s] *)
    rAlarm_MotorTemp_Timer_H               : REAL := 0.0;     (* Elapsed Debounce Counter High [s] *)
    rAlarm_MotorTemp_Timer_HH              : REAL := 0.0;     (* Elapsed Debounce Counter High-High [s] *)
    bAlarm_MotorTemp_Active_LL             : BOOL := FALSE;   (* Qualified Latched Trip Condition Low-Low *)
    bAlarm_MotorTemp_Active_L              : BOOL := FALSE;   (* Qualified Advisory Condition Low *)
    bAlarm_MotorTemp_Active_H              : BOOL := FALSE;   (* Qualified Advisory Condition High *)
    bAlarm_MotorTemp_Active_HH             : BOOL := FALSE;   (* Qualified Latched Trip Condition High-High *)
    bAlarm_MotorTemp_Ack_LL                : BOOL := FALSE;   (* Operator Acknowledged Flag Low-Low *)
    bAlarm_MotorTemp_Ack_L                 : BOOL := FALSE;   (* Operator Acknowledged Flag Low *)
    bAlarm_MotorTemp_Ack_H                 : BOOL := FALSE;   (* Operator Acknowledged Flag High *)
    bAlarm_MotorTemp_Ack_HH                : BOOL := FALSE;   (* Operator Acknowledged Flag High-High *)
    bAlarm_MotorTemp_Shelved               : BOOL := FALSE;   (* Maintenance Suppressed / Shelved Bypass Flag *)

    (* --- Alarm Set: VacuumLevel (Vacuum Suction Gripper Header Vacuum Level [mbar]) --- *)
    rAlarm_VacuumLevel_Lim_LL                : REAL := -880.00;     (* Low-Low Trip Limit [mbar] *)
    rAlarm_VacuumLevel_Lim_L                 : REAL := -780.00;     (* Low Advisory Limit [mbar] *)
    rAlarm_VacuumLevel_Lim_H                 : REAL := -350.00;     (* High Advisory Limit [mbar] *)
    rAlarm_VacuumLevel_Lim_HH                : REAL := -220.00;     (* High-High Trip Limit [mbar] *)
    rAlarm_VacuumLevel_Deadband              : REAL := 30.00;     (* Clearance Hysteresis Deadband [mbar] *)
    rAlarm_VacuumLevel_Debounce_s            : REAL := 0.080;   (* Trip Persistence Debounce Filter Time [s] *)
    rAlarm_VacuumLevel_Timer_LL              : REAL := 0.0;     (* Elapsed Debounce Counter Low-Low [s] *)
    rAlarm_VacuumLevel_Timer_L               : REAL := 0.0;     (* Elapsed Debounce Counter Low [s] *)
    rAlarm_VacuumLevel_Timer_H               : REAL := 0.0;     (* Elapsed Debounce Counter High [s] *)
    rAlarm_VacuumLevel_Timer_HH              : REAL := 0.0;     (* Elapsed Debounce Counter High-High [s] *)
    bAlarm_VacuumLevel_Active_LL             : BOOL := FALSE;   (* Qualified Latched Trip Condition Low-Low *)
    bAlarm_VacuumLevel_Active_L              : BOOL := FALSE;   (* Qualified Advisory Condition Low *)
    bAlarm_VacuumLevel_Active_H              : BOOL := FALSE;   (* Qualified Advisory Condition High *)
    bAlarm_VacuumLevel_Active_HH             : BOOL := FALSE;   (* Qualified Latched Trip Condition High-High *)
    bAlarm_VacuumLevel_Ack_LL                : BOOL := FALSE;   (* Operator Acknowledged Flag Low-Low *)
    bAlarm_VacuumLevel_Ack_L                 : BOOL := FALSE;   (* Operator Acknowledged Flag Low *)
    bAlarm_VacuumLevel_Ack_H                 : BOOL := FALSE;   (* Operator Acknowledged Flag High *)
    bAlarm_VacuumLevel_Ack_HH                : BOOL := FALSE;   (* Operator Acknowledged Flag High-High *)
    bAlarm_VacuumLevel_Shelved               : BOOL := FALSE;   (* Maintenance Suppressed / Shelved Bypass Flag *)

    (* ========================================================================================= *)
    (* ISO 13849-1 CATEGORY 4 / PL e SAFETY HARDWARE CROSS-MONITORING & INTERLOCK REGISTERS      *)
    (* ========================================================================================= *)
    rSafety_EStop_DiscrepTimer_s        : REAL := 0.0;     (* Dual-Channel E-Stop Contact Discrepancy Timer [s] *)
    rSafety_LightCurtain_DiscrepTimer_s : REAL := 0.0;     (* Optical OSSD1/2 Channel Discrepancy Timer [s] *)
    rSafety_GuardDoor_DiscrepTimer_s    : REAL := 0.0;     (* Access Interlock Door Contact Discrepancy Timer [s] *)
    rSafety_PneumaticDump_EDMTimer_s    : REAL := 0.0;     (* Safety Dump Valve Spool Movement Feedback EDM Timer [s] *)
    rSafety_ServoSTO_EDMTimer_s         : REAL := 0.0;     (* Linear Motor Safe Torque Off (STO) Feedback EDM Timer [s] *)
    rSafety_UltrasonicEDMTimer_s        : REAL := 0.0;     (* Ultrasonic Generator Safety Cutoff Relay Feedback Timer [s] *)
    bSafety_EStop_DiscrepFault          : BOOL := FALSE;   (* E-Stop Channel Discrepancy Latched Fault *)
    bSafety_LightCurtain_DiscrepFault   : BOOL := FALSE;   (* Light Curtain OSSD Discrepancy Latched Fault *)
    bSafety_GuardDoor_DiscrepFault      : BOOL := FALSE;   (* Guard Door Contact Discrepancy Latched Fault *)
    bSafety_PneumaticDump_EDMFault      : BOOL := FALSE;   (* Pneumatic Dump Valve Spool Mismatch Latched Fault *)
    bSafety_ServoSTO_EDMFault           : BOOL := FALSE;   (* Servo STO Internal Feedback Mismatch Latched Fault *)
    bSafety_UltrasonicEDMFault          : BOOL := FALSE;   (* Ultrasonic Safety Cutoff Relay Feedback Latched Fault *)
    bSafety_Tripped_Latched             : BOOL := FALSE;   (* Master Safety Shutdown Latched Trip State *)
    bSafety_ManualReset_Required        : BOOL := FALSE;   (* Manual HMI Pushbutton Safety Reset Acknowledgment Required *)

    (* ========================================================================================= *)
    (* STATISTICAL PROCESS CONTROL (SPC) ROLLING 50-CELL QUALITY BUFFERS (Cp, Cpk INDICES)       *)
    (* ========================================================================================= *)
    (* --- SPC Rolling Buffer Thickness: Stack Finished Height [um] --- *)
    iSPC_Thickness_Index                 : INT := 1;        (* Circular Buffer Write Pointer [1..50] *)
    iSPC_Thickness_Count                 : INT := 0;        (* Valid Stored Quality Samples Count [0..50] *)
    rSPC_Thickness_Sum                   : REAL := 0.0;     (* Running Linear Sum of Stored Samples *)
    rSPC_Thickness_SumSq                 : REAL := 0.0;     (* Running Sum of Squared Deviations *)
    rSPC_Thickness_Mean                  : REAL := 0.0;     (* Statistical Process Mean Sample Metric mu *)
    rSPC_Thickness_Variance              : REAL := 0.0;     (* Statistical Sample Variance sigma^2 *)
    rSPC_Thickness_StdDev                : REAL := 0.0;     (* Statistical Sample Standard Deviation sigma *)
    rSPC_Thickness_USL                   : REAL := 0.0;     (* Upper Specification Limit (USL) *)
    rSPC_Thickness_LSL                   : REAL := 0.0;     (* Lower Specification Limit (LSL) *)
    rSPC_Thickness_Cp                    : REAL := 0.0;     (* Statistical Process Capability Index Cp *)
    rSPC_Thickness_Cpk                   : REAL := 0.0;     (* Statistical Process Capability Index Cpk *)
    rSPC_Thickness_Buf_01                : REAL := 0.0;     (* Circular Buffer Sample Entry [1] *)
    rSPC_Thickness_Buf_02                : REAL := 0.0;     (* Circular Buffer Sample Entry [2] *)
    rSPC_Thickness_Buf_03                : REAL := 0.0;     (* Circular Buffer Sample Entry [3] *)
    rSPC_Thickness_Buf_04                : REAL := 0.0;     (* Circular Buffer Sample Entry [4] *)
    rSPC_Thickness_Buf_05                : REAL := 0.0;     (* Circular Buffer Sample Entry [5] *)
    rSPC_Thickness_Buf_06                : REAL := 0.0;     (* Circular Buffer Sample Entry [6] *)
    rSPC_Thickness_Buf_07                : REAL := 0.0;     (* Circular Buffer Sample Entry [7] *)
    rSPC_Thickness_Buf_08                : REAL := 0.0;     (* Circular Buffer Sample Entry [8] *)
    rSPC_Thickness_Buf_09                : REAL := 0.0;     (* Circular Buffer Sample Entry [9] *)
    rSPC_Thickness_Buf_10                : REAL := 0.0;     (* Circular Buffer Sample Entry [10] *)
    rSPC_Thickness_Buf_11                : REAL := 0.0;     (* Circular Buffer Sample Entry [11] *)
    rSPC_Thickness_Buf_12                : REAL := 0.0;     (* Circular Buffer Sample Entry [12] *)
    rSPC_Thickness_Buf_13                : REAL := 0.0;     (* Circular Buffer Sample Entry [13] *)
    rSPC_Thickness_Buf_14                : REAL := 0.0;     (* Circular Buffer Sample Entry [14] *)
    rSPC_Thickness_Buf_15                : REAL := 0.0;     (* Circular Buffer Sample Entry [15] *)
    rSPC_Thickness_Buf_16                : REAL := 0.0;     (* Circular Buffer Sample Entry [16] *)
    rSPC_Thickness_Buf_17                : REAL := 0.0;     (* Circular Buffer Sample Entry [17] *)
    rSPC_Thickness_Buf_18                : REAL := 0.0;     (* Circular Buffer Sample Entry [18] *)
    rSPC_Thickness_Buf_19                : REAL := 0.0;     (* Circular Buffer Sample Entry [19] *)
    rSPC_Thickness_Buf_20                : REAL := 0.0;     (* Circular Buffer Sample Entry [20] *)
    rSPC_Thickness_Buf_21                : REAL := 0.0;     (* Circular Buffer Sample Entry [21] *)
    rSPC_Thickness_Buf_22                : REAL := 0.0;     (* Circular Buffer Sample Entry [22] *)
    rSPC_Thickness_Buf_23                : REAL := 0.0;     (* Circular Buffer Sample Entry [23] *)
    rSPC_Thickness_Buf_24                : REAL := 0.0;     (* Circular Buffer Sample Entry [24] *)
    rSPC_Thickness_Buf_25                : REAL := 0.0;     (* Circular Buffer Sample Entry [25] *)
    rSPC_Thickness_Buf_26                : REAL := 0.0;     (* Circular Buffer Sample Entry [26] *)
    rSPC_Thickness_Buf_27                : REAL := 0.0;     (* Circular Buffer Sample Entry [27] *)
    rSPC_Thickness_Buf_28                : REAL := 0.0;     (* Circular Buffer Sample Entry [28] *)
    rSPC_Thickness_Buf_29                : REAL := 0.0;     (* Circular Buffer Sample Entry [29] *)
    rSPC_Thickness_Buf_30                : REAL := 0.0;     (* Circular Buffer Sample Entry [30] *)
    rSPC_Thickness_Buf_31                : REAL := 0.0;     (* Circular Buffer Sample Entry [31] *)
    rSPC_Thickness_Buf_32                : REAL := 0.0;     (* Circular Buffer Sample Entry [32] *)
    rSPC_Thickness_Buf_33                : REAL := 0.0;     (* Circular Buffer Sample Entry [33] *)
    rSPC_Thickness_Buf_34                : REAL := 0.0;     (* Circular Buffer Sample Entry [34] *)
    rSPC_Thickness_Buf_35                : REAL := 0.0;     (* Circular Buffer Sample Entry [35] *)
    rSPC_Thickness_Buf_36                : REAL := 0.0;     (* Circular Buffer Sample Entry [36] *)
    rSPC_Thickness_Buf_37                : REAL := 0.0;     (* Circular Buffer Sample Entry [37] *)
    rSPC_Thickness_Buf_38                : REAL := 0.0;     (* Circular Buffer Sample Entry [38] *)
    rSPC_Thickness_Buf_39                : REAL := 0.0;     (* Circular Buffer Sample Entry [39] *)
    rSPC_Thickness_Buf_40                : REAL := 0.0;     (* Circular Buffer Sample Entry [40] *)
    rSPC_Thickness_Buf_41                : REAL := 0.0;     (* Circular Buffer Sample Entry [41] *)
    rSPC_Thickness_Buf_42                : REAL := 0.0;     (* Circular Buffer Sample Entry [42] *)
    rSPC_Thickness_Buf_43                : REAL := 0.0;     (* Circular Buffer Sample Entry [43] *)
    rSPC_Thickness_Buf_44                : REAL := 0.0;     (* Circular Buffer Sample Entry [44] *)
    rSPC_Thickness_Buf_45                : REAL := 0.0;     (* Circular Buffer Sample Entry [45] *)
    rSPC_Thickness_Buf_46                : REAL := 0.0;     (* Circular Buffer Sample Entry [46] *)
    rSPC_Thickness_Buf_47                : REAL := 0.0;     (* Circular Buffer Sample Entry [47] *)
    rSPC_Thickness_Buf_48                : REAL := 0.0;     (* Circular Buffer Sample Entry [48] *)
    rSPC_Thickness_Buf_49                : REAL := 0.0;     (* Circular Buffer Sample Entry [49] *)
    rSPC_Thickness_Buf_50                : REAL := 0.0;     (* Circular Buffer Sample Entry [50] *)

    (* --- SPC Rolling Buffer Overhang: Anode-to-Cathode Overhang Margin [um] --- *)
    iSPC_Overhang_Index                 : INT := 1;        (* Circular Buffer Write Pointer [1..50] *)
    iSPC_Overhang_Count                 : INT := 0;        (* Valid Stored Quality Samples Count [0..50] *)
    rSPC_Overhang_Sum                   : REAL := 0.0;     (* Running Linear Sum of Stored Samples *)
    rSPC_Overhang_SumSq                 : REAL := 0.0;     (* Running Sum of Squared Deviations *)
    rSPC_Overhang_Mean                  : REAL := 0.0;     (* Statistical Process Mean Sample Metric mu *)
    rSPC_Overhang_Variance              : REAL := 0.0;     (* Statistical Sample Variance sigma^2 *)
    rSPC_Overhang_StdDev                : REAL := 0.0;     (* Statistical Sample Standard Deviation sigma *)
    rSPC_Overhang_USL                   : REAL := 0.0;     (* Upper Specification Limit (USL) *)
    rSPC_Overhang_LSL                   : REAL := 0.0;     (* Lower Specification Limit (LSL) *)
    rSPC_Overhang_Cp                    : REAL := 0.0;     (* Statistical Process Capability Index Cp *)
    rSPC_Overhang_Cpk                   : REAL := 0.0;     (* Statistical Process Capability Index Cpk *)
    rSPC_Overhang_Buf_01                : REAL := 0.0;     (* Circular Buffer Sample Entry [1] *)
    rSPC_Overhang_Buf_02                : REAL := 0.0;     (* Circular Buffer Sample Entry [2] *)
    rSPC_Overhang_Buf_03                : REAL := 0.0;     (* Circular Buffer Sample Entry [3] *)
    rSPC_Overhang_Buf_04                : REAL := 0.0;     (* Circular Buffer Sample Entry [4] *)
    rSPC_Overhang_Buf_05                : REAL := 0.0;     (* Circular Buffer Sample Entry [5] *)
    rSPC_Overhang_Buf_06                : REAL := 0.0;     (* Circular Buffer Sample Entry [6] *)
    rSPC_Overhang_Buf_07                : REAL := 0.0;     (* Circular Buffer Sample Entry [7] *)
    rSPC_Overhang_Buf_08                : REAL := 0.0;     (* Circular Buffer Sample Entry [8] *)
    rSPC_Overhang_Buf_09                : REAL := 0.0;     (* Circular Buffer Sample Entry [9] *)
    rSPC_Overhang_Buf_10                : REAL := 0.0;     (* Circular Buffer Sample Entry [10] *)
    rSPC_Overhang_Buf_11                : REAL := 0.0;     (* Circular Buffer Sample Entry [11] *)
    rSPC_Overhang_Buf_12                : REAL := 0.0;     (* Circular Buffer Sample Entry [12] *)
    rSPC_Overhang_Buf_13                : REAL := 0.0;     (* Circular Buffer Sample Entry [13] *)
    rSPC_Overhang_Buf_14                : REAL := 0.0;     (* Circular Buffer Sample Entry [14] *)
    rSPC_Overhang_Buf_15                : REAL := 0.0;     (* Circular Buffer Sample Entry [15] *)
    rSPC_Overhang_Buf_16                : REAL := 0.0;     (* Circular Buffer Sample Entry [16] *)
    rSPC_Overhang_Buf_17                : REAL := 0.0;     (* Circular Buffer Sample Entry [17] *)
    rSPC_Overhang_Buf_18                : REAL := 0.0;     (* Circular Buffer Sample Entry [18] *)
    rSPC_Overhang_Buf_19                : REAL := 0.0;     (* Circular Buffer Sample Entry [19] *)
    rSPC_Overhang_Buf_20                : REAL := 0.0;     (* Circular Buffer Sample Entry [20] *)
    rSPC_Overhang_Buf_21                : REAL := 0.0;     (* Circular Buffer Sample Entry [21] *)
    rSPC_Overhang_Buf_22                : REAL := 0.0;     (* Circular Buffer Sample Entry [22] *)
    rSPC_Overhang_Buf_23                : REAL := 0.0;     (* Circular Buffer Sample Entry [23] *)
    rSPC_Overhang_Buf_24                : REAL := 0.0;     (* Circular Buffer Sample Entry [24] *)
    rSPC_Overhang_Buf_25                : REAL := 0.0;     (* Circular Buffer Sample Entry [25] *)
    rSPC_Overhang_Buf_26                : REAL := 0.0;     (* Circular Buffer Sample Entry [26] *)
    rSPC_Overhang_Buf_27                : REAL := 0.0;     (* Circular Buffer Sample Entry [27] *)
    rSPC_Overhang_Buf_28                : REAL := 0.0;     (* Circular Buffer Sample Entry [28] *)
    rSPC_Overhang_Buf_29                : REAL := 0.0;     (* Circular Buffer Sample Entry [29] *)
    rSPC_Overhang_Buf_30                : REAL := 0.0;     (* Circular Buffer Sample Entry [30] *)
    rSPC_Overhang_Buf_31                : REAL := 0.0;     (* Circular Buffer Sample Entry [31] *)
    rSPC_Overhang_Buf_32                : REAL := 0.0;     (* Circular Buffer Sample Entry [32] *)
    rSPC_Overhang_Buf_33                : REAL := 0.0;     (* Circular Buffer Sample Entry [33] *)
    rSPC_Overhang_Buf_34                : REAL := 0.0;     (* Circular Buffer Sample Entry [34] *)
    rSPC_Overhang_Buf_35                : REAL := 0.0;     (* Circular Buffer Sample Entry [35] *)
    rSPC_Overhang_Buf_36                : REAL := 0.0;     (* Circular Buffer Sample Entry [36] *)
    rSPC_Overhang_Buf_37                : REAL := 0.0;     (* Circular Buffer Sample Entry [37] *)
    rSPC_Overhang_Buf_38                : REAL := 0.0;     (* Circular Buffer Sample Entry [38] *)
    rSPC_Overhang_Buf_39                : REAL := 0.0;     (* Circular Buffer Sample Entry [39] *)
    rSPC_Overhang_Buf_40                : REAL := 0.0;     (* Circular Buffer Sample Entry [40] *)
    rSPC_Overhang_Buf_41                : REAL := 0.0;     (* Circular Buffer Sample Entry [41] *)
    rSPC_Overhang_Buf_42                : REAL := 0.0;     (* Circular Buffer Sample Entry [42] *)
    rSPC_Overhang_Buf_43                : REAL := 0.0;     (* Circular Buffer Sample Entry [43] *)
    rSPC_Overhang_Buf_44                : REAL := 0.0;     (* Circular Buffer Sample Entry [44] *)
    rSPC_Overhang_Buf_45                : REAL := 0.0;     (* Circular Buffer Sample Entry [45] *)
    rSPC_Overhang_Buf_46                : REAL := 0.0;     (* Circular Buffer Sample Entry [46] *)
    rSPC_Overhang_Buf_47                : REAL := 0.0;     (* Circular Buffer Sample Entry [47] *)
    rSPC_Overhang_Buf_48                : REAL := 0.0;     (* Circular Buffer Sample Entry [48] *)
    rSPC_Overhang_Buf_49                : REAL := 0.0;     (* Circular Buffer Sample Entry [49] *)
    rSPC_Overhang_Buf_50                : REAL := 0.0;     (* Circular Buffer Sample Entry [50] *)

    (* --- SPC Rolling Buffer Tension: Separator Film Tension Stability [N] --- *)
    iSPC_Tension_Index                 : INT := 1;        (* Circular Buffer Write Pointer [1..50] *)
    iSPC_Tension_Count                 : INT := 0;        (* Valid Stored Quality Samples Count [0..50] *)
    rSPC_Tension_Sum                   : REAL := 0.0;     (* Running Linear Sum of Stored Samples *)
    rSPC_Tension_SumSq                 : REAL := 0.0;     (* Running Sum of Squared Deviations *)
    rSPC_Tension_Mean                  : REAL := 0.0;     (* Statistical Process Mean Sample Metric mu *)
    rSPC_Tension_Variance              : REAL := 0.0;     (* Statistical Sample Variance sigma^2 *)
    rSPC_Tension_StdDev                : REAL := 0.0;     (* Statistical Sample Standard Deviation sigma *)
    rSPC_Tension_USL                   : REAL := 0.0;     (* Upper Specification Limit (USL) *)
    rSPC_Tension_LSL                   : REAL := 0.0;     (* Lower Specification Limit (LSL) *)
    rSPC_Tension_Cp                    : REAL := 0.0;     (* Statistical Process Capability Index Cp *)
    rSPC_Tension_Cpk                   : REAL := 0.0;     (* Statistical Process Capability Index Cpk *)
    rSPC_Tension_Buf_01                : REAL := 0.0;     (* Circular Buffer Sample Entry [1] *)
    rSPC_Tension_Buf_02                : REAL := 0.0;     (* Circular Buffer Sample Entry [2] *)
    rSPC_Tension_Buf_03                : REAL := 0.0;     (* Circular Buffer Sample Entry [3] *)
    rSPC_Tension_Buf_04                : REAL := 0.0;     (* Circular Buffer Sample Entry [4] *)
    rSPC_Tension_Buf_05                : REAL := 0.0;     (* Circular Buffer Sample Entry [5] *)
    rSPC_Tension_Buf_06                : REAL := 0.0;     (* Circular Buffer Sample Entry [6] *)
    rSPC_Tension_Buf_07                : REAL := 0.0;     (* Circular Buffer Sample Entry [7] *)
    rSPC_Tension_Buf_08                : REAL := 0.0;     (* Circular Buffer Sample Entry [8] *)
    rSPC_Tension_Buf_09                : REAL := 0.0;     (* Circular Buffer Sample Entry [9] *)
    rSPC_Tension_Buf_10                : REAL := 0.0;     (* Circular Buffer Sample Entry [10] *)
    rSPC_Tension_Buf_11                : REAL := 0.0;     (* Circular Buffer Sample Entry [11] *)
    rSPC_Tension_Buf_12                : REAL := 0.0;     (* Circular Buffer Sample Entry [12] *)
    rSPC_Tension_Buf_13                : REAL := 0.0;     (* Circular Buffer Sample Entry [13] *)
    rSPC_Tension_Buf_14                : REAL := 0.0;     (* Circular Buffer Sample Entry [14] *)
    rSPC_Tension_Buf_15                : REAL := 0.0;     (* Circular Buffer Sample Entry [15] *)
    rSPC_Tension_Buf_16                : REAL := 0.0;     (* Circular Buffer Sample Entry [16] *)
    rSPC_Tension_Buf_17                : REAL := 0.0;     (* Circular Buffer Sample Entry [17] *)
    rSPC_Tension_Buf_18                : REAL := 0.0;     (* Circular Buffer Sample Entry [18] *)
    rSPC_Tension_Buf_19                : REAL := 0.0;     (* Circular Buffer Sample Entry [19] *)
    rSPC_Tension_Buf_20                : REAL := 0.0;     (* Circular Buffer Sample Entry [20] *)
    rSPC_Tension_Buf_21                : REAL := 0.0;     (* Circular Buffer Sample Entry [21] *)
    rSPC_Tension_Buf_22                : REAL := 0.0;     (* Circular Buffer Sample Entry [22] *)
    rSPC_Tension_Buf_23                : REAL := 0.0;     (* Circular Buffer Sample Entry [23] *)
    rSPC_Tension_Buf_24                : REAL := 0.0;     (* Circular Buffer Sample Entry [24] *)
    rSPC_Tension_Buf_25                : REAL := 0.0;     (* Circular Buffer Sample Entry [25] *)
    rSPC_Tension_Buf_26                : REAL := 0.0;     (* Circular Buffer Sample Entry [26] *)
    rSPC_Tension_Buf_27                : REAL := 0.0;     (* Circular Buffer Sample Entry [27] *)
    rSPC_Tension_Buf_28                : REAL := 0.0;     (* Circular Buffer Sample Entry [28] *)
    rSPC_Tension_Buf_29                : REAL := 0.0;     (* Circular Buffer Sample Entry [29] *)
    rSPC_Tension_Buf_30                : REAL := 0.0;     (* Circular Buffer Sample Entry [30] *)
    rSPC_Tension_Buf_31                : REAL := 0.0;     (* Circular Buffer Sample Entry [31] *)
    rSPC_Tension_Buf_32                : REAL := 0.0;     (* Circular Buffer Sample Entry [32] *)
    rSPC_Tension_Buf_33                : REAL := 0.0;     (* Circular Buffer Sample Entry [33] *)
    rSPC_Tension_Buf_34                : REAL := 0.0;     (* Circular Buffer Sample Entry [34] *)
    rSPC_Tension_Buf_35                : REAL := 0.0;     (* Circular Buffer Sample Entry [35] *)
    rSPC_Tension_Buf_36                : REAL := 0.0;     (* Circular Buffer Sample Entry [36] *)
    rSPC_Tension_Buf_37                : REAL := 0.0;     (* Circular Buffer Sample Entry [37] *)
    rSPC_Tension_Buf_38                : REAL := 0.0;     (* Circular Buffer Sample Entry [38] *)
    rSPC_Tension_Buf_39                : REAL := 0.0;     (* Circular Buffer Sample Entry [39] *)
    rSPC_Tension_Buf_40                : REAL := 0.0;     (* Circular Buffer Sample Entry [40] *)
    rSPC_Tension_Buf_41                : REAL := 0.0;     (* Circular Buffer Sample Entry [41] *)
    rSPC_Tension_Buf_42                : REAL := 0.0;     (* Circular Buffer Sample Entry [42] *)
    rSPC_Tension_Buf_43                : REAL := 0.0;     (* Circular Buffer Sample Entry [43] *)
    rSPC_Tension_Buf_44                : REAL := 0.0;     (* Circular Buffer Sample Entry [44] *)
    rSPC_Tension_Buf_45                : REAL := 0.0;     (* Circular Buffer Sample Entry [45] *)
    rSPC_Tension_Buf_46                : REAL := 0.0;     (* Circular Buffer Sample Entry [46] *)
    rSPC_Tension_Buf_47                : REAL := 0.0;     (* Circular Buffer Sample Entry [47] *)
    rSPC_Tension_Buf_48                : REAL := 0.0;     (* Circular Buffer Sample Entry [48] *)
    rSPC_Tension_Buf_49                : REAL := 0.0;     (* Circular Buffer Sample Entry [49] *)
    rSPC_Tension_Buf_50                : REAL := 0.0;     (* Circular Buffer Sample Entry [50] *)

    (* --- SPC Rolling Buffer TackEnergy: Ultrasonic Tab Tack Acoustic Energy [J] --- *)
    iSPC_TackEnergy_Index                 : INT := 1;        (* Circular Buffer Write Pointer [1..50] *)
    iSPC_TackEnergy_Count                 : INT := 0;        (* Valid Stored Quality Samples Count [0..50] *)
    rSPC_TackEnergy_Sum                   : REAL := 0.0;     (* Running Linear Sum of Stored Samples *)
    rSPC_TackEnergy_SumSq                 : REAL := 0.0;     (* Running Sum of Squared Deviations *)
    rSPC_TackEnergy_Mean                  : REAL := 0.0;     (* Statistical Process Mean Sample Metric mu *)
    rSPC_TackEnergy_Variance              : REAL := 0.0;     (* Statistical Sample Variance sigma^2 *)
    rSPC_TackEnergy_StdDev                : REAL := 0.0;     (* Statistical Sample Standard Deviation sigma *)
    rSPC_TackEnergy_USL                   : REAL := 0.0;     (* Upper Specification Limit (USL) *)
    rSPC_TackEnergy_LSL                   : REAL := 0.0;     (* Lower Specification Limit (LSL) *)
    rSPC_TackEnergy_Cp                    : REAL := 0.0;     (* Statistical Process Capability Index Cp *)
    rSPC_TackEnergy_Cpk                   : REAL := 0.0;     (* Statistical Process Capability Index Cpk *)
    rSPC_TackEnergy_Buf_01                : REAL := 0.0;     (* Circular Buffer Sample Entry [1] *)
    rSPC_TackEnergy_Buf_02                : REAL := 0.0;     (* Circular Buffer Sample Entry [2] *)
    rSPC_TackEnergy_Buf_03                : REAL := 0.0;     (* Circular Buffer Sample Entry [3] *)
    rSPC_TackEnergy_Buf_04                : REAL := 0.0;     (* Circular Buffer Sample Entry [4] *)
    rSPC_TackEnergy_Buf_05                : REAL := 0.0;     (* Circular Buffer Sample Entry [5] *)
    rSPC_TackEnergy_Buf_06                : REAL := 0.0;     (* Circular Buffer Sample Entry [6] *)
    rSPC_TackEnergy_Buf_07                : REAL := 0.0;     (* Circular Buffer Sample Entry [7] *)
    rSPC_TackEnergy_Buf_08                : REAL := 0.0;     (* Circular Buffer Sample Entry [8] *)
    rSPC_TackEnergy_Buf_09                : REAL := 0.0;     (* Circular Buffer Sample Entry [9] *)
    rSPC_TackEnergy_Buf_10                : REAL := 0.0;     (* Circular Buffer Sample Entry [10] *)
    rSPC_TackEnergy_Buf_11                : REAL := 0.0;     (* Circular Buffer Sample Entry [11] *)
    rSPC_TackEnergy_Buf_12                : REAL := 0.0;     (* Circular Buffer Sample Entry [12] *)
    rSPC_TackEnergy_Buf_13                : REAL := 0.0;     (* Circular Buffer Sample Entry [13] *)
    rSPC_TackEnergy_Buf_14                : REAL := 0.0;     (* Circular Buffer Sample Entry [14] *)
    rSPC_TackEnergy_Buf_15                : REAL := 0.0;     (* Circular Buffer Sample Entry [15] *)
    rSPC_TackEnergy_Buf_16                : REAL := 0.0;     (* Circular Buffer Sample Entry [16] *)
    rSPC_TackEnergy_Buf_17                : REAL := 0.0;     (* Circular Buffer Sample Entry [17] *)
    rSPC_TackEnergy_Buf_18                : REAL := 0.0;     (* Circular Buffer Sample Entry [18] *)
    rSPC_TackEnergy_Buf_19                : REAL := 0.0;     (* Circular Buffer Sample Entry [19] *)
    rSPC_TackEnergy_Buf_20                : REAL := 0.0;     (* Circular Buffer Sample Entry [20] *)
    rSPC_TackEnergy_Buf_21                : REAL := 0.0;     (* Circular Buffer Sample Entry [21] *)
    rSPC_TackEnergy_Buf_22                : REAL := 0.0;     (* Circular Buffer Sample Entry [22] *)
    rSPC_TackEnergy_Buf_23                : REAL := 0.0;     (* Circular Buffer Sample Entry [23] *)
    rSPC_TackEnergy_Buf_24                : REAL := 0.0;     (* Circular Buffer Sample Entry [24] *)
    rSPC_TackEnergy_Buf_25                : REAL := 0.0;     (* Circular Buffer Sample Entry [25] *)
    rSPC_TackEnergy_Buf_26                : REAL := 0.0;     (* Circular Buffer Sample Entry [26] *)
    rSPC_TackEnergy_Buf_27                : REAL := 0.0;     (* Circular Buffer Sample Entry [27] *)
    rSPC_TackEnergy_Buf_28                : REAL := 0.0;     (* Circular Buffer Sample Entry [28] *)
    rSPC_TackEnergy_Buf_29                : REAL := 0.0;     (* Circular Buffer Sample Entry [29] *)
    rSPC_TackEnergy_Buf_30                : REAL := 0.0;     (* Circular Buffer Sample Entry [30] *)
    rSPC_TackEnergy_Buf_31                : REAL := 0.0;     (* Circular Buffer Sample Entry [31] *)
    rSPC_TackEnergy_Buf_32                : REAL := 0.0;     (* Circular Buffer Sample Entry [32] *)
    rSPC_TackEnergy_Buf_33                : REAL := 0.0;     (* Circular Buffer Sample Entry [33] *)
    rSPC_TackEnergy_Buf_34                : REAL := 0.0;     (* Circular Buffer Sample Entry [34] *)
    rSPC_TackEnergy_Buf_35                : REAL := 0.0;     (* Circular Buffer Sample Entry [35] *)
    rSPC_TackEnergy_Buf_36                : REAL := 0.0;     (* Circular Buffer Sample Entry [36] *)
    rSPC_TackEnergy_Buf_37                : REAL := 0.0;     (* Circular Buffer Sample Entry [37] *)
    rSPC_TackEnergy_Buf_38                : REAL := 0.0;     (* Circular Buffer Sample Entry [38] *)
    rSPC_TackEnergy_Buf_39                : REAL := 0.0;     (* Circular Buffer Sample Entry [39] *)
    rSPC_TackEnergy_Buf_40                : REAL := 0.0;     (* Circular Buffer Sample Entry [40] *)
    rSPC_TackEnergy_Buf_41                : REAL := 0.0;     (* Circular Buffer Sample Entry [41] *)
    rSPC_TackEnergy_Buf_42                : REAL := 0.0;     (* Circular Buffer Sample Entry [42] *)
    rSPC_TackEnergy_Buf_43                : REAL := 0.0;     (* Circular Buffer Sample Entry [43] *)
    rSPC_TackEnergy_Buf_44                : REAL := 0.0;     (* Circular Buffer Sample Entry [44] *)
    rSPC_TackEnergy_Buf_45                : REAL := 0.0;     (* Circular Buffer Sample Entry [45] *)
    rSPC_TackEnergy_Buf_46                : REAL := 0.0;     (* Circular Buffer Sample Entry [46] *)
    rSPC_TackEnergy_Buf_47                : REAL := 0.0;     (* Circular Buffer Sample Entry [47] *)
    rSPC_TackEnergy_Buf_48                : REAL := 0.0;     (* Circular Buffer Sample Entry [48] *)
    rSPC_TackEnergy_Buf_49                : REAL := 0.0;     (* Circular Buffer Sample Entry [49] *)
    rSPC_TackEnergy_Buf_50                : REAL := 0.0;     (* Circular Buffer Sample Entry [50] *)

    (* Internal Auxiliary Indices, Iterators & Scratch Registers *)
    iLoop_Horizon                       : INT := 0;        (* MPC Unrolled Horizon Iterator Index *)
    iLoop_State                         : INT := 0;        (* State-Space Matrix Row Iterator Index *)
    iLoop_Control                       : INT := 0;        (* Control Matrix Column Iterator Index *)
    iLoop_SPC                           : INT := 0;        (* Statistical Processing Circular Buffer Index *)
    rAux_SqrtInput                      : REAL := 0.0;     (* Math Square Root Extraction Operand Register *)
    rAux_SqrtResult                     : REAL := 0.0;     (* Math Square Root Result Approximation Register *)
    rAux_NormDiff                       : REAL := 0.0;     (* Sqrt Approximation Convergence Residual *)
    bFirstScan                          : BOOL := TRUE;    (* First Controller Execution Cycle Initializer Flag *)
END_VAR

(* ========================================================================================= *)
(* PHASE 1: MULTI-CHANNEL 2oo3 TMR SENSOR VOTING WITH DISCREPANCY TIMERS & BUMPLESS DEGRADATION*)
(*          Four Primary Industrial Sensor Triads: Tension [N], Dancer [mm], Force [kN],     *)
(*          Stack Thickness Confocal Profiler [mm]                                           *)
(* ========================================================================================= *)

(* ----------------------------------------------------------------------------------------- *)
(* TRIAD: TENSION — Separator Film Longitudinal Web Tension [N] *)
(* ----------------------------------------------------------------------------------------- *)
(* Step 1.1: Digital Low-Pass Filtering & Signal Conditioning *)
IF bFirstScan THEN
    rTMR_Tension_Filt_ChA := rSeparatorTension_Raw_ChA_N;
    bTMR_Tension_ChA_Healthy := TRUE;
    rTMR_Tension_ChA_DiscrepTimer := 0.0;
ELSE
    (* Discrete 1st-Order Low-Pass Filter: Tau = 0.015 s *)
    rTMR_Tension_Filt_ChA := rTMR_Tension_Filt_ChA + (rSampleTime_s / 0.015) * (rSeparatorTension_Raw_ChA_N - rTMR_Tension_Filt_ChA);
END_IF;
IF bFirstScan THEN
    rTMR_Tension_Filt_ChB := rSeparatorTension_Raw_ChB_N;
    bTMR_Tension_ChB_Healthy := TRUE;
    rTMR_Tension_ChB_DiscrepTimer := 0.0;
ELSE
    (* Discrete 1st-Order Low-Pass Filter: Tau = 0.015 s *)
    rTMR_Tension_Filt_ChB := rTMR_Tension_Filt_ChB + (rSampleTime_s / 0.015) * (rSeparatorTension_Raw_ChB_N - rTMR_Tension_Filt_ChB);
END_IF;
IF bFirstScan THEN
    rTMR_Tension_Filt_ChC := rSeparatorTension_Raw_ChC_N;
    bTMR_Tension_ChC_Healthy := TRUE;
    rTMR_Tension_ChC_DiscrepTimer := 0.0;
ELSE
    (* Discrete 1st-Order Low-Pass Filter: Tau = 0.015 s *)
    rTMR_Tension_Filt_ChC := rTMR_Tension_Filt_ChC + (rSampleTime_s / 0.015) * (rSeparatorTension_Raw_ChC_N - rTMR_Tension_Filt_ChC);
END_IF;

(* Step 1.2: Inter-Channel Cross-Deviation Computation *)
rTMR_Tension_DevAB := ABS(rTMR_Tension_Filt_ChA - rTMR_Tension_Filt_ChB);
rTMR_Tension_DevBC := ABS(rTMR_Tension_Filt_ChB - rTMR_Tension_Filt_ChC);
rTMR_Tension_DevCA := ABS(rTMR_Tension_Filt_ChC - rTMR_Tension_Filt_ChA);

(* Step 1.3: Channel Discrepancy Qualification Timers & Fault Isolation *)
(* Channel A Discrepancy Evaluation against Ch B & Ch C *)
IF (rTMR_Tension_DevAB > rTMR_Tension_DevThreshold) AND (rTMR_Tension_DevCA > rTMR_Tension_DevThreshold) THEN
    rTMR_Tension_ChA_DiscrepTimer := rTMR_Tension_ChA_DiscrepTimer + rSampleTime_s;
    IF rTMR_Tension_ChA_DiscrepTimer >= 0.050 THEN
        bTMR_Tension_ChA_Healthy := FALSE; (* Isolate Channel A *)
    END_IF;
ELSE
    rTMR_Tension_ChA_DiscrepTimer := MAX(0.0, rTMR_Tension_ChA_DiscrepTimer - (rSampleTime_s * 2.0));
    IF rTMR_Tension_ChA_DiscrepTimer = 0.0 THEN
        bTMR_Tension_ChA_Healthy := TRUE;
    END_IF;
END_IF;

(* Channel B Discrepancy Evaluation against Ch A & Ch C *)
IF (rTMR_Tension_DevAB > rTMR_Tension_DevThreshold) AND (rTMR_Tension_DevBC > rTMR_Tension_DevThreshold) THEN
    rTMR_Tension_ChB_DiscrepTimer := rTMR_Tension_ChB_DiscrepTimer + rSampleTime_s;
    IF rTMR_Tension_ChB_DiscrepTimer >= 0.050 THEN
        bTMR_Tension_ChB_Healthy := FALSE; (* Isolate Channel B *)
    END_IF;
ELSE
    rTMR_Tension_ChB_DiscrepTimer := MAX(0.0, rTMR_Tension_ChB_DiscrepTimer - (rSampleTime_s * 2.0));
    IF rTMR_Tension_ChB_DiscrepTimer = 0.0 THEN
        bTMR_Tension_ChB_Healthy := TRUE;
    END_IF;
END_IF;

(* Channel C Discrepancy Evaluation against Ch A & Ch B *)
IF (rTMR_Tension_DevBC > rTMR_Tension_DevThreshold) AND (rTMR_Tension_DevCA > rTMR_Tension_DevThreshold) THEN
    rTMR_Tension_ChC_DiscrepTimer := rTMR_Tension_ChC_DiscrepTimer + rSampleTime_s;
    IF rTMR_Tension_ChC_DiscrepTimer >= 0.050 THEN
        bTMR_Tension_ChC_Healthy := FALSE; (* Isolate Channel C *)
    END_IF;
ELSE
    rTMR_Tension_ChC_DiscrepTimer := MAX(0.0, rTMR_Tension_ChC_DiscrepTimer - (rSampleTime_s * 2.0));
    IF rTMR_Tension_ChC_DiscrepTimer = 0.0 THEN
        bTMR_Tension_ChC_Healthy := TRUE;
    END_IF;
END_IF;

(* Healthy Channel Counting & Mode Resolution *)
iTMR_Tension_HealthyCount := 0;
IF bTMR_Tension_ChA_Healthy THEN
    iTMR_Tension_HealthyCount := iTMR_Tension_HealthyCount + 1;
END_IF;
IF bTMR_Tension_ChB_Healthy THEN
    iTMR_Tension_HealthyCount := iTMR_Tension_HealthyCount + 1;
END_IF;
IF bTMR_Tension_ChC_Healthy THEN
    iTMR_Tension_HealthyCount := iTMR_Tension_HealthyCount + 1;
END_IF;

(* Step 1.4: Multi-Tier Degradation Voting Logic & Slew Clamping *)
IF iTMR_Tension_HealthyCount = 3 THEN
    (* Nominal 2oo3 Median Voting Algorithm *)
    iTMR_Tension_DegradedMode := 0;
    bTMR_Tension_TotalFailure := FALSE;
    IF (rTMR_Tension_Filt_ChA >= rTMR_Tension_Filt_ChB AND rTMR_Tension_Filt_ChA <= rTMR_Tension_Filt_ChC) OR
       (rTMR_Tension_Filt_ChA >= rTMR_Tension_Filt_ChC AND rTMR_Tension_Filt_ChA <= rTMR_Tension_Filt_ChB) THEN
        rTMR_Tension_Voted := rTMR_Tension_Filt_ChA;
    ELSIF (rTMR_Tension_Filt_ChB >= rTMR_Tension_Filt_ChA AND rTMR_Tension_Filt_ChB <= rTMR_Tension_Filt_ChC) OR
          (rTMR_Tension_Filt_ChB >= rTMR_Tension_Filt_ChC AND rTMR_Tension_Filt_ChB <= rTMR_Tension_Filt_ChA) THEN
        rTMR_Tension_Voted := rTMR_Tension_Filt_ChB;
    ELSE
        rTMR_Tension_Voted := rTMR_Tension_Filt_ChC;
    END_IF;
ELSIF iTMR_Tension_HealthyCount = 2 THEN
    (* 1oo2 Bumpless Average Degradation Mode *)
    iTMR_Tension_DegradedMode := 1;
    bTMR_Tension_TotalFailure := FALSE;
    IF NOT bTMR_Tension_ChA_Healthy THEN
        rTMR_Tension_Voted := 0.5 * (rTMR_Tension_Filt_ChB + rTMR_Tension_Filt_ChC);
    ELSIF NOT bTMR_Tension_ChB_Healthy THEN
        rTMR_Tension_Voted := 0.5 * (rTMR_Tension_Filt_ChA + rTMR_Tension_Filt_ChC);
    ELSE
        rTMR_Tension_Voted := 0.5 * (rTMR_Tension_Filt_ChA + rTMR_Tension_Filt_ChB);
    END_IF;
ELSIF iTMR_Tension_HealthyCount = 1 THEN
    (* 1oo1 Single-Channel Emergency Fallback Mode *)
    iTMR_Tension_DegradedMode := 2;
    bTMR_Tension_TotalFailure := FALSE;
    IF bTMR_Tension_ChA_Healthy THEN
        rTMR_Tension_Voted := rTMR_Tension_Filt_ChA;
    ELSIF bTMR_Tension_ChB_Healthy THEN
        rTMR_Tension_Voted := rTMR_Tension_Filt_ChB;
    ELSE
        rTMR_Tension_Voted := rTMR_Tension_Filt_ChC;
    END_IF;
ELSE
    (* Complete Sensor Triad Loss — Fail-Safe Freeze & Tripped Interlock *)
    iTMR_Tension_DegradedMode := 3;
    bTMR_Tension_TotalFailure := TRUE;
    rTMR_Tension_Voted := rTMR_Tension_Voted_Prev;
END_IF;

(* Bumpless Transfer Rate-Limiting Filter *)
IF bFirstScan THEN
    rTMR_Tension_Voted_Prev := rTMR_Tension_Voted;
ELSE
    IF (rTMR_Tension_Voted - rTMR_Tension_Voted_Prev) > rTMR_Tension_MaxSlewRate THEN
        rTMR_Tension_Voted := rTMR_Tension_Voted_Prev + rTMR_Tension_MaxSlewRate;
    ELSIF (rTMR_Tension_Voted - rTMR_Tension_Voted_Prev) < -rTMR_Tension_MaxSlewRate THEN
        rTMR_Tension_Voted := rTMR_Tension_Voted_Prev - rTMR_Tension_MaxSlewRate;
    END_IF;
    rTMR_Tension_Voted_Prev := rTMR_Tension_Voted;
END_IF;
rAct_VotedSeparatorTension_N := rTMR_Tension_Voted;

(* ----------------------------------------------------------------------------------------- *)
(* TRIAD: DANCER — Dynamic Dancer Roll Linear Displacement [mm] *)
(* ----------------------------------------------------------------------------------------- *)
(* Step 1.5: Digital Low-Pass Filtering & Signal Conditioning *)
IF bFirstScan THEN
    rTMR_Dancer_Filt_ChA := rDancerPos_Raw_ChA_mm;
    bTMR_Dancer_ChA_Healthy := TRUE;
    rTMR_Dancer_ChA_DiscrepTimer := 0.0;
ELSE
    (* Discrete 1st-Order Low-Pass Filter: Tau = 0.015 s *)
    rTMR_Dancer_Filt_ChA := rTMR_Dancer_Filt_ChA + (rSampleTime_s / 0.015) * (rDancerPos_Raw_ChA_mm - rTMR_Dancer_Filt_ChA);
END_IF;
IF bFirstScan THEN
    rTMR_Dancer_Filt_ChB := rDancerPos_Raw_ChB_mm;
    bTMR_Dancer_ChB_Healthy := TRUE;
    rTMR_Dancer_ChB_DiscrepTimer := 0.0;
ELSE
    (* Discrete 1st-Order Low-Pass Filter: Tau = 0.015 s *)
    rTMR_Dancer_Filt_ChB := rTMR_Dancer_Filt_ChB + (rSampleTime_s / 0.015) * (rDancerPos_Raw_ChB_mm - rTMR_Dancer_Filt_ChB);
END_IF;
IF bFirstScan THEN
    rTMR_Dancer_Filt_ChC := rDancerPos_Raw_ChC_mm;
    bTMR_Dancer_ChC_Healthy := TRUE;
    rTMR_Dancer_ChC_DiscrepTimer := 0.0;
ELSE
    (* Discrete 1st-Order Low-Pass Filter: Tau = 0.015 s *)
    rTMR_Dancer_Filt_ChC := rTMR_Dancer_Filt_ChC + (rSampleTime_s / 0.015) * (rDancerPos_Raw_ChC_mm - rTMR_Dancer_Filt_ChC);
END_IF;

(* Step 1.6: Inter-Channel Cross-Deviation Computation *)
rTMR_Dancer_DevAB := ABS(rTMR_Dancer_Filt_ChA - rTMR_Dancer_Filt_ChB);
rTMR_Dancer_DevBC := ABS(rTMR_Dancer_Filt_ChB - rTMR_Dancer_Filt_ChC);
rTMR_Dancer_DevCA := ABS(rTMR_Dancer_Filt_ChC - rTMR_Dancer_Filt_ChA);

(* Step 1.7: Channel Discrepancy Qualification Timers & Fault Isolation *)
(* Channel A Discrepancy Evaluation against Ch B & Ch C *)
IF (rTMR_Dancer_DevAB > rTMR_Dancer_DevThreshold) AND (rTMR_Dancer_DevCA > rTMR_Dancer_DevThreshold) THEN
    rTMR_Dancer_ChA_DiscrepTimer := rTMR_Dancer_ChA_DiscrepTimer + rSampleTime_s;
    IF rTMR_Dancer_ChA_DiscrepTimer >= 0.050 THEN
        bTMR_Dancer_ChA_Healthy := FALSE; (* Isolate Channel A *)
    END_IF;
ELSE
    rTMR_Dancer_ChA_DiscrepTimer := MAX(0.0, rTMR_Dancer_ChA_DiscrepTimer - (rSampleTime_s * 2.0));
    IF rTMR_Dancer_ChA_DiscrepTimer = 0.0 THEN
        bTMR_Dancer_ChA_Healthy := TRUE;
    END_IF;
END_IF;

(* Channel B Discrepancy Evaluation against Ch A & Ch C *)
IF (rTMR_Dancer_DevAB > rTMR_Dancer_DevThreshold) AND (rTMR_Dancer_DevBC > rTMR_Dancer_DevThreshold) THEN
    rTMR_Dancer_ChB_DiscrepTimer := rTMR_Dancer_ChB_DiscrepTimer + rSampleTime_s;
    IF rTMR_Dancer_ChB_DiscrepTimer >= 0.050 THEN
        bTMR_Dancer_ChB_Healthy := FALSE; (* Isolate Channel B *)
    END_IF;
ELSE
    rTMR_Dancer_ChB_DiscrepTimer := MAX(0.0, rTMR_Dancer_ChB_DiscrepTimer - (rSampleTime_s * 2.0));
    IF rTMR_Dancer_ChB_DiscrepTimer = 0.0 THEN
        bTMR_Dancer_ChB_Healthy := TRUE;
    END_IF;
END_IF;

(* Channel C Discrepancy Evaluation against Ch A & Ch B *)
IF (rTMR_Dancer_DevBC > rTMR_Dancer_DevThreshold) AND (rTMR_Dancer_DevCA > rTMR_Dancer_DevThreshold) THEN
    rTMR_Dancer_ChC_DiscrepTimer := rTMR_Dancer_ChC_DiscrepTimer + rSampleTime_s;
    IF rTMR_Dancer_ChC_DiscrepTimer >= 0.050 THEN
        bTMR_Dancer_ChC_Healthy := FALSE; (* Isolate Channel C *)
    END_IF;
ELSE
    rTMR_Dancer_ChC_DiscrepTimer := MAX(0.0, rTMR_Dancer_ChC_DiscrepTimer - (rSampleTime_s * 2.0));
    IF rTMR_Dancer_ChC_DiscrepTimer = 0.0 THEN
        bTMR_Dancer_ChC_Healthy := TRUE;
    END_IF;
END_IF;

(* Healthy Channel Counting & Mode Resolution *)
iTMR_Dancer_HealthyCount := 0;
IF bTMR_Dancer_ChA_Healthy THEN
    iTMR_Dancer_HealthyCount := iTMR_Dancer_HealthyCount + 1;
END_IF;
IF bTMR_Dancer_ChB_Healthy THEN
    iTMR_Dancer_HealthyCount := iTMR_Dancer_HealthyCount + 1;
END_IF;
IF bTMR_Dancer_ChC_Healthy THEN
    iTMR_Dancer_HealthyCount := iTMR_Dancer_HealthyCount + 1;
END_IF;

(* Step 1.8: Multi-Tier Degradation Voting Logic & Slew Clamping *)
IF iTMR_Dancer_HealthyCount = 3 THEN
    (* Nominal 2oo3 Median Voting Algorithm *)
    iTMR_Dancer_DegradedMode := 0;
    bTMR_Dancer_TotalFailure := FALSE;
    IF (rTMR_Dancer_Filt_ChA >= rTMR_Dancer_Filt_ChB AND rTMR_Dancer_Filt_ChA <= rTMR_Dancer_Filt_ChC) OR
       (rTMR_Dancer_Filt_ChA >= rTMR_Dancer_Filt_ChC AND rTMR_Dancer_Filt_ChA <= rTMR_Dancer_Filt_ChB) THEN
        rTMR_Dancer_Voted := rTMR_Dancer_Filt_ChA;
    ELSIF (rTMR_Dancer_Filt_ChB >= rTMR_Dancer_Filt_ChA AND rTMR_Dancer_Filt_ChB <= rTMR_Dancer_Filt_ChC) OR
          (rTMR_Dancer_Filt_ChB >= rTMR_Dancer_Filt_ChC AND rTMR_Dancer_Filt_ChB <= rTMR_Dancer_Filt_ChA) THEN
        rTMR_Dancer_Voted := rTMR_Dancer_Filt_ChB;
    ELSE
        rTMR_Dancer_Voted := rTMR_Dancer_Filt_ChC;
    END_IF;
ELSIF iTMR_Dancer_HealthyCount = 2 THEN
    (* 1oo2 Bumpless Average Degradation Mode *)
    iTMR_Dancer_DegradedMode := 1;
    bTMR_Dancer_TotalFailure := FALSE;
    IF NOT bTMR_Dancer_ChA_Healthy THEN
        rTMR_Dancer_Voted := 0.5 * (rTMR_Dancer_Filt_ChB + rTMR_Dancer_Filt_ChC);
    ELSIF NOT bTMR_Dancer_ChB_Healthy THEN
        rTMR_Dancer_Voted := 0.5 * (rTMR_Dancer_Filt_ChA + rTMR_Dancer_Filt_ChC);
    ELSE
        rTMR_Dancer_Voted := 0.5 * (rTMR_Dancer_Filt_ChA + rTMR_Dancer_Filt_ChB);
    END_IF;
ELSIF iTMR_Dancer_HealthyCount = 1 THEN
    (* 1oo1 Single-Channel Emergency Fallback Mode *)
    iTMR_Dancer_DegradedMode := 2;
    bTMR_Dancer_TotalFailure := FALSE;
    IF bTMR_Dancer_ChA_Healthy THEN
        rTMR_Dancer_Voted := rTMR_Dancer_Filt_ChA;
    ELSIF bTMR_Dancer_ChB_Healthy THEN
        rTMR_Dancer_Voted := rTMR_Dancer_Filt_ChB;
    ELSE
        rTMR_Dancer_Voted := rTMR_Dancer_Filt_ChC;
    END_IF;
ELSE
    (* Complete Sensor Triad Loss — Fail-Safe Freeze & Tripped Interlock *)
    iTMR_Dancer_DegradedMode := 3;
    bTMR_Dancer_TotalFailure := TRUE;
    rTMR_Dancer_Voted := rTMR_Dancer_Voted_Prev;
END_IF;

(* Bumpless Transfer Rate-Limiting Filter *)
IF bFirstScan THEN
    rTMR_Dancer_Voted_Prev := rTMR_Dancer_Voted;
ELSE
    IF (rTMR_Dancer_Voted - rTMR_Dancer_Voted_Prev) > rTMR_Dancer_MaxSlewRate THEN
        rTMR_Dancer_Voted := rTMR_Dancer_Voted_Prev + rTMR_Dancer_MaxSlewRate;
    ELSIF (rTMR_Dancer_Voted - rTMR_Dancer_Voted_Prev) < -rTMR_Dancer_MaxSlewRate THEN
        rTMR_Dancer_Voted := rTMR_Dancer_Voted_Prev - rTMR_Dancer_MaxSlewRate;
    END_IF;
    rTMR_Dancer_Voted_Prev := rTMR_Dancer_Voted;
END_IF;
rAct_VotedDancerPosition_mm := rTMR_Dancer_Voted;

(* ----------------------------------------------------------------------------------------- *)
(* TRIAD: PRESSFORCE — Stack Compaction Press Bar Piezoelectric Force [kN] *)
(* ----------------------------------------------------------------------------------------- *)
(* Step 1.9: Digital Low-Pass Filtering & Signal Conditioning *)
IF bFirstScan THEN
    rTMR_PressForce_Filt_ChA := rPressForce_Raw_ChA_kN;
    bTMR_PressForce_ChA_Healthy := TRUE;
    rTMR_PressForce_ChA_DiscrepTimer := 0.0;
ELSE
    (* Discrete 1st-Order Low-Pass Filter: Tau = 0.015 s *)
    rTMR_PressForce_Filt_ChA := rTMR_PressForce_Filt_ChA + (rSampleTime_s / 0.015) * (rPressForce_Raw_ChA_kN - rTMR_PressForce_Filt_ChA);
END_IF;
IF bFirstScan THEN
    rTMR_PressForce_Filt_ChB := rPressForce_Raw_ChB_kN;
    bTMR_PressForce_ChB_Healthy := TRUE;
    rTMR_PressForce_ChB_DiscrepTimer := 0.0;
ELSE
    (* Discrete 1st-Order Low-Pass Filter: Tau = 0.015 s *)
    rTMR_PressForce_Filt_ChB := rTMR_PressForce_Filt_ChB + (rSampleTime_s / 0.015) * (rPressForce_Raw_ChB_kN - rTMR_PressForce_Filt_ChB);
END_IF;
IF bFirstScan THEN
    rTMR_PressForce_Filt_ChC := rPressForce_Raw_ChC_kN;
    bTMR_PressForce_ChC_Healthy := TRUE;
    rTMR_PressForce_ChC_DiscrepTimer := 0.0;
ELSE
    (* Discrete 1st-Order Low-Pass Filter: Tau = 0.015 s *)
    rTMR_PressForce_Filt_ChC := rTMR_PressForce_Filt_ChC + (rSampleTime_s / 0.015) * (rPressForce_Raw_ChC_kN - rTMR_PressForce_Filt_ChC);
END_IF;

(* Step 1.10: Inter-Channel Cross-Deviation Computation *)
rTMR_PressForce_DevAB := ABS(rTMR_PressForce_Filt_ChA - rTMR_PressForce_Filt_ChB);
rTMR_PressForce_DevBC := ABS(rTMR_PressForce_Filt_ChB - rTMR_PressForce_Filt_ChC);
rTMR_PressForce_DevCA := ABS(rTMR_PressForce_Filt_ChC - rTMR_PressForce_Filt_ChA);

(* Step 1.11: Channel Discrepancy Qualification Timers & Fault Isolation *)
(* Channel A Discrepancy Evaluation against Ch B & Ch C *)
IF (rTMR_PressForce_DevAB > rTMR_PressForce_DevThreshold) AND (rTMR_PressForce_DevCA > rTMR_PressForce_DevThreshold) THEN
    rTMR_PressForce_ChA_DiscrepTimer := rTMR_PressForce_ChA_DiscrepTimer + rSampleTime_s;
    IF rTMR_PressForce_ChA_DiscrepTimer >= 0.050 THEN
        bTMR_PressForce_ChA_Healthy := FALSE; (* Isolate Channel A *)
    END_IF;
ELSE
    rTMR_PressForce_ChA_DiscrepTimer := MAX(0.0, rTMR_PressForce_ChA_DiscrepTimer - (rSampleTime_s * 2.0));
    IF rTMR_PressForce_ChA_DiscrepTimer = 0.0 THEN
        bTMR_PressForce_ChA_Healthy := TRUE;
    END_IF;
END_IF;

(* Channel B Discrepancy Evaluation against Ch A & Ch C *)
IF (rTMR_PressForce_DevAB > rTMR_PressForce_DevThreshold) AND (rTMR_PressForce_DevBC > rTMR_PressForce_DevThreshold) THEN
    rTMR_PressForce_ChB_DiscrepTimer := rTMR_PressForce_ChB_DiscrepTimer + rSampleTime_s;
    IF rTMR_PressForce_ChB_DiscrepTimer >= 0.050 THEN
        bTMR_PressForce_ChB_Healthy := FALSE; (* Isolate Channel B *)
    END_IF;
ELSE
    rTMR_PressForce_ChB_DiscrepTimer := MAX(0.0, rTMR_PressForce_ChB_DiscrepTimer - (rSampleTime_s * 2.0));
    IF rTMR_PressForce_ChB_DiscrepTimer = 0.0 THEN
        bTMR_PressForce_ChB_Healthy := TRUE;
    END_IF;
END_IF;

(* Channel C Discrepancy Evaluation against Ch A & Ch B *)
IF (rTMR_PressForce_DevBC > rTMR_PressForce_DevThreshold) AND (rTMR_PressForce_DevCA > rTMR_PressForce_DevThreshold) THEN
    rTMR_PressForce_ChC_DiscrepTimer := rTMR_PressForce_ChC_DiscrepTimer + rSampleTime_s;
    IF rTMR_PressForce_ChC_DiscrepTimer >= 0.050 THEN
        bTMR_PressForce_ChC_Healthy := FALSE; (* Isolate Channel C *)
    END_IF;
ELSE
    rTMR_PressForce_ChC_DiscrepTimer := MAX(0.0, rTMR_PressForce_ChC_DiscrepTimer - (rSampleTime_s * 2.0));
    IF rTMR_PressForce_ChC_DiscrepTimer = 0.0 THEN
        bTMR_PressForce_ChC_Healthy := TRUE;
    END_IF;
END_IF;

(* Healthy Channel Counting & Mode Resolution *)
iTMR_PressForce_HealthyCount := 0;
IF bTMR_PressForce_ChA_Healthy THEN
    iTMR_PressForce_HealthyCount := iTMR_PressForce_HealthyCount + 1;
END_IF;
IF bTMR_PressForce_ChB_Healthy THEN
    iTMR_PressForce_HealthyCount := iTMR_PressForce_HealthyCount + 1;
END_IF;
IF bTMR_PressForce_ChC_Healthy THEN
    iTMR_PressForce_HealthyCount := iTMR_PressForce_HealthyCount + 1;
END_IF;

(* Step 1.12: Multi-Tier Degradation Voting Logic & Slew Clamping *)
IF iTMR_PressForce_HealthyCount = 3 THEN
    (* Nominal 2oo3 Median Voting Algorithm *)
    iTMR_PressForce_DegradedMode := 0;
    bTMR_PressForce_TotalFailure := FALSE;
    IF (rTMR_PressForce_Filt_ChA >= rTMR_PressForce_Filt_ChB AND rTMR_PressForce_Filt_ChA <= rTMR_PressForce_Filt_ChC) OR
       (rTMR_PressForce_Filt_ChA >= rTMR_PressForce_Filt_ChC AND rTMR_PressForce_Filt_ChA <= rTMR_PressForce_Filt_ChB) THEN
        rTMR_PressForce_Voted := rTMR_PressForce_Filt_ChA;
    ELSIF (rTMR_PressForce_Filt_ChB >= rTMR_PressForce_Filt_ChA AND rTMR_PressForce_Filt_ChB <= rTMR_PressForce_Filt_ChC) OR
          (rTMR_PressForce_Filt_ChB >= rTMR_PressForce_Filt_ChC AND rTMR_PressForce_Filt_ChB <= rTMR_PressForce_Filt_ChA) THEN
        rTMR_PressForce_Voted := rTMR_PressForce_Filt_ChB;
    ELSE
        rTMR_PressForce_Voted := rTMR_PressForce_Filt_ChC;
    END_IF;
ELSIF iTMR_PressForce_HealthyCount = 2 THEN
    (* 1oo2 Bumpless Average Degradation Mode *)
    iTMR_PressForce_DegradedMode := 1;
    bTMR_PressForce_TotalFailure := FALSE;
    IF NOT bTMR_PressForce_ChA_Healthy THEN
        rTMR_PressForce_Voted := 0.5 * (rTMR_PressForce_Filt_ChB + rTMR_PressForce_Filt_ChC);
    ELSIF NOT bTMR_PressForce_ChB_Healthy THEN
        rTMR_PressForce_Voted := 0.5 * (rTMR_PressForce_Filt_ChA + rTMR_PressForce_Filt_ChC);
    ELSE
        rTMR_PressForce_Voted := 0.5 * (rTMR_PressForce_Filt_ChA + rTMR_PressForce_Filt_ChB);
    END_IF;
ELSIF iTMR_PressForce_HealthyCount = 1 THEN
    (* 1oo1 Single-Channel Emergency Fallback Mode *)
    iTMR_PressForce_DegradedMode := 2;
    bTMR_PressForce_TotalFailure := FALSE;
    IF bTMR_PressForce_ChA_Healthy THEN
        rTMR_PressForce_Voted := rTMR_PressForce_Filt_ChA;
    ELSIF bTMR_PressForce_ChB_Healthy THEN
        rTMR_PressForce_Voted := rTMR_PressForce_Filt_ChB;
    ELSE
        rTMR_PressForce_Voted := rTMR_PressForce_Filt_ChC;
    END_IF;
ELSE
    (* Complete Sensor Triad Loss — Fail-Safe Freeze & Tripped Interlock *)
    iTMR_PressForce_DegradedMode := 3;
    bTMR_PressForce_TotalFailure := TRUE;
    rTMR_PressForce_Voted := rTMR_PressForce_Voted_Prev;
END_IF;

(* Bumpless Transfer Rate-Limiting Filter *)
IF bFirstScan THEN
    rTMR_PressForce_Voted_Prev := rTMR_PressForce_Voted;
ELSE
    IF (rTMR_PressForce_Voted - rTMR_PressForce_Voted_Prev) > rTMR_PressForce_MaxSlewRate THEN
        rTMR_PressForce_Voted := rTMR_PressForce_Voted_Prev + rTMR_PressForce_MaxSlewRate;
    ELSIF (rTMR_PressForce_Voted - rTMR_PressForce_Voted_Prev) < -rTMR_PressForce_MaxSlewRate THEN
        rTMR_PressForce_Voted := rTMR_PressForce_Voted_Prev - rTMR_PressForce_MaxSlewRate;
    END_IF;
    rTMR_PressForce_Voted_Prev := rTMR_PressForce_Voted;
END_IF;
rAct_VotedPressForce_kN := rTMR_PressForce_Voted;

(* ----------------------------------------------------------------------------------------- *)
(* TRIAD: LASERHEIGHT — Confocal Optical Stack Thickness Profiler [mm] *)
(* ----------------------------------------------------------------------------------------- *)
(* Step 1.13: Digital Low-Pass Filtering & Signal Conditioning *)
IF bFirstScan THEN
    rTMR_LaserHeight_Filt_ChA := rLaserStackHeight_Raw_ChA_mm;
    bTMR_LaserHeight_ChA_Healthy := TRUE;
    rTMR_LaserHeight_ChA_DiscrepTimer := 0.0;
ELSE
    (* Discrete 1st-Order Low-Pass Filter: Tau = 0.015 s *)
    rTMR_LaserHeight_Filt_ChA := rTMR_LaserHeight_Filt_ChA + (rSampleTime_s / 0.015) * (rLaserStackHeight_Raw_ChA_mm - rTMR_LaserHeight_Filt_ChA);
END_IF;
IF bFirstScan THEN
    rTMR_LaserHeight_Filt_ChB := rLaserStackHeight_Raw_ChB_mm;
    bTMR_LaserHeight_ChB_Healthy := TRUE;
    rTMR_LaserHeight_ChB_DiscrepTimer := 0.0;
ELSE
    (* Discrete 1st-Order Low-Pass Filter: Tau = 0.015 s *)
    rTMR_LaserHeight_Filt_ChB := rTMR_LaserHeight_Filt_ChB + (rSampleTime_s / 0.015) * (rLaserStackHeight_Raw_ChB_mm - rTMR_LaserHeight_Filt_ChB);
END_IF;
IF bFirstScan THEN
    rTMR_LaserHeight_Filt_ChC := rLaserStackHeight_Raw_ChC_mm;
    bTMR_LaserHeight_ChC_Healthy := TRUE;
    rTMR_LaserHeight_ChC_DiscrepTimer := 0.0;
ELSE
    (* Discrete 1st-Order Low-Pass Filter: Tau = 0.015 s *)
    rTMR_LaserHeight_Filt_ChC := rTMR_LaserHeight_Filt_ChC + (rSampleTime_s / 0.015) * (rLaserStackHeight_Raw_ChC_mm - rTMR_LaserHeight_Filt_ChC);
END_IF;

(* Step 1.14: Inter-Channel Cross-Deviation Computation *)
rTMR_LaserHeight_DevAB := ABS(rTMR_LaserHeight_Filt_ChA - rTMR_LaserHeight_Filt_ChB);
rTMR_LaserHeight_DevBC := ABS(rTMR_LaserHeight_Filt_ChB - rTMR_LaserHeight_Filt_ChC);
rTMR_LaserHeight_DevCA := ABS(rTMR_LaserHeight_Filt_ChC - rTMR_LaserHeight_Filt_ChA);

(* Step 1.15: Channel Discrepancy Qualification Timers & Fault Isolation *)
(* Channel A Discrepancy Evaluation against Ch B & Ch C *)
IF (rTMR_LaserHeight_DevAB > rTMR_LaserHeight_DevThreshold) AND (rTMR_LaserHeight_DevCA > rTMR_LaserHeight_DevThreshold) THEN
    rTMR_LaserHeight_ChA_DiscrepTimer := rTMR_LaserHeight_ChA_DiscrepTimer + rSampleTime_s;
    IF rTMR_LaserHeight_ChA_DiscrepTimer >= 0.050 THEN
        bTMR_LaserHeight_ChA_Healthy := FALSE; (* Isolate Channel A *)
    END_IF;
ELSE
    rTMR_LaserHeight_ChA_DiscrepTimer := MAX(0.0, rTMR_LaserHeight_ChA_DiscrepTimer - (rSampleTime_s * 2.0));
    IF rTMR_LaserHeight_ChA_DiscrepTimer = 0.0 THEN
        bTMR_LaserHeight_ChA_Healthy := TRUE;
    END_IF;
END_IF;

(* Channel B Discrepancy Evaluation against Ch A & Ch C *)
IF (rTMR_LaserHeight_DevAB > rTMR_LaserHeight_DevThreshold) AND (rTMR_LaserHeight_DevBC > rTMR_LaserHeight_DevThreshold) THEN
    rTMR_LaserHeight_ChB_DiscrepTimer := rTMR_LaserHeight_ChB_DiscrepTimer + rSampleTime_s;
    IF rTMR_LaserHeight_ChB_DiscrepTimer >= 0.050 THEN
        bTMR_LaserHeight_ChB_Healthy := FALSE; (* Isolate Channel B *)
    END_IF;
ELSE
    rTMR_LaserHeight_ChB_DiscrepTimer := MAX(0.0, rTMR_LaserHeight_ChB_DiscrepTimer - (rSampleTime_s * 2.0));
    IF rTMR_LaserHeight_ChB_DiscrepTimer = 0.0 THEN
        bTMR_LaserHeight_ChB_Healthy := TRUE;
    END_IF;
END_IF;

(* Channel C Discrepancy Evaluation against Ch A & Ch B *)
IF (rTMR_LaserHeight_DevBC > rTMR_LaserHeight_DevThreshold) AND (rTMR_LaserHeight_DevCA > rTMR_LaserHeight_DevThreshold) THEN
    rTMR_LaserHeight_ChC_DiscrepTimer := rTMR_LaserHeight_ChC_DiscrepTimer + rSampleTime_s;
    IF rTMR_LaserHeight_ChC_DiscrepTimer >= 0.050 THEN
        bTMR_LaserHeight_ChC_Healthy := FALSE; (* Isolate Channel C *)
    END_IF;
ELSE
    rTMR_LaserHeight_ChC_DiscrepTimer := MAX(0.0, rTMR_LaserHeight_ChC_DiscrepTimer - (rSampleTime_s * 2.0));
    IF rTMR_LaserHeight_ChC_DiscrepTimer = 0.0 THEN
        bTMR_LaserHeight_ChC_Healthy := TRUE;
    END_IF;
END_IF;

(* Healthy Channel Counting & Mode Resolution *)
iTMR_LaserHeight_HealthyCount := 0;
IF bTMR_LaserHeight_ChA_Healthy THEN
    iTMR_LaserHeight_HealthyCount := iTMR_LaserHeight_HealthyCount + 1;
END_IF;
IF bTMR_LaserHeight_ChB_Healthy THEN
    iTMR_LaserHeight_HealthyCount := iTMR_LaserHeight_HealthyCount + 1;
END_IF;
IF bTMR_LaserHeight_ChC_Healthy THEN
    iTMR_LaserHeight_HealthyCount := iTMR_LaserHeight_HealthyCount + 1;
END_IF;

(* Step 1.16: Multi-Tier Degradation Voting Logic & Slew Clamping *)
IF iTMR_LaserHeight_HealthyCount = 3 THEN
    (* Nominal 2oo3 Median Voting Algorithm *)
    iTMR_LaserHeight_DegradedMode := 0;
    bTMR_LaserHeight_TotalFailure := FALSE;
    IF (rTMR_LaserHeight_Filt_ChA >= rTMR_LaserHeight_Filt_ChB AND rTMR_LaserHeight_Filt_ChA <= rTMR_LaserHeight_Filt_ChC) OR
       (rTMR_LaserHeight_Filt_ChA >= rTMR_LaserHeight_Filt_ChC AND rTMR_LaserHeight_Filt_ChA <= rTMR_LaserHeight_Filt_ChB) THEN
        rTMR_LaserHeight_Voted := rTMR_LaserHeight_Filt_ChA;
    ELSIF (rTMR_LaserHeight_Filt_ChB >= rTMR_LaserHeight_Filt_ChA AND rTMR_LaserHeight_Filt_ChB <= rTMR_LaserHeight_Filt_ChC) OR
          (rTMR_LaserHeight_Filt_ChB >= rTMR_LaserHeight_Filt_ChC AND rTMR_LaserHeight_Filt_ChB <= rTMR_LaserHeight_Filt_ChA) THEN
        rTMR_LaserHeight_Voted := rTMR_LaserHeight_Filt_ChB;
    ELSE
        rTMR_LaserHeight_Voted := rTMR_LaserHeight_Filt_ChC;
    END_IF;
ELSIF iTMR_LaserHeight_HealthyCount = 2 THEN
    (* 1oo2 Bumpless Average Degradation Mode *)
    iTMR_LaserHeight_DegradedMode := 1;
    bTMR_LaserHeight_TotalFailure := FALSE;
    IF NOT bTMR_LaserHeight_ChA_Healthy THEN
        rTMR_LaserHeight_Voted := 0.5 * (rTMR_LaserHeight_Filt_ChB + rTMR_LaserHeight_Filt_ChC);
    ELSIF NOT bTMR_LaserHeight_ChB_Healthy THEN
        rTMR_LaserHeight_Voted := 0.5 * (rTMR_LaserHeight_Filt_ChA + rTMR_LaserHeight_Filt_ChC);
    ELSE
        rTMR_LaserHeight_Voted := 0.5 * (rTMR_LaserHeight_Filt_ChA + rTMR_LaserHeight_Filt_ChB);
    END_IF;
ELSIF iTMR_LaserHeight_HealthyCount = 1 THEN
    (* 1oo1 Single-Channel Emergency Fallback Mode *)
    iTMR_LaserHeight_DegradedMode := 2;
    bTMR_LaserHeight_TotalFailure := FALSE;
    IF bTMR_LaserHeight_ChA_Healthy THEN
        rTMR_LaserHeight_Voted := rTMR_LaserHeight_Filt_ChA;
    ELSIF bTMR_LaserHeight_ChB_Healthy THEN
        rTMR_LaserHeight_Voted := rTMR_LaserHeight_Filt_ChB;
    ELSE
        rTMR_LaserHeight_Voted := rTMR_LaserHeight_Filt_ChC;
    END_IF;
ELSE
    (* Complete Sensor Triad Loss — Fail-Safe Freeze & Tripped Interlock *)
    iTMR_LaserHeight_DegradedMode := 3;
    bTMR_LaserHeight_TotalFailure := TRUE;
    rTMR_LaserHeight_Voted := rTMR_LaserHeight_Voted_Prev;
END_IF;

(* Bumpless Transfer Rate-Limiting Filter *)
IF bFirstScan THEN
    rTMR_LaserHeight_Voted_Prev := rTMR_LaserHeight_Voted;
ELSE
    IF (rTMR_LaserHeight_Voted - rTMR_LaserHeight_Voted_Prev) > rTMR_LaserHeight_MaxSlewRate THEN
        rTMR_LaserHeight_Voted := rTMR_LaserHeight_Voted_Prev + rTMR_LaserHeight_MaxSlewRate;
    ELSIF (rTMR_LaserHeight_Voted - rTMR_LaserHeight_Voted_Prev) < -rTMR_LaserHeight_MaxSlewRate THEN
        rTMR_LaserHeight_Voted := rTMR_LaserHeight_Voted_Prev - rTMR_LaserHeight_MaxSlewRate;
    END_IF;
    rTMR_LaserHeight_Voted_Prev := rTMR_LaserHeight_Voted;
END_IF;
rAct_VotedStackHeight_mm := rTMR_LaserHeight_Voted;

(* ========================================================================================= *)
(* PHASE 2: FIRST-PRINCIPLES CYBER-PHYSICAL STATE-SPACE ESTIMATION & LUENBERGER OBSERVER     *)
(*          Discrete Model: x_hat[k+1] = A * x_hat[k] + B * u[k] + L * (y[k] - C * x_hat[k]) *)
(*          8 Plant States (nx=8), 4 Control Inputs (nu=4), 4 Measured Outputs (ny=4)       *)
(* ========================================================================================= *)

(* Step 2.1: Mapping Process Physical Measurements to Observer Output Vector y[1..4] *)
rTMR_Tension_Voted := rAct_VotedSeparatorTension_N;
rTMR_Dancer_Voted := rAct_VotedDancerPosition_mm;
rTMR_PressForce_Voted := rAct_VotedPressForce_kN;
rTMR_LaserHeight_Voted := rAct_VotedStackHeight_mm;

(* Overhang Margin Analytics — EV Battery Dendrite Prevention Standards *)
(* Nominal Designed Anode Overhang: 850.0 um beyond Cathode Edge *)
rAct_OverhangMargin_Anode_um := (rVision_AnodeOffset_X_um - rVision_CathodeOffset_X_um) + 850.0;
(* Nominal Designed Separator Web Margin: 1200.0 um beyond Cathode Edge *)
rAct_OverhangMargin_Cathode_um := 1200.0 - ABS(rVision_CathodeOffset_X_um - rVision_SeparatorWebOffset_um);

(* Map Measurements to Output Observation Vector y[1..4] *)
(* y[1]: Separator Film Tension [N] *)
(* y[2]: Dynamic Dancer Roll Position [mm] *)
(* y[3]: Average Foil Edge Offset [um] *)
(* y[4]: Finished Stack Compaction Thickness Deviation [um] *)
rY_Est_1 := 0.0;
rY_Est_2 := 0.0;
rY_Est_3 := 0.0;
rY_Est_4 := 0.0;

(* Step 2.2: Synthesize Estimated Outputs y_hat[1..4] = C * x_hat + D * u *)
rY_Est_1 := ((rC_1_1 * rX_Hat_1) + (rC_1_2 * rX_Hat_2) + (rC_1_3 * rX_Hat_3) + (rC_1_4 * rX_Hat_4) + (rC_1_5 * rX_Hat_5) + (rC_1_6 * rX_Hat_6) + (rC_1_7 * rX_Hat_7) + (rC_1_8 * rX_Hat_8)) + ((rD_1_1 * rU_Prev_1) + (rD_1_2 * rU_Prev_2) + (rD_1_3 * rU_Prev_3) + (rD_1_4 * rU_Prev_4));
rY_Est_2 := ((rC_2_1 * rX_Hat_1) + (rC_2_2 * rX_Hat_2) + (rC_2_3 * rX_Hat_3) + (rC_2_4 * rX_Hat_4) + (rC_2_5 * rX_Hat_5) + (rC_2_6 * rX_Hat_6) + (rC_2_7 * rX_Hat_7) + (rC_2_8 * rX_Hat_8)) + ((rD_2_1 * rU_Prev_1) + (rD_2_2 * rU_Prev_2) + (rD_2_3 * rU_Prev_3) + (rD_2_4 * rU_Prev_4));
rY_Est_3 := ((rC_3_1 * rX_Hat_1) + (rC_3_2 * rX_Hat_2) + (rC_3_3 * rX_Hat_3) + (rC_3_4 * rX_Hat_4) + (rC_3_5 * rX_Hat_5) + (rC_3_6 * rX_Hat_6) + (rC_3_7 * rX_Hat_7) + (rC_3_8 * rX_Hat_8)) + ((rD_3_1 * rU_Prev_1) + (rD_3_2 * rU_Prev_2) + (rD_3_3 * rU_Prev_3) + (rD_3_4 * rU_Prev_4));
rY_Est_4 := ((rC_4_1 * rX_Hat_1) + (rC_4_2 * rX_Hat_2) + (rC_4_3 * rX_Hat_3) + (rC_4_4 * rX_Hat_4) + (rC_4_5 * rX_Hat_5) + (rC_4_6 * rX_Hat_6) + (rC_4_7 * rX_Hat_7) + (rC_4_8 * rX_Hat_8)) + ((rD_4_1 * rU_Prev_1) + (rD_4_2 * rU_Prev_2) + (rD_4_3 * rU_Prev_3) + (rD_4_4 * rU_Prev_4));

(* Step 2.3: Innovation Residual Error Vector y_err[1..4] = y[1..4] - y_hat[1..4] *)
rY_Err_1 := rAct_VotedSeparatorTension_N - rY_Est_1; (* Tension Innovation Error [N] *)
rY_Err_2 := rAct_VotedDancerPosition_mm - rY_Est_2; (* Dancer Position Innovation Error [mm] *)
rY_Err_3 := (0.5 * (rVision_AnodeOffset_X_um + rVision_CathodeOffset_X_um)) - rY_Est_3; (* Edge Alignment Error [um] *)
rY_Err_4 := ((rAct_VotedStackHeight_mm - rTargetStackThickness_mm) * 1000.0) - rY_Est_4; (* Stack Height Deviation [um] *)

(* Step 2.4: Prior State Preservation *)
rX_Hat_Prior_1 := rX_Hat_1;
rX_Hat_Prior_2 := rX_Hat_2;
rX_Hat_Prior_3 := rX_Hat_3;
rX_Hat_Prior_4 := rX_Hat_4;
rX_Hat_Prior_5 := rX_Hat_5;
rX_Hat_Prior_6 := rX_Hat_6;
rX_Hat_Prior_7 := rX_Hat_7;
rX_Hat_Prior_8 := rX_Hat_8;

(* Step 2.5: Unrolled Observer State Propagation x_hat[k+1] = A*x_hat + B*u + L*y_err *)
(* --- State Estimation Propagation x_hat[1] --- *)
rX_Hat_1 := ((rA_1_1 * rX_Hat_Prior_1) + (rA_1_2 * rX_Hat_Prior_2) + (rA_1_3 * rX_Hat_Prior_3) + (rA_1_4 * rX_Hat_Prior_4) + (rA_1_5 * rX_Hat_Prior_5) + (rA_1_6 * rX_Hat_Prior_6) + (rA_1_7 * rX_Hat_Prior_7) + (rA_1_8 * rX_Hat_Prior_8)) + ((rB_1_1 * rU_Prev_1) + (rB_1_2 * rU_Prev_2) + (rB_1_3 * rU_Prev_3) + (rB_1_4 * rU_Prev_4)) + ((rL_1_1 * rY_Err_1) + (rL_1_2 * rY_Err_2) + (rL_1_3 * rY_Err_3) + (rL_1_4 * rY_Err_4));
(* --- State Estimation Propagation x_hat[2] --- *)
rX_Hat_2 := ((rA_2_1 * rX_Hat_Prior_1) + (rA_2_2 * rX_Hat_Prior_2) + (rA_2_3 * rX_Hat_Prior_3) + (rA_2_4 * rX_Hat_Prior_4) + (rA_2_5 * rX_Hat_Prior_5) + (rA_2_6 * rX_Hat_Prior_6) + (rA_2_7 * rX_Hat_Prior_7) + (rA_2_8 * rX_Hat_Prior_8)) + ((rB_2_1 * rU_Prev_1) + (rB_2_2 * rU_Prev_2) + (rB_2_3 * rU_Prev_3) + (rB_2_4 * rU_Prev_4)) + ((rL_2_1 * rY_Err_1) + (rL_2_2 * rY_Err_2) + (rL_2_3 * rY_Err_3) + (rL_2_4 * rY_Err_4));
(* --- State Estimation Propagation x_hat[3] --- *)
rX_Hat_3 := ((rA_3_1 * rX_Hat_Prior_1) + (rA_3_2 * rX_Hat_Prior_2) + (rA_3_3 * rX_Hat_Prior_3) + (rA_3_4 * rX_Hat_Prior_4) + (rA_3_5 * rX_Hat_Prior_5) + (rA_3_6 * rX_Hat_Prior_6) + (rA_3_7 * rX_Hat_Prior_7) + (rA_3_8 * rX_Hat_Prior_8)) + ((rB_3_1 * rU_Prev_1) + (rB_3_2 * rU_Prev_2) + (rB_3_3 * rU_Prev_3) + (rB_3_4 * rU_Prev_4)) + ((rL_3_1 * rY_Err_1) + (rL_3_2 * rY_Err_2) + (rL_3_3 * rY_Err_3) + (rL_3_4 * rY_Err_4));
(* --- State Estimation Propagation x_hat[4] --- *)
rX_Hat_4 := ((rA_4_1 * rX_Hat_Prior_1) + (rA_4_2 * rX_Hat_Prior_2) + (rA_4_3 * rX_Hat_Prior_3) + (rA_4_4 * rX_Hat_Prior_4) + (rA_4_5 * rX_Hat_Prior_5) + (rA_4_6 * rX_Hat_Prior_6) + (rA_4_7 * rX_Hat_Prior_7) + (rA_4_8 * rX_Hat_Prior_8)) + ((rB_4_1 * rU_Prev_1) + (rB_4_2 * rU_Prev_2) + (rB_4_3 * rU_Prev_3) + (rB_4_4 * rU_Prev_4)) + ((rL_4_1 * rY_Err_1) + (rL_4_2 * rY_Err_2) + (rL_4_3 * rY_Err_3) + (rL_4_4 * rY_Err_4));
(* --- State Estimation Propagation x_hat[5] --- *)
rX_Hat_5 := ((rA_5_1 * rX_Hat_Prior_1) + (rA_5_2 * rX_Hat_Prior_2) + (rA_5_3 * rX_Hat_Prior_3) + (rA_5_4 * rX_Hat_Prior_4) + (rA_5_5 * rX_Hat_Prior_5) + (rA_5_6 * rX_Hat_Prior_6) + (rA_5_7 * rX_Hat_Prior_7) + (rA_5_8 * rX_Hat_Prior_8)) + ((rB_5_1 * rU_Prev_1) + (rB_5_2 * rU_Prev_2) + (rB_5_3 * rU_Prev_3) + (rB_5_4 * rU_Prev_4)) + ((rL_5_1 * rY_Err_1) + (rL_5_2 * rY_Err_2) + (rL_5_3 * rY_Err_3) + (rL_5_4 * rY_Err_4));
(* --- State Estimation Propagation x_hat[6] --- *)
rX_Hat_6 := ((rA_6_1 * rX_Hat_Prior_1) + (rA_6_2 * rX_Hat_Prior_2) + (rA_6_3 * rX_Hat_Prior_3) + (rA_6_4 * rX_Hat_Prior_4) + (rA_6_5 * rX_Hat_Prior_5) + (rA_6_6 * rX_Hat_Prior_6) + (rA_6_7 * rX_Hat_Prior_7) + (rA_6_8 * rX_Hat_Prior_8)) + ((rB_6_1 * rU_Prev_1) + (rB_6_2 * rU_Prev_2) + (rB_6_3 * rU_Prev_3) + (rB_6_4 * rU_Prev_4)) + ((rL_6_1 * rY_Err_1) + (rL_6_2 * rY_Err_2) + (rL_6_3 * rY_Err_3) + (rL_6_4 * rY_Err_4));
(* --- State Estimation Propagation x_hat[7] --- *)
rX_Hat_7 := ((rA_7_1 * rX_Hat_Prior_1) + (rA_7_2 * rX_Hat_Prior_2) + (rA_7_3 * rX_Hat_Prior_3) + (rA_7_4 * rX_Hat_Prior_4) + (rA_7_5 * rX_Hat_Prior_5) + (rA_7_6 * rX_Hat_Prior_6) + (rA_7_7 * rX_Hat_Prior_7) + (rA_7_8 * rX_Hat_Prior_8)) + ((rB_7_1 * rU_Prev_1) + (rB_7_2 * rU_Prev_2) + (rB_7_3 * rU_Prev_3) + (rB_7_4 * rU_Prev_4)) + ((rL_7_1 * rY_Err_1) + (rL_7_2 * rY_Err_2) + (rL_7_3 * rY_Err_3) + (rL_7_4 * rY_Err_4));
(* --- State Estimation Propagation x_hat[8] --- *)
rX_Hat_8 := ((rA_8_1 * rX_Hat_Prior_1) + (rA_8_2 * rX_Hat_Prior_2) + (rA_8_3 * rX_Hat_Prior_3) + (rA_8_4 * rX_Hat_Prior_4) + (rA_8_5 * rX_Hat_Prior_5) + (rA_8_6 * rX_Hat_Prior_6) + (rA_8_7 * rX_Hat_Prior_7) + (rA_8_8 * rX_Hat_Prior_8)) + ((rB_8_1 * rU_Prev_1) + (rB_8_2 * rU_Prev_2) + (rB_8_3 * rU_Prev_3) + (rB_8_4 * rU_Prev_4)) + ((rL_8_1 * rY_Err_1) + (rL_8_2 * rY_Err_2) + (rL_8_3 * rY_Err_3) + (rL_8_4 * rY_Err_4));

(* Step 2.6: State Saturation Clamping & Physical Sanity Limits *)
rX_Hat_1 := MAX(0.0, MIN(25.0, rX_Hat_1));    (* Separator Web Tension: 0.0 to 25.0 N *)
rX_Hat_2 := MAX(-40.0, MIN(40.0, rX_Hat_2));  (* Dancer Roll Displacement: -40.0 to +40.0 mm *)
rX_Hat_3 := MAX(0.0, MIN(120.0, rX_Hat_3));   (* Separator Web Line Speed: 0.0 to 120.0 m/min *)
rX_Hat_4 := MAX(-50.0, MIN(50.0, rX_Hat_4));  (* Reciprocating Table Error: -50.0 to +50.0 mm *)
rX_Hat_5 := MAX(-500.0, MIN(500.0, rX_Hat_5));(* Anode Lateral Edge Drift: -500.0 to +500.0 um *)
rX_Hat_6 := MAX(-500.0, MIN(500.0, rX_Hat_6));(* Cathode Lateral Edge Drift: -500.0 to +500.0 um *)
rX_Hat_7 := MAX(-1000.0, MIN(1000.0, rX_Hat_7)); (* Stack Compaction Height Error: -1000.0 to +1000.0 um *)
rX_Hat_8 := MAX(15.0, MIN(150.0, rX_Hat_8));  (* Ultrasonic Tab Tack Temp: 15.0 to 150.0 deg C *)

(* Step 2.7: Map Estimated States to Controller Public Telemetry Outputs *)
rAct_EstimatedTension_N := rX_Hat_1;
rAct_EstimatedDancerError_mm := rX_Hat_2;
rAct_EstimatedWebVelocity_m_min := rX_Hat_3;
rAct_EstimatedTablePos_mm := rX_Hat_4;
rAct_EstimatedAnodeEdge_um := rX_Hat_5;
rAct_EstimatedCathodeEdge_um := rX_Hat_6;
rAct_EstimatedStackThickness_um := rX_Hat_7;
rAct_EstimatedWeldTemp_degC := rX_Hat_8;

(* ========================================================================================= *)
(* PHASE 3: RECEDING-HORIZON MPC OPTIMIZATION (N = 8 HORIZON, nx = 8, nu = 4)                *)
(*          Unrolled Prediction Rollout + Adjoint Gradient Backpropagation +                  *)
(*          Projected Gradient Descent (PGD) + Multi-Pass Refinement + Box/Slew Saturation    *)
(* ========================================================================================= *)

(* Step 3.1: Dynamic Battery Pouch Cell Stacking Reference Target Vector x_ref[1..8] *)
IF (iFSM_State = 6) AND (iFSM_ExecSubState >= 1) AND (iFSM_ExecSubState <= 6) THEN
    (* Active Separator Web Feeding, Stacking Laydown, Compaction & Ultrasonic Tacking *)
    rMPC_Ref_1 := MAX(1.5, rTargetSeparatorTension_N * rFSM_RampFactor); (* Separator Film Dynamic Tension [N] *)
    rMPC_Ref_2 := 0.0; (* Dynamic Dancer Linear Displacement Setpoint (Centered) [mm] *)
    rMPC_Ref_3 := MAX(5.0, rSeparatorRoll_WebSpeed_m_min * rFSM_RampFactor); (* Web Transport Speed [m/min] *)
    rMPC_Ref_4 := 0.0; (* Z-Fold Reciprocating Table Trajectory Tracking Error [mm] *)
    rMPC_Ref_5 := 0.0; (* Anode Foil Lateral Edge Offset Target [um] *)
    rMPC_Ref_6 := 0.0; (* Cathode Foil Lateral Edge Offset Target [um] *)
    rMPC_Ref_7 := 0.0; (* Stack Layer Compaction Thickness Deviation [um] *)
    rMPC_Ref_8 := 25.0 + (35.0 * rFSM_RampFactor); (* Ultrasonic Tab Tack Interface Temperature [deg C] *)
ELSE
    (* Machine Suspended / Idle / Stopped Reference State *)
    rMPC_Ref_1 := 0.0;
    rMPC_Ref_2 := 0.0;
    rMPC_Ref_3 := 0.0;
    rMPC_Ref_4 := 0.0;
    rMPC_Ref_5 := 0.0;
    rMPC_Ref_6 := 0.0;
    rMPC_Ref_7 := 0.0;
    rMPC_Ref_8 := 25.0;
END_IF;

(* Step 3.2: Warm-Start Horizon Control Sequence u[0..7, 1..4] via Receding Shift *)
IF (iFSM_State <> 6) OR (iFSM_ExecSubState < 1) OR (iFSM_ExecSubState > 6) THEN
    rMPC_U_0_1 := 0.0; (* Unwind torque warm-start [Nm] *)
    rMPC_U_0_2 := 2.50; (* Dancer baseline cylinder air pressure [bar] *)
    rMPC_U_0_3 := 0.0; (* EPC lateral steering speed warm-start [mm/s] *)
    rMPC_U_0_4 := 0.0; (* Ultrasonic generator power trim warm-start [%] *)
    rMPC_U_1_1 := 0.0; (* Unwind torque warm-start [Nm] *)
    rMPC_U_1_2 := 2.50; (* Dancer baseline cylinder air pressure [bar] *)
    rMPC_U_1_3 := 0.0; (* EPC lateral steering speed warm-start [mm/s] *)
    rMPC_U_1_4 := 0.0; (* Ultrasonic generator power trim warm-start [%] *)
    rMPC_U_2_1 := 0.0; (* Unwind torque warm-start [Nm] *)
    rMPC_U_2_2 := 2.50; (* Dancer baseline cylinder air pressure [bar] *)
    rMPC_U_2_3 := 0.0; (* EPC lateral steering speed warm-start [mm/s] *)
    rMPC_U_2_4 := 0.0; (* Ultrasonic generator power trim warm-start [%] *)
    rMPC_U_3_1 := 0.0; (* Unwind torque warm-start [Nm] *)
    rMPC_U_3_2 := 2.50; (* Dancer baseline cylinder air pressure [bar] *)
    rMPC_U_3_3 := 0.0; (* EPC lateral steering speed warm-start [mm/s] *)
    rMPC_U_3_4 := 0.0; (* Ultrasonic generator power trim warm-start [%] *)
    rMPC_U_4_1 := 0.0; (* Unwind torque warm-start [Nm] *)
    rMPC_U_4_2 := 2.50; (* Dancer baseline cylinder air pressure [bar] *)
    rMPC_U_4_3 := 0.0; (* EPC lateral steering speed warm-start [mm/s] *)
    rMPC_U_4_4 := 0.0; (* Ultrasonic generator power trim warm-start [%] *)
    rMPC_U_5_1 := 0.0; (* Unwind torque warm-start [Nm] *)
    rMPC_U_5_2 := 2.50; (* Dancer baseline cylinder air pressure [bar] *)
    rMPC_U_5_3 := 0.0; (* EPC lateral steering speed warm-start [mm/s] *)
    rMPC_U_5_4 := 0.0; (* Ultrasonic generator power trim warm-start [%] *)
    rMPC_U_6_1 := 0.0; (* Unwind torque warm-start [Nm] *)
    rMPC_U_6_2 := 2.50; (* Dancer baseline cylinder air pressure [bar] *)
    rMPC_U_6_3 := 0.0; (* EPC lateral steering speed warm-start [mm/s] *)
    rMPC_U_6_4 := 0.0; (* Ultrasonic generator power trim warm-start [%] *)
    rMPC_U_7_1 := 0.0; (* Unwind torque warm-start [Nm] *)
    rMPC_U_7_2 := 2.50; (* Dancer baseline cylinder air pressure [bar] *)
    rMPC_U_7_3 := 0.0; (* EPC lateral steering speed warm-start [mm/s] *)
    rMPC_U_7_4 := 0.0; (* Ultrasonic generator power trim warm-start [%] *)
ELSE
    (* Shift Horizon Optimal Sequence k+1 -> k for Receding Warm-Start *)
    rMPC_U_0_1 := rMPC_U_1_1;
    rMPC_U_0_2 := rMPC_U_1_2;
    rMPC_U_0_3 := rMPC_U_1_3;
    rMPC_U_0_4 := rMPC_U_1_4;
    rMPC_U_1_1 := rMPC_U_2_1;
    rMPC_U_1_2 := rMPC_U_2_2;
    rMPC_U_1_3 := rMPC_U_2_3;
    rMPC_U_1_4 := rMPC_U_2_4;
    rMPC_U_2_1 := rMPC_U_3_1;
    rMPC_U_2_2 := rMPC_U_3_2;
    rMPC_U_2_3 := rMPC_U_3_3;
    rMPC_U_2_4 := rMPC_U_3_4;
    rMPC_U_3_1 := rMPC_U_4_1;
    rMPC_U_3_2 := rMPC_U_4_2;
    rMPC_U_3_3 := rMPC_U_4_3;
    rMPC_U_3_4 := rMPC_U_4_4;
    rMPC_U_4_1 := rMPC_U_5_1;
    rMPC_U_4_2 := rMPC_U_5_2;
    rMPC_U_4_3 := rMPC_U_5_3;
    rMPC_U_4_4 := rMPC_U_5_4;
    rMPC_U_5_1 := rMPC_U_6_1;
    rMPC_U_5_2 := rMPC_U_6_2;
    rMPC_U_5_3 := rMPC_U_6_3;
    rMPC_U_5_4 := rMPC_U_6_4;
    rMPC_U_6_1 := rMPC_U_7_1;
    rMPC_U_6_2 := rMPC_U_7_2;
    rMPC_U_6_3 := rMPC_U_7_3;
    rMPC_U_6_4 := rMPC_U_7_4;
    rMPC_U_7_1 := rMPC_U_6_1;
    rMPC_U_7_2 := rMPC_U_6_2;
    rMPC_U_7_3 := rMPC_U_6_3;
    rMPC_U_7_4 := rMPC_U_6_4;
END_IF;

(* Step 3.3: Unrolled Forward Prediction Rollout Across N = 8 Horizon Steps (Pass 1) *)
(* --- Forward Horizon Step k + 1 --- *)
rMPC_X_1_1 := ((rA_1_1 * rX_Hat_1) + (rA_1_2 * rX_Hat_2) + (rA_1_3 * rX_Hat_3) + (rA_1_4 * rX_Hat_4) + (rA_1_5 * rX_Hat_5) + (rA_1_6 * rX_Hat_6) + (rA_1_7 * rX_Hat_7) + (rA_1_8 * rX_Hat_8)) + ((rB_1_1 * rMPC_U_0_1) + (rB_1_2 * rMPC_U_0_2) + (rB_1_3 * rMPC_U_0_3) + (rB_1_4 * rMPC_U_0_4));
rMPC_E_1_1 := rMPC_X_1_1 - rMPC_Ref_1;
rMPC_X_1_2 := ((rA_2_1 * rX_Hat_1) + (rA_2_2 * rX_Hat_2) + (rA_2_3 * rX_Hat_3) + (rA_2_4 * rX_Hat_4) + (rA_2_5 * rX_Hat_5) + (rA_2_6 * rX_Hat_6) + (rA_2_7 * rX_Hat_7) + (rA_2_8 * rX_Hat_8)) + ((rB_2_1 * rMPC_U_0_1) + (rB_2_2 * rMPC_U_0_2) + (rB_2_3 * rMPC_U_0_3) + (rB_2_4 * rMPC_U_0_4));
rMPC_E_1_2 := rMPC_X_1_2 - rMPC_Ref_2;
rMPC_X_1_3 := ((rA_3_1 * rX_Hat_1) + (rA_3_2 * rX_Hat_2) + (rA_3_3 * rX_Hat_3) + (rA_3_4 * rX_Hat_4) + (rA_3_5 * rX_Hat_5) + (rA_3_6 * rX_Hat_6) + (rA_3_7 * rX_Hat_7) + (rA_3_8 * rX_Hat_8)) + ((rB_3_1 * rMPC_U_0_1) + (rB_3_2 * rMPC_U_0_2) + (rB_3_3 * rMPC_U_0_3) + (rB_3_4 * rMPC_U_0_4));
rMPC_E_1_3 := rMPC_X_1_3 - rMPC_Ref_3;
rMPC_X_1_4 := ((rA_4_1 * rX_Hat_1) + (rA_4_2 * rX_Hat_2) + (rA_4_3 * rX_Hat_3) + (rA_4_4 * rX_Hat_4) + (rA_4_5 * rX_Hat_5) + (rA_4_6 * rX_Hat_6) + (rA_4_7 * rX_Hat_7) + (rA_4_8 * rX_Hat_8)) + ((rB_4_1 * rMPC_U_0_1) + (rB_4_2 * rMPC_U_0_2) + (rB_4_3 * rMPC_U_0_3) + (rB_4_4 * rMPC_U_0_4));
rMPC_E_1_4 := rMPC_X_1_4 - rMPC_Ref_4;
rMPC_X_1_5 := ((rA_5_1 * rX_Hat_1) + (rA_5_2 * rX_Hat_2) + (rA_5_3 * rX_Hat_3) + (rA_5_4 * rX_Hat_4) + (rA_5_5 * rX_Hat_5) + (rA_5_6 * rX_Hat_6) + (rA_5_7 * rX_Hat_7) + (rA_5_8 * rX_Hat_8)) + ((rB_5_1 * rMPC_U_0_1) + (rB_5_2 * rMPC_U_0_2) + (rB_5_3 * rMPC_U_0_3) + (rB_5_4 * rMPC_U_0_4));
rMPC_E_1_5 := rMPC_X_1_5 - rMPC_Ref_5;
rMPC_X_1_6 := ((rA_6_1 * rX_Hat_1) + (rA_6_2 * rX_Hat_2) + (rA_6_3 * rX_Hat_3) + (rA_6_4 * rX_Hat_4) + (rA_6_5 * rX_Hat_5) + (rA_6_6 * rX_Hat_6) + (rA_6_7 * rX_Hat_7) + (rA_6_8 * rX_Hat_8)) + ((rB_6_1 * rMPC_U_0_1) + (rB_6_2 * rMPC_U_0_2) + (rB_6_3 * rMPC_U_0_3) + (rB_6_4 * rMPC_U_0_4));
rMPC_E_1_6 := rMPC_X_1_6 - rMPC_Ref_6;
rMPC_X_1_7 := ((rA_7_1 * rX_Hat_1) + (rA_7_2 * rX_Hat_2) + (rA_7_3 * rX_Hat_3) + (rA_7_4 * rX_Hat_4) + (rA_7_5 * rX_Hat_5) + (rA_7_6 * rX_Hat_6) + (rA_7_7 * rX_Hat_7) + (rA_7_8 * rX_Hat_8)) + ((rB_7_1 * rMPC_U_0_1) + (rB_7_2 * rMPC_U_0_2) + (rB_7_3 * rMPC_U_0_3) + (rB_7_4 * rMPC_U_0_4));
rMPC_E_1_7 := rMPC_X_1_7 - rMPC_Ref_7;
rMPC_X_1_8 := ((rA_8_1 * rX_Hat_1) + (rA_8_2 * rX_Hat_2) + (rA_8_3 * rX_Hat_3) + (rA_8_4 * rX_Hat_4) + (rA_8_5 * rX_Hat_5) + (rA_8_6 * rX_Hat_6) + (rA_8_7 * rX_Hat_7) + (rA_8_8 * rX_Hat_8)) + ((rB_8_1 * rMPC_U_0_1) + (rB_8_2 * rMPC_U_0_2) + (rB_8_3 * rMPC_U_0_3) + (rB_8_4 * rMPC_U_0_4));
rMPC_E_1_8 := rMPC_X_1_8 - rMPC_Ref_8;

(* --- Forward Horizon Step k + 2 --- *)
rMPC_X_2_1 := ((rA_1_1 * rMPC_X_1_1) + (rA_1_2 * rMPC_X_1_2) + (rA_1_3 * rMPC_X_1_3) + (rA_1_4 * rMPC_X_1_4) + (rA_1_5 * rMPC_X_1_5) + (rA_1_6 * rMPC_X_1_6) + (rA_1_7 * rMPC_X_1_7) + (rA_1_8 * rMPC_X_1_8)) + ((rB_1_1 * rMPC_U_1_1) + (rB_1_2 * rMPC_U_1_2) + (rB_1_3 * rMPC_U_1_3) + (rB_1_4 * rMPC_U_1_4));
rMPC_E_2_1 := rMPC_X_2_1 - rMPC_Ref_1;
rMPC_X_2_2 := ((rA_2_1 * rMPC_X_1_1) + (rA_2_2 * rMPC_X_1_2) + (rA_2_3 * rMPC_X_1_3) + (rA_2_4 * rMPC_X_1_4) + (rA_2_5 * rMPC_X_1_5) + (rA_2_6 * rMPC_X_1_6) + (rA_2_7 * rMPC_X_1_7) + (rA_2_8 * rMPC_X_1_8)) + ((rB_2_1 * rMPC_U_1_1) + (rB_2_2 * rMPC_U_1_2) + (rB_2_3 * rMPC_U_1_3) + (rB_2_4 * rMPC_U_1_4));
rMPC_E_2_2 := rMPC_X_2_2 - rMPC_Ref_2;
rMPC_X_2_3 := ((rA_3_1 * rMPC_X_1_1) + (rA_3_2 * rMPC_X_1_2) + (rA_3_3 * rMPC_X_1_3) + (rA_3_4 * rMPC_X_1_4) + (rA_3_5 * rMPC_X_1_5) + (rA_3_6 * rMPC_X_1_6) + (rA_3_7 * rMPC_X_1_7) + (rA_3_8 * rMPC_X_1_8)) + ((rB_3_1 * rMPC_U_1_1) + (rB_3_2 * rMPC_U_1_2) + (rB_3_3 * rMPC_U_1_3) + (rB_3_4 * rMPC_U_1_4));
rMPC_E_2_3 := rMPC_X_2_3 - rMPC_Ref_3;
rMPC_X_2_4 := ((rA_4_1 * rMPC_X_1_1) + (rA_4_2 * rMPC_X_1_2) + (rA_4_3 * rMPC_X_1_3) + (rA_4_4 * rMPC_X_1_4) + (rA_4_5 * rMPC_X_1_5) + (rA_4_6 * rMPC_X_1_6) + (rA_4_7 * rMPC_X_1_7) + (rA_4_8 * rMPC_X_1_8)) + ((rB_4_1 * rMPC_U_1_1) + (rB_4_2 * rMPC_U_1_2) + (rB_4_3 * rMPC_U_1_3) + (rB_4_4 * rMPC_U_1_4));
rMPC_E_2_4 := rMPC_X_2_4 - rMPC_Ref_4;
rMPC_X_2_5 := ((rA_5_1 * rMPC_X_1_1) + (rA_5_2 * rMPC_X_1_2) + (rA_5_3 * rMPC_X_1_3) + (rA_5_4 * rMPC_X_1_4) + (rA_5_5 * rMPC_X_1_5) + (rA_5_6 * rMPC_X_1_6) + (rA_5_7 * rMPC_X_1_7) + (rA_5_8 * rMPC_X_1_8)) + ((rB_5_1 * rMPC_U_1_1) + (rB_5_2 * rMPC_U_1_2) + (rB_5_3 * rMPC_U_1_3) + (rB_5_4 * rMPC_U_1_4));
rMPC_E_2_5 := rMPC_X_2_5 - rMPC_Ref_5;
rMPC_X_2_6 := ((rA_6_1 * rMPC_X_1_1) + (rA_6_2 * rMPC_X_1_2) + (rA_6_3 * rMPC_X_1_3) + (rA_6_4 * rMPC_X_1_4) + (rA_6_5 * rMPC_X_1_5) + (rA_6_6 * rMPC_X_1_6) + (rA_6_7 * rMPC_X_1_7) + (rA_6_8 * rMPC_X_1_8)) + ((rB_6_1 * rMPC_U_1_1) + (rB_6_2 * rMPC_U_1_2) + (rB_6_3 * rMPC_U_1_3) + (rB_6_4 * rMPC_U_1_4));
rMPC_E_2_6 := rMPC_X_2_6 - rMPC_Ref_6;
rMPC_X_2_7 := ((rA_7_1 * rMPC_X_1_1) + (rA_7_2 * rMPC_X_1_2) + (rA_7_3 * rMPC_X_1_3) + (rA_7_4 * rMPC_X_1_4) + (rA_7_5 * rMPC_X_1_5) + (rA_7_6 * rMPC_X_1_6) + (rA_7_7 * rMPC_X_1_7) + (rA_7_8 * rMPC_X_1_8)) + ((rB_7_1 * rMPC_U_1_1) + (rB_7_2 * rMPC_U_1_2) + (rB_7_3 * rMPC_U_1_3) + (rB_7_4 * rMPC_U_1_4));
rMPC_E_2_7 := rMPC_X_2_7 - rMPC_Ref_7;
rMPC_X_2_8 := ((rA_8_1 * rMPC_X_1_1) + (rA_8_2 * rMPC_X_1_2) + (rA_8_3 * rMPC_X_1_3) + (rA_8_4 * rMPC_X_1_4) + (rA_8_5 * rMPC_X_1_5) + (rA_8_6 * rMPC_X_1_6) + (rA_8_7 * rMPC_X_1_7) + (rA_8_8 * rMPC_X_1_8)) + ((rB_8_1 * rMPC_U_1_1) + (rB_8_2 * rMPC_U_1_2) + (rB_8_3 * rMPC_U_1_3) + (rB_8_4 * rMPC_U_1_4));
rMPC_E_2_8 := rMPC_X_2_8 - rMPC_Ref_8;

(* --- Forward Horizon Step k + 3 --- *)
rMPC_X_3_1 := ((rA_1_1 * rMPC_X_2_1) + (rA_1_2 * rMPC_X_2_2) + (rA_1_3 * rMPC_X_2_3) + (rA_1_4 * rMPC_X_2_4) + (rA_1_5 * rMPC_X_2_5) + (rA_1_6 * rMPC_X_2_6) + (rA_1_7 * rMPC_X_2_7) + (rA_1_8 * rMPC_X_2_8)) + ((rB_1_1 * rMPC_U_2_1) + (rB_1_2 * rMPC_U_2_2) + (rB_1_3 * rMPC_U_2_3) + (rB_1_4 * rMPC_U_2_4));
rMPC_E_3_1 := rMPC_X_3_1 - rMPC_Ref_1;
rMPC_X_3_2 := ((rA_2_1 * rMPC_X_2_1) + (rA_2_2 * rMPC_X_2_2) + (rA_2_3 * rMPC_X_2_3) + (rA_2_4 * rMPC_X_2_4) + (rA_2_5 * rMPC_X_2_5) + (rA_2_6 * rMPC_X_2_6) + (rA_2_7 * rMPC_X_2_7) + (rA_2_8 * rMPC_X_2_8)) + ((rB_2_1 * rMPC_U_2_1) + (rB_2_2 * rMPC_U_2_2) + (rB_2_3 * rMPC_U_2_3) + (rB_2_4 * rMPC_U_2_4));
rMPC_E_3_2 := rMPC_X_3_2 - rMPC_Ref_2;
rMPC_X_3_3 := ((rA_3_1 * rMPC_X_2_1) + (rA_3_2 * rMPC_X_2_2) + (rA_3_3 * rMPC_X_2_3) + (rA_3_4 * rMPC_X_2_4) + (rA_3_5 * rMPC_X_2_5) + (rA_3_6 * rMPC_X_2_6) + (rA_3_7 * rMPC_X_2_7) + (rA_3_8 * rMPC_X_2_8)) + ((rB_3_1 * rMPC_U_2_1) + (rB_3_2 * rMPC_U_2_2) + (rB_3_3 * rMPC_U_2_3) + (rB_3_4 * rMPC_U_2_4));
rMPC_E_3_3 := rMPC_X_3_3 - rMPC_Ref_3;
rMPC_X_3_4 := ((rA_4_1 * rMPC_X_2_1) + (rA_4_2 * rMPC_X_2_2) + (rA_4_3 * rMPC_X_2_3) + (rA_4_4 * rMPC_X_2_4) + (rA_4_5 * rMPC_X_2_5) + (rA_4_6 * rMPC_X_2_6) + (rA_4_7 * rMPC_X_2_7) + (rA_4_8 * rMPC_X_2_8)) + ((rB_4_1 * rMPC_U_2_1) + (rB_4_2 * rMPC_U_2_2) + (rB_4_3 * rMPC_U_2_3) + (rB_4_4 * rMPC_U_2_4));
rMPC_E_3_4 := rMPC_X_3_4 - rMPC_Ref_4;
rMPC_X_3_5 := ((rA_5_1 * rMPC_X_2_1) + (rA_5_2 * rMPC_X_2_2) + (rA_5_3 * rMPC_X_2_3) + (rA_5_4 * rMPC_X_2_4) + (rA_5_5 * rMPC_X_2_5) + (rA_5_6 * rMPC_X_2_6) + (rA_5_7 * rMPC_X_2_7) + (rA_5_8 * rMPC_X_2_8)) + ((rB_5_1 * rMPC_U_2_1) + (rB_5_2 * rMPC_U_2_2) + (rB_5_3 * rMPC_U_2_3) + (rB_5_4 * rMPC_U_2_4));
rMPC_E_3_5 := rMPC_X_3_5 - rMPC_Ref_5;
rMPC_X_3_6 := ((rA_6_1 * rMPC_X_2_1) + (rA_6_2 * rMPC_X_2_2) + (rA_6_3 * rMPC_X_2_3) + (rA_6_4 * rMPC_X_2_4) + (rA_6_5 * rMPC_X_2_5) + (rA_6_6 * rMPC_X_2_6) + (rA_6_7 * rMPC_X_2_7) + (rA_6_8 * rMPC_X_2_8)) + ((rB_6_1 * rMPC_U_2_1) + (rB_6_2 * rMPC_U_2_2) + (rB_6_3 * rMPC_U_2_3) + (rB_6_4 * rMPC_U_2_4));
rMPC_E_3_6 := rMPC_X_3_6 - rMPC_Ref_6;
rMPC_X_3_7 := ((rA_7_1 * rMPC_X_2_1) + (rA_7_2 * rMPC_X_2_2) + (rA_7_3 * rMPC_X_2_3) + (rA_7_4 * rMPC_X_2_4) + (rA_7_5 * rMPC_X_2_5) + (rA_7_6 * rMPC_X_2_6) + (rA_7_7 * rMPC_X_2_7) + (rA_7_8 * rMPC_X_2_8)) + ((rB_7_1 * rMPC_U_2_1) + (rB_7_2 * rMPC_U_2_2) + (rB_7_3 * rMPC_U_2_3) + (rB_7_4 * rMPC_U_2_4));
rMPC_E_3_7 := rMPC_X_3_7 - rMPC_Ref_7;
rMPC_X_3_8 := ((rA_8_1 * rMPC_X_2_1) + (rA_8_2 * rMPC_X_2_2) + (rA_8_3 * rMPC_X_2_3) + (rA_8_4 * rMPC_X_2_4) + (rA_8_5 * rMPC_X_2_5) + (rA_8_6 * rMPC_X_2_6) + (rA_8_7 * rMPC_X_2_7) + (rA_8_8 * rMPC_X_2_8)) + ((rB_8_1 * rMPC_U_2_1) + (rB_8_2 * rMPC_U_2_2) + (rB_8_3 * rMPC_U_2_3) + (rB_8_4 * rMPC_U_2_4));
rMPC_E_3_8 := rMPC_X_3_8 - rMPC_Ref_8;

(* --- Forward Horizon Step k + 4 --- *)
rMPC_X_4_1 := ((rA_1_1 * rMPC_X_3_1) + (rA_1_2 * rMPC_X_3_2) + (rA_1_3 * rMPC_X_3_3) + (rA_1_4 * rMPC_X_3_4) + (rA_1_5 * rMPC_X_3_5) + (rA_1_6 * rMPC_X_3_6) + (rA_1_7 * rMPC_X_3_7) + (rA_1_8 * rMPC_X_3_8)) + ((rB_1_1 * rMPC_U_3_1) + (rB_1_2 * rMPC_U_3_2) + (rB_1_3 * rMPC_U_3_3) + (rB_1_4 * rMPC_U_3_4));
rMPC_E_4_1 := rMPC_X_4_1 - rMPC_Ref_1;
rMPC_X_4_2 := ((rA_2_1 * rMPC_X_3_1) + (rA_2_2 * rMPC_X_3_2) + (rA_2_3 * rMPC_X_3_3) + (rA_2_4 * rMPC_X_3_4) + (rA_2_5 * rMPC_X_3_5) + (rA_2_6 * rMPC_X_3_6) + (rA_2_7 * rMPC_X_3_7) + (rA_2_8 * rMPC_X_3_8)) + ((rB_2_1 * rMPC_U_3_1) + (rB_2_2 * rMPC_U_3_2) + (rB_2_3 * rMPC_U_3_3) + (rB_2_4 * rMPC_U_3_4));
rMPC_E_4_2 := rMPC_X_4_2 - rMPC_Ref_2;
rMPC_X_4_3 := ((rA_3_1 * rMPC_X_3_1) + (rA_3_2 * rMPC_X_3_2) + (rA_3_3 * rMPC_X_3_3) + (rA_3_4 * rMPC_X_3_4) + (rA_3_5 * rMPC_X_3_5) + (rA_3_6 * rMPC_X_3_6) + (rA_3_7 * rMPC_X_3_7) + (rA_3_8 * rMPC_X_3_8)) + ((rB_3_1 * rMPC_U_3_1) + (rB_3_2 * rMPC_U_3_2) + (rB_3_3 * rMPC_U_3_3) + (rB_3_4 * rMPC_U_3_4));
rMPC_E_4_3 := rMPC_X_4_3 - rMPC_Ref_3;
rMPC_X_4_4 := ((rA_4_1 * rMPC_X_3_1) + (rA_4_2 * rMPC_X_3_2) + (rA_4_3 * rMPC_X_3_3) + (rA_4_4 * rMPC_X_3_4) + (rA_4_5 * rMPC_X_3_5) + (rA_4_6 * rMPC_X_3_6) + (rA_4_7 * rMPC_X_3_7) + (rA_4_8 * rMPC_X_3_8)) + ((rB_4_1 * rMPC_U_3_1) + (rB_4_2 * rMPC_U_3_2) + (rB_4_3 * rMPC_U_3_3) + (rB_4_4 * rMPC_U_3_4));
rMPC_E_4_4 := rMPC_X_4_4 - rMPC_Ref_4;
rMPC_X_4_5 := ((rA_5_1 * rMPC_X_3_1) + (rA_5_2 * rMPC_X_3_2) + (rA_5_3 * rMPC_X_3_3) + (rA_5_4 * rMPC_X_3_4) + (rA_5_5 * rMPC_X_3_5) + (rA_5_6 * rMPC_X_3_6) + (rA_5_7 * rMPC_X_3_7) + (rA_5_8 * rMPC_X_3_8)) + ((rB_5_1 * rMPC_U_3_1) + (rB_5_2 * rMPC_U_3_2) + (rB_5_3 * rMPC_U_3_3) + (rB_5_4 * rMPC_U_3_4));
rMPC_E_4_5 := rMPC_X_4_5 - rMPC_Ref_5;
rMPC_X_4_6 := ((rA_6_1 * rMPC_X_3_1) + (rA_6_2 * rMPC_X_3_2) + (rA_6_3 * rMPC_X_3_3) + (rA_6_4 * rMPC_X_3_4) + (rA_6_5 * rMPC_X_3_5) + (rA_6_6 * rMPC_X_3_6) + (rA_6_7 * rMPC_X_3_7) + (rA_6_8 * rMPC_X_3_8)) + ((rB_6_1 * rMPC_U_3_1) + (rB_6_2 * rMPC_U_3_2) + (rB_6_3 * rMPC_U_3_3) + (rB_6_4 * rMPC_U_3_4));
rMPC_E_4_6 := rMPC_X_4_6 - rMPC_Ref_6;
rMPC_X_4_7 := ((rA_7_1 * rMPC_X_3_1) + (rA_7_2 * rMPC_X_3_2) + (rA_7_3 * rMPC_X_3_3) + (rA_7_4 * rMPC_X_3_4) + (rA_7_5 * rMPC_X_3_5) + (rA_7_6 * rMPC_X_3_6) + (rA_7_7 * rMPC_X_3_7) + (rA_7_8 * rMPC_X_3_8)) + ((rB_7_1 * rMPC_U_3_1) + (rB_7_2 * rMPC_U_3_2) + (rB_7_3 * rMPC_U_3_3) + (rB_7_4 * rMPC_U_3_4));
rMPC_E_4_7 := rMPC_X_4_7 - rMPC_Ref_7;
rMPC_X_4_8 := ((rA_8_1 * rMPC_X_3_1) + (rA_8_2 * rMPC_X_3_2) + (rA_8_3 * rMPC_X_3_3) + (rA_8_4 * rMPC_X_3_4) + (rA_8_5 * rMPC_X_3_5) + (rA_8_6 * rMPC_X_3_6) + (rA_8_7 * rMPC_X_3_7) + (rA_8_8 * rMPC_X_3_8)) + ((rB_8_1 * rMPC_U_3_1) + (rB_8_2 * rMPC_U_3_2) + (rB_8_3 * rMPC_U_3_3) + (rB_8_4 * rMPC_U_3_4));
rMPC_E_4_8 := rMPC_X_4_8 - rMPC_Ref_8;

(* --- Forward Horizon Step k + 5 --- *)
rMPC_X_5_1 := ((rA_1_1 * rMPC_X_4_1) + (rA_1_2 * rMPC_X_4_2) + (rA_1_3 * rMPC_X_4_3) + (rA_1_4 * rMPC_X_4_4) + (rA_1_5 * rMPC_X_4_5) + (rA_1_6 * rMPC_X_4_6) + (rA_1_7 * rMPC_X_4_7) + (rA_1_8 * rMPC_X_4_8)) + ((rB_1_1 * rMPC_U_4_1) + (rB_1_2 * rMPC_U_4_2) + (rB_1_3 * rMPC_U_4_3) + (rB_1_4 * rMPC_U_4_4));
rMPC_E_5_1 := rMPC_X_5_1 - rMPC_Ref_1;
rMPC_X_5_2 := ((rA_2_1 * rMPC_X_4_1) + (rA_2_2 * rMPC_X_4_2) + (rA_2_3 * rMPC_X_4_3) + (rA_2_4 * rMPC_X_4_4) + (rA_2_5 * rMPC_X_4_5) + (rA_2_6 * rMPC_X_4_6) + (rA_2_7 * rMPC_X_4_7) + (rA_2_8 * rMPC_X_4_8)) + ((rB_2_1 * rMPC_U_4_1) + (rB_2_2 * rMPC_U_4_2) + (rB_2_3 * rMPC_U_4_3) + (rB_2_4 * rMPC_U_4_4));
rMPC_E_5_2 := rMPC_X_5_2 - rMPC_Ref_2;
rMPC_X_5_3 := ((rA_3_1 * rMPC_X_4_1) + (rA_3_2 * rMPC_X_4_2) + (rA_3_3 * rMPC_X_4_3) + (rA_3_4 * rMPC_X_4_4) + (rA_3_5 * rMPC_X_4_5) + (rA_3_6 * rMPC_X_4_6) + (rA_3_7 * rMPC_X_4_7) + (rA_3_8 * rMPC_X_4_8)) + ((rB_3_1 * rMPC_U_4_1) + (rB_3_2 * rMPC_U_4_2) + (rB_3_3 * rMPC_U_4_3) + (rB_3_4 * rMPC_U_4_4));
rMPC_E_5_3 := rMPC_X_5_3 - rMPC_Ref_3;
rMPC_X_5_4 := ((rA_4_1 * rMPC_X_4_1) + (rA_4_2 * rMPC_X_4_2) + (rA_4_3 * rMPC_X_4_3) + (rA_4_4 * rMPC_X_4_4) + (rA_4_5 * rMPC_X_4_5) + (rA_4_6 * rMPC_X_4_6) + (rA_4_7 * rMPC_X_4_7) + (rA_4_8 * rMPC_X_4_8)) + ((rB_4_1 * rMPC_U_4_1) + (rB_4_2 * rMPC_U_4_2) + (rB_4_3 * rMPC_U_4_3) + (rB_4_4 * rMPC_U_4_4));
rMPC_E_5_4 := rMPC_X_5_4 - rMPC_Ref_4;
rMPC_X_5_5 := ((rA_5_1 * rMPC_X_4_1) + (rA_5_2 * rMPC_X_4_2) + (rA_5_3 * rMPC_X_4_3) + (rA_5_4 * rMPC_X_4_4) + (rA_5_5 * rMPC_X_4_5) + (rA_5_6 * rMPC_X_4_6) + (rA_5_7 * rMPC_X_4_7) + (rA_5_8 * rMPC_X_4_8)) + ((rB_5_1 * rMPC_U_4_1) + (rB_5_2 * rMPC_U_4_2) + (rB_5_3 * rMPC_U_4_3) + (rB_5_4 * rMPC_U_4_4));
rMPC_E_5_5 := rMPC_X_5_5 - rMPC_Ref_5;
rMPC_X_5_6 := ((rA_6_1 * rMPC_X_4_1) + (rA_6_2 * rMPC_X_4_2) + (rA_6_3 * rMPC_X_4_3) + (rA_6_4 * rMPC_X_4_4) + (rA_6_5 * rMPC_X_4_5) + (rA_6_6 * rMPC_X_4_6) + (rA_6_7 * rMPC_X_4_7) + (rA_6_8 * rMPC_X_4_8)) + ((rB_6_1 * rMPC_U_4_1) + (rB_6_2 * rMPC_U_4_2) + (rB_6_3 * rMPC_U_4_3) + (rB_6_4 * rMPC_U_4_4));
rMPC_E_5_6 := rMPC_X_5_6 - rMPC_Ref_6;
rMPC_X_5_7 := ((rA_7_1 * rMPC_X_4_1) + (rA_7_2 * rMPC_X_4_2) + (rA_7_3 * rMPC_X_4_3) + (rA_7_4 * rMPC_X_4_4) + (rA_7_5 * rMPC_X_4_5) + (rA_7_6 * rMPC_X_4_6) + (rA_7_7 * rMPC_X_4_7) + (rA_7_8 * rMPC_X_4_8)) + ((rB_7_1 * rMPC_U_4_1) + (rB_7_2 * rMPC_U_4_2) + (rB_7_3 * rMPC_U_4_3) + (rB_7_4 * rMPC_U_4_4));
rMPC_E_5_7 := rMPC_X_5_7 - rMPC_Ref_7;
rMPC_X_5_8 := ((rA_8_1 * rMPC_X_4_1) + (rA_8_2 * rMPC_X_4_2) + (rA_8_3 * rMPC_X_4_3) + (rA_8_4 * rMPC_X_4_4) + (rA_8_5 * rMPC_X_4_5) + (rA_8_6 * rMPC_X_4_6) + (rA_8_7 * rMPC_X_4_7) + (rA_8_8 * rMPC_X_4_8)) + ((rB_8_1 * rMPC_U_4_1) + (rB_8_2 * rMPC_U_4_2) + (rB_8_3 * rMPC_U_4_3) + (rB_8_4 * rMPC_U_4_4));
rMPC_E_5_8 := rMPC_X_5_8 - rMPC_Ref_8;

(* --- Forward Horizon Step k + 6 --- *)
rMPC_X_6_1 := ((rA_1_1 * rMPC_X_5_1) + (rA_1_2 * rMPC_X_5_2) + (rA_1_3 * rMPC_X_5_3) + (rA_1_4 * rMPC_X_5_4) + (rA_1_5 * rMPC_X_5_5) + (rA_1_6 * rMPC_X_5_6) + (rA_1_7 * rMPC_X_5_7) + (rA_1_8 * rMPC_X_5_8)) + ((rB_1_1 * rMPC_U_5_1) + (rB_1_2 * rMPC_U_5_2) + (rB_1_3 * rMPC_U_5_3) + (rB_1_4 * rMPC_U_5_4));
rMPC_E_6_1 := rMPC_X_6_1 - rMPC_Ref_1;
rMPC_X_6_2 := ((rA_2_1 * rMPC_X_5_1) + (rA_2_2 * rMPC_X_5_2) + (rA_2_3 * rMPC_X_5_3) + (rA_2_4 * rMPC_X_5_4) + (rA_2_5 * rMPC_X_5_5) + (rA_2_6 * rMPC_X_5_6) + (rA_2_7 * rMPC_X_5_7) + (rA_2_8 * rMPC_X_5_8)) + ((rB_2_1 * rMPC_U_5_1) + (rB_2_2 * rMPC_U_5_2) + (rB_2_3 * rMPC_U_5_3) + (rB_2_4 * rMPC_U_5_4));
rMPC_E_6_2 := rMPC_X_6_2 - rMPC_Ref_2;
rMPC_X_6_3 := ((rA_3_1 * rMPC_X_5_1) + (rA_3_2 * rMPC_X_5_2) + (rA_3_3 * rMPC_X_5_3) + (rA_3_4 * rMPC_X_5_4) + (rA_3_5 * rMPC_X_5_5) + (rA_3_6 * rMPC_X_5_6) + (rA_3_7 * rMPC_X_5_7) + (rA_3_8 * rMPC_X_5_8)) + ((rB_3_1 * rMPC_U_5_1) + (rB_3_2 * rMPC_U_5_2) + (rB_3_3 * rMPC_U_5_3) + (rB_3_4 * rMPC_U_5_4));
rMPC_E_6_3 := rMPC_X_6_3 - rMPC_Ref_3;
rMPC_X_6_4 := ((rA_4_1 * rMPC_X_5_1) + (rA_4_2 * rMPC_X_5_2) + (rA_4_3 * rMPC_X_5_3) + (rA_4_4 * rMPC_X_5_4) + (rA_4_5 * rMPC_X_5_5) + (rA_4_6 * rMPC_X_5_6) + (rA_4_7 * rMPC_X_5_7) + (rA_4_8 * rMPC_X_5_8)) + ((rB_4_1 * rMPC_U_5_1) + (rB_4_2 * rMPC_U_5_2) + (rB_4_3 * rMPC_U_5_3) + (rB_4_4 * rMPC_U_5_4));
rMPC_E_6_4 := rMPC_X_6_4 - rMPC_Ref_4;
rMPC_X_6_5 := ((rA_5_1 * rMPC_X_5_1) + (rA_5_2 * rMPC_X_5_2) + (rA_5_3 * rMPC_X_5_3) + (rA_5_4 * rMPC_X_5_4) + (rA_5_5 * rMPC_X_5_5) + (rA_5_6 * rMPC_X_5_6) + (rA_5_7 * rMPC_X_5_7) + (rA_5_8 * rMPC_X_5_8)) + ((rB_5_1 * rMPC_U_5_1) + (rB_5_2 * rMPC_U_5_2) + (rB_5_3 * rMPC_U_5_3) + (rB_5_4 * rMPC_U_5_4));
rMPC_E_6_5 := rMPC_X_6_5 - rMPC_Ref_5;
rMPC_X_6_6 := ((rA_6_1 * rMPC_X_5_1) + (rA_6_2 * rMPC_X_5_2) + (rA_6_3 * rMPC_X_5_3) + (rA_6_4 * rMPC_X_5_4) + (rA_6_5 * rMPC_X_5_5) + (rA_6_6 * rMPC_X_5_6) + (rA_6_7 * rMPC_X_5_7) + (rA_6_8 * rMPC_X_5_8)) + ((rB_6_1 * rMPC_U_5_1) + (rB_6_2 * rMPC_U_5_2) + (rB_6_3 * rMPC_U_5_3) + (rB_6_4 * rMPC_U_5_4));
rMPC_E_6_6 := rMPC_X_6_6 - rMPC_Ref_6;
rMPC_X_6_7 := ((rA_7_1 * rMPC_X_5_1) + (rA_7_2 * rMPC_X_5_2) + (rA_7_3 * rMPC_X_5_3) + (rA_7_4 * rMPC_X_5_4) + (rA_7_5 * rMPC_X_5_5) + (rA_7_6 * rMPC_X_5_6) + (rA_7_7 * rMPC_X_5_7) + (rA_7_8 * rMPC_X_5_8)) + ((rB_7_1 * rMPC_U_5_1) + (rB_7_2 * rMPC_U_5_2) + (rB_7_3 * rMPC_U_5_3) + (rB_7_4 * rMPC_U_5_4));
rMPC_E_6_7 := rMPC_X_6_7 - rMPC_Ref_7;
rMPC_X_6_8 := ((rA_8_1 * rMPC_X_5_1) + (rA_8_2 * rMPC_X_5_2) + (rA_8_3 * rMPC_X_5_3) + (rA_8_4 * rMPC_X_5_4) + (rA_8_5 * rMPC_X_5_5) + (rA_8_6 * rMPC_X_5_6) + (rA_8_7 * rMPC_X_5_7) + (rA_8_8 * rMPC_X_5_8)) + ((rB_8_1 * rMPC_U_5_1) + (rB_8_2 * rMPC_U_5_2) + (rB_8_3 * rMPC_U_5_3) + (rB_8_4 * rMPC_U_5_4));
rMPC_E_6_8 := rMPC_X_6_8 - rMPC_Ref_8;

(* --- Forward Horizon Step k + 7 --- *)
rMPC_X_7_1 := ((rA_1_1 * rMPC_X_6_1) + (rA_1_2 * rMPC_X_6_2) + (rA_1_3 * rMPC_X_6_3) + (rA_1_4 * rMPC_X_6_4) + (rA_1_5 * rMPC_X_6_5) + (rA_1_6 * rMPC_X_6_6) + (rA_1_7 * rMPC_X_6_7) + (rA_1_8 * rMPC_X_6_8)) + ((rB_1_1 * rMPC_U_6_1) + (rB_1_2 * rMPC_U_6_2) + (rB_1_3 * rMPC_U_6_3) + (rB_1_4 * rMPC_U_6_4));
rMPC_E_7_1 := rMPC_X_7_1 - rMPC_Ref_1;
rMPC_X_7_2 := ((rA_2_1 * rMPC_X_6_1) + (rA_2_2 * rMPC_X_6_2) + (rA_2_3 * rMPC_X_6_3) + (rA_2_4 * rMPC_X_6_4) + (rA_2_5 * rMPC_X_6_5) + (rA_2_6 * rMPC_X_6_6) + (rA_2_7 * rMPC_X_6_7) + (rA_2_8 * rMPC_X_6_8)) + ((rB_2_1 * rMPC_U_6_1) + (rB_2_2 * rMPC_U_6_2) + (rB_2_3 * rMPC_U_6_3) + (rB_2_4 * rMPC_U_6_4));
rMPC_E_7_2 := rMPC_X_7_2 - rMPC_Ref_2;
rMPC_X_7_3 := ((rA_3_1 * rMPC_X_6_1) + (rA_3_2 * rMPC_X_6_2) + (rA_3_3 * rMPC_X_6_3) + (rA_3_4 * rMPC_X_6_4) + (rA_3_5 * rMPC_X_6_5) + (rA_3_6 * rMPC_X_6_6) + (rA_3_7 * rMPC_X_6_7) + (rA_3_8 * rMPC_X_6_8)) + ((rB_3_1 * rMPC_U_6_1) + (rB_3_2 * rMPC_U_6_2) + (rB_3_3 * rMPC_U_6_3) + (rB_3_4 * rMPC_U_6_4));
rMPC_E_7_3 := rMPC_X_7_3 - rMPC_Ref_3;
rMPC_X_7_4 := ((rA_4_1 * rMPC_X_6_1) + (rA_4_2 * rMPC_X_6_2) + (rA_4_3 * rMPC_X_6_3) + (rA_4_4 * rMPC_X_6_4) + (rA_4_5 * rMPC_X_6_5) + (rA_4_6 * rMPC_X_6_6) + (rA_4_7 * rMPC_X_6_7) + (rA_4_8 * rMPC_X_6_8)) + ((rB_4_1 * rMPC_U_6_1) + (rB_4_2 * rMPC_U_6_2) + (rB_4_3 * rMPC_U_6_3) + (rB_4_4 * rMPC_U_6_4));
rMPC_E_7_4 := rMPC_X_7_4 - rMPC_Ref_4;
rMPC_X_7_5 := ((rA_5_1 * rMPC_X_6_1) + (rA_5_2 * rMPC_X_6_2) + (rA_5_3 * rMPC_X_6_3) + (rA_5_4 * rMPC_X_6_4) + (rA_5_5 * rMPC_X_6_5) + (rA_5_6 * rMPC_X_6_6) + (rA_5_7 * rMPC_X_6_7) + (rA_5_8 * rMPC_X_6_8)) + ((rB_5_1 * rMPC_U_6_1) + (rB_5_2 * rMPC_U_6_2) + (rB_5_3 * rMPC_U_6_3) + (rB_5_4 * rMPC_U_6_4));
rMPC_E_7_5 := rMPC_X_7_5 - rMPC_Ref_5;
rMPC_X_7_6 := ((rA_6_1 * rMPC_X_6_1) + (rA_6_2 * rMPC_X_6_2) + (rA_6_3 * rMPC_X_6_3) + (rA_6_4 * rMPC_X_6_4) + (rA_6_5 * rMPC_X_6_5) + (rA_6_6 * rMPC_X_6_6) + (rA_6_7 * rMPC_X_6_7) + (rA_6_8 * rMPC_X_6_8)) + ((rB_6_1 * rMPC_U_6_1) + (rB_6_2 * rMPC_U_6_2) + (rB_6_3 * rMPC_U_6_3) + (rB_6_4 * rMPC_U_6_4));
rMPC_E_7_6 := rMPC_X_7_6 - rMPC_Ref_6;
rMPC_X_7_7 := ((rA_7_1 * rMPC_X_6_1) + (rA_7_2 * rMPC_X_6_2) + (rA_7_3 * rMPC_X_6_3) + (rA_7_4 * rMPC_X_6_4) + (rA_7_5 * rMPC_X_6_5) + (rA_7_6 * rMPC_X_6_6) + (rA_7_7 * rMPC_X_6_7) + (rA_7_8 * rMPC_X_6_8)) + ((rB_7_1 * rMPC_U_6_1) + (rB_7_2 * rMPC_U_6_2) + (rB_7_3 * rMPC_U_6_3) + (rB_7_4 * rMPC_U_6_4));
rMPC_E_7_7 := rMPC_X_7_7 - rMPC_Ref_7;
rMPC_X_7_8 := ((rA_8_1 * rMPC_X_6_1) + (rA_8_2 * rMPC_X_6_2) + (rA_8_3 * rMPC_X_6_3) + (rA_8_4 * rMPC_X_6_4) + (rA_8_5 * rMPC_X_6_5) + (rA_8_6 * rMPC_X_6_6) + (rA_8_7 * rMPC_X_6_7) + (rA_8_8 * rMPC_X_6_8)) + ((rB_8_1 * rMPC_U_6_1) + (rB_8_2 * rMPC_U_6_2) + (rB_8_3 * rMPC_U_6_3) + (rB_8_4 * rMPC_U_6_4));
rMPC_E_7_8 := rMPC_X_7_8 - rMPC_Ref_8;

(* --- Forward Horizon Step k + 8 --- *)
rMPC_X_8_1 := ((rA_1_1 * rMPC_X_7_1) + (rA_1_2 * rMPC_X_7_2) + (rA_1_3 * rMPC_X_7_3) + (rA_1_4 * rMPC_X_7_4) + (rA_1_5 * rMPC_X_7_5) + (rA_1_6 * rMPC_X_7_6) + (rA_1_7 * rMPC_X_7_7) + (rA_1_8 * rMPC_X_7_8)) + ((rB_1_1 * rMPC_U_7_1) + (rB_1_2 * rMPC_U_7_2) + (rB_1_3 * rMPC_U_7_3) + (rB_1_4 * rMPC_U_7_4));
rMPC_E_8_1 := rMPC_X_8_1 - rMPC_Ref_1;
rMPC_X_8_2 := ((rA_2_1 * rMPC_X_7_1) + (rA_2_2 * rMPC_X_7_2) + (rA_2_3 * rMPC_X_7_3) + (rA_2_4 * rMPC_X_7_4) + (rA_2_5 * rMPC_X_7_5) + (rA_2_6 * rMPC_X_7_6) + (rA_2_7 * rMPC_X_7_7) + (rA_2_8 * rMPC_X_7_8)) + ((rB_2_1 * rMPC_U_7_1) + (rB_2_2 * rMPC_U_7_2) + (rB_2_3 * rMPC_U_7_3) + (rB_2_4 * rMPC_U_7_4));
rMPC_E_8_2 := rMPC_X_8_2 - rMPC_Ref_2;
rMPC_X_8_3 := ((rA_3_1 * rMPC_X_7_1) + (rA_3_2 * rMPC_X_7_2) + (rA_3_3 * rMPC_X_7_3) + (rA_3_4 * rMPC_X_7_4) + (rA_3_5 * rMPC_X_7_5) + (rA_3_6 * rMPC_X_7_6) + (rA_3_7 * rMPC_X_7_7) + (rA_3_8 * rMPC_X_7_8)) + ((rB_3_1 * rMPC_U_7_1) + (rB_3_2 * rMPC_U_7_2) + (rB_3_3 * rMPC_U_7_3) + (rB_3_4 * rMPC_U_7_4));
rMPC_E_8_3 := rMPC_X_8_3 - rMPC_Ref_3;
rMPC_X_8_4 := ((rA_4_1 * rMPC_X_7_1) + (rA_4_2 * rMPC_X_7_2) + (rA_4_3 * rMPC_X_7_3) + (rA_4_4 * rMPC_X_7_4) + (rA_4_5 * rMPC_X_7_5) + (rA_4_6 * rMPC_X_7_6) + (rA_4_7 * rMPC_X_7_7) + (rA_4_8 * rMPC_X_7_8)) + ((rB_4_1 * rMPC_U_7_1) + (rB_4_2 * rMPC_U_7_2) + (rB_4_3 * rMPC_U_7_3) + (rB_4_4 * rMPC_U_7_4));
rMPC_E_8_4 := rMPC_X_8_4 - rMPC_Ref_4;
rMPC_X_8_5 := ((rA_5_1 * rMPC_X_7_1) + (rA_5_2 * rMPC_X_7_2) + (rA_5_3 * rMPC_X_7_3) + (rA_5_4 * rMPC_X_7_4) + (rA_5_5 * rMPC_X_7_5) + (rA_5_6 * rMPC_X_7_6) + (rA_5_7 * rMPC_X_7_7) + (rA_5_8 * rMPC_X_7_8)) + ((rB_5_1 * rMPC_U_7_1) + (rB_5_2 * rMPC_U_7_2) + (rB_5_3 * rMPC_U_7_3) + (rB_5_4 * rMPC_U_7_4));
rMPC_E_8_5 := rMPC_X_8_5 - rMPC_Ref_5;
rMPC_X_8_6 := ((rA_6_1 * rMPC_X_7_1) + (rA_6_2 * rMPC_X_7_2) + (rA_6_3 * rMPC_X_7_3) + (rA_6_4 * rMPC_X_7_4) + (rA_6_5 * rMPC_X_7_5) + (rA_6_6 * rMPC_X_7_6) + (rA_6_7 * rMPC_X_7_7) + (rA_6_8 * rMPC_X_7_8)) + ((rB_6_1 * rMPC_U_7_1) + (rB_6_2 * rMPC_U_7_2) + (rB_6_3 * rMPC_U_7_3) + (rB_6_4 * rMPC_U_7_4));
rMPC_E_8_6 := rMPC_X_8_6 - rMPC_Ref_6;
rMPC_X_8_7 := ((rA_7_1 * rMPC_X_7_1) + (rA_7_2 * rMPC_X_7_2) + (rA_7_3 * rMPC_X_7_3) + (rA_7_4 * rMPC_X_7_4) + (rA_7_5 * rMPC_X_7_5) + (rA_7_6 * rMPC_X_7_6) + (rA_7_7 * rMPC_X_7_7) + (rA_7_8 * rMPC_X_7_8)) + ((rB_7_1 * rMPC_U_7_1) + (rB_7_2 * rMPC_U_7_2) + (rB_7_3 * rMPC_U_7_3) + (rB_7_4 * rMPC_U_7_4));
rMPC_E_8_7 := rMPC_X_8_7 - rMPC_Ref_7;
rMPC_X_8_8 := ((rA_8_1 * rMPC_X_7_1) + (rA_8_2 * rMPC_X_7_2) + (rA_8_3 * rMPC_X_7_3) + (rA_8_4 * rMPC_X_7_4) + (rA_8_5 * rMPC_X_7_5) + (rA_8_6 * rMPC_X_7_6) + (rA_8_7 * rMPC_X_7_7) + (rA_8_8 * rMPC_X_7_8)) + ((rB_8_1 * rMPC_U_7_1) + (rB_8_2 * rMPC_U_7_2) + (rB_8_3 * rMPC_U_7_3) + (rB_8_4 * rMPC_U_7_4));
rMPC_E_8_8 := rMPC_X_8_8 - rMPC_Ref_8;

(* Step 3.4: Unrolled Control Slew Delta & Quadratic Cost Functional Evaluation J (Pass 1) *)
rMPC_StageCostAccum := 0.0;
rMPC_ControlCostAccum := 0.0;
rMPC_DU_0_1 := rMPC_U_0_1 - rU_Prev_1;
rMPC_DU_0_2 := rMPC_U_0_2 - rU_Prev_2;
rMPC_DU_0_3 := rMPC_U_0_3 - rU_Prev_3;
rMPC_DU_0_4 := rMPC_U_0_4 - rU_Prev_4;
rMPC_ControlCostAccum := rMPC_ControlCostAccum
    + (rMPC_R_1 * rMPC_DU_0_1 * rMPC_DU_0_1)
    + (rMPC_R_2 * rMPC_DU_0_2 * rMPC_DU_0_2)
    + (rMPC_R_3 * rMPC_DU_0_3 * rMPC_DU_0_3)
    + (rMPC_R_4 * rMPC_DU_0_4 * rMPC_DU_0_4);
rMPC_DU_1_1 := rMPC_U_1_1 - rMPC_U_0_1;
rMPC_DU_1_2 := rMPC_U_1_2 - rMPC_U_0_2;
rMPC_DU_1_3 := rMPC_U_1_3 - rMPC_U_0_3;
rMPC_DU_1_4 := rMPC_U_1_4 - rMPC_U_0_4;
rMPC_ControlCostAccum := rMPC_ControlCostAccum
    + (rMPC_R_1 * rMPC_DU_1_1 * rMPC_DU_1_1)
    + (rMPC_R_2 * rMPC_DU_1_2 * rMPC_DU_1_2)
    + (rMPC_R_3 * rMPC_DU_1_3 * rMPC_DU_1_3)
    + (rMPC_R_4 * rMPC_DU_1_4 * rMPC_DU_1_4);
rMPC_DU_2_1 := rMPC_U_2_1 - rMPC_U_1_1;
rMPC_DU_2_2 := rMPC_U_2_2 - rMPC_U_1_2;
rMPC_DU_2_3 := rMPC_U_2_3 - rMPC_U_1_3;
rMPC_DU_2_4 := rMPC_U_2_4 - rMPC_U_1_4;
rMPC_ControlCostAccum := rMPC_ControlCostAccum
    + (rMPC_R_1 * rMPC_DU_2_1 * rMPC_DU_2_1)
    + (rMPC_R_2 * rMPC_DU_2_2 * rMPC_DU_2_2)
    + (rMPC_R_3 * rMPC_DU_2_3 * rMPC_DU_2_3)
    + (rMPC_R_4 * rMPC_DU_2_4 * rMPC_DU_2_4);
rMPC_DU_3_1 := rMPC_U_3_1 - rMPC_U_2_1;
rMPC_DU_3_2 := rMPC_U_3_2 - rMPC_U_2_2;
rMPC_DU_3_3 := rMPC_U_3_3 - rMPC_U_2_3;
rMPC_DU_3_4 := rMPC_U_3_4 - rMPC_U_2_4;
rMPC_ControlCostAccum := rMPC_ControlCostAccum
    + (rMPC_R_1 * rMPC_DU_3_1 * rMPC_DU_3_1)
    + (rMPC_R_2 * rMPC_DU_3_2 * rMPC_DU_3_2)
    + (rMPC_R_3 * rMPC_DU_3_3 * rMPC_DU_3_3)
    + (rMPC_R_4 * rMPC_DU_3_4 * rMPC_DU_3_4);
rMPC_DU_4_1 := rMPC_U_4_1 - rMPC_U_3_1;
rMPC_DU_4_2 := rMPC_U_4_2 - rMPC_U_3_2;
rMPC_DU_4_3 := rMPC_U_4_3 - rMPC_U_3_3;
rMPC_DU_4_4 := rMPC_U_4_4 - rMPC_U_3_4;
rMPC_ControlCostAccum := rMPC_ControlCostAccum
    + (rMPC_R_1 * rMPC_DU_4_1 * rMPC_DU_4_1)
    + (rMPC_R_2 * rMPC_DU_4_2 * rMPC_DU_4_2)
    + (rMPC_R_3 * rMPC_DU_4_3 * rMPC_DU_4_3)
    + (rMPC_R_4 * rMPC_DU_4_4 * rMPC_DU_4_4);
rMPC_DU_5_1 := rMPC_U_5_1 - rMPC_U_4_1;
rMPC_DU_5_2 := rMPC_U_5_2 - rMPC_U_4_2;
rMPC_DU_5_3 := rMPC_U_5_3 - rMPC_U_4_3;
rMPC_DU_5_4 := rMPC_U_5_4 - rMPC_U_4_4;
rMPC_ControlCostAccum := rMPC_ControlCostAccum
    + (rMPC_R_1 * rMPC_DU_5_1 * rMPC_DU_5_1)
    + (rMPC_R_2 * rMPC_DU_5_2 * rMPC_DU_5_2)
    + (rMPC_R_3 * rMPC_DU_5_3 * rMPC_DU_5_3)
    + (rMPC_R_4 * rMPC_DU_5_4 * rMPC_DU_5_4);
rMPC_DU_6_1 := rMPC_U_6_1 - rMPC_U_5_1;
rMPC_DU_6_2 := rMPC_U_6_2 - rMPC_U_5_2;
rMPC_DU_6_3 := rMPC_U_6_3 - rMPC_U_5_3;
rMPC_DU_6_4 := rMPC_U_6_4 - rMPC_U_5_4;
rMPC_ControlCostAccum := rMPC_ControlCostAccum
    + (rMPC_R_1 * rMPC_DU_6_1 * rMPC_DU_6_1)
    + (rMPC_R_2 * rMPC_DU_6_2 * rMPC_DU_6_2)
    + (rMPC_R_3 * rMPC_DU_6_3 * rMPC_DU_6_3)
    + (rMPC_R_4 * rMPC_DU_6_4 * rMPC_DU_6_4);
rMPC_DU_7_1 := rMPC_U_7_1 - rMPC_U_6_1;
rMPC_DU_7_2 := rMPC_U_7_2 - rMPC_U_6_2;
rMPC_DU_7_3 := rMPC_U_7_3 - rMPC_U_6_3;
rMPC_DU_7_4 := rMPC_U_7_4 - rMPC_U_6_4;
rMPC_ControlCostAccum := rMPC_ControlCostAccum
    + (rMPC_R_1 * rMPC_DU_7_1 * rMPC_DU_7_1)
    + (rMPC_R_2 * rMPC_DU_7_2 * rMPC_DU_7_2)
    + (rMPC_R_3 * rMPC_DU_7_3 * rMPC_DU_7_3)
    + (rMPC_R_4 * rMPC_DU_7_4 * rMPC_DU_7_4);

rMPC_StageCostAccum := rMPC_StageCostAccum
    + (rMPC_Q_1 * rMPC_E_1_1 * rMPC_E_1_1) + (rMPC_Q_2 * rMPC_E_1_2 * rMPC_E_1_2)
    + (rMPC_Q_3 * rMPC_E_1_3 * rMPC_E_1_3) + (rMPC_Q_4 * rMPC_E_1_4 * rMPC_E_1_4)
    + (rMPC_Q_5 * rMPC_E_1_5 * rMPC_E_1_5) + (rMPC_Q_6 * rMPC_E_1_6 * rMPC_E_1_6)
    + (rMPC_Q_7 * rMPC_E_1_7 * rMPC_E_1_7) + (rMPC_Q_8 * rMPC_E_1_8 * rMPC_E_1_8);
rMPC_StageCostAccum := rMPC_StageCostAccum
    + (rMPC_Q_1 * rMPC_E_2_1 * rMPC_E_2_1) + (rMPC_Q_2 * rMPC_E_2_2 * rMPC_E_2_2)
    + (rMPC_Q_3 * rMPC_E_2_3 * rMPC_E_2_3) + (rMPC_Q_4 * rMPC_E_2_4 * rMPC_E_2_4)
    + (rMPC_Q_5 * rMPC_E_2_5 * rMPC_E_2_5) + (rMPC_Q_6 * rMPC_E_2_6 * rMPC_E_2_6)
    + (rMPC_Q_7 * rMPC_E_2_7 * rMPC_E_2_7) + (rMPC_Q_8 * rMPC_E_2_8 * rMPC_E_2_8);
rMPC_StageCostAccum := rMPC_StageCostAccum
    + (rMPC_Q_1 * rMPC_E_3_1 * rMPC_E_3_1) + (rMPC_Q_2 * rMPC_E_3_2 * rMPC_E_3_2)
    + (rMPC_Q_3 * rMPC_E_3_3 * rMPC_E_3_3) + (rMPC_Q_4 * rMPC_E_3_4 * rMPC_E_3_4)
    + (rMPC_Q_5 * rMPC_E_3_5 * rMPC_E_3_5) + (rMPC_Q_6 * rMPC_E_3_6 * rMPC_E_3_6)
    + (rMPC_Q_7 * rMPC_E_3_7 * rMPC_E_3_7) + (rMPC_Q_8 * rMPC_E_3_8 * rMPC_E_3_8);
rMPC_StageCostAccum := rMPC_StageCostAccum
    + (rMPC_Q_1 * rMPC_E_4_1 * rMPC_E_4_1) + (rMPC_Q_2 * rMPC_E_4_2 * rMPC_E_4_2)
    + (rMPC_Q_3 * rMPC_E_4_3 * rMPC_E_4_3) + (rMPC_Q_4 * rMPC_E_4_4 * rMPC_E_4_4)
    + (rMPC_Q_5 * rMPC_E_4_5 * rMPC_E_4_5) + (rMPC_Q_6 * rMPC_E_4_6 * rMPC_E_4_6)
    + (rMPC_Q_7 * rMPC_E_4_7 * rMPC_E_4_7) + (rMPC_Q_8 * rMPC_E_4_8 * rMPC_E_4_8);
rMPC_StageCostAccum := rMPC_StageCostAccum
    + (rMPC_Q_1 * rMPC_E_5_1 * rMPC_E_5_1) + (rMPC_Q_2 * rMPC_E_5_2 * rMPC_E_5_2)
    + (rMPC_Q_3 * rMPC_E_5_3 * rMPC_E_5_3) + (rMPC_Q_4 * rMPC_E_5_4 * rMPC_E_5_4)
    + (rMPC_Q_5 * rMPC_E_5_5 * rMPC_E_5_5) + (rMPC_Q_6 * rMPC_E_5_6 * rMPC_E_5_6)
    + (rMPC_Q_7 * rMPC_E_5_7 * rMPC_E_5_7) + (rMPC_Q_8 * rMPC_E_5_8 * rMPC_E_5_8);
rMPC_StageCostAccum := rMPC_StageCostAccum
    + (rMPC_Q_1 * rMPC_E_6_1 * rMPC_E_6_1) + (rMPC_Q_2 * rMPC_E_6_2 * rMPC_E_6_2)
    + (rMPC_Q_3 * rMPC_E_6_3 * rMPC_E_6_3) + (rMPC_Q_4 * rMPC_E_6_4 * rMPC_E_6_4)
    + (rMPC_Q_5 * rMPC_E_6_5 * rMPC_E_6_5) + (rMPC_Q_6 * rMPC_E_6_6 * rMPC_E_6_6)
    + (rMPC_Q_7 * rMPC_E_6_7 * rMPC_E_6_7) + (rMPC_Q_8 * rMPC_E_6_8 * rMPC_E_6_8);
rMPC_StageCostAccum := rMPC_StageCostAccum
    + (rMPC_Q_1 * rMPC_E_7_1 * rMPC_E_7_1) + (rMPC_Q_2 * rMPC_E_7_2 * rMPC_E_7_2)
    + (rMPC_Q_3 * rMPC_E_7_3 * rMPC_E_7_3) + (rMPC_Q_4 * rMPC_E_7_4 * rMPC_E_7_4)
    + (rMPC_Q_5 * rMPC_E_7_5 * rMPC_E_7_5) + (rMPC_Q_6 * rMPC_E_7_6 * rMPC_E_7_6)
    + (rMPC_Q_7 * rMPC_E_7_7 * rMPC_E_7_7) + (rMPC_Q_8 * rMPC_E_7_8 * rMPC_E_7_8);

rMPC_TerminalCost := (rMPC_P_1 * rMPC_E_8_1 * rMPC_E_8_1) + (rMPC_P_2 * rMPC_E_8_2 * rMPC_E_8_2)
                  + (rMPC_P_3 * rMPC_E_8_3 * rMPC_E_8_3) + (rMPC_P_4 * rMPC_E_8_4 * rMPC_E_8_4)
                  + (rMPC_P_5 * rMPC_E_8_5 * rMPC_E_8_5) + (rMPC_P_6 * rMPC_E_8_6 * rMPC_E_8_6)
                  + (rMPC_P_7 * rMPC_E_8_7 * rMPC_E_8_7) + (rMPC_P_8 * rMPC_E_8_8 * rMPC_E_8_8);
rMPC_CostObjective := rMPC_StageCostAccum + rMPC_ControlCostAccum + rMPC_TerminalCost;

(* Step 3.5: Explicit Unrolled Adjoint Sensitivity Gradient & PGD Optimization (Pass 1) *)
IF (iFSM_State = 6) AND (iFSM_ExecSubState >= 1) AND (iFSM_ExecSubState <= 6) THEN
    (* --- Backward Gradient Evaluation at Horizon Step h = 7 --- *)
    rMPC_GradU_7_1 := 2.0 * ((rB_1_1 * rMPC_P_1 * rMPC_E_8_1) + (rB_2_1 * rMPC_P_2 * rMPC_E_8_2) + (rB_3_1 * rMPC_P_3 * rMPC_E_8_3) + (rB_4_1 * rMPC_P_4 * rMPC_E_8_4) + (rB_5_1 * rMPC_P_5 * rMPC_E_8_5) + (rB_6_1 * rMPC_P_6 * rMPC_E_8_6) + (rB_7_1 * rMPC_P_7 * rMPC_E_8_7) + (rB_8_1 * rMPC_P_8 * rMPC_E_8_8)) + 2.0 * (rMPC_R_1 * rMPC_DU_7_1);
    (* Projected Gradient Descent Update & Box Constraint Saturation u[7,1] *)
    rMPC_U_7_1 := rMPC_U_7_1 - (rMPC_StepAlpha_1 * rMPC_GradU_7_1);
    IF rMPC_U_7_1 < rMPC_Umin_1 THEN
        rMPC_U_7_1 := rMPC_Umin_1;
    ELSIF rMPC_U_7_1 > rMPC_Umax_1 THEN
        rMPC_U_7_1 := rMPC_Umax_1;
    END_IF;
    (* Slew-Rate Bound Clamping *)
    IF (rMPC_U_7_1 - rMPC_U_6_1) > rMPC_DUmax_1 THEN
        rMPC_U_7_1 := rMPC_U_6_1 + rMPC_DUmax_1;
    ELSIF (rMPC_U_7_1 - rMPC_U_6_1) < -rMPC_DUmax_1 THEN
        rMPC_U_7_1 := rMPC_U_6_1 - rMPC_DUmax_1;
    END_IF;
    rMPC_GradU_7_2 := 2.0 * ((rB_1_2 * rMPC_P_1 * rMPC_E_8_1) + (rB_2_2 * rMPC_P_2 * rMPC_E_8_2) + (rB_3_2 * rMPC_P_3 * rMPC_E_8_3) + (rB_4_2 * rMPC_P_4 * rMPC_E_8_4) + (rB_5_2 * rMPC_P_5 * rMPC_E_8_5) + (rB_6_2 * rMPC_P_6 * rMPC_E_8_6) + (rB_7_2 * rMPC_P_7 * rMPC_E_8_7) + (rB_8_2 * rMPC_P_8 * rMPC_E_8_8)) + 2.0 * (rMPC_R_2 * rMPC_DU_7_2);
    (* Projected Gradient Descent Update & Box Constraint Saturation u[7,2] *)
    rMPC_U_7_2 := rMPC_U_7_2 - (rMPC_StepAlpha_2 * rMPC_GradU_7_2);
    IF rMPC_U_7_2 < rMPC_Umin_2 THEN
        rMPC_U_7_2 := rMPC_Umin_2;
    ELSIF rMPC_U_7_2 > rMPC_Umax_2 THEN
        rMPC_U_7_2 := rMPC_Umax_2;
    END_IF;
    (* Slew-Rate Bound Clamping *)
    IF (rMPC_U_7_2 - rMPC_U_6_2) > rMPC_DUmax_2 THEN
        rMPC_U_7_2 := rMPC_U_6_2 + rMPC_DUmax_2;
    ELSIF (rMPC_U_7_2 - rMPC_U_6_2) < -rMPC_DUmax_2 THEN
        rMPC_U_7_2 := rMPC_U_6_2 - rMPC_DUmax_2;
    END_IF;
    rMPC_GradU_7_3 := 2.0 * ((rB_1_3 * rMPC_P_1 * rMPC_E_8_1) + (rB_2_3 * rMPC_P_2 * rMPC_E_8_2) + (rB_3_3 * rMPC_P_3 * rMPC_E_8_3) + (rB_4_3 * rMPC_P_4 * rMPC_E_8_4) + (rB_5_3 * rMPC_P_5 * rMPC_E_8_5) + (rB_6_3 * rMPC_P_6 * rMPC_E_8_6) + (rB_7_3 * rMPC_P_7 * rMPC_E_8_7) + (rB_8_3 * rMPC_P_8 * rMPC_E_8_8)) + 2.0 * (rMPC_R_3 * rMPC_DU_7_3);
    (* Projected Gradient Descent Update & Box Constraint Saturation u[7,3] *)
    rMPC_U_7_3 := rMPC_U_7_3 - (rMPC_StepAlpha_3 * rMPC_GradU_7_3);
    IF rMPC_U_7_3 < rMPC_Umin_3 THEN
        rMPC_U_7_3 := rMPC_Umin_3;
    ELSIF rMPC_U_7_3 > rMPC_Umax_3 THEN
        rMPC_U_7_3 := rMPC_Umax_3;
    END_IF;
    (* Slew-Rate Bound Clamping *)
    IF (rMPC_U_7_3 - rMPC_U_6_3) > rMPC_DUmax_3 THEN
        rMPC_U_7_3 := rMPC_U_6_3 + rMPC_DUmax_3;
    ELSIF (rMPC_U_7_3 - rMPC_U_6_3) < -rMPC_DUmax_3 THEN
        rMPC_U_7_3 := rMPC_U_6_3 - rMPC_DUmax_3;
    END_IF;
    rMPC_GradU_7_4 := 2.0 * ((rB_1_4 * rMPC_P_1 * rMPC_E_8_1) + (rB_2_4 * rMPC_P_2 * rMPC_E_8_2) + (rB_3_4 * rMPC_P_3 * rMPC_E_8_3) + (rB_4_4 * rMPC_P_4 * rMPC_E_8_4) + (rB_5_4 * rMPC_P_5 * rMPC_E_8_5) + (rB_6_4 * rMPC_P_6 * rMPC_E_8_6) + (rB_7_4 * rMPC_P_7 * rMPC_E_8_7) + (rB_8_4 * rMPC_P_8 * rMPC_E_8_8)) + 2.0 * (rMPC_R_4 * rMPC_DU_7_4);
    (* Projected Gradient Descent Update & Box Constraint Saturation u[7,4] *)
    rMPC_U_7_4 := rMPC_U_7_4 - (rMPC_StepAlpha_4 * rMPC_GradU_7_4);
    IF rMPC_U_7_4 < rMPC_Umin_4 THEN
        rMPC_U_7_4 := rMPC_Umin_4;
    ELSIF rMPC_U_7_4 > rMPC_Umax_4 THEN
        rMPC_U_7_4 := rMPC_Umax_4;
    END_IF;
    (* Slew-Rate Bound Clamping *)
    IF (rMPC_U_7_4 - rMPC_U_6_4) > rMPC_DUmax_4 THEN
        rMPC_U_7_4 := rMPC_U_6_4 + rMPC_DUmax_4;
    ELSIF (rMPC_U_7_4 - rMPC_U_6_4) < -rMPC_DUmax_4 THEN
        rMPC_U_7_4 := rMPC_U_6_4 - rMPC_DUmax_4;
    END_IF;

    (* --- Backward Gradient Evaluation at Horizon Step h = 6 --- *)
    rMPC_GradU_6_1 := 2.0 * ((rB_1_1 * rMPC_Q_1 * rMPC_E_7_1) + (rB_2_1 * rMPC_Q_2 * rMPC_E_7_2) + (rB_3_1 * rMPC_Q_3 * rMPC_E_7_3) + (rB_4_1 * rMPC_Q_4 * rMPC_E_7_4) + (rB_5_1 * rMPC_Q_5 * rMPC_E_7_5) + (rB_6_1 * rMPC_Q_6 * rMPC_E_7_6) + (rB_7_1 * rMPC_Q_7 * rMPC_E_7_7) + (rB_8_1 * rMPC_Q_8 * rMPC_E_7_8)) + 1.25 * ((rB_1_1 * rA_1_1 * rMPC_Q_1 * rMPC_E_8_1) + (rB_2_1 * rA_2_2 * rMPC_Q_2 * rMPC_E_8_2) + (rB_3_1 * rA_3_3 * rMPC_Q_3 * rMPC_E_8_3) + (rB_4_1 * rA_4_4 * rMPC_Q_4 * rMPC_E_8_4) + (rB_5_1 * rA_5_5 * rMPC_Q_5 * rMPC_E_8_5) + (rB_6_1 * rA_6_6 * rMPC_Q_6 * rMPC_E_8_6) + (rB_7_1 * rA_7_7 * rMPC_Q_7 * rMPC_E_8_7) + (rB_8_1 * rA_8_8 * rMPC_Q_8 * rMPC_E_8_8)) + 2.0 * (rMPC_R_1 * rMPC_DU_6_1);
    (* Projected Gradient Descent Update & Box Constraint Saturation u[6,1] *)
    rMPC_U_6_1 := rMPC_U_6_1 - (rMPC_StepAlpha_1 * rMPC_GradU_6_1);
    IF rMPC_U_6_1 < rMPC_Umin_1 THEN
        rMPC_U_6_1 := rMPC_Umin_1;
    ELSIF rMPC_U_6_1 > rMPC_Umax_1 THEN
        rMPC_U_6_1 := rMPC_Umax_1;
    END_IF;
    (* Slew-Rate Bound Clamping *)
    IF (rMPC_U_6_1 - rMPC_U_5_1) > rMPC_DUmax_1 THEN
        rMPC_U_6_1 := rMPC_U_5_1 + rMPC_DUmax_1;
    ELSIF (rMPC_U_6_1 - rMPC_U_5_1) < -rMPC_DUmax_1 THEN
        rMPC_U_6_1 := rMPC_U_5_1 - rMPC_DUmax_1;
    END_IF;
    rMPC_GradU_6_2 := 2.0 * ((rB_1_2 * rMPC_Q_1 * rMPC_E_7_1) + (rB_2_2 * rMPC_Q_2 * rMPC_E_7_2) + (rB_3_2 * rMPC_Q_3 * rMPC_E_7_3) + (rB_4_2 * rMPC_Q_4 * rMPC_E_7_4) + (rB_5_2 * rMPC_Q_5 * rMPC_E_7_5) + (rB_6_2 * rMPC_Q_6 * rMPC_E_7_6) + (rB_7_2 * rMPC_Q_7 * rMPC_E_7_7) + (rB_8_2 * rMPC_Q_8 * rMPC_E_7_8)) + 1.25 * ((rB_1_2 * rA_1_1 * rMPC_Q_1 * rMPC_E_8_1) + (rB_2_2 * rA_2_2 * rMPC_Q_2 * rMPC_E_8_2) + (rB_3_2 * rA_3_3 * rMPC_Q_3 * rMPC_E_8_3) + (rB_4_2 * rA_4_4 * rMPC_Q_4 * rMPC_E_8_4) + (rB_5_2 * rA_5_5 * rMPC_Q_5 * rMPC_E_8_5) + (rB_6_2 * rA_6_6 * rMPC_Q_6 * rMPC_E_8_6) + (rB_7_2 * rA_7_7 * rMPC_Q_7 * rMPC_E_8_7) + (rB_8_2 * rA_8_8 * rMPC_Q_8 * rMPC_E_8_8)) + 2.0 * (rMPC_R_2 * rMPC_DU_6_2);
    (* Projected Gradient Descent Update & Box Constraint Saturation u[6,2] *)
    rMPC_U_6_2 := rMPC_U_6_2 - (rMPC_StepAlpha_2 * rMPC_GradU_6_2);
    IF rMPC_U_6_2 < rMPC_Umin_2 THEN
        rMPC_U_6_2 := rMPC_Umin_2;
    ELSIF rMPC_U_6_2 > rMPC_Umax_2 THEN
        rMPC_U_6_2 := rMPC_Umax_2;
    END_IF;
    (* Slew-Rate Bound Clamping *)
    IF (rMPC_U_6_2 - rMPC_U_5_2) > rMPC_DUmax_2 THEN
        rMPC_U_6_2 := rMPC_U_5_2 + rMPC_DUmax_2;
    ELSIF (rMPC_U_6_2 - rMPC_U_5_2) < -rMPC_DUmax_2 THEN
        rMPC_U_6_2 := rMPC_U_5_2 - rMPC_DUmax_2;
    END_IF;
    rMPC_GradU_6_3 := 2.0 * ((rB_1_3 * rMPC_Q_1 * rMPC_E_7_1) + (rB_2_3 * rMPC_Q_2 * rMPC_E_7_2) + (rB_3_3 * rMPC_Q_3 * rMPC_E_7_3) + (rB_4_3 * rMPC_Q_4 * rMPC_E_7_4) + (rB_5_3 * rMPC_Q_5 * rMPC_E_7_5) + (rB_6_3 * rMPC_Q_6 * rMPC_E_7_6) + (rB_7_3 * rMPC_Q_7 * rMPC_E_7_7) + (rB_8_3 * rMPC_Q_8 * rMPC_E_7_8)) + 1.25 * ((rB_1_3 * rA_1_1 * rMPC_Q_1 * rMPC_E_8_1) + (rB_2_3 * rA_2_2 * rMPC_Q_2 * rMPC_E_8_2) + (rB_3_3 * rA_3_3 * rMPC_Q_3 * rMPC_E_8_3) + (rB_4_3 * rA_4_4 * rMPC_Q_4 * rMPC_E_8_4) + (rB_5_3 * rA_5_5 * rMPC_Q_5 * rMPC_E_8_5) + (rB_6_3 * rA_6_6 * rMPC_Q_6 * rMPC_E_8_6) + (rB_7_3 * rA_7_7 * rMPC_Q_7 * rMPC_E_8_7) + (rB_8_3 * rA_8_8 * rMPC_Q_8 * rMPC_E_8_8)) + 2.0 * (rMPC_R_3 * rMPC_DU_6_3);
    (* Projected Gradient Descent Update & Box Constraint Saturation u[6,3] *)
    rMPC_U_6_3 := rMPC_U_6_3 - (rMPC_StepAlpha_3 * rMPC_GradU_6_3);
    IF rMPC_U_6_3 < rMPC_Umin_3 THEN
        rMPC_U_6_3 := rMPC_Umin_3;
    ELSIF rMPC_U_6_3 > rMPC_Umax_3 THEN
        rMPC_U_6_3 := rMPC_Umax_3;
    END_IF;
    (* Slew-Rate Bound Clamping *)
    IF (rMPC_U_6_3 - rMPC_U_5_3) > rMPC_DUmax_3 THEN
        rMPC_U_6_3 := rMPC_U_5_3 + rMPC_DUmax_3;
    ELSIF (rMPC_U_6_3 - rMPC_U_5_3) < -rMPC_DUmax_3 THEN
        rMPC_U_6_3 := rMPC_U_5_3 - rMPC_DUmax_3;
    END_IF;
    rMPC_GradU_6_4 := 2.0 * ((rB_1_4 * rMPC_Q_1 * rMPC_E_7_1) + (rB_2_4 * rMPC_Q_2 * rMPC_E_7_2) + (rB_3_4 * rMPC_Q_3 * rMPC_E_7_3) + (rB_4_4 * rMPC_Q_4 * rMPC_E_7_4) + (rB_5_4 * rMPC_Q_5 * rMPC_E_7_5) + (rB_6_4 * rMPC_Q_6 * rMPC_E_7_6) + (rB_7_4 * rMPC_Q_7 * rMPC_E_7_7) + (rB_8_4 * rMPC_Q_8 * rMPC_E_7_8)) + 1.25 * ((rB_1_4 * rA_1_1 * rMPC_Q_1 * rMPC_E_8_1) + (rB_2_4 * rA_2_2 * rMPC_Q_2 * rMPC_E_8_2) + (rB_3_4 * rA_3_3 * rMPC_Q_3 * rMPC_E_8_3) + (rB_4_4 * rA_4_4 * rMPC_Q_4 * rMPC_E_8_4) + (rB_5_4 * rA_5_5 * rMPC_Q_5 * rMPC_E_8_5) + (rB_6_4 * rA_6_6 * rMPC_Q_6 * rMPC_E_8_6) + (rB_7_4 * rA_7_7 * rMPC_Q_7 * rMPC_E_8_7) + (rB_8_4 * rA_8_8 * rMPC_Q_8 * rMPC_E_8_8)) + 2.0 * (rMPC_R_4 * rMPC_DU_6_4);
    (* Projected Gradient Descent Update & Box Constraint Saturation u[6,4] *)
    rMPC_U_6_4 := rMPC_U_6_4 - (rMPC_StepAlpha_4 * rMPC_GradU_6_4);
    IF rMPC_U_6_4 < rMPC_Umin_4 THEN
        rMPC_U_6_4 := rMPC_Umin_4;
    ELSIF rMPC_U_6_4 > rMPC_Umax_4 THEN
        rMPC_U_6_4 := rMPC_Umax_4;
    END_IF;
    (* Slew-Rate Bound Clamping *)
    IF (rMPC_U_6_4 - rMPC_U_5_4) > rMPC_DUmax_4 THEN
        rMPC_U_6_4 := rMPC_U_5_4 + rMPC_DUmax_4;
    ELSIF (rMPC_U_6_4 - rMPC_U_5_4) < -rMPC_DUmax_4 THEN
        rMPC_U_6_4 := rMPC_U_5_4 - rMPC_DUmax_4;
    END_IF;

    (* --- Backward Gradient Evaluation at Horizon Step h = 5 --- *)
    rMPC_GradU_5_1 := 2.0 * ((rB_1_1 * rMPC_Q_1 * rMPC_E_6_1) + (rB_2_1 * rMPC_Q_2 * rMPC_E_6_2) + (rB_3_1 * rMPC_Q_3 * rMPC_E_6_3) + (rB_4_1 * rMPC_Q_4 * rMPC_E_6_4) + (rB_5_1 * rMPC_Q_5 * rMPC_E_6_5) + (rB_6_1 * rMPC_Q_6 * rMPC_E_6_6) + (rB_7_1 * rMPC_Q_7 * rMPC_E_6_7) + (rB_8_1 * rMPC_Q_8 * rMPC_E_6_8)) + 1.25 * ((rB_1_1 * rA_1_1 * rMPC_Q_1 * rMPC_E_7_1) + (rB_2_1 * rA_2_2 * rMPC_Q_2 * rMPC_E_7_2) + (rB_3_1 * rA_3_3 * rMPC_Q_3 * rMPC_E_7_3) + (rB_4_1 * rA_4_4 * rMPC_Q_4 * rMPC_E_7_4) + (rB_5_1 * rA_5_5 * rMPC_Q_5 * rMPC_E_7_5) + (rB_6_1 * rA_6_6 * rMPC_Q_6 * rMPC_E_7_6) + (rB_7_1 * rA_7_7 * rMPC_Q_7 * rMPC_E_7_7) + (rB_8_1 * rA_8_8 * rMPC_Q_8 * rMPC_E_7_8)) + 2.0 * (rMPC_R_1 * rMPC_DU_5_1);
    (* Projected Gradient Descent Update & Box Constraint Saturation u[5,1] *)
    rMPC_U_5_1 := rMPC_U_5_1 - (rMPC_StepAlpha_1 * rMPC_GradU_5_1);
    IF rMPC_U_5_1 < rMPC_Umin_1 THEN
        rMPC_U_5_1 := rMPC_Umin_1;
    ELSIF rMPC_U_5_1 > rMPC_Umax_1 THEN
        rMPC_U_5_1 := rMPC_Umax_1;
    END_IF;
    (* Slew-Rate Bound Clamping *)
    IF (rMPC_U_5_1 - rMPC_U_4_1) > rMPC_DUmax_1 THEN
        rMPC_U_5_1 := rMPC_U_4_1 + rMPC_DUmax_1;
    ELSIF (rMPC_U_5_1 - rMPC_U_4_1) < -rMPC_DUmax_1 THEN
        rMPC_U_5_1 := rMPC_U_4_1 - rMPC_DUmax_1;
    END_IF;
    rMPC_GradU_5_2 := 2.0 * ((rB_1_2 * rMPC_Q_1 * rMPC_E_6_1) + (rB_2_2 * rMPC_Q_2 * rMPC_E_6_2) + (rB_3_2 * rMPC_Q_3 * rMPC_E_6_3) + (rB_4_2 * rMPC_Q_4 * rMPC_E_6_4) + (rB_5_2 * rMPC_Q_5 * rMPC_E_6_5) + (rB_6_2 * rMPC_Q_6 * rMPC_E_6_6) + (rB_7_2 * rMPC_Q_7 * rMPC_E_6_7) + (rB_8_2 * rMPC_Q_8 * rMPC_E_6_8)) + 1.25 * ((rB_1_2 * rA_1_1 * rMPC_Q_1 * rMPC_E_7_1) + (rB_2_2 * rA_2_2 * rMPC_Q_2 * rMPC_E_7_2) + (rB_3_2 * rA_3_3 * rMPC_Q_3 * rMPC_E_7_3) + (rB_4_2 * rA_4_4 * rMPC_Q_4 * rMPC_E_7_4) + (rB_5_2 * rA_5_5 * rMPC_Q_5 * rMPC_E_7_5) + (rB_6_2 * rA_6_6 * rMPC_Q_6 * rMPC_E_7_6) + (rB_7_2 * rA_7_7 * rMPC_Q_7 * rMPC_E_7_7) + (rB_8_2 * rA_8_8 * rMPC_Q_8 * rMPC_E_7_8)) + 2.0 * (rMPC_R_2 * rMPC_DU_5_2);
    (* Projected Gradient Descent Update & Box Constraint Saturation u[5,2] *)
    rMPC_U_5_2 := rMPC_U_5_2 - (rMPC_StepAlpha_2 * rMPC_GradU_5_2);
    IF rMPC_U_5_2 < rMPC_Umin_2 THEN
        rMPC_U_5_2 := rMPC_Umin_2;
    ELSIF rMPC_U_5_2 > rMPC_Umax_2 THEN
        rMPC_U_5_2 := rMPC_Umax_2;
    END_IF;
    (* Slew-Rate Bound Clamping *)
    IF (rMPC_U_5_2 - rMPC_U_4_2) > rMPC_DUmax_2 THEN
        rMPC_U_5_2 := rMPC_U_4_2 + rMPC_DUmax_2;
    ELSIF (rMPC_U_5_2 - rMPC_U_4_2) < -rMPC_DUmax_2 THEN
        rMPC_U_5_2 := rMPC_U_4_2 - rMPC_DUmax_2;
    END_IF;
    rMPC_GradU_5_3 := 2.0 * ((rB_1_3 * rMPC_Q_1 * rMPC_E_6_1) + (rB_2_3 * rMPC_Q_2 * rMPC_E_6_2) + (rB_3_3 * rMPC_Q_3 * rMPC_E_6_3) + (rB_4_3 * rMPC_Q_4 * rMPC_E_6_4) + (rB_5_3 * rMPC_Q_5 * rMPC_E_6_5) + (rB_6_3 * rMPC_Q_6 * rMPC_E_6_6) + (rB_7_3 * rMPC_Q_7 * rMPC_E_6_7) + (rB_8_3 * rMPC_Q_8 * rMPC_E_6_8)) + 1.25 * ((rB_1_3 * rA_1_1 * rMPC_Q_1 * rMPC_E_7_1) + (rB_2_3 * rA_2_2 * rMPC_Q_2 * rMPC_E_7_2) + (rB_3_3 * rA_3_3 * rMPC_Q_3 * rMPC_E_7_3) + (rB_4_3 * rA_4_4 * rMPC_Q_4 * rMPC_E_7_4) + (rB_5_3 * rA_5_5 * rMPC_Q_5 * rMPC_E_7_5) + (rB_6_3 * rA_6_6 * rMPC_Q_6 * rMPC_E_7_6) + (rB_7_3 * rA_7_7 * rMPC_Q_7 * rMPC_E_7_7) + (rB_8_3 * rA_8_8 * rMPC_Q_8 * rMPC_E_7_8)) + 2.0 * (rMPC_R_3 * rMPC_DU_5_3);
    (* Projected Gradient Descent Update & Box Constraint Saturation u[5,3] *)
    rMPC_U_5_3 := rMPC_U_5_3 - (rMPC_StepAlpha_3 * rMPC_GradU_5_3);
    IF rMPC_U_5_3 < rMPC_Umin_3 THEN
        rMPC_U_5_3 := rMPC_Umin_3;
    ELSIF rMPC_U_5_3 > rMPC_Umax_3 THEN
        rMPC_U_5_3 := rMPC_Umax_3;
    END_IF;
    (* Slew-Rate Bound Clamping *)
    IF (rMPC_U_5_3 - rMPC_U_4_3) > rMPC_DUmax_3 THEN
        rMPC_U_5_3 := rMPC_U_4_3 + rMPC_DUmax_3;
    ELSIF (rMPC_U_5_3 - rMPC_U_4_3) < -rMPC_DUmax_3 THEN
        rMPC_U_5_3 := rMPC_U_4_3 - rMPC_DUmax_3;
    END_IF;
    rMPC_GradU_5_4 := 2.0 * ((rB_1_4 * rMPC_Q_1 * rMPC_E_6_1) + (rB_2_4 * rMPC_Q_2 * rMPC_E_6_2) + (rB_3_4 * rMPC_Q_3 * rMPC_E_6_3) + (rB_4_4 * rMPC_Q_4 * rMPC_E_6_4) + (rB_5_4 * rMPC_Q_5 * rMPC_E_6_5) + (rB_6_4 * rMPC_Q_6 * rMPC_E_6_6) + (rB_7_4 * rMPC_Q_7 * rMPC_E_6_7) + (rB_8_4 * rMPC_Q_8 * rMPC_E_6_8)) + 1.25 * ((rB_1_4 * rA_1_1 * rMPC_Q_1 * rMPC_E_7_1) + (rB_2_4 * rA_2_2 * rMPC_Q_2 * rMPC_E_7_2) + (rB_3_4 * rA_3_3 * rMPC_Q_3 * rMPC_E_7_3) + (rB_4_4 * rA_4_4 * rMPC_Q_4 * rMPC_E_7_4) + (rB_5_4 * rA_5_5 * rMPC_Q_5 * rMPC_E_7_5) + (rB_6_4 * rA_6_6 * rMPC_Q_6 * rMPC_E_7_6) + (rB_7_4 * rA_7_7 * rMPC_Q_7 * rMPC_E_7_7) + (rB_8_4 * rA_8_8 * rMPC_Q_8 * rMPC_E_7_8)) + 2.0 * (rMPC_R_4 * rMPC_DU_5_4);
    (* Projected Gradient Descent Update & Box Constraint Saturation u[5,4] *)
    rMPC_U_5_4 := rMPC_U_5_4 - (rMPC_StepAlpha_4 * rMPC_GradU_5_4);
    IF rMPC_U_5_4 < rMPC_Umin_4 THEN
        rMPC_U_5_4 := rMPC_Umin_4;
    ELSIF rMPC_U_5_4 > rMPC_Umax_4 THEN
        rMPC_U_5_4 := rMPC_Umax_4;
    END_IF;
    (* Slew-Rate Bound Clamping *)
    IF (rMPC_U_5_4 - rMPC_U_4_4) > rMPC_DUmax_4 THEN
        rMPC_U_5_4 := rMPC_U_4_4 + rMPC_DUmax_4;
    ELSIF (rMPC_U_5_4 - rMPC_U_4_4) < -rMPC_DUmax_4 THEN
        rMPC_U_5_4 := rMPC_U_4_4 - rMPC_DUmax_4;
    END_IF;

    (* --- Backward Gradient Evaluation at Horizon Step h = 4 --- *)
    rMPC_GradU_4_1 := 2.0 * ((rB_1_1 * rMPC_Q_1 * rMPC_E_5_1) + (rB_2_1 * rMPC_Q_2 * rMPC_E_5_2) + (rB_3_1 * rMPC_Q_3 * rMPC_E_5_3) + (rB_4_1 * rMPC_Q_4 * rMPC_E_5_4) + (rB_5_1 * rMPC_Q_5 * rMPC_E_5_5) + (rB_6_1 * rMPC_Q_6 * rMPC_E_5_6) + (rB_7_1 * rMPC_Q_7 * rMPC_E_5_7) + (rB_8_1 * rMPC_Q_8 * rMPC_E_5_8)) + 1.25 * ((rB_1_1 * rA_1_1 * rMPC_Q_1 * rMPC_E_6_1) + (rB_2_1 * rA_2_2 * rMPC_Q_2 * rMPC_E_6_2) + (rB_3_1 * rA_3_3 * rMPC_Q_3 * rMPC_E_6_3) + (rB_4_1 * rA_4_4 * rMPC_Q_4 * rMPC_E_6_4) + (rB_5_1 * rA_5_5 * rMPC_Q_5 * rMPC_E_6_5) + (rB_6_1 * rA_6_6 * rMPC_Q_6 * rMPC_E_6_6) + (rB_7_1 * rA_7_7 * rMPC_Q_7 * rMPC_E_6_7) + (rB_8_1 * rA_8_8 * rMPC_Q_8 * rMPC_E_6_8)) + 2.0 * (rMPC_R_1 * rMPC_DU_4_1);
    (* Projected Gradient Descent Update & Box Constraint Saturation u[4,1] *)
    rMPC_U_4_1 := rMPC_U_4_1 - (rMPC_StepAlpha_1 * rMPC_GradU_4_1);
    IF rMPC_U_4_1 < rMPC_Umin_1 THEN
        rMPC_U_4_1 := rMPC_Umin_1;
    ELSIF rMPC_U_4_1 > rMPC_Umax_1 THEN
        rMPC_U_4_1 := rMPC_Umax_1;
    END_IF;
    (* Slew-Rate Bound Clamping *)
    IF (rMPC_U_4_1 - rMPC_U_3_1) > rMPC_DUmax_1 THEN
        rMPC_U_4_1 := rMPC_U_3_1 + rMPC_DUmax_1;
    ELSIF (rMPC_U_4_1 - rMPC_U_3_1) < -rMPC_DUmax_1 THEN
        rMPC_U_4_1 := rMPC_U_3_1 - rMPC_DUmax_1;
    END_IF;
    rMPC_GradU_4_2 := 2.0 * ((rB_1_2 * rMPC_Q_1 * rMPC_E_5_1) + (rB_2_2 * rMPC_Q_2 * rMPC_E_5_2) + (rB_3_2 * rMPC_Q_3 * rMPC_E_5_3) + (rB_4_2 * rMPC_Q_4 * rMPC_E_5_4) + (rB_5_2 * rMPC_Q_5 * rMPC_E_5_5) + (rB_6_2 * rMPC_Q_6 * rMPC_E_5_6) + (rB_7_2 * rMPC_Q_7 * rMPC_E_5_7) + (rB_8_2 * rMPC_Q_8 * rMPC_E_5_8)) + 1.25 * ((rB_1_2 * rA_1_1 * rMPC_Q_1 * rMPC_E_6_1) + (rB_2_2 * rA_2_2 * rMPC_Q_2 * rMPC_E_6_2) + (rB_3_2 * rA_3_3 * rMPC_Q_3 * rMPC_E_6_3) + (rB_4_2 * rA_4_4 * rMPC_Q_4 * rMPC_E_6_4) + (rB_5_2 * rA_5_5 * rMPC_Q_5 * rMPC_E_6_5) + (rB_6_2 * rA_6_6 * rMPC_Q_6 * rMPC_E_6_6) + (rB_7_2 * rA_7_7 * rMPC_Q_7 * rMPC_E_6_7) + (rB_8_2 * rA_8_8 * rMPC_Q_8 * rMPC_E_6_8)) + 2.0 * (rMPC_R_2 * rMPC_DU_4_2);
    (* Projected Gradient Descent Update & Box Constraint Saturation u[4,2] *)
    rMPC_U_4_2 := rMPC_U_4_2 - (rMPC_StepAlpha_2 * rMPC_GradU_4_2);
    IF rMPC_U_4_2 < rMPC_Umin_2 THEN
        rMPC_U_4_2 := rMPC_Umin_2;
    ELSIF rMPC_U_4_2 > rMPC_Umax_2 THEN
        rMPC_U_4_2 := rMPC_Umax_2;
    END_IF;
    (* Slew-Rate Bound Clamping *)
    IF (rMPC_U_4_2 - rMPC_U_3_2) > rMPC_DUmax_2 THEN
        rMPC_U_4_2 := rMPC_U_3_2 + rMPC_DUmax_2;
    ELSIF (rMPC_U_4_2 - rMPC_U_3_2) < -rMPC_DUmax_2 THEN
        rMPC_U_4_2 := rMPC_U_3_2 - rMPC_DUmax_2;
    END_IF;
    rMPC_GradU_4_3 := 2.0 * ((rB_1_3 * rMPC_Q_1 * rMPC_E_5_1) + (rB_2_3 * rMPC_Q_2 * rMPC_E_5_2) + (rB_3_3 * rMPC_Q_3 * rMPC_E_5_3) + (rB_4_3 * rMPC_Q_4 * rMPC_E_5_4) + (rB_5_3 * rMPC_Q_5 * rMPC_E_5_5) + (rB_6_3 * rMPC_Q_6 * rMPC_E_5_6) + (rB_7_3 * rMPC_Q_7 * rMPC_E_5_7) + (rB_8_3 * rMPC_Q_8 * rMPC_E_5_8)) + 1.25 * ((rB_1_3 * rA_1_1 * rMPC_Q_1 * rMPC_E_6_1) + (rB_2_3 * rA_2_2 * rMPC_Q_2 * rMPC_E_6_2) + (rB_3_3 * rA_3_3 * rMPC_Q_3 * rMPC_E_6_3) + (rB_4_3 * rA_4_4 * rMPC_Q_4 * rMPC_E_6_4) + (rB_5_3 * rA_5_5 * rMPC_Q_5 * rMPC_E_6_5) + (rB_6_3 * rA_6_6 * rMPC_Q_6 * rMPC_E_6_6) + (rB_7_3 * rA_7_7 * rMPC_Q_7 * rMPC_E_6_7) + (rB_8_3 * rA_8_8 * rMPC_Q_8 * rMPC_E_6_8)) + 2.0 * (rMPC_R_3 * rMPC_DU_4_3);
    (* Projected Gradient Descent Update & Box Constraint Saturation u[4,3] *)
    rMPC_U_4_3 := rMPC_U_4_3 - (rMPC_StepAlpha_3 * rMPC_GradU_4_3);
    IF rMPC_U_4_3 < rMPC_Umin_3 THEN
        rMPC_U_4_3 := rMPC_Umin_3;
    ELSIF rMPC_U_4_3 > rMPC_Umax_3 THEN
        rMPC_U_4_3 := rMPC_Umax_3;
    END_IF;
    (* Slew-Rate Bound Clamping *)
    IF (rMPC_U_4_3 - rMPC_U_3_3) > rMPC_DUmax_3 THEN
        rMPC_U_4_3 := rMPC_U_3_3 + rMPC_DUmax_3;
    ELSIF (rMPC_U_4_3 - rMPC_U_3_3) < -rMPC_DUmax_3 THEN
        rMPC_U_4_3 := rMPC_U_3_3 - rMPC_DUmax_3;
    END_IF;
    rMPC_GradU_4_4 := 2.0 * ((rB_1_4 * rMPC_Q_1 * rMPC_E_5_1) + (rB_2_4 * rMPC_Q_2 * rMPC_E_5_2) + (rB_3_4 * rMPC_Q_3 * rMPC_E_5_3) + (rB_4_4 * rMPC_Q_4 * rMPC_E_5_4) + (rB_5_4 * rMPC_Q_5 * rMPC_E_5_5) + (rB_6_4 * rMPC_Q_6 * rMPC_E_5_6) + (rB_7_4 * rMPC_Q_7 * rMPC_E_5_7) + (rB_8_4 * rMPC_Q_8 * rMPC_E_5_8)) + 1.25 * ((rB_1_4 * rA_1_1 * rMPC_Q_1 * rMPC_E_6_1) + (rB_2_4 * rA_2_2 * rMPC_Q_2 * rMPC_E_6_2) + (rB_3_4 * rA_3_3 * rMPC_Q_3 * rMPC_E_6_3) + (rB_4_4 * rA_4_4 * rMPC_Q_4 * rMPC_E_6_4) + (rB_5_4 * rA_5_5 * rMPC_Q_5 * rMPC_E_6_5) + (rB_6_4 * rA_6_6 * rMPC_Q_6 * rMPC_E_6_6) + (rB_7_4 * rA_7_7 * rMPC_Q_7 * rMPC_E_6_7) + (rB_8_4 * rA_8_8 * rMPC_Q_8 * rMPC_E_6_8)) + 2.0 * (rMPC_R_4 * rMPC_DU_4_4);
    (* Projected Gradient Descent Update & Box Constraint Saturation u[4,4] *)
    rMPC_U_4_4 := rMPC_U_4_4 - (rMPC_StepAlpha_4 * rMPC_GradU_4_4);
    IF rMPC_U_4_4 < rMPC_Umin_4 THEN
        rMPC_U_4_4 := rMPC_Umin_4;
    ELSIF rMPC_U_4_4 > rMPC_Umax_4 THEN
        rMPC_U_4_4 := rMPC_Umax_4;
    END_IF;
    (* Slew-Rate Bound Clamping *)
    IF (rMPC_U_4_4 - rMPC_U_3_4) > rMPC_DUmax_4 THEN
        rMPC_U_4_4 := rMPC_U_3_4 + rMPC_DUmax_4;
    ELSIF (rMPC_U_4_4 - rMPC_U_3_4) < -rMPC_DUmax_4 THEN
        rMPC_U_4_4 := rMPC_U_3_4 - rMPC_DUmax_4;
    END_IF;

    (* --- Backward Gradient Evaluation at Horizon Step h = 3 --- *)
    rMPC_GradU_3_1 := 2.0 * ((rB_1_1 * rMPC_Q_1 * rMPC_E_4_1) + (rB_2_1 * rMPC_Q_2 * rMPC_E_4_2) + (rB_3_1 * rMPC_Q_3 * rMPC_E_4_3) + (rB_4_1 * rMPC_Q_4 * rMPC_E_4_4) + (rB_5_1 * rMPC_Q_5 * rMPC_E_4_5) + (rB_6_1 * rMPC_Q_6 * rMPC_E_4_6) + (rB_7_1 * rMPC_Q_7 * rMPC_E_4_7) + (rB_8_1 * rMPC_Q_8 * rMPC_E_4_8)) + 1.25 * ((rB_1_1 * rA_1_1 * rMPC_Q_1 * rMPC_E_5_1) + (rB_2_1 * rA_2_2 * rMPC_Q_2 * rMPC_E_5_2) + (rB_3_1 * rA_3_3 * rMPC_Q_3 * rMPC_E_5_3) + (rB_4_1 * rA_4_4 * rMPC_Q_4 * rMPC_E_5_4) + (rB_5_1 * rA_5_5 * rMPC_Q_5 * rMPC_E_5_5) + (rB_6_1 * rA_6_6 * rMPC_Q_6 * rMPC_E_5_6) + (rB_7_1 * rA_7_7 * rMPC_Q_7 * rMPC_E_5_7) + (rB_8_1 * rA_8_8 * rMPC_Q_8 * rMPC_E_5_8)) + 2.0 * (rMPC_R_1 * rMPC_DU_3_1);
    (* Projected Gradient Descent Update & Box Constraint Saturation u[3,1] *)
    rMPC_U_3_1 := rMPC_U_3_1 - (rMPC_StepAlpha_1 * rMPC_GradU_3_1);
    IF rMPC_U_3_1 < rMPC_Umin_1 THEN
        rMPC_U_3_1 := rMPC_Umin_1;
    ELSIF rMPC_U_3_1 > rMPC_Umax_1 THEN
        rMPC_U_3_1 := rMPC_Umax_1;
    END_IF;
    (* Slew-Rate Bound Clamping *)
    IF (rMPC_U_3_1 - rMPC_U_2_1) > rMPC_DUmax_1 THEN
        rMPC_U_3_1 := rMPC_U_2_1 + rMPC_DUmax_1;
    ELSIF (rMPC_U_3_1 - rMPC_U_2_1) < -rMPC_DUmax_1 THEN
        rMPC_U_3_1 := rMPC_U_2_1 - rMPC_DUmax_1;
    END_IF;
    rMPC_GradU_3_2 := 2.0 * ((rB_1_2 * rMPC_Q_1 * rMPC_E_4_1) + (rB_2_2 * rMPC_Q_2 * rMPC_E_4_2) + (rB_3_2 * rMPC_Q_3 * rMPC_E_4_3) + (rB_4_2 * rMPC_Q_4 * rMPC_E_4_4) + (rB_5_2 * rMPC_Q_5 * rMPC_E_4_5) + (rB_6_2 * rMPC_Q_6 * rMPC_E_4_6) + (rB_7_2 * rMPC_Q_7 * rMPC_E_4_7) + (rB_8_2 * rMPC_Q_8 * rMPC_E_4_8)) + 1.25 * ((rB_1_2 * rA_1_1 * rMPC_Q_1 * rMPC_E_5_1) + (rB_2_2 * rA_2_2 * rMPC_Q_2 * rMPC_E_5_2) + (rB_3_2 * rA_3_3 * rMPC_Q_3 * rMPC_E_5_3) + (rB_4_2 * rA_4_4 * rMPC_Q_4 * rMPC_E_5_4) + (rB_5_2 * rA_5_5 * rMPC_Q_5 * rMPC_E_5_5) + (rB_6_2 * rA_6_6 * rMPC_Q_6 * rMPC_E_5_6) + (rB_7_2 * rA_7_7 * rMPC_Q_7 * rMPC_E_5_7) + (rB_8_2 * rA_8_8 * rMPC_Q_8 * rMPC_E_5_8)) + 2.0 * (rMPC_R_2 * rMPC_DU_3_2);
    (* Projected Gradient Descent Update & Box Constraint Saturation u[3,2] *)
    rMPC_U_3_2 := rMPC_U_3_2 - (rMPC_StepAlpha_2 * rMPC_GradU_3_2);
    IF rMPC_U_3_2 < rMPC_Umin_2 THEN
        rMPC_U_3_2 := rMPC_Umin_2;
    ELSIF rMPC_U_3_2 > rMPC_Umax_2 THEN
        rMPC_U_3_2 := rMPC_Umax_2;
    END_IF;
    (* Slew-Rate Bound Clamping *)
    IF (rMPC_U_3_2 - rMPC_U_2_2) > rMPC_DUmax_2 THEN
        rMPC_U_3_2 := rMPC_U_2_2 + rMPC_DUmax_2;
    ELSIF (rMPC_U_3_2 - rMPC_U_2_2) < -rMPC_DUmax_2 THEN
        rMPC_U_3_2 := rMPC_U_2_2 - rMPC_DUmax_2;
    END_IF;
    rMPC_GradU_3_3 := 2.0 * ((rB_1_3 * rMPC_Q_1 * rMPC_E_4_1) + (rB_2_3 * rMPC_Q_2 * rMPC_E_4_2) + (rB_3_3 * rMPC_Q_3 * rMPC_E_4_3) + (rB_4_3 * rMPC_Q_4 * rMPC_E_4_4) + (rB_5_3 * rMPC_Q_5 * rMPC_E_4_5) + (rB_6_3 * rMPC_Q_6 * rMPC_E_4_6) + (rB_7_3 * rMPC_Q_7 * rMPC_E_4_7) + (rB_8_3 * rMPC_Q_8 * rMPC_E_4_8)) + 1.25 * ((rB_1_3 * rA_1_1 * rMPC_Q_1 * rMPC_E_5_1) + (rB_2_3 * rA_2_2 * rMPC_Q_2 * rMPC_E_5_2) + (rB_3_3 * rA_3_3 * rMPC_Q_3 * rMPC_E_5_3) + (rB_4_3 * rA_4_4 * rMPC_Q_4 * rMPC_E_5_4) + (rB_5_3 * rA_5_5 * rMPC_Q_5 * rMPC_E_5_5) + (rB_6_3 * rA_6_6 * rMPC_Q_6 * rMPC_E_5_6) + (rB_7_3 * rA_7_7 * rMPC_Q_7 * rMPC_E_5_7) + (rB_8_3 * rA_8_8 * rMPC_Q_8 * rMPC_E_5_8)) + 2.0 * (rMPC_R_3 * rMPC_DU_3_3);
    (* Projected Gradient Descent Update & Box Constraint Saturation u[3,3] *)
    rMPC_U_3_3 := rMPC_U_3_3 - (rMPC_StepAlpha_3 * rMPC_GradU_3_3);
    IF rMPC_U_3_3 < rMPC_Umin_3 THEN
        rMPC_U_3_3 := rMPC_Umin_3;
    ELSIF rMPC_U_3_3 > rMPC_Umax_3 THEN
        rMPC_U_3_3 := rMPC_Umax_3;
    END_IF;
    (* Slew-Rate Bound Clamping *)
    IF (rMPC_U_3_3 - rMPC_U_2_3) > rMPC_DUmax_3 THEN
        rMPC_U_3_3 := rMPC_U_2_3 + rMPC_DUmax_3;
    ELSIF (rMPC_U_3_3 - rMPC_U_2_3) < -rMPC_DUmax_3 THEN
        rMPC_U_3_3 := rMPC_U_2_3 - rMPC_DUmax_3;
    END_IF;
    rMPC_GradU_3_4 := 2.0 * ((rB_1_4 * rMPC_Q_1 * rMPC_E_4_1) + (rB_2_4 * rMPC_Q_2 * rMPC_E_4_2) + (rB_3_4 * rMPC_Q_3 * rMPC_E_4_3) + (rB_4_4 * rMPC_Q_4 * rMPC_E_4_4) + (rB_5_4 * rMPC_Q_5 * rMPC_E_4_5) + (rB_6_4 * rMPC_Q_6 * rMPC_E_4_6) + (rB_7_4 * rMPC_Q_7 * rMPC_E_4_7) + (rB_8_4 * rMPC_Q_8 * rMPC_E_4_8)) + 1.25 * ((rB_1_4 * rA_1_1 * rMPC_Q_1 * rMPC_E_5_1) + (rB_2_4 * rA_2_2 * rMPC_Q_2 * rMPC_E_5_2) + (rB_3_4 * rA_3_3 * rMPC_Q_3 * rMPC_E_5_3) + (rB_4_4 * rA_4_4 * rMPC_Q_4 * rMPC_E_5_4) + (rB_5_4 * rA_5_5 * rMPC_Q_5 * rMPC_E_5_5) + (rB_6_4 * rA_6_6 * rMPC_Q_6 * rMPC_E_5_6) + (rB_7_4 * rA_7_7 * rMPC_Q_7 * rMPC_E_5_7) + (rB_8_4 * rA_8_8 * rMPC_Q_8 * rMPC_E_5_8)) + 2.0 * (rMPC_R_4 * rMPC_DU_3_4);
    (* Projected Gradient Descent Update & Box Constraint Saturation u[3,4] *)
    rMPC_U_3_4 := rMPC_U_3_4 - (rMPC_StepAlpha_4 * rMPC_GradU_3_4);
    IF rMPC_U_3_4 < rMPC_Umin_4 THEN
        rMPC_U_3_4 := rMPC_Umin_4;
    ELSIF rMPC_U_3_4 > rMPC_Umax_4 THEN
        rMPC_U_3_4 := rMPC_Umax_4;
    END_IF;
    (* Slew-Rate Bound Clamping *)
    IF (rMPC_U_3_4 - rMPC_U_2_4) > rMPC_DUmax_4 THEN
        rMPC_U_3_4 := rMPC_U_2_4 + rMPC_DUmax_4;
    ELSIF (rMPC_U_3_4 - rMPC_U_2_4) < -rMPC_DUmax_4 THEN
        rMPC_U_3_4 := rMPC_U_2_4 - rMPC_DUmax_4;
    END_IF;

    (* --- Backward Gradient Evaluation at Horizon Step h = 2 --- *)
    rMPC_GradU_2_1 := 2.0 * ((rB_1_1 * rMPC_Q_1 * rMPC_E_3_1) + (rB_2_1 * rMPC_Q_2 * rMPC_E_3_2) + (rB_3_1 * rMPC_Q_3 * rMPC_E_3_3) + (rB_4_1 * rMPC_Q_4 * rMPC_E_3_4) + (rB_5_1 * rMPC_Q_5 * rMPC_E_3_5) + (rB_6_1 * rMPC_Q_6 * rMPC_E_3_6) + (rB_7_1 * rMPC_Q_7 * rMPC_E_3_7) + (rB_8_1 * rMPC_Q_8 * rMPC_E_3_8)) + 1.25 * ((rB_1_1 * rA_1_1 * rMPC_Q_1 * rMPC_E_4_1) + (rB_2_1 * rA_2_2 * rMPC_Q_2 * rMPC_E_4_2) + (rB_3_1 * rA_3_3 * rMPC_Q_3 * rMPC_E_4_3) + (rB_4_1 * rA_4_4 * rMPC_Q_4 * rMPC_E_4_4) + (rB_5_1 * rA_5_5 * rMPC_Q_5 * rMPC_E_4_5) + (rB_6_1 * rA_6_6 * rMPC_Q_6 * rMPC_E_4_6) + (rB_7_1 * rA_7_7 * rMPC_Q_7 * rMPC_E_4_7) + (rB_8_1 * rA_8_8 * rMPC_Q_8 * rMPC_E_4_8)) + 2.0 * (rMPC_R_1 * rMPC_DU_2_1);
    (* Projected Gradient Descent Update & Box Constraint Saturation u[2,1] *)
    rMPC_U_2_1 := rMPC_U_2_1 - (rMPC_StepAlpha_1 * rMPC_GradU_2_1);
    IF rMPC_U_2_1 < rMPC_Umin_1 THEN
        rMPC_U_2_1 := rMPC_Umin_1;
    ELSIF rMPC_U_2_1 > rMPC_Umax_1 THEN
        rMPC_U_2_1 := rMPC_Umax_1;
    END_IF;
    (* Slew-Rate Bound Clamping *)
    IF (rMPC_U_2_1 - rMPC_U_1_1) > rMPC_DUmax_1 THEN
        rMPC_U_2_1 := rMPC_U_1_1 + rMPC_DUmax_1;
    ELSIF (rMPC_U_2_1 - rMPC_U_1_1) < -rMPC_DUmax_1 THEN
        rMPC_U_2_1 := rMPC_U_1_1 - rMPC_DUmax_1;
    END_IF;
    rMPC_GradU_2_2 := 2.0 * ((rB_1_2 * rMPC_Q_1 * rMPC_E_3_1) + (rB_2_2 * rMPC_Q_2 * rMPC_E_3_2) + (rB_3_2 * rMPC_Q_3 * rMPC_E_3_3) + (rB_4_2 * rMPC_Q_4 * rMPC_E_3_4) + (rB_5_2 * rMPC_Q_5 * rMPC_E_3_5) + (rB_6_2 * rMPC_Q_6 * rMPC_E_3_6) + (rB_7_2 * rMPC_Q_7 * rMPC_E_3_7) + (rB_8_2 * rMPC_Q_8 * rMPC_E_3_8)) + 1.25 * ((rB_1_2 * rA_1_1 * rMPC_Q_1 * rMPC_E_4_1) + (rB_2_2 * rA_2_2 * rMPC_Q_2 * rMPC_E_4_2) + (rB_3_2 * rA_3_3 * rMPC_Q_3 * rMPC_E_4_3) + (rB_4_2 * rA_4_4 * rMPC_Q_4 * rMPC_E_4_4) + (rB_5_2 * rA_5_5 * rMPC_Q_5 * rMPC_E_4_5) + (rB_6_2 * rA_6_6 * rMPC_Q_6 * rMPC_E_4_6) + (rB_7_2 * rA_7_7 * rMPC_Q_7 * rMPC_E_4_7) + (rB_8_2 * rA_8_8 * rMPC_Q_8 * rMPC_E_4_8)) + 2.0 * (rMPC_R_2 * rMPC_DU_2_2);
    (* Projected Gradient Descent Update & Box Constraint Saturation u[2,2] *)
    rMPC_U_2_2 := rMPC_U_2_2 - (rMPC_StepAlpha_2 * rMPC_GradU_2_2);
    IF rMPC_U_2_2 < rMPC_Umin_2 THEN
        rMPC_U_2_2 := rMPC_Umin_2;
    ELSIF rMPC_U_2_2 > rMPC_Umax_2 THEN
        rMPC_U_2_2 := rMPC_Umax_2;
    END_IF;
    (* Slew-Rate Bound Clamping *)
    IF (rMPC_U_2_2 - rMPC_U_1_2) > rMPC_DUmax_2 THEN
        rMPC_U_2_2 := rMPC_U_1_2 + rMPC_DUmax_2;
    ELSIF (rMPC_U_2_2 - rMPC_U_1_2) < -rMPC_DUmax_2 THEN
        rMPC_U_2_2 := rMPC_U_1_2 - rMPC_DUmax_2;
    END_IF;
    rMPC_GradU_2_3 := 2.0 * ((rB_1_3 * rMPC_Q_1 * rMPC_E_3_1) + (rB_2_3 * rMPC_Q_2 * rMPC_E_3_2) + (rB_3_3 * rMPC_Q_3 * rMPC_E_3_3) + (rB_4_3 * rMPC_Q_4 * rMPC_E_3_4) + (rB_5_3 * rMPC_Q_5 * rMPC_E_3_5) + (rB_6_3 * rMPC_Q_6 * rMPC_E_3_6) + (rB_7_3 * rMPC_Q_7 * rMPC_E_3_7) + (rB_8_3 * rMPC_Q_8 * rMPC_E_3_8)) + 1.25 * ((rB_1_3 * rA_1_1 * rMPC_Q_1 * rMPC_E_4_1) + (rB_2_3 * rA_2_2 * rMPC_Q_2 * rMPC_E_4_2) + (rB_3_3 * rA_3_3 * rMPC_Q_3 * rMPC_E_4_3) + (rB_4_3 * rA_4_4 * rMPC_Q_4 * rMPC_E_4_4) + (rB_5_3 * rA_5_5 * rMPC_Q_5 * rMPC_E_4_5) + (rB_6_3 * rA_6_6 * rMPC_Q_6 * rMPC_E_4_6) + (rB_7_3 * rA_7_7 * rMPC_Q_7 * rMPC_E_4_7) + (rB_8_3 * rA_8_8 * rMPC_Q_8 * rMPC_E_4_8)) + 2.0 * (rMPC_R_3 * rMPC_DU_2_3);
    (* Projected Gradient Descent Update & Box Constraint Saturation u[2,3] *)
    rMPC_U_2_3 := rMPC_U_2_3 - (rMPC_StepAlpha_3 * rMPC_GradU_2_3);
    IF rMPC_U_2_3 < rMPC_Umin_3 THEN
        rMPC_U_2_3 := rMPC_Umin_3;
    ELSIF rMPC_U_2_3 > rMPC_Umax_3 THEN
        rMPC_U_2_3 := rMPC_Umax_3;
    END_IF;
    (* Slew-Rate Bound Clamping *)
    IF (rMPC_U_2_3 - rMPC_U_1_3) > rMPC_DUmax_3 THEN
        rMPC_U_2_3 := rMPC_U_1_3 + rMPC_DUmax_3;
    ELSIF (rMPC_U_2_3 - rMPC_U_1_3) < -rMPC_DUmax_3 THEN
        rMPC_U_2_3 := rMPC_U_1_3 - rMPC_DUmax_3;
    END_IF;
    rMPC_GradU_2_4 := 2.0 * ((rB_1_4 * rMPC_Q_1 * rMPC_E_3_1) + (rB_2_4 * rMPC_Q_2 * rMPC_E_3_2) + (rB_3_4 * rMPC_Q_3 * rMPC_E_3_3) + (rB_4_4 * rMPC_Q_4 * rMPC_E_3_4) + (rB_5_4 * rMPC_Q_5 * rMPC_E_3_5) + (rB_6_4 * rMPC_Q_6 * rMPC_E_3_6) + (rB_7_4 * rMPC_Q_7 * rMPC_E_3_7) + (rB_8_4 * rMPC_Q_8 * rMPC_E_3_8)) + 1.25 * ((rB_1_4 * rA_1_1 * rMPC_Q_1 * rMPC_E_4_1) + (rB_2_4 * rA_2_2 * rMPC_Q_2 * rMPC_E_4_2) + (rB_3_4 * rA_3_3 * rMPC_Q_3 * rMPC_E_4_3) + (rB_4_4 * rA_4_4 * rMPC_Q_4 * rMPC_E_4_4) + (rB_5_4 * rA_5_5 * rMPC_Q_5 * rMPC_E_4_5) + (rB_6_4 * rA_6_6 * rMPC_Q_6 * rMPC_E_4_6) + (rB_7_4 * rA_7_7 * rMPC_Q_7 * rMPC_E_4_7) + (rB_8_4 * rA_8_8 * rMPC_Q_8 * rMPC_E_4_8)) + 2.0 * (rMPC_R_4 * rMPC_DU_2_4);
    (* Projected Gradient Descent Update & Box Constraint Saturation u[2,4] *)
    rMPC_U_2_4 := rMPC_U_2_4 - (rMPC_StepAlpha_4 * rMPC_GradU_2_4);
    IF rMPC_U_2_4 < rMPC_Umin_4 THEN
        rMPC_U_2_4 := rMPC_Umin_4;
    ELSIF rMPC_U_2_4 > rMPC_Umax_4 THEN
        rMPC_U_2_4 := rMPC_Umax_4;
    END_IF;
    (* Slew-Rate Bound Clamping *)
    IF (rMPC_U_2_4 - rMPC_U_1_4) > rMPC_DUmax_4 THEN
        rMPC_U_2_4 := rMPC_U_1_4 + rMPC_DUmax_4;
    ELSIF (rMPC_U_2_4 - rMPC_U_1_4) < -rMPC_DUmax_4 THEN
        rMPC_U_2_4 := rMPC_U_1_4 - rMPC_DUmax_4;
    END_IF;

    (* --- Backward Gradient Evaluation at Horizon Step h = 1 --- *)
    rMPC_GradU_1_1 := 2.0 * ((rB_1_1 * rMPC_Q_1 * rMPC_E_2_1) + (rB_2_1 * rMPC_Q_2 * rMPC_E_2_2) + (rB_3_1 * rMPC_Q_3 * rMPC_E_2_3) + (rB_4_1 * rMPC_Q_4 * rMPC_E_2_4) + (rB_5_1 * rMPC_Q_5 * rMPC_E_2_5) + (rB_6_1 * rMPC_Q_6 * rMPC_E_2_6) + (rB_7_1 * rMPC_Q_7 * rMPC_E_2_7) + (rB_8_1 * rMPC_Q_8 * rMPC_E_2_8)) + 1.25 * ((rB_1_1 * rA_1_1 * rMPC_Q_1 * rMPC_E_3_1) + (rB_2_1 * rA_2_2 * rMPC_Q_2 * rMPC_E_3_2) + (rB_3_1 * rA_3_3 * rMPC_Q_3 * rMPC_E_3_3) + (rB_4_1 * rA_4_4 * rMPC_Q_4 * rMPC_E_3_4) + (rB_5_1 * rA_5_5 * rMPC_Q_5 * rMPC_E_3_5) + (rB_6_1 * rA_6_6 * rMPC_Q_6 * rMPC_E_3_6) + (rB_7_1 * rA_7_7 * rMPC_Q_7 * rMPC_E_3_7) + (rB_8_1 * rA_8_8 * rMPC_Q_8 * rMPC_E_3_8)) + 2.0 * (rMPC_R_1 * rMPC_DU_1_1);
    (* Projected Gradient Descent Update & Box Constraint Saturation u[1,1] *)
    rMPC_U_1_1 := rMPC_U_1_1 - (rMPC_StepAlpha_1 * rMPC_GradU_1_1);
    IF rMPC_U_1_1 < rMPC_Umin_1 THEN
        rMPC_U_1_1 := rMPC_Umin_1;
    ELSIF rMPC_U_1_1 > rMPC_Umax_1 THEN
        rMPC_U_1_1 := rMPC_Umax_1;
    END_IF;
    (* Slew-Rate Bound Clamping *)
    IF (rMPC_U_1_1 - rMPC_U_0_1) > rMPC_DUmax_1 THEN
        rMPC_U_1_1 := rMPC_U_0_1 + rMPC_DUmax_1;
    ELSIF (rMPC_U_1_1 - rMPC_U_0_1) < -rMPC_DUmax_1 THEN
        rMPC_U_1_1 := rMPC_U_0_1 - rMPC_DUmax_1;
    END_IF;
    rMPC_GradU_1_2 := 2.0 * ((rB_1_2 * rMPC_Q_1 * rMPC_E_2_1) + (rB_2_2 * rMPC_Q_2 * rMPC_E_2_2) + (rB_3_2 * rMPC_Q_3 * rMPC_E_2_3) + (rB_4_2 * rMPC_Q_4 * rMPC_E_2_4) + (rB_5_2 * rMPC_Q_5 * rMPC_E_2_5) + (rB_6_2 * rMPC_Q_6 * rMPC_E_2_6) + (rB_7_2 * rMPC_Q_7 * rMPC_E_2_7) + (rB_8_2 * rMPC_Q_8 * rMPC_E_2_8)) + 1.25 * ((rB_1_2 * rA_1_1 * rMPC_Q_1 * rMPC_E_3_1) + (rB_2_2 * rA_2_2 * rMPC_Q_2 * rMPC_E_3_2) + (rB_3_2 * rA_3_3 * rMPC_Q_3 * rMPC_E_3_3) + (rB_4_2 * rA_4_4 * rMPC_Q_4 * rMPC_E_3_4) + (rB_5_2 * rA_5_5 * rMPC_Q_5 * rMPC_E_3_5) + (rB_6_2 * rA_6_6 * rMPC_Q_6 * rMPC_E_3_6) + (rB_7_2 * rA_7_7 * rMPC_Q_7 * rMPC_E_3_7) + (rB_8_2 * rA_8_8 * rMPC_Q_8 * rMPC_E_3_8)) + 2.0 * (rMPC_R_2 * rMPC_DU_1_2);
    (* Projected Gradient Descent Update & Box Constraint Saturation u[1,2] *)
    rMPC_U_1_2 := rMPC_U_1_2 - (rMPC_StepAlpha_2 * rMPC_GradU_1_2);
    IF rMPC_U_1_2 < rMPC_Umin_2 THEN
        rMPC_U_1_2 := rMPC_Umin_2;
    ELSIF rMPC_U_1_2 > rMPC_Umax_2 THEN
        rMPC_U_1_2 := rMPC_Umax_2;
    END_IF;
    (* Slew-Rate Bound Clamping *)
    IF (rMPC_U_1_2 - rMPC_U_0_2) > rMPC_DUmax_2 THEN
        rMPC_U_1_2 := rMPC_U_0_2 + rMPC_DUmax_2;
    ELSIF (rMPC_U_1_2 - rMPC_U_0_2) < -rMPC_DUmax_2 THEN
        rMPC_U_1_2 := rMPC_U_0_2 - rMPC_DUmax_2;
    END_IF;
    rMPC_GradU_1_3 := 2.0 * ((rB_1_3 * rMPC_Q_1 * rMPC_E_2_1) + (rB_2_3 * rMPC_Q_2 * rMPC_E_2_2) + (rB_3_3 * rMPC_Q_3 * rMPC_E_2_3) + (rB_4_3 * rMPC_Q_4 * rMPC_E_2_4) + (rB_5_3 * rMPC_Q_5 * rMPC_E_2_5) + (rB_6_3 * rMPC_Q_6 * rMPC_E_2_6) + (rB_7_3 * rMPC_Q_7 * rMPC_E_2_7) + (rB_8_3 * rMPC_Q_8 * rMPC_E_2_8)) + 1.25 * ((rB_1_3 * rA_1_1 * rMPC_Q_1 * rMPC_E_3_1) + (rB_2_3 * rA_2_2 * rMPC_Q_2 * rMPC_E_3_2) + (rB_3_3 * rA_3_3 * rMPC_Q_3 * rMPC_E_3_3) + (rB_4_3 * rA_4_4 * rMPC_Q_4 * rMPC_E_3_4) + (rB_5_3 * rA_5_5 * rMPC_Q_5 * rMPC_E_3_5) + (rB_6_3 * rA_6_6 * rMPC_Q_6 * rMPC_E_3_6) + (rB_7_3 * rA_7_7 * rMPC_Q_7 * rMPC_E_3_7) + (rB_8_3 * rA_8_8 * rMPC_Q_8 * rMPC_E_3_8)) + 2.0 * (rMPC_R_3 * rMPC_DU_1_3);
    (* Projected Gradient Descent Update & Box Constraint Saturation u[1,3] *)
    rMPC_U_1_3 := rMPC_U_1_3 - (rMPC_StepAlpha_3 * rMPC_GradU_1_3);
    IF rMPC_U_1_3 < rMPC_Umin_3 THEN
        rMPC_U_1_3 := rMPC_Umin_3;
    ELSIF rMPC_U_1_3 > rMPC_Umax_3 THEN
        rMPC_U_1_3 := rMPC_Umax_3;
    END_IF;
    (* Slew-Rate Bound Clamping *)
    IF (rMPC_U_1_3 - rMPC_U_0_3) > rMPC_DUmax_3 THEN
        rMPC_U_1_3 := rMPC_U_0_3 + rMPC_DUmax_3;
    ELSIF (rMPC_U_1_3 - rMPC_U_0_3) < -rMPC_DUmax_3 THEN
        rMPC_U_1_3 := rMPC_U_0_3 - rMPC_DUmax_3;
    END_IF;
    rMPC_GradU_1_4 := 2.0 * ((rB_1_4 * rMPC_Q_1 * rMPC_E_2_1) + (rB_2_4 * rMPC_Q_2 * rMPC_E_2_2) + (rB_3_4 * rMPC_Q_3 * rMPC_E_2_3) + (rB_4_4 * rMPC_Q_4 * rMPC_E_2_4) + (rB_5_4 * rMPC_Q_5 * rMPC_E_2_5) + (rB_6_4 * rMPC_Q_6 * rMPC_E_2_6) + (rB_7_4 * rMPC_Q_7 * rMPC_E_2_7) + (rB_8_4 * rMPC_Q_8 * rMPC_E_2_8)) + 1.25 * ((rB_1_4 * rA_1_1 * rMPC_Q_1 * rMPC_E_3_1) + (rB_2_4 * rA_2_2 * rMPC_Q_2 * rMPC_E_3_2) + (rB_3_4 * rA_3_3 * rMPC_Q_3 * rMPC_E_3_3) + (rB_4_4 * rA_4_4 * rMPC_Q_4 * rMPC_E_3_4) + (rB_5_4 * rA_5_5 * rMPC_Q_5 * rMPC_E_3_5) + (rB_6_4 * rA_6_6 * rMPC_Q_6 * rMPC_E_3_6) + (rB_7_4 * rA_7_7 * rMPC_Q_7 * rMPC_E_3_7) + (rB_8_4 * rA_8_8 * rMPC_Q_8 * rMPC_E_3_8)) + 2.0 * (rMPC_R_4 * rMPC_DU_1_4);
    (* Projected Gradient Descent Update & Box Constraint Saturation u[1,4] *)
    rMPC_U_1_4 := rMPC_U_1_4 - (rMPC_StepAlpha_4 * rMPC_GradU_1_4);
    IF rMPC_U_1_4 < rMPC_Umin_4 THEN
        rMPC_U_1_4 := rMPC_Umin_4;
    ELSIF rMPC_U_1_4 > rMPC_Umax_4 THEN
        rMPC_U_1_4 := rMPC_Umax_4;
    END_IF;
    (* Slew-Rate Bound Clamping *)
    IF (rMPC_U_1_4 - rMPC_U_0_4) > rMPC_DUmax_4 THEN
        rMPC_U_1_4 := rMPC_U_0_4 + rMPC_DUmax_4;
    ELSIF (rMPC_U_1_4 - rMPC_U_0_4) < -rMPC_DUmax_4 THEN
        rMPC_U_1_4 := rMPC_U_0_4 - rMPC_DUmax_4;
    END_IF;

    (* --- Backward Gradient Evaluation at Horizon Step h = 0 --- *)
    rMPC_GradU_0_1 := 2.0 * ((rB_1_1 * rMPC_Q_1 * rMPC_E_1_1) + (rB_2_1 * rMPC_Q_2 * rMPC_E_1_2) + (rB_3_1 * rMPC_Q_3 * rMPC_E_1_3) + (rB_4_1 * rMPC_Q_4 * rMPC_E_1_4) + (rB_5_1 * rMPC_Q_5 * rMPC_E_1_5) + (rB_6_1 * rMPC_Q_6 * rMPC_E_1_6) + (rB_7_1 * rMPC_Q_7 * rMPC_E_1_7) + (rB_8_1 * rMPC_Q_8 * rMPC_E_1_8)) + 1.25 * ((rB_1_1 * rA_1_1 * rMPC_Q_1 * rMPC_E_2_1) + (rB_2_1 * rA_2_2 * rMPC_Q_2 * rMPC_E_2_2) + (rB_3_1 * rA_3_3 * rMPC_Q_3 * rMPC_E_2_3) + (rB_4_1 * rA_4_4 * rMPC_Q_4 * rMPC_E_2_4) + (rB_5_1 * rA_5_5 * rMPC_Q_5 * rMPC_E_2_5) + (rB_6_1 * rA_6_6 * rMPC_Q_6 * rMPC_E_2_6) + (rB_7_1 * rA_7_7 * rMPC_Q_7 * rMPC_E_2_7) + (rB_8_1 * rA_8_8 * rMPC_Q_8 * rMPC_E_2_8)) + 2.0 * (rMPC_R_1 * rMPC_DU_0_1);
    (* Projected Gradient Descent Update & Box Constraint Saturation u[0,1] *)
    rMPC_U_0_1 := rMPC_U_0_1 - (rMPC_StepAlpha_1 * rMPC_GradU_0_1);
    IF rMPC_U_0_1 < rMPC_Umin_1 THEN
        rMPC_U_0_1 := rMPC_Umin_1;
    ELSIF rMPC_U_0_1 > rMPC_Umax_1 THEN
        rMPC_U_0_1 := rMPC_Umax_1;
    END_IF;
    (* Slew-Rate Bound Clamping *)
    IF (rMPC_U_0_1 - rU_Prev_1) > rMPC_DUmax_1 THEN
        rMPC_U_0_1 := rU_Prev_1 + rMPC_DUmax_1;
    ELSIF (rMPC_U_0_1 - rU_Prev_1) < -rMPC_DUmax_1 THEN
        rMPC_U_0_1 := rU_Prev_1 - rMPC_DUmax_1;
    END_IF;
    rMPC_GradU_0_2 := 2.0 * ((rB_1_2 * rMPC_Q_1 * rMPC_E_1_1) + (rB_2_2 * rMPC_Q_2 * rMPC_E_1_2) + (rB_3_2 * rMPC_Q_3 * rMPC_E_1_3) + (rB_4_2 * rMPC_Q_4 * rMPC_E_1_4) + (rB_5_2 * rMPC_Q_5 * rMPC_E_1_5) + (rB_6_2 * rMPC_Q_6 * rMPC_E_1_6) + (rB_7_2 * rMPC_Q_7 * rMPC_E_1_7) + (rB_8_2 * rMPC_Q_8 * rMPC_E_1_8)) + 1.25 * ((rB_1_2 * rA_1_1 * rMPC_Q_1 * rMPC_E_2_1) + (rB_2_2 * rA_2_2 * rMPC_Q_2 * rMPC_E_2_2) + (rB_3_2 * rA_3_3 * rMPC_Q_3 * rMPC_E_2_3) + (rB_4_2 * rA_4_4 * rMPC_Q_4 * rMPC_E_2_4) + (rB_5_2 * rA_5_5 * rMPC_Q_5 * rMPC_E_2_5) + (rB_6_2 * rA_6_6 * rMPC_Q_6 * rMPC_E_2_6) + (rB_7_2 * rA_7_7 * rMPC_Q_7 * rMPC_E_2_7) + (rB_8_2 * rA_8_8 * rMPC_Q_8 * rMPC_E_2_8)) + 2.0 * (rMPC_R_2 * rMPC_DU_0_2);
    (* Projected Gradient Descent Update & Box Constraint Saturation u[0,2] *)
    rMPC_U_0_2 := rMPC_U_0_2 - (rMPC_StepAlpha_2 * rMPC_GradU_0_2);
    IF rMPC_U_0_2 < rMPC_Umin_2 THEN
        rMPC_U_0_2 := rMPC_Umin_2;
    ELSIF rMPC_U_0_2 > rMPC_Umax_2 THEN
        rMPC_U_0_2 := rMPC_Umax_2;
    END_IF;
    (* Slew-Rate Bound Clamping *)
    IF (rMPC_U_0_2 - rU_Prev_2) > rMPC_DUmax_2 THEN
        rMPC_U_0_2 := rU_Prev_2 + rMPC_DUmax_2;
    ELSIF (rMPC_U_0_2 - rU_Prev_2) < -rMPC_DUmax_2 THEN
        rMPC_U_0_2 := rU_Prev_2 - rMPC_DUmax_2;
    END_IF;
    rMPC_GradU_0_3 := 2.0 * ((rB_1_3 * rMPC_Q_1 * rMPC_E_1_1) + (rB_2_3 * rMPC_Q_2 * rMPC_E_1_2) + (rB_3_3 * rMPC_Q_3 * rMPC_E_1_3) + (rB_4_3 * rMPC_Q_4 * rMPC_E_1_4) + (rB_5_3 * rMPC_Q_5 * rMPC_E_1_5) + (rB_6_3 * rMPC_Q_6 * rMPC_E_1_6) + (rB_7_3 * rMPC_Q_7 * rMPC_E_1_7) + (rB_8_3 * rMPC_Q_8 * rMPC_E_1_8)) + 1.25 * ((rB_1_3 * rA_1_1 * rMPC_Q_1 * rMPC_E_2_1) + (rB_2_3 * rA_2_2 * rMPC_Q_2 * rMPC_E_2_2) + (rB_3_3 * rA_3_3 * rMPC_Q_3 * rMPC_E_2_3) + (rB_4_3 * rA_4_4 * rMPC_Q_4 * rMPC_E_2_4) + (rB_5_3 * rA_5_5 * rMPC_Q_5 * rMPC_E_2_5) + (rB_6_3 * rA_6_6 * rMPC_Q_6 * rMPC_E_2_6) + (rB_7_3 * rA_7_7 * rMPC_Q_7 * rMPC_E_2_7) + (rB_8_3 * rA_8_8 * rMPC_Q_8 * rMPC_E_2_8)) + 2.0 * (rMPC_R_3 * rMPC_DU_0_3);
    (* Projected Gradient Descent Update & Box Constraint Saturation u[0,3] *)
    rMPC_U_0_3 := rMPC_U_0_3 - (rMPC_StepAlpha_3 * rMPC_GradU_0_3);
    IF rMPC_U_0_3 < rMPC_Umin_3 THEN
        rMPC_U_0_3 := rMPC_Umin_3;
    ELSIF rMPC_U_0_3 > rMPC_Umax_3 THEN
        rMPC_U_0_3 := rMPC_Umax_3;
    END_IF;
    (* Slew-Rate Bound Clamping *)
    IF (rMPC_U_0_3 - rU_Prev_3) > rMPC_DUmax_3 THEN
        rMPC_U_0_3 := rU_Prev_3 + rMPC_DUmax_3;
    ELSIF (rMPC_U_0_3 - rU_Prev_3) < -rMPC_DUmax_3 THEN
        rMPC_U_0_3 := rU_Prev_3 - rMPC_DUmax_3;
    END_IF;
    rMPC_GradU_0_4 := 2.0 * ((rB_1_4 * rMPC_Q_1 * rMPC_E_1_1) + (rB_2_4 * rMPC_Q_2 * rMPC_E_1_2) + (rB_3_4 * rMPC_Q_3 * rMPC_E_1_3) + (rB_4_4 * rMPC_Q_4 * rMPC_E_1_4) + (rB_5_4 * rMPC_Q_5 * rMPC_E_1_5) + (rB_6_4 * rMPC_Q_6 * rMPC_E_1_6) + (rB_7_4 * rMPC_Q_7 * rMPC_E_1_7) + (rB_8_4 * rMPC_Q_8 * rMPC_E_1_8)) + 1.25 * ((rB_1_4 * rA_1_1 * rMPC_Q_1 * rMPC_E_2_1) + (rB_2_4 * rA_2_2 * rMPC_Q_2 * rMPC_E_2_2) + (rB_3_4 * rA_3_3 * rMPC_Q_3 * rMPC_E_2_3) + (rB_4_4 * rA_4_4 * rMPC_Q_4 * rMPC_E_2_4) + (rB_5_4 * rA_5_5 * rMPC_Q_5 * rMPC_E_2_5) + (rB_6_4 * rA_6_6 * rMPC_Q_6 * rMPC_E_2_6) + (rB_7_4 * rA_7_7 * rMPC_Q_7 * rMPC_E_2_7) + (rB_8_4 * rA_8_8 * rMPC_Q_8 * rMPC_E_2_8)) + 2.0 * (rMPC_R_4 * rMPC_DU_0_4);
    (* Projected Gradient Descent Update & Box Constraint Saturation u[0,4] *)
    rMPC_U_0_4 := rMPC_U_0_4 - (rMPC_StepAlpha_4 * rMPC_GradU_0_4);
    IF rMPC_U_0_4 < rMPC_Umin_4 THEN
        rMPC_U_0_4 := rMPC_Umin_4;
    ELSIF rMPC_U_0_4 > rMPC_Umax_4 THEN
        rMPC_U_0_4 := rMPC_Umax_4;
    END_IF;
    (* Slew-Rate Bound Clamping *)
    IF (rMPC_U_0_4 - rU_Prev_4) > rMPC_DUmax_4 THEN
        rMPC_U_0_4 := rU_Prev_4 + rMPC_DUmax_4;
    ELSIF (rMPC_U_0_4 - rU_Prev_4) < -rMPC_DUmax_4 THEN
        rMPC_U_0_4 := rU_Prev_4 - rMPC_DUmax_4;
    END_IF;

END_IF;

(* Step 3.6: Second Unrolled Forward Rollout & PGD Refinement Pass (Pass 2) *)
IF (iFSM_State = 6) AND (iFSM_ExecSubState >= 1) AND (iFSM_ExecSubState <= 6) THEN
    rMPC_X_1_1 := ((rA_1_1 * rX_Hat_1) + (rA_1_2 * rX_Hat_2) + (rA_1_3 * rX_Hat_3) + (rA_1_4 * rX_Hat_4) + (rA_1_5 * rX_Hat_5) + (rA_1_6 * rX_Hat_6) + (rA_1_7 * rX_Hat_7) + (rA_1_8 * rX_Hat_8)) + ((rB_1_1 * rMPC_U_0_1) + (rB_1_2 * rMPC_U_0_2) + (rB_1_3 * rMPC_U_0_3) + (rB_1_4 * rMPC_U_0_4));
    rMPC_E_1_1 := rMPC_X_1_1 - rMPC_Ref_1;
    rMPC_X_1_2 := ((rA_2_1 * rX_Hat_1) + (rA_2_2 * rX_Hat_2) + (rA_2_3 * rX_Hat_3) + (rA_2_4 * rX_Hat_4) + (rA_2_5 * rX_Hat_5) + (rA_2_6 * rX_Hat_6) + (rA_2_7 * rX_Hat_7) + (rA_2_8 * rX_Hat_8)) + ((rB_2_1 * rMPC_U_0_1) + (rB_2_2 * rMPC_U_0_2) + (rB_2_3 * rMPC_U_0_3) + (rB_2_4 * rMPC_U_0_4));
    rMPC_E_1_2 := rMPC_X_1_2 - rMPC_Ref_2;
    rMPC_X_1_3 := ((rA_3_1 * rX_Hat_1) + (rA_3_2 * rX_Hat_2) + (rA_3_3 * rX_Hat_3) + (rA_3_4 * rX_Hat_4) + (rA_3_5 * rX_Hat_5) + (rA_3_6 * rX_Hat_6) + (rA_3_7 * rX_Hat_7) + (rA_3_8 * rX_Hat_8)) + ((rB_3_1 * rMPC_U_0_1) + (rB_3_2 * rMPC_U_0_2) + (rB_3_3 * rMPC_U_0_3) + (rB_3_4 * rMPC_U_0_4));
    rMPC_E_1_3 := rMPC_X_1_3 - rMPC_Ref_3;
    rMPC_X_1_4 := ((rA_4_1 * rX_Hat_1) + (rA_4_2 * rX_Hat_2) + (rA_4_3 * rX_Hat_3) + (rA_4_4 * rX_Hat_4) + (rA_4_5 * rX_Hat_5) + (rA_4_6 * rX_Hat_6) + (rA_4_7 * rX_Hat_7) + (rA_4_8 * rX_Hat_8)) + ((rB_4_1 * rMPC_U_0_1) + (rB_4_2 * rMPC_U_0_2) + (rB_4_3 * rMPC_U_0_3) + (rB_4_4 * rMPC_U_0_4));
    rMPC_E_1_4 := rMPC_X_1_4 - rMPC_Ref_4;
    rMPC_X_1_5 := ((rA_5_1 * rX_Hat_1) + (rA_5_2 * rX_Hat_2) + (rA_5_3 * rX_Hat_3) + (rA_5_4 * rX_Hat_4) + (rA_5_5 * rX_Hat_5) + (rA_5_6 * rX_Hat_6) + (rA_5_7 * rX_Hat_7) + (rA_5_8 * rX_Hat_8)) + ((rB_5_1 * rMPC_U_0_1) + (rB_5_2 * rMPC_U_0_2) + (rB_5_3 * rMPC_U_0_3) + (rB_5_4 * rMPC_U_0_4));
    rMPC_E_1_5 := rMPC_X_1_5 - rMPC_Ref_5;
    rMPC_X_1_6 := ((rA_6_1 * rX_Hat_1) + (rA_6_2 * rX_Hat_2) + (rA_6_3 * rX_Hat_3) + (rA_6_4 * rX_Hat_4) + (rA_6_5 * rX_Hat_5) + (rA_6_6 * rX_Hat_6) + (rA_6_7 * rX_Hat_7) + (rA_6_8 * rX_Hat_8)) + ((rB_6_1 * rMPC_U_0_1) + (rB_6_2 * rMPC_U_0_2) + (rB_6_3 * rMPC_U_0_3) + (rB_6_4 * rMPC_U_0_4));
    rMPC_E_1_6 := rMPC_X_1_6 - rMPC_Ref_6;
    rMPC_X_1_7 := ((rA_7_1 * rX_Hat_1) + (rA_7_2 * rX_Hat_2) + (rA_7_3 * rX_Hat_3) + (rA_7_4 * rX_Hat_4) + (rA_7_5 * rX_Hat_5) + (rA_7_6 * rX_Hat_6) + (rA_7_7 * rX_Hat_7) + (rA_7_8 * rX_Hat_8)) + ((rB_7_1 * rMPC_U_0_1) + (rB_7_2 * rMPC_U_0_2) + (rB_7_3 * rMPC_U_0_3) + (rB_7_4 * rMPC_U_0_4));
    rMPC_E_1_7 := rMPC_X_1_7 - rMPC_Ref_7;
    rMPC_X_1_8 := ((rA_8_1 * rX_Hat_1) + (rA_8_2 * rX_Hat_2) + (rA_8_3 * rX_Hat_3) + (rA_8_4 * rX_Hat_4) + (rA_8_5 * rX_Hat_5) + (rA_8_6 * rX_Hat_6) + (rA_8_7 * rX_Hat_7) + (rA_8_8 * rX_Hat_8)) + ((rB_8_1 * rMPC_U_0_1) + (rB_8_2 * rMPC_U_0_2) + (rB_8_3 * rMPC_U_0_3) + (rB_8_4 * rMPC_U_0_4));
    rMPC_E_1_8 := rMPC_X_1_8 - rMPC_Ref_8;
    rMPC_X_2_1 := ((rA_1_1 * rMPC_X_1_1) + (rA_1_2 * rMPC_X_1_2) + (rA_1_3 * rMPC_X_1_3) + (rA_1_4 * rMPC_X_1_4) + (rA_1_5 * rMPC_X_1_5) + (rA_1_6 * rMPC_X_1_6) + (rA_1_7 * rMPC_X_1_7) + (rA_1_8 * rMPC_X_1_8)) + ((rB_1_1 * rMPC_U_1_1) + (rB_1_2 * rMPC_U_1_2) + (rB_1_3 * rMPC_U_1_3) + (rB_1_4 * rMPC_U_1_4));
    rMPC_E_2_1 := rMPC_X_2_1 - rMPC_Ref_1;
    rMPC_X_2_2 := ((rA_2_1 * rMPC_X_1_1) + (rA_2_2 * rMPC_X_1_2) + (rA_2_3 * rMPC_X_1_3) + (rA_2_4 * rMPC_X_1_4) + (rA_2_5 * rMPC_X_1_5) + (rA_2_6 * rMPC_X_1_6) + (rA_2_7 * rMPC_X_1_7) + (rA_2_8 * rMPC_X_1_8)) + ((rB_2_1 * rMPC_U_1_1) + (rB_2_2 * rMPC_U_1_2) + (rB_2_3 * rMPC_U_1_3) + (rB_2_4 * rMPC_U_1_4));
    rMPC_E_2_2 := rMPC_X_2_2 - rMPC_Ref_2;
    rMPC_X_2_3 := ((rA_3_1 * rMPC_X_1_1) + (rA_3_2 * rMPC_X_1_2) + (rA_3_3 * rMPC_X_1_3) + (rA_3_4 * rMPC_X_1_4) + (rA_3_5 * rMPC_X_1_5) + (rA_3_6 * rMPC_X_1_6) + (rA_3_7 * rMPC_X_1_7) + (rA_3_8 * rMPC_X_1_8)) + ((rB_3_1 * rMPC_U_1_1) + (rB_3_2 * rMPC_U_1_2) + (rB_3_3 * rMPC_U_1_3) + (rB_3_4 * rMPC_U_1_4));
    rMPC_E_2_3 := rMPC_X_2_3 - rMPC_Ref_3;
    rMPC_X_2_4 := ((rA_4_1 * rMPC_X_1_1) + (rA_4_2 * rMPC_X_1_2) + (rA_4_3 * rMPC_X_1_3) + (rA_4_4 * rMPC_X_1_4) + (rA_4_5 * rMPC_X_1_5) + (rA_4_6 * rMPC_X_1_6) + (rA_4_7 * rMPC_X_1_7) + (rA_4_8 * rMPC_X_1_8)) + ((rB_4_1 * rMPC_U_1_1) + (rB_4_2 * rMPC_U_1_2) + (rB_4_3 * rMPC_U_1_3) + (rB_4_4 * rMPC_U_1_4));
    rMPC_E_2_4 := rMPC_X_2_4 - rMPC_Ref_4;
    rMPC_X_2_5 := ((rA_5_1 * rMPC_X_1_1) + (rA_5_2 * rMPC_X_1_2) + (rA_5_3 * rMPC_X_1_3) + (rA_5_4 * rMPC_X_1_4) + (rA_5_5 * rMPC_X_1_5) + (rA_5_6 * rMPC_X_1_6) + (rA_5_7 * rMPC_X_1_7) + (rA_5_8 * rMPC_X_1_8)) + ((rB_5_1 * rMPC_U_1_1) + (rB_5_2 * rMPC_U_1_2) + (rB_5_3 * rMPC_U_1_3) + (rB_5_4 * rMPC_U_1_4));
    rMPC_E_2_5 := rMPC_X_2_5 - rMPC_Ref_5;
    rMPC_X_2_6 := ((rA_6_1 * rMPC_X_1_1) + (rA_6_2 * rMPC_X_1_2) + (rA_6_3 * rMPC_X_1_3) + (rA_6_4 * rMPC_X_1_4) + (rA_6_5 * rMPC_X_1_5) + (rA_6_6 * rMPC_X_1_6) + (rA_6_7 * rMPC_X_1_7) + (rA_6_8 * rMPC_X_1_8)) + ((rB_6_1 * rMPC_U_1_1) + (rB_6_2 * rMPC_U_1_2) + (rB_6_3 * rMPC_U_1_3) + (rB_6_4 * rMPC_U_1_4));
    rMPC_E_2_6 := rMPC_X_2_6 - rMPC_Ref_6;
    rMPC_X_2_7 := ((rA_7_1 * rMPC_X_1_1) + (rA_7_2 * rMPC_X_1_2) + (rA_7_3 * rMPC_X_1_3) + (rA_7_4 * rMPC_X_1_4) + (rA_7_5 * rMPC_X_1_5) + (rA_7_6 * rMPC_X_1_6) + (rA_7_7 * rMPC_X_1_7) + (rA_7_8 * rMPC_X_1_8)) + ((rB_7_1 * rMPC_U_1_1) + (rB_7_2 * rMPC_U_1_2) + (rB_7_3 * rMPC_U_1_3) + (rB_7_4 * rMPC_U_1_4));
    rMPC_E_2_7 := rMPC_X_2_7 - rMPC_Ref_7;
    rMPC_X_2_8 := ((rA_8_1 * rMPC_X_1_1) + (rA_8_2 * rMPC_X_1_2) + (rA_8_3 * rMPC_X_1_3) + (rA_8_4 * rMPC_X_1_4) + (rA_8_5 * rMPC_X_1_5) + (rA_8_6 * rMPC_X_1_6) + (rA_8_7 * rMPC_X_1_7) + (rA_8_8 * rMPC_X_1_8)) + ((rB_8_1 * rMPC_U_1_1) + (rB_8_2 * rMPC_U_1_2) + (rB_8_3 * rMPC_U_1_3) + (rB_8_4 * rMPC_U_1_4));
    rMPC_E_2_8 := rMPC_X_2_8 - rMPC_Ref_8;
    rMPC_X_3_1 := ((rA_1_1 * rMPC_X_2_1) + (rA_1_2 * rMPC_X_2_2) + (rA_1_3 * rMPC_X_2_3) + (rA_1_4 * rMPC_X_2_4) + (rA_1_5 * rMPC_X_2_5) + (rA_1_6 * rMPC_X_2_6) + (rA_1_7 * rMPC_X_2_7) + (rA_1_8 * rMPC_X_2_8)) + ((rB_1_1 * rMPC_U_2_1) + (rB_1_2 * rMPC_U_2_2) + (rB_1_3 * rMPC_U_2_3) + (rB_1_4 * rMPC_U_2_4));
    rMPC_E_3_1 := rMPC_X_3_1 - rMPC_Ref_1;
    rMPC_X_3_2 := ((rA_2_1 * rMPC_X_2_1) + (rA_2_2 * rMPC_X_2_2) + (rA_2_3 * rMPC_X_2_3) + (rA_2_4 * rMPC_X_2_4) + (rA_2_5 * rMPC_X_2_5) + (rA_2_6 * rMPC_X_2_6) + (rA_2_7 * rMPC_X_2_7) + (rA_2_8 * rMPC_X_2_8)) + ((rB_2_1 * rMPC_U_2_1) + (rB_2_2 * rMPC_U_2_2) + (rB_2_3 * rMPC_U_2_3) + (rB_2_4 * rMPC_U_2_4));
    rMPC_E_3_2 := rMPC_X_3_2 - rMPC_Ref_2;
    rMPC_X_3_3 := ((rA_3_1 * rMPC_X_2_1) + (rA_3_2 * rMPC_X_2_2) + (rA_3_3 * rMPC_X_2_3) + (rA_3_4 * rMPC_X_2_4) + (rA_3_5 * rMPC_X_2_5) + (rA_3_6 * rMPC_X_2_6) + (rA_3_7 * rMPC_X_2_7) + (rA_3_8 * rMPC_X_2_8)) + ((rB_3_1 * rMPC_U_2_1) + (rB_3_2 * rMPC_U_2_2) + (rB_3_3 * rMPC_U_2_3) + (rB_3_4 * rMPC_U_2_4));
    rMPC_E_3_3 := rMPC_X_3_3 - rMPC_Ref_3;
    rMPC_X_3_4 := ((rA_4_1 * rMPC_X_2_1) + (rA_4_2 * rMPC_X_2_2) + (rA_4_3 * rMPC_X_2_3) + (rA_4_4 * rMPC_X_2_4) + (rA_4_5 * rMPC_X_2_5) + (rA_4_6 * rMPC_X_2_6) + (rA_4_7 * rMPC_X_2_7) + (rA_4_8 * rMPC_X_2_8)) + ((rB_4_1 * rMPC_U_2_1) + (rB_4_2 * rMPC_U_2_2) + (rB_4_3 * rMPC_U_2_3) + (rB_4_4 * rMPC_U_2_4));
    rMPC_E_3_4 := rMPC_X_3_4 - rMPC_Ref_4;
    rMPC_X_3_5 := ((rA_5_1 * rMPC_X_2_1) + (rA_5_2 * rMPC_X_2_2) + (rA_5_3 * rMPC_X_2_3) + (rA_5_4 * rMPC_X_2_4) + (rA_5_5 * rMPC_X_2_5) + (rA_5_6 * rMPC_X_2_6) + (rA_5_7 * rMPC_X_2_7) + (rA_5_8 * rMPC_X_2_8)) + ((rB_5_1 * rMPC_U_2_1) + (rB_5_2 * rMPC_U_2_2) + (rB_5_3 * rMPC_U_2_3) + (rB_5_4 * rMPC_U_2_4));
    rMPC_E_3_5 := rMPC_X_3_5 - rMPC_Ref_5;
    rMPC_X_3_6 := ((rA_6_1 * rMPC_X_2_1) + (rA_6_2 * rMPC_X_2_2) + (rA_6_3 * rMPC_X_2_3) + (rA_6_4 * rMPC_X_2_4) + (rA_6_5 * rMPC_X_2_5) + (rA_6_6 * rMPC_X_2_6) + (rA_6_7 * rMPC_X_2_7) + (rA_6_8 * rMPC_X_2_8)) + ((rB_6_1 * rMPC_U_2_1) + (rB_6_2 * rMPC_U_2_2) + (rB_6_3 * rMPC_U_2_3) + (rB_6_4 * rMPC_U_2_4));
    rMPC_E_3_6 := rMPC_X_3_6 - rMPC_Ref_6;
    rMPC_X_3_7 := ((rA_7_1 * rMPC_X_2_1) + (rA_7_2 * rMPC_X_2_2) + (rA_7_3 * rMPC_X_2_3) + (rA_7_4 * rMPC_X_2_4) + (rA_7_5 * rMPC_X_2_5) + (rA_7_6 * rMPC_X_2_6) + (rA_7_7 * rMPC_X_2_7) + (rA_7_8 * rMPC_X_2_8)) + ((rB_7_1 * rMPC_U_2_1) + (rB_7_2 * rMPC_U_2_2) + (rB_7_3 * rMPC_U_2_3) + (rB_7_4 * rMPC_U_2_4));
    rMPC_E_3_7 := rMPC_X_3_7 - rMPC_Ref_7;
    rMPC_X_3_8 := ((rA_8_1 * rMPC_X_2_1) + (rA_8_2 * rMPC_X_2_2) + (rA_8_3 * rMPC_X_2_3) + (rA_8_4 * rMPC_X_2_4) + (rA_8_5 * rMPC_X_2_5) + (rA_8_6 * rMPC_X_2_6) + (rA_8_7 * rMPC_X_2_7) + (rA_8_8 * rMPC_X_2_8)) + ((rB_8_1 * rMPC_U_2_1) + (rB_8_2 * rMPC_U_2_2) + (rB_8_3 * rMPC_U_2_3) + (rB_8_4 * rMPC_U_2_4));
    rMPC_E_3_8 := rMPC_X_3_8 - rMPC_Ref_8;
    rMPC_X_4_1 := ((rA_1_1 * rMPC_X_3_1) + (rA_1_2 * rMPC_X_3_2) + (rA_1_3 * rMPC_X_3_3) + (rA_1_4 * rMPC_X_3_4) + (rA_1_5 * rMPC_X_3_5) + (rA_1_6 * rMPC_X_3_6) + (rA_1_7 * rMPC_X_3_7) + (rA_1_8 * rMPC_X_3_8)) + ((rB_1_1 * rMPC_U_3_1) + (rB_1_2 * rMPC_U_3_2) + (rB_1_3 * rMPC_U_3_3) + (rB_1_4 * rMPC_U_3_4));
    rMPC_E_4_1 := rMPC_X_4_1 - rMPC_Ref_1;
    rMPC_X_4_2 := ((rA_2_1 * rMPC_X_3_1) + (rA_2_2 * rMPC_X_3_2) + (rA_2_3 * rMPC_X_3_3) + (rA_2_4 * rMPC_X_3_4) + (rA_2_5 * rMPC_X_3_5) + (rA_2_6 * rMPC_X_3_6) + (rA_2_7 * rMPC_X_3_7) + (rA_2_8 * rMPC_X_3_8)) + ((rB_2_1 * rMPC_U_3_1) + (rB_2_2 * rMPC_U_3_2) + (rB_2_3 * rMPC_U_3_3) + (rB_2_4 * rMPC_U_3_4));
    rMPC_E_4_2 := rMPC_X_4_2 - rMPC_Ref_2;
    rMPC_X_4_3 := ((rA_3_1 * rMPC_X_3_1) + (rA_3_2 * rMPC_X_3_2) + (rA_3_3 * rMPC_X_3_3) + (rA_3_4 * rMPC_X_3_4) + (rA_3_5 * rMPC_X_3_5) + (rA_3_6 * rMPC_X_3_6) + (rA_3_7 * rMPC_X_3_7) + (rA_3_8 * rMPC_X_3_8)) + ((rB_3_1 * rMPC_U_3_1) + (rB_3_2 * rMPC_U_3_2) + (rB_3_3 * rMPC_U_3_3) + (rB_3_4 * rMPC_U_3_4));
    rMPC_E_4_3 := rMPC_X_4_3 - rMPC_Ref_3;
    rMPC_X_4_4 := ((rA_4_1 * rMPC_X_3_1) + (rA_4_2 * rMPC_X_3_2) + (rA_4_3 * rMPC_X_3_3) + (rA_4_4 * rMPC_X_3_4) + (rA_4_5 * rMPC_X_3_5) + (rA_4_6 * rMPC_X_3_6) + (rA_4_7 * rMPC_X_3_7) + (rA_4_8 * rMPC_X_3_8)) + ((rB_4_1 * rMPC_U_3_1) + (rB_4_2 * rMPC_U_3_2) + (rB_4_3 * rMPC_U_3_3) + (rB_4_4 * rMPC_U_3_4));
    rMPC_E_4_4 := rMPC_X_4_4 - rMPC_Ref_4;
    rMPC_X_4_5 := ((rA_5_1 * rMPC_X_3_1) + (rA_5_2 * rMPC_X_3_2) + (rA_5_3 * rMPC_X_3_3) + (rA_5_4 * rMPC_X_3_4) + (rA_5_5 * rMPC_X_3_5) + (rA_5_6 * rMPC_X_3_6) + (rA_5_7 * rMPC_X_3_7) + (rA_5_8 * rMPC_X_3_8)) + ((rB_5_1 * rMPC_U_3_1) + (rB_5_2 * rMPC_U_3_2) + (rB_5_3 * rMPC_U_3_3) + (rB_5_4 * rMPC_U_3_4));
    rMPC_E_4_5 := rMPC_X_4_5 - rMPC_Ref_5;
    rMPC_X_4_6 := ((rA_6_1 * rMPC_X_3_1) + (rA_6_2 * rMPC_X_3_2) + (rA_6_3 * rMPC_X_3_3) + (rA_6_4 * rMPC_X_3_4) + (rA_6_5 * rMPC_X_3_5) + (rA_6_6 * rMPC_X_3_6) + (rA_6_7 * rMPC_X_3_7) + (rA_6_8 * rMPC_X_3_8)) + ((rB_6_1 * rMPC_U_3_1) + (rB_6_2 * rMPC_U_3_2) + (rB_6_3 * rMPC_U_3_3) + (rB_6_4 * rMPC_U_3_4));
    rMPC_E_4_6 := rMPC_X_4_6 - rMPC_Ref_6;
    rMPC_X_4_7 := ((rA_7_1 * rMPC_X_3_1) + (rA_7_2 * rMPC_X_3_2) + (rA_7_3 * rMPC_X_3_3) + (rA_7_4 * rMPC_X_3_4) + (rA_7_5 * rMPC_X_3_5) + (rA_7_6 * rMPC_X_3_6) + (rA_7_7 * rMPC_X_3_7) + (rA_7_8 * rMPC_X_3_8)) + ((rB_7_1 * rMPC_U_3_1) + (rB_7_2 * rMPC_U_3_2) + (rB_7_3 * rMPC_U_3_3) + (rB_7_4 * rMPC_U_3_4));
    rMPC_E_4_7 := rMPC_X_4_7 - rMPC_Ref_7;
    rMPC_X_4_8 := ((rA_8_1 * rMPC_X_3_1) + (rA_8_2 * rMPC_X_3_2) + (rA_8_3 * rMPC_X_3_3) + (rA_8_4 * rMPC_X_3_4) + (rA_8_5 * rMPC_X_3_5) + (rA_8_6 * rMPC_X_3_6) + (rA_8_7 * rMPC_X_3_7) + (rA_8_8 * rMPC_X_3_8)) + ((rB_8_1 * rMPC_U_3_1) + (rB_8_2 * rMPC_U_3_2) + (rB_8_3 * rMPC_U_3_3) + (rB_8_4 * rMPC_U_3_4));
    rMPC_E_4_8 := rMPC_X_4_8 - rMPC_Ref_8;
    rMPC_X_5_1 := ((rA_1_1 * rMPC_X_4_1) + (rA_1_2 * rMPC_X_4_2) + (rA_1_3 * rMPC_X_4_3) + (rA_1_4 * rMPC_X_4_4) + (rA_1_5 * rMPC_X_4_5) + (rA_1_6 * rMPC_X_4_6) + (rA_1_7 * rMPC_X_4_7) + (rA_1_8 * rMPC_X_4_8)) + ((rB_1_1 * rMPC_U_4_1) + (rB_1_2 * rMPC_U_4_2) + (rB_1_3 * rMPC_U_4_3) + (rB_1_4 * rMPC_U_4_4));
    rMPC_E_5_1 := rMPC_X_5_1 - rMPC_Ref_1;
    rMPC_X_5_2 := ((rA_2_1 * rMPC_X_4_1) + (rA_2_2 * rMPC_X_4_2) + (rA_2_3 * rMPC_X_4_3) + (rA_2_4 * rMPC_X_4_4) + (rA_2_5 * rMPC_X_4_5) + (rA_2_6 * rMPC_X_4_6) + (rA_2_7 * rMPC_X_4_7) + (rA_2_8 * rMPC_X_4_8)) + ((rB_2_1 * rMPC_U_4_1) + (rB_2_2 * rMPC_U_4_2) + (rB_2_3 * rMPC_U_4_3) + (rB_2_4 * rMPC_U_4_4));
    rMPC_E_5_2 := rMPC_X_5_2 - rMPC_Ref_2;
    rMPC_X_5_3 := ((rA_3_1 * rMPC_X_4_1) + (rA_3_2 * rMPC_X_4_2) + (rA_3_3 * rMPC_X_4_3) + (rA_3_4 * rMPC_X_4_4) + (rA_3_5 * rMPC_X_4_5) + (rA_3_6 * rMPC_X_4_6) + (rA_3_7 * rMPC_X_4_7) + (rA_3_8 * rMPC_X_4_8)) + ((rB_3_1 * rMPC_U_4_1) + (rB_3_2 * rMPC_U_4_2) + (rB_3_3 * rMPC_U_4_3) + (rB_3_4 * rMPC_U_4_4));
    rMPC_E_5_3 := rMPC_X_5_3 - rMPC_Ref_3;
    rMPC_X_5_4 := ((rA_4_1 * rMPC_X_4_1) + (rA_4_2 * rMPC_X_4_2) + (rA_4_3 * rMPC_X_4_3) + (rA_4_4 * rMPC_X_4_4) + (rA_4_5 * rMPC_X_4_5) + (rA_4_6 * rMPC_X_4_6) + (rA_4_7 * rMPC_X_4_7) + (rA_4_8 * rMPC_X_4_8)) + ((rB_4_1 * rMPC_U_4_1) + (rB_4_2 * rMPC_U_4_2) + (rB_4_3 * rMPC_U_4_3) + (rB_4_4 * rMPC_U_4_4));
    rMPC_E_5_4 := rMPC_X_5_4 - rMPC_Ref_4;
    rMPC_X_5_5 := ((rA_5_1 * rMPC_X_4_1) + (rA_5_2 * rMPC_X_4_2) + (rA_5_3 * rMPC_X_4_3) + (rA_5_4 * rMPC_X_4_4) + (rA_5_5 * rMPC_X_4_5) + (rA_5_6 * rMPC_X_4_6) + (rA_5_7 * rMPC_X_4_7) + (rA_5_8 * rMPC_X_4_8)) + ((rB_5_1 * rMPC_U_4_1) + (rB_5_2 * rMPC_U_4_2) + (rB_5_3 * rMPC_U_4_3) + (rB_5_4 * rMPC_U_4_4));
    rMPC_E_5_5 := rMPC_X_5_5 - rMPC_Ref_5;
    rMPC_X_5_6 := ((rA_6_1 * rMPC_X_4_1) + (rA_6_2 * rMPC_X_4_2) + (rA_6_3 * rMPC_X_4_3) + (rA_6_4 * rMPC_X_4_4) + (rA_6_5 * rMPC_X_4_5) + (rA_6_6 * rMPC_X_4_6) + (rA_6_7 * rMPC_X_4_7) + (rA_6_8 * rMPC_X_4_8)) + ((rB_6_1 * rMPC_U_4_1) + (rB_6_2 * rMPC_U_4_2) + (rB_6_3 * rMPC_U_4_3) + (rB_6_4 * rMPC_U_4_4));
    rMPC_E_5_6 := rMPC_X_5_6 - rMPC_Ref_6;
    rMPC_X_5_7 := ((rA_7_1 * rMPC_X_4_1) + (rA_7_2 * rMPC_X_4_2) + (rA_7_3 * rMPC_X_4_3) + (rA_7_4 * rMPC_X_4_4) + (rA_7_5 * rMPC_X_4_5) + (rA_7_6 * rMPC_X_4_6) + (rA_7_7 * rMPC_X_4_7) + (rA_7_8 * rMPC_X_4_8)) + ((rB_7_1 * rMPC_U_4_1) + (rB_7_2 * rMPC_U_4_2) + (rB_7_3 * rMPC_U_4_3) + (rB_7_4 * rMPC_U_4_4));
    rMPC_E_5_7 := rMPC_X_5_7 - rMPC_Ref_7;
    rMPC_X_5_8 := ((rA_8_1 * rMPC_X_4_1) + (rA_8_2 * rMPC_X_4_2) + (rA_8_3 * rMPC_X_4_3) + (rA_8_4 * rMPC_X_4_4) + (rA_8_5 * rMPC_X_4_5) + (rA_8_6 * rMPC_X_4_6) + (rA_8_7 * rMPC_X_4_7) + (rA_8_8 * rMPC_X_4_8)) + ((rB_8_1 * rMPC_U_4_1) + (rB_8_2 * rMPC_U_4_2) + (rB_8_3 * rMPC_U_4_3) + (rB_8_4 * rMPC_U_4_4));
    rMPC_E_5_8 := rMPC_X_5_8 - rMPC_Ref_8;
    rMPC_X_6_1 := ((rA_1_1 * rMPC_X_5_1) + (rA_1_2 * rMPC_X_5_2) + (rA_1_3 * rMPC_X_5_3) + (rA_1_4 * rMPC_X_5_4) + (rA_1_5 * rMPC_X_5_5) + (rA_1_6 * rMPC_X_5_6) + (rA_1_7 * rMPC_X_5_7) + (rA_1_8 * rMPC_X_5_8)) + ((rB_1_1 * rMPC_U_5_1) + (rB_1_2 * rMPC_U_5_2) + (rB_1_3 * rMPC_U_5_3) + (rB_1_4 * rMPC_U_5_4));
    rMPC_E_6_1 := rMPC_X_6_1 - rMPC_Ref_1;
    rMPC_X_6_2 := ((rA_2_1 * rMPC_X_5_1) + (rA_2_2 * rMPC_X_5_2) + (rA_2_3 * rMPC_X_5_3) + (rA_2_4 * rMPC_X_5_4) + (rA_2_5 * rMPC_X_5_5) + (rA_2_6 * rMPC_X_5_6) + (rA_2_7 * rMPC_X_5_7) + (rA_2_8 * rMPC_X_5_8)) + ((rB_2_1 * rMPC_U_5_1) + (rB_2_2 * rMPC_U_5_2) + (rB_2_3 * rMPC_U_5_3) + (rB_2_4 * rMPC_U_5_4));
    rMPC_E_6_2 := rMPC_X_6_2 - rMPC_Ref_2;
    rMPC_X_6_3 := ((rA_3_1 * rMPC_X_5_1) + (rA_3_2 * rMPC_X_5_2) + (rA_3_3 * rMPC_X_5_3) + (rA_3_4 * rMPC_X_5_4) + (rA_3_5 * rMPC_X_5_5) + (rA_3_6 * rMPC_X_5_6) + (rA_3_7 * rMPC_X_5_7) + (rA_3_8 * rMPC_X_5_8)) + ((rB_3_1 * rMPC_U_5_1) + (rB_3_2 * rMPC_U_5_2) + (rB_3_3 * rMPC_U_5_3) + (rB_3_4 * rMPC_U_5_4));
    rMPC_E_6_3 := rMPC_X_6_3 - rMPC_Ref_3;
    rMPC_X_6_4 := ((rA_4_1 * rMPC_X_5_1) + (rA_4_2 * rMPC_X_5_2) + (rA_4_3 * rMPC_X_5_3) + (rA_4_4 * rMPC_X_5_4) + (rA_4_5 * rMPC_X_5_5) + (rA_4_6 * rMPC_X_5_6) + (rA_4_7 * rMPC_X_5_7) + (rA_4_8 * rMPC_X_5_8)) + ((rB_4_1 * rMPC_U_5_1) + (rB_4_2 * rMPC_U_5_2) + (rB_4_3 * rMPC_U_5_3) + (rB_4_4 * rMPC_U_5_4));
    rMPC_E_6_4 := rMPC_X_6_4 - rMPC_Ref_4;
    rMPC_X_6_5 := ((rA_5_1 * rMPC_X_5_1) + (rA_5_2 * rMPC_X_5_2) + (rA_5_3 * rMPC_X_5_3) + (rA_5_4 * rMPC_X_5_4) + (rA_5_5 * rMPC_X_5_5) + (rA_5_6 * rMPC_X_5_6) + (rA_5_7 * rMPC_X_5_7) + (rA_5_8 * rMPC_X_5_8)) + ((rB_5_1 * rMPC_U_5_1) + (rB_5_2 * rMPC_U_5_2) + (rB_5_3 * rMPC_U_5_3) + (rB_5_4 * rMPC_U_5_4));
    rMPC_E_6_5 := rMPC_X_6_5 - rMPC_Ref_5;
    rMPC_X_6_6 := ((rA_6_1 * rMPC_X_5_1) + (rA_6_2 * rMPC_X_5_2) + (rA_6_3 * rMPC_X_5_3) + (rA_6_4 * rMPC_X_5_4) + (rA_6_5 * rMPC_X_5_5) + (rA_6_6 * rMPC_X_5_6) + (rA_6_7 * rMPC_X_5_7) + (rA_6_8 * rMPC_X_5_8)) + ((rB_6_1 * rMPC_U_5_1) + (rB_6_2 * rMPC_U_5_2) + (rB_6_3 * rMPC_U_5_3) + (rB_6_4 * rMPC_U_5_4));
    rMPC_E_6_6 := rMPC_X_6_6 - rMPC_Ref_6;
    rMPC_X_6_7 := ((rA_7_1 * rMPC_X_5_1) + (rA_7_2 * rMPC_X_5_2) + (rA_7_3 * rMPC_X_5_3) + (rA_7_4 * rMPC_X_5_4) + (rA_7_5 * rMPC_X_5_5) + (rA_7_6 * rMPC_X_5_6) + (rA_7_7 * rMPC_X_5_7) + (rA_7_8 * rMPC_X_5_8)) + ((rB_7_1 * rMPC_U_5_1) + (rB_7_2 * rMPC_U_5_2) + (rB_7_3 * rMPC_U_5_3) + (rB_7_4 * rMPC_U_5_4));
    rMPC_E_6_7 := rMPC_X_6_7 - rMPC_Ref_7;
    rMPC_X_6_8 := ((rA_8_1 * rMPC_X_5_1) + (rA_8_2 * rMPC_X_5_2) + (rA_8_3 * rMPC_X_5_3) + (rA_8_4 * rMPC_X_5_4) + (rA_8_5 * rMPC_X_5_5) + (rA_8_6 * rMPC_X_5_6) + (rA_8_7 * rMPC_X_5_7) + (rA_8_8 * rMPC_X_5_8)) + ((rB_8_1 * rMPC_U_5_1) + (rB_8_2 * rMPC_U_5_2) + (rB_8_3 * rMPC_U_5_3) + (rB_8_4 * rMPC_U_5_4));
    rMPC_E_6_8 := rMPC_X_6_8 - rMPC_Ref_8;
    rMPC_X_7_1 := ((rA_1_1 * rMPC_X_6_1) + (rA_1_2 * rMPC_X_6_2) + (rA_1_3 * rMPC_X_6_3) + (rA_1_4 * rMPC_X_6_4) + (rA_1_5 * rMPC_X_6_5) + (rA_1_6 * rMPC_X_6_6) + (rA_1_7 * rMPC_X_6_7) + (rA_1_8 * rMPC_X_6_8)) + ((rB_1_1 * rMPC_U_6_1) + (rB_1_2 * rMPC_U_6_2) + (rB_1_3 * rMPC_U_6_3) + (rB_1_4 * rMPC_U_6_4));
    rMPC_E_7_1 := rMPC_X_7_1 - rMPC_Ref_1;
    rMPC_X_7_2 := ((rA_2_1 * rMPC_X_6_1) + (rA_2_2 * rMPC_X_6_2) + (rA_2_3 * rMPC_X_6_3) + (rA_2_4 * rMPC_X_6_4) + (rA_2_5 * rMPC_X_6_5) + (rA_2_6 * rMPC_X_6_6) + (rA_2_7 * rMPC_X_6_7) + (rA_2_8 * rMPC_X_6_8)) + ((rB_2_1 * rMPC_U_6_1) + (rB_2_2 * rMPC_U_6_2) + (rB_2_3 * rMPC_U_6_3) + (rB_2_4 * rMPC_U_6_4));
    rMPC_E_7_2 := rMPC_X_7_2 - rMPC_Ref_2;
    rMPC_X_7_3 := ((rA_3_1 * rMPC_X_6_1) + (rA_3_2 * rMPC_X_6_2) + (rA_3_3 * rMPC_X_6_3) + (rA_3_4 * rMPC_X_6_4) + (rA_3_5 * rMPC_X_6_5) + (rA_3_6 * rMPC_X_6_6) + (rA_3_7 * rMPC_X_6_7) + (rA_3_8 * rMPC_X_6_8)) + ((rB_3_1 * rMPC_U_6_1) + (rB_3_2 * rMPC_U_6_2) + (rB_3_3 * rMPC_U_6_3) + (rB_3_4 * rMPC_U_6_4));
    rMPC_E_7_3 := rMPC_X_7_3 - rMPC_Ref_3;
    rMPC_X_7_4 := ((rA_4_1 * rMPC_X_6_1) + (rA_4_2 * rMPC_X_6_2) + (rA_4_3 * rMPC_X_6_3) + (rA_4_4 * rMPC_X_6_4) + (rA_4_5 * rMPC_X_6_5) + (rA_4_6 * rMPC_X_6_6) + (rA_4_7 * rMPC_X_6_7) + (rA_4_8 * rMPC_X_6_8)) + ((rB_4_1 * rMPC_U_6_1) + (rB_4_2 * rMPC_U_6_2) + (rB_4_3 * rMPC_U_6_3) + (rB_4_4 * rMPC_U_6_4));
    rMPC_E_7_4 := rMPC_X_7_4 - rMPC_Ref_4;
    rMPC_X_7_5 := ((rA_5_1 * rMPC_X_6_1) + (rA_5_2 * rMPC_X_6_2) + (rA_5_3 * rMPC_X_6_3) + (rA_5_4 * rMPC_X_6_4) + (rA_5_5 * rMPC_X_6_5) + (rA_5_6 * rMPC_X_6_6) + (rA_5_7 * rMPC_X_6_7) + (rA_5_8 * rMPC_X_6_8)) + ((rB_5_1 * rMPC_U_6_1) + (rB_5_2 * rMPC_U_6_2) + (rB_5_3 * rMPC_U_6_3) + (rB_5_4 * rMPC_U_6_4));
    rMPC_E_7_5 := rMPC_X_7_5 - rMPC_Ref_5;
    rMPC_X_7_6 := ((rA_6_1 * rMPC_X_6_1) + (rA_6_2 * rMPC_X_6_2) + (rA_6_3 * rMPC_X_6_3) + (rA_6_4 * rMPC_X_6_4) + (rA_6_5 * rMPC_X_6_5) + (rA_6_6 * rMPC_X_6_6) + (rA_6_7 * rMPC_X_6_7) + (rA_6_8 * rMPC_X_6_8)) + ((rB_6_1 * rMPC_U_6_1) + (rB_6_2 * rMPC_U_6_2) + (rB_6_3 * rMPC_U_6_3) + (rB_6_4 * rMPC_U_6_4));
    rMPC_E_7_6 := rMPC_X_7_6 - rMPC_Ref_6;
    rMPC_X_7_7 := ((rA_7_1 * rMPC_X_6_1) + (rA_7_2 * rMPC_X_6_2) + (rA_7_3 * rMPC_X_6_3) + (rA_7_4 * rMPC_X_6_4) + (rA_7_5 * rMPC_X_6_5) + (rA_7_6 * rMPC_X_6_6) + (rA_7_7 * rMPC_X_6_7) + (rA_7_8 * rMPC_X_6_8)) + ((rB_7_1 * rMPC_U_6_1) + (rB_7_2 * rMPC_U_6_2) + (rB_7_3 * rMPC_U_6_3) + (rB_7_4 * rMPC_U_6_4));
    rMPC_E_7_7 := rMPC_X_7_7 - rMPC_Ref_7;
    rMPC_X_7_8 := ((rA_8_1 * rMPC_X_6_1) + (rA_8_2 * rMPC_X_6_2) + (rA_8_3 * rMPC_X_6_3) + (rA_8_4 * rMPC_X_6_4) + (rA_8_5 * rMPC_X_6_5) + (rA_8_6 * rMPC_X_6_6) + (rA_8_7 * rMPC_X_6_7) + (rA_8_8 * rMPC_X_6_8)) + ((rB_8_1 * rMPC_U_6_1) + (rB_8_2 * rMPC_U_6_2) + (rB_8_3 * rMPC_U_6_3) + (rB_8_4 * rMPC_U_6_4));
    rMPC_E_7_8 := rMPC_X_7_8 - rMPC_Ref_8;
    rMPC_X_8_1 := ((rA_1_1 * rMPC_X_7_1) + (rA_1_2 * rMPC_X_7_2) + (rA_1_3 * rMPC_X_7_3) + (rA_1_4 * rMPC_X_7_4) + (rA_1_5 * rMPC_X_7_5) + (rA_1_6 * rMPC_X_7_6) + (rA_1_7 * rMPC_X_7_7) + (rA_1_8 * rMPC_X_7_8)) + ((rB_1_1 * rMPC_U_7_1) + (rB_1_2 * rMPC_U_7_2) + (rB_1_3 * rMPC_U_7_3) + (rB_1_4 * rMPC_U_7_4));
    rMPC_E_8_1 := rMPC_X_8_1 - rMPC_Ref_1;
    rMPC_X_8_2 := ((rA_2_1 * rMPC_X_7_1) + (rA_2_2 * rMPC_X_7_2) + (rA_2_3 * rMPC_X_7_3) + (rA_2_4 * rMPC_X_7_4) + (rA_2_5 * rMPC_X_7_5) + (rA_2_6 * rMPC_X_7_6) + (rA_2_7 * rMPC_X_7_7) + (rA_2_8 * rMPC_X_7_8)) + ((rB_2_1 * rMPC_U_7_1) + (rB_2_2 * rMPC_U_7_2) + (rB_2_3 * rMPC_U_7_3) + (rB_2_4 * rMPC_U_7_4));
    rMPC_E_8_2 := rMPC_X_8_2 - rMPC_Ref_2;
    rMPC_X_8_3 := ((rA_3_1 * rMPC_X_7_1) + (rA_3_2 * rMPC_X_7_2) + (rA_3_3 * rMPC_X_7_3) + (rA_3_4 * rMPC_X_7_4) + (rA_3_5 * rMPC_X_7_5) + (rA_3_6 * rMPC_X_7_6) + (rA_3_7 * rMPC_X_7_7) + (rA_3_8 * rMPC_X_7_8)) + ((rB_3_1 * rMPC_U_7_1) + (rB_3_2 * rMPC_U_7_2) + (rB_3_3 * rMPC_U_7_3) + (rB_3_4 * rMPC_U_7_4));
    rMPC_E_8_3 := rMPC_X_8_3 - rMPC_Ref_3;
    rMPC_X_8_4 := ((rA_4_1 * rMPC_X_7_1) + (rA_4_2 * rMPC_X_7_2) + (rA_4_3 * rMPC_X_7_3) + (rA_4_4 * rMPC_X_7_4) + (rA_4_5 * rMPC_X_7_5) + (rA_4_6 * rMPC_X_7_6) + (rA_4_7 * rMPC_X_7_7) + (rA_4_8 * rMPC_X_7_8)) + ((rB_4_1 * rMPC_U_7_1) + (rB_4_2 * rMPC_U_7_2) + (rB_4_3 * rMPC_U_7_3) + (rB_4_4 * rMPC_U_7_4));
    rMPC_E_8_4 := rMPC_X_8_4 - rMPC_Ref_4;
    rMPC_X_8_5 := ((rA_5_1 * rMPC_X_7_1) + (rA_5_2 * rMPC_X_7_2) + (rA_5_3 * rMPC_X_7_3) + (rA_5_4 * rMPC_X_7_4) + (rA_5_5 * rMPC_X_7_5) + (rA_5_6 * rMPC_X_7_6) + (rA_5_7 * rMPC_X_7_7) + (rA_5_8 * rMPC_X_7_8)) + ((rB_5_1 * rMPC_U_7_1) + (rB_5_2 * rMPC_U_7_2) + (rB_5_3 * rMPC_U_7_3) + (rB_5_4 * rMPC_U_7_4));
    rMPC_E_8_5 := rMPC_X_8_5 - rMPC_Ref_5;
    rMPC_X_8_6 := ((rA_6_1 * rMPC_X_7_1) + (rA_6_2 * rMPC_X_7_2) + (rA_6_3 * rMPC_X_7_3) + (rA_6_4 * rMPC_X_7_4) + (rA_6_5 * rMPC_X_7_5) + (rA_6_6 * rMPC_X_7_6) + (rA_6_7 * rMPC_X_7_7) + (rA_6_8 * rMPC_X_7_8)) + ((rB_6_1 * rMPC_U_7_1) + (rB_6_2 * rMPC_U_7_2) + (rB_6_3 * rMPC_U_7_3) + (rB_6_4 * rMPC_U_7_4));
    rMPC_E_8_6 := rMPC_X_8_6 - rMPC_Ref_6;
    rMPC_X_8_7 := ((rA_7_1 * rMPC_X_7_1) + (rA_7_2 * rMPC_X_7_2) + (rA_7_3 * rMPC_X_7_3) + (rA_7_4 * rMPC_X_7_4) + (rA_7_5 * rMPC_X_7_5) + (rA_7_6 * rMPC_X_7_6) + (rA_7_7 * rMPC_X_7_7) + (rA_7_8 * rMPC_X_7_8)) + ((rB_7_1 * rMPC_U_7_1) + (rB_7_2 * rMPC_U_7_2) + (rB_7_3 * rMPC_U_7_3) + (rB_7_4 * rMPC_U_7_4));
    rMPC_E_8_7 := rMPC_X_8_7 - rMPC_Ref_7;
    rMPC_X_8_8 := ((rA_8_1 * rMPC_X_7_1) + (rA_8_2 * rMPC_X_7_2) + (rA_8_3 * rMPC_X_7_3) + (rA_8_4 * rMPC_X_7_4) + (rA_8_5 * rMPC_X_7_5) + (rA_8_6 * rMPC_X_7_6) + (rA_8_7 * rMPC_X_7_7) + (rA_8_8 * rMPC_X_7_8)) + ((rB_8_1 * rMPC_U_7_1) + (rB_8_2 * rMPC_U_7_2) + (rB_8_3 * rMPC_U_7_3) + (rB_8_4 * rMPC_U_7_4));
    rMPC_E_8_8 := rMPC_X_8_8 - rMPC_Ref_8;

    (* --- Refinement Gradient Evaluation at Horizon Step h = 7 --- *)
    rMPC_GradU_7_1 := 2.0 * ((rB_1_1 * rMPC_P_1 * rMPC_E_8_1) + (rB_2_1 * rMPC_P_2 * rMPC_E_8_2) + (rB_3_1 * rMPC_P_3 * rMPC_E_8_3) + (rB_4_1 * rMPC_P_4 * rMPC_E_8_4) + (rB_5_1 * rMPC_P_5 * rMPC_E_8_5) + (rB_6_1 * rMPC_P_6 * rMPC_E_8_6) + (rB_7_1 * rMPC_P_7 * rMPC_E_8_7) + (rB_8_1 * rMPC_P_8 * rMPC_E_8_8)) + 2.0 * (rMPC_R_1 * rMPC_DU_7_1);
    (* Second PGD Update with Half Step Size *)
    rMPC_U_7_1 := rMPC_U_7_1 - (0.5 * rMPC_StepAlpha_1 * rMPC_GradU_7_1);
    IF rMPC_U_7_1 < rMPC_Umin_1 THEN
        rMPC_U_7_1 := rMPC_Umin_1;
    ELSIF rMPC_U_7_1 > rMPC_Umax_1 THEN
        rMPC_U_7_1 := rMPC_Umax_1;
    END_IF;
    IF (rMPC_U_7_1 - rMPC_U_6_1) > rMPC_DUmax_1 THEN
        rMPC_U_7_1 := rMPC_U_6_1 + rMPC_DUmax_1;
    ELSIF (rMPC_U_7_1 - rMPC_U_6_1) < -rMPC_DUmax_1 THEN
        rMPC_U_7_1 := rMPC_U_6_1 - rMPC_DUmax_1;
    END_IF;
    rMPC_GradU_7_2 := 2.0 * ((rB_1_2 * rMPC_P_1 * rMPC_E_8_1) + (rB_2_2 * rMPC_P_2 * rMPC_E_8_2) + (rB_3_2 * rMPC_P_3 * rMPC_E_8_3) + (rB_4_2 * rMPC_P_4 * rMPC_E_8_4) + (rB_5_2 * rMPC_P_5 * rMPC_E_8_5) + (rB_6_2 * rMPC_P_6 * rMPC_E_8_6) + (rB_7_2 * rMPC_P_7 * rMPC_E_8_7) + (rB_8_2 * rMPC_P_8 * rMPC_E_8_8)) + 2.0 * (rMPC_R_2 * rMPC_DU_7_2);
    (* Second PGD Update with Half Step Size *)
    rMPC_U_7_2 := rMPC_U_7_2 - (0.5 * rMPC_StepAlpha_2 * rMPC_GradU_7_2);
    IF rMPC_U_7_2 < rMPC_Umin_2 THEN
        rMPC_U_7_2 := rMPC_Umin_2;
    ELSIF rMPC_U_7_2 > rMPC_Umax_2 THEN
        rMPC_U_7_2 := rMPC_Umax_2;
    END_IF;
    IF (rMPC_U_7_2 - rMPC_U_6_2) > rMPC_DUmax_2 THEN
        rMPC_U_7_2 := rMPC_U_6_2 + rMPC_DUmax_2;
    ELSIF (rMPC_U_7_2 - rMPC_U_6_2) < -rMPC_DUmax_2 THEN
        rMPC_U_7_2 := rMPC_U_6_2 - rMPC_DUmax_2;
    END_IF;
    rMPC_GradU_7_3 := 2.0 * ((rB_1_3 * rMPC_P_1 * rMPC_E_8_1) + (rB_2_3 * rMPC_P_2 * rMPC_E_8_2) + (rB_3_3 * rMPC_P_3 * rMPC_E_8_3) + (rB_4_3 * rMPC_P_4 * rMPC_E_8_4) + (rB_5_3 * rMPC_P_5 * rMPC_E_8_5) + (rB_6_3 * rMPC_P_6 * rMPC_E_8_6) + (rB_7_3 * rMPC_P_7 * rMPC_E_8_7) + (rB_8_3 * rMPC_P_8 * rMPC_E_8_8)) + 2.0 * (rMPC_R_3 * rMPC_DU_7_3);
    (* Second PGD Update with Half Step Size *)
    rMPC_U_7_3 := rMPC_U_7_3 - (0.5 * rMPC_StepAlpha_3 * rMPC_GradU_7_3);
    IF rMPC_U_7_3 < rMPC_Umin_3 THEN
        rMPC_U_7_3 := rMPC_Umin_3;
    ELSIF rMPC_U_7_3 > rMPC_Umax_3 THEN
        rMPC_U_7_3 := rMPC_Umax_3;
    END_IF;
    IF (rMPC_U_7_3 - rMPC_U_6_3) > rMPC_DUmax_3 THEN
        rMPC_U_7_3 := rMPC_U_6_3 + rMPC_DUmax_3;
    ELSIF (rMPC_U_7_3 - rMPC_U_6_3) < -rMPC_DUmax_3 THEN
        rMPC_U_7_3 := rMPC_U_6_3 - rMPC_DUmax_3;
    END_IF;
    rMPC_GradU_7_4 := 2.0 * ((rB_1_4 * rMPC_P_1 * rMPC_E_8_1) + (rB_2_4 * rMPC_P_2 * rMPC_E_8_2) + (rB_3_4 * rMPC_P_3 * rMPC_E_8_3) + (rB_4_4 * rMPC_P_4 * rMPC_E_8_4) + (rB_5_4 * rMPC_P_5 * rMPC_E_8_5) + (rB_6_4 * rMPC_P_6 * rMPC_E_8_6) + (rB_7_4 * rMPC_P_7 * rMPC_E_8_7) + (rB_8_4 * rMPC_P_8 * rMPC_E_8_8)) + 2.0 * (rMPC_R_4 * rMPC_DU_7_4);
    (* Second PGD Update with Half Step Size *)
    rMPC_U_7_4 := rMPC_U_7_4 - (0.5 * rMPC_StepAlpha_4 * rMPC_GradU_7_4);
    IF rMPC_U_7_4 < rMPC_Umin_4 THEN
        rMPC_U_7_4 := rMPC_Umin_4;
    ELSIF rMPC_U_7_4 > rMPC_Umax_4 THEN
        rMPC_U_7_4 := rMPC_Umax_4;
    END_IF;
    IF (rMPC_U_7_4 - rMPC_U_6_4) > rMPC_DUmax_4 THEN
        rMPC_U_7_4 := rMPC_U_6_4 + rMPC_DUmax_4;
    ELSIF (rMPC_U_7_4 - rMPC_U_6_4) < -rMPC_DUmax_4 THEN
        rMPC_U_7_4 := rMPC_U_6_4 - rMPC_DUmax_4;
    END_IF;

    (* --- Refinement Gradient Evaluation at Horizon Step h = 6 --- *)
    rMPC_GradU_6_1 := 2.0 * ((rB_1_1 * rMPC_Q_1 * rMPC_E_7_1) + (rB_2_1 * rMPC_Q_2 * rMPC_E_7_2) + (rB_3_1 * rMPC_Q_3 * rMPC_E_7_3) + (rB_4_1 * rMPC_Q_4 * rMPC_E_7_4) + (rB_5_1 * rMPC_Q_5 * rMPC_E_7_5) + (rB_6_1 * rMPC_Q_6 * rMPC_E_7_6) + (rB_7_1 * rMPC_Q_7 * rMPC_E_7_7) + (rB_8_1 * rMPC_Q_8 * rMPC_E_7_8)) + 1.25 * ((rB_1_1 * rA_1_1 * rMPC_Q_1 * rMPC_E_8_1) + (rB_2_1 * rA_2_2 * rMPC_Q_2 * rMPC_E_8_2) + (rB_3_1 * rA_3_3 * rMPC_Q_3 * rMPC_E_8_3) + (rB_4_1 * rA_4_4 * rMPC_Q_4 * rMPC_E_8_4) + (rB_5_1 * rA_5_5 * rMPC_Q_5 * rMPC_E_8_5) + (rB_6_1 * rA_6_6 * rMPC_Q_6 * rMPC_E_8_6) + (rB_7_1 * rA_7_7 * rMPC_Q_7 * rMPC_E_8_7) + (rB_8_1 * rA_8_8 * rMPC_Q_8 * rMPC_E_8_8)) + 2.0 * (rMPC_R_1 * rMPC_DU_6_1);
    (* Second PGD Update with Half Step Size *)
    rMPC_U_6_1 := rMPC_U_6_1 - (0.5 * rMPC_StepAlpha_1 * rMPC_GradU_6_1);
    IF rMPC_U_6_1 < rMPC_Umin_1 THEN
        rMPC_U_6_1 := rMPC_Umin_1;
    ELSIF rMPC_U_6_1 > rMPC_Umax_1 THEN
        rMPC_U_6_1 := rMPC_Umax_1;
    END_IF;
    IF (rMPC_U_6_1 - rMPC_U_5_1) > rMPC_DUmax_1 THEN
        rMPC_U_6_1 := rMPC_U_5_1 + rMPC_DUmax_1;
    ELSIF (rMPC_U_6_1 - rMPC_U_5_1) < -rMPC_DUmax_1 THEN
        rMPC_U_6_1 := rMPC_U_5_1 - rMPC_DUmax_1;
    END_IF;
    rMPC_GradU_6_2 := 2.0 * ((rB_1_2 * rMPC_Q_1 * rMPC_E_7_1) + (rB_2_2 * rMPC_Q_2 * rMPC_E_7_2) + (rB_3_2 * rMPC_Q_3 * rMPC_E_7_3) + (rB_4_2 * rMPC_Q_4 * rMPC_E_7_4) + (rB_5_2 * rMPC_Q_5 * rMPC_E_7_5) + (rB_6_2 * rMPC_Q_6 * rMPC_E_7_6) + (rB_7_2 * rMPC_Q_7 * rMPC_E_7_7) + (rB_8_2 * rMPC_Q_8 * rMPC_E_7_8)) + 1.25 * ((rB_1_2 * rA_1_1 * rMPC_Q_1 * rMPC_E_8_1) + (rB_2_2 * rA_2_2 * rMPC_Q_2 * rMPC_E_8_2) + (rB_3_2 * rA_3_3 * rMPC_Q_3 * rMPC_E_8_3) + (rB_4_2 * rA_4_4 * rMPC_Q_4 * rMPC_E_8_4) + (rB_5_2 * rA_5_5 * rMPC_Q_5 * rMPC_E_8_5) + (rB_6_2 * rA_6_6 * rMPC_Q_6 * rMPC_E_8_6) + (rB_7_2 * rA_7_7 * rMPC_Q_7 * rMPC_E_8_7) + (rB_8_2 * rA_8_8 * rMPC_Q_8 * rMPC_E_8_8)) + 2.0 * (rMPC_R_2 * rMPC_DU_6_2);
    (* Second PGD Update with Half Step Size *)
    rMPC_U_6_2 := rMPC_U_6_2 - (0.5 * rMPC_StepAlpha_2 * rMPC_GradU_6_2);
    IF rMPC_U_6_2 < rMPC_Umin_2 THEN
        rMPC_U_6_2 := rMPC_Umin_2;
    ELSIF rMPC_U_6_2 > rMPC_Umax_2 THEN
        rMPC_U_6_2 := rMPC_Umax_2;
    END_IF;
    IF (rMPC_U_6_2 - rMPC_U_5_2) > rMPC_DUmax_2 THEN
        rMPC_U_6_2 := rMPC_U_5_2 + rMPC_DUmax_2;
    ELSIF (rMPC_U_6_2 - rMPC_U_5_2) < -rMPC_DUmax_2 THEN
        rMPC_U_6_2 := rMPC_U_5_2 - rMPC_DUmax_2;
    END_IF;
    rMPC_GradU_6_3 := 2.0 * ((rB_1_3 * rMPC_Q_1 * rMPC_E_7_1) + (rB_2_3 * rMPC_Q_2 * rMPC_E_7_2) + (rB_3_3 * rMPC_Q_3 * rMPC_E_7_3) + (rB_4_3 * rMPC_Q_4 * rMPC_E_7_4) + (rB_5_3 * rMPC_Q_5 * rMPC_E_7_5) + (rB_6_3 * rMPC_Q_6 * rMPC_E_7_6) + (rB_7_3 * rMPC_Q_7 * rMPC_E_7_7) + (rB_8_3 * rMPC_Q_8 * rMPC_E_7_8)) + 1.25 * ((rB_1_3 * rA_1_1 * rMPC_Q_1 * rMPC_E_8_1) + (rB_2_3 * rA_2_2 * rMPC_Q_2 * rMPC_E_8_2) + (rB_3_3 * rA_3_3 * rMPC_Q_3 * rMPC_E_8_3) + (rB_4_3 * rA_4_4 * rMPC_Q_4 * rMPC_E_8_4) + (rB_5_3 * rA_5_5 * rMPC_Q_5 * rMPC_E_8_5) + (rB_6_3 * rA_6_6 * rMPC_Q_6 * rMPC_E_8_6) + (rB_7_3 * rA_7_7 * rMPC_Q_7 * rMPC_E_8_7) + (rB_8_3 * rA_8_8 * rMPC_Q_8 * rMPC_E_8_8)) + 2.0 * (rMPC_R_3 * rMPC_DU_6_3);
    (* Second PGD Update with Half Step Size *)
    rMPC_U_6_3 := rMPC_U_6_3 - (0.5 * rMPC_StepAlpha_3 * rMPC_GradU_6_3);
    IF rMPC_U_6_3 < rMPC_Umin_3 THEN
        rMPC_U_6_3 := rMPC_Umin_3;
    ELSIF rMPC_U_6_3 > rMPC_Umax_3 THEN
        rMPC_U_6_3 := rMPC_Umax_3;
    END_IF;
    IF (rMPC_U_6_3 - rMPC_U_5_3) > rMPC_DUmax_3 THEN
        rMPC_U_6_3 := rMPC_U_5_3 + rMPC_DUmax_3;
    ELSIF (rMPC_U_6_3 - rMPC_U_5_3) < -rMPC_DUmax_3 THEN
        rMPC_U_6_3 := rMPC_U_5_3 - rMPC_DUmax_3;
    END_IF;
    rMPC_GradU_6_4 := 2.0 * ((rB_1_4 * rMPC_Q_1 * rMPC_E_7_1) + (rB_2_4 * rMPC_Q_2 * rMPC_E_7_2) + (rB_3_4 * rMPC_Q_3 * rMPC_E_7_3) + (rB_4_4 * rMPC_Q_4 * rMPC_E_7_4) + (rB_5_4 * rMPC_Q_5 * rMPC_E_7_5) + (rB_6_4 * rMPC_Q_6 * rMPC_E_7_6) + (rB_7_4 * rMPC_Q_7 * rMPC_E_7_7) + (rB_8_4 * rMPC_Q_8 * rMPC_E_7_8)) + 1.25 * ((rB_1_4 * rA_1_1 * rMPC_Q_1 * rMPC_E_8_1) + (rB_2_4 * rA_2_2 * rMPC_Q_2 * rMPC_E_8_2) + (rB_3_4 * rA_3_3 * rMPC_Q_3 * rMPC_E_8_3) + (rB_4_4 * rA_4_4 * rMPC_Q_4 * rMPC_E_8_4) + (rB_5_4 * rA_5_5 * rMPC_Q_5 * rMPC_E_8_5) + (rB_6_4 * rA_6_6 * rMPC_Q_6 * rMPC_E_8_6) + (rB_7_4 * rA_7_7 * rMPC_Q_7 * rMPC_E_8_7) + (rB_8_4 * rA_8_8 * rMPC_Q_8 * rMPC_E_8_8)) + 2.0 * (rMPC_R_4 * rMPC_DU_6_4);
    (* Second PGD Update with Half Step Size *)
    rMPC_U_6_4 := rMPC_U_6_4 - (0.5 * rMPC_StepAlpha_4 * rMPC_GradU_6_4);
    IF rMPC_U_6_4 < rMPC_Umin_4 THEN
        rMPC_U_6_4 := rMPC_Umin_4;
    ELSIF rMPC_U_6_4 > rMPC_Umax_4 THEN
        rMPC_U_6_4 := rMPC_Umax_4;
    END_IF;
    IF (rMPC_U_6_4 - rMPC_U_5_4) > rMPC_DUmax_4 THEN
        rMPC_U_6_4 := rMPC_U_5_4 + rMPC_DUmax_4;
    ELSIF (rMPC_U_6_4 - rMPC_U_5_4) < -rMPC_DUmax_4 THEN
        rMPC_U_6_4 := rMPC_U_5_4 - rMPC_DUmax_4;
    END_IF;

    (* --- Refinement Gradient Evaluation at Horizon Step h = 5 --- *)
    rMPC_GradU_5_1 := 2.0 * ((rB_1_1 * rMPC_Q_1 * rMPC_E_6_1) + (rB_2_1 * rMPC_Q_2 * rMPC_E_6_2) + (rB_3_1 * rMPC_Q_3 * rMPC_E_6_3) + (rB_4_1 * rMPC_Q_4 * rMPC_E_6_4) + (rB_5_1 * rMPC_Q_5 * rMPC_E_6_5) + (rB_6_1 * rMPC_Q_6 * rMPC_E_6_6) + (rB_7_1 * rMPC_Q_7 * rMPC_E_6_7) + (rB_8_1 * rMPC_Q_8 * rMPC_E_6_8)) + 1.25 * ((rB_1_1 * rA_1_1 * rMPC_Q_1 * rMPC_E_7_1) + (rB_2_1 * rA_2_2 * rMPC_Q_2 * rMPC_E_7_2) + (rB_3_1 * rA_3_3 * rMPC_Q_3 * rMPC_E_7_3) + (rB_4_1 * rA_4_4 * rMPC_Q_4 * rMPC_E_7_4) + (rB_5_1 * rA_5_5 * rMPC_Q_5 * rMPC_E_7_5) + (rB_6_1 * rA_6_6 * rMPC_Q_6 * rMPC_E_7_6) + (rB_7_1 * rA_7_7 * rMPC_Q_7 * rMPC_E_7_7) + (rB_8_1 * rA_8_8 * rMPC_Q_8 * rMPC_E_7_8)) + 2.0 * (rMPC_R_1 * rMPC_DU_5_1);
    (* Second PGD Update with Half Step Size *)
    rMPC_U_5_1 := rMPC_U_5_1 - (0.5 * rMPC_StepAlpha_1 * rMPC_GradU_5_1);
    IF rMPC_U_5_1 < rMPC_Umin_1 THEN
        rMPC_U_5_1 := rMPC_Umin_1;
    ELSIF rMPC_U_5_1 > rMPC_Umax_1 THEN
        rMPC_U_5_1 := rMPC_Umax_1;
    END_IF;
    IF (rMPC_U_5_1 - rMPC_U_4_1) > rMPC_DUmax_1 THEN
        rMPC_U_5_1 := rMPC_U_4_1 + rMPC_DUmax_1;
    ELSIF (rMPC_U_5_1 - rMPC_U_4_1) < -rMPC_DUmax_1 THEN
        rMPC_U_5_1 := rMPC_U_4_1 - rMPC_DUmax_1;
    END_IF;
    rMPC_GradU_5_2 := 2.0 * ((rB_1_2 * rMPC_Q_1 * rMPC_E_6_1) + (rB_2_2 * rMPC_Q_2 * rMPC_E_6_2) + (rB_3_2 * rMPC_Q_3 * rMPC_E_6_3) + (rB_4_2 * rMPC_Q_4 * rMPC_E_6_4) + (rB_5_2 * rMPC_Q_5 * rMPC_E_6_5) + (rB_6_2 * rMPC_Q_6 * rMPC_E_6_6) + (rB_7_2 * rMPC_Q_7 * rMPC_E_6_7) + (rB_8_2 * rMPC_Q_8 * rMPC_E_6_8)) + 1.25 * ((rB_1_2 * rA_1_1 * rMPC_Q_1 * rMPC_E_7_1) + (rB_2_2 * rA_2_2 * rMPC_Q_2 * rMPC_E_7_2) + (rB_3_2 * rA_3_3 * rMPC_Q_3 * rMPC_E_7_3) + (rB_4_2 * rA_4_4 * rMPC_Q_4 * rMPC_E_7_4) + (rB_5_2 * rA_5_5 * rMPC_Q_5 * rMPC_E_7_5) + (rB_6_2 * rA_6_6 * rMPC_Q_6 * rMPC_E_7_6) + (rB_7_2 * rA_7_7 * rMPC_Q_7 * rMPC_E_7_7) + (rB_8_2 * rA_8_8 * rMPC_Q_8 * rMPC_E_7_8)) + 2.0 * (rMPC_R_2 * rMPC_DU_5_2);
    (* Second PGD Update with Half Step Size *)
    rMPC_U_5_2 := rMPC_U_5_2 - (0.5 * rMPC_StepAlpha_2 * rMPC_GradU_5_2);
    IF rMPC_U_5_2 < rMPC_Umin_2 THEN
        rMPC_U_5_2 := rMPC_Umin_2;
    ELSIF rMPC_U_5_2 > rMPC_Umax_2 THEN
        rMPC_U_5_2 := rMPC_Umax_2;
    END_IF;
    IF (rMPC_U_5_2 - rMPC_U_4_2) > rMPC_DUmax_2 THEN
        rMPC_U_5_2 := rMPC_U_4_2 + rMPC_DUmax_2;
    ELSIF (rMPC_U_5_2 - rMPC_U_4_2) < -rMPC_DUmax_2 THEN
        rMPC_U_5_2 := rMPC_U_4_2 - rMPC_DUmax_2;
    END_IF;
    rMPC_GradU_5_3 := 2.0 * ((rB_1_3 * rMPC_Q_1 * rMPC_E_6_1) + (rB_2_3 * rMPC_Q_2 * rMPC_E_6_2) + (rB_3_3 * rMPC_Q_3 * rMPC_E_6_3) + (rB_4_3 * rMPC_Q_4 * rMPC_E_6_4) + (rB_5_3 * rMPC_Q_5 * rMPC_E_6_5) + (rB_6_3 * rMPC_Q_6 * rMPC_E_6_6) + (rB_7_3 * rMPC_Q_7 * rMPC_E_6_7) + (rB_8_3 * rMPC_Q_8 * rMPC_E_6_8)) + 1.25 * ((rB_1_3 * rA_1_1 * rMPC_Q_1 * rMPC_E_7_1) + (rB_2_3 * rA_2_2 * rMPC_Q_2 * rMPC_E_7_2) + (rB_3_3 * rA_3_3 * rMPC_Q_3 * rMPC_E_7_3) + (rB_4_3 * rA_4_4 * rMPC_Q_4 * rMPC_E_7_4) + (rB_5_3 * rA_5_5 * rMPC_Q_5 * rMPC_E_7_5) + (rB_6_3 * rA_6_6 * rMPC_Q_6 * rMPC_E_7_6) + (rB_7_3 * rA_7_7 * rMPC_Q_7 * rMPC_E_7_7) + (rB_8_3 * rA_8_8 * rMPC_Q_8 * rMPC_E_7_8)) + 2.0 * (rMPC_R_3 * rMPC_DU_5_3);
    (* Second PGD Update with Half Step Size *)
    rMPC_U_5_3 := rMPC_U_5_3 - (0.5 * rMPC_StepAlpha_3 * rMPC_GradU_5_3);
    IF rMPC_U_5_3 < rMPC_Umin_3 THEN
        rMPC_U_5_3 := rMPC_Umin_3;
    ELSIF rMPC_U_5_3 > rMPC_Umax_3 THEN
        rMPC_U_5_3 := rMPC_Umax_3;
    END_IF;
    IF (rMPC_U_5_3 - rMPC_U_4_3) > rMPC_DUmax_3 THEN
        rMPC_U_5_3 := rMPC_U_4_3 + rMPC_DUmax_3;
    ELSIF (rMPC_U_5_3 - rMPC_U_4_3) < -rMPC_DUmax_3 THEN
        rMPC_U_5_3 := rMPC_U_4_3 - rMPC_DUmax_3;
    END_IF;
    rMPC_GradU_5_4 := 2.0 * ((rB_1_4 * rMPC_Q_1 * rMPC_E_6_1) + (rB_2_4 * rMPC_Q_2 * rMPC_E_6_2) + (rB_3_4 * rMPC_Q_3 * rMPC_E_6_3) + (rB_4_4 * rMPC_Q_4 * rMPC_E_6_4) + (rB_5_4 * rMPC_Q_5 * rMPC_E_6_5) + (rB_6_4 * rMPC_Q_6 * rMPC_E_6_6) + (rB_7_4 * rMPC_Q_7 * rMPC_E_6_7) + (rB_8_4 * rMPC_Q_8 * rMPC_E_6_8)) + 1.25 * ((rB_1_4 * rA_1_1 * rMPC_Q_1 * rMPC_E_7_1) + (rB_2_4 * rA_2_2 * rMPC_Q_2 * rMPC_E_7_2) + (rB_3_4 * rA_3_3 * rMPC_Q_3 * rMPC_E_7_3) + (rB_4_4 * rA_4_4 * rMPC_Q_4 * rMPC_E_7_4) + (rB_5_4 * rA_5_5 * rMPC_Q_5 * rMPC_E_7_5) + (rB_6_4 * rA_6_6 * rMPC_Q_6 * rMPC_E_7_6) + (rB_7_4 * rA_7_7 * rMPC_Q_7 * rMPC_E_7_7) + (rB_8_4 * rA_8_8 * rMPC_Q_8 * rMPC_E_7_8)) + 2.0 * (rMPC_R_4 * rMPC_DU_5_4);
    (* Second PGD Update with Half Step Size *)
    rMPC_U_5_4 := rMPC_U_5_4 - (0.5 * rMPC_StepAlpha_4 * rMPC_GradU_5_4);
    IF rMPC_U_5_4 < rMPC_Umin_4 THEN
        rMPC_U_5_4 := rMPC_Umin_4;
    ELSIF rMPC_U_5_4 > rMPC_Umax_4 THEN
        rMPC_U_5_4 := rMPC_Umax_4;
    END_IF;
    IF (rMPC_U_5_4 - rMPC_U_4_4) > rMPC_DUmax_4 THEN
        rMPC_U_5_4 := rMPC_U_4_4 + rMPC_DUmax_4;
    ELSIF (rMPC_U_5_4 - rMPC_U_4_4) < -rMPC_DUmax_4 THEN
        rMPC_U_5_4 := rMPC_U_4_4 - rMPC_DUmax_4;
    END_IF;

    (* --- Refinement Gradient Evaluation at Horizon Step h = 4 --- *)
    rMPC_GradU_4_1 := 2.0 * ((rB_1_1 * rMPC_Q_1 * rMPC_E_5_1) + (rB_2_1 * rMPC_Q_2 * rMPC_E_5_2) + (rB_3_1 * rMPC_Q_3 * rMPC_E_5_3) + (rB_4_1 * rMPC_Q_4 * rMPC_E_5_4) + (rB_5_1 * rMPC_Q_5 * rMPC_E_5_5) + (rB_6_1 * rMPC_Q_6 * rMPC_E_5_6) + (rB_7_1 * rMPC_Q_7 * rMPC_E_5_7) + (rB_8_1 * rMPC_Q_8 * rMPC_E_5_8)) + 1.25 * ((rB_1_1 * rA_1_1 * rMPC_Q_1 * rMPC_E_6_1) + (rB_2_1 * rA_2_2 * rMPC_Q_2 * rMPC_E_6_2) + (rB_3_1 * rA_3_3 * rMPC_Q_3 * rMPC_E_6_3) + (rB_4_1 * rA_4_4 * rMPC_Q_4 * rMPC_E_6_4) + (rB_5_1 * rA_5_5 * rMPC_Q_5 * rMPC_E_6_5) + (rB_6_1 * rA_6_6 * rMPC_Q_6 * rMPC_E_6_6) + (rB_7_1 * rA_7_7 * rMPC_Q_7 * rMPC_E_6_7) + (rB_8_1 * rA_8_8 * rMPC_Q_8 * rMPC_E_6_8)) + 2.0 * (rMPC_R_1 * rMPC_DU_4_1);
    (* Second PGD Update with Half Step Size *)
    rMPC_U_4_1 := rMPC_U_4_1 - (0.5 * rMPC_StepAlpha_1 * rMPC_GradU_4_1);
    IF rMPC_U_4_1 < rMPC_Umin_1 THEN
        rMPC_U_4_1 := rMPC_Umin_1;
    ELSIF rMPC_U_4_1 > rMPC_Umax_1 THEN
        rMPC_U_4_1 := rMPC_Umax_1;
    END_IF;
    IF (rMPC_U_4_1 - rMPC_U_3_1) > rMPC_DUmax_1 THEN
        rMPC_U_4_1 := rMPC_U_3_1 + rMPC_DUmax_1;
    ELSIF (rMPC_U_4_1 - rMPC_U_3_1) < -rMPC_DUmax_1 THEN
        rMPC_U_4_1 := rMPC_U_3_1 - rMPC_DUmax_1;
    END_IF;
    rMPC_GradU_4_2 := 2.0 * ((rB_1_2 * rMPC_Q_1 * rMPC_E_5_1) + (rB_2_2 * rMPC_Q_2 * rMPC_E_5_2) + (rB_3_2 * rMPC_Q_3 * rMPC_E_5_3) + (rB_4_2 * rMPC_Q_4 * rMPC_E_5_4) + (rB_5_2 * rMPC_Q_5 * rMPC_E_5_5) + (rB_6_2 * rMPC_Q_6 * rMPC_E_5_6) + (rB_7_2 * rMPC_Q_7 * rMPC_E_5_7) + (rB_8_2 * rMPC_Q_8 * rMPC_E_5_8)) + 1.25 * ((rB_1_2 * rA_1_1 * rMPC_Q_1 * rMPC_E_6_1) + (rB_2_2 * rA_2_2 * rMPC_Q_2 * rMPC_E_6_2) + (rB_3_2 * rA_3_3 * rMPC_Q_3 * rMPC_E_6_3) + (rB_4_2 * rA_4_4 * rMPC_Q_4 * rMPC_E_6_4) + (rB_5_2 * rA_5_5 * rMPC_Q_5 * rMPC_E_6_5) + (rB_6_2 * rA_6_6 * rMPC_Q_6 * rMPC_E_6_6) + (rB_7_2 * rA_7_7 * rMPC_Q_7 * rMPC_E_6_7) + (rB_8_2 * rA_8_8 * rMPC_Q_8 * rMPC_E_6_8)) + 2.0 * (rMPC_R_2 * rMPC_DU_4_2);
    (* Second PGD Update with Half Step Size *)
    rMPC_U_4_2 := rMPC_U_4_2 - (0.5 * rMPC_StepAlpha_2 * rMPC_GradU_4_2);
    IF rMPC_U_4_2 < rMPC_Umin_2 THEN
        rMPC_U_4_2 := rMPC_Umin_2;
    ELSIF rMPC_U_4_2 > rMPC_Umax_2 THEN
        rMPC_U_4_2 := rMPC_Umax_2;
    END_IF;
    IF (rMPC_U_4_2 - rMPC_U_3_2) > rMPC_DUmax_2 THEN
        rMPC_U_4_2 := rMPC_U_3_2 + rMPC_DUmax_2;
    ELSIF (rMPC_U_4_2 - rMPC_U_3_2) < -rMPC_DUmax_2 THEN
        rMPC_U_4_2 := rMPC_U_3_2 - rMPC_DUmax_2;
    END_IF;
    rMPC_GradU_4_3 := 2.0 * ((rB_1_3 * rMPC_Q_1 * rMPC_E_5_1) + (rB_2_3 * rMPC_Q_2 * rMPC_E_5_2) + (rB_3_3 * rMPC_Q_3 * rMPC_E_5_3) + (rB_4_3 * rMPC_Q_4 * rMPC_E_5_4) + (rB_5_3 * rMPC_Q_5 * rMPC_E_5_5) + (rB_6_3 * rMPC_Q_6 * rMPC_E_5_6) + (rB_7_3 * rMPC_Q_7 * rMPC_E_5_7) + (rB_8_3 * rMPC_Q_8 * rMPC_E_5_8)) + 1.25 * ((rB_1_3 * rA_1_1 * rMPC_Q_1 * rMPC_E_6_1) + (rB_2_3 * rA_2_2 * rMPC_Q_2 * rMPC_E_6_2) + (rB_3_3 * rA_3_3 * rMPC_Q_3 * rMPC_E_6_3) + (rB_4_3 * rA_4_4 * rMPC_Q_4 * rMPC_E_6_4) + (rB_5_3 * rA_5_5 * rMPC_Q_5 * rMPC_E_6_5) + (rB_6_3 * rA_6_6 * rMPC_Q_6 * rMPC_E_6_6) + (rB_7_3 * rA_7_7 * rMPC_Q_7 * rMPC_E_6_7) + (rB_8_3 * rA_8_8 * rMPC_Q_8 * rMPC_E_6_8)) + 2.0 * (rMPC_R_3 * rMPC_DU_4_3);
    (* Second PGD Update with Half Step Size *)
    rMPC_U_4_3 := rMPC_U_4_3 - (0.5 * rMPC_StepAlpha_3 * rMPC_GradU_4_3);
    IF rMPC_U_4_3 < rMPC_Umin_3 THEN
        rMPC_U_4_3 := rMPC_Umin_3;
    ELSIF rMPC_U_4_3 > rMPC_Umax_3 THEN
        rMPC_U_4_3 := rMPC_Umax_3;
    END_IF;
    IF (rMPC_U_4_3 - rMPC_U_3_3) > rMPC_DUmax_3 THEN
        rMPC_U_4_3 := rMPC_U_3_3 + rMPC_DUmax_3;
    ELSIF (rMPC_U_4_3 - rMPC_U_3_3) < -rMPC_DUmax_3 THEN
        rMPC_U_4_3 := rMPC_U_3_3 - rMPC_DUmax_3;
    END_IF;
    rMPC_GradU_4_4 := 2.0 * ((rB_1_4 * rMPC_Q_1 * rMPC_E_5_1) + (rB_2_4 * rMPC_Q_2 * rMPC_E_5_2) + (rB_3_4 * rMPC_Q_3 * rMPC_E_5_3) + (rB_4_4 * rMPC_Q_4 * rMPC_E_5_4) + (rB_5_4 * rMPC_Q_5 * rMPC_E_5_5) + (rB_6_4 * rMPC_Q_6 * rMPC_E_5_6) + (rB_7_4 * rMPC_Q_7 * rMPC_E_5_7) + (rB_8_4 * rMPC_Q_8 * rMPC_E_5_8)) + 1.25 * ((rB_1_4 * rA_1_1 * rMPC_Q_1 * rMPC_E_6_1) + (rB_2_4 * rA_2_2 * rMPC_Q_2 * rMPC_E_6_2) + (rB_3_4 * rA_3_3 * rMPC_Q_3 * rMPC_E_6_3) + (rB_4_4 * rA_4_4 * rMPC_Q_4 * rMPC_E_6_4) + (rB_5_4 * rA_5_5 * rMPC_Q_5 * rMPC_E_6_5) + (rB_6_4 * rA_6_6 * rMPC_Q_6 * rMPC_E_6_6) + (rB_7_4 * rA_7_7 * rMPC_Q_7 * rMPC_E_6_7) + (rB_8_4 * rA_8_8 * rMPC_Q_8 * rMPC_E_6_8)) + 2.0 * (rMPC_R_4 * rMPC_DU_4_4);
    (* Second PGD Update with Half Step Size *)
    rMPC_U_4_4 := rMPC_U_4_4 - (0.5 * rMPC_StepAlpha_4 * rMPC_GradU_4_4);
    IF rMPC_U_4_4 < rMPC_Umin_4 THEN
        rMPC_U_4_4 := rMPC_Umin_4;
    ELSIF rMPC_U_4_4 > rMPC_Umax_4 THEN
        rMPC_U_4_4 := rMPC_Umax_4;
    END_IF;
    IF (rMPC_U_4_4 - rMPC_U_3_4) > rMPC_DUmax_4 THEN
        rMPC_U_4_4 := rMPC_U_3_4 + rMPC_DUmax_4;
    ELSIF (rMPC_U_4_4 - rMPC_U_3_4) < -rMPC_DUmax_4 THEN
        rMPC_U_4_4 := rMPC_U_3_4 - rMPC_DUmax_4;
    END_IF;

    (* --- Refinement Gradient Evaluation at Horizon Step h = 3 --- *)
    rMPC_GradU_3_1 := 2.0 * ((rB_1_1 * rMPC_Q_1 * rMPC_E_4_1) + (rB_2_1 * rMPC_Q_2 * rMPC_E_4_2) + (rB_3_1 * rMPC_Q_3 * rMPC_E_4_3) + (rB_4_1 * rMPC_Q_4 * rMPC_E_4_4) + (rB_5_1 * rMPC_Q_5 * rMPC_E_4_5) + (rB_6_1 * rMPC_Q_6 * rMPC_E_4_6) + (rB_7_1 * rMPC_Q_7 * rMPC_E_4_7) + (rB_8_1 * rMPC_Q_8 * rMPC_E_4_8)) + 1.25 * ((rB_1_1 * rA_1_1 * rMPC_Q_1 * rMPC_E_5_1) + (rB_2_1 * rA_2_2 * rMPC_Q_2 * rMPC_E_5_2) + (rB_3_1 * rA_3_3 * rMPC_Q_3 * rMPC_E_5_3) + (rB_4_1 * rA_4_4 * rMPC_Q_4 * rMPC_E_5_4) + (rB_5_1 * rA_5_5 * rMPC_Q_5 * rMPC_E_5_5) + (rB_6_1 * rA_6_6 * rMPC_Q_6 * rMPC_E_5_6) + (rB_7_1 * rA_7_7 * rMPC_Q_7 * rMPC_E_5_7) + (rB_8_1 * rA_8_8 * rMPC_Q_8 * rMPC_E_5_8)) + 2.0 * (rMPC_R_1 * rMPC_DU_3_1);
    (* Second PGD Update with Half Step Size *)
    rMPC_U_3_1 := rMPC_U_3_1 - (0.5 * rMPC_StepAlpha_1 * rMPC_GradU_3_1);
    IF rMPC_U_3_1 < rMPC_Umin_1 THEN
        rMPC_U_3_1 := rMPC_Umin_1;
    ELSIF rMPC_U_3_1 > rMPC_Umax_1 THEN
        rMPC_U_3_1 := rMPC_Umax_1;
    END_IF;
    IF (rMPC_U_3_1 - rMPC_U_2_1) > rMPC_DUmax_1 THEN
        rMPC_U_3_1 := rMPC_U_2_1 + rMPC_DUmax_1;
    ELSIF (rMPC_U_3_1 - rMPC_U_2_1) < -rMPC_DUmax_1 THEN
        rMPC_U_3_1 := rMPC_U_2_1 - rMPC_DUmax_1;
    END_IF;
    rMPC_GradU_3_2 := 2.0 * ((rB_1_2 * rMPC_Q_1 * rMPC_E_4_1) + (rB_2_2 * rMPC_Q_2 * rMPC_E_4_2) + (rB_3_2 * rMPC_Q_3 * rMPC_E_4_3) + (rB_4_2 * rMPC_Q_4 * rMPC_E_4_4) + (rB_5_2 * rMPC_Q_5 * rMPC_E_4_5) + (rB_6_2 * rMPC_Q_6 * rMPC_E_4_6) + (rB_7_2 * rMPC_Q_7 * rMPC_E_4_7) + (rB_8_2 * rMPC_Q_8 * rMPC_E_4_8)) + 1.25 * ((rB_1_2 * rA_1_1 * rMPC_Q_1 * rMPC_E_5_1) + (rB_2_2 * rA_2_2 * rMPC_Q_2 * rMPC_E_5_2) + (rB_3_2 * rA_3_3 * rMPC_Q_3 * rMPC_E_5_3) + (rB_4_2 * rA_4_4 * rMPC_Q_4 * rMPC_E_5_4) + (rB_5_2 * rA_5_5 * rMPC_Q_5 * rMPC_E_5_5) + (rB_6_2 * rA_6_6 * rMPC_Q_6 * rMPC_E_5_6) + (rB_7_2 * rA_7_7 * rMPC_Q_7 * rMPC_E_5_7) + (rB_8_2 * rA_8_8 * rMPC_Q_8 * rMPC_E_5_8)) + 2.0 * (rMPC_R_2 * rMPC_DU_3_2);
    (* Second PGD Update with Half Step Size *)
    rMPC_U_3_2 := rMPC_U_3_2 - (0.5 * rMPC_StepAlpha_2 * rMPC_GradU_3_2);
    IF rMPC_U_3_2 < rMPC_Umin_2 THEN
        rMPC_U_3_2 := rMPC_Umin_2;
    ELSIF rMPC_U_3_2 > rMPC_Umax_2 THEN
        rMPC_U_3_2 := rMPC_Umax_2;
    END_IF;
    IF (rMPC_U_3_2 - rMPC_U_2_2) > rMPC_DUmax_2 THEN
        rMPC_U_3_2 := rMPC_U_2_2 + rMPC_DUmax_2;
    ELSIF (rMPC_U_3_2 - rMPC_U_2_2) < -rMPC_DUmax_2 THEN
        rMPC_U_3_2 := rMPC_U_2_2 - rMPC_DUmax_2;
    END_IF;
    rMPC_GradU_3_3 := 2.0 * ((rB_1_3 * rMPC_Q_1 * rMPC_E_4_1) + (rB_2_3 * rMPC_Q_2 * rMPC_E_4_2) + (rB_3_3 * rMPC_Q_3 * rMPC_E_4_3) + (rB_4_3 * rMPC_Q_4 * rMPC_E_4_4) + (rB_5_3 * rMPC_Q_5 * rMPC_E_4_5) + (rB_6_3 * rMPC_Q_6 * rMPC_E_4_6) + (rB_7_3 * rMPC_Q_7 * rMPC_E_4_7) + (rB_8_3 * rMPC_Q_8 * rMPC_E_4_8)) + 1.25 * ((rB_1_3 * rA_1_1 * rMPC_Q_1 * rMPC_E_5_1) + (rB_2_3 * rA_2_2 * rMPC_Q_2 * rMPC_E_5_2) + (rB_3_3 * rA_3_3 * rMPC_Q_3 * rMPC_E_5_3) + (rB_4_3 * rA_4_4 * rMPC_Q_4 * rMPC_E_5_4) + (rB_5_3 * rA_5_5 * rMPC_Q_5 * rMPC_E_5_5) + (rB_6_3 * rA_6_6 * rMPC_Q_6 * rMPC_E_5_6) + (rB_7_3 * rA_7_7 * rMPC_Q_7 * rMPC_E_5_7) + (rB_8_3 * rA_8_8 * rMPC_Q_8 * rMPC_E_5_8)) + 2.0 * (rMPC_R_3 * rMPC_DU_3_3);
    (* Second PGD Update with Half Step Size *)
    rMPC_U_3_3 := rMPC_U_3_3 - (0.5 * rMPC_StepAlpha_3 * rMPC_GradU_3_3);
    IF rMPC_U_3_3 < rMPC_Umin_3 THEN
        rMPC_U_3_3 := rMPC_Umin_3;
    ELSIF rMPC_U_3_3 > rMPC_Umax_3 THEN
        rMPC_U_3_3 := rMPC_Umax_3;
    END_IF;
    IF (rMPC_U_3_3 - rMPC_U_2_3) > rMPC_DUmax_3 THEN
        rMPC_U_3_3 := rMPC_U_2_3 + rMPC_DUmax_3;
    ELSIF (rMPC_U_3_3 - rMPC_U_2_3) < -rMPC_DUmax_3 THEN
        rMPC_U_3_3 := rMPC_U_2_3 - rMPC_DUmax_3;
    END_IF;
    rMPC_GradU_3_4 := 2.0 * ((rB_1_4 * rMPC_Q_1 * rMPC_E_4_1) + (rB_2_4 * rMPC_Q_2 * rMPC_E_4_2) + (rB_3_4 * rMPC_Q_3 * rMPC_E_4_3) + (rB_4_4 * rMPC_Q_4 * rMPC_E_4_4) + (rB_5_4 * rMPC_Q_5 * rMPC_E_4_5) + (rB_6_4 * rMPC_Q_6 * rMPC_E_4_6) + (rB_7_4 * rMPC_Q_7 * rMPC_E_4_7) + (rB_8_4 * rMPC_Q_8 * rMPC_E_4_8)) + 1.25 * ((rB_1_4 * rA_1_1 * rMPC_Q_1 * rMPC_E_5_1) + (rB_2_4 * rA_2_2 * rMPC_Q_2 * rMPC_E_5_2) + (rB_3_4 * rA_3_3 * rMPC_Q_3 * rMPC_E_5_3) + (rB_4_4 * rA_4_4 * rMPC_Q_4 * rMPC_E_5_4) + (rB_5_4 * rA_5_5 * rMPC_Q_5 * rMPC_E_5_5) + (rB_6_4 * rA_6_6 * rMPC_Q_6 * rMPC_E_5_6) + (rB_7_4 * rA_7_7 * rMPC_Q_7 * rMPC_E_5_7) + (rB_8_4 * rA_8_8 * rMPC_Q_8 * rMPC_E_5_8)) + 2.0 * (rMPC_R_4 * rMPC_DU_3_4);
    (* Second PGD Update with Half Step Size *)
    rMPC_U_3_4 := rMPC_U_3_4 - (0.5 * rMPC_StepAlpha_4 * rMPC_GradU_3_4);
    IF rMPC_U_3_4 < rMPC_Umin_4 THEN
        rMPC_U_3_4 := rMPC_Umin_4;
    ELSIF rMPC_U_3_4 > rMPC_Umax_4 THEN
        rMPC_U_3_4 := rMPC_Umax_4;
    END_IF;
    IF (rMPC_U_3_4 - rMPC_U_2_4) > rMPC_DUmax_4 THEN
        rMPC_U_3_4 := rMPC_U_2_4 + rMPC_DUmax_4;
    ELSIF (rMPC_U_3_4 - rMPC_U_2_4) < -rMPC_DUmax_4 THEN
        rMPC_U_3_4 := rMPC_U_2_4 - rMPC_DUmax_4;
    END_IF;

    (* --- Refinement Gradient Evaluation at Horizon Step h = 2 --- *)
    rMPC_GradU_2_1 := 2.0 * ((rB_1_1 * rMPC_Q_1 * rMPC_E_3_1) + (rB_2_1 * rMPC_Q_2 * rMPC_E_3_2) + (rB_3_1 * rMPC_Q_3 * rMPC_E_3_3) + (rB_4_1 * rMPC_Q_4 * rMPC_E_3_4) + (rB_5_1 * rMPC_Q_5 * rMPC_E_3_5) + (rB_6_1 * rMPC_Q_6 * rMPC_E_3_6) + (rB_7_1 * rMPC_Q_7 * rMPC_E_3_7) + (rB_8_1 * rMPC_Q_8 * rMPC_E_3_8)) + 1.25 * ((rB_1_1 * rA_1_1 * rMPC_Q_1 * rMPC_E_4_1) + (rB_2_1 * rA_2_2 * rMPC_Q_2 * rMPC_E_4_2) + (rB_3_1 * rA_3_3 * rMPC_Q_3 * rMPC_E_4_3) + (rB_4_1 * rA_4_4 * rMPC_Q_4 * rMPC_E_4_4) + (rB_5_1 * rA_5_5 * rMPC_Q_5 * rMPC_E_4_5) + (rB_6_1 * rA_6_6 * rMPC_Q_6 * rMPC_E_4_6) + (rB_7_1 * rA_7_7 * rMPC_Q_7 * rMPC_E_4_7) + (rB_8_1 * rA_8_8 * rMPC_Q_8 * rMPC_E_4_8)) + 2.0 * (rMPC_R_1 * rMPC_DU_2_1);
    (* Second PGD Update with Half Step Size *)
    rMPC_U_2_1 := rMPC_U_2_1 - (0.5 * rMPC_StepAlpha_1 * rMPC_GradU_2_1);
    IF rMPC_U_2_1 < rMPC_Umin_1 THEN
        rMPC_U_2_1 := rMPC_Umin_1;
    ELSIF rMPC_U_2_1 > rMPC_Umax_1 THEN
        rMPC_U_2_1 := rMPC_Umax_1;
    END_IF;
    IF (rMPC_U_2_1 - rMPC_U_1_1) > rMPC_DUmax_1 THEN
        rMPC_U_2_1 := rMPC_U_1_1 + rMPC_DUmax_1;
    ELSIF (rMPC_U_2_1 - rMPC_U_1_1) < -rMPC_DUmax_1 THEN
        rMPC_U_2_1 := rMPC_U_1_1 - rMPC_DUmax_1;
    END_IF;
    rMPC_GradU_2_2 := 2.0 * ((rB_1_2 * rMPC_Q_1 * rMPC_E_3_1) + (rB_2_2 * rMPC_Q_2 * rMPC_E_3_2) + (rB_3_2 * rMPC_Q_3 * rMPC_E_3_3) + (rB_4_2 * rMPC_Q_4 * rMPC_E_3_4) + (rB_5_2 * rMPC_Q_5 * rMPC_E_3_5) + (rB_6_2 * rMPC_Q_6 * rMPC_E_3_6) + (rB_7_2 * rMPC_Q_7 * rMPC_E_3_7) + (rB_8_2 * rMPC_Q_8 * rMPC_E_3_8)) + 1.25 * ((rB_1_2 * rA_1_1 * rMPC_Q_1 * rMPC_E_4_1) + (rB_2_2 * rA_2_2 * rMPC_Q_2 * rMPC_E_4_2) + (rB_3_2 * rA_3_3 * rMPC_Q_3 * rMPC_E_4_3) + (rB_4_2 * rA_4_4 * rMPC_Q_4 * rMPC_E_4_4) + (rB_5_2 * rA_5_5 * rMPC_Q_5 * rMPC_E_4_5) + (rB_6_2 * rA_6_6 * rMPC_Q_6 * rMPC_E_4_6) + (rB_7_2 * rA_7_7 * rMPC_Q_7 * rMPC_E_4_7) + (rB_8_2 * rA_8_8 * rMPC_Q_8 * rMPC_E_4_8)) + 2.0 * (rMPC_R_2 * rMPC_DU_2_2);
    (* Second PGD Update with Half Step Size *)
    rMPC_U_2_2 := rMPC_U_2_2 - (0.5 * rMPC_StepAlpha_2 * rMPC_GradU_2_2);
    IF rMPC_U_2_2 < rMPC_Umin_2 THEN
        rMPC_U_2_2 := rMPC_Umin_2;
    ELSIF rMPC_U_2_2 > rMPC_Umax_2 THEN
        rMPC_U_2_2 := rMPC_Umax_2;
    END_IF;
    IF (rMPC_U_2_2 - rMPC_U_1_2) > rMPC_DUmax_2 THEN
        rMPC_U_2_2 := rMPC_U_1_2 + rMPC_DUmax_2;
    ELSIF (rMPC_U_2_2 - rMPC_U_1_2) < -rMPC_DUmax_2 THEN
        rMPC_U_2_2 := rMPC_U_1_2 - rMPC_DUmax_2;
    END_IF;
    rMPC_GradU_2_3 := 2.0 * ((rB_1_3 * rMPC_Q_1 * rMPC_E_3_1) + (rB_2_3 * rMPC_Q_2 * rMPC_E_3_2) + (rB_3_3 * rMPC_Q_3 * rMPC_E_3_3) + (rB_4_3 * rMPC_Q_4 * rMPC_E_3_4) + (rB_5_3 * rMPC_Q_5 * rMPC_E_3_5) + (rB_6_3 * rMPC_Q_6 * rMPC_E_3_6) + (rB_7_3 * rMPC_Q_7 * rMPC_E_3_7) + (rB_8_3 * rMPC_Q_8 * rMPC_E_3_8)) + 1.25 * ((rB_1_3 * rA_1_1 * rMPC_Q_1 * rMPC_E_4_1) + (rB_2_3 * rA_2_2 * rMPC_Q_2 * rMPC_E_4_2) + (rB_3_3 * rA_3_3 * rMPC_Q_3 * rMPC_E_4_3) + (rB_4_3 * rA_4_4 * rMPC_Q_4 * rMPC_E_4_4) + (rB_5_3 * rA_5_5 * rMPC_Q_5 * rMPC_E_4_5) + (rB_6_3 * rA_6_6 * rMPC_Q_6 * rMPC_E_4_6) + (rB_7_3 * rA_7_7 * rMPC_Q_7 * rMPC_E_4_7) + (rB_8_3 * rA_8_8 * rMPC_Q_8 * rMPC_E_4_8)) + 2.0 * (rMPC_R_3 * rMPC_DU_2_3);
    (* Second PGD Update with Half Step Size *)
    rMPC_U_2_3 := rMPC_U_2_3 - (0.5 * rMPC_StepAlpha_3 * rMPC_GradU_2_3);
    IF rMPC_U_2_3 < rMPC_Umin_3 THEN
        rMPC_U_2_3 := rMPC_Umin_3;
    ELSIF rMPC_U_2_3 > rMPC_Umax_3 THEN
        rMPC_U_2_3 := rMPC_Umax_3;
    END_IF;
    IF (rMPC_U_2_3 - rMPC_U_1_3) > rMPC_DUmax_3 THEN
        rMPC_U_2_3 := rMPC_U_1_3 + rMPC_DUmax_3;
    ELSIF (rMPC_U_2_3 - rMPC_U_1_3) < -rMPC_DUmax_3 THEN
        rMPC_U_2_3 := rMPC_U_1_3 - rMPC_DUmax_3;
    END_IF;
    rMPC_GradU_2_4 := 2.0 * ((rB_1_4 * rMPC_Q_1 * rMPC_E_3_1) + (rB_2_4 * rMPC_Q_2 * rMPC_E_3_2) + (rB_3_4 * rMPC_Q_3 * rMPC_E_3_3) + (rB_4_4 * rMPC_Q_4 * rMPC_E_3_4) + (rB_5_4 * rMPC_Q_5 * rMPC_E_3_5) + (rB_6_4 * rMPC_Q_6 * rMPC_E_3_6) + (rB_7_4 * rMPC_Q_7 * rMPC_E_3_7) + (rB_8_4 * rMPC_Q_8 * rMPC_E_3_8)) + 1.25 * ((rB_1_4 * rA_1_1 * rMPC_Q_1 * rMPC_E_4_1) + (rB_2_4 * rA_2_2 * rMPC_Q_2 * rMPC_E_4_2) + (rB_3_4 * rA_3_3 * rMPC_Q_3 * rMPC_E_4_3) + (rB_4_4 * rA_4_4 * rMPC_Q_4 * rMPC_E_4_4) + (rB_5_4 * rA_5_5 * rMPC_Q_5 * rMPC_E_4_5) + (rB_6_4 * rA_6_6 * rMPC_Q_6 * rMPC_E_4_6) + (rB_7_4 * rA_7_7 * rMPC_Q_7 * rMPC_E_4_7) + (rB_8_4 * rA_8_8 * rMPC_Q_8 * rMPC_E_4_8)) + 2.0 * (rMPC_R_4 * rMPC_DU_2_4);
    (* Second PGD Update with Half Step Size *)
    rMPC_U_2_4 := rMPC_U_2_4 - (0.5 * rMPC_StepAlpha_4 * rMPC_GradU_2_4);
    IF rMPC_U_2_4 < rMPC_Umin_4 THEN
        rMPC_U_2_4 := rMPC_Umin_4;
    ELSIF rMPC_U_2_4 > rMPC_Umax_4 THEN
        rMPC_U_2_4 := rMPC_Umax_4;
    END_IF;
    IF (rMPC_U_2_4 - rMPC_U_1_4) > rMPC_DUmax_4 THEN
        rMPC_U_2_4 := rMPC_U_1_4 + rMPC_DUmax_4;
    ELSIF (rMPC_U_2_4 - rMPC_U_1_4) < -rMPC_DUmax_4 THEN
        rMPC_U_2_4 := rMPC_U_1_4 - rMPC_DUmax_4;
    END_IF;

    (* --- Refinement Gradient Evaluation at Horizon Step h = 1 --- *)
    rMPC_GradU_1_1 := 2.0 * ((rB_1_1 * rMPC_Q_1 * rMPC_E_2_1) + (rB_2_1 * rMPC_Q_2 * rMPC_E_2_2) + (rB_3_1 * rMPC_Q_3 * rMPC_E_2_3) + (rB_4_1 * rMPC_Q_4 * rMPC_E_2_4) + (rB_5_1 * rMPC_Q_5 * rMPC_E_2_5) + (rB_6_1 * rMPC_Q_6 * rMPC_E_2_6) + (rB_7_1 * rMPC_Q_7 * rMPC_E_2_7) + (rB_8_1 * rMPC_Q_8 * rMPC_E_2_8)) + 1.25 * ((rB_1_1 * rA_1_1 * rMPC_Q_1 * rMPC_E_3_1) + (rB_2_1 * rA_2_2 * rMPC_Q_2 * rMPC_E_3_2) + (rB_3_1 * rA_3_3 * rMPC_Q_3 * rMPC_E_3_3) + (rB_4_1 * rA_4_4 * rMPC_Q_4 * rMPC_E_3_4) + (rB_5_1 * rA_5_5 * rMPC_Q_5 * rMPC_E_3_5) + (rB_6_1 * rA_6_6 * rMPC_Q_6 * rMPC_E_3_6) + (rB_7_1 * rA_7_7 * rMPC_Q_7 * rMPC_E_3_7) + (rB_8_1 * rA_8_8 * rMPC_Q_8 * rMPC_E_3_8)) + 2.0 * (rMPC_R_1 * rMPC_DU_1_1);
    (* Second PGD Update with Half Step Size *)
    rMPC_U_1_1 := rMPC_U_1_1 - (0.5 * rMPC_StepAlpha_1 * rMPC_GradU_1_1);
    IF rMPC_U_1_1 < rMPC_Umin_1 THEN
        rMPC_U_1_1 := rMPC_Umin_1;
    ELSIF rMPC_U_1_1 > rMPC_Umax_1 THEN
        rMPC_U_1_1 := rMPC_Umax_1;
    END_IF;
    IF (rMPC_U_1_1 - rMPC_U_0_1) > rMPC_DUmax_1 THEN
        rMPC_U_1_1 := rMPC_U_0_1 + rMPC_DUmax_1;
    ELSIF (rMPC_U_1_1 - rMPC_U_0_1) < -rMPC_DUmax_1 THEN
        rMPC_U_1_1 := rMPC_U_0_1 - rMPC_DUmax_1;
    END_IF;
    rMPC_GradU_1_2 := 2.0 * ((rB_1_2 * rMPC_Q_1 * rMPC_E_2_1) + (rB_2_2 * rMPC_Q_2 * rMPC_E_2_2) + (rB_3_2 * rMPC_Q_3 * rMPC_E_2_3) + (rB_4_2 * rMPC_Q_4 * rMPC_E_2_4) + (rB_5_2 * rMPC_Q_5 * rMPC_E_2_5) + (rB_6_2 * rMPC_Q_6 * rMPC_E_2_6) + (rB_7_2 * rMPC_Q_7 * rMPC_E_2_7) + (rB_8_2 * rMPC_Q_8 * rMPC_E_2_8)) + 1.25 * ((rB_1_2 * rA_1_1 * rMPC_Q_1 * rMPC_E_3_1) + (rB_2_2 * rA_2_2 * rMPC_Q_2 * rMPC_E_3_2) + (rB_3_2 * rA_3_3 * rMPC_Q_3 * rMPC_E_3_3) + (rB_4_2 * rA_4_4 * rMPC_Q_4 * rMPC_E_3_4) + (rB_5_2 * rA_5_5 * rMPC_Q_5 * rMPC_E_3_5) + (rB_6_2 * rA_6_6 * rMPC_Q_6 * rMPC_E_3_6) + (rB_7_2 * rA_7_7 * rMPC_Q_7 * rMPC_E_3_7) + (rB_8_2 * rA_8_8 * rMPC_Q_8 * rMPC_E_3_8)) + 2.0 * (rMPC_R_2 * rMPC_DU_1_2);
    (* Second PGD Update with Half Step Size *)
    rMPC_U_1_2 := rMPC_U_1_2 - (0.5 * rMPC_StepAlpha_2 * rMPC_GradU_1_2);
    IF rMPC_U_1_2 < rMPC_Umin_2 THEN
        rMPC_U_1_2 := rMPC_Umin_2;
    ELSIF rMPC_U_1_2 > rMPC_Umax_2 THEN
        rMPC_U_1_2 := rMPC_Umax_2;
    END_IF;
    IF (rMPC_U_1_2 - rMPC_U_0_2) > rMPC_DUmax_2 THEN
        rMPC_U_1_2 := rMPC_U_0_2 + rMPC_DUmax_2;
    ELSIF (rMPC_U_1_2 - rMPC_U_0_2) < -rMPC_DUmax_2 THEN
        rMPC_U_1_2 := rMPC_U_0_2 - rMPC_DUmax_2;
    END_IF;
    rMPC_GradU_1_3 := 2.0 * ((rB_1_3 * rMPC_Q_1 * rMPC_E_2_1) + (rB_2_3 * rMPC_Q_2 * rMPC_E_2_2) + (rB_3_3 * rMPC_Q_3 * rMPC_E_2_3) + (rB_4_3 * rMPC_Q_4 * rMPC_E_2_4) + (rB_5_3 * rMPC_Q_5 * rMPC_E_2_5) + (rB_6_3 * rMPC_Q_6 * rMPC_E_2_6) + (rB_7_3 * rMPC_Q_7 * rMPC_E_2_7) + (rB_8_3 * rMPC_Q_8 * rMPC_E_2_8)) + 1.25 * ((rB_1_3 * rA_1_1 * rMPC_Q_1 * rMPC_E_3_1) + (rB_2_3 * rA_2_2 * rMPC_Q_2 * rMPC_E_3_2) + (rB_3_3 * rA_3_3 * rMPC_Q_3 * rMPC_E_3_3) + (rB_4_3 * rA_4_4 * rMPC_Q_4 * rMPC_E_3_4) + (rB_5_3 * rA_5_5 * rMPC_Q_5 * rMPC_E_3_5) + (rB_6_3 * rA_6_6 * rMPC_Q_6 * rMPC_E_3_6) + (rB_7_3 * rA_7_7 * rMPC_Q_7 * rMPC_E_3_7) + (rB_8_3 * rA_8_8 * rMPC_Q_8 * rMPC_E_3_8)) + 2.0 * (rMPC_R_3 * rMPC_DU_1_3);
    (* Second PGD Update with Half Step Size *)
    rMPC_U_1_3 := rMPC_U_1_3 - (0.5 * rMPC_StepAlpha_3 * rMPC_GradU_1_3);
    IF rMPC_U_1_3 < rMPC_Umin_3 THEN
        rMPC_U_1_3 := rMPC_Umin_3;
    ELSIF rMPC_U_1_3 > rMPC_Umax_3 THEN
        rMPC_U_1_3 := rMPC_Umax_3;
    END_IF;
    IF (rMPC_U_1_3 - rMPC_U_0_3) > rMPC_DUmax_3 THEN
        rMPC_U_1_3 := rMPC_U_0_3 + rMPC_DUmax_3;
    ELSIF (rMPC_U_1_3 - rMPC_U_0_3) < -rMPC_DUmax_3 THEN
        rMPC_U_1_3 := rMPC_U_0_3 - rMPC_DUmax_3;
    END_IF;
    rMPC_GradU_1_4 := 2.0 * ((rB_1_4 * rMPC_Q_1 * rMPC_E_2_1) + (rB_2_4 * rMPC_Q_2 * rMPC_E_2_2) + (rB_3_4 * rMPC_Q_3 * rMPC_E_2_3) + (rB_4_4 * rMPC_Q_4 * rMPC_E_2_4) + (rB_5_4 * rMPC_Q_5 * rMPC_E_2_5) + (rB_6_4 * rMPC_Q_6 * rMPC_E_2_6) + (rB_7_4 * rMPC_Q_7 * rMPC_E_2_7) + (rB_8_4 * rMPC_Q_8 * rMPC_E_2_8)) + 1.25 * ((rB_1_4 * rA_1_1 * rMPC_Q_1 * rMPC_E_3_1) + (rB_2_4 * rA_2_2 * rMPC_Q_2 * rMPC_E_3_2) + (rB_3_4 * rA_3_3 * rMPC_Q_3 * rMPC_E_3_3) + (rB_4_4 * rA_4_4 * rMPC_Q_4 * rMPC_E_3_4) + (rB_5_4 * rA_5_5 * rMPC_Q_5 * rMPC_E_3_5) + (rB_6_4 * rA_6_6 * rMPC_Q_6 * rMPC_E_3_6) + (rB_7_4 * rA_7_7 * rMPC_Q_7 * rMPC_E_3_7) + (rB_8_4 * rA_8_8 * rMPC_Q_8 * rMPC_E_3_8)) + 2.0 * (rMPC_R_4 * rMPC_DU_1_4);
    (* Second PGD Update with Half Step Size *)
    rMPC_U_1_4 := rMPC_U_1_4 - (0.5 * rMPC_StepAlpha_4 * rMPC_GradU_1_4);
    IF rMPC_U_1_4 < rMPC_Umin_4 THEN
        rMPC_U_1_4 := rMPC_Umin_4;
    ELSIF rMPC_U_1_4 > rMPC_Umax_4 THEN
        rMPC_U_1_4 := rMPC_Umax_4;
    END_IF;
    IF (rMPC_U_1_4 - rMPC_U_0_4) > rMPC_DUmax_4 THEN
        rMPC_U_1_4 := rMPC_U_0_4 + rMPC_DUmax_4;
    ELSIF (rMPC_U_1_4 - rMPC_U_0_4) < -rMPC_DUmax_4 THEN
        rMPC_U_1_4 := rMPC_U_0_4 - rMPC_DUmax_4;
    END_IF;

    (* --- Refinement Gradient Evaluation at Horizon Step h = 0 --- *)
    rMPC_GradU_0_1 := 2.0 * ((rB_1_1 * rMPC_Q_1 * rMPC_E_1_1) + (rB_2_1 * rMPC_Q_2 * rMPC_E_1_2) + (rB_3_1 * rMPC_Q_3 * rMPC_E_1_3) + (rB_4_1 * rMPC_Q_4 * rMPC_E_1_4) + (rB_5_1 * rMPC_Q_5 * rMPC_E_1_5) + (rB_6_1 * rMPC_Q_6 * rMPC_E_1_6) + (rB_7_1 * rMPC_Q_7 * rMPC_E_1_7) + (rB_8_1 * rMPC_Q_8 * rMPC_E_1_8)) + 1.25 * ((rB_1_1 * rA_1_1 * rMPC_Q_1 * rMPC_E_2_1) + (rB_2_1 * rA_2_2 * rMPC_Q_2 * rMPC_E_2_2) + (rB_3_1 * rA_3_3 * rMPC_Q_3 * rMPC_E_2_3) + (rB_4_1 * rA_4_4 * rMPC_Q_4 * rMPC_E_2_4) + (rB_5_1 * rA_5_5 * rMPC_Q_5 * rMPC_E_2_5) + (rB_6_1 * rA_6_6 * rMPC_Q_6 * rMPC_E_2_6) + (rB_7_1 * rA_7_7 * rMPC_Q_7 * rMPC_E_2_7) + (rB_8_1 * rA_8_8 * rMPC_Q_8 * rMPC_E_2_8)) + 2.0 * (rMPC_R_1 * rMPC_DU_0_1);
    (* Second PGD Update with Half Step Size *)
    rMPC_U_0_1 := rMPC_U_0_1 - (0.5 * rMPC_StepAlpha_1 * rMPC_GradU_0_1);
    IF rMPC_U_0_1 < rMPC_Umin_1 THEN
        rMPC_U_0_1 := rMPC_Umin_1;
    ELSIF rMPC_U_0_1 > rMPC_Umax_1 THEN
        rMPC_U_0_1 := rMPC_Umax_1;
    END_IF;
    IF (rMPC_U_0_1 - rU_Prev_1) > rMPC_DUmax_1 THEN
        rMPC_U_0_1 := rU_Prev_1 + rMPC_DUmax_1;
    ELSIF (rMPC_U_0_1 - rU_Prev_1) < -rMPC_DUmax_1 THEN
        rMPC_U_0_1 := rU_Prev_1 - rMPC_DUmax_1;
    END_IF;
    rMPC_GradU_0_2 := 2.0 * ((rB_1_2 * rMPC_Q_1 * rMPC_E_1_1) + (rB_2_2 * rMPC_Q_2 * rMPC_E_1_2) + (rB_3_2 * rMPC_Q_3 * rMPC_E_1_3) + (rB_4_2 * rMPC_Q_4 * rMPC_E_1_4) + (rB_5_2 * rMPC_Q_5 * rMPC_E_1_5) + (rB_6_2 * rMPC_Q_6 * rMPC_E_1_6) + (rB_7_2 * rMPC_Q_7 * rMPC_E_1_7) + (rB_8_2 * rMPC_Q_8 * rMPC_E_1_8)) + 1.25 * ((rB_1_2 * rA_1_1 * rMPC_Q_1 * rMPC_E_2_1) + (rB_2_2 * rA_2_2 * rMPC_Q_2 * rMPC_E_2_2) + (rB_3_2 * rA_3_3 * rMPC_Q_3 * rMPC_E_2_3) + (rB_4_2 * rA_4_4 * rMPC_Q_4 * rMPC_E_2_4) + (rB_5_2 * rA_5_5 * rMPC_Q_5 * rMPC_E_2_5) + (rB_6_2 * rA_6_6 * rMPC_Q_6 * rMPC_E_2_6) + (rB_7_2 * rA_7_7 * rMPC_Q_7 * rMPC_E_2_7) + (rB_8_2 * rA_8_8 * rMPC_Q_8 * rMPC_E_2_8)) + 2.0 * (rMPC_R_2 * rMPC_DU_0_2);
    (* Second PGD Update with Half Step Size *)
    rMPC_U_0_2 := rMPC_U_0_2 - (0.5 * rMPC_StepAlpha_2 * rMPC_GradU_0_2);
    IF rMPC_U_0_2 < rMPC_Umin_2 THEN
        rMPC_U_0_2 := rMPC_Umin_2;
    ELSIF rMPC_U_0_2 > rMPC_Umax_2 THEN
        rMPC_U_0_2 := rMPC_Umax_2;
    END_IF;
    IF (rMPC_U_0_2 - rU_Prev_2) > rMPC_DUmax_2 THEN
        rMPC_U_0_2 := rU_Prev_2 + rMPC_DUmax_2;
    ELSIF (rMPC_U_0_2 - rU_Prev_2) < -rMPC_DUmax_2 THEN
        rMPC_U_0_2 := rU_Prev_2 - rMPC_DUmax_2;
    END_IF;
    rMPC_GradU_0_3 := 2.0 * ((rB_1_3 * rMPC_Q_1 * rMPC_E_1_1) + (rB_2_3 * rMPC_Q_2 * rMPC_E_1_2) + (rB_3_3 * rMPC_Q_3 * rMPC_E_1_3) + (rB_4_3 * rMPC_Q_4 * rMPC_E_1_4) + (rB_5_3 * rMPC_Q_5 * rMPC_E_1_5) + (rB_6_3 * rMPC_Q_6 * rMPC_E_1_6) + (rB_7_3 * rMPC_Q_7 * rMPC_E_1_7) + (rB_8_3 * rMPC_Q_8 * rMPC_E_1_8)) + 1.25 * ((rB_1_3 * rA_1_1 * rMPC_Q_1 * rMPC_E_2_1) + (rB_2_3 * rA_2_2 * rMPC_Q_2 * rMPC_E_2_2) + (rB_3_3 * rA_3_3 * rMPC_Q_3 * rMPC_E_2_3) + (rB_4_3 * rA_4_4 * rMPC_Q_4 * rMPC_E_2_4) + (rB_5_3 * rA_5_5 * rMPC_Q_5 * rMPC_E_2_5) + (rB_6_3 * rA_6_6 * rMPC_Q_6 * rMPC_E_2_6) + (rB_7_3 * rA_7_7 * rMPC_Q_7 * rMPC_E_2_7) + (rB_8_3 * rA_8_8 * rMPC_Q_8 * rMPC_E_2_8)) + 2.0 * (rMPC_R_3 * rMPC_DU_0_3);
    (* Second PGD Update with Half Step Size *)
    rMPC_U_0_3 := rMPC_U_0_3 - (0.5 * rMPC_StepAlpha_3 * rMPC_GradU_0_3);
    IF rMPC_U_0_3 < rMPC_Umin_3 THEN
        rMPC_U_0_3 := rMPC_Umin_3;
    ELSIF rMPC_U_0_3 > rMPC_Umax_3 THEN
        rMPC_U_0_3 := rMPC_Umax_3;
    END_IF;
    IF (rMPC_U_0_3 - rU_Prev_3) > rMPC_DUmax_3 THEN
        rMPC_U_0_3 := rU_Prev_3 + rMPC_DUmax_3;
    ELSIF (rMPC_U_0_3 - rU_Prev_3) < -rMPC_DUmax_3 THEN
        rMPC_U_0_3 := rU_Prev_3 - rMPC_DUmax_3;
    END_IF;
    rMPC_GradU_0_4 := 2.0 * ((rB_1_4 * rMPC_Q_1 * rMPC_E_1_1) + (rB_2_4 * rMPC_Q_2 * rMPC_E_1_2) + (rB_3_4 * rMPC_Q_3 * rMPC_E_1_3) + (rB_4_4 * rMPC_Q_4 * rMPC_E_1_4) + (rB_5_4 * rMPC_Q_5 * rMPC_E_1_5) + (rB_6_4 * rMPC_Q_6 * rMPC_E_1_6) + (rB_7_4 * rMPC_Q_7 * rMPC_E_1_7) + (rB_8_4 * rMPC_Q_8 * rMPC_E_1_8)) + 1.25 * ((rB_1_4 * rA_1_1 * rMPC_Q_1 * rMPC_E_2_1) + (rB_2_4 * rA_2_2 * rMPC_Q_2 * rMPC_E_2_2) + (rB_3_4 * rA_3_3 * rMPC_Q_3 * rMPC_E_2_3) + (rB_4_4 * rA_4_4 * rMPC_Q_4 * rMPC_E_2_4) + (rB_5_4 * rA_5_5 * rMPC_Q_5 * rMPC_E_2_5) + (rB_6_4 * rA_6_6 * rMPC_Q_6 * rMPC_E_2_6) + (rB_7_4 * rA_7_7 * rMPC_Q_7 * rMPC_E_2_7) + (rB_8_4 * rA_8_8 * rMPC_Q_8 * rMPC_E_2_8)) + 2.0 * (rMPC_R_4 * rMPC_DU_0_4);
    (* Second PGD Update with Half Step Size *)
    rMPC_U_0_4 := rMPC_U_0_4 - (0.5 * rMPC_StepAlpha_4 * rMPC_GradU_0_4);
    IF rMPC_U_0_4 < rMPC_Umin_4 THEN
        rMPC_U_0_4 := rMPC_Umin_4;
    ELSIF rMPC_U_0_4 > rMPC_Umax_4 THEN
        rMPC_U_0_4 := rMPC_Umax_4;
    END_IF;
    IF (rMPC_U_0_4 - rU_Prev_4) > rMPC_DUmax_4 THEN
        rMPC_U_0_4 := rU_Prev_4 + rMPC_DUmax_4;
    ELSIF (rMPC_U_0_4 - rU_Prev_4) < -rMPC_DUmax_4 THEN
        rMPC_U_0_4 := rU_Prev_4 - rMPC_DUmax_4;
    END_IF;

END_IF;

(* Step 3.7: Third Unrolled Forward Rollout & Convergence Diagnostics (Pass 3) *)
rMPC_X_1_1 := ((rA_1_1 * rX_Hat_1) + (rA_1_2 * rX_Hat_2) + (rA_1_3 * rX_Hat_3) + (rA_1_4 * rX_Hat_4) + (rA_1_5 * rX_Hat_5) + (rA_1_6 * rX_Hat_6) + (rA_1_7 * rX_Hat_7) + (rA_1_8 * rX_Hat_8)) + ((rB_1_1 * rMPC_U_0_1) + (rB_1_2 * rMPC_U_0_2) + (rB_1_3 * rMPC_U_0_3) + (rB_1_4 * rMPC_U_0_4));
rMPC_E_1_1 := rMPC_X_1_1 - rMPC_Ref_1;
rMPC_X_1_2 := ((rA_2_1 * rX_Hat_1) + (rA_2_2 * rX_Hat_2) + (rA_2_3 * rX_Hat_3) + (rA_2_4 * rX_Hat_4) + (rA_2_5 * rX_Hat_5) + (rA_2_6 * rX_Hat_6) + (rA_2_7 * rX_Hat_7) + (rA_2_8 * rX_Hat_8)) + ((rB_2_1 * rMPC_U_0_1) + (rB_2_2 * rMPC_U_0_2) + (rB_2_3 * rMPC_U_0_3) + (rB_2_4 * rMPC_U_0_4));
rMPC_E_1_2 := rMPC_X_1_2 - rMPC_Ref_2;
rMPC_X_1_3 := ((rA_3_1 * rX_Hat_1) + (rA_3_2 * rX_Hat_2) + (rA_3_3 * rX_Hat_3) + (rA_3_4 * rX_Hat_4) + (rA_3_5 * rX_Hat_5) + (rA_3_6 * rX_Hat_6) + (rA_3_7 * rX_Hat_7) + (rA_3_8 * rX_Hat_8)) + ((rB_3_1 * rMPC_U_0_1) + (rB_3_2 * rMPC_U_0_2) + (rB_3_3 * rMPC_U_0_3) + (rB_3_4 * rMPC_U_0_4));
rMPC_E_1_3 := rMPC_X_1_3 - rMPC_Ref_3;
rMPC_X_1_4 := ((rA_4_1 * rX_Hat_1) + (rA_4_2 * rX_Hat_2) + (rA_4_3 * rX_Hat_3) + (rA_4_4 * rX_Hat_4) + (rA_4_5 * rX_Hat_5) + (rA_4_6 * rX_Hat_6) + (rA_4_7 * rX_Hat_7) + (rA_4_8 * rX_Hat_8)) + ((rB_4_1 * rMPC_U_0_1) + (rB_4_2 * rMPC_U_0_2) + (rB_4_3 * rMPC_U_0_3) + (rB_4_4 * rMPC_U_0_4));
rMPC_E_1_4 := rMPC_X_1_4 - rMPC_Ref_4;
rMPC_X_1_5 := ((rA_5_1 * rX_Hat_1) + (rA_5_2 * rX_Hat_2) + (rA_5_3 * rX_Hat_3) + (rA_5_4 * rX_Hat_4) + (rA_5_5 * rX_Hat_5) + (rA_5_6 * rX_Hat_6) + (rA_5_7 * rX_Hat_7) + (rA_5_8 * rX_Hat_8)) + ((rB_5_1 * rMPC_U_0_1) + (rB_5_2 * rMPC_U_0_2) + (rB_5_3 * rMPC_U_0_3) + (rB_5_4 * rMPC_U_0_4));
rMPC_E_1_5 := rMPC_X_1_5 - rMPC_Ref_5;
rMPC_X_1_6 := ((rA_6_1 * rX_Hat_1) + (rA_6_2 * rX_Hat_2) + (rA_6_3 * rX_Hat_3) + (rA_6_4 * rX_Hat_4) + (rA_6_5 * rX_Hat_5) + (rA_6_6 * rX_Hat_6) + (rA_6_7 * rX_Hat_7) + (rA_6_8 * rX_Hat_8)) + ((rB_6_1 * rMPC_U_0_1) + (rB_6_2 * rMPC_U_0_2) + (rB_6_3 * rMPC_U_0_3) + (rB_6_4 * rMPC_U_0_4));
rMPC_E_1_6 := rMPC_X_1_6 - rMPC_Ref_6;
rMPC_X_1_7 := ((rA_7_1 * rX_Hat_1) + (rA_7_2 * rX_Hat_2) + (rA_7_3 * rX_Hat_3) + (rA_7_4 * rX_Hat_4) + (rA_7_5 * rX_Hat_5) + (rA_7_6 * rX_Hat_6) + (rA_7_7 * rX_Hat_7) + (rA_7_8 * rX_Hat_8)) + ((rB_7_1 * rMPC_U_0_1) + (rB_7_2 * rMPC_U_0_2) + (rB_7_3 * rMPC_U_0_3) + (rB_7_4 * rMPC_U_0_4));
rMPC_E_1_7 := rMPC_X_1_7 - rMPC_Ref_7;
rMPC_X_1_8 := ((rA_8_1 * rX_Hat_1) + (rA_8_2 * rX_Hat_2) + (rA_8_3 * rX_Hat_3) + (rA_8_4 * rX_Hat_4) + (rA_8_5 * rX_Hat_5) + (rA_8_6 * rX_Hat_6) + (rA_8_7 * rX_Hat_7) + (rA_8_8 * rX_Hat_8)) + ((rB_8_1 * rMPC_U_0_1) + (rB_8_2 * rMPC_U_0_2) + (rB_8_3 * rMPC_U_0_3) + (rB_8_4 * rMPC_U_0_4));
rMPC_E_1_8 := rMPC_X_1_8 - rMPC_Ref_8;
rMPC_X_2_1 := ((rA_1_1 * rMPC_X_1_1) + (rA_1_2 * rMPC_X_1_2) + (rA_1_3 * rMPC_X_1_3) + (rA_1_4 * rMPC_X_1_4) + (rA_1_5 * rMPC_X_1_5) + (rA_1_6 * rMPC_X_1_6) + (rA_1_7 * rMPC_X_1_7) + (rA_1_8 * rMPC_X_1_8)) + ((rB_1_1 * rMPC_U_1_1) + (rB_1_2 * rMPC_U_1_2) + (rB_1_3 * rMPC_U_1_3) + (rB_1_4 * rMPC_U_1_4));
rMPC_E_2_1 := rMPC_X_2_1 - rMPC_Ref_1;
rMPC_X_2_2 := ((rA_2_1 * rMPC_X_1_1) + (rA_2_2 * rMPC_X_1_2) + (rA_2_3 * rMPC_X_1_3) + (rA_2_4 * rMPC_X_1_4) + (rA_2_5 * rMPC_X_1_5) + (rA_2_6 * rMPC_X_1_6) + (rA_2_7 * rMPC_X_1_7) + (rA_2_8 * rMPC_X_1_8)) + ((rB_2_1 * rMPC_U_1_1) + (rB_2_2 * rMPC_U_1_2) + (rB_2_3 * rMPC_U_1_3) + (rB_2_4 * rMPC_U_1_4));
rMPC_E_2_2 := rMPC_X_2_2 - rMPC_Ref_2;
rMPC_X_2_3 := ((rA_3_1 * rMPC_X_1_1) + (rA_3_2 * rMPC_X_1_2) + (rA_3_3 * rMPC_X_1_3) + (rA_3_4 * rMPC_X_1_4) + (rA_3_5 * rMPC_X_1_5) + (rA_3_6 * rMPC_X_1_6) + (rA_3_7 * rMPC_X_1_7) + (rA_3_8 * rMPC_X_1_8)) + ((rB_3_1 * rMPC_U_1_1) + (rB_3_2 * rMPC_U_1_2) + (rB_3_3 * rMPC_U_1_3) + (rB_3_4 * rMPC_U_1_4));
rMPC_E_2_3 := rMPC_X_2_3 - rMPC_Ref_3;
rMPC_X_2_4 := ((rA_4_1 * rMPC_X_1_1) + (rA_4_2 * rMPC_X_1_2) + (rA_4_3 * rMPC_X_1_3) + (rA_4_4 * rMPC_X_1_4) + (rA_4_5 * rMPC_X_1_5) + (rA_4_6 * rMPC_X_1_6) + (rA_4_7 * rMPC_X_1_7) + (rA_4_8 * rMPC_X_1_8)) + ((rB_4_1 * rMPC_U_1_1) + (rB_4_2 * rMPC_U_1_2) + (rB_4_3 * rMPC_U_1_3) + (rB_4_4 * rMPC_U_1_4));
rMPC_E_2_4 := rMPC_X_2_4 - rMPC_Ref_4;
rMPC_X_2_5 := ((rA_5_1 * rMPC_X_1_1) + (rA_5_2 * rMPC_X_1_2) + (rA_5_3 * rMPC_X_1_3) + (rA_5_4 * rMPC_X_1_4) + (rA_5_5 * rMPC_X_1_5) + (rA_5_6 * rMPC_X_1_6) + (rA_5_7 * rMPC_X_1_7) + (rA_5_8 * rMPC_X_1_8)) + ((rB_5_1 * rMPC_U_1_1) + (rB_5_2 * rMPC_U_1_2) + (rB_5_3 * rMPC_U_1_3) + (rB_5_4 * rMPC_U_1_4));
rMPC_E_2_5 := rMPC_X_2_5 - rMPC_Ref_5;
rMPC_X_2_6 := ((rA_6_1 * rMPC_X_1_1) + (rA_6_2 * rMPC_X_1_2) + (rA_6_3 * rMPC_X_1_3) + (rA_6_4 * rMPC_X_1_4) + (rA_6_5 * rMPC_X_1_5) + (rA_6_6 * rMPC_X_1_6) + (rA_6_7 * rMPC_X_1_7) + (rA_6_8 * rMPC_X_1_8)) + ((rB_6_1 * rMPC_U_1_1) + (rB_6_2 * rMPC_U_1_2) + (rB_6_3 * rMPC_U_1_3) + (rB_6_4 * rMPC_U_1_4));
rMPC_E_2_6 := rMPC_X_2_6 - rMPC_Ref_6;
rMPC_X_2_7 := ((rA_7_1 * rMPC_X_1_1) + (rA_7_2 * rMPC_X_1_2) + (rA_7_3 * rMPC_X_1_3) + (rA_7_4 * rMPC_X_1_4) + (rA_7_5 * rMPC_X_1_5) + (rA_7_6 * rMPC_X_1_6) + (rA_7_7 * rMPC_X_1_7) + (rA_7_8 * rMPC_X_1_8)) + ((rB_7_1 * rMPC_U_1_1) + (rB_7_2 * rMPC_U_1_2) + (rB_7_3 * rMPC_U_1_3) + (rB_7_4 * rMPC_U_1_4));
rMPC_E_2_7 := rMPC_X_2_7 - rMPC_Ref_7;
rMPC_X_2_8 := ((rA_8_1 * rMPC_X_1_1) + (rA_8_2 * rMPC_X_1_2) + (rA_8_3 * rMPC_X_1_3) + (rA_8_4 * rMPC_X_1_4) + (rA_8_5 * rMPC_X_1_5) + (rA_8_6 * rMPC_X_1_6) + (rA_8_7 * rMPC_X_1_7) + (rA_8_8 * rMPC_X_1_8)) + ((rB_8_1 * rMPC_U_1_1) + (rB_8_2 * rMPC_U_1_2) + (rB_8_3 * rMPC_U_1_3) + (rB_8_4 * rMPC_U_1_4));
rMPC_E_2_8 := rMPC_X_2_8 - rMPC_Ref_8;
rMPC_X_3_1 := ((rA_1_1 * rMPC_X_2_1) + (rA_1_2 * rMPC_X_2_2) + (rA_1_3 * rMPC_X_2_3) + (rA_1_4 * rMPC_X_2_4) + (rA_1_5 * rMPC_X_2_5) + (rA_1_6 * rMPC_X_2_6) + (rA_1_7 * rMPC_X_2_7) + (rA_1_8 * rMPC_X_2_8)) + ((rB_1_1 * rMPC_U_2_1) + (rB_1_2 * rMPC_U_2_2) + (rB_1_3 * rMPC_U_2_3) + (rB_1_4 * rMPC_U_2_4));
rMPC_E_3_1 := rMPC_X_3_1 - rMPC_Ref_1;
rMPC_X_3_2 := ((rA_2_1 * rMPC_X_2_1) + (rA_2_2 * rMPC_X_2_2) + (rA_2_3 * rMPC_X_2_3) + (rA_2_4 * rMPC_X_2_4) + (rA_2_5 * rMPC_X_2_5) + (rA_2_6 * rMPC_X_2_6) + (rA_2_7 * rMPC_X_2_7) + (rA_2_8 * rMPC_X_2_8)) + ((rB_2_1 * rMPC_U_2_1) + (rB_2_2 * rMPC_U_2_2) + (rB_2_3 * rMPC_U_2_3) + (rB_2_4 * rMPC_U_2_4));
rMPC_E_3_2 := rMPC_X_3_2 - rMPC_Ref_2;
rMPC_X_3_3 := ((rA_3_1 * rMPC_X_2_1) + (rA_3_2 * rMPC_X_2_2) + (rA_3_3 * rMPC_X_2_3) + (rA_3_4 * rMPC_X_2_4) + (rA_3_5 * rMPC_X_2_5) + (rA_3_6 * rMPC_X_2_6) + (rA_3_7 * rMPC_X_2_7) + (rA_3_8 * rMPC_X_2_8)) + ((rB_3_1 * rMPC_U_2_1) + (rB_3_2 * rMPC_U_2_2) + (rB_3_3 * rMPC_U_2_3) + (rB_3_4 * rMPC_U_2_4));
rMPC_E_3_3 := rMPC_X_3_3 - rMPC_Ref_3;
rMPC_X_3_4 := ((rA_4_1 * rMPC_X_2_1) + (rA_4_2 * rMPC_X_2_2) + (rA_4_3 * rMPC_X_2_3) + (rA_4_4 * rMPC_X_2_4) + (rA_4_5 * rMPC_X_2_5) + (rA_4_6 * rMPC_X_2_6) + (rA_4_7 * rMPC_X_2_7) + (rA_4_8 * rMPC_X_2_8)) + ((rB_4_1 * rMPC_U_2_1) + (rB_4_2 * rMPC_U_2_2) + (rB_4_3 * rMPC_U_2_3) + (rB_4_4 * rMPC_U_2_4));
rMPC_E_3_4 := rMPC_X_3_4 - rMPC_Ref_4;
rMPC_X_3_5 := ((rA_5_1 * rMPC_X_2_1) + (rA_5_2 * rMPC_X_2_2) + (rA_5_3 * rMPC_X_2_3) + (rA_5_4 * rMPC_X_2_4) + (rA_5_5 * rMPC_X_2_5) + (rA_5_6 * rMPC_X_2_6) + (rA_5_7 * rMPC_X_2_7) + (rA_5_8 * rMPC_X_2_8)) + ((rB_5_1 * rMPC_U_2_1) + (rB_5_2 * rMPC_U_2_2) + (rB_5_3 * rMPC_U_2_3) + (rB_5_4 * rMPC_U_2_4));
rMPC_E_3_5 := rMPC_X_3_5 - rMPC_Ref_5;
rMPC_X_3_6 := ((rA_6_1 * rMPC_X_2_1) + (rA_6_2 * rMPC_X_2_2) + (rA_6_3 * rMPC_X_2_3) + (rA_6_4 * rMPC_X_2_4) + (rA_6_5 * rMPC_X_2_5) + (rA_6_6 * rMPC_X_2_6) + (rA_6_7 * rMPC_X_2_7) + (rA_6_8 * rMPC_X_2_8)) + ((rB_6_1 * rMPC_U_2_1) + (rB_6_2 * rMPC_U_2_2) + (rB_6_3 * rMPC_U_2_3) + (rB_6_4 * rMPC_U_2_4));
rMPC_E_3_6 := rMPC_X_3_6 - rMPC_Ref_6;
rMPC_X_3_7 := ((rA_7_1 * rMPC_X_2_1) + (rA_7_2 * rMPC_X_2_2) + (rA_7_3 * rMPC_X_2_3) + (rA_7_4 * rMPC_X_2_4) + (rA_7_5 * rMPC_X_2_5) + (rA_7_6 * rMPC_X_2_6) + (rA_7_7 * rMPC_X_2_7) + (rA_7_8 * rMPC_X_2_8)) + ((rB_7_1 * rMPC_U_2_1) + (rB_7_2 * rMPC_U_2_2) + (rB_7_3 * rMPC_U_2_3) + (rB_7_4 * rMPC_U_2_4));
rMPC_E_3_7 := rMPC_X_3_7 - rMPC_Ref_7;
rMPC_X_3_8 := ((rA_8_1 * rMPC_X_2_1) + (rA_8_2 * rMPC_X_2_2) + (rA_8_3 * rMPC_X_2_3) + (rA_8_4 * rMPC_X_2_4) + (rA_8_5 * rMPC_X_2_5) + (rA_8_6 * rMPC_X_2_6) + (rA_8_7 * rMPC_X_2_7) + (rA_8_8 * rMPC_X_2_8)) + ((rB_8_1 * rMPC_U_2_1) + (rB_8_2 * rMPC_U_2_2) + (rB_8_3 * rMPC_U_2_3) + (rB_8_4 * rMPC_U_2_4));
rMPC_E_3_8 := rMPC_X_3_8 - rMPC_Ref_8;
rMPC_X_4_1 := ((rA_1_1 * rMPC_X_3_1) + (rA_1_2 * rMPC_X_3_2) + (rA_1_3 * rMPC_X_3_3) + (rA_1_4 * rMPC_X_3_4) + (rA_1_5 * rMPC_X_3_5) + (rA_1_6 * rMPC_X_3_6) + (rA_1_7 * rMPC_X_3_7) + (rA_1_8 * rMPC_X_3_8)) + ((rB_1_1 * rMPC_U_3_1) + (rB_1_2 * rMPC_U_3_2) + (rB_1_3 * rMPC_U_3_3) + (rB_1_4 * rMPC_U_3_4));
rMPC_E_4_1 := rMPC_X_4_1 - rMPC_Ref_1;
rMPC_X_4_2 := ((rA_2_1 * rMPC_X_3_1) + (rA_2_2 * rMPC_X_3_2) + (rA_2_3 * rMPC_X_3_3) + (rA_2_4 * rMPC_X_3_4) + (rA_2_5 * rMPC_X_3_5) + (rA_2_6 * rMPC_X_3_6) + (rA_2_7 * rMPC_X_3_7) + (rA_2_8 * rMPC_X_3_8)) + ((rB_2_1 * rMPC_U_3_1) + (rB_2_2 * rMPC_U_3_2) + (rB_2_3 * rMPC_U_3_3) + (rB_2_4 * rMPC_U_3_4));
rMPC_E_4_2 := rMPC_X_4_2 - rMPC_Ref_2;
rMPC_X_4_3 := ((rA_3_1 * rMPC_X_3_1) + (rA_3_2 * rMPC_X_3_2) + (rA_3_3 * rMPC_X_3_3) + (rA_3_4 * rMPC_X_3_4) + (rA_3_5 * rMPC_X_3_5) + (rA_3_6 * rMPC_X_3_6) + (rA_3_7 * rMPC_X_3_7) + (rA_3_8 * rMPC_X_3_8)) + ((rB_3_1 * rMPC_U_3_1) + (rB_3_2 * rMPC_U_3_2) + (rB_3_3 * rMPC_U_3_3) + (rB_3_4 * rMPC_U_3_4));
rMPC_E_4_3 := rMPC_X_4_3 - rMPC_Ref_3;
rMPC_X_4_4 := ((rA_4_1 * rMPC_X_3_1) + (rA_4_2 * rMPC_X_3_2) + (rA_4_3 * rMPC_X_3_3) + (rA_4_4 * rMPC_X_3_4) + (rA_4_5 * rMPC_X_3_5) + (rA_4_6 * rMPC_X_3_6) + (rA_4_7 * rMPC_X_3_7) + (rA_4_8 * rMPC_X_3_8)) + ((rB_4_1 * rMPC_U_3_1) + (rB_4_2 * rMPC_U_3_2) + (rB_4_3 * rMPC_U_3_3) + (rB_4_4 * rMPC_U_3_4));
rMPC_E_4_4 := rMPC_X_4_4 - rMPC_Ref_4;
rMPC_X_4_5 := ((rA_5_1 * rMPC_X_3_1) + (rA_5_2 * rMPC_X_3_2) + (rA_5_3 * rMPC_X_3_3) + (rA_5_4 * rMPC_X_3_4) + (rA_5_5 * rMPC_X_3_5) + (rA_5_6 * rMPC_X_3_6) + (rA_5_7 * rMPC_X_3_7) + (rA_5_8 * rMPC_X_3_8)) + ((rB_5_1 * rMPC_U_3_1) + (rB_5_2 * rMPC_U_3_2) + (rB_5_3 * rMPC_U_3_3) + (rB_5_4 * rMPC_U_3_4));
rMPC_E_4_5 := rMPC_X_4_5 - rMPC_Ref_5;
rMPC_X_4_6 := ((rA_6_1 * rMPC_X_3_1) + (rA_6_2 * rMPC_X_3_2) + (rA_6_3 * rMPC_X_3_3) + (rA_6_4 * rMPC_X_3_4) + (rA_6_5 * rMPC_X_3_5) + (rA_6_6 * rMPC_X_3_6) + (rA_6_7 * rMPC_X_3_7) + (rA_6_8 * rMPC_X_3_8)) + ((rB_6_1 * rMPC_U_3_1) + (rB_6_2 * rMPC_U_3_2) + (rB_6_3 * rMPC_U_3_3) + (rB_6_4 * rMPC_U_3_4));
rMPC_E_4_6 := rMPC_X_4_6 - rMPC_Ref_6;
rMPC_X_4_7 := ((rA_7_1 * rMPC_X_3_1) + (rA_7_2 * rMPC_X_3_2) + (rA_7_3 * rMPC_X_3_3) + (rA_7_4 * rMPC_X_3_4) + (rA_7_5 * rMPC_X_3_5) + (rA_7_6 * rMPC_X_3_6) + (rA_7_7 * rMPC_X_3_7) + (rA_7_8 * rMPC_X_3_8)) + ((rB_7_1 * rMPC_U_3_1) + (rB_7_2 * rMPC_U_3_2) + (rB_7_3 * rMPC_U_3_3) + (rB_7_4 * rMPC_U_3_4));
rMPC_E_4_7 := rMPC_X_4_7 - rMPC_Ref_7;
rMPC_X_4_8 := ((rA_8_1 * rMPC_X_3_1) + (rA_8_2 * rMPC_X_3_2) + (rA_8_3 * rMPC_X_3_3) + (rA_8_4 * rMPC_X_3_4) + (rA_8_5 * rMPC_X_3_5) + (rA_8_6 * rMPC_X_3_6) + (rA_8_7 * rMPC_X_3_7) + (rA_8_8 * rMPC_X_3_8)) + ((rB_8_1 * rMPC_U_3_1) + (rB_8_2 * rMPC_U_3_2) + (rB_8_3 * rMPC_U_3_3) + (rB_8_4 * rMPC_U_3_4));
rMPC_E_4_8 := rMPC_X_4_8 - rMPC_Ref_8;
rMPC_X_5_1 := ((rA_1_1 * rMPC_X_4_1) + (rA_1_2 * rMPC_X_4_2) + (rA_1_3 * rMPC_X_4_3) + (rA_1_4 * rMPC_X_4_4) + (rA_1_5 * rMPC_X_4_5) + (rA_1_6 * rMPC_X_4_6) + (rA_1_7 * rMPC_X_4_7) + (rA_1_8 * rMPC_X_4_8)) + ((rB_1_1 * rMPC_U_4_1) + (rB_1_2 * rMPC_U_4_2) + (rB_1_3 * rMPC_U_4_3) + (rB_1_4 * rMPC_U_4_4));
rMPC_E_5_1 := rMPC_X_5_1 - rMPC_Ref_1;
rMPC_X_5_2 := ((rA_2_1 * rMPC_X_4_1) + (rA_2_2 * rMPC_X_4_2) + (rA_2_3 * rMPC_X_4_3) + (rA_2_4 * rMPC_X_4_4) + (rA_2_5 * rMPC_X_4_5) + (rA_2_6 * rMPC_X_4_6) + (rA_2_7 * rMPC_X_4_7) + (rA_2_8 * rMPC_X_4_8)) + ((rB_2_1 * rMPC_U_4_1) + (rB_2_2 * rMPC_U_4_2) + (rB_2_3 * rMPC_U_4_3) + (rB_2_4 * rMPC_U_4_4));
rMPC_E_5_2 := rMPC_X_5_2 - rMPC_Ref_2;
rMPC_X_5_3 := ((rA_3_1 * rMPC_X_4_1) + (rA_3_2 * rMPC_X_4_2) + (rA_3_3 * rMPC_X_4_3) + (rA_3_4 * rMPC_X_4_4) + (rA_3_5 * rMPC_X_4_5) + (rA_3_6 * rMPC_X_4_6) + (rA_3_7 * rMPC_X_4_7) + (rA_3_8 * rMPC_X_4_8)) + ((rB_3_1 * rMPC_U_4_1) + (rB_3_2 * rMPC_U_4_2) + (rB_3_3 * rMPC_U_4_3) + (rB_3_4 * rMPC_U_4_4));
rMPC_E_5_3 := rMPC_X_5_3 - rMPC_Ref_3;
rMPC_X_5_4 := ((rA_4_1 * rMPC_X_4_1) + (rA_4_2 * rMPC_X_4_2) + (rA_4_3 * rMPC_X_4_3) + (rA_4_4 * rMPC_X_4_4) + (rA_4_5 * rMPC_X_4_5) + (rA_4_6 * rMPC_X_4_6) + (rA_4_7 * rMPC_X_4_7) + (rA_4_8 * rMPC_X_4_8)) + ((rB_4_1 * rMPC_U_4_1) + (rB_4_2 * rMPC_U_4_2) + (rB_4_3 * rMPC_U_4_3) + (rB_4_4 * rMPC_U_4_4));
rMPC_E_5_4 := rMPC_X_5_4 - rMPC_Ref_4;
rMPC_X_5_5 := ((rA_5_1 * rMPC_X_4_1) + (rA_5_2 * rMPC_X_4_2) + (rA_5_3 * rMPC_X_4_3) + (rA_5_4 * rMPC_X_4_4) + (rA_5_5 * rMPC_X_4_5) + (rA_5_6 * rMPC_X_4_6) + (rA_5_7 * rMPC_X_4_7) + (rA_5_8 * rMPC_X_4_8)) + ((rB_5_1 * rMPC_U_4_1) + (rB_5_2 * rMPC_U_4_2) + (rB_5_3 * rMPC_U_4_3) + (rB_5_4 * rMPC_U_4_4));
rMPC_E_5_5 := rMPC_X_5_5 - rMPC_Ref_5;
rMPC_X_5_6 := ((rA_6_1 * rMPC_X_4_1) + (rA_6_2 * rMPC_X_4_2) + (rA_6_3 * rMPC_X_4_3) + (rA_6_4 * rMPC_X_4_4) + (rA_6_5 * rMPC_X_4_5) + (rA_6_6 * rMPC_X_4_6) + (rA_6_7 * rMPC_X_4_7) + (rA_6_8 * rMPC_X_4_8)) + ((rB_6_1 * rMPC_U_4_1) + (rB_6_2 * rMPC_U_4_2) + (rB_6_3 * rMPC_U_4_3) + (rB_6_4 * rMPC_U_4_4));
rMPC_E_5_6 := rMPC_X_5_6 - rMPC_Ref_6;
rMPC_X_5_7 := ((rA_7_1 * rMPC_X_4_1) + (rA_7_2 * rMPC_X_4_2) + (rA_7_3 * rMPC_X_4_3) + (rA_7_4 * rMPC_X_4_4) + (rA_7_5 * rMPC_X_4_5) + (rA_7_6 * rMPC_X_4_6) + (rA_7_7 * rMPC_X_4_7) + (rA_7_8 * rMPC_X_4_8)) + ((rB_7_1 * rMPC_U_4_1) + (rB_7_2 * rMPC_U_4_2) + (rB_7_3 * rMPC_U_4_3) + (rB_7_4 * rMPC_U_4_4));
rMPC_E_5_7 := rMPC_X_5_7 - rMPC_Ref_7;
rMPC_X_5_8 := ((rA_8_1 * rMPC_X_4_1) + (rA_8_2 * rMPC_X_4_2) + (rA_8_3 * rMPC_X_4_3) + (rA_8_4 * rMPC_X_4_4) + (rA_8_5 * rMPC_X_4_5) + (rA_8_6 * rMPC_X_4_6) + (rA_8_7 * rMPC_X_4_7) + (rA_8_8 * rMPC_X_4_8)) + ((rB_8_1 * rMPC_U_4_1) + (rB_8_2 * rMPC_U_4_2) + (rB_8_3 * rMPC_U_4_3) + (rB_8_4 * rMPC_U_4_4));
rMPC_E_5_8 := rMPC_X_5_8 - rMPC_Ref_8;
rMPC_X_6_1 := ((rA_1_1 * rMPC_X_5_1) + (rA_1_2 * rMPC_X_5_2) + (rA_1_3 * rMPC_X_5_3) + (rA_1_4 * rMPC_X_5_4) + (rA_1_5 * rMPC_X_5_5) + (rA_1_6 * rMPC_X_5_6) + (rA_1_7 * rMPC_X_5_7) + (rA_1_8 * rMPC_X_5_8)) + ((rB_1_1 * rMPC_U_5_1) + (rB_1_2 * rMPC_U_5_2) + (rB_1_3 * rMPC_U_5_3) + (rB_1_4 * rMPC_U_5_4));
rMPC_E_6_1 := rMPC_X_6_1 - rMPC_Ref_1;
rMPC_X_6_2 := ((rA_2_1 * rMPC_X_5_1) + (rA_2_2 * rMPC_X_5_2) + (rA_2_3 * rMPC_X_5_3) + (rA_2_4 * rMPC_X_5_4) + (rA_2_5 * rMPC_X_5_5) + (rA_2_6 * rMPC_X_5_6) + (rA_2_7 * rMPC_X_5_7) + (rA_2_8 * rMPC_X_5_8)) + ((rB_2_1 * rMPC_U_5_1) + (rB_2_2 * rMPC_U_5_2) + (rB_2_3 * rMPC_U_5_3) + (rB_2_4 * rMPC_U_5_4));
rMPC_E_6_2 := rMPC_X_6_2 - rMPC_Ref_2;
rMPC_X_6_3 := ((rA_3_1 * rMPC_X_5_1) + (rA_3_2 * rMPC_X_5_2) + (rA_3_3 * rMPC_X_5_3) + (rA_3_4 * rMPC_X_5_4) + (rA_3_5 * rMPC_X_5_5) + (rA_3_6 * rMPC_X_5_6) + (rA_3_7 * rMPC_X_5_7) + (rA_3_8 * rMPC_X_5_8)) + ((rB_3_1 * rMPC_U_5_1) + (rB_3_2 * rMPC_U_5_2) + (rB_3_3 * rMPC_U_5_3) + (rB_3_4 * rMPC_U_5_4));
rMPC_E_6_3 := rMPC_X_6_3 - rMPC_Ref_3;
rMPC_X_6_4 := ((rA_4_1 * rMPC_X_5_1) + (rA_4_2 * rMPC_X_5_2) + (rA_4_3 * rMPC_X_5_3) + (rA_4_4 * rMPC_X_5_4) + (rA_4_5 * rMPC_X_5_5) + (rA_4_6 * rMPC_X_5_6) + (rA_4_7 * rMPC_X_5_7) + (rA_4_8 * rMPC_X_5_8)) + ((rB_4_1 * rMPC_U_5_1) + (rB_4_2 * rMPC_U_5_2) + (rB_4_3 * rMPC_U_5_3) + (rB_4_4 * rMPC_U_5_4));
rMPC_E_6_4 := rMPC_X_6_4 - rMPC_Ref_4;
rMPC_X_6_5 := ((rA_5_1 * rMPC_X_5_1) + (rA_5_2 * rMPC_X_5_2) + (rA_5_3 * rMPC_X_5_3) + (rA_5_4 * rMPC_X_5_4) + (rA_5_5 * rMPC_X_5_5) + (rA_5_6 * rMPC_X_5_6) + (rA_5_7 * rMPC_X_5_7) + (rA_5_8 * rMPC_X_5_8)) + ((rB_5_1 * rMPC_U_5_1) + (rB_5_2 * rMPC_U_5_2) + (rB_5_3 * rMPC_U_5_3) + (rB_5_4 * rMPC_U_5_4));
rMPC_E_6_5 := rMPC_X_6_5 - rMPC_Ref_5;
rMPC_X_6_6 := ((rA_6_1 * rMPC_X_5_1) + (rA_6_2 * rMPC_X_5_2) + (rA_6_3 * rMPC_X_5_3) + (rA_6_4 * rMPC_X_5_4) + (rA_6_5 * rMPC_X_5_5) + (rA_6_6 * rMPC_X_5_6) + (rA_6_7 * rMPC_X_5_7) + (rA_6_8 * rMPC_X_5_8)) + ((rB_6_1 * rMPC_U_5_1) + (rB_6_2 * rMPC_U_5_2) + (rB_6_3 * rMPC_U_5_3) + (rB_6_4 * rMPC_U_5_4));
rMPC_E_6_6 := rMPC_X_6_6 - rMPC_Ref_6;
rMPC_X_6_7 := ((rA_7_1 * rMPC_X_5_1) + (rA_7_2 * rMPC_X_5_2) + (rA_7_3 * rMPC_X_5_3) + (rA_7_4 * rMPC_X_5_4) + (rA_7_5 * rMPC_X_5_5) + (rA_7_6 * rMPC_X_5_6) + (rA_7_7 * rMPC_X_5_7) + (rA_7_8 * rMPC_X_5_8)) + ((rB_7_1 * rMPC_U_5_1) + (rB_7_2 * rMPC_U_5_2) + (rB_7_3 * rMPC_U_5_3) + (rB_7_4 * rMPC_U_5_4));
rMPC_E_6_7 := rMPC_X_6_7 - rMPC_Ref_7;
rMPC_X_6_8 := ((rA_8_1 * rMPC_X_5_1) + (rA_8_2 * rMPC_X_5_2) + (rA_8_3 * rMPC_X_5_3) + (rA_8_4 * rMPC_X_5_4) + (rA_8_5 * rMPC_X_5_5) + (rA_8_6 * rMPC_X_5_6) + (rA_8_7 * rMPC_X_5_7) + (rA_8_8 * rMPC_X_5_8)) + ((rB_8_1 * rMPC_U_5_1) + (rB_8_2 * rMPC_U_5_2) + (rB_8_3 * rMPC_U_5_3) + (rB_8_4 * rMPC_U_5_4));
rMPC_E_6_8 := rMPC_X_6_8 - rMPC_Ref_8;
rMPC_X_7_1 := ((rA_1_1 * rMPC_X_6_1) + (rA_1_2 * rMPC_X_6_2) + (rA_1_3 * rMPC_X_6_3) + (rA_1_4 * rMPC_X_6_4) + (rA_1_5 * rMPC_X_6_5) + (rA_1_6 * rMPC_X_6_6) + (rA_1_7 * rMPC_X_6_7) + (rA_1_8 * rMPC_X_6_8)) + ((rB_1_1 * rMPC_U_6_1) + (rB_1_2 * rMPC_U_6_2) + (rB_1_3 * rMPC_U_6_3) + (rB_1_4 * rMPC_U_6_4));
rMPC_E_7_1 := rMPC_X_7_1 - rMPC_Ref_1;
rMPC_X_7_2 := ((rA_2_1 * rMPC_X_6_1) + (rA_2_2 * rMPC_X_6_2) + (rA_2_3 * rMPC_X_6_3) + (rA_2_4 * rMPC_X_6_4) + (rA_2_5 * rMPC_X_6_5) + (rA_2_6 * rMPC_X_6_6) + (rA_2_7 * rMPC_X_6_7) + (rA_2_8 * rMPC_X_6_8)) + ((rB_2_1 * rMPC_U_6_1) + (rB_2_2 * rMPC_U_6_2) + (rB_2_3 * rMPC_U_6_3) + (rB_2_4 * rMPC_U_6_4));
rMPC_E_7_2 := rMPC_X_7_2 - rMPC_Ref_2;
rMPC_X_7_3 := ((rA_3_1 * rMPC_X_6_1) + (rA_3_2 * rMPC_X_6_2) + (rA_3_3 * rMPC_X_6_3) + (rA_3_4 * rMPC_X_6_4) + (rA_3_5 * rMPC_X_6_5) + (rA_3_6 * rMPC_X_6_6) + (rA_3_7 * rMPC_X_6_7) + (rA_3_8 * rMPC_X_6_8)) + ((rB_3_1 * rMPC_U_6_1) + (rB_3_2 * rMPC_U_6_2) + (rB_3_3 * rMPC_U_6_3) + (rB_3_4 * rMPC_U_6_4));
rMPC_E_7_3 := rMPC_X_7_3 - rMPC_Ref_3;
rMPC_X_7_4 := ((rA_4_1 * rMPC_X_6_1) + (rA_4_2 * rMPC_X_6_2) + (rA_4_3 * rMPC_X_6_3) + (rA_4_4 * rMPC_X_6_4) + (rA_4_5 * rMPC_X_6_5) + (rA_4_6 * rMPC_X_6_6) + (rA_4_7 * rMPC_X_6_7) + (rA_4_8 * rMPC_X_6_8)) + ((rB_4_1 * rMPC_U_6_1) + (rB_4_2 * rMPC_U_6_2) + (rB_4_3 * rMPC_U_6_3) + (rB_4_4 * rMPC_U_6_4));
rMPC_E_7_4 := rMPC_X_7_4 - rMPC_Ref_4;
rMPC_X_7_5 := ((rA_5_1 * rMPC_X_6_1) + (rA_5_2 * rMPC_X_6_2) + (rA_5_3 * rMPC_X_6_3) + (rA_5_4 * rMPC_X_6_4) + (rA_5_5 * rMPC_X_6_5) + (rA_5_6 * rMPC_X_6_6) + (rA_5_7 * rMPC_X_6_7) + (rA_5_8 * rMPC_X_6_8)) + ((rB_5_1 * rMPC_U_6_1) + (rB_5_2 * rMPC_U_6_2) + (rB_5_3 * rMPC_U_6_3) + (rB_5_4 * rMPC_U_6_4));
rMPC_E_7_5 := rMPC_X_7_5 - rMPC_Ref_5;
rMPC_X_7_6 := ((rA_6_1 * rMPC_X_6_1) + (rA_6_2 * rMPC_X_6_2) + (rA_6_3 * rMPC_X_6_3) + (rA_6_4 * rMPC_X_6_4) + (rA_6_5 * rMPC_X_6_5) + (rA_6_6 * rMPC_X_6_6) + (rA_6_7 * rMPC_X_6_7) + (rA_6_8 * rMPC_X_6_8)) + ((rB_6_1 * rMPC_U_6_1) + (rB_6_2 * rMPC_U_6_2) + (rB_6_3 * rMPC_U_6_3) + (rB_6_4 * rMPC_U_6_4));
rMPC_E_7_6 := rMPC_X_7_6 - rMPC_Ref_6;
rMPC_X_7_7 := ((rA_7_1 * rMPC_X_6_1) + (rA_7_2 * rMPC_X_6_2) + (rA_7_3 * rMPC_X_6_3) + (rA_7_4 * rMPC_X_6_4) + (rA_7_5 * rMPC_X_6_5) + (rA_7_6 * rMPC_X_6_6) + (rA_7_7 * rMPC_X_6_7) + (rA_7_8 * rMPC_X_6_8)) + ((rB_7_1 * rMPC_U_6_1) + (rB_7_2 * rMPC_U_6_2) + (rB_7_3 * rMPC_U_6_3) + (rB_7_4 * rMPC_U_6_4));
rMPC_E_7_7 := rMPC_X_7_7 - rMPC_Ref_7;
rMPC_X_7_8 := ((rA_8_1 * rMPC_X_6_1) + (rA_8_2 * rMPC_X_6_2) + (rA_8_3 * rMPC_X_6_3) + (rA_8_4 * rMPC_X_6_4) + (rA_8_5 * rMPC_X_6_5) + (rA_8_6 * rMPC_X_6_6) + (rA_8_7 * rMPC_X_6_7) + (rA_8_8 * rMPC_X_6_8)) + ((rB_8_1 * rMPC_U_6_1) + (rB_8_2 * rMPC_U_6_2) + (rB_8_3 * rMPC_U_6_3) + (rB_8_4 * rMPC_U_6_4));
rMPC_E_7_8 := rMPC_X_7_8 - rMPC_Ref_8;
rMPC_X_8_1 := ((rA_1_1 * rMPC_X_7_1) + (rA_1_2 * rMPC_X_7_2) + (rA_1_3 * rMPC_X_7_3) + (rA_1_4 * rMPC_X_7_4) + (rA_1_5 * rMPC_X_7_5) + (rA_1_6 * rMPC_X_7_6) + (rA_1_7 * rMPC_X_7_7) + (rA_1_8 * rMPC_X_7_8)) + ((rB_1_1 * rMPC_U_7_1) + (rB_1_2 * rMPC_U_7_2) + (rB_1_3 * rMPC_U_7_3) + (rB_1_4 * rMPC_U_7_4));
rMPC_E_8_1 := rMPC_X_8_1 - rMPC_Ref_1;
rMPC_X_8_2 := ((rA_2_1 * rMPC_X_7_1) + (rA_2_2 * rMPC_X_7_2) + (rA_2_3 * rMPC_X_7_3) + (rA_2_4 * rMPC_X_7_4) + (rA_2_5 * rMPC_X_7_5) + (rA_2_6 * rMPC_X_7_6) + (rA_2_7 * rMPC_X_7_7) + (rA_2_8 * rMPC_X_7_8)) + ((rB_2_1 * rMPC_U_7_1) + (rB_2_2 * rMPC_U_7_2) + (rB_2_3 * rMPC_U_7_3) + (rB_2_4 * rMPC_U_7_4));
rMPC_E_8_2 := rMPC_X_8_2 - rMPC_Ref_2;
rMPC_X_8_3 := ((rA_3_1 * rMPC_X_7_1) + (rA_3_2 * rMPC_X_7_2) + (rA_3_3 * rMPC_X_7_3) + (rA_3_4 * rMPC_X_7_4) + (rA_3_5 * rMPC_X_7_5) + (rA_3_6 * rMPC_X_7_6) + (rA_3_7 * rMPC_X_7_7) + (rA_3_8 * rMPC_X_7_8)) + ((rB_3_1 * rMPC_U_7_1) + (rB_3_2 * rMPC_U_7_2) + (rB_3_3 * rMPC_U_7_3) + (rB_3_4 * rMPC_U_7_4));
rMPC_E_8_3 := rMPC_X_8_3 - rMPC_Ref_3;
rMPC_X_8_4 := ((rA_4_1 * rMPC_X_7_1) + (rA_4_2 * rMPC_X_7_2) + (rA_4_3 * rMPC_X_7_3) + (rA_4_4 * rMPC_X_7_4) + (rA_4_5 * rMPC_X_7_5) + (rA_4_6 * rMPC_X_7_6) + (rA_4_7 * rMPC_X_7_7) + (rA_4_8 * rMPC_X_7_8)) + ((rB_4_1 * rMPC_U_7_1) + (rB_4_2 * rMPC_U_7_2) + (rB_4_3 * rMPC_U_7_3) + (rB_4_4 * rMPC_U_7_4));
rMPC_E_8_4 := rMPC_X_8_4 - rMPC_Ref_4;
rMPC_X_8_5 := ((rA_5_1 * rMPC_X_7_1) + (rA_5_2 * rMPC_X_7_2) + (rA_5_3 * rMPC_X_7_3) + (rA_5_4 * rMPC_X_7_4) + (rA_5_5 * rMPC_X_7_5) + (rA_5_6 * rMPC_X_7_6) + (rA_5_7 * rMPC_X_7_7) + (rA_5_8 * rMPC_X_7_8)) + ((rB_5_1 * rMPC_U_7_1) + (rB_5_2 * rMPC_U_7_2) + (rB_5_3 * rMPC_U_7_3) + (rB_5_4 * rMPC_U_7_4));
rMPC_E_8_5 := rMPC_X_8_5 - rMPC_Ref_5;
rMPC_X_8_6 := ((rA_6_1 * rMPC_X_7_1) + (rA_6_2 * rMPC_X_7_2) + (rA_6_3 * rMPC_X_7_3) + (rA_6_4 * rMPC_X_7_4) + (rA_6_5 * rMPC_X_7_5) + (rA_6_6 * rMPC_X_7_6) + (rA_6_7 * rMPC_X_7_7) + (rA_6_8 * rMPC_X_7_8)) + ((rB_6_1 * rMPC_U_7_1) + (rB_6_2 * rMPC_U_7_2) + (rB_6_3 * rMPC_U_7_3) + (rB_6_4 * rMPC_U_7_4));
rMPC_E_8_6 := rMPC_X_8_6 - rMPC_Ref_6;
rMPC_X_8_7 := ((rA_7_1 * rMPC_X_7_1) + (rA_7_2 * rMPC_X_7_2) + (rA_7_3 * rMPC_X_7_3) + (rA_7_4 * rMPC_X_7_4) + (rA_7_5 * rMPC_X_7_5) + (rA_7_6 * rMPC_X_7_6) + (rA_7_7 * rMPC_X_7_7) + (rA_7_8 * rMPC_X_7_8)) + ((rB_7_1 * rMPC_U_7_1) + (rB_7_2 * rMPC_U_7_2) + (rB_7_3 * rMPC_U_7_3) + (rB_7_4 * rMPC_U_7_4));
rMPC_E_8_7 := rMPC_X_8_7 - rMPC_Ref_7;
rMPC_X_8_8 := ((rA_8_1 * rMPC_X_7_1) + (rA_8_2 * rMPC_X_7_2) + (rA_8_3 * rMPC_X_7_3) + (rA_8_4 * rMPC_X_7_4) + (rA_8_5 * rMPC_X_7_5) + (rA_8_6 * rMPC_X_7_6) + (rA_8_7 * rMPC_X_7_7) + (rA_8_8 * rMPC_X_7_8)) + ((rB_8_1 * rMPC_U_7_1) + (rB_8_2 * rMPC_U_7_2) + (rB_8_3 * rMPC_U_7_3) + (rB_8_4 * rMPC_U_7_4));
rMPC_E_8_8 := rMPC_X_8_8 - rMPC_Ref_8;

(* Step 3.8: Actuator Command Dispatch & Linear Direct-Drive Motion Feedforward *)
IF (iFSM_State = 6) AND (iFSM_ExecSubState >= 1) AND (iFSM_ExecSubState <= 6) THEN
    rCmd_UnwindMotorTorque_Nm := rMPC_U_0_1;
    rCmd_DancerActuatorPress_bar := rMPC_U_0_2;
    rCmd_EPC_LateralVelocity_mm_s := rMPC_U_0_3;
    rCmd_UltrasonicPower_pct := rMPC_U_0_4;
ELSE
    rCmd_UnwindMotorTorque_Nm := 0.0;
    rCmd_DancerActuatorPress_bar := 1.80; (* Safe baseline parking pressure [bar] *)
    rCmd_EPC_LateralVelocity_mm_s := 0.0;
    rCmd_UltrasonicPower_pct := 0.0;
END_IF;

(* Direct-Drive Linear Motor Kinematic Velocity Profiler (0.15s High-Speed Stacking Cycle) *)
IF (iFSM_State = 6) AND (iFSM_ExecSubState = 4) THEN
    (* High-Speed Placement Stroke: Peak Accel = 32 m/s^2, Peak Vel = 2200 mm/s *)
    IF rFSM_SubStateTimer_s < 0.075 THEN
        rCmd_AnodeLinearMotorVel_mm_s := 2200.0 * (rFSM_SubStateTimer_s / 0.075);
        rCmd_CathodeLinearMotorVel_mm_s := 2200.0 * (rFSM_SubStateTimer_s / 0.075);
        rCmd_StackTableVelocity_mm_s := 350.0 * (rFSM_SubStateTimer_s / 0.075);
    ELSE
        rCmd_AnodeLinearMotorVel_mm_s := 2200.0 * (1.0 - ((rFSM_SubStateTimer_s - 0.075) / 0.075));
        rCmd_CathodeLinearMotorVel_mm_s := 2200.0 * (1.0 - ((rFSM_SubStateTimer_s - 0.075) / 0.075));
        rCmd_StackTableVelocity_mm_s := 350.0 * (1.0 - ((rFSM_SubStateTimer_s - 0.075) / 0.075));
    END_IF;
ELSE
    rCmd_AnodeLinearMotorVel_mm_s := 0.0;
    rCmd_CathodeLinearMotorVel_mm_s := 0.0;
    rCmd_StackTableVelocity_mm_s := 0.0;
END_IF;

(* Update Prior Cycle Actuator Command Vector u_prev[1..4] *)
rU_Prev_1 := rCmd_UnwindMotorTorque_Nm;
rU_Prev_2 := rCmd_DancerActuatorPress_bar;
rU_Prev_3 := rCmd_EPC_LateralVelocity_mm_s;
rU_Prev_4 := rCmd_UltrasonicPower_pct;

(* ========================================================================================= *)
(* PHASE 4: 17-STAGE DETERMINISTIC OMAC PackML FINITE STATE MACHINE (ISA-TR88.00.02)         *)
(*          & 16-RECIPE BATTERY POUCH CELL OPERATIONAL PARAMETER MATRIX                      *)
(* ========================================================================================= *)

(* Step 4.1: Product Recipe Latching & Parameter Assignment [1..16] *)
IF (iFSM_State = 4) OR (iFSM_State = 16) OR bFirstScan THEN
    IF (iRecipeSelect >= 1) AND (iRecipeSelect <= 16) THEN
        iActiveRecipeIndex := iRecipeSelect;
    ELSE
        iActiveRecipeIndex := 1; (* Default Fallback: Recipe 1 *)
    END_IF;

    CASE iActiveRecipeIndex OF
        1: (* Recipe 01: Pouch Cell Configuration *)
            rTargetStackLayerCount := rRecipe_01_TargetLayers; (* [layers] *)
            rTargetSeparatorTension_N := rRecipe_01_TargetTension_N; (* [N] *)
            rTargetStackThickness_mm := rRecipe_01_NominalThickness_mm; (* [mm] *)
            rTargetClampForce_kN := rRecipe_01_PressForce_kN; (* [kN] *)
            rTargetTackEnergy_J := rRecipe_01_TackEnergy_J; (* [J] *)
            rTargetTackWeldTime_ms := rRecipe_01_TackWeldTime_ms; (* [ms] *)
        2: (* Recipe 02: Pouch Cell Configuration *)
            rTargetStackLayerCount := rRecipe_02_TargetLayers; (* [layers] *)
            rTargetSeparatorTension_N := rRecipe_02_TargetTension_N; (* [N] *)
            rTargetStackThickness_mm := rRecipe_02_NominalThickness_mm; (* [mm] *)
            rTargetClampForce_kN := rRecipe_02_PressForce_kN; (* [kN] *)
            rTargetTackEnergy_J := rRecipe_02_TackEnergy_J; (* [J] *)
            rTargetTackWeldTime_ms := rRecipe_02_TackWeldTime_ms; (* [ms] *)
        3: (* Recipe 03: Pouch Cell Configuration *)
            rTargetStackLayerCount := rRecipe_03_TargetLayers; (* [layers] *)
            rTargetSeparatorTension_N := rRecipe_03_TargetTension_N; (* [N] *)
            rTargetStackThickness_mm := rRecipe_03_NominalThickness_mm; (* [mm] *)
            rTargetClampForce_kN := rRecipe_03_PressForce_kN; (* [kN] *)
            rTargetTackEnergy_J := rRecipe_03_TackEnergy_J; (* [J] *)
            rTargetTackWeldTime_ms := rRecipe_03_TackWeldTime_ms; (* [ms] *)
        4: (* Recipe 04: Pouch Cell Configuration *)
            rTargetStackLayerCount := rRecipe_04_TargetLayers; (* [layers] *)
            rTargetSeparatorTension_N := rRecipe_04_TargetTension_N; (* [N] *)
            rTargetStackThickness_mm := rRecipe_04_NominalThickness_mm; (* [mm] *)
            rTargetClampForce_kN := rRecipe_04_PressForce_kN; (* [kN] *)
            rTargetTackEnergy_J := rRecipe_04_TackEnergy_J; (* [J] *)
            rTargetTackWeldTime_ms := rRecipe_04_TackWeldTime_ms; (* [ms] *)
        5: (* Recipe 05: Pouch Cell Configuration *)
            rTargetStackLayerCount := rRecipe_05_TargetLayers; (* [layers] *)
            rTargetSeparatorTension_N := rRecipe_05_TargetTension_N; (* [N] *)
            rTargetStackThickness_mm := rRecipe_05_NominalThickness_mm; (* [mm] *)
            rTargetClampForce_kN := rRecipe_05_PressForce_kN; (* [kN] *)
            rTargetTackEnergy_J := rRecipe_05_TackEnergy_J; (* [J] *)
            rTargetTackWeldTime_ms := rRecipe_05_TackWeldTime_ms; (* [ms] *)
        6: (* Recipe 06: Pouch Cell Configuration *)
            rTargetStackLayerCount := rRecipe_06_TargetLayers; (* [layers] *)
            rTargetSeparatorTension_N := rRecipe_06_TargetTension_N; (* [N] *)
            rTargetStackThickness_mm := rRecipe_06_NominalThickness_mm; (* [mm] *)
            rTargetClampForce_kN := rRecipe_06_PressForce_kN; (* [kN] *)
            rTargetTackEnergy_J := rRecipe_06_TackEnergy_J; (* [J] *)
            rTargetTackWeldTime_ms := rRecipe_06_TackWeldTime_ms; (* [ms] *)
        7: (* Recipe 07: Pouch Cell Configuration *)
            rTargetStackLayerCount := rRecipe_07_TargetLayers; (* [layers] *)
            rTargetSeparatorTension_N := rRecipe_07_TargetTension_N; (* [N] *)
            rTargetStackThickness_mm := rRecipe_07_NominalThickness_mm; (* [mm] *)
            rTargetClampForce_kN := rRecipe_07_PressForce_kN; (* [kN] *)
            rTargetTackEnergy_J := rRecipe_07_TackEnergy_J; (* [J] *)
            rTargetTackWeldTime_ms := rRecipe_07_TackWeldTime_ms; (* [ms] *)
        8: (* Recipe 08: Pouch Cell Configuration *)
            rTargetStackLayerCount := rRecipe_08_TargetLayers; (* [layers] *)
            rTargetSeparatorTension_N := rRecipe_08_TargetTension_N; (* [N] *)
            rTargetStackThickness_mm := rRecipe_08_NominalThickness_mm; (* [mm] *)
            rTargetClampForce_kN := rRecipe_08_PressForce_kN; (* [kN] *)
            rTargetTackEnergy_J := rRecipe_08_TackEnergy_J; (* [J] *)
            rTargetTackWeldTime_ms := rRecipe_08_TackWeldTime_ms; (* [ms] *)
        9: (* Recipe 09: Pouch Cell Configuration *)
            rTargetStackLayerCount := rRecipe_09_TargetLayers; (* [layers] *)
            rTargetSeparatorTension_N := rRecipe_09_TargetTension_N; (* [N] *)
            rTargetStackThickness_mm := rRecipe_09_NominalThickness_mm; (* [mm] *)
            rTargetClampForce_kN := rRecipe_09_PressForce_kN; (* [kN] *)
            rTargetTackEnergy_J := rRecipe_09_TackEnergy_J; (* [J] *)
            rTargetTackWeldTime_ms := rRecipe_09_TackWeldTime_ms; (* [ms] *)
        10: (* Recipe 10: Pouch Cell Configuration *)
            rTargetStackLayerCount := rRecipe_10_TargetLayers; (* [layers] *)
            rTargetSeparatorTension_N := rRecipe_10_TargetTension_N; (* [N] *)
            rTargetStackThickness_mm := rRecipe_10_NominalThickness_mm; (* [mm] *)
            rTargetClampForce_kN := rRecipe_10_PressForce_kN; (* [kN] *)
            rTargetTackEnergy_J := rRecipe_10_TackEnergy_J; (* [J] *)
            rTargetTackWeldTime_ms := rRecipe_10_TackWeldTime_ms; (* [ms] *)
        11: (* Recipe 11: Pouch Cell Configuration *)
            rTargetStackLayerCount := rRecipe_11_TargetLayers; (* [layers] *)
            rTargetSeparatorTension_N := rRecipe_11_TargetTension_N; (* [N] *)
            rTargetStackThickness_mm := rRecipe_11_NominalThickness_mm; (* [mm] *)
            rTargetClampForce_kN := rRecipe_11_PressForce_kN; (* [kN] *)
            rTargetTackEnergy_J := rRecipe_11_TackEnergy_J; (* [J] *)
            rTargetTackWeldTime_ms := rRecipe_11_TackWeldTime_ms; (* [ms] *)
        12: (* Recipe 12: Pouch Cell Configuration *)
            rTargetStackLayerCount := rRecipe_12_TargetLayers; (* [layers] *)
            rTargetSeparatorTension_N := rRecipe_12_TargetTension_N; (* [N] *)
            rTargetStackThickness_mm := rRecipe_12_NominalThickness_mm; (* [mm] *)
            rTargetClampForce_kN := rRecipe_12_PressForce_kN; (* [kN] *)
            rTargetTackEnergy_J := rRecipe_12_TackEnergy_J; (* [J] *)
            rTargetTackWeldTime_ms := rRecipe_12_TackWeldTime_ms; (* [ms] *)
        13: (* Recipe 13: Pouch Cell Configuration *)
            rTargetStackLayerCount := rRecipe_13_TargetLayers; (* [layers] *)
            rTargetSeparatorTension_N := rRecipe_13_TargetTension_N; (* [N] *)
            rTargetStackThickness_mm := rRecipe_13_NominalThickness_mm; (* [mm] *)
            rTargetClampForce_kN := rRecipe_13_PressForce_kN; (* [kN] *)
            rTargetTackEnergy_J := rRecipe_13_TackEnergy_J; (* [J] *)
            rTargetTackWeldTime_ms := rRecipe_13_TackWeldTime_ms; (* [ms] *)
        14: (* Recipe 14: Pouch Cell Configuration *)
            rTargetStackLayerCount := rRecipe_14_TargetLayers; (* [layers] *)
            rTargetSeparatorTension_N := rRecipe_14_TargetTension_N; (* [N] *)
            rTargetStackThickness_mm := rRecipe_14_NominalThickness_mm; (* [mm] *)
            rTargetClampForce_kN := rRecipe_14_PressForce_kN; (* [kN] *)
            rTargetTackEnergy_J := rRecipe_14_TackEnergy_J; (* [J] *)
            rTargetTackWeldTime_ms := rRecipe_14_TackWeldTime_ms; (* [ms] *)
        15: (* Recipe 15: Pouch Cell Configuration *)
            rTargetStackLayerCount := rRecipe_15_TargetLayers; (* [layers] *)
            rTargetSeparatorTension_N := rRecipe_15_TargetTension_N; (* [N] *)
            rTargetStackThickness_mm := rRecipe_15_NominalThickness_mm; (* [mm] *)
            rTargetClampForce_kN := rRecipe_15_PressForce_kN; (* [kN] *)
            rTargetTackEnergy_J := rRecipe_15_TackEnergy_J; (* [J] *)
            rTargetTackWeldTime_ms := rRecipe_15_TackWeldTime_ms; (* [ms] *)
        16: (* Recipe 16: Pouch Cell Configuration *)
            rTargetStackLayerCount := rRecipe_16_TargetLayers; (* [layers] *)
            rTargetSeparatorTension_N := rRecipe_16_TargetTension_N; (* [N] *)
            rTargetStackThickness_mm := rRecipe_16_NominalThickness_mm; (* [mm] *)
            rTargetClampForce_kN := rRecipe_16_PressForce_kN; (* [kN] *)
            rTargetTackEnergy_J := rRecipe_16_TackEnergy_J; (* [J] *)
            rTargetTackWeldTime_ms := rRecipe_16_TackWeldTime_ms; (* [ms] *)
    END_CASE;
END_IF;

(* Step 4.2: Continuous State Dwell Timer & Ramp Integration *)
IF iFSM_State = iFSM_PrevState THEN
    rFSM_StateTimer_s := rFSM_StateTimer_s + rSampleTime_s;
ELSE
    rFSM_StateTimer_s := 0.0;
    rFSM_SubStateTimer_s := 0.0;
    iFSM_ExecSubState := 0;
    iFSM_PrevState := iFSM_State;
END_IF;

(* Master Production Status Output Flags *)
iStatus_PackML_State := iFSM_State;
iStatus_PackML_SubState := iFSM_ExecSubState;
bStatus_Running := (iFSM_State = 6);
bStatus_HoldActive := (iFSM_State = 8);
bStatus_Suspended := (iFSM_State = 11);
bStatus_Ready := (iFSM_State = 4);

(* Step 4.3: 17-State Deterministic PackML Transition Matrix *)
CASE iFSM_State OF
    0: (* STATE 0: UNDEFINED / POWER_UP *)
        rFSM_RampFactor := 0.0;
        bCmd_AnodeSuction_Valve := FALSE;
        bCmd_AnodeBlowOff_Valve := FALSE;
        bCmd_CathodeSuction_Valve := FALSE;
        bCmd_CathodeBlowOff_Valve := FALSE;
        bCmd_UltrasonicTrigger := FALSE;
        bCmd_CompactionPress_Clamp := FALSE;
        bCmd_SeparatorCutter_Trigger := FALSE;
        bCmd_MagazineEject_Advance := FALSE;
        IF bPowerOn AND bSafety_Circuit_Healthy THEN
            iFSM_State := 1; (* Transition -> CLEARING *)
        END_IF;

    1: (* STATE 1: CLEARING *)
        rFSM_RampFactor := 0.0;
        bCmd_AnodeBlowOff_Valve := TRUE; (* Purge any lingering foil fragments *)
        bCmd_CathodeBlowOff_Valve := TRUE;
        IF rFSM_StateTimer_s >= 0.850 THEN
            bCmd_AnodeBlowOff_Valve := FALSE;
            bCmd_CathodeBlowOff_Valve := FALSE;
            iFSM_State := 2; (* Transition -> STOPPED *)
        END_IF;

    2: (* STATE 2: STOPPED *)
        rFSM_RampFactor := 0.0;
        IF bCmd_Reset AND bSafety_Circuit_Healthy AND NOT bSafety_Tripped_Latched THEN
            iFSM_State := 16; (* Transition -> RESETTING *)
        END_IF;

    3: (* STATE 3: STARTING *)
        (* Servo drive pre-charge, dancer parking release, pneumatic pressure check *)
        rFSM_RampFactor := MIN(1.0, rFSM_StateTimer_s / 1.0);
        IF (rFSM_StateTimer_s >= 1.20) AND (rPneumaticSupplyPressure_bar >= 5.20) THEN
            iFSM_State := 6; (* Transition -> EXECUTE *)
            iFSM_ExecSubState := 1;
            rFSM_SubStateTimer_s := 0.0;
        END_IF;

    4: (* STATE 4: IDLE *)
        rFSM_RampFactor := 0.0;
        IF bCmd_Start AND bSafety_Circuit_Healthy AND NOT bStatus_FaultActive THEN
            iFSM_State := 3; (* Transition -> STARTING *)
        ELSIF bCmd_Stop THEN
            iFSM_State := 13; (* Transition -> STOPPING *)
        END_IF;

    5: (* STATE 5: STANDBY *)
        rFSM_RampFactor := 0.0;
        IF bCmd_Start THEN
            iFSM_State := 6; (* Transition -> EXECUTE *)
        ELSIF bCmd_Stop THEN
            iFSM_State := 13; (* Transition -> STOPPING *)
        END_IF;

    6: (* STATE 6: EXECUTE (ACTIVE HIGH-SPEED PRODUCTION STACKING) *)
        rFSM_RampFactor := 1.0;
        rFSM_SubStateTimer_s := rFSM_SubStateTimer_s + rSampleTime_s;

        (* Stacking Production Sub-State Sequencer *)
        CASE iFSM_ExecSubState OF
            1: (* SUB-STATE 1: SEPARATOR TENSION PRE-LOAD *)
                bCmd_CompactionPress_Clamp := FALSE;
                IF (rAct_VotedSeparatorTension_N >= (rTargetSeparatorTension_N * 0.90)) OR (rFSM_SubStateTimer_s >= 0.250) THEN
                    iFSM_ExecSubState := 2; (* Transition -> WEB FEED *)
                    rFSM_SubStateTimer_s := 0.0;
                END_IF;

            2: (* SUB-STATE 2: SEPARATOR WEB FEED & DANCER SYNCHRONIZATION *)
                IF rFSM_SubStateTimer_s >= 0.080 THEN
                    iFSM_ExecSubState := 3; (* Transition -> DUAL-ARM PICK & ALIGN *)
                    rFSM_SubStateTimer_s := 0.0;
                    bCmd_AnodeSuction_Valve := TRUE;
                    bCmd_CathodeSuction_Valve := TRUE;
                END_IF;

            3: (* SUB-STATE 3: DUAL LINEAR MOTOR ARM PICK & CCD VISION INSPECTION *)
                IF (rFSM_SubStateTimer_s >= 0.050) AND (rVacuumLevel_AnodeArm_mbar <= -650.0) AND (rVacuumLevel_CathodeArm_mbar <= -650.0) THEN
                    iFSM_ExecSubState := 4; (* Transition -> HIGH-SPEED LAYDOWN *)
                    rFSM_SubStateTimer_s := 0.0;
                END_IF;

            4: (* SUB-STATE 4: 0.15s HIGH-SPEED Z-FOLD STACKING LAYDOWN STROKE *)
                IF rFSM_SubStateTimer_s >= 0.150 THEN
                    (* Placement Complete: Release Suction Pulse *)
                    bCmd_AnodeSuction_Valve := FALSE;
                    bCmd_CathodeSuction_Valve := FALSE;
                    bCmd_AnodeBlowOff_Valve := TRUE;
                    bCmd_CathodeBlowOff_Valve := TRUE;
                    rAct_CurrentLayerCount := rAct_CurrentLayerCount + 1.0;
                    iFSM_ExecSubState := 5; (* Transition -> COMPACTION PRESS *)
                    rFSM_SubStateTimer_s := 0.0;
                END_IF;

            5: (* SUB-STATE 5: LAYER MECHANICAL COMPACTION PRESS & LASER HEIGHT PROFILING *)
                bCmd_AnodeBlowOff_Valve := FALSE;
                bCmd_CathodeBlowOff_Valve := FALSE;
                bCmd_CompactionPress_Clamp := TRUE;
                IF rFSM_SubStateTimer_s >= 0.060 THEN
                    bCmd_CompactionPress_Clamp := FALSE;
                    (* Check if Tab Spot Tacking is Required (Every 10 Layers or at Final Layer) *)
                    IF (TRUNC(rAct_CurrentLayerCount) MOD 10 = 0) OR (rAct_CurrentLayerCount >= rTargetStackLayerCount) THEN
                        iFSM_ExecSubState := 6; (* Transition -> TAB ULTRASONIC TACK *)
                    ELSE
                        iFSM_ExecSubState := 2; (* Loop back -> WEB FEED FOR NEXT LAYER *)
                    END_IF;
                    rFSM_SubStateTimer_s := 0.0;
                END_IF;

            6: (* SUB-STATE 6: MULTI-POINT ULTRASONIC TAB SPOT TACKING PULSE *)
                bCmd_UltrasonicTrigger := TRUE;
                IF (rFSM_SubStateTimer_s >= (rTargetTackWeldTime_ms * 0.001)) OR (rUltrasonic_ActualPower_W >= 800.0) THEN
                    bCmd_UltrasonicTrigger := FALSE;
                    IF rAct_CurrentLayerCount >= rTargetStackLayerCount THEN
                        iFSM_ExecSubState := 7; (* Transition -> FINAL LASER PROFILING *)
                    ELSE
                        iFSM_ExecSubState := 2; (* Return to next foil layer *)
                    END_IF;
                    rFSM_SubStateTimer_s := 0.0;
                END_IF;

            7: (* SUB-STATE 7: FINISHED POUCH CELL FINAL LASER HEIGHT & QUALITY VERIFICATION *)
                bCmd_SeparatorCutter_Trigger := TRUE; (* Cut continuous separator web *)
                IF rFSM_SubStateTimer_s >= 0.080 THEN
                    bCmd_SeparatorCutter_Trigger := FALSE;
                    (* Check Finished Cell Quality Acceptance Gates *)
                    IF (ABS(rAct_VotedStackHeight_mm - rTargetStackThickness_mm) <= 0.350) AND (rAct_OverhangMargin_Anode_um >= 400.0) THEN
                        rAct_TotalCellsProduced := rAct_TotalCellsProduced + 1.0;
                    ELSE
                        rAct_TotalCellsRejected := rAct_TotalCellsRejected + 1.0;
                    END_IF;
                    iFSM_ExecSubState := 8; (* Transition -> EJECT PALLETIZE *)
                    rFSM_SubStateTimer_s := 0.0;
                END_IF;

            8: (* SUB-STATE 8: MAGAZINE EJECT TRANSFER & CELL CASSETTE DISPATCH *)
                bCmd_MagazineEject_Advance := TRUE;
                IF rFSM_SubStateTimer_s >= 0.200 THEN
                    bCmd_MagazineEject_Advance := FALSE;
                    rAct_CurrentLayerCount := 0.0; (* Reset Stacking Layer Counter *)
                    iFSM_State := 17; (* Transition -> COMPLETING *)
                END_IF;
        END_CASE;

        (* Outer Super-State Interrupt Transitions *)
        IF bCmd_Stop THEN
            iFSM_State := 13; (* Transition -> STOPPING *)
        ELSIF bCmd_Hold THEN
            iFSM_State := 7;  (* Transition -> HOLDING *)
        ELSIF bCmd_Suspend THEN
            iFSM_State := 10; (* Transition -> SUSPENDING *)
        ELSIF bCmd_Abort OR bStatus_FaultActive THEN
            iFSM_State := 14; (* Transition -> ABORTING *)
        END_IF;

    7: (* STATE 7: HOLDING *)
        rFSM_RampFactor := MAX(0.0, 1.0 - (rFSM_StateTimer_s / 0.50));
        bCmd_AnodeSuction_Valve := FALSE;
        bCmd_CathodeSuction_Valve := FALSE;
        bCmd_UltrasonicTrigger := FALSE;
        IF rFSM_StateTimer_s >= 0.50 THEN
            iFSM_State := 8; (* Transition -> HELD *)
        END_IF;

    8: (* STATE 8: HELD *)
        rFSM_RampFactor := 0.0;
        IF bCmd_Unhold AND bSafety_Circuit_Healthy AND NOT bStatus_FaultActive THEN
            iFSM_State := 9; (* Transition -> UNHOLDING *)
        ELSIF bCmd_Stop THEN
            iFSM_State := 13; (* Transition -> STOPPING *)
        ELSIF bCmd_Abort THEN
            iFSM_State := 14; (* Transition -> ABORTING *)
        END_IF;

    9: (* STATE 9: UNHOLDING *)
        rFSM_RampFactor := MIN(1.0, rFSM_StateTimer_s / 0.50);
        IF rFSM_StateTimer_s >= 0.50 THEN
            iFSM_State := 6; (* Resume -> EXECUTE *)
        END_IF;

    10: (* STATE 10: SUSPENDING *)
        rFSM_RampFactor := MAX(0.0, 1.0 - (rFSM_StateTimer_s / 0.40));
        IF rFSM_StateTimer_s >= 0.40 THEN
            iFSM_State := 11; (* Transition -> SUSPENDED *)
        END_IF;

    11: (* STATE 11: SUSPENDED *)
        rFSM_RampFactor := 0.0;
        IF bCmd_Unsuspend THEN
            iFSM_State := 12; (* Transition -> UNSUSPENDING *)
        ELSIF bCmd_Abort THEN
            iFSM_State := 14; (* Transition -> ABORTING *)
        END_IF;

    12: (* STATE 12: UNSUSPENDING *)
        rFSM_RampFactor := MIN(1.0, rFSM_StateTimer_s / 0.40);
        IF rFSM_StateTimer_s >= 0.40 THEN
            iFSM_State := 6; (* Resume -> EXECUTE *)
        END_IF;

    13: (* STATE 13: STOPPING *)
        rFSM_RampFactor := MAX(0.0, 1.0 - (rFSM_StateTimer_s / 0.80));
        bCmd_AnodeSuction_Valve := FALSE;
        bCmd_CathodeSuction_Valve := FALSE;
        bCmd_UltrasonicTrigger := FALSE;
        bCmd_CompactionPress_Clamp := FALSE;
        IF rFSM_StateTimer_s >= 0.80 THEN
            iFSM_State := 2; (* Transition -> STOPPED *)
        END_IF;

    14: (* STATE 14: ABORTING *)
        rFSM_RampFactor := 0.0;
        bCmd_AnodeSuction_Valve := FALSE;
        bCmd_CathodeSuction_Valve := FALSE;
        bCmd_UltrasonicTrigger := FALSE;
        bCmd_CompactionPress_Clamp := FALSE;
        bCmd_SeparatorCutter_Trigger := FALSE;
        bCmd_MagazineEject_Advance := FALSE;
        iFSM_State := 15; (* Transition -> ABORTED *)

    15: (* STATE 15: ABORTED *)
        rFSM_RampFactor := 0.0;
        IF bCmd_Reset AND bSafety_Circuit_Healthy AND NOT bSafety_Tripped_Latched THEN
            iFSM_State := 16; (* Transition -> RESETTING *)
        END_IF;

    16: (* STATE 16: RESETTING *)
        rFSM_RampFactor := 0.0;
        IF rFSM_StateTimer_s >= 0.60 THEN
            iFSM_State := 4; (* Transition -> IDLE *)
        END_IF;

    17: (* STATE 17: COMPLETING *)
        rFSM_RampFactor := 0.0;
        IF rFSM_StateTimer_s >= 0.150 THEN
            iFSM_State := 4; (* Transition -> IDLE for Next Cell Production *)
        END_IF;
END_CASE;

(* ========================================================================================= *)
(* PHASE 5: ANSI/ISA-18.2 MULTI-TIER PROCESS ALARMS WITH DEADBAND HYSTERESIS & DEBOUNCE       *)
(*          10 Critical Industrial Machine Metrics (HH, H, L, LL, Hysteresis, Debounce)      *)
(* ========================================================================================= *)

(* Step 5.1: Master Alarm Summary Clears Prior to Evaluation *)
bStatus_FaultActive := FALSE;
bStatus_WarningActive := FALSE;

(* ----------------------------------------------------------------------------------------- *)
(* PROCESS ALARM GROUP: TENSION — Separator Web Longitudinal Tension [N] *)
(* ----------------------------------------------------------------------------------------- *)
(* Low-Low Critical Trip Evaluation: Tension *)
IF (rAct_VotedSeparatorTension_N <= rAlarm_Tension_Lim_LL) AND NOT rAlarm_Tension_Shelved THEN
    rAlarm_Tension_Timer_LL := rAlarm_Tension_Timer_LL + rSampleTime_s;
    IF rAlarm_Tension_Timer_LL >= rAlarm_Tension_Debounce_s THEN
        bAlarm_Tension_Active_LL := TRUE;
    END_IF;
ELSIF rAct_VotedSeparatorTension_N >= (rAlarm_Tension_Lim_LL + rAlarm_Tension_Deadband) THEN
    rAlarm_Tension_Timer_LL := 0.0;
    bAlarm_Tension_Active_LL := FALSE;
    bAlarm_Tension_Ack_LL := FALSE;
END_IF;

(* Low Advisory Warning Evaluation: Tension *)
IF (rAct_VotedSeparatorTension_N <= rAlarm_Tension_Lim_L) AND (rAct_VotedSeparatorTension_N > rAlarm_Tension_Lim_LL) AND NOT rAlarm_Tension_Shelved THEN
    rAlarm_Tension_Timer_L := rAlarm_Tension_Timer_L + rSampleTime_s;
    IF rAlarm_Tension_Timer_L >= rAlarm_Tension_Debounce_s THEN
        bAlarm_Tension_Active_L := TRUE;
    END_IF;
ELSIF rAct_VotedSeparatorTension_N >= (rAlarm_Tension_Lim_L + rAlarm_Tension_Deadband) THEN
    rAlarm_Tension_Timer_L := 0.0;
    bAlarm_Tension_Active_L := FALSE;
    bAlarm_Tension_Ack_L := FALSE;
END_IF;

(* High Advisory Warning Evaluation: Tension *)
IF (rAct_VotedSeparatorTension_N >= rAlarm_Tension_Lim_H) AND (rAct_VotedSeparatorTension_N < rAlarm_Tension_Lim_HH) AND NOT rAlarm_Tension_Shelved THEN
    rAlarm_Tension_Timer_H := rAlarm_Tension_Timer_H + rSampleTime_s;
    IF rAlarm_Tension_Timer_H >= rAlarm_Tension_Debounce_s THEN
        bAlarm_Tension_Active_H := TRUE;
    END_IF;
ELSIF rAct_VotedSeparatorTension_N <= (rAlarm_Tension_Lim_H - rAlarm_Tension_Deadband) THEN
    rAlarm_Tension_Timer_H := 0.0;
    bAlarm_Tension_Active_H := FALSE;
    bAlarm_Tension_Ack_H := FALSE;
END_IF;

(* High-High Critical Trip Evaluation: Tension *)
IF (rAct_VotedSeparatorTension_N >= rAlarm_Tension_Lim_HH) AND NOT rAlarm_Tension_Shelved THEN
    rAlarm_Tension_Timer_HH := rAlarm_Tension_Timer_HH + rSampleTime_s;
    IF rAlarm_Tension_Timer_HH >= rAlarm_Tension_Debounce_s THEN
        bAlarm_Tension_Active_HH := TRUE;
    END_IF;
ELSIF rAct_VotedSeparatorTension_N <= (rAlarm_Tension_Lim_HH - rAlarm_Tension_Deadband) THEN
    rAlarm_Tension_Timer_HH := 0.0;
    bAlarm_Tension_Active_HH := FALSE;
    bAlarm_Tension_Ack_HH := FALSE;
END_IF;

IF bCmd_Reset THEN
    bAlarm_Tension_Ack_LL := TRUE;
    bAlarm_Tension_Ack_L := TRUE;
    bAlarm_Tension_Ack_H := TRUE;
    bAlarm_Tension_Ack_HH := TRUE;
END_IF;

(* Aggregate into Master Fault & Warning Flags *)
IF bAlarm_Tension_Active_LL OR bAlarm_Tension_Active_HH THEN
    bStatus_FaultActive := TRUE;
END_IF;
IF bAlarm_Tension_Active_L OR bAlarm_Tension_Active_H THEN
    bStatus_WarningActive := TRUE;
END_IF;

(* ----------------------------------------------------------------------------------------- *)
(* PROCESS ALARM GROUP: DANCERPOS — Dynamic Dancer Linear Displacement [mm] *)
(* ----------------------------------------------------------------------------------------- *)
(* Low-Low Critical Trip Evaluation: DancerPos *)
IF (rAct_VotedDancerPosition_mm <= rAlarm_DancerPos_Lim_LL) AND NOT rAlarm_DancerPos_Shelved THEN
    rAlarm_DancerPos_Timer_LL := rAlarm_DancerPos_Timer_LL + rSampleTime_s;
    IF rAlarm_DancerPos_Timer_LL >= rAlarm_DancerPos_Debounce_s THEN
        bAlarm_DancerPos_Active_LL := TRUE;
    END_IF;
ELSIF rAct_VotedDancerPosition_mm >= (rAlarm_DancerPos_Lim_LL + rAlarm_DancerPos_Deadband) THEN
    rAlarm_DancerPos_Timer_LL := 0.0;
    bAlarm_DancerPos_Active_LL := FALSE;
    bAlarm_DancerPos_Ack_LL := FALSE;
END_IF;

(* Low Advisory Warning Evaluation: DancerPos *)
IF (rAct_VotedDancerPosition_mm <= rAlarm_DancerPos_Lim_L) AND (rAct_VotedDancerPosition_mm > rAlarm_DancerPos_Lim_LL) AND NOT rAlarm_DancerPos_Shelved THEN
    rAlarm_DancerPos_Timer_L := rAlarm_DancerPos_Timer_L + rSampleTime_s;
    IF rAlarm_DancerPos_Timer_L >= rAlarm_DancerPos_Debounce_s THEN
        bAlarm_DancerPos_Active_L := TRUE;
    END_IF;
ELSIF rAct_VotedDancerPosition_mm >= (rAlarm_DancerPos_Lim_L + rAlarm_DancerPos_Deadband) THEN
    rAlarm_DancerPos_Timer_L := 0.0;
    bAlarm_DancerPos_Active_L := FALSE;
    bAlarm_DancerPos_Ack_L := FALSE;
END_IF;

(* High Advisory Warning Evaluation: DancerPos *)
IF (rAct_VotedDancerPosition_mm >= rAlarm_DancerPos_Lim_H) AND (rAct_VotedDancerPosition_mm < rAlarm_DancerPos_Lim_HH) AND NOT rAlarm_DancerPos_Shelved THEN
    rAlarm_DancerPos_Timer_H := rAlarm_DancerPos_Timer_H + rSampleTime_s;
    IF rAlarm_DancerPos_Timer_H >= rAlarm_DancerPos_Debounce_s THEN
        bAlarm_DancerPos_Active_H := TRUE;
    END_IF;
ELSIF rAct_VotedDancerPosition_mm <= (rAlarm_DancerPos_Lim_H - rAlarm_DancerPos_Deadband) THEN
    rAlarm_DancerPos_Timer_H := 0.0;
    bAlarm_DancerPos_Active_H := FALSE;
    bAlarm_DancerPos_Ack_H := FALSE;
END_IF;

(* High-High Critical Trip Evaluation: DancerPos *)
IF (rAct_VotedDancerPosition_mm >= rAlarm_DancerPos_Lim_HH) AND NOT rAlarm_DancerPos_Shelved THEN
    rAlarm_DancerPos_Timer_HH := rAlarm_DancerPos_Timer_HH + rSampleTime_s;
    IF rAlarm_DancerPos_Timer_HH >= rAlarm_DancerPos_Debounce_s THEN
        bAlarm_DancerPos_Active_HH := TRUE;
    END_IF;
ELSIF rAct_VotedDancerPosition_mm <= (rAlarm_DancerPos_Lim_HH - rAlarm_DancerPos_Deadband) THEN
    rAlarm_DancerPos_Timer_HH := 0.0;
    bAlarm_DancerPos_Active_HH := FALSE;
    bAlarm_DancerPos_Ack_HH := FALSE;
END_IF;

IF bCmd_Reset THEN
    bAlarm_DancerPos_Ack_LL := TRUE;
    bAlarm_DancerPos_Ack_L := TRUE;
    bAlarm_DancerPos_Ack_H := TRUE;
    bAlarm_DancerPos_Ack_HH := TRUE;
END_IF;

(* Aggregate into Master Fault & Warning Flags *)
IF bAlarm_DancerPos_Active_LL OR bAlarm_DancerPos_Active_HH THEN
    bStatus_FaultActive := TRUE;
END_IF;
IF bAlarm_DancerPos_Active_L OR bAlarm_DancerPos_Active_H THEN
    bStatus_WarningActive := TRUE;
END_IF;

(* ----------------------------------------------------------------------------------------- *)
(* PROCESS ALARM GROUP: ANODEOVERHANG — Anode Foil Edge Overhang Margin [um] *)
(* ----------------------------------------------------------------------------------------- *)
(* Low-Low Critical Trip Evaluation: AnodeOverhang *)
IF (rAct_OverhangMargin_Anode_um <= rAlarm_AnodeOverhang_Lim_LL) AND NOT rAlarm_AnodeOverhang_Shelved THEN
    rAlarm_AnodeOverhang_Timer_LL := rAlarm_AnodeOverhang_Timer_LL + rSampleTime_s;
    IF rAlarm_AnodeOverhang_Timer_LL >= rAlarm_AnodeOverhang_Debounce_s THEN
        bAlarm_AnodeOverhang_Active_LL := TRUE;
    END_IF;
ELSIF rAct_OverhangMargin_Anode_um >= (rAlarm_AnodeOverhang_Lim_LL + rAlarm_AnodeOverhang_Deadband) THEN
    rAlarm_AnodeOverhang_Timer_LL := 0.0;
    bAlarm_AnodeOverhang_Active_LL := FALSE;
    bAlarm_AnodeOverhang_Ack_LL := FALSE;
END_IF;

(* Low Advisory Warning Evaluation: AnodeOverhang *)
IF (rAct_OverhangMargin_Anode_um <= rAlarm_AnodeOverhang_Lim_L) AND (rAct_OverhangMargin_Anode_um > rAlarm_AnodeOverhang_Lim_LL) AND NOT rAlarm_AnodeOverhang_Shelved THEN
    rAlarm_AnodeOverhang_Timer_L := rAlarm_AnodeOverhang_Timer_L + rSampleTime_s;
    IF rAlarm_AnodeOverhang_Timer_L >= rAlarm_AnodeOverhang_Debounce_s THEN
        bAlarm_AnodeOverhang_Active_L := TRUE;
    END_IF;
ELSIF rAct_OverhangMargin_Anode_um >= (rAlarm_AnodeOverhang_Lim_L + rAlarm_AnodeOverhang_Deadband) THEN
    rAlarm_AnodeOverhang_Timer_L := 0.0;
    bAlarm_AnodeOverhang_Active_L := FALSE;
    bAlarm_AnodeOverhang_Ack_L := FALSE;
END_IF;

(* High Advisory Warning Evaluation: AnodeOverhang *)
IF (rAct_OverhangMargin_Anode_um >= rAlarm_AnodeOverhang_Lim_H) AND (rAct_OverhangMargin_Anode_um < rAlarm_AnodeOverhang_Lim_HH) AND NOT rAlarm_AnodeOverhang_Shelved THEN
    rAlarm_AnodeOverhang_Timer_H := rAlarm_AnodeOverhang_Timer_H + rSampleTime_s;
    IF rAlarm_AnodeOverhang_Timer_H >= rAlarm_AnodeOverhang_Debounce_s THEN
        bAlarm_AnodeOverhang_Active_H := TRUE;
    END_IF;
ELSIF rAct_OverhangMargin_Anode_um <= (rAlarm_AnodeOverhang_Lim_H - rAlarm_AnodeOverhang_Deadband) THEN
    rAlarm_AnodeOverhang_Timer_H := 0.0;
    bAlarm_AnodeOverhang_Active_H := FALSE;
    bAlarm_AnodeOverhang_Ack_H := FALSE;
END_IF;

(* High-High Critical Trip Evaluation: AnodeOverhang *)
IF (rAct_OverhangMargin_Anode_um >= rAlarm_AnodeOverhang_Lim_HH) AND NOT rAlarm_AnodeOverhang_Shelved THEN
    rAlarm_AnodeOverhang_Timer_HH := rAlarm_AnodeOverhang_Timer_HH + rSampleTime_s;
    IF rAlarm_AnodeOverhang_Timer_HH >= rAlarm_AnodeOverhang_Debounce_s THEN
        bAlarm_AnodeOverhang_Active_HH := TRUE;
    END_IF;
ELSIF rAct_OverhangMargin_Anode_um <= (rAlarm_AnodeOverhang_Lim_HH - rAlarm_AnodeOverhang_Deadband) THEN
    rAlarm_AnodeOverhang_Timer_HH := 0.0;
    bAlarm_AnodeOverhang_Active_HH := FALSE;
    bAlarm_AnodeOverhang_Ack_HH := FALSE;
END_IF;

IF bCmd_Reset THEN
    bAlarm_AnodeOverhang_Ack_LL := TRUE;
    bAlarm_AnodeOverhang_Ack_L := TRUE;
    bAlarm_AnodeOverhang_Ack_H := TRUE;
    bAlarm_AnodeOverhang_Ack_HH := TRUE;
END_IF;

(* Aggregate into Master Fault & Warning Flags *)
IF bAlarm_AnodeOverhang_Active_LL OR bAlarm_AnodeOverhang_Active_HH THEN
    bStatus_FaultActive := TRUE;
END_IF;
IF bAlarm_AnodeOverhang_Active_L OR bAlarm_AnodeOverhang_Active_H THEN
    bStatus_WarningActive := TRUE;
END_IF;

(* ----------------------------------------------------------------------------------------- *)
(* PROCESS ALARM GROUP: CATHODEOVERHANG — Cathode-to-Separator Margin [um] *)
(* ----------------------------------------------------------------------------------------- *)
(* Low-Low Critical Trip Evaluation: CathodeOverhang *)
IF (rAct_OverhangMargin_Cathode_um <= rAlarm_CathodeOverhang_Lim_LL) AND NOT rAlarm_CathodeOverhang_Shelved THEN
    rAlarm_CathodeOverhang_Timer_LL := rAlarm_CathodeOverhang_Timer_LL + rSampleTime_s;
    IF rAlarm_CathodeOverhang_Timer_LL >= rAlarm_CathodeOverhang_Debounce_s THEN
        bAlarm_CathodeOverhang_Active_LL := TRUE;
    END_IF;
ELSIF rAct_OverhangMargin_Cathode_um >= (rAlarm_CathodeOverhang_Lim_LL + rAlarm_CathodeOverhang_Deadband) THEN
    rAlarm_CathodeOverhang_Timer_LL := 0.0;
    bAlarm_CathodeOverhang_Active_LL := FALSE;
    bAlarm_CathodeOverhang_Ack_LL := FALSE;
END_IF;

(* Low Advisory Warning Evaluation: CathodeOverhang *)
IF (rAct_OverhangMargin_Cathode_um <= rAlarm_CathodeOverhang_Lim_L) AND (rAct_OverhangMargin_Cathode_um > rAlarm_CathodeOverhang_Lim_LL) AND NOT rAlarm_CathodeOverhang_Shelved THEN
    rAlarm_CathodeOverhang_Timer_L := rAlarm_CathodeOverhang_Timer_L + rSampleTime_s;
    IF rAlarm_CathodeOverhang_Timer_L >= rAlarm_CathodeOverhang_Debounce_s THEN
        bAlarm_CathodeOverhang_Active_L := TRUE;
    END_IF;
ELSIF rAct_OverhangMargin_Cathode_um >= (rAlarm_CathodeOverhang_Lim_L + rAlarm_CathodeOverhang_Deadband) THEN
    rAlarm_CathodeOverhang_Timer_L := 0.0;
    bAlarm_CathodeOverhang_Active_L := FALSE;
    bAlarm_CathodeOverhang_Ack_L := FALSE;
END_IF;

(* High Advisory Warning Evaluation: CathodeOverhang *)
IF (rAct_OverhangMargin_Cathode_um >= rAlarm_CathodeOverhang_Lim_H) AND (rAct_OverhangMargin_Cathode_um < rAlarm_CathodeOverhang_Lim_HH) AND NOT rAlarm_CathodeOverhang_Shelved THEN
    rAlarm_CathodeOverhang_Timer_H := rAlarm_CathodeOverhang_Timer_H + rSampleTime_s;
    IF rAlarm_CathodeOverhang_Timer_H >= rAlarm_CathodeOverhang_Debounce_s THEN
        bAlarm_CathodeOverhang_Active_H := TRUE;
    END_IF;
ELSIF rAct_OverhangMargin_Cathode_um <= (rAlarm_CathodeOverhang_Lim_H - rAlarm_CathodeOverhang_Deadband) THEN
    rAlarm_CathodeOverhang_Timer_H := 0.0;
    bAlarm_CathodeOverhang_Active_H := FALSE;
    bAlarm_CathodeOverhang_Ack_H := FALSE;
END_IF;

(* High-High Critical Trip Evaluation: CathodeOverhang *)
IF (rAct_OverhangMargin_Cathode_um >= rAlarm_CathodeOverhang_Lim_HH) AND NOT rAlarm_CathodeOverhang_Shelved THEN
    rAlarm_CathodeOverhang_Timer_HH := rAlarm_CathodeOverhang_Timer_HH + rSampleTime_s;
    IF rAlarm_CathodeOverhang_Timer_HH >= rAlarm_CathodeOverhang_Debounce_s THEN
        bAlarm_CathodeOverhang_Active_HH := TRUE;
    END_IF;
ELSIF rAct_OverhangMargin_Cathode_um <= (rAlarm_CathodeOverhang_Lim_HH - rAlarm_CathodeOverhang_Deadband) THEN
    rAlarm_CathodeOverhang_Timer_HH := 0.0;
    bAlarm_CathodeOverhang_Active_HH := FALSE;
    bAlarm_CathodeOverhang_Ack_HH := FALSE;
END_IF;

IF bCmd_Reset THEN
    bAlarm_CathodeOverhang_Ack_LL := TRUE;
    bAlarm_CathodeOverhang_Ack_L := TRUE;
    bAlarm_CathodeOverhang_Ack_H := TRUE;
    bAlarm_CathodeOverhang_Ack_HH := TRUE;
END_IF;

(* Aggregate into Master Fault & Warning Flags *)
IF bAlarm_CathodeOverhang_Active_LL OR bAlarm_CathodeOverhang_Active_HH THEN
    bStatus_FaultActive := TRUE;
END_IF;
IF bAlarm_CathodeOverhang_Active_L OR bAlarm_CathodeOverhang_Active_H THEN
    bStatus_WarningActive := TRUE;
END_IF;

(* ----------------------------------------------------------------------------------------- *)
(* PROCESS ALARM GROUP: PRESSFORCE — Compaction Press Clamping Force [kN] *)
(* ----------------------------------------------------------------------------------------- *)
(* Low-Low Critical Trip Evaluation: PressForce *)
IF (rAct_VotedPressForce_kN <= rAlarm_PressForce_Lim_LL) AND NOT rAlarm_PressForce_Shelved THEN
    rAlarm_PressForce_Timer_LL := rAlarm_PressForce_Timer_LL + rSampleTime_s;
    IF rAlarm_PressForce_Timer_LL >= rAlarm_PressForce_Debounce_s THEN
        bAlarm_PressForce_Active_LL := TRUE;
    END_IF;
ELSIF rAct_VotedPressForce_kN >= (rAlarm_PressForce_Lim_LL + rAlarm_PressForce_Deadband) THEN
    rAlarm_PressForce_Timer_LL := 0.0;
    bAlarm_PressForce_Active_LL := FALSE;
    bAlarm_PressForce_Ack_LL := FALSE;
END_IF;

(* Low Advisory Warning Evaluation: PressForce *)
IF (rAct_VotedPressForce_kN <= rAlarm_PressForce_Lim_L) AND (rAct_VotedPressForce_kN > rAlarm_PressForce_Lim_LL) AND NOT rAlarm_PressForce_Shelved THEN
    rAlarm_PressForce_Timer_L := rAlarm_PressForce_Timer_L + rSampleTime_s;
    IF rAlarm_PressForce_Timer_L >= rAlarm_PressForce_Debounce_s THEN
        bAlarm_PressForce_Active_L := TRUE;
    END_IF;
ELSIF rAct_VotedPressForce_kN >= (rAlarm_PressForce_Lim_L + rAlarm_PressForce_Deadband) THEN
    rAlarm_PressForce_Timer_L := 0.0;
    bAlarm_PressForce_Active_L := FALSE;
    bAlarm_PressForce_Ack_L := FALSE;
END_IF;

(* High Advisory Warning Evaluation: PressForce *)
IF (rAct_VotedPressForce_kN >= rAlarm_PressForce_Lim_H) AND (rAct_VotedPressForce_kN < rAlarm_PressForce_Lim_HH) AND NOT rAlarm_PressForce_Shelved THEN
    rAlarm_PressForce_Timer_H := rAlarm_PressForce_Timer_H + rSampleTime_s;
    IF rAlarm_PressForce_Timer_H >= rAlarm_PressForce_Debounce_s THEN
        bAlarm_PressForce_Active_H := TRUE;
    END_IF;
ELSIF rAct_VotedPressForce_kN <= (rAlarm_PressForce_Lim_H - rAlarm_PressForce_Deadband) THEN
    rAlarm_PressForce_Timer_H := 0.0;
    bAlarm_PressForce_Active_H := FALSE;
    bAlarm_PressForce_Ack_H := FALSE;
END_IF;

(* High-High Critical Trip Evaluation: PressForce *)
IF (rAct_VotedPressForce_kN >= rAlarm_PressForce_Lim_HH) AND NOT rAlarm_PressForce_Shelved THEN
    rAlarm_PressForce_Timer_HH := rAlarm_PressForce_Timer_HH + rSampleTime_s;
    IF rAlarm_PressForce_Timer_HH >= rAlarm_PressForce_Debounce_s THEN
        bAlarm_PressForce_Active_HH := TRUE;
    END_IF;
ELSIF rAct_VotedPressForce_kN <= (rAlarm_PressForce_Lim_HH - rAlarm_PressForce_Deadband) THEN
    rAlarm_PressForce_Timer_HH := 0.0;
    bAlarm_PressForce_Active_HH := FALSE;
    bAlarm_PressForce_Ack_HH := FALSE;
END_IF;

IF bCmd_Reset THEN
    bAlarm_PressForce_Ack_LL := TRUE;
    bAlarm_PressForce_Ack_L := TRUE;
    bAlarm_PressForce_Ack_H := TRUE;
    bAlarm_PressForce_Ack_HH := TRUE;
END_IF;

(* Aggregate into Master Fault & Warning Flags *)
IF bAlarm_PressForce_Active_LL OR bAlarm_PressForce_Active_HH THEN
    bStatus_FaultActive := TRUE;
END_IF;
IF bAlarm_PressForce_Active_L OR bAlarm_PressForce_Active_H THEN
    bStatus_WarningActive := TRUE;
END_IF;

(* ----------------------------------------------------------------------------------------- *)
(* PROCESS ALARM GROUP: STACKTHICKNESS — Stack Height Deviation [um] *)
(* ----------------------------------------------------------------------------------------- *)
(* Low-Low Critical Trip Evaluation: StackThickness *)
IF (((rAct_VotedStackHeight_mm - rTargetStackThickness_mm) * 1000.0) <= rAlarm_StackThickness_Lim_LL) AND NOT rAlarm_StackThickness_Shelved THEN
    rAlarm_StackThickness_Timer_LL := rAlarm_StackThickness_Timer_LL + rSampleTime_s;
    IF rAlarm_StackThickness_Timer_LL >= rAlarm_StackThickness_Debounce_s THEN
        bAlarm_StackThickness_Active_LL := TRUE;
    END_IF;
ELSIF ((rAct_VotedStackHeight_mm - rTargetStackThickness_mm) * 1000.0) >= (rAlarm_StackThickness_Lim_LL + rAlarm_StackThickness_Deadband) THEN
    rAlarm_StackThickness_Timer_LL := 0.0;
    bAlarm_StackThickness_Active_LL := FALSE;
    bAlarm_StackThickness_Ack_LL := FALSE;
END_IF;

(* Low Advisory Warning Evaluation: StackThickness *)
IF (((rAct_VotedStackHeight_mm - rTargetStackThickness_mm) * 1000.0) <= rAlarm_StackThickness_Lim_L) AND (((rAct_VotedStackHeight_mm - rTargetStackThickness_mm) * 1000.0) > rAlarm_StackThickness_Lim_LL) AND NOT rAlarm_StackThickness_Shelved THEN
    rAlarm_StackThickness_Timer_L := rAlarm_StackThickness_Timer_L + rSampleTime_s;
    IF rAlarm_StackThickness_Timer_L >= rAlarm_StackThickness_Debounce_s THEN
        bAlarm_StackThickness_Active_L := TRUE;
    END_IF;
ELSIF ((rAct_VotedStackHeight_mm - rTargetStackThickness_mm) * 1000.0) >= (rAlarm_StackThickness_Lim_L + rAlarm_StackThickness_Deadband) THEN
    rAlarm_StackThickness_Timer_L := 0.0;
    bAlarm_StackThickness_Active_L := FALSE;
    bAlarm_StackThickness_Ack_L := FALSE;
END_IF;

(* High Advisory Warning Evaluation: StackThickness *)
IF (((rAct_VotedStackHeight_mm - rTargetStackThickness_mm) * 1000.0) >= rAlarm_StackThickness_Lim_H) AND (((rAct_VotedStackHeight_mm - rTargetStackThickness_mm) * 1000.0) < rAlarm_StackThickness_Lim_HH) AND NOT rAlarm_StackThickness_Shelved THEN
    rAlarm_StackThickness_Timer_H := rAlarm_StackThickness_Timer_H + rSampleTime_s;
    IF rAlarm_StackThickness_Timer_H >= rAlarm_StackThickness_Debounce_s THEN
        bAlarm_StackThickness_Active_H := TRUE;
    END_IF;
ELSIF ((rAct_VotedStackHeight_mm - rTargetStackThickness_mm) * 1000.0) <= (rAlarm_StackThickness_Lim_H - rAlarm_StackThickness_Deadband) THEN
    rAlarm_StackThickness_Timer_H := 0.0;
    bAlarm_StackThickness_Active_H := FALSE;
    bAlarm_StackThickness_Ack_H := FALSE;
END_IF;

(* High-High Critical Trip Evaluation: StackThickness *)
IF (((rAct_VotedStackHeight_mm - rTargetStackThickness_mm) * 1000.0) >= rAlarm_StackThickness_Lim_HH) AND NOT rAlarm_StackThickness_Shelved THEN
    rAlarm_StackThickness_Timer_HH := rAlarm_StackThickness_Timer_HH + rSampleTime_s;
    IF rAlarm_StackThickness_Timer_HH >= rAlarm_StackThickness_Debounce_s THEN
        bAlarm_StackThickness_Active_HH := TRUE;
    END_IF;
ELSIF ((rAct_VotedStackHeight_mm - rTargetStackThickness_mm) * 1000.0) <= (rAlarm_StackThickness_Lim_HH - rAlarm_StackThickness_Deadband) THEN
    rAlarm_StackThickness_Timer_HH := 0.0;
    bAlarm_StackThickness_Active_HH := FALSE;
    bAlarm_StackThickness_Ack_HH := FALSE;
END_IF;

IF bCmd_Reset THEN
    bAlarm_StackThickness_Ack_LL := TRUE;
    bAlarm_StackThickness_Ack_L := TRUE;
    bAlarm_StackThickness_Ack_H := TRUE;
    bAlarm_StackThickness_Ack_HH := TRUE;
END_IF;

(* Aggregate into Master Fault & Warning Flags *)
IF bAlarm_StackThickness_Active_LL OR bAlarm_StackThickness_Active_HH THEN
    bStatus_FaultActive := TRUE;
END_IF;
IF bAlarm_StackThickness_Active_L OR bAlarm_StackThickness_Active_H THEN
    bStatus_WarningActive := TRUE;
END_IF;

(* ----------------------------------------------------------------------------------------- *)
(* PROCESS ALARM GROUP: TACKENERGY — Ultrasonic Tab Tack Energy [J] *)
(* ----------------------------------------------------------------------------------------- *)
(* Low-Low Critical Trip Evaluation: TackEnergy *)
IF (rUltrasonic_ActualPower_W * (rTargetTackWeldTime_ms * 0.001) <= rAlarm_TackEnergy_Lim_LL) AND NOT rAlarm_TackEnergy_Shelved THEN
    rAlarm_TackEnergy_Timer_LL := rAlarm_TackEnergy_Timer_LL + rSampleTime_s;
    IF rAlarm_TackEnergy_Timer_LL >= rAlarm_TackEnergy_Debounce_s THEN
        bAlarm_TackEnergy_Active_LL := TRUE;
    END_IF;
ELSIF rUltrasonic_ActualPower_W * (rTargetTackWeldTime_ms * 0.001) >= (rAlarm_TackEnergy_Lim_LL + rAlarm_TackEnergy_Deadband) THEN
    rAlarm_TackEnergy_Timer_LL := 0.0;
    bAlarm_TackEnergy_Active_LL := FALSE;
    bAlarm_TackEnergy_Ack_LL := FALSE;
END_IF;

(* Low Advisory Warning Evaluation: TackEnergy *)
IF (rUltrasonic_ActualPower_W * (rTargetTackWeldTime_ms * 0.001) <= rAlarm_TackEnergy_Lim_L) AND (rUltrasonic_ActualPower_W * (rTargetTackWeldTime_ms * 0.001) > rAlarm_TackEnergy_Lim_LL) AND NOT rAlarm_TackEnergy_Shelved THEN
    rAlarm_TackEnergy_Timer_L := rAlarm_TackEnergy_Timer_L + rSampleTime_s;
    IF rAlarm_TackEnergy_Timer_L >= rAlarm_TackEnergy_Debounce_s THEN
        bAlarm_TackEnergy_Active_L := TRUE;
    END_IF;
ELSIF rUltrasonic_ActualPower_W * (rTargetTackWeldTime_ms * 0.001) >= (rAlarm_TackEnergy_Lim_L + rAlarm_TackEnergy_Deadband) THEN
    rAlarm_TackEnergy_Timer_L := 0.0;
    bAlarm_TackEnergy_Active_L := FALSE;
    bAlarm_TackEnergy_Ack_L := FALSE;
END_IF;

(* High Advisory Warning Evaluation: TackEnergy *)
IF (rUltrasonic_ActualPower_W * (rTargetTackWeldTime_ms * 0.001) >= rAlarm_TackEnergy_Lim_H) AND (rUltrasonic_ActualPower_W * (rTargetTackWeldTime_ms * 0.001) < rAlarm_TackEnergy_Lim_HH) AND NOT rAlarm_TackEnergy_Shelved THEN
    rAlarm_TackEnergy_Timer_H := rAlarm_TackEnergy_Timer_H + rSampleTime_s;
    IF rAlarm_TackEnergy_Timer_H >= rAlarm_TackEnergy_Debounce_s THEN
        bAlarm_TackEnergy_Active_H := TRUE;
    END_IF;
ELSIF rUltrasonic_ActualPower_W * (rTargetTackWeldTime_ms * 0.001) <= (rAlarm_TackEnergy_Lim_H - rAlarm_TackEnergy_Deadband) THEN
    rAlarm_TackEnergy_Timer_H := 0.0;
    bAlarm_TackEnergy_Active_H := FALSE;
    bAlarm_TackEnergy_Ack_H := FALSE;
END_IF;

(* High-High Critical Trip Evaluation: TackEnergy *)
IF (rUltrasonic_ActualPower_W * (rTargetTackWeldTime_ms * 0.001) >= rAlarm_TackEnergy_Lim_HH) AND NOT rAlarm_TackEnergy_Shelved THEN
    rAlarm_TackEnergy_Timer_HH := rAlarm_TackEnergy_Timer_HH + rSampleTime_s;
    IF rAlarm_TackEnergy_Timer_HH >= rAlarm_TackEnergy_Debounce_s THEN
        bAlarm_TackEnergy_Active_HH := TRUE;
    END_IF;
ELSIF rUltrasonic_ActualPower_W * (rTargetTackWeldTime_ms * 0.001) <= (rAlarm_TackEnergy_Lim_HH - rAlarm_TackEnergy_Deadband) THEN
    rAlarm_TackEnergy_Timer_HH := 0.0;
    bAlarm_TackEnergy_Active_HH := FALSE;
    bAlarm_TackEnergy_Ack_HH := FALSE;
END_IF;

IF bCmd_Reset THEN
    bAlarm_TackEnergy_Ack_LL := TRUE;
    bAlarm_TackEnergy_Ack_L := TRUE;
    bAlarm_TackEnergy_Ack_H := TRUE;
    bAlarm_TackEnergy_Ack_HH := TRUE;
END_IF;

(* Aggregate into Master Fault & Warning Flags *)
IF bAlarm_TackEnergy_Active_LL OR bAlarm_TackEnergy_Active_HH THEN
    bStatus_FaultActive := TRUE;
END_IF;
IF bAlarm_TackEnergy_Active_L OR bAlarm_TackEnergy_Active_H THEN
    bStatus_WarningActive := TRUE;
END_IF;

(* ----------------------------------------------------------------------------------------- *)
(* PROCESS ALARM GROUP: SONOTRODETEMP — Ultrasonic Horn IR Temperature [deg C] *)
(* ----------------------------------------------------------------------------------------- *)
(* Low-Low Critical Trip Evaluation: SonotrodeTemp *)
IF (rUltrasonic_SonotrodeTemp_degC <= rAlarm_SonotrodeTemp_Lim_LL) AND NOT rAlarm_SonotrodeTemp_Shelved THEN
    rAlarm_SonotrodeTemp_Timer_LL := rAlarm_SonotrodeTemp_Timer_LL + rSampleTime_s;
    IF rAlarm_SonotrodeTemp_Timer_LL >= rAlarm_SonotrodeTemp_Debounce_s THEN
        bAlarm_SonotrodeTemp_Active_LL := TRUE;
    END_IF;
ELSIF rUltrasonic_SonotrodeTemp_degC >= (rAlarm_SonotrodeTemp_Lim_LL + rAlarm_SonotrodeTemp_Deadband) THEN
    rAlarm_SonotrodeTemp_Timer_LL := 0.0;
    bAlarm_SonotrodeTemp_Active_LL := FALSE;
    bAlarm_SonotrodeTemp_Ack_LL := FALSE;
END_IF;

(* Low Advisory Warning Evaluation: SonotrodeTemp *)
IF (rUltrasonic_SonotrodeTemp_degC <= rAlarm_SonotrodeTemp_Lim_L) AND (rUltrasonic_SonotrodeTemp_degC > rAlarm_SonotrodeTemp_Lim_LL) AND NOT rAlarm_SonotrodeTemp_Shelved THEN
    rAlarm_SonotrodeTemp_Timer_L := rAlarm_SonotrodeTemp_Timer_L + rSampleTime_s;
    IF rAlarm_SonotrodeTemp_Timer_L >= rAlarm_SonotrodeTemp_Debounce_s THEN
        bAlarm_SonotrodeTemp_Active_L := TRUE;
    END_IF;
ELSIF rUltrasonic_SonotrodeTemp_degC >= (rAlarm_SonotrodeTemp_Lim_L + rAlarm_SonotrodeTemp_Deadband) THEN
    rAlarm_SonotrodeTemp_Timer_L := 0.0;
    bAlarm_SonotrodeTemp_Active_L := FALSE;
    bAlarm_SonotrodeTemp_Ack_L := FALSE;
END_IF;

(* High Advisory Warning Evaluation: SonotrodeTemp *)
IF (rUltrasonic_SonotrodeTemp_degC >= rAlarm_SonotrodeTemp_Lim_H) AND (rUltrasonic_SonotrodeTemp_degC < rAlarm_SonotrodeTemp_Lim_HH) AND NOT rAlarm_SonotrodeTemp_Shelved THEN
    rAlarm_SonotrodeTemp_Timer_H := rAlarm_SonotrodeTemp_Timer_H + rSampleTime_s;
    IF rAlarm_SonotrodeTemp_Timer_H >= rAlarm_SonotrodeTemp_Debounce_s THEN
        bAlarm_SonotrodeTemp_Active_H := TRUE;
    END_IF;
ELSIF rUltrasonic_SonotrodeTemp_degC <= (rAlarm_SonotrodeTemp_Lim_H - rAlarm_SonotrodeTemp_Deadband) THEN
    rAlarm_SonotrodeTemp_Timer_H := 0.0;
    bAlarm_SonotrodeTemp_Active_H := FALSE;
    bAlarm_SonotrodeTemp_Ack_H := FALSE;
END_IF;

(* High-High Critical Trip Evaluation: SonotrodeTemp *)
IF (rUltrasonic_SonotrodeTemp_degC >= rAlarm_SonotrodeTemp_Lim_HH) AND NOT rAlarm_SonotrodeTemp_Shelved THEN
    rAlarm_SonotrodeTemp_Timer_HH := rAlarm_SonotrodeTemp_Timer_HH + rSampleTime_s;
    IF rAlarm_SonotrodeTemp_Timer_HH >= rAlarm_SonotrodeTemp_Debounce_s THEN
        bAlarm_SonotrodeTemp_Active_HH := TRUE;
    END_IF;
ELSIF rUltrasonic_SonotrodeTemp_degC <= (rAlarm_SonotrodeTemp_Lim_HH - rAlarm_SonotrodeTemp_Deadband) THEN
    rAlarm_SonotrodeTemp_Timer_HH := 0.0;
    bAlarm_SonotrodeTemp_Active_HH := FALSE;
    bAlarm_SonotrodeTemp_Ack_HH := FALSE;
END_IF;

IF bCmd_Reset THEN
    bAlarm_SonotrodeTemp_Ack_LL := TRUE;
    bAlarm_SonotrodeTemp_Ack_L := TRUE;
    bAlarm_SonotrodeTemp_Ack_H := TRUE;
    bAlarm_SonotrodeTemp_Ack_HH := TRUE;
END_IF;

(* Aggregate into Master Fault & Warning Flags *)
IF bAlarm_SonotrodeTemp_Active_LL OR bAlarm_SonotrodeTemp_Active_HH THEN
    bStatus_FaultActive := TRUE;
END_IF;
IF bAlarm_SonotrodeTemp_Active_L OR bAlarm_SonotrodeTemp_Active_H THEN
    bStatus_WarningActive := TRUE;
END_IF;

(* ----------------------------------------------------------------------------------------- *)
(* PROCESS ALARM GROUP: MOTORTEMP — Linear Motor Stator Temperature [deg C] *)
(* ----------------------------------------------------------------------------------------- *)
(* Low-Low Critical Trip Evaluation: MotorTemp *)
IF (MAX(rMotorTemp_AnodeArm_degC, rMotorTemp_CathodeArm_degC) <= rAlarm_MotorTemp_Lim_LL) AND NOT rAlarm_MotorTemp_Shelved THEN
    rAlarm_MotorTemp_Timer_LL := rAlarm_MotorTemp_Timer_LL + rSampleTime_s;
    IF rAlarm_MotorTemp_Timer_LL >= rAlarm_MotorTemp_Debounce_s THEN
        bAlarm_MotorTemp_Active_LL := TRUE;
    END_IF;
ELSIF MAX(rMotorTemp_AnodeArm_degC, rMotorTemp_CathodeArm_degC) >= (rAlarm_MotorTemp_Lim_LL + rAlarm_MotorTemp_Deadband) THEN
    rAlarm_MotorTemp_Timer_LL := 0.0;
    bAlarm_MotorTemp_Active_LL := FALSE;
    bAlarm_MotorTemp_Ack_LL := FALSE;
END_IF;

(* Low Advisory Warning Evaluation: MotorTemp *)
IF (MAX(rMotorTemp_AnodeArm_degC, rMotorTemp_CathodeArm_degC) <= rAlarm_MotorTemp_Lim_L) AND (MAX(rMotorTemp_AnodeArm_degC, rMotorTemp_CathodeArm_degC) > rAlarm_MotorTemp_Lim_LL) AND NOT rAlarm_MotorTemp_Shelved THEN
    rAlarm_MotorTemp_Timer_L := rAlarm_MotorTemp_Timer_L + rSampleTime_s;
    IF rAlarm_MotorTemp_Timer_L >= rAlarm_MotorTemp_Debounce_s THEN
        bAlarm_MotorTemp_Active_L := TRUE;
    END_IF;
ELSIF MAX(rMotorTemp_AnodeArm_degC, rMotorTemp_CathodeArm_degC) >= (rAlarm_MotorTemp_Lim_L + rAlarm_MotorTemp_Deadband) THEN
    rAlarm_MotorTemp_Timer_L := 0.0;
    bAlarm_MotorTemp_Active_L := FALSE;
    bAlarm_MotorTemp_Ack_L := FALSE;
END_IF;

(* High Advisory Warning Evaluation: MotorTemp *)
IF (MAX(rMotorTemp_AnodeArm_degC, rMotorTemp_CathodeArm_degC) >= rAlarm_MotorTemp_Lim_H) AND (MAX(rMotorTemp_AnodeArm_degC, rMotorTemp_CathodeArm_degC) < rAlarm_MotorTemp_Lim_HH) AND NOT rAlarm_MotorTemp_Shelved THEN
    rAlarm_MotorTemp_Timer_H := rAlarm_MotorTemp_Timer_H + rSampleTime_s;
    IF rAlarm_MotorTemp_Timer_H >= rAlarm_MotorTemp_Debounce_s THEN
        bAlarm_MotorTemp_Active_H := TRUE;
    END_IF;
ELSIF MAX(rMotorTemp_AnodeArm_degC, rMotorTemp_CathodeArm_degC) <= (rAlarm_MotorTemp_Lim_H - rAlarm_MotorTemp_Deadband) THEN
    rAlarm_MotorTemp_Timer_H := 0.0;
    bAlarm_MotorTemp_Active_H := FALSE;
    bAlarm_MotorTemp_Ack_H := FALSE;
END_IF;

(* High-High Critical Trip Evaluation: MotorTemp *)
IF (MAX(rMotorTemp_AnodeArm_degC, rMotorTemp_CathodeArm_degC) >= rAlarm_MotorTemp_Lim_HH) AND NOT rAlarm_MotorTemp_Shelved THEN
    rAlarm_MotorTemp_Timer_HH := rAlarm_MotorTemp_Timer_HH + rSampleTime_s;
    IF rAlarm_MotorTemp_Timer_HH >= rAlarm_MotorTemp_Debounce_s THEN
        bAlarm_MotorTemp_Active_HH := TRUE;
    END_IF;
ELSIF MAX(rMotorTemp_AnodeArm_degC, rMotorTemp_CathodeArm_degC) <= (rAlarm_MotorTemp_Lim_HH - rAlarm_MotorTemp_Deadband) THEN
    rAlarm_MotorTemp_Timer_HH := 0.0;
    bAlarm_MotorTemp_Active_HH := FALSE;
    bAlarm_MotorTemp_Ack_HH := FALSE;
END_IF;

IF bCmd_Reset THEN
    bAlarm_MotorTemp_Ack_LL := TRUE;
    bAlarm_MotorTemp_Ack_L := TRUE;
    bAlarm_MotorTemp_Ack_H := TRUE;
    bAlarm_MotorTemp_Ack_HH := TRUE;
END_IF;

(* Aggregate into Master Fault & Warning Flags *)
IF bAlarm_MotorTemp_Active_LL OR bAlarm_MotorTemp_Active_HH THEN
    bStatus_FaultActive := TRUE;
END_IF;
IF bAlarm_MotorTemp_Active_L OR bAlarm_MotorTemp_Active_H THEN
    bStatus_WarningActive := TRUE;
END_IF;

(* ----------------------------------------------------------------------------------------- *)
(* PROCESS ALARM GROUP: VACUUMLEVEL — Vacuum Suction Gripper Pressure [mbar] *)
(* ----------------------------------------------------------------------------------------- *)
(* Low-Low Critical Trip Evaluation: VacuumLevel *)
IF (MAX(rVacuumLevel_AnodeArm_mbar, rVacuumLevel_CathodeArm_mbar) <= rAlarm_VacuumLevel_Lim_LL) AND NOT rAlarm_VacuumLevel_Shelved THEN
    rAlarm_VacuumLevel_Timer_LL := rAlarm_VacuumLevel_Timer_LL + rSampleTime_s;
    IF rAlarm_VacuumLevel_Timer_LL >= rAlarm_VacuumLevel_Debounce_s THEN
        bAlarm_VacuumLevel_Active_LL := TRUE;
    END_IF;
ELSIF MAX(rVacuumLevel_AnodeArm_mbar, rVacuumLevel_CathodeArm_mbar) >= (rAlarm_VacuumLevel_Lim_LL + rAlarm_VacuumLevel_Deadband) THEN
    rAlarm_VacuumLevel_Timer_LL := 0.0;
    bAlarm_VacuumLevel_Active_LL := FALSE;
    bAlarm_VacuumLevel_Ack_LL := FALSE;
END_IF;

(* Low Advisory Warning Evaluation: VacuumLevel *)
IF (MAX(rVacuumLevel_AnodeArm_mbar, rVacuumLevel_CathodeArm_mbar) <= rAlarm_VacuumLevel_Lim_L) AND (MAX(rVacuumLevel_AnodeArm_mbar, rVacuumLevel_CathodeArm_mbar) > rAlarm_VacuumLevel_Lim_LL) AND NOT rAlarm_VacuumLevel_Shelved THEN
    rAlarm_VacuumLevel_Timer_L := rAlarm_VacuumLevel_Timer_L + rSampleTime_s;
    IF rAlarm_VacuumLevel_Timer_L >= rAlarm_VacuumLevel_Debounce_s THEN
        bAlarm_VacuumLevel_Active_L := TRUE;
    END_IF;
ELSIF MAX(rVacuumLevel_AnodeArm_mbar, rVacuumLevel_CathodeArm_mbar) >= (rAlarm_VacuumLevel_Lim_L + rAlarm_VacuumLevel_Deadband) THEN
    rAlarm_VacuumLevel_Timer_L := 0.0;
    bAlarm_VacuumLevel_Active_L := FALSE;
    bAlarm_VacuumLevel_Ack_L := FALSE;
END_IF;

(* High Advisory Warning Evaluation: VacuumLevel *)
IF (MAX(rVacuumLevel_AnodeArm_mbar, rVacuumLevel_CathodeArm_mbar) >= rAlarm_VacuumLevel_Lim_H) AND (MAX(rVacuumLevel_AnodeArm_mbar, rVacuumLevel_CathodeArm_mbar) < rAlarm_VacuumLevel_Lim_HH) AND NOT rAlarm_VacuumLevel_Shelved THEN
    rAlarm_VacuumLevel_Timer_H := rAlarm_VacuumLevel_Timer_H + rSampleTime_s;
    IF rAlarm_VacuumLevel_Timer_H >= rAlarm_VacuumLevel_Debounce_s THEN
        bAlarm_VacuumLevel_Active_H := TRUE;
    END_IF;
ELSIF MAX(rVacuumLevel_AnodeArm_mbar, rVacuumLevel_CathodeArm_mbar) <= (rAlarm_VacuumLevel_Lim_H - rAlarm_VacuumLevel_Deadband) THEN
    rAlarm_VacuumLevel_Timer_H := 0.0;
    bAlarm_VacuumLevel_Active_H := FALSE;
    bAlarm_VacuumLevel_Ack_H := FALSE;
END_IF;

(* High-High Critical Trip Evaluation: VacuumLevel *)
IF (MAX(rVacuumLevel_AnodeArm_mbar, rVacuumLevel_CathodeArm_mbar) >= rAlarm_VacuumLevel_Lim_HH) AND NOT rAlarm_VacuumLevel_Shelved THEN
    rAlarm_VacuumLevel_Timer_HH := rAlarm_VacuumLevel_Timer_HH + rSampleTime_s;
    IF rAlarm_VacuumLevel_Timer_HH >= rAlarm_VacuumLevel_Debounce_s THEN
        bAlarm_VacuumLevel_Active_HH := TRUE;
    END_IF;
ELSIF MAX(rVacuumLevel_AnodeArm_mbar, rVacuumLevel_CathodeArm_mbar) <= (rAlarm_VacuumLevel_Lim_HH - rAlarm_VacuumLevel_Deadband) THEN
    rAlarm_VacuumLevel_Timer_HH := 0.0;
    bAlarm_VacuumLevel_Active_HH := FALSE;
    bAlarm_VacuumLevel_Ack_HH := FALSE;
END_IF;

IF bCmd_Reset THEN
    bAlarm_VacuumLevel_Ack_LL := TRUE;
    bAlarm_VacuumLevel_Ack_L := TRUE;
    bAlarm_VacuumLevel_Ack_H := TRUE;
    bAlarm_VacuumLevel_Ack_HH := TRUE;
END_IF;

(* Aggregate into Master Fault & Warning Flags *)
IF bAlarm_VacuumLevel_Active_LL OR bAlarm_VacuumLevel_Active_HH THEN
    bStatus_FaultActive := TRUE;
END_IF;
IF bAlarm_VacuumLevel_Active_L OR bAlarm_VacuumLevel_Active_H THEN
    bStatus_WarningActive := TRUE;
END_IF;

(* ========================================================================================= *)
(* PHASE 6: SAFETY INSTRUMENTED SYSTEM (SIS / SIF) ISO 13849-1 CATEGORY 4 / PL e INTERLOCKS  *)
(*          Dual-Channel Cross-Monitoring, Discrepancy Timers, EDM Feedback & Safe Shutdown   *)
(* ========================================================================================= *)

(* Step 6.1: Dual-Channel Emergency Stop Pushbutton Cross-Monitoring *)
IF (bSafety_EStop_ChA XOR bSafety_EStop_ChB) THEN
    rSafety_EStop_DiscrepTimer_s := rSafety_EStop_DiscrepTimer_s + rSampleTime_s;
    IF rSafety_EStop_DiscrepTimer_s >= 0.100 THEN
        bSafety_EStop_DiscrepFault := TRUE;
        bSafety_Tripped_Latched := TRUE;
    END_IF;
ELSE
    rSafety_EStop_DiscrepTimer_s := 0.0;
END_IF;
IF (NOT bSafety_EStop_ChA) OR (NOT bSafety_EStop_ChB) THEN
    bSafety_Tripped_Latched := TRUE; (* Immediate E-Stop Actuation *)
END_IF;

(* Step 6.2: Dual-Channel Optical Safety Light Curtain (OSSD1 / OSSD2) Cross-Monitoring *)
IF (bSafety_LightCurtain_OSSD1 XOR bSafety_LightCurtain_OSSD2) THEN
    rSafety_LightCurtain_DiscrepTimer_s := rSafety_LightCurtain_DiscrepTimer_s + rSampleTime_s;
    IF rSafety_LightCurtain_DiscrepTimer_s >= 0.050 THEN
        bSafety_LightCurtain_DiscrepFault := TRUE;
        bSafety_Tripped_Latched := TRUE;
    END_IF;
ELSE
    rSafety_LightCurtain_DiscrepTimer_s := 0.0;
END_IF;
IF (NOT bSafety_LightCurtain_OSSD1) OR (NOT bSafety_LightCurtain_OSSD2) THEN
    bSafety_Tripped_Latched := TRUE; (* Safety Light Curtain Beam Interruption *)
END_IF;

(* Step 6.3: Dual-Channel Enclosure Access Maintenance Guard Door Interlock *)
IF (bSafety_GuardDoor_ChA XOR bSafety_GuardDoor_ChB) THEN
    rSafety_GuardDoor_DiscrepTimer_s := rSafety_GuardDoor_DiscrepTimer_s + rSampleTime_s;
    IF rSafety_GuardDoor_DiscrepTimer_s >= 0.100 THEN
        bSafety_GuardDoor_DiscrepFault := TRUE;
        bSafety_Tripped_Latched := TRUE;
    END_IF;
ELSE
    rSafety_GuardDoor_DiscrepTimer_s := 0.0;
END_IF;
IF (NOT bSafety_GuardDoor_ChA) OR (NOT bSafety_GuardDoor_ChB) THEN
    bSafety_Tripped_Latched := TRUE; (* Enclosure Guard Door Opened *)
END_IF;

(* Step 6.4: External Device Monitoring (EDM) for Safety Contactors & Valves *)
(* Pneumatic Dump Valve Spool Feedback EDM *)
IF bCmd_SafetyPneumaticDump_Energize AND NOT bSafety_PneumaticDump_EDM THEN
    rSafety_PneumaticDump_EDMTimer_s := rSafety_PneumaticDump_EDMTimer_s + rSampleTime_s;
    IF rSafety_PneumaticDump_EDMTimer_s >= 0.300 THEN
        bSafety_PneumaticDump_EDMFault := TRUE;
        bSafety_Tripped_Latched := TRUE;
    END_IF;
ELSE
    rSafety_PneumaticDump_EDMTimer_s := 0.0;
END_IF;

(* Linear Motor Safe Torque Off (STO) Diagnostic EDM *)
IF bCmd_ServoSTO_Permissive AND NOT bSafety_ServoSTO_EDM THEN
    rSafety_ServoSTO_EDMTimer_s := rSafety_ServoSTO_EDMTimer_s + rSampleTime_s;
    IF rSafety_ServoSTO_EDMTimer_s >= 0.250 THEN
        bSafety_ServoSTO_EDMFault := TRUE;
        bSafety_Tripped_Latched := TRUE;
    END_IF;
ELSE
    rSafety_ServoSTO_EDMTimer_s := 0.0;
END_IF;

(* Ultrasonic Power Safety Isolation Relay Diagnostic EDM *)
IF bCmd_UltrasonicSafetyCutoff_Release AND NOT bSafety_UltrasonicCutoff_EDM THEN
    rSafety_UltrasonicEDMTimer_s := rSafety_UltrasonicEDMTimer_s + rSampleTime_s;
    IF rSafety_UltrasonicEDMTimer_s >= 0.250 THEN
        bSafety_UltrasonicEDMFault := TRUE;
        bSafety_Tripped_Latched := TRUE;
    END_IF;
ELSE
    rSafety_UltrasonicEDMTimer_s := 0.0;
END_IF;

(* Step 6.5: Master Safety Shutdown Permissives & Manual Reset Latch *)
IF bSafety_Tripped_Latched OR bSafety_EStop_DiscrepFault OR bSafety_LightCurtain_DiscrepFault OR
   bSafety_GuardDoor_DiscrepFault OR bSafety_PneumaticDump_EDMFault OR bSafety_ServoSTO_EDMFault OR
   bSafety_UltrasonicEDMFault OR (NOT bSafety_Circuit_Healthy) THEN
    bCmd_SafetyPneumaticDump_Energize := FALSE; (* Dump compressed air *)
    bCmd_ServoSTO_Permissive := FALSE;          (* Drop torque on all direct-drive motors *)
    bCmd_UltrasonicSafetyCutoff_Release := FALSE; (* De-energize high-voltage generator *)
    bSafety_ManualReset_Required := TRUE;
    IF (iFSM_State <> 14) AND (iFSM_State <> 15) THEN
        iFSM_State := 14; (* Emergency Abort State *)
    END_IF;
ELSE
    bCmd_SafetyPneumaticDump_Energize := TRUE;
    bCmd_ServoSTO_Permissive := TRUE;
    bCmd_UltrasonicSafetyCutoff_Release := TRUE;
END_IF;

(* Manual HMI Reset Interlock Clearance *)
IF bSafety_ManualReset_Required AND bCmd_Reset THEN
    IF bSafety_EStop_ChA AND bSafety_EStop_ChB AND
       bSafety_LightCurtain_OSSD1 AND bSafety_LightCurtain_OSSD2 AND
       bSafety_GuardDoor_ChA AND bSafety_GuardDoor_ChB AND
       bSafety_Circuit_Healthy THEN
        bSafety_Tripped_Latched := FALSE;
        bSafety_EStop_DiscrepFault := FALSE;
        bSafety_LightCurtain_DiscrepFault := FALSE;
        bSafety_GuardDoor_DiscrepFault := FALSE;
        bSafety_PneumaticDump_EDMFault := FALSE;
        bSafety_ServoSTO_EDMFault := FALSE;
        bSafety_UltrasonicEDMFault := FALSE;
        bSafety_ManualReset_Required := FALSE;
    END_IF;
END_IF;

(* ========================================================================================= *)
(* PHASE 7: ROLLING 50-CELL STATISTICAL PROCESS CONTROL (SPC) CAPABILITY ENGINE              *)
(*          Continuous Circular Buffer Management, Mean, Variance, StdDev, Cp & Cpk Indices  *)
(* ========================================================================================= *)

(* Trigger Quality Sample Acquisition upon Single Finished Cell Verification (Sub-State 7) *)
IF (iFSM_State = 6) AND (iFSM_ExecSubState = 7) AND (rFSM_SubStateTimer_s < rSampleTime_s * 1.5) THEN
    (* --- Update Circular Buffer: Thickness --- *)
    rSPC_Thickness_LSL := rTargetStackThickness_mm - 0.250;
    rSPC_Thickness_USL := rTargetStackThickness_mm + 0.250;
    CASE iSPC_Thickness_Index OF
        1: rSPC_Thickness_Buf_01 := rAct_VotedStackHeight_mm;
        2: rSPC_Thickness_Buf_02 := rAct_VotedStackHeight_mm;
        3: rSPC_Thickness_Buf_03 := rAct_VotedStackHeight_mm;
        4: rSPC_Thickness_Buf_04 := rAct_VotedStackHeight_mm;
        5: rSPC_Thickness_Buf_05 := rAct_VotedStackHeight_mm;
        6: rSPC_Thickness_Buf_06 := rAct_VotedStackHeight_mm;
        7: rSPC_Thickness_Buf_07 := rAct_VotedStackHeight_mm;
        8: rSPC_Thickness_Buf_08 := rAct_VotedStackHeight_mm;
        9: rSPC_Thickness_Buf_09 := rAct_VotedStackHeight_mm;
        10: rSPC_Thickness_Buf_10 := rAct_VotedStackHeight_mm;
        11: rSPC_Thickness_Buf_11 := rAct_VotedStackHeight_mm;
        12: rSPC_Thickness_Buf_12 := rAct_VotedStackHeight_mm;
        13: rSPC_Thickness_Buf_13 := rAct_VotedStackHeight_mm;
        14: rSPC_Thickness_Buf_14 := rAct_VotedStackHeight_mm;
        15: rSPC_Thickness_Buf_15 := rAct_VotedStackHeight_mm;
        16: rSPC_Thickness_Buf_16 := rAct_VotedStackHeight_mm;
        17: rSPC_Thickness_Buf_17 := rAct_VotedStackHeight_mm;
        18: rSPC_Thickness_Buf_18 := rAct_VotedStackHeight_mm;
        19: rSPC_Thickness_Buf_19 := rAct_VotedStackHeight_mm;
        20: rSPC_Thickness_Buf_20 := rAct_VotedStackHeight_mm;
        21: rSPC_Thickness_Buf_21 := rAct_VotedStackHeight_mm;
        22: rSPC_Thickness_Buf_22 := rAct_VotedStackHeight_mm;
        23: rSPC_Thickness_Buf_23 := rAct_VotedStackHeight_mm;
        24: rSPC_Thickness_Buf_24 := rAct_VotedStackHeight_mm;
        25: rSPC_Thickness_Buf_25 := rAct_VotedStackHeight_mm;
        26: rSPC_Thickness_Buf_26 := rAct_VotedStackHeight_mm;
        27: rSPC_Thickness_Buf_27 := rAct_VotedStackHeight_mm;
        28: rSPC_Thickness_Buf_28 := rAct_VotedStackHeight_mm;
        29: rSPC_Thickness_Buf_29 := rAct_VotedStackHeight_mm;
        30: rSPC_Thickness_Buf_30 := rAct_VotedStackHeight_mm;
        31: rSPC_Thickness_Buf_31 := rAct_VotedStackHeight_mm;
        32: rSPC_Thickness_Buf_32 := rAct_VotedStackHeight_mm;
        33: rSPC_Thickness_Buf_33 := rAct_VotedStackHeight_mm;
        34: rSPC_Thickness_Buf_34 := rAct_VotedStackHeight_mm;
        35: rSPC_Thickness_Buf_35 := rAct_VotedStackHeight_mm;
        36: rSPC_Thickness_Buf_36 := rAct_VotedStackHeight_mm;
        37: rSPC_Thickness_Buf_37 := rAct_VotedStackHeight_mm;
        38: rSPC_Thickness_Buf_38 := rAct_VotedStackHeight_mm;
        39: rSPC_Thickness_Buf_39 := rAct_VotedStackHeight_mm;
        40: rSPC_Thickness_Buf_40 := rAct_VotedStackHeight_mm;
        41: rSPC_Thickness_Buf_41 := rAct_VotedStackHeight_mm;
        42: rSPC_Thickness_Buf_42 := rAct_VotedStackHeight_mm;
        43: rSPC_Thickness_Buf_43 := rAct_VotedStackHeight_mm;
        44: rSPC_Thickness_Buf_44 := rAct_VotedStackHeight_mm;
        45: rSPC_Thickness_Buf_45 := rAct_VotedStackHeight_mm;
        46: rSPC_Thickness_Buf_46 := rAct_VotedStackHeight_mm;
        47: rSPC_Thickness_Buf_47 := rAct_VotedStackHeight_mm;
        48: rSPC_Thickness_Buf_48 := rAct_VotedStackHeight_mm;
        49: rSPC_Thickness_Buf_49 := rAct_VotedStackHeight_mm;
        50: rSPC_Thickness_Buf_50 := rAct_VotedStackHeight_mm;
    END_CASE;
    iSPC_Thickness_Index := (iSPC_Thickness_Index MOD 50) + 1;
    iSPC_Thickness_Count := MIN(50, iSPC_Thickness_Count + 1);

    (* Compute Sample Mean mu *)
    rSPC_Thickness_Sum := 
        rSPC_Thickness_Buf_01 + rSPC_Thickness_Buf_02 + rSPC_Thickness_Buf_03 + rSPC_Thickness_Buf_04 + rSPC_Thickness_Buf_05 + rSPC_Thickness_Buf_06 + rSPC_Thickness_Buf_07 + rSPC_Thickness_Buf_08 + rSPC_Thickness_Buf_09 + rSPC_Thickness_Buf_10 + rSPC_Thickness_Buf_11 + rSPC_Thickness_Buf_12 + rSPC_Thickness_Buf_13 + rSPC_Thickness_Buf_14 + rSPC_Thickness_Buf_15 + rSPC_Thickness_Buf_16 + rSPC_Thickness_Buf_17 + rSPC_Thickness_Buf_18 + rSPC_Thickness_Buf_19 + rSPC_Thickness_Buf_20 + rSPC_Thickness_Buf_21 + rSPC_Thickness_Buf_22 + rSPC_Thickness_Buf_23 + rSPC_Thickness_Buf_24 + rSPC_Thickness_Buf_25 + rSPC_Thickness_Buf_26 + rSPC_Thickness_Buf_27 + rSPC_Thickness_Buf_28 + rSPC_Thickness_Buf_29 + rSPC_Thickness_Buf_30 + rSPC_Thickness_Buf_31 + rSPC_Thickness_Buf_32 + rSPC_Thickness_Buf_33 + rSPC_Thickness_Buf_34 + rSPC_Thickness_Buf_35 + rSPC_Thickness_Buf_36 + rSPC_Thickness_Buf_37 + rSPC_Thickness_Buf_38 + rSPC_Thickness_Buf_39 + rSPC_Thickness_Buf_40 + rSPC_Thickness_Buf_41 + rSPC_Thickness_Buf_42 + rSPC_Thickness_Buf_43 + rSPC_Thickness_Buf_44 + rSPC_Thickness_Buf_45 + rSPC_Thickness_Buf_46 + rSPC_Thickness_Buf_47 + rSPC_Thickness_Buf_48 + rSPC_Thickness_Buf_49 + rSPC_Thickness_Buf_50;
    IF iSPC_Thickness_Count >= 5 THEN
        rSPC_Thickness_Mean := rSPC_Thickness_Sum / REAL(iSPC_Thickness_Count);
        (* Compute Sample Variance sigma^2 *)
        rSPC_Thickness_SumSq := 0.0;
        IF 1 <= iSPC_Thickness_Count THEN
            rSPC_Thickness_SumSq := rSPC_Thickness_SumSq + ((rSPC_Thickness_Buf_01 - rSPC_Thickness_Mean) * (rSPC_Thickness_Buf_01 - rSPC_Thickness_Mean));
        END_IF;
        IF 2 <= iSPC_Thickness_Count THEN
            rSPC_Thickness_SumSq := rSPC_Thickness_SumSq + ((rSPC_Thickness_Buf_02 - rSPC_Thickness_Mean) * (rSPC_Thickness_Buf_02 - rSPC_Thickness_Mean));
        END_IF;
        IF 3 <= iSPC_Thickness_Count THEN
            rSPC_Thickness_SumSq := rSPC_Thickness_SumSq + ((rSPC_Thickness_Buf_03 - rSPC_Thickness_Mean) * (rSPC_Thickness_Buf_03 - rSPC_Thickness_Mean));
        END_IF;
        IF 4 <= iSPC_Thickness_Count THEN
            rSPC_Thickness_SumSq := rSPC_Thickness_SumSq + ((rSPC_Thickness_Buf_04 - rSPC_Thickness_Mean) * (rSPC_Thickness_Buf_04 - rSPC_Thickness_Mean));
        END_IF;
        IF 5 <= iSPC_Thickness_Count THEN
            rSPC_Thickness_SumSq := rSPC_Thickness_SumSq + ((rSPC_Thickness_Buf_05 - rSPC_Thickness_Mean) * (rSPC_Thickness_Buf_05 - rSPC_Thickness_Mean));
        END_IF;
        IF 6 <= iSPC_Thickness_Count THEN
            rSPC_Thickness_SumSq := rSPC_Thickness_SumSq + ((rSPC_Thickness_Buf_06 - rSPC_Thickness_Mean) * (rSPC_Thickness_Buf_06 - rSPC_Thickness_Mean));
        END_IF;
        IF 7 <= iSPC_Thickness_Count THEN
            rSPC_Thickness_SumSq := rSPC_Thickness_SumSq + ((rSPC_Thickness_Buf_07 - rSPC_Thickness_Mean) * (rSPC_Thickness_Buf_07 - rSPC_Thickness_Mean));
        END_IF;
        IF 8 <= iSPC_Thickness_Count THEN
            rSPC_Thickness_SumSq := rSPC_Thickness_SumSq + ((rSPC_Thickness_Buf_08 - rSPC_Thickness_Mean) * (rSPC_Thickness_Buf_08 - rSPC_Thickness_Mean));
        END_IF;
        IF 9 <= iSPC_Thickness_Count THEN
            rSPC_Thickness_SumSq := rSPC_Thickness_SumSq + ((rSPC_Thickness_Buf_09 - rSPC_Thickness_Mean) * (rSPC_Thickness_Buf_09 - rSPC_Thickness_Mean));
        END_IF;
        IF 10 <= iSPC_Thickness_Count THEN
            rSPC_Thickness_SumSq := rSPC_Thickness_SumSq + ((rSPC_Thickness_Buf_10 - rSPC_Thickness_Mean) * (rSPC_Thickness_Buf_10 - rSPC_Thickness_Mean));
        END_IF;
        IF 11 <= iSPC_Thickness_Count THEN
            rSPC_Thickness_SumSq := rSPC_Thickness_SumSq + ((rSPC_Thickness_Buf_11 - rSPC_Thickness_Mean) * (rSPC_Thickness_Buf_11 - rSPC_Thickness_Mean));
        END_IF;
        IF 12 <= iSPC_Thickness_Count THEN
            rSPC_Thickness_SumSq := rSPC_Thickness_SumSq + ((rSPC_Thickness_Buf_12 - rSPC_Thickness_Mean) * (rSPC_Thickness_Buf_12 - rSPC_Thickness_Mean));
        END_IF;
        IF 13 <= iSPC_Thickness_Count THEN
            rSPC_Thickness_SumSq := rSPC_Thickness_SumSq + ((rSPC_Thickness_Buf_13 - rSPC_Thickness_Mean) * (rSPC_Thickness_Buf_13 - rSPC_Thickness_Mean));
        END_IF;
        IF 14 <= iSPC_Thickness_Count THEN
            rSPC_Thickness_SumSq := rSPC_Thickness_SumSq + ((rSPC_Thickness_Buf_14 - rSPC_Thickness_Mean) * (rSPC_Thickness_Buf_14 - rSPC_Thickness_Mean));
        END_IF;
        IF 15 <= iSPC_Thickness_Count THEN
            rSPC_Thickness_SumSq := rSPC_Thickness_SumSq + ((rSPC_Thickness_Buf_15 - rSPC_Thickness_Mean) * (rSPC_Thickness_Buf_15 - rSPC_Thickness_Mean));
        END_IF;
        IF 16 <= iSPC_Thickness_Count THEN
            rSPC_Thickness_SumSq := rSPC_Thickness_SumSq + ((rSPC_Thickness_Buf_16 - rSPC_Thickness_Mean) * (rSPC_Thickness_Buf_16 - rSPC_Thickness_Mean));
        END_IF;
        IF 17 <= iSPC_Thickness_Count THEN
            rSPC_Thickness_SumSq := rSPC_Thickness_SumSq + ((rSPC_Thickness_Buf_17 - rSPC_Thickness_Mean) * (rSPC_Thickness_Buf_17 - rSPC_Thickness_Mean));
        END_IF;
        IF 18 <= iSPC_Thickness_Count THEN
            rSPC_Thickness_SumSq := rSPC_Thickness_SumSq + ((rSPC_Thickness_Buf_18 - rSPC_Thickness_Mean) * (rSPC_Thickness_Buf_18 - rSPC_Thickness_Mean));
        END_IF;
        IF 19 <= iSPC_Thickness_Count THEN
            rSPC_Thickness_SumSq := rSPC_Thickness_SumSq + ((rSPC_Thickness_Buf_19 - rSPC_Thickness_Mean) * (rSPC_Thickness_Buf_19 - rSPC_Thickness_Mean));
        END_IF;
        IF 20 <= iSPC_Thickness_Count THEN
            rSPC_Thickness_SumSq := rSPC_Thickness_SumSq + ((rSPC_Thickness_Buf_20 - rSPC_Thickness_Mean) * (rSPC_Thickness_Buf_20 - rSPC_Thickness_Mean));
        END_IF;
        IF 21 <= iSPC_Thickness_Count THEN
            rSPC_Thickness_SumSq := rSPC_Thickness_SumSq + ((rSPC_Thickness_Buf_21 - rSPC_Thickness_Mean) * (rSPC_Thickness_Buf_21 - rSPC_Thickness_Mean));
        END_IF;
        IF 22 <= iSPC_Thickness_Count THEN
            rSPC_Thickness_SumSq := rSPC_Thickness_SumSq + ((rSPC_Thickness_Buf_22 - rSPC_Thickness_Mean) * (rSPC_Thickness_Buf_22 - rSPC_Thickness_Mean));
        END_IF;
        IF 23 <= iSPC_Thickness_Count THEN
            rSPC_Thickness_SumSq := rSPC_Thickness_SumSq + ((rSPC_Thickness_Buf_23 - rSPC_Thickness_Mean) * (rSPC_Thickness_Buf_23 - rSPC_Thickness_Mean));
        END_IF;
        IF 24 <= iSPC_Thickness_Count THEN
            rSPC_Thickness_SumSq := rSPC_Thickness_SumSq + ((rSPC_Thickness_Buf_24 - rSPC_Thickness_Mean) * (rSPC_Thickness_Buf_24 - rSPC_Thickness_Mean));
        END_IF;
        IF 25 <= iSPC_Thickness_Count THEN
            rSPC_Thickness_SumSq := rSPC_Thickness_SumSq + ((rSPC_Thickness_Buf_25 - rSPC_Thickness_Mean) * (rSPC_Thickness_Buf_25 - rSPC_Thickness_Mean));
        END_IF;
        IF 26 <= iSPC_Thickness_Count THEN
            rSPC_Thickness_SumSq := rSPC_Thickness_SumSq + ((rSPC_Thickness_Buf_26 - rSPC_Thickness_Mean) * (rSPC_Thickness_Buf_26 - rSPC_Thickness_Mean));
        END_IF;
        IF 27 <= iSPC_Thickness_Count THEN
            rSPC_Thickness_SumSq := rSPC_Thickness_SumSq + ((rSPC_Thickness_Buf_27 - rSPC_Thickness_Mean) * (rSPC_Thickness_Buf_27 - rSPC_Thickness_Mean));
        END_IF;
        IF 28 <= iSPC_Thickness_Count THEN
            rSPC_Thickness_SumSq := rSPC_Thickness_SumSq + ((rSPC_Thickness_Buf_28 - rSPC_Thickness_Mean) * (rSPC_Thickness_Buf_28 - rSPC_Thickness_Mean));
        END_IF;
        IF 29 <= iSPC_Thickness_Count THEN
            rSPC_Thickness_SumSq := rSPC_Thickness_SumSq + ((rSPC_Thickness_Buf_29 - rSPC_Thickness_Mean) * (rSPC_Thickness_Buf_29 - rSPC_Thickness_Mean));
        END_IF;
        IF 30 <= iSPC_Thickness_Count THEN
            rSPC_Thickness_SumSq := rSPC_Thickness_SumSq + ((rSPC_Thickness_Buf_30 - rSPC_Thickness_Mean) * (rSPC_Thickness_Buf_30 - rSPC_Thickness_Mean));
        END_IF;
        IF 31 <= iSPC_Thickness_Count THEN
            rSPC_Thickness_SumSq := rSPC_Thickness_SumSq + ((rSPC_Thickness_Buf_31 - rSPC_Thickness_Mean) * (rSPC_Thickness_Buf_31 - rSPC_Thickness_Mean));
        END_IF;
        IF 32 <= iSPC_Thickness_Count THEN
            rSPC_Thickness_SumSq := rSPC_Thickness_SumSq + ((rSPC_Thickness_Buf_32 - rSPC_Thickness_Mean) * (rSPC_Thickness_Buf_32 - rSPC_Thickness_Mean));
        END_IF;
        IF 33 <= iSPC_Thickness_Count THEN
            rSPC_Thickness_SumSq := rSPC_Thickness_SumSq + ((rSPC_Thickness_Buf_33 - rSPC_Thickness_Mean) * (rSPC_Thickness_Buf_33 - rSPC_Thickness_Mean));
        END_IF;
        IF 34 <= iSPC_Thickness_Count THEN
            rSPC_Thickness_SumSq := rSPC_Thickness_SumSq + ((rSPC_Thickness_Buf_34 - rSPC_Thickness_Mean) * (rSPC_Thickness_Buf_34 - rSPC_Thickness_Mean));
        END_IF;
        IF 35 <= iSPC_Thickness_Count THEN
            rSPC_Thickness_SumSq := rSPC_Thickness_SumSq + ((rSPC_Thickness_Buf_35 - rSPC_Thickness_Mean) * (rSPC_Thickness_Buf_35 - rSPC_Thickness_Mean));
        END_IF;
        IF 36 <= iSPC_Thickness_Count THEN
            rSPC_Thickness_SumSq := rSPC_Thickness_SumSq + ((rSPC_Thickness_Buf_36 - rSPC_Thickness_Mean) * (rSPC_Thickness_Buf_36 - rSPC_Thickness_Mean));
        END_IF;
        IF 37 <= iSPC_Thickness_Count THEN
            rSPC_Thickness_SumSq := rSPC_Thickness_SumSq + ((rSPC_Thickness_Buf_37 - rSPC_Thickness_Mean) * (rSPC_Thickness_Buf_37 - rSPC_Thickness_Mean));
        END_IF;
        IF 38 <= iSPC_Thickness_Count THEN
            rSPC_Thickness_SumSq := rSPC_Thickness_SumSq + ((rSPC_Thickness_Buf_38 - rSPC_Thickness_Mean) * (rSPC_Thickness_Buf_38 - rSPC_Thickness_Mean));
        END_IF;
        IF 39 <= iSPC_Thickness_Count THEN
            rSPC_Thickness_SumSq := rSPC_Thickness_SumSq + ((rSPC_Thickness_Buf_39 - rSPC_Thickness_Mean) * (rSPC_Thickness_Buf_39 - rSPC_Thickness_Mean));
        END_IF;
        IF 40 <= iSPC_Thickness_Count THEN
            rSPC_Thickness_SumSq := rSPC_Thickness_SumSq + ((rSPC_Thickness_Buf_40 - rSPC_Thickness_Mean) * (rSPC_Thickness_Buf_40 - rSPC_Thickness_Mean));
        END_IF;
        IF 41 <= iSPC_Thickness_Count THEN
            rSPC_Thickness_SumSq := rSPC_Thickness_SumSq + ((rSPC_Thickness_Buf_41 - rSPC_Thickness_Mean) * (rSPC_Thickness_Buf_41 - rSPC_Thickness_Mean));
        END_IF;
        IF 42 <= iSPC_Thickness_Count THEN
            rSPC_Thickness_SumSq := rSPC_Thickness_SumSq + ((rSPC_Thickness_Buf_42 - rSPC_Thickness_Mean) * (rSPC_Thickness_Buf_42 - rSPC_Thickness_Mean));
        END_IF;
        IF 43 <= iSPC_Thickness_Count THEN
            rSPC_Thickness_SumSq := rSPC_Thickness_SumSq + ((rSPC_Thickness_Buf_43 - rSPC_Thickness_Mean) * (rSPC_Thickness_Buf_43 - rSPC_Thickness_Mean));
        END_IF;
        IF 44 <= iSPC_Thickness_Count THEN
            rSPC_Thickness_SumSq := rSPC_Thickness_SumSq + ((rSPC_Thickness_Buf_44 - rSPC_Thickness_Mean) * (rSPC_Thickness_Buf_44 - rSPC_Thickness_Mean));
        END_IF;
        IF 45 <= iSPC_Thickness_Count THEN
            rSPC_Thickness_SumSq := rSPC_Thickness_SumSq + ((rSPC_Thickness_Buf_45 - rSPC_Thickness_Mean) * (rSPC_Thickness_Buf_45 - rSPC_Thickness_Mean));
        END_IF;
        IF 46 <= iSPC_Thickness_Count THEN
            rSPC_Thickness_SumSq := rSPC_Thickness_SumSq + ((rSPC_Thickness_Buf_46 - rSPC_Thickness_Mean) * (rSPC_Thickness_Buf_46 - rSPC_Thickness_Mean));
        END_IF;
        IF 47 <= iSPC_Thickness_Count THEN
            rSPC_Thickness_SumSq := rSPC_Thickness_SumSq + ((rSPC_Thickness_Buf_47 - rSPC_Thickness_Mean) * (rSPC_Thickness_Buf_47 - rSPC_Thickness_Mean));
        END_IF;
        IF 48 <= iSPC_Thickness_Count THEN
            rSPC_Thickness_SumSq := rSPC_Thickness_SumSq + ((rSPC_Thickness_Buf_48 - rSPC_Thickness_Mean) * (rSPC_Thickness_Buf_48 - rSPC_Thickness_Mean));
        END_IF;
        IF 49 <= iSPC_Thickness_Count THEN
            rSPC_Thickness_SumSq := rSPC_Thickness_SumSq + ((rSPC_Thickness_Buf_49 - rSPC_Thickness_Mean) * (rSPC_Thickness_Buf_49 - rSPC_Thickness_Mean));
        END_IF;
        IF 50 <= iSPC_Thickness_Count THEN
            rSPC_Thickness_SumSq := rSPC_Thickness_SumSq + ((rSPC_Thickness_Buf_50 - rSPC_Thickness_Mean) * (rSPC_Thickness_Buf_50 - rSPC_Thickness_Mean));
        END_IF;
        rSPC_Thickness_Variance := rSPC_Thickness_SumSq / REAL(iSPC_Thickness_Count - 1);
        rSPC_Thickness_StdDev := SQRT(MAX(0.000001, rSPC_Thickness_Variance));
        (* Process Capability Cp and Cpk *)
        rSPC_Thickness_Cp := (rSPC_Thickness_USL - rSPC_Thickness_LSL) / (6.0 * rSPC_Thickness_StdDev);
        rSPC_Thickness_Cpk := MIN((rSPC_Thickness_USL - rSPC_Thickness_Mean) / (3.0 * rSPC_Thickness_StdDev), (rSPC_Thickness_Mean - rSPC_Thickness_LSL) / (3.0 * rSPC_Thickness_StdDev));
    ELSE
        rSPC_Thickness_Mean := rAct_VotedStackHeight_mm;
        rSPC_Thickness_StdDev := 0.001;
        rSPC_Thickness_Cp := 1.33;
        rSPC_Thickness_Cpk := 1.33;
    END_IF;
    rSPC_Cpk_Thickness := rSPC_Thickness_Cpk;

    (* --- Update Circular Buffer: Overhang --- *)
    rSPC_Overhang_LSL := 450.0;
    rSPC_Overhang_USL := 1250.0;
    CASE iSPC_Overhang_Index OF
        1: rSPC_Overhang_Buf_01 := rAct_OverhangMargin_Anode_um;
        2: rSPC_Overhang_Buf_02 := rAct_OverhangMargin_Anode_um;
        3: rSPC_Overhang_Buf_03 := rAct_OverhangMargin_Anode_um;
        4: rSPC_Overhang_Buf_04 := rAct_OverhangMargin_Anode_um;
        5: rSPC_Overhang_Buf_05 := rAct_OverhangMargin_Anode_um;
        6: rSPC_Overhang_Buf_06 := rAct_OverhangMargin_Anode_um;
        7: rSPC_Overhang_Buf_07 := rAct_OverhangMargin_Anode_um;
        8: rSPC_Overhang_Buf_08 := rAct_OverhangMargin_Anode_um;
        9: rSPC_Overhang_Buf_09 := rAct_OverhangMargin_Anode_um;
        10: rSPC_Overhang_Buf_10 := rAct_OverhangMargin_Anode_um;
        11: rSPC_Overhang_Buf_11 := rAct_OverhangMargin_Anode_um;
        12: rSPC_Overhang_Buf_12 := rAct_OverhangMargin_Anode_um;
        13: rSPC_Overhang_Buf_13 := rAct_OverhangMargin_Anode_um;
        14: rSPC_Overhang_Buf_14 := rAct_OverhangMargin_Anode_um;
        15: rSPC_Overhang_Buf_15 := rAct_OverhangMargin_Anode_um;
        16: rSPC_Overhang_Buf_16 := rAct_OverhangMargin_Anode_um;
        17: rSPC_Overhang_Buf_17 := rAct_OverhangMargin_Anode_um;
        18: rSPC_Overhang_Buf_18 := rAct_OverhangMargin_Anode_um;
        19: rSPC_Overhang_Buf_19 := rAct_OverhangMargin_Anode_um;
        20: rSPC_Overhang_Buf_20 := rAct_OverhangMargin_Anode_um;
        21: rSPC_Overhang_Buf_21 := rAct_OverhangMargin_Anode_um;
        22: rSPC_Overhang_Buf_22 := rAct_OverhangMargin_Anode_um;
        23: rSPC_Overhang_Buf_23 := rAct_OverhangMargin_Anode_um;
        24: rSPC_Overhang_Buf_24 := rAct_OverhangMargin_Anode_um;
        25: rSPC_Overhang_Buf_25 := rAct_OverhangMargin_Anode_um;
        26: rSPC_Overhang_Buf_26 := rAct_OverhangMargin_Anode_um;
        27: rSPC_Overhang_Buf_27 := rAct_OverhangMargin_Anode_um;
        28: rSPC_Overhang_Buf_28 := rAct_OverhangMargin_Anode_um;
        29: rSPC_Overhang_Buf_29 := rAct_OverhangMargin_Anode_um;
        30: rSPC_Overhang_Buf_30 := rAct_OverhangMargin_Anode_um;
        31: rSPC_Overhang_Buf_31 := rAct_OverhangMargin_Anode_um;
        32: rSPC_Overhang_Buf_32 := rAct_OverhangMargin_Anode_um;
        33: rSPC_Overhang_Buf_33 := rAct_OverhangMargin_Anode_um;
        34: rSPC_Overhang_Buf_34 := rAct_OverhangMargin_Anode_um;
        35: rSPC_Overhang_Buf_35 := rAct_OverhangMargin_Anode_um;
        36: rSPC_Overhang_Buf_36 := rAct_OverhangMargin_Anode_um;
        37: rSPC_Overhang_Buf_37 := rAct_OverhangMargin_Anode_um;
        38: rSPC_Overhang_Buf_38 := rAct_OverhangMargin_Anode_um;
        39: rSPC_Overhang_Buf_39 := rAct_OverhangMargin_Anode_um;
        40: rSPC_Overhang_Buf_40 := rAct_OverhangMargin_Anode_um;
        41: rSPC_Overhang_Buf_41 := rAct_OverhangMargin_Anode_um;
        42: rSPC_Overhang_Buf_42 := rAct_OverhangMargin_Anode_um;
        43: rSPC_Overhang_Buf_43 := rAct_OverhangMargin_Anode_um;
        44: rSPC_Overhang_Buf_44 := rAct_OverhangMargin_Anode_um;
        45: rSPC_Overhang_Buf_45 := rAct_OverhangMargin_Anode_um;
        46: rSPC_Overhang_Buf_46 := rAct_OverhangMargin_Anode_um;
        47: rSPC_Overhang_Buf_47 := rAct_OverhangMargin_Anode_um;
        48: rSPC_Overhang_Buf_48 := rAct_OverhangMargin_Anode_um;
        49: rSPC_Overhang_Buf_49 := rAct_OverhangMargin_Anode_um;
        50: rSPC_Overhang_Buf_50 := rAct_OverhangMargin_Anode_um;
    END_CASE;
    iSPC_Overhang_Index := (iSPC_Overhang_Index MOD 50) + 1;
    iSPC_Overhang_Count := MIN(50, iSPC_Overhang_Count + 1);

    (* Compute Sample Mean mu *)
    rSPC_Overhang_Sum := 
        rSPC_Overhang_Buf_01 + rSPC_Overhang_Buf_02 + rSPC_Overhang_Buf_03 + rSPC_Overhang_Buf_04 + rSPC_Overhang_Buf_05 + rSPC_Overhang_Buf_06 + rSPC_Overhang_Buf_07 + rSPC_Overhang_Buf_08 + rSPC_Overhang_Buf_09 + rSPC_Overhang_Buf_10 + rSPC_Overhang_Buf_11 + rSPC_Overhang_Buf_12 + rSPC_Overhang_Buf_13 + rSPC_Overhang_Buf_14 + rSPC_Overhang_Buf_15 + rSPC_Overhang_Buf_16 + rSPC_Overhang_Buf_17 + rSPC_Overhang_Buf_18 + rSPC_Overhang_Buf_19 + rSPC_Overhang_Buf_20 + rSPC_Overhang_Buf_21 + rSPC_Overhang_Buf_22 + rSPC_Overhang_Buf_23 + rSPC_Overhang_Buf_24 + rSPC_Overhang_Buf_25 + rSPC_Overhang_Buf_26 + rSPC_Overhang_Buf_27 + rSPC_Overhang_Buf_28 + rSPC_Overhang_Buf_29 + rSPC_Overhang_Buf_30 + rSPC_Overhang_Buf_31 + rSPC_Overhang_Buf_32 + rSPC_Overhang_Buf_33 + rSPC_Overhang_Buf_34 + rSPC_Overhang_Buf_35 + rSPC_Overhang_Buf_36 + rSPC_Overhang_Buf_37 + rSPC_Overhang_Buf_38 + rSPC_Overhang_Buf_39 + rSPC_Overhang_Buf_40 + rSPC_Overhang_Buf_41 + rSPC_Overhang_Buf_42 + rSPC_Overhang_Buf_43 + rSPC_Overhang_Buf_44 + rSPC_Overhang_Buf_45 + rSPC_Overhang_Buf_46 + rSPC_Overhang_Buf_47 + rSPC_Overhang_Buf_48 + rSPC_Overhang_Buf_49 + rSPC_Overhang_Buf_50;
    IF iSPC_Overhang_Count >= 5 THEN
        rSPC_Overhang_Mean := rSPC_Overhang_Sum / REAL(iSPC_Overhang_Count);
        (* Compute Sample Variance sigma^2 *)
        rSPC_Overhang_SumSq := 0.0;
        IF 1 <= iSPC_Overhang_Count THEN
            rSPC_Overhang_SumSq := rSPC_Overhang_SumSq + ((rSPC_Overhang_Buf_01 - rSPC_Overhang_Mean) * (rSPC_Overhang_Buf_01 - rSPC_Overhang_Mean));
        END_IF;
        IF 2 <= iSPC_Overhang_Count THEN
            rSPC_Overhang_SumSq := rSPC_Overhang_SumSq + ((rSPC_Overhang_Buf_02 - rSPC_Overhang_Mean) * (rSPC_Overhang_Buf_02 - rSPC_Overhang_Mean));
        END_IF;
        IF 3 <= iSPC_Overhang_Count THEN
            rSPC_Overhang_SumSq := rSPC_Overhang_SumSq + ((rSPC_Overhang_Buf_03 - rSPC_Overhang_Mean) * (rSPC_Overhang_Buf_03 - rSPC_Overhang_Mean));
        END_IF;
        IF 4 <= iSPC_Overhang_Count THEN
            rSPC_Overhang_SumSq := rSPC_Overhang_SumSq + ((rSPC_Overhang_Buf_04 - rSPC_Overhang_Mean) * (rSPC_Overhang_Buf_04 - rSPC_Overhang_Mean));
        END_IF;
        IF 5 <= iSPC_Overhang_Count THEN
            rSPC_Overhang_SumSq := rSPC_Overhang_SumSq + ((rSPC_Overhang_Buf_05 - rSPC_Overhang_Mean) * (rSPC_Overhang_Buf_05 - rSPC_Overhang_Mean));
        END_IF;
        IF 6 <= iSPC_Overhang_Count THEN
            rSPC_Overhang_SumSq := rSPC_Overhang_SumSq + ((rSPC_Overhang_Buf_06 - rSPC_Overhang_Mean) * (rSPC_Overhang_Buf_06 - rSPC_Overhang_Mean));
        END_IF;
        IF 7 <= iSPC_Overhang_Count THEN
            rSPC_Overhang_SumSq := rSPC_Overhang_SumSq + ((rSPC_Overhang_Buf_07 - rSPC_Overhang_Mean) * (rSPC_Overhang_Buf_07 - rSPC_Overhang_Mean));
        END_IF;
        IF 8 <= iSPC_Overhang_Count THEN
            rSPC_Overhang_SumSq := rSPC_Overhang_SumSq + ((rSPC_Overhang_Buf_08 - rSPC_Overhang_Mean) * (rSPC_Overhang_Buf_08 - rSPC_Overhang_Mean));
        END_IF;
        IF 9 <= iSPC_Overhang_Count THEN
            rSPC_Overhang_SumSq := rSPC_Overhang_SumSq + ((rSPC_Overhang_Buf_09 - rSPC_Overhang_Mean) * (rSPC_Overhang_Buf_09 - rSPC_Overhang_Mean));
        END_IF;
        IF 10 <= iSPC_Overhang_Count THEN
            rSPC_Overhang_SumSq := rSPC_Overhang_SumSq + ((rSPC_Overhang_Buf_10 - rSPC_Overhang_Mean) * (rSPC_Overhang_Buf_10 - rSPC_Overhang_Mean));
        END_IF;
        IF 11 <= iSPC_Overhang_Count THEN
            rSPC_Overhang_SumSq := rSPC_Overhang_SumSq + ((rSPC_Overhang_Buf_11 - rSPC_Overhang_Mean) * (rSPC_Overhang_Buf_11 - rSPC_Overhang_Mean));
        END_IF;
        IF 12 <= iSPC_Overhang_Count THEN
            rSPC_Overhang_SumSq := rSPC_Overhang_SumSq + ((rSPC_Overhang_Buf_12 - rSPC_Overhang_Mean) * (rSPC_Overhang_Buf_12 - rSPC_Overhang_Mean));
        END_IF;
        IF 13 <= iSPC_Overhang_Count THEN
            rSPC_Overhang_SumSq := rSPC_Overhang_SumSq + ((rSPC_Overhang_Buf_13 - rSPC_Overhang_Mean) * (rSPC_Overhang_Buf_13 - rSPC_Overhang_Mean));
        END_IF;
        IF 14 <= iSPC_Overhang_Count THEN
            rSPC_Overhang_SumSq := rSPC_Overhang_SumSq + ((rSPC_Overhang_Buf_14 - rSPC_Overhang_Mean) * (rSPC_Overhang_Buf_14 - rSPC_Overhang_Mean));
        END_IF;
        IF 15 <= iSPC_Overhang_Count THEN
            rSPC_Overhang_SumSq := rSPC_Overhang_SumSq + ((rSPC_Overhang_Buf_15 - rSPC_Overhang_Mean) * (rSPC_Overhang_Buf_15 - rSPC_Overhang_Mean));
        END_IF;
        IF 16 <= iSPC_Overhang_Count THEN
            rSPC_Overhang_SumSq := rSPC_Overhang_SumSq + ((rSPC_Overhang_Buf_16 - rSPC_Overhang_Mean) * (rSPC_Overhang_Buf_16 - rSPC_Overhang_Mean));
        END_IF;
        IF 17 <= iSPC_Overhang_Count THEN
            rSPC_Overhang_SumSq := rSPC_Overhang_SumSq + ((rSPC_Overhang_Buf_17 - rSPC_Overhang_Mean) * (rSPC_Overhang_Buf_17 - rSPC_Overhang_Mean));
        END_IF;
        IF 18 <= iSPC_Overhang_Count THEN
            rSPC_Overhang_SumSq := rSPC_Overhang_SumSq + ((rSPC_Overhang_Buf_18 - rSPC_Overhang_Mean) * (rSPC_Overhang_Buf_18 - rSPC_Overhang_Mean));
        END_IF;
        IF 19 <= iSPC_Overhang_Count THEN
            rSPC_Overhang_SumSq := rSPC_Overhang_SumSq + ((rSPC_Overhang_Buf_19 - rSPC_Overhang_Mean) * (rSPC_Overhang_Buf_19 - rSPC_Overhang_Mean));
        END_IF;
        IF 20 <= iSPC_Overhang_Count THEN
            rSPC_Overhang_SumSq := rSPC_Overhang_SumSq + ((rSPC_Overhang_Buf_20 - rSPC_Overhang_Mean) * (rSPC_Overhang_Buf_20 - rSPC_Overhang_Mean));
        END_IF;
        IF 21 <= iSPC_Overhang_Count THEN
            rSPC_Overhang_SumSq := rSPC_Overhang_SumSq + ((rSPC_Overhang_Buf_21 - rSPC_Overhang_Mean) * (rSPC_Overhang_Buf_21 - rSPC_Overhang_Mean));
        END_IF;
        IF 22 <= iSPC_Overhang_Count THEN
            rSPC_Overhang_SumSq := rSPC_Overhang_SumSq + ((rSPC_Overhang_Buf_22 - rSPC_Overhang_Mean) * (rSPC_Overhang_Buf_22 - rSPC_Overhang_Mean));
        END_IF;
        IF 23 <= iSPC_Overhang_Count THEN
            rSPC_Overhang_SumSq := rSPC_Overhang_SumSq + ((rSPC_Overhang_Buf_23 - rSPC_Overhang_Mean) * (rSPC_Overhang_Buf_23 - rSPC_Overhang_Mean));
        END_IF;
        IF 24 <= iSPC_Overhang_Count THEN
            rSPC_Overhang_SumSq := rSPC_Overhang_SumSq + ((rSPC_Overhang_Buf_24 - rSPC_Overhang_Mean) * (rSPC_Overhang_Buf_24 - rSPC_Overhang_Mean));
        END_IF;
        IF 25 <= iSPC_Overhang_Count THEN
            rSPC_Overhang_SumSq := rSPC_Overhang_SumSq + ((rSPC_Overhang_Buf_25 - rSPC_Overhang_Mean) * (rSPC_Overhang_Buf_25 - rSPC_Overhang_Mean));
        END_IF;
        IF 26 <= iSPC_Overhang_Count THEN
            rSPC_Overhang_SumSq := rSPC_Overhang_SumSq + ((rSPC_Overhang_Buf_26 - rSPC_Overhang_Mean) * (rSPC_Overhang_Buf_26 - rSPC_Overhang_Mean));
        END_IF;
        IF 27 <= iSPC_Overhang_Count THEN
            rSPC_Overhang_SumSq := rSPC_Overhang_SumSq + ((rSPC_Overhang_Buf_27 - rSPC_Overhang_Mean) * (rSPC_Overhang_Buf_27 - rSPC_Overhang_Mean));
        END_IF;
        IF 28 <= iSPC_Overhang_Count THEN
            rSPC_Overhang_SumSq := rSPC_Overhang_SumSq + ((rSPC_Overhang_Buf_28 - rSPC_Overhang_Mean) * (rSPC_Overhang_Buf_28 - rSPC_Overhang_Mean));
        END_IF;
        IF 29 <= iSPC_Overhang_Count THEN
            rSPC_Overhang_SumSq := rSPC_Overhang_SumSq + ((rSPC_Overhang_Buf_29 - rSPC_Overhang_Mean) * (rSPC_Overhang_Buf_29 - rSPC_Overhang_Mean));
        END_IF;
        IF 30 <= iSPC_Overhang_Count THEN
            rSPC_Overhang_SumSq := rSPC_Overhang_SumSq + ((rSPC_Overhang_Buf_30 - rSPC_Overhang_Mean) * (rSPC_Overhang_Buf_30 - rSPC_Overhang_Mean));
        END_IF;
        IF 31 <= iSPC_Overhang_Count THEN
            rSPC_Overhang_SumSq := rSPC_Overhang_SumSq + ((rSPC_Overhang_Buf_31 - rSPC_Overhang_Mean) * (rSPC_Overhang_Buf_31 - rSPC_Overhang_Mean));
        END_IF;
        IF 32 <= iSPC_Overhang_Count THEN
            rSPC_Overhang_SumSq := rSPC_Overhang_SumSq + ((rSPC_Overhang_Buf_32 - rSPC_Overhang_Mean) * (rSPC_Overhang_Buf_32 - rSPC_Overhang_Mean));
        END_IF;
        IF 33 <= iSPC_Overhang_Count THEN
            rSPC_Overhang_SumSq := rSPC_Overhang_SumSq + ((rSPC_Overhang_Buf_33 - rSPC_Overhang_Mean) * (rSPC_Overhang_Buf_33 - rSPC_Overhang_Mean));
        END_IF;
        IF 34 <= iSPC_Overhang_Count THEN
            rSPC_Overhang_SumSq := rSPC_Overhang_SumSq + ((rSPC_Overhang_Buf_34 - rSPC_Overhang_Mean) * (rSPC_Overhang_Buf_34 - rSPC_Overhang_Mean));
        END_IF;
        IF 35 <= iSPC_Overhang_Count THEN
            rSPC_Overhang_SumSq := rSPC_Overhang_SumSq + ((rSPC_Overhang_Buf_35 - rSPC_Overhang_Mean) * (rSPC_Overhang_Buf_35 - rSPC_Overhang_Mean));
        END_IF;
        IF 36 <= iSPC_Overhang_Count THEN
            rSPC_Overhang_SumSq := rSPC_Overhang_SumSq + ((rSPC_Overhang_Buf_36 - rSPC_Overhang_Mean) * (rSPC_Overhang_Buf_36 - rSPC_Overhang_Mean));
        END_IF;
        IF 37 <= iSPC_Overhang_Count THEN
            rSPC_Overhang_SumSq := rSPC_Overhang_SumSq + ((rSPC_Overhang_Buf_37 - rSPC_Overhang_Mean) * (rSPC_Overhang_Buf_37 - rSPC_Overhang_Mean));
        END_IF;
        IF 38 <= iSPC_Overhang_Count THEN
            rSPC_Overhang_SumSq := rSPC_Overhang_SumSq + ((rSPC_Overhang_Buf_38 - rSPC_Overhang_Mean) * (rSPC_Overhang_Buf_38 - rSPC_Overhang_Mean));
        END_IF;
        IF 39 <= iSPC_Overhang_Count THEN
            rSPC_Overhang_SumSq := rSPC_Overhang_SumSq + ((rSPC_Overhang_Buf_39 - rSPC_Overhang_Mean) * (rSPC_Overhang_Buf_39 - rSPC_Overhang_Mean));
        END_IF;
        IF 40 <= iSPC_Overhang_Count THEN
            rSPC_Overhang_SumSq := rSPC_Overhang_SumSq + ((rSPC_Overhang_Buf_40 - rSPC_Overhang_Mean) * (rSPC_Overhang_Buf_40 - rSPC_Overhang_Mean));
        END_IF;
        IF 41 <= iSPC_Overhang_Count THEN
            rSPC_Overhang_SumSq := rSPC_Overhang_SumSq + ((rSPC_Overhang_Buf_41 - rSPC_Overhang_Mean) * (rSPC_Overhang_Buf_41 - rSPC_Overhang_Mean));
        END_IF;
        IF 42 <= iSPC_Overhang_Count THEN
            rSPC_Overhang_SumSq := rSPC_Overhang_SumSq + ((rSPC_Overhang_Buf_42 - rSPC_Overhang_Mean) * (rSPC_Overhang_Buf_42 - rSPC_Overhang_Mean));
        END_IF;
        IF 43 <= iSPC_Overhang_Count THEN
            rSPC_Overhang_SumSq := rSPC_Overhang_SumSq + ((rSPC_Overhang_Buf_43 - rSPC_Overhang_Mean) * (rSPC_Overhang_Buf_43 - rSPC_Overhang_Mean));
        END_IF;
        IF 44 <= iSPC_Overhang_Count THEN
            rSPC_Overhang_SumSq := rSPC_Overhang_SumSq + ((rSPC_Overhang_Buf_44 - rSPC_Overhang_Mean) * (rSPC_Overhang_Buf_44 - rSPC_Overhang_Mean));
        END_IF;
        IF 45 <= iSPC_Overhang_Count THEN
            rSPC_Overhang_SumSq := rSPC_Overhang_SumSq + ((rSPC_Overhang_Buf_45 - rSPC_Overhang_Mean) * (rSPC_Overhang_Buf_45 - rSPC_Overhang_Mean));
        END_IF;
        IF 46 <= iSPC_Overhang_Count THEN
            rSPC_Overhang_SumSq := rSPC_Overhang_SumSq + ((rSPC_Overhang_Buf_46 - rSPC_Overhang_Mean) * (rSPC_Overhang_Buf_46 - rSPC_Overhang_Mean));
        END_IF;
        IF 47 <= iSPC_Overhang_Count THEN
            rSPC_Overhang_SumSq := rSPC_Overhang_SumSq + ((rSPC_Overhang_Buf_47 - rSPC_Overhang_Mean) * (rSPC_Overhang_Buf_47 - rSPC_Overhang_Mean));
        END_IF;
        IF 48 <= iSPC_Overhang_Count THEN
            rSPC_Overhang_SumSq := rSPC_Overhang_SumSq + ((rSPC_Overhang_Buf_48 - rSPC_Overhang_Mean) * (rSPC_Overhang_Buf_48 - rSPC_Overhang_Mean));
        END_IF;
        IF 49 <= iSPC_Overhang_Count THEN
            rSPC_Overhang_SumSq := rSPC_Overhang_SumSq + ((rSPC_Overhang_Buf_49 - rSPC_Overhang_Mean) * (rSPC_Overhang_Buf_49 - rSPC_Overhang_Mean));
        END_IF;
        IF 50 <= iSPC_Overhang_Count THEN
            rSPC_Overhang_SumSq := rSPC_Overhang_SumSq + ((rSPC_Overhang_Buf_50 - rSPC_Overhang_Mean) * (rSPC_Overhang_Buf_50 - rSPC_Overhang_Mean));
        END_IF;
        rSPC_Overhang_Variance := rSPC_Overhang_SumSq / REAL(iSPC_Overhang_Count - 1);
        rSPC_Overhang_StdDev := SQRT(MAX(0.000001, rSPC_Overhang_Variance));
        (* Process Capability Cp and Cpk *)
        rSPC_Overhang_Cp := (rSPC_Overhang_USL - rSPC_Overhang_LSL) / (6.0 * rSPC_Overhang_StdDev);
        rSPC_Overhang_Cpk := MIN((rSPC_Overhang_USL - rSPC_Overhang_Mean) / (3.0 * rSPC_Overhang_StdDev), (rSPC_Overhang_Mean - rSPC_Overhang_LSL) / (3.0 * rSPC_Overhang_StdDev));
    ELSE
        rSPC_Overhang_Mean := rAct_OverhangMargin_Anode_um;
        rSPC_Overhang_StdDev := 0.001;
        rSPC_Overhang_Cp := 1.33;
        rSPC_Overhang_Cpk := 1.33;
    END_IF;
    rSPC_Cpk_Overhang := rSPC_Overhang_Cpk;

    (* --- Update Circular Buffer: Tension --- *)
    rSPC_Tension_LSL := rTargetSeparatorTension_N - 0.65;
    rSPC_Tension_USL := rTargetSeparatorTension_N + 0.65;
    CASE iSPC_Tension_Index OF
        1: rSPC_Tension_Buf_01 := rAct_VotedSeparatorTension_N;
        2: rSPC_Tension_Buf_02 := rAct_VotedSeparatorTension_N;
        3: rSPC_Tension_Buf_03 := rAct_VotedSeparatorTension_N;
        4: rSPC_Tension_Buf_04 := rAct_VotedSeparatorTension_N;
        5: rSPC_Tension_Buf_05 := rAct_VotedSeparatorTension_N;
        6: rSPC_Tension_Buf_06 := rAct_VotedSeparatorTension_N;
        7: rSPC_Tension_Buf_07 := rAct_VotedSeparatorTension_N;
        8: rSPC_Tension_Buf_08 := rAct_VotedSeparatorTension_N;
        9: rSPC_Tension_Buf_09 := rAct_VotedSeparatorTension_N;
        10: rSPC_Tension_Buf_10 := rAct_VotedSeparatorTension_N;
        11: rSPC_Tension_Buf_11 := rAct_VotedSeparatorTension_N;
        12: rSPC_Tension_Buf_12 := rAct_VotedSeparatorTension_N;
        13: rSPC_Tension_Buf_13 := rAct_VotedSeparatorTension_N;
        14: rSPC_Tension_Buf_14 := rAct_VotedSeparatorTension_N;
        15: rSPC_Tension_Buf_15 := rAct_VotedSeparatorTension_N;
        16: rSPC_Tension_Buf_16 := rAct_VotedSeparatorTension_N;
        17: rSPC_Tension_Buf_17 := rAct_VotedSeparatorTension_N;
        18: rSPC_Tension_Buf_18 := rAct_VotedSeparatorTension_N;
        19: rSPC_Tension_Buf_19 := rAct_VotedSeparatorTension_N;
        20: rSPC_Tension_Buf_20 := rAct_VotedSeparatorTension_N;
        21: rSPC_Tension_Buf_21 := rAct_VotedSeparatorTension_N;
        22: rSPC_Tension_Buf_22 := rAct_VotedSeparatorTension_N;
        23: rSPC_Tension_Buf_23 := rAct_VotedSeparatorTension_N;
        24: rSPC_Tension_Buf_24 := rAct_VotedSeparatorTension_N;
        25: rSPC_Tension_Buf_25 := rAct_VotedSeparatorTension_N;
        26: rSPC_Tension_Buf_26 := rAct_VotedSeparatorTension_N;
        27: rSPC_Tension_Buf_27 := rAct_VotedSeparatorTension_N;
        28: rSPC_Tension_Buf_28 := rAct_VotedSeparatorTension_N;
        29: rSPC_Tension_Buf_29 := rAct_VotedSeparatorTension_N;
        30: rSPC_Tension_Buf_30 := rAct_VotedSeparatorTension_N;
        31: rSPC_Tension_Buf_31 := rAct_VotedSeparatorTension_N;
        32: rSPC_Tension_Buf_32 := rAct_VotedSeparatorTension_N;
        33: rSPC_Tension_Buf_33 := rAct_VotedSeparatorTension_N;
        34: rSPC_Tension_Buf_34 := rAct_VotedSeparatorTension_N;
        35: rSPC_Tension_Buf_35 := rAct_VotedSeparatorTension_N;
        36: rSPC_Tension_Buf_36 := rAct_VotedSeparatorTension_N;
        37: rSPC_Tension_Buf_37 := rAct_VotedSeparatorTension_N;
        38: rSPC_Tension_Buf_38 := rAct_VotedSeparatorTension_N;
        39: rSPC_Tension_Buf_39 := rAct_VotedSeparatorTension_N;
        40: rSPC_Tension_Buf_40 := rAct_VotedSeparatorTension_N;
        41: rSPC_Tension_Buf_41 := rAct_VotedSeparatorTension_N;
        42: rSPC_Tension_Buf_42 := rAct_VotedSeparatorTension_N;
        43: rSPC_Tension_Buf_43 := rAct_VotedSeparatorTension_N;
        44: rSPC_Tension_Buf_44 := rAct_VotedSeparatorTension_N;
        45: rSPC_Tension_Buf_45 := rAct_VotedSeparatorTension_N;
        46: rSPC_Tension_Buf_46 := rAct_VotedSeparatorTension_N;
        47: rSPC_Tension_Buf_47 := rAct_VotedSeparatorTension_N;
        48: rSPC_Tension_Buf_48 := rAct_VotedSeparatorTension_N;
        49: rSPC_Tension_Buf_49 := rAct_VotedSeparatorTension_N;
        50: rSPC_Tension_Buf_50 := rAct_VotedSeparatorTension_N;
    END_CASE;
    iSPC_Tension_Index := (iSPC_Tension_Index MOD 50) + 1;
    iSPC_Tension_Count := MIN(50, iSPC_Tension_Count + 1);

    (* Compute Sample Mean mu *)
    rSPC_Tension_Sum := 
        rSPC_Tension_Buf_01 + rSPC_Tension_Buf_02 + rSPC_Tension_Buf_03 + rSPC_Tension_Buf_04 + rSPC_Tension_Buf_05 + rSPC_Tension_Buf_06 + rSPC_Tension_Buf_07 + rSPC_Tension_Buf_08 + rSPC_Tension_Buf_09 + rSPC_Tension_Buf_10 + rSPC_Tension_Buf_11 + rSPC_Tension_Buf_12 + rSPC_Tension_Buf_13 + rSPC_Tension_Buf_14 + rSPC_Tension_Buf_15 + rSPC_Tension_Buf_16 + rSPC_Tension_Buf_17 + rSPC_Tension_Buf_18 + rSPC_Tension_Buf_19 + rSPC_Tension_Buf_20 + rSPC_Tension_Buf_21 + rSPC_Tension_Buf_22 + rSPC_Tension_Buf_23 + rSPC_Tension_Buf_24 + rSPC_Tension_Buf_25 + rSPC_Tension_Buf_26 + rSPC_Tension_Buf_27 + rSPC_Tension_Buf_28 + rSPC_Tension_Buf_29 + rSPC_Tension_Buf_30 + rSPC_Tension_Buf_31 + rSPC_Tension_Buf_32 + rSPC_Tension_Buf_33 + rSPC_Tension_Buf_34 + rSPC_Tension_Buf_35 + rSPC_Tension_Buf_36 + rSPC_Tension_Buf_37 + rSPC_Tension_Buf_38 + rSPC_Tension_Buf_39 + rSPC_Tension_Buf_40 + rSPC_Tension_Buf_41 + rSPC_Tension_Buf_42 + rSPC_Tension_Buf_43 + rSPC_Tension_Buf_44 + rSPC_Tension_Buf_45 + rSPC_Tension_Buf_46 + rSPC_Tension_Buf_47 + rSPC_Tension_Buf_48 + rSPC_Tension_Buf_49 + rSPC_Tension_Buf_50;
    IF iSPC_Tension_Count >= 5 THEN
        rSPC_Tension_Mean := rSPC_Tension_Sum / REAL(iSPC_Tension_Count);
        (* Compute Sample Variance sigma^2 *)
        rSPC_Tension_SumSq := 0.0;
        IF 1 <= iSPC_Tension_Count THEN
            rSPC_Tension_SumSq := rSPC_Tension_SumSq + ((rSPC_Tension_Buf_01 - rSPC_Tension_Mean) * (rSPC_Tension_Buf_01 - rSPC_Tension_Mean));
        END_IF;
        IF 2 <= iSPC_Tension_Count THEN
            rSPC_Tension_SumSq := rSPC_Tension_SumSq + ((rSPC_Tension_Buf_02 - rSPC_Tension_Mean) * (rSPC_Tension_Buf_02 - rSPC_Tension_Mean));
        END_IF;
        IF 3 <= iSPC_Tension_Count THEN
            rSPC_Tension_SumSq := rSPC_Tension_SumSq + ((rSPC_Tension_Buf_03 - rSPC_Tension_Mean) * (rSPC_Tension_Buf_03 - rSPC_Tension_Mean));
        END_IF;
        IF 4 <= iSPC_Tension_Count THEN
            rSPC_Tension_SumSq := rSPC_Tension_SumSq + ((rSPC_Tension_Buf_04 - rSPC_Tension_Mean) * (rSPC_Tension_Buf_04 - rSPC_Tension_Mean));
        END_IF;
        IF 5 <= iSPC_Tension_Count THEN
            rSPC_Tension_SumSq := rSPC_Tension_SumSq + ((rSPC_Tension_Buf_05 - rSPC_Tension_Mean) * (rSPC_Tension_Buf_05 - rSPC_Tension_Mean));
        END_IF;
        IF 6 <= iSPC_Tension_Count THEN
            rSPC_Tension_SumSq := rSPC_Tension_SumSq + ((rSPC_Tension_Buf_06 - rSPC_Tension_Mean) * (rSPC_Tension_Buf_06 - rSPC_Tension_Mean));
        END_IF;
        IF 7 <= iSPC_Tension_Count THEN
            rSPC_Tension_SumSq := rSPC_Tension_SumSq + ((rSPC_Tension_Buf_07 - rSPC_Tension_Mean) * (rSPC_Tension_Buf_07 - rSPC_Tension_Mean));
        END_IF;
        IF 8 <= iSPC_Tension_Count THEN
            rSPC_Tension_SumSq := rSPC_Tension_SumSq + ((rSPC_Tension_Buf_08 - rSPC_Tension_Mean) * (rSPC_Tension_Buf_08 - rSPC_Tension_Mean));
        END_IF;
        IF 9 <= iSPC_Tension_Count THEN
            rSPC_Tension_SumSq := rSPC_Tension_SumSq + ((rSPC_Tension_Buf_09 - rSPC_Tension_Mean) * (rSPC_Tension_Buf_09 - rSPC_Tension_Mean));
        END_IF;
        IF 10 <= iSPC_Tension_Count THEN
            rSPC_Tension_SumSq := rSPC_Tension_SumSq + ((rSPC_Tension_Buf_10 - rSPC_Tension_Mean) * (rSPC_Tension_Buf_10 - rSPC_Tension_Mean));
        END_IF;
        IF 11 <= iSPC_Tension_Count THEN
            rSPC_Tension_SumSq := rSPC_Tension_SumSq + ((rSPC_Tension_Buf_11 - rSPC_Tension_Mean) * (rSPC_Tension_Buf_11 - rSPC_Tension_Mean));
        END_IF;
        IF 12 <= iSPC_Tension_Count THEN
            rSPC_Tension_SumSq := rSPC_Tension_SumSq + ((rSPC_Tension_Buf_12 - rSPC_Tension_Mean) * (rSPC_Tension_Buf_12 - rSPC_Tension_Mean));
        END_IF;
        IF 13 <= iSPC_Tension_Count THEN
            rSPC_Tension_SumSq := rSPC_Tension_SumSq + ((rSPC_Tension_Buf_13 - rSPC_Tension_Mean) * (rSPC_Tension_Buf_13 - rSPC_Tension_Mean));
        END_IF;
        IF 14 <= iSPC_Tension_Count THEN
            rSPC_Tension_SumSq := rSPC_Tension_SumSq + ((rSPC_Tension_Buf_14 - rSPC_Tension_Mean) * (rSPC_Tension_Buf_14 - rSPC_Tension_Mean));
        END_IF;
        IF 15 <= iSPC_Tension_Count THEN
            rSPC_Tension_SumSq := rSPC_Tension_SumSq + ((rSPC_Tension_Buf_15 - rSPC_Tension_Mean) * (rSPC_Tension_Buf_15 - rSPC_Tension_Mean));
        END_IF;
        IF 16 <= iSPC_Tension_Count THEN
            rSPC_Tension_SumSq := rSPC_Tension_SumSq + ((rSPC_Tension_Buf_16 - rSPC_Tension_Mean) * (rSPC_Tension_Buf_16 - rSPC_Tension_Mean));
        END_IF;
        IF 17 <= iSPC_Tension_Count THEN
            rSPC_Tension_SumSq := rSPC_Tension_SumSq + ((rSPC_Tension_Buf_17 - rSPC_Tension_Mean) * (rSPC_Tension_Buf_17 - rSPC_Tension_Mean));
        END_IF;
        IF 18 <= iSPC_Tension_Count THEN
            rSPC_Tension_SumSq := rSPC_Tension_SumSq + ((rSPC_Tension_Buf_18 - rSPC_Tension_Mean) * (rSPC_Tension_Buf_18 - rSPC_Tension_Mean));
        END_IF;
        IF 19 <= iSPC_Tension_Count THEN
            rSPC_Tension_SumSq := rSPC_Tension_SumSq + ((rSPC_Tension_Buf_19 - rSPC_Tension_Mean) * (rSPC_Tension_Buf_19 - rSPC_Tension_Mean));
        END_IF;
        IF 20 <= iSPC_Tension_Count THEN
            rSPC_Tension_SumSq := rSPC_Tension_SumSq + ((rSPC_Tension_Buf_20 - rSPC_Tension_Mean) * (rSPC_Tension_Buf_20 - rSPC_Tension_Mean));
        END_IF;
        IF 21 <= iSPC_Tension_Count THEN
            rSPC_Tension_SumSq := rSPC_Tension_SumSq + ((rSPC_Tension_Buf_21 - rSPC_Tension_Mean) * (rSPC_Tension_Buf_21 - rSPC_Tension_Mean));
        END_IF;
        IF 22 <= iSPC_Tension_Count THEN
            rSPC_Tension_SumSq := rSPC_Tension_SumSq + ((rSPC_Tension_Buf_22 - rSPC_Tension_Mean) * (rSPC_Tension_Buf_22 - rSPC_Tension_Mean));
        END_IF;
        IF 23 <= iSPC_Tension_Count THEN
            rSPC_Tension_SumSq := rSPC_Tension_SumSq + ((rSPC_Tension_Buf_23 - rSPC_Tension_Mean) * (rSPC_Tension_Buf_23 - rSPC_Tension_Mean));
        END_IF;
        IF 24 <= iSPC_Tension_Count THEN
            rSPC_Tension_SumSq := rSPC_Tension_SumSq + ((rSPC_Tension_Buf_24 - rSPC_Tension_Mean) * (rSPC_Tension_Buf_24 - rSPC_Tension_Mean));
        END_IF;
        IF 25 <= iSPC_Tension_Count THEN
            rSPC_Tension_SumSq := rSPC_Tension_SumSq + ((rSPC_Tension_Buf_25 - rSPC_Tension_Mean) * (rSPC_Tension_Buf_25 - rSPC_Tension_Mean));
        END_IF;
        IF 26 <= iSPC_Tension_Count THEN
            rSPC_Tension_SumSq := rSPC_Tension_SumSq + ((rSPC_Tension_Buf_26 - rSPC_Tension_Mean) * (rSPC_Tension_Buf_26 - rSPC_Tension_Mean));
        END_IF;
        IF 27 <= iSPC_Tension_Count THEN
            rSPC_Tension_SumSq := rSPC_Tension_SumSq + ((rSPC_Tension_Buf_27 - rSPC_Tension_Mean) * (rSPC_Tension_Buf_27 - rSPC_Tension_Mean));
        END_IF;
        IF 28 <= iSPC_Tension_Count THEN
            rSPC_Tension_SumSq := rSPC_Tension_SumSq + ((rSPC_Tension_Buf_28 - rSPC_Tension_Mean) * (rSPC_Tension_Buf_28 - rSPC_Tension_Mean));
        END_IF;
        IF 29 <= iSPC_Tension_Count THEN
            rSPC_Tension_SumSq := rSPC_Tension_SumSq + ((rSPC_Tension_Buf_29 - rSPC_Tension_Mean) * (rSPC_Tension_Buf_29 - rSPC_Tension_Mean));
        END_IF;
        IF 30 <= iSPC_Tension_Count THEN
            rSPC_Tension_SumSq := rSPC_Tension_SumSq + ((rSPC_Tension_Buf_30 - rSPC_Tension_Mean) * (rSPC_Tension_Buf_30 - rSPC_Tension_Mean));
        END_IF;
        IF 31 <= iSPC_Tension_Count THEN
            rSPC_Tension_SumSq := rSPC_Tension_SumSq + ((rSPC_Tension_Buf_31 - rSPC_Tension_Mean) * (rSPC_Tension_Buf_31 - rSPC_Tension_Mean));
        END_IF;
        IF 32 <= iSPC_Tension_Count THEN
            rSPC_Tension_SumSq := rSPC_Tension_SumSq + ((rSPC_Tension_Buf_32 - rSPC_Tension_Mean) * (rSPC_Tension_Buf_32 - rSPC_Tension_Mean));
        END_IF;
        IF 33 <= iSPC_Tension_Count THEN
            rSPC_Tension_SumSq := rSPC_Tension_SumSq + ((rSPC_Tension_Buf_33 - rSPC_Tension_Mean) * (rSPC_Tension_Buf_33 - rSPC_Tension_Mean));
        END_IF;
        IF 34 <= iSPC_Tension_Count THEN
            rSPC_Tension_SumSq := rSPC_Tension_SumSq + ((rSPC_Tension_Buf_34 - rSPC_Tension_Mean) * (rSPC_Tension_Buf_34 - rSPC_Tension_Mean));
        END_IF;
        IF 35 <= iSPC_Tension_Count THEN
            rSPC_Tension_SumSq := rSPC_Tension_SumSq + ((rSPC_Tension_Buf_35 - rSPC_Tension_Mean) * (rSPC_Tension_Buf_35 - rSPC_Tension_Mean));
        END_IF;
        IF 36 <= iSPC_Tension_Count THEN
            rSPC_Tension_SumSq := rSPC_Tension_SumSq + ((rSPC_Tension_Buf_36 - rSPC_Tension_Mean) * (rSPC_Tension_Buf_36 - rSPC_Tension_Mean));
        END_IF;
        IF 37 <= iSPC_Tension_Count THEN
            rSPC_Tension_SumSq := rSPC_Tension_SumSq + ((rSPC_Tension_Buf_37 - rSPC_Tension_Mean) * (rSPC_Tension_Buf_37 - rSPC_Tension_Mean));
        END_IF;
        IF 38 <= iSPC_Tension_Count THEN
            rSPC_Tension_SumSq := rSPC_Tension_SumSq + ((rSPC_Tension_Buf_38 - rSPC_Tension_Mean) * (rSPC_Tension_Buf_38 - rSPC_Tension_Mean));
        END_IF;
        IF 39 <= iSPC_Tension_Count THEN
            rSPC_Tension_SumSq := rSPC_Tension_SumSq + ((rSPC_Tension_Buf_39 - rSPC_Tension_Mean) * (rSPC_Tension_Buf_39 - rSPC_Tension_Mean));
        END_IF;
        IF 40 <= iSPC_Tension_Count THEN
            rSPC_Tension_SumSq := rSPC_Tension_SumSq + ((rSPC_Tension_Buf_40 - rSPC_Tension_Mean) * (rSPC_Tension_Buf_40 - rSPC_Tension_Mean));
        END_IF;
        IF 41 <= iSPC_Tension_Count THEN
            rSPC_Tension_SumSq := rSPC_Tension_SumSq + ((rSPC_Tension_Buf_41 - rSPC_Tension_Mean) * (rSPC_Tension_Buf_41 - rSPC_Tension_Mean));
        END_IF;
        IF 42 <= iSPC_Tension_Count THEN
            rSPC_Tension_SumSq := rSPC_Tension_SumSq + ((rSPC_Tension_Buf_42 - rSPC_Tension_Mean) * (rSPC_Tension_Buf_42 - rSPC_Tension_Mean));
        END_IF;
        IF 43 <= iSPC_Tension_Count THEN
            rSPC_Tension_SumSq := rSPC_Tension_SumSq + ((rSPC_Tension_Buf_43 - rSPC_Tension_Mean) * (rSPC_Tension_Buf_43 - rSPC_Tension_Mean));
        END_IF;
        IF 44 <= iSPC_Tension_Count THEN
            rSPC_Tension_SumSq := rSPC_Tension_SumSq + ((rSPC_Tension_Buf_44 - rSPC_Tension_Mean) * (rSPC_Tension_Buf_44 - rSPC_Tension_Mean));
        END_IF;
        IF 45 <= iSPC_Tension_Count THEN
            rSPC_Tension_SumSq := rSPC_Tension_SumSq + ((rSPC_Tension_Buf_45 - rSPC_Tension_Mean) * (rSPC_Tension_Buf_45 - rSPC_Tension_Mean));
        END_IF;
        IF 46 <= iSPC_Tension_Count THEN
            rSPC_Tension_SumSq := rSPC_Tension_SumSq + ((rSPC_Tension_Buf_46 - rSPC_Tension_Mean) * (rSPC_Tension_Buf_46 - rSPC_Tension_Mean));
        END_IF;
        IF 47 <= iSPC_Tension_Count THEN
            rSPC_Tension_SumSq := rSPC_Tension_SumSq + ((rSPC_Tension_Buf_47 - rSPC_Tension_Mean) * (rSPC_Tension_Buf_47 - rSPC_Tension_Mean));
        END_IF;
        IF 48 <= iSPC_Tension_Count THEN
            rSPC_Tension_SumSq := rSPC_Tension_SumSq + ((rSPC_Tension_Buf_48 - rSPC_Tension_Mean) * (rSPC_Tension_Buf_48 - rSPC_Tension_Mean));
        END_IF;
        IF 49 <= iSPC_Tension_Count THEN
            rSPC_Tension_SumSq := rSPC_Tension_SumSq + ((rSPC_Tension_Buf_49 - rSPC_Tension_Mean) * (rSPC_Tension_Buf_49 - rSPC_Tension_Mean));
        END_IF;
        IF 50 <= iSPC_Tension_Count THEN
            rSPC_Tension_SumSq := rSPC_Tension_SumSq + ((rSPC_Tension_Buf_50 - rSPC_Tension_Mean) * (rSPC_Tension_Buf_50 - rSPC_Tension_Mean));
        END_IF;
        rSPC_Tension_Variance := rSPC_Tension_SumSq / REAL(iSPC_Tension_Count - 1);
        rSPC_Tension_StdDev := SQRT(MAX(0.000001, rSPC_Tension_Variance));
        (* Process Capability Cp and Cpk *)
        rSPC_Tension_Cp := (rSPC_Tension_USL - rSPC_Tension_LSL) / (6.0 * rSPC_Tension_StdDev);
        rSPC_Tension_Cpk := MIN((rSPC_Tension_USL - rSPC_Tension_Mean) / (3.0 * rSPC_Tension_StdDev), (rSPC_Tension_Mean - rSPC_Tension_LSL) / (3.0 * rSPC_Tension_StdDev));
    ELSE
        rSPC_Tension_Mean := rAct_VotedSeparatorTension_N;
        rSPC_Tension_StdDev := 0.001;
        rSPC_Tension_Cp := 1.33;
        rSPC_Tension_Cpk := 1.33;
    END_IF;
    rSPC_Cpk_Tension := rSPC_Tension_Cpk;

    (* --- Update Circular Buffer: TackEnergy --- *)
    rSPC_TackEnergy_LSL := rTargetTackEnergy_J - 30.0;
    rSPC_TackEnergy_USL := rTargetTackEnergy_J + 30.0;
    CASE iSPC_TackEnergy_Index OF
        1: rSPC_TackEnergy_Buf_01 := rUltrasonic_ActualPower_W * (rTargetTackWeldTime_ms * 0.001);
        2: rSPC_TackEnergy_Buf_02 := rUltrasonic_ActualPower_W * (rTargetTackWeldTime_ms * 0.001);
        3: rSPC_TackEnergy_Buf_03 := rUltrasonic_ActualPower_W * (rTargetTackWeldTime_ms * 0.001);
        4: rSPC_TackEnergy_Buf_04 := rUltrasonic_ActualPower_W * (rTargetTackWeldTime_ms * 0.001);
        5: rSPC_TackEnergy_Buf_05 := rUltrasonic_ActualPower_W * (rTargetTackWeldTime_ms * 0.001);
        6: rSPC_TackEnergy_Buf_06 := rUltrasonic_ActualPower_W * (rTargetTackWeldTime_ms * 0.001);
        7: rSPC_TackEnergy_Buf_07 := rUltrasonic_ActualPower_W * (rTargetTackWeldTime_ms * 0.001);
        8: rSPC_TackEnergy_Buf_08 := rUltrasonic_ActualPower_W * (rTargetTackWeldTime_ms * 0.001);
        9: rSPC_TackEnergy_Buf_09 := rUltrasonic_ActualPower_W * (rTargetTackWeldTime_ms * 0.001);
        10: rSPC_TackEnergy_Buf_10 := rUltrasonic_ActualPower_W * (rTargetTackWeldTime_ms * 0.001);
        11: rSPC_TackEnergy_Buf_11 := rUltrasonic_ActualPower_W * (rTargetTackWeldTime_ms * 0.001);
        12: rSPC_TackEnergy_Buf_12 := rUltrasonic_ActualPower_W * (rTargetTackWeldTime_ms * 0.001);
        13: rSPC_TackEnergy_Buf_13 := rUltrasonic_ActualPower_W * (rTargetTackWeldTime_ms * 0.001);
        14: rSPC_TackEnergy_Buf_14 := rUltrasonic_ActualPower_W * (rTargetTackWeldTime_ms * 0.001);
        15: rSPC_TackEnergy_Buf_15 := rUltrasonic_ActualPower_W * (rTargetTackWeldTime_ms * 0.001);
        16: rSPC_TackEnergy_Buf_16 := rUltrasonic_ActualPower_W * (rTargetTackWeldTime_ms * 0.001);
        17: rSPC_TackEnergy_Buf_17 := rUltrasonic_ActualPower_W * (rTargetTackWeldTime_ms * 0.001);
        18: rSPC_TackEnergy_Buf_18 := rUltrasonic_ActualPower_W * (rTargetTackWeldTime_ms * 0.001);
        19: rSPC_TackEnergy_Buf_19 := rUltrasonic_ActualPower_W * (rTargetTackWeldTime_ms * 0.001);
        20: rSPC_TackEnergy_Buf_20 := rUltrasonic_ActualPower_W * (rTargetTackWeldTime_ms * 0.001);
        21: rSPC_TackEnergy_Buf_21 := rUltrasonic_ActualPower_W * (rTargetTackWeldTime_ms * 0.001);
        22: rSPC_TackEnergy_Buf_22 := rUltrasonic_ActualPower_W * (rTargetTackWeldTime_ms * 0.001);
        23: rSPC_TackEnergy_Buf_23 := rUltrasonic_ActualPower_W * (rTargetTackWeldTime_ms * 0.001);
        24: rSPC_TackEnergy_Buf_24 := rUltrasonic_ActualPower_W * (rTargetTackWeldTime_ms * 0.001);
        25: rSPC_TackEnergy_Buf_25 := rUltrasonic_ActualPower_W * (rTargetTackWeldTime_ms * 0.001);
        26: rSPC_TackEnergy_Buf_26 := rUltrasonic_ActualPower_W * (rTargetTackWeldTime_ms * 0.001);
        27: rSPC_TackEnergy_Buf_27 := rUltrasonic_ActualPower_W * (rTargetTackWeldTime_ms * 0.001);
        28: rSPC_TackEnergy_Buf_28 := rUltrasonic_ActualPower_W * (rTargetTackWeldTime_ms * 0.001);
        29: rSPC_TackEnergy_Buf_29 := rUltrasonic_ActualPower_W * (rTargetTackWeldTime_ms * 0.001);
        30: rSPC_TackEnergy_Buf_30 := rUltrasonic_ActualPower_W * (rTargetTackWeldTime_ms * 0.001);
        31: rSPC_TackEnergy_Buf_31 := rUltrasonic_ActualPower_W * (rTargetTackWeldTime_ms * 0.001);
        32: rSPC_TackEnergy_Buf_32 := rUltrasonic_ActualPower_W * (rTargetTackWeldTime_ms * 0.001);
        33: rSPC_TackEnergy_Buf_33 := rUltrasonic_ActualPower_W * (rTargetTackWeldTime_ms * 0.001);
        34: rSPC_TackEnergy_Buf_34 := rUltrasonic_ActualPower_W * (rTargetTackWeldTime_ms * 0.001);
        35: rSPC_TackEnergy_Buf_35 := rUltrasonic_ActualPower_W * (rTargetTackWeldTime_ms * 0.001);
        36: rSPC_TackEnergy_Buf_36 := rUltrasonic_ActualPower_W * (rTargetTackWeldTime_ms * 0.001);
        37: rSPC_TackEnergy_Buf_37 := rUltrasonic_ActualPower_W * (rTargetTackWeldTime_ms * 0.001);
        38: rSPC_TackEnergy_Buf_38 := rUltrasonic_ActualPower_W * (rTargetTackWeldTime_ms * 0.001);
        39: rSPC_TackEnergy_Buf_39 := rUltrasonic_ActualPower_W * (rTargetTackWeldTime_ms * 0.001);
        40: rSPC_TackEnergy_Buf_40 := rUltrasonic_ActualPower_W * (rTargetTackWeldTime_ms * 0.001);
        41: rSPC_TackEnergy_Buf_41 := rUltrasonic_ActualPower_W * (rTargetTackWeldTime_ms * 0.001);
        42: rSPC_TackEnergy_Buf_42 := rUltrasonic_ActualPower_W * (rTargetTackWeldTime_ms * 0.001);
        43: rSPC_TackEnergy_Buf_43 := rUltrasonic_ActualPower_W * (rTargetTackWeldTime_ms * 0.001);
        44: rSPC_TackEnergy_Buf_44 := rUltrasonic_ActualPower_W * (rTargetTackWeldTime_ms * 0.001);
        45: rSPC_TackEnergy_Buf_45 := rUltrasonic_ActualPower_W * (rTargetTackWeldTime_ms * 0.001);
        46: rSPC_TackEnergy_Buf_46 := rUltrasonic_ActualPower_W * (rTargetTackWeldTime_ms * 0.001);
        47: rSPC_TackEnergy_Buf_47 := rUltrasonic_ActualPower_W * (rTargetTackWeldTime_ms * 0.001);
        48: rSPC_TackEnergy_Buf_48 := rUltrasonic_ActualPower_W * (rTargetTackWeldTime_ms * 0.001);
        49: rSPC_TackEnergy_Buf_49 := rUltrasonic_ActualPower_W * (rTargetTackWeldTime_ms * 0.001);
        50: rSPC_TackEnergy_Buf_50 := rUltrasonic_ActualPower_W * (rTargetTackWeldTime_ms * 0.001);
    END_CASE;
    iSPC_TackEnergy_Index := (iSPC_TackEnergy_Index MOD 50) + 1;
    iSPC_TackEnergy_Count := MIN(50, iSPC_TackEnergy_Count + 1);

    (* Compute Sample Mean mu *)
    rSPC_TackEnergy_Sum := 
        rSPC_TackEnergy_Buf_01 + rSPC_TackEnergy_Buf_02 + rSPC_TackEnergy_Buf_03 + rSPC_TackEnergy_Buf_04 + rSPC_TackEnergy_Buf_05 + rSPC_TackEnergy_Buf_06 + rSPC_TackEnergy_Buf_07 + rSPC_TackEnergy_Buf_08 + rSPC_TackEnergy_Buf_09 + rSPC_TackEnergy_Buf_10 + rSPC_TackEnergy_Buf_11 + rSPC_TackEnergy_Buf_12 + rSPC_TackEnergy_Buf_13 + rSPC_TackEnergy_Buf_14 + rSPC_TackEnergy_Buf_15 + rSPC_TackEnergy_Buf_16 + rSPC_TackEnergy_Buf_17 + rSPC_TackEnergy_Buf_18 + rSPC_TackEnergy_Buf_19 + rSPC_TackEnergy_Buf_20 + rSPC_TackEnergy_Buf_21 + rSPC_TackEnergy_Buf_22 + rSPC_TackEnergy_Buf_23 + rSPC_TackEnergy_Buf_24 + rSPC_TackEnergy_Buf_25 + rSPC_TackEnergy_Buf_26 + rSPC_TackEnergy_Buf_27 + rSPC_TackEnergy_Buf_28 + rSPC_TackEnergy_Buf_29 + rSPC_TackEnergy_Buf_30 + rSPC_TackEnergy_Buf_31 + rSPC_TackEnergy_Buf_32 + rSPC_TackEnergy_Buf_33 + rSPC_TackEnergy_Buf_34 + rSPC_TackEnergy_Buf_35 + rSPC_TackEnergy_Buf_36 + rSPC_TackEnergy_Buf_37 + rSPC_TackEnergy_Buf_38 + rSPC_TackEnergy_Buf_39 + rSPC_TackEnergy_Buf_40 + rSPC_TackEnergy_Buf_41 + rSPC_TackEnergy_Buf_42 + rSPC_TackEnergy_Buf_43 + rSPC_TackEnergy_Buf_44 + rSPC_TackEnergy_Buf_45 + rSPC_TackEnergy_Buf_46 + rSPC_TackEnergy_Buf_47 + rSPC_TackEnergy_Buf_48 + rSPC_TackEnergy_Buf_49 + rSPC_TackEnergy_Buf_50;
    IF iSPC_TackEnergy_Count >= 5 THEN
        rSPC_TackEnergy_Mean := rSPC_TackEnergy_Sum / REAL(iSPC_TackEnergy_Count);
        (* Compute Sample Variance sigma^2 *)
        rSPC_TackEnergy_SumSq := 0.0;
        IF 1 <= iSPC_TackEnergy_Count THEN
            rSPC_TackEnergy_SumSq := rSPC_TackEnergy_SumSq + ((rSPC_TackEnergy_Buf_01 - rSPC_TackEnergy_Mean) * (rSPC_TackEnergy_Buf_01 - rSPC_TackEnergy_Mean));
        END_IF;
        IF 2 <= iSPC_TackEnergy_Count THEN
            rSPC_TackEnergy_SumSq := rSPC_TackEnergy_SumSq + ((rSPC_TackEnergy_Buf_02 - rSPC_TackEnergy_Mean) * (rSPC_TackEnergy_Buf_02 - rSPC_TackEnergy_Mean));
        END_IF;
        IF 3 <= iSPC_TackEnergy_Count THEN
            rSPC_TackEnergy_SumSq := rSPC_TackEnergy_SumSq + ((rSPC_TackEnergy_Buf_03 - rSPC_TackEnergy_Mean) * (rSPC_TackEnergy_Buf_03 - rSPC_TackEnergy_Mean));
        END_IF;
        IF 4 <= iSPC_TackEnergy_Count THEN
            rSPC_TackEnergy_SumSq := rSPC_TackEnergy_SumSq + ((rSPC_TackEnergy_Buf_04 - rSPC_TackEnergy_Mean) * (rSPC_TackEnergy_Buf_04 - rSPC_TackEnergy_Mean));
        END_IF;
        IF 5 <= iSPC_TackEnergy_Count THEN
            rSPC_TackEnergy_SumSq := rSPC_TackEnergy_SumSq + ((rSPC_TackEnergy_Buf_05 - rSPC_TackEnergy_Mean) * (rSPC_TackEnergy_Buf_05 - rSPC_TackEnergy_Mean));
        END_IF;
        IF 6 <= iSPC_TackEnergy_Count THEN
            rSPC_TackEnergy_SumSq := rSPC_TackEnergy_SumSq + ((rSPC_TackEnergy_Buf_06 - rSPC_TackEnergy_Mean) * (rSPC_TackEnergy_Buf_06 - rSPC_TackEnergy_Mean));
        END_IF;
        IF 7 <= iSPC_TackEnergy_Count THEN
            rSPC_TackEnergy_SumSq := rSPC_TackEnergy_SumSq + ((rSPC_TackEnergy_Buf_07 - rSPC_TackEnergy_Mean) * (rSPC_TackEnergy_Buf_07 - rSPC_TackEnergy_Mean));
        END_IF;
        IF 8 <= iSPC_TackEnergy_Count THEN
            rSPC_TackEnergy_SumSq := rSPC_TackEnergy_SumSq + ((rSPC_TackEnergy_Buf_08 - rSPC_TackEnergy_Mean) * (rSPC_TackEnergy_Buf_08 - rSPC_TackEnergy_Mean));
        END_IF;
        IF 9 <= iSPC_TackEnergy_Count THEN
            rSPC_TackEnergy_SumSq := rSPC_TackEnergy_SumSq + ((rSPC_TackEnergy_Buf_09 - rSPC_TackEnergy_Mean) * (rSPC_TackEnergy_Buf_09 - rSPC_TackEnergy_Mean));
        END_IF;
        IF 10 <= iSPC_TackEnergy_Count THEN
            rSPC_TackEnergy_SumSq := rSPC_TackEnergy_SumSq + ((rSPC_TackEnergy_Buf_10 - rSPC_TackEnergy_Mean) * (rSPC_TackEnergy_Buf_10 - rSPC_TackEnergy_Mean));
        END_IF;
        IF 11 <= iSPC_TackEnergy_Count THEN
            rSPC_TackEnergy_SumSq := rSPC_TackEnergy_SumSq + ((rSPC_TackEnergy_Buf_11 - rSPC_TackEnergy_Mean) * (rSPC_TackEnergy_Buf_11 - rSPC_TackEnergy_Mean));
        END_IF;
        IF 12 <= iSPC_TackEnergy_Count THEN
            rSPC_TackEnergy_SumSq := rSPC_TackEnergy_SumSq + ((rSPC_TackEnergy_Buf_12 - rSPC_TackEnergy_Mean) * (rSPC_TackEnergy_Buf_12 - rSPC_TackEnergy_Mean));
        END_IF;
        IF 13 <= iSPC_TackEnergy_Count THEN
            rSPC_TackEnergy_SumSq := rSPC_TackEnergy_SumSq + ((rSPC_TackEnergy_Buf_13 - rSPC_TackEnergy_Mean) * (rSPC_TackEnergy_Buf_13 - rSPC_TackEnergy_Mean));
        END_IF;
        IF 14 <= iSPC_TackEnergy_Count THEN
            rSPC_TackEnergy_SumSq := rSPC_TackEnergy_SumSq + ((rSPC_TackEnergy_Buf_14 - rSPC_TackEnergy_Mean) * (rSPC_TackEnergy_Buf_14 - rSPC_TackEnergy_Mean));
        END_IF;
        IF 15 <= iSPC_TackEnergy_Count THEN
            rSPC_TackEnergy_SumSq := rSPC_TackEnergy_SumSq + ((rSPC_TackEnergy_Buf_15 - rSPC_TackEnergy_Mean) * (rSPC_TackEnergy_Buf_15 - rSPC_TackEnergy_Mean));
        END_IF;
        IF 16 <= iSPC_TackEnergy_Count THEN
            rSPC_TackEnergy_SumSq := rSPC_TackEnergy_SumSq + ((rSPC_TackEnergy_Buf_16 - rSPC_TackEnergy_Mean) * (rSPC_TackEnergy_Buf_16 - rSPC_TackEnergy_Mean));
        END_IF;
        IF 17 <= iSPC_TackEnergy_Count THEN
            rSPC_TackEnergy_SumSq := rSPC_TackEnergy_SumSq + ((rSPC_TackEnergy_Buf_17 - rSPC_TackEnergy_Mean) * (rSPC_TackEnergy_Buf_17 - rSPC_TackEnergy_Mean));
        END_IF;
        IF 18 <= iSPC_TackEnergy_Count THEN
            rSPC_TackEnergy_SumSq := rSPC_TackEnergy_SumSq + ((rSPC_TackEnergy_Buf_18 - rSPC_TackEnergy_Mean) * (rSPC_TackEnergy_Buf_18 - rSPC_TackEnergy_Mean));
        END_IF;
        IF 19 <= iSPC_TackEnergy_Count THEN
            rSPC_TackEnergy_SumSq := rSPC_TackEnergy_SumSq + ((rSPC_TackEnergy_Buf_19 - rSPC_TackEnergy_Mean) * (rSPC_TackEnergy_Buf_19 - rSPC_TackEnergy_Mean));
        END_IF;
        IF 20 <= iSPC_TackEnergy_Count THEN
            rSPC_TackEnergy_SumSq := rSPC_TackEnergy_SumSq + ((rSPC_TackEnergy_Buf_20 - rSPC_TackEnergy_Mean) * (rSPC_TackEnergy_Buf_20 - rSPC_TackEnergy_Mean));
        END_IF;
        IF 21 <= iSPC_TackEnergy_Count THEN
            rSPC_TackEnergy_SumSq := rSPC_TackEnergy_SumSq + ((rSPC_TackEnergy_Buf_21 - rSPC_TackEnergy_Mean) * (rSPC_TackEnergy_Buf_21 - rSPC_TackEnergy_Mean));
        END_IF;
        IF 22 <= iSPC_TackEnergy_Count THEN
            rSPC_TackEnergy_SumSq := rSPC_TackEnergy_SumSq + ((rSPC_TackEnergy_Buf_22 - rSPC_TackEnergy_Mean) * (rSPC_TackEnergy_Buf_22 - rSPC_TackEnergy_Mean));
        END_IF;
        IF 23 <= iSPC_TackEnergy_Count THEN
            rSPC_TackEnergy_SumSq := rSPC_TackEnergy_SumSq + ((rSPC_TackEnergy_Buf_23 - rSPC_TackEnergy_Mean) * (rSPC_TackEnergy_Buf_23 - rSPC_TackEnergy_Mean));
        END_IF;
        IF 24 <= iSPC_TackEnergy_Count THEN
            rSPC_TackEnergy_SumSq := rSPC_TackEnergy_SumSq + ((rSPC_TackEnergy_Buf_24 - rSPC_TackEnergy_Mean) * (rSPC_TackEnergy_Buf_24 - rSPC_TackEnergy_Mean));
        END_IF;
        IF 25 <= iSPC_TackEnergy_Count THEN
            rSPC_TackEnergy_SumSq := rSPC_TackEnergy_SumSq + ((rSPC_TackEnergy_Buf_25 - rSPC_TackEnergy_Mean) * (rSPC_TackEnergy_Buf_25 - rSPC_TackEnergy_Mean));
        END_IF;
        IF 26 <= iSPC_TackEnergy_Count THEN
            rSPC_TackEnergy_SumSq := rSPC_TackEnergy_SumSq + ((rSPC_TackEnergy_Buf_26 - rSPC_TackEnergy_Mean) * (rSPC_TackEnergy_Buf_26 - rSPC_TackEnergy_Mean));
        END_IF;
        IF 27 <= iSPC_TackEnergy_Count THEN
            rSPC_TackEnergy_SumSq := rSPC_TackEnergy_SumSq + ((rSPC_TackEnergy_Buf_27 - rSPC_TackEnergy_Mean) * (rSPC_TackEnergy_Buf_27 - rSPC_TackEnergy_Mean));
        END_IF;
        IF 28 <= iSPC_TackEnergy_Count THEN
            rSPC_TackEnergy_SumSq := rSPC_TackEnergy_SumSq + ((rSPC_TackEnergy_Buf_28 - rSPC_TackEnergy_Mean) * (rSPC_TackEnergy_Buf_28 - rSPC_TackEnergy_Mean));
        END_IF;
        IF 29 <= iSPC_TackEnergy_Count THEN
            rSPC_TackEnergy_SumSq := rSPC_TackEnergy_SumSq + ((rSPC_TackEnergy_Buf_29 - rSPC_TackEnergy_Mean) * (rSPC_TackEnergy_Buf_29 - rSPC_TackEnergy_Mean));
        END_IF;
        IF 30 <= iSPC_TackEnergy_Count THEN
            rSPC_TackEnergy_SumSq := rSPC_TackEnergy_SumSq + ((rSPC_TackEnergy_Buf_30 - rSPC_TackEnergy_Mean) * (rSPC_TackEnergy_Buf_30 - rSPC_TackEnergy_Mean));
        END_IF;
        IF 31 <= iSPC_TackEnergy_Count THEN
            rSPC_TackEnergy_SumSq := rSPC_TackEnergy_SumSq + ((rSPC_TackEnergy_Buf_31 - rSPC_TackEnergy_Mean) * (rSPC_TackEnergy_Buf_31 - rSPC_TackEnergy_Mean));
        END_IF;
        IF 32 <= iSPC_TackEnergy_Count THEN
            rSPC_TackEnergy_SumSq := rSPC_TackEnergy_SumSq + ((rSPC_TackEnergy_Buf_32 - rSPC_TackEnergy_Mean) * (rSPC_TackEnergy_Buf_32 - rSPC_TackEnergy_Mean));
        END_IF;
        IF 33 <= iSPC_TackEnergy_Count THEN
            rSPC_TackEnergy_SumSq := rSPC_TackEnergy_SumSq + ((rSPC_TackEnergy_Buf_33 - rSPC_TackEnergy_Mean) * (rSPC_TackEnergy_Buf_33 - rSPC_TackEnergy_Mean));
        END_IF;
        IF 34 <= iSPC_TackEnergy_Count THEN
            rSPC_TackEnergy_SumSq := rSPC_TackEnergy_SumSq + ((rSPC_TackEnergy_Buf_34 - rSPC_TackEnergy_Mean) * (rSPC_TackEnergy_Buf_34 - rSPC_TackEnergy_Mean));
        END_IF;
        IF 35 <= iSPC_TackEnergy_Count THEN
            rSPC_TackEnergy_SumSq := rSPC_TackEnergy_SumSq + ((rSPC_TackEnergy_Buf_35 - rSPC_TackEnergy_Mean) * (rSPC_TackEnergy_Buf_35 - rSPC_TackEnergy_Mean));
        END_IF;
        IF 36 <= iSPC_TackEnergy_Count THEN
            rSPC_TackEnergy_SumSq := rSPC_TackEnergy_SumSq + ((rSPC_TackEnergy_Buf_36 - rSPC_TackEnergy_Mean) * (rSPC_TackEnergy_Buf_36 - rSPC_TackEnergy_Mean));
        END_IF;
        IF 37 <= iSPC_TackEnergy_Count THEN
            rSPC_TackEnergy_SumSq := rSPC_TackEnergy_SumSq + ((rSPC_TackEnergy_Buf_37 - rSPC_TackEnergy_Mean) * (rSPC_TackEnergy_Buf_37 - rSPC_TackEnergy_Mean));
        END_IF;
        IF 38 <= iSPC_TackEnergy_Count THEN
            rSPC_TackEnergy_SumSq := rSPC_TackEnergy_SumSq + ((rSPC_TackEnergy_Buf_38 - rSPC_TackEnergy_Mean) * (rSPC_TackEnergy_Buf_38 - rSPC_TackEnergy_Mean));
        END_IF;
        IF 39 <= iSPC_TackEnergy_Count THEN
            rSPC_TackEnergy_SumSq := rSPC_TackEnergy_SumSq + ((rSPC_TackEnergy_Buf_39 - rSPC_TackEnergy_Mean) * (rSPC_TackEnergy_Buf_39 - rSPC_TackEnergy_Mean));
        END_IF;
        IF 40 <= iSPC_TackEnergy_Count THEN
            rSPC_TackEnergy_SumSq := rSPC_TackEnergy_SumSq + ((rSPC_TackEnergy_Buf_40 - rSPC_TackEnergy_Mean) * (rSPC_TackEnergy_Buf_40 - rSPC_TackEnergy_Mean));
        END_IF;
        IF 41 <= iSPC_TackEnergy_Count THEN
            rSPC_TackEnergy_SumSq := rSPC_TackEnergy_SumSq + ((rSPC_TackEnergy_Buf_41 - rSPC_TackEnergy_Mean) * (rSPC_TackEnergy_Buf_41 - rSPC_TackEnergy_Mean));
        END_IF;
        IF 42 <= iSPC_TackEnergy_Count THEN
            rSPC_TackEnergy_SumSq := rSPC_TackEnergy_SumSq + ((rSPC_TackEnergy_Buf_42 - rSPC_TackEnergy_Mean) * (rSPC_TackEnergy_Buf_42 - rSPC_TackEnergy_Mean));
        END_IF;
        IF 43 <= iSPC_TackEnergy_Count THEN
            rSPC_TackEnergy_SumSq := rSPC_TackEnergy_SumSq + ((rSPC_TackEnergy_Buf_43 - rSPC_TackEnergy_Mean) * (rSPC_TackEnergy_Buf_43 - rSPC_TackEnergy_Mean));
        END_IF;
        IF 44 <= iSPC_TackEnergy_Count THEN
            rSPC_TackEnergy_SumSq := rSPC_TackEnergy_SumSq + ((rSPC_TackEnergy_Buf_44 - rSPC_TackEnergy_Mean) * (rSPC_TackEnergy_Buf_44 - rSPC_TackEnergy_Mean));
        END_IF;
        IF 45 <= iSPC_TackEnergy_Count THEN
            rSPC_TackEnergy_SumSq := rSPC_TackEnergy_SumSq + ((rSPC_TackEnergy_Buf_45 - rSPC_TackEnergy_Mean) * (rSPC_TackEnergy_Buf_45 - rSPC_TackEnergy_Mean));
        END_IF;
        IF 46 <= iSPC_TackEnergy_Count THEN
            rSPC_TackEnergy_SumSq := rSPC_TackEnergy_SumSq + ((rSPC_TackEnergy_Buf_46 - rSPC_TackEnergy_Mean) * (rSPC_TackEnergy_Buf_46 - rSPC_TackEnergy_Mean));
        END_IF;
        IF 47 <= iSPC_TackEnergy_Count THEN
            rSPC_TackEnergy_SumSq := rSPC_TackEnergy_SumSq + ((rSPC_TackEnergy_Buf_47 - rSPC_TackEnergy_Mean) * (rSPC_TackEnergy_Buf_47 - rSPC_TackEnergy_Mean));
        END_IF;
        IF 48 <= iSPC_TackEnergy_Count THEN
            rSPC_TackEnergy_SumSq := rSPC_TackEnergy_SumSq + ((rSPC_TackEnergy_Buf_48 - rSPC_TackEnergy_Mean) * (rSPC_TackEnergy_Buf_48 - rSPC_TackEnergy_Mean));
        END_IF;
        IF 49 <= iSPC_TackEnergy_Count THEN
            rSPC_TackEnergy_SumSq := rSPC_TackEnergy_SumSq + ((rSPC_TackEnergy_Buf_49 - rSPC_TackEnergy_Mean) * (rSPC_TackEnergy_Buf_49 - rSPC_TackEnergy_Mean));
        END_IF;
        IF 50 <= iSPC_TackEnergy_Count THEN
            rSPC_TackEnergy_SumSq := rSPC_TackEnergy_SumSq + ((rSPC_TackEnergy_Buf_50 - rSPC_TackEnergy_Mean) * (rSPC_TackEnergy_Buf_50 - rSPC_TackEnergy_Mean));
        END_IF;
        rSPC_TackEnergy_Variance := rSPC_TackEnergy_SumSq / REAL(iSPC_TackEnergy_Count - 1);
        rSPC_TackEnergy_StdDev := SQRT(MAX(0.000001, rSPC_TackEnergy_Variance));
        (* Process Capability Cp and Cpk *)
        rSPC_TackEnergy_Cp := (rSPC_TackEnergy_USL - rSPC_TackEnergy_LSL) / (6.0 * rSPC_TackEnergy_StdDev);
        rSPC_TackEnergy_Cpk := MIN((rSPC_TackEnergy_USL - rSPC_TackEnergy_Mean) / (3.0 * rSPC_TackEnergy_StdDev), (rSPC_TackEnergy_Mean - rSPC_TackEnergy_LSL) / (3.0 * rSPC_TackEnergy_StdDev));
    ELSE
        rSPC_TackEnergy_Mean := rUltrasonic_ActualPower_W * (rTargetTackWeldTime_ms * 0.001);
        rSPC_TackEnergy_StdDev := 0.001;
        rSPC_TackEnergy_Cp := 1.33;
        rSPC_TackEnergy_Cpk := 1.33;
    END_IF;
    rSPC_Cpk_TackEnergy := rSPC_TackEnergy_Cpk;

END_IF;

(* ========================================================================================= *)
(* PHASE 8: 32-BIT BIT-PACKED INDUSTRIAL TELEMETRY, DIAGNOSTICS & STATUS REGISTERS            *)
(* ========================================================================================= *)

(* Telemetry Register 1: Machine Operating Status DWORD *)
dwStatus_MachineRegister := 16#0000_0000;
IF bPowerOn THEN dwStatus_MachineRegister := dwStatus_MachineRegister OR 16#0000_0001; END_IF;
IF bStatus_Ready THEN dwStatus_MachineRegister := dwStatus_MachineRegister OR 16#0000_0002; END_IF;
IF bStatus_Running THEN dwStatus_MachineRegister := dwStatus_MachineRegister OR 16#0000_0004; END_IF;
IF bStatus_HoldActive THEN dwStatus_MachineRegister := dwStatus_MachineRegister OR 16#0000_0008; END_IF;
IF bStatus_Suspended THEN dwStatus_MachineRegister := dwStatus_MachineRegister OR 16#0000_0010; END_IF;
IF bStatus_FaultActive THEN dwStatus_MachineRegister := dwStatus_MachineRegister OR 16#0000_0020; END_IF;
IF bStatus_WarningActive THEN dwStatus_MachineRegister := dwStatus_MachineRegister OR 16#0000_0040; END_IF;
IF bCmd_AnodeSuction_Valve THEN dwStatus_MachineRegister := dwStatus_MachineRegister OR 16#0000_0100; END_IF;
IF bCmd_CathodeSuction_Valve THEN dwStatus_MachineRegister := dwStatus_MachineRegister OR 16#0000_0200; END_IF;
IF bCmd_UltrasonicTrigger THEN dwStatus_MachineRegister := dwStatus_MachineRegister OR 16#0000_0400; END_IF;
IF bCmd_CompactionPress_Clamp THEN dwStatus_MachineRegister := dwStatus_MachineRegister OR 16#0000_0800; END_IF;
IF bCmd_SeparatorCutter_Trigger THEN dwStatus_MachineRegister := dwStatus_MachineRegister OR 16#0000_1000; END_IF;
IF bCmd_MagazineEject_Advance THEN dwStatus_MachineRegister := dwStatus_MachineRegister OR 16#0000_2000; END_IF;
dwStatus_MachineRegister := dwStatus_MachineRegister OR SHL(INT_TO_DWORD(iFSM_State), 16);
dwStatus_MachineRegister := dwStatus_MachineRegister OR SHL(INT_TO_DWORD(iFSM_ExecSubState), 24);

(* Telemetry Register 2: ISO 13849-1 Cat 4 PL e Safety Hardware Status DWORD *)
dwStatus_SafetyRegister := 16#0000_0000;
IF bSafety_Circuit_Healthy THEN dwStatus_SafetyRegister := dwStatus_SafetyRegister OR 16#0000_0001; END_IF;
IF bSafety_EStop_ChA THEN dwStatus_SafetyRegister := dwStatus_SafetyRegister OR 16#0000_0002; END_IF;
IF bSafety_EStop_ChB THEN dwStatus_SafetyRegister := dwStatus_SafetyRegister OR 16#0000_0004; END_IF;
IF bSafety_LightCurtain_OSSD1 THEN dwStatus_SafetyRegister := dwStatus_SafetyRegister OR 16#0000_0008; END_IF;
IF bSafety_LightCurtain_OSSD2 THEN dwStatus_SafetyRegister := dwStatus_SafetyRegister OR 16#0000_0010; END_IF;
IF bSafety_GuardDoor_ChA THEN dwStatus_SafetyRegister := dwStatus_SafetyRegister OR 16#0000_0020; END_IF;
IF bSafety_GuardDoor_ChB THEN dwStatus_SafetyRegister := dwStatus_SafetyRegister OR 16#0000_0040; END_IF;
IF bSafety_PneumaticDump_EDM THEN dwStatus_SafetyRegister := dwStatus_SafetyRegister OR 16#0000_0080; END_IF;
IF bSafety_ServoSTO_EDM THEN dwStatus_SafetyRegister := dwStatus_SafetyRegister OR 16#0000_0100; END_IF;
IF bSafety_UltrasonicCutoff_EDM THEN dwStatus_SafetyRegister := dwStatus_SafetyRegister OR 16#0000_0200; END_IF;
IF bSafety_EStop_DiscrepFault THEN dwStatus_SafetyRegister := dwStatus_SafetyRegister OR 16#0000_0400; END_IF;
IF bSafety_LightCurtain_DiscrepFault THEN dwStatus_SafetyRegister := dwStatus_SafetyRegister OR 16#0000_0800; END_IF;
IF bSafety_GuardDoor_DiscrepFault THEN dwStatus_SafetyRegister := dwStatus_SafetyRegister OR 16#0000_1000; END_IF;
IF bSafety_PneumaticDump_EDMFault THEN dwStatus_SafetyRegister := dwStatus_SafetyRegister OR 16#0000_2000; END_IF;
IF bSafety_ServoSTO_EDMFault THEN dwStatus_SafetyRegister := dwStatus_SafetyRegister OR 16#0000_4000; END_IF;
IF bSafety_UltrasonicEDMFault THEN dwStatus_SafetyRegister := dwStatus_SafetyRegister OR 16#0000_8000; END_IF;
IF bSafety_Tripped_Latched THEN dwStatus_SafetyRegister := dwStatus_SafetyRegister OR 16#0001_0000; END_IF;
IF bSafety_ManualReset_Required THEN dwStatus_SafetyRegister := dwStatus_SafetyRegister OR 16#0002_0000; END_IF;

(* Telemetry Register 3: ANSI/ISA-18.2 Critical Emergency Alarm Register DWORD *)
dwStatus_AlarmRegister_Crit := 16#0000_0000;
IF bAlarm_Tension_Active_LL THEN dwStatus_AlarmRegister_Crit := dwStatus_AlarmRegister_Crit OR 16#0000_0001; END_IF;
IF bAlarm_Tension_Active_HH THEN dwStatus_AlarmRegister_Crit := dwStatus_AlarmRegister_Crit OR 16#0000_0002; END_IF;
IF bAlarm_DancerPos_Active_LL THEN dwStatus_AlarmRegister_Crit := dwStatus_AlarmRegister_Crit OR 16#0000_0004; END_IF;
IF bAlarm_DancerPos_Active_HH THEN dwStatus_AlarmRegister_Crit := dwStatus_AlarmRegister_Crit OR 16#0000_0008; END_IF;
IF bAlarm_AnodeOverhang_Active_LL THEN dwStatus_AlarmRegister_Crit := dwStatus_AlarmRegister_Crit OR 16#0000_0010; END_IF;
IF bAlarm_AnodeOverhang_Active_HH THEN dwStatus_AlarmRegister_Crit := dwStatus_AlarmRegister_Crit OR 16#0000_0020; END_IF;
IF bAlarm_CathodeOverhang_Active_LL THEN dwStatus_AlarmRegister_Crit := dwStatus_AlarmRegister_Crit OR 16#0000_0040; END_IF;
IF bAlarm_CathodeOverhang_Active_HH THEN dwStatus_AlarmRegister_Crit := dwStatus_AlarmRegister_Crit OR 16#0000_0080; END_IF;
IF bAlarm_PressForce_Active_LL THEN dwStatus_AlarmRegister_Crit := dwStatus_AlarmRegister_Crit OR 16#0000_0100; END_IF;
IF bAlarm_PressForce_Active_HH THEN dwStatus_AlarmRegister_Crit := dwStatus_AlarmRegister_Crit OR 16#0000_0200; END_IF;
IF bAlarm_StackThickness_Active_LL THEN dwStatus_AlarmRegister_Crit := dwStatus_AlarmRegister_Crit OR 16#0000_0400; END_IF;
IF bAlarm_StackThickness_Active_HH THEN dwStatus_AlarmRegister_Crit := dwStatus_AlarmRegister_Crit OR 16#0000_0800; END_IF;
IF bAlarm_TackEnergy_Active_LL THEN dwStatus_AlarmRegister_Crit := dwStatus_AlarmRegister_Crit OR 16#0000_1000; END_IF;
IF bAlarm_TackEnergy_Active_HH THEN dwStatus_AlarmRegister_Crit := dwStatus_AlarmRegister_Crit OR 16#0000_2000; END_IF;
IF bAlarm_SonotrodeTemp_Active_HH THEN dwStatus_AlarmRegister_Crit := dwStatus_AlarmRegister_Crit OR 16#0000_4000; END_IF;
IF bAlarm_MotorTemp_Active_HH THEN dwStatus_AlarmRegister_Crit := dwStatus_AlarmRegister_Crit OR 16#0000_8000; END_IF;
IF bAlarm_VacuumLevel_Active_HH THEN dwStatus_AlarmRegister_Crit := dwStatus_AlarmRegister_Crit OR 16#0001_0000; END_IF;

(* Telemetry Register 4: ANSI/ISA-18.2 Warning & Advisory Alarm Register DWORD *)
dwStatus_AlarmRegister_Warn := 16#0000_0000;
IF bAlarm_Tension_Active_L THEN dwStatus_AlarmRegister_Warn := dwStatus_AlarmRegister_Warn OR 16#0000_0001; END_IF;
IF bAlarm_Tension_Active_H THEN dwStatus_AlarmRegister_Warn := dwStatus_AlarmRegister_Warn OR 16#0000_0002; END_IF;
IF bAlarm_DancerPos_Active_L THEN dwStatus_AlarmRegister_Warn := dwStatus_AlarmRegister_Warn OR 16#0000_0004; END_IF;
IF bAlarm_DancerPos_Active_H THEN dwStatus_AlarmRegister_Warn := dwStatus_AlarmRegister_Warn OR 16#0000_0008; END_IF;
IF bAlarm_AnodeOverhang_Active_L THEN dwStatus_AlarmRegister_Warn := dwStatus_AlarmRegister_Warn OR 16#0000_0010; END_IF;
IF bAlarm_AnodeOverhang_Active_H THEN dwStatus_AlarmRegister_Warn := dwStatus_AlarmRegister_Warn OR 16#0000_0020; END_IF;
IF bAlarm_CathodeOverhang_Active_L THEN dwStatus_AlarmRegister_Warn := dwStatus_AlarmRegister_Warn OR 16#0000_0040; END_IF;
IF bAlarm_CathodeOverhang_Active_H THEN dwStatus_AlarmRegister_Warn := dwStatus_AlarmRegister_Warn OR 16#0000_0080; END_IF;
IF bAlarm_PressForce_Active_L THEN dwStatus_AlarmRegister_Warn := dwStatus_AlarmRegister_Warn OR 16#0000_0100; END_IF;
IF bAlarm_PressForce_Active_H THEN dwStatus_AlarmRegister_Warn := dwStatus_AlarmRegister_Warn OR 16#0000_0200; END_IF;
IF bAlarm_StackThickness_Active_L THEN dwStatus_AlarmRegister_Warn := dwStatus_AlarmRegister_Warn OR 16#0000_0400; END_IF;
IF bAlarm_StackThickness_Active_H THEN dwStatus_AlarmRegister_Warn := dwStatus_AlarmRegister_Warn OR 16#0000_0800; END_IF;
IF bAlarm_TackEnergy_Active_L THEN dwStatus_AlarmRegister_Warn := dwStatus_AlarmRegister_Warn OR 16#0000_1000; END_IF;
IF bAlarm_TackEnergy_Active_H THEN dwStatus_AlarmRegister_Warn := dwStatus_AlarmRegister_Warn OR 16#0000_2000; END_IF;
IF bAlarm_SonotrodeTemp_Active_H THEN dwStatus_AlarmRegister_Warn := dwStatus_AlarmRegister_Warn OR 16#0000_4000; END_IF;
IF bAlarm_MotorTemp_Active_H THEN dwStatus_AlarmRegister_Warn := dwStatus_AlarmRegister_Warn OR 16#0000_8000; END_IF;
IF bAlarm_VacuumLevel_Active_H THEN dwStatus_AlarmRegister_Warn := dwStatus_AlarmRegister_Warn OR 16#0001_0000; END_IF;

(* Telemetry Register 5: Model Predictive Control Diagnostics DWORD *)
dwStatus_MPC_Diagnostics := 16#0000_0000;
IF rMPC_CostObjective < 100.0 THEN dwStatus_MPC_Diagnostics := dwStatus_MPC_Diagnostics OR 16#0000_0001; END_IF;
IF rMPC_CostObjective >= 100.0 AND rMPC_CostObjective < 1000.0 THEN dwStatus_MPC_Diagnostics := dwStatus_MPC_Diagnostics OR 16#0000_0002; END_IF;
IF rMPC_CostObjective >= 1000.0 THEN dwStatus_MPC_Diagnostics := dwStatus_MPC_Diagnostics OR 16#0000_0004; END_IF;
IF rMPC_U_0_1 = rMPC_Umax_1 OR rMPC_U_0_1 = rMPC_Umin_1 THEN dwStatus_MPC_Diagnostics := dwStatus_MPC_Diagnostics OR 16#0000_0010; END_IF;
IF rMPC_U_0_2 = rMPC_Umax_2 OR rMPC_U_0_2 = rMPC_Umin_2 THEN dwStatus_MPC_Diagnostics := dwStatus_MPC_Diagnostics OR 16#0000_0020; END_IF;
IF rMPC_U_0_3 = rMPC_Umax_3 OR rMPC_U_0_3 = rMPC_Umin_3 THEN dwStatus_MPC_Diagnostics := dwStatus_MPC_Diagnostics OR 16#0000_0040; END_IF;
IF rMPC_U_0_4 = rMPC_Umax_4 OR rMPC_U_0_4 = rMPC_Umin_4 THEN dwStatus_MPC_Diagnostics := dwStatus_MPC_Diagnostics OR 16#0000_0080; END_IF;

(* First Execution Cycle Complete Flag Clearance *)
bFirstScan := FALSE;

END_FUNCTION_BLOCK