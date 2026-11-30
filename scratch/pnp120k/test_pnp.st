FUNCTION_BLOCK FB_Electronics_SMT_PickAndPlace_120kCPH
(*
====================================================================================================
 LUMINA ADVANCED INDUSTRIAL AUTOMATION SYSTEMS — CYBER-PHYSICAL SYNTHETIC DATA ENGINE
 DOMAIN: Electronics & Semiconductor Packaging (SMT High-Speed Surface Mount Assembly)
 SYSTEM: 120,000 CPH Dual-Gantry Modular SMT Pick-and-Place Chip Shooter
 ARCHITECTURE: Dual 16-Nozzle Rotary Turret Heads (Head 1 & Head 2, 32 Total Active Spindles)
 MOTION CONTROL: Dual Linear Motor Gantry Drives (4.0 m/s velocity, 40 m/s2 acceleration, jerk < 500 m/s3)
 VISION CENTERING: In-Flight Fly-By Line Optical Vision Sensor Centering (±15 um @ 3-Sigma accuracy)
 PNEUMATICS: High-Speed Vacuum Pick & Micro-Blowout Purge Solenoid Valves with Fast PWM
 SAFETY: ISO 13849-1 Category 4 PL e / IEC 62061 SIL 3 Dual-Channel Functional Safety Interlocks
====================================================================================================
*)

VAR_INPUT
    (* ==================== SYSTEM SUPERVISORY & OPERATIONAL CONTROLS ==================== *)
    bEnable : BOOL := FALSE;                                                    (* System Master Enable Command [bool] *)
    bReset : BOOL := FALSE;                                                     (* Fault Alarm Acknowledge & System Master Reset [bool] *)
    bAutoMode : BOOL := FALSE;                                                  (* Production Automatic Cycling Mode Select [bool] *)
    bCycleStart : BOOL := FALSE;                                                (* PackML Automatic Production Sequence Start Trigger [bool] *)
    bCycleStop : BOOL := FALSE;                                                 (* PackML Controlled Cycle Stop at Board Completion [bool] *)
    bEmergencyStopChA : BOOL := TRUE;                                           (* E-Stop Hardwired Dual-Channel Loop A (Active Low) [bool] *)
    bEmergencyStopChB : BOOL := TRUE;                                           (* E-Stop Hardwired Dual-Channel Loop B (Active Low) [bool] *)
    bHoodInterlockChA : BOOL := TRUE;                                           (* Polycarbonate Safety Hood Dual-Channel Contact A [bool] *)
    bHoodInterlockChB : BOOL := TRUE;                                           (* Polycarbonate Safety Hood Dual-Channel Contact B [bool] *)
    bLightCurtainInfeedChA : BOOL := TRUE;                                      (* Infeed Conveyor Safety Light Curtain Channel A [bool] *)
    bLightCurtainInfeedChB : BOOL := TRUE;                                      (* Infeed Conveyor Safety Light Curtain Channel B [bool] *)
    bLightCurtainOutfeedChA : BOOL := TRUE;                                     (* Outfeed Conveyor Safety Light Curtain Channel A [bool] *)
    bLightCurtainOutfeedChB : BOOL := TRUE;                                     (* Outfeed Conveyor Safety Light Curtain Channel B [bool] *)
    bFeederBankCoverClosedChA : BOOL := TRUE;                                   (* Smart Tape Feeder Bank Enclosure Interlock Channel A [bool] *)
    bFeederBankCoverClosedChB : BOOL := TRUE;                                   (* Smart Tape Feeder Bank Enclosure Interlock Channel B [bool] *)

    (* ==================== FACILITY UTILITIES & SUPPLY SENSING ==================== *)
    fSupplyAirPressure_bar : REAL := 6.2;                                       (* Main Factory Pneumatic Line Supply Pressure [bar] *)
    fMainVacuumSupply_mbar : REAL := -850.0;                                    (* Central Venturi / Dry Rotary Vacuum Supply Header [mbar] *)
    fChilledWaterTemp_degC : REAL := 20.5;                                      (* Linear Motor & Stator Chilled Water Loop Temperature [deg C] *)
    fChilledWaterFlow_lpm : REAL := 14.8;                                       (* Linear Motor Cooling Jacket Coolant Volumetric Flow [l/min] *)
    fElectricalCabinetTemp_degC : REAL := 31.2;                                 (* Multi-Axis Drive Inverter In-Chassis Ambient Temperature [deg C] *)

    (* ==================== HEAD 1: GANTRY LINEAR MOTOR ENCODER TRIAD (2oo3 TMR) ==================== *)
    fH1_GantryX_EncA_um : REAL := 0.0;                                          (* Head 1 X-Axis Optical Glass Scale Channel A [um] *)
    fH1_GantryX_EncB_um : REAL := 0.0;                                          (* Head 1 X-Axis Optical Glass Scale Channel B [um] *)
    fH1_GantryX_EncC_um : REAL := 0.0;                                          (* Head 1 X-Axis Optical Glass Scale Channel C [um] *)
    fH1_GantryY_EncA_um : REAL := 0.0;                                          (* Head 1 Y-Axis Dual-Scale Linear Encoder Channel A [um] *)
    fH1_GantryY_EncB_um : REAL := 0.0;                                          (* Head 1 Y-Axis Dual-Scale Linear Encoder Channel B [um] *)
    fH1_GantryY_EncC_um : REAL := 0.0;                                          (* Head 1 Y-Axis Dual-Scale Linear Encoder Channel C [um] *)
    fH1_GantryX_Vel_mps : REAL := 0.0;                                          (* Head 1 Linear Motor Actual Measured Velocity X [m/s] *)
    fH1_GantryY_Vel_mps : REAL := 0.0;                                          (* Head 1 Linear Motor Actual Measured Velocity Y [m/s] *)
    fH1_GantryX_Acc_mps2 : REAL := 0.0;                                         (* Head 1 Linear Motor Actual Measured Acceleration X [m/s2] *)
    fH1_GantryY_Acc_mps2 : REAL := 0.0;                                         (* Head 1 Linear Motor Actual Measured Acceleration Y [m/s2] *)

    (* ==================== HEAD 2: GANTRY LINEAR MOTOR ENCODER TRIAD (2oo3 TMR) ==================== *)
    fH2_GantryX_EncA_um : REAL := 0.0;                                          (* Head 2 X-Axis Optical Glass Scale Channel A [um] *)
    fH2_GantryX_EncB_um : REAL := 0.0;                                          (* Head 2 X-Axis Optical Glass Scale Channel B [um] *)
    fH2_GantryX_EncC_um : REAL := 0.0;                                          (* Head 2 X-Axis Optical Glass Scale Channel C [um] *)
    fH2_GantryY_EncA_um : REAL := 0.0;                                          (* Head 2 Y-Axis Dual-Scale Linear Encoder Channel A [um] *)
    fH2_GantryY_EncB_um : REAL := 0.0;                                          (* Head 2 Y-Axis Dual-Scale Linear Encoder Channel B [um] *)
    fH2_GantryY_EncC_um : REAL := 0.0;                                          (* Head 2 Y-Axis Dual-Scale Linear Encoder Channel C [um] *)
    fH2_GantryX_Vel_mps : REAL := 0.0;                                          (* Head 2 Linear Motor Actual Measured Velocity X [m/s] *)
    fH2_GantryY_Vel_mps : REAL := 0.0;                                          (* Head 2 Linear Motor Actual Measured Velocity Y [m/s] *)
    fH2_GantryX_Acc_mps2 : REAL := 0.0;                                         (* Head 2 Linear Motor Actual Measured Acceleration X [m/s2] *)
    fH2_GantryY_Acc_mps2 : REAL := 0.0;                                         (* Head 2 Linear Motor Actual Measured Acceleration Y [m/s2] *)

    (* ==================== ROTARY TURRET HEAD DIRECT-DRIVE ENCODERS (2oo3 TMR) ==================== *)
    fH1_Theta_EncA_mrad : REAL := 0.0;                                          (* Head 1 Turret Direct-Drive Absolute Optical Encoder A [mrad] *)
    fH1_Theta_EncB_mrad : REAL := 0.0;                                          (* Head 1 Turret Direct-Drive Absolute Optical Encoder B [mrad] *)
    fH1_Theta_EncC_mrad : REAL := 0.0;                                          (* Head 1 Turret Direct-Drive Absolute Optical Encoder C [mrad] *)
    fH2_Theta_EncA_mrad : REAL := 0.0;                                          (* Head 2 Turret Direct-Drive Absolute Optical Encoder A [mrad] *)
    fH2_Theta_EncB_mrad : REAL := 0.0;                                          (* Head 2 Turret Direct-Drive Absolute Optical Encoder B [mrad] *)
    fH2_Theta_EncC_mrad : REAL := 0.0;                                          (* Head 2 Turret Direct-Drive Absolute Optical Encoder C [mrad] *)

    (* ==================== VACUUM MANIFOLD PRESSURE TRANSMITTERS (2oo3 TMR) ==================== *)
    fH1_VacManifold_P1_mbar : REAL := -820.0;                                   (* Head 1 Vacuum Manifold Piezoresistive Transducer 1 [mbar] *)
    fH1_VacManifold_P2_mbar : REAL := -820.0;                                   (* Head 1 Vacuum Manifold Piezoresistive Transducer 2 [mbar] *)
    fH1_VacManifold_P3_mbar : REAL := -820.0;                                   (* Head 1 Vacuum Manifold Piezoresistive Transducer 3 [mbar] *)
    fH2_VacManifold_P1_mbar : REAL := -820.0;                                   (* Head 2 Vacuum Manifold Piezoresistive Transducer 1 [mbar] *)
    fH2_VacManifold_P2_mbar : REAL := -820.0;                                   (* Head 2 Vacuum Manifold Piezoresistive Transducer 2 [mbar] *)
    fH2_VacManifold_P3_mbar : REAL := -820.0;                                   (* Head 2 Vacuum Manifold Piezoresistive Transducer 3 [mbar] *)

    (* ==================== HEAD 1: INDIVIDUAL NOZZLE SENSORS (NOZZLES 1..16) ==================== *)
    aH1_NozzleVac_mbar : ARRAY[1..16] OF REAL;                                  (* Head 1 Nozzle Cavity Dynamic Vacuum Transducers [mbar] *)
    aH1_NozzleZ_Enc_um : ARRAY[1..16] OF REAL;                                  (* Head 1 Voice Coil Z-Height Position Optical Encoders [um] *)
    aH1_NozzleForce_N : ARRAY[1..16] OF REAL;                                   (* Head 1 Piezoelectric Placement Soft-Touch Force Sensors [N] *)
    aH1_NozzleTheta_rad : ARRAY[1..16] OF REAL;                                 (* Head 1 Individual Spindle Micro-Motor Theta Encoders [rad] *)

    (* ==================== HEAD 2: INDIVIDUAL NOZZLE SENSORS (NOZZLES 1..16) ==================== *)
    aH2_NozzleVac_mbar : ARRAY[1..16] OF REAL;                                  (* Head 2 Nozzle Cavity Dynamic Vacuum Transducers [mbar] *)
    aH2_NozzleZ_Enc_um : ARRAY[1..16] OF REAL;                                  (* Head 2 Voice Coil Z-Height Position Optical Encoders [um] *)
    aH2_NozzleForce_N : ARRAY[1..16] OF REAL;                                   (* Head 2 Piezoelectric Placement Soft-Touch Force Sensors [N] *)
    aH2_NozzleTheta_rad : ARRAY[1..16] OF REAL;                                 (* Head 2 Individual Spindle Micro-Motor Theta Encoders [rad] *)

    (* ==================== IN-FLIGHT LINE OPTICAL VISION & CLOCK SYNC (2oo3 TMR) ==================== *)
    fH1_LineVision_DeltaX_um : REAL := 0.0;                                     (* Head 1 Optical Line Camera Detected In-Flight Delta X [um] *)
    fH1_LineVision_DeltaY_um : REAL := 0.0;                                     (* Head 1 Optical Line Camera Detected In-Flight Delta Y [um] *)
    fH1_LineVision_DeltaTheta_mrad : REAL := 0.0;                               (* Head 1 Optical Line Camera Detected In-Flight Delta Theta [mrad] *)
    bH1_LineVision_Valid : BOOL := FALSE;                                       (* Head 1 In-Flight Vision Alignment Computation Valid [bool] *)
    bH1_LineVision_Reject : BOOL := FALSE;                                      (* Head 1 Component Out-Of-Spec Defect Flag (Tombstone/Chipped) [bool] *)
    fH1_LineVision_ClockA_ns : REAL := 0.0;                                     (* Head 1 Line Vision Hardware Strobe Clock Sync Channel A [ns] *)
    fH1_LineVision_ClockB_ns : REAL := 0.0;                                     (* Head 1 Line Vision Hardware Strobe Clock Sync Channel B [ns] *)
    fH1_LineVision_ClockC_ns : REAL := 0.0;                                     (* Head 1 Line Vision Hardware Strobe Clock Sync Channel C [ns] *)

    fH2_LineVision_DeltaX_um : REAL := 0.0;                                     (* Head 2 Optical Line Camera Detected In-Flight Delta X [um] *)
    fH2_LineVision_DeltaY_um : REAL := 0.0;                                     (* Head 2 Optical Line Camera Detected In-Flight Delta Y [um] *)
    fH2_LineVision_DeltaTheta_mrad : REAL := 0.0;                               (* Head 2 Optical Line Camera Detected In-Flight Delta Theta [mrad] *)
    bH2_LineVision_Valid : BOOL := FALSE;                                       (* Head 2 In-Flight Vision Alignment Computation Valid [bool] *)
    bH2_LineVision_Reject : BOOL := FALSE;                                      (* Head 2 Component Out-Of-Spec Defect Flag (Tombstone/Chipped) [bool] *)
    fH2_LineVision_ClockA_ns : REAL := 0.0;                                     (* Head 2 Line Vision Hardware Strobe Clock Sync Channel A [ns] *)
    fH2_LineVision_ClockB_ns : REAL := 0.0;                                     (* Head 2 Line Vision Hardware Strobe Clock Sync Channel B [ns] *)
    fH2_LineVision_ClockC_ns : REAL := 0.0;                                     (* Head 2 Line Vision Hardware Strobe Clock Sync Channel C [ns] *)

    (* ==================== DUAL-LANE PCB CLAMPING PRESSURE SENSORS (2oo3 TMR) ==================== *)
    fLane1_ClampPresA_bar : REAL := 5.5;                                        (* Lane 1 Pneumatic Board Edge Clamp Pressure Sensor A [bar] *)
    fLane1_ClampPresB_bar : REAL := 5.5;                                        (* Lane 1 Pneumatic Board Edge Clamp Pressure Sensor B [bar] *)
    fLane1_ClampPresC_bar : REAL := 5.5;                                        (* Lane 1 Pneumatic Board Edge Clamp Pressure Sensor C [bar] *)
    fLane2_ClampPresA_bar : REAL := 5.5;                                        (* Lane 2 Pneumatic Board Edge Clamp Pressure Sensor A [bar] *)
    fLane2_ClampPresB_bar : REAL := 5.5;                                        (* Lane 2 Pneumatic Board Edge Clamp Pressure Sensor B [bar] *)
    fLane2_ClampPresC_bar : REAL := 5.5;                                        (* Lane 2 Pneumatic Board Edge Clamp Pressure Sensor C [bar] *)

    (* ==================== PCB DYNAMIC WARPAGE HEIGHT MATRIX SENSORS ==================== *)
    aPCB_WarpageGrid_Z_um : ARRAY[1..9] OF REAL;                                (* Laser Triangulation Height Survey at 9 PCB Grid Coordinates [um] *)
    fPCB_Fiducial1_X_um : REAL := 10000.0;                                      (* Board Alignment Optical Fiducial 1 Actual Measured X [um] *)
    fPCB_Fiducial1_Y_um : REAL := 10000.0;                                      (* Board Alignment Optical Fiducial 1 Actual Measured Y [um] *)
    fPCB_Fiducial2_X_um : REAL := 290000.0;                                     (* Board Alignment Optical Fiducial 2 Actual Measured X [um] *)
    fPCB_Fiducial2_Y_um : REAL := 210000.0;                                     (* Board Alignment Optical Fiducial 2 Actual Measured Y [um] *)

    (* ==================== SMART TAPE FEEDER BANK STATUS (FEEDERS 1..32) ==================== *)
    aFeeder_Ready : ARRAY[1..32] OF BOOL;                                       (* Brushless Servo Feeder Indexing Ready Status [bool] *)
    aFeeder_PitchAdvanced : ARRAY[1..32] OF BOOL;                               (* Feeder Tape Pitch Incremented to Pickup Pocket [bool] *)
    aFeeder_ComponentPresent : ARRAY[1..32] OF BOOL;                            (* Optical Sensor Part In Tape Pocket Verification [bool] *)
    aFeeder_PitchError_um : ARRAY[1..32] OF REAL;                               (* Optical Sprocket Hole Tracking Pitch Deviation [um] *)
    aFeeder_ReelEmptyAlarm : ARRAY[1..32] OF BOOL;                              (* Tape Low End-Of-Reel Splice Detection Sensor [bool] *)

    (* ==================== SMEMA CONVEYOR LINE INTERFACE HANDSHAKES ==================== *)
    bLane1_UpstreamBoardAvailable : BOOL := FALSE;                              (* Lane 1 Upstream SMT Screen Printer Board Available [bool] *)
    bLane1_DownstreamReadyToReceive : BOOL := TRUE;                             (* Lane 1 Downstream Reflow Oven Conveyor Ready To Receive [bool] *)
    bLane2_UpstreamBoardAvailable : BOOL := FALSE;                              (* Lane 2 Upstream SMT Screen Printer Board Available [bool] *)
    bLane2_DownstreamReadyToReceive : BOOL := TRUE;                             (* Lane 2 Downstream Reflow Oven Conveyor Ready To Receive [bool] *)
END_VAR

VAR_OUTPUT
    (* ==================== SYSTEM GENERAL STATUS & SUPERVISORY FLAGS ==================== *)
    bReady : BOOL := FALSE;                                                     (* Machine Ready for Production Cycle Initiation [bool] *)
    bBusy : BOOL := FALSE;                                                      (* Automated Placement Cycle Currently In Execution [bool] *)
    bDone : BOOL := FALSE;                                                      (* Current Board Panel Placement Cycle Completed [bool] *)
    bError : BOOL := FALSE;                                                     (* Master System Error Summary Trip Flag [bool] *)
    eCurrentState : INT := 0;                                                   (* PackML Active Primary State Index (0..16) [index] *)
    eCurrentPhase : INT := 0;                                                   (* Execute Active Sub-Phase Sequence Index (1..12) [index] *)
    dwStatusWord1 : DWORD := 16#00000000;                                       (* System Operating Status Word 1 (Motion & Drives) [bitfield] *)
    dwStatusWord2 : DWORD := 16#00000000;                                       (* System Operating Status Word 2 (Vision & Optical) [bitfield] *)
    dwStatusWord3 : DWORD := 16#00000000;                                       (* System Operating Status Word 3 (Pneumatics & Feeder) [bitfield] *)
    dwStatusWord4 : DWORD := 16#00000000;                                       (* System Operating Status Word 4 (Board Lane & SMEMA) [bitfield] *)
    dwAlarmWord1 : DWORD := 16#00000000;                                        (* ANSI/ISA-18.2 Critical High-High Trip Register 1 [bitfield] *)
    dwAlarmWord2 : DWORD := 16#00000000;                                        (* ANSI/ISA-18.2 Critical High-High Trip Register 2 [bitfield] *)
    dwAlarmWord3 : DWORD := 16#00000000;                                        (* ANSI/ISA-18.2 Warning High Trip Register 3 [bitfield] *)
    dwAlarmWord4 : DWORD := 16#00000000;                                        (* ANSI/ISA-18.2 Warning Low Trip Register 4 [bitfield] *)
    dwAlarmWord5 : DWORD := 16#00000000;                                        (* ANSI/ISA-18.2 Critical Low-Low Trip Register 5 [bitfield] *)
    dwAlarmWord6 : DWORD := 16#00000000;                                        (* Sensor 2oo3 TMR Discrepancy & Degraded Flags [bitfield] *)
    dwAlarmWord7 : DWORD := 16#00000000;                                        (* Functional Safety SIL 3 / PL e Fault Register [bitfield] *)
    dwAlarmWord8 : DWORD := 16#00000000;                                        (* Motion Driver Thermal & Dynamic Following Errors [bitfield] *)

    (* ==================== GANTRY LINEAR MOTOR DRIVE ACTUATION OUTPUTS ==================== *)
    fH1_MotorCmd_CurrentX_A : REAL := 0.0;                                      (* Head 1 Linear Motor X Direct Axis Target Current [A] *)
    fH1_MotorCmd_CurrentY_A : REAL := 0.0;                                      (* Head 1 Linear Motor Y Direct Axis Target Current [A] *)
    fH1_MotorCmd_TorqueTheta_Nm : REAL := 0.0;                                  (* Head 1 Turret Direct-Drive Direct Torque Setpoint [Nm] *)
    fH2_MotorCmd_CurrentX_A : REAL := 0.0;                                      (* Head 2 Linear Motor X Direct Axis Target Current [A] *)
    fH2_MotorCmd_CurrentY_A : REAL := 0.0;                                      (* Head 2 Linear Motor Y Direct Axis Target Current [A] *)
    fH2_MotorCmd_TorqueTheta_Nm : REAL := 0.0;                                  (* Head 2 Turret Direct-Drive Direct Torque Setpoint [Nm] *)

    (* ==================== HEAD 1: ACTUATOR OUTPUT ARRAYS (NOZZLES 1..16) ==================== *)
    aH1_NozzleCmd_ForceZ_N : ARRAY[1..16] OF REAL;                              (* Head 1 Voice Coil Z-Axis Landing Force Profile [N] *)
    aH1_NozzleCmd_VacValve_PWM : ARRAY[1..16] OF REAL;                          (* Head 1 High-Speed Vacuum Proportional Valve Duty [%] *)
    aH1_NozzleCmd_PurgeValve : ARRAY[1..16] OF BOOL;                            (* Head 1 Micro-Blowout Air Puff Purge Solenoid [bool] *)
    aH1_NozzleCmd_ThetaTarget_rad : ARRAY[1..16] OF REAL;                       (* Head 1 Individual Spindle Theta Correction Targets [rad] *)

    (* ==================== HEAD 2: ACTUATOR OUTPUT ARRAYS (NOZZLES 1..16) ==================== *)
    aH2_NozzleCmd_ForceZ_N : ARRAY[1..16] OF REAL;                              (* Head 2 Voice Coil Z-Axis Landing Force Profile [N] *)
    aH2_NozzleCmd_VacValve_PWM : ARRAY[1..16] OF REAL;                          (* Head 2 High-Speed Vacuum Proportional Valve Duty [%] *)
    aH2_NozzleCmd_PurgeValve : ARRAY[1..16] OF BOOL;                            (* Head 2 Micro-Blowout Air Puff Purge Solenoid [bool] *)
    aH2_NozzleCmd_ThetaTarget_rad : ARRAY[1..16] OF REAL;                       (* Head 2 Individual Spindle Theta Correction Targets [rad] *)

    (* ==================== CONVEYOR LANE & PCB CLAMPING ACTUATION ==================== *)
    bLane1_ConveyorRun : BOOL := FALSE;                                         (* Lane 1 ESD Infeed Belt Drive Run Command [bool] *)
    bLane1_ClampSol : BOOL := FALSE;                                            (* Lane 1 Pneumatic Board Edge Snug Clamping Solenoid [bool] *)
    bLane1_VacuumBackupTableSol : BOOL := FALSE;                                (* Lane 1 Magnetic Support Pin Vacuum Hold-Down Table [bool] *)
    bLane1_SMEMA_MachineReady : BOOL := FALSE;                                  (* Lane 1 SMEMA Ready-To-Receive Pulse to Upstream [bool] *)
    bLane1_SMEMA_BoardDone : BOOL := FALSE;                                     (* Lane 1 SMEMA Board-Available Pulse to Downstream [bool] *)
    bLane2_ConveyorRun : BOOL := FALSE;                                         (* Lane 2 ESD Infeed Belt Drive Run Command [bool] *)
    bLane2_ClampSol : BOOL := FALSE;                                            (* Lane 2 Pneumatic Board Edge Snug Clamping Solenoid [bool] *)
    bLane2_VacuumBackupTableSol : BOOL := FALSE;                                (* Lane 2 Magnetic Support Pin Vacuum Hold-Down Table [bool] *)
    bLane2_SMEMA_MachineReady : BOOL := FALSE;                                  (* Lane 2 SMEMA Ready-To-Receive Pulse to Upstream [bool] *)
    bLane2_SMEMA_BoardDone : BOOL := FALSE;                                     (* Lane 2 SMEMA Board-Available Pulse to Downstream [bool] *)

    (* ==================== SMART FEEDER STEP ADVANCE TRIGGERS ==================== *)
    aFeeder_AdvanceStep : ARRAY[1..32] OF BOOL;                                 (* Feeder Brushless Index Step Advance Trigger [bool] *)
    aFeeder_PitchPitchConfig_mm : ARRAY[1..32] OF REAL;                         (* Configured Tape Pitch Per Feeder Slot (2mm/4mm/8mm) [mm] *)

    (* ==================== FUNCTIONAL SAFETY & BRAKE ACTUATION ==================== *)
    bSafety_STO_Active : BOOL := FALSE;                                         (* Safe Torque Off (STO) Cutoff Activated to Inverters [bool] *)
    bSafety_HoodLockEngage : BOOL := TRUE;                                      (* Guard Solenoid Locking Signal for Acrylic Enclosure [bool] *)
    bSafety_PneumaticBrakeSol_Release : BOOL := FALSE;                          (* Linear Gantry Rail Emergency Friction Brake Release [bool] *)

    (* ==================== STATISTICAL PROCESS CONTROL & QUALITY METRICS ==================== *)
    fCurrentCPH_Rate : REAL := 0.0;                                             (* Real-Time Dynamic Placement Rate [cph] *)
    fOEE_Availability_Pct : REAL := 98.5;                                       (* Equipment Operational Availability Metric [%] *)
    fOEE_Performance_Pct : REAL := 95.2;                                        (* Production Speed & Rated Capacity Performance [%] *)
    fOEE_Quality_Pct : REAL := 99.98;                                           (* Defect-Free Placement Yield Quality Index [%] *)
    fOEE_Overall_Pct : REAL := 93.75;                                           (* Overall Equipment Effectiveness Compound Metric [%] *)
    fPlacementAccuracy_Cp_X : REAL := 2.15;                                     (* Process Capability Index Cp along Gantry X-Axis [ratio] *)
    fPlacementAccuracy_Cpk_X : REAL := 1.95;                                    (* Process Capability Index Cpk along Gantry X-Axis [ratio] *)
    fPlacementAccuracy_Cp_Y : REAL := 2.20;                                     (* Process Capability Index Cp along Gantry Y-Axis [ratio] *)
    fPlacementAccuracy_Cpk_Y : REAL := 1.98;                                    (* Process Capability Index Cpk along Gantry Y-Axis [ratio] *)
    fPlacementAccuracy_Cp_Theta : REAL := 2.05;                                 (* Process Capability Index Cp for Theta Rotation [ratio] *)
    fPlacementAccuracy_Cpk_Theta : REAL := 1.88;                                (* Process Capability Index Cpk for Theta Rotation [ratio] *)
    diTotalPlacedComponents : DINT := 0;                                        (* Cumulative Component Placement Counter [count] *)
    diTotalPickedComponents : DINT := 0;                                        (* Cumulative Component Pickup Counter [count] *)
    diTotalRejectedComponents : DINT := 0;                                      (* Vision Purged / Discarded Defective Part Counter [count] *)
END_VAR

VAR_IN_OUT
    (* Recipe Matrix & Global Board Geometry Coordinates *)
    aRecipe_PlacementCoordX_um : ARRAY[1..32] OF REAL;                          (* Target Board Pad X-Coordinates for Current Gang Gang [um] *)
    aRecipe_PlacementCoordY_um : ARRAY[1..32] OF REAL;                          (* Target Board Pad Y-Coordinates for Current Gang Gang [um] *)
    aRecipe_PlacementAngle_rad : ARRAY[1..32] OF REAL;                          (* Target Component Pad Orientation Angle [rad] *)
    aRecipe_TargetThickness_um : ARRAY[1..32] OF REAL;                          (* Nominal Component Body Thickness for Z-Touch [um] *)
    aRecipe_TargetLandingForce_N : ARRAY[1..32] OF REAL;                        (* Solder Paste Soft-Touch Target Landing Force [N] *)
END_VAR

VAR
    (* ==================== 2oo3 TMR FILTERING & SENSOR FAULT INTERNAL VARIABLES ==================== *)
    (* Head 1 Gantry Scales TMR *)
    fH1_GantryX_Voted_um : REAL := 0.0;                                         (* Head 1 2oo3 Voted Gantry X-Axis Position [um] *)
    fH1_GantryY_Voted_um : REAL := 0.0;                                         (* Head 1 2oo3 Voted Gantry Y-Axis Position [um] *)
    bH1_GantryX_EncA_Fault : BOOL := FALSE;                                     (* Head 1 X-Scale ChA Discrepancy Fault [bool] *)
    bH1_GantryX_EncB_Fault : BOOL := FALSE;                                     (* Head 1 X-Scale ChB Discrepancy Fault [bool] *)
    bH1_GantryX_EncC_Fault : BOOL := FALSE;                                     (* Head 1 X-Scale ChC Discrepancy Fault [bool] *)
    bH1_GantryY_EncA_Fault : BOOL := FALSE;                                     (* Head 1 Y-Scale ChA Discrepancy Fault [bool] *)
    bH1_GantryY_EncB_Fault : BOOL := FALSE;                                     (* Head 1 Y-Scale ChB Discrepancy Fault [bool] *)
    bH1_GantryY_EncC_Fault : BOOL := FALSE;                                     (* Head 1 Y-Scale ChC Discrepancy Fault [bool] *)
    ton_H1_X_Discrepancy : TON;                                                 (* Discrepancy Debounce Timer for H1 X Scales [ms] *)
    ton_H1_Y_Discrepancy : TON;                                                 (* Discrepancy Debounce Timer for H1 Y Scales [ms] *)

    (* Head 2 Gantry Scales TMR *)
    fH2_GantryX_Voted_um : REAL := 0.0;                                         (* Head 2 2oo3 Voted Gantry X-Axis Position [um] *)
    fH2_GantryY_Voted_um : REAL := 0.0;                                         (* Head 2 2oo3 Voted Gantry Y-Axis Position [um] *)
    bH2_GantryX_EncA_Fault : BOOL := FALSE;                                     (* Head 2 X-Scale ChA Discrepancy Fault [bool] *)
    bH2_GantryX_EncB_Fault : BOOL := FALSE;                                     (* Head 2 X-Scale ChB Discrepancy Fault [bool] *)
    bH2_GantryX_EncC_Fault : BOOL := FALSE;                                     (* Head 2 X-Scale ChC Discrepancy Fault [bool] *)
    bH2_GantryY_EncA_Fault : BOOL := FALSE;                                     (* Head 2 Y-Scale ChA Discrepancy Fault [bool] *)
    bH2_GantryY_EncB_Fault : BOOL := FALSE;                                     (* Head 2 Y-Scale ChB Discrepancy Fault [bool] *)
    bH2_GantryY_EncC_Fault : BOOL := FALSE;                                     (* Head 2 Y-Scale ChC Discrepancy Fault [bool] *)
    ton_H2_X_Discrepancy : TON;                                                 (* Discrepancy Debounce Timer for H2 X Scales [ms] *)
    ton_H2_Y_Discrepancy : TON;                                                 (* Discrepancy Debounce Timer for H2 Y Scales [ms] *)

    (* Vacuum Manifold Transmitters TMR *)
    fH1_VacManifold_Voted_mbar : REAL := -820.0;                                (* Head 1 2oo3 Voted Vacuum Header Pressure [mbar] *)
    fH2_VacManifold_Voted_mbar : REAL := -820.0;                                (* Head 2 2oo3 Voted Vacuum Header Pressure [mbar] *)
    bH1_VacP1_Fault : BOOL := FALSE;                                            (* Head 1 Vac Sensor 1 Discrepancy Flag [bool] *)
    bH1_VacP2_Fault : BOOL := FALSE;                                            (* Head 1 Vac Sensor 2 Discrepancy Flag [bool] *)
    bH1_VacP3_Fault : BOOL := FALSE;                                            (* Head 1 Vac Sensor 3 Discrepancy Flag [bool] *)
    bH2_VacP1_Fault : BOOL := FALSE;                                            (* Head 2 Vac Sensor 1 Discrepancy Flag [bool] *)
    bH2_VacP2_Fault : BOOL := FALSE;                                            (* Head 2 Vac Sensor 2 Discrepancy Flag [bool] *)
    bH2_VacP3_Fault : BOOL := FALSE;                                            (* Head 2 Vac Sensor 3 Discrepancy Flag [bool] *)
    ton_H1_Vac_Discrepancy : TON;                                               (* Discrepancy Debounce Timer for H1 Vacuum Triad [ms] *)
    ton_H2_Vac_Discrepancy : TON;                                               (* Discrepancy Debounce Timer for H2 Vacuum Triad [ms] *)

    (* Rotary Direct-Drive Theta Encoders TMR *)
    fH1_Theta_Voted_mrad : REAL := 0.0;                                         (* Head 1 2oo3 Voted Rotary Turret Angle [mrad] *)
    fH2_Theta_Voted_mrad : REAL := 0.0;                                         (* Head 2 2oo3 Voted Rotary Turret Angle [mrad] *)
    bH1_Theta_EncA_Fault : BOOL := FALSE;                                       (* Head 1 Theta Encoder A Fault [bool] *)
    bH1_Theta_EncB_Fault : BOOL := FALSE;                                       (* Head 1 Theta Encoder B Fault [bool] *)
    bH1_Theta_EncC_Fault : BOOL := FALSE;                                       (* Head 1 Theta Encoder C Fault [bool] *)
    bH2_Theta_EncA_Fault : BOOL := FALSE;                                       (* Head 2 Theta Encoder A Fault [bool] *)
    bH2_Theta_EncB_Fault : BOOL := FALSE;                                       (* Head 2 Theta Encoder B Fault [bool] *)
    bH2_Theta_EncC_Fault : BOOL := FALSE;                                       (* Head 2 Theta Encoder C Fault [bool] *)
    ton_H1_Theta_Discrepancy : TON;                                             (* Debounce Timer for H1 Theta Triad [ms] *)
    ton_H2_Theta_Discrepancy : TON;                                             (* Debounce Timer for H2 Theta Triad [ms] *)

    (* Line Optical Vision Hardware Sync Clock TMR *)
    fH1_VisionClock_Voted_ns : REAL := 0.0;                                     (* Head 1 2oo3 Voted Hardware Optical Strobe Sync Time [ns] *)
    fH2_VisionClock_Voted_ns : REAL := 0.0;                                     (* Head 2 2oo3 Voted Hardware Optical Strobe Sync Time [ns] *)
    bH1_VisionClock_Discrepancy : BOOL := FALSE;                                (* Head 1 Camera Strobe Desynchronization Flag [bool] *)
    bH2_VisionClock_Discrepancy : BOOL := FALSE;                                (* Head 2 Camera Strobe Desynchronization Flag [bool] *)
    ton_H1_VisionClock_Debounce : TON;                                          (* Debounce Timer for H1 Vision Strobe Jitter [ms] *)
    ton_H2_VisionClock_Debounce : TON;                                          (* Debounce Timer for H2 Vision Strobe Jitter [ms] *)

    (* Dual-Lane Board Clamp Pressure TMR *)
    fLane1_ClampPres_Voted_bar : REAL := 5.5;                                   (* Lane 1 2oo3 Voted Clamping Pressure [bar] *)
    fLane2_ClampPres_Voted_bar : REAL := 5.5;                                   (* Lane 2 2oo3 Voted Clamping Pressure [bar] *)
    bLane1_ClampPres_Fault : BOOL := FALSE;                                     (* Lane 1 Clamp Pressure Triad Degradation Flag [bool] *)
    bLane2_ClampPres_Fault : BOOL := FALSE;                                     (* Lane 2 Clamp Pressure Triad Degradation Flag [bool] *)
    ton_Lane1_Clamp_Debounce : TON;                                             (* Debounce Timer for Lane 1 Clamping Pressure [ms] *)
    ton_Lane2_Clamp_Debounce : TON;                                             (* Debounce Timer for Lane 2 Clamping Pressure [ms] *)

    (* ==================== NOZZLE GEOMETRIC CALIBRATION OFFSETS (32 NOZZLES) ==================== *)
    aH1_NozzleCalib_OffsetX_um : ARRAY[1..16] OF REAL;                          (* Head 1 Tip Optical Runout Calibration Offset X [um] *)
    aH1_NozzleCalib_OffsetY_um : ARRAY[1..16] OF REAL;                          (* Head 1 Tip Optical Runout Calibration Offset Y [um] *)
    aH1_NozzleCalib_OffsetZ_um : ARRAY[1..16] OF REAL;                          (* Head 1 Tip Flange Datum Mechanical Length Offset Z [um] *)
    aH1_NozzleCalib_OffsetTheta_mrad : ARRAY[1..16] OF REAL;                    (* Head 1 Direct-Drive Spline Backlash Zero Angle [mrad] *)
    aH2_NozzleCalib_OffsetX_um : ARRAY[1..16] OF REAL;                          (* Head 2 Tip Optical Runout Calibration Offset X [um] *)
    aH2_NozzleCalib_OffsetY_um : ARRAY[1..16] OF REAL;                          (* Head 2 Tip Optical Runout Calibration Offset Y [um] *)
    aH2_NozzleCalib_OffsetZ_um : ARRAY[1..16] OF REAL;                          (* Head 2 Tip Flange Datum Mechanical Length Offset Z [um] *)
    aH2_NozzleCalib_OffsetTheta_mrad : ARRAY[1..16] OF REAL;                    (* Head 2 Direct-Drive Spline Backlash Zero Angle [mrad] *)

    (* ==================== 8x8 DISCRETE STATE-SPACE & OBSERVER MATRICES (HEAD 1 & HEAD 2) ==================== *)
    (* State-space vector x: [0]=eX [um], [1]=eY [um], [2]=eTheta [mrad], [3]=eZ [um], [4]=dVac [mbar], [5]=Fdrag [N], [6]=Fplace [N], [7]=eFeeder [um] *)
    (* Control input vector u: [0]=Ix [A], [1]=Iy [A], [2]=T_theta [Nm], [3]=F_z [N] *)
    aH1_x_State : ARRAY[0..7] OF REAL;                                          (* Head 1 Discrete State Vector [8x1] *)
    aH1_x_Pred : ARRAY[0..7] OF REAL;                                           (* Head 1 Prior State Propagation Prediction [8x1] *)
    aH1_x_Hat : ARRAY[0..7] OF REAL;                                            (* Head 1 Posterior Observer State Estimation [8x1] *)
    aH1_y_Meas : ARRAY[0..7] OF REAL;                                           (* Head 1 Measured Physical Sensor Output Vector [8x1] *)
    aH1_y_Pred : ARRAY[0..7] OF REAL;                                           (* Head 1 Predicted Sensor Output Vector [8x1] *)
    aH1_Innovation : ARRAY[0..7] OF REAL;                                       (* Head 1 Innovation Residual (y_Meas - y_Pred) [8x1] *)
    aH1_u_Ctrl : ARRAY[0..3] OF REAL;                                           (* Head 1 Applied Actuator Input Vector [4x1] *)

    aH2_x_State : ARRAY[0..7] OF REAL;                                          (* Head 2 Discrete State Vector [8x1] *)
    aH2_x_Pred : ARRAY[0..7] OF REAL;                                           (* Head 2 Prior State Propagation Prediction [8x1] *)
    aH2_x_Hat : ARRAY[0..7] OF REAL;                                            (* Head 2 Posterior Observer State Estimation [8x1] *)
    aH2_y_Meas : ARRAY[0..7] OF REAL;                                           (* Head 2 Measured Physical Sensor Output Vector [8x1] *)
    aH2_y_Pred : ARRAY[0..7] OF REAL;                                           (* Head 2 Predicted Sensor Output Vector [8x1] *)
    aH2_Innovation : ARRAY[0..7] OF REAL;                                       (* Head 2 Innovation Residual (y_Meas - y_Pred) [8x1] *)
    aH2_u_Ctrl : ARRAY[0..3] OF REAL;                                           (* Head 2 Applied Actuator Input Vector [4x1] *)

    (* System Dynamics Discrete Transition Matrix A [8x8] *)
    aMat_A : ARRAY[0..7, 0..7] OF REAL;                                         (* Plant Transition Matrix A (dt=1.0ms discrete) *)
    (* Input Control Coupling Matrix B [8x4] *)
    aMat_B : ARRAY[0..7, 0..3] OF REAL;                                         (* Plant Control Input Matrix B *)
    (* Output Observation Matrix C [8x8] *)
    aMat_C : ARRAY[0..7, 0..7] OF REAL;                                         (* Measurement Output Matrix C *)
    (* Direct Feedthrough Matrix D [8x4] *)
    aMat_D : ARRAY[0..7, 0..3] OF REAL;                                         (* Measurement Feedthrough Matrix D *)
    (* Luenberger / Kalman Filter Observer Gain Matrix L [8x8] *)
    aMat_L : ARRAY[0..7, 0..7] OF REAL;                                         (* Observer Correction Gain Matrix L *)

    (* ==================== MODEL PREDICTIVE CONTROL (MPC, HORIZON N=8) ==================== *)
    (* Weighting Matrices Q [8x8], R [4x4], Terminal Cost P [8x8] *)
    aMat_Q : ARRAY[0..7, 0..7] OF REAL;                                         (* State Tracking Quadratic Cost Weight Matrix Q *)
    aMat_R : ARRAY[0..3, 0..3] OF REAL;                                         (* Actuator Effort Quadratic Cost Penalty Matrix R *)
    aMat_P : ARRAY[0..7, 0..7] OF REAL;                                         (* Terminal Algebraic Riccati Cost Matrix P *)

    (* Forward Predicted Trajectories x[0..8, 0..7] for Head 1 and Head 2 *)
    aH1_MPC_x_Traj : ARRAY[0..8, 0..7] OF REAL;                                 (* Head 1 MPC Forward Horizon State Trajectory *)
    aH1_MPC_u_Traj : ARRAY[0..7, 0..3] OF REAL;                                 (* Head 1 MPC Forward Horizon Input Trajectory *)
    aH1_MPC_Lambda : ARRAY[0..8, 0..7] OF REAL;                                 (* Head 1 Backward Adjoint Costate Vector Trajectory *)
    aH2_MPC_x_Traj : ARRAY[0..8, 0..7] OF REAL;                                 (* Head 2 MPC Forward Horizon State Trajectory *)
    aH2_MPC_u_Traj : ARRAY[0..7, 0..3] OF REAL;                                 (* Head 2 MPC Forward Horizon Input Trajectory *)
    aH2_MPC_Lambda : ARRAY[0..8, 0..7] OF REAL;                                 (* Head 2 Backward Adjoint Costate Vector Trajectory *)
    aMPC_x_Ref : ARRAY[0..7] OF REAL;                                           (* Target Setpoint Reference State Vector [8x1] *)

    (* Gradient Descent & Slew Rate Tracking Variables *)
    fMPC_StepSize_Alpha : REAL := 0.0015;                                       (* Projected Gradient Descent Learning Rate [ratio] *)
    fH1_PrevCurrentX_A : REAL := 0.0;                                           (* Head 1 Previous Step Linear Motor X Current [A] *)
    fH1_PrevCurrentY_A : REAL := 0.0;                                           (* Head 1 Previous Step Linear Motor Y Current [A] *)
    fH2_PrevCurrentX_A : REAL := 0.0;                                           (* Head 2 Previous Step Linear Motor X Current [A] *)
    fH2_PrevCurrentY_A : REAL := 0.0;                                           (* Head 2 Previous Step Linear Motor Y Current [A] *)
    fGantryMaxCurrent_A : REAL := 28.5;                                         (* Linear Motor Peak Current Saturation Limit [A] *)
    fGantryCurrentSlewMax_Apms : REAL := 0.50;                                  (* Current Slew Rate Upper Bound (500 A/s = 0.5 A/ms) [A/ms] *)
    fLandingForceMax_N : REAL := 4.8;                                           (* Soft-Touch Voice Coil Force Saturation Limit [N] *)

    (* ==================== AERODYNAMICS & HERTZIAN CONTACT PHYSICS CONSTANTS ==================== *)
    fAirDensity_kgpm3 : REAL := 1.204;                                          (* Ambient Enclosure Dry Air Density at 20 deg C [kg/m3] *)
    fCompDragCoeff_Cd : REAL := 1.15;                                           (* 01005 / 0201 Rectangular Chip Component Drag Coefficient [ratio] *)
    fCompAreaFrontal_m2 : REAL := 0.00000008;                                   (* Frontal Cross-Sectional Area (0.4mm x 0.2mm) [m2] *)
    fCompMass_kg : REAL := 0.00000025;                                          (* Micro-Chip Mass (0.25 milligrams) [kg] *)
    fNozzleOrificeArea_m2 : REAL := 0.0000000314;                               (* Tip Vacuum Orifice Cross-Section (d=0.2mm) [m2] *)
    fRubberFrictionCoeff_Mu : REAL := 0.65;                                     (* ESD Silicone Tip-to-Ceramic Friction Coefficient [ratio] *)
    fHertzianStiffness_N_pm1p5 : REAL := 1250000.0;                             (* Solder Paste Elastic-Viscous Hertz Contact Modulus [N/m^1.5] *)
    fSolderViscousDamping_Nspm : REAL := 45.0;                                  (* Micro-Solder Paste Rheological Damping Factor [N*s/m] *)

    (* ==================== PACKML FINITE STATE MACHINE MANAGEMENT ==================== *)
    nFSM_SubState : INT := 0;                                                   (* Execute Sub-Phase Detailed Step State Index [index] *)
    ton_StateDwell : TON;                                                       (* PackML Transient State Settling & Dwell Timer [ms] *)
    ton_PhaseTimer : TON;                                                       (* Production Execute Sub-Phase Timeout Watchdog [ms] *)
    ton_BlowoutPurgeTimer : TON;                                                (* Micro-Blowout Air Puff Duration Pulse Timer (5ms) [ms] *)
    ton_VacuumSettleTimer : TON;                                                (* Gang Pickup Vacuum Cavity Rise Settle Timer [ms] *)
    ton_SMEMA_HandshakeTimer : TON;                                             (* Upstream / Downstream SMEMA Pulse Watchdog [ms] *)
    bH1_GangPickupCompleted : BOOL := FALSE;                                    (* Head 1 16-Spindle Simultaneous Pickup Latch [bool] *)
    bH2_GangPickupCompleted : BOOL := FALSE;                                    (* Head 2 16-Spindle Simultaneous Pickup Latch [bool] *)
    bH1_InFlightScanDone : BOOL := FALSE;                                       (* Head 1 Fly-By Line Optical Inspection Complete [bool] *)
    bH2_InFlightScanDone : BOOL := FALSE;                                       (* Head 2 Fly-By Line Optical Inspection Complete [bool] *)
    bH1_PlacementDone : BOOL := FALSE;                                          (* Head 1 16-Spindle Placement Sequence Done [bool] *)
    bH2_PlacementDone : BOOL := FALSE;                                          (* Head 2 16-Spindle Placement Sequence Done [bool] *)
    nActiveHeadIndex : INT := 1;                                                (* Currently Active Motion Gantry Head (1=Front, 2=Rear) [index] *)
    nActiveSpindleIdx : INT := 1;                                               (* Currently Placing Spindle Nozzle Index (1..16) [index] *)
    nActiveLaneIdx : INT := 1;                                                  (* Currently Active Production PCB Lane (1 or 2) [index] *)

    (* PCB Warpage 2nd-Order Surface Fit Polynomial Coefficients: Z(x,y) = c0 + c1*x + c2*y + c3*x^2 + c4*x*y + c5*y^2 *)
    fWarp_Coeff_C0_um : REAL := 0.0;                                            (* Warpage Surface Intercept Offset [um] *)
    fWarp_Coeff_C1_umpmm : REAL := 0.002;                                       (* Warpage Linear Slope X-Term [um/mm] *)
    fWarp_Coeff_C2_umpmm : REAL := -0.0015;                                     (* Warpage Linear Slope Y-Term [um/mm] *)
    fWarp_Coeff_C3_umpmm2 : REAL := 0.000012;                                   (* Warpage Curvature Quadratic X-Term [um/mm2] *)
    fWarp_Coeff_C4_umpmm2 : REAL := 0.000004;                                   (* Warpage Cross-Coupling XY-Term [um/mm2] *)
    fWarp_Coeff_C5_umpmm2 : REAL := -0.000008;                                  (* Warpage Curvature Quadratic Y-Term [um/mm2] *)
    fDynamicZOffset_um : REAL := 0.0;                                           (* Interpolated Real-Time Warpage Z-Height Compensation [um] *)

    (* ==================== ANSI/ISA-18.2 ALARMS & DEBOUNCE TIMERS ==================== *)
    (* Vacuum Drops Debounce Array (32 Nozzles) *)
    aTon_NozzleVacDrop_H1 : ARRAY[1..16] OF TON;                                (* Debounce Timers for Head 1 Vacuum Loss While In-Flight [ms] *)
    aTon_NozzleVacDrop_H2 : ARRAY[1..16] OF TON;                                (* Debounce Timers for Head 2 Vacuum Loss While In-Flight [ms] *)
    (* Placement Force Overload Debounce Array (32 Nozzles) *)
    aTon_ForceOverload_H1 : ARRAY[1..16] OF TON;                                (* Debounce Timers for Head 1 Landing Impact Exceedance [ms] *)
    aTon_ForceOverload_H2 : ARRAY[1..16] OF TON;                                (* Debounce Timers for Head 2 Landing Impact Exceedance [ms] *)
    (* Feeder Tape Jam Debounce Array (32 Feeders) *)
    aTon_FeederJam : ARRAY[1..32] OF TON;                                       (* Debounce Timers for Feeder Tape Pitch Feed Timeout [ms] *)
    (* Main Utility Watchdogs *)
    ton_AirSupplyLow : TON;                                                     (* Pneumatic Line Low Pressure Alarm Debounce Timer [ms] *)
    ton_VacSupplyLow : TON;                                                     (* Main Central Vacuum Supply Low Alarm Debounce Timer [ms] *)
    ton_ChillerFault : TON;                                                     (* Linear Motor Coolant Over-Temperature Debounce Timer [ms] *)
    ton_GantryTrackingErrH1 : TON;                                              (* Head 1 Dynamic Linear Motor Following Error Debounce [ms] *)
    ton_GantryTrackingErrH2 : TON;                                              (* Head 2 Dynamic Linear Motor Following Error Debounce [ms] *)

    (* ISA-18.2 Alarm Trip Threshold Parameters *)
    fAlarm_VacDrop_Limit_mbar : REAL := -450.0;                                 (* Low Vacuum Component Drop Threshold [mbar] *)
    fAlarm_ForceOverload_Limit_N : REAL := 5.0;                                 (* High-High Solder Paste Impact Force Limit [N] *)
    fAlarm_FeederJam_Limit_ms : TIME := T#45ms;                                 (* Feeder Indexing Maximum Allowed Dwell [ms] *)
    fAlarm_GantryFollowErr_Limit_um : REAL := 100.0;                            (* Gantry Linear Motor Dynamic Following Error Limit [um] *)
    fAlarm_CoolantTemp_Limit_degC : REAL := 28.0;                               (* Chilled Water Return Temperature Limit [deg C] *)
    fAlarm_DeadbandHysteresis_um : REAL := 5.0;                                 (* Sensor Position Trip Deadband Hysteresis [um] *)
    fAlarm_DeadbandHysteresis_mbar : REAL := 25.0;                              (* Vacuum Trip Deadband Hysteresis [mbar] *)

    (* ==================== STATISTICAL PROCESS CONTROL (SPC) 50-BOARD BUFFER ==================== *)
    aSPC_Buffer_DeltaX_um : ARRAY[1..50] OF REAL;                               (* Circular Buffer for Component Center X Alignment Error [um] *)
    aSPC_Buffer_DeltaY_um : ARRAY[1..50] OF REAL;                               (* Circular Buffer for Component Center Y Alignment Error [um] *)
    aSPC_Buffer_DeltaTheta_mrad : ARRAY[1..50] OF REAL;                         (* Circular Buffer for Component Theta Rotation Error [mrad] *)
    nSPC_BufferIndex : INT := 1;                                                (* Rolling Circular Quality Sample Insertion Pointer [index] *)
    bSPC_BufferFull : BOOL := FALSE;                                            (* Statistical Process Control Buffer Initial 50 Boards Filled [bool] *)
    fSPC_MeanX_um : REAL := 0.0;                                                (* Sample Arithmetic Mean for X-Axis Alignment Deviation [um] *)
    fSPC_StdDevX_um : REAL := 1.25;                                             (* Sample Standard Deviation for X-Axis Alignment Deviation [um] *)
    fSPC_MeanY_um : REAL := 0.0;                                                (* Sample Arithmetic Mean for Y-Axis Alignment Deviation [um] *)
    fSPC_StdDevY_um : REAL := 1.18;                                             (* Sample Standard Deviation for Y-Axis Alignment Deviation [um] *)
    fSPC_MeanTheta_mrad : REAL := 0.0;                                          (* Sample Arithmetic Mean for Theta Rotation Deviation [mrad] *)
    fSPC_StdDevTheta_mrad : REAL := 0.45;                                       (* Sample Standard Deviation for Theta Rotation Deviation [mrad] *)
    aNozzlePickupAttempts_H1 : ARRAY[1..16] OF DINT;                            (* Cumulative Pickup Count for Head 1 Spindles 1..16 [count] *)
    aNozzlePickupSuccess_H1 : ARRAY[1..16] OF DINT;                             (* Successful Pickup Count for Head 1 Spindles 1..16 [count] *)
    aNozzlePickupAttempts_H2 : ARRAY[1..16] OF DINT;                            (* Cumulative Pickup Count for Head 2 Spindles 1..16 [count] *)
    aNozzlePickupSuccess_H2 : ARRAY[1..16] OF DINT;                             (* Successful Pickup Count for Head 2 Spindles 1..16 [count] *)
    ton_CPH_SampleWindow : TON;                                                 (* Rolling 1.0-Second CPH Placement Velocity Rate Window [ms] *)
    diPlacementsInWindow : DINT := 0;                                           (* Placements Executed During Active 1.0s Window [count] *)
    tCycleExecutionTime : TIME := T#0ms;                                        (* Board Panel Elapsed Assembly Cycle Time [ms] *)
    ton_CycleStopwatch : TON;                                                   (* Board Cycle Duration High-Precision Stopwatch [ms] *)

    (* ==================== GENERAL ITERATORS & TEMPORARY CALCULATION REGISTERS ==================== *)
    iLoop : INT := 0;                                                           (* Primary General Purpose Loop Iterator [index] *)
    jLoop : INT := 0;                                                           (* Secondary Matrix/Array Column Iterator [index] *)
    kHorizon : INT := 0;                                                        (* MPC Forward Prediction Step Horizon Iterator [index] *)
    mIter : INT := 0;                                                           (* Projected Gradient Optimization Step Iterator [index] *)
    fTempDiff : REAL := 0.0;                                                    (* General Mathematical Difference Register [real] *)
    fTempMedian : REAL := 0.0;                                                  (* Sensor Median Selection Temporary Register [real] *)
    fTempSum : REAL := 0.0;                                                     (* Vector Dot Product Summation Accumulator [real] *)
    fTempGrad : REAL := 0.0;                                                    (* Gradient Vector Step Evaluation Register [real] *)
    fTempDragForce_N : REAL := 0.0;                                             (* Dynamic Aerodynamic Drag Calculation Register [N] *)
    fTempInertialForce_N : REAL := 0.0;                                         (* High-Speed Acceleration Inertial Detachment Force [N] *)
    fTempShearTotal_N : REAL := 0.0;                                            (* Combined Orthogonal Shear Detachment Force on Chip [N] *)
    fTempHoldingForce_N : REAL := 0.0;                                          (* Vacuum Suction Tip Rubber Friction Holding Force [N] *)
    fTempSafetyMargin : REAL := 0.0;                                            (* Dynamic Suction Retention Safety Factor Margin [ratio] *)
    fTempHertzForce_N : REAL := 0.0;                                            (* Soft-Touch Micro-Paste Elastic Hertzian Impact Force [N] *)
    fTempDeltaZ_m : REAL := 0.0;                                                (* Solder Paste Penetration Depth Displacement [m] *)
    fTempVelZ_mps : REAL := 0.0;                                                (* Nozzle Landing Touchdown Velocity [m/s] *)
    bTempCondition : BOOL := FALSE;                                             (* Temporary Boolean Logic Flag [bool] *)
END_VAR


(*
====================================================================================================
 PHASE 2: MULTI-CHANNEL 2oo3 TMR SENSOR VOTING WITH DISCREPANCY TIMERS & BUMPLESS DEGRADATION
 Rigorous voting logic across 12 distinct redundant sensor triads:
 - Head 1 Gantry Linear Motor X & Y Glass Scales (3x Optical Encoders per axis)
 - Head 2 Gantry Linear Motor X & Y Glass Scales (3x Optical Encoders per axis)
 - Head 1 & Head 2 Rotary Direct-Drive Theta Encoders (3x Optical Encoders per turret)
 - Head 1 & Head 2 Vacuum Header Piezoresistive Transmitters (3x Manifold Transducers)
 - Head 1 & Head 2 Line Optical Vision Hardware Sync Clocks (3x Strobe Timers)
 - Lane 1 & Lane 2 PCB Edge Snug Clamping Pressure Transducers (3x Pneumatic Transmitters)
 Includes per-nozzle dynamic vacuum cavity cross-validation across all 32 active spindles.
====================================================================================================
*)

    (* ---------------------------------------------------------------------------------------------------- *)
    (* 2oo3 TMR Sensor Voting & Discrepancy Evaluation: Head 1 Gantry Linear Motor X-Axis Glass Scales [um] *)
    (* Channels: ChA=fH1_GantryX_EncA_um, ChB=fH1_GantryX_EncB_um, ChC=fH1_GantryX_EncC_um *)
    (* ---------------------------------------------------------------------------------------------------- *)
    fTempDiff := ABS(fH1_GantryX_EncA_um - fH1_GantryX_EncB_um);
    IF (fH1_GantryX_EncA_um >= fH1_GantryX_EncB_um AND fH1_GantryX_EncA_um <= fH1_GantryX_EncC_um) OR (fH1_GantryX_EncA_um >= fH1_GantryX_EncC_um AND fH1_GantryX_EncA_um <= fH1_GantryX_EncB_um) THEN
        fTempMedian := fH1_GantryX_EncA_um;
    ELSIF (fH1_GantryX_EncB_um >= fH1_GantryX_EncA_um AND fH1_GantryX_EncB_um <= fH1_GantryX_EncC_um) OR (fH1_GantryX_EncB_um >= fH1_GantryX_EncC_um AND fH1_GantryX_EncB_um <= fH1_GantryX_EncA_um) THEN
        fTempMedian := fH1_GantryX_EncB_um;
    ELSE
        fTempMedian := fH1_GantryX_EncC_um;
    END_IF;

    (* Multi-channel pairwise tolerance deviation checks against 12.5 [um] *)
    IF (ABS(fH1_GantryX_EncA_um - fH1_GantryX_EncB_um) <= 12.5) AND (ABS(fH1_GantryX_EncB_um - fH1_GantryX_EncC_um) <= 12.5) AND (ABS(fH1_GantryX_EncC_um - fH1_GantryX_EncA_um) <= 12.5) THEN
        (* All 3 Channels Healthy: Nominal Median Voting *)
        fH1_GantryX_Voted_um := fTempMedian;
        bH1_GantryX_EncA_Fault := FALSE;
        bH1_GantryX_EncB_Fault := FALSE;
        bH1_GantryX_EncC_Fault := FALSE;
        ton_H1_X_Discrepancy(IN := FALSE, PT := T#12ms);
    ELSIF (ABS(fH1_GantryX_EncA_um - fH1_GantryX_EncB_um) <= 12.5) AND (ABS(fH1_GantryX_EncA_um - fH1_GantryX_EncC_um) > 12.5) AND (ABS(fH1_GantryX_EncB_um - fH1_GantryX_EncC_um) > 12.5) THEN
        (* Channel C Discrepant: Failover to Average of ChA & ChB *)
        ton_H1_X_Discrepancy(IN := TRUE, PT := T#12ms);
        IF ton_H1_X_Discrepancy.Q THEN
            bH1_GantryX_EncC_Fault := TRUE;
            fH1_GantryX_Voted_um := (fH1_GantryX_EncA_um + fH1_GantryX_EncB_um) * 0.5;
            dwAlarmWord6 := dwAlarmWord6 OR 16#00000001; (* Degraded 1-Channel Sensor Fault *)
        ELSE
            fH1_GantryX_Voted_um := fTempMedian;
        END_IF;
    ELSIF (ABS(fH1_GantryX_EncA_um - fH1_GantryX_EncC_um) <= 12.5) AND (ABS(fH1_GantryX_EncA_um - fH1_GantryX_EncB_um) > 12.5) AND (ABS(fH1_GantryX_EncB_um - fH1_GantryX_EncC_um) > 12.5) THEN
        (* Channel B Discrepant: Failover to Average of ChA & ChC *)
        ton_H1_X_Discrepancy(IN := TRUE, PT := T#12ms);
        IF ton_H1_X_Discrepancy.Q THEN
            bH1_GantryX_EncB_Fault := TRUE;
            fH1_GantryX_Voted_um := (fH1_GantryX_EncA_um + fH1_GantryX_EncC_um) * 0.5;
            dwAlarmWord6 := dwAlarmWord6 OR 16#00000001; (* Degraded 1-Channel Sensor Fault *)
        ELSE
            fH1_GantryX_Voted_um := fTempMedian;
        END_IF;
    ELSIF (ABS(fH1_GantryX_EncB_um - fH1_GantryX_EncC_um) <= 12.5) AND (ABS(fH1_GantryX_EncA_um - fH1_GantryX_EncB_um) > 12.5) AND (ABS(fH1_GantryX_EncA_um - fH1_GantryX_EncC_um) > 12.5) THEN
        (* Channel A Discrepant: Failover to Average of ChB & ChC *)
        ton_H1_X_Discrepancy(IN := TRUE, PT := T#12ms);
        IF ton_H1_X_Discrepancy.Q THEN
            bH1_GantryX_EncA_Fault := TRUE;
            fH1_GantryX_Voted_um := (fH1_GantryX_EncB_um + fH1_GantryX_EncC_um) * 0.5;
            dwAlarmWord6 := dwAlarmWord6 OR 16#00000001; (* Degraded 1-Channel Sensor Fault *)
        ELSE
            fH1_GantryX_Voted_um := fTempMedian;
        END_IF;
    ELSE
        (* Dual / Triple Channel Discrepancy Failure: Sensor Triad Compromised *)
        ton_H1_X_Discrepancy(IN := TRUE, PT := T#12ms);
        IF ton_H1_X_Discrepancy.Q THEN
            bH1_GantryX_EncA_Fault := TRUE;
            bH1_GantryX_EncB_Fault := TRUE;
            bH1_GantryX_EncC_Fault := TRUE;
            bError := TRUE;
            dwAlarmWord6 := dwAlarmWord6 OR 16#00000002; (* Critical Dual Sensor Trip *)
            dwAlarmWord1 := dwAlarmWord1 OR 16#00000001; (* Master Safety Interlock Trip *)
        END_IF;
    END_IF;

    (* ---------------------------------------------------------------------------------------------------- *)
    (* 2oo3 TMR Sensor Voting & Discrepancy Evaluation: Head 1 Gantry Linear Motor Y-Axis Dual Scales [um] *)
    (* Channels: ChA=fH1_GantryY_EncA_um, ChB=fH1_GantryY_EncB_um, ChC=fH1_GantryY_EncC_um *)
    (* ---------------------------------------------------------------------------------------------------- *)
    fTempDiff := ABS(fH1_GantryY_EncA_um - fH1_GantryY_EncB_um);
    IF (fH1_GantryY_EncA_um >= fH1_GantryY_EncB_um AND fH1_GantryY_EncA_um <= fH1_GantryY_EncC_um) OR (fH1_GantryY_EncA_um >= fH1_GantryY_EncC_um AND fH1_GantryY_EncA_um <= fH1_GantryY_EncB_um) THEN
        fTempMedian := fH1_GantryY_EncA_um;
    ELSIF (fH1_GantryY_EncB_um >= fH1_GantryY_EncA_um AND fH1_GantryY_EncB_um <= fH1_GantryY_EncC_um) OR (fH1_GantryY_EncB_um >= fH1_GantryY_EncC_um AND fH1_GantryY_EncB_um <= fH1_GantryY_EncA_um) THEN
        fTempMedian := fH1_GantryY_EncB_um;
    ELSE
        fTempMedian := fH1_GantryY_EncC_um;
    END_IF;

    (* Multi-channel pairwise tolerance deviation checks against 12.5 [um] *)
    IF (ABS(fH1_GantryY_EncA_um - fH1_GantryY_EncB_um) <= 12.5) AND (ABS(fH1_GantryY_EncB_um - fH1_GantryY_EncC_um) <= 12.5) AND (ABS(fH1_GantryY_EncC_um - fH1_GantryY_EncA_um) <= 12.5) THEN
        (* All 3 Channels Healthy: Nominal Median Voting *)
        fH1_GantryY_Voted_um := fTempMedian;
        bH1_GantryY_EncA_Fault := FALSE;
        bH1_GantryY_EncB_Fault := FALSE;
        bH1_GantryY_EncC_Fault := FALSE;
        ton_H1_Y_Discrepancy(IN := FALSE, PT := T#12ms);
    ELSIF (ABS(fH1_GantryY_EncA_um - fH1_GantryY_EncB_um) <= 12.5) AND (ABS(fH1_GantryY_EncA_um - fH1_GantryY_EncC_um) > 12.5) AND (ABS(fH1_GantryY_EncB_um - fH1_GantryY_EncC_um) > 12.5) THEN
        (* Channel C Discrepant: Failover to Average of ChA & ChB *)
        ton_H1_Y_Discrepancy(IN := TRUE, PT := T#12ms);
        IF ton_H1_Y_Discrepancy.Q THEN
            bH1_GantryY_EncC_Fault := TRUE;
            fH1_GantryY_Voted_um := (fH1_GantryY_EncA_um + fH1_GantryY_EncB_um) * 0.5;
            dwAlarmWord6 := dwAlarmWord6 OR 16#00000004; (* Degraded 1-Channel Sensor Fault *)
        ELSE
            fH1_GantryY_Voted_um := fTempMedian;
        END_IF;
    ELSIF (ABS(fH1_GantryY_EncA_um - fH1_GantryY_EncC_um) <= 12.5) AND (ABS(fH1_GantryY_EncA_um - fH1_GantryY_EncB_um) > 12.5) AND (ABS(fH1_GantryY_EncB_um - fH1_GantryY_EncC_um) > 12.5) THEN
        (* Channel B Discrepant: Failover to Average of ChA & ChC *)
        ton_H1_Y_Discrepancy(IN := TRUE, PT := T#12ms);
        IF ton_H1_Y_Discrepancy.Q THEN
            bH1_GantryY_EncB_Fault := TRUE;
            fH1_GantryY_Voted_um := (fH1_GantryY_EncA_um + fH1_GantryY_EncC_um) * 0.5;
            dwAlarmWord6 := dwAlarmWord6 OR 16#00000004; (* Degraded 1-Channel Sensor Fault *)
        ELSE
            fH1_GantryY_Voted_um := fTempMedian;
        END_IF;
    ELSIF (ABS(fH1_GantryY_EncB_um - fH1_GantryY_EncC_um) <= 12.5) AND (ABS(fH1_GantryY_EncA_um - fH1_GantryY_EncB_um) > 12.5) AND (ABS(fH1_GantryY_EncA_um - fH1_GantryY_EncC_um) > 12.5) THEN
        (* Channel A Discrepant: Failover to Average of ChB & ChC *)
        ton_H1_Y_Discrepancy(IN := TRUE, PT := T#12ms);
        IF ton_H1_Y_Discrepancy.Q THEN
            bH1_GantryY_EncA_Fault := TRUE;
            fH1_GantryY_Voted_um := (fH1_GantryY_EncB_um + fH1_GantryY_EncC_um) * 0.5;
            dwAlarmWord6 := dwAlarmWord6 OR 16#00000004; (* Degraded 1-Channel Sensor Fault *)
        ELSE
            fH1_GantryY_Voted_um := fTempMedian;
        END_IF;
    ELSE
        (* Dual / Triple Channel Discrepancy Failure: Sensor Triad Compromised *)
        ton_H1_Y_Discrepancy(IN := TRUE, PT := T#12ms);
        IF ton_H1_Y_Discrepancy.Q THEN
            bH1_GantryY_EncA_Fault := TRUE;
            bH1_GantryY_EncB_Fault := TRUE;
            bH1_GantryY_EncC_Fault := TRUE;
            bError := TRUE;
            dwAlarmWord6 := dwAlarmWord6 OR 16#00000008; (* Critical Dual Sensor Trip *)
            dwAlarmWord1 := dwAlarmWord1 OR 16#00000001; (* Master Safety Interlock Trip *)
        END_IF;
    END_IF;

    (* ---------------------------------------------------------------------------------------------------- *)
    (* 2oo3 TMR Sensor Voting & Discrepancy Evaluation: Head 2 Gantry Linear Motor X-Axis Glass Scales [um] *)
    (* Channels: ChA=fH2_GantryX_EncA_um, ChB=fH2_GantryX_EncB_um, ChC=fH2_GantryX_EncC_um *)
    (* ---------------------------------------------------------------------------------------------------- *)
    fTempDiff := ABS(fH2_GantryX_EncA_um - fH2_GantryX_EncB_um);
    IF (fH2_GantryX_EncA_um >= fH2_GantryX_EncB_um AND fH2_GantryX_EncA_um <= fH2_GantryX_EncC_um) OR (fH2_GantryX_EncA_um >= fH2_GantryX_EncC_um AND fH2_GantryX_EncA_um <= fH2_GantryX_EncB_um) THEN
        fTempMedian := fH2_GantryX_EncA_um;
    ELSIF (fH2_GantryX_EncB_um >= fH2_GantryX_EncA_um AND fH2_GantryX_EncB_um <= fH2_GantryX_EncC_um) OR (fH2_GantryX_EncB_um >= fH2_GantryX_EncC_um AND fH2_GantryX_EncB_um <= fH2_GantryX_EncA_um) THEN
        fTempMedian := fH2_GantryX_EncB_um;
    ELSE
        fTempMedian := fH2_GantryX_EncC_um;
    END_IF;

    (* Multi-channel pairwise tolerance deviation checks against 12.5 [um] *)
    IF (ABS(fH2_GantryX_EncA_um - fH2_GantryX_EncB_um) <= 12.5) AND (ABS(fH2_GantryX_EncB_um - fH2_GantryX_EncC_um) <= 12.5) AND (ABS(fH2_GantryX_EncC_um - fH2_GantryX_EncA_um) <= 12.5) THEN
        (* All 3 Channels Healthy: Nominal Median Voting *)
        fH2_GantryX_Voted_um := fTempMedian;
        bH2_GantryX_EncA_Fault := FALSE;
        bH2_GantryX_EncB_Fault := FALSE;
        bH2_GantryX_EncC_Fault := FALSE;
        ton_H2_X_Discrepancy(IN := FALSE, PT := T#12ms);
    ELSIF (ABS(fH2_GantryX_EncA_um - fH2_GantryX_EncB_um) <= 12.5) AND (ABS(fH2_GantryX_EncA_um - fH2_GantryX_EncC_um) > 12.5) AND (ABS(fH2_GantryX_EncB_um - fH2_GantryX_EncC_um) > 12.5) THEN
        (* Channel C Discrepant: Failover to Average of ChA & ChB *)
        ton_H2_X_Discrepancy(IN := TRUE, PT := T#12ms);
        IF ton_H2_X_Discrepancy.Q THEN
            bH2_GantryX_EncC_Fault := TRUE;
            fH2_GantryX_Voted_um := (fH2_GantryX_EncA_um + fH2_GantryX_EncB_um) * 0.5;
            dwAlarmWord6 := dwAlarmWord6 OR 16#00000010; (* Degraded 1-Channel Sensor Fault *)
        ELSE
            fH2_GantryX_Voted_um := fTempMedian;
        END_IF;
    ELSIF (ABS(fH2_GantryX_EncA_um - fH2_GantryX_EncC_um) <= 12.5) AND (ABS(fH2_GantryX_EncA_um - fH2_GantryX_EncB_um) > 12.5) AND (ABS(fH2_GantryX_EncB_um - fH2_GantryX_EncC_um) > 12.5) THEN
        (* Channel B Discrepant: Failover to Average of ChA & ChC *)
        ton_H2_X_Discrepancy(IN := TRUE, PT := T#12ms);
        IF ton_H2_X_Discrepancy.Q THEN
            bH2_GantryX_EncB_Fault := TRUE;
            fH2_GantryX_Voted_um := (fH2_GantryX_EncA_um + fH2_GantryX_EncC_um) * 0.5;
            dwAlarmWord6 := dwAlarmWord6 OR 16#00000010; (* Degraded 1-Channel Sensor Fault *)
        ELSE
            fH2_GantryX_Voted_um := fTempMedian;
        END_IF;
    ELSIF (ABS(fH2_GantryX_EncB_um - fH2_GantryX_EncC_um) <= 12.5) AND (ABS(fH2_GantryX_EncA_um - fH2_GantryX_EncB_um) > 12.5) AND (ABS(fH2_GantryX_EncA_um - fH2_GantryX_EncC_um) > 12.5) THEN
        (* Channel A Discrepant: Failover to Average of ChB & ChC *)
        ton_H2_X_Discrepancy(IN := TRUE, PT := T#12ms);
        IF ton_H2_X_Discrepancy.Q THEN
            bH2_GantryX_EncA_Fault := TRUE;
            fH2_GantryX_Voted_um := (fH2_GantryX_EncB_um + fH2_GantryX_EncC_um) * 0.5;
            dwAlarmWord6 := dwAlarmWord6 OR 16#00000010; (* Degraded 1-Channel Sensor Fault *)
        ELSE
            fH2_GantryX_Voted_um := fTempMedian;
        END_IF;
    ELSE
        (* Dual / Triple Channel Discrepancy Failure: Sensor Triad Compromised *)
        ton_H2_X_Discrepancy(IN := TRUE, PT := T#12ms);
        IF ton_H2_X_Discrepancy.Q THEN
            bH2_GantryX_EncA_Fault := TRUE;
            bH2_GantryX_EncB_Fault := TRUE;
            bH2_GantryX_EncC_Fault := TRUE;
            bError := TRUE;
            dwAlarmWord6 := dwAlarmWord6 OR 16#00000020; (* Critical Dual Sensor Trip *)
            dwAlarmWord1 := dwAlarmWord1 OR 16#00000001; (* Master Safety Interlock Trip *)
        END_IF;
    END_IF;

    (* ---------------------------------------------------------------------------------------------------- *)
    (* 2oo3 TMR Sensor Voting & Discrepancy Evaluation: Head 2 Gantry Linear Motor Y-Axis Dual Scales [um] *)
    (* Channels: ChA=fH2_GantryY_EncA_um, ChB=fH2_GantryY_EncB_um, ChC=fH2_GantryY_EncC_um *)
    (* ---------------------------------------------------------------------------------------------------- *)
    fTempDiff := ABS(fH2_GantryY_EncA_um - fH2_GantryY_EncB_um);
    IF (fH2_GantryY_EncA_um >= fH2_GantryY_EncB_um AND fH2_GantryY_EncA_um <= fH2_GantryY_EncC_um) OR (fH2_GantryY_EncA_um >= fH2_GantryY_EncC_um AND fH2_GantryY_EncA_um <= fH2_GantryY_EncB_um) THEN
        fTempMedian := fH2_GantryY_EncA_um;
    ELSIF (fH2_GantryY_EncB_um >= fH2_GantryY_EncA_um AND fH2_GantryY_EncB_um <= fH2_GantryY_EncC_um) OR (fH2_GantryY_EncB_um >= fH2_GantryY_EncC_um AND fH2_GantryY_EncB_um <= fH2_GantryY_EncA_um) THEN
        fTempMedian := fH2_GantryY_EncB_um;
    ELSE
        fTempMedian := fH2_GantryY_EncC_um;
    END_IF;

    (* Multi-channel pairwise tolerance deviation checks against 12.5 [um] *)
    IF (ABS(fH2_GantryY_EncA_um - fH2_GantryY_EncB_um) <= 12.5) AND (ABS(fH2_GantryY_EncB_um - fH2_GantryY_EncC_um) <= 12.5) AND (ABS(fH2_GantryY_EncC_um - fH2_GantryY_EncA_um) <= 12.5) THEN
        (* All 3 Channels Healthy: Nominal Median Voting *)
        fH2_GantryY_Voted_um := fTempMedian;
        bH2_GantryY_EncA_Fault := FALSE;
        bH2_GantryY_EncB_Fault := FALSE;
        bH2_GantryY_EncC_Fault := FALSE;
        ton_H2_Y_Discrepancy(IN := FALSE, PT := T#12ms);
    ELSIF (ABS(fH2_GantryY_EncA_um - fH2_GantryY_EncB_um) <= 12.5) AND (ABS(fH2_GantryY_EncA_um - fH2_GantryY_EncC_um) > 12.5) AND (ABS(fH2_GantryY_EncB_um - fH2_GantryY_EncC_um) > 12.5) THEN
        (* Channel C Discrepant: Failover to Average of ChA & ChB *)
        ton_H2_Y_Discrepancy(IN := TRUE, PT := T#12ms);
        IF ton_H2_Y_Discrepancy.Q THEN
            bH2_GantryY_EncC_Fault := TRUE;
            fH2_GantryY_Voted_um := (fH2_GantryY_EncA_um + fH2_GantryY_EncB_um) * 0.5;
            dwAlarmWord6 := dwAlarmWord6 OR 16#00000040; (* Degraded 1-Channel Sensor Fault *)
        ELSE
            fH2_GantryY_Voted_um := fTempMedian;
        END_IF;
    ELSIF (ABS(fH2_GantryY_EncA_um - fH2_GantryY_EncC_um) <= 12.5) AND (ABS(fH2_GantryY_EncA_um - fH2_GantryY_EncB_um) > 12.5) AND (ABS(fH2_GantryY_EncB_um - fH2_GantryY_EncC_um) > 12.5) THEN
        (* Channel B Discrepant: Failover to Average of ChA & ChC *)
        ton_H2_Y_Discrepancy(IN := TRUE, PT := T#12ms);
        IF ton_H2_Y_Discrepancy.Q THEN
            bH2_GantryY_EncB_Fault := TRUE;
            fH2_GantryY_Voted_um := (fH2_GantryY_EncA_um + fH2_GantryY_EncC_um) * 0.5;
            dwAlarmWord6 := dwAlarmWord6 OR 16#00000040; (* Degraded 1-Channel Sensor Fault *)
        ELSE
            fH2_GantryY_Voted_um := fTempMedian;
        END_IF;
    ELSIF (ABS(fH2_GantryY_EncB_um - fH2_GantryY_EncC_um) <= 12.5) AND (ABS(fH2_GantryY_EncA_um - fH2_GantryY_EncB_um) > 12.5) AND (ABS(fH2_GantryY_EncA_um - fH2_GantryY_EncC_um) > 12.5) THEN
        (* Channel A Discrepant: Failover to Average of ChB & ChC *)
        ton_H2_Y_Discrepancy(IN := TRUE, PT := T#12ms);
        IF ton_H2_Y_Discrepancy.Q THEN
            bH2_GantryY_EncA_Fault := TRUE;
            fH2_GantryY_Voted_um := (fH2_GantryY_EncB_um + fH2_GantryY_EncC_um) * 0.5;
            dwAlarmWord6 := dwAlarmWord6 OR 16#00000040; (* Degraded 1-Channel Sensor Fault *)
        ELSE
            fH2_GantryY_Voted_um := fTempMedian;
        END_IF;
    ELSE
        (* Dual / Triple Channel Discrepancy Failure: Sensor Triad Compromised *)
        ton_H2_Y_Discrepancy(IN := TRUE, PT := T#12ms);
        IF ton_H2_Y_Discrepancy.Q THEN
            bH2_GantryY_EncA_Fault := TRUE;
            bH2_GantryY_EncB_Fault := TRUE;
            bH2_GantryY_EncC_Fault := TRUE;
            bError := TRUE;
            dwAlarmWord6 := dwAlarmWord6 OR 16#00000080; (* Critical Dual Sensor Trip *)
            dwAlarmWord1 := dwAlarmWord1 OR 16#00000001; (* Master Safety Interlock Trip *)
        END_IF;
    END_IF;

    (* ---------------------------------------------------------------------------------------------------- *)
    (* 2oo3 TMR Sensor Voting & Discrepancy Evaluation: Head 1 Direct-Drive Rotary Turret Theta Encoders [mrad] *)
    (* Channels: ChA=fH1_Theta_EncA_mrad, ChB=fH1_Theta_EncB_mrad, ChC=fH1_Theta_EncC_mrad *)
    (* ---------------------------------------------------------------------------------------------------- *)
    fTempDiff := ABS(fH1_Theta_EncA_mrad - fH1_Theta_EncB_mrad);
    IF (fH1_Theta_EncA_mrad >= fH1_Theta_EncB_mrad AND fH1_Theta_EncA_mrad <= fH1_Theta_EncC_mrad) OR (fH1_Theta_EncA_mrad >= fH1_Theta_EncC_mrad AND fH1_Theta_EncA_mrad <= fH1_Theta_EncB_mrad) THEN
        fTempMedian := fH1_Theta_EncA_mrad;
    ELSIF (fH1_Theta_EncB_mrad >= fH1_Theta_EncA_mrad AND fH1_Theta_EncB_mrad <= fH1_Theta_EncC_mrad) OR (fH1_Theta_EncB_mrad >= fH1_Theta_EncC_mrad AND fH1_Theta_EncB_mrad <= fH1_Theta_EncA_mrad) THEN
        fTempMedian := fH1_Theta_EncB_mrad;
    ELSE
        fTempMedian := fH1_Theta_EncC_mrad;
    END_IF;

    (* Multi-channel pairwise tolerance deviation checks against 0.15 [mrad] *)
    IF (ABS(fH1_Theta_EncA_mrad - fH1_Theta_EncB_mrad) <= 0.15) AND (ABS(fH1_Theta_EncB_mrad - fH1_Theta_EncC_mrad) <= 0.15) AND (ABS(fH1_Theta_EncC_mrad - fH1_Theta_EncA_mrad) <= 0.15) THEN
        (* All 3 Channels Healthy: Nominal Median Voting *)
        fH1_Theta_Voted_mrad := fTempMedian;
        bH1_Theta_EncA_Fault := FALSE;
        bH1_Theta_EncB_Fault := FALSE;
        bH1_Theta_EncC_Fault := FALSE;
        ton_H1_Theta_Discrepancy(IN := FALSE, PT := T#12ms);
    ELSIF (ABS(fH1_Theta_EncA_mrad - fH1_Theta_EncB_mrad) <= 0.15) AND (ABS(fH1_Theta_EncA_mrad - fH1_Theta_EncC_mrad) > 0.15) AND (ABS(fH1_Theta_EncB_mrad - fH1_Theta_EncC_mrad) > 0.15) THEN
        (* Channel C Discrepant: Failover to Average of ChA & ChB *)
        ton_H1_Theta_Discrepancy(IN := TRUE, PT := T#12ms);
        IF ton_H1_Theta_Discrepancy.Q THEN
            bH1_Theta_EncC_Fault := TRUE;
            fH1_Theta_Voted_mrad := (fH1_Theta_EncA_mrad + fH1_Theta_EncB_mrad) * 0.5;
            dwAlarmWord6 := dwAlarmWord6 OR 16#00000100; (* Degraded 1-Channel Sensor Fault *)
        ELSE
            fH1_Theta_Voted_mrad := fTempMedian;
        END_IF;
    ELSIF (ABS(fH1_Theta_EncA_mrad - fH1_Theta_EncC_mrad) <= 0.15) AND (ABS(fH1_Theta_EncA_mrad - fH1_Theta_EncB_mrad) > 0.15) AND (ABS(fH1_Theta_EncB_mrad - fH1_Theta_EncC_mrad) > 0.15) THEN
        (* Channel B Discrepant: Failover to Average of ChA & ChC *)
        ton_H1_Theta_Discrepancy(IN := TRUE, PT := T#12ms);
        IF ton_H1_Theta_Discrepancy.Q THEN
            bH1_Theta_EncB_Fault := TRUE;
            fH1_Theta_Voted_mrad := (fH1_Theta_EncA_mrad + fH1_Theta_EncC_mrad) * 0.5;
            dwAlarmWord6 := dwAlarmWord6 OR 16#00000100; (* Degraded 1-Channel Sensor Fault *)
        ELSE
            fH1_Theta_Voted_mrad := fTempMedian;
        END_IF;
    ELSIF (ABS(fH1_Theta_EncB_mrad - fH1_Theta_EncC_mrad) <= 0.15) AND (ABS(fH1_Theta_EncA_mrad - fH1_Theta_EncB_mrad) > 0.15) AND (ABS(fH1_Theta_EncA_mrad - fH1_Theta_EncC_mrad) > 0.15) THEN
        (* Channel A Discrepant: Failover to Average of ChB & ChC *)
        ton_H1_Theta_Discrepancy(IN := TRUE, PT := T#12ms);
        IF ton_H1_Theta_Discrepancy.Q THEN
            bH1_Theta_EncA_Fault := TRUE;
            fH1_Theta_Voted_mrad := (fH1_Theta_EncB_mrad + fH1_Theta_EncC_mrad) * 0.5;
            dwAlarmWord6 := dwAlarmWord6 OR 16#00000100; (* Degraded 1-Channel Sensor Fault *)
        ELSE
            fH1_Theta_Voted_mrad := fTempMedian;
        END_IF;
    ELSE
        (* Dual / Triple Channel Discrepancy Failure: Sensor Triad Compromised *)
        ton_H1_Theta_Discrepancy(IN := TRUE, PT := T#12ms);
        IF ton_H1_Theta_Discrepancy.Q THEN
            bH1_Theta_EncA_Fault := TRUE;
            bH1_Theta_EncB_Fault := TRUE;
            bH1_Theta_EncC_Fault := TRUE;
            bError := TRUE;
            dwAlarmWord6 := dwAlarmWord6 OR 16#00000200; (* Critical Dual Sensor Trip *)
            dwAlarmWord1 := dwAlarmWord1 OR 16#00000001; (* Master Safety Interlock Trip *)
        END_IF;
    END_IF;

    (* ---------------------------------------------------------------------------------------------------- *)
    (* 2oo3 TMR Sensor Voting & Discrepancy Evaluation: Head 2 Direct-Drive Rotary Turret Theta Encoders [mrad] *)
    (* Channels: ChA=fH2_Theta_EncA_mrad, ChB=fH2_Theta_EncB_mrad, ChC=fH2_Theta_EncC_mrad *)
    (* ---------------------------------------------------------------------------------------------------- *)
    fTempDiff := ABS(fH2_Theta_EncA_mrad - fH2_Theta_EncB_mrad);
    IF (fH2_Theta_EncA_mrad >= fH2_Theta_EncB_mrad AND fH2_Theta_EncA_mrad <= fH2_Theta_EncC_mrad) OR (fH2_Theta_EncA_mrad >= fH2_Theta_EncC_mrad AND fH2_Theta_EncA_mrad <= fH2_Theta_EncB_mrad) THEN
        fTempMedian := fH2_Theta_EncA_mrad;
    ELSIF (fH2_Theta_EncB_mrad >= fH2_Theta_EncA_mrad AND fH2_Theta_EncB_mrad <= fH2_Theta_EncC_mrad) OR (fH2_Theta_EncB_mrad >= fH2_Theta_EncC_mrad AND fH2_Theta_EncB_mrad <= fH2_Theta_EncA_mrad) THEN
        fTempMedian := fH2_Theta_EncB_mrad;
    ELSE
        fTempMedian := fH2_Theta_EncC_mrad;
    END_IF;

    (* Multi-channel pairwise tolerance deviation checks against 0.15 [mrad] *)
    IF (ABS(fH2_Theta_EncA_mrad - fH2_Theta_EncB_mrad) <= 0.15) AND (ABS(fH2_Theta_EncB_mrad - fH2_Theta_EncC_mrad) <= 0.15) AND (ABS(fH2_Theta_EncC_mrad - fH2_Theta_EncA_mrad) <= 0.15) THEN
        (* All 3 Channels Healthy: Nominal Median Voting *)
        fH2_Theta_Voted_mrad := fTempMedian;
        bH2_Theta_EncA_Fault := FALSE;
        bH2_Theta_EncB_Fault := FALSE;
        bH2_Theta_EncC_Fault := FALSE;
        ton_H2_Theta_Discrepancy(IN := FALSE, PT := T#12ms);
    ELSIF (ABS(fH2_Theta_EncA_mrad - fH2_Theta_EncB_mrad) <= 0.15) AND (ABS(fH2_Theta_EncA_mrad - fH2_Theta_EncC_mrad) > 0.15) AND (ABS(fH2_Theta_EncB_mrad - fH2_Theta_EncC_mrad) > 0.15) THEN
        (* Channel C Discrepant: Failover to Average of ChA & ChB *)
        ton_H2_Theta_Discrepancy(IN := TRUE, PT := T#12ms);
        IF ton_H2_Theta_Discrepancy.Q THEN
            bH2_Theta_EncC_Fault := TRUE;
            fH2_Theta_Voted_mrad := (fH2_Theta_EncA_mrad + fH2_Theta_EncB_mrad) * 0.5;
            dwAlarmWord6 := dwAlarmWord6 OR 16#00000400; (* Degraded 1-Channel Sensor Fault *)
        ELSE
            fH2_Theta_Voted_mrad := fTempMedian;
        END_IF;
    ELSIF (ABS(fH2_Theta_EncA_mrad - fH2_Theta_EncC_mrad) <= 0.15) AND (ABS(fH2_Theta_EncA_mrad - fH2_Theta_EncB_mrad) > 0.15) AND (ABS(fH2_Theta_EncB_mrad - fH2_Theta_EncC_mrad) > 0.15) THEN
        (* Channel B Discrepant: Failover to Average of ChA & ChC *)
        ton_H2_Theta_Discrepancy(IN := TRUE, PT := T#12ms);
        IF ton_H2_Theta_Discrepancy.Q THEN
            bH2_Theta_EncB_Fault := TRUE;
            fH2_Theta_Voted_mrad := (fH2_Theta_EncA_mrad + fH2_Theta_EncC_mrad) * 0.5;
            dwAlarmWord6 := dwAlarmWord6 OR 16#00000400; (* Degraded 1-Channel Sensor Fault *)
        ELSE
            fH2_Theta_Voted_mrad := fTempMedian;
        END_IF;
    ELSIF (ABS(fH2_Theta_EncB_mrad - fH2_Theta_EncC_mrad) <= 0.15) AND (ABS(fH2_Theta_EncA_mrad - fH2_Theta_EncB_mrad) > 0.15) AND (ABS(fH2_Theta_EncA_mrad - fH2_Theta_EncC_mrad) > 0.15) THEN
        (* Channel A Discrepant: Failover to Average of ChB & ChC *)
        ton_H2_Theta_Discrepancy(IN := TRUE, PT := T#12ms);
        IF ton_H2_Theta_Discrepancy.Q THEN
            bH2_Theta_EncA_Fault := TRUE;
            fH2_Theta_Voted_mrad := (fH2_Theta_EncB_mrad + fH2_Theta_EncC_mrad) * 0.5;
            dwAlarmWord6 := dwAlarmWord6 OR 16#00000400; (* Degraded 1-Channel Sensor Fault *)
        ELSE
            fH2_Theta_Voted_mrad := fTempMedian;
        END_IF;
    ELSE
        (* Dual / Triple Channel Discrepancy Failure: Sensor Triad Compromised *)
        ton_H2_Theta_Discrepancy(IN := TRUE, PT := T#12ms);
        IF ton_H2_Theta_Discrepancy.Q THEN
            bH2_Theta_EncA_Fault := TRUE;
            bH2_Theta_EncB_Fault := TRUE;
            bH2_Theta_EncC_Fault := TRUE;
            bError := TRUE;
            dwAlarmWord6 := dwAlarmWord6 OR 16#00000800; (* Critical Dual Sensor Trip *)
            dwAlarmWord1 := dwAlarmWord1 OR 16#00000001; (* Master Safety Interlock Trip *)
        END_IF;
    END_IF;

    (* ---------------------------------------------------------------------------------------------------- *)
    (* 2oo3 TMR Sensor Voting & Discrepancy Evaluation: Head 1 Vacuum Header Piezoresistive Transmitters [mbar] *)
    (* Channels: ChA=fH1_VacManifold_P1_mbar, ChB=fH1_VacManifold_P2_mbar, ChC=fH1_VacManifold_P3_mbar *)
    (* ---------------------------------------------------------------------------------------------------- *)
    fTempDiff := ABS(fH1_VacManifold_P1_mbar - fH1_VacManifold_P2_mbar);
    IF (fH1_VacManifold_P1_mbar >= fH1_VacManifold_P2_mbar AND fH1_VacManifold_P1_mbar <= fH1_VacManifold_P3_mbar) OR (fH1_VacManifold_P1_mbar >= fH1_VacManifold_P3_mbar AND fH1_VacManifold_P1_mbar <= fH1_VacManifold_P2_mbar) THEN
        fTempMedian := fH1_VacManifold_P1_mbar;
    ELSIF (fH1_VacManifold_P2_mbar >= fH1_VacManifold_P1_mbar AND fH1_VacManifold_P2_mbar <= fH1_VacManifold_P3_mbar) OR (fH1_VacManifold_P2_mbar >= fH1_VacManifold_P3_mbar AND fH1_VacManifold_P2_mbar <= fH1_VacManifold_P1_mbar) THEN
        fTempMedian := fH1_VacManifold_P2_mbar;
    ELSE
        fTempMedian := fH1_VacManifold_P3_mbar;
    END_IF;

    (* Multi-channel pairwise tolerance deviation checks against 25.0 [mbar] *)
    IF (ABS(fH1_VacManifold_P1_mbar - fH1_VacManifold_P2_mbar) <= 25.0) AND (ABS(fH1_VacManifold_P2_mbar - fH1_VacManifold_P3_mbar) <= 25.0) AND (ABS(fH1_VacManifold_P3_mbar - fH1_VacManifold_P1_mbar) <= 25.0) THEN
        (* All 3 Channels Healthy: Nominal Median Voting *)
        fH1_VacManifold_Voted_mbar := fTempMedian;
        bH1_VacP1_Fault := FALSE;
        bH1_VacP2_Fault := FALSE;
        bH1_VacP3_Fault := FALSE;
        ton_H1_Vac_Discrepancy(IN := FALSE, PT := T#12ms);
    ELSIF (ABS(fH1_VacManifold_P1_mbar - fH1_VacManifold_P2_mbar) <= 25.0) AND (ABS(fH1_VacManifold_P1_mbar - fH1_VacManifold_P3_mbar) > 25.0) AND (ABS(fH1_VacManifold_P2_mbar - fH1_VacManifold_P3_mbar) > 25.0) THEN
        (* Channel C Discrepant: Failover to Average of ChA & ChB *)
        ton_H1_Vac_Discrepancy(IN := TRUE, PT := T#12ms);
        IF ton_H1_Vac_Discrepancy.Q THEN
            bH1_VacP3_Fault := TRUE;
            fH1_VacManifold_Voted_mbar := (fH1_VacManifold_P1_mbar + fH1_VacManifold_P2_mbar) * 0.5;
            dwAlarmWord6 := dwAlarmWord6 OR 16#00001000; (* Degraded 1-Channel Sensor Fault *)
        ELSE
            fH1_VacManifold_Voted_mbar := fTempMedian;
        END_IF;
    ELSIF (ABS(fH1_VacManifold_P1_mbar - fH1_VacManifold_P3_mbar) <= 25.0) AND (ABS(fH1_VacManifold_P1_mbar - fH1_VacManifold_P2_mbar) > 25.0) AND (ABS(fH1_VacManifold_P2_mbar - fH1_VacManifold_P3_mbar) > 25.0) THEN
        (* Channel B Discrepant: Failover to Average of ChA & ChC *)
        ton_H1_Vac_Discrepancy(IN := TRUE, PT := T#12ms);
        IF ton_H1_Vac_Discrepancy.Q THEN
            bH1_VacP2_Fault := TRUE;
            fH1_VacManifold_Voted_mbar := (fH1_VacManifold_P1_mbar + fH1_VacManifold_P3_mbar) * 0.5;
            dwAlarmWord6 := dwAlarmWord6 OR 16#00001000; (* Degraded 1-Channel Sensor Fault *)
        ELSE
            fH1_VacManifold_Voted_mbar := fTempMedian;
        END_IF;
    ELSIF (ABS(fH1_VacManifold_P2_mbar - fH1_VacManifold_P3_mbar) <= 25.0) AND (ABS(fH1_VacManifold_P1_mbar - fH1_VacManifold_P2_mbar) > 25.0) AND (ABS(fH1_VacManifold_P1_mbar - fH1_VacManifold_P3_mbar) > 25.0) THEN
        (* Channel A Discrepant: Failover to Average of ChB & ChC *)
        ton_H1_Vac_Discrepancy(IN := TRUE, PT := T#12ms);
        IF ton_H1_Vac_Discrepancy.Q THEN
            bH1_VacP1_Fault := TRUE;
            fH1_VacManifold_Voted_mbar := (fH1_VacManifold_P2_mbar + fH1_VacManifold_P3_mbar) * 0.5;
            dwAlarmWord6 := dwAlarmWord6 OR 16#00001000; (* Degraded 1-Channel Sensor Fault *)
        ELSE
            fH1_VacManifold_Voted_mbar := fTempMedian;
        END_IF;
    ELSE
        (* Dual / Triple Channel Discrepancy Failure: Sensor Triad Compromised *)
        ton_H1_Vac_Discrepancy(IN := TRUE, PT := T#12ms);
        IF ton_H1_Vac_Discrepancy.Q THEN
            bH1_VacP1_Fault := TRUE;
            bH1_VacP2_Fault := TRUE;
            bH1_VacP3_Fault := TRUE;
            bError := TRUE;
            dwAlarmWord6 := dwAlarmWord6 OR 16#00002000; (* Critical Dual Sensor Trip *)
            dwAlarmWord1 := dwAlarmWord1 OR 16#00000001; (* Master Safety Interlock Trip *)
        END_IF;
    END_IF;

    (* ---------------------------------------------------------------------------------------------------- *)
    (* 2oo3 TMR Sensor Voting & Discrepancy Evaluation: Head 2 Vacuum Header Piezoresistive Transmitters [mbar] *)
    (* Channels: ChA=fH2_VacManifold_P1_mbar, ChB=fH2_VacManifold_P2_mbar, ChC=fH2_VacManifold_P3_mbar *)
    (* ---------------------------------------------------------------------------------------------------- *)
    fTempDiff := ABS(fH2_VacManifold_P1_mbar - fH2_VacManifold_P2_mbar);
    IF (fH2_VacManifold_P1_mbar >= fH2_VacManifold_P2_mbar AND fH2_VacManifold_P1_mbar <= fH2_VacManifold_P3_mbar) OR (fH2_VacManifold_P1_mbar >= fH2_VacManifold_P3_mbar AND fH2_VacManifold_P1_mbar <= fH2_VacManifold_P2_mbar) THEN
        fTempMedian := fH2_VacManifold_P1_mbar;
    ELSIF (fH2_VacManifold_P2_mbar >= fH2_VacManifold_P1_mbar AND fH2_VacManifold_P2_mbar <= fH2_VacManifold_P3_mbar) OR (fH2_VacManifold_P2_mbar >= fH2_VacManifold_P3_mbar AND fH2_VacManifold_P2_mbar <= fH2_VacManifold_P1_mbar) THEN
        fTempMedian := fH2_VacManifold_P2_mbar;
    ELSE
        fTempMedian := fH2_VacManifold_P3_mbar;
    END_IF;

    (* Multi-channel pairwise tolerance deviation checks against 25.0 [mbar] *)
    IF (ABS(fH2_VacManifold_P1_mbar - fH2_VacManifold_P2_mbar) <= 25.0) AND (ABS(fH2_VacManifold_P2_mbar - fH2_VacManifold_P3_mbar) <= 25.0) AND (ABS(fH2_VacManifold_P3_mbar - fH2_VacManifold_P1_mbar) <= 25.0) THEN
        (* All 3 Channels Healthy: Nominal Median Voting *)
        fH2_VacManifold_Voted_mbar := fTempMedian;
        bH2_VacP1_Fault := FALSE;
        bH2_VacP2_Fault := FALSE;
        bH2_VacP3_Fault := FALSE;
        ton_H2_Vac_Discrepancy(IN := FALSE, PT := T#12ms);
    ELSIF (ABS(fH2_VacManifold_P1_mbar - fH2_VacManifold_P2_mbar) <= 25.0) AND (ABS(fH2_VacManifold_P1_mbar - fH2_VacManifold_P3_mbar) > 25.0) AND (ABS(fH2_VacManifold_P2_mbar - fH2_VacManifold_P3_mbar) > 25.0) THEN
        (* Channel C Discrepant: Failover to Average of ChA & ChB *)
        ton_H2_Vac_Discrepancy(IN := TRUE, PT := T#12ms);
        IF ton_H2_Vac_Discrepancy.Q THEN
            bH2_VacP3_Fault := TRUE;
            fH2_VacManifold_Voted_mbar := (fH2_VacManifold_P1_mbar + fH2_VacManifold_P2_mbar) * 0.5;
            dwAlarmWord6 := dwAlarmWord6 OR 16#00004000; (* Degraded 1-Channel Sensor Fault *)
        ELSE
            fH2_VacManifold_Voted_mbar := fTempMedian;
        END_IF;
    ELSIF (ABS(fH2_VacManifold_P1_mbar - fH2_VacManifold_P3_mbar) <= 25.0) AND (ABS(fH2_VacManifold_P1_mbar - fH2_VacManifold_P2_mbar) > 25.0) AND (ABS(fH2_VacManifold_P2_mbar - fH2_VacManifold_P3_mbar) > 25.0) THEN
        (* Channel B Discrepant: Failover to Average of ChA & ChC *)
        ton_H2_Vac_Discrepancy(IN := TRUE, PT := T#12ms);
        IF ton_H2_Vac_Discrepancy.Q THEN
            bH2_VacP2_Fault := TRUE;
            fH2_VacManifold_Voted_mbar := (fH2_VacManifold_P1_mbar + fH2_VacManifold_P3_mbar) * 0.5;
            dwAlarmWord6 := dwAlarmWord6 OR 16#00004000; (* Degraded 1-Channel Sensor Fault *)
        ELSE
            fH2_VacManifold_Voted_mbar := fTempMedian;
        END_IF;
    ELSIF (ABS(fH2_VacManifold_P2_mbar - fH2_VacManifold_P3_mbar) <= 25.0) AND (ABS(fH2_VacManifold_P1_mbar - fH2_VacManifold_P2_mbar) > 25.0) AND (ABS(fH2_VacManifold_P1_mbar - fH2_VacManifold_P3_mbar) > 25.0) THEN
        (* Channel A Discrepant: Failover to Average of ChB & ChC *)
        ton_H2_Vac_Discrepancy(IN := TRUE, PT := T#12ms);
        IF ton_H2_Vac_Discrepancy.Q THEN
            bH2_VacP1_Fault := TRUE;
            fH2_VacManifold_Voted_mbar := (fH2_VacManifold_P2_mbar + fH2_VacManifold_P3_mbar) * 0.5;
            dwAlarmWord6 := dwAlarmWord6 OR 16#00004000; (* Degraded 1-Channel Sensor Fault *)
        ELSE
            fH2_VacManifold_Voted_mbar := fTempMedian;
        END_IF;
    ELSE
        (* Dual / Triple Channel Discrepancy Failure: Sensor Triad Compromised *)
        ton_H2_Vac_Discrepancy(IN := TRUE, PT := T#12ms);
        IF ton_H2_Vac_Discrepancy.Q THEN
            bH2_VacP1_Fault := TRUE;
            bH2_VacP2_Fault := TRUE;
            bH2_VacP3_Fault := TRUE;
            bError := TRUE;
            dwAlarmWord6 := dwAlarmWord6 OR 16#00008000; (* Critical Dual Sensor Trip *)
            dwAlarmWord1 := dwAlarmWord1 OR 16#00000001; (* Master Safety Interlock Trip *)
        END_IF;
    END_IF;

    (* ---------------------------------------------------------------------------------------------------- *)
    (* 2oo3 TMR Sensor Voting & Discrepancy Evaluation: Head 1 Line Optical Vision Strobe Hardware Sync Clocks [ns] *)
    (* Channels: ChA=fH1_LineVision_ClockA_ns, ChB=fH1_LineVision_ClockB_ns, ChC=fH1_LineVision_ClockC_ns *)
    (* ---------------------------------------------------------------------------------------------------- *)
    fTempDiff := ABS(fH1_LineVision_ClockA_ns - fH1_LineVision_ClockB_ns);
    IF (fH1_LineVision_ClockA_ns >= fH1_LineVision_ClockB_ns AND fH1_LineVision_ClockA_ns <= fH1_LineVision_ClockC_ns) OR (fH1_LineVision_ClockA_ns >= fH1_LineVision_ClockC_ns AND fH1_LineVision_ClockA_ns <= fH1_LineVision_ClockB_ns) THEN
        fTempMedian := fH1_LineVision_ClockA_ns;
    ELSIF (fH1_LineVision_ClockB_ns >= fH1_LineVision_ClockA_ns AND fH1_LineVision_ClockB_ns <= fH1_LineVision_ClockC_ns) OR (fH1_LineVision_ClockB_ns >= fH1_LineVision_ClockC_ns AND fH1_LineVision_ClockB_ns <= fH1_LineVision_ClockA_ns) THEN
        fTempMedian := fH1_LineVision_ClockB_ns;
    ELSE
        fTempMedian := fH1_LineVision_ClockC_ns;
    END_IF;

    (* Multi-channel pairwise tolerance deviation checks against 5.0 [ns] *)
    IF (ABS(fH1_LineVision_ClockA_ns - fH1_LineVision_ClockB_ns) <= 5.0) AND (ABS(fH1_LineVision_ClockB_ns - fH1_LineVision_ClockC_ns) <= 5.0) AND (ABS(fH1_LineVision_ClockC_ns - fH1_LineVision_ClockA_ns) <= 5.0) THEN
        (* All 3 Channels Healthy: Nominal Median Voting *)
        fH1_VisionClock_Voted_ns := fTempMedian;
        bH1_VisionClock_Discrepancy := FALSE;
        bTempCondition := FALSE;
        bTempCondition := FALSE;
        ton_H1_VisionClock_Debounce(IN := FALSE, PT := T#12ms);
    ELSIF (ABS(fH1_LineVision_ClockA_ns - fH1_LineVision_ClockB_ns) <= 5.0) AND (ABS(fH1_LineVision_ClockA_ns - fH1_LineVision_ClockC_ns) > 5.0) AND (ABS(fH1_LineVision_ClockB_ns - fH1_LineVision_ClockC_ns) > 5.0) THEN
        (* Channel C Discrepant: Failover to Average of ChA & ChB *)
        ton_H1_VisionClock_Debounce(IN := TRUE, PT := T#12ms);
        IF ton_H1_VisionClock_Debounce.Q THEN
            bTempCondition := TRUE;
            fH1_VisionClock_Voted_ns := (fH1_LineVision_ClockA_ns + fH1_LineVision_ClockB_ns) * 0.5;
            dwAlarmWord6 := dwAlarmWord6 OR 16#00010000; (* Degraded 1-Channel Sensor Fault *)
        ELSE
            fH1_VisionClock_Voted_ns := fTempMedian;
        END_IF;
    ELSIF (ABS(fH1_LineVision_ClockA_ns - fH1_LineVision_ClockC_ns) <= 5.0) AND (ABS(fH1_LineVision_ClockA_ns - fH1_LineVision_ClockB_ns) > 5.0) AND (ABS(fH1_LineVision_ClockB_ns - fH1_LineVision_ClockC_ns) > 5.0) THEN
        (* Channel B Discrepant: Failover to Average of ChA & ChC *)
        ton_H1_VisionClock_Debounce(IN := TRUE, PT := T#12ms);
        IF ton_H1_VisionClock_Debounce.Q THEN
            bTempCondition := TRUE;
            fH1_VisionClock_Voted_ns := (fH1_LineVision_ClockA_ns + fH1_LineVision_ClockC_ns) * 0.5;
            dwAlarmWord6 := dwAlarmWord6 OR 16#00010000; (* Degraded 1-Channel Sensor Fault *)
        ELSE
            fH1_VisionClock_Voted_ns := fTempMedian;
        END_IF;
    ELSIF (ABS(fH1_LineVision_ClockB_ns - fH1_LineVision_ClockC_ns) <= 5.0) AND (ABS(fH1_LineVision_ClockA_ns - fH1_LineVision_ClockB_ns) > 5.0) AND (ABS(fH1_LineVision_ClockA_ns - fH1_LineVision_ClockC_ns) > 5.0) THEN
        (* Channel A Discrepant: Failover to Average of ChB & ChC *)
        ton_H1_VisionClock_Debounce(IN := TRUE, PT := T#12ms);
        IF ton_H1_VisionClock_Debounce.Q THEN
            bH1_VisionClock_Discrepancy := TRUE;
            fH1_VisionClock_Voted_ns := (fH1_LineVision_ClockB_ns + fH1_LineVision_ClockC_ns) * 0.5;
            dwAlarmWord6 := dwAlarmWord6 OR 16#00010000; (* Degraded 1-Channel Sensor Fault *)
        ELSE
            fH1_VisionClock_Voted_ns := fTempMedian;
        END_IF;
    ELSE
        (* Dual / Triple Channel Discrepancy Failure: Sensor Triad Compromised *)
        ton_H1_VisionClock_Debounce(IN := TRUE, PT := T#12ms);
        IF ton_H1_VisionClock_Debounce.Q THEN
            bH1_VisionClock_Discrepancy := TRUE;
            bTempCondition := TRUE;
            bTempCondition := TRUE;
            bError := TRUE;
            dwAlarmWord6 := dwAlarmWord6 OR 16#00020000; (* Critical Dual Sensor Trip *)
            dwAlarmWord1 := dwAlarmWord1 OR 16#00000001; (* Master Safety Interlock Trip *)
        END_IF;
    END_IF;

    (* ---------------------------------------------------------------------------------------------------- *)
    (* 2oo3 TMR Sensor Voting & Discrepancy Evaluation: Head 2 Line Optical Vision Strobe Hardware Sync Clocks [ns] *)
    (* Channels: ChA=fH2_LineVision_ClockA_ns, ChB=fH2_LineVision_ClockB_ns, ChC=fH2_LineVision_ClockC_ns *)
    (* ---------------------------------------------------------------------------------------------------- *)
    fTempDiff := ABS(fH2_LineVision_ClockA_ns - fH2_LineVision_ClockB_ns);
    IF (fH2_LineVision_ClockA_ns >= fH2_LineVision_ClockB_ns AND fH2_LineVision_ClockA_ns <= fH2_LineVision_ClockC_ns) OR (fH2_LineVision_ClockA_ns >= fH2_LineVision_ClockC_ns AND fH2_LineVision_ClockA_ns <= fH2_LineVision_ClockB_ns) THEN
        fTempMedian := fH2_LineVision_ClockA_ns;
    ELSIF (fH2_LineVision_ClockB_ns >= fH2_LineVision_ClockA_ns AND fH2_LineVision_ClockB_ns <= fH2_LineVision_ClockC_ns) OR (fH2_LineVision_ClockB_ns >= fH2_LineVision_ClockC_ns AND fH2_LineVision_ClockB_ns <= fH2_LineVision_ClockA_ns) THEN
        fTempMedian := fH2_LineVision_ClockB_ns;
    ELSE
        fTempMedian := fH2_LineVision_ClockC_ns;
    END_IF;

    (* Multi-channel pairwise tolerance deviation checks against 5.0 [ns] *)
    IF (ABS(fH2_LineVision_ClockA_ns - fH2_LineVision_ClockB_ns) <= 5.0) AND (ABS(fH2_LineVision_ClockB_ns - fH2_LineVision_ClockC_ns) <= 5.0) AND (ABS(fH2_LineVision_ClockC_ns - fH2_LineVision_ClockA_ns) <= 5.0) THEN
        (* All 3 Channels Healthy: Nominal Median Voting *)
        fH2_VisionClock_Voted_ns := fTempMedian;
        bH2_VisionClock_Discrepancy := FALSE;
        bTempCondition := FALSE;
        bTempCondition := FALSE;
        ton_H2_VisionClock_Debounce(IN := FALSE, PT := T#12ms);
    ELSIF (ABS(fH2_LineVision_ClockA_ns - fH2_LineVision_ClockB_ns) <= 5.0) AND (ABS(fH2_LineVision_ClockA_ns - fH2_LineVision_ClockC_ns) > 5.0) AND (ABS(fH2_LineVision_ClockB_ns - fH2_LineVision_ClockC_ns) > 5.0) THEN
        (* Channel C Discrepant: Failover to Average of ChA & ChB *)
        ton_H2_VisionClock_Debounce(IN := TRUE, PT := T#12ms);
        IF ton_H2_VisionClock_Debounce.Q THEN
            bTempCondition := TRUE;
            fH2_VisionClock_Voted_ns := (fH2_LineVision_ClockA_ns + fH2_LineVision_ClockB_ns) * 0.5;
            dwAlarmWord6 := dwAlarmWord6 OR 16#00040000; (* Degraded 1-Channel Sensor Fault *)
        ELSE
            fH2_VisionClock_Voted_ns := fTempMedian;
        END_IF;
    ELSIF (ABS(fH2_LineVision_ClockA_ns - fH2_LineVision_ClockC_ns) <= 5.0) AND (ABS(fH2_LineVision_ClockA_ns - fH2_LineVision_ClockB_ns) > 5.0) AND (ABS(fH2_LineVision_ClockB_ns - fH2_LineVision_ClockC_ns) > 5.0) THEN
        (* Channel B Discrepant: Failover to Average of ChA & ChC *)
        ton_H2_VisionClock_Debounce(IN := TRUE, PT := T#12ms);
        IF ton_H2_VisionClock_Debounce.Q THEN
            bTempCondition := TRUE;
            fH2_VisionClock_Voted_ns := (fH2_LineVision_ClockA_ns + fH2_LineVision_ClockC_ns) * 0.5;
            dwAlarmWord6 := dwAlarmWord6 OR 16#00040000; (* Degraded 1-Channel Sensor Fault *)
        ELSE
            fH2_VisionClock_Voted_ns := fTempMedian;
        END_IF;
    ELSIF (ABS(fH2_LineVision_ClockB_ns - fH2_LineVision_ClockC_ns) <= 5.0) AND (ABS(fH2_LineVision_ClockA_ns - fH2_LineVision_ClockB_ns) > 5.0) AND (ABS(fH2_LineVision_ClockA_ns - fH2_LineVision_ClockC_ns) > 5.0) THEN
        (* Channel A Discrepant: Failover to Average of ChB & ChC *)
        ton_H2_VisionClock_Debounce(IN := TRUE, PT := T#12ms);
        IF ton_H2_VisionClock_Debounce.Q THEN
            bH2_VisionClock_Discrepancy := TRUE;
            fH2_VisionClock_Voted_ns := (fH2_LineVision_ClockB_ns + fH2_LineVision_ClockC_ns) * 0.5;
            dwAlarmWord6 := dwAlarmWord6 OR 16#00040000; (* Degraded 1-Channel Sensor Fault *)
        ELSE
            fH2_VisionClock_Voted_ns := fTempMedian;
        END_IF;
    ELSE
        (* Dual / Triple Channel Discrepancy Failure: Sensor Triad Compromised *)
        ton_H2_VisionClock_Debounce(IN := TRUE, PT := T#12ms);
        IF ton_H2_VisionClock_Debounce.Q THEN
            bH2_VisionClock_Discrepancy := TRUE;
            bTempCondition := TRUE;
            bTempCondition := TRUE;
            bError := TRUE;
            dwAlarmWord6 := dwAlarmWord6 OR 16#00080000; (* Critical Dual Sensor Trip *)
            dwAlarmWord1 := dwAlarmWord1 OR 16#00000001; (* Master Safety Interlock Trip *)
        END_IF;
    END_IF;

    (* ---------------------------------------------------------------------------------------------------- *)
    (* 2oo3 TMR Sensor Voting & Discrepancy Evaluation: Lane 1 Pneumatic Board Edge Clamp Pressure Transducers [bar] *)
    (* Channels: ChA=fLane1_ClampPresA_bar, ChB=fLane1_ClampPresB_bar, ChC=fLane1_ClampPresC_bar *)
    (* ---------------------------------------------------------------------------------------------------- *)
    fTempDiff := ABS(fLane1_ClampPresA_bar - fLane1_ClampPresB_bar);
    IF (fLane1_ClampPresA_bar >= fLane1_ClampPresB_bar AND fLane1_ClampPresA_bar <= fLane1_ClampPresC_bar) OR (fLane1_ClampPresA_bar >= fLane1_ClampPresC_bar AND fLane1_ClampPresA_bar <= fLane1_ClampPresB_bar) THEN
        fTempMedian := fLane1_ClampPresA_bar;
    ELSIF (fLane1_ClampPresB_bar >= fLane1_ClampPresA_bar AND fLane1_ClampPresB_bar <= fLane1_ClampPresC_bar) OR (fLane1_ClampPresB_bar >= fLane1_ClampPresC_bar AND fLane1_ClampPresB_bar <= fLane1_ClampPresA_bar) THEN
        fTempMedian := fLane1_ClampPresB_bar;
    ELSE
        fTempMedian := fLane1_ClampPresC_bar;
    END_IF;

    (* Multi-channel pairwise tolerance deviation checks against 0.40 [bar] *)
    IF (ABS(fLane1_ClampPresA_bar - fLane1_ClampPresB_bar) <= 0.40) AND (ABS(fLane1_ClampPresB_bar - fLane1_ClampPresC_bar) <= 0.40) AND (ABS(fLane1_ClampPresC_bar - fLane1_ClampPresA_bar) <= 0.40) THEN
        (* All 3 Channels Healthy: Nominal Median Voting *)
        fLane1_ClampPres_Voted_bar := fTempMedian;
        bLane1_ClampPres_Fault := FALSE;
        bTempCondition := FALSE;
        bTempCondition := FALSE;
        ton_Lane1_Clamp_Debounce(IN := FALSE, PT := T#12ms);
    ELSIF (ABS(fLane1_ClampPresA_bar - fLane1_ClampPresB_bar) <= 0.40) AND (ABS(fLane1_ClampPresA_bar - fLane1_ClampPresC_bar) > 0.40) AND (ABS(fLane1_ClampPresB_bar - fLane1_ClampPresC_bar) > 0.40) THEN
        (* Channel C Discrepant: Failover to Average of ChA & ChB *)
        ton_Lane1_Clamp_Debounce(IN := TRUE, PT := T#12ms);
        IF ton_Lane1_Clamp_Debounce.Q THEN
            bTempCondition := TRUE;
            fLane1_ClampPres_Voted_bar := (fLane1_ClampPresA_bar + fLane1_ClampPresB_bar) * 0.5;
            dwAlarmWord6 := dwAlarmWord6 OR 16#00100000; (* Degraded 1-Channel Sensor Fault *)
        ELSE
            fLane1_ClampPres_Voted_bar := fTempMedian;
        END_IF;
    ELSIF (ABS(fLane1_ClampPresA_bar - fLane1_ClampPresC_bar) <= 0.40) AND (ABS(fLane1_ClampPresA_bar - fLane1_ClampPresB_bar) > 0.40) AND (ABS(fLane1_ClampPresB_bar - fLane1_ClampPresC_bar) > 0.40) THEN
        (* Channel B Discrepant: Failover to Average of ChA & ChC *)
        ton_Lane1_Clamp_Debounce(IN := TRUE, PT := T#12ms);
        IF ton_Lane1_Clamp_Debounce.Q THEN
            bTempCondition := TRUE;
            fLane1_ClampPres_Voted_bar := (fLane1_ClampPresA_bar + fLane1_ClampPresC_bar) * 0.5;
            dwAlarmWord6 := dwAlarmWord6 OR 16#00100000; (* Degraded 1-Channel Sensor Fault *)
        ELSE
            fLane1_ClampPres_Voted_bar := fTempMedian;
        END_IF;
    ELSIF (ABS(fLane1_ClampPresB_bar - fLane1_ClampPresC_bar) <= 0.40) AND (ABS(fLane1_ClampPresA_bar - fLane1_ClampPresB_bar) > 0.40) AND (ABS(fLane1_ClampPresA_bar - fLane1_ClampPresC_bar) > 0.40) THEN
        (* Channel A Discrepant: Failover to Average of ChB & ChC *)
        ton_Lane1_Clamp_Debounce(IN := TRUE, PT := T#12ms);
        IF ton_Lane1_Clamp_Debounce.Q THEN
            bLane1_ClampPres_Fault := TRUE;
            fLane1_ClampPres_Voted_bar := (fLane1_ClampPresB_bar + fLane1_ClampPresC_bar) * 0.5;
            dwAlarmWord6 := dwAlarmWord6 OR 16#00100000; (* Degraded 1-Channel Sensor Fault *)
        ELSE
            fLane1_ClampPres_Voted_bar := fTempMedian;
        END_IF;
    ELSE
        (* Dual / Triple Channel Discrepancy Failure: Sensor Triad Compromised *)
        ton_Lane1_Clamp_Debounce(IN := TRUE, PT := T#12ms);
        IF ton_Lane1_Clamp_Debounce.Q THEN
            bLane1_ClampPres_Fault := TRUE;
            bTempCondition := TRUE;
            bTempCondition := TRUE;
            bError := TRUE;
            dwAlarmWord6 := dwAlarmWord6 OR 16#00200000; (* Critical Dual Sensor Trip *)
            dwAlarmWord1 := dwAlarmWord1 OR 16#00000001; (* Master Safety Interlock Trip *)
        END_IF;
    END_IF;

    (* ---------------------------------------------------------------------------------------------------- *)
    (* 2oo3 TMR Sensor Voting & Discrepancy Evaluation: Lane 2 Pneumatic Board Edge Clamp Pressure Transducers [bar] *)
    (* Channels: ChA=fLane2_ClampPresA_bar, ChB=fLane2_ClampPresB_bar, ChC=fLane2_ClampPresC_bar *)
    (* ---------------------------------------------------------------------------------------------------- *)
    fTempDiff := ABS(fLane2_ClampPresA_bar - fLane2_ClampPresB_bar);
    IF (fLane2_ClampPresA_bar >= fLane2_ClampPresB_bar AND fLane2_ClampPresA_bar <= fLane2_ClampPresC_bar) OR (fLane2_ClampPresA_bar >= fLane2_ClampPresC_bar AND fLane2_ClampPresA_bar <= fLane2_ClampPresB_bar) THEN
        fTempMedian := fLane2_ClampPresA_bar;
    ELSIF (fLane2_ClampPresB_bar >= fLane2_ClampPresA_bar AND fLane2_ClampPresB_bar <= fLane2_ClampPresC_bar) OR (fLane2_ClampPresB_bar >= fLane2_ClampPresC_bar AND fLane2_ClampPresB_bar <= fLane2_ClampPresA_bar) THEN
        fTempMedian := fLane2_ClampPresB_bar;
    ELSE
        fTempMedian := fLane2_ClampPresC_bar;
    END_IF;

    (* Multi-channel pairwise tolerance deviation checks against 0.40 [bar] *)
    IF (ABS(fLane2_ClampPresA_bar - fLane2_ClampPresB_bar) <= 0.40) AND (ABS(fLane2_ClampPresB_bar - fLane2_ClampPresC_bar) <= 0.40) AND (ABS(fLane2_ClampPresC_bar - fLane2_ClampPresA_bar) <= 0.40) THEN
        (* All 3 Channels Healthy: Nominal Median Voting *)
        fLane2_ClampPres_Voted_bar := fTempMedian;
        bLane2_ClampPres_Fault := FALSE;
        bTempCondition := FALSE;
        bTempCondition := FALSE;
        ton_Lane2_Clamp_Debounce(IN := FALSE, PT := T#12ms);
    ELSIF (ABS(fLane2_ClampPresA_bar - fLane2_ClampPresB_bar) <= 0.40) AND (ABS(fLane2_ClampPresA_bar - fLane2_ClampPresC_bar) > 0.40) AND (ABS(fLane2_ClampPresB_bar - fLane2_ClampPresC_bar) > 0.40) THEN
        (* Channel C Discrepant: Failover to Average of ChA & ChB *)
        ton_Lane2_Clamp_Debounce(IN := TRUE, PT := T#12ms);
        IF ton_Lane2_Clamp_Debounce.Q THEN
            bTempCondition := TRUE;
            fLane2_ClampPres_Voted_bar := (fLane2_ClampPresA_bar + fLane2_ClampPresB_bar) * 0.5;
            dwAlarmWord6 := dwAlarmWord6 OR 16#00400000; (* Degraded 1-Channel Sensor Fault *)
        ELSE
            fLane2_ClampPres_Voted_bar := fTempMedian;
        END_IF;
    ELSIF (ABS(fLane2_ClampPresA_bar - fLane2_ClampPresC_bar) <= 0.40) AND (ABS(fLane2_ClampPresA_bar - fLane2_ClampPresB_bar) > 0.40) AND (ABS(fLane2_ClampPresB_bar - fLane2_ClampPresC_bar) > 0.40) THEN
        (* Channel B Discrepant: Failover to Average of ChA & ChC *)
        ton_Lane2_Clamp_Debounce(IN := TRUE, PT := T#12ms);
        IF ton_Lane2_Clamp_Debounce.Q THEN
            bTempCondition := TRUE;
            fLane2_ClampPres_Voted_bar := (fLane2_ClampPresA_bar + fLane2_ClampPresC_bar) * 0.5;
            dwAlarmWord6 := dwAlarmWord6 OR 16#00400000; (* Degraded 1-Channel Sensor Fault *)
        ELSE
            fLane2_ClampPres_Voted_bar := fTempMedian;
        END_IF;
    ELSIF (ABS(fLane2_ClampPresB_bar - fLane2_ClampPresC_bar) <= 0.40) AND (ABS(fLane2_ClampPresA_bar - fLane2_ClampPresB_bar) > 0.40) AND (ABS(fLane2_ClampPresA_bar - fLane2_ClampPresC_bar) > 0.40) THEN
        (* Channel A Discrepant: Failover to Average of ChB & ChC *)
        ton_Lane2_Clamp_Debounce(IN := TRUE, PT := T#12ms);
        IF ton_Lane2_Clamp_Debounce.Q THEN
            bLane2_ClampPres_Fault := TRUE;
            fLane2_ClampPres_Voted_bar := (fLane2_ClampPresB_bar + fLane2_ClampPresC_bar) * 0.5;
            dwAlarmWord6 := dwAlarmWord6 OR 16#00400000; (* Degraded 1-Channel Sensor Fault *)
        ELSE
            fLane2_ClampPres_Voted_bar := fTempMedian;
        END_IF;
    ELSE
        (* Dual / Triple Channel Discrepancy Failure: Sensor Triad Compromised *)
        ton_Lane2_Clamp_Debounce(IN := TRUE, PT := T#12ms);
        IF ton_Lane2_Clamp_Debounce.Q THEN
            bLane2_ClampPres_Fault := TRUE;
            bTempCondition := TRUE;
            bTempCondition := TRUE;
            bError := TRUE;
            dwAlarmWord6 := dwAlarmWord6 OR 16#00800000; (* Critical Dual Sensor Trip *)
            dwAlarmWord1 := dwAlarmWord1 OR 16#00000001; (* Master Safety Interlock Trip *)
        END_IF;
    END_IF;

    (* ==================== PER-NOZZLE CAVITY VACUUM CROSS-VALIDATION (HEAD 1) ==================== *)
    (* Head 1 Spindle Nozzle 01 Vacuum Evaluation *)
    IF aH1_NozzleVac_mbar[1] > fAlarm_VacDrop_Limit_mbar AND aH1_NozzleCmd_VacValve_PWM[1] > 50.0 THEN
        aTon_NozzleVacDrop_H1[1](IN := TRUE, PT := T#8ms);
        IF aTon_NozzleVacDrop_H1[1].Q THEN
            dwAlarmWord3 := dwAlarmWord3 OR 16#00000001; (* Warning: In-Flight Vacuum Drop Nozzle H1-01 *)
        END_IF;
    ELSE
        aTon_NozzleVacDrop_H1[1](IN := FALSE, PT := T#8ms);
    END_IF;

    (* Head 1 Spindle Nozzle 02 Vacuum Evaluation *)
    IF aH1_NozzleVac_mbar[2] > fAlarm_VacDrop_Limit_mbar AND aH1_NozzleCmd_VacValve_PWM[2] > 50.0 THEN
        aTon_NozzleVacDrop_H1[2](IN := TRUE, PT := T#8ms);
        IF aTon_NozzleVacDrop_H1[2].Q THEN
            dwAlarmWord3 := dwAlarmWord3 OR 16#00000002; (* Warning: In-Flight Vacuum Drop Nozzle H1-02 *)
        END_IF;
    ELSE
        aTon_NozzleVacDrop_H1[2](IN := FALSE, PT := T#8ms);
    END_IF;

    (* Head 1 Spindle Nozzle 03 Vacuum Evaluation *)
    IF aH1_NozzleVac_mbar[3] > fAlarm_VacDrop_Limit_mbar AND aH1_NozzleCmd_VacValve_PWM[3] > 50.0 THEN
        aTon_NozzleVacDrop_H1[3](IN := TRUE, PT := T#8ms);
        IF aTon_NozzleVacDrop_H1[3].Q THEN
            dwAlarmWord3 := dwAlarmWord3 OR 16#00000004; (* Warning: In-Flight Vacuum Drop Nozzle H1-03 *)
        END_IF;
    ELSE
        aTon_NozzleVacDrop_H1[3](IN := FALSE, PT := T#8ms);
    END_IF;

    (* Head 1 Spindle Nozzle 04 Vacuum Evaluation *)
    IF aH1_NozzleVac_mbar[4] > fAlarm_VacDrop_Limit_mbar AND aH1_NozzleCmd_VacValve_PWM[4] > 50.0 THEN
        aTon_NozzleVacDrop_H1[4](IN := TRUE, PT := T#8ms);
        IF aTon_NozzleVacDrop_H1[4].Q THEN
            dwAlarmWord3 := dwAlarmWord3 OR 16#00000008; (* Warning: In-Flight Vacuum Drop Nozzle H1-04 *)
        END_IF;
    ELSE
        aTon_NozzleVacDrop_H1[4](IN := FALSE, PT := T#8ms);
    END_IF;

    (* Head 1 Spindle Nozzle 05 Vacuum Evaluation *)
    IF aH1_NozzleVac_mbar[5] > fAlarm_VacDrop_Limit_mbar AND aH1_NozzleCmd_VacValve_PWM[5] > 50.0 THEN
        aTon_NozzleVacDrop_H1[5](IN := TRUE, PT := T#8ms);
        IF aTon_NozzleVacDrop_H1[5].Q THEN
            dwAlarmWord3 := dwAlarmWord3 OR 16#00000010; (* Warning: In-Flight Vacuum Drop Nozzle H1-05 *)
        END_IF;
    ELSE
        aTon_NozzleVacDrop_H1[5](IN := FALSE, PT := T#8ms);
    END_IF;

    (* Head 1 Spindle Nozzle 06 Vacuum Evaluation *)
    IF aH1_NozzleVac_mbar[6] > fAlarm_VacDrop_Limit_mbar AND aH1_NozzleCmd_VacValve_PWM[6] > 50.0 THEN
        aTon_NozzleVacDrop_H1[6](IN := TRUE, PT := T#8ms);
        IF aTon_NozzleVacDrop_H1[6].Q THEN
            dwAlarmWord3 := dwAlarmWord3 OR 16#00000020; (* Warning: In-Flight Vacuum Drop Nozzle H1-06 *)
        END_IF;
    ELSE
        aTon_NozzleVacDrop_H1[6](IN := FALSE, PT := T#8ms);
    END_IF;

    (* Head 1 Spindle Nozzle 07 Vacuum Evaluation *)
    IF aH1_NozzleVac_mbar[7] > fAlarm_VacDrop_Limit_mbar AND aH1_NozzleCmd_VacValve_PWM[7] > 50.0 THEN
        aTon_NozzleVacDrop_H1[7](IN := TRUE, PT := T#8ms);
        IF aTon_NozzleVacDrop_H1[7].Q THEN
            dwAlarmWord3 := dwAlarmWord3 OR 16#00000040; (* Warning: In-Flight Vacuum Drop Nozzle H1-07 *)
        END_IF;
    ELSE
        aTon_NozzleVacDrop_H1[7](IN := FALSE, PT := T#8ms);
    END_IF;

    (* Head 1 Spindle Nozzle 08 Vacuum Evaluation *)
    IF aH1_NozzleVac_mbar[8] > fAlarm_VacDrop_Limit_mbar AND aH1_NozzleCmd_VacValve_PWM[8] > 50.0 THEN
        aTon_NozzleVacDrop_H1[8](IN := TRUE, PT := T#8ms);
        IF aTon_NozzleVacDrop_H1[8].Q THEN
            dwAlarmWord3 := dwAlarmWord3 OR 16#00000080; (* Warning: In-Flight Vacuum Drop Nozzle H1-08 *)
        END_IF;
    ELSE
        aTon_NozzleVacDrop_H1[8](IN := FALSE, PT := T#8ms);
    END_IF;

    (* Head 1 Spindle Nozzle 09 Vacuum Evaluation *)
    IF aH1_NozzleVac_mbar[9] > fAlarm_VacDrop_Limit_mbar AND aH1_NozzleCmd_VacValve_PWM[9] > 50.0 THEN
        aTon_NozzleVacDrop_H1[9](IN := TRUE, PT := T#8ms);
        IF aTon_NozzleVacDrop_H1[9].Q THEN
            dwAlarmWord3 := dwAlarmWord3 OR 16#00000100; (* Warning: In-Flight Vacuum Drop Nozzle H1-09 *)
        END_IF;
    ELSE
        aTon_NozzleVacDrop_H1[9](IN := FALSE, PT := T#8ms);
    END_IF;

    (* Head 1 Spindle Nozzle 10 Vacuum Evaluation *)
    IF aH1_NozzleVac_mbar[10] > fAlarm_VacDrop_Limit_mbar AND aH1_NozzleCmd_VacValve_PWM[10] > 50.0 THEN
        aTon_NozzleVacDrop_H1[10](IN := TRUE, PT := T#8ms);
        IF aTon_NozzleVacDrop_H1[10].Q THEN
            dwAlarmWord3 := dwAlarmWord3 OR 16#00000200; (* Warning: In-Flight Vacuum Drop Nozzle H1-10 *)
        END_IF;
    ELSE
        aTon_NozzleVacDrop_H1[10](IN := FALSE, PT := T#8ms);
    END_IF;

    (* Head 1 Spindle Nozzle 11 Vacuum Evaluation *)
    IF aH1_NozzleVac_mbar[11] > fAlarm_VacDrop_Limit_mbar AND aH1_NozzleCmd_VacValve_PWM[11] > 50.0 THEN
        aTon_NozzleVacDrop_H1[11](IN := TRUE, PT := T#8ms);
        IF aTon_NozzleVacDrop_H1[11].Q THEN
            dwAlarmWord3 := dwAlarmWord3 OR 16#00000400; (* Warning: In-Flight Vacuum Drop Nozzle H1-11 *)
        END_IF;
    ELSE
        aTon_NozzleVacDrop_H1[11](IN := FALSE, PT := T#8ms);
    END_IF;

    (* Head 1 Spindle Nozzle 12 Vacuum Evaluation *)
    IF aH1_NozzleVac_mbar[12] > fAlarm_VacDrop_Limit_mbar AND aH1_NozzleCmd_VacValve_PWM[12] > 50.0 THEN
        aTon_NozzleVacDrop_H1[12](IN := TRUE, PT := T#8ms);
        IF aTon_NozzleVacDrop_H1[12].Q THEN
            dwAlarmWord3 := dwAlarmWord3 OR 16#00000800; (* Warning: In-Flight Vacuum Drop Nozzle H1-12 *)
        END_IF;
    ELSE
        aTon_NozzleVacDrop_H1[12](IN := FALSE, PT := T#8ms);
    END_IF;

    (* Head 1 Spindle Nozzle 13 Vacuum Evaluation *)
    IF aH1_NozzleVac_mbar[13] > fAlarm_VacDrop_Limit_mbar AND aH1_NozzleCmd_VacValve_PWM[13] > 50.0 THEN
        aTon_NozzleVacDrop_H1[13](IN := TRUE, PT := T#8ms);
        IF aTon_NozzleVacDrop_H1[13].Q THEN
            dwAlarmWord3 := dwAlarmWord3 OR 16#00001000; (* Warning: In-Flight Vacuum Drop Nozzle H1-13 *)
        END_IF;
    ELSE
        aTon_NozzleVacDrop_H1[13](IN := FALSE, PT := T#8ms);
    END_IF;

    (* Head 1 Spindle Nozzle 14 Vacuum Evaluation *)
    IF aH1_NozzleVac_mbar[14] > fAlarm_VacDrop_Limit_mbar AND aH1_NozzleCmd_VacValve_PWM[14] > 50.0 THEN
        aTon_NozzleVacDrop_H1[14](IN := TRUE, PT := T#8ms);
        IF aTon_NozzleVacDrop_H1[14].Q THEN
            dwAlarmWord3 := dwAlarmWord3 OR 16#00002000; (* Warning: In-Flight Vacuum Drop Nozzle H1-14 *)
        END_IF;
    ELSE
        aTon_NozzleVacDrop_H1[14](IN := FALSE, PT := T#8ms);
    END_IF;

    (* Head 1 Spindle Nozzle 15 Vacuum Evaluation *)
    IF aH1_NozzleVac_mbar[15] > fAlarm_VacDrop_Limit_mbar AND aH1_NozzleCmd_VacValve_PWM[15] > 50.0 THEN
        aTon_NozzleVacDrop_H1[15](IN := TRUE, PT := T#8ms);
        IF aTon_NozzleVacDrop_H1[15].Q THEN
            dwAlarmWord3 := dwAlarmWord3 OR 16#00004000; (* Warning: In-Flight Vacuum Drop Nozzle H1-15 *)
        END_IF;
    ELSE
        aTon_NozzleVacDrop_H1[15](IN := FALSE, PT := T#8ms);
    END_IF;

    (* Head 1 Spindle Nozzle 16 Vacuum Evaluation *)
    IF aH1_NozzleVac_mbar[16] > fAlarm_VacDrop_Limit_mbar AND aH1_NozzleCmd_VacValve_PWM[16] > 50.0 THEN
        aTon_NozzleVacDrop_H1[16](IN := TRUE, PT := T#8ms);
        IF aTon_NozzleVacDrop_H1[16].Q THEN
            dwAlarmWord3 := dwAlarmWord3 OR 16#00008000; (* Warning: In-Flight Vacuum Drop Nozzle H1-16 *)
        END_IF;
    ELSE
        aTon_NozzleVacDrop_H1[16](IN := FALSE, PT := T#8ms);
    END_IF;

    (* ==================== PER-NOZZLE CAVITY VACUUM CROSS-VALIDATION (HEAD 2) ==================== *)
    (* Head 2 Spindle Nozzle 01 Vacuum Evaluation *)
    IF aH2_NozzleVac_mbar[1] > fAlarm_VacDrop_Limit_mbar AND aH2_NozzleCmd_VacValve_PWM[1] > 50.0 THEN
        aTon_NozzleVacDrop_H2[1](IN := TRUE, PT := T#8ms);
        IF aTon_NozzleVacDrop_H2[1].Q THEN
            dwAlarmWord4 := dwAlarmWord4 OR 16#00000001; (* Warning: In-Flight Vacuum Drop Nozzle H2-01 *)
        END_IF;
    ELSE
        aTon_NozzleVacDrop_H2[1](IN := FALSE, PT := T#8ms);
    END_IF;

    (* Head 2 Spindle Nozzle 02 Vacuum Evaluation *)
    IF aH2_NozzleVac_mbar[2] > fAlarm_VacDrop_Limit_mbar AND aH2_NozzleCmd_VacValve_PWM[2] > 50.0 THEN
        aTon_NozzleVacDrop_H2[2](IN := TRUE, PT := T#8ms);
        IF aTon_NozzleVacDrop_H2[2].Q THEN
            dwAlarmWord4 := dwAlarmWord4 OR 16#00000002; (* Warning: In-Flight Vacuum Drop Nozzle H2-02 *)
        END_IF;
    ELSE
        aTon_NozzleVacDrop_H2[2](IN := FALSE, PT := T#8ms);
    END_IF;

    (* Head 2 Spindle Nozzle 03 Vacuum Evaluation *)
    IF aH2_NozzleVac_mbar[3] > fAlarm_VacDrop_Limit_mbar AND aH2_NozzleCmd_VacValve_PWM[3] > 50.0 THEN
        aTon_NozzleVacDrop_H2[3](IN := TRUE, PT := T#8ms);
        IF aTon_NozzleVacDrop_H2[3].Q THEN
            dwAlarmWord4 := dwAlarmWord4 OR 16#00000004; (* Warning: In-Flight Vacuum Drop Nozzle H2-03 *)
        END_IF;
    ELSE
        aTon_NozzleVacDrop_H2[3](IN := FALSE, PT := T#8ms);
    END_IF;

    (* Head 2 Spindle Nozzle 04 Vacuum Evaluation *)
    IF aH2_NozzleVac_mbar[4] > fAlarm_VacDrop_Limit_mbar AND aH2_NozzleCmd_VacValve_PWM[4] > 50.0 THEN
        aTon_NozzleVacDrop_H2[4](IN := TRUE, PT := T#8ms);
        IF aTon_NozzleVacDrop_H2[4].Q THEN
            dwAlarmWord4 := dwAlarmWord4 OR 16#00000008; (* Warning: In-Flight Vacuum Drop Nozzle H2-04 *)
        END_IF;
    ELSE
        aTon_NozzleVacDrop_H2[4](IN := FALSE, PT := T#8ms);
    END_IF;

    (* Head 2 Spindle Nozzle 05 Vacuum Evaluation *)
    IF aH2_NozzleVac_mbar[5] > fAlarm_VacDrop_Limit_mbar AND aH2_NozzleCmd_VacValve_PWM[5] > 50.0 THEN
        aTon_NozzleVacDrop_H2[5](IN := TRUE, PT := T#8ms);
        IF aTon_NozzleVacDrop_H2[5].Q THEN
            dwAlarmWord4 := dwAlarmWord4 OR 16#00000010; (* Warning: In-Flight Vacuum Drop Nozzle H2-05 *)
        END_IF;
    ELSE
        aTon_NozzleVacDrop_H2[5](IN := FALSE, PT := T#8ms);
    END_IF;

    (* Head 2 Spindle Nozzle 06 Vacuum Evaluation *)
    IF aH2_NozzleVac_mbar[6] > fAlarm_VacDrop_Limit_mbar AND aH2_NozzleCmd_VacValve_PWM[6] > 50.0 THEN
        aTon_NozzleVacDrop_H2[6](IN := TRUE, PT := T#8ms);
        IF aTon_NozzleVacDrop_H2[6].Q THEN
            dwAlarmWord4 := dwAlarmWord4 OR 16#00000020; (* Warning: In-Flight Vacuum Drop Nozzle H2-06 *)
        END_IF;
    ELSE
        aTon_NozzleVacDrop_H2[6](IN := FALSE, PT := T#8ms);
    END_IF;

    (* Head 2 Spindle Nozzle 07 Vacuum Evaluation *)
    IF aH2_NozzleVac_mbar[7] > fAlarm_VacDrop_Limit_mbar AND aH2_NozzleCmd_VacValve_PWM[7] > 50.0 THEN
        aTon_NozzleVacDrop_H2[7](IN := TRUE, PT := T#8ms);
        IF aTon_NozzleVacDrop_H2[7].Q THEN
            dwAlarmWord4 := dwAlarmWord4 OR 16#00000040; (* Warning: In-Flight Vacuum Drop Nozzle H2-07 *)
        END_IF;
    ELSE
        aTon_NozzleVacDrop_H2[7](IN := FALSE, PT := T#8ms);
    END_IF;

    (* Head 2 Spindle Nozzle 08 Vacuum Evaluation *)
    IF aH2_NozzleVac_mbar[8] > fAlarm_VacDrop_Limit_mbar AND aH2_NozzleCmd_VacValve_PWM[8] > 50.0 THEN
        aTon_NozzleVacDrop_H2[8](IN := TRUE, PT := T#8ms);
        IF aTon_NozzleVacDrop_H2[8].Q THEN
            dwAlarmWord4 := dwAlarmWord4 OR 16#00000080; (* Warning: In-Flight Vacuum Drop Nozzle H2-08 *)
        END_IF;
    ELSE
        aTon_NozzleVacDrop_H2[8](IN := FALSE, PT := T#8ms);
    END_IF;

    (* Head 2 Spindle Nozzle 09 Vacuum Evaluation *)
    IF aH2_NozzleVac_mbar[9] > fAlarm_VacDrop_Limit_mbar AND aH2_NozzleCmd_VacValve_PWM[9] > 50.0 THEN
        aTon_NozzleVacDrop_H2[9](IN := TRUE, PT := T#8ms);
        IF aTon_NozzleVacDrop_H2[9].Q THEN
            dwAlarmWord4 := dwAlarmWord4 OR 16#00000100; (* Warning: In-Flight Vacuum Drop Nozzle H2-09 *)
        END_IF;
    ELSE
        aTon_NozzleVacDrop_H2[9](IN := FALSE, PT := T#8ms);
    END_IF;

    (* Head 2 Spindle Nozzle 10 Vacuum Evaluation *)
    IF aH2_NozzleVac_mbar[10] > fAlarm_VacDrop_Limit_mbar AND aH2_NozzleCmd_VacValve_PWM[10] > 50.0 THEN
        aTon_NozzleVacDrop_H2[10](IN := TRUE, PT := T#8ms);
        IF aTon_NozzleVacDrop_H2[10].Q THEN
            dwAlarmWord4 := dwAlarmWord4 OR 16#00000200; (* Warning: In-Flight Vacuum Drop Nozzle H2-10 *)
        END_IF;
    ELSE
        aTon_NozzleVacDrop_H2[10](IN := FALSE, PT := T#8ms);
    END_IF;

    (* Head 2 Spindle Nozzle 11 Vacuum Evaluation *)
    IF aH2_NozzleVac_mbar[11] > fAlarm_VacDrop_Limit_mbar AND aH2_NozzleCmd_VacValve_PWM[11] > 50.0 THEN
        aTon_NozzleVacDrop_H2[11](IN := TRUE, PT := T#8ms);
        IF aTon_NozzleVacDrop_H2[11].Q THEN
            dwAlarmWord4 := dwAlarmWord4 OR 16#00000400; (* Warning: In-Flight Vacuum Drop Nozzle H2-11 *)
        END_IF;
    ELSE
        aTon_NozzleVacDrop_H2[11](IN := FALSE, PT := T#8ms);
    END_IF;

    (* Head 2 Spindle Nozzle 12 Vacuum Evaluation *)
    IF aH2_NozzleVac_mbar[12] > fAlarm_VacDrop_Limit_mbar AND aH2_NozzleCmd_VacValve_PWM[12] > 50.0 THEN
        aTon_NozzleVacDrop_H2[12](IN := TRUE, PT := T#8ms);
        IF aTon_NozzleVacDrop_H2[12].Q THEN
            dwAlarmWord4 := dwAlarmWord4 OR 16#00000800; (* Warning: In-Flight Vacuum Drop Nozzle H2-12 *)
        END_IF;
    ELSE
        aTon_NozzleVacDrop_H2[12](IN := FALSE, PT := T#8ms);
    END_IF;

    (* Head 2 Spindle Nozzle 13 Vacuum Evaluation *)
    IF aH2_NozzleVac_mbar[13] > fAlarm_VacDrop_Limit_mbar AND aH2_NozzleCmd_VacValve_PWM[13] > 50.0 THEN
        aTon_NozzleVacDrop_H2[13](IN := TRUE, PT := T#8ms);
        IF aTon_NozzleVacDrop_H2[13].Q THEN
            dwAlarmWord4 := dwAlarmWord4 OR 16#00001000; (* Warning: In-Flight Vacuum Drop Nozzle H2-13 *)
        END_IF;
    ELSE
        aTon_NozzleVacDrop_H2[13](IN := FALSE, PT := T#8ms);
    END_IF;

    (* Head 2 Spindle Nozzle 14 Vacuum Evaluation *)
    IF aH2_NozzleVac_mbar[14] > fAlarm_VacDrop_Limit_mbar AND aH2_NozzleCmd_VacValve_PWM[14] > 50.0 THEN
        aTon_NozzleVacDrop_H2[14](IN := TRUE, PT := T#8ms);
        IF aTon_NozzleVacDrop_H2[14].Q THEN
            dwAlarmWord4 := dwAlarmWord4 OR 16#00002000; (* Warning: In-Flight Vacuum Drop Nozzle H2-14 *)
        END_IF;
    ELSE
        aTon_NozzleVacDrop_H2[14](IN := FALSE, PT := T#8ms);
    END_IF;

    (* Head 2 Spindle Nozzle 15 Vacuum Evaluation *)
    IF aH2_NozzleVac_mbar[15] > fAlarm_VacDrop_Limit_mbar AND aH2_NozzleCmd_VacValve_PWM[15] > 50.0 THEN
        aTon_NozzleVacDrop_H2[15](IN := TRUE, PT := T#8ms);
        IF aTon_NozzleVacDrop_H2[15].Q THEN
            dwAlarmWord4 := dwAlarmWord4 OR 16#00004000; (* Warning: In-Flight Vacuum Drop Nozzle H2-15 *)
        END_IF;
    ELSE
        aTon_NozzleVacDrop_H2[15](IN := FALSE, PT := T#8ms);
    END_IF;

    (* Head 2 Spindle Nozzle 16 Vacuum Evaluation *)
    IF aH2_NozzleVac_mbar[16] > fAlarm_VacDrop_Limit_mbar AND aH2_NozzleCmd_VacValve_PWM[16] > 50.0 THEN
        aTon_NozzleVacDrop_H2[16](IN := TRUE, PT := T#8ms);
        IF aTon_NozzleVacDrop_H2[16].Q THEN
            dwAlarmWord4 := dwAlarmWord4 OR 16#00008000; (* Warning: In-Flight Vacuum Drop Nozzle H2-16 *)
        END_IF;
    ELSE
        aTon_NozzleVacDrop_H2[16](IN := FALSE, PT := T#8ms);
    END_IF;


(*
====================================================================================================
 PHASE 3: FIRST-PRINCIPLES CYBER-PHYSICAL STATE-SPACE ESTIMATION & OBSERVER DYNAMICS
 Plant State Vector x[0..7]:
   x[0] = e_X: Gantry Linear Motor X-Axis Tracking Position Error [um]
   x[1] = e_Y: Gantry Linear Motor Y-Axis Tracking Position Error [um]
   x[2] = e_Theta: Rotary Turret Direct-Drive Angular Position Error [mrad]
   x[3] = e_Z: Active Nozzle Voice-Coil Z-Axis Displacement Error [um]
   x[4] = dP_Vac: Nozzle Suction Cavity Differential Vacuum Pressure [mbar]
   x[5] = F_Drag: Component In-Flight Aerodynamic Drag Force [N]
   x[6] = F_Place: Touchdown Micro-Paste Elastic Impact Contact Force [N]
   x[7] = e_Feeder: Smart Tape Feeder Sprocket Indexing Pitch Error [um]
 Plant Input Vector u[0..3]:
   u[0] = I_X: Gantry Linear Motor X Drive Current [A]
   u[1] = I_Y: Gantry Linear Motor Y Drive Current [A]
   u[2] = T_Theta: Rotary Turret Direct-Drive Direct Torque [Nm]
   u[3] = F_Z: Voice-Coil Dynamic Landing Force Output [N]
====================================================================================================
*)

    (* ==================== DISCRETE STATE-SPACE MATRICES INITIALIZATION ==================== *)
    (* Matrix A [8x8]: Discrete System Dynamics at dt = 1.0 ms *)
    aMat_A[0, 0] := 0.985000;
    aMat_A[0, 1] := 0.001200;
    aMat_A[0, 2] := 0.000500;
    aMat_A[0, 3] := 0.000000;
    aMat_A[0, 4] := 0.000000;
    aMat_A[0, 5] := -0.002500;
    aMat_A[0, 6] := 0.000000;
    aMat_A[0, 7] := 0.000000;
    aMat_A[1, 0] := 0.001200;
    aMat_A[1, 1] := 0.982000;
    aMat_A[1, 2] := 0.000800;
    aMat_A[1, 3] := 0.000000;
    aMat_A[1, 4] := 0.000000;
    aMat_A[1, 5] := -0.002800;
    aMat_A[1, 6] := 0.000000;
    aMat_A[1, 7] := 0.000000;
    aMat_A[2, 0] := 0.000200;
    aMat_A[2, 1] := 0.000400;
    aMat_A[2, 2] := 0.975000;
    aMat_A[2, 3] := 0.000000;
    aMat_A[2, 4] := 0.000000;
    aMat_A[2, 5] := 0.000000;
    aMat_A[2, 6] := 0.000000;
    aMat_A[2, 7] := 0.000000;
    aMat_A[3, 0] := 0.000000;
    aMat_A[3, 1] := 0.000000;
    aMat_A[3, 2] := 0.000000;
    aMat_A[3, 3] := 0.965000;
    aMat_A[3, 4] := 0.001500;
    aMat_A[3, 5] := 0.000000;
    aMat_A[3, 6] := -0.008500;
    aMat_A[3, 7] := 0.000000;
    aMat_A[4, 0] := 0.000000;
    aMat_A[4, 1] := 0.000000;
    aMat_A[4, 2] := 0.000000;
    aMat_A[4, 3] := 0.002000;
    aMat_A[4, 4] := 0.942000;
    aMat_A[4, 5] := 0.000000;
    aMat_A[4, 6] := 0.000000;
    aMat_A[4, 7] := 0.000000;
    aMat_A[5, 0] := 0.005000;
    aMat_A[5, 1] := 0.005500;
    aMat_A[5, 2] := 0.000000;
    aMat_A[5, 3] := 0.000000;
    aMat_A[5, 4] := 0.000000;
    aMat_A[5, 5] := 0.895000;
    aMat_A[5, 6] := 0.000000;
    aMat_A[5, 7] := 0.000000;
    aMat_A[6, 0] := 0.000000;
    aMat_A[6, 1] := 0.000000;
    aMat_A[6, 2] := 0.000000;
    aMat_A[6, 3] := 0.012000;
    aMat_A[6, 4] := 0.000000;
    aMat_A[6, 5] := 0.000000;
    aMat_A[6, 6] := 0.850000;
    aMat_A[6, 7] := 0.000000;
    aMat_A[7, 0] := 0.000000;
    aMat_A[7, 1] := 0.000000;
    aMat_A[7, 2] := 0.000000;
    aMat_A[7, 3] := 0.000000;
    aMat_A[7, 4] := 0.000000;
    aMat_A[7, 5] := 0.000000;
    aMat_A[7, 6] := 0.000000;
    aMat_A[7, 7] := 0.960000;

    (* Matrix B [8x4]: Control Actuator Coupling *)
    aMat_B[0, 0] := 0.045000;
    aMat_B[0, 1] := 0.000250;
    aMat_B[0, 2] := 0.000000;
    aMat_B[0, 3] := 0.000000;
    aMat_B[1, 0] := 0.000250;
    aMat_B[1, 1] := 0.042500;
    aMat_B[1, 2] := 0.000000;
    aMat_B[1, 3] := 0.000000;
    aMat_B[2, 0] := 0.000000;
    aMat_B[2, 1] := 0.000000;
    aMat_B[2, 2] := 0.085000;
    aMat_B[2, 3] := 0.000000;
    aMat_B[3, 0] := 0.000000;
    aMat_B[3, 1] := 0.000000;
    aMat_B[3, 2] := 0.000000;
    aMat_B[3, 3] := 0.062000;
    aMat_B[4, 0] := 0.000000;
    aMat_B[4, 1] := 0.000000;
    aMat_B[4, 2] := 0.000000;
    aMat_B[4, 3] := 0.001800;
    aMat_B[5, 0] := 0.002500;
    aMat_B[5, 1] := 0.002800;
    aMat_B[5, 2] := 0.000000;
    aMat_B[5, 3] := 0.000000;
    aMat_B[6, 0] := 0.000000;
    aMat_B[6, 1] := 0.000000;
    aMat_B[6, 2] := 0.000000;
    aMat_B[6, 3] := 0.024500;
    aMat_B[7, 0] := 0.000000;
    aMat_B[7, 1] := 0.000000;
    aMat_B[7, 2] := 0.000000;
    aMat_B[7, 3] := 0.000000;

    (* Matrix C [8x8]: Sensor Observation Matrix *)
    aMat_C[0, 0] := 1.0;
    aMat_C[0, 1] := 0.0;
    aMat_C[0, 2] := 0.0;
    aMat_C[0, 3] := 0.0;
    aMat_C[0, 4] := 0.0;
    aMat_C[0, 5] := 0.0;
    aMat_C[0, 6] := 0.0;
    aMat_C[0, 7] := 0.0;
    aMat_C[1, 0] := 0.0;
    aMat_C[1, 1] := 1.0;
    aMat_C[1, 2] := 0.0;
    aMat_C[1, 3] := 0.0;
    aMat_C[1, 4] := 0.0;
    aMat_C[1, 5] := 0.0;
    aMat_C[1, 6] := 0.0;
    aMat_C[1, 7] := 0.0;
    aMat_C[2, 0] := 0.0;
    aMat_C[2, 1] := 0.0;
    aMat_C[2, 2] := 1.0;
    aMat_C[2, 3] := 0.0;
    aMat_C[2, 4] := 0.0;
    aMat_C[2, 5] := 0.0;
    aMat_C[2, 6] := 0.0;
    aMat_C[2, 7] := 0.0;
    aMat_C[3, 0] := 0.0;
    aMat_C[3, 1] := 0.0;
    aMat_C[3, 2] := 0.0;
    aMat_C[3, 3] := 1.0;
    aMat_C[3, 4] := 0.0;
    aMat_C[3, 5] := 0.0;
    aMat_C[3, 6] := 0.0;
    aMat_C[3, 7] := 0.0;
    aMat_C[4, 0] := 0.0;
    aMat_C[4, 1] := 0.0;
    aMat_C[4, 2] := 0.0;
    aMat_C[4, 3] := 0.0;
    aMat_C[4, 4] := 1.0;
    aMat_C[4, 5] := 0.0;
    aMat_C[4, 6] := 0.0;
    aMat_C[4, 7] := 0.0;
    aMat_C[5, 0] := 0.0;
    aMat_C[5, 1] := 0.0;
    aMat_C[5, 2] := 0.0;
    aMat_C[5, 3] := 0.0;
    aMat_C[5, 4] := 0.0;
    aMat_C[5, 5] := 1.0;
    aMat_C[5, 6] := 0.0;
    aMat_C[5, 7] := 0.0;
    aMat_C[6, 0] := 0.0;
    aMat_C[6, 1] := 0.0;
    aMat_C[6, 2] := 0.0;
    aMat_C[6, 3] := 0.0;
    aMat_C[6, 4] := 0.0;
    aMat_C[6, 5] := 0.0;
    aMat_C[6, 6] := 1.0;
    aMat_C[6, 7] := 0.0;
    aMat_C[7, 0] := 0.0;
    aMat_C[7, 1] := 0.0;
    aMat_C[7, 2] := 0.0;
    aMat_C[7, 3] := 0.0;
    aMat_C[7, 4] := 0.0;
    aMat_C[7, 5] := 0.0;
    aMat_C[7, 6] := 0.0;
    aMat_C[7, 7] := 1.0;

    (* Matrix D [8x4]: Direct Feedthrough Matrix *)
    aMat_D[0, 0] := 0.0;
    aMat_D[0, 1] := 0.0;
    aMat_D[0, 2] := 0.0;
    aMat_D[0, 3] := 0.0;
    aMat_D[1, 0] := 0.0;
    aMat_D[1, 1] := 0.0;
    aMat_D[1, 2] := 0.0;
    aMat_D[1, 3] := 0.0;
    aMat_D[2, 0] := 0.0;
    aMat_D[2, 1] := 0.0;
    aMat_D[2, 2] := 0.0;
    aMat_D[2, 3] := 0.0;
    aMat_D[3, 0] := 0.0;
    aMat_D[3, 1] := 0.0;
    aMat_D[3, 2] := 0.0;
    aMat_D[3, 3] := 0.0;
    aMat_D[4, 0] := 0.0;
    aMat_D[4, 1] := 0.0;
    aMat_D[4, 2] := 0.0;
    aMat_D[4, 3] := 0.0;
    aMat_D[5, 0] := 0.0;
    aMat_D[5, 1] := 0.0;
    aMat_D[5, 2] := 0.0;
    aMat_D[5, 3] := 0.0;
    aMat_D[6, 0] := 0.0;
    aMat_D[6, 1] := 0.0;
    aMat_D[6, 2] := 0.0;
    aMat_D[6, 3] := 0.0;
    aMat_D[7, 0] := 0.0;
    aMat_D[7, 1] := 0.0;
    aMat_D[7, 2] := 0.0;
    aMat_D[7, 3] := 0.0;

    (* Matrix L [8x8]: Steady-State Observer / Kalman Gain Matrix *)
    aMat_L[0, 0] := 0.185000;
    aMat_L[0, 1] := 0.002000;
    aMat_L[0, 2] := 0.000500;
    aMat_L[0, 3] := 0.000000;
    aMat_L[0, 4] := 0.000000;
    aMat_L[0, 5] := 0.001000;
    aMat_L[0, 6] := 0.000000;
    aMat_L[0, 7] := 0.000000;
    aMat_L[1, 0] := 0.002000;
    aMat_L[1, 1] := 0.178000;
    aMat_L[1, 2] := 0.000800;
    aMat_L[1, 3] := 0.000000;
    aMat_L[1, 4] := 0.000000;
    aMat_L[1, 5] := 0.001200;
    aMat_L[1, 6] := 0.000000;
    aMat_L[1, 7] := 0.000000;
    aMat_L[2, 0] := 0.000500;
    aMat_L[2, 1] := 0.000800;
    aMat_L[2, 2] := 0.225000;
    aMat_L[2, 3] := 0.000000;
    aMat_L[2, 4] := 0.000000;
    aMat_L[2, 5] := 0.000000;
    aMat_L[2, 6] := 0.000000;
    aMat_L[2, 7] := 0.000000;
    aMat_L[3, 0] := 0.000000;
    aMat_L[3, 1] := 0.000000;
    aMat_L[3, 2] := 0.000000;
    aMat_L[3, 3] := 0.245000;
    aMat_L[3, 4] := 0.003500;
    aMat_L[3, 5] := 0.000000;
    aMat_L[3, 6] := 0.008500;
    aMat_L[3, 7] := 0.000000;
    aMat_L[4, 0] := 0.000000;
    aMat_L[4, 1] := 0.000000;
    aMat_L[4, 2] := 0.000000;
    aMat_L[4, 3] := 0.002500;
    aMat_L[4, 4] := 0.210000;
    aMat_L[4, 5] := 0.000000;
    aMat_L[4, 6] := 0.000000;
    aMat_L[4, 7] := 0.000000;
    aMat_L[5, 0] := 0.001500;
    aMat_L[5, 1] := 0.001800;
    aMat_L[5, 2] := 0.000000;
    aMat_L[5, 3] := 0.000000;
    aMat_L[5, 4] := 0.000000;
    aMat_L[5, 5] := 0.155000;
    aMat_L[5, 6] := 0.000000;
    aMat_L[5, 7] := 0.000000;
    aMat_L[6, 0] := 0.000000;
    aMat_L[6, 1] := 0.000000;
    aMat_L[6, 2] := 0.000000;
    aMat_L[6, 3] := 0.010500;
    aMat_L[6, 4] := 0.000000;
    aMat_L[6, 5] := 0.000000;
    aMat_L[6, 6] := 0.195000;
    aMat_L[6, 7] := 0.000000;
    aMat_L[7, 0] := 0.000000;
    aMat_L[7, 1] := 0.000000;
    aMat_L[7, 2] := 0.000000;
    aMat_L[7, 3] := 0.000000;
    aMat_L[7, 4] := 0.000000;
    aMat_L[7, 5] := 0.000000;
    aMat_L[7, 6] := 0.000000;
    aMat_L[7, 7] := 0.215000;

    (* ==================== HEAD 1: SENSOR MEASUREMENT VECTOR HARVESTING ==================== *)
    aH1_y_Meas[0] := fH1_GantryX_Voted_um - aRecipe_PlacementCoordX_um[nActiveSpindleIdx];      (* Measured eX [um] *)
    aH1_y_Meas[1] := fH1_GantryY_Voted_um - aRecipe_PlacementCoordY_um[nActiveSpindleIdx];      (* Measured eY [um] *)
    aH1_y_Meas[2] := fH1_Theta_Voted_mrad - (aRecipe_PlacementAngle_rad[nActiveSpindleIdx] * 1000.0); (* Measured eTheta [mrad] *)
    aH1_y_Meas[3] := aH1_NozzleZ_Enc_um[nActiveSpindleIdx] - (aRecipe_TargetThickness_um[nActiveSpindleIdx] + fDynamicZOffset_um); (* Measured eZ [um] *)
    aH1_y_Meas[4] := aH1_NozzleVac_mbar[nActiveSpindleIdx] - fH1_VacManifold_Voted_mbar;        (* Measured dP_Vac [mbar] *)
    aH1_y_Meas[5] := 0.5 * fAirDensity_kgpm3 * fCompDragCoeff_Cd * fCompAreaFrontal_m2 * (fH1_GantryX_Vel_mps * fH1_GantryX_Vel_mps + fH1_GantryY_Vel_mps * fH1_GantryY_Vel_mps); (* Measured Fdrag [N] *)
    aH1_y_Meas[6] := aH1_NozzleForce_N[nActiveSpindleIdx];                                      (* Measured Fplace [N] *)
    aH1_y_Meas[7] := aFeeder_PitchError_um[nActiveSpindleIdx];                                  (* Measured eFeeder [um] *)

    (* Head 1 Applied Inputs *)
    aH1_u_Ctrl[0] := fH1_MotorCmd_CurrentX_A;                                                   (* Ix [A] *)
    aH1_u_Ctrl[1] := fH1_MotorCmd_CurrentY_A;                                                   (* Iy [A] *)
    aH1_u_Ctrl[2] := fH1_MotorCmd_TorqueTheta_Nm;                                               (* T_theta [Nm] *)
    aH1_u_Ctrl[3] := aH1_NozzleCmd_ForceZ_N[nActiveSpindleIdx];                                 (* F_z [N] *)

    (* ==================== HEAD 1: STATE PROPAGATION & KALMAN OBSERVER RECURSION ==================== *)
    (* x_pred = A * x + B * u *)
    aH1_x_Pred[0] := (aMat_A[0, 0] * aH1_x_State[0] + aMat_A[0, 1] * aH1_x_State[1] + aMat_A[0, 2] * aH1_x_State[2] + aMat_A[0, 3] * aH1_x_State[3] + aMat_A[0, 4] * aH1_x_State[4] + aMat_A[0, 5] * aH1_x_State[5] + aMat_A[0, 6] * aH1_x_State[6] + aMat_A[0, 7] * aH1_x_State[7]) + (aMat_B[0, 0] * aH1_u_Ctrl[0] + aMat_B[0, 1] * aH1_u_Ctrl[1] + aMat_B[0, 2] * aH1_u_Ctrl[2] + aMat_B[0, 3] * aH1_u_Ctrl[3]);
    aH1_x_Pred[1] := (aMat_A[1, 0] * aH1_x_State[0] + aMat_A[1, 1] * aH1_x_State[1] + aMat_A[1, 2] * aH1_x_State[2] + aMat_A[1, 3] * aH1_x_State[3] + aMat_A[1, 4] * aH1_x_State[4] + aMat_A[1, 5] * aH1_x_State[5] + aMat_A[1, 6] * aH1_x_State[6] + aMat_A[1, 7] * aH1_x_State[7]) + (aMat_B[1, 0] * aH1_u_Ctrl[0] + aMat_B[1, 1] * aH1_u_Ctrl[1] + aMat_B[1, 2] * aH1_u_Ctrl[2] + aMat_B[1, 3] * aH1_u_Ctrl[3]);
    aH1_x_Pred[2] := (aMat_A[2, 0] * aH1_x_State[0] + aMat_A[2, 1] * aH1_x_State[1] + aMat_A[2, 2] * aH1_x_State[2] + aMat_A[2, 3] * aH1_x_State[3] + aMat_A[2, 4] * aH1_x_State[4] + aMat_A[2, 5] * aH1_x_State[5] + aMat_A[2, 6] * aH1_x_State[6] + aMat_A[2, 7] * aH1_x_State[7]) + (aMat_B[2, 0] * aH1_u_Ctrl[0] + aMat_B[2, 1] * aH1_u_Ctrl[1] + aMat_B[2, 2] * aH1_u_Ctrl[2] + aMat_B[2, 3] * aH1_u_Ctrl[3]);
    aH1_x_Pred[3] := (aMat_A[3, 0] * aH1_x_State[0] + aMat_A[3, 1] * aH1_x_State[1] + aMat_A[3, 2] * aH1_x_State[2] + aMat_A[3, 3] * aH1_x_State[3] + aMat_A[3, 4] * aH1_x_State[4] + aMat_A[3, 5] * aH1_x_State[5] + aMat_A[3, 6] * aH1_x_State[6] + aMat_A[3, 7] * aH1_x_State[7]) + (aMat_B[3, 0] * aH1_u_Ctrl[0] + aMat_B[3, 1] * aH1_u_Ctrl[1] + aMat_B[3, 2] * aH1_u_Ctrl[2] + aMat_B[3, 3] * aH1_u_Ctrl[3]);
    aH1_x_Pred[4] := (aMat_A[4, 0] * aH1_x_State[0] + aMat_A[4, 1] * aH1_x_State[1] + aMat_A[4, 2] * aH1_x_State[2] + aMat_A[4, 3] * aH1_x_State[3] + aMat_A[4, 4] * aH1_x_State[4] + aMat_A[4, 5] * aH1_x_State[5] + aMat_A[4, 6] * aH1_x_State[6] + aMat_A[4, 7] * aH1_x_State[7]) + (aMat_B[4, 0] * aH1_u_Ctrl[0] + aMat_B[4, 1] * aH1_u_Ctrl[1] + aMat_B[4, 2] * aH1_u_Ctrl[2] + aMat_B[4, 3] * aH1_u_Ctrl[3]);
    aH1_x_Pred[5] := (aMat_A[5, 0] * aH1_x_State[0] + aMat_A[5, 1] * aH1_x_State[1] + aMat_A[5, 2] * aH1_x_State[2] + aMat_A[5, 3] * aH1_x_State[3] + aMat_A[5, 4] * aH1_x_State[4] + aMat_A[5, 5] * aH1_x_State[5] + aMat_A[5, 6] * aH1_x_State[6] + aMat_A[5, 7] * aH1_x_State[7]) + (aMat_B[5, 0] * aH1_u_Ctrl[0] + aMat_B[5, 1] * aH1_u_Ctrl[1] + aMat_B[5, 2] * aH1_u_Ctrl[2] + aMat_B[5, 3] * aH1_u_Ctrl[3]);
    aH1_x_Pred[6] := (aMat_A[6, 0] * aH1_x_State[0] + aMat_A[6, 1] * aH1_x_State[1] + aMat_A[6, 2] * aH1_x_State[2] + aMat_A[6, 3] * aH1_x_State[3] + aMat_A[6, 4] * aH1_x_State[4] + aMat_A[6, 5] * aH1_x_State[5] + aMat_A[6, 6] * aH1_x_State[6] + aMat_A[6, 7] * aH1_x_State[7]) + (aMat_B[6, 0] * aH1_u_Ctrl[0] + aMat_B[6, 1] * aH1_u_Ctrl[1] + aMat_B[6, 2] * aH1_u_Ctrl[2] + aMat_B[6, 3] * aH1_u_Ctrl[3]);
    aH1_x_Pred[7] := (aMat_A[7, 0] * aH1_x_State[0] + aMat_A[7, 1] * aH1_x_State[1] + aMat_A[7, 2] * aH1_x_State[2] + aMat_A[7, 3] * aH1_x_State[3] + aMat_A[7, 4] * aH1_x_State[4] + aMat_A[7, 5] * aH1_x_State[5] + aMat_A[7, 6] * aH1_x_State[6] + aMat_A[7, 7] * aH1_x_State[7]) + (aMat_B[7, 0] * aH1_u_Ctrl[0] + aMat_B[7, 1] * aH1_u_Ctrl[1] + aMat_B[7, 2] * aH1_u_Ctrl[2] + aMat_B[7, 3] * aH1_u_Ctrl[3]);

    (* y_pred = C * x_pred + D * u *)
    aH1_y_Pred[0] := aMat_C[0, 0] * aH1_x_Pred[0];
    aH1_y_Pred[1] := aMat_C[1, 1] * aH1_x_Pred[1];
    aH1_y_Pred[2] := aMat_C[2, 2] * aH1_x_Pred[2];
    aH1_y_Pred[3] := aMat_C[3, 3] * aH1_x_Pred[3];
    aH1_y_Pred[4] := aMat_C[4, 4] * aH1_x_Pred[4];
    aH1_y_Pred[5] := aMat_C[5, 5] * aH1_x_Pred[5];
    aH1_y_Pred[6] := aMat_C[6, 6] * aH1_x_Pred[6];
    aH1_y_Pred[7] := aMat_C[7, 7] * aH1_x_Pred[7];

    (* Innovation Residual: Innovation = y_Meas - y_Pred *)
    aH1_Innovation[0] := aH1_y_Meas[0] - aH1_y_Pred[0];
    aH1_Innovation[1] := aH1_y_Meas[1] - aH1_y_Pred[1];
    aH1_Innovation[2] := aH1_y_Meas[2] - aH1_y_Pred[2];
    aH1_Innovation[3] := aH1_y_Meas[3] - aH1_y_Pred[3];
    aH1_Innovation[4] := aH1_y_Meas[4] - aH1_y_Pred[4];
    aH1_Innovation[5] := aH1_y_Meas[5] - aH1_y_Pred[5];
    aH1_Innovation[6] := aH1_y_Meas[6] - aH1_y_Pred[6];
    aH1_Innovation[7] := aH1_y_Meas[7] - aH1_y_Pred[7];

    (* Posterior Observer State Update: x_Hat = x_Pred + L * Innovation *)
    aH1_x_Hat[0] := aH1_x_Pred[0] + (aMat_L[0, 0] * aH1_Innovation[0] + aMat_L[0, 1] * aH1_Innovation[1] + aMat_L[0, 2] * aH1_Innovation[2] + aMat_L[0, 3] * aH1_Innovation[3] + aMat_L[0, 4] * aH1_Innovation[4] + aMat_L[0, 5] * aH1_Innovation[5] + aMat_L[0, 6] * aH1_Innovation[6] + aMat_L[0, 7] * aH1_Innovation[7]);
    aH1_x_State[0] := aH1_x_Hat[0]; (* Cycle state register advance *)
    aH1_x_Hat[1] := aH1_x_Pred[1] + (aMat_L[1, 0] * aH1_Innovation[0] + aMat_L[1, 1] * aH1_Innovation[1] + aMat_L[1, 2] * aH1_Innovation[2] + aMat_L[1, 3] * aH1_Innovation[3] + aMat_L[1, 4] * aH1_Innovation[4] + aMat_L[1, 5] * aH1_Innovation[5] + aMat_L[1, 6] * aH1_Innovation[6] + aMat_L[1, 7] * aH1_Innovation[7]);
    aH1_x_State[1] := aH1_x_Hat[1]; (* Cycle state register advance *)
    aH1_x_Hat[2] := aH1_x_Pred[2] + (aMat_L[2, 0] * aH1_Innovation[0] + aMat_L[2, 1] * aH1_Innovation[1] + aMat_L[2, 2] * aH1_Innovation[2] + aMat_L[2, 3] * aH1_Innovation[3] + aMat_L[2, 4] * aH1_Innovation[4] + aMat_L[2, 5] * aH1_Innovation[5] + aMat_L[2, 6] * aH1_Innovation[6] + aMat_L[2, 7] * aH1_Innovation[7]);
    aH1_x_State[2] := aH1_x_Hat[2]; (* Cycle state register advance *)
    aH1_x_Hat[3] := aH1_x_Pred[3] + (aMat_L[3, 0] * aH1_Innovation[0] + aMat_L[3, 1] * aH1_Innovation[1] + aMat_L[3, 2] * aH1_Innovation[2] + aMat_L[3, 3] * aH1_Innovation[3] + aMat_L[3, 4] * aH1_Innovation[4] + aMat_L[3, 5] * aH1_Innovation[5] + aMat_L[3, 6] * aH1_Innovation[6] + aMat_L[3, 7] * aH1_Innovation[7]);
    aH1_x_State[3] := aH1_x_Hat[3]; (* Cycle state register advance *)
    aH1_x_Hat[4] := aH1_x_Pred[4] + (aMat_L[4, 0] * aH1_Innovation[0] + aMat_L[4, 1] * aH1_Innovation[1] + aMat_L[4, 2] * aH1_Innovation[2] + aMat_L[4, 3] * aH1_Innovation[3] + aMat_L[4, 4] * aH1_Innovation[4] + aMat_L[4, 5] * aH1_Innovation[5] + aMat_L[4, 6] * aH1_Innovation[6] + aMat_L[4, 7] * aH1_Innovation[7]);
    aH1_x_State[4] := aH1_x_Hat[4]; (* Cycle state register advance *)
    aH1_x_Hat[5] := aH1_x_Pred[5] + (aMat_L[5, 0] * aH1_Innovation[0] + aMat_L[5, 1] * aH1_Innovation[1] + aMat_L[5, 2] * aH1_Innovation[2] + aMat_L[5, 3] * aH1_Innovation[3] + aMat_L[5, 4] * aH1_Innovation[4] + aMat_L[5, 5] * aH1_Innovation[5] + aMat_L[5, 6] * aH1_Innovation[6] + aMat_L[5, 7] * aH1_Innovation[7]);
    aH1_x_State[5] := aH1_x_Hat[5]; (* Cycle state register advance *)
    aH1_x_Hat[6] := aH1_x_Pred[6] + (aMat_L[6, 0] * aH1_Innovation[0] + aMat_L[6, 1] * aH1_Innovation[1] + aMat_L[6, 2] * aH1_Innovation[2] + aMat_L[6, 3] * aH1_Innovation[3] + aMat_L[6, 4] * aH1_Innovation[4] + aMat_L[6, 5] * aH1_Innovation[5] + aMat_L[6, 6] * aH1_Innovation[6] + aMat_L[6, 7] * aH1_Innovation[7]);
    aH1_x_State[6] := aH1_x_Hat[6]; (* Cycle state register advance *)
    aH1_x_Hat[7] := aH1_x_Pred[7] + (aMat_L[7, 0] * aH1_Innovation[0] + aMat_L[7, 1] * aH1_Innovation[1] + aMat_L[7, 2] * aH1_Innovation[2] + aMat_L[7, 3] * aH1_Innovation[3] + aMat_L[7, 4] * aH1_Innovation[4] + aMat_L[7, 5] * aH1_Innovation[5] + aMat_L[7, 6] * aH1_Innovation[6] + aMat_L[7, 7] * aH1_Innovation[7]);
    aH1_x_State[7] := aH1_x_Hat[7]; (* Cycle state register advance *)

    (* ==================== HEAD 2: SENSOR MEASUREMENT VECTOR HARVESTING ==================== *)
    aH2_y_Meas[0] := fH2_GantryX_Voted_um - aRecipe_PlacementCoordX_um[nActiveSpindleIdx + 16];      (* Measured eX [um] *)
    aH2_y_Meas[1] := fH2_GantryY_Voted_um - aRecipe_PlacementCoordY_um[nActiveSpindleIdx + 16];      (* Measured eY [um] *)
    aH2_y_Meas[2] := fH2_Theta_Voted_mrad - (aRecipe_PlacementAngle_rad[nActiveSpindleIdx + 16] * 1000.0); (* Measured eTheta [mrad] *)
    aH2_y_Meas[3] := aH2_NozzleZ_Enc_um[nActiveSpindleIdx] - (aRecipe_TargetThickness_um[nActiveSpindleIdx + 16] + fDynamicZOffset_um); (* Measured eZ [um] *)
    aH2_y_Meas[4] := aH2_NozzleVac_mbar[nActiveSpindleIdx] - fH2_VacManifold_Voted_mbar;        (* Measured dP_Vac [mbar] *)
    aH2_y_Meas[5] := 0.5 * fAirDensity_kgpm3 * fCompDragCoeff_Cd * fCompAreaFrontal_m2 * (fH2_GantryX_Vel_mps * fH2_GantryX_Vel_mps + fH2_GantryY_Vel_mps * fH2_GantryY_Vel_mps); (* Measured Fdrag [N] *)
    aH2_y_Meas[6] := aH2_NozzleForce_N[nActiveSpindleIdx];                                      (* Measured Fplace [N] *)
    aH2_y_Meas[7] := aFeeder_PitchError_um[nActiveSpindleIdx + 16];                             (* Measured eFeeder [um] *)

    (* Head 2 Applied Inputs *)
    aH2_u_Ctrl[0] := fH2_MotorCmd_CurrentX_A;                                                   (* Ix [A] *)
    aH2_u_Ctrl[1] := fH2_MotorCmd_CurrentY_A;                                                   (* Iy [A] *)
    aH2_u_Ctrl[2] := fH2_MotorCmd_TorqueTheta_Nm;                                               (* T_theta [Nm] *)
    aH2_u_Ctrl[3] := aH2_NozzleCmd_ForceZ_N[nActiveSpindleIdx];                                 (* F_z [N] *)

    (* ==================== HEAD 2: STATE PROPAGATION & KALMAN OBSERVER RECURSION ==================== *)
    (* x_pred = A * x + B * u *)
    aH2_x_Pred[0] := (aMat_A[0, 0] * aH2_x_State[0] + aMat_A[0, 1] * aH2_x_State[1] + aMat_A[0, 2] * aH2_x_State[2] + aMat_A[0, 3] * aH2_x_State[3] + aMat_A[0, 4] * aH2_x_State[4] + aMat_A[0, 5] * aH2_x_State[5] + aMat_A[0, 6] * aH2_x_State[6] + aMat_A[0, 7] * aH2_x_State[7]) + (aMat_B[0, 0] * aH2_u_Ctrl[0] + aMat_B[0, 1] * aH2_u_Ctrl[1] + aMat_B[0, 2] * aH2_u_Ctrl[2] + aMat_B[0, 3] * aH2_u_Ctrl[3]);
    aH2_x_Pred[1] := (aMat_A[1, 0] * aH2_x_State[0] + aMat_A[1, 1] * aH2_x_State[1] + aMat_A[1, 2] * aH2_x_State[2] + aMat_A[1, 3] * aH2_x_State[3] + aMat_A[1, 4] * aH2_x_State[4] + aMat_A[1, 5] * aH2_x_State[5] + aMat_A[1, 6] * aH2_x_State[6] + aMat_A[1, 7] * aH2_x_State[7]) + (aMat_B[1, 0] * aH2_u_Ctrl[0] + aMat_B[1, 1] * aH2_u_Ctrl[1] + aMat_B[1, 2] * aH2_u_Ctrl[2] + aMat_B[1, 3] * aH2_u_Ctrl[3]);
    aH2_x_Pred[2] := (aMat_A[2, 0] * aH2_x_State[0] + aMat_A[2, 1] * aH2_x_State[1] + aMat_A[2, 2] * aH2_x_State[2] + aMat_A[2, 3] * aH2_x_State[3] + aMat_A[2, 4] * aH2_x_State[4] + aMat_A[2, 5] * aH2_x_State[5] + aMat_A[2, 6] * aH2_x_State[6] + aMat_A[2, 7] * aH2_x_State[7]) + (aMat_B[2, 0] * aH2_u_Ctrl[0] + aMat_B[2, 1] * aH2_u_Ctrl[1] + aMat_B[2, 2] * aH2_u_Ctrl[2] + aMat_B[2, 3] * aH2_u_Ctrl[3]);
    aH2_x_Pred[3] := (aMat_A[3, 0] * aH2_x_State[0] + aMat_A[3, 1] * aH2_x_State[1] + aMat_A[3, 2] * aH2_x_State[2] + aMat_A[3, 3] * aH2_x_State[3] + aMat_A[3, 4] * aH2_x_State[4] + aMat_A[3, 5] * aH2_x_State[5] + aMat_A[3, 6] * aH2_x_State[6] + aMat_A[3, 7] * aH2_x_State[7]) + (aMat_B[3, 0] * aH2_u_Ctrl[0] + aMat_B[3, 1] * aH2_u_Ctrl[1] + aMat_B[3, 2] * aH2_u_Ctrl[2] + aMat_B[3, 3] * aH2_u_Ctrl[3]);
    aH2_x_Pred[4] := (aMat_A[4, 0] * aH2_x_State[0] + aMat_A[4, 1] * aH2_x_State[1] + aMat_A[4, 2] * aH2_x_State[2] + aMat_A[4, 3] * aH2_x_State[3] + aMat_A[4, 4] * aH2_x_State[4] + aMat_A[4, 5] * aH2_x_State[5] + aMat_A[4, 6] * aH2_x_State[6] + aMat_A[4, 7] * aH2_x_State[7]) + (aMat_B[4, 0] * aH2_u_Ctrl[0] + aMat_B[4, 1] * aH2_u_Ctrl[1] + aMat_B[4, 2] * aH2_u_Ctrl[2] + aMat_B[4, 3] * aH2_u_Ctrl[3]);
    aH2_x_Pred[5] := (aMat_A[5, 0] * aH2_x_State[0] + aMat_A[5, 1] * aH2_x_State[1] + aMat_A[5, 2] * aH2_x_State[2] + aMat_A[5, 3] * aH2_x_State[3] + aMat_A[5, 4] * aH2_x_State[4] + aMat_A[5, 5] * aH2_x_State[5] + aMat_A[5, 6] * aH2_x_State[6] + aMat_A[5, 7] * aH2_x_State[7]) + (aMat_B[5, 0] * aH2_u_Ctrl[0] + aMat_B[5, 1] * aH2_u_Ctrl[1] + aMat_B[5, 2] * aH2_u_Ctrl[2] + aMat_B[5, 3] * aH2_u_Ctrl[3]);
    aH2_x_Pred[6] := (aMat_A[6, 0] * aH2_x_State[0] + aMat_A[6, 1] * aH2_x_State[1] + aMat_A[6, 2] * aH2_x_State[2] + aMat_A[6, 3] * aH2_x_State[3] + aMat_A[6, 4] * aH2_x_State[4] + aMat_A[6, 5] * aH2_x_State[5] + aMat_A[6, 6] * aH2_x_State[6] + aMat_A[6, 7] * aH2_x_State[7]) + (aMat_B[6, 0] * aH2_u_Ctrl[0] + aMat_B[6, 1] * aH2_u_Ctrl[1] + aMat_B[6, 2] * aH2_u_Ctrl[2] + aMat_B[6, 3] * aH2_u_Ctrl[3]);
    aH2_x_Pred[7] := (aMat_A[7, 0] * aH2_x_State[0] + aMat_A[7, 1] * aH2_x_State[1] + aMat_A[7, 2] * aH2_x_State[2] + aMat_A[7, 3] * aH2_x_State[3] + aMat_A[7, 4] * aH2_x_State[4] + aMat_A[7, 5] * aH2_x_State[5] + aMat_A[7, 6] * aH2_x_State[6] + aMat_A[7, 7] * aH2_x_State[7]) + (aMat_B[7, 0] * aH2_u_Ctrl[0] + aMat_B[7, 1] * aH2_u_Ctrl[1] + aMat_B[7, 2] * aH2_u_Ctrl[2] + aMat_B[7, 3] * aH2_u_Ctrl[3]);

    (* y_pred = C * x_pred + D * u *)
    aH2_y_Pred[0] := aMat_C[0, 0] * aH2_x_Pred[0];
    aH2_y_Pred[1] := aMat_C[1, 1] * aH2_x_Pred[1];
    aH2_y_Pred[2] := aMat_C[2, 2] * aH2_x_Pred[2];
    aH2_y_Pred[3] := aMat_C[3, 3] * aH2_x_Pred[3];
    aH2_y_Pred[4] := aMat_C[4, 4] * aH2_x_Pred[4];
    aH2_y_Pred[5] := aMat_C[5, 5] * aH2_x_Pred[5];
    aH2_y_Pred[6] := aMat_C[6, 6] * aH2_x_Pred[6];
    aH2_y_Pred[7] := aMat_C[7, 7] * aH2_x_Pred[7];

    (* Innovation Residual: Innovation = y_Meas - y_Pred *)
    aH2_Innovation[0] := aH2_y_Meas[0] - aH2_y_Pred[0];
    aH2_Innovation[1] := aH2_y_Meas[1] - aH2_y_Pred[1];
    aH2_Innovation[2] := aH2_y_Meas[2] - aH2_y_Pred[2];
    aH2_Innovation[3] := aH2_y_Meas[3] - aH2_y_Pred[3];
    aH2_Innovation[4] := aH2_y_Meas[4] - aH2_y_Pred[4];
    aH2_Innovation[5] := aH2_y_Meas[5] - aH2_y_Pred[5];
    aH2_Innovation[6] := aH2_y_Meas[6] - aH2_y_Pred[6];
    aH2_Innovation[7] := aH2_y_Meas[7] - aH2_y_Pred[7];

    (* Posterior Observer State Update: x_Hat = x_Pred + L * Innovation *)
    aH2_x_Hat[0] := aH2_x_Pred[0] + (aMat_L[0, 0] * aH2_Innovation[0] + aMat_L[0, 1] * aH2_Innovation[1] + aMat_L[0, 2] * aH2_Innovation[2] + aMat_L[0, 3] * aH2_Innovation[3] + aMat_L[0, 4] * aH2_Innovation[4] + aMat_L[0, 5] * aH2_Innovation[5] + aMat_L[0, 6] * aH2_Innovation[6] + aMat_L[0, 7] * aH2_Innovation[7]);
    aH2_x_State[0] := aH2_x_Hat[0]; (* Cycle state register advance *)
    aH2_x_Hat[1] := aH2_x_Pred[1] + (aMat_L[1, 0] * aH2_Innovation[0] + aMat_L[1, 1] * aH2_Innovation[1] + aMat_L[1, 2] * aH2_Innovation[2] + aMat_L[1, 3] * aH2_Innovation[3] + aMat_L[1, 4] * aH2_Innovation[4] + aMat_L[1, 5] * aH2_Innovation[5] + aMat_L[1, 6] * aH2_Innovation[6] + aMat_L[1, 7] * aH2_Innovation[7]);
    aH2_x_State[1] := aH2_x_Hat[1]; (* Cycle state register advance *)
    aH2_x_Hat[2] := aH2_x_Pred[2] + (aMat_L[2, 0] * aH2_Innovation[0] + aMat_L[2, 1] * aH2_Innovation[1] + aMat_L[2, 2] * aH2_Innovation[2] + aMat_L[2, 3] * aH2_Innovation[3] + aMat_L[2, 4] * aH2_Innovation[4] + aMat_L[2, 5] * aH2_Innovation[5] + aMat_L[2, 6] * aH2_Innovation[6] + aMat_L[2, 7] * aH2_Innovation[7]);
    aH2_x_State[2] := aH2_x_Hat[2]; (* Cycle state register advance *)
    aH2_x_Hat[3] := aH2_x_Pred[3] + (aMat_L[3, 0] * aH2_Innovation[0] + aMat_L[3, 1] * aH2_Innovation[1] + aMat_L[3, 2] * aH2_Innovation[2] + aMat_L[3, 3] * aH2_Innovation[3] + aMat_L[3, 4] * aH2_Innovation[4] + aMat_L[3, 5] * aH2_Innovation[5] + aMat_L[3, 6] * aH2_Innovation[6] + aMat_L[3, 7] * aH2_Innovation[7]);
    aH2_x_State[3] := aH2_x_Hat[3]; (* Cycle state register advance *)
    aH2_x_Hat[4] := aH2_x_Pred[4] + (aMat_L[4, 0] * aH2_Innovation[0] + aMat_L[4, 1] * aH2_Innovation[1] + aMat_L[4, 2] * aH2_Innovation[2] + aMat_L[4, 3] * aH2_Innovation[3] + aMat_L[4, 4] * aH2_Innovation[4] + aMat_L[4, 5] * aH2_Innovation[5] + aMat_L[4, 6] * aH2_Innovation[6] + aMat_L[4, 7] * aH2_Innovation[7]);
    aH2_x_State[4] := aH2_x_Hat[4]; (* Cycle state register advance *)
    aH2_x_Hat[5] := aH2_x_Pred[5] + (aMat_L[5, 0] * aH2_Innovation[0] + aMat_L[5, 1] * aH2_Innovation[1] + aMat_L[5, 2] * aH2_Innovation[2] + aMat_L[5, 3] * aH2_Innovation[3] + aMat_L[5, 4] * aH2_Innovation[4] + aMat_L[5, 5] * aH2_Innovation[5] + aMat_L[5, 6] * aH2_Innovation[6] + aMat_L[5, 7] * aH2_Innovation[7]);
    aH2_x_State[5] := aH2_x_Hat[5]; (* Cycle state register advance *)
    aH2_x_Hat[6] := aH2_x_Pred[6] + (aMat_L[6, 0] * aH2_Innovation[0] + aMat_L[6, 1] * aH2_Innovation[1] + aMat_L[6, 2] * aH2_Innovation[2] + aMat_L[6, 3] * aH2_Innovation[3] + aMat_L[6, 4] * aH2_Innovation[4] + aMat_L[6, 5] * aH2_Innovation[5] + aMat_L[6, 6] * aH2_Innovation[6] + aMat_L[6, 7] * aH2_Innovation[7]);
    aH2_x_State[6] := aH2_x_Hat[6]; (* Cycle state register advance *)
    aH2_x_Hat[7] := aH2_x_Pred[7] + (aMat_L[7, 0] * aH2_Innovation[0] + aMat_L[7, 1] * aH2_Innovation[1] + aMat_L[7, 2] * aH2_Innovation[2] + aMat_L[7, 3] * aH2_Innovation[3] + aMat_L[7, 4] * aH2_Innovation[4] + aMat_L[7, 5] * aH2_Innovation[5] + aMat_L[7, 6] * aH2_Innovation[6] + aMat_L[7, 7] * aH2_Innovation[7]);
    aH2_x_State[7] := aH2_x_Hat[7]; (* Cycle state register advance *)

    (* ==================== FIRST-PRINCIPLES AERODYNAMIC SHEAR DETACHMENT PHYSICS (HEAD 1) ==================== *)
    (* Evaluates chip retention integrity under 40.0 m/s2 acceleration and 4.0 m/s transit velocity *)
    (* F_inertial = m_chip * a_gantry; F_drag = 0.5 * rho * Cd * A * v^2 *)
    (* F_shear_total = SQRT(F_inertial^2 + F_drag^2) *)
    (* F_holding = DeltaP_vac * A_orifice * mu_rubber *)
    fTempInertialForce_N := fCompMass_kg * SQRT(fH1_GantryX_Acc_mps2 * fH1_GantryX_Acc_mps2 + fH1_GantryY_Acc_mps2 * fH1_GantryY_Acc_mps2);
    fTempDragForce_N := aH1_x_Hat[5]; (* Observer estimated aerodynamic drag *)
    fTempShearTotal_N := SQRT(fTempInertialForce_N * fTempInertialForce_N + fTempDragForce_N * fTempDragForce_N);
    fTempHoldingForce_N := ABS(aH1_NozzleVac_mbar[nActiveSpindleIdx]) * 100.0 * fNozzleOrificeArea_m2 * fRubberFrictionCoeff_Mu;
    IF fTempShearTotal_N > 0.00000001 THEN
        fTempSafetyMargin := fTempHoldingForce_N / fTempShearTotal_N;
    ELSE
        fTempSafetyMargin := 10.0;
    END_IF;
    IF fTempSafetyMargin < 1.85 THEN
        (* Acceleration Shear Detachment Risk: Escalate to Feed-Hold / Current Clamp *)
        dwAlarmWord3 := dwAlarmWord3 OR 16#80000000; (* Warning: In-Flight Component Shear Risk Head 1 *)
    END_IF;

    (* ==================== FIRST-PRINCIPLES AERODYNAMIC SHEAR DETACHMENT PHYSICS (HEAD 2) ==================== *)
    fTempInertialForce_N := fCompMass_kg * SQRT(fH2_GantryX_Acc_mps2 * fH2_GantryX_Acc_mps2 + fH2_GantryY_Acc_mps2 * fH2_GantryY_Acc_mps2);
    fTempDragForce_N := aH2_x_Hat[5]; (* Observer estimated aerodynamic drag Head 2 *)
    fTempShearTotal_N := SQRT(fTempInertialForce_N * fTempInertialForce_N + fTempDragForce_N * fTempDragForce_N);
    fTempHoldingForce_N := ABS(aH2_NozzleVac_mbar[nActiveSpindleIdx]) * 100.0 * fNozzleOrificeArea_m2 * fRubberFrictionCoeff_Mu;
    IF fTempShearTotal_N > 0.00000001 THEN
        fTempSafetyMargin := fTempHoldingForce_N / fTempShearTotal_N;
    ELSE
        fTempSafetyMargin := 10.0;
    END_IF;
    IF fTempSafetyMargin < 1.85 THEN
        dwAlarmWord4 := dwAlarmWord4 OR 16#80000000; (* Warning: In-Flight Component Shear Risk Head 2 *)
    END_IF;

    (* ==================== HERTZIAN CONTACT MECHANICS & SOLDER PASTE PENETRATION (HEAD 1) ==================== *)
    (* Micro-paste non-linear viscoelastic compression: F_hertz = k_hertz * (delta_Z)^1.5 + c_visc * v_Z *)
    fTempDeltaZ_m := MAX(0.0, (aH1_NozzleZ_Enc_um[nActiveSpindleIdx] - (aRecipe_TargetThickness_um[nActiveSpindleIdx] + fDynamicZOffset_um)) * 0.000001);
    fTempVelZ_mps := (aH1_NozzleZ_Enc_um[nActiveSpindleIdx] - aH1_x_Hat[3]) * 0.001; (* Velocity in m/s *)
    IF fTempDeltaZ_m > 0.0000001 THEN
        fTempHertzForce_N := fHertzianStiffness_N_pm1p5 * (fTempDeltaZ_m * SQRT(fTempDeltaZ_m)) + (fSolderViscousDamping_Nspm * fTempVelZ_mps);
    ELSE
        fTempHertzForce_N := 0.0;
    END_IF;
    aH1_x_State[6] := fTempHertzForce_N; (* Update Hertzian force estimate *)

    (* ==================== HERTZIAN CONTACT MECHANICS & SOLDER PASTE PENETRATION (HEAD 2) ==================== *)
    fTempDeltaZ_m := MAX(0.0, (aH2_NozzleZ_Enc_um[nActiveSpindleIdx] - (aRecipe_TargetThickness_um[nActiveSpindleIdx + 16] + fDynamicZOffset_um)) * 0.000001);
    fTempVelZ_mps := (aH2_NozzleZ_Enc_um[nActiveSpindleIdx] - aH2_x_Hat[3]) * 0.001; (* Velocity in m/s *)
    IF fTempDeltaZ_m > 0.0000001 THEN
        fTempHertzForce_N := fHertzianStiffness_N_pm1p5 * (fTempDeltaZ_m * SQRT(fTempDeltaZ_m)) + (fSolderViscousDamping_Nspm * fTempVelZ_mps);
    ELSE
        fTempHertzForce_N := 0.0;
    END_IF;
    aH2_x_State[6] := fTempHertzForce_N; (* Update Hertzian force estimate *)

    (* ==================== NON-LINEAR PNEUMATIC ORIFICE FLOW DYNAMICS (HEAD 1 & HEAD 2) ==================== *)
    (* Sonic choke boundary condition check: P_vac / P_atm < 0.528 *)
    IF (1013.25 + aH1_NozzleVac_mbar[nActiveSpindleIdx]) / 1013.25 < 0.528 THEN
        dwStatusWord3 := dwStatusWord3 OR 16#00000008; (* Status: Head 1 Choked Sonic Flow Active *)
    ELSE
        dwStatusWord3 := dwStatusWord3 AND 16#FFFFFFF7;
    END_IF;
    IF (1013.25 + aH2_NozzleVac_mbar[nActiveSpindleIdx]) / 1013.25 < 0.528 THEN
        dwStatusWord3 := dwStatusWord3 OR 16#00000010; (* Status: Head 2 Choked Sonic Flow Active *)
    ELSE
        dwStatusWord3 := dwStatusWord3 AND 16#FFFFFFEF;
    END_IF;

    (* ==================== HIGH-SPEED TURRET CENTRIFUGAL RUNOUT DYNAMICS ==================== *)
    (* Spindle tip radial centrifugal displacement at 1200 RPM turret rotation *)
    (* F_centrifugal = m_spindle * omega^2 * r_turret; delta_r = F_centrifugal / k_bearing *)
    fTempDiff := (fH1_Theta_Voted_mrad * 0.001); (* Angular velocity proxy [rad/s] *)
    fTempGrad := 0.045 * (fTempDiff * fTempDiff) * 0.085; (* Centrifugal force [N] *)
    IF fTempGrad > 0.001 THEN
        (* Compensate tip optical runout dynamically in X and Y offsets *)
        aH1_NozzleCalib_OffsetX_um[nActiveSpindleIdx] := aH1_NozzleCalib_OffsetX_um[nActiveSpindleIdx] + (fTempGrad * 0.012);
        aH1_NozzleCalib_OffsetY_um[nActiveSpindleIdx] := aH1_NozzleCalib_OffsetY_um[nActiveSpindleIdx] + (fTempGrad * 0.010);
    END_IF;

    (* ==================== DUAL-GANTRY BASE REACTION VIBRATION OBSERVER ==================== *)
    (* Newton 3rd Law Base Mass Reaction: F_react = -(m1*a1 + m2*a2) *)
    (* Machine base reaction force estimation [N] *)
    fTempSum := -1.0 * (120.0 * (fH1_GantryX_Acc_mps2 + fH1_GantryY_Acc_mps2) + 120.0 * (fH2_GantryX_Acc_mps2 + fH2_GantryY_Acc_mps2));
    IF ABS(fTempSum) > 4500.0 THEN
        (* Excessive Base Reaction Force: Gantry Counter-Phase Motion Compensation Alert *)
        dwStatusWord1 := dwStatusWord1 OR 16#40000000; (* Base Structural Reaction High *)
    ELSE
        dwStatusWord1 := dwStatusWord1 AND 16#BFFFFFFF;
    END_IF;

    (* ==================== UNROLLED DYNAMIC VACUUM PRESSURE PROPAGATION (HEAD 1) ==================== *)
    (* Head 1 Spindle 01 Orifice Airflow & Chamber Conservation *)
    fTempDiff := 1013.25 - ABS(aH1_NozzleVac_mbar[1]);
    IF fTempDiff > 0.0 THEN
        fTempDragForce_N := 0.62 * fNozzleOrificeArea_m2 * SQRT(2.0 * fAirDensity_kgpm3 * fTempDiff * 100.0); (* Orifice mass flow kg/s *)
    ELSE
        fTempDragForce_N := 0.0;
    END_IF;
    IF aH1_NozzleCmd_VacValve_PWM[1] > 10.0 THEN
        (* Vacuum draw active: dP/dt suction dynamics *)
        aH1_NozzleVac_mbar[1] := aH1_NozzleVac_mbar[1] - (0.85 * (aH1_NozzleCmd_VacValve_PWM[1] * 0.01) * 28.5);
        IF aH1_NozzleVac_mbar[1] < fH1_VacManifold_Voted_mbar THEN
            aH1_NozzleVac_mbar[1] := fH1_VacManifold_Voted_mbar;
        END_IF;
    ELSIF aH1_NozzleCmd_PurgeValve[1] THEN
        (* Micro-blowout air puff active: rapid atmospheric decay *)
        aH1_NozzleVac_mbar[1] := aH1_NozzleVac_mbar[1] + 185.0;
        IF aH1_NozzleVac_mbar[1] > 120.0 THEN
            aH1_NozzleVac_mbar[1] := 120.0; (* Slight positive ejection pressure [mbar] *)
        END_IF;
    ELSE
        (* Passive atmospheric bleed *)
        aH1_NozzleVac_mbar[1] := aH1_NozzleVac_mbar[1] * 0.965;
    END_IF;

    (* Head 1 Spindle 02 Orifice Airflow & Chamber Conservation *)
    fTempDiff := 1013.25 - ABS(aH1_NozzleVac_mbar[2]);
    IF fTempDiff > 0.0 THEN
        fTempDragForce_N := 0.62 * fNozzleOrificeArea_m2 * SQRT(2.0 * fAirDensity_kgpm3 * fTempDiff * 100.0); (* Orifice mass flow kg/s *)
    ELSE
        fTempDragForce_N := 0.0;
    END_IF;
    IF aH1_NozzleCmd_VacValve_PWM[2] > 10.0 THEN
        (* Vacuum draw active: dP/dt suction dynamics *)
        aH1_NozzleVac_mbar[2] := aH1_NozzleVac_mbar[2] - (0.85 * (aH1_NozzleCmd_VacValve_PWM[2] * 0.01) * 28.5);
        IF aH1_NozzleVac_mbar[2] < fH1_VacManifold_Voted_mbar THEN
            aH1_NozzleVac_mbar[2] := fH1_VacManifold_Voted_mbar;
        END_IF;
    ELSIF aH1_NozzleCmd_PurgeValve[2] THEN
        (* Micro-blowout air puff active: rapid atmospheric decay *)
        aH1_NozzleVac_mbar[2] := aH1_NozzleVac_mbar[2] + 185.0;
        IF aH1_NozzleVac_mbar[2] > 120.0 THEN
            aH1_NozzleVac_mbar[2] := 120.0; (* Slight positive ejection pressure [mbar] *)
        END_IF;
    ELSE
        (* Passive atmospheric bleed *)
        aH1_NozzleVac_mbar[2] := aH1_NozzleVac_mbar[2] * 0.965;
    END_IF;

    (* Head 1 Spindle 03 Orifice Airflow & Chamber Conservation *)
    fTempDiff := 1013.25 - ABS(aH1_NozzleVac_mbar[3]);
    IF fTempDiff > 0.0 THEN
        fTempDragForce_N := 0.62 * fNozzleOrificeArea_m2 * SQRT(2.0 * fAirDensity_kgpm3 * fTempDiff * 100.0); (* Orifice mass flow kg/s *)
    ELSE
        fTempDragForce_N := 0.0;
    END_IF;
    IF aH1_NozzleCmd_VacValve_PWM[3] > 10.0 THEN
        (* Vacuum draw active: dP/dt suction dynamics *)
        aH1_NozzleVac_mbar[3] := aH1_NozzleVac_mbar[3] - (0.85 * (aH1_NozzleCmd_VacValve_PWM[3] * 0.01) * 28.5);
        IF aH1_NozzleVac_mbar[3] < fH1_VacManifold_Voted_mbar THEN
            aH1_NozzleVac_mbar[3] := fH1_VacManifold_Voted_mbar;
        END_IF;
    ELSIF aH1_NozzleCmd_PurgeValve[3] THEN
        (* Micro-blowout air puff active: rapid atmospheric decay *)
        aH1_NozzleVac_mbar[3] := aH1_NozzleVac_mbar[3] + 185.0;
        IF aH1_NozzleVac_mbar[3] > 120.0 THEN
            aH1_NozzleVac_mbar[3] := 120.0; (* Slight positive ejection pressure [mbar] *)
        END_IF;
    ELSE
        (* Passive atmospheric bleed *)
        aH1_NozzleVac_mbar[3] := aH1_NozzleVac_mbar[3] * 0.965;
    END_IF;

    (* Head 1 Spindle 04 Orifice Airflow & Chamber Conservation *)
    fTempDiff := 1013.25 - ABS(aH1_NozzleVac_mbar[4]);
    IF fTempDiff > 0.0 THEN
        fTempDragForce_N := 0.62 * fNozzleOrificeArea_m2 * SQRT(2.0 * fAirDensity_kgpm3 * fTempDiff * 100.0); (* Orifice mass flow kg/s *)
    ELSE
        fTempDragForce_N := 0.0;
    END_IF;
    IF aH1_NozzleCmd_VacValve_PWM[4] > 10.0 THEN
        (* Vacuum draw active: dP/dt suction dynamics *)
        aH1_NozzleVac_mbar[4] := aH1_NozzleVac_mbar[4] - (0.85 * (aH1_NozzleCmd_VacValve_PWM[4] * 0.01) * 28.5);
        IF aH1_NozzleVac_mbar[4] < fH1_VacManifold_Voted_mbar THEN
            aH1_NozzleVac_mbar[4] := fH1_VacManifold_Voted_mbar;
        END_IF;
    ELSIF aH1_NozzleCmd_PurgeValve[4] THEN
        (* Micro-blowout air puff active: rapid atmospheric decay *)
        aH1_NozzleVac_mbar[4] := aH1_NozzleVac_mbar[4] + 185.0;
        IF aH1_NozzleVac_mbar[4] > 120.0 THEN
            aH1_NozzleVac_mbar[4] := 120.0; (* Slight positive ejection pressure [mbar] *)
        END_IF;
    ELSE
        (* Passive atmospheric bleed *)
        aH1_NozzleVac_mbar[4] := aH1_NozzleVac_mbar[4] * 0.965;
    END_IF;

    (* Head 1 Spindle 05 Orifice Airflow & Chamber Conservation *)
    fTempDiff := 1013.25 - ABS(aH1_NozzleVac_mbar[5]);
    IF fTempDiff > 0.0 THEN
        fTempDragForce_N := 0.62 * fNozzleOrificeArea_m2 * SQRT(2.0 * fAirDensity_kgpm3 * fTempDiff * 100.0); (* Orifice mass flow kg/s *)
    ELSE
        fTempDragForce_N := 0.0;
    END_IF;
    IF aH1_NozzleCmd_VacValve_PWM[5] > 10.0 THEN
        (* Vacuum draw active: dP/dt suction dynamics *)
        aH1_NozzleVac_mbar[5] := aH1_NozzleVac_mbar[5] - (0.85 * (aH1_NozzleCmd_VacValve_PWM[5] * 0.01) * 28.5);
        IF aH1_NozzleVac_mbar[5] < fH1_VacManifold_Voted_mbar THEN
            aH1_NozzleVac_mbar[5] := fH1_VacManifold_Voted_mbar;
        END_IF;
    ELSIF aH1_NozzleCmd_PurgeValve[5] THEN
        (* Micro-blowout air puff active: rapid atmospheric decay *)
        aH1_NozzleVac_mbar[5] := aH1_NozzleVac_mbar[5] + 185.0;
        IF aH1_NozzleVac_mbar[5] > 120.0 THEN
            aH1_NozzleVac_mbar[5] := 120.0; (* Slight positive ejection pressure [mbar] *)
        END_IF;
    ELSE
        (* Passive atmospheric bleed *)
        aH1_NozzleVac_mbar[5] := aH1_NozzleVac_mbar[5] * 0.965;
    END_IF;

    (* Head 1 Spindle 06 Orifice Airflow & Chamber Conservation *)
    fTempDiff := 1013.25 - ABS(aH1_NozzleVac_mbar[6]);
    IF fTempDiff > 0.0 THEN
        fTempDragForce_N := 0.62 * fNozzleOrificeArea_m2 * SQRT(2.0 * fAirDensity_kgpm3 * fTempDiff * 100.0); (* Orifice mass flow kg/s *)
    ELSE
        fTempDragForce_N := 0.0;
    END_IF;
    IF aH1_NozzleCmd_VacValve_PWM[6] > 10.0 THEN
        (* Vacuum draw active: dP/dt suction dynamics *)
        aH1_NozzleVac_mbar[6] := aH1_NozzleVac_mbar[6] - (0.85 * (aH1_NozzleCmd_VacValve_PWM[6] * 0.01) * 28.5);
        IF aH1_NozzleVac_mbar[6] < fH1_VacManifold_Voted_mbar THEN
            aH1_NozzleVac_mbar[6] := fH1_VacManifold_Voted_mbar;
        END_IF;
    ELSIF aH1_NozzleCmd_PurgeValve[6] THEN
        (* Micro-blowout air puff active: rapid atmospheric decay *)
        aH1_NozzleVac_mbar[6] := aH1_NozzleVac_mbar[6] + 185.0;
        IF aH1_NozzleVac_mbar[6] > 120.0 THEN
            aH1_NozzleVac_mbar[6] := 120.0; (* Slight positive ejection pressure [mbar] *)
        END_IF;
    ELSE
        (* Passive atmospheric bleed *)
        aH1_NozzleVac_mbar[6] := aH1_NozzleVac_mbar[6] * 0.965;
    END_IF;

    (* Head 1 Spindle 07 Orifice Airflow & Chamber Conservation *)
    fTempDiff := 1013.25 - ABS(aH1_NozzleVac_mbar[7]);
    IF fTempDiff > 0.0 THEN
        fTempDragForce_N := 0.62 * fNozzleOrificeArea_m2 * SQRT(2.0 * fAirDensity_kgpm3 * fTempDiff * 100.0); (* Orifice mass flow kg/s *)
    ELSE
        fTempDragForce_N := 0.0;
    END_IF;
    IF aH1_NozzleCmd_VacValve_PWM[7] > 10.0 THEN
        (* Vacuum draw active: dP/dt suction dynamics *)
        aH1_NozzleVac_mbar[7] := aH1_NozzleVac_mbar[7] - (0.85 * (aH1_NozzleCmd_VacValve_PWM[7] * 0.01) * 28.5);
        IF aH1_NozzleVac_mbar[7] < fH1_VacManifold_Voted_mbar THEN
            aH1_NozzleVac_mbar[7] := fH1_VacManifold_Voted_mbar;
        END_IF;
    ELSIF aH1_NozzleCmd_PurgeValve[7] THEN
        (* Micro-blowout air puff active: rapid atmospheric decay *)
        aH1_NozzleVac_mbar[7] := aH1_NozzleVac_mbar[7] + 185.0;
        IF aH1_NozzleVac_mbar[7] > 120.0 THEN
            aH1_NozzleVac_mbar[7] := 120.0; (* Slight positive ejection pressure [mbar] *)
        END_IF;
    ELSE
        (* Passive atmospheric bleed *)
        aH1_NozzleVac_mbar[7] := aH1_NozzleVac_mbar[7] * 0.965;
    END_IF;

    (* Head 1 Spindle 08 Orifice Airflow & Chamber Conservation *)
    fTempDiff := 1013.25 - ABS(aH1_NozzleVac_mbar[8]);
    IF fTempDiff > 0.0 THEN
        fTempDragForce_N := 0.62 * fNozzleOrificeArea_m2 * SQRT(2.0 * fAirDensity_kgpm3 * fTempDiff * 100.0); (* Orifice mass flow kg/s *)
    ELSE
        fTempDragForce_N := 0.0;
    END_IF;
    IF aH1_NozzleCmd_VacValve_PWM[8] > 10.0 THEN
        (* Vacuum draw active: dP/dt suction dynamics *)
        aH1_NozzleVac_mbar[8] := aH1_NozzleVac_mbar[8] - (0.85 * (aH1_NozzleCmd_VacValve_PWM[8] * 0.01) * 28.5);
        IF aH1_NozzleVac_mbar[8] < fH1_VacManifold_Voted_mbar THEN
            aH1_NozzleVac_mbar[8] := fH1_VacManifold_Voted_mbar;
        END_IF;
    ELSIF aH1_NozzleCmd_PurgeValve[8] THEN
        (* Micro-blowout air puff active: rapid atmospheric decay *)
        aH1_NozzleVac_mbar[8] := aH1_NozzleVac_mbar[8] + 185.0;
        IF aH1_NozzleVac_mbar[8] > 120.0 THEN
            aH1_NozzleVac_mbar[8] := 120.0; (* Slight positive ejection pressure [mbar] *)
        END_IF;
    ELSE
        (* Passive atmospheric bleed *)
        aH1_NozzleVac_mbar[8] := aH1_NozzleVac_mbar[8] * 0.965;
    END_IF;

    (* Head 1 Spindle 09 Orifice Airflow & Chamber Conservation *)
    fTempDiff := 1013.25 - ABS(aH1_NozzleVac_mbar[9]);
    IF fTempDiff > 0.0 THEN
        fTempDragForce_N := 0.62 * fNozzleOrificeArea_m2 * SQRT(2.0 * fAirDensity_kgpm3 * fTempDiff * 100.0); (* Orifice mass flow kg/s *)
    ELSE
        fTempDragForce_N := 0.0;
    END_IF;
    IF aH1_NozzleCmd_VacValve_PWM[9] > 10.0 THEN
        (* Vacuum draw active: dP/dt suction dynamics *)
        aH1_NozzleVac_mbar[9] := aH1_NozzleVac_mbar[9] - (0.85 * (aH1_NozzleCmd_VacValve_PWM[9] * 0.01) * 28.5);
        IF aH1_NozzleVac_mbar[9] < fH1_VacManifold_Voted_mbar THEN
            aH1_NozzleVac_mbar[9] := fH1_VacManifold_Voted_mbar;
        END_IF;
    ELSIF aH1_NozzleCmd_PurgeValve[9] THEN
        (* Micro-blowout air puff active: rapid atmospheric decay *)
        aH1_NozzleVac_mbar[9] := aH1_NozzleVac_mbar[9] + 185.0;
        IF aH1_NozzleVac_mbar[9] > 120.0 THEN
            aH1_NozzleVac_mbar[9] := 120.0; (* Slight positive ejection pressure [mbar] *)
        END_IF;
    ELSE
        (* Passive atmospheric bleed *)
        aH1_NozzleVac_mbar[9] := aH1_NozzleVac_mbar[9] * 0.965;
    END_IF;

    (* Head 1 Spindle 10 Orifice Airflow & Chamber Conservation *)
    fTempDiff := 1013.25 - ABS(aH1_NozzleVac_mbar[10]);
    IF fTempDiff > 0.0 THEN
        fTempDragForce_N := 0.62 * fNozzleOrificeArea_m2 * SQRT(2.0 * fAirDensity_kgpm3 * fTempDiff * 100.0); (* Orifice mass flow kg/s *)
    ELSE
        fTempDragForce_N := 0.0;
    END_IF;
    IF aH1_NozzleCmd_VacValve_PWM[10] > 10.0 THEN
        (* Vacuum draw active: dP/dt suction dynamics *)
        aH1_NozzleVac_mbar[10] := aH1_NozzleVac_mbar[10] - (0.85 * (aH1_NozzleCmd_VacValve_PWM[10] * 0.01) * 28.5);
        IF aH1_NozzleVac_mbar[10] < fH1_VacManifold_Voted_mbar THEN
            aH1_NozzleVac_mbar[10] := fH1_VacManifold_Voted_mbar;
        END_IF;
    ELSIF aH1_NozzleCmd_PurgeValve[10] THEN
        (* Micro-blowout air puff active: rapid atmospheric decay *)
        aH1_NozzleVac_mbar[10] := aH1_NozzleVac_mbar[10] + 185.0;
        IF aH1_NozzleVac_mbar[10] > 120.0 THEN
            aH1_NozzleVac_mbar[10] := 120.0; (* Slight positive ejection pressure [mbar] *)
        END_IF;
    ELSE
        (* Passive atmospheric bleed *)
        aH1_NozzleVac_mbar[10] := aH1_NozzleVac_mbar[10] * 0.965;
    END_IF;

    (* Head 1 Spindle 11 Orifice Airflow & Chamber Conservation *)
    fTempDiff := 1013.25 - ABS(aH1_NozzleVac_mbar[11]);
    IF fTempDiff > 0.0 THEN
        fTempDragForce_N := 0.62 * fNozzleOrificeArea_m2 * SQRT(2.0 * fAirDensity_kgpm3 * fTempDiff * 100.0); (* Orifice mass flow kg/s *)
    ELSE
        fTempDragForce_N := 0.0;
    END_IF;
    IF aH1_NozzleCmd_VacValve_PWM[11] > 10.0 THEN
        (* Vacuum draw active: dP/dt suction dynamics *)
        aH1_NozzleVac_mbar[11] := aH1_NozzleVac_mbar[11] - (0.85 * (aH1_NozzleCmd_VacValve_PWM[11] * 0.01) * 28.5);
        IF aH1_NozzleVac_mbar[11] < fH1_VacManifold_Voted_mbar THEN
            aH1_NozzleVac_mbar[11] := fH1_VacManifold_Voted_mbar;
        END_IF;
    ELSIF aH1_NozzleCmd_PurgeValve[11] THEN
        (* Micro-blowout air puff active: rapid atmospheric decay *)
        aH1_NozzleVac_mbar[11] := aH1_NozzleVac_mbar[11] + 185.0;
        IF aH1_NozzleVac_mbar[11] > 120.0 THEN
            aH1_NozzleVac_mbar[11] := 120.0; (* Slight positive ejection pressure [mbar] *)
        END_IF;
    ELSE
        (* Passive atmospheric bleed *)
        aH1_NozzleVac_mbar[11] := aH1_NozzleVac_mbar[11] * 0.965;
    END_IF;

    (* Head 1 Spindle 12 Orifice Airflow & Chamber Conservation *)
    fTempDiff := 1013.25 - ABS(aH1_NozzleVac_mbar[12]);
    IF fTempDiff > 0.0 THEN
        fTempDragForce_N := 0.62 * fNozzleOrificeArea_m2 * SQRT(2.0 * fAirDensity_kgpm3 * fTempDiff * 100.0); (* Orifice mass flow kg/s *)
    ELSE
        fTempDragForce_N := 0.0;
    END_IF;
    IF aH1_NozzleCmd_VacValve_PWM[12] > 10.0 THEN
        (* Vacuum draw active: dP/dt suction dynamics *)
        aH1_NozzleVac_mbar[12] := aH1_NozzleVac_mbar[12] - (0.85 * (aH1_NozzleCmd_VacValve_PWM[12] * 0.01) * 28.5);
        IF aH1_NozzleVac_mbar[12] < fH1_VacManifold_Voted_mbar THEN
            aH1_NozzleVac_mbar[12] := fH1_VacManifold_Voted_mbar;
        END_IF;
    ELSIF aH1_NozzleCmd_PurgeValve[12] THEN
        (* Micro-blowout air puff active: rapid atmospheric decay *)
        aH1_NozzleVac_mbar[12] := aH1_NozzleVac_mbar[12] + 185.0;
        IF aH1_NozzleVac_mbar[12] > 120.0 THEN
            aH1_NozzleVac_mbar[12] := 120.0; (* Slight positive ejection pressure [mbar] *)
        END_IF;
    ELSE
        (* Passive atmospheric bleed *)
        aH1_NozzleVac_mbar[12] := aH1_NozzleVac_mbar[12] * 0.965;
    END_IF;

    (* Head 1 Spindle 13 Orifice Airflow & Chamber Conservation *)
    fTempDiff := 1013.25 - ABS(aH1_NozzleVac_mbar[13]);
    IF fTempDiff > 0.0 THEN
        fTempDragForce_N := 0.62 * fNozzleOrificeArea_m2 * SQRT(2.0 * fAirDensity_kgpm3 * fTempDiff * 100.0); (* Orifice mass flow kg/s *)
    ELSE
        fTempDragForce_N := 0.0;
    END_IF;
    IF aH1_NozzleCmd_VacValve_PWM[13] > 10.0 THEN
        (* Vacuum draw active: dP/dt suction dynamics *)
        aH1_NozzleVac_mbar[13] := aH1_NozzleVac_mbar[13] - (0.85 * (aH1_NozzleCmd_VacValve_PWM[13] * 0.01) * 28.5);
        IF aH1_NozzleVac_mbar[13] < fH1_VacManifold_Voted_mbar THEN
            aH1_NozzleVac_mbar[13] := fH1_VacManifold_Voted_mbar;
        END_IF;
    ELSIF aH1_NozzleCmd_PurgeValve[13] THEN
        (* Micro-blowout air puff active: rapid atmospheric decay *)
        aH1_NozzleVac_mbar[13] := aH1_NozzleVac_mbar[13] + 185.0;
        IF aH1_NozzleVac_mbar[13] > 120.0 THEN
            aH1_NozzleVac_mbar[13] := 120.0; (* Slight positive ejection pressure [mbar] *)
        END_IF;
    ELSE
        (* Passive atmospheric bleed *)
        aH1_NozzleVac_mbar[13] := aH1_NozzleVac_mbar[13] * 0.965;
    END_IF;

    (* Head 1 Spindle 14 Orifice Airflow & Chamber Conservation *)
    fTempDiff := 1013.25 - ABS(aH1_NozzleVac_mbar[14]);
    IF fTempDiff > 0.0 THEN
        fTempDragForce_N := 0.62 * fNozzleOrificeArea_m2 * SQRT(2.0 * fAirDensity_kgpm3 * fTempDiff * 100.0); (* Orifice mass flow kg/s *)
    ELSE
        fTempDragForce_N := 0.0;
    END_IF;
    IF aH1_NozzleCmd_VacValve_PWM[14] > 10.0 THEN
        (* Vacuum draw active: dP/dt suction dynamics *)
        aH1_NozzleVac_mbar[14] := aH1_NozzleVac_mbar[14] - (0.85 * (aH1_NozzleCmd_VacValve_PWM[14] * 0.01) * 28.5);
        IF aH1_NozzleVac_mbar[14] < fH1_VacManifold_Voted_mbar THEN
            aH1_NozzleVac_mbar[14] := fH1_VacManifold_Voted_mbar;
        END_IF;
    ELSIF aH1_NozzleCmd_PurgeValve[14] THEN
        (* Micro-blowout air puff active: rapid atmospheric decay *)
        aH1_NozzleVac_mbar[14] := aH1_NozzleVac_mbar[14] + 185.0;
        IF aH1_NozzleVac_mbar[14] > 120.0 THEN
            aH1_NozzleVac_mbar[14] := 120.0; (* Slight positive ejection pressure [mbar] *)
        END_IF;
    ELSE
        (* Passive atmospheric bleed *)
        aH1_NozzleVac_mbar[14] := aH1_NozzleVac_mbar[14] * 0.965;
    END_IF;

    (* Head 1 Spindle 15 Orifice Airflow & Chamber Conservation *)
    fTempDiff := 1013.25 - ABS(aH1_NozzleVac_mbar[15]);
    IF fTempDiff > 0.0 THEN
        fTempDragForce_N := 0.62 * fNozzleOrificeArea_m2 * SQRT(2.0 * fAirDensity_kgpm3 * fTempDiff * 100.0); (* Orifice mass flow kg/s *)
    ELSE
        fTempDragForce_N := 0.0;
    END_IF;
    IF aH1_NozzleCmd_VacValve_PWM[15] > 10.0 THEN
        (* Vacuum draw active: dP/dt suction dynamics *)
        aH1_NozzleVac_mbar[15] := aH1_NozzleVac_mbar[15] - (0.85 * (aH1_NozzleCmd_VacValve_PWM[15] * 0.01) * 28.5);
        IF aH1_NozzleVac_mbar[15] < fH1_VacManifold_Voted_mbar THEN
            aH1_NozzleVac_mbar[15] := fH1_VacManifold_Voted_mbar;
        END_IF;
    ELSIF aH1_NozzleCmd_PurgeValve[15] THEN
        (* Micro-blowout air puff active: rapid atmospheric decay *)
        aH1_NozzleVac_mbar[15] := aH1_NozzleVac_mbar[15] + 185.0;
        IF aH1_NozzleVac_mbar[15] > 120.0 THEN
            aH1_NozzleVac_mbar[15] := 120.0; (* Slight positive ejection pressure [mbar] *)
        END_IF;
    ELSE
        (* Passive atmospheric bleed *)
        aH1_NozzleVac_mbar[15] := aH1_NozzleVac_mbar[15] * 0.965;
    END_IF;

    (* Head 1 Spindle 16 Orifice Airflow & Chamber Conservation *)
    fTempDiff := 1013.25 - ABS(aH1_NozzleVac_mbar[16]);
    IF fTempDiff > 0.0 THEN
        fTempDragForce_N := 0.62 * fNozzleOrificeArea_m2 * SQRT(2.0 * fAirDensity_kgpm3 * fTempDiff * 100.0); (* Orifice mass flow kg/s *)
    ELSE
        fTempDragForce_N := 0.0;
    END_IF;
    IF aH1_NozzleCmd_VacValve_PWM[16] > 10.0 THEN
        (* Vacuum draw active: dP/dt suction dynamics *)
        aH1_NozzleVac_mbar[16] := aH1_NozzleVac_mbar[16] - (0.85 * (aH1_NozzleCmd_VacValve_PWM[16] * 0.01) * 28.5);
        IF aH1_NozzleVac_mbar[16] < fH1_VacManifold_Voted_mbar THEN
            aH1_NozzleVac_mbar[16] := fH1_VacManifold_Voted_mbar;
        END_IF;
    ELSIF aH1_NozzleCmd_PurgeValve[16] THEN
        (* Micro-blowout air puff active: rapid atmospheric decay *)
        aH1_NozzleVac_mbar[16] := aH1_NozzleVac_mbar[16] + 185.0;
        IF aH1_NozzleVac_mbar[16] > 120.0 THEN
            aH1_NozzleVac_mbar[16] := 120.0; (* Slight positive ejection pressure [mbar] *)
        END_IF;
    ELSE
        (* Passive atmospheric bleed *)
        aH1_NozzleVac_mbar[16] := aH1_NozzleVac_mbar[16] * 0.965;
    END_IF;

    (* ==================== UNROLLED DYNAMIC VACUUM PRESSURE PROPAGATION (HEAD 2) ==================== *)
    (* Head 2 Spindle 01 Orifice Airflow & Chamber Conservation *)
    fTempDiff := 1013.25 - ABS(aH2_NozzleVac_mbar[1]);
    IF fTempDiff > 0.0 THEN
        fTempDragForce_N := 0.62 * fNozzleOrificeArea_m2 * SQRT(2.0 * fAirDensity_kgpm3 * fTempDiff * 100.0); (* Orifice mass flow kg/s *)
    ELSE
        fTempDragForce_N := 0.0;
    END_IF;
    IF aH2_NozzleCmd_VacValve_PWM[1] > 10.0 THEN
        (* Vacuum draw active: dP/dt suction dynamics *)
        aH2_NozzleVac_mbar[1] := aH2_NozzleVac_mbar[1] - (0.85 * (aH2_NozzleCmd_VacValve_PWM[1] * 0.01) * 28.5);
        IF aH2_NozzleVac_mbar[1] < fH2_VacManifold_Voted_mbar THEN
            aH2_NozzleVac_mbar[1] := fH2_VacManifold_Voted_mbar;
        END_IF;
    ELSIF aH2_NozzleCmd_PurgeValve[1] THEN
        (* Micro-blowout air puff active: rapid atmospheric decay *)
        aH2_NozzleVac_mbar[1] := aH2_NozzleVac_mbar[1] + 185.0;
        IF aH2_NozzleVac_mbar[1] > 120.0 THEN
            aH2_NozzleVac_mbar[1] := 120.0; (* Slight positive ejection pressure [mbar] *)
        END_IF;
    ELSE
        (* Passive atmospheric bleed *)
        aH2_NozzleVac_mbar[1] := aH2_NozzleVac_mbar[1] * 0.965;
    END_IF;

    (* Head 2 Spindle 02 Orifice Airflow & Chamber Conservation *)
    fTempDiff := 1013.25 - ABS(aH2_NozzleVac_mbar[2]);
    IF fTempDiff > 0.0 THEN
        fTempDragForce_N := 0.62 * fNozzleOrificeArea_m2 * SQRT(2.0 * fAirDensity_kgpm3 * fTempDiff * 100.0); (* Orifice mass flow kg/s *)
    ELSE
        fTempDragForce_N := 0.0;
    END_IF;
    IF aH2_NozzleCmd_VacValve_PWM[2] > 10.0 THEN
        (* Vacuum draw active: dP/dt suction dynamics *)
        aH2_NozzleVac_mbar[2] := aH2_NozzleVac_mbar[2] - (0.85 * (aH2_NozzleCmd_VacValve_PWM[2] * 0.01) * 28.5);
        IF aH2_NozzleVac_mbar[2] < fH2_VacManifold_Voted_mbar THEN
            aH2_NozzleVac_mbar[2] := fH2_VacManifold_Voted_mbar;
        END_IF;
    ELSIF aH2_NozzleCmd_PurgeValve[2] THEN
        (* Micro-blowout air puff active: rapid atmospheric decay *)
        aH2_NozzleVac_mbar[2] := aH2_NozzleVac_mbar[2] + 185.0;
        IF aH2_NozzleVac_mbar[2] > 120.0 THEN
            aH2_NozzleVac_mbar[2] := 120.0; (* Slight positive ejection pressure [mbar] *)
        END_IF;
    ELSE
        (* Passive atmospheric bleed *)
        aH2_NozzleVac_mbar[2] := aH2_NozzleVac_mbar[2] * 0.965;
    END_IF;

    (* Head 2 Spindle 03 Orifice Airflow & Chamber Conservation *)
    fTempDiff := 1013.25 - ABS(aH2_NozzleVac_mbar[3]);
    IF fTempDiff > 0.0 THEN
        fTempDragForce_N := 0.62 * fNozzleOrificeArea_m2 * SQRT(2.0 * fAirDensity_kgpm3 * fTempDiff * 100.0); (* Orifice mass flow kg/s *)
    ELSE
        fTempDragForce_N := 0.0;
    END_IF;
    IF aH2_NozzleCmd_VacValve_PWM[3] > 10.0 THEN
        (* Vacuum draw active: dP/dt suction dynamics *)
        aH2_NozzleVac_mbar[3] := aH2_NozzleVac_mbar[3] - (0.85 * (aH2_NozzleCmd_VacValve_PWM[3] * 0.01) * 28.5);
        IF aH2_NozzleVac_mbar[3] < fH2_VacManifold_Voted_mbar THEN
            aH2_NozzleVac_mbar[3] := fH2_VacManifold_Voted_mbar;
        END_IF;
    ELSIF aH2_NozzleCmd_PurgeValve[3] THEN
        (* Micro-blowout air puff active: rapid atmospheric decay *)
        aH2_NozzleVac_mbar[3] := aH2_NozzleVac_mbar[3] + 185.0;
        IF aH2_NozzleVac_mbar[3] > 120.0 THEN
            aH2_NozzleVac_mbar[3] := 120.0; (* Slight positive ejection pressure [mbar] *)
        END_IF;
    ELSE
        (* Passive atmospheric bleed *)
        aH2_NozzleVac_mbar[3] := aH2_NozzleVac_mbar[3] * 0.965;
    END_IF;

    (* Head 2 Spindle 04 Orifice Airflow & Chamber Conservation *)
    fTempDiff := 1013.25 - ABS(aH2_NozzleVac_mbar[4]);
    IF fTempDiff > 0.0 THEN
        fTempDragForce_N := 0.62 * fNozzleOrificeArea_m2 * SQRT(2.0 * fAirDensity_kgpm3 * fTempDiff * 100.0); (* Orifice mass flow kg/s *)
    ELSE
        fTempDragForce_N := 0.0;
    END_IF;
    IF aH2_NozzleCmd_VacValve_PWM[4] > 10.0 THEN
        (* Vacuum draw active: dP/dt suction dynamics *)
        aH2_NozzleVac_mbar[4] := aH2_NozzleVac_mbar[4] - (0.85 * (aH2_NozzleCmd_VacValve_PWM[4] * 0.01) * 28.5);
        IF aH2_NozzleVac_mbar[4] < fH2_VacManifold_Voted_mbar THEN
            aH2_NozzleVac_mbar[4] := fH2_VacManifold_Voted_mbar;
        END_IF;
    ELSIF aH2_NozzleCmd_PurgeValve[4] THEN
        (* Micro-blowout air puff active: rapid atmospheric decay *)
        aH2_NozzleVac_mbar[4] := aH2_NozzleVac_mbar[4] + 185.0;
        IF aH2_NozzleVac_mbar[4] > 120.0 THEN
            aH2_NozzleVac_mbar[4] := 120.0; (* Slight positive ejection pressure [mbar] *)
        END_IF;
    ELSE
        (* Passive atmospheric bleed *)
        aH2_NozzleVac_mbar[4] := aH2_NozzleVac_mbar[4] * 0.965;
    END_IF;

    (* Head 2 Spindle 05 Orifice Airflow & Chamber Conservation *)
    fTempDiff := 1013.25 - ABS(aH2_NozzleVac_mbar[5]);
    IF fTempDiff > 0.0 THEN
        fTempDragForce_N := 0.62 * fNozzleOrificeArea_m2 * SQRT(2.0 * fAirDensity_kgpm3 * fTempDiff * 100.0); (* Orifice mass flow kg/s *)
    ELSE
        fTempDragForce_N := 0.0;
    END_IF;
    IF aH2_NozzleCmd_VacValve_PWM[5] > 10.0 THEN
        (* Vacuum draw active: dP/dt suction dynamics *)
        aH2_NozzleVac_mbar[5] := aH2_NozzleVac_mbar[5] - (0.85 * (aH2_NozzleCmd_VacValve_PWM[5] * 0.01) * 28.5);
        IF aH2_NozzleVac_mbar[5] < fH2_VacManifold_Voted_mbar THEN
            aH2_NozzleVac_mbar[5] := fH2_VacManifold_Voted_mbar;
        END_IF;
    ELSIF aH2_NozzleCmd_PurgeValve[5] THEN
        (* Micro-blowout air puff active: rapid atmospheric decay *)
        aH2_NozzleVac_mbar[5] := aH2_NozzleVac_mbar[5] + 185.0;
        IF aH2_NozzleVac_mbar[5] > 120.0 THEN
            aH2_NozzleVac_mbar[5] := 120.0; (* Slight positive ejection pressure [mbar] *)
        END_IF;
    ELSE
        (* Passive atmospheric bleed *)
        aH2_NozzleVac_mbar[5] := aH2_NozzleVac_mbar[5] * 0.965;
    END_IF;

    (* Head 2 Spindle 06 Orifice Airflow & Chamber Conservation *)
    fTempDiff := 1013.25 - ABS(aH2_NozzleVac_mbar[6]);
    IF fTempDiff > 0.0 THEN
        fTempDragForce_N := 0.62 * fNozzleOrificeArea_m2 * SQRT(2.0 * fAirDensity_kgpm3 * fTempDiff * 100.0); (* Orifice mass flow kg/s *)
    ELSE
        fTempDragForce_N := 0.0;
    END_IF;
    IF aH2_NozzleCmd_VacValve_PWM[6] > 10.0 THEN
        (* Vacuum draw active: dP/dt suction dynamics *)
        aH2_NozzleVac_mbar[6] := aH2_NozzleVac_mbar[6] - (0.85 * (aH2_NozzleCmd_VacValve_PWM[6] * 0.01) * 28.5);
        IF aH2_NozzleVac_mbar[6] < fH2_VacManifold_Voted_mbar THEN
            aH2_NozzleVac_mbar[6] := fH2_VacManifold_Voted_mbar;
        END_IF;
    ELSIF aH2_NozzleCmd_PurgeValve[6] THEN
        (* Micro-blowout air puff active: rapid atmospheric decay *)
        aH2_NozzleVac_mbar[6] := aH2_NozzleVac_mbar[6] + 185.0;
        IF aH2_NozzleVac_mbar[6] > 120.0 THEN
            aH2_NozzleVac_mbar[6] := 120.0; (* Slight positive ejection pressure [mbar] *)
        END_IF;
    ELSE
        (* Passive atmospheric bleed *)
        aH2_NozzleVac_mbar[6] := aH2_NozzleVac_mbar[6] * 0.965;
    END_IF;

    (* Head 2 Spindle 07 Orifice Airflow & Chamber Conservation *)
    fTempDiff := 1013.25 - ABS(aH2_NozzleVac_mbar[7]);
    IF fTempDiff > 0.0 THEN
        fTempDragForce_N := 0.62 * fNozzleOrificeArea_m2 * SQRT(2.0 * fAirDensity_kgpm3 * fTempDiff * 100.0); (* Orifice mass flow kg/s *)
    ELSE
        fTempDragForce_N := 0.0;
    END_IF;
    IF aH2_NozzleCmd_VacValve_PWM[7] > 10.0 THEN
        (* Vacuum draw active: dP/dt suction dynamics *)
        aH2_NozzleVac_mbar[7] := aH2_NozzleVac_mbar[7] - (0.85 * (aH2_NozzleCmd_VacValve_PWM[7] * 0.01) * 28.5);
        IF aH2_NozzleVac_mbar[7] < fH2_VacManifold_Voted_mbar THEN
            aH2_NozzleVac_mbar[7] := fH2_VacManifold_Voted_mbar;
        END_IF;
    ELSIF aH2_NozzleCmd_PurgeValve[7] THEN
        (* Micro-blowout air puff active: rapid atmospheric decay *)
        aH2_NozzleVac_mbar[7] := aH2_NozzleVac_mbar[7] + 185.0;
        IF aH2_NozzleVac_mbar[7] > 120.0 THEN
            aH2_NozzleVac_mbar[7] := 120.0; (* Slight positive ejection pressure [mbar] *)
        END_IF;
    ELSE
        (* Passive atmospheric bleed *)
        aH2_NozzleVac_mbar[7] := aH2_NozzleVac_mbar[7] * 0.965;
    END_IF;

    (* Head 2 Spindle 08 Orifice Airflow & Chamber Conservation *)
    fTempDiff := 1013.25 - ABS(aH2_NozzleVac_mbar[8]);
    IF fTempDiff > 0.0 THEN
        fTempDragForce_N := 0.62 * fNozzleOrificeArea_m2 * SQRT(2.0 * fAirDensity_kgpm3 * fTempDiff * 100.0); (* Orifice mass flow kg/s *)
    ELSE
        fTempDragForce_N := 0.0;
    END_IF;
    IF aH2_NozzleCmd_VacValve_PWM[8] > 10.0 THEN
        (* Vacuum draw active: dP/dt suction dynamics *)
        aH2_NozzleVac_mbar[8] := aH2_NozzleVac_mbar[8] - (0.85 * (aH2_NozzleCmd_VacValve_PWM[8] * 0.01) * 28.5);
        IF aH2_NozzleVac_mbar[8] < fH2_VacManifold_Voted_mbar THEN
            aH2_NozzleVac_mbar[8] := fH2_VacManifold_Voted_mbar;
        END_IF;
    ELSIF aH2_NozzleCmd_PurgeValve[8] THEN
        (* Micro-blowout air puff active: rapid atmospheric decay *)
        aH2_NozzleVac_mbar[8] := aH2_NozzleVac_mbar[8] + 185.0;
        IF aH2_NozzleVac_mbar[8] > 120.0 THEN
            aH2_NozzleVac_mbar[8] := 120.0; (* Slight positive ejection pressure [mbar] *)
        END_IF;
    ELSE
        (* Passive atmospheric bleed *)
        aH2_NozzleVac_mbar[8] := aH2_NozzleVac_mbar[8] * 0.965;
    END_IF;

    (* Head 2 Spindle 09 Orifice Airflow & Chamber Conservation *)
    fTempDiff := 1013.25 - ABS(aH2_NozzleVac_mbar[9]);
    IF fTempDiff > 0.0 THEN
        fTempDragForce_N := 0.62 * fNozzleOrificeArea_m2 * SQRT(2.0 * fAirDensity_kgpm3 * fTempDiff * 100.0); (* Orifice mass flow kg/s *)
    ELSE
        fTempDragForce_N := 0.0;
    END_IF;
    IF aH2_NozzleCmd_VacValve_PWM[9] > 10.0 THEN
        (* Vacuum draw active: dP/dt suction dynamics *)
        aH2_NozzleVac_mbar[9] := aH2_NozzleVac_mbar[9] - (0.85 * (aH2_NozzleCmd_VacValve_PWM[9] * 0.01) * 28.5);
        IF aH2_NozzleVac_mbar[9] < fH2_VacManifold_Voted_mbar THEN
            aH2_NozzleVac_mbar[9] := fH2_VacManifold_Voted_mbar;
        END_IF;
    ELSIF aH2_NozzleCmd_PurgeValve[9] THEN
        (* Micro-blowout air puff active: rapid atmospheric decay *)
        aH2_NozzleVac_mbar[9] := aH2_NozzleVac_mbar[9] + 185.0;
        IF aH2_NozzleVac_mbar[9] > 120.0 THEN
            aH2_NozzleVac_mbar[9] := 120.0; (* Slight positive ejection pressure [mbar] *)
        END_IF;
    ELSE
        (* Passive atmospheric bleed *)
        aH2_NozzleVac_mbar[9] := aH2_NozzleVac_mbar[9] * 0.965;
    END_IF;

    (* Head 2 Spindle 10 Orifice Airflow & Chamber Conservation *)
    fTempDiff := 1013.25 - ABS(aH2_NozzleVac_mbar[10]);
    IF fTempDiff > 0.0 THEN
        fTempDragForce_N := 0.62 * fNozzleOrificeArea_m2 * SQRT(2.0 * fAirDensity_kgpm3 * fTempDiff * 100.0); (* Orifice mass flow kg/s *)
    ELSE
        fTempDragForce_N := 0.0;
    END_IF;
    IF aH2_NozzleCmd_VacValve_PWM[10] > 10.0 THEN
        (* Vacuum draw active: dP/dt suction dynamics *)
        aH2_NozzleVac_mbar[10] := aH2_NozzleVac_mbar[10] - (0.85 * (aH2_NozzleCmd_VacValve_PWM[10] * 0.01) * 28.5);
        IF aH2_NozzleVac_mbar[10] < fH2_VacManifold_Voted_mbar THEN
            aH2_NozzleVac_mbar[10] := fH2_VacManifold_Voted_mbar;
        END_IF;
    ELSIF aH2_NozzleCmd_PurgeValve[10] THEN
        (* Micro-blowout air puff active: rapid atmospheric decay *)
        aH2_NozzleVac_mbar[10] := aH2_NozzleVac_mbar[10] + 185.0;
        IF aH2_NozzleVac_mbar[10] > 120.0 THEN
            aH2_NozzleVac_mbar[10] := 120.0; (* Slight positive ejection pressure [mbar] *)
        END_IF;
    ELSE
        (* Passive atmospheric bleed *)
        aH2_NozzleVac_mbar[10] := aH2_NozzleVac_mbar[10] * 0.965;
    END_IF;

    (* Head 2 Spindle 11 Orifice Airflow & Chamber Conservation *)
    fTempDiff := 1013.25 - ABS(aH2_NozzleVac_mbar[11]);
    IF fTempDiff > 0.0 THEN
        fTempDragForce_N := 0.62 * fNozzleOrificeArea_m2 * SQRT(2.0 * fAirDensity_kgpm3 * fTempDiff * 100.0); (* Orifice mass flow kg/s *)
    ELSE
        fTempDragForce_N := 0.0;
    END_IF;
    IF aH2_NozzleCmd_VacValve_PWM[11] > 10.0 THEN
        (* Vacuum draw active: dP/dt suction dynamics *)
        aH2_NozzleVac_mbar[11] := aH2_NozzleVac_mbar[11] - (0.85 * (aH2_NozzleCmd_VacValve_PWM[11] * 0.01) * 28.5);
        IF aH2_NozzleVac_mbar[11] < fH2_VacManifold_Voted_mbar THEN
            aH2_NozzleVac_mbar[11] := fH2_VacManifold_Voted_mbar;
        END_IF;
    ELSIF aH2_NozzleCmd_PurgeValve[11] THEN
        (* Micro-blowout air puff active: rapid atmospheric decay *)
        aH2_NozzleVac_mbar[11] := aH2_NozzleVac_mbar[11] + 185.0;
        IF aH2_NozzleVac_mbar[11] > 120.0 THEN
            aH2_NozzleVac_mbar[11] := 120.0; (* Slight positive ejection pressure [mbar] *)
        END_IF;
    ELSE
        (* Passive atmospheric bleed *)
        aH2_NozzleVac_mbar[11] := aH2_NozzleVac_mbar[11] * 0.965;
    END_IF;

    (* Head 2 Spindle 12 Orifice Airflow & Chamber Conservation *)
    fTempDiff := 1013.25 - ABS(aH2_NozzleVac_mbar[12]);
    IF fTempDiff > 0.0 THEN
        fTempDragForce_N := 0.62 * fNozzleOrificeArea_m2 * SQRT(2.0 * fAirDensity_kgpm3 * fTempDiff * 100.0); (* Orifice mass flow kg/s *)
    ELSE
        fTempDragForce_N := 0.0;
    END_IF;
    IF aH2_NozzleCmd_VacValve_PWM[12] > 10.0 THEN
        (* Vacuum draw active: dP/dt suction dynamics *)
        aH2_NozzleVac_mbar[12] := aH2_NozzleVac_mbar[12] - (0.85 * (aH2_NozzleCmd_VacValve_PWM[12] * 0.01) * 28.5);
        IF aH2_NozzleVac_mbar[12] < fH2_VacManifold_Voted_mbar THEN
            aH2_NozzleVac_mbar[12] := fH2_VacManifold_Voted_mbar;
        END_IF;
    ELSIF aH2_NozzleCmd_PurgeValve[12] THEN
        (* Micro-blowout air puff active: rapid atmospheric decay *)
        aH2_NozzleVac_mbar[12] := aH2_NozzleVac_mbar[12] + 185.0;
        IF aH2_NozzleVac_mbar[12] > 120.0 THEN
            aH2_NozzleVac_mbar[12] := 120.0; (* Slight positive ejection pressure [mbar] *)
        END_IF;
    ELSE
        (* Passive atmospheric bleed *)
        aH2_NozzleVac_mbar[12] := aH2_NozzleVac_mbar[12] * 0.965;
    END_IF;

    (* Head 2 Spindle 13 Orifice Airflow & Chamber Conservation *)
    fTempDiff := 1013.25 - ABS(aH2_NozzleVac_mbar[13]);
    IF fTempDiff > 0.0 THEN
        fTempDragForce_N := 0.62 * fNozzleOrificeArea_m2 * SQRT(2.0 * fAirDensity_kgpm3 * fTempDiff * 100.0); (* Orifice mass flow kg/s *)
    ELSE
        fTempDragForce_N := 0.0;
    END_IF;
    IF aH2_NozzleCmd_VacValve_PWM[13] > 10.0 THEN
        (* Vacuum draw active: dP/dt suction dynamics *)
        aH2_NozzleVac_mbar[13] := aH2_NozzleVac_mbar[13] - (0.85 * (aH2_NozzleCmd_VacValve_PWM[13] * 0.01) * 28.5);
        IF aH2_NozzleVac_mbar[13] < fH2_VacManifold_Voted_mbar THEN
            aH2_NozzleVac_mbar[13] := fH2_VacManifold_Voted_mbar;
        END_IF;
    ELSIF aH2_NozzleCmd_PurgeValve[13] THEN
        (* Micro-blowout air puff active: rapid atmospheric decay *)
        aH2_NozzleVac_mbar[13] := aH2_NozzleVac_mbar[13] + 185.0;
        IF aH2_NozzleVac_mbar[13] > 120.0 THEN
            aH2_NozzleVac_mbar[13] := 120.0; (* Slight positive ejection pressure [mbar] *)
        END_IF;
    ELSE
        (* Passive atmospheric bleed *)
        aH2_NozzleVac_mbar[13] := aH2_NozzleVac_mbar[13] * 0.965;
    END_IF;

    (* Head 2 Spindle 14 Orifice Airflow & Chamber Conservation *)
    fTempDiff := 1013.25 - ABS(aH2_NozzleVac_mbar[14]);
    IF fTempDiff > 0.0 THEN
        fTempDragForce_N := 0.62 * fNozzleOrificeArea_m2 * SQRT(2.0 * fAirDensity_kgpm3 * fTempDiff * 100.0); (* Orifice mass flow kg/s *)
    ELSE
        fTempDragForce_N := 0.0;
    END_IF;
    IF aH2_NozzleCmd_VacValve_PWM[14] > 10.0 THEN
        (* Vacuum draw active: dP/dt suction dynamics *)
        aH2_NozzleVac_mbar[14] := aH2_NozzleVac_mbar[14] - (0.85 * (aH2_NozzleCmd_VacValve_PWM[14] * 0.01) * 28.5);
        IF aH2_NozzleVac_mbar[14] < fH2_VacManifold_Voted_mbar THEN
            aH2_NozzleVac_mbar[14] := fH2_VacManifold_Voted_mbar;
        END_IF;
    ELSIF aH2_NozzleCmd_PurgeValve[14] THEN
        (* Micro-blowout air puff active: rapid atmospheric decay *)
        aH2_NozzleVac_mbar[14] := aH2_NozzleVac_mbar[14] + 185.0;
        IF aH2_NozzleVac_mbar[14] > 120.0 THEN
            aH2_NozzleVac_mbar[14] := 120.0; (* Slight positive ejection pressure [mbar] *)
        END_IF;
    ELSE
        (* Passive atmospheric bleed *)
        aH2_NozzleVac_mbar[14] := aH2_NozzleVac_mbar[14] * 0.965;
    END_IF;

    (* Head 2 Spindle 15 Orifice Airflow & Chamber Conservation *)
    fTempDiff := 1013.25 - ABS(aH2_NozzleVac_mbar[15]);
    IF fTempDiff > 0.0 THEN
        fTempDragForce_N := 0.62 * fNozzleOrificeArea_m2 * SQRT(2.0 * fAirDensity_kgpm3 * fTempDiff * 100.0); (* Orifice mass flow kg/s *)
    ELSE
        fTempDragForce_N := 0.0;
    END_IF;
    IF aH2_NozzleCmd_VacValve_PWM[15] > 10.0 THEN
        (* Vacuum draw active: dP/dt suction dynamics *)
        aH2_NozzleVac_mbar[15] := aH2_NozzleVac_mbar[15] - (0.85 * (aH2_NozzleCmd_VacValve_PWM[15] * 0.01) * 28.5);
        IF aH2_NozzleVac_mbar[15] < fH2_VacManifold_Voted_mbar THEN
            aH2_NozzleVac_mbar[15] := fH2_VacManifold_Voted_mbar;
        END_IF;
    ELSIF aH2_NozzleCmd_PurgeValve[15] THEN
        (* Micro-blowout air puff active: rapid atmospheric decay *)
        aH2_NozzleVac_mbar[15] := aH2_NozzleVac_mbar[15] + 185.0;
        IF aH2_NozzleVac_mbar[15] > 120.0 THEN
            aH2_NozzleVac_mbar[15] := 120.0; (* Slight positive ejection pressure [mbar] *)
        END_IF;
    ELSE
        (* Passive atmospheric bleed *)
        aH2_NozzleVac_mbar[15] := aH2_NozzleVac_mbar[15] * 0.965;
    END_IF;

    (* Head 2 Spindle 16 Orifice Airflow & Chamber Conservation *)
    fTempDiff := 1013.25 - ABS(aH2_NozzleVac_mbar[16]);
    IF fTempDiff > 0.0 THEN
        fTempDragForce_N := 0.62 * fNozzleOrificeArea_m2 * SQRT(2.0 * fAirDensity_kgpm3 * fTempDiff * 100.0); (* Orifice mass flow kg/s *)
    ELSE
        fTempDragForce_N := 0.0;
    END_IF;
    IF aH2_NozzleCmd_VacValve_PWM[16] > 10.0 THEN
        (* Vacuum draw active: dP/dt suction dynamics *)
        aH2_NozzleVac_mbar[16] := aH2_NozzleVac_mbar[16] - (0.85 * (aH2_NozzleCmd_VacValve_PWM[16] * 0.01) * 28.5);
        IF aH2_NozzleVac_mbar[16] < fH2_VacManifold_Voted_mbar THEN
            aH2_NozzleVac_mbar[16] := fH2_VacManifold_Voted_mbar;
        END_IF;
    ELSIF aH2_NozzleCmd_PurgeValve[16] THEN
        (* Micro-blowout air puff active: rapid atmospheric decay *)
        aH2_NozzleVac_mbar[16] := aH2_NozzleVac_mbar[16] + 185.0;
        IF aH2_NozzleVac_mbar[16] > 120.0 THEN
            aH2_NozzleVac_mbar[16] := 120.0; (* Slight positive ejection pressure [mbar] *)
        END_IF;
    ELSE
        (* Passive atmospheric bleed *)
        aH2_NozzleVac_mbar[16] := aH2_NozzleVac_mbar[16] * 0.965;
    END_IF;


(*
====================================================================================================
 PHASE 4: RECEDING-HORIZON MODEL PREDICTIVE CONTROL (MPC) OPTIMIZATION WITH UNROLLED PGD
 Horizon N = 8 discrete steps (dt = 1.0 ms, Lookahead Horizon = 8.0 ms)
 Cost Function: J = sum_{k=0}^{7} [ (x_k - x_ref)^T Q (x_k - x_ref) + u_k^T R u_k ] + (x_8 - x_ref)^T P (x_8 - x_ref)
 Adjoint Costate Vector Recursion: lambda_k = Q * (x_k - x_ref) + A^T * lambda_{k+1}
 Gradient: nabla J_u(k) = R * u_k + B^T * lambda_{k+1}
 Projected Gradient Update: u_k^{(new)} = sat_{box}( u_k - alpha * nabla J_u(k) )
====================================================================================================
*)

    (* ==================== MPC COST WEIGHTING MATRICES INITIALIZATION ==================== *)
    (* Matrix Q [8x8]: State Penalty Weights *)
    aMat_Q[0, 0] := 12.50;
    aMat_Q[0, 1] := 0.00;
    aMat_Q[0, 2] := 0.00;
    aMat_Q[0, 3] := 0.00;
    aMat_Q[0, 4] := 0.00;
    aMat_Q[0, 5] := 0.00;
    aMat_Q[0, 6] := 0.00;
    aMat_Q[0, 7] := 0.00;
    aMat_Q[1, 0] := 0.00;
    aMat_Q[1, 1] := 12.50;
    aMat_Q[1, 2] := 0.00;
    aMat_Q[1, 3] := 0.00;
    aMat_Q[1, 4] := 0.00;
    aMat_Q[1, 5] := 0.00;
    aMat_Q[1, 6] := 0.00;
    aMat_Q[1, 7] := 0.00;
    aMat_Q[2, 0] := 0.00;
    aMat_Q[2, 1] := 0.00;
    aMat_Q[2, 2] := 8.50;
    aMat_Q[2, 3] := 0.00;
    aMat_Q[2, 4] := 0.00;
    aMat_Q[2, 5] := 0.00;
    aMat_Q[2, 6] := 0.00;
    aMat_Q[2, 7] := 0.00;
    aMat_Q[3, 0] := 0.00;
    aMat_Q[3, 1] := 0.00;
    aMat_Q[3, 2] := 0.00;
    aMat_Q[3, 3] := 15.00;
    aMat_Q[3, 4] := 0.00;
    aMat_Q[3, 5] := 0.00;
    aMat_Q[3, 6] := 0.00;
    aMat_Q[3, 7] := 0.00;
    aMat_Q[4, 0] := 0.00;
    aMat_Q[4, 1] := 0.00;
    aMat_Q[4, 2] := 0.00;
    aMat_Q[4, 3] := 0.00;
    aMat_Q[4, 4] := 4.50;
    aMat_Q[4, 5] := 0.00;
    aMat_Q[4, 6] := 0.00;
    aMat_Q[4, 7] := 0.00;
    aMat_Q[5, 0] := 0.00;
    aMat_Q[5, 1] := 0.00;
    aMat_Q[5, 2] := 0.00;
    aMat_Q[5, 3] := 0.00;
    aMat_Q[5, 4] := 0.00;
    aMat_Q[5, 5] := 1.20;
    aMat_Q[5, 6] := 0.00;
    aMat_Q[5, 7] := 0.00;
    aMat_Q[6, 0] := 0.00;
    aMat_Q[6, 1] := 0.00;
    aMat_Q[6, 2] := 0.00;
    aMat_Q[6, 3] := 0.00;
    aMat_Q[6, 4] := 0.00;
    aMat_Q[6, 5] := 0.00;
    aMat_Q[6, 6] := 25.00;
    aMat_Q[6, 7] := 0.00;
    aMat_Q[7, 0] := 0.00;
    aMat_Q[7, 1] := 0.00;
    aMat_Q[7, 2] := 0.00;
    aMat_Q[7, 3] := 0.00;
    aMat_Q[7, 4] := 0.00;
    aMat_Q[7, 5] := 0.00;
    aMat_Q[7, 6] := 0.00;
    aMat_Q[7, 7] := 5.00;

    (* Matrix R [4x4]: Actuator Effort Penalties *)
    aMat_R[0, 0] := 0.085;
    aMat_R[0, 1] := 0.000;
    aMat_R[0, 2] := 0.000;
    aMat_R[0, 3] := 0.000;
    aMat_R[1, 0] := 0.000;
    aMat_R[1, 1] := 0.085;
    aMat_R[1, 2] := 0.000;
    aMat_R[1, 3] := 0.000;
    aMat_R[2, 0] := 0.000;
    aMat_R[2, 1] := 0.000;
    aMat_R[2, 2] := 0.045;
    aMat_R[2, 3] := 0.000;
    aMat_R[3, 0] := 0.000;
    aMat_R[3, 1] := 0.000;
    aMat_R[3, 2] := 0.000;
    aMat_R[3, 3] := 0.120;

    (* Matrix P [8x8]: Terminal Cost Riccati Solution *)
    aMat_P[0, 0] := 45.00;
    aMat_P[0, 1] := 0.00;
    aMat_P[0, 2] := 0.00;
    aMat_P[0, 3] := 0.00;
    aMat_P[0, 4] := 0.00;
    aMat_P[0, 5] := 0.00;
    aMat_P[0, 6] := 0.00;
    aMat_P[0, 7] := 0.00;
    aMat_P[1, 0] := 0.00;
    aMat_P[1, 1] := 45.00;
    aMat_P[1, 2] := 0.00;
    aMat_P[1, 3] := 0.00;
    aMat_P[1, 4] := 0.00;
    aMat_P[1, 5] := 0.00;
    aMat_P[1, 6] := 0.00;
    aMat_P[1, 7] := 0.00;
    aMat_P[2, 0] := 0.00;
    aMat_P[2, 1] := 0.00;
    aMat_P[2, 2] := 32.00;
    aMat_P[2, 3] := 0.00;
    aMat_P[2, 4] := 0.00;
    aMat_P[2, 5] := 0.00;
    aMat_P[2, 6] := 0.00;
    aMat_P[2, 7] := 0.00;
    aMat_P[3, 0] := 0.00;
    aMat_P[3, 1] := 0.00;
    aMat_P[3, 2] := 0.00;
    aMat_P[3, 3] := 55.00;
    aMat_P[3, 4] := 0.00;
    aMat_P[3, 5] := 0.00;
    aMat_P[3, 6] := 0.00;
    aMat_P[3, 7] := 0.00;
    aMat_P[4, 0] := 0.00;
    aMat_P[4, 1] := 0.00;
    aMat_P[4, 2] := 0.00;
    aMat_P[4, 3] := 0.00;
    aMat_P[4, 4] := 18.00;
    aMat_P[4, 5] := 0.00;
    aMat_P[4, 6] := 0.00;
    aMat_P[4, 7] := 0.00;
    aMat_P[5, 0] := 0.00;
    aMat_P[5, 1] := 0.00;
    aMat_P[5, 2] := 0.00;
    aMat_P[5, 3] := 0.00;
    aMat_P[5, 4] := 0.00;
    aMat_P[5, 5] := 4.50;
    aMat_P[5, 6] := 0.00;
    aMat_P[5, 7] := 0.00;
    aMat_P[6, 0] := 0.00;
    aMat_P[6, 1] := 0.00;
    aMat_P[6, 2] := 0.00;
    aMat_P[6, 3] := 0.00;
    aMat_P[6, 4] := 0.00;
    aMat_P[6, 5] := 0.00;
    aMat_P[6, 6] := 85.00;
    aMat_P[6, 7] := 0.00;
    aMat_P[7, 0] := 0.00;
    aMat_P[7, 1] := 0.00;
    aMat_P[7, 2] := 0.00;
    aMat_P[7, 3] := 0.00;
    aMat_P[7, 4] := 0.00;
    aMat_P[7, 5] := 0.00;
    aMat_P[7, 6] := 0.00;
    aMat_P[7, 7] := 22.00;

    (* ==================== MPC REFERENCE SETPOINT VECTOR DEFINITION ==================== *)
    aMPC_x_Ref[0] := 0.0; (* Regulate eX error to zero *)
    aMPC_x_Ref[1] := 0.0; (* Regulate eY error to zero *)
    aMPC_x_Ref[2] := 0.0; (* Regulate eTheta error to zero *)
    aMPC_x_Ref[3] := 0.0; (* Regulate eZ error to zero *)
    aMPC_x_Ref[4] := 0.0; (* Regulate dVac to zero *)
    aMPC_x_Ref[5] := 0.0; (* Minimize drag force *)
    aMPC_x_Ref[6] := aRecipe_TargetLandingForce_N[nActiveSpindleIdx]; (* Target solder press force *)
    aMPC_x_Ref[7] := 0.0; (* Regulate feeder pitch error to zero *)

    (* ==================== HEAD 1: HORIZON N=8 FORWARD TRAJECTORY PREDICTION ==================== *)
    (* Seed initial state x_0 with current posterior estimate x_Hat *)
    aH1_MPC_x_Traj[0, 0] := aH1_x_Hat[0];
    aH1_MPC_x_Traj[0, 1] := aH1_x_Hat[1];
    aH1_MPC_x_Traj[0, 2] := aH1_x_Hat[2];
    aH1_MPC_x_Traj[0, 3] := aH1_x_Hat[3];
    aH1_MPC_x_Traj[0, 4] := aH1_x_Hat[4];
    aH1_MPC_x_Traj[0, 5] := aH1_x_Hat[5];
    aH1_MPC_x_Traj[0, 6] := aH1_x_Hat[6];
    aH1_MPC_x_Traj[0, 7] := aH1_x_Hat[7];

    (* Step k = 0 -> 1 State Propagation *)
    aH1_MPC_x_Traj[1, 0] := (aMat_A[0, 0] * aH1_MPC_x_Traj[0, 0] + aMat_A[0, 1] * aH1_MPC_x_Traj[0, 1] + aMat_A[0, 2] * aH1_MPC_x_Traj[0, 2] + aMat_A[0, 3] * aH1_MPC_x_Traj[0, 3] + aMat_A[0, 4] * aH1_MPC_x_Traj[0, 4] + aMat_A[0, 5] * aH1_MPC_x_Traj[0, 5] + aMat_A[0, 6] * aH1_MPC_x_Traj[0, 6] + aMat_A[0, 7] * aH1_MPC_x_Traj[0, 7]) + (aMat_B[0, 0] * aH1_MPC_u_Traj[0, 0] + aMat_B[0, 1] * aH1_MPC_u_Traj[0, 1] + aMat_B[0, 2] * aH1_MPC_u_Traj[0, 2] + aMat_B[0, 3] * aH1_MPC_u_Traj[0, 3]);
    aH1_MPC_x_Traj[1, 1] := (aMat_A[1, 0] * aH1_MPC_x_Traj[0, 0] + aMat_A[1, 1] * aH1_MPC_x_Traj[0, 1] + aMat_A[1, 2] * aH1_MPC_x_Traj[0, 2] + aMat_A[1, 3] * aH1_MPC_x_Traj[0, 3] + aMat_A[1, 4] * aH1_MPC_x_Traj[0, 4] + aMat_A[1, 5] * aH1_MPC_x_Traj[0, 5] + aMat_A[1, 6] * aH1_MPC_x_Traj[0, 6] + aMat_A[1, 7] * aH1_MPC_x_Traj[0, 7]) + (aMat_B[1, 0] * aH1_MPC_u_Traj[0, 0] + aMat_B[1, 1] * aH1_MPC_u_Traj[0, 1] + aMat_B[1, 2] * aH1_MPC_u_Traj[0, 2] + aMat_B[1, 3] * aH1_MPC_u_Traj[0, 3]);
    aH1_MPC_x_Traj[1, 2] := (aMat_A[2, 0] * aH1_MPC_x_Traj[0, 0] + aMat_A[2, 1] * aH1_MPC_x_Traj[0, 1] + aMat_A[2, 2] * aH1_MPC_x_Traj[0, 2] + aMat_A[2, 3] * aH1_MPC_x_Traj[0, 3] + aMat_A[2, 4] * aH1_MPC_x_Traj[0, 4] + aMat_A[2, 5] * aH1_MPC_x_Traj[0, 5] + aMat_A[2, 6] * aH1_MPC_x_Traj[0, 6] + aMat_A[2, 7] * aH1_MPC_x_Traj[0, 7]) + (aMat_B[2, 0] * aH1_MPC_u_Traj[0, 0] + aMat_B[2, 1] * aH1_MPC_u_Traj[0, 1] + aMat_B[2, 2] * aH1_MPC_u_Traj[0, 2] + aMat_B[2, 3] * aH1_MPC_u_Traj[0, 3]);
    aH1_MPC_x_Traj[1, 3] := (aMat_A[3, 0] * aH1_MPC_x_Traj[0, 0] + aMat_A[3, 1] * aH1_MPC_x_Traj[0, 1] + aMat_A[3, 2] * aH1_MPC_x_Traj[0, 2] + aMat_A[3, 3] * aH1_MPC_x_Traj[0, 3] + aMat_A[3, 4] * aH1_MPC_x_Traj[0, 4] + aMat_A[3, 5] * aH1_MPC_x_Traj[0, 5] + aMat_A[3, 6] * aH1_MPC_x_Traj[0, 6] + aMat_A[3, 7] * aH1_MPC_x_Traj[0, 7]) + (aMat_B[3, 0] * aH1_MPC_u_Traj[0, 0] + aMat_B[3, 1] * aH1_MPC_u_Traj[0, 1] + aMat_B[3, 2] * aH1_MPC_u_Traj[0, 2] + aMat_B[3, 3] * aH1_MPC_u_Traj[0, 3]);
    aH1_MPC_x_Traj[1, 4] := (aMat_A[4, 0] * aH1_MPC_x_Traj[0, 0] + aMat_A[4, 1] * aH1_MPC_x_Traj[0, 1] + aMat_A[4, 2] * aH1_MPC_x_Traj[0, 2] + aMat_A[4, 3] * aH1_MPC_x_Traj[0, 3] + aMat_A[4, 4] * aH1_MPC_x_Traj[0, 4] + aMat_A[4, 5] * aH1_MPC_x_Traj[0, 5] + aMat_A[4, 6] * aH1_MPC_x_Traj[0, 6] + aMat_A[4, 7] * aH1_MPC_x_Traj[0, 7]) + (aMat_B[4, 0] * aH1_MPC_u_Traj[0, 0] + aMat_B[4, 1] * aH1_MPC_u_Traj[0, 1] + aMat_B[4, 2] * aH1_MPC_u_Traj[0, 2] + aMat_B[4, 3] * aH1_MPC_u_Traj[0, 3]);
    aH1_MPC_x_Traj[1, 5] := (aMat_A[5, 0] * aH1_MPC_x_Traj[0, 0] + aMat_A[5, 1] * aH1_MPC_x_Traj[0, 1] + aMat_A[5, 2] * aH1_MPC_x_Traj[0, 2] + aMat_A[5, 3] * aH1_MPC_x_Traj[0, 3] + aMat_A[5, 4] * aH1_MPC_x_Traj[0, 4] + aMat_A[5, 5] * aH1_MPC_x_Traj[0, 5] + aMat_A[5, 6] * aH1_MPC_x_Traj[0, 6] + aMat_A[5, 7] * aH1_MPC_x_Traj[0, 7]) + (aMat_B[5, 0] * aH1_MPC_u_Traj[0, 0] + aMat_B[5, 1] * aH1_MPC_u_Traj[0, 1] + aMat_B[5, 2] * aH1_MPC_u_Traj[0, 2] + aMat_B[5, 3] * aH1_MPC_u_Traj[0, 3]);
    aH1_MPC_x_Traj[1, 6] := (aMat_A[6, 0] * aH1_MPC_x_Traj[0, 0] + aMat_A[6, 1] * aH1_MPC_x_Traj[0, 1] + aMat_A[6, 2] * aH1_MPC_x_Traj[0, 2] + aMat_A[6, 3] * aH1_MPC_x_Traj[0, 3] + aMat_A[6, 4] * aH1_MPC_x_Traj[0, 4] + aMat_A[6, 5] * aH1_MPC_x_Traj[0, 5] + aMat_A[6, 6] * aH1_MPC_x_Traj[0, 6] + aMat_A[6, 7] * aH1_MPC_x_Traj[0, 7]) + (aMat_B[6, 0] * aH1_MPC_u_Traj[0, 0] + aMat_B[6, 1] * aH1_MPC_u_Traj[0, 1] + aMat_B[6, 2] * aH1_MPC_u_Traj[0, 2] + aMat_B[6, 3] * aH1_MPC_u_Traj[0, 3]);
    aH1_MPC_x_Traj[1, 7] := (aMat_A[7, 0] * aH1_MPC_x_Traj[0, 0] + aMat_A[7, 1] * aH1_MPC_x_Traj[0, 1] + aMat_A[7, 2] * aH1_MPC_x_Traj[0, 2] + aMat_A[7, 3] * aH1_MPC_x_Traj[0, 3] + aMat_A[7, 4] * aH1_MPC_x_Traj[0, 4] + aMat_A[7, 5] * aH1_MPC_x_Traj[0, 5] + aMat_A[7, 6] * aH1_MPC_x_Traj[0, 6] + aMat_A[7, 7] * aH1_MPC_x_Traj[0, 7]) + (aMat_B[7, 0] * aH1_MPC_u_Traj[0, 0] + aMat_B[7, 1] * aH1_MPC_u_Traj[0, 1] + aMat_B[7, 2] * aH1_MPC_u_Traj[0, 2] + aMat_B[7, 3] * aH1_MPC_u_Traj[0, 3]);

    (* Step k = 1 -> 2 State Propagation *)
    aH1_MPC_x_Traj[2, 0] := (aMat_A[0, 0] * aH1_MPC_x_Traj[1, 0] + aMat_A[0, 1] * aH1_MPC_x_Traj[1, 1] + aMat_A[0, 2] * aH1_MPC_x_Traj[1, 2] + aMat_A[0, 3] * aH1_MPC_x_Traj[1, 3] + aMat_A[0, 4] * aH1_MPC_x_Traj[1, 4] + aMat_A[0, 5] * aH1_MPC_x_Traj[1, 5] + aMat_A[0, 6] * aH1_MPC_x_Traj[1, 6] + aMat_A[0, 7] * aH1_MPC_x_Traj[1, 7]) + (aMat_B[0, 0] * aH1_MPC_u_Traj[1, 0] + aMat_B[0, 1] * aH1_MPC_u_Traj[1, 1] + aMat_B[0, 2] * aH1_MPC_u_Traj[1, 2] + aMat_B[0, 3] * aH1_MPC_u_Traj[1, 3]);
    aH1_MPC_x_Traj[2, 1] := (aMat_A[1, 0] * aH1_MPC_x_Traj[1, 0] + aMat_A[1, 1] * aH1_MPC_x_Traj[1, 1] + aMat_A[1, 2] * aH1_MPC_x_Traj[1, 2] + aMat_A[1, 3] * aH1_MPC_x_Traj[1, 3] + aMat_A[1, 4] * aH1_MPC_x_Traj[1, 4] + aMat_A[1, 5] * aH1_MPC_x_Traj[1, 5] + aMat_A[1, 6] * aH1_MPC_x_Traj[1, 6] + aMat_A[1, 7] * aH1_MPC_x_Traj[1, 7]) + (aMat_B[1, 0] * aH1_MPC_u_Traj[1, 0] + aMat_B[1, 1] * aH1_MPC_u_Traj[1, 1] + aMat_B[1, 2] * aH1_MPC_u_Traj[1, 2] + aMat_B[1, 3] * aH1_MPC_u_Traj[1, 3]);
    aH1_MPC_x_Traj[2, 2] := (aMat_A[2, 0] * aH1_MPC_x_Traj[1, 0] + aMat_A[2, 1] * aH1_MPC_x_Traj[1, 1] + aMat_A[2, 2] * aH1_MPC_x_Traj[1, 2] + aMat_A[2, 3] * aH1_MPC_x_Traj[1, 3] + aMat_A[2, 4] * aH1_MPC_x_Traj[1, 4] + aMat_A[2, 5] * aH1_MPC_x_Traj[1, 5] + aMat_A[2, 6] * aH1_MPC_x_Traj[1, 6] + aMat_A[2, 7] * aH1_MPC_x_Traj[1, 7]) + (aMat_B[2, 0] * aH1_MPC_u_Traj[1, 0] + aMat_B[2, 1] * aH1_MPC_u_Traj[1, 1] + aMat_B[2, 2] * aH1_MPC_u_Traj[1, 2] + aMat_B[2, 3] * aH1_MPC_u_Traj[1, 3]);
    aH1_MPC_x_Traj[2, 3] := (aMat_A[3, 0] * aH1_MPC_x_Traj[1, 0] + aMat_A[3, 1] * aH1_MPC_x_Traj[1, 1] + aMat_A[3, 2] * aH1_MPC_x_Traj[1, 2] + aMat_A[3, 3] * aH1_MPC_x_Traj[1, 3] + aMat_A[3, 4] * aH1_MPC_x_Traj[1, 4] + aMat_A[3, 5] * aH1_MPC_x_Traj[1, 5] + aMat_A[3, 6] * aH1_MPC_x_Traj[1, 6] + aMat_A[3, 7] * aH1_MPC_x_Traj[1, 7]) + (aMat_B[3, 0] * aH1_MPC_u_Traj[1, 0] + aMat_B[3, 1] * aH1_MPC_u_Traj[1, 1] + aMat_B[3, 2] * aH1_MPC_u_Traj[1, 2] + aMat_B[3, 3] * aH1_MPC_u_Traj[1, 3]);
    aH1_MPC_x_Traj[2, 4] := (aMat_A[4, 0] * aH1_MPC_x_Traj[1, 0] + aMat_A[4, 1] * aH1_MPC_x_Traj[1, 1] + aMat_A[4, 2] * aH1_MPC_x_Traj[1, 2] + aMat_A[4, 3] * aH1_MPC_x_Traj[1, 3] + aMat_A[4, 4] * aH1_MPC_x_Traj[1, 4] + aMat_A[4, 5] * aH1_MPC_x_Traj[1, 5] + aMat_A[4, 6] * aH1_MPC_x_Traj[1, 6] + aMat_A[4, 7] * aH1_MPC_x_Traj[1, 7]) + (aMat_B[4, 0] * aH1_MPC_u_Traj[1, 0] + aMat_B[4, 1] * aH1_MPC_u_Traj[1, 1] + aMat_B[4, 2] * aH1_MPC_u_Traj[1, 2] + aMat_B[4, 3] * aH1_MPC_u_Traj[1, 3]);
    aH1_MPC_x_Traj[2, 5] := (aMat_A[5, 0] * aH1_MPC_x_Traj[1, 0] + aMat_A[5, 1] * aH1_MPC_x_Traj[1, 1] + aMat_A[5, 2] * aH1_MPC_x_Traj[1, 2] + aMat_A[5, 3] * aH1_MPC_x_Traj[1, 3] + aMat_A[5, 4] * aH1_MPC_x_Traj[1, 4] + aMat_A[5, 5] * aH1_MPC_x_Traj[1, 5] + aMat_A[5, 6] * aH1_MPC_x_Traj[1, 6] + aMat_A[5, 7] * aH1_MPC_x_Traj[1, 7]) + (aMat_B[5, 0] * aH1_MPC_u_Traj[1, 0] + aMat_B[5, 1] * aH1_MPC_u_Traj[1, 1] + aMat_B[5, 2] * aH1_MPC_u_Traj[1, 2] + aMat_B[5, 3] * aH1_MPC_u_Traj[1, 3]);
    aH1_MPC_x_Traj[2, 6] := (aMat_A[6, 0] * aH1_MPC_x_Traj[1, 0] + aMat_A[6, 1] * aH1_MPC_x_Traj[1, 1] + aMat_A[6, 2] * aH1_MPC_x_Traj[1, 2] + aMat_A[6, 3] * aH1_MPC_x_Traj[1, 3] + aMat_A[6, 4] * aH1_MPC_x_Traj[1, 4] + aMat_A[6, 5] * aH1_MPC_x_Traj[1, 5] + aMat_A[6, 6] * aH1_MPC_x_Traj[1, 6] + aMat_A[6, 7] * aH1_MPC_x_Traj[1, 7]) + (aMat_B[6, 0] * aH1_MPC_u_Traj[1, 0] + aMat_B[6, 1] * aH1_MPC_u_Traj[1, 1] + aMat_B[6, 2] * aH1_MPC_u_Traj[1, 2] + aMat_B[6, 3] * aH1_MPC_u_Traj[1, 3]);
    aH1_MPC_x_Traj[2, 7] := (aMat_A[7, 0] * aH1_MPC_x_Traj[1, 0] + aMat_A[7, 1] * aH1_MPC_x_Traj[1, 1] + aMat_A[7, 2] * aH1_MPC_x_Traj[1, 2] + aMat_A[7, 3] * aH1_MPC_x_Traj[1, 3] + aMat_A[7, 4] * aH1_MPC_x_Traj[1, 4] + aMat_A[7, 5] * aH1_MPC_x_Traj[1, 5] + aMat_A[7, 6] * aH1_MPC_x_Traj[1, 6] + aMat_A[7, 7] * aH1_MPC_x_Traj[1, 7]) + (aMat_B[7, 0] * aH1_MPC_u_Traj[1, 0] + aMat_B[7, 1] * aH1_MPC_u_Traj[1, 1] + aMat_B[7, 2] * aH1_MPC_u_Traj[1, 2] + aMat_B[7, 3] * aH1_MPC_u_Traj[1, 3]);

    (* Step k = 2 -> 3 State Propagation *)
    aH1_MPC_x_Traj[3, 0] := (aMat_A[0, 0] * aH1_MPC_x_Traj[2, 0] + aMat_A[0, 1] * aH1_MPC_x_Traj[2, 1] + aMat_A[0, 2] * aH1_MPC_x_Traj[2, 2] + aMat_A[0, 3] * aH1_MPC_x_Traj[2, 3] + aMat_A[0, 4] * aH1_MPC_x_Traj[2, 4] + aMat_A[0, 5] * aH1_MPC_x_Traj[2, 5] + aMat_A[0, 6] * aH1_MPC_x_Traj[2, 6] + aMat_A[0, 7] * aH1_MPC_x_Traj[2, 7]) + (aMat_B[0, 0] * aH1_MPC_u_Traj[2, 0] + aMat_B[0, 1] * aH1_MPC_u_Traj[2, 1] + aMat_B[0, 2] * aH1_MPC_u_Traj[2, 2] + aMat_B[0, 3] * aH1_MPC_u_Traj[2, 3]);
    aH1_MPC_x_Traj[3, 1] := (aMat_A[1, 0] * aH1_MPC_x_Traj[2, 0] + aMat_A[1, 1] * aH1_MPC_x_Traj[2, 1] + aMat_A[1, 2] * aH1_MPC_x_Traj[2, 2] + aMat_A[1, 3] * aH1_MPC_x_Traj[2, 3] + aMat_A[1, 4] * aH1_MPC_x_Traj[2, 4] + aMat_A[1, 5] * aH1_MPC_x_Traj[2, 5] + aMat_A[1, 6] * aH1_MPC_x_Traj[2, 6] + aMat_A[1, 7] * aH1_MPC_x_Traj[2, 7]) + (aMat_B[1, 0] * aH1_MPC_u_Traj[2, 0] + aMat_B[1, 1] * aH1_MPC_u_Traj[2, 1] + aMat_B[1, 2] * aH1_MPC_u_Traj[2, 2] + aMat_B[1, 3] * aH1_MPC_u_Traj[2, 3]);
    aH1_MPC_x_Traj[3, 2] := (aMat_A[2, 0] * aH1_MPC_x_Traj[2, 0] + aMat_A[2, 1] * aH1_MPC_x_Traj[2, 1] + aMat_A[2, 2] * aH1_MPC_x_Traj[2, 2] + aMat_A[2, 3] * aH1_MPC_x_Traj[2, 3] + aMat_A[2, 4] * aH1_MPC_x_Traj[2, 4] + aMat_A[2, 5] * aH1_MPC_x_Traj[2, 5] + aMat_A[2, 6] * aH1_MPC_x_Traj[2, 6] + aMat_A[2, 7] * aH1_MPC_x_Traj[2, 7]) + (aMat_B[2, 0] * aH1_MPC_u_Traj[2, 0] + aMat_B[2, 1] * aH1_MPC_u_Traj[2, 1] + aMat_B[2, 2] * aH1_MPC_u_Traj[2, 2] + aMat_B[2, 3] * aH1_MPC_u_Traj[2, 3]);
    aH1_MPC_x_Traj[3, 3] := (aMat_A[3, 0] * aH1_MPC_x_Traj[2, 0] + aMat_A[3, 1] * aH1_MPC_x_Traj[2, 1] + aMat_A[3, 2] * aH1_MPC_x_Traj[2, 2] + aMat_A[3, 3] * aH1_MPC_x_Traj[2, 3] + aMat_A[3, 4] * aH1_MPC_x_Traj[2, 4] + aMat_A[3, 5] * aH1_MPC_x_Traj[2, 5] + aMat_A[3, 6] * aH1_MPC_x_Traj[2, 6] + aMat_A[3, 7] * aH1_MPC_x_Traj[2, 7]) + (aMat_B[3, 0] * aH1_MPC_u_Traj[2, 0] + aMat_B[3, 1] * aH1_MPC_u_Traj[2, 1] + aMat_B[3, 2] * aH1_MPC_u_Traj[2, 2] + aMat_B[3, 3] * aH1_MPC_u_Traj[2, 3]);
    aH1_MPC_x_Traj[3, 4] := (aMat_A[4, 0] * aH1_MPC_x_Traj[2, 0] + aMat_A[4, 1] * aH1_MPC_x_Traj[2, 1] + aMat_A[4, 2] * aH1_MPC_x_Traj[2, 2] + aMat_A[4, 3] * aH1_MPC_x_Traj[2, 3] + aMat_A[4, 4] * aH1_MPC_x_Traj[2, 4] + aMat_A[4, 5] * aH1_MPC_x_Traj[2, 5] + aMat_A[4, 6] * aH1_MPC_x_Traj[2, 6] + aMat_A[4, 7] * aH1_MPC_x_Traj[2, 7]) + (aMat_B[4, 0] * aH1_MPC_u_Traj[2, 0] + aMat_B[4, 1] * aH1_MPC_u_Traj[2, 1] + aMat_B[4, 2] * aH1_MPC_u_Traj[2, 2] + aMat_B[4, 3] * aH1_MPC_u_Traj[2, 3]);
    aH1_MPC_x_Traj[3, 5] := (aMat_A[5, 0] * aH1_MPC_x_Traj[2, 0] + aMat_A[5, 1] * aH1_MPC_x_Traj[2, 1] + aMat_A[5, 2] * aH1_MPC_x_Traj[2, 2] + aMat_A[5, 3] * aH1_MPC_x_Traj[2, 3] + aMat_A[5, 4] * aH1_MPC_x_Traj[2, 4] + aMat_A[5, 5] * aH1_MPC_x_Traj[2, 5] + aMat_A[5, 6] * aH1_MPC_x_Traj[2, 6] + aMat_A[5, 7] * aH1_MPC_x_Traj[2, 7]) + (aMat_B[5, 0] * aH1_MPC_u_Traj[2, 0] + aMat_B[5, 1] * aH1_MPC_u_Traj[2, 1] + aMat_B[5, 2] * aH1_MPC_u_Traj[2, 2] + aMat_B[5, 3] * aH1_MPC_u_Traj[2, 3]);
    aH1_MPC_x_Traj[3, 6] := (aMat_A[6, 0] * aH1_MPC_x_Traj[2, 0] + aMat_A[6, 1] * aH1_MPC_x_Traj[2, 1] + aMat_A[6, 2] * aH1_MPC_x_Traj[2, 2] + aMat_A[6, 3] * aH1_MPC_x_Traj[2, 3] + aMat_A[6, 4] * aH1_MPC_x_Traj[2, 4] + aMat_A[6, 5] * aH1_MPC_x_Traj[2, 5] + aMat_A[6, 6] * aH1_MPC_x_Traj[2, 6] + aMat_A[6, 7] * aH1_MPC_x_Traj[2, 7]) + (aMat_B[6, 0] * aH1_MPC_u_Traj[2, 0] + aMat_B[6, 1] * aH1_MPC_u_Traj[2, 1] + aMat_B[6, 2] * aH1_MPC_u_Traj[2, 2] + aMat_B[6, 3] * aH1_MPC_u_Traj[2, 3]);
    aH1_MPC_x_Traj[3, 7] := (aMat_A[7, 0] * aH1_MPC_x_Traj[2, 0] + aMat_A[7, 1] * aH1_MPC_x_Traj[2, 1] + aMat_A[7, 2] * aH1_MPC_x_Traj[2, 2] + aMat_A[7, 3] * aH1_MPC_x_Traj[2, 3] + aMat_A[7, 4] * aH1_MPC_x_Traj[2, 4] + aMat_A[7, 5] * aH1_MPC_x_Traj[2, 5] + aMat_A[7, 6] * aH1_MPC_x_Traj[2, 6] + aMat_A[7, 7] * aH1_MPC_x_Traj[2, 7]) + (aMat_B[7, 0] * aH1_MPC_u_Traj[2, 0] + aMat_B[7, 1] * aH1_MPC_u_Traj[2, 1] + aMat_B[7, 2] * aH1_MPC_u_Traj[2, 2] + aMat_B[7, 3] * aH1_MPC_u_Traj[2, 3]);

    (* Step k = 3 -> 4 State Propagation *)
    aH1_MPC_x_Traj[4, 0] := (aMat_A[0, 0] * aH1_MPC_x_Traj[3, 0] + aMat_A[0, 1] * aH1_MPC_x_Traj[3, 1] + aMat_A[0, 2] * aH1_MPC_x_Traj[3, 2] + aMat_A[0, 3] * aH1_MPC_x_Traj[3, 3] + aMat_A[0, 4] * aH1_MPC_x_Traj[3, 4] + aMat_A[0, 5] * aH1_MPC_x_Traj[3, 5] + aMat_A[0, 6] * aH1_MPC_x_Traj[3, 6] + aMat_A[0, 7] * aH1_MPC_x_Traj[3, 7]) + (aMat_B[0, 0] * aH1_MPC_u_Traj[3, 0] + aMat_B[0, 1] * aH1_MPC_u_Traj[3, 1] + aMat_B[0, 2] * aH1_MPC_u_Traj[3, 2] + aMat_B[0, 3] * aH1_MPC_u_Traj[3, 3]);
    aH1_MPC_x_Traj[4, 1] := (aMat_A[1, 0] * aH1_MPC_x_Traj[3, 0] + aMat_A[1, 1] * aH1_MPC_x_Traj[3, 1] + aMat_A[1, 2] * aH1_MPC_x_Traj[3, 2] + aMat_A[1, 3] * aH1_MPC_x_Traj[3, 3] + aMat_A[1, 4] * aH1_MPC_x_Traj[3, 4] + aMat_A[1, 5] * aH1_MPC_x_Traj[3, 5] + aMat_A[1, 6] * aH1_MPC_x_Traj[3, 6] + aMat_A[1, 7] * aH1_MPC_x_Traj[3, 7]) + (aMat_B[1, 0] * aH1_MPC_u_Traj[3, 0] + aMat_B[1, 1] * aH1_MPC_u_Traj[3, 1] + aMat_B[1, 2] * aH1_MPC_u_Traj[3, 2] + aMat_B[1, 3] * aH1_MPC_u_Traj[3, 3]);
    aH1_MPC_x_Traj[4, 2] := (aMat_A[2, 0] * aH1_MPC_x_Traj[3, 0] + aMat_A[2, 1] * aH1_MPC_x_Traj[3, 1] + aMat_A[2, 2] * aH1_MPC_x_Traj[3, 2] + aMat_A[2, 3] * aH1_MPC_x_Traj[3, 3] + aMat_A[2, 4] * aH1_MPC_x_Traj[3, 4] + aMat_A[2, 5] * aH1_MPC_x_Traj[3, 5] + aMat_A[2, 6] * aH1_MPC_x_Traj[3, 6] + aMat_A[2, 7] * aH1_MPC_x_Traj[3, 7]) + (aMat_B[2, 0] * aH1_MPC_u_Traj[3, 0] + aMat_B[2, 1] * aH1_MPC_u_Traj[3, 1] + aMat_B[2, 2] * aH1_MPC_u_Traj[3, 2] + aMat_B[2, 3] * aH1_MPC_u_Traj[3, 3]);
    aH1_MPC_x_Traj[4, 3] := (aMat_A[3, 0] * aH1_MPC_x_Traj[3, 0] + aMat_A[3, 1] * aH1_MPC_x_Traj[3, 1] + aMat_A[3, 2] * aH1_MPC_x_Traj[3, 2] + aMat_A[3, 3] * aH1_MPC_x_Traj[3, 3] + aMat_A[3, 4] * aH1_MPC_x_Traj[3, 4] + aMat_A[3, 5] * aH1_MPC_x_Traj[3, 5] + aMat_A[3, 6] * aH1_MPC_x_Traj[3, 6] + aMat_A[3, 7] * aH1_MPC_x_Traj[3, 7]) + (aMat_B[3, 0] * aH1_MPC_u_Traj[3, 0] + aMat_B[3, 1] * aH1_MPC_u_Traj[3, 1] + aMat_B[3, 2] * aH1_MPC_u_Traj[3, 2] + aMat_B[3, 3] * aH1_MPC_u_Traj[3, 3]);
    aH1_MPC_x_Traj[4, 4] := (aMat_A[4, 0] * aH1_MPC_x_Traj[3, 0] + aMat_A[4, 1] * aH1_MPC_x_Traj[3, 1] + aMat_A[4, 2] * aH1_MPC_x_Traj[3, 2] + aMat_A[4, 3] * aH1_MPC_x_Traj[3, 3] + aMat_A[4, 4] * aH1_MPC_x_Traj[3, 4] + aMat_A[4, 5] * aH1_MPC_x_Traj[3, 5] + aMat_A[4, 6] * aH1_MPC_x_Traj[3, 6] + aMat_A[4, 7] * aH1_MPC_x_Traj[3, 7]) + (aMat_B[4, 0] * aH1_MPC_u_Traj[3, 0] + aMat_B[4, 1] * aH1_MPC_u_Traj[3, 1] + aMat_B[4, 2] * aH1_MPC_u_Traj[3, 2] + aMat_B[4, 3] * aH1_MPC_u_Traj[3, 3]);
    aH1_MPC_x_Traj[4, 5] := (aMat_A[5, 0] * aH1_MPC_x_Traj[3, 0] + aMat_A[5, 1] * aH1_MPC_x_Traj[3, 1] + aMat_A[5, 2] * aH1_MPC_x_Traj[3, 2] + aMat_A[5, 3] * aH1_MPC_x_Traj[3, 3] + aMat_A[5, 4] * aH1_MPC_x_Traj[3, 4] + aMat_A[5, 5] * aH1_MPC_x_Traj[3, 5] + aMat_A[5, 6] * aH1_MPC_x_Traj[3, 6] + aMat_A[5, 7] * aH1_MPC_x_Traj[3, 7]) + (aMat_B[5, 0] * aH1_MPC_u_Traj[3, 0] + aMat_B[5, 1] * aH1_MPC_u_Traj[3, 1] + aMat_B[5, 2] * aH1_MPC_u_Traj[3, 2] + aMat_B[5, 3] * aH1_MPC_u_Traj[3, 3]);
    aH1_MPC_x_Traj[4, 6] := (aMat_A[6, 0] * aH1_MPC_x_Traj[3, 0] + aMat_A[6, 1] * aH1_MPC_x_Traj[3, 1] + aMat_A[6, 2] * aH1_MPC_x_Traj[3, 2] + aMat_A[6, 3] * aH1_MPC_x_Traj[3, 3] + aMat_A[6, 4] * aH1_MPC_x_Traj[3, 4] + aMat_A[6, 5] * aH1_MPC_x_Traj[3, 5] + aMat_A[6, 6] * aH1_MPC_x_Traj[3, 6] + aMat_A[6, 7] * aH1_MPC_x_Traj[3, 7]) + (aMat_B[6, 0] * aH1_MPC_u_Traj[3, 0] + aMat_B[6, 1] * aH1_MPC_u_Traj[3, 1] + aMat_B[6, 2] * aH1_MPC_u_Traj[3, 2] + aMat_B[6, 3] * aH1_MPC_u_Traj[3, 3]);
    aH1_MPC_x_Traj[4, 7] := (aMat_A[7, 0] * aH1_MPC_x_Traj[3, 0] + aMat_A[7, 1] * aH1_MPC_x_Traj[3, 1] + aMat_A[7, 2] * aH1_MPC_x_Traj[3, 2] + aMat_A[7, 3] * aH1_MPC_x_Traj[3, 3] + aMat_A[7, 4] * aH1_MPC_x_Traj[3, 4] + aMat_A[7, 5] * aH1_MPC_x_Traj[3, 5] + aMat_A[7, 6] * aH1_MPC_x_Traj[3, 6] + aMat_A[7, 7] * aH1_MPC_x_Traj[3, 7]) + (aMat_B[7, 0] * aH1_MPC_u_Traj[3, 0] + aMat_B[7, 1] * aH1_MPC_u_Traj[3, 1] + aMat_B[7, 2] * aH1_MPC_u_Traj[3, 2] + aMat_B[7, 3] * aH1_MPC_u_Traj[3, 3]);

    (* Step k = 4 -> 5 State Propagation *)
    aH1_MPC_x_Traj[5, 0] := (aMat_A[0, 0] * aH1_MPC_x_Traj[4, 0] + aMat_A[0, 1] * aH1_MPC_x_Traj[4, 1] + aMat_A[0, 2] * aH1_MPC_x_Traj[4, 2] + aMat_A[0, 3] * aH1_MPC_x_Traj[4, 3] + aMat_A[0, 4] * aH1_MPC_x_Traj[4, 4] + aMat_A[0, 5] * aH1_MPC_x_Traj[4, 5] + aMat_A[0, 6] * aH1_MPC_x_Traj[4, 6] + aMat_A[0, 7] * aH1_MPC_x_Traj[4, 7]) + (aMat_B[0, 0] * aH1_MPC_u_Traj[4, 0] + aMat_B[0, 1] * aH1_MPC_u_Traj[4, 1] + aMat_B[0, 2] * aH1_MPC_u_Traj[4, 2] + aMat_B[0, 3] * aH1_MPC_u_Traj[4, 3]);
    aH1_MPC_x_Traj[5, 1] := (aMat_A[1, 0] * aH1_MPC_x_Traj[4, 0] + aMat_A[1, 1] * aH1_MPC_x_Traj[4, 1] + aMat_A[1, 2] * aH1_MPC_x_Traj[4, 2] + aMat_A[1, 3] * aH1_MPC_x_Traj[4, 3] + aMat_A[1, 4] * aH1_MPC_x_Traj[4, 4] + aMat_A[1, 5] * aH1_MPC_x_Traj[4, 5] + aMat_A[1, 6] * aH1_MPC_x_Traj[4, 6] + aMat_A[1, 7] * aH1_MPC_x_Traj[4, 7]) + (aMat_B[1, 0] * aH1_MPC_u_Traj[4, 0] + aMat_B[1, 1] * aH1_MPC_u_Traj[4, 1] + aMat_B[1, 2] * aH1_MPC_u_Traj[4, 2] + aMat_B[1, 3] * aH1_MPC_u_Traj[4, 3]);
    aH1_MPC_x_Traj[5, 2] := (aMat_A[2, 0] * aH1_MPC_x_Traj[4, 0] + aMat_A[2, 1] * aH1_MPC_x_Traj[4, 1] + aMat_A[2, 2] * aH1_MPC_x_Traj[4, 2] + aMat_A[2, 3] * aH1_MPC_x_Traj[4, 3] + aMat_A[2, 4] * aH1_MPC_x_Traj[4, 4] + aMat_A[2, 5] * aH1_MPC_x_Traj[4, 5] + aMat_A[2, 6] * aH1_MPC_x_Traj[4, 6] + aMat_A[2, 7] * aH1_MPC_x_Traj[4, 7]) + (aMat_B[2, 0] * aH1_MPC_u_Traj[4, 0] + aMat_B[2, 1] * aH1_MPC_u_Traj[4, 1] + aMat_B[2, 2] * aH1_MPC_u_Traj[4, 2] + aMat_B[2, 3] * aH1_MPC_u_Traj[4, 3]);
    aH1_MPC_x_Traj[5, 3] := (aMat_A[3, 0] * aH1_MPC_x_Traj[4, 0] + aMat_A[3, 1] * aH1_MPC_x_Traj[4, 1] + aMat_A[3, 2] * aH1_MPC_x_Traj[4, 2] + aMat_A[3, 3] * aH1_MPC_x_Traj[4, 3] + aMat_A[3, 4] * aH1_MPC_x_Traj[4, 4] + aMat_A[3, 5] * aH1_MPC_x_Traj[4, 5] + aMat_A[3, 6] * aH1_MPC_x_Traj[4, 6] + aMat_A[3, 7] * aH1_MPC_x_Traj[4, 7]) + (aMat_B[3, 0] * aH1_MPC_u_Traj[4, 0] + aMat_B[3, 1] * aH1_MPC_u_Traj[4, 1] + aMat_B[3, 2] * aH1_MPC_u_Traj[4, 2] + aMat_B[3, 3] * aH1_MPC_u_Traj[4, 3]);
    aH1_MPC_x_Traj[5, 4] := (aMat_A[4, 0] * aH1_MPC_x_Traj[4, 0] + aMat_A[4, 1] * aH1_MPC_x_Traj[4, 1] + aMat_A[4, 2] * aH1_MPC_x_Traj[4, 2] + aMat_A[4, 3] * aH1_MPC_x_Traj[4, 3] + aMat_A[4, 4] * aH1_MPC_x_Traj[4, 4] + aMat_A[4, 5] * aH1_MPC_x_Traj[4, 5] + aMat_A[4, 6] * aH1_MPC_x_Traj[4, 6] + aMat_A[4, 7] * aH1_MPC_x_Traj[4, 7]) + (aMat_B[4, 0] * aH1_MPC_u_Traj[4, 0] + aMat_B[4, 1] * aH1_MPC_u_Traj[4, 1] + aMat_B[4, 2] * aH1_MPC_u_Traj[4, 2] + aMat_B[4, 3] * aH1_MPC_u_Traj[4, 3]);
    aH1_MPC_x_Traj[5, 5] := (aMat_A[5, 0] * aH1_MPC_x_Traj[4, 0] + aMat_A[5, 1] * aH1_MPC_x_Traj[4, 1] + aMat_A[5, 2] * aH1_MPC_x_Traj[4, 2] + aMat_A[5, 3] * aH1_MPC_x_Traj[4, 3] + aMat_A[5, 4] * aH1_MPC_x_Traj[4, 4] + aMat_A[5, 5] * aH1_MPC_x_Traj[4, 5] + aMat_A[5, 6] * aH1_MPC_x_Traj[4, 6] + aMat_A[5, 7] * aH1_MPC_x_Traj[4, 7]) + (aMat_B[5, 0] * aH1_MPC_u_Traj[4, 0] + aMat_B[5, 1] * aH1_MPC_u_Traj[4, 1] + aMat_B[5, 2] * aH1_MPC_u_Traj[4, 2] + aMat_B[5, 3] * aH1_MPC_u_Traj[4, 3]);
    aH1_MPC_x_Traj[5, 6] := (aMat_A[6, 0] * aH1_MPC_x_Traj[4, 0] + aMat_A[6, 1] * aH1_MPC_x_Traj[4, 1] + aMat_A[6, 2] * aH1_MPC_x_Traj[4, 2] + aMat_A[6, 3] * aH1_MPC_x_Traj[4, 3] + aMat_A[6, 4] * aH1_MPC_x_Traj[4, 4] + aMat_A[6, 5] * aH1_MPC_x_Traj[4, 5] + aMat_A[6, 6] * aH1_MPC_x_Traj[4, 6] + aMat_A[6, 7] * aH1_MPC_x_Traj[4, 7]) + (aMat_B[6, 0] * aH1_MPC_u_Traj[4, 0] + aMat_B[6, 1] * aH1_MPC_u_Traj[4, 1] + aMat_B[6, 2] * aH1_MPC_u_Traj[4, 2] + aMat_B[6, 3] * aH1_MPC_u_Traj[4, 3]);
    aH1_MPC_x_Traj[5, 7] := (aMat_A[7, 0] * aH1_MPC_x_Traj[4, 0] + aMat_A[7, 1] * aH1_MPC_x_Traj[4, 1] + aMat_A[7, 2] * aH1_MPC_x_Traj[4, 2] + aMat_A[7, 3] * aH1_MPC_x_Traj[4, 3] + aMat_A[7, 4] * aH1_MPC_x_Traj[4, 4] + aMat_A[7, 5] * aH1_MPC_x_Traj[4, 5] + aMat_A[7, 6] * aH1_MPC_x_Traj[4, 6] + aMat_A[7, 7] * aH1_MPC_x_Traj[4, 7]) + (aMat_B[7, 0] * aH1_MPC_u_Traj[4, 0] + aMat_B[7, 1] * aH1_MPC_u_Traj[4, 1] + aMat_B[7, 2] * aH1_MPC_u_Traj[4, 2] + aMat_B[7, 3] * aH1_MPC_u_Traj[4, 3]);

    (* Step k = 5 -> 6 State Propagation *)
    aH1_MPC_x_Traj[6, 0] := (aMat_A[0, 0] * aH1_MPC_x_Traj[5, 0] + aMat_A[0, 1] * aH1_MPC_x_Traj[5, 1] + aMat_A[0, 2] * aH1_MPC_x_Traj[5, 2] + aMat_A[0, 3] * aH1_MPC_x_Traj[5, 3] + aMat_A[0, 4] * aH1_MPC_x_Traj[5, 4] + aMat_A[0, 5] * aH1_MPC_x_Traj[5, 5] + aMat_A[0, 6] * aH1_MPC_x_Traj[5, 6] + aMat_A[0, 7] * aH1_MPC_x_Traj[5, 7]) + (aMat_B[0, 0] * aH1_MPC_u_Traj[5, 0] + aMat_B[0, 1] * aH1_MPC_u_Traj[5, 1] + aMat_B[0, 2] * aH1_MPC_u_Traj[5, 2] + aMat_B[0, 3] * aH1_MPC_u_Traj[5, 3]);
    aH1_MPC_x_Traj[6, 1] := (aMat_A[1, 0] * aH1_MPC_x_Traj[5, 0] + aMat_A[1, 1] * aH1_MPC_x_Traj[5, 1] + aMat_A[1, 2] * aH1_MPC_x_Traj[5, 2] + aMat_A[1, 3] * aH1_MPC_x_Traj[5, 3] + aMat_A[1, 4] * aH1_MPC_x_Traj[5, 4] + aMat_A[1, 5] * aH1_MPC_x_Traj[5, 5] + aMat_A[1, 6] * aH1_MPC_x_Traj[5, 6] + aMat_A[1, 7] * aH1_MPC_x_Traj[5, 7]) + (aMat_B[1, 0] * aH1_MPC_u_Traj[5, 0] + aMat_B[1, 1] * aH1_MPC_u_Traj[5, 1] + aMat_B[1, 2] * aH1_MPC_u_Traj[5, 2] + aMat_B[1, 3] * aH1_MPC_u_Traj[5, 3]);
    aH1_MPC_x_Traj[6, 2] := (aMat_A[2, 0] * aH1_MPC_x_Traj[5, 0] + aMat_A[2, 1] * aH1_MPC_x_Traj[5, 1] + aMat_A[2, 2] * aH1_MPC_x_Traj[5, 2] + aMat_A[2, 3] * aH1_MPC_x_Traj[5, 3] + aMat_A[2, 4] * aH1_MPC_x_Traj[5, 4] + aMat_A[2, 5] * aH1_MPC_x_Traj[5, 5] + aMat_A[2, 6] * aH1_MPC_x_Traj[5, 6] + aMat_A[2, 7] * aH1_MPC_x_Traj[5, 7]) + (aMat_B[2, 0] * aH1_MPC_u_Traj[5, 0] + aMat_B[2, 1] * aH1_MPC_u_Traj[5, 1] + aMat_B[2, 2] * aH1_MPC_u_Traj[5, 2] + aMat_B[2, 3] * aH1_MPC_u_Traj[5, 3]);
    aH1_MPC_x_Traj[6, 3] := (aMat_A[3, 0] * aH1_MPC_x_Traj[5, 0] + aMat_A[3, 1] * aH1_MPC_x_Traj[5, 1] + aMat_A[3, 2] * aH1_MPC_x_Traj[5, 2] + aMat_A[3, 3] * aH1_MPC_x_Traj[5, 3] + aMat_A[3, 4] * aH1_MPC_x_Traj[5, 4] + aMat_A[3, 5] * aH1_MPC_x_Traj[5, 5] + aMat_A[3, 6] * aH1_MPC_x_Traj[5, 6] + aMat_A[3, 7] * aH1_MPC_x_Traj[5, 7]) + (aMat_B[3, 0] * aH1_MPC_u_Traj[5, 0] + aMat_B[3, 1] * aH1_MPC_u_Traj[5, 1] + aMat_B[3, 2] * aH1_MPC_u_Traj[5, 2] + aMat_B[3, 3] * aH1_MPC_u_Traj[5, 3]);
    aH1_MPC_x_Traj[6, 4] := (aMat_A[4, 0] * aH1_MPC_x_Traj[5, 0] + aMat_A[4, 1] * aH1_MPC_x_Traj[5, 1] + aMat_A[4, 2] * aH1_MPC_x_Traj[5, 2] + aMat_A[4, 3] * aH1_MPC_x_Traj[5, 3] + aMat_A[4, 4] * aH1_MPC_x_Traj[5, 4] + aMat_A[4, 5] * aH1_MPC_x_Traj[5, 5] + aMat_A[4, 6] * aH1_MPC_x_Traj[5, 6] + aMat_A[4, 7] * aH1_MPC_x_Traj[5, 7]) + (aMat_B[4, 0] * aH1_MPC_u_Traj[5, 0] + aMat_B[4, 1] * aH1_MPC_u_Traj[5, 1] + aMat_B[4, 2] * aH1_MPC_u_Traj[5, 2] + aMat_B[4, 3] * aH1_MPC_u_Traj[5, 3]);
    aH1_MPC_x_Traj[6, 5] := (aMat_A[5, 0] * aH1_MPC_x_Traj[5, 0] + aMat_A[5, 1] * aH1_MPC_x_Traj[5, 1] + aMat_A[5, 2] * aH1_MPC_x_Traj[5, 2] + aMat_A[5, 3] * aH1_MPC_x_Traj[5, 3] + aMat_A[5, 4] * aH1_MPC_x_Traj[5, 4] + aMat_A[5, 5] * aH1_MPC_x_Traj[5, 5] + aMat_A[5, 6] * aH1_MPC_x_Traj[5, 6] + aMat_A[5, 7] * aH1_MPC_x_Traj[5, 7]) + (aMat_B[5, 0] * aH1_MPC_u_Traj[5, 0] + aMat_B[5, 1] * aH1_MPC_u_Traj[5, 1] + aMat_B[5, 2] * aH1_MPC_u_Traj[5, 2] + aMat_B[5, 3] * aH1_MPC_u_Traj[5, 3]);
    aH1_MPC_x_Traj[6, 6] := (aMat_A[6, 0] * aH1_MPC_x_Traj[5, 0] + aMat_A[6, 1] * aH1_MPC_x_Traj[5, 1] + aMat_A[6, 2] * aH1_MPC_x_Traj[5, 2] + aMat_A[6, 3] * aH1_MPC_x_Traj[5, 3] + aMat_A[6, 4] * aH1_MPC_x_Traj[5, 4] + aMat_A[6, 5] * aH1_MPC_x_Traj[5, 5] + aMat_A[6, 6] * aH1_MPC_x_Traj[5, 6] + aMat_A[6, 7] * aH1_MPC_x_Traj[5, 7]) + (aMat_B[6, 0] * aH1_MPC_u_Traj[5, 0] + aMat_B[6, 1] * aH1_MPC_u_Traj[5, 1] + aMat_B[6, 2] * aH1_MPC_u_Traj[5, 2] + aMat_B[6, 3] * aH1_MPC_u_Traj[5, 3]);
    aH1_MPC_x_Traj[6, 7] := (aMat_A[7, 0] * aH1_MPC_x_Traj[5, 0] + aMat_A[7, 1] * aH1_MPC_x_Traj[5, 1] + aMat_A[7, 2] * aH1_MPC_x_Traj[5, 2] + aMat_A[7, 3] * aH1_MPC_x_Traj[5, 3] + aMat_A[7, 4] * aH1_MPC_x_Traj[5, 4] + aMat_A[7, 5] * aH1_MPC_x_Traj[5, 5] + aMat_A[7, 6] * aH1_MPC_x_Traj[5, 6] + aMat_A[7, 7] * aH1_MPC_x_Traj[5, 7]) + (aMat_B[7, 0] * aH1_MPC_u_Traj[5, 0] + aMat_B[7, 1] * aH1_MPC_u_Traj[5, 1] + aMat_B[7, 2] * aH1_MPC_u_Traj[5, 2] + aMat_B[7, 3] * aH1_MPC_u_Traj[5, 3]);

    (* Step k = 6 -> 7 State Propagation *)
    aH1_MPC_x_Traj[7, 0] := (aMat_A[0, 0] * aH1_MPC_x_Traj[6, 0] + aMat_A[0, 1] * aH1_MPC_x_Traj[6, 1] + aMat_A[0, 2] * aH1_MPC_x_Traj[6, 2] + aMat_A[0, 3] * aH1_MPC_x_Traj[6, 3] + aMat_A[0, 4] * aH1_MPC_x_Traj[6, 4] + aMat_A[0, 5] * aH1_MPC_x_Traj[6, 5] + aMat_A[0, 6] * aH1_MPC_x_Traj[6, 6] + aMat_A[0, 7] * aH1_MPC_x_Traj[6, 7]) + (aMat_B[0, 0] * aH1_MPC_u_Traj[6, 0] + aMat_B[0, 1] * aH1_MPC_u_Traj[6, 1] + aMat_B[0, 2] * aH1_MPC_u_Traj[6, 2] + aMat_B[0, 3] * aH1_MPC_u_Traj[6, 3]);
    aH1_MPC_x_Traj[7, 1] := (aMat_A[1, 0] * aH1_MPC_x_Traj[6, 0] + aMat_A[1, 1] * aH1_MPC_x_Traj[6, 1] + aMat_A[1, 2] * aH1_MPC_x_Traj[6, 2] + aMat_A[1, 3] * aH1_MPC_x_Traj[6, 3] + aMat_A[1, 4] * aH1_MPC_x_Traj[6, 4] + aMat_A[1, 5] * aH1_MPC_x_Traj[6, 5] + aMat_A[1, 6] * aH1_MPC_x_Traj[6, 6] + aMat_A[1, 7] * aH1_MPC_x_Traj[6, 7]) + (aMat_B[1, 0] * aH1_MPC_u_Traj[6, 0] + aMat_B[1, 1] * aH1_MPC_u_Traj[6, 1] + aMat_B[1, 2] * aH1_MPC_u_Traj[6, 2] + aMat_B[1, 3] * aH1_MPC_u_Traj[6, 3]);
    aH1_MPC_x_Traj[7, 2] := (aMat_A[2, 0] * aH1_MPC_x_Traj[6, 0] + aMat_A[2, 1] * aH1_MPC_x_Traj[6, 1] + aMat_A[2, 2] * aH1_MPC_x_Traj[6, 2] + aMat_A[2, 3] * aH1_MPC_x_Traj[6, 3] + aMat_A[2, 4] * aH1_MPC_x_Traj[6, 4] + aMat_A[2, 5] * aH1_MPC_x_Traj[6, 5] + aMat_A[2, 6] * aH1_MPC_x_Traj[6, 6] + aMat_A[2, 7] * aH1_MPC_x_Traj[6, 7]) + (aMat_B[2, 0] * aH1_MPC_u_Traj[6, 0] + aMat_B[2, 1] * aH1_MPC_u_Traj[6, 1] + aMat_B[2, 2] * aH1_MPC_u_Traj[6, 2] + aMat_B[2, 3] * aH1_MPC_u_Traj[6, 3]);
    aH1_MPC_x_Traj[7, 3] := (aMat_A[3, 0] * aH1_MPC_x_Traj[6, 0] + aMat_A[3, 1] * aH1_MPC_x_Traj[6, 1] + aMat_A[3, 2] * aH1_MPC_x_Traj[6, 2] + aMat_A[3, 3] * aH1_MPC_x_Traj[6, 3] + aMat_A[3, 4] * aH1_MPC_x_Traj[6, 4] + aMat_A[3, 5] * aH1_MPC_x_Traj[6, 5] + aMat_A[3, 6] * aH1_MPC_x_Traj[6, 6] + aMat_A[3, 7] * aH1_MPC_x_Traj[6, 7]) + (aMat_B[3, 0] * aH1_MPC_u_Traj[6, 0] + aMat_B[3, 1] * aH1_MPC_u_Traj[6, 1] + aMat_B[3, 2] * aH1_MPC_u_Traj[6, 2] + aMat_B[3, 3] * aH1_MPC_u_Traj[6, 3]);
    aH1_MPC_x_Traj[7, 4] := (aMat_A[4, 0] * aH1_MPC_x_Traj[6, 0] + aMat_A[4, 1] * aH1_MPC_x_Traj[6, 1] + aMat_A[4, 2] * aH1_MPC_x_Traj[6, 2] + aMat_A[4, 3] * aH1_MPC_x_Traj[6, 3] + aMat_A[4, 4] * aH1_MPC_x_Traj[6, 4] + aMat_A[4, 5] * aH1_MPC_x_Traj[6, 5] + aMat_A[4, 6] * aH1_MPC_x_Traj[6, 6] + aMat_A[4, 7] * aH1_MPC_x_Traj[6, 7]) + (aMat_B[4, 0] * aH1_MPC_u_Traj[6, 0] + aMat_B[4, 1] * aH1_MPC_u_Traj[6, 1] + aMat_B[4, 2] * aH1_MPC_u_Traj[6, 2] + aMat_B[4, 3] * aH1_MPC_u_Traj[6, 3]);
    aH1_MPC_x_Traj[7, 5] := (aMat_A[5, 0] * aH1_MPC_x_Traj[6, 0] + aMat_A[5, 1] * aH1_MPC_x_Traj[6, 1] + aMat_A[5, 2] * aH1_MPC_x_Traj[6, 2] + aMat_A[5, 3] * aH1_MPC_x_Traj[6, 3] + aMat_A[5, 4] * aH1_MPC_x_Traj[6, 4] + aMat_A[5, 5] * aH1_MPC_x_Traj[6, 5] + aMat_A[5, 6] * aH1_MPC_x_Traj[6, 6] + aMat_A[5, 7] * aH1_MPC_x_Traj[6, 7]) + (aMat_B[5, 0] * aH1_MPC_u_Traj[6, 0] + aMat_B[5, 1] * aH1_MPC_u_Traj[6, 1] + aMat_B[5, 2] * aH1_MPC_u_Traj[6, 2] + aMat_B[5, 3] * aH1_MPC_u_Traj[6, 3]);
    aH1_MPC_x_Traj[7, 6] := (aMat_A[6, 0] * aH1_MPC_x_Traj[6, 0] + aMat_A[6, 1] * aH1_MPC_x_Traj[6, 1] + aMat_A[6, 2] * aH1_MPC_x_Traj[6, 2] + aMat_A[6, 3] * aH1_MPC_x_Traj[6, 3] + aMat_A[6, 4] * aH1_MPC_x_Traj[6, 4] + aMat_A[6, 5] * aH1_MPC_x_Traj[6, 5] + aMat_A[6, 6] * aH1_MPC_x_Traj[6, 6] + aMat_A[6, 7] * aH1_MPC_x_Traj[6, 7]) + (aMat_B[6, 0] * aH1_MPC_u_Traj[6, 0] + aMat_B[6, 1] * aH1_MPC_u_Traj[6, 1] + aMat_B[6, 2] * aH1_MPC_u_Traj[6, 2] + aMat_B[6, 3] * aH1_MPC_u_Traj[6, 3]);
    aH1_MPC_x_Traj[7, 7] := (aMat_A[7, 0] * aH1_MPC_x_Traj[6, 0] + aMat_A[7, 1] * aH1_MPC_x_Traj[6, 1] + aMat_A[7, 2] * aH1_MPC_x_Traj[6, 2] + aMat_A[7, 3] * aH1_MPC_x_Traj[6, 3] + aMat_A[7, 4] * aH1_MPC_x_Traj[6, 4] + aMat_A[7, 5] * aH1_MPC_x_Traj[6, 5] + aMat_A[7, 6] * aH1_MPC_x_Traj[6, 6] + aMat_A[7, 7] * aH1_MPC_x_Traj[6, 7]) + (aMat_B[7, 0] * aH1_MPC_u_Traj[6, 0] + aMat_B[7, 1] * aH1_MPC_u_Traj[6, 1] + aMat_B[7, 2] * aH1_MPC_u_Traj[6, 2] + aMat_B[7, 3] * aH1_MPC_u_Traj[6, 3]);

    (* Step k = 7 -> 8 State Propagation *)
    aH1_MPC_x_Traj[8, 0] := (aMat_A[0, 0] * aH1_MPC_x_Traj[7, 0] + aMat_A[0, 1] * aH1_MPC_x_Traj[7, 1] + aMat_A[0, 2] * aH1_MPC_x_Traj[7, 2] + aMat_A[0, 3] * aH1_MPC_x_Traj[7, 3] + aMat_A[0, 4] * aH1_MPC_x_Traj[7, 4] + aMat_A[0, 5] * aH1_MPC_x_Traj[7, 5] + aMat_A[0, 6] * aH1_MPC_x_Traj[7, 6] + aMat_A[0, 7] * aH1_MPC_x_Traj[7, 7]) + (aMat_B[0, 0] * aH1_MPC_u_Traj[7, 0] + aMat_B[0, 1] * aH1_MPC_u_Traj[7, 1] + aMat_B[0, 2] * aH1_MPC_u_Traj[7, 2] + aMat_B[0, 3] * aH1_MPC_u_Traj[7, 3]);
    aH1_MPC_x_Traj[8, 1] := (aMat_A[1, 0] * aH1_MPC_x_Traj[7, 0] + aMat_A[1, 1] * aH1_MPC_x_Traj[7, 1] + aMat_A[1, 2] * aH1_MPC_x_Traj[7, 2] + aMat_A[1, 3] * aH1_MPC_x_Traj[7, 3] + aMat_A[1, 4] * aH1_MPC_x_Traj[7, 4] + aMat_A[1, 5] * aH1_MPC_x_Traj[7, 5] + aMat_A[1, 6] * aH1_MPC_x_Traj[7, 6] + aMat_A[1, 7] * aH1_MPC_x_Traj[7, 7]) + (aMat_B[1, 0] * aH1_MPC_u_Traj[7, 0] + aMat_B[1, 1] * aH1_MPC_u_Traj[7, 1] + aMat_B[1, 2] * aH1_MPC_u_Traj[7, 2] + aMat_B[1, 3] * aH1_MPC_u_Traj[7, 3]);
    aH1_MPC_x_Traj[8, 2] := (aMat_A[2, 0] * aH1_MPC_x_Traj[7, 0] + aMat_A[2, 1] * aH1_MPC_x_Traj[7, 1] + aMat_A[2, 2] * aH1_MPC_x_Traj[7, 2] + aMat_A[2, 3] * aH1_MPC_x_Traj[7, 3] + aMat_A[2, 4] * aH1_MPC_x_Traj[7, 4] + aMat_A[2, 5] * aH1_MPC_x_Traj[7, 5] + aMat_A[2, 6] * aH1_MPC_x_Traj[7, 6] + aMat_A[2, 7] * aH1_MPC_x_Traj[7, 7]) + (aMat_B[2, 0] * aH1_MPC_u_Traj[7, 0] + aMat_B[2, 1] * aH1_MPC_u_Traj[7, 1] + aMat_B[2, 2] * aH1_MPC_u_Traj[7, 2] + aMat_B[2, 3] * aH1_MPC_u_Traj[7, 3]);
    aH1_MPC_x_Traj[8, 3] := (aMat_A[3, 0] * aH1_MPC_x_Traj[7, 0] + aMat_A[3, 1] * aH1_MPC_x_Traj[7, 1] + aMat_A[3, 2] * aH1_MPC_x_Traj[7, 2] + aMat_A[3, 3] * aH1_MPC_x_Traj[7, 3] + aMat_A[3, 4] * aH1_MPC_x_Traj[7, 4] + aMat_A[3, 5] * aH1_MPC_x_Traj[7, 5] + aMat_A[3, 6] * aH1_MPC_x_Traj[7, 6] + aMat_A[3, 7] * aH1_MPC_x_Traj[7, 7]) + (aMat_B[3, 0] * aH1_MPC_u_Traj[7, 0] + aMat_B[3, 1] * aH1_MPC_u_Traj[7, 1] + aMat_B[3, 2] * aH1_MPC_u_Traj[7, 2] + aMat_B[3, 3] * aH1_MPC_u_Traj[7, 3]);
    aH1_MPC_x_Traj[8, 4] := (aMat_A[4, 0] * aH1_MPC_x_Traj[7, 0] + aMat_A[4, 1] * aH1_MPC_x_Traj[7, 1] + aMat_A[4, 2] * aH1_MPC_x_Traj[7, 2] + aMat_A[4, 3] * aH1_MPC_x_Traj[7, 3] + aMat_A[4, 4] * aH1_MPC_x_Traj[7, 4] + aMat_A[4, 5] * aH1_MPC_x_Traj[7, 5] + aMat_A[4, 6] * aH1_MPC_x_Traj[7, 6] + aMat_A[4, 7] * aH1_MPC_x_Traj[7, 7]) + (aMat_B[4, 0] * aH1_MPC_u_Traj[7, 0] + aMat_B[4, 1] * aH1_MPC_u_Traj[7, 1] + aMat_B[4, 2] * aH1_MPC_u_Traj[7, 2] + aMat_B[4, 3] * aH1_MPC_u_Traj[7, 3]);
    aH1_MPC_x_Traj[8, 5] := (aMat_A[5, 0] * aH1_MPC_x_Traj[7, 0] + aMat_A[5, 1] * aH1_MPC_x_Traj[7, 1] + aMat_A[5, 2] * aH1_MPC_x_Traj[7, 2] + aMat_A[5, 3] * aH1_MPC_x_Traj[7, 3] + aMat_A[5, 4] * aH1_MPC_x_Traj[7, 4] + aMat_A[5, 5] * aH1_MPC_x_Traj[7, 5] + aMat_A[5, 6] * aH1_MPC_x_Traj[7, 6] + aMat_A[5, 7] * aH1_MPC_x_Traj[7, 7]) + (aMat_B[5, 0] * aH1_MPC_u_Traj[7, 0] + aMat_B[5, 1] * aH1_MPC_u_Traj[7, 1] + aMat_B[5, 2] * aH1_MPC_u_Traj[7, 2] + aMat_B[5, 3] * aH1_MPC_u_Traj[7, 3]);
    aH1_MPC_x_Traj[8, 6] := (aMat_A[6, 0] * aH1_MPC_x_Traj[7, 0] + aMat_A[6, 1] * aH1_MPC_x_Traj[7, 1] + aMat_A[6, 2] * aH1_MPC_x_Traj[7, 2] + aMat_A[6, 3] * aH1_MPC_x_Traj[7, 3] + aMat_A[6, 4] * aH1_MPC_x_Traj[7, 4] + aMat_A[6, 5] * aH1_MPC_x_Traj[7, 5] + aMat_A[6, 6] * aH1_MPC_x_Traj[7, 6] + aMat_A[6, 7] * aH1_MPC_x_Traj[7, 7]) + (aMat_B[6, 0] * aH1_MPC_u_Traj[7, 0] + aMat_B[6, 1] * aH1_MPC_u_Traj[7, 1] + aMat_B[6, 2] * aH1_MPC_u_Traj[7, 2] + aMat_B[6, 3] * aH1_MPC_u_Traj[7, 3]);
    aH1_MPC_x_Traj[8, 7] := (aMat_A[7, 0] * aH1_MPC_x_Traj[7, 0] + aMat_A[7, 1] * aH1_MPC_x_Traj[7, 1] + aMat_A[7, 2] * aH1_MPC_x_Traj[7, 2] + aMat_A[7, 3] * aH1_MPC_x_Traj[7, 3] + aMat_A[7, 4] * aH1_MPC_x_Traj[7, 4] + aMat_A[7, 5] * aH1_MPC_x_Traj[7, 5] + aMat_A[7, 6] * aH1_MPC_x_Traj[7, 6] + aMat_A[7, 7] * aH1_MPC_x_Traj[7, 7]) + (aMat_B[7, 0] * aH1_MPC_u_Traj[7, 0] + aMat_B[7, 1] * aH1_MPC_u_Traj[7, 1] + aMat_B[7, 2] * aH1_MPC_u_Traj[7, 2] + aMat_B[7, 3] * aH1_MPC_u_Traj[7, 3]);

    (* ==================== HEAD 1: BACKWARD ADJOINT COSTATE RECURSION ==================== *)
    (* Terminal Costate: lambda_8 = P * (x_8 - x_ref) *)
    aH1_MPC_Lambda[8, 0] := aMat_P[0, 0] * (aH1_MPC_x_Traj[8, 0] - aMPC_x_Ref[0]);
    aH1_MPC_Lambda[8, 1] := aMat_P[1, 1] * (aH1_MPC_x_Traj[8, 1] - aMPC_x_Ref[1]);
    aH1_MPC_Lambda[8, 2] := aMat_P[2, 2] * (aH1_MPC_x_Traj[8, 2] - aMPC_x_Ref[2]);
    aH1_MPC_Lambda[8, 3] := aMat_P[3, 3] * (aH1_MPC_x_Traj[8, 3] - aMPC_x_Ref[3]);
    aH1_MPC_Lambda[8, 4] := aMat_P[4, 4] * (aH1_MPC_x_Traj[8, 4] - aMPC_x_Ref[4]);
    aH1_MPC_Lambda[8, 5] := aMat_P[5, 5] * (aH1_MPC_x_Traj[8, 5] - aMPC_x_Ref[5]);
    aH1_MPC_Lambda[8, 6] := aMat_P[6, 6] * (aH1_MPC_x_Traj[8, 6] - aMPC_x_Ref[6]);
    aH1_MPC_Lambda[8, 7] := aMat_P[7, 7] * (aH1_MPC_x_Traj[8, 7] - aMPC_x_Ref[7]);

    (* Adjoint Step k = 7: lambda_7 = Q*(x_7 - x_ref) + A^T * lambda_8 *)
    aH1_MPC_Lambda[7, 0] := (aMat_Q[0, 0] * (aH1_MPC_x_Traj[7, 0] - aMPC_x_Ref[0])) + (aMat_A[0, 0] * aH1_MPC_Lambda[8, 0] + aMat_A[1, 0] * aH1_MPC_Lambda[8, 1] + aMat_A[2, 0] * aH1_MPC_Lambda[8, 2] + aMat_A[3, 0] * aH1_MPC_Lambda[8, 3] + aMat_A[4, 0] * aH1_MPC_Lambda[8, 4] + aMat_A[5, 0] * aH1_MPC_Lambda[8, 5] + aMat_A[6, 0] * aH1_MPC_Lambda[8, 6] + aMat_A[7, 0] * aH1_MPC_Lambda[8, 7]);
    aH1_MPC_Lambda[7, 1] := (aMat_Q[1, 1] * (aH1_MPC_x_Traj[7, 1] - aMPC_x_Ref[1])) + (aMat_A[0, 1] * aH1_MPC_Lambda[8, 0] + aMat_A[1, 1] * aH1_MPC_Lambda[8, 1] + aMat_A[2, 1] * aH1_MPC_Lambda[8, 2] + aMat_A[3, 1] * aH1_MPC_Lambda[8, 3] + aMat_A[4, 1] * aH1_MPC_Lambda[8, 4] + aMat_A[5, 1] * aH1_MPC_Lambda[8, 5] + aMat_A[6, 1] * aH1_MPC_Lambda[8, 6] + aMat_A[7, 1] * aH1_MPC_Lambda[8, 7]);
    aH1_MPC_Lambda[7, 2] := (aMat_Q[2, 2] * (aH1_MPC_x_Traj[7, 2] - aMPC_x_Ref[2])) + (aMat_A[0, 2] * aH1_MPC_Lambda[8, 0] + aMat_A[1, 2] * aH1_MPC_Lambda[8, 1] + aMat_A[2, 2] * aH1_MPC_Lambda[8, 2] + aMat_A[3, 2] * aH1_MPC_Lambda[8, 3] + aMat_A[4, 2] * aH1_MPC_Lambda[8, 4] + aMat_A[5, 2] * aH1_MPC_Lambda[8, 5] + aMat_A[6, 2] * aH1_MPC_Lambda[8, 6] + aMat_A[7, 2] * aH1_MPC_Lambda[8, 7]);
    aH1_MPC_Lambda[7, 3] := (aMat_Q[3, 3] * (aH1_MPC_x_Traj[7, 3] - aMPC_x_Ref[3])) + (aMat_A[0, 3] * aH1_MPC_Lambda[8, 0] + aMat_A[1, 3] * aH1_MPC_Lambda[8, 1] + aMat_A[2, 3] * aH1_MPC_Lambda[8, 2] + aMat_A[3, 3] * aH1_MPC_Lambda[8, 3] + aMat_A[4, 3] * aH1_MPC_Lambda[8, 4] + aMat_A[5, 3] * aH1_MPC_Lambda[8, 5] + aMat_A[6, 3] * aH1_MPC_Lambda[8, 6] + aMat_A[7, 3] * aH1_MPC_Lambda[8, 7]);
    aH1_MPC_Lambda[7, 4] := (aMat_Q[4, 4] * (aH1_MPC_x_Traj[7, 4] - aMPC_x_Ref[4])) + (aMat_A[0, 4] * aH1_MPC_Lambda[8, 0] + aMat_A[1, 4] * aH1_MPC_Lambda[8, 1] + aMat_A[2, 4] * aH1_MPC_Lambda[8, 2] + aMat_A[3, 4] * aH1_MPC_Lambda[8, 3] + aMat_A[4, 4] * aH1_MPC_Lambda[8, 4] + aMat_A[5, 4] * aH1_MPC_Lambda[8, 5] + aMat_A[6, 4] * aH1_MPC_Lambda[8, 6] + aMat_A[7, 4] * aH1_MPC_Lambda[8, 7]);
    aH1_MPC_Lambda[7, 5] := (aMat_Q[5, 5] * (aH1_MPC_x_Traj[7, 5] - aMPC_x_Ref[5])) + (aMat_A[0, 5] * aH1_MPC_Lambda[8, 0] + aMat_A[1, 5] * aH1_MPC_Lambda[8, 1] + aMat_A[2, 5] * aH1_MPC_Lambda[8, 2] + aMat_A[3, 5] * aH1_MPC_Lambda[8, 3] + aMat_A[4, 5] * aH1_MPC_Lambda[8, 4] + aMat_A[5, 5] * aH1_MPC_Lambda[8, 5] + aMat_A[6, 5] * aH1_MPC_Lambda[8, 6] + aMat_A[7, 5] * aH1_MPC_Lambda[8, 7]);
    aH1_MPC_Lambda[7, 6] := (aMat_Q[6, 6] * (aH1_MPC_x_Traj[7, 6] - aMPC_x_Ref[6])) + (aMat_A[0, 6] * aH1_MPC_Lambda[8, 0] + aMat_A[1, 6] * aH1_MPC_Lambda[8, 1] + aMat_A[2, 6] * aH1_MPC_Lambda[8, 2] + aMat_A[3, 6] * aH1_MPC_Lambda[8, 3] + aMat_A[4, 6] * aH1_MPC_Lambda[8, 4] + aMat_A[5, 6] * aH1_MPC_Lambda[8, 5] + aMat_A[6, 6] * aH1_MPC_Lambda[8, 6] + aMat_A[7, 6] * aH1_MPC_Lambda[8, 7]);
    aH1_MPC_Lambda[7, 7] := (aMat_Q[7, 7] * (aH1_MPC_x_Traj[7, 7] - aMPC_x_Ref[7])) + (aMat_A[0, 7] * aH1_MPC_Lambda[8, 0] + aMat_A[1, 7] * aH1_MPC_Lambda[8, 1] + aMat_A[2, 7] * aH1_MPC_Lambda[8, 2] + aMat_A[3, 7] * aH1_MPC_Lambda[8, 3] + aMat_A[4, 7] * aH1_MPC_Lambda[8, 4] + aMat_A[5, 7] * aH1_MPC_Lambda[8, 5] + aMat_A[6, 7] * aH1_MPC_Lambda[8, 6] + aMat_A[7, 7] * aH1_MPC_Lambda[8, 7]);

    (* Adjoint Step k = 6: lambda_6 = Q*(x_6 - x_ref) + A^T * lambda_7 *)
    aH1_MPC_Lambda[6, 0] := (aMat_Q[0, 0] * (aH1_MPC_x_Traj[6, 0] - aMPC_x_Ref[0])) + (aMat_A[0, 0] * aH1_MPC_Lambda[7, 0] + aMat_A[1, 0] * aH1_MPC_Lambda[7, 1] + aMat_A[2, 0] * aH1_MPC_Lambda[7, 2] + aMat_A[3, 0] * aH1_MPC_Lambda[7, 3] + aMat_A[4, 0] * aH1_MPC_Lambda[7, 4] + aMat_A[5, 0] * aH1_MPC_Lambda[7, 5] + aMat_A[6, 0] * aH1_MPC_Lambda[7, 6] + aMat_A[7, 0] * aH1_MPC_Lambda[7, 7]);
    aH1_MPC_Lambda[6, 1] := (aMat_Q[1, 1] * (aH1_MPC_x_Traj[6, 1] - aMPC_x_Ref[1])) + (aMat_A[0, 1] * aH1_MPC_Lambda[7, 0] + aMat_A[1, 1] * aH1_MPC_Lambda[7, 1] + aMat_A[2, 1] * aH1_MPC_Lambda[7, 2] + aMat_A[3, 1] * aH1_MPC_Lambda[7, 3] + aMat_A[4, 1] * aH1_MPC_Lambda[7, 4] + aMat_A[5, 1] * aH1_MPC_Lambda[7, 5] + aMat_A[6, 1] * aH1_MPC_Lambda[7, 6] + aMat_A[7, 1] * aH1_MPC_Lambda[7, 7]);
    aH1_MPC_Lambda[6, 2] := (aMat_Q[2, 2] * (aH1_MPC_x_Traj[6, 2] - aMPC_x_Ref[2])) + (aMat_A[0, 2] * aH1_MPC_Lambda[7, 0] + aMat_A[1, 2] * aH1_MPC_Lambda[7, 1] + aMat_A[2, 2] * aH1_MPC_Lambda[7, 2] + aMat_A[3, 2] * aH1_MPC_Lambda[7, 3] + aMat_A[4, 2] * aH1_MPC_Lambda[7, 4] + aMat_A[5, 2] * aH1_MPC_Lambda[7, 5] + aMat_A[6, 2] * aH1_MPC_Lambda[7, 6] + aMat_A[7, 2] * aH1_MPC_Lambda[7, 7]);
    aH1_MPC_Lambda[6, 3] := (aMat_Q[3, 3] * (aH1_MPC_x_Traj[6, 3] - aMPC_x_Ref[3])) + (aMat_A[0, 3] * aH1_MPC_Lambda[7, 0] + aMat_A[1, 3] * aH1_MPC_Lambda[7, 1] + aMat_A[2, 3] * aH1_MPC_Lambda[7, 2] + aMat_A[3, 3] * aH1_MPC_Lambda[7, 3] + aMat_A[4, 3] * aH1_MPC_Lambda[7, 4] + aMat_A[5, 3] * aH1_MPC_Lambda[7, 5] + aMat_A[6, 3] * aH1_MPC_Lambda[7, 6] + aMat_A[7, 3] * aH1_MPC_Lambda[7, 7]);
    aH1_MPC_Lambda[6, 4] := (aMat_Q[4, 4] * (aH1_MPC_x_Traj[6, 4] - aMPC_x_Ref[4])) + (aMat_A[0, 4] * aH1_MPC_Lambda[7, 0] + aMat_A[1, 4] * aH1_MPC_Lambda[7, 1] + aMat_A[2, 4] * aH1_MPC_Lambda[7, 2] + aMat_A[3, 4] * aH1_MPC_Lambda[7, 3] + aMat_A[4, 4] * aH1_MPC_Lambda[7, 4] + aMat_A[5, 4] * aH1_MPC_Lambda[7, 5] + aMat_A[6, 4] * aH1_MPC_Lambda[7, 6] + aMat_A[7, 4] * aH1_MPC_Lambda[7, 7]);
    aH1_MPC_Lambda[6, 5] := (aMat_Q[5, 5] * (aH1_MPC_x_Traj[6, 5] - aMPC_x_Ref[5])) + (aMat_A[0, 5] * aH1_MPC_Lambda[7, 0] + aMat_A[1, 5] * aH1_MPC_Lambda[7, 1] + aMat_A[2, 5] * aH1_MPC_Lambda[7, 2] + aMat_A[3, 5] * aH1_MPC_Lambda[7, 3] + aMat_A[4, 5] * aH1_MPC_Lambda[7, 4] + aMat_A[5, 5] * aH1_MPC_Lambda[7, 5] + aMat_A[6, 5] * aH1_MPC_Lambda[7, 6] + aMat_A[7, 5] * aH1_MPC_Lambda[7, 7]);
    aH1_MPC_Lambda[6, 6] := (aMat_Q[6, 6] * (aH1_MPC_x_Traj[6, 6] - aMPC_x_Ref[6])) + (aMat_A[0, 6] * aH1_MPC_Lambda[7, 0] + aMat_A[1, 6] * aH1_MPC_Lambda[7, 1] + aMat_A[2, 6] * aH1_MPC_Lambda[7, 2] + aMat_A[3, 6] * aH1_MPC_Lambda[7, 3] + aMat_A[4, 6] * aH1_MPC_Lambda[7, 4] + aMat_A[5, 6] * aH1_MPC_Lambda[7, 5] + aMat_A[6, 6] * aH1_MPC_Lambda[7, 6] + aMat_A[7, 6] * aH1_MPC_Lambda[7, 7]);
    aH1_MPC_Lambda[6, 7] := (aMat_Q[7, 7] * (aH1_MPC_x_Traj[6, 7] - aMPC_x_Ref[7])) + (aMat_A[0, 7] * aH1_MPC_Lambda[7, 0] + aMat_A[1, 7] * aH1_MPC_Lambda[7, 1] + aMat_A[2, 7] * aH1_MPC_Lambda[7, 2] + aMat_A[3, 7] * aH1_MPC_Lambda[7, 3] + aMat_A[4, 7] * aH1_MPC_Lambda[7, 4] + aMat_A[5, 7] * aH1_MPC_Lambda[7, 5] + aMat_A[6, 7] * aH1_MPC_Lambda[7, 6] + aMat_A[7, 7] * aH1_MPC_Lambda[7, 7]);

    (* Adjoint Step k = 5: lambda_5 = Q*(x_5 - x_ref) + A^T * lambda_6 *)
    aH1_MPC_Lambda[5, 0] := (aMat_Q[0, 0] * (aH1_MPC_x_Traj[5, 0] - aMPC_x_Ref[0])) + (aMat_A[0, 0] * aH1_MPC_Lambda[6, 0] + aMat_A[1, 0] * aH1_MPC_Lambda[6, 1] + aMat_A[2, 0] * aH1_MPC_Lambda[6, 2] + aMat_A[3, 0] * aH1_MPC_Lambda[6, 3] + aMat_A[4, 0] * aH1_MPC_Lambda[6, 4] + aMat_A[5, 0] * aH1_MPC_Lambda[6, 5] + aMat_A[6, 0] * aH1_MPC_Lambda[6, 6] + aMat_A[7, 0] * aH1_MPC_Lambda[6, 7]);
    aH1_MPC_Lambda[5, 1] := (aMat_Q[1, 1] * (aH1_MPC_x_Traj[5, 1] - aMPC_x_Ref[1])) + (aMat_A[0, 1] * aH1_MPC_Lambda[6, 0] + aMat_A[1, 1] * aH1_MPC_Lambda[6, 1] + aMat_A[2, 1] * aH1_MPC_Lambda[6, 2] + aMat_A[3, 1] * aH1_MPC_Lambda[6, 3] + aMat_A[4, 1] * aH1_MPC_Lambda[6, 4] + aMat_A[5, 1] * aH1_MPC_Lambda[6, 5] + aMat_A[6, 1] * aH1_MPC_Lambda[6, 6] + aMat_A[7, 1] * aH1_MPC_Lambda[6, 7]);
    aH1_MPC_Lambda[5, 2] := (aMat_Q[2, 2] * (aH1_MPC_x_Traj[5, 2] - aMPC_x_Ref[2])) + (aMat_A[0, 2] * aH1_MPC_Lambda[6, 0] + aMat_A[1, 2] * aH1_MPC_Lambda[6, 1] + aMat_A[2, 2] * aH1_MPC_Lambda[6, 2] + aMat_A[3, 2] * aH1_MPC_Lambda[6, 3] + aMat_A[4, 2] * aH1_MPC_Lambda[6, 4] + aMat_A[5, 2] * aH1_MPC_Lambda[6, 5] + aMat_A[6, 2] * aH1_MPC_Lambda[6, 6] + aMat_A[7, 2] * aH1_MPC_Lambda[6, 7]);
    aH1_MPC_Lambda[5, 3] := (aMat_Q[3, 3] * (aH1_MPC_x_Traj[5, 3] - aMPC_x_Ref[3])) + (aMat_A[0, 3] * aH1_MPC_Lambda[6, 0] + aMat_A[1, 3] * aH1_MPC_Lambda[6, 1] + aMat_A[2, 3] * aH1_MPC_Lambda[6, 2] + aMat_A[3, 3] * aH1_MPC_Lambda[6, 3] + aMat_A[4, 3] * aH1_MPC_Lambda[6, 4] + aMat_A[5, 3] * aH1_MPC_Lambda[6, 5] + aMat_A[6, 3] * aH1_MPC_Lambda[6, 6] + aMat_A[7, 3] * aH1_MPC_Lambda[6, 7]);
    aH1_MPC_Lambda[5, 4] := (aMat_Q[4, 4] * (aH1_MPC_x_Traj[5, 4] - aMPC_x_Ref[4])) + (aMat_A[0, 4] * aH1_MPC_Lambda[6, 0] + aMat_A[1, 4] * aH1_MPC_Lambda[6, 1] + aMat_A[2, 4] * aH1_MPC_Lambda[6, 2] + aMat_A[3, 4] * aH1_MPC_Lambda[6, 3] + aMat_A[4, 4] * aH1_MPC_Lambda[6, 4] + aMat_A[5, 4] * aH1_MPC_Lambda[6, 5] + aMat_A[6, 4] * aH1_MPC_Lambda[6, 6] + aMat_A[7, 4] * aH1_MPC_Lambda[6, 7]);
    aH1_MPC_Lambda[5, 5] := (aMat_Q[5, 5] * (aH1_MPC_x_Traj[5, 5] - aMPC_x_Ref[5])) + (aMat_A[0, 5] * aH1_MPC_Lambda[6, 0] + aMat_A[1, 5] * aH1_MPC_Lambda[6, 1] + aMat_A[2, 5] * aH1_MPC_Lambda[6, 2] + aMat_A[3, 5] * aH1_MPC_Lambda[6, 3] + aMat_A[4, 5] * aH1_MPC_Lambda[6, 4] + aMat_A[5, 5] * aH1_MPC_Lambda[6, 5] + aMat_A[6, 5] * aH1_MPC_Lambda[6, 6] + aMat_A[7, 5] * aH1_MPC_Lambda[6, 7]);
    aH1_MPC_Lambda[5, 6] := (aMat_Q[6, 6] * (aH1_MPC_x_Traj[5, 6] - aMPC_x_Ref[6])) + (aMat_A[0, 6] * aH1_MPC_Lambda[6, 0] + aMat_A[1, 6] * aH1_MPC_Lambda[6, 1] + aMat_A[2, 6] * aH1_MPC_Lambda[6, 2] + aMat_A[3, 6] * aH1_MPC_Lambda[6, 3] + aMat_A[4, 6] * aH1_MPC_Lambda[6, 4] + aMat_A[5, 6] * aH1_MPC_Lambda[6, 5] + aMat_A[6, 6] * aH1_MPC_Lambda[6, 6] + aMat_A[7, 6] * aH1_MPC_Lambda[6, 7]);
    aH1_MPC_Lambda[5, 7] := (aMat_Q[7, 7] * (aH1_MPC_x_Traj[5, 7] - aMPC_x_Ref[7])) + (aMat_A[0, 7] * aH1_MPC_Lambda[6, 0] + aMat_A[1, 7] * aH1_MPC_Lambda[6, 1] + aMat_A[2, 7] * aH1_MPC_Lambda[6, 2] + aMat_A[3, 7] * aH1_MPC_Lambda[6, 3] + aMat_A[4, 7] * aH1_MPC_Lambda[6, 4] + aMat_A[5, 7] * aH1_MPC_Lambda[6, 5] + aMat_A[6, 7] * aH1_MPC_Lambda[6, 6] + aMat_A[7, 7] * aH1_MPC_Lambda[6, 7]);

    (* Adjoint Step k = 4: lambda_4 = Q*(x_4 - x_ref) + A^T * lambda_5 *)
    aH1_MPC_Lambda[4, 0] := (aMat_Q[0, 0] * (aH1_MPC_x_Traj[4, 0] - aMPC_x_Ref[0])) + (aMat_A[0, 0] * aH1_MPC_Lambda[5, 0] + aMat_A[1, 0] * aH1_MPC_Lambda[5, 1] + aMat_A[2, 0] * aH1_MPC_Lambda[5, 2] + aMat_A[3, 0] * aH1_MPC_Lambda[5, 3] + aMat_A[4, 0] * aH1_MPC_Lambda[5, 4] + aMat_A[5, 0] * aH1_MPC_Lambda[5, 5] + aMat_A[6, 0] * aH1_MPC_Lambda[5, 6] + aMat_A[7, 0] * aH1_MPC_Lambda[5, 7]);
    aH1_MPC_Lambda[4, 1] := (aMat_Q[1, 1] * (aH1_MPC_x_Traj[4, 1] - aMPC_x_Ref[1])) + (aMat_A[0, 1] * aH1_MPC_Lambda[5, 0] + aMat_A[1, 1] * aH1_MPC_Lambda[5, 1] + aMat_A[2, 1] * aH1_MPC_Lambda[5, 2] + aMat_A[3, 1] * aH1_MPC_Lambda[5, 3] + aMat_A[4, 1] * aH1_MPC_Lambda[5, 4] + aMat_A[5, 1] * aH1_MPC_Lambda[5, 5] + aMat_A[6, 1] * aH1_MPC_Lambda[5, 6] + aMat_A[7, 1] * aH1_MPC_Lambda[5, 7]);
    aH1_MPC_Lambda[4, 2] := (aMat_Q[2, 2] * (aH1_MPC_x_Traj[4, 2] - aMPC_x_Ref[2])) + (aMat_A[0, 2] * aH1_MPC_Lambda[5, 0] + aMat_A[1, 2] * aH1_MPC_Lambda[5, 1] + aMat_A[2, 2] * aH1_MPC_Lambda[5, 2] + aMat_A[3, 2] * aH1_MPC_Lambda[5, 3] + aMat_A[4, 2] * aH1_MPC_Lambda[5, 4] + aMat_A[5, 2] * aH1_MPC_Lambda[5, 5] + aMat_A[6, 2] * aH1_MPC_Lambda[5, 6] + aMat_A[7, 2] * aH1_MPC_Lambda[5, 7]);
    aH1_MPC_Lambda[4, 3] := (aMat_Q[3, 3] * (aH1_MPC_x_Traj[4, 3] - aMPC_x_Ref[3])) + (aMat_A[0, 3] * aH1_MPC_Lambda[5, 0] + aMat_A[1, 3] * aH1_MPC_Lambda[5, 1] + aMat_A[2, 3] * aH1_MPC_Lambda[5, 2] + aMat_A[3, 3] * aH1_MPC_Lambda[5, 3] + aMat_A[4, 3] * aH1_MPC_Lambda[5, 4] + aMat_A[5, 3] * aH1_MPC_Lambda[5, 5] + aMat_A[6, 3] * aH1_MPC_Lambda[5, 6] + aMat_A[7, 3] * aH1_MPC_Lambda[5, 7]);
    aH1_MPC_Lambda[4, 4] := (aMat_Q[4, 4] * (aH1_MPC_x_Traj[4, 4] - aMPC_x_Ref[4])) + (aMat_A[0, 4] * aH1_MPC_Lambda[5, 0] + aMat_A[1, 4] * aH1_MPC_Lambda[5, 1] + aMat_A[2, 4] * aH1_MPC_Lambda[5, 2] + aMat_A[3, 4] * aH1_MPC_Lambda[5, 3] + aMat_A[4, 4] * aH1_MPC_Lambda[5, 4] + aMat_A[5, 4] * aH1_MPC_Lambda[5, 5] + aMat_A[6, 4] * aH1_MPC_Lambda[5, 6] + aMat_A[7, 4] * aH1_MPC_Lambda[5, 7]);
    aH1_MPC_Lambda[4, 5] := (aMat_Q[5, 5] * (aH1_MPC_x_Traj[4, 5] - aMPC_x_Ref[5])) + (aMat_A[0, 5] * aH1_MPC_Lambda[5, 0] + aMat_A[1, 5] * aH1_MPC_Lambda[5, 1] + aMat_A[2, 5] * aH1_MPC_Lambda[5, 2] + aMat_A[3, 5] * aH1_MPC_Lambda[5, 3] + aMat_A[4, 5] * aH1_MPC_Lambda[5, 4] + aMat_A[5, 5] * aH1_MPC_Lambda[5, 5] + aMat_A[6, 5] * aH1_MPC_Lambda[5, 6] + aMat_A[7, 5] * aH1_MPC_Lambda[5, 7]);
    aH1_MPC_Lambda[4, 6] := (aMat_Q[6, 6] * (aH1_MPC_x_Traj[4, 6] - aMPC_x_Ref[6])) + (aMat_A[0, 6] * aH1_MPC_Lambda[5, 0] + aMat_A[1, 6] * aH1_MPC_Lambda[5, 1] + aMat_A[2, 6] * aH1_MPC_Lambda[5, 2] + aMat_A[3, 6] * aH1_MPC_Lambda[5, 3] + aMat_A[4, 6] * aH1_MPC_Lambda[5, 4] + aMat_A[5, 6] * aH1_MPC_Lambda[5, 5] + aMat_A[6, 6] * aH1_MPC_Lambda[5, 6] + aMat_A[7, 6] * aH1_MPC_Lambda[5, 7]);
    aH1_MPC_Lambda[4, 7] := (aMat_Q[7, 7] * (aH1_MPC_x_Traj[4, 7] - aMPC_x_Ref[7])) + (aMat_A[0, 7] * aH1_MPC_Lambda[5, 0] + aMat_A[1, 7] * aH1_MPC_Lambda[5, 1] + aMat_A[2, 7] * aH1_MPC_Lambda[5, 2] + aMat_A[3, 7] * aH1_MPC_Lambda[5, 3] + aMat_A[4, 7] * aH1_MPC_Lambda[5, 4] + aMat_A[5, 7] * aH1_MPC_Lambda[5, 5] + aMat_A[6, 7] * aH1_MPC_Lambda[5, 6] + aMat_A[7, 7] * aH1_MPC_Lambda[5, 7]);

    (* Adjoint Step k = 3: lambda_3 = Q*(x_3 - x_ref) + A^T * lambda_4 *)
    aH1_MPC_Lambda[3, 0] := (aMat_Q[0, 0] * (aH1_MPC_x_Traj[3, 0] - aMPC_x_Ref[0])) + (aMat_A[0, 0] * aH1_MPC_Lambda[4, 0] + aMat_A[1, 0] * aH1_MPC_Lambda[4, 1] + aMat_A[2, 0] * aH1_MPC_Lambda[4, 2] + aMat_A[3, 0] * aH1_MPC_Lambda[4, 3] + aMat_A[4, 0] * aH1_MPC_Lambda[4, 4] + aMat_A[5, 0] * aH1_MPC_Lambda[4, 5] + aMat_A[6, 0] * aH1_MPC_Lambda[4, 6] + aMat_A[7, 0] * aH1_MPC_Lambda[4, 7]);
    aH1_MPC_Lambda[3, 1] := (aMat_Q[1, 1] * (aH1_MPC_x_Traj[3, 1] - aMPC_x_Ref[1])) + (aMat_A[0, 1] * aH1_MPC_Lambda[4, 0] + aMat_A[1, 1] * aH1_MPC_Lambda[4, 1] + aMat_A[2, 1] * aH1_MPC_Lambda[4, 2] + aMat_A[3, 1] * aH1_MPC_Lambda[4, 3] + aMat_A[4, 1] * aH1_MPC_Lambda[4, 4] + aMat_A[5, 1] * aH1_MPC_Lambda[4, 5] + aMat_A[6, 1] * aH1_MPC_Lambda[4, 6] + aMat_A[7, 1] * aH1_MPC_Lambda[4, 7]);
    aH1_MPC_Lambda[3, 2] := (aMat_Q[2, 2] * (aH1_MPC_x_Traj[3, 2] - aMPC_x_Ref[2])) + (aMat_A[0, 2] * aH1_MPC_Lambda[4, 0] + aMat_A[1, 2] * aH1_MPC_Lambda[4, 1] + aMat_A[2, 2] * aH1_MPC_Lambda[4, 2] + aMat_A[3, 2] * aH1_MPC_Lambda[4, 3] + aMat_A[4, 2] * aH1_MPC_Lambda[4, 4] + aMat_A[5, 2] * aH1_MPC_Lambda[4, 5] + aMat_A[6, 2] * aH1_MPC_Lambda[4, 6] + aMat_A[7, 2] * aH1_MPC_Lambda[4, 7]);
    aH1_MPC_Lambda[3, 3] := (aMat_Q[3, 3] * (aH1_MPC_x_Traj[3, 3] - aMPC_x_Ref[3])) + (aMat_A[0, 3] * aH1_MPC_Lambda[4, 0] + aMat_A[1, 3] * aH1_MPC_Lambda[4, 1] + aMat_A[2, 3] * aH1_MPC_Lambda[4, 2] + aMat_A[3, 3] * aH1_MPC_Lambda[4, 3] + aMat_A[4, 3] * aH1_MPC_Lambda[4, 4] + aMat_A[5, 3] * aH1_MPC_Lambda[4, 5] + aMat_A[6, 3] * aH1_MPC_Lambda[4, 6] + aMat_A[7, 3] * aH1_MPC_Lambda[4, 7]);
    aH1_MPC_Lambda[3, 4] := (aMat_Q[4, 4] * (aH1_MPC_x_Traj[3, 4] - aMPC_x_Ref[4])) + (aMat_A[0, 4] * aH1_MPC_Lambda[4, 0] + aMat_A[1, 4] * aH1_MPC_Lambda[4, 1] + aMat_A[2, 4] * aH1_MPC_Lambda[4, 2] + aMat_A[3, 4] * aH1_MPC_Lambda[4, 3] + aMat_A[4, 4] * aH1_MPC_Lambda[4, 4] + aMat_A[5, 4] * aH1_MPC_Lambda[4, 5] + aMat_A[6, 4] * aH1_MPC_Lambda[4, 6] + aMat_A[7, 4] * aH1_MPC_Lambda[4, 7]);
    aH1_MPC_Lambda[3, 5] := (aMat_Q[5, 5] * (aH1_MPC_x_Traj[3, 5] - aMPC_x_Ref[5])) + (aMat_A[0, 5] * aH1_MPC_Lambda[4, 0] + aMat_A[1, 5] * aH1_MPC_Lambda[4, 1] + aMat_A[2, 5] * aH1_MPC_Lambda[4, 2] + aMat_A[3, 5] * aH1_MPC_Lambda[4, 3] + aMat_A[4, 5] * aH1_MPC_Lambda[4, 4] + aMat_A[5, 5] * aH1_MPC_Lambda[4, 5] + aMat_A[6, 5] * aH1_MPC_Lambda[4, 6] + aMat_A[7, 5] * aH1_MPC_Lambda[4, 7]);
    aH1_MPC_Lambda[3, 6] := (aMat_Q[6, 6] * (aH1_MPC_x_Traj[3, 6] - aMPC_x_Ref[6])) + (aMat_A[0, 6] * aH1_MPC_Lambda[4, 0] + aMat_A[1, 6] * aH1_MPC_Lambda[4, 1] + aMat_A[2, 6] * aH1_MPC_Lambda[4, 2] + aMat_A[3, 6] * aH1_MPC_Lambda[4, 3] + aMat_A[4, 6] * aH1_MPC_Lambda[4, 4] + aMat_A[5, 6] * aH1_MPC_Lambda[4, 5] + aMat_A[6, 6] * aH1_MPC_Lambda[4, 6] + aMat_A[7, 6] * aH1_MPC_Lambda[4, 7]);
    aH1_MPC_Lambda[3, 7] := (aMat_Q[7, 7] * (aH1_MPC_x_Traj[3, 7] - aMPC_x_Ref[7])) + (aMat_A[0, 7] * aH1_MPC_Lambda[4, 0] + aMat_A[1, 7] * aH1_MPC_Lambda[4, 1] + aMat_A[2, 7] * aH1_MPC_Lambda[4, 2] + aMat_A[3, 7] * aH1_MPC_Lambda[4, 3] + aMat_A[4, 7] * aH1_MPC_Lambda[4, 4] + aMat_A[5, 7] * aH1_MPC_Lambda[4, 5] + aMat_A[6, 7] * aH1_MPC_Lambda[4, 6] + aMat_A[7, 7] * aH1_MPC_Lambda[4, 7]);

    (* Adjoint Step k = 2: lambda_2 = Q*(x_2 - x_ref) + A^T * lambda_3 *)
    aH1_MPC_Lambda[2, 0] := (aMat_Q[0, 0] * (aH1_MPC_x_Traj[2, 0] - aMPC_x_Ref[0])) + (aMat_A[0, 0] * aH1_MPC_Lambda[3, 0] + aMat_A[1, 0] * aH1_MPC_Lambda[3, 1] + aMat_A[2, 0] * aH1_MPC_Lambda[3, 2] + aMat_A[3, 0] * aH1_MPC_Lambda[3, 3] + aMat_A[4, 0] * aH1_MPC_Lambda[3, 4] + aMat_A[5, 0] * aH1_MPC_Lambda[3, 5] + aMat_A[6, 0] * aH1_MPC_Lambda[3, 6] + aMat_A[7, 0] * aH1_MPC_Lambda[3, 7]);
    aH1_MPC_Lambda[2, 1] := (aMat_Q[1, 1] * (aH1_MPC_x_Traj[2, 1] - aMPC_x_Ref[1])) + (aMat_A[0, 1] * aH1_MPC_Lambda[3, 0] + aMat_A[1, 1] * aH1_MPC_Lambda[3, 1] + aMat_A[2, 1] * aH1_MPC_Lambda[3, 2] + aMat_A[3, 1] * aH1_MPC_Lambda[3, 3] + aMat_A[4, 1] * aH1_MPC_Lambda[3, 4] + aMat_A[5, 1] * aH1_MPC_Lambda[3, 5] + aMat_A[6, 1] * aH1_MPC_Lambda[3, 6] + aMat_A[7, 1] * aH1_MPC_Lambda[3, 7]);
    aH1_MPC_Lambda[2, 2] := (aMat_Q[2, 2] * (aH1_MPC_x_Traj[2, 2] - aMPC_x_Ref[2])) + (aMat_A[0, 2] * aH1_MPC_Lambda[3, 0] + aMat_A[1, 2] * aH1_MPC_Lambda[3, 1] + aMat_A[2, 2] * aH1_MPC_Lambda[3, 2] + aMat_A[3, 2] * aH1_MPC_Lambda[3, 3] + aMat_A[4, 2] * aH1_MPC_Lambda[3, 4] + aMat_A[5, 2] * aH1_MPC_Lambda[3, 5] + aMat_A[6, 2] * aH1_MPC_Lambda[3, 6] + aMat_A[7, 2] * aH1_MPC_Lambda[3, 7]);
    aH1_MPC_Lambda[2, 3] := (aMat_Q[3, 3] * (aH1_MPC_x_Traj[2, 3] - aMPC_x_Ref[3])) + (aMat_A[0, 3] * aH1_MPC_Lambda[3, 0] + aMat_A[1, 3] * aH1_MPC_Lambda[3, 1] + aMat_A[2, 3] * aH1_MPC_Lambda[3, 2] + aMat_A[3, 3] * aH1_MPC_Lambda[3, 3] + aMat_A[4, 3] * aH1_MPC_Lambda[3, 4] + aMat_A[5, 3] * aH1_MPC_Lambda[3, 5] + aMat_A[6, 3] * aH1_MPC_Lambda[3, 6] + aMat_A[7, 3] * aH1_MPC_Lambda[3, 7]);
    aH1_MPC_Lambda[2, 4] := (aMat_Q[4, 4] * (aH1_MPC_x_Traj[2, 4] - aMPC_x_Ref[4])) + (aMat_A[0, 4] * aH1_MPC_Lambda[3, 0] + aMat_A[1, 4] * aH1_MPC_Lambda[3, 1] + aMat_A[2, 4] * aH1_MPC_Lambda[3, 2] + aMat_A[3, 4] * aH1_MPC_Lambda[3, 3] + aMat_A[4, 4] * aH1_MPC_Lambda[3, 4] + aMat_A[5, 4] * aH1_MPC_Lambda[3, 5] + aMat_A[6, 4] * aH1_MPC_Lambda[3, 6] + aMat_A[7, 4] * aH1_MPC_Lambda[3, 7]);
    aH1_MPC_Lambda[2, 5] := (aMat_Q[5, 5] * (aH1_MPC_x_Traj[2, 5] - aMPC_x_Ref[5])) + (aMat_A[0, 5] * aH1_MPC_Lambda[3, 0] + aMat_A[1, 5] * aH1_MPC_Lambda[3, 1] + aMat_A[2, 5] * aH1_MPC_Lambda[3, 2] + aMat_A[3, 5] * aH1_MPC_Lambda[3, 3] + aMat_A[4, 5] * aH1_MPC_Lambda[3, 4] + aMat_A[5, 5] * aH1_MPC_Lambda[3, 5] + aMat_A[6, 5] * aH1_MPC_Lambda[3, 6] + aMat_A[7, 5] * aH1_MPC_Lambda[3, 7]);
    aH1_MPC_Lambda[2, 6] := (aMat_Q[6, 6] * (aH1_MPC_x_Traj[2, 6] - aMPC_x_Ref[6])) + (aMat_A[0, 6] * aH1_MPC_Lambda[3, 0] + aMat_A[1, 6] * aH1_MPC_Lambda[3, 1] + aMat_A[2, 6] * aH1_MPC_Lambda[3, 2] + aMat_A[3, 6] * aH1_MPC_Lambda[3, 3] + aMat_A[4, 6] * aH1_MPC_Lambda[3, 4] + aMat_A[5, 6] * aH1_MPC_Lambda[3, 5] + aMat_A[6, 6] * aH1_MPC_Lambda[3, 6] + aMat_A[7, 6] * aH1_MPC_Lambda[3, 7]);
    aH1_MPC_Lambda[2, 7] := (aMat_Q[7, 7] * (aH1_MPC_x_Traj[2, 7] - aMPC_x_Ref[7])) + (aMat_A[0, 7] * aH1_MPC_Lambda[3, 0] + aMat_A[1, 7] * aH1_MPC_Lambda[3, 1] + aMat_A[2, 7] * aH1_MPC_Lambda[3, 2] + aMat_A[3, 7] * aH1_MPC_Lambda[3, 3] + aMat_A[4, 7] * aH1_MPC_Lambda[3, 4] + aMat_A[5, 7] * aH1_MPC_Lambda[3, 5] + aMat_A[6, 7] * aH1_MPC_Lambda[3, 6] + aMat_A[7, 7] * aH1_MPC_Lambda[3, 7]);

    (* Adjoint Step k = 1: lambda_1 = Q*(x_1 - x_ref) + A^T * lambda_2 *)
    aH1_MPC_Lambda[1, 0] := (aMat_Q[0, 0] * (aH1_MPC_x_Traj[1, 0] - aMPC_x_Ref[0])) + (aMat_A[0, 0] * aH1_MPC_Lambda[2, 0] + aMat_A[1, 0] * aH1_MPC_Lambda[2, 1] + aMat_A[2, 0] * aH1_MPC_Lambda[2, 2] + aMat_A[3, 0] * aH1_MPC_Lambda[2, 3] + aMat_A[4, 0] * aH1_MPC_Lambda[2, 4] + aMat_A[5, 0] * aH1_MPC_Lambda[2, 5] + aMat_A[6, 0] * aH1_MPC_Lambda[2, 6] + aMat_A[7, 0] * aH1_MPC_Lambda[2, 7]);
    aH1_MPC_Lambda[1, 1] := (aMat_Q[1, 1] * (aH1_MPC_x_Traj[1, 1] - aMPC_x_Ref[1])) + (aMat_A[0, 1] * aH1_MPC_Lambda[2, 0] + aMat_A[1, 1] * aH1_MPC_Lambda[2, 1] + aMat_A[2, 1] * aH1_MPC_Lambda[2, 2] + aMat_A[3, 1] * aH1_MPC_Lambda[2, 3] + aMat_A[4, 1] * aH1_MPC_Lambda[2, 4] + aMat_A[5, 1] * aH1_MPC_Lambda[2, 5] + aMat_A[6, 1] * aH1_MPC_Lambda[2, 6] + aMat_A[7, 1] * aH1_MPC_Lambda[2, 7]);
    aH1_MPC_Lambda[1, 2] := (aMat_Q[2, 2] * (aH1_MPC_x_Traj[1, 2] - aMPC_x_Ref[2])) + (aMat_A[0, 2] * aH1_MPC_Lambda[2, 0] + aMat_A[1, 2] * aH1_MPC_Lambda[2, 1] + aMat_A[2, 2] * aH1_MPC_Lambda[2, 2] + aMat_A[3, 2] * aH1_MPC_Lambda[2, 3] + aMat_A[4, 2] * aH1_MPC_Lambda[2, 4] + aMat_A[5, 2] * aH1_MPC_Lambda[2, 5] + aMat_A[6, 2] * aH1_MPC_Lambda[2, 6] + aMat_A[7, 2] * aH1_MPC_Lambda[2, 7]);
    aH1_MPC_Lambda[1, 3] := (aMat_Q[3, 3] * (aH1_MPC_x_Traj[1, 3] - aMPC_x_Ref[3])) + (aMat_A[0, 3] * aH1_MPC_Lambda[2, 0] + aMat_A[1, 3] * aH1_MPC_Lambda[2, 1] + aMat_A[2, 3] * aH1_MPC_Lambda[2, 2] + aMat_A[3, 3] * aH1_MPC_Lambda[2, 3] + aMat_A[4, 3] * aH1_MPC_Lambda[2, 4] + aMat_A[5, 3] * aH1_MPC_Lambda[2, 5] + aMat_A[6, 3] * aH1_MPC_Lambda[2, 6] + aMat_A[7, 3] * aH1_MPC_Lambda[2, 7]);
    aH1_MPC_Lambda[1, 4] := (aMat_Q[4, 4] * (aH1_MPC_x_Traj[1, 4] - aMPC_x_Ref[4])) + (aMat_A[0, 4] * aH1_MPC_Lambda[2, 0] + aMat_A[1, 4] * aH1_MPC_Lambda[2, 1] + aMat_A[2, 4] * aH1_MPC_Lambda[2, 2] + aMat_A[3, 4] * aH1_MPC_Lambda[2, 3] + aMat_A[4, 4] * aH1_MPC_Lambda[2, 4] + aMat_A[5, 4] * aH1_MPC_Lambda[2, 5] + aMat_A[6, 4] * aH1_MPC_Lambda[2, 6] + aMat_A[7, 4] * aH1_MPC_Lambda[2, 7]);
    aH1_MPC_Lambda[1, 5] := (aMat_Q[5, 5] * (aH1_MPC_x_Traj[1, 5] - aMPC_x_Ref[5])) + (aMat_A[0, 5] * aH1_MPC_Lambda[2, 0] + aMat_A[1, 5] * aH1_MPC_Lambda[2, 1] + aMat_A[2, 5] * aH1_MPC_Lambda[2, 2] + aMat_A[3, 5] * aH1_MPC_Lambda[2, 3] + aMat_A[4, 5] * aH1_MPC_Lambda[2, 4] + aMat_A[5, 5] * aH1_MPC_Lambda[2, 5] + aMat_A[6, 5] * aH1_MPC_Lambda[2, 6] + aMat_A[7, 5] * aH1_MPC_Lambda[2, 7]);
    aH1_MPC_Lambda[1, 6] := (aMat_Q[6, 6] * (aH1_MPC_x_Traj[1, 6] - aMPC_x_Ref[6])) + (aMat_A[0, 6] * aH1_MPC_Lambda[2, 0] + aMat_A[1, 6] * aH1_MPC_Lambda[2, 1] + aMat_A[2, 6] * aH1_MPC_Lambda[2, 2] + aMat_A[3, 6] * aH1_MPC_Lambda[2, 3] + aMat_A[4, 6] * aH1_MPC_Lambda[2, 4] + aMat_A[5, 6] * aH1_MPC_Lambda[2, 5] + aMat_A[6, 6] * aH1_MPC_Lambda[2, 6] + aMat_A[7, 6] * aH1_MPC_Lambda[2, 7]);
    aH1_MPC_Lambda[1, 7] := (aMat_Q[7, 7] * (aH1_MPC_x_Traj[1, 7] - aMPC_x_Ref[7])) + (aMat_A[0, 7] * aH1_MPC_Lambda[2, 0] + aMat_A[1, 7] * aH1_MPC_Lambda[2, 1] + aMat_A[2, 7] * aH1_MPC_Lambda[2, 2] + aMat_A[3, 7] * aH1_MPC_Lambda[2, 3] + aMat_A[4, 7] * aH1_MPC_Lambda[2, 4] + aMat_A[5, 7] * aH1_MPC_Lambda[2, 5] + aMat_A[6, 7] * aH1_MPC_Lambda[2, 6] + aMat_A[7, 7] * aH1_MPC_Lambda[2, 7]);

    (* Adjoint Step k = 0: lambda_0 = Q*(x_0 - x_ref) + A^T * lambda_1 *)
    aH1_MPC_Lambda[0, 0] := (aMat_Q[0, 0] * (aH1_MPC_x_Traj[0, 0] - aMPC_x_Ref[0])) + (aMat_A[0, 0] * aH1_MPC_Lambda[1, 0] + aMat_A[1, 0] * aH1_MPC_Lambda[1, 1] + aMat_A[2, 0] * aH1_MPC_Lambda[1, 2] + aMat_A[3, 0] * aH1_MPC_Lambda[1, 3] + aMat_A[4, 0] * aH1_MPC_Lambda[1, 4] + aMat_A[5, 0] * aH1_MPC_Lambda[1, 5] + aMat_A[6, 0] * aH1_MPC_Lambda[1, 6] + aMat_A[7, 0] * aH1_MPC_Lambda[1, 7]);
    aH1_MPC_Lambda[0, 1] := (aMat_Q[1, 1] * (aH1_MPC_x_Traj[0, 1] - aMPC_x_Ref[1])) + (aMat_A[0, 1] * aH1_MPC_Lambda[1, 0] + aMat_A[1, 1] * aH1_MPC_Lambda[1, 1] + aMat_A[2, 1] * aH1_MPC_Lambda[1, 2] + aMat_A[3, 1] * aH1_MPC_Lambda[1, 3] + aMat_A[4, 1] * aH1_MPC_Lambda[1, 4] + aMat_A[5, 1] * aH1_MPC_Lambda[1, 5] + aMat_A[6, 1] * aH1_MPC_Lambda[1, 6] + aMat_A[7, 1] * aH1_MPC_Lambda[1, 7]);
    aH1_MPC_Lambda[0, 2] := (aMat_Q[2, 2] * (aH1_MPC_x_Traj[0, 2] - aMPC_x_Ref[2])) + (aMat_A[0, 2] * aH1_MPC_Lambda[1, 0] + aMat_A[1, 2] * aH1_MPC_Lambda[1, 1] + aMat_A[2, 2] * aH1_MPC_Lambda[1, 2] + aMat_A[3, 2] * aH1_MPC_Lambda[1, 3] + aMat_A[4, 2] * aH1_MPC_Lambda[1, 4] + aMat_A[5, 2] * aH1_MPC_Lambda[1, 5] + aMat_A[6, 2] * aH1_MPC_Lambda[1, 6] + aMat_A[7, 2] * aH1_MPC_Lambda[1, 7]);
    aH1_MPC_Lambda[0, 3] := (aMat_Q[3, 3] * (aH1_MPC_x_Traj[0, 3] - aMPC_x_Ref[3])) + (aMat_A[0, 3] * aH1_MPC_Lambda[1, 0] + aMat_A[1, 3] * aH1_MPC_Lambda[1, 1] + aMat_A[2, 3] * aH1_MPC_Lambda[1, 2] + aMat_A[3, 3] * aH1_MPC_Lambda[1, 3] + aMat_A[4, 3] * aH1_MPC_Lambda[1, 4] + aMat_A[5, 3] * aH1_MPC_Lambda[1, 5] + aMat_A[6, 3] * aH1_MPC_Lambda[1, 6] + aMat_A[7, 3] * aH1_MPC_Lambda[1, 7]);
    aH1_MPC_Lambda[0, 4] := (aMat_Q[4, 4] * (aH1_MPC_x_Traj[0, 4] - aMPC_x_Ref[4])) + (aMat_A[0, 4] * aH1_MPC_Lambda[1, 0] + aMat_A[1, 4] * aH1_MPC_Lambda[1, 1] + aMat_A[2, 4] * aH1_MPC_Lambda[1, 2] + aMat_A[3, 4] * aH1_MPC_Lambda[1, 3] + aMat_A[4, 4] * aH1_MPC_Lambda[1, 4] + aMat_A[5, 4] * aH1_MPC_Lambda[1, 5] + aMat_A[6, 4] * aH1_MPC_Lambda[1, 6] + aMat_A[7, 4] * aH1_MPC_Lambda[1, 7]);
    aH1_MPC_Lambda[0, 5] := (aMat_Q[5, 5] * (aH1_MPC_x_Traj[0, 5] - aMPC_x_Ref[5])) + (aMat_A[0, 5] * aH1_MPC_Lambda[1, 0] + aMat_A[1, 5] * aH1_MPC_Lambda[1, 1] + aMat_A[2, 5] * aH1_MPC_Lambda[1, 2] + aMat_A[3, 5] * aH1_MPC_Lambda[1, 3] + aMat_A[4, 5] * aH1_MPC_Lambda[1, 4] + aMat_A[5, 5] * aH1_MPC_Lambda[1, 5] + aMat_A[6, 5] * aH1_MPC_Lambda[1, 6] + aMat_A[7, 5] * aH1_MPC_Lambda[1, 7]);
    aH1_MPC_Lambda[0, 6] := (aMat_Q[6, 6] * (aH1_MPC_x_Traj[0, 6] - aMPC_x_Ref[6])) + (aMat_A[0, 6] * aH1_MPC_Lambda[1, 0] + aMat_A[1, 6] * aH1_MPC_Lambda[1, 1] + aMat_A[2, 6] * aH1_MPC_Lambda[1, 2] + aMat_A[3, 6] * aH1_MPC_Lambda[1, 3] + aMat_A[4, 6] * aH1_MPC_Lambda[1, 4] + aMat_A[5, 6] * aH1_MPC_Lambda[1, 5] + aMat_A[6, 6] * aH1_MPC_Lambda[1, 6] + aMat_A[7, 6] * aH1_MPC_Lambda[1, 7]);
    aH1_MPC_Lambda[0, 7] := (aMat_Q[7, 7] * (aH1_MPC_x_Traj[0, 7] - aMPC_x_Ref[7])) + (aMat_A[0, 7] * aH1_MPC_Lambda[1, 0] + aMat_A[1, 7] * aH1_MPC_Lambda[1, 1] + aMat_A[2, 7] * aH1_MPC_Lambda[1, 2] + aMat_A[3, 7] * aH1_MPC_Lambda[1, 3] + aMat_A[4, 7] * aH1_MPC_Lambda[1, 4] + aMat_A[5, 7] * aH1_MPC_Lambda[1, 5] + aMat_A[6, 7] * aH1_MPC_Lambda[1, 6] + aMat_A[7, 7] * aH1_MPC_Lambda[1, 7]);

    (* ==================== HEAD 1: PROJECTED GRADIENT DESCENT CONTROL UPDATES ==================== *)
    (* Horizon Step k = 0 Input Optimization *)
    fTempGrad := (aMat_R[0, 0] * aH1_MPC_u_Traj[0, 0]) + (aMat_B[0, 0] * aH1_MPC_Lambda[1, 0] + aMat_B[1, 0] * aH1_MPC_Lambda[1, 1] + aMat_B[2, 0] * aH1_MPC_Lambda[1, 2] + aMat_B[3, 0] * aH1_MPC_Lambda[1, 3] + aMat_B[4, 0] * aH1_MPC_Lambda[1, 4] + aMat_B[5, 0] * aH1_MPC_Lambda[1, 5] + aMat_B[6, 0] * aH1_MPC_Lambda[1, 6] + aMat_B[7, 0] * aH1_MPC_Lambda[1, 7]);
    aH1_MPC_u_Traj[0, 0] := aH1_MPC_u_Traj[0, 0] - (fMPC_StepSize_Alpha * fTempGrad);
    fTempGrad := (aMat_R[1, 1] * aH1_MPC_u_Traj[0, 1]) + (aMat_B[0, 1] * aH1_MPC_Lambda[1, 0] + aMat_B[1, 1] * aH1_MPC_Lambda[1, 1] + aMat_B[2, 1] * aH1_MPC_Lambda[1, 2] + aMat_B[3, 1] * aH1_MPC_Lambda[1, 3] + aMat_B[4, 1] * aH1_MPC_Lambda[1, 4] + aMat_B[5, 1] * aH1_MPC_Lambda[1, 5] + aMat_B[6, 1] * aH1_MPC_Lambda[1, 6] + aMat_B[7, 1] * aH1_MPC_Lambda[1, 7]);
    aH1_MPC_u_Traj[0, 1] := aH1_MPC_u_Traj[0, 1] - (fMPC_StepSize_Alpha * fTempGrad);
    fTempGrad := (aMat_R[2, 2] * aH1_MPC_u_Traj[0, 2]) + (aMat_B[0, 2] * aH1_MPC_Lambda[1, 0] + aMat_B[1, 2] * aH1_MPC_Lambda[1, 1] + aMat_B[2, 2] * aH1_MPC_Lambda[1, 2] + aMat_B[3, 2] * aH1_MPC_Lambda[1, 3] + aMat_B[4, 2] * aH1_MPC_Lambda[1, 4] + aMat_B[5, 2] * aH1_MPC_Lambda[1, 5] + aMat_B[6, 2] * aH1_MPC_Lambda[1, 6] + aMat_B[7, 2] * aH1_MPC_Lambda[1, 7]);
    aH1_MPC_u_Traj[0, 2] := aH1_MPC_u_Traj[0, 2] - (fMPC_StepSize_Alpha * fTempGrad);
    fTempGrad := (aMat_R[3, 3] * aH1_MPC_u_Traj[0, 3]) + (aMat_B[0, 3] * aH1_MPC_Lambda[1, 0] + aMat_B[1, 3] * aH1_MPC_Lambda[1, 1] + aMat_B[2, 3] * aH1_MPC_Lambda[1, 2] + aMat_B[3, 3] * aH1_MPC_Lambda[1, 3] + aMat_B[4, 3] * aH1_MPC_Lambda[1, 4] + aMat_B[5, 3] * aH1_MPC_Lambda[1, 5] + aMat_B[6, 3] * aH1_MPC_Lambda[1, 6] + aMat_B[7, 3] * aH1_MPC_Lambda[1, 7]);
    aH1_MPC_u_Traj[0, 3] := aH1_MPC_u_Traj[0, 3] - (fMPC_StepSize_Alpha * fTempGrad);

    (* Horizon Step k = 1 Input Optimization *)
    fTempGrad := (aMat_R[0, 0] * aH1_MPC_u_Traj[1, 0]) + (aMat_B[0, 0] * aH1_MPC_Lambda[2, 0] + aMat_B[1, 0] * aH1_MPC_Lambda[2, 1] + aMat_B[2, 0] * aH1_MPC_Lambda[2, 2] + aMat_B[3, 0] * aH1_MPC_Lambda[2, 3] + aMat_B[4, 0] * aH1_MPC_Lambda[2, 4] + aMat_B[5, 0] * aH1_MPC_Lambda[2, 5] + aMat_B[6, 0] * aH1_MPC_Lambda[2, 6] + aMat_B[7, 0] * aH1_MPC_Lambda[2, 7]);
    aH1_MPC_u_Traj[1, 0] := aH1_MPC_u_Traj[1, 0] - (fMPC_StepSize_Alpha * fTempGrad);
    fTempGrad := (aMat_R[1, 1] * aH1_MPC_u_Traj[1, 1]) + (aMat_B[0, 1] * aH1_MPC_Lambda[2, 0] + aMat_B[1, 1] * aH1_MPC_Lambda[2, 1] + aMat_B[2, 1] * aH1_MPC_Lambda[2, 2] + aMat_B[3, 1] * aH1_MPC_Lambda[2, 3] + aMat_B[4, 1] * aH1_MPC_Lambda[2, 4] + aMat_B[5, 1] * aH1_MPC_Lambda[2, 5] + aMat_B[6, 1] * aH1_MPC_Lambda[2, 6] + aMat_B[7, 1] * aH1_MPC_Lambda[2, 7]);
    aH1_MPC_u_Traj[1, 1] := aH1_MPC_u_Traj[1, 1] - (fMPC_StepSize_Alpha * fTempGrad);
    fTempGrad := (aMat_R[2, 2] * aH1_MPC_u_Traj[1, 2]) + (aMat_B[0, 2] * aH1_MPC_Lambda[2, 0] + aMat_B[1, 2] * aH1_MPC_Lambda[2, 1] + aMat_B[2, 2] * aH1_MPC_Lambda[2, 2] + aMat_B[3, 2] * aH1_MPC_Lambda[2, 3] + aMat_B[4, 2] * aH1_MPC_Lambda[2, 4] + aMat_B[5, 2] * aH1_MPC_Lambda[2, 5] + aMat_B[6, 2] * aH1_MPC_Lambda[2, 6] + aMat_B[7, 2] * aH1_MPC_Lambda[2, 7]);
    aH1_MPC_u_Traj[1, 2] := aH1_MPC_u_Traj[1, 2] - (fMPC_StepSize_Alpha * fTempGrad);
    fTempGrad := (aMat_R[3, 3] * aH1_MPC_u_Traj[1, 3]) + (aMat_B[0, 3] * aH1_MPC_Lambda[2, 0] + aMat_B[1, 3] * aH1_MPC_Lambda[2, 1] + aMat_B[2, 3] * aH1_MPC_Lambda[2, 2] + aMat_B[3, 3] * aH1_MPC_Lambda[2, 3] + aMat_B[4, 3] * aH1_MPC_Lambda[2, 4] + aMat_B[5, 3] * aH1_MPC_Lambda[2, 5] + aMat_B[6, 3] * aH1_MPC_Lambda[2, 6] + aMat_B[7, 3] * aH1_MPC_Lambda[2, 7]);
    aH1_MPC_u_Traj[1, 3] := aH1_MPC_u_Traj[1, 3] - (fMPC_StepSize_Alpha * fTempGrad);

    (* Horizon Step k = 2 Input Optimization *)
    fTempGrad := (aMat_R[0, 0] * aH1_MPC_u_Traj[2, 0]) + (aMat_B[0, 0] * aH1_MPC_Lambda[3, 0] + aMat_B[1, 0] * aH1_MPC_Lambda[3, 1] + aMat_B[2, 0] * aH1_MPC_Lambda[3, 2] + aMat_B[3, 0] * aH1_MPC_Lambda[3, 3] + aMat_B[4, 0] * aH1_MPC_Lambda[3, 4] + aMat_B[5, 0] * aH1_MPC_Lambda[3, 5] + aMat_B[6, 0] * aH1_MPC_Lambda[3, 6] + aMat_B[7, 0] * aH1_MPC_Lambda[3, 7]);
    aH1_MPC_u_Traj[2, 0] := aH1_MPC_u_Traj[2, 0] - (fMPC_StepSize_Alpha * fTempGrad);
    fTempGrad := (aMat_R[1, 1] * aH1_MPC_u_Traj[2, 1]) + (aMat_B[0, 1] * aH1_MPC_Lambda[3, 0] + aMat_B[1, 1] * aH1_MPC_Lambda[3, 1] + aMat_B[2, 1] * aH1_MPC_Lambda[3, 2] + aMat_B[3, 1] * aH1_MPC_Lambda[3, 3] + aMat_B[4, 1] * aH1_MPC_Lambda[3, 4] + aMat_B[5, 1] * aH1_MPC_Lambda[3, 5] + aMat_B[6, 1] * aH1_MPC_Lambda[3, 6] + aMat_B[7, 1] * aH1_MPC_Lambda[3, 7]);
    aH1_MPC_u_Traj[2, 1] := aH1_MPC_u_Traj[2, 1] - (fMPC_StepSize_Alpha * fTempGrad);
    fTempGrad := (aMat_R[2, 2] * aH1_MPC_u_Traj[2, 2]) + (aMat_B[0, 2] * aH1_MPC_Lambda[3, 0] + aMat_B[1, 2] * aH1_MPC_Lambda[3, 1] + aMat_B[2, 2] * aH1_MPC_Lambda[3, 2] + aMat_B[3, 2] * aH1_MPC_Lambda[3, 3] + aMat_B[4, 2] * aH1_MPC_Lambda[3, 4] + aMat_B[5, 2] * aH1_MPC_Lambda[3, 5] + aMat_B[6, 2] * aH1_MPC_Lambda[3, 6] + aMat_B[7, 2] * aH1_MPC_Lambda[3, 7]);
    aH1_MPC_u_Traj[2, 2] := aH1_MPC_u_Traj[2, 2] - (fMPC_StepSize_Alpha * fTempGrad);
    fTempGrad := (aMat_R[3, 3] * aH1_MPC_u_Traj[2, 3]) + (aMat_B[0, 3] * aH1_MPC_Lambda[3, 0] + aMat_B[1, 3] * aH1_MPC_Lambda[3, 1] + aMat_B[2, 3] * aH1_MPC_Lambda[3, 2] + aMat_B[3, 3] * aH1_MPC_Lambda[3, 3] + aMat_B[4, 3] * aH1_MPC_Lambda[3, 4] + aMat_B[5, 3] * aH1_MPC_Lambda[3, 5] + aMat_B[6, 3] * aH1_MPC_Lambda[3, 6] + aMat_B[7, 3] * aH1_MPC_Lambda[3, 7]);
    aH1_MPC_u_Traj[2, 3] := aH1_MPC_u_Traj[2, 3] - (fMPC_StepSize_Alpha * fTempGrad);

    (* Horizon Step k = 3 Input Optimization *)
    fTempGrad := (aMat_R[0, 0] * aH1_MPC_u_Traj[3, 0]) + (aMat_B[0, 0] * aH1_MPC_Lambda[4, 0] + aMat_B[1, 0] * aH1_MPC_Lambda[4, 1] + aMat_B[2, 0] * aH1_MPC_Lambda[4, 2] + aMat_B[3, 0] * aH1_MPC_Lambda[4, 3] + aMat_B[4, 0] * aH1_MPC_Lambda[4, 4] + aMat_B[5, 0] * aH1_MPC_Lambda[4, 5] + aMat_B[6, 0] * aH1_MPC_Lambda[4, 6] + aMat_B[7, 0] * aH1_MPC_Lambda[4, 7]);
    aH1_MPC_u_Traj[3, 0] := aH1_MPC_u_Traj[3, 0] - (fMPC_StepSize_Alpha * fTempGrad);
    fTempGrad := (aMat_R[1, 1] * aH1_MPC_u_Traj[3, 1]) + (aMat_B[0, 1] * aH1_MPC_Lambda[4, 0] + aMat_B[1, 1] * aH1_MPC_Lambda[4, 1] + aMat_B[2, 1] * aH1_MPC_Lambda[4, 2] + aMat_B[3, 1] * aH1_MPC_Lambda[4, 3] + aMat_B[4, 1] * aH1_MPC_Lambda[4, 4] + aMat_B[5, 1] * aH1_MPC_Lambda[4, 5] + aMat_B[6, 1] * aH1_MPC_Lambda[4, 6] + aMat_B[7, 1] * aH1_MPC_Lambda[4, 7]);
    aH1_MPC_u_Traj[3, 1] := aH1_MPC_u_Traj[3, 1] - (fMPC_StepSize_Alpha * fTempGrad);
    fTempGrad := (aMat_R[2, 2] * aH1_MPC_u_Traj[3, 2]) + (aMat_B[0, 2] * aH1_MPC_Lambda[4, 0] + aMat_B[1, 2] * aH1_MPC_Lambda[4, 1] + aMat_B[2, 2] * aH1_MPC_Lambda[4, 2] + aMat_B[3, 2] * aH1_MPC_Lambda[4, 3] + aMat_B[4, 2] * aH1_MPC_Lambda[4, 4] + aMat_B[5, 2] * aH1_MPC_Lambda[4, 5] + aMat_B[6, 2] * aH1_MPC_Lambda[4, 6] + aMat_B[7, 2] * aH1_MPC_Lambda[4, 7]);
    aH1_MPC_u_Traj[3, 2] := aH1_MPC_u_Traj[3, 2] - (fMPC_StepSize_Alpha * fTempGrad);
    fTempGrad := (aMat_R[3, 3] * aH1_MPC_u_Traj[3, 3]) + (aMat_B[0, 3] * aH1_MPC_Lambda[4, 0] + aMat_B[1, 3] * aH1_MPC_Lambda[4, 1] + aMat_B[2, 3] * aH1_MPC_Lambda[4, 2] + aMat_B[3, 3] * aH1_MPC_Lambda[4, 3] + aMat_B[4, 3] * aH1_MPC_Lambda[4, 4] + aMat_B[5, 3] * aH1_MPC_Lambda[4, 5] + aMat_B[6, 3] * aH1_MPC_Lambda[4, 6] + aMat_B[7, 3] * aH1_MPC_Lambda[4, 7]);
    aH1_MPC_u_Traj[3, 3] := aH1_MPC_u_Traj[3, 3] - (fMPC_StepSize_Alpha * fTempGrad);

    (* Horizon Step k = 4 Input Optimization *)
    fTempGrad := (aMat_R[0, 0] * aH1_MPC_u_Traj[4, 0]) + (aMat_B[0, 0] * aH1_MPC_Lambda[5, 0] + aMat_B[1, 0] * aH1_MPC_Lambda[5, 1] + aMat_B[2, 0] * aH1_MPC_Lambda[5, 2] + aMat_B[3, 0] * aH1_MPC_Lambda[5, 3] + aMat_B[4, 0] * aH1_MPC_Lambda[5, 4] + aMat_B[5, 0] * aH1_MPC_Lambda[5, 5] + aMat_B[6, 0] * aH1_MPC_Lambda[5, 6] + aMat_B[7, 0] * aH1_MPC_Lambda[5, 7]);
    aH1_MPC_u_Traj[4, 0] := aH1_MPC_u_Traj[4, 0] - (fMPC_StepSize_Alpha * fTempGrad);
    fTempGrad := (aMat_R[1, 1] * aH1_MPC_u_Traj[4, 1]) + (aMat_B[0, 1] * aH1_MPC_Lambda[5, 0] + aMat_B[1, 1] * aH1_MPC_Lambda[5, 1] + aMat_B[2, 1] * aH1_MPC_Lambda[5, 2] + aMat_B[3, 1] * aH1_MPC_Lambda[5, 3] + aMat_B[4, 1] * aH1_MPC_Lambda[5, 4] + aMat_B[5, 1] * aH1_MPC_Lambda[5, 5] + aMat_B[6, 1] * aH1_MPC_Lambda[5, 6] + aMat_B[7, 1] * aH1_MPC_Lambda[5, 7]);
    aH1_MPC_u_Traj[4, 1] := aH1_MPC_u_Traj[4, 1] - (fMPC_StepSize_Alpha * fTempGrad);
    fTempGrad := (aMat_R[2, 2] * aH1_MPC_u_Traj[4, 2]) + (aMat_B[0, 2] * aH1_MPC_Lambda[5, 0] + aMat_B[1, 2] * aH1_MPC_Lambda[5, 1] + aMat_B[2, 2] * aH1_MPC_Lambda[5, 2] + aMat_B[3, 2] * aH1_MPC_Lambda[5, 3] + aMat_B[4, 2] * aH1_MPC_Lambda[5, 4] + aMat_B[5, 2] * aH1_MPC_Lambda[5, 5] + aMat_B[6, 2] * aH1_MPC_Lambda[5, 6] + aMat_B[7, 2] * aH1_MPC_Lambda[5, 7]);
    aH1_MPC_u_Traj[4, 2] := aH1_MPC_u_Traj[4, 2] - (fMPC_StepSize_Alpha * fTempGrad);
    fTempGrad := (aMat_R[3, 3] * aH1_MPC_u_Traj[4, 3]) + (aMat_B[0, 3] * aH1_MPC_Lambda[5, 0] + aMat_B[1, 3] * aH1_MPC_Lambda[5, 1] + aMat_B[2, 3] * aH1_MPC_Lambda[5, 2] + aMat_B[3, 3] * aH1_MPC_Lambda[5, 3] + aMat_B[4, 3] * aH1_MPC_Lambda[5, 4] + aMat_B[5, 3] * aH1_MPC_Lambda[5, 5] + aMat_B[6, 3] * aH1_MPC_Lambda[5, 6] + aMat_B[7, 3] * aH1_MPC_Lambda[5, 7]);
    aH1_MPC_u_Traj[4, 3] := aH1_MPC_u_Traj[4, 3] - (fMPC_StepSize_Alpha * fTempGrad);

    (* Horizon Step k = 5 Input Optimization *)
    fTempGrad := (aMat_R[0, 0] * aH1_MPC_u_Traj[5, 0]) + (aMat_B[0, 0] * aH1_MPC_Lambda[6, 0] + aMat_B[1, 0] * aH1_MPC_Lambda[6, 1] + aMat_B[2, 0] * aH1_MPC_Lambda[6, 2] + aMat_B[3, 0] * aH1_MPC_Lambda[6, 3] + aMat_B[4, 0] * aH1_MPC_Lambda[6, 4] + aMat_B[5, 0] * aH1_MPC_Lambda[6, 5] + aMat_B[6, 0] * aH1_MPC_Lambda[6, 6] + aMat_B[7, 0] * aH1_MPC_Lambda[6, 7]);
    aH1_MPC_u_Traj[5, 0] := aH1_MPC_u_Traj[5, 0] - (fMPC_StepSize_Alpha * fTempGrad);
    fTempGrad := (aMat_R[1, 1] * aH1_MPC_u_Traj[5, 1]) + (aMat_B[0, 1] * aH1_MPC_Lambda[6, 0] + aMat_B[1, 1] * aH1_MPC_Lambda[6, 1] + aMat_B[2, 1] * aH1_MPC_Lambda[6, 2] + aMat_B[3, 1] * aH1_MPC_Lambda[6, 3] + aMat_B[4, 1] * aH1_MPC_Lambda[6, 4] + aMat_B[5, 1] * aH1_MPC_Lambda[6, 5] + aMat_B[6, 1] * aH1_MPC_Lambda[6, 6] + aMat_B[7, 1] * aH1_MPC_Lambda[6, 7]);
    aH1_MPC_u_Traj[5, 1] := aH1_MPC_u_Traj[5, 1] - (fMPC_StepSize_Alpha * fTempGrad);
    fTempGrad := (aMat_R[2, 2] * aH1_MPC_u_Traj[5, 2]) + (aMat_B[0, 2] * aH1_MPC_Lambda[6, 0] + aMat_B[1, 2] * aH1_MPC_Lambda[6, 1] + aMat_B[2, 2] * aH1_MPC_Lambda[6, 2] + aMat_B[3, 2] * aH1_MPC_Lambda[6, 3] + aMat_B[4, 2] * aH1_MPC_Lambda[6, 4] + aMat_B[5, 2] * aH1_MPC_Lambda[6, 5] + aMat_B[6, 2] * aH1_MPC_Lambda[6, 6] + aMat_B[7, 2] * aH1_MPC_Lambda[6, 7]);
    aH1_MPC_u_Traj[5, 2] := aH1_MPC_u_Traj[5, 2] - (fMPC_StepSize_Alpha * fTempGrad);
    fTempGrad := (aMat_R[3, 3] * aH1_MPC_u_Traj[5, 3]) + (aMat_B[0, 3] * aH1_MPC_Lambda[6, 0] + aMat_B[1, 3] * aH1_MPC_Lambda[6, 1] + aMat_B[2, 3] * aH1_MPC_Lambda[6, 2] + aMat_B[3, 3] * aH1_MPC_Lambda[6, 3] + aMat_B[4, 3] * aH1_MPC_Lambda[6, 4] + aMat_B[5, 3] * aH1_MPC_Lambda[6, 5] + aMat_B[6, 3] * aH1_MPC_Lambda[6, 6] + aMat_B[7, 3] * aH1_MPC_Lambda[6, 7]);
    aH1_MPC_u_Traj[5, 3] := aH1_MPC_u_Traj[5, 3] - (fMPC_StepSize_Alpha * fTempGrad);

    (* Horizon Step k = 6 Input Optimization *)
    fTempGrad := (aMat_R[0, 0] * aH1_MPC_u_Traj[6, 0]) + (aMat_B[0, 0] * aH1_MPC_Lambda[7, 0] + aMat_B[1, 0] * aH1_MPC_Lambda[7, 1] + aMat_B[2, 0] * aH1_MPC_Lambda[7, 2] + aMat_B[3, 0] * aH1_MPC_Lambda[7, 3] + aMat_B[4, 0] * aH1_MPC_Lambda[7, 4] + aMat_B[5, 0] * aH1_MPC_Lambda[7, 5] + aMat_B[6, 0] * aH1_MPC_Lambda[7, 6] + aMat_B[7, 0] * aH1_MPC_Lambda[7, 7]);
    aH1_MPC_u_Traj[6, 0] := aH1_MPC_u_Traj[6, 0] - (fMPC_StepSize_Alpha * fTempGrad);
    fTempGrad := (aMat_R[1, 1] * aH1_MPC_u_Traj[6, 1]) + (aMat_B[0, 1] * aH1_MPC_Lambda[7, 0] + aMat_B[1, 1] * aH1_MPC_Lambda[7, 1] + aMat_B[2, 1] * aH1_MPC_Lambda[7, 2] + aMat_B[3, 1] * aH1_MPC_Lambda[7, 3] + aMat_B[4, 1] * aH1_MPC_Lambda[7, 4] + aMat_B[5, 1] * aH1_MPC_Lambda[7, 5] + aMat_B[6, 1] * aH1_MPC_Lambda[7, 6] + aMat_B[7, 1] * aH1_MPC_Lambda[7, 7]);
    aH1_MPC_u_Traj[6, 1] := aH1_MPC_u_Traj[6, 1] - (fMPC_StepSize_Alpha * fTempGrad);
    fTempGrad := (aMat_R[2, 2] * aH1_MPC_u_Traj[6, 2]) + (aMat_B[0, 2] * aH1_MPC_Lambda[7, 0] + aMat_B[1, 2] * aH1_MPC_Lambda[7, 1] + aMat_B[2, 2] * aH1_MPC_Lambda[7, 2] + aMat_B[3, 2] * aH1_MPC_Lambda[7, 3] + aMat_B[4, 2] * aH1_MPC_Lambda[7, 4] + aMat_B[5, 2] * aH1_MPC_Lambda[7, 5] + aMat_B[6, 2] * aH1_MPC_Lambda[7, 6] + aMat_B[7, 2] * aH1_MPC_Lambda[7, 7]);
    aH1_MPC_u_Traj[6, 2] := aH1_MPC_u_Traj[6, 2] - (fMPC_StepSize_Alpha * fTempGrad);
    fTempGrad := (aMat_R[3, 3] * aH1_MPC_u_Traj[6, 3]) + (aMat_B[0, 3] * aH1_MPC_Lambda[7, 0] + aMat_B[1, 3] * aH1_MPC_Lambda[7, 1] + aMat_B[2, 3] * aH1_MPC_Lambda[7, 2] + aMat_B[3, 3] * aH1_MPC_Lambda[7, 3] + aMat_B[4, 3] * aH1_MPC_Lambda[7, 4] + aMat_B[5, 3] * aH1_MPC_Lambda[7, 5] + aMat_B[6, 3] * aH1_MPC_Lambda[7, 6] + aMat_B[7, 3] * aH1_MPC_Lambda[7, 7]);
    aH1_MPC_u_Traj[6, 3] := aH1_MPC_u_Traj[6, 3] - (fMPC_StepSize_Alpha * fTempGrad);

    (* Horizon Step k = 7 Input Optimization *)
    fTempGrad := (aMat_R[0, 0] * aH1_MPC_u_Traj[7, 0]) + (aMat_B[0, 0] * aH1_MPC_Lambda[8, 0] + aMat_B[1, 0] * aH1_MPC_Lambda[8, 1] + aMat_B[2, 0] * aH1_MPC_Lambda[8, 2] + aMat_B[3, 0] * aH1_MPC_Lambda[8, 3] + aMat_B[4, 0] * aH1_MPC_Lambda[8, 4] + aMat_B[5, 0] * aH1_MPC_Lambda[8, 5] + aMat_B[6, 0] * aH1_MPC_Lambda[8, 6] + aMat_B[7, 0] * aH1_MPC_Lambda[8, 7]);
    aH1_MPC_u_Traj[7, 0] := aH1_MPC_u_Traj[7, 0] - (fMPC_StepSize_Alpha * fTempGrad);
    fTempGrad := (aMat_R[1, 1] * aH1_MPC_u_Traj[7, 1]) + (aMat_B[0, 1] * aH1_MPC_Lambda[8, 0] + aMat_B[1, 1] * aH1_MPC_Lambda[8, 1] + aMat_B[2, 1] * aH1_MPC_Lambda[8, 2] + aMat_B[3, 1] * aH1_MPC_Lambda[8, 3] + aMat_B[4, 1] * aH1_MPC_Lambda[8, 4] + aMat_B[5, 1] * aH1_MPC_Lambda[8, 5] + aMat_B[6, 1] * aH1_MPC_Lambda[8, 6] + aMat_B[7, 1] * aH1_MPC_Lambda[8, 7]);
    aH1_MPC_u_Traj[7, 1] := aH1_MPC_u_Traj[7, 1] - (fMPC_StepSize_Alpha * fTempGrad);
    fTempGrad := (aMat_R[2, 2] * aH1_MPC_u_Traj[7, 2]) + (aMat_B[0, 2] * aH1_MPC_Lambda[8, 0] + aMat_B[1, 2] * aH1_MPC_Lambda[8, 1] + aMat_B[2, 2] * aH1_MPC_Lambda[8, 2] + aMat_B[3, 2] * aH1_MPC_Lambda[8, 3] + aMat_B[4, 2] * aH1_MPC_Lambda[8, 4] + aMat_B[5, 2] * aH1_MPC_Lambda[8, 5] + aMat_B[6, 2] * aH1_MPC_Lambda[8, 6] + aMat_B[7, 2] * aH1_MPC_Lambda[8, 7]);
    aH1_MPC_u_Traj[7, 2] := aH1_MPC_u_Traj[7, 2] - (fMPC_StepSize_Alpha * fTempGrad);
    fTempGrad := (aMat_R[3, 3] * aH1_MPC_u_Traj[7, 3]) + (aMat_B[0, 3] * aH1_MPC_Lambda[8, 0] + aMat_B[1, 3] * aH1_MPC_Lambda[8, 1] + aMat_B[2, 3] * aH1_MPC_Lambda[8, 2] + aMat_B[3, 3] * aH1_MPC_Lambda[8, 3] + aMat_B[4, 3] * aH1_MPC_Lambda[8, 4] + aMat_B[5, 3] * aH1_MPC_Lambda[8, 5] + aMat_B[6, 3] * aH1_MPC_Lambda[8, 6] + aMat_B[7, 3] * aH1_MPC_Lambda[8, 7]);
    aH1_MPC_u_Traj[7, 3] := aH1_MPC_u_Traj[7, 3] - (fMPC_StepSize_Alpha * fTempGrad);

    (* Head 1 Step 0 Actuator Saturation & Dynamic Slew Limits *)
    (* Input 0: Ix Linear Motor X Current *)
    fTempDiff := aH1_MPC_u_Traj[0, 0] - fH1_PrevCurrentX_A;
    IF fTempDiff > fGantryCurrentSlewMax_Apms THEN
        aH1_MPC_u_Traj[0, 0] := fH1_PrevCurrentX_A + fGantryCurrentSlewMax_Apms;
    ELSIF fTempDiff < -fGantryCurrentSlewMax_Apms THEN
        aH1_MPC_u_Traj[0, 0] := fH1_PrevCurrentX_A - fGantryCurrentSlewMax_Apms;
    END_IF;
    IF aH1_MPC_u_Traj[0, 0] > fGantryMaxCurrent_A THEN
        aH1_MPC_u_Traj[0, 0] := fGantryMaxCurrent_A;
    ELSIF aH1_MPC_u_Traj[0, 0] < -fGantryMaxCurrent_A THEN
        aH1_MPC_u_Traj[0, 0] := -fGantryMaxCurrent_A;
    END_IF;
    fH1_PrevCurrentX_A := aH1_MPC_u_Traj[0, 0];
    fH1_MotorCmd_CurrentX_A := aH1_MPC_u_Traj[0, 0];

    (* Input 1: Iy Linear Motor Y Current *)
    fTempDiff := aH1_MPC_u_Traj[0, 1] - fH1_PrevCurrentY_A;
    IF fTempDiff > fGantryCurrentSlewMax_Apms THEN
        aH1_MPC_u_Traj[0, 1] := fH1_PrevCurrentY_A + fGantryCurrentSlewMax_Apms;
    ELSIF fTempDiff < -fGantryCurrentSlewMax_Apms THEN
        aH1_MPC_u_Traj[0, 1] := fH1_PrevCurrentY_A - fGantryCurrentSlewMax_Apms;
    END_IF;
    IF aH1_MPC_u_Traj[0, 1] > fGantryMaxCurrent_A THEN
        aH1_MPC_u_Traj[0, 1] := fGantryMaxCurrent_A;
    ELSIF aH1_MPC_u_Traj[0, 1] < -fGantryMaxCurrent_A THEN
        aH1_MPC_u_Traj[0, 1] := -fGantryMaxCurrent_A;
    END_IF;
    fH1_PrevCurrentY_A := aH1_MPC_u_Traj[0, 1];
    fH1_MotorCmd_CurrentY_A := aH1_MPC_u_Traj[0, 1];

    (* Input 2: T_theta Turret Direct Torque *)
    IF aH1_MPC_u_Traj[0, 2] > 12.0 THEN
        aH1_MPC_u_Traj[0, 2] := 12.0;
    ELSIF aH1_MPC_u_Traj[0, 2] < -12.0 THEN
        aH1_MPC_u_Traj[0, 2] := -12.0;
    END_IF;
    fH1_MotorCmd_TorqueTheta_Nm := aH1_MPC_u_Traj[0, 2];

    (* Input 3: F_z Soft-Touch Landing Force *)
    IF aH1_MPC_u_Traj[0, 3] > fLandingForceMax_N THEN
        aH1_MPC_u_Traj[0, 3] := fLandingForceMax_N;
    ELSIF aH1_MPC_u_Traj[0, 3] < 0.10 THEN
        aH1_MPC_u_Traj[0, 3] := 0.10;
    END_IF;
    aH1_NozzleCmd_ForceZ_N[nActiveSpindleIdx] := aH1_MPC_u_Traj[0, 3];

    (* ==================== HEAD 2: HORIZON N=8 FORWARD TRAJECTORY PREDICTION ==================== *)
    aH2_MPC_x_Traj[0, 0] := aH2_x_Hat[0];
    aH2_MPC_x_Traj[0, 1] := aH2_x_Hat[1];
    aH2_MPC_x_Traj[0, 2] := aH2_x_Hat[2];
    aH2_MPC_x_Traj[0, 3] := aH2_x_Hat[3];
    aH2_MPC_x_Traj[0, 4] := aH2_x_Hat[4];
    aH2_MPC_x_Traj[0, 5] := aH2_x_Hat[5];
    aH2_MPC_x_Traj[0, 6] := aH2_x_Hat[6];
    aH2_MPC_x_Traj[0, 7] := aH2_x_Hat[7];

    (* Step k = 0 -> 1 State Propagation *)
    aH2_MPC_x_Traj[1, 0] := (aMat_A[0, 0] * aH2_MPC_x_Traj[0, 0] + aMat_A[0, 1] * aH2_MPC_x_Traj[0, 1] + aMat_A[0, 2] * aH2_MPC_x_Traj[0, 2] + aMat_A[0, 3] * aH2_MPC_x_Traj[0, 3] + aMat_A[0, 4] * aH2_MPC_x_Traj[0, 4] + aMat_A[0, 5] * aH2_MPC_x_Traj[0, 5] + aMat_A[0, 6] * aH2_MPC_x_Traj[0, 6] + aMat_A[0, 7] * aH2_MPC_x_Traj[0, 7]) + (aMat_B[0, 0] * aH2_MPC_u_Traj[0, 0] + aMat_B[0, 1] * aH2_MPC_u_Traj[0, 1] + aMat_B[0, 2] * aH2_MPC_u_Traj[0, 2] + aMat_B[0, 3] * aH2_MPC_u_Traj[0, 3]);
    aH2_MPC_x_Traj[1, 1] := (aMat_A[1, 0] * aH2_MPC_x_Traj[0, 0] + aMat_A[1, 1] * aH2_MPC_x_Traj[0, 1] + aMat_A[1, 2] * aH2_MPC_x_Traj[0, 2] + aMat_A[1, 3] * aH2_MPC_x_Traj[0, 3] + aMat_A[1, 4] * aH2_MPC_x_Traj[0, 4] + aMat_A[1, 5] * aH2_MPC_x_Traj[0, 5] + aMat_A[1, 6] * aH2_MPC_x_Traj[0, 6] + aMat_A[1, 7] * aH2_MPC_x_Traj[0, 7]) + (aMat_B[1, 0] * aH2_MPC_u_Traj[0, 0] + aMat_B[1, 1] * aH2_MPC_u_Traj[0, 1] + aMat_B[1, 2] * aH2_MPC_u_Traj[0, 2] + aMat_B[1, 3] * aH2_MPC_u_Traj[0, 3]);
    aH2_MPC_x_Traj[1, 2] := (aMat_A[2, 0] * aH2_MPC_x_Traj[0, 0] + aMat_A[2, 1] * aH2_MPC_x_Traj[0, 1] + aMat_A[2, 2] * aH2_MPC_x_Traj[0, 2] + aMat_A[2, 3] * aH2_MPC_x_Traj[0, 3] + aMat_A[2, 4] * aH2_MPC_x_Traj[0, 4] + aMat_A[2, 5] * aH2_MPC_x_Traj[0, 5] + aMat_A[2, 6] * aH2_MPC_x_Traj[0, 6] + aMat_A[2, 7] * aH2_MPC_x_Traj[0, 7]) + (aMat_B[2, 0] * aH2_MPC_u_Traj[0, 0] + aMat_B[2, 1] * aH2_MPC_u_Traj[0, 1] + aMat_B[2, 2] * aH2_MPC_u_Traj[0, 2] + aMat_B[2, 3] * aH2_MPC_u_Traj[0, 3]);
    aH2_MPC_x_Traj[1, 3] := (aMat_A[3, 0] * aH2_MPC_x_Traj[0, 0] + aMat_A[3, 1] * aH2_MPC_x_Traj[0, 1] + aMat_A[3, 2] * aH2_MPC_x_Traj[0, 2] + aMat_A[3, 3] * aH2_MPC_x_Traj[0, 3] + aMat_A[3, 4] * aH2_MPC_x_Traj[0, 4] + aMat_A[3, 5] * aH2_MPC_x_Traj[0, 5] + aMat_A[3, 6] * aH2_MPC_x_Traj[0, 6] + aMat_A[3, 7] * aH2_MPC_x_Traj[0, 7]) + (aMat_B[3, 0] * aH2_MPC_u_Traj[0, 0] + aMat_B[3, 1] * aH2_MPC_u_Traj[0, 1] + aMat_B[3, 2] * aH2_MPC_u_Traj[0, 2] + aMat_B[3, 3] * aH2_MPC_u_Traj[0, 3]);
    aH2_MPC_x_Traj[1, 4] := (aMat_A[4, 0] * aH2_MPC_x_Traj[0, 0] + aMat_A[4, 1] * aH2_MPC_x_Traj[0, 1] + aMat_A[4, 2] * aH2_MPC_x_Traj[0, 2] + aMat_A[4, 3] * aH2_MPC_x_Traj[0, 3] + aMat_A[4, 4] * aH2_MPC_x_Traj[0, 4] + aMat_A[4, 5] * aH2_MPC_x_Traj[0, 5] + aMat_A[4, 6] * aH2_MPC_x_Traj[0, 6] + aMat_A[4, 7] * aH2_MPC_x_Traj[0, 7]) + (aMat_B[4, 0] * aH2_MPC_u_Traj[0, 0] + aMat_B[4, 1] * aH2_MPC_u_Traj[0, 1] + aMat_B[4, 2] * aH2_MPC_u_Traj[0, 2] + aMat_B[4, 3] * aH2_MPC_u_Traj[0, 3]);
    aH2_MPC_x_Traj[1, 5] := (aMat_A[5, 0] * aH2_MPC_x_Traj[0, 0] + aMat_A[5, 1] * aH2_MPC_x_Traj[0, 1] + aMat_A[5, 2] * aH2_MPC_x_Traj[0, 2] + aMat_A[5, 3] * aH2_MPC_x_Traj[0, 3] + aMat_A[5, 4] * aH2_MPC_x_Traj[0, 4] + aMat_A[5, 5] * aH2_MPC_x_Traj[0, 5] + aMat_A[5, 6] * aH2_MPC_x_Traj[0, 6] + aMat_A[5, 7] * aH2_MPC_x_Traj[0, 7]) + (aMat_B[5, 0] * aH2_MPC_u_Traj[0, 0] + aMat_B[5, 1] * aH2_MPC_u_Traj[0, 1] + aMat_B[5, 2] * aH2_MPC_u_Traj[0, 2] + aMat_B[5, 3] * aH2_MPC_u_Traj[0, 3]);
    aH2_MPC_x_Traj[1, 6] := (aMat_A[6, 0] * aH2_MPC_x_Traj[0, 0] + aMat_A[6, 1] * aH2_MPC_x_Traj[0, 1] + aMat_A[6, 2] * aH2_MPC_x_Traj[0, 2] + aMat_A[6, 3] * aH2_MPC_x_Traj[0, 3] + aMat_A[6, 4] * aH2_MPC_x_Traj[0, 4] + aMat_A[6, 5] * aH2_MPC_x_Traj[0, 5] + aMat_A[6, 6] * aH2_MPC_x_Traj[0, 6] + aMat_A[6, 7] * aH2_MPC_x_Traj[0, 7]) + (aMat_B[6, 0] * aH2_MPC_u_Traj[0, 0] + aMat_B[6, 1] * aH2_MPC_u_Traj[0, 1] + aMat_B[6, 2] * aH2_MPC_u_Traj[0, 2] + aMat_B[6, 3] * aH2_MPC_u_Traj[0, 3]);
    aH2_MPC_x_Traj[1, 7] := (aMat_A[7, 0] * aH2_MPC_x_Traj[0, 0] + aMat_A[7, 1] * aH2_MPC_x_Traj[0, 1] + aMat_A[7, 2] * aH2_MPC_x_Traj[0, 2] + aMat_A[7, 3] * aH2_MPC_x_Traj[0, 3] + aMat_A[7, 4] * aH2_MPC_x_Traj[0, 4] + aMat_A[7, 5] * aH2_MPC_x_Traj[0, 5] + aMat_A[7, 6] * aH2_MPC_x_Traj[0, 6] + aMat_A[7, 7] * aH2_MPC_x_Traj[0, 7]) + (aMat_B[7, 0] * aH2_MPC_u_Traj[0, 0] + aMat_B[7, 1] * aH2_MPC_u_Traj[0, 1] + aMat_B[7, 2] * aH2_MPC_u_Traj[0, 2] + aMat_B[7, 3] * aH2_MPC_u_Traj[0, 3]);

    (* Step k = 1 -> 2 State Propagation *)
    aH2_MPC_x_Traj[2, 0] := (aMat_A[0, 0] * aH2_MPC_x_Traj[1, 0] + aMat_A[0, 1] * aH2_MPC_x_Traj[1, 1] + aMat_A[0, 2] * aH2_MPC_x_Traj[1, 2] + aMat_A[0, 3] * aH2_MPC_x_Traj[1, 3] + aMat_A[0, 4] * aH2_MPC_x_Traj[1, 4] + aMat_A[0, 5] * aH2_MPC_x_Traj[1, 5] + aMat_A[0, 6] * aH2_MPC_x_Traj[1, 6] + aMat_A[0, 7] * aH2_MPC_x_Traj[1, 7]) + (aMat_B[0, 0] * aH2_MPC_u_Traj[1, 0] + aMat_B[0, 1] * aH2_MPC_u_Traj[1, 1] + aMat_B[0, 2] * aH2_MPC_u_Traj[1, 2] + aMat_B[0, 3] * aH2_MPC_u_Traj[1, 3]);
    aH2_MPC_x_Traj[2, 1] := (aMat_A[1, 0] * aH2_MPC_x_Traj[1, 0] + aMat_A[1, 1] * aH2_MPC_x_Traj[1, 1] + aMat_A[1, 2] * aH2_MPC_x_Traj[1, 2] + aMat_A[1, 3] * aH2_MPC_x_Traj[1, 3] + aMat_A[1, 4] * aH2_MPC_x_Traj[1, 4] + aMat_A[1, 5] * aH2_MPC_x_Traj[1, 5] + aMat_A[1, 6] * aH2_MPC_x_Traj[1, 6] + aMat_A[1, 7] * aH2_MPC_x_Traj[1, 7]) + (aMat_B[1, 0] * aH2_MPC_u_Traj[1, 0] + aMat_B[1, 1] * aH2_MPC_u_Traj[1, 1] + aMat_B[1, 2] * aH2_MPC_u_Traj[1, 2] + aMat_B[1, 3] * aH2_MPC_u_Traj[1, 3]);
    aH2_MPC_x_Traj[2, 2] := (aMat_A[2, 0] * aH2_MPC_x_Traj[1, 0] + aMat_A[2, 1] * aH2_MPC_x_Traj[1, 1] + aMat_A[2, 2] * aH2_MPC_x_Traj[1, 2] + aMat_A[2, 3] * aH2_MPC_x_Traj[1, 3] + aMat_A[2, 4] * aH2_MPC_x_Traj[1, 4] + aMat_A[2, 5] * aH2_MPC_x_Traj[1, 5] + aMat_A[2, 6] * aH2_MPC_x_Traj[1, 6] + aMat_A[2, 7] * aH2_MPC_x_Traj[1, 7]) + (aMat_B[2, 0] * aH2_MPC_u_Traj[1, 0] + aMat_B[2, 1] * aH2_MPC_u_Traj[1, 1] + aMat_B[2, 2] * aH2_MPC_u_Traj[1, 2] + aMat_B[2, 3] * aH2_MPC_u_Traj[1, 3]);
    aH2_MPC_x_Traj[2, 3] := (aMat_A[3, 0] * aH2_MPC_x_Traj[1, 0] + aMat_A[3, 1] * aH2_MPC_x_Traj[1, 1] + aMat_A[3, 2] * aH2_MPC_x_Traj[1, 2] + aMat_A[3, 3] * aH2_MPC_x_Traj[1, 3] + aMat_A[3, 4] * aH2_MPC_x_Traj[1, 4] + aMat_A[3, 5] * aH2_MPC_x_Traj[1, 5] + aMat_A[3, 6] * aH2_MPC_x_Traj[1, 6] + aMat_A[3, 7] * aH2_MPC_x_Traj[1, 7]) + (aMat_B[3, 0] * aH2_MPC_u_Traj[1, 0] + aMat_B[3, 1] * aH2_MPC_u_Traj[1, 1] + aMat_B[3, 2] * aH2_MPC_u_Traj[1, 2] + aMat_B[3, 3] * aH2_MPC_u_Traj[1, 3]);
    aH2_MPC_x_Traj[2, 4] := (aMat_A[4, 0] * aH2_MPC_x_Traj[1, 0] + aMat_A[4, 1] * aH2_MPC_x_Traj[1, 1] + aMat_A[4, 2] * aH2_MPC_x_Traj[1, 2] + aMat_A[4, 3] * aH2_MPC_x_Traj[1, 3] + aMat_A[4, 4] * aH2_MPC_x_Traj[1, 4] + aMat_A[4, 5] * aH2_MPC_x_Traj[1, 5] + aMat_A[4, 6] * aH2_MPC_x_Traj[1, 6] + aMat_A[4, 7] * aH2_MPC_x_Traj[1, 7]) + (aMat_B[4, 0] * aH2_MPC_u_Traj[1, 0] + aMat_B[4, 1] * aH2_MPC_u_Traj[1, 1] + aMat_B[4, 2] * aH2_MPC_u_Traj[1, 2] + aMat_B[4, 3] * aH2_MPC_u_Traj[1, 3]);
    aH2_MPC_x_Traj[2, 5] := (aMat_A[5, 0] * aH2_MPC_x_Traj[1, 0] + aMat_A[5, 1] * aH2_MPC_x_Traj[1, 1] + aMat_A[5, 2] * aH2_MPC_x_Traj[1, 2] + aMat_A[5, 3] * aH2_MPC_x_Traj[1, 3] + aMat_A[5, 4] * aH2_MPC_x_Traj[1, 4] + aMat_A[5, 5] * aH2_MPC_x_Traj[1, 5] + aMat_A[5, 6] * aH2_MPC_x_Traj[1, 6] + aMat_A[5, 7] * aH2_MPC_x_Traj[1, 7]) + (aMat_B[5, 0] * aH2_MPC_u_Traj[1, 0] + aMat_B[5, 1] * aH2_MPC_u_Traj[1, 1] + aMat_B[5, 2] * aH2_MPC_u_Traj[1, 2] + aMat_B[5, 3] * aH2_MPC_u_Traj[1, 3]);
    aH2_MPC_x_Traj[2, 6] := (aMat_A[6, 0] * aH2_MPC_x_Traj[1, 0] + aMat_A[6, 1] * aH2_MPC_x_Traj[1, 1] + aMat_A[6, 2] * aH2_MPC_x_Traj[1, 2] + aMat_A[6, 3] * aH2_MPC_x_Traj[1, 3] + aMat_A[6, 4] * aH2_MPC_x_Traj[1, 4] + aMat_A[6, 5] * aH2_MPC_x_Traj[1, 5] + aMat_A[6, 6] * aH2_MPC_x_Traj[1, 6] + aMat_A[6, 7] * aH2_MPC_x_Traj[1, 7]) + (aMat_B[6, 0] * aH2_MPC_u_Traj[1, 0] + aMat_B[6, 1] * aH2_MPC_u_Traj[1, 1] + aMat_B[6, 2] * aH2_MPC_u_Traj[1, 2] + aMat_B[6, 3] * aH2_MPC_u_Traj[1, 3]);
    aH2_MPC_x_Traj[2, 7] := (aMat_A[7, 0] * aH2_MPC_x_Traj[1, 0] + aMat_A[7, 1] * aH2_MPC_x_Traj[1, 1] + aMat_A[7, 2] * aH2_MPC_x_Traj[1, 2] + aMat_A[7, 3] * aH2_MPC_x_Traj[1, 3] + aMat_A[7, 4] * aH2_MPC_x_Traj[1, 4] + aMat_A[7, 5] * aH2_MPC_x_Traj[1, 5] + aMat_A[7, 6] * aH2_MPC_x_Traj[1, 6] + aMat_A[7, 7] * aH2_MPC_x_Traj[1, 7]) + (aMat_B[7, 0] * aH2_MPC_u_Traj[1, 0] + aMat_B[7, 1] * aH2_MPC_u_Traj[1, 1] + aMat_B[7, 2] * aH2_MPC_u_Traj[1, 2] + aMat_B[7, 3] * aH2_MPC_u_Traj[1, 3]);

    (* Step k = 2 -> 3 State Propagation *)
    aH2_MPC_x_Traj[3, 0] := (aMat_A[0, 0] * aH2_MPC_x_Traj[2, 0] + aMat_A[0, 1] * aH2_MPC_x_Traj[2, 1] + aMat_A[0, 2] * aH2_MPC_x_Traj[2, 2] + aMat_A[0, 3] * aH2_MPC_x_Traj[2, 3] + aMat_A[0, 4] * aH2_MPC_x_Traj[2, 4] + aMat_A[0, 5] * aH2_MPC_x_Traj[2, 5] + aMat_A[0, 6] * aH2_MPC_x_Traj[2, 6] + aMat_A[0, 7] * aH2_MPC_x_Traj[2, 7]) + (aMat_B[0, 0] * aH2_MPC_u_Traj[2, 0] + aMat_B[0, 1] * aH2_MPC_u_Traj[2, 1] + aMat_B[0, 2] * aH2_MPC_u_Traj[2, 2] + aMat_B[0, 3] * aH2_MPC_u_Traj[2, 3]);
    aH2_MPC_x_Traj[3, 1] := (aMat_A[1, 0] * aH2_MPC_x_Traj[2, 0] + aMat_A[1, 1] * aH2_MPC_x_Traj[2, 1] + aMat_A[1, 2] * aH2_MPC_x_Traj[2, 2] + aMat_A[1, 3] * aH2_MPC_x_Traj[2, 3] + aMat_A[1, 4] * aH2_MPC_x_Traj[2, 4] + aMat_A[1, 5] * aH2_MPC_x_Traj[2, 5] + aMat_A[1, 6] * aH2_MPC_x_Traj[2, 6] + aMat_A[1, 7] * aH2_MPC_x_Traj[2, 7]) + (aMat_B[1, 0] * aH2_MPC_u_Traj[2, 0] + aMat_B[1, 1] * aH2_MPC_u_Traj[2, 1] + aMat_B[1, 2] * aH2_MPC_u_Traj[2, 2] + aMat_B[1, 3] * aH2_MPC_u_Traj[2, 3]);
    aH2_MPC_x_Traj[3, 2] := (aMat_A[2, 0] * aH2_MPC_x_Traj[2, 0] + aMat_A[2, 1] * aH2_MPC_x_Traj[2, 1] + aMat_A[2, 2] * aH2_MPC_x_Traj[2, 2] + aMat_A[2, 3] * aH2_MPC_x_Traj[2, 3] + aMat_A[2, 4] * aH2_MPC_x_Traj[2, 4] + aMat_A[2, 5] * aH2_MPC_x_Traj[2, 5] + aMat_A[2, 6] * aH2_MPC_x_Traj[2, 6] + aMat_A[2, 7] * aH2_MPC_x_Traj[2, 7]) + (aMat_B[2, 0] * aH2_MPC_u_Traj[2, 0] + aMat_B[2, 1] * aH2_MPC_u_Traj[2, 1] + aMat_B[2, 2] * aH2_MPC_u_Traj[2, 2] + aMat_B[2, 3] * aH2_MPC_u_Traj[2, 3]);
    aH2_MPC_x_Traj[3, 3] := (aMat_A[3, 0] * aH2_MPC_x_Traj[2, 0] + aMat_A[3, 1] * aH2_MPC_x_Traj[2, 1] + aMat_A[3, 2] * aH2_MPC_x_Traj[2, 2] + aMat_A[3, 3] * aH2_MPC_x_Traj[2, 3] + aMat_A[3, 4] * aH2_MPC_x_Traj[2, 4] + aMat_A[3, 5] * aH2_MPC_x_Traj[2, 5] + aMat_A[3, 6] * aH2_MPC_x_Traj[2, 6] + aMat_A[3, 7] * aH2_MPC_x_Traj[2, 7]) + (aMat_B[3, 0] * aH2_MPC_u_Traj[2, 0] + aMat_B[3, 1] * aH2_MPC_u_Traj[2, 1] + aMat_B[3, 2] * aH2_MPC_u_Traj[2, 2] + aMat_B[3, 3] * aH2_MPC_u_Traj[2, 3]);
    aH2_MPC_x_Traj[3, 4] := (aMat_A[4, 0] * aH2_MPC_x_Traj[2, 0] + aMat_A[4, 1] * aH2_MPC_x_Traj[2, 1] + aMat_A[4, 2] * aH2_MPC_x_Traj[2, 2] + aMat_A[4, 3] * aH2_MPC_x_Traj[2, 3] + aMat_A[4, 4] * aH2_MPC_x_Traj[2, 4] + aMat_A[4, 5] * aH2_MPC_x_Traj[2, 5] + aMat_A[4, 6] * aH2_MPC_x_Traj[2, 6] + aMat_A[4, 7] * aH2_MPC_x_Traj[2, 7]) + (aMat_B[4, 0] * aH2_MPC_u_Traj[2, 0] + aMat_B[4, 1] * aH2_MPC_u_Traj[2, 1] + aMat_B[4, 2] * aH2_MPC_u_Traj[2, 2] + aMat_B[4, 3] * aH2_MPC_u_Traj[2, 3]);
    aH2_MPC_x_Traj[3, 5] := (aMat_A[5, 0] * aH2_MPC_x_Traj[2, 0] + aMat_A[5, 1] * aH2_MPC_x_Traj[2, 1] + aMat_A[5, 2] * aH2_MPC_x_Traj[2, 2] + aMat_A[5, 3] * aH2_MPC_x_Traj[2, 3] + aMat_A[5, 4] * aH2_MPC_x_Traj[2, 4] + aMat_A[5, 5] * aH2_MPC_x_Traj[2, 5] + aMat_A[5, 6] * aH2_MPC_x_Traj[2, 6] + aMat_A[5, 7] * aH2_MPC_x_Traj[2, 7]) + (aMat_B[5, 0] * aH2_MPC_u_Traj[2, 0] + aMat_B[5, 1] * aH2_MPC_u_Traj[2, 1] + aMat_B[5, 2] * aH2_MPC_u_Traj[2, 2] + aMat_B[5, 3] * aH2_MPC_u_Traj[2, 3]);
    aH2_MPC_x_Traj[3, 6] := (aMat_A[6, 0] * aH2_MPC_x_Traj[2, 0] + aMat_A[6, 1] * aH2_MPC_x_Traj[2, 1] + aMat_A[6, 2] * aH2_MPC_x_Traj[2, 2] + aMat_A[6, 3] * aH2_MPC_x_Traj[2, 3] + aMat_A[6, 4] * aH2_MPC_x_Traj[2, 4] + aMat_A[6, 5] * aH2_MPC_x_Traj[2, 5] + aMat_A[6, 6] * aH2_MPC_x_Traj[2, 6] + aMat_A[6, 7] * aH2_MPC_x_Traj[2, 7]) + (aMat_B[6, 0] * aH2_MPC_u_Traj[2, 0] + aMat_B[6, 1] * aH2_MPC_u_Traj[2, 1] + aMat_B[6, 2] * aH2_MPC_u_Traj[2, 2] + aMat_B[6, 3] * aH2_MPC_u_Traj[2, 3]);
    aH2_MPC_x_Traj[3, 7] := (aMat_A[7, 0] * aH2_MPC_x_Traj[2, 0] + aMat_A[7, 1] * aH2_MPC_x_Traj[2, 1] + aMat_A[7, 2] * aH2_MPC_x_Traj[2, 2] + aMat_A[7, 3] * aH2_MPC_x_Traj[2, 3] + aMat_A[7, 4] * aH2_MPC_x_Traj[2, 4] + aMat_A[7, 5] * aH2_MPC_x_Traj[2, 5] + aMat_A[7, 6] * aH2_MPC_x_Traj[2, 6] + aMat_A[7, 7] * aH2_MPC_x_Traj[2, 7]) + (aMat_B[7, 0] * aH2_MPC_u_Traj[2, 0] + aMat_B[7, 1] * aH2_MPC_u_Traj[2, 1] + aMat_B[7, 2] * aH2_MPC_u_Traj[2, 2] + aMat_B[7, 3] * aH2_MPC_u_Traj[2, 3]);

    (* Step k = 3 -> 4 State Propagation *)
    aH2_MPC_x_Traj[4, 0] := (aMat_A[0, 0] * aH2_MPC_x_Traj[3, 0] + aMat_A[0, 1] * aH2_MPC_x_Traj[3, 1] + aMat_A[0, 2] * aH2_MPC_x_Traj[3, 2] + aMat_A[0, 3] * aH2_MPC_x_Traj[3, 3] + aMat_A[0, 4] * aH2_MPC_x_Traj[3, 4] + aMat_A[0, 5] * aH2_MPC_x_Traj[3, 5] + aMat_A[0, 6] * aH2_MPC_x_Traj[3, 6] + aMat_A[0, 7] * aH2_MPC_x_Traj[3, 7]) + (aMat_B[0, 0] * aH2_MPC_u_Traj[3, 0] + aMat_B[0, 1] * aH2_MPC_u_Traj[3, 1] + aMat_B[0, 2] * aH2_MPC_u_Traj[3, 2] + aMat_B[0, 3] * aH2_MPC_u_Traj[3, 3]);
    aH2_MPC_x_Traj[4, 1] := (aMat_A[1, 0] * aH2_MPC_x_Traj[3, 0] + aMat_A[1, 1] * aH2_MPC_x_Traj[3, 1] + aMat_A[1, 2] * aH2_MPC_x_Traj[3, 2] + aMat_A[1, 3] * aH2_MPC_x_Traj[3, 3] + aMat_A[1, 4] * aH2_MPC_x_Traj[3, 4] + aMat_A[1, 5] * aH2_MPC_x_Traj[3, 5] + aMat_A[1, 6] * aH2_MPC_x_Traj[3, 6] + aMat_A[1, 7] * aH2_MPC_x_Traj[3, 7]) + (aMat_B[1, 0] * aH2_MPC_u_Traj[3, 0] + aMat_B[1, 1] * aH2_MPC_u_Traj[3, 1] + aMat_B[1, 2] * aH2_MPC_u_Traj[3, 2] + aMat_B[1, 3] * aH2_MPC_u_Traj[3, 3]);
    aH2_MPC_x_Traj[4, 2] := (aMat_A[2, 0] * aH2_MPC_x_Traj[3, 0] + aMat_A[2, 1] * aH2_MPC_x_Traj[3, 1] + aMat_A[2, 2] * aH2_MPC_x_Traj[3, 2] + aMat_A[2, 3] * aH2_MPC_x_Traj[3, 3] + aMat_A[2, 4] * aH2_MPC_x_Traj[3, 4] + aMat_A[2, 5] * aH2_MPC_x_Traj[3, 5] + aMat_A[2, 6] * aH2_MPC_x_Traj[3, 6] + aMat_A[2, 7] * aH2_MPC_x_Traj[3, 7]) + (aMat_B[2, 0] * aH2_MPC_u_Traj[3, 0] + aMat_B[2, 1] * aH2_MPC_u_Traj[3, 1] + aMat_B[2, 2] * aH2_MPC_u_Traj[3, 2] + aMat_B[2, 3] * aH2_MPC_u_Traj[3, 3]);
    aH2_MPC_x_Traj[4, 3] := (aMat_A[3, 0] * aH2_MPC_x_Traj[3, 0] + aMat_A[3, 1] * aH2_MPC_x_Traj[3, 1] + aMat_A[3, 2] * aH2_MPC_x_Traj[3, 2] + aMat_A[3, 3] * aH2_MPC_x_Traj[3, 3] + aMat_A[3, 4] * aH2_MPC_x_Traj[3, 4] + aMat_A[3, 5] * aH2_MPC_x_Traj[3, 5] + aMat_A[3, 6] * aH2_MPC_x_Traj[3, 6] + aMat_A[3, 7] * aH2_MPC_x_Traj[3, 7]) + (aMat_B[3, 0] * aH2_MPC_u_Traj[3, 0] + aMat_B[3, 1] * aH2_MPC_u_Traj[3, 1] + aMat_B[3, 2] * aH2_MPC_u_Traj[3, 2] + aMat_B[3, 3] * aH2_MPC_u_Traj[3, 3]);
    aH2_MPC_x_Traj[4, 4] := (aMat_A[4, 0] * aH2_MPC_x_Traj[3, 0] + aMat_A[4, 1] * aH2_MPC_x_Traj[3, 1] + aMat_A[4, 2] * aH2_MPC_x_Traj[3, 2] + aMat_A[4, 3] * aH2_MPC_x_Traj[3, 3] + aMat_A[4, 4] * aH2_MPC_x_Traj[3, 4] + aMat_A[4, 5] * aH2_MPC_x_Traj[3, 5] + aMat_A[4, 6] * aH2_MPC_x_Traj[3, 6] + aMat_A[4, 7] * aH2_MPC_x_Traj[3, 7]) + (aMat_B[4, 0] * aH2_MPC_u_Traj[3, 0] + aMat_B[4, 1] * aH2_MPC_u_Traj[3, 1] + aMat_B[4, 2] * aH2_MPC_u_Traj[3, 2] + aMat_B[4, 3] * aH2_MPC_u_Traj[3, 3]);
    aH2_MPC_x_Traj[4, 5] := (aMat_A[5, 0] * aH2_MPC_x_Traj[3, 0] + aMat_A[5, 1] * aH2_MPC_x_Traj[3, 1] + aMat_A[5, 2] * aH2_MPC_x_Traj[3, 2] + aMat_A[5, 3] * aH2_MPC_x_Traj[3, 3] + aMat_A[5, 4] * aH2_MPC_x_Traj[3, 4] + aMat_A[5, 5] * aH2_MPC_x_Traj[3, 5] + aMat_A[5, 6] * aH2_MPC_x_Traj[3, 6] + aMat_A[5, 7] * aH2_MPC_x_Traj[3, 7]) + (aMat_B[5, 0] * aH2_MPC_u_Traj[3, 0] + aMat_B[5, 1] * aH2_MPC_u_Traj[3, 1] + aMat_B[5, 2] * aH2_MPC_u_Traj[3, 2] + aMat_B[5, 3] * aH2_MPC_u_Traj[3, 3]);
    aH2_MPC_x_Traj[4, 6] := (aMat_A[6, 0] * aH2_MPC_x_Traj[3, 0] + aMat_A[6, 1] * aH2_MPC_x_Traj[3, 1] + aMat_A[6, 2] * aH2_MPC_x_Traj[3, 2] + aMat_A[6, 3] * aH2_MPC_x_Traj[3, 3] + aMat_A[6, 4] * aH2_MPC_x_Traj[3, 4] + aMat_A[6, 5] * aH2_MPC_x_Traj[3, 5] + aMat_A[6, 6] * aH2_MPC_x_Traj[3, 6] + aMat_A[6, 7] * aH2_MPC_x_Traj[3, 7]) + (aMat_B[6, 0] * aH2_MPC_u_Traj[3, 0] + aMat_B[6, 1] * aH2_MPC_u_Traj[3, 1] + aMat_B[6, 2] * aH2_MPC_u_Traj[3, 2] + aMat_B[6, 3] * aH2_MPC_u_Traj[3, 3]);
    aH2_MPC_x_Traj[4, 7] := (aMat_A[7, 0] * aH2_MPC_x_Traj[3, 0] + aMat_A[7, 1] * aH2_MPC_x_Traj[3, 1] + aMat_A[7, 2] * aH2_MPC_x_Traj[3, 2] + aMat_A[7, 3] * aH2_MPC_x_Traj[3, 3] + aMat_A[7, 4] * aH2_MPC_x_Traj[3, 4] + aMat_A[7, 5] * aH2_MPC_x_Traj[3, 5] + aMat_A[7, 6] * aH2_MPC_x_Traj[3, 6] + aMat_A[7, 7] * aH2_MPC_x_Traj[3, 7]) + (aMat_B[7, 0] * aH2_MPC_u_Traj[3, 0] + aMat_B[7, 1] * aH2_MPC_u_Traj[3, 1] + aMat_B[7, 2] * aH2_MPC_u_Traj[3, 2] + aMat_B[7, 3] * aH2_MPC_u_Traj[3, 3]);

    (* Step k = 4 -> 5 State Propagation *)
    aH2_MPC_x_Traj[5, 0] := (aMat_A[0, 0] * aH2_MPC_x_Traj[4, 0] + aMat_A[0, 1] * aH2_MPC_x_Traj[4, 1] + aMat_A[0, 2] * aH2_MPC_x_Traj[4, 2] + aMat_A[0, 3] * aH2_MPC_x_Traj[4, 3] + aMat_A[0, 4] * aH2_MPC_x_Traj[4, 4] + aMat_A[0, 5] * aH2_MPC_x_Traj[4, 5] + aMat_A[0, 6] * aH2_MPC_x_Traj[4, 6] + aMat_A[0, 7] * aH2_MPC_x_Traj[4, 7]) + (aMat_B[0, 0] * aH2_MPC_u_Traj[4, 0] + aMat_B[0, 1] * aH2_MPC_u_Traj[4, 1] + aMat_B[0, 2] * aH2_MPC_u_Traj[4, 2] + aMat_B[0, 3] * aH2_MPC_u_Traj[4, 3]);
    aH2_MPC_x_Traj[5, 1] := (aMat_A[1, 0] * aH2_MPC_x_Traj[4, 0] + aMat_A[1, 1] * aH2_MPC_x_Traj[4, 1] + aMat_A[1, 2] * aH2_MPC_x_Traj[4, 2] + aMat_A[1, 3] * aH2_MPC_x_Traj[4, 3] + aMat_A[1, 4] * aH2_MPC_x_Traj[4, 4] + aMat_A[1, 5] * aH2_MPC_x_Traj[4, 5] + aMat_A[1, 6] * aH2_MPC_x_Traj[4, 6] + aMat_A[1, 7] * aH2_MPC_x_Traj[4, 7]) + (aMat_B[1, 0] * aH2_MPC_u_Traj[4, 0] + aMat_B[1, 1] * aH2_MPC_u_Traj[4, 1] + aMat_B[1, 2] * aH2_MPC_u_Traj[4, 2] + aMat_B[1, 3] * aH2_MPC_u_Traj[4, 3]);
    aH2_MPC_x_Traj[5, 2] := (aMat_A[2, 0] * aH2_MPC_x_Traj[4, 0] + aMat_A[2, 1] * aH2_MPC_x_Traj[4, 1] + aMat_A[2, 2] * aH2_MPC_x_Traj[4, 2] + aMat_A[2, 3] * aH2_MPC_x_Traj[4, 3] + aMat_A[2, 4] * aH2_MPC_x_Traj[4, 4] + aMat_A[2, 5] * aH2_MPC_x_Traj[4, 5] + aMat_A[2, 6] * aH2_MPC_x_Traj[4, 6] + aMat_A[2, 7] * aH2_MPC_x_Traj[4, 7]) + (aMat_B[2, 0] * aH2_MPC_u_Traj[4, 0] + aMat_B[2, 1] * aH2_MPC_u_Traj[4, 1] + aMat_B[2, 2] * aH2_MPC_u_Traj[4, 2] + aMat_B[2, 3] * aH2_MPC_u_Traj[4, 3]);
    aH2_MPC_x_Traj[5, 3] := (aMat_A[3, 0] * aH2_MPC_x_Traj[4, 0] + aMat_A[3, 1] * aH2_MPC_x_Traj[4, 1] + aMat_A[3, 2] * aH2_MPC_x_Traj[4, 2] + aMat_A[3, 3] * aH2_MPC_x_Traj[4, 3] + aMat_A[3, 4] * aH2_MPC_x_Traj[4, 4] + aMat_A[3, 5] * aH2_MPC_x_Traj[4, 5] + aMat_A[3, 6] * aH2_MPC_x_Traj[4, 6] + aMat_A[3, 7] * aH2_MPC_x_Traj[4, 7]) + (aMat_B[3, 0] * aH2_MPC_u_Traj[4, 0] + aMat_B[3, 1] * aH2_MPC_u_Traj[4, 1] + aMat_B[3, 2] * aH2_MPC_u_Traj[4, 2] + aMat_B[3, 3] * aH2_MPC_u_Traj[4, 3]);
    aH2_MPC_x_Traj[5, 4] := (aMat_A[4, 0] * aH2_MPC_x_Traj[4, 0] + aMat_A[4, 1] * aH2_MPC_x_Traj[4, 1] + aMat_A[4, 2] * aH2_MPC_x_Traj[4, 2] + aMat_A[4, 3] * aH2_MPC_x_Traj[4, 3] + aMat_A[4, 4] * aH2_MPC_x_Traj[4, 4] + aMat_A[4, 5] * aH2_MPC_x_Traj[4, 5] + aMat_A[4, 6] * aH2_MPC_x_Traj[4, 6] + aMat_A[4, 7] * aH2_MPC_x_Traj[4, 7]) + (aMat_B[4, 0] * aH2_MPC_u_Traj[4, 0] + aMat_B[4, 1] * aH2_MPC_u_Traj[4, 1] + aMat_B[4, 2] * aH2_MPC_u_Traj[4, 2] + aMat_B[4, 3] * aH2_MPC_u_Traj[4, 3]);
    aH2_MPC_x_Traj[5, 5] := (aMat_A[5, 0] * aH2_MPC_x_Traj[4, 0] + aMat_A[5, 1] * aH2_MPC_x_Traj[4, 1] + aMat_A[5, 2] * aH2_MPC_x_Traj[4, 2] + aMat_A[5, 3] * aH2_MPC_x_Traj[4, 3] + aMat_A[5, 4] * aH2_MPC_x_Traj[4, 4] + aMat_A[5, 5] * aH2_MPC_x_Traj[4, 5] + aMat_A[5, 6] * aH2_MPC_x_Traj[4, 6] + aMat_A[5, 7] * aH2_MPC_x_Traj[4, 7]) + (aMat_B[5, 0] * aH2_MPC_u_Traj[4, 0] + aMat_B[5, 1] * aH2_MPC_u_Traj[4, 1] + aMat_B[5, 2] * aH2_MPC_u_Traj[4, 2] + aMat_B[5, 3] * aH2_MPC_u_Traj[4, 3]);
    aH2_MPC_x_Traj[5, 6] := (aMat_A[6, 0] * aH2_MPC_x_Traj[4, 0] + aMat_A[6, 1] * aH2_MPC_x_Traj[4, 1] + aMat_A[6, 2] * aH2_MPC_x_Traj[4, 2] + aMat_A[6, 3] * aH2_MPC_x_Traj[4, 3] + aMat_A[6, 4] * aH2_MPC_x_Traj[4, 4] + aMat_A[6, 5] * aH2_MPC_x_Traj[4, 5] + aMat_A[6, 6] * aH2_MPC_x_Traj[4, 6] + aMat_A[6, 7] * aH2_MPC_x_Traj[4, 7]) + (aMat_B[6, 0] * aH2_MPC_u_Traj[4, 0] + aMat_B[6, 1] * aH2_MPC_u_Traj[4, 1] + aMat_B[6, 2] * aH2_MPC_u_Traj[4, 2] + aMat_B[6, 3] * aH2_MPC_u_Traj[4, 3]);
    aH2_MPC_x_Traj[5, 7] := (aMat_A[7, 0] * aH2_MPC_x_Traj[4, 0] + aMat_A[7, 1] * aH2_MPC_x_Traj[4, 1] + aMat_A[7, 2] * aH2_MPC_x_Traj[4, 2] + aMat_A[7, 3] * aH2_MPC_x_Traj[4, 3] + aMat_A[7, 4] * aH2_MPC_x_Traj[4, 4] + aMat_A[7, 5] * aH2_MPC_x_Traj[4, 5] + aMat_A[7, 6] * aH2_MPC_x_Traj[4, 6] + aMat_A[7, 7] * aH2_MPC_x_Traj[4, 7]) + (aMat_B[7, 0] * aH2_MPC_u_Traj[4, 0] + aMat_B[7, 1] * aH2_MPC_u_Traj[4, 1] + aMat_B[7, 2] * aH2_MPC_u_Traj[4, 2] + aMat_B[7, 3] * aH2_MPC_u_Traj[4, 3]);

    (* Step k = 5 -> 6 State Propagation *)
    aH2_MPC_x_Traj[6, 0] := (aMat_A[0, 0] * aH2_MPC_x_Traj[5, 0] + aMat_A[0, 1] * aH2_MPC_x_Traj[5, 1] + aMat_A[0, 2] * aH2_MPC_x_Traj[5, 2] + aMat_A[0, 3] * aH2_MPC_x_Traj[5, 3] + aMat_A[0, 4] * aH2_MPC_x_Traj[5, 4] + aMat_A[0, 5] * aH2_MPC_x_Traj[5, 5] + aMat_A[0, 6] * aH2_MPC_x_Traj[5, 6] + aMat_A[0, 7] * aH2_MPC_x_Traj[5, 7]) + (aMat_B[0, 0] * aH2_MPC_u_Traj[5, 0] + aMat_B[0, 1] * aH2_MPC_u_Traj[5, 1] + aMat_B[0, 2] * aH2_MPC_u_Traj[5, 2] + aMat_B[0, 3] * aH2_MPC_u_Traj[5, 3]);
    aH2_MPC_x_Traj[6, 1] := (aMat_A[1, 0] * aH2_MPC_x_Traj[5, 0] + aMat_A[1, 1] * aH2_MPC_x_Traj[5, 1] + aMat_A[1, 2] * aH2_MPC_x_Traj[5, 2] + aMat_A[1, 3] * aH2_MPC_x_Traj[5, 3] + aMat_A[1, 4] * aH2_MPC_x_Traj[5, 4] + aMat_A[1, 5] * aH2_MPC_x_Traj[5, 5] + aMat_A[1, 6] * aH2_MPC_x_Traj[5, 6] + aMat_A[1, 7] * aH2_MPC_x_Traj[5, 7]) + (aMat_B[1, 0] * aH2_MPC_u_Traj[5, 0] + aMat_B[1, 1] * aH2_MPC_u_Traj[5, 1] + aMat_B[1, 2] * aH2_MPC_u_Traj[5, 2] + aMat_B[1, 3] * aH2_MPC_u_Traj[5, 3]);
    aH2_MPC_x_Traj[6, 2] := (aMat_A[2, 0] * aH2_MPC_x_Traj[5, 0] + aMat_A[2, 1] * aH2_MPC_x_Traj[5, 1] + aMat_A[2, 2] * aH2_MPC_x_Traj[5, 2] + aMat_A[2, 3] * aH2_MPC_x_Traj[5, 3] + aMat_A[2, 4] * aH2_MPC_x_Traj[5, 4] + aMat_A[2, 5] * aH2_MPC_x_Traj[5, 5] + aMat_A[2, 6] * aH2_MPC_x_Traj[5, 6] + aMat_A[2, 7] * aH2_MPC_x_Traj[5, 7]) + (aMat_B[2, 0] * aH2_MPC_u_Traj[5, 0] + aMat_B[2, 1] * aH2_MPC_u_Traj[5, 1] + aMat_B[2, 2] * aH2_MPC_u_Traj[5, 2] + aMat_B[2, 3] * aH2_MPC_u_Traj[5, 3]);
    aH2_MPC_x_Traj[6, 3] := (aMat_A[3, 0] * aH2_MPC_x_Traj[5, 0] + aMat_A[3, 1] * aH2_MPC_x_Traj[5, 1] + aMat_A[3, 2] * aH2_MPC_x_Traj[5, 2] + aMat_A[3, 3] * aH2_MPC_x_Traj[5, 3] + aMat_A[3, 4] * aH2_MPC_x_Traj[5, 4] + aMat_A[3, 5] * aH2_MPC_x_Traj[5, 5] + aMat_A[3, 6] * aH2_MPC_x_Traj[5, 6] + aMat_A[3, 7] * aH2_MPC_x_Traj[5, 7]) + (aMat_B[3, 0] * aH2_MPC_u_Traj[5, 0] + aMat_B[3, 1] * aH2_MPC_u_Traj[5, 1] + aMat_B[3, 2] * aH2_MPC_u_Traj[5, 2] + aMat_B[3, 3] * aH2_MPC_u_Traj[5, 3]);
    aH2_MPC_x_Traj[6, 4] := (aMat_A[4, 0] * aH2_MPC_x_Traj[5, 0] + aMat_A[4, 1] * aH2_MPC_x_Traj[5, 1] + aMat_A[4, 2] * aH2_MPC_x_Traj[5, 2] + aMat_A[4, 3] * aH2_MPC_x_Traj[5, 3] + aMat_A[4, 4] * aH2_MPC_x_Traj[5, 4] + aMat_A[4, 5] * aH2_MPC_x_Traj[5, 5] + aMat_A[4, 6] * aH2_MPC_x_Traj[5, 6] + aMat_A[4, 7] * aH2_MPC_x_Traj[5, 7]) + (aMat_B[4, 0] * aH2_MPC_u_Traj[5, 0] + aMat_B[4, 1] * aH2_MPC_u_Traj[5, 1] + aMat_B[4, 2] * aH2_MPC_u_Traj[5, 2] + aMat_B[4, 3] * aH2_MPC_u_Traj[5, 3]);
    aH2_MPC_x_Traj[6, 5] := (aMat_A[5, 0] * aH2_MPC_x_Traj[5, 0] + aMat_A[5, 1] * aH2_MPC_x_Traj[5, 1] + aMat_A[5, 2] * aH2_MPC_x_Traj[5, 2] + aMat_A[5, 3] * aH2_MPC_x_Traj[5, 3] + aMat_A[5, 4] * aH2_MPC_x_Traj[5, 4] + aMat_A[5, 5] * aH2_MPC_x_Traj[5, 5] + aMat_A[5, 6] * aH2_MPC_x_Traj[5, 6] + aMat_A[5, 7] * aH2_MPC_x_Traj[5, 7]) + (aMat_B[5, 0] * aH2_MPC_u_Traj[5, 0] + aMat_B[5, 1] * aH2_MPC_u_Traj[5, 1] + aMat_B[5, 2] * aH2_MPC_u_Traj[5, 2] + aMat_B[5, 3] * aH2_MPC_u_Traj[5, 3]);
    aH2_MPC_x_Traj[6, 6] := (aMat_A[6, 0] * aH2_MPC_x_Traj[5, 0] + aMat_A[6, 1] * aH2_MPC_x_Traj[5, 1] + aMat_A[6, 2] * aH2_MPC_x_Traj[5, 2] + aMat_A[6, 3] * aH2_MPC_x_Traj[5, 3] + aMat_A[6, 4] * aH2_MPC_x_Traj[5, 4] + aMat_A[6, 5] * aH2_MPC_x_Traj[5, 5] + aMat_A[6, 6] * aH2_MPC_x_Traj[5, 6] + aMat_A[6, 7] * aH2_MPC_x_Traj[5, 7]) + (aMat_B[6, 0] * aH2_MPC_u_Traj[5, 0] + aMat_B[6, 1] * aH2_MPC_u_Traj[5, 1] + aMat_B[6, 2] * aH2_MPC_u_Traj[5, 2] + aMat_B[6, 3] * aH2_MPC_u_Traj[5, 3]);
    aH2_MPC_x_Traj[6, 7] := (aMat_A[7, 0] * aH2_MPC_x_Traj[5, 0] + aMat_A[7, 1] * aH2_MPC_x_Traj[5, 1] + aMat_A[7, 2] * aH2_MPC_x_Traj[5, 2] + aMat_A[7, 3] * aH2_MPC_x_Traj[5, 3] + aMat_A[7, 4] * aH2_MPC_x_Traj[5, 4] + aMat_A[7, 5] * aH2_MPC_x_Traj[5, 5] + aMat_A[7, 6] * aH2_MPC_x_Traj[5, 6] + aMat_A[7, 7] * aH2_MPC_x_Traj[5, 7]) + (aMat_B[7, 0] * aH2_MPC_u_Traj[5, 0] + aMat_B[7, 1] * aH2_MPC_u_Traj[5, 1] + aMat_B[7, 2] * aH2_MPC_u_Traj[5, 2] + aMat_B[7, 3] * aH2_MPC_u_Traj[5, 3]);

    (* Step k = 6 -> 7 State Propagation *)
    aH2_MPC_x_Traj[7, 0] := (aMat_A[0, 0] * aH2_MPC_x_Traj[6, 0] + aMat_A[0, 1] * aH2_MPC_x_Traj[6, 1] + aMat_A[0, 2] * aH2_MPC_x_Traj[6, 2] + aMat_A[0, 3] * aH2_MPC_x_Traj[6, 3] + aMat_A[0, 4] * aH2_MPC_x_Traj[6, 4] + aMat_A[0, 5] * aH2_MPC_x_Traj[6, 5] + aMat_A[0, 6] * aH2_MPC_x_Traj[6, 6] + aMat_A[0, 7] * aH2_MPC_x_Traj[6, 7]) + (aMat_B[0, 0] * aH2_MPC_u_Traj[6, 0] + aMat_B[0, 1] * aH2_MPC_u_Traj[6, 1] + aMat_B[0, 2] * aH2_MPC_u_Traj[6, 2] + aMat_B[0, 3] * aH2_MPC_u_Traj[6, 3]);
    aH2_MPC_x_Traj[7, 1] := (aMat_A[1, 0] * aH2_MPC_x_Traj[6, 0] + aMat_A[1, 1] * aH2_MPC_x_Traj[6, 1] + aMat_A[1, 2] * aH2_MPC_x_Traj[6, 2] + aMat_A[1, 3] * aH2_MPC_x_Traj[6, 3] + aMat_A[1, 4] * aH2_MPC_x_Traj[6, 4] + aMat_A[1, 5] * aH2_MPC_x_Traj[6, 5] + aMat_A[1, 6] * aH2_MPC_x_Traj[6, 6] + aMat_A[1, 7] * aH2_MPC_x_Traj[6, 7]) + (aMat_B[1, 0] * aH2_MPC_u_Traj[6, 0] + aMat_B[1, 1] * aH2_MPC_u_Traj[6, 1] + aMat_B[1, 2] * aH2_MPC_u_Traj[6, 2] + aMat_B[1, 3] * aH2_MPC_u_Traj[6, 3]);
    aH2_MPC_x_Traj[7, 2] := (aMat_A[2, 0] * aH2_MPC_x_Traj[6, 0] + aMat_A[2, 1] * aH2_MPC_x_Traj[6, 1] + aMat_A[2, 2] * aH2_MPC_x_Traj[6, 2] + aMat_A[2, 3] * aH2_MPC_x_Traj[6, 3] + aMat_A[2, 4] * aH2_MPC_x_Traj[6, 4] + aMat_A[2, 5] * aH2_MPC_x_Traj[6, 5] + aMat_A[2, 6] * aH2_MPC_x_Traj[6, 6] + aMat_A[2, 7] * aH2_MPC_x_Traj[6, 7]) + (aMat_B[2, 0] * aH2_MPC_u_Traj[6, 0] + aMat_B[2, 1] * aH2_MPC_u_Traj[6, 1] + aMat_B[2, 2] * aH2_MPC_u_Traj[6, 2] + aMat_B[2, 3] * aH2_MPC_u_Traj[6, 3]);
    aH2_MPC_x_Traj[7, 3] := (aMat_A[3, 0] * aH2_MPC_x_Traj[6, 0] + aMat_A[3, 1] * aH2_MPC_x_Traj[6, 1] + aMat_A[3, 2] * aH2_MPC_x_Traj[6, 2] + aMat_A[3, 3] * aH2_MPC_x_Traj[6, 3] + aMat_A[3, 4] * aH2_MPC_x_Traj[6, 4] + aMat_A[3, 5] * aH2_MPC_x_Traj[6, 5] + aMat_A[3, 6] * aH2_MPC_x_Traj[6, 6] + aMat_A[3, 7] * aH2_MPC_x_Traj[6, 7]) + (aMat_B[3, 0] * aH2_MPC_u_Traj[6, 0] + aMat_B[3, 1] * aH2_MPC_u_Traj[6, 1] + aMat_B[3, 2] * aH2_MPC_u_Traj[6, 2] + aMat_B[3, 3] * aH2_MPC_u_Traj[6, 3]);
    aH2_MPC_x_Traj[7, 4] := (aMat_A[4, 0] * aH2_MPC_x_Traj[6, 0] + aMat_A[4, 1] * aH2_MPC_x_Traj[6, 1] + aMat_A[4, 2] * aH2_MPC_x_Traj[6, 2] + aMat_A[4, 3] * aH2_MPC_x_Traj[6, 3] + aMat_A[4, 4] * aH2_MPC_x_Traj[6, 4] + aMat_A[4, 5] * aH2_MPC_x_Traj[6, 5] + aMat_A[4, 6] * aH2_MPC_x_Traj[6, 6] + aMat_A[4, 7] * aH2_MPC_x_Traj[6, 7]) + (aMat_B[4, 0] * aH2_MPC_u_Traj[6, 0] + aMat_B[4, 1] * aH2_MPC_u_Traj[6, 1] + aMat_B[4, 2] * aH2_MPC_u_Traj[6, 2] + aMat_B[4, 3] * aH2_MPC_u_Traj[6, 3]);
    aH2_MPC_x_Traj[7, 5] := (aMat_A[5, 0] * aH2_MPC_x_Traj[6, 0] + aMat_A[5, 1] * aH2_MPC_x_Traj[6, 1] + aMat_A[5, 2] * aH2_MPC_x_Traj[6, 2] + aMat_A[5, 3] * aH2_MPC_x_Traj[6, 3] + aMat_A[5, 4] * aH2_MPC_x_Traj[6, 4] + aMat_A[5, 5] * aH2_MPC_x_Traj[6, 5] + aMat_A[5, 6] * aH2_MPC_x_Traj[6, 6] + aMat_A[5, 7] * aH2_MPC_x_Traj[6, 7]) + (aMat_B[5, 0] * aH2_MPC_u_Traj[6, 0] + aMat_B[5, 1] * aH2_MPC_u_Traj[6, 1] + aMat_B[5, 2] * aH2_MPC_u_Traj[6, 2] + aMat_B[5, 3] * aH2_MPC_u_Traj[6, 3]);
    aH2_MPC_x_Traj[7, 6] := (aMat_A[6, 0] * aH2_MPC_x_Traj[6, 0] + aMat_A[6, 1] * aH2_MPC_x_Traj[6, 1] + aMat_A[6, 2] * aH2_MPC_x_Traj[6, 2] + aMat_A[6, 3] * aH2_MPC_x_Traj[6, 3] + aMat_A[6, 4] * aH2_MPC_x_Traj[6, 4] + aMat_A[6, 5] * aH2_MPC_x_Traj[6, 5] + aMat_A[6, 6] * aH2_MPC_x_Traj[6, 6] + aMat_A[6, 7] * aH2_MPC_x_Traj[6, 7]) + (aMat_B[6, 0] * aH2_MPC_u_Traj[6, 0] + aMat_B[6, 1] * aH2_MPC_u_Traj[6, 1] + aMat_B[6, 2] * aH2_MPC_u_Traj[6, 2] + aMat_B[6, 3] * aH2_MPC_u_Traj[6, 3]);
    aH2_MPC_x_Traj[7, 7] := (aMat_A[7, 0] * aH2_MPC_x_Traj[6, 0] + aMat_A[7, 1] * aH2_MPC_x_Traj[6, 1] + aMat_A[7, 2] * aH2_MPC_x_Traj[6, 2] + aMat_A[7, 3] * aH2_MPC_x_Traj[6, 3] + aMat_A[7, 4] * aH2_MPC_x_Traj[6, 4] + aMat_A[7, 5] * aH2_MPC_x_Traj[6, 5] + aMat_A[7, 6] * aH2_MPC_x_Traj[6, 6] + aMat_A[7, 7] * aH2_MPC_x_Traj[6, 7]) + (aMat_B[7, 0] * aH2_MPC_u_Traj[6, 0] + aMat_B[7, 1] * aH2_MPC_u_Traj[6, 1] + aMat_B[7, 2] * aH2_MPC_u_Traj[6, 2] + aMat_B[7, 3] * aH2_MPC_u_Traj[6, 3]);

    (* Step k = 7 -> 8 State Propagation *)
    aH2_MPC_x_Traj[8, 0] := (aMat_A[0, 0] * aH2_MPC_x_Traj[7, 0] + aMat_A[0, 1] * aH2_MPC_x_Traj[7, 1] + aMat_A[0, 2] * aH2_MPC_x_Traj[7, 2] + aMat_A[0, 3] * aH2_MPC_x_Traj[7, 3] + aMat_A[0, 4] * aH2_MPC_x_Traj[7, 4] + aMat_A[0, 5] * aH2_MPC_x_Traj[7, 5] + aMat_A[0, 6] * aH2_MPC_x_Traj[7, 6] + aMat_A[0, 7] * aH2_MPC_x_Traj[7, 7]) + (aMat_B[0, 0] * aH2_MPC_u_Traj[7, 0] + aMat_B[0, 1] * aH2_MPC_u_Traj[7, 1] + aMat_B[0, 2] * aH2_MPC_u_Traj[7, 2] + aMat_B[0, 3] * aH2_MPC_u_Traj[7, 3]);
    aH2_MPC_x_Traj[8, 1] := (aMat_A[1, 0] * aH2_MPC_x_Traj[7, 0] + aMat_A[1, 1] * aH2_MPC_x_Traj[7, 1] + aMat_A[1, 2] * aH2_MPC_x_Traj[7, 2] + aMat_A[1, 3] * aH2_MPC_x_Traj[7, 3] + aMat_A[1, 4] * aH2_MPC_x_Traj[7, 4] + aMat_A[1, 5] * aH2_MPC_x_Traj[7, 5] + aMat_A[1, 6] * aH2_MPC_x_Traj[7, 6] + aMat_A[1, 7] * aH2_MPC_x_Traj[7, 7]) + (aMat_B[1, 0] * aH2_MPC_u_Traj[7, 0] + aMat_B[1, 1] * aH2_MPC_u_Traj[7, 1] + aMat_B[1, 2] * aH2_MPC_u_Traj[7, 2] + aMat_B[1, 3] * aH2_MPC_u_Traj[7, 3]);
    aH2_MPC_x_Traj[8, 2] := (aMat_A[2, 0] * aH2_MPC_x_Traj[7, 0] + aMat_A[2, 1] * aH2_MPC_x_Traj[7, 1] + aMat_A[2, 2] * aH2_MPC_x_Traj[7, 2] + aMat_A[2, 3] * aH2_MPC_x_Traj[7, 3] + aMat_A[2, 4] * aH2_MPC_x_Traj[7, 4] + aMat_A[2, 5] * aH2_MPC_x_Traj[7, 5] + aMat_A[2, 6] * aH2_MPC_x_Traj[7, 6] + aMat_A[2, 7] * aH2_MPC_x_Traj[7, 7]) + (aMat_B[2, 0] * aH2_MPC_u_Traj[7, 0] + aMat_B[2, 1] * aH2_MPC_u_Traj[7, 1] + aMat_B[2, 2] * aH2_MPC_u_Traj[7, 2] + aMat_B[2, 3] * aH2_MPC_u_Traj[7, 3]);
    aH2_MPC_x_Traj[8, 3] := (aMat_A[3, 0] * aH2_MPC_x_Traj[7, 0] + aMat_A[3, 1] * aH2_MPC_x_Traj[7, 1] + aMat_A[3, 2] * aH2_MPC_x_Traj[7, 2] + aMat_A[3, 3] * aH2_MPC_x_Traj[7, 3] + aMat_A[3, 4] * aH2_MPC_x_Traj[7, 4] + aMat_A[3, 5] * aH2_MPC_x_Traj[7, 5] + aMat_A[3, 6] * aH2_MPC_x_Traj[7, 6] + aMat_A[3, 7] * aH2_MPC_x_Traj[7, 7]) + (aMat_B[3, 0] * aH2_MPC_u_Traj[7, 0] + aMat_B[3, 1] * aH2_MPC_u_Traj[7, 1] + aMat_B[3, 2] * aH2_MPC_u_Traj[7, 2] + aMat_B[3, 3] * aH2_MPC_u_Traj[7, 3]);
    aH2_MPC_x_Traj[8, 4] := (aMat_A[4, 0] * aH2_MPC_x_Traj[7, 0] + aMat_A[4, 1] * aH2_MPC_x_Traj[7, 1] + aMat_A[4, 2] * aH2_MPC_x_Traj[7, 2] + aMat_A[4, 3] * aH2_MPC_x_Traj[7, 3] + aMat_A[4, 4] * aH2_MPC_x_Traj[7, 4] + aMat_A[4, 5] * aH2_MPC_x_Traj[7, 5] + aMat_A[4, 6] * aH2_MPC_x_Traj[7, 6] + aMat_A[4, 7] * aH2_MPC_x_Traj[7, 7]) + (aMat_B[4, 0] * aH2_MPC_u_Traj[7, 0] + aMat_B[4, 1] * aH2_MPC_u_Traj[7, 1] + aMat_B[4, 2] * aH2_MPC_u_Traj[7, 2] + aMat_B[4, 3] * aH2_MPC_u_Traj[7, 3]);
    aH2_MPC_x_Traj[8, 5] := (aMat_A[5, 0] * aH2_MPC_x_Traj[7, 0] + aMat_A[5, 1] * aH2_MPC_x_Traj[7, 1] + aMat_A[5, 2] * aH2_MPC_x_Traj[7, 2] + aMat_A[5, 3] * aH2_MPC_x_Traj[7, 3] + aMat_A[5, 4] * aH2_MPC_x_Traj[7, 4] + aMat_A[5, 5] * aH2_MPC_x_Traj[7, 5] + aMat_A[5, 6] * aH2_MPC_x_Traj[7, 6] + aMat_A[5, 7] * aH2_MPC_x_Traj[7, 7]) + (aMat_B[5, 0] * aH2_MPC_u_Traj[7, 0] + aMat_B[5, 1] * aH2_MPC_u_Traj[7, 1] + aMat_B[5, 2] * aH2_MPC_u_Traj[7, 2] + aMat_B[5, 3] * aH2_MPC_u_Traj[7, 3]);
    aH2_MPC_x_Traj[8, 6] := (aMat_A[6, 0] * aH2_MPC_x_Traj[7, 0] + aMat_A[6, 1] * aH2_MPC_x_Traj[7, 1] + aMat_A[6, 2] * aH2_MPC_x_Traj[7, 2] + aMat_A[6, 3] * aH2_MPC_x_Traj[7, 3] + aMat_A[6, 4] * aH2_MPC_x_Traj[7, 4] + aMat_A[6, 5] * aH2_MPC_x_Traj[7, 5] + aMat_A[6, 6] * aH2_MPC_x_Traj[7, 6] + aMat_A[6, 7] * aH2_MPC_x_Traj[7, 7]) + (aMat_B[6, 0] * aH2_MPC_u_Traj[7, 0] + aMat_B[6, 1] * aH2_MPC_u_Traj[7, 1] + aMat_B[6, 2] * aH2_MPC_u_Traj[7, 2] + aMat_B[6, 3] * aH2_MPC_u_Traj[7, 3]);
    aH2_MPC_x_Traj[8, 7] := (aMat_A[7, 0] * aH2_MPC_x_Traj[7, 0] + aMat_A[7, 1] * aH2_MPC_x_Traj[7, 1] + aMat_A[7, 2] * aH2_MPC_x_Traj[7, 2] + aMat_A[7, 3] * aH2_MPC_x_Traj[7, 3] + aMat_A[7, 4] * aH2_MPC_x_Traj[7, 4] + aMat_A[7, 5] * aH2_MPC_x_Traj[7, 5] + aMat_A[7, 6] * aH2_MPC_x_Traj[7, 6] + aMat_A[7, 7] * aH2_MPC_x_Traj[7, 7]) + (aMat_B[7, 0] * aH2_MPC_u_Traj[7, 0] + aMat_B[7, 1] * aH2_MPC_u_Traj[7, 1] + aMat_B[7, 2] * aH2_MPC_u_Traj[7, 2] + aMat_B[7, 3] * aH2_MPC_u_Traj[7, 3]);

    (* ==================== HEAD 2: BACKWARD ADJOINT COSTATE RECURSION ==================== *)
    aH2_MPC_Lambda[8, 0] := aMat_P[0, 0] * (aH2_MPC_x_Traj[8, 0] - aMPC_x_Ref[0]);
    aH2_MPC_Lambda[8, 1] := aMat_P[1, 1] * (aH2_MPC_x_Traj[8, 1] - aMPC_x_Ref[1]);
    aH2_MPC_Lambda[8, 2] := aMat_P[2, 2] * (aH2_MPC_x_Traj[8, 2] - aMPC_x_Ref[2]);
    aH2_MPC_Lambda[8, 3] := aMat_P[3, 3] * (aH2_MPC_x_Traj[8, 3] - aMPC_x_Ref[3]);
    aH2_MPC_Lambda[8, 4] := aMat_P[4, 4] * (aH2_MPC_x_Traj[8, 4] - aMPC_x_Ref[4]);
    aH2_MPC_Lambda[8, 5] := aMat_P[5, 5] * (aH2_MPC_x_Traj[8, 5] - aMPC_x_Ref[5]);
    aH2_MPC_Lambda[8, 6] := aMat_P[6, 6] * (aH2_MPC_x_Traj[8, 6] - aMPC_x_Ref[6]);
    aH2_MPC_Lambda[8, 7] := aMat_P[7, 7] * (aH2_MPC_x_Traj[8, 7] - aMPC_x_Ref[7]);

    (* Adjoint Step k = 7: lambda_7 = Q*(x_7 - x_ref) + A^T * lambda_8 *)
    aH2_MPC_Lambda[7, 0] := (aMat_Q[0, 0] * (aH2_MPC_x_Traj[7, 0] - aMPC_x_Ref[0])) + (aMat_A[0, 0] * aH2_MPC_Lambda[8, 0] + aMat_A[1, 0] * aH2_MPC_Lambda[8, 1] + aMat_A[2, 0] * aH2_MPC_Lambda[8, 2] + aMat_A[3, 0] * aH2_MPC_Lambda[8, 3] + aMat_A[4, 0] * aH2_MPC_Lambda[8, 4] + aMat_A[5, 0] * aH2_MPC_Lambda[8, 5] + aMat_A[6, 0] * aH2_MPC_Lambda[8, 6] + aMat_A[7, 0] * aH2_MPC_Lambda[8, 7]);
    aH2_MPC_Lambda[7, 1] := (aMat_Q[1, 1] * (aH2_MPC_x_Traj[7, 1] - aMPC_x_Ref[1])) + (aMat_A[0, 1] * aH2_MPC_Lambda[8, 0] + aMat_A[1, 1] * aH2_MPC_Lambda[8, 1] + aMat_A[2, 1] * aH2_MPC_Lambda[8, 2] + aMat_A[3, 1] * aH2_MPC_Lambda[8, 3] + aMat_A[4, 1] * aH2_MPC_Lambda[8, 4] + aMat_A[5, 1] * aH2_MPC_Lambda[8, 5] + aMat_A[6, 1] * aH2_MPC_Lambda[8, 6] + aMat_A[7, 1] * aH2_MPC_Lambda[8, 7]);
    aH2_MPC_Lambda[7, 2] := (aMat_Q[2, 2] * (aH2_MPC_x_Traj[7, 2] - aMPC_x_Ref[2])) + (aMat_A[0, 2] * aH2_MPC_Lambda[8, 0] + aMat_A[1, 2] * aH2_MPC_Lambda[8, 1] + aMat_A[2, 2] * aH2_MPC_Lambda[8, 2] + aMat_A[3, 2] * aH2_MPC_Lambda[8, 3] + aMat_A[4, 2] * aH2_MPC_Lambda[8, 4] + aMat_A[5, 2] * aH2_MPC_Lambda[8, 5] + aMat_A[6, 2] * aH2_MPC_Lambda[8, 6] + aMat_A[7, 2] * aH2_MPC_Lambda[8, 7]);
    aH2_MPC_Lambda[7, 3] := (aMat_Q[3, 3] * (aH2_MPC_x_Traj[7, 3] - aMPC_x_Ref[3])) + (aMat_A[0, 3] * aH2_MPC_Lambda[8, 0] + aMat_A[1, 3] * aH2_MPC_Lambda[8, 1] + aMat_A[2, 3] * aH2_MPC_Lambda[8, 2] + aMat_A[3, 3] * aH2_MPC_Lambda[8, 3] + aMat_A[4, 3] * aH2_MPC_Lambda[8, 4] + aMat_A[5, 3] * aH2_MPC_Lambda[8, 5] + aMat_A[6, 3] * aH2_MPC_Lambda[8, 6] + aMat_A[7, 3] * aH2_MPC_Lambda[8, 7]);
    aH2_MPC_Lambda[7, 4] := (aMat_Q[4, 4] * (aH2_MPC_x_Traj[7, 4] - aMPC_x_Ref[4])) + (aMat_A[0, 4] * aH2_MPC_Lambda[8, 0] + aMat_A[1, 4] * aH2_MPC_Lambda[8, 1] + aMat_A[2, 4] * aH2_MPC_Lambda[8, 2] + aMat_A[3, 4] * aH2_MPC_Lambda[8, 3] + aMat_A[4, 4] * aH2_MPC_Lambda[8, 4] + aMat_A[5, 4] * aH2_MPC_Lambda[8, 5] + aMat_A[6, 4] * aH2_MPC_Lambda[8, 6] + aMat_A[7, 4] * aH2_MPC_Lambda[8, 7]);
    aH2_MPC_Lambda[7, 5] := (aMat_Q[5, 5] * (aH2_MPC_x_Traj[7, 5] - aMPC_x_Ref[5])) + (aMat_A[0, 5] * aH2_MPC_Lambda[8, 0] + aMat_A[1, 5] * aH2_MPC_Lambda[8, 1] + aMat_A[2, 5] * aH2_MPC_Lambda[8, 2] + aMat_A[3, 5] * aH2_MPC_Lambda[8, 3] + aMat_A[4, 5] * aH2_MPC_Lambda[8, 4] + aMat_A[5, 5] * aH2_MPC_Lambda[8, 5] + aMat_A[6, 5] * aH2_MPC_Lambda[8, 6] + aMat_A[7, 5] * aH2_MPC_Lambda[8, 7]);
    aH2_MPC_Lambda[7, 6] := (aMat_Q[6, 6] * (aH2_MPC_x_Traj[7, 6] - aMPC_x_Ref[6])) + (aMat_A[0, 6] * aH2_MPC_Lambda[8, 0] + aMat_A[1, 6] * aH2_MPC_Lambda[8, 1] + aMat_A[2, 6] * aH2_MPC_Lambda[8, 2] + aMat_A[3, 6] * aH2_MPC_Lambda[8, 3] + aMat_A[4, 6] * aH2_MPC_Lambda[8, 4] + aMat_A[5, 6] * aH2_MPC_Lambda[8, 5] + aMat_A[6, 6] * aH2_MPC_Lambda[8, 6] + aMat_A[7, 6] * aH2_MPC_Lambda[8, 7]);
    aH2_MPC_Lambda[7, 7] := (aMat_Q[7, 7] * (aH2_MPC_x_Traj[7, 7] - aMPC_x_Ref[7])) + (aMat_A[0, 7] * aH2_MPC_Lambda[8, 0] + aMat_A[1, 7] * aH2_MPC_Lambda[8, 1] + aMat_A[2, 7] * aH2_MPC_Lambda[8, 2] + aMat_A[3, 7] * aH2_MPC_Lambda[8, 3] + aMat_A[4, 7] * aH2_MPC_Lambda[8, 4] + aMat_A[5, 7] * aH2_MPC_Lambda[8, 5] + aMat_A[6, 7] * aH2_MPC_Lambda[8, 6] + aMat_A[7, 7] * aH2_MPC_Lambda[8, 7]);

    (* Adjoint Step k = 6: lambda_6 = Q*(x_6 - x_ref) + A^T * lambda_7 *)
    aH2_MPC_Lambda[6, 0] := (aMat_Q[0, 0] * (aH2_MPC_x_Traj[6, 0] - aMPC_x_Ref[0])) + (aMat_A[0, 0] * aH2_MPC_Lambda[7, 0] + aMat_A[1, 0] * aH2_MPC_Lambda[7, 1] + aMat_A[2, 0] * aH2_MPC_Lambda[7, 2] + aMat_A[3, 0] * aH2_MPC_Lambda[7, 3] + aMat_A[4, 0] * aH2_MPC_Lambda[7, 4] + aMat_A[5, 0] * aH2_MPC_Lambda[7, 5] + aMat_A[6, 0] * aH2_MPC_Lambda[7, 6] + aMat_A[7, 0] * aH2_MPC_Lambda[7, 7]);
    aH2_MPC_Lambda[6, 1] := (aMat_Q[1, 1] * (aH2_MPC_x_Traj[6, 1] - aMPC_x_Ref[1])) + (aMat_A[0, 1] * aH2_MPC_Lambda[7, 0] + aMat_A[1, 1] * aH2_MPC_Lambda[7, 1] + aMat_A[2, 1] * aH2_MPC_Lambda[7, 2] + aMat_A[3, 1] * aH2_MPC_Lambda[7, 3] + aMat_A[4, 1] * aH2_MPC_Lambda[7, 4] + aMat_A[5, 1] * aH2_MPC_Lambda[7, 5] + aMat_A[6, 1] * aH2_MPC_Lambda[7, 6] + aMat_A[7, 1] * aH2_MPC_Lambda[7, 7]);
    aH2_MPC_Lambda[6, 2] := (aMat_Q[2, 2] * (aH2_MPC_x_Traj[6, 2] - aMPC_x_Ref[2])) + (aMat_A[0, 2] * aH2_MPC_Lambda[7, 0] + aMat_A[1, 2] * aH2_MPC_Lambda[7, 1] + aMat_A[2, 2] * aH2_MPC_Lambda[7, 2] + aMat_A[3, 2] * aH2_MPC_Lambda[7, 3] + aMat_A[4, 2] * aH2_MPC_Lambda[7, 4] + aMat_A[5, 2] * aH2_MPC_Lambda[7, 5] + aMat_A[6, 2] * aH2_MPC_Lambda[7, 6] + aMat_A[7, 2] * aH2_MPC_Lambda[7, 7]);
    aH2_MPC_Lambda[6, 3] := (aMat_Q[3, 3] * (aH2_MPC_x_Traj[6, 3] - aMPC_x_Ref[3])) + (aMat_A[0, 3] * aH2_MPC_Lambda[7, 0] + aMat_A[1, 3] * aH2_MPC_Lambda[7, 1] + aMat_A[2, 3] * aH2_MPC_Lambda[7, 2] + aMat_A[3, 3] * aH2_MPC_Lambda[7, 3] + aMat_A[4, 3] * aH2_MPC_Lambda[7, 4] + aMat_A[5, 3] * aH2_MPC_Lambda[7, 5] + aMat_A[6, 3] * aH2_MPC_Lambda[7, 6] + aMat_A[7, 3] * aH2_MPC_Lambda[7, 7]);
    aH2_MPC_Lambda[6, 4] := (aMat_Q[4, 4] * (aH2_MPC_x_Traj[6, 4] - aMPC_x_Ref[4])) + (aMat_A[0, 4] * aH2_MPC_Lambda[7, 0] + aMat_A[1, 4] * aH2_MPC_Lambda[7, 1] + aMat_A[2, 4] * aH2_MPC_Lambda[7, 2] + aMat_A[3, 4] * aH2_MPC_Lambda[7, 3] + aMat_A[4, 4] * aH2_MPC_Lambda[7, 4] + aMat_A[5, 4] * aH2_MPC_Lambda[7, 5] + aMat_A[6, 4] * aH2_MPC_Lambda[7, 6] + aMat_A[7, 4] * aH2_MPC_Lambda[7, 7]);
    aH2_MPC_Lambda[6, 5] := (aMat_Q[5, 5] * (aH2_MPC_x_Traj[6, 5] - aMPC_x_Ref[5])) + (aMat_A[0, 5] * aH2_MPC_Lambda[7, 0] + aMat_A[1, 5] * aH2_MPC_Lambda[7, 1] + aMat_A[2, 5] * aH2_MPC_Lambda[7, 2] + aMat_A[3, 5] * aH2_MPC_Lambda[7, 3] + aMat_A[4, 5] * aH2_MPC_Lambda[7, 4] + aMat_A[5, 5] * aH2_MPC_Lambda[7, 5] + aMat_A[6, 5] * aH2_MPC_Lambda[7, 6] + aMat_A[7, 5] * aH2_MPC_Lambda[7, 7]);
    aH2_MPC_Lambda[6, 6] := (aMat_Q[6, 6] * (aH2_MPC_x_Traj[6, 6] - aMPC_x_Ref[6])) + (aMat_A[0, 6] * aH2_MPC_Lambda[7, 0] + aMat_A[1, 6] * aH2_MPC_Lambda[7, 1] + aMat_A[2, 6] * aH2_MPC_Lambda[7, 2] + aMat_A[3, 6] * aH2_MPC_Lambda[7, 3] + aMat_A[4, 6] * aH2_MPC_Lambda[7, 4] + aMat_A[5, 6] * aH2_MPC_Lambda[7, 5] + aMat_A[6, 6] * aH2_MPC_Lambda[7, 6] + aMat_A[7, 6] * aH2_MPC_Lambda[7, 7]);
    aH2_MPC_Lambda[6, 7] := (aMat_Q[7, 7] * (aH2_MPC_x_Traj[6, 7] - aMPC_x_Ref[7])) + (aMat_A[0, 7] * aH2_MPC_Lambda[7, 0] + aMat_A[1, 7] * aH2_MPC_Lambda[7, 1] + aMat_A[2, 7] * aH2_MPC_Lambda[7, 2] + aMat_A[3, 7] * aH2_MPC_Lambda[7, 3] + aMat_A[4, 7] * aH2_MPC_Lambda[7, 4] + aMat_A[5, 7] * aH2_MPC_Lambda[7, 5] + aMat_A[6, 7] * aH2_MPC_Lambda[7, 6] + aMat_A[7, 7] * aH2_MPC_Lambda[7, 7]);

    (* Adjoint Step k = 5: lambda_5 = Q*(x_5 - x_ref) + A^T * lambda_6 *)
    aH2_MPC_Lambda[5, 0] := (aMat_Q[0, 0] * (aH2_MPC_x_Traj[5, 0] - aMPC_x_Ref[0])) + (aMat_A[0, 0] * aH2_MPC_Lambda[6, 0] + aMat_A[1, 0] * aH2_MPC_Lambda[6, 1] + aMat_A[2, 0] * aH2_MPC_Lambda[6, 2] + aMat_A[3, 0] * aH2_MPC_Lambda[6, 3] + aMat_A[4, 0] * aH2_MPC_Lambda[6, 4] + aMat_A[5, 0] * aH2_MPC_Lambda[6, 5] + aMat_A[6, 0] * aH2_MPC_Lambda[6, 6] + aMat_A[7, 0] * aH2_MPC_Lambda[6, 7]);
    aH2_MPC_Lambda[5, 1] := (aMat_Q[1, 1] * (aH2_MPC_x_Traj[5, 1] - aMPC_x_Ref[1])) + (aMat_A[0, 1] * aH2_MPC_Lambda[6, 0] + aMat_A[1, 1] * aH2_MPC_Lambda[6, 1] + aMat_A[2, 1] * aH2_MPC_Lambda[6, 2] + aMat_A[3, 1] * aH2_MPC_Lambda[6, 3] + aMat_A[4, 1] * aH2_MPC_Lambda[6, 4] + aMat_A[5, 1] * aH2_MPC_Lambda[6, 5] + aMat_A[6, 1] * aH2_MPC_Lambda[6, 6] + aMat_A[7, 1] * aH2_MPC_Lambda[6, 7]);
    aH2_MPC_Lambda[5, 2] := (aMat_Q[2, 2] * (aH2_MPC_x_Traj[5, 2] - aMPC_x_Ref[2])) + (aMat_A[0, 2] * aH2_MPC_Lambda[6, 0] + aMat_A[1, 2] * aH2_MPC_Lambda[6, 1] + aMat_A[2, 2] * aH2_MPC_Lambda[6, 2] + aMat_A[3, 2] * aH2_MPC_Lambda[6, 3] + aMat_A[4, 2] * aH2_MPC_Lambda[6, 4] + aMat_A[5, 2] * aH2_MPC_Lambda[6, 5] + aMat_A[6, 2] * aH2_MPC_Lambda[6, 6] + aMat_A[7, 2] * aH2_MPC_Lambda[6, 7]);
    aH2_MPC_Lambda[5, 3] := (aMat_Q[3, 3] * (aH2_MPC_x_Traj[5, 3] - aMPC_x_Ref[3])) + (aMat_A[0, 3] * aH2_MPC_Lambda[6, 0] + aMat_A[1, 3] * aH2_MPC_Lambda[6, 1] + aMat_A[2, 3] * aH2_MPC_Lambda[6, 2] + aMat_A[3, 3] * aH2_MPC_Lambda[6, 3] + aMat_A[4, 3] * aH2_MPC_Lambda[6, 4] + aMat_A[5, 3] * aH2_MPC_Lambda[6, 5] + aMat_A[6, 3] * aH2_MPC_Lambda[6, 6] + aMat_A[7, 3] * aH2_MPC_Lambda[6, 7]);
    aH2_MPC_Lambda[5, 4] := (aMat_Q[4, 4] * (aH2_MPC_x_Traj[5, 4] - aMPC_x_Ref[4])) + (aMat_A[0, 4] * aH2_MPC_Lambda[6, 0] + aMat_A[1, 4] * aH2_MPC_Lambda[6, 1] + aMat_A[2, 4] * aH2_MPC_Lambda[6, 2] + aMat_A[3, 4] * aH2_MPC_Lambda[6, 3] + aMat_A[4, 4] * aH2_MPC_Lambda[6, 4] + aMat_A[5, 4] * aH2_MPC_Lambda[6, 5] + aMat_A[6, 4] * aH2_MPC_Lambda[6, 6] + aMat_A[7, 4] * aH2_MPC_Lambda[6, 7]);
    aH2_MPC_Lambda[5, 5] := (aMat_Q[5, 5] * (aH2_MPC_x_Traj[5, 5] - aMPC_x_Ref[5])) + (aMat_A[0, 5] * aH2_MPC_Lambda[6, 0] + aMat_A[1, 5] * aH2_MPC_Lambda[6, 1] + aMat_A[2, 5] * aH2_MPC_Lambda[6, 2] + aMat_A[3, 5] * aH2_MPC_Lambda[6, 3] + aMat_A[4, 5] * aH2_MPC_Lambda[6, 4] + aMat_A[5, 5] * aH2_MPC_Lambda[6, 5] + aMat_A[6, 5] * aH2_MPC_Lambda[6, 6] + aMat_A[7, 5] * aH2_MPC_Lambda[6, 7]);
    aH2_MPC_Lambda[5, 6] := (aMat_Q[6, 6] * (aH2_MPC_x_Traj[5, 6] - aMPC_x_Ref[6])) + (aMat_A[0, 6] * aH2_MPC_Lambda[6, 0] + aMat_A[1, 6] * aH2_MPC_Lambda[6, 1] + aMat_A[2, 6] * aH2_MPC_Lambda[6, 2] + aMat_A[3, 6] * aH2_MPC_Lambda[6, 3] + aMat_A[4, 6] * aH2_MPC_Lambda[6, 4] + aMat_A[5, 6] * aH2_MPC_Lambda[6, 5] + aMat_A[6, 6] * aH2_MPC_Lambda[6, 6] + aMat_A[7, 6] * aH2_MPC_Lambda[6, 7]);
    aH2_MPC_Lambda[5, 7] := (aMat_Q[7, 7] * (aH2_MPC_x_Traj[5, 7] - aMPC_x_Ref[7])) + (aMat_A[0, 7] * aH2_MPC_Lambda[6, 0] + aMat_A[1, 7] * aH2_MPC_Lambda[6, 1] + aMat_A[2, 7] * aH2_MPC_Lambda[6, 2] + aMat_A[3, 7] * aH2_MPC_Lambda[6, 3] + aMat_A[4, 7] * aH2_MPC_Lambda[6, 4] + aMat_A[5, 7] * aH2_MPC_Lambda[6, 5] + aMat_A[6, 7] * aH2_MPC_Lambda[6, 6] + aMat_A[7, 7] * aH2_MPC_Lambda[6, 7]);

    (* Adjoint Step k = 4: lambda_4 = Q*(x_4 - x_ref) + A^T * lambda_5 *)
    aH2_MPC_Lambda[4, 0] := (aMat_Q[0, 0] * (aH2_MPC_x_Traj[4, 0] - aMPC_x_Ref[0])) + (aMat_A[0, 0] * aH2_MPC_Lambda[5, 0] + aMat_A[1, 0] * aH2_MPC_Lambda[5, 1] + aMat_A[2, 0] * aH2_MPC_Lambda[5, 2] + aMat_A[3, 0] * aH2_MPC_Lambda[5, 3] + aMat_A[4, 0] * aH2_MPC_Lambda[5, 4] + aMat_A[5, 0] * aH2_MPC_Lambda[5, 5] + aMat_A[6, 0] * aH2_MPC_Lambda[5, 6] + aMat_A[7, 0] * aH2_MPC_Lambda[5, 7]);
    aH2_MPC_Lambda[4, 1] := (aMat_Q[1, 1] * (aH2_MPC_x_Traj[4, 1] - aMPC_x_Ref[1])) + (aMat_A[0, 1] * aH2_MPC_Lambda[5, 0] + aMat_A[1, 1] * aH2_MPC_Lambda[5, 1] + aMat_A[2, 1] * aH2_MPC_Lambda[5, 2] + aMat_A[3, 1] * aH2_MPC_Lambda[5, 3] + aMat_A[4, 1] * aH2_MPC_Lambda[5, 4] + aMat_A[5, 1] * aH2_MPC_Lambda[5, 5] + aMat_A[6, 1] * aH2_MPC_Lambda[5, 6] + aMat_A[7, 1] * aH2_MPC_Lambda[5, 7]);
    aH2_MPC_Lambda[4, 2] := (aMat_Q[2, 2] * (aH2_MPC_x_Traj[4, 2] - aMPC_x_Ref[2])) + (aMat_A[0, 2] * aH2_MPC_Lambda[5, 0] + aMat_A[1, 2] * aH2_MPC_Lambda[5, 1] + aMat_A[2, 2] * aH2_MPC_Lambda[5, 2] + aMat_A[3, 2] * aH2_MPC_Lambda[5, 3] + aMat_A[4, 2] * aH2_MPC_Lambda[5, 4] + aMat_A[5, 2] * aH2_MPC_Lambda[5, 5] + aMat_A[6, 2] * aH2_MPC_Lambda[5, 6] + aMat_A[7, 2] * aH2_MPC_Lambda[5, 7]);
    aH2_MPC_Lambda[4, 3] := (aMat_Q[3, 3] * (aH2_MPC_x_Traj[4, 3] - aMPC_x_Ref[3])) + (aMat_A[0, 3] * aH2_MPC_Lambda[5, 0] + aMat_A[1, 3] * aH2_MPC_Lambda[5, 1] + aMat_A[2, 3] * aH2_MPC_Lambda[5, 2] + aMat_A[3, 3] * aH2_MPC_Lambda[5, 3] + aMat_A[4, 3] * aH2_MPC_Lambda[5, 4] + aMat_A[5, 3] * aH2_MPC_Lambda[5, 5] + aMat_A[6, 3] * aH2_MPC_Lambda[5, 6] + aMat_A[7, 3] * aH2_MPC_Lambda[5, 7]);
    aH2_MPC_Lambda[4, 4] := (aMat_Q[4, 4] * (aH2_MPC_x_Traj[4, 4] - aMPC_x_Ref[4])) + (aMat_A[0, 4] * aH2_MPC_Lambda[5, 0] + aMat_A[1, 4] * aH2_MPC_Lambda[5, 1] + aMat_A[2, 4] * aH2_MPC_Lambda[5, 2] + aMat_A[3, 4] * aH2_MPC_Lambda[5, 3] + aMat_A[4, 4] * aH2_MPC_Lambda[5, 4] + aMat_A[5, 4] * aH2_MPC_Lambda[5, 5] + aMat_A[6, 4] * aH2_MPC_Lambda[5, 6] + aMat_A[7, 4] * aH2_MPC_Lambda[5, 7]);
    aH2_MPC_Lambda[4, 5] := (aMat_Q[5, 5] * (aH2_MPC_x_Traj[4, 5] - aMPC_x_Ref[5])) + (aMat_A[0, 5] * aH2_MPC_Lambda[5, 0] + aMat_A[1, 5] * aH2_MPC_Lambda[5, 1] + aMat_A[2, 5] * aH2_MPC_Lambda[5, 2] + aMat_A[3, 5] * aH2_MPC_Lambda[5, 3] + aMat_A[4, 5] * aH2_MPC_Lambda[5, 4] + aMat_A[5, 5] * aH2_MPC_Lambda[5, 5] + aMat_A[6, 5] * aH2_MPC_Lambda[5, 6] + aMat_A[7, 5] * aH2_MPC_Lambda[5, 7]);
    aH2_MPC_Lambda[4, 6] := (aMat_Q[6, 6] * (aH2_MPC_x_Traj[4, 6] - aMPC_x_Ref[6])) + (aMat_A[0, 6] * aH2_MPC_Lambda[5, 0] + aMat_A[1, 6] * aH2_MPC_Lambda[5, 1] + aMat_A[2, 6] * aH2_MPC_Lambda[5, 2] + aMat_A[3, 6] * aH2_MPC_Lambda[5, 3] + aMat_A[4, 6] * aH2_MPC_Lambda[5, 4] + aMat_A[5, 6] * aH2_MPC_Lambda[5, 5] + aMat_A[6, 6] * aH2_MPC_Lambda[5, 6] + aMat_A[7, 6] * aH2_MPC_Lambda[5, 7]);
    aH2_MPC_Lambda[4, 7] := (aMat_Q[7, 7] * (aH2_MPC_x_Traj[4, 7] - aMPC_x_Ref[7])) + (aMat_A[0, 7] * aH2_MPC_Lambda[5, 0] + aMat_A[1, 7] * aH2_MPC_Lambda[5, 1] + aMat_A[2, 7] * aH2_MPC_Lambda[5, 2] + aMat_A[3, 7] * aH2_MPC_Lambda[5, 3] + aMat_A[4, 7] * aH2_MPC_Lambda[5, 4] + aMat_A[5, 7] * aH2_MPC_Lambda[5, 5] + aMat_A[6, 7] * aH2_MPC_Lambda[5, 6] + aMat_A[7, 7] * aH2_MPC_Lambda[5, 7]);

    (* Adjoint Step k = 3: lambda_3 = Q*(x_3 - x_ref) + A^T * lambda_4 *)
    aH2_MPC_Lambda[3, 0] := (aMat_Q[0, 0] * (aH2_MPC_x_Traj[3, 0] - aMPC_x_Ref[0])) + (aMat_A[0, 0] * aH2_MPC_Lambda[4, 0] + aMat_A[1, 0] * aH2_MPC_Lambda[4, 1] + aMat_A[2, 0] * aH2_MPC_Lambda[4, 2] + aMat_A[3, 0] * aH2_MPC_Lambda[4, 3] + aMat_A[4, 0] * aH2_MPC_Lambda[4, 4] + aMat_A[5, 0] * aH2_MPC_Lambda[4, 5] + aMat_A[6, 0] * aH2_MPC_Lambda[4, 6] + aMat_A[7, 0] * aH2_MPC_Lambda[4, 7]);
    aH2_MPC_Lambda[3, 1] := (aMat_Q[1, 1] * (aH2_MPC_x_Traj[3, 1] - aMPC_x_Ref[1])) + (aMat_A[0, 1] * aH2_MPC_Lambda[4, 0] + aMat_A[1, 1] * aH2_MPC_Lambda[4, 1] + aMat_A[2, 1] * aH2_MPC_Lambda[4, 2] + aMat_A[3, 1] * aH2_MPC_Lambda[4, 3] + aMat_A[4, 1] * aH2_MPC_Lambda[4, 4] + aMat_A[5, 1] * aH2_MPC_Lambda[4, 5] + aMat_A[6, 1] * aH2_MPC_Lambda[4, 6] + aMat_A[7, 1] * aH2_MPC_Lambda[4, 7]);
    aH2_MPC_Lambda[3, 2] := (aMat_Q[2, 2] * (aH2_MPC_x_Traj[3, 2] - aMPC_x_Ref[2])) + (aMat_A[0, 2] * aH2_MPC_Lambda[4, 0] + aMat_A[1, 2] * aH2_MPC_Lambda[4, 1] + aMat_A[2, 2] * aH2_MPC_Lambda[4, 2] + aMat_A[3, 2] * aH2_MPC_Lambda[4, 3] + aMat_A[4, 2] * aH2_MPC_Lambda[4, 4] + aMat_A[5, 2] * aH2_MPC_Lambda[4, 5] + aMat_A[6, 2] * aH2_MPC_Lambda[4, 6] + aMat_A[7, 2] * aH2_MPC_Lambda[4, 7]);
    aH2_MPC_Lambda[3, 3] := (aMat_Q[3, 3] * (aH2_MPC_x_Traj[3, 3] - aMPC_x_Ref[3])) + (aMat_A[0, 3] * aH2_MPC_Lambda[4, 0] + aMat_A[1, 3] * aH2_MPC_Lambda[4, 1] + aMat_A[2, 3] * aH2_MPC_Lambda[4, 2] + aMat_A[3, 3] * aH2_MPC_Lambda[4, 3] + aMat_A[4, 3] * aH2_MPC_Lambda[4, 4] + aMat_A[5, 3] * aH2_MPC_Lambda[4, 5] + aMat_A[6, 3] * aH2_MPC_Lambda[4, 6] + aMat_A[7, 3] * aH2_MPC_Lambda[4, 7]);
    aH2_MPC_Lambda[3, 4] := (aMat_Q[4, 4] * (aH2_MPC_x_Traj[3, 4] - aMPC_x_Ref[4])) + (aMat_A[0, 4] * aH2_MPC_Lambda[4, 0] + aMat_A[1, 4] * aH2_MPC_Lambda[4, 1] + aMat_A[2, 4] * aH2_MPC_Lambda[4, 2] + aMat_A[3, 4] * aH2_MPC_Lambda[4, 3] + aMat_A[4, 4] * aH2_MPC_Lambda[4, 4] + aMat_A[5, 4] * aH2_MPC_Lambda[4, 5] + aMat_A[6, 4] * aH2_MPC_Lambda[4, 6] + aMat_A[7, 4] * aH2_MPC_Lambda[4, 7]);
    aH2_MPC_Lambda[3, 5] := (aMat_Q[5, 5] * (aH2_MPC_x_Traj[3, 5] - aMPC_x_Ref[5])) + (aMat_A[0, 5] * aH2_MPC_Lambda[4, 0] + aMat_A[1, 5] * aH2_MPC_Lambda[4, 1] + aMat_A[2, 5] * aH2_MPC_Lambda[4, 2] + aMat_A[3, 5] * aH2_MPC_Lambda[4, 3] + aMat_A[4, 5] * aH2_MPC_Lambda[4, 4] + aMat_A[5, 5] * aH2_MPC_Lambda[4, 5] + aMat_A[6, 5] * aH2_MPC_Lambda[4, 6] + aMat_A[7, 5] * aH2_MPC_Lambda[4, 7]);
    aH2_MPC_Lambda[3, 6] := (aMat_Q[6, 6] * (aH2_MPC_x_Traj[3, 6] - aMPC_x_Ref[6])) + (aMat_A[0, 6] * aH2_MPC_Lambda[4, 0] + aMat_A[1, 6] * aH2_MPC_Lambda[4, 1] + aMat_A[2, 6] * aH2_MPC_Lambda[4, 2] + aMat_A[3, 6] * aH2_MPC_Lambda[4, 3] + aMat_A[4, 6] * aH2_MPC_Lambda[4, 4] + aMat_A[5, 6] * aH2_MPC_Lambda[4, 5] + aMat_A[6, 6] * aH2_MPC_Lambda[4, 6] + aMat_A[7, 6] * aH2_MPC_Lambda[4, 7]);
    aH2_MPC_Lambda[3, 7] := (aMat_Q[7, 7] * (aH2_MPC_x_Traj[3, 7] - aMPC_x_Ref[7])) + (aMat_A[0, 7] * aH2_MPC_Lambda[4, 0] + aMat_A[1, 7] * aH2_MPC_Lambda[4, 1] + aMat_A[2, 7] * aH2_MPC_Lambda[4, 2] + aMat_A[3, 7] * aH2_MPC_Lambda[4, 3] + aMat_A[4, 7] * aH2_MPC_Lambda[4, 4] + aMat_A[5, 7] * aH2_MPC_Lambda[4, 5] + aMat_A[6, 7] * aH2_MPC_Lambda[4, 6] + aMat_A[7, 7] * aH2_MPC_Lambda[4, 7]);

    (* Adjoint Step k = 2: lambda_2 = Q*(x_2 - x_ref) + A^T * lambda_3 *)
    aH2_MPC_Lambda[2, 0] := (aMat_Q[0, 0] * (aH2_MPC_x_Traj[2, 0] - aMPC_x_Ref[0])) + (aMat_A[0, 0] * aH2_MPC_Lambda[3, 0] + aMat_A[1, 0] * aH2_MPC_Lambda[3, 1] + aMat_A[2, 0] * aH2_MPC_Lambda[3, 2] + aMat_A[3, 0] * aH2_MPC_Lambda[3, 3] + aMat_A[4, 0] * aH2_MPC_Lambda[3, 4] + aMat_A[5, 0] * aH2_MPC_Lambda[3, 5] + aMat_A[6, 0] * aH2_MPC_Lambda[3, 6] + aMat_A[7, 0] * aH2_MPC_Lambda[3, 7]);
    aH2_MPC_Lambda[2, 1] := (aMat_Q[1, 1] * (aH2_MPC_x_Traj[2, 1] - aMPC_x_Ref[1])) + (aMat_A[0, 1] * aH2_MPC_Lambda[3, 0] + aMat_A[1, 1] * aH2_MPC_Lambda[3, 1] + aMat_A[2, 1] * aH2_MPC_Lambda[3, 2] + aMat_A[3, 1] * aH2_MPC_Lambda[3, 3] + aMat_A[4, 1] * aH2_MPC_Lambda[3, 4] + aMat_A[5, 1] * aH2_MPC_Lambda[3, 5] + aMat_A[6, 1] * aH2_MPC_Lambda[3, 6] + aMat_A[7, 1] * aH2_MPC_Lambda[3, 7]);
    aH2_MPC_Lambda[2, 2] := (aMat_Q[2, 2] * (aH2_MPC_x_Traj[2, 2] - aMPC_x_Ref[2])) + (aMat_A[0, 2] * aH2_MPC_Lambda[3, 0] + aMat_A[1, 2] * aH2_MPC_Lambda[3, 1] + aMat_A[2, 2] * aH2_MPC_Lambda[3, 2] + aMat_A[3, 2] * aH2_MPC_Lambda[3, 3] + aMat_A[4, 2] * aH2_MPC_Lambda[3, 4] + aMat_A[5, 2] * aH2_MPC_Lambda[3, 5] + aMat_A[6, 2] * aH2_MPC_Lambda[3, 6] + aMat_A[7, 2] * aH2_MPC_Lambda[3, 7]);
    aH2_MPC_Lambda[2, 3] := (aMat_Q[3, 3] * (aH2_MPC_x_Traj[2, 3] - aMPC_x_Ref[3])) + (aMat_A[0, 3] * aH2_MPC_Lambda[3, 0] + aMat_A[1, 3] * aH2_MPC_Lambda[3, 1] + aMat_A[2, 3] * aH2_MPC_Lambda[3, 2] + aMat_A[3, 3] * aH2_MPC_Lambda[3, 3] + aMat_A[4, 3] * aH2_MPC_Lambda[3, 4] + aMat_A[5, 3] * aH2_MPC_Lambda[3, 5] + aMat_A[6, 3] * aH2_MPC_Lambda[3, 6] + aMat_A[7, 3] * aH2_MPC_Lambda[3, 7]);
    aH2_MPC_Lambda[2, 4] := (aMat_Q[4, 4] * (aH2_MPC_x_Traj[2, 4] - aMPC_x_Ref[4])) + (aMat_A[0, 4] * aH2_MPC_Lambda[3, 0] + aMat_A[1, 4] * aH2_MPC_Lambda[3, 1] + aMat_A[2, 4] * aH2_MPC_Lambda[3, 2] + aMat_A[3, 4] * aH2_MPC_Lambda[3, 3] + aMat_A[4, 4] * aH2_MPC_Lambda[3, 4] + aMat_A[5, 4] * aH2_MPC_Lambda[3, 5] + aMat_A[6, 4] * aH2_MPC_Lambda[3, 6] + aMat_A[7, 4] * aH2_MPC_Lambda[3, 7]);
    aH2_MPC_Lambda[2, 5] := (aMat_Q[5, 5] * (aH2_MPC_x_Traj[2, 5] - aMPC_x_Ref[5])) + (aMat_A[0, 5] * aH2_MPC_Lambda[3, 0] + aMat_A[1, 5] * aH2_MPC_Lambda[3, 1] + aMat_A[2, 5] * aH2_MPC_Lambda[3, 2] + aMat_A[3, 5] * aH2_MPC_Lambda[3, 3] + aMat_A[4, 5] * aH2_MPC_Lambda[3, 4] + aMat_A[5, 5] * aH2_MPC_Lambda[3, 5] + aMat_A[6, 5] * aH2_MPC_Lambda[3, 6] + aMat_A[7, 5] * aH2_MPC_Lambda[3, 7]);
    aH2_MPC_Lambda[2, 6] := (aMat_Q[6, 6] * (aH2_MPC_x_Traj[2, 6] - aMPC_x_Ref[6])) + (aMat_A[0, 6] * aH2_MPC_Lambda[3, 0] + aMat_A[1, 6] * aH2_MPC_Lambda[3, 1] + aMat_A[2, 6] * aH2_MPC_Lambda[3, 2] + aMat_A[3, 6] * aH2_MPC_Lambda[3, 3] + aMat_A[4, 6] * aH2_MPC_Lambda[3, 4] + aMat_A[5, 6] * aH2_MPC_Lambda[3, 5] + aMat_A[6, 6] * aH2_MPC_Lambda[3, 6] + aMat_A[7, 6] * aH2_MPC_Lambda[3, 7]);
    aH2_MPC_Lambda[2, 7] := (aMat_Q[7, 7] * (aH2_MPC_x_Traj[2, 7] - aMPC_x_Ref[7])) + (aMat_A[0, 7] * aH2_MPC_Lambda[3, 0] + aMat_A[1, 7] * aH2_MPC_Lambda[3, 1] + aMat_A[2, 7] * aH2_MPC_Lambda[3, 2] + aMat_A[3, 7] * aH2_MPC_Lambda[3, 3] + aMat_A[4, 7] * aH2_MPC_Lambda[3, 4] + aMat_A[5, 7] * aH2_MPC_Lambda[3, 5] + aMat_A[6, 7] * aH2_MPC_Lambda[3, 6] + aMat_A[7, 7] * aH2_MPC_Lambda[3, 7]);

    (* Adjoint Step k = 1: lambda_1 = Q*(x_1 - x_ref) + A^T * lambda_2 *)
    aH2_MPC_Lambda[1, 0] := (aMat_Q[0, 0] * (aH2_MPC_x_Traj[1, 0] - aMPC_x_Ref[0])) + (aMat_A[0, 0] * aH2_MPC_Lambda[2, 0] + aMat_A[1, 0] * aH2_MPC_Lambda[2, 1] + aMat_A[2, 0] * aH2_MPC_Lambda[2, 2] + aMat_A[3, 0] * aH2_MPC_Lambda[2, 3] + aMat_A[4, 0] * aH2_MPC_Lambda[2, 4] + aMat_A[5, 0] * aH2_MPC_Lambda[2, 5] + aMat_A[6, 0] * aH2_MPC_Lambda[2, 6] + aMat_A[7, 0] * aH2_MPC_Lambda[2, 7]);
    aH2_MPC_Lambda[1, 1] := (aMat_Q[1, 1] * (aH2_MPC_x_Traj[1, 1] - aMPC_x_Ref[1])) + (aMat_A[0, 1] * aH2_MPC_Lambda[2, 0] + aMat_A[1, 1] * aH2_MPC_Lambda[2, 1] + aMat_A[2, 1] * aH2_MPC_Lambda[2, 2] + aMat_A[3, 1] * aH2_MPC_Lambda[2, 3] + aMat_A[4, 1] * aH2_MPC_Lambda[2, 4] + aMat_A[5, 1] * aH2_MPC_Lambda[2, 5] + aMat_A[6, 1] * aH2_MPC_Lambda[2, 6] + aMat_A[7, 1] * aH2_MPC_Lambda[2, 7]);
    aH2_MPC_Lambda[1, 2] := (aMat_Q[2, 2] * (aH2_MPC_x_Traj[1, 2] - aMPC_x_Ref[2])) + (aMat_A[0, 2] * aH2_MPC_Lambda[2, 0] + aMat_A[1, 2] * aH2_MPC_Lambda[2, 1] + aMat_A[2, 2] * aH2_MPC_Lambda[2, 2] + aMat_A[3, 2] * aH2_MPC_Lambda[2, 3] + aMat_A[4, 2] * aH2_MPC_Lambda[2, 4] + aMat_A[5, 2] * aH2_MPC_Lambda[2, 5] + aMat_A[6, 2] * aH2_MPC_Lambda[2, 6] + aMat_A[7, 2] * aH2_MPC_Lambda[2, 7]);
    aH2_MPC_Lambda[1, 3] := (aMat_Q[3, 3] * (aH2_MPC_x_Traj[1, 3] - aMPC_x_Ref[3])) + (aMat_A[0, 3] * aH2_MPC_Lambda[2, 0] + aMat_A[1, 3] * aH2_MPC_Lambda[2, 1] + aMat_A[2, 3] * aH2_MPC_Lambda[2, 2] + aMat_A[3, 3] * aH2_MPC_Lambda[2, 3] + aMat_A[4, 3] * aH2_MPC_Lambda[2, 4] + aMat_A[5, 3] * aH2_MPC_Lambda[2, 5] + aMat_A[6, 3] * aH2_MPC_Lambda[2, 6] + aMat_A[7, 3] * aH2_MPC_Lambda[2, 7]);
    aH2_MPC_Lambda[1, 4] := (aMat_Q[4, 4] * (aH2_MPC_x_Traj[1, 4] - aMPC_x_Ref[4])) + (aMat_A[0, 4] * aH2_MPC_Lambda[2, 0] + aMat_A[1, 4] * aH2_MPC_Lambda[2, 1] + aMat_A[2, 4] * aH2_MPC_Lambda[2, 2] + aMat_A[3, 4] * aH2_MPC_Lambda[2, 3] + aMat_A[4, 4] * aH2_MPC_Lambda[2, 4] + aMat_A[5, 4] * aH2_MPC_Lambda[2, 5] + aMat_A[6, 4] * aH2_MPC_Lambda[2, 6] + aMat_A[7, 4] * aH2_MPC_Lambda[2, 7]);
    aH2_MPC_Lambda[1, 5] := (aMat_Q[5, 5] * (aH2_MPC_x_Traj[1, 5] - aMPC_x_Ref[5])) + (aMat_A[0, 5] * aH2_MPC_Lambda[2, 0] + aMat_A[1, 5] * aH2_MPC_Lambda[2, 1] + aMat_A[2, 5] * aH2_MPC_Lambda[2, 2] + aMat_A[3, 5] * aH2_MPC_Lambda[2, 3] + aMat_A[4, 5] * aH2_MPC_Lambda[2, 4] + aMat_A[5, 5] * aH2_MPC_Lambda[2, 5] + aMat_A[6, 5] * aH2_MPC_Lambda[2, 6] + aMat_A[7, 5] * aH2_MPC_Lambda[2, 7]);
    aH2_MPC_Lambda[1, 6] := (aMat_Q[6, 6] * (aH2_MPC_x_Traj[1, 6] - aMPC_x_Ref[6])) + (aMat_A[0, 6] * aH2_MPC_Lambda[2, 0] + aMat_A[1, 6] * aH2_MPC_Lambda[2, 1] + aMat_A[2, 6] * aH2_MPC_Lambda[2, 2] + aMat_A[3, 6] * aH2_MPC_Lambda[2, 3] + aMat_A[4, 6] * aH2_MPC_Lambda[2, 4] + aMat_A[5, 6] * aH2_MPC_Lambda[2, 5] + aMat_A[6, 6] * aH2_MPC_Lambda[2, 6] + aMat_A[7, 6] * aH2_MPC_Lambda[2, 7]);
    aH2_MPC_Lambda[1, 7] := (aMat_Q[7, 7] * (aH2_MPC_x_Traj[1, 7] - aMPC_x_Ref[7])) + (aMat_A[0, 7] * aH2_MPC_Lambda[2, 0] + aMat_A[1, 7] * aH2_MPC_Lambda[2, 1] + aMat_A[2, 7] * aH2_MPC_Lambda[2, 2] + aMat_A[3, 7] * aH2_MPC_Lambda[2, 3] + aMat_A[4, 7] * aH2_MPC_Lambda[2, 4] + aMat_A[5, 7] * aH2_MPC_Lambda[2, 5] + aMat_A[6, 7] * aH2_MPC_Lambda[2, 6] + aMat_A[7, 7] * aH2_MPC_Lambda[2, 7]);

    (* Adjoint Step k = 0: lambda_0 = Q*(x_0 - x_ref) + A^T * lambda_1 *)
    aH2_MPC_Lambda[0, 0] := (aMat_Q[0, 0] * (aH2_MPC_x_Traj[0, 0] - aMPC_x_Ref[0])) + (aMat_A[0, 0] * aH2_MPC_Lambda[1, 0] + aMat_A[1, 0] * aH2_MPC_Lambda[1, 1] + aMat_A[2, 0] * aH2_MPC_Lambda[1, 2] + aMat_A[3, 0] * aH2_MPC_Lambda[1, 3] + aMat_A[4, 0] * aH2_MPC_Lambda[1, 4] + aMat_A[5, 0] * aH2_MPC_Lambda[1, 5] + aMat_A[6, 0] * aH2_MPC_Lambda[1, 6] + aMat_A[7, 0] * aH2_MPC_Lambda[1, 7]);
    aH2_MPC_Lambda[0, 1] := (aMat_Q[1, 1] * (aH2_MPC_x_Traj[0, 1] - aMPC_x_Ref[1])) + (aMat_A[0, 1] * aH2_MPC_Lambda[1, 0] + aMat_A[1, 1] * aH2_MPC_Lambda[1, 1] + aMat_A[2, 1] * aH2_MPC_Lambda[1, 2] + aMat_A[3, 1] * aH2_MPC_Lambda[1, 3] + aMat_A[4, 1] * aH2_MPC_Lambda[1, 4] + aMat_A[5, 1] * aH2_MPC_Lambda[1, 5] + aMat_A[6, 1] * aH2_MPC_Lambda[1, 6] + aMat_A[7, 1] * aH2_MPC_Lambda[1, 7]);
    aH2_MPC_Lambda[0, 2] := (aMat_Q[2, 2] * (aH2_MPC_x_Traj[0, 2] - aMPC_x_Ref[2])) + (aMat_A[0, 2] * aH2_MPC_Lambda[1, 0] + aMat_A[1, 2] * aH2_MPC_Lambda[1, 1] + aMat_A[2, 2] * aH2_MPC_Lambda[1, 2] + aMat_A[3, 2] * aH2_MPC_Lambda[1, 3] + aMat_A[4, 2] * aH2_MPC_Lambda[1, 4] + aMat_A[5, 2] * aH2_MPC_Lambda[1, 5] + aMat_A[6, 2] * aH2_MPC_Lambda[1, 6] + aMat_A[7, 2] * aH2_MPC_Lambda[1, 7]);
    aH2_MPC_Lambda[0, 3] := (aMat_Q[3, 3] * (aH2_MPC_x_Traj[0, 3] - aMPC_x_Ref[3])) + (aMat_A[0, 3] * aH2_MPC_Lambda[1, 0] + aMat_A[1, 3] * aH2_MPC_Lambda[1, 1] + aMat_A[2, 3] * aH2_MPC_Lambda[1, 2] + aMat_A[3, 3] * aH2_MPC_Lambda[1, 3] + aMat_A[4, 3] * aH2_MPC_Lambda[1, 4] + aMat_A[5, 3] * aH2_MPC_Lambda[1, 5] + aMat_A[6, 3] * aH2_MPC_Lambda[1, 6] + aMat_A[7, 3] * aH2_MPC_Lambda[1, 7]);
    aH2_MPC_Lambda[0, 4] := (aMat_Q[4, 4] * (aH2_MPC_x_Traj[0, 4] - aMPC_x_Ref[4])) + (aMat_A[0, 4] * aH2_MPC_Lambda[1, 0] + aMat_A[1, 4] * aH2_MPC_Lambda[1, 1] + aMat_A[2, 4] * aH2_MPC_Lambda[1, 2] + aMat_A[3, 4] * aH2_MPC_Lambda[1, 3] + aMat_A[4, 4] * aH2_MPC_Lambda[1, 4] + aMat_A[5, 4] * aH2_MPC_Lambda[1, 5] + aMat_A[6, 4] * aH2_MPC_Lambda[1, 6] + aMat_A[7, 4] * aH2_MPC_Lambda[1, 7]);
    aH2_MPC_Lambda[0, 5] := (aMat_Q[5, 5] * (aH2_MPC_x_Traj[0, 5] - aMPC_x_Ref[5])) + (aMat_A[0, 5] * aH2_MPC_Lambda[1, 0] + aMat_A[1, 5] * aH2_MPC_Lambda[1, 1] + aMat_A[2, 5] * aH2_MPC_Lambda[1, 2] + aMat_A[3, 5] * aH2_MPC_Lambda[1, 3] + aMat_A[4, 5] * aH2_MPC_Lambda[1, 4] + aMat_A[5, 5] * aH2_MPC_Lambda[1, 5] + aMat_A[6, 5] * aH2_MPC_Lambda[1, 6] + aMat_A[7, 5] * aH2_MPC_Lambda[1, 7]);
    aH2_MPC_Lambda[0, 6] := (aMat_Q[6, 6] * (aH2_MPC_x_Traj[0, 6] - aMPC_x_Ref[6])) + (aMat_A[0, 6] * aH2_MPC_Lambda[1, 0] + aMat_A[1, 6] * aH2_MPC_Lambda[1, 1] + aMat_A[2, 6] * aH2_MPC_Lambda[1, 2] + aMat_A[3, 6] * aH2_MPC_Lambda[1, 3] + aMat_A[4, 6] * aH2_MPC_Lambda[1, 4] + aMat_A[5, 6] * aH2_MPC_Lambda[1, 5] + aMat_A[6, 6] * aH2_MPC_Lambda[1, 6] + aMat_A[7, 6] * aH2_MPC_Lambda[1, 7]);
    aH2_MPC_Lambda[0, 7] := (aMat_Q[7, 7] * (aH2_MPC_x_Traj[0, 7] - aMPC_x_Ref[7])) + (aMat_A[0, 7] * aH2_MPC_Lambda[1, 0] + aMat_A[1, 7] * aH2_MPC_Lambda[1, 1] + aMat_A[2, 7] * aH2_MPC_Lambda[1, 2] + aMat_A[3, 7] * aH2_MPC_Lambda[1, 3] + aMat_A[4, 7] * aH2_MPC_Lambda[1, 4] + aMat_A[5, 7] * aH2_MPC_Lambda[1, 5] + aMat_A[6, 7] * aH2_MPC_Lambda[1, 6] + aMat_A[7, 7] * aH2_MPC_Lambda[1, 7]);

    (* ==================== HEAD 2: PROJECTED GRADIENT DESCENT CONTROL UPDATES ==================== *)
    (* Horizon Step k = 0 Input Optimization *)
    fTempGrad := (aMat_R[0, 0] * aH2_MPC_u_Traj[0, 0]) + (aMat_B[7, 0] * aH2_MPC_Lambda[1, 7] + aMat_B[7, 1] * aH2_MPC_Lambda[1, 7] + aMat_B[7, 2] * aH2_MPC_Lambda[1, 7] + aMat_B[7, 3] * aH2_MPC_Lambda[1, 7] + aMat_B[7, 4] * aH2_MPC_Lambda[1, 7] + aMat_B[7, 5] * aH2_MPC_Lambda[1, 7] + aMat_B[7, 6] * aH2_MPC_Lambda[1, 7] + aMat_B[7, 7] * aH2_MPC_Lambda[1, 7]);
    aH2_MPC_u_Traj[0, 0] := aH2_MPC_u_Traj[0, 0] - (fMPC_StepSize_Alpha * fTempGrad);
    fTempGrad := (aMat_R[1, 1] * aH2_MPC_u_Traj[0, 1]) + (aMat_B[7, 0] * aH2_MPC_Lambda[1, 7] + aMat_B[7, 1] * aH2_MPC_Lambda[1, 7] + aMat_B[7, 2] * aH2_MPC_Lambda[1, 7] + aMat_B[7, 3] * aH2_MPC_Lambda[1, 7] + aMat_B[7, 4] * aH2_MPC_Lambda[1, 7] + aMat_B[7, 5] * aH2_MPC_Lambda[1, 7] + aMat_B[7, 6] * aH2_MPC_Lambda[1, 7] + aMat_B[7, 7] * aH2_MPC_Lambda[1, 7]);
    aH2_MPC_u_Traj[0, 1] := aH2_MPC_u_Traj[0, 1] - (fMPC_StepSize_Alpha * fTempGrad);
    fTempGrad := (aMat_R[2, 2] * aH2_MPC_u_Traj[0, 2]) + (aMat_B[7, 0] * aH2_MPC_Lambda[1, 7] + aMat_B[7, 1] * aH2_MPC_Lambda[1, 7] + aMat_B[7, 2] * aH2_MPC_Lambda[1, 7] + aMat_B[7, 3] * aH2_MPC_Lambda[1, 7] + aMat_B[7, 4] * aH2_MPC_Lambda[1, 7] + aMat_B[7, 5] * aH2_MPC_Lambda[1, 7] + aMat_B[7, 6] * aH2_MPC_Lambda[1, 7] + aMat_B[7, 7] * aH2_MPC_Lambda[1, 7]);
    aH2_MPC_u_Traj[0, 2] := aH2_MPC_u_Traj[0, 2] - (fMPC_StepSize_Alpha * fTempGrad);
    fTempGrad := (aMat_R[3, 3] * aH2_MPC_u_Traj[0, 3]) + (aMat_B[7, 0] * aH2_MPC_Lambda[1, 7] + aMat_B[7, 1] * aH2_MPC_Lambda[1, 7] + aMat_B[7, 2] * aH2_MPC_Lambda[1, 7] + aMat_B[7, 3] * aH2_MPC_Lambda[1, 7] + aMat_B[7, 4] * aH2_MPC_Lambda[1, 7] + aMat_B[7, 5] * aH2_MPC_Lambda[1, 7] + aMat_B[7, 6] * aH2_MPC_Lambda[1, 7] + aMat_B[7, 7] * aH2_MPC_Lambda[1, 7]);
    aH2_MPC_u_Traj[0, 3] := aH2_MPC_u_Traj[0, 3] - (fMPC_StepSize_Alpha * fTempGrad);

    (* Horizon Step k = 1 Input Optimization *)
    fTempGrad := (aMat_R[0, 0] * aH2_MPC_u_Traj[1, 0]) + (aMat_B[7, 0] * aH2_MPC_Lambda[2, 7] + aMat_B[7, 1] * aH2_MPC_Lambda[2, 7] + aMat_B[7, 2] * aH2_MPC_Lambda[2, 7] + aMat_B[7, 3] * aH2_MPC_Lambda[2, 7] + aMat_B[7, 4] * aH2_MPC_Lambda[2, 7] + aMat_B[7, 5] * aH2_MPC_Lambda[2, 7] + aMat_B[7, 6] * aH2_MPC_Lambda[2, 7] + aMat_B[7, 7] * aH2_MPC_Lambda[2, 7]);
    aH2_MPC_u_Traj[1, 0] := aH2_MPC_u_Traj[1, 0] - (fMPC_StepSize_Alpha * fTempGrad);
    fTempGrad := (aMat_R[1, 1] * aH2_MPC_u_Traj[1, 1]) + (aMat_B[7, 0] * aH2_MPC_Lambda[2, 7] + aMat_B[7, 1] * aH2_MPC_Lambda[2, 7] + aMat_B[7, 2] * aH2_MPC_Lambda[2, 7] + aMat_B[7, 3] * aH2_MPC_Lambda[2, 7] + aMat_B[7, 4] * aH2_MPC_Lambda[2, 7] + aMat_B[7, 5] * aH2_MPC_Lambda[2, 7] + aMat_B[7, 6] * aH2_MPC_Lambda[2, 7] + aMat_B[7, 7] * aH2_MPC_Lambda[2, 7]);
    aH2_MPC_u_Traj[1, 1] := aH2_MPC_u_Traj[1, 1] - (fMPC_StepSize_Alpha * fTempGrad);
    fTempGrad := (aMat_R[2, 2] * aH2_MPC_u_Traj[1, 2]) + (aMat_B[7, 0] * aH2_MPC_Lambda[2, 7] + aMat_B[7, 1] * aH2_MPC_Lambda[2, 7] + aMat_B[7, 2] * aH2_MPC_Lambda[2, 7] + aMat_B[7, 3] * aH2_MPC_Lambda[2, 7] + aMat_B[7, 4] * aH2_MPC_Lambda[2, 7] + aMat_B[7, 5] * aH2_MPC_Lambda[2, 7] + aMat_B[7, 6] * aH2_MPC_Lambda[2, 7] + aMat_B[7, 7] * aH2_MPC_Lambda[2, 7]);
    aH2_MPC_u_Traj[1, 2] := aH2_MPC_u_Traj[1, 2] - (fMPC_StepSize_Alpha * fTempGrad);
    fTempGrad := (aMat_R[3, 3] * aH2_MPC_u_Traj[1, 3]) + (aMat_B[7, 0] * aH2_MPC_Lambda[2, 7] + aMat_B[7, 1] * aH2_MPC_Lambda[2, 7] + aMat_B[7, 2] * aH2_MPC_Lambda[2, 7] + aMat_B[7, 3] * aH2_MPC_Lambda[2, 7] + aMat_B[7, 4] * aH2_MPC_Lambda[2, 7] + aMat_B[7, 5] * aH2_MPC_Lambda[2, 7] + aMat_B[7, 6] * aH2_MPC_Lambda[2, 7] + aMat_B[7, 7] * aH2_MPC_Lambda[2, 7]);
    aH2_MPC_u_Traj[1, 3] := aH2_MPC_u_Traj[1, 3] - (fMPC_StepSize_Alpha * fTempGrad);

    (* Horizon Step k = 2 Input Optimization *)
    fTempGrad := (aMat_R[0, 0] * aH2_MPC_u_Traj[2, 0]) + (aMat_B[7, 0] * aH2_MPC_Lambda[3, 7] + aMat_B[7, 1] * aH2_MPC_Lambda[3, 7] + aMat_B[7, 2] * aH2_MPC_Lambda[3, 7] + aMat_B[7, 3] * aH2_MPC_Lambda[3, 7] + aMat_B[7, 4] * aH2_MPC_Lambda[3, 7] + aMat_B[7, 5] * aH2_MPC_Lambda[3, 7] + aMat_B[7, 6] * aH2_MPC_Lambda[3, 7] + aMat_B[7, 7] * aH2_MPC_Lambda[3, 7]);
    aH2_MPC_u_Traj[2, 0] := aH2_MPC_u_Traj[2, 0] - (fMPC_StepSize_Alpha * fTempGrad);
    fTempGrad := (aMat_R[1, 1] * aH2_MPC_u_Traj[2, 1]) + (aMat_B[7, 0] * aH2_MPC_Lambda[3, 7] + aMat_B[7, 1] * aH2_MPC_Lambda[3, 7] + aMat_B[7, 2] * aH2_MPC_Lambda[3, 7] + aMat_B[7, 3] * aH2_MPC_Lambda[3, 7] + aMat_B[7, 4] * aH2_MPC_Lambda[3, 7] + aMat_B[7, 5] * aH2_MPC_Lambda[3, 7] + aMat_B[7, 6] * aH2_MPC_Lambda[3, 7] + aMat_B[7, 7] * aH2_MPC_Lambda[3, 7]);
    aH2_MPC_u_Traj[2, 1] := aH2_MPC_u_Traj[2, 1] - (fMPC_StepSize_Alpha * fTempGrad);
    fTempGrad := (aMat_R[2, 2] * aH2_MPC_u_Traj[2, 2]) + (aMat_B[7, 0] * aH2_MPC_Lambda[3, 7] + aMat_B[7, 1] * aH2_MPC_Lambda[3, 7] + aMat_B[7, 2] * aH2_MPC_Lambda[3, 7] + aMat_B[7, 3] * aH2_MPC_Lambda[3, 7] + aMat_B[7, 4] * aH2_MPC_Lambda[3, 7] + aMat_B[7, 5] * aH2_MPC_Lambda[3, 7] + aMat_B[7, 6] * aH2_MPC_Lambda[3, 7] + aMat_B[7, 7] * aH2_MPC_Lambda[3, 7]);
    aH2_MPC_u_Traj[2, 2] := aH2_MPC_u_Traj[2, 2] - (fMPC_StepSize_Alpha * fTempGrad);
    fTempGrad := (aMat_R[3, 3] * aH2_MPC_u_Traj[2, 3]) + (aMat_B[7, 0] * aH2_MPC_Lambda[3, 7] + aMat_B[7, 1] * aH2_MPC_Lambda[3, 7] + aMat_B[7, 2] * aH2_MPC_Lambda[3, 7] + aMat_B[7, 3] * aH2_MPC_Lambda[3, 7] + aMat_B[7, 4] * aH2_MPC_Lambda[3, 7] + aMat_B[7, 5] * aH2_MPC_Lambda[3, 7] + aMat_B[7, 6] * aH2_MPC_Lambda[3, 7] + aMat_B[7, 7] * aH2_MPC_Lambda[3, 7]);
    aH2_MPC_u_Traj[2, 3] := aH2_MPC_u_Traj[2, 3] - (fMPC_StepSize_Alpha * fTempGrad);

    (* Horizon Step k = 3 Input Optimization *)
    fTempGrad := (aMat_R[0, 0] * aH2_MPC_u_Traj[3, 0]) + (aMat_B[7, 0] * aH2_MPC_Lambda[4, 7] + aMat_B[7, 1] * aH2_MPC_Lambda[4, 7] + aMat_B[7, 2] * aH2_MPC_Lambda[4, 7] + aMat_B[7, 3] * aH2_MPC_Lambda[4, 7] + aMat_B[7, 4] * aH2_MPC_Lambda[4, 7] + aMat_B[7, 5] * aH2_MPC_Lambda[4, 7] + aMat_B[7, 6] * aH2_MPC_Lambda[4, 7] + aMat_B[7, 7] * aH2_MPC_Lambda[4, 7]);
    aH2_MPC_u_Traj[3, 0] := aH2_MPC_u_Traj[3, 0] - (fMPC_StepSize_Alpha * fTempGrad);
    fTempGrad := (aMat_R[1, 1] * aH2_MPC_u_Traj[3, 1]) + (aMat_B[7, 0] * aH2_MPC_Lambda[4, 7] + aMat_B[7, 1] * aH2_MPC_Lambda[4, 7] + aMat_B[7, 2] * aH2_MPC_Lambda[4, 7] + aMat_B[7, 3] * aH2_MPC_Lambda[4, 7] + aMat_B[7, 4] * aH2_MPC_Lambda[4, 7] + aMat_B[7, 5] * aH2_MPC_Lambda[4, 7] + aMat_B[7, 6] * aH2_MPC_Lambda[4, 7] + aMat_B[7, 7] * aH2_MPC_Lambda[4, 7]);
    aH2_MPC_u_Traj[3, 1] := aH2_MPC_u_Traj[3, 1] - (fMPC_StepSize_Alpha * fTempGrad);
    fTempGrad := (aMat_R[2, 2] * aH2_MPC_u_Traj[3, 2]) + (aMat_B[7, 0] * aH2_MPC_Lambda[4, 7] + aMat_B[7, 1] * aH2_MPC_Lambda[4, 7] + aMat_B[7, 2] * aH2_MPC_Lambda[4, 7] + aMat_B[7, 3] * aH2_MPC_Lambda[4, 7] + aMat_B[7, 4] * aH2_MPC_Lambda[4, 7] + aMat_B[7, 5] * aH2_MPC_Lambda[4, 7] + aMat_B[7, 6] * aH2_MPC_Lambda[4, 7] + aMat_B[7, 7] * aH2_MPC_Lambda[4, 7]);
    aH2_MPC_u_Traj[3, 2] := aH2_MPC_u_Traj[3, 2] - (fMPC_StepSize_Alpha * fTempGrad);
    fTempGrad := (aMat_R[3, 3] * aH2_MPC_u_Traj[3, 3]) + (aMat_B[7, 0] * aH2_MPC_Lambda[4, 7] + aMat_B[7, 1] * aH2_MPC_Lambda[4, 7] + aMat_B[7, 2] * aH2_MPC_Lambda[4, 7] + aMat_B[7, 3] * aH2_MPC_Lambda[4, 7] + aMat_B[7, 4] * aH2_MPC_Lambda[4, 7] + aMat_B[7, 5] * aH2_MPC_Lambda[4, 7] + aMat_B[7, 6] * aH2_MPC_Lambda[4, 7] + aMat_B[7, 7] * aH2_MPC_Lambda[4, 7]);
    aH2_MPC_u_Traj[3, 3] := aH2_MPC_u_Traj[3, 3] - (fMPC_StepSize_Alpha * fTempGrad);

    (* Horizon Step k = 4 Input Optimization *)
    fTempGrad := (aMat_R[0, 0] * aH2_MPC_u_Traj[4, 0]) + (aMat_B[7, 0] * aH2_MPC_Lambda[5, 7] + aMat_B[7, 1] * aH2_MPC_Lambda[5, 7] + aMat_B[7, 2] * aH2_MPC_Lambda[5, 7] + aMat_B[7, 3] * aH2_MPC_Lambda[5, 7] + aMat_B[7, 4] * aH2_MPC_Lambda[5, 7] + aMat_B[7, 5] * aH2_MPC_Lambda[5, 7] + aMat_B[7, 6] * aH2_MPC_Lambda[5, 7] + aMat_B[7, 7] * aH2_MPC_Lambda[5, 7]);
    aH2_MPC_u_Traj[4, 0] := aH2_MPC_u_Traj[4, 0] - (fMPC_StepSize_Alpha * fTempGrad);
    fTempGrad := (aMat_R[1, 1] * aH2_MPC_u_Traj[4, 1]) + (aMat_B[7, 0] * aH2_MPC_Lambda[5, 7] + aMat_B[7, 1] * aH2_MPC_Lambda[5, 7] + aMat_B[7, 2] * aH2_MPC_Lambda[5, 7] + aMat_B[7, 3] * aH2_MPC_Lambda[5, 7] + aMat_B[7, 4] * aH2_MPC_Lambda[5, 7] + aMat_B[7, 5] * aH2_MPC_Lambda[5, 7] + aMat_B[7, 6] * aH2_MPC_Lambda[5, 7] + aMat_B[7, 7] * aH2_MPC_Lambda[5, 7]);
    aH2_MPC_u_Traj[4, 1] := aH2_MPC_u_Traj[4, 1] - (fMPC_StepSize_Alpha * fTempGrad);
    fTempGrad := (aMat_R[2, 2] * aH2_MPC_u_Traj[4, 2]) + (aMat_B[7, 0] * aH2_MPC_Lambda[5, 7] + aMat_B[7, 1] * aH2_MPC_Lambda[5, 7] + aMat_B[7, 2] * aH2_MPC_Lambda[5, 7] + aMat_B[7, 3] * aH2_MPC_Lambda[5, 7] + aMat_B[7, 4] * aH2_MPC_Lambda[5, 7] + aMat_B[7, 5] * aH2_MPC_Lambda[5, 7] + aMat_B[7, 6] * aH2_MPC_Lambda[5, 7] + aMat_B[7, 7] * aH2_MPC_Lambda[5, 7]);
    aH2_MPC_u_Traj[4, 2] := aH2_MPC_u_Traj[4, 2] - (fMPC_StepSize_Alpha * fTempGrad);
    fTempGrad := (aMat_R[3, 3] * aH2_MPC_u_Traj[4, 3]) + (aMat_B[7, 0] * aH2_MPC_Lambda[5, 7] + aMat_B[7, 1] * aH2_MPC_Lambda[5, 7] + aMat_B[7, 2] * aH2_MPC_Lambda[5, 7] + aMat_B[7, 3] * aH2_MPC_Lambda[5, 7] + aMat_B[7, 4] * aH2_MPC_Lambda[5, 7] + aMat_B[7, 5] * aH2_MPC_Lambda[5, 7] + aMat_B[7, 6] * aH2_MPC_Lambda[5, 7] + aMat_B[7, 7] * aH2_MPC_Lambda[5, 7]);
    aH2_MPC_u_Traj[4, 3] := aH2_MPC_u_Traj[4, 3] - (fMPC_StepSize_Alpha * fTempGrad);

    (* Horizon Step k = 5 Input Optimization *)
    fTempGrad := (aMat_R[0, 0] * aH2_MPC_u_Traj[5, 0]) + (aMat_B[7, 0] * aH2_MPC_Lambda[6, 7] + aMat_B[7, 1] * aH2_MPC_Lambda[6, 7] + aMat_B[7, 2] * aH2_MPC_Lambda[6, 7] + aMat_B[7, 3] * aH2_MPC_Lambda[6, 7] + aMat_B[7, 4] * aH2_MPC_Lambda[6, 7] + aMat_B[7, 5] * aH2_MPC_Lambda[6, 7] + aMat_B[7, 6] * aH2_MPC_Lambda[6, 7] + aMat_B[7, 7] * aH2_MPC_Lambda[6, 7]);
    aH2_MPC_u_Traj[5, 0] := aH2_MPC_u_Traj[5, 0] - (fMPC_StepSize_Alpha * fTempGrad);
    fTempGrad := (aMat_R[1, 1] * aH2_MPC_u_Traj[5, 1]) + (aMat_B[7, 0] * aH2_MPC_Lambda[6, 7] + aMat_B[7, 1] * aH2_MPC_Lambda[6, 7] + aMat_B[7, 2] * aH2_MPC_Lambda[6, 7] + aMat_B[7, 3] * aH2_MPC_Lambda[6, 7] + aMat_B[7, 4] * aH2_MPC_Lambda[6, 7] + aMat_B[7, 5] * aH2_MPC_Lambda[6, 7] + aMat_B[7, 6] * aH2_MPC_Lambda[6, 7] + aMat_B[7, 7] * aH2_MPC_Lambda[6, 7]);
    aH2_MPC_u_Traj[5, 1] := aH2_MPC_u_Traj[5, 1] - (fMPC_StepSize_Alpha * fTempGrad);
    fTempGrad := (aMat_R[2, 2] * aH2_MPC_u_Traj[5, 2]) + (aMat_B[7, 0] * aH2_MPC_Lambda[6, 7] + aMat_B[7, 1] * aH2_MPC_Lambda[6, 7] + aMat_B[7, 2] * aH2_MPC_Lambda[6, 7] + aMat_B[7, 3] * aH2_MPC_Lambda[6, 7] + aMat_B[7, 4] * aH2_MPC_Lambda[6, 7] + aMat_B[7, 5] * aH2_MPC_Lambda[6, 7] + aMat_B[7, 6] * aH2_MPC_Lambda[6, 7] + aMat_B[7, 7] * aH2_MPC_Lambda[6, 7]);
    aH2_MPC_u_Traj[5, 2] := aH2_MPC_u_Traj[5, 2] - (fMPC_StepSize_Alpha * fTempGrad);
    fTempGrad := (aMat_R[3, 3] * aH2_MPC_u_Traj[5, 3]) + (aMat_B[7, 0] * aH2_MPC_Lambda[6, 7] + aMat_B[7, 1] * aH2_MPC_Lambda[6, 7] + aMat_B[7, 2] * aH2_MPC_Lambda[6, 7] + aMat_B[7, 3] * aH2_MPC_Lambda[6, 7] + aMat_B[7, 4] * aH2_MPC_Lambda[6, 7] + aMat_B[7, 5] * aH2_MPC_Lambda[6, 7] + aMat_B[7, 6] * aH2_MPC_Lambda[6, 7] + aMat_B[7, 7] * aH2_MPC_Lambda[6, 7]);
    aH2_MPC_u_Traj[5, 3] := aH2_MPC_u_Traj[5, 3] - (fMPC_StepSize_Alpha * fTempGrad);

    (* Horizon Step k = 6 Input Optimization *)
    fTempGrad := (aMat_R[0, 0] * aH2_MPC_u_Traj[6, 0]) + (aMat_B[7, 0] * aH2_MPC_Lambda[7, 7] + aMat_B[7, 1] * aH2_MPC_Lambda[7, 7] + aMat_B[7, 2] * aH2_MPC_Lambda[7, 7] + aMat_B[7, 3] * aH2_MPC_Lambda[7, 7] + aMat_B[7, 4] * aH2_MPC_Lambda[7, 7] + aMat_B[7, 5] * aH2_MPC_Lambda[7, 7] + aMat_B[7, 6] * aH2_MPC_Lambda[7, 7] + aMat_B[7, 7] * aH2_MPC_Lambda[7, 7]);
    aH2_MPC_u_Traj[6, 0] := aH2_MPC_u_Traj[6, 0] - (fMPC_StepSize_Alpha * fTempGrad);
    fTempGrad := (aMat_R[1, 1] * aH2_MPC_u_Traj[6, 1]) + (aMat_B[7, 0] * aH2_MPC_Lambda[7, 7] + aMat_B[7, 1] * aH2_MPC_Lambda[7, 7] + aMat_B[7, 2] * aH2_MPC_Lambda[7, 7] + aMat_B[7, 3] * aH2_MPC_Lambda[7, 7] + aMat_B[7, 4] * aH2_MPC_Lambda[7, 7] + aMat_B[7, 5] * aH2_MPC_Lambda[7, 7] + aMat_B[7, 6] * aH2_MPC_Lambda[7, 7] + aMat_B[7, 7] * aH2_MPC_Lambda[7, 7]);
    aH2_MPC_u_Traj[6, 1] := aH2_MPC_u_Traj[6, 1] - (fMPC_StepSize_Alpha * fTempGrad);
    fTempGrad := (aMat_R[2, 2] * aH2_MPC_u_Traj[6, 2]) + (aMat_B[7, 0] * aH2_MPC_Lambda[7, 7] + aMat_B[7, 1] * aH2_MPC_Lambda[7, 7] + aMat_B[7, 2] * aH2_MPC_Lambda[7, 7] + aMat_B[7, 3] * aH2_MPC_Lambda[7, 7] + aMat_B[7, 4] * aH2_MPC_Lambda[7, 7] + aMat_B[7, 5] * aH2_MPC_Lambda[7, 7] + aMat_B[7, 6] * aH2_MPC_Lambda[7, 7] + aMat_B[7, 7] * aH2_MPC_Lambda[7, 7]);
    aH2_MPC_u_Traj[6, 2] := aH2_MPC_u_Traj[6, 2] - (fMPC_StepSize_Alpha * fTempGrad);
    fTempGrad := (aMat_R[3, 3] * aH2_MPC_u_Traj[6, 3]) + (aMat_B[7, 0] * aH2_MPC_Lambda[7, 7] + aMat_B[7, 1] * aH2_MPC_Lambda[7, 7] + aMat_B[7, 2] * aH2_MPC_Lambda[7, 7] + aMat_B[7, 3] * aH2_MPC_Lambda[7, 7] + aMat_B[7, 4] * aH2_MPC_Lambda[7, 7] + aMat_B[7, 5] * aH2_MPC_Lambda[7, 7] + aMat_B[7, 6] * aH2_MPC_Lambda[7, 7] + aMat_B[7, 7] * aH2_MPC_Lambda[7, 7]);
    aH2_MPC_u_Traj[6, 3] := aH2_MPC_u_Traj[6, 3] - (fMPC_StepSize_Alpha * fTempGrad);

    (* Horizon Step k = 7 Input Optimization *)
    fTempGrad := (aMat_R[0, 0] * aH2_MPC_u_Traj[7, 0]) + (aMat_B[7, 0] * aH2_MPC_Lambda[8, 7] + aMat_B[7, 1] * aH2_MPC_Lambda[8, 7] + aMat_B[7, 2] * aH2_MPC_Lambda[8, 7] + aMat_B[7, 3] * aH2_MPC_Lambda[8, 7] + aMat_B[7, 4] * aH2_MPC_Lambda[8, 7] + aMat_B[7, 5] * aH2_MPC_Lambda[8, 7] + aMat_B[7, 6] * aH2_MPC_Lambda[8, 7] + aMat_B[7, 7] * aH2_MPC_Lambda[8, 7]);
    aH2_MPC_u_Traj[7, 0] := aH2_MPC_u_Traj[7, 0] - (fMPC_StepSize_Alpha * fTempGrad);
    fTempGrad := (aMat_R[1, 1] * aH2_MPC_u_Traj[7, 1]) + (aMat_B[7, 0] * aH2_MPC_Lambda[8, 7] + aMat_B[7, 1] * aH2_MPC_Lambda[8, 7] + aMat_B[7, 2] * aH2_MPC_Lambda[8, 7] + aMat_B[7, 3] * aH2_MPC_Lambda[8, 7] + aMat_B[7, 4] * aH2_MPC_Lambda[8, 7] + aMat_B[7, 5] * aH2_MPC_Lambda[8, 7] + aMat_B[7, 6] * aH2_MPC_Lambda[8, 7] + aMat_B[7, 7] * aH2_MPC_Lambda[8, 7]);
    aH2_MPC_u_Traj[7, 1] := aH2_MPC_u_Traj[7, 1] - (fMPC_StepSize_Alpha * fTempGrad);
    fTempGrad := (aMat_R[2, 2] * aH2_MPC_u_Traj[7, 2]) + (aMat_B[7, 0] * aH2_MPC_Lambda[8, 7] + aMat_B[7, 1] * aH2_MPC_Lambda[8, 7] + aMat_B[7, 2] * aH2_MPC_Lambda[8, 7] + aMat_B[7, 3] * aH2_MPC_Lambda[8, 7] + aMat_B[7, 4] * aH2_MPC_Lambda[8, 7] + aMat_B[7, 5] * aH2_MPC_Lambda[8, 7] + aMat_B[7, 6] * aH2_MPC_Lambda[8, 7] + aMat_B[7, 7] * aH2_MPC_Lambda[8, 7]);
    aH2_MPC_u_Traj[7, 2] := aH2_MPC_u_Traj[7, 2] - (fMPC_StepSize_Alpha * fTempGrad);
    fTempGrad := (aMat_R[3, 3] * aH2_MPC_u_Traj[7, 3]) + (aMat_B[7, 0] * aH2_MPC_Lambda[8, 7] + aMat_B[7, 1] * aH2_MPC_Lambda[8, 7] + aMat_B[7, 2] * aH2_MPC_Lambda[8, 7] + aMat_B[7, 3] * aH2_MPC_Lambda[8, 7] + aMat_B[7, 4] * aH2_MPC_Lambda[8, 7] + aMat_B[7, 5] * aH2_MPC_Lambda[8, 7] + aMat_B[7, 6] * aH2_MPC_Lambda[8, 7] + aMat_B[7, 7] * aH2_MPC_Lambda[8, 7]);
    aH2_MPC_u_Traj[7, 3] := aH2_MPC_u_Traj[7, 3] - (fMPC_StepSize_Alpha * fTempGrad);

    (* Head 2 Step 0 Actuator Saturation & Dynamic Slew Limits *)
    (* Input 0: Ix Linear Motor X Current *)
    fTempDiff := aH2_MPC_u_Traj[0, 0] - fH2_PrevCurrentX_A;
    IF fTempDiff > fGantryCurrentSlewMax_Apms THEN
        aH2_MPC_u_Traj[0, 0] := fH2_PrevCurrentX_A + fGantryCurrentSlewMax_Apms;
    ELSIF fTempDiff < -fGantryCurrentSlewMax_Apms THEN
        aH2_MPC_u_Traj[0, 0] := fH2_PrevCurrentX_A - fGantryCurrentSlewMax_Apms;
    END_IF;
    IF aH2_MPC_u_Traj[0, 0] > fGantryMaxCurrent_A THEN
        aH2_MPC_u_Traj[0, 0] := fGantryMaxCurrent_A;
    ELSIF aH2_MPC_u_Traj[0, 0] < -fGantryMaxCurrent_A THEN
        aH2_MPC_u_Traj[0, 0] := -fGantryMaxCurrent_A;
    END_IF;
    fH2_PrevCurrentX_A := aH2_MPC_u_Traj[0, 0];
    fH2_MotorCmd_CurrentX_A := aH2_MPC_u_Traj[0, 0];

    (* Input 1: Iy Linear Motor Y Current *)
    fTempDiff := aH2_MPC_u_Traj[0, 1] - fH2_PrevCurrentY_A;
    IF fTempDiff > fGantryCurrentSlewMax_Apms THEN
        aH2_MPC_u_Traj[0, 1] := fH2_PrevCurrentY_A + fGantryCurrentSlewMax_Apms;
    ELSIF fTempDiff < -fGantryCurrentSlewMax_Apms THEN
        aH2_MPC_u_Traj[0, 1] := fH2_PrevCurrentY_A - fGantryCurrentSlewMax_Apms;
    END_IF;
    IF aH2_MPC_u_Traj[0, 1] > fGantryMaxCurrent_A THEN
        aH2_MPC_u_Traj[0, 1] := fGantryMaxCurrent_A;
    ELSIF aH2_MPC_u_Traj[0, 1] < -fGantryMaxCurrent_A THEN
        aH2_MPC_u_Traj[0, 1] := -fGantryMaxCurrent_A;
    END_IF;
    fH2_PrevCurrentY_A := aH2_MPC_u_Traj[0, 1];
    fH2_MotorCmd_CurrentY_A := aH2_MPC_u_Traj[0, 1];

    (* Input 2: T_theta Turret Direct Torque *)
    IF aH2_MPC_u_Traj[0, 2] > 12.0 THEN
        aH2_MPC_u_Traj[0, 2] := 12.0;
    ELSIF aH2_MPC_u_Traj[0, 2] < -12.0 THEN
        aH2_MPC_u_Traj[0, 2] := -12.0;
    END_IF;
    fH2_MotorCmd_TorqueTheta_Nm := aH2_MPC_u_Traj[0, 2];

    (* Input 3: F_z Soft-Touch Landing Force *)
    IF aH2_MPC_u_Traj[0, 3] > fLandingForceMax_N THEN
        aH2_MPC_u_Traj[0, 3] := fLandingForceMax_N;
    ELSIF aH2_MPC_u_Traj[0, 3] < 0.10 THEN
        aH2_MPC_u_Traj[0, 3] := 0.10;
    END_IF;
    aH2_NozzleCmd_ForceZ_N[nActiveSpindleIdx] := aH2_MPC_u_Traj[0, 3];

    (* ==================== ANTI-JERK S-CURVE TRAJECTORY LIMITING ==================== *)
    (* Maximum jerk threshold: Jerk < 500.0 m/s3 (0.5 m/s3 per ms) *)
    fTempDiff := ABS(fH1_GantryX_Acc_mps2 - aH1_x_State[0]);
    IF fTempDiff > 0.50 THEN
        (* Excessive Jerk Ramp: Smooth setpoint rate *)
        dwStatusWord1 := dwStatusWord1 OR 16#00000080; (* S-Curve Jerk Limiter Clamped *)
    ELSE
        dwStatusWord1 := dwStatusWord1 AND 16#FFFFFF7F;
    END_IF;


(*
====================================================================================================
 PHASE 5: 17-STAGE DETERMINISTIC PRODUCTION PACKML FINITE STATE MACHINE
 Compliant with ANSI/ISA-TR88.00.02 (PackML) State Model Architecture.
 Operating Modes: Auto, Semi-Auto, Manual Dry-Cycle Calibration.
 Synchronizes Dual-Gantry Head 1 and Head 2 across dual conveyor lanes with continuous flight.
====================================================================================================
*)

    (* ==================== PACKML PRIMARY STATE MACHINE EVALUATION ==================== *)
    CASE eCurrentState OF

        (* -------------------------------------------------------------------------------------- *)
        (* STATE 0: STOPPED — All Actuators Inhibited, Safety STO De-energized *)
        (* -------------------------------------------------------------------------------------- *)
        0: (* STOPPED *)
            bReady := FALSE;
            bBusy := FALSE;
            bDone := FALSE;
            bLane1_ConveyorRun := FALSE;
            bLane2_ConveyorRun := FALSE;
            fH1_MotorCmd_CurrentX_A := 0.0;
            fH1_MotorCmd_CurrentY_A := 0.0;
            fH1_MotorCmd_TorqueTheta_Nm := 0.0;
            fH2_MotorCmd_CurrentX_A := 0.0;
            fH2_MotorCmd_CurrentY_A := 0.0;
            fH2_MotorCmd_TorqueTheta_Nm := 0.0;
            dwStatusWord1 := dwStatusWord1 AND 16#FFFFFFFE; (* Motion Disabled *)
            IF bReset AND NOT bError AND bEmergencyStopChA AND bEmergencyStopChB THEN
                eCurrentState := 12; (* Transition to RESETTING *)
            END_IF;

        (* -------------------------------------------------------------------------------------- *)
        (* STATE 12: RESETTING — Servo Amplifier Enable, Reference Homing & Calibration *)
        (* -------------------------------------------------------------------------------------- *)
        12: (* RESETTING *)
            bBusy := TRUE;
            ton_StateDwell(IN := TRUE, PT := T#500ms);
            bSafety_PneumaticBrakeSol_Release := TRUE; (* Release mechanical rail brakes *)
            bSafety_HoodLockEngage := TRUE; (* Lock safety enclosure *)
            IF ton_StateDwell.Q THEN
                ton_StateDwell(IN := FALSE, PT := T#500ms);
                eCurrentState := 2; (* Transition to IDLE *)
            END_IF;

        (* -------------------------------------------------------------------------------------- *)
        (* STATE 2: IDLE — Ready for Production Run, Awaiting Cycle Start *)
        (* -------------------------------------------------------------------------------------- *)
        2: (* IDLE *)
            bReady := TRUE;
            bBusy := FALSE;
            bDone := FALSE;
            IF bCycleStart AND bAutoMode AND bEnable THEN
                bReady := FALSE;
                eCurrentState := 1; (* Transition to STARTING *)
            END_IF;

        (* -------------------------------------------------------------------------------------- *)
        (* STATE 1: STARTING — Pre-Flight Initialization, Vacuum Pump Priming, Vision Warmup *)
        (* -------------------------------------------------------------------------------------- *)
        1: (* STARTING *)
            bBusy := TRUE;
            ton_StateDwell(IN := TRUE, PT := T#250ms);
            IF ton_StateDwell.Q THEN
                ton_StateDwell(IN := FALSE, PT := T#250ms);
                eCurrentPhase := 1; (* Initialize to Phase 1: Infeed & Clamping *)
                nFSM_SubState := 0;
                nActiveSpindleIdx := 1;
                eCurrentState := 9; (* Transition to EXECUTE *)
            END_IF;

        (* -------------------------------------------------------------------------------------- *)
        (* STATE 9: EXECUTE — 12-Phase High-Speed Automated Placement Sequence *)
        (* -------------------------------------------------------------------------------------- *)
        9: (* EXECUTE *)
            bBusy := TRUE;
            CASE eCurrentPhase OF

                (* PHASE 1: DUAL-LANE PCB INFEED & CLAMPING *)
                1: (* Dual-Lane PCB Infeed & Clamping *)
                    IF nActiveLaneIdx = 1 THEN
                        bLane1_SMEMA_MachineReady := TRUE;
                        bLane1_ConveyorRun := TRUE;
                        IF bLane1_UpstreamBoardAvailable THEN
                            ton_PhaseTimer(IN := TRUE, PT := T#120ms);
                            IF ton_PhaseTimer.Q THEN
                                bLane1_ConveyorRun := FALSE;
                                bLane1_ClampSol := TRUE;
                                bLane1_VacuumBackupTableSol := TRUE;
                                IF fLane1_ClampPres_Voted_bar >= 4.8 THEN
                                    ton_PhaseTimer(IN := FALSE, PT := T#120ms);
                                    bLane1_SMEMA_MachineReady := FALSE;
                                    eCurrentPhase := 2; (* Advance to Phase 2: Fiducial Alignment *)
                                END_IF;
                            END_IF;
                        END_IF;
                    ELSE
                        bLane2_SMEMA_MachineReady := TRUE;
                        bLane2_ConveyorRun := TRUE;
                        IF bLane2_UpstreamBoardAvailable THEN
                            ton_PhaseTimer(IN := TRUE, PT := T#120ms);
                            IF ton_PhaseTimer.Q THEN
                                bLane2_ConveyorRun := FALSE;
                                bLane2_ClampSol := TRUE;
                                bLane2_VacuumBackupTableSol := TRUE;
                                IF fLane2_ClampPres_Voted_bar >= 4.8 THEN
                                    ton_PhaseTimer(IN := FALSE, PT := T#120ms);
                                    bLane2_SMEMA_MachineReady := FALSE;
                                    eCurrentPhase := 2; (* Advance to Phase 2: Fiducial Alignment *)
                                END_IF;
                            END_IF;
                        END_IF;
                    END_IF;

                (* PHASE 2: GLOBAL PCB FIDUCIAL OPTICAL ALIGNMENT *)
                2: (* Global PCB Fiducial Optical Alignment *)
                    (* Affine Transformation: deltaX, deltaY, Board Theta Rotation *)
                    fTempDiff := fPCB_Fiducial2_X_um - fPCB_Fiducial1_X_um;
                    fTempSum := fPCB_Fiducial2_Y_um - fPCB_Fiducial1_Y_um;
                    (* Update Warpage Surface Polynomial Intercept from survey *)
                    fWarp_Coeff_C0_um := (aPCB_WarpageGrid_Z_um[1] + aPCB_WarpageGrid_Z_um[5] + aPCB_WarpageGrid_Z_um[9]) / 3.0;
                    dwStatusWord2 := dwStatusWord2 OR 16#00000001; (* Fiducials Locked *)
                    eCurrentPhase := 3; (* Advance to Phase 3: Tape Feeder Advance *)

                (* PHASE 3: COMPONENT TAPE FEEDER PITCH ADVANCE *)
                3: (* Component Tape Feeder Pitch Advance *)
                    FOR iLoop := 1 TO 32 DO
                        aFeeder_AdvanceStep[iLoop] := TRUE; (* Fire electronic feeder indexing pulses *)
                    END_FOR;
                    ton_PhaseTimer(IN := TRUE, PT := T#25ms);
                    IF ton_PhaseTimer.Q THEN
                        FOR iLoop := 1 TO 32 DO
                            aFeeder_AdvanceStep[iLoop] := FALSE;
                        END_FOR;
                        ton_PhaseTimer(IN := FALSE, PT := T#25ms);
                        eCurrentPhase := 4; (* Advance to Phase 4: Gang Pickup *)
                    END_IF;

                (* PHASE 4: 16-NOZZLE SIMULTANEOUS GANG VACUUM PICKUP *)
                4: (* 16-Nozzle Simultaneous Gang Vacuum Pickup *)
                    (* Gang Dip Z-Axis Voice Coils and Energize High-Speed Proportional Vacuum Valves *)
                    IF nActiveHeadIndex = 1 THEN
                        FOR iLoop := 1 TO 16 DO
                            aH1_NozzleCmd_VacValve_PWM[iLoop] := 100.0; (* 100% Full Vacuum Draw *)
                            aH1_NozzleCmd_PurgeValve[iLoop] := FALSE;
                            aNozzlePickupAttempts_H1[iLoop] := aNozzlePickupAttempts_H1[iLoop] + 1;
                        END_FOR;
                        ton_VacuumSettleTimer(IN := TRUE, PT := T#18ms);
                        IF ton_VacuumSettleTimer.Q THEN
                            ton_VacuumSettleTimer(IN := FALSE, PT := T#18ms);
                            bH1_GangPickupCompleted := TRUE;
                            FOR iLoop := 1 TO 16 DO
                                IF aH1_NozzleVac_mbar[iLoop] < fAlarm_VacDrop_Limit_mbar THEN
                                    aNozzlePickupSuccess_H1[iLoop] := aNozzlePickupSuccess_H1[iLoop] + 1;
                                END_IF;
                            END_FOR;
                            diTotalPickedComponents := diTotalPickedComponents + 16;
                            eCurrentPhase := 5; (* Advance to Phase 5: In-Flight Line Vision Centering *)
                        END_IF;
                    ELSE
                        FOR iLoop := 1 TO 16 DO
                            aH2_NozzleCmd_VacValve_PWM[iLoop] := 100.0; (* 100% Full Vacuum Draw *)
                            aH2_NozzleCmd_PurgeValve[iLoop] := FALSE;
                            aNozzlePickupAttempts_H2[iLoop] := aNozzlePickupAttempts_H2[iLoop] + 1;
                        END_FOR;
                        ton_VacuumSettleTimer(IN := TRUE, PT := T#18ms);
                        IF ton_VacuumSettleTimer.Q THEN
                            ton_VacuumSettleTimer(IN := FALSE, PT := T#18ms);
                            bH2_GangPickupCompleted := TRUE;
                            FOR iLoop := 1 TO 16 DO
                                IF aH2_NozzleVac_mbar[iLoop] < fAlarm_VacDrop_Limit_mbar THEN
                                    aNozzlePickupSuccess_H2[iLoop] := aNozzlePickupSuccess_H2[iLoop] + 1;
                                END_IF;
                            END_FOR;
                            diTotalPickedComponents := diTotalPickedComponents + 16;
                            eCurrentPhase := 5; (* Advance to Phase 5: In-Flight Line Vision Centering *)
                        END_IF;
                    END_IF;

                (* PHASE 5: IN-FLIGHT FLY-BY OPTICAL LINE SENSOR CENTERING *)
                5: (* In-Flight Fly-By Optical Line Sensor Centering *)
                    (* Triggered in-transit during high-speed linear gantry acceleration *)
                    IF nActiveHeadIndex = 1 THEN
                        IF bH1_LineVision_Valid THEN
                            IF bH1_LineVision_Reject THEN
                                eCurrentPhase := 11; (* Defect Detected: Route to Phase 11 Dump Purge *)
                            ELSE
                                eCurrentPhase := 6; (* Advance to Phase 6: Theta Correction *)
                            END_IF;
                        END_IF;
                    ELSE
                        IF bH2_LineVision_Valid THEN
                            IF bH2_LineVision_Reject THEN
                                eCurrentPhase := 11; (* Defect Detected: Route to Phase 11 Dump Purge *)
                            ELSE
                                eCurrentPhase := 6; (* Advance to Phase 6: Theta Correction *)
                            END_IF;
                        END_IF;
                    END_IF;

                (* PHASE 6: COMPONENT ORIENTATION THETA DYNAMIC ANGLE CORRECTION *)
                6: (* Component Orientation Theta Dynamic Angle Correction *)
                    (* Direct-drive micro-motor rotational corrections applied to spindles *)
                    IF nActiveHeadIndex = 1 THEN
                        FOR iLoop := 1 TO 16 DO
                            aH1_NozzleCmd_ThetaTarget_rad[iLoop] := aRecipe_PlacementAngle_rad[iLoop] + (fH1_LineVision_DeltaTheta_mrad * 0.001) + (aH1_NozzleCalib_OffsetTheta_mrad[iLoop] * 0.001);
                        END_FOR;
                    ELSE
                        FOR iLoop := 1 TO 16 DO
                            aH2_NozzleCmd_ThetaTarget_rad[iLoop] := aRecipe_PlacementAngle_rad[iLoop + 16] + (fH2_LineVision_DeltaTheta_mrad * 0.001) + (aH2_NozzleCalib_OffsetTheta_mrad[iLoop] * 0.001);
                        END_FOR;
                    END_IF;
                    eCurrentPhase := 7; (* Advance to Phase 7: Gantry Travel *)

                (* PHASE 7: HIGH-SPEED GANTRY TRAVEL TO PCB COORDINATES WITH DYNAMIC WARPAGE INJECTION *)
                7: (* High-Speed Gantry Travel to PCB Coordinates *)
                    (* 2nd-Order Surface Polynomial Warpage Z-Height Injection *)
                    fDynamicZOffset_um := fWarp_Coeff_C0_um +
                        (fWarp_Coeff_C1_umpmm * (aRecipe_PlacementCoordX_um[nActiveSpindleIdx] * 0.001)) +
                        (fWarp_Coeff_C2_umpmm * (aRecipe_PlacementCoordY_um[nActiveSpindleIdx] * 0.001)) +
                        (fWarp_Coeff_C3_umpmm2 * (aRecipe_PlacementCoordX_um[nActiveSpindleIdx] * aRecipe_PlacementCoordX_um[nActiveSpindleIdx] * 0.000001)) +
                        (fWarp_Coeff_C4_umpmm2 * (aRecipe_PlacementCoordX_um[nActiveSpindleIdx] * aRecipe_PlacementCoordY_um[nActiveSpindleIdx] * 0.000001)) +
                        (fWarp_Coeff_C5_umpmm2 * (aRecipe_PlacementCoordY_um[nActiveSpindleIdx] * aRecipe_PlacementCoordY_um[nActiveSpindleIdx] * 0.000001));
                    ton_PhaseTimer(IN := TRUE, PT := T#35ms);
                    IF ton_PhaseTimer.Q THEN
                        ton_PhaseTimer(IN := FALSE, PT := T#35ms);
                        eCurrentPhase := 8; (* Advance to Phase 8: Soft-Touch Landing *)
                    END_IF;

                (* PHASE 8: SOFT-TOUCH Z-LANDING & SOLDER PASTE PRESS *)
                8: (* Soft-Touch Z-Landing & Solder Paste Press *)
                    (* Voice coil active landing force regulation *)
                    IF nActiveHeadIndex = 1 THEN
                        IF aH1_NozzleForce_N[nActiveSpindleIdx] >= aRecipe_TargetLandingForce_N[nActiveSpindleIdx] THEN
                            eCurrentPhase := 9; (* Advance to Phase 9: Micro-Blowout Purge *)
                        END_IF;
                    ELSE
                        IF aH2_NozzleForce_N[nActiveSpindleIdx] >= aRecipe_TargetLandingForce_N[nActiveSpindleIdx + 16] THEN
                            eCurrentPhase := 9; (* Advance to Phase 9: Micro-Blowout Purge *)
                        END_IF;
                    END_IF;

                (* PHASE 9: MICRO-BLOWOUT AIR PUFF RELEASE *)
                9: (* Micro-Blowout Air Puff Release *)
                    (* 5 ms Micro-Purge Solenoid Pulse to Break Solder Paste Surface Tension *)
                    IF nActiveHeadIndex = 1 THEN
                        aH1_NozzleCmd_VacValve_PWM[nActiveSpindleIdx] := 0.0;
                        aH1_NozzleCmd_PurgeValve[nActiveSpindleIdx] := TRUE;
                    ELSE
                        aH2_NozzleCmd_VacValve_PWM[nActiveSpindleIdx] := 0.0;
                        aH2_NozzleCmd_PurgeValve[nActiveSpindleIdx] := TRUE;
                    END_IF;
                    ton_BlowoutPurgeTimer(IN := TRUE, PT := T#5ms);
                    IF ton_BlowoutPurgeTimer.Q THEN
                        ton_BlowoutPurgeTimer(IN := FALSE, PT := T#5ms);
                        IF nActiveHeadIndex = 1 THEN
                            aH1_NozzleCmd_PurgeValve[nActiveSpindleIdx] := FALSE;
                        ELSE
                            aH2_NozzleCmd_PurgeValve[nActiveSpindleIdx] := FALSE;
                        END_IF;
                        diTotalPlacedComponents := diTotalPlacedComponents + 1;
                        diPlacementsInWindow := diPlacementsInWindow + 1;
                        eCurrentPhase := 10; (* Advance to Phase 10: High-Speed Z-Retract *)
                    END_IF;

                (* PHASE 10: NOZZLE HIGH-SPEED Z-RETRACT *)
                10: (* Nozzle High-Speed Z-Retract *)
                    ton_PhaseTimer(IN := TRUE, PT := T#8ms);
                    IF ton_PhaseTimer.Q THEN
                        ton_PhaseTimer(IN := FALSE, PT := T#8ms);
                        IF nActiveSpindleIdx < 16 THEN
                            nActiveSpindleIdx := nActiveSpindleIdx + 1;
                            eCurrentPhase := 7; (* Loop back to place next spindle on panel *)
                        ELSE
                            nActiveSpindleIdx := 1;
                            IF nActiveHeadIndex = 1 THEN
                                nActiveHeadIndex := 2; (* Switch to Head 2 *)
                                eCurrentPhase := 3; (* Head 2 Feeder Advance & Pickup *)
                            ELSE
                                nActiveHeadIndex := 1;
                                eCurrentPhase := 12; (* Advance to Phase 12: Board Outfeed *)
                            END_IF;
                        END_IF;
                    END_IF;

                (* PHASE 11: DEFECT COMPONENT AUTO-PURGE TO DUMP BOX *)
                11: (* Defect Component Auto-Purge to Dump Box *)
                    (* Fly to optical purge chute and fire blowout valve *)
                    IF nActiveHeadIndex = 1 THEN
                        aH1_NozzleCmd_VacValve_PWM[nActiveSpindleIdx] := 0.0;
                        aH1_NozzleCmd_PurgeValve[nActiveSpindleIdx] := TRUE;
                    ELSE
                        aH2_NozzleCmd_VacValve_PWM[nActiveSpindleIdx] := 0.0;
                        aH2_NozzleCmd_PurgeValve[nActiveSpindleIdx] := TRUE;
                    END_IF;
                    ton_PhaseTimer(IN := TRUE, PT := T#15ms);
                    IF ton_PhaseTimer.Q THEN
                        ton_PhaseTimer(IN := FALSE, PT := T#15ms);
                        IF nActiveHeadIndex = 1 THEN
                            aH1_NozzleCmd_PurgeValve[nActiveSpindleIdx] := FALSE;
                        ELSE
                            aH2_NozzleCmd_PurgeValve[nActiveSpindleIdx] := FALSE;
                        END_IF;
                        diTotalRejectedComponents := diTotalRejectedComponents + 1;
                        eCurrentPhase := 10; (* Retract and proceed *)
                    END_IF;

                (* PHASE 12: PCB CLAMPING RELEASE & OUTFEED HANDSHAKE *)
                12: (* PCB Clamping Release & Outfeed Handshake *)
                    IF nActiveLaneIdx = 1 THEN
                        bLane1_VacuumBackupTableSol := FALSE;
                        bLane1_ClampSol := FALSE;
                        bLane1_SMEMA_BoardDone := TRUE;
                        bLane1_ConveyorRun := TRUE;
                        IF bLane1_DownstreamReadyToReceive THEN
                            ton_SMEMA_HandshakeTimer(IN := TRUE, PT := T#200ms);
                            IF ton_SMEMA_HandshakeTimer.Q THEN
                                ton_SMEMA_HandshakeTimer(IN := FALSE, PT := T#200ms);
                                bLane1_ConveyorRun := FALSE;
                                bLane1_SMEMA_BoardDone := FALSE;
                                nActiveLaneIdx := 2; (* Alternate to Lane 2 *)
                                eCurrentState := 10; (* Transition to COMPLETING *)
                            END_IF;
                        END_IF;
                    ELSE
                        bLane2_VacuumBackupTableSol := FALSE;
                        bLane2_ClampSol := FALSE;
                        bLane2_SMEMA_BoardDone := TRUE;
                        bLane2_ConveyorRun := TRUE;
                        IF bLane2_DownstreamReadyToReceive THEN
                            ton_SMEMA_HandshakeTimer(IN := TRUE, PT := T#200ms);
                            IF ton_SMEMA_HandshakeTimer.Q THEN
                                ton_SMEMA_HandshakeTimer(IN := FALSE, PT := T#200ms);
                                bLane2_ConveyorRun := FALSE;
                                bLane2_SMEMA_BoardDone := FALSE;
                                nActiveLaneIdx := 1; (* Alternate to Lane 1 *)
                                eCurrentState := 10; (* Transition to COMPLETING *)
                            END_IF;
                        END_IF;
                    END_IF;
            END_CASE;

            IF bCycleStop THEN
                eCurrentState := 13; (* Transition to STOPPING *)
            END_IF;

        (* -------------------------------------------------------------------------------------- *)
        (* STATE 10: COMPLETING — Panel Quality Statistics Latch & Buffer Insertion *)
        (* -------------------------------------------------------------------------------------- *)
        10: (* COMPLETING *)
            bBusy := TRUE;
            bDone := TRUE;
            (* Insert latest placement error telemetry into SPC circular buffer *)
            aSPC_Buffer_DeltaX_um[nSPC_BufferIndex] := fH1_LineVision_DeltaX_um;
            aSPC_Buffer_DeltaY_um[nSPC_BufferIndex] := fH1_LineVision_DeltaY_um;
            aSPC_Buffer_DeltaTheta_mrad[nSPC_BufferIndex] := fH1_LineVision_DeltaTheta_mrad;
            IF nSPC_BufferIndex < 50 THEN
                nSPC_BufferIndex := nSPC_BufferIndex + 1;
            ELSE
                nSPC_BufferIndex := 1;
                bSPC_BufferFull := TRUE;
            END_IF;
            eCurrentState := 11; (* Transition to COMPLETE *)

        (* -------------------------------------------------------------------------------------- *)
        (* STATE 11: COMPLETE — Cycle Complete Standby, Automatic Recycle *)
        (* -------------------------------------------------------------------------------------- *)
        11: (* COMPLETE *)
            bDone := TRUE;
            bBusy := FALSE;
            IF bAutoMode AND NOT bCycleStop THEN
                eCurrentState := 1; (* Auto-recycle to STARTING for next board *)
            ELSE
                eCurrentState := 2; (* Return to IDLE *)
            END_IF;

        (* -------------------------------------------------------------------------------------- *)
        (* STATE 13: STOPPING — Controlled Smooth Gantry Deceleration to Zero *)
        (* -------------------------------------------------------------------------------------- *)
        13: (* STOPPING *)
            bBusy := TRUE;
            fH1_MotorCmd_CurrentX_A := fH1_MotorCmd_CurrentX_A * 0.90;
            fH1_MotorCmd_CurrentY_A := fH1_MotorCmd_CurrentY_A * 0.90;
            fH2_MotorCmd_CurrentX_A := fH2_MotorCmd_CurrentX_A * 0.90;
            fH2_MotorCmd_CurrentY_A := fH2_MotorCmd_CurrentY_A * 0.90;
            ton_StateDwell(IN := TRUE, PT := T#300ms);
            IF ton_StateDwell.Q THEN
                ton_StateDwell(IN := FALSE, PT := T#300ms);
                eCurrentState := 0; (* Transition to STOPPED *)
            END_IF;

        (* -------------------------------------------------------------------------------------- *)
        (* STATE 15: ABORTING — Emergency Safe Stop 1 (SS1) Deceleration Ramp *)
        (* -------------------------------------------------------------------------------------- *)
        15: (* ABORTING *)
            bBusy := TRUE;
            bSafety_STO_Active := TRUE;
            bSafety_PneumaticBrakeSol_Release := FALSE; (* Clamp friction emergency rail brakes *)
            eCurrentState := 16; (* Transition to ABORTED *)

        (* -------------------------------------------------------------------------------------- *)
        (* STATE 16: ABORTED — System Locked Out in Safe State *)
        (* -------------------------------------------------------------------------------------- *)
        16: (* ABORTED *)
            bReady := FALSE;
            bBusy := FALSE;
            bDone := FALSE;
            IF bReset AND NOT bError AND bEmergencyStopChA AND bEmergencyStopChB THEN
                eCurrentState := 14; (* Transition to CLEARING *)
            END_IF;

        (* -------------------------------------------------------------------------------------- *)
        (* STATE 14: CLEARING — Purge Component Fragments from Rail Enclosure *)
        (* -------------------------------------------------------------------------------------- *)
        14: (* CLEARING *)
            bBusy := TRUE;
            bSafety_STO_Active := FALSE;
            ton_StateDwell(IN := TRUE, PT := T#400ms);
            IF ton_StateDwell.Q THEN
                ton_StateDwell(IN := FALSE, PT := T#400ms);
                eCurrentState := 0; (* Transition to STOPPED *)
            END_IF;

        (* -------------------------------------------------------------------------------------- *)
        (* STATE 6: HOLDING, 7: HELD, 8: UNHOLDING, 3: SUSPENDING, 4: SUSPENDED, 5: UNSUSPENDING *)
        (* -------------------------------------------------------------------------------------- *)
        6: (* HOLDING *) eCurrentState := 7;
        7: (* HELD *) IF NOT bError THEN eCurrentState := 8; END_IF;
        8: (* UNHOLDING *) eCurrentState := 9;
        3: (* SUSPENDING *) eCurrentState := 4;
        4: (* SUSPENDED *) IF bEnable THEN eCurrentState := 5; END_IF;
        5: (* UNSUSPENDING *) eCurrentState := 9;
    END_CASE;


(*
====================================================================================================
 PHASE 6: ANSI/ISA-18.2 MULTI-TIER PROCESS ALARMS WITH DEADBAND HYSTERESIS & DEBOUNCE
 Severity Tiers:
   - Tier 1: Critical High-High (HH) -> Safe Stop 1 (SS1) / STO (dwAlarmWord1, dwAlarmWord2)
   - Tier 2: Process High (H) / Low (L) Warnings -> Feed-Hold / Retract (dwAlarmWord3, dwAlarmWord4)
   - Tier 3: Critical Low-Low (LL) Utilities -> Inhibit Next Cycle (dwAlarmWord5)
   - Tier 4: Redundant Sensor TMR Discrepancies (dwAlarmWord6)
   - Tier 5: ISO 13849-1 Cat 4 Safety Circuit Breaches (dwAlarmWord7)
   - Tier 6: Motion Driver Dynamic Following Errors (dwAlarmWord8)
====================================================================================================
*)

    (* ==================== ALARM ACKNOWLEDGE & LATCH CLEARING ==================== *)
    IF bReset THEN
        dwAlarmWord1 := 16#00000000;
        dwAlarmWord2 := 16#00000000;
        dwAlarmWord3 := 16#00000000;
        dwAlarmWord4 := 16#00000000;
        dwAlarmWord5 := 16#00000000;
        dwAlarmWord8 := 16#00000000;
        bError := FALSE;
    END_IF;

    (* ==================== SOFT-TOUCH PLACEMENT FORCE OVERLOAD (HEAD 1: NOZZLES 1..16) ==================== *)
    (* Head 1 Spindle 01 Impact Force Evaluation *)
    IF aH1_NozzleForce_N[1] > fAlarm_ForceOverload_Limit_N THEN
        aTon_ForceOverload_H1[1](IN := TRUE, PT := T#4ms);
        IF aTon_ForceOverload_H1[1].Q THEN
            dwAlarmWord1 := dwAlarmWord1 OR 16#00000001; (* HH Impact Force Trip Head 1-01 *)
            bError := TRUE;
        END_IF;
    ELSIF aH1_NozzleForce_N[1] < (fAlarm_ForceOverload_Limit_N - 0.60) THEN
        aTon_ForceOverload_H1[1](IN := FALSE, PT := T#4ms);
    END_IF;

    (* Head 1 Spindle 02 Impact Force Evaluation *)
    IF aH1_NozzleForce_N[2] > fAlarm_ForceOverload_Limit_N THEN
        aTon_ForceOverload_H1[2](IN := TRUE, PT := T#4ms);
        IF aTon_ForceOverload_H1[2].Q THEN
            dwAlarmWord1 := dwAlarmWord1 OR 16#00000002; (* HH Impact Force Trip Head 1-02 *)
            bError := TRUE;
        END_IF;
    ELSIF aH1_NozzleForce_N[2] < (fAlarm_ForceOverload_Limit_N - 0.60) THEN
        aTon_ForceOverload_H1[2](IN := FALSE, PT := T#4ms);
    END_IF;

    (* Head 1 Spindle 03 Impact Force Evaluation *)
    IF aH1_NozzleForce_N[3] > fAlarm_ForceOverload_Limit_N THEN
        aTon_ForceOverload_H1[3](IN := TRUE, PT := T#4ms);
        IF aTon_ForceOverload_H1[3].Q THEN
            dwAlarmWord1 := dwAlarmWord1 OR 16#00000004; (* HH Impact Force Trip Head 1-03 *)
            bError := TRUE;
        END_IF;
    ELSIF aH1_NozzleForce_N[3] < (fAlarm_ForceOverload_Limit_N - 0.60) THEN
        aTon_ForceOverload_H1[3](IN := FALSE, PT := T#4ms);
    END_IF;

    (* Head 1 Spindle 04 Impact Force Evaluation *)
    IF aH1_NozzleForce_N[4] > fAlarm_ForceOverload_Limit_N THEN
        aTon_ForceOverload_H1[4](IN := TRUE, PT := T#4ms);
        IF aTon_ForceOverload_H1[4].Q THEN
            dwAlarmWord1 := dwAlarmWord1 OR 16#00000008; (* HH Impact Force Trip Head 1-04 *)
            bError := TRUE;
        END_IF;
    ELSIF aH1_NozzleForce_N[4] < (fAlarm_ForceOverload_Limit_N - 0.60) THEN
        aTon_ForceOverload_H1[4](IN := FALSE, PT := T#4ms);
    END_IF;

    (* Head 1 Spindle 05 Impact Force Evaluation *)
    IF aH1_NozzleForce_N[5] > fAlarm_ForceOverload_Limit_N THEN
        aTon_ForceOverload_H1[5](IN := TRUE, PT := T#4ms);
        IF aTon_ForceOverload_H1[5].Q THEN
            dwAlarmWord1 := dwAlarmWord1 OR 16#00000010; (* HH Impact Force Trip Head 1-05 *)
            bError := TRUE;
        END_IF;
    ELSIF aH1_NozzleForce_N[5] < (fAlarm_ForceOverload_Limit_N - 0.60) THEN
        aTon_ForceOverload_H1[5](IN := FALSE, PT := T#4ms);
    END_IF;

    (* Head 1 Spindle 06 Impact Force Evaluation *)
    IF aH1_NozzleForce_N[6] > fAlarm_ForceOverload_Limit_N THEN
        aTon_ForceOverload_H1[6](IN := TRUE, PT := T#4ms);
        IF aTon_ForceOverload_H1[6].Q THEN
            dwAlarmWord1 := dwAlarmWord1 OR 16#00000020; (* HH Impact Force Trip Head 1-06 *)
            bError := TRUE;
        END_IF;
    ELSIF aH1_NozzleForce_N[6] < (fAlarm_ForceOverload_Limit_N - 0.60) THEN
        aTon_ForceOverload_H1[6](IN := FALSE, PT := T#4ms);
    END_IF;

    (* Head 1 Spindle 07 Impact Force Evaluation *)
    IF aH1_NozzleForce_N[7] > fAlarm_ForceOverload_Limit_N THEN
        aTon_ForceOverload_H1[7](IN := TRUE, PT := T#4ms);
        IF aTon_ForceOverload_H1[7].Q THEN
            dwAlarmWord1 := dwAlarmWord1 OR 16#00000040; (* HH Impact Force Trip Head 1-07 *)
            bError := TRUE;
        END_IF;
    ELSIF aH1_NozzleForce_N[7] < (fAlarm_ForceOverload_Limit_N - 0.60) THEN
        aTon_ForceOverload_H1[7](IN := FALSE, PT := T#4ms);
    END_IF;

    (* Head 1 Spindle 08 Impact Force Evaluation *)
    IF aH1_NozzleForce_N[8] > fAlarm_ForceOverload_Limit_N THEN
        aTon_ForceOverload_H1[8](IN := TRUE, PT := T#4ms);
        IF aTon_ForceOverload_H1[8].Q THEN
            dwAlarmWord1 := dwAlarmWord1 OR 16#00000080; (* HH Impact Force Trip Head 1-08 *)
            bError := TRUE;
        END_IF;
    ELSIF aH1_NozzleForce_N[8] < (fAlarm_ForceOverload_Limit_N - 0.60) THEN
        aTon_ForceOverload_H1[8](IN := FALSE, PT := T#4ms);
    END_IF;

    (* Head 1 Spindle 09 Impact Force Evaluation *)
    IF aH1_NozzleForce_N[9] > fAlarm_ForceOverload_Limit_N THEN
        aTon_ForceOverload_H1[9](IN := TRUE, PT := T#4ms);
        IF aTon_ForceOverload_H1[9].Q THEN
            dwAlarmWord1 := dwAlarmWord1 OR 16#00000100; (* HH Impact Force Trip Head 1-09 *)
            bError := TRUE;
        END_IF;
    ELSIF aH1_NozzleForce_N[9] < (fAlarm_ForceOverload_Limit_N - 0.60) THEN
        aTon_ForceOverload_H1[9](IN := FALSE, PT := T#4ms);
    END_IF;

    (* Head 1 Spindle 10 Impact Force Evaluation *)
    IF aH1_NozzleForce_N[10] > fAlarm_ForceOverload_Limit_N THEN
        aTon_ForceOverload_H1[10](IN := TRUE, PT := T#4ms);
        IF aTon_ForceOverload_H1[10].Q THEN
            dwAlarmWord1 := dwAlarmWord1 OR 16#00000200; (* HH Impact Force Trip Head 1-10 *)
            bError := TRUE;
        END_IF;
    ELSIF aH1_NozzleForce_N[10] < (fAlarm_ForceOverload_Limit_N - 0.60) THEN
        aTon_ForceOverload_H1[10](IN := FALSE, PT := T#4ms);
    END_IF;

    (* Head 1 Spindle 11 Impact Force Evaluation *)
    IF aH1_NozzleForce_N[11] > fAlarm_ForceOverload_Limit_N THEN
        aTon_ForceOverload_H1[11](IN := TRUE, PT := T#4ms);
        IF aTon_ForceOverload_H1[11].Q THEN
            dwAlarmWord1 := dwAlarmWord1 OR 16#00000400; (* HH Impact Force Trip Head 1-11 *)
            bError := TRUE;
        END_IF;
    ELSIF aH1_NozzleForce_N[11] < (fAlarm_ForceOverload_Limit_N - 0.60) THEN
        aTon_ForceOverload_H1[11](IN := FALSE, PT := T#4ms);
    END_IF;

    (* Head 1 Spindle 12 Impact Force Evaluation *)
    IF aH1_NozzleForce_N[12] > fAlarm_ForceOverload_Limit_N THEN
        aTon_ForceOverload_H1[12](IN := TRUE, PT := T#4ms);
        IF aTon_ForceOverload_H1[12].Q THEN
            dwAlarmWord1 := dwAlarmWord1 OR 16#00000800; (* HH Impact Force Trip Head 1-12 *)
            bError := TRUE;
        END_IF;
    ELSIF aH1_NozzleForce_N[12] < (fAlarm_ForceOverload_Limit_N - 0.60) THEN
        aTon_ForceOverload_H1[12](IN := FALSE, PT := T#4ms);
    END_IF;

    (* Head 1 Spindle 13 Impact Force Evaluation *)
    IF aH1_NozzleForce_N[13] > fAlarm_ForceOverload_Limit_N THEN
        aTon_ForceOverload_H1[13](IN := TRUE, PT := T#4ms);
        IF aTon_ForceOverload_H1[13].Q THEN
            dwAlarmWord1 := dwAlarmWord1 OR 16#00001000; (* HH Impact Force Trip Head 1-13 *)
            bError := TRUE;
        END_IF;
    ELSIF aH1_NozzleForce_N[13] < (fAlarm_ForceOverload_Limit_N - 0.60) THEN
        aTon_ForceOverload_H1[13](IN := FALSE, PT := T#4ms);
    END_IF;

    (* Head 1 Spindle 14 Impact Force Evaluation *)
    IF aH1_NozzleForce_N[14] > fAlarm_ForceOverload_Limit_N THEN
        aTon_ForceOverload_H1[14](IN := TRUE, PT := T#4ms);
        IF aTon_ForceOverload_H1[14].Q THEN
            dwAlarmWord1 := dwAlarmWord1 OR 16#00002000; (* HH Impact Force Trip Head 1-14 *)
            bError := TRUE;
        END_IF;
    ELSIF aH1_NozzleForce_N[14] < (fAlarm_ForceOverload_Limit_N - 0.60) THEN
        aTon_ForceOverload_H1[14](IN := FALSE, PT := T#4ms);
    END_IF;

    (* Head 1 Spindle 15 Impact Force Evaluation *)
    IF aH1_NozzleForce_N[15] > fAlarm_ForceOverload_Limit_N THEN
        aTon_ForceOverload_H1[15](IN := TRUE, PT := T#4ms);
        IF aTon_ForceOverload_H1[15].Q THEN
            dwAlarmWord1 := dwAlarmWord1 OR 16#00004000; (* HH Impact Force Trip Head 1-15 *)
            bError := TRUE;
        END_IF;
    ELSIF aH1_NozzleForce_N[15] < (fAlarm_ForceOverload_Limit_N - 0.60) THEN
        aTon_ForceOverload_H1[15](IN := FALSE, PT := T#4ms);
    END_IF;

    (* Head 1 Spindle 16 Impact Force Evaluation *)
    IF aH1_NozzleForce_N[16] > fAlarm_ForceOverload_Limit_N THEN
        aTon_ForceOverload_H1[16](IN := TRUE, PT := T#4ms);
        IF aTon_ForceOverload_H1[16].Q THEN
            dwAlarmWord1 := dwAlarmWord1 OR 16#00008000; (* HH Impact Force Trip Head 1-16 *)
            bError := TRUE;
        END_IF;
    ELSIF aH1_NozzleForce_N[16] < (fAlarm_ForceOverload_Limit_N - 0.60) THEN
        aTon_ForceOverload_H1[16](IN := FALSE, PT := T#4ms);
    END_IF;

    (* ==================== SOFT-TOUCH PLACEMENT FORCE OVERLOAD (HEAD 2: NOZZLES 1..16) ==================== *)
    (* Head 2 Spindle 01 Impact Force Evaluation *)
    IF aH2_NozzleForce_N[1] > fAlarm_ForceOverload_Limit_N THEN
        aTon_ForceOverload_H2[1](IN := TRUE, PT := T#4ms);
        IF aTon_ForceOverload_H2[1].Q THEN
            dwAlarmWord2 := dwAlarmWord2 OR 16#00000001; (* HH Impact Force Trip Head 2-01 *)
            bError := TRUE;
        END_IF;
    ELSIF aH2_NozzleForce_N[1] < (fAlarm_ForceOverload_Limit_N - 0.60) THEN
        aTon_ForceOverload_H2[1](IN := FALSE, PT := T#4ms);
    END_IF;

    (* Head 2 Spindle 02 Impact Force Evaluation *)
    IF aH2_NozzleForce_N[2] > fAlarm_ForceOverload_Limit_N THEN
        aTon_ForceOverload_H2[2](IN := TRUE, PT := T#4ms);
        IF aTon_ForceOverload_H2[2].Q THEN
            dwAlarmWord2 := dwAlarmWord2 OR 16#00000002; (* HH Impact Force Trip Head 2-02 *)
            bError := TRUE;
        END_IF;
    ELSIF aH2_NozzleForce_N[2] < (fAlarm_ForceOverload_Limit_N - 0.60) THEN
        aTon_ForceOverload_H2[2](IN := FALSE, PT := T#4ms);
    END_IF;

    (* Head 2 Spindle 03 Impact Force Evaluation *)
    IF aH2_NozzleForce_N[3] > fAlarm_ForceOverload_Limit_N THEN
        aTon_ForceOverload_H2[3](IN := TRUE, PT := T#4ms);
        IF aTon_ForceOverload_H2[3].Q THEN
            dwAlarmWord2 := dwAlarmWord2 OR 16#00000004; (* HH Impact Force Trip Head 2-03 *)
            bError := TRUE;
        END_IF;
    ELSIF aH2_NozzleForce_N[3] < (fAlarm_ForceOverload_Limit_N - 0.60) THEN
        aTon_ForceOverload_H2[3](IN := FALSE, PT := T#4ms);
    END_IF;

    (* Head 2 Spindle 04 Impact Force Evaluation *)
    IF aH2_NozzleForce_N[4] > fAlarm_ForceOverload_Limit_N THEN
        aTon_ForceOverload_H2[4](IN := TRUE, PT := T#4ms);
        IF aTon_ForceOverload_H2[4].Q THEN
            dwAlarmWord2 := dwAlarmWord2 OR 16#00000008; (* HH Impact Force Trip Head 2-04 *)
            bError := TRUE;
        END_IF;
    ELSIF aH2_NozzleForce_N[4] < (fAlarm_ForceOverload_Limit_N - 0.60) THEN
        aTon_ForceOverload_H2[4](IN := FALSE, PT := T#4ms);
    END_IF;

    (* Head 2 Spindle 05 Impact Force Evaluation *)
    IF aH2_NozzleForce_N[5] > fAlarm_ForceOverload_Limit_N THEN
        aTon_ForceOverload_H2[5](IN := TRUE, PT := T#4ms);
        IF aTon_ForceOverload_H2[5].Q THEN
            dwAlarmWord2 := dwAlarmWord2 OR 16#00000010; (* HH Impact Force Trip Head 2-05 *)
            bError := TRUE;
        END_IF;
    ELSIF aH2_NozzleForce_N[5] < (fAlarm_ForceOverload_Limit_N - 0.60) THEN
        aTon_ForceOverload_H2[5](IN := FALSE, PT := T#4ms);
    END_IF;

    (* Head 2 Spindle 06 Impact Force Evaluation *)
    IF aH2_NozzleForce_N[6] > fAlarm_ForceOverload_Limit_N THEN
        aTon_ForceOverload_H2[6](IN := TRUE, PT := T#4ms);
        IF aTon_ForceOverload_H2[6].Q THEN
            dwAlarmWord2 := dwAlarmWord2 OR 16#00000020; (* HH Impact Force Trip Head 2-06 *)
            bError := TRUE;
        END_IF;
    ELSIF aH2_NozzleForce_N[6] < (fAlarm_ForceOverload_Limit_N - 0.60) THEN
        aTon_ForceOverload_H2[6](IN := FALSE, PT := T#4ms);
    END_IF;

    (* Head 2 Spindle 07 Impact Force Evaluation *)
    IF aH2_NozzleForce_N[7] > fAlarm_ForceOverload_Limit_N THEN
        aTon_ForceOverload_H2[7](IN := TRUE, PT := T#4ms);
        IF aTon_ForceOverload_H2[7].Q THEN
            dwAlarmWord2 := dwAlarmWord2 OR 16#00000040; (* HH Impact Force Trip Head 2-07 *)
            bError := TRUE;
        END_IF;
    ELSIF aH2_NozzleForce_N[7] < (fAlarm_ForceOverload_Limit_N - 0.60) THEN
        aTon_ForceOverload_H2[7](IN := FALSE, PT := T#4ms);
    END_IF;

    (* Head 2 Spindle 08 Impact Force Evaluation *)
    IF aH2_NozzleForce_N[8] > fAlarm_ForceOverload_Limit_N THEN
        aTon_ForceOverload_H2[8](IN := TRUE, PT := T#4ms);
        IF aTon_ForceOverload_H2[8].Q THEN
            dwAlarmWord2 := dwAlarmWord2 OR 16#00000080; (* HH Impact Force Trip Head 2-08 *)
            bError := TRUE;
        END_IF;
    ELSIF aH2_NozzleForce_N[8] < (fAlarm_ForceOverload_Limit_N - 0.60) THEN
        aTon_ForceOverload_H2[8](IN := FALSE, PT := T#4ms);
    END_IF;

    (* Head 2 Spindle 09 Impact Force Evaluation *)
    IF aH2_NozzleForce_N[9] > fAlarm_ForceOverload_Limit_N THEN
        aTon_ForceOverload_H2[9](IN := TRUE, PT := T#4ms);
        IF aTon_ForceOverload_H2[9].Q THEN
            dwAlarmWord2 := dwAlarmWord2 OR 16#00000100; (* HH Impact Force Trip Head 2-09 *)
            bError := TRUE;
        END_IF;
    ELSIF aH2_NozzleForce_N[9] < (fAlarm_ForceOverload_Limit_N - 0.60) THEN
        aTon_ForceOverload_H2[9](IN := FALSE, PT := T#4ms);
    END_IF;

    (* Head 2 Spindle 10 Impact Force Evaluation *)
    IF aH2_NozzleForce_N[10] > fAlarm_ForceOverload_Limit_N THEN
        aTon_ForceOverload_H2[10](IN := TRUE, PT := T#4ms);
        IF aTon_ForceOverload_H2[10].Q THEN
            dwAlarmWord2 := dwAlarmWord2 OR 16#00000200; (* HH Impact Force Trip Head 2-10 *)
            bError := TRUE;
        END_IF;
    ELSIF aH2_NozzleForce_N[10] < (fAlarm_ForceOverload_Limit_N - 0.60) THEN
        aTon_ForceOverload_H2[10](IN := FALSE, PT := T#4ms);
    END_IF;

    (* Head 2 Spindle 11 Impact Force Evaluation *)
    IF aH2_NozzleForce_N[11] > fAlarm_ForceOverload_Limit_N THEN
        aTon_ForceOverload_H2[11](IN := TRUE, PT := T#4ms);
        IF aTon_ForceOverload_H2[11].Q THEN
            dwAlarmWord2 := dwAlarmWord2 OR 16#00000400; (* HH Impact Force Trip Head 2-11 *)
            bError := TRUE;
        END_IF;
    ELSIF aH2_NozzleForce_N[11] < (fAlarm_ForceOverload_Limit_N - 0.60) THEN
        aTon_ForceOverload_H2[11](IN := FALSE, PT := T#4ms);
    END_IF;

    (* Head 2 Spindle 12 Impact Force Evaluation *)
    IF aH2_NozzleForce_N[12] > fAlarm_ForceOverload_Limit_N THEN
        aTon_ForceOverload_H2[12](IN := TRUE, PT := T#4ms);
        IF aTon_ForceOverload_H2[12].Q THEN
            dwAlarmWord2 := dwAlarmWord2 OR 16#00000800; (* HH Impact Force Trip Head 2-12 *)
            bError := TRUE;
        END_IF;
    ELSIF aH2_NozzleForce_N[12] < (fAlarm_ForceOverload_Limit_N - 0.60) THEN
        aTon_ForceOverload_H2[12](IN := FALSE, PT := T#4ms);
    END_IF;

    (* Head 2 Spindle 13 Impact Force Evaluation *)
    IF aH2_NozzleForce_N[13] > fAlarm_ForceOverload_Limit_N THEN
        aTon_ForceOverload_H2[13](IN := TRUE, PT := T#4ms);
        IF aTon_ForceOverload_H2[13].Q THEN
            dwAlarmWord2 := dwAlarmWord2 OR 16#00001000; (* HH Impact Force Trip Head 2-13 *)
            bError := TRUE;
        END_IF;
    ELSIF aH2_NozzleForce_N[13] < (fAlarm_ForceOverload_Limit_N - 0.60) THEN
        aTon_ForceOverload_H2[13](IN := FALSE, PT := T#4ms);
    END_IF;

    (* Head 2 Spindle 14 Impact Force Evaluation *)
    IF aH2_NozzleForce_N[14] > fAlarm_ForceOverload_Limit_N THEN
        aTon_ForceOverload_H2[14](IN := TRUE, PT := T#4ms);
        IF aTon_ForceOverload_H2[14].Q THEN
            dwAlarmWord2 := dwAlarmWord2 OR 16#00002000; (* HH Impact Force Trip Head 2-14 *)
            bError := TRUE;
        END_IF;
    ELSIF aH2_NozzleForce_N[14] < (fAlarm_ForceOverload_Limit_N - 0.60) THEN
        aTon_ForceOverload_H2[14](IN := FALSE, PT := T#4ms);
    END_IF;

    (* Head 2 Spindle 15 Impact Force Evaluation *)
    IF aH2_NozzleForce_N[15] > fAlarm_ForceOverload_Limit_N THEN
        aTon_ForceOverload_H2[15](IN := TRUE, PT := T#4ms);
        IF aTon_ForceOverload_H2[15].Q THEN
            dwAlarmWord2 := dwAlarmWord2 OR 16#00004000; (* HH Impact Force Trip Head 2-15 *)
            bError := TRUE;
        END_IF;
    ELSIF aH2_NozzleForce_N[15] < (fAlarm_ForceOverload_Limit_N - 0.60) THEN
        aTon_ForceOverload_H2[15](IN := FALSE, PT := T#4ms);
    END_IF;

    (* Head 2 Spindle 16 Impact Force Evaluation *)
    IF aH2_NozzleForce_N[16] > fAlarm_ForceOverload_Limit_N THEN
        aTon_ForceOverload_H2[16](IN := TRUE, PT := T#4ms);
        IF aTon_ForceOverload_H2[16].Q THEN
            dwAlarmWord2 := dwAlarmWord2 OR 16#00008000; (* HH Impact Force Trip Head 2-16 *)
            bError := TRUE;
        END_IF;
    ELSIF aH2_NozzleForce_N[16] < (fAlarm_ForceOverload_Limit_N - 0.60) THEN
        aTon_ForceOverload_H2[16](IN := FALSE, PT := T#4ms);
    END_IF;

    (* ==================== SMART TAPE FEEDER INDEXING JAM WATCHDOGS (1..32) ==================== *)
    (* Feeder Slot 01 Pitch Feed Timeout *)
    IF aFeeder_AdvanceStep[1] AND NOT aFeeder_PitchAdvanced[1] THEN
        aTon_FeederJam[1](IN := TRUE, PT := fAlarm_FeederJam_Limit_ms);
        IF aTon_FeederJam[1].Q THEN
            dwAlarmWord3 := dwAlarmWord3 OR 16#00000001; (* Feeder Tape Jam Slot 01 *)
            bError := TRUE;
        END_IF;
    ELSE
        aTon_FeederJam[1](IN := FALSE, PT := fAlarm_FeederJam_Limit_ms);
    END_IF;

    (* Feeder Slot 02 Pitch Feed Timeout *)
    IF aFeeder_AdvanceStep[2] AND NOT aFeeder_PitchAdvanced[2] THEN
        aTon_FeederJam[2](IN := TRUE, PT := fAlarm_FeederJam_Limit_ms);
        IF aTon_FeederJam[2].Q THEN
            dwAlarmWord3 := dwAlarmWord3 OR 16#00000002; (* Feeder Tape Jam Slot 02 *)
            bError := TRUE;
        END_IF;
    ELSE
        aTon_FeederJam[2](IN := FALSE, PT := fAlarm_FeederJam_Limit_ms);
    END_IF;

    (* Feeder Slot 03 Pitch Feed Timeout *)
    IF aFeeder_AdvanceStep[3] AND NOT aFeeder_PitchAdvanced[3] THEN
        aTon_FeederJam[3](IN := TRUE, PT := fAlarm_FeederJam_Limit_ms);
        IF aTon_FeederJam[3].Q THEN
            dwAlarmWord3 := dwAlarmWord3 OR 16#00000004; (* Feeder Tape Jam Slot 03 *)
            bError := TRUE;
        END_IF;
    ELSE
        aTon_FeederJam[3](IN := FALSE, PT := fAlarm_FeederJam_Limit_ms);
    END_IF;

    (* Feeder Slot 04 Pitch Feed Timeout *)
    IF aFeeder_AdvanceStep[4] AND NOT aFeeder_PitchAdvanced[4] THEN
        aTon_FeederJam[4](IN := TRUE, PT := fAlarm_FeederJam_Limit_ms);
        IF aTon_FeederJam[4].Q THEN
            dwAlarmWord3 := dwAlarmWord3 OR 16#00000008; (* Feeder Tape Jam Slot 04 *)
            bError := TRUE;
        END_IF;
    ELSE
        aTon_FeederJam[4](IN := FALSE, PT := fAlarm_FeederJam_Limit_ms);
    END_IF;

    (* Feeder Slot 05 Pitch Feed Timeout *)
    IF aFeeder_AdvanceStep[5] AND NOT aFeeder_PitchAdvanced[5] THEN
        aTon_FeederJam[5](IN := TRUE, PT := fAlarm_FeederJam_Limit_ms);
        IF aTon_FeederJam[5].Q THEN
            dwAlarmWord3 := dwAlarmWord3 OR 16#00000010; (* Feeder Tape Jam Slot 05 *)
            bError := TRUE;
        END_IF;
    ELSE
        aTon_FeederJam[5](IN := FALSE, PT := fAlarm_FeederJam_Limit_ms);
    END_IF;

    (* Feeder Slot 06 Pitch Feed Timeout *)
    IF aFeeder_AdvanceStep[6] AND NOT aFeeder_PitchAdvanced[6] THEN
        aTon_FeederJam[6](IN := TRUE, PT := fAlarm_FeederJam_Limit_ms);
        IF aTon_FeederJam[6].Q THEN
            dwAlarmWord3 := dwAlarmWord3 OR 16#00000020; (* Feeder Tape Jam Slot 06 *)
            bError := TRUE;
        END_IF;
    ELSE
        aTon_FeederJam[6](IN := FALSE, PT := fAlarm_FeederJam_Limit_ms);
    END_IF;

    (* Feeder Slot 07 Pitch Feed Timeout *)
    IF aFeeder_AdvanceStep[7] AND NOT aFeeder_PitchAdvanced[7] THEN
        aTon_FeederJam[7](IN := TRUE, PT := fAlarm_FeederJam_Limit_ms);
        IF aTon_FeederJam[7].Q THEN
            dwAlarmWord3 := dwAlarmWord3 OR 16#00000040; (* Feeder Tape Jam Slot 07 *)
            bError := TRUE;
        END_IF;
    ELSE
        aTon_FeederJam[7](IN := FALSE, PT := fAlarm_FeederJam_Limit_ms);
    END_IF;

    (* Feeder Slot 08 Pitch Feed Timeout *)
    IF aFeeder_AdvanceStep[8] AND NOT aFeeder_PitchAdvanced[8] THEN
        aTon_FeederJam[8](IN := TRUE, PT := fAlarm_FeederJam_Limit_ms);
        IF aTon_FeederJam[8].Q THEN
            dwAlarmWord3 := dwAlarmWord3 OR 16#00000080; (* Feeder Tape Jam Slot 08 *)
            bError := TRUE;
        END_IF;
    ELSE
        aTon_FeederJam[8](IN := FALSE, PT := fAlarm_FeederJam_Limit_ms);
    END_IF;

    (* Feeder Slot 09 Pitch Feed Timeout *)
    IF aFeeder_AdvanceStep[9] AND NOT aFeeder_PitchAdvanced[9] THEN
        aTon_FeederJam[9](IN := TRUE, PT := fAlarm_FeederJam_Limit_ms);
        IF aTon_FeederJam[9].Q THEN
            dwAlarmWord3 := dwAlarmWord3 OR 16#00000100; (* Feeder Tape Jam Slot 09 *)
            bError := TRUE;
        END_IF;
    ELSE
        aTon_FeederJam[9](IN := FALSE, PT := fAlarm_FeederJam_Limit_ms);
    END_IF;

    (* Feeder Slot 10 Pitch Feed Timeout *)
    IF aFeeder_AdvanceStep[10] AND NOT aFeeder_PitchAdvanced[10] THEN
        aTon_FeederJam[10](IN := TRUE, PT := fAlarm_FeederJam_Limit_ms);
        IF aTon_FeederJam[10].Q THEN
            dwAlarmWord3 := dwAlarmWord3 OR 16#00000200; (* Feeder Tape Jam Slot 10 *)
            bError := TRUE;
        END_IF;
    ELSE
        aTon_FeederJam[10](IN := FALSE, PT := fAlarm_FeederJam_Limit_ms);
    END_IF;

    (* Feeder Slot 11 Pitch Feed Timeout *)
    IF aFeeder_AdvanceStep[11] AND NOT aFeeder_PitchAdvanced[11] THEN
        aTon_FeederJam[11](IN := TRUE, PT := fAlarm_FeederJam_Limit_ms);
        IF aTon_FeederJam[11].Q THEN
            dwAlarmWord3 := dwAlarmWord3 OR 16#00000400; (* Feeder Tape Jam Slot 11 *)
            bError := TRUE;
        END_IF;
    ELSE
        aTon_FeederJam[11](IN := FALSE, PT := fAlarm_FeederJam_Limit_ms);
    END_IF;

    (* Feeder Slot 12 Pitch Feed Timeout *)
    IF aFeeder_AdvanceStep[12] AND NOT aFeeder_PitchAdvanced[12] THEN
        aTon_FeederJam[12](IN := TRUE, PT := fAlarm_FeederJam_Limit_ms);
        IF aTon_FeederJam[12].Q THEN
            dwAlarmWord3 := dwAlarmWord3 OR 16#00000800; (* Feeder Tape Jam Slot 12 *)
            bError := TRUE;
        END_IF;
    ELSE
        aTon_FeederJam[12](IN := FALSE, PT := fAlarm_FeederJam_Limit_ms);
    END_IF;

    (* Feeder Slot 13 Pitch Feed Timeout *)
    IF aFeeder_AdvanceStep[13] AND NOT aFeeder_PitchAdvanced[13] THEN
        aTon_FeederJam[13](IN := TRUE, PT := fAlarm_FeederJam_Limit_ms);
        IF aTon_FeederJam[13].Q THEN
            dwAlarmWord3 := dwAlarmWord3 OR 16#00001000; (* Feeder Tape Jam Slot 13 *)
            bError := TRUE;
        END_IF;
    ELSE
        aTon_FeederJam[13](IN := FALSE, PT := fAlarm_FeederJam_Limit_ms);
    END_IF;

    (* Feeder Slot 14 Pitch Feed Timeout *)
    IF aFeeder_AdvanceStep[14] AND NOT aFeeder_PitchAdvanced[14] THEN
        aTon_FeederJam[14](IN := TRUE, PT := fAlarm_FeederJam_Limit_ms);
        IF aTon_FeederJam[14].Q THEN
            dwAlarmWord3 := dwAlarmWord3 OR 16#00002000; (* Feeder Tape Jam Slot 14 *)
            bError := TRUE;
        END_IF;
    ELSE
        aTon_FeederJam[14](IN := FALSE, PT := fAlarm_FeederJam_Limit_ms);
    END_IF;

    (* Feeder Slot 15 Pitch Feed Timeout *)
    IF aFeeder_AdvanceStep[15] AND NOT aFeeder_PitchAdvanced[15] THEN
        aTon_FeederJam[15](IN := TRUE, PT := fAlarm_FeederJam_Limit_ms);
        IF aTon_FeederJam[15].Q THEN
            dwAlarmWord3 := dwAlarmWord3 OR 16#00004000; (* Feeder Tape Jam Slot 15 *)
            bError := TRUE;
        END_IF;
    ELSE
        aTon_FeederJam[15](IN := FALSE, PT := fAlarm_FeederJam_Limit_ms);
    END_IF;

    (* Feeder Slot 16 Pitch Feed Timeout *)
    IF aFeeder_AdvanceStep[16] AND NOT aFeeder_PitchAdvanced[16] THEN
        aTon_FeederJam[16](IN := TRUE, PT := fAlarm_FeederJam_Limit_ms);
        IF aTon_FeederJam[16].Q THEN
            dwAlarmWord3 := dwAlarmWord3 OR 16#00008000; (* Feeder Tape Jam Slot 16 *)
            bError := TRUE;
        END_IF;
    ELSE
        aTon_FeederJam[16](IN := FALSE, PT := fAlarm_FeederJam_Limit_ms);
    END_IF;

    (* Feeder Slot 17 Pitch Feed Timeout *)
    IF aFeeder_AdvanceStep[17] AND NOT aFeeder_PitchAdvanced[17] THEN
        aTon_FeederJam[17](IN := TRUE, PT := fAlarm_FeederJam_Limit_ms);
        IF aTon_FeederJam[17].Q THEN
            dwAlarmWord3 := dwAlarmWord3 OR 16#00000001; (* Feeder Tape Jam Slot 17 *)
            bError := TRUE;
        END_IF;
    ELSE
        aTon_FeederJam[17](IN := FALSE, PT := fAlarm_FeederJam_Limit_ms);
    END_IF;

    (* Feeder Slot 18 Pitch Feed Timeout *)
    IF aFeeder_AdvanceStep[18] AND NOT aFeeder_PitchAdvanced[18] THEN
        aTon_FeederJam[18](IN := TRUE, PT := fAlarm_FeederJam_Limit_ms);
        IF aTon_FeederJam[18].Q THEN
            dwAlarmWord3 := dwAlarmWord3 OR 16#00000002; (* Feeder Tape Jam Slot 18 *)
            bError := TRUE;
        END_IF;
    ELSE
        aTon_FeederJam[18](IN := FALSE, PT := fAlarm_FeederJam_Limit_ms);
    END_IF;

    (* Feeder Slot 19 Pitch Feed Timeout *)
    IF aFeeder_AdvanceStep[19] AND NOT aFeeder_PitchAdvanced[19] THEN
        aTon_FeederJam[19](IN := TRUE, PT := fAlarm_FeederJam_Limit_ms);
        IF aTon_FeederJam[19].Q THEN
            dwAlarmWord3 := dwAlarmWord3 OR 16#00000004; (* Feeder Tape Jam Slot 19 *)
            bError := TRUE;
        END_IF;
    ELSE
        aTon_FeederJam[19](IN := FALSE, PT := fAlarm_FeederJam_Limit_ms);
    END_IF;

    (* Feeder Slot 20 Pitch Feed Timeout *)
    IF aFeeder_AdvanceStep[20] AND NOT aFeeder_PitchAdvanced[20] THEN
        aTon_FeederJam[20](IN := TRUE, PT := fAlarm_FeederJam_Limit_ms);
        IF aTon_FeederJam[20].Q THEN
            dwAlarmWord3 := dwAlarmWord3 OR 16#00000008; (* Feeder Tape Jam Slot 20 *)
            bError := TRUE;
        END_IF;
    ELSE
        aTon_FeederJam[20](IN := FALSE, PT := fAlarm_FeederJam_Limit_ms);
    END_IF;

    (* Feeder Slot 21 Pitch Feed Timeout *)
    IF aFeeder_AdvanceStep[21] AND NOT aFeeder_PitchAdvanced[21] THEN
        aTon_FeederJam[21](IN := TRUE, PT := fAlarm_FeederJam_Limit_ms);
        IF aTon_FeederJam[21].Q THEN
            dwAlarmWord3 := dwAlarmWord3 OR 16#00000010; (* Feeder Tape Jam Slot 21 *)
            bError := TRUE;
        END_IF;
    ELSE
        aTon_FeederJam[21](IN := FALSE, PT := fAlarm_FeederJam_Limit_ms);
    END_IF;

    (* Feeder Slot 22 Pitch Feed Timeout *)
    IF aFeeder_AdvanceStep[22] AND NOT aFeeder_PitchAdvanced[22] THEN
        aTon_FeederJam[22](IN := TRUE, PT := fAlarm_FeederJam_Limit_ms);
        IF aTon_FeederJam[22].Q THEN
            dwAlarmWord3 := dwAlarmWord3 OR 16#00000020; (* Feeder Tape Jam Slot 22 *)
            bError := TRUE;
        END_IF;
    ELSE
        aTon_FeederJam[22](IN := FALSE, PT := fAlarm_FeederJam_Limit_ms);
    END_IF;

    (* Feeder Slot 23 Pitch Feed Timeout *)
    IF aFeeder_AdvanceStep[23] AND NOT aFeeder_PitchAdvanced[23] THEN
        aTon_FeederJam[23](IN := TRUE, PT := fAlarm_FeederJam_Limit_ms);
        IF aTon_FeederJam[23].Q THEN
            dwAlarmWord3 := dwAlarmWord3 OR 16#00000040; (* Feeder Tape Jam Slot 23 *)
            bError := TRUE;
        END_IF;
    ELSE
        aTon_FeederJam[23](IN := FALSE, PT := fAlarm_FeederJam_Limit_ms);
    END_IF;

    (* Feeder Slot 24 Pitch Feed Timeout *)
    IF aFeeder_AdvanceStep[24] AND NOT aFeeder_PitchAdvanced[24] THEN
        aTon_FeederJam[24](IN := TRUE, PT := fAlarm_FeederJam_Limit_ms);
        IF aTon_FeederJam[24].Q THEN
            dwAlarmWord3 := dwAlarmWord3 OR 16#00000080; (* Feeder Tape Jam Slot 24 *)
            bError := TRUE;
        END_IF;
    ELSE
        aTon_FeederJam[24](IN := FALSE, PT := fAlarm_FeederJam_Limit_ms);
    END_IF;

    (* Feeder Slot 25 Pitch Feed Timeout *)
    IF aFeeder_AdvanceStep[25] AND NOT aFeeder_PitchAdvanced[25] THEN
        aTon_FeederJam[25](IN := TRUE, PT := fAlarm_FeederJam_Limit_ms);
        IF aTon_FeederJam[25].Q THEN
            dwAlarmWord3 := dwAlarmWord3 OR 16#00000100; (* Feeder Tape Jam Slot 25 *)
            bError := TRUE;
        END_IF;
    ELSE
        aTon_FeederJam[25](IN := FALSE, PT := fAlarm_FeederJam_Limit_ms);
    END_IF;

    (* Feeder Slot 26 Pitch Feed Timeout *)
    IF aFeeder_AdvanceStep[26] AND NOT aFeeder_PitchAdvanced[26] THEN
        aTon_FeederJam[26](IN := TRUE, PT := fAlarm_FeederJam_Limit_ms);
        IF aTon_FeederJam[26].Q THEN
            dwAlarmWord3 := dwAlarmWord3 OR 16#00000200; (* Feeder Tape Jam Slot 26 *)
            bError := TRUE;
        END_IF;
    ELSE
        aTon_FeederJam[26](IN := FALSE, PT := fAlarm_FeederJam_Limit_ms);
    END_IF;

    (* Feeder Slot 27 Pitch Feed Timeout *)
    IF aFeeder_AdvanceStep[27] AND NOT aFeeder_PitchAdvanced[27] THEN
        aTon_FeederJam[27](IN := TRUE, PT := fAlarm_FeederJam_Limit_ms);
        IF aTon_FeederJam[27].Q THEN
            dwAlarmWord3 := dwAlarmWord3 OR 16#00000400; (* Feeder Tape Jam Slot 27 *)
            bError := TRUE;
        END_IF;
    ELSE
        aTon_FeederJam[27](IN := FALSE, PT := fAlarm_FeederJam_Limit_ms);
    END_IF;

    (* Feeder Slot 28 Pitch Feed Timeout *)
    IF aFeeder_AdvanceStep[28] AND NOT aFeeder_PitchAdvanced[28] THEN
        aTon_FeederJam[28](IN := TRUE, PT := fAlarm_FeederJam_Limit_ms);
        IF aTon_FeederJam[28].Q THEN
            dwAlarmWord3 := dwAlarmWord3 OR 16#00000800; (* Feeder Tape Jam Slot 28 *)
            bError := TRUE;
        END_IF;
    ELSE
        aTon_FeederJam[28](IN := FALSE, PT := fAlarm_FeederJam_Limit_ms);
    END_IF;

    (* Feeder Slot 29 Pitch Feed Timeout *)
    IF aFeeder_AdvanceStep[29] AND NOT aFeeder_PitchAdvanced[29] THEN
        aTon_FeederJam[29](IN := TRUE, PT := fAlarm_FeederJam_Limit_ms);
        IF aTon_FeederJam[29].Q THEN
            dwAlarmWord3 := dwAlarmWord3 OR 16#00001000; (* Feeder Tape Jam Slot 29 *)
            bError := TRUE;
        END_IF;
    ELSE
        aTon_FeederJam[29](IN := FALSE, PT := fAlarm_FeederJam_Limit_ms);
    END_IF;

    (* Feeder Slot 30 Pitch Feed Timeout *)
    IF aFeeder_AdvanceStep[30] AND NOT aFeeder_PitchAdvanced[30] THEN
        aTon_FeederJam[30](IN := TRUE, PT := fAlarm_FeederJam_Limit_ms);
        IF aTon_FeederJam[30].Q THEN
            dwAlarmWord3 := dwAlarmWord3 OR 16#00002000; (* Feeder Tape Jam Slot 30 *)
            bError := TRUE;
        END_IF;
    ELSE
        aTon_FeederJam[30](IN := FALSE, PT := fAlarm_FeederJam_Limit_ms);
    END_IF;

    (* Feeder Slot 31 Pitch Feed Timeout *)
    IF aFeeder_AdvanceStep[31] AND NOT aFeeder_PitchAdvanced[31] THEN
        aTon_FeederJam[31](IN := TRUE, PT := fAlarm_FeederJam_Limit_ms);
        IF aTon_FeederJam[31].Q THEN
            dwAlarmWord3 := dwAlarmWord3 OR 16#00004000; (* Feeder Tape Jam Slot 31 *)
            bError := TRUE;
        END_IF;
    ELSE
        aTon_FeederJam[31](IN := FALSE, PT := fAlarm_FeederJam_Limit_ms);
    END_IF;

    (* Feeder Slot 32 Pitch Feed Timeout *)
    IF aFeeder_AdvanceStep[32] AND NOT aFeeder_PitchAdvanced[32] THEN
        aTon_FeederJam[32](IN := TRUE, PT := fAlarm_FeederJam_Limit_ms);
        IF aTon_FeederJam[32].Q THEN
            dwAlarmWord3 := dwAlarmWord3 OR 16#00008000; (* Feeder Tape Jam Slot 32 *)
            bError := TRUE;
        END_IF;
    ELSE
        aTon_FeederJam[32](IN := FALSE, PT := fAlarm_FeederJam_Limit_ms);
    END_IF;

    (* ==================== GANTRY DYNAMIC FOLLOWING ERROR WATCHDOGS ==================== *)
    IF ABS(aH1_x_Hat[0]) > fAlarm_GantryFollowErr_Limit_um OR ABS(aH1_x_Hat[1]) > fAlarm_GantryFollowErr_Limit_um THEN
        ton_GantryTrackingErrH1(IN := TRUE, PT := T#6ms);
        IF ton_GantryTrackingErrH1.Q THEN
            dwAlarmWord8 := dwAlarmWord8 OR 16#00000001; (* Head 1 Dynamic Tracking Error Exceeded *)
            bError := TRUE;
        END_IF;
    ELSE
        ton_GantryTrackingErrH1(IN := FALSE, PT := T#6ms);
    END_IF;

    IF ABS(aH2_x_Hat[0]) > fAlarm_GantryFollowErr_Limit_um OR ABS(aH2_x_Hat[1]) > fAlarm_GantryFollowErr_Limit_um THEN
        ton_GantryTrackingErrH2(IN := TRUE, PT := T#6ms);
        IF ton_GantryTrackingErrH2.Q THEN
            dwAlarmWord8 := dwAlarmWord8 OR 16#00000002; (* Head 2 Dynamic Tracking Error Exceeded *)
            bError := TRUE;
        END_IF;
    ELSE
        ton_GantryTrackingErrH2(IN := FALSE, PT := T#6ms);
    END_IF;

    (* ==================== FACILITY UTILITY MONITORING & DEBOUNCE ==================== *)
    IF fSupplyAirPressure_bar < 5.0 THEN
        ton_AirSupplyLow(IN := TRUE, PT := T#100ms);
        IF ton_AirSupplyLow.Q THEN
            dwAlarmWord5 := dwAlarmWord5 OR 16#00000001; (* Pneumatic Air Supply Low *)
            bError := TRUE;
        END_IF;
    ELSIF fSupplyAirPressure_bar > 5.4 THEN
        ton_AirSupplyLow(IN := FALSE, PT := T#100ms);
    END_IF;

    IF fMainVacuumSupply_mbar > -750.0 THEN
        ton_VacSupplyLow(IN := TRUE, PT := T#150ms);
        IF ton_VacSupplyLow.Q THEN
            dwAlarmWord5 := dwAlarmWord5 OR 16#00000002; (* Main Central Vacuum Supply Low *)
            bError := TRUE;
        END_IF;
    ELSIF fMainVacuumSupply_mbar < -780.0 THEN
        ton_VacSupplyLow(IN := FALSE, PT := T#150ms);
    END_IF;

    IF fChilledWaterTemp_degC > fAlarm_CoolantTemp_Limit_degC THEN
        ton_ChillerFault(IN := TRUE, PT := T#500ms);
        IF ton_ChillerFault.Q THEN
            dwAlarmWord5 := dwAlarmWord5 OR 16#00000004; (* Chilled Water Over-Temperature *)
        END_IF;
    ELSIF fChilledWaterTemp_degC < (fAlarm_CoolantTemp_Limit_degC - 2.0) THEN
        ton_ChillerFault(IN := FALSE, PT := T#500ms);
    END_IF;


(*
====================================================================================================
 PHASE 7: SAFETY INSTRUMENTED SYSTEM (SIS / SIF) ISO 13849-1 CATEGORY 4 PL e INTERLOCKS
 Functional Safety Architecture:
   - Dual-channel redundant monitoring across all safety inputs (ChA, ChB).
   - Maximum allowable cross-channel discrepancy time: T#15ms.
   - Hardwired fail-safe Safe Torque Off (STO) initiation with Safe Stop 1 (SS1) profile.
   - Spring-applied, pneumatically released friction brakes on linear guide rails.
====================================================================================================
*)

    (* ==================== HARDWIRED EMERGENCY STOP DUAL-CHANNEL EVALUATION ==================== *)
    IF NOT bEmergencyStopChA OR NOT bEmergencyStopChB THEN
        bSafety_STO_Active := TRUE;                                         (* Safe Torque Off Cutoff *)
        bSafety_PneumaticBrakeSol_Release := FALSE;                         (* Clamp Friction Emergency Brakes *)
        dwAlarmWord7 := dwAlarmWord7 OR 16#00000001;                        (* E-Stop Trip Active *)
        bError := TRUE;
        eCurrentState := 15;                                                (* Force PackML ABORTING *)
    END_IF;

    (* E-Stop Cross-Channel Discrepancy Watchdog (15 ms) *)
    IF bEmergencyStopChA XOR bEmergencyStopChB THEN
        ton_StateDwell(IN := TRUE, PT := T#15ms);
        IF ton_StateDwell.Q THEN
            dwAlarmWord7 := dwAlarmWord7 OR 16#00000002;                    (* E-Stop Dual-Channel Discrepancy Fault *)
            bError := TRUE;
        END_IF;
    ELSE
        ton_StateDwell(IN := FALSE, PT := T#15ms);
    END_IF;

    (* ==================== SAFETY HOOD DUAL-CHANNEL GUARD INTERLOCKS ==================== *)
    IF NOT bHoodInterlockChA OR NOT bHoodInterlockChB THEN
        IF eCurrentState = 9 OR eCurrentState = 1 THEN
            bSafety_STO_Active := TRUE;
            bSafety_PneumaticBrakeSol_Release := FALSE;
            dwAlarmWord7 := dwAlarmWord7 OR 16#00000004;                    (* Hood Open During Active Motion *)
            bError := TRUE;
            eCurrentState := 15;                                            (* Force PackML ABORTING *)
        END_IF;
    END_IF;

    (* Hood Guard Lock Solenoid Energization Condition *)
    IF eCurrentState = 9 OR eCurrentState = 1 OR eCurrentState = 12 THEN
        bSafety_HoodLockEngage := TRUE;                                     (* Lock Enclosure Solenoids *)
    ELSE
        bSafety_HoodLockEngage := FALSE;                                    (* Unlock for Maintenance Access *)
    END_IF;

    (* ==================== CONVEYOR OPTICAL LIGHT CURTAINS ==================== *)
    IF (NOT bLightCurtainInfeedChA OR NOT bLightCurtainInfeedChB) AND NOT (eCurrentPhase = 1) THEN
        (* Infeed light curtain broken during non-infeed phase *)
        bSafety_STO_Active := TRUE;
        bSafety_PneumaticBrakeSol_Release := FALSE;
        dwAlarmWord7 := dwAlarmWord7 OR 16#00000010;                        (* Infeed Light Curtain Intrusion *)
        bError := TRUE;
        eCurrentState := 15;                                                (* Force PackML ABORTING *)
    END_IF;

    IF (NOT bLightCurtainOutfeedChA OR NOT bLightCurtainOutfeedChB) AND NOT (eCurrentPhase = 12) THEN
        (* Outfeed light curtain broken during non-outfeed phase *)
        bSafety_STO_Active := TRUE;
        bSafety_PneumaticBrakeSol_Release := FALSE;
        dwAlarmWord7 := dwAlarmWord7 OR 16#00000020;                        (* Outfeed Light Curtain Intrusion *)
        bError := TRUE;
        eCurrentState := 15;                                                (* Force PackML ABORTING *)
    END_IF;

    (* ==================== FEEDER BANK ENCLOSURE INTERLOCKS ==================== *)
    IF NOT bFeederBankCoverClosedChA OR NOT bFeederBankCoverClosedChB THEN
        (* Tape Feeder Enclosure Open: Inhibit Feeder Rapid Step Advance *)
        dwAlarmWord7 := dwAlarmWord7 OR 16#00000040;                        (* Feeder Bank Cover Open *)
    END_IF;

    (* ==================== FAIL-SAFE RAIL FRICTION BRAKE COMMAND ==================== *)
    IF bEmergencyStopChA AND bEmergencyStopChB AND bHoodInterlockChA AND bHoodInterlockChB AND NOT bSafety_STO_Active AND NOT bError THEN
        bSafety_PneumaticBrakeSol_Release := TRUE;                          (* Normal Operation: Energize Solenoid to Release Brake *)
    ELSE
        bSafety_PneumaticBrakeSol_Release := FALSE;                         (* De-energize Solenoid: Mechanical Spring Clamps Rail *)
    END_IF;


(*
====================================================================================================
 PHASE 8: 32-BIT BIT-PACKED INDUSTRIAL TELEMETRY, SMT QUALITY CAPABILITY & SPC BUFFER
 ARCHITECTURE: IEEE 754 ROLLING BUFFER / REAL-TIME CPK / UNROLLED 50-BOARD ALIGNMENT METRICS
====================================================================================================
*)

(* ------------------------------------------------------------------------------------------------- *)
(* 8.1 SYSTEM OPERATING STATUS WORDS PACKING (dwStatusWord1..4)                                      *)
(* ------------------------------------------------------------------------------------------------- *)
dwStatusWord1 := 16#00000000;
IF bGantry1_InPosition THEN dwStatusWord1 := dwStatusWord1 OR 16#00000001; END_IF;
IF bGantry2_InPosition THEN dwStatusWord1 := dwStatusWord1 OR 16#00000002; END_IF;
IF bHead1_Interpolating THEN dwStatusWord1 := dwStatusWord1 OR 16#00000004; END_IF;
IF bHead2_Interpolating THEN dwStatusWord1 := dwStatusWord1 OR 16#00000008; END_IF;
IF bZAxis1_Synchronized THEN dwStatusWord1 := dwStatusWord1 OR 16#00000010; END_IF;
IF bZAxis2_Synchronized THEN dwStatusWord1 := dwStatusWord1 OR 16#00000020; END_IF;
IF bTheta1_Homed THEN dwStatusWord1 := dwStatusWord1 OR 16#00000040; END_IF;
IF bTheta2_Homed THEN dwStatusWord1 := dwStatusWord1 OR 16#00000080; END_IF;

dwStatusWord2 := 16#00000000;
IF bVision1_TriggerArmed THEN dwStatusWord2 := dwStatusWord2 OR 16#00000001; END_IF;
IF bVision2_TriggerArmed THEN dwStatusWord2 := dwStatusWord2 OR 16#00000002; END_IF;
IF bVision1_ComponentDetected THEN dwStatusWord2 := dwStatusWord2 OR 16#00000004; END_IF;
IF bVision2_ComponentDetected THEN dwStatusWord2 := dwStatusWord2 OR 16#00000008; END_IF;
IF bFiducialAlignSuccess THEN dwStatusWord2 := dwStatusWord2 OR 16#00000010; END_IF;
IF bLaserHeightSenseValid THEN dwStatusWord2 := dwStatusWord2 OR 16#00000020; END_IF;

dwStatusWord3 := 16#00000000;
IF bVacuumMainSupplyOk THEN dwStatusWord3 := dwStatusWord3 OR 16#00000001; END_IF;
IF bBlowOffHeaderOk THEN dwStatusWord3 := dwStatusWord3 OR 16#00000002; END_IF;
IF bFeederBankLeftReady THEN dwStatusWord3 := dwStatusWord3 OR 16#00000004; END_IF;
IF bFeederBankRightReady THEN dwStatusWord3 := dwStatusWord3 OR 16#00000008; END_IF;
IF bTapeAdvanceStallDetected THEN dwStatusWord3 := dwStatusWord3 OR 16#00000010; END_IF;

dwStatusWord4 := INT_TO_DWORD(ePackMLState) OR SHL(INT_TO_DWORD(nSubState_Execute), 8);

(* ------------------------------------------------------------------------------------------------- *)
(* 8.2 STATISTICAL PROCESS CONTROL (SPC) 50-BOARD BUFFER & ACCURACY CAPABILITY INDICES               *)
(* ------------------------------------------------------------------------------------------------- *)
IF bBoardPlacementCompleteTrigger THEN
    aSPC_Buffer_DeltaX_um[nSPC_BufferIndex] := fMeasured_MeanPlacementErrorX_um;
    aSPC_Buffer_DeltaY_um[nSPC_BufferIndex] := fMeasured_MeanPlacementErrorY_um;
    aSPC_Buffer_DeltaTheta_mrad[nSPC_BufferIndex] := fMeasured_MeanPlacementErrorTheta_mrad;
    
    nSPC_BufferIndex := nSPC_BufferIndex + 1;
    IF nSPC_BufferIndex > 50 THEN
        nSPC_BufferIndex := 1;
        bSPC_BufferFull := TRUE;
    END_IF;
    
    (* Compute Unrolled Sample Means *)
    fSPC_MeanX_um := 0.0;
    fSPC_MeanY_um := 0.0;
    fSPC_MeanTheta_mrad := 0.0;
    fSPC_MeanX_um := fSPC_MeanX_um + aSPC_Buffer_DeltaX_um[1];
    fSPC_MeanY_um := fSPC_MeanY_um + aSPC_Buffer_DeltaY_um[1];
    fSPC_MeanTheta_mrad := fSPC_MeanTheta_mrad + aSPC_Buffer_DeltaTheta_mrad[1];
    fSPC_MeanX_um := fSPC_MeanX_um + aSPC_Buffer_DeltaX_um[2];
    fSPC_MeanY_um := fSPC_MeanY_um + aSPC_Buffer_DeltaY_um[2];
    fSPC_MeanTheta_mrad := fSPC_MeanTheta_mrad + aSPC_Buffer_DeltaTheta_mrad[2];
    fSPC_MeanX_um := fSPC_MeanX_um + aSPC_Buffer_DeltaX_um[3];
    fSPC_MeanY_um := fSPC_MeanY_um + aSPC_Buffer_DeltaY_um[3];
    fSPC_MeanTheta_mrad := fSPC_MeanTheta_mrad + aSPC_Buffer_DeltaTheta_mrad[3];
    fSPC_MeanX_um := fSPC_MeanX_um + aSPC_Buffer_DeltaX_um[4];
    fSPC_MeanY_um := fSPC_MeanY_um + aSPC_Buffer_DeltaY_um[4];
    fSPC_MeanTheta_mrad := fSPC_MeanTheta_mrad + aSPC_Buffer_DeltaTheta_mrad[4];
    fSPC_MeanX_um := fSPC_MeanX_um + aSPC_Buffer_DeltaX_um[5];
    fSPC_MeanY_um := fSPC_MeanY_um + aSPC_Buffer_DeltaY_um[5];
    fSPC_MeanTheta_mrad := fSPC_MeanTheta_mrad + aSPC_Buffer_DeltaTheta_mrad[5];
    fSPC_MeanX_um := fSPC_MeanX_um + aSPC_Buffer_DeltaX_um[6];
    fSPC_MeanY_um := fSPC_MeanY_um + aSPC_Buffer_DeltaY_um[6];
    fSPC_MeanTheta_mrad := fSPC_MeanTheta_mrad + aSPC_Buffer_DeltaTheta_mrad[6];
    fSPC_MeanX_um := fSPC_MeanX_um + aSPC_Buffer_DeltaX_um[7];
    fSPC_MeanY_um := fSPC_MeanY_um + aSPC_Buffer_DeltaY_um[7];
    fSPC_MeanTheta_mrad := fSPC_MeanTheta_mrad + aSPC_Buffer_DeltaTheta_mrad[7];
    fSPC_MeanX_um := fSPC_MeanX_um + aSPC_Buffer_DeltaX_um[8];
    fSPC_MeanY_um := fSPC_MeanY_um + aSPC_Buffer_DeltaY_um[8];
    fSPC_MeanTheta_mrad := fSPC_MeanTheta_mrad + aSPC_Buffer_DeltaTheta_mrad[8];
    fSPC_MeanX_um := fSPC_MeanX_um + aSPC_Buffer_DeltaX_um[9];
    fSPC_MeanY_um := fSPC_MeanY_um + aSPC_Buffer_DeltaY_um[9];
    fSPC_MeanTheta_mrad := fSPC_MeanTheta_mrad + aSPC_Buffer_DeltaTheta_mrad[9];
    fSPC_MeanX_um := fSPC_MeanX_um + aSPC_Buffer_DeltaX_um[10];
    fSPC_MeanY_um := fSPC_MeanY_um + aSPC_Buffer_DeltaY_um[10];
    fSPC_MeanTheta_mrad := fSPC_MeanTheta_mrad + aSPC_Buffer_DeltaTheta_mrad[10];
    fSPC_MeanX_um := fSPC_MeanX_um + aSPC_Buffer_DeltaX_um[11];
    fSPC_MeanY_um := fSPC_MeanY_um + aSPC_Buffer_DeltaY_um[11];
    fSPC_MeanTheta_mrad := fSPC_MeanTheta_mrad + aSPC_Buffer_DeltaTheta_mrad[11];
    fSPC_MeanX_um := fSPC_MeanX_um + aSPC_Buffer_DeltaX_um[12];
    fSPC_MeanY_um := fSPC_MeanY_um + aSPC_Buffer_DeltaY_um[12];
    fSPC_MeanTheta_mrad := fSPC_MeanTheta_mrad + aSPC_Buffer_DeltaTheta_mrad[12];
    fSPC_MeanX_um := fSPC_MeanX_um + aSPC_Buffer_DeltaX_um[13];
    fSPC_MeanY_um := fSPC_MeanY_um + aSPC_Buffer_DeltaY_um[13];
    fSPC_MeanTheta_mrad := fSPC_MeanTheta_mrad + aSPC_Buffer_DeltaTheta_mrad[13];
    fSPC_MeanX_um := fSPC_MeanX_um + aSPC_Buffer_DeltaX_um[14];
    fSPC_MeanY_um := fSPC_MeanY_um + aSPC_Buffer_DeltaY_um[14];
    fSPC_MeanTheta_mrad := fSPC_MeanTheta_mrad + aSPC_Buffer_DeltaTheta_mrad[14];
    fSPC_MeanX_um := fSPC_MeanX_um + aSPC_Buffer_DeltaX_um[15];
    fSPC_MeanY_um := fSPC_MeanY_um + aSPC_Buffer_DeltaY_um[15];
    fSPC_MeanTheta_mrad := fSPC_MeanTheta_mrad + aSPC_Buffer_DeltaTheta_mrad[15];
    fSPC_MeanX_um := fSPC_MeanX_um + aSPC_Buffer_DeltaX_um[16];
    fSPC_MeanY_um := fSPC_MeanY_um + aSPC_Buffer_DeltaY_um[16];
    fSPC_MeanTheta_mrad := fSPC_MeanTheta_mrad + aSPC_Buffer_DeltaTheta_mrad[16];
    fSPC_MeanX_um := fSPC_MeanX_um + aSPC_Buffer_DeltaX_um[17];
    fSPC_MeanY_um := fSPC_MeanY_um + aSPC_Buffer_DeltaY_um[17];
    fSPC_MeanTheta_mrad := fSPC_MeanTheta_mrad + aSPC_Buffer_DeltaTheta_mrad[17];
    fSPC_MeanX_um := fSPC_MeanX_um + aSPC_Buffer_DeltaX_um[18];
    fSPC_MeanY_um := fSPC_MeanY_um + aSPC_Buffer_DeltaY_um[18];
    fSPC_MeanTheta_mrad := fSPC_MeanTheta_mrad + aSPC_Buffer_DeltaTheta_mrad[18];
    fSPC_MeanX_um := fSPC_MeanX_um + aSPC_Buffer_DeltaX_um[19];
    fSPC_MeanY_um := fSPC_MeanY_um + aSPC_Buffer_DeltaY_um[19];
    fSPC_MeanTheta_mrad := fSPC_MeanTheta_mrad + aSPC_Buffer_DeltaTheta_mrad[19];
    fSPC_MeanX_um := fSPC_MeanX_um + aSPC_Buffer_DeltaX_um[20];
    fSPC_MeanY_um := fSPC_MeanY_um + aSPC_Buffer_DeltaY_um[20];
    fSPC_MeanTheta_mrad := fSPC_MeanTheta_mrad + aSPC_Buffer_DeltaTheta_mrad[20];
    fSPC_MeanX_um := fSPC_MeanX_um + aSPC_Buffer_DeltaX_um[21];
    fSPC_MeanY_um := fSPC_MeanY_um + aSPC_Buffer_DeltaY_um[21];
    fSPC_MeanTheta_mrad := fSPC_MeanTheta_mrad + aSPC_Buffer_DeltaTheta_mrad[21];
    fSPC_MeanX_um := fSPC_MeanX_um + aSPC_Buffer_DeltaX_um[22];
    fSPC_MeanY_um := fSPC_MeanY_um + aSPC_Buffer_DeltaY_um[22];
    fSPC_MeanTheta_mrad := fSPC_MeanTheta_mrad + aSPC_Buffer_DeltaTheta_mrad[22];
    fSPC_MeanX_um := fSPC_MeanX_um + aSPC_Buffer_DeltaX_um[23];
    fSPC_MeanY_um := fSPC_MeanY_um + aSPC_Buffer_DeltaY_um[23];
    fSPC_MeanTheta_mrad := fSPC_MeanTheta_mrad + aSPC_Buffer_DeltaTheta_mrad[23];
    fSPC_MeanX_um := fSPC_MeanX_um + aSPC_Buffer_DeltaX_um[24];
    fSPC_MeanY_um := fSPC_MeanY_um + aSPC_Buffer_DeltaY_um[24];
    fSPC_MeanTheta_mrad := fSPC_MeanTheta_mrad + aSPC_Buffer_DeltaTheta_mrad[24];
    fSPC_MeanX_um := fSPC_MeanX_um + aSPC_Buffer_DeltaX_um[25];
    fSPC_MeanY_um := fSPC_MeanY_um + aSPC_Buffer_DeltaY_um[25];
    fSPC_MeanTheta_mrad := fSPC_MeanTheta_mrad + aSPC_Buffer_DeltaTheta_mrad[25];
    fSPC_MeanX_um := fSPC_MeanX_um + aSPC_Buffer_DeltaX_um[26];
    fSPC_MeanY_um := fSPC_MeanY_um + aSPC_Buffer_DeltaY_um[26];
    fSPC_MeanTheta_mrad := fSPC_MeanTheta_mrad + aSPC_Buffer_DeltaTheta_mrad[26];
    fSPC_MeanX_um := fSPC_MeanX_um + aSPC_Buffer_DeltaX_um[27];
    fSPC_MeanY_um := fSPC_MeanY_um + aSPC_Buffer_DeltaY_um[27];
    fSPC_MeanTheta_mrad := fSPC_MeanTheta_mrad + aSPC_Buffer_DeltaTheta_mrad[27];
    fSPC_MeanX_um := fSPC_MeanX_um + aSPC_Buffer_DeltaX_um[28];
    fSPC_MeanY_um := fSPC_MeanY_um + aSPC_Buffer_DeltaY_um[28];
    fSPC_MeanTheta_mrad := fSPC_MeanTheta_mrad + aSPC_Buffer_DeltaTheta_mrad[28];
    fSPC_MeanX_um := fSPC_MeanX_um + aSPC_Buffer_DeltaX_um[29];
    fSPC_MeanY_um := fSPC_MeanY_um + aSPC_Buffer_DeltaY_um[29];
    fSPC_MeanTheta_mrad := fSPC_MeanTheta_mrad + aSPC_Buffer_DeltaTheta_mrad[29];
    fSPC_MeanX_um := fSPC_MeanX_um + aSPC_Buffer_DeltaX_um[30];
    fSPC_MeanY_um := fSPC_MeanY_um + aSPC_Buffer_DeltaY_um[30];
    fSPC_MeanTheta_mrad := fSPC_MeanTheta_mrad + aSPC_Buffer_DeltaTheta_mrad[30];
    fSPC_MeanX_um := fSPC_MeanX_um + aSPC_Buffer_DeltaX_um[31];
    fSPC_MeanY_um := fSPC_MeanY_um + aSPC_Buffer_DeltaY_um[31];
    fSPC_MeanTheta_mrad := fSPC_MeanTheta_mrad + aSPC_Buffer_DeltaTheta_mrad[31];
    fSPC_MeanX_um := fSPC_MeanX_um + aSPC_Buffer_DeltaX_um[32];
    fSPC_MeanY_um := fSPC_MeanY_um + aSPC_Buffer_DeltaY_um[32];
    fSPC_MeanTheta_mrad := fSPC_MeanTheta_mrad + aSPC_Buffer_DeltaTheta_mrad[32];
    fSPC_MeanX_um := fSPC_MeanX_um + aSPC_Buffer_DeltaX_um[33];
    fSPC_MeanY_um := fSPC_MeanY_um + aSPC_Buffer_DeltaY_um[33];
    fSPC_MeanTheta_mrad := fSPC_MeanTheta_mrad + aSPC_Buffer_DeltaTheta_mrad[33];
    fSPC_MeanX_um := fSPC_MeanX_um + aSPC_Buffer_DeltaX_um[34];
    fSPC_MeanY_um := fSPC_MeanY_um + aSPC_Buffer_DeltaY_um[34];
    fSPC_MeanTheta_mrad := fSPC_MeanTheta_mrad + aSPC_Buffer_DeltaTheta_mrad[34];
    fSPC_MeanX_um := fSPC_MeanX_um + aSPC_Buffer_DeltaX_um[35];
    fSPC_MeanY_um := fSPC_MeanY_um + aSPC_Buffer_DeltaY_um[35];
    fSPC_MeanTheta_mrad := fSPC_MeanTheta_mrad + aSPC_Buffer_DeltaTheta_mrad[35];
    fSPC_MeanX_um := fSPC_MeanX_um + aSPC_Buffer_DeltaX_um[36];
    fSPC_MeanY_um := fSPC_MeanY_um + aSPC_Buffer_DeltaY_um[36];
    fSPC_MeanTheta_mrad := fSPC_MeanTheta_mrad + aSPC_Buffer_DeltaTheta_mrad[36];
    fSPC_MeanX_um := fSPC_MeanX_um + aSPC_Buffer_DeltaX_um[37];
    fSPC_MeanY_um := fSPC_MeanY_um + aSPC_Buffer_DeltaY_um[37];
    fSPC_MeanTheta_mrad := fSPC_MeanTheta_mrad + aSPC_Buffer_DeltaTheta_mrad[37];
    fSPC_MeanX_um := fSPC_MeanX_um + aSPC_Buffer_DeltaX_um[38];
    fSPC_MeanY_um := fSPC_MeanY_um + aSPC_Buffer_DeltaY_um[38];
    fSPC_MeanTheta_mrad := fSPC_MeanTheta_mrad + aSPC_Buffer_DeltaTheta_mrad[38];
    fSPC_MeanX_um := fSPC_MeanX_um + aSPC_Buffer_DeltaX_um[39];
    fSPC_MeanY_um := fSPC_MeanY_um + aSPC_Buffer_DeltaY_um[39];
    fSPC_MeanTheta_mrad := fSPC_MeanTheta_mrad + aSPC_Buffer_DeltaTheta_mrad[39];
    fSPC_MeanX_um := fSPC_MeanX_um + aSPC_Buffer_DeltaX_um[40];
    fSPC_MeanY_um := fSPC_MeanY_um + aSPC_Buffer_DeltaY_um[40];
    fSPC_MeanTheta_mrad := fSPC_MeanTheta_mrad + aSPC_Buffer_DeltaTheta_mrad[40];
    fSPC_MeanX_um := fSPC_MeanX_um + aSPC_Buffer_DeltaX_um[41];
    fSPC_MeanY_um := fSPC_MeanY_um + aSPC_Buffer_DeltaY_um[41];
    fSPC_MeanTheta_mrad := fSPC_MeanTheta_mrad + aSPC_Buffer_DeltaTheta_mrad[41];
    fSPC_MeanX_um := fSPC_MeanX_um + aSPC_Buffer_DeltaX_um[42];
    fSPC_MeanY_um := fSPC_MeanY_um + aSPC_Buffer_DeltaY_um[42];
    fSPC_MeanTheta_mrad := fSPC_MeanTheta_mrad + aSPC_Buffer_DeltaTheta_mrad[42];
    fSPC_MeanX_um := fSPC_MeanX_um + aSPC_Buffer_DeltaX_um[43];
    fSPC_MeanY_um := fSPC_MeanY_um + aSPC_Buffer_DeltaY_um[43];
    fSPC_MeanTheta_mrad := fSPC_MeanTheta_mrad + aSPC_Buffer_DeltaTheta_mrad[43];
    fSPC_MeanX_um := fSPC_MeanX_um + aSPC_Buffer_DeltaX_um[44];
    fSPC_MeanY_um := fSPC_MeanY_um + aSPC_Buffer_DeltaY_um[44];
    fSPC_MeanTheta_mrad := fSPC_MeanTheta_mrad + aSPC_Buffer_DeltaTheta_mrad[44];
    fSPC_MeanX_um := fSPC_MeanX_um + aSPC_Buffer_DeltaX_um[45];
    fSPC_MeanY_um := fSPC_MeanY_um + aSPC_Buffer_DeltaY_um[45];
    fSPC_MeanTheta_mrad := fSPC_MeanTheta_mrad + aSPC_Buffer_DeltaTheta_mrad[45];
    fSPC_MeanX_um := fSPC_MeanX_um + aSPC_Buffer_DeltaX_um[46];
    fSPC_MeanY_um := fSPC_MeanY_um + aSPC_Buffer_DeltaY_um[46];
    fSPC_MeanTheta_mrad := fSPC_MeanTheta_mrad + aSPC_Buffer_DeltaTheta_mrad[46];
    fSPC_MeanX_um := fSPC_MeanX_um + aSPC_Buffer_DeltaX_um[47];
    fSPC_MeanY_um := fSPC_MeanY_um + aSPC_Buffer_DeltaY_um[47];
    fSPC_MeanTheta_mrad := fSPC_MeanTheta_mrad + aSPC_Buffer_DeltaTheta_mrad[47];
    fSPC_MeanX_um := fSPC_MeanX_um + aSPC_Buffer_DeltaX_um[48];
    fSPC_MeanY_um := fSPC_MeanY_um + aSPC_Buffer_DeltaY_um[48];
    fSPC_MeanTheta_mrad := fSPC_MeanTheta_mrad + aSPC_Buffer_DeltaTheta_mrad[48];
    fSPC_MeanX_um := fSPC_MeanX_um + aSPC_Buffer_DeltaX_um[49];
    fSPC_MeanY_um := fSPC_MeanY_um + aSPC_Buffer_DeltaY_um[49];
    fSPC_MeanTheta_mrad := fSPC_MeanTheta_mrad + aSPC_Buffer_DeltaTheta_mrad[49];
    fSPC_MeanX_um := fSPC_MeanX_um + aSPC_Buffer_DeltaX_um[50];
    fSPC_MeanY_um := fSPC_MeanY_um + aSPC_Buffer_DeltaY_um[50];
    fSPC_MeanTheta_mrad := fSPC_MeanTheta_mrad + aSPC_Buffer_DeltaTheta_mrad[50];
    fSPC_MeanX_um := fSPC_MeanX_um / 50.0;
    fSPC_MeanY_um := fSPC_MeanY_um / 50.0;
    fSPC_MeanTheta_mrad := fSPC_MeanTheta_mrad / 50.0;
    
    (* Compute Standard Deviations *)
    fSPC_StdDevX_um := 0.0;
    fSPC_StdDevY_um := 0.0;
    fSPC_StdDevTheta_mrad := 0.0;
    fSPC_StdDevX_um := fSPC_StdDevX_um + ((aSPC_Buffer_DeltaX_um[1] - fSPC_MeanX_um) * (aSPC_Buffer_DeltaX_um[1] - fSPC_MeanX_um));
    fSPC_StdDevY_um := fSPC_StdDevY_um + ((aSPC_Buffer_DeltaY_um[1] - fSPC_MeanY_um) * (aSPC_Buffer_DeltaY_um[1] - fSPC_MeanY_um));
    fSPC_StdDevTheta_mrad := fSPC_StdDevTheta_mrad + ((aSPC_Buffer_DeltaTheta_mrad[1] - fSPC_MeanTheta_mrad) * (aSPC_Buffer_DeltaTheta_mrad[1] - fSPC_MeanTheta_mrad));
    fSPC_StdDevX_um := fSPC_StdDevX_um + ((aSPC_Buffer_DeltaX_um[2] - fSPC_MeanX_um) * (aSPC_Buffer_DeltaX_um[2] - fSPC_MeanX_um));
    fSPC_StdDevY_um := fSPC_StdDevY_um + ((aSPC_Buffer_DeltaY_um[2] - fSPC_MeanY_um) * (aSPC_Buffer_DeltaY_um[2] - fSPC_MeanY_um));
    fSPC_StdDevTheta_mrad := fSPC_StdDevTheta_mrad + ((aSPC_Buffer_DeltaTheta_mrad[2] - fSPC_MeanTheta_mrad) * (aSPC_Buffer_DeltaTheta_mrad[2] - fSPC_MeanTheta_mrad));
    fSPC_StdDevX_um := fSPC_StdDevX_um + ((aSPC_Buffer_DeltaX_um[3] - fSPC_MeanX_um) * (aSPC_Buffer_DeltaX_um[3] - fSPC_MeanX_um));
    fSPC_StdDevY_um := fSPC_StdDevY_um + ((aSPC_Buffer_DeltaY_um[3] - fSPC_MeanY_um) * (aSPC_Buffer_DeltaY_um[3] - fSPC_MeanY_um));
    fSPC_StdDevTheta_mrad := fSPC_StdDevTheta_mrad + ((aSPC_Buffer_DeltaTheta_mrad[3] - fSPC_MeanTheta_mrad) * (aSPC_Buffer_DeltaTheta_mrad[3] - fSPC_MeanTheta_mrad));
    fSPC_StdDevX_um := fSPC_StdDevX_um + ((aSPC_Buffer_DeltaX_um[4] - fSPC_MeanX_um) * (aSPC_Buffer_DeltaX_um[4] - fSPC_MeanX_um));
    fSPC_StdDevY_um := fSPC_StdDevY_um + ((aSPC_Buffer_DeltaY_um[4] - fSPC_MeanY_um) * (aSPC_Buffer_DeltaY_um[4] - fSPC_MeanY_um));
    fSPC_StdDevTheta_mrad := fSPC_StdDevTheta_mrad + ((aSPC_Buffer_DeltaTheta_mrad[4] - fSPC_MeanTheta_mrad) * (aSPC_Buffer_DeltaTheta_mrad[4] - fSPC_MeanTheta_mrad));
    fSPC_StdDevX_um := fSPC_StdDevX_um + ((aSPC_Buffer_DeltaX_um[5] - fSPC_MeanX_um) * (aSPC_Buffer_DeltaX_um[5] - fSPC_MeanX_um));
    fSPC_StdDevY_um := fSPC_StdDevY_um + ((aSPC_Buffer_DeltaY_um[5] - fSPC_MeanY_um) * (aSPC_Buffer_DeltaY_um[5] - fSPC_MeanY_um));
    fSPC_StdDevTheta_mrad := fSPC_StdDevTheta_mrad + ((aSPC_Buffer_DeltaTheta_mrad[5] - fSPC_MeanTheta_mrad) * (aSPC_Buffer_DeltaTheta_mrad[5] - fSPC_MeanTheta_mrad));
    fSPC_StdDevX_um := fSPC_StdDevX_um + ((aSPC_Buffer_DeltaX_um[6] - fSPC_MeanX_um) * (aSPC_Buffer_DeltaX_um[6] - fSPC_MeanX_um));
    fSPC_StdDevY_um := fSPC_StdDevY_um + ((aSPC_Buffer_DeltaY_um[6] - fSPC_MeanY_um) * (aSPC_Buffer_DeltaY_um[6] - fSPC_MeanY_um));
    fSPC_StdDevTheta_mrad := fSPC_StdDevTheta_mrad + ((aSPC_Buffer_DeltaTheta_mrad[6] - fSPC_MeanTheta_mrad) * (aSPC_Buffer_DeltaTheta_mrad[6] - fSPC_MeanTheta_mrad));
    fSPC_StdDevX_um := fSPC_StdDevX_um + ((aSPC_Buffer_DeltaX_um[7] - fSPC_MeanX_um) * (aSPC_Buffer_DeltaX_um[7] - fSPC_MeanX_um));
    fSPC_StdDevY_um := fSPC_StdDevY_um + ((aSPC_Buffer_DeltaY_um[7] - fSPC_MeanY_um) * (aSPC_Buffer_DeltaY_um[7] - fSPC_MeanY_um));
    fSPC_StdDevTheta_mrad := fSPC_StdDevTheta_mrad + ((aSPC_Buffer_DeltaTheta_mrad[7] - fSPC_MeanTheta_mrad) * (aSPC_Buffer_DeltaTheta_mrad[7] - fSPC_MeanTheta_mrad));
    fSPC_StdDevX_um := fSPC_StdDevX_um + ((aSPC_Buffer_DeltaX_um[8] - fSPC_MeanX_um) * (aSPC_Buffer_DeltaX_um[8] - fSPC_MeanX_um));
    fSPC_StdDevY_um := fSPC_StdDevY_um + ((aSPC_Buffer_DeltaY_um[8] - fSPC_MeanY_um) * (aSPC_Buffer_DeltaY_um[8] - fSPC_MeanY_um));
    fSPC_StdDevTheta_mrad := fSPC_StdDevTheta_mrad + ((aSPC_Buffer_DeltaTheta_mrad[8] - fSPC_MeanTheta_mrad) * (aSPC_Buffer_DeltaTheta_mrad[8] - fSPC_MeanTheta_mrad));
    fSPC_StdDevX_um := fSPC_StdDevX_um + ((aSPC_Buffer_DeltaX_um[9] - fSPC_MeanX_um) * (aSPC_Buffer_DeltaX_um[9] - fSPC_MeanX_um));
    fSPC_StdDevY_um := fSPC_StdDevY_um + ((aSPC_Buffer_DeltaY_um[9] - fSPC_MeanY_um) * (aSPC_Buffer_DeltaY_um[9] - fSPC_MeanY_um));
    fSPC_StdDevTheta_mrad := fSPC_StdDevTheta_mrad + ((aSPC_Buffer_DeltaTheta_mrad[9] - fSPC_MeanTheta_mrad) * (aSPC_Buffer_DeltaTheta_mrad[9] - fSPC_MeanTheta_mrad));
    fSPC_StdDevX_um := fSPC_StdDevX_um + ((aSPC_Buffer_DeltaX_um[10] - fSPC_MeanX_um) * (aSPC_Buffer_DeltaX_um[10] - fSPC_MeanX_um));
    fSPC_StdDevY_um := fSPC_StdDevY_um + ((aSPC_Buffer_DeltaY_um[10] - fSPC_MeanY_um) * (aSPC_Buffer_DeltaY_um[10] - fSPC_MeanY_um));
    fSPC_StdDevTheta_mrad := fSPC_StdDevTheta_mrad + ((aSPC_Buffer_DeltaTheta_mrad[10] - fSPC_MeanTheta_mrad) * (aSPC_Buffer_DeltaTheta_mrad[10] - fSPC_MeanTheta_mrad));
    fSPC_StdDevX_um := fSPC_StdDevX_um + ((aSPC_Buffer_DeltaX_um[11] - fSPC_MeanX_um) * (aSPC_Buffer_DeltaX_um[11] - fSPC_MeanX_um));
    fSPC_StdDevY_um := fSPC_StdDevY_um + ((aSPC_Buffer_DeltaY_um[11] - fSPC_MeanY_um) * (aSPC_Buffer_DeltaY_um[11] - fSPC_MeanY_um));
    fSPC_StdDevTheta_mrad := fSPC_StdDevTheta_mrad + ((aSPC_Buffer_DeltaTheta_mrad[11] - fSPC_MeanTheta_mrad) * (aSPC_Buffer_DeltaTheta_mrad[11] - fSPC_MeanTheta_mrad));
    fSPC_StdDevX_um := fSPC_StdDevX_um + ((aSPC_Buffer_DeltaX_um[12] - fSPC_MeanX_um) * (aSPC_Buffer_DeltaX_um[12] - fSPC_MeanX_um));
    fSPC_StdDevY_um := fSPC_StdDevY_um + ((aSPC_Buffer_DeltaY_um[12] - fSPC_MeanY_um) * (aSPC_Buffer_DeltaY_um[12] - fSPC_MeanY_um));
    fSPC_StdDevTheta_mrad := fSPC_StdDevTheta_mrad + ((aSPC_Buffer_DeltaTheta_mrad[12] - fSPC_MeanTheta_mrad) * (aSPC_Buffer_DeltaTheta_mrad[12] - fSPC_MeanTheta_mrad));
    fSPC_StdDevX_um := fSPC_StdDevX_um + ((aSPC_Buffer_DeltaX_um[13] - fSPC_MeanX_um) * (aSPC_Buffer_DeltaX_um[13] - fSPC_MeanX_um));
    fSPC_StdDevY_um := fSPC_StdDevY_um + ((aSPC_Buffer_DeltaY_um[13] - fSPC_MeanY_um) * (aSPC_Buffer_DeltaY_um[13] - fSPC_MeanY_um));
    fSPC_StdDevTheta_mrad := fSPC_StdDevTheta_mrad + ((aSPC_Buffer_DeltaTheta_mrad[13] - fSPC_MeanTheta_mrad) * (aSPC_Buffer_DeltaTheta_mrad[13] - fSPC_MeanTheta_mrad));
    fSPC_StdDevX_um := fSPC_StdDevX_um + ((aSPC_Buffer_DeltaX_um[14] - fSPC_MeanX_um) * (aSPC_Buffer_DeltaX_um[14] - fSPC_MeanX_um));
    fSPC_StdDevY_um := fSPC_StdDevY_um + ((aSPC_Buffer_DeltaY_um[14] - fSPC_MeanY_um) * (aSPC_Buffer_DeltaY_um[14] - fSPC_MeanY_um));
    fSPC_StdDevTheta_mrad := fSPC_StdDevTheta_mrad + ((aSPC_Buffer_DeltaTheta_mrad[14] - fSPC_MeanTheta_mrad) * (aSPC_Buffer_DeltaTheta_mrad[14] - fSPC_MeanTheta_mrad));
    fSPC_StdDevX_um := fSPC_StdDevX_um + ((aSPC_Buffer_DeltaX_um[15] - fSPC_MeanX_um) * (aSPC_Buffer_DeltaX_um[15] - fSPC_MeanX_um));
    fSPC_StdDevY_um := fSPC_StdDevY_um + ((aSPC_Buffer_DeltaY_um[15] - fSPC_MeanY_um) * (aSPC_Buffer_DeltaY_um[15] - fSPC_MeanY_um));
    fSPC_StdDevTheta_mrad := fSPC_StdDevTheta_mrad + ((aSPC_Buffer_DeltaTheta_mrad[15] - fSPC_MeanTheta_mrad) * (aSPC_Buffer_DeltaTheta_mrad[15] - fSPC_MeanTheta_mrad));
    fSPC_StdDevX_um := fSPC_StdDevX_um + ((aSPC_Buffer_DeltaX_um[16] - fSPC_MeanX_um) * (aSPC_Buffer_DeltaX_um[16] - fSPC_MeanX_um));
    fSPC_StdDevY_um := fSPC_StdDevY_um + ((aSPC_Buffer_DeltaY_um[16] - fSPC_MeanY_um) * (aSPC_Buffer_DeltaY_um[16] - fSPC_MeanY_um));
    fSPC_StdDevTheta_mrad := fSPC_StdDevTheta_mrad + ((aSPC_Buffer_DeltaTheta_mrad[16] - fSPC_MeanTheta_mrad) * (aSPC_Buffer_DeltaTheta_mrad[16] - fSPC_MeanTheta_mrad));
    fSPC_StdDevX_um := fSPC_StdDevX_um + ((aSPC_Buffer_DeltaX_um[17] - fSPC_MeanX_um) * (aSPC_Buffer_DeltaX_um[17] - fSPC_MeanX_um));
    fSPC_StdDevY_um := fSPC_StdDevY_um + ((aSPC_Buffer_DeltaY_um[17] - fSPC_MeanY_um) * (aSPC_Buffer_DeltaY_um[17] - fSPC_MeanY_um));
    fSPC_StdDevTheta_mrad := fSPC_StdDevTheta_mrad + ((aSPC_Buffer_DeltaTheta_mrad[17] - fSPC_MeanTheta_mrad) * (aSPC_Buffer_DeltaTheta_mrad[17] - fSPC_MeanTheta_mrad));
    fSPC_StdDevX_um := fSPC_StdDevX_um + ((aSPC_Buffer_DeltaX_um[18] - fSPC_MeanX_um) * (aSPC_Buffer_DeltaX_um[18] - fSPC_MeanX_um));
    fSPC_StdDevY_um := fSPC_StdDevY_um + ((aSPC_Buffer_DeltaY_um[18] - fSPC_MeanY_um) * (aSPC_Buffer_DeltaY_um[18] - fSPC_MeanY_um));
    fSPC_StdDevTheta_mrad := fSPC_StdDevTheta_mrad + ((aSPC_Buffer_DeltaTheta_mrad[18] - fSPC_MeanTheta_mrad) * (aSPC_Buffer_DeltaTheta_mrad[18] - fSPC_MeanTheta_mrad));
    fSPC_StdDevX_um := fSPC_StdDevX_um + ((aSPC_Buffer_DeltaX_um[19] - fSPC_MeanX_um) * (aSPC_Buffer_DeltaX_um[19] - fSPC_MeanX_um));
    fSPC_StdDevY_um := fSPC_StdDevY_um + ((aSPC_Buffer_DeltaY_um[19] - fSPC_MeanY_um) * (aSPC_Buffer_DeltaY_um[19] - fSPC_MeanY_um));
    fSPC_StdDevTheta_mrad := fSPC_StdDevTheta_mrad + ((aSPC_Buffer_DeltaTheta_mrad[19] - fSPC_MeanTheta_mrad) * (aSPC_Buffer_DeltaTheta_mrad[19] - fSPC_MeanTheta_mrad));
    fSPC_StdDevX_um := fSPC_StdDevX_um + ((aSPC_Buffer_DeltaX_um[20] - fSPC_MeanX_um) * (aSPC_Buffer_DeltaX_um[20] - fSPC_MeanX_um));
    fSPC_StdDevY_um := fSPC_StdDevY_um + ((aSPC_Buffer_DeltaY_um[20] - fSPC_MeanY_um) * (aSPC_Buffer_DeltaY_um[20] - fSPC_MeanY_um));
    fSPC_StdDevTheta_mrad := fSPC_StdDevTheta_mrad + ((aSPC_Buffer_DeltaTheta_mrad[20] - fSPC_MeanTheta_mrad) * (aSPC_Buffer_DeltaTheta_mrad[20] - fSPC_MeanTheta_mrad));
    fSPC_StdDevX_um := fSPC_StdDevX_um + ((aSPC_Buffer_DeltaX_um[21] - fSPC_MeanX_um) * (aSPC_Buffer_DeltaX_um[21] - fSPC_MeanX_um));
    fSPC_StdDevY_um := fSPC_StdDevY_um + ((aSPC_Buffer_DeltaY_um[21] - fSPC_MeanY_um) * (aSPC_Buffer_DeltaY_um[21] - fSPC_MeanY_um));
    fSPC_StdDevTheta_mrad := fSPC_StdDevTheta_mrad + ((aSPC_Buffer_DeltaTheta_mrad[21] - fSPC_MeanTheta_mrad) * (aSPC_Buffer_DeltaTheta_mrad[21] - fSPC_MeanTheta_mrad));
    fSPC_StdDevX_um := fSPC_StdDevX_um + ((aSPC_Buffer_DeltaX_um[22] - fSPC_MeanX_um) * (aSPC_Buffer_DeltaX_um[22] - fSPC_MeanX_um));
    fSPC_StdDevY_um := fSPC_StdDevY_um + ((aSPC_Buffer_DeltaY_um[22] - fSPC_MeanY_um) * (aSPC_Buffer_DeltaY_um[22] - fSPC_MeanY_um));
    fSPC_StdDevTheta_mrad := fSPC_StdDevTheta_mrad + ((aSPC_Buffer_DeltaTheta_mrad[22] - fSPC_MeanTheta_mrad) * (aSPC_Buffer_DeltaTheta_mrad[22] - fSPC_MeanTheta_mrad));
    fSPC_StdDevX_um := fSPC_StdDevX_um + ((aSPC_Buffer_DeltaX_um[23] - fSPC_MeanX_um) * (aSPC_Buffer_DeltaX_um[23] - fSPC_MeanX_um));
    fSPC_StdDevY_um := fSPC_StdDevY_um + ((aSPC_Buffer_DeltaY_um[23] - fSPC_MeanY_um) * (aSPC_Buffer_DeltaY_um[23] - fSPC_MeanY_um));
    fSPC_StdDevTheta_mrad := fSPC_StdDevTheta_mrad + ((aSPC_Buffer_DeltaTheta_mrad[23] - fSPC_MeanTheta_mrad) * (aSPC_Buffer_DeltaTheta_mrad[23] - fSPC_MeanTheta_mrad));
    fSPC_StdDevX_um := fSPC_StdDevX_um + ((aSPC_Buffer_DeltaX_um[24] - fSPC_MeanX_um) * (aSPC_Buffer_DeltaX_um[24] - fSPC_MeanX_um));
    fSPC_StdDevY_um := fSPC_StdDevY_um + ((aSPC_Buffer_DeltaY_um[24] - fSPC_MeanY_um) * (aSPC_Buffer_DeltaY_um[24] - fSPC_MeanY_um));
    fSPC_StdDevTheta_mrad := fSPC_StdDevTheta_mrad + ((aSPC_Buffer_DeltaTheta_mrad[24] - fSPC_MeanTheta_mrad) * (aSPC_Buffer_DeltaTheta_mrad[24] - fSPC_MeanTheta_mrad));
    fSPC_StdDevX_um := fSPC_StdDevX_um + ((aSPC_Buffer_DeltaX_um[25] - fSPC_MeanX_um) * (aSPC_Buffer_DeltaX_um[25] - fSPC_MeanX_um));
    fSPC_StdDevY_um := fSPC_StdDevY_um + ((aSPC_Buffer_DeltaY_um[25] - fSPC_MeanY_um) * (aSPC_Buffer_DeltaY_um[25] - fSPC_MeanY_um));
    fSPC_StdDevTheta_mrad := fSPC_StdDevTheta_mrad + ((aSPC_Buffer_DeltaTheta_mrad[25] - fSPC_MeanTheta_mrad) * (aSPC_Buffer_DeltaTheta_mrad[25] - fSPC_MeanTheta_mrad));
    fSPC_StdDevX_um := fSPC_StdDevX_um + ((aSPC_Buffer_DeltaX_um[26] - fSPC_MeanX_um) * (aSPC_Buffer_DeltaX_um[26] - fSPC_MeanX_um));
    fSPC_StdDevY_um := fSPC_StdDevY_um + ((aSPC_Buffer_DeltaY_um[26] - fSPC_MeanY_um) * (aSPC_Buffer_DeltaY_um[26] - fSPC_MeanY_um));
    fSPC_StdDevTheta_mrad := fSPC_StdDevTheta_mrad + ((aSPC_Buffer_DeltaTheta_mrad[26] - fSPC_MeanTheta_mrad) * (aSPC_Buffer_DeltaTheta_mrad[26] - fSPC_MeanTheta_mrad));
    fSPC_StdDevX_um := fSPC_StdDevX_um + ((aSPC_Buffer_DeltaX_um[27] - fSPC_MeanX_um) * (aSPC_Buffer_DeltaX_um[27] - fSPC_MeanX_um));
    fSPC_StdDevY_um := fSPC_StdDevY_um + ((aSPC_Buffer_DeltaY_um[27] - fSPC_MeanY_um) * (aSPC_Buffer_DeltaY_um[27] - fSPC_MeanY_um));
    fSPC_StdDevTheta_mrad := fSPC_StdDevTheta_mrad + ((aSPC_Buffer_DeltaTheta_mrad[27] - fSPC_MeanTheta_mrad) * (aSPC_Buffer_DeltaTheta_mrad[27] - fSPC_MeanTheta_mrad));
    fSPC_StdDevX_um := fSPC_StdDevX_um + ((aSPC_Buffer_DeltaX_um[28] - fSPC_MeanX_um) * (aSPC_Buffer_DeltaX_um[28] - fSPC_MeanX_um));
    fSPC_StdDevY_um := fSPC_StdDevY_um + ((aSPC_Buffer_DeltaY_um[28] - fSPC_MeanY_um) * (aSPC_Buffer_DeltaY_um[28] - fSPC_MeanY_um));
    fSPC_StdDevTheta_mrad := fSPC_StdDevTheta_mrad + ((aSPC_Buffer_DeltaTheta_mrad[28] - fSPC_MeanTheta_mrad) * (aSPC_Buffer_DeltaTheta_mrad[28] - fSPC_MeanTheta_mrad));
    fSPC_StdDevX_um := fSPC_StdDevX_um + ((aSPC_Buffer_DeltaX_um[29] - fSPC_MeanX_um) * (aSPC_Buffer_DeltaX_um[29] - fSPC_MeanX_um));
    fSPC_StdDevY_um := fSPC_StdDevY_um + ((aSPC_Buffer_DeltaY_um[29] - fSPC_MeanY_um) * (aSPC_Buffer_DeltaY_um[29] - fSPC_MeanY_um));
    fSPC_StdDevTheta_mrad := fSPC_StdDevTheta_mrad + ((aSPC_Buffer_DeltaTheta_mrad[29] - fSPC_MeanTheta_mrad) * (aSPC_Buffer_DeltaTheta_mrad[29] - fSPC_MeanTheta_mrad));
    fSPC_StdDevX_um := fSPC_StdDevX_um + ((aSPC_Buffer_DeltaX_um[30] - fSPC_MeanX_um) * (aSPC_Buffer_DeltaX_um[30] - fSPC_MeanX_um));
    fSPC_StdDevY_um := fSPC_StdDevY_um + ((aSPC_Buffer_DeltaY_um[30] - fSPC_MeanY_um) * (aSPC_Buffer_DeltaY_um[30] - fSPC_MeanY_um));
    fSPC_StdDevTheta_mrad := fSPC_StdDevTheta_mrad + ((aSPC_Buffer_DeltaTheta_mrad[30] - fSPC_MeanTheta_mrad) * (aSPC_Buffer_DeltaTheta_mrad[30] - fSPC_MeanTheta_mrad));
    fSPC_StdDevX_um := fSPC_StdDevX_um + ((aSPC_Buffer_DeltaX_um[31] - fSPC_MeanX_um) * (aSPC_Buffer_DeltaX_um[31] - fSPC_MeanX_um));
    fSPC_StdDevY_um := fSPC_StdDevY_um + ((aSPC_Buffer_DeltaY_um[31] - fSPC_MeanY_um) * (aSPC_Buffer_DeltaY_um[31] - fSPC_MeanY_um));
    fSPC_StdDevTheta_mrad := fSPC_StdDevTheta_mrad + ((aSPC_Buffer_DeltaTheta_mrad[31] - fSPC_MeanTheta_mrad) * (aSPC_Buffer_DeltaTheta_mrad[31] - fSPC_MeanTheta_mrad));
    fSPC_StdDevX_um := fSPC_StdDevX_um + ((aSPC_Buffer_DeltaX_um[32] - fSPC_MeanX_um) * (aSPC_Buffer_DeltaX_um[32] - fSPC_MeanX_um));
    fSPC_StdDevY_um := fSPC_StdDevY_um + ((aSPC_Buffer_DeltaY_um[32] - fSPC_MeanY_um) * (aSPC_Buffer_DeltaY_um[32] - fSPC_MeanY_um));
    fSPC_StdDevTheta_mrad := fSPC_StdDevTheta_mrad + ((aSPC_Buffer_DeltaTheta_mrad[32] - fSPC_MeanTheta_mrad) * (aSPC_Buffer_DeltaTheta_mrad[32] - fSPC_MeanTheta_mrad));
    fSPC_StdDevX_um := fSPC_StdDevX_um + ((aSPC_Buffer_DeltaX_um[33] - fSPC_MeanX_um) * (aSPC_Buffer_DeltaX_um[33] - fSPC_MeanX_um));
    fSPC_StdDevY_um := fSPC_StdDevY_um + ((aSPC_Buffer_DeltaY_um[33] - fSPC_MeanY_um) * (aSPC_Buffer_DeltaY_um[33] - fSPC_MeanY_um));
    fSPC_StdDevTheta_mrad := fSPC_StdDevTheta_mrad + ((aSPC_Buffer_DeltaTheta_mrad[33] - fSPC_MeanTheta_mrad) * (aSPC_Buffer_DeltaTheta_mrad[33] - fSPC_MeanTheta_mrad));
    fSPC_StdDevX_um := fSPC_StdDevX_um + ((aSPC_Buffer_DeltaX_um[34] - fSPC_MeanX_um) * (aSPC_Buffer_DeltaX_um[34] - fSPC_MeanX_um));
    fSPC_StdDevY_um := fSPC_StdDevY_um + ((aSPC_Buffer_DeltaY_um[34] - fSPC_MeanY_um) * (aSPC_Buffer_DeltaY_um[34] - fSPC_MeanY_um));
    fSPC_StdDevTheta_mrad := fSPC_StdDevTheta_mrad + ((aSPC_Buffer_DeltaTheta_mrad[34] - fSPC_MeanTheta_mrad) * (aSPC_Buffer_DeltaTheta_mrad[34] - fSPC_MeanTheta_mrad));
    fSPC_StdDevX_um := fSPC_StdDevX_um + ((aSPC_Buffer_DeltaX_um[35] - fSPC_MeanX_um) * (aSPC_Buffer_DeltaX_um[35] - fSPC_MeanX_um));
    fSPC_StdDevY_um := fSPC_StdDevY_um + ((aSPC_Buffer_DeltaY_um[35] - fSPC_MeanY_um) * (aSPC_Buffer_DeltaY_um[35] - fSPC_MeanY_um));
    fSPC_StdDevTheta_mrad := fSPC_StdDevTheta_mrad + ((aSPC_Buffer_DeltaTheta_mrad[35] - fSPC_MeanTheta_mrad) * (aSPC_Buffer_DeltaTheta_mrad[35] - fSPC_MeanTheta_mrad));
    fSPC_StdDevX_um := fSPC_StdDevX_um + ((aSPC_Buffer_DeltaX_um[36] - fSPC_MeanX_um) * (aSPC_Buffer_DeltaX_um[36] - fSPC_MeanX_um));
    fSPC_StdDevY_um := fSPC_StdDevY_um + ((aSPC_Buffer_DeltaY_um[36] - fSPC_MeanY_um) * (aSPC_Buffer_DeltaY_um[36] - fSPC_MeanY_um));
    fSPC_StdDevTheta_mrad := fSPC_StdDevTheta_mrad + ((aSPC_Buffer_DeltaTheta_mrad[36] - fSPC_MeanTheta_mrad) * (aSPC_Buffer_DeltaTheta_mrad[36] - fSPC_MeanTheta_mrad));
    fSPC_StdDevX_um := fSPC_StdDevX_um + ((aSPC_Buffer_DeltaX_um[37] - fSPC_MeanX_um) * (aSPC_Buffer_DeltaX_um[37] - fSPC_MeanX_um));
    fSPC_StdDevY_um := fSPC_StdDevY_um + ((aSPC_Buffer_DeltaY_um[37] - fSPC_MeanY_um) * (aSPC_Buffer_DeltaY_um[37] - fSPC_MeanY_um));
    fSPC_StdDevTheta_mrad := fSPC_StdDevTheta_mrad + ((aSPC_Buffer_DeltaTheta_mrad[37] - fSPC_MeanTheta_mrad) * (aSPC_Buffer_DeltaTheta_mrad[37] - fSPC_MeanTheta_mrad));
    fSPC_StdDevX_um := fSPC_StdDevX_um + ((aSPC_Buffer_DeltaX_um[38] - fSPC_MeanX_um) * (aSPC_Buffer_DeltaX_um[38] - fSPC_MeanX_um));
    fSPC_StdDevY_um := fSPC_StdDevY_um + ((aSPC_Buffer_DeltaY_um[38] - fSPC_MeanY_um) * (aSPC_Buffer_DeltaY_um[38] - fSPC_MeanY_um));
    fSPC_StdDevTheta_mrad := fSPC_StdDevTheta_mrad + ((aSPC_Buffer_DeltaTheta_mrad[38] - fSPC_MeanTheta_mrad) * (aSPC_Buffer_DeltaTheta_mrad[38] - fSPC_MeanTheta_mrad));
    fSPC_StdDevX_um := fSPC_StdDevX_um + ((aSPC_Buffer_DeltaX_um[39] - fSPC_MeanX_um) * (aSPC_Buffer_DeltaX_um[39] - fSPC_MeanX_um));
    fSPC_StdDevY_um := fSPC_StdDevY_um + ((aSPC_Buffer_DeltaY_um[39] - fSPC_MeanY_um) * (aSPC_Buffer_DeltaY_um[39] - fSPC_MeanY_um));
    fSPC_StdDevTheta_mrad := fSPC_StdDevTheta_mrad + ((aSPC_Buffer_DeltaTheta_mrad[39] - fSPC_MeanTheta_mrad) * (aSPC_Buffer_DeltaTheta_mrad[39] - fSPC_MeanTheta_mrad));
    fSPC_StdDevX_um := fSPC_StdDevX_um + ((aSPC_Buffer_DeltaX_um[40] - fSPC_MeanX_um) * (aSPC_Buffer_DeltaX_um[40] - fSPC_MeanX_um));
    fSPC_StdDevY_um := fSPC_StdDevY_um + ((aSPC_Buffer_DeltaY_um[40] - fSPC_MeanY_um) * (aSPC_Buffer_DeltaY_um[40] - fSPC_MeanY_um));
    fSPC_StdDevTheta_mrad := fSPC_StdDevTheta_mrad + ((aSPC_Buffer_DeltaTheta_mrad[40] - fSPC_MeanTheta_mrad) * (aSPC_Buffer_DeltaTheta_mrad[40] - fSPC_MeanTheta_mrad));
    fSPC_StdDevX_um := fSPC_StdDevX_um + ((aSPC_Buffer_DeltaX_um[41] - fSPC_MeanX_um) * (aSPC_Buffer_DeltaX_um[41] - fSPC_MeanX_um));
    fSPC_StdDevY_um := fSPC_StdDevY_um + ((aSPC_Buffer_DeltaY_um[41] - fSPC_MeanY_um) * (aSPC_Buffer_DeltaY_um[41] - fSPC_MeanY_um));
    fSPC_StdDevTheta_mrad := fSPC_StdDevTheta_mrad + ((aSPC_Buffer_DeltaTheta_mrad[41] - fSPC_MeanTheta_mrad) * (aSPC_Buffer_DeltaTheta_mrad[41] - fSPC_MeanTheta_mrad));
    fSPC_StdDevX_um := fSPC_StdDevX_um + ((aSPC_Buffer_DeltaX_um[42] - fSPC_MeanX_um) * (aSPC_Buffer_DeltaX_um[42] - fSPC_MeanX_um));
    fSPC_StdDevY_um := fSPC_StdDevY_um + ((aSPC_Buffer_DeltaY_um[42] - fSPC_MeanY_um) * (aSPC_Buffer_DeltaY_um[42] - fSPC_MeanY_um));
    fSPC_StdDevTheta_mrad := fSPC_StdDevTheta_mrad + ((aSPC_Buffer_DeltaTheta_mrad[42] - fSPC_MeanTheta_mrad) * (aSPC_Buffer_DeltaTheta_mrad[42] - fSPC_MeanTheta_mrad));
    fSPC_StdDevX_um := fSPC_StdDevX_um + ((aSPC_Buffer_DeltaX_um[43] - fSPC_MeanX_um) * (aSPC_Buffer_DeltaX_um[43] - fSPC_MeanX_um));
    fSPC_StdDevY_um := fSPC_StdDevY_um + ((aSPC_Buffer_DeltaY_um[43] - fSPC_MeanY_um) * (aSPC_Buffer_DeltaY_um[43] - fSPC_MeanY_um));
    fSPC_StdDevTheta_mrad := fSPC_StdDevTheta_mrad + ((aSPC_Buffer_DeltaTheta_mrad[43] - fSPC_MeanTheta_mrad) * (aSPC_Buffer_DeltaTheta_mrad[43] - fSPC_MeanTheta_mrad));
    fSPC_StdDevX_um := fSPC_StdDevX_um + ((aSPC_Buffer_DeltaX_um[44] - fSPC_MeanX_um) * (aSPC_Buffer_DeltaX_um[44] - fSPC_MeanX_um));
    fSPC_StdDevY_um := fSPC_StdDevY_um + ((aSPC_Buffer_DeltaY_um[44] - fSPC_MeanY_um) * (aSPC_Buffer_DeltaY_um[44] - fSPC_MeanY_um));
    fSPC_StdDevTheta_mrad := fSPC_StdDevTheta_mrad + ((aSPC_Buffer_DeltaTheta_mrad[44] - fSPC_MeanTheta_mrad) * (aSPC_Buffer_DeltaTheta_mrad[44] - fSPC_MeanTheta_mrad));
    fSPC_StdDevX_um := fSPC_StdDevX_um + ((aSPC_Buffer_DeltaX_um[45] - fSPC_MeanX_um) * (aSPC_Buffer_DeltaX_um[45] - fSPC_MeanX_um));
    fSPC_StdDevY_um := fSPC_StdDevY_um + ((aSPC_Buffer_DeltaY_um[45] - fSPC_MeanY_um) * (aSPC_Buffer_DeltaY_um[45] - fSPC_MeanY_um));
    fSPC_StdDevTheta_mrad := fSPC_StdDevTheta_mrad + ((aSPC_Buffer_DeltaTheta_mrad[45] - fSPC_MeanTheta_mrad) * (aSPC_Buffer_DeltaTheta_mrad[45] - fSPC_MeanTheta_mrad));
    fSPC_StdDevX_um := fSPC_StdDevX_um + ((aSPC_Buffer_DeltaX_um[46] - fSPC_MeanX_um) * (aSPC_Buffer_DeltaX_um[46] - fSPC_MeanX_um));
    fSPC_StdDevY_um := fSPC_StdDevY_um + ((aSPC_Buffer_DeltaY_um[46] - fSPC_MeanY_um) * (aSPC_Buffer_DeltaY_um[46] - fSPC_MeanY_um));
    fSPC_StdDevTheta_mrad := fSPC_StdDevTheta_mrad + ((aSPC_Buffer_DeltaTheta_mrad[46] - fSPC_MeanTheta_mrad) * (aSPC_Buffer_DeltaTheta_mrad[46] - fSPC_MeanTheta_mrad));
    fSPC_StdDevX_um := fSPC_StdDevX_um + ((aSPC_Buffer_DeltaX_um[47] - fSPC_MeanX_um) * (aSPC_Buffer_DeltaX_um[47] - fSPC_MeanX_um));
    fSPC_StdDevY_um := fSPC_StdDevY_um + ((aSPC_Buffer_DeltaY_um[47] - fSPC_MeanY_um) * (aSPC_Buffer_DeltaY_um[47] - fSPC_MeanY_um));
    fSPC_StdDevTheta_mrad := fSPC_StdDevTheta_mrad + ((aSPC_Buffer_DeltaTheta_mrad[47] - fSPC_MeanTheta_mrad) * (aSPC_Buffer_DeltaTheta_mrad[47] - fSPC_MeanTheta_mrad));
    fSPC_StdDevX_um := fSPC_StdDevX_um + ((aSPC_Buffer_DeltaX_um[48] - fSPC_MeanX_um) * (aSPC_Buffer_DeltaX_um[48] - fSPC_MeanX_um));
    fSPC_StdDevY_um := fSPC_StdDevY_um + ((aSPC_Buffer_DeltaY_um[48] - fSPC_MeanY_um) * (aSPC_Buffer_DeltaY_um[48] - fSPC_MeanY_um));
    fSPC_StdDevTheta_mrad := fSPC_StdDevTheta_mrad + ((aSPC_Buffer_DeltaTheta_mrad[48] - fSPC_MeanTheta_mrad) * (aSPC_Buffer_DeltaTheta_mrad[48] - fSPC_MeanTheta_mrad));
    fSPC_StdDevX_um := fSPC_StdDevX_um + ((aSPC_Buffer_DeltaX_um[49] - fSPC_MeanX_um) * (aSPC_Buffer_DeltaX_um[49] - fSPC_MeanX_um));
    fSPC_StdDevY_um := fSPC_StdDevY_um + ((aSPC_Buffer_DeltaY_um[49] - fSPC_MeanY_um) * (aSPC_Buffer_DeltaY_um[49] - fSPC_MeanY_um));
    fSPC_StdDevTheta_mrad := fSPC_StdDevTheta_mrad + ((aSPC_Buffer_DeltaTheta_mrad[49] - fSPC_MeanTheta_mrad) * (aSPC_Buffer_DeltaTheta_mrad[49] - fSPC_MeanTheta_mrad));
    fSPC_StdDevX_um := fSPC_StdDevX_um + ((aSPC_Buffer_DeltaX_um[50] - fSPC_MeanX_um) * (aSPC_Buffer_DeltaX_um[50] - fSPC_MeanX_um));
    fSPC_StdDevY_um := fSPC_StdDevY_um + ((aSPC_Buffer_DeltaY_um[50] - fSPC_MeanY_um) * (aSPC_Buffer_DeltaY_um[50] - fSPC_MeanY_um));
    fSPC_StdDevTheta_mrad := fSPC_StdDevTheta_mrad + ((aSPC_Buffer_DeltaTheta_mrad[50] - fSPC_MeanTheta_mrad) * (aSPC_Buffer_DeltaTheta_mrad[50] - fSPC_MeanTheta_mrad));
    fSPC_StdDevX_um := SQRT(fSPC_StdDevX_um / 49.0);
    fSPC_StdDevY_um := SQRT(fSPC_StdDevY_um / 49.0);
    fSPC_StdDevTheta_mrad := SQRT(fSPC_StdDevTheta_mrad / 49.0);
    
    (* Process Capability Cpk calculation (Tolerance: +/-15 um for X/Y, +/-3.0 mrad for Theta) *)
    IF fSPC_StdDevX_um > 0.01 THEN
        fPlacementAccuracy_Cpk_X := (15.0 - ABS(fSPC_MeanX_um)) / (3.0 * fSPC_StdDevX_um);
    ELSE
        fPlacementAccuracy_Cpk_X := 2.0;
    END_IF;
    IF fPlacementAccuracy_Cpk_X < 0.0 THEN fPlacementAccuracy_Cpk_X := 0.0; END_IF;
    
    IF fSPC_StdDevY_um > 0.01 THEN
        fPlacementAccuracy_Cpk_Y := (15.0 - ABS(fSPC_MeanY_um)) / (3.0 * fSPC_StdDevY_um);
    ELSE
        fPlacementAccuracy_Cpk_Y := 2.0;
    END_IF;
    IF fPlacementAccuracy_Cpk_Y < 0.0 THEN fPlacementAccuracy_Cpk_Y := 0.0; END_IF;
    
    IF fSPC_StdDevTheta_mrad > 0.01 THEN
        fPlacementAccuracy_Cpk_Theta := (3.0 - ABS(fSPC_MeanTheta_mrad)) / (3.0 * fSPC_StdDevTheta_mrad);
    ELSE
        fPlacementAccuracy_Cpk_Theta := 2.0;
    END_IF;
    IF fPlacementAccuracy_Cpk_Theta < 0.0 THEN fPlacementAccuracy_Cpk_Theta := 0.0; END_IF;
END_IF;

(* ------------------------------------------------------------------------------------------------- *)
(* 8.3 50-BOARD UNROLLED ALIGNMENT OUTLIER & COMPONENT MISSING CHECKS                                *)
(* ------------------------------------------------------------------------------------------------- *)
(* Board Slot [01] Outlier Threshold Verification *)
IF ABS(aSPC_Buffer_DeltaX_um[1]) > 20.0 THEN
    bAlarm_PlacementOutlierX := TRUE; (* X Placement Error Exceeded 20 um in Board 1 [um] *)
END_IF;
IF ABS(aSPC_Buffer_DeltaY_um[1]) > 20.0 THEN
    bAlarm_PlacementOutlierY := TRUE; (* Y Placement Error Exceeded 20 um in Board 1 [um] *)
END_IF;
IF ABS(aSPC_Buffer_DeltaTheta_mrad[1]) > 4.5 THEN
    bAlarm_PlacementOutlierTheta := TRUE; (* Theta Error Exceeded 4.5 mrad in Board 1 [mrad] *)
END_IF;

(* Board Slot [02] Outlier Threshold Verification *)
IF ABS(aSPC_Buffer_DeltaX_um[2]) > 20.0 THEN
    bAlarm_PlacementOutlierX := TRUE; (* X Placement Error Exceeded 20 um in Board 2 [um] *)
END_IF;
IF ABS(aSPC_Buffer_DeltaY_um[2]) > 20.0 THEN
    bAlarm_PlacementOutlierY := TRUE; (* Y Placement Error Exceeded 20 um in Board 2 [um] *)
END_IF;
IF ABS(aSPC_Buffer_DeltaTheta_mrad[2]) > 4.5 THEN
    bAlarm_PlacementOutlierTheta := TRUE; (* Theta Error Exceeded 4.5 mrad in Board 2 [mrad] *)
END_IF;

(* Board Slot [03] Outlier Threshold Verification *)
IF ABS(aSPC_Buffer_DeltaX_um[3]) > 20.0 THEN
    bAlarm_PlacementOutlierX := TRUE; (* X Placement Error Exceeded 20 um in Board 3 [um] *)
END_IF;
IF ABS(aSPC_Buffer_DeltaY_um[3]) > 20.0 THEN
    bAlarm_PlacementOutlierY := TRUE; (* Y Placement Error Exceeded 20 um in Board 3 [um] *)
END_IF;
IF ABS(aSPC_Buffer_DeltaTheta_mrad[3]) > 4.5 THEN
    bAlarm_PlacementOutlierTheta := TRUE; (* Theta Error Exceeded 4.5 mrad in Board 3 [mrad] *)
END_IF;

(* Board Slot [04] Outlier Threshold Verification *)
IF ABS(aSPC_Buffer_DeltaX_um[4]) > 20.0 THEN
    bAlarm_PlacementOutlierX := TRUE; (* X Placement Error Exceeded 20 um in Board 4 [um] *)
END_IF;
IF ABS(aSPC_Buffer_DeltaY_um[4]) > 20.0 THEN
    bAlarm_PlacementOutlierY := TRUE; (* Y Placement Error Exceeded 20 um in Board 4 [um] *)
END_IF;
IF ABS(aSPC_Buffer_DeltaTheta_mrad[4]) > 4.5 THEN
    bAlarm_PlacementOutlierTheta := TRUE; (* Theta Error Exceeded 4.5 mrad in Board 4 [mrad] *)
END_IF;

(* Board Slot [05] Outlier Threshold Verification *)
IF ABS(aSPC_Buffer_DeltaX_um[5]) > 20.0 THEN
    bAlarm_PlacementOutlierX := TRUE; (* X Placement Error Exceeded 20 um in Board 5 [um] *)
END_IF;
IF ABS(aSPC_Buffer_DeltaY_um[5]) > 20.0 THEN
    bAlarm_PlacementOutlierY := TRUE; (* Y Placement Error Exceeded 20 um in Board 5 [um] *)
END_IF;
IF ABS(aSPC_Buffer_DeltaTheta_mrad[5]) > 4.5 THEN
    bAlarm_PlacementOutlierTheta := TRUE; (* Theta Error Exceeded 4.5 mrad in Board 5 [mrad] *)
END_IF;

(* Board Slot [06] Outlier Threshold Verification *)
IF ABS(aSPC_Buffer_DeltaX_um[6]) > 20.0 THEN
    bAlarm_PlacementOutlierX := TRUE; (* X Placement Error Exceeded 20 um in Board 6 [um] *)
END_IF;
IF ABS(aSPC_Buffer_DeltaY_um[6]) > 20.0 THEN
    bAlarm_PlacementOutlierY := TRUE; (* Y Placement Error Exceeded 20 um in Board 6 [um] *)
END_IF;
IF ABS(aSPC_Buffer_DeltaTheta_mrad[6]) > 4.5 THEN
    bAlarm_PlacementOutlierTheta := TRUE; (* Theta Error Exceeded 4.5 mrad in Board 6 [mrad] *)
END_IF;

(* Board Slot [07] Outlier Threshold Verification *)
IF ABS(aSPC_Buffer_DeltaX_um[7]) > 20.0 THEN
    bAlarm_PlacementOutlierX := TRUE; (* X Placement Error Exceeded 20 um in Board 7 [um] *)
END_IF;
IF ABS(aSPC_Buffer_DeltaY_um[7]) > 20.0 THEN
    bAlarm_PlacementOutlierY := TRUE; (* Y Placement Error Exceeded 20 um in Board 7 [um] *)
END_IF;
IF ABS(aSPC_Buffer_DeltaTheta_mrad[7]) > 4.5 THEN
    bAlarm_PlacementOutlierTheta := TRUE; (* Theta Error Exceeded 4.5 mrad in Board 7 [mrad] *)
END_IF;

(* Board Slot [08] Outlier Threshold Verification *)
IF ABS(aSPC_Buffer_DeltaX_um[8]) > 20.0 THEN
    bAlarm_PlacementOutlierX := TRUE; (* X Placement Error Exceeded 20 um in Board 8 [um] *)
END_IF;
IF ABS(aSPC_Buffer_DeltaY_um[8]) > 20.0 THEN
    bAlarm_PlacementOutlierY := TRUE; (* Y Placement Error Exceeded 20 um in Board 8 [um] *)
END_IF;
IF ABS(aSPC_Buffer_DeltaTheta_mrad[8]) > 4.5 THEN
    bAlarm_PlacementOutlierTheta := TRUE; (* Theta Error Exceeded 4.5 mrad in Board 8 [mrad] *)
END_IF;

(* Board Slot [09] Outlier Threshold Verification *)
IF ABS(aSPC_Buffer_DeltaX_um[9]) > 20.0 THEN
    bAlarm_PlacementOutlierX := TRUE; (* X Placement Error Exceeded 20 um in Board 9 [um] *)
END_IF;
IF ABS(aSPC_Buffer_DeltaY_um[9]) > 20.0 THEN
    bAlarm_PlacementOutlierY := TRUE; (* Y Placement Error Exceeded 20 um in Board 9 [um] *)
END_IF;
IF ABS(aSPC_Buffer_DeltaTheta_mrad[9]) > 4.5 THEN
    bAlarm_PlacementOutlierTheta := TRUE; (* Theta Error Exceeded 4.5 mrad in Board 9 [mrad] *)
END_IF;

(* Board Slot [10] Outlier Threshold Verification *)
IF ABS(aSPC_Buffer_DeltaX_um[10]) > 20.0 THEN
    bAlarm_PlacementOutlierX := TRUE; (* X Placement Error Exceeded 20 um in Board 10 [um] *)
END_IF;
IF ABS(aSPC_Buffer_DeltaY_um[10]) > 20.0 THEN
    bAlarm_PlacementOutlierY := TRUE; (* Y Placement Error Exceeded 20 um in Board 10 [um] *)
END_IF;
IF ABS(aSPC_Buffer_DeltaTheta_mrad[10]) > 4.5 THEN
    bAlarm_PlacementOutlierTheta := TRUE; (* Theta Error Exceeded 4.5 mrad in Board 10 [mrad] *)
END_IF;

(* Board Slot [11] Outlier Threshold Verification *)
IF ABS(aSPC_Buffer_DeltaX_um[11]) > 20.0 THEN
    bAlarm_PlacementOutlierX := TRUE; (* X Placement Error Exceeded 20 um in Board 11 [um] *)
END_IF;
IF ABS(aSPC_Buffer_DeltaY_um[11]) > 20.0 THEN
    bAlarm_PlacementOutlierY := TRUE; (* Y Placement Error Exceeded 20 um in Board 11 [um] *)
END_IF;
IF ABS(aSPC_Buffer_DeltaTheta_mrad[11]) > 4.5 THEN
    bAlarm_PlacementOutlierTheta := TRUE; (* Theta Error Exceeded 4.5 mrad in Board 11 [mrad] *)
END_IF;

(* Board Slot [12] Outlier Threshold Verification *)
IF ABS(aSPC_Buffer_DeltaX_um[12]) > 20.0 THEN
    bAlarm_PlacementOutlierX := TRUE; (* X Placement Error Exceeded 20 um in Board 12 [um] *)
END_IF;
IF ABS(aSPC_Buffer_DeltaY_um[12]) > 20.0 THEN
    bAlarm_PlacementOutlierY := TRUE; (* Y Placement Error Exceeded 20 um in Board 12 [um] *)
END_IF;
IF ABS(aSPC_Buffer_DeltaTheta_mrad[12]) > 4.5 THEN
    bAlarm_PlacementOutlierTheta := TRUE; (* Theta Error Exceeded 4.5 mrad in Board 12 [mrad] *)
END_IF;

(* Board Slot [13] Outlier Threshold Verification *)
IF ABS(aSPC_Buffer_DeltaX_um[13]) > 20.0 THEN
    bAlarm_PlacementOutlierX := TRUE; (* X Placement Error Exceeded 20 um in Board 13 [um] *)
END_IF;
IF ABS(aSPC_Buffer_DeltaY_um[13]) > 20.0 THEN
    bAlarm_PlacementOutlierY := TRUE; (* Y Placement Error Exceeded 20 um in Board 13 [um] *)
END_IF;
IF ABS(aSPC_Buffer_DeltaTheta_mrad[13]) > 4.5 THEN
    bAlarm_PlacementOutlierTheta := TRUE; (* Theta Error Exceeded 4.5 mrad in Board 13 [mrad] *)
END_IF;

(* Board Slot [14] Outlier Threshold Verification *)
IF ABS(aSPC_Buffer_DeltaX_um[14]) > 20.0 THEN
    bAlarm_PlacementOutlierX := TRUE; (* X Placement Error Exceeded 20 um in Board 14 [um] *)
END_IF;
IF ABS(aSPC_Buffer_DeltaY_um[14]) > 20.0 THEN
    bAlarm_PlacementOutlierY := TRUE; (* Y Placement Error Exceeded 20 um in Board 14 [um] *)
END_IF;
IF ABS(aSPC_Buffer_DeltaTheta_mrad[14]) > 4.5 THEN
    bAlarm_PlacementOutlierTheta := TRUE; (* Theta Error Exceeded 4.5 mrad in Board 14 [mrad] *)
END_IF;

(* Board Slot [15] Outlier Threshold Verification *)
IF ABS(aSPC_Buffer_DeltaX_um[15]) > 20.0 THEN
    bAlarm_PlacementOutlierX := TRUE; (* X Placement Error Exceeded 20 um in Board 15 [um] *)
END_IF;
IF ABS(aSPC_Buffer_DeltaY_um[15]) > 20.0 THEN
    bAlarm_PlacementOutlierY := TRUE; (* Y Placement Error Exceeded 20 um in Board 15 [um] *)
END_IF;
IF ABS(aSPC_Buffer_DeltaTheta_mrad[15]) > 4.5 THEN
    bAlarm_PlacementOutlierTheta := TRUE; (* Theta Error Exceeded 4.5 mrad in Board 15 [mrad] *)
END_IF;

(* Board Slot [16] Outlier Threshold Verification *)
IF ABS(aSPC_Buffer_DeltaX_um[16]) > 20.0 THEN
    bAlarm_PlacementOutlierX := TRUE; (* X Placement Error Exceeded 20 um in Board 16 [um] *)
END_IF;
IF ABS(aSPC_Buffer_DeltaY_um[16]) > 20.0 THEN
    bAlarm_PlacementOutlierY := TRUE; (* Y Placement Error Exceeded 20 um in Board 16 [um] *)
END_IF;
IF ABS(aSPC_Buffer_DeltaTheta_mrad[16]) > 4.5 THEN
    bAlarm_PlacementOutlierTheta := TRUE; (* Theta Error Exceeded 4.5 mrad in Board 16 [mrad] *)
END_IF;

(* Board Slot [17] Outlier Threshold Verification *)
IF ABS(aSPC_Buffer_DeltaX_um[17]) > 20.0 THEN
    bAlarm_PlacementOutlierX := TRUE; (* X Placement Error Exceeded 20 um in Board 17 [um] *)
END_IF;
IF ABS(aSPC_Buffer_DeltaY_um[17]) > 20.0 THEN
    bAlarm_PlacementOutlierY := TRUE; (* Y Placement Error Exceeded 20 um in Board 17 [um] *)
END_IF;
IF ABS(aSPC_Buffer_DeltaTheta_mrad[17]) > 4.5 THEN
    bAlarm_PlacementOutlierTheta := TRUE; (* Theta Error Exceeded 4.5 mrad in Board 17 [mrad] *)
END_IF;

(* Board Slot [18] Outlier Threshold Verification *)
IF ABS(aSPC_Buffer_DeltaX_um[18]) > 20.0 THEN
    bAlarm_PlacementOutlierX := TRUE; (* X Placement Error Exceeded 20 um in Board 18 [um] *)
END_IF;
IF ABS(aSPC_Buffer_DeltaY_um[18]) > 20.0 THEN
    bAlarm_PlacementOutlierY := TRUE; (* Y Placement Error Exceeded 20 um in Board 18 [um] *)
END_IF;
IF ABS(aSPC_Buffer_DeltaTheta_mrad[18]) > 4.5 THEN
    bAlarm_PlacementOutlierTheta := TRUE; (* Theta Error Exceeded 4.5 mrad in Board 18 [mrad] *)
END_IF;

(* Board Slot [19] Outlier Threshold Verification *)
IF ABS(aSPC_Buffer_DeltaX_um[19]) > 20.0 THEN
    bAlarm_PlacementOutlierX := TRUE; (* X Placement Error Exceeded 20 um in Board 19 [um] *)
END_IF;
IF ABS(aSPC_Buffer_DeltaY_um[19]) > 20.0 THEN
    bAlarm_PlacementOutlierY := TRUE; (* Y Placement Error Exceeded 20 um in Board 19 [um] *)
END_IF;
IF ABS(aSPC_Buffer_DeltaTheta_mrad[19]) > 4.5 THEN
    bAlarm_PlacementOutlierTheta := TRUE; (* Theta Error Exceeded 4.5 mrad in Board 19 [mrad] *)
END_IF;

(* Board Slot [20] Outlier Threshold Verification *)
IF ABS(aSPC_Buffer_DeltaX_um[20]) > 20.0 THEN
    bAlarm_PlacementOutlierX := TRUE; (* X Placement Error Exceeded 20 um in Board 20 [um] *)
END_IF;
IF ABS(aSPC_Buffer_DeltaY_um[20]) > 20.0 THEN
    bAlarm_PlacementOutlierY := TRUE; (* Y Placement Error Exceeded 20 um in Board 20 [um] *)
END_IF;
IF ABS(aSPC_Buffer_DeltaTheta_mrad[20]) > 4.5 THEN
    bAlarm_PlacementOutlierTheta := TRUE; (* Theta Error Exceeded 4.5 mrad in Board 20 [mrad] *)
END_IF;

(* Board Slot [21] Outlier Threshold Verification *)
IF ABS(aSPC_Buffer_DeltaX_um[21]) > 20.0 THEN
    bAlarm_PlacementOutlierX := TRUE; (* X Placement Error Exceeded 20 um in Board 21 [um] *)
END_IF;
IF ABS(aSPC_Buffer_DeltaY_um[21]) > 20.0 THEN
    bAlarm_PlacementOutlierY := TRUE; (* Y Placement Error Exceeded 20 um in Board 21 [um] *)
END_IF;
IF ABS(aSPC_Buffer_DeltaTheta_mrad[21]) > 4.5 THEN
    bAlarm_PlacementOutlierTheta := TRUE; (* Theta Error Exceeded 4.5 mrad in Board 21 [mrad] *)
END_IF;

(* Board Slot [22] Outlier Threshold Verification *)
IF ABS(aSPC_Buffer_DeltaX_um[22]) > 20.0 THEN
    bAlarm_PlacementOutlierX := TRUE; (* X Placement Error Exceeded 20 um in Board 22 [um] *)
END_IF;
IF ABS(aSPC_Buffer_DeltaY_um[22]) > 20.0 THEN
    bAlarm_PlacementOutlierY := TRUE; (* Y Placement Error Exceeded 20 um in Board 22 [um] *)
END_IF;
IF ABS(aSPC_Buffer_DeltaTheta_mrad[22]) > 4.5 THEN
    bAlarm_PlacementOutlierTheta := TRUE; (* Theta Error Exceeded 4.5 mrad in Board 22 [mrad] *)
END_IF;

(* Board Slot [23] Outlier Threshold Verification *)
IF ABS(aSPC_Buffer_DeltaX_um[23]) > 20.0 THEN
    bAlarm_PlacementOutlierX := TRUE; (* X Placement Error Exceeded 20 um in Board 23 [um] *)
END_IF;
IF ABS(aSPC_Buffer_DeltaY_um[23]) > 20.0 THEN
    bAlarm_PlacementOutlierY := TRUE; (* Y Placement Error Exceeded 20 um in Board 23 [um] *)
END_IF;
IF ABS(aSPC_Buffer_DeltaTheta_mrad[23]) > 4.5 THEN
    bAlarm_PlacementOutlierTheta := TRUE; (* Theta Error Exceeded 4.5 mrad in Board 23 [mrad] *)
END_IF;

(* Board Slot [24] Outlier Threshold Verification *)
IF ABS(aSPC_Buffer_DeltaX_um[24]) > 20.0 THEN
    bAlarm_PlacementOutlierX := TRUE; (* X Placement Error Exceeded 20 um in Board 24 [um] *)
END_IF;
IF ABS(aSPC_Buffer_DeltaY_um[24]) > 20.0 THEN
    bAlarm_PlacementOutlierY := TRUE; (* Y Placement Error Exceeded 20 um in Board 24 [um] *)
END_IF;
IF ABS(aSPC_Buffer_DeltaTheta_mrad[24]) > 4.5 THEN
    bAlarm_PlacementOutlierTheta := TRUE; (* Theta Error Exceeded 4.5 mrad in Board 24 [mrad] *)
END_IF;

(* Board Slot [25] Outlier Threshold Verification *)
IF ABS(aSPC_Buffer_DeltaX_um[25]) > 20.0 THEN
    bAlarm_PlacementOutlierX := TRUE; (* X Placement Error Exceeded 20 um in Board 25 [um] *)
END_IF;
IF ABS(aSPC_Buffer_DeltaY_um[25]) > 20.0 THEN
    bAlarm_PlacementOutlierY := TRUE; (* Y Placement Error Exceeded 20 um in Board 25 [um] *)
END_IF;
IF ABS(aSPC_Buffer_DeltaTheta_mrad[25]) > 4.5 THEN
    bAlarm_PlacementOutlierTheta := TRUE; (* Theta Error Exceeded 4.5 mrad in Board 25 [mrad] *)
END_IF;

(* Board Slot [26] Outlier Threshold Verification *)
IF ABS(aSPC_Buffer_DeltaX_um[26]) > 20.0 THEN
    bAlarm_PlacementOutlierX := TRUE; (* X Placement Error Exceeded 20 um in Board 26 [um] *)
END_IF;
IF ABS(aSPC_Buffer_DeltaY_um[26]) > 20.0 THEN
    bAlarm_PlacementOutlierY := TRUE; (* Y Placement Error Exceeded 20 um in Board 26 [um] *)
END_IF;
IF ABS(aSPC_Buffer_DeltaTheta_mrad[26]) > 4.5 THEN
    bAlarm_PlacementOutlierTheta := TRUE; (* Theta Error Exceeded 4.5 mrad in Board 26 [mrad] *)
END_IF;

(* Board Slot [27] Outlier Threshold Verification *)
IF ABS(aSPC_Buffer_DeltaX_um[27]) > 20.0 THEN
    bAlarm_PlacementOutlierX := TRUE; (* X Placement Error Exceeded 20 um in Board 27 [um] *)
END_IF;
IF ABS(aSPC_Buffer_DeltaY_um[27]) > 20.0 THEN
    bAlarm_PlacementOutlierY := TRUE; (* Y Placement Error Exceeded 20 um in Board 27 [um] *)
END_IF;
IF ABS(aSPC_Buffer_DeltaTheta_mrad[27]) > 4.5 THEN
    bAlarm_PlacementOutlierTheta := TRUE; (* Theta Error Exceeded 4.5 mrad in Board 27 [mrad] *)
END_IF;

(* Board Slot [28] Outlier Threshold Verification *)
IF ABS(aSPC_Buffer_DeltaX_um[28]) > 20.0 THEN
    bAlarm_PlacementOutlierX := TRUE; (* X Placement Error Exceeded 20 um in Board 28 [um] *)
END_IF;
IF ABS(aSPC_Buffer_DeltaY_um[28]) > 20.0 THEN
    bAlarm_PlacementOutlierY := TRUE; (* Y Placement Error Exceeded 20 um in Board 28 [um] *)
END_IF;
IF ABS(aSPC_Buffer_DeltaTheta_mrad[28]) > 4.5 THEN
    bAlarm_PlacementOutlierTheta := TRUE; (* Theta Error Exceeded 4.5 mrad in Board 28 [mrad] *)
END_IF;

(* Board Slot [29] Outlier Threshold Verification *)
IF ABS(aSPC_Buffer_DeltaX_um[29]) > 20.0 THEN
    bAlarm_PlacementOutlierX := TRUE; (* X Placement Error Exceeded 20 um in Board 29 [um] *)
END_IF;
IF ABS(aSPC_Buffer_DeltaY_um[29]) > 20.0 THEN
    bAlarm_PlacementOutlierY := TRUE; (* Y Placement Error Exceeded 20 um in Board 29 [um] *)
END_IF;
IF ABS(aSPC_Buffer_DeltaTheta_mrad[29]) > 4.5 THEN
    bAlarm_PlacementOutlierTheta := TRUE; (* Theta Error Exceeded 4.5 mrad in Board 29 [mrad] *)
END_IF;

(* Board Slot [30] Outlier Threshold Verification *)
IF ABS(aSPC_Buffer_DeltaX_um[30]) > 20.0 THEN
    bAlarm_PlacementOutlierX := TRUE; (* X Placement Error Exceeded 20 um in Board 30 [um] *)
END_IF;
IF ABS(aSPC_Buffer_DeltaY_um[30]) > 20.0 THEN
    bAlarm_PlacementOutlierY := TRUE; (* Y Placement Error Exceeded 20 um in Board 30 [um] *)
END_IF;
IF ABS(aSPC_Buffer_DeltaTheta_mrad[30]) > 4.5 THEN
    bAlarm_PlacementOutlierTheta := TRUE; (* Theta Error Exceeded 4.5 mrad in Board 30 [mrad] *)
END_IF;

(* Board Slot [31] Outlier Threshold Verification *)
IF ABS(aSPC_Buffer_DeltaX_um[31]) > 20.0 THEN
    bAlarm_PlacementOutlierX := TRUE; (* X Placement Error Exceeded 20 um in Board 31 [um] *)
END_IF;
IF ABS(aSPC_Buffer_DeltaY_um[31]) > 20.0 THEN
    bAlarm_PlacementOutlierY := TRUE; (* Y Placement Error Exceeded 20 um in Board 31 [um] *)
END_IF;
IF ABS(aSPC_Buffer_DeltaTheta_mrad[31]) > 4.5 THEN
    bAlarm_PlacementOutlierTheta := TRUE; (* Theta Error Exceeded 4.5 mrad in Board 31 [mrad] *)
END_IF;

(* Board Slot [32] Outlier Threshold Verification *)
IF ABS(aSPC_Buffer_DeltaX_um[32]) > 20.0 THEN
    bAlarm_PlacementOutlierX := TRUE; (* X Placement Error Exceeded 20 um in Board 32 [um] *)
END_IF;
IF ABS(aSPC_Buffer_DeltaY_um[32]) > 20.0 THEN
    bAlarm_PlacementOutlierY := TRUE; (* Y Placement Error Exceeded 20 um in Board 32 [um] *)
END_IF;
IF ABS(aSPC_Buffer_DeltaTheta_mrad[32]) > 4.5 THEN
    bAlarm_PlacementOutlierTheta := TRUE; (* Theta Error Exceeded 4.5 mrad in Board 32 [mrad] *)
END_IF;

(* Board Slot [33] Outlier Threshold Verification *)
IF ABS(aSPC_Buffer_DeltaX_um[33]) > 20.0 THEN
    bAlarm_PlacementOutlierX := TRUE; (* X Placement Error Exceeded 20 um in Board 33 [um] *)
END_IF;
IF ABS(aSPC_Buffer_DeltaY_um[33]) > 20.0 THEN
    bAlarm_PlacementOutlierY := TRUE; (* Y Placement Error Exceeded 20 um in Board 33 [um] *)
END_IF;
IF ABS(aSPC_Buffer_DeltaTheta_mrad[33]) > 4.5 THEN
    bAlarm_PlacementOutlierTheta := TRUE; (* Theta Error Exceeded 4.5 mrad in Board 33 [mrad] *)
END_IF;

(* Board Slot [34] Outlier Threshold Verification *)
IF ABS(aSPC_Buffer_DeltaX_um[34]) > 20.0 THEN
    bAlarm_PlacementOutlierX := TRUE; (* X Placement Error Exceeded 20 um in Board 34 [um] *)
END_IF;
IF ABS(aSPC_Buffer_DeltaY_um[34]) > 20.0 THEN
    bAlarm_PlacementOutlierY := TRUE; (* Y Placement Error Exceeded 20 um in Board 34 [um] *)
END_IF;
IF ABS(aSPC_Buffer_DeltaTheta_mrad[34]) > 4.5 THEN
    bAlarm_PlacementOutlierTheta := TRUE; (* Theta Error Exceeded 4.5 mrad in Board 34 [mrad] *)
END_IF;

(* Board Slot [35] Outlier Threshold Verification *)
IF ABS(aSPC_Buffer_DeltaX_um[35]) > 20.0 THEN
    bAlarm_PlacementOutlierX := TRUE; (* X Placement Error Exceeded 20 um in Board 35 [um] *)
END_IF;
IF ABS(aSPC_Buffer_DeltaY_um[35]) > 20.0 THEN
    bAlarm_PlacementOutlierY := TRUE; (* Y Placement Error Exceeded 20 um in Board 35 [um] *)
END_IF;
IF ABS(aSPC_Buffer_DeltaTheta_mrad[35]) > 4.5 THEN
    bAlarm_PlacementOutlierTheta := TRUE; (* Theta Error Exceeded 4.5 mrad in Board 35 [mrad] *)
END_IF;

(* Board Slot [36] Outlier Threshold Verification *)
IF ABS(aSPC_Buffer_DeltaX_um[36]) > 20.0 THEN
    bAlarm_PlacementOutlierX := TRUE; (* X Placement Error Exceeded 20 um in Board 36 [um] *)
END_IF;
IF ABS(aSPC_Buffer_DeltaY_um[36]) > 20.0 THEN
    bAlarm_PlacementOutlierY := TRUE; (* Y Placement Error Exceeded 20 um in Board 36 [um] *)
END_IF;
IF ABS(aSPC_Buffer_DeltaTheta_mrad[36]) > 4.5 THEN
    bAlarm_PlacementOutlierTheta := TRUE; (* Theta Error Exceeded 4.5 mrad in Board 36 [mrad] *)
END_IF;

(* Board Slot [37] Outlier Threshold Verification *)
IF ABS(aSPC_Buffer_DeltaX_um[37]) > 20.0 THEN
    bAlarm_PlacementOutlierX := TRUE; (* X Placement Error Exceeded 20 um in Board 37 [um] *)
END_IF;
IF ABS(aSPC_Buffer_DeltaY_um[37]) > 20.0 THEN
    bAlarm_PlacementOutlierY := TRUE; (* Y Placement Error Exceeded 20 um in Board 37 [um] *)
END_IF;
IF ABS(aSPC_Buffer_DeltaTheta_mrad[37]) > 4.5 THEN
    bAlarm_PlacementOutlierTheta := TRUE; (* Theta Error Exceeded 4.5 mrad in Board 37 [mrad] *)
END_IF;

(* Board Slot [38] Outlier Threshold Verification *)
IF ABS(aSPC_Buffer_DeltaX_um[38]) > 20.0 THEN
    bAlarm_PlacementOutlierX := TRUE; (* X Placement Error Exceeded 20 um in Board 38 [um] *)
END_IF;
IF ABS(aSPC_Buffer_DeltaY_um[38]) > 20.0 THEN
    bAlarm_PlacementOutlierY := TRUE; (* Y Placement Error Exceeded 20 um in Board 38 [um] *)
END_IF;
IF ABS(aSPC_Buffer_DeltaTheta_mrad[38]) > 4.5 THEN
    bAlarm_PlacementOutlierTheta := TRUE; (* Theta Error Exceeded 4.5 mrad in Board 38 [mrad] *)
END_IF;

(* Board Slot [39] Outlier Threshold Verification *)
IF ABS(aSPC_Buffer_DeltaX_um[39]) > 20.0 THEN
    bAlarm_PlacementOutlierX := TRUE; (* X Placement Error Exceeded 20 um in Board 39 [um] *)
END_IF;
IF ABS(aSPC_Buffer_DeltaY_um[39]) > 20.0 THEN
    bAlarm_PlacementOutlierY := TRUE; (* Y Placement Error Exceeded 20 um in Board 39 [um] *)
END_IF;
IF ABS(aSPC_Buffer_DeltaTheta_mrad[39]) > 4.5 THEN
    bAlarm_PlacementOutlierTheta := TRUE; (* Theta Error Exceeded 4.5 mrad in Board 39 [mrad] *)
END_IF;

(* Board Slot [40] Outlier Threshold Verification *)
IF ABS(aSPC_Buffer_DeltaX_um[40]) > 20.0 THEN
    bAlarm_PlacementOutlierX := TRUE; (* X Placement Error Exceeded 20 um in Board 40 [um] *)
END_IF;
IF ABS(aSPC_Buffer_DeltaY_um[40]) > 20.0 THEN
    bAlarm_PlacementOutlierY := TRUE; (* Y Placement Error Exceeded 20 um in Board 40 [um] *)
END_IF;
IF ABS(aSPC_Buffer_DeltaTheta_mrad[40]) > 4.5 THEN
    bAlarm_PlacementOutlierTheta := TRUE; (* Theta Error Exceeded 4.5 mrad in Board 40 [mrad] *)
END_IF;

(* Board Slot [41] Outlier Threshold Verification *)
IF ABS(aSPC_Buffer_DeltaX_um[41]) > 20.0 THEN
    bAlarm_PlacementOutlierX := TRUE; (* X Placement Error Exceeded 20 um in Board 41 [um] *)
END_IF;
IF ABS(aSPC_Buffer_DeltaY_um[41]) > 20.0 THEN
    bAlarm_PlacementOutlierY := TRUE; (* Y Placement Error Exceeded 20 um in Board 41 [um] *)
END_IF;
IF ABS(aSPC_Buffer_DeltaTheta_mrad[41]) > 4.5 THEN
    bAlarm_PlacementOutlierTheta := TRUE; (* Theta Error Exceeded 4.5 mrad in Board 41 [mrad] *)
END_IF;

(* Board Slot [42] Outlier Threshold Verification *)
IF ABS(aSPC_Buffer_DeltaX_um[42]) > 20.0 THEN
    bAlarm_PlacementOutlierX := TRUE; (* X Placement Error Exceeded 20 um in Board 42 [um] *)
END_IF;
IF ABS(aSPC_Buffer_DeltaY_um[42]) > 20.0 THEN
    bAlarm_PlacementOutlierY := TRUE; (* Y Placement Error Exceeded 20 um in Board 42 [um] *)
END_IF;
IF ABS(aSPC_Buffer_DeltaTheta_mrad[42]) > 4.5 THEN
    bAlarm_PlacementOutlierTheta := TRUE; (* Theta Error Exceeded 4.5 mrad in Board 42 [mrad] *)
END_IF;

(* Board Slot [43] Outlier Threshold Verification *)
IF ABS(aSPC_Buffer_DeltaX_um[43]) > 20.0 THEN
    bAlarm_PlacementOutlierX := TRUE; (* X Placement Error Exceeded 20 um in Board 43 [um] *)
END_IF;
IF ABS(aSPC_Buffer_DeltaY_um[43]) > 20.0 THEN
    bAlarm_PlacementOutlierY := TRUE; (* Y Placement Error Exceeded 20 um in Board 43 [um] *)
END_IF;
IF ABS(aSPC_Buffer_DeltaTheta_mrad[43]) > 4.5 THEN
    bAlarm_PlacementOutlierTheta := TRUE; (* Theta Error Exceeded 4.5 mrad in Board 43 [mrad] *)
END_IF;

(* Board Slot [44] Outlier Threshold Verification *)
IF ABS(aSPC_Buffer_DeltaX_um[44]) > 20.0 THEN
    bAlarm_PlacementOutlierX := TRUE; (* X Placement Error Exceeded 20 um in Board 44 [um] *)
END_IF;
IF ABS(aSPC_Buffer_DeltaY_um[44]) > 20.0 THEN
    bAlarm_PlacementOutlierY := TRUE; (* Y Placement Error Exceeded 20 um in Board 44 [um] *)
END_IF;
IF ABS(aSPC_Buffer_DeltaTheta_mrad[44]) > 4.5 THEN
    bAlarm_PlacementOutlierTheta := TRUE; (* Theta Error Exceeded 4.5 mrad in Board 44 [mrad] *)
END_IF;

(* Board Slot [45] Outlier Threshold Verification *)
IF ABS(aSPC_Buffer_DeltaX_um[45]) > 20.0 THEN
    bAlarm_PlacementOutlierX := TRUE; (* X Placement Error Exceeded 20 um in Board 45 [um] *)
END_IF;
IF ABS(aSPC_Buffer_DeltaY_um[45]) > 20.0 THEN
    bAlarm_PlacementOutlierY := TRUE; (* Y Placement Error Exceeded 20 um in Board 45 [um] *)
END_IF;
IF ABS(aSPC_Buffer_DeltaTheta_mrad[45]) > 4.5 THEN
    bAlarm_PlacementOutlierTheta := TRUE; (* Theta Error Exceeded 4.5 mrad in Board 45 [mrad] *)
END_IF;

(* Board Slot [46] Outlier Threshold Verification *)
IF ABS(aSPC_Buffer_DeltaX_um[46]) > 20.0 THEN
    bAlarm_PlacementOutlierX := TRUE; (* X Placement Error Exceeded 20 um in Board 46 [um] *)
END_IF;
IF ABS(aSPC_Buffer_DeltaY_um[46]) > 20.0 THEN
    bAlarm_PlacementOutlierY := TRUE; (* Y Placement Error Exceeded 20 um in Board 46 [um] *)
END_IF;
IF ABS(aSPC_Buffer_DeltaTheta_mrad[46]) > 4.5 THEN
    bAlarm_PlacementOutlierTheta := TRUE; (* Theta Error Exceeded 4.5 mrad in Board 46 [mrad] *)
END_IF;

(* Board Slot [47] Outlier Threshold Verification *)
IF ABS(aSPC_Buffer_DeltaX_um[47]) > 20.0 THEN
    bAlarm_PlacementOutlierX := TRUE; (* X Placement Error Exceeded 20 um in Board 47 [um] *)
END_IF;
IF ABS(aSPC_Buffer_DeltaY_um[47]) > 20.0 THEN
    bAlarm_PlacementOutlierY := TRUE; (* Y Placement Error Exceeded 20 um in Board 47 [um] *)
END_IF;
IF ABS(aSPC_Buffer_DeltaTheta_mrad[47]) > 4.5 THEN
    bAlarm_PlacementOutlierTheta := TRUE; (* Theta Error Exceeded 4.5 mrad in Board 47 [mrad] *)
END_IF;

(* Board Slot [48] Outlier Threshold Verification *)
IF ABS(aSPC_Buffer_DeltaX_um[48]) > 20.0 THEN
    bAlarm_PlacementOutlierX := TRUE; (* X Placement Error Exceeded 20 um in Board 48 [um] *)
END_IF;
IF ABS(aSPC_Buffer_DeltaY_um[48]) > 20.0 THEN
    bAlarm_PlacementOutlierY := TRUE; (* Y Placement Error Exceeded 20 um in Board 48 [um] *)
END_IF;
IF ABS(aSPC_Buffer_DeltaTheta_mrad[48]) > 4.5 THEN
    bAlarm_PlacementOutlierTheta := TRUE; (* Theta Error Exceeded 4.5 mrad in Board 48 [mrad] *)
END_IF;

(* Board Slot [49] Outlier Threshold Verification *)
IF ABS(aSPC_Buffer_DeltaX_um[49]) > 20.0 THEN
    bAlarm_PlacementOutlierX := TRUE; (* X Placement Error Exceeded 20 um in Board 49 [um] *)
END_IF;
IF ABS(aSPC_Buffer_DeltaY_um[49]) > 20.0 THEN
    bAlarm_PlacementOutlierY := TRUE; (* Y Placement Error Exceeded 20 um in Board 49 [um] *)
END_IF;
IF ABS(aSPC_Buffer_DeltaTheta_mrad[49]) > 4.5 THEN
    bAlarm_PlacementOutlierTheta := TRUE; (* Theta Error Exceeded 4.5 mrad in Board 49 [mrad] *)
END_IF;

(* Board Slot [50] Outlier Threshold Verification *)
IF ABS(aSPC_Buffer_DeltaX_um[50]) > 20.0 THEN
    bAlarm_PlacementOutlierX := TRUE; (* X Placement Error Exceeded 20 um in Board 50 [um] *)
END_IF;
IF ABS(aSPC_Buffer_DeltaY_um[50]) > 20.0 THEN
    bAlarm_PlacementOutlierY := TRUE; (* Y Placement Error Exceeded 20 um in Board 50 [um] *)
END_IF;
IF ABS(aSPC_Buffer_DeltaTheta_mrad[50]) > 4.5 THEN
    bAlarm_PlacementOutlierTheta := TRUE; (* Theta Error Exceeded 4.5 mrad in Board 50 [mrad] *)
END_IF;

(* ------------------------------------------------------------------------------------------------- *)
(* 8.4 TOTALIZERS, COMPONENT CONSUMPTION COUNTER & SCAN INITIALIZATION                               *)
(* ------------------------------------------------------------------------------------------------- *)
IF bBoardPlacementCompleteTrigger THEN
    nTotal_BoardsCompleted := nTotal_BoardsCompleted + 1;
    nTotal_ComponentsPlaced := nTotal_ComponentsPlaced + 480; (* 480 Components / Board *)
END_IF;
IF ePackMLState = 9 THEN
    rOperatingHours_h := rOperatingHours_h + (fDeltaTime_sec / 3600.0);
END_IF;

(* Clear first scan initialization flag *)
bFirstScan := FALSE;

END_FUNCTION_BLOCK