#!/usr/bin/env python3
"""
part1_vars.py — Header, VAR_INPUT, VAR_OUTPUT, and VAR Declarations for
FB_Automotive_EV_Battery_PouchCell_ZFoldStacking_TensionControl.
"""

def generate_part1() -> str:
    lines = []
    a = lines.append

    a("FUNCTION_BLOCK FB_Automotive_EV_Battery_PouchCell_ZFoldStacking_TensionControl")
    a("(* ========================================================================================= *)")
    a("(* LUMINA ADVANCED AUTOMATION ARCHITECTURE — CYBER-PHYSICAL SYSTEM CLASS DEFINITION           *)")
    a("(* ASSET IDENTIFIER : ASS-EV-POUCH-ZFOLD-STACK-007                                           *)")
    a("(* SYSTEM TITLE     : High-Speed EV Battery Pouch Cell Automated Z-Fold Stacking & Continuous*)")
    a("(*                    Separator Film Dynamic Tension Levelling Machine                        *)")
    a("(* INDUSTRY DOMAIN  : Automotive & EV Battery Tech (Cell Stacking, Tension, & Quality Engine)*)")
    a("(* TECHNICAL SPECIFICATION MATRIX:                                                          *)")
    a("(*  - Dual-Arm Direct-Drive Linear Motor Pick-and-Place: 0.15s / sheet high-speed cycling,   *)")
    a("(*    anode copper foil (graphite/silicon) & cathode aluminum foil (NMC811/LFP) handling    *)")
    a("(*  - Continuous Zigzag Separator Web (9-16 um polyolefin/ceramic coated) dynamic dancer-roll*)")
    a("(*    compensating tension balancing (3.0 N to 6.5 N setpoint, +/- 0.15 N regulation band)  *)")
    a("(*  - Sub-Millimeter Vision Edge Alignment: Tri-axis CCD line-scan edge inspection (<5 um)  *)")
    a("(*  - Ultrasonic Multi-Point Tab Foil Spot Tacking: 20/40 kHz piezoceramic stack, sonotrode   *)")
    a("(*    closed-loop acoustic energy [J] and displacement [um] welding control                   *)")
    a("(*  - Confocal Laser Triangulation Height Profiling: real-time layer-by-layer stack height,   *)")
    a("(*    mechanical compaction press force [kN], and spring-back thickness verification        *)")
    a("(*  - Cyber-Physical Core: 8x8 State-Space (A,B,C,D) observer with Luenberger Gain Matrix L   *)")
    a("(*  - Model Predictive Control: Unrolled Receding Horizon (N=8) PGD with box & slew bounds   *)")
    a("(*  - High-Reliability TMR: 4x 2oo3 voting triads with 50ms discrepancy timers & degradation  *)")
    a("(*  - Machine State Machine: 17-State OMAC PackML with 16-Recipe Battery Product Matrix       *)")
    a("(*  - Alarm Management: ANSI/ISA-18.2 multi-tier alarms (HH, H, L, LL, deadband, debounce)  *)")
    a("(*  - Safety Architecture: ISO 13849-1 Category 4 / PL e dual-channel redundant interlocks   *)")
    a("(*  - Quality Analytics: Rolling 50-cell statistical SPC buffers computing Cp and Cpk indices *)")
    a("(* ========================================================================================= *)")
    a("")

    # VAR_INPUT
    a("VAR_INPUT")
    a("    (* --- System Control & Operator Interface Commands --- *)")
    a("    bPowerOn                            : BOOL;     (* Main Automation Control Power Bus Status [TRUE=Energized] *)")
    a("    bSafety_Circuit_Healthy             : BOOL;     (* ISO 13849-1 Cat 4 PL e Master Safety Bus Permissive [TRUE=Healthy] *)")
    a("    bCmd_Start                          : BOOL;     (* Operator HMI Cycle Automatic Production Start Pushbutton *)")
    a("    bCmd_Stop                           : BOOL;     (* Operator HMI Controlled Controlled Stop Pushbutton *)")
    a("    bCmd_Reset                          : BOOL;     (* Operator HMI Fault Reset / Alarm Acknowledge Pushbutton *)")
    a("    bCmd_Abort                          : BOOL;     (* Operator HMI Emergency Abort / Immediate Shutdown Pushbutton *)")
    a("    bCmd_Hold                           : BOOL;     (* Operator HMI Production Process Pause / Hold Command *)")
    a("    bCmd_Unhold                         : BOOL;     (* Operator HMI Production Process Resume / Unhold Command *)")
    a("    bCmd_Suspend                        : BOOL;     (* External Cell Line Upstream/Downstream Interlock Suspend Command *)")
    a("    bCmd_Unsuspend                      : BOOL;     (* External Cell Line Interlock Cleared / Unsuspend Command *)")
    a("    bCmd_ManualMode                     : BOOL;     (* Manual Machine Jogging & Maintenance Calibration Mode Enable *)")
    a("    bCmd_AutoMode                       : BOOL;     (* Automatic Continuous High-Speed Production Mode Enable *)")
    a("    iRecipeSelect                       : INT;      (* Active Battery Pouch Cell Product Recipe Selection Index [1..16] *)")
    a("    rSampleTime_s                       : REAL;     (* Fast PLC Synchronous Task Scan Interval [0.001..0.005 s] *)")
    a("")
    a("    (* --- Recipe Target Setpoints & Physical Tolerances --- *)")
    a("    rTargetSeparatorTension_N           : REAL;     (* Target Separator Film Longitudinal Transport Tension [N] *)")
    a("    rTargetStackLayerCount              : REAL;     (* Target Total Number of Stacking Layers per Finished Cell [layers] *)")
    a("    rTargetStackThickness_mm            : REAL;     (* Target Finished Pouch Cell Stack Nominal Height / Thickness [mm] *)")
    a("    rTargetClampForce_kN                : REAL;     (* Layer Compaction Press Bar Mechanical Clamping Force [kN] *)")
    a("    rTargetTackEnergy_J                 : REAL;     (* Ultrasonic Tab Spot Tacking Acoustic Energy Setpoint [J] *)")
    a("    rTargetTackWeldTime_ms              : REAL;     (* Ultrasonic Tab Spot Tacking Maximum Weld Pulse Time [ms] *)")
    a("    rSeparatorRoll_NominalWidth_mm      : REAL;     (* Separator Continuous Polyolefin Web Nominal Roll Width [mm] *)")
    a("    rSeparatorRoll_WebSpeed_m_min       : REAL;     (* Separator Web Linear Transport Speed Setpoint [m/min] *)")
    a("    rSeparatorRoll_Diameter_mm          : REAL;     (* Current Unwind Separator Reel Measured Core Diameter [mm] *)")
    a("")
    a("    (* --- Sensor Triad 1: 2oo3 Separator Web Tension Load Cells [N] --- *)")
    a("    rSeparatorTension_Raw_ChA_N         : REAL;     (* Separator Web Tension Measuring Roll Transducer Channel A [N] *)")
    a("    rSeparatorTension_Raw_ChB_N         : REAL;     (* Separator Web Tension Measuring Roll Transducer Channel B [N] *)")
    a("    rSeparatorTension_Raw_ChC_N         : REAL;     (* Separator Web Tension Measuring Roll Transducer Channel C [N] *)")
    a("")
    a("    (* --- Sensor Triad 2: 2oo3 Dynamic Dancer Roll Linear Displacement LVDTs [mm] --- *)")
    a("    rDancerPos_Raw_ChA_mm               : REAL;     (* Dynamic Dancer Roll Linear Displacement Sensor Channel A [mm] *)")
    a("    rDancerPos_Raw_ChB_mm               : REAL;     (* Dynamic Dancer Roll Linear Displacement Sensor Channel B [mm] *)")
    a("    rDancerPos_Raw_ChC_mm               : REAL;     (* Dynamic Dancer Roll Linear Displacement Sensor Channel C [mm] *)")
    a("")
    a("    (* --- Sensor Triad 3: 2oo3 Compaction Press Bar Force Load Cells [kN] --- *)")
    a("    rPressForce_Raw_ChA_kN              : REAL;     (* Stacking Press Bar Compaction Piezoelectric Load Cell Ch A [kN] *)")
    a("    rPressForce_Raw_ChB_kN              : REAL;     (* Stacking Press Bar Compaction Piezoelectric Load Cell Ch B [kN] *)")
    a("    rPressForce_Raw_ChC_kN              : REAL;     (* Stacking Press Bar Compaction Piezoelectric Load Cell Ch C [kN] *)")
    a("")
    a("    (* --- Sensor Triad 4: 2oo3 Stack Thickness Confocal Laser Profilers [mm] --- *)")
    a("    rLaserStackHeight_Raw_ChA_mm        : REAL;     (* Multi-Point Confocal Optical Laser Height Profiler Ch A [mm] *)")
    a("    rLaserStackHeight_Raw_ChB_mm        : REAL;     (* Multi-Point Confocal Optical Laser Height Profiler Ch B [mm] *)")
    a("    rLaserStackHeight_Raw_ChC_mm        : REAL;     (* Multi-Point Confocal Optical Laser Height Profiler Ch C [mm] *)")
    a("")
    a("    (* --- Sub-Millimeter Vision Inspection & Edge Alignment Transducers [um, mrad] --- *)")
    a("    rVision_AnodeOffset_X_um            : REAL;     (* CCD Line-Scan Vision Anode Sheet Lateral Edge Position Deviation [um] *)")
    a("    rVision_AnodeOffset_Y_um            : REAL;     (* CCD Line-Scan Vision Anode Sheet Longitudinal Feed Deviation [um] *)")
    a("    rVision_AnodeAngle_mrad             : REAL;     (* CCD Vision Anode Sheet In-Plane Theta Angular Skew [mrad] *)")
    a("    rVision_CathodeOffset_X_um          : REAL;     (* CCD Line-Scan Vision Cathode Sheet Lateral Edge Deviation [um] *)")
    a("    rVision_CathodeOffset_Y_um          : REAL;     (* CCD Line-Scan Vision Cathode Sheet Longitudinal Feed Deviation [um] *)")
    a("    rVision_CathodeAngle_mrad           : REAL;     (* CCD Vision Cathode Sheet In-Plane Theta Angular Skew [mrad] *)")
    a("    rVision_SeparatorWebOffset_um       : REAL;     (* Continuous Separator Film Edge Sensor Lateral Centerline Drift [um] *)")
    a("    bVision_InspectionValid             : BOOL;     (* Vision System Camera Strobe & Image Processing Data Valid Flag *)")
    a("")
    a("    (* --- Ultrasonic Tab Spot Tacking Feedback Transducers [deg C, W, um, kHz] --- *)")
    a("    rUltrasonic_SonotrodeTemp_degC      : REAL;     (* Ultrasonic Sonotrode Horn Non-Contact IR Pyrometer Temp [deg C] *)")
    a("    rUltrasonic_AnvilTemp_degC          : REAL;     (* Ultrasonic Lower Stacking Anvil Base Embedded RTD Temp [deg C] *)")
    a("    rUltrasonic_ActualPower_W           : REAL;     (* Ultrasonic Generator Instantaneous Delivered Acoustic Power [W] *)")
    a("    rUltrasonic_ActualCollapse_um       : REAL;     (* Ultrasonic Sonotrode Penetration / Foil Tab Collapse Height [um] *)")
    a("    rUltrasonic_GeneratorFreq_kHz       : REAL;     (* Ultrasonic Piezoceramic Resonant Operating Frequency [kHz] *)")
    a("")
    a("    (* --- Actuator & Motion Drive Diagnostics [deg C, m/s^2, mm] --- *)")
    a("    rMotorTemp_AnodeArm_degC            : REAL;     (* Left Linear Motor Direct-Drive Primary Stator Winding Temp [deg C] *)")
    a("    rMotorTemp_CathodeArm_degC          : REAL;     (* Right Linear Motor Direct-Drive Primary Stator Winding Temp [deg C] *)")
    a("    rMotorTemp_StackTable_degC          : REAL;     (* Reciprocating Z-Fold Table Direct-Drive Linear Motor Temp [deg C] *)")
    a("    rAnodeArm_ActualPos_mm              : REAL;     (* Left Anode Linear Arm Absolute Linear Optical Scale Position [mm] *)")
    a("    rCathodeArm_ActualPos_mm            : REAL;     (* Right Cathode Linear Arm Absolute Linear Optical Scale Pos [mm] *)")
    a("    rStackTable_ActualPos_mm            : REAL;     (* Reciprocating Z-Fold Stacking Table Linear Scale Position [mm] *)")
    a("")
    a("    (* --- Pneumatics & Fluidics Feedback [bar, mbar] --- *)")
    a("    rPneumaticSupplyPressure_bar        : REAL;     (* Factory Dry Compressed Air Main Header Line Pressure [bar] *)")
    a("    rVacuumLevel_AnodeArm_mbar          : REAL;     (* Left Anode Vacuum Suction End-Effector Venturi Pressure [mbar] *)")
    a("    rVacuumLevel_CathodeArm_mbar        : REAL;     (* Right Cathode Vacuum Suction End-Effector Venturi Pressure [mbar] *)")
    a("")
    a("    (* --- ISO 13849-1 Cat 4 PL e Safety Hardware Inputs --- *)")
    a("    bSafety_EStop_ChA                   : BOOL;     (* Dual-Channel Emergency Stop Pushbutton Circuit A Contact *)")
    a("    bSafety_EStop_ChB                   : BOOL;     (* Dual-Channel Emergency Stop Pushbutton Circuit B Contact *)")
    a("    bSafety_LightCurtain_OSSD1          : BOOL;     (* Front Optical Safety Light Curtain Active OSSD Channel 1 *)")
    a("    bSafety_LightCurtain_OSSD2          : BOOL;     (* Front Optical Safety Light Curtain Active OSSD Channel 2 *)")
    a("    bSafety_GuardDoor_ChA               : BOOL;     (* Interlocked Enclosure Access Maintenance Door Safety Switch Ch A *)")
    a("    bSafety_GuardDoor_ChB               : BOOL;     (* Interlocked Enclosure Access Maintenance Door Safety Switch Ch B *)")
    a("    bSafety_PneumaticDump_EDM           : BOOL;     (* Dual-Channel Safety Pneumatic Exhaust Dump Valve Spool Monitor EDM *)")
    a("    bSafety_ServoSTO_EDM                : BOOL;     (* Linear Motor Safe Torque Off (STO) Contactor Diagnostic EDM *)")
    a("    bSafety_UltrasonicCutoff_EDM        : BOOL;     (* Ultrasonic Generator Safety Power Isolation Relay Auxiliary EDM *)")
    a("END_VAR")
    a("")

    # VAR_OUTPUT
    a("VAR_OUTPUT")
    a("    (* --- Cell Operating Status & Ready Indications --- *)")
    a("    bStatus_Ready                       : BOOL;     (* Automated Z-Fold Stacking Machine In Ready State for Run Cycle *)")
    a("    bStatus_Running                     : BOOL;     (* Machine Active High-Speed Production Cycling In Progress *)")
    a("    bStatus_HoldActive                  : BOOL;     (* Machine In PackML HELD State (Awaiting Material / User Action) *)")
    a("    bStatus_Suspended                   : BOOL;     (* Machine In PackML SUSPENDED State (Line Interlock Active) *)")
    a("    bStatus_FaultActive                 : BOOL;     (* Critical Process Alarm Interlock Active — Machine Tripped *)")
    a("    bStatus_WarningActive               : BOOL;     (* Moderate Process Warning Active (Non-Tripping Degraded Mode) *)")
    a("    iStatus_PackML_State                : INT;      (* OMAC PackML Machine State Register Enumeration [0..17] *)")
    a("    iStatus_PackML_SubState             : INT;      (* Stacking Process Production Execution Sub-State Phase [0..8] *)")
    a("")
    a("    (* --- Cyber-Physical Actuator Control Commands [Nm, bar, mm/s, %, mm] --- *)")
    a("    rCmd_UnwindMotorTorque_Nm           : REAL;     (* Continuous Separator Film Unwind Servo Motor Braking Torque [Nm] *)")
    a("    rCmd_DancerActuatorPress_bar        : REAL;     (* Dynamic Dancer Low-Friction Voice Coil / Cylinder Air Pressure [bar] *)")
    a("    rCmd_EPC_LateralVelocity_mm_s       : REAL;     (* Edge Position Controller (EPC) Steering Guide Traverse Speed [mm/s] *)")
    a("    rCmd_UltrasonicPower_pct            : REAL;     (* Ultrasonic Acoustic Generator Power Amplitude Modulation Trim [%] *)")
    a("    rCmd_PressBarPosition_mm            : REAL;     (* Stacking Press Bar Dynamic Compression Gap Target Setpoint [mm] *)")
    a("    rCmd_AnodeLinearMotorVel_mm_s       : REAL;     (* Left Anode Linear Motor Arm Dynamic Velocity Feedforward [mm/s] *)")
    a("    rCmd_CathodeLinearMotorVel_mm_s     : REAL;     (* Right Cathode Linear Motor Arm Dynamic Velocity Feedforward [mm/s] *)")
    a("    rCmd_StackTableVelocity_mm_s        : REAL;     (* Reciprocating Z-Fold Stacking Table Dynamic Traverse Speed [mm/s] *)")
    a("")
    a("    (* --- Solenoid Actuators & Digital Triggers --- *)")
    a("    bCmd_AnodeSuction_Valve             : BOOL;     (* Left Anode Vacuum Suction Multi-Zone Solenoid Energize Command *)")
    a("    bCmd_AnodeBlowOff_Valve             : BOOL;     (* Left Anode Vacuum Break / Positive Air Pulse Solenoid Trigger *)")
    a("    bCmd_CathodeSuction_Valve           : BOOL;     (* Right Cathode Vacuum Suction Multi-Zone Solenoid Energize Command *)")
    a("    bCmd_CathodeBlowOff_Valve           : BOOL;     (* Right Cathode Vacuum Break / Positive Air Pulse Solenoid Trigger *)")
    a("    bCmd_UltrasonicTrigger              : BOOL;     (* Ultrasonic Generator Acoustic Weld Pulse Gate Trigger Output *)")
    a("    bCmd_CompactionPress_Clamp          : BOOL;     (* Compaction Press Bar Pneumatic Clamping Down-Stroke Solenoid *)")
    a("    bCmd_SeparatorCutter_Trigger        : BOOL;     (* Finished Cell Separator Guillotine Knife Cut Solenoid Trigger *)")
    a("    bCmd_MagazineEject_Advance          : BOOL;     (* Completed Cell Core Magazine Eject Transfer Cylinder Solenoid *)")
    a("")
    a("    (* --- High-Reliability 2oo3 TMR Voted Process Variables --- *)")
    a("    rAct_VotedSeparatorTension_N        : REAL;     (* 2oo3 Voted Separator Film Longitudinal Transport Tension [N] *)")
    a("    rAct_VotedDancerPosition_mm         : REAL;     (* 2oo3 Voted Dynamic Dancer Roll Linear Displacement [mm] *)")
    a("    rAct_VotedPressForce_kN             : REAL;     (* 2oo3 Voted Compaction Press Clamping Bar Mechanical Force [kN] *)")
    a("    rAct_VotedStackHeight_mm            : REAL;     (* 2oo3 Voted Finished Battery Cell Stack Total Thickness [mm] *)")
    a("")
    a("    (* --- Cyber-Physical Observer Estimated States --- *)")
    a("    rAct_EstimatedTension_N             : REAL;     (* Observer Model Estimated Separator Web Dynamic Tension [N] *)")
    a("    rAct_EstimatedDancerError_mm        : REAL;     (* Observer Model Estimated Dancer Roll Position Deviation [mm] *)")
    a("    rAct_EstimatedWebVelocity_m_min     : REAL;     (* Observer Model Estimated Separator Film Line Transport Speed [m/min] *)")
    a("    rAct_EstimatedTablePos_mm           : REAL;     (* Observer Model Estimated Stacking Table Reciprocating Position [mm] *)")
    a("    rAct_EstimatedAnodeEdge_um          : REAL;     (* Observer Model Estimated Anode Foil Lateral Edge Offset [um] *)")
    a("    rAct_EstimatedCathodeEdge_um        : REAL;     (* Observer Model Estimated Cathode Foil Lateral Edge Offset [um] *)")
    a("    rAct_EstimatedStackThickness_um     : REAL;     (* Observer Model Estimated Layer Compaction Height Deviation [um] *)")
    a("    rAct_EstimatedWeldTemp_degC         : REAL;     (* Observer Model Estimated Tab Ultrasonic Interface Temp [deg C] *)")
    a("")
    a("    (* --- Production Counters & Quality Metrics --- *)")
    a("    rAct_CurrentLayerCount              : REAL;     (* Current Completed Foil Layers in Active Stacking Nest [layers] *)")
    a("    rAct_TotalCellsProduced             : REAL;     (* Total Verified Good Pouch Cell Stacks Produced in Batch [units] *)")
    a("    rAct_TotalCellsRejected             : REAL;     (* Total Defective Rejected Pouch Cells Diverted to Reject Bin [units] *)")
    a("    rAct_OverhangMargin_Anode_um        : REAL;     (* Measured Anode-to-Cathode Foil Overhang Safety Margin [um] *)")
    a("    rAct_OverhangMargin_Cathode_um      : REAL;     (* Measured Cathode-to-Separator Web Overhang Safety Margin [um] *)")
    a("    rAct_LastCycleTime_s                : REAL;     (* Measured Stacking Cycle Duration for Preceding Single Sheet [s] *)")
    a("")
    a("    (* --- Rolling 50-Cell Statistical Process Control (SPC) Capability Indices --- *)")
    a("    rSPC_Cpk_Thickness                  : REAL;     (* Rolling 50-Cell Process Capability Index Cpk for Stack Thickness *)")
    a("    rSPC_Cpk_Overhang                   : REAL;     (* Rolling 50-Cell Process Capability Index Cpk for Anode Overhang *)")
    a("    rSPC_Cpk_Tension                    : REAL;     (* Rolling 50-Cell Process Capability Index Cpk for Web Tension Stability *)")
    a("    rSPC_Cpk_TackEnergy                 : REAL;     (* Rolling 50-Cell Process Capability Index Cpk for Ultrasonic Energy *)")
    a("")
    a("    (* --- Safety System Actuation Permissives --- *)")
    a("    bCmd_SafetyPneumaticDump_Energize   : BOOL;     (* Dual-Channel Safety Pneumatic Exhaust Valve Permissive [TRUE=Energized] *)")
    a("    bCmd_ServoSTO_Permissive            : BOOL;     (* Linear Motor Safe Torque Off (STO) Safety Permissive [TRUE=Released] *)")
    a("    bCmd_UltrasonicSafetyCutoff_Release : BOOL;     (* Ultrasonic Generator Acoustic Power Safety Relay Permissive *)")
    a("")
    a("    (* --- 32-Bit Bit-Packed Industrial Telemetry Registers --- *)")
    a("    dwStatus_MachineRegister            : DWORD;    (* Bit-Packed Overall Machine Operational Status Register *)")
    a("    dwStatus_SafetyRegister             : DWORD;    (* Bit-Packed ISO 13849-1 Cat 4 PL e Safety System Register *)")
    a("    dwStatus_AlarmRegister_Crit         : DWORD;    (* Bit-Packed ANSI/ISA-18.2 Critical Emergency Alarm Register *)")
    a("    dwStatus_AlarmRegister_Warn         : DWORD;    (* Bit-Packed ANSI/ISA-18.2 Warning & Advisory Alarm Register *)")
    a("    dwStatus_MPC_Diagnostics            : DWORD;    (* Bit-Packed Model Predictive Control Performance Diagnostics Register *)")
    a("END_VAR")
    a("")

    # VAR (Internal)
    a("VAR")
    a("    (* ========================================================================================= *)")
    a("    (* INTERNAL STATE VARIABLES — FIRST-PRINCIPLES CYBER-PHYSICAL SYSTEM MATRICES (8x8, 8x4, 4x8) *)")
    a("    (* ========================================================================================= *)")
    a("    (* Discrete State Space: x[k+1] = A * x[k] + B * u[k] + L * (y[k] - C * x[k] - D * u[k])   *)")
    a("    (* State Vector x[1..8]:                                                                     *)")
    a("    (*   x[1] : Separator Web Longitudinal Tension T_sep [N]                                     *)")
    a("    (*   x[2] : Dynamic Dancer Roll Position Error y_dancer [mm]                                *)")
    a("    (*   x[3] : Separator Film Web Line Velocity v_web [m/min]                                   *)")
    a("    (*   x[4] : Reciprocating Z-Fold Table Position Error p_table [mm]                           *)")
    a("    (*   x[5] : Anode Sheet Lateral Edge Alignment Offset delta_anode [um]                      *)")
    a("    (*   x[6] : Cathode Sheet Lateral Edge Alignment Offset delta_cathode [um]                  *)")
    a("    (*   x[7] : Cell Stack Layer Compaction Thickness Deviation Delta_h [um]                    *)")
    a("    (*   x[8] : Tab Ultrasonic Spot Tack Interface Temp T_weld [deg C]                           *)")
    a("    (* Control Input Vector u[1..4]:                                                             *)")
    a("    (*   u[1] : Separator Unwind Reel Servo Torque Trim M_unwind [Nm]                            *)")
    a("    (*   u[2] : Dynamic Dancer Voice Coil / Cylinder Pressure Trim P_dancer [bar]                *)")
    a("    (*   u[3] : Web Edge Guide (EPC) Steering Traverse Speed v_epc [mm/s]                       *)")
    a("    (*   u[4] : Ultrasonic Tab Tack Generator Power Amplitude Modulation Trim A_us [%]           *)")
    a("    (* Output Vector y[1..4]:                                                                    *)")
    a("    (*   y[1] : 2oo3 Voted Separator Web Tension T_voted [N]                                     *)")
    a("    (*   y[2] : 2oo3 Voted Dancer Roll Displacement y_voted [mm]                                 *)")
    a("    (*   y[3] : CCD Vision Measured Foil Overhang Edge Alignment Offset delta_voted [um]         *)")
    a("    (*   y[4] : 2oo3 Voted Finished Cell Stack Thickness h_voted [um]                            *)")
    a("    (* ========================================================================================= *)")
    a("")

    # State Space Matrices A[8,8]
    a("    (* 8x8 Discrete State-Space System Dynamic Transition Matrix A *)")
    for r in range(1, 9):
        for c in range(1, 9):
            # Give realistic physical values
            if r == c:
                val = 0.965 - (r * 0.015)
            elif (r == 1 and c == 2): # Tension coupled to dancer displacement
                val = 0.082
            elif (r == 2 and c == 1): # Dancer movement coupled to web tension
                val = -0.045
            elif (r == 1 and c == 3): # Tension coupled to web transport speed
                val = -0.058
            elif (r == 2 and c == 4): # Dancer coupled to reciprocating table motion
                val = 0.034
            elif (r == 5 and c == 3): # Anode edge drift coupled to web line speed
                val = 0.021
            elif (r == 6 and c == 3): # Cathode edge drift coupled to web line speed
                val = 0.019
            elif (r == 7 and c == 4): # Stack compaction height coupled to table motion
                val = 0.012
            elif (r == 8 and c == 7): # Ultrasonic tack temp coupled to layer compaction
                val = 0.027
            else:
                val = 0.0012 * ((r * 3 + c * 7) % 5)
            a(f"    rA_{r}_{c} : REAL := {val:.6f}; (* Plant State Dynamic Coupling A[{r},{c}] *)")
    a("")

    # Control Input Matrix B[8,4]
    a("    (* 8x4 Discrete State-Space Control Input Actuation Matrix B *)")
    for r in range(1, 9):
        for c in range(1, 4+1):
            if r == 1 and c == 1: # Unwind torque affects separator tension directly
                val = -0.342000
            elif r == 2 and c == 2: # Dancer pressure directly acts on dancer displacement
                val = 0.485000
            elif r == 1 and c == 2: # Dancer pressure influences separator tension
                val = 0.178000
            elif r == 5 and c == 3: # EPC lateral velocity acts on anode sheet alignment
                val = 0.620000
            elif r == 6 and c == 3: # EPC lateral velocity acts on cathode sheet alignment
                val = 0.585000
            elif r == 8 and c == 4: # Ultrasonic power amplitude acts on weld interface temp
                val = 1.250000
            elif r == 7 and c == 2: # Dancer dynamic pressure stabilizes stack laydown
                val = 0.035000
            elif r == 3 and c == 1: # Unwind torque affects transport velocity
                val = 0.092000
            else:
                val = 0.000500 * ((r * 2 + c * 3) % 4)
            a(f"    rB_{r}_{c} : REAL := {val:.6f}; (* Actuator Coupling Matrix B[{r},{c}] *)")
    a("")

    # Measurement Matrix C[4,8]
    a("    (* 4x8 Discrete State-Space Measurement Mapping Matrix C *)")
    for r in range(1, 4+1):
        for c in range(1, 9):
            if r == 1 and c == 1: # y1 measures Tension x1
                val = 1.000000
            elif r == 2 and c == 2: # y2 measures Dancer Position x2
                val = 1.000000
            elif r == 3 and c == 5: # y3 measures Anode Edge Offset x5
                val = 0.500000
            elif r == 3 and c == 6: # y3 measures Cathode Edge Offset x6
                val = 0.500000
            elif r == 4 and c == 7: # y4 measures Stack Thickness x7
                val = 1.000000
            else:
                val = 0.000000
            a(f"    rC_{r}_{c} : REAL := {val:.6f}; (* Measurement Coupling Matrix C[{r},{c}] *)")
    a("")

    # Feedthrough Matrix D[4,4]
    a("    (* 4x4 Discrete State-Space Direct Feedthrough Matrix D *)")
    for r in range(1, 4+1):
        for c in range(1, 4+1):
            val = 0.000000
            a(f"    rD_{r}_{c} : REAL := {val:.6f}; (* Feedthrough Matrix D[{r},{c}] *)")
    a("")

    # Luenberger Observer Gain Matrix L[8,4]
    a("    (* 8x4 Cyber-Physical Luenberger Observer Pole-Placement Gain Matrix L *)")
    for r in range(1, 9):
        for c in range(1, 4+1):
            if r == 1 and c == 1:
                val = 0.285000
            elif r == 2 and c == 2:
                val = 0.312000
            elif r == 3 and c == 1:
                val = 0.045000
            elif r == 4 and c == 2:
                val = 0.038000
            elif r == 5 and c == 3:
                val = 0.295000
            elif r == 6 and c == 3:
                val = 0.280000
            elif r == 7 and c == 4:
                val = 0.340000
            elif r == 8 and c == 4:
                val = 0.065000
            else:
                val = 0.001500 * ((r * 5 + c * 2) % 3)
            a(f"    rL_{r}_{c} : REAL := {val:.6f}; (* Observer Gain L[{r},{c}] *)")
    a("")

    # Cyber-Physical Observer Internal State Vectors
    a("    (* Cyber-Physical Observer State Estimation Registers *)")
    for r in range(1, 9):
        a(f"    rX_State_{r}                        : REAL := 0.0;     (* Plant Internal State Register x[{r}] *)")
        a(f"    rX_Hat_{r}                          : REAL := 0.0;     (* Observer Estimated State Register x_hat[{r}] *)")
        a(f"    rX_Hat_Prior_{r}                    : REAL := 0.0;     (* Prior Time Step Estimated State Register x_hat_prior[{r}] *)")
    for r in range(1, 5):
        a(f"    rY_Est_{r}                          : REAL := 0.0;     (* Observer Model Synthesized Output y_hat[{r}] *)")
        a(f"    rY_Err_{r}                          : REAL := 0.0;     (* Innovation Residual Error y[{r}] - y_hat[{r}] *)")
        a(f"    rU_Prev_{r}                         : REAL := 0.0;     (* Prior Cycle Actuator Command Register u_prev[{r}] *)")
    a("")

    # Unrolled N=8 MPC Internal Variables
    a("    (* ========================================================================================= *)")
    a("    (* MODEL PREDICTIVE CONTROL (MPC) RECEDING-HORIZON INTERNAL REGISTERS (N=8, nx=8, nu=4)     *)")
    a("    (* ========================================================================================= *)")
    a("    (* Dynamic State Reference Targets x_ref[1..8] *)")
    for r in range(1, 9):
        a(f"    rMPC_Ref_{r}                        : REAL := 0.0;     (* Trajectory Target Reference Setpoint x_ref[{r}] *)")
    a("")

    a("    (* Horizon Prediction State Rollout Registers x_pred[h, 1..8] across h=1..8 *)")
    for h in range(1, 9):
        for i in range(1, 9):
            a(f"    rMPC_X_{h}_{i}                      : REAL := 0.0;     (* Predicted State x_pred[h={h}, i={i}] *)")
            a(f"    rMPC_E_{h}_{i}                      : REAL := 0.0;     (* Predicted State Error e[h={h}, i={i}] *)")
    a("")

    a("    (* Horizon Control Sequence u_seq[h, 1..4] across h=0..7 *)")
    for h in range(8):
        for j in range(1, 5):
            a(f"    rMPC_U_{h}_{j}                      : REAL := 0.0;     (* Receding Control Trajectory u[h={h}, j={j}] *)")
            a(f"    rMPC_DU_{h}_{j}                     : REAL := 0.0;     (* Receding Control Delta Slew du[h={h}, j={j}] *)")
            a(f"    rMPC_GradU_{h}_{j}                  : REAL := 0.0;     (* Adjoint Sensitivity Gradient grad_J[h={h}, j={j}] *)")
    a("")

    a("    (* Quadratic Cost Weighting Matrices Q[1..8], R[1..4], P[1..8] *)")
    q_weights = [12.5, 8.4, 4.2, 5.0, 15.0, 14.5, 18.0, 3.5]
    r_weights = [2.8, 1.9, 3.2, 0.85]
    p_weights = [28.0, 19.5, 9.8, 12.0, 35.0, 34.0, 42.0, 8.2]
    for i in range(1, 9):
        a(f"    rMPC_Q_{i}                          : REAL := {q_weights[i-1]:.2f};     (* State Quadratic Tracking Penalty Q[{i}] *)")
    for j in range(1, 5):
        a(f"    rMPC_R_{j}                          : REAL := {r_weights[j-1]:.2f};     (* Control Slew-Rate Quadratic Penalty R[{j}] *)")
    for i in range(1, 9):
        a(f"    rMPC_P_{i}                          : REAL := {p_weights[i-1]:.2f};     (* Terminal Horizon Penalty Weight P[{i}] *)")
    a("")

    a("    (* Projected Gradient Descent (PGD) Step Sizes alpha[1..4] *)")
    step_sizes = [0.0042, 0.0035, 0.0028, 0.0055]
    for j in range(1, 5):
        a(f"    rMPC_StepAlpha_{j}                  : REAL := {step_sizes[j-1]:.5f};   (* PGD Convergence Gradient Step Size alpha[{j}] *)")
    a("")

    a("    (* Control Box Constraints & Slew-Rate Saturation Bounds *)")
    u_min = [-15.0, 0.5, -80.0, 0.0]
    u_max = [15.0, 7.5, 80.0, 100.0]
    du_max = [2.5, 0.8, 15.0, 10.0]
    for j in range(1, 5):
        a(f"    rMPC_Umin_{j}                       : REAL := {u_min[j-1]:.2f};     (* Actuator Minimum Lower Box Bound u_min[{j}] *)")
        a(f"    rMPC_Umax_{j}                       : REAL := {u_max[j-1]:.2f};     (* Actuator Maximum Upper Box Bound u_max[{j}] *)")
        a(f"    rMPC_DUmax_{j}                      : REAL := {du_max[j-1]:.2f};     (* Actuator Maximum Slew-Rate Bound du_max[{j}] *)")
    a("")

    a("    (* MPC Objective Cost Functional Evaluators *)")
    a("    rMPC_StageCostAccum                 : REAL := 0.0;     (* Horizon Stage Quadratic Cost Sum J_stage *)")
    a("    rMPC_ControlCostAccum               : REAL := 0.0;     (* Horizon Actuator Slew Energy Quadratic Sum J_control *)")
    a("    rMPC_TerminalCost                   : REAL := 0.0;     (* Horizon Terminal State Tracking Penalty J_terminal *)")
    a("    rMPC_CostObjective                  : REAL := 0.0;     (* Total Scaled Receding Horizon Cost Functional J_total *)")
    a("")

    # 2oo3 TMR Voting Structures
    a("    (* ========================================================================================= *)")
    a("    (* TRIPLE MODULAR REDUNDANCY (2oo3 TMR) SENSOR VOTING STRUCTURES ACROSS 4 PROCESS CHANNELS  *)")
    a("    (* ========================================================================================= *)")
    triads = [
        ("Tension", "Separator Film Longitudinal Tension Transducers [N]", 0.35, "N"),
        ("Dancer", "Dynamic Dancer Roll Linear Displacement LVDTs [mm]", 1.25, "mm"),
        ("PressForce", "Compaction Press Bar Clamping Piezo Load Cells [kN]", 0.40, "kN"),
        ("LaserHeight", "Confocal Optical Laser Height Profilers [mm]", 0.08, "mm"),
    ]
    for t_name, t_desc, dev_tol, unit in triads:
        a(f"    (* --- Triad {t_name}: {t_desc} --- *)")
        for ch in ["A", "B", "C"]:
            a(f"    rTMR_{t_name}_Filt_Ch{ch}          : REAL := 0.0;     (* First-Order Low-Pass Filtered Signal Ch{ch} [{unit}] *)")
            a(f"    bTMR_{t_name}_Ch{ch}_Healthy        : BOOL := TRUE;    (* Operational Integrity Health Bit Ch{ch} *)")
            a(f"    rTMR_{t_name}_Ch{ch}_DiscrepTimer   : REAL := 0.0;     (* Persistence Qualification Timer for Channel Fault Ch{ch} [s] *)")
        a(f"    rTMR_{t_name}_DevAB                 : REAL := 0.0;     (* Inter-Channel Deviation Magnitude |ChA - ChB| [{unit}] *)")
        a(f"    rTMR_{t_name}_DevBC                 : REAL := 0.0;     (* Inter-Channel Deviation Magnitude |ChB - ChC| [{unit}] *)")
        a(f"    rTMR_{t_name}_DevCA                 : REAL := 0.0;     (* Inter-Channel Deviation Magnitude |ChC - ChA| [{unit}] *)")
        a(f"    rTMR_{t_name}_DevThreshold          : REAL := {dev_tol:.4f};   (* Maximum Permissible Inter-Channel Deviation [{unit}] *)")
        a(f"    iTMR_{t_name}_HealthyCount          : INT := 3;        (* Active Healthy Sensor Count [0..3] *)")
        a(f"    iTMR_{t_name}_DegradedMode          : INT := 0;        (* Degradation State: 0=3oo3, 1=1oo2(Degraded), 2=Single, 3=Fault *)")
        a(f"    rTMR_{t_name}_Voted                 : REAL := 0.0;     (* Raw Mathematical Voted Output Result [{unit}] *)")
        a(f"    rTMR_{t_name}_Voted_Prev            : REAL := 0.0;     (* Preceding Scan Cycle Output for Slew Rate Limiting [{unit}] *)")
        a(f"    rTMR_{t_name}_MaxSlewRate           : REAL := {dev_tol * 4.0:.4f};   (* Slew Rate Clamping Limit per Execution Scan [{unit}/scan] *)")
        a(f"    bTMR_{t_name}_TotalFailure          : BOOL := FALSE;   (* Catastrophic Sensor Loss Trip Permissive Interlock *)")
        a("")

    # 17-State OMAC PackML Finite State Machine Variables
    a("    (* ========================================================================================= *)")
    a("    (* DETERMINISTIC 17-STATE OMAC PackML PRODUCTION FINITE STATE MACHINE (ISA-TR88.00.02)       *)")
    a("    (* ========================================================================================= *)")
    a("    iFSM_State                          : INT := 0;        (* Primary PackML Operational State Index [0..17] *)")
    a("    iFSM_PrevState                      : INT := 0;        (* Previous Scan PackML State Index for Transition Edge Detection *)")
    a("    iFSM_ExecSubState                   : INT := 0;        (* High-Speed Stacking Sequence Execution Sub-State [0..8] *)")
    a("    rFSM_StateTimer_s                   : REAL := 0.0;     (* Continuous State Dwell Elapsed Timer [s] *)")
    a("    rFSM_SubStateTimer_s                : REAL := 0.0;     (* Continuous Sub-State Dwell Elapsed Timer [s] *)")
    a("    rFSM_RampFactor                     : REAL := 0.0;     (* Normalized Bumpless Process Activation Ramp Factor [0.0..1.0] *)")
    a("    bFSM_SubStateComplete               : BOOL := FALSE;   (* Current Stacking Sequence Step Handshake Completed *)")
    a("    bFSM_CycleComplete                  : BOOL := FALSE;   (* Single Pouch Cell Full Foil Stacking Cycle Done Flag *)")
    a("    iActiveRecipeIndex                  : INT := 1;        (* Currently Latched Product Recipe Parameter Set Index [1..16] *)")
    a("")

    a("    (* 16-Recipe Battery Pouch Cell Operational Parameter Storage Matrix *)")
    for r in range(1, 17):
        a(f"    (* Recipe {r:02d} Configuration Parameters *)")
        a(f"    rRecipe_{r:02d}_TargetLayers        : REAL := {40.0 + (r * 4.0):.1f}; (* Nominal Layer Count [layers] *)")
        a(f"    rRecipe_{r:02d}_TargetTension_N     : REAL := {3.2 + (r * 0.18):.2f}; (* Separator Web Target Tension [N] *)")
        a(f"    rRecipe_{r:02d}_NominalThickness_mm : REAL := {10.5 + (r * 0.65):.2f}; (* Total Stack Finished Height [mm] *)")
        a(f"    rRecipe_{r:02d}_PressForce_kN       : REAL := {3.5 + (r * 0.22):.2f}; (* Mechanical Compaction Clamping Force [kN] *)")
        a(f"    rRecipe_{r:02d}_TackEnergy_J        : REAL := {120.0 + (r * 8.5):.1f}; (* Ultrasonic Tab Tack Energy [J] *)")
        a(f"    rRecipe_{r:02d}_TackWeldTime_ms     : REAL := {140.0 + (r * 5.0):.1f}; (* Maximum Weld Pulse Time [ms] *)")
        a(f"    rRecipe_{r:02d}_MaxOverhangErr_um   : REAL := {120.0 - (r * 2.0):.1f}; (* Maximum Allowable Edge Overhang Error [um] *)")
    a("")

    # ANSI/ISA-18.2 Process Alarm Matrix Variables
    a("    (* ========================================================================================= *)")
    a("    (* ANSI/ISA-18.2 MULTI-TIER PROCESS ALARM DEFINITIONS (HH, H, L, LL, DEADBAND, DEBOUNCE)    *)")
    a("    (* ========================================================================================= *)")
    alarm_vars = [
        ("Tension", "Separator Film Web Tension", "N", 2.2, 2.8, 6.2, 7.5, 0.25),
        ("DancerPos", "Dynamic Dancer Roll Displacement", "mm", -18.0, -12.0, 12.0, 18.0, 1.0),
        ("AnodeOverhang", "Anode Sheet Lateral Edge Overhang", "um", -150.0, -90.0, 90.0, 150.0, 10.0),
        ("CathodeOverhang", "Cathode Sheet Lateral Edge Overhang", "um", -140.0, -85.0, 85.0, 140.0, 10.0),
        ("PressForce", "Stack Compaction Bar Clamping Force", "kN", 1.8, 2.6, 7.8, 8.8, 0.3),
        ("StackThickness", "Cell Stack Finished Thickness Deviation", "um", -350.0, -200.0, 200.0, 350.0, 25.0),
        ("TackEnergy", "Ultrasonic Tab Tacking Acoustic Energy", "J", 60.0, 90.0, 280.0, 340.0, 10.0),
        ("SonotrodeTemp", "Ultrasonic Horn Sonotrode IR Temperature", "deg C", 10.0, 18.0, 75.0, 95.0, 3.0),
        ("MotorTemp", "Linear Motor Stator Direct-Drive Winding Temp", "deg C", 15.0, 22.0, 80.0, 105.0, 4.0),
        ("VacuumLevel", "Vacuum Suction Gripper Header Vacuum Level", "mbar", -880.0, -780.0, -350.0, -220.0, 30.0),
    ]
    for name, desc, unit, ll, l, h, hh, db in alarm_vars:
        a(f"    (* --- Alarm Set: {name} ({desc} [{unit}]) --- *)")
        a(f"    rAlarm_{name}_Lim_LL                : REAL := {ll:.2f};     (* Low-Low Trip Limit [{unit}] *)")
        a(f"    rAlarm_{name}_Lim_L                 : REAL := {l:.2f};     (* Low Advisory Limit [{unit}] *)")
        a(f"    rAlarm_{name}_Lim_H                 : REAL := {h:.2f};     (* High Advisory Limit [{unit}] *)")
        a(f"    rAlarm_{name}_Lim_HH                : REAL := {hh:.2f};     (* High-High Trip Limit [{unit}] *)")
        a(f"    rAlarm_{name}_Deadband              : REAL := {db:.2f};     (* Clearance Hysteresis Deadband [{unit}] *)")
        a(f"    rAlarm_{name}_Debounce_s            : REAL := 0.080;   (* Trip Persistence Debounce Filter Time [s] *)")
        a(f"    rAlarm_{name}_Timer_LL              : REAL := 0.0;     (* Elapsed Debounce Counter Low-Low [s] *)")
        a(f"    rAlarm_{name}_Timer_L               : REAL := 0.0;     (* Elapsed Debounce Counter Low [s] *)")
        a(f"    rAlarm_{name}_Timer_H               : REAL := 0.0;     (* Elapsed Debounce Counter High [s] *)")
        a(f"    rAlarm_{name}_Timer_HH              : REAL := 0.0;     (* Elapsed Debounce Counter High-High [s] *)")
        a(f"    bAlarm_{name}_Active_LL             : BOOL := FALSE;   (* Qualified Latched Trip Condition Low-Low *)")
        a(f"    bAlarm_{name}_Active_L              : BOOL := FALSE;   (* Qualified Advisory Condition Low *)")
        a(f"    bAlarm_{name}_Active_H              : BOOL := FALSE;   (* Qualified Advisory Condition High *)")
        a(f"    bAlarm_{name}_Active_HH             : BOOL := FALSE;   (* Qualified Latched Trip Condition High-High *)")
        a(f"    bAlarm_{name}_Ack_LL                : BOOL := FALSE;   (* Operator Acknowledged Flag Low-Low *)")
        a(f"    bAlarm_{name}_Ack_L                 : BOOL := FALSE;   (* Operator Acknowledged Flag Low *)")
        a(f"    bAlarm_{name}_Ack_H                 : BOOL := FALSE;   (* Operator Acknowledged Flag High *)")
        a(f"    bAlarm_{name}_Ack_HH                : BOOL := FALSE;   (* Operator Acknowledged Flag High-High *)")
        a(f"    bAlarm_{name}_Shelved               : BOOL := FALSE;   (* Maintenance Suppressed / Shelved Bypass Flag *)")
        a("")

    # ISO 13849-1 Cat 4 PL e Safety Hardware Variables
    a("    (* ========================================================================================= *)")
    a("    (* ISO 13849-1 CATEGORY 4 / PL e SAFETY HARDWARE CROSS-MONITORING & INTERLOCK REGISTERS      *)")
    a("    (* ========================================================================================= *)")
    a("    rSafety_EStop_DiscrepTimer_s        : REAL := 0.0;     (* Dual-Channel E-Stop Contact Discrepancy Timer [s] *)")
    a("    rSafety_LightCurtain_DiscrepTimer_s : REAL := 0.0;     (* Optical OSSD1/2 Channel Discrepancy Timer [s] *)")
    a("    rSafety_GuardDoor_DiscrepTimer_s    : REAL := 0.0;     (* Access Interlock Door Contact Discrepancy Timer [s] *)")
    a("    rSafety_PneumaticDump_EDMTimer_s    : REAL := 0.0;     (* Safety Dump Valve Spool Movement Feedback EDM Timer [s] *)")
    a("    rSafety_ServoSTO_EDMTimer_s         : REAL := 0.0;     (* Linear Motor Safe Torque Off (STO) Feedback EDM Timer [s] *)")
    a("    rSafety_UltrasonicEDMTimer_s        : REAL := 0.0;     (* Ultrasonic Generator Safety Cutoff Relay Feedback Timer [s] *)")
    a("    bSafety_EStop_DiscrepFault          : BOOL := FALSE;   (* E-Stop Channel Discrepancy Latched Fault *)")
    a("    bSafety_LightCurtain_DiscrepFault   : BOOL := FALSE;   (* Light Curtain OSSD Discrepancy Latched Fault *)")
    a("    bSafety_GuardDoor_DiscrepFault      : BOOL := FALSE;   (* Guard Door Contact Discrepancy Latched Fault *)")
    a("    bSafety_PneumaticDump_EDMFault      : BOOL := FALSE;   (* Pneumatic Dump Valve Spool Mismatch Latched Fault *)")
    a("    bSafety_ServoSTO_EDMFault           : BOOL := FALSE;   (* Servo STO Internal Feedback Mismatch Latched Fault *)")
    a("    bSafety_UltrasonicEDMFault          : BOOL := FALSE;   (* Ultrasonic Safety Cutoff Relay Feedback Latched Fault *)")
    a("    bSafety_Tripped_Latched             : BOOL := FALSE;   (* Master Safety Shutdown Latched Trip State *)")
    a("    bSafety_ManualReset_Required        : BOOL := FALSE;   (* Manual HMI Pushbutton Safety Reset Acknowledgment Required *)")
    a("")

    # Rolling 50-Cell SPC Variables
    a("    (* ========================================================================================= *)")
    a("    (* STATISTICAL PROCESS CONTROL (SPC) ROLLING 50-CELL QUALITY BUFFERS (Cp, Cpk INDICES)       *)")
    a("    (* ========================================================================================= *)")
    spc_buffers = [
        ("Thickness", "Stack Finished Height [um]", 50),
        ("Overhang", "Anode-to-Cathode Overhang Margin [um]", 50),
        ("Tension", "Separator Film Tension Stability [N]", 50),
        ("TackEnergy", "Ultrasonic Tab Tack Acoustic Energy [J]", 50),
    ]
    for b_name, b_desc, cap in spc_buffers:
        a(f"    (* --- SPC Rolling Buffer {b_name}: {b_desc} --- *)")
        a(f"    iSPC_{b_name}_Index                 : INT := 1;        (* Circular Buffer Write Pointer [1..{cap}] *)")
        a(f"    iSPC_{b_name}_Count                 : INT := 0;        (* Valid Stored Quality Samples Count [0..{cap}] *)")
        a(f"    rSPC_{b_name}_Sum                   : REAL := 0.0;     (* Running Linear Sum of Stored Samples *)")
        a(f"    rSPC_{b_name}_SumSq                 : REAL := 0.0;     (* Running Sum of Squared Deviations *)")
        a(f"    rSPC_{b_name}_Mean                  : REAL := 0.0;     (* Statistical Process Mean Sample Metric mu *)")
        a(f"    rSPC_{b_name}_Variance              : REAL := 0.0;     (* Statistical Sample Variance sigma^2 *)")
        a(f"    rSPC_{b_name}_StdDev                : REAL := 0.0;     (* Statistical Sample Standard Deviation sigma *)")
        a(f"    rSPC_{b_name}_USL                   : REAL := 0.0;     (* Upper Specification Limit (USL) *)")
        a(f"    rSPC_{b_name}_LSL                   : REAL := 0.0;     (* Lower Specification Limit (LSL) *)")
        a(f"    rSPC_{b_name}_Cp                    : REAL := 0.0;     (* Statistical Process Capability Index Cp *)")
        a(f"    rSPC_{b_name}_Cpk                   : REAL := 0.0;     (* Statistical Process Capability Index Cpk *)")
        for idx in range(1, cap + 1):
            a(f"    rSPC_{b_name}_Buf_{idx:02d}                : REAL := 0.0;     (* Circular Buffer Sample Entry [{idx}] *)")
        a("")

    # Loop Counters & Internal Diagnostic Scalars
    a("    (* Internal Auxiliary Indices, Iterators & Scratch Registers *)")
    a("    iLoop_Horizon                       : INT := 0;        (* MPC Unrolled Horizon Iterator Index *)")
    a("    iLoop_State                         : INT := 0;        (* State-Space Matrix Row Iterator Index *)")
    a("    iLoop_Control                       : INT := 0;        (* Control Matrix Column Iterator Index *)")
    a("    iLoop_SPC                           : INT := 0;        (* Statistical Processing Circular Buffer Index *)")
    a("    rAux_SqrtInput                      : REAL := 0.0;     (* Math Square Root Extraction Operand Register *)")
    a("    rAux_SqrtResult                     : REAL := 0.0;     (* Math Square Root Result Approximation Register *)")
    a("    rAux_NormDiff                       : REAL := 0.0;     (* Sqrt Approximation Convergence Residual *)")
    a("    bFirstScan                          : BOOL := TRUE;    (* First Controller Execution Cycle Initializer Flag *)")
    a("END_VAR")
    a("")

    return "\n".join(lines)


if __name__ == "__main__":
    content = generate_part1()
    print(f"Generated Part 1: {len(content):,} characters, {content.count(chr(10))} lines")
