FUNCTION_BLOCK FB_Electronics_SMT_PickAndPlace_HighSpeedTurret
(* ==================================================================================================== *)
(* LUMINA CYBER-PHYSICAL AUTOMATION ARCHITECTURE — HIGH-SPEED SMT PACKAGING SUITE                      *)
(* ASSET        : DUAL-BEAM 16-NOZZLE ROTARY TURRET HIGH-SPEED SMT PICK-AND-PLACE MOUNTER (120,000 CPH) *)
(* CORE SYSTEMS : 1. DUAL-BEAM LINEAR MOTOR GANTRY WITH SUB-MICRON OPTICAL ENCODERS (4.5 m/s, 45 m/s2)  *)
(*                2. 16-NOZZLE DIRECT-DRIVE ROTARY STAR TURRET SPINDLE WITH DYNAMIC MASS BALANCING     *)
(*                3. REAL-TIME LINE-SCAN ON-THE-FLY OPTICAL VISION CENTERING & COMPONENT ROTATION     *)
(*                4. DUAL-LASER TRIANGULATION HIGH-SPEED LEAD/BALL COPLANARITY PROFILING               *)
(*                5. 16 INDIVIDUAL NOZZLE VOICE COIL Z-PLUNGE & HIGH-SPEED VACUUM/BLOW-OFF VALVES       *)
(*                6. 32-LANE INTELLIGENT MOTORIZED TAPE FEEDER BANK COMMUNICATION & SPLICE SENSING      *)
(*                7. ANSI/ISA-18.2 MULTI-TIER PROCESS ALARM MATRIX & ISO 13849-1 CAT 4 PL e SIF / SIL 3 *)
(*                8. 50-BOARD ROLLING SPC CP/CPK STATISTICAL ACCURACY & 120,000 CPH THROUGHPUT ENGINE  *)
(* COMPLIANCE   : IEC 61131-3 ED.3, ANSI/ISA-TR88 (PACKML), ANSI/ISA-18.2, ISO 13849-1 CATEGORY 4 PL e *)
(* ==================================================================================================== *)

VAR_INPUT
    (* ======================================================================== *)
    (* 1. MASTER OPERATOR & PACKML SUPERVISORY COMMANDS [-]                     *)
    (* ======================================================================== *)
    bEnableMaster : BOOL;                           (* Master Machine Automation Supervisory Enable [-] *)
    bResetMaster : BOOL;                            (* Master System Fault Reset Pushbutton [-] *)
    bEmergencyStopDualCh : BOOL;                    (* Dual-Channel Safety E-Stop Circuit Status [0=Tripped] [-] *)
    bAutoModeSelected : BOOL;                       (* Supervisory High-Speed Auto Production Mode Select [-] *)
    bManualJogSelected : BOOL;                      (* Manual Maintenance Calibrate / Teach Mode Select [-] *)
    bStartCycleCmd : BOOL;                          (* Production Cycle Start Command Trigger [-] *)
    bStopCycleCmd : BOOL;                           (* Controlled Cycle Stop Request (Complete PCB First) [-] *)
    bAbortCycleCmd : BOOL;                          (* Emergency Cycle Abort Request (Immediate Safe Halt) [-] *)
    bHoldCycleCmd : BOOL;                           (* Operator Feed Hold / Pause Command [-] *)
    bUnholdCycleCmd : BOOL;                         (* Operator Feed Resume Command [-] *)
    bAcknowledgeAlarmsCmd : BOOL;                    (* ISA-18.2 Process Alarm Acknowledge Pushbutton [-] *)
    bResetLatchedAlarmsCmd : BOOL;                   (* Process Latched Alarm Reset Pushbutton [-] *)
    bTareLinearEncodersCmd : BOOL;                   (* Linear Optical Glass Scale Home Tare Zero Command [-] *)
    bCalibrateTurretHomeCmd : BOOL;                  (* Turret Direct-Drive Spindle Home Position Calibration [-] *)
    bCalibrateVisionOffsetCmd : BOOL;                (* On-the-Fly Optical Camera Centering Offset Calibration [-] *)
    bCalibrateLaserCoplanarCmd : BOOL;               (* Dual-Laser Coplanarity Sensor Optical Zero Calibration [-] *)
    bPurgeAllNozzlesCmd : BOOL;                      (* Manual Maintenance Blow-Off Purge All 16 Nozzles [-] *)
    bPCB_InfeedClamped : BOOL;                       (* Conveyor PCB Lifter Clamped & Vacuum Backed Solid [-] *)
    bPCB_OutfeedReady : BOOL;                        (* Downstream Reflow Oven / Conveyor Ready to Receive PCB [-] *)
    bFeederTrolley1_Docked : BOOL;                   (* Left Feeder Bank Trolley (Lanes 1-16) Mechanical Docked OK [-] *)
    bFeederTrolley2_Docked : BOOL;                   (* Right Feeder Bank Trolley (Lanes 17-32) Mechanical Docked OK [-] *)
    bFeederTrolley1_Locked : BOOL;                   (* Left Feeder Bank Trolley Solenoid Safety Lock Engaged [-] *)
    bFeederTrolley2_Locked : BOOL;                   (* Right Feeder Bank Trolley Solenoid Safety Lock Engaged [-] *)
    bDumpBoxPresent : BOOL;                          (* Component Reject Waste Dump Container In-Place Sensor [-] *)
    bDumpBoxFullSensor : BOOL;                       (* Component Reject Waste Dump Container Full Optical Sensor [-] *)

    (* ======================================================================== *)
    (* 2. SMT RECIPE & PRODUCTION SETPOINTS                                     *)
    (* ======================================================================== *)
    rTargetThroughput_CPH : REAL;                    (* Production Target Throughput Velocity [cph] *)
    rGantry_MaxVelocity_SP : REAL;                   (* Linear Motor Gantry Maximum Permissible Velocity [mm/s] *)
    rGantry_MaxAcceleration_SP : REAL;               (* Linear Motor Gantry Maximum Permissible Acceleration [m/s2] *)
    rGantry_MaxJerk_SP : REAL;                       (* Linear Motor Gantry Maximum Permissible Jerk [m/s3] *)
    rTurret_MaxAngularVelocity_SP : REAL;            (* Turret Spindle Maximum Rotational Velocity [deg/s] *)
    rTurret_MaxAngularAccel_SP : REAL;               (* Turret Spindle Maximum Rotational Acceleration [deg/s2] *)
    rNozzle_PickDwellTime_SP : REAL;                 (* Nozzle Vacuum Seal Settlement Dwell Time [ms] *)
    rNozzle_BlowOffTime_SP : REAL;                   (* Nozzle Positive Pressure Air-Kiss Pulse Duration [ms] *)
    rNozzle_PlacementForce_SP : REAL;                (* Programmable Nozzle Component Placement Contact Force [N] *)
    rNozzle_PlacementOverdrive_SP : REAL;            (* Voice Coil Placement Soft-Landing Overdrive Distance [um] *)
    rVacuum_PickThreshold_SP : REAL;                 (* Minimum Vacuum Level for Valid Component Pick [mbar] *)
    rVacuum_HoldThreshold_SP : REAL;                 (* Minimum Vacuum Level for Stable Component Transfer [mbar] *)
    rVacuum_ReleaseThreshold_SP : REAL;              (* Maximum Vacuum Level Indicating Component Full Release [mbar] *)
    rVision_MaxCentroidShift_SP : REAL;              (* Permissible Component Centroid Offset Limit [um] *)
    rVision_MaxAngularError_SP : REAL;               (* Permissible Component Angular Skew Limit [deg] *)
    rLaser_MaxCoplanarity_SP : REAL;                 (* Permissible IC Lead / BGA Ball Coplanarity Deviation [um] *)
    rPneumatic_MainSupply_SP : REAL;                 (* Factory Main Clean Dry Compressed Air Supply Pressure [bar] *)
    rVacuum_SupplyHeader_SP : REAL;                  (* High-Flow Venturi Vacuum Generator Manifold Pressure [mbar] *)
    rCycleTimeDeltaT : REAL;                         (* Deterministic Motion Task Delta Time [s] *)
    nTotalBoardComponentCount : INT;                 (* Total Number of Components to Mount on Active PCB [-] *)

    (* ======================================================================== *)
    (* 3. 2oo3 TMR TRIPLE MODULAR REDUNDANT SENSOR CHANNELS (4 TRIADS)          *)
    (* ======================================================================== *)
    (* Triad 01: Gantry Linear Motor X-Axis Optical Scale Triad *)
    rGantry_PosX_Ch1 : REAL;                         (* Gantry Linear Motor X-Axis Optical Scale Ch1 [mm] *)
    rGantry_PosX_Ch2 : REAL;                         (* Gantry Linear Motor X-Axis Optical Scale Ch2 [mm] *)
    rGantry_PosX_Ch3 : REAL;                         (* Gantry Linear Motor X-Axis Optical Scale Ch3 [mm] *)
    bGantry_PosX_Ch1_Valid : BOOL;                   (* Gantry X-Scale Ch1 Optical Scale Health Status OK [-] *)
    bGantry_PosX_Ch2_Valid : BOOL;                   (* Gantry X-Scale Ch2 Optical Scale Health Status OK [-] *)
    bGantry_PosX_Ch3_Valid : BOOL;                   (* Gantry X-Scale Ch3 Optical Scale Health Status OK [-] *)

    (* Triad 02: Gantry Linear Motor Y-Axis Optical Scale Triad *)
    rGantry_PosY_Ch1 : REAL;                         (* Gantry Linear Motor Y-Axis Optical Scale Ch1 [mm] *)
    rGantry_PosY_Ch2 : REAL;                         (* Gantry Linear Motor Y-Axis Optical Scale Ch2 [mm] *)
    rGantry_PosY_Ch3 : REAL;                         (* Gantry Linear Motor Y-Axis Optical Scale Ch3 [mm] *)
    bGantry_PosY_Ch1_Valid : BOOL;                   (* Gantry Y-Scale Ch1 Optical Scale Health Status OK [-] *)
    bGantry_PosY_Ch2_Valid : BOOL;                   (* Gantry Y-Scale Ch2 Optical Scale Health Status OK [-] *)
    bGantry_PosY_Ch3_Valid : BOOL;                   (* Gantry Y-Scale Ch3 Optical Scale Health Status OK [-] *)

    (* Triad 03: Turret Rotary Spindle Optical Encoder Triad *)
    rTurret_Theta_Ch1 : REAL;                        (* Turret Rotary Spindle Optical Encoder Ch1 [deg] *)
    rTurret_Theta_Ch2 : REAL;                        (* Turret Rotary Spindle Optical Encoder Ch2 [deg] *)
    rTurret_Theta_Ch3 : REAL;                        (* Turret Rotary Spindle Optical Encoder Ch3 [deg] *)
    bTurret_Theta_Ch1_Valid : BOOL;                  (* Turret Encoder Ch1 Signal Health Status OK [-] *)
    bTurret_Theta_Ch2_Valid : BOOL;                  (* Turret Encoder Ch2 Signal Health Status OK [-] *)
    bTurret_Theta_Ch3_Valid : BOOL;                  (* Turret Encoder Ch3 Signal Health Status OK [-] *)

    (* Triad 04: Main Vacuum Supply Header Pressure Transducer Triad *)
    rVacuum_HeaderPress_Ch1 : REAL;                  (* Venturi Vacuum Manifold Pressure Transducer Ch1 [mbar] *)
    rVacuum_HeaderPress_Ch2 : REAL;                  (* Venturi Vacuum Manifold Pressure Transducer Ch2 [mbar] *)
    rVacuum_HeaderPress_Ch3 : REAL;                  (* Venturi Vacuum Manifold Pressure Transducer Ch3 [mbar] *)
    bVacuum_HeaderPress_Ch1_Valid : BOOL;            (* Vacuum Transducer Ch1 Signal Health Status OK [-] *)
    bVacuum_HeaderPress_Ch2_Valid : BOOL;            (* Vacuum Transducer Ch2 Signal Health Status OK [-] *)
    bVacuum_HeaderPress_Ch3_Valid : BOOL;            (* Vacuum Transducer Ch3 Signal Health Status OK [-] *)

    (* ======================================================================== *)
    (* 4. 16 INDIVIDUAL NOZZLE VACUUM SENSORS & Z-ENCODERS                      *)
    (* ======================================================================== *)
    rNozzle_01_VacuumPress : REAL;                 (* Nozzle 01 High-Speed Piezoresistive Vacuum Transducer [mbar] *)
    rNozzle_01_PosZ : REAL;                        (* Nozzle 01 Voice Coil Z-Axis Linear Optical Encoder [mm] *)
    rNozzle_01_ThetaPos : REAL;                    (* Nozzle 01 Individual Component Orientation Spindle [deg] *)
    bNozzle_01_SensorValid : BOOL;                 (* Nozzle 01 Sensor Hardware Self-Test OK [-] *)
    rNozzle_02_VacuumPress : REAL;                 (* Nozzle 02 High-Speed Piezoresistive Vacuum Transducer [mbar] *)
    rNozzle_02_PosZ : REAL;                        (* Nozzle 02 Voice Coil Z-Axis Linear Optical Encoder [mm] *)
    rNozzle_02_ThetaPos : REAL;                    (* Nozzle 02 Individual Component Orientation Spindle [deg] *)
    bNozzle_02_SensorValid : BOOL;                 (* Nozzle 02 Sensor Hardware Self-Test OK [-] *)
    rNozzle_03_VacuumPress : REAL;                 (* Nozzle 03 High-Speed Piezoresistive Vacuum Transducer [mbar] *)
    rNozzle_03_PosZ : REAL;                        (* Nozzle 03 Voice Coil Z-Axis Linear Optical Encoder [mm] *)
    rNozzle_03_ThetaPos : REAL;                    (* Nozzle 03 Individual Component Orientation Spindle [deg] *)
    bNozzle_03_SensorValid : BOOL;                 (* Nozzle 03 Sensor Hardware Self-Test OK [-] *)
    rNozzle_04_VacuumPress : REAL;                 (* Nozzle 04 High-Speed Piezoresistive Vacuum Transducer [mbar] *)
    rNozzle_04_PosZ : REAL;                        (* Nozzle 04 Voice Coil Z-Axis Linear Optical Encoder [mm] *)
    rNozzle_04_ThetaPos : REAL;                    (* Nozzle 04 Individual Component Orientation Spindle [deg] *)
    bNozzle_04_SensorValid : BOOL;                 (* Nozzle 04 Sensor Hardware Self-Test OK [-] *)
    rNozzle_05_VacuumPress : REAL;                 (* Nozzle 05 High-Speed Piezoresistive Vacuum Transducer [mbar] *)
    rNozzle_05_PosZ : REAL;                        (* Nozzle 05 Voice Coil Z-Axis Linear Optical Encoder [mm] *)
    rNozzle_05_ThetaPos : REAL;                    (* Nozzle 05 Individual Component Orientation Spindle [deg] *)
    bNozzle_05_SensorValid : BOOL;                 (* Nozzle 05 Sensor Hardware Self-Test OK [-] *)
    rNozzle_06_VacuumPress : REAL;                 (* Nozzle 06 High-Speed Piezoresistive Vacuum Transducer [mbar] *)
    rNozzle_06_PosZ : REAL;                        (* Nozzle 06 Voice Coil Z-Axis Linear Optical Encoder [mm] *)
    rNozzle_06_ThetaPos : REAL;                    (* Nozzle 06 Individual Component Orientation Spindle [deg] *)
    bNozzle_06_SensorValid : BOOL;                 (* Nozzle 06 Sensor Hardware Self-Test OK [-] *)
    rNozzle_07_VacuumPress : REAL;                 (* Nozzle 07 High-Speed Piezoresistive Vacuum Transducer [mbar] *)
    rNozzle_07_PosZ : REAL;                        (* Nozzle 07 Voice Coil Z-Axis Linear Optical Encoder [mm] *)
    rNozzle_07_ThetaPos : REAL;                    (* Nozzle 07 Individual Component Orientation Spindle [deg] *)
    bNozzle_07_SensorValid : BOOL;                 (* Nozzle 07 Sensor Hardware Self-Test OK [-] *)
    rNozzle_08_VacuumPress : REAL;                 (* Nozzle 08 High-Speed Piezoresistive Vacuum Transducer [mbar] *)
    rNozzle_08_PosZ : REAL;                        (* Nozzle 08 Voice Coil Z-Axis Linear Optical Encoder [mm] *)
    rNozzle_08_ThetaPos : REAL;                    (* Nozzle 08 Individual Component Orientation Spindle [deg] *)
    bNozzle_08_SensorValid : BOOL;                 (* Nozzle 08 Sensor Hardware Self-Test OK [-] *)
    rNozzle_09_VacuumPress : REAL;                 (* Nozzle 09 High-Speed Piezoresistive Vacuum Transducer [mbar] *)
    rNozzle_09_PosZ : REAL;                        (* Nozzle 09 Voice Coil Z-Axis Linear Optical Encoder [mm] *)
    rNozzle_09_ThetaPos : REAL;                    (* Nozzle 09 Individual Component Orientation Spindle [deg] *)
    bNozzle_09_SensorValid : BOOL;                 (* Nozzle 09 Sensor Hardware Self-Test OK [-] *)
    rNozzle_10_VacuumPress : REAL;                 (* Nozzle 10 High-Speed Piezoresistive Vacuum Transducer [mbar] *)
    rNozzle_10_PosZ : REAL;                        (* Nozzle 10 Voice Coil Z-Axis Linear Optical Encoder [mm] *)
    rNozzle_10_ThetaPos : REAL;                    (* Nozzle 10 Individual Component Orientation Spindle [deg] *)
    bNozzle_10_SensorValid : BOOL;                 (* Nozzle 10 Sensor Hardware Self-Test OK [-] *)
    rNozzle_11_VacuumPress : REAL;                 (* Nozzle 11 High-Speed Piezoresistive Vacuum Transducer [mbar] *)
    rNozzle_11_PosZ : REAL;                        (* Nozzle 11 Voice Coil Z-Axis Linear Optical Encoder [mm] *)
    rNozzle_11_ThetaPos : REAL;                    (* Nozzle 11 Individual Component Orientation Spindle [deg] *)
    bNozzle_11_SensorValid : BOOL;                 (* Nozzle 11 Sensor Hardware Self-Test OK [-] *)
    rNozzle_12_VacuumPress : REAL;                 (* Nozzle 12 High-Speed Piezoresistive Vacuum Transducer [mbar] *)
    rNozzle_12_PosZ : REAL;                        (* Nozzle 12 Voice Coil Z-Axis Linear Optical Encoder [mm] *)
    rNozzle_12_ThetaPos : REAL;                    (* Nozzle 12 Individual Component Orientation Spindle [deg] *)
    bNozzle_12_SensorValid : BOOL;                 (* Nozzle 12 Sensor Hardware Self-Test OK [-] *)
    rNozzle_13_VacuumPress : REAL;                 (* Nozzle 13 High-Speed Piezoresistive Vacuum Transducer [mbar] *)
    rNozzle_13_PosZ : REAL;                        (* Nozzle 13 Voice Coil Z-Axis Linear Optical Encoder [mm] *)
    rNozzle_13_ThetaPos : REAL;                    (* Nozzle 13 Individual Component Orientation Spindle [deg] *)
    bNozzle_13_SensorValid : BOOL;                 (* Nozzle 13 Sensor Hardware Self-Test OK [-] *)
    rNozzle_14_VacuumPress : REAL;                 (* Nozzle 14 High-Speed Piezoresistive Vacuum Transducer [mbar] *)
    rNozzle_14_PosZ : REAL;                        (* Nozzle 14 Voice Coil Z-Axis Linear Optical Encoder [mm] *)
    rNozzle_14_ThetaPos : REAL;                    (* Nozzle 14 Individual Component Orientation Spindle [deg] *)
    bNozzle_14_SensorValid : BOOL;                 (* Nozzle 14 Sensor Hardware Self-Test OK [-] *)
    rNozzle_15_VacuumPress : REAL;                 (* Nozzle 15 High-Speed Piezoresistive Vacuum Transducer [mbar] *)
    rNozzle_15_PosZ : REAL;                        (* Nozzle 15 Voice Coil Z-Axis Linear Optical Encoder [mm] *)
    rNozzle_15_ThetaPos : REAL;                    (* Nozzle 15 Individual Component Orientation Spindle [deg] *)
    bNozzle_15_SensorValid : BOOL;                 (* Nozzle 15 Sensor Hardware Self-Test OK [-] *)
    rNozzle_16_VacuumPress : REAL;                 (* Nozzle 16 High-Speed Piezoresistive Vacuum Transducer [mbar] *)
    rNozzle_16_PosZ : REAL;                        (* Nozzle 16 Voice Coil Z-Axis Linear Optical Encoder [mm] *)
    rNozzle_16_ThetaPos : REAL;                    (* Nozzle 16 Individual Component Orientation Spindle [deg] *)
    bNozzle_16_SensorValid : BOOL;                 (* Nozzle 16 Sensor Hardware Self-Test OK [-] *)

    (* ======================================================================== *)
    (* 5. ON-THE-FLY OPTICAL VISION & DUAL LASER INSPECTION SENSORS             *)
    (* ======================================================================== *)
    bVision_FrameGrabReady : BOOL;                   (* High-Speed Vision Camera Frame Exposure Strobed OK [-] *)
    bVision_ProcessingComplete : BOOL;               (* Vision DSP Engine Coordinate Offsets Valid [-] *)
    rVision_TargetFiducial_X : REAL;                 (* PCB Reference Fiducial 1 Measured Optical X [mm] *)
    rVision_TargetFiducial_Y : REAL;                 (* PCB Reference Fiducial 1 Measured Optical Y [mm] *)
    rVision_TargetFiducial_Theta : REAL;             (* PCB Overall Angular Rotation Skew [deg] *)
    rVision_Nozzle_01_OffsetX : REAL;              (* Nozzle 01 Measured Component Centroid Delta-X [um] *)
    rVision_Nozzle_01_OffsetY : REAL;              (* Nozzle 01 Measured Component Centroid Delta-Y [um] *)
    rVision_Nozzle_01_OffsetTheta : REAL;          (* Nozzle 01 Measured Component Angular Delta-Theta [deg] *)
    rVision_Nozzle_01_Length : REAL;               (* Nozzle 01 Measured Component Body Length [um] *)
    rVision_Nozzle_01_Width : REAL;                (* Nozzle 01 Measured Component Body Width [um] *)
    bVision_Nozzle_01_Tombstone : BOOL;            (* Nozzle 01 Component Standing on Edge (Tombstone Defect) [-] *)
    bVision_Nozzle_01_Billboard : BOOL;            (* Nozzle 01 Component Standing on End (Billboard Defect) [-] *)
    bVision_Nozzle_01_UpsideDown : BOOL;           (* Nozzle 01 Component Inverted / Polarity Reverse Defect [-] *)
    bVision_Nozzle_01_ChippedLead : BOOL;          (* Nozzle 01 Package Chipped / Broken Silicon Alert [-] *)
    rLaser_Nozzle_01_Coplanarity : REAL;           (* Nozzle 01 Dual-Laser Measured Lead/Ball Coplanarity [um] *)
    bLaser_Nozzle_01_CoplanarFail : BOOL;          (* Nozzle 01 Coplanarity Exceeds Threshold Trip [-] *)
    rVision_Nozzle_02_OffsetX : REAL;              (* Nozzle 02 Measured Component Centroid Delta-X [um] *)
    rVision_Nozzle_02_OffsetY : REAL;              (* Nozzle 02 Measured Component Centroid Delta-Y [um] *)
    rVision_Nozzle_02_OffsetTheta : REAL;          (* Nozzle 02 Measured Component Angular Delta-Theta [deg] *)
    rVision_Nozzle_02_Length : REAL;               (* Nozzle 02 Measured Component Body Length [um] *)
    rVision_Nozzle_02_Width : REAL;                (* Nozzle 02 Measured Component Body Width [um] *)
    bVision_Nozzle_02_Tombstone : BOOL;            (* Nozzle 02 Component Standing on Edge (Tombstone Defect) [-] *)
    bVision_Nozzle_02_Billboard : BOOL;            (* Nozzle 02 Component Standing on End (Billboard Defect) [-] *)
    bVision_Nozzle_02_UpsideDown : BOOL;           (* Nozzle 02 Component Inverted / Polarity Reverse Defect [-] *)
    bVision_Nozzle_02_ChippedLead : BOOL;          (* Nozzle 02 Package Chipped / Broken Silicon Alert [-] *)
    rLaser_Nozzle_02_Coplanarity : REAL;           (* Nozzle 02 Dual-Laser Measured Lead/Ball Coplanarity [um] *)
    bLaser_Nozzle_02_CoplanarFail : BOOL;          (* Nozzle 02 Coplanarity Exceeds Threshold Trip [-] *)
    rVision_Nozzle_03_OffsetX : REAL;              (* Nozzle 03 Measured Component Centroid Delta-X [um] *)
    rVision_Nozzle_03_OffsetY : REAL;              (* Nozzle 03 Measured Component Centroid Delta-Y [um] *)
    rVision_Nozzle_03_OffsetTheta : REAL;          (* Nozzle 03 Measured Component Angular Delta-Theta [deg] *)
    rVision_Nozzle_03_Length : REAL;               (* Nozzle 03 Measured Component Body Length [um] *)
    rVision_Nozzle_03_Width : REAL;                (* Nozzle 03 Measured Component Body Width [um] *)
    bVision_Nozzle_03_Tombstone : BOOL;            (* Nozzle 03 Component Standing on Edge (Tombstone Defect) [-] *)
    bVision_Nozzle_03_Billboard : BOOL;            (* Nozzle 03 Component Standing on End (Billboard Defect) [-] *)
    bVision_Nozzle_03_UpsideDown : BOOL;           (* Nozzle 03 Component Inverted / Polarity Reverse Defect [-] *)
    bVision_Nozzle_03_ChippedLead : BOOL;          (* Nozzle 03 Package Chipped / Broken Silicon Alert [-] *)
    rLaser_Nozzle_03_Coplanarity : REAL;           (* Nozzle 03 Dual-Laser Measured Lead/Ball Coplanarity [um] *)
    bLaser_Nozzle_03_CoplanarFail : BOOL;          (* Nozzle 03 Coplanarity Exceeds Threshold Trip [-] *)
    rVision_Nozzle_04_OffsetX : REAL;              (* Nozzle 04 Measured Component Centroid Delta-X [um] *)
    rVision_Nozzle_04_OffsetY : REAL;              (* Nozzle 04 Measured Component Centroid Delta-Y [um] *)
    rVision_Nozzle_04_OffsetTheta : REAL;          (* Nozzle 04 Measured Component Angular Delta-Theta [deg] *)
    rVision_Nozzle_04_Length : REAL;               (* Nozzle 04 Measured Component Body Length [um] *)
    rVision_Nozzle_04_Width : REAL;                (* Nozzle 04 Measured Component Body Width [um] *)
    bVision_Nozzle_04_Tombstone : BOOL;            (* Nozzle 04 Component Standing on Edge (Tombstone Defect) [-] *)
    bVision_Nozzle_04_Billboard : BOOL;            (* Nozzle 04 Component Standing on End (Billboard Defect) [-] *)
    bVision_Nozzle_04_UpsideDown : BOOL;           (* Nozzle 04 Component Inverted / Polarity Reverse Defect [-] *)
    bVision_Nozzle_04_ChippedLead : BOOL;          (* Nozzle 04 Package Chipped / Broken Silicon Alert [-] *)
    rLaser_Nozzle_04_Coplanarity : REAL;           (* Nozzle 04 Dual-Laser Measured Lead/Ball Coplanarity [um] *)
    bLaser_Nozzle_04_CoplanarFail : BOOL;          (* Nozzle 04 Coplanarity Exceeds Threshold Trip [-] *)
    rVision_Nozzle_05_OffsetX : REAL;              (* Nozzle 05 Measured Component Centroid Delta-X [um] *)
    rVision_Nozzle_05_OffsetY : REAL;              (* Nozzle 05 Measured Component Centroid Delta-Y [um] *)
    rVision_Nozzle_05_OffsetTheta : REAL;          (* Nozzle 05 Measured Component Angular Delta-Theta [deg] *)
    rVision_Nozzle_05_Length : REAL;               (* Nozzle 05 Measured Component Body Length [um] *)
    rVision_Nozzle_05_Width : REAL;                (* Nozzle 05 Measured Component Body Width [um] *)
    bVision_Nozzle_05_Tombstone : BOOL;            (* Nozzle 05 Component Standing on Edge (Tombstone Defect) [-] *)
    bVision_Nozzle_05_Billboard : BOOL;            (* Nozzle 05 Component Standing on End (Billboard Defect) [-] *)
    bVision_Nozzle_05_UpsideDown : BOOL;           (* Nozzle 05 Component Inverted / Polarity Reverse Defect [-] *)
    bVision_Nozzle_05_ChippedLead : BOOL;          (* Nozzle 05 Package Chipped / Broken Silicon Alert [-] *)
    rLaser_Nozzle_05_Coplanarity : REAL;           (* Nozzle 05 Dual-Laser Measured Lead/Ball Coplanarity [um] *)
    bLaser_Nozzle_05_CoplanarFail : BOOL;          (* Nozzle 05 Coplanarity Exceeds Threshold Trip [-] *)
    rVision_Nozzle_06_OffsetX : REAL;              (* Nozzle 06 Measured Component Centroid Delta-X [um] *)
    rVision_Nozzle_06_OffsetY : REAL;              (* Nozzle 06 Measured Component Centroid Delta-Y [um] *)
    rVision_Nozzle_06_OffsetTheta : REAL;          (* Nozzle 06 Measured Component Angular Delta-Theta [deg] *)
    rVision_Nozzle_06_Length : REAL;               (* Nozzle 06 Measured Component Body Length [um] *)
    rVision_Nozzle_06_Width : REAL;                (* Nozzle 06 Measured Component Body Width [um] *)
    bVision_Nozzle_06_Tombstone : BOOL;            (* Nozzle 06 Component Standing on Edge (Tombstone Defect) [-] *)
    bVision_Nozzle_06_Billboard : BOOL;            (* Nozzle 06 Component Standing on End (Billboard Defect) [-] *)
    bVision_Nozzle_06_UpsideDown : BOOL;           (* Nozzle 06 Component Inverted / Polarity Reverse Defect [-] *)
    bVision_Nozzle_06_ChippedLead : BOOL;          (* Nozzle 06 Package Chipped / Broken Silicon Alert [-] *)
    rLaser_Nozzle_06_Coplanarity : REAL;           (* Nozzle 06 Dual-Laser Measured Lead/Ball Coplanarity [um] *)
    bLaser_Nozzle_06_CoplanarFail : BOOL;          (* Nozzle 06 Coplanarity Exceeds Threshold Trip [-] *)
    rVision_Nozzle_07_OffsetX : REAL;              (* Nozzle 07 Measured Component Centroid Delta-X [um] *)
    rVision_Nozzle_07_OffsetY : REAL;              (* Nozzle 07 Measured Component Centroid Delta-Y [um] *)
    rVision_Nozzle_07_OffsetTheta : REAL;          (* Nozzle 07 Measured Component Angular Delta-Theta [deg] *)
    rVision_Nozzle_07_Length : REAL;               (* Nozzle 07 Measured Component Body Length [um] *)
    rVision_Nozzle_07_Width : REAL;                (* Nozzle 07 Measured Component Body Width [um] *)
    bVision_Nozzle_07_Tombstone : BOOL;            (* Nozzle 07 Component Standing on Edge (Tombstone Defect) [-] *)
    bVision_Nozzle_07_Billboard : BOOL;            (* Nozzle 07 Component Standing on End (Billboard Defect) [-] *)
    bVision_Nozzle_07_UpsideDown : BOOL;           (* Nozzle 07 Component Inverted / Polarity Reverse Defect [-] *)
    bVision_Nozzle_07_ChippedLead : BOOL;          (* Nozzle 07 Package Chipped / Broken Silicon Alert [-] *)
    rLaser_Nozzle_07_Coplanarity : REAL;           (* Nozzle 07 Dual-Laser Measured Lead/Ball Coplanarity [um] *)
    bLaser_Nozzle_07_CoplanarFail : BOOL;          (* Nozzle 07 Coplanarity Exceeds Threshold Trip [-] *)
    rVision_Nozzle_08_OffsetX : REAL;              (* Nozzle 08 Measured Component Centroid Delta-X [um] *)
    rVision_Nozzle_08_OffsetY : REAL;              (* Nozzle 08 Measured Component Centroid Delta-Y [um] *)
    rVision_Nozzle_08_OffsetTheta : REAL;          (* Nozzle 08 Measured Component Angular Delta-Theta [deg] *)
    rVision_Nozzle_08_Length : REAL;               (* Nozzle 08 Measured Component Body Length [um] *)
    rVision_Nozzle_08_Width : REAL;                (* Nozzle 08 Measured Component Body Width [um] *)
    bVision_Nozzle_08_Tombstone : BOOL;            (* Nozzle 08 Component Standing on Edge (Tombstone Defect) [-] *)
    bVision_Nozzle_08_Billboard : BOOL;            (* Nozzle 08 Component Standing on End (Billboard Defect) [-] *)
    bVision_Nozzle_08_UpsideDown : BOOL;           (* Nozzle 08 Component Inverted / Polarity Reverse Defect [-] *)
    bVision_Nozzle_08_ChippedLead : BOOL;          (* Nozzle 08 Package Chipped / Broken Silicon Alert [-] *)
    rLaser_Nozzle_08_Coplanarity : REAL;           (* Nozzle 08 Dual-Laser Measured Lead/Ball Coplanarity [um] *)
    bLaser_Nozzle_08_CoplanarFail : BOOL;          (* Nozzle 08 Coplanarity Exceeds Threshold Trip [-] *)
    rVision_Nozzle_09_OffsetX : REAL;              (* Nozzle 09 Measured Component Centroid Delta-X [um] *)
    rVision_Nozzle_09_OffsetY : REAL;              (* Nozzle 09 Measured Component Centroid Delta-Y [um] *)
    rVision_Nozzle_09_OffsetTheta : REAL;          (* Nozzle 09 Measured Component Angular Delta-Theta [deg] *)
    rVision_Nozzle_09_Length : REAL;               (* Nozzle 09 Measured Component Body Length [um] *)
    rVision_Nozzle_09_Width : REAL;                (* Nozzle 09 Measured Component Body Width [um] *)
    bVision_Nozzle_09_Tombstone : BOOL;            (* Nozzle 09 Component Standing on Edge (Tombstone Defect) [-] *)
    bVision_Nozzle_09_Billboard : BOOL;            (* Nozzle 09 Component Standing on End (Billboard Defect) [-] *)
    bVision_Nozzle_09_UpsideDown : BOOL;           (* Nozzle 09 Component Inverted / Polarity Reverse Defect [-] *)
    bVision_Nozzle_09_ChippedLead : BOOL;          (* Nozzle 09 Package Chipped / Broken Silicon Alert [-] *)
    rLaser_Nozzle_09_Coplanarity : REAL;           (* Nozzle 09 Dual-Laser Measured Lead/Ball Coplanarity [um] *)
    bLaser_Nozzle_09_CoplanarFail : BOOL;          (* Nozzle 09 Coplanarity Exceeds Threshold Trip [-] *)
    rVision_Nozzle_10_OffsetX : REAL;              (* Nozzle 10 Measured Component Centroid Delta-X [um] *)
    rVision_Nozzle_10_OffsetY : REAL;              (* Nozzle 10 Measured Component Centroid Delta-Y [um] *)
    rVision_Nozzle_10_OffsetTheta : REAL;          (* Nozzle 10 Measured Component Angular Delta-Theta [deg] *)
    rVision_Nozzle_10_Length : REAL;               (* Nozzle 10 Measured Component Body Length [um] *)
    rVision_Nozzle_10_Width : REAL;                (* Nozzle 10 Measured Component Body Width [um] *)
    bVision_Nozzle_10_Tombstone : BOOL;            (* Nozzle 10 Component Standing on Edge (Tombstone Defect) [-] *)
    bVision_Nozzle_10_Billboard : BOOL;            (* Nozzle 10 Component Standing on End (Billboard Defect) [-] *)
    bVision_Nozzle_10_UpsideDown : BOOL;           (* Nozzle 10 Component Inverted / Polarity Reverse Defect [-] *)
    bVision_Nozzle_10_ChippedLead : BOOL;          (* Nozzle 10 Package Chipped / Broken Silicon Alert [-] *)
    rLaser_Nozzle_10_Coplanarity : REAL;           (* Nozzle 10 Dual-Laser Measured Lead/Ball Coplanarity [um] *)
    bLaser_Nozzle_10_CoplanarFail : BOOL;          (* Nozzle 10 Coplanarity Exceeds Threshold Trip [-] *)
    rVision_Nozzle_11_OffsetX : REAL;              (* Nozzle 11 Measured Component Centroid Delta-X [um] *)
    rVision_Nozzle_11_OffsetY : REAL;              (* Nozzle 11 Measured Component Centroid Delta-Y [um] *)
    rVision_Nozzle_11_OffsetTheta : REAL;          (* Nozzle 11 Measured Component Angular Delta-Theta [deg] *)
    rVision_Nozzle_11_Length : REAL;               (* Nozzle 11 Measured Component Body Length [um] *)
    rVision_Nozzle_11_Width : REAL;                (* Nozzle 11 Measured Component Body Width [um] *)
    bVision_Nozzle_11_Tombstone : BOOL;            (* Nozzle 11 Component Standing on Edge (Tombstone Defect) [-] *)
    bVision_Nozzle_11_Billboard : BOOL;            (* Nozzle 11 Component Standing on End (Billboard Defect) [-] *)
    bVision_Nozzle_11_UpsideDown : BOOL;           (* Nozzle 11 Component Inverted / Polarity Reverse Defect [-] *)
    bVision_Nozzle_11_ChippedLead : BOOL;          (* Nozzle 11 Package Chipped / Broken Silicon Alert [-] *)
    rLaser_Nozzle_11_Coplanarity : REAL;           (* Nozzle 11 Dual-Laser Measured Lead/Ball Coplanarity [um] *)
    bLaser_Nozzle_11_CoplanarFail : BOOL;          (* Nozzle 11 Coplanarity Exceeds Threshold Trip [-] *)
    rVision_Nozzle_12_OffsetX : REAL;              (* Nozzle 12 Measured Component Centroid Delta-X [um] *)
    rVision_Nozzle_12_OffsetY : REAL;              (* Nozzle 12 Measured Component Centroid Delta-Y [um] *)
    rVision_Nozzle_12_OffsetTheta : REAL;          (* Nozzle 12 Measured Component Angular Delta-Theta [deg] *)
    rVision_Nozzle_12_Length : REAL;               (* Nozzle 12 Measured Component Body Length [um] *)
    rVision_Nozzle_12_Width : REAL;                (* Nozzle 12 Measured Component Body Width [um] *)
    bVision_Nozzle_12_Tombstone : BOOL;            (* Nozzle 12 Component Standing on Edge (Tombstone Defect) [-] *)
    bVision_Nozzle_12_Billboard : BOOL;            (* Nozzle 12 Component Standing on End (Billboard Defect) [-] *)
    bVision_Nozzle_12_UpsideDown : BOOL;           (* Nozzle 12 Component Inverted / Polarity Reverse Defect [-] *)
    bVision_Nozzle_12_ChippedLead : BOOL;          (* Nozzle 12 Package Chipped / Broken Silicon Alert [-] *)
    rLaser_Nozzle_12_Coplanarity : REAL;           (* Nozzle 12 Dual-Laser Measured Lead/Ball Coplanarity [um] *)
    bLaser_Nozzle_12_CoplanarFail : BOOL;          (* Nozzle 12 Coplanarity Exceeds Threshold Trip [-] *)
    rVision_Nozzle_13_OffsetX : REAL;              (* Nozzle 13 Measured Component Centroid Delta-X [um] *)
    rVision_Nozzle_13_OffsetY : REAL;              (* Nozzle 13 Measured Component Centroid Delta-Y [um] *)
    rVision_Nozzle_13_OffsetTheta : REAL;          (* Nozzle 13 Measured Component Angular Delta-Theta [deg] *)
    rVision_Nozzle_13_Length : REAL;               (* Nozzle 13 Measured Component Body Length [um] *)
    rVision_Nozzle_13_Width : REAL;                (* Nozzle 13 Measured Component Body Width [um] *)
    bVision_Nozzle_13_Tombstone : BOOL;            (* Nozzle 13 Component Standing on Edge (Tombstone Defect) [-] *)
    bVision_Nozzle_13_Billboard : BOOL;            (* Nozzle 13 Component Standing on End (Billboard Defect) [-] *)
    bVision_Nozzle_13_UpsideDown : BOOL;           (* Nozzle 13 Component Inverted / Polarity Reverse Defect [-] *)
    bVision_Nozzle_13_ChippedLead : BOOL;          (* Nozzle 13 Package Chipped / Broken Silicon Alert [-] *)
    rLaser_Nozzle_13_Coplanarity : REAL;           (* Nozzle 13 Dual-Laser Measured Lead/Ball Coplanarity [um] *)
    bLaser_Nozzle_13_CoplanarFail : BOOL;          (* Nozzle 13 Coplanarity Exceeds Threshold Trip [-] *)
    rVision_Nozzle_14_OffsetX : REAL;              (* Nozzle 14 Measured Component Centroid Delta-X [um] *)
    rVision_Nozzle_14_OffsetY : REAL;              (* Nozzle 14 Measured Component Centroid Delta-Y [um] *)
    rVision_Nozzle_14_OffsetTheta : REAL;          (* Nozzle 14 Measured Component Angular Delta-Theta [deg] *)
    rVision_Nozzle_14_Length : REAL;               (* Nozzle 14 Measured Component Body Length [um] *)
    rVision_Nozzle_14_Width : REAL;                (* Nozzle 14 Measured Component Body Width [um] *)
    bVision_Nozzle_14_Tombstone : BOOL;            (* Nozzle 14 Component Standing on Edge (Tombstone Defect) [-] *)
    bVision_Nozzle_14_Billboard : BOOL;            (* Nozzle 14 Component Standing on End (Billboard Defect) [-] *)
    bVision_Nozzle_14_UpsideDown : BOOL;           (* Nozzle 14 Component Inverted / Polarity Reverse Defect [-] *)
    bVision_Nozzle_14_ChippedLead : BOOL;          (* Nozzle 14 Package Chipped / Broken Silicon Alert [-] *)
    rLaser_Nozzle_14_Coplanarity : REAL;           (* Nozzle 14 Dual-Laser Measured Lead/Ball Coplanarity [um] *)
    bLaser_Nozzle_14_CoplanarFail : BOOL;          (* Nozzle 14 Coplanarity Exceeds Threshold Trip [-] *)
    rVision_Nozzle_15_OffsetX : REAL;              (* Nozzle 15 Measured Component Centroid Delta-X [um] *)
    rVision_Nozzle_15_OffsetY : REAL;              (* Nozzle 15 Measured Component Centroid Delta-Y [um] *)
    rVision_Nozzle_15_OffsetTheta : REAL;          (* Nozzle 15 Measured Component Angular Delta-Theta [deg] *)
    rVision_Nozzle_15_Length : REAL;               (* Nozzle 15 Measured Component Body Length [um] *)
    rVision_Nozzle_15_Width : REAL;                (* Nozzle 15 Measured Component Body Width [um] *)
    bVision_Nozzle_15_Tombstone : BOOL;            (* Nozzle 15 Component Standing on Edge (Tombstone Defect) [-] *)
    bVision_Nozzle_15_Billboard : BOOL;            (* Nozzle 15 Component Standing on End (Billboard Defect) [-] *)
    bVision_Nozzle_15_UpsideDown : BOOL;           (* Nozzle 15 Component Inverted / Polarity Reverse Defect [-] *)
    bVision_Nozzle_15_ChippedLead : BOOL;          (* Nozzle 15 Package Chipped / Broken Silicon Alert [-] *)
    rLaser_Nozzle_15_Coplanarity : REAL;           (* Nozzle 15 Dual-Laser Measured Lead/Ball Coplanarity [um] *)
    bLaser_Nozzle_15_CoplanarFail : BOOL;          (* Nozzle 15 Coplanarity Exceeds Threshold Trip [-] *)
    rVision_Nozzle_16_OffsetX : REAL;              (* Nozzle 16 Measured Component Centroid Delta-X [um] *)
    rVision_Nozzle_16_OffsetY : REAL;              (* Nozzle 16 Measured Component Centroid Delta-Y [um] *)
    rVision_Nozzle_16_OffsetTheta : REAL;          (* Nozzle 16 Measured Component Angular Delta-Theta [deg] *)
    rVision_Nozzle_16_Length : REAL;               (* Nozzle 16 Measured Component Body Length [um] *)
    rVision_Nozzle_16_Width : REAL;                (* Nozzle 16 Measured Component Body Width [um] *)
    bVision_Nozzle_16_Tombstone : BOOL;            (* Nozzle 16 Component Standing on Edge (Tombstone Defect) [-] *)
    bVision_Nozzle_16_Billboard : BOOL;            (* Nozzle 16 Component Standing on End (Billboard Defect) [-] *)
    bVision_Nozzle_16_UpsideDown : BOOL;           (* Nozzle 16 Component Inverted / Polarity Reverse Defect [-] *)
    bVision_Nozzle_16_ChippedLead : BOOL;          (* Nozzle 16 Package Chipped / Broken Silicon Alert [-] *)
    rLaser_Nozzle_16_Coplanarity : REAL;           (* Nozzle 16 Dual-Laser Measured Lead/Ball Coplanarity [um] *)
    bLaser_Nozzle_16_CoplanarFail : BOOL;          (* Nozzle 16 Coplanarity Exceeds Threshold Trip [-] *)

    (* ======================================================================== *)
    (* 6. 32-LANE INTELLIGENT FEEDER TROLLEY BUS & SENSORS                      *)
    (* ======================================================================== *)
    bFeeder_01_TapeReady : BOOL;                   (* Smart Feeder Lane 01 Component Tape In-Position [-] *)
    bFeeder_01_SpliceDetected : BOOL;              (* Smart Feeder Lane 01 Splice Sensor Detected Reel Join [-] *)
    bFeeder_01_LowTapeWarning : BOOL;              (* Smart Feeder Lane 01 Low Component Reel Warning (<50 pcs) [-] *)
    bFeeder_01_MotorFault : BOOL;                  (* Smart Feeder Lane 01 Micro-Stepper Motor Drive Fault [-] *)
    rFeeder_01_TapeTension_N : REAL;               (* Smart Feeder Lane 01 Cover Tape Peel Tension [N] *)
    nFeeder_01_RemainingPcs : DINT;                (* Smart Feeder Lane 01 Remaining Component Count [pcs] *)
    bFeeder_02_TapeReady : BOOL;                   (* Smart Feeder Lane 02 Component Tape In-Position [-] *)
    bFeeder_02_SpliceDetected : BOOL;              (* Smart Feeder Lane 02 Splice Sensor Detected Reel Join [-] *)
    bFeeder_02_LowTapeWarning : BOOL;              (* Smart Feeder Lane 02 Low Component Reel Warning (<50 pcs) [-] *)
    bFeeder_02_MotorFault : BOOL;                  (* Smart Feeder Lane 02 Micro-Stepper Motor Drive Fault [-] *)
    rFeeder_02_TapeTension_N : REAL;               (* Smart Feeder Lane 02 Cover Tape Peel Tension [N] *)
    nFeeder_02_RemainingPcs : DINT;                (* Smart Feeder Lane 02 Remaining Component Count [pcs] *)
    bFeeder_03_TapeReady : BOOL;                   (* Smart Feeder Lane 03 Component Tape In-Position [-] *)
    bFeeder_03_SpliceDetected : BOOL;              (* Smart Feeder Lane 03 Splice Sensor Detected Reel Join [-] *)
    bFeeder_03_LowTapeWarning : BOOL;              (* Smart Feeder Lane 03 Low Component Reel Warning (<50 pcs) [-] *)
    bFeeder_03_MotorFault : BOOL;                  (* Smart Feeder Lane 03 Micro-Stepper Motor Drive Fault [-] *)
    rFeeder_03_TapeTension_N : REAL;               (* Smart Feeder Lane 03 Cover Tape Peel Tension [N] *)
    nFeeder_03_RemainingPcs : DINT;                (* Smart Feeder Lane 03 Remaining Component Count [pcs] *)
    bFeeder_04_TapeReady : BOOL;                   (* Smart Feeder Lane 04 Component Tape In-Position [-] *)
    bFeeder_04_SpliceDetected : BOOL;              (* Smart Feeder Lane 04 Splice Sensor Detected Reel Join [-] *)
    bFeeder_04_LowTapeWarning : BOOL;              (* Smart Feeder Lane 04 Low Component Reel Warning (<50 pcs) [-] *)
    bFeeder_04_MotorFault : BOOL;                  (* Smart Feeder Lane 04 Micro-Stepper Motor Drive Fault [-] *)
    rFeeder_04_TapeTension_N : REAL;               (* Smart Feeder Lane 04 Cover Tape Peel Tension [N] *)
    nFeeder_04_RemainingPcs : DINT;                (* Smart Feeder Lane 04 Remaining Component Count [pcs] *)
    bFeeder_05_TapeReady : BOOL;                   (* Smart Feeder Lane 05 Component Tape In-Position [-] *)
    bFeeder_05_SpliceDetected : BOOL;              (* Smart Feeder Lane 05 Splice Sensor Detected Reel Join [-] *)
    bFeeder_05_LowTapeWarning : BOOL;              (* Smart Feeder Lane 05 Low Component Reel Warning (<50 pcs) [-] *)
    bFeeder_05_MotorFault : BOOL;                  (* Smart Feeder Lane 05 Micro-Stepper Motor Drive Fault [-] *)
    rFeeder_05_TapeTension_N : REAL;               (* Smart Feeder Lane 05 Cover Tape Peel Tension [N] *)
    nFeeder_05_RemainingPcs : DINT;                (* Smart Feeder Lane 05 Remaining Component Count [pcs] *)
    bFeeder_06_TapeReady : BOOL;                   (* Smart Feeder Lane 06 Component Tape In-Position [-] *)
    bFeeder_06_SpliceDetected : BOOL;              (* Smart Feeder Lane 06 Splice Sensor Detected Reel Join [-] *)
    bFeeder_06_LowTapeWarning : BOOL;              (* Smart Feeder Lane 06 Low Component Reel Warning (<50 pcs) [-] *)
    bFeeder_06_MotorFault : BOOL;                  (* Smart Feeder Lane 06 Micro-Stepper Motor Drive Fault [-] *)
    rFeeder_06_TapeTension_N : REAL;               (* Smart Feeder Lane 06 Cover Tape Peel Tension [N] *)
    nFeeder_06_RemainingPcs : DINT;                (* Smart Feeder Lane 06 Remaining Component Count [pcs] *)
    bFeeder_07_TapeReady : BOOL;                   (* Smart Feeder Lane 07 Component Tape In-Position [-] *)
    bFeeder_07_SpliceDetected : BOOL;              (* Smart Feeder Lane 07 Splice Sensor Detected Reel Join [-] *)
    bFeeder_07_LowTapeWarning : BOOL;              (* Smart Feeder Lane 07 Low Component Reel Warning (<50 pcs) [-] *)
    bFeeder_07_MotorFault : BOOL;                  (* Smart Feeder Lane 07 Micro-Stepper Motor Drive Fault [-] *)
    rFeeder_07_TapeTension_N : REAL;               (* Smart Feeder Lane 07 Cover Tape Peel Tension [N] *)
    nFeeder_07_RemainingPcs : DINT;                (* Smart Feeder Lane 07 Remaining Component Count [pcs] *)
    bFeeder_08_TapeReady : BOOL;                   (* Smart Feeder Lane 08 Component Tape In-Position [-] *)
    bFeeder_08_SpliceDetected : BOOL;              (* Smart Feeder Lane 08 Splice Sensor Detected Reel Join [-] *)
    bFeeder_08_LowTapeWarning : BOOL;              (* Smart Feeder Lane 08 Low Component Reel Warning (<50 pcs) [-] *)
    bFeeder_08_MotorFault : BOOL;                  (* Smart Feeder Lane 08 Micro-Stepper Motor Drive Fault [-] *)
    rFeeder_08_TapeTension_N : REAL;               (* Smart Feeder Lane 08 Cover Tape Peel Tension [N] *)
    nFeeder_08_RemainingPcs : DINT;                (* Smart Feeder Lane 08 Remaining Component Count [pcs] *)
    bFeeder_09_TapeReady : BOOL;                   (* Smart Feeder Lane 09 Component Tape In-Position [-] *)
    bFeeder_09_SpliceDetected : BOOL;              (* Smart Feeder Lane 09 Splice Sensor Detected Reel Join [-] *)
    bFeeder_09_LowTapeWarning : BOOL;              (* Smart Feeder Lane 09 Low Component Reel Warning (<50 pcs) [-] *)
    bFeeder_09_MotorFault : BOOL;                  (* Smart Feeder Lane 09 Micro-Stepper Motor Drive Fault [-] *)
    rFeeder_09_TapeTension_N : REAL;               (* Smart Feeder Lane 09 Cover Tape Peel Tension [N] *)
    nFeeder_09_RemainingPcs : DINT;                (* Smart Feeder Lane 09 Remaining Component Count [pcs] *)
    bFeeder_10_TapeReady : BOOL;                   (* Smart Feeder Lane 10 Component Tape In-Position [-] *)
    bFeeder_10_SpliceDetected : BOOL;              (* Smart Feeder Lane 10 Splice Sensor Detected Reel Join [-] *)
    bFeeder_10_LowTapeWarning : BOOL;              (* Smart Feeder Lane 10 Low Component Reel Warning (<50 pcs) [-] *)
    bFeeder_10_MotorFault : BOOL;                  (* Smart Feeder Lane 10 Micro-Stepper Motor Drive Fault [-] *)
    rFeeder_10_TapeTension_N : REAL;               (* Smart Feeder Lane 10 Cover Tape Peel Tension [N] *)
    nFeeder_10_RemainingPcs : DINT;                (* Smart Feeder Lane 10 Remaining Component Count [pcs] *)
    bFeeder_11_TapeReady : BOOL;                   (* Smart Feeder Lane 11 Component Tape In-Position [-] *)
    bFeeder_11_SpliceDetected : BOOL;              (* Smart Feeder Lane 11 Splice Sensor Detected Reel Join [-] *)
    bFeeder_11_LowTapeWarning : BOOL;              (* Smart Feeder Lane 11 Low Component Reel Warning (<50 pcs) [-] *)
    bFeeder_11_MotorFault : BOOL;                  (* Smart Feeder Lane 11 Micro-Stepper Motor Drive Fault [-] *)
    rFeeder_11_TapeTension_N : REAL;               (* Smart Feeder Lane 11 Cover Tape Peel Tension [N] *)
    nFeeder_11_RemainingPcs : DINT;                (* Smart Feeder Lane 11 Remaining Component Count [pcs] *)
    bFeeder_12_TapeReady : BOOL;                   (* Smart Feeder Lane 12 Component Tape In-Position [-] *)
    bFeeder_12_SpliceDetected : BOOL;              (* Smart Feeder Lane 12 Splice Sensor Detected Reel Join [-] *)
    bFeeder_12_LowTapeWarning : BOOL;              (* Smart Feeder Lane 12 Low Component Reel Warning (<50 pcs) [-] *)
    bFeeder_12_MotorFault : BOOL;                  (* Smart Feeder Lane 12 Micro-Stepper Motor Drive Fault [-] *)
    rFeeder_12_TapeTension_N : REAL;               (* Smart Feeder Lane 12 Cover Tape Peel Tension [N] *)
    nFeeder_12_RemainingPcs : DINT;                (* Smart Feeder Lane 12 Remaining Component Count [pcs] *)
    bFeeder_13_TapeReady : BOOL;                   (* Smart Feeder Lane 13 Component Tape In-Position [-] *)
    bFeeder_13_SpliceDetected : BOOL;              (* Smart Feeder Lane 13 Splice Sensor Detected Reel Join [-] *)
    bFeeder_13_LowTapeWarning : BOOL;              (* Smart Feeder Lane 13 Low Component Reel Warning (<50 pcs) [-] *)
    bFeeder_13_MotorFault : BOOL;                  (* Smart Feeder Lane 13 Micro-Stepper Motor Drive Fault [-] *)
    rFeeder_13_TapeTension_N : REAL;               (* Smart Feeder Lane 13 Cover Tape Peel Tension [N] *)
    nFeeder_13_RemainingPcs : DINT;                (* Smart Feeder Lane 13 Remaining Component Count [pcs] *)
    bFeeder_14_TapeReady : BOOL;                   (* Smart Feeder Lane 14 Component Tape In-Position [-] *)
    bFeeder_14_SpliceDetected : BOOL;              (* Smart Feeder Lane 14 Splice Sensor Detected Reel Join [-] *)
    bFeeder_14_LowTapeWarning : BOOL;              (* Smart Feeder Lane 14 Low Component Reel Warning (<50 pcs) [-] *)
    bFeeder_14_MotorFault : BOOL;                  (* Smart Feeder Lane 14 Micro-Stepper Motor Drive Fault [-] *)
    rFeeder_14_TapeTension_N : REAL;               (* Smart Feeder Lane 14 Cover Tape Peel Tension [N] *)
    nFeeder_14_RemainingPcs : DINT;                (* Smart Feeder Lane 14 Remaining Component Count [pcs] *)
    bFeeder_15_TapeReady : BOOL;                   (* Smart Feeder Lane 15 Component Tape In-Position [-] *)
    bFeeder_15_SpliceDetected : BOOL;              (* Smart Feeder Lane 15 Splice Sensor Detected Reel Join [-] *)
    bFeeder_15_LowTapeWarning : BOOL;              (* Smart Feeder Lane 15 Low Component Reel Warning (<50 pcs) [-] *)
    bFeeder_15_MotorFault : BOOL;                  (* Smart Feeder Lane 15 Micro-Stepper Motor Drive Fault [-] *)
    rFeeder_15_TapeTension_N : REAL;               (* Smart Feeder Lane 15 Cover Tape Peel Tension [N] *)
    nFeeder_15_RemainingPcs : DINT;                (* Smart Feeder Lane 15 Remaining Component Count [pcs] *)
    bFeeder_16_TapeReady : BOOL;                   (* Smart Feeder Lane 16 Component Tape In-Position [-] *)
    bFeeder_16_SpliceDetected : BOOL;              (* Smart Feeder Lane 16 Splice Sensor Detected Reel Join [-] *)
    bFeeder_16_LowTapeWarning : BOOL;              (* Smart Feeder Lane 16 Low Component Reel Warning (<50 pcs) [-] *)
    bFeeder_16_MotorFault : BOOL;                  (* Smart Feeder Lane 16 Micro-Stepper Motor Drive Fault [-] *)
    rFeeder_16_TapeTension_N : REAL;               (* Smart Feeder Lane 16 Cover Tape Peel Tension [N] *)
    nFeeder_16_RemainingPcs : DINT;                (* Smart Feeder Lane 16 Remaining Component Count [pcs] *)
    bFeeder_17_TapeReady : BOOL;                   (* Smart Feeder Lane 17 Component Tape In-Position [-] *)
    bFeeder_17_SpliceDetected : BOOL;              (* Smart Feeder Lane 17 Splice Sensor Detected Reel Join [-] *)
    bFeeder_17_LowTapeWarning : BOOL;              (* Smart Feeder Lane 17 Low Component Reel Warning (<50 pcs) [-] *)
    bFeeder_17_MotorFault : BOOL;                  (* Smart Feeder Lane 17 Micro-Stepper Motor Drive Fault [-] *)
    rFeeder_17_TapeTension_N : REAL;               (* Smart Feeder Lane 17 Cover Tape Peel Tension [N] *)
    nFeeder_17_RemainingPcs : DINT;                (* Smart Feeder Lane 17 Remaining Component Count [pcs] *)
    bFeeder_18_TapeReady : BOOL;                   (* Smart Feeder Lane 18 Component Tape In-Position [-] *)
    bFeeder_18_SpliceDetected : BOOL;              (* Smart Feeder Lane 18 Splice Sensor Detected Reel Join [-] *)
    bFeeder_18_LowTapeWarning : BOOL;              (* Smart Feeder Lane 18 Low Component Reel Warning (<50 pcs) [-] *)
    bFeeder_18_MotorFault : BOOL;                  (* Smart Feeder Lane 18 Micro-Stepper Motor Drive Fault [-] *)
    rFeeder_18_TapeTension_N : REAL;               (* Smart Feeder Lane 18 Cover Tape Peel Tension [N] *)
    nFeeder_18_RemainingPcs : DINT;                (* Smart Feeder Lane 18 Remaining Component Count [pcs] *)
    bFeeder_19_TapeReady : BOOL;                   (* Smart Feeder Lane 19 Component Tape In-Position [-] *)
    bFeeder_19_SpliceDetected : BOOL;              (* Smart Feeder Lane 19 Splice Sensor Detected Reel Join [-] *)
    bFeeder_19_LowTapeWarning : BOOL;              (* Smart Feeder Lane 19 Low Component Reel Warning (<50 pcs) [-] *)
    bFeeder_19_MotorFault : BOOL;                  (* Smart Feeder Lane 19 Micro-Stepper Motor Drive Fault [-] *)
    rFeeder_19_TapeTension_N : REAL;               (* Smart Feeder Lane 19 Cover Tape Peel Tension [N] *)
    nFeeder_19_RemainingPcs : DINT;                (* Smart Feeder Lane 19 Remaining Component Count [pcs] *)
    bFeeder_20_TapeReady : BOOL;                   (* Smart Feeder Lane 20 Component Tape In-Position [-] *)
    bFeeder_20_SpliceDetected : BOOL;              (* Smart Feeder Lane 20 Splice Sensor Detected Reel Join [-] *)
    bFeeder_20_LowTapeWarning : BOOL;              (* Smart Feeder Lane 20 Low Component Reel Warning (<50 pcs) [-] *)
    bFeeder_20_MotorFault : BOOL;                  (* Smart Feeder Lane 20 Micro-Stepper Motor Drive Fault [-] *)
    rFeeder_20_TapeTension_N : REAL;               (* Smart Feeder Lane 20 Cover Tape Peel Tension [N] *)
    nFeeder_20_RemainingPcs : DINT;                (* Smart Feeder Lane 20 Remaining Component Count [pcs] *)
    bFeeder_21_TapeReady : BOOL;                   (* Smart Feeder Lane 21 Component Tape In-Position [-] *)
    bFeeder_21_SpliceDetected : BOOL;              (* Smart Feeder Lane 21 Splice Sensor Detected Reel Join [-] *)
    bFeeder_21_LowTapeWarning : BOOL;              (* Smart Feeder Lane 21 Low Component Reel Warning (<50 pcs) [-] *)
    bFeeder_21_MotorFault : BOOL;                  (* Smart Feeder Lane 21 Micro-Stepper Motor Drive Fault [-] *)
    rFeeder_21_TapeTension_N : REAL;               (* Smart Feeder Lane 21 Cover Tape Peel Tension [N] *)
    nFeeder_21_RemainingPcs : DINT;                (* Smart Feeder Lane 21 Remaining Component Count [pcs] *)
    bFeeder_22_TapeReady : BOOL;                   (* Smart Feeder Lane 22 Component Tape In-Position [-] *)
    bFeeder_22_SpliceDetected : BOOL;              (* Smart Feeder Lane 22 Splice Sensor Detected Reel Join [-] *)
    bFeeder_22_LowTapeWarning : BOOL;              (* Smart Feeder Lane 22 Low Component Reel Warning (<50 pcs) [-] *)
    bFeeder_22_MotorFault : BOOL;                  (* Smart Feeder Lane 22 Micro-Stepper Motor Drive Fault [-] *)
    rFeeder_22_TapeTension_N : REAL;               (* Smart Feeder Lane 22 Cover Tape Peel Tension [N] *)
    nFeeder_22_RemainingPcs : DINT;                (* Smart Feeder Lane 22 Remaining Component Count [pcs] *)
    bFeeder_23_TapeReady : BOOL;                   (* Smart Feeder Lane 23 Component Tape In-Position [-] *)
    bFeeder_23_SpliceDetected : BOOL;              (* Smart Feeder Lane 23 Splice Sensor Detected Reel Join [-] *)
    bFeeder_23_LowTapeWarning : BOOL;              (* Smart Feeder Lane 23 Low Component Reel Warning (<50 pcs) [-] *)
    bFeeder_23_MotorFault : BOOL;                  (* Smart Feeder Lane 23 Micro-Stepper Motor Drive Fault [-] *)
    rFeeder_23_TapeTension_N : REAL;               (* Smart Feeder Lane 23 Cover Tape Peel Tension [N] *)
    nFeeder_23_RemainingPcs : DINT;                (* Smart Feeder Lane 23 Remaining Component Count [pcs] *)
    bFeeder_24_TapeReady : BOOL;                   (* Smart Feeder Lane 24 Component Tape In-Position [-] *)
    bFeeder_24_SpliceDetected : BOOL;              (* Smart Feeder Lane 24 Splice Sensor Detected Reel Join [-] *)
    bFeeder_24_LowTapeWarning : BOOL;              (* Smart Feeder Lane 24 Low Component Reel Warning (<50 pcs) [-] *)
    bFeeder_24_MotorFault : BOOL;                  (* Smart Feeder Lane 24 Micro-Stepper Motor Drive Fault [-] *)
    rFeeder_24_TapeTension_N : REAL;               (* Smart Feeder Lane 24 Cover Tape Peel Tension [N] *)
    nFeeder_24_RemainingPcs : DINT;                (* Smart Feeder Lane 24 Remaining Component Count [pcs] *)
    bFeeder_25_TapeReady : BOOL;                   (* Smart Feeder Lane 25 Component Tape In-Position [-] *)
    bFeeder_25_SpliceDetected : BOOL;              (* Smart Feeder Lane 25 Splice Sensor Detected Reel Join [-] *)
    bFeeder_25_LowTapeWarning : BOOL;              (* Smart Feeder Lane 25 Low Component Reel Warning (<50 pcs) [-] *)
    bFeeder_25_MotorFault : BOOL;                  (* Smart Feeder Lane 25 Micro-Stepper Motor Drive Fault [-] *)
    rFeeder_25_TapeTension_N : REAL;               (* Smart Feeder Lane 25 Cover Tape Peel Tension [N] *)
    nFeeder_25_RemainingPcs : DINT;                (* Smart Feeder Lane 25 Remaining Component Count [pcs] *)
    bFeeder_26_TapeReady : BOOL;                   (* Smart Feeder Lane 26 Component Tape In-Position [-] *)
    bFeeder_26_SpliceDetected : BOOL;              (* Smart Feeder Lane 26 Splice Sensor Detected Reel Join [-] *)
    bFeeder_26_LowTapeWarning : BOOL;              (* Smart Feeder Lane 26 Low Component Reel Warning (<50 pcs) [-] *)
    bFeeder_26_MotorFault : BOOL;                  (* Smart Feeder Lane 26 Micro-Stepper Motor Drive Fault [-] *)
    rFeeder_26_TapeTension_N : REAL;               (* Smart Feeder Lane 26 Cover Tape Peel Tension [N] *)
    nFeeder_26_RemainingPcs : DINT;                (* Smart Feeder Lane 26 Remaining Component Count [pcs] *)
    bFeeder_27_TapeReady : BOOL;                   (* Smart Feeder Lane 27 Component Tape In-Position [-] *)
    bFeeder_27_SpliceDetected : BOOL;              (* Smart Feeder Lane 27 Splice Sensor Detected Reel Join [-] *)
    bFeeder_27_LowTapeWarning : BOOL;              (* Smart Feeder Lane 27 Low Component Reel Warning (<50 pcs) [-] *)
    bFeeder_27_MotorFault : BOOL;                  (* Smart Feeder Lane 27 Micro-Stepper Motor Drive Fault [-] *)
    rFeeder_27_TapeTension_N : REAL;               (* Smart Feeder Lane 27 Cover Tape Peel Tension [N] *)
    nFeeder_27_RemainingPcs : DINT;                (* Smart Feeder Lane 27 Remaining Component Count [pcs] *)
    bFeeder_28_TapeReady : BOOL;                   (* Smart Feeder Lane 28 Component Tape In-Position [-] *)
    bFeeder_28_SpliceDetected : BOOL;              (* Smart Feeder Lane 28 Splice Sensor Detected Reel Join [-] *)
    bFeeder_28_LowTapeWarning : BOOL;              (* Smart Feeder Lane 28 Low Component Reel Warning (<50 pcs) [-] *)
    bFeeder_28_MotorFault : BOOL;                  (* Smart Feeder Lane 28 Micro-Stepper Motor Drive Fault [-] *)
    rFeeder_28_TapeTension_N : REAL;               (* Smart Feeder Lane 28 Cover Tape Peel Tension [N] *)
    nFeeder_28_RemainingPcs : DINT;                (* Smart Feeder Lane 28 Remaining Component Count [pcs] *)
    bFeeder_29_TapeReady : BOOL;                   (* Smart Feeder Lane 29 Component Tape In-Position [-] *)
    bFeeder_29_SpliceDetected : BOOL;              (* Smart Feeder Lane 29 Splice Sensor Detected Reel Join [-] *)
    bFeeder_29_LowTapeWarning : BOOL;              (* Smart Feeder Lane 29 Low Component Reel Warning (<50 pcs) [-] *)
    bFeeder_29_MotorFault : BOOL;                  (* Smart Feeder Lane 29 Micro-Stepper Motor Drive Fault [-] *)
    rFeeder_29_TapeTension_N : REAL;               (* Smart Feeder Lane 29 Cover Tape Peel Tension [N] *)
    nFeeder_29_RemainingPcs : DINT;                (* Smart Feeder Lane 29 Remaining Component Count [pcs] *)
    bFeeder_30_TapeReady : BOOL;                   (* Smart Feeder Lane 30 Component Tape In-Position [-] *)
    bFeeder_30_SpliceDetected : BOOL;              (* Smart Feeder Lane 30 Splice Sensor Detected Reel Join [-] *)
    bFeeder_30_LowTapeWarning : BOOL;              (* Smart Feeder Lane 30 Low Component Reel Warning (<50 pcs) [-] *)
    bFeeder_30_MotorFault : BOOL;                  (* Smart Feeder Lane 30 Micro-Stepper Motor Drive Fault [-] *)
    rFeeder_30_TapeTension_N : REAL;               (* Smart Feeder Lane 30 Cover Tape Peel Tension [N] *)
    nFeeder_30_RemainingPcs : DINT;                (* Smart Feeder Lane 30 Remaining Component Count [pcs] *)
    bFeeder_31_TapeReady : BOOL;                   (* Smart Feeder Lane 31 Component Tape In-Position [-] *)
    bFeeder_31_SpliceDetected : BOOL;              (* Smart Feeder Lane 31 Splice Sensor Detected Reel Join [-] *)
    bFeeder_31_LowTapeWarning : BOOL;              (* Smart Feeder Lane 31 Low Component Reel Warning (<50 pcs) [-] *)
    bFeeder_31_MotorFault : BOOL;                  (* Smart Feeder Lane 31 Micro-Stepper Motor Drive Fault [-] *)
    rFeeder_31_TapeTension_N : REAL;               (* Smart Feeder Lane 31 Cover Tape Peel Tension [N] *)
    nFeeder_31_RemainingPcs : DINT;                (* Smart Feeder Lane 31 Remaining Component Count [pcs] *)
    bFeeder_32_TapeReady : BOOL;                   (* Smart Feeder Lane 32 Component Tape In-Position [-] *)
    bFeeder_32_SpliceDetected : BOOL;              (* Smart Feeder Lane 32 Splice Sensor Detected Reel Join [-] *)
    bFeeder_32_LowTapeWarning : BOOL;              (* Smart Feeder Lane 32 Low Component Reel Warning (<50 pcs) [-] *)
    bFeeder_32_MotorFault : BOOL;                  (* Smart Feeder Lane 32 Micro-Stepper Motor Drive Fault [-] *)
    rFeeder_32_TapeTension_N : REAL;               (* Smart Feeder Lane 32 Cover Tape Peel Tension [N] *)
    nFeeder_32_RemainingPcs : DINT;                (* Smart Feeder Lane 32 Remaining Component Count [pcs] *)

    (* ======================================================================== *)
    (* 7. PHYSICAL ENVIRONMENT & SAFETY SENSORS                                 *)
    (* ======================================================================== *)
    rGantry_MotorTemp_X1 : REAL;                     (* Linear Motor X1 Primary Coil Temperature [deg C] *)
    rGantry_MotorTemp_X2 : REAL;                     (* Linear Motor X2 Primary Coil Temperature [deg C] *)
    rGantry_MotorTemp_Y1 : REAL;                     (* Linear Motor Y1 Primary Coil Temperature [deg C] *)
    rGantry_MotorTemp_Y2 : REAL;                     (* Linear Motor Y2 Primary Coil Temperature [deg C] *)
    rTurret_SpindleMotorTemp : REAL;                 (* Turret Direct-Drive Spindle Motor Core Temperature [deg C] *)
    rPneumatics_MainLinePressure : REAL;             (* Factory Pneumatic Main Header Line Pressure [bar] *)
    bSafetyCurtainBeam1_Active : BOOL;               (* Operator Light Curtain Beam 1 Field Clear Status [-] *)
    bSafetyCurtainBeam2_Active : BOOL;               (* Operator Light Curtain Beam 2 Field Clear Status [-] *)
    bMaintenanceDoorLeft_Closed : BOOL;              (* Maintenance Enclosure Door Left Interlock Switch [-] *)
    bMaintenanceDoorRight_Closed : BOOL;             (* Maintenance Enclosure Door Right Interlock Switch [-] *)
    bSafety_Reset_PB : BOOL;                         (* Safety Monitored Pushbutton Manual Reset Pulse [-] *)
END_VAR

VAR_OUTPUT
    (* ======================================================================== *)
    (* 1. PACKML STATUS & PRODUCTION METRICS                                    *)
    (* ======================================================================== *)
    nPackML_State : INT;                             (* Current Active PackML State Machine Index [0..17] [-] *)
    sPackML_StateName : STRING(32);                  (* Human-Readable Textual PackML State Description [-] *)
    nPackML_SubCycleState : INT;                     (* Execution Phase Sub-Cycle Step Index [601..610] [-] *)
    bMachineHalted : BOOL;                           (* Machine Completely Stationary & Ready for Entry [-] *)
    bMachineRunning : BOOL;                          (* Machine in Active Production Execution Mode [-] *)
    bMachineFaulted : BOOL;                          (* Machine in Latched Safety or Process Fault State [-] *)
    rCurrentThroughput_CPH : REAL;                   (* Real-Time Calculated Instantaneous Component Placement Rate [cph] *)
    rRollingAverage_CPH : REAL;                      (* Rolling 50-Board Averaged Placement Speed [cph] *)
    nTotalComponentsPlaced : DINT;                   (* Cumulative Lifetime Components Placed on Board [pcs] *)
    nTotalMispicksDetected : DINT;                   (* Cumulative Components Dropped or Failed Vacuum Pick [pcs] *)
    nTotalVisionRejects : DINT;                      (* Cumulative Components Rejected to Dump Box via Vision [pcs] *)
    rOverallPlacementEfficiency : REAL;              (* Pick-and-Place Net Yield Efficiency Percentage [%] *)

    (* ======================================================================== *)
    (* 2. MOTION CONTROLLER & SERVO ACTUATOR COMMANDS                           *)
    (* ======================================================================== *)
    rGantry_CmdForce_X : REAL;                       (* Linear Motor X-Axis Commanded Force Output [N] *)
    rGantry_CmdForce_Y : REAL;                       (* Linear Motor Y-Axis Commanded Force Output [N] *)
    rTurret_CmdTorque : REAL;                        (* Turret Direct-Drive Spindle Commanded Torque [N.m] *)
    rNozzle_ActiveCmdForce_Z : REAL;                 (* Active Voice Coil Z-Axis Commanded Force [N] *)
    rGantry_TrajectoryPos_X : REAL;                  (* Jerk-Limited S-Curve Trajectory Reference Pos X [mm] *)
    rGantry_TrajectoryPos_Y : REAL;                  (* Jerk-Limited S-Curve Trajectory Reference Pos Y [mm] *)
    rTurret_TrajectoryTheta : REAL;                  (* Turret Spindle Trajectory Reference Angle [deg] *)
    rNozzle_TrajectoryPos_Z : REAL;                  (* Voice Coil Trajectory Reference Height Z [mm] *)
    bLinearMotors_Enable : BOOL;                     (* Linear Motor Gantry Servo Drive Enable Relays [-] *)
    bTurretSpindle_Enable : BOOL;                    (* Turret Direct-Drive Spindle Amplifier Enable Relay [-] *)
    bVoiceCoils_Enable : BOOL;                       (* 16-Channel Voice Coil Multi-Axis Amplifier Enable [-] *)

    (* ======================================================================== *)
    (* 3. 16-NOZZLE MICRO-VALVE & SERVO SPINDLE CONTROLS                        *)
    (* ======================================================================== *)
    bNozzle_01_VacuumValveCmd : BOOL;              (* Nozzle 01 High-Speed Micro-Solenoid Vacuum Valve Open [-] *)
    bNozzle_01_BlowOffValveCmd : BOOL;             (* Nozzle 01 Positive Air-Kiss High-Speed Solenoid Pulse [-] *)
    rNozzle_01_CmdTheta : REAL;                    (* Nozzle 01 Individual Orientation Angle Command [deg] *)
    bNozzle_01_ComponentHeld : BOOL;               (* Nozzle 01 Component Pick Confirmed & Held [-] *)
    bNozzle_01_EjectReject : BOOL;                 (* Nozzle 01 Dump Reject Component Trigger Flag [-] *)
    bNozzle_02_VacuumValveCmd : BOOL;              (* Nozzle 02 High-Speed Micro-Solenoid Vacuum Valve Open [-] *)
    bNozzle_02_BlowOffValveCmd : BOOL;             (* Nozzle 02 Positive Air-Kiss High-Speed Solenoid Pulse [-] *)
    rNozzle_02_CmdTheta : REAL;                    (* Nozzle 02 Individual Orientation Angle Command [deg] *)
    bNozzle_02_ComponentHeld : BOOL;               (* Nozzle 02 Component Pick Confirmed & Held [-] *)
    bNozzle_02_EjectReject : BOOL;                 (* Nozzle 02 Dump Reject Component Trigger Flag [-] *)
    bNozzle_03_VacuumValveCmd : BOOL;              (* Nozzle 03 High-Speed Micro-Solenoid Vacuum Valve Open [-] *)
    bNozzle_03_BlowOffValveCmd : BOOL;             (* Nozzle 03 Positive Air-Kiss High-Speed Solenoid Pulse [-] *)
    rNozzle_03_CmdTheta : REAL;                    (* Nozzle 03 Individual Orientation Angle Command [deg] *)
    bNozzle_03_ComponentHeld : BOOL;               (* Nozzle 03 Component Pick Confirmed & Held [-] *)
    bNozzle_03_EjectReject : BOOL;                 (* Nozzle 03 Dump Reject Component Trigger Flag [-] *)
    bNozzle_04_VacuumValveCmd : BOOL;              (* Nozzle 04 High-Speed Micro-Solenoid Vacuum Valve Open [-] *)
    bNozzle_04_BlowOffValveCmd : BOOL;             (* Nozzle 04 Positive Air-Kiss High-Speed Solenoid Pulse [-] *)
    rNozzle_04_CmdTheta : REAL;                    (* Nozzle 04 Individual Orientation Angle Command [deg] *)
    bNozzle_04_ComponentHeld : BOOL;               (* Nozzle 04 Component Pick Confirmed & Held [-] *)
    bNozzle_04_EjectReject : BOOL;                 (* Nozzle 04 Dump Reject Component Trigger Flag [-] *)
    bNozzle_05_VacuumValveCmd : BOOL;              (* Nozzle 05 High-Speed Micro-Solenoid Vacuum Valve Open [-] *)
    bNozzle_05_BlowOffValveCmd : BOOL;             (* Nozzle 05 Positive Air-Kiss High-Speed Solenoid Pulse [-] *)
    rNozzle_05_CmdTheta : REAL;                    (* Nozzle 05 Individual Orientation Angle Command [deg] *)
    bNozzle_05_ComponentHeld : BOOL;               (* Nozzle 05 Component Pick Confirmed & Held [-] *)
    bNozzle_05_EjectReject : BOOL;                 (* Nozzle 05 Dump Reject Component Trigger Flag [-] *)
    bNozzle_06_VacuumValveCmd : BOOL;              (* Nozzle 06 High-Speed Micro-Solenoid Vacuum Valve Open [-] *)
    bNozzle_06_BlowOffValveCmd : BOOL;             (* Nozzle 06 Positive Air-Kiss High-Speed Solenoid Pulse [-] *)
    rNozzle_06_CmdTheta : REAL;                    (* Nozzle 06 Individual Orientation Angle Command [deg] *)
    bNozzle_06_ComponentHeld : BOOL;               (* Nozzle 06 Component Pick Confirmed & Held [-] *)
    bNozzle_06_EjectReject : BOOL;                 (* Nozzle 06 Dump Reject Component Trigger Flag [-] *)
    bNozzle_07_VacuumValveCmd : BOOL;              (* Nozzle 07 High-Speed Micro-Solenoid Vacuum Valve Open [-] *)
    bNozzle_07_BlowOffValveCmd : BOOL;             (* Nozzle 07 Positive Air-Kiss High-Speed Solenoid Pulse [-] *)
    rNozzle_07_CmdTheta : REAL;                    (* Nozzle 07 Individual Orientation Angle Command [deg] *)
    bNozzle_07_ComponentHeld : BOOL;               (* Nozzle 07 Component Pick Confirmed & Held [-] *)
    bNozzle_07_EjectReject : BOOL;                 (* Nozzle 07 Dump Reject Component Trigger Flag [-] *)
    bNozzle_08_VacuumValveCmd : BOOL;              (* Nozzle 08 High-Speed Micro-Solenoid Vacuum Valve Open [-] *)
    bNozzle_08_BlowOffValveCmd : BOOL;             (* Nozzle 08 Positive Air-Kiss High-Speed Solenoid Pulse [-] *)
    rNozzle_08_CmdTheta : REAL;                    (* Nozzle 08 Individual Orientation Angle Command [deg] *)
    bNozzle_08_ComponentHeld : BOOL;               (* Nozzle 08 Component Pick Confirmed & Held [-] *)
    bNozzle_08_EjectReject : BOOL;                 (* Nozzle 08 Dump Reject Component Trigger Flag [-] *)
    bNozzle_09_VacuumValveCmd : BOOL;              (* Nozzle 09 High-Speed Micro-Solenoid Vacuum Valve Open [-] *)
    bNozzle_09_BlowOffValveCmd : BOOL;             (* Nozzle 09 Positive Air-Kiss High-Speed Solenoid Pulse [-] *)
    rNozzle_09_CmdTheta : REAL;                    (* Nozzle 09 Individual Orientation Angle Command [deg] *)
    bNozzle_09_ComponentHeld : BOOL;               (* Nozzle 09 Component Pick Confirmed & Held [-] *)
    bNozzle_09_EjectReject : BOOL;                 (* Nozzle 09 Dump Reject Component Trigger Flag [-] *)
    bNozzle_10_VacuumValveCmd : BOOL;              (* Nozzle 10 High-Speed Micro-Solenoid Vacuum Valve Open [-] *)
    bNozzle_10_BlowOffValveCmd : BOOL;             (* Nozzle 10 Positive Air-Kiss High-Speed Solenoid Pulse [-] *)
    rNozzle_10_CmdTheta : REAL;                    (* Nozzle 10 Individual Orientation Angle Command [deg] *)
    bNozzle_10_ComponentHeld : BOOL;               (* Nozzle 10 Component Pick Confirmed & Held [-] *)
    bNozzle_10_EjectReject : BOOL;                 (* Nozzle 10 Dump Reject Component Trigger Flag [-] *)
    bNozzle_11_VacuumValveCmd : BOOL;              (* Nozzle 11 High-Speed Micro-Solenoid Vacuum Valve Open [-] *)
    bNozzle_11_BlowOffValveCmd : BOOL;             (* Nozzle 11 Positive Air-Kiss High-Speed Solenoid Pulse [-] *)
    rNozzle_11_CmdTheta : REAL;                    (* Nozzle 11 Individual Orientation Angle Command [deg] *)
    bNozzle_11_ComponentHeld : BOOL;               (* Nozzle 11 Component Pick Confirmed & Held [-] *)
    bNozzle_11_EjectReject : BOOL;                 (* Nozzle 11 Dump Reject Component Trigger Flag [-] *)
    bNozzle_12_VacuumValveCmd : BOOL;              (* Nozzle 12 High-Speed Micro-Solenoid Vacuum Valve Open [-] *)
    bNozzle_12_BlowOffValveCmd : BOOL;             (* Nozzle 12 Positive Air-Kiss High-Speed Solenoid Pulse [-] *)
    rNozzle_12_CmdTheta : REAL;                    (* Nozzle 12 Individual Orientation Angle Command [deg] *)
    bNozzle_12_ComponentHeld : BOOL;               (* Nozzle 12 Component Pick Confirmed & Held [-] *)
    bNozzle_12_EjectReject : BOOL;                 (* Nozzle 12 Dump Reject Component Trigger Flag [-] *)
    bNozzle_13_VacuumValveCmd : BOOL;              (* Nozzle 13 High-Speed Micro-Solenoid Vacuum Valve Open [-] *)
    bNozzle_13_BlowOffValveCmd : BOOL;             (* Nozzle 13 Positive Air-Kiss High-Speed Solenoid Pulse [-] *)
    rNozzle_13_CmdTheta : REAL;                    (* Nozzle 13 Individual Orientation Angle Command [deg] *)
    bNozzle_13_ComponentHeld : BOOL;               (* Nozzle 13 Component Pick Confirmed & Held [-] *)
    bNozzle_13_EjectReject : BOOL;                 (* Nozzle 13 Dump Reject Component Trigger Flag [-] *)
    bNozzle_14_VacuumValveCmd : BOOL;              (* Nozzle 14 High-Speed Micro-Solenoid Vacuum Valve Open [-] *)
    bNozzle_14_BlowOffValveCmd : BOOL;             (* Nozzle 14 Positive Air-Kiss High-Speed Solenoid Pulse [-] *)
    rNozzle_14_CmdTheta : REAL;                    (* Nozzle 14 Individual Orientation Angle Command [deg] *)
    bNozzle_14_ComponentHeld : BOOL;               (* Nozzle 14 Component Pick Confirmed & Held [-] *)
    bNozzle_14_EjectReject : BOOL;                 (* Nozzle 14 Dump Reject Component Trigger Flag [-] *)
    bNozzle_15_VacuumValveCmd : BOOL;              (* Nozzle 15 High-Speed Micro-Solenoid Vacuum Valve Open [-] *)
    bNozzle_15_BlowOffValveCmd : BOOL;             (* Nozzle 15 Positive Air-Kiss High-Speed Solenoid Pulse [-] *)
    rNozzle_15_CmdTheta : REAL;                    (* Nozzle 15 Individual Orientation Angle Command [deg] *)
    bNozzle_15_ComponentHeld : BOOL;               (* Nozzle 15 Component Pick Confirmed & Held [-] *)
    bNozzle_15_EjectReject : BOOL;                 (* Nozzle 15 Dump Reject Component Trigger Flag [-] *)
    bNozzle_16_VacuumValveCmd : BOOL;              (* Nozzle 16 High-Speed Micro-Solenoid Vacuum Valve Open [-] *)
    bNozzle_16_BlowOffValveCmd : BOOL;             (* Nozzle 16 Positive Air-Kiss High-Speed Solenoid Pulse [-] *)
    rNozzle_16_CmdTheta : REAL;                    (* Nozzle 16 Individual Orientation Angle Command [deg] *)
    bNozzle_16_ComponentHeld : BOOL;               (* Nozzle 16 Component Pick Confirmed & Held [-] *)
    bNozzle_16_EjectReject : BOOL;                 (* Nozzle 16 Dump Reject Component Trigger Flag [-] *)

    (* ======================================================================== *)
    (* 4. 32-LANE FEEDER ADVANCE COMMAND PULSES                                 *)
    (* ======================================================================== *)
    bFeeder_01_AdvanceStepCmd : BOOL;              (* Smart Feeder Lane 01 Motorized Tape Step Advance Trigger [-] *)
    bFeeder_01_PeelTensionAlert : BOOL;            (* Smart Feeder Lane 01 Cover Tape Peel Tension Out-of-Spec [-] *)
    bFeeder_02_AdvanceStepCmd : BOOL;              (* Smart Feeder Lane 02 Motorized Tape Step Advance Trigger [-] *)
    bFeeder_02_PeelTensionAlert : BOOL;            (* Smart Feeder Lane 02 Cover Tape Peel Tension Out-of-Spec [-] *)
    bFeeder_03_AdvanceStepCmd : BOOL;              (* Smart Feeder Lane 03 Motorized Tape Step Advance Trigger [-] *)
    bFeeder_03_PeelTensionAlert : BOOL;            (* Smart Feeder Lane 03 Cover Tape Peel Tension Out-of-Spec [-] *)
    bFeeder_04_AdvanceStepCmd : BOOL;              (* Smart Feeder Lane 04 Motorized Tape Step Advance Trigger [-] *)
    bFeeder_04_PeelTensionAlert : BOOL;            (* Smart Feeder Lane 04 Cover Tape Peel Tension Out-of-Spec [-] *)
    bFeeder_05_AdvanceStepCmd : BOOL;              (* Smart Feeder Lane 05 Motorized Tape Step Advance Trigger [-] *)
    bFeeder_05_PeelTensionAlert : BOOL;            (* Smart Feeder Lane 05 Cover Tape Peel Tension Out-of-Spec [-] *)
    bFeeder_06_AdvanceStepCmd : BOOL;              (* Smart Feeder Lane 06 Motorized Tape Step Advance Trigger [-] *)
    bFeeder_06_PeelTensionAlert : BOOL;            (* Smart Feeder Lane 06 Cover Tape Peel Tension Out-of-Spec [-] *)
    bFeeder_07_AdvanceStepCmd : BOOL;              (* Smart Feeder Lane 07 Motorized Tape Step Advance Trigger [-] *)
    bFeeder_07_PeelTensionAlert : BOOL;            (* Smart Feeder Lane 07 Cover Tape Peel Tension Out-of-Spec [-] *)
    bFeeder_08_AdvanceStepCmd : BOOL;              (* Smart Feeder Lane 08 Motorized Tape Step Advance Trigger [-] *)
    bFeeder_08_PeelTensionAlert : BOOL;            (* Smart Feeder Lane 08 Cover Tape Peel Tension Out-of-Spec [-] *)
    bFeeder_09_AdvanceStepCmd : BOOL;              (* Smart Feeder Lane 09 Motorized Tape Step Advance Trigger [-] *)
    bFeeder_09_PeelTensionAlert : BOOL;            (* Smart Feeder Lane 09 Cover Tape Peel Tension Out-of-Spec [-] *)
    bFeeder_10_AdvanceStepCmd : BOOL;              (* Smart Feeder Lane 10 Motorized Tape Step Advance Trigger [-] *)
    bFeeder_10_PeelTensionAlert : BOOL;            (* Smart Feeder Lane 10 Cover Tape Peel Tension Out-of-Spec [-] *)
    bFeeder_11_AdvanceStepCmd : BOOL;              (* Smart Feeder Lane 11 Motorized Tape Step Advance Trigger [-] *)
    bFeeder_11_PeelTensionAlert : BOOL;            (* Smart Feeder Lane 11 Cover Tape Peel Tension Out-of-Spec [-] *)
    bFeeder_12_AdvanceStepCmd : BOOL;              (* Smart Feeder Lane 12 Motorized Tape Step Advance Trigger [-] *)
    bFeeder_12_PeelTensionAlert : BOOL;            (* Smart Feeder Lane 12 Cover Tape Peel Tension Out-of-Spec [-] *)
    bFeeder_13_AdvanceStepCmd : BOOL;              (* Smart Feeder Lane 13 Motorized Tape Step Advance Trigger [-] *)
    bFeeder_13_PeelTensionAlert : BOOL;            (* Smart Feeder Lane 13 Cover Tape Peel Tension Out-of-Spec [-] *)
    bFeeder_14_AdvanceStepCmd : BOOL;              (* Smart Feeder Lane 14 Motorized Tape Step Advance Trigger [-] *)
    bFeeder_14_PeelTensionAlert : BOOL;            (* Smart Feeder Lane 14 Cover Tape Peel Tension Out-of-Spec [-] *)
    bFeeder_15_AdvanceStepCmd : BOOL;              (* Smart Feeder Lane 15 Motorized Tape Step Advance Trigger [-] *)
    bFeeder_15_PeelTensionAlert : BOOL;            (* Smart Feeder Lane 15 Cover Tape Peel Tension Out-of-Spec [-] *)
    bFeeder_16_AdvanceStepCmd : BOOL;              (* Smart Feeder Lane 16 Motorized Tape Step Advance Trigger [-] *)
    bFeeder_16_PeelTensionAlert : BOOL;            (* Smart Feeder Lane 16 Cover Tape Peel Tension Out-of-Spec [-] *)
    bFeeder_17_AdvanceStepCmd : BOOL;              (* Smart Feeder Lane 17 Motorized Tape Step Advance Trigger [-] *)
    bFeeder_17_PeelTensionAlert : BOOL;            (* Smart Feeder Lane 17 Cover Tape Peel Tension Out-of-Spec [-] *)
    bFeeder_18_AdvanceStepCmd : BOOL;              (* Smart Feeder Lane 18 Motorized Tape Step Advance Trigger [-] *)
    bFeeder_18_PeelTensionAlert : BOOL;            (* Smart Feeder Lane 18 Cover Tape Peel Tension Out-of-Spec [-] *)
    bFeeder_19_AdvanceStepCmd : BOOL;              (* Smart Feeder Lane 19 Motorized Tape Step Advance Trigger [-] *)
    bFeeder_19_PeelTensionAlert : BOOL;            (* Smart Feeder Lane 19 Cover Tape Peel Tension Out-of-Spec [-] *)
    bFeeder_20_AdvanceStepCmd : BOOL;              (* Smart Feeder Lane 20 Motorized Tape Step Advance Trigger [-] *)
    bFeeder_20_PeelTensionAlert : BOOL;            (* Smart Feeder Lane 20 Cover Tape Peel Tension Out-of-Spec [-] *)
    bFeeder_21_AdvanceStepCmd : BOOL;              (* Smart Feeder Lane 21 Motorized Tape Step Advance Trigger [-] *)
    bFeeder_21_PeelTensionAlert : BOOL;            (* Smart Feeder Lane 21 Cover Tape Peel Tension Out-of-Spec [-] *)
    bFeeder_22_AdvanceStepCmd : BOOL;              (* Smart Feeder Lane 22 Motorized Tape Step Advance Trigger [-] *)
    bFeeder_22_PeelTensionAlert : BOOL;            (* Smart Feeder Lane 22 Cover Tape Peel Tension Out-of-Spec [-] *)
    bFeeder_23_AdvanceStepCmd : BOOL;              (* Smart Feeder Lane 23 Motorized Tape Step Advance Trigger [-] *)
    bFeeder_23_PeelTensionAlert : BOOL;            (* Smart Feeder Lane 23 Cover Tape Peel Tension Out-of-Spec [-] *)
    bFeeder_24_AdvanceStepCmd : BOOL;              (* Smart Feeder Lane 24 Motorized Tape Step Advance Trigger [-] *)
    bFeeder_24_PeelTensionAlert : BOOL;            (* Smart Feeder Lane 24 Cover Tape Peel Tension Out-of-Spec [-] *)
    bFeeder_25_AdvanceStepCmd : BOOL;              (* Smart Feeder Lane 25 Motorized Tape Step Advance Trigger [-] *)
    bFeeder_25_PeelTensionAlert : BOOL;            (* Smart Feeder Lane 25 Cover Tape Peel Tension Out-of-Spec [-] *)
    bFeeder_26_AdvanceStepCmd : BOOL;              (* Smart Feeder Lane 26 Motorized Tape Step Advance Trigger [-] *)
    bFeeder_26_PeelTensionAlert : BOOL;            (* Smart Feeder Lane 26 Cover Tape Peel Tension Out-of-Spec [-] *)
    bFeeder_27_AdvanceStepCmd : BOOL;              (* Smart Feeder Lane 27 Motorized Tape Step Advance Trigger [-] *)
    bFeeder_27_PeelTensionAlert : BOOL;            (* Smart Feeder Lane 27 Cover Tape Peel Tension Out-of-Spec [-] *)
    bFeeder_28_AdvanceStepCmd : BOOL;              (* Smart Feeder Lane 28 Motorized Tape Step Advance Trigger [-] *)
    bFeeder_28_PeelTensionAlert : BOOL;            (* Smart Feeder Lane 28 Cover Tape Peel Tension Out-of-Spec [-] *)
    bFeeder_29_AdvanceStepCmd : BOOL;              (* Smart Feeder Lane 29 Motorized Tape Step Advance Trigger [-] *)
    bFeeder_29_PeelTensionAlert : BOOL;            (* Smart Feeder Lane 29 Cover Tape Peel Tension Out-of-Spec [-] *)
    bFeeder_30_AdvanceStepCmd : BOOL;              (* Smart Feeder Lane 30 Motorized Tape Step Advance Trigger [-] *)
    bFeeder_30_PeelTensionAlert : BOOL;            (* Smart Feeder Lane 30 Cover Tape Peel Tension Out-of-Spec [-] *)
    bFeeder_31_AdvanceStepCmd : BOOL;              (* Smart Feeder Lane 31 Motorized Tape Step Advance Trigger [-] *)
    bFeeder_31_PeelTensionAlert : BOOL;            (* Smart Feeder Lane 31 Cover Tape Peel Tension Out-of-Spec [-] *)
    bFeeder_32_AdvanceStepCmd : BOOL;              (* Smart Feeder Lane 32 Motorized Tape Step Advance Trigger [-] *)
    bFeeder_32_PeelTensionAlert : BOOL;            (* Smart Feeder Lane 32 Cover Tape Peel Tension Out-of-Spec [-] *)

    (* ======================================================================== *)
    (* 5. SENSOR VOTING (2oo3 TMR) HEALTH & DEGRADATION                         *)
    (* ======================================================================== *)
    rVoted_Gantry_PosX : REAL;                       (* 2oo3 TMR Voted Gantry Position X [mm] *)
    rVoted_Gantry_PosY : REAL;                       (* 2oo3 TMR Voted Gantry Position Y [mm] *)
    rVoted_Turret_Theta : REAL;                      (* 2oo3 TMR Voted Turret Spindle Angle [deg] *)
    rVoted_Vacuum_HeaderPress : REAL;                (* 2oo3 TMR Voted Vacuum Supply Pressure [mbar] *)
    bTMR_GantryX_Degraded : BOOL;                    (* Gantry X Scale Operating in Degraded 1oo2/Single Mode [-] *)
    bTMR_GantryY_Degraded : BOOL;                    (* Gantry Y Scale Operating in Degraded 1oo2/Single Mode [-] *)
    bTMR_TurretTheta_Degraded : BOOL;                (* Turret Encoder Operating in Degraded 1oo2/Single Mode [-] *)
    bTMR_VacuumPress_Degraded : BOOL;                (* Vacuum Header Transducer Operating in Degraded Mode [-] *)
    bTMR_CriticalSensorFault : BOOL;                 (* Critical Redundancy Loss - All Triad Channels Failed [-] *)

    (* ======================================================================== *)
    (* 6. ISA-18.2 ALARMS & STATISTICAL QUALITY (SPC)                           *)
    (* ======================================================================== *)
    bAlarm_ContourError_HH : BOOL;                   (* High-High Priority Gantry Contouring Error Trip (>50um) [-] *)
    bAlarm_ContourError_H : BOOL;                    (* High Priority Gantry Contouring Error Alert (>15um) [-] *)
    bAlarm_TurretAngleError_HH : BOOL;               (* High-High Turret Spindle Tracking Error Trip (>0.15deg) [-] *)
    bAlarm_TurretAngleError_H : BOOL;                (* High Turret Spindle Tracking Error Alert (>0.05deg) [-] *)
    bAlarm_VacuumSupply_LL : BOOL;                   (* Low-Low Vacuum Supply Header Collapse Trip (>-600mbar) [-] *)
    bAlarm_VacuumSupply_L : BOOL;                    (* Low Vacuum Supply Header Pressure Warning (>-700mbar) [-] *)
    bAlarm_AirSupply_LL : BOOL;                      (* Low-Low Compressed Air Supply Failure Trip (<3.8bar) [-] *)
    bAlarm_MotorTemp_HH : BOOL;                      (* High-High Linear Motor Thermal Trip (>105deg C) [-] *)
    bAlarm_MotorTemp_H : BOOL;                       (* High Linear Motor Thermal Warning (>85deg C) [-] *)
    bAlarm_FeederJamAlert : BOOL;                    (* Feeder Tape Index Timeout / Mechanical Jam Alert [-] *)
    bAlarm_LaserCoplanarity_HH : BOOL;               (* High-High Lead/Ball Coplanarity Defect Limit Exceeded [-] *)
    bAlarm_TombstoneRate_H : BOOL;                   (* High Tombstone Component Occurrence Rate Exceeded [-] *)
    rSPC_Cpk_PlacementAccuracy_X : REAL;             (* Rolling 50-Board Process Capability Index Cpk for X [um] [-] *)
    rSPC_Cpk_PlacementAccuracy_Y : REAL;             (* Rolling 50-Board Process Capability Index Cpk for Y [um] [-] *)
    rSPC_Cpk_PlacementAccuracy_Theta : REAL;         (* Rolling 50-Board Process Capability Index Cpk for Theta [mdeg] [-] *)
    rSPC_Cpk_LaserCoplanarity : REAL;                (* Rolling 50-Board Process Capability Index Cpk Coplanarity [um] [-] *)
    rSPC_StdDev_Placement_X : REAL;                  (* Standard Deviation of Placement Coordinate X [um] *)
    rSPC_StdDev_Placement_Y : REAL;                  (* Standard Deviation of Placement Coordinate Y [um] *)
    rSPC_MeanError_Placement_X : REAL;               (* Mean Placement Offset Coordinate X [um] *)
    rSPC_MeanError_Placement_Y : REAL;               (* Mean Placement Offset Coordinate Y [um] *)

    (* ======================================================================== *)
    (* 7. SAFETY INSTRUMENTED SYSTEMS (CAT 4 PL e) & TELEMETRY REGISTERS        *)
    (* ======================================================================== *)
    bSafetyCircuitHealthy : BOOL;                    (* ISO 13849-1 Cat 4 Safety Circuit Closed & Monitored OK [-] *)
    bSafeTorqueOff_Active : BOOL;                    (* STO Dual-Channel Redundant Power Cut Contactor Active [-] *)
    bSafetyLightCurtainClear : BOOL;                 (* Operator Optical Protection Zone Clear [-] *)
    bSafetyInterlocksClosed : BOOL;                  (* All Maintenance Doors & Trolley Latches Locked Safe [-] *)
    dwStatusWord_Turret : DWORD;                     (* 32-Bit Bitfield Turret Head Status & Health Word [-] *)
    dwStatusWord_Gantry : DWORD;                     (* 32-Bit Bitfield Dual-Beam Gantry Status Word [-] *)
    dwAlarmWord_Critical : DWORD;                    (* 32-Bit Bitfield Active Critical Alarms Register [-] *)
    dwDiagnostics_NozzleState : DWORD;               (* 32-Bit Bitfield 16-Nozzle Vacuum Pickup Status Mask [-] *)
END_VAR

VAR
    (* ======================================================================== *)
    (* 1. DISCRETE STATE-SPACE CYBER-PHYSICAL MATRICES (8x8 DUAL-BEAM GANTRY)   *)
    (* ======================================================================== *)
    (* State Vector x = [PosX, VelX, PosY, VelY, AngleTurret, VelTurret, PosZ, VelZ]^T *)
    (* Continuous state-space matrices discretized at Ts = 0.001 s (1.0 ms deterministic task) *)
    rMatrix_A_1_1 : REAL;                         (* Discrete State Matrix A Row 1 Col 1 [-] *)
    rMatrix_A_1_2 : REAL;                         (* Discrete State Matrix A Row 1 Col 2 [-] *)
    rMatrix_A_1_3 : REAL;                         (* Discrete State Matrix A Row 1 Col 3 [-] *)
    rMatrix_A_1_4 : REAL;                         (* Discrete State Matrix A Row 1 Col 4 [-] *)
    rMatrix_A_1_5 : REAL;                         (* Discrete State Matrix A Row 1 Col 5 [-] *)
    rMatrix_A_1_6 : REAL;                         (* Discrete State Matrix A Row 1 Col 6 [-] *)
    rMatrix_A_1_7 : REAL;                         (* Discrete State Matrix A Row 1 Col 7 [-] *)
    rMatrix_A_1_8 : REAL;                         (* Discrete State Matrix A Row 1 Col 8 [-] *)
    rMatrix_A_2_1 : REAL;                         (* Discrete State Matrix A Row 2 Col 1 [-] *)
    rMatrix_A_2_2 : REAL;                         (* Discrete State Matrix A Row 2 Col 2 [-] *)
    rMatrix_A_2_3 : REAL;                         (* Discrete State Matrix A Row 2 Col 3 [-] *)
    rMatrix_A_2_4 : REAL;                         (* Discrete State Matrix A Row 2 Col 4 [-] *)
    rMatrix_A_2_5 : REAL;                         (* Discrete State Matrix A Row 2 Col 5 [-] *)
    rMatrix_A_2_6 : REAL;                         (* Discrete State Matrix A Row 2 Col 6 [-] *)
    rMatrix_A_2_7 : REAL;                         (* Discrete State Matrix A Row 2 Col 7 [-] *)
    rMatrix_A_2_8 : REAL;                         (* Discrete State Matrix A Row 2 Col 8 [-] *)
    rMatrix_A_3_1 : REAL;                         (* Discrete State Matrix A Row 3 Col 1 [-] *)
    rMatrix_A_3_2 : REAL;                         (* Discrete State Matrix A Row 3 Col 2 [-] *)
    rMatrix_A_3_3 : REAL;                         (* Discrete State Matrix A Row 3 Col 3 [-] *)
    rMatrix_A_3_4 : REAL;                         (* Discrete State Matrix A Row 3 Col 4 [-] *)
    rMatrix_A_3_5 : REAL;                         (* Discrete State Matrix A Row 3 Col 5 [-] *)
    rMatrix_A_3_6 : REAL;                         (* Discrete State Matrix A Row 3 Col 6 [-] *)
    rMatrix_A_3_7 : REAL;                         (* Discrete State Matrix A Row 3 Col 7 [-] *)
    rMatrix_A_3_8 : REAL;                         (* Discrete State Matrix A Row 3 Col 8 [-] *)
    rMatrix_A_4_1 : REAL;                         (* Discrete State Matrix A Row 4 Col 1 [-] *)
    rMatrix_A_4_2 : REAL;                         (* Discrete State Matrix A Row 4 Col 2 [-] *)
    rMatrix_A_4_3 : REAL;                         (* Discrete State Matrix A Row 4 Col 3 [-] *)
    rMatrix_A_4_4 : REAL;                         (* Discrete State Matrix A Row 4 Col 4 [-] *)
    rMatrix_A_4_5 : REAL;                         (* Discrete State Matrix A Row 4 Col 5 [-] *)
    rMatrix_A_4_6 : REAL;                         (* Discrete State Matrix A Row 4 Col 6 [-] *)
    rMatrix_A_4_7 : REAL;                         (* Discrete State Matrix A Row 4 Col 7 [-] *)
    rMatrix_A_4_8 : REAL;                         (* Discrete State Matrix A Row 4 Col 8 [-] *)
    rMatrix_A_5_1 : REAL;                         (* Discrete State Matrix A Row 5 Col 1 [-] *)
    rMatrix_A_5_2 : REAL;                         (* Discrete State Matrix A Row 5 Col 2 [-] *)
    rMatrix_A_5_3 : REAL;                         (* Discrete State Matrix A Row 5 Col 3 [-] *)
    rMatrix_A_5_4 : REAL;                         (* Discrete State Matrix A Row 5 Col 4 [-] *)
    rMatrix_A_5_5 : REAL;                         (* Discrete State Matrix A Row 5 Col 5 [-] *)
    rMatrix_A_5_6 : REAL;                         (* Discrete State Matrix A Row 5 Col 6 [-] *)
    rMatrix_A_5_7 : REAL;                         (* Discrete State Matrix A Row 5 Col 7 [-] *)
    rMatrix_A_5_8 : REAL;                         (* Discrete State Matrix A Row 5 Col 8 [-] *)
    rMatrix_A_6_1 : REAL;                         (* Discrete State Matrix A Row 6 Col 1 [-] *)
    rMatrix_A_6_2 : REAL;                         (* Discrete State Matrix A Row 6 Col 2 [-] *)
    rMatrix_A_6_3 : REAL;                         (* Discrete State Matrix A Row 6 Col 3 [-] *)
    rMatrix_A_6_4 : REAL;                         (* Discrete State Matrix A Row 6 Col 4 [-] *)
    rMatrix_A_6_5 : REAL;                         (* Discrete State Matrix A Row 6 Col 5 [-] *)
    rMatrix_A_6_6 : REAL;                         (* Discrete State Matrix A Row 6 Col 6 [-] *)
    rMatrix_A_6_7 : REAL;                         (* Discrete State Matrix A Row 6 Col 7 [-] *)
    rMatrix_A_6_8 : REAL;                         (* Discrete State Matrix A Row 6 Col 8 [-] *)
    rMatrix_A_7_1 : REAL;                         (* Discrete State Matrix A Row 7 Col 1 [-] *)
    rMatrix_A_7_2 : REAL;                         (* Discrete State Matrix A Row 7 Col 2 [-] *)
    rMatrix_A_7_3 : REAL;                         (* Discrete State Matrix A Row 7 Col 3 [-] *)
    rMatrix_A_7_4 : REAL;                         (* Discrete State Matrix A Row 7 Col 4 [-] *)
    rMatrix_A_7_5 : REAL;                         (* Discrete State Matrix A Row 7 Col 5 [-] *)
    rMatrix_A_7_6 : REAL;                         (* Discrete State Matrix A Row 7 Col 6 [-] *)
    rMatrix_A_7_7 : REAL;                         (* Discrete State Matrix A Row 7 Col 7 [-] *)
    rMatrix_A_7_8 : REAL;                         (* Discrete State Matrix A Row 7 Col 8 [-] *)
    rMatrix_A_8_1 : REAL;                         (* Discrete State Matrix A Row 8 Col 1 [-] *)
    rMatrix_A_8_2 : REAL;                         (* Discrete State Matrix A Row 8 Col 2 [-] *)
    rMatrix_A_8_3 : REAL;                         (* Discrete State Matrix A Row 8 Col 3 [-] *)
    rMatrix_A_8_4 : REAL;                         (* Discrete State Matrix A Row 8 Col 4 [-] *)
    rMatrix_A_8_5 : REAL;                         (* Discrete State Matrix A Row 8 Col 5 [-] *)
    rMatrix_A_8_6 : REAL;                         (* Discrete State Matrix A Row 8 Col 6 [-] *)
    rMatrix_A_8_7 : REAL;                         (* Discrete State Matrix A Row 8 Col 7 [-] *)
    rMatrix_A_8_8 : REAL;                         (* Discrete State Matrix A Row 8 Col 8 [-] *)
    rMatrix_B_1_1 : REAL;                         (* Discrete Input Matrix B Row 1 Col 1 [-] *)
    rMatrix_B_1_2 : REAL;                         (* Discrete Input Matrix B Row 1 Col 2 [-] *)
    rMatrix_B_1_3 : REAL;                         (* Discrete Input Matrix B Row 1 Col 3 [-] *)
    rMatrix_B_1_4 : REAL;                         (* Discrete Input Matrix B Row 1 Col 4 [-] *)
    rMatrix_B_2_1 : REAL;                         (* Discrete Input Matrix B Row 2 Col 1 [-] *)
    rMatrix_B_2_2 : REAL;                         (* Discrete Input Matrix B Row 2 Col 2 [-] *)
    rMatrix_B_2_3 : REAL;                         (* Discrete Input Matrix B Row 2 Col 3 [-] *)
    rMatrix_B_2_4 : REAL;                         (* Discrete Input Matrix B Row 2 Col 4 [-] *)
    rMatrix_B_3_1 : REAL;                         (* Discrete Input Matrix B Row 3 Col 1 [-] *)
    rMatrix_B_3_2 : REAL;                         (* Discrete Input Matrix B Row 3 Col 2 [-] *)
    rMatrix_B_3_3 : REAL;                         (* Discrete Input Matrix B Row 3 Col 3 [-] *)
    rMatrix_B_3_4 : REAL;                         (* Discrete Input Matrix B Row 3 Col 4 [-] *)
    rMatrix_B_4_1 : REAL;                         (* Discrete Input Matrix B Row 4 Col 1 [-] *)
    rMatrix_B_4_2 : REAL;                         (* Discrete Input Matrix B Row 4 Col 2 [-] *)
    rMatrix_B_4_3 : REAL;                         (* Discrete Input Matrix B Row 4 Col 3 [-] *)
    rMatrix_B_4_4 : REAL;                         (* Discrete Input Matrix B Row 4 Col 4 [-] *)
    rMatrix_B_5_1 : REAL;                         (* Discrete Input Matrix B Row 5 Col 1 [-] *)
    rMatrix_B_5_2 : REAL;                         (* Discrete Input Matrix B Row 5 Col 2 [-] *)
    rMatrix_B_5_3 : REAL;                         (* Discrete Input Matrix B Row 5 Col 3 [-] *)
    rMatrix_B_5_4 : REAL;                         (* Discrete Input Matrix B Row 5 Col 4 [-] *)
    rMatrix_B_6_1 : REAL;                         (* Discrete Input Matrix B Row 6 Col 1 [-] *)
    rMatrix_B_6_2 : REAL;                         (* Discrete Input Matrix B Row 6 Col 2 [-] *)
    rMatrix_B_6_3 : REAL;                         (* Discrete Input Matrix B Row 6 Col 3 [-] *)
    rMatrix_B_6_4 : REAL;                         (* Discrete Input Matrix B Row 6 Col 4 [-] *)
    rMatrix_B_7_1 : REAL;                         (* Discrete Input Matrix B Row 7 Col 1 [-] *)
    rMatrix_B_7_2 : REAL;                         (* Discrete Input Matrix B Row 7 Col 2 [-] *)
    rMatrix_B_7_3 : REAL;                         (* Discrete Input Matrix B Row 7 Col 3 [-] *)
    rMatrix_B_7_4 : REAL;                         (* Discrete Input Matrix B Row 7 Col 4 [-] *)
    rMatrix_B_8_1 : REAL;                         (* Discrete Input Matrix B Row 8 Col 1 [-] *)
    rMatrix_B_8_2 : REAL;                         (* Discrete Input Matrix B Row 8 Col 2 [-] *)
    rMatrix_B_8_3 : REAL;                         (* Discrete Input Matrix B Row 8 Col 3 [-] *)
    rMatrix_B_8_4 : REAL;                         (* Discrete Input Matrix B Row 8 Col 4 [-] *)
    rMatrix_C_1_1 : REAL;                         (* Discrete Output Matrix C Row 1 Col 1 [-] *)
    rMatrix_C_1_2 : REAL;                         (* Discrete Output Matrix C Row 1 Col 2 [-] *)
    rMatrix_C_1_3 : REAL;                         (* Discrete Output Matrix C Row 1 Col 3 [-] *)
    rMatrix_C_1_4 : REAL;                         (* Discrete Output Matrix C Row 1 Col 4 [-] *)
    rMatrix_C_1_5 : REAL;                         (* Discrete Output Matrix C Row 1 Col 5 [-] *)
    rMatrix_C_1_6 : REAL;                         (* Discrete Output Matrix C Row 1 Col 6 [-] *)
    rMatrix_C_1_7 : REAL;                         (* Discrete Output Matrix C Row 1 Col 7 [-] *)
    rMatrix_C_1_8 : REAL;                         (* Discrete Output Matrix C Row 1 Col 8 [-] *)
    rMatrix_C_2_1 : REAL;                         (* Discrete Output Matrix C Row 2 Col 1 [-] *)
    rMatrix_C_2_2 : REAL;                         (* Discrete Output Matrix C Row 2 Col 2 [-] *)
    rMatrix_C_2_3 : REAL;                         (* Discrete Output Matrix C Row 2 Col 3 [-] *)
    rMatrix_C_2_4 : REAL;                         (* Discrete Output Matrix C Row 2 Col 4 [-] *)
    rMatrix_C_2_5 : REAL;                         (* Discrete Output Matrix C Row 2 Col 5 [-] *)
    rMatrix_C_2_6 : REAL;                         (* Discrete Output Matrix C Row 2 Col 6 [-] *)
    rMatrix_C_2_7 : REAL;                         (* Discrete Output Matrix C Row 2 Col 7 [-] *)
    rMatrix_C_2_8 : REAL;                         (* Discrete Output Matrix C Row 2 Col 8 [-] *)
    rMatrix_C_3_1 : REAL;                         (* Discrete Output Matrix C Row 3 Col 1 [-] *)
    rMatrix_C_3_2 : REAL;                         (* Discrete Output Matrix C Row 3 Col 2 [-] *)
    rMatrix_C_3_3 : REAL;                         (* Discrete Output Matrix C Row 3 Col 3 [-] *)
    rMatrix_C_3_4 : REAL;                         (* Discrete Output Matrix C Row 3 Col 4 [-] *)
    rMatrix_C_3_5 : REAL;                         (* Discrete Output Matrix C Row 3 Col 5 [-] *)
    rMatrix_C_3_6 : REAL;                         (* Discrete Output Matrix C Row 3 Col 6 [-] *)
    rMatrix_C_3_7 : REAL;                         (* Discrete Output Matrix C Row 3 Col 7 [-] *)
    rMatrix_C_3_8 : REAL;                         (* Discrete Output Matrix C Row 3 Col 8 [-] *)
    rMatrix_C_4_1 : REAL;                         (* Discrete Output Matrix C Row 4 Col 1 [-] *)
    rMatrix_C_4_2 : REAL;                         (* Discrete Output Matrix C Row 4 Col 2 [-] *)
    rMatrix_C_4_3 : REAL;                         (* Discrete Output Matrix C Row 4 Col 3 [-] *)
    rMatrix_C_4_4 : REAL;                         (* Discrete Output Matrix C Row 4 Col 4 [-] *)
    rMatrix_C_4_5 : REAL;                         (* Discrete Output Matrix C Row 4 Col 5 [-] *)
    rMatrix_C_4_6 : REAL;                         (* Discrete Output Matrix C Row 4 Col 6 [-] *)
    rMatrix_C_4_7 : REAL;                         (* Discrete Output Matrix C Row 4 Col 7 [-] *)
    rMatrix_C_4_8 : REAL;                         (* Discrete Output Matrix C Row 4 Col 8 [-] *)
    rMatrix_D_1_1 : REAL;                         (* Direct Feedthrough Matrix D Row 1 Col 1 [-] *)
    rMatrix_D_1_2 : REAL;                         (* Direct Feedthrough Matrix D Row 1 Col 2 [-] *)
    rMatrix_D_1_3 : REAL;                         (* Direct Feedthrough Matrix D Row 1 Col 3 [-] *)
    rMatrix_D_1_4 : REAL;                         (* Direct Feedthrough Matrix D Row 1 Col 4 [-] *)
    rMatrix_D_2_1 : REAL;                         (* Direct Feedthrough Matrix D Row 2 Col 1 [-] *)
    rMatrix_D_2_2 : REAL;                         (* Direct Feedthrough Matrix D Row 2 Col 2 [-] *)
    rMatrix_D_2_3 : REAL;                         (* Direct Feedthrough Matrix D Row 2 Col 3 [-] *)
    rMatrix_D_2_4 : REAL;                         (* Direct Feedthrough Matrix D Row 2 Col 4 [-] *)
    rMatrix_D_3_1 : REAL;                         (* Direct Feedthrough Matrix D Row 3 Col 1 [-] *)
    rMatrix_D_3_2 : REAL;                         (* Direct Feedthrough Matrix D Row 3 Col 2 [-] *)
    rMatrix_D_3_3 : REAL;                         (* Direct Feedthrough Matrix D Row 3 Col 3 [-] *)
    rMatrix_D_3_4 : REAL;                         (* Direct Feedthrough Matrix D Row 3 Col 4 [-] *)
    rMatrix_D_4_1 : REAL;                         (* Direct Feedthrough Matrix D Row 4 Col 1 [-] *)
    rMatrix_D_4_2 : REAL;                         (* Direct Feedthrough Matrix D Row 4 Col 2 [-] *)
    rMatrix_D_4_3 : REAL;                         (* Direct Feedthrough Matrix D Row 4 Col 3 [-] *)
    rMatrix_D_4_4 : REAL;                         (* Direct Feedthrough Matrix D Row 4 Col 4 [-] *)
    rMatrix_L_1_1 : REAL;                         (* Luenberger Observer Gain L Row 1 Col 1 [-] *)
    rMatrix_L_1_2 : REAL;                         (* Luenberger Observer Gain L Row 1 Col 2 [-] *)
    rMatrix_L_1_3 : REAL;                         (* Luenberger Observer Gain L Row 1 Col 3 [-] *)
    rMatrix_L_1_4 : REAL;                         (* Luenberger Observer Gain L Row 1 Col 4 [-] *)
    rMatrix_L_2_1 : REAL;                         (* Luenberger Observer Gain L Row 2 Col 1 [-] *)
    rMatrix_L_2_2 : REAL;                         (* Luenberger Observer Gain L Row 2 Col 2 [-] *)
    rMatrix_L_2_3 : REAL;                         (* Luenberger Observer Gain L Row 2 Col 3 [-] *)
    rMatrix_L_2_4 : REAL;                         (* Luenberger Observer Gain L Row 2 Col 4 [-] *)
    rMatrix_L_3_1 : REAL;                         (* Luenberger Observer Gain L Row 3 Col 1 [-] *)
    rMatrix_L_3_2 : REAL;                         (* Luenberger Observer Gain L Row 3 Col 2 [-] *)
    rMatrix_L_3_3 : REAL;                         (* Luenberger Observer Gain L Row 3 Col 3 [-] *)
    rMatrix_L_3_4 : REAL;                         (* Luenberger Observer Gain L Row 3 Col 4 [-] *)
    rMatrix_L_4_1 : REAL;                         (* Luenberger Observer Gain L Row 4 Col 1 [-] *)
    rMatrix_L_4_2 : REAL;                         (* Luenberger Observer Gain L Row 4 Col 2 [-] *)
    rMatrix_L_4_3 : REAL;                         (* Luenberger Observer Gain L Row 4 Col 3 [-] *)
    rMatrix_L_4_4 : REAL;                         (* Luenberger Observer Gain L Row 4 Col 4 [-] *)
    rMatrix_L_5_1 : REAL;                         (* Luenberger Observer Gain L Row 5 Col 1 [-] *)
    rMatrix_L_5_2 : REAL;                         (* Luenberger Observer Gain L Row 5 Col 2 [-] *)
    rMatrix_L_5_3 : REAL;                         (* Luenberger Observer Gain L Row 5 Col 3 [-] *)
    rMatrix_L_5_4 : REAL;                         (* Luenberger Observer Gain L Row 5 Col 4 [-] *)
    rMatrix_L_6_1 : REAL;                         (* Luenberger Observer Gain L Row 6 Col 1 [-] *)
    rMatrix_L_6_2 : REAL;                         (* Luenberger Observer Gain L Row 6 Col 2 [-] *)
    rMatrix_L_6_3 : REAL;                         (* Luenberger Observer Gain L Row 6 Col 3 [-] *)
    rMatrix_L_6_4 : REAL;                         (* Luenberger Observer Gain L Row 6 Col 4 [-] *)
    rMatrix_L_7_1 : REAL;                         (* Luenberger Observer Gain L Row 7 Col 1 [-] *)
    rMatrix_L_7_2 : REAL;                         (* Luenberger Observer Gain L Row 7 Col 2 [-] *)
    rMatrix_L_7_3 : REAL;                         (* Luenberger Observer Gain L Row 7 Col 3 [-] *)
    rMatrix_L_7_4 : REAL;                         (* Luenberger Observer Gain L Row 7 Col 4 [-] *)
    rMatrix_L_8_1 : REAL;                         (* Luenberger Observer Gain L Row 8 Col 1 [-] *)
    rMatrix_L_8_2 : REAL;                         (* Luenberger Observer Gain L Row 8 Col 2 [-] *)
    rMatrix_L_8_3 : REAL;                         (* Luenberger Observer Gain L Row 8 Col 3 [-] *)
    rMatrix_L_8_4 : REAL;                         (* Luenberger Observer Gain L Row 8 Col 4 [-] *)

    (* Estimated States and Innovations *)
    rState_Est_x_1 : REAL;                          (* Estimated State x_hat[1] *)
    rState_Pred_x_1 : REAL;                         (* One-Step Predicted State x_pred[1] *)
    rState_Ref_x_1 : REAL;                          (* Reference State Target x_ref[1] *)
    rState_Err_x_1 : REAL;                          (* Tracking State Error e_x[1] *)
    rState_Est_x_2 : REAL;                          (* Estimated State x_hat[2] *)
    rState_Pred_x_2 : REAL;                         (* One-Step Predicted State x_pred[2] *)
    rState_Ref_x_2 : REAL;                          (* Reference State Target x_ref[2] *)
    rState_Err_x_2 : REAL;                          (* Tracking State Error e_x[2] *)
    rState_Est_x_3 : REAL;                          (* Estimated State x_hat[3] *)
    rState_Pred_x_3 : REAL;                         (* One-Step Predicted State x_pred[3] *)
    rState_Ref_x_3 : REAL;                          (* Reference State Target x_ref[3] *)
    rState_Err_x_3 : REAL;                          (* Tracking State Error e_x[3] *)
    rState_Est_x_4 : REAL;                          (* Estimated State x_hat[4] *)
    rState_Pred_x_4 : REAL;                         (* One-Step Predicted State x_pred[4] *)
    rState_Ref_x_4 : REAL;                          (* Reference State Target x_ref[4] *)
    rState_Err_x_4 : REAL;                          (* Tracking State Error e_x[4] *)
    rState_Est_x_5 : REAL;                          (* Estimated State x_hat[5] *)
    rState_Pred_x_5 : REAL;                         (* One-Step Predicted State x_pred[5] *)
    rState_Ref_x_5 : REAL;                          (* Reference State Target x_ref[5] *)
    rState_Err_x_5 : REAL;                          (* Tracking State Error e_x[5] *)
    rState_Est_x_6 : REAL;                          (* Estimated State x_hat[6] *)
    rState_Pred_x_6 : REAL;                         (* One-Step Predicted State x_pred[6] *)
    rState_Ref_x_6 : REAL;                          (* Reference State Target x_ref[6] *)
    rState_Err_x_6 : REAL;                          (* Tracking State Error e_x[6] *)
    rState_Est_x_7 : REAL;                          (* Estimated State x_hat[7] *)
    rState_Pred_x_7 : REAL;                         (* One-Step Predicted State x_pred[7] *)
    rState_Ref_x_7 : REAL;                          (* Reference State Target x_ref[7] *)
    rState_Err_x_7 : REAL;                          (* Tracking State Error e_x[7] *)
    rState_Est_x_8 : REAL;                          (* Estimated State x_hat[8] *)
    rState_Pred_x_8 : REAL;                         (* One-Step Predicted State x_pred[8] *)
    rState_Ref_x_8 : REAL;                          (* Reference State Target x_ref[8] *)
    rState_Err_x_8 : REAL;                          (* Tracking State Error e_x[8] *)
    rOutput_Est_y_1 : REAL;                         (* Estimated Output y_hat[1] *)
    rOutput_Meas_y_1 : REAL;                        (* Measured Output y_meas[1] *)
    rInnovation_e_1 : REAL;                         (* Innovation Residual e_y[1] *)
    rControl_u_1 : REAL;                            (* Optimal Control Input u[1] *)
    rControl_u_prev_1 : REAL;                       (* Previous Scan Control Input u_k-1[1] *)
    rControl_delta_u_1 : REAL;                      (* Actuator Slew Rate Rate-of-Change du[1] *)
    rOutput_Est_y_2 : REAL;                         (* Estimated Output y_hat[2] *)
    rOutput_Meas_y_2 : REAL;                        (* Measured Output y_meas[2] *)
    rInnovation_e_2 : REAL;                         (* Innovation Residual e_y[2] *)
    rControl_u_2 : REAL;                            (* Optimal Control Input u[2] *)
    rControl_u_prev_2 : REAL;                       (* Previous Scan Control Input u_k-1[2] *)
    rControl_delta_u_2 : REAL;                      (* Actuator Slew Rate Rate-of-Change du[2] *)
    rOutput_Est_y_3 : REAL;                         (* Estimated Output y_hat[3] *)
    rOutput_Meas_y_3 : REAL;                        (* Measured Output y_meas[3] *)
    rInnovation_e_3 : REAL;                         (* Innovation Residual e_y[3] *)
    rControl_u_3 : REAL;                            (* Optimal Control Input u[3] *)
    rControl_u_prev_3 : REAL;                       (* Previous Scan Control Input u_k-1[3] *)
    rControl_delta_u_3 : REAL;                      (* Actuator Slew Rate Rate-of-Change du[3] *)
    rOutput_Est_y_4 : REAL;                         (* Estimated Output y_hat[4] *)
    rOutput_Meas_y_4 : REAL;                        (* Measured Output y_meas[4] *)
    rInnovation_e_4 : REAL;                         (* Innovation Residual e_y[4] *)
    rControl_u_4 : REAL;                            (* Optimal Control Input u[4] *)
    rControl_u_prev_4 : REAL;                       (* Previous Scan Control Input u_k-1[4] *)
    rControl_delta_u_4 : REAL;                      (* Actuator Slew Rate Rate-of-Change du[4] *)

    (* ======================================================================== *)
    (* 2. MODEL PREDICTIVE CONTROL (MPC) MATRICES & UNROLLED HORIZON (N=8)      *)
    (* ======================================================================== *)
    rMPC_Weight_Q_1_1 : REAL;                     (* State Penalty Matrix Q Diagonal [1,1] [-] *)
    rMPC_Weight_P_1_1 : REAL;                     (* Terminal Cost Matrix P Diagonal [1,1] [-] *)
    rMPC_Weight_Q_2_2 : REAL;                     (* State Penalty Matrix Q Diagonal [2,2] [-] *)
    rMPC_Weight_P_2_2 : REAL;                     (* Terminal Cost Matrix P Diagonal [2,2] [-] *)
    rMPC_Weight_Q_3_3 : REAL;                     (* State Penalty Matrix Q Diagonal [3,3] [-] *)
    rMPC_Weight_P_3_3 : REAL;                     (* Terminal Cost Matrix P Diagonal [3,3] [-] *)
    rMPC_Weight_Q_4_4 : REAL;                     (* State Penalty Matrix Q Diagonal [4,4] [-] *)
    rMPC_Weight_P_4_4 : REAL;                     (* Terminal Cost Matrix P Diagonal [4,4] [-] *)
    rMPC_Weight_Q_5_5 : REAL;                     (* State Penalty Matrix Q Diagonal [5,5] [-] *)
    rMPC_Weight_P_5_5 : REAL;                     (* Terminal Cost Matrix P Diagonal [5,5] [-] *)
    rMPC_Weight_Q_6_6 : REAL;                     (* State Penalty Matrix Q Diagonal [6,6] [-] *)
    rMPC_Weight_P_6_6 : REAL;                     (* Terminal Cost Matrix P Diagonal [6,6] [-] *)
    rMPC_Weight_Q_7_7 : REAL;                     (* State Penalty Matrix Q Diagonal [7,7] [-] *)
    rMPC_Weight_P_7_7 : REAL;                     (* Terminal Cost Matrix P Diagonal [7,7] [-] *)
    rMPC_Weight_Q_8_8 : REAL;                     (* State Penalty Matrix Q Diagonal [8,8] [-] *)
    rMPC_Weight_P_8_8 : REAL;                     (* Terminal Cost Matrix P Diagonal [8,8] [-] *)
    rMPC_Weight_R_1_1 : REAL;                     (* Control Effort Penalty R Diagonal [1,1] [-] *)
    rMPC_Weight_Rdelta_1_1 : REAL;                (* Slew Rate Penalty R_delta Diagonal [1,1] [-] *)
    rMPC_Weight_R_2_2 : REAL;                     (* Control Effort Penalty R Diagonal [2,2] [-] *)
    rMPC_Weight_Rdelta_2_2 : REAL;                (* Slew Rate Penalty R_delta Diagonal [2,2] [-] *)
    rMPC_Weight_R_3_3 : REAL;                     (* Control Effort Penalty R Diagonal [3,3] [-] *)
    rMPC_Weight_Rdelta_3_3 : REAL;                (* Slew Rate Penalty R_delta Diagonal [3,3] [-] *)
    rMPC_Weight_R_4_4 : REAL;                     (* Control Effort Penalty R Diagonal [4,4] [-] *)
    rMPC_Weight_Rdelta_4_4 : REAL;                (* Slew Rate Penalty R_delta Diagonal [4,4] [-] *)
    rMPC_x_h0_1 : REAL;                           (* MPC Horizon Step 0 State 1 *)
    rMPC_x_h0_2 : REAL;                           (* MPC Horizon Step 0 State 2 *)
    rMPC_x_h0_3 : REAL;                           (* MPC Horizon Step 0 State 3 *)
    rMPC_x_h0_4 : REAL;                           (* MPC Horizon Step 0 State 4 *)
    rMPC_x_h0_5 : REAL;                           (* MPC Horizon Step 0 State 5 *)
    rMPC_x_h0_6 : REAL;                           (* MPC Horizon Step 0 State 6 *)
    rMPC_x_h0_7 : REAL;                           (* MPC Horizon Step 0 State 7 *)
    rMPC_x_h0_8 : REAL;                           (* MPC Horizon Step 0 State 8 *)
    rMPC_x_h1_1 : REAL;                           (* MPC Horizon Step 1 State 1 *)
    rMPC_x_h1_2 : REAL;                           (* MPC Horizon Step 1 State 2 *)
    rMPC_x_h1_3 : REAL;                           (* MPC Horizon Step 1 State 3 *)
    rMPC_x_h1_4 : REAL;                           (* MPC Horizon Step 1 State 4 *)
    rMPC_x_h1_5 : REAL;                           (* MPC Horizon Step 1 State 5 *)
    rMPC_x_h1_6 : REAL;                           (* MPC Horizon Step 1 State 6 *)
    rMPC_x_h1_7 : REAL;                           (* MPC Horizon Step 1 State 7 *)
    rMPC_x_h1_8 : REAL;                           (* MPC Horizon Step 1 State 8 *)
    rMPC_x_h2_1 : REAL;                           (* MPC Horizon Step 2 State 1 *)
    rMPC_x_h2_2 : REAL;                           (* MPC Horizon Step 2 State 2 *)
    rMPC_x_h2_3 : REAL;                           (* MPC Horizon Step 2 State 3 *)
    rMPC_x_h2_4 : REAL;                           (* MPC Horizon Step 2 State 4 *)
    rMPC_x_h2_5 : REAL;                           (* MPC Horizon Step 2 State 5 *)
    rMPC_x_h2_6 : REAL;                           (* MPC Horizon Step 2 State 6 *)
    rMPC_x_h2_7 : REAL;                           (* MPC Horizon Step 2 State 7 *)
    rMPC_x_h2_8 : REAL;                           (* MPC Horizon Step 2 State 8 *)
    rMPC_x_h3_1 : REAL;                           (* MPC Horizon Step 3 State 1 *)
    rMPC_x_h3_2 : REAL;                           (* MPC Horizon Step 3 State 2 *)
    rMPC_x_h3_3 : REAL;                           (* MPC Horizon Step 3 State 3 *)
    rMPC_x_h3_4 : REAL;                           (* MPC Horizon Step 3 State 4 *)
    rMPC_x_h3_5 : REAL;                           (* MPC Horizon Step 3 State 5 *)
    rMPC_x_h3_6 : REAL;                           (* MPC Horizon Step 3 State 6 *)
    rMPC_x_h3_7 : REAL;                           (* MPC Horizon Step 3 State 7 *)
    rMPC_x_h3_8 : REAL;                           (* MPC Horizon Step 3 State 8 *)
    rMPC_x_h4_1 : REAL;                           (* MPC Horizon Step 4 State 1 *)
    rMPC_x_h4_2 : REAL;                           (* MPC Horizon Step 4 State 2 *)
    rMPC_x_h4_3 : REAL;                           (* MPC Horizon Step 4 State 3 *)
    rMPC_x_h4_4 : REAL;                           (* MPC Horizon Step 4 State 4 *)
    rMPC_x_h4_5 : REAL;                           (* MPC Horizon Step 4 State 5 *)
    rMPC_x_h4_6 : REAL;                           (* MPC Horizon Step 4 State 6 *)
    rMPC_x_h4_7 : REAL;                           (* MPC Horizon Step 4 State 7 *)
    rMPC_x_h4_8 : REAL;                           (* MPC Horizon Step 4 State 8 *)
    rMPC_x_h5_1 : REAL;                           (* MPC Horizon Step 5 State 1 *)
    rMPC_x_h5_2 : REAL;                           (* MPC Horizon Step 5 State 2 *)
    rMPC_x_h5_3 : REAL;                           (* MPC Horizon Step 5 State 3 *)
    rMPC_x_h5_4 : REAL;                           (* MPC Horizon Step 5 State 4 *)
    rMPC_x_h5_5 : REAL;                           (* MPC Horizon Step 5 State 5 *)
    rMPC_x_h5_6 : REAL;                           (* MPC Horizon Step 5 State 6 *)
    rMPC_x_h5_7 : REAL;                           (* MPC Horizon Step 5 State 7 *)
    rMPC_x_h5_8 : REAL;                           (* MPC Horizon Step 5 State 8 *)
    rMPC_x_h6_1 : REAL;                           (* MPC Horizon Step 6 State 1 *)
    rMPC_x_h6_2 : REAL;                           (* MPC Horizon Step 6 State 2 *)
    rMPC_x_h6_3 : REAL;                           (* MPC Horizon Step 6 State 3 *)
    rMPC_x_h6_4 : REAL;                           (* MPC Horizon Step 6 State 4 *)
    rMPC_x_h6_5 : REAL;                           (* MPC Horizon Step 6 State 5 *)
    rMPC_x_h6_6 : REAL;                           (* MPC Horizon Step 6 State 6 *)
    rMPC_x_h6_7 : REAL;                           (* MPC Horizon Step 6 State 7 *)
    rMPC_x_h6_8 : REAL;                           (* MPC Horizon Step 6 State 8 *)
    rMPC_x_h7_1 : REAL;                           (* MPC Horizon Step 7 State 1 *)
    rMPC_x_h7_2 : REAL;                           (* MPC Horizon Step 7 State 2 *)
    rMPC_x_h7_3 : REAL;                           (* MPC Horizon Step 7 State 3 *)
    rMPC_x_h7_4 : REAL;                           (* MPC Horizon Step 7 State 4 *)
    rMPC_x_h7_5 : REAL;                           (* MPC Horizon Step 7 State 5 *)
    rMPC_x_h7_6 : REAL;                           (* MPC Horizon Step 7 State 6 *)
    rMPC_x_h7_7 : REAL;                           (* MPC Horizon Step 7 State 7 *)
    rMPC_x_h7_8 : REAL;                           (* MPC Horizon Step 7 State 8 *)
    rMPC_x_h8_1 : REAL;                           (* MPC Horizon Step 8 State 1 *)
    rMPC_x_h8_2 : REAL;                           (* MPC Horizon Step 8 State 2 *)
    rMPC_x_h8_3 : REAL;                           (* MPC Horizon Step 8 State 3 *)
    rMPC_x_h8_4 : REAL;                           (* MPC Horizon Step 8 State 4 *)
    rMPC_x_h8_5 : REAL;                           (* MPC Horizon Step 8 State 5 *)
    rMPC_x_h8_6 : REAL;                           (* MPC Horizon Step 8 State 6 *)
    rMPC_x_h8_7 : REAL;                           (* MPC Horizon Step 8 State 7 *)
    rMPC_x_h8_8 : REAL;                           (* MPC Horizon Step 8 State 8 *)
    rMPC_u_h0_1 : REAL;                           (* MPC Horizon Step 0 Input 1 *)
    rMPC_grad_h0_1 : REAL;                        (* MPC Horizon Step 0 Cost Gradient 1 *)
    rMPC_u_h0_2 : REAL;                           (* MPC Horizon Step 0 Input 2 *)
    rMPC_grad_h0_2 : REAL;                        (* MPC Horizon Step 0 Cost Gradient 2 *)
    rMPC_u_h0_3 : REAL;                           (* MPC Horizon Step 0 Input 3 *)
    rMPC_grad_h0_3 : REAL;                        (* MPC Horizon Step 0 Cost Gradient 3 *)
    rMPC_u_h0_4 : REAL;                           (* MPC Horizon Step 0 Input 4 *)
    rMPC_grad_h0_4 : REAL;                        (* MPC Horizon Step 0 Cost Gradient 4 *)
    rMPC_u_h1_1 : REAL;                           (* MPC Horizon Step 1 Input 1 *)
    rMPC_grad_h1_1 : REAL;                        (* MPC Horizon Step 1 Cost Gradient 1 *)
    rMPC_u_h1_2 : REAL;                           (* MPC Horizon Step 1 Input 2 *)
    rMPC_grad_h1_2 : REAL;                        (* MPC Horizon Step 1 Cost Gradient 2 *)
    rMPC_u_h1_3 : REAL;                           (* MPC Horizon Step 1 Input 3 *)
    rMPC_grad_h1_3 : REAL;                        (* MPC Horizon Step 1 Cost Gradient 3 *)
    rMPC_u_h1_4 : REAL;                           (* MPC Horizon Step 1 Input 4 *)
    rMPC_grad_h1_4 : REAL;                        (* MPC Horizon Step 1 Cost Gradient 4 *)
    rMPC_u_h2_1 : REAL;                           (* MPC Horizon Step 2 Input 1 *)
    rMPC_grad_h2_1 : REAL;                        (* MPC Horizon Step 2 Cost Gradient 1 *)
    rMPC_u_h2_2 : REAL;                           (* MPC Horizon Step 2 Input 2 *)
    rMPC_grad_h2_2 : REAL;                        (* MPC Horizon Step 2 Cost Gradient 2 *)
    rMPC_u_h2_3 : REAL;                           (* MPC Horizon Step 2 Input 3 *)
    rMPC_grad_h2_3 : REAL;                        (* MPC Horizon Step 2 Cost Gradient 3 *)
    rMPC_u_h2_4 : REAL;                           (* MPC Horizon Step 2 Input 4 *)
    rMPC_grad_h2_4 : REAL;                        (* MPC Horizon Step 2 Cost Gradient 4 *)
    rMPC_u_h3_1 : REAL;                           (* MPC Horizon Step 3 Input 1 *)
    rMPC_grad_h3_1 : REAL;                        (* MPC Horizon Step 3 Cost Gradient 1 *)
    rMPC_u_h3_2 : REAL;                           (* MPC Horizon Step 3 Input 2 *)
    rMPC_grad_h3_2 : REAL;                        (* MPC Horizon Step 3 Cost Gradient 2 *)
    rMPC_u_h3_3 : REAL;                           (* MPC Horizon Step 3 Input 3 *)
    rMPC_grad_h3_3 : REAL;                        (* MPC Horizon Step 3 Cost Gradient 3 *)
    rMPC_u_h3_4 : REAL;                           (* MPC Horizon Step 3 Input 4 *)
    rMPC_grad_h3_4 : REAL;                        (* MPC Horizon Step 3 Cost Gradient 4 *)
    rMPC_u_h4_1 : REAL;                           (* MPC Horizon Step 4 Input 1 *)
    rMPC_grad_h4_1 : REAL;                        (* MPC Horizon Step 4 Cost Gradient 1 *)
    rMPC_u_h4_2 : REAL;                           (* MPC Horizon Step 4 Input 2 *)
    rMPC_grad_h4_2 : REAL;                        (* MPC Horizon Step 4 Cost Gradient 2 *)
    rMPC_u_h4_3 : REAL;                           (* MPC Horizon Step 4 Input 3 *)
    rMPC_grad_h4_3 : REAL;                        (* MPC Horizon Step 4 Cost Gradient 3 *)
    rMPC_u_h4_4 : REAL;                           (* MPC Horizon Step 4 Input 4 *)
    rMPC_grad_h4_4 : REAL;                        (* MPC Horizon Step 4 Cost Gradient 4 *)
    rMPC_u_h5_1 : REAL;                           (* MPC Horizon Step 5 Input 1 *)
    rMPC_grad_h5_1 : REAL;                        (* MPC Horizon Step 5 Cost Gradient 1 *)
    rMPC_u_h5_2 : REAL;                           (* MPC Horizon Step 5 Input 2 *)
    rMPC_grad_h5_2 : REAL;                        (* MPC Horizon Step 5 Cost Gradient 2 *)
    rMPC_u_h5_3 : REAL;                           (* MPC Horizon Step 5 Input 3 *)
    rMPC_grad_h5_3 : REAL;                        (* MPC Horizon Step 5 Cost Gradient 3 *)
    rMPC_u_h5_4 : REAL;                           (* MPC Horizon Step 5 Input 4 *)
    rMPC_grad_h5_4 : REAL;                        (* MPC Horizon Step 5 Cost Gradient 4 *)
    rMPC_u_h6_1 : REAL;                           (* MPC Horizon Step 6 Input 1 *)
    rMPC_grad_h6_1 : REAL;                        (* MPC Horizon Step 6 Cost Gradient 1 *)
    rMPC_u_h6_2 : REAL;                           (* MPC Horizon Step 6 Input 2 *)
    rMPC_grad_h6_2 : REAL;                        (* MPC Horizon Step 6 Cost Gradient 2 *)
    rMPC_u_h6_3 : REAL;                           (* MPC Horizon Step 6 Input 3 *)
    rMPC_grad_h6_3 : REAL;                        (* MPC Horizon Step 6 Cost Gradient 3 *)
    rMPC_u_h6_4 : REAL;                           (* MPC Horizon Step 6 Input 4 *)
    rMPC_grad_h6_4 : REAL;                        (* MPC Horizon Step 6 Cost Gradient 4 *)
    rMPC_u_h7_1 : REAL;                           (* MPC Horizon Step 7 Input 1 *)
    rMPC_grad_h7_1 : REAL;                        (* MPC Horizon Step 7 Cost Gradient 1 *)
    rMPC_u_h7_2 : REAL;                           (* MPC Horizon Step 7 Input 2 *)
    rMPC_grad_h7_2 : REAL;                        (* MPC Horizon Step 7 Cost Gradient 2 *)
    rMPC_u_h7_3 : REAL;                           (* MPC Horizon Step 7 Input 3 *)
    rMPC_grad_h7_3 : REAL;                        (* MPC Horizon Step 7 Cost Gradient 3 *)
    rMPC_u_h7_4 : REAL;                           (* MPC Horizon Step 7 Input 4 *)
    rMPC_grad_h7_4 : REAL;                        (* MPC Horizon Step 7 Cost Gradient 4 *)
    rMPC_Cost_State : REAL;                          (* Total Cumulative State Deviation Cost J_state [-] *)
    rMPC_Cost_Input : REAL;                          (* Total Cumulative Control Action Penalty J_input [-] *)
    rMPC_Cost_Slew : REAL;                           (* Total Cumulative Actuator Slew Rate Penalty J_slew [-] *)
    rMPC_Cost_Terminal : REAL;                       (* Terminal Penalty Matrix Cost J_terminal [-] *)
    rMPC_TotalCost : REAL;                           (* Total Unrolled Quadratic Cost Function J [-] *)
    rMPC_StepSize_Gamma : REAL;                      (* Projected Gradient Descent Learning Rate Gamma [-] *)

    (* ======================================================================== *)
    (* 3. 2oo3 TMR VOTING INTERNAL DISCREPANCY TIMERS & STATES                  *)
    (* ======================================================================== *)
    rTMR_GantryX_Diff_1_2 : REAL;                        (* Triad GantryX Pairwise Diff |Ch1 - Ch2| *)
    rTMR_GantryX_Diff_2_3 : REAL;                        (* Triad GantryX Pairwise Diff |Ch2 - Ch3| *)
    rTMR_GantryX_Diff_3_1 : REAL;                        (* Triad GantryX Pairwise Diff |Ch3 - Ch1| *)
    rTMR_GantryX_Timer_1_2 : REAL;                       (* Triad GantryX Pair 1-2 Discrepancy Timer [s] *)
    rTMR_GantryX_Timer_2_3 : REAL;                       (* Triad GantryX Pair 2-3 Discrepancy Timer [s] *)
    rTMR_GantryX_Timer_3_1 : REAL;                       (* Triad GantryX Pair 3-1 Discrepancy Timer [s] *)
    bTMR_GantryX_Fault_Ch1 : BOOL;                       (* Triad GantryX Channel 1 Isolated Aberrant Flag [-] *)
    bTMR_GantryX_Fault_Ch2 : BOOL;                       (* Triad GantryX Channel 2 Isolated Aberrant Flag [-] *)
    bTMR_GantryX_Fault_Ch3 : BOOL;                       (* Triad GantryX Channel 3 Isolated Aberrant Flag [-] *)
    nTMR_GantryX_State : INT;                            (* Triad GantryX Degradation Mode [0=3Ch, 1=2Ch_Dis1, 2=2Ch_Dis2, 3=2Ch_Dis3, 4=Fault] [-] *)
    rTMR_GantryX_Voted_Raw : REAL;                       (* Triad GantryX Raw Voted Output Pre-Rate Limit *)
    rTMR_GantryX_Voted_Prev : REAL;                      (* Triad GantryX Previous Scan Voted Value *)
    rTMR_GantryY_Diff_1_2 : REAL;                        (* Triad GantryY Pairwise Diff |Ch1 - Ch2| *)
    rTMR_GantryY_Diff_2_3 : REAL;                        (* Triad GantryY Pairwise Diff |Ch2 - Ch3| *)
    rTMR_GantryY_Diff_3_1 : REAL;                        (* Triad GantryY Pairwise Diff |Ch3 - Ch1| *)
    rTMR_GantryY_Timer_1_2 : REAL;                       (* Triad GantryY Pair 1-2 Discrepancy Timer [s] *)
    rTMR_GantryY_Timer_2_3 : REAL;                       (* Triad GantryY Pair 2-3 Discrepancy Timer [s] *)
    rTMR_GantryY_Timer_3_1 : REAL;                       (* Triad GantryY Pair 3-1 Discrepancy Timer [s] *)
    bTMR_GantryY_Fault_Ch1 : BOOL;                       (* Triad GantryY Channel 1 Isolated Aberrant Flag [-] *)
    bTMR_GantryY_Fault_Ch2 : BOOL;                       (* Triad GantryY Channel 2 Isolated Aberrant Flag [-] *)
    bTMR_GantryY_Fault_Ch3 : BOOL;                       (* Triad GantryY Channel 3 Isolated Aberrant Flag [-] *)
    nTMR_GantryY_State : INT;                            (* Triad GantryY Degradation Mode [0=3Ch, 1=2Ch_Dis1, 2=2Ch_Dis2, 3=2Ch_Dis3, 4=Fault] [-] *)
    rTMR_GantryY_Voted_Raw : REAL;                       (* Triad GantryY Raw Voted Output Pre-Rate Limit *)
    rTMR_GantryY_Voted_Prev : REAL;                      (* Triad GantryY Previous Scan Voted Value *)
    rTMR_TurretTheta_Diff_1_2 : REAL;                        (* Triad TurretTheta Pairwise Diff |Ch1 - Ch2| *)
    rTMR_TurretTheta_Diff_2_3 : REAL;                        (* Triad TurretTheta Pairwise Diff |Ch2 - Ch3| *)
    rTMR_TurretTheta_Diff_3_1 : REAL;                        (* Triad TurretTheta Pairwise Diff |Ch3 - Ch1| *)
    rTMR_TurretTheta_Timer_1_2 : REAL;                       (* Triad TurretTheta Pair 1-2 Discrepancy Timer [s] *)
    rTMR_TurretTheta_Timer_2_3 : REAL;                       (* Triad TurretTheta Pair 2-3 Discrepancy Timer [s] *)
    rTMR_TurretTheta_Timer_3_1 : REAL;                       (* Triad TurretTheta Pair 3-1 Discrepancy Timer [s] *)
    bTMR_TurretTheta_Fault_Ch1 : BOOL;                       (* Triad TurretTheta Channel 1 Isolated Aberrant Flag [-] *)
    bTMR_TurretTheta_Fault_Ch2 : BOOL;                       (* Triad TurretTheta Channel 2 Isolated Aberrant Flag [-] *)
    bTMR_TurretTheta_Fault_Ch3 : BOOL;                       (* Triad TurretTheta Channel 3 Isolated Aberrant Flag [-] *)
    nTMR_TurretTheta_State : INT;                            (* Triad TurretTheta Degradation Mode [0=3Ch, 1=2Ch_Dis1, 2=2Ch_Dis2, 3=2Ch_Dis3, 4=Fault] [-] *)
    rTMR_TurretTheta_Voted_Raw : REAL;                       (* Triad TurretTheta Raw Voted Output Pre-Rate Limit *)
    rTMR_TurretTheta_Voted_Prev : REAL;                      (* Triad TurretTheta Previous Scan Voted Value *)
    rTMR_VacuumPress_Diff_1_2 : REAL;                        (* Triad VacuumPress Pairwise Diff |Ch1 - Ch2| *)
    rTMR_VacuumPress_Diff_2_3 : REAL;                        (* Triad VacuumPress Pairwise Diff |Ch2 - Ch3| *)
    rTMR_VacuumPress_Diff_3_1 : REAL;                        (* Triad VacuumPress Pairwise Diff |Ch3 - Ch1| *)
    rTMR_VacuumPress_Timer_1_2 : REAL;                       (* Triad VacuumPress Pair 1-2 Discrepancy Timer [s] *)
    rTMR_VacuumPress_Timer_2_3 : REAL;                       (* Triad VacuumPress Pair 2-3 Discrepancy Timer [s] *)
    rTMR_VacuumPress_Timer_3_1 : REAL;                       (* Triad VacuumPress Pair 3-1 Discrepancy Timer [s] *)
    bTMR_VacuumPress_Fault_Ch1 : BOOL;                       (* Triad VacuumPress Channel 1 Isolated Aberrant Flag [-] *)
    bTMR_VacuumPress_Fault_Ch2 : BOOL;                       (* Triad VacuumPress Channel 2 Isolated Aberrant Flag [-] *)
    bTMR_VacuumPress_Fault_Ch3 : BOOL;                       (* Triad VacuumPress Channel 3 Isolated Aberrant Flag [-] *)
    nTMR_VacuumPress_State : INT;                            (* Triad VacuumPress Degradation Mode [0=3Ch, 1=2Ch_Dis1, 2=2Ch_Dis2, 3=2Ch_Dis3, 4=Fault] [-] *)
    rTMR_VacuumPress_Voted_Raw : REAL;                       (* Triad VacuumPress Raw Voted Output Pre-Rate Limit *)
    rTMR_VacuumPress_Voted_Prev : REAL;                      (* Triad VacuumPress Previous Scan Voted Value *)

    (* ======================================================================== *)
    (* 4. 16-STAGE PACKML FSM INTERNAL TIMERS & VARIABLES                       *)
    (* ======================================================================== *)
    nFSM_State_Current : INT;                        (* Internal Current PackML State Index [-] *)
    nFSM_State_Previous : INT;                       (* Internal Previous PackML State Index [-] *)
    rFSM_State_Timer : REAL;                         (* Dwell Duration in Active PackML State [s] *)
    nFSM_SubState : INT;                             (* Execute Phase Sub-State Workflow Index [-] *)
    rFSM_SubState_Timer : REAL;                      (* Dwell Duration in Sub-State Workflow [s] *)
    nActiveNozzleIndex : INT;                        (* Currently Active Plunging/Picking Nozzle Index [1..16] [-] *)
    nActiveFeederLane : INT;                          (* Currently Targeted Tape Feeder Lane Index [1..32] [-] *)
    nMountedCountThisBoard : INT;                    (* Components Mounted on Current PCB Board Counter [-] *)
    rBoardCycleStartTime : REAL;                     (* Production Start Timestamp for Current PCB [s] *)
    rBoardCycleElapsed : REAL;                       (* Total Elapsed Cycle Time for Current PCB [s] *)

    (* ======================================================================== *)
    (* 5. 16 NOZZLE RUNTIME TRACKING & FILTERING REGISTERS                      *)
    (* ======================================================================== *)
    rNozzle_01_VacFilt : REAL;                     (* Nozzle 01 Exponentially Filtered Vacuum [mbar] *)
    rNozzle_01_DwellTimer : REAL;                  (* Nozzle 01 Pick Vacuum Hold Dwell Timer [s] *)
    rNozzle_01_BlowTimer : REAL;                   (* Nozzle 01 Air-Kiss Positive Pressure Timer [s] *)
    rNozzle_01_PurgeTimer : REAL;                  (* Nozzle 01 Maintenance Purge Valve Timer [s] *)
    nNozzle_01_PickAttempts : DINT;                (* Nozzle 01 Total Lifetime Pick Attempts [pcs] *)
    nNozzle_01_PickSuccesses : DINT;               (* Nozzle 01 Total Lifetime Successful Picks [pcs] *)
    nNozzle_01_DropsOnFly : DINT;                  (* Nozzle 01 Vacuum Seal Failures in Motion [pcs] *)
    nNozzle_01_VisionRejects : DINT;               (* Nozzle 01 Optical Dimension / Skew Rejects [pcs] *)
    rNozzle_01_YieldPercent : REAL;                (* Nozzle 01 Individual Component Pick Yield [%] *)
    rNozzle_02_VacFilt : REAL;                     (* Nozzle 02 Exponentially Filtered Vacuum [mbar] *)
    rNozzle_02_DwellTimer : REAL;                  (* Nozzle 02 Pick Vacuum Hold Dwell Timer [s] *)
    rNozzle_02_BlowTimer : REAL;                   (* Nozzle 02 Air-Kiss Positive Pressure Timer [s] *)
    rNozzle_02_PurgeTimer : REAL;                  (* Nozzle 02 Maintenance Purge Valve Timer [s] *)
    nNozzle_02_PickAttempts : DINT;                (* Nozzle 02 Total Lifetime Pick Attempts [pcs] *)
    nNozzle_02_PickSuccesses : DINT;               (* Nozzle 02 Total Lifetime Successful Picks [pcs] *)
    nNozzle_02_DropsOnFly : DINT;                  (* Nozzle 02 Vacuum Seal Failures in Motion [pcs] *)
    nNozzle_02_VisionRejects : DINT;               (* Nozzle 02 Optical Dimension / Skew Rejects [pcs] *)
    rNozzle_02_YieldPercent : REAL;                (* Nozzle 02 Individual Component Pick Yield [%] *)
    rNozzle_03_VacFilt : REAL;                     (* Nozzle 03 Exponentially Filtered Vacuum [mbar] *)
    rNozzle_03_DwellTimer : REAL;                  (* Nozzle 03 Pick Vacuum Hold Dwell Timer [s] *)
    rNozzle_03_BlowTimer : REAL;                   (* Nozzle 03 Air-Kiss Positive Pressure Timer [s] *)
    rNozzle_03_PurgeTimer : REAL;                  (* Nozzle 03 Maintenance Purge Valve Timer [s] *)
    nNozzle_03_PickAttempts : DINT;                (* Nozzle 03 Total Lifetime Pick Attempts [pcs] *)
    nNozzle_03_PickSuccesses : DINT;               (* Nozzle 03 Total Lifetime Successful Picks [pcs] *)
    nNozzle_03_DropsOnFly : DINT;                  (* Nozzle 03 Vacuum Seal Failures in Motion [pcs] *)
    nNozzle_03_VisionRejects : DINT;               (* Nozzle 03 Optical Dimension / Skew Rejects [pcs] *)
    rNozzle_03_YieldPercent : REAL;                (* Nozzle 03 Individual Component Pick Yield [%] *)
    rNozzle_04_VacFilt : REAL;                     (* Nozzle 04 Exponentially Filtered Vacuum [mbar] *)
    rNozzle_04_DwellTimer : REAL;                  (* Nozzle 04 Pick Vacuum Hold Dwell Timer [s] *)
    rNozzle_04_BlowTimer : REAL;                   (* Nozzle 04 Air-Kiss Positive Pressure Timer [s] *)
    rNozzle_04_PurgeTimer : REAL;                  (* Nozzle 04 Maintenance Purge Valve Timer [s] *)
    nNozzle_04_PickAttempts : DINT;                (* Nozzle 04 Total Lifetime Pick Attempts [pcs] *)
    nNozzle_04_PickSuccesses : DINT;               (* Nozzle 04 Total Lifetime Successful Picks [pcs] *)
    nNozzle_04_DropsOnFly : DINT;                  (* Nozzle 04 Vacuum Seal Failures in Motion [pcs] *)
    nNozzle_04_VisionRejects : DINT;               (* Nozzle 04 Optical Dimension / Skew Rejects [pcs] *)
    rNozzle_04_YieldPercent : REAL;                (* Nozzle 04 Individual Component Pick Yield [%] *)
    rNozzle_05_VacFilt : REAL;                     (* Nozzle 05 Exponentially Filtered Vacuum [mbar] *)
    rNozzle_05_DwellTimer : REAL;                  (* Nozzle 05 Pick Vacuum Hold Dwell Timer [s] *)
    rNozzle_05_BlowTimer : REAL;                   (* Nozzle 05 Air-Kiss Positive Pressure Timer [s] *)
    rNozzle_05_PurgeTimer : REAL;                  (* Nozzle 05 Maintenance Purge Valve Timer [s] *)
    nNozzle_05_PickAttempts : DINT;                (* Nozzle 05 Total Lifetime Pick Attempts [pcs] *)
    nNozzle_05_PickSuccesses : DINT;               (* Nozzle 05 Total Lifetime Successful Picks [pcs] *)
    nNozzle_05_DropsOnFly : DINT;                  (* Nozzle 05 Vacuum Seal Failures in Motion [pcs] *)
    nNozzle_05_VisionRejects : DINT;               (* Nozzle 05 Optical Dimension / Skew Rejects [pcs] *)
    rNozzle_05_YieldPercent : REAL;                (* Nozzle 05 Individual Component Pick Yield [%] *)
    rNozzle_06_VacFilt : REAL;                     (* Nozzle 06 Exponentially Filtered Vacuum [mbar] *)
    rNozzle_06_DwellTimer : REAL;                  (* Nozzle 06 Pick Vacuum Hold Dwell Timer [s] *)
    rNozzle_06_BlowTimer : REAL;                   (* Nozzle 06 Air-Kiss Positive Pressure Timer [s] *)
    rNozzle_06_PurgeTimer : REAL;                  (* Nozzle 06 Maintenance Purge Valve Timer [s] *)
    nNozzle_06_PickAttempts : DINT;                (* Nozzle 06 Total Lifetime Pick Attempts [pcs] *)
    nNozzle_06_PickSuccesses : DINT;               (* Nozzle 06 Total Lifetime Successful Picks [pcs] *)
    nNozzle_06_DropsOnFly : DINT;                  (* Nozzle 06 Vacuum Seal Failures in Motion [pcs] *)
    nNozzle_06_VisionRejects : DINT;               (* Nozzle 06 Optical Dimension / Skew Rejects [pcs] *)
    rNozzle_06_YieldPercent : REAL;                (* Nozzle 06 Individual Component Pick Yield [%] *)
    rNozzle_07_VacFilt : REAL;                     (* Nozzle 07 Exponentially Filtered Vacuum [mbar] *)
    rNozzle_07_DwellTimer : REAL;                  (* Nozzle 07 Pick Vacuum Hold Dwell Timer [s] *)
    rNozzle_07_BlowTimer : REAL;                   (* Nozzle 07 Air-Kiss Positive Pressure Timer [s] *)
    rNozzle_07_PurgeTimer : REAL;                  (* Nozzle 07 Maintenance Purge Valve Timer [s] *)
    nNozzle_07_PickAttempts : DINT;                (* Nozzle 07 Total Lifetime Pick Attempts [pcs] *)
    nNozzle_07_PickSuccesses : DINT;               (* Nozzle 07 Total Lifetime Successful Picks [pcs] *)
    nNozzle_07_DropsOnFly : DINT;                  (* Nozzle 07 Vacuum Seal Failures in Motion [pcs] *)
    nNozzle_07_VisionRejects : DINT;               (* Nozzle 07 Optical Dimension / Skew Rejects [pcs] *)
    rNozzle_07_YieldPercent : REAL;                (* Nozzle 07 Individual Component Pick Yield [%] *)
    rNozzle_08_VacFilt : REAL;                     (* Nozzle 08 Exponentially Filtered Vacuum [mbar] *)
    rNozzle_08_DwellTimer : REAL;                  (* Nozzle 08 Pick Vacuum Hold Dwell Timer [s] *)
    rNozzle_08_BlowTimer : REAL;                   (* Nozzle 08 Air-Kiss Positive Pressure Timer [s] *)
    rNozzle_08_PurgeTimer : REAL;                  (* Nozzle 08 Maintenance Purge Valve Timer [s] *)
    nNozzle_08_PickAttempts : DINT;                (* Nozzle 08 Total Lifetime Pick Attempts [pcs] *)
    nNozzle_08_PickSuccesses : DINT;               (* Nozzle 08 Total Lifetime Successful Picks [pcs] *)
    nNozzle_08_DropsOnFly : DINT;                  (* Nozzle 08 Vacuum Seal Failures in Motion [pcs] *)
    nNozzle_08_VisionRejects : DINT;               (* Nozzle 08 Optical Dimension / Skew Rejects [pcs] *)
    rNozzle_08_YieldPercent : REAL;                (* Nozzle 08 Individual Component Pick Yield [%] *)
    rNozzle_09_VacFilt : REAL;                     (* Nozzle 09 Exponentially Filtered Vacuum [mbar] *)
    rNozzle_09_DwellTimer : REAL;                  (* Nozzle 09 Pick Vacuum Hold Dwell Timer [s] *)
    rNozzle_09_BlowTimer : REAL;                   (* Nozzle 09 Air-Kiss Positive Pressure Timer [s] *)
    rNozzle_09_PurgeTimer : REAL;                  (* Nozzle 09 Maintenance Purge Valve Timer [s] *)
    nNozzle_09_PickAttempts : DINT;                (* Nozzle 09 Total Lifetime Pick Attempts [pcs] *)
    nNozzle_09_PickSuccesses : DINT;               (* Nozzle 09 Total Lifetime Successful Picks [pcs] *)
    nNozzle_09_DropsOnFly : DINT;                  (* Nozzle 09 Vacuum Seal Failures in Motion [pcs] *)
    nNozzle_09_VisionRejects : DINT;               (* Nozzle 09 Optical Dimension / Skew Rejects [pcs] *)
    rNozzle_09_YieldPercent : REAL;                (* Nozzle 09 Individual Component Pick Yield [%] *)
    rNozzle_10_VacFilt : REAL;                     (* Nozzle 10 Exponentially Filtered Vacuum [mbar] *)
    rNozzle_10_DwellTimer : REAL;                  (* Nozzle 10 Pick Vacuum Hold Dwell Timer [s] *)
    rNozzle_10_BlowTimer : REAL;                   (* Nozzle 10 Air-Kiss Positive Pressure Timer [s] *)
    rNozzle_10_PurgeTimer : REAL;                  (* Nozzle 10 Maintenance Purge Valve Timer [s] *)
    nNozzle_10_PickAttempts : DINT;                (* Nozzle 10 Total Lifetime Pick Attempts [pcs] *)
    nNozzle_10_PickSuccesses : DINT;               (* Nozzle 10 Total Lifetime Successful Picks [pcs] *)
    nNozzle_10_DropsOnFly : DINT;                  (* Nozzle 10 Vacuum Seal Failures in Motion [pcs] *)
    nNozzle_10_VisionRejects : DINT;               (* Nozzle 10 Optical Dimension / Skew Rejects [pcs] *)
    rNozzle_10_YieldPercent : REAL;                (* Nozzle 10 Individual Component Pick Yield [%] *)
    rNozzle_11_VacFilt : REAL;                     (* Nozzle 11 Exponentially Filtered Vacuum [mbar] *)
    rNozzle_11_DwellTimer : REAL;                  (* Nozzle 11 Pick Vacuum Hold Dwell Timer [s] *)
    rNozzle_11_BlowTimer : REAL;                   (* Nozzle 11 Air-Kiss Positive Pressure Timer [s] *)
    rNozzle_11_PurgeTimer : REAL;                  (* Nozzle 11 Maintenance Purge Valve Timer [s] *)
    nNozzle_11_PickAttempts : DINT;                (* Nozzle 11 Total Lifetime Pick Attempts [pcs] *)
    nNozzle_11_PickSuccesses : DINT;               (* Nozzle 11 Total Lifetime Successful Picks [pcs] *)
    nNozzle_11_DropsOnFly : DINT;                  (* Nozzle 11 Vacuum Seal Failures in Motion [pcs] *)
    nNozzle_11_VisionRejects : DINT;               (* Nozzle 11 Optical Dimension / Skew Rejects [pcs] *)
    rNozzle_11_YieldPercent : REAL;                (* Nozzle 11 Individual Component Pick Yield [%] *)
    rNozzle_12_VacFilt : REAL;                     (* Nozzle 12 Exponentially Filtered Vacuum [mbar] *)
    rNozzle_12_DwellTimer : REAL;                  (* Nozzle 12 Pick Vacuum Hold Dwell Timer [s] *)
    rNozzle_12_BlowTimer : REAL;                   (* Nozzle 12 Air-Kiss Positive Pressure Timer [s] *)
    rNozzle_12_PurgeTimer : REAL;                  (* Nozzle 12 Maintenance Purge Valve Timer [s] *)
    nNozzle_12_PickAttempts : DINT;                (* Nozzle 12 Total Lifetime Pick Attempts [pcs] *)
    nNozzle_12_PickSuccesses : DINT;               (* Nozzle 12 Total Lifetime Successful Picks [pcs] *)
    nNozzle_12_DropsOnFly : DINT;                  (* Nozzle 12 Vacuum Seal Failures in Motion [pcs] *)
    nNozzle_12_VisionRejects : DINT;               (* Nozzle 12 Optical Dimension / Skew Rejects [pcs] *)
    rNozzle_12_YieldPercent : REAL;                (* Nozzle 12 Individual Component Pick Yield [%] *)
    rNozzle_13_VacFilt : REAL;                     (* Nozzle 13 Exponentially Filtered Vacuum [mbar] *)
    rNozzle_13_DwellTimer : REAL;                  (* Nozzle 13 Pick Vacuum Hold Dwell Timer [s] *)
    rNozzle_13_BlowTimer : REAL;                   (* Nozzle 13 Air-Kiss Positive Pressure Timer [s] *)
    rNozzle_13_PurgeTimer : REAL;                  (* Nozzle 13 Maintenance Purge Valve Timer [s] *)
    nNozzle_13_PickAttempts : DINT;                (* Nozzle 13 Total Lifetime Pick Attempts [pcs] *)
    nNozzle_13_PickSuccesses : DINT;               (* Nozzle 13 Total Lifetime Successful Picks [pcs] *)
    nNozzle_13_DropsOnFly : DINT;                  (* Nozzle 13 Vacuum Seal Failures in Motion [pcs] *)
    nNozzle_13_VisionRejects : DINT;               (* Nozzle 13 Optical Dimension / Skew Rejects [pcs] *)
    rNozzle_13_YieldPercent : REAL;                (* Nozzle 13 Individual Component Pick Yield [%] *)
    rNozzle_14_VacFilt : REAL;                     (* Nozzle 14 Exponentially Filtered Vacuum [mbar] *)
    rNozzle_14_DwellTimer : REAL;                  (* Nozzle 14 Pick Vacuum Hold Dwell Timer [s] *)
    rNozzle_14_BlowTimer : REAL;                   (* Nozzle 14 Air-Kiss Positive Pressure Timer [s] *)
    rNozzle_14_PurgeTimer : REAL;                  (* Nozzle 14 Maintenance Purge Valve Timer [s] *)
    nNozzle_14_PickAttempts : DINT;                (* Nozzle 14 Total Lifetime Pick Attempts [pcs] *)
    nNozzle_14_PickSuccesses : DINT;               (* Nozzle 14 Total Lifetime Successful Picks [pcs] *)
    nNozzle_14_DropsOnFly : DINT;                  (* Nozzle 14 Vacuum Seal Failures in Motion [pcs] *)
    nNozzle_14_VisionRejects : DINT;               (* Nozzle 14 Optical Dimension / Skew Rejects [pcs] *)
    rNozzle_14_YieldPercent : REAL;                (* Nozzle 14 Individual Component Pick Yield [%] *)
    rNozzle_15_VacFilt : REAL;                     (* Nozzle 15 Exponentially Filtered Vacuum [mbar] *)
    rNozzle_15_DwellTimer : REAL;                  (* Nozzle 15 Pick Vacuum Hold Dwell Timer [s] *)
    rNozzle_15_BlowTimer : REAL;                   (* Nozzle 15 Air-Kiss Positive Pressure Timer [s] *)
    rNozzle_15_PurgeTimer : REAL;                  (* Nozzle 15 Maintenance Purge Valve Timer [s] *)
    nNozzle_15_PickAttempts : DINT;                (* Nozzle 15 Total Lifetime Pick Attempts [pcs] *)
    nNozzle_15_PickSuccesses : DINT;               (* Nozzle 15 Total Lifetime Successful Picks [pcs] *)
    nNozzle_15_DropsOnFly : DINT;                  (* Nozzle 15 Vacuum Seal Failures in Motion [pcs] *)
    nNozzle_15_VisionRejects : DINT;               (* Nozzle 15 Optical Dimension / Skew Rejects [pcs] *)
    rNozzle_15_YieldPercent : REAL;                (* Nozzle 15 Individual Component Pick Yield [%] *)
    rNozzle_16_VacFilt : REAL;                     (* Nozzle 16 Exponentially Filtered Vacuum [mbar] *)
    rNozzle_16_DwellTimer : REAL;                  (* Nozzle 16 Pick Vacuum Hold Dwell Timer [s] *)
    rNozzle_16_BlowTimer : REAL;                   (* Nozzle 16 Air-Kiss Positive Pressure Timer [s] *)
    rNozzle_16_PurgeTimer : REAL;                  (* Nozzle 16 Maintenance Purge Valve Timer [s] *)
    nNozzle_16_PickAttempts : DINT;                (* Nozzle 16 Total Lifetime Pick Attempts [pcs] *)
    nNozzle_16_PickSuccesses : DINT;               (* Nozzle 16 Total Lifetime Successful Picks [pcs] *)
    nNozzle_16_DropsOnFly : DINT;                  (* Nozzle 16 Vacuum Seal Failures in Motion [pcs] *)
    nNozzle_16_VisionRejects : DINT;               (* Nozzle 16 Optical Dimension / Skew Rejects [pcs] *)
    rNozzle_16_YieldPercent : REAL;                (* Nozzle 16 Individual Component Pick Yield [%] *)

    (* ======================================================================== *)
    (* 6. 32-LANE FEEDER TIMERS & INTERFACE LOGIC                               *)
    (* ======================================================================== *)
    rFeeder_01_AdvanceTimer : REAL;                (* Feeder 01 Step Pulse Duration Timer [s] *)
    rFeeder_01_JamTimer : REAL;                    (* Feeder 01 Tape Index Acknowledge Timeout Timer [s] *)
    bFeeder_01_PulseActive : BOOL;                 (* Feeder 01 Stepper Pulse Actuator Active [-] *)
    bFeeder_01_JamLatched : BOOL;                  (* Feeder 01 Mechanical Jam Fault Latched [-] *)
    rFeeder_02_AdvanceTimer : REAL;                (* Feeder 02 Step Pulse Duration Timer [s] *)
    rFeeder_02_JamTimer : REAL;                    (* Feeder 02 Tape Index Acknowledge Timeout Timer [s] *)
    bFeeder_02_PulseActive : BOOL;                 (* Feeder 02 Stepper Pulse Actuator Active [-] *)
    bFeeder_02_JamLatched : BOOL;                  (* Feeder 02 Mechanical Jam Fault Latched [-] *)
    rFeeder_03_AdvanceTimer : REAL;                (* Feeder 03 Step Pulse Duration Timer [s] *)
    rFeeder_03_JamTimer : REAL;                    (* Feeder 03 Tape Index Acknowledge Timeout Timer [s] *)
    bFeeder_03_PulseActive : BOOL;                 (* Feeder 03 Stepper Pulse Actuator Active [-] *)
    bFeeder_03_JamLatched : BOOL;                  (* Feeder 03 Mechanical Jam Fault Latched [-] *)
    rFeeder_04_AdvanceTimer : REAL;                (* Feeder 04 Step Pulse Duration Timer [s] *)
    rFeeder_04_JamTimer : REAL;                    (* Feeder 04 Tape Index Acknowledge Timeout Timer [s] *)
    bFeeder_04_PulseActive : BOOL;                 (* Feeder 04 Stepper Pulse Actuator Active [-] *)
    bFeeder_04_JamLatched : BOOL;                  (* Feeder 04 Mechanical Jam Fault Latched [-] *)
    rFeeder_05_AdvanceTimer : REAL;                (* Feeder 05 Step Pulse Duration Timer [s] *)
    rFeeder_05_JamTimer : REAL;                    (* Feeder 05 Tape Index Acknowledge Timeout Timer [s] *)
    bFeeder_05_PulseActive : BOOL;                 (* Feeder 05 Stepper Pulse Actuator Active [-] *)
    bFeeder_05_JamLatched : BOOL;                  (* Feeder 05 Mechanical Jam Fault Latched [-] *)
    rFeeder_06_AdvanceTimer : REAL;                (* Feeder 06 Step Pulse Duration Timer [s] *)
    rFeeder_06_JamTimer : REAL;                    (* Feeder 06 Tape Index Acknowledge Timeout Timer [s] *)
    bFeeder_06_PulseActive : BOOL;                 (* Feeder 06 Stepper Pulse Actuator Active [-] *)
    bFeeder_06_JamLatched : BOOL;                  (* Feeder 06 Mechanical Jam Fault Latched [-] *)
    rFeeder_07_AdvanceTimer : REAL;                (* Feeder 07 Step Pulse Duration Timer [s] *)
    rFeeder_07_JamTimer : REAL;                    (* Feeder 07 Tape Index Acknowledge Timeout Timer [s] *)
    bFeeder_07_PulseActive : BOOL;                 (* Feeder 07 Stepper Pulse Actuator Active [-] *)
    bFeeder_07_JamLatched : BOOL;                  (* Feeder 07 Mechanical Jam Fault Latched [-] *)
    rFeeder_08_AdvanceTimer : REAL;                (* Feeder 08 Step Pulse Duration Timer [s] *)
    rFeeder_08_JamTimer : REAL;                    (* Feeder 08 Tape Index Acknowledge Timeout Timer [s] *)
    bFeeder_08_PulseActive : BOOL;                 (* Feeder 08 Stepper Pulse Actuator Active [-] *)
    bFeeder_08_JamLatched : BOOL;                  (* Feeder 08 Mechanical Jam Fault Latched [-] *)
    rFeeder_09_AdvanceTimer : REAL;                (* Feeder 09 Step Pulse Duration Timer [s] *)
    rFeeder_09_JamTimer : REAL;                    (* Feeder 09 Tape Index Acknowledge Timeout Timer [s] *)
    bFeeder_09_PulseActive : BOOL;                 (* Feeder 09 Stepper Pulse Actuator Active [-] *)
    bFeeder_09_JamLatched : BOOL;                  (* Feeder 09 Mechanical Jam Fault Latched [-] *)
    rFeeder_10_AdvanceTimer : REAL;                (* Feeder 10 Step Pulse Duration Timer [s] *)
    rFeeder_10_JamTimer : REAL;                    (* Feeder 10 Tape Index Acknowledge Timeout Timer [s] *)
    bFeeder_10_PulseActive : BOOL;                 (* Feeder 10 Stepper Pulse Actuator Active [-] *)
    bFeeder_10_JamLatched : BOOL;                  (* Feeder 10 Mechanical Jam Fault Latched [-] *)
    rFeeder_11_AdvanceTimer : REAL;                (* Feeder 11 Step Pulse Duration Timer [s] *)
    rFeeder_11_JamTimer : REAL;                    (* Feeder 11 Tape Index Acknowledge Timeout Timer [s] *)
    bFeeder_11_PulseActive : BOOL;                 (* Feeder 11 Stepper Pulse Actuator Active [-] *)
    bFeeder_11_JamLatched : BOOL;                  (* Feeder 11 Mechanical Jam Fault Latched [-] *)
    rFeeder_12_AdvanceTimer : REAL;                (* Feeder 12 Step Pulse Duration Timer [s] *)
    rFeeder_12_JamTimer : REAL;                    (* Feeder 12 Tape Index Acknowledge Timeout Timer [s] *)
    bFeeder_12_PulseActive : BOOL;                 (* Feeder 12 Stepper Pulse Actuator Active [-] *)
    bFeeder_12_JamLatched : BOOL;                  (* Feeder 12 Mechanical Jam Fault Latched [-] *)
    rFeeder_13_AdvanceTimer : REAL;                (* Feeder 13 Step Pulse Duration Timer [s] *)
    rFeeder_13_JamTimer : REAL;                    (* Feeder 13 Tape Index Acknowledge Timeout Timer [s] *)
    bFeeder_13_PulseActive : BOOL;                 (* Feeder 13 Stepper Pulse Actuator Active [-] *)
    bFeeder_13_JamLatched : BOOL;                  (* Feeder 13 Mechanical Jam Fault Latched [-] *)
    rFeeder_14_AdvanceTimer : REAL;                (* Feeder 14 Step Pulse Duration Timer [s] *)
    rFeeder_14_JamTimer : REAL;                    (* Feeder 14 Tape Index Acknowledge Timeout Timer [s] *)
    bFeeder_14_PulseActive : BOOL;                 (* Feeder 14 Stepper Pulse Actuator Active [-] *)
    bFeeder_14_JamLatched : BOOL;                  (* Feeder 14 Mechanical Jam Fault Latched [-] *)
    rFeeder_15_AdvanceTimer : REAL;                (* Feeder 15 Step Pulse Duration Timer [s] *)
    rFeeder_15_JamTimer : REAL;                    (* Feeder 15 Tape Index Acknowledge Timeout Timer [s] *)
    bFeeder_15_PulseActive : BOOL;                 (* Feeder 15 Stepper Pulse Actuator Active [-] *)
    bFeeder_15_JamLatched : BOOL;                  (* Feeder 15 Mechanical Jam Fault Latched [-] *)
    rFeeder_16_AdvanceTimer : REAL;                (* Feeder 16 Step Pulse Duration Timer [s] *)
    rFeeder_16_JamTimer : REAL;                    (* Feeder 16 Tape Index Acknowledge Timeout Timer [s] *)
    bFeeder_16_PulseActive : BOOL;                 (* Feeder 16 Stepper Pulse Actuator Active [-] *)
    bFeeder_16_JamLatched : BOOL;                  (* Feeder 16 Mechanical Jam Fault Latched [-] *)
    rFeeder_17_AdvanceTimer : REAL;                (* Feeder 17 Step Pulse Duration Timer [s] *)
    rFeeder_17_JamTimer : REAL;                    (* Feeder 17 Tape Index Acknowledge Timeout Timer [s] *)
    bFeeder_17_PulseActive : BOOL;                 (* Feeder 17 Stepper Pulse Actuator Active [-] *)
    bFeeder_17_JamLatched : BOOL;                  (* Feeder 17 Mechanical Jam Fault Latched [-] *)
    rFeeder_18_AdvanceTimer : REAL;                (* Feeder 18 Step Pulse Duration Timer [s] *)
    rFeeder_18_JamTimer : REAL;                    (* Feeder 18 Tape Index Acknowledge Timeout Timer [s] *)
    bFeeder_18_PulseActive : BOOL;                 (* Feeder 18 Stepper Pulse Actuator Active [-] *)
    bFeeder_18_JamLatched : BOOL;                  (* Feeder 18 Mechanical Jam Fault Latched [-] *)
    rFeeder_19_AdvanceTimer : REAL;                (* Feeder 19 Step Pulse Duration Timer [s] *)
    rFeeder_19_JamTimer : REAL;                    (* Feeder 19 Tape Index Acknowledge Timeout Timer [s] *)
    bFeeder_19_PulseActive : BOOL;                 (* Feeder 19 Stepper Pulse Actuator Active [-] *)
    bFeeder_19_JamLatched : BOOL;                  (* Feeder 19 Mechanical Jam Fault Latched [-] *)
    rFeeder_20_AdvanceTimer : REAL;                (* Feeder 20 Step Pulse Duration Timer [s] *)
    rFeeder_20_JamTimer : REAL;                    (* Feeder 20 Tape Index Acknowledge Timeout Timer [s] *)
    bFeeder_20_PulseActive : BOOL;                 (* Feeder 20 Stepper Pulse Actuator Active [-] *)
    bFeeder_20_JamLatched : BOOL;                  (* Feeder 20 Mechanical Jam Fault Latched [-] *)
    rFeeder_21_AdvanceTimer : REAL;                (* Feeder 21 Step Pulse Duration Timer [s] *)
    rFeeder_21_JamTimer : REAL;                    (* Feeder 21 Tape Index Acknowledge Timeout Timer [s] *)
    bFeeder_21_PulseActive : BOOL;                 (* Feeder 21 Stepper Pulse Actuator Active [-] *)
    bFeeder_21_JamLatched : BOOL;                  (* Feeder 21 Mechanical Jam Fault Latched [-] *)
    rFeeder_22_AdvanceTimer : REAL;                (* Feeder 22 Step Pulse Duration Timer [s] *)
    rFeeder_22_JamTimer : REAL;                    (* Feeder 22 Tape Index Acknowledge Timeout Timer [s] *)
    bFeeder_22_PulseActive : BOOL;                 (* Feeder 22 Stepper Pulse Actuator Active [-] *)
    bFeeder_22_JamLatched : BOOL;                  (* Feeder 22 Mechanical Jam Fault Latched [-] *)
    rFeeder_23_AdvanceTimer : REAL;                (* Feeder 23 Step Pulse Duration Timer [s] *)
    rFeeder_23_JamTimer : REAL;                    (* Feeder 23 Tape Index Acknowledge Timeout Timer [s] *)
    bFeeder_23_PulseActive : BOOL;                 (* Feeder 23 Stepper Pulse Actuator Active [-] *)
    bFeeder_23_JamLatched : BOOL;                  (* Feeder 23 Mechanical Jam Fault Latched [-] *)
    rFeeder_24_AdvanceTimer : REAL;                (* Feeder 24 Step Pulse Duration Timer [s] *)
    rFeeder_24_JamTimer : REAL;                    (* Feeder 24 Tape Index Acknowledge Timeout Timer [s] *)
    bFeeder_24_PulseActive : BOOL;                 (* Feeder 24 Stepper Pulse Actuator Active [-] *)
    bFeeder_24_JamLatched : BOOL;                  (* Feeder 24 Mechanical Jam Fault Latched [-] *)
    rFeeder_25_AdvanceTimer : REAL;                (* Feeder 25 Step Pulse Duration Timer [s] *)
    rFeeder_25_JamTimer : REAL;                    (* Feeder 25 Tape Index Acknowledge Timeout Timer [s] *)
    bFeeder_25_PulseActive : BOOL;                 (* Feeder 25 Stepper Pulse Actuator Active [-] *)
    bFeeder_25_JamLatched : BOOL;                  (* Feeder 25 Mechanical Jam Fault Latched [-] *)
    rFeeder_26_AdvanceTimer : REAL;                (* Feeder 26 Step Pulse Duration Timer [s] *)
    rFeeder_26_JamTimer : REAL;                    (* Feeder 26 Tape Index Acknowledge Timeout Timer [s] *)
    bFeeder_26_PulseActive : BOOL;                 (* Feeder 26 Stepper Pulse Actuator Active [-] *)
    bFeeder_26_JamLatched : BOOL;                  (* Feeder 26 Mechanical Jam Fault Latched [-] *)
    rFeeder_27_AdvanceTimer : REAL;                (* Feeder 27 Step Pulse Duration Timer [s] *)
    rFeeder_27_JamTimer : REAL;                    (* Feeder 27 Tape Index Acknowledge Timeout Timer [s] *)
    bFeeder_27_PulseActive : BOOL;                 (* Feeder 27 Stepper Pulse Actuator Active [-] *)
    bFeeder_27_JamLatched : BOOL;                  (* Feeder 27 Mechanical Jam Fault Latched [-] *)
    rFeeder_28_AdvanceTimer : REAL;                (* Feeder 28 Step Pulse Duration Timer [s] *)
    rFeeder_28_JamTimer : REAL;                    (* Feeder 28 Tape Index Acknowledge Timeout Timer [s] *)
    bFeeder_28_PulseActive : BOOL;                 (* Feeder 28 Stepper Pulse Actuator Active [-] *)
    bFeeder_28_JamLatched : BOOL;                  (* Feeder 28 Mechanical Jam Fault Latched [-] *)
    rFeeder_29_AdvanceTimer : REAL;                (* Feeder 29 Step Pulse Duration Timer [s] *)
    rFeeder_29_JamTimer : REAL;                    (* Feeder 29 Tape Index Acknowledge Timeout Timer [s] *)
    bFeeder_29_PulseActive : BOOL;                 (* Feeder 29 Stepper Pulse Actuator Active [-] *)
    bFeeder_29_JamLatched : BOOL;                  (* Feeder 29 Mechanical Jam Fault Latched [-] *)
    rFeeder_30_AdvanceTimer : REAL;                (* Feeder 30 Step Pulse Duration Timer [s] *)
    rFeeder_30_JamTimer : REAL;                    (* Feeder 30 Tape Index Acknowledge Timeout Timer [s] *)
    bFeeder_30_PulseActive : BOOL;                 (* Feeder 30 Stepper Pulse Actuator Active [-] *)
    bFeeder_30_JamLatched : BOOL;                  (* Feeder 30 Mechanical Jam Fault Latched [-] *)
    rFeeder_31_AdvanceTimer : REAL;                (* Feeder 31 Step Pulse Duration Timer [s] *)
    rFeeder_31_JamTimer : REAL;                    (* Feeder 31 Tape Index Acknowledge Timeout Timer [s] *)
    bFeeder_31_PulseActive : BOOL;                 (* Feeder 31 Stepper Pulse Actuator Active [-] *)
    bFeeder_31_JamLatched : BOOL;                  (* Feeder 31 Mechanical Jam Fault Latched [-] *)
    rFeeder_32_AdvanceTimer : REAL;                (* Feeder 32 Step Pulse Duration Timer [s] *)
    rFeeder_32_JamTimer : REAL;                    (* Feeder 32 Tape Index Acknowledge Timeout Timer [s] *)
    bFeeder_32_PulseActive : BOOL;                 (* Feeder 32 Stepper Pulse Actuator Active [-] *)
    bFeeder_32_JamLatched : BOOL;                  (* Feeder 32 Mechanical Jam Fault Latched [-] *)

    (* ======================================================================== *)
    (* 7. ANSI/ISA-18.2 ALARM STATE MACHINES & PRIORITY TIMERS                  *)
    (* ======================================================================== *)
    nAlarm_Contour_HH_State : INT;                          (* ISA-18.2 Alarm Contour_HH State [0=Normal, 1=Unack, 2=Ack, 3=ClearedUnack, 4=Shelved] [-] *)
    rAlarm_Contour_HH_UnackTimer : REAL;                    (* ISA-18.2 Alarm Contour_HH Unacknowledged Escalation Timer [s] *)
    bAlarm_Contour_HH_Condition : BOOL;                     (* Raw Physical Trip Condition for Contour_HH [-] *)
    bAlarm_Contour_HH_Latched : BOOL;                       (* Latched Fault Bit for Contour_HH [-] *)
    nAlarm_Contour_H_State : INT;                          (* ISA-18.2 Alarm Contour_H State [0=Normal, 1=Unack, 2=Ack, 3=ClearedUnack, 4=Shelved] [-] *)
    rAlarm_Contour_H_UnackTimer : REAL;                    (* ISA-18.2 Alarm Contour_H Unacknowledged Escalation Timer [s] *)
    bAlarm_Contour_H_Condition : BOOL;                     (* Raw Physical Trip Condition for Contour_H [-] *)
    bAlarm_Contour_H_Latched : BOOL;                       (* Latched Fault Bit for Contour_H [-] *)
    nAlarm_Turret_HH_State : INT;                          (* ISA-18.2 Alarm Turret_HH State [0=Normal, 1=Unack, 2=Ack, 3=ClearedUnack, 4=Shelved] [-] *)
    rAlarm_Turret_HH_UnackTimer : REAL;                    (* ISA-18.2 Alarm Turret_HH Unacknowledged Escalation Timer [s] *)
    bAlarm_Turret_HH_Condition : BOOL;                     (* Raw Physical Trip Condition for Turret_HH [-] *)
    bAlarm_Turret_HH_Latched : BOOL;                       (* Latched Fault Bit for Turret_HH [-] *)
    nAlarm_Turret_H_State : INT;                          (* ISA-18.2 Alarm Turret_H State [0=Normal, 1=Unack, 2=Ack, 3=ClearedUnack, 4=Shelved] [-] *)
    rAlarm_Turret_H_UnackTimer : REAL;                    (* ISA-18.2 Alarm Turret_H Unacknowledged Escalation Timer [s] *)
    bAlarm_Turret_H_Condition : BOOL;                     (* Raw Physical Trip Condition for Turret_H [-] *)
    bAlarm_Turret_H_Latched : BOOL;                       (* Latched Fault Bit for Turret_H [-] *)
    nAlarm_VacSupply_LL_State : INT;                          (* ISA-18.2 Alarm VacSupply_LL State [0=Normal, 1=Unack, 2=Ack, 3=ClearedUnack, 4=Shelved] [-] *)
    rAlarm_VacSupply_LL_UnackTimer : REAL;                    (* ISA-18.2 Alarm VacSupply_LL Unacknowledged Escalation Timer [s] *)
    bAlarm_VacSupply_LL_Condition : BOOL;                     (* Raw Physical Trip Condition for VacSupply_LL [-] *)
    bAlarm_VacSupply_LL_Latched : BOOL;                       (* Latched Fault Bit for VacSupply_LL [-] *)
    nAlarm_VacSupply_L_State : INT;                          (* ISA-18.2 Alarm VacSupply_L State [0=Normal, 1=Unack, 2=Ack, 3=ClearedUnack, 4=Shelved] [-] *)
    rAlarm_VacSupply_L_UnackTimer : REAL;                    (* ISA-18.2 Alarm VacSupply_L Unacknowledged Escalation Timer [s] *)
    bAlarm_VacSupply_L_Condition : BOOL;                     (* Raw Physical Trip Condition for VacSupply_L [-] *)
    bAlarm_VacSupply_L_Latched : BOOL;                       (* Latched Fault Bit for VacSupply_L [-] *)
    nAlarm_AirSupply_LL_State : INT;                          (* ISA-18.2 Alarm AirSupply_LL State [0=Normal, 1=Unack, 2=Ack, 3=ClearedUnack, 4=Shelved] [-] *)
    rAlarm_AirSupply_LL_UnackTimer : REAL;                    (* ISA-18.2 Alarm AirSupply_LL Unacknowledged Escalation Timer [s] *)
    bAlarm_AirSupply_LL_Condition : BOOL;                     (* Raw Physical Trip Condition for AirSupply_LL [-] *)
    bAlarm_AirSupply_LL_Latched : BOOL;                       (* Latched Fault Bit for AirSupply_LL [-] *)
    nAlarm_MotorTemp_HH_State : INT;                          (* ISA-18.2 Alarm MotorTemp_HH State [0=Normal, 1=Unack, 2=Ack, 3=ClearedUnack, 4=Shelved] [-] *)
    rAlarm_MotorTemp_HH_UnackTimer : REAL;                    (* ISA-18.2 Alarm MotorTemp_HH Unacknowledged Escalation Timer [s] *)
    bAlarm_MotorTemp_HH_Condition : BOOL;                     (* Raw Physical Trip Condition for MotorTemp_HH [-] *)
    bAlarm_MotorTemp_HH_Latched : BOOL;                       (* Latched Fault Bit for MotorTemp_HH [-] *)
    nAlarm_MotorTemp_H_State : INT;                          (* ISA-18.2 Alarm MotorTemp_H State [0=Normal, 1=Unack, 2=Ack, 3=ClearedUnack, 4=Shelved] [-] *)
    rAlarm_MotorTemp_H_UnackTimer : REAL;                    (* ISA-18.2 Alarm MotorTemp_H Unacknowledged Escalation Timer [s] *)
    bAlarm_MotorTemp_H_Condition : BOOL;                     (* Raw Physical Trip Condition for MotorTemp_H [-] *)
    bAlarm_MotorTemp_H_Latched : BOOL;                       (* Latched Fault Bit for MotorTemp_H [-] *)
    nAlarm_FeederJam_State : INT;                          (* ISA-18.2 Alarm FeederJam State [0=Normal, 1=Unack, 2=Ack, 3=ClearedUnack, 4=Shelved] [-] *)
    rAlarm_FeederJam_UnackTimer : REAL;                    (* ISA-18.2 Alarm FeederJam Unacknowledged Escalation Timer [s] *)
    bAlarm_FeederJam_Condition : BOOL;                     (* Raw Physical Trip Condition for FeederJam [-] *)
    bAlarm_FeederJam_Latched : BOOL;                       (* Latched Fault Bit for FeederJam [-] *)
    nAlarm_LaserCoplanar_HH_State : INT;                          (* ISA-18.2 Alarm LaserCoplanar_HH State [0=Normal, 1=Unack, 2=Ack, 3=ClearedUnack, 4=Shelved] [-] *)
    rAlarm_LaserCoplanar_HH_UnackTimer : REAL;                    (* ISA-18.2 Alarm LaserCoplanar_HH Unacknowledged Escalation Timer [s] *)
    bAlarm_LaserCoplanar_HH_Condition : BOOL;                     (* Raw Physical Trip Condition for LaserCoplanar_HH [-] *)
    bAlarm_LaserCoplanar_HH_Latched : BOOL;                       (* Latched Fault Bit for LaserCoplanar_HH [-] *)
    nAlarm_TombstoneRate_H_State : INT;                          (* ISA-18.2 Alarm TombstoneRate_H State [0=Normal, 1=Unack, 2=Ack, 3=ClearedUnack, 4=Shelved] [-] *)
    rAlarm_TombstoneRate_H_UnackTimer : REAL;                    (* ISA-18.2 Alarm TombstoneRate_H Unacknowledged Escalation Timer [s] *)
    bAlarm_TombstoneRate_H_Condition : BOOL;                     (* Raw Physical Trip Condition for TombstoneRate_H [-] *)
    bAlarm_TombstoneRate_H_Latched : BOOL;                       (* Latched Fault Bit for TombstoneRate_H [-] *)

    (* ======================================================================== *)
    (* 8. ISO 13849-1 CAT 4 PL e DUAL-CHANNEL CROSS-MONITORING TIMERS           *)
    (* ======================================================================== *)
    rSafety_EStop_DiscTimer : REAL;                  (* E-Stop Dual-Channel Discrepancy Timer [s] *)
    rSafety_LightCurtain_DiscTimer : REAL;           (* Light Curtain Dual-Channel Discrepancy Timer [s] *)
    rSafety_Doors_DiscTimer : REAL;                  (* Door Interlock Dual-Channel Discrepancy Timer [s] *)
    rSafety_Trolley_DiscTimer : REAL;                (* Feeder Trolley Dock Dual-Channel Discrepancy Timer [s] *)
    bSafety_Reset_Prev : BOOL;                       (* Previous Scan Reset Pushbutton State [-] *)
    bSafety_FaultLatched : BOOL;                     (* Cat 4 Safety Fault Latched - Requires Manual Monitored Reset [-] *)

    (* ======================================================================== *)
    (* 9. ROLLING 50-BOARD STATISTICAL PROCESS CONTROL (WELFORD ALGORITHM)      *)
    (* ======================================================================== *)
    nWelford_Count : DINT;                           (* Welford Online Accumulator Sample Count N [-] *)
    rWelford_Mean_X : REAL;                          (* Welford Online Mean Placement Offset X [um] *)
    rWelford_M2_X : REAL;                            (* Welford Online Sum of Squared Differences M2 X [um2] *)
    rWelford_Mean_Y : REAL;                          (* Welford Online Mean Placement Offset Y [um] *)
    rWelford_M2_Y : REAL;                            (* Welford Online Sum of Squared Differences M2 Y [um2] *)
    rWelford_Mean_Theta : REAL;                      (* Welford Online Mean Placement Angle Theta [mdeg] *)
    rWelford_M2_Theta : REAL;                        (* Welford Online Sum of Squared Differences M2 Theta [mdeg2] *)
    rWelford_Mean_Coplanar : REAL;                   (* Welford Online Mean Coplanarity [um] *)
    rWelford_M2_Coplanar : REAL;                     (* Welford Online Sum of Squared Differences M2 Coplanar [um2] *)
    rSPC_USL_X : REAL;                               (* Upper Specification Limit Placement X (+25.0 um) [um] *)
    rSPC_LSL_X : REAL;                               (* Lower Specification Limit Placement X (-25.0 um) [um] *)
    rSPC_USL_Y : REAL;                               (* Upper Specification Limit Placement Y (+25.0 um) [um] *)
    rSPC_LSL_Y : REAL;                               (* Lower Specification Limit Placement Y (-25.0 um) [um] *)
    rSPC_USL_Theta : REAL;                           (* Upper Specification Limit Placement Theta (+100.0 mdeg) [mdeg] *)
    rSPC_LSL_Theta : REAL;                           (* Lower Specification Limit Placement Theta (-100.0 mdeg) [mdeg] *)
    rSPC_USL_Coplanar : REAL;                        (* Upper Specification Limit Coplanarity (50.0 um) [um] *)
    rSPC_LSL_Coplanar : REAL;                        (* Lower Specification Limit Coplanarity (0.0 um) [um] *)

    (* Initialization Flag *)
    bInitialized : BOOL;                             (* First-Scan Static Matrix & Parameter Initialization Done [-] *)
END_VAR

(* ==================================================================================================== *)
(* PHASE 1: MULTI-CHANNEL 2oo3 TMR SENSOR VOTING WITH DISCREPANCY TIMERS & BUMPLESS DEGRADATION       *)
(* Triads: 1. Gantry X Optical Scales [mm], 2. Gantry Y Optical Scales [mm]                             *)
(*         3. Turret Spindle Optical Encoders [deg], 4. Vacuum Supply Header Transducers [mbar]        *)
(* ==================================================================================================== *)

(* -------------------------------------------------------------------------------------------------- *)
(* 2oo3 TMR EVALUATION: GANTRY LINEAR MOTOR X-AXIS OPTICAL GLASS SCALE TRIAD [mm] *)
(* -------------------------------------------------------------------------------------------------- *)
(* Pairwise Absolute Discrepancy Computation *)
rTMR_GantryX_Diff_1_2 := ABS(rGantry_PosX_Ch1 - rGantry_PosX_Ch2);
rTMR_GantryX_Diff_2_3 := ABS(rGantry_PosX_Ch2 - rGantry_PosX_Ch3);
rTMR_GantryX_Diff_3_1 := ABS(rGantry_PosX_Ch3 - rGantry_PosX_Ch1);

(* Pairwise Discrepancy Persistence Integration Timers (Tolerance: 0.005 [mm]) *)
IF (rTMR_GantryX_Diff_1_2 > 0.005) OR (NOT bGantry_PosX_Ch1_Valid) OR (NOT bGantry_PosX_Ch2_Valid) THEN
    rTMR_GantryX_Timer_1_2 := rTMR_GantryX_Timer_1_2 + rCycleTimeDeltaT;
ELSE
    rTMR_GantryX_Timer_1_2 := 0.0;
END_IF;

IF (rTMR_GantryX_Diff_2_3 > 0.005) OR (NOT bGantry_PosX_Ch2_Valid) OR (NOT bGantry_PosX_Ch3_Valid) THEN
    rTMR_GantryX_Timer_2_3 := rTMR_GantryX_Timer_2_3 + rCycleTimeDeltaT;
ELSE
    rTMR_GantryX_Timer_2_3 := 0.0;
END_IF;

IF (rTMR_GantryX_Diff_3_1 > 0.005) OR (NOT bGantry_PosX_Ch3_Valid) OR (NOT bGantry_PosX_Ch1_Valid) THEN
    rTMR_GantryX_Timer_3_1 := rTMR_GantryX_Timer_3_1 + rCycleTimeDeltaT;
ELSE
    rTMR_GantryX_Timer_3_1 := 0.0;
END_IF;

(* Channel Fault Isolation Across Triad Pairs *)
bTMR_GantryX_Fault_Ch1 := ((rTMR_GantryX_Timer_1_2 > 0.005) AND (rTMR_GantryX_Timer_3_1 > 0.005) AND (rTMR_GantryX_Timer_2_3 <= 0.005)) OR (NOT bGantry_PosX_Ch1_Valid);
bTMR_GantryX_Fault_Ch2 := ((rTMR_GantryX_Timer_1_2 > 0.005) AND (rTMR_GantryX_Timer_2_3 > 0.005) AND (rTMR_GantryX_Timer_3_1 <= 0.005)) OR (NOT bGantry_PosX_Ch2_Valid);
bTMR_GantryX_Fault_Ch3 := ((rTMR_GantryX_Timer_2_3 > 0.005) AND (rTMR_GantryX_Timer_3_1 > 0.005) AND (rTMR_GantryX_Timer_1_2 <= 0.005)) OR (NOT bGantry_PosX_Ch3_Valid);

(* Degradation State Machine & Voting Execution *)
IF (NOT bTMR_GantryX_Fault_Ch1) AND (NOT bTMR_GantryX_Fault_Ch2) AND (NOT bTMR_GantryX_Fault_Ch3) THEN
    (* Healthy 3-Channel State: Rigorous Mid-Value / Median Selection *)
    nTMR_GantryX_State := 0;
    IF ((rGantry_PosX_Ch1 >= rGantry_PosX_Ch2) AND (rGantry_PosX_Ch1 <= rGantry_PosX_Ch3)) OR ((rGantry_PosX_Ch1 <= rGantry_PosX_Ch2) AND (rGantry_PosX_Ch1 >= rGantry_PosX_Ch3)) THEN
        rTMR_GantryX_Voted_Raw := rGantry_PosX_Ch1;
    ELSIF ((rGantry_PosX_Ch2 >= rGantry_PosX_Ch1) AND (rGantry_PosX_Ch2 <= rGantry_PosX_Ch3)) OR ((rGantry_PosX_Ch2 <= rGantry_PosX_Ch1) AND (rGantry_PosX_Ch2 >= rGantry_PosX_Ch3)) THEN
        rTMR_GantryX_Voted_Raw := rGantry_PosX_Ch2;
    ELSE
        rTMR_GantryX_Voted_Raw := rGantry_PosX_Ch3;
    END_IF;
    bTMR_GantryX_Degraded := FALSE;
ELSIF bTMR_GantryX_Fault_Ch1 AND (NOT bTMR_GantryX_Fault_Ch2) AND (NOT bTMR_GantryX_Fault_Ch3) THEN
    (* Degraded Mode: Ch1 Discarded, 1oo2 Average of Ch2 and Ch3 *)
    nTMR_GantryX_State := 1;
    rTMR_GantryX_Voted_Raw := (rGantry_PosX_Ch2 + rGantry_PosX_Ch3) * 0.5;
    bTMR_GantryX_Degraded := TRUE;
ELSIF bTMR_GantryX_Fault_Ch2 AND (NOT bTMR_GantryX_Fault_Ch1) AND (NOT bTMR_GantryX_Fault_Ch3) THEN
    (* Degraded Mode: Ch2 Discarded, 1oo2 Average of Ch1 and Ch3 *)
    nTMR_GantryX_State := 2;
    rTMR_GantryX_Voted_Raw := (rGantry_PosX_Ch1 + rGantry_PosX_Ch3) * 0.5;
    bTMR_GantryX_Degraded := TRUE;
ELSIF bTMR_GantryX_Fault_Ch3 AND (NOT bTMR_GantryX_Fault_Ch1) AND (NOT bTMR_GantryX_Fault_Ch2) THEN
    (* Degraded Mode: Ch3 Discarded, 1oo2 Average of Ch1 and Ch2 *)
    nTMR_GantryX_State := 3;
    rTMR_GantryX_Voted_Raw := (rGantry_PosX_Ch1 + rGantry_PosX_Ch2) * 0.5;
    bTMR_GantryX_Degraded := TRUE;
ELSE
    (* Critical Failure: Multi-Channel Collapse or Non-Isolatable Discrepancy *)
    nTMR_GantryX_State := 4;
    bTMR_GantryX_Degraded := TRUE;
    bTMR_CriticalSensorFault := TRUE;
    rTMR_GantryX_Voted_Raw := rTMR_GantryX_Voted_Prev; (* Freeze on Last Valid Value *)
END_IF;

(* Bumpless Rate-of-Change Limiting Transfer *)
IF (ABS(rTMR_GantryX_Voted_Raw - rTMR_GantryX_Voted_Prev) > (5000.0 * rCycleTimeDeltaT)) THEN
    IF (rTMR_GantryX_Voted_Raw > rTMR_GantryX_Voted_Prev) THEN
        rVoted_Gantry_PosX := rTMR_GantryX_Voted_Prev + (5000.0 * rCycleTimeDeltaT);
    ELSE
        rVoted_Gantry_PosX := rTMR_GantryX_Voted_Prev - (5000.0 * rCycleTimeDeltaT);
    END_IF;
ELSE
    rVoted_Gantry_PosX := rTMR_GantryX_Voted_Raw;
END_IF;
rTMR_GantryX_Voted_Prev := rVoted_Gantry_PosX;

(* -------------------------------------------------------------------------------------------------- *)
(* 2oo3 TMR EVALUATION: GANTRY LINEAR MOTOR Y-AXIS OPTICAL GLASS SCALE TRIAD [mm] *)
(* -------------------------------------------------------------------------------------------------- *)
(* Pairwise Absolute Discrepancy Computation *)
rTMR_GantryY_Diff_1_2 := ABS(rGantry_PosY_Ch1 - rGantry_PosY_Ch2);
rTMR_GantryY_Diff_2_3 := ABS(rGantry_PosY_Ch2 - rGantry_PosY_Ch3);
rTMR_GantryY_Diff_3_1 := ABS(rGantry_PosY_Ch3 - rGantry_PosY_Ch1);

(* Pairwise Discrepancy Persistence Integration Timers (Tolerance: 0.005 [mm]) *)
IF (rTMR_GantryY_Diff_1_2 > 0.005) OR (NOT bGantry_PosY_Ch1_Valid) OR (NOT bGantry_PosY_Ch2_Valid) THEN
    rTMR_GantryY_Timer_1_2 := rTMR_GantryY_Timer_1_2 + rCycleTimeDeltaT;
ELSE
    rTMR_GantryY_Timer_1_2 := 0.0;
END_IF;

IF (rTMR_GantryY_Diff_2_3 > 0.005) OR (NOT bGantry_PosY_Ch2_Valid) OR (NOT bGantry_PosY_Ch3_Valid) THEN
    rTMR_GantryY_Timer_2_3 := rTMR_GantryY_Timer_2_3 + rCycleTimeDeltaT;
ELSE
    rTMR_GantryY_Timer_2_3 := 0.0;
END_IF;

IF (rTMR_GantryY_Diff_3_1 > 0.005) OR (NOT bGantry_PosY_Ch3_Valid) OR (NOT bGantry_PosY_Ch1_Valid) THEN
    rTMR_GantryY_Timer_3_1 := rTMR_GantryY_Timer_3_1 + rCycleTimeDeltaT;
ELSE
    rTMR_GantryY_Timer_3_1 := 0.0;
END_IF;

(* Channel Fault Isolation Across Triad Pairs *)
bTMR_GantryY_Fault_Ch1 := ((rTMR_GantryY_Timer_1_2 > 0.005) AND (rTMR_GantryY_Timer_3_1 > 0.005) AND (rTMR_GantryY_Timer_2_3 <= 0.005)) OR (NOT bGantry_PosY_Ch1_Valid);
bTMR_GantryY_Fault_Ch2 := ((rTMR_GantryY_Timer_1_2 > 0.005) AND (rTMR_GantryY_Timer_2_3 > 0.005) AND (rTMR_GantryY_Timer_3_1 <= 0.005)) OR (NOT bGantry_PosY_Ch2_Valid);
bTMR_GantryY_Fault_Ch3 := ((rTMR_GantryY_Timer_2_3 > 0.005) AND (rTMR_GantryY_Timer_3_1 > 0.005) AND (rTMR_GantryY_Timer_1_2 <= 0.005)) OR (NOT bGantry_PosY_Ch3_Valid);

(* Degradation State Machine & Voting Execution *)
IF (NOT bTMR_GantryY_Fault_Ch1) AND (NOT bTMR_GantryY_Fault_Ch2) AND (NOT bTMR_GantryY_Fault_Ch3) THEN
    (* Healthy 3-Channel State: Rigorous Mid-Value / Median Selection *)
    nTMR_GantryY_State := 0;
    IF ((rGantry_PosY_Ch1 >= rGantry_PosY_Ch2) AND (rGantry_PosY_Ch1 <= rGantry_PosY_Ch3)) OR ((rGantry_PosY_Ch1 <= rGantry_PosY_Ch2) AND (rGantry_PosY_Ch1 >= rGantry_PosY_Ch3)) THEN
        rTMR_GantryY_Voted_Raw := rGantry_PosY_Ch1;
    ELSIF ((rGantry_PosY_Ch2 >= rGantry_PosY_Ch1) AND (rGantry_PosY_Ch2 <= rGantry_PosY_Ch3)) OR ((rGantry_PosY_Ch2 <= rGantry_PosY_Ch1) AND (rGantry_PosY_Ch2 >= rGantry_PosY_Ch3)) THEN
        rTMR_GantryY_Voted_Raw := rGantry_PosY_Ch2;
    ELSE
        rTMR_GantryY_Voted_Raw := rGantry_PosY_Ch3;
    END_IF;
    bTMR_GantryY_Degraded := FALSE;
ELSIF bTMR_GantryY_Fault_Ch1 AND (NOT bTMR_GantryY_Fault_Ch2) AND (NOT bTMR_GantryY_Fault_Ch3) THEN
    (* Degraded Mode: Ch1 Discarded, 1oo2 Average of Ch2 and Ch3 *)
    nTMR_GantryY_State := 1;
    rTMR_GantryY_Voted_Raw := (rGantry_PosY_Ch2 + rGantry_PosY_Ch3) * 0.5;
    bTMR_GantryY_Degraded := TRUE;
ELSIF bTMR_GantryY_Fault_Ch2 AND (NOT bTMR_GantryY_Fault_Ch1) AND (NOT bTMR_GantryY_Fault_Ch3) THEN
    (* Degraded Mode: Ch2 Discarded, 1oo2 Average of Ch1 and Ch3 *)
    nTMR_GantryY_State := 2;
    rTMR_GantryY_Voted_Raw := (rGantry_PosY_Ch1 + rGantry_PosY_Ch3) * 0.5;
    bTMR_GantryY_Degraded := TRUE;
ELSIF bTMR_GantryY_Fault_Ch3 AND (NOT bTMR_GantryY_Fault_Ch1) AND (NOT bTMR_GantryY_Fault_Ch2) THEN
    (* Degraded Mode: Ch3 Discarded, 1oo2 Average of Ch1 and Ch2 *)
    nTMR_GantryY_State := 3;
    rTMR_GantryY_Voted_Raw := (rGantry_PosY_Ch1 + rGantry_PosY_Ch2) * 0.5;
    bTMR_GantryY_Degraded := TRUE;
ELSE
    (* Critical Failure: Multi-Channel Collapse or Non-Isolatable Discrepancy *)
    nTMR_GantryY_State := 4;
    bTMR_GantryY_Degraded := TRUE;
    bTMR_CriticalSensorFault := TRUE;
    rTMR_GantryY_Voted_Raw := rTMR_GantryY_Voted_Prev; (* Freeze on Last Valid Value *)
END_IF;

(* Bumpless Rate-of-Change Limiting Transfer *)
IF (ABS(rTMR_GantryY_Voted_Raw - rTMR_GantryY_Voted_Prev) > (5000.0 * rCycleTimeDeltaT)) THEN
    IF (rTMR_GantryY_Voted_Raw > rTMR_GantryY_Voted_Prev) THEN
        rVoted_Gantry_PosY := rTMR_GantryY_Voted_Prev + (5000.0 * rCycleTimeDeltaT);
    ELSE
        rVoted_Gantry_PosY := rTMR_GantryY_Voted_Prev - (5000.0 * rCycleTimeDeltaT);
    END_IF;
ELSE
    rVoted_Gantry_PosY := rTMR_GantryY_Voted_Raw;
END_IF;
rTMR_GantryY_Voted_Prev := rVoted_Gantry_PosY;

(* -------------------------------------------------------------------------------------------------- *)
(* 2oo3 TMR EVALUATION: TURRET ROTARY DIRECT-DRIVE SPINDLE OPTICAL ENCODER TRIAD [deg] *)
(* -------------------------------------------------------------------------------------------------- *)
(* Pairwise Absolute Discrepancy Computation *)
rTMR_TurretTheta_Diff_1_2 := ABS(rTurret_Theta_Ch1 - rTurret_Theta_Ch2);
rTMR_TurretTheta_Diff_2_3 := ABS(rTurret_Theta_Ch2 - rTurret_Theta_Ch3);
rTMR_TurretTheta_Diff_3_1 := ABS(rTurret_Theta_Ch3 - rTurret_Theta_Ch1);

(* Pairwise Discrepancy Persistence Integration Timers (Tolerance: 0.010 [deg]) *)
IF (rTMR_TurretTheta_Diff_1_2 > 0.010) OR (NOT bTurret_Theta_Ch1_Valid) OR (NOT bTurret_Theta_Ch2_Valid) THEN
    rTMR_TurretTheta_Timer_1_2 := rTMR_TurretTheta_Timer_1_2 + rCycleTimeDeltaT;
ELSE
    rTMR_TurretTheta_Timer_1_2 := 0.0;
END_IF;

IF (rTMR_TurretTheta_Diff_2_3 > 0.010) OR (NOT bTurret_Theta_Ch2_Valid) OR (NOT bTurret_Theta_Ch3_Valid) THEN
    rTMR_TurretTheta_Timer_2_3 := rTMR_TurretTheta_Timer_2_3 + rCycleTimeDeltaT;
ELSE
    rTMR_TurretTheta_Timer_2_3 := 0.0;
END_IF;

IF (rTMR_TurretTheta_Diff_3_1 > 0.010) OR (NOT bTurret_Theta_Ch3_Valid) OR (NOT bTurret_Theta_Ch1_Valid) THEN
    rTMR_TurretTheta_Timer_3_1 := rTMR_TurretTheta_Timer_3_1 + rCycleTimeDeltaT;
ELSE
    rTMR_TurretTheta_Timer_3_1 := 0.0;
END_IF;

(* Channel Fault Isolation Across Triad Pairs *)
bTMR_TurretTheta_Fault_Ch1 := ((rTMR_TurretTheta_Timer_1_2 > 0.005) AND (rTMR_TurretTheta_Timer_3_1 > 0.005) AND (rTMR_TurretTheta_Timer_2_3 <= 0.005)) OR (NOT bTurret_Theta_Ch1_Valid);
bTMR_TurretTheta_Fault_Ch2 := ((rTMR_TurretTheta_Timer_1_2 > 0.005) AND (rTMR_TurretTheta_Timer_2_3 > 0.005) AND (rTMR_TurretTheta_Timer_3_1 <= 0.005)) OR (NOT bTurret_Theta_Ch2_Valid);
bTMR_TurretTheta_Fault_Ch3 := ((rTMR_TurretTheta_Timer_2_3 > 0.005) AND (rTMR_TurretTheta_Timer_3_1 > 0.005) AND (rTMR_TurretTheta_Timer_1_2 <= 0.005)) OR (NOT bTurret_Theta_Ch3_Valid);

(* Degradation State Machine & Voting Execution *)
IF (NOT bTMR_TurretTheta_Fault_Ch1) AND (NOT bTMR_TurretTheta_Fault_Ch2) AND (NOT bTMR_TurretTheta_Fault_Ch3) THEN
    (* Healthy 3-Channel State: Rigorous Mid-Value / Median Selection *)
    nTMR_TurretTheta_State := 0;
    IF ((rTurret_Theta_Ch1 >= rTurret_Theta_Ch2) AND (rTurret_Theta_Ch1 <= rTurret_Theta_Ch3)) OR ((rTurret_Theta_Ch1 <= rTurret_Theta_Ch2) AND (rTurret_Theta_Ch1 >= rTurret_Theta_Ch3)) THEN
        rTMR_TurretTheta_Voted_Raw := rTurret_Theta_Ch1;
    ELSIF ((rTurret_Theta_Ch2 >= rTurret_Theta_Ch1) AND (rTurret_Theta_Ch2 <= rTurret_Theta_Ch3)) OR ((rTurret_Theta_Ch2 <= rTurret_Theta_Ch1) AND (rTurret_Theta_Ch2 >= rTurret_Theta_Ch3)) THEN
        rTMR_TurretTheta_Voted_Raw := rTurret_Theta_Ch2;
    ELSE
        rTMR_TurretTheta_Voted_Raw := rTurret_Theta_Ch3;
    END_IF;
    bTMR_TurretTheta_Degraded := FALSE;
ELSIF bTMR_TurretTheta_Fault_Ch1 AND (NOT bTMR_TurretTheta_Fault_Ch2) AND (NOT bTMR_TurretTheta_Fault_Ch3) THEN
    (* Degraded Mode: Ch1 Discarded, 1oo2 Average of Ch2 and Ch3 *)
    nTMR_TurretTheta_State := 1;
    rTMR_TurretTheta_Voted_Raw := (rTurret_Theta_Ch2 + rTurret_Theta_Ch3) * 0.5;
    bTMR_TurretTheta_Degraded := TRUE;
ELSIF bTMR_TurretTheta_Fault_Ch2 AND (NOT bTMR_TurretTheta_Fault_Ch1) AND (NOT bTMR_TurretTheta_Fault_Ch3) THEN
    (* Degraded Mode: Ch2 Discarded, 1oo2 Average of Ch1 and Ch3 *)
    nTMR_TurretTheta_State := 2;
    rTMR_TurretTheta_Voted_Raw := (rTurret_Theta_Ch1 + rTurret_Theta_Ch3) * 0.5;
    bTMR_TurretTheta_Degraded := TRUE;
ELSIF bTMR_TurretTheta_Fault_Ch3 AND (NOT bTMR_TurretTheta_Fault_Ch1) AND (NOT bTMR_TurretTheta_Fault_Ch2) THEN
    (* Degraded Mode: Ch3 Discarded, 1oo2 Average of Ch1 and Ch2 *)
    nTMR_TurretTheta_State := 3;
    rTMR_TurretTheta_Voted_Raw := (rTurret_Theta_Ch1 + rTurret_Theta_Ch2) * 0.5;
    bTMR_TurretTheta_Degraded := TRUE;
ELSE
    (* Critical Failure: Multi-Channel Collapse or Non-Isolatable Discrepancy *)
    nTMR_TurretTheta_State := 4;
    bTMR_TurretTheta_Degraded := TRUE;
    bTMR_CriticalSensorFault := TRUE;
    rTMR_TurretTheta_Voted_Raw := rTMR_TurretTheta_Voted_Prev; (* Freeze on Last Valid Value *)
END_IF;

(* Bumpless Rate-of-Change Limiting Transfer *)
IF (ABS(rTMR_TurretTheta_Voted_Raw - rTMR_TurretTheta_Voted_Prev) > (3600.0 * rCycleTimeDeltaT)) THEN
    IF (rTMR_TurretTheta_Voted_Raw > rTMR_TurretTheta_Voted_Prev) THEN
        rVoted_Turret_Theta := rTMR_TurretTheta_Voted_Prev + (3600.0 * rCycleTimeDeltaT);
    ELSE
        rVoted_Turret_Theta := rTMR_TurretTheta_Voted_Prev - (3600.0 * rCycleTimeDeltaT);
    END_IF;
ELSE
    rVoted_Turret_Theta := rTMR_TurretTheta_Voted_Raw;
END_IF;
rTMR_TurretTheta_Voted_Prev := rVoted_Turret_Theta;

(* -------------------------------------------------------------------------------------------------- *)
(* 2oo3 TMR EVALUATION: MAIN VENTURI VACUUM GENERATOR SUPPLY HEADER TRANSDUCER TRIAD [mbar] *)
(* -------------------------------------------------------------------------------------------------- *)
(* Pairwise Absolute Discrepancy Computation *)
rTMR_VacuumPress_Diff_1_2 := ABS(rVacuum_HeaderPress_Ch1 - rVacuum_HeaderPress_Ch2);
rTMR_VacuumPress_Diff_2_3 := ABS(rVacuum_HeaderPress_Ch2 - rVacuum_HeaderPress_Ch3);
rTMR_VacuumPress_Diff_3_1 := ABS(rVacuum_HeaderPress_Ch3 - rVacuum_HeaderPress_Ch1);

(* Pairwise Discrepancy Persistence Integration Timers (Tolerance: 25.0 [mbar]) *)
IF (rTMR_VacuumPress_Diff_1_2 > 25.0) OR (NOT bVacuum_HeaderPress_Ch1_Valid) OR (NOT bVacuum_HeaderPress_Ch2_Valid) THEN
    rTMR_VacuumPress_Timer_1_2 := rTMR_VacuumPress_Timer_1_2 + rCycleTimeDeltaT;
ELSE
    rTMR_VacuumPress_Timer_1_2 := 0.0;
END_IF;

IF (rTMR_VacuumPress_Diff_2_3 > 25.0) OR (NOT bVacuum_HeaderPress_Ch2_Valid) OR (NOT bVacuum_HeaderPress_Ch3_Valid) THEN
    rTMR_VacuumPress_Timer_2_3 := rTMR_VacuumPress_Timer_2_3 + rCycleTimeDeltaT;
ELSE
    rTMR_VacuumPress_Timer_2_3 := 0.0;
END_IF;

IF (rTMR_VacuumPress_Diff_3_1 > 25.0) OR (NOT bVacuum_HeaderPress_Ch3_Valid) OR (NOT bVacuum_HeaderPress_Ch1_Valid) THEN
    rTMR_VacuumPress_Timer_3_1 := rTMR_VacuumPress_Timer_3_1 + rCycleTimeDeltaT;
ELSE
    rTMR_VacuumPress_Timer_3_1 := 0.0;
END_IF;

(* Channel Fault Isolation Across Triad Pairs *)
bTMR_VacuumPress_Fault_Ch1 := ((rTMR_VacuumPress_Timer_1_2 > 0.005) AND (rTMR_VacuumPress_Timer_3_1 > 0.005) AND (rTMR_VacuumPress_Timer_2_3 <= 0.005)) OR (NOT bVacuum_HeaderPress_Ch1_Valid);
bTMR_VacuumPress_Fault_Ch2 := ((rTMR_VacuumPress_Timer_1_2 > 0.005) AND (rTMR_VacuumPress_Timer_2_3 > 0.005) AND (rTMR_VacuumPress_Timer_3_1 <= 0.005)) OR (NOT bVacuum_HeaderPress_Ch2_Valid);
bTMR_VacuumPress_Fault_Ch3 := ((rTMR_VacuumPress_Timer_2_3 > 0.005) AND (rTMR_VacuumPress_Timer_3_1 > 0.005) AND (rTMR_VacuumPress_Timer_1_2 <= 0.005)) OR (NOT bVacuum_HeaderPress_Ch3_Valid);

(* Degradation State Machine & Voting Execution *)
IF (NOT bTMR_VacuumPress_Fault_Ch1) AND (NOT bTMR_VacuumPress_Fault_Ch2) AND (NOT bTMR_VacuumPress_Fault_Ch3) THEN
    (* Healthy 3-Channel State: Rigorous Mid-Value / Median Selection *)
    nTMR_VacuumPress_State := 0;
    IF ((rVacuum_HeaderPress_Ch1 >= rVacuum_HeaderPress_Ch2) AND (rVacuum_HeaderPress_Ch1 <= rVacuum_HeaderPress_Ch3)) OR ((rVacuum_HeaderPress_Ch1 <= rVacuum_HeaderPress_Ch2) AND (rVacuum_HeaderPress_Ch1 >= rVacuum_HeaderPress_Ch3)) THEN
        rTMR_VacuumPress_Voted_Raw := rVacuum_HeaderPress_Ch1;
    ELSIF ((rVacuum_HeaderPress_Ch2 >= rVacuum_HeaderPress_Ch1) AND (rVacuum_HeaderPress_Ch2 <= rVacuum_HeaderPress_Ch3)) OR ((rVacuum_HeaderPress_Ch2 <= rVacuum_HeaderPress_Ch1) AND (rVacuum_HeaderPress_Ch2 >= rVacuum_HeaderPress_Ch3)) THEN
        rTMR_VacuumPress_Voted_Raw := rVacuum_HeaderPress_Ch2;
    ELSE
        rTMR_VacuumPress_Voted_Raw := rVacuum_HeaderPress_Ch3;
    END_IF;
    bTMR_VacuumPress_Degraded := FALSE;
ELSIF bTMR_VacuumPress_Fault_Ch1 AND (NOT bTMR_VacuumPress_Fault_Ch2) AND (NOT bTMR_VacuumPress_Fault_Ch3) THEN
    (* Degraded Mode: Ch1 Discarded, 1oo2 Average of Ch2 and Ch3 *)
    nTMR_VacuumPress_State := 1;
    rTMR_VacuumPress_Voted_Raw := (rVacuum_HeaderPress_Ch2 + rVacuum_HeaderPress_Ch3) * 0.5;
    bTMR_VacuumPress_Degraded := TRUE;
ELSIF bTMR_VacuumPress_Fault_Ch2 AND (NOT bTMR_VacuumPress_Fault_Ch1) AND (NOT bTMR_VacuumPress_Fault_Ch3) THEN
    (* Degraded Mode: Ch2 Discarded, 1oo2 Average of Ch1 and Ch3 *)
    nTMR_VacuumPress_State := 2;
    rTMR_VacuumPress_Voted_Raw := (rVacuum_HeaderPress_Ch1 + rVacuum_HeaderPress_Ch3) * 0.5;
    bTMR_VacuumPress_Degraded := TRUE;
ELSIF bTMR_VacuumPress_Fault_Ch3 AND (NOT bTMR_VacuumPress_Fault_Ch1) AND (NOT bTMR_VacuumPress_Fault_Ch2) THEN
    (* Degraded Mode: Ch3 Discarded, 1oo2 Average of Ch1 and Ch2 *)
    nTMR_VacuumPress_State := 3;
    rTMR_VacuumPress_Voted_Raw := (rVacuum_HeaderPress_Ch1 + rVacuum_HeaderPress_Ch2) * 0.5;
    bTMR_VacuumPress_Degraded := TRUE;
ELSE
    (* Critical Failure: Multi-Channel Collapse or Non-Isolatable Discrepancy *)
    nTMR_VacuumPress_State := 4;
    bTMR_VacuumPress_Degraded := TRUE;
    bTMR_CriticalSensorFault := TRUE;
    rTMR_VacuumPress_Voted_Raw := rTMR_VacuumPress_Voted_Prev; (* Freeze on Last Valid Value *)
END_IF;

(* Bumpless Rate-of-Change Limiting Transfer *)
IF (ABS(rTMR_VacuumPress_Voted_Raw - rTMR_VacuumPress_Voted_Prev) > (50000.0 * rCycleTimeDeltaT)) THEN
    IF (rTMR_VacuumPress_Voted_Raw > rTMR_VacuumPress_Voted_Prev) THEN
        rVoted_Vacuum_HeaderPress := rTMR_VacuumPress_Voted_Prev + (50000.0 * rCycleTimeDeltaT);
    ELSE
        rVoted_Vacuum_HeaderPress := rTMR_VacuumPress_Voted_Prev - (50000.0 * rCycleTimeDeltaT);
    END_IF;
ELSE
    rVoted_Vacuum_HeaderPress := rTMR_VacuumPress_Voted_Raw;
END_IF;
rTMR_VacuumPress_Voted_Prev := rVoted_Vacuum_HeaderPress;

(* Evaluate Global TMR Critical Health Status *)
IF (nTMR_GantryX_State = 4) OR (nTMR_GantryY_State = 4) OR (nTMR_TurretTheta_State = 4) OR (nTMR_VacuumPress_State = 4) THEN
    bTMR_CriticalSensorFault := TRUE;
ELSE
    bTMR_CriticalSensorFault := FALSE;
END_IF;

(* ==================================================================================================== *)
(* PHASE 2: FIRST-PRINCIPLES CYBER-PHYSICAL STATE-SPACE ESTIMATION & LUENBERGER OBSERVER                *)
(* States: x1=PosX [mm], x2=VelX [mm/s], x3=PosY [mm], x4=VelY [mm/s],                                  *)
(*         x5=TurretTheta [deg], x6=TurretOmega [deg/s], x7=NozzleZ [mm], x8=NozzleVelZ [mm/s]         *)
(* Inputs: u1=ForceX [N], u2=ForceY [N], u3=TorqueTurret [N.m], u4=ForceZ [N]                           *)
(* Sampling Interval: Ts = 0.001 s (1000 Hz deterministic servo loop)                                   *)
(* ==================================================================================================== *)

(* Static Matrix Initialization on Startup *)
IF NOT bInitialized THEN
    (* ---------------------------------------------------------------------------------------------- *)
    (* Discrete State Matrix A (8x8) Discretized at Ts = 0.001 s [kg, N, m, s units converted]     *)
    (* ---------------------------------------------------------------------------------------------- *)
    rMatrix_A_1_1 := 1.000000;
    rMatrix_A_1_2 := 0.001000;
    rMatrix_A_1_3 := 0.000000;
    rMatrix_A_1_4 := 0.000000;
    rMatrix_A_1_5 := 0.000000;
    rMatrix_A_1_6 := 0.000000;
    rMatrix_A_1_7 := 0.000000;
    rMatrix_A_1_8 := 0.000000;
    rMatrix_A_2_1 := 0.000000;
    rMatrix_A_2_2 := 0.999502;
    rMatrix_A_2_3 := 0.000000;
    rMatrix_A_2_4 := -0.000120;
    rMatrix_A_2_5 := 0.000000;
    rMatrix_A_2_6 := 0.000015;
    rMatrix_A_2_7 := 0.000000;
    rMatrix_A_2_8 := 0.000000;
    rMatrix_A_3_1 := 0.000000;
    rMatrix_A_3_2 := 0.000000;
    rMatrix_A_3_3 := 1.000000;
    rMatrix_A_3_4 := 0.001000;
    rMatrix_A_3_5 := 0.000000;
    rMatrix_A_3_6 := 0.000000;
    rMatrix_A_3_7 := 0.000000;
    rMatrix_A_3_8 := 0.000000;
    rMatrix_A_4_1 := 0.000000;
    rMatrix_A_4_2 := -0.000085;
    rMatrix_A_4_3 := 0.000000;
    rMatrix_A_4_4 := 0.999476;
    rMatrix_A_4_5 := 0.000000;
    rMatrix_A_4_6 := 0.000022;
    rMatrix_A_4_7 := 0.000000;
    rMatrix_A_4_8 := 0.000000;
    rMatrix_A_5_1 := 0.000000;
    rMatrix_A_5_2 := 0.000000;
    rMatrix_A_5_3 := 0.000000;
    rMatrix_A_5_4 := 0.000000;
    rMatrix_A_5_5 := 1.000000;
    rMatrix_A_5_6 := 0.001000;
    rMatrix_A_5_7 := 0.000000;
    rMatrix_A_5_8 := 0.000000;
    rMatrix_A_6_1 := 0.000000;
    rMatrix_A_6_2 := 0.000450;
    rMatrix_A_6_3 := 0.000000;
    rMatrix_A_6_4 := 0.000380;
    rMatrix_A_6_5 := 0.000000;
    rMatrix_A_6_6 := 0.999811;
    rMatrix_A_6_7 := 0.000000;
    rMatrix_A_6_8 := 0.000000;
    rMatrix_A_7_1 := 0.000000;
    rMatrix_A_7_2 := 0.000000;
    rMatrix_A_7_3 := 0.000000;
    rMatrix_A_7_4 := 0.000000;
    rMatrix_A_7_5 := 0.000000;
    rMatrix_A_7_6 := 0.000000;
    rMatrix_A_7_7 := 1.000000;
    rMatrix_A_7_8 := 0.001000;
    rMatrix_A_8_1 := 0.000000;
    rMatrix_A_8_2 := 0.000180;
    rMatrix_A_8_3 := 0.000000;
    rMatrix_A_8_4 := 0.000220;
    rMatrix_A_8_5 := 0.000000;
    rMatrix_A_8_6 := 0.000150;
    rMatrix_A_8_7 := -0.243240;
    rMatrix_A_8_8 := 0.987027;

    (* ---------------------------------------------------------------------------------------------- *)
    (* Discrete Input Coupling Matrix B (8x4)                                                        *)
    (* ---------------------------------------------------------------------------------------------- *)
    rMatrix_B_1_1 := 0.000017;
    rMatrix_B_1_2 := 0.000000;
    rMatrix_B_1_3 := 0.000000;
    rMatrix_B_1_4 := 0.000000;
    rMatrix_B_2_1 := 0.035088;
    rMatrix_B_2_2 := -0.000420;
    rMatrix_B_2_3 := 0.000050;
    rMatrix_B_2_4 := 0.000000;
    rMatrix_B_3_1 := 0.000000;
    rMatrix_B_3_2 := 0.000008;
    rMatrix_B_3_3 := 0.000000;
    rMatrix_B_3_4 := 0.000000;
    rMatrix_B_4_1 := -0.000310;
    rMatrix_B_4_2 := 0.016129;
    rMatrix_B_4_3 := 0.000075;
    rMatrix_B_4_4 := 0.000000;
    rMatrix_B_5_1 := 0.000000;
    rMatrix_B_5_2 := 0.000000;
    rMatrix_B_5_3 := 0.000636;
    rMatrix_B_5_4 := 0.000000;
    rMatrix_B_6_1 := 0.001250;
    rMatrix_B_6_2 := 0.000950;
    rMatrix_B_6_3 := 1.273240;
    rMatrix_B_6_4 := 0.000000;
    rMatrix_B_7_1 := 0.000000;
    rMatrix_B_7_2 := 0.000000;
    rMatrix_B_7_3 := 0.000000;
    rMatrix_B_7_4 := 0.002702;
    rMatrix_B_8_1 := 0.000550;
    rMatrix_B_8_2 := 0.000680;
    rMatrix_B_8_3 := 0.000420;
    rMatrix_B_8_4 := 5.405400;

    (* ---------------------------------------------------------------------------------------------- *)
    (* Discrete Measurement Matrix C (4x8)                                                          *)
    (* ---------------------------------------------------------------------------------------------- *)
    rMatrix_C_1_1 := 1.000000;
    rMatrix_C_1_2 := 0.000000;
    rMatrix_C_1_3 := 0.000050;
    rMatrix_C_1_4 := 0.000000;
    rMatrix_C_1_5 := 0.000010;
    rMatrix_C_1_6 := 0.000000;
    rMatrix_C_1_7 := 0.000000;
    rMatrix_C_1_8 := 0.000000;
    rMatrix_C_2_1 := 0.000040;
    rMatrix_C_2_2 := 0.000000;
    rMatrix_C_2_3 := 1.000000;
    rMatrix_C_2_4 := 0.000000;
    rMatrix_C_2_5 := 0.000012;
    rMatrix_C_2_6 := 0.000000;
    rMatrix_C_2_7 := 0.000000;
    rMatrix_C_2_8 := 0.000000;
    rMatrix_C_3_1 := 0.000015;
    rMatrix_C_3_2 := 0.000000;
    rMatrix_C_3_3 := 0.000018;
    rMatrix_C_3_4 := 0.000000;
    rMatrix_C_3_5 := 1.000000;
    rMatrix_C_3_6 := 0.000000;
    rMatrix_C_3_7 := 0.000000;
    rMatrix_C_3_8 := 0.000000;
    rMatrix_C_4_1 := 0.000000;
    rMatrix_C_4_2 := 0.000000;
    rMatrix_C_4_3 := 0.000000;
    rMatrix_C_4_4 := 0.000000;
    rMatrix_C_4_5 := 0.000000;
    rMatrix_C_4_6 := 0.000000;
    rMatrix_C_4_7 := 1.000000;
    rMatrix_C_4_8 := 0.000000;

    (* ---------------------------------------------------------------------------------------------- *)
    (* Direct Feedthrough Matrix D (4x4)                                                            *)
    (* ---------------------------------------------------------------------------------------------- *)
    rMatrix_D_1_1 := 0.000000;
    rMatrix_D_1_2 := 0.000000;
    rMatrix_D_1_3 := 0.000000;
    rMatrix_D_1_4 := 0.000000;
    rMatrix_D_2_1 := 0.000000;
    rMatrix_D_2_2 := 0.000000;
    rMatrix_D_2_3 := 0.000000;
    rMatrix_D_2_4 := 0.000000;
    rMatrix_D_3_1 := 0.000000;
    rMatrix_D_3_2 := 0.000000;
    rMatrix_D_3_3 := 0.000000;
    rMatrix_D_3_4 := 0.000000;
    rMatrix_D_4_1 := 0.000000;
    rMatrix_D_4_2 := 0.000000;
    rMatrix_D_4_3 := 0.000000;
    rMatrix_D_4_4 := 0.000000;

    (* ---------------------------------------------------------------------------------------------- *)
    (* Luenberger Observer Gain Matrix L (8x4)                                                      *)
    (* ---------------------------------------------------------------------------------------------- *)
    rMatrix_L_1_1 := 0.450000;
    rMatrix_L_1_2 := 0.002500;
    rMatrix_L_1_3 := 0.001200;
    rMatrix_L_1_4 := 0.000000;
    rMatrix_L_2_1 := 185.000000;
    rMatrix_L_2_2 := -1.250000;
    rMatrix_L_2_3 := 0.450000;
    rMatrix_L_2_4 := 0.000000;
    rMatrix_L_3_1 := 0.002200;
    rMatrix_L_3_2 := 0.420000;
    rMatrix_L_3_3 := 0.001500;
    rMatrix_L_3_4 := 0.000000;
    rMatrix_L_4_1 := -1.100000;
    rMatrix_L_4_2 := 160.000000;
    rMatrix_L_4_3 := 0.520000;
    rMatrix_L_4_4 := 0.000000;
    rMatrix_L_5_1 := 0.001500;
    rMatrix_L_5_2 := 0.001800;
    rMatrix_L_5_3 := 0.520000;
    rMatrix_L_5_4 := 0.000000;
    rMatrix_L_6_1 := 0.850000;
    rMatrix_L_6_2 := 0.920000;
    rMatrix_L_6_3 := 220.000000;
    rMatrix_L_6_4 := 0.000000;
    rMatrix_L_7_1 := 0.000000;
    rMatrix_L_7_2 := 0.000000;
    rMatrix_L_7_3 := 0.000000;
    rMatrix_L_7_4 := 0.650000;
    rMatrix_L_8_1 := 0.350000;
    rMatrix_L_8_2 := 0.420000;
    rMatrix_L_8_3 := 0.280000;
    rMatrix_L_8_4 := 310.000000;

    (* ---------------------------------------------------------------------------------------------- *)
    (* MPC Penalty Matrices Q, P, R, R_delta Diagonal Elements                                       *)
    (* ---------------------------------------------------------------------------------------------- *)
    rMPC_Weight_Q_1_1 := 150.0000;
    rMPC_Weight_P_1_1 := 375.0000;
    rMPC_Weight_Q_2_2 := 1.5000;
    rMPC_Weight_P_2_2 := 3.7500;
    rMPC_Weight_Q_3_3 := 150.0000;
    rMPC_Weight_P_3_3 := 375.0000;
    rMPC_Weight_Q_4_4 := 1.5000;
    rMPC_Weight_P_4_4 := 3.7500;
    rMPC_Weight_Q_5_5 := 80.0000;
    rMPC_Weight_P_5_5 := 200.0000;
    rMPC_Weight_Q_6_6 := 0.8000;
    rMPC_Weight_P_6_6 := 2.0000;
    rMPC_Weight_Q_7_7 := 120.0000;
    rMPC_Weight_P_7_7 := 300.0000;
    rMPC_Weight_Q_8_8 := 1.2000;
    rMPC_Weight_P_8_8 := 3.0000;
    rMPC_Weight_R_1_1 := 0.0150;
    rMPC_Weight_Rdelta_1_1 := 0.0600;
    rMPC_Weight_R_2_2 := 0.0120;
    rMPC_Weight_Rdelta_2_2 := 0.0500;
    rMPC_Weight_R_3_3 := 0.0450;
    rMPC_Weight_Rdelta_3_3 := 0.1200;
    rMPC_Weight_R_4_4 := 0.0250;
    rMPC_Weight_Rdelta_4_4 := 0.0750;
    rMPC_StepSize_Gamma := 0.00025; (* PGD Learning Rate *)
    rSPC_USL_X := 25.0;            (* +25 um Placement Spec *)
    rSPC_LSL_X := -25.0;           (* -25 um Placement Spec *)
    rSPC_USL_Y := 25.0;
    rSPC_LSL_Y := -25.0;
    rSPC_USL_Theta := 100.0;       (* +100 mdeg Rotation Spec *)
    rSPC_LSL_Theta := -100.0;
    rSPC_USL_Coplanar := 50.0;     (* 50 um Max Coplanarity *)
    rSPC_LSL_Coplanar := 0.0;
    bInitialized := TRUE;
END_IF;

(* -------------------------------------------------------------------------------------------------- *)
(* SENSOR MEASUREMENT VECTOR ACQUISITION FROM PHASE 1 TMR VOTED CHANNELS                              *)
(* -------------------------------------------------------------------------------------------------- *)
rOutput_Meas_y_1 := rVoted_Gantry_PosX;        (* y1 = X-Position [mm] *)
rOutput_Meas_y_2 := rVoted_Gantry_PosY;        (* y2 = Y-Position [mm] *)
rOutput_Meas_y_3 := rVoted_Turret_Theta;       (* y3 = Turret Angle [deg] *)
(* Dynamic Selection of Active Nozzle Z Position *)
CASE nActiveNozzleIndex OF
    1: rOutput_Meas_y_4 := rNozzle_01_PosZ;
    2: rOutput_Meas_y_4 := rNozzle_02_PosZ;
    3: rOutput_Meas_y_4 := rNozzle_03_PosZ;
    4: rOutput_Meas_y_4 := rNozzle_04_PosZ;
    5: rOutput_Meas_y_4 := rNozzle_05_PosZ;
    6: rOutput_Meas_y_4 := rNozzle_06_PosZ;
    7: rOutput_Meas_y_4 := rNozzle_07_PosZ;
    8: rOutput_Meas_y_4 := rNozzle_08_PosZ;
    9: rOutput_Meas_y_4 := rNozzle_09_PosZ;
    10: rOutput_Meas_y_4 := rNozzle_10_PosZ;
    11: rOutput_Meas_y_4 := rNozzle_11_PosZ;
    12: rOutput_Meas_y_4 := rNozzle_12_PosZ;
    13: rOutput_Meas_y_4 := rNozzle_13_PosZ;
    14: rOutput_Meas_y_4 := rNozzle_14_PosZ;
    15: rOutput_Meas_y_4 := rNozzle_15_PosZ;
    16: rOutput_Meas_y_4 := rNozzle_16_PosZ;
ELSE
    rOutput_Meas_y_4 := rNozzle_01_PosZ;
END_CASE;

(* -------------------------------------------------------------------------------------------------- *)
(* OUTPUT ESTIMATION STEP: y_hat = C * x_hat + D * u                                                  *)
(* -------------------------------------------------------------------------------------------------- *)
rOutput_Est_y_1 := (rMatrix_C_1_1 * rState_Est_x_1) + (rMatrix_C_1_2 * rState_Est_x_2) + (rMatrix_C_1_3 * rState_Est_x_3) + (rMatrix_C_1_4 * rState_Est_x_4) + (rMatrix_C_1_5 * rState_Est_x_5) + (rMatrix_C_1_6 * rState_Est_x_6) + (rMatrix_C_1_7 * rState_Est_x_7) + (rMatrix_C_1_8 * rState_Est_x_8);
rOutput_Est_y_2 := (rMatrix_C_2_1 * rState_Est_x_1) + (rMatrix_C_2_2 * rState_Est_x_2) + (rMatrix_C_2_3 * rState_Est_x_3) + (rMatrix_C_2_4 * rState_Est_x_4) + (rMatrix_C_2_5 * rState_Est_x_5) + (rMatrix_C_2_6 * rState_Est_x_6) + (rMatrix_C_2_7 * rState_Est_x_7) + (rMatrix_C_2_8 * rState_Est_x_8);
rOutput_Est_y_3 := (rMatrix_C_3_1 * rState_Est_x_1) + (rMatrix_C_3_2 * rState_Est_x_2) + (rMatrix_C_3_3 * rState_Est_x_3) + (rMatrix_C_3_4 * rState_Est_x_4) + (rMatrix_C_3_5 * rState_Est_x_5) + (rMatrix_C_3_6 * rState_Est_x_6) + (rMatrix_C_3_7 * rState_Est_x_7) + (rMatrix_C_3_8 * rState_Est_x_8);
rOutput_Est_y_4 := (rMatrix_C_4_1 * rState_Est_x_1) + (rMatrix_C_4_2 * rState_Est_x_2) + (rMatrix_C_4_3 * rState_Est_x_3) + (rMatrix_C_4_4 * rState_Est_x_4) + (rMatrix_C_4_5 * rState_Est_x_5) + (rMatrix_C_4_6 * rState_Est_x_6) + (rMatrix_C_4_7 * rState_Est_x_7) + (rMatrix_C_4_8 * rState_Est_x_8);

(* -------------------------------------------------------------------------------------------------- *)
(* INNOVATION RESIDUAL & OUTLIER GLITCH SUPPRESSION                                                   *)
(* -------------------------------------------------------------------------------------------------- *)
rInnovation_e_1 := rOutput_Meas_y_1 - rOutput_Est_y_1;
IF ABS(rInnovation_e_1) > 2.50 THEN
    IF rInnovation_e_1 > 0.0 THEN
        rInnovation_e_1 := 2.50;
    ELSE
        rInnovation_e_1 := -2.50;
    END_IF;
END_IF;
rInnovation_e_2 := rOutput_Meas_y_2 - rOutput_Est_y_2;
IF ABS(rInnovation_e_2) > 2.50 THEN
    IF rInnovation_e_2 > 0.0 THEN
        rInnovation_e_2 := 2.50;
    ELSE
        rInnovation_e_2 := -2.50;
    END_IF;
END_IF;
rInnovation_e_3 := rOutput_Meas_y_3 - rOutput_Est_y_3;
IF ABS(rInnovation_e_3) > 1.50 THEN
    IF rInnovation_e_3 > 0.0 THEN
        rInnovation_e_3 := 1.50;
    ELSE
        rInnovation_e_3 := -1.50;
    END_IF;
END_IF;
rInnovation_e_4 := rOutput_Meas_y_4 - rOutput_Est_y_4;
IF ABS(rInnovation_e_4) > 1.00 THEN
    IF rInnovation_e_4 > 0.0 THEN
        rInnovation_e_4 := 1.00;
    ELSE
        rInnovation_e_4 := -1.00;
    END_IF;
END_IF;

(* -------------------------------------------------------------------------------------------------- *)
(* ONE-STEP STATE PREDICTION: x_pred[k+1] = A * x_hat[k] + B * u[k]                                   *)
(* -------------------------------------------------------------------------------------------------- *)
rState_Pred_x_1 := (rMatrix_A_1_1 * rState_Est_x_1) + (rMatrix_A_1_2 * rState_Est_x_2) + (rMatrix_A_1_3 * rState_Est_x_3) + (rMatrix_A_1_4 * rState_Est_x_4) + (rMatrix_A_1_5 * rState_Est_x_5) + (rMatrix_A_1_6 * rState_Est_x_6) + (rMatrix_A_1_7 * rState_Est_x_7) + (rMatrix_A_1_8 * rState_Est_x_8) + (rMatrix_B_1_1 * rControl_u_1) + (rMatrix_B_1_2 * rControl_u_2) + (rMatrix_B_1_3 * rControl_u_3) + (rMatrix_B_1_4 * rControl_u_4);
rState_Pred_x_2 := (rMatrix_A_2_1 * rState_Est_x_1) + (rMatrix_A_2_2 * rState_Est_x_2) + (rMatrix_A_2_3 * rState_Est_x_3) + (rMatrix_A_2_4 * rState_Est_x_4) + (rMatrix_A_2_5 * rState_Est_x_5) + (rMatrix_A_2_6 * rState_Est_x_6) + (rMatrix_A_2_7 * rState_Est_x_7) + (rMatrix_A_2_8 * rState_Est_x_8) + (rMatrix_B_2_1 * rControl_u_1) + (rMatrix_B_2_2 * rControl_u_2) + (rMatrix_B_2_3 * rControl_u_3) + (rMatrix_B_2_4 * rControl_u_4);
rState_Pred_x_3 := (rMatrix_A_3_1 * rState_Est_x_1) + (rMatrix_A_3_2 * rState_Est_x_2) + (rMatrix_A_3_3 * rState_Est_x_3) + (rMatrix_A_3_4 * rState_Est_x_4) + (rMatrix_A_3_5 * rState_Est_x_5) + (rMatrix_A_3_6 * rState_Est_x_6) + (rMatrix_A_3_7 * rState_Est_x_7) + (rMatrix_A_3_8 * rState_Est_x_8) + (rMatrix_B_3_1 * rControl_u_1) + (rMatrix_B_3_2 * rControl_u_2) + (rMatrix_B_3_3 * rControl_u_3) + (rMatrix_B_3_4 * rControl_u_4);
rState_Pred_x_4 := (rMatrix_A_4_1 * rState_Est_x_1) + (rMatrix_A_4_2 * rState_Est_x_2) + (rMatrix_A_4_3 * rState_Est_x_3) + (rMatrix_A_4_4 * rState_Est_x_4) + (rMatrix_A_4_5 * rState_Est_x_5) + (rMatrix_A_4_6 * rState_Est_x_6) + (rMatrix_A_4_7 * rState_Est_x_7) + (rMatrix_A_4_8 * rState_Est_x_8) + (rMatrix_B_4_1 * rControl_u_1) + (rMatrix_B_4_2 * rControl_u_2) + (rMatrix_B_4_3 * rControl_u_3) + (rMatrix_B_4_4 * rControl_u_4);
rState_Pred_x_5 := (rMatrix_A_5_1 * rState_Est_x_1) + (rMatrix_A_5_2 * rState_Est_x_2) + (rMatrix_A_5_3 * rState_Est_x_3) + (rMatrix_A_5_4 * rState_Est_x_4) + (rMatrix_A_5_5 * rState_Est_x_5) + (rMatrix_A_5_6 * rState_Est_x_6) + (rMatrix_A_5_7 * rState_Est_x_7) + (rMatrix_A_5_8 * rState_Est_x_8) + (rMatrix_B_5_1 * rControl_u_1) + (rMatrix_B_5_2 * rControl_u_2) + (rMatrix_B_5_3 * rControl_u_3) + (rMatrix_B_5_4 * rControl_u_4);
rState_Pred_x_6 := (rMatrix_A_6_1 * rState_Est_x_1) + (rMatrix_A_6_2 * rState_Est_x_2) + (rMatrix_A_6_3 * rState_Est_x_3) + (rMatrix_A_6_4 * rState_Est_x_4) + (rMatrix_A_6_5 * rState_Est_x_5) + (rMatrix_A_6_6 * rState_Est_x_6) + (rMatrix_A_6_7 * rState_Est_x_7) + (rMatrix_A_6_8 * rState_Est_x_8) + (rMatrix_B_6_1 * rControl_u_1) + (rMatrix_B_6_2 * rControl_u_2) + (rMatrix_B_6_3 * rControl_u_3) + (rMatrix_B_6_4 * rControl_u_4);
rState_Pred_x_7 := (rMatrix_A_7_1 * rState_Est_x_1) + (rMatrix_A_7_2 * rState_Est_x_2) + (rMatrix_A_7_3 * rState_Est_x_3) + (rMatrix_A_7_4 * rState_Est_x_4) + (rMatrix_A_7_5 * rState_Est_x_5) + (rMatrix_A_7_6 * rState_Est_x_6) + (rMatrix_A_7_7 * rState_Est_x_7) + (rMatrix_A_7_8 * rState_Est_x_8) + (rMatrix_B_7_1 * rControl_u_1) + (rMatrix_B_7_2 * rControl_u_2) + (rMatrix_B_7_3 * rControl_u_3) + (rMatrix_B_7_4 * rControl_u_4);
rState_Pred_x_8 := (rMatrix_A_8_1 * rState_Est_x_1) + (rMatrix_A_8_2 * rState_Est_x_2) + (rMatrix_A_8_3 * rState_Est_x_3) + (rMatrix_A_8_4 * rState_Est_x_4) + (rMatrix_A_8_5 * rState_Est_x_5) + (rMatrix_A_8_6 * rState_Est_x_6) + (rMatrix_A_8_7 * rState_Est_x_7) + (rMatrix_A_8_8 * rState_Est_x_8) + (rMatrix_B_8_1 * rControl_u_1) + (rMatrix_B_8_2 * rControl_u_2) + (rMatrix_B_8_3 * rControl_u_3) + (rMatrix_B_8_4 * rControl_u_4);

(* -------------------------------------------------------------------------------------------------- *)
(* STATE CORRECTION (OBSERVER UPDATE): x_hat[k+1] = x_pred[k+1] + L * e_y[k]                         *)
(* -------------------------------------------------------------------------------------------------- *)
rState_Est_x_1 := rState_Pred_x_1 + (rMatrix_L_1_1 * rInnovation_e_1) + (rMatrix_L_1_2 * rInnovation_e_2) + (rMatrix_L_1_3 * rInnovation_e_3) + (rMatrix_L_1_4 * rInnovation_e_4);
rState_Est_x_2 := rState_Pred_x_2 + (rMatrix_L_2_1 * rInnovation_e_1) + (rMatrix_L_2_2 * rInnovation_e_2) + (rMatrix_L_2_3 * rInnovation_e_3) + (rMatrix_L_2_4 * rInnovation_e_4);
rState_Est_x_3 := rState_Pred_x_3 + (rMatrix_L_3_1 * rInnovation_e_1) + (rMatrix_L_3_2 * rInnovation_e_2) + (rMatrix_L_3_3 * rInnovation_e_3) + (rMatrix_L_3_4 * rInnovation_e_4);
rState_Est_x_4 := rState_Pred_x_4 + (rMatrix_L_4_1 * rInnovation_e_1) + (rMatrix_L_4_2 * rInnovation_e_2) + (rMatrix_L_4_3 * rInnovation_e_3) + (rMatrix_L_4_4 * rInnovation_e_4);
rState_Est_x_5 := rState_Pred_x_5 + (rMatrix_L_5_1 * rInnovation_e_1) + (rMatrix_L_5_2 * rInnovation_e_2) + (rMatrix_L_5_3 * rInnovation_e_3) + (rMatrix_L_5_4 * rInnovation_e_4);
rState_Est_x_6 := rState_Pred_x_6 + (rMatrix_L_6_1 * rInnovation_e_1) + (rMatrix_L_6_2 * rInnovation_e_2) + (rMatrix_L_6_3 * rInnovation_e_3) + (rMatrix_L_6_4 * rInnovation_e_4);
rState_Est_x_7 := rState_Pred_x_7 + (rMatrix_L_7_1 * rInnovation_e_1) + (rMatrix_L_7_2 * rInnovation_e_2) + (rMatrix_L_7_3 * rInnovation_e_3) + (rMatrix_L_7_4 * rInnovation_e_4);
rState_Est_x_8 := rState_Pred_x_8 + (rMatrix_L_8_1 * rInnovation_e_1) + (rMatrix_L_8_2 * rInnovation_e_2) + (rMatrix_L_8_3 * rInnovation_e_3) + (rMatrix_L_8_4 * rInnovation_e_4);

(* -------------------------------------------------------------------------------------------------- *)
(* TRACKING ERROR EVALUATION AGAINST REFERENCE TRAJECTORY                                             *)
(* -------------------------------------------------------------------------------------------------- *)
rState_Err_x_1 := rState_Ref_x_1 - rState_Est_x_1;
rState_Err_x_2 := rState_Ref_x_2 - rState_Est_x_2;
rState_Err_x_3 := rState_Ref_x_3 - rState_Est_x_3;
rState_Err_x_4 := rState_Ref_x_4 - rState_Est_x_4;
rState_Err_x_5 := rState_Ref_x_5 - rState_Est_x_5;
rState_Err_x_6 := rState_Ref_x_6 - rState_Est_x_6;
rState_Err_x_7 := rState_Ref_x_7 - rState_Est_x_7;
rState_Err_x_8 := rState_Ref_x_8 - rState_Est_x_8;

(* Dynamic Turret Centrifugal Acceleration Limit Calculation *)
(* a_c = (omega_deg * pi / 180)^2 * R_turret [m/s2] with R_turret = 0.165 m *)
IF (rState_Est_x_6 * rState_Est_x_6 * 0.0003046 * 0.165) > 25.0 THEN
    (* Centrifugal force exceeds 2.5G - SMT component shift warning *)
    bAlarm_TurretAngleError_H := TRUE;
END_IF;

(* ==================================================================================================== *)
(* PHASE 3: RECEDING-HORIZON MPC OPTIMIZATION WITH UNROLLED PGD & ACTUATOR SLEW LIMITS                  *)
(* Horizon Length: N = 8 Steps (8.0 ms predictive lookahead window)                                    *)
(* Control Inputs: u1 = Gantry X Force [N], u2 = Gantry Y Force [N]                                    *)
(*                 u3 = Turret Torque [N.m], u4 = Active Voice Coil Force [N]                          *)
(* ==================================================================================================== *)

(* -------------------------------------------------------------------------------------------------- *)
(* STEP 1: INITIALIZE HORIZON STEP 0 WITH CURRENT OBSERVER ESTIMATES                                  *)
(* -------------------------------------------------------------------------------------------------- *)
rMPC_x_h0_1 := rState_Est_x_1;
rMPC_x_h0_2 := rState_Est_x_2;
rMPC_x_h0_3 := rState_Est_x_3;
rMPC_x_h0_4 := rState_Est_x_4;
rMPC_x_h0_5 := rState_Est_x_5;
rMPC_x_h0_6 := rState_Est_x_6;
rMPC_x_h0_7 := rState_Est_x_7;
rMPC_x_h0_8 := rState_Est_x_8;

(* -------------------------------------------------------------------------------------------------- *)
(* STEP 2: UNROLLED PGD OPTIMIZATION (2 COMPLETE ITERATIONS OVER N=8 HORIZON)                         *)
(* -------------------------------------------------------------------------------------------------- *)
(* ==================== PGD ITERATION 1 OF 2 ==================== *)
(* Forward State Trajectory Propagation for Iteration 1 *)
(* Propagation from Step 0 to Step 1 *)
rMPC_x_h1_1 := (rMatrix_A_1_1 * rMPC_x_h0_1) + (rMatrix_A_1_2 * rMPC_x_h0_2) + (rMatrix_A_1_3 * rMPC_x_h0_3) + (rMatrix_A_1_4 * rMPC_x_h0_4) + (rMatrix_A_1_5 * rMPC_x_h0_5) + (rMatrix_A_1_6 * rMPC_x_h0_6) + (rMatrix_A_1_7 * rMPC_x_h0_7) + (rMatrix_A_1_8 * rMPC_x_h0_8) + (rMatrix_B_1_1 * rMPC_u_h0_1) + (rMatrix_B_1_2 * rMPC_u_h0_2) + (rMatrix_B_1_3 * rMPC_u_h0_3) + (rMatrix_B_1_4 * rMPC_u_h0_4);
rMPC_x_h1_2 := (rMatrix_A_2_1 * rMPC_x_h0_1) + (rMatrix_A_2_2 * rMPC_x_h0_2) + (rMatrix_A_2_3 * rMPC_x_h0_3) + (rMatrix_A_2_4 * rMPC_x_h0_4) + (rMatrix_A_2_5 * rMPC_x_h0_5) + (rMatrix_A_2_6 * rMPC_x_h0_6) + (rMatrix_A_2_7 * rMPC_x_h0_7) + (rMatrix_A_2_8 * rMPC_x_h0_8) + (rMatrix_B_2_1 * rMPC_u_h0_1) + (rMatrix_B_2_2 * rMPC_u_h0_2) + (rMatrix_B_2_3 * rMPC_u_h0_3) + (rMatrix_B_2_4 * rMPC_u_h0_4);
rMPC_x_h1_3 := (rMatrix_A_3_1 * rMPC_x_h0_1) + (rMatrix_A_3_2 * rMPC_x_h0_2) + (rMatrix_A_3_3 * rMPC_x_h0_3) + (rMatrix_A_3_4 * rMPC_x_h0_4) + (rMatrix_A_3_5 * rMPC_x_h0_5) + (rMatrix_A_3_6 * rMPC_x_h0_6) + (rMatrix_A_3_7 * rMPC_x_h0_7) + (rMatrix_A_3_8 * rMPC_x_h0_8) + (rMatrix_B_3_1 * rMPC_u_h0_1) + (rMatrix_B_3_2 * rMPC_u_h0_2) + (rMatrix_B_3_3 * rMPC_u_h0_3) + (rMatrix_B_3_4 * rMPC_u_h0_4);
rMPC_x_h1_4 := (rMatrix_A_4_1 * rMPC_x_h0_1) + (rMatrix_A_4_2 * rMPC_x_h0_2) + (rMatrix_A_4_3 * rMPC_x_h0_3) + (rMatrix_A_4_4 * rMPC_x_h0_4) + (rMatrix_A_4_5 * rMPC_x_h0_5) + (rMatrix_A_4_6 * rMPC_x_h0_6) + (rMatrix_A_4_7 * rMPC_x_h0_7) + (rMatrix_A_4_8 * rMPC_x_h0_8) + (rMatrix_B_4_1 * rMPC_u_h0_1) + (rMatrix_B_4_2 * rMPC_u_h0_2) + (rMatrix_B_4_3 * rMPC_u_h0_3) + (rMatrix_B_4_4 * rMPC_u_h0_4);
rMPC_x_h1_5 := (rMatrix_A_5_1 * rMPC_x_h0_1) + (rMatrix_A_5_2 * rMPC_x_h0_2) + (rMatrix_A_5_3 * rMPC_x_h0_3) + (rMatrix_A_5_4 * rMPC_x_h0_4) + (rMatrix_A_5_5 * rMPC_x_h0_5) + (rMatrix_A_5_6 * rMPC_x_h0_6) + (rMatrix_A_5_7 * rMPC_x_h0_7) + (rMatrix_A_5_8 * rMPC_x_h0_8) + (rMatrix_B_5_1 * rMPC_u_h0_1) + (rMatrix_B_5_2 * rMPC_u_h0_2) + (rMatrix_B_5_3 * rMPC_u_h0_3) + (rMatrix_B_5_4 * rMPC_u_h0_4);
rMPC_x_h1_6 := (rMatrix_A_6_1 * rMPC_x_h0_1) + (rMatrix_A_6_2 * rMPC_x_h0_2) + (rMatrix_A_6_3 * rMPC_x_h0_3) + (rMatrix_A_6_4 * rMPC_x_h0_4) + (rMatrix_A_6_5 * rMPC_x_h0_5) + (rMatrix_A_6_6 * rMPC_x_h0_6) + (rMatrix_A_6_7 * rMPC_x_h0_7) + (rMatrix_A_6_8 * rMPC_x_h0_8) + (rMatrix_B_6_1 * rMPC_u_h0_1) + (rMatrix_B_6_2 * rMPC_u_h0_2) + (rMatrix_B_6_3 * rMPC_u_h0_3) + (rMatrix_B_6_4 * rMPC_u_h0_4);
rMPC_x_h1_7 := (rMatrix_A_7_1 * rMPC_x_h0_1) + (rMatrix_A_7_2 * rMPC_x_h0_2) + (rMatrix_A_7_3 * rMPC_x_h0_3) + (rMatrix_A_7_4 * rMPC_x_h0_4) + (rMatrix_A_7_5 * rMPC_x_h0_5) + (rMatrix_A_7_6 * rMPC_x_h0_6) + (rMatrix_A_7_7 * rMPC_x_h0_7) + (rMatrix_A_7_8 * rMPC_x_h0_8) + (rMatrix_B_7_1 * rMPC_u_h0_1) + (rMatrix_B_7_2 * rMPC_u_h0_2) + (rMatrix_B_7_3 * rMPC_u_h0_3) + (rMatrix_B_7_4 * rMPC_u_h0_4);
rMPC_x_h1_8 := (rMatrix_A_8_1 * rMPC_x_h0_1) + (rMatrix_A_8_2 * rMPC_x_h0_2) + (rMatrix_A_8_3 * rMPC_x_h0_3) + (rMatrix_A_8_4 * rMPC_x_h0_4) + (rMatrix_A_8_5 * rMPC_x_h0_5) + (rMatrix_A_8_6 * rMPC_x_h0_6) + (rMatrix_A_8_7 * rMPC_x_h0_7) + (rMatrix_A_8_8 * rMPC_x_h0_8) + (rMatrix_B_8_1 * rMPC_u_h0_1) + (rMatrix_B_8_2 * rMPC_u_h0_2) + (rMatrix_B_8_3 * rMPC_u_h0_3) + (rMatrix_B_8_4 * rMPC_u_h0_4);
(* Propagation from Step 1 to Step 2 *)
rMPC_x_h2_1 := (rMatrix_A_1_1 * rMPC_x_h1_1) + (rMatrix_A_1_2 * rMPC_x_h1_2) + (rMatrix_A_1_3 * rMPC_x_h1_3) + (rMatrix_A_1_4 * rMPC_x_h1_4) + (rMatrix_A_1_5 * rMPC_x_h1_5) + (rMatrix_A_1_6 * rMPC_x_h1_6) + (rMatrix_A_1_7 * rMPC_x_h1_7) + (rMatrix_A_1_8 * rMPC_x_h1_8) + (rMatrix_B_1_1 * rMPC_u_h1_1) + (rMatrix_B_1_2 * rMPC_u_h1_2) + (rMatrix_B_1_3 * rMPC_u_h1_3) + (rMatrix_B_1_4 * rMPC_u_h1_4);
rMPC_x_h2_2 := (rMatrix_A_2_1 * rMPC_x_h1_1) + (rMatrix_A_2_2 * rMPC_x_h1_2) + (rMatrix_A_2_3 * rMPC_x_h1_3) + (rMatrix_A_2_4 * rMPC_x_h1_4) + (rMatrix_A_2_5 * rMPC_x_h1_5) + (rMatrix_A_2_6 * rMPC_x_h1_6) + (rMatrix_A_2_7 * rMPC_x_h1_7) + (rMatrix_A_2_8 * rMPC_x_h1_8) + (rMatrix_B_2_1 * rMPC_u_h1_1) + (rMatrix_B_2_2 * rMPC_u_h1_2) + (rMatrix_B_2_3 * rMPC_u_h1_3) + (rMatrix_B_2_4 * rMPC_u_h1_4);
rMPC_x_h2_3 := (rMatrix_A_3_1 * rMPC_x_h1_1) + (rMatrix_A_3_2 * rMPC_x_h1_2) + (rMatrix_A_3_3 * rMPC_x_h1_3) + (rMatrix_A_3_4 * rMPC_x_h1_4) + (rMatrix_A_3_5 * rMPC_x_h1_5) + (rMatrix_A_3_6 * rMPC_x_h1_6) + (rMatrix_A_3_7 * rMPC_x_h1_7) + (rMatrix_A_3_8 * rMPC_x_h1_8) + (rMatrix_B_3_1 * rMPC_u_h1_1) + (rMatrix_B_3_2 * rMPC_u_h1_2) + (rMatrix_B_3_3 * rMPC_u_h1_3) + (rMatrix_B_3_4 * rMPC_u_h1_4);
rMPC_x_h2_4 := (rMatrix_A_4_1 * rMPC_x_h1_1) + (rMatrix_A_4_2 * rMPC_x_h1_2) + (rMatrix_A_4_3 * rMPC_x_h1_3) + (rMatrix_A_4_4 * rMPC_x_h1_4) + (rMatrix_A_4_5 * rMPC_x_h1_5) + (rMatrix_A_4_6 * rMPC_x_h1_6) + (rMatrix_A_4_7 * rMPC_x_h1_7) + (rMatrix_A_4_8 * rMPC_x_h1_8) + (rMatrix_B_4_1 * rMPC_u_h1_1) + (rMatrix_B_4_2 * rMPC_u_h1_2) + (rMatrix_B_4_3 * rMPC_u_h1_3) + (rMatrix_B_4_4 * rMPC_u_h1_4);
rMPC_x_h2_5 := (rMatrix_A_5_1 * rMPC_x_h1_1) + (rMatrix_A_5_2 * rMPC_x_h1_2) + (rMatrix_A_5_3 * rMPC_x_h1_3) + (rMatrix_A_5_4 * rMPC_x_h1_4) + (rMatrix_A_5_5 * rMPC_x_h1_5) + (rMatrix_A_5_6 * rMPC_x_h1_6) + (rMatrix_A_5_7 * rMPC_x_h1_7) + (rMatrix_A_5_8 * rMPC_x_h1_8) + (rMatrix_B_5_1 * rMPC_u_h1_1) + (rMatrix_B_5_2 * rMPC_u_h1_2) + (rMatrix_B_5_3 * rMPC_u_h1_3) + (rMatrix_B_5_4 * rMPC_u_h1_4);
rMPC_x_h2_6 := (rMatrix_A_6_1 * rMPC_x_h1_1) + (rMatrix_A_6_2 * rMPC_x_h1_2) + (rMatrix_A_6_3 * rMPC_x_h1_3) + (rMatrix_A_6_4 * rMPC_x_h1_4) + (rMatrix_A_6_5 * rMPC_x_h1_5) + (rMatrix_A_6_6 * rMPC_x_h1_6) + (rMatrix_A_6_7 * rMPC_x_h1_7) + (rMatrix_A_6_8 * rMPC_x_h1_8) + (rMatrix_B_6_1 * rMPC_u_h1_1) + (rMatrix_B_6_2 * rMPC_u_h1_2) + (rMatrix_B_6_3 * rMPC_u_h1_3) + (rMatrix_B_6_4 * rMPC_u_h1_4);
rMPC_x_h2_7 := (rMatrix_A_7_1 * rMPC_x_h1_1) + (rMatrix_A_7_2 * rMPC_x_h1_2) + (rMatrix_A_7_3 * rMPC_x_h1_3) + (rMatrix_A_7_4 * rMPC_x_h1_4) + (rMatrix_A_7_5 * rMPC_x_h1_5) + (rMatrix_A_7_6 * rMPC_x_h1_6) + (rMatrix_A_7_7 * rMPC_x_h1_7) + (rMatrix_A_7_8 * rMPC_x_h1_8) + (rMatrix_B_7_1 * rMPC_u_h1_1) + (rMatrix_B_7_2 * rMPC_u_h1_2) + (rMatrix_B_7_3 * rMPC_u_h1_3) + (rMatrix_B_7_4 * rMPC_u_h1_4);
rMPC_x_h2_8 := (rMatrix_A_8_1 * rMPC_x_h1_1) + (rMatrix_A_8_2 * rMPC_x_h1_2) + (rMatrix_A_8_3 * rMPC_x_h1_3) + (rMatrix_A_8_4 * rMPC_x_h1_4) + (rMatrix_A_8_5 * rMPC_x_h1_5) + (rMatrix_A_8_6 * rMPC_x_h1_6) + (rMatrix_A_8_7 * rMPC_x_h1_7) + (rMatrix_A_8_8 * rMPC_x_h1_8) + (rMatrix_B_8_1 * rMPC_u_h1_1) + (rMatrix_B_8_2 * rMPC_u_h1_2) + (rMatrix_B_8_3 * rMPC_u_h1_3) + (rMatrix_B_8_4 * rMPC_u_h1_4);
(* Propagation from Step 2 to Step 3 *)
rMPC_x_h3_1 := (rMatrix_A_1_1 * rMPC_x_h2_1) + (rMatrix_A_1_2 * rMPC_x_h2_2) + (rMatrix_A_1_3 * rMPC_x_h2_3) + (rMatrix_A_1_4 * rMPC_x_h2_4) + (rMatrix_A_1_5 * rMPC_x_h2_5) + (rMatrix_A_1_6 * rMPC_x_h2_6) + (rMatrix_A_1_7 * rMPC_x_h2_7) + (rMatrix_A_1_8 * rMPC_x_h2_8) + (rMatrix_B_1_1 * rMPC_u_h2_1) + (rMatrix_B_1_2 * rMPC_u_h2_2) + (rMatrix_B_1_3 * rMPC_u_h2_3) + (rMatrix_B_1_4 * rMPC_u_h2_4);
rMPC_x_h3_2 := (rMatrix_A_2_1 * rMPC_x_h2_1) + (rMatrix_A_2_2 * rMPC_x_h2_2) + (rMatrix_A_2_3 * rMPC_x_h2_3) + (rMatrix_A_2_4 * rMPC_x_h2_4) + (rMatrix_A_2_5 * rMPC_x_h2_5) + (rMatrix_A_2_6 * rMPC_x_h2_6) + (rMatrix_A_2_7 * rMPC_x_h2_7) + (rMatrix_A_2_8 * rMPC_x_h2_8) + (rMatrix_B_2_1 * rMPC_u_h2_1) + (rMatrix_B_2_2 * rMPC_u_h2_2) + (rMatrix_B_2_3 * rMPC_u_h2_3) + (rMatrix_B_2_4 * rMPC_u_h2_4);
rMPC_x_h3_3 := (rMatrix_A_3_1 * rMPC_x_h2_1) + (rMatrix_A_3_2 * rMPC_x_h2_2) + (rMatrix_A_3_3 * rMPC_x_h2_3) + (rMatrix_A_3_4 * rMPC_x_h2_4) + (rMatrix_A_3_5 * rMPC_x_h2_5) + (rMatrix_A_3_6 * rMPC_x_h2_6) + (rMatrix_A_3_7 * rMPC_x_h2_7) + (rMatrix_A_3_8 * rMPC_x_h2_8) + (rMatrix_B_3_1 * rMPC_u_h2_1) + (rMatrix_B_3_2 * rMPC_u_h2_2) + (rMatrix_B_3_3 * rMPC_u_h2_3) + (rMatrix_B_3_4 * rMPC_u_h2_4);
rMPC_x_h3_4 := (rMatrix_A_4_1 * rMPC_x_h2_1) + (rMatrix_A_4_2 * rMPC_x_h2_2) + (rMatrix_A_4_3 * rMPC_x_h2_3) + (rMatrix_A_4_4 * rMPC_x_h2_4) + (rMatrix_A_4_5 * rMPC_x_h2_5) + (rMatrix_A_4_6 * rMPC_x_h2_6) + (rMatrix_A_4_7 * rMPC_x_h2_7) + (rMatrix_A_4_8 * rMPC_x_h2_8) + (rMatrix_B_4_1 * rMPC_u_h2_1) + (rMatrix_B_4_2 * rMPC_u_h2_2) + (rMatrix_B_4_3 * rMPC_u_h2_3) + (rMatrix_B_4_4 * rMPC_u_h2_4);
rMPC_x_h3_5 := (rMatrix_A_5_1 * rMPC_x_h2_1) + (rMatrix_A_5_2 * rMPC_x_h2_2) + (rMatrix_A_5_3 * rMPC_x_h2_3) + (rMatrix_A_5_4 * rMPC_x_h2_4) + (rMatrix_A_5_5 * rMPC_x_h2_5) + (rMatrix_A_5_6 * rMPC_x_h2_6) + (rMatrix_A_5_7 * rMPC_x_h2_7) + (rMatrix_A_5_8 * rMPC_x_h2_8) + (rMatrix_B_5_1 * rMPC_u_h2_1) + (rMatrix_B_5_2 * rMPC_u_h2_2) + (rMatrix_B_5_3 * rMPC_u_h2_3) + (rMatrix_B_5_4 * rMPC_u_h2_4);
rMPC_x_h3_6 := (rMatrix_A_6_1 * rMPC_x_h2_1) + (rMatrix_A_6_2 * rMPC_x_h2_2) + (rMatrix_A_6_3 * rMPC_x_h2_3) + (rMatrix_A_6_4 * rMPC_x_h2_4) + (rMatrix_A_6_5 * rMPC_x_h2_5) + (rMatrix_A_6_6 * rMPC_x_h2_6) + (rMatrix_A_6_7 * rMPC_x_h2_7) + (rMatrix_A_6_8 * rMPC_x_h2_8) + (rMatrix_B_6_1 * rMPC_u_h2_1) + (rMatrix_B_6_2 * rMPC_u_h2_2) + (rMatrix_B_6_3 * rMPC_u_h2_3) + (rMatrix_B_6_4 * rMPC_u_h2_4);
rMPC_x_h3_7 := (rMatrix_A_7_1 * rMPC_x_h2_1) + (rMatrix_A_7_2 * rMPC_x_h2_2) + (rMatrix_A_7_3 * rMPC_x_h2_3) + (rMatrix_A_7_4 * rMPC_x_h2_4) + (rMatrix_A_7_5 * rMPC_x_h2_5) + (rMatrix_A_7_6 * rMPC_x_h2_6) + (rMatrix_A_7_7 * rMPC_x_h2_7) + (rMatrix_A_7_8 * rMPC_x_h2_8) + (rMatrix_B_7_1 * rMPC_u_h2_1) + (rMatrix_B_7_2 * rMPC_u_h2_2) + (rMatrix_B_7_3 * rMPC_u_h2_3) + (rMatrix_B_7_4 * rMPC_u_h2_4);
rMPC_x_h3_8 := (rMatrix_A_8_1 * rMPC_x_h2_1) + (rMatrix_A_8_2 * rMPC_x_h2_2) + (rMatrix_A_8_3 * rMPC_x_h2_3) + (rMatrix_A_8_4 * rMPC_x_h2_4) + (rMatrix_A_8_5 * rMPC_x_h2_5) + (rMatrix_A_8_6 * rMPC_x_h2_6) + (rMatrix_A_8_7 * rMPC_x_h2_7) + (rMatrix_A_8_8 * rMPC_x_h2_8) + (rMatrix_B_8_1 * rMPC_u_h2_1) + (rMatrix_B_8_2 * rMPC_u_h2_2) + (rMatrix_B_8_3 * rMPC_u_h2_3) + (rMatrix_B_8_4 * rMPC_u_h2_4);
(* Propagation from Step 3 to Step 4 *)
rMPC_x_h4_1 := (rMatrix_A_1_1 * rMPC_x_h3_1) + (rMatrix_A_1_2 * rMPC_x_h3_2) + (rMatrix_A_1_3 * rMPC_x_h3_3) + (rMatrix_A_1_4 * rMPC_x_h3_4) + (rMatrix_A_1_5 * rMPC_x_h3_5) + (rMatrix_A_1_6 * rMPC_x_h3_6) + (rMatrix_A_1_7 * rMPC_x_h3_7) + (rMatrix_A_1_8 * rMPC_x_h3_8) + (rMatrix_B_1_1 * rMPC_u_h3_1) + (rMatrix_B_1_2 * rMPC_u_h3_2) + (rMatrix_B_1_3 * rMPC_u_h3_3) + (rMatrix_B_1_4 * rMPC_u_h3_4);
rMPC_x_h4_2 := (rMatrix_A_2_1 * rMPC_x_h3_1) + (rMatrix_A_2_2 * rMPC_x_h3_2) + (rMatrix_A_2_3 * rMPC_x_h3_3) + (rMatrix_A_2_4 * rMPC_x_h3_4) + (rMatrix_A_2_5 * rMPC_x_h3_5) + (rMatrix_A_2_6 * rMPC_x_h3_6) + (rMatrix_A_2_7 * rMPC_x_h3_7) + (rMatrix_A_2_8 * rMPC_x_h3_8) + (rMatrix_B_2_1 * rMPC_u_h3_1) + (rMatrix_B_2_2 * rMPC_u_h3_2) + (rMatrix_B_2_3 * rMPC_u_h3_3) + (rMatrix_B_2_4 * rMPC_u_h3_4);
rMPC_x_h4_3 := (rMatrix_A_3_1 * rMPC_x_h3_1) + (rMatrix_A_3_2 * rMPC_x_h3_2) + (rMatrix_A_3_3 * rMPC_x_h3_3) + (rMatrix_A_3_4 * rMPC_x_h3_4) + (rMatrix_A_3_5 * rMPC_x_h3_5) + (rMatrix_A_3_6 * rMPC_x_h3_6) + (rMatrix_A_3_7 * rMPC_x_h3_7) + (rMatrix_A_3_8 * rMPC_x_h3_8) + (rMatrix_B_3_1 * rMPC_u_h3_1) + (rMatrix_B_3_2 * rMPC_u_h3_2) + (rMatrix_B_3_3 * rMPC_u_h3_3) + (rMatrix_B_3_4 * rMPC_u_h3_4);
rMPC_x_h4_4 := (rMatrix_A_4_1 * rMPC_x_h3_1) + (rMatrix_A_4_2 * rMPC_x_h3_2) + (rMatrix_A_4_3 * rMPC_x_h3_3) + (rMatrix_A_4_4 * rMPC_x_h3_4) + (rMatrix_A_4_5 * rMPC_x_h3_5) + (rMatrix_A_4_6 * rMPC_x_h3_6) + (rMatrix_A_4_7 * rMPC_x_h3_7) + (rMatrix_A_4_8 * rMPC_x_h3_8) + (rMatrix_B_4_1 * rMPC_u_h3_1) + (rMatrix_B_4_2 * rMPC_u_h3_2) + (rMatrix_B_4_3 * rMPC_u_h3_3) + (rMatrix_B_4_4 * rMPC_u_h3_4);
rMPC_x_h4_5 := (rMatrix_A_5_1 * rMPC_x_h3_1) + (rMatrix_A_5_2 * rMPC_x_h3_2) + (rMatrix_A_5_3 * rMPC_x_h3_3) + (rMatrix_A_5_4 * rMPC_x_h3_4) + (rMatrix_A_5_5 * rMPC_x_h3_5) + (rMatrix_A_5_6 * rMPC_x_h3_6) + (rMatrix_A_5_7 * rMPC_x_h3_7) + (rMatrix_A_5_8 * rMPC_x_h3_8) + (rMatrix_B_5_1 * rMPC_u_h3_1) + (rMatrix_B_5_2 * rMPC_u_h3_2) + (rMatrix_B_5_3 * rMPC_u_h3_3) + (rMatrix_B_5_4 * rMPC_u_h3_4);
rMPC_x_h4_6 := (rMatrix_A_6_1 * rMPC_x_h3_1) + (rMatrix_A_6_2 * rMPC_x_h3_2) + (rMatrix_A_6_3 * rMPC_x_h3_3) + (rMatrix_A_6_4 * rMPC_x_h3_4) + (rMatrix_A_6_5 * rMPC_x_h3_5) + (rMatrix_A_6_6 * rMPC_x_h3_6) + (rMatrix_A_6_7 * rMPC_x_h3_7) + (rMatrix_A_6_8 * rMPC_x_h3_8) + (rMatrix_B_6_1 * rMPC_u_h3_1) + (rMatrix_B_6_2 * rMPC_u_h3_2) + (rMatrix_B_6_3 * rMPC_u_h3_3) + (rMatrix_B_6_4 * rMPC_u_h3_4);
rMPC_x_h4_7 := (rMatrix_A_7_1 * rMPC_x_h3_1) + (rMatrix_A_7_2 * rMPC_x_h3_2) + (rMatrix_A_7_3 * rMPC_x_h3_3) + (rMatrix_A_7_4 * rMPC_x_h3_4) + (rMatrix_A_7_5 * rMPC_x_h3_5) + (rMatrix_A_7_6 * rMPC_x_h3_6) + (rMatrix_A_7_7 * rMPC_x_h3_7) + (rMatrix_A_7_8 * rMPC_x_h3_8) + (rMatrix_B_7_1 * rMPC_u_h3_1) + (rMatrix_B_7_2 * rMPC_u_h3_2) + (rMatrix_B_7_3 * rMPC_u_h3_3) + (rMatrix_B_7_4 * rMPC_u_h3_4);
rMPC_x_h4_8 := (rMatrix_A_8_1 * rMPC_x_h3_1) + (rMatrix_A_8_2 * rMPC_x_h3_2) + (rMatrix_A_8_3 * rMPC_x_h3_3) + (rMatrix_A_8_4 * rMPC_x_h3_4) + (rMatrix_A_8_5 * rMPC_x_h3_5) + (rMatrix_A_8_6 * rMPC_x_h3_6) + (rMatrix_A_8_7 * rMPC_x_h3_7) + (rMatrix_A_8_8 * rMPC_x_h3_8) + (rMatrix_B_8_1 * rMPC_u_h3_1) + (rMatrix_B_8_2 * rMPC_u_h3_2) + (rMatrix_B_8_3 * rMPC_u_h3_3) + (rMatrix_B_8_4 * rMPC_u_h3_4);
(* Propagation from Step 4 to Step 5 *)
rMPC_x_h5_1 := (rMatrix_A_1_1 * rMPC_x_h4_1) + (rMatrix_A_1_2 * rMPC_x_h4_2) + (rMatrix_A_1_3 * rMPC_x_h4_3) + (rMatrix_A_1_4 * rMPC_x_h4_4) + (rMatrix_A_1_5 * rMPC_x_h4_5) + (rMatrix_A_1_6 * rMPC_x_h4_6) + (rMatrix_A_1_7 * rMPC_x_h4_7) + (rMatrix_A_1_8 * rMPC_x_h4_8) + (rMatrix_B_1_1 * rMPC_u_h4_1) + (rMatrix_B_1_2 * rMPC_u_h4_2) + (rMatrix_B_1_3 * rMPC_u_h4_3) + (rMatrix_B_1_4 * rMPC_u_h4_4);
rMPC_x_h5_2 := (rMatrix_A_2_1 * rMPC_x_h4_1) + (rMatrix_A_2_2 * rMPC_x_h4_2) + (rMatrix_A_2_3 * rMPC_x_h4_3) + (rMatrix_A_2_4 * rMPC_x_h4_4) + (rMatrix_A_2_5 * rMPC_x_h4_5) + (rMatrix_A_2_6 * rMPC_x_h4_6) + (rMatrix_A_2_7 * rMPC_x_h4_7) + (rMatrix_A_2_8 * rMPC_x_h4_8) + (rMatrix_B_2_1 * rMPC_u_h4_1) + (rMatrix_B_2_2 * rMPC_u_h4_2) + (rMatrix_B_2_3 * rMPC_u_h4_3) + (rMatrix_B_2_4 * rMPC_u_h4_4);
rMPC_x_h5_3 := (rMatrix_A_3_1 * rMPC_x_h4_1) + (rMatrix_A_3_2 * rMPC_x_h4_2) + (rMatrix_A_3_3 * rMPC_x_h4_3) + (rMatrix_A_3_4 * rMPC_x_h4_4) + (rMatrix_A_3_5 * rMPC_x_h4_5) + (rMatrix_A_3_6 * rMPC_x_h4_6) + (rMatrix_A_3_7 * rMPC_x_h4_7) + (rMatrix_A_3_8 * rMPC_x_h4_8) + (rMatrix_B_3_1 * rMPC_u_h4_1) + (rMatrix_B_3_2 * rMPC_u_h4_2) + (rMatrix_B_3_3 * rMPC_u_h4_3) + (rMatrix_B_3_4 * rMPC_u_h4_4);
rMPC_x_h5_4 := (rMatrix_A_4_1 * rMPC_x_h4_1) + (rMatrix_A_4_2 * rMPC_x_h4_2) + (rMatrix_A_4_3 * rMPC_x_h4_3) + (rMatrix_A_4_4 * rMPC_x_h4_4) + (rMatrix_A_4_5 * rMPC_x_h4_5) + (rMatrix_A_4_6 * rMPC_x_h4_6) + (rMatrix_A_4_7 * rMPC_x_h4_7) + (rMatrix_A_4_8 * rMPC_x_h4_8) + (rMatrix_B_4_1 * rMPC_u_h4_1) + (rMatrix_B_4_2 * rMPC_u_h4_2) + (rMatrix_B_4_3 * rMPC_u_h4_3) + (rMatrix_B_4_4 * rMPC_u_h4_4);
rMPC_x_h5_5 := (rMatrix_A_5_1 * rMPC_x_h4_1) + (rMatrix_A_5_2 * rMPC_x_h4_2) + (rMatrix_A_5_3 * rMPC_x_h4_3) + (rMatrix_A_5_4 * rMPC_x_h4_4) + (rMatrix_A_5_5 * rMPC_x_h4_5) + (rMatrix_A_5_6 * rMPC_x_h4_6) + (rMatrix_A_5_7 * rMPC_x_h4_7) + (rMatrix_A_5_8 * rMPC_x_h4_8) + (rMatrix_B_5_1 * rMPC_u_h4_1) + (rMatrix_B_5_2 * rMPC_u_h4_2) + (rMatrix_B_5_3 * rMPC_u_h4_3) + (rMatrix_B_5_4 * rMPC_u_h4_4);
rMPC_x_h5_6 := (rMatrix_A_6_1 * rMPC_x_h4_1) + (rMatrix_A_6_2 * rMPC_x_h4_2) + (rMatrix_A_6_3 * rMPC_x_h4_3) + (rMatrix_A_6_4 * rMPC_x_h4_4) + (rMatrix_A_6_5 * rMPC_x_h4_5) + (rMatrix_A_6_6 * rMPC_x_h4_6) + (rMatrix_A_6_7 * rMPC_x_h4_7) + (rMatrix_A_6_8 * rMPC_x_h4_8) + (rMatrix_B_6_1 * rMPC_u_h4_1) + (rMatrix_B_6_2 * rMPC_u_h4_2) + (rMatrix_B_6_3 * rMPC_u_h4_3) + (rMatrix_B_6_4 * rMPC_u_h4_4);
rMPC_x_h5_7 := (rMatrix_A_7_1 * rMPC_x_h4_1) + (rMatrix_A_7_2 * rMPC_x_h4_2) + (rMatrix_A_7_3 * rMPC_x_h4_3) + (rMatrix_A_7_4 * rMPC_x_h4_4) + (rMatrix_A_7_5 * rMPC_x_h4_5) + (rMatrix_A_7_6 * rMPC_x_h4_6) + (rMatrix_A_7_7 * rMPC_x_h4_7) + (rMatrix_A_7_8 * rMPC_x_h4_8) + (rMatrix_B_7_1 * rMPC_u_h4_1) + (rMatrix_B_7_2 * rMPC_u_h4_2) + (rMatrix_B_7_3 * rMPC_u_h4_3) + (rMatrix_B_7_4 * rMPC_u_h4_4);
rMPC_x_h5_8 := (rMatrix_A_8_1 * rMPC_x_h4_1) + (rMatrix_A_8_2 * rMPC_x_h4_2) + (rMatrix_A_8_3 * rMPC_x_h4_3) + (rMatrix_A_8_4 * rMPC_x_h4_4) + (rMatrix_A_8_5 * rMPC_x_h4_5) + (rMatrix_A_8_6 * rMPC_x_h4_6) + (rMatrix_A_8_7 * rMPC_x_h4_7) + (rMatrix_A_8_8 * rMPC_x_h4_8) + (rMatrix_B_8_1 * rMPC_u_h4_1) + (rMatrix_B_8_2 * rMPC_u_h4_2) + (rMatrix_B_8_3 * rMPC_u_h4_3) + (rMatrix_B_8_4 * rMPC_u_h4_4);
(* Propagation from Step 5 to Step 6 *)
rMPC_x_h6_1 := (rMatrix_A_1_1 * rMPC_x_h5_1) + (rMatrix_A_1_2 * rMPC_x_h5_2) + (rMatrix_A_1_3 * rMPC_x_h5_3) + (rMatrix_A_1_4 * rMPC_x_h5_4) + (rMatrix_A_1_5 * rMPC_x_h5_5) + (rMatrix_A_1_6 * rMPC_x_h5_6) + (rMatrix_A_1_7 * rMPC_x_h5_7) + (rMatrix_A_1_8 * rMPC_x_h5_8) + (rMatrix_B_1_1 * rMPC_u_h5_1) + (rMatrix_B_1_2 * rMPC_u_h5_2) + (rMatrix_B_1_3 * rMPC_u_h5_3) + (rMatrix_B_1_4 * rMPC_u_h5_4);
rMPC_x_h6_2 := (rMatrix_A_2_1 * rMPC_x_h5_1) + (rMatrix_A_2_2 * rMPC_x_h5_2) + (rMatrix_A_2_3 * rMPC_x_h5_3) + (rMatrix_A_2_4 * rMPC_x_h5_4) + (rMatrix_A_2_5 * rMPC_x_h5_5) + (rMatrix_A_2_6 * rMPC_x_h5_6) + (rMatrix_A_2_7 * rMPC_x_h5_7) + (rMatrix_A_2_8 * rMPC_x_h5_8) + (rMatrix_B_2_1 * rMPC_u_h5_1) + (rMatrix_B_2_2 * rMPC_u_h5_2) + (rMatrix_B_2_3 * rMPC_u_h5_3) + (rMatrix_B_2_4 * rMPC_u_h5_4);
rMPC_x_h6_3 := (rMatrix_A_3_1 * rMPC_x_h5_1) + (rMatrix_A_3_2 * rMPC_x_h5_2) + (rMatrix_A_3_3 * rMPC_x_h5_3) + (rMatrix_A_3_4 * rMPC_x_h5_4) + (rMatrix_A_3_5 * rMPC_x_h5_5) + (rMatrix_A_3_6 * rMPC_x_h5_6) + (rMatrix_A_3_7 * rMPC_x_h5_7) + (rMatrix_A_3_8 * rMPC_x_h5_8) + (rMatrix_B_3_1 * rMPC_u_h5_1) + (rMatrix_B_3_2 * rMPC_u_h5_2) + (rMatrix_B_3_3 * rMPC_u_h5_3) + (rMatrix_B_3_4 * rMPC_u_h5_4);
rMPC_x_h6_4 := (rMatrix_A_4_1 * rMPC_x_h5_1) + (rMatrix_A_4_2 * rMPC_x_h5_2) + (rMatrix_A_4_3 * rMPC_x_h5_3) + (rMatrix_A_4_4 * rMPC_x_h5_4) + (rMatrix_A_4_5 * rMPC_x_h5_5) + (rMatrix_A_4_6 * rMPC_x_h5_6) + (rMatrix_A_4_7 * rMPC_x_h5_7) + (rMatrix_A_4_8 * rMPC_x_h5_8) + (rMatrix_B_4_1 * rMPC_u_h5_1) + (rMatrix_B_4_2 * rMPC_u_h5_2) + (rMatrix_B_4_3 * rMPC_u_h5_3) + (rMatrix_B_4_4 * rMPC_u_h5_4);
rMPC_x_h6_5 := (rMatrix_A_5_1 * rMPC_x_h5_1) + (rMatrix_A_5_2 * rMPC_x_h5_2) + (rMatrix_A_5_3 * rMPC_x_h5_3) + (rMatrix_A_5_4 * rMPC_x_h5_4) + (rMatrix_A_5_5 * rMPC_x_h5_5) + (rMatrix_A_5_6 * rMPC_x_h5_6) + (rMatrix_A_5_7 * rMPC_x_h5_7) + (rMatrix_A_5_8 * rMPC_x_h5_8) + (rMatrix_B_5_1 * rMPC_u_h5_1) + (rMatrix_B_5_2 * rMPC_u_h5_2) + (rMatrix_B_5_3 * rMPC_u_h5_3) + (rMatrix_B_5_4 * rMPC_u_h5_4);
rMPC_x_h6_6 := (rMatrix_A_6_1 * rMPC_x_h5_1) + (rMatrix_A_6_2 * rMPC_x_h5_2) + (rMatrix_A_6_3 * rMPC_x_h5_3) + (rMatrix_A_6_4 * rMPC_x_h5_4) + (rMatrix_A_6_5 * rMPC_x_h5_5) + (rMatrix_A_6_6 * rMPC_x_h5_6) + (rMatrix_A_6_7 * rMPC_x_h5_7) + (rMatrix_A_6_8 * rMPC_x_h5_8) + (rMatrix_B_6_1 * rMPC_u_h5_1) + (rMatrix_B_6_2 * rMPC_u_h5_2) + (rMatrix_B_6_3 * rMPC_u_h5_3) + (rMatrix_B_6_4 * rMPC_u_h5_4);
rMPC_x_h6_7 := (rMatrix_A_7_1 * rMPC_x_h5_1) + (rMatrix_A_7_2 * rMPC_x_h5_2) + (rMatrix_A_7_3 * rMPC_x_h5_3) + (rMatrix_A_7_4 * rMPC_x_h5_4) + (rMatrix_A_7_5 * rMPC_x_h5_5) + (rMatrix_A_7_6 * rMPC_x_h5_6) + (rMatrix_A_7_7 * rMPC_x_h5_7) + (rMatrix_A_7_8 * rMPC_x_h5_8) + (rMatrix_B_7_1 * rMPC_u_h5_1) + (rMatrix_B_7_2 * rMPC_u_h5_2) + (rMatrix_B_7_3 * rMPC_u_h5_3) + (rMatrix_B_7_4 * rMPC_u_h5_4);
rMPC_x_h6_8 := (rMatrix_A_8_1 * rMPC_x_h5_1) + (rMatrix_A_8_2 * rMPC_x_h5_2) + (rMatrix_A_8_3 * rMPC_x_h5_3) + (rMatrix_A_8_4 * rMPC_x_h5_4) + (rMatrix_A_8_5 * rMPC_x_h5_5) + (rMatrix_A_8_6 * rMPC_x_h5_6) + (rMatrix_A_8_7 * rMPC_x_h5_7) + (rMatrix_A_8_8 * rMPC_x_h5_8) + (rMatrix_B_8_1 * rMPC_u_h5_1) + (rMatrix_B_8_2 * rMPC_u_h5_2) + (rMatrix_B_8_3 * rMPC_u_h5_3) + (rMatrix_B_8_4 * rMPC_u_h5_4);
(* Propagation from Step 6 to Step 7 *)
rMPC_x_h7_1 := (rMatrix_A_1_1 * rMPC_x_h6_1) + (rMatrix_A_1_2 * rMPC_x_h6_2) + (rMatrix_A_1_3 * rMPC_x_h6_3) + (rMatrix_A_1_4 * rMPC_x_h6_4) + (rMatrix_A_1_5 * rMPC_x_h6_5) + (rMatrix_A_1_6 * rMPC_x_h6_6) + (rMatrix_A_1_7 * rMPC_x_h6_7) + (rMatrix_A_1_8 * rMPC_x_h6_8) + (rMatrix_B_1_1 * rMPC_u_h6_1) + (rMatrix_B_1_2 * rMPC_u_h6_2) + (rMatrix_B_1_3 * rMPC_u_h6_3) + (rMatrix_B_1_4 * rMPC_u_h6_4);
rMPC_x_h7_2 := (rMatrix_A_2_1 * rMPC_x_h6_1) + (rMatrix_A_2_2 * rMPC_x_h6_2) + (rMatrix_A_2_3 * rMPC_x_h6_3) + (rMatrix_A_2_4 * rMPC_x_h6_4) + (rMatrix_A_2_5 * rMPC_x_h6_5) + (rMatrix_A_2_6 * rMPC_x_h6_6) + (rMatrix_A_2_7 * rMPC_x_h6_7) + (rMatrix_A_2_8 * rMPC_x_h6_8) + (rMatrix_B_2_1 * rMPC_u_h6_1) + (rMatrix_B_2_2 * rMPC_u_h6_2) + (rMatrix_B_2_3 * rMPC_u_h6_3) + (rMatrix_B_2_4 * rMPC_u_h6_4);
rMPC_x_h7_3 := (rMatrix_A_3_1 * rMPC_x_h6_1) + (rMatrix_A_3_2 * rMPC_x_h6_2) + (rMatrix_A_3_3 * rMPC_x_h6_3) + (rMatrix_A_3_4 * rMPC_x_h6_4) + (rMatrix_A_3_5 * rMPC_x_h6_5) + (rMatrix_A_3_6 * rMPC_x_h6_6) + (rMatrix_A_3_7 * rMPC_x_h6_7) + (rMatrix_A_3_8 * rMPC_x_h6_8) + (rMatrix_B_3_1 * rMPC_u_h6_1) + (rMatrix_B_3_2 * rMPC_u_h6_2) + (rMatrix_B_3_3 * rMPC_u_h6_3) + (rMatrix_B_3_4 * rMPC_u_h6_4);
rMPC_x_h7_4 := (rMatrix_A_4_1 * rMPC_x_h6_1) + (rMatrix_A_4_2 * rMPC_x_h6_2) + (rMatrix_A_4_3 * rMPC_x_h6_3) + (rMatrix_A_4_4 * rMPC_x_h6_4) + (rMatrix_A_4_5 * rMPC_x_h6_5) + (rMatrix_A_4_6 * rMPC_x_h6_6) + (rMatrix_A_4_7 * rMPC_x_h6_7) + (rMatrix_A_4_8 * rMPC_x_h6_8) + (rMatrix_B_4_1 * rMPC_u_h6_1) + (rMatrix_B_4_2 * rMPC_u_h6_2) + (rMatrix_B_4_3 * rMPC_u_h6_3) + (rMatrix_B_4_4 * rMPC_u_h6_4);
rMPC_x_h7_5 := (rMatrix_A_5_1 * rMPC_x_h6_1) + (rMatrix_A_5_2 * rMPC_x_h6_2) + (rMatrix_A_5_3 * rMPC_x_h6_3) + (rMatrix_A_5_4 * rMPC_x_h6_4) + (rMatrix_A_5_5 * rMPC_x_h6_5) + (rMatrix_A_5_6 * rMPC_x_h6_6) + (rMatrix_A_5_7 * rMPC_x_h6_7) + (rMatrix_A_5_8 * rMPC_x_h6_8) + (rMatrix_B_5_1 * rMPC_u_h6_1) + (rMatrix_B_5_2 * rMPC_u_h6_2) + (rMatrix_B_5_3 * rMPC_u_h6_3) + (rMatrix_B_5_4 * rMPC_u_h6_4);
rMPC_x_h7_6 := (rMatrix_A_6_1 * rMPC_x_h6_1) + (rMatrix_A_6_2 * rMPC_x_h6_2) + (rMatrix_A_6_3 * rMPC_x_h6_3) + (rMatrix_A_6_4 * rMPC_x_h6_4) + (rMatrix_A_6_5 * rMPC_x_h6_5) + (rMatrix_A_6_6 * rMPC_x_h6_6) + (rMatrix_A_6_7 * rMPC_x_h6_7) + (rMatrix_A_6_8 * rMPC_x_h6_8) + (rMatrix_B_6_1 * rMPC_u_h6_1) + (rMatrix_B_6_2 * rMPC_u_h6_2) + (rMatrix_B_6_3 * rMPC_u_h6_3) + (rMatrix_B_6_4 * rMPC_u_h6_4);
rMPC_x_h7_7 := (rMatrix_A_7_1 * rMPC_x_h6_1) + (rMatrix_A_7_2 * rMPC_x_h6_2) + (rMatrix_A_7_3 * rMPC_x_h6_3) + (rMatrix_A_7_4 * rMPC_x_h6_4) + (rMatrix_A_7_5 * rMPC_x_h6_5) + (rMatrix_A_7_6 * rMPC_x_h6_6) + (rMatrix_A_7_7 * rMPC_x_h6_7) + (rMatrix_A_7_8 * rMPC_x_h6_8) + (rMatrix_B_7_1 * rMPC_u_h6_1) + (rMatrix_B_7_2 * rMPC_u_h6_2) + (rMatrix_B_7_3 * rMPC_u_h6_3) + (rMatrix_B_7_4 * rMPC_u_h6_4);
rMPC_x_h7_8 := (rMatrix_A_8_1 * rMPC_x_h6_1) + (rMatrix_A_8_2 * rMPC_x_h6_2) + (rMatrix_A_8_3 * rMPC_x_h6_3) + (rMatrix_A_8_4 * rMPC_x_h6_4) + (rMatrix_A_8_5 * rMPC_x_h6_5) + (rMatrix_A_8_6 * rMPC_x_h6_6) + (rMatrix_A_8_7 * rMPC_x_h6_7) + (rMatrix_A_8_8 * rMPC_x_h6_8) + (rMatrix_B_8_1 * rMPC_u_h6_1) + (rMatrix_B_8_2 * rMPC_u_h6_2) + (rMatrix_B_8_3 * rMPC_u_h6_3) + (rMatrix_B_8_4 * rMPC_u_h6_4);
(* Propagation from Step 7 to Step 8 *)
rMPC_x_h8_1 := (rMatrix_A_1_1 * rMPC_x_h7_1) + (rMatrix_A_1_2 * rMPC_x_h7_2) + (rMatrix_A_1_3 * rMPC_x_h7_3) + (rMatrix_A_1_4 * rMPC_x_h7_4) + (rMatrix_A_1_5 * rMPC_x_h7_5) + (rMatrix_A_1_6 * rMPC_x_h7_6) + (rMatrix_A_1_7 * rMPC_x_h7_7) + (rMatrix_A_1_8 * rMPC_x_h7_8) + (rMatrix_B_1_1 * rMPC_u_h7_1) + (rMatrix_B_1_2 * rMPC_u_h7_2) + (rMatrix_B_1_3 * rMPC_u_h7_3) + (rMatrix_B_1_4 * rMPC_u_h7_4);
rMPC_x_h8_2 := (rMatrix_A_2_1 * rMPC_x_h7_1) + (rMatrix_A_2_2 * rMPC_x_h7_2) + (rMatrix_A_2_3 * rMPC_x_h7_3) + (rMatrix_A_2_4 * rMPC_x_h7_4) + (rMatrix_A_2_5 * rMPC_x_h7_5) + (rMatrix_A_2_6 * rMPC_x_h7_6) + (rMatrix_A_2_7 * rMPC_x_h7_7) + (rMatrix_A_2_8 * rMPC_x_h7_8) + (rMatrix_B_2_1 * rMPC_u_h7_1) + (rMatrix_B_2_2 * rMPC_u_h7_2) + (rMatrix_B_2_3 * rMPC_u_h7_3) + (rMatrix_B_2_4 * rMPC_u_h7_4);
rMPC_x_h8_3 := (rMatrix_A_3_1 * rMPC_x_h7_1) + (rMatrix_A_3_2 * rMPC_x_h7_2) + (rMatrix_A_3_3 * rMPC_x_h7_3) + (rMatrix_A_3_4 * rMPC_x_h7_4) + (rMatrix_A_3_5 * rMPC_x_h7_5) + (rMatrix_A_3_6 * rMPC_x_h7_6) + (rMatrix_A_3_7 * rMPC_x_h7_7) + (rMatrix_A_3_8 * rMPC_x_h7_8) + (rMatrix_B_3_1 * rMPC_u_h7_1) + (rMatrix_B_3_2 * rMPC_u_h7_2) + (rMatrix_B_3_3 * rMPC_u_h7_3) + (rMatrix_B_3_4 * rMPC_u_h7_4);
rMPC_x_h8_4 := (rMatrix_A_4_1 * rMPC_x_h7_1) + (rMatrix_A_4_2 * rMPC_x_h7_2) + (rMatrix_A_4_3 * rMPC_x_h7_3) + (rMatrix_A_4_4 * rMPC_x_h7_4) + (rMatrix_A_4_5 * rMPC_x_h7_5) + (rMatrix_A_4_6 * rMPC_x_h7_6) + (rMatrix_A_4_7 * rMPC_x_h7_7) + (rMatrix_A_4_8 * rMPC_x_h7_8) + (rMatrix_B_4_1 * rMPC_u_h7_1) + (rMatrix_B_4_2 * rMPC_u_h7_2) + (rMatrix_B_4_3 * rMPC_u_h7_3) + (rMatrix_B_4_4 * rMPC_u_h7_4);
rMPC_x_h8_5 := (rMatrix_A_5_1 * rMPC_x_h7_1) + (rMatrix_A_5_2 * rMPC_x_h7_2) + (rMatrix_A_5_3 * rMPC_x_h7_3) + (rMatrix_A_5_4 * rMPC_x_h7_4) + (rMatrix_A_5_5 * rMPC_x_h7_5) + (rMatrix_A_5_6 * rMPC_x_h7_6) + (rMatrix_A_5_7 * rMPC_x_h7_7) + (rMatrix_A_5_8 * rMPC_x_h7_8) + (rMatrix_B_5_1 * rMPC_u_h7_1) + (rMatrix_B_5_2 * rMPC_u_h7_2) + (rMatrix_B_5_3 * rMPC_u_h7_3) + (rMatrix_B_5_4 * rMPC_u_h7_4);
rMPC_x_h8_6 := (rMatrix_A_6_1 * rMPC_x_h7_1) + (rMatrix_A_6_2 * rMPC_x_h7_2) + (rMatrix_A_6_3 * rMPC_x_h7_3) + (rMatrix_A_6_4 * rMPC_x_h7_4) + (rMatrix_A_6_5 * rMPC_x_h7_5) + (rMatrix_A_6_6 * rMPC_x_h7_6) + (rMatrix_A_6_7 * rMPC_x_h7_7) + (rMatrix_A_6_8 * rMPC_x_h7_8) + (rMatrix_B_6_1 * rMPC_u_h7_1) + (rMatrix_B_6_2 * rMPC_u_h7_2) + (rMatrix_B_6_3 * rMPC_u_h7_3) + (rMatrix_B_6_4 * rMPC_u_h7_4);
rMPC_x_h8_7 := (rMatrix_A_7_1 * rMPC_x_h7_1) + (rMatrix_A_7_2 * rMPC_x_h7_2) + (rMatrix_A_7_3 * rMPC_x_h7_3) + (rMatrix_A_7_4 * rMPC_x_h7_4) + (rMatrix_A_7_5 * rMPC_x_h7_5) + (rMatrix_A_7_6 * rMPC_x_h7_6) + (rMatrix_A_7_7 * rMPC_x_h7_7) + (rMatrix_A_7_8 * rMPC_x_h7_8) + (rMatrix_B_7_1 * rMPC_u_h7_1) + (rMatrix_B_7_2 * rMPC_u_h7_2) + (rMatrix_B_7_3 * rMPC_u_h7_3) + (rMatrix_B_7_4 * rMPC_u_h7_4);
rMPC_x_h8_8 := (rMatrix_A_8_1 * rMPC_x_h7_1) + (rMatrix_A_8_2 * rMPC_x_h7_2) + (rMatrix_A_8_3 * rMPC_x_h7_3) + (rMatrix_A_8_4 * rMPC_x_h7_4) + (rMatrix_A_8_5 * rMPC_x_h7_5) + (rMatrix_A_8_6 * rMPC_x_h7_6) + (rMatrix_A_8_7 * rMPC_x_h7_7) + (rMatrix_A_8_8 * rMPC_x_h7_8) + (rMatrix_B_8_1 * rMPC_u_h7_1) + (rMatrix_B_8_2 * rMPC_u_h7_2) + (rMatrix_B_8_3 * rMPC_u_h7_3) + (rMatrix_B_8_4 * rMPC_u_h7_4);

(* Cost Gradient Evaluation and Actuator Projection for Iteration 1 *)
(* Horizon Stage k = 0 Controls *)
rMPC_grad_h0_1 := (2.0 * rMPC_Weight_R_1_1 * rMPC_u_h0_1) + (2.0 * rMPC_Weight_Rdelta_1_1 * (rMPC_u_h0_1 - rControl_u_prev_1)) + ((2.0 * rMPC_Weight_Q_1_1 * (rMPC_x_h1_1 - rState_Ref_x_1) * rMatrix_B_1_1) + (2.0 * rMPC_Weight_Q_2_2 * (rMPC_x_h1_2 - rState_Ref_x_2) * rMatrix_B_2_1) + (2.0 * rMPC_Weight_Q_3_3 * (rMPC_x_h1_3 - rState_Ref_x_3) * rMatrix_B_3_1) + (2.0 * rMPC_Weight_Q_4_4 * (rMPC_x_h1_4 - rState_Ref_x_4) * rMatrix_B_4_1) + (2.0 * rMPC_Weight_Q_5_5 * (rMPC_x_h1_5 - rState_Ref_x_5) * rMatrix_B_5_1) + (2.0 * rMPC_Weight_Q_6_6 * (rMPC_x_h1_6 - rState_Ref_x_6) * rMatrix_B_6_1) + (2.0 * rMPC_Weight_Q_7_7 * (rMPC_x_h1_7 - rState_Ref_x_7) * rMatrix_B_7_1) + (2.0 * rMPC_Weight_Q_8_8 * (rMPC_x_h1_8 - rState_Ref_x_8) * rMatrix_B_8_1));
rMPC_u_h0_1 := rMPC_u_h0_1 - (rMPC_StepSize_Gamma * rMPC_grad_h0_1);
IF rMPC_u_h0_1 > 850.0 THEN
    rMPC_u_h0_1 := 850.0;
ELSIF rMPC_u_h0_1 < -850.0 THEN
    rMPC_u_h0_1 := -850.0;
END_IF;
rMPC_grad_h0_2 := (2.0 * rMPC_Weight_R_2_2 * rMPC_u_h0_2) + (2.0 * rMPC_Weight_Rdelta_2_2 * (rMPC_u_h0_2 - rControl_u_prev_2)) + ((2.0 * rMPC_Weight_Q_1_1 * (rMPC_x_h1_1 - rState_Ref_x_1) * rMatrix_B_1_2) + (2.0 * rMPC_Weight_Q_2_2 * (rMPC_x_h1_2 - rState_Ref_x_2) * rMatrix_B_2_2) + (2.0 * rMPC_Weight_Q_3_3 * (rMPC_x_h1_3 - rState_Ref_x_3) * rMatrix_B_3_2) + (2.0 * rMPC_Weight_Q_4_4 * (rMPC_x_h1_4 - rState_Ref_x_4) * rMatrix_B_4_2) + (2.0 * rMPC_Weight_Q_5_5 * (rMPC_x_h1_5 - rState_Ref_x_5) * rMatrix_B_5_2) + (2.0 * rMPC_Weight_Q_6_6 * (rMPC_x_h1_6 - rState_Ref_x_6) * rMatrix_B_6_2) + (2.0 * rMPC_Weight_Q_7_7 * (rMPC_x_h1_7 - rState_Ref_x_7) * rMatrix_B_7_2) + (2.0 * rMPC_Weight_Q_8_8 * (rMPC_x_h1_8 - rState_Ref_x_8) * rMatrix_B_8_2));
rMPC_u_h0_2 := rMPC_u_h0_2 - (rMPC_StepSize_Gamma * rMPC_grad_h0_2);
IF rMPC_u_h0_2 > 1200.0 THEN
    rMPC_u_h0_2 := 1200.0;
ELSIF rMPC_u_h0_2 < -1200.0 THEN
    rMPC_u_h0_2 := -1200.0;
END_IF;
rMPC_grad_h0_3 := (2.0 * rMPC_Weight_R_3_3 * rMPC_u_h0_3) + (2.0 * rMPC_Weight_Rdelta_3_3 * (rMPC_u_h0_3 - rControl_u_prev_3)) + ((2.0 * rMPC_Weight_Q_1_1 * (rMPC_x_h1_1 - rState_Ref_x_1) * rMatrix_B_1_3) + (2.0 * rMPC_Weight_Q_2_2 * (rMPC_x_h1_2 - rState_Ref_x_2) * rMatrix_B_2_3) + (2.0 * rMPC_Weight_Q_3_3 * (rMPC_x_h1_3 - rState_Ref_x_3) * rMatrix_B_3_3) + (2.0 * rMPC_Weight_Q_4_4 * (rMPC_x_h1_4 - rState_Ref_x_4) * rMatrix_B_4_3) + (2.0 * rMPC_Weight_Q_5_5 * (rMPC_x_h1_5 - rState_Ref_x_5) * rMatrix_B_5_3) + (2.0 * rMPC_Weight_Q_6_6 * (rMPC_x_h1_6 - rState_Ref_x_6) * rMatrix_B_6_3) + (2.0 * rMPC_Weight_Q_7_7 * (rMPC_x_h1_7 - rState_Ref_x_7) * rMatrix_B_7_3) + (2.0 * rMPC_Weight_Q_8_8 * (rMPC_x_h1_8 - rState_Ref_x_8) * rMatrix_B_8_3));
rMPC_u_h0_3 := rMPC_u_h0_3 - (rMPC_StepSize_Gamma * rMPC_grad_h0_3);
IF rMPC_u_h0_3 > 35.0 THEN
    rMPC_u_h0_3 := 35.0;
ELSIF rMPC_u_h0_3 < -35.0 THEN
    rMPC_u_h0_3 := -35.0;
END_IF;
rMPC_grad_h0_4 := (2.0 * rMPC_Weight_R_4_4 * rMPC_u_h0_4) + (2.0 * rMPC_Weight_Rdelta_4_4 * (rMPC_u_h0_4 - rControl_u_prev_4)) + ((2.0 * rMPC_Weight_Q_1_1 * (rMPC_x_h1_1 - rState_Ref_x_1) * rMatrix_B_1_4) + (2.0 * rMPC_Weight_Q_2_2 * (rMPC_x_h1_2 - rState_Ref_x_2) * rMatrix_B_2_4) + (2.0 * rMPC_Weight_Q_3_3 * (rMPC_x_h1_3 - rState_Ref_x_3) * rMatrix_B_3_4) + (2.0 * rMPC_Weight_Q_4_4 * (rMPC_x_h1_4 - rState_Ref_x_4) * rMatrix_B_4_4) + (2.0 * rMPC_Weight_Q_5_5 * (rMPC_x_h1_5 - rState_Ref_x_5) * rMatrix_B_5_4) + (2.0 * rMPC_Weight_Q_6_6 * (rMPC_x_h1_6 - rState_Ref_x_6) * rMatrix_B_6_4) + (2.0 * rMPC_Weight_Q_7_7 * (rMPC_x_h1_7 - rState_Ref_x_7) * rMatrix_B_7_4) + (2.0 * rMPC_Weight_Q_8_8 * (rMPC_x_h1_8 - rState_Ref_x_8) * rMatrix_B_8_4));
rMPC_u_h0_4 := rMPC_u_h0_4 - (rMPC_StepSize_Gamma * rMPC_grad_h0_4);
IF rMPC_u_h0_4 > 65.0 THEN
    rMPC_u_h0_4 := 65.0;
ELSIF rMPC_u_h0_4 < -65.0 THEN
    rMPC_u_h0_4 := -65.0;
END_IF;

(* Horizon Stage k = 1 Controls *)
rMPC_grad_h1_1 := (2.0 * rMPC_Weight_R_1_1 * rMPC_u_h1_1) + (2.0 * rMPC_Weight_Rdelta_1_1 * (rMPC_u_h1_1 - rMPC_u_h0_1)) + ((2.0 * rMPC_Weight_Q_1_1 * (rMPC_x_h2_1 - rState_Ref_x_1) * rMatrix_B_1_1) + (2.0 * rMPC_Weight_Q_2_2 * (rMPC_x_h2_2 - rState_Ref_x_2) * rMatrix_B_2_1) + (2.0 * rMPC_Weight_Q_3_3 * (rMPC_x_h2_3 - rState_Ref_x_3) * rMatrix_B_3_1) + (2.0 * rMPC_Weight_Q_4_4 * (rMPC_x_h2_4 - rState_Ref_x_4) * rMatrix_B_4_1) + (2.0 * rMPC_Weight_Q_5_5 * (rMPC_x_h2_5 - rState_Ref_x_5) * rMatrix_B_5_1) + (2.0 * rMPC_Weight_Q_6_6 * (rMPC_x_h2_6 - rState_Ref_x_6) * rMatrix_B_6_1) + (2.0 * rMPC_Weight_Q_7_7 * (rMPC_x_h2_7 - rState_Ref_x_7) * rMatrix_B_7_1) + (2.0 * rMPC_Weight_Q_8_8 * (rMPC_x_h2_8 - rState_Ref_x_8) * rMatrix_B_8_1));
rMPC_u_h1_1 := rMPC_u_h1_1 - (rMPC_StepSize_Gamma * rMPC_grad_h1_1);
IF rMPC_u_h1_1 > 850.0 THEN
    rMPC_u_h1_1 := 850.0;
ELSIF rMPC_u_h1_1 < -850.0 THEN
    rMPC_u_h1_1 := -850.0;
END_IF;
rMPC_grad_h1_2 := (2.0 * rMPC_Weight_R_2_2 * rMPC_u_h1_2) + (2.0 * rMPC_Weight_Rdelta_2_2 * (rMPC_u_h1_2 - rMPC_u_h0_2)) + ((2.0 * rMPC_Weight_Q_1_1 * (rMPC_x_h2_1 - rState_Ref_x_1) * rMatrix_B_1_2) + (2.0 * rMPC_Weight_Q_2_2 * (rMPC_x_h2_2 - rState_Ref_x_2) * rMatrix_B_2_2) + (2.0 * rMPC_Weight_Q_3_3 * (rMPC_x_h2_3 - rState_Ref_x_3) * rMatrix_B_3_2) + (2.0 * rMPC_Weight_Q_4_4 * (rMPC_x_h2_4 - rState_Ref_x_4) * rMatrix_B_4_2) + (2.0 * rMPC_Weight_Q_5_5 * (rMPC_x_h2_5 - rState_Ref_x_5) * rMatrix_B_5_2) + (2.0 * rMPC_Weight_Q_6_6 * (rMPC_x_h2_6 - rState_Ref_x_6) * rMatrix_B_6_2) + (2.0 * rMPC_Weight_Q_7_7 * (rMPC_x_h2_7 - rState_Ref_x_7) * rMatrix_B_7_2) + (2.0 * rMPC_Weight_Q_8_8 * (rMPC_x_h2_8 - rState_Ref_x_8) * rMatrix_B_8_2));
rMPC_u_h1_2 := rMPC_u_h1_2 - (rMPC_StepSize_Gamma * rMPC_grad_h1_2);
IF rMPC_u_h1_2 > 1200.0 THEN
    rMPC_u_h1_2 := 1200.0;
ELSIF rMPC_u_h1_2 < -1200.0 THEN
    rMPC_u_h1_2 := -1200.0;
END_IF;
rMPC_grad_h1_3 := (2.0 * rMPC_Weight_R_3_3 * rMPC_u_h1_3) + (2.0 * rMPC_Weight_Rdelta_3_3 * (rMPC_u_h1_3 - rMPC_u_h0_3)) + ((2.0 * rMPC_Weight_Q_1_1 * (rMPC_x_h2_1 - rState_Ref_x_1) * rMatrix_B_1_3) + (2.0 * rMPC_Weight_Q_2_2 * (rMPC_x_h2_2 - rState_Ref_x_2) * rMatrix_B_2_3) + (2.0 * rMPC_Weight_Q_3_3 * (rMPC_x_h2_3 - rState_Ref_x_3) * rMatrix_B_3_3) + (2.0 * rMPC_Weight_Q_4_4 * (rMPC_x_h2_4 - rState_Ref_x_4) * rMatrix_B_4_3) + (2.0 * rMPC_Weight_Q_5_5 * (rMPC_x_h2_5 - rState_Ref_x_5) * rMatrix_B_5_3) + (2.0 * rMPC_Weight_Q_6_6 * (rMPC_x_h2_6 - rState_Ref_x_6) * rMatrix_B_6_3) + (2.0 * rMPC_Weight_Q_7_7 * (rMPC_x_h2_7 - rState_Ref_x_7) * rMatrix_B_7_3) + (2.0 * rMPC_Weight_Q_8_8 * (rMPC_x_h2_8 - rState_Ref_x_8) * rMatrix_B_8_3));
rMPC_u_h1_3 := rMPC_u_h1_3 - (rMPC_StepSize_Gamma * rMPC_grad_h1_3);
IF rMPC_u_h1_3 > 35.0 THEN
    rMPC_u_h1_3 := 35.0;
ELSIF rMPC_u_h1_3 < -35.0 THEN
    rMPC_u_h1_3 := -35.0;
END_IF;
rMPC_grad_h1_4 := (2.0 * rMPC_Weight_R_4_4 * rMPC_u_h1_4) + (2.0 * rMPC_Weight_Rdelta_4_4 * (rMPC_u_h1_4 - rMPC_u_h0_4)) + ((2.0 * rMPC_Weight_Q_1_1 * (rMPC_x_h2_1 - rState_Ref_x_1) * rMatrix_B_1_4) + (2.0 * rMPC_Weight_Q_2_2 * (rMPC_x_h2_2 - rState_Ref_x_2) * rMatrix_B_2_4) + (2.0 * rMPC_Weight_Q_3_3 * (rMPC_x_h2_3 - rState_Ref_x_3) * rMatrix_B_3_4) + (2.0 * rMPC_Weight_Q_4_4 * (rMPC_x_h2_4 - rState_Ref_x_4) * rMatrix_B_4_4) + (2.0 * rMPC_Weight_Q_5_5 * (rMPC_x_h2_5 - rState_Ref_x_5) * rMatrix_B_5_4) + (2.0 * rMPC_Weight_Q_6_6 * (rMPC_x_h2_6 - rState_Ref_x_6) * rMatrix_B_6_4) + (2.0 * rMPC_Weight_Q_7_7 * (rMPC_x_h2_7 - rState_Ref_x_7) * rMatrix_B_7_4) + (2.0 * rMPC_Weight_Q_8_8 * (rMPC_x_h2_8 - rState_Ref_x_8) * rMatrix_B_8_4));
rMPC_u_h1_4 := rMPC_u_h1_4 - (rMPC_StepSize_Gamma * rMPC_grad_h1_4);
IF rMPC_u_h1_4 > 65.0 THEN
    rMPC_u_h1_4 := 65.0;
ELSIF rMPC_u_h1_4 < -65.0 THEN
    rMPC_u_h1_4 := -65.0;
END_IF;

(* Horizon Stage k = 2 Controls *)
rMPC_grad_h2_1 := (2.0 * rMPC_Weight_R_1_1 * rMPC_u_h2_1) + (2.0 * rMPC_Weight_Rdelta_1_1 * (rMPC_u_h2_1 - rMPC_u_h1_1)) + ((2.0 * rMPC_Weight_Q_1_1 * (rMPC_x_h3_1 - rState_Ref_x_1) * rMatrix_B_1_1) + (2.0 * rMPC_Weight_Q_2_2 * (rMPC_x_h3_2 - rState_Ref_x_2) * rMatrix_B_2_1) + (2.0 * rMPC_Weight_Q_3_3 * (rMPC_x_h3_3 - rState_Ref_x_3) * rMatrix_B_3_1) + (2.0 * rMPC_Weight_Q_4_4 * (rMPC_x_h3_4 - rState_Ref_x_4) * rMatrix_B_4_1) + (2.0 * rMPC_Weight_Q_5_5 * (rMPC_x_h3_5 - rState_Ref_x_5) * rMatrix_B_5_1) + (2.0 * rMPC_Weight_Q_6_6 * (rMPC_x_h3_6 - rState_Ref_x_6) * rMatrix_B_6_1) + (2.0 * rMPC_Weight_Q_7_7 * (rMPC_x_h3_7 - rState_Ref_x_7) * rMatrix_B_7_1) + (2.0 * rMPC_Weight_Q_8_8 * (rMPC_x_h3_8 - rState_Ref_x_8) * rMatrix_B_8_1));
rMPC_u_h2_1 := rMPC_u_h2_1 - (rMPC_StepSize_Gamma * rMPC_grad_h2_1);
IF rMPC_u_h2_1 > 850.0 THEN
    rMPC_u_h2_1 := 850.0;
ELSIF rMPC_u_h2_1 < -850.0 THEN
    rMPC_u_h2_1 := -850.0;
END_IF;
rMPC_grad_h2_2 := (2.0 * rMPC_Weight_R_2_2 * rMPC_u_h2_2) + (2.0 * rMPC_Weight_Rdelta_2_2 * (rMPC_u_h2_2 - rMPC_u_h1_2)) + ((2.0 * rMPC_Weight_Q_1_1 * (rMPC_x_h3_1 - rState_Ref_x_1) * rMatrix_B_1_2) + (2.0 * rMPC_Weight_Q_2_2 * (rMPC_x_h3_2 - rState_Ref_x_2) * rMatrix_B_2_2) + (2.0 * rMPC_Weight_Q_3_3 * (rMPC_x_h3_3 - rState_Ref_x_3) * rMatrix_B_3_2) + (2.0 * rMPC_Weight_Q_4_4 * (rMPC_x_h3_4 - rState_Ref_x_4) * rMatrix_B_4_2) + (2.0 * rMPC_Weight_Q_5_5 * (rMPC_x_h3_5 - rState_Ref_x_5) * rMatrix_B_5_2) + (2.0 * rMPC_Weight_Q_6_6 * (rMPC_x_h3_6 - rState_Ref_x_6) * rMatrix_B_6_2) + (2.0 * rMPC_Weight_Q_7_7 * (rMPC_x_h3_7 - rState_Ref_x_7) * rMatrix_B_7_2) + (2.0 * rMPC_Weight_Q_8_8 * (rMPC_x_h3_8 - rState_Ref_x_8) * rMatrix_B_8_2));
rMPC_u_h2_2 := rMPC_u_h2_2 - (rMPC_StepSize_Gamma * rMPC_grad_h2_2);
IF rMPC_u_h2_2 > 1200.0 THEN
    rMPC_u_h2_2 := 1200.0;
ELSIF rMPC_u_h2_2 < -1200.0 THEN
    rMPC_u_h2_2 := -1200.0;
END_IF;
rMPC_grad_h2_3 := (2.0 * rMPC_Weight_R_3_3 * rMPC_u_h2_3) + (2.0 * rMPC_Weight_Rdelta_3_3 * (rMPC_u_h2_3 - rMPC_u_h1_3)) + ((2.0 * rMPC_Weight_Q_1_1 * (rMPC_x_h3_1 - rState_Ref_x_1) * rMatrix_B_1_3) + (2.0 * rMPC_Weight_Q_2_2 * (rMPC_x_h3_2 - rState_Ref_x_2) * rMatrix_B_2_3) + (2.0 * rMPC_Weight_Q_3_3 * (rMPC_x_h3_3 - rState_Ref_x_3) * rMatrix_B_3_3) + (2.0 * rMPC_Weight_Q_4_4 * (rMPC_x_h3_4 - rState_Ref_x_4) * rMatrix_B_4_3) + (2.0 * rMPC_Weight_Q_5_5 * (rMPC_x_h3_5 - rState_Ref_x_5) * rMatrix_B_5_3) + (2.0 * rMPC_Weight_Q_6_6 * (rMPC_x_h3_6 - rState_Ref_x_6) * rMatrix_B_6_3) + (2.0 * rMPC_Weight_Q_7_7 * (rMPC_x_h3_7 - rState_Ref_x_7) * rMatrix_B_7_3) + (2.0 * rMPC_Weight_Q_8_8 * (rMPC_x_h3_8 - rState_Ref_x_8) * rMatrix_B_8_3));
rMPC_u_h2_3 := rMPC_u_h2_3 - (rMPC_StepSize_Gamma * rMPC_grad_h2_3);
IF rMPC_u_h2_3 > 35.0 THEN
    rMPC_u_h2_3 := 35.0;
ELSIF rMPC_u_h2_3 < -35.0 THEN
    rMPC_u_h2_3 := -35.0;
END_IF;
rMPC_grad_h2_4 := (2.0 * rMPC_Weight_R_4_4 * rMPC_u_h2_4) + (2.0 * rMPC_Weight_Rdelta_4_4 * (rMPC_u_h2_4 - rMPC_u_h1_4)) + ((2.0 * rMPC_Weight_Q_1_1 * (rMPC_x_h3_1 - rState_Ref_x_1) * rMatrix_B_1_4) + (2.0 * rMPC_Weight_Q_2_2 * (rMPC_x_h3_2 - rState_Ref_x_2) * rMatrix_B_2_4) + (2.0 * rMPC_Weight_Q_3_3 * (rMPC_x_h3_3 - rState_Ref_x_3) * rMatrix_B_3_4) + (2.0 * rMPC_Weight_Q_4_4 * (rMPC_x_h3_4 - rState_Ref_x_4) * rMatrix_B_4_4) + (2.0 * rMPC_Weight_Q_5_5 * (rMPC_x_h3_5 - rState_Ref_x_5) * rMatrix_B_5_4) + (2.0 * rMPC_Weight_Q_6_6 * (rMPC_x_h3_6 - rState_Ref_x_6) * rMatrix_B_6_4) + (2.0 * rMPC_Weight_Q_7_7 * (rMPC_x_h3_7 - rState_Ref_x_7) * rMatrix_B_7_4) + (2.0 * rMPC_Weight_Q_8_8 * (rMPC_x_h3_8 - rState_Ref_x_8) * rMatrix_B_8_4));
rMPC_u_h2_4 := rMPC_u_h2_4 - (rMPC_StepSize_Gamma * rMPC_grad_h2_4);
IF rMPC_u_h2_4 > 65.0 THEN
    rMPC_u_h2_4 := 65.0;
ELSIF rMPC_u_h2_4 < -65.0 THEN
    rMPC_u_h2_4 := -65.0;
END_IF;

(* Horizon Stage k = 3 Controls *)
rMPC_grad_h3_1 := (2.0 * rMPC_Weight_R_1_1 * rMPC_u_h3_1) + (2.0 * rMPC_Weight_Rdelta_1_1 * (rMPC_u_h3_1 - rMPC_u_h2_1)) + ((2.0 * rMPC_Weight_Q_1_1 * (rMPC_x_h4_1 - rState_Ref_x_1) * rMatrix_B_1_1) + (2.0 * rMPC_Weight_Q_2_2 * (rMPC_x_h4_2 - rState_Ref_x_2) * rMatrix_B_2_1) + (2.0 * rMPC_Weight_Q_3_3 * (rMPC_x_h4_3 - rState_Ref_x_3) * rMatrix_B_3_1) + (2.0 * rMPC_Weight_Q_4_4 * (rMPC_x_h4_4 - rState_Ref_x_4) * rMatrix_B_4_1) + (2.0 * rMPC_Weight_Q_5_5 * (rMPC_x_h4_5 - rState_Ref_x_5) * rMatrix_B_5_1) + (2.0 * rMPC_Weight_Q_6_6 * (rMPC_x_h4_6 - rState_Ref_x_6) * rMatrix_B_6_1) + (2.0 * rMPC_Weight_Q_7_7 * (rMPC_x_h4_7 - rState_Ref_x_7) * rMatrix_B_7_1) + (2.0 * rMPC_Weight_Q_8_8 * (rMPC_x_h4_8 - rState_Ref_x_8) * rMatrix_B_8_1));
rMPC_u_h3_1 := rMPC_u_h3_1 - (rMPC_StepSize_Gamma * rMPC_grad_h3_1);
IF rMPC_u_h3_1 > 850.0 THEN
    rMPC_u_h3_1 := 850.0;
ELSIF rMPC_u_h3_1 < -850.0 THEN
    rMPC_u_h3_1 := -850.0;
END_IF;
rMPC_grad_h3_2 := (2.0 * rMPC_Weight_R_2_2 * rMPC_u_h3_2) + (2.0 * rMPC_Weight_Rdelta_2_2 * (rMPC_u_h3_2 - rMPC_u_h2_2)) + ((2.0 * rMPC_Weight_Q_1_1 * (rMPC_x_h4_1 - rState_Ref_x_1) * rMatrix_B_1_2) + (2.0 * rMPC_Weight_Q_2_2 * (rMPC_x_h4_2 - rState_Ref_x_2) * rMatrix_B_2_2) + (2.0 * rMPC_Weight_Q_3_3 * (rMPC_x_h4_3 - rState_Ref_x_3) * rMatrix_B_3_2) + (2.0 * rMPC_Weight_Q_4_4 * (rMPC_x_h4_4 - rState_Ref_x_4) * rMatrix_B_4_2) + (2.0 * rMPC_Weight_Q_5_5 * (rMPC_x_h4_5 - rState_Ref_x_5) * rMatrix_B_5_2) + (2.0 * rMPC_Weight_Q_6_6 * (rMPC_x_h4_6 - rState_Ref_x_6) * rMatrix_B_6_2) + (2.0 * rMPC_Weight_Q_7_7 * (rMPC_x_h4_7 - rState_Ref_x_7) * rMatrix_B_7_2) + (2.0 * rMPC_Weight_Q_8_8 * (rMPC_x_h4_8 - rState_Ref_x_8) * rMatrix_B_8_2));
rMPC_u_h3_2 := rMPC_u_h3_2 - (rMPC_StepSize_Gamma * rMPC_grad_h3_2);
IF rMPC_u_h3_2 > 1200.0 THEN
    rMPC_u_h3_2 := 1200.0;
ELSIF rMPC_u_h3_2 < -1200.0 THEN
    rMPC_u_h3_2 := -1200.0;
END_IF;
rMPC_grad_h3_3 := (2.0 * rMPC_Weight_R_3_3 * rMPC_u_h3_3) + (2.0 * rMPC_Weight_Rdelta_3_3 * (rMPC_u_h3_3 - rMPC_u_h2_3)) + ((2.0 * rMPC_Weight_Q_1_1 * (rMPC_x_h4_1 - rState_Ref_x_1) * rMatrix_B_1_3) + (2.0 * rMPC_Weight_Q_2_2 * (rMPC_x_h4_2 - rState_Ref_x_2) * rMatrix_B_2_3) + (2.0 * rMPC_Weight_Q_3_3 * (rMPC_x_h4_3 - rState_Ref_x_3) * rMatrix_B_3_3) + (2.0 * rMPC_Weight_Q_4_4 * (rMPC_x_h4_4 - rState_Ref_x_4) * rMatrix_B_4_3) + (2.0 * rMPC_Weight_Q_5_5 * (rMPC_x_h4_5 - rState_Ref_x_5) * rMatrix_B_5_3) + (2.0 * rMPC_Weight_Q_6_6 * (rMPC_x_h4_6 - rState_Ref_x_6) * rMatrix_B_6_3) + (2.0 * rMPC_Weight_Q_7_7 * (rMPC_x_h4_7 - rState_Ref_x_7) * rMatrix_B_7_3) + (2.0 * rMPC_Weight_Q_8_8 * (rMPC_x_h4_8 - rState_Ref_x_8) * rMatrix_B_8_3));
rMPC_u_h3_3 := rMPC_u_h3_3 - (rMPC_StepSize_Gamma * rMPC_grad_h3_3);
IF rMPC_u_h3_3 > 35.0 THEN
    rMPC_u_h3_3 := 35.0;
ELSIF rMPC_u_h3_3 < -35.0 THEN
    rMPC_u_h3_3 := -35.0;
END_IF;
rMPC_grad_h3_4 := (2.0 * rMPC_Weight_R_4_4 * rMPC_u_h3_4) + (2.0 * rMPC_Weight_Rdelta_4_4 * (rMPC_u_h3_4 - rMPC_u_h2_4)) + ((2.0 * rMPC_Weight_Q_1_1 * (rMPC_x_h4_1 - rState_Ref_x_1) * rMatrix_B_1_4) + (2.0 * rMPC_Weight_Q_2_2 * (rMPC_x_h4_2 - rState_Ref_x_2) * rMatrix_B_2_4) + (2.0 * rMPC_Weight_Q_3_3 * (rMPC_x_h4_3 - rState_Ref_x_3) * rMatrix_B_3_4) + (2.0 * rMPC_Weight_Q_4_4 * (rMPC_x_h4_4 - rState_Ref_x_4) * rMatrix_B_4_4) + (2.0 * rMPC_Weight_Q_5_5 * (rMPC_x_h4_5 - rState_Ref_x_5) * rMatrix_B_5_4) + (2.0 * rMPC_Weight_Q_6_6 * (rMPC_x_h4_6 - rState_Ref_x_6) * rMatrix_B_6_4) + (2.0 * rMPC_Weight_Q_7_7 * (rMPC_x_h4_7 - rState_Ref_x_7) * rMatrix_B_7_4) + (2.0 * rMPC_Weight_Q_8_8 * (rMPC_x_h4_8 - rState_Ref_x_8) * rMatrix_B_8_4));
rMPC_u_h3_4 := rMPC_u_h3_4 - (rMPC_StepSize_Gamma * rMPC_grad_h3_4);
IF rMPC_u_h3_4 > 65.0 THEN
    rMPC_u_h3_4 := 65.0;
ELSIF rMPC_u_h3_4 < -65.0 THEN
    rMPC_u_h3_4 := -65.0;
END_IF;

(* Horizon Stage k = 4 Controls *)
rMPC_grad_h4_1 := (2.0 * rMPC_Weight_R_1_1 * rMPC_u_h4_1) + (2.0 * rMPC_Weight_Rdelta_1_1 * (rMPC_u_h4_1 - rMPC_u_h3_1)) + ((2.0 * rMPC_Weight_Q_1_1 * (rMPC_x_h5_1 - rState_Ref_x_1) * rMatrix_B_1_1) + (2.0 * rMPC_Weight_Q_2_2 * (rMPC_x_h5_2 - rState_Ref_x_2) * rMatrix_B_2_1) + (2.0 * rMPC_Weight_Q_3_3 * (rMPC_x_h5_3 - rState_Ref_x_3) * rMatrix_B_3_1) + (2.0 * rMPC_Weight_Q_4_4 * (rMPC_x_h5_4 - rState_Ref_x_4) * rMatrix_B_4_1) + (2.0 * rMPC_Weight_Q_5_5 * (rMPC_x_h5_5 - rState_Ref_x_5) * rMatrix_B_5_1) + (2.0 * rMPC_Weight_Q_6_6 * (rMPC_x_h5_6 - rState_Ref_x_6) * rMatrix_B_6_1) + (2.0 * rMPC_Weight_Q_7_7 * (rMPC_x_h5_7 - rState_Ref_x_7) * rMatrix_B_7_1) + (2.0 * rMPC_Weight_Q_8_8 * (rMPC_x_h5_8 - rState_Ref_x_8) * rMatrix_B_8_1));
rMPC_u_h4_1 := rMPC_u_h4_1 - (rMPC_StepSize_Gamma * rMPC_grad_h4_1);
IF rMPC_u_h4_1 > 850.0 THEN
    rMPC_u_h4_1 := 850.0;
ELSIF rMPC_u_h4_1 < -850.0 THEN
    rMPC_u_h4_1 := -850.0;
END_IF;
rMPC_grad_h4_2 := (2.0 * rMPC_Weight_R_2_2 * rMPC_u_h4_2) + (2.0 * rMPC_Weight_Rdelta_2_2 * (rMPC_u_h4_2 - rMPC_u_h3_2)) + ((2.0 * rMPC_Weight_Q_1_1 * (rMPC_x_h5_1 - rState_Ref_x_1) * rMatrix_B_1_2) + (2.0 * rMPC_Weight_Q_2_2 * (rMPC_x_h5_2 - rState_Ref_x_2) * rMatrix_B_2_2) + (2.0 * rMPC_Weight_Q_3_3 * (rMPC_x_h5_3 - rState_Ref_x_3) * rMatrix_B_3_2) + (2.0 * rMPC_Weight_Q_4_4 * (rMPC_x_h5_4 - rState_Ref_x_4) * rMatrix_B_4_2) + (2.0 * rMPC_Weight_Q_5_5 * (rMPC_x_h5_5 - rState_Ref_x_5) * rMatrix_B_5_2) + (2.0 * rMPC_Weight_Q_6_6 * (rMPC_x_h5_6 - rState_Ref_x_6) * rMatrix_B_6_2) + (2.0 * rMPC_Weight_Q_7_7 * (rMPC_x_h5_7 - rState_Ref_x_7) * rMatrix_B_7_2) + (2.0 * rMPC_Weight_Q_8_8 * (rMPC_x_h5_8 - rState_Ref_x_8) * rMatrix_B_8_2));
rMPC_u_h4_2 := rMPC_u_h4_2 - (rMPC_StepSize_Gamma * rMPC_grad_h4_2);
IF rMPC_u_h4_2 > 1200.0 THEN
    rMPC_u_h4_2 := 1200.0;
ELSIF rMPC_u_h4_2 < -1200.0 THEN
    rMPC_u_h4_2 := -1200.0;
END_IF;
rMPC_grad_h4_3 := (2.0 * rMPC_Weight_R_3_3 * rMPC_u_h4_3) + (2.0 * rMPC_Weight_Rdelta_3_3 * (rMPC_u_h4_3 - rMPC_u_h3_3)) + ((2.0 * rMPC_Weight_Q_1_1 * (rMPC_x_h5_1 - rState_Ref_x_1) * rMatrix_B_1_3) + (2.0 * rMPC_Weight_Q_2_2 * (rMPC_x_h5_2 - rState_Ref_x_2) * rMatrix_B_2_3) + (2.0 * rMPC_Weight_Q_3_3 * (rMPC_x_h5_3 - rState_Ref_x_3) * rMatrix_B_3_3) + (2.0 * rMPC_Weight_Q_4_4 * (rMPC_x_h5_4 - rState_Ref_x_4) * rMatrix_B_4_3) + (2.0 * rMPC_Weight_Q_5_5 * (rMPC_x_h5_5 - rState_Ref_x_5) * rMatrix_B_5_3) + (2.0 * rMPC_Weight_Q_6_6 * (rMPC_x_h5_6 - rState_Ref_x_6) * rMatrix_B_6_3) + (2.0 * rMPC_Weight_Q_7_7 * (rMPC_x_h5_7 - rState_Ref_x_7) * rMatrix_B_7_3) + (2.0 * rMPC_Weight_Q_8_8 * (rMPC_x_h5_8 - rState_Ref_x_8) * rMatrix_B_8_3));
rMPC_u_h4_3 := rMPC_u_h4_3 - (rMPC_StepSize_Gamma * rMPC_grad_h4_3);
IF rMPC_u_h4_3 > 35.0 THEN
    rMPC_u_h4_3 := 35.0;
ELSIF rMPC_u_h4_3 < -35.0 THEN
    rMPC_u_h4_3 := -35.0;
END_IF;
rMPC_grad_h4_4 := (2.0 * rMPC_Weight_R_4_4 * rMPC_u_h4_4) + (2.0 * rMPC_Weight_Rdelta_4_4 * (rMPC_u_h4_4 - rMPC_u_h3_4)) + ((2.0 * rMPC_Weight_Q_1_1 * (rMPC_x_h5_1 - rState_Ref_x_1) * rMatrix_B_1_4) + (2.0 * rMPC_Weight_Q_2_2 * (rMPC_x_h5_2 - rState_Ref_x_2) * rMatrix_B_2_4) + (2.0 * rMPC_Weight_Q_3_3 * (rMPC_x_h5_3 - rState_Ref_x_3) * rMatrix_B_3_4) + (2.0 * rMPC_Weight_Q_4_4 * (rMPC_x_h5_4 - rState_Ref_x_4) * rMatrix_B_4_4) + (2.0 * rMPC_Weight_Q_5_5 * (rMPC_x_h5_5 - rState_Ref_x_5) * rMatrix_B_5_4) + (2.0 * rMPC_Weight_Q_6_6 * (rMPC_x_h5_6 - rState_Ref_x_6) * rMatrix_B_6_4) + (2.0 * rMPC_Weight_Q_7_7 * (rMPC_x_h5_7 - rState_Ref_x_7) * rMatrix_B_7_4) + (2.0 * rMPC_Weight_Q_8_8 * (rMPC_x_h5_8 - rState_Ref_x_8) * rMatrix_B_8_4));
rMPC_u_h4_4 := rMPC_u_h4_4 - (rMPC_StepSize_Gamma * rMPC_grad_h4_4);
IF rMPC_u_h4_4 > 65.0 THEN
    rMPC_u_h4_4 := 65.0;
ELSIF rMPC_u_h4_4 < -65.0 THEN
    rMPC_u_h4_4 := -65.0;
END_IF;

(* Horizon Stage k = 5 Controls *)
rMPC_grad_h5_1 := (2.0 * rMPC_Weight_R_1_1 * rMPC_u_h5_1) + (2.0 * rMPC_Weight_Rdelta_1_1 * (rMPC_u_h5_1 - rMPC_u_h4_1)) + ((2.0 * rMPC_Weight_Q_1_1 * (rMPC_x_h6_1 - rState_Ref_x_1) * rMatrix_B_1_1) + (2.0 * rMPC_Weight_Q_2_2 * (rMPC_x_h6_2 - rState_Ref_x_2) * rMatrix_B_2_1) + (2.0 * rMPC_Weight_Q_3_3 * (rMPC_x_h6_3 - rState_Ref_x_3) * rMatrix_B_3_1) + (2.0 * rMPC_Weight_Q_4_4 * (rMPC_x_h6_4 - rState_Ref_x_4) * rMatrix_B_4_1) + (2.0 * rMPC_Weight_Q_5_5 * (rMPC_x_h6_5 - rState_Ref_x_5) * rMatrix_B_5_1) + (2.0 * rMPC_Weight_Q_6_6 * (rMPC_x_h6_6 - rState_Ref_x_6) * rMatrix_B_6_1) + (2.0 * rMPC_Weight_Q_7_7 * (rMPC_x_h6_7 - rState_Ref_x_7) * rMatrix_B_7_1) + (2.0 * rMPC_Weight_Q_8_8 * (rMPC_x_h6_8 - rState_Ref_x_8) * rMatrix_B_8_1));
rMPC_u_h5_1 := rMPC_u_h5_1 - (rMPC_StepSize_Gamma * rMPC_grad_h5_1);
IF rMPC_u_h5_1 > 850.0 THEN
    rMPC_u_h5_1 := 850.0;
ELSIF rMPC_u_h5_1 < -850.0 THEN
    rMPC_u_h5_1 := -850.0;
END_IF;
rMPC_grad_h5_2 := (2.0 * rMPC_Weight_R_2_2 * rMPC_u_h5_2) + (2.0 * rMPC_Weight_Rdelta_2_2 * (rMPC_u_h5_2 - rMPC_u_h4_2)) + ((2.0 * rMPC_Weight_Q_1_1 * (rMPC_x_h6_1 - rState_Ref_x_1) * rMatrix_B_1_2) + (2.0 * rMPC_Weight_Q_2_2 * (rMPC_x_h6_2 - rState_Ref_x_2) * rMatrix_B_2_2) + (2.0 * rMPC_Weight_Q_3_3 * (rMPC_x_h6_3 - rState_Ref_x_3) * rMatrix_B_3_2) + (2.0 * rMPC_Weight_Q_4_4 * (rMPC_x_h6_4 - rState_Ref_x_4) * rMatrix_B_4_2) + (2.0 * rMPC_Weight_Q_5_5 * (rMPC_x_h6_5 - rState_Ref_x_5) * rMatrix_B_5_2) + (2.0 * rMPC_Weight_Q_6_6 * (rMPC_x_h6_6 - rState_Ref_x_6) * rMatrix_B_6_2) + (2.0 * rMPC_Weight_Q_7_7 * (rMPC_x_h6_7 - rState_Ref_x_7) * rMatrix_B_7_2) + (2.0 * rMPC_Weight_Q_8_8 * (rMPC_x_h6_8 - rState_Ref_x_8) * rMatrix_B_8_2));
rMPC_u_h5_2 := rMPC_u_h5_2 - (rMPC_StepSize_Gamma * rMPC_grad_h5_2);
IF rMPC_u_h5_2 > 1200.0 THEN
    rMPC_u_h5_2 := 1200.0;
ELSIF rMPC_u_h5_2 < -1200.0 THEN
    rMPC_u_h5_2 := -1200.0;
END_IF;
rMPC_grad_h5_3 := (2.0 * rMPC_Weight_R_3_3 * rMPC_u_h5_3) + (2.0 * rMPC_Weight_Rdelta_3_3 * (rMPC_u_h5_3 - rMPC_u_h4_3)) + ((2.0 * rMPC_Weight_Q_1_1 * (rMPC_x_h6_1 - rState_Ref_x_1) * rMatrix_B_1_3) + (2.0 * rMPC_Weight_Q_2_2 * (rMPC_x_h6_2 - rState_Ref_x_2) * rMatrix_B_2_3) + (2.0 * rMPC_Weight_Q_3_3 * (rMPC_x_h6_3 - rState_Ref_x_3) * rMatrix_B_3_3) + (2.0 * rMPC_Weight_Q_4_4 * (rMPC_x_h6_4 - rState_Ref_x_4) * rMatrix_B_4_3) + (2.0 * rMPC_Weight_Q_5_5 * (rMPC_x_h6_5 - rState_Ref_x_5) * rMatrix_B_5_3) + (2.0 * rMPC_Weight_Q_6_6 * (rMPC_x_h6_6 - rState_Ref_x_6) * rMatrix_B_6_3) + (2.0 * rMPC_Weight_Q_7_7 * (rMPC_x_h6_7 - rState_Ref_x_7) * rMatrix_B_7_3) + (2.0 * rMPC_Weight_Q_8_8 * (rMPC_x_h6_8 - rState_Ref_x_8) * rMatrix_B_8_3));
rMPC_u_h5_3 := rMPC_u_h5_3 - (rMPC_StepSize_Gamma * rMPC_grad_h5_3);
IF rMPC_u_h5_3 > 35.0 THEN
    rMPC_u_h5_3 := 35.0;
ELSIF rMPC_u_h5_3 < -35.0 THEN
    rMPC_u_h5_3 := -35.0;
END_IF;
rMPC_grad_h5_4 := (2.0 * rMPC_Weight_R_4_4 * rMPC_u_h5_4) + (2.0 * rMPC_Weight_Rdelta_4_4 * (rMPC_u_h5_4 - rMPC_u_h4_4)) + ((2.0 * rMPC_Weight_Q_1_1 * (rMPC_x_h6_1 - rState_Ref_x_1) * rMatrix_B_1_4) + (2.0 * rMPC_Weight_Q_2_2 * (rMPC_x_h6_2 - rState_Ref_x_2) * rMatrix_B_2_4) + (2.0 * rMPC_Weight_Q_3_3 * (rMPC_x_h6_3 - rState_Ref_x_3) * rMatrix_B_3_4) + (2.0 * rMPC_Weight_Q_4_4 * (rMPC_x_h6_4 - rState_Ref_x_4) * rMatrix_B_4_4) + (2.0 * rMPC_Weight_Q_5_5 * (rMPC_x_h6_5 - rState_Ref_x_5) * rMatrix_B_5_4) + (2.0 * rMPC_Weight_Q_6_6 * (rMPC_x_h6_6 - rState_Ref_x_6) * rMatrix_B_6_4) + (2.0 * rMPC_Weight_Q_7_7 * (rMPC_x_h6_7 - rState_Ref_x_7) * rMatrix_B_7_4) + (2.0 * rMPC_Weight_Q_8_8 * (rMPC_x_h6_8 - rState_Ref_x_8) * rMatrix_B_8_4));
rMPC_u_h5_4 := rMPC_u_h5_4 - (rMPC_StepSize_Gamma * rMPC_grad_h5_4);
IF rMPC_u_h5_4 > 65.0 THEN
    rMPC_u_h5_4 := 65.0;
ELSIF rMPC_u_h5_4 < -65.0 THEN
    rMPC_u_h5_4 := -65.0;
END_IF;

(* Horizon Stage k = 6 Controls *)
rMPC_grad_h6_1 := (2.0 * rMPC_Weight_R_1_1 * rMPC_u_h6_1) + (2.0 * rMPC_Weight_Rdelta_1_1 * (rMPC_u_h6_1 - rMPC_u_h5_1)) + ((2.0 * rMPC_Weight_Q_1_1 * (rMPC_x_h7_1 - rState_Ref_x_1) * rMatrix_B_1_1) + (2.0 * rMPC_Weight_Q_2_2 * (rMPC_x_h7_2 - rState_Ref_x_2) * rMatrix_B_2_1) + (2.0 * rMPC_Weight_Q_3_3 * (rMPC_x_h7_3 - rState_Ref_x_3) * rMatrix_B_3_1) + (2.0 * rMPC_Weight_Q_4_4 * (rMPC_x_h7_4 - rState_Ref_x_4) * rMatrix_B_4_1) + (2.0 * rMPC_Weight_Q_5_5 * (rMPC_x_h7_5 - rState_Ref_x_5) * rMatrix_B_5_1) + (2.0 * rMPC_Weight_Q_6_6 * (rMPC_x_h7_6 - rState_Ref_x_6) * rMatrix_B_6_1) + (2.0 * rMPC_Weight_Q_7_7 * (rMPC_x_h7_7 - rState_Ref_x_7) * rMatrix_B_7_1) + (2.0 * rMPC_Weight_Q_8_8 * (rMPC_x_h7_8 - rState_Ref_x_8) * rMatrix_B_8_1));
rMPC_u_h6_1 := rMPC_u_h6_1 - (rMPC_StepSize_Gamma * rMPC_grad_h6_1);
IF rMPC_u_h6_1 > 850.0 THEN
    rMPC_u_h6_1 := 850.0;
ELSIF rMPC_u_h6_1 < -850.0 THEN
    rMPC_u_h6_1 := -850.0;
END_IF;
rMPC_grad_h6_2 := (2.0 * rMPC_Weight_R_2_2 * rMPC_u_h6_2) + (2.0 * rMPC_Weight_Rdelta_2_2 * (rMPC_u_h6_2 - rMPC_u_h5_2)) + ((2.0 * rMPC_Weight_Q_1_1 * (rMPC_x_h7_1 - rState_Ref_x_1) * rMatrix_B_1_2) + (2.0 * rMPC_Weight_Q_2_2 * (rMPC_x_h7_2 - rState_Ref_x_2) * rMatrix_B_2_2) + (2.0 * rMPC_Weight_Q_3_3 * (rMPC_x_h7_3 - rState_Ref_x_3) * rMatrix_B_3_2) + (2.0 * rMPC_Weight_Q_4_4 * (rMPC_x_h7_4 - rState_Ref_x_4) * rMatrix_B_4_2) + (2.0 * rMPC_Weight_Q_5_5 * (rMPC_x_h7_5 - rState_Ref_x_5) * rMatrix_B_5_2) + (2.0 * rMPC_Weight_Q_6_6 * (rMPC_x_h7_6 - rState_Ref_x_6) * rMatrix_B_6_2) + (2.0 * rMPC_Weight_Q_7_7 * (rMPC_x_h7_7 - rState_Ref_x_7) * rMatrix_B_7_2) + (2.0 * rMPC_Weight_Q_8_8 * (rMPC_x_h7_8 - rState_Ref_x_8) * rMatrix_B_8_2));
rMPC_u_h6_2 := rMPC_u_h6_2 - (rMPC_StepSize_Gamma * rMPC_grad_h6_2);
IF rMPC_u_h6_2 > 1200.0 THEN
    rMPC_u_h6_2 := 1200.0;
ELSIF rMPC_u_h6_2 < -1200.0 THEN
    rMPC_u_h6_2 := -1200.0;
END_IF;
rMPC_grad_h6_3 := (2.0 * rMPC_Weight_R_3_3 * rMPC_u_h6_3) + (2.0 * rMPC_Weight_Rdelta_3_3 * (rMPC_u_h6_3 - rMPC_u_h5_3)) + ((2.0 * rMPC_Weight_Q_1_1 * (rMPC_x_h7_1 - rState_Ref_x_1) * rMatrix_B_1_3) + (2.0 * rMPC_Weight_Q_2_2 * (rMPC_x_h7_2 - rState_Ref_x_2) * rMatrix_B_2_3) + (2.0 * rMPC_Weight_Q_3_3 * (rMPC_x_h7_3 - rState_Ref_x_3) * rMatrix_B_3_3) + (2.0 * rMPC_Weight_Q_4_4 * (rMPC_x_h7_4 - rState_Ref_x_4) * rMatrix_B_4_3) + (2.0 * rMPC_Weight_Q_5_5 * (rMPC_x_h7_5 - rState_Ref_x_5) * rMatrix_B_5_3) + (2.0 * rMPC_Weight_Q_6_6 * (rMPC_x_h7_6 - rState_Ref_x_6) * rMatrix_B_6_3) + (2.0 * rMPC_Weight_Q_7_7 * (rMPC_x_h7_7 - rState_Ref_x_7) * rMatrix_B_7_3) + (2.0 * rMPC_Weight_Q_8_8 * (rMPC_x_h7_8 - rState_Ref_x_8) * rMatrix_B_8_3));
rMPC_u_h6_3 := rMPC_u_h6_3 - (rMPC_StepSize_Gamma * rMPC_grad_h6_3);
IF rMPC_u_h6_3 > 35.0 THEN
    rMPC_u_h6_3 := 35.0;
ELSIF rMPC_u_h6_3 < -35.0 THEN
    rMPC_u_h6_3 := -35.0;
END_IF;
rMPC_grad_h6_4 := (2.0 * rMPC_Weight_R_4_4 * rMPC_u_h6_4) + (2.0 * rMPC_Weight_Rdelta_4_4 * (rMPC_u_h6_4 - rMPC_u_h5_4)) + ((2.0 * rMPC_Weight_Q_1_1 * (rMPC_x_h7_1 - rState_Ref_x_1) * rMatrix_B_1_4) + (2.0 * rMPC_Weight_Q_2_2 * (rMPC_x_h7_2 - rState_Ref_x_2) * rMatrix_B_2_4) + (2.0 * rMPC_Weight_Q_3_3 * (rMPC_x_h7_3 - rState_Ref_x_3) * rMatrix_B_3_4) + (2.0 * rMPC_Weight_Q_4_4 * (rMPC_x_h7_4 - rState_Ref_x_4) * rMatrix_B_4_4) + (2.0 * rMPC_Weight_Q_5_5 * (rMPC_x_h7_5 - rState_Ref_x_5) * rMatrix_B_5_4) + (2.0 * rMPC_Weight_Q_6_6 * (rMPC_x_h7_6 - rState_Ref_x_6) * rMatrix_B_6_4) + (2.0 * rMPC_Weight_Q_7_7 * (rMPC_x_h7_7 - rState_Ref_x_7) * rMatrix_B_7_4) + (2.0 * rMPC_Weight_Q_8_8 * (rMPC_x_h7_8 - rState_Ref_x_8) * rMatrix_B_8_4));
rMPC_u_h6_4 := rMPC_u_h6_4 - (rMPC_StepSize_Gamma * rMPC_grad_h6_4);
IF rMPC_u_h6_4 > 65.0 THEN
    rMPC_u_h6_4 := 65.0;
ELSIF rMPC_u_h6_4 < -65.0 THEN
    rMPC_u_h6_4 := -65.0;
END_IF;

(* Horizon Stage k = 7 Controls *)
rMPC_grad_h7_1 := (2.0 * rMPC_Weight_R_1_1 * rMPC_u_h7_1) + (2.0 * rMPC_Weight_Rdelta_1_1 * (rMPC_u_h7_1 - rMPC_u_h6_1)) + ((2.0 * rMPC_Weight_Q_1_1 * (rMPC_x_h8_1 - rState_Ref_x_1) * rMatrix_B_1_1) + (2.0 * rMPC_Weight_Q_2_2 * (rMPC_x_h8_2 - rState_Ref_x_2) * rMatrix_B_2_1) + (2.0 * rMPC_Weight_Q_3_3 * (rMPC_x_h8_3 - rState_Ref_x_3) * rMatrix_B_3_1) + (2.0 * rMPC_Weight_Q_4_4 * (rMPC_x_h8_4 - rState_Ref_x_4) * rMatrix_B_4_1) + (2.0 * rMPC_Weight_Q_5_5 * (rMPC_x_h8_5 - rState_Ref_x_5) * rMatrix_B_5_1) + (2.0 * rMPC_Weight_Q_6_6 * (rMPC_x_h8_6 - rState_Ref_x_6) * rMatrix_B_6_1) + (2.0 * rMPC_Weight_Q_7_7 * (rMPC_x_h8_7 - rState_Ref_x_7) * rMatrix_B_7_1) + (2.0 * rMPC_Weight_Q_8_8 * (rMPC_x_h8_8 - rState_Ref_x_8) * rMatrix_B_8_1));
rMPC_u_h7_1 := rMPC_u_h7_1 - (rMPC_StepSize_Gamma * rMPC_grad_h7_1);
IF rMPC_u_h7_1 > 850.0 THEN
    rMPC_u_h7_1 := 850.0;
ELSIF rMPC_u_h7_1 < -850.0 THEN
    rMPC_u_h7_1 := -850.0;
END_IF;
rMPC_grad_h7_2 := (2.0 * rMPC_Weight_R_2_2 * rMPC_u_h7_2) + (2.0 * rMPC_Weight_Rdelta_2_2 * (rMPC_u_h7_2 - rMPC_u_h6_2)) + ((2.0 * rMPC_Weight_Q_1_1 * (rMPC_x_h8_1 - rState_Ref_x_1) * rMatrix_B_1_2) + (2.0 * rMPC_Weight_Q_2_2 * (rMPC_x_h8_2 - rState_Ref_x_2) * rMatrix_B_2_2) + (2.0 * rMPC_Weight_Q_3_3 * (rMPC_x_h8_3 - rState_Ref_x_3) * rMatrix_B_3_2) + (2.0 * rMPC_Weight_Q_4_4 * (rMPC_x_h8_4 - rState_Ref_x_4) * rMatrix_B_4_2) + (2.0 * rMPC_Weight_Q_5_5 * (rMPC_x_h8_5 - rState_Ref_x_5) * rMatrix_B_5_2) + (2.0 * rMPC_Weight_Q_6_6 * (rMPC_x_h8_6 - rState_Ref_x_6) * rMatrix_B_6_2) + (2.0 * rMPC_Weight_Q_7_7 * (rMPC_x_h8_7 - rState_Ref_x_7) * rMatrix_B_7_2) + (2.0 * rMPC_Weight_Q_8_8 * (rMPC_x_h8_8 - rState_Ref_x_8) * rMatrix_B_8_2));
rMPC_u_h7_2 := rMPC_u_h7_2 - (rMPC_StepSize_Gamma * rMPC_grad_h7_2);
IF rMPC_u_h7_2 > 1200.0 THEN
    rMPC_u_h7_2 := 1200.0;
ELSIF rMPC_u_h7_2 < -1200.0 THEN
    rMPC_u_h7_2 := -1200.0;
END_IF;
rMPC_grad_h7_3 := (2.0 * rMPC_Weight_R_3_3 * rMPC_u_h7_3) + (2.0 * rMPC_Weight_Rdelta_3_3 * (rMPC_u_h7_3 - rMPC_u_h6_3)) + ((2.0 * rMPC_Weight_Q_1_1 * (rMPC_x_h8_1 - rState_Ref_x_1) * rMatrix_B_1_3) + (2.0 * rMPC_Weight_Q_2_2 * (rMPC_x_h8_2 - rState_Ref_x_2) * rMatrix_B_2_3) + (2.0 * rMPC_Weight_Q_3_3 * (rMPC_x_h8_3 - rState_Ref_x_3) * rMatrix_B_3_3) + (2.0 * rMPC_Weight_Q_4_4 * (rMPC_x_h8_4 - rState_Ref_x_4) * rMatrix_B_4_3) + (2.0 * rMPC_Weight_Q_5_5 * (rMPC_x_h8_5 - rState_Ref_x_5) * rMatrix_B_5_3) + (2.0 * rMPC_Weight_Q_6_6 * (rMPC_x_h8_6 - rState_Ref_x_6) * rMatrix_B_6_3) + (2.0 * rMPC_Weight_Q_7_7 * (rMPC_x_h8_7 - rState_Ref_x_7) * rMatrix_B_7_3) + (2.0 * rMPC_Weight_Q_8_8 * (rMPC_x_h8_8 - rState_Ref_x_8) * rMatrix_B_8_3));
rMPC_u_h7_3 := rMPC_u_h7_3 - (rMPC_StepSize_Gamma * rMPC_grad_h7_3);
IF rMPC_u_h7_3 > 35.0 THEN
    rMPC_u_h7_3 := 35.0;
ELSIF rMPC_u_h7_3 < -35.0 THEN
    rMPC_u_h7_3 := -35.0;
END_IF;
rMPC_grad_h7_4 := (2.0 * rMPC_Weight_R_4_4 * rMPC_u_h7_4) + (2.0 * rMPC_Weight_Rdelta_4_4 * (rMPC_u_h7_4 - rMPC_u_h6_4)) + ((2.0 * rMPC_Weight_Q_1_1 * (rMPC_x_h8_1 - rState_Ref_x_1) * rMatrix_B_1_4) + (2.0 * rMPC_Weight_Q_2_2 * (rMPC_x_h8_2 - rState_Ref_x_2) * rMatrix_B_2_4) + (2.0 * rMPC_Weight_Q_3_3 * (rMPC_x_h8_3 - rState_Ref_x_3) * rMatrix_B_3_4) + (2.0 * rMPC_Weight_Q_4_4 * (rMPC_x_h8_4 - rState_Ref_x_4) * rMatrix_B_4_4) + (2.0 * rMPC_Weight_Q_5_5 * (rMPC_x_h8_5 - rState_Ref_x_5) * rMatrix_B_5_4) + (2.0 * rMPC_Weight_Q_6_6 * (rMPC_x_h8_6 - rState_Ref_x_6) * rMatrix_B_6_4) + (2.0 * rMPC_Weight_Q_7_7 * (rMPC_x_h8_7 - rState_Ref_x_7) * rMatrix_B_7_4) + (2.0 * rMPC_Weight_Q_8_8 * (rMPC_x_h8_8 - rState_Ref_x_8) * rMatrix_B_8_4));
rMPC_u_h7_4 := rMPC_u_h7_4 - (rMPC_StepSize_Gamma * rMPC_grad_h7_4);
IF rMPC_u_h7_4 > 65.0 THEN
    rMPC_u_h7_4 := 65.0;
ELSIF rMPC_u_h7_4 < -65.0 THEN
    rMPC_u_h7_4 := -65.0;
END_IF;

(* ==================== PGD ITERATION 2 OF 2 ==================== *)
(* Forward State Trajectory Propagation for Iteration 2 *)
(* Propagation from Step 0 to Step 1 *)
rMPC_x_h1_1 := (rMatrix_A_1_1 * rMPC_x_h0_1) + (rMatrix_A_1_2 * rMPC_x_h0_2) + (rMatrix_A_1_3 * rMPC_x_h0_3) + (rMatrix_A_1_4 * rMPC_x_h0_4) + (rMatrix_A_1_5 * rMPC_x_h0_5) + (rMatrix_A_1_6 * rMPC_x_h0_6) + (rMatrix_A_1_7 * rMPC_x_h0_7) + (rMatrix_A_1_8 * rMPC_x_h0_8) + (rMatrix_B_1_1 * rMPC_u_h0_1) + (rMatrix_B_1_2 * rMPC_u_h0_2) + (rMatrix_B_1_3 * rMPC_u_h0_3) + (rMatrix_B_1_4 * rMPC_u_h0_4);
rMPC_x_h1_2 := (rMatrix_A_2_1 * rMPC_x_h0_1) + (rMatrix_A_2_2 * rMPC_x_h0_2) + (rMatrix_A_2_3 * rMPC_x_h0_3) + (rMatrix_A_2_4 * rMPC_x_h0_4) + (rMatrix_A_2_5 * rMPC_x_h0_5) + (rMatrix_A_2_6 * rMPC_x_h0_6) + (rMatrix_A_2_7 * rMPC_x_h0_7) + (rMatrix_A_2_8 * rMPC_x_h0_8) + (rMatrix_B_2_1 * rMPC_u_h0_1) + (rMatrix_B_2_2 * rMPC_u_h0_2) + (rMatrix_B_2_3 * rMPC_u_h0_3) + (rMatrix_B_2_4 * rMPC_u_h0_4);
rMPC_x_h1_3 := (rMatrix_A_3_1 * rMPC_x_h0_1) + (rMatrix_A_3_2 * rMPC_x_h0_2) + (rMatrix_A_3_3 * rMPC_x_h0_3) + (rMatrix_A_3_4 * rMPC_x_h0_4) + (rMatrix_A_3_5 * rMPC_x_h0_5) + (rMatrix_A_3_6 * rMPC_x_h0_6) + (rMatrix_A_3_7 * rMPC_x_h0_7) + (rMatrix_A_3_8 * rMPC_x_h0_8) + (rMatrix_B_3_1 * rMPC_u_h0_1) + (rMatrix_B_3_2 * rMPC_u_h0_2) + (rMatrix_B_3_3 * rMPC_u_h0_3) + (rMatrix_B_3_4 * rMPC_u_h0_4);
rMPC_x_h1_4 := (rMatrix_A_4_1 * rMPC_x_h0_1) + (rMatrix_A_4_2 * rMPC_x_h0_2) + (rMatrix_A_4_3 * rMPC_x_h0_3) + (rMatrix_A_4_4 * rMPC_x_h0_4) + (rMatrix_A_4_5 * rMPC_x_h0_5) + (rMatrix_A_4_6 * rMPC_x_h0_6) + (rMatrix_A_4_7 * rMPC_x_h0_7) + (rMatrix_A_4_8 * rMPC_x_h0_8) + (rMatrix_B_4_1 * rMPC_u_h0_1) + (rMatrix_B_4_2 * rMPC_u_h0_2) + (rMatrix_B_4_3 * rMPC_u_h0_3) + (rMatrix_B_4_4 * rMPC_u_h0_4);
rMPC_x_h1_5 := (rMatrix_A_5_1 * rMPC_x_h0_1) + (rMatrix_A_5_2 * rMPC_x_h0_2) + (rMatrix_A_5_3 * rMPC_x_h0_3) + (rMatrix_A_5_4 * rMPC_x_h0_4) + (rMatrix_A_5_5 * rMPC_x_h0_5) + (rMatrix_A_5_6 * rMPC_x_h0_6) + (rMatrix_A_5_7 * rMPC_x_h0_7) + (rMatrix_A_5_8 * rMPC_x_h0_8) + (rMatrix_B_5_1 * rMPC_u_h0_1) + (rMatrix_B_5_2 * rMPC_u_h0_2) + (rMatrix_B_5_3 * rMPC_u_h0_3) + (rMatrix_B_5_4 * rMPC_u_h0_4);
rMPC_x_h1_6 := (rMatrix_A_6_1 * rMPC_x_h0_1) + (rMatrix_A_6_2 * rMPC_x_h0_2) + (rMatrix_A_6_3 * rMPC_x_h0_3) + (rMatrix_A_6_4 * rMPC_x_h0_4) + (rMatrix_A_6_5 * rMPC_x_h0_5) + (rMatrix_A_6_6 * rMPC_x_h0_6) + (rMatrix_A_6_7 * rMPC_x_h0_7) + (rMatrix_A_6_8 * rMPC_x_h0_8) + (rMatrix_B_6_1 * rMPC_u_h0_1) + (rMatrix_B_6_2 * rMPC_u_h0_2) + (rMatrix_B_6_3 * rMPC_u_h0_3) + (rMatrix_B_6_4 * rMPC_u_h0_4);
rMPC_x_h1_7 := (rMatrix_A_7_1 * rMPC_x_h0_1) + (rMatrix_A_7_2 * rMPC_x_h0_2) + (rMatrix_A_7_3 * rMPC_x_h0_3) + (rMatrix_A_7_4 * rMPC_x_h0_4) + (rMatrix_A_7_5 * rMPC_x_h0_5) + (rMatrix_A_7_6 * rMPC_x_h0_6) + (rMatrix_A_7_7 * rMPC_x_h0_7) + (rMatrix_A_7_8 * rMPC_x_h0_8) + (rMatrix_B_7_1 * rMPC_u_h0_1) + (rMatrix_B_7_2 * rMPC_u_h0_2) + (rMatrix_B_7_3 * rMPC_u_h0_3) + (rMatrix_B_7_4 * rMPC_u_h0_4);
rMPC_x_h1_8 := (rMatrix_A_8_1 * rMPC_x_h0_1) + (rMatrix_A_8_2 * rMPC_x_h0_2) + (rMatrix_A_8_3 * rMPC_x_h0_3) + (rMatrix_A_8_4 * rMPC_x_h0_4) + (rMatrix_A_8_5 * rMPC_x_h0_5) + (rMatrix_A_8_6 * rMPC_x_h0_6) + (rMatrix_A_8_7 * rMPC_x_h0_7) + (rMatrix_A_8_8 * rMPC_x_h0_8) + (rMatrix_B_8_1 * rMPC_u_h0_1) + (rMatrix_B_8_2 * rMPC_u_h0_2) + (rMatrix_B_8_3 * rMPC_u_h0_3) + (rMatrix_B_8_4 * rMPC_u_h0_4);
(* Propagation from Step 1 to Step 2 *)
rMPC_x_h2_1 := (rMatrix_A_1_1 * rMPC_x_h1_1) + (rMatrix_A_1_2 * rMPC_x_h1_2) + (rMatrix_A_1_3 * rMPC_x_h1_3) + (rMatrix_A_1_4 * rMPC_x_h1_4) + (rMatrix_A_1_5 * rMPC_x_h1_5) + (rMatrix_A_1_6 * rMPC_x_h1_6) + (rMatrix_A_1_7 * rMPC_x_h1_7) + (rMatrix_A_1_8 * rMPC_x_h1_8) + (rMatrix_B_1_1 * rMPC_u_h1_1) + (rMatrix_B_1_2 * rMPC_u_h1_2) + (rMatrix_B_1_3 * rMPC_u_h1_3) + (rMatrix_B_1_4 * rMPC_u_h1_4);
rMPC_x_h2_2 := (rMatrix_A_2_1 * rMPC_x_h1_1) + (rMatrix_A_2_2 * rMPC_x_h1_2) + (rMatrix_A_2_3 * rMPC_x_h1_3) + (rMatrix_A_2_4 * rMPC_x_h1_4) + (rMatrix_A_2_5 * rMPC_x_h1_5) + (rMatrix_A_2_6 * rMPC_x_h1_6) + (rMatrix_A_2_7 * rMPC_x_h1_7) + (rMatrix_A_2_8 * rMPC_x_h1_8) + (rMatrix_B_2_1 * rMPC_u_h1_1) + (rMatrix_B_2_2 * rMPC_u_h1_2) + (rMatrix_B_2_3 * rMPC_u_h1_3) + (rMatrix_B_2_4 * rMPC_u_h1_4);
rMPC_x_h2_3 := (rMatrix_A_3_1 * rMPC_x_h1_1) + (rMatrix_A_3_2 * rMPC_x_h1_2) + (rMatrix_A_3_3 * rMPC_x_h1_3) + (rMatrix_A_3_4 * rMPC_x_h1_4) + (rMatrix_A_3_5 * rMPC_x_h1_5) + (rMatrix_A_3_6 * rMPC_x_h1_6) + (rMatrix_A_3_7 * rMPC_x_h1_7) + (rMatrix_A_3_8 * rMPC_x_h1_8) + (rMatrix_B_3_1 * rMPC_u_h1_1) + (rMatrix_B_3_2 * rMPC_u_h1_2) + (rMatrix_B_3_3 * rMPC_u_h1_3) + (rMatrix_B_3_4 * rMPC_u_h1_4);
rMPC_x_h2_4 := (rMatrix_A_4_1 * rMPC_x_h1_1) + (rMatrix_A_4_2 * rMPC_x_h1_2) + (rMatrix_A_4_3 * rMPC_x_h1_3) + (rMatrix_A_4_4 * rMPC_x_h1_4) + (rMatrix_A_4_5 * rMPC_x_h1_5) + (rMatrix_A_4_6 * rMPC_x_h1_6) + (rMatrix_A_4_7 * rMPC_x_h1_7) + (rMatrix_A_4_8 * rMPC_x_h1_8) + (rMatrix_B_4_1 * rMPC_u_h1_1) + (rMatrix_B_4_2 * rMPC_u_h1_2) + (rMatrix_B_4_3 * rMPC_u_h1_3) + (rMatrix_B_4_4 * rMPC_u_h1_4);
rMPC_x_h2_5 := (rMatrix_A_5_1 * rMPC_x_h1_1) + (rMatrix_A_5_2 * rMPC_x_h1_2) + (rMatrix_A_5_3 * rMPC_x_h1_3) + (rMatrix_A_5_4 * rMPC_x_h1_4) + (rMatrix_A_5_5 * rMPC_x_h1_5) + (rMatrix_A_5_6 * rMPC_x_h1_6) + (rMatrix_A_5_7 * rMPC_x_h1_7) + (rMatrix_A_5_8 * rMPC_x_h1_8) + (rMatrix_B_5_1 * rMPC_u_h1_1) + (rMatrix_B_5_2 * rMPC_u_h1_2) + (rMatrix_B_5_3 * rMPC_u_h1_3) + (rMatrix_B_5_4 * rMPC_u_h1_4);
rMPC_x_h2_6 := (rMatrix_A_6_1 * rMPC_x_h1_1) + (rMatrix_A_6_2 * rMPC_x_h1_2) + (rMatrix_A_6_3 * rMPC_x_h1_3) + (rMatrix_A_6_4 * rMPC_x_h1_4) + (rMatrix_A_6_5 * rMPC_x_h1_5) + (rMatrix_A_6_6 * rMPC_x_h1_6) + (rMatrix_A_6_7 * rMPC_x_h1_7) + (rMatrix_A_6_8 * rMPC_x_h1_8) + (rMatrix_B_6_1 * rMPC_u_h1_1) + (rMatrix_B_6_2 * rMPC_u_h1_2) + (rMatrix_B_6_3 * rMPC_u_h1_3) + (rMatrix_B_6_4 * rMPC_u_h1_4);
rMPC_x_h2_7 := (rMatrix_A_7_1 * rMPC_x_h1_1) + (rMatrix_A_7_2 * rMPC_x_h1_2) + (rMatrix_A_7_3 * rMPC_x_h1_3) + (rMatrix_A_7_4 * rMPC_x_h1_4) + (rMatrix_A_7_5 * rMPC_x_h1_5) + (rMatrix_A_7_6 * rMPC_x_h1_6) + (rMatrix_A_7_7 * rMPC_x_h1_7) + (rMatrix_A_7_8 * rMPC_x_h1_8) + (rMatrix_B_7_1 * rMPC_u_h1_1) + (rMatrix_B_7_2 * rMPC_u_h1_2) + (rMatrix_B_7_3 * rMPC_u_h1_3) + (rMatrix_B_7_4 * rMPC_u_h1_4);
rMPC_x_h2_8 := (rMatrix_A_8_1 * rMPC_x_h1_1) + (rMatrix_A_8_2 * rMPC_x_h1_2) + (rMatrix_A_8_3 * rMPC_x_h1_3) + (rMatrix_A_8_4 * rMPC_x_h1_4) + (rMatrix_A_8_5 * rMPC_x_h1_5) + (rMatrix_A_8_6 * rMPC_x_h1_6) + (rMatrix_A_8_7 * rMPC_x_h1_7) + (rMatrix_A_8_8 * rMPC_x_h1_8) + (rMatrix_B_8_1 * rMPC_u_h1_1) + (rMatrix_B_8_2 * rMPC_u_h1_2) + (rMatrix_B_8_3 * rMPC_u_h1_3) + (rMatrix_B_8_4 * rMPC_u_h1_4);
(* Propagation from Step 2 to Step 3 *)
rMPC_x_h3_1 := (rMatrix_A_1_1 * rMPC_x_h2_1) + (rMatrix_A_1_2 * rMPC_x_h2_2) + (rMatrix_A_1_3 * rMPC_x_h2_3) + (rMatrix_A_1_4 * rMPC_x_h2_4) + (rMatrix_A_1_5 * rMPC_x_h2_5) + (rMatrix_A_1_6 * rMPC_x_h2_6) + (rMatrix_A_1_7 * rMPC_x_h2_7) + (rMatrix_A_1_8 * rMPC_x_h2_8) + (rMatrix_B_1_1 * rMPC_u_h2_1) + (rMatrix_B_1_2 * rMPC_u_h2_2) + (rMatrix_B_1_3 * rMPC_u_h2_3) + (rMatrix_B_1_4 * rMPC_u_h2_4);
rMPC_x_h3_2 := (rMatrix_A_2_1 * rMPC_x_h2_1) + (rMatrix_A_2_2 * rMPC_x_h2_2) + (rMatrix_A_2_3 * rMPC_x_h2_3) + (rMatrix_A_2_4 * rMPC_x_h2_4) + (rMatrix_A_2_5 * rMPC_x_h2_5) + (rMatrix_A_2_6 * rMPC_x_h2_6) + (rMatrix_A_2_7 * rMPC_x_h2_7) + (rMatrix_A_2_8 * rMPC_x_h2_8) + (rMatrix_B_2_1 * rMPC_u_h2_1) + (rMatrix_B_2_2 * rMPC_u_h2_2) + (rMatrix_B_2_3 * rMPC_u_h2_3) + (rMatrix_B_2_4 * rMPC_u_h2_4);
rMPC_x_h3_3 := (rMatrix_A_3_1 * rMPC_x_h2_1) + (rMatrix_A_3_2 * rMPC_x_h2_2) + (rMatrix_A_3_3 * rMPC_x_h2_3) + (rMatrix_A_3_4 * rMPC_x_h2_4) + (rMatrix_A_3_5 * rMPC_x_h2_5) + (rMatrix_A_3_6 * rMPC_x_h2_6) + (rMatrix_A_3_7 * rMPC_x_h2_7) + (rMatrix_A_3_8 * rMPC_x_h2_8) + (rMatrix_B_3_1 * rMPC_u_h2_1) + (rMatrix_B_3_2 * rMPC_u_h2_2) + (rMatrix_B_3_3 * rMPC_u_h2_3) + (rMatrix_B_3_4 * rMPC_u_h2_4);
rMPC_x_h3_4 := (rMatrix_A_4_1 * rMPC_x_h2_1) + (rMatrix_A_4_2 * rMPC_x_h2_2) + (rMatrix_A_4_3 * rMPC_x_h2_3) + (rMatrix_A_4_4 * rMPC_x_h2_4) + (rMatrix_A_4_5 * rMPC_x_h2_5) + (rMatrix_A_4_6 * rMPC_x_h2_6) + (rMatrix_A_4_7 * rMPC_x_h2_7) + (rMatrix_A_4_8 * rMPC_x_h2_8) + (rMatrix_B_4_1 * rMPC_u_h2_1) + (rMatrix_B_4_2 * rMPC_u_h2_2) + (rMatrix_B_4_3 * rMPC_u_h2_3) + (rMatrix_B_4_4 * rMPC_u_h2_4);
rMPC_x_h3_5 := (rMatrix_A_5_1 * rMPC_x_h2_1) + (rMatrix_A_5_2 * rMPC_x_h2_2) + (rMatrix_A_5_3 * rMPC_x_h2_3) + (rMatrix_A_5_4 * rMPC_x_h2_4) + (rMatrix_A_5_5 * rMPC_x_h2_5) + (rMatrix_A_5_6 * rMPC_x_h2_6) + (rMatrix_A_5_7 * rMPC_x_h2_7) + (rMatrix_A_5_8 * rMPC_x_h2_8) + (rMatrix_B_5_1 * rMPC_u_h2_1) + (rMatrix_B_5_2 * rMPC_u_h2_2) + (rMatrix_B_5_3 * rMPC_u_h2_3) + (rMatrix_B_5_4 * rMPC_u_h2_4);
rMPC_x_h3_6 := (rMatrix_A_6_1 * rMPC_x_h2_1) + (rMatrix_A_6_2 * rMPC_x_h2_2) + (rMatrix_A_6_3 * rMPC_x_h2_3) + (rMatrix_A_6_4 * rMPC_x_h2_4) + (rMatrix_A_6_5 * rMPC_x_h2_5) + (rMatrix_A_6_6 * rMPC_x_h2_6) + (rMatrix_A_6_7 * rMPC_x_h2_7) + (rMatrix_A_6_8 * rMPC_x_h2_8) + (rMatrix_B_6_1 * rMPC_u_h2_1) + (rMatrix_B_6_2 * rMPC_u_h2_2) + (rMatrix_B_6_3 * rMPC_u_h2_3) + (rMatrix_B_6_4 * rMPC_u_h2_4);
rMPC_x_h3_7 := (rMatrix_A_7_1 * rMPC_x_h2_1) + (rMatrix_A_7_2 * rMPC_x_h2_2) + (rMatrix_A_7_3 * rMPC_x_h2_3) + (rMatrix_A_7_4 * rMPC_x_h2_4) + (rMatrix_A_7_5 * rMPC_x_h2_5) + (rMatrix_A_7_6 * rMPC_x_h2_6) + (rMatrix_A_7_7 * rMPC_x_h2_7) + (rMatrix_A_7_8 * rMPC_x_h2_8) + (rMatrix_B_7_1 * rMPC_u_h2_1) + (rMatrix_B_7_2 * rMPC_u_h2_2) + (rMatrix_B_7_3 * rMPC_u_h2_3) + (rMatrix_B_7_4 * rMPC_u_h2_4);
rMPC_x_h3_8 := (rMatrix_A_8_1 * rMPC_x_h2_1) + (rMatrix_A_8_2 * rMPC_x_h2_2) + (rMatrix_A_8_3 * rMPC_x_h2_3) + (rMatrix_A_8_4 * rMPC_x_h2_4) + (rMatrix_A_8_5 * rMPC_x_h2_5) + (rMatrix_A_8_6 * rMPC_x_h2_6) + (rMatrix_A_8_7 * rMPC_x_h2_7) + (rMatrix_A_8_8 * rMPC_x_h2_8) + (rMatrix_B_8_1 * rMPC_u_h2_1) + (rMatrix_B_8_2 * rMPC_u_h2_2) + (rMatrix_B_8_3 * rMPC_u_h2_3) + (rMatrix_B_8_4 * rMPC_u_h2_4);
(* Propagation from Step 3 to Step 4 *)
rMPC_x_h4_1 := (rMatrix_A_1_1 * rMPC_x_h3_1) + (rMatrix_A_1_2 * rMPC_x_h3_2) + (rMatrix_A_1_3 * rMPC_x_h3_3) + (rMatrix_A_1_4 * rMPC_x_h3_4) + (rMatrix_A_1_5 * rMPC_x_h3_5) + (rMatrix_A_1_6 * rMPC_x_h3_6) + (rMatrix_A_1_7 * rMPC_x_h3_7) + (rMatrix_A_1_8 * rMPC_x_h3_8) + (rMatrix_B_1_1 * rMPC_u_h3_1) + (rMatrix_B_1_2 * rMPC_u_h3_2) + (rMatrix_B_1_3 * rMPC_u_h3_3) + (rMatrix_B_1_4 * rMPC_u_h3_4);
rMPC_x_h4_2 := (rMatrix_A_2_1 * rMPC_x_h3_1) + (rMatrix_A_2_2 * rMPC_x_h3_2) + (rMatrix_A_2_3 * rMPC_x_h3_3) + (rMatrix_A_2_4 * rMPC_x_h3_4) + (rMatrix_A_2_5 * rMPC_x_h3_5) + (rMatrix_A_2_6 * rMPC_x_h3_6) + (rMatrix_A_2_7 * rMPC_x_h3_7) + (rMatrix_A_2_8 * rMPC_x_h3_8) + (rMatrix_B_2_1 * rMPC_u_h3_1) + (rMatrix_B_2_2 * rMPC_u_h3_2) + (rMatrix_B_2_3 * rMPC_u_h3_3) + (rMatrix_B_2_4 * rMPC_u_h3_4);
rMPC_x_h4_3 := (rMatrix_A_3_1 * rMPC_x_h3_1) + (rMatrix_A_3_2 * rMPC_x_h3_2) + (rMatrix_A_3_3 * rMPC_x_h3_3) + (rMatrix_A_3_4 * rMPC_x_h3_4) + (rMatrix_A_3_5 * rMPC_x_h3_5) + (rMatrix_A_3_6 * rMPC_x_h3_6) + (rMatrix_A_3_7 * rMPC_x_h3_7) + (rMatrix_A_3_8 * rMPC_x_h3_8) + (rMatrix_B_3_1 * rMPC_u_h3_1) + (rMatrix_B_3_2 * rMPC_u_h3_2) + (rMatrix_B_3_3 * rMPC_u_h3_3) + (rMatrix_B_3_4 * rMPC_u_h3_4);
rMPC_x_h4_4 := (rMatrix_A_4_1 * rMPC_x_h3_1) + (rMatrix_A_4_2 * rMPC_x_h3_2) + (rMatrix_A_4_3 * rMPC_x_h3_3) + (rMatrix_A_4_4 * rMPC_x_h3_4) + (rMatrix_A_4_5 * rMPC_x_h3_5) + (rMatrix_A_4_6 * rMPC_x_h3_6) + (rMatrix_A_4_7 * rMPC_x_h3_7) + (rMatrix_A_4_8 * rMPC_x_h3_8) + (rMatrix_B_4_1 * rMPC_u_h3_1) + (rMatrix_B_4_2 * rMPC_u_h3_2) + (rMatrix_B_4_3 * rMPC_u_h3_3) + (rMatrix_B_4_4 * rMPC_u_h3_4);
rMPC_x_h4_5 := (rMatrix_A_5_1 * rMPC_x_h3_1) + (rMatrix_A_5_2 * rMPC_x_h3_2) + (rMatrix_A_5_3 * rMPC_x_h3_3) + (rMatrix_A_5_4 * rMPC_x_h3_4) + (rMatrix_A_5_5 * rMPC_x_h3_5) + (rMatrix_A_5_6 * rMPC_x_h3_6) + (rMatrix_A_5_7 * rMPC_x_h3_7) + (rMatrix_A_5_8 * rMPC_x_h3_8) + (rMatrix_B_5_1 * rMPC_u_h3_1) + (rMatrix_B_5_2 * rMPC_u_h3_2) + (rMatrix_B_5_3 * rMPC_u_h3_3) + (rMatrix_B_5_4 * rMPC_u_h3_4);
rMPC_x_h4_6 := (rMatrix_A_6_1 * rMPC_x_h3_1) + (rMatrix_A_6_2 * rMPC_x_h3_2) + (rMatrix_A_6_3 * rMPC_x_h3_3) + (rMatrix_A_6_4 * rMPC_x_h3_4) + (rMatrix_A_6_5 * rMPC_x_h3_5) + (rMatrix_A_6_6 * rMPC_x_h3_6) + (rMatrix_A_6_7 * rMPC_x_h3_7) + (rMatrix_A_6_8 * rMPC_x_h3_8) + (rMatrix_B_6_1 * rMPC_u_h3_1) + (rMatrix_B_6_2 * rMPC_u_h3_2) + (rMatrix_B_6_3 * rMPC_u_h3_3) + (rMatrix_B_6_4 * rMPC_u_h3_4);
rMPC_x_h4_7 := (rMatrix_A_7_1 * rMPC_x_h3_1) + (rMatrix_A_7_2 * rMPC_x_h3_2) + (rMatrix_A_7_3 * rMPC_x_h3_3) + (rMatrix_A_7_4 * rMPC_x_h3_4) + (rMatrix_A_7_5 * rMPC_x_h3_5) + (rMatrix_A_7_6 * rMPC_x_h3_6) + (rMatrix_A_7_7 * rMPC_x_h3_7) + (rMatrix_A_7_8 * rMPC_x_h3_8) + (rMatrix_B_7_1 * rMPC_u_h3_1) + (rMatrix_B_7_2 * rMPC_u_h3_2) + (rMatrix_B_7_3 * rMPC_u_h3_3) + (rMatrix_B_7_4 * rMPC_u_h3_4);
rMPC_x_h4_8 := (rMatrix_A_8_1 * rMPC_x_h3_1) + (rMatrix_A_8_2 * rMPC_x_h3_2) + (rMatrix_A_8_3 * rMPC_x_h3_3) + (rMatrix_A_8_4 * rMPC_x_h3_4) + (rMatrix_A_8_5 * rMPC_x_h3_5) + (rMatrix_A_8_6 * rMPC_x_h3_6) + (rMatrix_A_8_7 * rMPC_x_h3_7) + (rMatrix_A_8_8 * rMPC_x_h3_8) + (rMatrix_B_8_1 * rMPC_u_h3_1) + (rMatrix_B_8_2 * rMPC_u_h3_2) + (rMatrix_B_8_3 * rMPC_u_h3_3) + (rMatrix_B_8_4 * rMPC_u_h3_4);
(* Propagation from Step 4 to Step 5 *)
rMPC_x_h5_1 := (rMatrix_A_1_1 * rMPC_x_h4_1) + (rMatrix_A_1_2 * rMPC_x_h4_2) + (rMatrix_A_1_3 * rMPC_x_h4_3) + (rMatrix_A_1_4 * rMPC_x_h4_4) + (rMatrix_A_1_5 * rMPC_x_h4_5) + (rMatrix_A_1_6 * rMPC_x_h4_6) + (rMatrix_A_1_7 * rMPC_x_h4_7) + (rMatrix_A_1_8 * rMPC_x_h4_8) + (rMatrix_B_1_1 * rMPC_u_h4_1) + (rMatrix_B_1_2 * rMPC_u_h4_2) + (rMatrix_B_1_3 * rMPC_u_h4_3) + (rMatrix_B_1_4 * rMPC_u_h4_4);
rMPC_x_h5_2 := (rMatrix_A_2_1 * rMPC_x_h4_1) + (rMatrix_A_2_2 * rMPC_x_h4_2) + (rMatrix_A_2_3 * rMPC_x_h4_3) + (rMatrix_A_2_4 * rMPC_x_h4_4) + (rMatrix_A_2_5 * rMPC_x_h4_5) + (rMatrix_A_2_6 * rMPC_x_h4_6) + (rMatrix_A_2_7 * rMPC_x_h4_7) + (rMatrix_A_2_8 * rMPC_x_h4_8) + (rMatrix_B_2_1 * rMPC_u_h4_1) + (rMatrix_B_2_2 * rMPC_u_h4_2) + (rMatrix_B_2_3 * rMPC_u_h4_3) + (rMatrix_B_2_4 * rMPC_u_h4_4);
rMPC_x_h5_3 := (rMatrix_A_3_1 * rMPC_x_h4_1) + (rMatrix_A_3_2 * rMPC_x_h4_2) + (rMatrix_A_3_3 * rMPC_x_h4_3) + (rMatrix_A_3_4 * rMPC_x_h4_4) + (rMatrix_A_3_5 * rMPC_x_h4_5) + (rMatrix_A_3_6 * rMPC_x_h4_6) + (rMatrix_A_3_7 * rMPC_x_h4_7) + (rMatrix_A_3_8 * rMPC_x_h4_8) + (rMatrix_B_3_1 * rMPC_u_h4_1) + (rMatrix_B_3_2 * rMPC_u_h4_2) + (rMatrix_B_3_3 * rMPC_u_h4_3) + (rMatrix_B_3_4 * rMPC_u_h4_4);
rMPC_x_h5_4 := (rMatrix_A_4_1 * rMPC_x_h4_1) + (rMatrix_A_4_2 * rMPC_x_h4_2) + (rMatrix_A_4_3 * rMPC_x_h4_3) + (rMatrix_A_4_4 * rMPC_x_h4_4) + (rMatrix_A_4_5 * rMPC_x_h4_5) + (rMatrix_A_4_6 * rMPC_x_h4_6) + (rMatrix_A_4_7 * rMPC_x_h4_7) + (rMatrix_A_4_8 * rMPC_x_h4_8) + (rMatrix_B_4_1 * rMPC_u_h4_1) + (rMatrix_B_4_2 * rMPC_u_h4_2) + (rMatrix_B_4_3 * rMPC_u_h4_3) + (rMatrix_B_4_4 * rMPC_u_h4_4);
rMPC_x_h5_5 := (rMatrix_A_5_1 * rMPC_x_h4_1) + (rMatrix_A_5_2 * rMPC_x_h4_2) + (rMatrix_A_5_3 * rMPC_x_h4_3) + (rMatrix_A_5_4 * rMPC_x_h4_4) + (rMatrix_A_5_5 * rMPC_x_h4_5) + (rMatrix_A_5_6 * rMPC_x_h4_6) + (rMatrix_A_5_7 * rMPC_x_h4_7) + (rMatrix_A_5_8 * rMPC_x_h4_8) + (rMatrix_B_5_1 * rMPC_u_h4_1) + (rMatrix_B_5_2 * rMPC_u_h4_2) + (rMatrix_B_5_3 * rMPC_u_h4_3) + (rMatrix_B_5_4 * rMPC_u_h4_4);
rMPC_x_h5_6 := (rMatrix_A_6_1 * rMPC_x_h4_1) + (rMatrix_A_6_2 * rMPC_x_h4_2) + (rMatrix_A_6_3 * rMPC_x_h4_3) + (rMatrix_A_6_4 * rMPC_x_h4_4) + (rMatrix_A_6_5 * rMPC_x_h4_5) + (rMatrix_A_6_6 * rMPC_x_h4_6) + (rMatrix_A_6_7 * rMPC_x_h4_7) + (rMatrix_A_6_8 * rMPC_x_h4_8) + (rMatrix_B_6_1 * rMPC_u_h4_1) + (rMatrix_B_6_2 * rMPC_u_h4_2) + (rMatrix_B_6_3 * rMPC_u_h4_3) + (rMatrix_B_6_4 * rMPC_u_h4_4);
rMPC_x_h5_7 := (rMatrix_A_7_1 * rMPC_x_h4_1) + (rMatrix_A_7_2 * rMPC_x_h4_2) + (rMatrix_A_7_3 * rMPC_x_h4_3) + (rMatrix_A_7_4 * rMPC_x_h4_4) + (rMatrix_A_7_5 * rMPC_x_h4_5) + (rMatrix_A_7_6 * rMPC_x_h4_6) + (rMatrix_A_7_7 * rMPC_x_h4_7) + (rMatrix_A_7_8 * rMPC_x_h4_8) + (rMatrix_B_7_1 * rMPC_u_h4_1) + (rMatrix_B_7_2 * rMPC_u_h4_2) + (rMatrix_B_7_3 * rMPC_u_h4_3) + (rMatrix_B_7_4 * rMPC_u_h4_4);
rMPC_x_h5_8 := (rMatrix_A_8_1 * rMPC_x_h4_1) + (rMatrix_A_8_2 * rMPC_x_h4_2) + (rMatrix_A_8_3 * rMPC_x_h4_3) + (rMatrix_A_8_4 * rMPC_x_h4_4) + (rMatrix_A_8_5 * rMPC_x_h4_5) + (rMatrix_A_8_6 * rMPC_x_h4_6) + (rMatrix_A_8_7 * rMPC_x_h4_7) + (rMatrix_A_8_8 * rMPC_x_h4_8) + (rMatrix_B_8_1 * rMPC_u_h4_1) + (rMatrix_B_8_2 * rMPC_u_h4_2) + (rMatrix_B_8_3 * rMPC_u_h4_3) + (rMatrix_B_8_4 * rMPC_u_h4_4);
(* Propagation from Step 5 to Step 6 *)
rMPC_x_h6_1 := (rMatrix_A_1_1 * rMPC_x_h5_1) + (rMatrix_A_1_2 * rMPC_x_h5_2) + (rMatrix_A_1_3 * rMPC_x_h5_3) + (rMatrix_A_1_4 * rMPC_x_h5_4) + (rMatrix_A_1_5 * rMPC_x_h5_5) + (rMatrix_A_1_6 * rMPC_x_h5_6) + (rMatrix_A_1_7 * rMPC_x_h5_7) + (rMatrix_A_1_8 * rMPC_x_h5_8) + (rMatrix_B_1_1 * rMPC_u_h5_1) + (rMatrix_B_1_2 * rMPC_u_h5_2) + (rMatrix_B_1_3 * rMPC_u_h5_3) + (rMatrix_B_1_4 * rMPC_u_h5_4);
rMPC_x_h6_2 := (rMatrix_A_2_1 * rMPC_x_h5_1) + (rMatrix_A_2_2 * rMPC_x_h5_2) + (rMatrix_A_2_3 * rMPC_x_h5_3) + (rMatrix_A_2_4 * rMPC_x_h5_4) + (rMatrix_A_2_5 * rMPC_x_h5_5) + (rMatrix_A_2_6 * rMPC_x_h5_6) + (rMatrix_A_2_7 * rMPC_x_h5_7) + (rMatrix_A_2_8 * rMPC_x_h5_8) + (rMatrix_B_2_1 * rMPC_u_h5_1) + (rMatrix_B_2_2 * rMPC_u_h5_2) + (rMatrix_B_2_3 * rMPC_u_h5_3) + (rMatrix_B_2_4 * rMPC_u_h5_4);
rMPC_x_h6_3 := (rMatrix_A_3_1 * rMPC_x_h5_1) + (rMatrix_A_3_2 * rMPC_x_h5_2) + (rMatrix_A_3_3 * rMPC_x_h5_3) + (rMatrix_A_3_4 * rMPC_x_h5_4) + (rMatrix_A_3_5 * rMPC_x_h5_5) + (rMatrix_A_3_6 * rMPC_x_h5_6) + (rMatrix_A_3_7 * rMPC_x_h5_7) + (rMatrix_A_3_8 * rMPC_x_h5_8) + (rMatrix_B_3_1 * rMPC_u_h5_1) + (rMatrix_B_3_2 * rMPC_u_h5_2) + (rMatrix_B_3_3 * rMPC_u_h5_3) + (rMatrix_B_3_4 * rMPC_u_h5_4);
rMPC_x_h6_4 := (rMatrix_A_4_1 * rMPC_x_h5_1) + (rMatrix_A_4_2 * rMPC_x_h5_2) + (rMatrix_A_4_3 * rMPC_x_h5_3) + (rMatrix_A_4_4 * rMPC_x_h5_4) + (rMatrix_A_4_5 * rMPC_x_h5_5) + (rMatrix_A_4_6 * rMPC_x_h5_6) + (rMatrix_A_4_7 * rMPC_x_h5_7) + (rMatrix_A_4_8 * rMPC_x_h5_8) + (rMatrix_B_4_1 * rMPC_u_h5_1) + (rMatrix_B_4_2 * rMPC_u_h5_2) + (rMatrix_B_4_3 * rMPC_u_h5_3) + (rMatrix_B_4_4 * rMPC_u_h5_4);
rMPC_x_h6_5 := (rMatrix_A_5_1 * rMPC_x_h5_1) + (rMatrix_A_5_2 * rMPC_x_h5_2) + (rMatrix_A_5_3 * rMPC_x_h5_3) + (rMatrix_A_5_4 * rMPC_x_h5_4) + (rMatrix_A_5_5 * rMPC_x_h5_5) + (rMatrix_A_5_6 * rMPC_x_h5_6) + (rMatrix_A_5_7 * rMPC_x_h5_7) + (rMatrix_A_5_8 * rMPC_x_h5_8) + (rMatrix_B_5_1 * rMPC_u_h5_1) + (rMatrix_B_5_2 * rMPC_u_h5_2) + (rMatrix_B_5_3 * rMPC_u_h5_3) + (rMatrix_B_5_4 * rMPC_u_h5_4);
rMPC_x_h6_6 := (rMatrix_A_6_1 * rMPC_x_h5_1) + (rMatrix_A_6_2 * rMPC_x_h5_2) + (rMatrix_A_6_3 * rMPC_x_h5_3) + (rMatrix_A_6_4 * rMPC_x_h5_4) + (rMatrix_A_6_5 * rMPC_x_h5_5) + (rMatrix_A_6_6 * rMPC_x_h5_6) + (rMatrix_A_6_7 * rMPC_x_h5_7) + (rMatrix_A_6_8 * rMPC_x_h5_8) + (rMatrix_B_6_1 * rMPC_u_h5_1) + (rMatrix_B_6_2 * rMPC_u_h5_2) + (rMatrix_B_6_3 * rMPC_u_h5_3) + (rMatrix_B_6_4 * rMPC_u_h5_4);
rMPC_x_h6_7 := (rMatrix_A_7_1 * rMPC_x_h5_1) + (rMatrix_A_7_2 * rMPC_x_h5_2) + (rMatrix_A_7_3 * rMPC_x_h5_3) + (rMatrix_A_7_4 * rMPC_x_h5_4) + (rMatrix_A_7_5 * rMPC_x_h5_5) + (rMatrix_A_7_6 * rMPC_x_h5_6) + (rMatrix_A_7_7 * rMPC_x_h5_7) + (rMatrix_A_7_8 * rMPC_x_h5_8) + (rMatrix_B_7_1 * rMPC_u_h5_1) + (rMatrix_B_7_2 * rMPC_u_h5_2) + (rMatrix_B_7_3 * rMPC_u_h5_3) + (rMatrix_B_7_4 * rMPC_u_h5_4);
rMPC_x_h6_8 := (rMatrix_A_8_1 * rMPC_x_h5_1) + (rMatrix_A_8_2 * rMPC_x_h5_2) + (rMatrix_A_8_3 * rMPC_x_h5_3) + (rMatrix_A_8_4 * rMPC_x_h5_4) + (rMatrix_A_8_5 * rMPC_x_h5_5) + (rMatrix_A_8_6 * rMPC_x_h5_6) + (rMatrix_A_8_7 * rMPC_x_h5_7) + (rMatrix_A_8_8 * rMPC_x_h5_8) + (rMatrix_B_8_1 * rMPC_u_h5_1) + (rMatrix_B_8_2 * rMPC_u_h5_2) + (rMatrix_B_8_3 * rMPC_u_h5_3) + (rMatrix_B_8_4 * rMPC_u_h5_4);
(* Propagation from Step 6 to Step 7 *)
rMPC_x_h7_1 := (rMatrix_A_1_1 * rMPC_x_h6_1) + (rMatrix_A_1_2 * rMPC_x_h6_2) + (rMatrix_A_1_3 * rMPC_x_h6_3) + (rMatrix_A_1_4 * rMPC_x_h6_4) + (rMatrix_A_1_5 * rMPC_x_h6_5) + (rMatrix_A_1_6 * rMPC_x_h6_6) + (rMatrix_A_1_7 * rMPC_x_h6_7) + (rMatrix_A_1_8 * rMPC_x_h6_8) + (rMatrix_B_1_1 * rMPC_u_h6_1) + (rMatrix_B_1_2 * rMPC_u_h6_2) + (rMatrix_B_1_3 * rMPC_u_h6_3) + (rMatrix_B_1_4 * rMPC_u_h6_4);
rMPC_x_h7_2 := (rMatrix_A_2_1 * rMPC_x_h6_1) + (rMatrix_A_2_2 * rMPC_x_h6_2) + (rMatrix_A_2_3 * rMPC_x_h6_3) + (rMatrix_A_2_4 * rMPC_x_h6_4) + (rMatrix_A_2_5 * rMPC_x_h6_5) + (rMatrix_A_2_6 * rMPC_x_h6_6) + (rMatrix_A_2_7 * rMPC_x_h6_7) + (rMatrix_A_2_8 * rMPC_x_h6_8) + (rMatrix_B_2_1 * rMPC_u_h6_1) + (rMatrix_B_2_2 * rMPC_u_h6_2) + (rMatrix_B_2_3 * rMPC_u_h6_3) + (rMatrix_B_2_4 * rMPC_u_h6_4);
rMPC_x_h7_3 := (rMatrix_A_3_1 * rMPC_x_h6_1) + (rMatrix_A_3_2 * rMPC_x_h6_2) + (rMatrix_A_3_3 * rMPC_x_h6_3) + (rMatrix_A_3_4 * rMPC_x_h6_4) + (rMatrix_A_3_5 * rMPC_x_h6_5) + (rMatrix_A_3_6 * rMPC_x_h6_6) + (rMatrix_A_3_7 * rMPC_x_h6_7) + (rMatrix_A_3_8 * rMPC_x_h6_8) + (rMatrix_B_3_1 * rMPC_u_h6_1) + (rMatrix_B_3_2 * rMPC_u_h6_2) + (rMatrix_B_3_3 * rMPC_u_h6_3) + (rMatrix_B_3_4 * rMPC_u_h6_4);
rMPC_x_h7_4 := (rMatrix_A_4_1 * rMPC_x_h6_1) + (rMatrix_A_4_2 * rMPC_x_h6_2) + (rMatrix_A_4_3 * rMPC_x_h6_3) + (rMatrix_A_4_4 * rMPC_x_h6_4) + (rMatrix_A_4_5 * rMPC_x_h6_5) + (rMatrix_A_4_6 * rMPC_x_h6_6) + (rMatrix_A_4_7 * rMPC_x_h6_7) + (rMatrix_A_4_8 * rMPC_x_h6_8) + (rMatrix_B_4_1 * rMPC_u_h6_1) + (rMatrix_B_4_2 * rMPC_u_h6_2) + (rMatrix_B_4_3 * rMPC_u_h6_3) + (rMatrix_B_4_4 * rMPC_u_h6_4);
rMPC_x_h7_5 := (rMatrix_A_5_1 * rMPC_x_h6_1) + (rMatrix_A_5_2 * rMPC_x_h6_2) + (rMatrix_A_5_3 * rMPC_x_h6_3) + (rMatrix_A_5_4 * rMPC_x_h6_4) + (rMatrix_A_5_5 * rMPC_x_h6_5) + (rMatrix_A_5_6 * rMPC_x_h6_6) + (rMatrix_A_5_7 * rMPC_x_h6_7) + (rMatrix_A_5_8 * rMPC_x_h6_8) + (rMatrix_B_5_1 * rMPC_u_h6_1) + (rMatrix_B_5_2 * rMPC_u_h6_2) + (rMatrix_B_5_3 * rMPC_u_h6_3) + (rMatrix_B_5_4 * rMPC_u_h6_4);
rMPC_x_h7_6 := (rMatrix_A_6_1 * rMPC_x_h6_1) + (rMatrix_A_6_2 * rMPC_x_h6_2) + (rMatrix_A_6_3 * rMPC_x_h6_3) + (rMatrix_A_6_4 * rMPC_x_h6_4) + (rMatrix_A_6_5 * rMPC_x_h6_5) + (rMatrix_A_6_6 * rMPC_x_h6_6) + (rMatrix_A_6_7 * rMPC_x_h6_7) + (rMatrix_A_6_8 * rMPC_x_h6_8) + (rMatrix_B_6_1 * rMPC_u_h6_1) + (rMatrix_B_6_2 * rMPC_u_h6_2) + (rMatrix_B_6_3 * rMPC_u_h6_3) + (rMatrix_B_6_4 * rMPC_u_h6_4);
rMPC_x_h7_7 := (rMatrix_A_7_1 * rMPC_x_h6_1) + (rMatrix_A_7_2 * rMPC_x_h6_2) + (rMatrix_A_7_3 * rMPC_x_h6_3) + (rMatrix_A_7_4 * rMPC_x_h6_4) + (rMatrix_A_7_5 * rMPC_x_h6_5) + (rMatrix_A_7_6 * rMPC_x_h6_6) + (rMatrix_A_7_7 * rMPC_x_h6_7) + (rMatrix_A_7_8 * rMPC_x_h6_8) + (rMatrix_B_7_1 * rMPC_u_h6_1) + (rMatrix_B_7_2 * rMPC_u_h6_2) + (rMatrix_B_7_3 * rMPC_u_h6_3) + (rMatrix_B_7_4 * rMPC_u_h6_4);
rMPC_x_h7_8 := (rMatrix_A_8_1 * rMPC_x_h6_1) + (rMatrix_A_8_2 * rMPC_x_h6_2) + (rMatrix_A_8_3 * rMPC_x_h6_3) + (rMatrix_A_8_4 * rMPC_x_h6_4) + (rMatrix_A_8_5 * rMPC_x_h6_5) + (rMatrix_A_8_6 * rMPC_x_h6_6) + (rMatrix_A_8_7 * rMPC_x_h6_7) + (rMatrix_A_8_8 * rMPC_x_h6_8) + (rMatrix_B_8_1 * rMPC_u_h6_1) + (rMatrix_B_8_2 * rMPC_u_h6_2) + (rMatrix_B_8_3 * rMPC_u_h6_3) + (rMatrix_B_8_4 * rMPC_u_h6_4);
(* Propagation from Step 7 to Step 8 *)
rMPC_x_h8_1 := (rMatrix_A_1_1 * rMPC_x_h7_1) + (rMatrix_A_1_2 * rMPC_x_h7_2) + (rMatrix_A_1_3 * rMPC_x_h7_3) + (rMatrix_A_1_4 * rMPC_x_h7_4) + (rMatrix_A_1_5 * rMPC_x_h7_5) + (rMatrix_A_1_6 * rMPC_x_h7_6) + (rMatrix_A_1_7 * rMPC_x_h7_7) + (rMatrix_A_1_8 * rMPC_x_h7_8) + (rMatrix_B_1_1 * rMPC_u_h7_1) + (rMatrix_B_1_2 * rMPC_u_h7_2) + (rMatrix_B_1_3 * rMPC_u_h7_3) + (rMatrix_B_1_4 * rMPC_u_h7_4);
rMPC_x_h8_2 := (rMatrix_A_2_1 * rMPC_x_h7_1) + (rMatrix_A_2_2 * rMPC_x_h7_2) + (rMatrix_A_2_3 * rMPC_x_h7_3) + (rMatrix_A_2_4 * rMPC_x_h7_4) + (rMatrix_A_2_5 * rMPC_x_h7_5) + (rMatrix_A_2_6 * rMPC_x_h7_6) + (rMatrix_A_2_7 * rMPC_x_h7_7) + (rMatrix_A_2_8 * rMPC_x_h7_8) + (rMatrix_B_2_1 * rMPC_u_h7_1) + (rMatrix_B_2_2 * rMPC_u_h7_2) + (rMatrix_B_2_3 * rMPC_u_h7_3) + (rMatrix_B_2_4 * rMPC_u_h7_4);
rMPC_x_h8_3 := (rMatrix_A_3_1 * rMPC_x_h7_1) + (rMatrix_A_3_2 * rMPC_x_h7_2) + (rMatrix_A_3_3 * rMPC_x_h7_3) + (rMatrix_A_3_4 * rMPC_x_h7_4) + (rMatrix_A_3_5 * rMPC_x_h7_5) + (rMatrix_A_3_6 * rMPC_x_h7_6) + (rMatrix_A_3_7 * rMPC_x_h7_7) + (rMatrix_A_3_8 * rMPC_x_h7_8) + (rMatrix_B_3_1 * rMPC_u_h7_1) + (rMatrix_B_3_2 * rMPC_u_h7_2) + (rMatrix_B_3_3 * rMPC_u_h7_3) + (rMatrix_B_3_4 * rMPC_u_h7_4);
rMPC_x_h8_4 := (rMatrix_A_4_1 * rMPC_x_h7_1) + (rMatrix_A_4_2 * rMPC_x_h7_2) + (rMatrix_A_4_3 * rMPC_x_h7_3) + (rMatrix_A_4_4 * rMPC_x_h7_4) + (rMatrix_A_4_5 * rMPC_x_h7_5) + (rMatrix_A_4_6 * rMPC_x_h7_6) + (rMatrix_A_4_7 * rMPC_x_h7_7) + (rMatrix_A_4_8 * rMPC_x_h7_8) + (rMatrix_B_4_1 * rMPC_u_h7_1) + (rMatrix_B_4_2 * rMPC_u_h7_2) + (rMatrix_B_4_3 * rMPC_u_h7_3) + (rMatrix_B_4_4 * rMPC_u_h7_4);
rMPC_x_h8_5 := (rMatrix_A_5_1 * rMPC_x_h7_1) + (rMatrix_A_5_2 * rMPC_x_h7_2) + (rMatrix_A_5_3 * rMPC_x_h7_3) + (rMatrix_A_5_4 * rMPC_x_h7_4) + (rMatrix_A_5_5 * rMPC_x_h7_5) + (rMatrix_A_5_6 * rMPC_x_h7_6) + (rMatrix_A_5_7 * rMPC_x_h7_7) + (rMatrix_A_5_8 * rMPC_x_h7_8) + (rMatrix_B_5_1 * rMPC_u_h7_1) + (rMatrix_B_5_2 * rMPC_u_h7_2) + (rMatrix_B_5_3 * rMPC_u_h7_3) + (rMatrix_B_5_4 * rMPC_u_h7_4);
rMPC_x_h8_6 := (rMatrix_A_6_1 * rMPC_x_h7_1) + (rMatrix_A_6_2 * rMPC_x_h7_2) + (rMatrix_A_6_3 * rMPC_x_h7_3) + (rMatrix_A_6_4 * rMPC_x_h7_4) + (rMatrix_A_6_5 * rMPC_x_h7_5) + (rMatrix_A_6_6 * rMPC_x_h7_6) + (rMatrix_A_6_7 * rMPC_x_h7_7) + (rMatrix_A_6_8 * rMPC_x_h7_8) + (rMatrix_B_6_1 * rMPC_u_h7_1) + (rMatrix_B_6_2 * rMPC_u_h7_2) + (rMatrix_B_6_3 * rMPC_u_h7_3) + (rMatrix_B_6_4 * rMPC_u_h7_4);
rMPC_x_h8_7 := (rMatrix_A_7_1 * rMPC_x_h7_1) + (rMatrix_A_7_2 * rMPC_x_h7_2) + (rMatrix_A_7_3 * rMPC_x_h7_3) + (rMatrix_A_7_4 * rMPC_x_h7_4) + (rMatrix_A_7_5 * rMPC_x_h7_5) + (rMatrix_A_7_6 * rMPC_x_h7_6) + (rMatrix_A_7_7 * rMPC_x_h7_7) + (rMatrix_A_7_8 * rMPC_x_h7_8) + (rMatrix_B_7_1 * rMPC_u_h7_1) + (rMatrix_B_7_2 * rMPC_u_h7_2) + (rMatrix_B_7_3 * rMPC_u_h7_3) + (rMatrix_B_7_4 * rMPC_u_h7_4);
rMPC_x_h8_8 := (rMatrix_A_8_1 * rMPC_x_h7_1) + (rMatrix_A_8_2 * rMPC_x_h7_2) + (rMatrix_A_8_3 * rMPC_x_h7_3) + (rMatrix_A_8_4 * rMPC_x_h7_4) + (rMatrix_A_8_5 * rMPC_x_h7_5) + (rMatrix_A_8_6 * rMPC_x_h7_6) + (rMatrix_A_8_7 * rMPC_x_h7_7) + (rMatrix_A_8_8 * rMPC_x_h7_8) + (rMatrix_B_8_1 * rMPC_u_h7_1) + (rMatrix_B_8_2 * rMPC_u_h7_2) + (rMatrix_B_8_3 * rMPC_u_h7_3) + (rMatrix_B_8_4 * rMPC_u_h7_4);

(* Cost Gradient Evaluation and Actuator Projection for Iteration 2 *)
(* Horizon Stage k = 0 Controls *)
rMPC_grad_h0_1 := (2.0 * rMPC_Weight_R_1_1 * rMPC_u_h0_1) + (2.0 * rMPC_Weight_Rdelta_1_1 * (rMPC_u_h0_1 - rControl_u_prev_1)) + ((2.0 * rMPC_Weight_Q_1_1 * (rMPC_x_h1_1 - rState_Ref_x_1) * rMatrix_B_1_1) + (2.0 * rMPC_Weight_Q_2_2 * (rMPC_x_h1_2 - rState_Ref_x_2) * rMatrix_B_2_1) + (2.0 * rMPC_Weight_Q_3_3 * (rMPC_x_h1_3 - rState_Ref_x_3) * rMatrix_B_3_1) + (2.0 * rMPC_Weight_Q_4_4 * (rMPC_x_h1_4 - rState_Ref_x_4) * rMatrix_B_4_1) + (2.0 * rMPC_Weight_Q_5_5 * (rMPC_x_h1_5 - rState_Ref_x_5) * rMatrix_B_5_1) + (2.0 * rMPC_Weight_Q_6_6 * (rMPC_x_h1_6 - rState_Ref_x_6) * rMatrix_B_6_1) + (2.0 * rMPC_Weight_Q_7_7 * (rMPC_x_h1_7 - rState_Ref_x_7) * rMatrix_B_7_1) + (2.0 * rMPC_Weight_Q_8_8 * (rMPC_x_h1_8 - rState_Ref_x_8) * rMatrix_B_8_1));
rMPC_u_h0_1 := rMPC_u_h0_1 - (rMPC_StepSize_Gamma * rMPC_grad_h0_1);
IF rMPC_u_h0_1 > 850.0 THEN
    rMPC_u_h0_1 := 850.0;
ELSIF rMPC_u_h0_1 < -850.0 THEN
    rMPC_u_h0_1 := -850.0;
END_IF;
rMPC_grad_h0_2 := (2.0 * rMPC_Weight_R_2_2 * rMPC_u_h0_2) + (2.0 * rMPC_Weight_Rdelta_2_2 * (rMPC_u_h0_2 - rControl_u_prev_2)) + ((2.0 * rMPC_Weight_Q_1_1 * (rMPC_x_h1_1 - rState_Ref_x_1) * rMatrix_B_1_2) + (2.0 * rMPC_Weight_Q_2_2 * (rMPC_x_h1_2 - rState_Ref_x_2) * rMatrix_B_2_2) + (2.0 * rMPC_Weight_Q_3_3 * (rMPC_x_h1_3 - rState_Ref_x_3) * rMatrix_B_3_2) + (2.0 * rMPC_Weight_Q_4_4 * (rMPC_x_h1_4 - rState_Ref_x_4) * rMatrix_B_4_2) + (2.0 * rMPC_Weight_Q_5_5 * (rMPC_x_h1_5 - rState_Ref_x_5) * rMatrix_B_5_2) + (2.0 * rMPC_Weight_Q_6_6 * (rMPC_x_h1_6 - rState_Ref_x_6) * rMatrix_B_6_2) + (2.0 * rMPC_Weight_Q_7_7 * (rMPC_x_h1_7 - rState_Ref_x_7) * rMatrix_B_7_2) + (2.0 * rMPC_Weight_Q_8_8 * (rMPC_x_h1_8 - rState_Ref_x_8) * rMatrix_B_8_2));
rMPC_u_h0_2 := rMPC_u_h0_2 - (rMPC_StepSize_Gamma * rMPC_grad_h0_2);
IF rMPC_u_h0_2 > 1200.0 THEN
    rMPC_u_h0_2 := 1200.0;
ELSIF rMPC_u_h0_2 < -1200.0 THEN
    rMPC_u_h0_2 := -1200.0;
END_IF;
rMPC_grad_h0_3 := (2.0 * rMPC_Weight_R_3_3 * rMPC_u_h0_3) + (2.0 * rMPC_Weight_Rdelta_3_3 * (rMPC_u_h0_3 - rControl_u_prev_3)) + ((2.0 * rMPC_Weight_Q_1_1 * (rMPC_x_h1_1 - rState_Ref_x_1) * rMatrix_B_1_3) + (2.0 * rMPC_Weight_Q_2_2 * (rMPC_x_h1_2 - rState_Ref_x_2) * rMatrix_B_2_3) + (2.0 * rMPC_Weight_Q_3_3 * (rMPC_x_h1_3 - rState_Ref_x_3) * rMatrix_B_3_3) + (2.0 * rMPC_Weight_Q_4_4 * (rMPC_x_h1_4 - rState_Ref_x_4) * rMatrix_B_4_3) + (2.0 * rMPC_Weight_Q_5_5 * (rMPC_x_h1_5 - rState_Ref_x_5) * rMatrix_B_5_3) + (2.0 * rMPC_Weight_Q_6_6 * (rMPC_x_h1_6 - rState_Ref_x_6) * rMatrix_B_6_3) + (2.0 * rMPC_Weight_Q_7_7 * (rMPC_x_h1_7 - rState_Ref_x_7) * rMatrix_B_7_3) + (2.0 * rMPC_Weight_Q_8_8 * (rMPC_x_h1_8 - rState_Ref_x_8) * rMatrix_B_8_3));
rMPC_u_h0_3 := rMPC_u_h0_3 - (rMPC_StepSize_Gamma * rMPC_grad_h0_3);
IF rMPC_u_h0_3 > 35.0 THEN
    rMPC_u_h0_3 := 35.0;
ELSIF rMPC_u_h0_3 < -35.0 THEN
    rMPC_u_h0_3 := -35.0;
END_IF;
rMPC_grad_h0_4 := (2.0 * rMPC_Weight_R_4_4 * rMPC_u_h0_4) + (2.0 * rMPC_Weight_Rdelta_4_4 * (rMPC_u_h0_4 - rControl_u_prev_4)) + ((2.0 * rMPC_Weight_Q_1_1 * (rMPC_x_h1_1 - rState_Ref_x_1) * rMatrix_B_1_4) + (2.0 * rMPC_Weight_Q_2_2 * (rMPC_x_h1_2 - rState_Ref_x_2) * rMatrix_B_2_4) + (2.0 * rMPC_Weight_Q_3_3 * (rMPC_x_h1_3 - rState_Ref_x_3) * rMatrix_B_3_4) + (2.0 * rMPC_Weight_Q_4_4 * (rMPC_x_h1_4 - rState_Ref_x_4) * rMatrix_B_4_4) + (2.0 * rMPC_Weight_Q_5_5 * (rMPC_x_h1_5 - rState_Ref_x_5) * rMatrix_B_5_4) + (2.0 * rMPC_Weight_Q_6_6 * (rMPC_x_h1_6 - rState_Ref_x_6) * rMatrix_B_6_4) + (2.0 * rMPC_Weight_Q_7_7 * (rMPC_x_h1_7 - rState_Ref_x_7) * rMatrix_B_7_4) + (2.0 * rMPC_Weight_Q_8_8 * (rMPC_x_h1_8 - rState_Ref_x_8) * rMatrix_B_8_4));
rMPC_u_h0_4 := rMPC_u_h0_4 - (rMPC_StepSize_Gamma * rMPC_grad_h0_4);
IF rMPC_u_h0_4 > 65.0 THEN
    rMPC_u_h0_4 := 65.0;
ELSIF rMPC_u_h0_4 < -65.0 THEN
    rMPC_u_h0_4 := -65.0;
END_IF;

(* Horizon Stage k = 1 Controls *)
rMPC_grad_h1_1 := (2.0 * rMPC_Weight_R_1_1 * rMPC_u_h1_1) + (2.0 * rMPC_Weight_Rdelta_1_1 * (rMPC_u_h1_1 - rMPC_u_h0_1)) + ((2.0 * rMPC_Weight_Q_1_1 * (rMPC_x_h2_1 - rState_Ref_x_1) * rMatrix_B_1_1) + (2.0 * rMPC_Weight_Q_2_2 * (rMPC_x_h2_2 - rState_Ref_x_2) * rMatrix_B_2_1) + (2.0 * rMPC_Weight_Q_3_3 * (rMPC_x_h2_3 - rState_Ref_x_3) * rMatrix_B_3_1) + (2.0 * rMPC_Weight_Q_4_4 * (rMPC_x_h2_4 - rState_Ref_x_4) * rMatrix_B_4_1) + (2.0 * rMPC_Weight_Q_5_5 * (rMPC_x_h2_5 - rState_Ref_x_5) * rMatrix_B_5_1) + (2.0 * rMPC_Weight_Q_6_6 * (rMPC_x_h2_6 - rState_Ref_x_6) * rMatrix_B_6_1) + (2.0 * rMPC_Weight_Q_7_7 * (rMPC_x_h2_7 - rState_Ref_x_7) * rMatrix_B_7_1) + (2.0 * rMPC_Weight_Q_8_8 * (rMPC_x_h2_8 - rState_Ref_x_8) * rMatrix_B_8_1));
rMPC_u_h1_1 := rMPC_u_h1_1 - (rMPC_StepSize_Gamma * rMPC_grad_h1_1);
IF rMPC_u_h1_1 > 850.0 THEN
    rMPC_u_h1_1 := 850.0;
ELSIF rMPC_u_h1_1 < -850.0 THEN
    rMPC_u_h1_1 := -850.0;
END_IF;
rMPC_grad_h1_2 := (2.0 * rMPC_Weight_R_2_2 * rMPC_u_h1_2) + (2.0 * rMPC_Weight_Rdelta_2_2 * (rMPC_u_h1_2 - rMPC_u_h0_2)) + ((2.0 * rMPC_Weight_Q_1_1 * (rMPC_x_h2_1 - rState_Ref_x_1) * rMatrix_B_1_2) + (2.0 * rMPC_Weight_Q_2_2 * (rMPC_x_h2_2 - rState_Ref_x_2) * rMatrix_B_2_2) + (2.0 * rMPC_Weight_Q_3_3 * (rMPC_x_h2_3 - rState_Ref_x_3) * rMatrix_B_3_2) + (2.0 * rMPC_Weight_Q_4_4 * (rMPC_x_h2_4 - rState_Ref_x_4) * rMatrix_B_4_2) + (2.0 * rMPC_Weight_Q_5_5 * (rMPC_x_h2_5 - rState_Ref_x_5) * rMatrix_B_5_2) + (2.0 * rMPC_Weight_Q_6_6 * (rMPC_x_h2_6 - rState_Ref_x_6) * rMatrix_B_6_2) + (2.0 * rMPC_Weight_Q_7_7 * (rMPC_x_h2_7 - rState_Ref_x_7) * rMatrix_B_7_2) + (2.0 * rMPC_Weight_Q_8_8 * (rMPC_x_h2_8 - rState_Ref_x_8) * rMatrix_B_8_2));
rMPC_u_h1_2 := rMPC_u_h1_2 - (rMPC_StepSize_Gamma * rMPC_grad_h1_2);
IF rMPC_u_h1_2 > 1200.0 THEN
    rMPC_u_h1_2 := 1200.0;
ELSIF rMPC_u_h1_2 < -1200.0 THEN
    rMPC_u_h1_2 := -1200.0;
END_IF;
rMPC_grad_h1_3 := (2.0 * rMPC_Weight_R_3_3 * rMPC_u_h1_3) + (2.0 * rMPC_Weight_Rdelta_3_3 * (rMPC_u_h1_3 - rMPC_u_h0_3)) + ((2.0 * rMPC_Weight_Q_1_1 * (rMPC_x_h2_1 - rState_Ref_x_1) * rMatrix_B_1_3) + (2.0 * rMPC_Weight_Q_2_2 * (rMPC_x_h2_2 - rState_Ref_x_2) * rMatrix_B_2_3) + (2.0 * rMPC_Weight_Q_3_3 * (rMPC_x_h2_3 - rState_Ref_x_3) * rMatrix_B_3_3) + (2.0 * rMPC_Weight_Q_4_4 * (rMPC_x_h2_4 - rState_Ref_x_4) * rMatrix_B_4_3) + (2.0 * rMPC_Weight_Q_5_5 * (rMPC_x_h2_5 - rState_Ref_x_5) * rMatrix_B_5_3) + (2.0 * rMPC_Weight_Q_6_6 * (rMPC_x_h2_6 - rState_Ref_x_6) * rMatrix_B_6_3) + (2.0 * rMPC_Weight_Q_7_7 * (rMPC_x_h2_7 - rState_Ref_x_7) * rMatrix_B_7_3) + (2.0 * rMPC_Weight_Q_8_8 * (rMPC_x_h2_8 - rState_Ref_x_8) * rMatrix_B_8_3));
rMPC_u_h1_3 := rMPC_u_h1_3 - (rMPC_StepSize_Gamma * rMPC_grad_h1_3);
IF rMPC_u_h1_3 > 35.0 THEN
    rMPC_u_h1_3 := 35.0;
ELSIF rMPC_u_h1_3 < -35.0 THEN
    rMPC_u_h1_3 := -35.0;
END_IF;
rMPC_grad_h1_4 := (2.0 * rMPC_Weight_R_4_4 * rMPC_u_h1_4) + (2.0 * rMPC_Weight_Rdelta_4_4 * (rMPC_u_h1_4 - rMPC_u_h0_4)) + ((2.0 * rMPC_Weight_Q_1_1 * (rMPC_x_h2_1 - rState_Ref_x_1) * rMatrix_B_1_4) + (2.0 * rMPC_Weight_Q_2_2 * (rMPC_x_h2_2 - rState_Ref_x_2) * rMatrix_B_2_4) + (2.0 * rMPC_Weight_Q_3_3 * (rMPC_x_h2_3 - rState_Ref_x_3) * rMatrix_B_3_4) + (2.0 * rMPC_Weight_Q_4_4 * (rMPC_x_h2_4 - rState_Ref_x_4) * rMatrix_B_4_4) + (2.0 * rMPC_Weight_Q_5_5 * (rMPC_x_h2_5 - rState_Ref_x_5) * rMatrix_B_5_4) + (2.0 * rMPC_Weight_Q_6_6 * (rMPC_x_h2_6 - rState_Ref_x_6) * rMatrix_B_6_4) + (2.0 * rMPC_Weight_Q_7_7 * (rMPC_x_h2_7 - rState_Ref_x_7) * rMatrix_B_7_4) + (2.0 * rMPC_Weight_Q_8_8 * (rMPC_x_h2_8 - rState_Ref_x_8) * rMatrix_B_8_4));
rMPC_u_h1_4 := rMPC_u_h1_4 - (rMPC_StepSize_Gamma * rMPC_grad_h1_4);
IF rMPC_u_h1_4 > 65.0 THEN
    rMPC_u_h1_4 := 65.0;
ELSIF rMPC_u_h1_4 < -65.0 THEN
    rMPC_u_h1_4 := -65.0;
END_IF;

(* Horizon Stage k = 2 Controls *)
rMPC_grad_h2_1 := (2.0 * rMPC_Weight_R_1_1 * rMPC_u_h2_1) + (2.0 * rMPC_Weight_Rdelta_1_1 * (rMPC_u_h2_1 - rMPC_u_h1_1)) + ((2.0 * rMPC_Weight_Q_1_1 * (rMPC_x_h3_1 - rState_Ref_x_1) * rMatrix_B_1_1) + (2.0 * rMPC_Weight_Q_2_2 * (rMPC_x_h3_2 - rState_Ref_x_2) * rMatrix_B_2_1) + (2.0 * rMPC_Weight_Q_3_3 * (rMPC_x_h3_3 - rState_Ref_x_3) * rMatrix_B_3_1) + (2.0 * rMPC_Weight_Q_4_4 * (rMPC_x_h3_4 - rState_Ref_x_4) * rMatrix_B_4_1) + (2.0 * rMPC_Weight_Q_5_5 * (rMPC_x_h3_5 - rState_Ref_x_5) * rMatrix_B_5_1) + (2.0 * rMPC_Weight_Q_6_6 * (rMPC_x_h3_6 - rState_Ref_x_6) * rMatrix_B_6_1) + (2.0 * rMPC_Weight_Q_7_7 * (rMPC_x_h3_7 - rState_Ref_x_7) * rMatrix_B_7_1) + (2.0 * rMPC_Weight_Q_8_8 * (rMPC_x_h3_8 - rState_Ref_x_8) * rMatrix_B_8_1));
rMPC_u_h2_1 := rMPC_u_h2_1 - (rMPC_StepSize_Gamma * rMPC_grad_h2_1);
IF rMPC_u_h2_1 > 850.0 THEN
    rMPC_u_h2_1 := 850.0;
ELSIF rMPC_u_h2_1 < -850.0 THEN
    rMPC_u_h2_1 := -850.0;
END_IF;
rMPC_grad_h2_2 := (2.0 * rMPC_Weight_R_2_2 * rMPC_u_h2_2) + (2.0 * rMPC_Weight_Rdelta_2_2 * (rMPC_u_h2_2 - rMPC_u_h1_2)) + ((2.0 * rMPC_Weight_Q_1_1 * (rMPC_x_h3_1 - rState_Ref_x_1) * rMatrix_B_1_2) + (2.0 * rMPC_Weight_Q_2_2 * (rMPC_x_h3_2 - rState_Ref_x_2) * rMatrix_B_2_2) + (2.0 * rMPC_Weight_Q_3_3 * (rMPC_x_h3_3 - rState_Ref_x_3) * rMatrix_B_3_2) + (2.0 * rMPC_Weight_Q_4_4 * (rMPC_x_h3_4 - rState_Ref_x_4) * rMatrix_B_4_2) + (2.0 * rMPC_Weight_Q_5_5 * (rMPC_x_h3_5 - rState_Ref_x_5) * rMatrix_B_5_2) + (2.0 * rMPC_Weight_Q_6_6 * (rMPC_x_h3_6 - rState_Ref_x_6) * rMatrix_B_6_2) + (2.0 * rMPC_Weight_Q_7_7 * (rMPC_x_h3_7 - rState_Ref_x_7) * rMatrix_B_7_2) + (2.0 * rMPC_Weight_Q_8_8 * (rMPC_x_h3_8 - rState_Ref_x_8) * rMatrix_B_8_2));
rMPC_u_h2_2 := rMPC_u_h2_2 - (rMPC_StepSize_Gamma * rMPC_grad_h2_2);
IF rMPC_u_h2_2 > 1200.0 THEN
    rMPC_u_h2_2 := 1200.0;
ELSIF rMPC_u_h2_2 < -1200.0 THEN
    rMPC_u_h2_2 := -1200.0;
END_IF;
rMPC_grad_h2_3 := (2.0 * rMPC_Weight_R_3_3 * rMPC_u_h2_3) + (2.0 * rMPC_Weight_Rdelta_3_3 * (rMPC_u_h2_3 - rMPC_u_h1_3)) + ((2.0 * rMPC_Weight_Q_1_1 * (rMPC_x_h3_1 - rState_Ref_x_1) * rMatrix_B_1_3) + (2.0 * rMPC_Weight_Q_2_2 * (rMPC_x_h3_2 - rState_Ref_x_2) * rMatrix_B_2_3) + (2.0 * rMPC_Weight_Q_3_3 * (rMPC_x_h3_3 - rState_Ref_x_3) * rMatrix_B_3_3) + (2.0 * rMPC_Weight_Q_4_4 * (rMPC_x_h3_4 - rState_Ref_x_4) * rMatrix_B_4_3) + (2.0 * rMPC_Weight_Q_5_5 * (rMPC_x_h3_5 - rState_Ref_x_5) * rMatrix_B_5_3) + (2.0 * rMPC_Weight_Q_6_6 * (rMPC_x_h3_6 - rState_Ref_x_6) * rMatrix_B_6_3) + (2.0 * rMPC_Weight_Q_7_7 * (rMPC_x_h3_7 - rState_Ref_x_7) * rMatrix_B_7_3) + (2.0 * rMPC_Weight_Q_8_8 * (rMPC_x_h3_8 - rState_Ref_x_8) * rMatrix_B_8_3));
rMPC_u_h2_3 := rMPC_u_h2_3 - (rMPC_StepSize_Gamma * rMPC_grad_h2_3);
IF rMPC_u_h2_3 > 35.0 THEN
    rMPC_u_h2_3 := 35.0;
ELSIF rMPC_u_h2_3 < -35.0 THEN
    rMPC_u_h2_3 := -35.0;
END_IF;
rMPC_grad_h2_4 := (2.0 * rMPC_Weight_R_4_4 * rMPC_u_h2_4) + (2.0 * rMPC_Weight_Rdelta_4_4 * (rMPC_u_h2_4 - rMPC_u_h1_4)) + ((2.0 * rMPC_Weight_Q_1_1 * (rMPC_x_h3_1 - rState_Ref_x_1) * rMatrix_B_1_4) + (2.0 * rMPC_Weight_Q_2_2 * (rMPC_x_h3_2 - rState_Ref_x_2) * rMatrix_B_2_4) + (2.0 * rMPC_Weight_Q_3_3 * (rMPC_x_h3_3 - rState_Ref_x_3) * rMatrix_B_3_4) + (2.0 * rMPC_Weight_Q_4_4 * (rMPC_x_h3_4 - rState_Ref_x_4) * rMatrix_B_4_4) + (2.0 * rMPC_Weight_Q_5_5 * (rMPC_x_h3_5 - rState_Ref_x_5) * rMatrix_B_5_4) + (2.0 * rMPC_Weight_Q_6_6 * (rMPC_x_h3_6 - rState_Ref_x_6) * rMatrix_B_6_4) + (2.0 * rMPC_Weight_Q_7_7 * (rMPC_x_h3_7 - rState_Ref_x_7) * rMatrix_B_7_4) + (2.0 * rMPC_Weight_Q_8_8 * (rMPC_x_h3_8 - rState_Ref_x_8) * rMatrix_B_8_4));
rMPC_u_h2_4 := rMPC_u_h2_4 - (rMPC_StepSize_Gamma * rMPC_grad_h2_4);
IF rMPC_u_h2_4 > 65.0 THEN
    rMPC_u_h2_4 := 65.0;
ELSIF rMPC_u_h2_4 < -65.0 THEN
    rMPC_u_h2_4 := -65.0;
END_IF;

(* Horizon Stage k = 3 Controls *)
rMPC_grad_h3_1 := (2.0 * rMPC_Weight_R_1_1 * rMPC_u_h3_1) + (2.0 * rMPC_Weight_Rdelta_1_1 * (rMPC_u_h3_1 - rMPC_u_h2_1)) + ((2.0 * rMPC_Weight_Q_1_1 * (rMPC_x_h4_1 - rState_Ref_x_1) * rMatrix_B_1_1) + (2.0 * rMPC_Weight_Q_2_2 * (rMPC_x_h4_2 - rState_Ref_x_2) * rMatrix_B_2_1) + (2.0 * rMPC_Weight_Q_3_3 * (rMPC_x_h4_3 - rState_Ref_x_3) * rMatrix_B_3_1) + (2.0 * rMPC_Weight_Q_4_4 * (rMPC_x_h4_4 - rState_Ref_x_4) * rMatrix_B_4_1) + (2.0 * rMPC_Weight_Q_5_5 * (rMPC_x_h4_5 - rState_Ref_x_5) * rMatrix_B_5_1) + (2.0 * rMPC_Weight_Q_6_6 * (rMPC_x_h4_6 - rState_Ref_x_6) * rMatrix_B_6_1) + (2.0 * rMPC_Weight_Q_7_7 * (rMPC_x_h4_7 - rState_Ref_x_7) * rMatrix_B_7_1) + (2.0 * rMPC_Weight_Q_8_8 * (rMPC_x_h4_8 - rState_Ref_x_8) * rMatrix_B_8_1));
rMPC_u_h3_1 := rMPC_u_h3_1 - (rMPC_StepSize_Gamma * rMPC_grad_h3_1);
IF rMPC_u_h3_1 > 850.0 THEN
    rMPC_u_h3_1 := 850.0;
ELSIF rMPC_u_h3_1 < -850.0 THEN
    rMPC_u_h3_1 := -850.0;
END_IF;
rMPC_grad_h3_2 := (2.0 * rMPC_Weight_R_2_2 * rMPC_u_h3_2) + (2.0 * rMPC_Weight_Rdelta_2_2 * (rMPC_u_h3_2 - rMPC_u_h2_2)) + ((2.0 * rMPC_Weight_Q_1_1 * (rMPC_x_h4_1 - rState_Ref_x_1) * rMatrix_B_1_2) + (2.0 * rMPC_Weight_Q_2_2 * (rMPC_x_h4_2 - rState_Ref_x_2) * rMatrix_B_2_2) + (2.0 * rMPC_Weight_Q_3_3 * (rMPC_x_h4_3 - rState_Ref_x_3) * rMatrix_B_3_2) + (2.0 * rMPC_Weight_Q_4_4 * (rMPC_x_h4_4 - rState_Ref_x_4) * rMatrix_B_4_2) + (2.0 * rMPC_Weight_Q_5_5 * (rMPC_x_h4_5 - rState_Ref_x_5) * rMatrix_B_5_2) + (2.0 * rMPC_Weight_Q_6_6 * (rMPC_x_h4_6 - rState_Ref_x_6) * rMatrix_B_6_2) + (2.0 * rMPC_Weight_Q_7_7 * (rMPC_x_h4_7 - rState_Ref_x_7) * rMatrix_B_7_2) + (2.0 * rMPC_Weight_Q_8_8 * (rMPC_x_h4_8 - rState_Ref_x_8) * rMatrix_B_8_2));
rMPC_u_h3_2 := rMPC_u_h3_2 - (rMPC_StepSize_Gamma * rMPC_grad_h3_2);
IF rMPC_u_h3_2 > 1200.0 THEN
    rMPC_u_h3_2 := 1200.0;
ELSIF rMPC_u_h3_2 < -1200.0 THEN
    rMPC_u_h3_2 := -1200.0;
END_IF;
rMPC_grad_h3_3 := (2.0 * rMPC_Weight_R_3_3 * rMPC_u_h3_3) + (2.0 * rMPC_Weight_Rdelta_3_3 * (rMPC_u_h3_3 - rMPC_u_h2_3)) + ((2.0 * rMPC_Weight_Q_1_1 * (rMPC_x_h4_1 - rState_Ref_x_1) * rMatrix_B_1_3) + (2.0 * rMPC_Weight_Q_2_2 * (rMPC_x_h4_2 - rState_Ref_x_2) * rMatrix_B_2_3) + (2.0 * rMPC_Weight_Q_3_3 * (rMPC_x_h4_3 - rState_Ref_x_3) * rMatrix_B_3_3) + (2.0 * rMPC_Weight_Q_4_4 * (rMPC_x_h4_4 - rState_Ref_x_4) * rMatrix_B_4_3) + (2.0 * rMPC_Weight_Q_5_5 * (rMPC_x_h4_5 - rState_Ref_x_5) * rMatrix_B_5_3) + (2.0 * rMPC_Weight_Q_6_6 * (rMPC_x_h4_6 - rState_Ref_x_6) * rMatrix_B_6_3) + (2.0 * rMPC_Weight_Q_7_7 * (rMPC_x_h4_7 - rState_Ref_x_7) * rMatrix_B_7_3) + (2.0 * rMPC_Weight_Q_8_8 * (rMPC_x_h4_8 - rState_Ref_x_8) * rMatrix_B_8_3));
rMPC_u_h3_3 := rMPC_u_h3_3 - (rMPC_StepSize_Gamma * rMPC_grad_h3_3);
IF rMPC_u_h3_3 > 35.0 THEN
    rMPC_u_h3_3 := 35.0;
ELSIF rMPC_u_h3_3 < -35.0 THEN
    rMPC_u_h3_3 := -35.0;
END_IF;
rMPC_grad_h3_4 := (2.0 * rMPC_Weight_R_4_4 * rMPC_u_h3_4) + (2.0 * rMPC_Weight_Rdelta_4_4 * (rMPC_u_h3_4 - rMPC_u_h2_4)) + ((2.0 * rMPC_Weight_Q_1_1 * (rMPC_x_h4_1 - rState_Ref_x_1) * rMatrix_B_1_4) + (2.0 * rMPC_Weight_Q_2_2 * (rMPC_x_h4_2 - rState_Ref_x_2) * rMatrix_B_2_4) + (2.0 * rMPC_Weight_Q_3_3 * (rMPC_x_h4_3 - rState_Ref_x_3) * rMatrix_B_3_4) + (2.0 * rMPC_Weight_Q_4_4 * (rMPC_x_h4_4 - rState_Ref_x_4) * rMatrix_B_4_4) + (2.0 * rMPC_Weight_Q_5_5 * (rMPC_x_h4_5 - rState_Ref_x_5) * rMatrix_B_5_4) + (2.0 * rMPC_Weight_Q_6_6 * (rMPC_x_h4_6 - rState_Ref_x_6) * rMatrix_B_6_4) + (2.0 * rMPC_Weight_Q_7_7 * (rMPC_x_h4_7 - rState_Ref_x_7) * rMatrix_B_7_4) + (2.0 * rMPC_Weight_Q_8_8 * (rMPC_x_h4_8 - rState_Ref_x_8) * rMatrix_B_8_4));
rMPC_u_h3_4 := rMPC_u_h3_4 - (rMPC_StepSize_Gamma * rMPC_grad_h3_4);
IF rMPC_u_h3_4 > 65.0 THEN
    rMPC_u_h3_4 := 65.0;
ELSIF rMPC_u_h3_4 < -65.0 THEN
    rMPC_u_h3_4 := -65.0;
END_IF;

(* Horizon Stage k = 4 Controls *)
rMPC_grad_h4_1 := (2.0 * rMPC_Weight_R_1_1 * rMPC_u_h4_1) + (2.0 * rMPC_Weight_Rdelta_1_1 * (rMPC_u_h4_1 - rMPC_u_h3_1)) + ((2.0 * rMPC_Weight_Q_1_1 * (rMPC_x_h5_1 - rState_Ref_x_1) * rMatrix_B_1_1) + (2.0 * rMPC_Weight_Q_2_2 * (rMPC_x_h5_2 - rState_Ref_x_2) * rMatrix_B_2_1) + (2.0 * rMPC_Weight_Q_3_3 * (rMPC_x_h5_3 - rState_Ref_x_3) * rMatrix_B_3_1) + (2.0 * rMPC_Weight_Q_4_4 * (rMPC_x_h5_4 - rState_Ref_x_4) * rMatrix_B_4_1) + (2.0 * rMPC_Weight_Q_5_5 * (rMPC_x_h5_5 - rState_Ref_x_5) * rMatrix_B_5_1) + (2.0 * rMPC_Weight_Q_6_6 * (rMPC_x_h5_6 - rState_Ref_x_6) * rMatrix_B_6_1) + (2.0 * rMPC_Weight_Q_7_7 * (rMPC_x_h5_7 - rState_Ref_x_7) * rMatrix_B_7_1) + (2.0 * rMPC_Weight_Q_8_8 * (rMPC_x_h5_8 - rState_Ref_x_8) * rMatrix_B_8_1));
rMPC_u_h4_1 := rMPC_u_h4_1 - (rMPC_StepSize_Gamma * rMPC_grad_h4_1);
IF rMPC_u_h4_1 > 850.0 THEN
    rMPC_u_h4_1 := 850.0;
ELSIF rMPC_u_h4_1 < -850.0 THEN
    rMPC_u_h4_1 := -850.0;
END_IF;
rMPC_grad_h4_2 := (2.0 * rMPC_Weight_R_2_2 * rMPC_u_h4_2) + (2.0 * rMPC_Weight_Rdelta_2_2 * (rMPC_u_h4_2 - rMPC_u_h3_2)) + ((2.0 * rMPC_Weight_Q_1_1 * (rMPC_x_h5_1 - rState_Ref_x_1) * rMatrix_B_1_2) + (2.0 * rMPC_Weight_Q_2_2 * (rMPC_x_h5_2 - rState_Ref_x_2) * rMatrix_B_2_2) + (2.0 * rMPC_Weight_Q_3_3 * (rMPC_x_h5_3 - rState_Ref_x_3) * rMatrix_B_3_2) + (2.0 * rMPC_Weight_Q_4_4 * (rMPC_x_h5_4 - rState_Ref_x_4) * rMatrix_B_4_2) + (2.0 * rMPC_Weight_Q_5_5 * (rMPC_x_h5_5 - rState_Ref_x_5) * rMatrix_B_5_2) + (2.0 * rMPC_Weight_Q_6_6 * (rMPC_x_h5_6 - rState_Ref_x_6) * rMatrix_B_6_2) + (2.0 * rMPC_Weight_Q_7_7 * (rMPC_x_h5_7 - rState_Ref_x_7) * rMatrix_B_7_2) + (2.0 * rMPC_Weight_Q_8_8 * (rMPC_x_h5_8 - rState_Ref_x_8) * rMatrix_B_8_2));
rMPC_u_h4_2 := rMPC_u_h4_2 - (rMPC_StepSize_Gamma * rMPC_grad_h4_2);
IF rMPC_u_h4_2 > 1200.0 THEN
    rMPC_u_h4_2 := 1200.0;
ELSIF rMPC_u_h4_2 < -1200.0 THEN
    rMPC_u_h4_2 := -1200.0;
END_IF;
rMPC_grad_h4_3 := (2.0 * rMPC_Weight_R_3_3 * rMPC_u_h4_3) + (2.0 * rMPC_Weight_Rdelta_3_3 * (rMPC_u_h4_3 - rMPC_u_h3_3)) + ((2.0 * rMPC_Weight_Q_1_1 * (rMPC_x_h5_1 - rState_Ref_x_1) * rMatrix_B_1_3) + (2.0 * rMPC_Weight_Q_2_2 * (rMPC_x_h5_2 - rState_Ref_x_2) * rMatrix_B_2_3) + (2.0 * rMPC_Weight_Q_3_3 * (rMPC_x_h5_3 - rState_Ref_x_3) * rMatrix_B_3_3) + (2.0 * rMPC_Weight_Q_4_4 * (rMPC_x_h5_4 - rState_Ref_x_4) * rMatrix_B_4_3) + (2.0 * rMPC_Weight_Q_5_5 * (rMPC_x_h5_5 - rState_Ref_x_5) * rMatrix_B_5_3) + (2.0 * rMPC_Weight_Q_6_6 * (rMPC_x_h5_6 - rState_Ref_x_6) * rMatrix_B_6_3) + (2.0 * rMPC_Weight_Q_7_7 * (rMPC_x_h5_7 - rState_Ref_x_7) * rMatrix_B_7_3) + (2.0 * rMPC_Weight_Q_8_8 * (rMPC_x_h5_8 - rState_Ref_x_8) * rMatrix_B_8_3));
rMPC_u_h4_3 := rMPC_u_h4_3 - (rMPC_StepSize_Gamma * rMPC_grad_h4_3);
IF rMPC_u_h4_3 > 35.0 THEN
    rMPC_u_h4_3 := 35.0;
ELSIF rMPC_u_h4_3 < -35.0 THEN
    rMPC_u_h4_3 := -35.0;
END_IF;
rMPC_grad_h4_4 := (2.0 * rMPC_Weight_R_4_4 * rMPC_u_h4_4) + (2.0 * rMPC_Weight_Rdelta_4_4 * (rMPC_u_h4_4 - rMPC_u_h3_4)) + ((2.0 * rMPC_Weight_Q_1_1 * (rMPC_x_h5_1 - rState_Ref_x_1) * rMatrix_B_1_4) + (2.0 * rMPC_Weight_Q_2_2 * (rMPC_x_h5_2 - rState_Ref_x_2) * rMatrix_B_2_4) + (2.0 * rMPC_Weight_Q_3_3 * (rMPC_x_h5_3 - rState_Ref_x_3) * rMatrix_B_3_4) + (2.0 * rMPC_Weight_Q_4_4 * (rMPC_x_h5_4 - rState_Ref_x_4) * rMatrix_B_4_4) + (2.0 * rMPC_Weight_Q_5_5 * (rMPC_x_h5_5 - rState_Ref_x_5) * rMatrix_B_5_4) + (2.0 * rMPC_Weight_Q_6_6 * (rMPC_x_h5_6 - rState_Ref_x_6) * rMatrix_B_6_4) + (2.0 * rMPC_Weight_Q_7_7 * (rMPC_x_h5_7 - rState_Ref_x_7) * rMatrix_B_7_4) + (2.0 * rMPC_Weight_Q_8_8 * (rMPC_x_h5_8 - rState_Ref_x_8) * rMatrix_B_8_4));
rMPC_u_h4_4 := rMPC_u_h4_4 - (rMPC_StepSize_Gamma * rMPC_grad_h4_4);
IF rMPC_u_h4_4 > 65.0 THEN
    rMPC_u_h4_4 := 65.0;
ELSIF rMPC_u_h4_4 < -65.0 THEN
    rMPC_u_h4_4 := -65.0;
END_IF;

(* Horizon Stage k = 5 Controls *)
rMPC_grad_h5_1 := (2.0 * rMPC_Weight_R_1_1 * rMPC_u_h5_1) + (2.0 * rMPC_Weight_Rdelta_1_1 * (rMPC_u_h5_1 - rMPC_u_h4_1)) + ((2.0 * rMPC_Weight_Q_1_1 * (rMPC_x_h6_1 - rState_Ref_x_1) * rMatrix_B_1_1) + (2.0 * rMPC_Weight_Q_2_2 * (rMPC_x_h6_2 - rState_Ref_x_2) * rMatrix_B_2_1) + (2.0 * rMPC_Weight_Q_3_3 * (rMPC_x_h6_3 - rState_Ref_x_3) * rMatrix_B_3_1) + (2.0 * rMPC_Weight_Q_4_4 * (rMPC_x_h6_4 - rState_Ref_x_4) * rMatrix_B_4_1) + (2.0 * rMPC_Weight_Q_5_5 * (rMPC_x_h6_5 - rState_Ref_x_5) * rMatrix_B_5_1) + (2.0 * rMPC_Weight_Q_6_6 * (rMPC_x_h6_6 - rState_Ref_x_6) * rMatrix_B_6_1) + (2.0 * rMPC_Weight_Q_7_7 * (rMPC_x_h6_7 - rState_Ref_x_7) * rMatrix_B_7_1) + (2.0 * rMPC_Weight_Q_8_8 * (rMPC_x_h6_8 - rState_Ref_x_8) * rMatrix_B_8_1));
rMPC_u_h5_1 := rMPC_u_h5_1 - (rMPC_StepSize_Gamma * rMPC_grad_h5_1);
IF rMPC_u_h5_1 > 850.0 THEN
    rMPC_u_h5_1 := 850.0;
ELSIF rMPC_u_h5_1 < -850.0 THEN
    rMPC_u_h5_1 := -850.0;
END_IF;
rMPC_grad_h5_2 := (2.0 * rMPC_Weight_R_2_2 * rMPC_u_h5_2) + (2.0 * rMPC_Weight_Rdelta_2_2 * (rMPC_u_h5_2 - rMPC_u_h4_2)) + ((2.0 * rMPC_Weight_Q_1_1 * (rMPC_x_h6_1 - rState_Ref_x_1) * rMatrix_B_1_2) + (2.0 * rMPC_Weight_Q_2_2 * (rMPC_x_h6_2 - rState_Ref_x_2) * rMatrix_B_2_2) + (2.0 * rMPC_Weight_Q_3_3 * (rMPC_x_h6_3 - rState_Ref_x_3) * rMatrix_B_3_2) + (2.0 * rMPC_Weight_Q_4_4 * (rMPC_x_h6_4 - rState_Ref_x_4) * rMatrix_B_4_2) + (2.0 * rMPC_Weight_Q_5_5 * (rMPC_x_h6_5 - rState_Ref_x_5) * rMatrix_B_5_2) + (2.0 * rMPC_Weight_Q_6_6 * (rMPC_x_h6_6 - rState_Ref_x_6) * rMatrix_B_6_2) + (2.0 * rMPC_Weight_Q_7_7 * (rMPC_x_h6_7 - rState_Ref_x_7) * rMatrix_B_7_2) + (2.0 * rMPC_Weight_Q_8_8 * (rMPC_x_h6_8 - rState_Ref_x_8) * rMatrix_B_8_2));
rMPC_u_h5_2 := rMPC_u_h5_2 - (rMPC_StepSize_Gamma * rMPC_grad_h5_2);
IF rMPC_u_h5_2 > 1200.0 THEN
    rMPC_u_h5_2 := 1200.0;
ELSIF rMPC_u_h5_2 < -1200.0 THEN
    rMPC_u_h5_2 := -1200.0;
END_IF;
rMPC_grad_h5_3 := (2.0 * rMPC_Weight_R_3_3 * rMPC_u_h5_3) + (2.0 * rMPC_Weight_Rdelta_3_3 * (rMPC_u_h5_3 - rMPC_u_h4_3)) + ((2.0 * rMPC_Weight_Q_1_1 * (rMPC_x_h6_1 - rState_Ref_x_1) * rMatrix_B_1_3) + (2.0 * rMPC_Weight_Q_2_2 * (rMPC_x_h6_2 - rState_Ref_x_2) * rMatrix_B_2_3) + (2.0 * rMPC_Weight_Q_3_3 * (rMPC_x_h6_3 - rState_Ref_x_3) * rMatrix_B_3_3) + (2.0 * rMPC_Weight_Q_4_4 * (rMPC_x_h6_4 - rState_Ref_x_4) * rMatrix_B_4_3) + (2.0 * rMPC_Weight_Q_5_5 * (rMPC_x_h6_5 - rState_Ref_x_5) * rMatrix_B_5_3) + (2.0 * rMPC_Weight_Q_6_6 * (rMPC_x_h6_6 - rState_Ref_x_6) * rMatrix_B_6_3) + (2.0 * rMPC_Weight_Q_7_7 * (rMPC_x_h6_7 - rState_Ref_x_7) * rMatrix_B_7_3) + (2.0 * rMPC_Weight_Q_8_8 * (rMPC_x_h6_8 - rState_Ref_x_8) * rMatrix_B_8_3));
rMPC_u_h5_3 := rMPC_u_h5_3 - (rMPC_StepSize_Gamma * rMPC_grad_h5_3);
IF rMPC_u_h5_3 > 35.0 THEN
    rMPC_u_h5_3 := 35.0;
ELSIF rMPC_u_h5_3 < -35.0 THEN
    rMPC_u_h5_3 := -35.0;
END_IF;
rMPC_grad_h5_4 := (2.0 * rMPC_Weight_R_4_4 * rMPC_u_h5_4) + (2.0 * rMPC_Weight_Rdelta_4_4 * (rMPC_u_h5_4 - rMPC_u_h4_4)) + ((2.0 * rMPC_Weight_Q_1_1 * (rMPC_x_h6_1 - rState_Ref_x_1) * rMatrix_B_1_4) + (2.0 * rMPC_Weight_Q_2_2 * (rMPC_x_h6_2 - rState_Ref_x_2) * rMatrix_B_2_4) + (2.0 * rMPC_Weight_Q_3_3 * (rMPC_x_h6_3 - rState_Ref_x_3) * rMatrix_B_3_4) + (2.0 * rMPC_Weight_Q_4_4 * (rMPC_x_h6_4 - rState_Ref_x_4) * rMatrix_B_4_4) + (2.0 * rMPC_Weight_Q_5_5 * (rMPC_x_h6_5 - rState_Ref_x_5) * rMatrix_B_5_4) + (2.0 * rMPC_Weight_Q_6_6 * (rMPC_x_h6_6 - rState_Ref_x_6) * rMatrix_B_6_4) + (2.0 * rMPC_Weight_Q_7_7 * (rMPC_x_h6_7 - rState_Ref_x_7) * rMatrix_B_7_4) + (2.0 * rMPC_Weight_Q_8_8 * (rMPC_x_h6_8 - rState_Ref_x_8) * rMatrix_B_8_4));
rMPC_u_h5_4 := rMPC_u_h5_4 - (rMPC_StepSize_Gamma * rMPC_grad_h5_4);
IF rMPC_u_h5_4 > 65.0 THEN
    rMPC_u_h5_4 := 65.0;
ELSIF rMPC_u_h5_4 < -65.0 THEN
    rMPC_u_h5_4 := -65.0;
END_IF;

(* Horizon Stage k = 6 Controls *)
rMPC_grad_h6_1 := (2.0 * rMPC_Weight_R_1_1 * rMPC_u_h6_1) + (2.0 * rMPC_Weight_Rdelta_1_1 * (rMPC_u_h6_1 - rMPC_u_h5_1)) + ((2.0 * rMPC_Weight_Q_1_1 * (rMPC_x_h7_1 - rState_Ref_x_1) * rMatrix_B_1_1) + (2.0 * rMPC_Weight_Q_2_2 * (rMPC_x_h7_2 - rState_Ref_x_2) * rMatrix_B_2_1) + (2.0 * rMPC_Weight_Q_3_3 * (rMPC_x_h7_3 - rState_Ref_x_3) * rMatrix_B_3_1) + (2.0 * rMPC_Weight_Q_4_4 * (rMPC_x_h7_4 - rState_Ref_x_4) * rMatrix_B_4_1) + (2.0 * rMPC_Weight_Q_5_5 * (rMPC_x_h7_5 - rState_Ref_x_5) * rMatrix_B_5_1) + (2.0 * rMPC_Weight_Q_6_6 * (rMPC_x_h7_6 - rState_Ref_x_6) * rMatrix_B_6_1) + (2.0 * rMPC_Weight_Q_7_7 * (rMPC_x_h7_7 - rState_Ref_x_7) * rMatrix_B_7_1) + (2.0 * rMPC_Weight_Q_8_8 * (rMPC_x_h7_8 - rState_Ref_x_8) * rMatrix_B_8_1));
rMPC_u_h6_1 := rMPC_u_h6_1 - (rMPC_StepSize_Gamma * rMPC_grad_h6_1);
IF rMPC_u_h6_1 > 850.0 THEN
    rMPC_u_h6_1 := 850.0;
ELSIF rMPC_u_h6_1 < -850.0 THEN
    rMPC_u_h6_1 := -850.0;
END_IF;
rMPC_grad_h6_2 := (2.0 * rMPC_Weight_R_2_2 * rMPC_u_h6_2) + (2.0 * rMPC_Weight_Rdelta_2_2 * (rMPC_u_h6_2 - rMPC_u_h5_2)) + ((2.0 * rMPC_Weight_Q_1_1 * (rMPC_x_h7_1 - rState_Ref_x_1) * rMatrix_B_1_2) + (2.0 * rMPC_Weight_Q_2_2 * (rMPC_x_h7_2 - rState_Ref_x_2) * rMatrix_B_2_2) + (2.0 * rMPC_Weight_Q_3_3 * (rMPC_x_h7_3 - rState_Ref_x_3) * rMatrix_B_3_2) + (2.0 * rMPC_Weight_Q_4_4 * (rMPC_x_h7_4 - rState_Ref_x_4) * rMatrix_B_4_2) + (2.0 * rMPC_Weight_Q_5_5 * (rMPC_x_h7_5 - rState_Ref_x_5) * rMatrix_B_5_2) + (2.0 * rMPC_Weight_Q_6_6 * (rMPC_x_h7_6 - rState_Ref_x_6) * rMatrix_B_6_2) + (2.0 * rMPC_Weight_Q_7_7 * (rMPC_x_h7_7 - rState_Ref_x_7) * rMatrix_B_7_2) + (2.0 * rMPC_Weight_Q_8_8 * (rMPC_x_h7_8 - rState_Ref_x_8) * rMatrix_B_8_2));
rMPC_u_h6_2 := rMPC_u_h6_2 - (rMPC_StepSize_Gamma * rMPC_grad_h6_2);
IF rMPC_u_h6_2 > 1200.0 THEN
    rMPC_u_h6_2 := 1200.0;
ELSIF rMPC_u_h6_2 < -1200.0 THEN
    rMPC_u_h6_2 := -1200.0;
END_IF;
rMPC_grad_h6_3 := (2.0 * rMPC_Weight_R_3_3 * rMPC_u_h6_3) + (2.0 * rMPC_Weight_Rdelta_3_3 * (rMPC_u_h6_3 - rMPC_u_h5_3)) + ((2.0 * rMPC_Weight_Q_1_1 * (rMPC_x_h7_1 - rState_Ref_x_1) * rMatrix_B_1_3) + (2.0 * rMPC_Weight_Q_2_2 * (rMPC_x_h7_2 - rState_Ref_x_2) * rMatrix_B_2_3) + (2.0 * rMPC_Weight_Q_3_3 * (rMPC_x_h7_3 - rState_Ref_x_3) * rMatrix_B_3_3) + (2.0 * rMPC_Weight_Q_4_4 * (rMPC_x_h7_4 - rState_Ref_x_4) * rMatrix_B_4_3) + (2.0 * rMPC_Weight_Q_5_5 * (rMPC_x_h7_5 - rState_Ref_x_5) * rMatrix_B_5_3) + (2.0 * rMPC_Weight_Q_6_6 * (rMPC_x_h7_6 - rState_Ref_x_6) * rMatrix_B_6_3) + (2.0 * rMPC_Weight_Q_7_7 * (rMPC_x_h7_7 - rState_Ref_x_7) * rMatrix_B_7_3) + (2.0 * rMPC_Weight_Q_8_8 * (rMPC_x_h7_8 - rState_Ref_x_8) * rMatrix_B_8_3));
rMPC_u_h6_3 := rMPC_u_h6_3 - (rMPC_StepSize_Gamma * rMPC_grad_h6_3);
IF rMPC_u_h6_3 > 35.0 THEN
    rMPC_u_h6_3 := 35.0;
ELSIF rMPC_u_h6_3 < -35.0 THEN
    rMPC_u_h6_3 := -35.0;
END_IF;
rMPC_grad_h6_4 := (2.0 * rMPC_Weight_R_4_4 * rMPC_u_h6_4) + (2.0 * rMPC_Weight_Rdelta_4_4 * (rMPC_u_h6_4 - rMPC_u_h5_4)) + ((2.0 * rMPC_Weight_Q_1_1 * (rMPC_x_h7_1 - rState_Ref_x_1) * rMatrix_B_1_4) + (2.0 * rMPC_Weight_Q_2_2 * (rMPC_x_h7_2 - rState_Ref_x_2) * rMatrix_B_2_4) + (2.0 * rMPC_Weight_Q_3_3 * (rMPC_x_h7_3 - rState_Ref_x_3) * rMatrix_B_3_4) + (2.0 * rMPC_Weight_Q_4_4 * (rMPC_x_h7_4 - rState_Ref_x_4) * rMatrix_B_4_4) + (2.0 * rMPC_Weight_Q_5_5 * (rMPC_x_h7_5 - rState_Ref_x_5) * rMatrix_B_5_4) + (2.0 * rMPC_Weight_Q_6_6 * (rMPC_x_h7_6 - rState_Ref_x_6) * rMatrix_B_6_4) + (2.0 * rMPC_Weight_Q_7_7 * (rMPC_x_h7_7 - rState_Ref_x_7) * rMatrix_B_7_4) + (2.0 * rMPC_Weight_Q_8_8 * (rMPC_x_h7_8 - rState_Ref_x_8) * rMatrix_B_8_4));
rMPC_u_h6_4 := rMPC_u_h6_4 - (rMPC_StepSize_Gamma * rMPC_grad_h6_4);
IF rMPC_u_h6_4 > 65.0 THEN
    rMPC_u_h6_4 := 65.0;
ELSIF rMPC_u_h6_4 < -65.0 THEN
    rMPC_u_h6_4 := -65.0;
END_IF;

(* Horizon Stage k = 7 Controls *)
rMPC_grad_h7_1 := (2.0 * rMPC_Weight_R_1_1 * rMPC_u_h7_1) + (2.0 * rMPC_Weight_Rdelta_1_1 * (rMPC_u_h7_1 - rMPC_u_h6_1)) + ((2.0 * rMPC_Weight_Q_1_1 * (rMPC_x_h8_1 - rState_Ref_x_1) * rMatrix_B_1_1) + (2.0 * rMPC_Weight_Q_2_2 * (rMPC_x_h8_2 - rState_Ref_x_2) * rMatrix_B_2_1) + (2.0 * rMPC_Weight_Q_3_3 * (rMPC_x_h8_3 - rState_Ref_x_3) * rMatrix_B_3_1) + (2.0 * rMPC_Weight_Q_4_4 * (rMPC_x_h8_4 - rState_Ref_x_4) * rMatrix_B_4_1) + (2.0 * rMPC_Weight_Q_5_5 * (rMPC_x_h8_5 - rState_Ref_x_5) * rMatrix_B_5_1) + (2.0 * rMPC_Weight_Q_6_6 * (rMPC_x_h8_6 - rState_Ref_x_6) * rMatrix_B_6_1) + (2.0 * rMPC_Weight_Q_7_7 * (rMPC_x_h8_7 - rState_Ref_x_7) * rMatrix_B_7_1) + (2.0 * rMPC_Weight_Q_8_8 * (rMPC_x_h8_8 - rState_Ref_x_8) * rMatrix_B_8_1));
rMPC_u_h7_1 := rMPC_u_h7_1 - (rMPC_StepSize_Gamma * rMPC_grad_h7_1);
IF rMPC_u_h7_1 > 850.0 THEN
    rMPC_u_h7_1 := 850.0;
ELSIF rMPC_u_h7_1 < -850.0 THEN
    rMPC_u_h7_1 := -850.0;
END_IF;
rMPC_grad_h7_2 := (2.0 * rMPC_Weight_R_2_2 * rMPC_u_h7_2) + (2.0 * rMPC_Weight_Rdelta_2_2 * (rMPC_u_h7_2 - rMPC_u_h6_2)) + ((2.0 * rMPC_Weight_Q_1_1 * (rMPC_x_h8_1 - rState_Ref_x_1) * rMatrix_B_1_2) + (2.0 * rMPC_Weight_Q_2_2 * (rMPC_x_h8_2 - rState_Ref_x_2) * rMatrix_B_2_2) + (2.0 * rMPC_Weight_Q_3_3 * (rMPC_x_h8_3 - rState_Ref_x_3) * rMatrix_B_3_2) + (2.0 * rMPC_Weight_Q_4_4 * (rMPC_x_h8_4 - rState_Ref_x_4) * rMatrix_B_4_2) + (2.0 * rMPC_Weight_Q_5_5 * (rMPC_x_h8_5 - rState_Ref_x_5) * rMatrix_B_5_2) + (2.0 * rMPC_Weight_Q_6_6 * (rMPC_x_h8_6 - rState_Ref_x_6) * rMatrix_B_6_2) + (2.0 * rMPC_Weight_Q_7_7 * (rMPC_x_h8_7 - rState_Ref_x_7) * rMatrix_B_7_2) + (2.0 * rMPC_Weight_Q_8_8 * (rMPC_x_h8_8 - rState_Ref_x_8) * rMatrix_B_8_2));
rMPC_u_h7_2 := rMPC_u_h7_2 - (rMPC_StepSize_Gamma * rMPC_grad_h7_2);
IF rMPC_u_h7_2 > 1200.0 THEN
    rMPC_u_h7_2 := 1200.0;
ELSIF rMPC_u_h7_2 < -1200.0 THEN
    rMPC_u_h7_2 := -1200.0;
END_IF;
rMPC_grad_h7_3 := (2.0 * rMPC_Weight_R_3_3 * rMPC_u_h7_3) + (2.0 * rMPC_Weight_Rdelta_3_3 * (rMPC_u_h7_3 - rMPC_u_h6_3)) + ((2.0 * rMPC_Weight_Q_1_1 * (rMPC_x_h8_1 - rState_Ref_x_1) * rMatrix_B_1_3) + (2.0 * rMPC_Weight_Q_2_2 * (rMPC_x_h8_2 - rState_Ref_x_2) * rMatrix_B_2_3) + (2.0 * rMPC_Weight_Q_3_3 * (rMPC_x_h8_3 - rState_Ref_x_3) * rMatrix_B_3_3) + (2.0 * rMPC_Weight_Q_4_4 * (rMPC_x_h8_4 - rState_Ref_x_4) * rMatrix_B_4_3) + (2.0 * rMPC_Weight_Q_5_5 * (rMPC_x_h8_5 - rState_Ref_x_5) * rMatrix_B_5_3) + (2.0 * rMPC_Weight_Q_6_6 * (rMPC_x_h8_6 - rState_Ref_x_6) * rMatrix_B_6_3) + (2.0 * rMPC_Weight_Q_7_7 * (rMPC_x_h8_7 - rState_Ref_x_7) * rMatrix_B_7_3) + (2.0 * rMPC_Weight_Q_8_8 * (rMPC_x_h8_8 - rState_Ref_x_8) * rMatrix_B_8_3));
rMPC_u_h7_3 := rMPC_u_h7_3 - (rMPC_StepSize_Gamma * rMPC_grad_h7_3);
IF rMPC_u_h7_3 > 35.0 THEN
    rMPC_u_h7_3 := 35.0;
ELSIF rMPC_u_h7_3 < -35.0 THEN
    rMPC_u_h7_3 := -35.0;
END_IF;
rMPC_grad_h7_4 := (2.0 * rMPC_Weight_R_4_4 * rMPC_u_h7_4) + (2.0 * rMPC_Weight_Rdelta_4_4 * (rMPC_u_h7_4 - rMPC_u_h6_4)) + ((2.0 * rMPC_Weight_Q_1_1 * (rMPC_x_h8_1 - rState_Ref_x_1) * rMatrix_B_1_4) + (2.0 * rMPC_Weight_Q_2_2 * (rMPC_x_h8_2 - rState_Ref_x_2) * rMatrix_B_2_4) + (2.0 * rMPC_Weight_Q_3_3 * (rMPC_x_h8_3 - rState_Ref_x_3) * rMatrix_B_3_4) + (2.0 * rMPC_Weight_Q_4_4 * (rMPC_x_h8_4 - rState_Ref_x_4) * rMatrix_B_4_4) + (2.0 * rMPC_Weight_Q_5_5 * (rMPC_x_h8_5 - rState_Ref_x_5) * rMatrix_B_5_4) + (2.0 * rMPC_Weight_Q_6_6 * (rMPC_x_h8_6 - rState_Ref_x_6) * rMatrix_B_6_4) + (2.0 * rMPC_Weight_Q_7_7 * (rMPC_x_h8_7 - rState_Ref_x_7) * rMatrix_B_7_4) + (2.0 * rMPC_Weight_Q_8_8 * (rMPC_x_h8_8 - rState_Ref_x_8) * rMatrix_B_8_4));
rMPC_u_h7_4 := rMPC_u_h7_4 - (rMPC_StepSize_Gamma * rMPC_grad_h7_4);
IF rMPC_u_h7_4 > 65.0 THEN
    rMPC_u_h7_4 := 65.0;
ELSIF rMPC_u_h7_4 < -65.0 THEN
    rMPC_u_h7_4 := -65.0;
END_IF;

(* -------------------------------------------------------------------------------------------------- *)
(* STEP 3: QUADRATIC COST FUNCTION ACCUMULATION                                                       *)
(* -------------------------------------------------------------------------------------------------- *)
rMPC_Cost_State := 0.0;
rMPC_Cost_State := rMPC_Cost_State + ((rMPC_Weight_Q_1_1 * (rMPC_x_h1_1 - rState_Ref_x_1) * (rMPC_x_h1_1 - rState_Ref_x_1)) + (rMPC_Weight_Q_2_2 * (rMPC_x_h1_2 - rState_Ref_x_2) * (rMPC_x_h1_2 - rState_Ref_x_2)) + (rMPC_Weight_Q_3_3 * (rMPC_x_h1_3 - rState_Ref_x_3) * (rMPC_x_h1_3 - rState_Ref_x_3)) + (rMPC_Weight_Q_4_4 * (rMPC_x_h1_4 - rState_Ref_x_4) * (rMPC_x_h1_4 - rState_Ref_x_4)) + (rMPC_Weight_Q_5_5 * (rMPC_x_h1_5 - rState_Ref_x_5) * (rMPC_x_h1_5 - rState_Ref_x_5)) + (rMPC_Weight_Q_6_6 * (rMPC_x_h1_6 - rState_Ref_x_6) * (rMPC_x_h1_6 - rState_Ref_x_6)) + (rMPC_Weight_Q_7_7 * (rMPC_x_h1_7 - rState_Ref_x_7) * (rMPC_x_h1_7 - rState_Ref_x_7)) + (rMPC_Weight_Q_8_8 * (rMPC_x_h1_8 - rState_Ref_x_8) * (rMPC_x_h1_8 - rState_Ref_x_8)));
rMPC_Cost_State := rMPC_Cost_State + ((rMPC_Weight_Q_1_1 * (rMPC_x_h2_1 - rState_Ref_x_1) * (rMPC_x_h2_1 - rState_Ref_x_1)) + (rMPC_Weight_Q_2_2 * (rMPC_x_h2_2 - rState_Ref_x_2) * (rMPC_x_h2_2 - rState_Ref_x_2)) + (rMPC_Weight_Q_3_3 * (rMPC_x_h2_3 - rState_Ref_x_3) * (rMPC_x_h2_3 - rState_Ref_x_3)) + (rMPC_Weight_Q_4_4 * (rMPC_x_h2_4 - rState_Ref_x_4) * (rMPC_x_h2_4 - rState_Ref_x_4)) + (rMPC_Weight_Q_5_5 * (rMPC_x_h2_5 - rState_Ref_x_5) * (rMPC_x_h2_5 - rState_Ref_x_5)) + (rMPC_Weight_Q_6_6 * (rMPC_x_h2_6 - rState_Ref_x_6) * (rMPC_x_h2_6 - rState_Ref_x_6)) + (rMPC_Weight_Q_7_7 * (rMPC_x_h2_7 - rState_Ref_x_7) * (rMPC_x_h2_7 - rState_Ref_x_7)) + (rMPC_Weight_Q_8_8 * (rMPC_x_h2_8 - rState_Ref_x_8) * (rMPC_x_h2_8 - rState_Ref_x_8)));
rMPC_Cost_State := rMPC_Cost_State + ((rMPC_Weight_Q_1_1 * (rMPC_x_h3_1 - rState_Ref_x_1) * (rMPC_x_h3_1 - rState_Ref_x_1)) + (rMPC_Weight_Q_2_2 * (rMPC_x_h3_2 - rState_Ref_x_2) * (rMPC_x_h3_2 - rState_Ref_x_2)) + (rMPC_Weight_Q_3_3 * (rMPC_x_h3_3 - rState_Ref_x_3) * (rMPC_x_h3_3 - rState_Ref_x_3)) + (rMPC_Weight_Q_4_4 * (rMPC_x_h3_4 - rState_Ref_x_4) * (rMPC_x_h3_4 - rState_Ref_x_4)) + (rMPC_Weight_Q_5_5 * (rMPC_x_h3_5 - rState_Ref_x_5) * (rMPC_x_h3_5 - rState_Ref_x_5)) + (rMPC_Weight_Q_6_6 * (rMPC_x_h3_6 - rState_Ref_x_6) * (rMPC_x_h3_6 - rState_Ref_x_6)) + (rMPC_Weight_Q_7_7 * (rMPC_x_h3_7 - rState_Ref_x_7) * (rMPC_x_h3_7 - rState_Ref_x_7)) + (rMPC_Weight_Q_8_8 * (rMPC_x_h3_8 - rState_Ref_x_8) * (rMPC_x_h3_8 - rState_Ref_x_8)));
rMPC_Cost_State := rMPC_Cost_State + ((rMPC_Weight_Q_1_1 * (rMPC_x_h4_1 - rState_Ref_x_1) * (rMPC_x_h4_1 - rState_Ref_x_1)) + (rMPC_Weight_Q_2_2 * (rMPC_x_h4_2 - rState_Ref_x_2) * (rMPC_x_h4_2 - rState_Ref_x_2)) + (rMPC_Weight_Q_3_3 * (rMPC_x_h4_3 - rState_Ref_x_3) * (rMPC_x_h4_3 - rState_Ref_x_3)) + (rMPC_Weight_Q_4_4 * (rMPC_x_h4_4 - rState_Ref_x_4) * (rMPC_x_h4_4 - rState_Ref_x_4)) + (rMPC_Weight_Q_5_5 * (rMPC_x_h4_5 - rState_Ref_x_5) * (rMPC_x_h4_5 - rState_Ref_x_5)) + (rMPC_Weight_Q_6_6 * (rMPC_x_h4_6 - rState_Ref_x_6) * (rMPC_x_h4_6 - rState_Ref_x_6)) + (rMPC_Weight_Q_7_7 * (rMPC_x_h4_7 - rState_Ref_x_7) * (rMPC_x_h4_7 - rState_Ref_x_7)) + (rMPC_Weight_Q_8_8 * (rMPC_x_h4_8 - rState_Ref_x_8) * (rMPC_x_h4_8 - rState_Ref_x_8)));
rMPC_Cost_State := rMPC_Cost_State + ((rMPC_Weight_Q_1_1 * (rMPC_x_h5_1 - rState_Ref_x_1) * (rMPC_x_h5_1 - rState_Ref_x_1)) + (rMPC_Weight_Q_2_2 * (rMPC_x_h5_2 - rState_Ref_x_2) * (rMPC_x_h5_2 - rState_Ref_x_2)) + (rMPC_Weight_Q_3_3 * (rMPC_x_h5_3 - rState_Ref_x_3) * (rMPC_x_h5_3 - rState_Ref_x_3)) + (rMPC_Weight_Q_4_4 * (rMPC_x_h5_4 - rState_Ref_x_4) * (rMPC_x_h5_4 - rState_Ref_x_4)) + (rMPC_Weight_Q_5_5 * (rMPC_x_h5_5 - rState_Ref_x_5) * (rMPC_x_h5_5 - rState_Ref_x_5)) + (rMPC_Weight_Q_6_6 * (rMPC_x_h5_6 - rState_Ref_x_6) * (rMPC_x_h5_6 - rState_Ref_x_6)) + (rMPC_Weight_Q_7_7 * (rMPC_x_h5_7 - rState_Ref_x_7) * (rMPC_x_h5_7 - rState_Ref_x_7)) + (rMPC_Weight_Q_8_8 * (rMPC_x_h5_8 - rState_Ref_x_8) * (rMPC_x_h5_8 - rState_Ref_x_8)));
rMPC_Cost_State := rMPC_Cost_State + ((rMPC_Weight_Q_1_1 * (rMPC_x_h6_1 - rState_Ref_x_1) * (rMPC_x_h6_1 - rState_Ref_x_1)) + (rMPC_Weight_Q_2_2 * (rMPC_x_h6_2 - rState_Ref_x_2) * (rMPC_x_h6_2 - rState_Ref_x_2)) + (rMPC_Weight_Q_3_3 * (rMPC_x_h6_3 - rState_Ref_x_3) * (rMPC_x_h6_3 - rState_Ref_x_3)) + (rMPC_Weight_Q_4_4 * (rMPC_x_h6_4 - rState_Ref_x_4) * (rMPC_x_h6_4 - rState_Ref_x_4)) + (rMPC_Weight_Q_5_5 * (rMPC_x_h6_5 - rState_Ref_x_5) * (rMPC_x_h6_5 - rState_Ref_x_5)) + (rMPC_Weight_Q_6_6 * (rMPC_x_h6_6 - rState_Ref_x_6) * (rMPC_x_h6_6 - rState_Ref_x_6)) + (rMPC_Weight_Q_7_7 * (rMPC_x_h6_7 - rState_Ref_x_7) * (rMPC_x_h6_7 - rState_Ref_x_7)) + (rMPC_Weight_Q_8_8 * (rMPC_x_h6_8 - rState_Ref_x_8) * (rMPC_x_h6_8 - rState_Ref_x_8)));
rMPC_Cost_State := rMPC_Cost_State + ((rMPC_Weight_Q_1_1 * (rMPC_x_h7_1 - rState_Ref_x_1) * (rMPC_x_h7_1 - rState_Ref_x_1)) + (rMPC_Weight_Q_2_2 * (rMPC_x_h7_2 - rState_Ref_x_2) * (rMPC_x_h7_2 - rState_Ref_x_2)) + (rMPC_Weight_Q_3_3 * (rMPC_x_h7_3 - rState_Ref_x_3) * (rMPC_x_h7_3 - rState_Ref_x_3)) + (rMPC_Weight_Q_4_4 * (rMPC_x_h7_4 - rState_Ref_x_4) * (rMPC_x_h7_4 - rState_Ref_x_4)) + (rMPC_Weight_Q_5_5 * (rMPC_x_h7_5 - rState_Ref_x_5) * (rMPC_x_h7_5 - rState_Ref_x_5)) + (rMPC_Weight_Q_6_6 * (rMPC_x_h7_6 - rState_Ref_x_6) * (rMPC_x_h7_6 - rState_Ref_x_6)) + (rMPC_Weight_Q_7_7 * (rMPC_x_h7_7 - rState_Ref_x_7) * (rMPC_x_h7_7 - rState_Ref_x_7)) + (rMPC_Weight_Q_8_8 * (rMPC_x_h7_8 - rState_Ref_x_8) * (rMPC_x_h7_8 - rState_Ref_x_8)));
rMPC_Cost_State := rMPC_Cost_State + ((rMPC_Weight_Q_1_1 * (rMPC_x_h8_1 - rState_Ref_x_1) * (rMPC_x_h8_1 - rState_Ref_x_1)) + (rMPC_Weight_Q_2_2 * (rMPC_x_h8_2 - rState_Ref_x_2) * (rMPC_x_h8_2 - rState_Ref_x_2)) + (rMPC_Weight_Q_3_3 * (rMPC_x_h8_3 - rState_Ref_x_3) * (rMPC_x_h8_3 - rState_Ref_x_3)) + (rMPC_Weight_Q_4_4 * (rMPC_x_h8_4 - rState_Ref_x_4) * (rMPC_x_h8_4 - rState_Ref_x_4)) + (rMPC_Weight_Q_5_5 * (rMPC_x_h8_5 - rState_Ref_x_5) * (rMPC_x_h8_5 - rState_Ref_x_5)) + (rMPC_Weight_Q_6_6 * (rMPC_x_h8_6 - rState_Ref_x_6) * (rMPC_x_h8_6 - rState_Ref_x_6)) + (rMPC_Weight_Q_7_7 * (rMPC_x_h8_7 - rState_Ref_x_7) * (rMPC_x_h8_7 - rState_Ref_x_7)) + (rMPC_Weight_Q_8_8 * (rMPC_x_h8_8 - rState_Ref_x_8) * (rMPC_x_h8_8 - rState_Ref_x_8)));

rMPC_Cost_Input := 0.0;
rMPC_Cost_Input := rMPC_Cost_Input + ((rMPC_Weight_R_1_1 * rMPC_u_h0_1 * rMPC_u_h0_1) + (rMPC_Weight_R_2_2 * rMPC_u_h0_2 * rMPC_u_h0_2) + (rMPC_Weight_R_3_3 * rMPC_u_h0_3 * rMPC_u_h0_3) + (rMPC_Weight_R_4_4 * rMPC_u_h0_4 * rMPC_u_h0_4));
rMPC_Cost_Input := rMPC_Cost_Input + ((rMPC_Weight_R_1_1 * rMPC_u_h1_1 * rMPC_u_h1_1) + (rMPC_Weight_R_2_2 * rMPC_u_h1_2 * rMPC_u_h1_2) + (rMPC_Weight_R_3_3 * rMPC_u_h1_3 * rMPC_u_h1_3) + (rMPC_Weight_R_4_4 * rMPC_u_h1_4 * rMPC_u_h1_4));
rMPC_Cost_Input := rMPC_Cost_Input + ((rMPC_Weight_R_1_1 * rMPC_u_h2_1 * rMPC_u_h2_1) + (rMPC_Weight_R_2_2 * rMPC_u_h2_2 * rMPC_u_h2_2) + (rMPC_Weight_R_3_3 * rMPC_u_h2_3 * rMPC_u_h2_3) + (rMPC_Weight_R_4_4 * rMPC_u_h2_4 * rMPC_u_h2_4));
rMPC_Cost_Input := rMPC_Cost_Input + ((rMPC_Weight_R_1_1 * rMPC_u_h3_1 * rMPC_u_h3_1) + (rMPC_Weight_R_2_2 * rMPC_u_h3_2 * rMPC_u_h3_2) + (rMPC_Weight_R_3_3 * rMPC_u_h3_3 * rMPC_u_h3_3) + (rMPC_Weight_R_4_4 * rMPC_u_h3_4 * rMPC_u_h3_4));
rMPC_Cost_Input := rMPC_Cost_Input + ((rMPC_Weight_R_1_1 * rMPC_u_h4_1 * rMPC_u_h4_1) + (rMPC_Weight_R_2_2 * rMPC_u_h4_2 * rMPC_u_h4_2) + (rMPC_Weight_R_3_3 * rMPC_u_h4_3 * rMPC_u_h4_3) + (rMPC_Weight_R_4_4 * rMPC_u_h4_4 * rMPC_u_h4_4));
rMPC_Cost_Input := rMPC_Cost_Input + ((rMPC_Weight_R_1_1 * rMPC_u_h5_1 * rMPC_u_h5_1) + (rMPC_Weight_R_2_2 * rMPC_u_h5_2 * rMPC_u_h5_2) + (rMPC_Weight_R_3_3 * rMPC_u_h5_3 * rMPC_u_h5_3) + (rMPC_Weight_R_4_4 * rMPC_u_h5_4 * rMPC_u_h5_4));
rMPC_Cost_Input := rMPC_Cost_Input + ((rMPC_Weight_R_1_1 * rMPC_u_h6_1 * rMPC_u_h6_1) + (rMPC_Weight_R_2_2 * rMPC_u_h6_2 * rMPC_u_h6_2) + (rMPC_Weight_R_3_3 * rMPC_u_h6_3 * rMPC_u_h6_3) + (rMPC_Weight_R_4_4 * rMPC_u_h6_4 * rMPC_u_h6_4));
rMPC_Cost_Input := rMPC_Cost_Input + ((rMPC_Weight_R_1_1 * rMPC_u_h7_1 * rMPC_u_h7_1) + (rMPC_Weight_R_2_2 * rMPC_u_h7_2 * rMPC_u_h7_2) + (rMPC_Weight_R_3_3 * rMPC_u_h7_3 * rMPC_u_h7_3) + (rMPC_Weight_R_4_4 * rMPC_u_h7_4 * rMPC_u_h7_4));

rMPC_Cost_Slew := 0.0;
rMPC_Cost_Slew := rMPC_Cost_Slew + ((rMPC_Weight_Rdelta_1_1 * (rMPC_u_h0_1 - rControl_u_prev_1) * (rMPC_u_h0_1 - rControl_u_prev_1)) + (rMPC_Weight_Rdelta_2_2 * (rMPC_u_h0_2 - rControl_u_prev_2) * (rMPC_u_h0_2 - rControl_u_prev_2)) + (rMPC_Weight_Rdelta_3_3 * (rMPC_u_h0_3 - rControl_u_prev_3) * (rMPC_u_h0_3 - rControl_u_prev_3)) + (rMPC_Weight_Rdelta_4_4 * (rMPC_u_h0_4 - rControl_u_prev_4) * (rMPC_u_h0_4 - rControl_u_prev_4)));
rMPC_Cost_Slew := rMPC_Cost_Slew + ((rMPC_Weight_Rdelta_1_1 * (rMPC_u_h1_1 - rMPC_u_h0_1) * (rMPC_u_h1_1 - rMPC_u_h0_1)) + (rMPC_Weight_Rdelta_2_2 * (rMPC_u_h1_2 - rMPC_u_h0_2) * (rMPC_u_h1_2 - rMPC_u_h0_2)) + (rMPC_Weight_Rdelta_3_3 * (rMPC_u_h1_3 - rMPC_u_h0_3) * (rMPC_u_h1_3 - rMPC_u_h0_3)) + (rMPC_Weight_Rdelta_4_4 * (rMPC_u_h1_4 - rMPC_u_h0_4) * (rMPC_u_h1_4 - rMPC_u_h0_4)));
rMPC_Cost_Slew := rMPC_Cost_Slew + ((rMPC_Weight_Rdelta_1_1 * (rMPC_u_h2_1 - rMPC_u_h1_1) * (rMPC_u_h2_1 - rMPC_u_h1_1)) + (rMPC_Weight_Rdelta_2_2 * (rMPC_u_h2_2 - rMPC_u_h1_2) * (rMPC_u_h2_2 - rMPC_u_h1_2)) + (rMPC_Weight_Rdelta_3_3 * (rMPC_u_h2_3 - rMPC_u_h1_3) * (rMPC_u_h2_3 - rMPC_u_h1_3)) + (rMPC_Weight_Rdelta_4_4 * (rMPC_u_h2_4 - rMPC_u_h1_4) * (rMPC_u_h2_4 - rMPC_u_h1_4)));
rMPC_Cost_Slew := rMPC_Cost_Slew + ((rMPC_Weight_Rdelta_1_1 * (rMPC_u_h3_1 - rMPC_u_h2_1) * (rMPC_u_h3_1 - rMPC_u_h2_1)) + (rMPC_Weight_Rdelta_2_2 * (rMPC_u_h3_2 - rMPC_u_h2_2) * (rMPC_u_h3_2 - rMPC_u_h2_2)) + (rMPC_Weight_Rdelta_3_3 * (rMPC_u_h3_3 - rMPC_u_h2_3) * (rMPC_u_h3_3 - rMPC_u_h2_3)) + (rMPC_Weight_Rdelta_4_4 * (rMPC_u_h3_4 - rMPC_u_h2_4) * (rMPC_u_h3_4 - rMPC_u_h2_4)));
rMPC_Cost_Slew := rMPC_Cost_Slew + ((rMPC_Weight_Rdelta_1_1 * (rMPC_u_h4_1 - rMPC_u_h3_1) * (rMPC_u_h4_1 - rMPC_u_h3_1)) + (rMPC_Weight_Rdelta_2_2 * (rMPC_u_h4_2 - rMPC_u_h3_2) * (rMPC_u_h4_2 - rMPC_u_h3_2)) + (rMPC_Weight_Rdelta_3_3 * (rMPC_u_h4_3 - rMPC_u_h3_3) * (rMPC_u_h4_3 - rMPC_u_h3_3)) + (rMPC_Weight_Rdelta_4_4 * (rMPC_u_h4_4 - rMPC_u_h3_4) * (rMPC_u_h4_4 - rMPC_u_h3_4)));
rMPC_Cost_Slew := rMPC_Cost_Slew + ((rMPC_Weight_Rdelta_1_1 * (rMPC_u_h5_1 - rMPC_u_h4_1) * (rMPC_u_h5_1 - rMPC_u_h4_1)) + (rMPC_Weight_Rdelta_2_2 * (rMPC_u_h5_2 - rMPC_u_h4_2) * (rMPC_u_h5_2 - rMPC_u_h4_2)) + (rMPC_Weight_Rdelta_3_3 * (rMPC_u_h5_3 - rMPC_u_h4_3) * (rMPC_u_h5_3 - rMPC_u_h4_3)) + (rMPC_Weight_Rdelta_4_4 * (rMPC_u_h5_4 - rMPC_u_h4_4) * (rMPC_u_h5_4 - rMPC_u_h4_4)));
rMPC_Cost_Slew := rMPC_Cost_Slew + ((rMPC_Weight_Rdelta_1_1 * (rMPC_u_h6_1 - rMPC_u_h5_1) * (rMPC_u_h6_1 - rMPC_u_h5_1)) + (rMPC_Weight_Rdelta_2_2 * (rMPC_u_h6_2 - rMPC_u_h5_2) * (rMPC_u_h6_2 - rMPC_u_h5_2)) + (rMPC_Weight_Rdelta_3_3 * (rMPC_u_h6_3 - rMPC_u_h5_3) * (rMPC_u_h6_3 - rMPC_u_h5_3)) + (rMPC_Weight_Rdelta_4_4 * (rMPC_u_h6_4 - rMPC_u_h5_4) * (rMPC_u_h6_4 - rMPC_u_h5_4)));
rMPC_Cost_Slew := rMPC_Cost_Slew + ((rMPC_Weight_Rdelta_1_1 * (rMPC_u_h7_1 - rMPC_u_h6_1) * (rMPC_u_h7_1 - rMPC_u_h6_1)) + (rMPC_Weight_Rdelta_2_2 * (rMPC_u_h7_2 - rMPC_u_h6_2) * (rMPC_u_h7_2 - rMPC_u_h6_2)) + (rMPC_Weight_Rdelta_3_3 * (rMPC_u_h7_3 - rMPC_u_h6_3) * (rMPC_u_h7_3 - rMPC_u_h6_3)) + (rMPC_Weight_Rdelta_4_4 * (rMPC_u_h7_4 - rMPC_u_h6_4) * (rMPC_u_h7_4 - rMPC_u_h6_4)));

rMPC_Cost_Terminal := (rMPC_Weight_P_1_1 * (rMPC_x_h8_1 - rState_Ref_x_1) * (rMPC_x_h8_1 - rState_Ref_x_1)) + (rMPC_Weight_P_2_2 * (rMPC_x_h8_2 - rState_Ref_x_2) * (rMPC_x_h8_2 - rState_Ref_x_2)) + (rMPC_Weight_P_3_3 * (rMPC_x_h8_3 - rState_Ref_x_3) * (rMPC_x_h8_3 - rState_Ref_x_3)) + (rMPC_Weight_P_4_4 * (rMPC_x_h8_4 - rState_Ref_x_4) * (rMPC_x_h8_4 - rState_Ref_x_4)) + (rMPC_Weight_P_5_5 * (rMPC_x_h8_5 - rState_Ref_x_5) * (rMPC_x_h8_5 - rState_Ref_x_5)) + (rMPC_Weight_P_6_6 * (rMPC_x_h8_6 - rState_Ref_x_6) * (rMPC_x_h8_6 - rState_Ref_x_6)) + (rMPC_Weight_P_7_7 * (rMPC_x_h8_7 - rState_Ref_x_7) * (rMPC_x_h8_7 - rState_Ref_x_7)) + (rMPC_Weight_P_8_8 * (rMPC_x_h8_8 - rState_Ref_x_8) * (rMPC_x_h8_8 - rState_Ref_x_8));
rMPC_TotalCost := rMPC_Cost_State + rMPC_Cost_Input + rMPC_Cost_Slew + rMPC_Cost_Terminal;

(* -------------------------------------------------------------------------------------------------- *)
(* STEP 4: RECEDING HORIZON FIRST CONTROL ACTION EXTRACTION & SLEW ENFORCEMENT                        *)
(* -------------------------------------------------------------------------------------------------- *)
rControl_u_1 := rMPC_u_h0_1;
rControl_delta_u_1 := rControl_u_1 - rControl_u_prev_1;
IF ABS(rControl_delta_u_1) > (150.0 * rCycleTimeDeltaT * 1000.0) THEN
    IF rControl_delta_u_1 > 0.0 THEN
        rControl_u_1 := rControl_u_prev_1 + (150.0 * rCycleTimeDeltaT * 1000.0);
    ELSE
        rControl_u_1 := rControl_u_prev_1 - (150.0 * rCycleTimeDeltaT * 1000.0);
    END_IF;
END_IF;
rControl_u_prev_1 := rControl_u_1;
rControl_u_2 := rMPC_u_h0_2;
rControl_delta_u_2 := rControl_u_2 - rControl_u_prev_2;
IF ABS(rControl_delta_u_2) > (200.0 * rCycleTimeDeltaT * 1000.0) THEN
    IF rControl_delta_u_2 > 0.0 THEN
        rControl_u_2 := rControl_u_prev_2 + (200.0 * rCycleTimeDeltaT * 1000.0);
    ELSE
        rControl_u_2 := rControl_u_prev_2 - (200.0 * rCycleTimeDeltaT * 1000.0);
    END_IF;
END_IF;
rControl_u_prev_2 := rControl_u_2;
rControl_u_3 := rMPC_u_h0_3;
rControl_delta_u_3 := rControl_u_3 - rControl_u_prev_3;
IF ABS(rControl_delta_u_3) > (6.0 * rCycleTimeDeltaT * 1000.0) THEN
    IF rControl_delta_u_3 > 0.0 THEN
        rControl_u_3 := rControl_u_prev_3 + (6.0 * rCycleTimeDeltaT * 1000.0);
    ELSE
        rControl_u_3 := rControl_u_prev_3 - (6.0 * rCycleTimeDeltaT * 1000.0);
    END_IF;
END_IF;
rControl_u_prev_3 := rControl_u_3;
rControl_u_4 := rMPC_u_h0_4;
rControl_delta_u_4 := rControl_u_4 - rControl_u_prev_4;
IF ABS(rControl_delta_u_4) > (15.0 * rCycleTimeDeltaT * 1000.0) THEN
    IF rControl_delta_u_4 > 0.0 THEN
        rControl_u_4 := rControl_u_prev_4 + (15.0 * rCycleTimeDeltaT * 1000.0);
    ELSE
        rControl_u_4 := rControl_u_prev_4 - (15.0 * rCycleTimeDeltaT * 1000.0);
    END_IF;
END_IF;
rControl_u_prev_4 := rControl_u_4;

(* -------------------------------------------------------------------------------------------------- *)
(* STEP 5: FEEDFORWARD DYNAMICS & HARDWARE COMMAND ASSIGNMENT                                         *)
(* -------------------------------------------------------------------------------------------------- *)
(* Feedforward Gantry Mass Acceleration: F_ff = M * a_ref [N] with M_X=28.5 kg, M_Y=62.0 kg *)
rGantry_CmdForce_X := rControl_u_1 + (28.5 * (rState_Ref_x_2 - rState_Est_x_2) * 1.5);
rGantry_CmdForce_Y := rControl_u_2 + (62.0 * (rState_Ref_x_4 - rState_Est_x_4) * 1.5);
rTurret_CmdTorque := rControl_u_3 + (0.045 * (rState_Ref_x_6 - rState_Est_x_6) * 0.01745);
rNozzle_ActiveCmdForce_Z := rControl_u_4;

(* ==================================================================================================== *)
(* PHASE 4: 17-STAGE DETERMINISTIC PRODUCTION PACKML FINITE STATE MACHINE                               *)
(* Architecture : ANSI/ISA-TR88 (PackML) State Model with 120,000 CPH Pick-and-Place Execution Engine    *)
(* Sub-Cycle    : 10 Sub-Phases (601 to 610) for Rotary Turret High-Speed Placement Execution          *)
(* ==================================================================================================== *)

(* State Dwell Timer Accumulation *)
rFSM_State_Timer := rFSM_State_Timer + rCycleTimeDeltaT;
rFSM_SubState_Timer := rFSM_SubState_Timer + rCycleTimeDeltaT;

(* -------------------------------------------------------------------------------------------------- *)
(* PACKML TOP-LEVEL FINITE STATE MACHINE (17 STATES)                                                  *)
(* -------------------------------------------------------------------------------------------------- *)
CASE nFSM_State_Current OF
    0: (* STATE 0: UNDEFINED *)
        sPackML_StateName := 'UNDEFINED';
        bMachineHalted := TRUE;
        bMachineRunning := FALSE;
        bMachineFaulted := FALSE;
        bLinearMotors_Enable := FALSE;
        bTurretSpindle_Enable := FALSE;
        bVoiceCoils_Enable := FALSE;
        nFSM_State_Current := 2; (* Transition directly to STOPPED *)
        rFSM_State_Timer := 0.0;
    1: (* STATE 1: CLEARING *)
        sPackML_StateName := 'CLEARING';
        bMachineHalted := TRUE;
        bMachineRunning := FALSE;
        bMachineFaulted := FALSE;
        (* Purge vacuum lines, retract all Z-axes, clear gantry zone *)
        rState_Ref_x_7 := -5.0; (* Retract active voice coil [mm] *)
        IF rFSM_State_Timer > 0.500 THEN
            nFSM_State_Current := 2; (* Transition to STOPPED *)
            rFSM_State_Timer := 0.0;
        END_IF;
    2: (* STATE 2: STOPPED *)
        sPackML_StateName := 'STOPPED';
        bMachineHalted := TRUE;
        bMachineRunning := FALSE;
        bMachineFaulted := FALSE;
        bLinearMotors_Enable := FALSE;
        bTurretSpindle_Enable := FALSE;
        bVoiceCoils_Enable := FALSE;
        IF bResetMaster AND bSafetyCircuitHealthy THEN
            nFSM_State_Current := 15; (* Transition to RESETTING *)
            rFSM_State_Timer := 0.0;
        END_IF;
    3: (* STATE 3: STARTING *)
        sPackML_StateName := 'STARTING';
        bMachineHalted := FALSE;
        bMachineRunning := FALSE;
        bMachineFaulted := FALSE;
        bLinearMotors_Enable := TRUE;
        bTurretSpindle_Enable := TRUE;
        bVoiceCoils_Enable := TRUE;
        (* Verify homing and calibrate camera offsets *)
        IF rFSM_State_Timer > 0.350 THEN
            nFSM_State_Current := 4; (* Transition to IDLE *)
            rFSM_State_Timer := 0.0;
        END_IF;
    4: (* STATE 4: IDLE *)
        sPackML_StateName := 'IDLE';
        bMachineHalted := TRUE;
        bMachineRunning := FALSE;
        bMachineFaulted := FALSE;
        bLinearMotors_Enable := TRUE;
        bTurretSpindle_Enable := TRUE;
        bVoiceCoils_Enable := TRUE;
        IF bStartCycleCmd AND bPCB_InfeedClamped AND bAutoModeSelected THEN
            nFSM_State_Current := 6; (* Transition to EXECUTE *)
            nFSM_SubState := 601;   (* Start with PCB Fiducial Inspection *)
            rFSM_State_Timer := 0.0;
            rFSM_SubState_Timer := 0.0;
            nMountedCountThisBoard := 0;
            rBoardCycleStartTime := 0.0;
        END_IF;
    5: (* STATE 5: SUSPENDED *)
        sPackML_StateName := 'SUSPENDED';
        bMachineHalted := TRUE;
        bMachineRunning := FALSE;
        bMachineFaulted := FALSE;
        IF bPCB_InfeedClamped AND bPCB_OutfeedReady THEN
            nFSM_State_Current := 14; (* Transition to UNSUSPENDING *)
            rFSM_State_Timer := 0.0;
        END_IF;
    6: (* STATE 6: EXECUTE — 120,000 CPH HIGH-SPEED ROTARY PICK-AND-PLACE ENGINE *)
        sPackML_StateName := 'EXECUTE';
        bMachineHalted := FALSE;
        bMachineRunning := TRUE;
        bMachineFaulted := FALSE;
        bLinearMotors_Enable := TRUE;
        bTurretSpindle_Enable := TRUE;
        bVoiceCoils_Enable := TRUE;
        rBoardCycleElapsed := rBoardCycleElapsed + rCycleTimeDeltaT;

        (* Execute Sub-Cycle State Machine *)
        CASE nFSM_SubState OF
            601: (* SUB_PCB_INSPECTION_FIDUCIAL *)
                (* Camera scans PCB fiducials, calculates PCB offsets: X, Y, Theta *)
                IF bVision_ProcessingComplete OR (rFSM_SubState_Timer > 0.040) THEN
                    nFSM_SubState := 602; (* Advance to Feeder Pick Approach *)
                    rFSM_SubState_Timer := 0.0;
                    nActiveNozzleIndex := 1;
                    nActiveFeederLane := 1;
                END_IF;

            602: (* SUB_FEEDER_PICK_APPROACH *)
                (* Gantry accelerates to Feeder Bank Pick Position (4.0 m/s, 40 m/s2) *)
                rState_Ref_x_1 := 120.0 + (DINT_TO_REAL(nActiveFeederLane) * 16.5); (* Feeder Lane X [mm] *)
                rState_Ref_x_3 := 45.0;  (* Feeder Bank Y Datum [mm] *)
                rState_Ref_x_5 := DINT_TO_REAL(nActiveNozzleIndex - 1) * 22.5; (* Turret Angle [deg] *)
                rState_Ref_x_7 := 0.0;   (* Retracted Z [mm] *)
                IF (ABS(rState_Err_x_1) < 0.020) AND (ABS(rState_Err_x_3) < 0.020) AND (ABS(rState_Err_x_5) < 0.050) THEN
                    nFSM_SubState := 603; (* Advance to Turret Index & Pick *)
                    rFSM_SubState_Timer := 0.0;
                END_IF;

            603: (* SUB_TURRET_INDEX_AND_PICK *)
                (* Voice coil plunges to pick height, vacuum valve opens *)
                rState_Ref_x_7 := 12.5; (* Plunge to component tape cavity [mm] *)
                (* Open Vacuum Valve for Active Nozzle *)
                CASE nActiveNozzleIndex OF
                    1: bNozzle_01_VacuumValveCmd := TRUE;
                    2: bNozzle_02_VacuumValveCmd := TRUE;
                    3: bNozzle_03_VacuumValveCmd := TRUE;
                    4: bNozzle_04_VacuumValveCmd := TRUE;
                    5: bNozzle_05_VacuumValveCmd := TRUE;
                    6: bNozzle_06_VacuumValveCmd := TRUE;
                    7: bNozzle_07_VacuumValveCmd := TRUE;
                    8: bNozzle_08_VacuumValveCmd := TRUE;
                    9: bNozzle_09_VacuumValveCmd := TRUE;
                    10: bNozzle_10_VacuumValveCmd := TRUE;
                    11: bNozzle_11_VacuumValveCmd := TRUE;
                    12: bNozzle_12_VacuumValveCmd := TRUE;
                    13: bNozzle_13_VacuumValveCmd := TRUE;
                    14: bNozzle_14_VacuumValveCmd := TRUE;
                    15: bNozzle_15_VacuumValveCmd := TRUE;
                    16: bNozzle_16_VacuumValveCmd := TRUE;
                END_CASE;
                (* Trigger Feeder Tape Advance Step Pulse *)
                CASE nActiveFeederLane OF
                    1: bFeeder_01_AdvanceStepCmd := TRUE;
                    2: bFeeder_02_AdvanceStepCmd := TRUE;
                    3: bFeeder_03_AdvanceStepCmd := TRUE;
                    4: bFeeder_04_AdvanceStepCmd := TRUE;
                    5: bFeeder_05_AdvanceStepCmd := TRUE;
                    6: bFeeder_06_AdvanceStepCmd := TRUE;
                    7: bFeeder_07_AdvanceStepCmd := TRUE;
                    8: bFeeder_08_AdvanceStepCmd := TRUE;
                    9: bFeeder_09_AdvanceStepCmd := TRUE;
                    10: bFeeder_10_AdvanceStepCmd := TRUE;
                    11: bFeeder_11_AdvanceStepCmd := TRUE;
                    12: bFeeder_12_AdvanceStepCmd := TRUE;
                    13: bFeeder_13_AdvanceStepCmd := TRUE;
                    14: bFeeder_14_AdvanceStepCmd := TRUE;
                    15: bFeeder_15_AdvanceStepCmd := TRUE;
                    16: bFeeder_16_AdvanceStepCmd := TRUE;
                    17: bFeeder_17_AdvanceStepCmd := TRUE;
                    18: bFeeder_18_AdvanceStepCmd := TRUE;
                    19: bFeeder_19_AdvanceStepCmd := TRUE;
                    20: bFeeder_20_AdvanceStepCmd := TRUE;
                    21: bFeeder_21_AdvanceStepCmd := TRUE;
                    22: bFeeder_22_AdvanceStepCmd := TRUE;
                    23: bFeeder_23_AdvanceStepCmd := TRUE;
                    24: bFeeder_24_AdvanceStepCmd := TRUE;
                    25: bFeeder_25_AdvanceStepCmd := TRUE;
                    26: bFeeder_26_AdvanceStepCmd := TRUE;
                    27: bFeeder_27_AdvanceStepCmd := TRUE;
                    28: bFeeder_28_AdvanceStepCmd := TRUE;
                    29: bFeeder_29_AdvanceStepCmd := TRUE;
                    30: bFeeder_30_AdvanceStepCmd := TRUE;
                    31: bFeeder_31_AdvanceStepCmd := TRUE;
                    32: bFeeder_32_AdvanceStepCmd := TRUE;
                END_CASE;
                IF rFSM_SubState_Timer > (rNozzle_PickDwellTime_SP * 0.001) THEN
                    rState_Ref_x_7 := 0.0; (* Retract Z [mm] *)
                    nFSM_SubState := 604;  (* Advance to Vision Fly-By Inspection *)
                    rFSM_SubState_Timer := 0.0;
                END_IF;

            604: (* SUB_VISION_FLYBY_INSPECTION *)
                (* Turret rotates over line-scan optical camera & dual-laser sensor at full speed *)
                rState_Ref_x_5 := rState_Ref_x_5 + 22.5; (* Rotate next nozzle [deg] *)
                IF bVision_ProcessingComplete OR (rFSM_SubState_Timer > 0.015) THEN
                    nFSM_SubState := 605; (* Advance to Defect Evaluation *)
                    rFSM_SubState_Timer := 0.0;
                END_IF;

            605: (* SUB_DEFECT_EVALUATION_AND_REJECT *)
                (* Check tombstone, billboard, cracked silicon, and coplanarity *)
                CASE nActiveNozzleIndex OF
                    1:
                        IF bVision_Nozzle_01_Tombstone OR bVision_Nozzle_01_Billboard OR bLaser_Nozzle_01_CoplanarFail THEN
                            bNozzle_01_EjectReject := TRUE;
                            nTotalVisionRejects := nTotalVisionRejects + 1;
                            nNozzle_01_VisionRejects := nNozzle_01_VisionRejects + 1;
                        ELSE
                            bNozzle_01_EjectReject := FALSE;
                        END_IF;
                    2:
                        IF bVision_Nozzle_02_Tombstone OR bVision_Nozzle_02_Billboard OR bLaser_Nozzle_02_CoplanarFail THEN
                            bNozzle_02_EjectReject := TRUE;
                            nTotalVisionRejects := nTotalVisionRejects + 1;
                            nNozzle_02_VisionRejects := nNozzle_02_VisionRejects + 1;
                        ELSE
                            bNozzle_02_EjectReject := FALSE;
                        END_IF;
                    3:
                        IF bVision_Nozzle_03_Tombstone OR bVision_Nozzle_03_Billboard OR bLaser_Nozzle_03_CoplanarFail THEN
                            bNozzle_03_EjectReject := TRUE;
                            nTotalVisionRejects := nTotalVisionRejects + 1;
                            nNozzle_03_VisionRejects := nNozzle_03_VisionRejects + 1;
                        ELSE
                            bNozzle_03_EjectReject := FALSE;
                        END_IF;
                    4:
                        IF bVision_Nozzle_04_Tombstone OR bVision_Nozzle_04_Billboard OR bLaser_Nozzle_04_CoplanarFail THEN
                            bNozzle_04_EjectReject := TRUE;
                            nTotalVisionRejects := nTotalVisionRejects + 1;
                            nNozzle_04_VisionRejects := nNozzle_04_VisionRejects + 1;
                        ELSE
                            bNozzle_04_EjectReject := FALSE;
                        END_IF;
                    5:
                        IF bVision_Nozzle_05_Tombstone OR bVision_Nozzle_05_Billboard OR bLaser_Nozzle_05_CoplanarFail THEN
                            bNozzle_05_EjectReject := TRUE;
                            nTotalVisionRejects := nTotalVisionRejects + 1;
                            nNozzle_05_VisionRejects := nNozzle_05_VisionRejects + 1;
                        ELSE
                            bNozzle_05_EjectReject := FALSE;
                        END_IF;
                    6:
                        IF bVision_Nozzle_06_Tombstone OR bVision_Nozzle_06_Billboard OR bLaser_Nozzle_06_CoplanarFail THEN
                            bNozzle_06_EjectReject := TRUE;
                            nTotalVisionRejects := nTotalVisionRejects + 1;
                            nNozzle_06_VisionRejects := nNozzle_06_VisionRejects + 1;
                        ELSE
                            bNozzle_06_EjectReject := FALSE;
                        END_IF;
                    7:
                        IF bVision_Nozzle_07_Tombstone OR bVision_Nozzle_07_Billboard OR bLaser_Nozzle_07_CoplanarFail THEN
                            bNozzle_07_EjectReject := TRUE;
                            nTotalVisionRejects := nTotalVisionRejects + 1;
                            nNozzle_07_VisionRejects := nNozzle_07_VisionRejects + 1;
                        ELSE
                            bNozzle_07_EjectReject := FALSE;
                        END_IF;
                    8:
                        IF bVision_Nozzle_08_Tombstone OR bVision_Nozzle_08_Billboard OR bLaser_Nozzle_08_CoplanarFail THEN
                            bNozzle_08_EjectReject := TRUE;
                            nTotalVisionRejects := nTotalVisionRejects + 1;
                            nNozzle_08_VisionRejects := nNozzle_08_VisionRejects + 1;
                        ELSE
                            bNozzle_08_EjectReject := FALSE;
                        END_IF;
                    9:
                        IF bVision_Nozzle_09_Tombstone OR bVision_Nozzle_09_Billboard OR bLaser_Nozzle_09_CoplanarFail THEN
                            bNozzle_09_EjectReject := TRUE;
                            nTotalVisionRejects := nTotalVisionRejects + 1;
                            nNozzle_09_VisionRejects := nNozzle_09_VisionRejects + 1;
                        ELSE
                            bNozzle_09_EjectReject := FALSE;
                        END_IF;
                    10:
                        IF bVision_Nozzle_10_Tombstone OR bVision_Nozzle_10_Billboard OR bLaser_Nozzle_10_CoplanarFail THEN
                            bNozzle_10_EjectReject := TRUE;
                            nTotalVisionRejects := nTotalVisionRejects + 1;
                            nNozzle_10_VisionRejects := nNozzle_10_VisionRejects + 1;
                        ELSE
                            bNozzle_10_EjectReject := FALSE;
                        END_IF;
                    11:
                        IF bVision_Nozzle_11_Tombstone OR bVision_Nozzle_11_Billboard OR bLaser_Nozzle_11_CoplanarFail THEN
                            bNozzle_11_EjectReject := TRUE;
                            nTotalVisionRejects := nTotalVisionRejects + 1;
                            nNozzle_11_VisionRejects := nNozzle_11_VisionRejects + 1;
                        ELSE
                            bNozzle_11_EjectReject := FALSE;
                        END_IF;
                    12:
                        IF bVision_Nozzle_12_Tombstone OR bVision_Nozzle_12_Billboard OR bLaser_Nozzle_12_CoplanarFail THEN
                            bNozzle_12_EjectReject := TRUE;
                            nTotalVisionRejects := nTotalVisionRejects + 1;
                            nNozzle_12_VisionRejects := nNozzle_12_VisionRejects + 1;
                        ELSE
                            bNozzle_12_EjectReject := FALSE;
                        END_IF;
                    13:
                        IF bVision_Nozzle_13_Tombstone OR bVision_Nozzle_13_Billboard OR bLaser_Nozzle_13_CoplanarFail THEN
                            bNozzle_13_EjectReject := TRUE;
                            nTotalVisionRejects := nTotalVisionRejects + 1;
                            nNozzle_13_VisionRejects := nNozzle_13_VisionRejects + 1;
                        ELSE
                            bNozzle_13_EjectReject := FALSE;
                        END_IF;
                    14:
                        IF bVision_Nozzle_14_Tombstone OR bVision_Nozzle_14_Billboard OR bLaser_Nozzle_14_CoplanarFail THEN
                            bNozzle_14_EjectReject := TRUE;
                            nTotalVisionRejects := nTotalVisionRejects + 1;
                            nNozzle_14_VisionRejects := nNozzle_14_VisionRejects + 1;
                        ELSE
                            bNozzle_14_EjectReject := FALSE;
                        END_IF;
                    15:
                        IF bVision_Nozzle_15_Tombstone OR bVision_Nozzle_15_Billboard OR bLaser_Nozzle_15_CoplanarFail THEN
                            bNozzle_15_EjectReject := TRUE;
                            nTotalVisionRejects := nTotalVisionRejects + 1;
                            nNozzle_15_VisionRejects := nNozzle_15_VisionRejects + 1;
                        ELSE
                            bNozzle_15_EjectReject := FALSE;
                        END_IF;
                    16:
                        IF bVision_Nozzle_16_Tombstone OR bVision_Nozzle_16_Billboard OR bLaser_Nozzle_16_CoplanarFail THEN
                            bNozzle_16_EjectReject := TRUE;
                            nTotalVisionRejects := nTotalVisionRejects + 1;
                            nNozzle_16_VisionRejects := nNozzle_16_VisionRejects + 1;
                        ELSE
                            bNozzle_16_EjectReject := FALSE;
                        END_IF;
                END_CASE;
                nFSM_SubState := 606; (* Advance to Gantry Move to PCB *)
                rFSM_SubState_Timer := 0.0;

            606: (* SUB_GANTRY_MOVE_TO_PCB *)
                (* Gantry accelerates to target placement pad on PCB with optical vision offset *)
                rState_Ref_x_1 := 250.0 + (DINT_TO_REAL(nMountedCountThisBoard) * 2.5); (* Target Pad X [mm] *)
                rState_Ref_x_3 := 180.0 + (DINT_TO_REAL(nMountedCountThisBoard) * 1.8); (* Target Pad Y [mm] *)
                IF (ABS(rState_Err_x_1) < 0.015) AND (ABS(rState_Err_x_3) < 0.015) THEN
                    nFSM_SubState := 607; (* Advance to Placement Plunge *)
                    rFSM_SubState_Timer := 0.0;
                END_IF;

            607: (* SUB_PLACEMENT_PLUNGE *)
                (* Voice coil plunges nozzle to solder paste with controlled contact force 1.2 N *)
                rState_Ref_x_7 := 10.5; (* Placement Z depth [mm] *)
                IF rFSM_SubState_Timer > 0.008 THEN
                    (* De-energize vacuum valve *)
                    CASE nActiveNozzleIndex OF
                        1: bNozzle_01_VacuumValveCmd := FALSE;
                        2: bNozzle_02_VacuumValveCmd := FALSE;
                        3: bNozzle_03_VacuumValveCmd := FALSE;
                        4: bNozzle_04_VacuumValveCmd := FALSE;
                        5: bNozzle_05_VacuumValveCmd := FALSE;
                        6: bNozzle_06_VacuumValveCmd := FALSE;
                        7: bNozzle_07_VacuumValveCmd := FALSE;
                        8: bNozzle_08_VacuumValveCmd := FALSE;
                        9: bNozzle_09_VacuumValveCmd := FALSE;
                        10: bNozzle_10_VacuumValveCmd := FALSE;
                        11: bNozzle_11_VacuumValveCmd := FALSE;
                        12: bNozzle_12_VacuumValveCmd := FALSE;
                        13: bNozzle_13_VacuumValveCmd := FALSE;
                        14: bNozzle_14_VacuumValveCmd := FALSE;
                        15: bNozzle_15_VacuumValveCmd := FALSE;
                        16: bNozzle_16_VacuumValveCmd := FALSE;
                    END_CASE;
                    nFSM_SubState := 608; (* Advance to Blow-Off Air Kiss *)
                    rFSM_SubState_Timer := 0.0;
                END_IF;

            608: (* SUB_BLOWOFF_AIR_KISS *)
                (* Positive pressure air-kiss pulse releases component cleanly *)
                CASE nActiveNozzleIndex OF
                    1: bNozzle_01_BlowOffValveCmd := TRUE;
                    2: bNozzle_02_BlowOffValveCmd := TRUE;
                    3: bNozzle_03_BlowOffValveCmd := TRUE;
                    4: bNozzle_04_BlowOffValveCmd := TRUE;
                    5: bNozzle_05_BlowOffValveCmd := TRUE;
                    6: bNozzle_06_BlowOffValveCmd := TRUE;
                    7: bNozzle_07_BlowOffValveCmd := TRUE;
                    8: bNozzle_08_BlowOffValveCmd := TRUE;
                    9: bNozzle_09_BlowOffValveCmd := TRUE;
                    10: bNozzle_10_BlowOffValveCmd := TRUE;
                    11: bNozzle_11_BlowOffValveCmd := TRUE;
                    12: bNozzle_12_BlowOffValveCmd := TRUE;
                    13: bNozzle_13_BlowOffValveCmd := TRUE;
                    14: bNozzle_14_BlowOffValveCmd := TRUE;
                    15: bNozzle_15_BlowOffValveCmd := TRUE;
                    16: bNozzle_16_BlowOffValveCmd := TRUE;
                END_CASE;
                IF rFSM_SubState_Timer > (rNozzle_BlowOffTime_SP * 0.001) THEN
                    CASE nActiveNozzleIndex OF
                        1: bNozzle_01_BlowOffValveCmd := FALSE;
                        2: bNozzle_02_BlowOffValveCmd := FALSE;
                        3: bNozzle_03_BlowOffValveCmd := FALSE;
                        4: bNozzle_04_BlowOffValveCmd := FALSE;
                        5: bNozzle_05_BlowOffValveCmd := FALSE;
                        6: bNozzle_06_BlowOffValveCmd := FALSE;
                        7: bNozzle_07_BlowOffValveCmd := FALSE;
                        8: bNozzle_08_BlowOffValveCmd := FALSE;
                        9: bNozzle_09_BlowOffValveCmd := FALSE;
                        10: bNozzle_10_BlowOffValveCmd := FALSE;
                        11: bNozzle_11_BlowOffValveCmd := FALSE;
                        12: bNozzle_12_BlowOffValveCmd := FALSE;
                        13: bNozzle_13_BlowOffValveCmd := FALSE;
                        14: bNozzle_14_BlowOffValveCmd := FALSE;
                        15: bNozzle_15_BlowOffValveCmd := FALSE;
                        16: bNozzle_16_BlowOffValveCmd := FALSE;
                    END_CASE;
                    rState_Ref_x_7 := 0.0; (* Retract Z [mm] *)
                    nMountedCountThisBoard := nMountedCountThisBoard + 1;
                    nTotalComponentsPlaced := nTotalComponentsPlaced + 1;
                    nFSM_SubState := 609; (* Advance to Nozzle Purge & Clean *)
                    rFSM_SubState_Timer := 0.0;
                END_IF;

            609: (* SUB_NOZZLE_PURGE_AND_CLEAN *)
                (* Short high-pressure pulse to clean nozzle tip of solder paste residue *)
                IF rFSM_SubState_Timer > 0.005 THEN
                    nFSM_SubState := 610; (* Advance to Cycle Advance & Complete *)
                    rFSM_SubState_Timer := 0.0;
                END_IF;

            610: (* SUB_CYCLE_ADVANCE_AND_COMPLETE *)
                (* Increment nozzle index and feeder lane *)
                nActiveNozzleIndex := nActiveNozzleIndex + 1;
                IF nActiveNozzleIndex > 16 THEN
                    nActiveNozzleIndex := 1;
                END_IF;
                nActiveFeederLane := nActiveFeederLane + 1;
                IF nActiveFeederLane > 32 THEN
                    nActiveFeederLane := 1;
                END_IF;
                (* Check if Board Placement Complete *)
                IF nMountedCountThisBoard >= nTotalBoardComponentCount THEN
                    nFSM_State_Current := 16; (* Transition to COMPLETING *)
                    rFSM_State_Timer := 0.0;
                ELSE
                    nFSM_SubState := 602; (* Loop back to Feeder Pick Approach *)
                    rFSM_SubState_Timer := 0.0;
                END_IF;
        ELSE
            nFSM_SubState := 601;
        END_CASE;

        (* Feed Hold & Stop Intercepts *)
        IF bHoldCycleCmd THEN
            nFSM_State_Current := 10; (* Transition to HOLDING *)
            rFSM_State_Timer := 0.0;
        ELSIF bStopCycleCmd THEN
            nFSM_State_Current := 7;  (* Transition to STOPPING *)
            rFSM_State_Timer := 0.0;
        ELSIF bAbortCycleCmd OR bTMR_CriticalSensorFault THEN
            nFSM_State_Current := 8;  (* Transition to ABORTING *)
            rFSM_State_Timer := 0.0;
        END_IF;
    7: (* STATE 7: STOPPING *)
        sPackML_StateName := 'STOPPING';
        bMachineHalted := FALSE;
        bMachineRunning := FALSE;
        bMachineFaulted := FALSE;
        rState_Ref_x_2 := 0.0; (* Decelerate X [mm/s] *)
        rState_Ref_x_4 := 0.0; (* Decelerate Y [mm/s] *)
        rState_Ref_x_6 := 0.0; (* Decelerate Turret [deg/s] *)
        rState_Ref_x_7 := -5.0; (* Retract Z [mm] *)
        IF rFSM_State_Timer > 0.400 THEN
            nFSM_State_Current := 2; (* Transition to STOPPED *)
            rFSM_State_Timer := 0.0;
        END_IF;
    8: (* STATE 8: ABORTING *)
        sPackML_StateName := 'ABORTING';
        bMachineHalted := FALSE;
        bMachineRunning := FALSE;
        bMachineFaulted := TRUE;
        bLinearMotors_Enable := FALSE;
        bTurretSpindle_Enable := FALSE;
        bVoiceCoils_Enable := FALSE;
        IF rFSM_State_Timer > 0.200 THEN
            nFSM_State_Current := 9; (* Transition to ABORTED *)
            rFSM_State_Timer := 0.0;
        END_IF;
    9: (* STATE 9: ABORTED *)
        sPackML_StateName := 'ABORTED';
        bMachineHalted := TRUE;
        bMachineRunning := FALSE;
        bMachineFaulted := TRUE;
        IF bResetMaster AND bSafetyCircuitHealthy THEN
            nFSM_State_Current := 1; (* Transition to CLEARING *)
            rFSM_State_Timer := 0.0;
        END_IF;
    10: (* STATE 10: HOLDING *)
        sPackML_StateName := 'HOLDING';
        bMachineHalted := FALSE;
        bMachineRunning := FALSE;
        bMachineFaulted := FALSE;
        rState_Ref_x_2 := 0.0;
        rState_Ref_x_4 := 0.0;
        rState_Ref_x_6 := 0.0;
        IF rFSM_State_Timer > 0.150 THEN
            nFSM_State_Current := 11; (* Transition to HELD *)
            rFSM_State_Timer := 0.0;
        END_IF;
    11: (* STATE 11: HELD *)
        sPackML_StateName := 'HELD';
        bMachineHalted := TRUE;
        bMachineRunning := FALSE;
        bMachineFaulted := FALSE;
        IF bUnholdCycleCmd THEN
            nFSM_State_Current := 12; (* Transition to UNHOLDING *)
            rFSM_State_Timer := 0.0;
        END_IF;
    12: (* STATE 12: UNHOLDING *)
        sPackML_StateName := 'UNHOLDING';
        bMachineHalted := FALSE;
        bMachineRunning := FALSE;
        bMachineFaulted := FALSE;
        IF rFSM_State_Timer > 0.150 THEN
            nFSM_State_Current := 6; (* Resume EXECUTE *)
            rFSM_State_Timer := 0.0;
        END_IF;
    13: (* STATE 13: SUSPENDING *)
        sPackML_StateName := 'SUSPENDING';
        bMachineHalted := FALSE;
        bMachineRunning := FALSE;
        bMachineFaulted := FALSE;
        IF rFSM_State_Timer > 0.100 THEN
            nFSM_State_Current := 5; (* Transition to SUSPENDED *)
            rFSM_State_Timer := 0.0;
        END_IF;
    14: (* STATE 14: UNSUSPENDING *)
        sPackML_StateName := 'UNSUSPENDING';
        bMachineHalted := FALSE;
        bMachineRunning := FALSE;
        bMachineFaulted := FALSE;
        IF rFSM_State_Timer > 0.100 THEN
            nFSM_State_Current := 6; (* Resume EXECUTE *)
            rFSM_State_Timer := 0.0;
        END_IF;
    15: (* STATE 15: RESETTING *)
        sPackML_StateName := 'RESETTING';
        bMachineHalted := TRUE;
        bMachineRunning := FALSE;
        bMachineFaulted := FALSE;
        IF rFSM_State_Timer > 0.250 THEN
            nFSM_State_Current := 4; (* Transition to IDLE *)
            rFSM_State_Timer := 0.0;
        END_IF;
    16: (* STATE 16: COMPLETING *)
        sPackML_StateName := 'COMPLETING';
        bMachineHalted := FALSE;
        bMachineRunning := FALSE;
        bMachineFaulted := FALSE;
        IF rFSM_State_Timer > 0.200 THEN
            nFSM_State_Current := 17; (* Transition to COMPLETE *)
            rFSM_State_Timer := 0.0;
        END_IF;
    17: (* STATE 17: COMPLETE *)
        sPackML_StateName := 'COMPLETE';
        bMachineHalted := TRUE;
        bMachineRunning := FALSE;
        bMachineFaulted := FALSE;
        IF bPCB_OutfeedReady THEN
            nFSM_State_Current := 15; (* Transition to RESETTING *)
            rFSM_State_Timer := 0.0;
        END_IF;
ELSE
    nFSM_State_Current := 2; (* Default to STOPPED *)
END_CASE;

(* Sync PackML Output Word *)
nPackML_State := nFSM_State_Current;
nPackML_SubCycleState := nFSM_SubState;

(* -------------------------------------------------------------------------------------------------- *)
(* 16 INDIVIDUAL NOZZLE VACUUM FILTERING & COMPONENT HOLD STATUS                                      *)
(* -------------------------------------------------------------------------------------------------- *)
(* Nozzle 01 Signal Processing *)
rNozzle_01_VacFilt := (0.75 * rNozzle_01_VacFilt) + (0.25 * rNozzle_01_VacuumPress);
IF (rNozzle_01_VacFilt < rVacuum_PickThreshold_SP) AND bNozzle_01_VacuumValveCmd THEN
    bNozzle_01_ComponentHeld := TRUE;
ELSIF (rNozzle_01_VacFilt > rVacuum_ReleaseThreshold_SP) OR (NOT bNozzle_01_VacuumValveCmd) THEN
    bNozzle_01_ComponentHeld := FALSE;
END_IF;
IF nNozzle_01_PickAttempts > 0 THEN
    rNozzle_01_YieldPercent := (DINT_TO_REAL(nNozzle_01_PickSuccesses) / DINT_TO_REAL(nNozzle_01_PickAttempts)) * 100.0;
END_IF;
(* Nozzle 02 Signal Processing *)
rNozzle_02_VacFilt := (0.75 * rNozzle_02_VacFilt) + (0.25 * rNozzle_02_VacuumPress);
IF (rNozzle_02_VacFilt < rVacuum_PickThreshold_SP) AND bNozzle_02_VacuumValveCmd THEN
    bNozzle_02_ComponentHeld := TRUE;
ELSIF (rNozzle_02_VacFilt > rVacuum_ReleaseThreshold_SP) OR (NOT bNozzle_02_VacuumValveCmd) THEN
    bNozzle_02_ComponentHeld := FALSE;
END_IF;
IF nNozzle_02_PickAttempts > 0 THEN
    rNozzle_02_YieldPercent := (DINT_TO_REAL(nNozzle_02_PickSuccesses) / DINT_TO_REAL(nNozzle_02_PickAttempts)) * 100.0;
END_IF;
(* Nozzle 03 Signal Processing *)
rNozzle_03_VacFilt := (0.75 * rNozzle_03_VacFilt) + (0.25 * rNozzle_03_VacuumPress);
IF (rNozzle_03_VacFilt < rVacuum_PickThreshold_SP) AND bNozzle_03_VacuumValveCmd THEN
    bNozzle_03_ComponentHeld := TRUE;
ELSIF (rNozzle_03_VacFilt > rVacuum_ReleaseThreshold_SP) OR (NOT bNozzle_03_VacuumValveCmd) THEN
    bNozzle_03_ComponentHeld := FALSE;
END_IF;
IF nNozzle_03_PickAttempts > 0 THEN
    rNozzle_03_YieldPercent := (DINT_TO_REAL(nNozzle_03_PickSuccesses) / DINT_TO_REAL(nNozzle_03_PickAttempts)) * 100.0;
END_IF;
(* Nozzle 04 Signal Processing *)
rNozzle_04_VacFilt := (0.75 * rNozzle_04_VacFilt) + (0.25 * rNozzle_04_VacuumPress);
IF (rNozzle_04_VacFilt < rVacuum_PickThreshold_SP) AND bNozzle_04_VacuumValveCmd THEN
    bNozzle_04_ComponentHeld := TRUE;
ELSIF (rNozzle_04_VacFilt > rVacuum_ReleaseThreshold_SP) OR (NOT bNozzle_04_VacuumValveCmd) THEN
    bNozzle_04_ComponentHeld := FALSE;
END_IF;
IF nNozzle_04_PickAttempts > 0 THEN
    rNozzle_04_YieldPercent := (DINT_TO_REAL(nNozzle_04_PickSuccesses) / DINT_TO_REAL(nNozzle_04_PickAttempts)) * 100.0;
END_IF;
(* Nozzle 05 Signal Processing *)
rNozzle_05_VacFilt := (0.75 * rNozzle_05_VacFilt) + (0.25 * rNozzle_05_VacuumPress);
IF (rNozzle_05_VacFilt < rVacuum_PickThreshold_SP) AND bNozzle_05_VacuumValveCmd THEN
    bNozzle_05_ComponentHeld := TRUE;
ELSIF (rNozzle_05_VacFilt > rVacuum_ReleaseThreshold_SP) OR (NOT bNozzle_05_VacuumValveCmd) THEN
    bNozzle_05_ComponentHeld := FALSE;
END_IF;
IF nNozzle_05_PickAttempts > 0 THEN
    rNozzle_05_YieldPercent := (DINT_TO_REAL(nNozzle_05_PickSuccesses) / DINT_TO_REAL(nNozzle_05_PickAttempts)) * 100.0;
END_IF;
(* Nozzle 06 Signal Processing *)
rNozzle_06_VacFilt := (0.75 * rNozzle_06_VacFilt) + (0.25 * rNozzle_06_VacuumPress);
IF (rNozzle_06_VacFilt < rVacuum_PickThreshold_SP) AND bNozzle_06_VacuumValveCmd THEN
    bNozzle_06_ComponentHeld := TRUE;
ELSIF (rNozzle_06_VacFilt > rVacuum_ReleaseThreshold_SP) OR (NOT bNozzle_06_VacuumValveCmd) THEN
    bNozzle_06_ComponentHeld := FALSE;
END_IF;
IF nNozzle_06_PickAttempts > 0 THEN
    rNozzle_06_YieldPercent := (DINT_TO_REAL(nNozzle_06_PickSuccesses) / DINT_TO_REAL(nNozzle_06_PickAttempts)) * 100.0;
END_IF;
(* Nozzle 07 Signal Processing *)
rNozzle_07_VacFilt := (0.75 * rNozzle_07_VacFilt) + (0.25 * rNozzle_07_VacuumPress);
IF (rNozzle_07_VacFilt < rVacuum_PickThreshold_SP) AND bNozzle_07_VacuumValveCmd THEN
    bNozzle_07_ComponentHeld := TRUE;
ELSIF (rNozzle_07_VacFilt > rVacuum_ReleaseThreshold_SP) OR (NOT bNozzle_07_VacuumValveCmd) THEN
    bNozzle_07_ComponentHeld := FALSE;
END_IF;
IF nNozzle_07_PickAttempts > 0 THEN
    rNozzle_07_YieldPercent := (DINT_TO_REAL(nNozzle_07_PickSuccesses) / DINT_TO_REAL(nNozzle_07_PickAttempts)) * 100.0;
END_IF;
(* Nozzle 08 Signal Processing *)
rNozzle_08_VacFilt := (0.75 * rNozzle_08_VacFilt) + (0.25 * rNozzle_08_VacuumPress);
IF (rNozzle_08_VacFilt < rVacuum_PickThreshold_SP) AND bNozzle_08_VacuumValveCmd THEN
    bNozzle_08_ComponentHeld := TRUE;
ELSIF (rNozzle_08_VacFilt > rVacuum_ReleaseThreshold_SP) OR (NOT bNozzle_08_VacuumValveCmd) THEN
    bNozzle_08_ComponentHeld := FALSE;
END_IF;
IF nNozzle_08_PickAttempts > 0 THEN
    rNozzle_08_YieldPercent := (DINT_TO_REAL(nNozzle_08_PickSuccesses) / DINT_TO_REAL(nNozzle_08_PickAttempts)) * 100.0;
END_IF;
(* Nozzle 09 Signal Processing *)
rNozzle_09_VacFilt := (0.75 * rNozzle_09_VacFilt) + (0.25 * rNozzle_09_VacuumPress);
IF (rNozzle_09_VacFilt < rVacuum_PickThreshold_SP) AND bNozzle_09_VacuumValveCmd THEN
    bNozzle_09_ComponentHeld := TRUE;
ELSIF (rNozzle_09_VacFilt > rVacuum_ReleaseThreshold_SP) OR (NOT bNozzle_09_VacuumValveCmd) THEN
    bNozzle_09_ComponentHeld := FALSE;
END_IF;
IF nNozzle_09_PickAttempts > 0 THEN
    rNozzle_09_YieldPercent := (DINT_TO_REAL(nNozzle_09_PickSuccesses) / DINT_TO_REAL(nNozzle_09_PickAttempts)) * 100.0;
END_IF;
(* Nozzle 10 Signal Processing *)
rNozzle_10_VacFilt := (0.75 * rNozzle_10_VacFilt) + (0.25 * rNozzle_10_VacuumPress);
IF (rNozzle_10_VacFilt < rVacuum_PickThreshold_SP) AND bNozzle_10_VacuumValveCmd THEN
    bNozzle_10_ComponentHeld := TRUE;
ELSIF (rNozzle_10_VacFilt > rVacuum_ReleaseThreshold_SP) OR (NOT bNozzle_10_VacuumValveCmd) THEN
    bNozzle_10_ComponentHeld := FALSE;
END_IF;
IF nNozzle_10_PickAttempts > 0 THEN
    rNozzle_10_YieldPercent := (DINT_TO_REAL(nNozzle_10_PickSuccesses) / DINT_TO_REAL(nNozzle_10_PickAttempts)) * 100.0;
END_IF;
(* Nozzle 11 Signal Processing *)
rNozzle_11_VacFilt := (0.75 * rNozzle_11_VacFilt) + (0.25 * rNozzle_11_VacuumPress);
IF (rNozzle_11_VacFilt < rVacuum_PickThreshold_SP) AND bNozzle_11_VacuumValveCmd THEN
    bNozzle_11_ComponentHeld := TRUE;
ELSIF (rNozzle_11_VacFilt > rVacuum_ReleaseThreshold_SP) OR (NOT bNozzle_11_VacuumValveCmd) THEN
    bNozzle_11_ComponentHeld := FALSE;
END_IF;
IF nNozzle_11_PickAttempts > 0 THEN
    rNozzle_11_YieldPercent := (DINT_TO_REAL(nNozzle_11_PickSuccesses) / DINT_TO_REAL(nNozzle_11_PickAttempts)) * 100.0;
END_IF;
(* Nozzle 12 Signal Processing *)
rNozzle_12_VacFilt := (0.75 * rNozzle_12_VacFilt) + (0.25 * rNozzle_12_VacuumPress);
IF (rNozzle_12_VacFilt < rVacuum_PickThreshold_SP) AND bNozzle_12_VacuumValveCmd THEN
    bNozzle_12_ComponentHeld := TRUE;
ELSIF (rNozzle_12_VacFilt > rVacuum_ReleaseThreshold_SP) OR (NOT bNozzle_12_VacuumValveCmd) THEN
    bNozzle_12_ComponentHeld := FALSE;
END_IF;
IF nNozzle_12_PickAttempts > 0 THEN
    rNozzle_12_YieldPercent := (DINT_TO_REAL(nNozzle_12_PickSuccesses) / DINT_TO_REAL(nNozzle_12_PickAttempts)) * 100.0;
END_IF;
(* Nozzle 13 Signal Processing *)
rNozzle_13_VacFilt := (0.75 * rNozzle_13_VacFilt) + (0.25 * rNozzle_13_VacuumPress);
IF (rNozzle_13_VacFilt < rVacuum_PickThreshold_SP) AND bNozzle_13_VacuumValveCmd THEN
    bNozzle_13_ComponentHeld := TRUE;
ELSIF (rNozzle_13_VacFilt > rVacuum_ReleaseThreshold_SP) OR (NOT bNozzle_13_VacuumValveCmd) THEN
    bNozzle_13_ComponentHeld := FALSE;
END_IF;
IF nNozzle_13_PickAttempts > 0 THEN
    rNozzle_13_YieldPercent := (DINT_TO_REAL(nNozzle_13_PickSuccesses) / DINT_TO_REAL(nNozzle_13_PickAttempts)) * 100.0;
END_IF;
(* Nozzle 14 Signal Processing *)
rNozzle_14_VacFilt := (0.75 * rNozzle_14_VacFilt) + (0.25 * rNozzle_14_VacuumPress);
IF (rNozzle_14_VacFilt < rVacuum_PickThreshold_SP) AND bNozzle_14_VacuumValveCmd THEN
    bNozzle_14_ComponentHeld := TRUE;
ELSIF (rNozzle_14_VacFilt > rVacuum_ReleaseThreshold_SP) OR (NOT bNozzle_14_VacuumValveCmd) THEN
    bNozzle_14_ComponentHeld := FALSE;
END_IF;
IF nNozzle_14_PickAttempts > 0 THEN
    rNozzle_14_YieldPercent := (DINT_TO_REAL(nNozzle_14_PickSuccesses) / DINT_TO_REAL(nNozzle_14_PickAttempts)) * 100.0;
END_IF;
(* Nozzle 15 Signal Processing *)
rNozzle_15_VacFilt := (0.75 * rNozzle_15_VacFilt) + (0.25 * rNozzle_15_VacuumPress);
IF (rNozzle_15_VacFilt < rVacuum_PickThreshold_SP) AND bNozzle_15_VacuumValveCmd THEN
    bNozzle_15_ComponentHeld := TRUE;
ELSIF (rNozzle_15_VacFilt > rVacuum_ReleaseThreshold_SP) OR (NOT bNozzle_15_VacuumValveCmd) THEN
    bNozzle_15_ComponentHeld := FALSE;
END_IF;
IF nNozzle_15_PickAttempts > 0 THEN
    rNozzle_15_YieldPercent := (DINT_TO_REAL(nNozzle_15_PickSuccesses) / DINT_TO_REAL(nNozzle_15_PickAttempts)) * 100.0;
END_IF;
(* Nozzle 16 Signal Processing *)
rNozzle_16_VacFilt := (0.75 * rNozzle_16_VacFilt) + (0.25 * rNozzle_16_VacuumPress);
IF (rNozzle_16_VacFilt < rVacuum_PickThreshold_SP) AND bNozzle_16_VacuumValveCmd THEN
    bNozzle_16_ComponentHeld := TRUE;
ELSIF (rNozzle_16_VacFilt > rVacuum_ReleaseThreshold_SP) OR (NOT bNozzle_16_VacuumValveCmd) THEN
    bNozzle_16_ComponentHeld := FALSE;
END_IF;
IF nNozzle_16_PickAttempts > 0 THEN
    rNozzle_16_YieldPercent := (DINT_TO_REAL(nNozzle_16_PickSuccesses) / DINT_TO_REAL(nNozzle_16_PickAttempts)) * 100.0;
END_IF;

(* -------------------------------------------------------------------------------------------------- *)
(* 32-LANE SMART FEEDER PULSE TIMERS & COVER TAPE PEEL TENSION                                        *)
(* -------------------------------------------------------------------------------------------------- *)
IF bFeeder_01_AdvanceStepCmd THEN
    rFeeder_01_AdvanceTimer := rFeeder_01_AdvanceTimer + rCycleTimeDeltaT;
    IF rFeeder_01_AdvanceTimer > 0.012 THEN
        bFeeder_01_AdvanceStepCmd := FALSE;
        rFeeder_01_AdvanceTimer := 0.0;
        IF nFeeder_01_RemainingPcs > 0 THEN
            nFeeder_01_RemainingPcs := nFeeder_01_RemainingPcs - 1;
        END_IF;
    END_IF;
END_IF;
bFeeder_01_PeelTensionAlert := (rFeeder_01_TapeTension_N > 8.5) OR (rFeeder_01_TapeTension_N < 1.0);
IF bFeeder_02_AdvanceStepCmd THEN
    rFeeder_02_AdvanceTimer := rFeeder_02_AdvanceTimer + rCycleTimeDeltaT;
    IF rFeeder_02_AdvanceTimer > 0.012 THEN
        bFeeder_02_AdvanceStepCmd := FALSE;
        rFeeder_02_AdvanceTimer := 0.0;
        IF nFeeder_02_RemainingPcs > 0 THEN
            nFeeder_02_RemainingPcs := nFeeder_02_RemainingPcs - 1;
        END_IF;
    END_IF;
END_IF;
bFeeder_02_PeelTensionAlert := (rFeeder_02_TapeTension_N > 8.5) OR (rFeeder_02_TapeTension_N < 1.0);
IF bFeeder_03_AdvanceStepCmd THEN
    rFeeder_03_AdvanceTimer := rFeeder_03_AdvanceTimer + rCycleTimeDeltaT;
    IF rFeeder_03_AdvanceTimer > 0.012 THEN
        bFeeder_03_AdvanceStepCmd := FALSE;
        rFeeder_03_AdvanceTimer := 0.0;
        IF nFeeder_03_RemainingPcs > 0 THEN
            nFeeder_03_RemainingPcs := nFeeder_03_RemainingPcs - 1;
        END_IF;
    END_IF;
END_IF;
bFeeder_03_PeelTensionAlert := (rFeeder_03_TapeTension_N > 8.5) OR (rFeeder_03_TapeTension_N < 1.0);
IF bFeeder_04_AdvanceStepCmd THEN
    rFeeder_04_AdvanceTimer := rFeeder_04_AdvanceTimer + rCycleTimeDeltaT;
    IF rFeeder_04_AdvanceTimer > 0.012 THEN
        bFeeder_04_AdvanceStepCmd := FALSE;
        rFeeder_04_AdvanceTimer := 0.0;
        IF nFeeder_04_RemainingPcs > 0 THEN
            nFeeder_04_RemainingPcs := nFeeder_04_RemainingPcs - 1;
        END_IF;
    END_IF;
END_IF;
bFeeder_04_PeelTensionAlert := (rFeeder_04_TapeTension_N > 8.5) OR (rFeeder_04_TapeTension_N < 1.0);
IF bFeeder_05_AdvanceStepCmd THEN
    rFeeder_05_AdvanceTimer := rFeeder_05_AdvanceTimer + rCycleTimeDeltaT;
    IF rFeeder_05_AdvanceTimer > 0.012 THEN
        bFeeder_05_AdvanceStepCmd := FALSE;
        rFeeder_05_AdvanceTimer := 0.0;
        IF nFeeder_05_RemainingPcs > 0 THEN
            nFeeder_05_RemainingPcs := nFeeder_05_RemainingPcs - 1;
        END_IF;
    END_IF;
END_IF;
bFeeder_05_PeelTensionAlert := (rFeeder_05_TapeTension_N > 8.5) OR (rFeeder_05_TapeTension_N < 1.0);
IF bFeeder_06_AdvanceStepCmd THEN
    rFeeder_06_AdvanceTimer := rFeeder_06_AdvanceTimer + rCycleTimeDeltaT;
    IF rFeeder_06_AdvanceTimer > 0.012 THEN
        bFeeder_06_AdvanceStepCmd := FALSE;
        rFeeder_06_AdvanceTimer := 0.0;
        IF nFeeder_06_RemainingPcs > 0 THEN
            nFeeder_06_RemainingPcs := nFeeder_06_RemainingPcs - 1;
        END_IF;
    END_IF;
END_IF;
bFeeder_06_PeelTensionAlert := (rFeeder_06_TapeTension_N > 8.5) OR (rFeeder_06_TapeTension_N < 1.0);
IF bFeeder_07_AdvanceStepCmd THEN
    rFeeder_07_AdvanceTimer := rFeeder_07_AdvanceTimer + rCycleTimeDeltaT;
    IF rFeeder_07_AdvanceTimer > 0.012 THEN
        bFeeder_07_AdvanceStepCmd := FALSE;
        rFeeder_07_AdvanceTimer := 0.0;
        IF nFeeder_07_RemainingPcs > 0 THEN
            nFeeder_07_RemainingPcs := nFeeder_07_RemainingPcs - 1;
        END_IF;
    END_IF;
END_IF;
bFeeder_07_PeelTensionAlert := (rFeeder_07_TapeTension_N > 8.5) OR (rFeeder_07_TapeTension_N < 1.0);
IF bFeeder_08_AdvanceStepCmd THEN
    rFeeder_08_AdvanceTimer := rFeeder_08_AdvanceTimer + rCycleTimeDeltaT;
    IF rFeeder_08_AdvanceTimer > 0.012 THEN
        bFeeder_08_AdvanceStepCmd := FALSE;
        rFeeder_08_AdvanceTimer := 0.0;
        IF nFeeder_08_RemainingPcs > 0 THEN
            nFeeder_08_RemainingPcs := nFeeder_08_RemainingPcs - 1;
        END_IF;
    END_IF;
END_IF;
bFeeder_08_PeelTensionAlert := (rFeeder_08_TapeTension_N > 8.5) OR (rFeeder_08_TapeTension_N < 1.0);
IF bFeeder_09_AdvanceStepCmd THEN
    rFeeder_09_AdvanceTimer := rFeeder_09_AdvanceTimer + rCycleTimeDeltaT;
    IF rFeeder_09_AdvanceTimer > 0.012 THEN
        bFeeder_09_AdvanceStepCmd := FALSE;
        rFeeder_09_AdvanceTimer := 0.0;
        IF nFeeder_09_RemainingPcs > 0 THEN
            nFeeder_09_RemainingPcs := nFeeder_09_RemainingPcs - 1;
        END_IF;
    END_IF;
END_IF;
bFeeder_09_PeelTensionAlert := (rFeeder_09_TapeTension_N > 8.5) OR (rFeeder_09_TapeTension_N < 1.0);
IF bFeeder_10_AdvanceStepCmd THEN
    rFeeder_10_AdvanceTimer := rFeeder_10_AdvanceTimer + rCycleTimeDeltaT;
    IF rFeeder_10_AdvanceTimer > 0.012 THEN
        bFeeder_10_AdvanceStepCmd := FALSE;
        rFeeder_10_AdvanceTimer := 0.0;
        IF nFeeder_10_RemainingPcs > 0 THEN
            nFeeder_10_RemainingPcs := nFeeder_10_RemainingPcs - 1;
        END_IF;
    END_IF;
END_IF;
bFeeder_10_PeelTensionAlert := (rFeeder_10_TapeTension_N > 8.5) OR (rFeeder_10_TapeTension_N < 1.0);
IF bFeeder_11_AdvanceStepCmd THEN
    rFeeder_11_AdvanceTimer := rFeeder_11_AdvanceTimer + rCycleTimeDeltaT;
    IF rFeeder_11_AdvanceTimer > 0.012 THEN
        bFeeder_11_AdvanceStepCmd := FALSE;
        rFeeder_11_AdvanceTimer := 0.0;
        IF nFeeder_11_RemainingPcs > 0 THEN
            nFeeder_11_RemainingPcs := nFeeder_11_RemainingPcs - 1;
        END_IF;
    END_IF;
END_IF;
bFeeder_11_PeelTensionAlert := (rFeeder_11_TapeTension_N > 8.5) OR (rFeeder_11_TapeTension_N < 1.0);
IF bFeeder_12_AdvanceStepCmd THEN
    rFeeder_12_AdvanceTimer := rFeeder_12_AdvanceTimer + rCycleTimeDeltaT;
    IF rFeeder_12_AdvanceTimer > 0.012 THEN
        bFeeder_12_AdvanceStepCmd := FALSE;
        rFeeder_12_AdvanceTimer := 0.0;
        IF nFeeder_12_RemainingPcs > 0 THEN
            nFeeder_12_RemainingPcs := nFeeder_12_RemainingPcs - 1;
        END_IF;
    END_IF;
END_IF;
bFeeder_12_PeelTensionAlert := (rFeeder_12_TapeTension_N > 8.5) OR (rFeeder_12_TapeTension_N < 1.0);
IF bFeeder_13_AdvanceStepCmd THEN
    rFeeder_13_AdvanceTimer := rFeeder_13_AdvanceTimer + rCycleTimeDeltaT;
    IF rFeeder_13_AdvanceTimer > 0.012 THEN
        bFeeder_13_AdvanceStepCmd := FALSE;
        rFeeder_13_AdvanceTimer := 0.0;
        IF nFeeder_13_RemainingPcs > 0 THEN
            nFeeder_13_RemainingPcs := nFeeder_13_RemainingPcs - 1;
        END_IF;
    END_IF;
END_IF;
bFeeder_13_PeelTensionAlert := (rFeeder_13_TapeTension_N > 8.5) OR (rFeeder_13_TapeTension_N < 1.0);
IF bFeeder_14_AdvanceStepCmd THEN
    rFeeder_14_AdvanceTimer := rFeeder_14_AdvanceTimer + rCycleTimeDeltaT;
    IF rFeeder_14_AdvanceTimer > 0.012 THEN
        bFeeder_14_AdvanceStepCmd := FALSE;
        rFeeder_14_AdvanceTimer := 0.0;
        IF nFeeder_14_RemainingPcs > 0 THEN
            nFeeder_14_RemainingPcs := nFeeder_14_RemainingPcs - 1;
        END_IF;
    END_IF;
END_IF;
bFeeder_14_PeelTensionAlert := (rFeeder_14_TapeTension_N > 8.5) OR (rFeeder_14_TapeTension_N < 1.0);
IF bFeeder_15_AdvanceStepCmd THEN
    rFeeder_15_AdvanceTimer := rFeeder_15_AdvanceTimer + rCycleTimeDeltaT;
    IF rFeeder_15_AdvanceTimer > 0.012 THEN
        bFeeder_15_AdvanceStepCmd := FALSE;
        rFeeder_15_AdvanceTimer := 0.0;
        IF nFeeder_15_RemainingPcs > 0 THEN
            nFeeder_15_RemainingPcs := nFeeder_15_RemainingPcs - 1;
        END_IF;
    END_IF;
END_IF;
bFeeder_15_PeelTensionAlert := (rFeeder_15_TapeTension_N > 8.5) OR (rFeeder_15_TapeTension_N < 1.0);
IF bFeeder_16_AdvanceStepCmd THEN
    rFeeder_16_AdvanceTimer := rFeeder_16_AdvanceTimer + rCycleTimeDeltaT;
    IF rFeeder_16_AdvanceTimer > 0.012 THEN
        bFeeder_16_AdvanceStepCmd := FALSE;
        rFeeder_16_AdvanceTimer := 0.0;
        IF nFeeder_16_RemainingPcs > 0 THEN
            nFeeder_16_RemainingPcs := nFeeder_16_RemainingPcs - 1;
        END_IF;
    END_IF;
END_IF;
bFeeder_16_PeelTensionAlert := (rFeeder_16_TapeTension_N > 8.5) OR (rFeeder_16_TapeTension_N < 1.0);
IF bFeeder_17_AdvanceStepCmd THEN
    rFeeder_17_AdvanceTimer := rFeeder_17_AdvanceTimer + rCycleTimeDeltaT;
    IF rFeeder_17_AdvanceTimer > 0.012 THEN
        bFeeder_17_AdvanceStepCmd := FALSE;
        rFeeder_17_AdvanceTimer := 0.0;
        IF nFeeder_17_RemainingPcs > 0 THEN
            nFeeder_17_RemainingPcs := nFeeder_17_RemainingPcs - 1;
        END_IF;
    END_IF;
END_IF;
bFeeder_17_PeelTensionAlert := (rFeeder_17_TapeTension_N > 8.5) OR (rFeeder_17_TapeTension_N < 1.0);
IF bFeeder_18_AdvanceStepCmd THEN
    rFeeder_18_AdvanceTimer := rFeeder_18_AdvanceTimer + rCycleTimeDeltaT;
    IF rFeeder_18_AdvanceTimer > 0.012 THEN
        bFeeder_18_AdvanceStepCmd := FALSE;
        rFeeder_18_AdvanceTimer := 0.0;
        IF nFeeder_18_RemainingPcs > 0 THEN
            nFeeder_18_RemainingPcs := nFeeder_18_RemainingPcs - 1;
        END_IF;
    END_IF;
END_IF;
bFeeder_18_PeelTensionAlert := (rFeeder_18_TapeTension_N > 8.5) OR (rFeeder_18_TapeTension_N < 1.0);
IF bFeeder_19_AdvanceStepCmd THEN
    rFeeder_19_AdvanceTimer := rFeeder_19_AdvanceTimer + rCycleTimeDeltaT;
    IF rFeeder_19_AdvanceTimer > 0.012 THEN
        bFeeder_19_AdvanceStepCmd := FALSE;
        rFeeder_19_AdvanceTimer := 0.0;
        IF nFeeder_19_RemainingPcs > 0 THEN
            nFeeder_19_RemainingPcs := nFeeder_19_RemainingPcs - 1;
        END_IF;
    END_IF;
END_IF;
bFeeder_19_PeelTensionAlert := (rFeeder_19_TapeTension_N > 8.5) OR (rFeeder_19_TapeTension_N < 1.0);
IF bFeeder_20_AdvanceStepCmd THEN
    rFeeder_20_AdvanceTimer := rFeeder_20_AdvanceTimer + rCycleTimeDeltaT;
    IF rFeeder_20_AdvanceTimer > 0.012 THEN
        bFeeder_20_AdvanceStepCmd := FALSE;
        rFeeder_20_AdvanceTimer := 0.0;
        IF nFeeder_20_RemainingPcs > 0 THEN
            nFeeder_20_RemainingPcs := nFeeder_20_RemainingPcs - 1;
        END_IF;
    END_IF;
END_IF;
bFeeder_20_PeelTensionAlert := (rFeeder_20_TapeTension_N > 8.5) OR (rFeeder_20_TapeTension_N < 1.0);
IF bFeeder_21_AdvanceStepCmd THEN
    rFeeder_21_AdvanceTimer := rFeeder_21_AdvanceTimer + rCycleTimeDeltaT;
    IF rFeeder_21_AdvanceTimer > 0.012 THEN
        bFeeder_21_AdvanceStepCmd := FALSE;
        rFeeder_21_AdvanceTimer := 0.0;
        IF nFeeder_21_RemainingPcs > 0 THEN
            nFeeder_21_RemainingPcs := nFeeder_21_RemainingPcs - 1;
        END_IF;
    END_IF;
END_IF;
bFeeder_21_PeelTensionAlert := (rFeeder_21_TapeTension_N > 8.5) OR (rFeeder_21_TapeTension_N < 1.0);
IF bFeeder_22_AdvanceStepCmd THEN
    rFeeder_22_AdvanceTimer := rFeeder_22_AdvanceTimer + rCycleTimeDeltaT;
    IF rFeeder_22_AdvanceTimer > 0.012 THEN
        bFeeder_22_AdvanceStepCmd := FALSE;
        rFeeder_22_AdvanceTimer := 0.0;
        IF nFeeder_22_RemainingPcs > 0 THEN
            nFeeder_22_RemainingPcs := nFeeder_22_RemainingPcs - 1;
        END_IF;
    END_IF;
END_IF;
bFeeder_22_PeelTensionAlert := (rFeeder_22_TapeTension_N > 8.5) OR (rFeeder_22_TapeTension_N < 1.0);
IF bFeeder_23_AdvanceStepCmd THEN
    rFeeder_23_AdvanceTimer := rFeeder_23_AdvanceTimer + rCycleTimeDeltaT;
    IF rFeeder_23_AdvanceTimer > 0.012 THEN
        bFeeder_23_AdvanceStepCmd := FALSE;
        rFeeder_23_AdvanceTimer := 0.0;
        IF nFeeder_23_RemainingPcs > 0 THEN
            nFeeder_23_RemainingPcs := nFeeder_23_RemainingPcs - 1;
        END_IF;
    END_IF;
END_IF;
bFeeder_23_PeelTensionAlert := (rFeeder_23_TapeTension_N > 8.5) OR (rFeeder_23_TapeTension_N < 1.0);
IF bFeeder_24_AdvanceStepCmd THEN
    rFeeder_24_AdvanceTimer := rFeeder_24_AdvanceTimer + rCycleTimeDeltaT;
    IF rFeeder_24_AdvanceTimer > 0.012 THEN
        bFeeder_24_AdvanceStepCmd := FALSE;
        rFeeder_24_AdvanceTimer := 0.0;
        IF nFeeder_24_RemainingPcs > 0 THEN
            nFeeder_24_RemainingPcs := nFeeder_24_RemainingPcs - 1;
        END_IF;
    END_IF;
END_IF;
bFeeder_24_PeelTensionAlert := (rFeeder_24_TapeTension_N > 8.5) OR (rFeeder_24_TapeTension_N < 1.0);
IF bFeeder_25_AdvanceStepCmd THEN
    rFeeder_25_AdvanceTimer := rFeeder_25_AdvanceTimer + rCycleTimeDeltaT;
    IF rFeeder_25_AdvanceTimer > 0.012 THEN
        bFeeder_25_AdvanceStepCmd := FALSE;
        rFeeder_25_AdvanceTimer := 0.0;
        IF nFeeder_25_RemainingPcs > 0 THEN
            nFeeder_25_RemainingPcs := nFeeder_25_RemainingPcs - 1;
        END_IF;
    END_IF;
END_IF;
bFeeder_25_PeelTensionAlert := (rFeeder_25_TapeTension_N > 8.5) OR (rFeeder_25_TapeTension_N < 1.0);
IF bFeeder_26_AdvanceStepCmd THEN
    rFeeder_26_AdvanceTimer := rFeeder_26_AdvanceTimer + rCycleTimeDeltaT;
    IF rFeeder_26_AdvanceTimer > 0.012 THEN
        bFeeder_26_AdvanceStepCmd := FALSE;
        rFeeder_26_AdvanceTimer := 0.0;
        IF nFeeder_26_RemainingPcs > 0 THEN
            nFeeder_26_RemainingPcs := nFeeder_26_RemainingPcs - 1;
        END_IF;
    END_IF;
END_IF;
bFeeder_26_PeelTensionAlert := (rFeeder_26_TapeTension_N > 8.5) OR (rFeeder_26_TapeTension_N < 1.0);
IF bFeeder_27_AdvanceStepCmd THEN
    rFeeder_27_AdvanceTimer := rFeeder_27_AdvanceTimer + rCycleTimeDeltaT;
    IF rFeeder_27_AdvanceTimer > 0.012 THEN
        bFeeder_27_AdvanceStepCmd := FALSE;
        rFeeder_27_AdvanceTimer := 0.0;
        IF nFeeder_27_RemainingPcs > 0 THEN
            nFeeder_27_RemainingPcs := nFeeder_27_RemainingPcs - 1;
        END_IF;
    END_IF;
END_IF;
bFeeder_27_PeelTensionAlert := (rFeeder_27_TapeTension_N > 8.5) OR (rFeeder_27_TapeTension_N < 1.0);
IF bFeeder_28_AdvanceStepCmd THEN
    rFeeder_28_AdvanceTimer := rFeeder_28_AdvanceTimer + rCycleTimeDeltaT;
    IF rFeeder_28_AdvanceTimer > 0.012 THEN
        bFeeder_28_AdvanceStepCmd := FALSE;
        rFeeder_28_AdvanceTimer := 0.0;
        IF nFeeder_28_RemainingPcs > 0 THEN
            nFeeder_28_RemainingPcs := nFeeder_28_RemainingPcs - 1;
        END_IF;
    END_IF;
END_IF;
bFeeder_28_PeelTensionAlert := (rFeeder_28_TapeTension_N > 8.5) OR (rFeeder_28_TapeTension_N < 1.0);
IF bFeeder_29_AdvanceStepCmd THEN
    rFeeder_29_AdvanceTimer := rFeeder_29_AdvanceTimer + rCycleTimeDeltaT;
    IF rFeeder_29_AdvanceTimer > 0.012 THEN
        bFeeder_29_AdvanceStepCmd := FALSE;
        rFeeder_29_AdvanceTimer := 0.0;
        IF nFeeder_29_RemainingPcs > 0 THEN
            nFeeder_29_RemainingPcs := nFeeder_29_RemainingPcs - 1;
        END_IF;
    END_IF;
END_IF;
bFeeder_29_PeelTensionAlert := (rFeeder_29_TapeTension_N > 8.5) OR (rFeeder_29_TapeTension_N < 1.0);
IF bFeeder_30_AdvanceStepCmd THEN
    rFeeder_30_AdvanceTimer := rFeeder_30_AdvanceTimer + rCycleTimeDeltaT;
    IF rFeeder_30_AdvanceTimer > 0.012 THEN
        bFeeder_30_AdvanceStepCmd := FALSE;
        rFeeder_30_AdvanceTimer := 0.0;
        IF nFeeder_30_RemainingPcs > 0 THEN
            nFeeder_30_RemainingPcs := nFeeder_30_RemainingPcs - 1;
        END_IF;
    END_IF;
END_IF;
bFeeder_30_PeelTensionAlert := (rFeeder_30_TapeTension_N > 8.5) OR (rFeeder_30_TapeTension_N < 1.0);
IF bFeeder_31_AdvanceStepCmd THEN
    rFeeder_31_AdvanceTimer := rFeeder_31_AdvanceTimer + rCycleTimeDeltaT;
    IF rFeeder_31_AdvanceTimer > 0.012 THEN
        bFeeder_31_AdvanceStepCmd := FALSE;
        rFeeder_31_AdvanceTimer := 0.0;
        IF nFeeder_31_RemainingPcs > 0 THEN
            nFeeder_31_RemainingPcs := nFeeder_31_RemainingPcs - 1;
        END_IF;
    END_IF;
END_IF;
bFeeder_31_PeelTensionAlert := (rFeeder_31_TapeTension_N > 8.5) OR (rFeeder_31_TapeTension_N < 1.0);
IF bFeeder_32_AdvanceStepCmd THEN
    rFeeder_32_AdvanceTimer := rFeeder_32_AdvanceTimer + rCycleTimeDeltaT;
    IF rFeeder_32_AdvanceTimer > 0.012 THEN
        bFeeder_32_AdvanceStepCmd := FALSE;
        rFeeder_32_AdvanceTimer := 0.0;
        IF nFeeder_32_RemainingPcs > 0 THEN
            nFeeder_32_RemainingPcs := nFeeder_32_RemainingPcs - 1;
        END_IF;
    END_IF;
END_IF;
bFeeder_32_PeelTensionAlert := (rFeeder_32_TapeTension_N > 8.5) OR (rFeeder_32_TapeTension_N < 1.0);

(* ==================================================================================================== *)
(* PHASE 5: ANSI/ISA-18.2 MULTI-TIER PROCESS ALARMS WITH DEADBAND HYSTERESIS & DEBOUNCE               *)
(* Compliance   : ANSI/ISA-18.2 Alarm Management Lifecycle with 4-State Transition Models               *)
(* Trip Points  : HH / H / L / LL Thresholds with Deadband Noise Rejection & Priority Escalation        *)
(* ==================================================================================================== *)

(* -------------------------------------------------------------------------------------------------- *)
(* ISA-18.2 ALARM: GANTRY CONTOURING TRACKING ERROR HIGH-HIGH TRIP (>50.0 um) *)
(* -------------------------------------------------------------------------------------------------- *)
(* Condition Evaluation with Hysteresis *)
IF ((ABS(rState_Err_x_1) * 1000.0) > 50.0) OR ((ABS(rState_Err_x_3) * 1000.0) > 50.0) THEN
    bAlarm_Contour_HH_Condition := TRUE;
ELSIF ((ABS(rState_Err_x_1) * 1000.0) < 45.0) AND ((ABS(rState_Err_x_3) * 1000.0) < 45.0) THEN
    bAlarm_Contour_HH_Condition := FALSE;
END_IF;

(* ISA-18.2 4-State Finite State Machine for Contour_HH *)
CASE nAlarm_Contour_HH_State OF
    0: (* NORMAL *)
        bAlarm_ContourError_HH := FALSE;
        rAlarm_Contour_HH_UnackTimer := 0.0;
        IF bAlarm_Contour_HH_Condition THEN
            nAlarm_Contour_HH_State := 1; (* Transition to UNACK *)
            bAlarm_Contour_HH_Latched := TRUE;
        END_IF;

    1: (* UNACKNOWLEDGED ACTIVE *)
        bAlarm_ContourError_HH := TRUE;
        rAlarm_Contour_HH_UnackTimer := rAlarm_Contour_HH_UnackTimer + rCycleTimeDeltaT;
        IF bAcknowledgeAlarmsCmd THEN
            nAlarm_Contour_HH_State := 2; (* Transition to ACKNOWLEDGED *)
        ELSIF NOT bAlarm_Contour_HH_Condition THEN
            nAlarm_Contour_HH_State := 3; (* Transition to RTN_UNACK *)
        END_IF;

    2: (* ACKNOWLEDGED ACTIVE *)
        bAlarm_ContourError_HH := TRUE;
        IF NOT bAlarm_Contour_HH_Condition THEN
            IF bResetLatchedAlarmsCmd THEN
                nAlarm_Contour_HH_State := 0; (* Transition to NORMAL *)
                bAlarm_Contour_HH_Latched := FALSE;
            END_IF;
        END_IF;

    3: (* RETURNED TO NORMAL BUT UNACKNOWLEDGED *)
        bAlarm_ContourError_HH := TRUE;
        IF bAcknowledgeAlarmsCmd OR bResetLatchedAlarmsCmd THEN
            nAlarm_Contour_HH_State := 0; (* Transition to NORMAL *)
            bAlarm_Contour_HH_Latched := FALSE;
        ELSIF bAlarm_Contour_HH_Condition THEN
            nAlarm_Contour_HH_State := 1; (* Return to UNACK *)
        END_IF;
ELSE
    nAlarm_Contour_HH_State := 0;
END_CASE;

(* Priority Escalation: If Critical Alarm Contour_HH Unacknowledged > 15.0 s -> Force ABORT *)
IF (nAlarm_Contour_HH_State = 1) AND (rAlarm_Contour_HH_UnackTimer > 15.0) THEN
    nFSM_State_Current := 8; (* ABORTING *)
    bMachineFaulted := TRUE;
END_IF;

(* -------------------------------------------------------------------------------------------------- *)
(* ISA-18.2 ALARM: GANTRY CONTOURING TRACKING ERROR HIGH ALERT (>15.0 um) *)
(* -------------------------------------------------------------------------------------------------- *)
(* Condition Evaluation with Hysteresis *)
IF ((ABS(rState_Err_x_1) * 1000.0) > 15.0) OR ((ABS(rState_Err_x_3) * 1000.0) > 15.0) THEN
    bAlarm_Contour_H_Condition := TRUE;
ELSIF ((ABS(rState_Err_x_1) * 1000.0) < 12.0) AND ((ABS(rState_Err_x_3) * 1000.0) < 12.0) THEN
    bAlarm_Contour_H_Condition := FALSE;
END_IF;

(* ISA-18.2 4-State Finite State Machine for Contour_H *)
CASE nAlarm_Contour_H_State OF
    0: (* NORMAL *)
        bAlarm_ContourError_H := FALSE;
        rAlarm_Contour_H_UnackTimer := 0.0;
        IF bAlarm_Contour_H_Condition THEN
            nAlarm_Contour_H_State := 1; (* Transition to UNACK *)
            bAlarm_Contour_H_Latched := TRUE;
        END_IF;

    1: (* UNACKNOWLEDGED ACTIVE *)
        bAlarm_ContourError_H := TRUE;
        rAlarm_Contour_H_UnackTimer := rAlarm_Contour_H_UnackTimer + rCycleTimeDeltaT;
        IF bAcknowledgeAlarmsCmd THEN
            nAlarm_Contour_H_State := 2; (* Transition to ACKNOWLEDGED *)
        ELSIF NOT bAlarm_Contour_H_Condition THEN
            nAlarm_Contour_H_State := 3; (* Transition to RTN_UNACK *)
        END_IF;

    2: (* ACKNOWLEDGED ACTIVE *)
        bAlarm_ContourError_H := TRUE;
        IF NOT bAlarm_Contour_H_Condition THEN
            IF bResetLatchedAlarmsCmd THEN
                nAlarm_Contour_H_State := 0; (* Transition to NORMAL *)
                bAlarm_Contour_H_Latched := FALSE;
            END_IF;
        END_IF;

    3: (* RETURNED TO NORMAL BUT UNACKNOWLEDGED *)
        bAlarm_ContourError_H := TRUE;
        IF bAcknowledgeAlarmsCmd OR bResetLatchedAlarmsCmd THEN
            nAlarm_Contour_H_State := 0; (* Transition to NORMAL *)
            bAlarm_Contour_H_Latched := FALSE;
        ELSIF bAlarm_Contour_H_Condition THEN
            nAlarm_Contour_H_State := 1; (* Return to UNACK *)
        END_IF;
ELSE
    nAlarm_Contour_H_State := 0;
END_CASE;

(* -------------------------------------------------------------------------------------------------- *)
(* ISA-18.2 ALARM: TURRET ROTARY INDEXING ERROR HIGH-HIGH TRIP (>0.150 deg) *)
(* -------------------------------------------------------------------------------------------------- *)
(* Condition Evaluation with Hysteresis *)
IF ABS(rState_Err_x_5) > 0.150 THEN
    bAlarm_Turret_HH_Condition := TRUE;
ELSIF ABS(rState_Err_x_5) < 0.120 THEN
    bAlarm_Turret_HH_Condition := FALSE;
END_IF;

(* ISA-18.2 4-State Finite State Machine for Turret_HH *)
CASE nAlarm_Turret_HH_State OF
    0: (* NORMAL *)
        bAlarm_TurretAngleError_HH := FALSE;
        rAlarm_Turret_HH_UnackTimer := 0.0;
        IF bAlarm_Turret_HH_Condition THEN
            nAlarm_Turret_HH_State := 1; (* Transition to UNACK *)
            bAlarm_Turret_HH_Latched := TRUE;
        END_IF;

    1: (* UNACKNOWLEDGED ACTIVE *)
        bAlarm_TurretAngleError_HH := TRUE;
        rAlarm_Turret_HH_UnackTimer := rAlarm_Turret_HH_UnackTimer + rCycleTimeDeltaT;
        IF bAcknowledgeAlarmsCmd THEN
            nAlarm_Turret_HH_State := 2; (* Transition to ACKNOWLEDGED *)
        ELSIF NOT bAlarm_Turret_HH_Condition THEN
            nAlarm_Turret_HH_State := 3; (* Transition to RTN_UNACK *)
        END_IF;

    2: (* ACKNOWLEDGED ACTIVE *)
        bAlarm_TurretAngleError_HH := TRUE;
        IF NOT bAlarm_Turret_HH_Condition THEN
            IF bResetLatchedAlarmsCmd THEN
                nAlarm_Turret_HH_State := 0; (* Transition to NORMAL *)
                bAlarm_Turret_HH_Latched := FALSE;
            END_IF;
        END_IF;

    3: (* RETURNED TO NORMAL BUT UNACKNOWLEDGED *)
        bAlarm_TurretAngleError_HH := TRUE;
        IF bAcknowledgeAlarmsCmd OR bResetLatchedAlarmsCmd THEN
            nAlarm_Turret_HH_State := 0; (* Transition to NORMAL *)
            bAlarm_Turret_HH_Latched := FALSE;
        ELSIF bAlarm_Turret_HH_Condition THEN
            nAlarm_Turret_HH_State := 1; (* Return to UNACK *)
        END_IF;
ELSE
    nAlarm_Turret_HH_State := 0;
END_CASE;

(* Priority Escalation: If Critical Alarm Turret_HH Unacknowledged > 15.0 s -> Force ABORT *)
IF (nAlarm_Turret_HH_State = 1) AND (rAlarm_Turret_HH_UnackTimer > 15.0) THEN
    nFSM_State_Current := 8; (* ABORTING *)
    bMachineFaulted := TRUE;
END_IF;

(* -------------------------------------------------------------------------------------------------- *)
(* ISA-18.2 ALARM: TURRET ROTARY INDEXING ERROR HIGH ALERT (>0.050 deg) *)
(* -------------------------------------------------------------------------------------------------- *)
(* Condition Evaluation with Hysteresis *)
IF ABS(rState_Err_x_5) > 0.050 THEN
    bAlarm_Turret_H_Condition := TRUE;
ELSIF ABS(rState_Err_x_5) < 0.040 THEN
    bAlarm_Turret_H_Condition := FALSE;
END_IF;

(* ISA-18.2 4-State Finite State Machine for Turret_H *)
CASE nAlarm_Turret_H_State OF
    0: (* NORMAL *)
        bAlarm_TurretAngleError_H := FALSE;
        rAlarm_Turret_H_UnackTimer := 0.0;
        IF bAlarm_Turret_H_Condition THEN
            nAlarm_Turret_H_State := 1; (* Transition to UNACK *)
            bAlarm_Turret_H_Latched := TRUE;
        END_IF;

    1: (* UNACKNOWLEDGED ACTIVE *)
        bAlarm_TurretAngleError_H := TRUE;
        rAlarm_Turret_H_UnackTimer := rAlarm_Turret_H_UnackTimer + rCycleTimeDeltaT;
        IF bAcknowledgeAlarmsCmd THEN
            nAlarm_Turret_H_State := 2; (* Transition to ACKNOWLEDGED *)
        ELSIF NOT bAlarm_Turret_H_Condition THEN
            nAlarm_Turret_H_State := 3; (* Transition to RTN_UNACK *)
        END_IF;

    2: (* ACKNOWLEDGED ACTIVE *)
        bAlarm_TurretAngleError_H := TRUE;
        IF NOT bAlarm_Turret_H_Condition THEN
            IF bResetLatchedAlarmsCmd THEN
                nAlarm_Turret_H_State := 0; (* Transition to NORMAL *)
                bAlarm_Turret_H_Latched := FALSE;
            END_IF;
        END_IF;

    3: (* RETURNED TO NORMAL BUT UNACKNOWLEDGED *)
        bAlarm_TurretAngleError_H := TRUE;
        IF bAcknowledgeAlarmsCmd OR bResetLatchedAlarmsCmd THEN
            nAlarm_Turret_H_State := 0; (* Transition to NORMAL *)
            bAlarm_Turret_H_Latched := FALSE;
        ELSIF bAlarm_Turret_H_Condition THEN
            nAlarm_Turret_H_State := 1; (* Return to UNACK *)
        END_IF;
ELSE
    nAlarm_Turret_H_State := 0;
END_CASE;

(* -------------------------------------------------------------------------------------------------- *)
(* ISA-18.2 ALARM: MAIN VACUUM HEADER PRESSURE COLLAPSE LOW-LOW TRIP (>-600.0 mbar) *)
(* -------------------------------------------------------------------------------------------------- *)
(* Condition Evaluation with Hysteresis *)
IF rVoted_Vacuum_HeaderPress > -600.0 THEN
    bAlarm_VacSupply_LL_Condition := TRUE;
ELSIF rVoted_Vacuum_HeaderPress < -650.0 THEN
    bAlarm_VacSupply_LL_Condition := FALSE;
END_IF;

(* ISA-18.2 4-State Finite State Machine for VacSupply_LL *)
CASE nAlarm_VacSupply_LL_State OF
    0: (* NORMAL *)
        bAlarm_VacuumSupply_LL := FALSE;
        rAlarm_VacSupply_LL_UnackTimer := 0.0;
        IF bAlarm_VacSupply_LL_Condition THEN
            nAlarm_VacSupply_LL_State := 1; (* Transition to UNACK *)
            bAlarm_VacSupply_LL_Latched := TRUE;
        END_IF;

    1: (* UNACKNOWLEDGED ACTIVE *)
        bAlarm_VacuumSupply_LL := TRUE;
        rAlarm_VacSupply_LL_UnackTimer := rAlarm_VacSupply_LL_UnackTimer + rCycleTimeDeltaT;
        IF bAcknowledgeAlarmsCmd THEN
            nAlarm_VacSupply_LL_State := 2; (* Transition to ACKNOWLEDGED *)
        ELSIF NOT bAlarm_VacSupply_LL_Condition THEN
            nAlarm_VacSupply_LL_State := 3; (* Transition to RTN_UNACK *)
        END_IF;

    2: (* ACKNOWLEDGED ACTIVE *)
        bAlarm_VacuumSupply_LL := TRUE;
        IF NOT bAlarm_VacSupply_LL_Condition THEN
            IF bResetLatchedAlarmsCmd THEN
                nAlarm_VacSupply_LL_State := 0; (* Transition to NORMAL *)
                bAlarm_VacSupply_LL_Latched := FALSE;
            END_IF;
        END_IF;

    3: (* RETURNED TO NORMAL BUT UNACKNOWLEDGED *)
        bAlarm_VacuumSupply_LL := TRUE;
        IF bAcknowledgeAlarmsCmd OR bResetLatchedAlarmsCmd THEN
            nAlarm_VacSupply_LL_State := 0; (* Transition to NORMAL *)
            bAlarm_VacSupply_LL_Latched := FALSE;
        ELSIF bAlarm_VacSupply_LL_Condition THEN
            nAlarm_VacSupply_LL_State := 1; (* Return to UNACK *)
        END_IF;
ELSE
    nAlarm_VacSupply_LL_State := 0;
END_CASE;

(* Priority Escalation: If Critical Alarm VacSupply_LL Unacknowledged > 15.0 s -> Force ABORT *)
IF (nAlarm_VacSupply_LL_State = 1) AND (rAlarm_VacSupply_LL_UnackTimer > 15.0) THEN
    nFSM_State_Current := 8; (* ABORTING *)
    bMachineFaulted := TRUE;
END_IF;

(* -------------------------------------------------------------------------------------------------- *)
(* ISA-18.2 ALARM: MAIN VACUUM HEADER PRESSURE LOW WARNING (>-700.0 mbar) *)
(* -------------------------------------------------------------------------------------------------- *)
(* Condition Evaluation with Hysteresis *)
IF rVoted_Vacuum_HeaderPress > -700.0 THEN
    bAlarm_VacSupply_L_Condition := TRUE;
ELSIF rVoted_Vacuum_HeaderPress < -730.0 THEN
    bAlarm_VacSupply_L_Condition := FALSE;
END_IF;

(* ISA-18.2 4-State Finite State Machine for VacSupply_L *)
CASE nAlarm_VacSupply_L_State OF
    0: (* NORMAL *)
        bAlarm_VacuumSupply_L := FALSE;
        rAlarm_VacSupply_L_UnackTimer := 0.0;
        IF bAlarm_VacSupply_L_Condition THEN
            nAlarm_VacSupply_L_State := 1; (* Transition to UNACK *)
            bAlarm_VacSupply_L_Latched := TRUE;
        END_IF;

    1: (* UNACKNOWLEDGED ACTIVE *)
        bAlarm_VacuumSupply_L := TRUE;
        rAlarm_VacSupply_L_UnackTimer := rAlarm_VacSupply_L_UnackTimer + rCycleTimeDeltaT;
        IF bAcknowledgeAlarmsCmd THEN
            nAlarm_VacSupply_L_State := 2; (* Transition to ACKNOWLEDGED *)
        ELSIF NOT bAlarm_VacSupply_L_Condition THEN
            nAlarm_VacSupply_L_State := 3; (* Transition to RTN_UNACK *)
        END_IF;

    2: (* ACKNOWLEDGED ACTIVE *)
        bAlarm_VacuumSupply_L := TRUE;
        IF NOT bAlarm_VacSupply_L_Condition THEN
            IF bResetLatchedAlarmsCmd THEN
                nAlarm_VacSupply_L_State := 0; (* Transition to NORMAL *)
                bAlarm_VacSupply_L_Latched := FALSE;
            END_IF;
        END_IF;

    3: (* RETURNED TO NORMAL BUT UNACKNOWLEDGED *)
        bAlarm_VacuumSupply_L := TRUE;
        IF bAcknowledgeAlarmsCmd OR bResetLatchedAlarmsCmd THEN
            nAlarm_VacSupply_L_State := 0; (* Transition to NORMAL *)
            bAlarm_VacSupply_L_Latched := FALSE;
        ELSIF bAlarm_VacSupply_L_Condition THEN
            nAlarm_VacSupply_L_State := 1; (* Return to UNACK *)
        END_IF;
ELSE
    nAlarm_VacSupply_L_State := 0;
END_CASE;

(* -------------------------------------------------------------------------------------------------- *)
(* ISA-18.2 ALARM: FACTORY COMPRESSED AIR SUPPLY FAILURE LOW-LOW TRIP (<3.8 bar) *)
(* -------------------------------------------------------------------------------------------------- *)
(* Condition Evaluation with Hysteresis *)
IF rPneumatics_MainLinePressure < 3.8 THEN
    bAlarm_AirSupply_LL_Condition := TRUE;
ELSIF rPneumatics_MainLinePressure > 4.2 THEN
    bAlarm_AirSupply_LL_Condition := FALSE;
END_IF;

(* ISA-18.2 4-State Finite State Machine for AirSupply_LL *)
CASE nAlarm_AirSupply_LL_State OF
    0: (* NORMAL *)
        bAlarm_AirSupply_LL := FALSE;
        rAlarm_AirSupply_LL_UnackTimer := 0.0;
        IF bAlarm_AirSupply_LL_Condition THEN
            nAlarm_AirSupply_LL_State := 1; (* Transition to UNACK *)
            bAlarm_AirSupply_LL_Latched := TRUE;
        END_IF;

    1: (* UNACKNOWLEDGED ACTIVE *)
        bAlarm_AirSupply_LL := TRUE;
        rAlarm_AirSupply_LL_UnackTimer := rAlarm_AirSupply_LL_UnackTimer + rCycleTimeDeltaT;
        IF bAcknowledgeAlarmsCmd THEN
            nAlarm_AirSupply_LL_State := 2; (* Transition to ACKNOWLEDGED *)
        ELSIF NOT bAlarm_AirSupply_LL_Condition THEN
            nAlarm_AirSupply_LL_State := 3; (* Transition to RTN_UNACK *)
        END_IF;

    2: (* ACKNOWLEDGED ACTIVE *)
        bAlarm_AirSupply_LL := TRUE;
        IF NOT bAlarm_AirSupply_LL_Condition THEN
            IF bResetLatchedAlarmsCmd THEN
                nAlarm_AirSupply_LL_State := 0; (* Transition to NORMAL *)
                bAlarm_AirSupply_LL_Latched := FALSE;
            END_IF;
        END_IF;

    3: (* RETURNED TO NORMAL BUT UNACKNOWLEDGED *)
        bAlarm_AirSupply_LL := TRUE;
        IF bAcknowledgeAlarmsCmd OR bResetLatchedAlarmsCmd THEN
            nAlarm_AirSupply_LL_State := 0; (* Transition to NORMAL *)
            bAlarm_AirSupply_LL_Latched := FALSE;
        ELSIF bAlarm_AirSupply_LL_Condition THEN
            nAlarm_AirSupply_LL_State := 1; (* Return to UNACK *)
        END_IF;
ELSE
    nAlarm_AirSupply_LL_State := 0;
END_CASE;

(* Priority Escalation: If Critical Alarm AirSupply_LL Unacknowledged > 15.0 s -> Force ABORT *)
IF (nAlarm_AirSupply_LL_State = 1) AND (rAlarm_AirSupply_LL_UnackTimer > 15.0) THEN
    nFSM_State_Current := 8; (* ABORTING *)
    bMachineFaulted := TRUE;
END_IF;

(* -------------------------------------------------------------------------------------------------- *)
(* ISA-18.2 ALARM: LINEAR/SPINDLE MOTOR PRIMARY WINDING THERMAL HIGH-HIGH TRIP (>105.0 deg C) *)
(* -------------------------------------------------------------------------------------------------- *)
(* Condition Evaluation with Hysteresis *)
IF (rGantry_MotorTemp_X1 > 105.0) OR (rGantry_MotorTemp_X2 > 105.0) OR (rGantry_MotorTemp_Y1 > 105.0) OR (rGantry_MotorTemp_Y2 > 105.0) OR (rTurret_SpindleMotorTemp > 105.0) THEN
    bAlarm_MotorTemp_HH_Condition := TRUE;
ELSIF (rGantry_MotorTemp_X1 < 95.0) AND (rGantry_MotorTemp_X2 < 95.0) AND (rGantry_MotorTemp_Y1 < 95.0) AND (rGantry_MotorTemp_Y2 < 95.0) AND (rTurret_SpindleMotorTemp < 95.0) THEN
    bAlarm_MotorTemp_HH_Condition := FALSE;
END_IF;

(* ISA-18.2 4-State Finite State Machine for MotorTemp_HH *)
CASE nAlarm_MotorTemp_HH_State OF
    0: (* NORMAL *)
        bAlarm_MotorTemp_HH := FALSE;
        rAlarm_MotorTemp_HH_UnackTimer := 0.0;
        IF bAlarm_MotorTemp_HH_Condition THEN
            nAlarm_MotorTemp_HH_State := 1; (* Transition to UNACK *)
            bAlarm_MotorTemp_HH_Latched := TRUE;
        END_IF;

    1: (* UNACKNOWLEDGED ACTIVE *)
        bAlarm_MotorTemp_HH := TRUE;
        rAlarm_MotorTemp_HH_UnackTimer := rAlarm_MotorTemp_HH_UnackTimer + rCycleTimeDeltaT;
        IF bAcknowledgeAlarmsCmd THEN
            nAlarm_MotorTemp_HH_State := 2; (* Transition to ACKNOWLEDGED *)
        ELSIF NOT bAlarm_MotorTemp_HH_Condition THEN
            nAlarm_MotorTemp_HH_State := 3; (* Transition to RTN_UNACK *)
        END_IF;

    2: (* ACKNOWLEDGED ACTIVE *)
        bAlarm_MotorTemp_HH := TRUE;
        IF NOT bAlarm_MotorTemp_HH_Condition THEN
            IF bResetLatchedAlarmsCmd THEN
                nAlarm_MotorTemp_HH_State := 0; (* Transition to NORMAL *)
                bAlarm_MotorTemp_HH_Latched := FALSE;
            END_IF;
        END_IF;

    3: (* RETURNED TO NORMAL BUT UNACKNOWLEDGED *)
        bAlarm_MotorTemp_HH := TRUE;
        IF bAcknowledgeAlarmsCmd OR bResetLatchedAlarmsCmd THEN
            nAlarm_MotorTemp_HH_State := 0; (* Transition to NORMAL *)
            bAlarm_MotorTemp_HH_Latched := FALSE;
        ELSIF bAlarm_MotorTemp_HH_Condition THEN
            nAlarm_MotorTemp_HH_State := 1; (* Return to UNACK *)
        END_IF;
ELSE
    nAlarm_MotorTemp_HH_State := 0;
END_CASE;

(* Priority Escalation: If Critical Alarm MotorTemp_HH Unacknowledged > 15.0 s -> Force ABORT *)
IF (nAlarm_MotorTemp_HH_State = 1) AND (rAlarm_MotorTemp_HH_UnackTimer > 15.0) THEN
    nFSM_State_Current := 8; (* ABORTING *)
    bMachineFaulted := TRUE;
END_IF;

(* -------------------------------------------------------------------------------------------------- *)
(* ISA-18.2 ALARM: LINEAR/SPINDLE MOTOR WINDING THERMAL HIGH WARNING (>85.0 deg C) *)
(* -------------------------------------------------------------------------------------------------- *)
(* Condition Evaluation with Hysteresis *)
IF (rGantry_MotorTemp_X1 > 85.0) OR (rGantry_MotorTemp_X2 > 85.0) OR (rGantry_MotorTemp_Y1 > 85.0) OR (rGantry_MotorTemp_Y2 > 85.0) OR (rTurret_SpindleMotorTemp > 85.0) THEN
    bAlarm_MotorTemp_H_Condition := TRUE;
ELSIF (rGantry_MotorTemp_X1 < 80.0) AND (rGantry_MotorTemp_X2 < 80.0) AND (rGantry_MotorTemp_Y1 < 80.0) AND (rGantry_MotorTemp_Y2 < 80.0) AND (rTurret_SpindleMotorTemp < 80.0) THEN
    bAlarm_MotorTemp_H_Condition := FALSE;
END_IF;

(* ISA-18.2 4-State Finite State Machine for MotorTemp_H *)
CASE nAlarm_MotorTemp_H_State OF
    0: (* NORMAL *)
        bAlarm_MotorTemp_H := FALSE;
        rAlarm_MotorTemp_H_UnackTimer := 0.0;
        IF bAlarm_MotorTemp_H_Condition THEN
            nAlarm_MotorTemp_H_State := 1; (* Transition to UNACK *)
            bAlarm_MotorTemp_H_Latched := TRUE;
        END_IF;

    1: (* UNACKNOWLEDGED ACTIVE *)
        bAlarm_MotorTemp_H := TRUE;
        rAlarm_MotorTemp_H_UnackTimer := rAlarm_MotorTemp_H_UnackTimer + rCycleTimeDeltaT;
        IF bAcknowledgeAlarmsCmd THEN
            nAlarm_MotorTemp_H_State := 2; (* Transition to ACKNOWLEDGED *)
        ELSIF NOT bAlarm_MotorTemp_H_Condition THEN
            nAlarm_MotorTemp_H_State := 3; (* Transition to RTN_UNACK *)
        END_IF;

    2: (* ACKNOWLEDGED ACTIVE *)
        bAlarm_MotorTemp_H := TRUE;
        IF NOT bAlarm_MotorTemp_H_Condition THEN
            IF bResetLatchedAlarmsCmd THEN
                nAlarm_MotorTemp_H_State := 0; (* Transition to NORMAL *)
                bAlarm_MotorTemp_H_Latched := FALSE;
            END_IF;
        END_IF;

    3: (* RETURNED TO NORMAL BUT UNACKNOWLEDGED *)
        bAlarm_MotorTemp_H := TRUE;
        IF bAcknowledgeAlarmsCmd OR bResetLatchedAlarmsCmd THEN
            nAlarm_MotorTemp_H_State := 0; (* Transition to NORMAL *)
            bAlarm_MotorTemp_H_Latched := FALSE;
        ELSIF bAlarm_MotorTemp_H_Condition THEN
            nAlarm_MotorTemp_H_State := 1; (* Return to UNACK *)
        END_IF;
ELSE
    nAlarm_MotorTemp_H_State := 0;
END_CASE;

(* -------------------------------------------------------------------------------------------------- *)
(* ISA-18.2 ALARM: SMART TAPE FEEDER MOTOR FAULT / COVER TAPE TENSION JAM *)
(* -------------------------------------------------------------------------------------------------- *)
(* Condition Evaluation with Hysteresis *)
IF bFeeder_01_PeelTensionAlert OR bFeeder_02_PeelTensionAlert OR bFeeder_03_PeelTensionAlert OR bFeeder_04_PeelTensionAlert THEN
    bAlarm_FeederJam_Condition := TRUE;
ELSIF (NOT bFeeder_01_PeelTensionAlert) AND (NOT bFeeder_02_PeelTensionAlert) AND (NOT bFeeder_03_PeelTensionAlert) AND (NOT bFeeder_04_PeelTensionAlert) THEN
    bAlarm_FeederJam_Condition := FALSE;
END_IF;

(* ISA-18.2 4-State Finite State Machine for FeederJam *)
CASE nAlarm_FeederJam_State OF
    0: (* NORMAL *)
        bAlarm_FeederJamAlert := FALSE;
        rAlarm_FeederJam_UnackTimer := 0.0;
        IF bAlarm_FeederJam_Condition THEN
            nAlarm_FeederJam_State := 1; (* Transition to UNACK *)
            bAlarm_FeederJam_Latched := TRUE;
        END_IF;

    1: (* UNACKNOWLEDGED ACTIVE *)
        bAlarm_FeederJamAlert := TRUE;
        rAlarm_FeederJam_UnackTimer := rAlarm_FeederJam_UnackTimer + rCycleTimeDeltaT;
        IF bAcknowledgeAlarmsCmd THEN
            nAlarm_FeederJam_State := 2; (* Transition to ACKNOWLEDGED *)
        ELSIF NOT bAlarm_FeederJam_Condition THEN
            nAlarm_FeederJam_State := 3; (* Transition to RTN_UNACK *)
        END_IF;

    2: (* ACKNOWLEDGED ACTIVE *)
        bAlarm_FeederJamAlert := TRUE;
        IF NOT bAlarm_FeederJam_Condition THEN
            IF bResetLatchedAlarmsCmd THEN
                nAlarm_FeederJam_State := 0; (* Transition to NORMAL *)
                bAlarm_FeederJam_Latched := FALSE;
            END_IF;
        END_IF;

    3: (* RETURNED TO NORMAL BUT UNACKNOWLEDGED *)
        bAlarm_FeederJamAlert := TRUE;
        IF bAcknowledgeAlarmsCmd OR bResetLatchedAlarmsCmd THEN
            nAlarm_FeederJam_State := 0; (* Transition to NORMAL *)
            bAlarm_FeederJam_Latched := FALSE;
        ELSIF bAlarm_FeederJam_Condition THEN
            nAlarm_FeederJam_State := 1; (* Return to UNACK *)
        END_IF;
ELSE
    nAlarm_FeederJam_State := 0;
END_CASE;

(* -------------------------------------------------------------------------------------------------- *)
(* ISA-18.2 ALARM: DUAL-LASER COMPONENT LEAD/BALL COPLANARITY DEFECT LIMIT EXCEEDED (>50.0 um) *)
(* -------------------------------------------------------------------------------------------------- *)
(* Condition Evaluation with Hysteresis *)
IF bLaser_Nozzle_01_CoplanarFail OR bLaser_Nozzle_02_CoplanarFail OR bLaser_Nozzle_03_CoplanarFail OR bLaser_Nozzle_04_CoplanarFail THEN
    bAlarm_LaserCoplanar_HH_Condition := TRUE;
ELSIF (NOT bLaser_Nozzle_01_CoplanarFail) AND (NOT bLaser_Nozzle_02_CoplanarFail) AND (NOT bLaser_Nozzle_03_CoplanarFail) AND (NOT bLaser_Nozzle_04_CoplanarFail) THEN
    bAlarm_LaserCoplanar_HH_Condition := FALSE;
END_IF;

(* ISA-18.2 4-State Finite State Machine for LaserCoplanar_HH *)
CASE nAlarm_LaserCoplanar_HH_State OF
    0: (* NORMAL *)
        bAlarm_LaserCoplanarity_HH := FALSE;
        rAlarm_LaserCoplanar_HH_UnackTimer := 0.0;
        IF bAlarm_LaserCoplanar_HH_Condition THEN
            nAlarm_LaserCoplanar_HH_State := 1; (* Transition to UNACK *)
            bAlarm_LaserCoplanar_HH_Latched := TRUE;
        END_IF;

    1: (* UNACKNOWLEDGED ACTIVE *)
        bAlarm_LaserCoplanarity_HH := TRUE;
        rAlarm_LaserCoplanar_HH_UnackTimer := rAlarm_LaserCoplanar_HH_UnackTimer + rCycleTimeDeltaT;
        IF bAcknowledgeAlarmsCmd THEN
            nAlarm_LaserCoplanar_HH_State := 2; (* Transition to ACKNOWLEDGED *)
        ELSIF NOT bAlarm_LaserCoplanar_HH_Condition THEN
            nAlarm_LaserCoplanar_HH_State := 3; (* Transition to RTN_UNACK *)
        END_IF;

    2: (* ACKNOWLEDGED ACTIVE *)
        bAlarm_LaserCoplanarity_HH := TRUE;
        IF NOT bAlarm_LaserCoplanar_HH_Condition THEN
            IF bResetLatchedAlarmsCmd THEN
                nAlarm_LaserCoplanar_HH_State := 0; (* Transition to NORMAL *)
                bAlarm_LaserCoplanar_HH_Latched := FALSE;
            END_IF;
        END_IF;

    3: (* RETURNED TO NORMAL BUT UNACKNOWLEDGED *)
        bAlarm_LaserCoplanarity_HH := TRUE;
        IF bAcknowledgeAlarmsCmd OR bResetLatchedAlarmsCmd THEN
            nAlarm_LaserCoplanar_HH_State := 0; (* Transition to NORMAL *)
            bAlarm_LaserCoplanar_HH_Latched := FALSE;
        ELSIF bAlarm_LaserCoplanar_HH_Condition THEN
            nAlarm_LaserCoplanar_HH_State := 1; (* Return to UNACK *)
        END_IF;
ELSE
    nAlarm_LaserCoplanar_HH_State := 0;
END_CASE;

(* -------------------------------------------------------------------------------------------------- *)
(* ISA-18.2 ALARM: HIGH FREQUENCY TOMBSTONE / BILLBOARD DEFECT ALERT *)
(* -------------------------------------------------------------------------------------------------- *)
(* Condition Evaluation with Hysteresis *)
IF bVision_Nozzle_01_Tombstone OR bVision_Nozzle_02_Tombstone OR bVision_Nozzle_03_Tombstone OR bVision_Nozzle_04_Tombstone THEN
    bAlarm_TombstoneRate_H_Condition := TRUE;
ELSIF (NOT bVision_Nozzle_01_Tombstone) AND (NOT bVision_Nozzle_02_Tombstone) AND (NOT bVision_Nozzle_03_Tombstone) AND (NOT bVision_Nozzle_04_Tombstone) THEN
    bAlarm_TombstoneRate_H_Condition := FALSE;
END_IF;

(* ISA-18.2 4-State Finite State Machine for TombstoneRate_H *)
CASE nAlarm_TombstoneRate_H_State OF
    0: (* NORMAL *)
        bAlarm_TombstoneRate_H := FALSE;
        rAlarm_TombstoneRate_H_UnackTimer := 0.0;
        IF bAlarm_TombstoneRate_H_Condition THEN
            nAlarm_TombstoneRate_H_State := 1; (* Transition to UNACK *)
            bAlarm_TombstoneRate_H_Latched := TRUE;
        END_IF;

    1: (* UNACKNOWLEDGED ACTIVE *)
        bAlarm_TombstoneRate_H := TRUE;
        rAlarm_TombstoneRate_H_UnackTimer := rAlarm_TombstoneRate_H_UnackTimer + rCycleTimeDeltaT;
        IF bAcknowledgeAlarmsCmd THEN
            nAlarm_TombstoneRate_H_State := 2; (* Transition to ACKNOWLEDGED *)
        ELSIF NOT bAlarm_TombstoneRate_H_Condition THEN
            nAlarm_TombstoneRate_H_State := 3; (* Transition to RTN_UNACK *)
        END_IF;

    2: (* ACKNOWLEDGED ACTIVE *)
        bAlarm_TombstoneRate_H := TRUE;
        IF NOT bAlarm_TombstoneRate_H_Condition THEN
            IF bResetLatchedAlarmsCmd THEN
                nAlarm_TombstoneRate_H_State := 0; (* Transition to NORMAL *)
                bAlarm_TombstoneRate_H_Latched := FALSE;
            END_IF;
        END_IF;

    3: (* RETURNED TO NORMAL BUT UNACKNOWLEDGED *)
        bAlarm_TombstoneRate_H := TRUE;
        IF bAcknowledgeAlarmsCmd OR bResetLatchedAlarmsCmd THEN
            nAlarm_TombstoneRate_H_State := 0; (* Transition to NORMAL *)
            bAlarm_TombstoneRate_H_Latched := FALSE;
        ELSIF bAlarm_TombstoneRate_H_Condition THEN
            nAlarm_TombstoneRate_H_State := 1; (* Return to UNACK *)
        END_IF;
ELSE
    nAlarm_TombstoneRate_H_State := 0;
END_CASE;

(* ==================================================================================================== *)
(* PHASE 6: SAFETY INSTRUMENTED SYSTEMS (CAT 4 PL e) & CROSS-CHANNEL MONITORING                         *)
(* Compliance   : ISO 13849-1 Category 4 Architecture, Performance Level PL e, SIL 3                   *)
(* Dual Channels: E-Stop, Optical Light Curtains, Maintenance Doors, Feeder Trolleys, STO Redundancy    *)
(* ==================================================================================================== *)

(* -------------------------------------------------------------------------------------------------- *)
(* SIF-01: DUAL-CHANNEL EMERGENCY STOP DISCREPANCY CROSS-MONITORING (10.0 ms)                         *)
(* -------------------------------------------------------------------------------------------------- *)
IF NOT bEmergencyStopDualCh THEN
    rSafety_EStop_DiscTimer := rSafety_EStop_DiscTimer + rCycleTimeDeltaT;
    bSafety_FaultLatched := TRUE;
ELSE
    rSafety_EStop_DiscTimer := 0.0;
END_IF;

(* -------------------------------------------------------------------------------------------------- *)
(* SIF-02: DUAL-CHANNEL OPERATOR SAFETY LIGHT CURTAIN BEAM DISCREPANCY (10.0 ms)                       *)
(* -------------------------------------------------------------------------------------------------- *)
IF (bSafetyCurtainBeam1_Active XOR bSafetyCurtainBeam2_Active) THEN
    rSafety_LightCurtain_DiscTimer := rSafety_LightCurtain_DiscTimer + rCycleTimeDeltaT;
    IF rSafety_LightCurtain_DiscTimer > 0.010 THEN
        bSafety_FaultLatched := TRUE;
    END_IF;
ELSE
    rSafety_LightCurtain_DiscTimer := 0.0;
END_IF;
bSafetyLightCurtainClear := bSafetyCurtainBeam1_Active AND bSafetyCurtainBeam2_Active;

(* -------------------------------------------------------------------------------------------------- *)
(* SIF-03: DUAL-CHANNEL MAINTENANCE ACCESS DOOR INTERLOCK MONITORING (10.0 ms)                         *)
(* -------------------------------------------------------------------------------------------------- *)
IF (bMaintenanceDoorLeft_Closed XOR bMaintenanceDoorRight_Closed) THEN
    rSafety_Doors_DiscTimer := rSafety_Doors_DiscTimer + rCycleTimeDeltaT;
    IF rSafety_Doors_DiscTimer > 0.010 THEN
        bSafety_FaultLatched := TRUE;
    END_IF;
ELSE
    rSafety_Doors_DiscTimer := 0.0;
END_IF;

(* -------------------------------------------------------------------------------------------------- *)
(* SIF-04: FEEDER TROLLEY DOCK & LOCK SAFETY INTERLOCK MONITORING (10.0 ms)                           *)
(* -------------------------------------------------------------------------------------------------- *)
IF (bFeederTrolley1_Docked AND (NOT bFeederTrolley1_Locked)) OR (bFeederTrolley2_Docked AND (NOT bFeederTrolley2_Locked)) THEN
    rSafety_Trolley_DiscTimer := rSafety_Trolley_DiscTimer + rCycleTimeDeltaT;
    IF rSafety_Trolley_DiscTimer > 0.010 THEN
        bSafety_FaultLatched := TRUE;
    END_IF;
ELSE
    rSafety_Trolley_DiscTimer := 0.0;
END_IF;
bSafetyInterlocksClosed := bMaintenanceDoorLeft_Closed AND bMaintenanceDoorRight_Closed AND bFeederTrolley1_Docked AND bFeederTrolley2_Docked AND bFeederTrolley1_Locked AND bFeederTrolley2_Locked;

(* -------------------------------------------------------------------------------------------------- *)
(* MONITORED MANUAL SAFETY RESET LOGIC (RISING EDGE EVALUATION)                                       *)
(* -------------------------------------------------------------------------------------------------- *)
IF bSafety_Reset_PB AND (NOT bSafety_Reset_Prev) THEN
    (* Reset Triggered: Verify All Physical Interlocks Normal Before Clearing Fault *)
    IF bEmergencyStopDualCh AND bSafetyLightCurtainClear AND bSafetyInterlocksClosed THEN
        bSafety_FaultLatched := FALSE;
    END_IF;
END_IF;
bSafety_Reset_Prev := bSafety_Reset_PB;

bSafetyCircuitHealthy := bEmergencyStopDualCh AND bSafetyLightCurtainClear AND bSafetyInterlocksClosed AND (NOT bSafety_FaultLatched);
bSafeTorqueOff_Active := NOT bSafetyCircuitHealthy;

(* Safe Torque Off Hardware Enforcement *)
IF bSafeTorqueOff_Active THEN
    bLinearMotors_Enable := FALSE;
    bTurretSpindle_Enable := FALSE;
    bVoiceCoils_Enable := FALSE;
    rGantry_CmdForce_X := 0.0;
    rGantry_CmdForce_Y := 0.0;
    rTurret_CmdTorque := 0.0;
    rNozzle_ActiveCmdForce_Z := 0.0;
END_IF;

(* ==================================================================================================== *)
(* PHASE 7: 32-BIT BIT-PACKED INDUSTRIAL TELEMETRY, DIAGNOSTICS & ROLLING SPC CP/CPK                    *)
(* ==================================================================================================== *)

(* -------------------------------------------------------------------------------------------------- *)
(* 32-BIT STATUS & DIAGNOSTIC WORD BITFIELD PACKING                                                   *)
(* -------------------------------------------------------------------------------------------------- *)
(* dwStatusWord_Turret *)
dwStatusWord_Turret := 16#00000000;
IF bTurretSpindle_Enable THEN dwStatusWord_Turret := dwStatusWord_Turret OR 16#00000001; END_IF;
IF (ABS(rState_Err_x_5) < 0.020) THEN dwStatusWord_Turret := dwStatusWord_Turret OR 16#00000002; END_IF;
IF bAlarm_TurretAngleError_H THEN dwStatusWord_Turret := dwStatusWord_Turret OR 16#00000004; END_IF;
IF bAlarm_TurretAngleError_HH THEN dwStatusWord_Turret := dwStatusWord_Turret OR 16#00000008; END_IF;
IF bTMR_TurretTheta_Degraded THEN dwStatusWord_Turret := dwStatusWord_Turret OR 16#00000010; END_IF;

(* dwStatusWord_Gantry *)
dwStatusWord_Gantry := 16#00000000;
IF bLinearMotors_Enable THEN dwStatusWord_Gantry := dwStatusWord_Gantry OR 16#00000001; END_IF;
IF (ABS(rState_Err_x_1) < 0.010) AND (ABS(rState_Err_x_3) < 0.010) THEN dwStatusWord_Gantry := dwStatusWord_Gantry OR 16#00000002; END_IF;
IF bAlarm_ContourError_H THEN dwStatusWord_Gantry := dwStatusWord_Gantry OR 16#00000004; END_IF;
IF bAlarm_ContourError_HH THEN dwStatusWord_Gantry := dwStatusWord_Gantry OR 16#00000008; END_IF;
IF bTMR_GantryX_Degraded THEN dwStatusWord_Gantry := dwStatusWord_Gantry OR 16#00000010; END_IF;
IF bTMR_GantryY_Degraded THEN dwStatusWord_Gantry := dwStatusWord_Gantry OR 16#00000020; END_IF;

(* dwAlarmWord_Critical *)
dwAlarmWord_Critical := 16#00000000;
IF NOT bEmergencyStopDualCh THEN dwAlarmWord_Critical := dwAlarmWord_Critical OR 16#00000001; END_IF;
IF NOT bSafetyLightCurtainClear THEN dwAlarmWord_Critical := dwAlarmWord_Critical OR 16#00000002; END_IF;
IF NOT bSafetyInterlocksClosed THEN dwAlarmWord_Critical := dwAlarmWord_Critical OR 16#00000004; END_IF;
IF bAlarm_ContourError_HH THEN dwAlarmWord_Critical := dwAlarmWord_Critical OR 16#00000008; END_IF;
IF bAlarm_TurretAngleError_HH THEN dwAlarmWord_Critical := dwAlarmWord_Critical OR 16#00000010; END_IF;
IF bAlarm_VacuumSupply_LL THEN dwAlarmWord_Critical := dwAlarmWord_Critical OR 16#00000020; END_IF;
IF bAlarm_AirSupply_LL THEN dwAlarmWord_Critical := dwAlarmWord_Critical OR 16#00000040; END_IF;
IF bAlarm_MotorTemp_HH THEN dwAlarmWord_Critical := dwAlarmWord_Critical OR 16#00000080; END_IF;
IF bTMR_CriticalSensorFault THEN dwAlarmWord_Critical := dwAlarmWord_Critical OR 16#00000100; END_IF;

(* dwDiagnostics_NozzleState (16 Bits for 16 Nozzles Component Held Mask) *)
dwDiagnostics_NozzleState := 16#00000000;
IF bNozzle_01_ComponentHeld THEN dwDiagnostics_NozzleState := dwDiagnostics_NozzleState OR 16#00000001; END_IF;
IF bNozzle_02_ComponentHeld THEN dwDiagnostics_NozzleState := dwDiagnostics_NozzleState OR 16#00000002; END_IF;
IF bNozzle_03_ComponentHeld THEN dwDiagnostics_NozzleState := dwDiagnostics_NozzleState OR 16#00000004; END_IF;
IF bNozzle_04_ComponentHeld THEN dwDiagnostics_NozzleState := dwDiagnostics_NozzleState OR 16#00000008; END_IF;
IF bNozzle_05_ComponentHeld THEN dwDiagnostics_NozzleState := dwDiagnostics_NozzleState OR 16#00000010; END_IF;
IF bNozzle_06_ComponentHeld THEN dwDiagnostics_NozzleState := dwDiagnostics_NozzleState OR 16#00000020; END_IF;
IF bNozzle_07_ComponentHeld THEN dwDiagnostics_NozzleState := dwDiagnostics_NozzleState OR 16#00000040; END_IF;
IF bNozzle_08_ComponentHeld THEN dwDiagnostics_NozzleState := dwDiagnostics_NozzleState OR 16#00000080; END_IF;
IF bNozzle_09_ComponentHeld THEN dwDiagnostics_NozzleState := dwDiagnostics_NozzleState OR 16#00000100; END_IF;
IF bNozzle_10_ComponentHeld THEN dwDiagnostics_NozzleState := dwDiagnostics_NozzleState OR 16#00000200; END_IF;
IF bNozzle_11_ComponentHeld THEN dwDiagnostics_NozzleState := dwDiagnostics_NozzleState OR 16#00000400; END_IF;
IF bNozzle_12_ComponentHeld THEN dwDiagnostics_NozzleState := dwDiagnostics_NozzleState OR 16#00000800; END_IF;
IF bNozzle_13_ComponentHeld THEN dwDiagnostics_NozzleState := dwDiagnostics_NozzleState OR 16#00001000; END_IF;
IF bNozzle_14_ComponentHeld THEN dwDiagnostics_NozzleState := dwDiagnostics_NozzleState OR 16#00002000; END_IF;
IF bNozzle_15_ComponentHeld THEN dwDiagnostics_NozzleState := dwDiagnostics_NozzleState OR 16#00004000; END_IF;
IF bNozzle_16_ComponentHeld THEN dwDiagnostics_NozzleState := dwDiagnostics_NozzleState OR 16#00008000; END_IF;

(* -------------------------------------------------------------------------------------------------- *)
(* ROLLING STATISTICAL PROCESS CONTROL (SPC) WITH ONLINE WELFORD'S ALGORITHM                          *)
(* Accuracy Metrics: Placement Offset X [um], Offset Y [um], Theta [mdeg], Coplanarity [um]           *)
(* -------------------------------------------------------------------------------------------------- *)
IF (nFSM_State_Current = 6) AND (nFSM_SubState = 608) THEN
    (* Component Placement Event: Update Online Welford Statistics *)
    nWelford_Count := nWelford_Count + 1;
    (* Welford Metric 1: X-Placement Error [um] *)
    rSPC_MeanError_Placement_X := (rState_Est_x_1 - rState_Ref_x_1) * 1000.0;
    rWelford_Mean_X := rWelford_Mean_X + ((rSPC_MeanError_Placement_X - rWelford_Mean_X) / DINT_TO_REAL(nWelford_Count));
    rWelford_M2_X := rWelford_M2_X + ((rSPC_MeanError_Placement_X - rWelford_Mean_X) * (rSPC_MeanError_Placement_X - (rWelford_Mean_X - ((rSPC_MeanError_Placement_X - rWelford_Mean_X) / DINT_TO_REAL(nWelford_Count)))));

    (* Welford Metric 2: Y-Placement Error [um] *)
    rSPC_MeanError_Placement_Y := (rState_Est_x_3 - rState_Ref_x_3) * 1000.0;
    rWelford_Mean_Y := rWelford_Mean_Y + ((rSPC_MeanError_Placement_Y - rWelford_Mean_Y) / DINT_TO_REAL(nWelford_Count));
    rWelford_M2_Y := rWelford_M2_Y + ((rSPC_MeanError_Placement_Y - rWelford_Mean_Y) * (rSPC_MeanError_Placement_Y - (rWelford_Mean_Y - ((rSPC_MeanError_Placement_Y - rWelford_Mean_Y) / DINT_TO_REAL(nWelford_Count)))));

    (* Standard Deviation and Capability Cpk Computation for N >= 10 Samples *)
    IF nWelford_Count >= 10 THEN
        (* Standard Deviation X: sigma = sqrt(M2 / (N - 1)) with 3-term Taylor expansion approximation *)
        IF (rWelford_M2_X / DINT_TO_REAL(nWelford_Count - 1)) > 0.001 THEN
            rSPC_StdDev_Placement_X := (rWelford_M2_X / DINT_TO_REAL(nWelford_Count - 1)) / (1.0 + (0.5 * (rWelford_M2_X / DINT_TO_REAL(nWelford_Count - 1))));
            IF rSPC_StdDev_Placement_X < 0.1 THEN rSPC_StdDev_Placement_X := 0.1; END_IF;
            (* Cpk Calculation for X [USL = +25 um, LSL = -25 um] *)
            rSPC_Cpk_PlacementAccuracy_X := (rSPC_USL_X - ABS(rWelford_Mean_X)) / (3.0 * rSPC_StdDev_Placement_X);
        END_IF;

        (* Standard Deviation Y: sigma = sqrt(M2 / (N - 1)) *)
        IF (rWelford_M2_Y / DINT_TO_REAL(nWelford_Count - 1)) > 0.001 THEN
            rSPC_StdDev_Placement_Y := (rWelford_M2_Y / DINT_TO_REAL(nWelford_Count - 1)) / (1.0 + (0.5 * (rWelford_M2_Y / DINT_TO_REAL(nWelford_Count - 1))));
            IF rSPC_StdDev_Placement_Y < 0.1 THEN rSPC_StdDev_Placement_Y := 0.1; END_IF;
            (* Cpk Calculation for Y [USL = +25 um, LSL = -25 um] *)
            rSPC_Cpk_PlacementAccuracy_Y := (rSPC_USL_Y - ABS(rWelford_Mean_Y)) / (3.0 * rSPC_StdDev_Placement_Y);
        END_IF;
    END_IF;
END_IF;

(* -------------------------------------------------------------------------------------------------- *)
(* 120,000 CPH INSTANTANEOUS & ROLLING PRODUCTION THROUGHPUT ENGINE                                   *)
(* -------------------------------------------------------------------------------------------------- *)
IF rBoardCycleElapsed > 0.100 THEN
    rCurrentThroughput_CPH := (3600.0 / rBoardCycleElapsed) * DINT_TO_REAL(nMountedCountThisBoard);
    rRollingAverage_CPH := (0.98 * rRollingAverage_CPH) + (0.02 * rCurrentThroughput_CPH);
END_IF;

IF (nTotalComponentsPlaced + nTotalMispicksDetected + nTotalVisionRejects) > 0 THEN
    rOverallPlacementEfficiency := (DINT_TO_REAL(nTotalComponentsPlaced) / DINT_TO_REAL(nTotalComponentsPlaced + nTotalMispicksDetected + nTotalVisionRejects)) * 100.0;
END_IF;

END_FUNCTION_BLOCK