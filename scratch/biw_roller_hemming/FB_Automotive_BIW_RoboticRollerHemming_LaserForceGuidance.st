FUNCTION_BLOCK FB_Automotive_BIW_RoboticRollerHemming_LaserForceGuidance
(* ============================================================================ *)
(* LUMINA V7 CYBER-PHYSICAL INDUSTRIAL AUTOMATION ENGINE                        *)
(* DOMAIN: Automotive & Commercial Vehicles (Robotic Body-in-White Assembly)    *)
(* ASSET: Robotic Closure Roller Hemming Cell (Door, Hood, Tailgate Closures)   *)
(* TOOLING: 3-Pass High-Precision Hemming (Pre-Hem 30 deg, Inter-Hem 60 deg,    *)
(*          Final Flat Hem Tooling with Active Compliant Roller Head)        *)
(* GUIDANCE: Real-Time Laser Seam Tracking with Sheet Flange Gap & Height Triang *)
(* FORCE CONTROL: 6-Axis Piezoelectric Force/Torque Closed-Loop Compliance     *)
(* DISPENSING: Synchronized Polyurethane Hemming Mastic Extrusion System       *)
(* FIXTURE: Anvil Bed Hydraulic/Pneumatic Clamping & Vacuum Part Retention     *)
(* SAFETY STANDARD: ISO 13849-1 Category 4 / PL e & IEC 62061 SIL 3 Interlocks  *)
(* ALARM STANDARD: ANSI/ISA-18.2 Process Alarm Management with Deadbands        *)
(* STATE CONTROL: ISA-TR88.00.02 / PackML 17-State Deterministic FSM Engine      *)
(* SPC QUALITY: 50-Door Rolling Circular Buffer with Online C_p / C_pk Metrics   *)
(* ============================================================================ *)

VAR_INPUT
    (* --- 1. SYSTEM CLOCK, AUTOMATION MASTER ENABLES & RECIPE SELECTION --- *)
    rIn_ScanTime_ms                  : REAL := 10.0;      (* Cyclic deterministic execution period [ms] *)
    bIn_SystemEnable                 : BOOL := FALSE;     (* Master automation cell supervisory enable flag *)
    bIn_CycleStartReq                : BOOL := FALSE;     (* Operator / line PLC auto-cycle start trigger command *)
    bIn_CycleStopReq                 : BOOL := FALSE;     (* Controlled normal cycle stop request command *)
    bIn_AlarmReset                   : BOOL := FALSE;     (* Global alarm acknowledge and unlatch pushbutton *)
    iIn_RecipeID                     : INT := 1;          (* Active vehicle closure recipe (1:FL Door, 2:FR Door, 3:Hood, 4:Liftgate) *)
    rIn_LineSpeedFeed_Pct            : REAL := 100.0;     (* Line master production pacing feedrate override [%] *)
    bIn_DryRunMode                   : BOOL := FALSE;     (* Simulation / dry-run commissioning mode without mastic dispense *)

    (* --- 2. ROBOT CONTROLLER KINEMATICS & TRAJECTORY FEEDBACK --- *)
    rIn_Robot_TCP_X_mm               : REAL := 0.0;       (* Current robot Tool Center Point Cartesian X coordinate [mm] *)
    rIn_Robot_TCP_Y_mm               : REAL := 0.0;       (* Current robot Tool Center Point Cartesian Y coordinate [mm] *)
    rIn_Robot_TCP_Z_mm               : REAL := 0.0;       (* Current robot Tool Center Point Cartesian Z coordinate [mm] *)
    rIn_Robot_TCP_Roll_deg           : REAL := 0.0;       (* Current robot Tool Center Point orientation Roll [deg] *)
    rIn_Robot_TCP_Pitch_deg          : REAL := 0.0;       (* Current robot Tool Center Point orientation Pitch [deg] *)
    rIn_Robot_TCP_Yaw_deg            : REAL := 0.0;       (* Current robot Tool Center Point orientation Yaw [deg] *)
    rIn_Robot_TCP_Velocity_mms       : REAL := 0.0;       (* Robot Tool Center Point actual tangential velocity [mm/s] *)
    rIn_Robot_PathProgress_Pct       : REAL := 0.0;       (* Programmed hemming seam normalized path progress [0.0 to 100.0 %] *)
    rIn_Robot_MaxJointTorque_Pct     : REAL := 0.0;       (* Peak joint servo motor torque utilization across all 6 axes [%] *)
    bIn_Robot_MotionActive           : BOOL := FALSE;     (* Robot controller path interpolator moving status flag *)
    bIn_Robot_PathAtCorner           : BOOL := FALSE;     (* Robot approaching sharp corner geometry transition flag *)

    (* --- 3. 6-AXIS FORCE/TORQUE SENSOR RAW CHANNELS --- *)
    rIn_FT_Raw_Fx_N                  : REAL := 0.0;       (* Raw force along sensor X-axis (tangential friction) [N] *)
    rIn_FT_Raw_Fy_N                  : REAL := 0.0;       (* Raw force along sensor Y-axis (lateral flange guiding) [N] *)
    rIn_FT_Raw_Fz_N                  : REAL := 0.0;       (* Raw force along sensor Z-axis (normal hemming compaction) [N] *)
    rIn_FT_Raw_Mx_Nm                 : REAL := 0.0;       (* Raw torque around sensor X-axis [Nm] *)
    rIn_FT_Raw_My_Nm                 : REAL := 0.0;       (* Raw torque around sensor Y-axis [Nm] *)
    rIn_FT_Raw_Mz_Nm                 : REAL := 0.0;       (* Raw torque around sensor Z-axis [Nm] *)

    (* --- 4. MULTI-CHANNEL 2oo3 TMR SENSOR INPUT TRIADS --- *)
    (* Triad 1: Normal Hemming Compaction Force Fz [N] *)
    rIn_TMR_Fz_ChA_N                 : REAL := 0.0;       (* Piezoelectric load cell bridge A normal force [N] *)
    rIn_TMR_Fz_ChB_N                 : REAL := 0.0;       (* Strain-gauge load cell bridge B normal force [N] *)
    rIn_TMR_Fz_ChC_N                 : REAL := 0.0;       (* Robot motor current observer estimated normal force [N] *)

    (* Triad 2: Lateral Flange Edge Guiding Force Fy [N] *)
    rIn_TMR_Fy_ChA_N                 : REAL := 0.0;       (* Multi-axis sensor channel A lateral guiding force [N] *)
    rIn_TMR_Fy_ChB_N                 : REAL := 0.0;       (* Multi-axis sensor channel B lateral guiding force [N] *)
    rIn_TMR_Fy_ChC_N                 : REAL := 0.0;       (* Compliance deflection observer lateral force [N] *)

    (* Triad 3: Laser Triangulation Seam Flange Gap [mm] *)
    rIn_TMR_LaserGap_ChA_mm          : REAL := 0.0;       (* Laser profilometer optic A measured sheet flange gap [mm] *)
    rIn_TMR_LaserGap_ChB_mm          : REAL := 0.0;       (* Laser profilometer optic B redundant edge gap [mm] *)
    rIn_TMR_LaserGap_ChC_mm          : REAL := 0.0;       (* Vision triangulation edge gap estimate [mm] *)

    (* Triad 4: Laser Triangulation Flange Height [mm] *)
    rIn_TMR_FlangeHeight_ChA_mm      : REAL := 12.0;      (* Laser camera channel A unhemmed flange upright height [mm] *)
    rIn_TMR_FlangeHeight_ChB_mm      : REAL := 12.0;      (* Laser camera channel B unhemmed flange upright height [mm] *)
    rIn_TMR_FlangeHeight_ChC_mm      : REAL := 12.0;      (* Optical edge height triangulation channel C [mm] *)

    (* Triad 5: Polyurethane Mastic Extrusion Header Pressure [bar] *)
    rIn_TMR_MasticPress_ChA_bar      : REAL := 85.0;      (* High-pressure melt transducer Ch A mastic manifold [bar] *)
    rIn_TMR_MasticPress_ChB_bar      : REAL := 85.0;      (* High-pressure melt transducer Ch B mastic manifold [bar] *)
    rIn_TMR_MasticPress_ChC_bar      : REAL := 85.0;      (* Dispensing gear pump servo torque pressure estimate [bar] *)

    (* Triad 6: Roller Tool Bearing Temperature [deg C] *)
    rIn_TMR_RollerTemp_ChA_degC      : REAL := 25.0;      (* Infrared pyrometer roller wheel contact temperature [deg C] *)
    rIn_TMR_RollerTemp_ChB_degC      : REAL := 25.0;      (* Embedded RTD PT100 roller spindle bearing temperature [deg C] *)
    rIn_TMR_RollerTemp_ChC_degC      : REAL := 25.0;      (* Thermal camera roller surface temperature channel C [deg C] *)

    (* Triad 7: Anvil Bed Fixture Hydraulic Clamp Pressure [bar] *)
    rIn_TMR_ClampPress_ChA_bar       : REAL := 120.0;     (* Hydraulic clamping manifold pressure transmitter Ch A [bar] *)
    rIn_TMR_ClampPress_ChB_bar       : REAL := 120.0;     (* Hydraulic clamping manifold pressure transmitter Ch B [bar] *)
    rIn_TMR_ClampPress_ChC_bar       : REAL := 120.0;     (* Accumulator hydraulic holding pressure Ch C [bar] *)

    (* --- 5. OPTICAL LASER SEAM TRACKING DIAGNOSTICS --- *)
    rIn_Laser_EdgeAngle_deg          : REAL := 90.0;      (* Measured sheet metal flange bend angle from horizontal [deg] *)
    rIn_Laser_OpticalConfidence_Pct  : REAL := 98.0;      (* Laser triangulation line profile signal-to-noise ratio [%] *)
    bIn_Laser_TargetTrackLost        : BOOL := FALSE;     (* Laser seam tracker edge loss optical alarm flag *)
    rIn_Laser_StandOff_mm            : REAL := 85.0;      (* Optical distance from laser sensor window to sheet surface [mm] *)

    (* --- 6. POLYURETHANE MASTIC EXTRUSION SYSTEM SENSORS --- *)
    rIn_Mastic_BarrelTemp_degC       : REAL := 45.0;      (* Mastic conditioning heated barrel temperature [deg C] *)
    rIn_Mastic_NozzleTemp_degC       : REAL := 50.0;      (* Extrusion dispensing applicator nozzle tip temperature [deg C] *)
    rIn_Mastic_GearPump_RPM          : REAL := 0.0;       (* Positive displacement gear pump motor actual rotational speed [rpm] *)
    rIn_Mastic_DispenseFlow_mgs      : REAL := 0.0;       (* Coriolis mass flow meter actual mastic dispense rate [mg/s] *)
    rIn_Mastic_DrumLevel_Pct         : REAL := 75.0;      (* 200-liter bulk mastic drum follower-plate level [%] *)
    bIn_Mastic_SnuffBackValveOpen    : BOOL := FALSE;     (* Pneumatic snuff-back shutoff nozzle open limit switch *)

    (* --- 7. ROLLER TOOLING & HEAD MECHANICS --- *)
    rIn_Roller_Diameter_mm           : REAL := 60.0;      (* Calibrated diameter of active hemming roller wheel [mm] *)
    iIn_Roller_ActiveProfileIndex    : INT := 1;          (* Active roller wheel profile (1:30 deg Pre-Hem, 2:60 deg Inter, 3:Flat) *)
    bIn_Roller_ToolChangerLocked     : BOOL := TRUE;      (* Robotic pneumatic tool changer coupling locked sensor *)
    rIn_Roller_WearOffset_mm         : REAL := 0.0;       (* Calibrated radial wear offset compensation [mm] *)
    rIn_Roller_WheelRPM              : REAL := 0.0;       (* Hemming wheel idler rotational encoder speed [rpm] *)

    (* --- 8. ANVIL FIXTURE & PART POSITIONING SENSORS --- *)
    bIn_Anvil_PartPresent_Datum1     : BOOL := FALSE;     (* Inductive part seating sensor at datum pin #1 *)
    bIn_Anvil_PartPresent_Datum2     : BOOL := FALSE;     (* Inductive part seating sensor at datum pin #2 *)
    bIn_Anvil_PartPresent_Datum3     : BOOL := FALSE;     (* Inductive part seating sensor at datum pin #3 *)
    bIn_Anvil_PartPresent_Datum4     : BOOL := FALSE;     (* Inductive part seating sensor at datum pin #4 *)
    rIn_Anvil_VacuumHoldDown_mbar    : REAL := -800.0;    (* Anvil perimeter vacuum suction cup retention level [mbar] *)
    bIn_Anvil_ClampsFullyClosed      : BOOL := FALSE;     (* Hydraulic/pneumatic swing clamp cylinders closed limit switch *)
    bIn_Anvil_ClampsFullyOpened      : BOOL := TRUE;      (* Hydraulic/pneumatic swing clamp cylinders retracted limit switch *)
    rIn_Anvil_BedTemp_degC           : REAL := 22.0;      (* Anvil cast iron foundation bed temperature for thermal drift [deg C] *)

    (* --- 9. ISO 13849-1 CAT 4 / PL e SAFETY DUAL-CHANNEL INTERLOCK INPUTS --- *)
    bIn_SIF_EStop_ChA                : BOOL := TRUE;      (* Emergency Stop dual-channel pushbutton circuit A *)
    bIn_SIF_EStop_ChB                : BOOL := TRUE;      (* Emergency Stop dual-channel pushbutton circuit B *)
    bIn_SIF_CellDoor_ChA             : BOOL := TRUE;      (* Interlocked perimeter enclosure safety gate switch Ch A *)
    bIn_SIF_CellDoor_ChB             : BOOL := TRUE;      (* Interlocked perimeter enclosure safety gate switch Ch B *)
    bIn_SIF_LightCurtain_ChA         : BOOL := TRUE;      (* Infeed transfer optical safety light curtain OSSD 1 *)
    bIn_SIF_LightCurtain_ChB         : BOOL := TRUE;      (* Infeed transfer optical safety light curtain OSSD 2 *)
    bIn_SIF_LaserScanner_ChA         : BOOL := TRUE;      (* Safety laser area scanner warning/stop zone contact A *)
    bIn_SIF_LaserScanner_ChB         : BOOL := TRUE;      (* Safety laser area scanner warning/stop zone contact B *)
    bIn_SIF_Robot_SLS_Active_ChA     : BOOL := TRUE;      (* Robot controller Safely Limited Speed (<250 mm/s) Ch A *)
    bIn_SIF_Robot_SLS_Active_ChB     : BOOL := TRUE;      (* Robot controller Safely Limited Speed (<250 mm/s) Ch B *)
    bIn_SIF_SafetyReset_PB           : BOOL := FALSE;     (* Manual safety supervisor unlatch/reset momentary pushbutton *)
END_VAR

VAR_OUTPUT
    (* --- 1. DYNAMIC ROBOT TRAJECTORY CORRECTION OFFSETS --- *)
    rOut_Robot_DeltaX_mm             : REAL := 0.0;       (* Real-time dynamic path correction offset along X-axis [mm] *)
    rOut_Robot_DeltaY_mm             : REAL := 0.0;       (* Real-time dynamic path correction offset along Y-axis [mm] *)
    rOut_Robot_DeltaZ_mm             : REAL := 0.0;       (* Real-time normal force compliance offset along Z-axis [mm] *)
    rOut_Robot_DeltaRoll_deg         : REAL := 0.0;       (* Dynamic orientation correction Roll angle [deg] *)
    rOut_Robot_DeltaPitch_deg        : REAL := 0.0;       (* Dynamic orientation correction Pitch angle [deg] *)
    rOut_Robot_DeltaYaw_deg          : REAL := 0.0;       (* Dynamic orientation correction Yaw angle [deg] *)
    rOut_Robot_FeedOverride_Pct      : REAL := 100.0;     (* Adaptive robot TCP tangential velocity scale command [%] *)
    bOut_Robot_PathCorrectionValid   : BOOL := FALSE;     (* Dynamic trajectory guidance data valid and verified flag *)

    (* --- 2. 6-AXIS FORCE/TORQUE CONTROL STATUS --- *)
    rOut_FT_ActiveNormalForce_N      : REAL := 0.0;       (* Filtered normal hemming contact force feedback [N] *)
    rOut_FT_ForceTrackingError_N     : REAL := 0.0;       (* Deviation between target and actual compaction force [N] *)
    rOut_FT_LateralGuidingForce_N    : REAL := 0.0;       (* Filtered lateral flange seam tracking reaction force [N] *)
    bOut_FT_ContactEstablished       : BOOL := FALSE;     (* Roller wheel has achieved stable mechanical contact with flange *)
    bOut_FT_ComplianceSaturated      : BOOL := FALSE;     (* Piezoelectric compliance actuator reached displacement limits *)
    rOut_FT_EstimatedStiffness_Nmm   : REAL := 1500.0;    (* Online estimated sheet flange mechanical contact stiffness [N/mm] *)

    (* --- 3. POLYURETHANE MASTIC EXTRUSION ACTUATION --- *)
    rOut_Mastic_PumpRPM_SP           : REAL := 0.0;       (* Dispensing servo gear pump speed setpoint [rpm] *)
    rOut_Mastic_DosingFlow_SP_mgs    : REAL := 0.0;       (* Target mass extrusion flow rate setpoint [mg/s] *)
    bOut_Mastic_SnuffValveCmd        : BOOL := FALSE;     (* Solenoid command to open pneumatic snuff-back shutoff nozzle *)
    bOut_Mastic_HeaterEnable         : BOOL := TRUE;      (* Barrel and nozzle heating zone PID enable command *)
    rOut_Mastic_CumulativeVolume_cm3 : REAL := 0.0;       (* Integrated total mastic volume dispensed in current door cycle [cm3] *)
    bOut_Mastic_ExtrusionInSync      : BOOL := FALSE;     (* Dispense flow verified in tolerance with robot TCP feedrate *)

    (* --- 4. ROLLER HEMMING SEQUENCE & PROCESS STATUS --- *)
    bOut_Hem_Pass1_PreHemActive      : BOOL := FALSE;     (* Pass 1 (30 deg flange pre-hem) currently executing flag *)
    bOut_Hem_Pass2_InterHemActive    : BOOL := FALSE;     (* Pass 2 (60 deg flange intermediate hem) currently executing flag *)
    bOut_Hem_Pass3_FinalHemActive    : BOOL := FALSE;     (* Pass 3 (flat final closure hemming) currently executing flag *)
    bOut_Hem_InspectionActive        : BOOL := FALSE;     (* Post-hemming laser profilometer quality inspection in progress *)
    bOut_Hem_CycleCompleted          : BOOL := FALSE;     (* Complete 3-pass hemming cycle successfully finished flag *)
    rOut_Hem_CycleTime_s             : REAL := 0.0;       (* Active cycle elapsed execution timer [s] *)
    iOut_Hem_ProcessedDoorCount      : DINT := 0;         (* Lifetime total count of processed automotive closure panels *)

    (* --- 5. HEMMING QUALITY PROFILE METRICS --- *)
    rOut_Quality_FinalThickness_mm   : REAL := 0.0;       (* Laser measured final hemmed flange total thickness [mm] *)
    rOut_Quality_HemFlushness_mm     : REAL := 0.0;       (* Closure outer skin to body reference surface flushness [mm] *)
    rOut_Quality_EdgeRollIn_mm       : REAL := 0.0;       (* Sheet edge creep / roll-in deviation from nominal [mm] *)
    rOut_Quality_FlangeCreaseRad_mm  : REAL := 0.0;       (* Measured outer skin bend crease radius [mm] *)
    bOut_Quality_PartPass            : BOOL := FALSE;     (* Closure passed all geometrical and force tolerance criteria *)
    bOut_Quality_PartRework          : BOOL := FALSE;     (* Geometrical discrepancy flagged requiring manual/robotic rework *)
    bOut_Quality_PartScrap           : BOOL := FALSE;     (* Critical defect flagged (cracked skin, extreme underflush) *)

    (* --- 6. ANVIL BED FIXTURE ACTUATION COMMANDS --- *)
    bOut_Anvil_ClampCloseCmd         : BOOL := FALSE;     (* Solenoid valve command to close hydraulic swing clamps *)
    bOut_Anvil_ClampOpenCmd          : BOOL := TRUE;      (* Solenoid valve command to open hydraulic swing clamps *)
    bOut_Anvil_VacuumHoldDownCmd     : BOOL := FALSE;     (* Solenoid valve command to activate bed vacuum retention cups *)
    bOut_Anvil_PartEjectorCmd        : BOOL := FALSE;     (* Pneumatic part lift pins ejector command for shuttle transfer *)

    (* --- 7. PACKML 17-STATE MACHINE STATUS --- *)
    iOut_PackML_State                : INT := 1;          (* Active ISA-TR88.00.02 PackML State ID *)
    iOut_PackML_PrevState            : INT := 1;          (* Previous ISA-TR88.00.02 PackML State ID *)
    iOut_PackML_SubState             : INT := 0;          (* Internal execute sub-state phase step number *)
    rOut_PackML_StateDwell_s         : REAL := 0.0;       (* Elapsed time spent continuously in current PackML state [s] *)
    bOut_PackML_StateComplete        : BOOL := FALSE;     (* Deterministic transition complete handshake flag *)

    (* --- 8. PROCESS ALARMS & DIAGNOSTICS --- *)
    bOut_Alarm_ActiveSummary         : BOOL := FALSE;     (* Global process alarm active summary flag *)
    bOut_Alarm_CriticalTrip          : BOOL := FALSE;     (* High-High emergency cycle abort trip flag *)
    bOut_Alarm_WarningSummary        : BOOL := FALSE;     (* Process warning active summary flag *)
    iOut_Alarm_FirstOutID            : INT := 0;          (* First-out ISA-18.2 trip point identifier [1..24] *)
    iOut_Alarm_ActiveCount           : INT := 0;          (* Total number of concurrently active ISA-18.2 alarm points *)

    (* --- 9. ISO 13849-1 CAT 4 / PL e SAFETY STATUS --- *)
    bOut_SIF_SafeStateActive         : BOOL := FALSE;     (* Safety function tripped: all actuators in de-energized safe state *)
    bOut_SIF_STO_Tripped             : BOOL := FALSE;     (* Safe Torque Off (STO) active to all robot & pump servo drives *)
    bOut_SIF_PerimeterGuardLocked    : BOOL := FALSE;     (* Perimeter enclosure safety gate solenoid lock active command *)
    bOut_SIF_CrossFaultDetected      : BOOL := FALSE;     (* Dual-channel hardware discrepancy or cross-circuit detected *)

    (* --- 10. 32-BIT BIT-PACKED INDUSTRIAL TELEMETRY --- *)
    dOut_StatusWord1                 : DWORD := 16#00000000; (* Primary machine operating state bitmask register *)
    dOut_StatusWord2                 : DWORD := 16#00000000; (* Secondary subsystem & fixture status bitmask register *)
    dOut_AlarmWord1                  : DWORD := 16#00000000; (* ISA-18.2 Critical High-High trip bits 1 to 32 *)
    dOut_AlarmWord2                  : DWORD := 16#00000000; (* ISA-18.2 High / Low warning bits 1 to 32 *)
    dOut_SafetyWord                  : DWORD := 16#00000000; (* ISO 13849-1 Cat 4 safety channels & discrepancy bits *)
    dOut_DiagnosticsWord             : DWORD := 16#00000000; (* TMR degradation, MPC solver convergence & cycle telemetry *)

    (* --- 11. STATISTICAL PROCESS CONTROL (SPC) ONLINE QUALITY METRICS --- *)
    rOut_SPC_Thickness_Mean_mm       : REAL := 3.40;      (* 50-door rolling arithmetic mean of final hem thickness [mm] *)
    rOut_SPC_Thickness_StdDev_mm     : REAL := 0.02;      (* 50-door rolling sample standard deviation of hem thickness [mm] *)
    rOut_SPC_Thickness_Cp            : REAL := 1.67;      (* Process capability index Cp for flange thickness [-] *)
    rOut_SPC_Thickness_Cpk           : REAL := 1.62;      (* Process capability index Cpk for flange thickness [-] *)
    rOut_SPC_Flushness_Mean_mm       : REAL := 0.00;      (* 50-door rolling arithmetic mean of door flushness [mm] *)
    rOut_SPC_Flushness_StdDev_mm     : REAL := 0.03;      (* 50-door rolling sample standard deviation of flushness [mm] *)
    rOut_SPC_Flushness_Cp            : REAL := 1.65;      (* Process capability index Cp for body flushness [-] *)
    rOut_SPC_Flushness_Cpk           : REAL := 1.58;      (* Process capability index Cpk for body flushness [-] *)
    bOut_SPC_OutOfControl_Alarm      : BOOL := FALSE;     (* SPC Nelson rule violation or Cpk < 1.33 quality alert *)
END_VAR

VAR
    (* ======================================================================== *)
    (* CONSTANTS: PACKML 17-STATE DEFINITIONS (ISA-TR88.00.02)                  *)
    (* ======================================================================== *)
    cPACKML_UNDEFINED                : INT := 0;
    cPACKML_STOPPED                  : INT := 1;
    cPACKML_STARTING                 : INT := 2;
    cPACKML_IDLE                     : INT := 3;
    cPACKML_SUSPENDED                : INT := 4;
    cPACKML_EXECUTE                  : INT := 5;
    cPACKML_STOPPING                 : INT := 6;
    cPACKML_ABORTING                 : INT := 7;
    cPACKML_ABORTED                  : INT := 8;
    cPACKML_HOLDING                  : INT := 9;
    cPACKML_HELD                     : INT := 10;
    cPACKML_UNHOLDING                : INT := 11;
    cPACKML_SUSPENDING               : INT := 12;
    cPACKML_UNSUSPENDING             : INT := 13;
    cPACKML_RESETTING                : INT := 14;
    cPACKML_COMPLETING               : INT := 15;
    cPACKML_COMPLETE                 : INT := 16;
    cPACKML_CLEARING                 : INT := 17;

    (* ======================================================================== *)
    (* TIMING & TIME-STEP CONVERSION                                            *)
    (* ======================================================================== *)
    rDt_s                            : REAL := 0.010;     (* Scan period converted to seconds [s] *)
    rCycleTimer_s                    : REAL := 0.0;       (* Master cycle elapsed execution timer [s] *)
    rPackML_DwellTimer_s             : REAL := 0.0;       (* Active state dwell duration accumulator [s] *)
    rSubStateDwellTimer_s            : REAL := 0.0;       (* Active sub-state step dwell duration accumulator [s] *)
    iState_PackML                    : INT := 1;          (* Internal active PackML state variable *)
    iPrevState_PackML                : INT := 1;          (* Internal previous PackML state variable *)
    iSubState_Hem                    : INT := 0;          (* Internal hemming execute phase step variable *)
    iPrevSubState_Hem                : INT := 0;          (* Previous execute sub-state phase step variable *)
    bStateFirstScan                  : BOOL := TRUE;      (* PackML state entry pulse flag *)
    bSubStateFirstScan               : BOOL := TRUE;      (* Sub-state step entry pulse flag *)

    (* ======================================================================== *)
    (* 2oo3 TRIPLE MODULAR REDUNDANCY (TMR) STRUCTURES (7 TRIADS)               *)
    (* ======================================================================== *)
    (* Triad 1: Normal Force Fz [N]                                             *)
    (* Triad 2: Lateral Force Fy [N]                                            *)
    (* Triad 3: Laser Flange Gap [mm]                                           *)
    (* Triad 4: Laser Flange Height [mm]                                        *)
    (* Triad 5: Mastic Extrusion Pressure [bar]                                 *)
    (* Triad 6: Roller Tool Bearing Temperature [deg C]                         *)
    (* Triad 7: Anvil Clamping Hydraulic Pressure [bar]                         *)
    arTMR_Voted                      : ARRAY[1..7] OF REAL; (* Voted fault-tolerant output for each triad *)
    arTMR_DiscrepTimer_AB_s          : ARRAY[1..7] OF REAL; (* Channel A vs B discrepancy timer [s] *)
    arTMR_DiscrepTimer_BC_s          : ARRAY[1..7] OF REAL; (* Channel B vs C discrepancy timer [s] *)
    arTMR_DiscrepTimer_CA_s          : ARRAY[1..7] OF REAL; (* Channel C vs A discrepancy timer [s] *)
    arTMR_MinScale                   : ARRAY[1..7] OF REAL := [-500.0, -1000.0, -2.0, 0.0, 0.0, -10.0, 0.0];
    arTMR_MaxScale                   : ARRAY[1..7] OF REAL := [6000.0, 2000.0, 15.0, 35.0, 300.0, 150.0, 350.0];
    arTMR_DiscrepLimit               : ARRAY[1..7] OF REAL := [250.0, 120.0, 0.40, 0.80, 25.0, 12.0, 30.0];
    arTMR_TripTimeout_s              : ARRAY[1..7] OF REAL := [0.15, 0.20, 0.10, 0.10, 0.25, 1.00, 0.30];
    abTMR_ChA_Valid                  : ARRAY[1..7] OF BOOL := [7(TRUE)];
    abTMR_ChB_Valid                  : ARRAY[1..7] OF BOOL := [7(TRUE)];
    abTMR_ChC_Valid                  : ARRAY[1..7] OF BOOL := [7(TRUE)];
    abTMR_Discrep_AB                 : ARRAY[1..7] OF BOOL := [7(FALSE)];
    abTMR_Discrep_BC                 : ARRAY[1..7] OF BOOL := [7(FALSE)];
    abTMR_Discrep_CA                 : ARRAY[1..7] OF BOOL := [7(FALSE)];
    aiTMR_HealthyCount               : ARRAY[1..7] OF INT := [7(3)];
    aiTMR_DegradedMode               : ARRAY[1..7] OF INT := [7(0)]; (* 0:3-Channel, 1:2-Channel, 2:1-Channel, 3:Fault *)
    arTMR_PreviousVoted              : ARRAY[1..7] OF REAL; (* Previous cycle voted value for bumpless transfer *)
    arTMR_SlewMaxPerSec              : ARRAY[1..7] OF REAL := [10000.0, 4000.0, 20.0, 50.0, 800.0, 50.0, 1000.0];

    (* ======================================================================== *)
    (* DISCRETE STATE-SPACE CYBER-PHYSICAL MODEL (8x8 SYSTEM)                   *)
    (* States:                                                                  *)
    (*   x[1]: Normal Hemming Contact Force Fz [N]                              *)
    (*   x[2]: Lateral Tracking Seam Offset e_y [mm]                            *)
    (*   x[3]: Flange Residual Hem Angle theta_hem [deg]                        *)
    (*   x[4]: Hemming Crease Radius / Roll-in Creep R_crease [mm]              *)
    (*   x[5]: Roller Tool Tangential Feed Velocity v_tool [mm/s]               *)
    (*   x[6]: Polyurethane Mastic Mass Dispense Rate Q_mastic [mg/s]           *)
    (*   x[7]: Roller Wheel Bearing Contact Temperature T_roller [deg C]        *)
    (*   x[8]: Anvil Bed Fixture Deflection / Clamping Reaction F_anvil [kN]    *)
    (* Inputs:                                                                  *)
    (*   u[1]: Robot Normal Compliance Feedrate Correction delta_vz [mm/s]       *)
    (*   u[2]: Robot Lateral Seam Tracking Offset delta_y [mm]                  *)
    (*   u[3]: Robot Roller Tool Pitch / Tilt Correction delta_theta [deg]       *)
    (*   u[4]: Robot Tangential Velocity Scale Override command [%]             *)
    (*   u[5]: Mastic Extruder Gear Pump Speed Command [rpm]                    *)
    (*   u[6]: Anvil Hydraulic Clamping Valve Pressure Setpoint [bar]           *)
    (* ======================================================================== *)
    aA_mat                           : ARRAY[1..8, 1..8] OF REAL; (* Discrete state transition matrix A (8x8) *)
    aB_mat                           : ARRAY[1..8, 1..6] OF REAL; (* Discrete input coupling matrix B (8x6) *)
    aC_mat                           : ARRAY[1..8, 1..8] OF REAL; (* Discrete output measurement matrix C (8x8) *)
    aD_mat                           : ARRAY[1..8, 1..6] OF REAL; (* Discrete feedthrough matrix D (8x6) *)
    aL_obs                           : ARRAY[1..8, 1..8] OF REAL; (* Kalman / Luenberger state observer gain matrix (8x8) *)
    arX_hat                          : ARRAY[1..8] OF REAL; (* Current estimated system state vector x_hat[k] *)
    arX_hat_next                     : ARRAY[1..8] OF REAL; (* Next predicted state vector x_hat[k+1] *)
    arX_meas                         : ARRAY[1..8] OF REAL; (* Synthesized measurement vector y[k] *)
    arX_innov                        : ARRAY[1..8] OF REAL; (* Observer innovation error vector (y[k] - C*x_hat[k]) *)
    arX_ref                          : ARRAY[1..8] OF REAL; (* Active target state trajectory reference x_ref *)
    arU_curr                         : ARRAY[1..6] OF REAL; (* Active actuator command vector u[k] *)
    arU_ref                          : ARRAY[1..6] OF REAL; (* Baseline feedforward input vector u_ref *)
    arU_prev                         : ARRAY[1..6] OF REAL; (* Previous cycle actuator command vector u[k-1] *)
    arY_est                          : ARRAY[1..8] OF REAL; (* Estimated output measurement vector y_est[k] *)

    (* ======================================================================== *)
    (* MODEL PREDICTIVE CONTROL (MPC) HORIZON N=8 STORAGE MATRICES              *)
    (* ======================================================================== *)
    aQ_diag                          : ARRAY[1..8] OF REAL := [0.08, 120.0, 15.0, 85.0, 0.45, 0.05, 0.12, 1.20];
    aR_diag                          : ARRAY[1..6] OF REAL := [0.25, 45.0, 80.0, 0.10, 0.08, 0.04];
    aR_delta_diag                    : ARRAY[1..6] OF REAL := [1.20, 180.0, 250.0, 0.85, 0.35, 0.20];
    aP_term_diag                     : ARRAY[1..8] OF REAL := [0.45, 350.0, 45.0, 220.0, 1.10, 0.18, 0.35, 3.50];
    aU_seq                           : ARRAY[1..8, 1..6] OF REAL; (* Receding control sequence over horizon k=1..8 *)
    aX_pred                          : ARRAY[1..8, 1..8] OF REAL; (* Forward predicted state rollout over horizon k=1..8 *)
    aLambda                          : ARRAY[1..8, 1..8] OF REAL; (* Backward adjoint costate vectors over horizon k=1..8 *)
    aGrad_u                          : ARRAY[1..8, 1..6] OF REAL; (* Analytical gradient of quadratic cost wrt u *)
    arU_BoxMin                       : ARRAY[1..6] OF REAL := [-15.0, -4.0, -5.0,  5.0,   0.0,  20.0];
    arU_BoxMax                       : ARRAY[1..6] OF REAL := [ 15.0,  4.0,  5.0, 120.0, 250.0, 280.0];
    arU_SlewMax                      : ARRAY[1..6] OF REAL := [  2.5,  0.5,  0.8,  15.0,  30.0,  25.0];
    rMPC_StepSize_alpha              : REAL := 0.0025;    (* Projected gradient descent optimization step size *)
    rMPC_ObjectiveCost               : REAL := 0.0;       (* Evaluated total horizon quadratic tracking cost *)
    rMPC_StageCost                   : REAL := 0.0;       (* Incremental quadratic stage cost accumulator *)
    rMPC_TerminalCost                : REAL := 0.0;       (* Terminal state penalty cost at horizon step N=8 *)

    (* ======================================================================== *)
    (* FIRST-PRINCIPLES MATERIAL & MECHANICAL HEATING COEFFICIENTS              *)
    (* ======================================================================== *)
    rMat_OuterSkinThick_mm           : REAL := 0.70;      (* Outer panel sheet thickness [mm] *)
    rMat_InnerPanelThick_mm          : REAL := 0.80;      (* Inner panel reinforcement sheet thickness [mm] *)
    rMat_TotalHemStack_mm            : REAL := 2.20;      (* Theoretical solid 3-layer stack thickness (2*outer + inner) [mm] *)
    rMat_YoungModulus_GPa            : REAL := 210.0;     (* Deep-drawing mild steel / CR4 Young's modulus [GPa] *)
    rMat_YieldStrength_MPa           : REAL := 185.0;     (* Initial sheet metal uniaxial yield strength [MPa] *)
    rMat_HardeningCoeff_K_MPa        : REAL := 540.0;     (* Ludwik-Hollomon strain hardening strength coefficient K [MPa] *)
    rMat_HardeningExponent_n         : REAL := 0.22;      (* Ludwik-Hollomon strain hardening work hardening exponent n [-] *)
    rMat_Anisotropy_R_bar            : REAL := 1.75;      (* Lankford normal plastic anisotropy ratio R-bar [-] *)
    rMat_PoissonRatio                : REAL := 0.30;      (* Sheet metal elastic Poisson ratio [-] *)
    rMat_SpringbackFactor            : REAL := 0.045;     (* Empirical calibrated springback compensation factor [-] *)
    rRoller_ThermalExpansionCoeff    : REAL := 1.15E-5;   (* Bearing steel thermal expansion coefficient [1/K] *)
    rMastic_Density_gcm3             : REAL := 1.35;      (* Cured polyurethane hemming mastic density [g/cm3] *)
    rMastic_TargetBeadArea_mm2       : REAL := 4.80;      (* Target cross-sectional mastic adhesive bead area [mm2] *)

    (* ======================================================================== *)
    (* LOW-PASS DIGITAL FILTER REGISTERS (2ND-ORDER BUTTERWORTH)                *)
    (* ======================================================================== *)
    arFilt_Fz_History                : ARRAY[1..3] OF REAL; (* Normal force recursive filter sample delay line [N] *)
    arFilt_Fy_History                : ARRAY[1..3] OF REAL; (* Lateral force recursive filter sample delay line [N] *)
    arFilt_LaserGap_History          : ARRAY[1..3] OF REAL; (* Laser gap recursive filter sample delay line [mm] *)
    arFilt_LaserHeight_History       : ARRAY[1..3] OF REAL; (* Laser height recursive filter sample delay line [mm] *)
    rFilt_B0                         : REAL := 0.067455;  (* Butterworth 2nd-order numerator b0 (fc=15Hz, fs=100Hz) *)
    rFilt_B1                         : REAL := 0.134911;  (* Butterworth 2nd-order numerator b1 *)
    rFilt_B2                         : REAL := 0.067455;  (* Butterworth 2nd-order numerator b2 *)
    rFilt_A1                         : REAL := -1.142981; (* Butterworth 2nd-order denominator a1 *)
    rFilt_A2                         : REAL := 0.412802;  (* Butterworth 2nd-order denominator a2 *)

    (* ======================================================================== *)
    (* ANSI/ISA-18.2 MULTI-TIER PROCESS ALARM MATRIX (24 MONITORED POINTS)      *)
    (* Points 1..24: Setpoints, Deadbands, Debounce Timers, and State Flags    *)
    (* ======================================================================== *)
    arAlm_PV                         : ARRAY[1..24] OF REAL; (* Live process variables mapped to alarm engine *)
    arAlm_HH_SP                      : ARRAY[1..24] OF REAL; (* High-High critical trip trip-point setpoints *)
    arAlm_H_SP                       : ARRAY[1..24] OF REAL; (* High warning trip-point setpoints *)
    arAlm_L_SP                       : ARRAY[1..24] OF REAL; (* Low warning trip-point setpoints *)
    arAlm_LL_SP                      : ARRAY[1..24] OF REAL; (* Low-Low critical trip trip-point setpoints *)
    arAlm_Deadband                   : ARRAY[1..24] OF REAL; (* Hysteresis deadband for chatter prevention *)
    arAlm_OnDelay_s                  : ARRAY[1..24] OF REAL; (* Alarm qualification on-delay debounce timer [s] *)
    arAlm_OffDelay_s                 : ARRAY[1..24] OF REAL; (* Alarm disqualification off-delay reset timer [s] *)
    arAlm_Timer_HH_s                 : ARRAY[1..24] OF REAL; (* High-High active duration accumulator [s] *)
    arAlm_Timer_H_s                  : ARRAY[1..24] OF REAL; (* High warning active duration accumulator [s] *)
    arAlm_Timer_L_s                  : ARRAY[1..24] OF REAL; (* Low warning active duration accumulator [s] *)
    arAlm_Timer_LL_s                 : ARRAY[1..24] OF REAL; (* Low-Low active duration accumulator [s] *)
    abAlm_Raw_HH                     : ARRAY[1..24] OF BOOL; (* Raw unlatched High-High comparator flag *)
    abAlm_Raw_H                      : ARRAY[1..24] OF BOOL; (* Raw unlatched High warning comparator flag *)
    abAlm_Raw_L                      : ARRAY[1..24] OF BOOL; (* Raw unlatched Low warning comparator flag *)
    abAlm_Raw_LL                     : ARRAY[1..24] OF BOOL; (* Raw unlatched Low-Low comparator flag *)
    abAlm_Latched_HH                 : ARRAY[1..24] OF BOOL; (* Latched High-High critical trip state flag *)
    abAlm_Latched_H                  : ARRAY[1..24] OF BOOL; (* Latched High warning state flag *)
    abAlm_Latched_L                  : ARRAY[1..24] OF BOOL; (* Latched Low warning state flag *)
    abAlm_Latched_LL                 : ARRAY[1..24] OF BOOL; (* Latched Low-Low critical trip state flag *)
    abAlm_Acked                      : ARRAY[1..24] OF BOOL; (* Operator acknowledged flag per ISA-18.2 *)
    aiAlm_Priority                   : ARRAY[1..24] OF INT;  (* Alarm priority level (1:Diag, 2:Low, 3:Med, 4:High, 5:Crit) *)
    aiAlm_ChatterCount               : ARRAY[1..24] OF INT;  (* Counter for nuisance chattering detection *)

    (* ======================================================================== *)
    (* ISO 13849-1 CAT 4 / PL e SAFETY FUNCTION VARIABLES                       *)
    (* ======================================================================== *)
    rSIF_DiscrepTimer_EStop_s        : REAL := 0.0;       (* E-Stop dual-channel discrepancy duration [s] *)
    rSIF_DiscrepTimer_Door_s         : REAL := 0.0;       (* Safety door switch discrepancy duration [s] *)
    rSIF_DiscrepTimer_LightCurtain_s : REAL := 0.0;       (* Light curtain OSSD discrepancy duration [s] *)
    rSIF_DiscrepTimer_Scanner_s      : REAL := 0.0;       (* Laser scanner dual-channel discrepancy duration [s] *)
    rSIF_DiscrepTimer_RobotSLS_s     : REAL := 0.0;       (* Robot SLS speed dual feedback discrepancy [s] *)
    bSIF_EStop_Qualified             : BOOL := FALSE;     (* Cross-monitored Emergency Stop channel healthy *)
    bSIF_Door_Qualified              : BOOL := FALSE;     (* Cross-monitored Safety Gate channel healthy *)
    bSIF_LightCurtain_Qualified      : BOOL := FALSE;     (* Cross-monitored Light Curtain channel healthy *)
    bSIF_LaserScanner_Qualified      : BOOL := FALSE;     (* Cross-monitored Area Scanner channel healthy *)
    bSIF_RobotSLS_Qualified          : BOOL := FALSE;     (* Cross-monitored Robot SLS speed signal healthy *)
    bSIF_MasterSafetyTripLatch       : BOOL := TRUE;      (* Latched master safety trip state requiring reset *)
    bSIF_TestPulsePhase              : BOOL := FALSE;     (* Dynamic test pulse alternating modulation flag *)
    rSIF_TestPulseTimer_s            : REAL := 0.0;       (* Periodic test pulse verification timer [s] *)

    (* ======================================================================== *)
    (* STATISTICAL PROCESS CONTROL (SPC) 50-DOOR ROLLING BUFFER STORAGE         *)
    (* ======================================================================== *)
    arSPC_ThicknessHistory_mm        : ARRAY[1..50] OF REAL; (* Circular FIFO buffer of final hem thickness [mm] *)
    arSPC_FlushnessHistory_mm        : ARRAY[1..50] OF REAL; (* Circular FIFO buffer of door flushness [mm] *)
    iSPC_BufferIndex                 : INT := 1;          (* Circular buffer next insertion pointer [1..50] *)
    iSPC_PopulatedSamples            : INT := 0;          (* Number of valid samples in rolling buffer [0..50] *)
    rSPC_ThicknessSum                : REAL := 0.0;       (* Arithmetic accumulator for sample mean calculation *)
    rSPC_ThicknessSumSq              : REAL := 0.0;       (* Sum of squares accumulator for variance calculation *)
    rSPC_FlushnessSum                : REAL := 0.0;       (* Arithmetic accumulator for flushness mean *)
    rSPC_FlushnessSumSq              : REAL := 0.0;       (* Sum of squares accumulator for flushness variance *)
    rSPC_ThicknessUSL_mm             : REAL := 3.60;      (* Upper Specification Limit for hem thickness [mm] *)
    rSPC_ThicknessLSL_mm             : REAL := 3.20;      (* Lower Specification Limit for hem thickness [mm] *)
    rSPC_ThicknessNominal_mm         : REAL := 3.40;      (* Nominal target design hem thickness [mm] *)
    rSPC_FlushnessUSL_mm             : REAL := 0.50;      (* Upper Specification Limit for flushness [mm] *)
    rSPC_FlushnessLSL_mm             : REAL := -0.50;     (* Lower Specification Limit for flushness [mm] *)
    rSPC_FlushnessNominal_mm         : REAL := 0.00;      (* Nominal target flushness relative to body [mm] *)
    bSPC_NelsonRule1_Thickness       : BOOL := FALSE;     (* One sample beyond 3-sigma control limits *)
    bSPC_NelsonRule2_Thickness       : BOOL := FALSE;     (* Nine consecutive points on same side of center line *)
    bSPC_NelsonRule3_Thickness       : BOOL := FALSE;     (* Six consecutive points continually increasing/decreasing *)
    bSPC_NelsonRule1_Flushness       : BOOL := FALSE;     (* Flushness 3-sigma violation *)
    bSPC_NelsonRule2_Flushness       : BOOL := FALSE;     (* Flushness 9-point run violation *)
    bSPC_NelsonRule3_Flushness       : BOOL := FALSE;     (* Flushness 6-point trend violation *)

    (* ======================================================================== *)
    (* GENERAL CALCULATION TEMPORARIES & MATRIX INDICES                         *)
    (* ======================================================================== *)
    iIdx_i                           : INT := 0;          (* Loop index variable i *)
    iIdx_j                           : INT := 0;          (* Loop index variable j *)
    iIdx_k                           : INT := 0;          (* Loop index variable k *)
    iIdx_m                           : INT := 0;          (* Loop index variable m *)
    rTmp_A                           : REAL := 0.0;       (* General temporary floating-point accumulator A *)
    rTmp_B                           : REAL := 0.0;       (* General temporary floating-point accumulator B *)
    rTmp_C                           : REAL := 0.0;       (* General temporary floating-point accumulator C *)
    rTmp_Diff                        : REAL := 0.0;       (* General temporary difference magnitude *)
    rTmp_Term                        : REAL := 0.0;       (* General temporary algebraic term *)
    rTmp_Grad                        : REAL := 0.0;       (* Gradient evaluation temporary register *)
    rTmp_DeltaU                      : REAL := 0.0;       (* Actuator rate limit temporary register *)
    rTmp_Strain                      : REAL := 0.0;       (* Equivalent plastic bending strain [-] *)
    rTmp_FlowStress                  : REAL := 0.0;       (* Dynamic material flow stress [MPa] *)
    rTmp_SpringbackAngle             : REAL := 0.0;       (* Evaluated elastic recovery springback angle [deg] *)
    rTmp_ContactArea                 : REAL := 0.0;       (* Hertzian roller contact area [mm2] *)
    rTmp_MasticBeadSpeed             : REAL := 0.0;       (* Linear volumetric mastic application velocity [mm/s] *)
    rTmp_MasticViscosity             : REAL := 0.0;       (* Temperature-dependent mastic apparent viscosity [Pa*s] *)
    rTmp_RollerThermalDrift_mm       : REAL := 0.0;       (* Roller radial thermal expansion growth [mm] *)
    rTmp_AnvilThermalDrift_mm        : REAL := 0.0;       (* Fixture bed thermal expansion displacement [mm] *)
    bInitMatrixDone                  : BOOL := FALSE;     (* One-shot initialization flag for state-space matrices *)
END_VAR

(* ============================================================================ *)
(* PHASE 1: MULTI-CHANNEL 2oo3 TMR SENSOR VOTING & BUMPLESS DEGRADATION         *)
(* ============================================================================ *)
(* Step 1.0: Cycle Timing Conversion from Scan Time Input *)
rDt_s := MAX(0.001, MIN(0.100, rIn_ScanTime_ms * 0.001));
rCycleTimer_s := rCycleTimer_s + rDt_s;

(* ---------------------------------------------------------------------------- *)
(* TMR SENSOR TRIAD 1: Normal Hemming Force Fz [N] *)
(* ---------------------------------------------------------------------------- *)
(* 1.1.1: Channel Physical Plausibility Qualification *)
IF (rIn_TMR_Fz_ChA_N >= arTMR_MinScale[1]) AND (rIn_TMR_Fz_ChA_N <= arTMR_MaxScale[1]) THEN
    abTMR_ChA_Valid[1] := TRUE;
ELSE
    abTMR_ChA_Valid[1] := FALSE;
END_IF;
IF (rIn_TMR_Fz_ChB_N >= arTMR_MinScale[1]) AND (rIn_TMR_Fz_ChB_N <= arTMR_MaxScale[1]) THEN
    abTMR_ChB_Valid[1] := TRUE;
ELSE
    abTMR_ChB_Valid[1] := FALSE;
END_IF;
IF (rIn_TMR_Fz_ChC_N >= arTMR_MinScale[1]) AND (rIn_TMR_Fz_ChC_N <= arTMR_MaxScale[1]) THEN
    abTMR_ChC_Valid[1] := TRUE;
ELSE
    abTMR_ChC_Valid[1] := FALSE;
END_IF;

(* 1.1.2: Pairwise Absolute Discrepancy Timers (Limit=0.15 [s]) *)
(* Channel A vs B Discrepancy *)
IF abTMR_ChA_Valid[1] AND abTMR_ChB_Valid[1] THEN
    rTmp_Diff := ABS(rIn_TMR_Fz_ChA_N - rIn_TMR_Fz_ChB_N);
    IF rTmp_Diff > arTMR_DiscrepLimit[1] THEN
        arTMR_DiscrepTimer_AB_s[1] := arTMR_DiscrepTimer_AB_s[1] + rDt_s;
    ELSE
        arTMR_DiscrepTimer_AB_s[1] := MAX(0.0, arTMR_DiscrepTimer_AB_s[1] - (2.0 * rDt_s));
    END_IF;
ELSE
    arTMR_DiscrepTimer_AB_s[1] := arTMR_DiscrepTimer_AB_s[1] + rDt_s;
END_IF;
abTMR_Discrep_AB[1] := (arTMR_DiscrepTimer_AB_s[1] >= arTMR_TripTimeout_s[1]);

(* Channel B vs C Discrepancy *)
IF abTMR_ChB_Valid[1] AND abTMR_ChC_Valid[1] THEN
    rTmp_Diff := ABS(rIn_TMR_Fz_ChB_N - rIn_TMR_Fz_ChC_N);
    IF rTmp_Diff > arTMR_DiscrepLimit[1] THEN
        arTMR_DiscrepTimer_BC_s[1] := arTMR_DiscrepTimer_BC_s[1] + rDt_s;
    ELSE
        arTMR_DiscrepTimer_BC_s[1] := MAX(0.0, arTMR_DiscrepTimer_BC_s[1] - (2.0 * rDt_s));
    END_IF;
ELSE
    arTMR_DiscrepTimer_BC_s[1] := arTMR_DiscrepTimer_BC_s[1] + rDt_s;
END_IF;
abTMR_Discrep_BC[1] := (arTMR_DiscrepTimer_BC_s[1] >= arTMR_TripTimeout_s[1]);

(* Channel C vs A Discrepancy *)
IF abTMR_ChC_Valid[1] AND abTMR_ChA_Valid[1] THEN
    rTmp_Diff := ABS(rIn_TMR_Fz_ChC_N - rIn_TMR_Fz_ChA_N);
    IF rTmp_Diff > arTMR_DiscrepLimit[1] THEN
        arTMR_DiscrepTimer_CA_s[1] := arTMR_DiscrepTimer_CA_s[1] + rDt_s;
    ELSE
        arTMR_DiscrepTimer_CA_s[1] := MAX(0.0, arTMR_DiscrepTimer_CA_s[1] - (2.0 * rDt_s));
    END_IF;
ELSE
    arTMR_DiscrepTimer_CA_s[1] := arTMR_DiscrepTimer_CA_s[1] + rDt_s;
END_IF;
abTMR_Discrep_CA[1] := (arTMR_DiscrepTimer_CA_s[1] >= arTMR_TripTimeout_s[1]);

(* 1.1.3: Fault Isolation & Healthy Channel Evaluation *)
aiTMR_HealthyCount[1] := 0;
IF abTMR_ChA_Valid[1] AND NOT (abTMR_Discrep_AB[1] AND abTMR_Discrep_CA[1]) THEN
    aiTMR_HealthyCount[1] := aiTMR_HealthyCount[1] + 1;
END_IF;
IF abTMR_ChB_Valid[1] AND NOT (abTMR_Discrep_AB[1] AND abTMR_Discrep_BC[1]) THEN
    aiTMR_HealthyCount[1] := aiTMR_HealthyCount[1] + 1;
END_IF;
IF abTMR_ChC_Valid[1] AND NOT (abTMR_Discrep_BC[1] AND abTMR_Discrep_CA[1]) THEN
    aiTMR_HealthyCount[1] := aiTMR_HealthyCount[1] + 1;
END_IF;

(* 1.1.4: Degraded Voting Logic & Bumpless Median Synthesis *)
IF aiTMR_HealthyCount[1] >= 3 THEN
    (* Nominal 2oo3 Triple Modular Redundancy: 3-Way Median Selection *)
    aiTMR_DegradedMode[1] := 0;
    IF ((rIn_TMR_Fz_ChA_N >= rIn_TMR_Fz_ChB_N) AND (rIn_TMR_Fz_ChA_N <= rIn_TMR_Fz_ChC_N)) OR ((rIn_TMR_Fz_ChA_N >= rIn_TMR_Fz_ChC_N) AND (rIn_TMR_Fz_ChA_N <= rIn_TMR_Fz_ChB_N)) THEN
        rTmp_Term := rIn_TMR_Fz_ChA_N;
    ELSIF ((rIn_TMR_Fz_ChB_N >= rIn_TMR_Fz_ChA_N) AND (rIn_TMR_Fz_ChB_N <= rIn_TMR_Fz_ChC_N)) OR ((rIn_TMR_Fz_ChB_N >= rIn_TMR_Fz_ChC_N) AND (rIn_TMR_Fz_ChB_N <= rIn_TMR_Fz_ChA_N)) THEN
        rTmp_Term := rIn_TMR_Fz_ChB_N;
    ELSE
        rTmp_Term := rIn_TMR_Fz_ChC_N;
    END_IF;
ELSIF aiTMR_HealthyCount[1] = 2 THEN
    (* Degraded 1oo2 Dual Redundancy: Mean of Surviving Pair *)
    aiTMR_DegradedMode[1] := 1;
    IF abTMR_ChA_Valid[1] AND abTMR_ChB_Valid[1] AND NOT abTMR_Discrep_AB[1] THEN
        rTmp_Term := (rIn_TMR_Fz_ChA_N + rIn_TMR_Fz_ChB_N) * 0.5;
    ELSIF abTMR_ChB_Valid[1] AND abTMR_ChC_Valid[1] AND NOT abTMR_Discrep_BC[1] THEN
        rTmp_Term := (rIn_TMR_Fz_ChB_N + rIn_TMR_Fz_ChC_N) * 0.5;
    ELSE
        rTmp_Term := (rIn_TMR_Fz_ChC_N + rIn_TMR_Fz_ChA_N) * 0.5;
    END_IF;
ELSIF aiTMR_HealthyCount[1] = 1 THEN
    (* Severely Degraded 1oo1 Simplex Mode: Single Channel Fallback *)
    aiTMR_DegradedMode[1] := 2;
    IF abTMR_ChA_Valid[1] AND NOT abTMR_Discrep_AB[1] AND NOT abTMR_Discrep_CA[1] THEN
        rTmp_Term := rIn_TMR_Fz_ChA_N;
    ELSIF abTMR_ChB_Valid[1] AND NOT abTMR_Discrep_AB[1] AND NOT abTMR_Discrep_BC[1] THEN
        rTmp_Term := rIn_TMR_Fz_ChB_N;
    ELSE
        rTmp_Term := rIn_TMR_Fz_ChC_N;
    END_IF;
ELSE
    (* All Channels Disqualified: Hold Previous Safe Value & Flag Fault *)
    aiTMR_DegradedMode[1] := 3;
    rTmp_Term := arTMR_PreviousVoted[1];
END_IF;

(* 1.1.5: Bumpless Slew Rate Limiter *)
rTmp_DeltaU := rTmp_Term - arTMR_PreviousVoted[1];
IF rTmp_DeltaU > (arTMR_SlewMaxPerSec[1] * rDt_s) THEN
    arTMR_Voted[1] := arTMR_PreviousVoted[1] + (arTMR_SlewMaxPerSec[1] * rDt_s);
ELSIF rTmp_DeltaU < (-arTMR_SlewMaxPerSec[1] * rDt_s) THEN
    arTMR_Voted[1] := arTMR_PreviousVoted[1] - (arTMR_SlewMaxPerSec[1] * rDt_s);
ELSE
    arTMR_Voted[1] := rTmp_Term;
END_IF;
arTMR_PreviousVoted[1] := arTMR_Voted[1];

(* ---------------------------------------------------------------------------- *)
(* TMR SENSOR TRIAD 2: Lateral Flange Force Fy [N] *)
(* ---------------------------------------------------------------------------- *)
(* 1.2.1: Channel Physical Plausibility Qualification *)
IF (rIn_TMR_Fy_ChA_N >= arTMR_MinScale[2]) AND (rIn_TMR_Fy_ChA_N <= arTMR_MaxScale[2]) THEN
    abTMR_ChA_Valid[2] := TRUE;
ELSE
    abTMR_ChA_Valid[2] := FALSE;
END_IF;
IF (rIn_TMR_Fy_ChB_N >= arTMR_MinScale[2]) AND (rIn_TMR_Fy_ChB_N <= arTMR_MaxScale[2]) THEN
    abTMR_ChB_Valid[2] := TRUE;
ELSE
    abTMR_ChB_Valid[2] := FALSE;
END_IF;
IF (rIn_TMR_Fy_ChC_N >= arTMR_MinScale[2]) AND (rIn_TMR_Fy_ChC_N <= arTMR_MaxScale[2]) THEN
    abTMR_ChC_Valid[2] := TRUE;
ELSE
    abTMR_ChC_Valid[2] := FALSE;
END_IF;

(* 1.2.2: Pairwise Absolute Discrepancy Timers (Limit=0.20 [s]) *)
(* Channel A vs B Discrepancy *)
IF abTMR_ChA_Valid[2] AND abTMR_ChB_Valid[2] THEN
    rTmp_Diff := ABS(rIn_TMR_Fy_ChA_N - rIn_TMR_Fy_ChB_N);
    IF rTmp_Diff > arTMR_DiscrepLimit[2] THEN
        arTMR_DiscrepTimer_AB_s[2] := arTMR_DiscrepTimer_AB_s[2] + rDt_s;
    ELSE
        arTMR_DiscrepTimer_AB_s[2] := MAX(0.0, arTMR_DiscrepTimer_AB_s[2] - (2.0 * rDt_s));
    END_IF;
ELSE
    arTMR_DiscrepTimer_AB_s[2] := arTMR_DiscrepTimer_AB_s[2] + rDt_s;
END_IF;
abTMR_Discrep_AB[2] := (arTMR_DiscrepTimer_AB_s[2] >= arTMR_TripTimeout_s[2]);

(* Channel B vs C Discrepancy *)
IF abTMR_ChB_Valid[2] AND abTMR_ChC_Valid[2] THEN
    rTmp_Diff := ABS(rIn_TMR_Fy_ChB_N - rIn_TMR_Fy_ChC_N);
    IF rTmp_Diff > arTMR_DiscrepLimit[2] THEN
        arTMR_DiscrepTimer_BC_s[2] := arTMR_DiscrepTimer_BC_s[2] + rDt_s;
    ELSE
        arTMR_DiscrepTimer_BC_s[2] := MAX(0.0, arTMR_DiscrepTimer_BC_s[2] - (2.0 * rDt_s));
    END_IF;
ELSE
    arTMR_DiscrepTimer_BC_s[2] := arTMR_DiscrepTimer_BC_s[2] + rDt_s;
END_IF;
abTMR_Discrep_BC[2] := (arTMR_DiscrepTimer_BC_s[2] >= arTMR_TripTimeout_s[2]);

(* Channel C vs A Discrepancy *)
IF abTMR_ChC_Valid[2] AND abTMR_ChA_Valid[2] THEN
    rTmp_Diff := ABS(rIn_TMR_Fy_ChC_N - rIn_TMR_Fy_ChA_N);
    IF rTmp_Diff > arTMR_DiscrepLimit[2] THEN
        arTMR_DiscrepTimer_CA_s[2] := arTMR_DiscrepTimer_CA_s[2] + rDt_s;
    ELSE
        arTMR_DiscrepTimer_CA_s[2] := MAX(0.0, arTMR_DiscrepTimer_CA_s[2] - (2.0 * rDt_s));
    END_IF;
ELSE
    arTMR_DiscrepTimer_CA_s[2] := arTMR_DiscrepTimer_CA_s[2] + rDt_s;
END_IF;
abTMR_Discrep_CA[2] := (arTMR_DiscrepTimer_CA_s[2] >= arTMR_TripTimeout_s[2]);

(* 1.2.3: Fault Isolation & Healthy Channel Evaluation *)
aiTMR_HealthyCount[2] := 0;
IF abTMR_ChA_Valid[2] AND NOT (abTMR_Discrep_AB[2] AND abTMR_Discrep_CA[2]) THEN
    aiTMR_HealthyCount[2] := aiTMR_HealthyCount[2] + 1;
END_IF;
IF abTMR_ChB_Valid[2] AND NOT (abTMR_Discrep_AB[2] AND abTMR_Discrep_BC[2]) THEN
    aiTMR_HealthyCount[2] := aiTMR_HealthyCount[2] + 1;
END_IF;
IF abTMR_ChC_Valid[2] AND NOT (abTMR_Discrep_BC[2] AND abTMR_Discrep_CA[2]) THEN
    aiTMR_HealthyCount[2] := aiTMR_HealthyCount[2] + 1;
END_IF;

(* 1.2.4: Degraded Voting Logic & Bumpless Median Synthesis *)
IF aiTMR_HealthyCount[2] >= 3 THEN
    (* Nominal 2oo3 Triple Modular Redundancy: 3-Way Median Selection *)
    aiTMR_DegradedMode[2] := 0;
    IF ((rIn_TMR_Fy_ChA_N >= rIn_TMR_Fy_ChB_N) AND (rIn_TMR_Fy_ChA_N <= rIn_TMR_Fy_ChC_N)) OR ((rIn_TMR_Fy_ChA_N >= rIn_TMR_Fy_ChC_N) AND (rIn_TMR_Fy_ChA_N <= rIn_TMR_Fy_ChB_N)) THEN
        rTmp_Term := rIn_TMR_Fy_ChA_N;
    ELSIF ((rIn_TMR_Fy_ChB_N >= rIn_TMR_Fy_ChA_N) AND (rIn_TMR_Fy_ChB_N <= rIn_TMR_Fy_ChC_N)) OR ((rIn_TMR_Fy_ChB_N >= rIn_TMR_Fy_ChC_N) AND (rIn_TMR_Fy_ChB_N <= rIn_TMR_Fy_ChA_N)) THEN
        rTmp_Term := rIn_TMR_Fy_ChB_N;
    ELSE
        rTmp_Term := rIn_TMR_Fy_ChC_N;
    END_IF;
ELSIF aiTMR_HealthyCount[2] = 2 THEN
    (* Degraded 1oo2 Dual Redundancy: Mean of Surviving Pair *)
    aiTMR_DegradedMode[2] := 1;
    IF abTMR_ChA_Valid[2] AND abTMR_ChB_Valid[2] AND NOT abTMR_Discrep_AB[2] THEN
        rTmp_Term := (rIn_TMR_Fy_ChA_N + rIn_TMR_Fy_ChB_N) * 0.5;
    ELSIF abTMR_ChB_Valid[2] AND abTMR_ChC_Valid[2] AND NOT abTMR_Discrep_BC[2] THEN
        rTmp_Term := (rIn_TMR_Fy_ChB_N + rIn_TMR_Fy_ChC_N) * 0.5;
    ELSE
        rTmp_Term := (rIn_TMR_Fy_ChC_N + rIn_TMR_Fy_ChA_N) * 0.5;
    END_IF;
ELSIF aiTMR_HealthyCount[2] = 1 THEN
    (* Severely Degraded 1oo1 Simplex Mode: Single Channel Fallback *)
    aiTMR_DegradedMode[2] := 2;
    IF abTMR_ChA_Valid[2] AND NOT abTMR_Discrep_AB[2] AND NOT abTMR_Discrep_CA[2] THEN
        rTmp_Term := rIn_TMR_Fy_ChA_N;
    ELSIF abTMR_ChB_Valid[2] AND NOT abTMR_Discrep_AB[2] AND NOT abTMR_Discrep_BC[2] THEN
        rTmp_Term := rIn_TMR_Fy_ChB_N;
    ELSE
        rTmp_Term := rIn_TMR_Fy_ChC_N;
    END_IF;
ELSE
    (* All Channels Disqualified: Hold Previous Safe Value & Flag Fault *)
    aiTMR_DegradedMode[2] := 3;
    rTmp_Term := arTMR_PreviousVoted[2];
END_IF;

(* 1.2.5: Bumpless Slew Rate Limiter *)
rTmp_DeltaU := rTmp_Term - arTMR_PreviousVoted[2];
IF rTmp_DeltaU > (arTMR_SlewMaxPerSec[2] * rDt_s) THEN
    arTMR_Voted[2] := arTMR_PreviousVoted[2] + (arTMR_SlewMaxPerSec[2] * rDt_s);
ELSIF rTmp_DeltaU < (-arTMR_SlewMaxPerSec[2] * rDt_s) THEN
    arTMR_Voted[2] := arTMR_PreviousVoted[2] - (arTMR_SlewMaxPerSec[2] * rDt_s);
ELSE
    arTMR_Voted[2] := rTmp_Term;
END_IF;
arTMR_PreviousVoted[2] := arTMR_Voted[2];

(* ---------------------------------------------------------------------------- *)
(* TMR SENSOR TRIAD 3: Laser Triangulation Flange Gap [mm] *)
(* ---------------------------------------------------------------------------- *)
(* 1.3.1: Channel Physical Plausibility Qualification *)
IF (rIn_TMR_LaserGap_ChA_mm >= arTMR_MinScale[3]) AND (rIn_TMR_LaserGap_ChA_mm <= arTMR_MaxScale[3]) THEN
    abTMR_ChA_Valid[3] := TRUE;
ELSE
    abTMR_ChA_Valid[3] := FALSE;
END_IF;
IF (rIn_TMR_LaserGap_ChB_mm >= arTMR_MinScale[3]) AND (rIn_TMR_LaserGap_ChB_mm <= arTMR_MaxScale[3]) THEN
    abTMR_ChB_Valid[3] := TRUE;
ELSE
    abTMR_ChB_Valid[3] := FALSE;
END_IF;
IF (rIn_TMR_LaserGap_ChC_mm >= arTMR_MinScale[3]) AND (rIn_TMR_LaserGap_ChC_mm <= arTMR_MaxScale[3]) THEN
    abTMR_ChC_Valid[3] := TRUE;
ELSE
    abTMR_ChC_Valid[3] := FALSE;
END_IF;

(* 1.3.2: Pairwise Absolute Discrepancy Timers (Limit=0.10 [s]) *)
(* Channel A vs B Discrepancy *)
IF abTMR_ChA_Valid[3] AND abTMR_ChB_Valid[3] THEN
    rTmp_Diff := ABS(rIn_TMR_LaserGap_ChA_mm - rIn_TMR_LaserGap_ChB_mm);
    IF rTmp_Diff > arTMR_DiscrepLimit[3] THEN
        arTMR_DiscrepTimer_AB_s[3] := arTMR_DiscrepTimer_AB_s[3] + rDt_s;
    ELSE
        arTMR_DiscrepTimer_AB_s[3] := MAX(0.0, arTMR_DiscrepTimer_AB_s[3] - (2.0 * rDt_s));
    END_IF;
ELSE
    arTMR_DiscrepTimer_AB_s[3] := arTMR_DiscrepTimer_AB_s[3] + rDt_s;
END_IF;
abTMR_Discrep_AB[3] := (arTMR_DiscrepTimer_AB_s[3] >= arTMR_TripTimeout_s[3]);

(* Channel B vs C Discrepancy *)
IF abTMR_ChB_Valid[3] AND abTMR_ChC_Valid[3] THEN
    rTmp_Diff := ABS(rIn_TMR_LaserGap_ChB_mm - rIn_TMR_LaserGap_ChC_mm);
    IF rTmp_Diff > arTMR_DiscrepLimit[3] THEN
        arTMR_DiscrepTimer_BC_s[3] := arTMR_DiscrepTimer_BC_s[3] + rDt_s;
    ELSE
        arTMR_DiscrepTimer_BC_s[3] := MAX(0.0, arTMR_DiscrepTimer_BC_s[3] - (2.0 * rDt_s));
    END_IF;
ELSE
    arTMR_DiscrepTimer_BC_s[3] := arTMR_DiscrepTimer_BC_s[3] + rDt_s;
END_IF;
abTMR_Discrep_BC[3] := (arTMR_DiscrepTimer_BC_s[3] >= arTMR_TripTimeout_s[3]);

(* Channel C vs A Discrepancy *)
IF abTMR_ChC_Valid[3] AND abTMR_ChA_Valid[3] THEN
    rTmp_Diff := ABS(rIn_TMR_LaserGap_ChC_mm - rIn_TMR_LaserGap_ChA_mm);
    IF rTmp_Diff > arTMR_DiscrepLimit[3] THEN
        arTMR_DiscrepTimer_CA_s[3] := arTMR_DiscrepTimer_CA_s[3] + rDt_s;
    ELSE
        arTMR_DiscrepTimer_CA_s[3] := MAX(0.0, arTMR_DiscrepTimer_CA_s[3] - (2.0 * rDt_s));
    END_IF;
ELSE
    arTMR_DiscrepTimer_CA_s[3] := arTMR_DiscrepTimer_CA_s[3] + rDt_s;
END_IF;
abTMR_Discrep_CA[3] := (arTMR_DiscrepTimer_CA_s[3] >= arTMR_TripTimeout_s[3]);

(* 1.3.3: Fault Isolation & Healthy Channel Evaluation *)
aiTMR_HealthyCount[3] := 0;
IF abTMR_ChA_Valid[3] AND NOT (abTMR_Discrep_AB[3] AND abTMR_Discrep_CA[3]) THEN
    aiTMR_HealthyCount[3] := aiTMR_HealthyCount[3] + 1;
END_IF;
IF abTMR_ChB_Valid[3] AND NOT (abTMR_Discrep_AB[3] AND abTMR_Discrep_BC[3]) THEN
    aiTMR_HealthyCount[3] := aiTMR_HealthyCount[3] + 1;
END_IF;
IF abTMR_ChC_Valid[3] AND NOT (abTMR_Discrep_BC[3] AND abTMR_Discrep_CA[3]) THEN
    aiTMR_HealthyCount[3] := aiTMR_HealthyCount[3] + 1;
END_IF;

(* 1.3.4: Degraded Voting Logic & Bumpless Median Synthesis *)
IF aiTMR_HealthyCount[3] >= 3 THEN
    (* Nominal 2oo3 Triple Modular Redundancy: 3-Way Median Selection *)
    aiTMR_DegradedMode[3] := 0;
    IF ((rIn_TMR_LaserGap_ChA_mm >= rIn_TMR_LaserGap_ChB_mm) AND (rIn_TMR_LaserGap_ChA_mm <= rIn_TMR_LaserGap_ChC_mm)) OR ((rIn_TMR_LaserGap_ChA_mm >= rIn_TMR_LaserGap_ChC_mm) AND (rIn_TMR_LaserGap_ChA_mm <= rIn_TMR_LaserGap_ChB_mm)) THEN
        rTmp_Term := rIn_TMR_LaserGap_ChA_mm;
    ELSIF ((rIn_TMR_LaserGap_ChB_mm >= rIn_TMR_LaserGap_ChA_mm) AND (rIn_TMR_LaserGap_ChB_mm <= rIn_TMR_LaserGap_ChC_mm)) OR ((rIn_TMR_LaserGap_ChB_mm >= rIn_TMR_LaserGap_ChC_mm) AND (rIn_TMR_LaserGap_ChB_mm <= rIn_TMR_LaserGap_ChA_mm)) THEN
        rTmp_Term := rIn_TMR_LaserGap_ChB_mm;
    ELSE
        rTmp_Term := rIn_TMR_LaserGap_ChC_mm;
    END_IF;
ELSIF aiTMR_HealthyCount[3] = 2 THEN
    (* Degraded 1oo2 Dual Redundancy: Mean of Surviving Pair *)
    aiTMR_DegradedMode[3] := 1;
    IF abTMR_ChA_Valid[3] AND abTMR_ChB_Valid[3] AND NOT abTMR_Discrep_AB[3] THEN
        rTmp_Term := (rIn_TMR_LaserGap_ChA_mm + rIn_TMR_LaserGap_ChB_mm) * 0.5;
    ELSIF abTMR_ChB_Valid[3] AND abTMR_ChC_Valid[3] AND NOT abTMR_Discrep_BC[3] THEN
        rTmp_Term := (rIn_TMR_LaserGap_ChB_mm + rIn_TMR_LaserGap_ChC_mm) * 0.5;
    ELSE
        rTmp_Term := (rIn_TMR_LaserGap_ChC_mm + rIn_TMR_LaserGap_ChA_mm) * 0.5;
    END_IF;
ELSIF aiTMR_HealthyCount[3] = 1 THEN
    (* Severely Degraded 1oo1 Simplex Mode: Single Channel Fallback *)
    aiTMR_DegradedMode[3] := 2;
    IF abTMR_ChA_Valid[3] AND NOT abTMR_Discrep_AB[3] AND NOT abTMR_Discrep_CA[3] THEN
        rTmp_Term := rIn_TMR_LaserGap_ChA_mm;
    ELSIF abTMR_ChB_Valid[3] AND NOT abTMR_Discrep_AB[3] AND NOT abTMR_Discrep_BC[3] THEN
        rTmp_Term := rIn_TMR_LaserGap_ChB_mm;
    ELSE
        rTmp_Term := rIn_TMR_LaserGap_ChC_mm;
    END_IF;
ELSE
    (* All Channels Disqualified: Hold Previous Safe Value & Flag Fault *)
    aiTMR_DegradedMode[3] := 3;
    rTmp_Term := arTMR_PreviousVoted[3];
END_IF;

(* 1.3.5: Bumpless Slew Rate Limiter *)
rTmp_DeltaU := rTmp_Term - arTMR_PreviousVoted[3];
IF rTmp_DeltaU > (arTMR_SlewMaxPerSec[3] * rDt_s) THEN
    arTMR_Voted[3] := arTMR_PreviousVoted[3] + (arTMR_SlewMaxPerSec[3] * rDt_s);
ELSIF rTmp_DeltaU < (-arTMR_SlewMaxPerSec[3] * rDt_s) THEN
    arTMR_Voted[3] := arTMR_PreviousVoted[3] - (arTMR_SlewMaxPerSec[3] * rDt_s);
ELSE
    arTMR_Voted[3] := rTmp_Term;
END_IF;
arTMR_PreviousVoted[3] := arTMR_Voted[3];

(* ---------------------------------------------------------------------------- *)
(* TMR SENSOR TRIAD 4: Laser Flange Upright Height [mm] *)
(* ---------------------------------------------------------------------------- *)
(* 1.4.1: Channel Physical Plausibility Qualification *)
IF (rIn_TMR_FlangeHeight_ChA_mm >= arTMR_MinScale[4]) AND (rIn_TMR_FlangeHeight_ChA_mm <= arTMR_MaxScale[4]) THEN
    abTMR_ChA_Valid[4] := TRUE;
ELSE
    abTMR_ChA_Valid[4] := FALSE;
END_IF;
IF (rIn_TMR_FlangeHeight_ChB_mm >= arTMR_MinScale[4]) AND (rIn_TMR_FlangeHeight_ChB_mm <= arTMR_MaxScale[4]) THEN
    abTMR_ChB_Valid[4] := TRUE;
ELSE
    abTMR_ChB_Valid[4] := FALSE;
END_IF;
IF (rIn_TMR_FlangeHeight_ChC_mm >= arTMR_MinScale[4]) AND (rIn_TMR_FlangeHeight_ChC_mm <= arTMR_MaxScale[4]) THEN
    abTMR_ChC_Valid[4] := TRUE;
ELSE
    abTMR_ChC_Valid[4] := FALSE;
END_IF;

(* 1.4.2: Pairwise Absolute Discrepancy Timers (Limit=0.10 [s]) *)
(* Channel A vs B Discrepancy *)
IF abTMR_ChA_Valid[4] AND abTMR_ChB_Valid[4] THEN
    rTmp_Diff := ABS(rIn_TMR_FlangeHeight_ChA_mm - rIn_TMR_FlangeHeight_ChB_mm);
    IF rTmp_Diff > arTMR_DiscrepLimit[4] THEN
        arTMR_DiscrepTimer_AB_s[4] := arTMR_DiscrepTimer_AB_s[4] + rDt_s;
    ELSE
        arTMR_DiscrepTimer_AB_s[4] := MAX(0.0, arTMR_DiscrepTimer_AB_s[4] - (2.0 * rDt_s));
    END_IF;
ELSE
    arTMR_DiscrepTimer_AB_s[4] := arTMR_DiscrepTimer_AB_s[4] + rDt_s;
END_IF;
abTMR_Discrep_AB[4] := (arTMR_DiscrepTimer_AB_s[4] >= arTMR_TripTimeout_s[4]);

(* Channel B vs C Discrepancy *)
IF abTMR_ChB_Valid[4] AND abTMR_ChC_Valid[4] THEN
    rTmp_Diff := ABS(rIn_TMR_FlangeHeight_ChB_mm - rIn_TMR_FlangeHeight_ChC_mm);
    IF rTmp_Diff > arTMR_DiscrepLimit[4] THEN
        arTMR_DiscrepTimer_BC_s[4] := arTMR_DiscrepTimer_BC_s[4] + rDt_s;
    ELSE
        arTMR_DiscrepTimer_BC_s[4] := MAX(0.0, arTMR_DiscrepTimer_BC_s[4] - (2.0 * rDt_s));
    END_IF;
ELSE
    arTMR_DiscrepTimer_BC_s[4] := arTMR_DiscrepTimer_BC_s[4] + rDt_s;
END_IF;
abTMR_Discrep_BC[4] := (arTMR_DiscrepTimer_BC_s[4] >= arTMR_TripTimeout_s[4]);

(* Channel C vs A Discrepancy *)
IF abTMR_ChC_Valid[4] AND abTMR_ChA_Valid[4] THEN
    rTmp_Diff := ABS(rIn_TMR_FlangeHeight_ChC_mm - rIn_TMR_FlangeHeight_ChA_mm);
    IF rTmp_Diff > arTMR_DiscrepLimit[4] THEN
        arTMR_DiscrepTimer_CA_s[4] := arTMR_DiscrepTimer_CA_s[4] + rDt_s;
    ELSE
        arTMR_DiscrepTimer_CA_s[4] := MAX(0.0, arTMR_DiscrepTimer_CA_s[4] - (2.0 * rDt_s));
    END_IF;
ELSE
    arTMR_DiscrepTimer_CA_s[4] := arTMR_DiscrepTimer_CA_s[4] + rDt_s;
END_IF;
abTMR_Discrep_CA[4] := (arTMR_DiscrepTimer_CA_s[4] >= arTMR_TripTimeout_s[4]);

(* 1.4.3: Fault Isolation & Healthy Channel Evaluation *)
aiTMR_HealthyCount[4] := 0;
IF abTMR_ChA_Valid[4] AND NOT (abTMR_Discrep_AB[4] AND abTMR_Discrep_CA[4]) THEN
    aiTMR_HealthyCount[4] := aiTMR_HealthyCount[4] + 1;
END_IF;
IF abTMR_ChB_Valid[4] AND NOT (abTMR_Discrep_AB[4] AND abTMR_Discrep_BC[4]) THEN
    aiTMR_HealthyCount[4] := aiTMR_HealthyCount[4] + 1;
END_IF;
IF abTMR_ChC_Valid[4] AND NOT (abTMR_Discrep_BC[4] AND abTMR_Discrep_CA[4]) THEN
    aiTMR_HealthyCount[4] := aiTMR_HealthyCount[4] + 1;
END_IF;

(* 1.4.4: Degraded Voting Logic & Bumpless Median Synthesis *)
IF aiTMR_HealthyCount[4] >= 3 THEN
    (* Nominal 2oo3 Triple Modular Redundancy: 3-Way Median Selection *)
    aiTMR_DegradedMode[4] := 0;
    IF ((rIn_TMR_FlangeHeight_ChA_mm >= rIn_TMR_FlangeHeight_ChB_mm) AND (rIn_TMR_FlangeHeight_ChA_mm <= rIn_TMR_FlangeHeight_ChC_mm)) OR ((rIn_TMR_FlangeHeight_ChA_mm >= rIn_TMR_FlangeHeight_ChC_mm) AND (rIn_TMR_FlangeHeight_ChA_mm <= rIn_TMR_FlangeHeight_ChB_mm)) THEN
        rTmp_Term := rIn_TMR_FlangeHeight_ChA_mm;
    ELSIF ((rIn_TMR_FlangeHeight_ChB_mm >= rIn_TMR_FlangeHeight_ChA_mm) AND (rIn_TMR_FlangeHeight_ChB_mm <= rIn_TMR_FlangeHeight_ChC_mm)) OR ((rIn_TMR_FlangeHeight_ChB_mm >= rIn_TMR_FlangeHeight_ChC_mm) AND (rIn_TMR_FlangeHeight_ChB_mm <= rIn_TMR_FlangeHeight_ChA_mm)) THEN
        rTmp_Term := rIn_TMR_FlangeHeight_ChB_mm;
    ELSE
        rTmp_Term := rIn_TMR_FlangeHeight_ChC_mm;
    END_IF;
ELSIF aiTMR_HealthyCount[4] = 2 THEN
    (* Degraded 1oo2 Dual Redundancy: Mean of Surviving Pair *)
    aiTMR_DegradedMode[4] := 1;
    IF abTMR_ChA_Valid[4] AND abTMR_ChB_Valid[4] AND NOT abTMR_Discrep_AB[4] THEN
        rTmp_Term := (rIn_TMR_FlangeHeight_ChA_mm + rIn_TMR_FlangeHeight_ChB_mm) * 0.5;
    ELSIF abTMR_ChB_Valid[4] AND abTMR_ChC_Valid[4] AND NOT abTMR_Discrep_BC[4] THEN
        rTmp_Term := (rIn_TMR_FlangeHeight_ChB_mm + rIn_TMR_FlangeHeight_ChC_mm) * 0.5;
    ELSE
        rTmp_Term := (rIn_TMR_FlangeHeight_ChC_mm + rIn_TMR_FlangeHeight_ChA_mm) * 0.5;
    END_IF;
ELSIF aiTMR_HealthyCount[4] = 1 THEN
    (* Severely Degraded 1oo1 Simplex Mode: Single Channel Fallback *)
    aiTMR_DegradedMode[4] := 2;
    IF abTMR_ChA_Valid[4] AND NOT abTMR_Discrep_AB[4] AND NOT abTMR_Discrep_CA[4] THEN
        rTmp_Term := rIn_TMR_FlangeHeight_ChA_mm;
    ELSIF abTMR_ChB_Valid[4] AND NOT abTMR_Discrep_AB[4] AND NOT abTMR_Discrep_BC[4] THEN
        rTmp_Term := rIn_TMR_FlangeHeight_ChB_mm;
    ELSE
        rTmp_Term := rIn_TMR_FlangeHeight_ChC_mm;
    END_IF;
ELSE
    (* All Channels Disqualified: Hold Previous Safe Value & Flag Fault *)
    aiTMR_DegradedMode[4] := 3;
    rTmp_Term := arTMR_PreviousVoted[4];
END_IF;

(* 1.4.5: Bumpless Slew Rate Limiter *)
rTmp_DeltaU := rTmp_Term - arTMR_PreviousVoted[4];
IF rTmp_DeltaU > (arTMR_SlewMaxPerSec[4] * rDt_s) THEN
    arTMR_Voted[4] := arTMR_PreviousVoted[4] + (arTMR_SlewMaxPerSec[4] * rDt_s);
ELSIF rTmp_DeltaU < (-arTMR_SlewMaxPerSec[4] * rDt_s) THEN
    arTMR_Voted[4] := arTMR_PreviousVoted[4] - (arTMR_SlewMaxPerSec[4] * rDt_s);
ELSE
    arTMR_Voted[4] := rTmp_Term;
END_IF;
arTMR_PreviousVoted[4] := arTMR_Voted[4];

(* ---------------------------------------------------------------------------- *)
(* TMR SENSOR TRIAD 5: Polyurethane Mastic Pressure [bar] *)
(* ---------------------------------------------------------------------------- *)
(* 1.5.1: Channel Physical Plausibility Qualification *)
IF (rIn_TMR_MasticPress_ChA_bar >= arTMR_MinScale[5]) AND (rIn_TMR_MasticPress_ChA_bar <= arTMR_MaxScale[5]) THEN
    abTMR_ChA_Valid[5] := TRUE;
ELSE
    abTMR_ChA_Valid[5] := FALSE;
END_IF;
IF (rIn_TMR_MasticPress_ChB_bar >= arTMR_MinScale[5]) AND (rIn_TMR_MasticPress_ChB_bar <= arTMR_MaxScale[5]) THEN
    abTMR_ChB_Valid[5] := TRUE;
ELSE
    abTMR_ChB_Valid[5] := FALSE;
END_IF;
IF (rIn_TMR_MasticPress_ChC_bar >= arTMR_MinScale[5]) AND (rIn_TMR_MasticPress_ChC_bar <= arTMR_MaxScale[5]) THEN
    abTMR_ChC_Valid[5] := TRUE;
ELSE
    abTMR_ChC_Valid[5] := FALSE;
END_IF;

(* 1.5.2: Pairwise Absolute Discrepancy Timers (Limit=0.25 [s]) *)
(* Channel A vs B Discrepancy *)
IF abTMR_ChA_Valid[5] AND abTMR_ChB_Valid[5] THEN
    rTmp_Diff := ABS(rIn_TMR_MasticPress_ChA_bar - rIn_TMR_MasticPress_ChB_bar);
    IF rTmp_Diff > arTMR_DiscrepLimit[5] THEN
        arTMR_DiscrepTimer_AB_s[5] := arTMR_DiscrepTimer_AB_s[5] + rDt_s;
    ELSE
        arTMR_DiscrepTimer_AB_s[5] := MAX(0.0, arTMR_DiscrepTimer_AB_s[5] - (2.0 * rDt_s));
    END_IF;
ELSE
    arTMR_DiscrepTimer_AB_s[5] := arTMR_DiscrepTimer_AB_s[5] + rDt_s;
END_IF;
abTMR_Discrep_AB[5] := (arTMR_DiscrepTimer_AB_s[5] >= arTMR_TripTimeout_s[5]);

(* Channel B vs C Discrepancy *)
IF abTMR_ChB_Valid[5] AND abTMR_ChC_Valid[5] THEN
    rTmp_Diff := ABS(rIn_TMR_MasticPress_ChB_bar - rIn_TMR_MasticPress_ChC_bar);
    IF rTmp_Diff > arTMR_DiscrepLimit[5] THEN
        arTMR_DiscrepTimer_BC_s[5] := arTMR_DiscrepTimer_BC_s[5] + rDt_s;
    ELSE
        arTMR_DiscrepTimer_BC_s[5] := MAX(0.0, arTMR_DiscrepTimer_BC_s[5] - (2.0 * rDt_s));
    END_IF;
ELSE
    arTMR_DiscrepTimer_BC_s[5] := arTMR_DiscrepTimer_BC_s[5] + rDt_s;
END_IF;
abTMR_Discrep_BC[5] := (arTMR_DiscrepTimer_BC_s[5] >= arTMR_TripTimeout_s[5]);

(* Channel C vs A Discrepancy *)
IF abTMR_ChC_Valid[5] AND abTMR_ChA_Valid[5] THEN
    rTmp_Diff := ABS(rIn_TMR_MasticPress_ChC_bar - rIn_TMR_MasticPress_ChA_bar);
    IF rTmp_Diff > arTMR_DiscrepLimit[5] THEN
        arTMR_DiscrepTimer_CA_s[5] := arTMR_DiscrepTimer_CA_s[5] + rDt_s;
    ELSE
        arTMR_DiscrepTimer_CA_s[5] := MAX(0.0, arTMR_DiscrepTimer_CA_s[5] - (2.0 * rDt_s));
    END_IF;
ELSE
    arTMR_DiscrepTimer_CA_s[5] := arTMR_DiscrepTimer_CA_s[5] + rDt_s;
END_IF;
abTMR_Discrep_CA[5] := (arTMR_DiscrepTimer_CA_s[5] >= arTMR_TripTimeout_s[5]);

(* 1.5.3: Fault Isolation & Healthy Channel Evaluation *)
aiTMR_HealthyCount[5] := 0;
IF abTMR_ChA_Valid[5] AND NOT (abTMR_Discrep_AB[5] AND abTMR_Discrep_CA[5]) THEN
    aiTMR_HealthyCount[5] := aiTMR_HealthyCount[5] + 1;
END_IF;
IF abTMR_ChB_Valid[5] AND NOT (abTMR_Discrep_AB[5] AND abTMR_Discrep_BC[5]) THEN
    aiTMR_HealthyCount[5] := aiTMR_HealthyCount[5] + 1;
END_IF;
IF abTMR_ChC_Valid[5] AND NOT (abTMR_Discrep_BC[5] AND abTMR_Discrep_CA[5]) THEN
    aiTMR_HealthyCount[5] := aiTMR_HealthyCount[5] + 1;
END_IF;

(* 1.5.4: Degraded Voting Logic & Bumpless Median Synthesis *)
IF aiTMR_HealthyCount[5] >= 3 THEN
    (* Nominal 2oo3 Triple Modular Redundancy: 3-Way Median Selection *)
    aiTMR_DegradedMode[5] := 0;
    IF ((rIn_TMR_MasticPress_ChA_bar >= rIn_TMR_MasticPress_ChB_bar) AND (rIn_TMR_MasticPress_ChA_bar <= rIn_TMR_MasticPress_ChC_bar)) OR ((rIn_TMR_MasticPress_ChA_bar >= rIn_TMR_MasticPress_ChC_bar) AND (rIn_TMR_MasticPress_ChA_bar <= rIn_TMR_MasticPress_ChB_bar)) THEN
        rTmp_Term := rIn_TMR_MasticPress_ChA_bar;
    ELSIF ((rIn_TMR_MasticPress_ChB_bar >= rIn_TMR_MasticPress_ChA_bar) AND (rIn_TMR_MasticPress_ChB_bar <= rIn_TMR_MasticPress_ChC_bar)) OR ((rIn_TMR_MasticPress_ChB_bar >= rIn_TMR_MasticPress_ChC_bar) AND (rIn_TMR_MasticPress_ChB_bar <= rIn_TMR_MasticPress_ChA_bar)) THEN
        rTmp_Term := rIn_TMR_MasticPress_ChB_bar;
    ELSE
        rTmp_Term := rIn_TMR_MasticPress_ChC_bar;
    END_IF;
ELSIF aiTMR_HealthyCount[5] = 2 THEN
    (* Degraded 1oo2 Dual Redundancy: Mean of Surviving Pair *)
    aiTMR_DegradedMode[5] := 1;
    IF abTMR_ChA_Valid[5] AND abTMR_ChB_Valid[5] AND NOT abTMR_Discrep_AB[5] THEN
        rTmp_Term := (rIn_TMR_MasticPress_ChA_bar + rIn_TMR_MasticPress_ChB_bar) * 0.5;
    ELSIF abTMR_ChB_Valid[5] AND abTMR_ChC_Valid[5] AND NOT abTMR_Discrep_BC[5] THEN
        rTmp_Term := (rIn_TMR_MasticPress_ChB_bar + rIn_TMR_MasticPress_ChC_bar) * 0.5;
    ELSE
        rTmp_Term := (rIn_TMR_MasticPress_ChC_bar + rIn_TMR_MasticPress_ChA_bar) * 0.5;
    END_IF;
ELSIF aiTMR_HealthyCount[5] = 1 THEN
    (* Severely Degraded 1oo1 Simplex Mode: Single Channel Fallback *)
    aiTMR_DegradedMode[5] := 2;
    IF abTMR_ChA_Valid[5] AND NOT abTMR_Discrep_AB[5] AND NOT abTMR_Discrep_CA[5] THEN
        rTmp_Term := rIn_TMR_MasticPress_ChA_bar;
    ELSIF abTMR_ChB_Valid[5] AND NOT abTMR_Discrep_AB[5] AND NOT abTMR_Discrep_BC[5] THEN
        rTmp_Term := rIn_TMR_MasticPress_ChB_bar;
    ELSE
        rTmp_Term := rIn_TMR_MasticPress_ChC_bar;
    END_IF;
ELSE
    (* All Channels Disqualified: Hold Previous Safe Value & Flag Fault *)
    aiTMR_DegradedMode[5] := 3;
    rTmp_Term := arTMR_PreviousVoted[5];
END_IF;

(* 1.5.5: Bumpless Slew Rate Limiter *)
rTmp_DeltaU := rTmp_Term - arTMR_PreviousVoted[5];
IF rTmp_DeltaU > (arTMR_SlewMaxPerSec[5] * rDt_s) THEN
    arTMR_Voted[5] := arTMR_PreviousVoted[5] + (arTMR_SlewMaxPerSec[5] * rDt_s);
ELSIF rTmp_DeltaU < (-arTMR_SlewMaxPerSec[5] * rDt_s) THEN
    arTMR_Voted[5] := arTMR_PreviousVoted[5] - (arTMR_SlewMaxPerSec[5] * rDt_s);
ELSE
    arTMR_Voted[5] := rTmp_Term;
END_IF;
arTMR_PreviousVoted[5] := arTMR_Voted[5];

(* ---------------------------------------------------------------------------- *)
(* TMR SENSOR TRIAD 6: Roller Tool Bearing Temp [deg C] *)
(* ---------------------------------------------------------------------------- *)
(* 1.6.1: Channel Physical Plausibility Qualification *)
IF (rIn_TMR_RollerTemp_ChA_degC >= arTMR_MinScale[6]) AND (rIn_TMR_RollerTemp_ChA_degC <= arTMR_MaxScale[6]) THEN
    abTMR_ChA_Valid[6] := TRUE;
ELSE
    abTMR_ChA_Valid[6] := FALSE;
END_IF;
IF (rIn_TMR_RollerTemp_ChB_degC >= arTMR_MinScale[6]) AND (rIn_TMR_RollerTemp_ChB_degC <= arTMR_MaxScale[6]) THEN
    abTMR_ChB_Valid[6] := TRUE;
ELSE
    abTMR_ChB_Valid[6] := FALSE;
END_IF;
IF (rIn_TMR_RollerTemp_ChC_degC >= arTMR_MinScale[6]) AND (rIn_TMR_RollerTemp_ChC_degC <= arTMR_MaxScale[6]) THEN
    abTMR_ChC_Valid[6] := TRUE;
ELSE
    abTMR_ChC_Valid[6] := FALSE;
END_IF;

(* 1.6.2: Pairwise Absolute Discrepancy Timers (Limit=1.00 [s]) *)
(* Channel A vs B Discrepancy *)
IF abTMR_ChA_Valid[6] AND abTMR_ChB_Valid[6] THEN
    rTmp_Diff := ABS(rIn_TMR_RollerTemp_ChA_degC - rIn_TMR_RollerTemp_ChB_degC);
    IF rTmp_Diff > arTMR_DiscrepLimit[6] THEN
        arTMR_DiscrepTimer_AB_s[6] := arTMR_DiscrepTimer_AB_s[6] + rDt_s;
    ELSE
        arTMR_DiscrepTimer_AB_s[6] := MAX(0.0, arTMR_DiscrepTimer_AB_s[6] - (2.0 * rDt_s));
    END_IF;
ELSE
    arTMR_DiscrepTimer_AB_s[6] := arTMR_DiscrepTimer_AB_s[6] + rDt_s;
END_IF;
abTMR_Discrep_AB[6] := (arTMR_DiscrepTimer_AB_s[6] >= arTMR_TripTimeout_s[6]);

(* Channel B vs C Discrepancy *)
IF abTMR_ChB_Valid[6] AND abTMR_ChC_Valid[6] THEN
    rTmp_Diff := ABS(rIn_TMR_RollerTemp_ChB_degC - rIn_TMR_RollerTemp_ChC_degC);
    IF rTmp_Diff > arTMR_DiscrepLimit[6] THEN
        arTMR_DiscrepTimer_BC_s[6] := arTMR_DiscrepTimer_BC_s[6] + rDt_s;
    ELSE
        arTMR_DiscrepTimer_BC_s[6] := MAX(0.0, arTMR_DiscrepTimer_BC_s[6] - (2.0 * rDt_s));
    END_IF;
ELSE
    arTMR_DiscrepTimer_BC_s[6] := arTMR_DiscrepTimer_BC_s[6] + rDt_s;
END_IF;
abTMR_Discrep_BC[6] := (arTMR_DiscrepTimer_BC_s[6] >= arTMR_TripTimeout_s[6]);

(* Channel C vs A Discrepancy *)
IF abTMR_ChC_Valid[6] AND abTMR_ChA_Valid[6] THEN
    rTmp_Diff := ABS(rIn_TMR_RollerTemp_ChC_degC - rIn_TMR_RollerTemp_ChA_degC);
    IF rTmp_Diff > arTMR_DiscrepLimit[6] THEN
        arTMR_DiscrepTimer_CA_s[6] := arTMR_DiscrepTimer_CA_s[6] + rDt_s;
    ELSE
        arTMR_DiscrepTimer_CA_s[6] := MAX(0.0, arTMR_DiscrepTimer_CA_s[6] - (2.0 * rDt_s));
    END_IF;
ELSE
    arTMR_DiscrepTimer_CA_s[6] := arTMR_DiscrepTimer_CA_s[6] + rDt_s;
END_IF;
abTMR_Discrep_CA[6] := (arTMR_DiscrepTimer_CA_s[6] >= arTMR_TripTimeout_s[6]);

(* 1.6.3: Fault Isolation & Healthy Channel Evaluation *)
aiTMR_HealthyCount[6] := 0;
IF abTMR_ChA_Valid[6] AND NOT (abTMR_Discrep_AB[6] AND abTMR_Discrep_CA[6]) THEN
    aiTMR_HealthyCount[6] := aiTMR_HealthyCount[6] + 1;
END_IF;
IF abTMR_ChB_Valid[6] AND NOT (abTMR_Discrep_AB[6] AND abTMR_Discrep_BC[6]) THEN
    aiTMR_HealthyCount[6] := aiTMR_HealthyCount[6] + 1;
END_IF;
IF abTMR_ChC_Valid[6] AND NOT (abTMR_Discrep_BC[6] AND abTMR_Discrep_CA[6]) THEN
    aiTMR_HealthyCount[6] := aiTMR_HealthyCount[6] + 1;
END_IF;

(* 1.6.4: Degraded Voting Logic & Bumpless Median Synthesis *)
IF aiTMR_HealthyCount[6] >= 3 THEN
    (* Nominal 2oo3 Triple Modular Redundancy: 3-Way Median Selection *)
    aiTMR_DegradedMode[6] := 0;
    IF ((rIn_TMR_RollerTemp_ChA_degC >= rIn_TMR_RollerTemp_ChB_degC) AND (rIn_TMR_RollerTemp_ChA_degC <= rIn_TMR_RollerTemp_ChC_degC)) OR ((rIn_TMR_RollerTemp_ChA_degC >= rIn_TMR_RollerTemp_ChC_degC) AND (rIn_TMR_RollerTemp_ChA_degC <= rIn_TMR_RollerTemp_ChB_degC)) THEN
        rTmp_Term := rIn_TMR_RollerTemp_ChA_degC;
    ELSIF ((rIn_TMR_RollerTemp_ChB_degC >= rIn_TMR_RollerTemp_ChA_degC) AND (rIn_TMR_RollerTemp_ChB_degC <= rIn_TMR_RollerTemp_ChC_degC)) OR ((rIn_TMR_RollerTemp_ChB_degC >= rIn_TMR_RollerTemp_ChC_degC) AND (rIn_TMR_RollerTemp_ChB_degC <= rIn_TMR_RollerTemp_ChA_degC)) THEN
        rTmp_Term := rIn_TMR_RollerTemp_ChB_degC;
    ELSE
        rTmp_Term := rIn_TMR_RollerTemp_ChC_degC;
    END_IF;
ELSIF aiTMR_HealthyCount[6] = 2 THEN
    (* Degraded 1oo2 Dual Redundancy: Mean of Surviving Pair *)
    aiTMR_DegradedMode[6] := 1;
    IF abTMR_ChA_Valid[6] AND abTMR_ChB_Valid[6] AND NOT abTMR_Discrep_AB[6] THEN
        rTmp_Term := (rIn_TMR_RollerTemp_ChA_degC + rIn_TMR_RollerTemp_ChB_degC) * 0.5;
    ELSIF abTMR_ChB_Valid[6] AND abTMR_ChC_Valid[6] AND NOT abTMR_Discrep_BC[6] THEN
        rTmp_Term := (rIn_TMR_RollerTemp_ChB_degC + rIn_TMR_RollerTemp_ChC_degC) * 0.5;
    ELSE
        rTmp_Term := (rIn_TMR_RollerTemp_ChC_degC + rIn_TMR_RollerTemp_ChA_degC) * 0.5;
    END_IF;
ELSIF aiTMR_HealthyCount[6] = 1 THEN
    (* Severely Degraded 1oo1 Simplex Mode: Single Channel Fallback *)
    aiTMR_DegradedMode[6] := 2;
    IF abTMR_ChA_Valid[6] AND NOT abTMR_Discrep_AB[6] AND NOT abTMR_Discrep_CA[6] THEN
        rTmp_Term := rIn_TMR_RollerTemp_ChA_degC;
    ELSIF abTMR_ChB_Valid[6] AND NOT abTMR_Discrep_AB[6] AND NOT abTMR_Discrep_BC[6] THEN
        rTmp_Term := rIn_TMR_RollerTemp_ChB_degC;
    ELSE
        rTmp_Term := rIn_TMR_RollerTemp_ChC_degC;
    END_IF;
ELSE
    (* All Channels Disqualified: Hold Previous Safe Value & Flag Fault *)
    aiTMR_DegradedMode[6] := 3;
    rTmp_Term := arTMR_PreviousVoted[6];
END_IF;

(* 1.6.5: Bumpless Slew Rate Limiter *)
rTmp_DeltaU := rTmp_Term - arTMR_PreviousVoted[6];
IF rTmp_DeltaU > (arTMR_SlewMaxPerSec[6] * rDt_s) THEN
    arTMR_Voted[6] := arTMR_PreviousVoted[6] + (arTMR_SlewMaxPerSec[6] * rDt_s);
ELSIF rTmp_DeltaU < (-arTMR_SlewMaxPerSec[6] * rDt_s) THEN
    arTMR_Voted[6] := arTMR_PreviousVoted[6] - (arTMR_SlewMaxPerSec[6] * rDt_s);
ELSE
    arTMR_Voted[6] := rTmp_Term;
END_IF;
arTMR_PreviousVoted[6] := arTMR_Voted[6];

(* ---------------------------------------------------------------------------- *)
(* TMR SENSOR TRIAD 7: Anvil Fixture Clamp Pressure [bar] *)
(* ---------------------------------------------------------------------------- *)
(* 1.7.1: Channel Physical Plausibility Qualification *)
IF (rIn_TMR_ClampPress_ChA_bar >= arTMR_MinScale[7]) AND (rIn_TMR_ClampPress_ChA_bar <= arTMR_MaxScale[7]) THEN
    abTMR_ChA_Valid[7] := TRUE;
ELSE
    abTMR_ChA_Valid[7] := FALSE;
END_IF;
IF (rIn_TMR_ClampPress_ChB_bar >= arTMR_MinScale[7]) AND (rIn_TMR_ClampPress_ChB_bar <= arTMR_MaxScale[7]) THEN
    abTMR_ChB_Valid[7] := TRUE;
ELSE
    abTMR_ChB_Valid[7] := FALSE;
END_IF;
IF (rIn_TMR_ClampPress_ChC_bar >= arTMR_MinScale[7]) AND (rIn_TMR_ClampPress_ChC_bar <= arTMR_MaxScale[7]) THEN
    abTMR_ChC_Valid[7] := TRUE;
ELSE
    abTMR_ChC_Valid[7] := FALSE;
END_IF;

(* 1.7.2: Pairwise Absolute Discrepancy Timers (Limit=0.30 [s]) *)
(* Channel A vs B Discrepancy *)
IF abTMR_ChA_Valid[7] AND abTMR_ChB_Valid[7] THEN
    rTmp_Diff := ABS(rIn_TMR_ClampPress_ChA_bar - rIn_TMR_ClampPress_ChB_bar);
    IF rTmp_Diff > arTMR_DiscrepLimit[7] THEN
        arTMR_DiscrepTimer_AB_s[7] := arTMR_DiscrepTimer_AB_s[7] + rDt_s;
    ELSE
        arTMR_DiscrepTimer_AB_s[7] := MAX(0.0, arTMR_DiscrepTimer_AB_s[7] - (2.0 * rDt_s));
    END_IF;
ELSE
    arTMR_DiscrepTimer_AB_s[7] := arTMR_DiscrepTimer_AB_s[7] + rDt_s;
END_IF;
abTMR_Discrep_AB[7] := (arTMR_DiscrepTimer_AB_s[7] >= arTMR_TripTimeout_s[7]);

(* Channel B vs C Discrepancy *)
IF abTMR_ChB_Valid[7] AND abTMR_ChC_Valid[7] THEN
    rTmp_Diff := ABS(rIn_TMR_ClampPress_ChB_bar - rIn_TMR_ClampPress_ChC_bar);
    IF rTmp_Diff > arTMR_DiscrepLimit[7] THEN
        arTMR_DiscrepTimer_BC_s[7] := arTMR_DiscrepTimer_BC_s[7] + rDt_s;
    ELSE
        arTMR_DiscrepTimer_BC_s[7] := MAX(0.0, arTMR_DiscrepTimer_BC_s[7] - (2.0 * rDt_s));
    END_IF;
ELSE
    arTMR_DiscrepTimer_BC_s[7] := arTMR_DiscrepTimer_BC_s[7] + rDt_s;
END_IF;
abTMR_Discrep_BC[7] := (arTMR_DiscrepTimer_BC_s[7] >= arTMR_TripTimeout_s[7]);

(* Channel C vs A Discrepancy *)
IF abTMR_ChC_Valid[7] AND abTMR_ChA_Valid[7] THEN
    rTmp_Diff := ABS(rIn_TMR_ClampPress_ChC_bar - rIn_TMR_ClampPress_ChA_bar);
    IF rTmp_Diff > arTMR_DiscrepLimit[7] THEN
        arTMR_DiscrepTimer_CA_s[7] := arTMR_DiscrepTimer_CA_s[7] + rDt_s;
    ELSE
        arTMR_DiscrepTimer_CA_s[7] := MAX(0.0, arTMR_DiscrepTimer_CA_s[7] - (2.0 * rDt_s));
    END_IF;
ELSE
    arTMR_DiscrepTimer_CA_s[7] := arTMR_DiscrepTimer_CA_s[7] + rDt_s;
END_IF;
abTMR_Discrep_CA[7] := (arTMR_DiscrepTimer_CA_s[7] >= arTMR_TripTimeout_s[7]);

(* 1.7.3: Fault Isolation & Healthy Channel Evaluation *)
aiTMR_HealthyCount[7] := 0;
IF abTMR_ChA_Valid[7] AND NOT (abTMR_Discrep_AB[7] AND abTMR_Discrep_CA[7]) THEN
    aiTMR_HealthyCount[7] := aiTMR_HealthyCount[7] + 1;
END_IF;
IF abTMR_ChB_Valid[7] AND NOT (abTMR_Discrep_AB[7] AND abTMR_Discrep_BC[7]) THEN
    aiTMR_HealthyCount[7] := aiTMR_HealthyCount[7] + 1;
END_IF;
IF abTMR_ChC_Valid[7] AND NOT (abTMR_Discrep_BC[7] AND abTMR_Discrep_CA[7]) THEN
    aiTMR_HealthyCount[7] := aiTMR_HealthyCount[7] + 1;
END_IF;

(* 1.7.4: Degraded Voting Logic & Bumpless Median Synthesis *)
IF aiTMR_HealthyCount[7] >= 3 THEN
    (* Nominal 2oo3 Triple Modular Redundancy: 3-Way Median Selection *)
    aiTMR_DegradedMode[7] := 0;
    IF ((rIn_TMR_ClampPress_ChA_bar >= rIn_TMR_ClampPress_ChB_bar) AND (rIn_TMR_ClampPress_ChA_bar <= rIn_TMR_ClampPress_ChC_bar)) OR ((rIn_TMR_ClampPress_ChA_bar >= rIn_TMR_ClampPress_ChC_bar) AND (rIn_TMR_ClampPress_ChA_bar <= rIn_TMR_ClampPress_ChB_bar)) THEN
        rTmp_Term := rIn_TMR_ClampPress_ChA_bar;
    ELSIF ((rIn_TMR_ClampPress_ChB_bar >= rIn_TMR_ClampPress_ChA_bar) AND (rIn_TMR_ClampPress_ChB_bar <= rIn_TMR_ClampPress_ChC_bar)) OR ((rIn_TMR_ClampPress_ChB_bar >= rIn_TMR_ClampPress_ChC_bar) AND (rIn_TMR_ClampPress_ChB_bar <= rIn_TMR_ClampPress_ChA_bar)) THEN
        rTmp_Term := rIn_TMR_ClampPress_ChB_bar;
    ELSE
        rTmp_Term := rIn_TMR_ClampPress_ChC_bar;
    END_IF;
ELSIF aiTMR_HealthyCount[7] = 2 THEN
    (* Degraded 1oo2 Dual Redundancy: Mean of Surviving Pair *)
    aiTMR_DegradedMode[7] := 1;
    IF abTMR_ChA_Valid[7] AND abTMR_ChB_Valid[7] AND NOT abTMR_Discrep_AB[7] THEN
        rTmp_Term := (rIn_TMR_ClampPress_ChA_bar + rIn_TMR_ClampPress_ChB_bar) * 0.5;
    ELSIF abTMR_ChB_Valid[7] AND abTMR_ChC_Valid[7] AND NOT abTMR_Discrep_BC[7] THEN
        rTmp_Term := (rIn_TMR_ClampPress_ChB_bar + rIn_TMR_ClampPress_ChC_bar) * 0.5;
    ELSE
        rTmp_Term := (rIn_TMR_ClampPress_ChC_bar + rIn_TMR_ClampPress_ChA_bar) * 0.5;
    END_IF;
ELSIF aiTMR_HealthyCount[7] = 1 THEN
    (* Severely Degraded 1oo1 Simplex Mode: Single Channel Fallback *)
    aiTMR_DegradedMode[7] := 2;
    IF abTMR_ChA_Valid[7] AND NOT abTMR_Discrep_AB[7] AND NOT abTMR_Discrep_CA[7] THEN
        rTmp_Term := rIn_TMR_ClampPress_ChA_bar;
    ELSIF abTMR_ChB_Valid[7] AND NOT abTMR_Discrep_AB[7] AND NOT abTMR_Discrep_BC[7] THEN
        rTmp_Term := rIn_TMR_ClampPress_ChB_bar;
    ELSE
        rTmp_Term := rIn_TMR_ClampPress_ChC_bar;
    END_IF;
ELSE
    (* All Channels Disqualified: Hold Previous Safe Value & Flag Fault *)
    aiTMR_DegradedMode[7] := 3;
    rTmp_Term := arTMR_PreviousVoted[7];
END_IF;

(* 1.7.5: Bumpless Slew Rate Limiter *)
rTmp_DeltaU := rTmp_Term - arTMR_PreviousVoted[7];
IF rTmp_DeltaU > (arTMR_SlewMaxPerSec[7] * rDt_s) THEN
    arTMR_Voted[7] := arTMR_PreviousVoted[7] + (arTMR_SlewMaxPerSec[7] * rDt_s);
ELSIF rTmp_DeltaU < (-arTMR_SlewMaxPerSec[7] * rDt_s) THEN
    arTMR_Voted[7] := arTMR_PreviousVoted[7] - (arTMR_SlewMaxPerSec[7] * rDt_s);
ELSE
    arTMR_Voted[7] := rTmp_Term;
END_IF;
arTMR_PreviousVoted[7] := arTMR_Voted[7];

(* ============================================================================ *)
(* PHASE 2: FIRST-PRINCIPLES CYBER-PHYSICAL MODEL & 8x8 STATE OBSERVER          *)
(* ============================================================================ *)
(* --- 2.1 One-Shot Matrix Initialization (A, B, C, D, L) --- *)
IF NOT bInitMatrixDone THEN
    (* Discrete State Transition Matrix A (8x8) at Ts = 10 ms *)
    aA_mat[1,1] := 0.9450;
    aA_mat[1,2] := -0.0120;
    aA_mat[1,3] := -0.0350;
    aA_mat[1,4] := 0.0000;
    aA_mat[1,5] := 0.0820;
    aA_mat[1,6] := 0.0000;
    aA_mat[1,7] := -0.0150;
    aA_mat[1,8] := 0.0420;
    aA_mat[2,1] := 0.0000;
    aA_mat[2,2] := 0.8850;
    aA_mat[2,3] := 0.0450;
    aA_mat[2,4] := -0.0220;
    aA_mat[2,5] := -0.0050;
    aA_mat[2,6] := 0.0000;
    aA_mat[2,7] := 0.0000;
    aA_mat[2,8] := 0.0000;
    aA_mat[3,1] := 0.0180;
    aA_mat[3,2] := 0.0000;
    aA_mat[3,3] := 0.9250;
    aA_mat[3,4] := 0.0650;
    aA_mat[3,5] := 0.0000;
    aA_mat[3,6] := 0.0000;
    aA_mat[3,7] := 0.0000;
    aA_mat[3,8] := 0.0000;
    aA_mat[4,1] := -0.0050;
    aA_mat[4,2] := 0.0000;
    aA_mat[4,3] := -0.0380;
    aA_mat[4,4] := 0.9620;
    aA_mat[4,5] := 0.0010;
    aA_mat[4,6] := 0.0000;
    aA_mat[4,7] := 0.0000;
    aA_mat[4,8] := -0.0120;
    aA_mat[5,1] := 0.0000;
    aA_mat[5,2] := 0.0000;
    aA_mat[5,3] := 0.0000;
    aA_mat[5,4] := 0.0000;
    aA_mat[5,5] := 0.9100;
    aA_mat[5,6] := 0.0000;
    aA_mat[5,7] := 0.0000;
    aA_mat[5,8] := 0.0000;
    aA_mat[6,1] := 0.0000;
    aA_mat[6,2] := 0.0000;
    aA_mat[6,3] := 0.0000;
    aA_mat[6,4] := 0.0000;
    aA_mat[6,5] := 0.0150;
    aA_mat[6,6] := 0.8650;
    aA_mat[6,7] := -0.0250;
    aA_mat[6,8] := 0.0000;
    aA_mat[7,1] := 0.0085;
    aA_mat[7,2] := 0.0000;
    aA_mat[7,3] := 0.0000;
    aA_mat[7,4] := 0.0000;
    aA_mat[7,5] := 0.0320;
    aA_mat[7,6] := 0.0000;
    aA_mat[7,7] := 0.9820;
    aA_mat[7,8] := 0.0000;
    aA_mat[8,1] := 0.0250;
    aA_mat[8,2] := 0.0000;
    aA_mat[8,3] := 0.0000;
    aA_mat[8,4] := -0.0150;
    aA_mat[8,5] := 0.0000;
    aA_mat[8,6] := 0.0000;
    aA_mat[8,7] := 0.0000;
    aA_mat[8,8] := 0.9400;

    (* Discrete Input Coupling Matrix B (8x6) *)
    aB_mat[1,1] := 125.0000;
    aB_mat[1,2] := 0.0000;
    aB_mat[1,3] := -15.0000;
    aB_mat[1,4] := 0.8500;
    aB_mat[1,5] := 0.0000;
    aB_mat[1,6] := 12.5000;
    aB_mat[2,1] := 0.0000;
    aB_mat[2,2] := 0.0095;
    aB_mat[2,3] := 0.0042;
    aB_mat[2,4] := -0.0005;
    aB_mat[2,5] := 0.0000;
    aB_mat[2,6] := 0.0000;
    aB_mat[3,1] := 0.0000;
    aB_mat[3,2] := 0.0000;
    aB_mat[3,3] := 0.0850;
    aB_mat[3,4] := 0.0000;
    aB_mat[3,5] := 0.0000;
    aB_mat[3,6] := 0.0000;
    aB_mat[4,1] := -0.0015;
    aB_mat[4,2] := 0.0000;
    aB_mat[4,3] := -0.0085;
    aB_mat[4,4] := 0.0002;
    aB_mat[4,5] := 0.0000;
    aB_mat[4,6] := -0.0020;
    aB_mat[5,1] := 0.0000;
    aB_mat[5,2] := 0.0000;
    aB_mat[5,3] := 0.0000;
    aB_mat[5,4] := 2.8500;
    aB_mat[5,5] := 0.0000;
    aB_mat[5,6] := 0.0000;
    aB_mat[6,1] := 0.0000;
    aB_mat[6,2] := 0.0000;
    aB_mat[6,3] := 0.0000;
    aB_mat[6,4] := 0.0000;
    aB_mat[6,5] := 12.8000;
    aB_mat[6,6] := 0.0000;
    aB_mat[7,1] := 0.0000;
    aB_mat[7,2] := 0.0000;
    aB_mat[7,3] := 0.0000;
    aB_mat[7,4] := 0.0150;
    aB_mat[7,5] := 0.0000;
    aB_mat[7,6] := 0.0000;
    aB_mat[8,1] := 0.0000;
    aB_mat[8,2] := 0.0000;
    aB_mat[8,3] := 0.0000;
    aB_mat[8,4] := 0.0000;
    aB_mat[8,5] := 0.0000;
    aB_mat[8,6] := 0.8500;

    (* Discrete Measurement Matrix C (8x8) *)
    aC_mat[1,1] := 1.0000;
    aC_mat[1,2] := 0.0000;
    aC_mat[1,3] := 0.0000;
    aC_mat[1,4] := 0.0000;
    aC_mat[1,5] := 0.0000;
    aC_mat[1,6] := 0.0000;
    aC_mat[1,7] := 0.0000;
    aC_mat[1,8] := 0.0000;
    aC_mat[2,1] := 0.0000;
    aC_mat[2,2] := 1.0000;
    aC_mat[2,3] := 0.0000;
    aC_mat[2,4] := 0.0000;
    aC_mat[2,5] := 0.0000;
    aC_mat[2,6] := 0.0000;
    aC_mat[2,7] := 0.0000;
    aC_mat[2,8] := 0.0000;
    aC_mat[3,1] := 0.0000;
    aC_mat[3,2] := 0.0000;
    aC_mat[3,3] := 1.0000;
    aC_mat[3,4] := 0.0000;
    aC_mat[3,5] := 0.0000;
    aC_mat[3,6] := 0.0000;
    aC_mat[3,7] := 0.0000;
    aC_mat[3,8] := 0.0000;
    aC_mat[4,1] := 0.0000;
    aC_mat[4,2] := 0.0000;
    aC_mat[4,3] := 0.0000;
    aC_mat[4,4] := 1.0000;
    aC_mat[4,5] := 0.0000;
    aC_mat[4,6] := 0.0000;
    aC_mat[4,7] := 0.0000;
    aC_mat[4,8] := 0.0000;
    aC_mat[5,1] := 0.0000;
    aC_mat[5,2] := 0.0000;
    aC_mat[5,3] := 0.0000;
    aC_mat[5,4] := 0.0000;
    aC_mat[5,5] := 1.0000;
    aC_mat[5,6] := 0.0000;
    aC_mat[5,7] := 0.0000;
    aC_mat[5,8] := 0.0000;
    aC_mat[6,1] := 0.0000;
    aC_mat[6,2] := 0.0000;
    aC_mat[6,3] := 0.0000;
    aC_mat[6,4] := 0.0000;
    aC_mat[6,5] := 0.0000;
    aC_mat[6,6] := 1.0000;
    aC_mat[6,7] := 0.0000;
    aC_mat[6,8] := 0.0000;
    aC_mat[7,1] := 0.0000;
    aC_mat[7,2] := 0.0000;
    aC_mat[7,3] := 0.0000;
    aC_mat[7,4] := 0.0000;
    aC_mat[7,5] := 0.0000;
    aC_mat[7,6] := 0.0000;
    aC_mat[7,7] := 1.0000;
    aC_mat[7,8] := 0.0000;
    aC_mat[8,1] := 0.0000;
    aC_mat[8,2] := 0.0000;
    aC_mat[8,3] := 0.0000;
    aC_mat[8,4] := 0.0000;
    aC_mat[8,5] := 0.0000;
    aC_mat[8,6] := 0.0000;
    aC_mat[8,7] := 0.0000;
    aC_mat[8,8] := 1.0000;

    (* Discrete Direct Feedthrough Matrix D (8x6) *)
    aD_mat[1,1] := 0.0000;
    aD_mat[1,2] := 0.0000;
    aD_mat[1,3] := 0.0000;
    aD_mat[1,4] := 0.0000;
    aD_mat[1,5] := 0.0000;
    aD_mat[1,6] := 0.0000;
    aD_mat[2,1] := 0.0000;
    aD_mat[2,2] := 0.0000;
    aD_mat[2,3] := 0.0000;
    aD_mat[2,4] := 0.0000;
    aD_mat[2,5] := 0.0000;
    aD_mat[2,6] := 0.0000;
    aD_mat[3,1] := 0.0000;
    aD_mat[3,2] := 0.0000;
    aD_mat[3,3] := 0.0000;
    aD_mat[3,4] := 0.0000;
    aD_mat[3,5] := 0.0000;
    aD_mat[3,6] := 0.0000;
    aD_mat[4,1] := 0.0000;
    aD_mat[4,2] := 0.0000;
    aD_mat[4,3] := 0.0000;
    aD_mat[4,4] := 0.0000;
    aD_mat[4,5] := 0.0000;
    aD_mat[4,6] := 0.0000;
    aD_mat[5,1] := 0.0000;
    aD_mat[5,2] := 0.0000;
    aD_mat[5,3] := 0.0000;
    aD_mat[5,4] := 0.0000;
    aD_mat[5,5] := 0.0000;
    aD_mat[5,6] := 0.0000;
    aD_mat[6,1] := 0.0000;
    aD_mat[6,2] := 0.0000;
    aD_mat[6,3] := 0.0000;
    aD_mat[6,4] := 0.0000;
    aD_mat[6,5] := 0.0000;
    aD_mat[6,6] := 0.0000;
    aD_mat[7,1] := 0.0000;
    aD_mat[7,2] := 0.0000;
    aD_mat[7,3] := 0.0000;
    aD_mat[7,4] := 0.0000;
    aD_mat[7,5] := 0.0000;
    aD_mat[7,6] := 0.0000;
    aD_mat[8,1] := 0.0000;
    aD_mat[8,2] := 0.0000;
    aD_mat[8,3] := 0.0000;
    aD_mat[8,4] := 0.0000;
    aD_mat[8,5] := 0.0000;
    aD_mat[8,6] := 0.0000;

    (* Observer Gain Matrix L (8x8) for Deterministic State Convergence *)
    aL_obs[1,1] := 0.2450;
    aL_obs[1,2] := 0.0000;
    aL_obs[1,3] := 0.0000;
    aL_obs[1,4] := 0.0000;
    aL_obs[1,5] := 0.0000;
    aL_obs[1,6] := 0.0000;
    aL_obs[1,7] := 0.0000;
    aL_obs[1,8] := 0.0120;
    aL_obs[2,1] := 0.0000;
    aL_obs[2,2] := 0.2850;
    aL_obs[2,3] := 0.0000;
    aL_obs[2,4] := 0.0000;
    aL_obs[2,5] := 0.0000;
    aL_obs[2,6] := 0.0000;
    aL_obs[2,7] := 0.0000;
    aL_obs[2,8] := 0.0000;
    aL_obs[3,1] := 0.0000;
    aL_obs[3,2] := 0.0000;
    aL_obs[3,3] := 0.2200;
    aL_obs[3,4] := 0.0000;
    aL_obs[3,5] := 0.0000;
    aL_obs[3,6] := 0.0000;
    aL_obs[3,7] := 0.0000;
    aL_obs[3,8] := 0.0000;
    aL_obs[4,1] := 0.0000;
    aL_obs[4,2] := 0.0000;
    aL_obs[4,3] := 0.0000;
    aL_obs[4,4] := 0.1850;
    aL_obs[4,5] := 0.0000;
    aL_obs[4,6] := 0.0000;
    aL_obs[4,7] := 0.0000;
    aL_obs[4,8] := 0.0000;
    aL_obs[5,1] := 0.0000;
    aL_obs[5,2] := 0.0000;
    aL_obs[5,3] := 0.0000;
    aL_obs[5,4] := 0.0000;
    aL_obs[5,5] := 0.3200;
    aL_obs[5,6] := 0.0000;
    aL_obs[5,7] := 0.0000;
    aL_obs[5,8] := 0.0000;
    aL_obs[6,1] := 0.0000;
    aL_obs[6,2] := 0.0000;
    aL_obs[6,3] := 0.0000;
    aL_obs[6,4] := 0.0000;
    aL_obs[6,5] := 0.0000;
    aL_obs[6,6] := 0.2600;
    aL_obs[6,7] := 0.0000;
    aL_obs[6,8] := 0.0000;
    aL_obs[7,1] := 0.0000;
    aL_obs[7,2] := 0.0000;
    aL_obs[7,3] := 0.0000;
    aL_obs[7,4] := 0.0000;
    aL_obs[7,5] := 0.0000;
    aL_obs[7,6] := 0.0000;
    aL_obs[7,7] := 0.1500;
    aL_obs[7,8] := 0.0000;
    aL_obs[8,1] := 0.0150;
    aL_obs[8,2] := 0.0000;
    aL_obs[8,3] := 0.0000;
    aL_obs[8,4] := 0.0000;
    aL_obs[8,5] := 0.0000;
    aL_obs[8,6] := 0.0000;
    aL_obs[8,7] := 0.0000;
    aL_obs[8,8] := 0.2100;

    (* Initialize State Vectors to Safe Rest Conditions *)
    arX_hat[1] := 0.0;    (* Normal Force Fz [N] *)
    arX_hat[2] := 0.0;    (* Lateral Seam Error [mm] *)
    arX_hat[3] := 90.0;   (* Flange Upright Angle [deg] *)
    arX_hat[4] := 1.50;   (* Crease Radius [mm] *)
    arX_hat[5] := 0.0;    (* Feed Velocity [mm/s] *)
    arX_hat[6] := 0.0;    (* Mastic Flow [mg/s] *)
    arX_hat[7] := 25.0;   (* Roller Temp [deg C] *)
    arX_hat[8] := 0.0;    (* Anvil Clamping Reaction [kN] *)

    bInitMatrixDone := TRUE;
END_IF;

(* --- 2.2 Digital Butterworth 2nd-Order Low-Pass Signal Filtering --- *)
(* Normal Hemming Force Fz Butterworth Filter *)
rTmp_A := (rFilt_B0 * arTMR_Voted[1]) + (rFilt_B1 * arFilt_Fz_History[1]) + (rFilt_B2 * arFilt_Fz_History[2])
          - (rFilt_A1 * arFilt_Fz_History[3]) - (rFilt_A2 * arTMR_PreviousVoted[1]);
arFilt_Fz_History[2] := arFilt_Fz_History[1];
arFilt_Fz_History[1] := arTMR_Voted[1];
arFilt_Fz_History[3] := rTmp_A;
rOut_FT_ActiveNormalForce_N := rTmp_A;

(* Lateral Flange Guiding Force Fy Butterworth Filter *)
rTmp_B := (rFilt_B0 * arTMR_Voted[2]) + (rFilt_B1 * arFilt_Fy_History[1]) + (rFilt_B2 * arFilt_Fy_History[2])
          - (rFilt_A1 * arFilt_Fy_History[3]) - (rFilt_A2 * arTMR_PreviousVoted[2]);
arFilt_Fy_History[2] := arFilt_Fy_History[1];
arFilt_Fy_History[1] := arTMR_Voted[2];
arFilt_Fy_History[3] := rTmp_B;
rOut_FT_LateralGuidingForce_N := rTmp_B;

(* Laser Flange Gap Butterworth Filter *)
rTmp_C := (rFilt_B0 * arTMR_Voted[3]) + (rFilt_B1 * arFilt_LaserGap_History[1]) + (rFilt_B2 * arFilt_LaserGap_History[2])
          - (rFilt_A1 * arFilt_LaserGap_History[3]) - (rFilt_A2 * arTMR_PreviousVoted[3]);
arFilt_LaserGap_History[2] := arFilt_LaserGap_History[1];
arFilt_LaserGap_History[1] := arTMR_Voted[3];
arFilt_LaserGap_History[3] := rTmp_C;

(* --- 2.3 First-Principles Sheet Metal Plasticity & Springback Model --- *)
(* Calculate Effective Plastic Bending Strain at Outer Fiber *)
rTmp_Term := MAX(0.5, arX_hat[4]); (* Guard against division by zero on crease radius *)
rTmp_Strain := LN(1.0 + (rMat_OuterSkinThick_mm / (2.0 * rTmp_Term)));

(* Ludwik-Hollomon Flow Stress with Hill's Normal Anisotropy *)
(* FlowStress = YieldStrength + K * (Strain ^ n) *)
IF rTmp_Strain > 0.0001 THEN
    rTmp_FlowStress := rMat_YieldStrength_MPa + (rMat_HardeningCoeff_K_MPa * EXP(rMat_HardeningExponent_n * LN(rTmp_Strain)));
ELSE
    rTmp_FlowStress := rMat_YieldStrength_MPa;
END_IF;

(* Hill's Normal Anisotropy Scale Factor *)
rTmp_Term := SQRT(1.5 * (rMat_Anisotropy_R_bar + 1.0) / ((2.0 * rMat_Anisotropy_R_bar) + 1.0));
rTmp_FlowStress := rTmp_FlowStress * rTmp_Term;

(* Elastic Recovery & Springback Angle Prediction *)
(* Springback: DeltaTheta = Theta_bend * [3*(sigma/E)*(R/t) - 4*((sigma/E)*(R/t))^3] *)
rTmp_Term := (rTmp_FlowStress / (rMat_YoungModulus_GPa * 1000.0)) * (arX_hat[4] / rMat_OuterSkinThick_mm);
rTmp_SpringbackAngle := arX_hat[3] * ((3.0 * rTmp_Term) - (4.0 * rTmp_Term * rTmp_Term * rTmp_Term));
rTmp_SpringbackAngle := MAX(0.2, MIN(6.5, rTmp_SpringbackAngle * (1.0 + rMat_SpringbackFactor)));

(* --- 2.4 Hertzian Contact Mechanics & Online Contact Stiffness Estimation --- *)
(* Effective Cylindrical Roller-on-Sheet Contact Radius *)
rTmp_Term := (rIn_Roller_Diameter_mm * 0.5 * arX_hat[4]) / ((rIn_Roller_Diameter_mm * 0.5) + arX_hat[4]);
(* Contact Width b = 2 * SQRT(4 * Fz * R_star / (pi * L * E_star)) *)
IF rOut_FT_ActiveNormalForce_N > 50.0 THEN
    rTmp_A := MAX(10.0, rOut_FT_ActiveNormalForce_N);
    rTmp_B := (4.0 * rTmp_A * rTmp_Term) / (3.14159265 * 15.0 * (rMat_YoungModulus_GPa * 1000.0));
    rTmp_ContactArea := 2.0 * SQRT(MAX(0.0001, rTmp_B)) * 15.0; (* Length = 15 mm *)
    rOut_FT_EstimatedStiffness_Nmm := MAX(500.0, MIN(5000.0, (rTmp_A / MAX(0.05, (rTmp_A / 2500.0)))));
    bOut_FT_ContactEstablished := TRUE;
ELSE
    rTmp_ContactArea := 0.0;
    rOut_FT_EstimatedStiffness_Nmm := 1200.0;
    bOut_FT_ContactEstablished := FALSE;
END_IF;

(* --- 2.5 Polyurethane Mastic Extrusion Hydrodynamics & Temperature Viscosity --- *)
(* Cross-WLF Apparent Viscosity Model *)
rTmp_Term := MAX(20.0, MIN(70.0, rIn_Mastic_NozzleTemp_degC));
rTmp_MasticViscosity := 850.0 * EXP(-0.035 * (rTmp_Term - 45.0)); (* Pa*s *)
(* Volumetric Flow Sync: Target Bead Area * Robot Velocity *)
rTmp_MasticBeadSpeed := MAX(0.0, rIn_Robot_TCP_Velocity_mms);
IF bIn_DryRunMode OR (iState_PackML <> cPACKML_EXECUTE) THEN
    rOut_Mastic_DosingFlow_SP_mgs := 0.0;
    rOut_Mastic_PumpRPM_SP := 0.0;
    bOut_Mastic_SnuffValveCmd := FALSE;
ELSE
    rOut_Mastic_DosingFlow_SP_mgs := rMastic_TargetBeadArea_mm2 * rTmp_MasticBeadSpeed * rMastic_Density_gcm3;
    rOut_Mastic_PumpRPM_SP := (rOut_Mastic_DosingFlow_SP_mgs / 1000.0) / (0.12 * rMastic_Density_gcm3) * 60.0;
    bOut_Mastic_SnuffValveCmd := (rTmp_MasticBeadSpeed > 10.0) AND (rIn_Robot_PathProgress_Pct < 98.0);
END_IF;
(* Integrate Delivered Volume *)
IF bOut_Mastic_SnuffValveCmd AND (rIn_Mastic_DispenseFlow_mgs > 1.0) THEN
    rOut_Mastic_CumulativeVolume_cm3 := rOut_Mastic_CumulativeVolume_cm3 + ((rIn_Mastic_DispenseFlow_mgs / (rMastic_Density_gcm3 * 1000.0)) * rDt_s);
END_IF;

(* --- 2.6 Roller Wheel Bearing Friction & Thermal Growth Model --- *)
(* Thermal Expansion of Roller: Delta_R = R0 * alpha * Delta_T *)
rTmp_RollerThermalDrift_mm := (rIn_Roller_Diameter_mm * 0.5) * rRoller_ThermalExpansionCoeff * (arTMR_Voted[6] - 20.0);
(* Bed Fixture Thermal Expansion: Cast Iron foundation thermal drift *)
rTmp_AnvilThermalDrift_mm := 1200.0 * 1.05E-5 * (rIn_Anvil_BedTemp_degC - 20.0);

(* --- 2.7 Map Physical Measurements to State Measurement Vector y[k] --- *)
arX_meas[1] := rOut_FT_ActiveNormalForce_N;                           (* Contact Force Fz [N] *)
arX_meas[2] := rTmp_C;                                                (* Lateral Seam Gap Error [mm] *)
arX_meas[3] := rIn_Laser_EdgeAngle_deg;                              (* Flange Residual Angle [deg] *)
arX_meas[4] := MAX(0.8, rIn_TMR_FlangeHeight_ChA_mm * 0.15);         (* Crease Radius proxy [mm] *)
arX_meas[5] := rIn_Robot_TCP_Velocity_mms;                            (* Tangential Velocity [mm/s] *)
arX_meas[6] := rIn_Mastic_DispenseFlow_mgs;                           (* Mastic Mass Flow [mg/s] *)
arX_meas[7] := arTMR_Voted[6];                                        (* Roller Bearing Temp [deg C] *)
arX_meas[8] := arTMR_Voted[7] * 0.125;                                (* Clamping Hydraulic Reaction [kN] *)

(* --- 2.8 Compute Observer Innovation Error: e_innov = y_meas - C * x_hat --- *)
arX_innov[1] := arX_meas[1] - ((aC_mat[1,1] * arX_hat[1]) + (aC_mat[1,2] * arX_hat[2]) + (aC_mat[1,3] * arX_hat[3]) + (aC_mat[1,4] * arX_hat[4]) + (aC_mat[1,5] * arX_hat[5]) + (aC_mat[1,6] * arX_hat[6]) + (aC_mat[1,7] * arX_hat[7]) + (aC_mat[1,8] * arX_hat[8]));
arX_innov[2] := arX_meas[2] - ((aC_mat[2,1] * arX_hat[1]) + (aC_mat[2,2] * arX_hat[2]) + (aC_mat[2,3] * arX_hat[3]) + (aC_mat[2,4] * arX_hat[4]) + (aC_mat[2,5] * arX_hat[5]) + (aC_mat[2,6] * arX_hat[6]) + (aC_mat[2,7] * arX_hat[7]) + (aC_mat[2,8] * arX_hat[8]));
arX_innov[3] := arX_meas[3] - ((aC_mat[3,1] * arX_hat[1]) + (aC_mat[3,2] * arX_hat[2]) + (aC_mat[3,3] * arX_hat[3]) + (aC_mat[3,4] * arX_hat[4]) + (aC_mat[3,5] * arX_hat[5]) + (aC_mat[3,6] * arX_hat[6]) + (aC_mat[3,7] * arX_hat[7]) + (aC_mat[3,8] * arX_hat[8]));
arX_innov[4] := arX_meas[4] - ((aC_mat[4,1] * arX_hat[1]) + (aC_mat[4,2] * arX_hat[2]) + (aC_mat[4,3] * arX_hat[3]) + (aC_mat[4,4] * arX_hat[4]) + (aC_mat[4,5] * arX_hat[5]) + (aC_mat[4,6] * arX_hat[6]) + (aC_mat[4,7] * arX_hat[7]) + (aC_mat[4,8] * arX_hat[8]));
arX_innov[5] := arX_meas[5] - ((aC_mat[5,1] * arX_hat[1]) + (aC_mat[5,2] * arX_hat[2]) + (aC_mat[5,3] * arX_hat[3]) + (aC_mat[5,4] * arX_hat[4]) + (aC_mat[5,5] * arX_hat[5]) + (aC_mat[5,6] * arX_hat[6]) + (aC_mat[5,7] * arX_hat[7]) + (aC_mat[5,8] * arX_hat[8]));
arX_innov[6] := arX_meas[6] - ((aC_mat[6,1] * arX_hat[1]) + (aC_mat[6,2] * arX_hat[2]) + (aC_mat[6,3] * arX_hat[3]) + (aC_mat[6,4] * arX_hat[4]) + (aC_mat[6,5] * arX_hat[5]) + (aC_mat[6,6] * arX_hat[6]) + (aC_mat[6,7] * arX_hat[7]) + (aC_mat[6,8] * arX_hat[8]));
arX_innov[7] := arX_meas[7] - ((aC_mat[7,1] * arX_hat[1]) + (aC_mat[7,2] * arX_hat[2]) + (aC_mat[7,3] * arX_hat[3]) + (aC_mat[7,4] * arX_hat[4]) + (aC_mat[7,5] * arX_hat[5]) + (aC_mat[7,6] * arX_hat[6]) + (aC_mat[7,7] * arX_hat[7]) + (aC_mat[7,8] * arX_hat[8]));
arX_innov[8] := arX_meas[8] - ((aC_mat[8,1] * arX_hat[1]) + (aC_mat[8,2] * arX_hat[2]) + (aC_mat[8,3] * arX_hat[3]) + (aC_mat[8,4] * arX_hat[4]) + (aC_mat[8,5] * arX_hat[5]) + (aC_mat[8,6] * arX_hat[6]) + (aC_mat[8,7] * arX_hat[7]) + (aC_mat[8,8] * arX_hat[8]));

(* --- 2.9 Unrolled 8x8 Luenberger / Kalman Observer State Propagation --- *)
(* x_hat[k+1] = A * x_hat[k] + B * u[k] + L * e_innov[k] *)
arX_hat_next[1] := ((aA_mat[1,1] * arX_hat[1]) + (aA_mat[1,2] * arX_hat[2]) + (aA_mat[1,3] * arX_hat[3]) + (aA_mat[1,4] * arX_hat[4]) + (aA_mat[1,5] * arX_hat[5]) + (aA_mat[1,6] * arX_hat[6]) + (aA_mat[1,7] * arX_hat[7]) + (aA_mat[1,8] * arX_hat[8])) + ((aB_mat[1,1] * arU_curr[1]) + (aB_mat[1,2] * arU_curr[2]) + (aB_mat[1,3] * arU_curr[3]) + (aB_mat[1,4] * arU_curr[4]) + (aB_mat[1,5] * arU_curr[5]) + (aB_mat[1,6] * arU_curr[6])) + ((aL_obs[1,1] * arX_innov[1]) + (aL_obs[1,2] * arX_innov[2]) + (aL_obs[1,3] * arX_innov[3]) + (aL_obs[1,4] * arX_innov[4]) + (aL_obs[1,5] * arX_innov[5]) + (aL_obs[1,6] * arX_innov[6]) + (aL_obs[1,7] * arX_innov[7]) + (aL_obs[1,8] * arX_innov[8]));
arX_hat_next[2] := ((aA_mat[2,1] * arX_hat[1]) + (aA_mat[2,2] * arX_hat[2]) + (aA_mat[2,3] * arX_hat[3]) + (aA_mat[2,4] * arX_hat[4]) + (aA_mat[2,5] * arX_hat[5]) + (aA_mat[2,6] * arX_hat[6]) + (aA_mat[2,7] * arX_hat[7]) + (aA_mat[2,8] * arX_hat[8])) + ((aB_mat[2,1] * arU_curr[1]) + (aB_mat[2,2] * arU_curr[2]) + (aB_mat[2,3] * arU_curr[3]) + (aB_mat[2,4] * arU_curr[4]) + (aB_mat[2,5] * arU_curr[5]) + (aB_mat[2,6] * arU_curr[6])) + ((aL_obs[2,1] * arX_innov[1]) + (aL_obs[2,2] * arX_innov[2]) + (aL_obs[2,3] * arX_innov[3]) + (aL_obs[2,4] * arX_innov[4]) + (aL_obs[2,5] * arX_innov[5]) + (aL_obs[2,6] * arX_innov[6]) + (aL_obs[2,7] * arX_innov[7]) + (aL_obs[2,8] * arX_innov[8]));
arX_hat_next[3] := ((aA_mat[3,1] * arX_hat[1]) + (aA_mat[3,2] * arX_hat[2]) + (aA_mat[3,3] * arX_hat[3]) + (aA_mat[3,4] * arX_hat[4]) + (aA_mat[3,5] * arX_hat[5]) + (aA_mat[3,6] * arX_hat[6]) + (aA_mat[3,7] * arX_hat[7]) + (aA_mat[3,8] * arX_hat[8])) + ((aB_mat[3,1] * arU_curr[1]) + (aB_mat[3,2] * arU_curr[2]) + (aB_mat[3,3] * arU_curr[3]) + (aB_mat[3,4] * arU_curr[4]) + (aB_mat[3,5] * arU_curr[5]) + (aB_mat[3,6] * arU_curr[6])) + ((aL_obs[3,1] * arX_innov[1]) + (aL_obs[3,2] * arX_innov[2]) + (aL_obs[3,3] * arX_innov[3]) + (aL_obs[3,4] * arX_innov[4]) + (aL_obs[3,5] * arX_innov[5]) + (aL_obs[3,6] * arX_innov[6]) + (aL_obs[3,7] * arX_innov[7]) + (aL_obs[3,8] * arX_innov[8]));
arX_hat_next[4] := ((aA_mat[4,1] * arX_hat[1]) + (aA_mat[4,2] * arX_hat[2]) + (aA_mat[4,3] * arX_hat[3]) + (aA_mat[4,4] * arX_hat[4]) + (aA_mat[4,5] * arX_hat[5]) + (aA_mat[4,6] * arX_hat[6]) + (aA_mat[4,7] * arX_hat[7]) + (aA_mat[4,8] * arX_hat[8])) + ((aB_mat[4,1] * arU_curr[1]) + (aB_mat[4,2] * arU_curr[2]) + (aB_mat[4,3] * arU_curr[3]) + (aB_mat[4,4] * arU_curr[4]) + (aB_mat[4,5] * arU_curr[5]) + (aB_mat[4,6] * arU_curr[6])) + ((aL_obs[4,1] * arX_innov[1]) + (aL_obs[4,2] * arX_innov[2]) + (aL_obs[4,3] * arX_innov[3]) + (aL_obs[4,4] * arX_innov[4]) + (aL_obs[4,5] * arX_innov[5]) + (aL_obs[4,6] * arX_innov[6]) + (aL_obs[4,7] * arX_innov[7]) + (aL_obs[4,8] * arX_innov[8]));
arX_hat_next[5] := ((aA_mat[5,1] * arX_hat[1]) + (aA_mat[5,2] * arX_hat[2]) + (aA_mat[5,3] * arX_hat[3]) + (aA_mat[5,4] * arX_hat[4]) + (aA_mat[5,5] * arX_hat[5]) + (aA_mat[5,6] * arX_hat[6]) + (aA_mat[5,7] * arX_hat[7]) + (aA_mat[5,8] * arX_hat[8])) + ((aB_mat[5,1] * arU_curr[1]) + (aB_mat[5,2] * arU_curr[2]) + (aB_mat[5,3] * arU_curr[3]) + (aB_mat[5,4] * arU_curr[4]) + (aB_mat[5,5] * arU_curr[5]) + (aB_mat[5,6] * arU_curr[6])) + ((aL_obs[5,1] * arX_innov[1]) + (aL_obs[5,2] * arX_innov[2]) + (aL_obs[5,3] * arX_innov[3]) + (aL_obs[5,4] * arX_innov[4]) + (aL_obs[5,5] * arX_innov[5]) + (aL_obs[5,6] * arX_innov[6]) + (aL_obs[5,7] * arX_innov[7]) + (aL_obs[5,8] * arX_innov[8]));
arX_hat_next[6] := ((aA_mat[6,1] * arX_hat[1]) + (aA_mat[6,2] * arX_hat[2]) + (aA_mat[6,3] * arX_hat[3]) + (aA_mat[6,4] * arX_hat[4]) + (aA_mat[6,5] * arX_hat[5]) + (aA_mat[6,6] * arX_hat[6]) + (aA_mat[6,7] * arX_hat[7]) + (aA_mat[6,8] * arX_hat[8])) + ((aB_mat[6,1] * arU_curr[1]) + (aB_mat[6,2] * arU_curr[2]) + (aB_mat[6,3] * arU_curr[3]) + (aB_mat[6,4] * arU_curr[4]) + (aB_mat[6,5] * arU_curr[5]) + (aB_mat[6,6] * arU_curr[6])) + ((aL_obs[6,1] * arX_innov[1]) + (aL_obs[6,2] * arX_innov[2]) + (aL_obs[6,3] * arX_innov[3]) + (aL_obs[6,4] * arX_innov[4]) + (aL_obs[6,5] * arX_innov[5]) + (aL_obs[6,6] * arX_innov[6]) + (aL_obs[6,7] * arX_innov[7]) + (aL_obs[6,8] * arX_innov[8]));
arX_hat_next[7] := ((aA_mat[7,1] * arX_hat[1]) + (aA_mat[7,2] * arX_hat[2]) + (aA_mat[7,3] * arX_hat[3]) + (aA_mat[7,4] * arX_hat[4]) + (aA_mat[7,5] * arX_hat[5]) + (aA_mat[7,6] * arX_hat[6]) + (aA_mat[7,7] * arX_hat[7]) + (aA_mat[7,8] * arX_hat[8])) + ((aB_mat[7,1] * arU_curr[1]) + (aB_mat[7,2] * arU_curr[2]) + (aB_mat[7,3] * arU_curr[3]) + (aB_mat[7,4] * arU_curr[4]) + (aB_mat[7,5] * arU_curr[5]) + (aB_mat[7,6] * arU_curr[6])) + ((aL_obs[7,1] * arX_innov[1]) + (aL_obs[7,2] * arX_innov[2]) + (aL_obs[7,3] * arX_innov[3]) + (aL_obs[7,4] * arX_innov[4]) + (aL_obs[7,5] * arX_innov[5]) + (aL_obs[7,6] * arX_innov[6]) + (aL_obs[7,7] * arX_innov[7]) + (aL_obs[7,8] * arX_innov[8]));
arX_hat_next[8] := ((aA_mat[8,1] * arX_hat[1]) + (aA_mat[8,2] * arX_hat[2]) + (aA_mat[8,3] * arX_hat[3]) + (aA_mat[8,4] * arX_hat[4]) + (aA_mat[8,5] * arX_hat[5]) + (aA_mat[8,6] * arX_hat[6]) + (aA_mat[8,7] * arX_hat[7]) + (aA_mat[8,8] * arX_hat[8])) + ((aB_mat[8,1] * arU_curr[1]) + (aB_mat[8,2] * arU_curr[2]) + (aB_mat[8,3] * arU_curr[3]) + (aB_mat[8,4] * arU_curr[4]) + (aB_mat[8,5] * arU_curr[5]) + (aB_mat[8,6] * arU_curr[6])) + ((aL_obs[8,1] * arX_innov[1]) + (aL_obs[8,2] * arX_innov[2]) + (aL_obs[8,3] * arX_innov[3]) + (aL_obs[8,4] * arX_innov[4]) + (aL_obs[8,5] * arX_innov[5]) + (aL_obs[8,6] * arX_innov[6]) + (aL_obs[8,7] * arX_innov[7]) + (aL_obs[8,8] * arX_innov[8]));

(* Update Observer State Vector for Next Cycle *)
arX_hat[1] := arX_hat_next[1];
arX_hat[2] := arX_hat_next[2];
arX_hat[3] := arX_hat_next[3];
arX_hat[4] := arX_hat_next[4];
arX_hat[5] := arX_hat_next[5];
arX_hat[6] := arX_hat_next[6];
arX_hat[7] := arX_hat_next[7];
arX_hat[8] := arX_hat_next[8];

(* --- 2.10 Estimated Output Vector y_est = C * x_hat + D * u --- *)
arY_est[1] := ((aC_mat[1,1] * arX_hat[1]) + (aC_mat[1,2] * arX_hat[2]) + (aC_mat[1,3] * arX_hat[3]) + (aC_mat[1,4] * arX_hat[4]) + (aC_mat[1,5] * arX_hat[5]) + (aC_mat[1,6] * arX_hat[6]) + (aC_mat[1,7] * arX_hat[7]) + (aC_mat[1,8] * arX_hat[8])) + ((aD_mat[1,1] * arU_curr[1]) + (aD_mat[1,2] * arU_curr[2]) + (aD_mat[1,3] * arU_curr[3]) + (aD_mat[1,4] * arU_curr[4]) + (aD_mat[1,5] * arU_curr[5]) + (aD_mat[1,6] * arU_curr[6]));
arY_est[2] := ((aC_mat[2,1] * arX_hat[1]) + (aC_mat[2,2] * arX_hat[2]) + (aC_mat[2,3] * arX_hat[3]) + (aC_mat[2,4] * arX_hat[4]) + (aC_mat[2,5] * arX_hat[5]) + (aC_mat[2,6] * arX_hat[6]) + (aC_mat[2,7] * arX_hat[7]) + (aC_mat[2,8] * arX_hat[8])) + ((aD_mat[2,1] * arU_curr[1]) + (aD_mat[2,2] * arU_curr[2]) + (aD_mat[2,3] * arU_curr[3]) + (aD_mat[2,4] * arU_curr[4]) + (aD_mat[2,5] * arU_curr[5]) + (aD_mat[2,6] * arU_curr[6]));
arY_est[3] := ((aC_mat[3,1] * arX_hat[1]) + (aC_mat[3,2] * arX_hat[2]) + (aC_mat[3,3] * arX_hat[3]) + (aC_mat[3,4] * arX_hat[4]) + (aC_mat[3,5] * arX_hat[5]) + (aC_mat[3,6] * arX_hat[6]) + (aC_mat[3,7] * arX_hat[7]) + (aC_mat[3,8] * arX_hat[8])) + ((aD_mat[3,1] * arU_curr[1]) + (aD_mat[3,2] * arU_curr[2]) + (aD_mat[3,3] * arU_curr[3]) + (aD_mat[3,4] * arU_curr[4]) + (aD_mat[3,5] * arU_curr[5]) + (aD_mat[3,6] * arU_curr[6]));
arY_est[4] := ((aC_mat[4,1] * arX_hat[1]) + (aC_mat[4,2] * arX_hat[2]) + (aC_mat[4,3] * arX_hat[3]) + (aC_mat[4,4] * arX_hat[4]) + (aC_mat[4,5] * arX_hat[5]) + (aC_mat[4,6] * arX_hat[6]) + (aC_mat[4,7] * arX_hat[7]) + (aC_mat[4,8] * arX_hat[8])) + ((aD_mat[4,1] * arU_curr[1]) + (aD_mat[4,2] * arU_curr[2]) + (aD_mat[4,3] * arU_curr[3]) + (aD_mat[4,4] * arU_curr[4]) + (aD_mat[4,5] * arU_curr[5]) + (aD_mat[4,6] * arU_curr[6]));
arY_est[5] := ((aC_mat[5,1] * arX_hat[1]) + (aC_mat[5,2] * arX_hat[2]) + (aC_mat[5,3] * arX_hat[3]) + (aC_mat[5,4] * arX_hat[4]) + (aC_mat[5,5] * arX_hat[5]) + (aC_mat[5,6] * arX_hat[6]) + (aC_mat[5,7] * arX_hat[7]) + (aC_mat[5,8] * arX_hat[8])) + ((aD_mat[5,1] * arU_curr[1]) + (aD_mat[5,2] * arU_curr[2]) + (aD_mat[5,3] * arU_curr[3]) + (aD_mat[5,4] * arU_curr[4]) + (aD_mat[5,5] * arU_curr[5]) + (aD_mat[5,6] * arU_curr[6]));
arY_est[6] := ((aC_mat[6,1] * arX_hat[1]) + (aC_mat[6,2] * arX_hat[2]) + (aC_mat[6,3] * arX_hat[3]) + (aC_mat[6,4] * arX_hat[4]) + (aC_mat[6,5] * arX_hat[5]) + (aC_mat[6,6] * arX_hat[6]) + (aC_mat[6,7] * arX_hat[7]) + (aC_mat[6,8] * arX_hat[8])) + ((aD_mat[6,1] * arU_curr[1]) + (aD_mat[6,2] * arU_curr[2]) + (aD_mat[6,3] * arU_curr[3]) + (aD_mat[6,4] * arU_curr[4]) + (aD_mat[6,5] * arU_curr[5]) + (aD_mat[6,6] * arU_curr[6]));
arY_est[7] := ((aC_mat[7,1] * arX_hat[1]) + (aC_mat[7,2] * arX_hat[2]) + (aC_mat[7,3] * arX_hat[3]) + (aC_mat[7,4] * arX_hat[4]) + (aC_mat[7,5] * arX_hat[5]) + (aC_mat[7,6] * arX_hat[6]) + (aC_mat[7,7] * arX_hat[7]) + (aC_mat[7,8] * arX_hat[8])) + ((aD_mat[7,1] * arU_curr[1]) + (aD_mat[7,2] * arU_curr[2]) + (aD_mat[7,3] * arU_curr[3]) + (aD_mat[7,4] * arU_curr[4]) + (aD_mat[7,5] * arU_curr[5]) + (aD_mat[7,6] * arU_curr[6]));
arY_est[8] := ((aC_mat[8,1] * arX_hat[1]) + (aC_mat[8,2] * arX_hat[2]) + (aC_mat[8,3] * arX_hat[3]) + (aC_mat[8,4] * arX_hat[4]) + (aC_mat[8,5] * arX_hat[5]) + (aC_mat[8,6] * arX_hat[6]) + (aC_mat[8,7] * arX_hat[7]) + (aC_mat[8,8] * arX_hat[8])) + ((aD_mat[8,1] * arU_curr[1]) + (aD_mat[8,2] * arU_curr[2]) + (aD_mat[8,3] * arU_curr[3]) + (aD_mat[8,4] * arU_curr[4]) + (aD_mat[8,5] * arU_curr[5]) + (aD_mat[8,6] * arU_curr[6]));

(* ============================================================================ *)
(* PHASE 3: RECEDING-HORIZON MPC OPTIMIZATION (N=8 UNROLLED PGD SOLVER)        *)
(* Objective: min Sum_{k=1..8} (e_k^T Q e_k + du_k^T R du_k + Slew) + e_8^T P e_8 *)
(* ============================================================================ *)

(* --- 3.1 Dynamic Setpoint Reference Trajectory Adaptation --- *)
(* Setpoint Selection Based on Closure Recipe & Hemming Pass *)
IF bOut_Hem_Pass1_PreHemActive THEN
    (* Pass 1: Pre-Hem 30 deg Flange Fold *)
    arX_ref[1] := 1400.0;     (* Target Normal Compaction Force Fz [N] *)
    arX_ref[2] := 0.00;       (* Target Lateral Tracking Error [mm] *)
    arX_ref[3] := 30.0;       (* Target Flange Bend Angle [deg] *)
    arX_ref[4] := 2.20;       (* Target Crease Radius [mm] *)
    arX_ref[5] := MAX(150.0, MIN(450.0, 300.0 * (rIn_LineSpeedFeed_Pct * 0.01))); (* Tool Speed [mm/s] *)
    arX_ref[6] := 1450.0;     (* Target Mastic Flow [mg/s] *)
    arX_ref[7] := 38.0;       (* Nominal Roller Wheel Temp [deg C] *)
    arX_ref[8] := 18.0;       (* Anvil Clamping Reaction [kN] *)
    arU_ref[1] := 0.0;        (* Compliance Velocity Offset [mm/s] *)
    arU_ref[2] := 0.0;        (* Lateral Offset [mm] *)
    arU_ref[3] := 1.2;        (* Pre-Hem Tool Pitch Bias [deg] *)
    arU_ref[4] := rIn_LineSpeedFeed_Pct; (* Feedrate Override [%] *)
    arU_ref[5] := 125.0;      (* Mastic Pump RPM *)
    arU_ref[6] := 140.0;      (* Clamping Pressure [bar] *)
ELSIF bOut_Hem_Pass2_InterHemActive THEN
    (* Pass 2: Intermediate 60 deg Flange Fold *)
    arX_ref[1] := 2000.0;     (* Target Normal Compaction Force Fz [N] *)
    arX_ref[2] := 0.00;       (* Target Lateral Tracking Error [mm] *)
    arX_ref[3] := 60.0;       (* Target Flange Bend Angle [deg] *)
    arX_ref[4] := 1.60;       (* Target Crease Radius [mm] *)
    arX_ref[5] := MAX(150.0, MIN(450.0, 280.0 * (rIn_LineSpeedFeed_Pct * 0.01))); (* Tool Speed [mm/s] *)
    arX_ref[6] := 0.0;        (* No mastic dispense in pass 2 *)
    arX_ref[7] := 45.0;       (* Nominal Roller Wheel Temp [deg C] *)
    arX_ref[8] := 20.0;       (* Anvil Clamping Reaction [kN] *)
    arU_ref[1] := 0.0;        (* Compliance Velocity Offset [mm/s] *)
    arU_ref[2] := 0.0;        (* Lateral Offset [mm] *)
    arU_ref[3] := 2.5;        (* Intermediate Tool Pitch Bias [deg] *)
    arU_ref[4] := rIn_LineSpeedFeed_Pct; (* Feedrate Override [%] *)
    arU_ref[5] := 0.0;        (* Mastic Pump Off *)
    arU_ref[6] := 160.0;      (* Clamping Pressure [bar] *)
ELSIF bOut_Hem_Pass3_FinalHemActive THEN
    (* Pass 3: Final Flat Hemming (Flat Compaction) *)
    arX_ref[1] := 2800.0;     (* Target Final Compaction Force Fz [N] *)
    arX_ref[2] := 0.00;       (* Target Lateral Tracking Error [mm] *)
    arX_ref[3] := 0.0;        (* Target Flat Flange Angle [deg] *)
    arX_ref[4] := 1.10;       (* Target Crease Radius [mm] *)
    arX_ref[5] := MAX(120.0, MIN(400.0, 240.0 * (rIn_LineSpeedFeed_Pct * 0.01))); (* Tool Speed [mm/s] *)
    arX_ref[6] := 0.0;        (* No mastic dispense in pass 3 *)
    arX_ref[7] := 52.0;       (* Nominal Roller Wheel Temp [deg C] *)
    arX_ref[8] := 24.0;       (* Anvil Clamping Reaction [kN] *)
    arU_ref[1] := 0.0;        (* Compliance Velocity Offset [mm/s] *)
    arU_ref[2] := 0.0;        (* Lateral Offset [mm] *)
    arU_ref[3] := -0.5;       (* Flat Roller Negative Roll-in Bias [deg] *)
    arU_ref[4] := rIn_LineSpeedFeed_Pct; (* Feedrate Override [%] *)
    arU_ref[5] := 0.0;        (* Mastic Pump Off *)
    arU_ref[6] := 180.0;      (* High Clamping Pressure [bar] *)
ELSE
    (* Standby / Inspection / Handoff References *)
    arX_ref[1] := 0.0;
    arX_ref[2] := 0.0;
    arX_ref[3] := 90.0;
    arX_ref[4] := 1.50;
    arX_ref[5] := 0.0;
    arX_ref[6] := 0.0;
    arX_ref[7] := 25.0;
    arX_ref[8] := 0.0;
    arU_ref[1] := 0.0;
    arU_ref[2] := 0.0;
    arU_ref[3] := 0.0;
    arU_ref[4] := 0.0;
    arU_ref[5] := 0.0;
    arU_ref[6] := 50.0;
END_IF;

(* --- 3.2 Receding-Horizon Warm-Start Shift (u_seq[k] <- u_seq[k+1]) --- *)
aU_seq[1,1] := aU_seq[2,1];
aU_seq[1,2] := aU_seq[2,2];
aU_seq[1,3] := aU_seq[2,3];
aU_seq[1,4] := aU_seq[2,4];
aU_seq[1,5] := aU_seq[2,5];
aU_seq[1,6] := aU_seq[2,6];
aU_seq[2,1] := aU_seq[3,1];
aU_seq[2,2] := aU_seq[3,2];
aU_seq[2,3] := aU_seq[3,3];
aU_seq[2,4] := aU_seq[3,4];
aU_seq[2,5] := aU_seq[3,5];
aU_seq[2,6] := aU_seq[3,6];
aU_seq[3,1] := aU_seq[4,1];
aU_seq[3,2] := aU_seq[4,2];
aU_seq[3,3] := aU_seq[4,3];
aU_seq[3,4] := aU_seq[4,4];
aU_seq[3,5] := aU_seq[4,5];
aU_seq[3,6] := aU_seq[4,6];
aU_seq[4,1] := aU_seq[5,1];
aU_seq[4,2] := aU_seq[5,2];
aU_seq[4,3] := aU_seq[5,3];
aU_seq[4,4] := aU_seq[5,4];
aU_seq[4,5] := aU_seq[5,5];
aU_seq[4,6] := aU_seq[5,6];
aU_seq[5,1] := aU_seq[6,1];
aU_seq[5,2] := aU_seq[6,2];
aU_seq[5,3] := aU_seq[6,3];
aU_seq[5,4] := aU_seq[6,4];
aU_seq[5,5] := aU_seq[6,5];
aU_seq[5,6] := aU_seq[6,6];
aU_seq[6,1] := aU_seq[7,1];
aU_seq[6,2] := aU_seq[7,2];
aU_seq[6,3] := aU_seq[7,3];
aU_seq[6,4] := aU_seq[7,4];
aU_seq[6,5] := aU_seq[7,5];
aU_seq[6,6] := aU_seq[7,6];
aU_seq[7,1] := aU_seq[8,1];
aU_seq[7,2] := aU_seq[8,2];
aU_seq[7,3] := aU_seq[8,3];
aU_seq[7,4] := aU_seq[8,4];
aU_seq[7,5] := aU_seq[8,5];
aU_seq[7,6] := aU_seq[8,6];
aU_seq[8,1] := arU_ref[1];
aU_seq[8,2] := arU_ref[2];
aU_seq[8,3] := arU_ref[3];
aU_seq[8,4] := arU_ref[4];
aU_seq[8,5] := arU_ref[5];
aU_seq[8,6] := arU_ref[6];

IF iState_PackML <> cPACKML_EXECUTE THEN
    (* Hold MPC input sequence anchored to baseline references when not in EXECUTE *)
    aU_seq[1,1] := arU_ref[1];
    aU_seq[1,2] := arU_ref[2];
    aU_seq[1,3] := arU_ref[3];
    aU_seq[1,4] := arU_ref[4];
    aU_seq[1,5] := arU_ref[5];
    aU_seq[1,6] := arU_ref[6];
    aU_seq[2,1] := arU_ref[1];
    aU_seq[2,2] := arU_ref[2];
    aU_seq[2,3] := arU_ref[3];
    aU_seq[2,4] := arU_ref[4];
    aU_seq[2,5] := arU_ref[5];
    aU_seq[2,6] := arU_ref[6];
    aU_seq[3,1] := arU_ref[1];
    aU_seq[3,2] := arU_ref[2];
    aU_seq[3,3] := arU_ref[3];
    aU_seq[3,4] := arU_ref[4];
    aU_seq[3,5] := arU_ref[5];
    aU_seq[3,6] := arU_ref[6];
    aU_seq[4,1] := arU_ref[1];
    aU_seq[4,2] := arU_ref[2];
    aU_seq[4,3] := arU_ref[3];
    aU_seq[4,4] := arU_ref[4];
    aU_seq[4,5] := arU_ref[5];
    aU_seq[4,6] := arU_ref[6];
    aU_seq[5,1] := arU_ref[1];
    aU_seq[5,2] := arU_ref[2];
    aU_seq[5,3] := arU_ref[3];
    aU_seq[5,4] := arU_ref[4];
    aU_seq[5,5] := arU_ref[5];
    aU_seq[5,6] := arU_ref[6];
    aU_seq[6,1] := arU_ref[1];
    aU_seq[6,2] := arU_ref[2];
    aU_seq[6,3] := arU_ref[3];
    aU_seq[6,4] := arU_ref[4];
    aU_seq[6,5] := arU_ref[5];
    aU_seq[6,6] := arU_ref[6];
    aU_seq[7,1] := arU_ref[1];
    aU_seq[7,2] := arU_ref[2];
    aU_seq[7,3] := arU_ref[3];
    aU_seq[7,4] := arU_ref[4];
    aU_seq[7,5] := arU_ref[5];
    aU_seq[7,6] := arU_ref[6];
    aU_seq[8,1] := arU_ref[1];
    aU_seq[8,2] := arU_ref[2];
    aU_seq[8,3] := arU_ref[3];
    aU_seq[8,4] := arU_ref[4];
    aU_seq[8,5] := arU_ref[5];
    aU_seq[8,6] := arU_ref[6];
END_IF;

(* ======================================================================== *)
(* MPC PROJECTED GRADIENT DESCENT PASS #1 (UNROLLED HORIZON N=8)       *)
(* ======================================================================== *)
(* --- Pass 1.A: Explicit Unrolled Forward State Prediction k = 1..8 --- *)
(* Horizon Step k = 1 *)
aX_pred[1,1] := ((aA_mat[1,1] * arX_hat[1]) + (aA_mat[1,2] * arX_hat[2]) + (aA_mat[1,3] * arX_hat[3]) + (aA_mat[1,4] * arX_hat[4]) + (aA_mat[1,5] * arX_hat[5]) + (aA_mat[1,6] * arX_hat[6]) + (aA_mat[1,7] * arX_hat[7]) + (aA_mat[1,8] * arX_hat[8])) + ((aB_mat[1,1] * aU_seq[1,1]) + (aB_mat[1,2] * aU_seq[1,2]) + (aB_mat[1,3] * aU_seq[1,3]) + (aB_mat[1,4] * aU_seq[1,4]) + (aB_mat[1,5] * aU_seq[1,5]) + (aB_mat[1,6] * aU_seq[1,6]));
aX_pred[1,2] := ((aA_mat[2,1] * arX_hat[1]) + (aA_mat[2,2] * arX_hat[2]) + (aA_mat[2,3] * arX_hat[3]) + (aA_mat[2,4] * arX_hat[4]) + (aA_mat[2,5] * arX_hat[5]) + (aA_mat[2,6] * arX_hat[6]) + (aA_mat[2,7] * arX_hat[7]) + (aA_mat[2,8] * arX_hat[8])) + ((aB_mat[2,1] * aU_seq[1,1]) + (aB_mat[2,2] * aU_seq[1,2]) + (aB_mat[2,3] * aU_seq[1,3]) + (aB_mat[2,4] * aU_seq[1,4]) + (aB_mat[2,5] * aU_seq[1,5]) + (aB_mat[2,6] * aU_seq[1,6]));
aX_pred[1,3] := ((aA_mat[3,1] * arX_hat[1]) + (aA_mat[3,2] * arX_hat[2]) + (aA_mat[3,3] * arX_hat[3]) + (aA_mat[3,4] * arX_hat[4]) + (aA_mat[3,5] * arX_hat[5]) + (aA_mat[3,6] * arX_hat[6]) + (aA_mat[3,7] * arX_hat[7]) + (aA_mat[3,8] * arX_hat[8])) + ((aB_mat[3,1] * aU_seq[1,1]) + (aB_mat[3,2] * aU_seq[1,2]) + (aB_mat[3,3] * aU_seq[1,3]) + (aB_mat[3,4] * aU_seq[1,4]) + (aB_mat[3,5] * aU_seq[1,5]) + (aB_mat[3,6] * aU_seq[1,6]));
aX_pred[1,4] := ((aA_mat[4,1] * arX_hat[1]) + (aA_mat[4,2] * arX_hat[2]) + (aA_mat[4,3] * arX_hat[3]) + (aA_mat[4,4] * arX_hat[4]) + (aA_mat[4,5] * arX_hat[5]) + (aA_mat[4,6] * arX_hat[6]) + (aA_mat[4,7] * arX_hat[7]) + (aA_mat[4,8] * arX_hat[8])) + ((aB_mat[4,1] * aU_seq[1,1]) + (aB_mat[4,2] * aU_seq[1,2]) + (aB_mat[4,3] * aU_seq[1,3]) + (aB_mat[4,4] * aU_seq[1,4]) + (aB_mat[4,5] * aU_seq[1,5]) + (aB_mat[4,6] * aU_seq[1,6]));
aX_pred[1,5] := ((aA_mat[5,1] * arX_hat[1]) + (aA_mat[5,2] * arX_hat[2]) + (aA_mat[5,3] * arX_hat[3]) + (aA_mat[5,4] * arX_hat[4]) + (aA_mat[5,5] * arX_hat[5]) + (aA_mat[5,6] * arX_hat[6]) + (aA_mat[5,7] * arX_hat[7]) + (aA_mat[5,8] * arX_hat[8])) + ((aB_mat[5,1] * aU_seq[1,1]) + (aB_mat[5,2] * aU_seq[1,2]) + (aB_mat[5,3] * aU_seq[1,3]) + (aB_mat[5,4] * aU_seq[1,4]) + (aB_mat[5,5] * aU_seq[1,5]) + (aB_mat[5,6] * aU_seq[1,6]));
aX_pred[1,6] := ((aA_mat[6,1] * arX_hat[1]) + (aA_mat[6,2] * arX_hat[2]) + (aA_mat[6,3] * arX_hat[3]) + (aA_mat[6,4] * arX_hat[4]) + (aA_mat[6,5] * arX_hat[5]) + (aA_mat[6,6] * arX_hat[6]) + (aA_mat[6,7] * arX_hat[7]) + (aA_mat[6,8] * arX_hat[8])) + ((aB_mat[6,1] * aU_seq[1,1]) + (aB_mat[6,2] * aU_seq[1,2]) + (aB_mat[6,3] * aU_seq[1,3]) + (aB_mat[6,4] * aU_seq[1,4]) + (aB_mat[6,5] * aU_seq[1,5]) + (aB_mat[6,6] * aU_seq[1,6]));
aX_pred[1,7] := ((aA_mat[7,1] * arX_hat[1]) + (aA_mat[7,2] * arX_hat[2]) + (aA_mat[7,3] * arX_hat[3]) + (aA_mat[7,4] * arX_hat[4]) + (aA_mat[7,5] * arX_hat[5]) + (aA_mat[7,6] * arX_hat[6]) + (aA_mat[7,7] * arX_hat[7]) + (aA_mat[7,8] * arX_hat[8])) + ((aB_mat[7,1] * aU_seq[1,1]) + (aB_mat[7,2] * aU_seq[1,2]) + (aB_mat[7,3] * aU_seq[1,3]) + (aB_mat[7,4] * aU_seq[1,4]) + (aB_mat[7,5] * aU_seq[1,5]) + (aB_mat[7,6] * aU_seq[1,6]));
aX_pred[1,8] := ((aA_mat[8,1] * arX_hat[1]) + (aA_mat[8,2] * arX_hat[2]) + (aA_mat[8,3] * arX_hat[3]) + (aA_mat[8,4] * arX_hat[4]) + (aA_mat[8,5] * arX_hat[5]) + (aA_mat[8,6] * arX_hat[6]) + (aA_mat[8,7] * arX_hat[7]) + (aA_mat[8,8] * arX_hat[8])) + ((aB_mat[8,1] * aU_seq[1,1]) + (aB_mat[8,2] * aU_seq[1,2]) + (aB_mat[8,3] * aU_seq[1,3]) + (aB_mat[8,4] * aU_seq[1,4]) + (aB_mat[8,5] * aU_seq[1,5]) + (aB_mat[8,6] * aU_seq[1,6]));
(* Horizon Step k = 2 *)
aX_pred[2,1] := ((aA_mat[1,1] * aX_pred[1,1]) + (aA_mat[1,2] * aX_pred[1,2]) + (aA_mat[1,3] * aX_pred[1,3]) + (aA_mat[1,4] * aX_pred[1,4]) + (aA_mat[1,5] * aX_pred[1,5]) + (aA_mat[1,6] * aX_pred[1,6]) + (aA_mat[1,7] * aX_pred[1,7]) + (aA_mat[1,8] * aX_pred[1,8])) + ((aB_mat[1,1] * aU_seq[2,1]) + (aB_mat[1,2] * aU_seq[2,2]) + (aB_mat[1,3] * aU_seq[2,3]) + (aB_mat[1,4] * aU_seq[2,4]) + (aB_mat[1,5] * aU_seq[2,5]) + (aB_mat[1,6] * aU_seq[2,6]));
aX_pred[2,2] := ((aA_mat[2,1] * aX_pred[1,1]) + (aA_mat[2,2] * aX_pred[1,2]) + (aA_mat[2,3] * aX_pred[1,3]) + (aA_mat[2,4] * aX_pred[1,4]) + (aA_mat[2,5] * aX_pred[1,5]) + (aA_mat[2,6] * aX_pred[1,6]) + (aA_mat[2,7] * aX_pred[1,7]) + (aA_mat[2,8] * aX_pred[1,8])) + ((aB_mat[2,1] * aU_seq[2,1]) + (aB_mat[2,2] * aU_seq[2,2]) + (aB_mat[2,3] * aU_seq[2,3]) + (aB_mat[2,4] * aU_seq[2,4]) + (aB_mat[2,5] * aU_seq[2,5]) + (aB_mat[2,6] * aU_seq[2,6]));
aX_pred[2,3] := ((aA_mat[3,1] * aX_pred[1,1]) + (aA_mat[3,2] * aX_pred[1,2]) + (aA_mat[3,3] * aX_pred[1,3]) + (aA_mat[3,4] * aX_pred[1,4]) + (aA_mat[3,5] * aX_pred[1,5]) + (aA_mat[3,6] * aX_pred[1,6]) + (aA_mat[3,7] * aX_pred[1,7]) + (aA_mat[3,8] * aX_pred[1,8])) + ((aB_mat[3,1] * aU_seq[2,1]) + (aB_mat[3,2] * aU_seq[2,2]) + (aB_mat[3,3] * aU_seq[2,3]) + (aB_mat[3,4] * aU_seq[2,4]) + (aB_mat[3,5] * aU_seq[2,5]) + (aB_mat[3,6] * aU_seq[2,6]));
aX_pred[2,4] := ((aA_mat[4,1] * aX_pred[1,1]) + (aA_mat[4,2] * aX_pred[1,2]) + (aA_mat[4,3] * aX_pred[1,3]) + (aA_mat[4,4] * aX_pred[1,4]) + (aA_mat[4,5] * aX_pred[1,5]) + (aA_mat[4,6] * aX_pred[1,6]) + (aA_mat[4,7] * aX_pred[1,7]) + (aA_mat[4,8] * aX_pred[1,8])) + ((aB_mat[4,1] * aU_seq[2,1]) + (aB_mat[4,2] * aU_seq[2,2]) + (aB_mat[4,3] * aU_seq[2,3]) + (aB_mat[4,4] * aU_seq[2,4]) + (aB_mat[4,5] * aU_seq[2,5]) + (aB_mat[4,6] * aU_seq[2,6]));
aX_pred[2,5] := ((aA_mat[5,1] * aX_pred[1,1]) + (aA_mat[5,2] * aX_pred[1,2]) + (aA_mat[5,3] * aX_pred[1,3]) + (aA_mat[5,4] * aX_pred[1,4]) + (aA_mat[5,5] * aX_pred[1,5]) + (aA_mat[5,6] * aX_pred[1,6]) + (aA_mat[5,7] * aX_pred[1,7]) + (aA_mat[5,8] * aX_pred[1,8])) + ((aB_mat[5,1] * aU_seq[2,1]) + (aB_mat[5,2] * aU_seq[2,2]) + (aB_mat[5,3] * aU_seq[2,3]) + (aB_mat[5,4] * aU_seq[2,4]) + (aB_mat[5,5] * aU_seq[2,5]) + (aB_mat[5,6] * aU_seq[2,6]));
aX_pred[2,6] := ((aA_mat[6,1] * aX_pred[1,1]) + (aA_mat[6,2] * aX_pred[1,2]) + (aA_mat[6,3] * aX_pred[1,3]) + (aA_mat[6,4] * aX_pred[1,4]) + (aA_mat[6,5] * aX_pred[1,5]) + (aA_mat[6,6] * aX_pred[1,6]) + (aA_mat[6,7] * aX_pred[1,7]) + (aA_mat[6,8] * aX_pred[1,8])) + ((aB_mat[6,1] * aU_seq[2,1]) + (aB_mat[6,2] * aU_seq[2,2]) + (aB_mat[6,3] * aU_seq[2,3]) + (aB_mat[6,4] * aU_seq[2,4]) + (aB_mat[6,5] * aU_seq[2,5]) + (aB_mat[6,6] * aU_seq[2,6]));
aX_pred[2,7] := ((aA_mat[7,1] * aX_pred[1,1]) + (aA_mat[7,2] * aX_pred[1,2]) + (aA_mat[7,3] * aX_pred[1,3]) + (aA_mat[7,4] * aX_pred[1,4]) + (aA_mat[7,5] * aX_pred[1,5]) + (aA_mat[7,6] * aX_pred[1,6]) + (aA_mat[7,7] * aX_pred[1,7]) + (aA_mat[7,8] * aX_pred[1,8])) + ((aB_mat[7,1] * aU_seq[2,1]) + (aB_mat[7,2] * aU_seq[2,2]) + (aB_mat[7,3] * aU_seq[2,3]) + (aB_mat[7,4] * aU_seq[2,4]) + (aB_mat[7,5] * aU_seq[2,5]) + (aB_mat[7,6] * aU_seq[2,6]));
aX_pred[2,8] := ((aA_mat[8,1] * aX_pred[1,1]) + (aA_mat[8,2] * aX_pred[1,2]) + (aA_mat[8,3] * aX_pred[1,3]) + (aA_mat[8,4] * aX_pred[1,4]) + (aA_mat[8,5] * aX_pred[1,5]) + (aA_mat[8,6] * aX_pred[1,6]) + (aA_mat[8,7] * aX_pred[1,7]) + (aA_mat[8,8] * aX_pred[1,8])) + ((aB_mat[8,1] * aU_seq[2,1]) + (aB_mat[8,2] * aU_seq[2,2]) + (aB_mat[8,3] * aU_seq[2,3]) + (aB_mat[8,4] * aU_seq[2,4]) + (aB_mat[8,5] * aU_seq[2,5]) + (aB_mat[8,6] * aU_seq[2,6]));
(* Horizon Step k = 3 *)
aX_pred[3,1] := ((aA_mat[1,1] * aX_pred[2,1]) + (aA_mat[1,2] * aX_pred[2,2]) + (aA_mat[1,3] * aX_pred[2,3]) + (aA_mat[1,4] * aX_pred[2,4]) + (aA_mat[1,5] * aX_pred[2,5]) + (aA_mat[1,6] * aX_pred[2,6]) + (aA_mat[1,7] * aX_pred[2,7]) + (aA_mat[1,8] * aX_pred[2,8])) + ((aB_mat[1,1] * aU_seq[3,1]) + (aB_mat[1,2] * aU_seq[3,2]) + (aB_mat[1,3] * aU_seq[3,3]) + (aB_mat[1,4] * aU_seq[3,4]) + (aB_mat[1,5] * aU_seq[3,5]) + (aB_mat[1,6] * aU_seq[3,6]));
aX_pred[3,2] := ((aA_mat[2,1] * aX_pred[2,1]) + (aA_mat[2,2] * aX_pred[2,2]) + (aA_mat[2,3] * aX_pred[2,3]) + (aA_mat[2,4] * aX_pred[2,4]) + (aA_mat[2,5] * aX_pred[2,5]) + (aA_mat[2,6] * aX_pred[2,6]) + (aA_mat[2,7] * aX_pred[2,7]) + (aA_mat[2,8] * aX_pred[2,8])) + ((aB_mat[2,1] * aU_seq[3,1]) + (aB_mat[2,2] * aU_seq[3,2]) + (aB_mat[2,3] * aU_seq[3,3]) + (aB_mat[2,4] * aU_seq[3,4]) + (aB_mat[2,5] * aU_seq[3,5]) + (aB_mat[2,6] * aU_seq[3,6]));
aX_pred[3,3] := ((aA_mat[3,1] * aX_pred[2,1]) + (aA_mat[3,2] * aX_pred[2,2]) + (aA_mat[3,3] * aX_pred[2,3]) + (aA_mat[3,4] * aX_pred[2,4]) + (aA_mat[3,5] * aX_pred[2,5]) + (aA_mat[3,6] * aX_pred[2,6]) + (aA_mat[3,7] * aX_pred[2,7]) + (aA_mat[3,8] * aX_pred[2,8])) + ((aB_mat[3,1] * aU_seq[3,1]) + (aB_mat[3,2] * aU_seq[3,2]) + (aB_mat[3,3] * aU_seq[3,3]) + (aB_mat[3,4] * aU_seq[3,4]) + (aB_mat[3,5] * aU_seq[3,5]) + (aB_mat[3,6] * aU_seq[3,6]));
aX_pred[3,4] := ((aA_mat[4,1] * aX_pred[2,1]) + (aA_mat[4,2] * aX_pred[2,2]) + (aA_mat[4,3] * aX_pred[2,3]) + (aA_mat[4,4] * aX_pred[2,4]) + (aA_mat[4,5] * aX_pred[2,5]) + (aA_mat[4,6] * aX_pred[2,6]) + (aA_mat[4,7] * aX_pred[2,7]) + (aA_mat[4,8] * aX_pred[2,8])) + ((aB_mat[4,1] * aU_seq[3,1]) + (aB_mat[4,2] * aU_seq[3,2]) + (aB_mat[4,3] * aU_seq[3,3]) + (aB_mat[4,4] * aU_seq[3,4]) + (aB_mat[4,5] * aU_seq[3,5]) + (aB_mat[4,6] * aU_seq[3,6]));
aX_pred[3,5] := ((aA_mat[5,1] * aX_pred[2,1]) + (aA_mat[5,2] * aX_pred[2,2]) + (aA_mat[5,3] * aX_pred[2,3]) + (aA_mat[5,4] * aX_pred[2,4]) + (aA_mat[5,5] * aX_pred[2,5]) + (aA_mat[5,6] * aX_pred[2,6]) + (aA_mat[5,7] * aX_pred[2,7]) + (aA_mat[5,8] * aX_pred[2,8])) + ((aB_mat[5,1] * aU_seq[3,1]) + (aB_mat[5,2] * aU_seq[3,2]) + (aB_mat[5,3] * aU_seq[3,3]) + (aB_mat[5,4] * aU_seq[3,4]) + (aB_mat[5,5] * aU_seq[3,5]) + (aB_mat[5,6] * aU_seq[3,6]));
aX_pred[3,6] := ((aA_mat[6,1] * aX_pred[2,1]) + (aA_mat[6,2] * aX_pred[2,2]) + (aA_mat[6,3] * aX_pred[2,3]) + (aA_mat[6,4] * aX_pred[2,4]) + (aA_mat[6,5] * aX_pred[2,5]) + (aA_mat[6,6] * aX_pred[2,6]) + (aA_mat[6,7] * aX_pred[2,7]) + (aA_mat[6,8] * aX_pred[2,8])) + ((aB_mat[6,1] * aU_seq[3,1]) + (aB_mat[6,2] * aU_seq[3,2]) + (aB_mat[6,3] * aU_seq[3,3]) + (aB_mat[6,4] * aU_seq[3,4]) + (aB_mat[6,5] * aU_seq[3,5]) + (aB_mat[6,6] * aU_seq[3,6]));
aX_pred[3,7] := ((aA_mat[7,1] * aX_pred[2,1]) + (aA_mat[7,2] * aX_pred[2,2]) + (aA_mat[7,3] * aX_pred[2,3]) + (aA_mat[7,4] * aX_pred[2,4]) + (aA_mat[7,5] * aX_pred[2,5]) + (aA_mat[7,6] * aX_pred[2,6]) + (aA_mat[7,7] * aX_pred[2,7]) + (aA_mat[7,8] * aX_pred[2,8])) + ((aB_mat[7,1] * aU_seq[3,1]) + (aB_mat[7,2] * aU_seq[3,2]) + (aB_mat[7,3] * aU_seq[3,3]) + (aB_mat[7,4] * aU_seq[3,4]) + (aB_mat[7,5] * aU_seq[3,5]) + (aB_mat[7,6] * aU_seq[3,6]));
aX_pred[3,8] := ((aA_mat[8,1] * aX_pred[2,1]) + (aA_mat[8,2] * aX_pred[2,2]) + (aA_mat[8,3] * aX_pred[2,3]) + (aA_mat[8,4] * aX_pred[2,4]) + (aA_mat[8,5] * aX_pred[2,5]) + (aA_mat[8,6] * aX_pred[2,6]) + (aA_mat[8,7] * aX_pred[2,7]) + (aA_mat[8,8] * aX_pred[2,8])) + ((aB_mat[8,1] * aU_seq[3,1]) + (aB_mat[8,2] * aU_seq[3,2]) + (aB_mat[8,3] * aU_seq[3,3]) + (aB_mat[8,4] * aU_seq[3,4]) + (aB_mat[8,5] * aU_seq[3,5]) + (aB_mat[8,6] * aU_seq[3,6]));
(* Horizon Step k = 4 *)
aX_pred[4,1] := ((aA_mat[1,1] * aX_pred[3,1]) + (aA_mat[1,2] * aX_pred[3,2]) + (aA_mat[1,3] * aX_pred[3,3]) + (aA_mat[1,4] * aX_pred[3,4]) + (aA_mat[1,5] * aX_pred[3,5]) + (aA_mat[1,6] * aX_pred[3,6]) + (aA_mat[1,7] * aX_pred[3,7]) + (aA_mat[1,8] * aX_pred[3,8])) + ((aB_mat[1,1] * aU_seq[4,1]) + (aB_mat[1,2] * aU_seq[4,2]) + (aB_mat[1,3] * aU_seq[4,3]) + (aB_mat[1,4] * aU_seq[4,4]) + (aB_mat[1,5] * aU_seq[4,5]) + (aB_mat[1,6] * aU_seq[4,6]));
aX_pred[4,2] := ((aA_mat[2,1] * aX_pred[3,1]) + (aA_mat[2,2] * aX_pred[3,2]) + (aA_mat[2,3] * aX_pred[3,3]) + (aA_mat[2,4] * aX_pred[3,4]) + (aA_mat[2,5] * aX_pred[3,5]) + (aA_mat[2,6] * aX_pred[3,6]) + (aA_mat[2,7] * aX_pred[3,7]) + (aA_mat[2,8] * aX_pred[3,8])) + ((aB_mat[2,1] * aU_seq[4,1]) + (aB_mat[2,2] * aU_seq[4,2]) + (aB_mat[2,3] * aU_seq[4,3]) + (aB_mat[2,4] * aU_seq[4,4]) + (aB_mat[2,5] * aU_seq[4,5]) + (aB_mat[2,6] * aU_seq[4,6]));
aX_pred[4,3] := ((aA_mat[3,1] * aX_pred[3,1]) + (aA_mat[3,2] * aX_pred[3,2]) + (aA_mat[3,3] * aX_pred[3,3]) + (aA_mat[3,4] * aX_pred[3,4]) + (aA_mat[3,5] * aX_pred[3,5]) + (aA_mat[3,6] * aX_pred[3,6]) + (aA_mat[3,7] * aX_pred[3,7]) + (aA_mat[3,8] * aX_pred[3,8])) + ((aB_mat[3,1] * aU_seq[4,1]) + (aB_mat[3,2] * aU_seq[4,2]) + (aB_mat[3,3] * aU_seq[4,3]) + (aB_mat[3,4] * aU_seq[4,4]) + (aB_mat[3,5] * aU_seq[4,5]) + (aB_mat[3,6] * aU_seq[4,6]));
aX_pred[4,4] := ((aA_mat[4,1] * aX_pred[3,1]) + (aA_mat[4,2] * aX_pred[3,2]) + (aA_mat[4,3] * aX_pred[3,3]) + (aA_mat[4,4] * aX_pred[3,4]) + (aA_mat[4,5] * aX_pred[3,5]) + (aA_mat[4,6] * aX_pred[3,6]) + (aA_mat[4,7] * aX_pred[3,7]) + (aA_mat[4,8] * aX_pred[3,8])) + ((aB_mat[4,1] * aU_seq[4,1]) + (aB_mat[4,2] * aU_seq[4,2]) + (aB_mat[4,3] * aU_seq[4,3]) + (aB_mat[4,4] * aU_seq[4,4]) + (aB_mat[4,5] * aU_seq[4,5]) + (aB_mat[4,6] * aU_seq[4,6]));
aX_pred[4,5] := ((aA_mat[5,1] * aX_pred[3,1]) + (aA_mat[5,2] * aX_pred[3,2]) + (aA_mat[5,3] * aX_pred[3,3]) + (aA_mat[5,4] * aX_pred[3,4]) + (aA_mat[5,5] * aX_pred[3,5]) + (aA_mat[5,6] * aX_pred[3,6]) + (aA_mat[5,7] * aX_pred[3,7]) + (aA_mat[5,8] * aX_pred[3,8])) + ((aB_mat[5,1] * aU_seq[4,1]) + (aB_mat[5,2] * aU_seq[4,2]) + (aB_mat[5,3] * aU_seq[4,3]) + (aB_mat[5,4] * aU_seq[4,4]) + (aB_mat[5,5] * aU_seq[4,5]) + (aB_mat[5,6] * aU_seq[4,6]));
aX_pred[4,6] := ((aA_mat[6,1] * aX_pred[3,1]) + (aA_mat[6,2] * aX_pred[3,2]) + (aA_mat[6,3] * aX_pred[3,3]) + (aA_mat[6,4] * aX_pred[3,4]) + (aA_mat[6,5] * aX_pred[3,5]) + (aA_mat[6,6] * aX_pred[3,6]) + (aA_mat[6,7] * aX_pred[3,7]) + (aA_mat[6,8] * aX_pred[3,8])) + ((aB_mat[6,1] * aU_seq[4,1]) + (aB_mat[6,2] * aU_seq[4,2]) + (aB_mat[6,3] * aU_seq[4,3]) + (aB_mat[6,4] * aU_seq[4,4]) + (aB_mat[6,5] * aU_seq[4,5]) + (aB_mat[6,6] * aU_seq[4,6]));
aX_pred[4,7] := ((aA_mat[7,1] * aX_pred[3,1]) + (aA_mat[7,2] * aX_pred[3,2]) + (aA_mat[7,3] * aX_pred[3,3]) + (aA_mat[7,4] * aX_pred[3,4]) + (aA_mat[7,5] * aX_pred[3,5]) + (aA_mat[7,6] * aX_pred[3,6]) + (aA_mat[7,7] * aX_pred[3,7]) + (aA_mat[7,8] * aX_pred[3,8])) + ((aB_mat[7,1] * aU_seq[4,1]) + (aB_mat[7,2] * aU_seq[4,2]) + (aB_mat[7,3] * aU_seq[4,3]) + (aB_mat[7,4] * aU_seq[4,4]) + (aB_mat[7,5] * aU_seq[4,5]) + (aB_mat[7,6] * aU_seq[4,6]));
aX_pred[4,8] := ((aA_mat[8,1] * aX_pred[3,1]) + (aA_mat[8,2] * aX_pred[3,2]) + (aA_mat[8,3] * aX_pred[3,3]) + (aA_mat[8,4] * aX_pred[3,4]) + (aA_mat[8,5] * aX_pred[3,5]) + (aA_mat[8,6] * aX_pred[3,6]) + (aA_mat[8,7] * aX_pred[3,7]) + (aA_mat[8,8] * aX_pred[3,8])) + ((aB_mat[8,1] * aU_seq[4,1]) + (aB_mat[8,2] * aU_seq[4,2]) + (aB_mat[8,3] * aU_seq[4,3]) + (aB_mat[8,4] * aU_seq[4,4]) + (aB_mat[8,5] * aU_seq[4,5]) + (aB_mat[8,6] * aU_seq[4,6]));
(* Horizon Step k = 5 *)
aX_pred[5,1] := ((aA_mat[1,1] * aX_pred[4,1]) + (aA_mat[1,2] * aX_pred[4,2]) + (aA_mat[1,3] * aX_pred[4,3]) + (aA_mat[1,4] * aX_pred[4,4]) + (aA_mat[1,5] * aX_pred[4,5]) + (aA_mat[1,6] * aX_pred[4,6]) + (aA_mat[1,7] * aX_pred[4,7]) + (aA_mat[1,8] * aX_pred[4,8])) + ((aB_mat[1,1] * aU_seq[5,1]) + (aB_mat[1,2] * aU_seq[5,2]) + (aB_mat[1,3] * aU_seq[5,3]) + (aB_mat[1,4] * aU_seq[5,4]) + (aB_mat[1,5] * aU_seq[5,5]) + (aB_mat[1,6] * aU_seq[5,6]));
aX_pred[5,2] := ((aA_mat[2,1] * aX_pred[4,1]) + (aA_mat[2,2] * aX_pred[4,2]) + (aA_mat[2,3] * aX_pred[4,3]) + (aA_mat[2,4] * aX_pred[4,4]) + (aA_mat[2,5] * aX_pred[4,5]) + (aA_mat[2,6] * aX_pred[4,6]) + (aA_mat[2,7] * aX_pred[4,7]) + (aA_mat[2,8] * aX_pred[4,8])) + ((aB_mat[2,1] * aU_seq[5,1]) + (aB_mat[2,2] * aU_seq[5,2]) + (aB_mat[2,3] * aU_seq[5,3]) + (aB_mat[2,4] * aU_seq[5,4]) + (aB_mat[2,5] * aU_seq[5,5]) + (aB_mat[2,6] * aU_seq[5,6]));
aX_pred[5,3] := ((aA_mat[3,1] * aX_pred[4,1]) + (aA_mat[3,2] * aX_pred[4,2]) + (aA_mat[3,3] * aX_pred[4,3]) + (aA_mat[3,4] * aX_pred[4,4]) + (aA_mat[3,5] * aX_pred[4,5]) + (aA_mat[3,6] * aX_pred[4,6]) + (aA_mat[3,7] * aX_pred[4,7]) + (aA_mat[3,8] * aX_pred[4,8])) + ((aB_mat[3,1] * aU_seq[5,1]) + (aB_mat[3,2] * aU_seq[5,2]) + (aB_mat[3,3] * aU_seq[5,3]) + (aB_mat[3,4] * aU_seq[5,4]) + (aB_mat[3,5] * aU_seq[5,5]) + (aB_mat[3,6] * aU_seq[5,6]));
aX_pred[5,4] := ((aA_mat[4,1] * aX_pred[4,1]) + (aA_mat[4,2] * aX_pred[4,2]) + (aA_mat[4,3] * aX_pred[4,3]) + (aA_mat[4,4] * aX_pred[4,4]) + (aA_mat[4,5] * aX_pred[4,5]) + (aA_mat[4,6] * aX_pred[4,6]) + (aA_mat[4,7] * aX_pred[4,7]) + (aA_mat[4,8] * aX_pred[4,8])) + ((aB_mat[4,1] * aU_seq[5,1]) + (aB_mat[4,2] * aU_seq[5,2]) + (aB_mat[4,3] * aU_seq[5,3]) + (aB_mat[4,4] * aU_seq[5,4]) + (aB_mat[4,5] * aU_seq[5,5]) + (aB_mat[4,6] * aU_seq[5,6]));
aX_pred[5,5] := ((aA_mat[5,1] * aX_pred[4,1]) + (aA_mat[5,2] * aX_pred[4,2]) + (aA_mat[5,3] * aX_pred[4,3]) + (aA_mat[5,4] * aX_pred[4,4]) + (aA_mat[5,5] * aX_pred[4,5]) + (aA_mat[5,6] * aX_pred[4,6]) + (aA_mat[5,7] * aX_pred[4,7]) + (aA_mat[5,8] * aX_pred[4,8])) + ((aB_mat[5,1] * aU_seq[5,1]) + (aB_mat[5,2] * aU_seq[5,2]) + (aB_mat[5,3] * aU_seq[5,3]) + (aB_mat[5,4] * aU_seq[5,4]) + (aB_mat[5,5] * aU_seq[5,5]) + (aB_mat[5,6] * aU_seq[5,6]));
aX_pred[5,6] := ((aA_mat[6,1] * aX_pred[4,1]) + (aA_mat[6,2] * aX_pred[4,2]) + (aA_mat[6,3] * aX_pred[4,3]) + (aA_mat[6,4] * aX_pred[4,4]) + (aA_mat[6,5] * aX_pred[4,5]) + (aA_mat[6,6] * aX_pred[4,6]) + (aA_mat[6,7] * aX_pred[4,7]) + (aA_mat[6,8] * aX_pred[4,8])) + ((aB_mat[6,1] * aU_seq[5,1]) + (aB_mat[6,2] * aU_seq[5,2]) + (aB_mat[6,3] * aU_seq[5,3]) + (aB_mat[6,4] * aU_seq[5,4]) + (aB_mat[6,5] * aU_seq[5,5]) + (aB_mat[6,6] * aU_seq[5,6]));
aX_pred[5,7] := ((aA_mat[7,1] * aX_pred[4,1]) + (aA_mat[7,2] * aX_pred[4,2]) + (aA_mat[7,3] * aX_pred[4,3]) + (aA_mat[7,4] * aX_pred[4,4]) + (aA_mat[7,5] * aX_pred[4,5]) + (aA_mat[7,6] * aX_pred[4,6]) + (aA_mat[7,7] * aX_pred[4,7]) + (aA_mat[7,8] * aX_pred[4,8])) + ((aB_mat[7,1] * aU_seq[5,1]) + (aB_mat[7,2] * aU_seq[5,2]) + (aB_mat[7,3] * aU_seq[5,3]) + (aB_mat[7,4] * aU_seq[5,4]) + (aB_mat[7,5] * aU_seq[5,5]) + (aB_mat[7,6] * aU_seq[5,6]));
aX_pred[5,8] := ((aA_mat[8,1] * aX_pred[4,1]) + (aA_mat[8,2] * aX_pred[4,2]) + (aA_mat[8,3] * aX_pred[4,3]) + (aA_mat[8,4] * aX_pred[4,4]) + (aA_mat[8,5] * aX_pred[4,5]) + (aA_mat[8,6] * aX_pred[4,6]) + (aA_mat[8,7] * aX_pred[4,7]) + (aA_mat[8,8] * aX_pred[4,8])) + ((aB_mat[8,1] * aU_seq[5,1]) + (aB_mat[8,2] * aU_seq[5,2]) + (aB_mat[8,3] * aU_seq[5,3]) + (aB_mat[8,4] * aU_seq[5,4]) + (aB_mat[8,5] * aU_seq[5,5]) + (aB_mat[8,6] * aU_seq[5,6]));
(* Horizon Step k = 6 *)
aX_pred[6,1] := ((aA_mat[1,1] * aX_pred[5,1]) + (aA_mat[1,2] * aX_pred[5,2]) + (aA_mat[1,3] * aX_pred[5,3]) + (aA_mat[1,4] * aX_pred[5,4]) + (aA_mat[1,5] * aX_pred[5,5]) + (aA_mat[1,6] * aX_pred[5,6]) + (aA_mat[1,7] * aX_pred[5,7]) + (aA_mat[1,8] * aX_pred[5,8])) + ((aB_mat[1,1] * aU_seq[6,1]) + (aB_mat[1,2] * aU_seq[6,2]) + (aB_mat[1,3] * aU_seq[6,3]) + (aB_mat[1,4] * aU_seq[6,4]) + (aB_mat[1,5] * aU_seq[6,5]) + (aB_mat[1,6] * aU_seq[6,6]));
aX_pred[6,2] := ((aA_mat[2,1] * aX_pred[5,1]) + (aA_mat[2,2] * aX_pred[5,2]) + (aA_mat[2,3] * aX_pred[5,3]) + (aA_mat[2,4] * aX_pred[5,4]) + (aA_mat[2,5] * aX_pred[5,5]) + (aA_mat[2,6] * aX_pred[5,6]) + (aA_mat[2,7] * aX_pred[5,7]) + (aA_mat[2,8] * aX_pred[5,8])) + ((aB_mat[2,1] * aU_seq[6,1]) + (aB_mat[2,2] * aU_seq[6,2]) + (aB_mat[2,3] * aU_seq[6,3]) + (aB_mat[2,4] * aU_seq[6,4]) + (aB_mat[2,5] * aU_seq[6,5]) + (aB_mat[2,6] * aU_seq[6,6]));
aX_pred[6,3] := ((aA_mat[3,1] * aX_pred[5,1]) + (aA_mat[3,2] * aX_pred[5,2]) + (aA_mat[3,3] * aX_pred[5,3]) + (aA_mat[3,4] * aX_pred[5,4]) + (aA_mat[3,5] * aX_pred[5,5]) + (aA_mat[3,6] * aX_pred[5,6]) + (aA_mat[3,7] * aX_pred[5,7]) + (aA_mat[3,8] * aX_pred[5,8])) + ((aB_mat[3,1] * aU_seq[6,1]) + (aB_mat[3,2] * aU_seq[6,2]) + (aB_mat[3,3] * aU_seq[6,3]) + (aB_mat[3,4] * aU_seq[6,4]) + (aB_mat[3,5] * aU_seq[6,5]) + (aB_mat[3,6] * aU_seq[6,6]));
aX_pred[6,4] := ((aA_mat[4,1] * aX_pred[5,1]) + (aA_mat[4,2] * aX_pred[5,2]) + (aA_mat[4,3] * aX_pred[5,3]) + (aA_mat[4,4] * aX_pred[5,4]) + (aA_mat[4,5] * aX_pred[5,5]) + (aA_mat[4,6] * aX_pred[5,6]) + (aA_mat[4,7] * aX_pred[5,7]) + (aA_mat[4,8] * aX_pred[5,8])) + ((aB_mat[4,1] * aU_seq[6,1]) + (aB_mat[4,2] * aU_seq[6,2]) + (aB_mat[4,3] * aU_seq[6,3]) + (aB_mat[4,4] * aU_seq[6,4]) + (aB_mat[4,5] * aU_seq[6,5]) + (aB_mat[4,6] * aU_seq[6,6]));
aX_pred[6,5] := ((aA_mat[5,1] * aX_pred[5,1]) + (aA_mat[5,2] * aX_pred[5,2]) + (aA_mat[5,3] * aX_pred[5,3]) + (aA_mat[5,4] * aX_pred[5,4]) + (aA_mat[5,5] * aX_pred[5,5]) + (aA_mat[5,6] * aX_pred[5,6]) + (aA_mat[5,7] * aX_pred[5,7]) + (aA_mat[5,8] * aX_pred[5,8])) + ((aB_mat[5,1] * aU_seq[6,1]) + (aB_mat[5,2] * aU_seq[6,2]) + (aB_mat[5,3] * aU_seq[6,3]) + (aB_mat[5,4] * aU_seq[6,4]) + (aB_mat[5,5] * aU_seq[6,5]) + (aB_mat[5,6] * aU_seq[6,6]));
aX_pred[6,6] := ((aA_mat[6,1] * aX_pred[5,1]) + (aA_mat[6,2] * aX_pred[5,2]) + (aA_mat[6,3] * aX_pred[5,3]) + (aA_mat[6,4] * aX_pred[5,4]) + (aA_mat[6,5] * aX_pred[5,5]) + (aA_mat[6,6] * aX_pred[5,6]) + (aA_mat[6,7] * aX_pred[5,7]) + (aA_mat[6,8] * aX_pred[5,8])) + ((aB_mat[6,1] * aU_seq[6,1]) + (aB_mat[6,2] * aU_seq[6,2]) + (aB_mat[6,3] * aU_seq[6,3]) + (aB_mat[6,4] * aU_seq[6,4]) + (aB_mat[6,5] * aU_seq[6,5]) + (aB_mat[6,6] * aU_seq[6,6]));
aX_pred[6,7] := ((aA_mat[7,1] * aX_pred[5,1]) + (aA_mat[7,2] * aX_pred[5,2]) + (aA_mat[7,3] * aX_pred[5,3]) + (aA_mat[7,4] * aX_pred[5,4]) + (aA_mat[7,5] * aX_pred[5,5]) + (aA_mat[7,6] * aX_pred[5,6]) + (aA_mat[7,7] * aX_pred[5,7]) + (aA_mat[7,8] * aX_pred[5,8])) + ((aB_mat[7,1] * aU_seq[6,1]) + (aB_mat[7,2] * aU_seq[6,2]) + (aB_mat[7,3] * aU_seq[6,3]) + (aB_mat[7,4] * aU_seq[6,4]) + (aB_mat[7,5] * aU_seq[6,5]) + (aB_mat[7,6] * aU_seq[6,6]));
aX_pred[6,8] := ((aA_mat[8,1] * aX_pred[5,1]) + (aA_mat[8,2] * aX_pred[5,2]) + (aA_mat[8,3] * aX_pred[5,3]) + (aA_mat[8,4] * aX_pred[5,4]) + (aA_mat[8,5] * aX_pred[5,5]) + (aA_mat[8,6] * aX_pred[5,6]) + (aA_mat[8,7] * aX_pred[5,7]) + (aA_mat[8,8] * aX_pred[5,8])) + ((aB_mat[8,1] * aU_seq[6,1]) + (aB_mat[8,2] * aU_seq[6,2]) + (aB_mat[8,3] * aU_seq[6,3]) + (aB_mat[8,4] * aU_seq[6,4]) + (aB_mat[8,5] * aU_seq[6,5]) + (aB_mat[8,6] * aU_seq[6,6]));
(* Horizon Step k = 7 *)
aX_pred[7,1] := ((aA_mat[1,1] * aX_pred[6,1]) + (aA_mat[1,2] * aX_pred[6,2]) + (aA_mat[1,3] * aX_pred[6,3]) + (aA_mat[1,4] * aX_pred[6,4]) + (aA_mat[1,5] * aX_pred[6,5]) + (aA_mat[1,6] * aX_pred[6,6]) + (aA_mat[1,7] * aX_pred[6,7]) + (aA_mat[1,8] * aX_pred[6,8])) + ((aB_mat[1,1] * aU_seq[7,1]) + (aB_mat[1,2] * aU_seq[7,2]) + (aB_mat[1,3] * aU_seq[7,3]) + (aB_mat[1,4] * aU_seq[7,4]) + (aB_mat[1,5] * aU_seq[7,5]) + (aB_mat[1,6] * aU_seq[7,6]));
aX_pred[7,2] := ((aA_mat[2,1] * aX_pred[6,1]) + (aA_mat[2,2] * aX_pred[6,2]) + (aA_mat[2,3] * aX_pred[6,3]) + (aA_mat[2,4] * aX_pred[6,4]) + (aA_mat[2,5] * aX_pred[6,5]) + (aA_mat[2,6] * aX_pred[6,6]) + (aA_mat[2,7] * aX_pred[6,7]) + (aA_mat[2,8] * aX_pred[6,8])) + ((aB_mat[2,1] * aU_seq[7,1]) + (aB_mat[2,2] * aU_seq[7,2]) + (aB_mat[2,3] * aU_seq[7,3]) + (aB_mat[2,4] * aU_seq[7,4]) + (aB_mat[2,5] * aU_seq[7,5]) + (aB_mat[2,6] * aU_seq[7,6]));
aX_pred[7,3] := ((aA_mat[3,1] * aX_pred[6,1]) + (aA_mat[3,2] * aX_pred[6,2]) + (aA_mat[3,3] * aX_pred[6,3]) + (aA_mat[3,4] * aX_pred[6,4]) + (aA_mat[3,5] * aX_pred[6,5]) + (aA_mat[3,6] * aX_pred[6,6]) + (aA_mat[3,7] * aX_pred[6,7]) + (aA_mat[3,8] * aX_pred[6,8])) + ((aB_mat[3,1] * aU_seq[7,1]) + (aB_mat[3,2] * aU_seq[7,2]) + (aB_mat[3,3] * aU_seq[7,3]) + (aB_mat[3,4] * aU_seq[7,4]) + (aB_mat[3,5] * aU_seq[7,5]) + (aB_mat[3,6] * aU_seq[7,6]));
aX_pred[7,4] := ((aA_mat[4,1] * aX_pred[6,1]) + (aA_mat[4,2] * aX_pred[6,2]) + (aA_mat[4,3] * aX_pred[6,3]) + (aA_mat[4,4] * aX_pred[6,4]) + (aA_mat[4,5] * aX_pred[6,5]) + (aA_mat[4,6] * aX_pred[6,6]) + (aA_mat[4,7] * aX_pred[6,7]) + (aA_mat[4,8] * aX_pred[6,8])) + ((aB_mat[4,1] * aU_seq[7,1]) + (aB_mat[4,2] * aU_seq[7,2]) + (aB_mat[4,3] * aU_seq[7,3]) + (aB_mat[4,4] * aU_seq[7,4]) + (aB_mat[4,5] * aU_seq[7,5]) + (aB_mat[4,6] * aU_seq[7,6]));
aX_pred[7,5] := ((aA_mat[5,1] * aX_pred[6,1]) + (aA_mat[5,2] * aX_pred[6,2]) + (aA_mat[5,3] * aX_pred[6,3]) + (aA_mat[5,4] * aX_pred[6,4]) + (aA_mat[5,5] * aX_pred[6,5]) + (aA_mat[5,6] * aX_pred[6,6]) + (aA_mat[5,7] * aX_pred[6,7]) + (aA_mat[5,8] * aX_pred[6,8])) + ((aB_mat[5,1] * aU_seq[7,1]) + (aB_mat[5,2] * aU_seq[7,2]) + (aB_mat[5,3] * aU_seq[7,3]) + (aB_mat[5,4] * aU_seq[7,4]) + (aB_mat[5,5] * aU_seq[7,5]) + (aB_mat[5,6] * aU_seq[7,6]));
aX_pred[7,6] := ((aA_mat[6,1] * aX_pred[6,1]) + (aA_mat[6,2] * aX_pred[6,2]) + (aA_mat[6,3] * aX_pred[6,3]) + (aA_mat[6,4] * aX_pred[6,4]) + (aA_mat[6,5] * aX_pred[6,5]) + (aA_mat[6,6] * aX_pred[6,6]) + (aA_mat[6,7] * aX_pred[6,7]) + (aA_mat[6,8] * aX_pred[6,8])) + ((aB_mat[6,1] * aU_seq[7,1]) + (aB_mat[6,2] * aU_seq[7,2]) + (aB_mat[6,3] * aU_seq[7,3]) + (aB_mat[6,4] * aU_seq[7,4]) + (aB_mat[6,5] * aU_seq[7,5]) + (aB_mat[6,6] * aU_seq[7,6]));
aX_pred[7,7] := ((aA_mat[7,1] * aX_pred[6,1]) + (aA_mat[7,2] * aX_pred[6,2]) + (aA_mat[7,3] * aX_pred[6,3]) + (aA_mat[7,4] * aX_pred[6,4]) + (aA_mat[7,5] * aX_pred[6,5]) + (aA_mat[7,6] * aX_pred[6,6]) + (aA_mat[7,7] * aX_pred[6,7]) + (aA_mat[7,8] * aX_pred[6,8])) + ((aB_mat[7,1] * aU_seq[7,1]) + (aB_mat[7,2] * aU_seq[7,2]) + (aB_mat[7,3] * aU_seq[7,3]) + (aB_mat[7,4] * aU_seq[7,4]) + (aB_mat[7,5] * aU_seq[7,5]) + (aB_mat[7,6] * aU_seq[7,6]));
aX_pred[7,8] := ((aA_mat[8,1] * aX_pred[6,1]) + (aA_mat[8,2] * aX_pred[6,2]) + (aA_mat[8,3] * aX_pred[6,3]) + (aA_mat[8,4] * aX_pred[6,4]) + (aA_mat[8,5] * aX_pred[6,5]) + (aA_mat[8,6] * aX_pred[6,6]) + (aA_mat[8,7] * aX_pred[6,7]) + (aA_mat[8,8] * aX_pred[6,8])) + ((aB_mat[8,1] * aU_seq[7,1]) + (aB_mat[8,2] * aU_seq[7,2]) + (aB_mat[8,3] * aU_seq[7,3]) + (aB_mat[8,4] * aU_seq[7,4]) + (aB_mat[8,5] * aU_seq[7,5]) + (aB_mat[8,6] * aU_seq[7,6]));
(* Horizon Step k = 8 *)
aX_pred[8,1] := ((aA_mat[1,1] * aX_pred[7,1]) + (aA_mat[1,2] * aX_pred[7,2]) + (aA_mat[1,3] * aX_pred[7,3]) + (aA_mat[1,4] * aX_pred[7,4]) + (aA_mat[1,5] * aX_pred[7,5]) + (aA_mat[1,6] * aX_pred[7,6]) + (aA_mat[1,7] * aX_pred[7,7]) + (aA_mat[1,8] * aX_pred[7,8])) + ((aB_mat[1,1] * aU_seq[8,1]) + (aB_mat[1,2] * aU_seq[8,2]) + (aB_mat[1,3] * aU_seq[8,3]) + (aB_mat[1,4] * aU_seq[8,4]) + (aB_mat[1,5] * aU_seq[8,5]) + (aB_mat[1,6] * aU_seq[8,6]));
aX_pred[8,2] := ((aA_mat[2,1] * aX_pred[7,1]) + (aA_mat[2,2] * aX_pred[7,2]) + (aA_mat[2,3] * aX_pred[7,3]) + (aA_mat[2,4] * aX_pred[7,4]) + (aA_mat[2,5] * aX_pred[7,5]) + (aA_mat[2,6] * aX_pred[7,6]) + (aA_mat[2,7] * aX_pred[7,7]) + (aA_mat[2,8] * aX_pred[7,8])) + ((aB_mat[2,1] * aU_seq[8,1]) + (aB_mat[2,2] * aU_seq[8,2]) + (aB_mat[2,3] * aU_seq[8,3]) + (aB_mat[2,4] * aU_seq[8,4]) + (aB_mat[2,5] * aU_seq[8,5]) + (aB_mat[2,6] * aU_seq[8,6]));
aX_pred[8,3] := ((aA_mat[3,1] * aX_pred[7,1]) + (aA_mat[3,2] * aX_pred[7,2]) + (aA_mat[3,3] * aX_pred[7,3]) + (aA_mat[3,4] * aX_pred[7,4]) + (aA_mat[3,5] * aX_pred[7,5]) + (aA_mat[3,6] * aX_pred[7,6]) + (aA_mat[3,7] * aX_pred[7,7]) + (aA_mat[3,8] * aX_pred[7,8])) + ((aB_mat[3,1] * aU_seq[8,1]) + (aB_mat[3,2] * aU_seq[8,2]) + (aB_mat[3,3] * aU_seq[8,3]) + (aB_mat[3,4] * aU_seq[8,4]) + (aB_mat[3,5] * aU_seq[8,5]) + (aB_mat[3,6] * aU_seq[8,6]));
aX_pred[8,4] := ((aA_mat[4,1] * aX_pred[7,1]) + (aA_mat[4,2] * aX_pred[7,2]) + (aA_mat[4,3] * aX_pred[7,3]) + (aA_mat[4,4] * aX_pred[7,4]) + (aA_mat[4,5] * aX_pred[7,5]) + (aA_mat[4,6] * aX_pred[7,6]) + (aA_mat[4,7] * aX_pred[7,7]) + (aA_mat[4,8] * aX_pred[7,8])) + ((aB_mat[4,1] * aU_seq[8,1]) + (aB_mat[4,2] * aU_seq[8,2]) + (aB_mat[4,3] * aU_seq[8,3]) + (aB_mat[4,4] * aU_seq[8,4]) + (aB_mat[4,5] * aU_seq[8,5]) + (aB_mat[4,6] * aU_seq[8,6]));
aX_pred[8,5] := ((aA_mat[5,1] * aX_pred[7,1]) + (aA_mat[5,2] * aX_pred[7,2]) + (aA_mat[5,3] * aX_pred[7,3]) + (aA_mat[5,4] * aX_pred[7,4]) + (aA_mat[5,5] * aX_pred[7,5]) + (aA_mat[5,6] * aX_pred[7,6]) + (aA_mat[5,7] * aX_pred[7,7]) + (aA_mat[5,8] * aX_pred[7,8])) + ((aB_mat[5,1] * aU_seq[8,1]) + (aB_mat[5,2] * aU_seq[8,2]) + (aB_mat[5,3] * aU_seq[8,3]) + (aB_mat[5,4] * aU_seq[8,4]) + (aB_mat[5,5] * aU_seq[8,5]) + (aB_mat[5,6] * aU_seq[8,6]));
aX_pred[8,6] := ((aA_mat[6,1] * aX_pred[7,1]) + (aA_mat[6,2] * aX_pred[7,2]) + (aA_mat[6,3] * aX_pred[7,3]) + (aA_mat[6,4] * aX_pred[7,4]) + (aA_mat[6,5] * aX_pred[7,5]) + (aA_mat[6,6] * aX_pred[7,6]) + (aA_mat[6,7] * aX_pred[7,7]) + (aA_mat[6,8] * aX_pred[7,8])) + ((aB_mat[6,1] * aU_seq[8,1]) + (aB_mat[6,2] * aU_seq[8,2]) + (aB_mat[6,3] * aU_seq[8,3]) + (aB_mat[6,4] * aU_seq[8,4]) + (aB_mat[6,5] * aU_seq[8,5]) + (aB_mat[6,6] * aU_seq[8,6]));
aX_pred[8,7] := ((aA_mat[7,1] * aX_pred[7,1]) + (aA_mat[7,2] * aX_pred[7,2]) + (aA_mat[7,3] * aX_pred[7,3]) + (aA_mat[7,4] * aX_pred[7,4]) + (aA_mat[7,5] * aX_pred[7,5]) + (aA_mat[7,6] * aX_pred[7,6]) + (aA_mat[7,7] * aX_pred[7,7]) + (aA_mat[7,8] * aX_pred[7,8])) + ((aB_mat[7,1] * aU_seq[8,1]) + (aB_mat[7,2] * aU_seq[8,2]) + (aB_mat[7,3] * aU_seq[8,3]) + (aB_mat[7,4] * aU_seq[8,4]) + (aB_mat[7,5] * aU_seq[8,5]) + (aB_mat[7,6] * aU_seq[8,6]));
aX_pred[8,8] := ((aA_mat[8,1] * aX_pred[7,1]) + (aA_mat[8,2] * aX_pred[7,2]) + (aA_mat[8,3] * aX_pred[7,3]) + (aA_mat[8,4] * aX_pred[7,4]) + (aA_mat[8,5] * aX_pred[7,5]) + (aA_mat[8,6] * aX_pred[7,6]) + (aA_mat[8,7] * aX_pred[7,7]) + (aA_mat[8,8] * aX_pred[7,8])) + ((aB_mat[8,1] * aU_seq[8,1]) + (aB_mat[8,2] * aU_seq[8,2]) + (aB_mat[8,3] * aU_seq[8,3]) + (aB_mat[8,4] * aU_seq[8,4]) + (aB_mat[8,5] * aU_seq[8,5]) + (aB_mat[8,6] * aU_seq[8,6]));

(* --- Pass 1.B: Explicit Backward Adjoint Costate Propagation --- *)
(* Terminal Costate at k = 8: lambda[8, i] = P_term[i] * (x_pred[8, i] - x_ref[i]) *)
aLambda[8,1] := aP_term_diag[1] * (aX_pred[8,1] - arX_ref[1]);
aLambda[8,2] := aP_term_diag[2] * (aX_pred[8,2] - arX_ref[2]);
aLambda[8,3] := aP_term_diag[3] * (aX_pred[8,3] - arX_ref[3]);
aLambda[8,4] := aP_term_diag[4] * (aX_pred[8,4] - arX_ref[4]);
aLambda[8,5] := aP_term_diag[5] * (aX_pred[8,5] - arX_ref[5]);
aLambda[8,6] := aP_term_diag[6] * (aX_pred[8,6] - arX_ref[6]);
aLambda[8,7] := aP_term_diag[7] * (aX_pred[8,7] - arX_ref[7]);
aLambda[8,8] := aP_term_diag[8] * (aX_pred[8,8] - arX_ref[8]);

(* Costates for k = 7 down to 1: lambda[k, i] = Q[i]*(x_pred[k,i]-x_ref[i]) + Sum(A[m,i]*lambda[k+1,m]) *)
(* Horizon Step k = 7 *)
aLambda[7,1] := (aQ_diag[1] * (aX_pred[7,1] - arX_ref[1])) + ((aA_mat[1,1] * aLambda[8,1]) + (aA_mat[2,1] * aLambda[8,2]) + (aA_mat[3,1] * aLambda[8,3]) + (aA_mat[4,1] * aLambda[8,4]) + (aA_mat[5,1] * aLambda[8,5]) + (aA_mat[6,1] * aLambda[8,6]) + (aA_mat[7,1] * aLambda[8,7]) + (aA_mat[8,1] * aLambda[8,8]));
aLambda[7,2] := (aQ_diag[2] * (aX_pred[7,2] - arX_ref[2])) + ((aA_mat[1,2] * aLambda[8,1]) + (aA_mat[2,2] * aLambda[8,2]) + (aA_mat[3,2] * aLambda[8,3]) + (aA_mat[4,2] * aLambda[8,4]) + (aA_mat[5,2] * aLambda[8,5]) + (aA_mat[6,2] * aLambda[8,6]) + (aA_mat[7,2] * aLambda[8,7]) + (aA_mat[8,2] * aLambda[8,8]));
aLambda[7,3] := (aQ_diag[3] * (aX_pred[7,3] - arX_ref[3])) + ((aA_mat[1,3] * aLambda[8,1]) + (aA_mat[2,3] * aLambda[8,2]) + (aA_mat[3,3] * aLambda[8,3]) + (aA_mat[4,3] * aLambda[8,4]) + (aA_mat[5,3] * aLambda[8,5]) + (aA_mat[6,3] * aLambda[8,6]) + (aA_mat[7,3] * aLambda[8,7]) + (aA_mat[8,3] * aLambda[8,8]));
aLambda[7,4] := (aQ_diag[4] * (aX_pred[7,4] - arX_ref[4])) + ((aA_mat[1,4] * aLambda[8,1]) + (aA_mat[2,4] * aLambda[8,2]) + (aA_mat[3,4] * aLambda[8,3]) + (aA_mat[4,4] * aLambda[8,4]) + (aA_mat[5,4] * aLambda[8,5]) + (aA_mat[6,4] * aLambda[8,6]) + (aA_mat[7,4] * aLambda[8,7]) + (aA_mat[8,4] * aLambda[8,8]));
aLambda[7,5] := (aQ_diag[5] * (aX_pred[7,5] - arX_ref[5])) + ((aA_mat[1,5] * aLambda[8,1]) + (aA_mat[2,5] * aLambda[8,2]) + (aA_mat[3,5] * aLambda[8,3]) + (aA_mat[4,5] * aLambda[8,4]) + (aA_mat[5,5] * aLambda[8,5]) + (aA_mat[6,5] * aLambda[8,6]) + (aA_mat[7,5] * aLambda[8,7]) + (aA_mat[8,5] * aLambda[8,8]));
aLambda[7,6] := (aQ_diag[6] * (aX_pred[7,6] - arX_ref[6])) + ((aA_mat[1,6] * aLambda[8,1]) + (aA_mat[2,6] * aLambda[8,2]) + (aA_mat[3,6] * aLambda[8,3]) + (aA_mat[4,6] * aLambda[8,4]) + (aA_mat[5,6] * aLambda[8,5]) + (aA_mat[6,6] * aLambda[8,6]) + (aA_mat[7,6] * aLambda[8,7]) + (aA_mat[8,6] * aLambda[8,8]));
aLambda[7,7] := (aQ_diag[7] * (aX_pred[7,7] - arX_ref[7])) + ((aA_mat[1,7] * aLambda[8,1]) + (aA_mat[2,7] * aLambda[8,2]) + (aA_mat[3,7] * aLambda[8,3]) + (aA_mat[4,7] * aLambda[8,4]) + (aA_mat[5,7] * aLambda[8,5]) + (aA_mat[6,7] * aLambda[8,6]) + (aA_mat[7,7] * aLambda[8,7]) + (aA_mat[8,7] * aLambda[8,8]));
aLambda[7,8] := (aQ_diag[8] * (aX_pred[7,8] - arX_ref[8])) + ((aA_mat[1,8] * aLambda[8,1]) + (aA_mat[2,8] * aLambda[8,2]) + (aA_mat[3,8] * aLambda[8,3]) + (aA_mat[4,8] * aLambda[8,4]) + (aA_mat[5,8] * aLambda[8,5]) + (aA_mat[6,8] * aLambda[8,6]) + (aA_mat[7,8] * aLambda[8,7]) + (aA_mat[8,8] * aLambda[8,8]));
(* Horizon Step k = 6 *)
aLambda[6,1] := (aQ_diag[1] * (aX_pred[6,1] - arX_ref[1])) + ((aA_mat[1,1] * aLambda[7,1]) + (aA_mat[2,1] * aLambda[7,2]) + (aA_mat[3,1] * aLambda[7,3]) + (aA_mat[4,1] * aLambda[7,4]) + (aA_mat[5,1] * aLambda[7,5]) + (aA_mat[6,1] * aLambda[7,6]) + (aA_mat[7,1] * aLambda[7,7]) + (aA_mat[8,1] * aLambda[7,8]));
aLambda[6,2] := (aQ_diag[2] * (aX_pred[6,2] - arX_ref[2])) + ((aA_mat[1,2] * aLambda[7,1]) + (aA_mat[2,2] * aLambda[7,2]) + (aA_mat[3,2] * aLambda[7,3]) + (aA_mat[4,2] * aLambda[7,4]) + (aA_mat[5,2] * aLambda[7,5]) + (aA_mat[6,2] * aLambda[7,6]) + (aA_mat[7,2] * aLambda[7,7]) + (aA_mat[8,2] * aLambda[7,8]));
aLambda[6,3] := (aQ_diag[3] * (aX_pred[6,3] - arX_ref[3])) + ((aA_mat[1,3] * aLambda[7,1]) + (aA_mat[2,3] * aLambda[7,2]) + (aA_mat[3,3] * aLambda[7,3]) + (aA_mat[4,3] * aLambda[7,4]) + (aA_mat[5,3] * aLambda[7,5]) + (aA_mat[6,3] * aLambda[7,6]) + (aA_mat[7,3] * aLambda[7,7]) + (aA_mat[8,3] * aLambda[7,8]));
aLambda[6,4] := (aQ_diag[4] * (aX_pred[6,4] - arX_ref[4])) + ((aA_mat[1,4] * aLambda[7,1]) + (aA_mat[2,4] * aLambda[7,2]) + (aA_mat[3,4] * aLambda[7,3]) + (aA_mat[4,4] * aLambda[7,4]) + (aA_mat[5,4] * aLambda[7,5]) + (aA_mat[6,4] * aLambda[7,6]) + (aA_mat[7,4] * aLambda[7,7]) + (aA_mat[8,4] * aLambda[7,8]));
aLambda[6,5] := (aQ_diag[5] * (aX_pred[6,5] - arX_ref[5])) + ((aA_mat[1,5] * aLambda[7,1]) + (aA_mat[2,5] * aLambda[7,2]) + (aA_mat[3,5] * aLambda[7,3]) + (aA_mat[4,5] * aLambda[7,4]) + (aA_mat[5,5] * aLambda[7,5]) + (aA_mat[6,5] * aLambda[7,6]) + (aA_mat[7,5] * aLambda[7,7]) + (aA_mat[8,5] * aLambda[7,8]));
aLambda[6,6] := (aQ_diag[6] * (aX_pred[6,6] - arX_ref[6])) + ((aA_mat[1,6] * aLambda[7,1]) + (aA_mat[2,6] * aLambda[7,2]) + (aA_mat[3,6] * aLambda[7,3]) + (aA_mat[4,6] * aLambda[7,4]) + (aA_mat[5,6] * aLambda[7,5]) + (aA_mat[6,6] * aLambda[7,6]) + (aA_mat[7,6] * aLambda[7,7]) + (aA_mat[8,6] * aLambda[7,8]));
aLambda[6,7] := (aQ_diag[7] * (aX_pred[6,7] - arX_ref[7])) + ((aA_mat[1,7] * aLambda[7,1]) + (aA_mat[2,7] * aLambda[7,2]) + (aA_mat[3,7] * aLambda[7,3]) + (aA_mat[4,7] * aLambda[7,4]) + (aA_mat[5,7] * aLambda[7,5]) + (aA_mat[6,7] * aLambda[7,6]) + (aA_mat[7,7] * aLambda[7,7]) + (aA_mat[8,7] * aLambda[7,8]));
aLambda[6,8] := (aQ_diag[8] * (aX_pred[6,8] - arX_ref[8])) + ((aA_mat[1,8] * aLambda[7,1]) + (aA_mat[2,8] * aLambda[7,2]) + (aA_mat[3,8] * aLambda[7,3]) + (aA_mat[4,8] * aLambda[7,4]) + (aA_mat[5,8] * aLambda[7,5]) + (aA_mat[6,8] * aLambda[7,6]) + (aA_mat[7,8] * aLambda[7,7]) + (aA_mat[8,8] * aLambda[7,8]));
(* Horizon Step k = 5 *)
aLambda[5,1] := (aQ_diag[1] * (aX_pred[5,1] - arX_ref[1])) + ((aA_mat[1,1] * aLambda[6,1]) + (aA_mat[2,1] * aLambda[6,2]) + (aA_mat[3,1] * aLambda[6,3]) + (aA_mat[4,1] * aLambda[6,4]) + (aA_mat[5,1] * aLambda[6,5]) + (aA_mat[6,1] * aLambda[6,6]) + (aA_mat[7,1] * aLambda[6,7]) + (aA_mat[8,1] * aLambda[6,8]));
aLambda[5,2] := (aQ_diag[2] * (aX_pred[5,2] - arX_ref[2])) + ((aA_mat[1,2] * aLambda[6,1]) + (aA_mat[2,2] * aLambda[6,2]) + (aA_mat[3,2] * aLambda[6,3]) + (aA_mat[4,2] * aLambda[6,4]) + (aA_mat[5,2] * aLambda[6,5]) + (aA_mat[6,2] * aLambda[6,6]) + (aA_mat[7,2] * aLambda[6,7]) + (aA_mat[8,2] * aLambda[6,8]));
aLambda[5,3] := (aQ_diag[3] * (aX_pred[5,3] - arX_ref[3])) + ((aA_mat[1,3] * aLambda[6,1]) + (aA_mat[2,3] * aLambda[6,2]) + (aA_mat[3,3] * aLambda[6,3]) + (aA_mat[4,3] * aLambda[6,4]) + (aA_mat[5,3] * aLambda[6,5]) + (aA_mat[6,3] * aLambda[6,6]) + (aA_mat[7,3] * aLambda[6,7]) + (aA_mat[8,3] * aLambda[6,8]));
aLambda[5,4] := (aQ_diag[4] * (aX_pred[5,4] - arX_ref[4])) + ((aA_mat[1,4] * aLambda[6,1]) + (aA_mat[2,4] * aLambda[6,2]) + (aA_mat[3,4] * aLambda[6,3]) + (aA_mat[4,4] * aLambda[6,4]) + (aA_mat[5,4] * aLambda[6,5]) + (aA_mat[6,4] * aLambda[6,6]) + (aA_mat[7,4] * aLambda[6,7]) + (aA_mat[8,4] * aLambda[6,8]));
aLambda[5,5] := (aQ_diag[5] * (aX_pred[5,5] - arX_ref[5])) + ((aA_mat[1,5] * aLambda[6,1]) + (aA_mat[2,5] * aLambda[6,2]) + (aA_mat[3,5] * aLambda[6,3]) + (aA_mat[4,5] * aLambda[6,4]) + (aA_mat[5,5] * aLambda[6,5]) + (aA_mat[6,5] * aLambda[6,6]) + (aA_mat[7,5] * aLambda[6,7]) + (aA_mat[8,5] * aLambda[6,8]));
aLambda[5,6] := (aQ_diag[6] * (aX_pred[5,6] - arX_ref[6])) + ((aA_mat[1,6] * aLambda[6,1]) + (aA_mat[2,6] * aLambda[6,2]) + (aA_mat[3,6] * aLambda[6,3]) + (aA_mat[4,6] * aLambda[6,4]) + (aA_mat[5,6] * aLambda[6,5]) + (aA_mat[6,6] * aLambda[6,6]) + (aA_mat[7,6] * aLambda[6,7]) + (aA_mat[8,6] * aLambda[6,8]));
aLambda[5,7] := (aQ_diag[7] * (aX_pred[5,7] - arX_ref[7])) + ((aA_mat[1,7] * aLambda[6,1]) + (aA_mat[2,7] * aLambda[6,2]) + (aA_mat[3,7] * aLambda[6,3]) + (aA_mat[4,7] * aLambda[6,4]) + (aA_mat[5,7] * aLambda[6,5]) + (aA_mat[6,7] * aLambda[6,6]) + (aA_mat[7,7] * aLambda[6,7]) + (aA_mat[8,7] * aLambda[6,8]));
aLambda[5,8] := (aQ_diag[8] * (aX_pred[5,8] - arX_ref[8])) + ((aA_mat[1,8] * aLambda[6,1]) + (aA_mat[2,8] * aLambda[6,2]) + (aA_mat[3,8] * aLambda[6,3]) + (aA_mat[4,8] * aLambda[6,4]) + (aA_mat[5,8] * aLambda[6,5]) + (aA_mat[6,8] * aLambda[6,6]) + (aA_mat[7,8] * aLambda[6,7]) + (aA_mat[8,8] * aLambda[6,8]));
(* Horizon Step k = 4 *)
aLambda[4,1] := (aQ_diag[1] * (aX_pred[4,1] - arX_ref[1])) + ((aA_mat[1,1] * aLambda[5,1]) + (aA_mat[2,1] * aLambda[5,2]) + (aA_mat[3,1] * aLambda[5,3]) + (aA_mat[4,1] * aLambda[5,4]) + (aA_mat[5,1] * aLambda[5,5]) + (aA_mat[6,1] * aLambda[5,6]) + (aA_mat[7,1] * aLambda[5,7]) + (aA_mat[8,1] * aLambda[5,8]));
aLambda[4,2] := (aQ_diag[2] * (aX_pred[4,2] - arX_ref[2])) + ((aA_mat[1,2] * aLambda[5,1]) + (aA_mat[2,2] * aLambda[5,2]) + (aA_mat[3,2] * aLambda[5,3]) + (aA_mat[4,2] * aLambda[5,4]) + (aA_mat[5,2] * aLambda[5,5]) + (aA_mat[6,2] * aLambda[5,6]) + (aA_mat[7,2] * aLambda[5,7]) + (aA_mat[8,2] * aLambda[5,8]));
aLambda[4,3] := (aQ_diag[3] * (aX_pred[4,3] - arX_ref[3])) + ((aA_mat[1,3] * aLambda[5,1]) + (aA_mat[2,3] * aLambda[5,2]) + (aA_mat[3,3] * aLambda[5,3]) + (aA_mat[4,3] * aLambda[5,4]) + (aA_mat[5,3] * aLambda[5,5]) + (aA_mat[6,3] * aLambda[5,6]) + (aA_mat[7,3] * aLambda[5,7]) + (aA_mat[8,3] * aLambda[5,8]));
aLambda[4,4] := (aQ_diag[4] * (aX_pred[4,4] - arX_ref[4])) + ((aA_mat[1,4] * aLambda[5,1]) + (aA_mat[2,4] * aLambda[5,2]) + (aA_mat[3,4] * aLambda[5,3]) + (aA_mat[4,4] * aLambda[5,4]) + (aA_mat[5,4] * aLambda[5,5]) + (aA_mat[6,4] * aLambda[5,6]) + (aA_mat[7,4] * aLambda[5,7]) + (aA_mat[8,4] * aLambda[5,8]));
aLambda[4,5] := (aQ_diag[5] * (aX_pred[4,5] - arX_ref[5])) + ((aA_mat[1,5] * aLambda[5,1]) + (aA_mat[2,5] * aLambda[5,2]) + (aA_mat[3,5] * aLambda[5,3]) + (aA_mat[4,5] * aLambda[5,4]) + (aA_mat[5,5] * aLambda[5,5]) + (aA_mat[6,5] * aLambda[5,6]) + (aA_mat[7,5] * aLambda[5,7]) + (aA_mat[8,5] * aLambda[5,8]));
aLambda[4,6] := (aQ_diag[6] * (aX_pred[4,6] - arX_ref[6])) + ((aA_mat[1,6] * aLambda[5,1]) + (aA_mat[2,6] * aLambda[5,2]) + (aA_mat[3,6] * aLambda[5,3]) + (aA_mat[4,6] * aLambda[5,4]) + (aA_mat[5,6] * aLambda[5,5]) + (aA_mat[6,6] * aLambda[5,6]) + (aA_mat[7,6] * aLambda[5,7]) + (aA_mat[8,6] * aLambda[5,8]));
aLambda[4,7] := (aQ_diag[7] * (aX_pred[4,7] - arX_ref[7])) + ((aA_mat[1,7] * aLambda[5,1]) + (aA_mat[2,7] * aLambda[5,2]) + (aA_mat[3,7] * aLambda[5,3]) + (aA_mat[4,7] * aLambda[5,4]) + (aA_mat[5,7] * aLambda[5,5]) + (aA_mat[6,7] * aLambda[5,6]) + (aA_mat[7,7] * aLambda[5,7]) + (aA_mat[8,7] * aLambda[5,8]));
aLambda[4,8] := (aQ_diag[8] * (aX_pred[4,8] - arX_ref[8])) + ((aA_mat[1,8] * aLambda[5,1]) + (aA_mat[2,8] * aLambda[5,2]) + (aA_mat[3,8] * aLambda[5,3]) + (aA_mat[4,8] * aLambda[5,4]) + (aA_mat[5,8] * aLambda[5,5]) + (aA_mat[6,8] * aLambda[5,6]) + (aA_mat[7,8] * aLambda[5,7]) + (aA_mat[8,8] * aLambda[5,8]));
(* Horizon Step k = 3 *)
aLambda[3,1] := (aQ_diag[1] * (aX_pred[3,1] - arX_ref[1])) + ((aA_mat[1,1] * aLambda[4,1]) + (aA_mat[2,1] * aLambda[4,2]) + (aA_mat[3,1] * aLambda[4,3]) + (aA_mat[4,1] * aLambda[4,4]) + (aA_mat[5,1] * aLambda[4,5]) + (aA_mat[6,1] * aLambda[4,6]) + (aA_mat[7,1] * aLambda[4,7]) + (aA_mat[8,1] * aLambda[4,8]));
aLambda[3,2] := (aQ_diag[2] * (aX_pred[3,2] - arX_ref[2])) + ((aA_mat[1,2] * aLambda[4,1]) + (aA_mat[2,2] * aLambda[4,2]) + (aA_mat[3,2] * aLambda[4,3]) + (aA_mat[4,2] * aLambda[4,4]) + (aA_mat[5,2] * aLambda[4,5]) + (aA_mat[6,2] * aLambda[4,6]) + (aA_mat[7,2] * aLambda[4,7]) + (aA_mat[8,2] * aLambda[4,8]));
aLambda[3,3] := (aQ_diag[3] * (aX_pred[3,3] - arX_ref[3])) + ((aA_mat[1,3] * aLambda[4,1]) + (aA_mat[2,3] * aLambda[4,2]) + (aA_mat[3,3] * aLambda[4,3]) + (aA_mat[4,3] * aLambda[4,4]) + (aA_mat[5,3] * aLambda[4,5]) + (aA_mat[6,3] * aLambda[4,6]) + (aA_mat[7,3] * aLambda[4,7]) + (aA_mat[8,3] * aLambda[4,8]));
aLambda[3,4] := (aQ_diag[4] * (aX_pred[3,4] - arX_ref[4])) + ((aA_mat[1,4] * aLambda[4,1]) + (aA_mat[2,4] * aLambda[4,2]) + (aA_mat[3,4] * aLambda[4,3]) + (aA_mat[4,4] * aLambda[4,4]) + (aA_mat[5,4] * aLambda[4,5]) + (aA_mat[6,4] * aLambda[4,6]) + (aA_mat[7,4] * aLambda[4,7]) + (aA_mat[8,4] * aLambda[4,8]));
aLambda[3,5] := (aQ_diag[5] * (aX_pred[3,5] - arX_ref[5])) + ((aA_mat[1,5] * aLambda[4,1]) + (aA_mat[2,5] * aLambda[4,2]) + (aA_mat[3,5] * aLambda[4,3]) + (aA_mat[4,5] * aLambda[4,4]) + (aA_mat[5,5] * aLambda[4,5]) + (aA_mat[6,5] * aLambda[4,6]) + (aA_mat[7,5] * aLambda[4,7]) + (aA_mat[8,5] * aLambda[4,8]));
aLambda[3,6] := (aQ_diag[6] * (aX_pred[3,6] - arX_ref[6])) + ((aA_mat[1,6] * aLambda[4,1]) + (aA_mat[2,6] * aLambda[4,2]) + (aA_mat[3,6] * aLambda[4,3]) + (aA_mat[4,6] * aLambda[4,4]) + (aA_mat[5,6] * aLambda[4,5]) + (aA_mat[6,6] * aLambda[4,6]) + (aA_mat[7,6] * aLambda[4,7]) + (aA_mat[8,6] * aLambda[4,8]));
aLambda[3,7] := (aQ_diag[7] * (aX_pred[3,7] - arX_ref[7])) + ((aA_mat[1,7] * aLambda[4,1]) + (aA_mat[2,7] * aLambda[4,2]) + (aA_mat[3,7] * aLambda[4,3]) + (aA_mat[4,7] * aLambda[4,4]) + (aA_mat[5,7] * aLambda[4,5]) + (aA_mat[6,7] * aLambda[4,6]) + (aA_mat[7,7] * aLambda[4,7]) + (aA_mat[8,7] * aLambda[4,8]));
aLambda[3,8] := (aQ_diag[8] * (aX_pred[3,8] - arX_ref[8])) + ((aA_mat[1,8] * aLambda[4,1]) + (aA_mat[2,8] * aLambda[4,2]) + (aA_mat[3,8] * aLambda[4,3]) + (aA_mat[4,8] * aLambda[4,4]) + (aA_mat[5,8] * aLambda[4,5]) + (aA_mat[6,8] * aLambda[4,6]) + (aA_mat[7,8] * aLambda[4,7]) + (aA_mat[8,8] * aLambda[4,8]));
(* Horizon Step k = 2 *)
aLambda[2,1] := (aQ_diag[1] * (aX_pred[2,1] - arX_ref[1])) + ((aA_mat[1,1] * aLambda[3,1]) + (aA_mat[2,1] * aLambda[3,2]) + (aA_mat[3,1] * aLambda[3,3]) + (aA_mat[4,1] * aLambda[3,4]) + (aA_mat[5,1] * aLambda[3,5]) + (aA_mat[6,1] * aLambda[3,6]) + (aA_mat[7,1] * aLambda[3,7]) + (aA_mat[8,1] * aLambda[3,8]));
aLambda[2,2] := (aQ_diag[2] * (aX_pred[2,2] - arX_ref[2])) + ((aA_mat[1,2] * aLambda[3,1]) + (aA_mat[2,2] * aLambda[3,2]) + (aA_mat[3,2] * aLambda[3,3]) + (aA_mat[4,2] * aLambda[3,4]) + (aA_mat[5,2] * aLambda[3,5]) + (aA_mat[6,2] * aLambda[3,6]) + (aA_mat[7,2] * aLambda[3,7]) + (aA_mat[8,2] * aLambda[3,8]));
aLambda[2,3] := (aQ_diag[3] * (aX_pred[2,3] - arX_ref[3])) + ((aA_mat[1,3] * aLambda[3,1]) + (aA_mat[2,3] * aLambda[3,2]) + (aA_mat[3,3] * aLambda[3,3]) + (aA_mat[4,3] * aLambda[3,4]) + (aA_mat[5,3] * aLambda[3,5]) + (aA_mat[6,3] * aLambda[3,6]) + (aA_mat[7,3] * aLambda[3,7]) + (aA_mat[8,3] * aLambda[3,8]));
aLambda[2,4] := (aQ_diag[4] * (aX_pred[2,4] - arX_ref[4])) + ((aA_mat[1,4] * aLambda[3,1]) + (aA_mat[2,4] * aLambda[3,2]) + (aA_mat[3,4] * aLambda[3,3]) + (aA_mat[4,4] * aLambda[3,4]) + (aA_mat[5,4] * aLambda[3,5]) + (aA_mat[6,4] * aLambda[3,6]) + (aA_mat[7,4] * aLambda[3,7]) + (aA_mat[8,4] * aLambda[3,8]));
aLambda[2,5] := (aQ_diag[5] * (aX_pred[2,5] - arX_ref[5])) + ((aA_mat[1,5] * aLambda[3,1]) + (aA_mat[2,5] * aLambda[3,2]) + (aA_mat[3,5] * aLambda[3,3]) + (aA_mat[4,5] * aLambda[3,4]) + (aA_mat[5,5] * aLambda[3,5]) + (aA_mat[6,5] * aLambda[3,6]) + (aA_mat[7,5] * aLambda[3,7]) + (aA_mat[8,5] * aLambda[3,8]));
aLambda[2,6] := (aQ_diag[6] * (aX_pred[2,6] - arX_ref[6])) + ((aA_mat[1,6] * aLambda[3,1]) + (aA_mat[2,6] * aLambda[3,2]) + (aA_mat[3,6] * aLambda[3,3]) + (aA_mat[4,6] * aLambda[3,4]) + (aA_mat[5,6] * aLambda[3,5]) + (aA_mat[6,6] * aLambda[3,6]) + (aA_mat[7,6] * aLambda[3,7]) + (aA_mat[8,6] * aLambda[3,8]));
aLambda[2,7] := (aQ_diag[7] * (aX_pred[2,7] - arX_ref[7])) + ((aA_mat[1,7] * aLambda[3,1]) + (aA_mat[2,7] * aLambda[3,2]) + (aA_mat[3,7] * aLambda[3,3]) + (aA_mat[4,7] * aLambda[3,4]) + (aA_mat[5,7] * aLambda[3,5]) + (aA_mat[6,7] * aLambda[3,6]) + (aA_mat[7,7] * aLambda[3,7]) + (aA_mat[8,7] * aLambda[3,8]));
aLambda[2,8] := (aQ_diag[8] * (aX_pred[2,8] - arX_ref[8])) + ((aA_mat[1,8] * aLambda[3,1]) + (aA_mat[2,8] * aLambda[3,2]) + (aA_mat[3,8] * aLambda[3,3]) + (aA_mat[4,8] * aLambda[3,4]) + (aA_mat[5,8] * aLambda[3,5]) + (aA_mat[6,8] * aLambda[3,6]) + (aA_mat[7,8] * aLambda[3,7]) + (aA_mat[8,8] * aLambda[3,8]));
(* Horizon Step k = 1 *)
aLambda[1,1] := (aQ_diag[1] * (aX_pred[1,1] - arX_ref[1])) + ((aA_mat[1,1] * aLambda[2,1]) + (aA_mat[2,1] * aLambda[2,2]) + (aA_mat[3,1] * aLambda[2,3]) + (aA_mat[4,1] * aLambda[2,4]) + (aA_mat[5,1] * aLambda[2,5]) + (aA_mat[6,1] * aLambda[2,6]) + (aA_mat[7,1] * aLambda[2,7]) + (aA_mat[8,1] * aLambda[2,8]));
aLambda[1,2] := (aQ_diag[2] * (aX_pred[1,2] - arX_ref[2])) + ((aA_mat[1,2] * aLambda[2,1]) + (aA_mat[2,2] * aLambda[2,2]) + (aA_mat[3,2] * aLambda[2,3]) + (aA_mat[4,2] * aLambda[2,4]) + (aA_mat[5,2] * aLambda[2,5]) + (aA_mat[6,2] * aLambda[2,6]) + (aA_mat[7,2] * aLambda[2,7]) + (aA_mat[8,2] * aLambda[2,8]));
aLambda[1,3] := (aQ_diag[3] * (aX_pred[1,3] - arX_ref[3])) + ((aA_mat[1,3] * aLambda[2,1]) + (aA_mat[2,3] * aLambda[2,2]) + (aA_mat[3,3] * aLambda[2,3]) + (aA_mat[4,3] * aLambda[2,4]) + (aA_mat[5,3] * aLambda[2,5]) + (aA_mat[6,3] * aLambda[2,6]) + (aA_mat[7,3] * aLambda[2,7]) + (aA_mat[8,3] * aLambda[2,8]));
aLambda[1,4] := (aQ_diag[4] * (aX_pred[1,4] - arX_ref[4])) + ((aA_mat[1,4] * aLambda[2,1]) + (aA_mat[2,4] * aLambda[2,2]) + (aA_mat[3,4] * aLambda[2,3]) + (aA_mat[4,4] * aLambda[2,4]) + (aA_mat[5,4] * aLambda[2,5]) + (aA_mat[6,4] * aLambda[2,6]) + (aA_mat[7,4] * aLambda[2,7]) + (aA_mat[8,4] * aLambda[2,8]));
aLambda[1,5] := (aQ_diag[5] * (aX_pred[1,5] - arX_ref[5])) + ((aA_mat[1,5] * aLambda[2,1]) + (aA_mat[2,5] * aLambda[2,2]) + (aA_mat[3,5] * aLambda[2,3]) + (aA_mat[4,5] * aLambda[2,4]) + (aA_mat[5,5] * aLambda[2,5]) + (aA_mat[6,5] * aLambda[2,6]) + (aA_mat[7,5] * aLambda[2,7]) + (aA_mat[8,5] * aLambda[2,8]));
aLambda[1,6] := (aQ_diag[6] * (aX_pred[1,6] - arX_ref[6])) + ((aA_mat[1,6] * aLambda[2,1]) + (aA_mat[2,6] * aLambda[2,2]) + (aA_mat[3,6] * aLambda[2,3]) + (aA_mat[4,6] * aLambda[2,4]) + (aA_mat[5,6] * aLambda[2,5]) + (aA_mat[6,6] * aLambda[2,6]) + (aA_mat[7,6] * aLambda[2,7]) + (aA_mat[8,6] * aLambda[2,8]));
aLambda[1,7] := (aQ_diag[7] * (aX_pred[1,7] - arX_ref[7])) + ((aA_mat[1,7] * aLambda[2,1]) + (aA_mat[2,7] * aLambda[2,2]) + (aA_mat[3,7] * aLambda[2,3]) + (aA_mat[4,7] * aLambda[2,4]) + (aA_mat[5,7] * aLambda[2,5]) + (aA_mat[6,7] * aLambda[2,6]) + (aA_mat[7,7] * aLambda[2,7]) + (aA_mat[8,7] * aLambda[2,8]));
aLambda[1,8] := (aQ_diag[8] * (aX_pred[1,8] - arX_ref[8])) + ((aA_mat[1,8] * aLambda[2,1]) + (aA_mat[2,8] * aLambda[2,2]) + (aA_mat[3,8] * aLambda[2,3]) + (aA_mat[4,8] * aLambda[2,4]) + (aA_mat[5,8] * aLambda[2,5]) + (aA_mat[6,8] * aLambda[2,6]) + (aA_mat[7,8] * aLambda[2,7]) + (aA_mat[8,8] * aLambda[2,8]));

(* --- Pass 1.C: Gradient Evaluation, Box Projection & Slew Rate Limits --- *)
(* Control Horizon Step k = 1 *)
rTmp_Grad := (aR_diag[1] * (aU_seq[1,1] - arU_ref[1])) + (aR_delta_diag[1] * (aU_seq[1,1] - arU_prev[1])) + ((aB_mat[1,1] * aLambda[1,1]) + (aB_mat[2,1] * aLambda[1,2]) + (aB_mat[3,1] * aLambda[1,3]) + (aB_mat[4,1] * aLambda[1,4]) + (aB_mat[5,1] * aLambda[1,5]) + (aB_mat[6,1] * aLambda[1,6]) + (aB_mat[7,1] * aLambda[1,7]) + (aB_mat[8,1] * aLambda[1,8]));
rTmp_Term := aU_seq[1,1] - (rMPC_StepSize_alpha * rTmp_Grad);
(* Apply Box Saturation Limits *)
rTmp_Term := MAX(arU_BoxMin[1], MIN(arU_BoxMax[1], rTmp_Term));
(* Apply Actuator Slew Rate Limiter *)
rTmp_DeltaU := rTmp_Term - arU_prev[1];
IF rTmp_DeltaU > arU_SlewMax[1] THEN
    aU_seq[1,1] := arU_prev[1] + arU_SlewMax[1];
ELSIF rTmp_DeltaU < (-arU_SlewMax[1]) THEN
    aU_seq[1,1] := arU_prev[1] - arU_SlewMax[1];
ELSE
    aU_seq[1,1] := rTmp_Term;
END_IF;
rTmp_Grad := (aR_diag[2] * (aU_seq[1,2] - arU_ref[2])) + (aR_delta_diag[2] * (aU_seq[1,2] - arU_prev[2])) + ((aB_mat[1,2] * aLambda[1,1]) + (aB_mat[2,2] * aLambda[1,2]) + (aB_mat[3,2] * aLambda[1,3]) + (aB_mat[4,2] * aLambda[1,4]) + (aB_mat[5,2] * aLambda[1,5]) + (aB_mat[6,2] * aLambda[1,6]) + (aB_mat[7,2] * aLambda[1,7]) + (aB_mat[8,2] * aLambda[1,8]));
rTmp_Term := aU_seq[1,2] - (rMPC_StepSize_alpha * rTmp_Grad);
(* Apply Box Saturation Limits *)
rTmp_Term := MAX(arU_BoxMin[2], MIN(arU_BoxMax[2], rTmp_Term));
(* Apply Actuator Slew Rate Limiter *)
rTmp_DeltaU := rTmp_Term - arU_prev[2];
IF rTmp_DeltaU > arU_SlewMax[2] THEN
    aU_seq[1,2] := arU_prev[2] + arU_SlewMax[2];
ELSIF rTmp_DeltaU < (-arU_SlewMax[2]) THEN
    aU_seq[1,2] := arU_prev[2] - arU_SlewMax[2];
ELSE
    aU_seq[1,2] := rTmp_Term;
END_IF;
rTmp_Grad := (aR_diag[3] * (aU_seq[1,3] - arU_ref[3])) + (aR_delta_diag[3] * (aU_seq[1,3] - arU_prev[3])) + ((aB_mat[1,3] * aLambda[1,1]) + (aB_mat[2,3] * aLambda[1,2]) + (aB_mat[3,3] * aLambda[1,3]) + (aB_mat[4,3] * aLambda[1,4]) + (aB_mat[5,3] * aLambda[1,5]) + (aB_mat[6,3] * aLambda[1,6]) + (aB_mat[7,3] * aLambda[1,7]) + (aB_mat[8,3] * aLambda[1,8]));
rTmp_Term := aU_seq[1,3] - (rMPC_StepSize_alpha * rTmp_Grad);
(* Apply Box Saturation Limits *)
rTmp_Term := MAX(arU_BoxMin[3], MIN(arU_BoxMax[3], rTmp_Term));
(* Apply Actuator Slew Rate Limiter *)
rTmp_DeltaU := rTmp_Term - arU_prev[3];
IF rTmp_DeltaU > arU_SlewMax[3] THEN
    aU_seq[1,3] := arU_prev[3] + arU_SlewMax[3];
ELSIF rTmp_DeltaU < (-arU_SlewMax[3]) THEN
    aU_seq[1,3] := arU_prev[3] - arU_SlewMax[3];
ELSE
    aU_seq[1,3] := rTmp_Term;
END_IF;
rTmp_Grad := (aR_diag[4] * (aU_seq[1,4] - arU_ref[4])) + (aR_delta_diag[4] * (aU_seq[1,4] - arU_prev[4])) + ((aB_mat[1,4] * aLambda[1,1]) + (aB_mat[2,4] * aLambda[1,2]) + (aB_mat[3,4] * aLambda[1,3]) + (aB_mat[4,4] * aLambda[1,4]) + (aB_mat[5,4] * aLambda[1,5]) + (aB_mat[6,4] * aLambda[1,6]) + (aB_mat[7,4] * aLambda[1,7]) + (aB_mat[8,4] * aLambda[1,8]));
rTmp_Term := aU_seq[1,4] - (rMPC_StepSize_alpha * rTmp_Grad);
(* Apply Box Saturation Limits *)
rTmp_Term := MAX(arU_BoxMin[4], MIN(arU_BoxMax[4], rTmp_Term));
(* Apply Actuator Slew Rate Limiter *)
rTmp_DeltaU := rTmp_Term - arU_prev[4];
IF rTmp_DeltaU > arU_SlewMax[4] THEN
    aU_seq[1,4] := arU_prev[4] + arU_SlewMax[4];
ELSIF rTmp_DeltaU < (-arU_SlewMax[4]) THEN
    aU_seq[1,4] := arU_prev[4] - arU_SlewMax[4];
ELSE
    aU_seq[1,4] := rTmp_Term;
END_IF;
rTmp_Grad := (aR_diag[5] * (aU_seq[1,5] - arU_ref[5])) + (aR_delta_diag[5] * (aU_seq[1,5] - arU_prev[5])) + ((aB_mat[1,5] * aLambda[1,1]) + (aB_mat[2,5] * aLambda[1,2]) + (aB_mat[3,5] * aLambda[1,3]) + (aB_mat[4,5] * aLambda[1,4]) + (aB_mat[5,5] * aLambda[1,5]) + (aB_mat[6,5] * aLambda[1,6]) + (aB_mat[7,5] * aLambda[1,7]) + (aB_mat[8,5] * aLambda[1,8]));
rTmp_Term := aU_seq[1,5] - (rMPC_StepSize_alpha * rTmp_Grad);
(* Apply Box Saturation Limits *)
rTmp_Term := MAX(arU_BoxMin[5], MIN(arU_BoxMax[5], rTmp_Term));
(* Apply Actuator Slew Rate Limiter *)
rTmp_DeltaU := rTmp_Term - arU_prev[5];
IF rTmp_DeltaU > arU_SlewMax[5] THEN
    aU_seq[1,5] := arU_prev[5] + arU_SlewMax[5];
ELSIF rTmp_DeltaU < (-arU_SlewMax[5]) THEN
    aU_seq[1,5] := arU_prev[5] - arU_SlewMax[5];
ELSE
    aU_seq[1,5] := rTmp_Term;
END_IF;
rTmp_Grad := (aR_diag[6] * (aU_seq[1,6] - arU_ref[6])) + (aR_delta_diag[6] * (aU_seq[1,6] - arU_prev[6])) + ((aB_mat[1,6] * aLambda[1,1]) + (aB_mat[2,6] * aLambda[1,2]) + (aB_mat[3,6] * aLambda[1,3]) + (aB_mat[4,6] * aLambda[1,4]) + (aB_mat[5,6] * aLambda[1,5]) + (aB_mat[6,6] * aLambda[1,6]) + (aB_mat[7,6] * aLambda[1,7]) + (aB_mat[8,6] * aLambda[1,8]));
rTmp_Term := aU_seq[1,6] - (rMPC_StepSize_alpha * rTmp_Grad);
(* Apply Box Saturation Limits *)
rTmp_Term := MAX(arU_BoxMin[6], MIN(arU_BoxMax[6], rTmp_Term));
(* Apply Actuator Slew Rate Limiter *)
rTmp_DeltaU := rTmp_Term - arU_prev[6];
IF rTmp_DeltaU > arU_SlewMax[6] THEN
    aU_seq[1,6] := arU_prev[6] + arU_SlewMax[6];
ELSIF rTmp_DeltaU < (-arU_SlewMax[6]) THEN
    aU_seq[1,6] := arU_prev[6] - arU_SlewMax[6];
ELSE
    aU_seq[1,6] := rTmp_Term;
END_IF;

(* Control Horizon Step k = 2 *)
rTmp_Grad := (aR_diag[1] * (aU_seq[2,1] - arU_ref[1])) + (aR_delta_diag[1] * (aU_seq[2,1] - aU_seq[1,1])) + ((aB_mat[1,1] * aLambda[2,1]) + (aB_mat[2,1] * aLambda[2,2]) + (aB_mat[3,1] * aLambda[2,3]) + (aB_mat[4,1] * aLambda[2,4]) + (aB_mat[5,1] * aLambda[2,5]) + (aB_mat[6,1] * aLambda[2,6]) + (aB_mat[7,1] * aLambda[2,7]) + (aB_mat[8,1] * aLambda[2,8]));
rTmp_Term := aU_seq[2,1] - (rMPC_StepSize_alpha * rTmp_Grad);
(* Apply Box Saturation Limits *)
rTmp_Term := MAX(arU_BoxMin[1], MIN(arU_BoxMax[1], rTmp_Term));
(* Apply Actuator Slew Rate Limiter *)
rTmp_DeltaU := rTmp_Term - aU_seq[1,1];
IF rTmp_DeltaU > arU_SlewMax[1] THEN
    aU_seq[2,1] := aU_seq[1,1] + arU_SlewMax[1];
ELSIF rTmp_DeltaU < (-arU_SlewMax[1]) THEN
    aU_seq[2,1] := aU_seq[1,1] - arU_SlewMax[1];
ELSE
    aU_seq[2,1] := rTmp_Term;
END_IF;
rTmp_Grad := (aR_diag[2] * (aU_seq[2,2] - arU_ref[2])) + (aR_delta_diag[2] * (aU_seq[2,2] - aU_seq[1,2])) + ((aB_mat[1,2] * aLambda[2,1]) + (aB_mat[2,2] * aLambda[2,2]) + (aB_mat[3,2] * aLambda[2,3]) + (aB_mat[4,2] * aLambda[2,4]) + (aB_mat[5,2] * aLambda[2,5]) + (aB_mat[6,2] * aLambda[2,6]) + (aB_mat[7,2] * aLambda[2,7]) + (aB_mat[8,2] * aLambda[2,8]));
rTmp_Term := aU_seq[2,2] - (rMPC_StepSize_alpha * rTmp_Grad);
(* Apply Box Saturation Limits *)
rTmp_Term := MAX(arU_BoxMin[2], MIN(arU_BoxMax[2], rTmp_Term));
(* Apply Actuator Slew Rate Limiter *)
rTmp_DeltaU := rTmp_Term - aU_seq[1,2];
IF rTmp_DeltaU > arU_SlewMax[2] THEN
    aU_seq[2,2] := aU_seq[1,2] + arU_SlewMax[2];
ELSIF rTmp_DeltaU < (-arU_SlewMax[2]) THEN
    aU_seq[2,2] := aU_seq[1,2] - arU_SlewMax[2];
ELSE
    aU_seq[2,2] := rTmp_Term;
END_IF;
rTmp_Grad := (aR_diag[3] * (aU_seq[2,3] - arU_ref[3])) + (aR_delta_diag[3] * (aU_seq[2,3] - aU_seq[1,3])) + ((aB_mat[1,3] * aLambda[2,1]) + (aB_mat[2,3] * aLambda[2,2]) + (aB_mat[3,3] * aLambda[2,3]) + (aB_mat[4,3] * aLambda[2,4]) + (aB_mat[5,3] * aLambda[2,5]) + (aB_mat[6,3] * aLambda[2,6]) + (aB_mat[7,3] * aLambda[2,7]) + (aB_mat[8,3] * aLambda[2,8]));
rTmp_Term := aU_seq[2,3] - (rMPC_StepSize_alpha * rTmp_Grad);
(* Apply Box Saturation Limits *)
rTmp_Term := MAX(arU_BoxMin[3], MIN(arU_BoxMax[3], rTmp_Term));
(* Apply Actuator Slew Rate Limiter *)
rTmp_DeltaU := rTmp_Term - aU_seq[1,3];
IF rTmp_DeltaU > arU_SlewMax[3] THEN
    aU_seq[2,3] := aU_seq[1,3] + arU_SlewMax[3];
ELSIF rTmp_DeltaU < (-arU_SlewMax[3]) THEN
    aU_seq[2,3] := aU_seq[1,3] - arU_SlewMax[3];
ELSE
    aU_seq[2,3] := rTmp_Term;
END_IF;
rTmp_Grad := (aR_diag[4] * (aU_seq[2,4] - arU_ref[4])) + (aR_delta_diag[4] * (aU_seq[2,4] - aU_seq[1,4])) + ((aB_mat[1,4] * aLambda[2,1]) + (aB_mat[2,4] * aLambda[2,2]) + (aB_mat[3,4] * aLambda[2,3]) + (aB_mat[4,4] * aLambda[2,4]) + (aB_mat[5,4] * aLambda[2,5]) + (aB_mat[6,4] * aLambda[2,6]) + (aB_mat[7,4] * aLambda[2,7]) + (aB_mat[8,4] * aLambda[2,8]));
rTmp_Term := aU_seq[2,4] - (rMPC_StepSize_alpha * rTmp_Grad);
(* Apply Box Saturation Limits *)
rTmp_Term := MAX(arU_BoxMin[4], MIN(arU_BoxMax[4], rTmp_Term));
(* Apply Actuator Slew Rate Limiter *)
rTmp_DeltaU := rTmp_Term - aU_seq[1,4];
IF rTmp_DeltaU > arU_SlewMax[4] THEN
    aU_seq[2,4] := aU_seq[1,4] + arU_SlewMax[4];
ELSIF rTmp_DeltaU < (-arU_SlewMax[4]) THEN
    aU_seq[2,4] := aU_seq[1,4] - arU_SlewMax[4];
ELSE
    aU_seq[2,4] := rTmp_Term;
END_IF;
rTmp_Grad := (aR_diag[5] * (aU_seq[2,5] - arU_ref[5])) + (aR_delta_diag[5] * (aU_seq[2,5] - aU_seq[1,5])) + ((aB_mat[1,5] * aLambda[2,1]) + (aB_mat[2,5] * aLambda[2,2]) + (aB_mat[3,5] * aLambda[2,3]) + (aB_mat[4,5] * aLambda[2,4]) + (aB_mat[5,5] * aLambda[2,5]) + (aB_mat[6,5] * aLambda[2,6]) + (aB_mat[7,5] * aLambda[2,7]) + (aB_mat[8,5] * aLambda[2,8]));
rTmp_Term := aU_seq[2,5] - (rMPC_StepSize_alpha * rTmp_Grad);
(* Apply Box Saturation Limits *)
rTmp_Term := MAX(arU_BoxMin[5], MIN(arU_BoxMax[5], rTmp_Term));
(* Apply Actuator Slew Rate Limiter *)
rTmp_DeltaU := rTmp_Term - aU_seq[1,5];
IF rTmp_DeltaU > arU_SlewMax[5] THEN
    aU_seq[2,5] := aU_seq[1,5] + arU_SlewMax[5];
ELSIF rTmp_DeltaU < (-arU_SlewMax[5]) THEN
    aU_seq[2,5] := aU_seq[1,5] - arU_SlewMax[5];
ELSE
    aU_seq[2,5] := rTmp_Term;
END_IF;
rTmp_Grad := (aR_diag[6] * (aU_seq[2,6] - arU_ref[6])) + (aR_delta_diag[6] * (aU_seq[2,6] - aU_seq[1,6])) + ((aB_mat[1,6] * aLambda[2,1]) + (aB_mat[2,6] * aLambda[2,2]) + (aB_mat[3,6] * aLambda[2,3]) + (aB_mat[4,6] * aLambda[2,4]) + (aB_mat[5,6] * aLambda[2,5]) + (aB_mat[6,6] * aLambda[2,6]) + (aB_mat[7,6] * aLambda[2,7]) + (aB_mat[8,6] * aLambda[2,8]));
rTmp_Term := aU_seq[2,6] - (rMPC_StepSize_alpha * rTmp_Grad);
(* Apply Box Saturation Limits *)
rTmp_Term := MAX(arU_BoxMin[6], MIN(arU_BoxMax[6], rTmp_Term));
(* Apply Actuator Slew Rate Limiter *)
rTmp_DeltaU := rTmp_Term - aU_seq[1,6];
IF rTmp_DeltaU > arU_SlewMax[6] THEN
    aU_seq[2,6] := aU_seq[1,6] + arU_SlewMax[6];
ELSIF rTmp_DeltaU < (-arU_SlewMax[6]) THEN
    aU_seq[2,6] := aU_seq[1,6] - arU_SlewMax[6];
ELSE
    aU_seq[2,6] := rTmp_Term;
END_IF;

(* Control Horizon Step k = 3 *)
rTmp_Grad := (aR_diag[1] * (aU_seq[3,1] - arU_ref[1])) + (aR_delta_diag[1] * (aU_seq[3,1] - aU_seq[2,1])) + ((aB_mat[1,1] * aLambda[3,1]) + (aB_mat[2,1] * aLambda[3,2]) + (aB_mat[3,1] * aLambda[3,3]) + (aB_mat[4,1] * aLambda[3,4]) + (aB_mat[5,1] * aLambda[3,5]) + (aB_mat[6,1] * aLambda[3,6]) + (aB_mat[7,1] * aLambda[3,7]) + (aB_mat[8,1] * aLambda[3,8]));
rTmp_Term := aU_seq[3,1] - (rMPC_StepSize_alpha * rTmp_Grad);
(* Apply Box Saturation Limits *)
rTmp_Term := MAX(arU_BoxMin[1], MIN(arU_BoxMax[1], rTmp_Term));
(* Apply Actuator Slew Rate Limiter *)
rTmp_DeltaU := rTmp_Term - aU_seq[2,1];
IF rTmp_DeltaU > arU_SlewMax[1] THEN
    aU_seq[3,1] := aU_seq[2,1] + arU_SlewMax[1];
ELSIF rTmp_DeltaU < (-arU_SlewMax[1]) THEN
    aU_seq[3,1] := aU_seq[2,1] - arU_SlewMax[1];
ELSE
    aU_seq[3,1] := rTmp_Term;
END_IF;
rTmp_Grad := (aR_diag[2] * (aU_seq[3,2] - arU_ref[2])) + (aR_delta_diag[2] * (aU_seq[3,2] - aU_seq[2,2])) + ((aB_mat[1,2] * aLambda[3,1]) + (aB_mat[2,2] * aLambda[3,2]) + (aB_mat[3,2] * aLambda[3,3]) + (aB_mat[4,2] * aLambda[3,4]) + (aB_mat[5,2] * aLambda[3,5]) + (aB_mat[6,2] * aLambda[3,6]) + (aB_mat[7,2] * aLambda[3,7]) + (aB_mat[8,2] * aLambda[3,8]));
rTmp_Term := aU_seq[3,2] - (rMPC_StepSize_alpha * rTmp_Grad);
(* Apply Box Saturation Limits *)
rTmp_Term := MAX(arU_BoxMin[2], MIN(arU_BoxMax[2], rTmp_Term));
(* Apply Actuator Slew Rate Limiter *)
rTmp_DeltaU := rTmp_Term - aU_seq[2,2];
IF rTmp_DeltaU > arU_SlewMax[2] THEN
    aU_seq[3,2] := aU_seq[2,2] + arU_SlewMax[2];
ELSIF rTmp_DeltaU < (-arU_SlewMax[2]) THEN
    aU_seq[3,2] := aU_seq[2,2] - arU_SlewMax[2];
ELSE
    aU_seq[3,2] := rTmp_Term;
END_IF;
rTmp_Grad := (aR_diag[3] * (aU_seq[3,3] - arU_ref[3])) + (aR_delta_diag[3] * (aU_seq[3,3] - aU_seq[2,3])) + ((aB_mat[1,3] * aLambda[3,1]) + (aB_mat[2,3] * aLambda[3,2]) + (aB_mat[3,3] * aLambda[3,3]) + (aB_mat[4,3] * aLambda[3,4]) + (aB_mat[5,3] * aLambda[3,5]) + (aB_mat[6,3] * aLambda[3,6]) + (aB_mat[7,3] * aLambda[3,7]) + (aB_mat[8,3] * aLambda[3,8]));
rTmp_Term := aU_seq[3,3] - (rMPC_StepSize_alpha * rTmp_Grad);
(* Apply Box Saturation Limits *)
rTmp_Term := MAX(arU_BoxMin[3], MIN(arU_BoxMax[3], rTmp_Term));
(* Apply Actuator Slew Rate Limiter *)
rTmp_DeltaU := rTmp_Term - aU_seq[2,3];
IF rTmp_DeltaU > arU_SlewMax[3] THEN
    aU_seq[3,3] := aU_seq[2,3] + arU_SlewMax[3];
ELSIF rTmp_DeltaU < (-arU_SlewMax[3]) THEN
    aU_seq[3,3] := aU_seq[2,3] - arU_SlewMax[3];
ELSE
    aU_seq[3,3] := rTmp_Term;
END_IF;
rTmp_Grad := (aR_diag[4] * (aU_seq[3,4] - arU_ref[4])) + (aR_delta_diag[4] * (aU_seq[3,4] - aU_seq[2,4])) + ((aB_mat[1,4] * aLambda[3,1]) + (aB_mat[2,4] * aLambda[3,2]) + (aB_mat[3,4] * aLambda[3,3]) + (aB_mat[4,4] * aLambda[3,4]) + (aB_mat[5,4] * aLambda[3,5]) + (aB_mat[6,4] * aLambda[3,6]) + (aB_mat[7,4] * aLambda[3,7]) + (aB_mat[8,4] * aLambda[3,8]));
rTmp_Term := aU_seq[3,4] - (rMPC_StepSize_alpha * rTmp_Grad);
(* Apply Box Saturation Limits *)
rTmp_Term := MAX(arU_BoxMin[4], MIN(arU_BoxMax[4], rTmp_Term));
(* Apply Actuator Slew Rate Limiter *)
rTmp_DeltaU := rTmp_Term - aU_seq[2,4];
IF rTmp_DeltaU > arU_SlewMax[4] THEN
    aU_seq[3,4] := aU_seq[2,4] + arU_SlewMax[4];
ELSIF rTmp_DeltaU < (-arU_SlewMax[4]) THEN
    aU_seq[3,4] := aU_seq[2,4] - arU_SlewMax[4];
ELSE
    aU_seq[3,4] := rTmp_Term;
END_IF;
rTmp_Grad := (aR_diag[5] * (aU_seq[3,5] - arU_ref[5])) + (aR_delta_diag[5] * (aU_seq[3,5] - aU_seq[2,5])) + ((aB_mat[1,5] * aLambda[3,1]) + (aB_mat[2,5] * aLambda[3,2]) + (aB_mat[3,5] * aLambda[3,3]) + (aB_mat[4,5] * aLambda[3,4]) + (aB_mat[5,5] * aLambda[3,5]) + (aB_mat[6,5] * aLambda[3,6]) + (aB_mat[7,5] * aLambda[3,7]) + (aB_mat[8,5] * aLambda[3,8]));
rTmp_Term := aU_seq[3,5] - (rMPC_StepSize_alpha * rTmp_Grad);
(* Apply Box Saturation Limits *)
rTmp_Term := MAX(arU_BoxMin[5], MIN(arU_BoxMax[5], rTmp_Term));
(* Apply Actuator Slew Rate Limiter *)
rTmp_DeltaU := rTmp_Term - aU_seq[2,5];
IF rTmp_DeltaU > arU_SlewMax[5] THEN
    aU_seq[3,5] := aU_seq[2,5] + arU_SlewMax[5];
ELSIF rTmp_DeltaU < (-arU_SlewMax[5]) THEN
    aU_seq[3,5] := aU_seq[2,5] - arU_SlewMax[5];
ELSE
    aU_seq[3,5] := rTmp_Term;
END_IF;
rTmp_Grad := (aR_diag[6] * (aU_seq[3,6] - arU_ref[6])) + (aR_delta_diag[6] * (aU_seq[3,6] - aU_seq[2,6])) + ((aB_mat[1,6] * aLambda[3,1]) + (aB_mat[2,6] * aLambda[3,2]) + (aB_mat[3,6] * aLambda[3,3]) + (aB_mat[4,6] * aLambda[3,4]) + (aB_mat[5,6] * aLambda[3,5]) + (aB_mat[6,6] * aLambda[3,6]) + (aB_mat[7,6] * aLambda[3,7]) + (aB_mat[8,6] * aLambda[3,8]));
rTmp_Term := aU_seq[3,6] - (rMPC_StepSize_alpha * rTmp_Grad);
(* Apply Box Saturation Limits *)
rTmp_Term := MAX(arU_BoxMin[6], MIN(arU_BoxMax[6], rTmp_Term));
(* Apply Actuator Slew Rate Limiter *)
rTmp_DeltaU := rTmp_Term - aU_seq[2,6];
IF rTmp_DeltaU > arU_SlewMax[6] THEN
    aU_seq[3,6] := aU_seq[2,6] + arU_SlewMax[6];
ELSIF rTmp_DeltaU < (-arU_SlewMax[6]) THEN
    aU_seq[3,6] := aU_seq[2,6] - arU_SlewMax[6];
ELSE
    aU_seq[3,6] := rTmp_Term;
END_IF;

(* Control Horizon Step k = 4 *)
rTmp_Grad := (aR_diag[1] * (aU_seq[4,1] - arU_ref[1])) + (aR_delta_diag[1] * (aU_seq[4,1] - aU_seq[3,1])) + ((aB_mat[1,1] * aLambda[4,1]) + (aB_mat[2,1] * aLambda[4,2]) + (aB_mat[3,1] * aLambda[4,3]) + (aB_mat[4,1] * aLambda[4,4]) + (aB_mat[5,1] * aLambda[4,5]) + (aB_mat[6,1] * aLambda[4,6]) + (aB_mat[7,1] * aLambda[4,7]) + (aB_mat[8,1] * aLambda[4,8]));
rTmp_Term := aU_seq[4,1] - (rMPC_StepSize_alpha * rTmp_Grad);
(* Apply Box Saturation Limits *)
rTmp_Term := MAX(arU_BoxMin[1], MIN(arU_BoxMax[1], rTmp_Term));
(* Apply Actuator Slew Rate Limiter *)
rTmp_DeltaU := rTmp_Term - aU_seq[3,1];
IF rTmp_DeltaU > arU_SlewMax[1] THEN
    aU_seq[4,1] := aU_seq[3,1] + arU_SlewMax[1];
ELSIF rTmp_DeltaU < (-arU_SlewMax[1]) THEN
    aU_seq[4,1] := aU_seq[3,1] - arU_SlewMax[1];
ELSE
    aU_seq[4,1] := rTmp_Term;
END_IF;
rTmp_Grad := (aR_diag[2] * (aU_seq[4,2] - arU_ref[2])) + (aR_delta_diag[2] * (aU_seq[4,2] - aU_seq[3,2])) + ((aB_mat[1,2] * aLambda[4,1]) + (aB_mat[2,2] * aLambda[4,2]) + (aB_mat[3,2] * aLambda[4,3]) + (aB_mat[4,2] * aLambda[4,4]) + (aB_mat[5,2] * aLambda[4,5]) + (aB_mat[6,2] * aLambda[4,6]) + (aB_mat[7,2] * aLambda[4,7]) + (aB_mat[8,2] * aLambda[4,8]));
rTmp_Term := aU_seq[4,2] - (rMPC_StepSize_alpha * rTmp_Grad);
(* Apply Box Saturation Limits *)
rTmp_Term := MAX(arU_BoxMin[2], MIN(arU_BoxMax[2], rTmp_Term));
(* Apply Actuator Slew Rate Limiter *)
rTmp_DeltaU := rTmp_Term - aU_seq[3,2];
IF rTmp_DeltaU > arU_SlewMax[2] THEN
    aU_seq[4,2] := aU_seq[3,2] + arU_SlewMax[2];
ELSIF rTmp_DeltaU < (-arU_SlewMax[2]) THEN
    aU_seq[4,2] := aU_seq[3,2] - arU_SlewMax[2];
ELSE
    aU_seq[4,2] := rTmp_Term;
END_IF;
rTmp_Grad := (aR_diag[3] * (aU_seq[4,3] - arU_ref[3])) + (aR_delta_diag[3] * (aU_seq[4,3] - aU_seq[3,3])) + ((aB_mat[1,3] * aLambda[4,1]) + (aB_mat[2,3] * aLambda[4,2]) + (aB_mat[3,3] * aLambda[4,3]) + (aB_mat[4,3] * aLambda[4,4]) + (aB_mat[5,3] * aLambda[4,5]) + (aB_mat[6,3] * aLambda[4,6]) + (aB_mat[7,3] * aLambda[4,7]) + (aB_mat[8,3] * aLambda[4,8]));
rTmp_Term := aU_seq[4,3] - (rMPC_StepSize_alpha * rTmp_Grad);
(* Apply Box Saturation Limits *)
rTmp_Term := MAX(arU_BoxMin[3], MIN(arU_BoxMax[3], rTmp_Term));
(* Apply Actuator Slew Rate Limiter *)
rTmp_DeltaU := rTmp_Term - aU_seq[3,3];
IF rTmp_DeltaU > arU_SlewMax[3] THEN
    aU_seq[4,3] := aU_seq[3,3] + arU_SlewMax[3];
ELSIF rTmp_DeltaU < (-arU_SlewMax[3]) THEN
    aU_seq[4,3] := aU_seq[3,3] - arU_SlewMax[3];
ELSE
    aU_seq[4,3] := rTmp_Term;
END_IF;
rTmp_Grad := (aR_diag[4] * (aU_seq[4,4] - arU_ref[4])) + (aR_delta_diag[4] * (aU_seq[4,4] - aU_seq[3,4])) + ((aB_mat[1,4] * aLambda[4,1]) + (aB_mat[2,4] * aLambda[4,2]) + (aB_mat[3,4] * aLambda[4,3]) + (aB_mat[4,4] * aLambda[4,4]) + (aB_mat[5,4] * aLambda[4,5]) + (aB_mat[6,4] * aLambda[4,6]) + (aB_mat[7,4] * aLambda[4,7]) + (aB_mat[8,4] * aLambda[4,8]));
rTmp_Term := aU_seq[4,4] - (rMPC_StepSize_alpha * rTmp_Grad);
(* Apply Box Saturation Limits *)
rTmp_Term := MAX(arU_BoxMin[4], MIN(arU_BoxMax[4], rTmp_Term));
(* Apply Actuator Slew Rate Limiter *)
rTmp_DeltaU := rTmp_Term - aU_seq[3,4];
IF rTmp_DeltaU > arU_SlewMax[4] THEN
    aU_seq[4,4] := aU_seq[3,4] + arU_SlewMax[4];
ELSIF rTmp_DeltaU < (-arU_SlewMax[4]) THEN
    aU_seq[4,4] := aU_seq[3,4] - arU_SlewMax[4];
ELSE
    aU_seq[4,4] := rTmp_Term;
END_IF;
rTmp_Grad := (aR_diag[5] * (aU_seq[4,5] - arU_ref[5])) + (aR_delta_diag[5] * (aU_seq[4,5] - aU_seq[3,5])) + ((aB_mat[1,5] * aLambda[4,1]) + (aB_mat[2,5] * aLambda[4,2]) + (aB_mat[3,5] * aLambda[4,3]) + (aB_mat[4,5] * aLambda[4,4]) + (aB_mat[5,5] * aLambda[4,5]) + (aB_mat[6,5] * aLambda[4,6]) + (aB_mat[7,5] * aLambda[4,7]) + (aB_mat[8,5] * aLambda[4,8]));
rTmp_Term := aU_seq[4,5] - (rMPC_StepSize_alpha * rTmp_Grad);
(* Apply Box Saturation Limits *)
rTmp_Term := MAX(arU_BoxMin[5], MIN(arU_BoxMax[5], rTmp_Term));
(* Apply Actuator Slew Rate Limiter *)
rTmp_DeltaU := rTmp_Term - aU_seq[3,5];
IF rTmp_DeltaU > arU_SlewMax[5] THEN
    aU_seq[4,5] := aU_seq[3,5] + arU_SlewMax[5];
ELSIF rTmp_DeltaU < (-arU_SlewMax[5]) THEN
    aU_seq[4,5] := aU_seq[3,5] - arU_SlewMax[5];
ELSE
    aU_seq[4,5] := rTmp_Term;
END_IF;
rTmp_Grad := (aR_diag[6] * (aU_seq[4,6] - arU_ref[6])) + (aR_delta_diag[6] * (aU_seq[4,6] - aU_seq[3,6])) + ((aB_mat[1,6] * aLambda[4,1]) + (aB_mat[2,6] * aLambda[4,2]) + (aB_mat[3,6] * aLambda[4,3]) + (aB_mat[4,6] * aLambda[4,4]) + (aB_mat[5,6] * aLambda[4,5]) + (aB_mat[6,6] * aLambda[4,6]) + (aB_mat[7,6] * aLambda[4,7]) + (aB_mat[8,6] * aLambda[4,8]));
rTmp_Term := aU_seq[4,6] - (rMPC_StepSize_alpha * rTmp_Grad);
(* Apply Box Saturation Limits *)
rTmp_Term := MAX(arU_BoxMin[6], MIN(arU_BoxMax[6], rTmp_Term));
(* Apply Actuator Slew Rate Limiter *)
rTmp_DeltaU := rTmp_Term - aU_seq[3,6];
IF rTmp_DeltaU > arU_SlewMax[6] THEN
    aU_seq[4,6] := aU_seq[3,6] + arU_SlewMax[6];
ELSIF rTmp_DeltaU < (-arU_SlewMax[6]) THEN
    aU_seq[4,6] := aU_seq[3,6] - arU_SlewMax[6];
ELSE
    aU_seq[4,6] := rTmp_Term;
END_IF;

(* Control Horizon Step k = 5 *)
rTmp_Grad := (aR_diag[1] * (aU_seq[5,1] - arU_ref[1])) + (aR_delta_diag[1] * (aU_seq[5,1] - aU_seq[4,1])) + ((aB_mat[1,1] * aLambda[5,1]) + (aB_mat[2,1] * aLambda[5,2]) + (aB_mat[3,1] * aLambda[5,3]) + (aB_mat[4,1] * aLambda[5,4]) + (aB_mat[5,1] * aLambda[5,5]) + (aB_mat[6,1] * aLambda[5,6]) + (aB_mat[7,1] * aLambda[5,7]) + (aB_mat[8,1] * aLambda[5,8]));
rTmp_Term := aU_seq[5,1] - (rMPC_StepSize_alpha * rTmp_Grad);
(* Apply Box Saturation Limits *)
rTmp_Term := MAX(arU_BoxMin[1], MIN(arU_BoxMax[1], rTmp_Term));
(* Apply Actuator Slew Rate Limiter *)
rTmp_DeltaU := rTmp_Term - aU_seq[4,1];
IF rTmp_DeltaU > arU_SlewMax[1] THEN
    aU_seq[5,1] := aU_seq[4,1] + arU_SlewMax[1];
ELSIF rTmp_DeltaU < (-arU_SlewMax[1]) THEN
    aU_seq[5,1] := aU_seq[4,1] - arU_SlewMax[1];
ELSE
    aU_seq[5,1] := rTmp_Term;
END_IF;
rTmp_Grad := (aR_diag[2] * (aU_seq[5,2] - arU_ref[2])) + (aR_delta_diag[2] * (aU_seq[5,2] - aU_seq[4,2])) + ((aB_mat[1,2] * aLambda[5,1]) + (aB_mat[2,2] * aLambda[5,2]) + (aB_mat[3,2] * aLambda[5,3]) + (aB_mat[4,2] * aLambda[5,4]) + (aB_mat[5,2] * aLambda[5,5]) + (aB_mat[6,2] * aLambda[5,6]) + (aB_mat[7,2] * aLambda[5,7]) + (aB_mat[8,2] * aLambda[5,8]));
rTmp_Term := aU_seq[5,2] - (rMPC_StepSize_alpha * rTmp_Grad);
(* Apply Box Saturation Limits *)
rTmp_Term := MAX(arU_BoxMin[2], MIN(arU_BoxMax[2], rTmp_Term));
(* Apply Actuator Slew Rate Limiter *)
rTmp_DeltaU := rTmp_Term - aU_seq[4,2];
IF rTmp_DeltaU > arU_SlewMax[2] THEN
    aU_seq[5,2] := aU_seq[4,2] + arU_SlewMax[2];
ELSIF rTmp_DeltaU < (-arU_SlewMax[2]) THEN
    aU_seq[5,2] := aU_seq[4,2] - arU_SlewMax[2];
ELSE
    aU_seq[5,2] := rTmp_Term;
END_IF;
rTmp_Grad := (aR_diag[3] * (aU_seq[5,3] - arU_ref[3])) + (aR_delta_diag[3] * (aU_seq[5,3] - aU_seq[4,3])) + ((aB_mat[1,3] * aLambda[5,1]) + (aB_mat[2,3] * aLambda[5,2]) + (aB_mat[3,3] * aLambda[5,3]) + (aB_mat[4,3] * aLambda[5,4]) + (aB_mat[5,3] * aLambda[5,5]) + (aB_mat[6,3] * aLambda[5,6]) + (aB_mat[7,3] * aLambda[5,7]) + (aB_mat[8,3] * aLambda[5,8]));
rTmp_Term := aU_seq[5,3] - (rMPC_StepSize_alpha * rTmp_Grad);
(* Apply Box Saturation Limits *)
rTmp_Term := MAX(arU_BoxMin[3], MIN(arU_BoxMax[3], rTmp_Term));
(* Apply Actuator Slew Rate Limiter *)
rTmp_DeltaU := rTmp_Term - aU_seq[4,3];
IF rTmp_DeltaU > arU_SlewMax[3] THEN
    aU_seq[5,3] := aU_seq[4,3] + arU_SlewMax[3];
ELSIF rTmp_DeltaU < (-arU_SlewMax[3]) THEN
    aU_seq[5,3] := aU_seq[4,3] - arU_SlewMax[3];
ELSE
    aU_seq[5,3] := rTmp_Term;
END_IF;
rTmp_Grad := (aR_diag[4] * (aU_seq[5,4] - arU_ref[4])) + (aR_delta_diag[4] * (aU_seq[5,4] - aU_seq[4,4])) + ((aB_mat[1,4] * aLambda[5,1]) + (aB_mat[2,4] * aLambda[5,2]) + (aB_mat[3,4] * aLambda[5,3]) + (aB_mat[4,4] * aLambda[5,4]) + (aB_mat[5,4] * aLambda[5,5]) + (aB_mat[6,4] * aLambda[5,6]) + (aB_mat[7,4] * aLambda[5,7]) + (aB_mat[8,4] * aLambda[5,8]));
rTmp_Term := aU_seq[5,4] - (rMPC_StepSize_alpha * rTmp_Grad);
(* Apply Box Saturation Limits *)
rTmp_Term := MAX(arU_BoxMin[4], MIN(arU_BoxMax[4], rTmp_Term));
(* Apply Actuator Slew Rate Limiter *)
rTmp_DeltaU := rTmp_Term - aU_seq[4,4];
IF rTmp_DeltaU > arU_SlewMax[4] THEN
    aU_seq[5,4] := aU_seq[4,4] + arU_SlewMax[4];
ELSIF rTmp_DeltaU < (-arU_SlewMax[4]) THEN
    aU_seq[5,4] := aU_seq[4,4] - arU_SlewMax[4];
ELSE
    aU_seq[5,4] := rTmp_Term;
END_IF;
rTmp_Grad := (aR_diag[5] * (aU_seq[5,5] - arU_ref[5])) + (aR_delta_diag[5] * (aU_seq[5,5] - aU_seq[4,5])) + ((aB_mat[1,5] * aLambda[5,1]) + (aB_mat[2,5] * aLambda[5,2]) + (aB_mat[3,5] * aLambda[5,3]) + (aB_mat[4,5] * aLambda[5,4]) + (aB_mat[5,5] * aLambda[5,5]) + (aB_mat[6,5] * aLambda[5,6]) + (aB_mat[7,5] * aLambda[5,7]) + (aB_mat[8,5] * aLambda[5,8]));
rTmp_Term := aU_seq[5,5] - (rMPC_StepSize_alpha * rTmp_Grad);
(* Apply Box Saturation Limits *)
rTmp_Term := MAX(arU_BoxMin[5], MIN(arU_BoxMax[5], rTmp_Term));
(* Apply Actuator Slew Rate Limiter *)
rTmp_DeltaU := rTmp_Term - aU_seq[4,5];
IF rTmp_DeltaU > arU_SlewMax[5] THEN
    aU_seq[5,5] := aU_seq[4,5] + arU_SlewMax[5];
ELSIF rTmp_DeltaU < (-arU_SlewMax[5]) THEN
    aU_seq[5,5] := aU_seq[4,5] - arU_SlewMax[5];
ELSE
    aU_seq[5,5] := rTmp_Term;
END_IF;
rTmp_Grad := (aR_diag[6] * (aU_seq[5,6] - arU_ref[6])) + (aR_delta_diag[6] * (aU_seq[5,6] - aU_seq[4,6])) + ((aB_mat[1,6] * aLambda[5,1]) + (aB_mat[2,6] * aLambda[5,2]) + (aB_mat[3,6] * aLambda[5,3]) + (aB_mat[4,6] * aLambda[5,4]) + (aB_mat[5,6] * aLambda[5,5]) + (aB_mat[6,6] * aLambda[5,6]) + (aB_mat[7,6] * aLambda[5,7]) + (aB_mat[8,6] * aLambda[5,8]));
rTmp_Term := aU_seq[5,6] - (rMPC_StepSize_alpha * rTmp_Grad);
(* Apply Box Saturation Limits *)
rTmp_Term := MAX(arU_BoxMin[6], MIN(arU_BoxMax[6], rTmp_Term));
(* Apply Actuator Slew Rate Limiter *)
rTmp_DeltaU := rTmp_Term - aU_seq[4,6];
IF rTmp_DeltaU > arU_SlewMax[6] THEN
    aU_seq[5,6] := aU_seq[4,6] + arU_SlewMax[6];
ELSIF rTmp_DeltaU < (-arU_SlewMax[6]) THEN
    aU_seq[5,6] := aU_seq[4,6] - arU_SlewMax[6];
ELSE
    aU_seq[5,6] := rTmp_Term;
END_IF;

(* Control Horizon Step k = 6 *)
rTmp_Grad := (aR_diag[1] * (aU_seq[6,1] - arU_ref[1])) + (aR_delta_diag[1] * (aU_seq[6,1] - aU_seq[5,1])) + ((aB_mat[1,1] * aLambda[6,1]) + (aB_mat[2,1] * aLambda[6,2]) + (aB_mat[3,1] * aLambda[6,3]) + (aB_mat[4,1] * aLambda[6,4]) + (aB_mat[5,1] * aLambda[6,5]) + (aB_mat[6,1] * aLambda[6,6]) + (aB_mat[7,1] * aLambda[6,7]) + (aB_mat[8,1] * aLambda[6,8]));
rTmp_Term := aU_seq[6,1] - (rMPC_StepSize_alpha * rTmp_Grad);
(* Apply Box Saturation Limits *)
rTmp_Term := MAX(arU_BoxMin[1], MIN(arU_BoxMax[1], rTmp_Term));
(* Apply Actuator Slew Rate Limiter *)
rTmp_DeltaU := rTmp_Term - aU_seq[5,1];
IF rTmp_DeltaU > arU_SlewMax[1] THEN
    aU_seq[6,1] := aU_seq[5,1] + arU_SlewMax[1];
ELSIF rTmp_DeltaU < (-arU_SlewMax[1]) THEN
    aU_seq[6,1] := aU_seq[5,1] - arU_SlewMax[1];
ELSE
    aU_seq[6,1] := rTmp_Term;
END_IF;
rTmp_Grad := (aR_diag[2] * (aU_seq[6,2] - arU_ref[2])) + (aR_delta_diag[2] * (aU_seq[6,2] - aU_seq[5,2])) + ((aB_mat[1,2] * aLambda[6,1]) + (aB_mat[2,2] * aLambda[6,2]) + (aB_mat[3,2] * aLambda[6,3]) + (aB_mat[4,2] * aLambda[6,4]) + (aB_mat[5,2] * aLambda[6,5]) + (aB_mat[6,2] * aLambda[6,6]) + (aB_mat[7,2] * aLambda[6,7]) + (aB_mat[8,2] * aLambda[6,8]));
rTmp_Term := aU_seq[6,2] - (rMPC_StepSize_alpha * rTmp_Grad);
(* Apply Box Saturation Limits *)
rTmp_Term := MAX(arU_BoxMin[2], MIN(arU_BoxMax[2], rTmp_Term));
(* Apply Actuator Slew Rate Limiter *)
rTmp_DeltaU := rTmp_Term - aU_seq[5,2];
IF rTmp_DeltaU > arU_SlewMax[2] THEN
    aU_seq[6,2] := aU_seq[5,2] + arU_SlewMax[2];
ELSIF rTmp_DeltaU < (-arU_SlewMax[2]) THEN
    aU_seq[6,2] := aU_seq[5,2] - arU_SlewMax[2];
ELSE
    aU_seq[6,2] := rTmp_Term;
END_IF;
rTmp_Grad := (aR_diag[3] * (aU_seq[6,3] - arU_ref[3])) + (aR_delta_diag[3] * (aU_seq[6,3] - aU_seq[5,3])) + ((aB_mat[1,3] * aLambda[6,1]) + (aB_mat[2,3] * aLambda[6,2]) + (aB_mat[3,3] * aLambda[6,3]) + (aB_mat[4,3] * aLambda[6,4]) + (aB_mat[5,3] * aLambda[6,5]) + (aB_mat[6,3] * aLambda[6,6]) + (aB_mat[7,3] * aLambda[6,7]) + (aB_mat[8,3] * aLambda[6,8]));
rTmp_Term := aU_seq[6,3] - (rMPC_StepSize_alpha * rTmp_Grad);
(* Apply Box Saturation Limits *)
rTmp_Term := MAX(arU_BoxMin[3], MIN(arU_BoxMax[3], rTmp_Term));
(* Apply Actuator Slew Rate Limiter *)
rTmp_DeltaU := rTmp_Term - aU_seq[5,3];
IF rTmp_DeltaU > arU_SlewMax[3] THEN
    aU_seq[6,3] := aU_seq[5,3] + arU_SlewMax[3];
ELSIF rTmp_DeltaU < (-arU_SlewMax[3]) THEN
    aU_seq[6,3] := aU_seq[5,3] - arU_SlewMax[3];
ELSE
    aU_seq[6,3] := rTmp_Term;
END_IF;
rTmp_Grad := (aR_diag[4] * (aU_seq[6,4] - arU_ref[4])) + (aR_delta_diag[4] * (aU_seq[6,4] - aU_seq[5,4])) + ((aB_mat[1,4] * aLambda[6,1]) + (aB_mat[2,4] * aLambda[6,2]) + (aB_mat[3,4] * aLambda[6,3]) + (aB_mat[4,4] * aLambda[6,4]) + (aB_mat[5,4] * aLambda[6,5]) + (aB_mat[6,4] * aLambda[6,6]) + (aB_mat[7,4] * aLambda[6,7]) + (aB_mat[8,4] * aLambda[6,8]));
rTmp_Term := aU_seq[6,4] - (rMPC_StepSize_alpha * rTmp_Grad);
(* Apply Box Saturation Limits *)
rTmp_Term := MAX(arU_BoxMin[4], MIN(arU_BoxMax[4], rTmp_Term));
(* Apply Actuator Slew Rate Limiter *)
rTmp_DeltaU := rTmp_Term - aU_seq[5,4];
IF rTmp_DeltaU > arU_SlewMax[4] THEN
    aU_seq[6,4] := aU_seq[5,4] + arU_SlewMax[4];
ELSIF rTmp_DeltaU < (-arU_SlewMax[4]) THEN
    aU_seq[6,4] := aU_seq[5,4] - arU_SlewMax[4];
ELSE
    aU_seq[6,4] := rTmp_Term;
END_IF;
rTmp_Grad := (aR_diag[5] * (aU_seq[6,5] - arU_ref[5])) + (aR_delta_diag[5] * (aU_seq[6,5] - aU_seq[5,5])) + ((aB_mat[1,5] * aLambda[6,1]) + (aB_mat[2,5] * aLambda[6,2]) + (aB_mat[3,5] * aLambda[6,3]) + (aB_mat[4,5] * aLambda[6,4]) + (aB_mat[5,5] * aLambda[6,5]) + (aB_mat[6,5] * aLambda[6,6]) + (aB_mat[7,5] * aLambda[6,7]) + (aB_mat[8,5] * aLambda[6,8]));
rTmp_Term := aU_seq[6,5] - (rMPC_StepSize_alpha * rTmp_Grad);
(* Apply Box Saturation Limits *)
rTmp_Term := MAX(arU_BoxMin[5], MIN(arU_BoxMax[5], rTmp_Term));
(* Apply Actuator Slew Rate Limiter *)
rTmp_DeltaU := rTmp_Term - aU_seq[5,5];
IF rTmp_DeltaU > arU_SlewMax[5] THEN
    aU_seq[6,5] := aU_seq[5,5] + arU_SlewMax[5];
ELSIF rTmp_DeltaU < (-arU_SlewMax[5]) THEN
    aU_seq[6,5] := aU_seq[5,5] - arU_SlewMax[5];
ELSE
    aU_seq[6,5] := rTmp_Term;
END_IF;
rTmp_Grad := (aR_diag[6] * (aU_seq[6,6] - arU_ref[6])) + (aR_delta_diag[6] * (aU_seq[6,6] - aU_seq[5,6])) + ((aB_mat[1,6] * aLambda[6,1]) + (aB_mat[2,6] * aLambda[6,2]) + (aB_mat[3,6] * aLambda[6,3]) + (aB_mat[4,6] * aLambda[6,4]) + (aB_mat[5,6] * aLambda[6,5]) + (aB_mat[6,6] * aLambda[6,6]) + (aB_mat[7,6] * aLambda[6,7]) + (aB_mat[8,6] * aLambda[6,8]));
rTmp_Term := aU_seq[6,6] - (rMPC_StepSize_alpha * rTmp_Grad);
(* Apply Box Saturation Limits *)
rTmp_Term := MAX(arU_BoxMin[6], MIN(arU_BoxMax[6], rTmp_Term));
(* Apply Actuator Slew Rate Limiter *)
rTmp_DeltaU := rTmp_Term - aU_seq[5,6];
IF rTmp_DeltaU > arU_SlewMax[6] THEN
    aU_seq[6,6] := aU_seq[5,6] + arU_SlewMax[6];
ELSIF rTmp_DeltaU < (-arU_SlewMax[6]) THEN
    aU_seq[6,6] := aU_seq[5,6] - arU_SlewMax[6];
ELSE
    aU_seq[6,6] := rTmp_Term;
END_IF;

(* Control Horizon Step k = 7 *)
rTmp_Grad := (aR_diag[1] * (aU_seq[7,1] - arU_ref[1])) + (aR_delta_diag[1] * (aU_seq[7,1] - aU_seq[6,1])) + ((aB_mat[1,1] * aLambda[7,1]) + (aB_mat[2,1] * aLambda[7,2]) + (aB_mat[3,1] * aLambda[7,3]) + (aB_mat[4,1] * aLambda[7,4]) + (aB_mat[5,1] * aLambda[7,5]) + (aB_mat[6,1] * aLambda[7,6]) + (aB_mat[7,1] * aLambda[7,7]) + (aB_mat[8,1] * aLambda[7,8]));
rTmp_Term := aU_seq[7,1] - (rMPC_StepSize_alpha * rTmp_Grad);
(* Apply Box Saturation Limits *)
rTmp_Term := MAX(arU_BoxMin[1], MIN(arU_BoxMax[1], rTmp_Term));
(* Apply Actuator Slew Rate Limiter *)
rTmp_DeltaU := rTmp_Term - aU_seq[6,1];
IF rTmp_DeltaU > arU_SlewMax[1] THEN
    aU_seq[7,1] := aU_seq[6,1] + arU_SlewMax[1];
ELSIF rTmp_DeltaU < (-arU_SlewMax[1]) THEN
    aU_seq[7,1] := aU_seq[6,1] - arU_SlewMax[1];
ELSE
    aU_seq[7,1] := rTmp_Term;
END_IF;
rTmp_Grad := (aR_diag[2] * (aU_seq[7,2] - arU_ref[2])) + (aR_delta_diag[2] * (aU_seq[7,2] - aU_seq[6,2])) + ((aB_mat[1,2] * aLambda[7,1]) + (aB_mat[2,2] * aLambda[7,2]) + (aB_mat[3,2] * aLambda[7,3]) + (aB_mat[4,2] * aLambda[7,4]) + (aB_mat[5,2] * aLambda[7,5]) + (aB_mat[6,2] * aLambda[7,6]) + (aB_mat[7,2] * aLambda[7,7]) + (aB_mat[8,2] * aLambda[7,8]));
rTmp_Term := aU_seq[7,2] - (rMPC_StepSize_alpha * rTmp_Grad);
(* Apply Box Saturation Limits *)
rTmp_Term := MAX(arU_BoxMin[2], MIN(arU_BoxMax[2], rTmp_Term));
(* Apply Actuator Slew Rate Limiter *)
rTmp_DeltaU := rTmp_Term - aU_seq[6,2];
IF rTmp_DeltaU > arU_SlewMax[2] THEN
    aU_seq[7,2] := aU_seq[6,2] + arU_SlewMax[2];
ELSIF rTmp_DeltaU < (-arU_SlewMax[2]) THEN
    aU_seq[7,2] := aU_seq[6,2] - arU_SlewMax[2];
ELSE
    aU_seq[7,2] := rTmp_Term;
END_IF;
rTmp_Grad := (aR_diag[3] * (aU_seq[7,3] - arU_ref[3])) + (aR_delta_diag[3] * (aU_seq[7,3] - aU_seq[6,3])) + ((aB_mat[1,3] * aLambda[7,1]) + (aB_mat[2,3] * aLambda[7,2]) + (aB_mat[3,3] * aLambda[7,3]) + (aB_mat[4,3] * aLambda[7,4]) + (aB_mat[5,3] * aLambda[7,5]) + (aB_mat[6,3] * aLambda[7,6]) + (aB_mat[7,3] * aLambda[7,7]) + (aB_mat[8,3] * aLambda[7,8]));
rTmp_Term := aU_seq[7,3] - (rMPC_StepSize_alpha * rTmp_Grad);
(* Apply Box Saturation Limits *)
rTmp_Term := MAX(arU_BoxMin[3], MIN(arU_BoxMax[3], rTmp_Term));
(* Apply Actuator Slew Rate Limiter *)
rTmp_DeltaU := rTmp_Term - aU_seq[6,3];
IF rTmp_DeltaU > arU_SlewMax[3] THEN
    aU_seq[7,3] := aU_seq[6,3] + arU_SlewMax[3];
ELSIF rTmp_DeltaU < (-arU_SlewMax[3]) THEN
    aU_seq[7,3] := aU_seq[6,3] - arU_SlewMax[3];
ELSE
    aU_seq[7,3] := rTmp_Term;
END_IF;
rTmp_Grad := (aR_diag[4] * (aU_seq[7,4] - arU_ref[4])) + (aR_delta_diag[4] * (aU_seq[7,4] - aU_seq[6,4])) + ((aB_mat[1,4] * aLambda[7,1]) + (aB_mat[2,4] * aLambda[7,2]) + (aB_mat[3,4] * aLambda[7,3]) + (aB_mat[4,4] * aLambda[7,4]) + (aB_mat[5,4] * aLambda[7,5]) + (aB_mat[6,4] * aLambda[7,6]) + (aB_mat[7,4] * aLambda[7,7]) + (aB_mat[8,4] * aLambda[7,8]));
rTmp_Term := aU_seq[7,4] - (rMPC_StepSize_alpha * rTmp_Grad);
(* Apply Box Saturation Limits *)
rTmp_Term := MAX(arU_BoxMin[4], MIN(arU_BoxMax[4], rTmp_Term));
(* Apply Actuator Slew Rate Limiter *)
rTmp_DeltaU := rTmp_Term - aU_seq[6,4];
IF rTmp_DeltaU > arU_SlewMax[4] THEN
    aU_seq[7,4] := aU_seq[6,4] + arU_SlewMax[4];
ELSIF rTmp_DeltaU < (-arU_SlewMax[4]) THEN
    aU_seq[7,4] := aU_seq[6,4] - arU_SlewMax[4];
ELSE
    aU_seq[7,4] := rTmp_Term;
END_IF;
rTmp_Grad := (aR_diag[5] * (aU_seq[7,5] - arU_ref[5])) + (aR_delta_diag[5] * (aU_seq[7,5] - aU_seq[6,5])) + ((aB_mat[1,5] * aLambda[7,1]) + (aB_mat[2,5] * aLambda[7,2]) + (aB_mat[3,5] * aLambda[7,3]) + (aB_mat[4,5] * aLambda[7,4]) + (aB_mat[5,5] * aLambda[7,5]) + (aB_mat[6,5] * aLambda[7,6]) + (aB_mat[7,5] * aLambda[7,7]) + (aB_mat[8,5] * aLambda[7,8]));
rTmp_Term := aU_seq[7,5] - (rMPC_StepSize_alpha * rTmp_Grad);
(* Apply Box Saturation Limits *)
rTmp_Term := MAX(arU_BoxMin[5], MIN(arU_BoxMax[5], rTmp_Term));
(* Apply Actuator Slew Rate Limiter *)
rTmp_DeltaU := rTmp_Term - aU_seq[6,5];
IF rTmp_DeltaU > arU_SlewMax[5] THEN
    aU_seq[7,5] := aU_seq[6,5] + arU_SlewMax[5];
ELSIF rTmp_DeltaU < (-arU_SlewMax[5]) THEN
    aU_seq[7,5] := aU_seq[6,5] - arU_SlewMax[5];
ELSE
    aU_seq[7,5] := rTmp_Term;
END_IF;
rTmp_Grad := (aR_diag[6] * (aU_seq[7,6] - arU_ref[6])) + (aR_delta_diag[6] * (aU_seq[7,6] - aU_seq[6,6])) + ((aB_mat[1,6] * aLambda[7,1]) + (aB_mat[2,6] * aLambda[7,2]) + (aB_mat[3,6] * aLambda[7,3]) + (aB_mat[4,6] * aLambda[7,4]) + (aB_mat[5,6] * aLambda[7,5]) + (aB_mat[6,6] * aLambda[7,6]) + (aB_mat[7,6] * aLambda[7,7]) + (aB_mat[8,6] * aLambda[7,8]));
rTmp_Term := aU_seq[7,6] - (rMPC_StepSize_alpha * rTmp_Grad);
(* Apply Box Saturation Limits *)
rTmp_Term := MAX(arU_BoxMin[6], MIN(arU_BoxMax[6], rTmp_Term));
(* Apply Actuator Slew Rate Limiter *)
rTmp_DeltaU := rTmp_Term - aU_seq[6,6];
IF rTmp_DeltaU > arU_SlewMax[6] THEN
    aU_seq[7,6] := aU_seq[6,6] + arU_SlewMax[6];
ELSIF rTmp_DeltaU < (-arU_SlewMax[6]) THEN
    aU_seq[7,6] := aU_seq[6,6] - arU_SlewMax[6];
ELSE
    aU_seq[7,6] := rTmp_Term;
END_IF;

(* Control Horizon Step k = 8 *)
rTmp_Grad := (aR_diag[1] * (aU_seq[8,1] - arU_ref[1])) + (aR_delta_diag[1] * (aU_seq[8,1] - aU_seq[7,1])) + ((aB_mat[1,1] * aLambda[8,1]) + (aB_mat[2,1] * aLambda[8,2]) + (aB_mat[3,1] * aLambda[8,3]) + (aB_mat[4,1] * aLambda[8,4]) + (aB_mat[5,1] * aLambda[8,5]) + (aB_mat[6,1] * aLambda[8,6]) + (aB_mat[7,1] * aLambda[8,7]) + (aB_mat[8,1] * aLambda[8,8]));
rTmp_Term := aU_seq[8,1] - (rMPC_StepSize_alpha * rTmp_Grad);
(* Apply Box Saturation Limits *)
rTmp_Term := MAX(arU_BoxMin[1], MIN(arU_BoxMax[1], rTmp_Term));
(* Apply Actuator Slew Rate Limiter *)
rTmp_DeltaU := rTmp_Term - aU_seq[7,1];
IF rTmp_DeltaU > arU_SlewMax[1] THEN
    aU_seq[8,1] := aU_seq[7,1] + arU_SlewMax[1];
ELSIF rTmp_DeltaU < (-arU_SlewMax[1]) THEN
    aU_seq[8,1] := aU_seq[7,1] - arU_SlewMax[1];
ELSE
    aU_seq[8,1] := rTmp_Term;
END_IF;
rTmp_Grad := (aR_diag[2] * (aU_seq[8,2] - arU_ref[2])) + (aR_delta_diag[2] * (aU_seq[8,2] - aU_seq[7,2])) + ((aB_mat[1,2] * aLambda[8,1]) + (aB_mat[2,2] * aLambda[8,2]) + (aB_mat[3,2] * aLambda[8,3]) + (aB_mat[4,2] * aLambda[8,4]) + (aB_mat[5,2] * aLambda[8,5]) + (aB_mat[6,2] * aLambda[8,6]) + (aB_mat[7,2] * aLambda[8,7]) + (aB_mat[8,2] * aLambda[8,8]));
rTmp_Term := aU_seq[8,2] - (rMPC_StepSize_alpha * rTmp_Grad);
(* Apply Box Saturation Limits *)
rTmp_Term := MAX(arU_BoxMin[2], MIN(arU_BoxMax[2], rTmp_Term));
(* Apply Actuator Slew Rate Limiter *)
rTmp_DeltaU := rTmp_Term - aU_seq[7,2];
IF rTmp_DeltaU > arU_SlewMax[2] THEN
    aU_seq[8,2] := aU_seq[7,2] + arU_SlewMax[2];
ELSIF rTmp_DeltaU < (-arU_SlewMax[2]) THEN
    aU_seq[8,2] := aU_seq[7,2] - arU_SlewMax[2];
ELSE
    aU_seq[8,2] := rTmp_Term;
END_IF;
rTmp_Grad := (aR_diag[3] * (aU_seq[8,3] - arU_ref[3])) + (aR_delta_diag[3] * (aU_seq[8,3] - aU_seq[7,3])) + ((aB_mat[1,3] * aLambda[8,1]) + (aB_mat[2,3] * aLambda[8,2]) + (aB_mat[3,3] * aLambda[8,3]) + (aB_mat[4,3] * aLambda[8,4]) + (aB_mat[5,3] * aLambda[8,5]) + (aB_mat[6,3] * aLambda[8,6]) + (aB_mat[7,3] * aLambda[8,7]) + (aB_mat[8,3] * aLambda[8,8]));
rTmp_Term := aU_seq[8,3] - (rMPC_StepSize_alpha * rTmp_Grad);
(* Apply Box Saturation Limits *)
rTmp_Term := MAX(arU_BoxMin[3], MIN(arU_BoxMax[3], rTmp_Term));
(* Apply Actuator Slew Rate Limiter *)
rTmp_DeltaU := rTmp_Term - aU_seq[7,3];
IF rTmp_DeltaU > arU_SlewMax[3] THEN
    aU_seq[8,3] := aU_seq[7,3] + arU_SlewMax[3];
ELSIF rTmp_DeltaU < (-arU_SlewMax[3]) THEN
    aU_seq[8,3] := aU_seq[7,3] - arU_SlewMax[3];
ELSE
    aU_seq[8,3] := rTmp_Term;
END_IF;
rTmp_Grad := (aR_diag[4] * (aU_seq[8,4] - arU_ref[4])) + (aR_delta_diag[4] * (aU_seq[8,4] - aU_seq[7,4])) + ((aB_mat[1,4] * aLambda[8,1]) + (aB_mat[2,4] * aLambda[8,2]) + (aB_mat[3,4] * aLambda[8,3]) + (aB_mat[4,4] * aLambda[8,4]) + (aB_mat[5,4] * aLambda[8,5]) + (aB_mat[6,4] * aLambda[8,6]) + (aB_mat[7,4] * aLambda[8,7]) + (aB_mat[8,4] * aLambda[8,8]));
rTmp_Term := aU_seq[8,4] - (rMPC_StepSize_alpha * rTmp_Grad);
(* Apply Box Saturation Limits *)
rTmp_Term := MAX(arU_BoxMin[4], MIN(arU_BoxMax[4], rTmp_Term));
(* Apply Actuator Slew Rate Limiter *)
rTmp_DeltaU := rTmp_Term - aU_seq[7,4];
IF rTmp_DeltaU > arU_SlewMax[4] THEN
    aU_seq[8,4] := aU_seq[7,4] + arU_SlewMax[4];
ELSIF rTmp_DeltaU < (-arU_SlewMax[4]) THEN
    aU_seq[8,4] := aU_seq[7,4] - arU_SlewMax[4];
ELSE
    aU_seq[8,4] := rTmp_Term;
END_IF;
rTmp_Grad := (aR_diag[5] * (aU_seq[8,5] - arU_ref[5])) + (aR_delta_diag[5] * (aU_seq[8,5] - aU_seq[7,5])) + ((aB_mat[1,5] * aLambda[8,1]) + (aB_mat[2,5] * aLambda[8,2]) + (aB_mat[3,5] * aLambda[8,3]) + (aB_mat[4,5] * aLambda[8,4]) + (aB_mat[5,5] * aLambda[8,5]) + (aB_mat[6,5] * aLambda[8,6]) + (aB_mat[7,5] * aLambda[8,7]) + (aB_mat[8,5] * aLambda[8,8]));
rTmp_Term := aU_seq[8,5] - (rMPC_StepSize_alpha * rTmp_Grad);
(* Apply Box Saturation Limits *)
rTmp_Term := MAX(arU_BoxMin[5], MIN(arU_BoxMax[5], rTmp_Term));
(* Apply Actuator Slew Rate Limiter *)
rTmp_DeltaU := rTmp_Term - aU_seq[7,5];
IF rTmp_DeltaU > arU_SlewMax[5] THEN
    aU_seq[8,5] := aU_seq[7,5] + arU_SlewMax[5];
ELSIF rTmp_DeltaU < (-arU_SlewMax[5]) THEN
    aU_seq[8,5] := aU_seq[7,5] - arU_SlewMax[5];
ELSE
    aU_seq[8,5] := rTmp_Term;
END_IF;
rTmp_Grad := (aR_diag[6] * (aU_seq[8,6] - arU_ref[6])) + (aR_delta_diag[6] * (aU_seq[8,6] - aU_seq[7,6])) + ((aB_mat[1,6] * aLambda[8,1]) + (aB_mat[2,6] * aLambda[8,2]) + (aB_mat[3,6] * aLambda[8,3]) + (aB_mat[4,6] * aLambda[8,4]) + (aB_mat[5,6] * aLambda[8,5]) + (aB_mat[6,6] * aLambda[8,6]) + (aB_mat[7,6] * aLambda[8,7]) + (aB_mat[8,6] * aLambda[8,8]));
rTmp_Term := aU_seq[8,6] - (rMPC_StepSize_alpha * rTmp_Grad);
(* Apply Box Saturation Limits *)
rTmp_Term := MAX(arU_BoxMin[6], MIN(arU_BoxMax[6], rTmp_Term));
(* Apply Actuator Slew Rate Limiter *)
rTmp_DeltaU := rTmp_Term - aU_seq[7,6];
IF rTmp_DeltaU > arU_SlewMax[6] THEN
    aU_seq[8,6] := aU_seq[7,6] + arU_SlewMax[6];
ELSIF rTmp_DeltaU < (-arU_SlewMax[6]) THEN
    aU_seq[8,6] := aU_seq[7,6] - arU_SlewMax[6];
ELSE
    aU_seq[8,6] := rTmp_Term;
END_IF;

(* ======================================================================== *)
(* MPC PROJECTED GRADIENT DESCENT PASS #2 (UNROLLED HORIZON N=8)       *)
(* ======================================================================== *)
(* --- Pass 2.A: Explicit Unrolled Forward State Prediction k = 1..8 --- *)
(* Horizon Step k = 1 *)
aX_pred[1,1] := ((aA_mat[1,1] * arX_hat[1]) + (aA_mat[1,2] * arX_hat[2]) + (aA_mat[1,3] * arX_hat[3]) + (aA_mat[1,4] * arX_hat[4]) + (aA_mat[1,5] * arX_hat[5]) + (aA_mat[1,6] * arX_hat[6]) + (aA_mat[1,7] * arX_hat[7]) + (aA_mat[1,8] * arX_hat[8])) + ((aB_mat[1,1] * aU_seq[1,1]) + (aB_mat[1,2] * aU_seq[1,2]) + (aB_mat[1,3] * aU_seq[1,3]) + (aB_mat[1,4] * aU_seq[1,4]) + (aB_mat[1,5] * aU_seq[1,5]) + (aB_mat[1,6] * aU_seq[1,6]));
aX_pred[1,2] := ((aA_mat[2,1] * arX_hat[1]) + (aA_mat[2,2] * arX_hat[2]) + (aA_mat[2,3] * arX_hat[3]) + (aA_mat[2,4] * arX_hat[4]) + (aA_mat[2,5] * arX_hat[5]) + (aA_mat[2,6] * arX_hat[6]) + (aA_mat[2,7] * arX_hat[7]) + (aA_mat[2,8] * arX_hat[8])) + ((aB_mat[2,1] * aU_seq[1,1]) + (aB_mat[2,2] * aU_seq[1,2]) + (aB_mat[2,3] * aU_seq[1,3]) + (aB_mat[2,4] * aU_seq[1,4]) + (aB_mat[2,5] * aU_seq[1,5]) + (aB_mat[2,6] * aU_seq[1,6]));
aX_pred[1,3] := ((aA_mat[3,1] * arX_hat[1]) + (aA_mat[3,2] * arX_hat[2]) + (aA_mat[3,3] * arX_hat[3]) + (aA_mat[3,4] * arX_hat[4]) + (aA_mat[3,5] * arX_hat[5]) + (aA_mat[3,6] * arX_hat[6]) + (aA_mat[3,7] * arX_hat[7]) + (aA_mat[3,8] * arX_hat[8])) + ((aB_mat[3,1] * aU_seq[1,1]) + (aB_mat[3,2] * aU_seq[1,2]) + (aB_mat[3,3] * aU_seq[1,3]) + (aB_mat[3,4] * aU_seq[1,4]) + (aB_mat[3,5] * aU_seq[1,5]) + (aB_mat[3,6] * aU_seq[1,6]));
aX_pred[1,4] := ((aA_mat[4,1] * arX_hat[1]) + (aA_mat[4,2] * arX_hat[2]) + (aA_mat[4,3] * arX_hat[3]) + (aA_mat[4,4] * arX_hat[4]) + (aA_mat[4,5] * arX_hat[5]) + (aA_mat[4,6] * arX_hat[6]) + (aA_mat[4,7] * arX_hat[7]) + (aA_mat[4,8] * arX_hat[8])) + ((aB_mat[4,1] * aU_seq[1,1]) + (aB_mat[4,2] * aU_seq[1,2]) + (aB_mat[4,3] * aU_seq[1,3]) + (aB_mat[4,4] * aU_seq[1,4]) + (aB_mat[4,5] * aU_seq[1,5]) + (aB_mat[4,6] * aU_seq[1,6]));
aX_pred[1,5] := ((aA_mat[5,1] * arX_hat[1]) + (aA_mat[5,2] * arX_hat[2]) + (aA_mat[5,3] * arX_hat[3]) + (aA_mat[5,4] * arX_hat[4]) + (aA_mat[5,5] * arX_hat[5]) + (aA_mat[5,6] * arX_hat[6]) + (aA_mat[5,7] * arX_hat[7]) + (aA_mat[5,8] * arX_hat[8])) + ((aB_mat[5,1] * aU_seq[1,1]) + (aB_mat[5,2] * aU_seq[1,2]) + (aB_mat[5,3] * aU_seq[1,3]) + (aB_mat[5,4] * aU_seq[1,4]) + (aB_mat[5,5] * aU_seq[1,5]) + (aB_mat[5,6] * aU_seq[1,6]));
aX_pred[1,6] := ((aA_mat[6,1] * arX_hat[1]) + (aA_mat[6,2] * arX_hat[2]) + (aA_mat[6,3] * arX_hat[3]) + (aA_mat[6,4] * arX_hat[4]) + (aA_mat[6,5] * arX_hat[5]) + (aA_mat[6,6] * arX_hat[6]) + (aA_mat[6,7] * arX_hat[7]) + (aA_mat[6,8] * arX_hat[8])) + ((aB_mat[6,1] * aU_seq[1,1]) + (aB_mat[6,2] * aU_seq[1,2]) + (aB_mat[6,3] * aU_seq[1,3]) + (aB_mat[6,4] * aU_seq[1,4]) + (aB_mat[6,5] * aU_seq[1,5]) + (aB_mat[6,6] * aU_seq[1,6]));
aX_pred[1,7] := ((aA_mat[7,1] * arX_hat[1]) + (aA_mat[7,2] * arX_hat[2]) + (aA_mat[7,3] * arX_hat[3]) + (aA_mat[7,4] * arX_hat[4]) + (aA_mat[7,5] * arX_hat[5]) + (aA_mat[7,6] * arX_hat[6]) + (aA_mat[7,7] * arX_hat[7]) + (aA_mat[7,8] * arX_hat[8])) + ((aB_mat[7,1] * aU_seq[1,1]) + (aB_mat[7,2] * aU_seq[1,2]) + (aB_mat[7,3] * aU_seq[1,3]) + (aB_mat[7,4] * aU_seq[1,4]) + (aB_mat[7,5] * aU_seq[1,5]) + (aB_mat[7,6] * aU_seq[1,6]));
aX_pred[1,8] := ((aA_mat[8,1] * arX_hat[1]) + (aA_mat[8,2] * arX_hat[2]) + (aA_mat[8,3] * arX_hat[3]) + (aA_mat[8,4] * arX_hat[4]) + (aA_mat[8,5] * arX_hat[5]) + (aA_mat[8,6] * arX_hat[6]) + (aA_mat[8,7] * arX_hat[7]) + (aA_mat[8,8] * arX_hat[8])) + ((aB_mat[8,1] * aU_seq[1,1]) + (aB_mat[8,2] * aU_seq[1,2]) + (aB_mat[8,3] * aU_seq[1,3]) + (aB_mat[8,4] * aU_seq[1,4]) + (aB_mat[8,5] * aU_seq[1,5]) + (aB_mat[8,6] * aU_seq[1,6]));
(* Horizon Step k = 2 *)
aX_pred[2,1] := ((aA_mat[1,1] * aX_pred[1,1]) + (aA_mat[1,2] * aX_pred[1,2]) + (aA_mat[1,3] * aX_pred[1,3]) + (aA_mat[1,4] * aX_pred[1,4]) + (aA_mat[1,5] * aX_pred[1,5]) + (aA_mat[1,6] * aX_pred[1,6]) + (aA_mat[1,7] * aX_pred[1,7]) + (aA_mat[1,8] * aX_pred[1,8])) + ((aB_mat[1,1] * aU_seq[2,1]) + (aB_mat[1,2] * aU_seq[2,2]) + (aB_mat[1,3] * aU_seq[2,3]) + (aB_mat[1,4] * aU_seq[2,4]) + (aB_mat[1,5] * aU_seq[2,5]) + (aB_mat[1,6] * aU_seq[2,6]));
aX_pred[2,2] := ((aA_mat[2,1] * aX_pred[1,1]) + (aA_mat[2,2] * aX_pred[1,2]) + (aA_mat[2,3] * aX_pred[1,3]) + (aA_mat[2,4] * aX_pred[1,4]) + (aA_mat[2,5] * aX_pred[1,5]) + (aA_mat[2,6] * aX_pred[1,6]) + (aA_mat[2,7] * aX_pred[1,7]) + (aA_mat[2,8] * aX_pred[1,8])) + ((aB_mat[2,1] * aU_seq[2,1]) + (aB_mat[2,2] * aU_seq[2,2]) + (aB_mat[2,3] * aU_seq[2,3]) + (aB_mat[2,4] * aU_seq[2,4]) + (aB_mat[2,5] * aU_seq[2,5]) + (aB_mat[2,6] * aU_seq[2,6]));
aX_pred[2,3] := ((aA_mat[3,1] * aX_pred[1,1]) + (aA_mat[3,2] * aX_pred[1,2]) + (aA_mat[3,3] * aX_pred[1,3]) + (aA_mat[3,4] * aX_pred[1,4]) + (aA_mat[3,5] * aX_pred[1,5]) + (aA_mat[3,6] * aX_pred[1,6]) + (aA_mat[3,7] * aX_pred[1,7]) + (aA_mat[3,8] * aX_pred[1,8])) + ((aB_mat[3,1] * aU_seq[2,1]) + (aB_mat[3,2] * aU_seq[2,2]) + (aB_mat[3,3] * aU_seq[2,3]) + (aB_mat[3,4] * aU_seq[2,4]) + (aB_mat[3,5] * aU_seq[2,5]) + (aB_mat[3,6] * aU_seq[2,6]));
aX_pred[2,4] := ((aA_mat[4,1] * aX_pred[1,1]) + (aA_mat[4,2] * aX_pred[1,2]) + (aA_mat[4,3] * aX_pred[1,3]) + (aA_mat[4,4] * aX_pred[1,4]) + (aA_mat[4,5] * aX_pred[1,5]) + (aA_mat[4,6] * aX_pred[1,6]) + (aA_mat[4,7] * aX_pred[1,7]) + (aA_mat[4,8] * aX_pred[1,8])) + ((aB_mat[4,1] * aU_seq[2,1]) + (aB_mat[4,2] * aU_seq[2,2]) + (aB_mat[4,3] * aU_seq[2,3]) + (aB_mat[4,4] * aU_seq[2,4]) + (aB_mat[4,5] * aU_seq[2,5]) + (aB_mat[4,6] * aU_seq[2,6]));
aX_pred[2,5] := ((aA_mat[5,1] * aX_pred[1,1]) + (aA_mat[5,2] * aX_pred[1,2]) + (aA_mat[5,3] * aX_pred[1,3]) + (aA_mat[5,4] * aX_pred[1,4]) + (aA_mat[5,5] * aX_pred[1,5]) + (aA_mat[5,6] * aX_pred[1,6]) + (aA_mat[5,7] * aX_pred[1,7]) + (aA_mat[5,8] * aX_pred[1,8])) + ((aB_mat[5,1] * aU_seq[2,1]) + (aB_mat[5,2] * aU_seq[2,2]) + (aB_mat[5,3] * aU_seq[2,3]) + (aB_mat[5,4] * aU_seq[2,4]) + (aB_mat[5,5] * aU_seq[2,5]) + (aB_mat[5,6] * aU_seq[2,6]));
aX_pred[2,6] := ((aA_mat[6,1] * aX_pred[1,1]) + (aA_mat[6,2] * aX_pred[1,2]) + (aA_mat[6,3] * aX_pred[1,3]) + (aA_mat[6,4] * aX_pred[1,4]) + (aA_mat[6,5] * aX_pred[1,5]) + (aA_mat[6,6] * aX_pred[1,6]) + (aA_mat[6,7] * aX_pred[1,7]) + (aA_mat[6,8] * aX_pred[1,8])) + ((aB_mat[6,1] * aU_seq[2,1]) + (aB_mat[6,2] * aU_seq[2,2]) + (aB_mat[6,3] * aU_seq[2,3]) + (aB_mat[6,4] * aU_seq[2,4]) + (aB_mat[6,5] * aU_seq[2,5]) + (aB_mat[6,6] * aU_seq[2,6]));
aX_pred[2,7] := ((aA_mat[7,1] * aX_pred[1,1]) + (aA_mat[7,2] * aX_pred[1,2]) + (aA_mat[7,3] * aX_pred[1,3]) + (aA_mat[7,4] * aX_pred[1,4]) + (aA_mat[7,5] * aX_pred[1,5]) + (aA_mat[7,6] * aX_pred[1,6]) + (aA_mat[7,7] * aX_pred[1,7]) + (aA_mat[7,8] * aX_pred[1,8])) + ((aB_mat[7,1] * aU_seq[2,1]) + (aB_mat[7,2] * aU_seq[2,2]) + (aB_mat[7,3] * aU_seq[2,3]) + (aB_mat[7,4] * aU_seq[2,4]) + (aB_mat[7,5] * aU_seq[2,5]) + (aB_mat[7,6] * aU_seq[2,6]));
aX_pred[2,8] := ((aA_mat[8,1] * aX_pred[1,1]) + (aA_mat[8,2] * aX_pred[1,2]) + (aA_mat[8,3] * aX_pred[1,3]) + (aA_mat[8,4] * aX_pred[1,4]) + (aA_mat[8,5] * aX_pred[1,5]) + (aA_mat[8,6] * aX_pred[1,6]) + (aA_mat[8,7] * aX_pred[1,7]) + (aA_mat[8,8] * aX_pred[1,8])) + ((aB_mat[8,1] * aU_seq[2,1]) + (aB_mat[8,2] * aU_seq[2,2]) + (aB_mat[8,3] * aU_seq[2,3]) + (aB_mat[8,4] * aU_seq[2,4]) + (aB_mat[8,5] * aU_seq[2,5]) + (aB_mat[8,6] * aU_seq[2,6]));
(* Horizon Step k = 3 *)
aX_pred[3,1] := ((aA_mat[1,1] * aX_pred[2,1]) + (aA_mat[1,2] * aX_pred[2,2]) + (aA_mat[1,3] * aX_pred[2,3]) + (aA_mat[1,4] * aX_pred[2,4]) + (aA_mat[1,5] * aX_pred[2,5]) + (aA_mat[1,6] * aX_pred[2,6]) + (aA_mat[1,7] * aX_pred[2,7]) + (aA_mat[1,8] * aX_pred[2,8])) + ((aB_mat[1,1] * aU_seq[3,1]) + (aB_mat[1,2] * aU_seq[3,2]) + (aB_mat[1,3] * aU_seq[3,3]) + (aB_mat[1,4] * aU_seq[3,4]) + (aB_mat[1,5] * aU_seq[3,5]) + (aB_mat[1,6] * aU_seq[3,6]));
aX_pred[3,2] := ((aA_mat[2,1] * aX_pred[2,1]) + (aA_mat[2,2] * aX_pred[2,2]) + (aA_mat[2,3] * aX_pred[2,3]) + (aA_mat[2,4] * aX_pred[2,4]) + (aA_mat[2,5] * aX_pred[2,5]) + (aA_mat[2,6] * aX_pred[2,6]) + (aA_mat[2,7] * aX_pred[2,7]) + (aA_mat[2,8] * aX_pred[2,8])) + ((aB_mat[2,1] * aU_seq[3,1]) + (aB_mat[2,2] * aU_seq[3,2]) + (aB_mat[2,3] * aU_seq[3,3]) + (aB_mat[2,4] * aU_seq[3,4]) + (aB_mat[2,5] * aU_seq[3,5]) + (aB_mat[2,6] * aU_seq[3,6]));
aX_pred[3,3] := ((aA_mat[3,1] * aX_pred[2,1]) + (aA_mat[3,2] * aX_pred[2,2]) + (aA_mat[3,3] * aX_pred[2,3]) + (aA_mat[3,4] * aX_pred[2,4]) + (aA_mat[3,5] * aX_pred[2,5]) + (aA_mat[3,6] * aX_pred[2,6]) + (aA_mat[3,7] * aX_pred[2,7]) + (aA_mat[3,8] * aX_pred[2,8])) + ((aB_mat[3,1] * aU_seq[3,1]) + (aB_mat[3,2] * aU_seq[3,2]) + (aB_mat[3,3] * aU_seq[3,3]) + (aB_mat[3,4] * aU_seq[3,4]) + (aB_mat[3,5] * aU_seq[3,5]) + (aB_mat[3,6] * aU_seq[3,6]));
aX_pred[3,4] := ((aA_mat[4,1] * aX_pred[2,1]) + (aA_mat[4,2] * aX_pred[2,2]) + (aA_mat[4,3] * aX_pred[2,3]) + (aA_mat[4,4] * aX_pred[2,4]) + (aA_mat[4,5] * aX_pred[2,5]) + (aA_mat[4,6] * aX_pred[2,6]) + (aA_mat[4,7] * aX_pred[2,7]) + (aA_mat[4,8] * aX_pred[2,8])) + ((aB_mat[4,1] * aU_seq[3,1]) + (aB_mat[4,2] * aU_seq[3,2]) + (aB_mat[4,3] * aU_seq[3,3]) + (aB_mat[4,4] * aU_seq[3,4]) + (aB_mat[4,5] * aU_seq[3,5]) + (aB_mat[4,6] * aU_seq[3,6]));
aX_pred[3,5] := ((aA_mat[5,1] * aX_pred[2,1]) + (aA_mat[5,2] * aX_pred[2,2]) + (aA_mat[5,3] * aX_pred[2,3]) + (aA_mat[5,4] * aX_pred[2,4]) + (aA_mat[5,5] * aX_pred[2,5]) + (aA_mat[5,6] * aX_pred[2,6]) + (aA_mat[5,7] * aX_pred[2,7]) + (aA_mat[5,8] * aX_pred[2,8])) + ((aB_mat[5,1] * aU_seq[3,1]) + (aB_mat[5,2] * aU_seq[3,2]) + (aB_mat[5,3] * aU_seq[3,3]) + (aB_mat[5,4] * aU_seq[3,4]) + (aB_mat[5,5] * aU_seq[3,5]) + (aB_mat[5,6] * aU_seq[3,6]));
aX_pred[3,6] := ((aA_mat[6,1] * aX_pred[2,1]) + (aA_mat[6,2] * aX_pred[2,2]) + (aA_mat[6,3] * aX_pred[2,3]) + (aA_mat[6,4] * aX_pred[2,4]) + (aA_mat[6,5] * aX_pred[2,5]) + (aA_mat[6,6] * aX_pred[2,6]) + (aA_mat[6,7] * aX_pred[2,7]) + (aA_mat[6,8] * aX_pred[2,8])) + ((aB_mat[6,1] * aU_seq[3,1]) + (aB_mat[6,2] * aU_seq[3,2]) + (aB_mat[6,3] * aU_seq[3,3]) + (aB_mat[6,4] * aU_seq[3,4]) + (aB_mat[6,5] * aU_seq[3,5]) + (aB_mat[6,6] * aU_seq[3,6]));
aX_pred[3,7] := ((aA_mat[7,1] * aX_pred[2,1]) + (aA_mat[7,2] * aX_pred[2,2]) + (aA_mat[7,3] * aX_pred[2,3]) + (aA_mat[7,4] * aX_pred[2,4]) + (aA_mat[7,5] * aX_pred[2,5]) + (aA_mat[7,6] * aX_pred[2,6]) + (aA_mat[7,7] * aX_pred[2,7]) + (aA_mat[7,8] * aX_pred[2,8])) + ((aB_mat[7,1] * aU_seq[3,1]) + (aB_mat[7,2] * aU_seq[3,2]) + (aB_mat[7,3] * aU_seq[3,3]) + (aB_mat[7,4] * aU_seq[3,4]) + (aB_mat[7,5] * aU_seq[3,5]) + (aB_mat[7,6] * aU_seq[3,6]));
aX_pred[3,8] := ((aA_mat[8,1] * aX_pred[2,1]) + (aA_mat[8,2] * aX_pred[2,2]) + (aA_mat[8,3] * aX_pred[2,3]) + (aA_mat[8,4] * aX_pred[2,4]) + (aA_mat[8,5] * aX_pred[2,5]) + (aA_mat[8,6] * aX_pred[2,6]) + (aA_mat[8,7] * aX_pred[2,7]) + (aA_mat[8,8] * aX_pred[2,8])) + ((aB_mat[8,1] * aU_seq[3,1]) + (aB_mat[8,2] * aU_seq[3,2]) + (aB_mat[8,3] * aU_seq[3,3]) + (aB_mat[8,4] * aU_seq[3,4]) + (aB_mat[8,5] * aU_seq[3,5]) + (aB_mat[8,6] * aU_seq[3,6]));
(* Horizon Step k = 4 *)
aX_pred[4,1] := ((aA_mat[1,1] * aX_pred[3,1]) + (aA_mat[1,2] * aX_pred[3,2]) + (aA_mat[1,3] * aX_pred[3,3]) + (aA_mat[1,4] * aX_pred[3,4]) + (aA_mat[1,5] * aX_pred[3,5]) + (aA_mat[1,6] * aX_pred[3,6]) + (aA_mat[1,7] * aX_pred[3,7]) + (aA_mat[1,8] * aX_pred[3,8])) + ((aB_mat[1,1] * aU_seq[4,1]) + (aB_mat[1,2] * aU_seq[4,2]) + (aB_mat[1,3] * aU_seq[4,3]) + (aB_mat[1,4] * aU_seq[4,4]) + (aB_mat[1,5] * aU_seq[4,5]) + (aB_mat[1,6] * aU_seq[4,6]));
aX_pred[4,2] := ((aA_mat[2,1] * aX_pred[3,1]) + (aA_mat[2,2] * aX_pred[3,2]) + (aA_mat[2,3] * aX_pred[3,3]) + (aA_mat[2,4] * aX_pred[3,4]) + (aA_mat[2,5] * aX_pred[3,5]) + (aA_mat[2,6] * aX_pred[3,6]) + (aA_mat[2,7] * aX_pred[3,7]) + (aA_mat[2,8] * aX_pred[3,8])) + ((aB_mat[2,1] * aU_seq[4,1]) + (aB_mat[2,2] * aU_seq[4,2]) + (aB_mat[2,3] * aU_seq[4,3]) + (aB_mat[2,4] * aU_seq[4,4]) + (aB_mat[2,5] * aU_seq[4,5]) + (aB_mat[2,6] * aU_seq[4,6]));
aX_pred[4,3] := ((aA_mat[3,1] * aX_pred[3,1]) + (aA_mat[3,2] * aX_pred[3,2]) + (aA_mat[3,3] * aX_pred[3,3]) + (aA_mat[3,4] * aX_pred[3,4]) + (aA_mat[3,5] * aX_pred[3,5]) + (aA_mat[3,6] * aX_pred[3,6]) + (aA_mat[3,7] * aX_pred[3,7]) + (aA_mat[3,8] * aX_pred[3,8])) + ((aB_mat[3,1] * aU_seq[4,1]) + (aB_mat[3,2] * aU_seq[4,2]) + (aB_mat[3,3] * aU_seq[4,3]) + (aB_mat[3,4] * aU_seq[4,4]) + (aB_mat[3,5] * aU_seq[4,5]) + (aB_mat[3,6] * aU_seq[4,6]));
aX_pred[4,4] := ((aA_mat[4,1] * aX_pred[3,1]) + (aA_mat[4,2] * aX_pred[3,2]) + (aA_mat[4,3] * aX_pred[3,3]) + (aA_mat[4,4] * aX_pred[3,4]) + (aA_mat[4,5] * aX_pred[3,5]) + (aA_mat[4,6] * aX_pred[3,6]) + (aA_mat[4,7] * aX_pred[3,7]) + (aA_mat[4,8] * aX_pred[3,8])) + ((aB_mat[4,1] * aU_seq[4,1]) + (aB_mat[4,2] * aU_seq[4,2]) + (aB_mat[4,3] * aU_seq[4,3]) + (aB_mat[4,4] * aU_seq[4,4]) + (aB_mat[4,5] * aU_seq[4,5]) + (aB_mat[4,6] * aU_seq[4,6]));
aX_pred[4,5] := ((aA_mat[5,1] * aX_pred[3,1]) + (aA_mat[5,2] * aX_pred[3,2]) + (aA_mat[5,3] * aX_pred[3,3]) + (aA_mat[5,4] * aX_pred[3,4]) + (aA_mat[5,5] * aX_pred[3,5]) + (aA_mat[5,6] * aX_pred[3,6]) + (aA_mat[5,7] * aX_pred[3,7]) + (aA_mat[5,8] * aX_pred[3,8])) + ((aB_mat[5,1] * aU_seq[4,1]) + (aB_mat[5,2] * aU_seq[4,2]) + (aB_mat[5,3] * aU_seq[4,3]) + (aB_mat[5,4] * aU_seq[4,4]) + (aB_mat[5,5] * aU_seq[4,5]) + (aB_mat[5,6] * aU_seq[4,6]));
aX_pred[4,6] := ((aA_mat[6,1] * aX_pred[3,1]) + (aA_mat[6,2] * aX_pred[3,2]) + (aA_mat[6,3] * aX_pred[3,3]) + (aA_mat[6,4] * aX_pred[3,4]) + (aA_mat[6,5] * aX_pred[3,5]) + (aA_mat[6,6] * aX_pred[3,6]) + (aA_mat[6,7] * aX_pred[3,7]) + (aA_mat[6,8] * aX_pred[3,8])) + ((aB_mat[6,1] * aU_seq[4,1]) + (aB_mat[6,2] * aU_seq[4,2]) + (aB_mat[6,3] * aU_seq[4,3]) + (aB_mat[6,4] * aU_seq[4,4]) + (aB_mat[6,5] * aU_seq[4,5]) + (aB_mat[6,6] * aU_seq[4,6]));
aX_pred[4,7] := ((aA_mat[7,1] * aX_pred[3,1]) + (aA_mat[7,2] * aX_pred[3,2]) + (aA_mat[7,3] * aX_pred[3,3]) + (aA_mat[7,4] * aX_pred[3,4]) + (aA_mat[7,5] * aX_pred[3,5]) + (aA_mat[7,6] * aX_pred[3,6]) + (aA_mat[7,7] * aX_pred[3,7]) + (aA_mat[7,8] * aX_pred[3,8])) + ((aB_mat[7,1] * aU_seq[4,1]) + (aB_mat[7,2] * aU_seq[4,2]) + (aB_mat[7,3] * aU_seq[4,3]) + (aB_mat[7,4] * aU_seq[4,4]) + (aB_mat[7,5] * aU_seq[4,5]) + (aB_mat[7,6] * aU_seq[4,6]));
aX_pred[4,8] := ((aA_mat[8,1] * aX_pred[3,1]) + (aA_mat[8,2] * aX_pred[3,2]) + (aA_mat[8,3] * aX_pred[3,3]) + (aA_mat[8,4] * aX_pred[3,4]) + (aA_mat[8,5] * aX_pred[3,5]) + (aA_mat[8,6] * aX_pred[3,6]) + (aA_mat[8,7] * aX_pred[3,7]) + (aA_mat[8,8] * aX_pred[3,8])) + ((aB_mat[8,1] * aU_seq[4,1]) + (aB_mat[8,2] * aU_seq[4,2]) + (aB_mat[8,3] * aU_seq[4,3]) + (aB_mat[8,4] * aU_seq[4,4]) + (aB_mat[8,5] * aU_seq[4,5]) + (aB_mat[8,6] * aU_seq[4,6]));
(* Horizon Step k = 5 *)
aX_pred[5,1] := ((aA_mat[1,1] * aX_pred[4,1]) + (aA_mat[1,2] * aX_pred[4,2]) + (aA_mat[1,3] * aX_pred[4,3]) + (aA_mat[1,4] * aX_pred[4,4]) + (aA_mat[1,5] * aX_pred[4,5]) + (aA_mat[1,6] * aX_pred[4,6]) + (aA_mat[1,7] * aX_pred[4,7]) + (aA_mat[1,8] * aX_pred[4,8])) + ((aB_mat[1,1] * aU_seq[5,1]) + (aB_mat[1,2] * aU_seq[5,2]) + (aB_mat[1,3] * aU_seq[5,3]) + (aB_mat[1,4] * aU_seq[5,4]) + (aB_mat[1,5] * aU_seq[5,5]) + (aB_mat[1,6] * aU_seq[5,6]));
aX_pred[5,2] := ((aA_mat[2,1] * aX_pred[4,1]) + (aA_mat[2,2] * aX_pred[4,2]) + (aA_mat[2,3] * aX_pred[4,3]) + (aA_mat[2,4] * aX_pred[4,4]) + (aA_mat[2,5] * aX_pred[4,5]) + (aA_mat[2,6] * aX_pred[4,6]) + (aA_mat[2,7] * aX_pred[4,7]) + (aA_mat[2,8] * aX_pred[4,8])) + ((aB_mat[2,1] * aU_seq[5,1]) + (aB_mat[2,2] * aU_seq[5,2]) + (aB_mat[2,3] * aU_seq[5,3]) + (aB_mat[2,4] * aU_seq[5,4]) + (aB_mat[2,5] * aU_seq[5,5]) + (aB_mat[2,6] * aU_seq[5,6]));
aX_pred[5,3] := ((aA_mat[3,1] * aX_pred[4,1]) + (aA_mat[3,2] * aX_pred[4,2]) + (aA_mat[3,3] * aX_pred[4,3]) + (aA_mat[3,4] * aX_pred[4,4]) + (aA_mat[3,5] * aX_pred[4,5]) + (aA_mat[3,6] * aX_pred[4,6]) + (aA_mat[3,7] * aX_pred[4,7]) + (aA_mat[3,8] * aX_pred[4,8])) + ((aB_mat[3,1] * aU_seq[5,1]) + (aB_mat[3,2] * aU_seq[5,2]) + (aB_mat[3,3] * aU_seq[5,3]) + (aB_mat[3,4] * aU_seq[5,4]) + (aB_mat[3,5] * aU_seq[5,5]) + (aB_mat[3,6] * aU_seq[5,6]));
aX_pred[5,4] := ((aA_mat[4,1] * aX_pred[4,1]) + (aA_mat[4,2] * aX_pred[4,2]) + (aA_mat[4,3] * aX_pred[4,3]) + (aA_mat[4,4] * aX_pred[4,4]) + (aA_mat[4,5] * aX_pred[4,5]) + (aA_mat[4,6] * aX_pred[4,6]) + (aA_mat[4,7] * aX_pred[4,7]) + (aA_mat[4,8] * aX_pred[4,8])) + ((aB_mat[4,1] * aU_seq[5,1]) + (aB_mat[4,2] * aU_seq[5,2]) + (aB_mat[4,3] * aU_seq[5,3]) + (aB_mat[4,4] * aU_seq[5,4]) + (aB_mat[4,5] * aU_seq[5,5]) + (aB_mat[4,6] * aU_seq[5,6]));
aX_pred[5,5] := ((aA_mat[5,1] * aX_pred[4,1]) + (aA_mat[5,2] * aX_pred[4,2]) + (aA_mat[5,3] * aX_pred[4,3]) + (aA_mat[5,4] * aX_pred[4,4]) + (aA_mat[5,5] * aX_pred[4,5]) + (aA_mat[5,6] * aX_pred[4,6]) + (aA_mat[5,7] * aX_pred[4,7]) + (aA_mat[5,8] * aX_pred[4,8])) + ((aB_mat[5,1] * aU_seq[5,1]) + (aB_mat[5,2] * aU_seq[5,2]) + (aB_mat[5,3] * aU_seq[5,3]) + (aB_mat[5,4] * aU_seq[5,4]) + (aB_mat[5,5] * aU_seq[5,5]) + (aB_mat[5,6] * aU_seq[5,6]));
aX_pred[5,6] := ((aA_mat[6,1] * aX_pred[4,1]) + (aA_mat[6,2] * aX_pred[4,2]) + (aA_mat[6,3] * aX_pred[4,3]) + (aA_mat[6,4] * aX_pred[4,4]) + (aA_mat[6,5] * aX_pred[4,5]) + (aA_mat[6,6] * aX_pred[4,6]) + (aA_mat[6,7] * aX_pred[4,7]) + (aA_mat[6,8] * aX_pred[4,8])) + ((aB_mat[6,1] * aU_seq[5,1]) + (aB_mat[6,2] * aU_seq[5,2]) + (aB_mat[6,3] * aU_seq[5,3]) + (aB_mat[6,4] * aU_seq[5,4]) + (aB_mat[6,5] * aU_seq[5,5]) + (aB_mat[6,6] * aU_seq[5,6]));
aX_pred[5,7] := ((aA_mat[7,1] * aX_pred[4,1]) + (aA_mat[7,2] * aX_pred[4,2]) + (aA_mat[7,3] * aX_pred[4,3]) + (aA_mat[7,4] * aX_pred[4,4]) + (aA_mat[7,5] * aX_pred[4,5]) + (aA_mat[7,6] * aX_pred[4,6]) + (aA_mat[7,7] * aX_pred[4,7]) + (aA_mat[7,8] * aX_pred[4,8])) + ((aB_mat[7,1] * aU_seq[5,1]) + (aB_mat[7,2] * aU_seq[5,2]) + (aB_mat[7,3] * aU_seq[5,3]) + (aB_mat[7,4] * aU_seq[5,4]) + (aB_mat[7,5] * aU_seq[5,5]) + (aB_mat[7,6] * aU_seq[5,6]));
aX_pred[5,8] := ((aA_mat[8,1] * aX_pred[4,1]) + (aA_mat[8,2] * aX_pred[4,2]) + (aA_mat[8,3] * aX_pred[4,3]) + (aA_mat[8,4] * aX_pred[4,4]) + (aA_mat[8,5] * aX_pred[4,5]) + (aA_mat[8,6] * aX_pred[4,6]) + (aA_mat[8,7] * aX_pred[4,7]) + (aA_mat[8,8] * aX_pred[4,8])) + ((aB_mat[8,1] * aU_seq[5,1]) + (aB_mat[8,2] * aU_seq[5,2]) + (aB_mat[8,3] * aU_seq[5,3]) + (aB_mat[8,4] * aU_seq[5,4]) + (aB_mat[8,5] * aU_seq[5,5]) + (aB_mat[8,6] * aU_seq[5,6]));
(* Horizon Step k = 6 *)
aX_pred[6,1] := ((aA_mat[1,1] * aX_pred[5,1]) + (aA_mat[1,2] * aX_pred[5,2]) + (aA_mat[1,3] * aX_pred[5,3]) + (aA_mat[1,4] * aX_pred[5,4]) + (aA_mat[1,5] * aX_pred[5,5]) + (aA_mat[1,6] * aX_pred[5,6]) + (aA_mat[1,7] * aX_pred[5,7]) + (aA_mat[1,8] * aX_pred[5,8])) + ((aB_mat[1,1] * aU_seq[6,1]) + (aB_mat[1,2] * aU_seq[6,2]) + (aB_mat[1,3] * aU_seq[6,3]) + (aB_mat[1,4] * aU_seq[6,4]) + (aB_mat[1,5] * aU_seq[6,5]) + (aB_mat[1,6] * aU_seq[6,6]));
aX_pred[6,2] := ((aA_mat[2,1] * aX_pred[5,1]) + (aA_mat[2,2] * aX_pred[5,2]) + (aA_mat[2,3] * aX_pred[5,3]) + (aA_mat[2,4] * aX_pred[5,4]) + (aA_mat[2,5] * aX_pred[5,5]) + (aA_mat[2,6] * aX_pred[5,6]) + (aA_mat[2,7] * aX_pred[5,7]) + (aA_mat[2,8] * aX_pred[5,8])) + ((aB_mat[2,1] * aU_seq[6,1]) + (aB_mat[2,2] * aU_seq[6,2]) + (aB_mat[2,3] * aU_seq[6,3]) + (aB_mat[2,4] * aU_seq[6,4]) + (aB_mat[2,5] * aU_seq[6,5]) + (aB_mat[2,6] * aU_seq[6,6]));
aX_pred[6,3] := ((aA_mat[3,1] * aX_pred[5,1]) + (aA_mat[3,2] * aX_pred[5,2]) + (aA_mat[3,3] * aX_pred[5,3]) + (aA_mat[3,4] * aX_pred[5,4]) + (aA_mat[3,5] * aX_pred[5,5]) + (aA_mat[3,6] * aX_pred[5,6]) + (aA_mat[3,7] * aX_pred[5,7]) + (aA_mat[3,8] * aX_pred[5,8])) + ((aB_mat[3,1] * aU_seq[6,1]) + (aB_mat[3,2] * aU_seq[6,2]) + (aB_mat[3,3] * aU_seq[6,3]) + (aB_mat[3,4] * aU_seq[6,4]) + (aB_mat[3,5] * aU_seq[6,5]) + (aB_mat[3,6] * aU_seq[6,6]));
aX_pred[6,4] := ((aA_mat[4,1] * aX_pred[5,1]) + (aA_mat[4,2] * aX_pred[5,2]) + (aA_mat[4,3] * aX_pred[5,3]) + (aA_mat[4,4] * aX_pred[5,4]) + (aA_mat[4,5] * aX_pred[5,5]) + (aA_mat[4,6] * aX_pred[5,6]) + (aA_mat[4,7] * aX_pred[5,7]) + (aA_mat[4,8] * aX_pred[5,8])) + ((aB_mat[4,1] * aU_seq[6,1]) + (aB_mat[4,2] * aU_seq[6,2]) + (aB_mat[4,3] * aU_seq[6,3]) + (aB_mat[4,4] * aU_seq[6,4]) + (aB_mat[4,5] * aU_seq[6,5]) + (aB_mat[4,6] * aU_seq[6,6]));
aX_pred[6,5] := ((aA_mat[5,1] * aX_pred[5,1]) + (aA_mat[5,2] * aX_pred[5,2]) + (aA_mat[5,3] * aX_pred[5,3]) + (aA_mat[5,4] * aX_pred[5,4]) + (aA_mat[5,5] * aX_pred[5,5]) + (aA_mat[5,6] * aX_pred[5,6]) + (aA_mat[5,7] * aX_pred[5,7]) + (aA_mat[5,8] * aX_pred[5,8])) + ((aB_mat[5,1] * aU_seq[6,1]) + (aB_mat[5,2] * aU_seq[6,2]) + (aB_mat[5,3] * aU_seq[6,3]) + (aB_mat[5,4] * aU_seq[6,4]) + (aB_mat[5,5] * aU_seq[6,5]) + (aB_mat[5,6] * aU_seq[6,6]));
aX_pred[6,6] := ((aA_mat[6,1] * aX_pred[5,1]) + (aA_mat[6,2] * aX_pred[5,2]) + (aA_mat[6,3] * aX_pred[5,3]) + (aA_mat[6,4] * aX_pred[5,4]) + (aA_mat[6,5] * aX_pred[5,5]) + (aA_mat[6,6] * aX_pred[5,6]) + (aA_mat[6,7] * aX_pred[5,7]) + (aA_mat[6,8] * aX_pred[5,8])) + ((aB_mat[6,1] * aU_seq[6,1]) + (aB_mat[6,2] * aU_seq[6,2]) + (aB_mat[6,3] * aU_seq[6,3]) + (aB_mat[6,4] * aU_seq[6,4]) + (aB_mat[6,5] * aU_seq[6,5]) + (aB_mat[6,6] * aU_seq[6,6]));
aX_pred[6,7] := ((aA_mat[7,1] * aX_pred[5,1]) + (aA_mat[7,2] * aX_pred[5,2]) + (aA_mat[7,3] * aX_pred[5,3]) + (aA_mat[7,4] * aX_pred[5,4]) + (aA_mat[7,5] * aX_pred[5,5]) + (aA_mat[7,6] * aX_pred[5,6]) + (aA_mat[7,7] * aX_pred[5,7]) + (aA_mat[7,8] * aX_pred[5,8])) + ((aB_mat[7,1] * aU_seq[6,1]) + (aB_mat[7,2] * aU_seq[6,2]) + (aB_mat[7,3] * aU_seq[6,3]) + (aB_mat[7,4] * aU_seq[6,4]) + (aB_mat[7,5] * aU_seq[6,5]) + (aB_mat[7,6] * aU_seq[6,6]));
aX_pred[6,8] := ((aA_mat[8,1] * aX_pred[5,1]) + (aA_mat[8,2] * aX_pred[5,2]) + (aA_mat[8,3] * aX_pred[5,3]) + (aA_mat[8,4] * aX_pred[5,4]) + (aA_mat[8,5] * aX_pred[5,5]) + (aA_mat[8,6] * aX_pred[5,6]) + (aA_mat[8,7] * aX_pred[5,7]) + (aA_mat[8,8] * aX_pred[5,8])) + ((aB_mat[8,1] * aU_seq[6,1]) + (aB_mat[8,2] * aU_seq[6,2]) + (aB_mat[8,3] * aU_seq[6,3]) + (aB_mat[8,4] * aU_seq[6,4]) + (aB_mat[8,5] * aU_seq[6,5]) + (aB_mat[8,6] * aU_seq[6,6]));
(* Horizon Step k = 7 *)
aX_pred[7,1] := ((aA_mat[1,1] * aX_pred[6,1]) + (aA_mat[1,2] * aX_pred[6,2]) + (aA_mat[1,3] * aX_pred[6,3]) + (aA_mat[1,4] * aX_pred[6,4]) + (aA_mat[1,5] * aX_pred[6,5]) + (aA_mat[1,6] * aX_pred[6,6]) + (aA_mat[1,7] * aX_pred[6,7]) + (aA_mat[1,8] * aX_pred[6,8])) + ((aB_mat[1,1] * aU_seq[7,1]) + (aB_mat[1,2] * aU_seq[7,2]) + (aB_mat[1,3] * aU_seq[7,3]) + (aB_mat[1,4] * aU_seq[7,4]) + (aB_mat[1,5] * aU_seq[7,5]) + (aB_mat[1,6] * aU_seq[7,6]));
aX_pred[7,2] := ((aA_mat[2,1] * aX_pred[6,1]) + (aA_mat[2,2] * aX_pred[6,2]) + (aA_mat[2,3] * aX_pred[6,3]) + (aA_mat[2,4] * aX_pred[6,4]) + (aA_mat[2,5] * aX_pred[6,5]) + (aA_mat[2,6] * aX_pred[6,6]) + (aA_mat[2,7] * aX_pred[6,7]) + (aA_mat[2,8] * aX_pred[6,8])) + ((aB_mat[2,1] * aU_seq[7,1]) + (aB_mat[2,2] * aU_seq[7,2]) + (aB_mat[2,3] * aU_seq[7,3]) + (aB_mat[2,4] * aU_seq[7,4]) + (aB_mat[2,5] * aU_seq[7,5]) + (aB_mat[2,6] * aU_seq[7,6]));
aX_pred[7,3] := ((aA_mat[3,1] * aX_pred[6,1]) + (aA_mat[3,2] * aX_pred[6,2]) + (aA_mat[3,3] * aX_pred[6,3]) + (aA_mat[3,4] * aX_pred[6,4]) + (aA_mat[3,5] * aX_pred[6,5]) + (aA_mat[3,6] * aX_pred[6,6]) + (aA_mat[3,7] * aX_pred[6,7]) + (aA_mat[3,8] * aX_pred[6,8])) + ((aB_mat[3,1] * aU_seq[7,1]) + (aB_mat[3,2] * aU_seq[7,2]) + (aB_mat[3,3] * aU_seq[7,3]) + (aB_mat[3,4] * aU_seq[7,4]) + (aB_mat[3,5] * aU_seq[7,5]) + (aB_mat[3,6] * aU_seq[7,6]));
aX_pred[7,4] := ((aA_mat[4,1] * aX_pred[6,1]) + (aA_mat[4,2] * aX_pred[6,2]) + (aA_mat[4,3] * aX_pred[6,3]) + (aA_mat[4,4] * aX_pred[6,4]) + (aA_mat[4,5] * aX_pred[6,5]) + (aA_mat[4,6] * aX_pred[6,6]) + (aA_mat[4,7] * aX_pred[6,7]) + (aA_mat[4,8] * aX_pred[6,8])) + ((aB_mat[4,1] * aU_seq[7,1]) + (aB_mat[4,2] * aU_seq[7,2]) + (aB_mat[4,3] * aU_seq[7,3]) + (aB_mat[4,4] * aU_seq[7,4]) + (aB_mat[4,5] * aU_seq[7,5]) + (aB_mat[4,6] * aU_seq[7,6]));
aX_pred[7,5] := ((aA_mat[5,1] * aX_pred[6,1]) + (aA_mat[5,2] * aX_pred[6,2]) + (aA_mat[5,3] * aX_pred[6,3]) + (aA_mat[5,4] * aX_pred[6,4]) + (aA_mat[5,5] * aX_pred[6,5]) + (aA_mat[5,6] * aX_pred[6,6]) + (aA_mat[5,7] * aX_pred[6,7]) + (aA_mat[5,8] * aX_pred[6,8])) + ((aB_mat[5,1] * aU_seq[7,1]) + (aB_mat[5,2] * aU_seq[7,2]) + (aB_mat[5,3] * aU_seq[7,3]) + (aB_mat[5,4] * aU_seq[7,4]) + (aB_mat[5,5] * aU_seq[7,5]) + (aB_mat[5,6] * aU_seq[7,6]));
aX_pred[7,6] := ((aA_mat[6,1] * aX_pred[6,1]) + (aA_mat[6,2] * aX_pred[6,2]) + (aA_mat[6,3] * aX_pred[6,3]) + (aA_mat[6,4] * aX_pred[6,4]) + (aA_mat[6,5] * aX_pred[6,5]) + (aA_mat[6,6] * aX_pred[6,6]) + (aA_mat[6,7] * aX_pred[6,7]) + (aA_mat[6,8] * aX_pred[6,8])) + ((aB_mat[6,1] * aU_seq[7,1]) + (aB_mat[6,2] * aU_seq[7,2]) + (aB_mat[6,3] * aU_seq[7,3]) + (aB_mat[6,4] * aU_seq[7,4]) + (aB_mat[6,5] * aU_seq[7,5]) + (aB_mat[6,6] * aU_seq[7,6]));
aX_pred[7,7] := ((aA_mat[7,1] * aX_pred[6,1]) + (aA_mat[7,2] * aX_pred[6,2]) + (aA_mat[7,3] * aX_pred[6,3]) + (aA_mat[7,4] * aX_pred[6,4]) + (aA_mat[7,5] * aX_pred[6,5]) + (aA_mat[7,6] * aX_pred[6,6]) + (aA_mat[7,7] * aX_pred[6,7]) + (aA_mat[7,8] * aX_pred[6,8])) + ((aB_mat[7,1] * aU_seq[7,1]) + (aB_mat[7,2] * aU_seq[7,2]) + (aB_mat[7,3] * aU_seq[7,3]) + (aB_mat[7,4] * aU_seq[7,4]) + (aB_mat[7,5] * aU_seq[7,5]) + (aB_mat[7,6] * aU_seq[7,6]));
aX_pred[7,8] := ((aA_mat[8,1] * aX_pred[6,1]) + (aA_mat[8,2] * aX_pred[6,2]) + (aA_mat[8,3] * aX_pred[6,3]) + (aA_mat[8,4] * aX_pred[6,4]) + (aA_mat[8,5] * aX_pred[6,5]) + (aA_mat[8,6] * aX_pred[6,6]) + (aA_mat[8,7] * aX_pred[6,7]) + (aA_mat[8,8] * aX_pred[6,8])) + ((aB_mat[8,1] * aU_seq[7,1]) + (aB_mat[8,2] * aU_seq[7,2]) + (aB_mat[8,3] * aU_seq[7,3]) + (aB_mat[8,4] * aU_seq[7,4]) + (aB_mat[8,5] * aU_seq[7,5]) + (aB_mat[8,6] * aU_seq[7,6]));
(* Horizon Step k = 8 *)
aX_pred[8,1] := ((aA_mat[1,1] * aX_pred[7,1]) + (aA_mat[1,2] * aX_pred[7,2]) + (aA_mat[1,3] * aX_pred[7,3]) + (aA_mat[1,4] * aX_pred[7,4]) + (aA_mat[1,5] * aX_pred[7,5]) + (aA_mat[1,6] * aX_pred[7,6]) + (aA_mat[1,7] * aX_pred[7,7]) + (aA_mat[1,8] * aX_pred[7,8])) + ((aB_mat[1,1] * aU_seq[8,1]) + (aB_mat[1,2] * aU_seq[8,2]) + (aB_mat[1,3] * aU_seq[8,3]) + (aB_mat[1,4] * aU_seq[8,4]) + (aB_mat[1,5] * aU_seq[8,5]) + (aB_mat[1,6] * aU_seq[8,6]));
aX_pred[8,2] := ((aA_mat[2,1] * aX_pred[7,1]) + (aA_mat[2,2] * aX_pred[7,2]) + (aA_mat[2,3] * aX_pred[7,3]) + (aA_mat[2,4] * aX_pred[7,4]) + (aA_mat[2,5] * aX_pred[7,5]) + (aA_mat[2,6] * aX_pred[7,6]) + (aA_mat[2,7] * aX_pred[7,7]) + (aA_mat[2,8] * aX_pred[7,8])) + ((aB_mat[2,1] * aU_seq[8,1]) + (aB_mat[2,2] * aU_seq[8,2]) + (aB_mat[2,3] * aU_seq[8,3]) + (aB_mat[2,4] * aU_seq[8,4]) + (aB_mat[2,5] * aU_seq[8,5]) + (aB_mat[2,6] * aU_seq[8,6]));
aX_pred[8,3] := ((aA_mat[3,1] * aX_pred[7,1]) + (aA_mat[3,2] * aX_pred[7,2]) + (aA_mat[3,3] * aX_pred[7,3]) + (aA_mat[3,4] * aX_pred[7,4]) + (aA_mat[3,5] * aX_pred[7,5]) + (aA_mat[3,6] * aX_pred[7,6]) + (aA_mat[3,7] * aX_pred[7,7]) + (aA_mat[3,8] * aX_pred[7,8])) + ((aB_mat[3,1] * aU_seq[8,1]) + (aB_mat[3,2] * aU_seq[8,2]) + (aB_mat[3,3] * aU_seq[8,3]) + (aB_mat[3,4] * aU_seq[8,4]) + (aB_mat[3,5] * aU_seq[8,5]) + (aB_mat[3,6] * aU_seq[8,6]));
aX_pred[8,4] := ((aA_mat[4,1] * aX_pred[7,1]) + (aA_mat[4,2] * aX_pred[7,2]) + (aA_mat[4,3] * aX_pred[7,3]) + (aA_mat[4,4] * aX_pred[7,4]) + (aA_mat[4,5] * aX_pred[7,5]) + (aA_mat[4,6] * aX_pred[7,6]) + (aA_mat[4,7] * aX_pred[7,7]) + (aA_mat[4,8] * aX_pred[7,8])) + ((aB_mat[4,1] * aU_seq[8,1]) + (aB_mat[4,2] * aU_seq[8,2]) + (aB_mat[4,3] * aU_seq[8,3]) + (aB_mat[4,4] * aU_seq[8,4]) + (aB_mat[4,5] * aU_seq[8,5]) + (aB_mat[4,6] * aU_seq[8,6]));
aX_pred[8,5] := ((aA_mat[5,1] * aX_pred[7,1]) + (aA_mat[5,2] * aX_pred[7,2]) + (aA_mat[5,3] * aX_pred[7,3]) + (aA_mat[5,4] * aX_pred[7,4]) + (aA_mat[5,5] * aX_pred[7,5]) + (aA_mat[5,6] * aX_pred[7,6]) + (aA_mat[5,7] * aX_pred[7,7]) + (aA_mat[5,8] * aX_pred[7,8])) + ((aB_mat[5,1] * aU_seq[8,1]) + (aB_mat[5,2] * aU_seq[8,2]) + (aB_mat[5,3] * aU_seq[8,3]) + (aB_mat[5,4] * aU_seq[8,4]) + (aB_mat[5,5] * aU_seq[8,5]) + (aB_mat[5,6] * aU_seq[8,6]));
aX_pred[8,6] := ((aA_mat[6,1] * aX_pred[7,1]) + (aA_mat[6,2] * aX_pred[7,2]) + (aA_mat[6,3] * aX_pred[7,3]) + (aA_mat[6,4] * aX_pred[7,4]) + (aA_mat[6,5] * aX_pred[7,5]) + (aA_mat[6,6] * aX_pred[7,6]) + (aA_mat[6,7] * aX_pred[7,7]) + (aA_mat[6,8] * aX_pred[7,8])) + ((aB_mat[6,1] * aU_seq[8,1]) + (aB_mat[6,2] * aU_seq[8,2]) + (aB_mat[6,3] * aU_seq[8,3]) + (aB_mat[6,4] * aU_seq[8,4]) + (aB_mat[6,5] * aU_seq[8,5]) + (aB_mat[6,6] * aU_seq[8,6]));
aX_pred[8,7] := ((aA_mat[7,1] * aX_pred[7,1]) + (aA_mat[7,2] * aX_pred[7,2]) + (aA_mat[7,3] * aX_pred[7,3]) + (aA_mat[7,4] * aX_pred[7,4]) + (aA_mat[7,5] * aX_pred[7,5]) + (aA_mat[7,6] * aX_pred[7,6]) + (aA_mat[7,7] * aX_pred[7,7]) + (aA_mat[7,8] * aX_pred[7,8])) + ((aB_mat[7,1] * aU_seq[8,1]) + (aB_mat[7,2] * aU_seq[8,2]) + (aB_mat[7,3] * aU_seq[8,3]) + (aB_mat[7,4] * aU_seq[8,4]) + (aB_mat[7,5] * aU_seq[8,5]) + (aB_mat[7,6] * aU_seq[8,6]));
aX_pred[8,8] := ((aA_mat[8,1] * aX_pred[7,1]) + (aA_mat[8,2] * aX_pred[7,2]) + (aA_mat[8,3] * aX_pred[7,3]) + (aA_mat[8,4] * aX_pred[7,4]) + (aA_mat[8,5] * aX_pred[7,5]) + (aA_mat[8,6] * aX_pred[7,6]) + (aA_mat[8,7] * aX_pred[7,7]) + (aA_mat[8,8] * aX_pred[7,8])) + ((aB_mat[8,1] * aU_seq[8,1]) + (aB_mat[8,2] * aU_seq[8,2]) + (aB_mat[8,3] * aU_seq[8,3]) + (aB_mat[8,4] * aU_seq[8,4]) + (aB_mat[8,5] * aU_seq[8,5]) + (aB_mat[8,6] * aU_seq[8,6]));

(* --- Pass 2.B: Explicit Backward Adjoint Costate Propagation --- *)
(* Terminal Costate at k = 8: lambda[8, i] = P_term[i] * (x_pred[8, i] - x_ref[i]) *)
aLambda[8,1] := aP_term_diag[1] * (aX_pred[8,1] - arX_ref[1]);
aLambda[8,2] := aP_term_diag[2] * (aX_pred[8,2] - arX_ref[2]);
aLambda[8,3] := aP_term_diag[3] * (aX_pred[8,3] - arX_ref[3]);
aLambda[8,4] := aP_term_diag[4] * (aX_pred[8,4] - arX_ref[4]);
aLambda[8,5] := aP_term_diag[5] * (aX_pred[8,5] - arX_ref[5]);
aLambda[8,6] := aP_term_diag[6] * (aX_pred[8,6] - arX_ref[6]);
aLambda[8,7] := aP_term_diag[7] * (aX_pred[8,7] - arX_ref[7]);
aLambda[8,8] := aP_term_diag[8] * (aX_pred[8,8] - arX_ref[8]);

(* Costates for k = 7 down to 1: lambda[k, i] = Q[i]*(x_pred[k,i]-x_ref[i]) + Sum(A[m,i]*lambda[k+1,m]) *)
(* Horizon Step k = 7 *)
aLambda[7,1] := (aQ_diag[1] * (aX_pred[7,1] - arX_ref[1])) + ((aA_mat[1,1] * aLambda[8,1]) + (aA_mat[2,1] * aLambda[8,2]) + (aA_mat[3,1] * aLambda[8,3]) + (aA_mat[4,1] * aLambda[8,4]) + (aA_mat[5,1] * aLambda[8,5]) + (aA_mat[6,1] * aLambda[8,6]) + (aA_mat[7,1] * aLambda[8,7]) + (aA_mat[8,1] * aLambda[8,8]));
aLambda[7,2] := (aQ_diag[2] * (aX_pred[7,2] - arX_ref[2])) + ((aA_mat[1,2] * aLambda[8,1]) + (aA_mat[2,2] * aLambda[8,2]) + (aA_mat[3,2] * aLambda[8,3]) + (aA_mat[4,2] * aLambda[8,4]) + (aA_mat[5,2] * aLambda[8,5]) + (aA_mat[6,2] * aLambda[8,6]) + (aA_mat[7,2] * aLambda[8,7]) + (aA_mat[8,2] * aLambda[8,8]));
aLambda[7,3] := (aQ_diag[3] * (aX_pred[7,3] - arX_ref[3])) + ((aA_mat[1,3] * aLambda[8,1]) + (aA_mat[2,3] * aLambda[8,2]) + (aA_mat[3,3] * aLambda[8,3]) + (aA_mat[4,3] * aLambda[8,4]) + (aA_mat[5,3] * aLambda[8,5]) + (aA_mat[6,3] * aLambda[8,6]) + (aA_mat[7,3] * aLambda[8,7]) + (aA_mat[8,3] * aLambda[8,8]));
aLambda[7,4] := (aQ_diag[4] * (aX_pred[7,4] - arX_ref[4])) + ((aA_mat[1,4] * aLambda[8,1]) + (aA_mat[2,4] * aLambda[8,2]) + (aA_mat[3,4] * aLambda[8,3]) + (aA_mat[4,4] * aLambda[8,4]) + (aA_mat[5,4] * aLambda[8,5]) + (aA_mat[6,4] * aLambda[8,6]) + (aA_mat[7,4] * aLambda[8,7]) + (aA_mat[8,4] * aLambda[8,8]));
aLambda[7,5] := (aQ_diag[5] * (aX_pred[7,5] - arX_ref[5])) + ((aA_mat[1,5] * aLambda[8,1]) + (aA_mat[2,5] * aLambda[8,2]) + (aA_mat[3,5] * aLambda[8,3]) + (aA_mat[4,5] * aLambda[8,4]) + (aA_mat[5,5] * aLambda[8,5]) + (aA_mat[6,5] * aLambda[8,6]) + (aA_mat[7,5] * aLambda[8,7]) + (aA_mat[8,5] * aLambda[8,8]));
aLambda[7,6] := (aQ_diag[6] * (aX_pred[7,6] - arX_ref[6])) + ((aA_mat[1,6] * aLambda[8,1]) + (aA_mat[2,6] * aLambda[8,2]) + (aA_mat[3,6] * aLambda[8,3]) + (aA_mat[4,6] * aLambda[8,4]) + (aA_mat[5,6] * aLambda[8,5]) + (aA_mat[6,6] * aLambda[8,6]) + (aA_mat[7,6] * aLambda[8,7]) + (aA_mat[8,6] * aLambda[8,8]));
aLambda[7,7] := (aQ_diag[7] * (aX_pred[7,7] - arX_ref[7])) + ((aA_mat[1,7] * aLambda[8,1]) + (aA_mat[2,7] * aLambda[8,2]) + (aA_mat[3,7] * aLambda[8,3]) + (aA_mat[4,7] * aLambda[8,4]) + (aA_mat[5,7] * aLambda[8,5]) + (aA_mat[6,7] * aLambda[8,6]) + (aA_mat[7,7] * aLambda[8,7]) + (aA_mat[8,7] * aLambda[8,8]));
aLambda[7,8] := (aQ_diag[8] * (aX_pred[7,8] - arX_ref[8])) + ((aA_mat[1,8] * aLambda[8,1]) + (aA_mat[2,8] * aLambda[8,2]) + (aA_mat[3,8] * aLambda[8,3]) + (aA_mat[4,8] * aLambda[8,4]) + (aA_mat[5,8] * aLambda[8,5]) + (aA_mat[6,8] * aLambda[8,6]) + (aA_mat[7,8] * aLambda[8,7]) + (aA_mat[8,8] * aLambda[8,8]));
(* Horizon Step k = 6 *)
aLambda[6,1] := (aQ_diag[1] * (aX_pred[6,1] - arX_ref[1])) + ((aA_mat[1,1] * aLambda[7,1]) + (aA_mat[2,1] * aLambda[7,2]) + (aA_mat[3,1] * aLambda[7,3]) + (aA_mat[4,1] * aLambda[7,4]) + (aA_mat[5,1] * aLambda[7,5]) + (aA_mat[6,1] * aLambda[7,6]) + (aA_mat[7,1] * aLambda[7,7]) + (aA_mat[8,1] * aLambda[7,8]));
aLambda[6,2] := (aQ_diag[2] * (aX_pred[6,2] - arX_ref[2])) + ((aA_mat[1,2] * aLambda[7,1]) + (aA_mat[2,2] * aLambda[7,2]) + (aA_mat[3,2] * aLambda[7,3]) + (aA_mat[4,2] * aLambda[7,4]) + (aA_mat[5,2] * aLambda[7,5]) + (aA_mat[6,2] * aLambda[7,6]) + (aA_mat[7,2] * aLambda[7,7]) + (aA_mat[8,2] * aLambda[7,8]));
aLambda[6,3] := (aQ_diag[3] * (aX_pred[6,3] - arX_ref[3])) + ((aA_mat[1,3] * aLambda[7,1]) + (aA_mat[2,3] * aLambda[7,2]) + (aA_mat[3,3] * aLambda[7,3]) + (aA_mat[4,3] * aLambda[7,4]) + (aA_mat[5,3] * aLambda[7,5]) + (aA_mat[6,3] * aLambda[7,6]) + (aA_mat[7,3] * aLambda[7,7]) + (aA_mat[8,3] * aLambda[7,8]));
aLambda[6,4] := (aQ_diag[4] * (aX_pred[6,4] - arX_ref[4])) + ((aA_mat[1,4] * aLambda[7,1]) + (aA_mat[2,4] * aLambda[7,2]) + (aA_mat[3,4] * aLambda[7,3]) + (aA_mat[4,4] * aLambda[7,4]) + (aA_mat[5,4] * aLambda[7,5]) + (aA_mat[6,4] * aLambda[7,6]) + (aA_mat[7,4] * aLambda[7,7]) + (aA_mat[8,4] * aLambda[7,8]));
aLambda[6,5] := (aQ_diag[5] * (aX_pred[6,5] - arX_ref[5])) + ((aA_mat[1,5] * aLambda[7,1]) + (aA_mat[2,5] * aLambda[7,2]) + (aA_mat[3,5] * aLambda[7,3]) + (aA_mat[4,5] * aLambda[7,4]) + (aA_mat[5,5] * aLambda[7,5]) + (aA_mat[6,5] * aLambda[7,6]) + (aA_mat[7,5] * aLambda[7,7]) + (aA_mat[8,5] * aLambda[7,8]));
aLambda[6,6] := (aQ_diag[6] * (aX_pred[6,6] - arX_ref[6])) + ((aA_mat[1,6] * aLambda[7,1]) + (aA_mat[2,6] * aLambda[7,2]) + (aA_mat[3,6] * aLambda[7,3]) + (aA_mat[4,6] * aLambda[7,4]) + (aA_mat[5,6] * aLambda[7,5]) + (aA_mat[6,6] * aLambda[7,6]) + (aA_mat[7,6] * aLambda[7,7]) + (aA_mat[8,6] * aLambda[7,8]));
aLambda[6,7] := (aQ_diag[7] * (aX_pred[6,7] - arX_ref[7])) + ((aA_mat[1,7] * aLambda[7,1]) + (aA_mat[2,7] * aLambda[7,2]) + (aA_mat[3,7] * aLambda[7,3]) + (aA_mat[4,7] * aLambda[7,4]) + (aA_mat[5,7] * aLambda[7,5]) + (aA_mat[6,7] * aLambda[7,6]) + (aA_mat[7,7] * aLambda[7,7]) + (aA_mat[8,7] * aLambda[7,8]));
aLambda[6,8] := (aQ_diag[8] * (aX_pred[6,8] - arX_ref[8])) + ((aA_mat[1,8] * aLambda[7,1]) + (aA_mat[2,8] * aLambda[7,2]) + (aA_mat[3,8] * aLambda[7,3]) + (aA_mat[4,8] * aLambda[7,4]) + (aA_mat[5,8] * aLambda[7,5]) + (aA_mat[6,8] * aLambda[7,6]) + (aA_mat[7,8] * aLambda[7,7]) + (aA_mat[8,8] * aLambda[7,8]));
(* Horizon Step k = 5 *)
aLambda[5,1] := (aQ_diag[1] * (aX_pred[5,1] - arX_ref[1])) + ((aA_mat[1,1] * aLambda[6,1]) + (aA_mat[2,1] * aLambda[6,2]) + (aA_mat[3,1] * aLambda[6,3]) + (aA_mat[4,1] * aLambda[6,4]) + (aA_mat[5,1] * aLambda[6,5]) + (aA_mat[6,1] * aLambda[6,6]) + (aA_mat[7,1] * aLambda[6,7]) + (aA_mat[8,1] * aLambda[6,8]));
aLambda[5,2] := (aQ_diag[2] * (aX_pred[5,2] - arX_ref[2])) + ((aA_mat[1,2] * aLambda[6,1]) + (aA_mat[2,2] * aLambda[6,2]) + (aA_mat[3,2] * aLambda[6,3]) + (aA_mat[4,2] * aLambda[6,4]) + (aA_mat[5,2] * aLambda[6,5]) + (aA_mat[6,2] * aLambda[6,6]) + (aA_mat[7,2] * aLambda[6,7]) + (aA_mat[8,2] * aLambda[6,8]));
aLambda[5,3] := (aQ_diag[3] * (aX_pred[5,3] - arX_ref[3])) + ((aA_mat[1,3] * aLambda[6,1]) + (aA_mat[2,3] * aLambda[6,2]) + (aA_mat[3,3] * aLambda[6,3]) + (aA_mat[4,3] * aLambda[6,4]) + (aA_mat[5,3] * aLambda[6,5]) + (aA_mat[6,3] * aLambda[6,6]) + (aA_mat[7,3] * aLambda[6,7]) + (aA_mat[8,3] * aLambda[6,8]));
aLambda[5,4] := (aQ_diag[4] * (aX_pred[5,4] - arX_ref[4])) + ((aA_mat[1,4] * aLambda[6,1]) + (aA_mat[2,4] * aLambda[6,2]) + (aA_mat[3,4] * aLambda[6,3]) + (aA_mat[4,4] * aLambda[6,4]) + (aA_mat[5,4] * aLambda[6,5]) + (aA_mat[6,4] * aLambda[6,6]) + (aA_mat[7,4] * aLambda[6,7]) + (aA_mat[8,4] * aLambda[6,8]));
aLambda[5,5] := (aQ_diag[5] * (aX_pred[5,5] - arX_ref[5])) + ((aA_mat[1,5] * aLambda[6,1]) + (aA_mat[2,5] * aLambda[6,2]) + (aA_mat[3,5] * aLambda[6,3]) + (aA_mat[4,5] * aLambda[6,4]) + (aA_mat[5,5] * aLambda[6,5]) + (aA_mat[6,5] * aLambda[6,6]) + (aA_mat[7,5] * aLambda[6,7]) + (aA_mat[8,5] * aLambda[6,8]));
aLambda[5,6] := (aQ_diag[6] * (aX_pred[5,6] - arX_ref[6])) + ((aA_mat[1,6] * aLambda[6,1]) + (aA_mat[2,6] * aLambda[6,2]) + (aA_mat[3,6] * aLambda[6,3]) + (aA_mat[4,6] * aLambda[6,4]) + (aA_mat[5,6] * aLambda[6,5]) + (aA_mat[6,6] * aLambda[6,6]) + (aA_mat[7,6] * aLambda[6,7]) + (aA_mat[8,6] * aLambda[6,8]));
aLambda[5,7] := (aQ_diag[7] * (aX_pred[5,7] - arX_ref[7])) + ((aA_mat[1,7] * aLambda[6,1]) + (aA_mat[2,7] * aLambda[6,2]) + (aA_mat[3,7] * aLambda[6,3]) + (aA_mat[4,7] * aLambda[6,4]) + (aA_mat[5,7] * aLambda[6,5]) + (aA_mat[6,7] * aLambda[6,6]) + (aA_mat[7,7] * aLambda[6,7]) + (aA_mat[8,7] * aLambda[6,8]));
aLambda[5,8] := (aQ_diag[8] * (aX_pred[5,8] - arX_ref[8])) + ((aA_mat[1,8] * aLambda[6,1]) + (aA_mat[2,8] * aLambda[6,2]) + (aA_mat[3,8] * aLambda[6,3]) + (aA_mat[4,8] * aLambda[6,4]) + (aA_mat[5,8] * aLambda[6,5]) + (aA_mat[6,8] * aLambda[6,6]) + (aA_mat[7,8] * aLambda[6,7]) + (aA_mat[8,8] * aLambda[6,8]));
(* Horizon Step k = 4 *)
aLambda[4,1] := (aQ_diag[1] * (aX_pred[4,1] - arX_ref[1])) + ((aA_mat[1,1] * aLambda[5,1]) + (aA_mat[2,1] * aLambda[5,2]) + (aA_mat[3,1] * aLambda[5,3]) + (aA_mat[4,1] * aLambda[5,4]) + (aA_mat[5,1] * aLambda[5,5]) + (aA_mat[6,1] * aLambda[5,6]) + (aA_mat[7,1] * aLambda[5,7]) + (aA_mat[8,1] * aLambda[5,8]));
aLambda[4,2] := (aQ_diag[2] * (aX_pred[4,2] - arX_ref[2])) + ((aA_mat[1,2] * aLambda[5,1]) + (aA_mat[2,2] * aLambda[5,2]) + (aA_mat[3,2] * aLambda[5,3]) + (aA_mat[4,2] * aLambda[5,4]) + (aA_mat[5,2] * aLambda[5,5]) + (aA_mat[6,2] * aLambda[5,6]) + (aA_mat[7,2] * aLambda[5,7]) + (aA_mat[8,2] * aLambda[5,8]));
aLambda[4,3] := (aQ_diag[3] * (aX_pred[4,3] - arX_ref[3])) + ((aA_mat[1,3] * aLambda[5,1]) + (aA_mat[2,3] * aLambda[5,2]) + (aA_mat[3,3] * aLambda[5,3]) + (aA_mat[4,3] * aLambda[5,4]) + (aA_mat[5,3] * aLambda[5,5]) + (aA_mat[6,3] * aLambda[5,6]) + (aA_mat[7,3] * aLambda[5,7]) + (aA_mat[8,3] * aLambda[5,8]));
aLambda[4,4] := (aQ_diag[4] * (aX_pred[4,4] - arX_ref[4])) + ((aA_mat[1,4] * aLambda[5,1]) + (aA_mat[2,4] * aLambda[5,2]) + (aA_mat[3,4] * aLambda[5,3]) + (aA_mat[4,4] * aLambda[5,4]) + (aA_mat[5,4] * aLambda[5,5]) + (aA_mat[6,4] * aLambda[5,6]) + (aA_mat[7,4] * aLambda[5,7]) + (aA_mat[8,4] * aLambda[5,8]));
aLambda[4,5] := (aQ_diag[5] * (aX_pred[4,5] - arX_ref[5])) + ((aA_mat[1,5] * aLambda[5,1]) + (aA_mat[2,5] * aLambda[5,2]) + (aA_mat[3,5] * aLambda[5,3]) + (aA_mat[4,5] * aLambda[5,4]) + (aA_mat[5,5] * aLambda[5,5]) + (aA_mat[6,5] * aLambda[5,6]) + (aA_mat[7,5] * aLambda[5,7]) + (aA_mat[8,5] * aLambda[5,8]));
aLambda[4,6] := (aQ_diag[6] * (aX_pred[4,6] - arX_ref[6])) + ((aA_mat[1,6] * aLambda[5,1]) + (aA_mat[2,6] * aLambda[5,2]) + (aA_mat[3,6] * aLambda[5,3]) + (aA_mat[4,6] * aLambda[5,4]) + (aA_mat[5,6] * aLambda[5,5]) + (aA_mat[6,6] * aLambda[5,6]) + (aA_mat[7,6] * aLambda[5,7]) + (aA_mat[8,6] * aLambda[5,8]));
aLambda[4,7] := (aQ_diag[7] * (aX_pred[4,7] - arX_ref[7])) + ((aA_mat[1,7] * aLambda[5,1]) + (aA_mat[2,7] * aLambda[5,2]) + (aA_mat[3,7] * aLambda[5,3]) + (aA_mat[4,7] * aLambda[5,4]) + (aA_mat[5,7] * aLambda[5,5]) + (aA_mat[6,7] * aLambda[5,6]) + (aA_mat[7,7] * aLambda[5,7]) + (aA_mat[8,7] * aLambda[5,8]));
aLambda[4,8] := (aQ_diag[8] * (aX_pred[4,8] - arX_ref[8])) + ((aA_mat[1,8] * aLambda[5,1]) + (aA_mat[2,8] * aLambda[5,2]) + (aA_mat[3,8] * aLambda[5,3]) + (aA_mat[4,8] * aLambda[5,4]) + (aA_mat[5,8] * aLambda[5,5]) + (aA_mat[6,8] * aLambda[5,6]) + (aA_mat[7,8] * aLambda[5,7]) + (aA_mat[8,8] * aLambda[5,8]));
(* Horizon Step k = 3 *)
aLambda[3,1] := (aQ_diag[1] * (aX_pred[3,1] - arX_ref[1])) + ((aA_mat[1,1] * aLambda[4,1]) + (aA_mat[2,1] * aLambda[4,2]) + (aA_mat[3,1] * aLambda[4,3]) + (aA_mat[4,1] * aLambda[4,4]) + (aA_mat[5,1] * aLambda[4,5]) + (aA_mat[6,1] * aLambda[4,6]) + (aA_mat[7,1] * aLambda[4,7]) + (aA_mat[8,1] * aLambda[4,8]));
aLambda[3,2] := (aQ_diag[2] * (aX_pred[3,2] - arX_ref[2])) + ((aA_mat[1,2] * aLambda[4,1]) + (aA_mat[2,2] * aLambda[4,2]) + (aA_mat[3,2] * aLambda[4,3]) + (aA_mat[4,2] * aLambda[4,4]) + (aA_mat[5,2] * aLambda[4,5]) + (aA_mat[6,2] * aLambda[4,6]) + (aA_mat[7,2] * aLambda[4,7]) + (aA_mat[8,2] * aLambda[4,8]));
aLambda[3,3] := (aQ_diag[3] * (aX_pred[3,3] - arX_ref[3])) + ((aA_mat[1,3] * aLambda[4,1]) + (aA_mat[2,3] * aLambda[4,2]) + (aA_mat[3,3] * aLambda[4,3]) + (aA_mat[4,3] * aLambda[4,4]) + (aA_mat[5,3] * aLambda[4,5]) + (aA_mat[6,3] * aLambda[4,6]) + (aA_mat[7,3] * aLambda[4,7]) + (aA_mat[8,3] * aLambda[4,8]));
aLambda[3,4] := (aQ_diag[4] * (aX_pred[3,4] - arX_ref[4])) + ((aA_mat[1,4] * aLambda[4,1]) + (aA_mat[2,4] * aLambda[4,2]) + (aA_mat[3,4] * aLambda[4,3]) + (aA_mat[4,4] * aLambda[4,4]) + (aA_mat[5,4] * aLambda[4,5]) + (aA_mat[6,4] * aLambda[4,6]) + (aA_mat[7,4] * aLambda[4,7]) + (aA_mat[8,4] * aLambda[4,8]));
aLambda[3,5] := (aQ_diag[5] * (aX_pred[3,5] - arX_ref[5])) + ((aA_mat[1,5] * aLambda[4,1]) + (aA_mat[2,5] * aLambda[4,2]) + (aA_mat[3,5] * aLambda[4,3]) + (aA_mat[4,5] * aLambda[4,4]) + (aA_mat[5,5] * aLambda[4,5]) + (aA_mat[6,5] * aLambda[4,6]) + (aA_mat[7,5] * aLambda[4,7]) + (aA_mat[8,5] * aLambda[4,8]));
aLambda[3,6] := (aQ_diag[6] * (aX_pred[3,6] - arX_ref[6])) + ((aA_mat[1,6] * aLambda[4,1]) + (aA_mat[2,6] * aLambda[4,2]) + (aA_mat[3,6] * aLambda[4,3]) + (aA_mat[4,6] * aLambda[4,4]) + (aA_mat[5,6] * aLambda[4,5]) + (aA_mat[6,6] * aLambda[4,6]) + (aA_mat[7,6] * aLambda[4,7]) + (aA_mat[8,6] * aLambda[4,8]));
aLambda[3,7] := (aQ_diag[7] * (aX_pred[3,7] - arX_ref[7])) + ((aA_mat[1,7] * aLambda[4,1]) + (aA_mat[2,7] * aLambda[4,2]) + (aA_mat[3,7] * aLambda[4,3]) + (aA_mat[4,7] * aLambda[4,4]) + (aA_mat[5,7] * aLambda[4,5]) + (aA_mat[6,7] * aLambda[4,6]) + (aA_mat[7,7] * aLambda[4,7]) + (aA_mat[8,7] * aLambda[4,8]));
aLambda[3,8] := (aQ_diag[8] * (aX_pred[3,8] - arX_ref[8])) + ((aA_mat[1,8] * aLambda[4,1]) + (aA_mat[2,8] * aLambda[4,2]) + (aA_mat[3,8] * aLambda[4,3]) + (aA_mat[4,8] * aLambda[4,4]) + (aA_mat[5,8] * aLambda[4,5]) + (aA_mat[6,8] * aLambda[4,6]) + (aA_mat[7,8] * aLambda[4,7]) + (aA_mat[8,8] * aLambda[4,8]));
(* Horizon Step k = 2 *)
aLambda[2,1] := (aQ_diag[1] * (aX_pred[2,1] - arX_ref[1])) + ((aA_mat[1,1] * aLambda[3,1]) + (aA_mat[2,1] * aLambda[3,2]) + (aA_mat[3,1] * aLambda[3,3]) + (aA_mat[4,1] * aLambda[3,4]) + (aA_mat[5,1] * aLambda[3,5]) + (aA_mat[6,1] * aLambda[3,6]) + (aA_mat[7,1] * aLambda[3,7]) + (aA_mat[8,1] * aLambda[3,8]));
aLambda[2,2] := (aQ_diag[2] * (aX_pred[2,2] - arX_ref[2])) + ((aA_mat[1,2] * aLambda[3,1]) + (aA_mat[2,2] * aLambda[3,2]) + (aA_mat[3,2] * aLambda[3,3]) + (aA_mat[4,2] * aLambda[3,4]) + (aA_mat[5,2] * aLambda[3,5]) + (aA_mat[6,2] * aLambda[3,6]) + (aA_mat[7,2] * aLambda[3,7]) + (aA_mat[8,2] * aLambda[3,8]));
aLambda[2,3] := (aQ_diag[3] * (aX_pred[2,3] - arX_ref[3])) + ((aA_mat[1,3] * aLambda[3,1]) + (aA_mat[2,3] * aLambda[3,2]) + (aA_mat[3,3] * aLambda[3,3]) + (aA_mat[4,3] * aLambda[3,4]) + (aA_mat[5,3] * aLambda[3,5]) + (aA_mat[6,3] * aLambda[3,6]) + (aA_mat[7,3] * aLambda[3,7]) + (aA_mat[8,3] * aLambda[3,8]));
aLambda[2,4] := (aQ_diag[4] * (aX_pred[2,4] - arX_ref[4])) + ((aA_mat[1,4] * aLambda[3,1]) + (aA_mat[2,4] * aLambda[3,2]) + (aA_mat[3,4] * aLambda[3,3]) + (aA_mat[4,4] * aLambda[3,4]) + (aA_mat[5,4] * aLambda[3,5]) + (aA_mat[6,4] * aLambda[3,6]) + (aA_mat[7,4] * aLambda[3,7]) + (aA_mat[8,4] * aLambda[3,8]));
aLambda[2,5] := (aQ_diag[5] * (aX_pred[2,5] - arX_ref[5])) + ((aA_mat[1,5] * aLambda[3,1]) + (aA_mat[2,5] * aLambda[3,2]) + (aA_mat[3,5] * aLambda[3,3]) + (aA_mat[4,5] * aLambda[3,4]) + (aA_mat[5,5] * aLambda[3,5]) + (aA_mat[6,5] * aLambda[3,6]) + (aA_mat[7,5] * aLambda[3,7]) + (aA_mat[8,5] * aLambda[3,8]));
aLambda[2,6] := (aQ_diag[6] * (aX_pred[2,6] - arX_ref[6])) + ((aA_mat[1,6] * aLambda[3,1]) + (aA_mat[2,6] * aLambda[3,2]) + (aA_mat[3,6] * aLambda[3,3]) + (aA_mat[4,6] * aLambda[3,4]) + (aA_mat[5,6] * aLambda[3,5]) + (aA_mat[6,6] * aLambda[3,6]) + (aA_mat[7,6] * aLambda[3,7]) + (aA_mat[8,6] * aLambda[3,8]));
aLambda[2,7] := (aQ_diag[7] * (aX_pred[2,7] - arX_ref[7])) + ((aA_mat[1,7] * aLambda[3,1]) + (aA_mat[2,7] * aLambda[3,2]) + (aA_mat[3,7] * aLambda[3,3]) + (aA_mat[4,7] * aLambda[3,4]) + (aA_mat[5,7] * aLambda[3,5]) + (aA_mat[6,7] * aLambda[3,6]) + (aA_mat[7,7] * aLambda[3,7]) + (aA_mat[8,7] * aLambda[3,8]));
aLambda[2,8] := (aQ_diag[8] * (aX_pred[2,8] - arX_ref[8])) + ((aA_mat[1,8] * aLambda[3,1]) + (aA_mat[2,8] * aLambda[3,2]) + (aA_mat[3,8] * aLambda[3,3]) + (aA_mat[4,8] * aLambda[3,4]) + (aA_mat[5,8] * aLambda[3,5]) + (aA_mat[6,8] * aLambda[3,6]) + (aA_mat[7,8] * aLambda[3,7]) + (aA_mat[8,8] * aLambda[3,8]));
(* Horizon Step k = 1 *)
aLambda[1,1] := (aQ_diag[1] * (aX_pred[1,1] - arX_ref[1])) + ((aA_mat[1,1] * aLambda[2,1]) + (aA_mat[2,1] * aLambda[2,2]) + (aA_mat[3,1] * aLambda[2,3]) + (aA_mat[4,1] * aLambda[2,4]) + (aA_mat[5,1] * aLambda[2,5]) + (aA_mat[6,1] * aLambda[2,6]) + (aA_mat[7,1] * aLambda[2,7]) + (aA_mat[8,1] * aLambda[2,8]));
aLambda[1,2] := (aQ_diag[2] * (aX_pred[1,2] - arX_ref[2])) + ((aA_mat[1,2] * aLambda[2,1]) + (aA_mat[2,2] * aLambda[2,2]) + (aA_mat[3,2] * aLambda[2,3]) + (aA_mat[4,2] * aLambda[2,4]) + (aA_mat[5,2] * aLambda[2,5]) + (aA_mat[6,2] * aLambda[2,6]) + (aA_mat[7,2] * aLambda[2,7]) + (aA_mat[8,2] * aLambda[2,8]));
aLambda[1,3] := (aQ_diag[3] * (aX_pred[1,3] - arX_ref[3])) + ((aA_mat[1,3] * aLambda[2,1]) + (aA_mat[2,3] * aLambda[2,2]) + (aA_mat[3,3] * aLambda[2,3]) + (aA_mat[4,3] * aLambda[2,4]) + (aA_mat[5,3] * aLambda[2,5]) + (aA_mat[6,3] * aLambda[2,6]) + (aA_mat[7,3] * aLambda[2,7]) + (aA_mat[8,3] * aLambda[2,8]));
aLambda[1,4] := (aQ_diag[4] * (aX_pred[1,4] - arX_ref[4])) + ((aA_mat[1,4] * aLambda[2,1]) + (aA_mat[2,4] * aLambda[2,2]) + (aA_mat[3,4] * aLambda[2,3]) + (aA_mat[4,4] * aLambda[2,4]) + (aA_mat[5,4] * aLambda[2,5]) + (aA_mat[6,4] * aLambda[2,6]) + (aA_mat[7,4] * aLambda[2,7]) + (aA_mat[8,4] * aLambda[2,8]));
aLambda[1,5] := (aQ_diag[5] * (aX_pred[1,5] - arX_ref[5])) + ((aA_mat[1,5] * aLambda[2,1]) + (aA_mat[2,5] * aLambda[2,2]) + (aA_mat[3,5] * aLambda[2,3]) + (aA_mat[4,5] * aLambda[2,4]) + (aA_mat[5,5] * aLambda[2,5]) + (aA_mat[6,5] * aLambda[2,6]) + (aA_mat[7,5] * aLambda[2,7]) + (aA_mat[8,5] * aLambda[2,8]));
aLambda[1,6] := (aQ_diag[6] * (aX_pred[1,6] - arX_ref[6])) + ((aA_mat[1,6] * aLambda[2,1]) + (aA_mat[2,6] * aLambda[2,2]) + (aA_mat[3,6] * aLambda[2,3]) + (aA_mat[4,6] * aLambda[2,4]) + (aA_mat[5,6] * aLambda[2,5]) + (aA_mat[6,6] * aLambda[2,6]) + (aA_mat[7,6] * aLambda[2,7]) + (aA_mat[8,6] * aLambda[2,8]));
aLambda[1,7] := (aQ_diag[7] * (aX_pred[1,7] - arX_ref[7])) + ((aA_mat[1,7] * aLambda[2,1]) + (aA_mat[2,7] * aLambda[2,2]) + (aA_mat[3,7] * aLambda[2,3]) + (aA_mat[4,7] * aLambda[2,4]) + (aA_mat[5,7] * aLambda[2,5]) + (aA_mat[6,7] * aLambda[2,6]) + (aA_mat[7,7] * aLambda[2,7]) + (aA_mat[8,7] * aLambda[2,8]));
aLambda[1,8] := (aQ_diag[8] * (aX_pred[1,8] - arX_ref[8])) + ((aA_mat[1,8] * aLambda[2,1]) + (aA_mat[2,8] * aLambda[2,2]) + (aA_mat[3,8] * aLambda[2,3]) + (aA_mat[4,8] * aLambda[2,4]) + (aA_mat[5,8] * aLambda[2,5]) + (aA_mat[6,8] * aLambda[2,6]) + (aA_mat[7,8] * aLambda[2,7]) + (aA_mat[8,8] * aLambda[2,8]));

(* --- Pass 2.C: Gradient Evaluation, Box Projection & Slew Rate Limits --- *)
(* Control Horizon Step k = 1 *)
rTmp_Grad := (aR_diag[1] * (aU_seq[1,1] - arU_ref[1])) + (aR_delta_diag[1] * (aU_seq[1,1] - arU_prev[1])) + ((aB_mat[1,1] * aLambda[1,1]) + (aB_mat[2,1] * aLambda[1,2]) + (aB_mat[3,1] * aLambda[1,3]) + (aB_mat[4,1] * aLambda[1,4]) + (aB_mat[5,1] * aLambda[1,5]) + (aB_mat[6,1] * aLambda[1,6]) + (aB_mat[7,1] * aLambda[1,7]) + (aB_mat[8,1] * aLambda[1,8]));
rTmp_Term := aU_seq[1,1] - (rMPC_StepSize_alpha * rTmp_Grad);
(* Apply Box Saturation Limits *)
rTmp_Term := MAX(arU_BoxMin[1], MIN(arU_BoxMax[1], rTmp_Term));
(* Apply Actuator Slew Rate Limiter *)
rTmp_DeltaU := rTmp_Term - arU_prev[1];
IF rTmp_DeltaU > arU_SlewMax[1] THEN
    aU_seq[1,1] := arU_prev[1] + arU_SlewMax[1];
ELSIF rTmp_DeltaU < (-arU_SlewMax[1]) THEN
    aU_seq[1,1] := arU_prev[1] - arU_SlewMax[1];
ELSE
    aU_seq[1,1] := rTmp_Term;
END_IF;
rTmp_Grad := (aR_diag[2] * (aU_seq[1,2] - arU_ref[2])) + (aR_delta_diag[2] * (aU_seq[1,2] - arU_prev[2])) + ((aB_mat[1,2] * aLambda[1,1]) + (aB_mat[2,2] * aLambda[1,2]) + (aB_mat[3,2] * aLambda[1,3]) + (aB_mat[4,2] * aLambda[1,4]) + (aB_mat[5,2] * aLambda[1,5]) + (aB_mat[6,2] * aLambda[1,6]) + (aB_mat[7,2] * aLambda[1,7]) + (aB_mat[8,2] * aLambda[1,8]));
rTmp_Term := aU_seq[1,2] - (rMPC_StepSize_alpha * rTmp_Grad);
(* Apply Box Saturation Limits *)
rTmp_Term := MAX(arU_BoxMin[2], MIN(arU_BoxMax[2], rTmp_Term));
(* Apply Actuator Slew Rate Limiter *)
rTmp_DeltaU := rTmp_Term - arU_prev[2];
IF rTmp_DeltaU > arU_SlewMax[2] THEN
    aU_seq[1,2] := arU_prev[2] + arU_SlewMax[2];
ELSIF rTmp_DeltaU < (-arU_SlewMax[2]) THEN
    aU_seq[1,2] := arU_prev[2] - arU_SlewMax[2];
ELSE
    aU_seq[1,2] := rTmp_Term;
END_IF;
rTmp_Grad := (aR_diag[3] * (aU_seq[1,3] - arU_ref[3])) + (aR_delta_diag[3] * (aU_seq[1,3] - arU_prev[3])) + ((aB_mat[1,3] * aLambda[1,1]) + (aB_mat[2,3] * aLambda[1,2]) + (aB_mat[3,3] * aLambda[1,3]) + (aB_mat[4,3] * aLambda[1,4]) + (aB_mat[5,3] * aLambda[1,5]) + (aB_mat[6,3] * aLambda[1,6]) + (aB_mat[7,3] * aLambda[1,7]) + (aB_mat[8,3] * aLambda[1,8]));
rTmp_Term := aU_seq[1,3] - (rMPC_StepSize_alpha * rTmp_Grad);
(* Apply Box Saturation Limits *)
rTmp_Term := MAX(arU_BoxMin[3], MIN(arU_BoxMax[3], rTmp_Term));
(* Apply Actuator Slew Rate Limiter *)
rTmp_DeltaU := rTmp_Term - arU_prev[3];
IF rTmp_DeltaU > arU_SlewMax[3] THEN
    aU_seq[1,3] := arU_prev[3] + arU_SlewMax[3];
ELSIF rTmp_DeltaU < (-arU_SlewMax[3]) THEN
    aU_seq[1,3] := arU_prev[3] - arU_SlewMax[3];
ELSE
    aU_seq[1,3] := rTmp_Term;
END_IF;
rTmp_Grad := (aR_diag[4] * (aU_seq[1,4] - arU_ref[4])) + (aR_delta_diag[4] * (aU_seq[1,4] - arU_prev[4])) + ((aB_mat[1,4] * aLambda[1,1]) + (aB_mat[2,4] * aLambda[1,2]) + (aB_mat[3,4] * aLambda[1,3]) + (aB_mat[4,4] * aLambda[1,4]) + (aB_mat[5,4] * aLambda[1,5]) + (aB_mat[6,4] * aLambda[1,6]) + (aB_mat[7,4] * aLambda[1,7]) + (aB_mat[8,4] * aLambda[1,8]));
rTmp_Term := aU_seq[1,4] - (rMPC_StepSize_alpha * rTmp_Grad);
(* Apply Box Saturation Limits *)
rTmp_Term := MAX(arU_BoxMin[4], MIN(arU_BoxMax[4], rTmp_Term));
(* Apply Actuator Slew Rate Limiter *)
rTmp_DeltaU := rTmp_Term - arU_prev[4];
IF rTmp_DeltaU > arU_SlewMax[4] THEN
    aU_seq[1,4] := arU_prev[4] + arU_SlewMax[4];
ELSIF rTmp_DeltaU < (-arU_SlewMax[4]) THEN
    aU_seq[1,4] := arU_prev[4] - arU_SlewMax[4];
ELSE
    aU_seq[1,4] := rTmp_Term;
END_IF;
rTmp_Grad := (aR_diag[5] * (aU_seq[1,5] - arU_ref[5])) + (aR_delta_diag[5] * (aU_seq[1,5] - arU_prev[5])) + ((aB_mat[1,5] * aLambda[1,1]) + (aB_mat[2,5] * aLambda[1,2]) + (aB_mat[3,5] * aLambda[1,3]) + (aB_mat[4,5] * aLambda[1,4]) + (aB_mat[5,5] * aLambda[1,5]) + (aB_mat[6,5] * aLambda[1,6]) + (aB_mat[7,5] * aLambda[1,7]) + (aB_mat[8,5] * aLambda[1,8]));
rTmp_Term := aU_seq[1,5] - (rMPC_StepSize_alpha * rTmp_Grad);
(* Apply Box Saturation Limits *)
rTmp_Term := MAX(arU_BoxMin[5], MIN(arU_BoxMax[5], rTmp_Term));
(* Apply Actuator Slew Rate Limiter *)
rTmp_DeltaU := rTmp_Term - arU_prev[5];
IF rTmp_DeltaU > arU_SlewMax[5] THEN
    aU_seq[1,5] := arU_prev[5] + arU_SlewMax[5];
ELSIF rTmp_DeltaU < (-arU_SlewMax[5]) THEN
    aU_seq[1,5] := arU_prev[5] - arU_SlewMax[5];
ELSE
    aU_seq[1,5] := rTmp_Term;
END_IF;
rTmp_Grad := (aR_diag[6] * (aU_seq[1,6] - arU_ref[6])) + (aR_delta_diag[6] * (aU_seq[1,6] - arU_prev[6])) + ((aB_mat[1,6] * aLambda[1,1]) + (aB_mat[2,6] * aLambda[1,2]) + (aB_mat[3,6] * aLambda[1,3]) + (aB_mat[4,6] * aLambda[1,4]) + (aB_mat[5,6] * aLambda[1,5]) + (aB_mat[6,6] * aLambda[1,6]) + (aB_mat[7,6] * aLambda[1,7]) + (aB_mat[8,6] * aLambda[1,8]));
rTmp_Term := aU_seq[1,6] - (rMPC_StepSize_alpha * rTmp_Grad);
(* Apply Box Saturation Limits *)
rTmp_Term := MAX(arU_BoxMin[6], MIN(arU_BoxMax[6], rTmp_Term));
(* Apply Actuator Slew Rate Limiter *)
rTmp_DeltaU := rTmp_Term - arU_prev[6];
IF rTmp_DeltaU > arU_SlewMax[6] THEN
    aU_seq[1,6] := arU_prev[6] + arU_SlewMax[6];
ELSIF rTmp_DeltaU < (-arU_SlewMax[6]) THEN
    aU_seq[1,6] := arU_prev[6] - arU_SlewMax[6];
ELSE
    aU_seq[1,6] := rTmp_Term;
END_IF;

(* Control Horizon Step k = 2 *)
rTmp_Grad := (aR_diag[1] * (aU_seq[2,1] - arU_ref[1])) + (aR_delta_diag[1] * (aU_seq[2,1] - aU_seq[1,1])) + ((aB_mat[1,1] * aLambda[2,1]) + (aB_mat[2,1] * aLambda[2,2]) + (aB_mat[3,1] * aLambda[2,3]) + (aB_mat[4,1] * aLambda[2,4]) + (aB_mat[5,1] * aLambda[2,5]) + (aB_mat[6,1] * aLambda[2,6]) + (aB_mat[7,1] * aLambda[2,7]) + (aB_mat[8,1] * aLambda[2,8]));
rTmp_Term := aU_seq[2,1] - (rMPC_StepSize_alpha * rTmp_Grad);
(* Apply Box Saturation Limits *)
rTmp_Term := MAX(arU_BoxMin[1], MIN(arU_BoxMax[1], rTmp_Term));
(* Apply Actuator Slew Rate Limiter *)
rTmp_DeltaU := rTmp_Term - aU_seq[1,1];
IF rTmp_DeltaU > arU_SlewMax[1] THEN
    aU_seq[2,1] := aU_seq[1,1] + arU_SlewMax[1];
ELSIF rTmp_DeltaU < (-arU_SlewMax[1]) THEN
    aU_seq[2,1] := aU_seq[1,1] - arU_SlewMax[1];
ELSE
    aU_seq[2,1] := rTmp_Term;
END_IF;
rTmp_Grad := (aR_diag[2] * (aU_seq[2,2] - arU_ref[2])) + (aR_delta_diag[2] * (aU_seq[2,2] - aU_seq[1,2])) + ((aB_mat[1,2] * aLambda[2,1]) + (aB_mat[2,2] * aLambda[2,2]) + (aB_mat[3,2] * aLambda[2,3]) + (aB_mat[4,2] * aLambda[2,4]) + (aB_mat[5,2] * aLambda[2,5]) + (aB_mat[6,2] * aLambda[2,6]) + (aB_mat[7,2] * aLambda[2,7]) + (aB_mat[8,2] * aLambda[2,8]));
rTmp_Term := aU_seq[2,2] - (rMPC_StepSize_alpha * rTmp_Grad);
(* Apply Box Saturation Limits *)
rTmp_Term := MAX(arU_BoxMin[2], MIN(arU_BoxMax[2], rTmp_Term));
(* Apply Actuator Slew Rate Limiter *)
rTmp_DeltaU := rTmp_Term - aU_seq[1,2];
IF rTmp_DeltaU > arU_SlewMax[2] THEN
    aU_seq[2,2] := aU_seq[1,2] + arU_SlewMax[2];
ELSIF rTmp_DeltaU < (-arU_SlewMax[2]) THEN
    aU_seq[2,2] := aU_seq[1,2] - arU_SlewMax[2];
ELSE
    aU_seq[2,2] := rTmp_Term;
END_IF;
rTmp_Grad := (aR_diag[3] * (aU_seq[2,3] - arU_ref[3])) + (aR_delta_diag[3] * (aU_seq[2,3] - aU_seq[1,3])) + ((aB_mat[1,3] * aLambda[2,1]) + (aB_mat[2,3] * aLambda[2,2]) + (aB_mat[3,3] * aLambda[2,3]) + (aB_mat[4,3] * aLambda[2,4]) + (aB_mat[5,3] * aLambda[2,5]) + (aB_mat[6,3] * aLambda[2,6]) + (aB_mat[7,3] * aLambda[2,7]) + (aB_mat[8,3] * aLambda[2,8]));
rTmp_Term := aU_seq[2,3] - (rMPC_StepSize_alpha * rTmp_Grad);
(* Apply Box Saturation Limits *)
rTmp_Term := MAX(arU_BoxMin[3], MIN(arU_BoxMax[3], rTmp_Term));
(* Apply Actuator Slew Rate Limiter *)
rTmp_DeltaU := rTmp_Term - aU_seq[1,3];
IF rTmp_DeltaU > arU_SlewMax[3] THEN
    aU_seq[2,3] := aU_seq[1,3] + arU_SlewMax[3];
ELSIF rTmp_DeltaU < (-arU_SlewMax[3]) THEN
    aU_seq[2,3] := aU_seq[1,3] - arU_SlewMax[3];
ELSE
    aU_seq[2,3] := rTmp_Term;
END_IF;
rTmp_Grad := (aR_diag[4] * (aU_seq[2,4] - arU_ref[4])) + (aR_delta_diag[4] * (aU_seq[2,4] - aU_seq[1,4])) + ((aB_mat[1,4] * aLambda[2,1]) + (aB_mat[2,4] * aLambda[2,2]) + (aB_mat[3,4] * aLambda[2,3]) + (aB_mat[4,4] * aLambda[2,4]) + (aB_mat[5,4] * aLambda[2,5]) + (aB_mat[6,4] * aLambda[2,6]) + (aB_mat[7,4] * aLambda[2,7]) + (aB_mat[8,4] * aLambda[2,8]));
rTmp_Term := aU_seq[2,4] - (rMPC_StepSize_alpha * rTmp_Grad);
(* Apply Box Saturation Limits *)
rTmp_Term := MAX(arU_BoxMin[4], MIN(arU_BoxMax[4], rTmp_Term));
(* Apply Actuator Slew Rate Limiter *)
rTmp_DeltaU := rTmp_Term - aU_seq[1,4];
IF rTmp_DeltaU > arU_SlewMax[4] THEN
    aU_seq[2,4] := aU_seq[1,4] + arU_SlewMax[4];
ELSIF rTmp_DeltaU < (-arU_SlewMax[4]) THEN
    aU_seq[2,4] := aU_seq[1,4] - arU_SlewMax[4];
ELSE
    aU_seq[2,4] := rTmp_Term;
END_IF;
rTmp_Grad := (aR_diag[5] * (aU_seq[2,5] - arU_ref[5])) + (aR_delta_diag[5] * (aU_seq[2,5] - aU_seq[1,5])) + ((aB_mat[1,5] * aLambda[2,1]) + (aB_mat[2,5] * aLambda[2,2]) + (aB_mat[3,5] * aLambda[2,3]) + (aB_mat[4,5] * aLambda[2,4]) + (aB_mat[5,5] * aLambda[2,5]) + (aB_mat[6,5] * aLambda[2,6]) + (aB_mat[7,5] * aLambda[2,7]) + (aB_mat[8,5] * aLambda[2,8]));
rTmp_Term := aU_seq[2,5] - (rMPC_StepSize_alpha * rTmp_Grad);
(* Apply Box Saturation Limits *)
rTmp_Term := MAX(arU_BoxMin[5], MIN(arU_BoxMax[5], rTmp_Term));
(* Apply Actuator Slew Rate Limiter *)
rTmp_DeltaU := rTmp_Term - aU_seq[1,5];
IF rTmp_DeltaU > arU_SlewMax[5] THEN
    aU_seq[2,5] := aU_seq[1,5] + arU_SlewMax[5];
ELSIF rTmp_DeltaU < (-arU_SlewMax[5]) THEN
    aU_seq[2,5] := aU_seq[1,5] - arU_SlewMax[5];
ELSE
    aU_seq[2,5] := rTmp_Term;
END_IF;
rTmp_Grad := (aR_diag[6] * (aU_seq[2,6] - arU_ref[6])) + (aR_delta_diag[6] * (aU_seq[2,6] - aU_seq[1,6])) + ((aB_mat[1,6] * aLambda[2,1]) + (aB_mat[2,6] * aLambda[2,2]) + (aB_mat[3,6] * aLambda[2,3]) + (aB_mat[4,6] * aLambda[2,4]) + (aB_mat[5,6] * aLambda[2,5]) + (aB_mat[6,6] * aLambda[2,6]) + (aB_mat[7,6] * aLambda[2,7]) + (aB_mat[8,6] * aLambda[2,8]));
rTmp_Term := aU_seq[2,6] - (rMPC_StepSize_alpha * rTmp_Grad);
(* Apply Box Saturation Limits *)
rTmp_Term := MAX(arU_BoxMin[6], MIN(arU_BoxMax[6], rTmp_Term));
(* Apply Actuator Slew Rate Limiter *)
rTmp_DeltaU := rTmp_Term - aU_seq[1,6];
IF rTmp_DeltaU > arU_SlewMax[6] THEN
    aU_seq[2,6] := aU_seq[1,6] + arU_SlewMax[6];
ELSIF rTmp_DeltaU < (-arU_SlewMax[6]) THEN
    aU_seq[2,6] := aU_seq[1,6] - arU_SlewMax[6];
ELSE
    aU_seq[2,6] := rTmp_Term;
END_IF;

(* Control Horizon Step k = 3 *)
rTmp_Grad := (aR_diag[1] * (aU_seq[3,1] - arU_ref[1])) + (aR_delta_diag[1] * (aU_seq[3,1] - aU_seq[2,1])) + ((aB_mat[1,1] * aLambda[3,1]) + (aB_mat[2,1] * aLambda[3,2]) + (aB_mat[3,1] * aLambda[3,3]) + (aB_mat[4,1] * aLambda[3,4]) + (aB_mat[5,1] * aLambda[3,5]) + (aB_mat[6,1] * aLambda[3,6]) + (aB_mat[7,1] * aLambda[3,7]) + (aB_mat[8,1] * aLambda[3,8]));
rTmp_Term := aU_seq[3,1] - (rMPC_StepSize_alpha * rTmp_Grad);
(* Apply Box Saturation Limits *)
rTmp_Term := MAX(arU_BoxMin[1], MIN(arU_BoxMax[1], rTmp_Term));
(* Apply Actuator Slew Rate Limiter *)
rTmp_DeltaU := rTmp_Term - aU_seq[2,1];
IF rTmp_DeltaU > arU_SlewMax[1] THEN
    aU_seq[3,1] := aU_seq[2,1] + arU_SlewMax[1];
ELSIF rTmp_DeltaU < (-arU_SlewMax[1]) THEN
    aU_seq[3,1] := aU_seq[2,1] - arU_SlewMax[1];
ELSE
    aU_seq[3,1] := rTmp_Term;
END_IF;
rTmp_Grad := (aR_diag[2] * (aU_seq[3,2] - arU_ref[2])) + (aR_delta_diag[2] * (aU_seq[3,2] - aU_seq[2,2])) + ((aB_mat[1,2] * aLambda[3,1]) + (aB_mat[2,2] * aLambda[3,2]) + (aB_mat[3,2] * aLambda[3,3]) + (aB_mat[4,2] * aLambda[3,4]) + (aB_mat[5,2] * aLambda[3,5]) + (aB_mat[6,2] * aLambda[3,6]) + (aB_mat[7,2] * aLambda[3,7]) + (aB_mat[8,2] * aLambda[3,8]));
rTmp_Term := aU_seq[3,2] - (rMPC_StepSize_alpha * rTmp_Grad);
(* Apply Box Saturation Limits *)
rTmp_Term := MAX(arU_BoxMin[2], MIN(arU_BoxMax[2], rTmp_Term));
(* Apply Actuator Slew Rate Limiter *)
rTmp_DeltaU := rTmp_Term - aU_seq[2,2];
IF rTmp_DeltaU > arU_SlewMax[2] THEN
    aU_seq[3,2] := aU_seq[2,2] + arU_SlewMax[2];
ELSIF rTmp_DeltaU < (-arU_SlewMax[2]) THEN
    aU_seq[3,2] := aU_seq[2,2] - arU_SlewMax[2];
ELSE
    aU_seq[3,2] := rTmp_Term;
END_IF;
rTmp_Grad := (aR_diag[3] * (aU_seq[3,3] - arU_ref[3])) + (aR_delta_diag[3] * (aU_seq[3,3] - aU_seq[2,3])) + ((aB_mat[1,3] * aLambda[3,1]) + (aB_mat[2,3] * aLambda[3,2]) + (aB_mat[3,3] * aLambda[3,3]) + (aB_mat[4,3] * aLambda[3,4]) + (aB_mat[5,3] * aLambda[3,5]) + (aB_mat[6,3] * aLambda[3,6]) + (aB_mat[7,3] * aLambda[3,7]) + (aB_mat[8,3] * aLambda[3,8]));
rTmp_Term := aU_seq[3,3] - (rMPC_StepSize_alpha * rTmp_Grad);
(* Apply Box Saturation Limits *)
rTmp_Term := MAX(arU_BoxMin[3], MIN(arU_BoxMax[3], rTmp_Term));
(* Apply Actuator Slew Rate Limiter *)
rTmp_DeltaU := rTmp_Term - aU_seq[2,3];
IF rTmp_DeltaU > arU_SlewMax[3] THEN
    aU_seq[3,3] := aU_seq[2,3] + arU_SlewMax[3];
ELSIF rTmp_DeltaU < (-arU_SlewMax[3]) THEN
    aU_seq[3,3] := aU_seq[2,3] - arU_SlewMax[3];
ELSE
    aU_seq[3,3] := rTmp_Term;
END_IF;
rTmp_Grad := (aR_diag[4] * (aU_seq[3,4] - arU_ref[4])) + (aR_delta_diag[4] * (aU_seq[3,4] - aU_seq[2,4])) + ((aB_mat[1,4] * aLambda[3,1]) + (aB_mat[2,4] * aLambda[3,2]) + (aB_mat[3,4] * aLambda[3,3]) + (aB_mat[4,4] * aLambda[3,4]) + (aB_mat[5,4] * aLambda[3,5]) + (aB_mat[6,4] * aLambda[3,6]) + (aB_mat[7,4] * aLambda[3,7]) + (aB_mat[8,4] * aLambda[3,8]));
rTmp_Term := aU_seq[3,4] - (rMPC_StepSize_alpha * rTmp_Grad);
(* Apply Box Saturation Limits *)
rTmp_Term := MAX(arU_BoxMin[4], MIN(arU_BoxMax[4], rTmp_Term));
(* Apply Actuator Slew Rate Limiter *)
rTmp_DeltaU := rTmp_Term - aU_seq[2,4];
IF rTmp_DeltaU > arU_SlewMax[4] THEN
    aU_seq[3,4] := aU_seq[2,4] + arU_SlewMax[4];
ELSIF rTmp_DeltaU < (-arU_SlewMax[4]) THEN
    aU_seq[3,4] := aU_seq[2,4] - arU_SlewMax[4];
ELSE
    aU_seq[3,4] := rTmp_Term;
END_IF;
rTmp_Grad := (aR_diag[5] * (aU_seq[3,5] - arU_ref[5])) + (aR_delta_diag[5] * (aU_seq[3,5] - aU_seq[2,5])) + ((aB_mat[1,5] * aLambda[3,1]) + (aB_mat[2,5] * aLambda[3,2]) + (aB_mat[3,5] * aLambda[3,3]) + (aB_mat[4,5] * aLambda[3,4]) + (aB_mat[5,5] * aLambda[3,5]) + (aB_mat[6,5] * aLambda[3,6]) + (aB_mat[7,5] * aLambda[3,7]) + (aB_mat[8,5] * aLambda[3,8]));
rTmp_Term := aU_seq[3,5] - (rMPC_StepSize_alpha * rTmp_Grad);
(* Apply Box Saturation Limits *)
rTmp_Term := MAX(arU_BoxMin[5], MIN(arU_BoxMax[5], rTmp_Term));
(* Apply Actuator Slew Rate Limiter *)
rTmp_DeltaU := rTmp_Term - aU_seq[2,5];
IF rTmp_DeltaU > arU_SlewMax[5] THEN
    aU_seq[3,5] := aU_seq[2,5] + arU_SlewMax[5];
ELSIF rTmp_DeltaU < (-arU_SlewMax[5]) THEN
    aU_seq[3,5] := aU_seq[2,5] - arU_SlewMax[5];
ELSE
    aU_seq[3,5] := rTmp_Term;
END_IF;
rTmp_Grad := (aR_diag[6] * (aU_seq[3,6] - arU_ref[6])) + (aR_delta_diag[6] * (aU_seq[3,6] - aU_seq[2,6])) + ((aB_mat[1,6] * aLambda[3,1]) + (aB_mat[2,6] * aLambda[3,2]) + (aB_mat[3,6] * aLambda[3,3]) + (aB_mat[4,6] * aLambda[3,4]) + (aB_mat[5,6] * aLambda[3,5]) + (aB_mat[6,6] * aLambda[3,6]) + (aB_mat[7,6] * aLambda[3,7]) + (aB_mat[8,6] * aLambda[3,8]));
rTmp_Term := aU_seq[3,6] - (rMPC_StepSize_alpha * rTmp_Grad);
(* Apply Box Saturation Limits *)
rTmp_Term := MAX(arU_BoxMin[6], MIN(arU_BoxMax[6], rTmp_Term));
(* Apply Actuator Slew Rate Limiter *)
rTmp_DeltaU := rTmp_Term - aU_seq[2,6];
IF rTmp_DeltaU > arU_SlewMax[6] THEN
    aU_seq[3,6] := aU_seq[2,6] + arU_SlewMax[6];
ELSIF rTmp_DeltaU < (-arU_SlewMax[6]) THEN
    aU_seq[3,6] := aU_seq[2,6] - arU_SlewMax[6];
ELSE
    aU_seq[3,6] := rTmp_Term;
END_IF;

(* Control Horizon Step k = 4 *)
rTmp_Grad := (aR_diag[1] * (aU_seq[4,1] - arU_ref[1])) + (aR_delta_diag[1] * (aU_seq[4,1] - aU_seq[3,1])) + ((aB_mat[1,1] * aLambda[4,1]) + (aB_mat[2,1] * aLambda[4,2]) + (aB_mat[3,1] * aLambda[4,3]) + (aB_mat[4,1] * aLambda[4,4]) + (aB_mat[5,1] * aLambda[4,5]) + (aB_mat[6,1] * aLambda[4,6]) + (aB_mat[7,1] * aLambda[4,7]) + (aB_mat[8,1] * aLambda[4,8]));
rTmp_Term := aU_seq[4,1] - (rMPC_StepSize_alpha * rTmp_Grad);
(* Apply Box Saturation Limits *)
rTmp_Term := MAX(arU_BoxMin[1], MIN(arU_BoxMax[1], rTmp_Term));
(* Apply Actuator Slew Rate Limiter *)
rTmp_DeltaU := rTmp_Term - aU_seq[3,1];
IF rTmp_DeltaU > arU_SlewMax[1] THEN
    aU_seq[4,1] := aU_seq[3,1] + arU_SlewMax[1];
ELSIF rTmp_DeltaU < (-arU_SlewMax[1]) THEN
    aU_seq[4,1] := aU_seq[3,1] - arU_SlewMax[1];
ELSE
    aU_seq[4,1] := rTmp_Term;
END_IF;
rTmp_Grad := (aR_diag[2] * (aU_seq[4,2] - arU_ref[2])) + (aR_delta_diag[2] * (aU_seq[4,2] - aU_seq[3,2])) + ((aB_mat[1,2] * aLambda[4,1]) + (aB_mat[2,2] * aLambda[4,2]) + (aB_mat[3,2] * aLambda[4,3]) + (aB_mat[4,2] * aLambda[4,4]) + (aB_mat[5,2] * aLambda[4,5]) + (aB_mat[6,2] * aLambda[4,6]) + (aB_mat[7,2] * aLambda[4,7]) + (aB_mat[8,2] * aLambda[4,8]));
rTmp_Term := aU_seq[4,2] - (rMPC_StepSize_alpha * rTmp_Grad);
(* Apply Box Saturation Limits *)
rTmp_Term := MAX(arU_BoxMin[2], MIN(arU_BoxMax[2], rTmp_Term));
(* Apply Actuator Slew Rate Limiter *)
rTmp_DeltaU := rTmp_Term - aU_seq[3,2];
IF rTmp_DeltaU > arU_SlewMax[2] THEN
    aU_seq[4,2] := aU_seq[3,2] + arU_SlewMax[2];
ELSIF rTmp_DeltaU < (-arU_SlewMax[2]) THEN
    aU_seq[4,2] := aU_seq[3,2] - arU_SlewMax[2];
ELSE
    aU_seq[4,2] := rTmp_Term;
END_IF;
rTmp_Grad := (aR_diag[3] * (aU_seq[4,3] - arU_ref[3])) + (aR_delta_diag[3] * (aU_seq[4,3] - aU_seq[3,3])) + ((aB_mat[1,3] * aLambda[4,1]) + (aB_mat[2,3] * aLambda[4,2]) + (aB_mat[3,3] * aLambda[4,3]) + (aB_mat[4,3] * aLambda[4,4]) + (aB_mat[5,3] * aLambda[4,5]) + (aB_mat[6,3] * aLambda[4,6]) + (aB_mat[7,3] * aLambda[4,7]) + (aB_mat[8,3] * aLambda[4,8]));
rTmp_Term := aU_seq[4,3] - (rMPC_StepSize_alpha * rTmp_Grad);
(* Apply Box Saturation Limits *)
rTmp_Term := MAX(arU_BoxMin[3], MIN(arU_BoxMax[3], rTmp_Term));
(* Apply Actuator Slew Rate Limiter *)
rTmp_DeltaU := rTmp_Term - aU_seq[3,3];
IF rTmp_DeltaU > arU_SlewMax[3] THEN
    aU_seq[4,3] := aU_seq[3,3] + arU_SlewMax[3];
ELSIF rTmp_DeltaU < (-arU_SlewMax[3]) THEN
    aU_seq[4,3] := aU_seq[3,3] - arU_SlewMax[3];
ELSE
    aU_seq[4,3] := rTmp_Term;
END_IF;
rTmp_Grad := (aR_diag[4] * (aU_seq[4,4] - arU_ref[4])) + (aR_delta_diag[4] * (aU_seq[4,4] - aU_seq[3,4])) + ((aB_mat[1,4] * aLambda[4,1]) + (aB_mat[2,4] * aLambda[4,2]) + (aB_mat[3,4] * aLambda[4,3]) + (aB_mat[4,4] * aLambda[4,4]) + (aB_mat[5,4] * aLambda[4,5]) + (aB_mat[6,4] * aLambda[4,6]) + (aB_mat[7,4] * aLambda[4,7]) + (aB_mat[8,4] * aLambda[4,8]));
rTmp_Term := aU_seq[4,4] - (rMPC_StepSize_alpha * rTmp_Grad);
(* Apply Box Saturation Limits *)
rTmp_Term := MAX(arU_BoxMin[4], MIN(arU_BoxMax[4], rTmp_Term));
(* Apply Actuator Slew Rate Limiter *)
rTmp_DeltaU := rTmp_Term - aU_seq[3,4];
IF rTmp_DeltaU > arU_SlewMax[4] THEN
    aU_seq[4,4] := aU_seq[3,4] + arU_SlewMax[4];
ELSIF rTmp_DeltaU < (-arU_SlewMax[4]) THEN
    aU_seq[4,4] := aU_seq[3,4] - arU_SlewMax[4];
ELSE
    aU_seq[4,4] := rTmp_Term;
END_IF;
rTmp_Grad := (aR_diag[5] * (aU_seq[4,5] - arU_ref[5])) + (aR_delta_diag[5] * (aU_seq[4,5] - aU_seq[3,5])) + ((aB_mat[1,5] * aLambda[4,1]) + (aB_mat[2,5] * aLambda[4,2]) + (aB_mat[3,5] * aLambda[4,3]) + (aB_mat[4,5] * aLambda[4,4]) + (aB_mat[5,5] * aLambda[4,5]) + (aB_mat[6,5] * aLambda[4,6]) + (aB_mat[7,5] * aLambda[4,7]) + (aB_mat[8,5] * aLambda[4,8]));
rTmp_Term := aU_seq[4,5] - (rMPC_StepSize_alpha * rTmp_Grad);
(* Apply Box Saturation Limits *)
rTmp_Term := MAX(arU_BoxMin[5], MIN(arU_BoxMax[5], rTmp_Term));
(* Apply Actuator Slew Rate Limiter *)
rTmp_DeltaU := rTmp_Term - aU_seq[3,5];
IF rTmp_DeltaU > arU_SlewMax[5] THEN
    aU_seq[4,5] := aU_seq[3,5] + arU_SlewMax[5];
ELSIF rTmp_DeltaU < (-arU_SlewMax[5]) THEN
    aU_seq[4,5] := aU_seq[3,5] - arU_SlewMax[5];
ELSE
    aU_seq[4,5] := rTmp_Term;
END_IF;
rTmp_Grad := (aR_diag[6] * (aU_seq[4,6] - arU_ref[6])) + (aR_delta_diag[6] * (aU_seq[4,6] - aU_seq[3,6])) + ((aB_mat[1,6] * aLambda[4,1]) + (aB_mat[2,6] * aLambda[4,2]) + (aB_mat[3,6] * aLambda[4,3]) + (aB_mat[4,6] * aLambda[4,4]) + (aB_mat[5,6] * aLambda[4,5]) + (aB_mat[6,6] * aLambda[4,6]) + (aB_mat[7,6] * aLambda[4,7]) + (aB_mat[8,6] * aLambda[4,8]));
rTmp_Term := aU_seq[4,6] - (rMPC_StepSize_alpha * rTmp_Grad);
(* Apply Box Saturation Limits *)
rTmp_Term := MAX(arU_BoxMin[6], MIN(arU_BoxMax[6], rTmp_Term));
(* Apply Actuator Slew Rate Limiter *)
rTmp_DeltaU := rTmp_Term - aU_seq[3,6];
IF rTmp_DeltaU > arU_SlewMax[6] THEN
    aU_seq[4,6] := aU_seq[3,6] + arU_SlewMax[6];
ELSIF rTmp_DeltaU < (-arU_SlewMax[6]) THEN
    aU_seq[4,6] := aU_seq[3,6] - arU_SlewMax[6];
ELSE
    aU_seq[4,6] := rTmp_Term;
END_IF;

(* Control Horizon Step k = 5 *)
rTmp_Grad := (aR_diag[1] * (aU_seq[5,1] - arU_ref[1])) + (aR_delta_diag[1] * (aU_seq[5,1] - aU_seq[4,1])) + ((aB_mat[1,1] * aLambda[5,1]) + (aB_mat[2,1] * aLambda[5,2]) + (aB_mat[3,1] * aLambda[5,3]) + (aB_mat[4,1] * aLambda[5,4]) + (aB_mat[5,1] * aLambda[5,5]) + (aB_mat[6,1] * aLambda[5,6]) + (aB_mat[7,1] * aLambda[5,7]) + (aB_mat[8,1] * aLambda[5,8]));
rTmp_Term := aU_seq[5,1] - (rMPC_StepSize_alpha * rTmp_Grad);
(* Apply Box Saturation Limits *)
rTmp_Term := MAX(arU_BoxMin[1], MIN(arU_BoxMax[1], rTmp_Term));
(* Apply Actuator Slew Rate Limiter *)
rTmp_DeltaU := rTmp_Term - aU_seq[4,1];
IF rTmp_DeltaU > arU_SlewMax[1] THEN
    aU_seq[5,1] := aU_seq[4,1] + arU_SlewMax[1];
ELSIF rTmp_DeltaU < (-arU_SlewMax[1]) THEN
    aU_seq[5,1] := aU_seq[4,1] - arU_SlewMax[1];
ELSE
    aU_seq[5,1] := rTmp_Term;
END_IF;
rTmp_Grad := (aR_diag[2] * (aU_seq[5,2] - arU_ref[2])) + (aR_delta_diag[2] * (aU_seq[5,2] - aU_seq[4,2])) + ((aB_mat[1,2] * aLambda[5,1]) + (aB_mat[2,2] * aLambda[5,2]) + (aB_mat[3,2] * aLambda[5,3]) + (aB_mat[4,2] * aLambda[5,4]) + (aB_mat[5,2] * aLambda[5,5]) + (aB_mat[6,2] * aLambda[5,6]) + (aB_mat[7,2] * aLambda[5,7]) + (aB_mat[8,2] * aLambda[5,8]));
rTmp_Term := aU_seq[5,2] - (rMPC_StepSize_alpha * rTmp_Grad);
(* Apply Box Saturation Limits *)
rTmp_Term := MAX(arU_BoxMin[2], MIN(arU_BoxMax[2], rTmp_Term));
(* Apply Actuator Slew Rate Limiter *)
rTmp_DeltaU := rTmp_Term - aU_seq[4,2];
IF rTmp_DeltaU > arU_SlewMax[2] THEN
    aU_seq[5,2] := aU_seq[4,2] + arU_SlewMax[2];
ELSIF rTmp_DeltaU < (-arU_SlewMax[2]) THEN
    aU_seq[5,2] := aU_seq[4,2] - arU_SlewMax[2];
ELSE
    aU_seq[5,2] := rTmp_Term;
END_IF;
rTmp_Grad := (aR_diag[3] * (aU_seq[5,3] - arU_ref[3])) + (aR_delta_diag[3] * (aU_seq[5,3] - aU_seq[4,3])) + ((aB_mat[1,3] * aLambda[5,1]) + (aB_mat[2,3] * aLambda[5,2]) + (aB_mat[3,3] * aLambda[5,3]) + (aB_mat[4,3] * aLambda[5,4]) + (aB_mat[5,3] * aLambda[5,5]) + (aB_mat[6,3] * aLambda[5,6]) + (aB_mat[7,3] * aLambda[5,7]) + (aB_mat[8,3] * aLambda[5,8]));
rTmp_Term := aU_seq[5,3] - (rMPC_StepSize_alpha * rTmp_Grad);
(* Apply Box Saturation Limits *)
rTmp_Term := MAX(arU_BoxMin[3], MIN(arU_BoxMax[3], rTmp_Term));
(* Apply Actuator Slew Rate Limiter *)
rTmp_DeltaU := rTmp_Term - aU_seq[4,3];
IF rTmp_DeltaU > arU_SlewMax[3] THEN
    aU_seq[5,3] := aU_seq[4,3] + arU_SlewMax[3];
ELSIF rTmp_DeltaU < (-arU_SlewMax[3]) THEN
    aU_seq[5,3] := aU_seq[4,3] - arU_SlewMax[3];
ELSE
    aU_seq[5,3] := rTmp_Term;
END_IF;
rTmp_Grad := (aR_diag[4] * (aU_seq[5,4] - arU_ref[4])) + (aR_delta_diag[4] * (aU_seq[5,4] - aU_seq[4,4])) + ((aB_mat[1,4] * aLambda[5,1]) + (aB_mat[2,4] * aLambda[5,2]) + (aB_mat[3,4] * aLambda[5,3]) + (aB_mat[4,4] * aLambda[5,4]) + (aB_mat[5,4] * aLambda[5,5]) + (aB_mat[6,4] * aLambda[5,6]) + (aB_mat[7,4] * aLambda[5,7]) + (aB_mat[8,4] * aLambda[5,8]));
rTmp_Term := aU_seq[5,4] - (rMPC_StepSize_alpha * rTmp_Grad);
(* Apply Box Saturation Limits *)
rTmp_Term := MAX(arU_BoxMin[4], MIN(arU_BoxMax[4], rTmp_Term));
(* Apply Actuator Slew Rate Limiter *)
rTmp_DeltaU := rTmp_Term - aU_seq[4,4];
IF rTmp_DeltaU > arU_SlewMax[4] THEN
    aU_seq[5,4] := aU_seq[4,4] + arU_SlewMax[4];
ELSIF rTmp_DeltaU < (-arU_SlewMax[4]) THEN
    aU_seq[5,4] := aU_seq[4,4] - arU_SlewMax[4];
ELSE
    aU_seq[5,4] := rTmp_Term;
END_IF;
rTmp_Grad := (aR_diag[5] * (aU_seq[5,5] - arU_ref[5])) + (aR_delta_diag[5] * (aU_seq[5,5] - aU_seq[4,5])) + ((aB_mat[1,5] * aLambda[5,1]) + (aB_mat[2,5] * aLambda[5,2]) + (aB_mat[3,5] * aLambda[5,3]) + (aB_mat[4,5] * aLambda[5,4]) + (aB_mat[5,5] * aLambda[5,5]) + (aB_mat[6,5] * aLambda[5,6]) + (aB_mat[7,5] * aLambda[5,7]) + (aB_mat[8,5] * aLambda[5,8]));
rTmp_Term := aU_seq[5,5] - (rMPC_StepSize_alpha * rTmp_Grad);
(* Apply Box Saturation Limits *)
rTmp_Term := MAX(arU_BoxMin[5], MIN(arU_BoxMax[5], rTmp_Term));
(* Apply Actuator Slew Rate Limiter *)
rTmp_DeltaU := rTmp_Term - aU_seq[4,5];
IF rTmp_DeltaU > arU_SlewMax[5] THEN
    aU_seq[5,5] := aU_seq[4,5] + arU_SlewMax[5];
ELSIF rTmp_DeltaU < (-arU_SlewMax[5]) THEN
    aU_seq[5,5] := aU_seq[4,5] - arU_SlewMax[5];
ELSE
    aU_seq[5,5] := rTmp_Term;
END_IF;
rTmp_Grad := (aR_diag[6] * (aU_seq[5,6] - arU_ref[6])) + (aR_delta_diag[6] * (aU_seq[5,6] - aU_seq[4,6])) + ((aB_mat[1,6] * aLambda[5,1]) + (aB_mat[2,6] * aLambda[5,2]) + (aB_mat[3,6] * aLambda[5,3]) + (aB_mat[4,6] * aLambda[5,4]) + (aB_mat[5,6] * aLambda[5,5]) + (aB_mat[6,6] * aLambda[5,6]) + (aB_mat[7,6] * aLambda[5,7]) + (aB_mat[8,6] * aLambda[5,8]));
rTmp_Term := aU_seq[5,6] - (rMPC_StepSize_alpha * rTmp_Grad);
(* Apply Box Saturation Limits *)
rTmp_Term := MAX(arU_BoxMin[6], MIN(arU_BoxMax[6], rTmp_Term));
(* Apply Actuator Slew Rate Limiter *)
rTmp_DeltaU := rTmp_Term - aU_seq[4,6];
IF rTmp_DeltaU > arU_SlewMax[6] THEN
    aU_seq[5,6] := aU_seq[4,6] + arU_SlewMax[6];
ELSIF rTmp_DeltaU < (-arU_SlewMax[6]) THEN
    aU_seq[5,6] := aU_seq[4,6] - arU_SlewMax[6];
ELSE
    aU_seq[5,6] := rTmp_Term;
END_IF;

(* Control Horizon Step k = 6 *)
rTmp_Grad := (aR_diag[1] * (aU_seq[6,1] - arU_ref[1])) + (aR_delta_diag[1] * (aU_seq[6,1] - aU_seq[5,1])) + ((aB_mat[1,1] * aLambda[6,1]) + (aB_mat[2,1] * aLambda[6,2]) + (aB_mat[3,1] * aLambda[6,3]) + (aB_mat[4,1] * aLambda[6,4]) + (aB_mat[5,1] * aLambda[6,5]) + (aB_mat[6,1] * aLambda[6,6]) + (aB_mat[7,1] * aLambda[6,7]) + (aB_mat[8,1] * aLambda[6,8]));
rTmp_Term := aU_seq[6,1] - (rMPC_StepSize_alpha * rTmp_Grad);
(* Apply Box Saturation Limits *)
rTmp_Term := MAX(arU_BoxMin[1], MIN(arU_BoxMax[1], rTmp_Term));
(* Apply Actuator Slew Rate Limiter *)
rTmp_DeltaU := rTmp_Term - aU_seq[5,1];
IF rTmp_DeltaU > arU_SlewMax[1] THEN
    aU_seq[6,1] := aU_seq[5,1] + arU_SlewMax[1];
ELSIF rTmp_DeltaU < (-arU_SlewMax[1]) THEN
    aU_seq[6,1] := aU_seq[5,1] - arU_SlewMax[1];
ELSE
    aU_seq[6,1] := rTmp_Term;
END_IF;
rTmp_Grad := (aR_diag[2] * (aU_seq[6,2] - arU_ref[2])) + (aR_delta_diag[2] * (aU_seq[6,2] - aU_seq[5,2])) + ((aB_mat[1,2] * aLambda[6,1]) + (aB_mat[2,2] * aLambda[6,2]) + (aB_mat[3,2] * aLambda[6,3]) + (aB_mat[4,2] * aLambda[6,4]) + (aB_mat[5,2] * aLambda[6,5]) + (aB_mat[6,2] * aLambda[6,6]) + (aB_mat[7,2] * aLambda[6,7]) + (aB_mat[8,2] * aLambda[6,8]));
rTmp_Term := aU_seq[6,2] - (rMPC_StepSize_alpha * rTmp_Grad);
(* Apply Box Saturation Limits *)
rTmp_Term := MAX(arU_BoxMin[2], MIN(arU_BoxMax[2], rTmp_Term));
(* Apply Actuator Slew Rate Limiter *)
rTmp_DeltaU := rTmp_Term - aU_seq[5,2];
IF rTmp_DeltaU > arU_SlewMax[2] THEN
    aU_seq[6,2] := aU_seq[5,2] + arU_SlewMax[2];
ELSIF rTmp_DeltaU < (-arU_SlewMax[2]) THEN
    aU_seq[6,2] := aU_seq[5,2] - arU_SlewMax[2];
ELSE
    aU_seq[6,2] := rTmp_Term;
END_IF;
rTmp_Grad := (aR_diag[3] * (aU_seq[6,3] - arU_ref[3])) + (aR_delta_diag[3] * (aU_seq[6,3] - aU_seq[5,3])) + ((aB_mat[1,3] * aLambda[6,1]) + (aB_mat[2,3] * aLambda[6,2]) + (aB_mat[3,3] * aLambda[6,3]) + (aB_mat[4,3] * aLambda[6,4]) + (aB_mat[5,3] * aLambda[6,5]) + (aB_mat[6,3] * aLambda[6,6]) + (aB_mat[7,3] * aLambda[6,7]) + (aB_mat[8,3] * aLambda[6,8]));
rTmp_Term := aU_seq[6,3] - (rMPC_StepSize_alpha * rTmp_Grad);
(* Apply Box Saturation Limits *)
rTmp_Term := MAX(arU_BoxMin[3], MIN(arU_BoxMax[3], rTmp_Term));
(* Apply Actuator Slew Rate Limiter *)
rTmp_DeltaU := rTmp_Term - aU_seq[5,3];
IF rTmp_DeltaU > arU_SlewMax[3] THEN
    aU_seq[6,3] := aU_seq[5,3] + arU_SlewMax[3];
ELSIF rTmp_DeltaU < (-arU_SlewMax[3]) THEN
    aU_seq[6,3] := aU_seq[5,3] - arU_SlewMax[3];
ELSE
    aU_seq[6,3] := rTmp_Term;
END_IF;
rTmp_Grad := (aR_diag[4] * (aU_seq[6,4] - arU_ref[4])) + (aR_delta_diag[4] * (aU_seq[6,4] - aU_seq[5,4])) + ((aB_mat[1,4] * aLambda[6,1]) + (aB_mat[2,4] * aLambda[6,2]) + (aB_mat[3,4] * aLambda[6,3]) + (aB_mat[4,4] * aLambda[6,4]) + (aB_mat[5,4] * aLambda[6,5]) + (aB_mat[6,4] * aLambda[6,6]) + (aB_mat[7,4] * aLambda[6,7]) + (aB_mat[8,4] * aLambda[6,8]));
rTmp_Term := aU_seq[6,4] - (rMPC_StepSize_alpha * rTmp_Grad);
(* Apply Box Saturation Limits *)
rTmp_Term := MAX(arU_BoxMin[4], MIN(arU_BoxMax[4], rTmp_Term));
(* Apply Actuator Slew Rate Limiter *)
rTmp_DeltaU := rTmp_Term - aU_seq[5,4];
IF rTmp_DeltaU > arU_SlewMax[4] THEN
    aU_seq[6,4] := aU_seq[5,4] + arU_SlewMax[4];
ELSIF rTmp_DeltaU < (-arU_SlewMax[4]) THEN
    aU_seq[6,4] := aU_seq[5,4] - arU_SlewMax[4];
ELSE
    aU_seq[6,4] := rTmp_Term;
END_IF;
rTmp_Grad := (aR_diag[5] * (aU_seq[6,5] - arU_ref[5])) + (aR_delta_diag[5] * (aU_seq[6,5] - aU_seq[5,5])) + ((aB_mat[1,5] * aLambda[6,1]) + (aB_mat[2,5] * aLambda[6,2]) + (aB_mat[3,5] * aLambda[6,3]) + (aB_mat[4,5] * aLambda[6,4]) + (aB_mat[5,5] * aLambda[6,5]) + (aB_mat[6,5] * aLambda[6,6]) + (aB_mat[7,5] * aLambda[6,7]) + (aB_mat[8,5] * aLambda[6,8]));
rTmp_Term := aU_seq[6,5] - (rMPC_StepSize_alpha * rTmp_Grad);
(* Apply Box Saturation Limits *)
rTmp_Term := MAX(arU_BoxMin[5], MIN(arU_BoxMax[5], rTmp_Term));
(* Apply Actuator Slew Rate Limiter *)
rTmp_DeltaU := rTmp_Term - aU_seq[5,5];
IF rTmp_DeltaU > arU_SlewMax[5] THEN
    aU_seq[6,5] := aU_seq[5,5] + arU_SlewMax[5];
ELSIF rTmp_DeltaU < (-arU_SlewMax[5]) THEN
    aU_seq[6,5] := aU_seq[5,5] - arU_SlewMax[5];
ELSE
    aU_seq[6,5] := rTmp_Term;
END_IF;
rTmp_Grad := (aR_diag[6] * (aU_seq[6,6] - arU_ref[6])) + (aR_delta_diag[6] * (aU_seq[6,6] - aU_seq[5,6])) + ((aB_mat[1,6] * aLambda[6,1]) + (aB_mat[2,6] * aLambda[6,2]) + (aB_mat[3,6] * aLambda[6,3]) + (aB_mat[4,6] * aLambda[6,4]) + (aB_mat[5,6] * aLambda[6,5]) + (aB_mat[6,6] * aLambda[6,6]) + (aB_mat[7,6] * aLambda[6,7]) + (aB_mat[8,6] * aLambda[6,8]));
rTmp_Term := aU_seq[6,6] - (rMPC_StepSize_alpha * rTmp_Grad);
(* Apply Box Saturation Limits *)
rTmp_Term := MAX(arU_BoxMin[6], MIN(arU_BoxMax[6], rTmp_Term));
(* Apply Actuator Slew Rate Limiter *)
rTmp_DeltaU := rTmp_Term - aU_seq[5,6];
IF rTmp_DeltaU > arU_SlewMax[6] THEN
    aU_seq[6,6] := aU_seq[5,6] + arU_SlewMax[6];
ELSIF rTmp_DeltaU < (-arU_SlewMax[6]) THEN
    aU_seq[6,6] := aU_seq[5,6] - arU_SlewMax[6];
ELSE
    aU_seq[6,6] := rTmp_Term;
END_IF;

(* Control Horizon Step k = 7 *)
rTmp_Grad := (aR_diag[1] * (aU_seq[7,1] - arU_ref[1])) + (aR_delta_diag[1] * (aU_seq[7,1] - aU_seq[6,1])) + ((aB_mat[1,1] * aLambda[7,1]) + (aB_mat[2,1] * aLambda[7,2]) + (aB_mat[3,1] * aLambda[7,3]) + (aB_mat[4,1] * aLambda[7,4]) + (aB_mat[5,1] * aLambda[7,5]) + (aB_mat[6,1] * aLambda[7,6]) + (aB_mat[7,1] * aLambda[7,7]) + (aB_mat[8,1] * aLambda[7,8]));
rTmp_Term := aU_seq[7,1] - (rMPC_StepSize_alpha * rTmp_Grad);
(* Apply Box Saturation Limits *)
rTmp_Term := MAX(arU_BoxMin[1], MIN(arU_BoxMax[1], rTmp_Term));
(* Apply Actuator Slew Rate Limiter *)
rTmp_DeltaU := rTmp_Term - aU_seq[6,1];
IF rTmp_DeltaU > arU_SlewMax[1] THEN
    aU_seq[7,1] := aU_seq[6,1] + arU_SlewMax[1];
ELSIF rTmp_DeltaU < (-arU_SlewMax[1]) THEN
    aU_seq[7,1] := aU_seq[6,1] - arU_SlewMax[1];
ELSE
    aU_seq[7,1] := rTmp_Term;
END_IF;
rTmp_Grad := (aR_diag[2] * (aU_seq[7,2] - arU_ref[2])) + (aR_delta_diag[2] * (aU_seq[7,2] - aU_seq[6,2])) + ((aB_mat[1,2] * aLambda[7,1]) + (aB_mat[2,2] * aLambda[7,2]) + (aB_mat[3,2] * aLambda[7,3]) + (aB_mat[4,2] * aLambda[7,4]) + (aB_mat[5,2] * aLambda[7,5]) + (aB_mat[6,2] * aLambda[7,6]) + (aB_mat[7,2] * aLambda[7,7]) + (aB_mat[8,2] * aLambda[7,8]));
rTmp_Term := aU_seq[7,2] - (rMPC_StepSize_alpha * rTmp_Grad);
(* Apply Box Saturation Limits *)
rTmp_Term := MAX(arU_BoxMin[2], MIN(arU_BoxMax[2], rTmp_Term));
(* Apply Actuator Slew Rate Limiter *)
rTmp_DeltaU := rTmp_Term - aU_seq[6,2];
IF rTmp_DeltaU > arU_SlewMax[2] THEN
    aU_seq[7,2] := aU_seq[6,2] + arU_SlewMax[2];
ELSIF rTmp_DeltaU < (-arU_SlewMax[2]) THEN
    aU_seq[7,2] := aU_seq[6,2] - arU_SlewMax[2];
ELSE
    aU_seq[7,2] := rTmp_Term;
END_IF;
rTmp_Grad := (aR_diag[3] * (aU_seq[7,3] - arU_ref[3])) + (aR_delta_diag[3] * (aU_seq[7,3] - aU_seq[6,3])) + ((aB_mat[1,3] * aLambda[7,1]) + (aB_mat[2,3] * aLambda[7,2]) + (aB_mat[3,3] * aLambda[7,3]) + (aB_mat[4,3] * aLambda[7,4]) + (aB_mat[5,3] * aLambda[7,5]) + (aB_mat[6,3] * aLambda[7,6]) + (aB_mat[7,3] * aLambda[7,7]) + (aB_mat[8,3] * aLambda[7,8]));
rTmp_Term := aU_seq[7,3] - (rMPC_StepSize_alpha * rTmp_Grad);
(* Apply Box Saturation Limits *)
rTmp_Term := MAX(arU_BoxMin[3], MIN(arU_BoxMax[3], rTmp_Term));
(* Apply Actuator Slew Rate Limiter *)
rTmp_DeltaU := rTmp_Term - aU_seq[6,3];
IF rTmp_DeltaU > arU_SlewMax[3] THEN
    aU_seq[7,3] := aU_seq[6,3] + arU_SlewMax[3];
ELSIF rTmp_DeltaU < (-arU_SlewMax[3]) THEN
    aU_seq[7,3] := aU_seq[6,3] - arU_SlewMax[3];
ELSE
    aU_seq[7,3] := rTmp_Term;
END_IF;
rTmp_Grad := (aR_diag[4] * (aU_seq[7,4] - arU_ref[4])) + (aR_delta_diag[4] * (aU_seq[7,4] - aU_seq[6,4])) + ((aB_mat[1,4] * aLambda[7,1]) + (aB_mat[2,4] * aLambda[7,2]) + (aB_mat[3,4] * aLambda[7,3]) + (aB_mat[4,4] * aLambda[7,4]) + (aB_mat[5,4] * aLambda[7,5]) + (aB_mat[6,4] * aLambda[7,6]) + (aB_mat[7,4] * aLambda[7,7]) + (aB_mat[8,4] * aLambda[7,8]));
rTmp_Term := aU_seq[7,4] - (rMPC_StepSize_alpha * rTmp_Grad);
(* Apply Box Saturation Limits *)
rTmp_Term := MAX(arU_BoxMin[4], MIN(arU_BoxMax[4], rTmp_Term));
(* Apply Actuator Slew Rate Limiter *)
rTmp_DeltaU := rTmp_Term - aU_seq[6,4];
IF rTmp_DeltaU > arU_SlewMax[4] THEN
    aU_seq[7,4] := aU_seq[6,4] + arU_SlewMax[4];
ELSIF rTmp_DeltaU < (-arU_SlewMax[4]) THEN
    aU_seq[7,4] := aU_seq[6,4] - arU_SlewMax[4];
ELSE
    aU_seq[7,4] := rTmp_Term;
END_IF;
rTmp_Grad := (aR_diag[5] * (aU_seq[7,5] - arU_ref[5])) + (aR_delta_diag[5] * (aU_seq[7,5] - aU_seq[6,5])) + ((aB_mat[1,5] * aLambda[7,1]) + (aB_mat[2,5] * aLambda[7,2]) + (aB_mat[3,5] * aLambda[7,3]) + (aB_mat[4,5] * aLambda[7,4]) + (aB_mat[5,5] * aLambda[7,5]) + (aB_mat[6,5] * aLambda[7,6]) + (aB_mat[7,5] * aLambda[7,7]) + (aB_mat[8,5] * aLambda[7,8]));
rTmp_Term := aU_seq[7,5] - (rMPC_StepSize_alpha * rTmp_Grad);
(* Apply Box Saturation Limits *)
rTmp_Term := MAX(arU_BoxMin[5], MIN(arU_BoxMax[5], rTmp_Term));
(* Apply Actuator Slew Rate Limiter *)
rTmp_DeltaU := rTmp_Term - aU_seq[6,5];
IF rTmp_DeltaU > arU_SlewMax[5] THEN
    aU_seq[7,5] := aU_seq[6,5] + arU_SlewMax[5];
ELSIF rTmp_DeltaU < (-arU_SlewMax[5]) THEN
    aU_seq[7,5] := aU_seq[6,5] - arU_SlewMax[5];
ELSE
    aU_seq[7,5] := rTmp_Term;
END_IF;
rTmp_Grad := (aR_diag[6] * (aU_seq[7,6] - arU_ref[6])) + (aR_delta_diag[6] * (aU_seq[7,6] - aU_seq[6,6])) + ((aB_mat[1,6] * aLambda[7,1]) + (aB_mat[2,6] * aLambda[7,2]) + (aB_mat[3,6] * aLambda[7,3]) + (aB_mat[4,6] * aLambda[7,4]) + (aB_mat[5,6] * aLambda[7,5]) + (aB_mat[6,6] * aLambda[7,6]) + (aB_mat[7,6] * aLambda[7,7]) + (aB_mat[8,6] * aLambda[7,8]));
rTmp_Term := aU_seq[7,6] - (rMPC_StepSize_alpha * rTmp_Grad);
(* Apply Box Saturation Limits *)
rTmp_Term := MAX(arU_BoxMin[6], MIN(arU_BoxMax[6], rTmp_Term));
(* Apply Actuator Slew Rate Limiter *)
rTmp_DeltaU := rTmp_Term - aU_seq[6,6];
IF rTmp_DeltaU > arU_SlewMax[6] THEN
    aU_seq[7,6] := aU_seq[6,6] + arU_SlewMax[6];
ELSIF rTmp_DeltaU < (-arU_SlewMax[6]) THEN
    aU_seq[7,6] := aU_seq[6,6] - arU_SlewMax[6];
ELSE
    aU_seq[7,6] := rTmp_Term;
END_IF;

(* Control Horizon Step k = 8 *)
rTmp_Grad := (aR_diag[1] * (aU_seq[8,1] - arU_ref[1])) + (aR_delta_diag[1] * (aU_seq[8,1] - aU_seq[7,1])) + ((aB_mat[1,1] * aLambda[8,1]) + (aB_mat[2,1] * aLambda[8,2]) + (aB_mat[3,1] * aLambda[8,3]) + (aB_mat[4,1] * aLambda[8,4]) + (aB_mat[5,1] * aLambda[8,5]) + (aB_mat[6,1] * aLambda[8,6]) + (aB_mat[7,1] * aLambda[8,7]) + (aB_mat[8,1] * aLambda[8,8]));
rTmp_Term := aU_seq[8,1] - (rMPC_StepSize_alpha * rTmp_Grad);
(* Apply Box Saturation Limits *)
rTmp_Term := MAX(arU_BoxMin[1], MIN(arU_BoxMax[1], rTmp_Term));
(* Apply Actuator Slew Rate Limiter *)
rTmp_DeltaU := rTmp_Term - aU_seq[7,1];
IF rTmp_DeltaU > arU_SlewMax[1] THEN
    aU_seq[8,1] := aU_seq[7,1] + arU_SlewMax[1];
ELSIF rTmp_DeltaU < (-arU_SlewMax[1]) THEN
    aU_seq[8,1] := aU_seq[7,1] - arU_SlewMax[1];
ELSE
    aU_seq[8,1] := rTmp_Term;
END_IF;
rTmp_Grad := (aR_diag[2] * (aU_seq[8,2] - arU_ref[2])) + (aR_delta_diag[2] * (aU_seq[8,2] - aU_seq[7,2])) + ((aB_mat[1,2] * aLambda[8,1]) + (aB_mat[2,2] * aLambda[8,2]) + (aB_mat[3,2] * aLambda[8,3]) + (aB_mat[4,2] * aLambda[8,4]) + (aB_mat[5,2] * aLambda[8,5]) + (aB_mat[6,2] * aLambda[8,6]) + (aB_mat[7,2] * aLambda[8,7]) + (aB_mat[8,2] * aLambda[8,8]));
rTmp_Term := aU_seq[8,2] - (rMPC_StepSize_alpha * rTmp_Grad);
(* Apply Box Saturation Limits *)
rTmp_Term := MAX(arU_BoxMin[2], MIN(arU_BoxMax[2], rTmp_Term));
(* Apply Actuator Slew Rate Limiter *)
rTmp_DeltaU := rTmp_Term - aU_seq[7,2];
IF rTmp_DeltaU > arU_SlewMax[2] THEN
    aU_seq[8,2] := aU_seq[7,2] + arU_SlewMax[2];
ELSIF rTmp_DeltaU < (-arU_SlewMax[2]) THEN
    aU_seq[8,2] := aU_seq[7,2] - arU_SlewMax[2];
ELSE
    aU_seq[8,2] := rTmp_Term;
END_IF;
rTmp_Grad := (aR_diag[3] * (aU_seq[8,3] - arU_ref[3])) + (aR_delta_diag[3] * (aU_seq[8,3] - aU_seq[7,3])) + ((aB_mat[1,3] * aLambda[8,1]) + (aB_mat[2,3] * aLambda[8,2]) + (aB_mat[3,3] * aLambda[8,3]) + (aB_mat[4,3] * aLambda[8,4]) + (aB_mat[5,3] * aLambda[8,5]) + (aB_mat[6,3] * aLambda[8,6]) + (aB_mat[7,3] * aLambda[8,7]) + (aB_mat[8,3] * aLambda[8,8]));
rTmp_Term := aU_seq[8,3] - (rMPC_StepSize_alpha * rTmp_Grad);
(* Apply Box Saturation Limits *)
rTmp_Term := MAX(arU_BoxMin[3], MIN(arU_BoxMax[3], rTmp_Term));
(* Apply Actuator Slew Rate Limiter *)
rTmp_DeltaU := rTmp_Term - aU_seq[7,3];
IF rTmp_DeltaU > arU_SlewMax[3] THEN
    aU_seq[8,3] := aU_seq[7,3] + arU_SlewMax[3];
ELSIF rTmp_DeltaU < (-arU_SlewMax[3]) THEN
    aU_seq[8,3] := aU_seq[7,3] - arU_SlewMax[3];
ELSE
    aU_seq[8,3] := rTmp_Term;
END_IF;
rTmp_Grad := (aR_diag[4] * (aU_seq[8,4] - arU_ref[4])) + (aR_delta_diag[4] * (aU_seq[8,4] - aU_seq[7,4])) + ((aB_mat[1,4] * aLambda[8,1]) + (aB_mat[2,4] * aLambda[8,2]) + (aB_mat[3,4] * aLambda[8,3]) + (aB_mat[4,4] * aLambda[8,4]) + (aB_mat[5,4] * aLambda[8,5]) + (aB_mat[6,4] * aLambda[8,6]) + (aB_mat[7,4] * aLambda[8,7]) + (aB_mat[8,4] * aLambda[8,8]));
rTmp_Term := aU_seq[8,4] - (rMPC_StepSize_alpha * rTmp_Grad);
(* Apply Box Saturation Limits *)
rTmp_Term := MAX(arU_BoxMin[4], MIN(arU_BoxMax[4], rTmp_Term));
(* Apply Actuator Slew Rate Limiter *)
rTmp_DeltaU := rTmp_Term - aU_seq[7,4];
IF rTmp_DeltaU > arU_SlewMax[4] THEN
    aU_seq[8,4] := aU_seq[7,4] + arU_SlewMax[4];
ELSIF rTmp_DeltaU < (-arU_SlewMax[4]) THEN
    aU_seq[8,4] := aU_seq[7,4] - arU_SlewMax[4];
ELSE
    aU_seq[8,4] := rTmp_Term;
END_IF;
rTmp_Grad := (aR_diag[5] * (aU_seq[8,5] - arU_ref[5])) + (aR_delta_diag[5] * (aU_seq[8,5] - aU_seq[7,5])) + ((aB_mat[1,5] * aLambda[8,1]) + (aB_mat[2,5] * aLambda[8,2]) + (aB_mat[3,5] * aLambda[8,3]) + (aB_mat[4,5] * aLambda[8,4]) + (aB_mat[5,5] * aLambda[8,5]) + (aB_mat[6,5] * aLambda[8,6]) + (aB_mat[7,5] * aLambda[8,7]) + (aB_mat[8,5] * aLambda[8,8]));
rTmp_Term := aU_seq[8,5] - (rMPC_StepSize_alpha * rTmp_Grad);
(* Apply Box Saturation Limits *)
rTmp_Term := MAX(arU_BoxMin[5], MIN(arU_BoxMax[5], rTmp_Term));
(* Apply Actuator Slew Rate Limiter *)
rTmp_DeltaU := rTmp_Term - aU_seq[7,5];
IF rTmp_DeltaU > arU_SlewMax[5] THEN
    aU_seq[8,5] := aU_seq[7,5] + arU_SlewMax[5];
ELSIF rTmp_DeltaU < (-arU_SlewMax[5]) THEN
    aU_seq[8,5] := aU_seq[7,5] - arU_SlewMax[5];
ELSE
    aU_seq[8,5] := rTmp_Term;
END_IF;
rTmp_Grad := (aR_diag[6] * (aU_seq[8,6] - arU_ref[6])) + (aR_delta_diag[6] * (aU_seq[8,6] - aU_seq[7,6])) + ((aB_mat[1,6] * aLambda[8,1]) + (aB_mat[2,6] * aLambda[8,2]) + (aB_mat[3,6] * aLambda[8,3]) + (aB_mat[4,6] * aLambda[8,4]) + (aB_mat[5,6] * aLambda[8,5]) + (aB_mat[6,6] * aLambda[8,6]) + (aB_mat[7,6] * aLambda[8,7]) + (aB_mat[8,6] * aLambda[8,8]));
rTmp_Term := aU_seq[8,6] - (rMPC_StepSize_alpha * rTmp_Grad);
(* Apply Box Saturation Limits *)
rTmp_Term := MAX(arU_BoxMin[6], MIN(arU_BoxMax[6], rTmp_Term));
(* Apply Actuator Slew Rate Limiter *)
rTmp_DeltaU := rTmp_Term - aU_seq[7,6];
IF rTmp_DeltaU > arU_SlewMax[6] THEN
    aU_seq[8,6] := aU_seq[7,6] + arU_SlewMax[6];
ELSIF rTmp_DeltaU < (-arU_SlewMax[6]) THEN
    aU_seq[8,6] := aU_seq[7,6] - arU_SlewMax[6];
ELSE
    aU_seq[8,6] := rTmp_Term;
END_IF;

(* ======================================================================== *)
(* FINAL CONVERGED HORIZON ROLLOUT & TOTAL QUADRATIC COST EVALUATION        *)
(* ======================================================================== *)
rMPC_StageCost := 0.0;
rMPC_TerminalCost := 0.0;

(* Step k = 1 Forward State Propagation *)
aX_pred[1,1] := ((aA_mat[1,1] * arX_hat[1]) + (aA_mat[1,2] * arX_hat[2]) + (aA_mat[1,3] * arX_hat[3]) + (aA_mat[1,4] * arX_hat[4]) + (aA_mat[1,5] * arX_hat[5]) + (aA_mat[1,6] * arX_hat[6]) + (aA_mat[1,7] * arX_hat[7]) + (aA_mat[1,8] * arX_hat[8])) + ((aB_mat[1,1] * aU_seq[1,1]) + (aB_mat[1,2] * aU_seq[1,2]) + (aB_mat[1,3] * aU_seq[1,3]) + (aB_mat[1,4] * aU_seq[1,4]) + (aB_mat[1,5] * aU_seq[1,5]) + (aB_mat[1,6] * aU_seq[1,6]));
aX_pred[1,2] := ((aA_mat[2,1] * arX_hat[1]) + (aA_mat[2,2] * arX_hat[2]) + (aA_mat[2,3] * arX_hat[3]) + (aA_mat[2,4] * arX_hat[4]) + (aA_mat[2,5] * arX_hat[5]) + (aA_mat[2,6] * arX_hat[6]) + (aA_mat[2,7] * arX_hat[7]) + (aA_mat[2,8] * arX_hat[8])) + ((aB_mat[2,1] * aU_seq[1,1]) + (aB_mat[2,2] * aU_seq[1,2]) + (aB_mat[2,3] * aU_seq[1,3]) + (aB_mat[2,4] * aU_seq[1,4]) + (aB_mat[2,5] * aU_seq[1,5]) + (aB_mat[2,6] * aU_seq[1,6]));
aX_pred[1,3] := ((aA_mat[3,1] * arX_hat[1]) + (aA_mat[3,2] * arX_hat[2]) + (aA_mat[3,3] * arX_hat[3]) + (aA_mat[3,4] * arX_hat[4]) + (aA_mat[3,5] * arX_hat[5]) + (aA_mat[3,6] * arX_hat[6]) + (aA_mat[3,7] * arX_hat[7]) + (aA_mat[3,8] * arX_hat[8])) + ((aB_mat[3,1] * aU_seq[1,1]) + (aB_mat[3,2] * aU_seq[1,2]) + (aB_mat[3,3] * aU_seq[1,3]) + (aB_mat[3,4] * aU_seq[1,4]) + (aB_mat[3,5] * aU_seq[1,5]) + (aB_mat[3,6] * aU_seq[1,6]));
aX_pred[1,4] := ((aA_mat[4,1] * arX_hat[1]) + (aA_mat[4,2] * arX_hat[2]) + (aA_mat[4,3] * arX_hat[3]) + (aA_mat[4,4] * arX_hat[4]) + (aA_mat[4,5] * arX_hat[5]) + (aA_mat[4,6] * arX_hat[6]) + (aA_mat[4,7] * arX_hat[7]) + (aA_mat[4,8] * arX_hat[8])) + ((aB_mat[4,1] * aU_seq[1,1]) + (aB_mat[4,2] * aU_seq[1,2]) + (aB_mat[4,3] * aU_seq[1,3]) + (aB_mat[4,4] * aU_seq[1,4]) + (aB_mat[4,5] * aU_seq[1,5]) + (aB_mat[4,6] * aU_seq[1,6]));
aX_pred[1,5] := ((aA_mat[5,1] * arX_hat[1]) + (aA_mat[5,2] * arX_hat[2]) + (aA_mat[5,3] * arX_hat[3]) + (aA_mat[5,4] * arX_hat[4]) + (aA_mat[5,5] * arX_hat[5]) + (aA_mat[5,6] * arX_hat[6]) + (aA_mat[5,7] * arX_hat[7]) + (aA_mat[5,8] * arX_hat[8])) + ((aB_mat[5,1] * aU_seq[1,1]) + (aB_mat[5,2] * aU_seq[1,2]) + (aB_mat[5,3] * aU_seq[1,3]) + (aB_mat[5,4] * aU_seq[1,4]) + (aB_mat[5,5] * aU_seq[1,5]) + (aB_mat[5,6] * aU_seq[1,6]));
aX_pred[1,6] := ((aA_mat[6,1] * arX_hat[1]) + (aA_mat[6,2] * arX_hat[2]) + (aA_mat[6,3] * arX_hat[3]) + (aA_mat[6,4] * arX_hat[4]) + (aA_mat[6,5] * arX_hat[5]) + (aA_mat[6,6] * arX_hat[6]) + (aA_mat[6,7] * arX_hat[7]) + (aA_mat[6,8] * arX_hat[8])) + ((aB_mat[6,1] * aU_seq[1,1]) + (aB_mat[6,2] * aU_seq[1,2]) + (aB_mat[6,3] * aU_seq[1,3]) + (aB_mat[6,4] * aU_seq[1,4]) + (aB_mat[6,5] * aU_seq[1,5]) + (aB_mat[6,6] * aU_seq[1,6]));
aX_pred[1,7] := ((aA_mat[7,1] * arX_hat[1]) + (aA_mat[7,2] * arX_hat[2]) + (aA_mat[7,3] * arX_hat[3]) + (aA_mat[7,4] * arX_hat[4]) + (aA_mat[7,5] * arX_hat[5]) + (aA_mat[7,6] * arX_hat[6]) + (aA_mat[7,7] * arX_hat[7]) + (aA_mat[7,8] * arX_hat[8])) + ((aB_mat[7,1] * aU_seq[1,1]) + (aB_mat[7,2] * aU_seq[1,2]) + (aB_mat[7,3] * aU_seq[1,3]) + (aB_mat[7,4] * aU_seq[1,4]) + (aB_mat[7,5] * aU_seq[1,5]) + (aB_mat[7,6] * aU_seq[1,6]));
aX_pred[1,8] := ((aA_mat[8,1] * arX_hat[1]) + (aA_mat[8,2] * arX_hat[2]) + (aA_mat[8,3] * arX_hat[3]) + (aA_mat[8,4] * arX_hat[4]) + (aA_mat[8,5] * arX_hat[5]) + (aA_mat[8,6] * arX_hat[6]) + (aA_mat[8,7] * arX_hat[7]) + (aA_mat[8,8] * arX_hat[8])) + ((aB_mat[8,1] * aU_seq[1,1]) + (aB_mat[8,2] * aU_seq[1,2]) + (aB_mat[8,3] * aU_seq[1,3]) + (aB_mat[8,4] * aU_seq[1,4]) + (aB_mat[8,5] * aU_seq[1,5]) + (aB_mat[8,6] * aU_seq[1,6]));
(* Stage Cost Contribution at Step 1 *)
rMPC_StageCost := rMPC_StageCost + ((aQ_diag[1] * (aX_pred[1,1] - arX_ref[1]) * (aX_pred[1,1] - arX_ref[1])) + (aQ_diag[2] * (aX_pred[1,2] - arX_ref[2]) * (aX_pred[1,2] - arX_ref[2])) + (aQ_diag[3] * (aX_pred[1,3] - arX_ref[3]) * (aX_pred[1,3] - arX_ref[3])) + (aQ_diag[4] * (aX_pred[1,4] - arX_ref[4]) * (aX_pred[1,4] - arX_ref[4])) + (aQ_diag[5] * (aX_pred[1,5] - arX_ref[5]) * (aX_pred[1,5] - arX_ref[5])) + (aQ_diag[6] * (aX_pred[1,6] - arX_ref[6]) * (aX_pred[1,6] - arX_ref[6])) + (aQ_diag[7] * (aX_pred[1,7] - arX_ref[7]) * (aX_pred[1,7] - arX_ref[7])) + (aQ_diag[8] * (aX_pred[1,8] - arX_ref[8]) * (aX_pred[1,8] - arX_ref[8]))) + ((aR_diag[1] * (aU_seq[1,1] - arU_ref[1]) * (aU_seq[1,1] - arU_ref[1])) + (aR_diag[2] * (aU_seq[1,2] - arU_ref[2]) * (aU_seq[1,2] - arU_ref[2])) + (aR_diag[3] * (aU_seq[1,3] - arU_ref[3]) * (aU_seq[1,3] - arU_ref[3])) + (aR_diag[4] * (aU_seq[1,4] - arU_ref[4]) * (aU_seq[1,4] - arU_ref[4])) + (aR_diag[5] * (aU_seq[1,5] - arU_ref[5]) * (aU_seq[1,5] - arU_ref[5])) + (aR_diag[6] * (aU_seq[1,6] - arU_ref[6]) * (aU_seq[1,6] - arU_ref[6]))) + ((aR_delta_diag[1] * (aU_seq[1,1] - arU_prev[1]) * (aU_seq[1,1] - arU_prev[1])) + (aR_delta_diag[2] * (aU_seq[1,2] - arU_prev[2]) * (aU_seq[1,2] - arU_prev[2])) + (aR_delta_diag[3] * (aU_seq[1,3] - arU_prev[3]) * (aU_seq[1,3] - arU_prev[3])) + (aR_delta_diag[4] * (aU_seq[1,4] - arU_prev[4]) * (aU_seq[1,4] - arU_prev[4])) + (aR_delta_diag[5] * (aU_seq[1,5] - arU_prev[5]) * (aU_seq[1,5] - arU_prev[5])) + (aR_delta_diag[6] * (aU_seq[1,6] - arU_prev[6]) * (aU_seq[1,6] - arU_prev[6])));

(* Step k = 2 Forward State Propagation *)
aX_pred[2,1] := ((aA_mat[1,1] * aX_pred[1,1]) + (aA_mat[1,2] * aX_pred[1,2]) + (aA_mat[1,3] * aX_pred[1,3]) + (aA_mat[1,4] * aX_pred[1,4]) + (aA_mat[1,5] * aX_pred[1,5]) + (aA_mat[1,6] * aX_pred[1,6]) + (aA_mat[1,7] * aX_pred[1,7]) + (aA_mat[1,8] * aX_pred[1,8])) + ((aB_mat[1,1] * aU_seq[2,1]) + (aB_mat[1,2] * aU_seq[2,2]) + (aB_mat[1,3] * aU_seq[2,3]) + (aB_mat[1,4] * aU_seq[2,4]) + (aB_mat[1,5] * aU_seq[2,5]) + (aB_mat[1,6] * aU_seq[2,6]));
aX_pred[2,2] := ((aA_mat[2,1] * aX_pred[1,1]) + (aA_mat[2,2] * aX_pred[1,2]) + (aA_mat[2,3] * aX_pred[1,3]) + (aA_mat[2,4] * aX_pred[1,4]) + (aA_mat[2,5] * aX_pred[1,5]) + (aA_mat[2,6] * aX_pred[1,6]) + (aA_mat[2,7] * aX_pred[1,7]) + (aA_mat[2,8] * aX_pred[1,8])) + ((aB_mat[2,1] * aU_seq[2,1]) + (aB_mat[2,2] * aU_seq[2,2]) + (aB_mat[2,3] * aU_seq[2,3]) + (aB_mat[2,4] * aU_seq[2,4]) + (aB_mat[2,5] * aU_seq[2,5]) + (aB_mat[2,6] * aU_seq[2,6]));
aX_pred[2,3] := ((aA_mat[3,1] * aX_pred[1,1]) + (aA_mat[3,2] * aX_pred[1,2]) + (aA_mat[3,3] * aX_pred[1,3]) + (aA_mat[3,4] * aX_pred[1,4]) + (aA_mat[3,5] * aX_pred[1,5]) + (aA_mat[3,6] * aX_pred[1,6]) + (aA_mat[3,7] * aX_pred[1,7]) + (aA_mat[3,8] * aX_pred[1,8])) + ((aB_mat[3,1] * aU_seq[2,1]) + (aB_mat[3,2] * aU_seq[2,2]) + (aB_mat[3,3] * aU_seq[2,3]) + (aB_mat[3,4] * aU_seq[2,4]) + (aB_mat[3,5] * aU_seq[2,5]) + (aB_mat[3,6] * aU_seq[2,6]));
aX_pred[2,4] := ((aA_mat[4,1] * aX_pred[1,1]) + (aA_mat[4,2] * aX_pred[1,2]) + (aA_mat[4,3] * aX_pred[1,3]) + (aA_mat[4,4] * aX_pred[1,4]) + (aA_mat[4,5] * aX_pred[1,5]) + (aA_mat[4,6] * aX_pred[1,6]) + (aA_mat[4,7] * aX_pred[1,7]) + (aA_mat[4,8] * aX_pred[1,8])) + ((aB_mat[4,1] * aU_seq[2,1]) + (aB_mat[4,2] * aU_seq[2,2]) + (aB_mat[4,3] * aU_seq[2,3]) + (aB_mat[4,4] * aU_seq[2,4]) + (aB_mat[4,5] * aU_seq[2,5]) + (aB_mat[4,6] * aU_seq[2,6]));
aX_pred[2,5] := ((aA_mat[5,1] * aX_pred[1,1]) + (aA_mat[5,2] * aX_pred[1,2]) + (aA_mat[5,3] * aX_pred[1,3]) + (aA_mat[5,4] * aX_pred[1,4]) + (aA_mat[5,5] * aX_pred[1,5]) + (aA_mat[5,6] * aX_pred[1,6]) + (aA_mat[5,7] * aX_pred[1,7]) + (aA_mat[5,8] * aX_pred[1,8])) + ((aB_mat[5,1] * aU_seq[2,1]) + (aB_mat[5,2] * aU_seq[2,2]) + (aB_mat[5,3] * aU_seq[2,3]) + (aB_mat[5,4] * aU_seq[2,4]) + (aB_mat[5,5] * aU_seq[2,5]) + (aB_mat[5,6] * aU_seq[2,6]));
aX_pred[2,6] := ((aA_mat[6,1] * aX_pred[1,1]) + (aA_mat[6,2] * aX_pred[1,2]) + (aA_mat[6,3] * aX_pred[1,3]) + (aA_mat[6,4] * aX_pred[1,4]) + (aA_mat[6,5] * aX_pred[1,5]) + (aA_mat[6,6] * aX_pred[1,6]) + (aA_mat[6,7] * aX_pred[1,7]) + (aA_mat[6,8] * aX_pred[1,8])) + ((aB_mat[6,1] * aU_seq[2,1]) + (aB_mat[6,2] * aU_seq[2,2]) + (aB_mat[6,3] * aU_seq[2,3]) + (aB_mat[6,4] * aU_seq[2,4]) + (aB_mat[6,5] * aU_seq[2,5]) + (aB_mat[6,6] * aU_seq[2,6]));
aX_pred[2,7] := ((aA_mat[7,1] * aX_pred[1,1]) + (aA_mat[7,2] * aX_pred[1,2]) + (aA_mat[7,3] * aX_pred[1,3]) + (aA_mat[7,4] * aX_pred[1,4]) + (aA_mat[7,5] * aX_pred[1,5]) + (aA_mat[7,6] * aX_pred[1,6]) + (aA_mat[7,7] * aX_pred[1,7]) + (aA_mat[7,8] * aX_pred[1,8])) + ((aB_mat[7,1] * aU_seq[2,1]) + (aB_mat[7,2] * aU_seq[2,2]) + (aB_mat[7,3] * aU_seq[2,3]) + (aB_mat[7,4] * aU_seq[2,4]) + (aB_mat[7,5] * aU_seq[2,5]) + (aB_mat[7,6] * aU_seq[2,6]));
aX_pred[2,8] := ((aA_mat[8,1] * aX_pred[1,1]) + (aA_mat[8,2] * aX_pred[1,2]) + (aA_mat[8,3] * aX_pred[1,3]) + (aA_mat[8,4] * aX_pred[1,4]) + (aA_mat[8,5] * aX_pred[1,5]) + (aA_mat[8,6] * aX_pred[1,6]) + (aA_mat[8,7] * aX_pred[1,7]) + (aA_mat[8,8] * aX_pred[1,8])) + ((aB_mat[8,1] * aU_seq[2,1]) + (aB_mat[8,2] * aU_seq[2,2]) + (aB_mat[8,3] * aU_seq[2,3]) + (aB_mat[8,4] * aU_seq[2,4]) + (aB_mat[8,5] * aU_seq[2,5]) + (aB_mat[8,6] * aU_seq[2,6]));
(* Stage Cost Contribution at Step 2 *)
rMPC_StageCost := rMPC_StageCost + ((aQ_diag[1] * (aX_pred[2,1] - arX_ref[1]) * (aX_pred[2,1] - arX_ref[1])) + (aQ_diag[2] * (aX_pred[2,2] - arX_ref[2]) * (aX_pred[2,2] - arX_ref[2])) + (aQ_diag[3] * (aX_pred[2,3] - arX_ref[3]) * (aX_pred[2,3] - arX_ref[3])) + (aQ_diag[4] * (aX_pred[2,4] - arX_ref[4]) * (aX_pred[2,4] - arX_ref[4])) + (aQ_diag[5] * (aX_pred[2,5] - arX_ref[5]) * (aX_pred[2,5] - arX_ref[5])) + (aQ_diag[6] * (aX_pred[2,6] - arX_ref[6]) * (aX_pred[2,6] - arX_ref[6])) + (aQ_diag[7] * (aX_pred[2,7] - arX_ref[7]) * (aX_pred[2,7] - arX_ref[7])) + (aQ_diag[8] * (aX_pred[2,8] - arX_ref[8]) * (aX_pred[2,8] - arX_ref[8]))) + ((aR_diag[1] * (aU_seq[2,1] - arU_ref[1]) * (aU_seq[2,1] - arU_ref[1])) + (aR_diag[2] * (aU_seq[2,2] - arU_ref[2]) * (aU_seq[2,2] - arU_ref[2])) + (aR_diag[3] * (aU_seq[2,3] - arU_ref[3]) * (aU_seq[2,3] - arU_ref[3])) + (aR_diag[4] * (aU_seq[2,4] - arU_ref[4]) * (aU_seq[2,4] - arU_ref[4])) + (aR_diag[5] * (aU_seq[2,5] - arU_ref[5]) * (aU_seq[2,5] - arU_ref[5])) + (aR_diag[6] * (aU_seq[2,6] - arU_ref[6]) * (aU_seq[2,6] - arU_ref[6]))) + ((aR_delta_diag[1] * (aU_seq[2,1] - aU_seq[1,1]) * (aU_seq[2,1] - aU_seq[1,1])) + (aR_delta_diag[2] * (aU_seq[2,2] - aU_seq[1,2]) * (aU_seq[2,2] - aU_seq[1,2])) + (aR_delta_diag[3] * (aU_seq[2,3] - aU_seq[1,3]) * (aU_seq[2,3] - aU_seq[1,3])) + (aR_delta_diag[4] * (aU_seq[2,4] - aU_seq[1,4]) * (aU_seq[2,4] - aU_seq[1,4])) + (aR_delta_diag[5] * (aU_seq[2,5] - aU_seq[1,5]) * (aU_seq[2,5] - aU_seq[1,5])) + (aR_delta_diag[6] * (aU_seq[2,6] - aU_seq[1,6]) * (aU_seq[2,6] - aU_seq[1,6])));

(* Step k = 3 Forward State Propagation *)
aX_pred[3,1] := ((aA_mat[1,1] * aX_pred[2,1]) + (aA_mat[1,2] * aX_pred[2,2]) + (aA_mat[1,3] * aX_pred[2,3]) + (aA_mat[1,4] * aX_pred[2,4]) + (aA_mat[1,5] * aX_pred[2,5]) + (aA_mat[1,6] * aX_pred[2,6]) + (aA_mat[1,7] * aX_pred[2,7]) + (aA_mat[1,8] * aX_pred[2,8])) + ((aB_mat[1,1] * aU_seq[3,1]) + (aB_mat[1,2] * aU_seq[3,2]) + (aB_mat[1,3] * aU_seq[3,3]) + (aB_mat[1,4] * aU_seq[3,4]) + (aB_mat[1,5] * aU_seq[3,5]) + (aB_mat[1,6] * aU_seq[3,6]));
aX_pred[3,2] := ((aA_mat[2,1] * aX_pred[2,1]) + (aA_mat[2,2] * aX_pred[2,2]) + (aA_mat[2,3] * aX_pred[2,3]) + (aA_mat[2,4] * aX_pred[2,4]) + (aA_mat[2,5] * aX_pred[2,5]) + (aA_mat[2,6] * aX_pred[2,6]) + (aA_mat[2,7] * aX_pred[2,7]) + (aA_mat[2,8] * aX_pred[2,8])) + ((aB_mat[2,1] * aU_seq[3,1]) + (aB_mat[2,2] * aU_seq[3,2]) + (aB_mat[2,3] * aU_seq[3,3]) + (aB_mat[2,4] * aU_seq[3,4]) + (aB_mat[2,5] * aU_seq[3,5]) + (aB_mat[2,6] * aU_seq[3,6]));
aX_pred[3,3] := ((aA_mat[3,1] * aX_pred[2,1]) + (aA_mat[3,2] * aX_pred[2,2]) + (aA_mat[3,3] * aX_pred[2,3]) + (aA_mat[3,4] * aX_pred[2,4]) + (aA_mat[3,5] * aX_pred[2,5]) + (aA_mat[3,6] * aX_pred[2,6]) + (aA_mat[3,7] * aX_pred[2,7]) + (aA_mat[3,8] * aX_pred[2,8])) + ((aB_mat[3,1] * aU_seq[3,1]) + (aB_mat[3,2] * aU_seq[3,2]) + (aB_mat[3,3] * aU_seq[3,3]) + (aB_mat[3,4] * aU_seq[3,4]) + (aB_mat[3,5] * aU_seq[3,5]) + (aB_mat[3,6] * aU_seq[3,6]));
aX_pred[3,4] := ((aA_mat[4,1] * aX_pred[2,1]) + (aA_mat[4,2] * aX_pred[2,2]) + (aA_mat[4,3] * aX_pred[2,3]) + (aA_mat[4,4] * aX_pred[2,4]) + (aA_mat[4,5] * aX_pred[2,5]) + (aA_mat[4,6] * aX_pred[2,6]) + (aA_mat[4,7] * aX_pred[2,7]) + (aA_mat[4,8] * aX_pred[2,8])) + ((aB_mat[4,1] * aU_seq[3,1]) + (aB_mat[4,2] * aU_seq[3,2]) + (aB_mat[4,3] * aU_seq[3,3]) + (aB_mat[4,4] * aU_seq[3,4]) + (aB_mat[4,5] * aU_seq[3,5]) + (aB_mat[4,6] * aU_seq[3,6]));
aX_pred[3,5] := ((aA_mat[5,1] * aX_pred[2,1]) + (aA_mat[5,2] * aX_pred[2,2]) + (aA_mat[5,3] * aX_pred[2,3]) + (aA_mat[5,4] * aX_pred[2,4]) + (aA_mat[5,5] * aX_pred[2,5]) + (aA_mat[5,6] * aX_pred[2,6]) + (aA_mat[5,7] * aX_pred[2,7]) + (aA_mat[5,8] * aX_pred[2,8])) + ((aB_mat[5,1] * aU_seq[3,1]) + (aB_mat[5,2] * aU_seq[3,2]) + (aB_mat[5,3] * aU_seq[3,3]) + (aB_mat[5,4] * aU_seq[3,4]) + (aB_mat[5,5] * aU_seq[3,5]) + (aB_mat[5,6] * aU_seq[3,6]));
aX_pred[3,6] := ((aA_mat[6,1] * aX_pred[2,1]) + (aA_mat[6,2] * aX_pred[2,2]) + (aA_mat[6,3] * aX_pred[2,3]) + (aA_mat[6,4] * aX_pred[2,4]) + (aA_mat[6,5] * aX_pred[2,5]) + (aA_mat[6,6] * aX_pred[2,6]) + (aA_mat[6,7] * aX_pred[2,7]) + (aA_mat[6,8] * aX_pred[2,8])) + ((aB_mat[6,1] * aU_seq[3,1]) + (aB_mat[6,2] * aU_seq[3,2]) + (aB_mat[6,3] * aU_seq[3,3]) + (aB_mat[6,4] * aU_seq[3,4]) + (aB_mat[6,5] * aU_seq[3,5]) + (aB_mat[6,6] * aU_seq[3,6]));
aX_pred[3,7] := ((aA_mat[7,1] * aX_pred[2,1]) + (aA_mat[7,2] * aX_pred[2,2]) + (aA_mat[7,3] * aX_pred[2,3]) + (aA_mat[7,4] * aX_pred[2,4]) + (aA_mat[7,5] * aX_pred[2,5]) + (aA_mat[7,6] * aX_pred[2,6]) + (aA_mat[7,7] * aX_pred[2,7]) + (aA_mat[7,8] * aX_pred[2,8])) + ((aB_mat[7,1] * aU_seq[3,1]) + (aB_mat[7,2] * aU_seq[3,2]) + (aB_mat[7,3] * aU_seq[3,3]) + (aB_mat[7,4] * aU_seq[3,4]) + (aB_mat[7,5] * aU_seq[3,5]) + (aB_mat[7,6] * aU_seq[3,6]));
aX_pred[3,8] := ((aA_mat[8,1] * aX_pred[2,1]) + (aA_mat[8,2] * aX_pred[2,2]) + (aA_mat[8,3] * aX_pred[2,3]) + (aA_mat[8,4] * aX_pred[2,4]) + (aA_mat[8,5] * aX_pred[2,5]) + (aA_mat[8,6] * aX_pred[2,6]) + (aA_mat[8,7] * aX_pred[2,7]) + (aA_mat[8,8] * aX_pred[2,8])) + ((aB_mat[8,1] * aU_seq[3,1]) + (aB_mat[8,2] * aU_seq[3,2]) + (aB_mat[8,3] * aU_seq[3,3]) + (aB_mat[8,4] * aU_seq[3,4]) + (aB_mat[8,5] * aU_seq[3,5]) + (aB_mat[8,6] * aU_seq[3,6]));
(* Stage Cost Contribution at Step 3 *)
rMPC_StageCost := rMPC_StageCost + ((aQ_diag[1] * (aX_pred[3,1] - arX_ref[1]) * (aX_pred[3,1] - arX_ref[1])) + (aQ_diag[2] * (aX_pred[3,2] - arX_ref[2]) * (aX_pred[3,2] - arX_ref[2])) + (aQ_diag[3] * (aX_pred[3,3] - arX_ref[3]) * (aX_pred[3,3] - arX_ref[3])) + (aQ_diag[4] * (aX_pred[3,4] - arX_ref[4]) * (aX_pred[3,4] - arX_ref[4])) + (aQ_diag[5] * (aX_pred[3,5] - arX_ref[5]) * (aX_pred[3,5] - arX_ref[5])) + (aQ_diag[6] * (aX_pred[3,6] - arX_ref[6]) * (aX_pred[3,6] - arX_ref[6])) + (aQ_diag[7] * (aX_pred[3,7] - arX_ref[7]) * (aX_pred[3,7] - arX_ref[7])) + (aQ_diag[8] * (aX_pred[3,8] - arX_ref[8]) * (aX_pred[3,8] - arX_ref[8]))) + ((aR_diag[1] * (aU_seq[3,1] - arU_ref[1]) * (aU_seq[3,1] - arU_ref[1])) + (aR_diag[2] * (aU_seq[3,2] - arU_ref[2]) * (aU_seq[3,2] - arU_ref[2])) + (aR_diag[3] * (aU_seq[3,3] - arU_ref[3]) * (aU_seq[3,3] - arU_ref[3])) + (aR_diag[4] * (aU_seq[3,4] - arU_ref[4]) * (aU_seq[3,4] - arU_ref[4])) + (aR_diag[5] * (aU_seq[3,5] - arU_ref[5]) * (aU_seq[3,5] - arU_ref[5])) + (aR_diag[6] * (aU_seq[3,6] - arU_ref[6]) * (aU_seq[3,6] - arU_ref[6]))) + ((aR_delta_diag[1] * (aU_seq[3,1] - aU_seq[2,1]) * (aU_seq[3,1] - aU_seq[2,1])) + (aR_delta_diag[2] * (aU_seq[3,2] - aU_seq[2,2]) * (aU_seq[3,2] - aU_seq[2,2])) + (aR_delta_diag[3] * (aU_seq[3,3] - aU_seq[2,3]) * (aU_seq[3,3] - aU_seq[2,3])) + (aR_delta_diag[4] * (aU_seq[3,4] - aU_seq[2,4]) * (aU_seq[3,4] - aU_seq[2,4])) + (aR_delta_diag[5] * (aU_seq[3,5] - aU_seq[2,5]) * (aU_seq[3,5] - aU_seq[2,5])) + (aR_delta_diag[6] * (aU_seq[3,6] - aU_seq[2,6]) * (aU_seq[3,6] - aU_seq[2,6])));

(* Step k = 4 Forward State Propagation *)
aX_pred[4,1] := ((aA_mat[1,1] * aX_pred[3,1]) + (aA_mat[1,2] * aX_pred[3,2]) + (aA_mat[1,3] * aX_pred[3,3]) + (aA_mat[1,4] * aX_pred[3,4]) + (aA_mat[1,5] * aX_pred[3,5]) + (aA_mat[1,6] * aX_pred[3,6]) + (aA_mat[1,7] * aX_pred[3,7]) + (aA_mat[1,8] * aX_pred[3,8])) + ((aB_mat[1,1] * aU_seq[4,1]) + (aB_mat[1,2] * aU_seq[4,2]) + (aB_mat[1,3] * aU_seq[4,3]) + (aB_mat[1,4] * aU_seq[4,4]) + (aB_mat[1,5] * aU_seq[4,5]) + (aB_mat[1,6] * aU_seq[4,6]));
aX_pred[4,2] := ((aA_mat[2,1] * aX_pred[3,1]) + (aA_mat[2,2] * aX_pred[3,2]) + (aA_mat[2,3] * aX_pred[3,3]) + (aA_mat[2,4] * aX_pred[3,4]) + (aA_mat[2,5] * aX_pred[3,5]) + (aA_mat[2,6] * aX_pred[3,6]) + (aA_mat[2,7] * aX_pred[3,7]) + (aA_mat[2,8] * aX_pred[3,8])) + ((aB_mat[2,1] * aU_seq[4,1]) + (aB_mat[2,2] * aU_seq[4,2]) + (aB_mat[2,3] * aU_seq[4,3]) + (aB_mat[2,4] * aU_seq[4,4]) + (aB_mat[2,5] * aU_seq[4,5]) + (aB_mat[2,6] * aU_seq[4,6]));
aX_pred[4,3] := ((aA_mat[3,1] * aX_pred[3,1]) + (aA_mat[3,2] * aX_pred[3,2]) + (aA_mat[3,3] * aX_pred[3,3]) + (aA_mat[3,4] * aX_pred[3,4]) + (aA_mat[3,5] * aX_pred[3,5]) + (aA_mat[3,6] * aX_pred[3,6]) + (aA_mat[3,7] * aX_pred[3,7]) + (aA_mat[3,8] * aX_pred[3,8])) + ((aB_mat[3,1] * aU_seq[4,1]) + (aB_mat[3,2] * aU_seq[4,2]) + (aB_mat[3,3] * aU_seq[4,3]) + (aB_mat[3,4] * aU_seq[4,4]) + (aB_mat[3,5] * aU_seq[4,5]) + (aB_mat[3,6] * aU_seq[4,6]));
aX_pred[4,4] := ((aA_mat[4,1] * aX_pred[3,1]) + (aA_mat[4,2] * aX_pred[3,2]) + (aA_mat[4,3] * aX_pred[3,3]) + (aA_mat[4,4] * aX_pred[3,4]) + (aA_mat[4,5] * aX_pred[3,5]) + (aA_mat[4,6] * aX_pred[3,6]) + (aA_mat[4,7] * aX_pred[3,7]) + (aA_mat[4,8] * aX_pred[3,8])) + ((aB_mat[4,1] * aU_seq[4,1]) + (aB_mat[4,2] * aU_seq[4,2]) + (aB_mat[4,3] * aU_seq[4,3]) + (aB_mat[4,4] * aU_seq[4,4]) + (aB_mat[4,5] * aU_seq[4,5]) + (aB_mat[4,6] * aU_seq[4,6]));
aX_pred[4,5] := ((aA_mat[5,1] * aX_pred[3,1]) + (aA_mat[5,2] * aX_pred[3,2]) + (aA_mat[5,3] * aX_pred[3,3]) + (aA_mat[5,4] * aX_pred[3,4]) + (aA_mat[5,5] * aX_pred[3,5]) + (aA_mat[5,6] * aX_pred[3,6]) + (aA_mat[5,7] * aX_pred[3,7]) + (aA_mat[5,8] * aX_pred[3,8])) + ((aB_mat[5,1] * aU_seq[4,1]) + (aB_mat[5,2] * aU_seq[4,2]) + (aB_mat[5,3] * aU_seq[4,3]) + (aB_mat[5,4] * aU_seq[4,4]) + (aB_mat[5,5] * aU_seq[4,5]) + (aB_mat[5,6] * aU_seq[4,6]));
aX_pred[4,6] := ((aA_mat[6,1] * aX_pred[3,1]) + (aA_mat[6,2] * aX_pred[3,2]) + (aA_mat[6,3] * aX_pred[3,3]) + (aA_mat[6,4] * aX_pred[3,4]) + (aA_mat[6,5] * aX_pred[3,5]) + (aA_mat[6,6] * aX_pred[3,6]) + (aA_mat[6,7] * aX_pred[3,7]) + (aA_mat[6,8] * aX_pred[3,8])) + ((aB_mat[6,1] * aU_seq[4,1]) + (aB_mat[6,2] * aU_seq[4,2]) + (aB_mat[6,3] * aU_seq[4,3]) + (aB_mat[6,4] * aU_seq[4,4]) + (aB_mat[6,5] * aU_seq[4,5]) + (aB_mat[6,6] * aU_seq[4,6]));
aX_pred[4,7] := ((aA_mat[7,1] * aX_pred[3,1]) + (aA_mat[7,2] * aX_pred[3,2]) + (aA_mat[7,3] * aX_pred[3,3]) + (aA_mat[7,4] * aX_pred[3,4]) + (aA_mat[7,5] * aX_pred[3,5]) + (aA_mat[7,6] * aX_pred[3,6]) + (aA_mat[7,7] * aX_pred[3,7]) + (aA_mat[7,8] * aX_pred[3,8])) + ((aB_mat[7,1] * aU_seq[4,1]) + (aB_mat[7,2] * aU_seq[4,2]) + (aB_mat[7,3] * aU_seq[4,3]) + (aB_mat[7,4] * aU_seq[4,4]) + (aB_mat[7,5] * aU_seq[4,5]) + (aB_mat[7,6] * aU_seq[4,6]));
aX_pred[4,8] := ((aA_mat[8,1] * aX_pred[3,1]) + (aA_mat[8,2] * aX_pred[3,2]) + (aA_mat[8,3] * aX_pred[3,3]) + (aA_mat[8,4] * aX_pred[3,4]) + (aA_mat[8,5] * aX_pred[3,5]) + (aA_mat[8,6] * aX_pred[3,6]) + (aA_mat[8,7] * aX_pred[3,7]) + (aA_mat[8,8] * aX_pred[3,8])) + ((aB_mat[8,1] * aU_seq[4,1]) + (aB_mat[8,2] * aU_seq[4,2]) + (aB_mat[8,3] * aU_seq[4,3]) + (aB_mat[8,4] * aU_seq[4,4]) + (aB_mat[8,5] * aU_seq[4,5]) + (aB_mat[8,6] * aU_seq[4,6]));
(* Stage Cost Contribution at Step 4 *)
rMPC_StageCost := rMPC_StageCost + ((aQ_diag[1] * (aX_pred[4,1] - arX_ref[1]) * (aX_pred[4,1] - arX_ref[1])) + (aQ_diag[2] * (aX_pred[4,2] - arX_ref[2]) * (aX_pred[4,2] - arX_ref[2])) + (aQ_diag[3] * (aX_pred[4,3] - arX_ref[3]) * (aX_pred[4,3] - arX_ref[3])) + (aQ_diag[4] * (aX_pred[4,4] - arX_ref[4]) * (aX_pred[4,4] - arX_ref[4])) + (aQ_diag[5] * (aX_pred[4,5] - arX_ref[5]) * (aX_pred[4,5] - arX_ref[5])) + (aQ_diag[6] * (aX_pred[4,6] - arX_ref[6]) * (aX_pred[4,6] - arX_ref[6])) + (aQ_diag[7] * (aX_pred[4,7] - arX_ref[7]) * (aX_pred[4,7] - arX_ref[7])) + (aQ_diag[8] * (aX_pred[4,8] - arX_ref[8]) * (aX_pred[4,8] - arX_ref[8]))) + ((aR_diag[1] * (aU_seq[4,1] - arU_ref[1]) * (aU_seq[4,1] - arU_ref[1])) + (aR_diag[2] * (aU_seq[4,2] - arU_ref[2]) * (aU_seq[4,2] - arU_ref[2])) + (aR_diag[3] * (aU_seq[4,3] - arU_ref[3]) * (aU_seq[4,3] - arU_ref[3])) + (aR_diag[4] * (aU_seq[4,4] - arU_ref[4]) * (aU_seq[4,4] - arU_ref[4])) + (aR_diag[5] * (aU_seq[4,5] - arU_ref[5]) * (aU_seq[4,5] - arU_ref[5])) + (aR_diag[6] * (aU_seq[4,6] - arU_ref[6]) * (aU_seq[4,6] - arU_ref[6]))) + ((aR_delta_diag[1] * (aU_seq[4,1] - aU_seq[3,1]) * (aU_seq[4,1] - aU_seq[3,1])) + (aR_delta_diag[2] * (aU_seq[4,2] - aU_seq[3,2]) * (aU_seq[4,2] - aU_seq[3,2])) + (aR_delta_diag[3] * (aU_seq[4,3] - aU_seq[3,3]) * (aU_seq[4,3] - aU_seq[3,3])) + (aR_delta_diag[4] * (aU_seq[4,4] - aU_seq[3,4]) * (aU_seq[4,4] - aU_seq[3,4])) + (aR_delta_diag[5] * (aU_seq[4,5] - aU_seq[3,5]) * (aU_seq[4,5] - aU_seq[3,5])) + (aR_delta_diag[6] * (aU_seq[4,6] - aU_seq[3,6]) * (aU_seq[4,6] - aU_seq[3,6])));

(* Step k = 5 Forward State Propagation *)
aX_pred[5,1] := ((aA_mat[1,1] * aX_pred[4,1]) + (aA_mat[1,2] * aX_pred[4,2]) + (aA_mat[1,3] * aX_pred[4,3]) + (aA_mat[1,4] * aX_pred[4,4]) + (aA_mat[1,5] * aX_pred[4,5]) + (aA_mat[1,6] * aX_pred[4,6]) + (aA_mat[1,7] * aX_pred[4,7]) + (aA_mat[1,8] * aX_pred[4,8])) + ((aB_mat[1,1] * aU_seq[5,1]) + (aB_mat[1,2] * aU_seq[5,2]) + (aB_mat[1,3] * aU_seq[5,3]) + (aB_mat[1,4] * aU_seq[5,4]) + (aB_mat[1,5] * aU_seq[5,5]) + (aB_mat[1,6] * aU_seq[5,6]));
aX_pred[5,2] := ((aA_mat[2,1] * aX_pred[4,1]) + (aA_mat[2,2] * aX_pred[4,2]) + (aA_mat[2,3] * aX_pred[4,3]) + (aA_mat[2,4] * aX_pred[4,4]) + (aA_mat[2,5] * aX_pred[4,5]) + (aA_mat[2,6] * aX_pred[4,6]) + (aA_mat[2,7] * aX_pred[4,7]) + (aA_mat[2,8] * aX_pred[4,8])) + ((aB_mat[2,1] * aU_seq[5,1]) + (aB_mat[2,2] * aU_seq[5,2]) + (aB_mat[2,3] * aU_seq[5,3]) + (aB_mat[2,4] * aU_seq[5,4]) + (aB_mat[2,5] * aU_seq[5,5]) + (aB_mat[2,6] * aU_seq[5,6]));
aX_pred[5,3] := ((aA_mat[3,1] * aX_pred[4,1]) + (aA_mat[3,2] * aX_pred[4,2]) + (aA_mat[3,3] * aX_pred[4,3]) + (aA_mat[3,4] * aX_pred[4,4]) + (aA_mat[3,5] * aX_pred[4,5]) + (aA_mat[3,6] * aX_pred[4,6]) + (aA_mat[3,7] * aX_pred[4,7]) + (aA_mat[3,8] * aX_pred[4,8])) + ((aB_mat[3,1] * aU_seq[5,1]) + (aB_mat[3,2] * aU_seq[5,2]) + (aB_mat[3,3] * aU_seq[5,3]) + (aB_mat[3,4] * aU_seq[5,4]) + (aB_mat[3,5] * aU_seq[5,5]) + (aB_mat[3,6] * aU_seq[5,6]));
aX_pred[5,4] := ((aA_mat[4,1] * aX_pred[4,1]) + (aA_mat[4,2] * aX_pred[4,2]) + (aA_mat[4,3] * aX_pred[4,3]) + (aA_mat[4,4] * aX_pred[4,4]) + (aA_mat[4,5] * aX_pred[4,5]) + (aA_mat[4,6] * aX_pred[4,6]) + (aA_mat[4,7] * aX_pred[4,7]) + (aA_mat[4,8] * aX_pred[4,8])) + ((aB_mat[4,1] * aU_seq[5,1]) + (aB_mat[4,2] * aU_seq[5,2]) + (aB_mat[4,3] * aU_seq[5,3]) + (aB_mat[4,4] * aU_seq[5,4]) + (aB_mat[4,5] * aU_seq[5,5]) + (aB_mat[4,6] * aU_seq[5,6]));
aX_pred[5,5] := ((aA_mat[5,1] * aX_pred[4,1]) + (aA_mat[5,2] * aX_pred[4,2]) + (aA_mat[5,3] * aX_pred[4,3]) + (aA_mat[5,4] * aX_pred[4,4]) + (aA_mat[5,5] * aX_pred[4,5]) + (aA_mat[5,6] * aX_pred[4,6]) + (aA_mat[5,7] * aX_pred[4,7]) + (aA_mat[5,8] * aX_pred[4,8])) + ((aB_mat[5,1] * aU_seq[5,1]) + (aB_mat[5,2] * aU_seq[5,2]) + (aB_mat[5,3] * aU_seq[5,3]) + (aB_mat[5,4] * aU_seq[5,4]) + (aB_mat[5,5] * aU_seq[5,5]) + (aB_mat[5,6] * aU_seq[5,6]));
aX_pred[5,6] := ((aA_mat[6,1] * aX_pred[4,1]) + (aA_mat[6,2] * aX_pred[4,2]) + (aA_mat[6,3] * aX_pred[4,3]) + (aA_mat[6,4] * aX_pred[4,4]) + (aA_mat[6,5] * aX_pred[4,5]) + (aA_mat[6,6] * aX_pred[4,6]) + (aA_mat[6,7] * aX_pred[4,7]) + (aA_mat[6,8] * aX_pred[4,8])) + ((aB_mat[6,1] * aU_seq[5,1]) + (aB_mat[6,2] * aU_seq[5,2]) + (aB_mat[6,3] * aU_seq[5,3]) + (aB_mat[6,4] * aU_seq[5,4]) + (aB_mat[6,5] * aU_seq[5,5]) + (aB_mat[6,6] * aU_seq[5,6]));
aX_pred[5,7] := ((aA_mat[7,1] * aX_pred[4,1]) + (aA_mat[7,2] * aX_pred[4,2]) + (aA_mat[7,3] * aX_pred[4,3]) + (aA_mat[7,4] * aX_pred[4,4]) + (aA_mat[7,5] * aX_pred[4,5]) + (aA_mat[7,6] * aX_pred[4,6]) + (aA_mat[7,7] * aX_pred[4,7]) + (aA_mat[7,8] * aX_pred[4,8])) + ((aB_mat[7,1] * aU_seq[5,1]) + (aB_mat[7,2] * aU_seq[5,2]) + (aB_mat[7,3] * aU_seq[5,3]) + (aB_mat[7,4] * aU_seq[5,4]) + (aB_mat[7,5] * aU_seq[5,5]) + (aB_mat[7,6] * aU_seq[5,6]));
aX_pred[5,8] := ((aA_mat[8,1] * aX_pred[4,1]) + (aA_mat[8,2] * aX_pred[4,2]) + (aA_mat[8,3] * aX_pred[4,3]) + (aA_mat[8,4] * aX_pred[4,4]) + (aA_mat[8,5] * aX_pred[4,5]) + (aA_mat[8,6] * aX_pred[4,6]) + (aA_mat[8,7] * aX_pred[4,7]) + (aA_mat[8,8] * aX_pred[4,8])) + ((aB_mat[8,1] * aU_seq[5,1]) + (aB_mat[8,2] * aU_seq[5,2]) + (aB_mat[8,3] * aU_seq[5,3]) + (aB_mat[8,4] * aU_seq[5,4]) + (aB_mat[8,5] * aU_seq[5,5]) + (aB_mat[8,6] * aU_seq[5,6]));
(* Stage Cost Contribution at Step 5 *)
rMPC_StageCost := rMPC_StageCost + ((aQ_diag[1] * (aX_pred[5,1] - arX_ref[1]) * (aX_pred[5,1] - arX_ref[1])) + (aQ_diag[2] * (aX_pred[5,2] - arX_ref[2]) * (aX_pred[5,2] - arX_ref[2])) + (aQ_diag[3] * (aX_pred[5,3] - arX_ref[3]) * (aX_pred[5,3] - arX_ref[3])) + (aQ_diag[4] * (aX_pred[5,4] - arX_ref[4]) * (aX_pred[5,4] - arX_ref[4])) + (aQ_diag[5] * (aX_pred[5,5] - arX_ref[5]) * (aX_pred[5,5] - arX_ref[5])) + (aQ_diag[6] * (aX_pred[5,6] - arX_ref[6]) * (aX_pred[5,6] - arX_ref[6])) + (aQ_diag[7] * (aX_pred[5,7] - arX_ref[7]) * (aX_pred[5,7] - arX_ref[7])) + (aQ_diag[8] * (aX_pred[5,8] - arX_ref[8]) * (aX_pred[5,8] - arX_ref[8]))) + ((aR_diag[1] * (aU_seq[5,1] - arU_ref[1]) * (aU_seq[5,1] - arU_ref[1])) + (aR_diag[2] * (aU_seq[5,2] - arU_ref[2]) * (aU_seq[5,2] - arU_ref[2])) + (aR_diag[3] * (aU_seq[5,3] - arU_ref[3]) * (aU_seq[5,3] - arU_ref[3])) + (aR_diag[4] * (aU_seq[5,4] - arU_ref[4]) * (aU_seq[5,4] - arU_ref[4])) + (aR_diag[5] * (aU_seq[5,5] - arU_ref[5]) * (aU_seq[5,5] - arU_ref[5])) + (aR_diag[6] * (aU_seq[5,6] - arU_ref[6]) * (aU_seq[5,6] - arU_ref[6]))) + ((aR_delta_diag[1] * (aU_seq[5,1] - aU_seq[4,1]) * (aU_seq[5,1] - aU_seq[4,1])) + (aR_delta_diag[2] * (aU_seq[5,2] - aU_seq[4,2]) * (aU_seq[5,2] - aU_seq[4,2])) + (aR_delta_diag[3] * (aU_seq[5,3] - aU_seq[4,3]) * (aU_seq[5,3] - aU_seq[4,3])) + (aR_delta_diag[4] * (aU_seq[5,4] - aU_seq[4,4]) * (aU_seq[5,4] - aU_seq[4,4])) + (aR_delta_diag[5] * (aU_seq[5,5] - aU_seq[4,5]) * (aU_seq[5,5] - aU_seq[4,5])) + (aR_delta_diag[6] * (aU_seq[5,6] - aU_seq[4,6]) * (aU_seq[5,6] - aU_seq[4,6])));

(* Step k = 6 Forward State Propagation *)
aX_pred[6,1] := ((aA_mat[1,1] * aX_pred[5,1]) + (aA_mat[1,2] * aX_pred[5,2]) + (aA_mat[1,3] * aX_pred[5,3]) + (aA_mat[1,4] * aX_pred[5,4]) + (aA_mat[1,5] * aX_pred[5,5]) + (aA_mat[1,6] * aX_pred[5,6]) + (aA_mat[1,7] * aX_pred[5,7]) + (aA_mat[1,8] * aX_pred[5,8])) + ((aB_mat[1,1] * aU_seq[6,1]) + (aB_mat[1,2] * aU_seq[6,2]) + (aB_mat[1,3] * aU_seq[6,3]) + (aB_mat[1,4] * aU_seq[6,4]) + (aB_mat[1,5] * aU_seq[6,5]) + (aB_mat[1,6] * aU_seq[6,6]));
aX_pred[6,2] := ((aA_mat[2,1] * aX_pred[5,1]) + (aA_mat[2,2] * aX_pred[5,2]) + (aA_mat[2,3] * aX_pred[5,3]) + (aA_mat[2,4] * aX_pred[5,4]) + (aA_mat[2,5] * aX_pred[5,5]) + (aA_mat[2,6] * aX_pred[5,6]) + (aA_mat[2,7] * aX_pred[5,7]) + (aA_mat[2,8] * aX_pred[5,8])) + ((aB_mat[2,1] * aU_seq[6,1]) + (aB_mat[2,2] * aU_seq[6,2]) + (aB_mat[2,3] * aU_seq[6,3]) + (aB_mat[2,4] * aU_seq[6,4]) + (aB_mat[2,5] * aU_seq[6,5]) + (aB_mat[2,6] * aU_seq[6,6]));
aX_pred[6,3] := ((aA_mat[3,1] * aX_pred[5,1]) + (aA_mat[3,2] * aX_pred[5,2]) + (aA_mat[3,3] * aX_pred[5,3]) + (aA_mat[3,4] * aX_pred[5,4]) + (aA_mat[3,5] * aX_pred[5,5]) + (aA_mat[3,6] * aX_pred[5,6]) + (aA_mat[3,7] * aX_pred[5,7]) + (aA_mat[3,8] * aX_pred[5,8])) + ((aB_mat[3,1] * aU_seq[6,1]) + (aB_mat[3,2] * aU_seq[6,2]) + (aB_mat[3,3] * aU_seq[6,3]) + (aB_mat[3,4] * aU_seq[6,4]) + (aB_mat[3,5] * aU_seq[6,5]) + (aB_mat[3,6] * aU_seq[6,6]));
aX_pred[6,4] := ((aA_mat[4,1] * aX_pred[5,1]) + (aA_mat[4,2] * aX_pred[5,2]) + (aA_mat[4,3] * aX_pred[5,3]) + (aA_mat[4,4] * aX_pred[5,4]) + (aA_mat[4,5] * aX_pred[5,5]) + (aA_mat[4,6] * aX_pred[5,6]) + (aA_mat[4,7] * aX_pred[5,7]) + (aA_mat[4,8] * aX_pred[5,8])) + ((aB_mat[4,1] * aU_seq[6,1]) + (aB_mat[4,2] * aU_seq[6,2]) + (aB_mat[4,3] * aU_seq[6,3]) + (aB_mat[4,4] * aU_seq[6,4]) + (aB_mat[4,5] * aU_seq[6,5]) + (aB_mat[4,6] * aU_seq[6,6]));
aX_pred[6,5] := ((aA_mat[5,1] * aX_pred[5,1]) + (aA_mat[5,2] * aX_pred[5,2]) + (aA_mat[5,3] * aX_pred[5,3]) + (aA_mat[5,4] * aX_pred[5,4]) + (aA_mat[5,5] * aX_pred[5,5]) + (aA_mat[5,6] * aX_pred[5,6]) + (aA_mat[5,7] * aX_pred[5,7]) + (aA_mat[5,8] * aX_pred[5,8])) + ((aB_mat[5,1] * aU_seq[6,1]) + (aB_mat[5,2] * aU_seq[6,2]) + (aB_mat[5,3] * aU_seq[6,3]) + (aB_mat[5,4] * aU_seq[6,4]) + (aB_mat[5,5] * aU_seq[6,5]) + (aB_mat[5,6] * aU_seq[6,6]));
aX_pred[6,6] := ((aA_mat[6,1] * aX_pred[5,1]) + (aA_mat[6,2] * aX_pred[5,2]) + (aA_mat[6,3] * aX_pred[5,3]) + (aA_mat[6,4] * aX_pred[5,4]) + (aA_mat[6,5] * aX_pred[5,5]) + (aA_mat[6,6] * aX_pred[5,6]) + (aA_mat[6,7] * aX_pred[5,7]) + (aA_mat[6,8] * aX_pred[5,8])) + ((aB_mat[6,1] * aU_seq[6,1]) + (aB_mat[6,2] * aU_seq[6,2]) + (aB_mat[6,3] * aU_seq[6,3]) + (aB_mat[6,4] * aU_seq[6,4]) + (aB_mat[6,5] * aU_seq[6,5]) + (aB_mat[6,6] * aU_seq[6,6]));
aX_pred[6,7] := ((aA_mat[7,1] * aX_pred[5,1]) + (aA_mat[7,2] * aX_pred[5,2]) + (aA_mat[7,3] * aX_pred[5,3]) + (aA_mat[7,4] * aX_pred[5,4]) + (aA_mat[7,5] * aX_pred[5,5]) + (aA_mat[7,6] * aX_pred[5,6]) + (aA_mat[7,7] * aX_pred[5,7]) + (aA_mat[7,8] * aX_pred[5,8])) + ((aB_mat[7,1] * aU_seq[6,1]) + (aB_mat[7,2] * aU_seq[6,2]) + (aB_mat[7,3] * aU_seq[6,3]) + (aB_mat[7,4] * aU_seq[6,4]) + (aB_mat[7,5] * aU_seq[6,5]) + (aB_mat[7,6] * aU_seq[6,6]));
aX_pred[6,8] := ((aA_mat[8,1] * aX_pred[5,1]) + (aA_mat[8,2] * aX_pred[5,2]) + (aA_mat[8,3] * aX_pred[5,3]) + (aA_mat[8,4] * aX_pred[5,4]) + (aA_mat[8,5] * aX_pred[5,5]) + (aA_mat[8,6] * aX_pred[5,6]) + (aA_mat[8,7] * aX_pred[5,7]) + (aA_mat[8,8] * aX_pred[5,8])) + ((aB_mat[8,1] * aU_seq[6,1]) + (aB_mat[8,2] * aU_seq[6,2]) + (aB_mat[8,3] * aU_seq[6,3]) + (aB_mat[8,4] * aU_seq[6,4]) + (aB_mat[8,5] * aU_seq[6,5]) + (aB_mat[8,6] * aU_seq[6,6]));
(* Stage Cost Contribution at Step 6 *)
rMPC_StageCost := rMPC_StageCost + ((aQ_diag[1] * (aX_pred[6,1] - arX_ref[1]) * (aX_pred[6,1] - arX_ref[1])) + (aQ_diag[2] * (aX_pred[6,2] - arX_ref[2]) * (aX_pred[6,2] - arX_ref[2])) + (aQ_diag[3] * (aX_pred[6,3] - arX_ref[3]) * (aX_pred[6,3] - arX_ref[3])) + (aQ_diag[4] * (aX_pred[6,4] - arX_ref[4]) * (aX_pred[6,4] - arX_ref[4])) + (aQ_diag[5] * (aX_pred[6,5] - arX_ref[5]) * (aX_pred[6,5] - arX_ref[5])) + (aQ_diag[6] * (aX_pred[6,6] - arX_ref[6]) * (aX_pred[6,6] - arX_ref[6])) + (aQ_diag[7] * (aX_pred[6,7] - arX_ref[7]) * (aX_pred[6,7] - arX_ref[7])) + (aQ_diag[8] * (aX_pred[6,8] - arX_ref[8]) * (aX_pred[6,8] - arX_ref[8]))) + ((aR_diag[1] * (aU_seq[6,1] - arU_ref[1]) * (aU_seq[6,1] - arU_ref[1])) + (aR_diag[2] * (aU_seq[6,2] - arU_ref[2]) * (aU_seq[6,2] - arU_ref[2])) + (aR_diag[3] * (aU_seq[6,3] - arU_ref[3]) * (aU_seq[6,3] - arU_ref[3])) + (aR_diag[4] * (aU_seq[6,4] - arU_ref[4]) * (aU_seq[6,4] - arU_ref[4])) + (aR_diag[5] * (aU_seq[6,5] - arU_ref[5]) * (aU_seq[6,5] - arU_ref[5])) + (aR_diag[6] * (aU_seq[6,6] - arU_ref[6]) * (aU_seq[6,6] - arU_ref[6]))) + ((aR_delta_diag[1] * (aU_seq[6,1] - aU_seq[5,1]) * (aU_seq[6,1] - aU_seq[5,1])) + (aR_delta_diag[2] * (aU_seq[6,2] - aU_seq[5,2]) * (aU_seq[6,2] - aU_seq[5,2])) + (aR_delta_diag[3] * (aU_seq[6,3] - aU_seq[5,3]) * (aU_seq[6,3] - aU_seq[5,3])) + (aR_delta_diag[4] * (aU_seq[6,4] - aU_seq[5,4]) * (aU_seq[6,4] - aU_seq[5,4])) + (aR_delta_diag[5] * (aU_seq[6,5] - aU_seq[5,5]) * (aU_seq[6,5] - aU_seq[5,5])) + (aR_delta_diag[6] * (aU_seq[6,6] - aU_seq[5,6]) * (aU_seq[6,6] - aU_seq[5,6])));

(* Step k = 7 Forward State Propagation *)
aX_pred[7,1] := ((aA_mat[1,1] * aX_pred[6,1]) + (aA_mat[1,2] * aX_pred[6,2]) + (aA_mat[1,3] * aX_pred[6,3]) + (aA_mat[1,4] * aX_pred[6,4]) + (aA_mat[1,5] * aX_pred[6,5]) + (aA_mat[1,6] * aX_pred[6,6]) + (aA_mat[1,7] * aX_pred[6,7]) + (aA_mat[1,8] * aX_pred[6,8])) + ((aB_mat[1,1] * aU_seq[7,1]) + (aB_mat[1,2] * aU_seq[7,2]) + (aB_mat[1,3] * aU_seq[7,3]) + (aB_mat[1,4] * aU_seq[7,4]) + (aB_mat[1,5] * aU_seq[7,5]) + (aB_mat[1,6] * aU_seq[7,6]));
aX_pred[7,2] := ((aA_mat[2,1] * aX_pred[6,1]) + (aA_mat[2,2] * aX_pred[6,2]) + (aA_mat[2,3] * aX_pred[6,3]) + (aA_mat[2,4] * aX_pred[6,4]) + (aA_mat[2,5] * aX_pred[6,5]) + (aA_mat[2,6] * aX_pred[6,6]) + (aA_mat[2,7] * aX_pred[6,7]) + (aA_mat[2,8] * aX_pred[6,8])) + ((aB_mat[2,1] * aU_seq[7,1]) + (aB_mat[2,2] * aU_seq[7,2]) + (aB_mat[2,3] * aU_seq[7,3]) + (aB_mat[2,4] * aU_seq[7,4]) + (aB_mat[2,5] * aU_seq[7,5]) + (aB_mat[2,6] * aU_seq[7,6]));
aX_pred[7,3] := ((aA_mat[3,1] * aX_pred[6,1]) + (aA_mat[3,2] * aX_pred[6,2]) + (aA_mat[3,3] * aX_pred[6,3]) + (aA_mat[3,4] * aX_pred[6,4]) + (aA_mat[3,5] * aX_pred[6,5]) + (aA_mat[3,6] * aX_pred[6,6]) + (aA_mat[3,7] * aX_pred[6,7]) + (aA_mat[3,8] * aX_pred[6,8])) + ((aB_mat[3,1] * aU_seq[7,1]) + (aB_mat[3,2] * aU_seq[7,2]) + (aB_mat[3,3] * aU_seq[7,3]) + (aB_mat[3,4] * aU_seq[7,4]) + (aB_mat[3,5] * aU_seq[7,5]) + (aB_mat[3,6] * aU_seq[7,6]));
aX_pred[7,4] := ((aA_mat[4,1] * aX_pred[6,1]) + (aA_mat[4,2] * aX_pred[6,2]) + (aA_mat[4,3] * aX_pred[6,3]) + (aA_mat[4,4] * aX_pred[6,4]) + (aA_mat[4,5] * aX_pred[6,5]) + (aA_mat[4,6] * aX_pred[6,6]) + (aA_mat[4,7] * aX_pred[6,7]) + (aA_mat[4,8] * aX_pred[6,8])) + ((aB_mat[4,1] * aU_seq[7,1]) + (aB_mat[4,2] * aU_seq[7,2]) + (aB_mat[4,3] * aU_seq[7,3]) + (aB_mat[4,4] * aU_seq[7,4]) + (aB_mat[4,5] * aU_seq[7,5]) + (aB_mat[4,6] * aU_seq[7,6]));
aX_pred[7,5] := ((aA_mat[5,1] * aX_pred[6,1]) + (aA_mat[5,2] * aX_pred[6,2]) + (aA_mat[5,3] * aX_pred[6,3]) + (aA_mat[5,4] * aX_pred[6,4]) + (aA_mat[5,5] * aX_pred[6,5]) + (aA_mat[5,6] * aX_pred[6,6]) + (aA_mat[5,7] * aX_pred[6,7]) + (aA_mat[5,8] * aX_pred[6,8])) + ((aB_mat[5,1] * aU_seq[7,1]) + (aB_mat[5,2] * aU_seq[7,2]) + (aB_mat[5,3] * aU_seq[7,3]) + (aB_mat[5,4] * aU_seq[7,4]) + (aB_mat[5,5] * aU_seq[7,5]) + (aB_mat[5,6] * aU_seq[7,6]));
aX_pred[7,6] := ((aA_mat[6,1] * aX_pred[6,1]) + (aA_mat[6,2] * aX_pred[6,2]) + (aA_mat[6,3] * aX_pred[6,3]) + (aA_mat[6,4] * aX_pred[6,4]) + (aA_mat[6,5] * aX_pred[6,5]) + (aA_mat[6,6] * aX_pred[6,6]) + (aA_mat[6,7] * aX_pred[6,7]) + (aA_mat[6,8] * aX_pred[6,8])) + ((aB_mat[6,1] * aU_seq[7,1]) + (aB_mat[6,2] * aU_seq[7,2]) + (aB_mat[6,3] * aU_seq[7,3]) + (aB_mat[6,4] * aU_seq[7,4]) + (aB_mat[6,5] * aU_seq[7,5]) + (aB_mat[6,6] * aU_seq[7,6]));
aX_pred[7,7] := ((aA_mat[7,1] * aX_pred[6,1]) + (aA_mat[7,2] * aX_pred[6,2]) + (aA_mat[7,3] * aX_pred[6,3]) + (aA_mat[7,4] * aX_pred[6,4]) + (aA_mat[7,5] * aX_pred[6,5]) + (aA_mat[7,6] * aX_pred[6,6]) + (aA_mat[7,7] * aX_pred[6,7]) + (aA_mat[7,8] * aX_pred[6,8])) + ((aB_mat[7,1] * aU_seq[7,1]) + (aB_mat[7,2] * aU_seq[7,2]) + (aB_mat[7,3] * aU_seq[7,3]) + (aB_mat[7,4] * aU_seq[7,4]) + (aB_mat[7,5] * aU_seq[7,5]) + (aB_mat[7,6] * aU_seq[7,6]));
aX_pred[7,8] := ((aA_mat[8,1] * aX_pred[6,1]) + (aA_mat[8,2] * aX_pred[6,2]) + (aA_mat[8,3] * aX_pred[6,3]) + (aA_mat[8,4] * aX_pred[6,4]) + (aA_mat[8,5] * aX_pred[6,5]) + (aA_mat[8,6] * aX_pred[6,6]) + (aA_mat[8,7] * aX_pred[6,7]) + (aA_mat[8,8] * aX_pred[6,8])) + ((aB_mat[8,1] * aU_seq[7,1]) + (aB_mat[8,2] * aU_seq[7,2]) + (aB_mat[8,3] * aU_seq[7,3]) + (aB_mat[8,4] * aU_seq[7,4]) + (aB_mat[8,5] * aU_seq[7,5]) + (aB_mat[8,6] * aU_seq[7,6]));
(* Stage Cost Contribution at Step 7 *)
rMPC_StageCost := rMPC_StageCost + ((aQ_diag[1] * (aX_pred[7,1] - arX_ref[1]) * (aX_pred[7,1] - arX_ref[1])) + (aQ_diag[2] * (aX_pred[7,2] - arX_ref[2]) * (aX_pred[7,2] - arX_ref[2])) + (aQ_diag[3] * (aX_pred[7,3] - arX_ref[3]) * (aX_pred[7,3] - arX_ref[3])) + (aQ_diag[4] * (aX_pred[7,4] - arX_ref[4]) * (aX_pred[7,4] - arX_ref[4])) + (aQ_diag[5] * (aX_pred[7,5] - arX_ref[5]) * (aX_pred[7,5] - arX_ref[5])) + (aQ_diag[6] * (aX_pred[7,6] - arX_ref[6]) * (aX_pred[7,6] - arX_ref[6])) + (aQ_diag[7] * (aX_pred[7,7] - arX_ref[7]) * (aX_pred[7,7] - arX_ref[7])) + (aQ_diag[8] * (aX_pred[7,8] - arX_ref[8]) * (aX_pred[7,8] - arX_ref[8]))) + ((aR_diag[1] * (aU_seq[7,1] - arU_ref[1]) * (aU_seq[7,1] - arU_ref[1])) + (aR_diag[2] * (aU_seq[7,2] - arU_ref[2]) * (aU_seq[7,2] - arU_ref[2])) + (aR_diag[3] * (aU_seq[7,3] - arU_ref[3]) * (aU_seq[7,3] - arU_ref[3])) + (aR_diag[4] * (aU_seq[7,4] - arU_ref[4]) * (aU_seq[7,4] - arU_ref[4])) + (aR_diag[5] * (aU_seq[7,5] - arU_ref[5]) * (aU_seq[7,5] - arU_ref[5])) + (aR_diag[6] * (aU_seq[7,6] - arU_ref[6]) * (aU_seq[7,6] - arU_ref[6]))) + ((aR_delta_diag[1] * (aU_seq[7,1] - aU_seq[6,1]) * (aU_seq[7,1] - aU_seq[6,1])) + (aR_delta_diag[2] * (aU_seq[7,2] - aU_seq[6,2]) * (aU_seq[7,2] - aU_seq[6,2])) + (aR_delta_diag[3] * (aU_seq[7,3] - aU_seq[6,3]) * (aU_seq[7,3] - aU_seq[6,3])) + (aR_delta_diag[4] * (aU_seq[7,4] - aU_seq[6,4]) * (aU_seq[7,4] - aU_seq[6,4])) + (aR_delta_diag[5] * (aU_seq[7,5] - aU_seq[6,5]) * (aU_seq[7,5] - aU_seq[6,5])) + (aR_delta_diag[6] * (aU_seq[7,6] - aU_seq[6,6]) * (aU_seq[7,6] - aU_seq[6,6])));

(* Step k = 8 Forward State Propagation *)
aX_pred[8,1] := ((aA_mat[1,1] * aX_pred[7,1]) + (aA_mat[1,2] * aX_pred[7,2]) + (aA_mat[1,3] * aX_pred[7,3]) + (aA_mat[1,4] * aX_pred[7,4]) + (aA_mat[1,5] * aX_pred[7,5]) + (aA_mat[1,6] * aX_pred[7,6]) + (aA_mat[1,7] * aX_pred[7,7]) + (aA_mat[1,8] * aX_pred[7,8])) + ((aB_mat[1,1] * aU_seq[8,1]) + (aB_mat[1,2] * aU_seq[8,2]) + (aB_mat[1,3] * aU_seq[8,3]) + (aB_mat[1,4] * aU_seq[8,4]) + (aB_mat[1,5] * aU_seq[8,5]) + (aB_mat[1,6] * aU_seq[8,6]));
aX_pred[8,2] := ((aA_mat[2,1] * aX_pred[7,1]) + (aA_mat[2,2] * aX_pred[7,2]) + (aA_mat[2,3] * aX_pred[7,3]) + (aA_mat[2,4] * aX_pred[7,4]) + (aA_mat[2,5] * aX_pred[7,5]) + (aA_mat[2,6] * aX_pred[7,6]) + (aA_mat[2,7] * aX_pred[7,7]) + (aA_mat[2,8] * aX_pred[7,8])) + ((aB_mat[2,1] * aU_seq[8,1]) + (aB_mat[2,2] * aU_seq[8,2]) + (aB_mat[2,3] * aU_seq[8,3]) + (aB_mat[2,4] * aU_seq[8,4]) + (aB_mat[2,5] * aU_seq[8,5]) + (aB_mat[2,6] * aU_seq[8,6]));
aX_pred[8,3] := ((aA_mat[3,1] * aX_pred[7,1]) + (aA_mat[3,2] * aX_pred[7,2]) + (aA_mat[3,3] * aX_pred[7,3]) + (aA_mat[3,4] * aX_pred[7,4]) + (aA_mat[3,5] * aX_pred[7,5]) + (aA_mat[3,6] * aX_pred[7,6]) + (aA_mat[3,7] * aX_pred[7,7]) + (aA_mat[3,8] * aX_pred[7,8])) + ((aB_mat[3,1] * aU_seq[8,1]) + (aB_mat[3,2] * aU_seq[8,2]) + (aB_mat[3,3] * aU_seq[8,3]) + (aB_mat[3,4] * aU_seq[8,4]) + (aB_mat[3,5] * aU_seq[8,5]) + (aB_mat[3,6] * aU_seq[8,6]));
aX_pred[8,4] := ((aA_mat[4,1] * aX_pred[7,1]) + (aA_mat[4,2] * aX_pred[7,2]) + (aA_mat[4,3] * aX_pred[7,3]) + (aA_mat[4,4] * aX_pred[7,4]) + (aA_mat[4,5] * aX_pred[7,5]) + (aA_mat[4,6] * aX_pred[7,6]) + (aA_mat[4,7] * aX_pred[7,7]) + (aA_mat[4,8] * aX_pred[7,8])) + ((aB_mat[4,1] * aU_seq[8,1]) + (aB_mat[4,2] * aU_seq[8,2]) + (aB_mat[4,3] * aU_seq[8,3]) + (aB_mat[4,4] * aU_seq[8,4]) + (aB_mat[4,5] * aU_seq[8,5]) + (aB_mat[4,6] * aU_seq[8,6]));
aX_pred[8,5] := ((aA_mat[5,1] * aX_pred[7,1]) + (aA_mat[5,2] * aX_pred[7,2]) + (aA_mat[5,3] * aX_pred[7,3]) + (aA_mat[5,4] * aX_pred[7,4]) + (aA_mat[5,5] * aX_pred[7,5]) + (aA_mat[5,6] * aX_pred[7,6]) + (aA_mat[5,7] * aX_pred[7,7]) + (aA_mat[5,8] * aX_pred[7,8])) + ((aB_mat[5,1] * aU_seq[8,1]) + (aB_mat[5,2] * aU_seq[8,2]) + (aB_mat[5,3] * aU_seq[8,3]) + (aB_mat[5,4] * aU_seq[8,4]) + (aB_mat[5,5] * aU_seq[8,5]) + (aB_mat[5,6] * aU_seq[8,6]));
aX_pred[8,6] := ((aA_mat[6,1] * aX_pred[7,1]) + (aA_mat[6,2] * aX_pred[7,2]) + (aA_mat[6,3] * aX_pred[7,3]) + (aA_mat[6,4] * aX_pred[7,4]) + (aA_mat[6,5] * aX_pred[7,5]) + (aA_mat[6,6] * aX_pred[7,6]) + (aA_mat[6,7] * aX_pred[7,7]) + (aA_mat[6,8] * aX_pred[7,8])) + ((aB_mat[6,1] * aU_seq[8,1]) + (aB_mat[6,2] * aU_seq[8,2]) + (aB_mat[6,3] * aU_seq[8,3]) + (aB_mat[6,4] * aU_seq[8,4]) + (aB_mat[6,5] * aU_seq[8,5]) + (aB_mat[6,6] * aU_seq[8,6]));
aX_pred[8,7] := ((aA_mat[7,1] * aX_pred[7,1]) + (aA_mat[7,2] * aX_pred[7,2]) + (aA_mat[7,3] * aX_pred[7,3]) + (aA_mat[7,4] * aX_pred[7,4]) + (aA_mat[7,5] * aX_pred[7,5]) + (aA_mat[7,6] * aX_pred[7,6]) + (aA_mat[7,7] * aX_pred[7,7]) + (aA_mat[7,8] * aX_pred[7,8])) + ((aB_mat[7,1] * aU_seq[8,1]) + (aB_mat[7,2] * aU_seq[8,2]) + (aB_mat[7,3] * aU_seq[8,3]) + (aB_mat[7,4] * aU_seq[8,4]) + (aB_mat[7,5] * aU_seq[8,5]) + (aB_mat[7,6] * aU_seq[8,6]));
aX_pred[8,8] := ((aA_mat[8,1] * aX_pred[7,1]) + (aA_mat[8,2] * aX_pred[7,2]) + (aA_mat[8,3] * aX_pred[7,3]) + (aA_mat[8,4] * aX_pred[7,4]) + (aA_mat[8,5] * aX_pred[7,5]) + (aA_mat[8,6] * aX_pred[7,6]) + (aA_mat[8,7] * aX_pred[7,7]) + (aA_mat[8,8] * aX_pred[7,8])) + ((aB_mat[8,1] * aU_seq[8,1]) + (aB_mat[8,2] * aU_seq[8,2]) + (aB_mat[8,3] * aU_seq[8,3]) + (aB_mat[8,4] * aU_seq[8,4]) + (aB_mat[8,5] * aU_seq[8,5]) + (aB_mat[8,6] * aU_seq[8,6]));
(* Stage Cost Contribution at Step 8 *)
rMPC_StageCost := rMPC_StageCost + ((aQ_diag[1] * (aX_pred[8,1] - arX_ref[1]) * (aX_pred[8,1] - arX_ref[1])) + (aQ_diag[2] * (aX_pred[8,2] - arX_ref[2]) * (aX_pred[8,2] - arX_ref[2])) + (aQ_diag[3] * (aX_pred[8,3] - arX_ref[3]) * (aX_pred[8,3] - arX_ref[3])) + (aQ_diag[4] * (aX_pred[8,4] - arX_ref[4]) * (aX_pred[8,4] - arX_ref[4])) + (aQ_diag[5] * (aX_pred[8,5] - arX_ref[5]) * (aX_pred[8,5] - arX_ref[5])) + (aQ_diag[6] * (aX_pred[8,6] - arX_ref[6]) * (aX_pred[8,6] - arX_ref[6])) + (aQ_diag[7] * (aX_pred[8,7] - arX_ref[7]) * (aX_pred[8,7] - arX_ref[7])) + (aQ_diag[8] * (aX_pred[8,8] - arX_ref[8]) * (aX_pred[8,8] - arX_ref[8]))) + ((aR_diag[1] * (aU_seq[8,1] - arU_ref[1]) * (aU_seq[8,1] - arU_ref[1])) + (aR_diag[2] * (aU_seq[8,2] - arU_ref[2]) * (aU_seq[8,2] - arU_ref[2])) + (aR_diag[3] * (aU_seq[8,3] - arU_ref[3]) * (aU_seq[8,3] - arU_ref[3])) + (aR_diag[4] * (aU_seq[8,4] - arU_ref[4]) * (aU_seq[8,4] - arU_ref[4])) + (aR_diag[5] * (aU_seq[8,5] - arU_ref[5]) * (aU_seq[8,5] - arU_ref[5])) + (aR_diag[6] * (aU_seq[8,6] - arU_ref[6]) * (aU_seq[8,6] - arU_ref[6]))) + ((aR_delta_diag[1] * (aU_seq[8,1] - aU_seq[7,1]) * (aU_seq[8,1] - aU_seq[7,1])) + (aR_delta_diag[2] * (aU_seq[8,2] - aU_seq[7,2]) * (aU_seq[8,2] - aU_seq[7,2])) + (aR_delta_diag[3] * (aU_seq[8,3] - aU_seq[7,3]) * (aU_seq[8,3] - aU_seq[7,3])) + (aR_delta_diag[4] * (aU_seq[8,4] - aU_seq[7,4]) * (aU_seq[8,4] - aU_seq[7,4])) + (aR_delta_diag[5] * (aU_seq[8,5] - aU_seq[7,5]) * (aU_seq[8,5] - aU_seq[7,5])) + (aR_delta_diag[6] * (aU_seq[8,6] - aU_seq[7,6]) * (aU_seq[8,6] - aU_seq[7,6])));

(* Terminal Penalty at Horizon Step N=8 *)
rMPC_TerminalCost := (aP_term_diag[1] * (aX_pred[8,1] - arX_ref[1]) * (aX_pred[8,1] - arX_ref[1])) + (aP_term_diag[2] * (aX_pred[8,2] - arX_ref[2]) * (aX_pred[8,2] - arX_ref[2])) + (aP_term_diag[3] * (aX_pred[8,3] - arX_ref[3]) * (aX_pred[8,3] - arX_ref[3])) + (aP_term_diag[4] * (aX_pred[8,4] - arX_ref[4]) * (aX_pred[8,4] - arX_ref[4])) + (aP_term_diag[5] * (aX_pred[8,5] - arX_ref[5]) * (aX_pred[8,5] - arX_ref[5])) + (aP_term_diag[6] * (aX_pred[8,6] - arX_ref[6]) * (aX_pred[8,6] - arX_ref[6])) + (aP_term_diag[7] * (aX_pred[8,7] - arX_ref[7]) * (aX_pred[8,7] - arX_ref[7])) + (aP_term_diag[8] * (aX_pred[8,8] - arX_ref[8]) * (aX_pred[8,8] - arX_ref[8]));
rMPC_ObjectiveCost := (0.5 * rMPC_StageCost) + (0.5 * rMPC_TerminalCost);

(* --- 3.3 First Control Action Extraction & Physical Actuation Mapping --- *)
arU_curr[1] := aU_seq[1,1];
arU_curr[2] := aU_seq[1,2];
arU_curr[3] := aU_seq[1,3];
arU_curr[4] := aU_seq[1,4];
arU_curr[5] := aU_seq[1,5];
arU_curr[6] := aU_seq[1,6];

(* Map MPC Optimal Inputs to Physical System Actuators *)
(* u[1]: Robot Tool Normal Z-Velocity Correction -> Integrate into DeltaZ Offset *)
IF bOut_FT_ContactEstablished AND (iState_PackML = cPACKML_EXECUTE) THEN
    rOut_Robot_DeltaZ_mm := rOut_Robot_DeltaZ_mm + (arU_curr[1] * rDt_s);
    rOut_Robot_DeltaZ_mm := MAX(-10.0, MIN(10.0, rOut_Robot_DeltaZ_mm));
ELSE
    rOut_Robot_DeltaZ_mm := 0.0;
END_IF;

(* u[2]: Robot Lateral Seam Tracking Offset DeltaY *)
rOut_Robot_DeltaY_mm := MAX(-4.0, MIN(4.0, arU_curr[2]));

(* u[3]: Robot Tool Pitch / Tilt Correction *)
rOut_Robot_DeltaPitch_deg := MAX(-5.0, MIN(5.0, arU_curr[3]));

(* u[4]: Robot TCP Feedrate Override [%] *)
rOut_Robot_FeedOverride_Pct := MAX(10.0, MIN(110.0, arU_curr[4]));

(* u[5]: Polyurethane Mastic Gear Pump Speed Command [rpm] *)
IF (iState_PackML = cPACKML_EXECUTE) AND bOut_Hem_Pass1_PreHemActive AND NOT bIn_DryRunMode THEN
    rOut_Mastic_PumpRPM_SP := MAX(0.0, MIN(220.0, arU_curr[5]));
ELSE
    rOut_Mastic_PumpRPM_SP := 0.0;
END_IF;

(* u[6]: Anvil Hydraulic Fixture Clamping Pressure Setpoint [bar] *)
rTmp_A := MAX(50.0, MIN(250.0, arU_curr[6]));
bOut_Anvil_ClampCloseCmd := (iState_PackML = cPACKML_EXECUTE) OR (iState_PackML = cPACKML_STARTING);

(* Store u_curr into u_prev for Next Scan Cycle *)
arU_prev[1] := arU_curr[1];
arU_prev[2] := arU_curr[2];
arU_prev[3] := arU_curr[3];
arU_prev[4] := arU_curr[4];
arU_prev[5] := arU_curr[5];
arU_prev[6] := arU_curr[6];

(* Track Force Tracking Deviation Error *)
rOut_FT_ForceTrackingError_N := arX_ref[1] - rOut_FT_ActiveNormalForce_N;
bOut_Robot_PathCorrectionValid := (rIn_Laser_OpticalConfidence_Pct > 70.0) AND NOT bIn_Laser_TargetTrackLost;

(* ============================================================================ *)
(* PHASE 4: 17-STATE DETERMINISTIC PACKML FSM & ROLLER HEMMING SEQUENCER         *)
(* ============================================================================ *)
(* Step 4.0: PackML State Dwell Timer & State Transition Detection *)
IF iState_PackML <> iPrevState_PackML THEN
    rPackML_DwellTimer_s := 0.0;
    bStateFirstScan := TRUE;
    iPrevState_PackML := iState_PackML;
ELSE
    rPackML_DwellTimer_s := rPackML_DwellTimer_s + rDt_s;
    bStateFirstScan := FALSE;
END_IF;
iOut_PackML_State := iState_PackML;
iOut_PackML_PrevState := iPrevState_PackML;
rOut_PackML_StateDwell_s := rPackML_DwellTimer_s;

(* Step 4.1: Global Priority Overrides (Safety Trip & Emergency Abort) *)
IF bSIF_MasterSafetyTripLatch OR bOut_Alarm_CriticalTrip THEN
    IF (iState_PackML <> cPACKML_ABORTING) AND (iState_PackML <> cPACKML_ABORTED) THEN
        iState_PackML := cPACKML_ABORTING;
        rPackML_DwellTimer_s := 0.0;
    END_IF;
END_IF;

(* Step 4.2: 17-State ISA-TR88.00.02 / PackML Deterministic State Engine *)
CASE iState_PackML OF
    cPACKML_UNDEFINED:
        (* Reset all actuator commands *)
        rOut_Robot_DeltaX_mm := 0.0;
        rOut_Robot_DeltaY_mm := 0.0;
        rOut_Robot_DeltaZ_mm := 0.0;
        rOut_Robot_DeltaRoll_deg := 0.0;
        rOut_Robot_DeltaPitch_deg := 0.0;
        rOut_Robot_DeltaYaw_deg := 0.0;
        rOut_Robot_FeedOverride_Pct := 0.0;
        rOut_Mastic_PumpRPM_SP := 0.0;
        bOut_Mastic_SnuffValveCmd := FALSE;
        bOut_Anvil_ClampCloseCmd := FALSE;
        bOut_Anvil_ClampOpenCmd := TRUE;
        bOut_Anvil_VacuumHoldDownCmd := FALSE;
        bOut_Anvil_PartEjectorCmd := FALSE;
        bOut_Hem_Pass1_PreHemActive := FALSE;
        bOut_Hem_Pass2_InterHemActive := FALSE;
        bOut_Hem_Pass3_FinalHemActive := FALSE;
        bOut_Hem_InspectionActive := FALSE;
        bOut_Hem_CycleCompleted := FALSE;
        IF bIn_SystemEnable AND NOT bSIF_MasterSafetyTripLatch THEN
            iState_PackML := cPACKML_STOPPED;
        END_IF;

    cPACKML_STOPPED:
        rOut_Robot_FeedOverride_Pct := 0.0;
        rOut_Mastic_PumpRPM_SP := 0.0;
        bOut_Mastic_SnuffValveCmd := FALSE;
        bOut_PackML_StateComplete := TRUE;
        IF bIn_SystemEnable AND bIn_AlarmReset AND NOT bSIF_MasterSafetyTripLatch THEN
            iState_PackML := cPACKML_RESETTING;
        END_IF;

    cPACKML_RESETTING:
        (* Perform transducer re-zeroing, verify clamps opened, check safety *)
        bOut_Anvil_ClampCloseCmd := FALSE;
        bOut_Anvil_ClampOpenCmd := TRUE;
        bOut_Anvil_VacuumHoldDownCmd := FALSE;
        bOut_Anvil_PartEjectorCmd := FALSE;
        rOut_Robot_DeltaZ_mm := 0.0;
        rOut_Robot_DeltaY_mm := 0.0;
        bOut_PackML_StateComplete := (rPackML_DwellTimer_s >= 1.5) AND bIn_Anvil_ClampsFullyOpened;
        IF bOut_PackML_StateComplete THEN
            iState_PackML := cPACKML_IDLE;
        END_IF;

    cPACKML_IDLE:
        (* Waiting for Part Loading and Operator Cycle Start *)
        rOut_Robot_FeedOverride_Pct := 0.0;
        rOut_Mastic_PumpRPM_SP := 0.0;
        bOut_Mastic_SnuffValveCmd := FALSE;
        bOut_Hem_CycleCompleted := FALSE;
        bOut_PackML_StateComplete := TRUE;
        IF bIn_CycleStartReq AND bIn_SystemEnable AND NOT bSIF_MasterSafetyTripLatch THEN
            iState_PackML := cPACKML_STARTING;
        END_IF;

    cPACKML_STARTING:
        (* Prepare Fixture & Pre-heat Extruder *)
        bOut_Mastic_HeaterEnable := TRUE;
        bOut_PackML_StateComplete := (rPackML_DwellTimer_s >= 0.8);
        IF bOut_PackML_StateComplete THEN
            iState_PackML := cPACKML_EXECUTE;
            iSubState_Hem := 10; (* Start at Part Clamping *)
            rCycleTimer_s := 0.0;
        END_IF;

    cPACKML_EXECUTE:
        (* Active Multi-Pass Roller Hemming Execution Engine *)
        IF bIn_CycleStopReq THEN
            iState_PackML := cPACKML_STOPPING;
        ELSIF bIn_Laser_TargetTrackLost AND (iSubState_Hem >= 20) AND (iSubState_Hem <= 40) THEN
            iState_PackML := cPACKML_HOLDING;
        END_IF;

        (* Sub-State Dwell Timer Accumulation *)
        IF iSubState_Hem <> iPrevSubState_Hem THEN
            rSubStateDwellTimer_s := 0.0;
            bSubStateFirstScan := TRUE;
            iPrevSubState_Hem := iSubState_Hem;
        ELSE
            rSubStateDwellTimer_s := rSubStateDwellTimer_s + rDt_s;
            bSubStateFirstScan := FALSE;
        END_IF;
        iOut_PackML_SubState := iSubState_Hem;

        (* --- EXECUTE SUB-STATE SEQUENCER --- *)
        CASE iSubState_Hem OF
            10: (* SUB_PART_CLAMP_AND_ALIGN *)
                (* Step 10.1: Check Part Seating on Anvil Datum Pins *)
                rOut_Robot_FeedOverride_Pct := 0.0;
                bOut_Hem_Pass1_PreHemActive := FALSE;
                bOut_Hem_Pass2_InterHemActive := FALSE;
                bOut_Hem_Pass3_FinalHemActive := FALSE;
                bOut_Hem_InspectionActive := FALSE;
                bOut_Anvil_VacuumHoldDownCmd := TRUE;
                bOut_Anvil_ClampCloseCmd := TRUE;
                bOut_Anvil_ClampOpenCmd := FALSE;
                bOut_Anvil_PartEjectorCmd := FALSE;
                (* Verify 4 Datum Proximity Switches and Vacuum Retention Level *)
                IF bIn_Anvil_PartPresent_Datum1 AND bIn_Anvil_PartPresent_Datum2 AND
                   bIn_Anvil_PartPresent_Datum3 AND bIn_Anvil_PartPresent_Datum4 AND
                   (arTMR_Voted[7] >= 80.0) AND (rIn_Anvil_VacuumHoldDown_mbar <= -650.0) AND
                   (rSubStateDwellTimer_s >= 1.0) THEN
                    iSubState_Hem := 20; (* Advance to Pass 1 Pre-Hem *)
                END_IF;

            20: (* SUB_PASS1_PREHEM_30DEG *)
                (* Step 20.1: Execute 30-deg Pre-Hem Flange Roll with Mastic Extrusion *)
                bOut_Hem_Pass1_PreHemActive := TRUE;
                bOut_Hem_Pass2_InterHemActive := FALSE;
                bOut_Hem_Pass3_FinalHemActive := FALSE;
                bOut_Hem_InspectionActive := FALSE;
                (* Synchronize Feedrate with Corner Geometries *)
                IF bIn_Robot_PathAtCorner THEN
                    rOut_Robot_FeedOverride_Pct := 35.0;
                ELSE
                    rOut_Robot_FeedOverride_Pct := 100.0;
                END_IF;
                (* Completion Trigger: Robot Path Progress reaches 100% *)
                IF (rIn_Robot_PathProgress_Pct >= 99.5) AND (rSubStateDwellTimer_s >= 8.0) THEN
                    bOut_Hem_Pass1_PreHemActive := FALSE;
                    bOut_Mastic_SnuffValveCmd := FALSE;
                    rOut_Mastic_PumpRPM_SP := 0.0;
                    iSubState_Hem := 30; (* Advance to Pass 2 Intermediate Hem *)
                END_IF;

            30: (* SUB_PASS2_INTERHEM_60DEG *)
                (* Step 30.1: Execute 60-deg Intermediate Flange Roll *)
                bOut_Hem_Pass1_PreHemActive := FALSE;
                bOut_Hem_Pass2_InterHemActive := TRUE;
                bOut_Hem_Pass3_FinalHemActive := FALSE;
                bOut_Hem_InspectionActive := FALSE;
                bOut_Mastic_SnuffValveCmd := FALSE;
                rOut_Mastic_PumpRPM_SP := 0.0;
                IF bIn_Robot_PathAtCorner THEN
                    rOut_Robot_FeedOverride_Pct := 40.0;
                ELSE
                    rOut_Robot_FeedOverride_Pct := 100.0;
                END_IF;
                (* Completion Trigger: Robot Path Progress reaches 100% *)
                IF (rIn_Robot_PathProgress_Pct >= 99.5) AND (rSubStateDwellTimer_s >= 8.0) THEN
                    bOut_Hem_Pass2_InterHemActive := FALSE;
                    iSubState_Hem := 40; (* Advance to Pass 3 Final Flat Hem *)
                END_IF;

            40: (* SUB_PASS3_FINALHEM_FLAT *)
                (* Step 40.1: Execute Flat High-Compaction Hemming Pass *)
                bOut_Hem_Pass1_PreHemActive := FALSE;
                bOut_Hem_Pass2_InterHemActive := FALSE;
                bOut_Hem_Pass3_FinalHemActive := TRUE;
                bOut_Hem_InspectionActive := FALSE;
                IF bIn_Robot_PathAtCorner THEN
                    rOut_Robot_FeedOverride_Pct := 45.0;
                ELSE
                    rOut_Robot_FeedOverride_Pct := 100.0;
                END_IF;
                (* Completion Trigger: Robot Path Progress reaches 100% *)
                IF (rIn_Robot_PathProgress_Pct >= 99.5) AND (rSubStateDwellTimer_s >= 8.0) THEN
                    bOut_Hem_Pass3_FinalHemActive := FALSE;
                    rOut_Robot_DeltaZ_mm := 0.0;
                    iSubState_Hem := 50; (* Advance to Laser Quality Profilometry *)
                END_IF;

            50: (* SUB_QUALITY_LASER_INSPECTION *)
                (* Step 50.1: Circumferential Laser Profilometer Quality Verification *)
                bOut_Hem_Pass1_PreHemActive := FALSE;
                bOut_Hem_Pass2_InterHemActive := FALSE;
                bOut_Hem_Pass3_FinalHemActive := FALSE;
                bOut_Hem_InspectionActive := TRUE;
                rOut_Robot_FeedOverride_Pct := 60.0;
                (* Compute Final Quality Metrics *)
                rOut_Quality_FinalThickness_mm := (2.0 * rMat_OuterSkinThick_mm) + rMat_InnerPanelThick_mm + MAX(0.05, MIN(0.40, arTMR_Voted[3]));
                rOut_Quality_HemFlushness_mm := (arTMR_Voted[4] - 12.0) * 0.10;
                rOut_Quality_EdgeRollIn_mm := MAX(0.0, (arTMR_Voted[2] * 0.0008));
                rOut_Quality_FlangeCreaseRad_mm := arX_hat[4];
                (* Quality Tolerance Gate *)
                IF (rOut_Quality_FinalThickness_mm >= rSPC_ThicknessLSL_mm) AND
                   (rOut_Quality_FinalThickness_mm <= rSPC_ThicknessUSL_mm) AND
                   (rOut_Quality_HemFlushness_mm >= rSPC_FlushnessLSL_mm) AND
                   (rOut_Quality_HemFlushness_mm <= rSPC_FlushnessUSL_mm) THEN
                    bOut_Quality_PartPass := TRUE;
                    bOut_Quality_PartRework := FALSE;
                    bOut_Quality_PartScrap := FALSE;
                ELSIF (rOut_Quality_FinalThickness_mm > (rSPC_ThicknessUSL_mm + 0.30)) OR
                      (rOut_Quality_FinalThickness_mm < (rSPC_ThicknessLSL_mm - 0.25)) THEN
                    bOut_Quality_PartPass := FALSE;
                    bOut_Quality_PartRework := FALSE;
                    bOut_Quality_PartScrap := TRUE;
                ELSE
                    bOut_Quality_PartPass := FALSE;
                    bOut_Quality_PartRework := TRUE;
                    bOut_Quality_PartScrap := FALSE;
                END_IF;
                IF rSubStateDwellTimer_s >= 3.0 THEN
                    iSubState_Hem := 60; (* Advance to Part Unclamp & Eject *)
                END_IF;

            60: (* SUB_PART_UNCLAMP_EJECT *)
                (* Step 60.1: Disengage Vacuum, Open Clamps, Raise Ejector Pins *)
                bOut_Hem_InspectionActive := FALSE;
                rOut_Robot_FeedOverride_Pct := 0.0;
                bOut_Anvil_VacuumHoldDownCmd := FALSE;
                bOut_Anvil_ClampCloseCmd := FALSE;
                bOut_Anvil_ClampOpenCmd := TRUE;
                IF (rSubStateDwellTimer_s >= 0.8) AND bIn_Anvil_ClampsFullyOpened THEN
                    bOut_Anvil_PartEjectorCmd := TRUE;
                    IF rSubStateDwellTimer_s >= 1.5 THEN
                        iOut_Hem_ProcessedDoorCount := iOut_Hem_ProcessedDoorCount + 1;
                        rOut_Hem_CycleTime_s := rCycleTimer_s;
                        bOut_Hem_CycleCompleted := TRUE;
                        iState_PackML := cPACKML_COMPLETING;
                    END_IF;
                END_IF;
        END_CASE;

    cPACKML_HOLDING:
        (* Controlled pause: decelerate robot, zero compliance offset, stop mastic flow *)
        rOut_Robot_FeedOverride_Pct := 0.0;
        rOut_Mastic_PumpRPM_SP := 0.0;
        bOut_Mastic_SnuffValveCmd := FALSE;
        bOut_PackML_StateComplete := (rPackML_DwellTimer_s >= 0.5);
        IF bOut_PackML_StateComplete THEN
            iState_PackML := cPACKML_HELD;
        END_IF;

    cPACKML_HELD:
        rOut_Robot_FeedOverride_Pct := 0.0;
        rOut_Mastic_PumpRPM_SP := 0.0;
        bOut_Mastic_SnuffValveCmd := FALSE;
        IF NOT bIn_Laser_TargetTrackLost AND bIn_CycleStartReq THEN
            iState_PackML := cPACKML_UNHOLDING;
        END_IF;

    cPACKML_UNHOLDING:
        (* Re-establish laser seam confidence and ramp up speed *)
        rOut_Robot_FeedOverride_Pct := 25.0;
        bOut_PackML_StateComplete := (rPackML_DwellTimer_s >= 1.0);
        IF bOut_PackML_StateComplete THEN
            iState_PackML := cPACKML_EXECUTE;
        END_IF;

    cPACKML_SUSPENDING:
        rOut_Robot_FeedOverride_Pct := 0.0;
        rOut_Mastic_PumpRPM_SP := 0.0;
        bOut_Mastic_SnuffValveCmd := FALSE;
        bOut_PackML_StateComplete := (rPackML_DwellTimer_s >= 0.5);
        IF bOut_PackML_StateComplete THEN
            iState_PackML := cPACKML_SUSPENDED;
        END_IF;

    cPACKML_SUSPENDED:
        rOut_Robot_FeedOverride_Pct := 0.0;
        rOut_Mastic_PumpRPM_SP := 0.0;
        bOut_Mastic_SnuffValveCmd := FALSE;
        IF bIn_SystemEnable AND NOT bIn_CycleStopReq THEN
            iState_PackML := cPACKML_UNSUSPENDING;
        END_IF;

    cPACKML_UNSUSPENDING:
        rOut_Robot_FeedOverride_Pct := 50.0;
        bOut_PackML_StateComplete := (rPackML_DwellTimer_s >= 1.0);
        IF bOut_PackML_StateComplete THEN
            iState_PackML := cPACKML_EXECUTE;
        END_IF;

    cPACKML_STOPPING:
        (* Controlled stop sequence: decelerate robot, retract roller, shut valves *)
        rOut_Robot_FeedOverride_Pct := 0.0;
        rOut_Mastic_PumpRPM_SP := 0.0;
        bOut_Mastic_SnuffValveCmd := FALSE;
        bOut_Hem_Pass1_PreHemActive := FALSE;
        bOut_Hem_Pass2_InterHemActive := FALSE;
        bOut_Hem_Pass3_FinalHemActive := FALSE;
        bOut_Hem_InspectionActive := FALSE;
        bOut_PackML_StateComplete := (rPackML_DwellTimer_s >= 1.2);
        IF bOut_PackML_StateComplete THEN
            iState_PackML := cPACKML_STOPPED;
        END_IF;

    cPACKML_ABORTING:
        (* Emergency abort: immediate stop, disable robot override, dump clamps *)
        rOut_Robot_FeedOverride_Pct := 0.0;
        rOut_Mastic_PumpRPM_SP := 0.0;
        bOut_Mastic_SnuffValveCmd := FALSE;
        bOut_Hem_Pass1_PreHemActive := FALSE;
        bOut_Hem_Pass2_InterHemActive := FALSE;
        bOut_Hem_Pass3_FinalHemActive := FALSE;
        bOut_Hem_InspectionActive := FALSE;
        bOut_Anvil_VacuumHoldDownCmd := FALSE;
        bOut_Anvil_PartEjectorCmd := FALSE;
        bOut_PackML_StateComplete := (rPackML_DwellTimer_s >= 0.5);
        IF bOut_PackML_StateComplete THEN
            iState_PackML := cPACKML_ABORTED;
        END_IF;

    cPACKML_ABORTED:
        rOut_Robot_FeedOverride_Pct := 0.0;
        rOut_Mastic_PumpRPM_SP := 0.0;
        bOut_Mastic_SnuffValveCmd := FALSE;
        IF bIn_AlarmReset AND NOT bSIF_MasterSafetyTripLatch THEN
            iState_PackML := cPACKML_CLEARING;
        END_IF;

    cPACKML_CLEARING:
        (* Clear cell status, open clamps to allow part evacuation *)
        bOut_Anvil_ClampCloseCmd := FALSE;
        bOut_Anvil_ClampOpenCmd := TRUE;
        bOut_Anvil_VacuumHoldDownCmd := FALSE;
        bOut_Anvil_PartEjectorCmd := FALSE;
        bOut_PackML_StateComplete := (rPackML_DwellTimer_s >= 2.0);
        IF bOut_PackML_StateComplete THEN
            iState_PackML := cPACKML_STOPPED;
        END_IF;

    cPACKML_COMPLETING:
        (* Complete handshake *)
        bOut_PackML_StateComplete := (rPackML_DwellTimer_s >= 0.8);
        IF bOut_PackML_StateComplete THEN
            iState_PackML := cPACKML_COMPLETE;
        END_IF;

    cPACKML_COMPLETE:
        (* Cycle successfully finished, awaiting unload acknowledgement *)
        IF bIn_CycleStartReq OR NOT bIn_Anvil_PartPresent_Datum1 THEN
            bOut_Anvil_PartEjectorCmd := FALSE;
            bOut_Hem_CycleCompleted := FALSE;
            iState_PackML := cPACKML_RESETTING;
        END_IF;
END_CASE;

(* ============================================================================ *)
(* PHASE 5: ANSI/ISA-18.2 MULTI-TIER PROCESS ALARMS WITH DEADBAND & DEBOUNCE    *)
(* ============================================================================ *)
(* --- 5.1 Map Process Variables to 24-Point ISA-18.2 Alarm Array --- *)
arAlm_PV[1] := arTMR_Voted[1]; (* Normal Hemming Compaction Force Fz [N] *)
arAlm_HH_SP[1] := 3800.00;
arAlm_H_SP[1] := 3200.00;
arAlm_L_SP[1] := 800.00;
arAlm_LL_SP[1] := 400.00;
arAlm_Deadband[1] := 50.00;
arAlm_OnDelay_s[1] := 0.10;
arAlm_OffDelay_s[1] := 0.20;
aiAlm_Priority[1] := 5;
arAlm_PV[2] := arTMR_Voted[2]; (* Lateral Flange Guiding Force Fy [N] *)
arAlm_HH_SP[2] := 600.00;
arAlm_H_SP[2] := 350.00;
arAlm_L_SP[2] := -350.00;
arAlm_LL_SP[2] := -600.00;
arAlm_Deadband[2] := 25.00;
arAlm_OnDelay_s[2] := 0.15;
arAlm_OffDelay_s[2] := 0.20;
aiAlm_Priority[2] := 4;
arAlm_PV[3] := arTMR_Voted[3]; (* Laser Flange Gap [mm] *)
arAlm_HH_SP[3] := 1.80;
arAlm_H_SP[3] := 1.20;
arAlm_L_SP[3] := -0.10;
arAlm_LL_SP[3] := -0.40;
arAlm_Deadband[3] := 0.05;
arAlm_OnDelay_s[3] := 0.10;
arAlm_OffDelay_s[3] := 0.20;
aiAlm_Priority[3] := 4;
arAlm_PV[4] := arTMR_Voted[4]; (* Laser Flange Upright Height [mm] *)
arAlm_HH_SP[4] := 18.00;
arAlm_H_SP[4] := 15.00;
arAlm_L_SP[4] := 8.00;
arAlm_LL_SP[4] := 5.00;
arAlm_Deadband[4] := 0.50;
arAlm_OnDelay_s[4] := 0.10;
arAlm_OffDelay_s[4] := 0.20;
aiAlm_Priority[4] := 3;
arAlm_PV[5] := arTMR_Voted[5]; (* Mastic Extrusion Header Pressure [bar] *)
arAlm_HH_SP[5] := 180.00;
arAlm_H_SP[5] := 140.00;
arAlm_L_SP[5] := 40.00;
arAlm_LL_SP[5] := 20.00;
arAlm_Deadband[5] := 5.00;
arAlm_OnDelay_s[5] := 0.20;
arAlm_OffDelay_s[5] := 0.30;
aiAlm_Priority[5] := 4;
arAlm_PV[6] := arTMR_Voted[6]; (* Roller Wheel Bearing Temp [deg C] *)
arAlm_HH_SP[6] := 95.00;
arAlm_H_SP[6] := 75.00;
arAlm_L_SP[6] := 10.00;
arAlm_LL_SP[6] := 0.00;
arAlm_Deadband[6] := 2.00;
arAlm_OnDelay_s[6] := 0.50;
arAlm_OffDelay_s[6] := 1.00;
aiAlm_Priority[6] := 4;
arAlm_PV[7] := arTMR_Voted[7]; (* Anvil Hydraulic Clamping Pressure [bar] *)
arAlm_HH_SP[7] := 240.00;
arAlm_H_SP[7] := 210.00;
arAlm_L_SP[7] := 70.00;
arAlm_LL_SP[7] := 40.00;
arAlm_Deadband[7] := 5.00;
arAlm_OnDelay_s[7] := 0.25;
arAlm_OffDelay_s[7] := 0.30;
aiAlm_Priority[7] := 5;
arAlm_PV[8] := rIn_Mastic_BarrelTemp_degC; (* Mastic Heated Conditioning Barrel Temp [deg C] *)
arAlm_HH_SP[8] := 65.00;
arAlm_H_SP[8] := 55.00;
arAlm_L_SP[8] := 35.00;
arAlm_LL_SP[8] := 25.00;
arAlm_Deadband[8] := 2.00;
arAlm_OnDelay_s[8] := 1.00;
arAlm_OffDelay_s[8] := 1.50;
aiAlm_Priority[8] := 3;
arAlm_PV[9] := rIn_Mastic_NozzleTemp_degC; (* Mastic Dispense Applicator Nozzle Temp [deg C] *)
arAlm_HH_SP[9] := 70.00;
arAlm_H_SP[9] := 60.00;
arAlm_L_SP[9] := 40.00;
arAlm_LL_SP[9] := 30.00;
arAlm_Deadband[9] := 2.00;
arAlm_OnDelay_s[9] := 1.00;
arAlm_OffDelay_s[9] := 1.50;
aiAlm_Priority[9] := 3;
arAlm_PV[10] := ABS(rIn_Mastic_DispenseFlow_mgs - rOut_Mastic_DosingFlow_SP_mgs); (* Mastic Dosing Flow Tracking Error [mg/s] *)
arAlm_HH_SP[10] := 300.00;
arAlm_H_SP[10] := 180.00;
arAlm_L_SP[10] := -999.00;
arAlm_LL_SP[10] := -999.00;
arAlm_Deadband[10] := 15.00;
arAlm_OnDelay_s[10] := 0.20;
arAlm_OffDelay_s[10] := 0.30;
aiAlm_Priority[10] := 4;
arAlm_PV[11] := rIn_Laser_OpticalConfidence_Pct; (* Laser Triangulation Profile Confidence [%] *)
arAlm_HH_SP[11] := 105.00;
arAlm_H_SP[11] := 101.00;
arAlm_L_SP[11] := 60.00;
arAlm_LL_SP[11] := 40.00;
arAlm_Deadband[11] := 3.00;
arAlm_OnDelay_s[11] := 0.15;
arAlm_OffDelay_s[11] := 0.25;
aiAlm_Priority[11] := 4;
arAlm_PV[12] := rIn_Laser_StandOff_mm; (* Laser Sensor Optical Stand-Off Distance [mm] *)
arAlm_HH_SP[12] := 105.00;
arAlm_H_SP[12] := 95.00;
arAlm_L_SP[12] := 75.00;
arAlm_LL_SP[12] := 65.00;
arAlm_Deadband[12] := 2.00;
arAlm_OnDelay_s[12] := 0.10;
arAlm_OffDelay_s[12] := 0.20;
aiAlm_Priority[12] := 3;
arAlm_PV[13] := rIn_Robot_MaxJointTorque_Pct; (* Peak Robot Servo Joint Torque Utilization [%] *)
arAlm_HH_SP[13] := 98.00;
arAlm_H_SP[13] := 88.00;
arAlm_L_SP[13] := -1.00;
arAlm_LL_SP[13] := -5.00;
arAlm_Deadband[13] := 2.00;
arAlm_OnDelay_s[13] := 0.10;
arAlm_OffDelay_s[13] := 0.20;
aiAlm_Priority[13] := 4;
arAlm_PV[14] := ABS(rOut_Robot_DeltaZ_mm); (* Dynamic Compliance Z-Offset Magnitude [mm] *)
arAlm_HH_SP[14] := 9.50;
arAlm_H_SP[14] := 7.50;
arAlm_L_SP[14] := -1.00;
arAlm_LL_SP[14] := -5.00;
arAlm_Deadband[14] := 0.20;
arAlm_OnDelay_s[14] := 0.10;
arAlm_OffDelay_s[14] := 0.20;
aiAlm_Priority[14] := 3;
arAlm_PV[15] := ABS(rOut_Robot_DeltaY_mm); (* Dynamic Lateral Seam Correction Magnitude [mm] *)
arAlm_HH_SP[15] := 3.80;
arAlm_H_SP[15] := 2.80;
arAlm_L_SP[15] := -1.00;
arAlm_LL_SP[15] := -5.00;
arAlm_Deadband[15] := 0.10;
arAlm_OnDelay_s[15] := 0.10;
arAlm_OffDelay_s[15] := 0.20;
aiAlm_Priority[15] := 3;
arAlm_PV[16] := rIn_Anvil_VacuumHoldDown_mbar; (* Anvil Fixture Retention Vacuum Level [mbar] *)
arAlm_HH_SP[16] := -200.00;
arAlm_H_SP[16] := -400.00;
arAlm_L_SP[16] := -950.00;
arAlm_LL_SP[16] := -990.00;
arAlm_Deadband[16] := 30.00;
arAlm_OnDelay_s[16] := 0.20;
arAlm_OffDelay_s[16] := 0.30;
aiAlm_Priority[16] := 4;
arAlm_PV[17] := rIn_Anvil_BedTemp_degC; (* Anvil Bed Foundation Cast Iron Temp [deg C] *)
arAlm_HH_SP[17] := 45.00;
arAlm_H_SP[17] := 38.00;
arAlm_L_SP[17] := 10.00;
arAlm_LL_SP[17] := 5.00;
arAlm_Deadband[17] := 1.50;
arAlm_OnDelay_s[17] := 2.00;
arAlm_OffDelay_s[17] := 3.00;
aiAlm_Priority[17] := 2;
arAlm_PV[18] := rIn_Roller_WearOffset_mm; (* Hemming Roller Radial Wear Offset [mm] *)
arAlm_HH_SP[18] := 1.20;
arAlm_H_SP[18] := 0.80;
arAlm_L_SP[18] := -0.50;
arAlm_LL_SP[18] := -0.90;
arAlm_Deadband[18] := 0.05;
arAlm_OnDelay_s[18] := 0.50;
arAlm_OffDelay_s[18] := 1.00;
aiAlm_Priority[18] := 3;
arAlm_PV[19] := rIn_Roller_WheelRPM; (* Hemming Roller Wheel Idler Rotational RPM *)
arAlm_HH_SP[19] := 2500.00;
arAlm_H_SP[19] := 2000.00;
arAlm_L_SP[19] := -5.00;
arAlm_LL_SP[19] := -10.00;
arAlm_Deadband[19] := 50.00;
arAlm_OnDelay_s[19] := 0.20;
arAlm_OffDelay_s[19] := 0.30;
aiAlm_Priority[19] := 2;
arAlm_PV[20] := rOut_FT_ForceTrackingError_N; (* Compaction Force Dynamic Tracking Error [N] *)
arAlm_HH_SP[20] := 750.00;
arAlm_H_SP[20] := 450.00;
arAlm_L_SP[20] := -450.00;
arAlm_LL_SP[20] := -750.00;
arAlm_Deadband[20] := 30.00;
arAlm_OnDelay_s[20] := 0.15;
arAlm_OffDelay_s[20] := 0.25;
aiAlm_Priority[20] := 4;
arAlm_PV[21] := rIn_Mastic_DrumLevel_Pct; (* Mastic 200-Liter Bulk Drum Fluid Level [%] *)
arAlm_HH_SP[21] := 101.00;
arAlm_H_SP[21] := 100.00;
arAlm_L_SP[21] := 15.00;
arAlm_LL_SP[21] := 5.00;
arAlm_Deadband[21] := 1.00;
arAlm_OnDelay_s[21] := 1.00;
arAlm_OffDelay_s[21] := 2.00;
aiAlm_Priority[21] := 3;
arAlm_PV[22] := rOut_Quality_FinalThickness_mm; (* Final Hemmed Flange Stack Thickness [mm] *)
arAlm_HH_SP[22] := 3.80;
arAlm_H_SP[22] := 3.65;
arAlm_L_SP[22] := 3.15;
arAlm_LL_SP[22] := 2.95;
arAlm_Deadband[22] := 0.02;
arAlm_OnDelay_s[22] := 0.05;
arAlm_OffDelay_s[22] := 0.10;
aiAlm_Priority[22] := 4;
arAlm_PV[23] := rOut_Quality_HemFlushness_mm; (* Final Hem Surface Skin Flushness [mm] *)
arAlm_HH_SP[23] := 0.80;
arAlm_H_SP[23] := 0.55;
arAlm_L_SP[23] := -0.55;
arAlm_LL_SP[23] := -0.80;
arAlm_Deadband[23] := 0.03;
arAlm_OnDelay_s[23] := 0.05;
arAlm_OffDelay_s[23] := 0.10;
aiAlm_Priority[23] := 4;
arAlm_PV[24] := rCycleTimer_s; (* Hemming Cycle Execution Elapsed Timer [s] *)
arAlm_HH_SP[24] := 65.00;
arAlm_H_SP[24] := 52.00;
arAlm_L_SP[24] := -1.00;
arAlm_LL_SP[24] := -5.00;
arAlm_Deadband[24] := 1.00;
arAlm_OnDelay_s[24] := 0.50;
arAlm_OffDelay_s[24] := 1.00;
aiAlm_Priority[24] := 3;

(* --- 5.2 Unrolled 24-Point ISA-18.2 Threshold, Debounce & Latching Engine --- *)
iOut_Alarm_ActiveCount := 0;
bOut_Alarm_CriticalTrip := FALSE;
bOut_Alarm_WarningSummary := FALSE;
dOut_AlarmWord1 := 16#00000000;
dOut_AlarmWord2 := 16#00000000;

(* ---------------------------------------------------------------------------- *)
(* ISA-18.2 ALARM POINT 01: Normal Hemming Compaction Force Fz [N] *)
(* ---------------------------------------------------------------------------- *)
(* 5.1.1: High-High Critical Trip Evaluation *)
IF arAlm_PV[1] >= arAlm_HH_SP[1] THEN
    arAlm_Timer_HH_s[1] := arAlm_Timer_HH_s[1] + rDt_s;
    IF arAlm_Timer_HH_s[1] >= arAlm_OnDelay_s[1] THEN
        abAlm_Raw_HH[1] := TRUE;
        abAlm_Latched_HH[1] := TRUE;
        IF iOut_Alarm_FirstOutID = 0 THEN
            iOut_Alarm_FirstOutID := 1;
        END_IF;
    END_IF;
ELSIF arAlm_PV[1] <= (arAlm_HH_SP[1] - arAlm_Deadband[1]) THEN
    arAlm_Timer_HH_s[1] := MAX(0.0, arAlm_Timer_HH_s[1] - (2.0 * rDt_s));
    IF arAlm_Timer_HH_s[1] <= 0.0 THEN
        abAlm_Raw_HH[1] := FALSE;
    END_IF;
END_IF;
IF bIn_AlarmReset AND NOT abAlm_Raw_HH[1] THEN
    abAlm_Latched_HH[1] := FALSE;
END_IF;

(* 5.1.2: High Warning Evaluation *)
IF (arAlm_PV[1] >= arAlm_H_SP[1]) AND (arAlm_PV[1] < arAlm_HH_SP[1]) THEN
    arAlm_Timer_H_s[1] := arAlm_Timer_H_s[1] + rDt_s;
    IF arAlm_Timer_H_s[1] >= arAlm_OnDelay_s[1] THEN
        abAlm_Raw_H[1] := TRUE;
        abAlm_Latched_H[1] := TRUE;
    END_IF;
ELSIF arAlm_PV[1] <= (arAlm_H_SP[1] - arAlm_Deadband[1]) THEN
    arAlm_Timer_H_s[1] := MAX(0.0, arAlm_Timer_H_s[1] - (2.0 * rDt_s));
    IF arAlm_Timer_H_s[1] <= 0.0 THEN
        abAlm_Raw_H[1] := FALSE;
    END_IF;
END_IF;
IF bIn_AlarmReset AND NOT abAlm_Raw_H[1] THEN
    abAlm_Latched_H[1] := FALSE;
END_IF;

(* 5.1.3: Low Warning Evaluation *)
IF (arAlm_PV[1] <= arAlm_L_SP[1]) AND (arAlm_PV[1] > arAlm_LL_SP[1]) THEN
    arAlm_Timer_L_s[1] := arAlm_Timer_L_s[1] + rDt_s;
    IF arAlm_Timer_L_s[1] >= arAlm_OnDelay_s[1] THEN
        abAlm_Raw_L[1] := TRUE;
        abAlm_Latched_L[1] := TRUE;
    END_IF;
ELSIF arAlm_PV[1] >= (arAlm_L_SP[1] + arAlm_Deadband[1]) THEN
    arAlm_Timer_L_s[1] := MAX(0.0, arAlm_Timer_L_s[1] - (2.0 * rDt_s));
    IF arAlm_Timer_L_s[1] <= 0.0 THEN
        abAlm_Raw_L[1] := FALSE;
    END_IF;
END_IF;
IF bIn_AlarmReset AND NOT abAlm_Raw_L[1] THEN
    abAlm_Latched_L[1] := FALSE;
END_IF;

(* 5.1.4: Low-Low Critical Trip Evaluation *)
IF arAlm_PV[1] <= arAlm_LL_SP[1] THEN
    arAlm_Timer_LL_s[1] := arAlm_Timer_LL_s[1] + rDt_s;
    IF arAlm_Timer_LL_s[1] >= arAlm_OnDelay_s[1] THEN
        abAlm_Raw_LL[1] := TRUE;
        abAlm_Latched_LL[1] := TRUE;
        IF iOut_Alarm_FirstOutID = 0 THEN
            iOut_Alarm_FirstOutID := 1;
        END_IF;
    END_IF;
ELSIF arAlm_PV[1] >= (arAlm_LL_SP[1] + arAlm_Deadband[1]) THEN
    arAlm_Timer_LL_s[1] := MAX(0.0, arAlm_Timer_LL_s[1] - (2.0 * rDt_s));
    IF arAlm_Timer_LL_s[1] <= 0.0 THEN
        abAlm_Raw_LL[1] := FALSE;
    END_IF;
END_IF;
IF bIn_AlarmReset AND NOT abAlm_Raw_LL[1] THEN
    abAlm_Latched_LL[1] := FALSE;
END_IF;

(* Aggregate Active Alarms & Bit-Packing *)
IF abAlm_Latched_HH[1] OR abAlm_Latched_LL[1] THEN
    bOut_Alarm_CriticalTrip := TRUE;
    iOut_Alarm_ActiveCount := iOut_Alarm_ActiveCount + 1;
    dOut_AlarmWord1 := dOut_AlarmWord1 OR DWORD#0x1;
END_IF;
IF abAlm_Latched_H[1] OR abAlm_Latched_L[1] THEN
    bOut_Alarm_WarningSummary := TRUE;
    iOut_Alarm_ActiveCount := iOut_Alarm_ActiveCount + 1;
    dOut_AlarmWord2 := dOut_AlarmWord2 OR DWORD#0x1;
END_IF;

(* ---------------------------------------------------------------------------- *)
(* ISA-18.2 ALARM POINT 02: Lateral Flange Guiding Force Fy [N] *)
(* ---------------------------------------------------------------------------- *)
(* 5.2.1: High-High Critical Trip Evaluation *)
IF arAlm_PV[2] >= arAlm_HH_SP[2] THEN
    arAlm_Timer_HH_s[2] := arAlm_Timer_HH_s[2] + rDt_s;
    IF arAlm_Timer_HH_s[2] >= arAlm_OnDelay_s[2] THEN
        abAlm_Raw_HH[2] := TRUE;
        abAlm_Latched_HH[2] := TRUE;
        IF iOut_Alarm_FirstOutID = 0 THEN
            iOut_Alarm_FirstOutID := 2;
        END_IF;
    END_IF;
ELSIF arAlm_PV[2] <= (arAlm_HH_SP[2] - arAlm_Deadband[2]) THEN
    arAlm_Timer_HH_s[2] := MAX(0.0, arAlm_Timer_HH_s[2] - (2.0 * rDt_s));
    IF arAlm_Timer_HH_s[2] <= 0.0 THEN
        abAlm_Raw_HH[2] := FALSE;
    END_IF;
END_IF;
IF bIn_AlarmReset AND NOT abAlm_Raw_HH[2] THEN
    abAlm_Latched_HH[2] := FALSE;
END_IF;

(* 5.2.2: High Warning Evaluation *)
IF (arAlm_PV[2] >= arAlm_H_SP[2]) AND (arAlm_PV[2] < arAlm_HH_SP[2]) THEN
    arAlm_Timer_H_s[2] := arAlm_Timer_H_s[2] + rDt_s;
    IF arAlm_Timer_H_s[2] >= arAlm_OnDelay_s[2] THEN
        abAlm_Raw_H[2] := TRUE;
        abAlm_Latched_H[2] := TRUE;
    END_IF;
ELSIF arAlm_PV[2] <= (arAlm_H_SP[2] - arAlm_Deadband[2]) THEN
    arAlm_Timer_H_s[2] := MAX(0.0, arAlm_Timer_H_s[2] - (2.0 * rDt_s));
    IF arAlm_Timer_H_s[2] <= 0.0 THEN
        abAlm_Raw_H[2] := FALSE;
    END_IF;
END_IF;
IF bIn_AlarmReset AND NOT abAlm_Raw_H[2] THEN
    abAlm_Latched_H[2] := FALSE;
END_IF;

(* 5.2.3: Low Warning Evaluation *)
IF (arAlm_PV[2] <= arAlm_L_SP[2]) AND (arAlm_PV[2] > arAlm_LL_SP[2]) THEN
    arAlm_Timer_L_s[2] := arAlm_Timer_L_s[2] + rDt_s;
    IF arAlm_Timer_L_s[2] >= arAlm_OnDelay_s[2] THEN
        abAlm_Raw_L[2] := TRUE;
        abAlm_Latched_L[2] := TRUE;
    END_IF;
ELSIF arAlm_PV[2] >= (arAlm_L_SP[2] + arAlm_Deadband[2]) THEN
    arAlm_Timer_L_s[2] := MAX(0.0, arAlm_Timer_L_s[2] - (2.0 * rDt_s));
    IF arAlm_Timer_L_s[2] <= 0.0 THEN
        abAlm_Raw_L[2] := FALSE;
    END_IF;
END_IF;
IF bIn_AlarmReset AND NOT abAlm_Raw_L[2] THEN
    abAlm_Latched_L[2] := FALSE;
END_IF;

(* 5.2.4: Low-Low Critical Trip Evaluation *)
IF arAlm_PV[2] <= arAlm_LL_SP[2] THEN
    arAlm_Timer_LL_s[2] := arAlm_Timer_LL_s[2] + rDt_s;
    IF arAlm_Timer_LL_s[2] >= arAlm_OnDelay_s[2] THEN
        abAlm_Raw_LL[2] := TRUE;
        abAlm_Latched_LL[2] := TRUE;
        IF iOut_Alarm_FirstOutID = 0 THEN
            iOut_Alarm_FirstOutID := 2;
        END_IF;
    END_IF;
ELSIF arAlm_PV[2] >= (arAlm_LL_SP[2] + arAlm_Deadband[2]) THEN
    arAlm_Timer_LL_s[2] := MAX(0.0, arAlm_Timer_LL_s[2] - (2.0 * rDt_s));
    IF arAlm_Timer_LL_s[2] <= 0.0 THEN
        abAlm_Raw_LL[2] := FALSE;
    END_IF;
END_IF;
IF bIn_AlarmReset AND NOT abAlm_Raw_LL[2] THEN
    abAlm_Latched_LL[2] := FALSE;
END_IF;

(* Aggregate Active Alarms & Bit-Packing *)
IF abAlm_Latched_HH[2] OR abAlm_Latched_LL[2] THEN
    bOut_Alarm_CriticalTrip := TRUE;
    iOut_Alarm_ActiveCount := iOut_Alarm_ActiveCount + 1;
    dOut_AlarmWord1 := dOut_AlarmWord1 OR DWORD#0x2;
END_IF;
IF abAlm_Latched_H[2] OR abAlm_Latched_L[2] THEN
    bOut_Alarm_WarningSummary := TRUE;
    iOut_Alarm_ActiveCount := iOut_Alarm_ActiveCount + 1;
    dOut_AlarmWord2 := dOut_AlarmWord2 OR DWORD#0x2;
END_IF;

(* ---------------------------------------------------------------------------- *)
(* ISA-18.2 ALARM POINT 03: Laser Flange Gap [mm] *)
(* ---------------------------------------------------------------------------- *)
(* 5.3.1: High-High Critical Trip Evaluation *)
IF arAlm_PV[3] >= arAlm_HH_SP[3] THEN
    arAlm_Timer_HH_s[3] := arAlm_Timer_HH_s[3] + rDt_s;
    IF arAlm_Timer_HH_s[3] >= arAlm_OnDelay_s[3] THEN
        abAlm_Raw_HH[3] := TRUE;
        abAlm_Latched_HH[3] := TRUE;
        IF iOut_Alarm_FirstOutID = 0 THEN
            iOut_Alarm_FirstOutID := 3;
        END_IF;
    END_IF;
ELSIF arAlm_PV[3] <= (arAlm_HH_SP[3] - arAlm_Deadband[3]) THEN
    arAlm_Timer_HH_s[3] := MAX(0.0, arAlm_Timer_HH_s[3] - (2.0 * rDt_s));
    IF arAlm_Timer_HH_s[3] <= 0.0 THEN
        abAlm_Raw_HH[3] := FALSE;
    END_IF;
END_IF;
IF bIn_AlarmReset AND NOT abAlm_Raw_HH[3] THEN
    abAlm_Latched_HH[3] := FALSE;
END_IF;

(* 5.3.2: High Warning Evaluation *)
IF (arAlm_PV[3] >= arAlm_H_SP[3]) AND (arAlm_PV[3] < arAlm_HH_SP[3]) THEN
    arAlm_Timer_H_s[3] := arAlm_Timer_H_s[3] + rDt_s;
    IF arAlm_Timer_H_s[3] >= arAlm_OnDelay_s[3] THEN
        abAlm_Raw_H[3] := TRUE;
        abAlm_Latched_H[3] := TRUE;
    END_IF;
ELSIF arAlm_PV[3] <= (arAlm_H_SP[3] - arAlm_Deadband[3]) THEN
    arAlm_Timer_H_s[3] := MAX(0.0, arAlm_Timer_H_s[3] - (2.0 * rDt_s));
    IF arAlm_Timer_H_s[3] <= 0.0 THEN
        abAlm_Raw_H[3] := FALSE;
    END_IF;
END_IF;
IF bIn_AlarmReset AND NOT abAlm_Raw_H[3] THEN
    abAlm_Latched_H[3] := FALSE;
END_IF;

(* 5.3.3: Low Warning Evaluation *)
IF (arAlm_PV[3] <= arAlm_L_SP[3]) AND (arAlm_PV[3] > arAlm_LL_SP[3]) THEN
    arAlm_Timer_L_s[3] := arAlm_Timer_L_s[3] + rDt_s;
    IF arAlm_Timer_L_s[3] >= arAlm_OnDelay_s[3] THEN
        abAlm_Raw_L[3] := TRUE;
        abAlm_Latched_L[3] := TRUE;
    END_IF;
ELSIF arAlm_PV[3] >= (arAlm_L_SP[3] + arAlm_Deadband[3]) THEN
    arAlm_Timer_L_s[3] := MAX(0.0, arAlm_Timer_L_s[3] - (2.0 * rDt_s));
    IF arAlm_Timer_L_s[3] <= 0.0 THEN
        abAlm_Raw_L[3] := FALSE;
    END_IF;
END_IF;
IF bIn_AlarmReset AND NOT abAlm_Raw_L[3] THEN
    abAlm_Latched_L[3] := FALSE;
END_IF;

(* 5.3.4: Low-Low Critical Trip Evaluation *)
IF arAlm_PV[3] <= arAlm_LL_SP[3] THEN
    arAlm_Timer_LL_s[3] := arAlm_Timer_LL_s[3] + rDt_s;
    IF arAlm_Timer_LL_s[3] >= arAlm_OnDelay_s[3] THEN
        abAlm_Raw_LL[3] := TRUE;
        abAlm_Latched_LL[3] := TRUE;
        IF iOut_Alarm_FirstOutID = 0 THEN
            iOut_Alarm_FirstOutID := 3;
        END_IF;
    END_IF;
ELSIF arAlm_PV[3] >= (arAlm_LL_SP[3] + arAlm_Deadband[3]) THEN
    arAlm_Timer_LL_s[3] := MAX(0.0, arAlm_Timer_LL_s[3] - (2.0 * rDt_s));
    IF arAlm_Timer_LL_s[3] <= 0.0 THEN
        abAlm_Raw_LL[3] := FALSE;
    END_IF;
END_IF;
IF bIn_AlarmReset AND NOT abAlm_Raw_LL[3] THEN
    abAlm_Latched_LL[3] := FALSE;
END_IF;

(* Aggregate Active Alarms & Bit-Packing *)
IF abAlm_Latched_HH[3] OR abAlm_Latched_LL[3] THEN
    bOut_Alarm_CriticalTrip := TRUE;
    iOut_Alarm_ActiveCount := iOut_Alarm_ActiveCount + 1;
    dOut_AlarmWord1 := dOut_AlarmWord1 OR DWORD#0x4;
END_IF;
IF abAlm_Latched_H[3] OR abAlm_Latched_L[3] THEN
    bOut_Alarm_WarningSummary := TRUE;
    iOut_Alarm_ActiveCount := iOut_Alarm_ActiveCount + 1;
    dOut_AlarmWord2 := dOut_AlarmWord2 OR DWORD#0x4;
END_IF;

(* ---------------------------------------------------------------------------- *)
(* ISA-18.2 ALARM POINT 04: Laser Flange Upright Height [mm] *)
(* ---------------------------------------------------------------------------- *)
(* 5.4.1: High-High Critical Trip Evaluation *)
IF arAlm_PV[4] >= arAlm_HH_SP[4] THEN
    arAlm_Timer_HH_s[4] := arAlm_Timer_HH_s[4] + rDt_s;
    IF arAlm_Timer_HH_s[4] >= arAlm_OnDelay_s[4] THEN
        abAlm_Raw_HH[4] := TRUE;
        abAlm_Latched_HH[4] := TRUE;
        IF iOut_Alarm_FirstOutID = 0 THEN
            iOut_Alarm_FirstOutID := 4;
        END_IF;
    END_IF;
ELSIF arAlm_PV[4] <= (arAlm_HH_SP[4] - arAlm_Deadband[4]) THEN
    arAlm_Timer_HH_s[4] := MAX(0.0, arAlm_Timer_HH_s[4] - (2.0 * rDt_s));
    IF arAlm_Timer_HH_s[4] <= 0.0 THEN
        abAlm_Raw_HH[4] := FALSE;
    END_IF;
END_IF;
IF bIn_AlarmReset AND NOT abAlm_Raw_HH[4] THEN
    abAlm_Latched_HH[4] := FALSE;
END_IF;

(* 5.4.2: High Warning Evaluation *)
IF (arAlm_PV[4] >= arAlm_H_SP[4]) AND (arAlm_PV[4] < arAlm_HH_SP[4]) THEN
    arAlm_Timer_H_s[4] := arAlm_Timer_H_s[4] + rDt_s;
    IF arAlm_Timer_H_s[4] >= arAlm_OnDelay_s[4] THEN
        abAlm_Raw_H[4] := TRUE;
        abAlm_Latched_H[4] := TRUE;
    END_IF;
ELSIF arAlm_PV[4] <= (arAlm_H_SP[4] - arAlm_Deadband[4]) THEN
    arAlm_Timer_H_s[4] := MAX(0.0, arAlm_Timer_H_s[4] - (2.0 * rDt_s));
    IF arAlm_Timer_H_s[4] <= 0.0 THEN
        abAlm_Raw_H[4] := FALSE;
    END_IF;
END_IF;
IF bIn_AlarmReset AND NOT abAlm_Raw_H[4] THEN
    abAlm_Latched_H[4] := FALSE;
END_IF;

(* 5.4.3: Low Warning Evaluation *)
IF (arAlm_PV[4] <= arAlm_L_SP[4]) AND (arAlm_PV[4] > arAlm_LL_SP[4]) THEN
    arAlm_Timer_L_s[4] := arAlm_Timer_L_s[4] + rDt_s;
    IF arAlm_Timer_L_s[4] >= arAlm_OnDelay_s[4] THEN
        abAlm_Raw_L[4] := TRUE;
        abAlm_Latched_L[4] := TRUE;
    END_IF;
ELSIF arAlm_PV[4] >= (arAlm_L_SP[4] + arAlm_Deadband[4]) THEN
    arAlm_Timer_L_s[4] := MAX(0.0, arAlm_Timer_L_s[4] - (2.0 * rDt_s));
    IF arAlm_Timer_L_s[4] <= 0.0 THEN
        abAlm_Raw_L[4] := FALSE;
    END_IF;
END_IF;
IF bIn_AlarmReset AND NOT abAlm_Raw_L[4] THEN
    abAlm_Latched_L[4] := FALSE;
END_IF;

(* 5.4.4: Low-Low Critical Trip Evaluation *)
IF arAlm_PV[4] <= arAlm_LL_SP[4] THEN
    arAlm_Timer_LL_s[4] := arAlm_Timer_LL_s[4] + rDt_s;
    IF arAlm_Timer_LL_s[4] >= arAlm_OnDelay_s[4] THEN
        abAlm_Raw_LL[4] := TRUE;
        abAlm_Latched_LL[4] := TRUE;
        IF iOut_Alarm_FirstOutID = 0 THEN
            iOut_Alarm_FirstOutID := 4;
        END_IF;
    END_IF;
ELSIF arAlm_PV[4] >= (arAlm_LL_SP[4] + arAlm_Deadband[4]) THEN
    arAlm_Timer_LL_s[4] := MAX(0.0, arAlm_Timer_LL_s[4] - (2.0 * rDt_s));
    IF arAlm_Timer_LL_s[4] <= 0.0 THEN
        abAlm_Raw_LL[4] := FALSE;
    END_IF;
END_IF;
IF bIn_AlarmReset AND NOT abAlm_Raw_LL[4] THEN
    abAlm_Latched_LL[4] := FALSE;
END_IF;

(* Aggregate Active Alarms & Bit-Packing *)
IF abAlm_Latched_HH[4] OR abAlm_Latched_LL[4] THEN
    bOut_Alarm_CriticalTrip := TRUE;
    iOut_Alarm_ActiveCount := iOut_Alarm_ActiveCount + 1;
    dOut_AlarmWord1 := dOut_AlarmWord1 OR DWORD#0x8;
END_IF;
IF abAlm_Latched_H[4] OR abAlm_Latched_L[4] THEN
    bOut_Alarm_WarningSummary := TRUE;
    iOut_Alarm_ActiveCount := iOut_Alarm_ActiveCount + 1;
    dOut_AlarmWord2 := dOut_AlarmWord2 OR DWORD#0x8;
END_IF;

(* ---------------------------------------------------------------------------- *)
(* ISA-18.2 ALARM POINT 05: Mastic Extrusion Header Pressure [bar] *)
(* ---------------------------------------------------------------------------- *)
(* 5.5.1: High-High Critical Trip Evaluation *)
IF arAlm_PV[5] >= arAlm_HH_SP[5] THEN
    arAlm_Timer_HH_s[5] := arAlm_Timer_HH_s[5] + rDt_s;
    IF arAlm_Timer_HH_s[5] >= arAlm_OnDelay_s[5] THEN
        abAlm_Raw_HH[5] := TRUE;
        abAlm_Latched_HH[5] := TRUE;
        IF iOut_Alarm_FirstOutID = 0 THEN
            iOut_Alarm_FirstOutID := 5;
        END_IF;
    END_IF;
ELSIF arAlm_PV[5] <= (arAlm_HH_SP[5] - arAlm_Deadband[5]) THEN
    arAlm_Timer_HH_s[5] := MAX(0.0, arAlm_Timer_HH_s[5] - (2.0 * rDt_s));
    IF arAlm_Timer_HH_s[5] <= 0.0 THEN
        abAlm_Raw_HH[5] := FALSE;
    END_IF;
END_IF;
IF bIn_AlarmReset AND NOT abAlm_Raw_HH[5] THEN
    abAlm_Latched_HH[5] := FALSE;
END_IF;

(* 5.5.2: High Warning Evaluation *)
IF (arAlm_PV[5] >= arAlm_H_SP[5]) AND (arAlm_PV[5] < arAlm_HH_SP[5]) THEN
    arAlm_Timer_H_s[5] := arAlm_Timer_H_s[5] + rDt_s;
    IF arAlm_Timer_H_s[5] >= arAlm_OnDelay_s[5] THEN
        abAlm_Raw_H[5] := TRUE;
        abAlm_Latched_H[5] := TRUE;
    END_IF;
ELSIF arAlm_PV[5] <= (arAlm_H_SP[5] - arAlm_Deadband[5]) THEN
    arAlm_Timer_H_s[5] := MAX(0.0, arAlm_Timer_H_s[5] - (2.0 * rDt_s));
    IF arAlm_Timer_H_s[5] <= 0.0 THEN
        abAlm_Raw_H[5] := FALSE;
    END_IF;
END_IF;
IF bIn_AlarmReset AND NOT abAlm_Raw_H[5] THEN
    abAlm_Latched_H[5] := FALSE;
END_IF;

(* 5.5.3: Low Warning Evaluation *)
IF (arAlm_PV[5] <= arAlm_L_SP[5]) AND (arAlm_PV[5] > arAlm_LL_SP[5]) THEN
    arAlm_Timer_L_s[5] := arAlm_Timer_L_s[5] + rDt_s;
    IF arAlm_Timer_L_s[5] >= arAlm_OnDelay_s[5] THEN
        abAlm_Raw_L[5] := TRUE;
        abAlm_Latched_L[5] := TRUE;
    END_IF;
ELSIF arAlm_PV[5] >= (arAlm_L_SP[5] + arAlm_Deadband[5]) THEN
    arAlm_Timer_L_s[5] := MAX(0.0, arAlm_Timer_L_s[5] - (2.0 * rDt_s));
    IF arAlm_Timer_L_s[5] <= 0.0 THEN
        abAlm_Raw_L[5] := FALSE;
    END_IF;
END_IF;
IF bIn_AlarmReset AND NOT abAlm_Raw_L[5] THEN
    abAlm_Latched_L[5] := FALSE;
END_IF;

(* 5.5.4: Low-Low Critical Trip Evaluation *)
IF arAlm_PV[5] <= arAlm_LL_SP[5] THEN
    arAlm_Timer_LL_s[5] := arAlm_Timer_LL_s[5] + rDt_s;
    IF arAlm_Timer_LL_s[5] >= arAlm_OnDelay_s[5] THEN
        abAlm_Raw_LL[5] := TRUE;
        abAlm_Latched_LL[5] := TRUE;
        IF iOut_Alarm_FirstOutID = 0 THEN
            iOut_Alarm_FirstOutID := 5;
        END_IF;
    END_IF;
ELSIF arAlm_PV[5] >= (arAlm_LL_SP[5] + arAlm_Deadband[5]) THEN
    arAlm_Timer_LL_s[5] := MAX(0.0, arAlm_Timer_LL_s[5] - (2.0 * rDt_s));
    IF arAlm_Timer_LL_s[5] <= 0.0 THEN
        abAlm_Raw_LL[5] := FALSE;
    END_IF;
END_IF;
IF bIn_AlarmReset AND NOT abAlm_Raw_LL[5] THEN
    abAlm_Latched_LL[5] := FALSE;
END_IF;

(* Aggregate Active Alarms & Bit-Packing *)
IF abAlm_Latched_HH[5] OR abAlm_Latched_LL[5] THEN
    bOut_Alarm_CriticalTrip := TRUE;
    iOut_Alarm_ActiveCount := iOut_Alarm_ActiveCount + 1;
    dOut_AlarmWord1 := dOut_AlarmWord1 OR DWORD#0x10;
END_IF;
IF abAlm_Latched_H[5] OR abAlm_Latched_L[5] THEN
    bOut_Alarm_WarningSummary := TRUE;
    iOut_Alarm_ActiveCount := iOut_Alarm_ActiveCount + 1;
    dOut_AlarmWord2 := dOut_AlarmWord2 OR DWORD#0x10;
END_IF;

(* ---------------------------------------------------------------------------- *)
(* ISA-18.2 ALARM POINT 06: Roller Wheel Bearing Temp [deg C] *)
(* ---------------------------------------------------------------------------- *)
(* 5.6.1: High-High Critical Trip Evaluation *)
IF arAlm_PV[6] >= arAlm_HH_SP[6] THEN
    arAlm_Timer_HH_s[6] := arAlm_Timer_HH_s[6] + rDt_s;
    IF arAlm_Timer_HH_s[6] >= arAlm_OnDelay_s[6] THEN
        abAlm_Raw_HH[6] := TRUE;
        abAlm_Latched_HH[6] := TRUE;
        IF iOut_Alarm_FirstOutID = 0 THEN
            iOut_Alarm_FirstOutID := 6;
        END_IF;
    END_IF;
ELSIF arAlm_PV[6] <= (arAlm_HH_SP[6] - arAlm_Deadband[6]) THEN
    arAlm_Timer_HH_s[6] := MAX(0.0, arAlm_Timer_HH_s[6] - (2.0 * rDt_s));
    IF arAlm_Timer_HH_s[6] <= 0.0 THEN
        abAlm_Raw_HH[6] := FALSE;
    END_IF;
END_IF;
IF bIn_AlarmReset AND NOT abAlm_Raw_HH[6] THEN
    abAlm_Latched_HH[6] := FALSE;
END_IF;

(* 5.6.2: High Warning Evaluation *)
IF (arAlm_PV[6] >= arAlm_H_SP[6]) AND (arAlm_PV[6] < arAlm_HH_SP[6]) THEN
    arAlm_Timer_H_s[6] := arAlm_Timer_H_s[6] + rDt_s;
    IF arAlm_Timer_H_s[6] >= arAlm_OnDelay_s[6] THEN
        abAlm_Raw_H[6] := TRUE;
        abAlm_Latched_H[6] := TRUE;
    END_IF;
ELSIF arAlm_PV[6] <= (arAlm_H_SP[6] - arAlm_Deadband[6]) THEN
    arAlm_Timer_H_s[6] := MAX(0.0, arAlm_Timer_H_s[6] - (2.0 * rDt_s));
    IF arAlm_Timer_H_s[6] <= 0.0 THEN
        abAlm_Raw_H[6] := FALSE;
    END_IF;
END_IF;
IF bIn_AlarmReset AND NOT abAlm_Raw_H[6] THEN
    abAlm_Latched_H[6] := FALSE;
END_IF;

(* 5.6.3: Low Warning Evaluation *)
IF (arAlm_PV[6] <= arAlm_L_SP[6]) AND (arAlm_PV[6] > arAlm_LL_SP[6]) THEN
    arAlm_Timer_L_s[6] := arAlm_Timer_L_s[6] + rDt_s;
    IF arAlm_Timer_L_s[6] >= arAlm_OnDelay_s[6] THEN
        abAlm_Raw_L[6] := TRUE;
        abAlm_Latched_L[6] := TRUE;
    END_IF;
ELSIF arAlm_PV[6] >= (arAlm_L_SP[6] + arAlm_Deadband[6]) THEN
    arAlm_Timer_L_s[6] := MAX(0.0, arAlm_Timer_L_s[6] - (2.0 * rDt_s));
    IF arAlm_Timer_L_s[6] <= 0.0 THEN
        abAlm_Raw_L[6] := FALSE;
    END_IF;
END_IF;
IF bIn_AlarmReset AND NOT abAlm_Raw_L[6] THEN
    abAlm_Latched_L[6] := FALSE;
END_IF;

(* 5.6.4: Low-Low Critical Trip Evaluation *)
IF arAlm_PV[6] <= arAlm_LL_SP[6] THEN
    arAlm_Timer_LL_s[6] := arAlm_Timer_LL_s[6] + rDt_s;
    IF arAlm_Timer_LL_s[6] >= arAlm_OnDelay_s[6] THEN
        abAlm_Raw_LL[6] := TRUE;
        abAlm_Latched_LL[6] := TRUE;
        IF iOut_Alarm_FirstOutID = 0 THEN
            iOut_Alarm_FirstOutID := 6;
        END_IF;
    END_IF;
ELSIF arAlm_PV[6] >= (arAlm_LL_SP[6] + arAlm_Deadband[6]) THEN
    arAlm_Timer_LL_s[6] := MAX(0.0, arAlm_Timer_LL_s[6] - (2.0 * rDt_s));
    IF arAlm_Timer_LL_s[6] <= 0.0 THEN
        abAlm_Raw_LL[6] := FALSE;
    END_IF;
END_IF;
IF bIn_AlarmReset AND NOT abAlm_Raw_LL[6] THEN
    abAlm_Latched_LL[6] := FALSE;
END_IF;

(* Aggregate Active Alarms & Bit-Packing *)
IF abAlm_Latched_HH[6] OR abAlm_Latched_LL[6] THEN
    bOut_Alarm_CriticalTrip := TRUE;
    iOut_Alarm_ActiveCount := iOut_Alarm_ActiveCount + 1;
    dOut_AlarmWord1 := dOut_AlarmWord1 OR DWORD#0x20;
END_IF;
IF abAlm_Latched_H[6] OR abAlm_Latched_L[6] THEN
    bOut_Alarm_WarningSummary := TRUE;
    iOut_Alarm_ActiveCount := iOut_Alarm_ActiveCount + 1;
    dOut_AlarmWord2 := dOut_AlarmWord2 OR DWORD#0x20;
END_IF;

(* ---------------------------------------------------------------------------- *)
(* ISA-18.2 ALARM POINT 07: Anvil Hydraulic Clamping Pressure [bar] *)
(* ---------------------------------------------------------------------------- *)
(* 5.7.1: High-High Critical Trip Evaluation *)
IF arAlm_PV[7] >= arAlm_HH_SP[7] THEN
    arAlm_Timer_HH_s[7] := arAlm_Timer_HH_s[7] + rDt_s;
    IF arAlm_Timer_HH_s[7] >= arAlm_OnDelay_s[7] THEN
        abAlm_Raw_HH[7] := TRUE;
        abAlm_Latched_HH[7] := TRUE;
        IF iOut_Alarm_FirstOutID = 0 THEN
            iOut_Alarm_FirstOutID := 7;
        END_IF;
    END_IF;
ELSIF arAlm_PV[7] <= (arAlm_HH_SP[7] - arAlm_Deadband[7]) THEN
    arAlm_Timer_HH_s[7] := MAX(0.0, arAlm_Timer_HH_s[7] - (2.0 * rDt_s));
    IF arAlm_Timer_HH_s[7] <= 0.0 THEN
        abAlm_Raw_HH[7] := FALSE;
    END_IF;
END_IF;
IF bIn_AlarmReset AND NOT abAlm_Raw_HH[7] THEN
    abAlm_Latched_HH[7] := FALSE;
END_IF;

(* 5.7.2: High Warning Evaluation *)
IF (arAlm_PV[7] >= arAlm_H_SP[7]) AND (arAlm_PV[7] < arAlm_HH_SP[7]) THEN
    arAlm_Timer_H_s[7] := arAlm_Timer_H_s[7] + rDt_s;
    IF arAlm_Timer_H_s[7] >= arAlm_OnDelay_s[7] THEN
        abAlm_Raw_H[7] := TRUE;
        abAlm_Latched_H[7] := TRUE;
    END_IF;
ELSIF arAlm_PV[7] <= (arAlm_H_SP[7] - arAlm_Deadband[7]) THEN
    arAlm_Timer_H_s[7] := MAX(0.0, arAlm_Timer_H_s[7] - (2.0 * rDt_s));
    IF arAlm_Timer_H_s[7] <= 0.0 THEN
        abAlm_Raw_H[7] := FALSE;
    END_IF;
END_IF;
IF bIn_AlarmReset AND NOT abAlm_Raw_H[7] THEN
    abAlm_Latched_H[7] := FALSE;
END_IF;

(* 5.7.3: Low Warning Evaluation *)
IF (arAlm_PV[7] <= arAlm_L_SP[7]) AND (arAlm_PV[7] > arAlm_LL_SP[7]) THEN
    arAlm_Timer_L_s[7] := arAlm_Timer_L_s[7] + rDt_s;
    IF arAlm_Timer_L_s[7] >= arAlm_OnDelay_s[7] THEN
        abAlm_Raw_L[7] := TRUE;
        abAlm_Latched_L[7] := TRUE;
    END_IF;
ELSIF arAlm_PV[7] >= (arAlm_L_SP[7] + arAlm_Deadband[7]) THEN
    arAlm_Timer_L_s[7] := MAX(0.0, arAlm_Timer_L_s[7] - (2.0 * rDt_s));
    IF arAlm_Timer_L_s[7] <= 0.0 THEN
        abAlm_Raw_L[7] := FALSE;
    END_IF;
END_IF;
IF bIn_AlarmReset AND NOT abAlm_Raw_L[7] THEN
    abAlm_Latched_L[7] := FALSE;
END_IF;

(* 5.7.4: Low-Low Critical Trip Evaluation *)
IF arAlm_PV[7] <= arAlm_LL_SP[7] THEN
    arAlm_Timer_LL_s[7] := arAlm_Timer_LL_s[7] + rDt_s;
    IF arAlm_Timer_LL_s[7] >= arAlm_OnDelay_s[7] THEN
        abAlm_Raw_LL[7] := TRUE;
        abAlm_Latched_LL[7] := TRUE;
        IF iOut_Alarm_FirstOutID = 0 THEN
            iOut_Alarm_FirstOutID := 7;
        END_IF;
    END_IF;
ELSIF arAlm_PV[7] >= (arAlm_LL_SP[7] + arAlm_Deadband[7]) THEN
    arAlm_Timer_LL_s[7] := MAX(0.0, arAlm_Timer_LL_s[7] - (2.0 * rDt_s));
    IF arAlm_Timer_LL_s[7] <= 0.0 THEN
        abAlm_Raw_LL[7] := FALSE;
    END_IF;
END_IF;
IF bIn_AlarmReset AND NOT abAlm_Raw_LL[7] THEN
    abAlm_Latched_LL[7] := FALSE;
END_IF;

(* Aggregate Active Alarms & Bit-Packing *)
IF abAlm_Latched_HH[7] OR abAlm_Latched_LL[7] THEN
    bOut_Alarm_CriticalTrip := TRUE;
    iOut_Alarm_ActiveCount := iOut_Alarm_ActiveCount + 1;
    dOut_AlarmWord1 := dOut_AlarmWord1 OR DWORD#0x40;
END_IF;
IF abAlm_Latched_H[7] OR abAlm_Latched_L[7] THEN
    bOut_Alarm_WarningSummary := TRUE;
    iOut_Alarm_ActiveCount := iOut_Alarm_ActiveCount + 1;
    dOut_AlarmWord2 := dOut_AlarmWord2 OR DWORD#0x40;
END_IF;

(* ---------------------------------------------------------------------------- *)
(* ISA-18.2 ALARM POINT 08: Mastic Heated Conditioning Barrel Temp [deg C] *)
(* ---------------------------------------------------------------------------- *)
(* 5.8.1: High-High Critical Trip Evaluation *)
IF arAlm_PV[8] >= arAlm_HH_SP[8] THEN
    arAlm_Timer_HH_s[8] := arAlm_Timer_HH_s[8] + rDt_s;
    IF arAlm_Timer_HH_s[8] >= arAlm_OnDelay_s[8] THEN
        abAlm_Raw_HH[8] := TRUE;
        abAlm_Latched_HH[8] := TRUE;
        IF iOut_Alarm_FirstOutID = 0 THEN
            iOut_Alarm_FirstOutID := 8;
        END_IF;
    END_IF;
ELSIF arAlm_PV[8] <= (arAlm_HH_SP[8] - arAlm_Deadband[8]) THEN
    arAlm_Timer_HH_s[8] := MAX(0.0, arAlm_Timer_HH_s[8] - (2.0 * rDt_s));
    IF arAlm_Timer_HH_s[8] <= 0.0 THEN
        abAlm_Raw_HH[8] := FALSE;
    END_IF;
END_IF;
IF bIn_AlarmReset AND NOT abAlm_Raw_HH[8] THEN
    abAlm_Latched_HH[8] := FALSE;
END_IF;

(* 5.8.2: High Warning Evaluation *)
IF (arAlm_PV[8] >= arAlm_H_SP[8]) AND (arAlm_PV[8] < arAlm_HH_SP[8]) THEN
    arAlm_Timer_H_s[8] := arAlm_Timer_H_s[8] + rDt_s;
    IF arAlm_Timer_H_s[8] >= arAlm_OnDelay_s[8] THEN
        abAlm_Raw_H[8] := TRUE;
        abAlm_Latched_H[8] := TRUE;
    END_IF;
ELSIF arAlm_PV[8] <= (arAlm_H_SP[8] - arAlm_Deadband[8]) THEN
    arAlm_Timer_H_s[8] := MAX(0.0, arAlm_Timer_H_s[8] - (2.0 * rDt_s));
    IF arAlm_Timer_H_s[8] <= 0.0 THEN
        abAlm_Raw_H[8] := FALSE;
    END_IF;
END_IF;
IF bIn_AlarmReset AND NOT abAlm_Raw_H[8] THEN
    abAlm_Latched_H[8] := FALSE;
END_IF;

(* 5.8.3: Low Warning Evaluation *)
IF (arAlm_PV[8] <= arAlm_L_SP[8]) AND (arAlm_PV[8] > arAlm_LL_SP[8]) THEN
    arAlm_Timer_L_s[8] := arAlm_Timer_L_s[8] + rDt_s;
    IF arAlm_Timer_L_s[8] >= arAlm_OnDelay_s[8] THEN
        abAlm_Raw_L[8] := TRUE;
        abAlm_Latched_L[8] := TRUE;
    END_IF;
ELSIF arAlm_PV[8] >= (arAlm_L_SP[8] + arAlm_Deadband[8]) THEN
    arAlm_Timer_L_s[8] := MAX(0.0, arAlm_Timer_L_s[8] - (2.0 * rDt_s));
    IF arAlm_Timer_L_s[8] <= 0.0 THEN
        abAlm_Raw_L[8] := FALSE;
    END_IF;
END_IF;
IF bIn_AlarmReset AND NOT abAlm_Raw_L[8] THEN
    abAlm_Latched_L[8] := FALSE;
END_IF;

(* 5.8.4: Low-Low Critical Trip Evaluation *)
IF arAlm_PV[8] <= arAlm_LL_SP[8] THEN
    arAlm_Timer_LL_s[8] := arAlm_Timer_LL_s[8] + rDt_s;
    IF arAlm_Timer_LL_s[8] >= arAlm_OnDelay_s[8] THEN
        abAlm_Raw_LL[8] := TRUE;
        abAlm_Latched_LL[8] := TRUE;
        IF iOut_Alarm_FirstOutID = 0 THEN
            iOut_Alarm_FirstOutID := 8;
        END_IF;
    END_IF;
ELSIF arAlm_PV[8] >= (arAlm_LL_SP[8] + arAlm_Deadband[8]) THEN
    arAlm_Timer_LL_s[8] := MAX(0.0, arAlm_Timer_LL_s[8] - (2.0 * rDt_s));
    IF arAlm_Timer_LL_s[8] <= 0.0 THEN
        abAlm_Raw_LL[8] := FALSE;
    END_IF;
END_IF;
IF bIn_AlarmReset AND NOT abAlm_Raw_LL[8] THEN
    abAlm_Latched_LL[8] := FALSE;
END_IF;

(* Aggregate Active Alarms & Bit-Packing *)
IF abAlm_Latched_HH[8] OR abAlm_Latched_LL[8] THEN
    bOut_Alarm_CriticalTrip := TRUE;
    iOut_Alarm_ActiveCount := iOut_Alarm_ActiveCount + 1;
    dOut_AlarmWord1 := dOut_AlarmWord1 OR DWORD#0x80;
END_IF;
IF abAlm_Latched_H[8] OR abAlm_Latched_L[8] THEN
    bOut_Alarm_WarningSummary := TRUE;
    iOut_Alarm_ActiveCount := iOut_Alarm_ActiveCount + 1;
    dOut_AlarmWord2 := dOut_AlarmWord2 OR DWORD#0x80;
END_IF;

(* ---------------------------------------------------------------------------- *)
(* ISA-18.2 ALARM POINT 09: Mastic Dispense Applicator Nozzle Temp [deg C] *)
(* ---------------------------------------------------------------------------- *)
(* 5.9.1: High-High Critical Trip Evaluation *)
IF arAlm_PV[9] >= arAlm_HH_SP[9] THEN
    arAlm_Timer_HH_s[9] := arAlm_Timer_HH_s[9] + rDt_s;
    IF arAlm_Timer_HH_s[9] >= arAlm_OnDelay_s[9] THEN
        abAlm_Raw_HH[9] := TRUE;
        abAlm_Latched_HH[9] := TRUE;
        IF iOut_Alarm_FirstOutID = 0 THEN
            iOut_Alarm_FirstOutID := 9;
        END_IF;
    END_IF;
ELSIF arAlm_PV[9] <= (arAlm_HH_SP[9] - arAlm_Deadband[9]) THEN
    arAlm_Timer_HH_s[9] := MAX(0.0, arAlm_Timer_HH_s[9] - (2.0 * rDt_s));
    IF arAlm_Timer_HH_s[9] <= 0.0 THEN
        abAlm_Raw_HH[9] := FALSE;
    END_IF;
END_IF;
IF bIn_AlarmReset AND NOT abAlm_Raw_HH[9] THEN
    abAlm_Latched_HH[9] := FALSE;
END_IF;

(* 5.9.2: High Warning Evaluation *)
IF (arAlm_PV[9] >= arAlm_H_SP[9]) AND (arAlm_PV[9] < arAlm_HH_SP[9]) THEN
    arAlm_Timer_H_s[9] := arAlm_Timer_H_s[9] + rDt_s;
    IF arAlm_Timer_H_s[9] >= arAlm_OnDelay_s[9] THEN
        abAlm_Raw_H[9] := TRUE;
        abAlm_Latched_H[9] := TRUE;
    END_IF;
ELSIF arAlm_PV[9] <= (arAlm_H_SP[9] - arAlm_Deadband[9]) THEN
    arAlm_Timer_H_s[9] := MAX(0.0, arAlm_Timer_H_s[9] - (2.0 * rDt_s));
    IF arAlm_Timer_H_s[9] <= 0.0 THEN
        abAlm_Raw_H[9] := FALSE;
    END_IF;
END_IF;
IF bIn_AlarmReset AND NOT abAlm_Raw_H[9] THEN
    abAlm_Latched_H[9] := FALSE;
END_IF;

(* 5.9.3: Low Warning Evaluation *)
IF (arAlm_PV[9] <= arAlm_L_SP[9]) AND (arAlm_PV[9] > arAlm_LL_SP[9]) THEN
    arAlm_Timer_L_s[9] := arAlm_Timer_L_s[9] + rDt_s;
    IF arAlm_Timer_L_s[9] >= arAlm_OnDelay_s[9] THEN
        abAlm_Raw_L[9] := TRUE;
        abAlm_Latched_L[9] := TRUE;
    END_IF;
ELSIF arAlm_PV[9] >= (arAlm_L_SP[9] + arAlm_Deadband[9]) THEN
    arAlm_Timer_L_s[9] := MAX(0.0, arAlm_Timer_L_s[9] - (2.0 * rDt_s));
    IF arAlm_Timer_L_s[9] <= 0.0 THEN
        abAlm_Raw_L[9] := FALSE;
    END_IF;
END_IF;
IF bIn_AlarmReset AND NOT abAlm_Raw_L[9] THEN
    abAlm_Latched_L[9] := FALSE;
END_IF;

(* 5.9.4: Low-Low Critical Trip Evaluation *)
IF arAlm_PV[9] <= arAlm_LL_SP[9] THEN
    arAlm_Timer_LL_s[9] := arAlm_Timer_LL_s[9] + rDt_s;
    IF arAlm_Timer_LL_s[9] >= arAlm_OnDelay_s[9] THEN
        abAlm_Raw_LL[9] := TRUE;
        abAlm_Latched_LL[9] := TRUE;
        IF iOut_Alarm_FirstOutID = 0 THEN
            iOut_Alarm_FirstOutID := 9;
        END_IF;
    END_IF;
ELSIF arAlm_PV[9] >= (arAlm_LL_SP[9] + arAlm_Deadband[9]) THEN
    arAlm_Timer_LL_s[9] := MAX(0.0, arAlm_Timer_LL_s[9] - (2.0 * rDt_s));
    IF arAlm_Timer_LL_s[9] <= 0.0 THEN
        abAlm_Raw_LL[9] := FALSE;
    END_IF;
END_IF;
IF bIn_AlarmReset AND NOT abAlm_Raw_LL[9] THEN
    abAlm_Latched_LL[9] := FALSE;
END_IF;

(* Aggregate Active Alarms & Bit-Packing *)
IF abAlm_Latched_HH[9] OR abAlm_Latched_LL[9] THEN
    bOut_Alarm_CriticalTrip := TRUE;
    iOut_Alarm_ActiveCount := iOut_Alarm_ActiveCount + 1;
    dOut_AlarmWord1 := dOut_AlarmWord1 OR DWORD#0x100;
END_IF;
IF abAlm_Latched_H[9] OR abAlm_Latched_L[9] THEN
    bOut_Alarm_WarningSummary := TRUE;
    iOut_Alarm_ActiveCount := iOut_Alarm_ActiveCount + 1;
    dOut_AlarmWord2 := dOut_AlarmWord2 OR DWORD#0x100;
END_IF;

(* ---------------------------------------------------------------------------- *)
(* ISA-18.2 ALARM POINT 10: Mastic Dosing Flow Tracking Error [mg/s] *)
(* ---------------------------------------------------------------------------- *)
(* 5.10.1: High-High Critical Trip Evaluation *)
IF arAlm_PV[10] >= arAlm_HH_SP[10] THEN
    arAlm_Timer_HH_s[10] := arAlm_Timer_HH_s[10] + rDt_s;
    IF arAlm_Timer_HH_s[10] >= arAlm_OnDelay_s[10] THEN
        abAlm_Raw_HH[10] := TRUE;
        abAlm_Latched_HH[10] := TRUE;
        IF iOut_Alarm_FirstOutID = 0 THEN
            iOut_Alarm_FirstOutID := 10;
        END_IF;
    END_IF;
ELSIF arAlm_PV[10] <= (arAlm_HH_SP[10] - arAlm_Deadband[10]) THEN
    arAlm_Timer_HH_s[10] := MAX(0.0, arAlm_Timer_HH_s[10] - (2.0 * rDt_s));
    IF arAlm_Timer_HH_s[10] <= 0.0 THEN
        abAlm_Raw_HH[10] := FALSE;
    END_IF;
END_IF;
IF bIn_AlarmReset AND NOT abAlm_Raw_HH[10] THEN
    abAlm_Latched_HH[10] := FALSE;
END_IF;

(* 5.10.2: High Warning Evaluation *)
IF (arAlm_PV[10] >= arAlm_H_SP[10]) AND (arAlm_PV[10] < arAlm_HH_SP[10]) THEN
    arAlm_Timer_H_s[10] := arAlm_Timer_H_s[10] + rDt_s;
    IF arAlm_Timer_H_s[10] >= arAlm_OnDelay_s[10] THEN
        abAlm_Raw_H[10] := TRUE;
        abAlm_Latched_H[10] := TRUE;
    END_IF;
ELSIF arAlm_PV[10] <= (arAlm_H_SP[10] - arAlm_Deadband[10]) THEN
    arAlm_Timer_H_s[10] := MAX(0.0, arAlm_Timer_H_s[10] - (2.0 * rDt_s));
    IF arAlm_Timer_H_s[10] <= 0.0 THEN
        abAlm_Raw_H[10] := FALSE;
    END_IF;
END_IF;
IF bIn_AlarmReset AND NOT abAlm_Raw_H[10] THEN
    abAlm_Latched_H[10] := FALSE;
END_IF;

(* 5.10.3: Low Warning Evaluation *)
IF (arAlm_PV[10] <= arAlm_L_SP[10]) AND (arAlm_PV[10] > arAlm_LL_SP[10]) THEN
    arAlm_Timer_L_s[10] := arAlm_Timer_L_s[10] + rDt_s;
    IF arAlm_Timer_L_s[10] >= arAlm_OnDelay_s[10] THEN
        abAlm_Raw_L[10] := TRUE;
        abAlm_Latched_L[10] := TRUE;
    END_IF;
ELSIF arAlm_PV[10] >= (arAlm_L_SP[10] + arAlm_Deadband[10]) THEN
    arAlm_Timer_L_s[10] := MAX(0.0, arAlm_Timer_L_s[10] - (2.0 * rDt_s));
    IF arAlm_Timer_L_s[10] <= 0.0 THEN
        abAlm_Raw_L[10] := FALSE;
    END_IF;
END_IF;
IF bIn_AlarmReset AND NOT abAlm_Raw_L[10] THEN
    abAlm_Latched_L[10] := FALSE;
END_IF;

(* 5.10.4: Low-Low Critical Trip Evaluation *)
IF arAlm_PV[10] <= arAlm_LL_SP[10] THEN
    arAlm_Timer_LL_s[10] := arAlm_Timer_LL_s[10] + rDt_s;
    IF arAlm_Timer_LL_s[10] >= arAlm_OnDelay_s[10] THEN
        abAlm_Raw_LL[10] := TRUE;
        abAlm_Latched_LL[10] := TRUE;
        IF iOut_Alarm_FirstOutID = 0 THEN
            iOut_Alarm_FirstOutID := 10;
        END_IF;
    END_IF;
ELSIF arAlm_PV[10] >= (arAlm_LL_SP[10] + arAlm_Deadband[10]) THEN
    arAlm_Timer_LL_s[10] := MAX(0.0, arAlm_Timer_LL_s[10] - (2.0 * rDt_s));
    IF arAlm_Timer_LL_s[10] <= 0.0 THEN
        abAlm_Raw_LL[10] := FALSE;
    END_IF;
END_IF;
IF bIn_AlarmReset AND NOT abAlm_Raw_LL[10] THEN
    abAlm_Latched_LL[10] := FALSE;
END_IF;

(* Aggregate Active Alarms & Bit-Packing *)
IF abAlm_Latched_HH[10] OR abAlm_Latched_LL[10] THEN
    bOut_Alarm_CriticalTrip := TRUE;
    iOut_Alarm_ActiveCount := iOut_Alarm_ActiveCount + 1;
    dOut_AlarmWord1 := dOut_AlarmWord1 OR DWORD#0x200;
END_IF;
IF abAlm_Latched_H[10] OR abAlm_Latched_L[10] THEN
    bOut_Alarm_WarningSummary := TRUE;
    iOut_Alarm_ActiveCount := iOut_Alarm_ActiveCount + 1;
    dOut_AlarmWord2 := dOut_AlarmWord2 OR DWORD#0x200;
END_IF;

(* ---------------------------------------------------------------------------- *)
(* ISA-18.2 ALARM POINT 11: Laser Triangulation Profile Confidence [%] *)
(* ---------------------------------------------------------------------------- *)
(* 5.11.1: High-High Critical Trip Evaluation *)
IF arAlm_PV[11] >= arAlm_HH_SP[11] THEN
    arAlm_Timer_HH_s[11] := arAlm_Timer_HH_s[11] + rDt_s;
    IF arAlm_Timer_HH_s[11] >= arAlm_OnDelay_s[11] THEN
        abAlm_Raw_HH[11] := TRUE;
        abAlm_Latched_HH[11] := TRUE;
        IF iOut_Alarm_FirstOutID = 0 THEN
            iOut_Alarm_FirstOutID := 11;
        END_IF;
    END_IF;
ELSIF arAlm_PV[11] <= (arAlm_HH_SP[11] - arAlm_Deadband[11]) THEN
    arAlm_Timer_HH_s[11] := MAX(0.0, arAlm_Timer_HH_s[11] - (2.0 * rDt_s));
    IF arAlm_Timer_HH_s[11] <= 0.0 THEN
        abAlm_Raw_HH[11] := FALSE;
    END_IF;
END_IF;
IF bIn_AlarmReset AND NOT abAlm_Raw_HH[11] THEN
    abAlm_Latched_HH[11] := FALSE;
END_IF;

(* 5.11.2: High Warning Evaluation *)
IF (arAlm_PV[11] >= arAlm_H_SP[11]) AND (arAlm_PV[11] < arAlm_HH_SP[11]) THEN
    arAlm_Timer_H_s[11] := arAlm_Timer_H_s[11] + rDt_s;
    IF arAlm_Timer_H_s[11] >= arAlm_OnDelay_s[11] THEN
        abAlm_Raw_H[11] := TRUE;
        abAlm_Latched_H[11] := TRUE;
    END_IF;
ELSIF arAlm_PV[11] <= (arAlm_H_SP[11] - arAlm_Deadband[11]) THEN
    arAlm_Timer_H_s[11] := MAX(0.0, arAlm_Timer_H_s[11] - (2.0 * rDt_s));
    IF arAlm_Timer_H_s[11] <= 0.0 THEN
        abAlm_Raw_H[11] := FALSE;
    END_IF;
END_IF;
IF bIn_AlarmReset AND NOT abAlm_Raw_H[11] THEN
    abAlm_Latched_H[11] := FALSE;
END_IF;

(* 5.11.3: Low Warning Evaluation *)
IF (arAlm_PV[11] <= arAlm_L_SP[11]) AND (arAlm_PV[11] > arAlm_LL_SP[11]) THEN
    arAlm_Timer_L_s[11] := arAlm_Timer_L_s[11] + rDt_s;
    IF arAlm_Timer_L_s[11] >= arAlm_OnDelay_s[11] THEN
        abAlm_Raw_L[11] := TRUE;
        abAlm_Latched_L[11] := TRUE;
    END_IF;
ELSIF arAlm_PV[11] >= (arAlm_L_SP[11] + arAlm_Deadband[11]) THEN
    arAlm_Timer_L_s[11] := MAX(0.0, arAlm_Timer_L_s[11] - (2.0 * rDt_s));
    IF arAlm_Timer_L_s[11] <= 0.0 THEN
        abAlm_Raw_L[11] := FALSE;
    END_IF;
END_IF;
IF bIn_AlarmReset AND NOT abAlm_Raw_L[11] THEN
    abAlm_Latched_L[11] := FALSE;
END_IF;

(* 5.11.4: Low-Low Critical Trip Evaluation *)
IF arAlm_PV[11] <= arAlm_LL_SP[11] THEN
    arAlm_Timer_LL_s[11] := arAlm_Timer_LL_s[11] + rDt_s;
    IF arAlm_Timer_LL_s[11] >= arAlm_OnDelay_s[11] THEN
        abAlm_Raw_LL[11] := TRUE;
        abAlm_Latched_LL[11] := TRUE;
        IF iOut_Alarm_FirstOutID = 0 THEN
            iOut_Alarm_FirstOutID := 11;
        END_IF;
    END_IF;
ELSIF arAlm_PV[11] >= (arAlm_LL_SP[11] + arAlm_Deadband[11]) THEN
    arAlm_Timer_LL_s[11] := MAX(0.0, arAlm_Timer_LL_s[11] - (2.0 * rDt_s));
    IF arAlm_Timer_LL_s[11] <= 0.0 THEN
        abAlm_Raw_LL[11] := FALSE;
    END_IF;
END_IF;
IF bIn_AlarmReset AND NOT abAlm_Raw_LL[11] THEN
    abAlm_Latched_LL[11] := FALSE;
END_IF;

(* Aggregate Active Alarms & Bit-Packing *)
IF abAlm_Latched_HH[11] OR abAlm_Latched_LL[11] THEN
    bOut_Alarm_CriticalTrip := TRUE;
    iOut_Alarm_ActiveCount := iOut_Alarm_ActiveCount + 1;
    dOut_AlarmWord1 := dOut_AlarmWord1 OR DWORD#0x400;
END_IF;
IF abAlm_Latched_H[11] OR abAlm_Latched_L[11] THEN
    bOut_Alarm_WarningSummary := TRUE;
    iOut_Alarm_ActiveCount := iOut_Alarm_ActiveCount + 1;
    dOut_AlarmWord2 := dOut_AlarmWord2 OR DWORD#0x400;
END_IF;

(* ---------------------------------------------------------------------------- *)
(* ISA-18.2 ALARM POINT 12: Laser Sensor Optical Stand-Off Distance [mm] *)
(* ---------------------------------------------------------------------------- *)
(* 5.12.1: High-High Critical Trip Evaluation *)
IF arAlm_PV[12] >= arAlm_HH_SP[12] THEN
    arAlm_Timer_HH_s[12] := arAlm_Timer_HH_s[12] + rDt_s;
    IF arAlm_Timer_HH_s[12] >= arAlm_OnDelay_s[12] THEN
        abAlm_Raw_HH[12] := TRUE;
        abAlm_Latched_HH[12] := TRUE;
        IF iOut_Alarm_FirstOutID = 0 THEN
            iOut_Alarm_FirstOutID := 12;
        END_IF;
    END_IF;
ELSIF arAlm_PV[12] <= (arAlm_HH_SP[12] - arAlm_Deadband[12]) THEN
    arAlm_Timer_HH_s[12] := MAX(0.0, arAlm_Timer_HH_s[12] - (2.0 * rDt_s));
    IF arAlm_Timer_HH_s[12] <= 0.0 THEN
        abAlm_Raw_HH[12] := FALSE;
    END_IF;
END_IF;
IF bIn_AlarmReset AND NOT abAlm_Raw_HH[12] THEN
    abAlm_Latched_HH[12] := FALSE;
END_IF;

(* 5.12.2: High Warning Evaluation *)
IF (arAlm_PV[12] >= arAlm_H_SP[12]) AND (arAlm_PV[12] < arAlm_HH_SP[12]) THEN
    arAlm_Timer_H_s[12] := arAlm_Timer_H_s[12] + rDt_s;
    IF arAlm_Timer_H_s[12] >= arAlm_OnDelay_s[12] THEN
        abAlm_Raw_H[12] := TRUE;
        abAlm_Latched_H[12] := TRUE;
    END_IF;
ELSIF arAlm_PV[12] <= (arAlm_H_SP[12] - arAlm_Deadband[12]) THEN
    arAlm_Timer_H_s[12] := MAX(0.0, arAlm_Timer_H_s[12] - (2.0 * rDt_s));
    IF arAlm_Timer_H_s[12] <= 0.0 THEN
        abAlm_Raw_H[12] := FALSE;
    END_IF;
END_IF;
IF bIn_AlarmReset AND NOT abAlm_Raw_H[12] THEN
    abAlm_Latched_H[12] := FALSE;
END_IF;

(* 5.12.3: Low Warning Evaluation *)
IF (arAlm_PV[12] <= arAlm_L_SP[12]) AND (arAlm_PV[12] > arAlm_LL_SP[12]) THEN
    arAlm_Timer_L_s[12] := arAlm_Timer_L_s[12] + rDt_s;
    IF arAlm_Timer_L_s[12] >= arAlm_OnDelay_s[12] THEN
        abAlm_Raw_L[12] := TRUE;
        abAlm_Latched_L[12] := TRUE;
    END_IF;
ELSIF arAlm_PV[12] >= (arAlm_L_SP[12] + arAlm_Deadband[12]) THEN
    arAlm_Timer_L_s[12] := MAX(0.0, arAlm_Timer_L_s[12] - (2.0 * rDt_s));
    IF arAlm_Timer_L_s[12] <= 0.0 THEN
        abAlm_Raw_L[12] := FALSE;
    END_IF;
END_IF;
IF bIn_AlarmReset AND NOT abAlm_Raw_L[12] THEN
    abAlm_Latched_L[12] := FALSE;
END_IF;

(* 5.12.4: Low-Low Critical Trip Evaluation *)
IF arAlm_PV[12] <= arAlm_LL_SP[12] THEN
    arAlm_Timer_LL_s[12] := arAlm_Timer_LL_s[12] + rDt_s;
    IF arAlm_Timer_LL_s[12] >= arAlm_OnDelay_s[12] THEN
        abAlm_Raw_LL[12] := TRUE;
        abAlm_Latched_LL[12] := TRUE;
        IF iOut_Alarm_FirstOutID = 0 THEN
            iOut_Alarm_FirstOutID := 12;
        END_IF;
    END_IF;
ELSIF arAlm_PV[12] >= (arAlm_LL_SP[12] + arAlm_Deadband[12]) THEN
    arAlm_Timer_LL_s[12] := MAX(0.0, arAlm_Timer_LL_s[12] - (2.0 * rDt_s));
    IF arAlm_Timer_LL_s[12] <= 0.0 THEN
        abAlm_Raw_LL[12] := FALSE;
    END_IF;
END_IF;
IF bIn_AlarmReset AND NOT abAlm_Raw_LL[12] THEN
    abAlm_Latched_LL[12] := FALSE;
END_IF;

(* Aggregate Active Alarms & Bit-Packing *)
IF abAlm_Latched_HH[12] OR abAlm_Latched_LL[12] THEN
    bOut_Alarm_CriticalTrip := TRUE;
    iOut_Alarm_ActiveCount := iOut_Alarm_ActiveCount + 1;
    dOut_AlarmWord1 := dOut_AlarmWord1 OR DWORD#0x800;
END_IF;
IF abAlm_Latched_H[12] OR abAlm_Latched_L[12] THEN
    bOut_Alarm_WarningSummary := TRUE;
    iOut_Alarm_ActiveCount := iOut_Alarm_ActiveCount + 1;
    dOut_AlarmWord2 := dOut_AlarmWord2 OR DWORD#0x800;
END_IF;

(* ---------------------------------------------------------------------------- *)
(* ISA-18.2 ALARM POINT 13: Peak Robot Servo Joint Torque Utilization [%] *)
(* ---------------------------------------------------------------------------- *)
(* 5.13.1: High-High Critical Trip Evaluation *)
IF arAlm_PV[13] >= arAlm_HH_SP[13] THEN
    arAlm_Timer_HH_s[13] := arAlm_Timer_HH_s[13] + rDt_s;
    IF arAlm_Timer_HH_s[13] >= arAlm_OnDelay_s[13] THEN
        abAlm_Raw_HH[13] := TRUE;
        abAlm_Latched_HH[13] := TRUE;
        IF iOut_Alarm_FirstOutID = 0 THEN
            iOut_Alarm_FirstOutID := 13;
        END_IF;
    END_IF;
ELSIF arAlm_PV[13] <= (arAlm_HH_SP[13] - arAlm_Deadband[13]) THEN
    arAlm_Timer_HH_s[13] := MAX(0.0, arAlm_Timer_HH_s[13] - (2.0 * rDt_s));
    IF arAlm_Timer_HH_s[13] <= 0.0 THEN
        abAlm_Raw_HH[13] := FALSE;
    END_IF;
END_IF;
IF bIn_AlarmReset AND NOT abAlm_Raw_HH[13] THEN
    abAlm_Latched_HH[13] := FALSE;
END_IF;

(* 5.13.2: High Warning Evaluation *)
IF (arAlm_PV[13] >= arAlm_H_SP[13]) AND (arAlm_PV[13] < arAlm_HH_SP[13]) THEN
    arAlm_Timer_H_s[13] := arAlm_Timer_H_s[13] + rDt_s;
    IF arAlm_Timer_H_s[13] >= arAlm_OnDelay_s[13] THEN
        abAlm_Raw_H[13] := TRUE;
        abAlm_Latched_H[13] := TRUE;
    END_IF;
ELSIF arAlm_PV[13] <= (arAlm_H_SP[13] - arAlm_Deadband[13]) THEN
    arAlm_Timer_H_s[13] := MAX(0.0, arAlm_Timer_H_s[13] - (2.0 * rDt_s));
    IF arAlm_Timer_H_s[13] <= 0.0 THEN
        abAlm_Raw_H[13] := FALSE;
    END_IF;
END_IF;
IF bIn_AlarmReset AND NOT abAlm_Raw_H[13] THEN
    abAlm_Latched_H[13] := FALSE;
END_IF;

(* 5.13.3: Low Warning Evaluation *)
IF (arAlm_PV[13] <= arAlm_L_SP[13]) AND (arAlm_PV[13] > arAlm_LL_SP[13]) THEN
    arAlm_Timer_L_s[13] := arAlm_Timer_L_s[13] + rDt_s;
    IF arAlm_Timer_L_s[13] >= arAlm_OnDelay_s[13] THEN
        abAlm_Raw_L[13] := TRUE;
        abAlm_Latched_L[13] := TRUE;
    END_IF;
ELSIF arAlm_PV[13] >= (arAlm_L_SP[13] + arAlm_Deadband[13]) THEN
    arAlm_Timer_L_s[13] := MAX(0.0, arAlm_Timer_L_s[13] - (2.0 * rDt_s));
    IF arAlm_Timer_L_s[13] <= 0.0 THEN
        abAlm_Raw_L[13] := FALSE;
    END_IF;
END_IF;
IF bIn_AlarmReset AND NOT abAlm_Raw_L[13] THEN
    abAlm_Latched_L[13] := FALSE;
END_IF;

(* 5.13.4: Low-Low Critical Trip Evaluation *)
IF arAlm_PV[13] <= arAlm_LL_SP[13] THEN
    arAlm_Timer_LL_s[13] := arAlm_Timer_LL_s[13] + rDt_s;
    IF arAlm_Timer_LL_s[13] >= arAlm_OnDelay_s[13] THEN
        abAlm_Raw_LL[13] := TRUE;
        abAlm_Latched_LL[13] := TRUE;
        IF iOut_Alarm_FirstOutID = 0 THEN
            iOut_Alarm_FirstOutID := 13;
        END_IF;
    END_IF;
ELSIF arAlm_PV[13] >= (arAlm_LL_SP[13] + arAlm_Deadband[13]) THEN
    arAlm_Timer_LL_s[13] := MAX(0.0, arAlm_Timer_LL_s[13] - (2.0 * rDt_s));
    IF arAlm_Timer_LL_s[13] <= 0.0 THEN
        abAlm_Raw_LL[13] := FALSE;
    END_IF;
END_IF;
IF bIn_AlarmReset AND NOT abAlm_Raw_LL[13] THEN
    abAlm_Latched_LL[13] := FALSE;
END_IF;

(* Aggregate Active Alarms & Bit-Packing *)
IF abAlm_Latched_HH[13] OR abAlm_Latched_LL[13] THEN
    bOut_Alarm_CriticalTrip := TRUE;
    iOut_Alarm_ActiveCount := iOut_Alarm_ActiveCount + 1;
    dOut_AlarmWord1 := dOut_AlarmWord1 OR DWORD#0x1000;
END_IF;
IF abAlm_Latched_H[13] OR abAlm_Latched_L[13] THEN
    bOut_Alarm_WarningSummary := TRUE;
    iOut_Alarm_ActiveCount := iOut_Alarm_ActiveCount + 1;
    dOut_AlarmWord2 := dOut_AlarmWord2 OR DWORD#0x1000;
END_IF;

(* ---------------------------------------------------------------------------- *)
(* ISA-18.2 ALARM POINT 14: Dynamic Compliance Z-Offset Magnitude [mm] *)
(* ---------------------------------------------------------------------------- *)
(* 5.14.1: High-High Critical Trip Evaluation *)
IF arAlm_PV[14] >= arAlm_HH_SP[14] THEN
    arAlm_Timer_HH_s[14] := arAlm_Timer_HH_s[14] + rDt_s;
    IF arAlm_Timer_HH_s[14] >= arAlm_OnDelay_s[14] THEN
        abAlm_Raw_HH[14] := TRUE;
        abAlm_Latched_HH[14] := TRUE;
        IF iOut_Alarm_FirstOutID = 0 THEN
            iOut_Alarm_FirstOutID := 14;
        END_IF;
    END_IF;
ELSIF arAlm_PV[14] <= (arAlm_HH_SP[14] - arAlm_Deadband[14]) THEN
    arAlm_Timer_HH_s[14] := MAX(0.0, arAlm_Timer_HH_s[14] - (2.0 * rDt_s));
    IF arAlm_Timer_HH_s[14] <= 0.0 THEN
        abAlm_Raw_HH[14] := FALSE;
    END_IF;
END_IF;
IF bIn_AlarmReset AND NOT abAlm_Raw_HH[14] THEN
    abAlm_Latched_HH[14] := FALSE;
END_IF;

(* 5.14.2: High Warning Evaluation *)
IF (arAlm_PV[14] >= arAlm_H_SP[14]) AND (arAlm_PV[14] < arAlm_HH_SP[14]) THEN
    arAlm_Timer_H_s[14] := arAlm_Timer_H_s[14] + rDt_s;
    IF arAlm_Timer_H_s[14] >= arAlm_OnDelay_s[14] THEN
        abAlm_Raw_H[14] := TRUE;
        abAlm_Latched_H[14] := TRUE;
    END_IF;
ELSIF arAlm_PV[14] <= (arAlm_H_SP[14] - arAlm_Deadband[14]) THEN
    arAlm_Timer_H_s[14] := MAX(0.0, arAlm_Timer_H_s[14] - (2.0 * rDt_s));
    IF arAlm_Timer_H_s[14] <= 0.0 THEN
        abAlm_Raw_H[14] := FALSE;
    END_IF;
END_IF;
IF bIn_AlarmReset AND NOT abAlm_Raw_H[14] THEN
    abAlm_Latched_H[14] := FALSE;
END_IF;

(* 5.14.3: Low Warning Evaluation *)
IF (arAlm_PV[14] <= arAlm_L_SP[14]) AND (arAlm_PV[14] > arAlm_LL_SP[14]) THEN
    arAlm_Timer_L_s[14] := arAlm_Timer_L_s[14] + rDt_s;
    IF arAlm_Timer_L_s[14] >= arAlm_OnDelay_s[14] THEN
        abAlm_Raw_L[14] := TRUE;
        abAlm_Latched_L[14] := TRUE;
    END_IF;
ELSIF arAlm_PV[14] >= (arAlm_L_SP[14] + arAlm_Deadband[14]) THEN
    arAlm_Timer_L_s[14] := MAX(0.0, arAlm_Timer_L_s[14] - (2.0 * rDt_s));
    IF arAlm_Timer_L_s[14] <= 0.0 THEN
        abAlm_Raw_L[14] := FALSE;
    END_IF;
END_IF;
IF bIn_AlarmReset AND NOT abAlm_Raw_L[14] THEN
    abAlm_Latched_L[14] := FALSE;
END_IF;

(* 5.14.4: Low-Low Critical Trip Evaluation *)
IF arAlm_PV[14] <= arAlm_LL_SP[14] THEN
    arAlm_Timer_LL_s[14] := arAlm_Timer_LL_s[14] + rDt_s;
    IF arAlm_Timer_LL_s[14] >= arAlm_OnDelay_s[14] THEN
        abAlm_Raw_LL[14] := TRUE;
        abAlm_Latched_LL[14] := TRUE;
        IF iOut_Alarm_FirstOutID = 0 THEN
            iOut_Alarm_FirstOutID := 14;
        END_IF;
    END_IF;
ELSIF arAlm_PV[14] >= (arAlm_LL_SP[14] + arAlm_Deadband[14]) THEN
    arAlm_Timer_LL_s[14] := MAX(0.0, arAlm_Timer_LL_s[14] - (2.0 * rDt_s));
    IF arAlm_Timer_LL_s[14] <= 0.0 THEN
        abAlm_Raw_LL[14] := FALSE;
    END_IF;
END_IF;
IF bIn_AlarmReset AND NOT abAlm_Raw_LL[14] THEN
    abAlm_Latched_LL[14] := FALSE;
END_IF;

(* Aggregate Active Alarms & Bit-Packing *)
IF abAlm_Latched_HH[14] OR abAlm_Latched_LL[14] THEN
    bOut_Alarm_CriticalTrip := TRUE;
    iOut_Alarm_ActiveCount := iOut_Alarm_ActiveCount + 1;
    dOut_AlarmWord1 := dOut_AlarmWord1 OR DWORD#0x2000;
END_IF;
IF abAlm_Latched_H[14] OR abAlm_Latched_L[14] THEN
    bOut_Alarm_WarningSummary := TRUE;
    iOut_Alarm_ActiveCount := iOut_Alarm_ActiveCount + 1;
    dOut_AlarmWord2 := dOut_AlarmWord2 OR DWORD#0x2000;
END_IF;

(* ---------------------------------------------------------------------------- *)
(* ISA-18.2 ALARM POINT 15: Dynamic Lateral Seam Correction Magnitude [mm] *)
(* ---------------------------------------------------------------------------- *)
(* 5.15.1: High-High Critical Trip Evaluation *)
IF arAlm_PV[15] >= arAlm_HH_SP[15] THEN
    arAlm_Timer_HH_s[15] := arAlm_Timer_HH_s[15] + rDt_s;
    IF arAlm_Timer_HH_s[15] >= arAlm_OnDelay_s[15] THEN
        abAlm_Raw_HH[15] := TRUE;
        abAlm_Latched_HH[15] := TRUE;
        IF iOut_Alarm_FirstOutID = 0 THEN
            iOut_Alarm_FirstOutID := 15;
        END_IF;
    END_IF;
ELSIF arAlm_PV[15] <= (arAlm_HH_SP[15] - arAlm_Deadband[15]) THEN
    arAlm_Timer_HH_s[15] := MAX(0.0, arAlm_Timer_HH_s[15] - (2.0 * rDt_s));
    IF arAlm_Timer_HH_s[15] <= 0.0 THEN
        abAlm_Raw_HH[15] := FALSE;
    END_IF;
END_IF;
IF bIn_AlarmReset AND NOT abAlm_Raw_HH[15] THEN
    abAlm_Latched_HH[15] := FALSE;
END_IF;

(* 5.15.2: High Warning Evaluation *)
IF (arAlm_PV[15] >= arAlm_H_SP[15]) AND (arAlm_PV[15] < arAlm_HH_SP[15]) THEN
    arAlm_Timer_H_s[15] := arAlm_Timer_H_s[15] + rDt_s;
    IF arAlm_Timer_H_s[15] >= arAlm_OnDelay_s[15] THEN
        abAlm_Raw_H[15] := TRUE;
        abAlm_Latched_H[15] := TRUE;
    END_IF;
ELSIF arAlm_PV[15] <= (arAlm_H_SP[15] - arAlm_Deadband[15]) THEN
    arAlm_Timer_H_s[15] := MAX(0.0, arAlm_Timer_H_s[15] - (2.0 * rDt_s));
    IF arAlm_Timer_H_s[15] <= 0.0 THEN
        abAlm_Raw_H[15] := FALSE;
    END_IF;
END_IF;
IF bIn_AlarmReset AND NOT abAlm_Raw_H[15] THEN
    abAlm_Latched_H[15] := FALSE;
END_IF;

(* 5.15.3: Low Warning Evaluation *)
IF (arAlm_PV[15] <= arAlm_L_SP[15]) AND (arAlm_PV[15] > arAlm_LL_SP[15]) THEN
    arAlm_Timer_L_s[15] := arAlm_Timer_L_s[15] + rDt_s;
    IF arAlm_Timer_L_s[15] >= arAlm_OnDelay_s[15] THEN
        abAlm_Raw_L[15] := TRUE;
        abAlm_Latched_L[15] := TRUE;
    END_IF;
ELSIF arAlm_PV[15] >= (arAlm_L_SP[15] + arAlm_Deadband[15]) THEN
    arAlm_Timer_L_s[15] := MAX(0.0, arAlm_Timer_L_s[15] - (2.0 * rDt_s));
    IF arAlm_Timer_L_s[15] <= 0.0 THEN
        abAlm_Raw_L[15] := FALSE;
    END_IF;
END_IF;
IF bIn_AlarmReset AND NOT abAlm_Raw_L[15] THEN
    abAlm_Latched_L[15] := FALSE;
END_IF;

(* 5.15.4: Low-Low Critical Trip Evaluation *)
IF arAlm_PV[15] <= arAlm_LL_SP[15] THEN
    arAlm_Timer_LL_s[15] := arAlm_Timer_LL_s[15] + rDt_s;
    IF arAlm_Timer_LL_s[15] >= arAlm_OnDelay_s[15] THEN
        abAlm_Raw_LL[15] := TRUE;
        abAlm_Latched_LL[15] := TRUE;
        IF iOut_Alarm_FirstOutID = 0 THEN
            iOut_Alarm_FirstOutID := 15;
        END_IF;
    END_IF;
ELSIF arAlm_PV[15] >= (arAlm_LL_SP[15] + arAlm_Deadband[15]) THEN
    arAlm_Timer_LL_s[15] := MAX(0.0, arAlm_Timer_LL_s[15] - (2.0 * rDt_s));
    IF arAlm_Timer_LL_s[15] <= 0.0 THEN
        abAlm_Raw_LL[15] := FALSE;
    END_IF;
END_IF;
IF bIn_AlarmReset AND NOT abAlm_Raw_LL[15] THEN
    abAlm_Latched_LL[15] := FALSE;
END_IF;

(* Aggregate Active Alarms & Bit-Packing *)
IF abAlm_Latched_HH[15] OR abAlm_Latched_LL[15] THEN
    bOut_Alarm_CriticalTrip := TRUE;
    iOut_Alarm_ActiveCount := iOut_Alarm_ActiveCount + 1;
    dOut_AlarmWord1 := dOut_AlarmWord1 OR DWORD#0x4000;
END_IF;
IF abAlm_Latched_H[15] OR abAlm_Latched_L[15] THEN
    bOut_Alarm_WarningSummary := TRUE;
    iOut_Alarm_ActiveCount := iOut_Alarm_ActiveCount + 1;
    dOut_AlarmWord2 := dOut_AlarmWord2 OR DWORD#0x4000;
END_IF;

(* ---------------------------------------------------------------------------- *)
(* ISA-18.2 ALARM POINT 16: Anvil Fixture Retention Vacuum Level [mbar] *)
(* ---------------------------------------------------------------------------- *)
(* 5.16.1: High-High Critical Trip Evaluation *)
IF arAlm_PV[16] >= arAlm_HH_SP[16] THEN
    arAlm_Timer_HH_s[16] := arAlm_Timer_HH_s[16] + rDt_s;
    IF arAlm_Timer_HH_s[16] >= arAlm_OnDelay_s[16] THEN
        abAlm_Raw_HH[16] := TRUE;
        abAlm_Latched_HH[16] := TRUE;
        IF iOut_Alarm_FirstOutID = 0 THEN
            iOut_Alarm_FirstOutID := 16;
        END_IF;
    END_IF;
ELSIF arAlm_PV[16] <= (arAlm_HH_SP[16] - arAlm_Deadband[16]) THEN
    arAlm_Timer_HH_s[16] := MAX(0.0, arAlm_Timer_HH_s[16] - (2.0 * rDt_s));
    IF arAlm_Timer_HH_s[16] <= 0.0 THEN
        abAlm_Raw_HH[16] := FALSE;
    END_IF;
END_IF;
IF bIn_AlarmReset AND NOT abAlm_Raw_HH[16] THEN
    abAlm_Latched_HH[16] := FALSE;
END_IF;

(* 5.16.2: High Warning Evaluation *)
IF (arAlm_PV[16] >= arAlm_H_SP[16]) AND (arAlm_PV[16] < arAlm_HH_SP[16]) THEN
    arAlm_Timer_H_s[16] := arAlm_Timer_H_s[16] + rDt_s;
    IF arAlm_Timer_H_s[16] >= arAlm_OnDelay_s[16] THEN
        abAlm_Raw_H[16] := TRUE;
        abAlm_Latched_H[16] := TRUE;
    END_IF;
ELSIF arAlm_PV[16] <= (arAlm_H_SP[16] - arAlm_Deadband[16]) THEN
    arAlm_Timer_H_s[16] := MAX(0.0, arAlm_Timer_H_s[16] - (2.0 * rDt_s));
    IF arAlm_Timer_H_s[16] <= 0.0 THEN
        abAlm_Raw_H[16] := FALSE;
    END_IF;
END_IF;
IF bIn_AlarmReset AND NOT abAlm_Raw_H[16] THEN
    abAlm_Latched_H[16] := FALSE;
END_IF;

(* 5.16.3: Low Warning Evaluation *)
IF (arAlm_PV[16] <= arAlm_L_SP[16]) AND (arAlm_PV[16] > arAlm_LL_SP[16]) THEN
    arAlm_Timer_L_s[16] := arAlm_Timer_L_s[16] + rDt_s;
    IF arAlm_Timer_L_s[16] >= arAlm_OnDelay_s[16] THEN
        abAlm_Raw_L[16] := TRUE;
        abAlm_Latched_L[16] := TRUE;
    END_IF;
ELSIF arAlm_PV[16] >= (arAlm_L_SP[16] + arAlm_Deadband[16]) THEN
    arAlm_Timer_L_s[16] := MAX(0.0, arAlm_Timer_L_s[16] - (2.0 * rDt_s));
    IF arAlm_Timer_L_s[16] <= 0.0 THEN
        abAlm_Raw_L[16] := FALSE;
    END_IF;
END_IF;
IF bIn_AlarmReset AND NOT abAlm_Raw_L[16] THEN
    abAlm_Latched_L[16] := FALSE;
END_IF;

(* 5.16.4: Low-Low Critical Trip Evaluation *)
IF arAlm_PV[16] <= arAlm_LL_SP[16] THEN
    arAlm_Timer_LL_s[16] := arAlm_Timer_LL_s[16] + rDt_s;
    IF arAlm_Timer_LL_s[16] >= arAlm_OnDelay_s[16] THEN
        abAlm_Raw_LL[16] := TRUE;
        abAlm_Latched_LL[16] := TRUE;
        IF iOut_Alarm_FirstOutID = 0 THEN
            iOut_Alarm_FirstOutID := 16;
        END_IF;
    END_IF;
ELSIF arAlm_PV[16] >= (arAlm_LL_SP[16] + arAlm_Deadband[16]) THEN
    arAlm_Timer_LL_s[16] := MAX(0.0, arAlm_Timer_LL_s[16] - (2.0 * rDt_s));
    IF arAlm_Timer_LL_s[16] <= 0.0 THEN
        abAlm_Raw_LL[16] := FALSE;
    END_IF;
END_IF;
IF bIn_AlarmReset AND NOT abAlm_Raw_LL[16] THEN
    abAlm_Latched_LL[16] := FALSE;
END_IF;

(* Aggregate Active Alarms & Bit-Packing *)
IF abAlm_Latched_HH[16] OR abAlm_Latched_LL[16] THEN
    bOut_Alarm_CriticalTrip := TRUE;
    iOut_Alarm_ActiveCount := iOut_Alarm_ActiveCount + 1;
    dOut_AlarmWord1 := dOut_AlarmWord1 OR DWORD#0x8000;
END_IF;
IF abAlm_Latched_H[16] OR abAlm_Latched_L[16] THEN
    bOut_Alarm_WarningSummary := TRUE;
    iOut_Alarm_ActiveCount := iOut_Alarm_ActiveCount + 1;
    dOut_AlarmWord2 := dOut_AlarmWord2 OR DWORD#0x8000;
END_IF;

(* ---------------------------------------------------------------------------- *)
(* ISA-18.2 ALARM POINT 17: Anvil Bed Foundation Cast Iron Temp [deg C] *)
(* ---------------------------------------------------------------------------- *)
(* 5.17.1: High-High Critical Trip Evaluation *)
IF arAlm_PV[17] >= arAlm_HH_SP[17] THEN
    arAlm_Timer_HH_s[17] := arAlm_Timer_HH_s[17] + rDt_s;
    IF arAlm_Timer_HH_s[17] >= arAlm_OnDelay_s[17] THEN
        abAlm_Raw_HH[17] := TRUE;
        abAlm_Latched_HH[17] := TRUE;
        IF iOut_Alarm_FirstOutID = 0 THEN
            iOut_Alarm_FirstOutID := 17;
        END_IF;
    END_IF;
ELSIF arAlm_PV[17] <= (arAlm_HH_SP[17] - arAlm_Deadband[17]) THEN
    arAlm_Timer_HH_s[17] := MAX(0.0, arAlm_Timer_HH_s[17] - (2.0 * rDt_s));
    IF arAlm_Timer_HH_s[17] <= 0.0 THEN
        abAlm_Raw_HH[17] := FALSE;
    END_IF;
END_IF;
IF bIn_AlarmReset AND NOT abAlm_Raw_HH[17] THEN
    abAlm_Latched_HH[17] := FALSE;
END_IF;

(* 5.17.2: High Warning Evaluation *)
IF (arAlm_PV[17] >= arAlm_H_SP[17]) AND (arAlm_PV[17] < arAlm_HH_SP[17]) THEN
    arAlm_Timer_H_s[17] := arAlm_Timer_H_s[17] + rDt_s;
    IF arAlm_Timer_H_s[17] >= arAlm_OnDelay_s[17] THEN
        abAlm_Raw_H[17] := TRUE;
        abAlm_Latched_H[17] := TRUE;
    END_IF;
ELSIF arAlm_PV[17] <= (arAlm_H_SP[17] - arAlm_Deadband[17]) THEN
    arAlm_Timer_H_s[17] := MAX(0.0, arAlm_Timer_H_s[17] - (2.0 * rDt_s));
    IF arAlm_Timer_H_s[17] <= 0.0 THEN
        abAlm_Raw_H[17] := FALSE;
    END_IF;
END_IF;
IF bIn_AlarmReset AND NOT abAlm_Raw_H[17] THEN
    abAlm_Latched_H[17] := FALSE;
END_IF;

(* 5.17.3: Low Warning Evaluation *)
IF (arAlm_PV[17] <= arAlm_L_SP[17]) AND (arAlm_PV[17] > arAlm_LL_SP[17]) THEN
    arAlm_Timer_L_s[17] := arAlm_Timer_L_s[17] + rDt_s;
    IF arAlm_Timer_L_s[17] >= arAlm_OnDelay_s[17] THEN
        abAlm_Raw_L[17] := TRUE;
        abAlm_Latched_L[17] := TRUE;
    END_IF;
ELSIF arAlm_PV[17] >= (arAlm_L_SP[17] + arAlm_Deadband[17]) THEN
    arAlm_Timer_L_s[17] := MAX(0.0, arAlm_Timer_L_s[17] - (2.0 * rDt_s));
    IF arAlm_Timer_L_s[17] <= 0.0 THEN
        abAlm_Raw_L[17] := FALSE;
    END_IF;
END_IF;
IF bIn_AlarmReset AND NOT abAlm_Raw_L[17] THEN
    abAlm_Latched_L[17] := FALSE;
END_IF;

(* 5.17.4: Low-Low Critical Trip Evaluation *)
IF arAlm_PV[17] <= arAlm_LL_SP[17] THEN
    arAlm_Timer_LL_s[17] := arAlm_Timer_LL_s[17] + rDt_s;
    IF arAlm_Timer_LL_s[17] >= arAlm_OnDelay_s[17] THEN
        abAlm_Raw_LL[17] := TRUE;
        abAlm_Latched_LL[17] := TRUE;
        IF iOut_Alarm_FirstOutID = 0 THEN
            iOut_Alarm_FirstOutID := 17;
        END_IF;
    END_IF;
ELSIF arAlm_PV[17] >= (arAlm_LL_SP[17] + arAlm_Deadband[17]) THEN
    arAlm_Timer_LL_s[17] := MAX(0.0, arAlm_Timer_LL_s[17] - (2.0 * rDt_s));
    IF arAlm_Timer_LL_s[17] <= 0.0 THEN
        abAlm_Raw_LL[17] := FALSE;
    END_IF;
END_IF;
IF bIn_AlarmReset AND NOT abAlm_Raw_LL[17] THEN
    abAlm_Latched_LL[17] := FALSE;
END_IF;

(* Aggregate Active Alarms & Bit-Packing *)
IF abAlm_Latched_HH[17] OR abAlm_Latched_LL[17] THEN
    bOut_Alarm_CriticalTrip := TRUE;
    iOut_Alarm_ActiveCount := iOut_Alarm_ActiveCount + 1;
    dOut_AlarmWord1 := dOut_AlarmWord1 OR DWORD#0x10000;
END_IF;
IF abAlm_Latched_H[17] OR abAlm_Latched_L[17] THEN
    bOut_Alarm_WarningSummary := TRUE;
    iOut_Alarm_ActiveCount := iOut_Alarm_ActiveCount + 1;
    dOut_AlarmWord2 := dOut_AlarmWord2 OR DWORD#0x10000;
END_IF;

(* ---------------------------------------------------------------------------- *)
(* ISA-18.2 ALARM POINT 18: Hemming Roller Radial Wear Offset [mm] *)
(* ---------------------------------------------------------------------------- *)
(* 5.18.1: High-High Critical Trip Evaluation *)
IF arAlm_PV[18] >= arAlm_HH_SP[18] THEN
    arAlm_Timer_HH_s[18] := arAlm_Timer_HH_s[18] + rDt_s;
    IF arAlm_Timer_HH_s[18] >= arAlm_OnDelay_s[18] THEN
        abAlm_Raw_HH[18] := TRUE;
        abAlm_Latched_HH[18] := TRUE;
        IF iOut_Alarm_FirstOutID = 0 THEN
            iOut_Alarm_FirstOutID := 18;
        END_IF;
    END_IF;
ELSIF arAlm_PV[18] <= (arAlm_HH_SP[18] - arAlm_Deadband[18]) THEN
    arAlm_Timer_HH_s[18] := MAX(0.0, arAlm_Timer_HH_s[18] - (2.0 * rDt_s));
    IF arAlm_Timer_HH_s[18] <= 0.0 THEN
        abAlm_Raw_HH[18] := FALSE;
    END_IF;
END_IF;
IF bIn_AlarmReset AND NOT abAlm_Raw_HH[18] THEN
    abAlm_Latched_HH[18] := FALSE;
END_IF;

(* 5.18.2: High Warning Evaluation *)
IF (arAlm_PV[18] >= arAlm_H_SP[18]) AND (arAlm_PV[18] < arAlm_HH_SP[18]) THEN
    arAlm_Timer_H_s[18] := arAlm_Timer_H_s[18] + rDt_s;
    IF arAlm_Timer_H_s[18] >= arAlm_OnDelay_s[18] THEN
        abAlm_Raw_H[18] := TRUE;
        abAlm_Latched_H[18] := TRUE;
    END_IF;
ELSIF arAlm_PV[18] <= (arAlm_H_SP[18] - arAlm_Deadband[18]) THEN
    arAlm_Timer_H_s[18] := MAX(0.0, arAlm_Timer_H_s[18] - (2.0 * rDt_s));
    IF arAlm_Timer_H_s[18] <= 0.0 THEN
        abAlm_Raw_H[18] := FALSE;
    END_IF;
END_IF;
IF bIn_AlarmReset AND NOT abAlm_Raw_H[18] THEN
    abAlm_Latched_H[18] := FALSE;
END_IF;

(* 5.18.3: Low Warning Evaluation *)
IF (arAlm_PV[18] <= arAlm_L_SP[18]) AND (arAlm_PV[18] > arAlm_LL_SP[18]) THEN
    arAlm_Timer_L_s[18] := arAlm_Timer_L_s[18] + rDt_s;
    IF arAlm_Timer_L_s[18] >= arAlm_OnDelay_s[18] THEN
        abAlm_Raw_L[18] := TRUE;
        abAlm_Latched_L[18] := TRUE;
    END_IF;
ELSIF arAlm_PV[18] >= (arAlm_L_SP[18] + arAlm_Deadband[18]) THEN
    arAlm_Timer_L_s[18] := MAX(0.0, arAlm_Timer_L_s[18] - (2.0 * rDt_s));
    IF arAlm_Timer_L_s[18] <= 0.0 THEN
        abAlm_Raw_L[18] := FALSE;
    END_IF;
END_IF;
IF bIn_AlarmReset AND NOT abAlm_Raw_L[18] THEN
    abAlm_Latched_L[18] := FALSE;
END_IF;

(* 5.18.4: Low-Low Critical Trip Evaluation *)
IF arAlm_PV[18] <= arAlm_LL_SP[18] THEN
    arAlm_Timer_LL_s[18] := arAlm_Timer_LL_s[18] + rDt_s;
    IF arAlm_Timer_LL_s[18] >= arAlm_OnDelay_s[18] THEN
        abAlm_Raw_LL[18] := TRUE;
        abAlm_Latched_LL[18] := TRUE;
        IF iOut_Alarm_FirstOutID = 0 THEN
            iOut_Alarm_FirstOutID := 18;
        END_IF;
    END_IF;
ELSIF arAlm_PV[18] >= (arAlm_LL_SP[18] + arAlm_Deadband[18]) THEN
    arAlm_Timer_LL_s[18] := MAX(0.0, arAlm_Timer_LL_s[18] - (2.0 * rDt_s));
    IF arAlm_Timer_LL_s[18] <= 0.0 THEN
        abAlm_Raw_LL[18] := FALSE;
    END_IF;
END_IF;
IF bIn_AlarmReset AND NOT abAlm_Raw_LL[18] THEN
    abAlm_Latched_LL[18] := FALSE;
END_IF;

(* Aggregate Active Alarms & Bit-Packing *)
IF abAlm_Latched_HH[18] OR abAlm_Latched_LL[18] THEN
    bOut_Alarm_CriticalTrip := TRUE;
    iOut_Alarm_ActiveCount := iOut_Alarm_ActiveCount + 1;
    dOut_AlarmWord1 := dOut_AlarmWord1 OR DWORD#0x20000;
END_IF;
IF abAlm_Latched_H[18] OR abAlm_Latched_L[18] THEN
    bOut_Alarm_WarningSummary := TRUE;
    iOut_Alarm_ActiveCount := iOut_Alarm_ActiveCount + 1;
    dOut_AlarmWord2 := dOut_AlarmWord2 OR DWORD#0x20000;
END_IF;

(* ---------------------------------------------------------------------------- *)
(* ISA-18.2 ALARM POINT 19: Hemming Roller Wheel Idler Rotational RPM *)
(* ---------------------------------------------------------------------------- *)
(* 5.19.1: High-High Critical Trip Evaluation *)
IF arAlm_PV[19] >= arAlm_HH_SP[19] THEN
    arAlm_Timer_HH_s[19] := arAlm_Timer_HH_s[19] + rDt_s;
    IF arAlm_Timer_HH_s[19] >= arAlm_OnDelay_s[19] THEN
        abAlm_Raw_HH[19] := TRUE;
        abAlm_Latched_HH[19] := TRUE;
        IF iOut_Alarm_FirstOutID = 0 THEN
            iOut_Alarm_FirstOutID := 19;
        END_IF;
    END_IF;
ELSIF arAlm_PV[19] <= (arAlm_HH_SP[19] - arAlm_Deadband[19]) THEN
    arAlm_Timer_HH_s[19] := MAX(0.0, arAlm_Timer_HH_s[19] - (2.0 * rDt_s));
    IF arAlm_Timer_HH_s[19] <= 0.0 THEN
        abAlm_Raw_HH[19] := FALSE;
    END_IF;
END_IF;
IF bIn_AlarmReset AND NOT abAlm_Raw_HH[19] THEN
    abAlm_Latched_HH[19] := FALSE;
END_IF;

(* 5.19.2: High Warning Evaluation *)
IF (arAlm_PV[19] >= arAlm_H_SP[19]) AND (arAlm_PV[19] < arAlm_HH_SP[19]) THEN
    arAlm_Timer_H_s[19] := arAlm_Timer_H_s[19] + rDt_s;
    IF arAlm_Timer_H_s[19] >= arAlm_OnDelay_s[19] THEN
        abAlm_Raw_H[19] := TRUE;
        abAlm_Latched_H[19] := TRUE;
    END_IF;
ELSIF arAlm_PV[19] <= (arAlm_H_SP[19] - arAlm_Deadband[19]) THEN
    arAlm_Timer_H_s[19] := MAX(0.0, arAlm_Timer_H_s[19] - (2.0 * rDt_s));
    IF arAlm_Timer_H_s[19] <= 0.0 THEN
        abAlm_Raw_H[19] := FALSE;
    END_IF;
END_IF;
IF bIn_AlarmReset AND NOT abAlm_Raw_H[19] THEN
    abAlm_Latched_H[19] := FALSE;
END_IF;

(* 5.19.3: Low Warning Evaluation *)
IF (arAlm_PV[19] <= arAlm_L_SP[19]) AND (arAlm_PV[19] > arAlm_LL_SP[19]) THEN
    arAlm_Timer_L_s[19] := arAlm_Timer_L_s[19] + rDt_s;
    IF arAlm_Timer_L_s[19] >= arAlm_OnDelay_s[19] THEN
        abAlm_Raw_L[19] := TRUE;
        abAlm_Latched_L[19] := TRUE;
    END_IF;
ELSIF arAlm_PV[19] >= (arAlm_L_SP[19] + arAlm_Deadband[19]) THEN
    arAlm_Timer_L_s[19] := MAX(0.0, arAlm_Timer_L_s[19] - (2.0 * rDt_s));
    IF arAlm_Timer_L_s[19] <= 0.0 THEN
        abAlm_Raw_L[19] := FALSE;
    END_IF;
END_IF;
IF bIn_AlarmReset AND NOT abAlm_Raw_L[19] THEN
    abAlm_Latched_L[19] := FALSE;
END_IF;

(* 5.19.4: Low-Low Critical Trip Evaluation *)
IF arAlm_PV[19] <= arAlm_LL_SP[19] THEN
    arAlm_Timer_LL_s[19] := arAlm_Timer_LL_s[19] + rDt_s;
    IF arAlm_Timer_LL_s[19] >= arAlm_OnDelay_s[19] THEN
        abAlm_Raw_LL[19] := TRUE;
        abAlm_Latched_LL[19] := TRUE;
        IF iOut_Alarm_FirstOutID = 0 THEN
            iOut_Alarm_FirstOutID := 19;
        END_IF;
    END_IF;
ELSIF arAlm_PV[19] >= (arAlm_LL_SP[19] + arAlm_Deadband[19]) THEN
    arAlm_Timer_LL_s[19] := MAX(0.0, arAlm_Timer_LL_s[19] - (2.0 * rDt_s));
    IF arAlm_Timer_LL_s[19] <= 0.0 THEN
        abAlm_Raw_LL[19] := FALSE;
    END_IF;
END_IF;
IF bIn_AlarmReset AND NOT abAlm_Raw_LL[19] THEN
    abAlm_Latched_LL[19] := FALSE;
END_IF;

(* Aggregate Active Alarms & Bit-Packing *)
IF abAlm_Latched_HH[19] OR abAlm_Latched_LL[19] THEN
    bOut_Alarm_CriticalTrip := TRUE;
    iOut_Alarm_ActiveCount := iOut_Alarm_ActiveCount + 1;
    dOut_AlarmWord1 := dOut_AlarmWord1 OR DWORD#0x40000;
END_IF;
IF abAlm_Latched_H[19] OR abAlm_Latched_L[19] THEN
    bOut_Alarm_WarningSummary := TRUE;
    iOut_Alarm_ActiveCount := iOut_Alarm_ActiveCount + 1;
    dOut_AlarmWord2 := dOut_AlarmWord2 OR DWORD#0x40000;
END_IF;

(* ---------------------------------------------------------------------------- *)
(* ISA-18.2 ALARM POINT 20: Compaction Force Dynamic Tracking Error [N] *)
(* ---------------------------------------------------------------------------- *)
(* 5.20.1: High-High Critical Trip Evaluation *)
IF arAlm_PV[20] >= arAlm_HH_SP[20] THEN
    arAlm_Timer_HH_s[20] := arAlm_Timer_HH_s[20] + rDt_s;
    IF arAlm_Timer_HH_s[20] >= arAlm_OnDelay_s[20] THEN
        abAlm_Raw_HH[20] := TRUE;
        abAlm_Latched_HH[20] := TRUE;
        IF iOut_Alarm_FirstOutID = 0 THEN
            iOut_Alarm_FirstOutID := 20;
        END_IF;
    END_IF;
ELSIF arAlm_PV[20] <= (arAlm_HH_SP[20] - arAlm_Deadband[20]) THEN
    arAlm_Timer_HH_s[20] := MAX(0.0, arAlm_Timer_HH_s[20] - (2.0 * rDt_s));
    IF arAlm_Timer_HH_s[20] <= 0.0 THEN
        abAlm_Raw_HH[20] := FALSE;
    END_IF;
END_IF;
IF bIn_AlarmReset AND NOT abAlm_Raw_HH[20] THEN
    abAlm_Latched_HH[20] := FALSE;
END_IF;

(* 5.20.2: High Warning Evaluation *)
IF (arAlm_PV[20] >= arAlm_H_SP[20]) AND (arAlm_PV[20] < arAlm_HH_SP[20]) THEN
    arAlm_Timer_H_s[20] := arAlm_Timer_H_s[20] + rDt_s;
    IF arAlm_Timer_H_s[20] >= arAlm_OnDelay_s[20] THEN
        abAlm_Raw_H[20] := TRUE;
        abAlm_Latched_H[20] := TRUE;
    END_IF;
ELSIF arAlm_PV[20] <= (arAlm_H_SP[20] - arAlm_Deadband[20]) THEN
    arAlm_Timer_H_s[20] := MAX(0.0, arAlm_Timer_H_s[20] - (2.0 * rDt_s));
    IF arAlm_Timer_H_s[20] <= 0.0 THEN
        abAlm_Raw_H[20] := FALSE;
    END_IF;
END_IF;
IF bIn_AlarmReset AND NOT abAlm_Raw_H[20] THEN
    abAlm_Latched_H[20] := FALSE;
END_IF;

(* 5.20.3: Low Warning Evaluation *)
IF (arAlm_PV[20] <= arAlm_L_SP[20]) AND (arAlm_PV[20] > arAlm_LL_SP[20]) THEN
    arAlm_Timer_L_s[20] := arAlm_Timer_L_s[20] + rDt_s;
    IF arAlm_Timer_L_s[20] >= arAlm_OnDelay_s[20] THEN
        abAlm_Raw_L[20] := TRUE;
        abAlm_Latched_L[20] := TRUE;
    END_IF;
ELSIF arAlm_PV[20] >= (arAlm_L_SP[20] + arAlm_Deadband[20]) THEN
    arAlm_Timer_L_s[20] := MAX(0.0, arAlm_Timer_L_s[20] - (2.0 * rDt_s));
    IF arAlm_Timer_L_s[20] <= 0.0 THEN
        abAlm_Raw_L[20] := FALSE;
    END_IF;
END_IF;
IF bIn_AlarmReset AND NOT abAlm_Raw_L[20] THEN
    abAlm_Latched_L[20] := FALSE;
END_IF;

(* 5.20.4: Low-Low Critical Trip Evaluation *)
IF arAlm_PV[20] <= arAlm_LL_SP[20] THEN
    arAlm_Timer_LL_s[20] := arAlm_Timer_LL_s[20] + rDt_s;
    IF arAlm_Timer_LL_s[20] >= arAlm_OnDelay_s[20] THEN
        abAlm_Raw_LL[20] := TRUE;
        abAlm_Latched_LL[20] := TRUE;
        IF iOut_Alarm_FirstOutID = 0 THEN
            iOut_Alarm_FirstOutID := 20;
        END_IF;
    END_IF;
ELSIF arAlm_PV[20] >= (arAlm_LL_SP[20] + arAlm_Deadband[20]) THEN
    arAlm_Timer_LL_s[20] := MAX(0.0, arAlm_Timer_LL_s[20] - (2.0 * rDt_s));
    IF arAlm_Timer_LL_s[20] <= 0.0 THEN
        abAlm_Raw_LL[20] := FALSE;
    END_IF;
END_IF;
IF bIn_AlarmReset AND NOT abAlm_Raw_LL[20] THEN
    abAlm_Latched_LL[20] := FALSE;
END_IF;

(* Aggregate Active Alarms & Bit-Packing *)
IF abAlm_Latched_HH[20] OR abAlm_Latched_LL[20] THEN
    bOut_Alarm_CriticalTrip := TRUE;
    iOut_Alarm_ActiveCount := iOut_Alarm_ActiveCount + 1;
    dOut_AlarmWord1 := dOut_AlarmWord1 OR DWORD#0x80000;
END_IF;
IF abAlm_Latched_H[20] OR abAlm_Latched_L[20] THEN
    bOut_Alarm_WarningSummary := TRUE;
    iOut_Alarm_ActiveCount := iOut_Alarm_ActiveCount + 1;
    dOut_AlarmWord2 := dOut_AlarmWord2 OR DWORD#0x80000;
END_IF;

(* ---------------------------------------------------------------------------- *)
(* ISA-18.2 ALARM POINT 21: Mastic 200-Liter Bulk Drum Fluid Level [%] *)
(* ---------------------------------------------------------------------------- *)
(* 5.21.1: High-High Critical Trip Evaluation *)
IF arAlm_PV[21] >= arAlm_HH_SP[21] THEN
    arAlm_Timer_HH_s[21] := arAlm_Timer_HH_s[21] + rDt_s;
    IF arAlm_Timer_HH_s[21] >= arAlm_OnDelay_s[21] THEN
        abAlm_Raw_HH[21] := TRUE;
        abAlm_Latched_HH[21] := TRUE;
        IF iOut_Alarm_FirstOutID = 0 THEN
            iOut_Alarm_FirstOutID := 21;
        END_IF;
    END_IF;
ELSIF arAlm_PV[21] <= (arAlm_HH_SP[21] - arAlm_Deadband[21]) THEN
    arAlm_Timer_HH_s[21] := MAX(0.0, arAlm_Timer_HH_s[21] - (2.0 * rDt_s));
    IF arAlm_Timer_HH_s[21] <= 0.0 THEN
        abAlm_Raw_HH[21] := FALSE;
    END_IF;
END_IF;
IF bIn_AlarmReset AND NOT abAlm_Raw_HH[21] THEN
    abAlm_Latched_HH[21] := FALSE;
END_IF;

(* 5.21.2: High Warning Evaluation *)
IF (arAlm_PV[21] >= arAlm_H_SP[21]) AND (arAlm_PV[21] < arAlm_HH_SP[21]) THEN
    arAlm_Timer_H_s[21] := arAlm_Timer_H_s[21] + rDt_s;
    IF arAlm_Timer_H_s[21] >= arAlm_OnDelay_s[21] THEN
        abAlm_Raw_H[21] := TRUE;
        abAlm_Latched_H[21] := TRUE;
    END_IF;
ELSIF arAlm_PV[21] <= (arAlm_H_SP[21] - arAlm_Deadband[21]) THEN
    arAlm_Timer_H_s[21] := MAX(0.0, arAlm_Timer_H_s[21] - (2.0 * rDt_s));
    IF arAlm_Timer_H_s[21] <= 0.0 THEN
        abAlm_Raw_H[21] := FALSE;
    END_IF;
END_IF;
IF bIn_AlarmReset AND NOT abAlm_Raw_H[21] THEN
    abAlm_Latched_H[21] := FALSE;
END_IF;

(* 5.21.3: Low Warning Evaluation *)
IF (arAlm_PV[21] <= arAlm_L_SP[21]) AND (arAlm_PV[21] > arAlm_LL_SP[21]) THEN
    arAlm_Timer_L_s[21] := arAlm_Timer_L_s[21] + rDt_s;
    IF arAlm_Timer_L_s[21] >= arAlm_OnDelay_s[21] THEN
        abAlm_Raw_L[21] := TRUE;
        abAlm_Latched_L[21] := TRUE;
    END_IF;
ELSIF arAlm_PV[21] >= (arAlm_L_SP[21] + arAlm_Deadband[21]) THEN
    arAlm_Timer_L_s[21] := MAX(0.0, arAlm_Timer_L_s[21] - (2.0 * rDt_s));
    IF arAlm_Timer_L_s[21] <= 0.0 THEN
        abAlm_Raw_L[21] := FALSE;
    END_IF;
END_IF;
IF bIn_AlarmReset AND NOT abAlm_Raw_L[21] THEN
    abAlm_Latched_L[21] := FALSE;
END_IF;

(* 5.21.4: Low-Low Critical Trip Evaluation *)
IF arAlm_PV[21] <= arAlm_LL_SP[21] THEN
    arAlm_Timer_LL_s[21] := arAlm_Timer_LL_s[21] + rDt_s;
    IF arAlm_Timer_LL_s[21] >= arAlm_OnDelay_s[21] THEN
        abAlm_Raw_LL[21] := TRUE;
        abAlm_Latched_LL[21] := TRUE;
        IF iOut_Alarm_FirstOutID = 0 THEN
            iOut_Alarm_FirstOutID := 21;
        END_IF;
    END_IF;
ELSIF arAlm_PV[21] >= (arAlm_LL_SP[21] + arAlm_Deadband[21]) THEN
    arAlm_Timer_LL_s[21] := MAX(0.0, arAlm_Timer_LL_s[21] - (2.0 * rDt_s));
    IF arAlm_Timer_LL_s[21] <= 0.0 THEN
        abAlm_Raw_LL[21] := FALSE;
    END_IF;
END_IF;
IF bIn_AlarmReset AND NOT abAlm_Raw_LL[21] THEN
    abAlm_Latched_LL[21] := FALSE;
END_IF;

(* Aggregate Active Alarms & Bit-Packing *)
IF abAlm_Latched_HH[21] OR abAlm_Latched_LL[21] THEN
    bOut_Alarm_CriticalTrip := TRUE;
    iOut_Alarm_ActiveCount := iOut_Alarm_ActiveCount + 1;
    dOut_AlarmWord1 := dOut_AlarmWord1 OR DWORD#0x100000;
END_IF;
IF abAlm_Latched_H[21] OR abAlm_Latched_L[21] THEN
    bOut_Alarm_WarningSummary := TRUE;
    iOut_Alarm_ActiveCount := iOut_Alarm_ActiveCount + 1;
    dOut_AlarmWord2 := dOut_AlarmWord2 OR DWORD#0x100000;
END_IF;

(* ---------------------------------------------------------------------------- *)
(* ISA-18.2 ALARM POINT 22: Final Hemmed Flange Stack Thickness [mm] *)
(* ---------------------------------------------------------------------------- *)
(* 5.22.1: High-High Critical Trip Evaluation *)
IF arAlm_PV[22] >= arAlm_HH_SP[22] THEN
    arAlm_Timer_HH_s[22] := arAlm_Timer_HH_s[22] + rDt_s;
    IF arAlm_Timer_HH_s[22] >= arAlm_OnDelay_s[22] THEN
        abAlm_Raw_HH[22] := TRUE;
        abAlm_Latched_HH[22] := TRUE;
        IF iOut_Alarm_FirstOutID = 0 THEN
            iOut_Alarm_FirstOutID := 22;
        END_IF;
    END_IF;
ELSIF arAlm_PV[22] <= (arAlm_HH_SP[22] - arAlm_Deadband[22]) THEN
    arAlm_Timer_HH_s[22] := MAX(0.0, arAlm_Timer_HH_s[22] - (2.0 * rDt_s));
    IF arAlm_Timer_HH_s[22] <= 0.0 THEN
        abAlm_Raw_HH[22] := FALSE;
    END_IF;
END_IF;
IF bIn_AlarmReset AND NOT abAlm_Raw_HH[22] THEN
    abAlm_Latched_HH[22] := FALSE;
END_IF;

(* 5.22.2: High Warning Evaluation *)
IF (arAlm_PV[22] >= arAlm_H_SP[22]) AND (arAlm_PV[22] < arAlm_HH_SP[22]) THEN
    arAlm_Timer_H_s[22] := arAlm_Timer_H_s[22] + rDt_s;
    IF arAlm_Timer_H_s[22] >= arAlm_OnDelay_s[22] THEN
        abAlm_Raw_H[22] := TRUE;
        abAlm_Latched_H[22] := TRUE;
    END_IF;
ELSIF arAlm_PV[22] <= (arAlm_H_SP[22] - arAlm_Deadband[22]) THEN
    arAlm_Timer_H_s[22] := MAX(0.0, arAlm_Timer_H_s[22] - (2.0 * rDt_s));
    IF arAlm_Timer_H_s[22] <= 0.0 THEN
        abAlm_Raw_H[22] := FALSE;
    END_IF;
END_IF;
IF bIn_AlarmReset AND NOT abAlm_Raw_H[22] THEN
    abAlm_Latched_H[22] := FALSE;
END_IF;

(* 5.22.3: Low Warning Evaluation *)
IF (arAlm_PV[22] <= arAlm_L_SP[22]) AND (arAlm_PV[22] > arAlm_LL_SP[22]) THEN
    arAlm_Timer_L_s[22] := arAlm_Timer_L_s[22] + rDt_s;
    IF arAlm_Timer_L_s[22] >= arAlm_OnDelay_s[22] THEN
        abAlm_Raw_L[22] := TRUE;
        abAlm_Latched_L[22] := TRUE;
    END_IF;
ELSIF arAlm_PV[22] >= (arAlm_L_SP[22] + arAlm_Deadband[22]) THEN
    arAlm_Timer_L_s[22] := MAX(0.0, arAlm_Timer_L_s[22] - (2.0 * rDt_s));
    IF arAlm_Timer_L_s[22] <= 0.0 THEN
        abAlm_Raw_L[22] := FALSE;
    END_IF;
END_IF;
IF bIn_AlarmReset AND NOT abAlm_Raw_L[22] THEN
    abAlm_Latched_L[22] := FALSE;
END_IF;

(* 5.22.4: Low-Low Critical Trip Evaluation *)
IF arAlm_PV[22] <= arAlm_LL_SP[22] THEN
    arAlm_Timer_LL_s[22] := arAlm_Timer_LL_s[22] + rDt_s;
    IF arAlm_Timer_LL_s[22] >= arAlm_OnDelay_s[22] THEN
        abAlm_Raw_LL[22] := TRUE;
        abAlm_Latched_LL[22] := TRUE;
        IF iOut_Alarm_FirstOutID = 0 THEN
            iOut_Alarm_FirstOutID := 22;
        END_IF;
    END_IF;
ELSIF arAlm_PV[22] >= (arAlm_LL_SP[22] + arAlm_Deadband[22]) THEN
    arAlm_Timer_LL_s[22] := MAX(0.0, arAlm_Timer_LL_s[22] - (2.0 * rDt_s));
    IF arAlm_Timer_LL_s[22] <= 0.0 THEN
        abAlm_Raw_LL[22] := FALSE;
    END_IF;
END_IF;
IF bIn_AlarmReset AND NOT abAlm_Raw_LL[22] THEN
    abAlm_Latched_LL[22] := FALSE;
END_IF;

(* Aggregate Active Alarms & Bit-Packing *)
IF abAlm_Latched_HH[22] OR abAlm_Latched_LL[22] THEN
    bOut_Alarm_CriticalTrip := TRUE;
    iOut_Alarm_ActiveCount := iOut_Alarm_ActiveCount + 1;
    dOut_AlarmWord1 := dOut_AlarmWord1 OR DWORD#0x200000;
END_IF;
IF abAlm_Latched_H[22] OR abAlm_Latched_L[22] THEN
    bOut_Alarm_WarningSummary := TRUE;
    iOut_Alarm_ActiveCount := iOut_Alarm_ActiveCount + 1;
    dOut_AlarmWord2 := dOut_AlarmWord2 OR DWORD#0x200000;
END_IF;

(* ---------------------------------------------------------------------------- *)
(* ISA-18.2 ALARM POINT 23: Final Hem Surface Skin Flushness [mm] *)
(* ---------------------------------------------------------------------------- *)
(* 5.23.1: High-High Critical Trip Evaluation *)
IF arAlm_PV[23] >= arAlm_HH_SP[23] THEN
    arAlm_Timer_HH_s[23] := arAlm_Timer_HH_s[23] + rDt_s;
    IF arAlm_Timer_HH_s[23] >= arAlm_OnDelay_s[23] THEN
        abAlm_Raw_HH[23] := TRUE;
        abAlm_Latched_HH[23] := TRUE;
        IF iOut_Alarm_FirstOutID = 0 THEN
            iOut_Alarm_FirstOutID := 23;
        END_IF;
    END_IF;
ELSIF arAlm_PV[23] <= (arAlm_HH_SP[23] - arAlm_Deadband[23]) THEN
    arAlm_Timer_HH_s[23] := MAX(0.0, arAlm_Timer_HH_s[23] - (2.0 * rDt_s));
    IF arAlm_Timer_HH_s[23] <= 0.0 THEN
        abAlm_Raw_HH[23] := FALSE;
    END_IF;
END_IF;
IF bIn_AlarmReset AND NOT abAlm_Raw_HH[23] THEN
    abAlm_Latched_HH[23] := FALSE;
END_IF;

(* 5.23.2: High Warning Evaluation *)
IF (arAlm_PV[23] >= arAlm_H_SP[23]) AND (arAlm_PV[23] < arAlm_HH_SP[23]) THEN
    arAlm_Timer_H_s[23] := arAlm_Timer_H_s[23] + rDt_s;
    IF arAlm_Timer_H_s[23] >= arAlm_OnDelay_s[23] THEN
        abAlm_Raw_H[23] := TRUE;
        abAlm_Latched_H[23] := TRUE;
    END_IF;
ELSIF arAlm_PV[23] <= (arAlm_H_SP[23] - arAlm_Deadband[23]) THEN
    arAlm_Timer_H_s[23] := MAX(0.0, arAlm_Timer_H_s[23] - (2.0 * rDt_s));
    IF arAlm_Timer_H_s[23] <= 0.0 THEN
        abAlm_Raw_H[23] := FALSE;
    END_IF;
END_IF;
IF bIn_AlarmReset AND NOT abAlm_Raw_H[23] THEN
    abAlm_Latched_H[23] := FALSE;
END_IF;

(* 5.23.3: Low Warning Evaluation *)
IF (arAlm_PV[23] <= arAlm_L_SP[23]) AND (arAlm_PV[23] > arAlm_LL_SP[23]) THEN
    arAlm_Timer_L_s[23] := arAlm_Timer_L_s[23] + rDt_s;
    IF arAlm_Timer_L_s[23] >= arAlm_OnDelay_s[23] THEN
        abAlm_Raw_L[23] := TRUE;
        abAlm_Latched_L[23] := TRUE;
    END_IF;
ELSIF arAlm_PV[23] >= (arAlm_L_SP[23] + arAlm_Deadband[23]) THEN
    arAlm_Timer_L_s[23] := MAX(0.0, arAlm_Timer_L_s[23] - (2.0 * rDt_s));
    IF arAlm_Timer_L_s[23] <= 0.0 THEN
        abAlm_Raw_L[23] := FALSE;
    END_IF;
END_IF;
IF bIn_AlarmReset AND NOT abAlm_Raw_L[23] THEN
    abAlm_Latched_L[23] := FALSE;
END_IF;

(* 5.23.4: Low-Low Critical Trip Evaluation *)
IF arAlm_PV[23] <= arAlm_LL_SP[23] THEN
    arAlm_Timer_LL_s[23] := arAlm_Timer_LL_s[23] + rDt_s;
    IF arAlm_Timer_LL_s[23] >= arAlm_OnDelay_s[23] THEN
        abAlm_Raw_LL[23] := TRUE;
        abAlm_Latched_LL[23] := TRUE;
        IF iOut_Alarm_FirstOutID = 0 THEN
            iOut_Alarm_FirstOutID := 23;
        END_IF;
    END_IF;
ELSIF arAlm_PV[23] >= (arAlm_LL_SP[23] + arAlm_Deadband[23]) THEN
    arAlm_Timer_LL_s[23] := MAX(0.0, arAlm_Timer_LL_s[23] - (2.0 * rDt_s));
    IF arAlm_Timer_LL_s[23] <= 0.0 THEN
        abAlm_Raw_LL[23] := FALSE;
    END_IF;
END_IF;
IF bIn_AlarmReset AND NOT abAlm_Raw_LL[23] THEN
    abAlm_Latched_LL[23] := FALSE;
END_IF;

(* Aggregate Active Alarms & Bit-Packing *)
IF abAlm_Latched_HH[23] OR abAlm_Latched_LL[23] THEN
    bOut_Alarm_CriticalTrip := TRUE;
    iOut_Alarm_ActiveCount := iOut_Alarm_ActiveCount + 1;
    dOut_AlarmWord1 := dOut_AlarmWord1 OR DWORD#0x400000;
END_IF;
IF abAlm_Latched_H[23] OR abAlm_Latched_L[23] THEN
    bOut_Alarm_WarningSummary := TRUE;
    iOut_Alarm_ActiveCount := iOut_Alarm_ActiveCount + 1;
    dOut_AlarmWord2 := dOut_AlarmWord2 OR DWORD#0x400000;
END_IF;

(* ---------------------------------------------------------------------------- *)
(* ISA-18.2 ALARM POINT 24: Hemming Cycle Execution Elapsed Timer [s] *)
(* ---------------------------------------------------------------------------- *)
(* 5.24.1: High-High Critical Trip Evaluation *)
IF arAlm_PV[24] >= arAlm_HH_SP[24] THEN
    arAlm_Timer_HH_s[24] := arAlm_Timer_HH_s[24] + rDt_s;
    IF arAlm_Timer_HH_s[24] >= arAlm_OnDelay_s[24] THEN
        abAlm_Raw_HH[24] := TRUE;
        abAlm_Latched_HH[24] := TRUE;
        IF iOut_Alarm_FirstOutID = 0 THEN
            iOut_Alarm_FirstOutID := 24;
        END_IF;
    END_IF;
ELSIF arAlm_PV[24] <= (arAlm_HH_SP[24] - arAlm_Deadband[24]) THEN
    arAlm_Timer_HH_s[24] := MAX(0.0, arAlm_Timer_HH_s[24] - (2.0 * rDt_s));
    IF arAlm_Timer_HH_s[24] <= 0.0 THEN
        abAlm_Raw_HH[24] := FALSE;
    END_IF;
END_IF;
IF bIn_AlarmReset AND NOT abAlm_Raw_HH[24] THEN
    abAlm_Latched_HH[24] := FALSE;
END_IF;

(* 5.24.2: High Warning Evaluation *)
IF (arAlm_PV[24] >= arAlm_H_SP[24]) AND (arAlm_PV[24] < arAlm_HH_SP[24]) THEN
    arAlm_Timer_H_s[24] := arAlm_Timer_H_s[24] + rDt_s;
    IF arAlm_Timer_H_s[24] >= arAlm_OnDelay_s[24] THEN
        abAlm_Raw_H[24] := TRUE;
        abAlm_Latched_H[24] := TRUE;
    END_IF;
ELSIF arAlm_PV[24] <= (arAlm_H_SP[24] - arAlm_Deadband[24]) THEN
    arAlm_Timer_H_s[24] := MAX(0.0, arAlm_Timer_H_s[24] - (2.0 * rDt_s));
    IF arAlm_Timer_H_s[24] <= 0.0 THEN
        abAlm_Raw_H[24] := FALSE;
    END_IF;
END_IF;
IF bIn_AlarmReset AND NOT abAlm_Raw_H[24] THEN
    abAlm_Latched_H[24] := FALSE;
END_IF;

(* 5.24.3: Low Warning Evaluation *)
IF (arAlm_PV[24] <= arAlm_L_SP[24]) AND (arAlm_PV[24] > arAlm_LL_SP[24]) THEN
    arAlm_Timer_L_s[24] := arAlm_Timer_L_s[24] + rDt_s;
    IF arAlm_Timer_L_s[24] >= arAlm_OnDelay_s[24] THEN
        abAlm_Raw_L[24] := TRUE;
        abAlm_Latched_L[24] := TRUE;
    END_IF;
ELSIF arAlm_PV[24] >= (arAlm_L_SP[24] + arAlm_Deadband[24]) THEN
    arAlm_Timer_L_s[24] := MAX(0.0, arAlm_Timer_L_s[24] - (2.0 * rDt_s));
    IF arAlm_Timer_L_s[24] <= 0.0 THEN
        abAlm_Raw_L[24] := FALSE;
    END_IF;
END_IF;
IF bIn_AlarmReset AND NOT abAlm_Raw_L[24] THEN
    abAlm_Latched_L[24] := FALSE;
END_IF;

(* 5.24.4: Low-Low Critical Trip Evaluation *)
IF arAlm_PV[24] <= arAlm_LL_SP[24] THEN
    arAlm_Timer_LL_s[24] := arAlm_Timer_LL_s[24] + rDt_s;
    IF arAlm_Timer_LL_s[24] >= arAlm_OnDelay_s[24] THEN
        abAlm_Raw_LL[24] := TRUE;
        abAlm_Latched_LL[24] := TRUE;
        IF iOut_Alarm_FirstOutID = 0 THEN
            iOut_Alarm_FirstOutID := 24;
        END_IF;
    END_IF;
ELSIF arAlm_PV[24] >= (arAlm_LL_SP[24] + arAlm_Deadband[24]) THEN
    arAlm_Timer_LL_s[24] := MAX(0.0, arAlm_Timer_LL_s[24] - (2.0 * rDt_s));
    IF arAlm_Timer_LL_s[24] <= 0.0 THEN
        abAlm_Raw_LL[24] := FALSE;
    END_IF;
END_IF;
IF bIn_AlarmReset AND NOT abAlm_Raw_LL[24] THEN
    abAlm_Latched_LL[24] := FALSE;
END_IF;

(* Aggregate Active Alarms & Bit-Packing *)
IF abAlm_Latched_HH[24] OR abAlm_Latched_LL[24] THEN
    bOut_Alarm_CriticalTrip := TRUE;
    iOut_Alarm_ActiveCount := iOut_Alarm_ActiveCount + 1;
    dOut_AlarmWord1 := dOut_AlarmWord1 OR DWORD#0x800000;
END_IF;
IF abAlm_Latched_H[24] OR abAlm_Latched_L[24] THEN
    bOut_Alarm_WarningSummary := TRUE;
    iOut_Alarm_ActiveCount := iOut_Alarm_ActiveCount + 1;
    dOut_AlarmWord2 := dOut_AlarmWord2 OR DWORD#0x800000;
END_IF;

bOut_Alarm_ActiveSummary := bOut_Alarm_CriticalTrip OR bOut_Alarm_WarningSummary;
IF bIn_AlarmReset AND (iOut_Alarm_ActiveCount = 0) THEN
    iOut_Alarm_FirstOutID := 0;
END_IF;

(* ============================================================================ *)
(* PHASE 6: SAFETY INSTRUMENTED SYSTEM (SIS/SIF) ISO 13849-1 CAT 4 PL e         *)
(* ============================================================================ *)
(* Step 6.1: Periodic Cross-Fault Test Pulse Alternation *)
rSIF_TestPulseTimer_s := rSIF_TestPulseTimer_s + rDt_s;
IF rSIF_TestPulseTimer_s >= 0.50 THEN
    bSIF_TestPulsePhase := NOT bSIF_TestPulsePhase;
    rSIF_TestPulseTimer_s := 0.0;
END_IF;

(* Step 6.2: Dual-Channel Emergency Stop Monitoring (<50 ms Discrepancy) *)
IF bIn_SIF_EStop_ChA = bIn_SIF_EStop_ChB THEN
    rSIF_DiscrepTimer_EStop_s := 0.0;
    bSIF_EStop_Qualified := bIn_SIF_EStop_ChA;
ELSE
    rSIF_DiscrepTimer_EStop_s := rSIF_DiscrepTimer_EStop_s + rDt_s;
    IF rSIF_DiscrepTimer_EStop_s >= 0.050 THEN
        bSIF_EStop_Qualified := FALSE;
        bOut_SIF_CrossFaultDetected := TRUE;
    END_IF;
END_IF;

(* Step 6.3: Dual-Channel Perimeter Safety Gate Interlock (<50 ms Discrepancy) *)
IF bIn_SIF_CellDoor_ChA = bIn_SIF_CellDoor_ChB THEN
    rSIF_DiscrepTimer_Door_s := 0.0;
    bSIF_Door_Qualified := bIn_SIF_CellDoor_ChA;
ELSE
    rSIF_DiscrepTimer_Door_s := rSIF_DiscrepTimer_Door_s + rDt_s;
    IF rSIF_DiscrepTimer_Door_s >= 0.050 THEN
        bSIF_Door_Qualified := FALSE;
        bOut_SIF_CrossFaultDetected := TRUE;
    END_IF;
END_IF;

(* Step 6.4: Dual-Channel Optical Light Curtain Monitoring (<40 ms Discrepancy) *)
IF bIn_SIF_LightCurtain_ChA = bIn_SIF_LightCurtain_ChB THEN
    rSIF_DiscrepTimer_LightCurtain_s := 0.0;
    bSIF_LightCurtain_Qualified := bIn_SIF_LightCurtain_ChA;
ELSE
    rSIF_DiscrepTimer_LightCurtain_s := rSIF_DiscrepTimer_LightCurtain_s + rDt_s;
    IF rSIF_DiscrepTimer_LightCurtain_s >= 0.040 THEN
        bSIF_LightCurtain_Qualified := FALSE;
        bOut_SIF_CrossFaultDetected := TRUE;
    END_IF;
END_IF;

(* Step 6.5: Dual-Channel Laser Area Scanner Monitoring (<50 ms Discrepancy) *)
IF bIn_SIF_LaserScanner_ChA = bIn_SIF_LaserScanner_ChB THEN
    rSIF_DiscrepTimer_Scanner_s := 0.0;
    bSIF_LaserScanner_Qualified := bIn_SIF_LaserScanner_ChA;
ELSE
    rSIF_DiscrepTimer_Scanner_s := rSIF_DiscrepTimer_Scanner_s + rDt_s;
    IF rSIF_DiscrepTimer_Scanner_s >= 0.050 THEN
        bSIF_LaserScanner_Qualified := FALSE;
        bOut_SIF_CrossFaultDetected := TRUE;
    END_IF;
END_IF;

(* Step 6.6: Dual-Channel Robot Safely Limited Speed (SLS) Feedback *)
IF bIn_SIF_Robot_SLS_Active_ChA = bIn_SIF_Robot_SLS_Active_ChB THEN
    rSIF_DiscrepTimer_RobotSLS_s := 0.0;
    bSIF_RobotSLS_Qualified := bIn_SIF_Robot_SLS_Active_ChA;
ELSE
    rSIF_DiscrepTimer_RobotSLS_s := rSIF_DiscrepTimer_RobotSLS_s + rDt_s;
    IF rSIF_DiscrepTimer_RobotSLS_s >= 0.050 THEN
        bSIF_RobotSLS_Qualified := FALSE;
        bOut_SIF_CrossFaultDetected := TRUE;
    END_IF;
END_IF;

(* Step 6.7: Master Safety Trip Logic & Manual Reset Handshake *)
IF NOT (bSIF_EStop_Qualified AND bSIF_Door_Qualified AND bSIF_LightCurtain_Qualified AND bSIF_LaserScanner_Qualified) THEN
    bSIF_MasterSafetyTripLatch := TRUE;
    bOut_SIF_SafeStateActive := TRUE;
    bOut_SIF_STO_Tripped := TRUE;
END_IF;
IF bIn_SIF_SafetyReset_PB AND bSIF_EStop_Qualified AND bSIF_Door_Qualified AND
   bSIF_LightCurtain_Qualified AND bSIF_LaserScanner_Qualified AND NOT bOut_SIF_CrossFaultDetected THEN
    bSIF_MasterSafetyTripLatch := FALSE;
    bOut_SIF_SafeStateActive := FALSE;
    bOut_SIF_STO_Tripped := FALSE;
END_IF;
bOut_SIF_PerimeterGuardLocked := (iState_PackML = cPACKML_EXECUTE) OR (iState_PackML = cPACKML_STARTING);

(* ============================================================================ *)
(* PHASE 7: STATISTICAL PROCESS CONTROL (SPC) 50-DOOR ENGINE & TELEMETRY        *)
(* ============================================================================ *)
(* Step 7.1: Online Sample Insertion into 50-Door Circular FIFO Buffer *)
IF bOut_Hem_CycleCompleted AND bStateFirstScan THEN
    arSPC_ThicknessHistory_mm[iSPC_BufferIndex] := rOut_Quality_FinalThickness_mm;
    arSPC_FlushnessHistory_mm[iSPC_BufferIndex] := rOut_Quality_HemFlushness_mm;
    iSPC_BufferIndex := (iSPC_BufferIndex MOD 50) + 1;
    IF iSPC_PopulatedSamples < 50 THEN
        iSPC_PopulatedSamples := iSPC_PopulatedSamples + 1;
    END_IF;
END_IF;

(* Step 7.2: Online Arithmetic Mean and Sample Standard Deviation Evaluation *)
IF iSPC_PopulatedSamples >= 5 THEN
    rSPC_ThicknessSum := 0.0;
    rSPC_ThicknessSumSq := 0.0;
    rSPC_FlushnessSum := 0.0;
    rSPC_FlushnessSumSq := 0.0;
    FOR iIdx_k := 1 TO iSPC_PopulatedSamples DO
        rSPC_ThicknessSum := rSPC_ThicknessSum + arSPC_ThicknessHistory_mm[iIdx_k];
        rSPC_FlushnessSum := rSPC_FlushnessSum + arSPC_FlushnessHistory_mm[iIdx_k];
    END_FOR;
    rOut_SPC_Thickness_Mean_mm := rSPC_ThicknessSum / INT_TO_REAL(iSPC_PopulatedSamples);
    rOut_SPC_Flushness_Mean_mm := rSPC_FlushnessSum / INT_TO_REAL(iSPC_PopulatedSamples);

    FOR iIdx_k := 1 TO iSPC_PopulatedSamples DO
        rTmp_A := arSPC_ThicknessHistory_mm[iIdx_k] - rOut_SPC_Thickness_Mean_mm;
        rSPC_ThicknessSumSq := rSPC_ThicknessSumSq + (rTmp_A * rTmp_A);
        rTmp_B := arSPC_FlushnessHistory_mm[iIdx_k] - rOut_SPC_Flushness_Mean_mm;
        rSPC_FlushnessSumSq := rSPC_FlushnessSumSq + (rTmp_B * rTmp_B);
    END_FOR;
    rOut_SPC_Thickness_StdDev_mm := SQRT(rSPC_ThicknessSumSq / INT_TO_REAL(MAX(1, iSPC_PopulatedSamples - 1)));
    rOut_SPC_Thickness_StdDev_mm := MAX(0.005, rOut_SPC_Thickness_StdDev_mm);
    rOut_SPC_Flushness_StdDev_mm := SQRT(rSPC_FlushnessSumSq / INT_TO_REAL(MAX(1, iSPC_PopulatedSamples - 1)));
    rOut_SPC_Flushness_StdDev_mm := MAX(0.005, rOut_SPC_Flushness_StdDev_mm);

    (* Process Capability Indices Cp & Cpk for Hem Thickness *)
    rOut_SPC_Thickness_Cp := (rSPC_ThicknessUSL_mm - rSPC_ThicknessLSL_mm) / (6.0 * rOut_SPC_Thickness_StdDev_mm);
    rTmp_A := (rSPC_ThicknessUSL_mm - rOut_SPC_Thickness_Mean_mm) / (3.0 * rOut_SPC_Thickness_StdDev_mm);
    rTmp_B := (rOut_SPC_Thickness_Mean_mm - rSPC_ThicknessLSL_mm) / (3.0 * rOut_SPC_Thickness_StdDev_mm);
    rOut_SPC_Thickness_Cpk := MIN(rTmp_A, rTmp_B);

    (* Process Capability Indices Cp & Cpk for Body Flushness *)
    rOut_SPC_Flushness_Cp := (rSPC_FlushnessUSL_mm - rSPC_FlushnessLSL_mm) / (6.0 * rOut_SPC_Flushness_StdDev_mm);
    rTmp_A := (rSPC_FlushnessUSL_mm - rOut_SPC_Flushness_Mean_mm) / (3.0 * rOut_SPC_Flushness_StdDev_mm);
    rTmp_B := (rOut_SPC_Flushness_Mean_mm - rSPC_FlushnessLSL_mm) / (3.0 * rOut_SPC_Flushness_StdDev_mm);
    rOut_SPC_Flushness_Cpk := MIN(rTmp_A, rTmp_B);

    (* Nelson Rule 1: One Sample Outside 3-Sigma Control Limits *)
    bSPC_NelsonRule1_Thickness := (rOut_Quality_FinalThickness_mm > (rOut_SPC_Thickness_Mean_mm + (3.0 * rOut_SPC_Thickness_StdDev_mm))) OR
                                  (rOut_Quality_FinalThickness_mm < (rOut_SPC_Thickness_Mean_mm - (3.0 * rOut_SPC_Thickness_StdDev_mm)));
    bSPC_NelsonRule1_Flushness := (rOut_Quality_HemFlushness_mm > (rOut_SPC_Flushness_Mean_mm + (3.0 * rOut_SPC_Flushness_StdDev_mm))) OR
                                  (rOut_Quality_HemFlushness_mm < (rOut_SPC_Flushness_Mean_mm - (3.0 * rOut_SPC_Flushness_StdDev_mm)));

    bOut_SPC_OutOfControl_Alarm := bSPC_NelsonRule1_Thickness OR bSPC_NelsonRule1_Flushness OR
                                   (rOut_SPC_Thickness_Cpk < 1.33) OR (rOut_SPC_Flushness_Cpk < 1.33);
END_IF;

(* Step 7.3: 32-Bit Industrial Telemetry Word Bit-Packing *)
(* StatusWord1: Master Operating States *)
dOut_StatusWord1 := 16#00000000;
IF bIn_SystemEnable THEN dOut_StatusWord1 := dOut_StatusWord1 OR 16#00000001; END_IF;
IF (iState_PackML = cPACKML_EXECUTE) THEN dOut_StatusWord1 := dOut_StatusWord1 OR 16#00000002; END_IF;
IF bOut_Hem_Pass1_PreHemActive THEN dOut_StatusWord1 := dOut_StatusWord1 OR 16#00000004; END_IF;
IF bOut_Hem_Pass2_InterHemActive THEN dOut_StatusWord1 := dOut_StatusWord1 OR 16#00000008; END_IF;
IF bOut_Hem_Pass3_FinalHemActive THEN dOut_StatusWord1 := dOut_StatusWord1 OR 16#00000010; END_IF;
IF bOut_Hem_InspectionActive THEN dOut_StatusWord1 := dOut_StatusWord1 OR 16#00000020; END_IF;
IF bOut_Hem_CycleCompleted THEN dOut_StatusWord1 := dOut_StatusWord1 OR 16#00000040; END_IF;
IF bOut_FT_ContactEstablished THEN dOut_StatusWord1 := dOut_StatusWord1 OR 16#00000080; END_IF;
IF bOut_Robot_PathCorrectionValid THEN dOut_StatusWord1 := dOut_StatusWord1 OR 16#00000100; END_IF;
IF bOut_Mastic_SnuffValveCmd THEN dOut_StatusWord1 := dOut_StatusWord1 OR 16#00000200; END_IF;
IF bOut_Quality_PartPass THEN dOut_StatusWord1 := dOut_StatusWord1 OR 16#00000400; END_IF;
IF bOut_Quality_PartRework THEN dOut_StatusWord1 := dOut_StatusWord1 OR 16#00000800; END_IF;
IF bOut_Quality_PartScrap THEN dOut_StatusWord1 := dOut_StatusWord1 OR 16#00001000; END_IF;
IF bOut_SPC_OutOfControl_Alarm THEN dOut_StatusWord1 := dOut_StatusWord1 OR 16#00002000; END_IF;

(* StatusWord2: Fixture & Subsystem Bits *)
dOut_StatusWord2 := SHL(INT_TO_DWORD(iState_PackML), 0) OR SHL(INT_TO_DWORD(iSubState_Hem), 8);
IF bIn_Anvil_PartPresent_Datum1 THEN dOut_StatusWord2 := dOut_StatusWord2 OR 16#00010000; END_IF;
IF bIn_Anvil_PartPresent_Datum2 THEN dOut_StatusWord2 := dOut_StatusWord2 OR 16#00020000; END_IF;
IF bIn_Anvil_PartPresent_Datum3 THEN dOut_StatusWord2 := dOut_StatusWord2 OR 16#00040000; END_IF;
IF bIn_Anvil_PartPresent_Datum4 THEN dOut_StatusWord2 := dOut_StatusWord2 OR 16#00080000; END_IF;
IF bIn_Anvil_ClampsFullyClosed THEN dOut_StatusWord2 := dOut_StatusWord2 OR 16#00100000; END_IF;
IF bIn_Anvil_ClampsFullyOpened THEN dOut_StatusWord2 := dOut_StatusWord2 OR 16#00200000; END_IF;
IF bIn_Roller_ToolChangerLocked THEN dOut_StatusWord2 := dOut_StatusWord2 OR 16#00400000; END_IF;

(* SafetyWord: SIF Cat 4 / PL e Status *)
dOut_SafetyWord := 16#00000000;
IF bSIF_EStop_Qualified THEN dOut_SafetyWord := dOut_SafetyWord OR 16#00000001; END_IF;
IF bSIF_Door_Qualified THEN dOut_SafetyWord := dOut_SafetyWord OR 16#00000002; END_IF;
IF bSIF_LightCurtain_Qualified THEN dOut_SafetyWord := dOut_SafetyWord OR 16#00000004; END_IF;
IF bSIF_LaserScanner_Qualified THEN dOut_SafetyWord := dOut_SafetyWord OR 16#00000008; END_IF;
IF bSIF_RobotSLS_Qualified THEN dOut_SafetyWord := dOut_SafetyWord OR 16#00000010; END_IF;
IF bSIF_MasterSafetyTripLatch THEN dOut_SafetyWord := dOut_SafetyWord OR 16#00000020; END_IF;
IF bOut_SIF_CrossFaultDetected THEN dOut_SafetyWord := dOut_SafetyWord OR 16#00000040; END_IF;
IF bOut_SIF_STO_Tripped THEN dOut_SafetyWord := dOut_SafetyWord OR 16#00000080; END_IF;

(* DiagnosticsWord: TMR Degradation & MPC Cost *)
dOut_DiagnosticsWord := SHL(INT_TO_DWORD(aiTMR_DegradedMode[1]), 0) OR
                         SHL(INT_TO_DWORD(aiTMR_DegradedMode[2]), 4) OR
                         SHL(INT_TO_DWORD(aiTMR_DegradedMode[3]), 8) OR
                         SHL(INT_TO_DWORD(aiTMR_DegradedMode[4]), 12) OR
                         SHL(INT_TO_DWORD(aiTMR_DegradedMode[5]), 16) OR
                         SHL(INT_TO_DWORD(aiTMR_DegradedMode[6]), 20) OR
                         SHL(INT_TO_DWORD(aiTMR_DegradedMode[7]), 24);

END_FUNCTION_BLOCK
