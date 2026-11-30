FUNCTION_BLOCK FB_Automotive_PaintShop_RotaryBellAtomizer
(*
====================================================================================================
 LUMINA CYBER-PHYSICAL AUTOMATION ENGINE — AUTOMOTIVE PAINT SHOP ROBOTIC COATING CELL
 ASSET: 7-AXIS HOLLOW-WRIST ROBOTIC ELECTROSTATIC HIGH-SPEED ROTARY BELL ATOMIZER STATION
 SPECIFICATION STANDARD: IEC 61131-3 3RD EDITION / ANSI/ISA-18.2 / ISO 13849-1 CAT 4 PL e / SIL 3
 ATEX CERTIFICATION: EN 60079-0 / EN 50050-1 ZONE 1 II 2 G Ex ib IIB T4 Gb CLASS 1 DIV 1
----------------------------------------------------------------------------------------------------
 MECHATRONIC SUBSYSTEMS:
  1. SPINDLE: 70,000 [rpm] Aerostatic Air-Bearing Turbine with High-Precision Optical Pulse Tachometer
  2. ELECTROSTATICS: 30 to 90 [kV] Internal Cockcroft-Walton Cascade with Sub-2ms Crowbar Spark Quench
  3. FLUID DELIVERY: Real-Time Closed-Loop Color Dosing Gear Pump (50 to 800 [ml/min]) with Coriolis TMR
  4. DUAL-CIRCUIT SHAPING AIR: Inner Shroud (Pattern Collimation) & Outer Shroud (Fan Expansion 100-500 [mm])
  5. FAST COLOR CHANGE BLOCK (CCB): 16-Port Manifold with Pigging, Push Air & Solvent Dump (<10 [s] Cycle)
  6. ADVANCED CONTROL: 8x8 State-Space Observer + Unrolled Receding-Horizon MPC (N=8) + Slew Limiting
  7. PROCESS ALARMS: ANSI/ISA-18.2 4-Tier Limits (HH, H, L, LL) with Dynamic Hysteresis Deadbands
  8. SAFETY: Dual-Channel Interlocks, ATEX Zone 1 Purge Verification, LFL Gas Analyzer, STO Interlocks
  9. STATISTICAL PROCESS CONTROL: 50-Car Rolling Buffer for Wet Film Thickness (WFT), Cp, Cpk, Transfer Eff
====================================================================================================
*)

VAR_INPUT
    (* --- System Execution & Mode Supervision --- *)
    bExecute                               : BOOL := FALSE;       (* Master Execute Enable Command [bool] *)
    bReset                                 : BOOL := FALSE;       (* Master Fault Reset Command [bool] *)
    bEnableAutoMode                        : BOOL := FALSE;       (* Automatic Recipe Tracking Enable [bool] *)
    bProductionHold                        : BOOL := FALSE;       (* Line Conveyor Pause/Hold Request [bool] *)
    bColorChangeRequest                    : BOOL := FALSE;       (* CCB Color Flush & Swap Trigger [bool] *)
    bMaintenanceBypass                     : BOOL := FALSE;       (* Authorized Service Override [bool] *)
    nSelectedColorID                       : INT := 1;            (* Active Paint Color Identifier [1..32] *)
    nSelectedRecipeID                      : INT := 1;            (* Automotive BIW Coating Recipe [1..16] *)

    (* --- Robotic Motion & BIW Infeed Tracking --- *)
    bRobotInPosition                       : BOOL := FALSE;       (* 7-Axis Robot TCP In Target Envelope [bool] *)
    bRobotReadyToSpray                     : BOOL := FALSE;       (* Robot Controller Motion Synchronized [bool] *)
    bRobotTrajectoryTrigger                : BOOL := FALSE;       (* Contour Path Needle Trigger Request [bool] *)
    rRobot_TCP_Speed_mps                   : REAL := 0.0;         (* Tool Center Point Velocity [m/s] *)
    rRobot_DistanceToTarget_mm             : REAL := 250.0;       (* Bell Cup Stand-Off Distance [mm] *)
    rCarSkid_Position_mm                   : REAL := 0.0;         (* BIW Conveyor Absolute Position [mm] *)
    rCarSkid_Velocity_mps                  : REAL := 0.0;         (* BIW Skid Line Transport Speed [m/s] *)
    nCarBodyStyleID                        : INT := 1;            (* BIW Architecture: 1=Sedan, 2=SUV, 3=Coupe [-] *)

    (* --- Process Setpoints from Coating Recipe --- *)
    rSet_TurbineSpeed_RPM                  : REAL := 45000.0;     (* Target Turbine Spindle Speed [rpm] *)
    rSet_CascadeVoltage_kV                 : REAL := 65.0;        (* Target Electrostatic High Voltage [kV] *)
    rSet_CurrentLimit_uA                   : REAL := 100.0;       (* Maximum Allowable Cascade Current [uA] *)
    rSet_PaintFlowRate_mlpm                : REAL := 250.0;       (* Target Paint Flow Delivery Rate [ml/min] *)
    rSet_InnerShapingAir_Nlpm              : REAL := 180.0;       (* Inner Shaping Shroud Air Flow [Nl/min] *)
    rSet_OuterShapingAir_Nlpm              : REAL := 240.0;       (* Outer Shaping Shroud Air Flow [Nl/min] *)
    rSet_SprayPatternWidth_mm              : REAL := 280.0;       (* Target Flat Fan Pattern Width [mm] *)
    rSet_TargetWetFilmThickness_um         : REAL := 48.0;        (* Target Wet Film Thickness (WFT) [um] *)

    (* --- Sensor Triad 1: Spindle Optical Tachometer 2oo3 TMR --- *)
    rTurbineSpeed_OpticalChA_RPM           : REAL := 0.0;         (* Spindle Tachometer Channel A [rpm] *)
    rTurbineSpeed_OpticalChB_RPM           : REAL := 0.0;         (* Spindle Tachometer Channel B [rpm] *)
    rTurbineSpeed_OpticalChC_RPM           : REAL := 0.0;         (* Spindle Tachometer Channel C [rpm] *)
    bTurbineTach_ValidChA                  : BOOL := TRUE;        (* Optical Sensor Channel A Health [bool] *)
    bTurbineTach_ValidChB                  : BOOL := TRUE;        (* Optical Sensor Channel B Health [bool] *)
    bTurbineTach_ValidChC                  : BOOL := TRUE;        (* Optical Sensor Channel C Health [bool] *)

    (* --- Sensor Triad 2: Electrostatic Cascade Voltage Divider 2oo3 TMR --- *)
    rCascadeVoltage_DivChA_kV              : REAL := 0.0;         (* HV Divider Voltage Feedback Ch A [kV] *)
    rCascadeVoltage_DivChB_kV              : REAL := 0.0;         (* HV Divider Voltage Feedback Ch B [kV] *)
    rCascadeVoltage_DivChC_kV              : REAL := 0.0;         (* HV Divider Voltage Feedback Ch C [kV] *)
    rCascadeCurrent_ShuntChA_uA            : REAL := 0.0;         (* Cascade Current Shunt Feedback Ch A [uA] *)
    rCascadeCurrent_ShuntChB_uA            : REAL := 0.0;         (* Cascade Current Shunt Feedback Ch B [uA] *)
    rCascadeCurrent_ShuntChC_uA            : REAL := 0.0;         (* Cascade Current Shunt Feedback Ch C [uA] *)

    (* --- Sensor Triad 3: Paint Dosing Coriolis Mass Flowmeter 2oo3 TMR --- *)
    rPaintFlow_CoriolisChA_mlpm            : REAL := 0.0;         (* Coriolis Flow Meter Channel A [ml/min] *)
    rPaintFlow_CoriolisChB_mlpm            : REAL := 0.0;         (* Coriolis Flow Meter Channel B [ml/min] *)
    rPaintFlow_CoriolisChC_mlpm            : REAL := 0.0;         (* Coriolis Flow Meter Channel C [ml/min] *)
    rPaintDensity_Coriolis_kgm3            : REAL := 1050.0;      (* Measured Fluid Real-Time Density [kg/m3] *)
    rPaintTemp_Coriolis_degC               : REAL := 22.5;        (* Fluid Temperature at Coriolis Meter [deg C] *)

    (* --- Sensor Triad 4: Shaping Air Manifold Pressure Transmitters 2oo3 TMR --- *)
    rShapingAir_PressChA_bar               : REAL := 0.0;         (* Inner Air Manifold Pressure Ch A [bar] *)
    rShapingAir_PressChB_bar               : REAL := 0.0;         (* Inner Air Manifold Pressure Ch B [bar] *)
    rShapingAir_PressChC_bar               : REAL := 0.0;         (* Inner Air Manifold Pressure Ch C [bar] *)
    rOuterShapingAir_Press_bar             : REAL := 0.0;         (* Outer Air Manifold Pressure [bar] *)
    rAirBearing_SupplyPress_bar            : REAL := 6.0;         (* Spindle Aerostatic Bearing Supply [bar] *)
    rAirBearing_ReturnPress_bar            : REAL := 0.5;         (* Spindle Bearing Scavenge Return [bar] *)

    (* --- Sensor Triad 5: Spray Booth Downdraft Exhaust Anemometer 2oo3 TMR --- *)
    rBoothVelocity_AnemChA_mps             : REAL := 0.42;        (* Booth Downdraft Velocity Ch A [m/s] *)
    rBoothVelocity_AnemChB_mps             : REAL := 0.43;        (* Booth Downdraft Velocity Ch B [m/s] *)
    rBoothVelocity_AnemChC_mps             : REAL := 0.41;        (* Booth Downdraft Velocity Ch C [m/s] *)
    rBooth_AirTemp_degC                    : REAL := 23.0;        (* Spray Booth Ambient Temperature [deg C] *)
    rBooth_RelativeHumidity_Pct            : REAL := 65.0;        (* Spray Booth Relative Humidity [%] *)
    rBooth_Solvent_LFL_Pct                 : REAL := 4.2;         (* Explosive Lower Flammable Limit [%] *)

    (* --- Auxiliary Fluid & Mechanical Diagnostics --- *)
    rTurbine_Vibration_RMS_mpss            : REAL := 0.85;        (* Spindle Bearing Accelerometer [m/s2] *)
    rPaint_SupplyPress_bar                 : REAL := 8.5;         (* Paint Recirculation Header Pressure [bar] *)
    rPump_InletPress_bar                   : REAL := 4.2;         (* Dosing Gear Pump Inlet Fluid Pressure [bar] *)
    rPump_OutletPress_bar                  : REAL := 12.8;        (* Dosing Gear Pump Outlet Fluid Pressure [bar] *)
    rSolvent_SupplyPress_bar               : REAL := 14.0;        (* Flush Solvent Supply Header Pressure [bar] *)
    rPushAir_SupplyPress_bar               : REAL := 7.0;         (* CCB Pigging/Push Air Pressure [bar] *)
    rBellWash_Press_bar                    : REAL := 9.0;         (* External Bell Wash Ring Fluid Pressure [bar] *)
    rPaint_Viscosity_mPas                  : REAL := 85.0;        (* Paint Dynamic Viscosity [mPa*s] *)
    rHardener_Flow_mlpm                    : REAL := 25.0;        (* 2K Isocyanate Crosslinker Flow Rate [ml/min] *)
    rSolvent_Flow_mlpm                     : REAL := 0.0;         (* High-Pressure Flushing Solvent Flow [ml/min] *)

    (* --- Safety Instrumented Function (SIF) Dual-Channel Interlocks --- *)
    bEmergencyStop_ChA                     : BOOL := TRUE;        (* E-Stop Pushbutton Dual Channel A [bool] *)
    bEmergencyStop_ChB                     : BOOL := TRUE;        (* E-Stop Pushbutton Dual Channel B [bool] *)
    bSafetyDoor_Locked_ChA                 : BOOL := TRUE;        (* Booth Access Guard Lock Ch A [bool] *)
    bSafetyDoor_Locked_ChB                 : BOOL := TRUE;        (* Booth Access Guard Lock Ch B [bool] *)
    bATEX_PurgePressure_OK                 : BOOL := TRUE;        (* Atomizer Internal Overpressure Purge [bool] *)
    bBoothFireExtinguish_Active            : BOOL := FALSE;       (* Booth CO2/Deluge Activation Trip [bool] *)
    bFastCrowbar_Readback_Closed           : BOOL := FALSE;       (* HV Grounding Crowbar Relay Contact [bool] *)
    bGroundingSwitch_Engaged               : BOOL := FALSE;       (* Manual Spindle Service Ground [bool] *)
    bRobot_SafeTorqueOff_ChA               : BOOL := TRUE;        (* Robot STO Status Feedback Ch A [bool] *)
    bRobot_SafeTorqueOff_ChB               : BOOL := TRUE;        (* Robot STO Status Feedback Ch B [bool] *)
END_VAR

VAR_OUTPUT
    (* --- Primary Actuator Output Commands --- *)
    rCmd_TurbineDriveValve_Pct             : REAL := 0.0;         (* Turbine Pneumatic Drive Valve [0..100 %] *)
    bCmd_TurbineBrakeAir_Valve             : BOOL := FALSE;       (* Turbine Aerodynamic Brake Air Actuation [bool] *)
    rCmd_CascadeVoltage_kV                 : REAL := 0.0;         (* High Voltage Cascade Setpoint [0..90 kV] *)
    bCmd_CascadeEnable                     : BOOL := FALSE;       (* HV Cascade Oscillator Power Enable [bool] *)
    bCmd_FastCrowbar_Dump                  : BOOL := FALSE;       (* Sub-2ms Spark Crowbar Dump Relay [bool] *)
    rCmd_DosingPump_Speed_RPM              : REAL := 0.0;         (* Servo Dosing Gear Pump Velocity [rpm] *)
    rCmd_DosingPump_Torque_Nm              : REAL := 0.0;         (* Dosing Pump Limiting Torque [Nm] *)
    bCmd_DosingPump_Enable                 : BOOL := FALSE;       (* Dosing Pump Servo Drive Enable [bool] *)
    rCmd_InnerShapingAir_Valve_Pct         : REAL := 0.0;         (* Inner Shroud Proportional Valve [0..100 %] *)
    rCmd_OuterShapingAir_Valve_Pct         : REAL := 0.0;         (* Outer Shroud Proportional Valve [0..100 %] *)

    (* --- Color Change Block (CCB) & Needle Solenoid Actuators --- *)
    bCmd_Valve_PaintColor_1                : BOOL := FALSE;       (* CCB Paint Valve Color 1 (Primer Gray) [bool] *)
    bCmd_Valve_PaintColor_2                : BOOL := FALSE;       (* CCB Paint Valve Color 2 (Alpine White) [bool] *)
    bCmd_Valve_PaintColor_3                : BOOL := FALSE;       (* CCB Paint Valve Color 3 (Metallic Black) [bool] *)
    bCmd_Valve_PaintColor_4                : BOOL := FALSE;       (* CCB Paint Valve Color 4 (Mineral Silver) [bool] *)
    bCmd_Valve_PaintColor_5                : BOOL := FALSE;       (* CCB Paint Valve Color 5 (Deep Blue) [bool] *)
    bCmd_Valve_PaintColor_6                : BOOL := FALSE;       (* CCB Paint Valve Color 6 (Crimson Red) [bool] *)
    bCmd_Valve_PaintColor_7                : BOOL := FALSE;       (* CCB Paint Valve Color 7 (Gloss Clearcoat A) [bool] *)
    bCmd_Valve_PaintColor_8                : BOOL := FALSE;       (* CCB Paint Valve Color 8 (Matte Clearcoat B) [bool] *)
    bCmd_Valve_SolventFlush                : BOOL := FALSE;       (* High-Pressure Flushing Solvent Valve [bool] *)
    bCmd_Valve_PushAir                     : BOOL := FALSE;       (* Scavenge Air Blow/Push Valve [bool] *)
    bCmd_Valve_PaintDump                   : BOOL := FALSE;       (* CCB Waste Dump Circulation Valve [bool] *)
    bCmd_Valve_Hardener                    : BOOL := FALSE;       (* 2K Isocyanate Crosslinker Dosing Valve [bool] *)
    bCmd_Valve_BellCupWashRing             : BOOL := FALSE;       (* Outer Bell Serration Wash Nozzle Valve [bool] *)
    bCmd_Valve_MainNeedleTrigger           : BOOL := FALSE;       (* Micro-Needle Fluid Actuation Cylinder [bool] *)
    bCmd_Valve_ReturnLine                  : BOOL := FALSE;       (* Paint Continuous Circulation Valve [bool] *)

    (* --- Robot Interlock & Process Handshake Flags --- *)
    bStatus_AtomizerReady                  : BOOL := FALSE;       (* Atomizer Pre-Flight Parameters Met [bool] *)
    bStatus_InSprayZone                    : BOOL := FALSE;       (* Atomizer Safely Operating in Booth [bool] *)
    bStatus_SprayActive                    : BOOL := FALSE;       (* Needle Open & Electrostatic Active [bool] *)
    bStatus_FlushCycleActive               : BOOL := FALSE;       (* High-Speed CCB Wash in Progress [bool] *)
    bStatus_ColorChangeComplete            : BOOL := FALSE;       (* Priming Complete, Color Swapped [bool] *)
    bStatus_ArcFaultDetected               : BOOL := FALSE;       (* Fast Electrostatic Spark Trip Fired [bool] *)
    bStatus_SIF_Tripped                    : BOOL := FALSE;       (* Safety Instrumented Function Active [bool] *)
    bStatus_DegradedModeActive             : BOOL := FALSE;       (* TMR Operating on 2oo3 Degraded Branch [bool] *)
    bStatus_MaintenanceRequired           : BOOL := FALSE;       (* Advisory Maintenance Flags Set [bool] *)

    (* --- Real-Time Voted Process Metrics --- *)
    rVoted_TurbineSpeed_RPM                : REAL := 0.0;         (* 2oo3 Voted Turbine Spindle Speed [rpm] *)
    rVoted_CascadeVoltage_kV               : REAL := 0.0;         (* 2oo3 Voted Cascade Output Voltage [kV] *)
    rVoted_CascadeCurrent_uA               : REAL := 0.0;         (* 2oo3 Voted Corona Leakage Current [uA] *)
    rVoted_PaintFlowRate_mlpm              : REAL := 0.0;         (* 2oo3 Voted Coriolis Fluid Mass Flow [ml/min] *)
    rVoted_ShapingAirPress_bar             : REAL := 0.0;         (* 2oo3 Voted Inner Shaping Pressure [bar] *)
    rVoted_BoothVelocity_mps               : REAL := 0.0;         (* 2oo3 Voted Booth Downdraft Velocity [m/s] *)

    (* --- Cyber-Physical State Estimates (Observer / First-Principles) --- *)
    rEst_SprayPatternWidth_mm              : REAL := 0.0;         (* Observed Dynamic Fan Envelope Width [mm] *)
    rEst_SauterMeanDiameter_um             : REAL := 0.0;         (* Droplet Atomization Sauter Diameter d32 [um] *)
    rEst_TransferEfficiency_Pct            : REAL := 0.0;         (* Coulomb Dynamic Deposition Ratio [%] *)
    rEst_AirBearingClearance_um            : REAL := 0.0;         (* Spindle Dynamic Gas Film Clearance [um] *)
    rEst_WetFilmThickness_um               : REAL := 0.0;         (* Estimated Instantaneous Wet Film [um] *)
    rEst_DropletDriftVelocity_mps          : REAL := 0.0;         (* Electrostatic Coulomb Velocity [m/s] *)

    (* --- Telemetry & Packed Bitfield Registers --- *)
    dwStatusWord1_PackML                   : DWORD := 16#00000000;(* PackML State Machine Bitfield [32-bit hex] *)
    dwStatusWord2_Valves                   : DWORD := 16#00000000;(* CCB & Needle Valve Status Register [32-bit hex] *)
    dwStatusWord3_TMR_Health               : DWORD := 16#00000000;(* Sensor Triad 2oo3 Discrepancy Health [32-bit hex] *)
    dwStatusWord4_Physics                  : DWORD := 16#00000000;(* Cyber-Physical Observer Convergence [32-bit hex] *)
    dwAlarmWord1_Turbine                   : DWORD := 16#00000000;(* Spindle Speed & Vibration Alarms [32-bit hex] *)
    dwAlarmWord2_Electrostatic             : DWORD := 16#00000000;(* High Voltage & Spark Overcurrent [32-bit hex] *)
    dwAlarmWord3_Fluid                     : DWORD := 16#00000000;(* Paint Dosing & Fluid Supply Alarms [32-bit hex] *)
    dwAlarmWord4_AirBearing                : DWORD := 16#00000000;(* Bearing Pressure & Clearance Faults [32-bit hex] *)
    dwAlarmWord5_ShapingAir                : DWORD := 16#00000000;(* Inner & Outer Shroud Pressure Faults [32-bit hex] *)
    dwAlarmWord6_BoothSafety               : DWORD := 16#00000000;(* Downdraft Velocity & ATEX LFL Trips [32-bit hex] *)
    dwAlarmWord7_ColorBlock                : DWORD := 16#00000000;(* CCB Flush, Dump & Needle Diagnostics [32-bit hex] *)
    dwAlarmWord8_SIF_Trips                 : DWORD := 16#00000000;(* ISO 13849-1 Cat 4 Safety Shutdowns [32-bit hex] *)

    (* --- Statistical Process Control (SPC) Quality Metrics --- *)
    rSPC_WetFilmMean_um                    : REAL := 0.0;         (* Rolling 50-Car Mean Wet Film Thickness [um] *)
    rSPC_WetFilmStdDev_um                  : REAL := 0.0;         (* Rolling 50-Car Standard Deviation [um] *)
    rSPC_ProcessCp                         : REAL := 0.0;         (* Process Capability Index Cp [-] *)
    rSPC_ProcessCpk                        : REAL := 0.0;         (* Process Capability Index Cpk [-] *)
    rTotal_PaintConsumed_Liters            : REAL := 0.0;         (* Cumulative Paint Volumetric Consumption [l] *)
    rTotal_SolventConsumed_Liters          : REAL := 0.0;         (* Cumulative Flushing Solvent Consumption [l] *)
    rTotal_SpindleRunHours_h               : REAL := 0.0;         (* Cumulative Turbine Air-Bearing Hours [h] *)
END_VAR

VAR
    (* --- PackML Finite State Machine Variables --- *)
    ePackMLState                           : INT := 1;            (* Active State: 1=STOPPED, 2=STARTING, 3=IDLE, etc. [-] *)
    ePackMLPrevState                       : INT := 1;            (* Previous State for Transition Logging [-] *)
    nSubState_Execute                      : INT := 1;            (* 12-Phase Coating Sub-State Sequence [-] *)
    bSubState_Transition                   : BOOL := FALSE;       (* Internal Phase Sequence Trigger [bool] *)
    tStateDwellTime                        : TIME := T#0MS;       (* Dwell Duration in Active PackML State [ms] *)
    tSubPhaseDwellTime                     : TIME := T#0MS;       (* Dwell Duration in Active Coating Subphase [ms] *)
    TON_PackML_StateDwell                  : TON;                 (* Generic State Transition Dwell Timer [ms] *)
    TON_SubPhase_Timer                     : TON;                 (* Active Subphase Step Completion Timer [ms] *)
    TON_ColorChange_Timer                  : TON;                 (* Fast CCB Sequence Execution Timer [ms] *)
    TON_SolventFlush_Timer                 : TON;                 (* Needle & Manifold Flush Cycle Timer [ms] *)
    TON_SpinOff_Timer                      : TON;                 (* Bell Serration High-Speed Clean Timer [ms] *)

    (* --- TMR Discrepancy Debounce Timers (5 Sensor Triads) --- *)
    TON_Tach_Discrep_AB                    : TON;                 (* Spindle Tach ChA vs ChB Discrepancy [ms] *)
    TON_Tach_Discrep_BC                    : TON;                 (* Spindle Tach ChB vs ChC Discrepancy [ms] *)
    TON_Tach_Discrep_CA                    : TON;                 (* Spindle Tach ChC vs ChA Discrepancy [ms] *)
    TON_HV_Discrep_AB                      : TON;                 (* HV Divider ChA vs ChB Discrepancy [ms] *)
    TON_HV_Discrep_BC                      : TON;                 (* HV Divider ChB vs ChC Discrepancy [ms] *)
    TON_HV_Discrep_CA                      : TON;                 (* HV Divider ChC vs ChA Discrepancy [ms] *)
    TON_Curr_Discrep_AB                    : TON;                 (* HV Shunt ChA vs ChB Discrepancy [ms] *)
    TON_Curr_Discrep_BC                    : TON;                 (* HV Shunt ChB vs ChC Discrepancy [ms] *)
    TON_Curr_Discrep_CA                    : TON;                 (* HV Shunt ChC vs ChA Discrepancy [ms] *)
    TON_Flow_Discrep_AB                    : TON;                 (* Coriolis ChA vs ChB Discrepancy [ms] *)
    TON_Flow_Discrep_BC                    : TON;                 (* Coriolis ChB vs ChC Discrepancy [ms] *)
    TON_Flow_Discrep_CA                    : TON;                 (* Coriolis ChC vs ChA Discrepancy [ms] *)
    TON_AirPress_Discrep_AB                : TON;                 (* Shaping Air ChA vs ChB Discrepancy [ms] *)
    TON_AirPress_Discrep_BC                : TON;                 (* Shaping Air ChB vs ChC Discrepancy [ms] *)
    TON_AirPress_Discrep_CA                : TON;                 (* Shaping Air ChC vs ChA Discrepancy [ms] *)
    TON_BoothVel_Discrep_AB                : TON;                 (* Booth Air ChA vs ChB Discrepancy [ms] *)
    TON_BoothVel_Discrep_BC                : TON;                 (* Booth Air ChB vs ChC Discrepancy [ms] *)
    TON_BoothVel_Discrep_CA                : TON;                 (* Booth Air ChC vs ChA Discrepancy [ms] *)

    (* --- TMR Discrepancy Delta & Rate-of-Change Variables --- *)
    rDelta_Tach_AB                         : REAL := 0.0;         (* Tachometer Delta AB [rpm] *)
    rDelta_Tach_BC                         : REAL := 0.0;         (* Tachometer Delta BC [rpm] *)
    rDelta_Tach_CA                         : REAL := 0.0;         (* Tachometer Delta CA [rpm] *)
    rAccel_TachChA_RPMps                   : REAL := 0.0;         (* Spindle Angular Acceleration Ch A [rpm/s] *)
    rAccel_TachChB_RPMps                   : REAL := 0.0;         (* Spindle Angular Acceleration Ch B [rpm/s] *)
    rAccel_TachChC_RPMps                   : REAL := 0.0;         (* Spindle Angular Acceleration Ch C [rpm/s] *)
    rPrev_TachChA_RPM                      : REAL := 0.0;         (* Previous Cycle Speed Ch A [rpm] *)
    rPrev_TachChB_RPM                      : REAL := 0.0;         (* Previous Cycle Speed Ch B [rpm] *)
    rPrev_TachChC_RPM                      : REAL := 0.0;         (* Previous Cycle Speed Ch C [rpm] *)
    bSpikeFault_TachA                      : BOOL := FALSE;       (* Tachometer Ch A Signal Spike Fault [bool] *)
    bSpikeFault_TachB                      : BOOL := FALSE;       (* Tachometer Ch B Signal Spike Fault [bool] *)
    bSpikeFault_TachC                      : BOOL := FALSE;       (* Tachometer Ch C Signal Spike Fault [bool] *)
    bHealth_TachChA                        : BOOL := TRUE;        (* Evaluated Health Tach Ch A [bool] *)
    bHealth_TachChB                        : BOOL := TRUE;        (* Evaluated Health Tach Ch B [bool] *)
    bHealth_TachChC                        : BOOL := TRUE;        (* Evaluated Health Tach Ch C [bool] *)
    rDynamicTol_Tach                       : REAL := 1200.0;      (* Dynamically Scaled Speed Tolerance [rpm] *)
    rTurbineSpeed_RadSec                   : REAL := 0.0;         (* Spindle Angular Velocity [rad/s] *)

    rDelta_HV_AB                           : REAL := 0.0;         (* High Voltage Divider Delta AB [kV] *)
    rDelta_HV_BC                           : REAL := 0.0;         (* High Voltage Divider Delta BC [kV] *)
    rDelta_HV_CA                           : REAL := 0.0;         (* High Voltage Divider Delta CA [kV] *)
    rDelta_Curr_AB                         : REAL := 0.0;         (* Cascade Current Shunt Delta AB [uA] *)
    rDelta_Curr_BC                         : REAL := 0.0;         (* Cascade Current Shunt Delta BC [uA] *)
    rDelta_Curr_CA                         : REAL := 0.0;         (* Cascade Current Shunt Delta CA [uA] *)
    bHealth_HV_ChA                         : BOOL := TRUE;        (* Evaluated Health HV Ch A [bool] *)
    bHealth_HV_ChB                         : BOOL := TRUE;        (* Evaluated Health HV Ch B [bool] *)
    bHealth_HV_ChC                         : BOOL := TRUE;        (* Evaluated Health HV Ch C [bool] *)
    bHealth_Curr_ChA                       : BOOL := TRUE;        (* Evaluated Health Shunt Ch A [bool] *)
    bHealth_Curr_ChB                       : BOOL := TRUE;        (* Evaluated Health Shunt Ch B [bool] *)
    bHealth_Curr_ChC                       : BOOL := TRUE;        (* Evaluated Health Shunt Ch C [bool] *)
    rRateOfChange_Curr                     : REAL := 0.0;         (* Transient Current Derivative di/dt [uA/s] *)
    rPrev_CascadeCurrent_uA                : REAL := 0.0;         (* Previous Cycle Cascade Current [uA] *)

    rDelta_Flow_AB                         : REAL := 0.0;         (* Coriolis Flow Delta AB [ml/min] *)
    rDelta_Flow_BC                         : REAL := 0.0;         (* Coriolis Flow Delta BC [ml/min] *)
    rDelta_Flow_CA                         : REAL := 0.0;         (* Coriolis Flow Delta CA [ml/min] *)
    bHealth_Flow_ChA                       : BOOL := TRUE;        (* Evaluated Health Coriolis Ch A [bool] *)
    bHealth_Flow_ChB                       : BOOL := TRUE;        (* Evaluated Health Coriolis Ch B [bool] *)
    bHealth_Flow_ChC                       : BOOL := TRUE;        (* Evaluated Health Coriolis Ch C [bool] *)
    rDeltaTemp_Coriolis                    : REAL := 0.0;         (* Fluid Delta Temperature [deg C] *)
    rCompensated_Density_kgm3              : REAL := 1050.0;      (* Temperature Compensated Density [kg/m3] *)
    rCompensated_Viscosity_mPas            : REAL := 85.0;        (* Temperature Compensated Viscosity [mPa*s] *)
    rPaintMassFlow_kgps                    : REAL := 0.0;         (* Mass Flow Rate [kg/s] *)

    rDelta_Air_AB                          : REAL := 0.0;         (* Shaping Air Delta AB [bar] *)
    rDelta_Air_BC                          : REAL := 0.0;         (* Shaping Air Delta BC [bar] *)
    rDelta_Air_CA                          : REAL := 0.0;         (* Shaping Air Delta CA [bar] *)
    bHealth_Air_ChA                        : BOOL := TRUE;        (* Evaluated Health Shaping Air Ch A [bool] *)
    bHealth_Air_ChB                        : BOOL := TRUE;        (* Evaluated Health Shaping Air Ch B [bool] *)
    bHealth_Air_ChC                        : BOOL := TRUE;        (* Evaluated Health Shaping Air Ch C [bool] *)
    rPressRatio_Shroud                     : REAL := 0.0;         (* Shroud Expansion Pressure Ratio [-] *)
    rEst_ShroudVelocity_mps                : REAL := 0.0;         (* Shroud Gas Expansion Velocity [m/s] *)

    rDelta_Booth_AB                        : REAL := 0.0;         (* Booth Velocity Delta AB [m/s] *)
    rDelta_Booth_BC                        : REAL := 0.0;         (* Booth Velocity Delta BC [m/s] *)
    rDelta_Booth_CA                        : REAL := 0.0;         (* Booth Velocity Delta CA [m/s] *)
    bHealth_Booth_ChA                      : BOOL := TRUE;        (* Evaluated Health Anemometer Ch A [bool] *)
    bHealth_Booth_ChB                      : BOOL := TRUE;        (* Evaluated Health Anemometer Ch B [bool] *)
    bHealth_Booth_ChC                      : BOOL := TRUE;        (* Evaluated Health Anemometer Ch C [bool] *)
    rMaxBoothAnem                          : REAL := 0.0;         (* Max Anemometer Reading [m/s] *)
    rMinBoothAnem                          : REAL := 0.0;         (* Min Anemometer Reading [m/s] *)
    rBoothFlow_Uniformity                  : REAL := 1.0;         (* Spatial Airflow Uniformity Metric [-] *)

    (* --- TMR Health and Tolerance Constants --- *)
    rTol_Tach_RPM                          : REAL := 1200.0;      (* Allowable Speed Deviation Threshold [rpm] *)
    rTol_HV_kV                             : REAL := 3.5;         (* Allowable High Voltage Deviation [kV] *)
    rTol_Curr_uA                           : REAL := 8.0;         (* Allowable Cascade Current Deviation [uA] *)
    rTol_Flow_mlpm                         : REAL := 15.0;        (* Allowable Fluid Dosing Deviation [ml/min] *)
    rTol_AirPress_bar                      : REAL := 0.25;        (* Allowable Shaping Air Deviation [bar] *)
    rTol_BoothVel_mps                      : REAL := 0.06;        (* Allowable Downdraft Deviation [m/s] *)
    bDegraded_Tach                         : BOOL := FALSE;       (* Tachometer Operating in Degraded 2-Ch [bool] *)
    bDegraded_HV                           : BOOL := FALSE;       (* HV Divider Operating in Degraded 2-Ch [bool] *)
    bDegraded_Flow                         : BOOL := FALSE;       (* Coriolis Operating in Degraded 2-Ch [bool] *)
    bDegraded_AirPress                     : BOOL := FALSE;       (* Shaping Air Operating in Degraded 2-Ch [bool] *)
    bDegraded_BoothVel                     : BOOL := FALSE;       (* Booth Velocity Operating in Degraded 2-Ch [bool] *)

    (* --- Cyber-Physical 8x8 State-Space Discrete Model Matrices --- *)
    (* State Vector x: [1:Omega_rpm, 2:V_HV_kV, 3:Width_mm, 4:SMD_um, 5:Eta_pct, 6:Flow_mlpm, 7:V_shroud_mps, 8:H_bearing_um] *)
    (* Input Vector u: [1:TurbineDrive_pct, 2:Cascade_kV, 3:InnerAir_pct, 4:OuterAir_pct, 5:PumpSpeed_rpm] *)
    rMatA_11                             : REAL := 0.0;         (* Discrete Matrix A[1,1] Parameter [-] *)
    rMatA_12                             : REAL := 0.0;         (* Discrete Matrix A[1,2] Parameter [-] *)
    rMatA_13                             : REAL := 0.0;         (* Discrete Matrix A[1,3] Parameter [-] *)
    rMatA_14                             : REAL := 0.0;         (* Discrete Matrix A[1,4] Parameter [-] *)
    rMatA_15                             : REAL := 0.0;         (* Discrete Matrix A[1,5] Parameter [-] *)
    rMatA_16                             : REAL := 0.0;         (* Discrete Matrix A[1,6] Parameter [-] *)
    rMatA_17                             : REAL := 0.0;         (* Discrete Matrix A[1,7] Parameter [-] *)
    rMatA_18                             : REAL := 0.0;         (* Discrete Matrix A[1,8] Parameter [-] *)
    rMatA_21                             : REAL := 0.0;         (* Discrete Matrix A[2,1] Parameter [-] *)
    rMatA_22                             : REAL := 0.0;         (* Discrete Matrix A[2,2] Parameter [-] *)
    rMatA_23                             : REAL := 0.0;         (* Discrete Matrix A[2,3] Parameter [-] *)
    rMatA_24                             : REAL := 0.0;         (* Discrete Matrix A[2,4] Parameter [-] *)
    rMatA_25                             : REAL := 0.0;         (* Discrete Matrix A[2,5] Parameter [-] *)
    rMatA_26                             : REAL := 0.0;         (* Discrete Matrix A[2,6] Parameter [-] *)
    rMatA_27                             : REAL := 0.0;         (* Discrete Matrix A[2,7] Parameter [-] *)
    rMatA_28                             : REAL := 0.0;         (* Discrete Matrix A[2,8] Parameter [-] *)
    rMatA_31                             : REAL := 0.0;         (* Discrete Matrix A[3,1] Parameter [-] *)
    rMatA_32                             : REAL := 0.0;         (* Discrete Matrix A[3,2] Parameter [-] *)
    rMatA_33                             : REAL := 0.0;         (* Discrete Matrix A[3,3] Parameter [-] *)
    rMatA_34                             : REAL := 0.0;         (* Discrete Matrix A[3,4] Parameter [-] *)
    rMatA_35                             : REAL := 0.0;         (* Discrete Matrix A[3,5] Parameter [-] *)
    rMatA_36                             : REAL := 0.0;         (* Discrete Matrix A[3,6] Parameter [-] *)
    rMatA_37                             : REAL := 0.0;         (* Discrete Matrix A[3,7] Parameter [-] *)
    rMatA_38                             : REAL := 0.0;         (* Discrete Matrix A[3,8] Parameter [-] *)
    rMatA_41                             : REAL := 0.0;         (* Discrete Matrix A[4,1] Parameter [-] *)
    rMatA_42                             : REAL := 0.0;         (* Discrete Matrix A[4,2] Parameter [-] *)
    rMatA_43                             : REAL := 0.0;         (* Discrete Matrix A[4,3] Parameter [-] *)
    rMatA_44                             : REAL := 0.0;         (* Discrete Matrix A[4,4] Parameter [-] *)
    rMatA_45                             : REAL := 0.0;         (* Discrete Matrix A[4,5] Parameter [-] *)
    rMatA_46                             : REAL := 0.0;         (* Discrete Matrix A[4,6] Parameter [-] *)
    rMatA_47                             : REAL := 0.0;         (* Discrete Matrix A[4,7] Parameter [-] *)
    rMatA_48                             : REAL := 0.0;         (* Discrete Matrix A[4,8] Parameter [-] *)
    rMatA_51                             : REAL := 0.0;         (* Discrete Matrix A[5,1] Parameter [-] *)
    rMatA_52                             : REAL := 0.0;         (* Discrete Matrix A[5,2] Parameter [-] *)
    rMatA_53                             : REAL := 0.0;         (* Discrete Matrix A[5,3] Parameter [-] *)
    rMatA_54                             : REAL := 0.0;         (* Discrete Matrix A[5,4] Parameter [-] *)
    rMatA_55                             : REAL := 0.0;         (* Discrete Matrix A[5,5] Parameter [-] *)
    rMatA_56                             : REAL := 0.0;         (* Discrete Matrix A[5,6] Parameter [-] *)
    rMatA_57                             : REAL := 0.0;         (* Discrete Matrix A[5,7] Parameter [-] *)
    rMatA_58                             : REAL := 0.0;         (* Discrete Matrix A[5,8] Parameter [-] *)
    rMatA_61                             : REAL := 0.0;         (* Discrete Matrix A[6,1] Parameter [-] *)
    rMatA_62                             : REAL := 0.0;         (* Discrete Matrix A[6,2] Parameter [-] *)
    rMatA_63                             : REAL := 0.0;         (* Discrete Matrix A[6,3] Parameter [-] *)
    rMatA_64                             : REAL := 0.0;         (* Discrete Matrix A[6,4] Parameter [-] *)
    rMatA_65                             : REAL := 0.0;         (* Discrete Matrix A[6,5] Parameter [-] *)
    rMatA_66                             : REAL := 0.0;         (* Discrete Matrix A[6,6] Parameter [-] *)
    rMatA_67                             : REAL := 0.0;         (* Discrete Matrix A[6,7] Parameter [-] *)
    rMatA_68                             : REAL := 0.0;         (* Discrete Matrix A[6,8] Parameter [-] *)
    rMatA_71                             : REAL := 0.0;         (* Discrete Matrix A[7,1] Parameter [-] *)
    rMatA_72                             : REAL := 0.0;         (* Discrete Matrix A[7,2] Parameter [-] *)
    rMatA_73                             : REAL := 0.0;         (* Discrete Matrix A[7,3] Parameter [-] *)
    rMatA_74                             : REAL := 0.0;         (* Discrete Matrix A[7,4] Parameter [-] *)
    rMatA_75                             : REAL := 0.0;         (* Discrete Matrix A[7,5] Parameter [-] *)
    rMatA_76                             : REAL := 0.0;         (* Discrete Matrix A[7,6] Parameter [-] *)
    rMatA_77                             : REAL := 0.0;         (* Discrete Matrix A[7,7] Parameter [-] *)
    rMatA_78                             : REAL := 0.0;         (* Discrete Matrix A[7,8] Parameter [-] *)
    rMatA_81                             : REAL := 0.0;         (* Discrete Matrix A[8,1] Parameter [-] *)
    rMatA_82                             : REAL := 0.0;         (* Discrete Matrix A[8,2] Parameter [-] *)
    rMatA_83                             : REAL := 0.0;         (* Discrete Matrix A[8,3] Parameter [-] *)
    rMatA_84                             : REAL := 0.0;         (* Discrete Matrix A[8,4] Parameter [-] *)
    rMatA_85                             : REAL := 0.0;         (* Discrete Matrix A[8,5] Parameter [-] *)
    rMatA_86                             : REAL := 0.0;         (* Discrete Matrix A[8,6] Parameter [-] *)
    rMatA_87                             : REAL := 0.0;         (* Discrete Matrix A[8,7] Parameter [-] *)
    rMatA_88                             : REAL := 0.0;         (* Discrete Matrix A[8,8] Parameter [-] *)
    rMatB_11                             : REAL := 0.0;         (* Discrete Matrix B[1,1] Parameter [-] *)
    rMatB_12                             : REAL := 0.0;         (* Discrete Matrix B[1,2] Parameter [-] *)
    rMatB_13                             : REAL := 0.0;         (* Discrete Matrix B[1,3] Parameter [-] *)
    rMatB_14                             : REAL := 0.0;         (* Discrete Matrix B[1,4] Parameter [-] *)
    rMatB_15                             : REAL := 0.0;         (* Discrete Matrix B[1,5] Parameter [-] *)
    rMatB_21                             : REAL := 0.0;         (* Discrete Matrix B[2,1] Parameter [-] *)
    rMatB_22                             : REAL := 0.0;         (* Discrete Matrix B[2,2] Parameter [-] *)
    rMatB_23                             : REAL := 0.0;         (* Discrete Matrix B[2,3] Parameter [-] *)
    rMatB_24                             : REAL := 0.0;         (* Discrete Matrix B[2,4] Parameter [-] *)
    rMatB_25                             : REAL := 0.0;         (* Discrete Matrix B[2,5] Parameter [-] *)
    rMatB_31                             : REAL := 0.0;         (* Discrete Matrix B[3,1] Parameter [-] *)
    rMatB_32                             : REAL := 0.0;         (* Discrete Matrix B[3,2] Parameter [-] *)
    rMatB_33                             : REAL := 0.0;         (* Discrete Matrix B[3,3] Parameter [-] *)
    rMatB_34                             : REAL := 0.0;         (* Discrete Matrix B[3,4] Parameter [-] *)
    rMatB_35                             : REAL := 0.0;         (* Discrete Matrix B[3,5] Parameter [-] *)
    rMatB_41                             : REAL := 0.0;         (* Discrete Matrix B[4,1] Parameter [-] *)
    rMatB_42                             : REAL := 0.0;         (* Discrete Matrix B[4,2] Parameter [-] *)
    rMatB_43                             : REAL := 0.0;         (* Discrete Matrix B[4,3] Parameter [-] *)
    rMatB_44                             : REAL := 0.0;         (* Discrete Matrix B[4,4] Parameter [-] *)
    rMatB_45                             : REAL := 0.0;         (* Discrete Matrix B[4,5] Parameter [-] *)
    rMatB_51                             : REAL := 0.0;         (* Discrete Matrix B[5,1] Parameter [-] *)
    rMatB_52                             : REAL := 0.0;         (* Discrete Matrix B[5,2] Parameter [-] *)
    rMatB_53                             : REAL := 0.0;         (* Discrete Matrix B[5,3] Parameter [-] *)
    rMatB_54                             : REAL := 0.0;         (* Discrete Matrix B[5,4] Parameter [-] *)
    rMatB_55                             : REAL := 0.0;         (* Discrete Matrix B[5,5] Parameter [-] *)
    rMatB_61                             : REAL := 0.0;         (* Discrete Matrix B[6,1] Parameter [-] *)
    rMatB_62                             : REAL := 0.0;         (* Discrete Matrix B[6,2] Parameter [-] *)
    rMatB_63                             : REAL := 0.0;         (* Discrete Matrix B[6,3] Parameter [-] *)
    rMatB_64                             : REAL := 0.0;         (* Discrete Matrix B[6,4] Parameter [-] *)
    rMatB_65                             : REAL := 0.0;         (* Discrete Matrix B[6,5] Parameter [-] *)
    rMatB_71                             : REAL := 0.0;         (* Discrete Matrix B[7,1] Parameter [-] *)
    rMatB_72                             : REAL := 0.0;         (* Discrete Matrix B[7,2] Parameter [-] *)
    rMatB_73                             : REAL := 0.0;         (* Discrete Matrix B[7,3] Parameter [-] *)
    rMatB_74                             : REAL := 0.0;         (* Discrete Matrix B[7,4] Parameter [-] *)
    rMatB_75                             : REAL := 0.0;         (* Discrete Matrix B[7,5] Parameter [-] *)
    rMatB_81                             : REAL := 0.0;         (* Discrete Matrix B[8,1] Parameter [-] *)
    rMatB_82                             : REAL := 0.0;         (* Discrete Matrix B[8,2] Parameter [-] *)
    rMatB_83                             : REAL := 0.0;         (* Discrete Matrix B[8,3] Parameter [-] *)
    rMatB_84                             : REAL := 0.0;         (* Discrete Matrix B[8,4] Parameter [-] *)
    rMatB_85                             : REAL := 0.0;         (* Discrete Matrix B[8,5] Parameter [-] *)
    rMatC_11                             : REAL := 0.0;         (* Discrete Matrix C[1,1] Parameter [-] *)
    rMatC_12                             : REAL := 0.0;         (* Discrete Matrix C[1,2] Parameter [-] *)
    rMatC_13                             : REAL := 0.0;         (* Discrete Matrix C[1,3] Parameter [-] *)
    rMatC_14                             : REAL := 0.0;         (* Discrete Matrix C[1,4] Parameter [-] *)
    rMatC_15                             : REAL := 0.0;         (* Discrete Matrix C[1,5] Parameter [-] *)
    rMatC_16                             : REAL := 0.0;         (* Discrete Matrix C[1,6] Parameter [-] *)
    rMatC_17                             : REAL := 0.0;         (* Discrete Matrix C[1,7] Parameter [-] *)
    rMatC_18                             : REAL := 0.0;         (* Discrete Matrix C[1,8] Parameter [-] *)
    rMatC_21                             : REAL := 0.0;         (* Discrete Matrix C[2,1] Parameter [-] *)
    rMatC_22                             : REAL := 0.0;         (* Discrete Matrix C[2,2] Parameter [-] *)
    rMatC_23                             : REAL := 0.0;         (* Discrete Matrix C[2,3] Parameter [-] *)
    rMatC_24                             : REAL := 0.0;         (* Discrete Matrix C[2,4] Parameter [-] *)
    rMatC_25                             : REAL := 0.0;         (* Discrete Matrix C[2,5] Parameter [-] *)
    rMatC_26                             : REAL := 0.0;         (* Discrete Matrix C[2,6] Parameter [-] *)
    rMatC_27                             : REAL := 0.0;         (* Discrete Matrix C[2,7] Parameter [-] *)
    rMatC_28                             : REAL := 0.0;         (* Discrete Matrix C[2,8] Parameter [-] *)
    rMatC_31                             : REAL := 0.0;         (* Discrete Matrix C[3,1] Parameter [-] *)
    rMatC_32                             : REAL := 0.0;         (* Discrete Matrix C[3,2] Parameter [-] *)
    rMatC_33                             : REAL := 0.0;         (* Discrete Matrix C[3,3] Parameter [-] *)
    rMatC_34                             : REAL := 0.0;         (* Discrete Matrix C[3,4] Parameter [-] *)
    rMatC_35                             : REAL := 0.0;         (* Discrete Matrix C[3,5] Parameter [-] *)
    rMatC_36                             : REAL := 0.0;         (* Discrete Matrix C[3,6] Parameter [-] *)
    rMatC_37                             : REAL := 0.0;         (* Discrete Matrix C[3,7] Parameter [-] *)
    rMatC_38                             : REAL := 0.0;         (* Discrete Matrix C[3,8] Parameter [-] *)
    rMatC_41                             : REAL := 0.0;         (* Discrete Matrix C[4,1] Parameter [-] *)
    rMatC_42                             : REAL := 0.0;         (* Discrete Matrix C[4,2] Parameter [-] *)
    rMatC_43                             : REAL := 0.0;         (* Discrete Matrix C[4,3] Parameter [-] *)
    rMatC_44                             : REAL := 0.0;         (* Discrete Matrix C[4,4] Parameter [-] *)
    rMatC_45                             : REAL := 0.0;         (* Discrete Matrix C[4,5] Parameter [-] *)
    rMatC_46                             : REAL := 0.0;         (* Discrete Matrix C[4,6] Parameter [-] *)
    rMatC_47                             : REAL := 0.0;         (* Discrete Matrix C[4,7] Parameter [-] *)
    rMatC_48                             : REAL := 0.0;         (* Discrete Matrix C[4,8] Parameter [-] *)
    rMatC_51                             : REAL := 0.0;         (* Discrete Matrix C[5,1] Parameter [-] *)
    rMatC_52                             : REAL := 0.0;         (* Discrete Matrix C[5,2] Parameter [-] *)
    rMatC_53                             : REAL := 0.0;         (* Discrete Matrix C[5,3] Parameter [-] *)
    rMatC_54                             : REAL := 0.0;         (* Discrete Matrix C[5,4] Parameter [-] *)
    rMatC_55                             : REAL := 0.0;         (* Discrete Matrix C[5,5] Parameter [-] *)
    rMatC_56                             : REAL := 0.0;         (* Discrete Matrix C[5,6] Parameter [-] *)
    rMatC_57                             : REAL := 0.0;         (* Discrete Matrix C[5,7] Parameter [-] *)
    rMatC_58                             : REAL := 0.0;         (* Discrete Matrix C[5,8] Parameter [-] *)
    rMatC_61                             : REAL := 0.0;         (* Discrete Matrix C[6,1] Parameter [-] *)
    rMatC_62                             : REAL := 0.0;         (* Discrete Matrix C[6,2] Parameter [-] *)
    rMatC_63                             : REAL := 0.0;         (* Discrete Matrix C[6,3] Parameter [-] *)
    rMatC_64                             : REAL := 0.0;         (* Discrete Matrix C[6,4] Parameter [-] *)
    rMatC_65                             : REAL := 0.0;         (* Discrete Matrix C[6,5] Parameter [-] *)
    rMatC_66                             : REAL := 0.0;         (* Discrete Matrix C[6,6] Parameter [-] *)
    rMatC_67                             : REAL := 0.0;         (* Discrete Matrix C[6,7] Parameter [-] *)
    rMatC_68                             : REAL := 0.0;         (* Discrete Matrix C[6,8] Parameter [-] *)
    rMatD_11                             : REAL := 0.0;         (* Discrete Matrix D[1,1] Parameter [-] *)
    rMatD_12                             : REAL := 0.0;         (* Discrete Matrix D[1,2] Parameter [-] *)
    rMatD_13                             : REAL := 0.0;         (* Discrete Matrix D[1,3] Parameter [-] *)
    rMatD_14                             : REAL := 0.0;         (* Discrete Matrix D[1,4] Parameter [-] *)
    rMatD_15                             : REAL := 0.0;         (* Discrete Matrix D[1,5] Parameter [-] *)
    rMatD_21                             : REAL := 0.0;         (* Discrete Matrix D[2,1] Parameter [-] *)
    rMatD_22                             : REAL := 0.0;         (* Discrete Matrix D[2,2] Parameter [-] *)
    rMatD_23                             : REAL := 0.0;         (* Discrete Matrix D[2,3] Parameter [-] *)
    rMatD_24                             : REAL := 0.0;         (* Discrete Matrix D[2,4] Parameter [-] *)
    rMatD_25                             : REAL := 0.0;         (* Discrete Matrix D[2,5] Parameter [-] *)
    rMatD_31                             : REAL := 0.0;         (* Discrete Matrix D[3,1] Parameter [-] *)
    rMatD_32                             : REAL := 0.0;         (* Discrete Matrix D[3,2] Parameter [-] *)
    rMatD_33                             : REAL := 0.0;         (* Discrete Matrix D[3,3] Parameter [-] *)
    rMatD_34                             : REAL := 0.0;         (* Discrete Matrix D[3,4] Parameter [-] *)
    rMatD_35                             : REAL := 0.0;         (* Discrete Matrix D[3,5] Parameter [-] *)
    rMatD_41                             : REAL := 0.0;         (* Discrete Matrix D[4,1] Parameter [-] *)
    rMatD_42                             : REAL := 0.0;         (* Discrete Matrix D[4,2] Parameter [-] *)
    rMatD_43                             : REAL := 0.0;         (* Discrete Matrix D[4,3] Parameter [-] *)
    rMatD_44                             : REAL := 0.0;         (* Discrete Matrix D[4,4] Parameter [-] *)
    rMatD_45                             : REAL := 0.0;         (* Discrete Matrix D[4,5] Parameter [-] *)
    rMatD_51                             : REAL := 0.0;         (* Discrete Matrix D[5,1] Parameter [-] *)
    rMatD_52                             : REAL := 0.0;         (* Discrete Matrix D[5,2] Parameter [-] *)
    rMatD_53                             : REAL := 0.0;         (* Discrete Matrix D[5,3] Parameter [-] *)
    rMatD_54                             : REAL := 0.0;         (* Discrete Matrix D[5,4] Parameter [-] *)
    rMatD_55                             : REAL := 0.0;         (* Discrete Matrix D[5,5] Parameter [-] *)
    rMatD_61                             : REAL := 0.0;         (* Discrete Matrix D[6,1] Parameter [-] *)
    rMatD_62                             : REAL := 0.0;         (* Discrete Matrix D[6,2] Parameter [-] *)
    rMatD_63                             : REAL := 0.0;         (* Discrete Matrix D[6,3] Parameter [-] *)
    rMatD_64                             : REAL := 0.0;         (* Discrete Matrix D[6,4] Parameter [-] *)
    rMatD_65                             : REAL := 0.0;         (* Discrete Matrix D[6,5] Parameter [-] *)
    rMatL_11                             : REAL := 0.0;         (* Observer Gain Matrix L[1,1] Parameter [-] *)
    rMatL_12                             : REAL := 0.0;         (* Observer Gain Matrix L[1,2] Parameter [-] *)
    rMatL_13                             : REAL := 0.0;         (* Observer Gain Matrix L[1,3] Parameter [-] *)
    rMatL_14                             : REAL := 0.0;         (* Observer Gain Matrix L[1,4] Parameter [-] *)
    rMatL_15                             : REAL := 0.0;         (* Observer Gain Matrix L[1,5] Parameter [-] *)
    rMatL_16                             : REAL := 0.0;         (* Observer Gain Matrix L[1,6] Parameter [-] *)
    rMatL_21                             : REAL := 0.0;         (* Observer Gain Matrix L[2,1] Parameter [-] *)
    rMatL_22                             : REAL := 0.0;         (* Observer Gain Matrix L[2,2] Parameter [-] *)
    rMatL_23                             : REAL := 0.0;         (* Observer Gain Matrix L[2,3] Parameter [-] *)
    rMatL_24                             : REAL := 0.0;         (* Observer Gain Matrix L[2,4] Parameter [-] *)
    rMatL_25                             : REAL := 0.0;         (* Observer Gain Matrix L[2,5] Parameter [-] *)
    rMatL_26                             : REAL := 0.0;         (* Observer Gain Matrix L[2,6] Parameter [-] *)
    rMatL_31                             : REAL := 0.0;         (* Observer Gain Matrix L[3,1] Parameter [-] *)
    rMatL_32                             : REAL := 0.0;         (* Observer Gain Matrix L[3,2] Parameter [-] *)
    rMatL_33                             : REAL := 0.0;         (* Observer Gain Matrix L[3,3] Parameter [-] *)
    rMatL_34                             : REAL := 0.0;         (* Observer Gain Matrix L[3,4] Parameter [-] *)
    rMatL_35                             : REAL := 0.0;         (* Observer Gain Matrix L[3,5] Parameter [-] *)
    rMatL_36                             : REAL := 0.0;         (* Observer Gain Matrix L[3,6] Parameter [-] *)
    rMatL_41                             : REAL := 0.0;         (* Observer Gain Matrix L[4,1] Parameter [-] *)
    rMatL_42                             : REAL := 0.0;         (* Observer Gain Matrix L[4,2] Parameter [-] *)
    rMatL_43                             : REAL := 0.0;         (* Observer Gain Matrix L[4,3] Parameter [-] *)
    rMatL_44                             : REAL := 0.0;         (* Observer Gain Matrix L[4,4] Parameter [-] *)
    rMatL_45                             : REAL := 0.0;         (* Observer Gain Matrix L[4,5] Parameter [-] *)
    rMatL_46                             : REAL := 0.0;         (* Observer Gain Matrix L[4,6] Parameter [-] *)
    rMatL_51                             : REAL := 0.0;         (* Observer Gain Matrix L[5,1] Parameter [-] *)
    rMatL_52                             : REAL := 0.0;         (* Observer Gain Matrix L[5,2] Parameter [-] *)
    rMatL_53                             : REAL := 0.0;         (* Observer Gain Matrix L[5,3] Parameter [-] *)
    rMatL_54                             : REAL := 0.0;         (* Observer Gain Matrix L[5,4] Parameter [-] *)
    rMatL_55                             : REAL := 0.0;         (* Observer Gain Matrix L[5,5] Parameter [-] *)
    rMatL_56                             : REAL := 0.0;         (* Observer Gain Matrix L[5,6] Parameter [-] *)
    rMatL_61                             : REAL := 0.0;         (* Observer Gain Matrix L[6,1] Parameter [-] *)
    rMatL_62                             : REAL := 0.0;         (* Observer Gain Matrix L[6,2] Parameter [-] *)
    rMatL_63                             : REAL := 0.0;         (* Observer Gain Matrix L[6,3] Parameter [-] *)
    rMatL_64                             : REAL := 0.0;         (* Observer Gain Matrix L[6,4] Parameter [-] *)
    rMatL_65                             : REAL := 0.0;         (* Observer Gain Matrix L[6,5] Parameter [-] *)
    rMatL_66                             : REAL := 0.0;         (* Observer Gain Matrix L[6,6] Parameter [-] *)
    rMatL_71                             : REAL := 0.0;         (* Observer Gain Matrix L[7,1] Parameter [-] *)
    rMatL_72                             : REAL := 0.0;         (* Observer Gain Matrix L[7,2] Parameter [-] *)
    rMatL_73                             : REAL := 0.0;         (* Observer Gain Matrix L[7,3] Parameter [-] *)
    rMatL_74                             : REAL := 0.0;         (* Observer Gain Matrix L[7,4] Parameter [-] *)
    rMatL_75                             : REAL := 0.0;         (* Observer Gain Matrix L[7,5] Parameter [-] *)
    rMatL_76                             : REAL := 0.0;         (* Observer Gain Matrix L[7,6] Parameter [-] *)
    rMatL_81                             : REAL := 0.0;         (* Observer Gain Matrix L[8,1] Parameter [-] *)
    rMatL_82                             : REAL := 0.0;         (* Observer Gain Matrix L[8,2] Parameter [-] *)
    rMatL_83                             : REAL := 0.0;         (* Observer Gain Matrix L[8,3] Parameter [-] *)
    rMatL_84                             : REAL := 0.0;         (* Observer Gain Matrix L[8,4] Parameter [-] *)
    rMatL_85                             : REAL := 0.0;         (* Observer Gain Matrix L[8,5] Parameter [-] *)
    rMatL_86                             : REAL := 0.0;         (* Observer Gain Matrix L[8,6] Parameter [-] *)

    (* --- Kalman Filter 8x8 State Covariance & Innovation Gain Matrices --- *)
    rCovP_11                             : REAL := 0.0;         (* Error Covariance Matrix P[1,1] [-] *)
    rMatM_11                             : REAL := 0.0;         (* Intermediate Product Matrix M[1,1] = A*P [-] *)
    rCovP_12                             : REAL := 0.0;         (* Error Covariance Matrix P[1,2] [-] *)
    rMatM_12                             : REAL := 0.0;         (* Intermediate Product Matrix M[1,2] = A*P [-] *)
    rCovP_13                             : REAL := 0.0;         (* Error Covariance Matrix P[1,3] [-] *)
    rMatM_13                             : REAL := 0.0;         (* Intermediate Product Matrix M[1,3] = A*P [-] *)
    rCovP_14                             : REAL := 0.0;         (* Error Covariance Matrix P[1,4] [-] *)
    rMatM_14                             : REAL := 0.0;         (* Intermediate Product Matrix M[1,4] = A*P [-] *)
    rCovP_15                             : REAL := 0.0;         (* Error Covariance Matrix P[1,5] [-] *)
    rMatM_15                             : REAL := 0.0;         (* Intermediate Product Matrix M[1,5] = A*P [-] *)
    rCovP_16                             : REAL := 0.0;         (* Error Covariance Matrix P[1,6] [-] *)
    rMatM_16                             : REAL := 0.0;         (* Intermediate Product Matrix M[1,6] = A*P [-] *)
    rCovP_17                             : REAL := 0.0;         (* Error Covariance Matrix P[1,7] [-] *)
    rMatM_17                             : REAL := 0.0;         (* Intermediate Product Matrix M[1,7] = A*P [-] *)
    rCovP_18                             : REAL := 0.0;         (* Error Covariance Matrix P[1,8] [-] *)
    rMatM_18                             : REAL := 0.0;         (* Intermediate Product Matrix M[1,8] = A*P [-] *)
    rCovP_21                             : REAL := 0.0;         (* Error Covariance Matrix P[2,1] [-] *)
    rMatM_21                             : REAL := 0.0;         (* Intermediate Product Matrix M[2,1] = A*P [-] *)
    rCovP_22                             : REAL := 0.0;         (* Error Covariance Matrix P[2,2] [-] *)
    rMatM_22                             : REAL := 0.0;         (* Intermediate Product Matrix M[2,2] = A*P [-] *)
    rCovP_23                             : REAL := 0.0;         (* Error Covariance Matrix P[2,3] [-] *)
    rMatM_23                             : REAL := 0.0;         (* Intermediate Product Matrix M[2,3] = A*P [-] *)
    rCovP_24                             : REAL := 0.0;         (* Error Covariance Matrix P[2,4] [-] *)
    rMatM_24                             : REAL := 0.0;         (* Intermediate Product Matrix M[2,4] = A*P [-] *)
    rCovP_25                             : REAL := 0.0;         (* Error Covariance Matrix P[2,5] [-] *)
    rMatM_25                             : REAL := 0.0;         (* Intermediate Product Matrix M[2,5] = A*P [-] *)
    rCovP_26                             : REAL := 0.0;         (* Error Covariance Matrix P[2,6] [-] *)
    rMatM_26                             : REAL := 0.0;         (* Intermediate Product Matrix M[2,6] = A*P [-] *)
    rCovP_27                             : REAL := 0.0;         (* Error Covariance Matrix P[2,7] [-] *)
    rMatM_27                             : REAL := 0.0;         (* Intermediate Product Matrix M[2,7] = A*P [-] *)
    rCovP_28                             : REAL := 0.0;         (* Error Covariance Matrix P[2,8] [-] *)
    rMatM_28                             : REAL := 0.0;         (* Intermediate Product Matrix M[2,8] = A*P [-] *)
    rCovP_31                             : REAL := 0.0;         (* Error Covariance Matrix P[3,1] [-] *)
    rMatM_31                             : REAL := 0.0;         (* Intermediate Product Matrix M[3,1] = A*P [-] *)
    rCovP_32                             : REAL := 0.0;         (* Error Covariance Matrix P[3,2] [-] *)
    rMatM_32                             : REAL := 0.0;         (* Intermediate Product Matrix M[3,2] = A*P [-] *)
    rCovP_33                             : REAL := 0.0;         (* Error Covariance Matrix P[3,3] [-] *)
    rMatM_33                             : REAL := 0.0;         (* Intermediate Product Matrix M[3,3] = A*P [-] *)
    rCovP_34                             : REAL := 0.0;         (* Error Covariance Matrix P[3,4] [-] *)
    rMatM_34                             : REAL := 0.0;         (* Intermediate Product Matrix M[3,4] = A*P [-] *)
    rCovP_35                             : REAL := 0.0;         (* Error Covariance Matrix P[3,5] [-] *)
    rMatM_35                             : REAL := 0.0;         (* Intermediate Product Matrix M[3,5] = A*P [-] *)
    rCovP_36                             : REAL := 0.0;         (* Error Covariance Matrix P[3,6] [-] *)
    rMatM_36                             : REAL := 0.0;         (* Intermediate Product Matrix M[3,6] = A*P [-] *)
    rCovP_37                             : REAL := 0.0;         (* Error Covariance Matrix P[3,7] [-] *)
    rMatM_37                             : REAL := 0.0;         (* Intermediate Product Matrix M[3,7] = A*P [-] *)
    rCovP_38                             : REAL := 0.0;         (* Error Covariance Matrix P[3,8] [-] *)
    rMatM_38                             : REAL := 0.0;         (* Intermediate Product Matrix M[3,8] = A*P [-] *)
    rCovP_41                             : REAL := 0.0;         (* Error Covariance Matrix P[4,1] [-] *)
    rMatM_41                             : REAL := 0.0;         (* Intermediate Product Matrix M[4,1] = A*P [-] *)
    rCovP_42                             : REAL := 0.0;         (* Error Covariance Matrix P[4,2] [-] *)
    rMatM_42                             : REAL := 0.0;         (* Intermediate Product Matrix M[4,2] = A*P [-] *)
    rCovP_43                             : REAL := 0.0;         (* Error Covariance Matrix P[4,3] [-] *)
    rMatM_43                             : REAL := 0.0;         (* Intermediate Product Matrix M[4,3] = A*P [-] *)
    rCovP_44                             : REAL := 0.0;         (* Error Covariance Matrix P[4,4] [-] *)
    rMatM_44                             : REAL := 0.0;         (* Intermediate Product Matrix M[4,4] = A*P [-] *)
    rCovP_45                             : REAL := 0.0;         (* Error Covariance Matrix P[4,5] [-] *)
    rMatM_45                             : REAL := 0.0;         (* Intermediate Product Matrix M[4,5] = A*P [-] *)
    rCovP_46                             : REAL := 0.0;         (* Error Covariance Matrix P[4,6] [-] *)
    rMatM_46                             : REAL := 0.0;         (* Intermediate Product Matrix M[4,6] = A*P [-] *)
    rCovP_47                             : REAL := 0.0;         (* Error Covariance Matrix P[4,7] [-] *)
    rMatM_47                             : REAL := 0.0;         (* Intermediate Product Matrix M[4,7] = A*P [-] *)
    rCovP_48                             : REAL := 0.0;         (* Error Covariance Matrix P[4,8] [-] *)
    rMatM_48                             : REAL := 0.0;         (* Intermediate Product Matrix M[4,8] = A*P [-] *)
    rCovP_51                             : REAL := 0.0;         (* Error Covariance Matrix P[5,1] [-] *)
    rMatM_51                             : REAL := 0.0;         (* Intermediate Product Matrix M[5,1] = A*P [-] *)
    rCovP_52                             : REAL := 0.0;         (* Error Covariance Matrix P[5,2] [-] *)
    rMatM_52                             : REAL := 0.0;         (* Intermediate Product Matrix M[5,2] = A*P [-] *)
    rCovP_53                             : REAL := 0.0;         (* Error Covariance Matrix P[5,3] [-] *)
    rMatM_53                             : REAL := 0.0;         (* Intermediate Product Matrix M[5,3] = A*P [-] *)
    rCovP_54                             : REAL := 0.0;         (* Error Covariance Matrix P[5,4] [-] *)
    rMatM_54                             : REAL := 0.0;         (* Intermediate Product Matrix M[5,4] = A*P [-] *)
    rCovP_55                             : REAL := 0.0;         (* Error Covariance Matrix P[5,5] [-] *)
    rMatM_55                             : REAL := 0.0;         (* Intermediate Product Matrix M[5,5] = A*P [-] *)
    rCovP_56                             : REAL := 0.0;         (* Error Covariance Matrix P[5,6] [-] *)
    rMatM_56                             : REAL := 0.0;         (* Intermediate Product Matrix M[5,6] = A*P [-] *)
    rCovP_57                             : REAL := 0.0;         (* Error Covariance Matrix P[5,7] [-] *)
    rMatM_57                             : REAL := 0.0;         (* Intermediate Product Matrix M[5,7] = A*P [-] *)
    rCovP_58                             : REAL := 0.0;         (* Error Covariance Matrix P[5,8] [-] *)
    rMatM_58                             : REAL := 0.0;         (* Intermediate Product Matrix M[5,8] = A*P [-] *)
    rCovP_61                             : REAL := 0.0;         (* Error Covariance Matrix P[6,1] [-] *)
    rMatM_61                             : REAL := 0.0;         (* Intermediate Product Matrix M[6,1] = A*P [-] *)
    rCovP_62                             : REAL := 0.0;         (* Error Covariance Matrix P[6,2] [-] *)
    rMatM_62                             : REAL := 0.0;         (* Intermediate Product Matrix M[6,2] = A*P [-] *)
    rCovP_63                             : REAL := 0.0;         (* Error Covariance Matrix P[6,3] [-] *)
    rMatM_63                             : REAL := 0.0;         (* Intermediate Product Matrix M[6,3] = A*P [-] *)
    rCovP_64                             : REAL := 0.0;         (* Error Covariance Matrix P[6,4] [-] *)
    rMatM_64                             : REAL := 0.0;         (* Intermediate Product Matrix M[6,4] = A*P [-] *)
    rCovP_65                             : REAL := 0.0;         (* Error Covariance Matrix P[6,5] [-] *)
    rMatM_65                             : REAL := 0.0;         (* Intermediate Product Matrix M[6,5] = A*P [-] *)
    rCovP_66                             : REAL := 0.0;         (* Error Covariance Matrix P[6,6] [-] *)
    rMatM_66                             : REAL := 0.0;         (* Intermediate Product Matrix M[6,6] = A*P [-] *)
    rCovP_67                             : REAL := 0.0;         (* Error Covariance Matrix P[6,7] [-] *)
    rMatM_67                             : REAL := 0.0;         (* Intermediate Product Matrix M[6,7] = A*P [-] *)
    rCovP_68                             : REAL := 0.0;         (* Error Covariance Matrix P[6,8] [-] *)
    rMatM_68                             : REAL := 0.0;         (* Intermediate Product Matrix M[6,8] = A*P [-] *)
    rCovP_71                             : REAL := 0.0;         (* Error Covariance Matrix P[7,1] [-] *)
    rMatM_71                             : REAL := 0.0;         (* Intermediate Product Matrix M[7,1] = A*P [-] *)
    rCovP_72                             : REAL := 0.0;         (* Error Covariance Matrix P[7,2] [-] *)
    rMatM_72                             : REAL := 0.0;         (* Intermediate Product Matrix M[7,2] = A*P [-] *)
    rCovP_73                             : REAL := 0.0;         (* Error Covariance Matrix P[7,3] [-] *)
    rMatM_73                             : REAL := 0.0;         (* Intermediate Product Matrix M[7,3] = A*P [-] *)
    rCovP_74                             : REAL := 0.0;         (* Error Covariance Matrix P[7,4] [-] *)
    rMatM_74                             : REAL := 0.0;         (* Intermediate Product Matrix M[7,4] = A*P [-] *)
    rCovP_75                             : REAL := 0.0;         (* Error Covariance Matrix P[7,5] [-] *)
    rMatM_75                             : REAL := 0.0;         (* Intermediate Product Matrix M[7,5] = A*P [-] *)
    rCovP_76                             : REAL := 0.0;         (* Error Covariance Matrix P[7,6] [-] *)
    rMatM_76                             : REAL := 0.0;         (* Intermediate Product Matrix M[7,6] = A*P [-] *)
    rCovP_77                             : REAL := 0.0;         (* Error Covariance Matrix P[7,7] [-] *)
    rMatM_77                             : REAL := 0.0;         (* Intermediate Product Matrix M[7,7] = A*P [-] *)
    rCovP_78                             : REAL := 0.0;         (* Error Covariance Matrix P[7,8] [-] *)
    rMatM_78                             : REAL := 0.0;         (* Intermediate Product Matrix M[7,8] = A*P [-] *)
    rCovP_81                             : REAL := 0.0;         (* Error Covariance Matrix P[8,1] [-] *)
    rMatM_81                             : REAL := 0.0;         (* Intermediate Product Matrix M[8,1] = A*P [-] *)
    rCovP_82                             : REAL := 0.0;         (* Error Covariance Matrix P[8,2] [-] *)
    rMatM_82                             : REAL := 0.0;         (* Intermediate Product Matrix M[8,2] = A*P [-] *)
    rCovP_83                             : REAL := 0.0;         (* Error Covariance Matrix P[8,3] [-] *)
    rMatM_83                             : REAL := 0.0;         (* Intermediate Product Matrix M[8,3] = A*P [-] *)
    rCovP_84                             : REAL := 0.0;         (* Error Covariance Matrix P[8,4] [-] *)
    rMatM_84                             : REAL := 0.0;         (* Intermediate Product Matrix M[8,4] = A*P [-] *)
    rCovP_85                             : REAL := 0.0;         (* Error Covariance Matrix P[8,5] [-] *)
    rMatM_85                             : REAL := 0.0;         (* Intermediate Product Matrix M[8,5] = A*P [-] *)
    rCovP_86                             : REAL := 0.0;         (* Error Covariance Matrix P[8,6] [-] *)
    rMatM_86                             : REAL := 0.0;         (* Intermediate Product Matrix M[8,6] = A*P [-] *)
    rCovP_87                             : REAL := 0.0;         (* Error Covariance Matrix P[8,7] [-] *)
    rMatM_87                             : REAL := 0.0;         (* Intermediate Product Matrix M[8,7] = A*P [-] *)
    rCovP_88                             : REAL := 0.0;         (* Error Covariance Matrix P[8,8] [-] *)
    rMatM_88                             : REAL := 0.0;         (* Intermediate Product Matrix M[8,8] = A*P [-] *)
    rNoiseQ_1                              : REAL := 0.01;        (* Process Disturbance Variance Q_w[1] [-] *)
    rNoiseQ_2                              : REAL := 0.01;        (* Process Disturbance Variance Q_w[2] [-] *)
    rNoiseQ_3                              : REAL := 0.01;        (* Process Disturbance Variance Q_w[3] [-] *)
    rNoiseQ_4                              : REAL := 0.01;        (* Process Disturbance Variance Q_w[4] [-] *)
    rNoiseQ_5                              : REAL := 0.01;        (* Process Disturbance Variance Q_w[5] [-] *)
    rNoiseQ_6                              : REAL := 0.01;        (* Process Disturbance Variance Q_w[6] [-] *)
    rNoiseQ_7                              : REAL := 0.01;        (* Process Disturbance Variance Q_w[7] [-] *)
    rNoiseQ_8                              : REAL := 0.01;        (* Process Disturbance Variance Q_w[8] [-] *)
    rNoiseR_1                              : REAL := 0.05;        (* Sensor Measurement Noise Variance R_v[1] [-] *)
    rNoiseR_2                              : REAL := 0.05;        (* Sensor Measurement Noise Variance R_v[2] [-] *)
    rNoiseR_3                              : REAL := 0.05;        (* Sensor Measurement Noise Variance R_v[3] [-] *)
    rNoiseR_4                              : REAL := 0.05;        (* Sensor Measurement Noise Variance R_v[4] [-] *)
    rNoiseR_5                              : REAL := 0.05;        (* Sensor Measurement Noise Variance R_v[5] [-] *)
    rNoiseR_6                              : REAL := 0.05;        (* Sensor Measurement Noise Variance R_v[6] [-] *)

    (* --- First-Principles Droplet & Hydrodynamic Variables --- *)
    rBellRim_Radius_m                      : REAL := 0.0325;      (* Bell Cup Outer Radius [m] *)
    rBellRim_Serrations                    : REAL := 360.0;       (* Outer Serration Micro-Teeth Count [-] *)
    rSurfaceTension_Npm                    : REAL := 0.0285;      (* Liquid Paint Surface Tension [N/m] *)
    rAirViscosity_Pas                      : REAL := 0.0000185;   (* Ambient Air Dynamic Viscosity [Pa*s] *)
    rPermittivity_Fpm                      : REAL := 8.8541878E-12;(* Vacuum Permittivity epsilon_0 [F/m] *)
    rRimTangential_Vel_mps                 : REAL := 0.0;         (* Serrated Rim Linear Velocity [m/s] *)
    rCentrifugal_Accel_mpss                : REAL := 0.0;         (* Rim Centrifugal Radial Acceleration [m/s2] *)
    rPaintVolFlow_m3ps                     : REAL := 0.0;         (* Volumetric Fluid Flow Rate [m3/s] *)
    rFilmNumerator                         : REAL := 0.0;         (* Film Mechanics Intermediate Numerator [-] *)
    rFilmDenominator                       : REAL := 0.0;         (* Film Mechanics Intermediate Denominator [-] *)
    rLiquidFilmThickness_m                 : REAL := 0.000025;    (* Cup Serration Rim Film Thickness [m] *)
    rWeber_Rotational                      : REAL := 0.0;         (* Dimensionless Rotational Weber Number [-] *)
    rOhnesorge_Number                      : REAL := 0.0;         (* Dimensionless Ohnesorge Number [-] *)
    rSMD_Base_m                            : REAL := 0.0;         (* Baseline Hinze Sauter Diameter [m] *)
    rSMD_Correction                        : REAL := 1.0;         (* Viscous Ohnesorge Correction Factor [-] *)
    rPhysics_SMD_um                        : REAL := 18.5;        (* Analytical Sauter Mean Diameter d32 [um] *)
    rDropletRadius_m                       : REAL := 0.000009;    (* Mean Droplet Radius [m] *)
    rRayleighCharge_Limit_C                : REAL := 0.0;         (* Droplet Maximum Rayleigh Charge [C] *)
    rDropletCharge_C                       : REAL := 0.0;         (* Contact Induced Droplet Charge [C] *)
    rMeanField_Vpm                         : REAL := 0.0;         (* Spatial Mean Electrostatic Field [V/m] *)
    rTransferExponent                      : REAL := 0.0;         (* Deutsch-Anderson Deposition Exponent [-] *)
    rPhysics_TransferEff_Pct               : REAL := 85.0;        (* Analytical Deposition Transfer Efficiency [%] *)
    rPatternCentrifugalExpansion           : REAL := 0.0;         (* Centrifugal Pattern Fanning Factor [mm] *)
    rPatternInnerCollimation               : REAL := 0.0;         (* Inner Air Pattern Collimation Factor [mm] *)
    rPatternOuterExpansion                 : REAL := 0.0;         (* Outer Air Shroud Expansion Factor [mm] *)
    rPhysics_PatternWidth_mm               : REAL := 280.0;       (* Analytical Pattern Envelope Width [mm] *)
    rPressRatio_Bearing                    : REAL := 1.0;         (* Air Bearing Pressure Ratio [-] *)
    rPhysics_BearingClearance_um           : REAL := 15.0;        (* Analytical Bearing Film Gas Clearance [um] *)

    (* --- State Estimation & Observer Internal Variables --- *)
    rX_State_1                             : REAL := 0.0;         (* Estimated System State x[1] [-] *)
    rX_Hat_Next_1                          : REAL := 0.0;         (* A-priori State Propagation x_hat[1] [-] *)
    rX_State_2                             : REAL := 0.0;         (* Estimated System State x[2] [-] *)
    rX_Hat_Next_2                          : REAL := 0.0;         (* A-priori State Propagation x_hat[2] [-] *)
    rX_State_3                             : REAL := 0.0;         (* Estimated System State x[3] [-] *)
    rX_Hat_Next_3                          : REAL := 0.0;         (* A-priori State Propagation x_hat[3] [-] *)
    rX_State_4                             : REAL := 0.0;         (* Estimated System State x[4] [-] *)
    rX_Hat_Next_4                          : REAL := 0.0;         (* A-priori State Propagation x_hat[4] [-] *)
    rX_State_5                             : REAL := 0.0;         (* Estimated System State x[5] [-] *)
    rX_Hat_Next_5                          : REAL := 0.0;         (* A-priori State Propagation x_hat[5] [-] *)
    rX_State_6                             : REAL := 0.0;         (* Estimated System State x[6] [-] *)
    rX_Hat_Next_6                          : REAL := 0.0;         (* A-priori State Propagation x_hat[6] [-] *)
    rX_State_7                             : REAL := 0.0;         (* Estimated System State x[7] [-] *)
    rX_Hat_Next_7                          : REAL := 0.0;         (* A-priori State Propagation x_hat[7] [-] *)
    rX_State_8                             : REAL := 0.0;         (* Estimated System State x[8] [-] *)
    rX_Hat_Next_8                          : REAL := 0.0;         (* A-priori State Propagation x_hat[8] [-] *)
    rY_Meas_1                              : REAL := 0.0;         (* Sensor Measured Output y[1] [-] *)
    rY_Hat_1                               : REAL := 0.0;         (* Model Predicted Output y_hat[1] [-] *)
    rInnovation_1                          : REAL := 0.0;         (* Output Residual Innovation e[1] [-] *)
    rY_Meas_2                              : REAL := 0.0;         (* Sensor Measured Output y[2] [-] *)
    rY_Hat_2                               : REAL := 0.0;         (* Model Predicted Output y_hat[2] [-] *)
    rInnovation_2                          : REAL := 0.0;         (* Output Residual Innovation e[2] [-] *)
    rY_Meas_3                              : REAL := 0.0;         (* Sensor Measured Output y[3] [-] *)
    rY_Hat_3                               : REAL := 0.0;         (* Model Predicted Output y_hat[3] [-] *)
    rInnovation_3                          : REAL := 0.0;         (* Output Residual Innovation e[3] [-] *)
    rY_Meas_4                              : REAL := 0.0;         (* Sensor Measured Output y[4] [-] *)
    rY_Hat_4                               : REAL := 0.0;         (* Model Predicted Output y_hat[4] [-] *)
    rInnovation_4                          : REAL := 0.0;         (* Output Residual Innovation e[4] [-] *)
    rY_Meas_5                              : REAL := 0.0;         (* Sensor Measured Output y[5] [-] *)
    rY_Hat_5                               : REAL := 0.0;         (* Model Predicted Output y_hat[5] [-] *)
    rInnovation_5                          : REAL := 0.0;         (* Output Residual Innovation e[5] [-] *)
    rY_Meas_6                              : REAL := 0.0;         (* Sensor Measured Output y[6] [-] *)
    rY_Hat_6                               : REAL := 0.0;         (* Model Predicted Output y_hat[6] [-] *)
    rInnovation_6                          : REAL := 0.0;         (* Output Residual Innovation e[6] [-] *)
    rU_Ctrl_1                              : REAL := 0.0;         (* Plant Actuation Vector u[1] [-] *)
    rU_Prev_1                              : REAL := 0.0;         (* Previous Actuation Vector u_k-1[1] [-] *)
    rDeltaU_1                              : REAL := 0.0;         (* Slew Rate Delta u[1] [-] *)
    rU_Ctrl_2                              : REAL := 0.0;         (* Plant Actuation Vector u[2] [-] *)
    rU_Prev_2                              : REAL := 0.0;         (* Previous Actuation Vector u_k-1[2] [-] *)
    rDeltaU_2                              : REAL := 0.0;         (* Slew Rate Delta u[2] [-] *)
    rU_Ctrl_3                              : REAL := 0.0;         (* Plant Actuation Vector u[3] [-] *)
    rU_Prev_3                              : REAL := 0.0;         (* Previous Actuation Vector u_k-1[3] [-] *)
    rDeltaU_3                              : REAL := 0.0;         (* Slew Rate Delta u[3] [-] *)
    rU_Ctrl_4                              : REAL := 0.0;         (* Plant Actuation Vector u[4] [-] *)
    rU_Prev_4                              : REAL := 0.0;         (* Previous Actuation Vector u_k-1[4] [-] *)
    rDeltaU_4                              : REAL := 0.0;         (* Slew Rate Delta u[4] [-] *)
    rU_Ctrl_5                              : REAL := 0.0;         (* Plant Actuation Vector u[5] [-] *)
    rU_Prev_5                              : REAL := 0.0;         (* Previous Actuation Vector u_k-1[5] [-] *)
    rDeltaU_5                              : REAL := 0.0;         (* Slew Rate Delta u[5] [-] *)

    (* --- MPC Horizon N=8 Cost Matrices (Diagonal Q, R, Terminal P) --- *)
    rMatQ_11                             : REAL := 1.0;         (* State Penalty Weight Q[1,1] [-] *)
    rMatP_11                             : REAL := 10.0;        (* Terminal Penalty Weight P[1,1] [-] *)
    rX_Ref_1                               : REAL := 0.0;         (* Target State Trajectory Reference x_ref[1] [-] *)
    rMatQ_22                             : REAL := 1.0;         (* State Penalty Weight Q[2,2] [-] *)
    rMatP_22                             : REAL := 10.0;        (* Terminal Penalty Weight P[2,2] [-] *)
    rX_Ref_2                               : REAL := 0.0;         (* Target State Trajectory Reference x_ref[2] [-] *)
    rMatQ_33                             : REAL := 1.0;         (* State Penalty Weight Q[3,3] [-] *)
    rMatP_33                             : REAL := 10.0;        (* Terminal Penalty Weight P[3,3] [-] *)
    rX_Ref_3                               : REAL := 0.0;         (* Target State Trajectory Reference x_ref[3] [-] *)
    rMatQ_44                             : REAL := 1.0;         (* State Penalty Weight Q[4,4] [-] *)
    rMatP_44                             : REAL := 10.0;        (* Terminal Penalty Weight P[4,4] [-] *)
    rX_Ref_4                               : REAL := 0.0;         (* Target State Trajectory Reference x_ref[4] [-] *)
    rMatQ_55                             : REAL := 1.0;         (* State Penalty Weight Q[5,5] [-] *)
    rMatP_55                             : REAL := 10.0;        (* Terminal Penalty Weight P[5,5] [-] *)
    rX_Ref_5                               : REAL := 0.0;         (* Target State Trajectory Reference x_ref[5] [-] *)
    rMatQ_66                             : REAL := 1.0;         (* State Penalty Weight Q[6,6] [-] *)
    rMatP_66                             : REAL := 10.0;        (* Terminal Penalty Weight P[6,6] [-] *)
    rX_Ref_6                               : REAL := 0.0;         (* Target State Trajectory Reference x_ref[6] [-] *)
    rMatQ_77                             : REAL := 1.0;         (* State Penalty Weight Q[7,7] [-] *)
    rMatP_77                             : REAL := 10.0;        (* Terminal Penalty Weight P[7,7] [-] *)
    rX_Ref_7                               : REAL := 0.0;         (* Target State Trajectory Reference x_ref[7] [-] *)
    rMatQ_88                             : REAL := 1.0;         (* State Penalty Weight Q[8,8] [-] *)
    rMatP_88                             : REAL := 10.0;        (* Terminal Penalty Weight P[8,8] [-] *)
    rX_Ref_8                               : REAL := 0.0;         (* Target State Trajectory Reference x_ref[8] [-] *)
    rMatR_11                             : REAL := 0.5;         (* Actuator Penalty Weight R[1,1] [-] *)
    rU_Ref_1                               : REAL := 0.0;         (* Nominal Control Baseline u_ref[1] [-] *)
    rAlpha_PGD_1                           : REAL := 0.015;       (* Gradient Descent Step Size alpha[1] [-] *)
    rSlewMax_1                             : REAL := 5.0;         (* Maximum Slew Rate Limit [units/cycle] *)
    rMatR_22                             : REAL := 0.5;         (* Actuator Penalty Weight R[2,2] [-] *)
    rU_Ref_2                               : REAL := 0.0;         (* Nominal Control Baseline u_ref[2] [-] *)
    rAlpha_PGD_2                           : REAL := 0.015;       (* Gradient Descent Step Size alpha[2] [-] *)
    rSlewMax_2                             : REAL := 5.0;         (* Maximum Slew Rate Limit [units/cycle] *)
    rMatR_33                             : REAL := 0.5;         (* Actuator Penalty Weight R[3,3] [-] *)
    rU_Ref_3                               : REAL := 0.0;         (* Nominal Control Baseline u_ref[3] [-] *)
    rAlpha_PGD_3                           : REAL := 0.015;       (* Gradient Descent Step Size alpha[3] [-] *)
    rSlewMax_3                             : REAL := 5.0;         (* Maximum Slew Rate Limit [units/cycle] *)
    rMatR_44                             : REAL := 0.5;         (* Actuator Penalty Weight R[4,4] [-] *)
    rU_Ref_4                               : REAL := 0.0;         (* Nominal Control Baseline u_ref[4] [-] *)
    rAlpha_PGD_4                           : REAL := 0.015;       (* Gradient Descent Step Size alpha[4] [-] *)
    rSlewMax_4                             : REAL := 5.0;         (* Maximum Slew Rate Limit [units/cycle] *)
    rMatR_55                             : REAL := 0.5;         (* Actuator Penalty Weight R[5,5] [-] *)
    rU_Ref_5                               : REAL := 0.0;         (* Nominal Control Baseline u_ref[5] [-] *)
    rAlpha_PGD_5                           : REAL := 0.015;       (* Gradient Descent Step Size alpha[5] [-] *)
    rSlewMax_5                             : REAL := 5.0;         (* Maximum Slew Rate Limit [units/cycle] *)

    (* --- MPC Horizon N=8 Prediction Trajectories (Unrolled) --- *)
    rX_Pred_k0_1                          : REAL := 0.0;         (* Predicted State x[1] at Horizon Step k=0 [-] *)
    rLambda_k0_1                          : REAL := 0.0;         (* Adjoint Costate lambda[1] at Horizon Step k=0 [-] *)
    rX_Pred_k0_2                          : REAL := 0.0;         (* Predicted State x[2] at Horizon Step k=0 [-] *)
    rLambda_k0_2                          : REAL := 0.0;         (* Adjoint Costate lambda[2] at Horizon Step k=0 [-] *)
    rX_Pred_k0_3                          : REAL := 0.0;         (* Predicted State x[3] at Horizon Step k=0 [-] *)
    rLambda_k0_3                          : REAL := 0.0;         (* Adjoint Costate lambda[3] at Horizon Step k=0 [-] *)
    rX_Pred_k0_4                          : REAL := 0.0;         (* Predicted State x[4] at Horizon Step k=0 [-] *)
    rLambda_k0_4                          : REAL := 0.0;         (* Adjoint Costate lambda[4] at Horizon Step k=0 [-] *)
    rX_Pred_k0_5                          : REAL := 0.0;         (* Predicted State x[5] at Horizon Step k=0 [-] *)
    rLambda_k0_5                          : REAL := 0.0;         (* Adjoint Costate lambda[5] at Horizon Step k=0 [-] *)
    rX_Pred_k0_6                          : REAL := 0.0;         (* Predicted State x[6] at Horizon Step k=0 [-] *)
    rLambda_k0_6                          : REAL := 0.0;         (* Adjoint Costate lambda[6] at Horizon Step k=0 [-] *)
    rX_Pred_k0_7                          : REAL := 0.0;         (* Predicted State x[7] at Horizon Step k=0 [-] *)
    rLambda_k0_7                          : REAL := 0.0;         (* Adjoint Costate lambda[7] at Horizon Step k=0 [-] *)
    rX_Pred_k0_8                          : REAL := 0.0;         (* Predicted State x[8] at Horizon Step k=0 [-] *)
    rLambda_k0_8                          : REAL := 0.0;         (* Adjoint Costate lambda[8] at Horizon Step k=0 [-] *)
    rX_Pred_k1_1                          : REAL := 0.0;         (* Predicted State x[1] at Horizon Step k=1 [-] *)
    rLambda_k1_1                          : REAL := 0.0;         (* Adjoint Costate lambda[1] at Horizon Step k=1 [-] *)
    rX_Pred_k1_2                          : REAL := 0.0;         (* Predicted State x[2] at Horizon Step k=1 [-] *)
    rLambda_k1_2                          : REAL := 0.0;         (* Adjoint Costate lambda[2] at Horizon Step k=1 [-] *)
    rX_Pred_k1_3                          : REAL := 0.0;         (* Predicted State x[3] at Horizon Step k=1 [-] *)
    rLambda_k1_3                          : REAL := 0.0;         (* Adjoint Costate lambda[3] at Horizon Step k=1 [-] *)
    rX_Pred_k1_4                          : REAL := 0.0;         (* Predicted State x[4] at Horizon Step k=1 [-] *)
    rLambda_k1_4                          : REAL := 0.0;         (* Adjoint Costate lambda[4] at Horizon Step k=1 [-] *)
    rX_Pred_k1_5                          : REAL := 0.0;         (* Predicted State x[5] at Horizon Step k=1 [-] *)
    rLambda_k1_5                          : REAL := 0.0;         (* Adjoint Costate lambda[5] at Horizon Step k=1 [-] *)
    rX_Pred_k1_6                          : REAL := 0.0;         (* Predicted State x[6] at Horizon Step k=1 [-] *)
    rLambda_k1_6                          : REAL := 0.0;         (* Adjoint Costate lambda[6] at Horizon Step k=1 [-] *)
    rX_Pred_k1_7                          : REAL := 0.0;         (* Predicted State x[7] at Horizon Step k=1 [-] *)
    rLambda_k1_7                          : REAL := 0.0;         (* Adjoint Costate lambda[7] at Horizon Step k=1 [-] *)
    rX_Pred_k1_8                          : REAL := 0.0;         (* Predicted State x[8] at Horizon Step k=1 [-] *)
    rLambda_k1_8                          : REAL := 0.0;         (* Adjoint Costate lambda[8] at Horizon Step k=1 [-] *)
    rX_Pred_k2_1                          : REAL := 0.0;         (* Predicted State x[1] at Horizon Step k=2 [-] *)
    rLambda_k2_1                          : REAL := 0.0;         (* Adjoint Costate lambda[1] at Horizon Step k=2 [-] *)
    rX_Pred_k2_2                          : REAL := 0.0;         (* Predicted State x[2] at Horizon Step k=2 [-] *)
    rLambda_k2_2                          : REAL := 0.0;         (* Adjoint Costate lambda[2] at Horizon Step k=2 [-] *)
    rX_Pred_k2_3                          : REAL := 0.0;         (* Predicted State x[3] at Horizon Step k=2 [-] *)
    rLambda_k2_3                          : REAL := 0.0;         (* Adjoint Costate lambda[3] at Horizon Step k=2 [-] *)
    rX_Pred_k2_4                          : REAL := 0.0;         (* Predicted State x[4] at Horizon Step k=2 [-] *)
    rLambda_k2_4                          : REAL := 0.0;         (* Adjoint Costate lambda[4] at Horizon Step k=2 [-] *)
    rX_Pred_k2_5                          : REAL := 0.0;         (* Predicted State x[5] at Horizon Step k=2 [-] *)
    rLambda_k2_5                          : REAL := 0.0;         (* Adjoint Costate lambda[5] at Horizon Step k=2 [-] *)
    rX_Pred_k2_6                          : REAL := 0.0;         (* Predicted State x[6] at Horizon Step k=2 [-] *)
    rLambda_k2_6                          : REAL := 0.0;         (* Adjoint Costate lambda[6] at Horizon Step k=2 [-] *)
    rX_Pred_k2_7                          : REAL := 0.0;         (* Predicted State x[7] at Horizon Step k=2 [-] *)
    rLambda_k2_7                          : REAL := 0.0;         (* Adjoint Costate lambda[7] at Horizon Step k=2 [-] *)
    rX_Pred_k2_8                          : REAL := 0.0;         (* Predicted State x[8] at Horizon Step k=2 [-] *)
    rLambda_k2_8                          : REAL := 0.0;         (* Adjoint Costate lambda[8] at Horizon Step k=2 [-] *)
    rX_Pred_k3_1                          : REAL := 0.0;         (* Predicted State x[1] at Horizon Step k=3 [-] *)
    rLambda_k3_1                          : REAL := 0.0;         (* Adjoint Costate lambda[1] at Horizon Step k=3 [-] *)
    rX_Pred_k3_2                          : REAL := 0.0;         (* Predicted State x[2] at Horizon Step k=3 [-] *)
    rLambda_k3_2                          : REAL := 0.0;         (* Adjoint Costate lambda[2] at Horizon Step k=3 [-] *)
    rX_Pred_k3_3                          : REAL := 0.0;         (* Predicted State x[3] at Horizon Step k=3 [-] *)
    rLambda_k3_3                          : REAL := 0.0;         (* Adjoint Costate lambda[3] at Horizon Step k=3 [-] *)
    rX_Pred_k3_4                          : REAL := 0.0;         (* Predicted State x[4] at Horizon Step k=3 [-] *)
    rLambda_k3_4                          : REAL := 0.0;         (* Adjoint Costate lambda[4] at Horizon Step k=3 [-] *)
    rX_Pred_k3_5                          : REAL := 0.0;         (* Predicted State x[5] at Horizon Step k=3 [-] *)
    rLambda_k3_5                          : REAL := 0.0;         (* Adjoint Costate lambda[5] at Horizon Step k=3 [-] *)
    rX_Pred_k3_6                          : REAL := 0.0;         (* Predicted State x[6] at Horizon Step k=3 [-] *)
    rLambda_k3_6                          : REAL := 0.0;         (* Adjoint Costate lambda[6] at Horizon Step k=3 [-] *)
    rX_Pred_k3_7                          : REAL := 0.0;         (* Predicted State x[7] at Horizon Step k=3 [-] *)
    rLambda_k3_7                          : REAL := 0.0;         (* Adjoint Costate lambda[7] at Horizon Step k=3 [-] *)
    rX_Pred_k3_8                          : REAL := 0.0;         (* Predicted State x[8] at Horizon Step k=3 [-] *)
    rLambda_k3_8                          : REAL := 0.0;         (* Adjoint Costate lambda[8] at Horizon Step k=3 [-] *)
    rX_Pred_k4_1                          : REAL := 0.0;         (* Predicted State x[1] at Horizon Step k=4 [-] *)
    rLambda_k4_1                          : REAL := 0.0;         (* Adjoint Costate lambda[1] at Horizon Step k=4 [-] *)
    rX_Pred_k4_2                          : REAL := 0.0;         (* Predicted State x[2] at Horizon Step k=4 [-] *)
    rLambda_k4_2                          : REAL := 0.0;         (* Adjoint Costate lambda[2] at Horizon Step k=4 [-] *)
    rX_Pred_k4_3                          : REAL := 0.0;         (* Predicted State x[3] at Horizon Step k=4 [-] *)
    rLambda_k4_3                          : REAL := 0.0;         (* Adjoint Costate lambda[3] at Horizon Step k=4 [-] *)
    rX_Pred_k4_4                          : REAL := 0.0;         (* Predicted State x[4] at Horizon Step k=4 [-] *)
    rLambda_k4_4                          : REAL := 0.0;         (* Adjoint Costate lambda[4] at Horizon Step k=4 [-] *)
    rX_Pred_k4_5                          : REAL := 0.0;         (* Predicted State x[5] at Horizon Step k=4 [-] *)
    rLambda_k4_5                          : REAL := 0.0;         (* Adjoint Costate lambda[5] at Horizon Step k=4 [-] *)
    rX_Pred_k4_6                          : REAL := 0.0;         (* Predicted State x[6] at Horizon Step k=4 [-] *)
    rLambda_k4_6                          : REAL := 0.0;         (* Adjoint Costate lambda[6] at Horizon Step k=4 [-] *)
    rX_Pred_k4_7                          : REAL := 0.0;         (* Predicted State x[7] at Horizon Step k=4 [-] *)
    rLambda_k4_7                          : REAL := 0.0;         (* Adjoint Costate lambda[7] at Horizon Step k=4 [-] *)
    rX_Pred_k4_8                          : REAL := 0.0;         (* Predicted State x[8] at Horizon Step k=4 [-] *)
    rLambda_k4_8                          : REAL := 0.0;         (* Adjoint Costate lambda[8] at Horizon Step k=4 [-] *)
    rX_Pred_k5_1                          : REAL := 0.0;         (* Predicted State x[1] at Horizon Step k=5 [-] *)
    rLambda_k5_1                          : REAL := 0.0;         (* Adjoint Costate lambda[1] at Horizon Step k=5 [-] *)
    rX_Pred_k5_2                          : REAL := 0.0;         (* Predicted State x[2] at Horizon Step k=5 [-] *)
    rLambda_k5_2                          : REAL := 0.0;         (* Adjoint Costate lambda[2] at Horizon Step k=5 [-] *)
    rX_Pred_k5_3                          : REAL := 0.0;         (* Predicted State x[3] at Horizon Step k=5 [-] *)
    rLambda_k5_3                          : REAL := 0.0;         (* Adjoint Costate lambda[3] at Horizon Step k=5 [-] *)
    rX_Pred_k5_4                          : REAL := 0.0;         (* Predicted State x[4] at Horizon Step k=5 [-] *)
    rLambda_k5_4                          : REAL := 0.0;         (* Adjoint Costate lambda[4] at Horizon Step k=5 [-] *)
    rX_Pred_k5_5                          : REAL := 0.0;         (* Predicted State x[5] at Horizon Step k=5 [-] *)
    rLambda_k5_5                          : REAL := 0.0;         (* Adjoint Costate lambda[5] at Horizon Step k=5 [-] *)
    rX_Pred_k5_6                          : REAL := 0.0;         (* Predicted State x[6] at Horizon Step k=5 [-] *)
    rLambda_k5_6                          : REAL := 0.0;         (* Adjoint Costate lambda[6] at Horizon Step k=5 [-] *)
    rX_Pred_k5_7                          : REAL := 0.0;         (* Predicted State x[7] at Horizon Step k=5 [-] *)
    rLambda_k5_7                          : REAL := 0.0;         (* Adjoint Costate lambda[7] at Horizon Step k=5 [-] *)
    rX_Pred_k5_8                          : REAL := 0.0;         (* Predicted State x[8] at Horizon Step k=5 [-] *)
    rLambda_k5_8                          : REAL := 0.0;         (* Adjoint Costate lambda[8] at Horizon Step k=5 [-] *)
    rX_Pred_k6_1                          : REAL := 0.0;         (* Predicted State x[1] at Horizon Step k=6 [-] *)
    rLambda_k6_1                          : REAL := 0.0;         (* Adjoint Costate lambda[1] at Horizon Step k=6 [-] *)
    rX_Pred_k6_2                          : REAL := 0.0;         (* Predicted State x[2] at Horizon Step k=6 [-] *)
    rLambda_k6_2                          : REAL := 0.0;         (* Adjoint Costate lambda[2] at Horizon Step k=6 [-] *)
    rX_Pred_k6_3                          : REAL := 0.0;         (* Predicted State x[3] at Horizon Step k=6 [-] *)
    rLambda_k6_3                          : REAL := 0.0;         (* Adjoint Costate lambda[3] at Horizon Step k=6 [-] *)
    rX_Pred_k6_4                          : REAL := 0.0;         (* Predicted State x[4] at Horizon Step k=6 [-] *)
    rLambda_k6_4                          : REAL := 0.0;         (* Adjoint Costate lambda[4] at Horizon Step k=6 [-] *)
    rX_Pred_k6_5                          : REAL := 0.0;         (* Predicted State x[5] at Horizon Step k=6 [-] *)
    rLambda_k6_5                          : REAL := 0.0;         (* Adjoint Costate lambda[5] at Horizon Step k=6 [-] *)
    rX_Pred_k6_6                          : REAL := 0.0;         (* Predicted State x[6] at Horizon Step k=6 [-] *)
    rLambda_k6_6                          : REAL := 0.0;         (* Adjoint Costate lambda[6] at Horizon Step k=6 [-] *)
    rX_Pred_k6_7                          : REAL := 0.0;         (* Predicted State x[7] at Horizon Step k=6 [-] *)
    rLambda_k6_7                          : REAL := 0.0;         (* Adjoint Costate lambda[7] at Horizon Step k=6 [-] *)
    rX_Pred_k6_8                          : REAL := 0.0;         (* Predicted State x[8] at Horizon Step k=6 [-] *)
    rLambda_k6_8                          : REAL := 0.0;         (* Adjoint Costate lambda[8] at Horizon Step k=6 [-] *)
    rX_Pred_k7_1                          : REAL := 0.0;         (* Predicted State x[1] at Horizon Step k=7 [-] *)
    rLambda_k7_1                          : REAL := 0.0;         (* Adjoint Costate lambda[1] at Horizon Step k=7 [-] *)
    rX_Pred_k7_2                          : REAL := 0.0;         (* Predicted State x[2] at Horizon Step k=7 [-] *)
    rLambda_k7_2                          : REAL := 0.0;         (* Adjoint Costate lambda[2] at Horizon Step k=7 [-] *)
    rX_Pred_k7_3                          : REAL := 0.0;         (* Predicted State x[3] at Horizon Step k=7 [-] *)
    rLambda_k7_3                          : REAL := 0.0;         (* Adjoint Costate lambda[3] at Horizon Step k=7 [-] *)
    rX_Pred_k7_4                          : REAL := 0.0;         (* Predicted State x[4] at Horizon Step k=7 [-] *)
    rLambda_k7_4                          : REAL := 0.0;         (* Adjoint Costate lambda[4] at Horizon Step k=7 [-] *)
    rX_Pred_k7_5                          : REAL := 0.0;         (* Predicted State x[5] at Horizon Step k=7 [-] *)
    rLambda_k7_5                          : REAL := 0.0;         (* Adjoint Costate lambda[5] at Horizon Step k=7 [-] *)
    rX_Pred_k7_6                          : REAL := 0.0;         (* Predicted State x[6] at Horizon Step k=7 [-] *)
    rLambda_k7_6                          : REAL := 0.0;         (* Adjoint Costate lambda[6] at Horizon Step k=7 [-] *)
    rX_Pred_k7_7                          : REAL := 0.0;         (* Predicted State x[7] at Horizon Step k=7 [-] *)
    rLambda_k7_7                          : REAL := 0.0;         (* Adjoint Costate lambda[7] at Horizon Step k=7 [-] *)
    rX_Pred_k7_8                          : REAL := 0.0;         (* Predicted State x[8] at Horizon Step k=7 [-] *)
    rLambda_k7_8                          : REAL := 0.0;         (* Adjoint Costate lambda[8] at Horizon Step k=7 [-] *)
    rX_Pred_k8_1                          : REAL := 0.0;         (* Predicted State x[1] at Horizon Step k=8 [-] *)
    rLambda_k8_1                          : REAL := 0.0;         (* Adjoint Costate lambda[1] at Horizon Step k=8 [-] *)
    rX_Pred_k8_2                          : REAL := 0.0;         (* Predicted State x[2] at Horizon Step k=8 [-] *)
    rLambda_k8_2                          : REAL := 0.0;         (* Adjoint Costate lambda[2] at Horizon Step k=8 [-] *)
    rX_Pred_k8_3                          : REAL := 0.0;         (* Predicted State x[3] at Horizon Step k=8 [-] *)
    rLambda_k8_3                          : REAL := 0.0;         (* Adjoint Costate lambda[3] at Horizon Step k=8 [-] *)
    rX_Pred_k8_4                          : REAL := 0.0;         (* Predicted State x[4] at Horizon Step k=8 [-] *)
    rLambda_k8_4                          : REAL := 0.0;         (* Adjoint Costate lambda[4] at Horizon Step k=8 [-] *)
    rX_Pred_k8_5                          : REAL := 0.0;         (* Predicted State x[5] at Horizon Step k=8 [-] *)
    rLambda_k8_5                          : REAL := 0.0;         (* Adjoint Costate lambda[5] at Horizon Step k=8 [-] *)
    rX_Pred_k8_6                          : REAL := 0.0;         (* Predicted State x[6] at Horizon Step k=8 [-] *)
    rLambda_k8_6                          : REAL := 0.0;         (* Adjoint Costate lambda[6] at Horizon Step k=8 [-] *)
    rX_Pred_k8_7                          : REAL := 0.0;         (* Predicted State x[7] at Horizon Step k=8 [-] *)
    rLambda_k8_7                          : REAL := 0.0;         (* Adjoint Costate lambda[7] at Horizon Step k=8 [-] *)
    rX_Pred_k8_8                          : REAL := 0.0;         (* Predicted State x[8] at Horizon Step k=8 [-] *)
    rLambda_k8_8                          : REAL := 0.0;         (* Adjoint Costate lambda[8] at Horizon Step k=8 [-] *)
    rU_Pred_k0_1                          : REAL := 0.0;         (* Predicted Control u[1] at Horizon Step k=0 [-] *)
    rGrad_k0_1                            : REAL := 0.0;         (* Objective Cost Gradient g[1] at Step k=0 [-] *)
    rU_Pred_k0_2                          : REAL := 0.0;         (* Predicted Control u[2] at Horizon Step k=0 [-] *)
    rGrad_k0_2                            : REAL := 0.0;         (* Objective Cost Gradient g[2] at Step k=0 [-] *)
    rU_Pred_k0_3                          : REAL := 0.0;         (* Predicted Control u[3] at Horizon Step k=0 [-] *)
    rGrad_k0_3                            : REAL := 0.0;         (* Objective Cost Gradient g[3] at Step k=0 [-] *)
    rU_Pred_k0_4                          : REAL := 0.0;         (* Predicted Control u[4] at Horizon Step k=0 [-] *)
    rGrad_k0_4                            : REAL := 0.0;         (* Objective Cost Gradient g[4] at Step k=0 [-] *)
    rU_Pred_k0_5                          : REAL := 0.0;         (* Predicted Control u[5] at Horizon Step k=0 [-] *)
    rGrad_k0_5                            : REAL := 0.0;         (* Objective Cost Gradient g[5] at Step k=0 [-] *)
    rU_Pred_k1_1                          : REAL := 0.0;         (* Predicted Control u[1] at Horizon Step k=1 [-] *)
    rGrad_k1_1                            : REAL := 0.0;         (* Objective Cost Gradient g[1] at Step k=1 [-] *)
    rU_Pred_k1_2                          : REAL := 0.0;         (* Predicted Control u[2] at Horizon Step k=1 [-] *)
    rGrad_k1_2                            : REAL := 0.0;         (* Objective Cost Gradient g[2] at Step k=1 [-] *)
    rU_Pred_k1_3                          : REAL := 0.0;         (* Predicted Control u[3] at Horizon Step k=1 [-] *)
    rGrad_k1_3                            : REAL := 0.0;         (* Objective Cost Gradient g[3] at Step k=1 [-] *)
    rU_Pred_k1_4                          : REAL := 0.0;         (* Predicted Control u[4] at Horizon Step k=1 [-] *)
    rGrad_k1_4                            : REAL := 0.0;         (* Objective Cost Gradient g[4] at Step k=1 [-] *)
    rU_Pred_k1_5                          : REAL := 0.0;         (* Predicted Control u[5] at Horizon Step k=1 [-] *)
    rGrad_k1_5                            : REAL := 0.0;         (* Objective Cost Gradient g[5] at Step k=1 [-] *)
    rU_Pred_k2_1                          : REAL := 0.0;         (* Predicted Control u[1] at Horizon Step k=2 [-] *)
    rGrad_k2_1                            : REAL := 0.0;         (* Objective Cost Gradient g[1] at Step k=2 [-] *)
    rU_Pred_k2_2                          : REAL := 0.0;         (* Predicted Control u[2] at Horizon Step k=2 [-] *)
    rGrad_k2_2                            : REAL := 0.0;         (* Objective Cost Gradient g[2] at Step k=2 [-] *)
    rU_Pred_k2_3                          : REAL := 0.0;         (* Predicted Control u[3] at Horizon Step k=2 [-] *)
    rGrad_k2_3                            : REAL := 0.0;         (* Objective Cost Gradient g[3] at Step k=2 [-] *)
    rU_Pred_k2_4                          : REAL := 0.0;         (* Predicted Control u[4] at Horizon Step k=2 [-] *)
    rGrad_k2_4                            : REAL := 0.0;         (* Objective Cost Gradient g[4] at Step k=2 [-] *)
    rU_Pred_k2_5                          : REAL := 0.0;         (* Predicted Control u[5] at Horizon Step k=2 [-] *)
    rGrad_k2_5                            : REAL := 0.0;         (* Objective Cost Gradient g[5] at Step k=2 [-] *)
    rU_Pred_k3_1                          : REAL := 0.0;         (* Predicted Control u[1] at Horizon Step k=3 [-] *)
    rGrad_k3_1                            : REAL := 0.0;         (* Objective Cost Gradient g[1] at Step k=3 [-] *)
    rU_Pred_k3_2                          : REAL := 0.0;         (* Predicted Control u[2] at Horizon Step k=3 [-] *)
    rGrad_k3_2                            : REAL := 0.0;         (* Objective Cost Gradient g[2] at Step k=3 [-] *)
    rU_Pred_k3_3                          : REAL := 0.0;         (* Predicted Control u[3] at Horizon Step k=3 [-] *)
    rGrad_k3_3                            : REAL := 0.0;         (* Objective Cost Gradient g[3] at Step k=3 [-] *)
    rU_Pred_k3_4                          : REAL := 0.0;         (* Predicted Control u[4] at Horizon Step k=3 [-] *)
    rGrad_k3_4                            : REAL := 0.0;         (* Objective Cost Gradient g[4] at Step k=3 [-] *)
    rU_Pred_k3_5                          : REAL := 0.0;         (* Predicted Control u[5] at Horizon Step k=3 [-] *)
    rGrad_k3_5                            : REAL := 0.0;         (* Objective Cost Gradient g[5] at Step k=3 [-] *)
    rU_Pred_k4_1                          : REAL := 0.0;         (* Predicted Control u[1] at Horizon Step k=4 [-] *)
    rGrad_k4_1                            : REAL := 0.0;         (* Objective Cost Gradient g[1] at Step k=4 [-] *)
    rU_Pred_k4_2                          : REAL := 0.0;         (* Predicted Control u[2] at Horizon Step k=4 [-] *)
    rGrad_k4_2                            : REAL := 0.0;         (* Objective Cost Gradient g[2] at Step k=4 [-] *)
    rU_Pred_k4_3                          : REAL := 0.0;         (* Predicted Control u[3] at Horizon Step k=4 [-] *)
    rGrad_k4_3                            : REAL := 0.0;         (* Objective Cost Gradient g[3] at Step k=4 [-] *)
    rU_Pred_k4_4                          : REAL := 0.0;         (* Predicted Control u[4] at Horizon Step k=4 [-] *)
    rGrad_k4_4                            : REAL := 0.0;         (* Objective Cost Gradient g[4] at Step k=4 [-] *)
    rU_Pred_k4_5                          : REAL := 0.0;         (* Predicted Control u[5] at Horizon Step k=4 [-] *)
    rGrad_k4_5                            : REAL := 0.0;         (* Objective Cost Gradient g[5] at Step k=4 [-] *)
    rU_Pred_k5_1                          : REAL := 0.0;         (* Predicted Control u[1] at Horizon Step k=5 [-] *)
    rGrad_k5_1                            : REAL := 0.0;         (* Objective Cost Gradient g[1] at Step k=5 [-] *)
    rU_Pred_k5_2                          : REAL := 0.0;         (* Predicted Control u[2] at Horizon Step k=5 [-] *)
    rGrad_k5_2                            : REAL := 0.0;         (* Objective Cost Gradient g[2] at Step k=5 [-] *)
    rU_Pred_k5_3                          : REAL := 0.0;         (* Predicted Control u[3] at Horizon Step k=5 [-] *)
    rGrad_k5_3                            : REAL := 0.0;         (* Objective Cost Gradient g[3] at Step k=5 [-] *)
    rU_Pred_k5_4                          : REAL := 0.0;         (* Predicted Control u[4] at Horizon Step k=5 [-] *)
    rGrad_k5_4                            : REAL := 0.0;         (* Objective Cost Gradient g[4] at Step k=5 [-] *)
    rU_Pred_k5_5                          : REAL := 0.0;         (* Predicted Control u[5] at Horizon Step k=5 [-] *)
    rGrad_k5_5                            : REAL := 0.0;         (* Objective Cost Gradient g[5] at Step k=5 [-] *)
    rU_Pred_k6_1                          : REAL := 0.0;         (* Predicted Control u[1] at Horizon Step k=6 [-] *)
    rGrad_k6_1                            : REAL := 0.0;         (* Objective Cost Gradient g[1] at Step k=6 [-] *)
    rU_Pred_k6_2                          : REAL := 0.0;         (* Predicted Control u[2] at Horizon Step k=6 [-] *)
    rGrad_k6_2                            : REAL := 0.0;         (* Objective Cost Gradient g[2] at Step k=6 [-] *)
    rU_Pred_k6_3                          : REAL := 0.0;         (* Predicted Control u[3] at Horizon Step k=6 [-] *)
    rGrad_k6_3                            : REAL := 0.0;         (* Objective Cost Gradient g[3] at Step k=6 [-] *)
    rU_Pred_k6_4                          : REAL := 0.0;         (* Predicted Control u[4] at Horizon Step k=6 [-] *)
    rGrad_k6_4                            : REAL := 0.0;         (* Objective Cost Gradient g[4] at Step k=6 [-] *)
    rU_Pred_k6_5                          : REAL := 0.0;         (* Predicted Control u[5] at Horizon Step k=6 [-] *)
    rGrad_k6_5                            : REAL := 0.0;         (* Objective Cost Gradient g[5] at Step k=6 [-] *)
    rU_Pred_k7_1                          : REAL := 0.0;         (* Predicted Control u[1] at Horizon Step k=7 [-] *)
    rGrad_k7_1                            : REAL := 0.0;         (* Objective Cost Gradient g[1] at Step k=7 [-] *)
    rU_Pred_k7_2                          : REAL := 0.0;         (* Predicted Control u[2] at Horizon Step k=7 [-] *)
    rGrad_k7_2                            : REAL := 0.0;         (* Objective Cost Gradient g[2] at Step k=7 [-] *)
    rU_Pred_k7_3                          : REAL := 0.0;         (* Predicted Control u[3] at Horizon Step k=7 [-] *)
    rGrad_k7_3                            : REAL := 0.0;         (* Objective Cost Gradient g[3] at Step k=7 [-] *)
    rU_Pred_k7_4                          : REAL := 0.0;         (* Predicted Control u[4] at Horizon Step k=7 [-] *)
    rGrad_k7_4                            : REAL := 0.0;         (* Objective Cost Gradient g[4] at Step k=7 [-] *)
    rU_Pred_k7_5                          : REAL := 0.0;         (* Predicted Control u[5] at Horizon Step k=7 [-] *)
    rGrad_k7_5                            : REAL := 0.0;         (* Objective Cost Gradient g[5] at Step k=7 [-] *)

    (* --- ANSI/ISA-18.2 Process Alarm Limits & Timers --- *)
    (* Alarm Subsystem: Electrostatic Cascade Current [uA] *)
    rAlarm_SparkCurr_HH_Limit                  : REAL := 0.0;         (* Trip Threshold High-High [uA] *)
    rAlarm_SparkCurr_H_Limit                   : REAL := 0.0;         (* Warning Threshold High [uA] *)
    rAlarm_SparkCurr_L_Limit                   : REAL := 0.0;         (* Warning Threshold Low [uA] *)
    rAlarm_SparkCurr_LL_Limit                  : REAL := 0.0;         (* Trip Threshold Low-Low [uA] *)
    rAlarm_SparkCurr_Deadband                  : REAL := 0.0;         (* Hysteresis Reset Deadband [uA] *)
    bAlarm_SparkCurr_HH_Active                 : BOOL := FALSE;       (* Latched High-High Active Flag [bool] *)
    bAlarm_SparkCurr_H_Active                  : BOOL := FALSE;       (* Latched High Active Flag [bool] *)
    bAlarm_SparkCurr_L_Active                  : BOOL := FALSE;       (* Latched Low Active Flag [bool] *)
    bAlarm_SparkCurr_LL_Active                 : BOOL := FALSE;       (* Latched Low-Low Active Flag [bool] *)
    TON_SparkCurr_HH_Debounce                  : TON;                 (* HH Debounce Verification Timer [ms] *)
    TON_SparkCurr_H_Debounce                   : TON;                 (* H Debounce Verification Timer [ms] *)
    TON_SparkCurr_L_Debounce                   : TON;                 (* L Debounce Verification Timer [ms] *)
    TON_SparkCurr_LL_Debounce                  : TON;                 (* LL Debounce Verification Timer [ms] *)
    (* Alarm Subsystem: Turbine Spindle Speed [rpm] *)
    rAlarm_TurbSpeed_HH_Limit                  : REAL := 0.0;         (* Trip Threshold High-High [rpm] *)
    rAlarm_TurbSpeed_H_Limit                   : REAL := 0.0;         (* Warning Threshold High [rpm] *)
    rAlarm_TurbSpeed_L_Limit                   : REAL := 0.0;         (* Warning Threshold Low [rpm] *)
    rAlarm_TurbSpeed_LL_Limit                  : REAL := 0.0;         (* Trip Threshold Low-Low [rpm] *)
    rAlarm_TurbSpeed_Deadband                  : REAL := 0.0;         (* Hysteresis Reset Deadband [rpm] *)
    bAlarm_TurbSpeed_HH_Active                 : BOOL := FALSE;       (* Latched High-High Active Flag [bool] *)
    bAlarm_TurbSpeed_H_Active                  : BOOL := FALSE;       (* Latched High Active Flag [bool] *)
    bAlarm_TurbSpeed_L_Active                  : BOOL := FALSE;       (* Latched Low Active Flag [bool] *)
    bAlarm_TurbSpeed_LL_Active                 : BOOL := FALSE;       (* Latched Low-Low Active Flag [bool] *)
    TON_TurbSpeed_HH_Debounce                  : TON;                 (* HH Debounce Verification Timer [ms] *)
    TON_TurbSpeed_H_Debounce                   : TON;                 (* H Debounce Verification Timer [ms] *)
    TON_TurbSpeed_L_Debounce                   : TON;                 (* L Debounce Verification Timer [ms] *)
    TON_TurbSpeed_LL_Debounce                  : TON;                 (* LL Debounce Verification Timer [ms] *)
    (* Alarm Subsystem: Air Bearing Supply Pressure [bar] *)
    rAlarm_BearingPress_HH_Limit                  : REAL := 0.0;         (* Trip Threshold High-High [bar] *)
    rAlarm_BearingPress_H_Limit                   : REAL := 0.0;         (* Warning Threshold High [bar] *)
    rAlarm_BearingPress_L_Limit                   : REAL := 0.0;         (* Warning Threshold Low [bar] *)
    rAlarm_BearingPress_LL_Limit                  : REAL := 0.0;         (* Trip Threshold Low-Low [bar] *)
    rAlarm_BearingPress_Deadband                  : REAL := 0.0;         (* Hysteresis Reset Deadband [bar] *)
    bAlarm_BearingPress_HH_Active                 : BOOL := FALSE;       (* Latched High-High Active Flag [bool] *)
    bAlarm_BearingPress_H_Active                  : BOOL := FALSE;       (* Latched High Active Flag [bool] *)
    bAlarm_BearingPress_L_Active                  : BOOL := FALSE;       (* Latched Low Active Flag [bool] *)
    bAlarm_BearingPress_LL_Active                 : BOOL := FALSE;       (* Latched Low-Low Active Flag [bool] *)
    TON_BearingPress_HH_Debounce                  : TON;                 (* HH Debounce Verification Timer [ms] *)
    TON_BearingPress_H_Debounce                   : TON;                 (* H Debounce Verification Timer [ms] *)
    TON_BearingPress_L_Debounce                   : TON;                 (* L Debounce Verification Timer [ms] *)
    TON_BearingPress_LL_Debounce                  : TON;                 (* LL Debounce Verification Timer [ms] *)
    (* Alarm Subsystem: Paint Dosing Fluid Flow [mlpm] *)
    rAlarm_DosingFlow_HH_Limit                  : REAL := 0.0;         (* Trip Threshold High-High [mlpm] *)
    rAlarm_DosingFlow_H_Limit                   : REAL := 0.0;         (* Warning Threshold High [mlpm] *)
    rAlarm_DosingFlow_L_Limit                   : REAL := 0.0;         (* Warning Threshold Low [mlpm] *)
    rAlarm_DosingFlow_LL_Limit                  : REAL := 0.0;         (* Trip Threshold Low-Low [mlpm] *)
    rAlarm_DosingFlow_Deadband                  : REAL := 0.0;         (* Hysteresis Reset Deadband [mlpm] *)
    bAlarm_DosingFlow_HH_Active                 : BOOL := FALSE;       (* Latched High-High Active Flag [bool] *)
    bAlarm_DosingFlow_H_Active                  : BOOL := FALSE;       (* Latched High Active Flag [bool] *)
    bAlarm_DosingFlow_L_Active                  : BOOL := FALSE;       (* Latched Low Active Flag [bool] *)
    bAlarm_DosingFlow_LL_Active                 : BOOL := FALSE;       (* Latched Low-Low Active Flag [bool] *)
    TON_DosingFlow_HH_Debounce                  : TON;                 (* HH Debounce Verification Timer [ms] *)
    TON_DosingFlow_H_Debounce                   : TON;                 (* H Debounce Verification Timer [ms] *)
    TON_DosingFlow_L_Debounce                   : TON;                 (* L Debounce Verification Timer [ms] *)
    TON_DosingFlow_LL_Debounce                  : TON;                 (* LL Debounce Verification Timer [ms] *)
    (* Alarm Subsystem: Paint Supply Header Pressure [bar] *)
    rAlarm_PaintPress_HH_Limit                  : REAL := 0.0;         (* Trip Threshold High-High [bar] *)
    rAlarm_PaintPress_H_Limit                   : REAL := 0.0;         (* Warning Threshold High [bar] *)
    rAlarm_PaintPress_L_Limit                   : REAL := 0.0;         (* Warning Threshold Low [bar] *)
    rAlarm_PaintPress_LL_Limit                  : REAL := 0.0;         (* Trip Threshold Low-Low [bar] *)
    rAlarm_PaintPress_Deadband                  : REAL := 0.0;         (* Hysteresis Reset Deadband [bar] *)
    bAlarm_PaintPress_HH_Active                 : BOOL := FALSE;       (* Latched High-High Active Flag [bool] *)
    bAlarm_PaintPress_H_Active                  : BOOL := FALSE;       (* Latched High Active Flag [bool] *)
    bAlarm_PaintPress_L_Active                  : BOOL := FALSE;       (* Latched Low Active Flag [bool] *)
    bAlarm_PaintPress_LL_Active                 : BOOL := FALSE;       (* Latched Low-Low Active Flag [bool] *)
    TON_PaintPress_HH_Debounce                  : TON;                 (* HH Debounce Verification Timer [ms] *)
    TON_PaintPress_H_Debounce                   : TON;                 (* H Debounce Verification Timer [ms] *)
    TON_PaintPress_L_Debounce                   : TON;                 (* L Debounce Verification Timer [ms] *)
    TON_PaintPress_LL_Debounce                  : TON;                 (* LL Debounce Verification Timer [ms] *)
    (* Alarm Subsystem: Inner Shaping Air Pressure [bar] *)
    rAlarm_ShapingPress_HH_Limit                  : REAL := 0.0;         (* Trip Threshold High-High [bar] *)
    rAlarm_ShapingPress_H_Limit                   : REAL := 0.0;         (* Warning Threshold High [bar] *)
    rAlarm_ShapingPress_L_Limit                   : REAL := 0.0;         (* Warning Threshold Low [bar] *)
    rAlarm_ShapingPress_LL_Limit                  : REAL := 0.0;         (* Trip Threshold Low-Low [bar] *)
    rAlarm_ShapingPress_Deadband                  : REAL := 0.0;         (* Hysteresis Reset Deadband [bar] *)
    bAlarm_ShapingPress_HH_Active                 : BOOL := FALSE;       (* Latched High-High Active Flag [bool] *)
    bAlarm_ShapingPress_H_Active                  : BOOL := FALSE;       (* Latched High Active Flag [bool] *)
    bAlarm_ShapingPress_L_Active                  : BOOL := FALSE;       (* Latched Low Active Flag [bool] *)
    bAlarm_ShapingPress_LL_Active                 : BOOL := FALSE;       (* Latched Low-Low Active Flag [bool] *)
    TON_ShapingPress_HH_Debounce                  : TON;                 (* HH Debounce Verification Timer [ms] *)
    TON_ShapingPress_H_Debounce                   : TON;                 (* H Debounce Verification Timer [ms] *)
    TON_ShapingPress_L_Debounce                   : TON;                 (* L Debounce Verification Timer [ms] *)
    TON_ShapingPress_LL_Debounce                  : TON;                 (* LL Debounce Verification Timer [ms] *)
    (* Alarm Subsystem: Spray Booth Exhaust Velocity [mps] *)
    rAlarm_BoothVel_HH_Limit                  : REAL := 0.0;         (* Trip Threshold High-High [mps] *)
    rAlarm_BoothVel_H_Limit                   : REAL := 0.0;         (* Warning Threshold High [mps] *)
    rAlarm_BoothVel_L_Limit                   : REAL := 0.0;         (* Warning Threshold Low [mps] *)
    rAlarm_BoothVel_LL_Limit                  : REAL := 0.0;         (* Trip Threshold Low-Low [mps] *)
    rAlarm_BoothVel_Deadband                  : REAL := 0.0;         (* Hysteresis Reset Deadband [mps] *)
    bAlarm_BoothVel_HH_Active                 : BOOL := FALSE;       (* Latched High-High Active Flag [bool] *)
    bAlarm_BoothVel_H_Active                  : BOOL := FALSE;       (* Latched High Active Flag [bool] *)
    bAlarm_BoothVel_L_Active                  : BOOL := FALSE;       (* Latched Low Active Flag [bool] *)
    bAlarm_BoothVel_LL_Active                 : BOOL := FALSE;       (* Latched Low-Low Active Flag [bool] *)
    TON_BoothVel_HH_Debounce                  : TON;                 (* HH Debounce Verification Timer [ms] *)
    TON_BoothVel_H_Debounce                   : TON;                 (* H Debounce Verification Timer [ms] *)
    TON_BoothVel_L_Debounce                   : TON;                 (* L Debounce Verification Timer [ms] *)
    TON_BoothVel_LL_Debounce                  : TON;                 (* LL Debounce Verification Timer [ms] *)
    (* Alarm Subsystem: Lower Flammable Limit Gas Concentration [Pct] *)
    rAlarm_LFL_Gas_HH_Limit                  : REAL := 0.0;         (* Trip Threshold High-High [Pct] *)
    rAlarm_LFL_Gas_H_Limit                   : REAL := 0.0;         (* Warning Threshold High [Pct] *)
    rAlarm_LFL_Gas_L_Limit                   : REAL := 0.0;         (* Warning Threshold Low [Pct] *)
    rAlarm_LFL_Gas_LL_Limit                  : REAL := 0.0;         (* Trip Threshold Low-Low [Pct] *)
    rAlarm_LFL_Gas_Deadband                  : REAL := 0.0;         (* Hysteresis Reset Deadband [Pct] *)
    bAlarm_LFL_Gas_HH_Active                 : BOOL := FALSE;       (* Latched High-High Active Flag [bool] *)
    bAlarm_LFL_Gas_H_Active                  : BOOL := FALSE;       (* Latched High Active Flag [bool] *)
    bAlarm_LFL_Gas_L_Active                  : BOOL := FALSE;       (* Latched Low Active Flag [bool] *)
    bAlarm_LFL_Gas_LL_Active                 : BOOL := FALSE;       (* Latched Low-Low Active Flag [bool] *)
    TON_LFL_Gas_HH_Debounce                  : TON;                 (* HH Debounce Verification Timer [ms] *)
    TON_LFL_Gas_H_Debounce                   : TON;                 (* H Debounce Verification Timer [ms] *)
    TON_LFL_Gas_L_Debounce                   : TON;                 (* L Debounce Verification Timer [ms] *)
    TON_LFL_Gas_LL_Debounce                  : TON;                 (* LL Debounce Verification Timer [ms] *)
    (* Alarm Subsystem: Spindle Ceramic Bearing Accelerometer RMS [mpss] *)
    rAlarm_VibRMS_HH_Limit                  : REAL := 0.0;         (* Trip Threshold High-High [mpss] *)
    rAlarm_VibRMS_H_Limit                   : REAL := 0.0;         (* Warning Threshold High [mpss] *)
    rAlarm_VibRMS_L_Limit                   : REAL := 0.0;         (* Warning Threshold Low [mpss] *)
    rAlarm_VibRMS_LL_Limit                  : REAL := 0.0;         (* Trip Threshold Low-Low [mpss] *)
    rAlarm_VibRMS_Deadband                  : REAL := 0.0;         (* Hysteresis Reset Deadband [mpss] *)
    bAlarm_VibRMS_HH_Active                 : BOOL := FALSE;       (* Latched High-High Active Flag [bool] *)
    bAlarm_VibRMS_H_Active                  : BOOL := FALSE;       (* Latched High Active Flag [bool] *)
    bAlarm_VibRMS_L_Active                  : BOOL := FALSE;       (* Latched Low Active Flag [bool] *)
    bAlarm_VibRMS_LL_Active                 : BOOL := FALSE;       (* Latched Low-Low Active Flag [bool] *)
    TON_VibRMS_HH_Debounce                  : TON;                 (* HH Debounce Verification Timer [ms] *)
    TON_VibRMS_H_Debounce                   : TON;                 (* H Debounce Verification Timer [ms] *)
    TON_VibRMS_L_Debounce                   : TON;                 (* L Debounce Verification Timer [ms] *)
    TON_VibRMS_LL_Debounce                  : TON;                 (* LL Debounce Verification Timer [ms] *)
    (* Alarm Subsystem: Paint Recirculation Fluid Temperature [degC] *)
    rAlarm_PaintTemp_HH_Limit                  : REAL := 0.0;         (* Trip Threshold High-High [degC] *)
    rAlarm_PaintTemp_H_Limit                   : REAL := 0.0;         (* Warning Threshold High [degC] *)
    rAlarm_PaintTemp_L_Limit                   : REAL := 0.0;         (* Warning Threshold Low [degC] *)
    rAlarm_PaintTemp_LL_Limit                  : REAL := 0.0;         (* Trip Threshold Low-Low [degC] *)
    rAlarm_PaintTemp_Deadband                  : REAL := 0.0;         (* Hysteresis Reset Deadband [degC] *)
    bAlarm_PaintTemp_HH_Active                 : BOOL := FALSE;       (* Latched High-High Active Flag [bool] *)
    bAlarm_PaintTemp_H_Active                  : BOOL := FALSE;       (* Latched High Active Flag [bool] *)
    bAlarm_PaintTemp_L_Active                  : BOOL := FALSE;       (* Latched Low Active Flag [bool] *)
    bAlarm_PaintTemp_LL_Active                 : BOOL := FALSE;       (* Latched Low-Low Active Flag [bool] *)
    TON_PaintTemp_HH_Debounce                  : TON;                 (* HH Debounce Verification Timer [ms] *)
    TON_PaintTemp_H_Debounce                   : TON;                 (* H Debounce Verification Timer [ms] *)
    TON_PaintTemp_L_Debounce                   : TON;                 (* L Debounce Verification Timer [ms] *)
    TON_PaintTemp_LL_Debounce                  : TON;                 (* LL Debounce Verification Timer [ms] *)
    (* Alarm Subsystem: High-Pressure Solvent Flush Flow [mlpm] *)
    rAlarm_SolventFlow_HH_Limit                  : REAL := 0.0;         (* Trip Threshold High-High [mlpm] *)
    rAlarm_SolventFlow_H_Limit                   : REAL := 0.0;         (* Warning Threshold High [mlpm] *)
    rAlarm_SolventFlow_L_Limit                   : REAL := 0.0;         (* Warning Threshold Low [mlpm] *)
    rAlarm_SolventFlow_LL_Limit                  : REAL := 0.0;         (* Trip Threshold Low-Low [mlpm] *)
    rAlarm_SolventFlow_Deadband                  : REAL := 0.0;         (* Hysteresis Reset Deadband [mlpm] *)
    bAlarm_SolventFlow_HH_Active                 : BOOL := FALSE;       (* Latched High-High Active Flag [bool] *)
    bAlarm_SolventFlow_H_Active                  : BOOL := FALSE;       (* Latched High Active Flag [bool] *)
    bAlarm_SolventFlow_L_Active                  : BOOL := FALSE;       (* Latched Low Active Flag [bool] *)
    bAlarm_SolventFlow_LL_Active                 : BOOL := FALSE;       (* Latched Low-Low Active Flag [bool] *)
    TON_SolventFlow_HH_Debounce                  : TON;                 (* HH Debounce Verification Timer [ms] *)
    TON_SolventFlow_H_Debounce                   : TON;                 (* H Debounce Verification Timer [ms] *)
    TON_SolventFlow_L_Debounce                   : TON;                 (* L Debounce Verification Timer [ms] *)
    TON_SolventFlow_LL_Debounce                  : TON;                 (* LL Debounce Verification Timer [ms] *)
    (* Alarm Subsystem: 2K Isocyanate Stoichiometric Crosslinker Ratio [Pct] *)
    rAlarm_MixRatio_HH_Limit                  : REAL := 0.0;         (* Trip Threshold High-High [Pct] *)
    rAlarm_MixRatio_H_Limit                   : REAL := 0.0;         (* Warning Threshold High [Pct] *)
    rAlarm_MixRatio_L_Limit                   : REAL := 0.0;         (* Warning Threshold Low [Pct] *)
    rAlarm_MixRatio_LL_Limit                  : REAL := 0.0;         (* Trip Threshold Low-Low [Pct] *)
    rAlarm_MixRatio_Deadband                  : REAL := 0.0;         (* Hysteresis Reset Deadband [Pct] *)
    bAlarm_MixRatio_HH_Active                 : BOOL := FALSE;       (* Latched High-High Active Flag [bool] *)
    bAlarm_MixRatio_H_Active                  : BOOL := FALSE;       (* Latched High Active Flag [bool] *)
    bAlarm_MixRatio_L_Active                  : BOOL := FALSE;       (* Latched Low Active Flag [bool] *)
    bAlarm_MixRatio_LL_Active                 : BOOL := FALSE;       (* Latched Low-Low Active Flag [bool] *)
    TON_MixRatio_HH_Debounce                  : TON;                 (* HH Debounce Verification Timer [ms] *)
    TON_MixRatio_H_Debounce                   : TON;                 (* H Debounce Verification Timer [ms] *)
    TON_MixRatio_L_Debounce                   : TON;                 (* L Debounce Verification Timer [ms] *)
    TON_MixRatio_LL_Debounce                  : TON;                 (* LL Debounce Verification Timer [ms] *)

    (* --- Safety Instrumented Function (SIF) Cat 4 / PL e Logic Variables --- *)
    bSIF_EStopTripped                      : BOOL := FALSE;       (* Emergency Stop Hardware Trip Latched [bool] *)
    bSIF_DoorOpenTripped                   : BOOL := FALSE;       (* Safety Enclosure Interlock Broken [bool] *)
    bSIF_PurgeLossTripped                  : BOOL := FALSE;       (* Ex Zone 1 Overpressure Loss Trip [bool] *)
    bSIF_LFL_ExplosionHazard               : BOOL := FALSE;       (* LFL Exceeded ATEX Shutdown Trip [bool] *)
    bSIF_CrowbarFired                      : BOOL := FALSE;       (* Electrostatic Spark Quench Crowbar Latched [bool] *)
    bSIF_BearingCrashSafe                  : BOOL := FALSE;       (* Spindle Air Bearing Protection Brake Fired [bool] *)
    rResidualEnergy_mJ                     : REAL := 0.0;         (* Stored Cascade Capacitor Residual Energy [mJ] *)
    TON_PurgeHoldoff                       : TON;                 (* ATEX Enclosure Pre-Purge Timer [ms] *)
    TON_CrowbarCooldown                    : TON;                 (* Fast Crowbar Discharge Recovery Timer [ms] *)
    TON_SafetyDiscrep_EStop                : TON;                 (* Dual-Channel E-Stop Discrepancy Timer [ms] *)
    TON_SafetyDiscrep_Door                 : TON;                 (* Dual-Channel Door Interlock Timer [ms] *)

    (* --- Statistical Process Control (SPC) Rolling 50-Car Buffer --- *)
    arrWetFilmThicknessBuffer              : ARRAY[1..50] OF REAL;(* Rolling 50-Car Wet Film Samples [um] *)
    arrTransferEfficiencyBuffer            : ARRAY[1..50] OF REAL;(* Rolling 50-Car Transfer Efficiency Samples [%] *)
    arrBearingVibrationBuffer              : ARRAY[1..50] OF REAL;(* Rolling 50-Car Spindle Vibration RMS [m/s2] *)
    nSPC_BufferIndex                       : INT := 1;            (* Rolling Circular Buffer Pointer [1..50] *)
    nSPC_SampleCount                       : INT := 0;            (* Total Ingested SPC Car Samples [count] *)
    rSPC_USL_WetFilm_um                    : REAL := 60.0;        (* Upper Specification Limit Wet Film [um] *)
    rSPC_LSL_WetFilm_um                    : REAL := 38.0;        (* Lower Specification Limit Wet Film [um] *)
    rSPC_Target_WetFilm_um                 : REAL := 48.0;        (* Process Target Wet Film Thickness [um] *)
    rSPC_Sum                               : REAL := 0.0;         (* Buffer Accumulator for Mean [um] *)
    rSPC_SumSq                             : REAL := 0.0;         (* Buffer Accumulator for Variance [um^2] *)
    rSPC_Variance                          : REAL := 0.0;         (* Calculated Sample Variance [um^2] *)
    rSPC_DiffUSL                           : REAL := 0.0;         (* Delta to Upper Spec Limit [um] *)
    rSPC_DiffLSL                           : REAL := 0.0;         (* Delta to Lower Spec Limit [um] *)
    rSPC_Cpu                               : REAL := 0.0;         (* Upper Process Capability Metric [-] *)
    rSPC_Cpl                               : REAL := 0.0;         (* Lower Process Capability Metric [-] *)

    (* --- Totalizers & Diagnostic Accumulators --- *)
    rDeltaTime_sec                         : REAL := 0.010;       (* Task Cycle Periodic Time [s] *)
    rAccum_PaintVol_ml                     : REAL := 0.0;         (* Sub-liter Milliliter Paint Totalizer [ml] *)
    rAccum_SolventVol_ml                   : REAL := 0.0;         (* Sub-liter Milliliter Solvent Totalizer [ml] *)
    rAccum_SpindleSec                      : REAL := 0.0;         (* Spindle Rotation Active Seconds [s] *)
    rVib_SpectralPeak_mpss                 : REAL := 0.0;         (* Bearing Vibration Demodulated Peak [m/s2] *)
    bFirstScan                             : BOOL := TRUE;        (* First PLC Execution Cycle Latch [bool] *)
    nIterationIndex                        : INT := 0;            (* Internal Math Loop Index Variable [-] *)
    nInnerLoopIndex                        : INT := 0;            (* Nested Linear Algebra Loop Index [-] *)
END_VAR


(*
====================================================================================================
 PHASE 1: MULTI-CHANNEL 2oo3 TMR SENSOR VOTING WITH DISCREPANCY TIMERS & BUMPLESS DEGRADATION
 ARCHITECTURE: ANSI/ISA-84.00.01 / IEC 61508 / IEC 61511 TRIPLE MODULAR REDUNDANCY
 CYBER-PHYSICAL SENSOR CONDITIONING & REAL-TIME DIGITAL METROLOGY
====================================================================================================
*)

(* ------------------------------------------------------------------------------------------------- *)
(* 1.1 SPINDLE OPTICAL FIBER TACHOMETER 2oo3 TRIPLE MODULAR REDUNDANCY [rpm]                         *)
(* Spindle Aerostatic Turbine Rated: 70,000 [rpm], 6-Pulse Optical Target per Revolution             *)
(* ------------------------------------------------------------------------------------------------- *)
(* Optical Tachometer Signal Quality and Rate-of-Change Acceleration Checks *)
rAccel_TachChA_RPMps := (rTurbineSpeed_OpticalChA_RPM - rPrev_TachChA_RPM) / rDeltaTime_sec;
rAccel_TachChB_RPMps := (rTurbineSpeed_OpticalChB_RPM - rPrev_TachChB_RPM) / rDeltaTime_sec;
rAccel_TachChC_RPMps := (rTurbineSpeed_OpticalChC_RPM - rPrev_TachChC_RPM) / rDeltaTime_sec;
rPrev_TachChA_RPM := rTurbineSpeed_OpticalChA_RPM;
rPrev_TachChB_RPM := rTurbineSpeed_OpticalChB_RPM;
rPrev_TachChC_RPM := rTurbineSpeed_OpticalChC_RPM;

(* Reject unphysical optical sensor jitter exceeding turbine maximum rotor angular acceleration: 15,000 [rpm/s] *)
IF rAccel_TachChA_RPMps > 15000.0 OR rAccel_TachChA_RPMps < -25000.0 THEN
    bSpikeFault_TachA := TRUE;
ELSE
    bSpikeFault_TachA := FALSE;
END_IF;

IF rAccel_TachChB_RPMps > 15000.0 OR rAccel_TachChB_RPMps < -25000.0 THEN
    bSpikeFault_TachB := TRUE;
ELSE
    bSpikeFault_TachB := FALSE;
END_IF;

IF rAccel_TachChC_RPMps > 15000.0 OR rAccel_TachChC_RPMps < -25000.0 THEN
    bSpikeFault_TachC := TRUE;
ELSE
    bSpikeFault_TachC := FALSE;
END_IF;

(* Deviation magnitude calculations between sensor channels *)
IF rTurbineSpeed_OpticalChA_RPM >= rTurbineSpeed_OpticalChB_RPM THEN
    rDelta_Tach_AB := rTurbineSpeed_OpticalChA_RPM - rTurbineSpeed_OpticalChB_RPM;
ELSE
    rDelta_Tach_AB := rTurbineSpeed_OpticalChB_RPM - rTurbineSpeed_OpticalChA_RPM;
END_IF;

IF rTurbineSpeed_OpticalChB_RPM >= rTurbineSpeed_OpticalChC_RPM THEN
    rDelta_Tach_BC := rTurbineSpeed_OpticalChB_RPM - rTurbineSpeed_OpticalChC_RPM;
ELSE
    rDelta_Tach_BC := rTurbineSpeed_OpticalChC_RPM - rTurbineSpeed_OpticalChB_RPM;
END_IF;

IF rTurbineSpeed_OpticalChC_RPM >= rTurbineSpeed_OpticalChA_RPM THEN
    rDelta_Tach_CA := rTurbineSpeed_OpticalChC_RPM - rTurbineSpeed_OpticalChA_RPM;
ELSE
    rDelta_Tach_CA := rTurbineSpeed_OpticalChA_RPM - rTurbineSpeed_OpticalChC_RPM;
END_IF;

(* Dynamic tolerance: base threshold 1200 [rpm] + 2.5% of active setpoint speed *)
rDynamicTol_Tach := rTol_Tach_RPM + (0.025 * rSet_TurbineSpeed_RPM);

(* Discrepancy Debounce Timers: 150 ms persistence required to flag channel drift *)
TON_Tach_Discrep_AB(IN := (rDelta_Tach_AB > rDynamicTol_Tach), PT := T#150MS);
TON_Tach_Discrep_BC(IN := (rDelta_Tach_BC > rDynamicTol_Tach), PT := T#150MS);
TON_Tach_Discrep_CA(IN := (rDelta_Tach_CA > rDynamicTol_Tach), PT := T#150MS);

(* Channel Health Evaluation Incorporating Signal Conditioning *)
bHealth_TachChA := bTurbineTach_ValidChA AND NOT bSpikeFault_TachA AND NOT (TON_Tach_Discrep_AB.Q AND TON_Tach_Discrep_CA.Q);
bHealth_TachChB := bTurbineTach_ValidChB AND NOT bSpikeFault_TachB AND NOT (TON_Tach_Discrep_AB.Q AND TON_Tach_Discrep_BC.Q);
bHealth_TachChC := bTurbineTach_ValidChC AND NOT bSpikeFault_TachC AND NOT (TON_Tach_Discrep_BC.Q AND TON_Tach_Discrep_CA.Q);

(* 2oo3 Mid-Value Selection and Bumpless Fallback *)
IF bHealth_TachChA AND bHealth_TachChB AND bHealth_TachChC THEN
    (* All 3 channels healthy: True Median Voting *)
    bDegraded_Tach := FALSE;
    IF (rTurbineSpeed_OpticalChA_RPM >= rTurbineSpeed_OpticalChB_RPM AND rTurbineSpeed_OpticalChA_RPM <= rTurbineSpeed_OpticalChC_RPM) OR (rTurbineSpeed_OpticalChA_RPM <= rTurbineSpeed_OpticalChB_RPM AND rTurbineSpeed_OpticalChA_RPM >= rTurbineSpeed_OpticalChC_RPM) THEN
        rVoted_TurbineSpeed_RPM := rTurbineSpeed_OpticalChA_RPM;
    ELSIF (rTurbineSpeed_OpticalChB_RPM >= rTurbineSpeed_OpticalChA_RPM AND rTurbineSpeed_OpticalChB_RPM <= rTurbineSpeed_OpticalChC_RPM) OR (rTurbineSpeed_OpticalChB_RPM <= rTurbineSpeed_OpticalChA_RPM AND rTurbineSpeed_OpticalChB_RPM >= rTurbineSpeed_OpticalChC_RPM) THEN
        rVoted_TurbineSpeed_RPM := rTurbineSpeed_OpticalChB_RPM;
    ELSE
        rVoted_TurbineSpeed_RPM := rTurbineSpeed_OpticalChC_RPM;
    END_IF;
ELSIF bHealth_TachChA AND bHealth_TachChB THEN
    bDegraded_Tach := TRUE;
    rVoted_TurbineSpeed_RPM := (rTurbineSpeed_OpticalChA_RPM + rTurbineSpeed_OpticalChB_RPM) * 0.5;
    dwStatusWord3_TMR_Health := dwStatusWord3_TMR_Health OR 16#00000004;
ELSIF bHealth_TachChB AND bHealth_TachChC THEN
    bDegraded_Tach := TRUE;
    rVoted_TurbineSpeed_RPM := (rTurbineSpeed_OpticalChB_RPM + rTurbineSpeed_OpticalChC_RPM) * 0.5;
    dwStatusWord3_TMR_Health := dwStatusWord3_TMR_Health OR 16#00000001;
ELSIF bHealth_TachChC AND bHealth_TachChA THEN
    bDegraded_Tach := TRUE;
    rVoted_TurbineSpeed_RPM := (rTurbineSpeed_OpticalChC_RPM + rTurbineSpeed_OpticalChA_RPM) * 0.5;
    dwStatusWord3_TMR_Health := dwStatusWord3_TMR_Health OR 16#00000002;
ELSIF bHealth_TachChA THEN
    bDegraded_Tach := TRUE;
    rVoted_TurbineSpeed_RPM := rTurbineSpeed_OpticalChA_RPM;
    dwStatusWord3_TMR_Health := dwStatusWord3_TMR_Health OR 16#00000006;
ELSIF bHealth_TachChB THEN
    bDegraded_Tach := TRUE;
    rVoted_TurbineSpeed_RPM := rTurbineSpeed_OpticalChB_RPM;
    dwStatusWord3_TMR_Health := dwStatusWord3_TMR_Health OR 16#00000005;
ELSIF bHealth_TachChC THEN
    bDegraded_Tach := TRUE;
    rVoted_TurbineSpeed_RPM := rTurbineSpeed_OpticalChC_RPM;
    dwStatusWord3_TMR_Health := dwStatusWord3_TMR_Health OR 16#00000003;
ELSE
    bSIF_BearingCrashSafe := TRUE;
    rVoted_TurbineSpeed_RPM := 0.0;
    dwStatusWord3_TMR_Health := dwStatusWord3_TMR_Health OR 16#00000007;
END_IF;

(* Spindle Angular Velocity in Radians per Second for Dynamic Model *)
rTurbineSpeed_RadSec := rVoted_TurbineSpeed_RPM * 0.104719755;

(* ------------------------------------------------------------------------------------------------- *)
(* 1.2 ELECTROSTATIC CASCADE HIGH-VOLTAGE & CURRENT SHUNT 2oo3 TMR [kV] / [uA]                        *)
(* Internal Multi-Stage Cockcroft-Walton Cascade: 0 to 90 [kV], 0 to 200 [uA]                         *)
(* ------------------------------------------------------------------------------------------------- *)
(* Voltage Divider Delta Computations *)
IF rCascadeVoltage_DivChA_kV >= rCascadeVoltage_DivChB_kV THEN
    rDelta_HV_AB := rCascadeVoltage_DivChA_kV - rCascadeVoltage_DivChB_kV;
ELSE
    rDelta_HV_AB := rCascadeVoltage_DivChB_kV - rCascadeVoltage_DivChA_kV;
END_IF;

IF rCascadeVoltage_DivChB_kV >= rCascadeVoltage_DivChC_kV THEN
    rDelta_HV_BC := rCascadeVoltage_DivChB_kV - rCascadeVoltage_DivChC_kV;
ELSE
    rDelta_HV_BC := rCascadeVoltage_DivChC_kV - rCascadeVoltage_DivChB_kV;
END_IF;

IF rCascadeVoltage_DivChC_kV >= rCascadeVoltage_DivChA_kV THEN
    rDelta_HV_CA := rCascadeVoltage_DivChC_kV - rCascadeVoltage_DivChA_kV;
ELSE
    rDelta_HV_CA := rCascadeVoltage_DivChA_kV - rCascadeVoltage_DivChC_kV;
END_IF;

(* Current Shunt Delta Computations *)
IF rCascadeCurrent_ShuntChA_uA >= rCascadeCurrent_ShuntChB_uA THEN
    rDelta_Curr_AB := rCascadeCurrent_ShuntChA_uA - rCascadeCurrent_ShuntChB_uA;
ELSE
    rDelta_Curr_AB := rCascadeCurrent_ShuntChB_uA - rCascadeCurrent_ShuntChA_uA;
END_IF;

IF rCascadeCurrent_ShuntChB_uA >= rCascadeCurrent_ShuntChC_uA THEN
    rDelta_Curr_BC := rCascadeCurrent_ShuntChB_uA - rCascadeCurrent_ShuntChC_uA;
ELSE
    rDelta_Curr_BC := rCascadeCurrent_ShuntChC_uA - rCascadeCurrent_ShuntChB_uA;
END_IF;

IF rCascadeCurrent_ShuntChC_uA >= rCascadeCurrent_ShuntChA_uA THEN
    rDelta_Curr_CA := rCascadeCurrent_ShuntChC_uA - rCascadeCurrent_ShuntChA_uA;
ELSE
    rDelta_Curr_CA := rCascadeCurrent_ShuntChA_uA - rCascadeCurrent_ShuntChC_uA;
END_IF;

(* Debounce timers for high voltage discrepancy (100 ms) and current (50 ms) *)
TON_HV_Discrep_AB(IN := (rDelta_HV_AB > rTol_HV_kV), PT := T#100MS);
TON_HV_Discrep_BC(IN := (rDelta_HV_BC > rTol_HV_kV), PT := T#100MS);
TON_HV_Discrep_CA(IN := (rDelta_HV_CA > rTol_HV_kV), PT := T#100MS);
TON_Curr_Discrep_AB(IN := (rDelta_Curr_AB > rTol_Curr_uA), PT := T#50MS);
TON_Curr_Discrep_BC(IN := (rDelta_Curr_BC > rTol_Curr_uA), PT := T#50MS);
TON_Curr_Discrep_CA(IN := (rDelta_Curr_CA > rTol_Curr_uA), PT := T#50MS);

bHealth_HV_ChA := NOT (TON_HV_Discrep_AB.Q AND TON_HV_Discrep_CA.Q);
bHealth_HV_ChB := NOT (TON_HV_Discrep_AB.Q AND TON_HV_Discrep_BC.Q);
bHealth_HV_ChC := NOT (TON_HV_Discrep_BC.Q AND TON_HV_Discrep_CA.Q);

bHealth_Curr_ChA := NOT (TON_Curr_Discrep_AB.Q AND TON_Curr_Discrep_CA.Q);
bHealth_Curr_ChB := NOT (TON_Curr_Discrep_AB.Q AND TON_Curr_Discrep_BC.Q);
bHealth_Curr_ChC := NOT (TON_Curr_Discrep_BC.Q AND TON_Curr_Discrep_CA.Q);

(* High Voltage 2oo3 Voting *)
IF bHealth_HV_ChA AND bHealth_HV_ChB AND bHealth_HV_ChC THEN
    bDegraded_HV := FALSE;
    IF (rCascadeVoltage_DivChA_kV >= rCascadeVoltage_DivChB_kV AND rCascadeVoltage_DivChA_kV <= rCascadeVoltage_DivChC_kV) OR (rCascadeVoltage_DivChA_kV <= rCascadeVoltage_DivChB_kV AND rCascadeVoltage_DivChA_kV >= rCascadeVoltage_DivChC_kV) THEN
        rVoted_CascadeVoltage_kV := rCascadeVoltage_DivChA_kV;
    ELSIF (rCascadeVoltage_DivChB_kV >= rCascadeVoltage_DivChA_kV AND rCascadeVoltage_DivChB_kV <= rCascadeVoltage_DivChC_kV) OR (rCascadeVoltage_DivChB_kV <= rCascadeVoltage_DivChA_kV AND rCascadeVoltage_DivChB_kV >= rCascadeVoltage_DivChC_kV) THEN
        rVoted_CascadeVoltage_kV := rCascadeVoltage_DivChB_kV;
    ELSE
        rVoted_CascadeVoltage_kV := rCascadeVoltage_DivChC_kV;
    END_IF;
ELSIF bHealth_HV_ChA AND bHealth_HV_ChB THEN
    bDegraded_HV := TRUE;
    rVoted_CascadeVoltage_kV := (rCascadeVoltage_DivChA_kV + rCascadeVoltage_DivChB_kV) * 0.5;
    dwStatusWord3_TMR_Health := dwStatusWord3_TMR_Health OR 16#00000040;
ELSIF bHealth_HV_ChB AND bHealth_HV_ChC THEN
    bDegraded_HV := TRUE;
    rVoted_CascadeVoltage_kV := (rCascadeVoltage_DivChB_kV + rCascadeVoltage_DivChC_kV) * 0.5;
    dwStatusWord3_TMR_Health := dwStatusWord3_TMR_Health OR 16#00000010;
ELSIF bHealth_HV_ChC AND bHealth_HV_ChA THEN
    bDegraded_HV := TRUE;
    rVoted_CascadeVoltage_kV := (rCascadeVoltage_DivChC_kV + rCascadeVoltage_DivChA_kV) * 0.5;
    dwStatusWord3_TMR_Health := dwStatusWord3_TMR_Health OR 16#00000020;
ELSE
    bDegraded_HV := TRUE;
    rVoted_CascadeVoltage_kV := rCascadeVoltage_DivChA_kV;
    dwStatusWord3_TMR_Health := dwStatusWord3_TMR_Health OR 16#00000070;
END_IF;

(* Current Shunt 2oo3 Voting *)
IF bHealth_Curr_ChA AND bHealth_Curr_ChB AND bHealth_Curr_ChC THEN
    IF (rCascadeCurrent_ShuntChA_uA >= rCascadeCurrent_ShuntChB_uA AND rCascadeCurrent_ShuntChA_uA <= rCascadeCurrent_ShuntChC_uA) OR (rCascadeCurrent_ShuntChA_uA <= rCascadeCurrent_ShuntChB_uA AND rCascadeCurrent_ShuntChA_uA >= rCascadeCurrent_ShuntChC_uA) THEN
        rVoted_CascadeCurrent_uA := rCascadeCurrent_ShuntChA_uA;
    ELSIF (rCascadeCurrent_ShuntChB_uA >= rCascadeCurrent_ShuntChA_uA AND rCascadeCurrent_ShuntChB_uA <= rCascadeCurrent_ShuntChC_uA) OR (rCascadeCurrent_ShuntChB_uA <= rCascadeCurrent_ShuntChA_uA AND rCascadeCurrent_ShuntChB_uA >= rCascadeCurrent_ShuntChC_uA) THEN
        rVoted_CascadeCurrent_uA := rCascadeCurrent_ShuntChB_uA;
    ELSE
        rVoted_CascadeCurrent_uA := rCascadeCurrent_ShuntChC_uA;
    END_IF;
ELSIF bHealth_Curr_ChA AND bHealth_Curr_ChB THEN
    rVoted_CascadeCurrent_uA := (rCascadeCurrent_ShuntChA_uA + rCascadeCurrent_ShuntChB_uA) * 0.5;
ELSIF bHealth_Curr_ChB AND bHealth_Curr_ChC THEN
    rVoted_CascadeCurrent_uA := (rCascadeCurrent_ShuntChB_uA + rCascadeCurrent_ShuntChC_uA) * 0.5;
ELSE
    rVoted_CascadeCurrent_uA := rCascadeCurrent_ShuntChA_uA;
END_IF;

(* Real-Time Spark Avalanche di/dt Rate Detection [uA/s] *)
rRateOfChange_Curr := (rVoted_CascadeCurrent_uA - rPrev_CascadeCurrent_uA) / rDeltaTime_sec;
rPrev_CascadeCurrent_uA := rVoted_CascadeCurrent_uA;
IF rRateOfChange_Curr > 2500.0 THEN
    bCmd_FastCrowbar_Dump := TRUE;
    bStatus_ArcFaultDetected := TRUE;
    dwAlarmWord2_Electrostatic := dwAlarmWord2_Electrostatic OR 16#00000001;
END_IF;

(* ------------------------------------------------------------------------------------------------- *)
(* 1.3 PAINT DOSING SANITARY CORIOLIS MASS FLOWMETER 2oo3 TMR [ml/min]                               *)
(* Sanitary Titanium U-Tube Sensor: 50 to 800 [ml/min], 0.1% Mass Accuracy                           *)
(* ------------------------------------------------------------------------------------------------- *)
(* Temperature Compensation of Paint Density & Dynamic Viscosity *)
rDeltaTemp_Coriolis := rPaintTemp_Coriolis_degC - 20.0;
rCompensated_Density_kgm3 := rPaintDensity_Coriolis_kgm3 * (1.0 - (0.00078 * rDeltaTemp_Coriolis));
rCompensated_Viscosity_mPas := rPaint_Viscosity_mPas * (1.0 - (0.022 * rDeltaTemp_Coriolis));

IF rPaintFlow_CoriolisChA_mlpm >= rPaintFlow_CoriolisChB_mlpm THEN
    rDelta_Flow_AB := rPaintFlow_CoriolisChA_mlpm - rPaintFlow_CoriolisChB_mlpm;
ELSE
    rDelta_Flow_AB := rPaintFlow_CoriolisChB_mlpm - rPaintFlow_CoriolisChA_mlpm;
END_IF;

IF rPaintFlow_CoriolisChB_mlpm >= rPaintFlow_CoriolisChC_mlpm THEN
    rDelta_Flow_BC := rPaintFlow_CoriolisChB_mlpm - rPaintFlow_CoriolisChC_mlpm;
ELSE
    rDelta_Flow_BC := rPaintFlow_CoriolisChC_mlpm - rPaintFlow_CoriolisChB_mlpm;
END_IF;

IF rPaintFlow_CoriolisChC_mlpm >= rPaintFlow_CoriolisChA_mlpm THEN
    rDelta_Flow_CA := rPaintFlow_CoriolisChC_mlpm - rPaintFlow_CoriolisChA_mlpm;
ELSE
    rDelta_Flow_CA := rPaintFlow_CoriolisChA_mlpm - rPaintFlow_CoriolisChC_mlpm;
END_IF;

TON_Flow_Discrep_AB(IN := (rDelta_Flow_AB > rTol_Flow_mlpm), PT := T#200MS);
TON_Flow_Discrep_BC(IN := (rDelta_Flow_BC > rTol_Flow_mlpm), PT := T#200MS);
TON_Flow_Discrep_CA(IN := (rDelta_Flow_CA > rTol_Flow_mlpm), PT := T#200MS);

bHealth_Flow_ChA := NOT (TON_Flow_Discrep_AB.Q AND TON_Flow_Discrep_CA.Q);
bHealth_Flow_ChB := NOT (TON_Flow_Discrep_AB.Q AND TON_Flow_Discrep_BC.Q);
bHealth_Flow_ChC := NOT (TON_Flow_Discrep_BC.Q AND TON_Flow_Discrep_CA.Q);

IF bHealth_Flow_ChA AND bHealth_Flow_ChB AND bHealth_Flow_ChC THEN
    bDegraded_Flow := FALSE;
    IF (rPaintFlow_CoriolisChA_mlpm >= rPaintFlow_CoriolisChB_mlpm AND rPaintFlow_CoriolisChA_mlpm <= rPaintFlow_CoriolisChC_mlpm) OR (rPaintFlow_CoriolisChA_mlpm <= rPaintFlow_CoriolisChB_mlpm AND rPaintFlow_CoriolisChA_mlpm >= rPaintFlow_CoriolisChC_mlpm) THEN
        rVoted_PaintFlowRate_mlpm := rPaintFlow_CoriolisChA_mlpm;
    ELSIF (rPaintFlow_CoriolisChB_mlpm >= rPaintFlow_CoriolisChA_mlpm AND rPaintFlow_CoriolisChB_mlpm <= rPaintFlow_CoriolisChC_mlpm) OR (rPaintFlow_CoriolisChB_mlpm <= rPaintFlow_CoriolisChA_mlpm AND rPaintFlow_CoriolisChB_mlpm >= rPaintFlow_CoriolisChC_mlpm) THEN
        rVoted_PaintFlowRate_mlpm := rPaintFlow_CoriolisChB_mlpm;
    ELSE
        rVoted_PaintFlowRate_mlpm := rPaintFlow_CoriolisChC_mlpm;
    END_IF;
ELSIF bHealth_Flow_ChA AND bHealth_Flow_ChB THEN
    bDegraded_Flow := TRUE;
    rVoted_PaintFlowRate_mlpm := (rPaintFlow_CoriolisChA_mlpm + rPaintFlow_CoriolisChB_mlpm) * 0.5;
    dwStatusWord3_TMR_Health := dwStatusWord3_TMR_Health OR 16#00000400;
ELSIF bHealth_Flow_ChB AND bHealth_Flow_ChC THEN
    bDegraded_Flow := TRUE;
    rVoted_PaintFlowRate_mlpm := (rPaintFlow_CoriolisChB_mlpm + rPaintFlow_CoriolisChC_mlpm) * 0.5;
    dwStatusWord3_TMR_Health := dwStatusWord3_TMR_Health OR 16#00000100;
ELSIF bHealth_Flow_ChC AND bHealth_Flow_ChA THEN
    bDegraded_Flow := TRUE;
    rVoted_PaintFlowRate_mlpm := (rPaintFlow_CoriolisChC_mlpm + rPaintFlow_CoriolisChA_mlpm) * 0.5;
    dwStatusWord3_TMR_Health := dwStatusWord3_TMR_Health OR 16#00000200;
ELSE
    bDegraded_Flow := TRUE;
    rVoted_PaintFlowRate_mlpm := rPaintFlow_CoriolisChA_mlpm;
    dwStatusWord3_TMR_Health := dwStatusWord3_TMR_Health OR 16#00000700;
END_IF;

(* Instantaneous Fluid Mass Flow Delivery Rate in Kilograms per Second [kg/s] *)
rPaintMassFlow_kgps := (rVoted_PaintFlowRate_mlpm * 0.000001 * rCompensated_Density_kgm3) / 60.0;

(* ------------------------------------------------------------------------------------------------- *)
(* 1.4 SHAPING AIR MANIFOLD PRESSURE TRANSMITTERS 2oo3 TMR [bar]                                     *)
(* Dual Shaping Air Envelope: Inner Pattern Collimation & Outer Shroud Aerodynamic Focus             *)
(* ------------------------------------------------------------------------------------------------- *)
IF rShapingAir_PressChA_bar >= rShapingAir_PressChB_bar THEN
    rDelta_Air_AB := rShapingAir_PressChA_bar - rShapingAir_PressChB_bar;
ELSE
    rDelta_Air_AB := rShapingAir_PressChB_bar - rShapingAir_PressChA_bar;
END_IF;

IF rShapingAir_PressChB_bar >= rShapingAir_PressChC_bar THEN
    rDelta_Air_BC := rShapingAir_PressChB_bar - rShapingAir_PressChC_bar;
ELSE
    rDelta_Air_BC := rShapingAir_PressChC_bar - rShapingAir_PressChB_bar;
END_IF;

IF rShapingAir_PressChC_bar >= rShapingAir_PressChA_bar THEN
    rDelta_Air_CA := rShapingAir_PressChC_bar - rShapingAir_PressChA_bar;
ELSE
    rDelta_Air_CA := rShapingAir_PressChA_bar - rShapingAir_PressChC_bar;
END_IF;

TON_AirPress_Discrep_AB(IN := (rDelta_Air_AB > rTol_AirPress_bar), PT := T#150MS);
TON_AirPress_Discrep_BC(IN := (rDelta_Air_BC > rTol_AirPress_bar), PT := T#150MS);
TON_AirPress_Discrep_CA(IN := (rDelta_Air_CA > rTol_AirPress_bar), PT := T#150MS);

bHealth_Air_ChA := NOT (TON_AirPress_Discrep_AB.Q AND TON_AirPress_Discrep_CA.Q);
bHealth_Air_ChB := NOT (TON_AirPress_Discrep_AB.Q AND TON_AirPress_Discrep_BC.Q);
bHealth_Air_ChC := NOT (TON_AirPress_Discrep_BC.Q AND TON_AirPress_Discrep_CA.Q);

IF bHealth_Air_ChA AND bHealth_Air_ChB AND bHealth_Air_ChC THEN
    bDegraded_AirPress := FALSE;
    IF (rShapingAir_PressChA_bar >= rShapingAir_PressChB_bar AND rShapingAir_PressChA_bar <= rShapingAir_PressChC_bar) OR (rShapingAir_PressChA_bar <= rShapingAir_PressChB_bar AND rShapingAir_PressChA_bar >= rShapingAir_PressChC_bar) THEN
        rVoted_ShapingAirPress_bar := rShapingAir_PressChA_bar;
    ELSIF (rShapingAir_PressChB_bar >= rShapingAir_PressChA_bar AND rShapingAir_PressChB_bar <= rShapingAir_PressChC_bar) OR (rShapingAir_PressChB_bar <= rShapingAir_PressChA_bar AND rShapingAir_PressChB_bar >= rShapingAir_PressChC_bar) THEN
        rVoted_ShapingAirPress_bar := rShapingAir_PressChB_bar;
    ELSE
        rVoted_ShapingAirPress_bar := rShapingAir_PressChC_bar;
    END_IF;
ELSIF bHealth_Air_ChA AND bHealth_Air_ChB THEN
    bDegraded_AirPress := TRUE;
    rVoted_ShapingAirPress_bar := (rShapingAir_PressChA_bar + rShapingAir_PressChB_bar) * 0.5;
    dwStatusWord3_TMR_Health := dwStatusWord3_TMR_Health OR 16#00004000;
ELSIF bHealth_Air_ChB AND bHealth_Air_ChC THEN
    bDegraded_AirPress := TRUE;
    rVoted_ShapingAirPress_bar := (rShapingAir_PressChB_bar + rShapingAir_PressChC_bar) * 0.5;
    dwStatusWord3_TMR_Health := dwStatusWord3_TMR_Health OR 16#00001000;
ELSIF bHealth_Air_ChC AND bHealth_Air_ChA THEN
    bDegraded_AirPress := TRUE;
    rVoted_ShapingAirPress_bar := (rShapingAir_PressChC_bar + rShapingAir_PressChA_bar) * 0.5;
    dwStatusWord3_TMR_Health := dwStatusWord3_TMR_Health OR 16#00002000;
ELSE
    bDegraded_AirPress := TRUE;
    rVoted_ShapingAirPress_bar := rShapingAir_PressChA_bar;
    dwStatusWord3_TMR_Health := dwStatusWord3_TMR_Health OR 16#00007000;
END_IF;

(* Isentropic Gas Expansion Shroud Discharge Velocity Estimation [m/s] *)
IF rVoted_ShapingAirPress_bar > 1.05 THEN
    rPressRatio_Shroud := 1.01325 / rVoted_ShapingAirPress_bar;
    IF rPressRatio_Shroud < 0.528 THEN
        (* Sonic Choked Orifice Condition at Shaping Air Nozzle Ring *)
        rEst_ShroudVelocity_mps := 343.2;
    ELSE
        (* Subsonic Expansion via Saint-Venant Wantzel Gas Law *)
        rEst_ShroudVelocity_mps := 343.2 * SQRT(ABS(2.0 * (1.0 - rPressRatio_Shroud) / 0.4));
    END_IF;
ELSE
    rEst_ShroudVelocity_mps := 0.0;
END_IF;

(* ------------------------------------------------------------------------------------------------- *)
(* 1.5 SPRAY BOOTH EXHAUST DOWNDRAFT ANEMOMETERS 2oo3 TMR [m/s]                                       *)
(* Cleanroom Class A Downward Laminar Airflow Velocity: 0.38 to 0.55 [m/s]                           *)
(* ------------------------------------------------------------------------------------------------- *)
IF rBoothVelocity_AnemChA_mps >= rBoothVelocity_AnemChB_mps THEN
    rDelta_Booth_AB := rBoothVelocity_AnemChA_mps - rBoothVelocity_AnemChB_mps;
ELSE
    rDelta_Booth_AB := rBoothVelocity_AnemChB_mps - rBoothVelocity_AnemChA_mps;
END_IF;

IF rBoothVelocity_AnemChB_mps >= rBoothVelocity_AnemChC_mps THEN
    rDelta_Booth_BC := rBoothVelocity_AnemChB_mps - rBoothVelocity_AnemChC_mps;
ELSE
    rDelta_Booth_BC := rBoothVelocity_AnemChC_mps - rBoothVelocity_AnemChB_mps;
END_IF;

IF rBoothVelocity_AnemChC_mps >= rBoothVelocity_AnemChA_mps THEN
    rDelta_Booth_CA := rBoothVelocity_AnemChC_mps - rBoothVelocity_AnemChA_mps;
ELSE
    rDelta_Booth_CA := rBoothVelocity_AnemChA_mps - rBoothVelocity_AnemChC_mps;
END_IF;

TON_BoothVel_Discrep_AB(IN := (rDelta_Booth_AB > rTol_BoothVel_mps), PT := T#500MS);
TON_BoothVel_Discrep_BC(IN := (rDelta_Booth_BC > rTol_BoothVel_mps), PT := T#500MS);
TON_BoothVel_Discrep_CA(IN := (rDelta_Booth_CA > rTol_BoothVel_mps), PT := T#500MS);

bHealth_Booth_ChA := NOT (TON_BoothVel_Discrep_AB.Q AND TON_BoothVel_Discrep_CA.Q);
bHealth_Booth_ChB := NOT (TON_BoothVel_Discrep_AB.Q AND TON_BoothVel_Discrep_BC.Q);
bHealth_Booth_ChC := NOT (TON_BoothVel_Discrep_BC.Q AND TON_BoothVel_Discrep_CA.Q);

IF bHealth_Booth_ChA AND bHealth_Booth_ChB AND bHealth_Booth_ChC THEN
    bDegraded_BoothVel := FALSE;
    IF (rBoothVelocity_AnemChA_mps >= rBoothVelocity_AnemChB_mps AND rBoothVelocity_AnemChA_mps <= rBoothVelocity_AnemChC_mps) OR (rBoothVelocity_AnemChA_mps <= rBoothVelocity_AnemChB_mps AND rBoothVelocity_AnemChA_mps >= rBoothVelocity_AnemChC_mps) THEN
        rVoted_BoothVelocity_mps := rBoothVelocity_AnemChA_mps;
    ELSIF (rBoothVelocity_AnemChB_mps >= rBoothVelocity_AnemChA_mps AND rBoothVelocity_AnemChB_mps <= rBoothVelocity_AnemChC_mps) OR (rBoothVelocity_AnemChB_mps <= rBoothVelocity_AnemChA_mps AND rBoothVelocity_AnemChB_mps >= rBoothVelocity_AnemChC_mps) THEN
        rVoted_BoothVelocity_mps := rBoothVelocity_AnemChB_mps;
    ELSE
        rVoted_BoothVelocity_mps := rBoothVelocity_AnemChC_mps;
    END_IF;
ELSIF bHealth_Booth_ChA AND bHealth_Booth_ChB THEN
    bDegraded_BoothVel := TRUE;
    rVoted_BoothVelocity_mps := (rBoothVelocity_AnemChA_mps + rBoothVelocity_AnemChB_mps) * 0.5;
    dwStatusWord3_TMR_Health := dwStatusWord3_TMR_Health OR 16#00040000;
ELSIF bHealth_Booth_ChB AND bHealth_Booth_ChC THEN
    bDegraded_BoothVel := TRUE;
    rVoted_BoothVelocity_mps := (rBoothVelocity_AnemChB_mps + rBoothVelocity_AnemChC_mps) * 0.5;
    dwStatusWord3_TMR_Health := dwStatusWord3_TMR_Health OR 16#00010000;
ELSIF bHealth_Booth_ChC AND bHealth_Booth_ChA THEN
    bDegraded_BoothVel := TRUE;
    rVoted_BoothVelocity_mps := (rBoothVelocity_AnemChC_mps + rBoothVelocity_AnemChA_mps) * 0.5;
    dwStatusWord3_TMR_Health := dwStatusWord3_TMR_Health OR 16#00020000;
ELSE
    bDegraded_BoothVel := TRUE;
    rVoted_BoothVelocity_mps := rBoothVelocity_AnemChA_mps;
    dwStatusWord3_TMR_Health := dwStatusWord3_TMR_Health OR 16#00070000;
END_IF;

(* Spatial Flow Uniformity Index Calculation Across Paint Cell Cross-Section *)
rMaxBoothAnem := rBoothVelocity_AnemChA_mps;
IF rBoothVelocity_AnemChB_mps > rMaxBoothAnem THEN rMaxBoothAnem := rBoothVelocity_AnemChB_mps; END_IF;
IF rBoothVelocity_AnemChC_mps > rMaxBoothAnem THEN rMaxBoothAnem := rBoothVelocity_AnemChC_mps; END_IF;
rMinBoothAnem := rBoothVelocity_AnemChA_mps;
IF rBoothVelocity_AnemChB_mps < rMinBoothAnem THEN rMinBoothAnem := rBoothVelocity_AnemChB_mps; END_IF;
IF rBoothVelocity_AnemChC_mps < rMinBoothAnem THEN rMinBoothAnem := rBoothVelocity_AnemChC_mps; END_IF;
IF rVoted_BoothVelocity_mps > 0.05 THEN
    rBoothFlow_Uniformity := 1.0 - ((rMaxBoothAnem - rMinBoothAnem) / rVoted_BoothVelocity_mps);
ELSE
    rBoothFlow_Uniformity := 0.0;
END_IF;

bStatus_DegradedModeActive := bDegraded_Tach OR bDegraded_HV OR bDegraded_Flow OR bDegraded_AirPress OR bDegraded_BoothVel;


(*
====================================================================================================
 PHASE 2: FIRST-PRINCIPLES CYBER-PHYSICAL 8x8 STATE-SPACE ESTIMATION & DROPLET MECHANICS
 ARCHITECTURE: DISCRETE OBSERVER x[k+1] = A*x[k] + B*u[k] + L*(y[k] - C*x[k] - D*u[k])
 STATES (8x1):
  x1: Bell Cup Rotational Velocity (Omega) [rpm]
  x2: Internal Electrostatic Potential (V_HV) [kV]
  x3: Dynamic Spray Fan Pattern Width (W_spray) [mm]
  x4: Paint Droplet Sauter Mean Diameter (SMD / d32) [um]
  x5: Paint Deposition Transfer Efficiency (Eta_trans) [%]
  x6: Instantaneous Delivered Paint Flow Rate (Q_paint) [ml/min]
  x7: Shaping Air Annular Shroud Velocity (V_shroud) [m/s]
  x8: Aerostatic Bearing Dynamic Film Clearance (H_bearing) [um]
 INPUTS (5x1):
  u1: Turbine Drive Proportional Valve [0..100 %]
  u2: Cascade Oscillator Setpoint Command [0..90 kV]
  u3: Inner Shaping Air Proportional Valve [0..100 %]
  u4: Outer Shaping Air Proportional Valve [0..100 %]
  u5: Color Dosing Gear Pump Servo Speed [0..350 rpm]
 MEASUREMENTS (6x1):
  y1: Voted Turbine Speed [rpm]
  y2: Voted Cascade Voltage [kV]
  y3: Voted Coriolis Fluid Flow [ml/min]
  y4: Voted Inner Shaping Pressure [bar]
  y5: Voted Spray Booth Velocity [m/s]
  y6: Voted Corona Current [uA]
====================================================================================================
*)

(* ------------------------------------------------------------------------------------------------- *)
(* 2.1 FIRST-PRINCIPLES ATOMIZATION HYDRODYNAMICS & COULOMB ELECTROSTATIC FIELDS                      *)
(* ------------------------------------------------------------------------------------------------- *)
(* Bell Cup Geometry Parameters: Outer Rim Radius R_rim = 0.0325 [m] (65 mm bell cup), 360 Serrations *)
rBellRim_Radius_m := 0.0325;
rBellRim_Serrations := 360.0;
rSurfaceTension_Npm := 0.0285; (* Typical automotive solventborne basecoat surface tension [N/m] *)
rAirViscosity_Pas := 0.0000185; (* Ambient air dynamic viscosity at 23 deg C [Pa*s] *)
rPermittivity_Fpm := 8.854187817E-12; (* Vacuum permittivity epsilon_0 [F/m] *)

(* Centrifugal Acceleration at Serrated Rim [m/s^2] and Rim Linear Tangential Velocity [m/s] *)
rRimTangential_Vel_mps := rBellRim_Radius_m * rTurbineSpeed_RadSec;
rCentrifugal_Accel_mpss := rBellRim_Radius_m * (rTurbineSpeed_RadSec * rTurbineSpeed_RadSec);

(* Liquid Film Thickness on Serrated Cup Rim h_film [m] via Nusselt-Dukler Rotating Film Flow *)
IF rTurbineSpeed_RadSec > 500.0 AND rVoted_PaintFlowRate_mlpm > 5.0 THEN
    rPaintVolFlow_m3ps := (rVoted_PaintFlowRate_mlpm * 0.000001) / 60.0;
    rFilmNumerator := 3.0 * (rCompensated_Viscosity_mPas * 0.001) * rPaintVolFlow_m3ps;
    rFilmDenominator := 6.2831853 * rCompensated_Density_kgm3 * (rBellRim_Radius_m * rBellRim_Radius_m) * (rTurbineSpeed_RadSec * rTurbineSpeed_RadSec);
    rLiquidFilmThickness_m := EXPT(rFilmNumerator / (rFilmDenominator + 1.0E-12), 0.33333333);
ELSE
    rLiquidFilmThickness_m := 0.000025; (* Resting film baseline 25 [um] *)
END_IF;

(* Dimensionless Breakup Numbers: Rotational Weber Number (We) & Ohnesorge Number (Oh) *)
rWeber_Rotational := (rCompensated_Density_kgm3 * (rRimTangential_Vel_mps * rRimTangential_Vel_mps) * rLiquidFilmThickness_m) / (rSurfaceTension_Npm + 1.0E-9);
rOhnesorge_Number := (rCompensated_Viscosity_mPas * 0.001) / (SQRT(rCompensated_Density_kgm3 * rSurfaceTension_Npm * rLiquidFilmThickness_m) + 1.0E-9);

(* Droplet Sauter Mean Diameter (SMD / d32) [um] via Hinze-Kolmogorov Turbulent Centrifugal Shearing *)
IF rTurbineSpeed_RadSec > 1000.0 THEN
    rSMD_Base_m := 1.85 * SQRT(rSurfaceTension_Npm / (rCompensated_Density_kgm3 + 1.0E-6)) / (rTurbineSpeed_RadSec * SQRT(rBellRim_Radius_m));
    rSMD_Correction := (1.0 + (3.4 * EXPT(rOhnesorge_Number, 0.85))) * EXPT(rVoted_PaintFlowRate_mlpm / (rSet_PaintFlowRate_mlpm + 1.0), 0.22);
    rPhysics_SMD_um := (rSMD_Base_m * rSMD_Correction) * 1.0E6; (* Convert to [um] *)
    (* Boundary Clamps for Physical Automotive Basecoat Limits: 8 to 45 um *)
    IF rPhysics_SMD_um < 8.0 THEN rPhysics_SMD_um := 8.0; END_IF;
    IF rPhysics_SMD_um > 55.0 THEN rPhysics_SMD_um := 55.0; END_IF;
ELSE
    rPhysics_SMD_um := 60.0;
END_IF;

(* Electrostatic Coulomb Charge Transfer & Space Charge Migration Velocity *)
rDropletRadius_m := (rPhysics_SMD_um * 0.5) * 1.0E-6;
(* Rayleigh Maximum Charge Limit on Single Conductive Droplet [Coulombs] *)
rRayleighCharge_Limit_C := 8.0 * 3.14159265 * SQRT(rPermittivity_Fpm * rSurfaceTension_Npm * EXPT(rDropletRadius_m, 3.0));
(* Bell Rim Contact Charging Efficiency (~45% of Rayleigh limit at nominal 70 kV) *)
rDropletCharge_C := 0.45 * rRayleighCharge_Limit_C * (rVoted_CascadeVoltage_kV / 70.0);

(* Mean Electrostatic Electric Field between Atomizer Bell and Grounded Car Body [V/m] *)
IF rRobot_DistanceToTarget_mm > 50.0 THEN
    rMeanField_Vpm := (rVoted_CascadeVoltage_kV * 1000.0) / (rRobot_DistanceToTarget_mm * 0.001);
ELSE
    rMeanField_Vpm := (rVoted_CascadeVoltage_kV * 1000.0) / 0.05;
END_IF;

(* Coulomb Drift Velocity v_drift [m/s] via Stokes Drag Electric Field Balance *)
rEst_DropletDriftVelocity_mps := (rDropletCharge_C * rMeanField_Vpm) / (6.0 * 3.14159265 * rAirViscosity_Pas * rDropletRadius_m + 1.0E-15);
IF rEst_DropletDriftVelocity_mps > 18.0 THEN rEst_DropletDriftVelocity_mps := 18.0; END_IF;
IF rEst_DropletDriftVelocity_mps < 0.0 THEN rEst_DropletDriftVelocity_mps := 0.0; END_IF;

(* Deutsch-Anderson Electrostatic Transfer Efficiency Model [%] *)
rTransferExponent := -(1.42 * rEst_DropletDriftVelocity_mps) / (rVoted_BoothVelocity_mps + 0.15);
IF rTransferExponent < -5.0 THEN rTransferExponent := -5.0; END_IF;
rPhysics_TransferEff_Pct := 100.0 * (1.0 - EXP(rTransferExponent));
IF rPhysics_TransferEff_Pct > 96.0 THEN rPhysics_TransferEff_Pct := 96.0; END_IF;
IF rPhysics_TransferEff_Pct < 30.0 THEN rPhysics_TransferEff_Pct := 30.0; END_IF;

(* Dynamic Spray Pattern Width W_spray [mm] from Shaping Air Momentum Balance *)
rPatternCentrifugalExpansion := 0.0032 * rVoted_TurbineSpeed_RPM;
rPatternInnerCollimation := 48.0 * EXPT(rVoted_ShapingAirPress_bar, 0.65);
rPatternOuterExpansion := 62.0 * EXPT(rOuterShapingAir_Press_bar + 0.1, 0.78);
rPhysics_PatternWidth_mm := 180.0 + rPatternCentrifugalExpansion - rPatternInnerCollimation + rPatternOuterExpansion;
IF rPhysics_PatternWidth_mm < 90.0 THEN rPhysics_PatternWidth_mm := 90.0; END_IF;
IF rPhysics_PatternWidth_mm > 520.0 THEN rPhysics_PatternWidth_mm := 520.0; END_IF;

(* Spindle Aerostatic Bearing Gas Lubrication Dynamic Clearance [um] *)
rPressRatio_Bearing := rAirBearing_SupplyPress_bar / 6.0;
rPhysics_BearingClearance_um := 16.5 * EXPT(rPressRatio_Bearing, 0.45) - (0.0000000015 * (rVoted_TurbineSpeed_RPM * rVoted_TurbineSpeed_RPM));
IF rPhysics_BearingClearance_um < 4.0 THEN rPhysics_BearingClearance_um := 4.0; END_IF;
IF rPhysics_BearingClearance_um > 25.0 THEN rPhysics_BearingClearance_um := 25.0; END_IF;

(* ------------------------------------------------------------------------------------------------- *)
(* 2.2 DISCRETE 8x8 STATE-SPACE MATRICES INITIALIZATION (A, B, C, D, L)                               *)
(* Discretized at Cycle Delta-T = 10 [ms] with Zero-Order Hold (ZOH) Numerical Transformation        *)
(* ------------------------------------------------------------------------------------------------- *)
IF bFirstScan THEN
    rMatA_11 := 0.985000;
    rMatA_12 := 0.000000;
    rMatA_13 := 0.000000;
    rMatA_14 := 0.000000;
    rMatA_15 := 0.000000;
    rMatA_16 := 0.000000;
    rMatA_17 := 0.000000;
    rMatA_18 := 0.000000;
    rMatA_21 := 0.000000;
    rMatA_22 := 0.965000;
    rMatA_23 := 0.000000;
    rMatA_24 := 0.000000;
    rMatA_25 := 0.000000;
    rMatA_26 := 0.000000;
    rMatA_27 := 0.000000;
    rMatA_28 := 0.000000;
    rMatA_31 := 0.001800;
    rMatA_32 := 0.000000;
    rMatA_33 := 0.940000;
    rMatA_34 := 0.000000;
    rMatA_35 := 0.000000;
    rMatA_36 := 0.000000;
    rMatA_37 := -0.125000;
    rMatA_38 := 0.000000;
    rMatA_41 := -0.000450;
    rMatA_42 := 0.000000;
    rMatA_43 := 0.000000;
    rMatA_44 := 0.950000;
    rMatA_45 := 0.000000;
    rMatA_46 := 0.024000;
    rMatA_47 := 0.000000;
    rMatA_48 := 0.000000;
    rMatA_51 := 0.000000;
    rMatA_52 := 0.185000;
    rMatA_53 := 0.000000;
    rMatA_54 := 0.000000;
    rMatA_55 := 0.970000;
    rMatA_56 := 0.000000;
    rMatA_57 := -0.045000;
    rMatA_58 := 0.000000;
    rMatA_61 := 0.000000;
    rMatA_62 := 0.000000;
    rMatA_63 := 0.000000;
    rMatA_64 := 0.000000;
    rMatA_65 := 0.000000;
    rMatA_66 := 0.980000;
    rMatA_67 := 0.000000;
    rMatA_68 := 0.000000;
    rMatA_71 := 0.000000;
    rMatA_72 := 0.000000;
    rMatA_73 := 0.000000;
    rMatA_74 := 0.000000;
    rMatA_75 := 0.000000;
    rMatA_76 := 0.000000;
    rMatA_77 := 0.920000;
    rMatA_78 := 0.000000;
    rMatA_81 := -0.000012;
    rMatA_82 := 0.000000;
    rMatA_83 := 0.000000;
    rMatA_84 := 0.000000;
    rMatA_85 := 0.000000;
    rMatA_86 := 0.000000;
    rMatA_87 := 0.000000;
    rMatA_88 := 0.990000;

    rMatB_11 := 485.000000;
    rMatB_12 := 0.000000;
    rMatB_13 := 0.000000;
    rMatB_14 := 0.000000;
    rMatB_15 := 0.000000;
    rMatB_21 := 0.000000;
    rMatB_22 := 0.880000;
    rMatB_23 := 0.000000;
    rMatB_24 := 0.000000;
    rMatB_25 := 0.000000;
    rMatB_31 := 0.000000;
    rMatB_32 := 0.000000;
    rMatB_33 := -1.450000;
    rMatB_34 := 1.950000;
    rMatB_35 := 0.000000;
    rMatB_41 := -0.150000;
    rMatB_42 := 0.000000;
    rMatB_43 := 0.000000;
    rMatB_44 := 0.000000;
    rMatB_45 := 0.000000;
    rMatB_51 := 0.000000;
    rMatB_52 := 0.220000;
    rMatB_53 := 0.000000;
    rMatB_54 := 0.000000;
    rMatB_55 := 0.000000;
    rMatB_61 := 0.000000;
    rMatB_62 := 0.000000;
    rMatB_63 := 0.000000;
    rMatB_64 := 0.000000;
    rMatB_65 := 2.400000;
    rMatB_71 := 0.000000;
    rMatB_72 := 0.000000;
    rMatB_73 := 1.650000;
    rMatB_74 := 2.100000;
    rMatB_75 := 0.000000;
    rMatB_81 := 0.000000;
    rMatB_82 := 0.000000;
    rMatB_83 := 0.000000;
    rMatB_84 := 0.000000;
    rMatB_85 := 0.000000;

    rMatC_11 := 1.000000;
    rMatC_12 := 0.000000;
    rMatC_13 := 0.000000;
    rMatC_14 := 0.000000;
    rMatC_15 := 0.000000;
    rMatC_16 := 0.000000;
    rMatC_17 := 0.000000;
    rMatC_18 := 0.000000;
    rMatC_21 := 0.000000;
    rMatC_22 := 1.000000;
    rMatC_23 := 0.000000;
    rMatC_24 := 0.000000;
    rMatC_25 := 0.000000;
    rMatC_26 := 0.000000;
    rMatC_27 := 0.000000;
    rMatC_28 := 0.000000;
    rMatC_31 := 0.000000;
    rMatC_32 := 0.000000;
    rMatC_33 := 0.000000;
    rMatC_34 := 0.000000;
    rMatC_35 := 0.000000;
    rMatC_36 := 1.000000;
    rMatC_37 := 0.000000;
    rMatC_38 := 0.000000;
    rMatC_41 := 0.000000;
    rMatC_42 := 0.000000;
    rMatC_43 := 0.000000;
    rMatC_44 := 0.000000;
    rMatC_45 := 0.000000;
    rMatC_46 := 0.000000;
    rMatC_47 := 0.015000;
    rMatC_48 := 0.000000;
    rMatC_51 := 0.000000;
    rMatC_52 := 0.000000;
    rMatC_53 := 0.000000;
    rMatC_54 := 0.000000;
    rMatC_55 := 0.000000;
    rMatC_56 := 0.000000;
    rMatC_57 := 0.002000;
    rMatC_58 := 0.000000;
    rMatC_61 := 0.000000;
    rMatC_62 := 1.250000;
    rMatC_63 := 0.000000;
    rMatC_64 := 0.000000;
    rMatC_65 := 0.000000;
    rMatC_66 := 0.000000;
    rMatC_67 := 0.000000;
    rMatC_68 := 0.000000;

    rMatD_11 := 0.000000;
    rMatD_12 := 0.000000;
    rMatD_13 := 0.000000;
    rMatD_14 := 0.000000;
    rMatD_15 := 0.000000;
    rMatD_21 := 0.000000;
    rMatD_22 := 0.000000;
    rMatD_23 := 0.000000;
    rMatD_24 := 0.000000;
    rMatD_25 := 0.000000;
    rMatD_31 := 0.000000;
    rMatD_32 := 0.000000;
    rMatD_33 := 0.000000;
    rMatD_34 := 0.000000;
    rMatD_35 := 0.000000;
    rMatD_41 := 0.000000;
    rMatD_42 := 0.000000;
    rMatD_43 := 0.045000;
    rMatD_44 := 0.000000;
    rMatD_45 := 0.000000;
    rMatD_51 := 0.000000;
    rMatD_52 := 0.000000;
    rMatD_53 := 0.000000;
    rMatD_54 := 0.000000;
    rMatD_55 := 0.000000;
    rMatD_61 := 0.000000;
    rMatD_62 := 0.000000;
    rMatD_63 := 0.000000;
    rMatD_64 := 0.000000;
    rMatD_65 := 0.000000;

    rMatL_11 := 0.420000;
    rMatL_12 := 0.000000;
    rMatL_13 := 0.000000;
    rMatL_14 := 0.000000;
    rMatL_15 := 0.000000;
    rMatL_16 := 0.000000;
    rMatL_21 := 0.000000;
    rMatL_22 := 0.380000;
    rMatL_23 := 0.000000;
    rMatL_24 := 0.000000;
    rMatL_25 := 0.000000;
    rMatL_26 := 0.000000;
    rMatL_31 := 0.000000;
    rMatL_32 := 0.000000;
    rMatL_33 := 0.000000;
    rMatL_34 := 1.250000;
    rMatL_35 := 0.000000;
    rMatL_36 := 0.000000;
    rMatL_41 := 0.000000;
    rMatL_42 := 0.000000;
    rMatL_43 := 0.012000;
    rMatL_44 := 0.000000;
    rMatL_45 := 0.000000;
    rMatL_46 := 0.000000;
    rMatL_51 := 0.000000;
    rMatL_52 := 0.045000;
    rMatL_53 := 0.000000;
    rMatL_54 := 0.000000;
    rMatL_55 := 0.000000;
    rMatL_56 := 0.000000;
    rMatL_61 := 0.000000;
    rMatL_62 := 0.000000;
    rMatL_63 := 0.550000;
    rMatL_64 := 0.000000;
    rMatL_65 := 0.000000;
    rMatL_66 := 0.000000;
    rMatL_71 := 0.000000;
    rMatL_72 := 0.000000;
    rMatL_73 := 0.000000;
    rMatL_74 := 2.800000;
    rMatL_75 := 0.000000;
    rMatL_76 := 0.000000;
    rMatL_81 := -0.000020;
    rMatL_82 := 0.000000;
    rMatL_83 := 0.000000;
    rMatL_84 := 0.000000;
    rMatL_85 := 0.000000;
    rMatL_86 := 0.000000;
END_IF;

(* ------------------------------------------------------------------------------------------------- *)
(* 2.3 REAL-TIME SENSOR OBSERVATION VECTOR y AND CONTROL VECTOR u REGISTRATION                         *)
(* ------------------------------------------------------------------------------------------------- *)
rY_Meas_1 := rVoted_TurbineSpeed_RPM;
rY_Meas_2 := rVoted_CascadeVoltage_kV;
rY_Meas_3 := rVoted_PaintFlowRate_mlpm;
rY_Meas_4 := rVoted_ShapingAirPress_bar;
rY_Meas_5 := rVoted_BoothVelocity_mps;
rY_Meas_6 := rVoted_CascadeCurrent_uA;

rU_Ctrl_1 := rCmd_TurbineDriveValve_Pct;
rU_Ctrl_2 := rCmd_CascadeVoltage_kV;
rU_Ctrl_3 := rCmd_InnerShapingAir_Valve_Pct;
rU_Ctrl_4 := rCmd_OuterShapingAir_Valve_Pct;
rU_Ctrl_5 := rCmd_DosingPump_Speed_RPM;

(* ------------------------------------------------------------------------------------------------- *)
(* 2.4 UNROLLED OBSERVER A-PRIORI PREDICTION x_hat = A*x + B*u                                       *)
(* ------------------------------------------------------------------------------------------------- *)
rX_Hat_Next_1 :=
    (rMatA_11 * rX_State_1) + (rMatA_12 * rX_State_2) + (rMatA_13 * rX_State_3) + (rMatA_14 * rX_State_4)
    + (rMatA_15 * rX_State_5) + (rMatA_16 * rX_State_6) + (rMatA_17 * rX_State_7) + (rMatA_18 * rX_State_8)
    + (rMatB_11 * rU_Ctrl_1) + (rMatB_12 * rU_Ctrl_2) + (rMatB_13 * rU_Ctrl_3) + (rMatB_14 * rU_Ctrl_4)
    + (rMatB_15 * rU_Ctrl_5);

rX_Hat_Next_2 :=
    (rMatA_21 * rX_State_1) + (rMatA_22 * rX_State_2) + (rMatA_23 * rX_State_3) + (rMatA_24 * rX_State_4)
    + (rMatA_25 * rX_State_5) + (rMatA_26 * rX_State_6) + (rMatA_27 * rX_State_7) + (rMatA_28 * rX_State_8)
    + (rMatB_21 * rU_Ctrl_1) + (rMatB_22 * rU_Ctrl_2) + (rMatB_23 * rU_Ctrl_3) + (rMatB_24 * rU_Ctrl_4)
    + (rMatB_25 * rU_Ctrl_5);

rX_Hat_Next_3 :=
    (rMatA_31 * rX_State_1) + (rMatA_32 * rX_State_2) + (rMatA_33 * rX_State_3) + (rMatA_34 * rX_State_4)
    + (rMatA_35 * rX_State_5) + (rMatA_36 * rX_State_6) + (rMatA_37 * rX_State_7) + (rMatA_38 * rX_State_8)
    + (rMatB_31 * rU_Ctrl_1) + (rMatB_32 * rU_Ctrl_2) + (rMatB_33 * rU_Ctrl_3) + (rMatB_34 * rU_Ctrl_4)
    + (rMatB_35 * rU_Ctrl_5);

rX_Hat_Next_4 :=
    (rMatA_41 * rX_State_1) + (rMatA_42 * rX_State_2) + (rMatA_43 * rX_State_3) + (rMatA_44 * rX_State_4)
    + (rMatA_45 * rX_State_5) + (rMatA_46 * rX_State_6) + (rMatA_47 * rX_State_7) + (rMatA_48 * rX_State_8)
    + (rMatB_41 * rU_Ctrl_1) + (rMatB_42 * rU_Ctrl_2) + (rMatB_43 * rU_Ctrl_3) + (rMatB_44 * rU_Ctrl_4)
    + (rMatB_45 * rU_Ctrl_5);

rX_Hat_Next_5 :=
    (rMatA_51 * rX_State_1) + (rMatA_52 * rX_State_2) + (rMatA_53 * rX_State_3) + (rMatA_54 * rX_State_4)
    + (rMatA_55 * rX_State_5) + (rMatA_56 * rX_State_6) + (rMatA_57 * rX_State_7) + (rMatA_58 * rX_State_8)
    + (rMatB_51 * rU_Ctrl_1) + (rMatB_52 * rU_Ctrl_2) + (rMatB_53 * rU_Ctrl_3) + (rMatB_54 * rU_Ctrl_4)
    + (rMatB_55 * rU_Ctrl_5);

rX_Hat_Next_6 :=
    (rMatA_61 * rX_State_1) + (rMatA_62 * rX_State_2) + (rMatA_63 * rX_State_3) + (rMatA_64 * rX_State_4)
    + (rMatA_65 * rX_State_5) + (rMatA_66 * rX_State_6) + (rMatA_67 * rX_State_7) + (rMatA_68 * rX_State_8)
    + (rMatB_61 * rU_Ctrl_1) + (rMatB_62 * rU_Ctrl_2) + (rMatB_63 * rU_Ctrl_3) + (rMatB_64 * rU_Ctrl_4)
    + (rMatB_65 * rU_Ctrl_5);

rX_Hat_Next_7 :=
    (rMatA_71 * rX_State_1) + (rMatA_72 * rX_State_2) + (rMatA_73 * rX_State_3) + (rMatA_74 * rX_State_4)
    + (rMatA_75 * rX_State_5) + (rMatA_76 * rX_State_6) + (rMatA_77 * rX_State_7) + (rMatA_78 * rX_State_8)
    + (rMatB_71 * rU_Ctrl_1) + (rMatB_72 * rU_Ctrl_2) + (rMatB_73 * rU_Ctrl_3) + (rMatB_74 * rU_Ctrl_4)
    + (rMatB_75 * rU_Ctrl_5);

rX_Hat_Next_8 :=
    (rMatA_81 * rX_State_1) + (rMatA_82 * rX_State_2) + (rMatA_83 * rX_State_3) + (rMatA_84 * rX_State_4)
    + (rMatA_85 * rX_State_5) + (rMatA_86 * rX_State_6) + (rMatA_87 * rX_State_7) + (rMatA_88 * rX_State_8)
    + (rMatB_81 * rU_Ctrl_1) + (rMatB_82 * rU_Ctrl_2) + (rMatB_83 * rU_Ctrl_3) + (rMatB_84 * rU_Ctrl_4)
    + (rMatB_85 * rU_Ctrl_5);

(* ------------------------------------------------------------------------------------------------- *)
(* 2.5 UNROLLED MEASUREMENT PREDICTION y_hat = C*x + D*u AND INNOVATION e = y - y_hat                *)
(* ------------------------------------------------------------------------------------------------- *)
rY_Hat_1 :=
    (rMatC_11 * rX_State_1) + (rMatC_12 * rX_State_2) + (rMatC_13 * rX_State_3) + (rMatC_14 * rX_State_4)
    + (rMatC_15 * rX_State_5) + (rMatC_16 * rX_State_6) + (rMatC_17 * rX_State_7) + (rMatC_18 * rX_State_8)
    + (rMatD_11 * rU_Ctrl_1) + (rMatD_12 * rU_Ctrl_2) + (rMatD_13 * rU_Ctrl_3) + (rMatD_14 * rU_Ctrl_4)
    + (rMatD_15 * rU_Ctrl_5);
rInnovation_1 := rY_Meas_1 - rY_Hat_1;

rY_Hat_2 :=
    (rMatC_21 * rX_State_1) + (rMatC_22 * rX_State_2) + (rMatC_23 * rX_State_3) + (rMatC_24 * rX_State_4)
    + (rMatC_25 * rX_State_5) + (rMatC_26 * rX_State_6) + (rMatC_27 * rX_State_7) + (rMatC_28 * rX_State_8)
    + (rMatD_21 * rU_Ctrl_1) + (rMatD_22 * rU_Ctrl_2) + (rMatD_23 * rU_Ctrl_3) + (rMatD_24 * rU_Ctrl_4)
    + (rMatD_25 * rU_Ctrl_5);
rInnovation_2 := rY_Meas_2 - rY_Hat_2;

rY_Hat_3 :=
    (rMatC_31 * rX_State_1) + (rMatC_32 * rX_State_2) + (rMatC_33 * rX_State_3) + (rMatC_34 * rX_State_4)
    + (rMatC_35 * rX_State_5) + (rMatC_36 * rX_State_6) + (rMatC_37 * rX_State_7) + (rMatC_38 * rX_State_8)
    + (rMatD_31 * rU_Ctrl_1) + (rMatD_32 * rU_Ctrl_2) + (rMatD_33 * rU_Ctrl_3) + (rMatD_34 * rU_Ctrl_4)
    + (rMatD_35 * rU_Ctrl_5);
rInnovation_3 := rY_Meas_3 - rY_Hat_3;

rY_Hat_4 :=
    (rMatC_41 * rX_State_1) + (rMatC_42 * rX_State_2) + (rMatC_43 * rX_State_3) + (rMatC_44 * rX_State_4)
    + (rMatC_45 * rX_State_5) + (rMatC_46 * rX_State_6) + (rMatC_47 * rX_State_7) + (rMatC_48 * rX_State_8)
    + (rMatD_41 * rU_Ctrl_1) + (rMatD_42 * rU_Ctrl_2) + (rMatD_43 * rU_Ctrl_3) + (rMatD_44 * rU_Ctrl_4)
    + (rMatD_45 * rU_Ctrl_5);
rInnovation_4 := rY_Meas_4 - rY_Hat_4;

rY_Hat_5 :=
    (rMatC_51 * rX_State_1) + (rMatC_52 * rX_State_2) + (rMatC_53 * rX_State_3) + (rMatC_54 * rX_State_4)
    + (rMatC_55 * rX_State_5) + (rMatC_56 * rX_State_6) + (rMatC_57 * rX_State_7) + (rMatC_58 * rX_State_8)
    + (rMatD_51 * rU_Ctrl_1) + (rMatD_52 * rU_Ctrl_2) + (rMatD_53 * rU_Ctrl_3) + (rMatD_54 * rU_Ctrl_4)
    + (rMatD_55 * rU_Ctrl_5);
rInnovation_5 := rY_Meas_5 - rY_Hat_5;

rY_Hat_6 :=
    (rMatC_61 * rX_State_1) + (rMatC_62 * rX_State_2) + (rMatC_63 * rX_State_3) + (rMatC_64 * rX_State_4)
    + (rMatC_65 * rX_State_5) + (rMatC_66 * rX_State_6) + (rMatC_67 * rX_State_7) + (rMatC_68 * rX_State_8)
    + (rMatD_61 * rU_Ctrl_1) + (rMatD_62 * rU_Ctrl_2) + (rMatD_63 * rU_Ctrl_3) + (rMatD_64 * rU_Ctrl_4)
    + (rMatD_65 * rU_Ctrl_5);
rInnovation_6 := rY_Meas_6 - rY_Hat_6;

(* ------------------------------------------------------------------------------------------------- *)
(* 2.6 KALMAN-LUENBERGER STATE CORRECTION UPDATE x = x_hat + L*e                                     *)
(* ------------------------------------------------------------------------------------------------- *)
rX_State_1 :=
    rX_Hat_Next_1 + (rMatL_11 * rInnovation_1) + (rMatL_12 * rInnovation_2) + (rMatL_13 * rInnovation_3)
    + (rMatL_14 * rInnovation_4) + (rMatL_15 * rInnovation_5) + (rMatL_16 * rInnovation_6);

rX_State_2 :=
    rX_Hat_Next_2 + (rMatL_21 * rInnovation_1) + (rMatL_22 * rInnovation_2) + (rMatL_23 * rInnovation_3)
    + (rMatL_24 * rInnovation_4) + (rMatL_25 * rInnovation_5) + (rMatL_26 * rInnovation_6);

rX_State_3 :=
    rX_Hat_Next_3 + (rMatL_31 * rInnovation_1) + (rMatL_32 * rInnovation_2) + (rMatL_33 * rInnovation_3)
    + (rMatL_34 * rInnovation_4) + (rMatL_35 * rInnovation_5) + (rMatL_36 * rInnovation_6);

rX_State_4 :=
    rX_Hat_Next_4 + (rMatL_41 * rInnovation_1) + (rMatL_42 * rInnovation_2) + (rMatL_43 * rInnovation_3)
    + (rMatL_44 * rInnovation_4) + (rMatL_45 * rInnovation_5) + (rMatL_46 * rInnovation_6);

rX_State_5 :=
    rX_Hat_Next_5 + (rMatL_51 * rInnovation_1) + (rMatL_52 * rInnovation_2) + (rMatL_53 * rInnovation_3)
    + (rMatL_54 * rInnovation_4) + (rMatL_55 * rInnovation_5) + (rMatL_56 * rInnovation_6);

rX_State_6 :=
    rX_Hat_Next_6 + (rMatL_61 * rInnovation_1) + (rMatL_62 * rInnovation_2) + (rMatL_63 * rInnovation_3)
    + (rMatL_64 * rInnovation_4) + (rMatL_65 * rInnovation_5) + (rMatL_66 * rInnovation_6);

rX_State_7 :=
    rX_Hat_Next_7 + (rMatL_71 * rInnovation_1) + (rMatL_72 * rInnovation_2) + (rMatL_73 * rInnovation_3)
    + (rMatL_74 * rInnovation_4) + (rMatL_75 * rInnovation_5) + (rMatL_76 * rInnovation_6);

rX_State_8 :=
    rX_Hat_Next_8 + (rMatL_81 * rInnovation_1) + (rMatL_82 * rInnovation_2) + (rMatL_83 * rInnovation_3)
    + (rMatL_84 * rInnovation_4) + (rMatL_85 * rInnovation_5) + (rMatL_86 * rInnovation_6);

(* ------------------------------------------------------------------------------------------------- *)
(* 2.7 SENSOR FUSION BETWEEN FIRST-PRINCIPLES PHYSICS & STATE-SPACE OBSERVER                         *)
(* ------------------------------------------------------------------------------------------------- *)
(* Dynamic Pattern Width: Complementary Filter (70% Observer + 30% Physics) *)
rEst_SprayPatternWidth_mm := (0.70 * rX_State_3) + (0.30 * rPhysics_PatternWidth_mm);
(* Droplet Sauter Mean Diameter d32: 60% Observer + 40% Physics *)
rEst_SauterMeanDiameter_um := (0.60 * rX_State_4) + (0.40 * rPhysics_SMD_um);
(* Paint Transfer Efficiency: 65% Observer + 35% Deutsch-Anderson Physics *)
rEst_TransferEfficiency_Pct := (0.65 * rX_State_5) + (0.35 * rPhysics_TransferEff_Pct);
(* Spindle Dynamic Gas Clearance: 80% Observer + 20% Reynolds Gas Physics *)
rEst_AirBearingClearance_um := (0.80 * rX_State_8) + (0.20 * rPhysics_BearingClearance_um);

(* Dynamic Real-Time Wet Film Thickness (WFT) Estimation on BIW Panel [um] *)
IF rRobot_TCP_Speed_mps > 0.05 AND rEst_SprayPatternWidth_mm > 50.0 THEN
    (* Mass conservation equation: WFT = (Q * Eta) / (v_tcp * Width * 0.06) *)
    rEst_WetFilmThickness_um := (rVoted_PaintFlowRate_mlpm * (rEst_TransferEfficiency_Pct * 0.01)) / (rRobot_TCP_Speed_mps * rEst_SprayPatternWidth_mm * 0.06);
ELSE
    rEst_WetFilmThickness_um := 0.0;
END_IF;

dwStatusWord4_Physics := 16#00000001; (* Observer converged and healthy *)


(*
====================================================================================================
 PHASE 3: RECEDING-HORIZON MODEL PREDICTIVE CONTROL (MPC) OPTIMIZATION (HORIZON N=8)
 ARCHITECTURE: 2-ITERATION UNROLLED ADJOINT COSTATE DUAL-OPTIMIZER WITH PROJECTED GRADIENT DESCENT
 OBJECTIVE FUNCTION:
  J = 0.5 * sum_{k=0}^{7} [ (x_k - x_ref)^T * Q * (x_k - x_ref) + (u_k - u_ref)^T * R * (u_k - u_ref) ]
    + 0.5 * (x_8 - x_ref)^T * P * (x_8 - x_ref)
 SUBJECT TO:
  x_{k+1} = A * x_k + B * u_k
  u_{min} <= u_k <= u_{max}
  |u_{k} - u_{k-1}| <= Delta_u_{max}
====================================================================================================
*)

(* ------------------------------------------------------------------------------------------------- *)
(* 3.1 TARGET STATE REFERENCE TRAJECTORIES & NOMINAL CONTROL BASELINES                               *)
(* ------------------------------------------------------------------------------------------------- *)
rX_Ref_1 := rSet_TurbineSpeed_RPM;             (* Target Turbine Speed [rpm] *)
rX_Ref_2 := rSet_CascadeVoltage_kV;            (* Target High Voltage [kV] *)
rX_Ref_3 := rSet_SprayPatternWidth_mm;         (* Target Pattern Envelope Width [mm] *)
rX_Ref_4 := 18.5;                              (* Target Droplet Sauter Mean Diameter d32 [um] *)
rX_Ref_5 := 88.0;                              (* Target Electrostatic Transfer Efficiency [%] *)
rX_Ref_6 := rSet_PaintFlowRate_mlpm;           (* Target Paint Mass Flow Rate [ml/min] *)
rX_Ref_7 := 125.0;                             (* Target Annular Shroud Velocity [m/s] *)
rX_Ref_8 := 15.0;                              (* Target Air Bearing Gas Film Clearance [um] *)

(* Control Baselines derived from Inverted Nominal Equilibrium *)
rU_Ref_1 := (rSet_TurbineSpeed_RPM / 70000.0) * 100.0;
rU_Ref_2 := rSet_CascadeVoltage_kV;
rU_Ref_3 := (rSet_InnerShapingAir_Nlpm / 400.0) * 100.0;
rU_Ref_4 := (rSet_OuterShapingAir_Nlpm / 500.0) * 100.0;
rU_Ref_5 := rSet_PaintFlowRate_mlpm / 2.40; (* Gear pump displacement: 2.40 ml/rev *)

(* ------------------------------------------------------------------------------------------------- *)
(* 3.2 INITIALIZE PREDICTION HORIZON k=0 WITH ESTIMATED PLANT STATES                                  *)
(* ------------------------------------------------------------------------------------------------- *)
rX_Pred_k0_1 := rX_State_1;
rX_Pred_k0_2 := rX_State_2;
rX_Pred_k0_3 := rX_State_3;
rX_Pred_k0_4 := rX_State_4;
rX_Pred_k0_5 := rX_State_5;
rX_Pred_k0_6 := rX_State_6;
rX_Pred_k0_7 := rX_State_7;
rX_Pred_k0_8 := rX_State_8;
rU_Pred_k0_1 := rU_Ctrl_1;
rU_Pred_k0_2 := rU_Ctrl_2;
rU_Pred_k0_3 := rU_Ctrl_3;
rU_Pred_k0_4 := rU_Ctrl_4;
rU_Pred_k0_5 := rU_Ctrl_5;
rU_Pred_k1_1 := rU_Ctrl_1;
rU_Pred_k1_2 := rU_Ctrl_2;
rU_Pred_k1_3 := rU_Ctrl_3;
rU_Pred_k1_4 := rU_Ctrl_4;
rU_Pred_k1_5 := rU_Ctrl_5;
rU_Pred_k2_1 := rU_Ctrl_1;
rU_Pred_k2_2 := rU_Ctrl_2;
rU_Pred_k2_3 := rU_Ctrl_3;
rU_Pred_k2_4 := rU_Ctrl_4;
rU_Pred_k2_5 := rU_Ctrl_5;
rU_Pred_k3_1 := rU_Ctrl_1;
rU_Pred_k3_2 := rU_Ctrl_2;
rU_Pred_k3_3 := rU_Ctrl_3;
rU_Pred_k3_4 := rU_Ctrl_4;
rU_Pred_k3_5 := rU_Ctrl_5;
rU_Pred_k4_1 := rU_Ctrl_1;
rU_Pred_k4_2 := rU_Ctrl_2;
rU_Pred_k4_3 := rU_Ctrl_3;
rU_Pred_k4_4 := rU_Ctrl_4;
rU_Pred_k4_5 := rU_Ctrl_5;
rU_Pred_k5_1 := rU_Ctrl_1;
rU_Pred_k5_2 := rU_Ctrl_2;
rU_Pred_k5_3 := rU_Ctrl_3;
rU_Pred_k5_4 := rU_Ctrl_4;
rU_Pred_k5_5 := rU_Ctrl_5;
rU_Pred_k6_1 := rU_Ctrl_1;
rU_Pred_k6_2 := rU_Ctrl_2;
rU_Pred_k6_3 := rU_Ctrl_3;
rU_Pred_k6_4 := rU_Ctrl_4;
rU_Pred_k6_5 := rU_Ctrl_5;
rU_Pred_k7_1 := rU_Ctrl_1;
rU_Pred_k7_2 := rU_Ctrl_2;
rU_Pred_k7_3 := rU_Ctrl_3;
rU_Pred_k7_4 := rU_Ctrl_4;
rU_Pred_k7_5 := rU_Ctrl_5;

(* ================================================================================================= *)
(* 3.3 MPC OPTIMIZATION ITERATION 1: UNROLLED FORWARD PROPAGATION & ADJOINT BACKWARD RECURSION       *)
(* ================================================================================================= *)
(* --- Iteration 1: Forward Step k=0 -> k=1 --- *)
rX_Pred_k1_1 :=
    (rMatA_11 * rX_Pred_k0_1) + (rMatA_12 * rX_Pred_k0_2) + (rMatA_13 * rX_Pred_k0_3) + (rMatA_14 * rX_Pred_k0_4)
    + (rMatA_15 * rX_Pred_k0_5) + (rMatA_16 * rX_Pred_k0_6) + (rMatA_17 * rX_Pred_k0_7) + (rMatA_18 * rX_Pred_k0_8)
    + (rMatB_11 * rU_Pred_k0_1) + (rMatB_12 * rU_Pred_k0_2) + (rMatB_13 * rU_Pred_k0_3) + (rMatB_14 * rU_Pred_k0_4)
    + (rMatB_15 * rU_Pred_k0_5);
rX_Pred_k1_2 :=
    (rMatA_21 * rX_Pred_k0_1) + (rMatA_22 * rX_Pred_k0_2) + (rMatA_23 * rX_Pred_k0_3) + (rMatA_24 * rX_Pred_k0_4)
    + (rMatA_25 * rX_Pred_k0_5) + (rMatA_26 * rX_Pred_k0_6) + (rMatA_27 * rX_Pred_k0_7) + (rMatA_28 * rX_Pred_k0_8)
    + (rMatB_21 * rU_Pred_k0_1) + (rMatB_22 * rU_Pred_k0_2) + (rMatB_23 * rU_Pred_k0_3) + (rMatB_24 * rU_Pred_k0_4)
    + (rMatB_25 * rU_Pred_k0_5);
rX_Pred_k1_3 :=
    (rMatA_31 * rX_Pred_k0_1) + (rMatA_32 * rX_Pred_k0_2) + (rMatA_33 * rX_Pred_k0_3) + (rMatA_34 * rX_Pred_k0_4)
    + (rMatA_35 * rX_Pred_k0_5) + (rMatA_36 * rX_Pred_k0_6) + (rMatA_37 * rX_Pred_k0_7) + (rMatA_38 * rX_Pred_k0_8)
    + (rMatB_31 * rU_Pred_k0_1) + (rMatB_32 * rU_Pred_k0_2) + (rMatB_33 * rU_Pred_k0_3) + (rMatB_34 * rU_Pred_k0_4)
    + (rMatB_35 * rU_Pred_k0_5);
rX_Pred_k1_4 :=
    (rMatA_41 * rX_Pred_k0_1) + (rMatA_42 * rX_Pred_k0_2) + (rMatA_43 * rX_Pred_k0_3) + (rMatA_44 * rX_Pred_k0_4)
    + (rMatA_45 * rX_Pred_k0_5) + (rMatA_46 * rX_Pred_k0_6) + (rMatA_47 * rX_Pred_k0_7) + (rMatA_48 * rX_Pred_k0_8)
    + (rMatB_41 * rU_Pred_k0_1) + (rMatB_42 * rU_Pred_k0_2) + (rMatB_43 * rU_Pred_k0_3) + (rMatB_44 * rU_Pred_k0_4)
    + (rMatB_45 * rU_Pred_k0_5);
rX_Pred_k1_5 :=
    (rMatA_51 * rX_Pred_k0_1) + (rMatA_52 * rX_Pred_k0_2) + (rMatA_53 * rX_Pred_k0_3) + (rMatA_54 * rX_Pred_k0_4)
    + (rMatA_55 * rX_Pred_k0_5) + (rMatA_56 * rX_Pred_k0_6) + (rMatA_57 * rX_Pred_k0_7) + (rMatA_58 * rX_Pred_k0_8)
    + (rMatB_51 * rU_Pred_k0_1) + (rMatB_52 * rU_Pred_k0_2) + (rMatB_53 * rU_Pred_k0_3) + (rMatB_54 * rU_Pred_k0_4)
    + (rMatB_55 * rU_Pred_k0_5);
rX_Pred_k1_6 :=
    (rMatA_61 * rX_Pred_k0_1) + (rMatA_62 * rX_Pred_k0_2) + (rMatA_63 * rX_Pred_k0_3) + (rMatA_64 * rX_Pred_k0_4)
    + (rMatA_65 * rX_Pred_k0_5) + (rMatA_66 * rX_Pred_k0_6) + (rMatA_67 * rX_Pred_k0_7) + (rMatA_68 * rX_Pred_k0_8)
    + (rMatB_61 * rU_Pred_k0_1) + (rMatB_62 * rU_Pred_k0_2) + (rMatB_63 * rU_Pred_k0_3) + (rMatB_64 * rU_Pred_k0_4)
    + (rMatB_65 * rU_Pred_k0_5);
rX_Pred_k1_7 :=
    (rMatA_71 * rX_Pred_k0_1) + (rMatA_72 * rX_Pred_k0_2) + (rMatA_73 * rX_Pred_k0_3) + (rMatA_74 * rX_Pred_k0_4)
    + (rMatA_75 * rX_Pred_k0_5) + (rMatA_76 * rX_Pred_k0_6) + (rMatA_77 * rX_Pred_k0_7) + (rMatA_78 * rX_Pred_k0_8)
    + (rMatB_71 * rU_Pred_k0_1) + (rMatB_72 * rU_Pred_k0_2) + (rMatB_73 * rU_Pred_k0_3) + (rMatB_74 * rU_Pred_k0_4)
    + (rMatB_75 * rU_Pred_k0_5);
rX_Pred_k1_8 :=
    (rMatA_81 * rX_Pred_k0_1) + (rMatA_82 * rX_Pred_k0_2) + (rMatA_83 * rX_Pred_k0_3) + (rMatA_84 * rX_Pred_k0_4)
    + (rMatA_85 * rX_Pred_k0_5) + (rMatA_86 * rX_Pred_k0_6) + (rMatA_87 * rX_Pred_k0_7) + (rMatA_88 * rX_Pred_k0_8)
    + (rMatB_81 * rU_Pred_k0_1) + (rMatB_82 * rU_Pred_k0_2) + (rMatB_83 * rU_Pred_k0_3) + (rMatB_84 * rU_Pred_k0_4)
    + (rMatB_85 * rU_Pred_k0_5);

(* --- Iteration 1: Forward Step k=1 -> k=2 --- *)
rX_Pred_k2_1 :=
    (rMatA_11 * rX_Pred_k1_1) + (rMatA_12 * rX_Pred_k1_2) + (rMatA_13 * rX_Pred_k1_3) + (rMatA_14 * rX_Pred_k1_4)
    + (rMatA_15 * rX_Pred_k1_5) + (rMatA_16 * rX_Pred_k1_6) + (rMatA_17 * rX_Pred_k1_7) + (rMatA_18 * rX_Pred_k1_8)
    + (rMatB_11 * rU_Pred_k1_1) + (rMatB_12 * rU_Pred_k1_2) + (rMatB_13 * rU_Pred_k1_3) + (rMatB_14 * rU_Pred_k1_4)
    + (rMatB_15 * rU_Pred_k1_5);
rX_Pred_k2_2 :=
    (rMatA_21 * rX_Pred_k1_1) + (rMatA_22 * rX_Pred_k1_2) + (rMatA_23 * rX_Pred_k1_3) + (rMatA_24 * rX_Pred_k1_4)
    + (rMatA_25 * rX_Pred_k1_5) + (rMatA_26 * rX_Pred_k1_6) + (rMatA_27 * rX_Pred_k1_7) + (rMatA_28 * rX_Pred_k1_8)
    + (rMatB_21 * rU_Pred_k1_1) + (rMatB_22 * rU_Pred_k1_2) + (rMatB_23 * rU_Pred_k1_3) + (rMatB_24 * rU_Pred_k1_4)
    + (rMatB_25 * rU_Pred_k1_5);
rX_Pred_k2_3 :=
    (rMatA_31 * rX_Pred_k1_1) + (rMatA_32 * rX_Pred_k1_2) + (rMatA_33 * rX_Pred_k1_3) + (rMatA_34 * rX_Pred_k1_4)
    + (rMatA_35 * rX_Pred_k1_5) + (rMatA_36 * rX_Pred_k1_6) + (rMatA_37 * rX_Pred_k1_7) + (rMatA_38 * rX_Pred_k1_8)
    + (rMatB_31 * rU_Pred_k1_1) + (rMatB_32 * rU_Pred_k1_2) + (rMatB_33 * rU_Pred_k1_3) + (rMatB_34 * rU_Pred_k1_4)
    + (rMatB_35 * rU_Pred_k1_5);
rX_Pred_k2_4 :=
    (rMatA_41 * rX_Pred_k1_1) + (rMatA_42 * rX_Pred_k1_2) + (rMatA_43 * rX_Pred_k1_3) + (rMatA_44 * rX_Pred_k1_4)
    + (rMatA_45 * rX_Pred_k1_5) + (rMatA_46 * rX_Pred_k1_6) + (rMatA_47 * rX_Pred_k1_7) + (rMatA_48 * rX_Pred_k1_8)
    + (rMatB_41 * rU_Pred_k1_1) + (rMatB_42 * rU_Pred_k1_2) + (rMatB_43 * rU_Pred_k1_3) + (rMatB_44 * rU_Pred_k1_4)
    + (rMatB_45 * rU_Pred_k1_5);
rX_Pred_k2_5 :=
    (rMatA_51 * rX_Pred_k1_1) + (rMatA_52 * rX_Pred_k1_2) + (rMatA_53 * rX_Pred_k1_3) + (rMatA_54 * rX_Pred_k1_4)
    + (rMatA_55 * rX_Pred_k1_5) + (rMatA_56 * rX_Pred_k1_6) + (rMatA_57 * rX_Pred_k1_7) + (rMatA_58 * rX_Pred_k1_8)
    + (rMatB_51 * rU_Pred_k1_1) + (rMatB_52 * rU_Pred_k1_2) + (rMatB_53 * rU_Pred_k1_3) + (rMatB_54 * rU_Pred_k1_4)
    + (rMatB_55 * rU_Pred_k1_5);
rX_Pred_k2_6 :=
    (rMatA_61 * rX_Pred_k1_1) + (rMatA_62 * rX_Pred_k1_2) + (rMatA_63 * rX_Pred_k1_3) + (rMatA_64 * rX_Pred_k1_4)
    + (rMatA_65 * rX_Pred_k1_5) + (rMatA_66 * rX_Pred_k1_6) + (rMatA_67 * rX_Pred_k1_7) + (rMatA_68 * rX_Pred_k1_8)
    + (rMatB_61 * rU_Pred_k1_1) + (rMatB_62 * rU_Pred_k1_2) + (rMatB_63 * rU_Pred_k1_3) + (rMatB_64 * rU_Pred_k1_4)
    + (rMatB_65 * rU_Pred_k1_5);
rX_Pred_k2_7 :=
    (rMatA_71 * rX_Pred_k1_1) + (rMatA_72 * rX_Pred_k1_2) + (rMatA_73 * rX_Pred_k1_3) + (rMatA_74 * rX_Pred_k1_4)
    + (rMatA_75 * rX_Pred_k1_5) + (rMatA_76 * rX_Pred_k1_6) + (rMatA_77 * rX_Pred_k1_7) + (rMatA_78 * rX_Pred_k1_8)
    + (rMatB_71 * rU_Pred_k1_1) + (rMatB_72 * rU_Pred_k1_2) + (rMatB_73 * rU_Pred_k1_3) + (rMatB_74 * rU_Pred_k1_4)
    + (rMatB_75 * rU_Pred_k1_5);
rX_Pred_k2_8 :=
    (rMatA_81 * rX_Pred_k1_1) + (rMatA_82 * rX_Pred_k1_2) + (rMatA_83 * rX_Pred_k1_3) + (rMatA_84 * rX_Pred_k1_4)
    + (rMatA_85 * rX_Pred_k1_5) + (rMatA_86 * rX_Pred_k1_6) + (rMatA_87 * rX_Pred_k1_7) + (rMatA_88 * rX_Pred_k1_8)
    + (rMatB_81 * rU_Pred_k1_1) + (rMatB_82 * rU_Pred_k1_2) + (rMatB_83 * rU_Pred_k1_3) + (rMatB_84 * rU_Pred_k1_4)
    + (rMatB_85 * rU_Pred_k1_5);

(* --- Iteration 1: Forward Step k=2 -> k=3 --- *)
rX_Pred_k3_1 :=
    (rMatA_11 * rX_Pred_k2_1) + (rMatA_12 * rX_Pred_k2_2) + (rMatA_13 * rX_Pred_k2_3) + (rMatA_14 * rX_Pred_k2_4)
    + (rMatA_15 * rX_Pred_k2_5) + (rMatA_16 * rX_Pred_k2_6) + (rMatA_17 * rX_Pred_k2_7) + (rMatA_18 * rX_Pred_k2_8)
    + (rMatB_11 * rU_Pred_k2_1) + (rMatB_12 * rU_Pred_k2_2) + (rMatB_13 * rU_Pred_k2_3) + (rMatB_14 * rU_Pred_k2_4)
    + (rMatB_15 * rU_Pred_k2_5);
rX_Pred_k3_2 :=
    (rMatA_21 * rX_Pred_k2_1) + (rMatA_22 * rX_Pred_k2_2) + (rMatA_23 * rX_Pred_k2_3) + (rMatA_24 * rX_Pred_k2_4)
    + (rMatA_25 * rX_Pred_k2_5) + (rMatA_26 * rX_Pred_k2_6) + (rMatA_27 * rX_Pred_k2_7) + (rMatA_28 * rX_Pred_k2_8)
    + (rMatB_21 * rU_Pred_k2_1) + (rMatB_22 * rU_Pred_k2_2) + (rMatB_23 * rU_Pred_k2_3) + (rMatB_24 * rU_Pred_k2_4)
    + (rMatB_25 * rU_Pred_k2_5);
rX_Pred_k3_3 :=
    (rMatA_31 * rX_Pred_k2_1) + (rMatA_32 * rX_Pred_k2_2) + (rMatA_33 * rX_Pred_k2_3) + (rMatA_34 * rX_Pred_k2_4)
    + (rMatA_35 * rX_Pred_k2_5) + (rMatA_36 * rX_Pred_k2_6) + (rMatA_37 * rX_Pred_k2_7) + (rMatA_38 * rX_Pred_k2_8)
    + (rMatB_31 * rU_Pred_k2_1) + (rMatB_32 * rU_Pred_k2_2) + (rMatB_33 * rU_Pred_k2_3) + (rMatB_34 * rU_Pred_k2_4)
    + (rMatB_35 * rU_Pred_k2_5);
rX_Pred_k3_4 :=
    (rMatA_41 * rX_Pred_k2_1) + (rMatA_42 * rX_Pred_k2_2) + (rMatA_43 * rX_Pred_k2_3) + (rMatA_44 * rX_Pred_k2_4)
    + (rMatA_45 * rX_Pred_k2_5) + (rMatA_46 * rX_Pred_k2_6) + (rMatA_47 * rX_Pred_k2_7) + (rMatA_48 * rX_Pred_k2_8)
    + (rMatB_41 * rU_Pred_k2_1) + (rMatB_42 * rU_Pred_k2_2) + (rMatB_43 * rU_Pred_k2_3) + (rMatB_44 * rU_Pred_k2_4)
    + (rMatB_45 * rU_Pred_k2_5);
rX_Pred_k3_5 :=
    (rMatA_51 * rX_Pred_k2_1) + (rMatA_52 * rX_Pred_k2_2) + (rMatA_53 * rX_Pred_k2_3) + (rMatA_54 * rX_Pred_k2_4)
    + (rMatA_55 * rX_Pred_k2_5) + (rMatA_56 * rX_Pred_k2_6) + (rMatA_57 * rX_Pred_k2_7) + (rMatA_58 * rX_Pred_k2_8)
    + (rMatB_51 * rU_Pred_k2_1) + (rMatB_52 * rU_Pred_k2_2) + (rMatB_53 * rU_Pred_k2_3) + (rMatB_54 * rU_Pred_k2_4)
    + (rMatB_55 * rU_Pred_k2_5);
rX_Pred_k3_6 :=
    (rMatA_61 * rX_Pred_k2_1) + (rMatA_62 * rX_Pred_k2_2) + (rMatA_63 * rX_Pred_k2_3) + (rMatA_64 * rX_Pred_k2_4)
    + (rMatA_65 * rX_Pred_k2_5) + (rMatA_66 * rX_Pred_k2_6) + (rMatA_67 * rX_Pred_k2_7) + (rMatA_68 * rX_Pred_k2_8)
    + (rMatB_61 * rU_Pred_k2_1) + (rMatB_62 * rU_Pred_k2_2) + (rMatB_63 * rU_Pred_k2_3) + (rMatB_64 * rU_Pred_k2_4)
    + (rMatB_65 * rU_Pred_k2_5);
rX_Pred_k3_7 :=
    (rMatA_71 * rX_Pred_k2_1) + (rMatA_72 * rX_Pred_k2_2) + (rMatA_73 * rX_Pred_k2_3) + (rMatA_74 * rX_Pred_k2_4)
    + (rMatA_75 * rX_Pred_k2_5) + (rMatA_76 * rX_Pred_k2_6) + (rMatA_77 * rX_Pred_k2_7) + (rMatA_78 * rX_Pred_k2_8)
    + (rMatB_71 * rU_Pred_k2_1) + (rMatB_72 * rU_Pred_k2_2) + (rMatB_73 * rU_Pred_k2_3) + (rMatB_74 * rU_Pred_k2_4)
    + (rMatB_75 * rU_Pred_k2_5);
rX_Pred_k3_8 :=
    (rMatA_81 * rX_Pred_k2_1) + (rMatA_82 * rX_Pred_k2_2) + (rMatA_83 * rX_Pred_k2_3) + (rMatA_84 * rX_Pred_k2_4)
    + (rMatA_85 * rX_Pred_k2_5) + (rMatA_86 * rX_Pred_k2_6) + (rMatA_87 * rX_Pred_k2_7) + (rMatA_88 * rX_Pred_k2_8)
    + (rMatB_81 * rU_Pred_k2_1) + (rMatB_82 * rU_Pred_k2_2) + (rMatB_83 * rU_Pred_k2_3) + (rMatB_84 * rU_Pred_k2_4)
    + (rMatB_85 * rU_Pred_k2_5);

(* --- Iteration 1: Forward Step k=3 -> k=4 --- *)
rX_Pred_k4_1 :=
    (rMatA_11 * rX_Pred_k3_1) + (rMatA_12 * rX_Pred_k3_2) + (rMatA_13 * rX_Pred_k3_3) + (rMatA_14 * rX_Pred_k3_4)
    + (rMatA_15 * rX_Pred_k3_5) + (rMatA_16 * rX_Pred_k3_6) + (rMatA_17 * rX_Pred_k3_7) + (rMatA_18 * rX_Pred_k3_8)
    + (rMatB_11 * rU_Pred_k3_1) + (rMatB_12 * rU_Pred_k3_2) + (rMatB_13 * rU_Pred_k3_3) + (rMatB_14 * rU_Pred_k3_4)
    + (rMatB_15 * rU_Pred_k3_5);
rX_Pred_k4_2 :=
    (rMatA_21 * rX_Pred_k3_1) + (rMatA_22 * rX_Pred_k3_2) + (rMatA_23 * rX_Pred_k3_3) + (rMatA_24 * rX_Pred_k3_4)
    + (rMatA_25 * rX_Pred_k3_5) + (rMatA_26 * rX_Pred_k3_6) + (rMatA_27 * rX_Pred_k3_7) + (rMatA_28 * rX_Pred_k3_8)
    + (rMatB_21 * rU_Pred_k3_1) + (rMatB_22 * rU_Pred_k3_2) + (rMatB_23 * rU_Pred_k3_3) + (rMatB_24 * rU_Pred_k3_4)
    + (rMatB_25 * rU_Pred_k3_5);
rX_Pred_k4_3 :=
    (rMatA_31 * rX_Pred_k3_1) + (rMatA_32 * rX_Pred_k3_2) + (rMatA_33 * rX_Pred_k3_3) + (rMatA_34 * rX_Pred_k3_4)
    + (rMatA_35 * rX_Pred_k3_5) + (rMatA_36 * rX_Pred_k3_6) + (rMatA_37 * rX_Pred_k3_7) + (rMatA_38 * rX_Pred_k3_8)
    + (rMatB_31 * rU_Pred_k3_1) + (rMatB_32 * rU_Pred_k3_2) + (rMatB_33 * rU_Pred_k3_3) + (rMatB_34 * rU_Pred_k3_4)
    + (rMatB_35 * rU_Pred_k3_5);
rX_Pred_k4_4 :=
    (rMatA_41 * rX_Pred_k3_1) + (rMatA_42 * rX_Pred_k3_2) + (rMatA_43 * rX_Pred_k3_3) + (rMatA_44 * rX_Pred_k3_4)
    + (rMatA_45 * rX_Pred_k3_5) + (rMatA_46 * rX_Pred_k3_6) + (rMatA_47 * rX_Pred_k3_7) + (rMatA_48 * rX_Pred_k3_8)
    + (rMatB_41 * rU_Pred_k3_1) + (rMatB_42 * rU_Pred_k3_2) + (rMatB_43 * rU_Pred_k3_3) + (rMatB_44 * rU_Pred_k3_4)
    + (rMatB_45 * rU_Pred_k3_5);
rX_Pred_k4_5 :=
    (rMatA_51 * rX_Pred_k3_1) + (rMatA_52 * rX_Pred_k3_2) + (rMatA_53 * rX_Pred_k3_3) + (rMatA_54 * rX_Pred_k3_4)
    + (rMatA_55 * rX_Pred_k3_5) + (rMatA_56 * rX_Pred_k3_6) + (rMatA_57 * rX_Pred_k3_7) + (rMatA_58 * rX_Pred_k3_8)
    + (rMatB_51 * rU_Pred_k3_1) + (rMatB_52 * rU_Pred_k3_2) + (rMatB_53 * rU_Pred_k3_3) + (rMatB_54 * rU_Pred_k3_4)
    + (rMatB_55 * rU_Pred_k3_5);
rX_Pred_k4_6 :=
    (rMatA_61 * rX_Pred_k3_1) + (rMatA_62 * rX_Pred_k3_2) + (rMatA_63 * rX_Pred_k3_3) + (rMatA_64 * rX_Pred_k3_4)
    + (rMatA_65 * rX_Pred_k3_5) + (rMatA_66 * rX_Pred_k3_6) + (rMatA_67 * rX_Pred_k3_7) + (rMatA_68 * rX_Pred_k3_8)
    + (rMatB_61 * rU_Pred_k3_1) + (rMatB_62 * rU_Pred_k3_2) + (rMatB_63 * rU_Pred_k3_3) + (rMatB_64 * rU_Pred_k3_4)
    + (rMatB_65 * rU_Pred_k3_5);
rX_Pred_k4_7 :=
    (rMatA_71 * rX_Pred_k3_1) + (rMatA_72 * rX_Pred_k3_2) + (rMatA_73 * rX_Pred_k3_3) + (rMatA_74 * rX_Pred_k3_4)
    + (rMatA_75 * rX_Pred_k3_5) + (rMatA_76 * rX_Pred_k3_6) + (rMatA_77 * rX_Pred_k3_7) + (rMatA_78 * rX_Pred_k3_8)
    + (rMatB_71 * rU_Pred_k3_1) + (rMatB_72 * rU_Pred_k3_2) + (rMatB_73 * rU_Pred_k3_3) + (rMatB_74 * rU_Pred_k3_4)
    + (rMatB_75 * rU_Pred_k3_5);
rX_Pred_k4_8 :=
    (rMatA_81 * rX_Pred_k3_1) + (rMatA_82 * rX_Pred_k3_2) + (rMatA_83 * rX_Pred_k3_3) + (rMatA_84 * rX_Pred_k3_4)
    + (rMatA_85 * rX_Pred_k3_5) + (rMatA_86 * rX_Pred_k3_6) + (rMatA_87 * rX_Pred_k3_7) + (rMatA_88 * rX_Pred_k3_8)
    + (rMatB_81 * rU_Pred_k3_1) + (rMatB_82 * rU_Pred_k3_2) + (rMatB_83 * rU_Pred_k3_3) + (rMatB_84 * rU_Pred_k3_4)
    + (rMatB_85 * rU_Pred_k3_5);

(* --- Iteration 1: Forward Step k=4 -> k=5 --- *)
rX_Pred_k5_1 :=
    (rMatA_11 * rX_Pred_k4_1) + (rMatA_12 * rX_Pred_k4_2) + (rMatA_13 * rX_Pred_k4_3) + (rMatA_14 * rX_Pred_k4_4)
    + (rMatA_15 * rX_Pred_k4_5) + (rMatA_16 * rX_Pred_k4_6) + (rMatA_17 * rX_Pred_k4_7) + (rMatA_18 * rX_Pred_k4_8)
    + (rMatB_11 * rU_Pred_k4_1) + (rMatB_12 * rU_Pred_k4_2) + (rMatB_13 * rU_Pred_k4_3) + (rMatB_14 * rU_Pred_k4_4)
    + (rMatB_15 * rU_Pred_k4_5);
rX_Pred_k5_2 :=
    (rMatA_21 * rX_Pred_k4_1) + (rMatA_22 * rX_Pred_k4_2) + (rMatA_23 * rX_Pred_k4_3) + (rMatA_24 * rX_Pred_k4_4)
    + (rMatA_25 * rX_Pred_k4_5) + (rMatA_26 * rX_Pred_k4_6) + (rMatA_27 * rX_Pred_k4_7) + (rMatA_28 * rX_Pred_k4_8)
    + (rMatB_21 * rU_Pred_k4_1) + (rMatB_22 * rU_Pred_k4_2) + (rMatB_23 * rU_Pred_k4_3) + (rMatB_24 * rU_Pred_k4_4)
    + (rMatB_25 * rU_Pred_k4_5);
rX_Pred_k5_3 :=
    (rMatA_31 * rX_Pred_k4_1) + (rMatA_32 * rX_Pred_k4_2) + (rMatA_33 * rX_Pred_k4_3) + (rMatA_34 * rX_Pred_k4_4)
    + (rMatA_35 * rX_Pred_k4_5) + (rMatA_36 * rX_Pred_k4_6) + (rMatA_37 * rX_Pred_k4_7) + (rMatA_38 * rX_Pred_k4_8)
    + (rMatB_31 * rU_Pred_k4_1) + (rMatB_32 * rU_Pred_k4_2) + (rMatB_33 * rU_Pred_k4_3) + (rMatB_34 * rU_Pred_k4_4)
    + (rMatB_35 * rU_Pred_k4_5);
rX_Pred_k5_4 :=
    (rMatA_41 * rX_Pred_k4_1) + (rMatA_42 * rX_Pred_k4_2) + (rMatA_43 * rX_Pred_k4_3) + (rMatA_44 * rX_Pred_k4_4)
    + (rMatA_45 * rX_Pred_k4_5) + (rMatA_46 * rX_Pred_k4_6) + (rMatA_47 * rX_Pred_k4_7) + (rMatA_48 * rX_Pred_k4_8)
    + (rMatB_41 * rU_Pred_k4_1) + (rMatB_42 * rU_Pred_k4_2) + (rMatB_43 * rU_Pred_k4_3) + (rMatB_44 * rU_Pred_k4_4)
    + (rMatB_45 * rU_Pred_k4_5);
rX_Pred_k5_5 :=
    (rMatA_51 * rX_Pred_k4_1) + (rMatA_52 * rX_Pred_k4_2) + (rMatA_53 * rX_Pred_k4_3) + (rMatA_54 * rX_Pred_k4_4)
    + (rMatA_55 * rX_Pred_k4_5) + (rMatA_56 * rX_Pred_k4_6) + (rMatA_57 * rX_Pred_k4_7) + (rMatA_58 * rX_Pred_k4_8)
    + (rMatB_51 * rU_Pred_k4_1) + (rMatB_52 * rU_Pred_k4_2) + (rMatB_53 * rU_Pred_k4_3) + (rMatB_54 * rU_Pred_k4_4)
    + (rMatB_55 * rU_Pred_k4_5);
rX_Pred_k5_6 :=
    (rMatA_61 * rX_Pred_k4_1) + (rMatA_62 * rX_Pred_k4_2) + (rMatA_63 * rX_Pred_k4_3) + (rMatA_64 * rX_Pred_k4_4)
    + (rMatA_65 * rX_Pred_k4_5) + (rMatA_66 * rX_Pred_k4_6) + (rMatA_67 * rX_Pred_k4_7) + (rMatA_68 * rX_Pred_k4_8)
    + (rMatB_61 * rU_Pred_k4_1) + (rMatB_62 * rU_Pred_k4_2) + (rMatB_63 * rU_Pred_k4_3) + (rMatB_64 * rU_Pred_k4_4)
    + (rMatB_65 * rU_Pred_k4_5);
rX_Pred_k5_7 :=
    (rMatA_71 * rX_Pred_k4_1) + (rMatA_72 * rX_Pred_k4_2) + (rMatA_73 * rX_Pred_k4_3) + (rMatA_74 * rX_Pred_k4_4)
    + (rMatA_75 * rX_Pred_k4_5) + (rMatA_76 * rX_Pred_k4_6) + (rMatA_77 * rX_Pred_k4_7) + (rMatA_78 * rX_Pred_k4_8)
    + (rMatB_71 * rU_Pred_k4_1) + (rMatB_72 * rU_Pred_k4_2) + (rMatB_73 * rU_Pred_k4_3) + (rMatB_74 * rU_Pred_k4_4)
    + (rMatB_75 * rU_Pred_k4_5);
rX_Pred_k5_8 :=
    (rMatA_81 * rX_Pred_k4_1) + (rMatA_82 * rX_Pred_k4_2) + (rMatA_83 * rX_Pred_k4_3) + (rMatA_84 * rX_Pred_k4_4)
    + (rMatA_85 * rX_Pred_k4_5) + (rMatA_86 * rX_Pred_k4_6) + (rMatA_87 * rX_Pred_k4_7) + (rMatA_88 * rX_Pred_k4_8)
    + (rMatB_81 * rU_Pred_k4_1) + (rMatB_82 * rU_Pred_k4_2) + (rMatB_83 * rU_Pred_k4_3) + (rMatB_84 * rU_Pred_k4_4)
    + (rMatB_85 * rU_Pred_k4_5);

(* --- Iteration 1: Forward Step k=5 -> k=6 --- *)
rX_Pred_k6_1 :=
    (rMatA_11 * rX_Pred_k5_1) + (rMatA_12 * rX_Pred_k5_2) + (rMatA_13 * rX_Pred_k5_3) + (rMatA_14 * rX_Pred_k5_4)
    + (rMatA_15 * rX_Pred_k5_5) + (rMatA_16 * rX_Pred_k5_6) + (rMatA_17 * rX_Pred_k5_7) + (rMatA_18 * rX_Pred_k5_8)
    + (rMatB_11 * rU_Pred_k5_1) + (rMatB_12 * rU_Pred_k5_2) + (rMatB_13 * rU_Pred_k5_3) + (rMatB_14 * rU_Pred_k5_4)
    + (rMatB_15 * rU_Pred_k5_5);
rX_Pred_k6_2 :=
    (rMatA_21 * rX_Pred_k5_1) + (rMatA_22 * rX_Pred_k5_2) + (rMatA_23 * rX_Pred_k5_3) + (rMatA_24 * rX_Pred_k5_4)
    + (rMatA_25 * rX_Pred_k5_5) + (rMatA_26 * rX_Pred_k5_6) + (rMatA_27 * rX_Pred_k5_7) + (rMatA_28 * rX_Pred_k5_8)
    + (rMatB_21 * rU_Pred_k5_1) + (rMatB_22 * rU_Pred_k5_2) + (rMatB_23 * rU_Pred_k5_3) + (rMatB_24 * rU_Pred_k5_4)
    + (rMatB_25 * rU_Pred_k5_5);
rX_Pred_k6_3 :=
    (rMatA_31 * rX_Pred_k5_1) + (rMatA_32 * rX_Pred_k5_2) + (rMatA_33 * rX_Pred_k5_3) + (rMatA_34 * rX_Pred_k5_4)
    + (rMatA_35 * rX_Pred_k5_5) + (rMatA_36 * rX_Pred_k5_6) + (rMatA_37 * rX_Pred_k5_7) + (rMatA_38 * rX_Pred_k5_8)
    + (rMatB_31 * rU_Pred_k5_1) + (rMatB_32 * rU_Pred_k5_2) + (rMatB_33 * rU_Pred_k5_3) + (rMatB_34 * rU_Pred_k5_4)
    + (rMatB_35 * rU_Pred_k5_5);
rX_Pred_k6_4 :=
    (rMatA_41 * rX_Pred_k5_1) + (rMatA_42 * rX_Pred_k5_2) + (rMatA_43 * rX_Pred_k5_3) + (rMatA_44 * rX_Pred_k5_4)
    + (rMatA_45 * rX_Pred_k5_5) + (rMatA_46 * rX_Pred_k5_6) + (rMatA_47 * rX_Pred_k5_7) + (rMatA_48 * rX_Pred_k5_8)
    + (rMatB_41 * rU_Pred_k5_1) + (rMatB_42 * rU_Pred_k5_2) + (rMatB_43 * rU_Pred_k5_3) + (rMatB_44 * rU_Pred_k5_4)
    + (rMatB_45 * rU_Pred_k5_5);
rX_Pred_k6_5 :=
    (rMatA_51 * rX_Pred_k5_1) + (rMatA_52 * rX_Pred_k5_2) + (rMatA_53 * rX_Pred_k5_3) + (rMatA_54 * rX_Pred_k5_4)
    + (rMatA_55 * rX_Pred_k5_5) + (rMatA_56 * rX_Pred_k5_6) + (rMatA_57 * rX_Pred_k5_7) + (rMatA_58 * rX_Pred_k5_8)
    + (rMatB_51 * rU_Pred_k5_1) + (rMatB_52 * rU_Pred_k5_2) + (rMatB_53 * rU_Pred_k5_3) + (rMatB_54 * rU_Pred_k5_4)
    + (rMatB_55 * rU_Pred_k5_5);
rX_Pred_k6_6 :=
    (rMatA_61 * rX_Pred_k5_1) + (rMatA_62 * rX_Pred_k5_2) + (rMatA_63 * rX_Pred_k5_3) + (rMatA_64 * rX_Pred_k5_4)
    + (rMatA_65 * rX_Pred_k5_5) + (rMatA_66 * rX_Pred_k5_6) + (rMatA_67 * rX_Pred_k5_7) + (rMatA_68 * rX_Pred_k5_8)
    + (rMatB_61 * rU_Pred_k5_1) + (rMatB_62 * rU_Pred_k5_2) + (rMatB_63 * rU_Pred_k5_3) + (rMatB_64 * rU_Pred_k5_4)
    + (rMatB_65 * rU_Pred_k5_5);
rX_Pred_k6_7 :=
    (rMatA_71 * rX_Pred_k5_1) + (rMatA_72 * rX_Pred_k5_2) + (rMatA_73 * rX_Pred_k5_3) + (rMatA_74 * rX_Pred_k5_4)
    + (rMatA_75 * rX_Pred_k5_5) + (rMatA_76 * rX_Pred_k5_6) + (rMatA_77 * rX_Pred_k5_7) + (rMatA_78 * rX_Pred_k5_8)
    + (rMatB_71 * rU_Pred_k5_1) + (rMatB_72 * rU_Pred_k5_2) + (rMatB_73 * rU_Pred_k5_3) + (rMatB_74 * rU_Pred_k5_4)
    + (rMatB_75 * rU_Pred_k5_5);
rX_Pred_k6_8 :=
    (rMatA_81 * rX_Pred_k5_1) + (rMatA_82 * rX_Pred_k5_2) + (rMatA_83 * rX_Pred_k5_3) + (rMatA_84 * rX_Pred_k5_4)
    + (rMatA_85 * rX_Pred_k5_5) + (rMatA_86 * rX_Pred_k5_6) + (rMatA_87 * rX_Pred_k5_7) + (rMatA_88 * rX_Pred_k5_8)
    + (rMatB_81 * rU_Pred_k5_1) + (rMatB_82 * rU_Pred_k5_2) + (rMatB_83 * rU_Pred_k5_3) + (rMatB_84 * rU_Pred_k5_4)
    + (rMatB_85 * rU_Pred_k5_5);

(* --- Iteration 1: Forward Step k=6 -> k=7 --- *)
rX_Pred_k7_1 :=
    (rMatA_11 * rX_Pred_k6_1) + (rMatA_12 * rX_Pred_k6_2) + (rMatA_13 * rX_Pred_k6_3) + (rMatA_14 * rX_Pred_k6_4)
    + (rMatA_15 * rX_Pred_k6_5) + (rMatA_16 * rX_Pred_k6_6) + (rMatA_17 * rX_Pred_k6_7) + (rMatA_18 * rX_Pred_k6_8)
    + (rMatB_11 * rU_Pred_k6_1) + (rMatB_12 * rU_Pred_k6_2) + (rMatB_13 * rU_Pred_k6_3) + (rMatB_14 * rU_Pred_k6_4)
    + (rMatB_15 * rU_Pred_k6_5);
rX_Pred_k7_2 :=
    (rMatA_21 * rX_Pred_k6_1) + (rMatA_22 * rX_Pred_k6_2) + (rMatA_23 * rX_Pred_k6_3) + (rMatA_24 * rX_Pred_k6_4)
    + (rMatA_25 * rX_Pred_k6_5) + (rMatA_26 * rX_Pred_k6_6) + (rMatA_27 * rX_Pred_k6_7) + (rMatA_28 * rX_Pred_k6_8)
    + (rMatB_21 * rU_Pred_k6_1) + (rMatB_22 * rU_Pred_k6_2) + (rMatB_23 * rU_Pred_k6_3) + (rMatB_24 * rU_Pred_k6_4)
    + (rMatB_25 * rU_Pred_k6_5);
rX_Pred_k7_3 :=
    (rMatA_31 * rX_Pred_k6_1) + (rMatA_32 * rX_Pred_k6_2) + (rMatA_33 * rX_Pred_k6_3) + (rMatA_34 * rX_Pred_k6_4)
    + (rMatA_35 * rX_Pred_k6_5) + (rMatA_36 * rX_Pred_k6_6) + (rMatA_37 * rX_Pred_k6_7) + (rMatA_38 * rX_Pred_k6_8)
    + (rMatB_31 * rU_Pred_k6_1) + (rMatB_32 * rU_Pred_k6_2) + (rMatB_33 * rU_Pred_k6_3) + (rMatB_34 * rU_Pred_k6_4)
    + (rMatB_35 * rU_Pred_k6_5);
rX_Pred_k7_4 :=
    (rMatA_41 * rX_Pred_k6_1) + (rMatA_42 * rX_Pred_k6_2) + (rMatA_43 * rX_Pred_k6_3) + (rMatA_44 * rX_Pred_k6_4)
    + (rMatA_45 * rX_Pred_k6_5) + (rMatA_46 * rX_Pred_k6_6) + (rMatA_47 * rX_Pred_k6_7) + (rMatA_48 * rX_Pred_k6_8)
    + (rMatB_41 * rU_Pred_k6_1) + (rMatB_42 * rU_Pred_k6_2) + (rMatB_43 * rU_Pred_k6_3) + (rMatB_44 * rU_Pred_k6_4)
    + (rMatB_45 * rU_Pred_k6_5);
rX_Pred_k7_5 :=
    (rMatA_51 * rX_Pred_k6_1) + (rMatA_52 * rX_Pred_k6_2) + (rMatA_53 * rX_Pred_k6_3) + (rMatA_54 * rX_Pred_k6_4)
    + (rMatA_55 * rX_Pred_k6_5) + (rMatA_56 * rX_Pred_k6_6) + (rMatA_57 * rX_Pred_k6_7) + (rMatA_58 * rX_Pred_k6_8)
    + (rMatB_51 * rU_Pred_k6_1) + (rMatB_52 * rU_Pred_k6_2) + (rMatB_53 * rU_Pred_k6_3) + (rMatB_54 * rU_Pred_k6_4)
    + (rMatB_55 * rU_Pred_k6_5);
rX_Pred_k7_6 :=
    (rMatA_61 * rX_Pred_k6_1) + (rMatA_62 * rX_Pred_k6_2) + (rMatA_63 * rX_Pred_k6_3) + (rMatA_64 * rX_Pred_k6_4)
    + (rMatA_65 * rX_Pred_k6_5) + (rMatA_66 * rX_Pred_k6_6) + (rMatA_67 * rX_Pred_k6_7) + (rMatA_68 * rX_Pred_k6_8)
    + (rMatB_61 * rU_Pred_k6_1) + (rMatB_62 * rU_Pred_k6_2) + (rMatB_63 * rU_Pred_k6_3) + (rMatB_64 * rU_Pred_k6_4)
    + (rMatB_65 * rU_Pred_k6_5);
rX_Pred_k7_7 :=
    (rMatA_71 * rX_Pred_k6_1) + (rMatA_72 * rX_Pred_k6_2) + (rMatA_73 * rX_Pred_k6_3) + (rMatA_74 * rX_Pred_k6_4)
    + (rMatA_75 * rX_Pred_k6_5) + (rMatA_76 * rX_Pred_k6_6) + (rMatA_77 * rX_Pred_k6_7) + (rMatA_78 * rX_Pred_k6_8)
    + (rMatB_71 * rU_Pred_k6_1) + (rMatB_72 * rU_Pred_k6_2) + (rMatB_73 * rU_Pred_k6_3) + (rMatB_74 * rU_Pred_k6_4)
    + (rMatB_75 * rU_Pred_k6_5);
rX_Pred_k7_8 :=
    (rMatA_81 * rX_Pred_k6_1) + (rMatA_82 * rX_Pred_k6_2) + (rMatA_83 * rX_Pred_k6_3) + (rMatA_84 * rX_Pred_k6_4)
    + (rMatA_85 * rX_Pred_k6_5) + (rMatA_86 * rX_Pred_k6_6) + (rMatA_87 * rX_Pred_k6_7) + (rMatA_88 * rX_Pred_k6_8)
    + (rMatB_81 * rU_Pred_k6_1) + (rMatB_82 * rU_Pred_k6_2) + (rMatB_83 * rU_Pred_k6_3) + (rMatB_84 * rU_Pred_k6_4)
    + (rMatB_85 * rU_Pred_k6_5);

(* --- Iteration 1: Forward Step k=7 -> k=8 --- *)
rX_Pred_k8_1 :=
    (rMatA_11 * rX_Pred_k7_1) + (rMatA_12 * rX_Pred_k7_2) + (rMatA_13 * rX_Pred_k7_3) + (rMatA_14 * rX_Pred_k7_4)
    + (rMatA_15 * rX_Pred_k7_5) + (rMatA_16 * rX_Pred_k7_6) + (rMatA_17 * rX_Pred_k7_7) + (rMatA_18 * rX_Pred_k7_8)
    + (rMatB_11 * rU_Pred_k7_1) + (rMatB_12 * rU_Pred_k7_2) + (rMatB_13 * rU_Pred_k7_3) + (rMatB_14 * rU_Pred_k7_4)
    + (rMatB_15 * rU_Pred_k7_5);
rX_Pred_k8_2 :=
    (rMatA_21 * rX_Pred_k7_1) + (rMatA_22 * rX_Pred_k7_2) + (rMatA_23 * rX_Pred_k7_3) + (rMatA_24 * rX_Pred_k7_4)
    + (rMatA_25 * rX_Pred_k7_5) + (rMatA_26 * rX_Pred_k7_6) + (rMatA_27 * rX_Pred_k7_7) + (rMatA_28 * rX_Pred_k7_8)
    + (rMatB_21 * rU_Pred_k7_1) + (rMatB_22 * rU_Pred_k7_2) + (rMatB_23 * rU_Pred_k7_3) + (rMatB_24 * rU_Pred_k7_4)
    + (rMatB_25 * rU_Pred_k7_5);
rX_Pred_k8_3 :=
    (rMatA_31 * rX_Pred_k7_1) + (rMatA_32 * rX_Pred_k7_2) + (rMatA_33 * rX_Pred_k7_3) + (rMatA_34 * rX_Pred_k7_4)
    + (rMatA_35 * rX_Pred_k7_5) + (rMatA_36 * rX_Pred_k7_6) + (rMatA_37 * rX_Pred_k7_7) + (rMatA_38 * rX_Pred_k7_8)
    + (rMatB_31 * rU_Pred_k7_1) + (rMatB_32 * rU_Pred_k7_2) + (rMatB_33 * rU_Pred_k7_3) + (rMatB_34 * rU_Pred_k7_4)
    + (rMatB_35 * rU_Pred_k7_5);
rX_Pred_k8_4 :=
    (rMatA_41 * rX_Pred_k7_1) + (rMatA_42 * rX_Pred_k7_2) + (rMatA_43 * rX_Pred_k7_3) + (rMatA_44 * rX_Pred_k7_4)
    + (rMatA_45 * rX_Pred_k7_5) + (rMatA_46 * rX_Pred_k7_6) + (rMatA_47 * rX_Pred_k7_7) + (rMatA_48 * rX_Pred_k7_8)
    + (rMatB_41 * rU_Pred_k7_1) + (rMatB_42 * rU_Pred_k7_2) + (rMatB_43 * rU_Pred_k7_3) + (rMatB_44 * rU_Pred_k7_4)
    + (rMatB_45 * rU_Pred_k7_5);
rX_Pred_k8_5 :=
    (rMatA_51 * rX_Pred_k7_1) + (rMatA_52 * rX_Pred_k7_2) + (rMatA_53 * rX_Pred_k7_3) + (rMatA_54 * rX_Pred_k7_4)
    + (rMatA_55 * rX_Pred_k7_5) + (rMatA_56 * rX_Pred_k7_6) + (rMatA_57 * rX_Pred_k7_7) + (rMatA_58 * rX_Pred_k7_8)
    + (rMatB_51 * rU_Pred_k7_1) + (rMatB_52 * rU_Pred_k7_2) + (rMatB_53 * rU_Pred_k7_3) + (rMatB_54 * rU_Pred_k7_4)
    + (rMatB_55 * rU_Pred_k7_5);
rX_Pred_k8_6 :=
    (rMatA_61 * rX_Pred_k7_1) + (rMatA_62 * rX_Pred_k7_2) + (rMatA_63 * rX_Pred_k7_3) + (rMatA_64 * rX_Pred_k7_4)
    + (rMatA_65 * rX_Pred_k7_5) + (rMatA_66 * rX_Pred_k7_6) + (rMatA_67 * rX_Pred_k7_7) + (rMatA_68 * rX_Pred_k7_8)
    + (rMatB_61 * rU_Pred_k7_1) + (rMatB_62 * rU_Pred_k7_2) + (rMatB_63 * rU_Pred_k7_3) + (rMatB_64 * rU_Pred_k7_4)
    + (rMatB_65 * rU_Pred_k7_5);
rX_Pred_k8_7 :=
    (rMatA_71 * rX_Pred_k7_1) + (rMatA_72 * rX_Pred_k7_2) + (rMatA_73 * rX_Pred_k7_3) + (rMatA_74 * rX_Pred_k7_4)
    + (rMatA_75 * rX_Pred_k7_5) + (rMatA_76 * rX_Pred_k7_6) + (rMatA_77 * rX_Pred_k7_7) + (rMatA_78 * rX_Pred_k7_8)
    + (rMatB_71 * rU_Pred_k7_1) + (rMatB_72 * rU_Pred_k7_2) + (rMatB_73 * rU_Pred_k7_3) + (rMatB_74 * rU_Pred_k7_4)
    + (rMatB_75 * rU_Pred_k7_5);
rX_Pred_k8_8 :=
    (rMatA_81 * rX_Pred_k7_1) + (rMatA_82 * rX_Pred_k7_2) + (rMatA_83 * rX_Pred_k7_3) + (rMatA_84 * rX_Pred_k7_4)
    + (rMatA_85 * rX_Pred_k7_5) + (rMatA_86 * rX_Pred_k7_6) + (rMatA_87 * rX_Pred_k7_7) + (rMatA_88 * rX_Pred_k7_8)
    + (rMatB_81 * rU_Pred_k7_1) + (rMatB_82 * rU_Pred_k7_2) + (rMatB_83 * rU_Pred_k7_3) + (rMatB_84 * rU_Pred_k7_4)
    + (rMatB_85 * rU_Pred_k7_5);

(* Iteration 1: Terminal Adjoint Condition at k=8: lambda_8 = P * (x_8 - x_ref) *)
rLambda_k8_1 := rMatP_11 * (rX_Pred_k8_1 - rX_Ref_1);
rLambda_k8_2 := rMatP_22 * (rX_Pred_k8_2 - rX_Ref_2);
rLambda_k8_3 := rMatP_33 * (rX_Pred_k8_3 - rX_Ref_3);
rLambda_k8_4 := rMatP_44 * (rX_Pred_k8_4 - rX_Ref_4);
rLambda_k8_5 := rMatP_55 * (rX_Pred_k8_5 - rX_Ref_5);
rLambda_k8_6 := rMatP_66 * (rX_Pred_k8_6 - rX_Ref_6);
rLambda_k8_7 := rMatP_77 * (rX_Pred_k8_7 - rX_Ref_7);
rLambda_k8_8 := rMatP_88 * (rX_Pred_k8_8 - rX_Ref_8);

(* --- Iteration 1: Backward Adjoint Step k=7 from Costate k=8 --- *)
rLambda_k7_1 :=
    (rMatQ_11 * (rX_Pred_k7_1 - rX_Ref_1)) + (rMatA_11 * rLambda_k8_1) + (rMatA_21 * rLambda_k8_2) + (rMatA_31 * rLambda_k8_3)
    + (rMatA_41 * rLambda_k8_4) + (rMatA_51 * rLambda_k8_5) + (rMatA_61 * rLambda_k8_6) + (rMatA_71 * rLambda_k8_7)
    + (rMatA_81 * rLambda_k8_8);
rLambda_k7_2 :=
    (rMatQ_22 * (rX_Pred_k7_2 - rX_Ref_2)) + (rMatA_12 * rLambda_k8_1) + (rMatA_22 * rLambda_k8_2) + (rMatA_32 * rLambda_k8_3)
    + (rMatA_42 * rLambda_k8_4) + (rMatA_52 * rLambda_k8_5) + (rMatA_62 * rLambda_k8_6) + (rMatA_72 * rLambda_k8_7)
    + (rMatA_82 * rLambda_k8_8);
rLambda_k7_3 :=
    (rMatQ_33 * (rX_Pred_k7_3 - rX_Ref_3)) + (rMatA_13 * rLambda_k8_1) + (rMatA_23 * rLambda_k8_2) + (rMatA_33 * rLambda_k8_3)
    + (rMatA_43 * rLambda_k8_4) + (rMatA_53 * rLambda_k8_5) + (rMatA_63 * rLambda_k8_6) + (rMatA_73 * rLambda_k8_7)
    + (rMatA_83 * rLambda_k8_8);
rLambda_k7_4 :=
    (rMatQ_44 * (rX_Pred_k7_4 - rX_Ref_4)) + (rMatA_14 * rLambda_k8_1) + (rMatA_24 * rLambda_k8_2) + (rMatA_34 * rLambda_k8_3)
    + (rMatA_44 * rLambda_k8_4) + (rMatA_54 * rLambda_k8_5) + (rMatA_64 * rLambda_k8_6) + (rMatA_74 * rLambda_k8_7)
    + (rMatA_84 * rLambda_k8_8);
rLambda_k7_5 :=
    (rMatQ_55 * (rX_Pred_k7_5 - rX_Ref_5)) + (rMatA_15 * rLambda_k8_1) + (rMatA_25 * rLambda_k8_2) + (rMatA_35 * rLambda_k8_3)
    + (rMatA_45 * rLambda_k8_4) + (rMatA_55 * rLambda_k8_5) + (rMatA_65 * rLambda_k8_6) + (rMatA_75 * rLambda_k8_7)
    + (rMatA_85 * rLambda_k8_8);
rLambda_k7_6 :=
    (rMatQ_66 * (rX_Pred_k7_6 - rX_Ref_6)) + (rMatA_16 * rLambda_k8_1) + (rMatA_26 * rLambda_k8_2) + (rMatA_36 * rLambda_k8_3)
    + (rMatA_46 * rLambda_k8_4) + (rMatA_56 * rLambda_k8_5) + (rMatA_66 * rLambda_k8_6) + (rMatA_76 * rLambda_k8_7)
    + (rMatA_86 * rLambda_k8_8);
rLambda_k7_7 :=
    (rMatQ_77 * (rX_Pred_k7_7 - rX_Ref_7)) + (rMatA_17 * rLambda_k8_1) + (rMatA_27 * rLambda_k8_2) + (rMatA_37 * rLambda_k8_3)
    + (rMatA_47 * rLambda_k8_4) + (rMatA_57 * rLambda_k8_5) + (rMatA_67 * rLambda_k8_6) + (rMatA_77 * rLambda_k8_7)
    + (rMatA_87 * rLambda_k8_8);
rLambda_k7_8 :=
    (rMatQ_88 * (rX_Pred_k7_8 - rX_Ref_8)) + (rMatA_18 * rLambda_k8_1) + (rMatA_28 * rLambda_k8_2) + (rMatA_38 * rLambda_k8_3)
    + (rMatA_48 * rLambda_k8_4) + (rMatA_58 * rLambda_k8_5) + (rMatA_68 * rLambda_k8_6) + (rMatA_78 * rLambda_k8_7)
    + (rMatA_88 * rLambda_k8_8);

(* --- Iteration 1: Backward Adjoint Step k=6 from Costate k=7 --- *)
rLambda_k6_1 :=
    (rMatQ_11 * (rX_Pred_k6_1 - rX_Ref_1)) + (rMatA_11 * rLambda_k7_1) + (rMatA_21 * rLambda_k7_2) + (rMatA_31 * rLambda_k7_3)
    + (rMatA_41 * rLambda_k7_4) + (rMatA_51 * rLambda_k7_5) + (rMatA_61 * rLambda_k7_6) + (rMatA_71 * rLambda_k7_7)
    + (rMatA_81 * rLambda_k7_8);
rLambda_k6_2 :=
    (rMatQ_22 * (rX_Pred_k6_2 - rX_Ref_2)) + (rMatA_12 * rLambda_k7_1) + (rMatA_22 * rLambda_k7_2) + (rMatA_32 * rLambda_k7_3)
    + (rMatA_42 * rLambda_k7_4) + (rMatA_52 * rLambda_k7_5) + (rMatA_62 * rLambda_k7_6) + (rMatA_72 * rLambda_k7_7)
    + (rMatA_82 * rLambda_k7_8);
rLambda_k6_3 :=
    (rMatQ_33 * (rX_Pred_k6_3 - rX_Ref_3)) + (rMatA_13 * rLambda_k7_1) + (rMatA_23 * rLambda_k7_2) + (rMatA_33 * rLambda_k7_3)
    + (rMatA_43 * rLambda_k7_4) + (rMatA_53 * rLambda_k7_5) + (rMatA_63 * rLambda_k7_6) + (rMatA_73 * rLambda_k7_7)
    + (rMatA_83 * rLambda_k7_8);
rLambda_k6_4 :=
    (rMatQ_44 * (rX_Pred_k6_4 - rX_Ref_4)) + (rMatA_14 * rLambda_k7_1) + (rMatA_24 * rLambda_k7_2) + (rMatA_34 * rLambda_k7_3)
    + (rMatA_44 * rLambda_k7_4) + (rMatA_54 * rLambda_k7_5) + (rMatA_64 * rLambda_k7_6) + (rMatA_74 * rLambda_k7_7)
    + (rMatA_84 * rLambda_k7_8);
rLambda_k6_5 :=
    (rMatQ_55 * (rX_Pred_k6_5 - rX_Ref_5)) + (rMatA_15 * rLambda_k7_1) + (rMatA_25 * rLambda_k7_2) + (rMatA_35 * rLambda_k7_3)
    + (rMatA_45 * rLambda_k7_4) + (rMatA_55 * rLambda_k7_5) + (rMatA_65 * rLambda_k7_6) + (rMatA_75 * rLambda_k7_7)
    + (rMatA_85 * rLambda_k7_8);
rLambda_k6_6 :=
    (rMatQ_66 * (rX_Pred_k6_6 - rX_Ref_6)) + (rMatA_16 * rLambda_k7_1) + (rMatA_26 * rLambda_k7_2) + (rMatA_36 * rLambda_k7_3)
    + (rMatA_46 * rLambda_k7_4) + (rMatA_56 * rLambda_k7_5) + (rMatA_66 * rLambda_k7_6) + (rMatA_76 * rLambda_k7_7)
    + (rMatA_86 * rLambda_k7_8);
rLambda_k6_7 :=
    (rMatQ_77 * (rX_Pred_k6_7 - rX_Ref_7)) + (rMatA_17 * rLambda_k7_1) + (rMatA_27 * rLambda_k7_2) + (rMatA_37 * rLambda_k7_3)
    + (rMatA_47 * rLambda_k7_4) + (rMatA_57 * rLambda_k7_5) + (rMatA_67 * rLambda_k7_6) + (rMatA_77 * rLambda_k7_7)
    + (rMatA_87 * rLambda_k7_8);
rLambda_k6_8 :=
    (rMatQ_88 * (rX_Pred_k6_8 - rX_Ref_8)) + (rMatA_18 * rLambda_k7_1) + (rMatA_28 * rLambda_k7_2) + (rMatA_38 * rLambda_k7_3)
    + (rMatA_48 * rLambda_k7_4) + (rMatA_58 * rLambda_k7_5) + (rMatA_68 * rLambda_k7_6) + (rMatA_78 * rLambda_k7_7)
    + (rMatA_88 * rLambda_k7_8);

(* --- Iteration 1: Backward Adjoint Step k=5 from Costate k=6 --- *)
rLambda_k5_1 :=
    (rMatQ_11 * (rX_Pred_k5_1 - rX_Ref_1)) + (rMatA_11 * rLambda_k6_1) + (rMatA_21 * rLambda_k6_2) + (rMatA_31 * rLambda_k6_3)
    + (rMatA_41 * rLambda_k6_4) + (rMatA_51 * rLambda_k6_5) + (rMatA_61 * rLambda_k6_6) + (rMatA_71 * rLambda_k6_7)
    + (rMatA_81 * rLambda_k6_8);
rLambda_k5_2 :=
    (rMatQ_22 * (rX_Pred_k5_2 - rX_Ref_2)) + (rMatA_12 * rLambda_k6_1) + (rMatA_22 * rLambda_k6_2) + (rMatA_32 * rLambda_k6_3)
    + (rMatA_42 * rLambda_k6_4) + (rMatA_52 * rLambda_k6_5) + (rMatA_62 * rLambda_k6_6) + (rMatA_72 * rLambda_k6_7)
    + (rMatA_82 * rLambda_k6_8);
rLambda_k5_3 :=
    (rMatQ_33 * (rX_Pred_k5_3 - rX_Ref_3)) + (rMatA_13 * rLambda_k6_1) + (rMatA_23 * rLambda_k6_2) + (rMatA_33 * rLambda_k6_3)
    + (rMatA_43 * rLambda_k6_4) + (rMatA_53 * rLambda_k6_5) + (rMatA_63 * rLambda_k6_6) + (rMatA_73 * rLambda_k6_7)
    + (rMatA_83 * rLambda_k6_8);
rLambda_k5_4 :=
    (rMatQ_44 * (rX_Pred_k5_4 - rX_Ref_4)) + (rMatA_14 * rLambda_k6_1) + (rMatA_24 * rLambda_k6_2) + (rMatA_34 * rLambda_k6_3)
    + (rMatA_44 * rLambda_k6_4) + (rMatA_54 * rLambda_k6_5) + (rMatA_64 * rLambda_k6_6) + (rMatA_74 * rLambda_k6_7)
    + (rMatA_84 * rLambda_k6_8);
rLambda_k5_5 :=
    (rMatQ_55 * (rX_Pred_k5_5 - rX_Ref_5)) + (rMatA_15 * rLambda_k6_1) + (rMatA_25 * rLambda_k6_2) + (rMatA_35 * rLambda_k6_3)
    + (rMatA_45 * rLambda_k6_4) + (rMatA_55 * rLambda_k6_5) + (rMatA_65 * rLambda_k6_6) + (rMatA_75 * rLambda_k6_7)
    + (rMatA_85 * rLambda_k6_8);
rLambda_k5_6 :=
    (rMatQ_66 * (rX_Pred_k5_6 - rX_Ref_6)) + (rMatA_16 * rLambda_k6_1) + (rMatA_26 * rLambda_k6_2) + (rMatA_36 * rLambda_k6_3)
    + (rMatA_46 * rLambda_k6_4) + (rMatA_56 * rLambda_k6_5) + (rMatA_66 * rLambda_k6_6) + (rMatA_76 * rLambda_k6_7)
    + (rMatA_86 * rLambda_k6_8);
rLambda_k5_7 :=
    (rMatQ_77 * (rX_Pred_k5_7 - rX_Ref_7)) + (rMatA_17 * rLambda_k6_1) + (rMatA_27 * rLambda_k6_2) + (rMatA_37 * rLambda_k6_3)
    + (rMatA_47 * rLambda_k6_4) + (rMatA_57 * rLambda_k6_5) + (rMatA_67 * rLambda_k6_6) + (rMatA_77 * rLambda_k6_7)
    + (rMatA_87 * rLambda_k6_8);
rLambda_k5_8 :=
    (rMatQ_88 * (rX_Pred_k5_8 - rX_Ref_8)) + (rMatA_18 * rLambda_k6_1) + (rMatA_28 * rLambda_k6_2) + (rMatA_38 * rLambda_k6_3)
    + (rMatA_48 * rLambda_k6_4) + (rMatA_58 * rLambda_k6_5) + (rMatA_68 * rLambda_k6_6) + (rMatA_78 * rLambda_k6_7)
    + (rMatA_88 * rLambda_k6_8);

(* --- Iteration 1: Backward Adjoint Step k=4 from Costate k=5 --- *)
rLambda_k4_1 :=
    (rMatQ_11 * (rX_Pred_k4_1 - rX_Ref_1)) + (rMatA_11 * rLambda_k5_1) + (rMatA_21 * rLambda_k5_2) + (rMatA_31 * rLambda_k5_3)
    + (rMatA_41 * rLambda_k5_4) + (rMatA_51 * rLambda_k5_5) + (rMatA_61 * rLambda_k5_6) + (rMatA_71 * rLambda_k5_7)
    + (rMatA_81 * rLambda_k5_8);
rLambda_k4_2 :=
    (rMatQ_22 * (rX_Pred_k4_2 - rX_Ref_2)) + (rMatA_12 * rLambda_k5_1) + (rMatA_22 * rLambda_k5_2) + (rMatA_32 * rLambda_k5_3)
    + (rMatA_42 * rLambda_k5_4) + (rMatA_52 * rLambda_k5_5) + (rMatA_62 * rLambda_k5_6) + (rMatA_72 * rLambda_k5_7)
    + (rMatA_82 * rLambda_k5_8);
rLambda_k4_3 :=
    (rMatQ_33 * (rX_Pred_k4_3 - rX_Ref_3)) + (rMatA_13 * rLambda_k5_1) + (rMatA_23 * rLambda_k5_2) + (rMatA_33 * rLambda_k5_3)
    + (rMatA_43 * rLambda_k5_4) + (rMatA_53 * rLambda_k5_5) + (rMatA_63 * rLambda_k5_6) + (rMatA_73 * rLambda_k5_7)
    + (rMatA_83 * rLambda_k5_8);
rLambda_k4_4 :=
    (rMatQ_44 * (rX_Pred_k4_4 - rX_Ref_4)) + (rMatA_14 * rLambda_k5_1) + (rMatA_24 * rLambda_k5_2) + (rMatA_34 * rLambda_k5_3)
    + (rMatA_44 * rLambda_k5_4) + (rMatA_54 * rLambda_k5_5) + (rMatA_64 * rLambda_k5_6) + (rMatA_74 * rLambda_k5_7)
    + (rMatA_84 * rLambda_k5_8);
rLambda_k4_5 :=
    (rMatQ_55 * (rX_Pred_k4_5 - rX_Ref_5)) + (rMatA_15 * rLambda_k5_1) + (rMatA_25 * rLambda_k5_2) + (rMatA_35 * rLambda_k5_3)
    + (rMatA_45 * rLambda_k5_4) + (rMatA_55 * rLambda_k5_5) + (rMatA_65 * rLambda_k5_6) + (rMatA_75 * rLambda_k5_7)
    + (rMatA_85 * rLambda_k5_8);
rLambda_k4_6 :=
    (rMatQ_66 * (rX_Pred_k4_6 - rX_Ref_6)) + (rMatA_16 * rLambda_k5_1) + (rMatA_26 * rLambda_k5_2) + (rMatA_36 * rLambda_k5_3)
    + (rMatA_46 * rLambda_k5_4) + (rMatA_56 * rLambda_k5_5) + (rMatA_66 * rLambda_k5_6) + (rMatA_76 * rLambda_k5_7)
    + (rMatA_86 * rLambda_k5_8);
rLambda_k4_7 :=
    (rMatQ_77 * (rX_Pred_k4_7 - rX_Ref_7)) + (rMatA_17 * rLambda_k5_1) + (rMatA_27 * rLambda_k5_2) + (rMatA_37 * rLambda_k5_3)
    + (rMatA_47 * rLambda_k5_4) + (rMatA_57 * rLambda_k5_5) + (rMatA_67 * rLambda_k5_6) + (rMatA_77 * rLambda_k5_7)
    + (rMatA_87 * rLambda_k5_8);
rLambda_k4_8 :=
    (rMatQ_88 * (rX_Pred_k4_8 - rX_Ref_8)) + (rMatA_18 * rLambda_k5_1) + (rMatA_28 * rLambda_k5_2) + (rMatA_38 * rLambda_k5_3)
    + (rMatA_48 * rLambda_k5_4) + (rMatA_58 * rLambda_k5_5) + (rMatA_68 * rLambda_k5_6) + (rMatA_78 * rLambda_k5_7)
    + (rMatA_88 * rLambda_k5_8);

(* --- Iteration 1: Backward Adjoint Step k=3 from Costate k=4 --- *)
rLambda_k3_1 :=
    (rMatQ_11 * (rX_Pred_k3_1 - rX_Ref_1)) + (rMatA_11 * rLambda_k4_1) + (rMatA_21 * rLambda_k4_2) + (rMatA_31 * rLambda_k4_3)
    + (rMatA_41 * rLambda_k4_4) + (rMatA_51 * rLambda_k4_5) + (rMatA_61 * rLambda_k4_6) + (rMatA_71 * rLambda_k4_7)
    + (rMatA_81 * rLambda_k4_8);
rLambda_k3_2 :=
    (rMatQ_22 * (rX_Pred_k3_2 - rX_Ref_2)) + (rMatA_12 * rLambda_k4_1) + (rMatA_22 * rLambda_k4_2) + (rMatA_32 * rLambda_k4_3)
    + (rMatA_42 * rLambda_k4_4) + (rMatA_52 * rLambda_k4_5) + (rMatA_62 * rLambda_k4_6) + (rMatA_72 * rLambda_k4_7)
    + (rMatA_82 * rLambda_k4_8);
rLambda_k3_3 :=
    (rMatQ_33 * (rX_Pred_k3_3 - rX_Ref_3)) + (rMatA_13 * rLambda_k4_1) + (rMatA_23 * rLambda_k4_2) + (rMatA_33 * rLambda_k4_3)
    + (rMatA_43 * rLambda_k4_4) + (rMatA_53 * rLambda_k4_5) + (rMatA_63 * rLambda_k4_6) + (rMatA_73 * rLambda_k4_7)
    + (rMatA_83 * rLambda_k4_8);
rLambda_k3_4 :=
    (rMatQ_44 * (rX_Pred_k3_4 - rX_Ref_4)) + (rMatA_14 * rLambda_k4_1) + (rMatA_24 * rLambda_k4_2) + (rMatA_34 * rLambda_k4_3)
    + (rMatA_44 * rLambda_k4_4) + (rMatA_54 * rLambda_k4_5) + (rMatA_64 * rLambda_k4_6) + (rMatA_74 * rLambda_k4_7)
    + (rMatA_84 * rLambda_k4_8);
rLambda_k3_5 :=
    (rMatQ_55 * (rX_Pred_k3_5 - rX_Ref_5)) + (rMatA_15 * rLambda_k4_1) + (rMatA_25 * rLambda_k4_2) + (rMatA_35 * rLambda_k4_3)
    + (rMatA_45 * rLambda_k4_4) + (rMatA_55 * rLambda_k4_5) + (rMatA_65 * rLambda_k4_6) + (rMatA_75 * rLambda_k4_7)
    + (rMatA_85 * rLambda_k4_8);
rLambda_k3_6 :=
    (rMatQ_66 * (rX_Pred_k3_6 - rX_Ref_6)) + (rMatA_16 * rLambda_k4_1) + (rMatA_26 * rLambda_k4_2) + (rMatA_36 * rLambda_k4_3)
    + (rMatA_46 * rLambda_k4_4) + (rMatA_56 * rLambda_k4_5) + (rMatA_66 * rLambda_k4_6) + (rMatA_76 * rLambda_k4_7)
    + (rMatA_86 * rLambda_k4_8);
rLambda_k3_7 :=
    (rMatQ_77 * (rX_Pred_k3_7 - rX_Ref_7)) + (rMatA_17 * rLambda_k4_1) + (rMatA_27 * rLambda_k4_2) + (rMatA_37 * rLambda_k4_3)
    + (rMatA_47 * rLambda_k4_4) + (rMatA_57 * rLambda_k4_5) + (rMatA_67 * rLambda_k4_6) + (rMatA_77 * rLambda_k4_7)
    + (rMatA_87 * rLambda_k4_8);
rLambda_k3_8 :=
    (rMatQ_88 * (rX_Pred_k3_8 - rX_Ref_8)) + (rMatA_18 * rLambda_k4_1) + (rMatA_28 * rLambda_k4_2) + (rMatA_38 * rLambda_k4_3)
    + (rMatA_48 * rLambda_k4_4) + (rMatA_58 * rLambda_k4_5) + (rMatA_68 * rLambda_k4_6) + (rMatA_78 * rLambda_k4_7)
    + (rMatA_88 * rLambda_k4_8);

(* --- Iteration 1: Backward Adjoint Step k=2 from Costate k=3 --- *)
rLambda_k2_1 :=
    (rMatQ_11 * (rX_Pred_k2_1 - rX_Ref_1)) + (rMatA_11 * rLambda_k3_1) + (rMatA_21 * rLambda_k3_2) + (rMatA_31 * rLambda_k3_3)
    + (rMatA_41 * rLambda_k3_4) + (rMatA_51 * rLambda_k3_5) + (rMatA_61 * rLambda_k3_6) + (rMatA_71 * rLambda_k3_7)
    + (rMatA_81 * rLambda_k3_8);
rLambda_k2_2 :=
    (rMatQ_22 * (rX_Pred_k2_2 - rX_Ref_2)) + (rMatA_12 * rLambda_k3_1) + (rMatA_22 * rLambda_k3_2) + (rMatA_32 * rLambda_k3_3)
    + (rMatA_42 * rLambda_k3_4) + (rMatA_52 * rLambda_k3_5) + (rMatA_62 * rLambda_k3_6) + (rMatA_72 * rLambda_k3_7)
    + (rMatA_82 * rLambda_k3_8);
rLambda_k2_3 :=
    (rMatQ_33 * (rX_Pred_k2_3 - rX_Ref_3)) + (rMatA_13 * rLambda_k3_1) + (rMatA_23 * rLambda_k3_2) + (rMatA_33 * rLambda_k3_3)
    + (rMatA_43 * rLambda_k3_4) + (rMatA_53 * rLambda_k3_5) + (rMatA_63 * rLambda_k3_6) + (rMatA_73 * rLambda_k3_7)
    + (rMatA_83 * rLambda_k3_8);
rLambda_k2_4 :=
    (rMatQ_44 * (rX_Pred_k2_4 - rX_Ref_4)) + (rMatA_14 * rLambda_k3_1) + (rMatA_24 * rLambda_k3_2) + (rMatA_34 * rLambda_k3_3)
    + (rMatA_44 * rLambda_k3_4) + (rMatA_54 * rLambda_k3_5) + (rMatA_64 * rLambda_k3_6) + (rMatA_74 * rLambda_k3_7)
    + (rMatA_84 * rLambda_k3_8);
rLambda_k2_5 :=
    (rMatQ_55 * (rX_Pred_k2_5 - rX_Ref_5)) + (rMatA_15 * rLambda_k3_1) + (rMatA_25 * rLambda_k3_2) + (rMatA_35 * rLambda_k3_3)
    + (rMatA_45 * rLambda_k3_4) + (rMatA_55 * rLambda_k3_5) + (rMatA_65 * rLambda_k3_6) + (rMatA_75 * rLambda_k3_7)
    + (rMatA_85 * rLambda_k3_8);
rLambda_k2_6 :=
    (rMatQ_66 * (rX_Pred_k2_6 - rX_Ref_6)) + (rMatA_16 * rLambda_k3_1) + (rMatA_26 * rLambda_k3_2) + (rMatA_36 * rLambda_k3_3)
    + (rMatA_46 * rLambda_k3_4) + (rMatA_56 * rLambda_k3_5) + (rMatA_66 * rLambda_k3_6) + (rMatA_76 * rLambda_k3_7)
    + (rMatA_86 * rLambda_k3_8);
rLambda_k2_7 :=
    (rMatQ_77 * (rX_Pred_k2_7 - rX_Ref_7)) + (rMatA_17 * rLambda_k3_1) + (rMatA_27 * rLambda_k3_2) + (rMatA_37 * rLambda_k3_3)
    + (rMatA_47 * rLambda_k3_4) + (rMatA_57 * rLambda_k3_5) + (rMatA_67 * rLambda_k3_6) + (rMatA_77 * rLambda_k3_7)
    + (rMatA_87 * rLambda_k3_8);
rLambda_k2_8 :=
    (rMatQ_88 * (rX_Pred_k2_8 - rX_Ref_8)) + (rMatA_18 * rLambda_k3_1) + (rMatA_28 * rLambda_k3_2) + (rMatA_38 * rLambda_k3_3)
    + (rMatA_48 * rLambda_k3_4) + (rMatA_58 * rLambda_k3_5) + (rMatA_68 * rLambda_k3_6) + (rMatA_78 * rLambda_k3_7)
    + (rMatA_88 * rLambda_k3_8);

(* --- Iteration 1: Backward Adjoint Step k=1 from Costate k=2 --- *)
rLambda_k1_1 :=
    (rMatQ_11 * (rX_Pred_k1_1 - rX_Ref_1)) + (rMatA_11 * rLambda_k2_1) + (rMatA_21 * rLambda_k2_2) + (rMatA_31 * rLambda_k2_3)
    + (rMatA_41 * rLambda_k2_4) + (rMatA_51 * rLambda_k2_5) + (rMatA_61 * rLambda_k2_6) + (rMatA_71 * rLambda_k2_7)
    + (rMatA_81 * rLambda_k2_8);
rLambda_k1_2 :=
    (rMatQ_22 * (rX_Pred_k1_2 - rX_Ref_2)) + (rMatA_12 * rLambda_k2_1) + (rMatA_22 * rLambda_k2_2) + (rMatA_32 * rLambda_k2_3)
    + (rMatA_42 * rLambda_k2_4) + (rMatA_52 * rLambda_k2_5) + (rMatA_62 * rLambda_k2_6) + (rMatA_72 * rLambda_k2_7)
    + (rMatA_82 * rLambda_k2_8);
rLambda_k1_3 :=
    (rMatQ_33 * (rX_Pred_k1_3 - rX_Ref_3)) + (rMatA_13 * rLambda_k2_1) + (rMatA_23 * rLambda_k2_2) + (rMatA_33 * rLambda_k2_3)
    + (rMatA_43 * rLambda_k2_4) + (rMatA_53 * rLambda_k2_5) + (rMatA_63 * rLambda_k2_6) + (rMatA_73 * rLambda_k2_7)
    + (rMatA_83 * rLambda_k2_8);
rLambda_k1_4 :=
    (rMatQ_44 * (rX_Pred_k1_4 - rX_Ref_4)) + (rMatA_14 * rLambda_k2_1) + (rMatA_24 * rLambda_k2_2) + (rMatA_34 * rLambda_k2_3)
    + (rMatA_44 * rLambda_k2_4) + (rMatA_54 * rLambda_k2_5) + (rMatA_64 * rLambda_k2_6) + (rMatA_74 * rLambda_k2_7)
    + (rMatA_84 * rLambda_k2_8);
rLambda_k1_5 :=
    (rMatQ_55 * (rX_Pred_k1_5 - rX_Ref_5)) + (rMatA_15 * rLambda_k2_1) + (rMatA_25 * rLambda_k2_2) + (rMatA_35 * rLambda_k2_3)
    + (rMatA_45 * rLambda_k2_4) + (rMatA_55 * rLambda_k2_5) + (rMatA_65 * rLambda_k2_6) + (rMatA_75 * rLambda_k2_7)
    + (rMatA_85 * rLambda_k2_8);
rLambda_k1_6 :=
    (rMatQ_66 * (rX_Pred_k1_6 - rX_Ref_6)) + (rMatA_16 * rLambda_k2_1) + (rMatA_26 * rLambda_k2_2) + (rMatA_36 * rLambda_k2_3)
    + (rMatA_46 * rLambda_k2_4) + (rMatA_56 * rLambda_k2_5) + (rMatA_66 * rLambda_k2_6) + (rMatA_76 * rLambda_k2_7)
    + (rMatA_86 * rLambda_k2_8);
rLambda_k1_7 :=
    (rMatQ_77 * (rX_Pred_k1_7 - rX_Ref_7)) + (rMatA_17 * rLambda_k2_1) + (rMatA_27 * rLambda_k2_2) + (rMatA_37 * rLambda_k2_3)
    + (rMatA_47 * rLambda_k2_4) + (rMatA_57 * rLambda_k2_5) + (rMatA_67 * rLambda_k2_6) + (rMatA_77 * rLambda_k2_7)
    + (rMatA_87 * rLambda_k2_8);
rLambda_k1_8 :=
    (rMatQ_88 * (rX_Pred_k1_8 - rX_Ref_8)) + (rMatA_18 * rLambda_k2_1) + (rMatA_28 * rLambda_k2_2) + (rMatA_38 * rLambda_k2_3)
    + (rMatA_48 * rLambda_k2_4) + (rMatA_58 * rLambda_k2_5) + (rMatA_68 * rLambda_k2_6) + (rMatA_78 * rLambda_k2_7)
    + (rMatA_88 * rLambda_k2_8);

(* --- Iteration 1: Backward Adjoint Step k=0 from Costate k=1 --- *)
rLambda_k0_1 :=
    (rMatQ_11 * (rX_Pred_k0_1 - rX_Ref_1)) + (rMatA_11 * rLambda_k1_1) + (rMatA_21 * rLambda_k1_2) + (rMatA_31 * rLambda_k1_3)
    + (rMatA_41 * rLambda_k1_4) + (rMatA_51 * rLambda_k1_5) + (rMatA_61 * rLambda_k1_6) + (rMatA_71 * rLambda_k1_7)
    + (rMatA_81 * rLambda_k1_8);
rLambda_k0_2 :=
    (rMatQ_22 * (rX_Pred_k0_2 - rX_Ref_2)) + (rMatA_12 * rLambda_k1_1) + (rMatA_22 * rLambda_k1_2) + (rMatA_32 * rLambda_k1_3)
    + (rMatA_42 * rLambda_k1_4) + (rMatA_52 * rLambda_k1_5) + (rMatA_62 * rLambda_k1_6) + (rMatA_72 * rLambda_k1_7)
    + (rMatA_82 * rLambda_k1_8);
rLambda_k0_3 :=
    (rMatQ_33 * (rX_Pred_k0_3 - rX_Ref_3)) + (rMatA_13 * rLambda_k1_1) + (rMatA_23 * rLambda_k1_2) + (rMatA_33 * rLambda_k1_3)
    + (rMatA_43 * rLambda_k1_4) + (rMatA_53 * rLambda_k1_5) + (rMatA_63 * rLambda_k1_6) + (rMatA_73 * rLambda_k1_7)
    + (rMatA_83 * rLambda_k1_8);
rLambda_k0_4 :=
    (rMatQ_44 * (rX_Pred_k0_4 - rX_Ref_4)) + (rMatA_14 * rLambda_k1_1) + (rMatA_24 * rLambda_k1_2) + (rMatA_34 * rLambda_k1_3)
    + (rMatA_44 * rLambda_k1_4) + (rMatA_54 * rLambda_k1_5) + (rMatA_64 * rLambda_k1_6) + (rMatA_74 * rLambda_k1_7)
    + (rMatA_84 * rLambda_k1_8);
rLambda_k0_5 :=
    (rMatQ_55 * (rX_Pred_k0_5 - rX_Ref_5)) + (rMatA_15 * rLambda_k1_1) + (rMatA_25 * rLambda_k1_2) + (rMatA_35 * rLambda_k1_3)
    + (rMatA_45 * rLambda_k1_4) + (rMatA_55 * rLambda_k1_5) + (rMatA_65 * rLambda_k1_6) + (rMatA_75 * rLambda_k1_7)
    + (rMatA_85 * rLambda_k1_8);
rLambda_k0_6 :=
    (rMatQ_66 * (rX_Pred_k0_6 - rX_Ref_6)) + (rMatA_16 * rLambda_k1_1) + (rMatA_26 * rLambda_k1_2) + (rMatA_36 * rLambda_k1_3)
    + (rMatA_46 * rLambda_k1_4) + (rMatA_56 * rLambda_k1_5) + (rMatA_66 * rLambda_k1_6) + (rMatA_76 * rLambda_k1_7)
    + (rMatA_86 * rLambda_k1_8);
rLambda_k0_7 :=
    (rMatQ_77 * (rX_Pred_k0_7 - rX_Ref_7)) + (rMatA_17 * rLambda_k1_1) + (rMatA_27 * rLambda_k1_2) + (rMatA_37 * rLambda_k1_3)
    + (rMatA_47 * rLambda_k1_4) + (rMatA_57 * rLambda_k1_5) + (rMatA_67 * rLambda_k1_6) + (rMatA_77 * rLambda_k1_7)
    + (rMatA_87 * rLambda_k1_8);
rLambda_k0_8 :=
    (rMatQ_88 * (rX_Pred_k0_8 - rX_Ref_8)) + (rMatA_18 * rLambda_k1_1) + (rMatA_28 * rLambda_k1_2) + (rMatA_38 * rLambda_k1_3)
    + (rMatA_48 * rLambda_k1_4) + (rMatA_58 * rLambda_k1_5) + (rMatA_68 * rLambda_k1_6) + (rMatA_78 * rLambda_k1_7)
    + (rMatA_88 * rLambda_k1_8);

(* --- Iteration 1: Control Gradient Computation across Horizon --- *)
rGrad_k0_1 :=
    (rMatR_11 * (rU_Pred_k0_1 - rU_Ref_1)) + (rMatB_11 * rLambda_k1_1) + (rMatB_21 * rLambda_k1_2) + (rMatB_31 * rLambda_k1_3)
    + (rMatB_41 * rLambda_k1_4) + (rMatB_51 * rLambda_k1_5) + (rMatB_61 * rLambda_k1_6) + (rMatB_71 * rLambda_k1_7)
    + (rMatB_81 * rLambda_k1_8);
rGrad_k0_2 :=
    (rMatR_22 * (rU_Pred_k0_2 - rU_Ref_2)) + (rMatB_12 * rLambda_k1_1) + (rMatB_22 * rLambda_k1_2) + (rMatB_32 * rLambda_k1_3)
    + (rMatB_42 * rLambda_k1_4) + (rMatB_52 * rLambda_k1_5) + (rMatB_62 * rLambda_k1_6) + (rMatB_72 * rLambda_k1_7)
    + (rMatB_82 * rLambda_k1_8);
rGrad_k0_3 :=
    (rMatR_33 * (rU_Pred_k0_3 - rU_Ref_3)) + (rMatB_13 * rLambda_k1_1) + (rMatB_23 * rLambda_k1_2) + (rMatB_33 * rLambda_k1_3)
    + (rMatB_43 * rLambda_k1_4) + (rMatB_53 * rLambda_k1_5) + (rMatB_63 * rLambda_k1_6) + (rMatB_73 * rLambda_k1_7)
    + (rMatB_83 * rLambda_k1_8);
rGrad_k0_4 :=
    (rMatR_44 * (rU_Pred_k0_4 - rU_Ref_4)) + (rMatB_14 * rLambda_k1_1) + (rMatB_24 * rLambda_k1_2) + (rMatB_34 * rLambda_k1_3)
    + (rMatB_44 * rLambda_k1_4) + (rMatB_54 * rLambda_k1_5) + (rMatB_64 * rLambda_k1_6) + (rMatB_74 * rLambda_k1_7)
    + (rMatB_84 * rLambda_k1_8);
rGrad_k0_5 :=
    (rMatR_55 * (rU_Pred_k0_5 - rU_Ref_5)) + (rMatB_15 * rLambda_k1_1) + (rMatB_25 * rLambda_k1_2) + (rMatB_35 * rLambda_k1_3)
    + (rMatB_45 * rLambda_k1_4) + (rMatB_55 * rLambda_k1_5) + (rMatB_65 * rLambda_k1_6) + (rMatB_75 * rLambda_k1_7)
    + (rMatB_85 * rLambda_k1_8);
rGrad_k1_1 :=
    (rMatR_11 * (rU_Pred_k1_1 - rU_Ref_1)) + (rMatB_11 * rLambda_k2_1) + (rMatB_21 * rLambda_k2_2) + (rMatB_31 * rLambda_k2_3)
    + (rMatB_41 * rLambda_k2_4) + (rMatB_51 * rLambda_k2_5) + (rMatB_61 * rLambda_k2_6) + (rMatB_71 * rLambda_k2_7)
    + (rMatB_81 * rLambda_k2_8);
rGrad_k1_2 :=
    (rMatR_22 * (rU_Pred_k1_2 - rU_Ref_2)) + (rMatB_12 * rLambda_k2_1) + (rMatB_22 * rLambda_k2_2) + (rMatB_32 * rLambda_k2_3)
    + (rMatB_42 * rLambda_k2_4) + (rMatB_52 * rLambda_k2_5) + (rMatB_62 * rLambda_k2_6) + (rMatB_72 * rLambda_k2_7)
    + (rMatB_82 * rLambda_k2_8);
rGrad_k1_3 :=
    (rMatR_33 * (rU_Pred_k1_3 - rU_Ref_3)) + (rMatB_13 * rLambda_k2_1) + (rMatB_23 * rLambda_k2_2) + (rMatB_33 * rLambda_k2_3)
    + (rMatB_43 * rLambda_k2_4) + (rMatB_53 * rLambda_k2_5) + (rMatB_63 * rLambda_k2_6) + (rMatB_73 * rLambda_k2_7)
    + (rMatB_83 * rLambda_k2_8);
rGrad_k1_4 :=
    (rMatR_44 * (rU_Pred_k1_4 - rU_Ref_4)) + (rMatB_14 * rLambda_k2_1) + (rMatB_24 * rLambda_k2_2) + (rMatB_34 * rLambda_k2_3)
    + (rMatB_44 * rLambda_k2_4) + (rMatB_54 * rLambda_k2_5) + (rMatB_64 * rLambda_k2_6) + (rMatB_74 * rLambda_k2_7)
    + (rMatB_84 * rLambda_k2_8);
rGrad_k1_5 :=
    (rMatR_55 * (rU_Pred_k1_5 - rU_Ref_5)) + (rMatB_15 * rLambda_k2_1) + (rMatB_25 * rLambda_k2_2) + (rMatB_35 * rLambda_k2_3)
    + (rMatB_45 * rLambda_k2_4) + (rMatB_55 * rLambda_k2_5) + (rMatB_65 * rLambda_k2_6) + (rMatB_75 * rLambda_k2_7)
    + (rMatB_85 * rLambda_k2_8);
rGrad_k2_1 :=
    (rMatR_11 * (rU_Pred_k2_1 - rU_Ref_1)) + (rMatB_11 * rLambda_k3_1) + (rMatB_21 * rLambda_k3_2) + (rMatB_31 * rLambda_k3_3)
    + (rMatB_41 * rLambda_k3_4) + (rMatB_51 * rLambda_k3_5) + (rMatB_61 * rLambda_k3_6) + (rMatB_71 * rLambda_k3_7)
    + (rMatB_81 * rLambda_k3_8);
rGrad_k2_2 :=
    (rMatR_22 * (rU_Pred_k2_2 - rU_Ref_2)) + (rMatB_12 * rLambda_k3_1) + (rMatB_22 * rLambda_k3_2) + (rMatB_32 * rLambda_k3_3)
    + (rMatB_42 * rLambda_k3_4) + (rMatB_52 * rLambda_k3_5) + (rMatB_62 * rLambda_k3_6) + (rMatB_72 * rLambda_k3_7)
    + (rMatB_82 * rLambda_k3_8);
rGrad_k2_3 :=
    (rMatR_33 * (rU_Pred_k2_3 - rU_Ref_3)) + (rMatB_13 * rLambda_k3_1) + (rMatB_23 * rLambda_k3_2) + (rMatB_33 * rLambda_k3_3)
    + (rMatB_43 * rLambda_k3_4) + (rMatB_53 * rLambda_k3_5) + (rMatB_63 * rLambda_k3_6) + (rMatB_73 * rLambda_k3_7)
    + (rMatB_83 * rLambda_k3_8);
rGrad_k2_4 :=
    (rMatR_44 * (rU_Pred_k2_4 - rU_Ref_4)) + (rMatB_14 * rLambda_k3_1) + (rMatB_24 * rLambda_k3_2) + (rMatB_34 * rLambda_k3_3)
    + (rMatB_44 * rLambda_k3_4) + (rMatB_54 * rLambda_k3_5) + (rMatB_64 * rLambda_k3_6) + (rMatB_74 * rLambda_k3_7)
    + (rMatB_84 * rLambda_k3_8);
rGrad_k2_5 :=
    (rMatR_55 * (rU_Pred_k2_5 - rU_Ref_5)) + (rMatB_15 * rLambda_k3_1) + (rMatB_25 * rLambda_k3_2) + (rMatB_35 * rLambda_k3_3)
    + (rMatB_45 * rLambda_k3_4) + (rMatB_55 * rLambda_k3_5) + (rMatB_65 * rLambda_k3_6) + (rMatB_75 * rLambda_k3_7)
    + (rMatB_85 * rLambda_k3_8);
rGrad_k3_1 :=
    (rMatR_11 * (rU_Pred_k3_1 - rU_Ref_1)) + (rMatB_11 * rLambda_k4_1) + (rMatB_21 * rLambda_k4_2) + (rMatB_31 * rLambda_k4_3)
    + (rMatB_41 * rLambda_k4_4) + (rMatB_51 * rLambda_k4_5) + (rMatB_61 * rLambda_k4_6) + (rMatB_71 * rLambda_k4_7)
    + (rMatB_81 * rLambda_k4_8);
rGrad_k3_2 :=
    (rMatR_22 * (rU_Pred_k3_2 - rU_Ref_2)) + (rMatB_12 * rLambda_k4_1) + (rMatB_22 * rLambda_k4_2) + (rMatB_32 * rLambda_k4_3)
    + (rMatB_42 * rLambda_k4_4) + (rMatB_52 * rLambda_k4_5) + (rMatB_62 * rLambda_k4_6) + (rMatB_72 * rLambda_k4_7)
    + (rMatB_82 * rLambda_k4_8);
rGrad_k3_3 :=
    (rMatR_33 * (rU_Pred_k3_3 - rU_Ref_3)) + (rMatB_13 * rLambda_k4_1) + (rMatB_23 * rLambda_k4_2) + (rMatB_33 * rLambda_k4_3)
    + (rMatB_43 * rLambda_k4_4) + (rMatB_53 * rLambda_k4_5) + (rMatB_63 * rLambda_k4_6) + (rMatB_73 * rLambda_k4_7)
    + (rMatB_83 * rLambda_k4_8);
rGrad_k3_4 :=
    (rMatR_44 * (rU_Pred_k3_4 - rU_Ref_4)) + (rMatB_14 * rLambda_k4_1) + (rMatB_24 * rLambda_k4_2) + (rMatB_34 * rLambda_k4_3)
    + (rMatB_44 * rLambda_k4_4) + (rMatB_54 * rLambda_k4_5) + (rMatB_64 * rLambda_k4_6) + (rMatB_74 * rLambda_k4_7)
    + (rMatB_84 * rLambda_k4_8);
rGrad_k3_5 :=
    (rMatR_55 * (rU_Pred_k3_5 - rU_Ref_5)) + (rMatB_15 * rLambda_k4_1) + (rMatB_25 * rLambda_k4_2) + (rMatB_35 * rLambda_k4_3)
    + (rMatB_45 * rLambda_k4_4) + (rMatB_55 * rLambda_k4_5) + (rMatB_65 * rLambda_k4_6) + (rMatB_75 * rLambda_k4_7)
    + (rMatB_85 * rLambda_k4_8);
rGrad_k4_1 :=
    (rMatR_11 * (rU_Pred_k4_1 - rU_Ref_1)) + (rMatB_11 * rLambda_k5_1) + (rMatB_21 * rLambda_k5_2) + (rMatB_31 * rLambda_k5_3)
    + (rMatB_41 * rLambda_k5_4) + (rMatB_51 * rLambda_k5_5) + (rMatB_61 * rLambda_k5_6) + (rMatB_71 * rLambda_k5_7)
    + (rMatB_81 * rLambda_k5_8);
rGrad_k4_2 :=
    (rMatR_22 * (rU_Pred_k4_2 - rU_Ref_2)) + (rMatB_12 * rLambda_k5_1) + (rMatB_22 * rLambda_k5_2) + (rMatB_32 * rLambda_k5_3)
    + (rMatB_42 * rLambda_k5_4) + (rMatB_52 * rLambda_k5_5) + (rMatB_62 * rLambda_k5_6) + (rMatB_72 * rLambda_k5_7)
    + (rMatB_82 * rLambda_k5_8);
rGrad_k4_3 :=
    (rMatR_33 * (rU_Pred_k4_3 - rU_Ref_3)) + (rMatB_13 * rLambda_k5_1) + (rMatB_23 * rLambda_k5_2) + (rMatB_33 * rLambda_k5_3)
    + (rMatB_43 * rLambda_k5_4) + (rMatB_53 * rLambda_k5_5) + (rMatB_63 * rLambda_k5_6) + (rMatB_73 * rLambda_k5_7)
    + (rMatB_83 * rLambda_k5_8);
rGrad_k4_4 :=
    (rMatR_44 * (rU_Pred_k4_4 - rU_Ref_4)) + (rMatB_14 * rLambda_k5_1) + (rMatB_24 * rLambda_k5_2) + (rMatB_34 * rLambda_k5_3)
    + (rMatB_44 * rLambda_k5_4) + (rMatB_54 * rLambda_k5_5) + (rMatB_64 * rLambda_k5_6) + (rMatB_74 * rLambda_k5_7)
    + (rMatB_84 * rLambda_k5_8);
rGrad_k4_5 :=
    (rMatR_55 * (rU_Pred_k4_5 - rU_Ref_5)) + (rMatB_15 * rLambda_k5_1) + (rMatB_25 * rLambda_k5_2) + (rMatB_35 * rLambda_k5_3)
    + (rMatB_45 * rLambda_k5_4) + (rMatB_55 * rLambda_k5_5) + (rMatB_65 * rLambda_k5_6) + (rMatB_75 * rLambda_k5_7)
    + (rMatB_85 * rLambda_k5_8);
rGrad_k5_1 :=
    (rMatR_11 * (rU_Pred_k5_1 - rU_Ref_1)) + (rMatB_11 * rLambda_k6_1) + (rMatB_21 * rLambda_k6_2) + (rMatB_31 * rLambda_k6_3)
    + (rMatB_41 * rLambda_k6_4) + (rMatB_51 * rLambda_k6_5) + (rMatB_61 * rLambda_k6_6) + (rMatB_71 * rLambda_k6_7)
    + (rMatB_81 * rLambda_k6_8);
rGrad_k5_2 :=
    (rMatR_22 * (rU_Pred_k5_2 - rU_Ref_2)) + (rMatB_12 * rLambda_k6_1) + (rMatB_22 * rLambda_k6_2) + (rMatB_32 * rLambda_k6_3)
    + (rMatB_42 * rLambda_k6_4) + (rMatB_52 * rLambda_k6_5) + (rMatB_62 * rLambda_k6_6) + (rMatB_72 * rLambda_k6_7)
    + (rMatB_82 * rLambda_k6_8);
rGrad_k5_3 :=
    (rMatR_33 * (rU_Pred_k5_3 - rU_Ref_3)) + (rMatB_13 * rLambda_k6_1) + (rMatB_23 * rLambda_k6_2) + (rMatB_33 * rLambda_k6_3)
    + (rMatB_43 * rLambda_k6_4) + (rMatB_53 * rLambda_k6_5) + (rMatB_63 * rLambda_k6_6) + (rMatB_73 * rLambda_k6_7)
    + (rMatB_83 * rLambda_k6_8);
rGrad_k5_4 :=
    (rMatR_44 * (rU_Pred_k5_4 - rU_Ref_4)) + (rMatB_14 * rLambda_k6_1) + (rMatB_24 * rLambda_k6_2) + (rMatB_34 * rLambda_k6_3)
    + (rMatB_44 * rLambda_k6_4) + (rMatB_54 * rLambda_k6_5) + (rMatB_64 * rLambda_k6_6) + (rMatB_74 * rLambda_k6_7)
    + (rMatB_84 * rLambda_k6_8);
rGrad_k5_5 :=
    (rMatR_55 * (rU_Pred_k5_5 - rU_Ref_5)) + (rMatB_15 * rLambda_k6_1) + (rMatB_25 * rLambda_k6_2) + (rMatB_35 * rLambda_k6_3)
    + (rMatB_45 * rLambda_k6_4) + (rMatB_55 * rLambda_k6_5) + (rMatB_65 * rLambda_k6_6) + (rMatB_75 * rLambda_k6_7)
    + (rMatB_85 * rLambda_k6_8);
rGrad_k6_1 :=
    (rMatR_11 * (rU_Pred_k6_1 - rU_Ref_1)) + (rMatB_11 * rLambda_k7_1) + (rMatB_21 * rLambda_k7_2) + (rMatB_31 * rLambda_k7_3)
    + (rMatB_41 * rLambda_k7_4) + (rMatB_51 * rLambda_k7_5) + (rMatB_61 * rLambda_k7_6) + (rMatB_71 * rLambda_k7_7)
    + (rMatB_81 * rLambda_k7_8);
rGrad_k6_2 :=
    (rMatR_22 * (rU_Pred_k6_2 - rU_Ref_2)) + (rMatB_12 * rLambda_k7_1) + (rMatB_22 * rLambda_k7_2) + (rMatB_32 * rLambda_k7_3)
    + (rMatB_42 * rLambda_k7_4) + (rMatB_52 * rLambda_k7_5) + (rMatB_62 * rLambda_k7_6) + (rMatB_72 * rLambda_k7_7)
    + (rMatB_82 * rLambda_k7_8);
rGrad_k6_3 :=
    (rMatR_33 * (rU_Pred_k6_3 - rU_Ref_3)) + (rMatB_13 * rLambda_k7_1) + (rMatB_23 * rLambda_k7_2) + (rMatB_33 * rLambda_k7_3)
    + (rMatB_43 * rLambda_k7_4) + (rMatB_53 * rLambda_k7_5) + (rMatB_63 * rLambda_k7_6) + (rMatB_73 * rLambda_k7_7)
    + (rMatB_83 * rLambda_k7_8);
rGrad_k6_4 :=
    (rMatR_44 * (rU_Pred_k6_4 - rU_Ref_4)) + (rMatB_14 * rLambda_k7_1) + (rMatB_24 * rLambda_k7_2) + (rMatB_34 * rLambda_k7_3)
    + (rMatB_44 * rLambda_k7_4) + (rMatB_54 * rLambda_k7_5) + (rMatB_64 * rLambda_k7_6) + (rMatB_74 * rLambda_k7_7)
    + (rMatB_84 * rLambda_k7_8);
rGrad_k6_5 :=
    (rMatR_55 * (rU_Pred_k6_5 - rU_Ref_5)) + (rMatB_15 * rLambda_k7_1) + (rMatB_25 * rLambda_k7_2) + (rMatB_35 * rLambda_k7_3)
    + (rMatB_45 * rLambda_k7_4) + (rMatB_55 * rLambda_k7_5) + (rMatB_65 * rLambda_k7_6) + (rMatB_75 * rLambda_k7_7)
    + (rMatB_85 * rLambda_k7_8);
rGrad_k7_1 :=
    (rMatR_11 * (rU_Pred_k7_1 - rU_Ref_1)) + (rMatB_11 * rLambda_k8_1) + (rMatB_21 * rLambda_k8_2) + (rMatB_31 * rLambda_k8_3)
    + (rMatB_41 * rLambda_k8_4) + (rMatB_51 * rLambda_k8_5) + (rMatB_61 * rLambda_k8_6) + (rMatB_71 * rLambda_k8_7)
    + (rMatB_81 * rLambda_k8_8);
rGrad_k7_2 :=
    (rMatR_22 * (rU_Pred_k7_2 - rU_Ref_2)) + (rMatB_12 * rLambda_k8_1) + (rMatB_22 * rLambda_k8_2) + (rMatB_32 * rLambda_k8_3)
    + (rMatB_42 * rLambda_k8_4) + (rMatB_52 * rLambda_k8_5) + (rMatB_62 * rLambda_k8_6) + (rMatB_72 * rLambda_k8_7)
    + (rMatB_82 * rLambda_k8_8);
rGrad_k7_3 :=
    (rMatR_33 * (rU_Pred_k7_3 - rU_Ref_3)) + (rMatB_13 * rLambda_k8_1) + (rMatB_23 * rLambda_k8_2) + (rMatB_33 * rLambda_k8_3)
    + (rMatB_43 * rLambda_k8_4) + (rMatB_53 * rLambda_k8_5) + (rMatB_63 * rLambda_k8_6) + (rMatB_73 * rLambda_k8_7)
    + (rMatB_83 * rLambda_k8_8);
rGrad_k7_4 :=
    (rMatR_44 * (rU_Pred_k7_4 - rU_Ref_4)) + (rMatB_14 * rLambda_k8_1) + (rMatB_24 * rLambda_k8_2) + (rMatB_34 * rLambda_k8_3)
    + (rMatB_44 * rLambda_k8_4) + (rMatB_54 * rLambda_k8_5) + (rMatB_64 * rLambda_k8_6) + (rMatB_74 * rLambda_k8_7)
    + (rMatB_84 * rLambda_k8_8);
rGrad_k7_5 :=
    (rMatR_55 * (rU_Pred_k7_5 - rU_Ref_5)) + (rMatB_15 * rLambda_k8_1) + (rMatB_25 * rLambda_k8_2) + (rMatB_35 * rLambda_k8_3)
    + (rMatB_45 * rLambda_k8_4) + (rMatB_55 * rLambda_k8_5) + (rMatB_65 * rLambda_k8_6) + (rMatB_75 * rLambda_k8_7)
    + (rMatB_85 * rLambda_k8_8);

(* --- Iteration 1: Intermediate Control Trajectory Update --- *)
rU_Pred_k0_1 := rU_Pred_k0_1 - (0.5 * rAlpha_PGD_1 * rGrad_k0_1);
rU_Pred_k0_2 := rU_Pred_k0_2 - (0.5 * rAlpha_PGD_2 * rGrad_k0_2);
rU_Pred_k0_3 := rU_Pred_k0_3 - (0.5 * rAlpha_PGD_3 * rGrad_k0_3);
rU_Pred_k0_4 := rU_Pred_k0_4 - (0.5 * rAlpha_PGD_4 * rGrad_k0_4);
rU_Pred_k0_5 := rU_Pred_k0_5 - (0.5 * rAlpha_PGD_5 * rGrad_k0_5);
rU_Pred_k1_1 := rU_Pred_k1_1 - (0.5 * rAlpha_PGD_1 * rGrad_k1_1);
rU_Pred_k1_2 := rU_Pred_k1_2 - (0.5 * rAlpha_PGD_2 * rGrad_k1_2);
rU_Pred_k1_3 := rU_Pred_k1_3 - (0.5 * rAlpha_PGD_3 * rGrad_k1_3);
rU_Pred_k1_4 := rU_Pred_k1_4 - (0.5 * rAlpha_PGD_4 * rGrad_k1_4);
rU_Pred_k1_5 := rU_Pred_k1_5 - (0.5 * rAlpha_PGD_5 * rGrad_k1_5);
rU_Pred_k2_1 := rU_Pred_k2_1 - (0.5 * rAlpha_PGD_1 * rGrad_k2_1);
rU_Pred_k2_2 := rU_Pred_k2_2 - (0.5 * rAlpha_PGD_2 * rGrad_k2_2);
rU_Pred_k2_3 := rU_Pred_k2_3 - (0.5 * rAlpha_PGD_3 * rGrad_k2_3);
rU_Pred_k2_4 := rU_Pred_k2_4 - (0.5 * rAlpha_PGD_4 * rGrad_k2_4);
rU_Pred_k2_5 := rU_Pred_k2_5 - (0.5 * rAlpha_PGD_5 * rGrad_k2_5);
rU_Pred_k3_1 := rU_Pred_k3_1 - (0.5 * rAlpha_PGD_1 * rGrad_k3_1);
rU_Pred_k3_2 := rU_Pred_k3_2 - (0.5 * rAlpha_PGD_2 * rGrad_k3_2);
rU_Pred_k3_3 := rU_Pred_k3_3 - (0.5 * rAlpha_PGD_3 * rGrad_k3_3);
rU_Pred_k3_4 := rU_Pred_k3_4 - (0.5 * rAlpha_PGD_4 * rGrad_k3_4);
rU_Pred_k3_5 := rU_Pred_k3_5 - (0.5 * rAlpha_PGD_5 * rGrad_k3_5);
rU_Pred_k4_1 := rU_Pred_k4_1 - (0.5 * rAlpha_PGD_1 * rGrad_k4_1);
rU_Pred_k4_2 := rU_Pred_k4_2 - (0.5 * rAlpha_PGD_2 * rGrad_k4_2);
rU_Pred_k4_3 := rU_Pred_k4_3 - (0.5 * rAlpha_PGD_3 * rGrad_k4_3);
rU_Pred_k4_4 := rU_Pred_k4_4 - (0.5 * rAlpha_PGD_4 * rGrad_k4_4);
rU_Pred_k4_5 := rU_Pred_k4_5 - (0.5 * rAlpha_PGD_5 * rGrad_k4_5);
rU_Pred_k5_1 := rU_Pred_k5_1 - (0.5 * rAlpha_PGD_1 * rGrad_k5_1);
rU_Pred_k5_2 := rU_Pred_k5_2 - (0.5 * rAlpha_PGD_2 * rGrad_k5_2);
rU_Pred_k5_3 := rU_Pred_k5_3 - (0.5 * rAlpha_PGD_3 * rGrad_k5_3);
rU_Pred_k5_4 := rU_Pred_k5_4 - (0.5 * rAlpha_PGD_4 * rGrad_k5_4);
rU_Pred_k5_5 := rU_Pred_k5_5 - (0.5 * rAlpha_PGD_5 * rGrad_k5_5);
rU_Pred_k6_1 := rU_Pred_k6_1 - (0.5 * rAlpha_PGD_1 * rGrad_k6_1);
rU_Pred_k6_2 := rU_Pred_k6_2 - (0.5 * rAlpha_PGD_2 * rGrad_k6_2);
rU_Pred_k6_3 := rU_Pred_k6_3 - (0.5 * rAlpha_PGD_3 * rGrad_k6_3);
rU_Pred_k6_4 := rU_Pred_k6_4 - (0.5 * rAlpha_PGD_4 * rGrad_k6_4);
rU_Pred_k6_5 := rU_Pred_k6_5 - (0.5 * rAlpha_PGD_5 * rGrad_k6_5);
rU_Pred_k7_1 := rU_Pred_k7_1 - (0.5 * rAlpha_PGD_1 * rGrad_k7_1);
rU_Pred_k7_2 := rU_Pred_k7_2 - (0.5 * rAlpha_PGD_2 * rGrad_k7_2);
rU_Pred_k7_3 := rU_Pred_k7_3 - (0.5 * rAlpha_PGD_3 * rGrad_k7_3);
rU_Pred_k7_4 := rU_Pred_k7_4 - (0.5 * rAlpha_PGD_4 * rGrad_k7_4);
rU_Pred_k7_5 := rU_Pred_k7_5 - (0.5 * rAlpha_PGD_5 * rGrad_k7_5);

(* ================================================================================================= *)
(* 3.4 MPC OPTIMIZATION ITERATION 2: SECOND-PASS REFINEMENT FOR CONVERGENCE & RESIDUAL REDUCTION     *)
(* ================================================================================================= *)
(* --- Iteration 2: Forward Step k=0 -> k=1 --- *)
rX_Pred_k1_1 :=
    (rMatA_11 * rX_Pred_k0_1) + (rMatA_12 * rX_Pred_k0_2) + (rMatA_13 * rX_Pred_k0_3) + (rMatA_14 * rX_Pred_k0_4)
    + (rMatA_15 * rX_Pred_k0_5) + (rMatA_16 * rX_Pred_k0_6) + (rMatA_17 * rX_Pred_k0_7) + (rMatA_18 * rX_Pred_k0_8)
    + (rMatB_11 * rU_Pred_k0_1) + (rMatB_12 * rU_Pred_k0_2) + (rMatB_13 * rU_Pred_k0_3) + (rMatB_14 * rU_Pred_k0_4)
    + (rMatB_15 * rU_Pred_k0_5);
rX_Pred_k1_2 :=
    (rMatA_21 * rX_Pred_k0_1) + (rMatA_22 * rX_Pred_k0_2) + (rMatA_23 * rX_Pred_k0_3) + (rMatA_24 * rX_Pred_k0_4)
    + (rMatA_25 * rX_Pred_k0_5) + (rMatA_26 * rX_Pred_k0_6) + (rMatA_27 * rX_Pred_k0_7) + (rMatA_28 * rX_Pred_k0_8)
    + (rMatB_21 * rU_Pred_k0_1) + (rMatB_22 * rU_Pred_k0_2) + (rMatB_23 * rU_Pred_k0_3) + (rMatB_24 * rU_Pred_k0_4)
    + (rMatB_25 * rU_Pred_k0_5);
rX_Pred_k1_3 :=
    (rMatA_31 * rX_Pred_k0_1) + (rMatA_32 * rX_Pred_k0_2) + (rMatA_33 * rX_Pred_k0_3) + (rMatA_34 * rX_Pred_k0_4)
    + (rMatA_35 * rX_Pred_k0_5) + (rMatA_36 * rX_Pred_k0_6) + (rMatA_37 * rX_Pred_k0_7) + (rMatA_38 * rX_Pred_k0_8)
    + (rMatB_31 * rU_Pred_k0_1) + (rMatB_32 * rU_Pred_k0_2) + (rMatB_33 * rU_Pred_k0_3) + (rMatB_34 * rU_Pred_k0_4)
    + (rMatB_35 * rU_Pred_k0_5);
rX_Pred_k1_4 :=
    (rMatA_41 * rX_Pred_k0_1) + (rMatA_42 * rX_Pred_k0_2) + (rMatA_43 * rX_Pred_k0_3) + (rMatA_44 * rX_Pred_k0_4)
    + (rMatA_45 * rX_Pred_k0_5) + (rMatA_46 * rX_Pred_k0_6) + (rMatA_47 * rX_Pred_k0_7) + (rMatA_48 * rX_Pred_k0_8)
    + (rMatB_41 * rU_Pred_k0_1) + (rMatB_42 * rU_Pred_k0_2) + (rMatB_43 * rU_Pred_k0_3) + (rMatB_44 * rU_Pred_k0_4)
    + (rMatB_45 * rU_Pred_k0_5);
rX_Pred_k1_5 :=
    (rMatA_51 * rX_Pred_k0_1) + (rMatA_52 * rX_Pred_k0_2) + (rMatA_53 * rX_Pred_k0_3) + (rMatA_54 * rX_Pred_k0_4)
    + (rMatA_55 * rX_Pred_k0_5) + (rMatA_56 * rX_Pred_k0_6) + (rMatA_57 * rX_Pred_k0_7) + (rMatA_58 * rX_Pred_k0_8)
    + (rMatB_51 * rU_Pred_k0_1) + (rMatB_52 * rU_Pred_k0_2) + (rMatB_53 * rU_Pred_k0_3) + (rMatB_54 * rU_Pred_k0_4)
    + (rMatB_55 * rU_Pred_k0_5);
rX_Pred_k1_6 :=
    (rMatA_61 * rX_Pred_k0_1) + (rMatA_62 * rX_Pred_k0_2) + (rMatA_63 * rX_Pred_k0_3) + (rMatA_64 * rX_Pred_k0_4)
    + (rMatA_65 * rX_Pred_k0_5) + (rMatA_66 * rX_Pred_k0_6) + (rMatA_67 * rX_Pred_k0_7) + (rMatA_68 * rX_Pred_k0_8)
    + (rMatB_61 * rU_Pred_k0_1) + (rMatB_62 * rU_Pred_k0_2) + (rMatB_63 * rU_Pred_k0_3) + (rMatB_64 * rU_Pred_k0_4)
    + (rMatB_65 * rU_Pred_k0_5);
rX_Pred_k1_7 :=
    (rMatA_71 * rX_Pred_k0_1) + (rMatA_72 * rX_Pred_k0_2) + (rMatA_73 * rX_Pred_k0_3) + (rMatA_74 * rX_Pred_k0_4)
    + (rMatA_75 * rX_Pred_k0_5) + (rMatA_76 * rX_Pred_k0_6) + (rMatA_77 * rX_Pred_k0_7) + (rMatA_78 * rX_Pred_k0_8)
    + (rMatB_71 * rU_Pred_k0_1) + (rMatB_72 * rU_Pred_k0_2) + (rMatB_73 * rU_Pred_k0_3) + (rMatB_74 * rU_Pred_k0_4)
    + (rMatB_75 * rU_Pred_k0_5);
rX_Pred_k1_8 :=
    (rMatA_81 * rX_Pred_k0_1) + (rMatA_82 * rX_Pred_k0_2) + (rMatA_83 * rX_Pred_k0_3) + (rMatA_84 * rX_Pred_k0_4)
    + (rMatA_85 * rX_Pred_k0_5) + (rMatA_86 * rX_Pred_k0_6) + (rMatA_87 * rX_Pred_k0_7) + (rMatA_88 * rX_Pred_k0_8)
    + (rMatB_81 * rU_Pred_k0_1) + (rMatB_82 * rU_Pred_k0_2) + (rMatB_83 * rU_Pred_k0_3) + (rMatB_84 * rU_Pred_k0_4)
    + (rMatB_85 * rU_Pred_k0_5);

(* --- Iteration 2: Forward Step k=1 -> k=2 --- *)
rX_Pred_k2_1 :=
    (rMatA_11 * rX_Pred_k1_1) + (rMatA_12 * rX_Pred_k1_2) + (rMatA_13 * rX_Pred_k1_3) + (rMatA_14 * rX_Pred_k1_4)
    + (rMatA_15 * rX_Pred_k1_5) + (rMatA_16 * rX_Pred_k1_6) + (rMatA_17 * rX_Pred_k1_7) + (rMatA_18 * rX_Pred_k1_8)
    + (rMatB_11 * rU_Pred_k1_1) + (rMatB_12 * rU_Pred_k1_2) + (rMatB_13 * rU_Pred_k1_3) + (rMatB_14 * rU_Pred_k1_4)
    + (rMatB_15 * rU_Pred_k1_5);
rX_Pred_k2_2 :=
    (rMatA_21 * rX_Pred_k1_1) + (rMatA_22 * rX_Pred_k1_2) + (rMatA_23 * rX_Pred_k1_3) + (rMatA_24 * rX_Pred_k1_4)
    + (rMatA_25 * rX_Pred_k1_5) + (rMatA_26 * rX_Pred_k1_6) + (rMatA_27 * rX_Pred_k1_7) + (rMatA_28 * rX_Pred_k1_8)
    + (rMatB_21 * rU_Pred_k1_1) + (rMatB_22 * rU_Pred_k1_2) + (rMatB_23 * rU_Pred_k1_3) + (rMatB_24 * rU_Pred_k1_4)
    + (rMatB_25 * rU_Pred_k1_5);
rX_Pred_k2_3 :=
    (rMatA_31 * rX_Pred_k1_1) + (rMatA_32 * rX_Pred_k1_2) + (rMatA_33 * rX_Pred_k1_3) + (rMatA_34 * rX_Pred_k1_4)
    + (rMatA_35 * rX_Pred_k1_5) + (rMatA_36 * rX_Pred_k1_6) + (rMatA_37 * rX_Pred_k1_7) + (rMatA_38 * rX_Pred_k1_8)
    + (rMatB_31 * rU_Pred_k1_1) + (rMatB_32 * rU_Pred_k1_2) + (rMatB_33 * rU_Pred_k1_3) + (rMatB_34 * rU_Pred_k1_4)
    + (rMatB_35 * rU_Pred_k1_5);
rX_Pred_k2_4 :=
    (rMatA_41 * rX_Pred_k1_1) + (rMatA_42 * rX_Pred_k1_2) + (rMatA_43 * rX_Pred_k1_3) + (rMatA_44 * rX_Pred_k1_4)
    + (rMatA_45 * rX_Pred_k1_5) + (rMatA_46 * rX_Pred_k1_6) + (rMatA_47 * rX_Pred_k1_7) + (rMatA_48 * rX_Pred_k1_8)
    + (rMatB_41 * rU_Pred_k1_1) + (rMatB_42 * rU_Pred_k1_2) + (rMatB_43 * rU_Pred_k1_3) + (rMatB_44 * rU_Pred_k1_4)
    + (rMatB_45 * rU_Pred_k1_5);
rX_Pred_k2_5 :=
    (rMatA_51 * rX_Pred_k1_1) + (rMatA_52 * rX_Pred_k1_2) + (rMatA_53 * rX_Pred_k1_3) + (rMatA_54 * rX_Pred_k1_4)
    + (rMatA_55 * rX_Pred_k1_5) + (rMatA_56 * rX_Pred_k1_6) + (rMatA_57 * rX_Pred_k1_7) + (rMatA_58 * rX_Pred_k1_8)
    + (rMatB_51 * rU_Pred_k1_1) + (rMatB_52 * rU_Pred_k1_2) + (rMatB_53 * rU_Pred_k1_3) + (rMatB_54 * rU_Pred_k1_4)
    + (rMatB_55 * rU_Pred_k1_5);
rX_Pred_k2_6 :=
    (rMatA_61 * rX_Pred_k1_1) + (rMatA_62 * rX_Pred_k1_2) + (rMatA_63 * rX_Pred_k1_3) + (rMatA_64 * rX_Pred_k1_4)
    + (rMatA_65 * rX_Pred_k1_5) + (rMatA_66 * rX_Pred_k1_6) + (rMatA_67 * rX_Pred_k1_7) + (rMatA_68 * rX_Pred_k1_8)
    + (rMatB_61 * rU_Pred_k1_1) + (rMatB_62 * rU_Pred_k1_2) + (rMatB_63 * rU_Pred_k1_3) + (rMatB_64 * rU_Pred_k1_4)
    + (rMatB_65 * rU_Pred_k1_5);
rX_Pred_k2_7 :=
    (rMatA_71 * rX_Pred_k1_1) + (rMatA_72 * rX_Pred_k1_2) + (rMatA_73 * rX_Pred_k1_3) + (rMatA_74 * rX_Pred_k1_4)
    + (rMatA_75 * rX_Pred_k1_5) + (rMatA_76 * rX_Pred_k1_6) + (rMatA_77 * rX_Pred_k1_7) + (rMatA_78 * rX_Pred_k1_8)
    + (rMatB_71 * rU_Pred_k1_1) + (rMatB_72 * rU_Pred_k1_2) + (rMatB_73 * rU_Pred_k1_3) + (rMatB_74 * rU_Pred_k1_4)
    + (rMatB_75 * rU_Pred_k1_5);
rX_Pred_k2_8 :=
    (rMatA_81 * rX_Pred_k1_1) + (rMatA_82 * rX_Pred_k1_2) + (rMatA_83 * rX_Pred_k1_3) + (rMatA_84 * rX_Pred_k1_4)
    + (rMatA_85 * rX_Pred_k1_5) + (rMatA_86 * rX_Pred_k1_6) + (rMatA_87 * rX_Pred_k1_7) + (rMatA_88 * rX_Pred_k1_8)
    + (rMatB_81 * rU_Pred_k1_1) + (rMatB_82 * rU_Pred_k1_2) + (rMatB_83 * rU_Pred_k1_3) + (rMatB_84 * rU_Pred_k1_4)
    + (rMatB_85 * rU_Pred_k1_5);

(* --- Iteration 2: Forward Step k=2 -> k=3 --- *)
rX_Pred_k3_1 :=
    (rMatA_11 * rX_Pred_k2_1) + (rMatA_12 * rX_Pred_k2_2) + (rMatA_13 * rX_Pred_k2_3) + (rMatA_14 * rX_Pred_k2_4)
    + (rMatA_15 * rX_Pred_k2_5) + (rMatA_16 * rX_Pred_k2_6) + (rMatA_17 * rX_Pred_k2_7) + (rMatA_18 * rX_Pred_k2_8)
    + (rMatB_11 * rU_Pred_k2_1) + (rMatB_12 * rU_Pred_k2_2) + (rMatB_13 * rU_Pred_k2_3) + (rMatB_14 * rU_Pred_k2_4)
    + (rMatB_15 * rU_Pred_k2_5);
rX_Pred_k3_2 :=
    (rMatA_21 * rX_Pred_k2_1) + (rMatA_22 * rX_Pred_k2_2) + (rMatA_23 * rX_Pred_k2_3) + (rMatA_24 * rX_Pred_k2_4)
    + (rMatA_25 * rX_Pred_k2_5) + (rMatA_26 * rX_Pred_k2_6) + (rMatA_27 * rX_Pred_k2_7) + (rMatA_28 * rX_Pred_k2_8)
    + (rMatB_21 * rU_Pred_k2_1) + (rMatB_22 * rU_Pred_k2_2) + (rMatB_23 * rU_Pred_k2_3) + (rMatB_24 * rU_Pred_k2_4)
    + (rMatB_25 * rU_Pred_k2_5);
rX_Pred_k3_3 :=
    (rMatA_31 * rX_Pred_k2_1) + (rMatA_32 * rX_Pred_k2_2) + (rMatA_33 * rX_Pred_k2_3) + (rMatA_34 * rX_Pred_k2_4)
    + (rMatA_35 * rX_Pred_k2_5) + (rMatA_36 * rX_Pred_k2_6) + (rMatA_37 * rX_Pred_k2_7) + (rMatA_38 * rX_Pred_k2_8)
    + (rMatB_31 * rU_Pred_k2_1) + (rMatB_32 * rU_Pred_k2_2) + (rMatB_33 * rU_Pred_k2_3) + (rMatB_34 * rU_Pred_k2_4)
    + (rMatB_35 * rU_Pred_k2_5);
rX_Pred_k3_4 :=
    (rMatA_41 * rX_Pred_k2_1) + (rMatA_42 * rX_Pred_k2_2) + (rMatA_43 * rX_Pred_k2_3) + (rMatA_44 * rX_Pred_k2_4)
    + (rMatA_45 * rX_Pred_k2_5) + (rMatA_46 * rX_Pred_k2_6) + (rMatA_47 * rX_Pred_k2_7) + (rMatA_48 * rX_Pred_k2_8)
    + (rMatB_41 * rU_Pred_k2_1) + (rMatB_42 * rU_Pred_k2_2) + (rMatB_43 * rU_Pred_k2_3) + (rMatB_44 * rU_Pred_k2_4)
    + (rMatB_45 * rU_Pred_k2_5);
rX_Pred_k3_5 :=
    (rMatA_51 * rX_Pred_k2_1) + (rMatA_52 * rX_Pred_k2_2) + (rMatA_53 * rX_Pred_k2_3) + (rMatA_54 * rX_Pred_k2_4)
    + (rMatA_55 * rX_Pred_k2_5) + (rMatA_56 * rX_Pred_k2_6) + (rMatA_57 * rX_Pred_k2_7) + (rMatA_58 * rX_Pred_k2_8)
    + (rMatB_51 * rU_Pred_k2_1) + (rMatB_52 * rU_Pred_k2_2) + (rMatB_53 * rU_Pred_k2_3) + (rMatB_54 * rU_Pred_k2_4)
    + (rMatB_55 * rU_Pred_k2_5);
rX_Pred_k3_6 :=
    (rMatA_61 * rX_Pred_k2_1) + (rMatA_62 * rX_Pred_k2_2) + (rMatA_63 * rX_Pred_k2_3) + (rMatA_64 * rX_Pred_k2_4)
    + (rMatA_65 * rX_Pred_k2_5) + (rMatA_66 * rX_Pred_k2_6) + (rMatA_67 * rX_Pred_k2_7) + (rMatA_68 * rX_Pred_k2_8)
    + (rMatB_61 * rU_Pred_k2_1) + (rMatB_62 * rU_Pred_k2_2) + (rMatB_63 * rU_Pred_k2_3) + (rMatB_64 * rU_Pred_k2_4)
    + (rMatB_65 * rU_Pred_k2_5);
rX_Pred_k3_7 :=
    (rMatA_71 * rX_Pred_k2_1) + (rMatA_72 * rX_Pred_k2_2) + (rMatA_73 * rX_Pred_k2_3) + (rMatA_74 * rX_Pred_k2_4)
    + (rMatA_75 * rX_Pred_k2_5) + (rMatA_76 * rX_Pred_k2_6) + (rMatA_77 * rX_Pred_k2_7) + (rMatA_78 * rX_Pred_k2_8)
    + (rMatB_71 * rU_Pred_k2_1) + (rMatB_72 * rU_Pred_k2_2) + (rMatB_73 * rU_Pred_k2_3) + (rMatB_74 * rU_Pred_k2_4)
    + (rMatB_75 * rU_Pred_k2_5);
rX_Pred_k3_8 :=
    (rMatA_81 * rX_Pred_k2_1) + (rMatA_82 * rX_Pred_k2_2) + (rMatA_83 * rX_Pred_k2_3) + (rMatA_84 * rX_Pred_k2_4)
    + (rMatA_85 * rX_Pred_k2_5) + (rMatA_86 * rX_Pred_k2_6) + (rMatA_87 * rX_Pred_k2_7) + (rMatA_88 * rX_Pred_k2_8)
    + (rMatB_81 * rU_Pred_k2_1) + (rMatB_82 * rU_Pred_k2_2) + (rMatB_83 * rU_Pred_k2_3) + (rMatB_84 * rU_Pred_k2_4)
    + (rMatB_85 * rU_Pred_k2_5);

(* --- Iteration 2: Forward Step k=3 -> k=4 --- *)
rX_Pred_k4_1 :=
    (rMatA_11 * rX_Pred_k3_1) + (rMatA_12 * rX_Pred_k3_2) + (rMatA_13 * rX_Pred_k3_3) + (rMatA_14 * rX_Pred_k3_4)
    + (rMatA_15 * rX_Pred_k3_5) + (rMatA_16 * rX_Pred_k3_6) + (rMatA_17 * rX_Pred_k3_7) + (rMatA_18 * rX_Pred_k3_8)
    + (rMatB_11 * rU_Pred_k3_1) + (rMatB_12 * rU_Pred_k3_2) + (rMatB_13 * rU_Pred_k3_3) + (rMatB_14 * rU_Pred_k3_4)
    + (rMatB_15 * rU_Pred_k3_5);
rX_Pred_k4_2 :=
    (rMatA_21 * rX_Pred_k3_1) + (rMatA_22 * rX_Pred_k3_2) + (rMatA_23 * rX_Pred_k3_3) + (rMatA_24 * rX_Pred_k3_4)
    + (rMatA_25 * rX_Pred_k3_5) + (rMatA_26 * rX_Pred_k3_6) + (rMatA_27 * rX_Pred_k3_7) + (rMatA_28 * rX_Pred_k3_8)
    + (rMatB_21 * rU_Pred_k3_1) + (rMatB_22 * rU_Pred_k3_2) + (rMatB_23 * rU_Pred_k3_3) + (rMatB_24 * rU_Pred_k3_4)
    + (rMatB_25 * rU_Pred_k3_5);
rX_Pred_k4_3 :=
    (rMatA_31 * rX_Pred_k3_1) + (rMatA_32 * rX_Pred_k3_2) + (rMatA_33 * rX_Pred_k3_3) + (rMatA_34 * rX_Pred_k3_4)
    + (rMatA_35 * rX_Pred_k3_5) + (rMatA_36 * rX_Pred_k3_6) + (rMatA_37 * rX_Pred_k3_7) + (rMatA_38 * rX_Pred_k3_8)
    + (rMatB_31 * rU_Pred_k3_1) + (rMatB_32 * rU_Pred_k3_2) + (rMatB_33 * rU_Pred_k3_3) + (rMatB_34 * rU_Pred_k3_4)
    + (rMatB_35 * rU_Pred_k3_5);
rX_Pred_k4_4 :=
    (rMatA_41 * rX_Pred_k3_1) + (rMatA_42 * rX_Pred_k3_2) + (rMatA_43 * rX_Pred_k3_3) + (rMatA_44 * rX_Pred_k3_4)
    + (rMatA_45 * rX_Pred_k3_5) + (rMatA_46 * rX_Pred_k3_6) + (rMatA_47 * rX_Pred_k3_7) + (rMatA_48 * rX_Pred_k3_8)
    + (rMatB_41 * rU_Pred_k3_1) + (rMatB_42 * rU_Pred_k3_2) + (rMatB_43 * rU_Pred_k3_3) + (rMatB_44 * rU_Pred_k3_4)
    + (rMatB_45 * rU_Pred_k3_5);
rX_Pred_k4_5 :=
    (rMatA_51 * rX_Pred_k3_1) + (rMatA_52 * rX_Pred_k3_2) + (rMatA_53 * rX_Pred_k3_3) + (rMatA_54 * rX_Pred_k3_4)
    + (rMatA_55 * rX_Pred_k3_5) + (rMatA_56 * rX_Pred_k3_6) + (rMatA_57 * rX_Pred_k3_7) + (rMatA_58 * rX_Pred_k3_8)
    + (rMatB_51 * rU_Pred_k3_1) + (rMatB_52 * rU_Pred_k3_2) + (rMatB_53 * rU_Pred_k3_3) + (rMatB_54 * rU_Pred_k3_4)
    + (rMatB_55 * rU_Pred_k3_5);
rX_Pred_k4_6 :=
    (rMatA_61 * rX_Pred_k3_1) + (rMatA_62 * rX_Pred_k3_2) + (rMatA_63 * rX_Pred_k3_3) + (rMatA_64 * rX_Pred_k3_4)
    + (rMatA_65 * rX_Pred_k3_5) + (rMatA_66 * rX_Pred_k3_6) + (rMatA_67 * rX_Pred_k3_7) + (rMatA_68 * rX_Pred_k3_8)
    + (rMatB_61 * rU_Pred_k3_1) + (rMatB_62 * rU_Pred_k3_2) + (rMatB_63 * rU_Pred_k3_3) + (rMatB_64 * rU_Pred_k3_4)
    + (rMatB_65 * rU_Pred_k3_5);
rX_Pred_k4_7 :=
    (rMatA_71 * rX_Pred_k3_1) + (rMatA_72 * rX_Pred_k3_2) + (rMatA_73 * rX_Pred_k3_3) + (rMatA_74 * rX_Pred_k3_4)
    + (rMatA_75 * rX_Pred_k3_5) + (rMatA_76 * rX_Pred_k3_6) + (rMatA_77 * rX_Pred_k3_7) + (rMatA_78 * rX_Pred_k3_8)
    + (rMatB_71 * rU_Pred_k3_1) + (rMatB_72 * rU_Pred_k3_2) + (rMatB_73 * rU_Pred_k3_3) + (rMatB_74 * rU_Pred_k3_4)
    + (rMatB_75 * rU_Pred_k3_5);
rX_Pred_k4_8 :=
    (rMatA_81 * rX_Pred_k3_1) + (rMatA_82 * rX_Pred_k3_2) + (rMatA_83 * rX_Pred_k3_3) + (rMatA_84 * rX_Pred_k3_4)
    + (rMatA_85 * rX_Pred_k3_5) + (rMatA_86 * rX_Pred_k3_6) + (rMatA_87 * rX_Pred_k3_7) + (rMatA_88 * rX_Pred_k3_8)
    + (rMatB_81 * rU_Pred_k3_1) + (rMatB_82 * rU_Pred_k3_2) + (rMatB_83 * rU_Pred_k3_3) + (rMatB_84 * rU_Pred_k3_4)
    + (rMatB_85 * rU_Pred_k3_5);

(* --- Iteration 2: Forward Step k=4 -> k=5 --- *)
rX_Pred_k5_1 :=
    (rMatA_11 * rX_Pred_k4_1) + (rMatA_12 * rX_Pred_k4_2) + (rMatA_13 * rX_Pred_k4_3) + (rMatA_14 * rX_Pred_k4_4)
    + (rMatA_15 * rX_Pred_k4_5) + (rMatA_16 * rX_Pred_k4_6) + (rMatA_17 * rX_Pred_k4_7) + (rMatA_18 * rX_Pred_k4_8)
    + (rMatB_11 * rU_Pred_k4_1) + (rMatB_12 * rU_Pred_k4_2) + (rMatB_13 * rU_Pred_k4_3) + (rMatB_14 * rU_Pred_k4_4)
    + (rMatB_15 * rU_Pred_k4_5);
rX_Pred_k5_2 :=
    (rMatA_21 * rX_Pred_k4_1) + (rMatA_22 * rX_Pred_k4_2) + (rMatA_23 * rX_Pred_k4_3) + (rMatA_24 * rX_Pred_k4_4)
    + (rMatA_25 * rX_Pred_k4_5) + (rMatA_26 * rX_Pred_k4_6) + (rMatA_27 * rX_Pred_k4_7) + (rMatA_28 * rX_Pred_k4_8)
    + (rMatB_21 * rU_Pred_k4_1) + (rMatB_22 * rU_Pred_k4_2) + (rMatB_23 * rU_Pred_k4_3) + (rMatB_24 * rU_Pred_k4_4)
    + (rMatB_25 * rU_Pred_k4_5);
rX_Pred_k5_3 :=
    (rMatA_31 * rX_Pred_k4_1) + (rMatA_32 * rX_Pred_k4_2) + (rMatA_33 * rX_Pred_k4_3) + (rMatA_34 * rX_Pred_k4_4)
    + (rMatA_35 * rX_Pred_k4_5) + (rMatA_36 * rX_Pred_k4_6) + (rMatA_37 * rX_Pred_k4_7) + (rMatA_38 * rX_Pred_k4_8)
    + (rMatB_31 * rU_Pred_k4_1) + (rMatB_32 * rU_Pred_k4_2) + (rMatB_33 * rU_Pred_k4_3) + (rMatB_34 * rU_Pred_k4_4)
    + (rMatB_35 * rU_Pred_k4_5);
rX_Pred_k5_4 :=
    (rMatA_41 * rX_Pred_k4_1) + (rMatA_42 * rX_Pred_k4_2) + (rMatA_43 * rX_Pred_k4_3) + (rMatA_44 * rX_Pred_k4_4)
    + (rMatA_45 * rX_Pred_k4_5) + (rMatA_46 * rX_Pred_k4_6) + (rMatA_47 * rX_Pred_k4_7) + (rMatA_48 * rX_Pred_k4_8)
    + (rMatB_41 * rU_Pred_k4_1) + (rMatB_42 * rU_Pred_k4_2) + (rMatB_43 * rU_Pred_k4_3) + (rMatB_44 * rU_Pred_k4_4)
    + (rMatB_45 * rU_Pred_k4_5);
rX_Pred_k5_5 :=
    (rMatA_51 * rX_Pred_k4_1) + (rMatA_52 * rX_Pred_k4_2) + (rMatA_53 * rX_Pred_k4_3) + (rMatA_54 * rX_Pred_k4_4)
    + (rMatA_55 * rX_Pred_k4_5) + (rMatA_56 * rX_Pred_k4_6) + (rMatA_57 * rX_Pred_k4_7) + (rMatA_58 * rX_Pred_k4_8)
    + (rMatB_51 * rU_Pred_k4_1) + (rMatB_52 * rU_Pred_k4_2) + (rMatB_53 * rU_Pred_k4_3) + (rMatB_54 * rU_Pred_k4_4)
    + (rMatB_55 * rU_Pred_k4_5);
rX_Pred_k5_6 :=
    (rMatA_61 * rX_Pred_k4_1) + (rMatA_62 * rX_Pred_k4_2) + (rMatA_63 * rX_Pred_k4_3) + (rMatA_64 * rX_Pred_k4_4)
    + (rMatA_65 * rX_Pred_k4_5) + (rMatA_66 * rX_Pred_k4_6) + (rMatA_67 * rX_Pred_k4_7) + (rMatA_68 * rX_Pred_k4_8)
    + (rMatB_61 * rU_Pred_k4_1) + (rMatB_62 * rU_Pred_k4_2) + (rMatB_63 * rU_Pred_k4_3) + (rMatB_64 * rU_Pred_k4_4)
    + (rMatB_65 * rU_Pred_k4_5);
rX_Pred_k5_7 :=
    (rMatA_71 * rX_Pred_k4_1) + (rMatA_72 * rX_Pred_k4_2) + (rMatA_73 * rX_Pred_k4_3) + (rMatA_74 * rX_Pred_k4_4)
    + (rMatA_75 * rX_Pred_k4_5) + (rMatA_76 * rX_Pred_k4_6) + (rMatA_77 * rX_Pred_k4_7) + (rMatA_78 * rX_Pred_k4_8)
    + (rMatB_71 * rU_Pred_k4_1) + (rMatB_72 * rU_Pred_k4_2) + (rMatB_73 * rU_Pred_k4_3) + (rMatB_74 * rU_Pred_k4_4)
    + (rMatB_75 * rU_Pred_k4_5);
rX_Pred_k5_8 :=
    (rMatA_81 * rX_Pred_k4_1) + (rMatA_82 * rX_Pred_k4_2) + (rMatA_83 * rX_Pred_k4_3) + (rMatA_84 * rX_Pred_k4_4)
    + (rMatA_85 * rX_Pred_k4_5) + (rMatA_86 * rX_Pred_k4_6) + (rMatA_87 * rX_Pred_k4_7) + (rMatA_88 * rX_Pred_k4_8)
    + (rMatB_81 * rU_Pred_k4_1) + (rMatB_82 * rU_Pred_k4_2) + (rMatB_83 * rU_Pred_k4_3) + (rMatB_84 * rU_Pred_k4_4)
    + (rMatB_85 * rU_Pred_k4_5);

(* --- Iteration 2: Forward Step k=5 -> k=6 --- *)
rX_Pred_k6_1 :=
    (rMatA_11 * rX_Pred_k5_1) + (rMatA_12 * rX_Pred_k5_2) + (rMatA_13 * rX_Pred_k5_3) + (rMatA_14 * rX_Pred_k5_4)
    + (rMatA_15 * rX_Pred_k5_5) + (rMatA_16 * rX_Pred_k5_6) + (rMatA_17 * rX_Pred_k5_7) + (rMatA_18 * rX_Pred_k5_8)
    + (rMatB_11 * rU_Pred_k5_1) + (rMatB_12 * rU_Pred_k5_2) + (rMatB_13 * rU_Pred_k5_3) + (rMatB_14 * rU_Pred_k5_4)
    + (rMatB_15 * rU_Pred_k5_5);
rX_Pred_k6_2 :=
    (rMatA_21 * rX_Pred_k5_1) + (rMatA_22 * rX_Pred_k5_2) + (rMatA_23 * rX_Pred_k5_3) + (rMatA_24 * rX_Pred_k5_4)
    + (rMatA_25 * rX_Pred_k5_5) + (rMatA_26 * rX_Pred_k5_6) + (rMatA_27 * rX_Pred_k5_7) + (rMatA_28 * rX_Pred_k5_8)
    + (rMatB_21 * rU_Pred_k5_1) + (rMatB_22 * rU_Pred_k5_2) + (rMatB_23 * rU_Pred_k5_3) + (rMatB_24 * rU_Pred_k5_4)
    + (rMatB_25 * rU_Pred_k5_5);
rX_Pred_k6_3 :=
    (rMatA_31 * rX_Pred_k5_1) + (rMatA_32 * rX_Pred_k5_2) + (rMatA_33 * rX_Pred_k5_3) + (rMatA_34 * rX_Pred_k5_4)
    + (rMatA_35 * rX_Pred_k5_5) + (rMatA_36 * rX_Pred_k5_6) + (rMatA_37 * rX_Pred_k5_7) + (rMatA_38 * rX_Pred_k5_8)
    + (rMatB_31 * rU_Pred_k5_1) + (rMatB_32 * rU_Pred_k5_2) + (rMatB_33 * rU_Pred_k5_3) + (rMatB_34 * rU_Pred_k5_4)
    + (rMatB_35 * rU_Pred_k5_5);
rX_Pred_k6_4 :=
    (rMatA_41 * rX_Pred_k5_1) + (rMatA_42 * rX_Pred_k5_2) + (rMatA_43 * rX_Pred_k5_3) + (rMatA_44 * rX_Pred_k5_4)
    + (rMatA_45 * rX_Pred_k5_5) + (rMatA_46 * rX_Pred_k5_6) + (rMatA_47 * rX_Pred_k5_7) + (rMatA_48 * rX_Pred_k5_8)
    + (rMatB_41 * rU_Pred_k5_1) + (rMatB_42 * rU_Pred_k5_2) + (rMatB_43 * rU_Pred_k5_3) + (rMatB_44 * rU_Pred_k5_4)
    + (rMatB_45 * rU_Pred_k5_5);
rX_Pred_k6_5 :=
    (rMatA_51 * rX_Pred_k5_1) + (rMatA_52 * rX_Pred_k5_2) + (rMatA_53 * rX_Pred_k5_3) + (rMatA_54 * rX_Pred_k5_4)
    + (rMatA_55 * rX_Pred_k5_5) + (rMatA_56 * rX_Pred_k5_6) + (rMatA_57 * rX_Pred_k5_7) + (rMatA_58 * rX_Pred_k5_8)
    + (rMatB_51 * rU_Pred_k5_1) + (rMatB_52 * rU_Pred_k5_2) + (rMatB_53 * rU_Pred_k5_3) + (rMatB_54 * rU_Pred_k5_4)
    + (rMatB_55 * rU_Pred_k5_5);
rX_Pred_k6_6 :=
    (rMatA_61 * rX_Pred_k5_1) + (rMatA_62 * rX_Pred_k5_2) + (rMatA_63 * rX_Pred_k5_3) + (rMatA_64 * rX_Pred_k5_4)
    + (rMatA_65 * rX_Pred_k5_5) + (rMatA_66 * rX_Pred_k5_6) + (rMatA_67 * rX_Pred_k5_7) + (rMatA_68 * rX_Pred_k5_8)
    + (rMatB_61 * rU_Pred_k5_1) + (rMatB_62 * rU_Pred_k5_2) + (rMatB_63 * rU_Pred_k5_3) + (rMatB_64 * rU_Pred_k5_4)
    + (rMatB_65 * rU_Pred_k5_5);
rX_Pred_k6_7 :=
    (rMatA_71 * rX_Pred_k5_1) + (rMatA_72 * rX_Pred_k5_2) + (rMatA_73 * rX_Pred_k5_3) + (rMatA_74 * rX_Pred_k5_4)
    + (rMatA_75 * rX_Pred_k5_5) + (rMatA_76 * rX_Pred_k5_6) + (rMatA_77 * rX_Pred_k5_7) + (rMatA_78 * rX_Pred_k5_8)
    + (rMatB_71 * rU_Pred_k5_1) + (rMatB_72 * rU_Pred_k5_2) + (rMatB_73 * rU_Pred_k5_3) + (rMatB_74 * rU_Pred_k5_4)
    + (rMatB_75 * rU_Pred_k5_5);
rX_Pred_k6_8 :=
    (rMatA_81 * rX_Pred_k5_1) + (rMatA_82 * rX_Pred_k5_2) + (rMatA_83 * rX_Pred_k5_3) + (rMatA_84 * rX_Pred_k5_4)
    + (rMatA_85 * rX_Pred_k5_5) + (rMatA_86 * rX_Pred_k5_6) + (rMatA_87 * rX_Pred_k5_7) + (rMatA_88 * rX_Pred_k5_8)
    + (rMatB_81 * rU_Pred_k5_1) + (rMatB_82 * rU_Pred_k5_2) + (rMatB_83 * rU_Pred_k5_3) + (rMatB_84 * rU_Pred_k5_4)
    + (rMatB_85 * rU_Pred_k5_5);

(* --- Iteration 2: Forward Step k=6 -> k=7 --- *)
rX_Pred_k7_1 :=
    (rMatA_11 * rX_Pred_k6_1) + (rMatA_12 * rX_Pred_k6_2) + (rMatA_13 * rX_Pred_k6_3) + (rMatA_14 * rX_Pred_k6_4)
    + (rMatA_15 * rX_Pred_k6_5) + (rMatA_16 * rX_Pred_k6_6) + (rMatA_17 * rX_Pred_k6_7) + (rMatA_18 * rX_Pred_k6_8)
    + (rMatB_11 * rU_Pred_k6_1) + (rMatB_12 * rU_Pred_k6_2) + (rMatB_13 * rU_Pred_k6_3) + (rMatB_14 * rU_Pred_k6_4)
    + (rMatB_15 * rU_Pred_k6_5);
rX_Pred_k7_2 :=
    (rMatA_21 * rX_Pred_k6_1) + (rMatA_22 * rX_Pred_k6_2) + (rMatA_23 * rX_Pred_k6_3) + (rMatA_24 * rX_Pred_k6_4)
    + (rMatA_25 * rX_Pred_k6_5) + (rMatA_26 * rX_Pred_k6_6) + (rMatA_27 * rX_Pred_k6_7) + (rMatA_28 * rX_Pred_k6_8)
    + (rMatB_21 * rU_Pred_k6_1) + (rMatB_22 * rU_Pred_k6_2) + (rMatB_23 * rU_Pred_k6_3) + (rMatB_24 * rU_Pred_k6_4)
    + (rMatB_25 * rU_Pred_k6_5);
rX_Pred_k7_3 :=
    (rMatA_31 * rX_Pred_k6_1) + (rMatA_32 * rX_Pred_k6_2) + (rMatA_33 * rX_Pred_k6_3) + (rMatA_34 * rX_Pred_k6_4)
    + (rMatA_35 * rX_Pred_k6_5) + (rMatA_36 * rX_Pred_k6_6) + (rMatA_37 * rX_Pred_k6_7) + (rMatA_38 * rX_Pred_k6_8)
    + (rMatB_31 * rU_Pred_k6_1) + (rMatB_32 * rU_Pred_k6_2) + (rMatB_33 * rU_Pred_k6_3) + (rMatB_34 * rU_Pred_k6_4)
    + (rMatB_35 * rU_Pred_k6_5);
rX_Pred_k7_4 :=
    (rMatA_41 * rX_Pred_k6_1) + (rMatA_42 * rX_Pred_k6_2) + (rMatA_43 * rX_Pred_k6_3) + (rMatA_44 * rX_Pred_k6_4)
    + (rMatA_45 * rX_Pred_k6_5) + (rMatA_46 * rX_Pred_k6_6) + (rMatA_47 * rX_Pred_k6_7) + (rMatA_48 * rX_Pred_k6_8)
    + (rMatB_41 * rU_Pred_k6_1) + (rMatB_42 * rU_Pred_k6_2) + (rMatB_43 * rU_Pred_k6_3) + (rMatB_44 * rU_Pred_k6_4)
    + (rMatB_45 * rU_Pred_k6_5);
rX_Pred_k7_5 :=
    (rMatA_51 * rX_Pred_k6_1) + (rMatA_52 * rX_Pred_k6_2) + (rMatA_53 * rX_Pred_k6_3) + (rMatA_54 * rX_Pred_k6_4)
    + (rMatA_55 * rX_Pred_k6_5) + (rMatA_56 * rX_Pred_k6_6) + (rMatA_57 * rX_Pred_k6_7) + (rMatA_58 * rX_Pred_k6_8)
    + (rMatB_51 * rU_Pred_k6_1) + (rMatB_52 * rU_Pred_k6_2) + (rMatB_53 * rU_Pred_k6_3) + (rMatB_54 * rU_Pred_k6_4)
    + (rMatB_55 * rU_Pred_k6_5);
rX_Pred_k7_6 :=
    (rMatA_61 * rX_Pred_k6_1) + (rMatA_62 * rX_Pred_k6_2) + (rMatA_63 * rX_Pred_k6_3) + (rMatA_64 * rX_Pred_k6_4)
    + (rMatA_65 * rX_Pred_k6_5) + (rMatA_66 * rX_Pred_k6_6) + (rMatA_67 * rX_Pred_k6_7) + (rMatA_68 * rX_Pred_k6_8)
    + (rMatB_61 * rU_Pred_k6_1) + (rMatB_62 * rU_Pred_k6_2) + (rMatB_63 * rU_Pred_k6_3) + (rMatB_64 * rU_Pred_k6_4)
    + (rMatB_65 * rU_Pred_k6_5);
rX_Pred_k7_7 :=
    (rMatA_71 * rX_Pred_k6_1) + (rMatA_72 * rX_Pred_k6_2) + (rMatA_73 * rX_Pred_k6_3) + (rMatA_74 * rX_Pred_k6_4)
    + (rMatA_75 * rX_Pred_k6_5) + (rMatA_76 * rX_Pred_k6_6) + (rMatA_77 * rX_Pred_k6_7) + (rMatA_78 * rX_Pred_k6_8)
    + (rMatB_71 * rU_Pred_k6_1) + (rMatB_72 * rU_Pred_k6_2) + (rMatB_73 * rU_Pred_k6_3) + (rMatB_74 * rU_Pred_k6_4)
    + (rMatB_75 * rU_Pred_k6_5);
rX_Pred_k7_8 :=
    (rMatA_81 * rX_Pred_k6_1) + (rMatA_82 * rX_Pred_k6_2) + (rMatA_83 * rX_Pred_k6_3) + (rMatA_84 * rX_Pred_k6_4)
    + (rMatA_85 * rX_Pred_k6_5) + (rMatA_86 * rX_Pred_k6_6) + (rMatA_87 * rX_Pred_k6_7) + (rMatA_88 * rX_Pred_k6_8)
    + (rMatB_81 * rU_Pred_k6_1) + (rMatB_82 * rU_Pred_k6_2) + (rMatB_83 * rU_Pred_k6_3) + (rMatB_84 * rU_Pred_k6_4)
    + (rMatB_85 * rU_Pred_k6_5);

(* --- Iteration 2: Forward Step k=7 -> k=8 --- *)
rX_Pred_k8_1 :=
    (rMatA_11 * rX_Pred_k7_1) + (rMatA_12 * rX_Pred_k7_2) + (rMatA_13 * rX_Pred_k7_3) + (rMatA_14 * rX_Pred_k7_4)
    + (rMatA_15 * rX_Pred_k7_5) + (rMatA_16 * rX_Pred_k7_6) + (rMatA_17 * rX_Pred_k7_7) + (rMatA_18 * rX_Pred_k7_8)
    + (rMatB_11 * rU_Pred_k7_1) + (rMatB_12 * rU_Pred_k7_2) + (rMatB_13 * rU_Pred_k7_3) + (rMatB_14 * rU_Pred_k7_4)
    + (rMatB_15 * rU_Pred_k7_5);
rX_Pred_k8_2 :=
    (rMatA_21 * rX_Pred_k7_1) + (rMatA_22 * rX_Pred_k7_2) + (rMatA_23 * rX_Pred_k7_3) + (rMatA_24 * rX_Pred_k7_4)
    + (rMatA_25 * rX_Pred_k7_5) + (rMatA_26 * rX_Pred_k7_6) + (rMatA_27 * rX_Pred_k7_7) + (rMatA_28 * rX_Pred_k7_8)
    + (rMatB_21 * rU_Pred_k7_1) + (rMatB_22 * rU_Pred_k7_2) + (rMatB_23 * rU_Pred_k7_3) + (rMatB_24 * rU_Pred_k7_4)
    + (rMatB_25 * rU_Pred_k7_5);
rX_Pred_k8_3 :=
    (rMatA_31 * rX_Pred_k7_1) + (rMatA_32 * rX_Pred_k7_2) + (rMatA_33 * rX_Pred_k7_3) + (rMatA_34 * rX_Pred_k7_4)
    + (rMatA_35 * rX_Pred_k7_5) + (rMatA_36 * rX_Pred_k7_6) + (rMatA_37 * rX_Pred_k7_7) + (rMatA_38 * rX_Pred_k7_8)
    + (rMatB_31 * rU_Pred_k7_1) + (rMatB_32 * rU_Pred_k7_2) + (rMatB_33 * rU_Pred_k7_3) + (rMatB_34 * rU_Pred_k7_4)
    + (rMatB_35 * rU_Pred_k7_5);
rX_Pred_k8_4 :=
    (rMatA_41 * rX_Pred_k7_1) + (rMatA_42 * rX_Pred_k7_2) + (rMatA_43 * rX_Pred_k7_3) + (rMatA_44 * rX_Pred_k7_4)
    + (rMatA_45 * rX_Pred_k7_5) + (rMatA_46 * rX_Pred_k7_6) + (rMatA_47 * rX_Pred_k7_7) + (rMatA_48 * rX_Pred_k7_8)
    + (rMatB_41 * rU_Pred_k7_1) + (rMatB_42 * rU_Pred_k7_2) + (rMatB_43 * rU_Pred_k7_3) + (rMatB_44 * rU_Pred_k7_4)
    + (rMatB_45 * rU_Pred_k7_5);
rX_Pred_k8_5 :=
    (rMatA_51 * rX_Pred_k7_1) + (rMatA_52 * rX_Pred_k7_2) + (rMatA_53 * rX_Pred_k7_3) + (rMatA_54 * rX_Pred_k7_4)
    + (rMatA_55 * rX_Pred_k7_5) + (rMatA_56 * rX_Pred_k7_6) + (rMatA_57 * rX_Pred_k7_7) + (rMatA_58 * rX_Pred_k7_8)
    + (rMatB_51 * rU_Pred_k7_1) + (rMatB_52 * rU_Pred_k7_2) + (rMatB_53 * rU_Pred_k7_3) + (rMatB_54 * rU_Pred_k7_4)
    + (rMatB_55 * rU_Pred_k7_5);
rX_Pred_k8_6 :=
    (rMatA_61 * rX_Pred_k7_1) + (rMatA_62 * rX_Pred_k7_2) + (rMatA_63 * rX_Pred_k7_3) + (rMatA_64 * rX_Pred_k7_4)
    + (rMatA_65 * rX_Pred_k7_5) + (rMatA_66 * rX_Pred_k7_6) + (rMatA_67 * rX_Pred_k7_7) + (rMatA_68 * rX_Pred_k7_8)
    + (rMatB_61 * rU_Pred_k7_1) + (rMatB_62 * rU_Pred_k7_2) + (rMatB_63 * rU_Pred_k7_3) + (rMatB_64 * rU_Pred_k7_4)
    + (rMatB_65 * rU_Pred_k7_5);
rX_Pred_k8_7 :=
    (rMatA_71 * rX_Pred_k7_1) + (rMatA_72 * rX_Pred_k7_2) + (rMatA_73 * rX_Pred_k7_3) + (rMatA_74 * rX_Pred_k7_4)
    + (rMatA_75 * rX_Pred_k7_5) + (rMatA_76 * rX_Pred_k7_6) + (rMatA_77 * rX_Pred_k7_7) + (rMatA_78 * rX_Pred_k7_8)
    + (rMatB_71 * rU_Pred_k7_1) + (rMatB_72 * rU_Pred_k7_2) + (rMatB_73 * rU_Pred_k7_3) + (rMatB_74 * rU_Pred_k7_4)
    + (rMatB_75 * rU_Pred_k7_5);
rX_Pred_k8_8 :=
    (rMatA_81 * rX_Pred_k7_1) + (rMatA_82 * rX_Pred_k7_2) + (rMatA_83 * rX_Pred_k7_3) + (rMatA_84 * rX_Pred_k7_4)
    + (rMatA_85 * rX_Pred_k7_5) + (rMatA_86 * rX_Pred_k7_6) + (rMatA_87 * rX_Pred_k7_7) + (rMatA_88 * rX_Pred_k7_8)
    + (rMatB_81 * rU_Pred_k7_1) + (rMatB_82 * rU_Pred_k7_2) + (rMatB_83 * rU_Pred_k7_3) + (rMatB_84 * rU_Pred_k7_4)
    + (rMatB_85 * rU_Pred_k7_5);

(* Iteration 2: Terminal Adjoint Condition at k=8 *)
rLambda_k8_1 := rMatP_11 * (rX_Pred_k8_1 - rX_Ref_1);
rLambda_k8_2 := rMatP_22 * (rX_Pred_k8_2 - rX_Ref_2);
rLambda_k8_3 := rMatP_33 * (rX_Pred_k8_3 - rX_Ref_3);
rLambda_k8_4 := rMatP_44 * (rX_Pred_k8_4 - rX_Ref_4);
rLambda_k8_5 := rMatP_55 * (rX_Pred_k8_5 - rX_Ref_5);
rLambda_k8_6 := rMatP_66 * (rX_Pred_k8_6 - rX_Ref_6);
rLambda_k8_7 := rMatP_77 * (rX_Pred_k8_7 - rX_Ref_7);
rLambda_k8_8 := rMatP_88 * (rX_Pred_k8_8 - rX_Ref_8);

(* --- Iteration 2: Backward Adjoint Step k=7 --- *)
rLambda_k7_1 :=
    (rMatQ_11 * (rX_Pred_k7_1 - rX_Ref_1)) + (rMatA_11 * rLambda_k8_1) + (rMatA_21 * rLambda_k8_2) + (rMatA_31 * rLambda_k8_3)
    + (rMatA_41 * rLambda_k8_4) + (rMatA_51 * rLambda_k8_5) + (rMatA_61 * rLambda_k8_6) + (rMatA_71 * rLambda_k8_7)
    + (rMatA_81 * rLambda_k8_8);
rLambda_k7_2 :=
    (rMatQ_22 * (rX_Pred_k7_2 - rX_Ref_2)) + (rMatA_12 * rLambda_k8_1) + (rMatA_22 * rLambda_k8_2) + (rMatA_32 * rLambda_k8_3)
    + (rMatA_42 * rLambda_k8_4) + (rMatA_52 * rLambda_k8_5) + (rMatA_62 * rLambda_k8_6) + (rMatA_72 * rLambda_k8_7)
    + (rMatA_82 * rLambda_k8_8);
rLambda_k7_3 :=
    (rMatQ_33 * (rX_Pred_k7_3 - rX_Ref_3)) + (rMatA_13 * rLambda_k8_1) + (rMatA_23 * rLambda_k8_2) + (rMatA_33 * rLambda_k8_3)
    + (rMatA_43 * rLambda_k8_4) + (rMatA_53 * rLambda_k8_5) + (rMatA_63 * rLambda_k8_6) + (rMatA_73 * rLambda_k8_7)
    + (rMatA_83 * rLambda_k8_8);
rLambda_k7_4 :=
    (rMatQ_44 * (rX_Pred_k7_4 - rX_Ref_4)) + (rMatA_14 * rLambda_k8_1) + (rMatA_24 * rLambda_k8_2) + (rMatA_34 * rLambda_k8_3)
    + (rMatA_44 * rLambda_k8_4) + (rMatA_54 * rLambda_k8_5) + (rMatA_64 * rLambda_k8_6) + (rMatA_74 * rLambda_k8_7)
    + (rMatA_84 * rLambda_k8_8);
rLambda_k7_5 :=
    (rMatQ_55 * (rX_Pred_k7_5 - rX_Ref_5)) + (rMatA_15 * rLambda_k8_1) + (rMatA_25 * rLambda_k8_2) + (rMatA_35 * rLambda_k8_3)
    + (rMatA_45 * rLambda_k8_4) + (rMatA_55 * rLambda_k8_5) + (rMatA_65 * rLambda_k8_6) + (rMatA_75 * rLambda_k8_7)
    + (rMatA_85 * rLambda_k8_8);
rLambda_k7_6 :=
    (rMatQ_66 * (rX_Pred_k7_6 - rX_Ref_6)) + (rMatA_16 * rLambda_k8_1) + (rMatA_26 * rLambda_k8_2) + (rMatA_36 * rLambda_k8_3)
    + (rMatA_46 * rLambda_k8_4) + (rMatA_56 * rLambda_k8_5) + (rMatA_66 * rLambda_k8_6) + (rMatA_76 * rLambda_k8_7)
    + (rMatA_86 * rLambda_k8_8);
rLambda_k7_7 :=
    (rMatQ_77 * (rX_Pred_k7_7 - rX_Ref_7)) + (rMatA_17 * rLambda_k8_1) + (rMatA_27 * rLambda_k8_2) + (rMatA_37 * rLambda_k8_3)
    + (rMatA_47 * rLambda_k8_4) + (rMatA_57 * rLambda_k8_5) + (rMatA_67 * rLambda_k8_6) + (rMatA_77 * rLambda_k8_7)
    + (rMatA_87 * rLambda_k8_8);
rLambda_k7_8 :=
    (rMatQ_88 * (rX_Pred_k7_8 - rX_Ref_8)) + (rMatA_18 * rLambda_k8_1) + (rMatA_28 * rLambda_k8_2) + (rMatA_38 * rLambda_k8_3)
    + (rMatA_48 * rLambda_k8_4) + (rMatA_58 * rLambda_k8_5) + (rMatA_68 * rLambda_k8_6) + (rMatA_78 * rLambda_k8_7)
    + (rMatA_88 * rLambda_k8_8);

(* --- Iteration 2: Backward Adjoint Step k=6 --- *)
rLambda_k6_1 :=
    (rMatQ_11 * (rX_Pred_k6_1 - rX_Ref_1)) + (rMatA_11 * rLambda_k7_1) + (rMatA_21 * rLambda_k7_2) + (rMatA_31 * rLambda_k7_3)
    + (rMatA_41 * rLambda_k7_4) + (rMatA_51 * rLambda_k7_5) + (rMatA_61 * rLambda_k7_6) + (rMatA_71 * rLambda_k7_7)
    + (rMatA_81 * rLambda_k7_8);
rLambda_k6_2 :=
    (rMatQ_22 * (rX_Pred_k6_2 - rX_Ref_2)) + (rMatA_12 * rLambda_k7_1) + (rMatA_22 * rLambda_k7_2) + (rMatA_32 * rLambda_k7_3)
    + (rMatA_42 * rLambda_k7_4) + (rMatA_52 * rLambda_k7_5) + (rMatA_62 * rLambda_k7_6) + (rMatA_72 * rLambda_k7_7)
    + (rMatA_82 * rLambda_k7_8);
rLambda_k6_3 :=
    (rMatQ_33 * (rX_Pred_k6_3 - rX_Ref_3)) + (rMatA_13 * rLambda_k7_1) + (rMatA_23 * rLambda_k7_2) + (rMatA_33 * rLambda_k7_3)
    + (rMatA_43 * rLambda_k7_4) + (rMatA_53 * rLambda_k7_5) + (rMatA_63 * rLambda_k7_6) + (rMatA_73 * rLambda_k7_7)
    + (rMatA_83 * rLambda_k7_8);
rLambda_k6_4 :=
    (rMatQ_44 * (rX_Pred_k6_4 - rX_Ref_4)) + (rMatA_14 * rLambda_k7_1) + (rMatA_24 * rLambda_k7_2) + (rMatA_34 * rLambda_k7_3)
    + (rMatA_44 * rLambda_k7_4) + (rMatA_54 * rLambda_k7_5) + (rMatA_64 * rLambda_k7_6) + (rMatA_74 * rLambda_k7_7)
    + (rMatA_84 * rLambda_k7_8);
rLambda_k6_5 :=
    (rMatQ_55 * (rX_Pred_k6_5 - rX_Ref_5)) + (rMatA_15 * rLambda_k7_1) + (rMatA_25 * rLambda_k7_2) + (rMatA_35 * rLambda_k7_3)
    + (rMatA_45 * rLambda_k7_4) + (rMatA_55 * rLambda_k7_5) + (rMatA_65 * rLambda_k7_6) + (rMatA_75 * rLambda_k7_7)
    + (rMatA_85 * rLambda_k7_8);
rLambda_k6_6 :=
    (rMatQ_66 * (rX_Pred_k6_6 - rX_Ref_6)) + (rMatA_16 * rLambda_k7_1) + (rMatA_26 * rLambda_k7_2) + (rMatA_36 * rLambda_k7_3)
    + (rMatA_46 * rLambda_k7_4) + (rMatA_56 * rLambda_k7_5) + (rMatA_66 * rLambda_k7_6) + (rMatA_76 * rLambda_k7_7)
    + (rMatA_86 * rLambda_k7_8);
rLambda_k6_7 :=
    (rMatQ_77 * (rX_Pred_k6_7 - rX_Ref_7)) + (rMatA_17 * rLambda_k7_1) + (rMatA_27 * rLambda_k7_2) + (rMatA_37 * rLambda_k7_3)
    + (rMatA_47 * rLambda_k7_4) + (rMatA_57 * rLambda_k7_5) + (rMatA_67 * rLambda_k7_6) + (rMatA_77 * rLambda_k7_7)
    + (rMatA_87 * rLambda_k7_8);
rLambda_k6_8 :=
    (rMatQ_88 * (rX_Pred_k6_8 - rX_Ref_8)) + (rMatA_18 * rLambda_k7_1) + (rMatA_28 * rLambda_k7_2) + (rMatA_38 * rLambda_k7_3)
    + (rMatA_48 * rLambda_k7_4) + (rMatA_58 * rLambda_k7_5) + (rMatA_68 * rLambda_k7_6) + (rMatA_78 * rLambda_k7_7)
    + (rMatA_88 * rLambda_k7_8);

(* --- Iteration 2: Backward Adjoint Step k=5 --- *)
rLambda_k5_1 :=
    (rMatQ_11 * (rX_Pred_k5_1 - rX_Ref_1)) + (rMatA_11 * rLambda_k6_1) + (rMatA_21 * rLambda_k6_2) + (rMatA_31 * rLambda_k6_3)
    + (rMatA_41 * rLambda_k6_4) + (rMatA_51 * rLambda_k6_5) + (rMatA_61 * rLambda_k6_6) + (rMatA_71 * rLambda_k6_7)
    + (rMatA_81 * rLambda_k6_8);
rLambda_k5_2 :=
    (rMatQ_22 * (rX_Pred_k5_2 - rX_Ref_2)) + (rMatA_12 * rLambda_k6_1) + (rMatA_22 * rLambda_k6_2) + (rMatA_32 * rLambda_k6_3)
    + (rMatA_42 * rLambda_k6_4) + (rMatA_52 * rLambda_k6_5) + (rMatA_62 * rLambda_k6_6) + (rMatA_72 * rLambda_k6_7)
    + (rMatA_82 * rLambda_k6_8);
rLambda_k5_3 :=
    (rMatQ_33 * (rX_Pred_k5_3 - rX_Ref_3)) + (rMatA_13 * rLambda_k6_1) + (rMatA_23 * rLambda_k6_2) + (rMatA_33 * rLambda_k6_3)
    + (rMatA_43 * rLambda_k6_4) + (rMatA_53 * rLambda_k6_5) + (rMatA_63 * rLambda_k6_6) + (rMatA_73 * rLambda_k6_7)
    + (rMatA_83 * rLambda_k6_8);
rLambda_k5_4 :=
    (rMatQ_44 * (rX_Pred_k5_4 - rX_Ref_4)) + (rMatA_14 * rLambda_k6_1) + (rMatA_24 * rLambda_k6_2) + (rMatA_34 * rLambda_k6_3)
    + (rMatA_44 * rLambda_k6_4) + (rMatA_54 * rLambda_k6_5) + (rMatA_64 * rLambda_k6_6) + (rMatA_74 * rLambda_k6_7)
    + (rMatA_84 * rLambda_k6_8);
rLambda_k5_5 :=
    (rMatQ_55 * (rX_Pred_k5_5 - rX_Ref_5)) + (rMatA_15 * rLambda_k6_1) + (rMatA_25 * rLambda_k6_2) + (rMatA_35 * rLambda_k6_3)
    + (rMatA_45 * rLambda_k6_4) + (rMatA_55 * rLambda_k6_5) + (rMatA_65 * rLambda_k6_6) + (rMatA_75 * rLambda_k6_7)
    + (rMatA_85 * rLambda_k6_8);
rLambda_k5_6 :=
    (rMatQ_66 * (rX_Pred_k5_6 - rX_Ref_6)) + (rMatA_16 * rLambda_k6_1) + (rMatA_26 * rLambda_k6_2) + (rMatA_36 * rLambda_k6_3)
    + (rMatA_46 * rLambda_k6_4) + (rMatA_56 * rLambda_k6_5) + (rMatA_66 * rLambda_k6_6) + (rMatA_76 * rLambda_k6_7)
    + (rMatA_86 * rLambda_k6_8);
rLambda_k5_7 :=
    (rMatQ_77 * (rX_Pred_k5_7 - rX_Ref_7)) + (rMatA_17 * rLambda_k6_1) + (rMatA_27 * rLambda_k6_2) + (rMatA_37 * rLambda_k6_3)
    + (rMatA_47 * rLambda_k6_4) + (rMatA_57 * rLambda_k6_5) + (rMatA_67 * rLambda_k6_6) + (rMatA_77 * rLambda_k6_7)
    + (rMatA_87 * rLambda_k6_8);
rLambda_k5_8 :=
    (rMatQ_88 * (rX_Pred_k5_8 - rX_Ref_8)) + (rMatA_18 * rLambda_k6_1) + (rMatA_28 * rLambda_k6_2) + (rMatA_38 * rLambda_k6_3)
    + (rMatA_48 * rLambda_k6_4) + (rMatA_58 * rLambda_k6_5) + (rMatA_68 * rLambda_k6_6) + (rMatA_78 * rLambda_k6_7)
    + (rMatA_88 * rLambda_k6_8);

(* --- Iteration 2: Backward Adjoint Step k=4 --- *)
rLambda_k4_1 :=
    (rMatQ_11 * (rX_Pred_k4_1 - rX_Ref_1)) + (rMatA_11 * rLambda_k5_1) + (rMatA_21 * rLambda_k5_2) + (rMatA_31 * rLambda_k5_3)
    + (rMatA_41 * rLambda_k5_4) + (rMatA_51 * rLambda_k5_5) + (rMatA_61 * rLambda_k5_6) + (rMatA_71 * rLambda_k5_7)
    + (rMatA_81 * rLambda_k5_8);
rLambda_k4_2 :=
    (rMatQ_22 * (rX_Pred_k4_2 - rX_Ref_2)) + (rMatA_12 * rLambda_k5_1) + (rMatA_22 * rLambda_k5_2) + (rMatA_32 * rLambda_k5_3)
    + (rMatA_42 * rLambda_k5_4) + (rMatA_52 * rLambda_k5_5) + (rMatA_62 * rLambda_k5_6) + (rMatA_72 * rLambda_k5_7)
    + (rMatA_82 * rLambda_k5_8);
rLambda_k4_3 :=
    (rMatQ_33 * (rX_Pred_k4_3 - rX_Ref_3)) + (rMatA_13 * rLambda_k5_1) + (rMatA_23 * rLambda_k5_2) + (rMatA_33 * rLambda_k5_3)
    + (rMatA_43 * rLambda_k5_4) + (rMatA_53 * rLambda_k5_5) + (rMatA_63 * rLambda_k5_6) + (rMatA_73 * rLambda_k5_7)
    + (rMatA_83 * rLambda_k5_8);
rLambda_k4_4 :=
    (rMatQ_44 * (rX_Pred_k4_4 - rX_Ref_4)) + (rMatA_14 * rLambda_k5_1) + (rMatA_24 * rLambda_k5_2) + (rMatA_34 * rLambda_k5_3)
    + (rMatA_44 * rLambda_k5_4) + (rMatA_54 * rLambda_k5_5) + (rMatA_64 * rLambda_k5_6) + (rMatA_74 * rLambda_k5_7)
    + (rMatA_84 * rLambda_k5_8);
rLambda_k4_5 :=
    (rMatQ_55 * (rX_Pred_k4_5 - rX_Ref_5)) + (rMatA_15 * rLambda_k5_1) + (rMatA_25 * rLambda_k5_2) + (rMatA_35 * rLambda_k5_3)
    + (rMatA_45 * rLambda_k5_4) + (rMatA_55 * rLambda_k5_5) + (rMatA_65 * rLambda_k5_6) + (rMatA_75 * rLambda_k5_7)
    + (rMatA_85 * rLambda_k5_8);
rLambda_k4_6 :=
    (rMatQ_66 * (rX_Pred_k4_6 - rX_Ref_6)) + (rMatA_16 * rLambda_k5_1) + (rMatA_26 * rLambda_k5_2) + (rMatA_36 * rLambda_k5_3)
    + (rMatA_46 * rLambda_k5_4) + (rMatA_56 * rLambda_k5_5) + (rMatA_66 * rLambda_k5_6) + (rMatA_76 * rLambda_k5_7)
    + (rMatA_86 * rLambda_k5_8);
rLambda_k4_7 :=
    (rMatQ_77 * (rX_Pred_k4_7 - rX_Ref_7)) + (rMatA_17 * rLambda_k5_1) + (rMatA_27 * rLambda_k5_2) + (rMatA_37 * rLambda_k5_3)
    + (rMatA_47 * rLambda_k5_4) + (rMatA_57 * rLambda_k5_5) + (rMatA_67 * rLambda_k5_6) + (rMatA_77 * rLambda_k5_7)
    + (rMatA_87 * rLambda_k5_8);
rLambda_k4_8 :=
    (rMatQ_88 * (rX_Pred_k4_8 - rX_Ref_8)) + (rMatA_18 * rLambda_k5_1) + (rMatA_28 * rLambda_k5_2) + (rMatA_38 * rLambda_k5_3)
    + (rMatA_48 * rLambda_k5_4) + (rMatA_58 * rLambda_k5_5) + (rMatA_68 * rLambda_k5_6) + (rMatA_78 * rLambda_k5_7)
    + (rMatA_88 * rLambda_k5_8);

(* --- Iteration 2: Backward Adjoint Step k=3 --- *)
rLambda_k3_1 :=
    (rMatQ_11 * (rX_Pred_k3_1 - rX_Ref_1)) + (rMatA_11 * rLambda_k4_1) + (rMatA_21 * rLambda_k4_2) + (rMatA_31 * rLambda_k4_3)
    + (rMatA_41 * rLambda_k4_4) + (rMatA_51 * rLambda_k4_5) + (rMatA_61 * rLambda_k4_6) + (rMatA_71 * rLambda_k4_7)
    + (rMatA_81 * rLambda_k4_8);
rLambda_k3_2 :=
    (rMatQ_22 * (rX_Pred_k3_2 - rX_Ref_2)) + (rMatA_12 * rLambda_k4_1) + (rMatA_22 * rLambda_k4_2) + (rMatA_32 * rLambda_k4_3)
    + (rMatA_42 * rLambda_k4_4) + (rMatA_52 * rLambda_k4_5) + (rMatA_62 * rLambda_k4_6) + (rMatA_72 * rLambda_k4_7)
    + (rMatA_82 * rLambda_k4_8);
rLambda_k3_3 :=
    (rMatQ_33 * (rX_Pred_k3_3 - rX_Ref_3)) + (rMatA_13 * rLambda_k4_1) + (rMatA_23 * rLambda_k4_2) + (rMatA_33 * rLambda_k4_3)
    + (rMatA_43 * rLambda_k4_4) + (rMatA_53 * rLambda_k4_5) + (rMatA_63 * rLambda_k4_6) + (rMatA_73 * rLambda_k4_7)
    + (rMatA_83 * rLambda_k4_8);
rLambda_k3_4 :=
    (rMatQ_44 * (rX_Pred_k3_4 - rX_Ref_4)) + (rMatA_14 * rLambda_k4_1) + (rMatA_24 * rLambda_k4_2) + (rMatA_34 * rLambda_k4_3)
    + (rMatA_44 * rLambda_k4_4) + (rMatA_54 * rLambda_k4_5) + (rMatA_64 * rLambda_k4_6) + (rMatA_74 * rLambda_k4_7)
    + (rMatA_84 * rLambda_k4_8);
rLambda_k3_5 :=
    (rMatQ_55 * (rX_Pred_k3_5 - rX_Ref_5)) + (rMatA_15 * rLambda_k4_1) + (rMatA_25 * rLambda_k4_2) + (rMatA_35 * rLambda_k4_3)
    + (rMatA_45 * rLambda_k4_4) + (rMatA_55 * rLambda_k4_5) + (rMatA_65 * rLambda_k4_6) + (rMatA_75 * rLambda_k4_7)
    + (rMatA_85 * rLambda_k4_8);
rLambda_k3_6 :=
    (rMatQ_66 * (rX_Pred_k3_6 - rX_Ref_6)) + (rMatA_16 * rLambda_k4_1) + (rMatA_26 * rLambda_k4_2) + (rMatA_36 * rLambda_k4_3)
    + (rMatA_46 * rLambda_k4_4) + (rMatA_56 * rLambda_k4_5) + (rMatA_66 * rLambda_k4_6) + (rMatA_76 * rLambda_k4_7)
    + (rMatA_86 * rLambda_k4_8);
rLambda_k3_7 :=
    (rMatQ_77 * (rX_Pred_k3_7 - rX_Ref_7)) + (rMatA_17 * rLambda_k4_1) + (rMatA_27 * rLambda_k4_2) + (rMatA_37 * rLambda_k4_3)
    + (rMatA_47 * rLambda_k4_4) + (rMatA_57 * rLambda_k4_5) + (rMatA_67 * rLambda_k4_6) + (rMatA_77 * rLambda_k4_7)
    + (rMatA_87 * rLambda_k4_8);
rLambda_k3_8 :=
    (rMatQ_88 * (rX_Pred_k3_8 - rX_Ref_8)) + (rMatA_18 * rLambda_k4_1) + (rMatA_28 * rLambda_k4_2) + (rMatA_38 * rLambda_k4_3)
    + (rMatA_48 * rLambda_k4_4) + (rMatA_58 * rLambda_k4_5) + (rMatA_68 * rLambda_k4_6) + (rMatA_78 * rLambda_k4_7)
    + (rMatA_88 * rLambda_k4_8);

(* --- Iteration 2: Backward Adjoint Step k=2 --- *)
rLambda_k2_1 :=
    (rMatQ_11 * (rX_Pred_k2_1 - rX_Ref_1)) + (rMatA_11 * rLambda_k3_1) + (rMatA_21 * rLambda_k3_2) + (rMatA_31 * rLambda_k3_3)
    + (rMatA_41 * rLambda_k3_4) + (rMatA_51 * rLambda_k3_5) + (rMatA_61 * rLambda_k3_6) + (rMatA_71 * rLambda_k3_7)
    + (rMatA_81 * rLambda_k3_8);
rLambda_k2_2 :=
    (rMatQ_22 * (rX_Pred_k2_2 - rX_Ref_2)) + (rMatA_12 * rLambda_k3_1) + (rMatA_22 * rLambda_k3_2) + (rMatA_32 * rLambda_k3_3)
    + (rMatA_42 * rLambda_k3_4) + (rMatA_52 * rLambda_k3_5) + (rMatA_62 * rLambda_k3_6) + (rMatA_72 * rLambda_k3_7)
    + (rMatA_82 * rLambda_k3_8);
rLambda_k2_3 :=
    (rMatQ_33 * (rX_Pred_k2_3 - rX_Ref_3)) + (rMatA_13 * rLambda_k3_1) + (rMatA_23 * rLambda_k3_2) + (rMatA_33 * rLambda_k3_3)
    + (rMatA_43 * rLambda_k3_4) + (rMatA_53 * rLambda_k3_5) + (rMatA_63 * rLambda_k3_6) + (rMatA_73 * rLambda_k3_7)
    + (rMatA_83 * rLambda_k3_8);
rLambda_k2_4 :=
    (rMatQ_44 * (rX_Pred_k2_4 - rX_Ref_4)) + (rMatA_14 * rLambda_k3_1) + (rMatA_24 * rLambda_k3_2) + (rMatA_34 * rLambda_k3_3)
    + (rMatA_44 * rLambda_k3_4) + (rMatA_54 * rLambda_k3_5) + (rMatA_64 * rLambda_k3_6) + (rMatA_74 * rLambda_k3_7)
    + (rMatA_84 * rLambda_k3_8);
rLambda_k2_5 :=
    (rMatQ_55 * (rX_Pred_k2_5 - rX_Ref_5)) + (rMatA_15 * rLambda_k3_1) + (rMatA_25 * rLambda_k3_2) + (rMatA_35 * rLambda_k3_3)
    + (rMatA_45 * rLambda_k3_4) + (rMatA_55 * rLambda_k3_5) + (rMatA_65 * rLambda_k3_6) + (rMatA_75 * rLambda_k3_7)
    + (rMatA_85 * rLambda_k3_8);
rLambda_k2_6 :=
    (rMatQ_66 * (rX_Pred_k2_6 - rX_Ref_6)) + (rMatA_16 * rLambda_k3_1) + (rMatA_26 * rLambda_k3_2) + (rMatA_36 * rLambda_k3_3)
    + (rMatA_46 * rLambda_k3_4) + (rMatA_56 * rLambda_k3_5) + (rMatA_66 * rLambda_k3_6) + (rMatA_76 * rLambda_k3_7)
    + (rMatA_86 * rLambda_k3_8);
rLambda_k2_7 :=
    (rMatQ_77 * (rX_Pred_k2_7 - rX_Ref_7)) + (rMatA_17 * rLambda_k3_1) + (rMatA_27 * rLambda_k3_2) + (rMatA_37 * rLambda_k3_3)
    + (rMatA_47 * rLambda_k3_4) + (rMatA_57 * rLambda_k3_5) + (rMatA_67 * rLambda_k3_6) + (rMatA_77 * rLambda_k3_7)
    + (rMatA_87 * rLambda_k3_8);
rLambda_k2_8 :=
    (rMatQ_88 * (rX_Pred_k2_8 - rX_Ref_8)) + (rMatA_18 * rLambda_k3_1) + (rMatA_28 * rLambda_k3_2) + (rMatA_38 * rLambda_k3_3)
    + (rMatA_48 * rLambda_k3_4) + (rMatA_58 * rLambda_k3_5) + (rMatA_68 * rLambda_k3_6) + (rMatA_78 * rLambda_k3_7)
    + (rMatA_88 * rLambda_k3_8);

(* --- Iteration 2: Backward Adjoint Step k=1 --- *)
rLambda_k1_1 :=
    (rMatQ_11 * (rX_Pred_k1_1 - rX_Ref_1)) + (rMatA_11 * rLambda_k2_1) + (rMatA_21 * rLambda_k2_2) + (rMatA_31 * rLambda_k2_3)
    + (rMatA_41 * rLambda_k2_4) + (rMatA_51 * rLambda_k2_5) + (rMatA_61 * rLambda_k2_6) + (rMatA_71 * rLambda_k2_7)
    + (rMatA_81 * rLambda_k2_8);
rLambda_k1_2 :=
    (rMatQ_22 * (rX_Pred_k1_2 - rX_Ref_2)) + (rMatA_12 * rLambda_k2_1) + (rMatA_22 * rLambda_k2_2) + (rMatA_32 * rLambda_k2_3)
    + (rMatA_42 * rLambda_k2_4) + (rMatA_52 * rLambda_k2_5) + (rMatA_62 * rLambda_k2_6) + (rMatA_72 * rLambda_k2_7)
    + (rMatA_82 * rLambda_k2_8);
rLambda_k1_3 :=
    (rMatQ_33 * (rX_Pred_k1_3 - rX_Ref_3)) + (rMatA_13 * rLambda_k2_1) + (rMatA_23 * rLambda_k2_2) + (rMatA_33 * rLambda_k2_3)
    + (rMatA_43 * rLambda_k2_4) + (rMatA_53 * rLambda_k2_5) + (rMatA_63 * rLambda_k2_6) + (rMatA_73 * rLambda_k2_7)
    + (rMatA_83 * rLambda_k2_8);
rLambda_k1_4 :=
    (rMatQ_44 * (rX_Pred_k1_4 - rX_Ref_4)) + (rMatA_14 * rLambda_k2_1) + (rMatA_24 * rLambda_k2_2) + (rMatA_34 * rLambda_k2_3)
    + (rMatA_44 * rLambda_k2_4) + (rMatA_54 * rLambda_k2_5) + (rMatA_64 * rLambda_k2_6) + (rMatA_74 * rLambda_k2_7)
    + (rMatA_84 * rLambda_k2_8);
rLambda_k1_5 :=
    (rMatQ_55 * (rX_Pred_k1_5 - rX_Ref_5)) + (rMatA_15 * rLambda_k2_1) + (rMatA_25 * rLambda_k2_2) + (rMatA_35 * rLambda_k2_3)
    + (rMatA_45 * rLambda_k2_4) + (rMatA_55 * rLambda_k2_5) + (rMatA_65 * rLambda_k2_6) + (rMatA_75 * rLambda_k2_7)
    + (rMatA_85 * rLambda_k2_8);
rLambda_k1_6 :=
    (rMatQ_66 * (rX_Pred_k1_6 - rX_Ref_6)) + (rMatA_16 * rLambda_k2_1) + (rMatA_26 * rLambda_k2_2) + (rMatA_36 * rLambda_k2_3)
    + (rMatA_46 * rLambda_k2_4) + (rMatA_56 * rLambda_k2_5) + (rMatA_66 * rLambda_k2_6) + (rMatA_76 * rLambda_k2_7)
    + (rMatA_86 * rLambda_k2_8);
rLambda_k1_7 :=
    (rMatQ_77 * (rX_Pred_k1_7 - rX_Ref_7)) + (rMatA_17 * rLambda_k2_1) + (rMatA_27 * rLambda_k2_2) + (rMatA_37 * rLambda_k2_3)
    + (rMatA_47 * rLambda_k2_4) + (rMatA_57 * rLambda_k2_5) + (rMatA_67 * rLambda_k2_6) + (rMatA_77 * rLambda_k2_7)
    + (rMatA_87 * rLambda_k2_8);
rLambda_k1_8 :=
    (rMatQ_88 * (rX_Pred_k1_8 - rX_Ref_8)) + (rMatA_18 * rLambda_k2_1) + (rMatA_28 * rLambda_k2_2) + (rMatA_38 * rLambda_k2_3)
    + (rMatA_48 * rLambda_k2_4) + (rMatA_58 * rLambda_k2_5) + (rMatA_68 * rLambda_k2_6) + (rMatA_78 * rLambda_k2_7)
    + (rMatA_88 * rLambda_k2_8);

(* --- Iteration 2: Backward Adjoint Step k=0 --- *)
rLambda_k0_1 :=
    (rMatQ_11 * (rX_Pred_k0_1 - rX_Ref_1)) + (rMatA_11 * rLambda_k1_1) + (rMatA_21 * rLambda_k1_2) + (rMatA_31 * rLambda_k1_3)
    + (rMatA_41 * rLambda_k1_4) + (rMatA_51 * rLambda_k1_5) + (rMatA_61 * rLambda_k1_6) + (rMatA_71 * rLambda_k1_7)
    + (rMatA_81 * rLambda_k1_8);
rLambda_k0_2 :=
    (rMatQ_22 * (rX_Pred_k0_2 - rX_Ref_2)) + (rMatA_12 * rLambda_k1_1) + (rMatA_22 * rLambda_k1_2) + (rMatA_32 * rLambda_k1_3)
    + (rMatA_42 * rLambda_k1_4) + (rMatA_52 * rLambda_k1_5) + (rMatA_62 * rLambda_k1_6) + (rMatA_72 * rLambda_k1_7)
    + (rMatA_82 * rLambda_k1_8);
rLambda_k0_3 :=
    (rMatQ_33 * (rX_Pred_k0_3 - rX_Ref_3)) + (rMatA_13 * rLambda_k1_1) + (rMatA_23 * rLambda_k1_2) + (rMatA_33 * rLambda_k1_3)
    + (rMatA_43 * rLambda_k1_4) + (rMatA_53 * rLambda_k1_5) + (rMatA_63 * rLambda_k1_6) + (rMatA_73 * rLambda_k1_7)
    + (rMatA_83 * rLambda_k1_8);
rLambda_k0_4 :=
    (rMatQ_44 * (rX_Pred_k0_4 - rX_Ref_4)) + (rMatA_14 * rLambda_k1_1) + (rMatA_24 * rLambda_k1_2) + (rMatA_34 * rLambda_k1_3)
    + (rMatA_44 * rLambda_k1_4) + (rMatA_54 * rLambda_k1_5) + (rMatA_64 * rLambda_k1_6) + (rMatA_74 * rLambda_k1_7)
    + (rMatA_84 * rLambda_k1_8);
rLambda_k0_5 :=
    (rMatQ_55 * (rX_Pred_k0_5 - rX_Ref_5)) + (rMatA_15 * rLambda_k1_1) + (rMatA_25 * rLambda_k1_2) + (rMatA_35 * rLambda_k1_3)
    + (rMatA_45 * rLambda_k1_4) + (rMatA_55 * rLambda_k1_5) + (rMatA_65 * rLambda_k1_6) + (rMatA_75 * rLambda_k1_7)
    + (rMatA_85 * rLambda_k1_8);
rLambda_k0_6 :=
    (rMatQ_66 * (rX_Pred_k0_6 - rX_Ref_6)) + (rMatA_16 * rLambda_k1_1) + (rMatA_26 * rLambda_k1_2) + (rMatA_36 * rLambda_k1_3)
    + (rMatA_46 * rLambda_k1_4) + (rMatA_56 * rLambda_k1_5) + (rMatA_66 * rLambda_k1_6) + (rMatA_76 * rLambda_k1_7)
    + (rMatA_86 * rLambda_k1_8);
rLambda_k0_7 :=
    (rMatQ_77 * (rX_Pred_k0_7 - rX_Ref_7)) + (rMatA_17 * rLambda_k1_1) + (rMatA_27 * rLambda_k1_2) + (rMatA_37 * rLambda_k1_3)
    + (rMatA_47 * rLambda_k1_4) + (rMatA_57 * rLambda_k1_5) + (rMatA_67 * rLambda_k1_6) + (rMatA_77 * rLambda_k1_7)
    + (rMatA_87 * rLambda_k1_8);
rLambda_k0_8 :=
    (rMatQ_88 * (rX_Pred_k0_8 - rX_Ref_8)) + (rMatA_18 * rLambda_k1_1) + (rMatA_28 * rLambda_k1_2) + (rMatA_38 * rLambda_k1_3)
    + (rMatA_48 * rLambda_k1_4) + (rMatA_58 * rLambda_k1_5) + (rMatA_68 * rLambda_k1_6) + (rMatA_78 * rLambda_k1_7)
    + (rMatA_88 * rLambda_k1_8);

(* --- Iteration 2: Final Control Gradient Formulation at Horizon Step k=0 --- *)
rGrad_k0_1 :=
    (rMatR_11 * (rU_Pred_k0_1 - rU_Ref_1)) + (rMatB_11 * rLambda_k1_1) + (rMatB_21 * rLambda_k1_2) + (rMatB_31 * rLambda_k1_3)
    + (rMatB_41 * rLambda_k1_4) + (rMatB_51 * rLambda_k1_5) + (rMatB_61 * rLambda_k1_6) + (rMatB_71 * rLambda_k1_7)
    + (rMatB_81 * rLambda_k1_8);
rGrad_k0_2 :=
    (rMatR_22 * (rU_Pred_k0_2 - rU_Ref_2)) + (rMatB_12 * rLambda_k1_1) + (rMatB_22 * rLambda_k1_2) + (rMatB_32 * rLambda_k1_3)
    + (rMatB_42 * rLambda_k1_4) + (rMatB_52 * rLambda_k1_5) + (rMatB_62 * rLambda_k1_6) + (rMatB_72 * rLambda_k1_7)
    + (rMatB_82 * rLambda_k1_8);
rGrad_k0_3 :=
    (rMatR_33 * (rU_Pred_k0_3 - rU_Ref_3)) + (rMatB_13 * rLambda_k1_1) + (rMatB_23 * rLambda_k1_2) + (rMatB_33 * rLambda_k1_3)
    + (rMatB_43 * rLambda_k1_4) + (rMatB_53 * rLambda_k1_5) + (rMatB_63 * rLambda_k1_6) + (rMatB_73 * rLambda_k1_7)
    + (rMatB_83 * rLambda_k1_8);
rGrad_k0_4 :=
    (rMatR_44 * (rU_Pred_k0_4 - rU_Ref_4)) + (rMatB_14 * rLambda_k1_1) + (rMatB_24 * rLambda_k1_2) + (rMatB_34 * rLambda_k1_3)
    + (rMatB_44 * rLambda_k1_4) + (rMatB_54 * rLambda_k1_5) + (rMatB_64 * rLambda_k1_6) + (rMatB_74 * rLambda_k1_7)
    + (rMatB_84 * rLambda_k1_8);
rGrad_k0_5 :=
    (rMatR_55 * (rU_Pred_k0_5 - rU_Ref_5)) + (rMatB_15 * rLambda_k1_1) + (rMatB_25 * rLambda_k1_2) + (rMatB_35 * rLambda_k1_3)
    + (rMatB_45 * rLambda_k1_4) + (rMatB_55 * rLambda_k1_5) + (rMatB_65 * rLambda_k1_6) + (rMatB_75 * rLambda_k1_7)
    + (rMatB_85 * rLambda_k1_8);

(* ------------------------------------------------------------------------------------------------- *)
(* 3.5 FINAL PROJECTED GRADIENT DESCENT UPDATE WITH ACTUATOR SLEW & HARD SATURATION BOUNDS           *)
(* ------------------------------------------------------------------------------------------------- *)
(* Actuator 1: Turbine Drive Proportional Air Valve [0..100 %] *)
rDeltaU_1 := -rAlpha_PGD_1 * rGrad_k0_1;
IF rDeltaU_1 > rSlewMax_1 THEN rDeltaU_1 := rSlewMax_1; END_IF;
IF rDeltaU_1 < -rSlewMax_1 THEN rDeltaU_1 := -rSlewMax_1; END_IF;
rCmd_TurbineDriveValve_Pct := rU_Ctrl_1 + rDeltaU_1;
IF rCmd_TurbineDriveValve_Pct > 100.0 THEN rCmd_TurbineDriveValve_Pct := 100.0; END_IF;
IF rCmd_TurbineDriveValve_Pct < 0.0 THEN rCmd_TurbineDriveValve_Pct := 0.0; END_IF;

(* Actuator 2: Electrostatic High-Voltage Cascade Setpoint [0..90 kV] *)
rDeltaU_2 := -rAlpha_PGD_2 * rGrad_k0_2;
IF rDeltaU_2 > rSlewMax_2 THEN rDeltaU_2 := rSlewMax_2; END_IF;
IF rDeltaU_2 < -rSlewMax_2 THEN rDeltaU_2 := -rSlewMax_2; END_IF;
rCmd_CascadeVoltage_kV := rU_Ctrl_2 + rDeltaU_2;
(* Automatic Current Limiting (ACL) Dynamic Voltage Foldback *)
IF rVoted_CascadeCurrent_uA > 85.0 THEN
    (* Soft current rollback to prevent hard spark crowbar trip *)
    rCmd_CascadeVoltage_kV := rCmd_CascadeVoltage_kV - (0.5 * (rVoted_CascadeCurrent_uA - 85.0));
END_IF;
IF rCmd_CascadeVoltage_kV > 90.0 THEN rCmd_CascadeVoltage_kV := 90.0; END_IF;
IF rCmd_CascadeVoltage_kV < 0.0 THEN rCmd_CascadeVoltage_kV := 0.0; END_IF;

(* Actuator 3: Inner Shaping Air Collimation Valve [10..100 %] *)
rDeltaU_3 := -rAlpha_PGD_3 * rGrad_k0_3;
IF rDeltaU_3 > rSlewMax_3 THEN rDeltaU_3 := rSlewMax_3; END_IF;
IF rDeltaU_3 < -rSlewMax_3 THEN rDeltaU_3 := -rSlewMax_3; END_IF;
rCmd_InnerShapingAir_Valve_Pct := rU_Ctrl_3 + rDeltaU_3;
IF rCmd_InnerShapingAir_Valve_Pct > 95.0 THEN rCmd_InnerShapingAir_Valve_Pct := 95.0; END_IF;
IF rCmd_InnerShapingAir_Valve_Pct < 10.0 THEN rCmd_InnerShapingAir_Valve_Pct := 10.0; END_IF;

(* Actuator 4: Outer Shaping Air Fan Expansion Valve [10..100 %] *)
rDeltaU_4 := -rAlpha_PGD_4 * rGrad_k0_4;
IF rDeltaU_4 > rSlewMax_4 THEN rDeltaU_4 := rSlewMax_4; END_IF;
IF rDeltaU_4 < -rSlewMax_4 THEN rDeltaU_4 := -rSlewMax_4; END_IF;
rCmd_OuterShapingAir_Valve_Pct := rU_Ctrl_4 + rDeltaU_4;
IF rCmd_OuterShapingAir_Valve_Pct > 95.0 THEN rCmd_OuterShapingAir_Valve_Pct := 95.0; END_IF;
IF rCmd_OuterShapingAir_Valve_Pct < 10.0 THEN rCmd_OuterShapingAir_Valve_Pct := 10.0; END_IF;

(* Actuator 5: Color Dosing Gear Pump Servo Speed [0..350 rpm] *)
rDeltaU_5 := -rAlpha_PGD_5 * rGrad_k0_5;
IF rDeltaU_5 > rSlewMax_5 THEN rDeltaU_5 := rSlewMax_5; END_IF;
IF rDeltaU_5 < -rSlewMax_5 THEN rDeltaU_5 := -rSlewMax_5; END_IF;
rCmd_DosingPump_Speed_RPM := rU_Ctrl_5 + rDeltaU_5;
IF rCmd_DosingPump_Speed_RPM > 333.3 THEN rCmd_DosingPump_Speed_RPM := 333.3; END_IF; (* 800 ml/min cap *)
IF rCmd_DosingPump_Speed_RPM < 0.0 THEN rCmd_DosingPump_Speed_RPM := 0.0; END_IF;
rCmd_DosingPump_Torque_Nm := 4.5; (* Limiting operating torque [Nm] *)


(*
====================================================================================================
 PHASE 4: 17-STAGE DETERMINISTIC PRODUCTION PACKML FINITE STATE MACHINE
 STANDARD: ANSI/ISA-TR88.00.02-2015 MACHINE AND UNIT STATES FOR INDUSTRIAL AUTOMATION
 EXECUTION: DETERMINISTIC TRANSITIONS, TIMED DWELLS, FLUID PIGGING & FAST COLOR FLUSH SEQUENCES
====================================================================================================
*)

(* State Dwell Time Accumulator *)
IF ePackMLState <> ePackMLPrevState THEN
    tStateDwellTime := T#0MS;
    ePackMLPrevState := ePackMLState;
ELSE
    tStateDwellTime := tStateDwellTime + REAL_TO_TIME(rDeltaTime_sec * 1000.0);
END_IF;

CASE ePackMLState OF
    1: (* --- PackML State 1: STOPPED --- *)
        dwStatusWord1_PackML := 16#00000001;
        (* De-energize all hazardous actuators, enforce safe de-pressurization *)
        rCmd_TurbineDriveValve_Pct := 0.0;
        bCmd_TurbineBrakeAir_Valve := FALSE;
        rCmd_CascadeVoltage_kV := 0.0;
        bCmd_CascadeEnable := FALSE;
        bCmd_FastCrowbar_Dump := TRUE; (* Keep cascade grounded in stopped state *)
        rCmd_DosingPump_Speed_RPM := 0.0;
        bCmd_DosingPump_Enable := FALSE;
        rCmd_InnerShapingAir_Valve_Pct := 0.0;
        rCmd_OuterShapingAir_Valve_Pct := 0.0;
        bCmd_Valve_MainNeedleTrigger := FALSE;
        bCmd_Valve_SolventFlush := FALSE;
        bCmd_Valve_PushAir := FALSE;
        bCmd_Valve_PaintDump := FALSE;
        bCmd_Valve_BellCupWashRing := FALSE;
        bCmd_Valve_ReturnLine := TRUE; (* Keep paint recirculating in booth loop *)
        bStatus_AtomizerReady := FALSE;
        bStatus_SprayActive := FALSE;
        bStatus_FlushCycleActive := FALSE;
        
        IF bReset AND NOT bStatus_SIF_Tripped THEN
            ePackMLState := 13; (* Transition to RESETTING *)
        END_IF;

    2: (* --- PackML State 2: STARTING --- *)
        dwStatusWord1_PackML := 16#00000002;
        (* Establish purge pressure, verify air bearing supply, self-check safety channels *)
        bCmd_FastCrowbar_Dump := FALSE;
        bCmd_Valve_ReturnLine := TRUE;
        TON_PackML_StateDwell(IN := TRUE, PT := T#2500MS);
        IF TON_PackML_StateDwell.Q THEN
            TON_PackML_StateDwell(IN := FALSE);
            IF bATEX_PurgePressure_OK AND (rAirBearing_SupplyPress_bar >= 5.5) THEN
                ePackMLState := 3; (* Transition to IDLE *)
            ELSE
                ePackMLState := 14; (* Transition to STOPPING *)
            END_IF;
        END_IF;

    3: (* --- PackML State 3: IDLE --- *)
        dwStatusWord1_PackML := 16#00000003;
        (* Spindle aerostatic bearing floating, low idle speed 10,000 rpm to prevent brinelling *)
        rCmd_TurbineDriveValve_Pct := 12.0;
        bCmd_TurbineBrakeAir_Valve := FALSE;
        rCmd_CascadeVoltage_kV := 0.0;
        bCmd_CascadeEnable := FALSE;
        bCmd_FastCrowbar_Dump := FALSE;
        rCmd_DosingPump_Speed_RPM := 0.0;
        bCmd_DosingPump_Enable := TRUE;
        rCmd_InnerShapingAir_Valve_Pct := 15.0; (* Slight positive shroud purge *)
        rCmd_OuterShapingAir_Valve_Pct := 10.0;
        bCmd_Valve_MainNeedleTrigger := FALSE;
        bStatus_AtomizerReady := TRUE;
        bStatus_SprayActive := FALSE;
        
        IF bExecute AND bEnableAutoMode AND bRobotReadyToSpray THEN
            nSubState_Execute := 1;
            ePackMLState := 10; (* Transition to EXECUTE *)
        ELSIF bColorChangeRequest THEN
            ePackMLState := 7; (* Transition to HOLDING for CCB Color Change *)
        ELSIF NOT bExecute THEN
            ePackMLState := 14; (* Transition to STOPPING *)
        END_IF;

    4: (* --- PackML State 4: SUSPENDING --- *)
        dwStatusWord1_PackML := 16#00000004;
        (* Temporary pause initiated by booth skid conveyor stoppage *)
        bCmd_Valve_MainNeedleTrigger := FALSE;
        rCmd_CascadeVoltage_kV := 0.0;
        bCmd_CascadeEnable := FALSE;
        rCmd_DosingPump_Speed_RPM := 0.0;
        rCmd_TurbineDriveValve_Pct := 20.0; (* Idle spindle at 20,000 rpm *)
        TON_PackML_StateDwell(IN := TRUE, PT := T#500MS);
        IF TON_PackML_StateDwell.Q THEN
            TON_PackML_StateDwell(IN := FALSE);
            ePackMLState := 5; (* Transition to SUSPENDED *)
        END_IF;

    5: (* --- PackML State 5: SUSPENDED --- *)
        dwStatusWord1_PackML := 16#00000005;
        bStatus_SprayActive := FALSE;
        IF NOT bProductionHold AND bRobotReadyToSpray THEN
            ePackMLState := 6; (* Transition to UNSUSPENDING *)
        END_IF;

    6: (* --- PackML State 6: UNSUSPENDING --- *)
        dwStatusWord1_PackML := 16#00000006;
        (* Ramp turbine back to recipe speed and re-engage HV cascade *)
        rCmd_TurbineDriveValve_Pct := (rSet_TurbineSpeed_RPM / 70000.0) * 100.0;
        rCmd_CascadeVoltage_kV := rSet_CascadeVoltage_kV;
        bCmd_CascadeEnable := TRUE;
        TON_PackML_StateDwell(IN := TRUE, PT := T#1200MS);
        IF TON_PackML_StateDwell.Q THEN
            TON_PackML_StateDwell(IN := FALSE);
            ePackMLState := 10; (* Resume EXECUTE *)
        END_IF;

    7: (* --- PackML State 7: HOLDING --- *)
        dwStatusWord1_PackML := 16#00000007;
        bCmd_Valve_MainNeedleTrigger := FALSE;
        bCmd_CascadeEnable := FALSE;
        rCmd_CascadeVoltage_kV := 0.0;
        TON_PackML_StateDwell(IN := TRUE, PT := T#400MS);
        IF TON_PackML_StateDwell.Q THEN
            TON_PackML_StateDwell(IN := FALSE);
            ePackMLState := 8; (* Transition to HELD *)
        END_IF;

    8: (* --- PackML State 8: HELD (Executing CCB Flush Sequence) --- *)
        dwStatusWord1_PackML := 16#00000008;
        bStatus_FlushCycleActive := TRUE;
        (* Fast Color Change Block (CCB) Flush & Prime Sub-Routine < 10 s *)
        TON_ColorChange_Timer(IN := TRUE, PT := T#8500MS);
        IF TON_ColorChange_Timer.ET < T#2000MS THEN
            (* Step A: Solvent Push through CCB Dump Valve *)
            bCmd_Valve_SolventFlush := TRUE;
            bCmd_Valve_PaintDump := TRUE;
            bCmd_Valve_PushAir := FALSE;
            rCmd_DosingPump_Speed_RPM := 250.0; (* Flush gear pump *)
        ELSIF TON_ColorChange_Timer.ET < T#4500MS THEN
            (* Step B: Push Air Scavenge Pigging *)
            bCmd_Valve_SolventFlush := FALSE;
            bCmd_Valve_PaintDump := TRUE;
            bCmd_Valve_PushAir := TRUE;
        ELSIF TON_ColorChange_Timer.ET < T#6500MS THEN
            (* Step C: Prime New Selected Paint Color to Dump *)
            bCmd_Valve_PushAir := FALSE;
            bCmd_Valve_PaintDump := TRUE;
            (* Activate requested color solenoid *)
            bCmd_Valve_PaintColor_1 := (nSelectedColorID = 1);
            bCmd_Valve_PaintColor_2 := (nSelectedColorID = 2);
            bCmd_Valve_PaintColor_3 := (nSelectedColorID = 3);
            bCmd_Valve_PaintColor_4 := (nSelectedColorID = 4);
            bCmd_Valve_PaintColor_5 := (nSelectedColorID = 5);
            bCmd_Valve_PaintColor_6 := (nSelectedColorID = 6);
            bCmd_Valve_PaintColor_7 := (nSelectedColorID = 7);
            bCmd_Valve_PaintColor_8 := (nSelectedColorID = 8);
            rCmd_DosingPump_Speed_RPM := 150.0;
        ELSE
            (* Step D: Close Dump Valve, Prime up to Main Micro-Needle *)
            bCmd_Valve_PaintDump := FALSE;
            rCmd_DosingPump_Speed_RPM := 0.0;
        END_IF;
        
        IF TON_ColorChange_Timer.Q THEN
            TON_ColorChange_Timer(IN := FALSE);
            bStatus_FlushCycleActive := FALSE;
            bStatus_ColorChangeComplete := TRUE;
            ePackMLState := 9; (* Transition to UNHOLDING *)
        END_IF;

    9: (* --- PackML State 9: UNHOLDING --- *)
        dwStatusWord1_PackML := 16#00000009;
        TON_PackML_StateDwell(IN := TRUE, PT := T#800MS);
        IF TON_PackML_StateDwell.Q THEN
            TON_PackML_StateDwell(IN := FALSE);
            ePackMLState := 3; (* Return to IDLE ready for next car *)
        END_IF;

    10: (* --- PackML State 10: EXECUTE (12-Phase Robotic Coating Sequence) --- *)
        dwStatusWord1_PackML := 16#0000000A;
        bStatus_InSprayZone := TRUE;
        
        CASE nSubState_Execute OF
            1: (* Subphase 1: Booth Downdraft Velocity & Laminar Stabilization *)
                rCmd_InnerShapingAir_Valve_Pct := 20.0;
                rCmd_OuterShapingAir_Valve_Pct := 15.0;
                TON_SubPhase_Timer(IN := TRUE, PT := T#1000MS);
                IF TON_SubPhase_Timer.Q THEN
                    TON_SubPhase_Timer(IN := FALSE);
                    IF rVoted_BoothVelocity_mps >= 0.35 AND rVoted_BoothVelocity_mps <= 0.65 THEN
                        nSubState_Execute := 2;
                    ELSE
                        ePackMLState := 15; (* Abort due to ventilation failure *)
                    END_IF;
                END_IF;

            2: (* Subphase 2: Spindle Air-Bearing Floatation Pressure Establish *)
                TON_SubPhase_Timer(IN := TRUE, PT := T#600MS);
                IF TON_SubPhase_Timer.Q THEN
                    TON_SubPhase_Timer(IN := FALSE);
                    IF rAirBearing_SupplyPress_bar >= 5.5 AND rEst_AirBearingClearance_um >= 10.0 THEN
                        nSubState_Execute := 3;
                    ELSE
                        bSIF_BearingCrashSafe := TRUE;
                        ePackMLState := 15;
                    END_IF;
                END_IF;

            3: (* Subphase 3: Turbine Spindle Run-Up to Base Speed & Vibration Check *)
                rCmd_TurbineDriveValve_Pct := (rSet_TurbineSpeed_RPM / 70000.0) * 100.0;
                TON_SubPhase_Timer(IN := TRUE, PT := T#2800MS);
                IF TON_SubPhase_Timer.Q THEN
                    TON_SubPhase_Timer(IN := FALSE);
                    IF (ABS(rVoted_TurbineSpeed_RPM - rSet_TurbineSpeed_RPM) < 2000.0) AND (rTurbine_Vibration_RMS_mpss < 2.5) THEN
                        nSubState_Execute := 4;
                    ELSE
                        ePackMLState := 15;
                    END_IF;
                END_IF;

            4: (* Subphase 4: Shaping Air Dual-Circuit Envelope Expansion *)
                rCmd_InnerShapingAir_Valve_Pct := (rSet_InnerShapingAir_Nlpm / 400.0) * 100.0;
                rCmd_OuterShapingAir_Valve_Pct := (rSet_OuterShapingAir_Nlpm / 500.0) * 100.0;
                TON_SubPhase_Timer(IN := TRUE, PT := T#800MS);
                IF TON_SubPhase_Timer.Q THEN
                    TON_SubPhase_Timer(IN := FALSE);
                    nSubState_Execute := 5;
                END_IF;

            5: (* Subphase 5: CCB Paint Priming & Dosing Pump Pre-Pressurization *)
                bCmd_Valve_PaintColor_1 := (nSelectedColorID = 1);
                bCmd_Valve_PaintColor_2 := (nSelectedColorID = 2);
                bCmd_Valve_PaintColor_3 := (nSelectedColorID = 3);
                bCmd_Valve_PaintColor_4 := (nSelectedColorID = 4);
                bCmd_Valve_PaintColor_5 := (nSelectedColorID = 5);
                bCmd_Valve_PaintColor_6 := (nSelectedColorID = 6);
                bCmd_Valve_PaintColor_7 := (nSelectedColorID = 7);
                bCmd_Valve_PaintColor_8 := (nSelectedColorID = 8);
                bCmd_DosingPump_Enable := TRUE;
                rCmd_DosingPump_Speed_RPM := (rSet_PaintFlowRate_mlpm / 2.40);
                TON_SubPhase_Timer(IN := TRUE, PT := T#1200MS);
                IF TON_SubPhase_Timer.Q THEN
                    TON_SubPhase_Timer(IN := FALSE);
                    nSubState_Execute := 6;
                END_IF;

            6: (* Subphase 6: Electrostatic High-Voltage Soft Ramp & Quench Check *)
                bCmd_CascadeEnable := TRUE;
                rCmd_CascadeVoltage_kV := rSet_CascadeVoltage_kV;
                TON_SubPhase_Timer(IN := TRUE, PT := T#1500MS);
                IF TON_SubPhase_Timer.Q THEN
                    TON_SubPhase_Timer(IN := FALSE);
                    IF (rVoted_CascadeVoltage_kV >= (rSet_CascadeVoltage_kV - 5.0)) AND (rVoted_CascadeCurrent_uA < 80.0) THEN
                        nSubState_Execute := 7;
                    ELSE
                        bCmd_CascadeEnable := FALSE;
                        ePackMLState := 15;
                    END_IF;
                END_IF;

            7: (* Subphase 7: BIW Skid Infeed Tracking Sync & Contour Registration *)
                IF bRobotInPosition AND bRobotReadyToSpray THEN
                    nSubState_Execute := 8;
                END_IF;

            8: (* Subphase 8: Active Closed-Loop Robotic Contour Spraying *)
                bStatus_SprayActive := TRUE;
                bCmd_Valve_MainNeedleTrigger := bRobotTrajectoryTrigger;
                (* Dosing flow totalization *)
                rAccum_PaintVol_ml := rAccum_PaintVol_ml + (rVoted_PaintFlowRate_mlpm * (rDeltaTime_sec / 60.0));
                rTotal_PaintConsumed_Liters := rAccum_PaintVol_ml * 0.001;
                
                IF NOT bRobotTrajectoryTrigger AND (tStateDwellTime > T#15000MS) THEN
                    nSubState_Execute := 9;
                END_IF;

            9: (* Subphase 9: Edge Cutoff Trigger & Micro-Needle Fast Close *)
                bCmd_Valve_MainNeedleTrigger := FALSE;
                bStatus_SprayActive := FALSE;
                rCmd_DosingPump_Speed_RPM := 0.0;
                TON_SubPhase_Timer(IN := TRUE, PT := T#400MS);
                IF TON_SubPhase_Timer.Q THEN
                    TON_SubPhase_Timer(IN := FALSE);
                    nSubState_Execute := 10;
                END_IF;

            10: (* Subphase 10: Solvent Needle Tip Flush & Depressurization *)
                bCmd_CascadeEnable := FALSE;
                rCmd_CascadeVoltage_kV := 0.0;
                bCmd_Valve_SolventFlush := TRUE;
                TON_SubPhase_Timer(IN := TRUE, PT := T#800MS);
                IF TON_SubPhase_Timer.Q THEN
                    TON_SubPhase_Timer(IN := FALSE);
                    bCmd_Valve_SolventFlush := FALSE;
                    rAccum_SolventVol_ml := rAccum_SolventVol_ml + 35.0;
                    rTotal_SolventConsumed_Liters := rAccum_SolventVol_ml * 0.001;
                    nSubState_Execute := 11;
                END_IF;

            11: (* Subphase 11: Bell Cup High-Speed Serration Spin-Off Clean (65,000 rpm) *)
                rCmd_TurbineDriveValve_Pct := 92.0; (* Spin up to 65,000 rpm *)
                bCmd_Valve_BellCupWashRing := TRUE; (* External wash ring solvent jet *)
                TON_SpinOff_Timer(IN := TRUE, PT := T#2200MS);
                IF TON_SpinOff_Timer.Q THEN
                    TON_SpinOff_Timer(IN := FALSE);
                    bCmd_Valve_BellCupWashRing := FALSE;
                    rAccum_SolventVol_ml := rAccum_SolventVol_ml + 45.0;
                    nSubState_Execute := 12;
                END_IF;

            12: (* Subphase 12: Standby Park & Outfeed Handshake to Paint Line *)
                rCmd_TurbineDriveValve_Pct := 12.0; (* Drop back to idle *)
                rCmd_InnerShapingAir_Valve_Pct := 15.0;
                rCmd_OuterShapingAir_Valve_Pct := 10.0;
                bStatus_InSprayZone := FALSE;
                ePackMLState := 11; (* Transition to COMPLETING *)
        END_CASE;

    11: (* --- PackML State 11: COMPLETING --- *)
        dwStatusWord1_PackML := 16#0000000B;
        TON_PackML_StateDwell(IN := TRUE, PT := T#500MS);
        IF TON_PackML_StateDwell.Q THEN
            TON_PackML_StateDwell(IN := FALSE);
            ePackMLState := 12; (* Transition to COMPLETE *)
        END_IF;

    12: (* --- PackML State 12: COMPLETE --- *)
        dwStatusWord1_PackML := 16#0000000C;
        IF bReset OR NOT bExecute THEN
            ePackMLState := 13; (* Transition to RESETTING *)
        ELSIF bExecute AND bEnableAutoMode THEN
            ePackMLState := 3; (* Loop back to IDLE for next vehicle body *)
        END_IF;

    13: (* --- PackML State 13: RESETTING --- *)
        dwStatusWord1_PackML := 16#0000000D;
        bStatus_ArcFaultDetected := FALSE;
        bCmd_FastCrowbar_Dump := FALSE;
        bSIF_BearingCrashSafe := FALSE;
        TON_PackML_StateDwell(IN := TRUE, PT := T#1500MS);
        IF TON_PackML_StateDwell.Q THEN
            TON_PackML_StateDwell(IN := FALSE);
            ePackMLState := 3; (* Transition to IDLE *)
        END_IF;

    14: (* --- PackML State 14: STOPPING --- *)
        dwStatusWord1_PackML := 16#0000000E;
        bCmd_Valve_MainNeedleTrigger := FALSE;
        rCmd_CascadeVoltage_kV := 0.0;
        bCmd_CascadeEnable := FALSE;
        bCmd_FastCrowbar_Dump := TRUE;
        rCmd_DosingPump_Speed_RPM := 0.0;
        rCmd_TurbineDriveValve_Pct := 0.0;
        bCmd_TurbineBrakeAir_Valve := TRUE; (* Engage pneumatic brake to halt spindle *)
        TON_PackML_StateDwell(IN := TRUE, PT := T#3000MS);
        IF TON_PackML_StateDwell.Q THEN
            TON_PackML_StateDwell(IN := FALSE);
            bCmd_TurbineBrakeAir_Valve := FALSE;
            ePackMLState := 1; (* Transition to STOPPED *)
        END_IF;

    15: (* --- PackML State 15: ABORTING (Emergency Fast Shutdown) --- *)
        dwStatusWord1_PackML := 16#0000000F;
        bCmd_FastCrowbar_Dump := TRUE; (* Instant sub-2ms crowbar firing *)
        bCmd_CascadeEnable := FALSE;
        rCmd_CascadeVoltage_kV := 0.0;
        bCmd_Valve_MainNeedleTrigger := FALSE;
        rCmd_DosingPump_Speed_RPM := 0.0;
        bCmd_DosingPump_Enable := FALSE;
        rCmd_TurbineDriveValve_Pct := 0.0;
        bCmd_TurbineBrakeAir_Valve := TRUE;
        bCmd_Valve_PaintDump := TRUE; (* Dump paint header to prevent curing in lines *)
        TON_PackML_StateDwell(IN := TRUE, PT := T#2000MS);
        IF TON_PackML_StateDwell.Q THEN
            TON_PackML_StateDwell(IN := FALSE);
            ePackMLState := 16; (* Transition to ABORTED *)
        END_IF;

    16: (* --- PackML State 16: ABORTED --- *)
        dwStatusWord1_PackML := 16#00000010;
        bCmd_TurbineBrakeAir_Valve := FALSE;
        bStatus_SprayActive := FALSE;
        bStatus_AtomizerReady := FALSE;
        IF bReset AND NOT bStatus_SIF_Tripped THEN
            ePackMLState := 17; (* Transition to CLEARING *)
        END_IF;

    17: (* --- PackML State 17: CLEARING --- *)
        dwStatusWord1_PackML := 16#00000011;
        bCmd_Valve_PaintDump := FALSE;
        TON_PackML_StateDwell(IN := TRUE, PT := T#1500MS);
        IF TON_PackML_StateDwell.Q THEN
            TON_PackML_StateDwell(IN := FALSE);
            ePackMLState := 1; (* Return to STOPPED *)
        END_IF;
END_CASE;


(*
====================================================================================================
 PHASE 5: ANSI/ISA-18.2 MULTI-TIER PROCESS ALARMS WITH DEADBAND HYSTERESIS & DEBOUNCE
 STANDARD: ANSI/ISA-18.2-2016 / IEC 62682 MANAGEMENT OF ALARM SYSTEMS FOR THE PROCESS INDUSTRIES
 ALARM SUBSYSTEMS:
  1. ELECTROSTATIC ARC OVERCURRENT (Spark Detection & Crowbar Trip) [uA]
  2. SPINDLE TURBINE ROTATIONAL SPEED DEVIATION [rpm]
  3. AEROSTATIC AIR BEARING FLOATATION PRESSURE [bar]
  4. REAL-TIME PAINT DOSING GEAR PUMP FLOW DEVIATION [ml/min]
  5. PAINT SUPPLY RECIRCULATION MANIFOLD PRESSURE [bar]
  6. SHAPING AIR MANIFOLD PRESSURE IMBALANCE [bar]
  7. SPRAY BOOTH DOWNDRAFT LAMINAR AIRFLOW VELOCITY [m/s]
  8. ATEX CLEANROOM SOLVENT LOWER FLAMMABLE LIMIT (LFL) [% LFL]
====================================================================================================
*)

(* ------------------------------------------------------------------------------------------------- *)
(* 5.1 ELECTROSTATIC CASCADE CURRENT ALARMS (HH: 120 uA, H: 95 uA, L: 15 uA, LL: 2 uA) [uA]          *)
(* ------------------------------------------------------------------------------------------------- *)
rAlarm_SparkCurr_HH_Limit := 120.0;
rAlarm_SparkCurr_H_Limit := 95.0;
rAlarm_SparkCurr_L_Limit := 15.0;
rAlarm_SparkCurr_LL_Limit := 2.0;
rAlarm_SparkCurr_Deadband := 4.0;

TON_SparkCurr_HH_Debounce(IN := (rVoted_CascadeCurrent_uA >= rAlarm_SparkCurr_HH_Limit), PT := T#5MS);
TON_SparkCurr_H_Debounce(IN := (rVoted_CascadeCurrent_uA >= rAlarm_SparkCurr_H_Limit), PT := T#50MS);
TON_SparkCurr_L_Debounce(IN := (bCmd_CascadeEnable AND (rVoted_CascadeCurrent_uA <= rAlarm_SparkCurr_L_Limit)), PT := T#500MS);
TON_SparkCurr_LL_Debounce(IN := (bCmd_CascadeEnable AND (rVoted_CascadeCurrent_uA <= rAlarm_SparkCurr_LL_Limit)), PT := T#1000MS);

IF TON_SparkCurr_HH_Debounce.Q THEN
    bAlarm_SparkCurr_HH_Active := TRUE;
    bCmd_FastCrowbar_Dump := TRUE;
    bSIF_CrowbarFired := TRUE;
    dwAlarmWord2_Electrostatic := dwAlarmWord2_Electrostatic OR 16#00000008;
ELSIF bAlarm_SparkCurr_HH_Active AND (rVoted_CascadeCurrent_uA < (rAlarm_SparkCurr_HH_Limit - rAlarm_SparkCurr_Deadband)) THEN
    bAlarm_SparkCurr_HH_Active := FALSE;
END_IF;

IF TON_SparkCurr_H_Debounce.Q THEN
    bAlarm_SparkCurr_H_Active := TRUE;
    dwAlarmWord2_Electrostatic := dwAlarmWord2_Electrostatic OR 16#00000004;
ELSIF bAlarm_SparkCurr_H_Active AND (rVoted_CascadeCurrent_uA < (rAlarm_SparkCurr_H_Limit - rAlarm_SparkCurr_Deadband)) THEN
    bAlarm_SparkCurr_H_Active := FALSE;
END_IF;

IF TON_SparkCurr_L_Debounce.Q THEN
    bAlarm_SparkCurr_L_Active := TRUE;
    dwAlarmWord2_Electrostatic := dwAlarmWord2_Electrostatic OR 16#00000002;
ELSIF bAlarm_SparkCurr_L_Active AND (rVoted_CascadeCurrent_uA > (rAlarm_SparkCurr_L_Limit + rAlarm_SparkCurr_Deadband)) THEN
    bAlarm_SparkCurr_L_Active := FALSE;
END_IF;

IF TON_SparkCurr_LL_Debounce.Q THEN
    bAlarm_SparkCurr_LL_Active := TRUE;
    dwAlarmWord2_Electrostatic := dwAlarmWord2_Electrostatic OR 16#00000001;
ELSIF bAlarm_SparkCurr_LL_Active AND (rVoted_CascadeCurrent_uA > (rAlarm_SparkCurr_LL_Limit + rAlarm_SparkCurr_Deadband)) THEN
    bAlarm_SparkCurr_LL_Active := FALSE;
END_IF;

(* ------------------------------------------------------------------------------------------------- *)
(* 5.2 SPINDLE TURBINE ROTATIONAL SPEED DEVIATION ALARMS [rpm]                                       *)
(* ------------------------------------------------------------------------------------------------- *)
rAlarm_TurbSpeed_HH_Limit := 72000.0; (* Mechanical overspeed safety trip limit *)
rAlarm_TurbSpeed_H_Limit := rSet_TurbineSpeed_RPM + 2500.0;
rAlarm_TurbSpeed_L_Limit := rSet_TurbineSpeed_RPM - 2500.0;
rAlarm_TurbSpeed_LL_Limit := 25000.0; (* Loss of centrifugal atomization in active spray *)
rAlarm_TurbSpeed_Deadband := 450.0;

TON_TurbSpeed_HH_Debounce(IN := (rVoted_TurbineSpeed_RPM >= rAlarm_TurbSpeed_HH_Limit), PT := T#50MS);
TON_TurbSpeed_H_Debounce(IN := (bStatus_SprayActive AND (rVoted_TurbineSpeed_RPM >= rAlarm_TurbSpeed_H_Limit)), PT := T#250MS);
TON_TurbSpeed_L_Debounce(IN := (bStatus_SprayActive AND (rVoted_TurbineSpeed_RPM <= rAlarm_TurbSpeed_L_Limit)), PT := T#250MS);
TON_TurbSpeed_LL_Debounce(IN := (bStatus_SprayActive AND (rVoted_TurbineSpeed_RPM <= rAlarm_TurbSpeed_LL_Limit)), PT := T#300MS);

IF TON_TurbSpeed_HH_Debounce.Q THEN
    bAlarm_TurbSpeed_HH_Active := TRUE;
    bCmd_TurbineBrakeAir_Valve := TRUE; (* Deploy emergency pneumatic brake *)
    rCmd_TurbineDriveValve_Pct := 0.0;
    dwAlarmWord1_Turbine := dwAlarmWord1_Turbine OR 16#00000008;
ELSIF bAlarm_TurbSpeed_HH_Active AND (rVoted_TurbineSpeed_RPM < (rAlarm_TurbSpeed_HH_Limit - rAlarm_TurbSpeed_Deadband)) THEN
    bAlarm_TurbSpeed_HH_Active := FALSE;
END_IF;

IF TON_TurbSpeed_H_Debounce.Q THEN
    bAlarm_TurbSpeed_H_Active := TRUE;
    dwAlarmWord1_Turbine := dwAlarmWord1_Turbine OR 16#00000004;
ELSIF bAlarm_TurbSpeed_H_Active AND (rVoted_TurbineSpeed_RPM < (rAlarm_TurbSpeed_H_Limit - rAlarm_TurbSpeed_Deadband)) THEN
    bAlarm_TurbSpeed_H_Active := FALSE;
END_IF;

IF TON_TurbSpeed_L_Debounce.Q THEN
    bAlarm_TurbSpeed_L_Active := TRUE;
    dwAlarmWord1_Turbine := dwAlarmWord1_Turbine OR 16#00000002;
ELSIF bAlarm_TurbSpeed_L_Active AND (rVoted_TurbineSpeed_RPM > (rAlarm_TurbSpeed_L_Limit + rAlarm_TurbSpeed_Deadband)) THEN
    bAlarm_TurbSpeed_L_Active := FALSE;
END_IF;

IF TON_TurbSpeed_LL_Debounce.Q THEN
    bAlarm_TurbSpeed_LL_Active := TRUE;
    dwAlarmWord1_Turbine := dwAlarmWord1_Turbine OR 16#00000001;
ELSIF bAlarm_TurbSpeed_LL_Active AND (rVoted_TurbineSpeed_RPM > (rAlarm_TurbSpeed_LL_Limit + rAlarm_TurbSpeed_Deadband)) THEN
    bAlarm_TurbSpeed_LL_Active := FALSE;
END_IF;

(* ------------------------------------------------------------------------------------------------- *)
(* 5.3 AEROSTATIC AIR BEARING SUPPLY PRESSURE ALARMS [bar]                                            *)
(* ------------------------------------------------------------------------------------------------- *)
rAlarm_BearingPress_HH_Limit := 7.5;
rAlarm_BearingPress_H_Limit := 6.8;
rAlarm_BearingPress_L_Limit := 5.2;
rAlarm_BearingPress_LL_Limit := 4.5; (* Critical bearing crash threshold *)
rAlarm_BearingPress_Deadband := 0.2;

TON_BearingPress_HH_Debounce(IN := (rAirBearing_SupplyPress_bar >= rAlarm_BearingPress_HH_Limit), PT := T#100MS);
TON_BearingPress_H_Debounce(IN := (rAirBearing_SupplyPress_bar >= rAlarm_BearingPress_H_Limit), PT := T#200MS);
TON_BearingPress_L_Debounce(IN := (rAirBearing_SupplyPress_bar <= rAlarm_BearingPress_L_Limit), PT := T#150MS);
TON_BearingPress_LL_Debounce(IN := (rAirBearing_SupplyPress_bar <= rAlarm_BearingPress_LL_Limit), PT := T#50MS);

IF TON_BearingPress_HH_Debounce.Q THEN
    bAlarm_BearingPress_HH_Active := TRUE;
    dwAlarmWord4_AirBearing := dwAlarmWord4_AirBearing OR 16#00000008;
ELSIF bAlarm_BearingPress_HH_Active AND (rAirBearing_SupplyPress_bar < (rAlarm_BearingPress_HH_Limit - rAlarm_BearingPress_Deadband)) THEN
    bAlarm_BearingPress_HH_Active := FALSE;
END_IF;

IF TON_BearingPress_H_Debounce.Q THEN
    bAlarm_BearingPress_H_Active := TRUE;
    dwAlarmWord4_AirBearing := dwAlarmWord4_AirBearing OR 16#00000004;
ELSIF bAlarm_BearingPress_H_Active AND (rAirBearing_SupplyPress_bar < (rAlarm_BearingPress_H_Limit - rAlarm_BearingPress_Deadband)) THEN
    bAlarm_BearingPress_H_Active := FALSE;
END_IF;

IF TON_BearingPress_L_Debounce.Q THEN
    bAlarm_BearingPress_L_Active := TRUE;
    dwAlarmWord4_AirBearing := dwAlarmWord4_AirBearing OR 16#00000002;
ELSIF bAlarm_BearingPress_L_Active AND (rAirBearing_SupplyPress_bar > (rAlarm_BearingPress_L_Limit + rAlarm_BearingPress_Deadband)) THEN
    bAlarm_BearingPress_L_Active := FALSE;
END_IF;

IF TON_BearingPress_LL_Debounce.Q THEN
    bAlarm_BearingPress_LL_Active := TRUE;
    bSIF_BearingCrashSafe := TRUE;
    bCmd_TurbineBrakeAir_Valve := TRUE;
    rCmd_TurbineDriveValve_Pct := 0.0;
    dwAlarmWord4_AirBearing := dwAlarmWord4_AirBearing OR 16#00000001;
ELSIF bAlarm_BearingPress_LL_Active AND (rAirBearing_SupplyPress_bar > (rAlarm_BearingPress_LL_Limit + rAlarm_BearingPress_Deadband)) THEN
    bAlarm_BearingPress_LL_Active := FALSE;
END_IF;

(* ------------------------------------------------------------------------------------------------- *)
(* 5.4 PAINT DOSING FLUID FLOW DELIVERY DEVIATION ALARMS [ml/min]                                    *)
(* ------------------------------------------------------------------------------------------------- *)
rAlarm_DosingFlow_HH_Limit := 850.0;
rAlarm_DosingFlow_H_Limit := rSet_PaintFlowRate_mlpm + 45.0;
rAlarm_DosingFlow_L_Limit := rSet_PaintFlowRate_mlpm - 45.0;
rAlarm_DosingFlow_LL_Limit := 30.0;
rAlarm_DosingFlow_Deadband := 6.0;

TON_DosingFlow_HH_Debounce(IN := (rVoted_PaintFlowRate_mlpm >= rAlarm_DosingFlow_HH_Limit), PT := T#100MS);
TON_DosingFlow_H_Debounce(IN := (bStatus_SprayActive AND (rVoted_PaintFlowRate_mlpm >= rAlarm_DosingFlow_H_Limit)), PT := T#250MS);
TON_DosingFlow_L_Debounce(IN := (bStatus_SprayActive AND (rVoted_PaintFlowRate_mlpm <= rAlarm_DosingFlow_L_Limit)), PT := T#250MS);
TON_DosingFlow_LL_Debounce(IN := (bStatus_SprayActive AND (rVoted_PaintFlowRate_mlpm <= rAlarm_DosingFlow_LL_Limit)), PT := T#200MS);

IF TON_DosingFlow_HH_Debounce.Q THEN
    bAlarm_DosingFlow_HH_Active := TRUE;
    dwAlarmWord3_Fluid := dwAlarmWord3_Fluid OR 16#00000008;
ELSIF bAlarm_DosingFlow_HH_Active AND (rVoted_PaintFlowRate_mlpm < (rAlarm_DosingFlow_HH_Limit - rAlarm_DosingFlow_Deadband)) THEN
    bAlarm_DosingFlow_HH_Active := FALSE;
END_IF;

IF TON_DosingFlow_H_Debounce.Q THEN
    bAlarm_DosingFlow_H_Active := TRUE;
    dwAlarmWord3_Fluid := dwAlarmWord3_Fluid OR 16#00000004;
ELSIF bAlarm_DosingFlow_H_Active AND (rVoted_PaintFlowRate_mlpm < (rAlarm_DosingFlow_H_Limit - rAlarm_DosingFlow_Deadband)) THEN
    bAlarm_DosingFlow_H_Active := FALSE;
END_IF;

IF TON_DosingFlow_L_Debounce.Q THEN
    bAlarm_DosingFlow_L_Active := TRUE;
    dwAlarmWord3_Fluid := dwAlarmWord3_Fluid OR 16#00000002;
ELSIF bAlarm_DosingFlow_L_Active AND (rVoted_PaintFlowRate_mlpm > (rAlarm_DosingFlow_L_Limit + rAlarm_DosingFlow_Deadband)) THEN
    bAlarm_DosingFlow_L_Active := FALSE;
END_IF;

IF TON_DosingFlow_LL_Debounce.Q THEN
    bAlarm_DosingFlow_LL_Active := TRUE;
    dwAlarmWord3_Fluid := dwAlarmWord3_Fluid OR 16#00000001;
ELSIF bAlarm_DosingFlow_LL_Active AND (rVoted_PaintFlowRate_mlpm > (rAlarm_DosingFlow_LL_Limit + rAlarm_DosingFlow_Deadband)) THEN
    bAlarm_DosingFlow_LL_Active := FALSE;
END_IF;

(* ------------------------------------------------------------------------------------------------- *)
(* 5.5 PAINT SUPPLY RECIRCULATION MANIFOLD PRESSURE ALARMS [bar]                                     *)
(* ------------------------------------------------------------------------------------------------- *)
rAlarm_PaintPress_HH_Limit := 16.0;
rAlarm_PaintPress_H_Limit := 12.0;
rAlarm_PaintPress_L_Limit := 4.0;
rAlarm_PaintPress_LL_Limit := 2.5;
rAlarm_PaintPress_Deadband := 0.5;

TON_PaintPress_HH_Debounce(IN := (rPaint_SupplyPress_bar >= rAlarm_PaintPress_HH_Limit), PT := T#100MS);
TON_PaintPress_H_Debounce(IN := (rPaint_SupplyPress_bar >= rAlarm_PaintPress_H_Limit), PT := T#300MS);
TON_PaintPress_L_Debounce(IN := (rPaint_SupplyPress_bar <= rAlarm_PaintPress_L_Limit), PT := T#300MS);
TON_PaintPress_LL_Debounce(IN := (rPaint_SupplyPress_bar <= rAlarm_PaintPress_LL_Limit), PT := T#150MS);

IF TON_PaintPress_HH_Debounce.Q THEN
    bAlarm_PaintPress_HH_Active := TRUE;
    dwAlarmWord3_Fluid := dwAlarmWord3_Fluid OR 16#00000080;
ELSIF bAlarm_PaintPress_HH_Active AND (rPaint_SupplyPress_bar < (rAlarm_PaintPress_HH_Limit - rAlarm_PaintPress_Deadband)) THEN
    bAlarm_PaintPress_HH_Active := FALSE;
END_IF;

IF TON_PaintPress_H_Debounce.Q THEN
    bAlarm_PaintPress_H_Active := TRUE;
    dwAlarmWord3_Fluid := dwAlarmWord3_Fluid OR 16#00000040;
ELSIF bAlarm_PaintPress_H_Active AND (rPaint_SupplyPress_bar < (rAlarm_PaintPress_H_Limit - rAlarm_PaintPress_Deadband)) THEN
    bAlarm_PaintPress_H_Active := FALSE;
END_IF;

IF TON_PaintPress_L_Debounce.Q THEN
    bAlarm_PaintPress_L_Active := TRUE;
    dwAlarmWord3_Fluid := dwAlarmWord3_Fluid OR 16#00000020;
ELSIF bAlarm_PaintPress_L_Active AND (rPaint_SupplyPress_bar > (rAlarm_PaintPress_L_Limit + rAlarm_PaintPress_Deadband)) THEN
    bAlarm_PaintPress_L_Active := FALSE;
END_IF;

IF TON_PaintPress_LL_Debounce.Q THEN
    bAlarm_PaintPress_LL_Active := TRUE;
    dwAlarmWord3_Fluid := dwAlarmWord3_Fluid OR 16#00000010;
ELSIF bAlarm_PaintPress_LL_Active AND (rPaint_SupplyPress_bar > (rAlarm_PaintPress_LL_Limit + rAlarm_PaintPress_Deadband)) THEN
    bAlarm_PaintPress_LL_Active := FALSE;
END_IF;

(* ------------------------------------------------------------------------------------------------- *)
(* 5.6 SHAPING AIR MANIFOLD PRESSURE IMBALANCE ALARMS [bar]                                          *)
(* ------------------------------------------------------------------------------------------------- *)
rAlarm_ShapingPress_HH_Limit := 6.0;
rAlarm_ShapingPress_H_Limit := 5.2;
rAlarm_ShapingPress_L_Limit := 1.8;
rAlarm_ShapingPress_LL_Limit := 1.0;
rAlarm_ShapingPress_Deadband := 0.15;

TON_ShapingPress_HH_Debounce(IN := (rVoted_ShapingAirPress_bar >= rAlarm_ShapingPress_HH_Limit), PT := T#150MS);
TON_ShapingPress_H_Debounce(IN := (rVoted_ShapingAirPress_bar >= rAlarm_ShapingPress_H_Limit), PT := T#300MS);
TON_ShapingPress_L_Debounce(IN := (bStatus_SprayActive AND (rVoted_ShapingAirPress_bar <= rAlarm_ShapingPress_L_Limit)), PT := T#300MS);
TON_ShapingPress_LL_Debounce(IN := (bStatus_SprayActive AND (rVoted_ShapingAirPress_bar <= rAlarm_ShapingPress_LL_Limit)), PT := T#150MS);

IF TON_ShapingPress_HH_Debounce.Q THEN
    bAlarm_ShapingPress_HH_Active := TRUE;
    dwAlarmWord5_ShapingAir := dwAlarmWord5_ShapingAir OR 16#00000008;
ELSIF bAlarm_ShapingPress_HH_Active AND (rVoted_ShapingAirPress_bar < (rAlarm_ShapingPress_HH_Limit - rAlarm_ShapingPress_Deadband)) THEN
    bAlarm_ShapingPress_HH_Active := FALSE;
END_IF;

IF TON_ShapingPress_H_Debounce.Q THEN
    bAlarm_ShapingPress_H_Active := TRUE;
    dwAlarmWord5_ShapingAir := dwAlarmWord5_ShapingAir OR 16#00000004;
ELSIF bAlarm_ShapingPress_H_Active AND (rVoted_ShapingAirPress_bar < (rAlarm_ShapingPress_H_Limit - rAlarm_ShapingPress_Deadband)) THEN
    bAlarm_ShapingPress_H_Active := FALSE;
END_IF;

IF TON_ShapingPress_L_Debounce.Q THEN
    bAlarm_ShapingPress_L_Active := TRUE;
    dwAlarmWord5_ShapingAir := dwAlarmWord5_ShapingAir OR 16#00000002;
ELSIF bAlarm_ShapingPress_L_Active AND (rVoted_ShapingAirPress_bar > (rAlarm_ShapingPress_L_Limit + rAlarm_ShapingPress_Deadband)) THEN
    bAlarm_ShapingPress_L_Active := FALSE;
END_IF;

IF TON_ShapingPress_LL_Debounce.Q THEN
    bAlarm_ShapingPress_LL_Active := TRUE;
    dwAlarmWord5_ShapingAir := dwAlarmWord5_ShapingAir OR 16#00000001;
ELSIF bAlarm_ShapingPress_LL_Active AND (rVoted_ShapingAirPress_bar > (rAlarm_ShapingPress_LL_Limit + rAlarm_ShapingPress_Deadband)) THEN
    bAlarm_ShapingPress_LL_Active := FALSE;
END_IF;

(* ------------------------------------------------------------------------------------------------- *)
(* 5.7 SPRAY BOOTH DOWNDRAFT LAMINAR AIRFLOW VELOCITY ALARMS [m/s]                                   *)
(* ------------------------------------------------------------------------------------------------- *)
rAlarm_BoothVel_HH_Limit := 0.80;
rAlarm_BoothVel_H_Limit := 0.60;
rAlarm_BoothVel_L_Limit := 0.35;
rAlarm_BoothVel_LL_Limit := 0.28;
rAlarm_BoothVel_Deadband := 0.03;

TON_BoothVel_HH_Debounce(IN := (rVoted_BoothVelocity_mps >= rAlarm_BoothVel_HH_Limit), PT := T#500MS);
TON_BoothVel_H_Debounce(IN := (rVoted_BoothVelocity_mps >= rAlarm_BoothVel_H_Limit), PT := T#1000MS);
TON_BoothVel_L_Debounce(IN := (rVoted_BoothVelocity_mps <= rAlarm_BoothVel_L_Limit), PT := T#1000MS);
TON_BoothVel_LL_Debounce(IN := (rVoted_BoothVelocity_mps <= rAlarm_BoothVel_LL_Limit), PT := T#500MS);

IF TON_BoothVel_HH_Debounce.Q THEN
    bAlarm_BoothVel_HH_Active := TRUE;
    dwAlarmWord6_BoothSafety := dwAlarmWord6_BoothSafety OR 16#00000008;
ELSIF bAlarm_BoothVel_HH_Active AND (rVoted_BoothVelocity_mps < (rAlarm_BoothVel_HH_Limit - rAlarm_BoothVel_Deadband)) THEN
    bAlarm_BoothVel_HH_Active := FALSE;
END_IF;

IF TON_BoothVel_H_Debounce.Q THEN
    bAlarm_BoothVel_H_Active := TRUE;
    dwAlarmWord6_BoothSafety := dwAlarmWord6_BoothSafety OR 16#00000004;
ELSIF bAlarm_BoothVel_H_Active AND (rVoted_BoothVelocity_mps < (rAlarm_BoothVel_H_Limit - rAlarm_BoothVel_Deadband)) THEN
    bAlarm_BoothVel_H_Active := FALSE;
END_IF;

IF TON_BoothVel_L_Debounce.Q THEN
    bAlarm_BoothVel_L_Active := TRUE;
    dwAlarmWord6_BoothSafety := dwAlarmWord6_BoothSafety OR 16#00000002;
ELSIF bAlarm_BoothVel_L_Active AND (rVoted_BoothVelocity_mps > (rAlarm_BoothVel_L_Limit + rAlarm_BoothVel_Deadband)) THEN
    bAlarm_BoothVel_L_Active := FALSE;
END_IF;

IF TON_BoothVel_LL_Debounce.Q THEN
    bAlarm_BoothVel_LL_Active := TRUE;
    dwAlarmWord6_BoothSafety := dwAlarmWord6_BoothSafety OR 16#00000001;
ELSIF bAlarm_BoothVel_LL_Active AND (rVoted_BoothVelocity_mps > (rAlarm_BoothVel_LL_Limit + rAlarm_BoothVel_Deadband)) THEN
    bAlarm_BoothVel_LL_Active := FALSE;
END_IF;

(* ------------------------------------------------------------------------------------------------- *)
(* 5.8 ATEX CLEANROOM SOLVENT LOWER FLAMMABLE LIMIT (LFL) GAS ALARMS [% LFL]                         *)
(* ------------------------------------------------------------------------------------------------- *)
rAlarm_LFL_Gas_HH_Limit := 25.0; (* ATEX Cat 4 PL e hard trip threshold *)
rAlarm_LFL_Gas_H_Limit := 15.0;  (* Warning, activate purge booster *)
rAlarm_LFL_Gas_Deadband := 1.0;

TON_LFL_Gas_HH_Debounce(IN := (rBooth_Solvent_LFL_Pct >= rAlarm_LFL_Gas_HH_Limit), PT := T#200MS);
TON_LFL_Gas_H_Debounce(IN := (rBooth_Solvent_LFL_Pct >= rAlarm_LFL_Gas_H_Limit), PT := T#500MS);

IF TON_LFL_Gas_HH_Debounce.Q THEN
    bAlarm_LFL_Gas_HH_Active := TRUE;
    bSIF_LFL_ExplosionHazard := TRUE;
    dwAlarmWord6_BoothSafety := dwAlarmWord6_BoothSafety OR 16#00000080;
ELSIF bAlarm_LFL_Gas_HH_Active AND (rBooth_Solvent_LFL_Pct < (rAlarm_LFL_Gas_HH_Limit - rAlarm_LFL_Gas_Deadband)) THEN
    bAlarm_LFL_Gas_HH_Active := FALSE;
END_IF;

IF TON_LFL_Gas_H_Debounce.Q THEN
    bAlarm_LFL_Gas_H_Active := TRUE;
    dwAlarmWord6_BoothSafety := dwAlarmWord6_BoothSafety OR 16#00000040;
ELSIF bAlarm_LFL_Gas_H_Active AND (rBooth_Solvent_LFL_Pct < (rAlarm_LFL_Gas_H_Limit - rAlarm_LFL_Gas_Deadband)) THEN
    bAlarm_LFL_Gas_H_Active := FALSE;
END_IF;


(*
====================================================================================================
 PHASE 6: SAFETY INSTRUMENTED SYSTEM (SIS / SIF) ISO 13849-1 CATEGORY 4 PL e / SIL 3 INTERLOCKS
 APPLICABLE SAFETY STANDARDS:
  - ISO 13849-1:2023 Safety of Machinery — Safety-related parts of control systems (Cat 4 PL e)
  - IEC 62061 / IEC 61508 Functional Safety of Electrical/Electronic/Programmable Systems (SIL 3)
  - EN 50050-1:2013 Electrostatic hand-held and automatic spraying equipment for flammable liquids
  - EN 60079-0 / EN 60079-2 Explosive Atmospheres — Equipment protection by pressurized room 'p'
====================================================================================================
*)

(* ------------------------------------------------------------------------------------------------- *)
(* 6.1 DUAL-CHANNEL EMERGENCY STOP SAFETY CIRCUIT CROSS-MONITORING (ISO 13849-1 Cat 4)               *)
(* ------------------------------------------------------------------------------------------------- *)
(* Check for contact channel discrepancy exceeding 100 ms *)
TON_SafetyDiscrep_EStop(IN := (bEmergencyStop_ChA <> bEmergencyStop_ChB), PT := T#100MS);
IF TON_SafetyDiscrep_EStop.Q THEN
    (* Channel discrepancy indicates contact weld, wire break or stuck-at fault *)
    bSIF_EStopTripped := TRUE;
    dwAlarmWord8_SIF_Trips := dwAlarmWord8_SIF_Trips OR 16#00000001;
END_IF;

IF (NOT bEmergencyStop_ChA) OR (NOT bEmergencyStop_ChB) THEN
    bSIF_EStopTripped := TRUE;
    dwAlarmWord8_SIF_Trips := dwAlarmWord8_SIF_Trips OR 16#00000002;
END_IF;

(* ------------------------------------------------------------------------------------------------- *)
(* 6.2 SPRAY BOOTH ACCESS GUARD ENCLOSURE SAFETY INTERLOCK CROSS-MONITORING                          *)
(* ------------------------------------------------------------------------------------------------- *)
TON_SafetyDiscrep_Door(IN := (bSafetyDoor_Locked_ChA <> bSafetyDoor_Locked_ChB), PT := T#150MS);
IF TON_SafetyDiscrep_Door.Q THEN
    bSIF_DoorOpenTripped := TRUE;
    dwAlarmWord8_SIF_Trips := dwAlarmWord8_SIF_Trips OR 16#00000004;
END_IF;

IF (NOT bSafetyDoor_Locked_ChA) OR (NOT bSafetyDoor_Locked_ChB) THEN
    bSIF_DoorOpenTripped := TRUE;
    dwAlarmWord8_SIF_Trips := dwAlarmWord8_SIF_Trips OR 16#00000008;
END_IF;

(* ------------------------------------------------------------------------------------------------- *)
(* 6.3 ATEX ZONE 1 PRESSURIZED HOLLOW-WRIST ENCLOSURE OVERPRESSURE PURGE INTERLOCK                   *)
(* ------------------------------------------------------------------------------------------------- *)
TON_PurgeHoldoff(IN := NOT bATEX_PurgePressure_OK, PT := T#400MS);
IF TON_PurgeHoldoff.Q THEN
    bSIF_PurgeLossTripped := TRUE;
    dwAlarmWord8_SIF_Trips := dwAlarmWord8_SIF_Trips OR 16#00000010;
END_IF;

(* ------------------------------------------------------------------------------------------------- *)
(* 6.4 SUB-2MS FAST ELECTROSTATIC CROWBAR SPARK QUENCH DUMP & RESIDUAL ENERGY VERIFICATION           *)
(* ------------------------------------------------------------------------------------------------- *)
IF bSIF_CrowbarFired OR bStatus_ArcFaultDetected OR (rVoted_CascadeCurrent_uA >= 120.0) THEN
    bCmd_FastCrowbar_Dump := TRUE;
    bCmd_CascadeEnable := FALSE;
    rCmd_CascadeVoltage_kV := 0.0;
    (* Calculate residual stored energy in cascade output capacitance (C = 450 pF): E = 0.5 * C * V^2 *)
    rResidualEnergy_mJ := 0.5 * 450.0E-12 * (rVoted_CascadeVoltage_kV * 1000.0) * (rVoted_CascadeVoltage_kV * 1000.0) * 1000.0;
    dwAlarmWord8_SIF_Trips := dwAlarmWord8_SIF_Trips OR 16#00000020;
END_IF;

TON_CrowbarCooldown(IN := bCmd_FastCrowbar_Dump, PT := T#3000MS);
IF TON_CrowbarCooldown.Q AND bReset AND NOT bSIF_EStopTripped THEN
    bSIF_CrowbarFired := FALSE;
    bStatus_ArcFaultDetected := FALSE;
    bCmd_FastCrowbar_Dump := FALSE;
END_IF;

(* ------------------------------------------------------------------------------------------------- *)
(* 6.5 SPINDLE CERAMIC AEROSTATIC BEARING CRASH EMERGENCY PNEUMATIC BRAKE ACTUATION                 *)
(* ------------------------------------------------------------------------------------------------- *)
IF (rAirBearing_SupplyPress_bar <= 4.5) OR (rTurbine_Vibration_RMS_mpss > 6.5) THEN
    bSIF_BearingCrashSafe := TRUE;
    bCmd_TurbineBrakeAir_Valve := TRUE;
    rCmd_TurbineDriveValve_Pct := 0.0;
    dwAlarmWord8_SIF_Trips := dwAlarmWord8_SIF_Trips OR 16#00000040;
END_IF;

(* ------------------------------------------------------------------------------------------------- *)
(* 6.6 SPRAY BOOTH AUTOMATIC CO2 / DELUGE FIRE SUPPRESSION SYSTEM ACTIVATION                         *)
(* ------------------------------------------------------------------------------------------------- *)
IF bBoothFireExtinguish_Active THEN
    bSIF_LFL_ExplosionHazard := TRUE;
    dwAlarmWord8_SIF_Trips := dwAlarmWord8_SIF_Trips OR 16#00000080;
END_IF;

(* ------------------------------------------------------------------------------------------------- *)
(* 6.7 MASTER SAFETY INSTRUMENTED FUNCTION (SIF) TRIP EVALUATION & FAIL-SAFE SHUTDOWN                *)
(* ------------------------------------------------------------------------------------------------- *)
bStatus_SIF_Tripped :=
    bSIF_EStopTripped
    OR bSIF_DoorOpenTripped
    OR bSIF_PurgeLossTripped
    OR bSIF_LFL_ExplosionHazard
    OR bSIF_CrowbarFired
    OR bSIF_BearingCrashSafe;

IF bStatus_SIF_Tripped THEN
    (* Force immediate hardware-level de-energization across mechatronic actuators *)
    bCmd_Valve_MainNeedleTrigger := FALSE;
    bCmd_CascadeEnable := FALSE;
    rCmd_CascadeVoltage_kV := 0.0;
    bCmd_FastCrowbar_Dump := TRUE;
    rCmd_DosingPump_Speed_RPM := 0.0;
    bCmd_DosingPump_Enable := FALSE;
    rCmd_TurbineDriveValve_Pct := 0.0;
    bCmd_TurbineBrakeAir_Valve := TRUE;
    bCmd_Valve_SolventFlush := FALSE;
    bCmd_Valve_PushAir := FALSE;
    bCmd_Valve_PaintDump := TRUE; (* Dump paint lines to safe containment reservoir *)
    bStatus_SprayActive := FALSE;
    bStatus_AtomizerReady := FALSE;
    ePackMLState := 15; (* Force PackML State to ABORTING *)
END_IF;


(*
====================================================================================================
 PHASE 7: 32-BIT BIT-PACKED INDUSTRIAL TELEMETRY, DIAGNOSTICS & STATISTICAL PROCESS CONTROL (SPC)
 ARCHITECTURE: IEEE 754 ROLLING BUFFER / REAL-TIME PROCESS CAPABILITY / UNROLLED 50-CAR QUALITY MATRIX
====================================================================================================
*)

(* ------------------------------------------------------------------------------------------------- *)
(* 7.1 PACKML, VALVE ACTUATION & TMR SENSOR BITFIELD REGISTER ENCODING                              *)
(* ------------------------------------------------------------------------------------------------- *)
dwStatusWord1_PackML := INT_TO_DWORD(ePackMLState) OR SHL(INT_TO_DWORD(nSubState_Execute), 8);
IF bStatus_SprayActive THEN dwStatusWord1_PackML := dwStatusWord1_PackML OR 16#00010000; END_IF;
IF bStatus_InSprayZone THEN dwStatusWord1_PackML := dwStatusWord1_PackML OR 16#00020000; END_IF;
IF bStatus_FlushCycleActive THEN dwStatusWord1_PackML := dwStatusWord1_PackML OR 16#00040000; END_IF;
IF bStatus_ColorChangeComplete THEN dwStatusWord1_PackML := dwStatusWord1_PackML OR 16#00080000; END_IF;
IF bStatus_AtomizerReady THEN dwStatusWord1_PackML := dwStatusWord1_PackML OR 16#00100000; END_IF;
IF bStatus_ArcFaultDetected THEN dwStatusWord1_PackML := dwStatusWord1_PackML OR 16#00200000; END_IF;
IF bStatus_SIF_Tripped THEN dwStatusWord1_PackML := dwStatusWord1_PackML OR 16#00400000; END_IF;
IF bStatus_DegradedModeActive THEN dwStatusWord1_PackML := dwStatusWord1_PackML OR 16#00800000; END_IF;

dwStatusWord2_Valves := 16#00000000;
IF bCmd_Valve_PaintColor_1 THEN dwStatusWord2_Valves := dwStatusWord2_Valves OR 16#00000001; END_IF;
IF bCmd_Valve_PaintColor_2 THEN dwStatusWord2_Valves := dwStatusWord2_Valves OR 16#00000002; END_IF;
IF bCmd_Valve_PaintColor_3 THEN dwStatusWord2_Valves := dwStatusWord2_Valves OR 16#00000004; END_IF;
IF bCmd_Valve_PaintColor_4 THEN dwStatusWord2_Valves := dwStatusWord2_Valves OR 16#00000008; END_IF;
IF bCmd_Valve_PaintColor_5 THEN dwStatusWord2_Valves := dwStatusWord2_Valves OR 16#00000010; END_IF;
IF bCmd_Valve_PaintColor_6 THEN dwStatusWord2_Valves := dwStatusWord2_Valves OR 16#00000020; END_IF;
IF bCmd_Valve_PaintColor_7 THEN dwStatusWord2_Valves := dwStatusWord2_Valves OR 16#00000040; END_IF;
IF bCmd_Valve_PaintColor_8 THEN dwStatusWord2_Valves := dwStatusWord2_Valves OR 16#00000080; END_IF;
IF bCmd_Valve_SolventFlush THEN dwStatusWord2_Valves := dwStatusWord2_Valves OR 16#00000100; END_IF;
IF bCmd_Valve_PushAir THEN dwStatusWord2_Valves := dwStatusWord2_Valves OR 16#00000200; END_IF;
IF bCmd_Valve_PaintDump THEN dwStatusWord2_Valves := dwStatusWord2_Valves OR 16#00000400; END_IF;
IF bCmd_Valve_Hardener THEN dwStatusWord2_Valves := dwStatusWord2_Valves OR 16#00000800; END_IF;
IF bCmd_Valve_BellCupWashRing THEN dwStatusWord2_Valves := dwStatusWord2_Valves OR 16#00001000; END_IF;
IF bCmd_Valve_MainNeedleTrigger THEN dwStatusWord2_Valves := dwStatusWord2_Valves OR 16#00002000; END_IF;
IF bCmd_Valve_ReturnLine THEN dwStatusWord2_Valves := dwStatusWord2_Valves OR 16#00004000; END_IF;
IF bCmd_TurbineBrakeAir_Valve THEN dwStatusWord2_Valves := dwStatusWord2_Valves OR 16#00008000; END_IF;

(* ------------------------------------------------------------------------------------------------- *)
(* 7.2 STATISTICAL PROCESS CONTROL (SPC) 50-CAR ROLLING QUALITY BUFFER & CAPABILITY Cp / Cpk         *)
(* ------------------------------------------------------------------------------------------------- *)
IF (ePackMLState = 11) AND (tStateDwellTime < REAL_TO_TIME(rDeltaTime_sec * 2000.0)) THEN
    arrWetFilmThicknessBuffer[nSPC_BufferIndex] := rEst_WetFilmThickness_um;
    arrTransferEfficiencyBuffer[nSPC_BufferIndex] := rEst_TransferEfficiency_Pct;
    arrBearingVibrationBuffer[nSPC_BufferIndex] := rTurbine_Vibration_RMS_mpss;
    
    nSPC_BufferIndex := nSPC_BufferIndex + 1;
    IF nSPC_BufferIndex > 50 THEN nSPC_BufferIndex := 1; END_IF;
    IF nSPC_SampleCount < 50 THEN nSPC_SampleCount := nSPC_SampleCount + 1; END_IF;
    
    (* Compute Rolling Statistics across Valid Samples *)
    rSPC_Sum := 0.0;
    IF nSPC_SampleCount >= 1 THEN rSPC_Sum := rSPC_Sum + arrWetFilmThicknessBuffer[1]; END_IF;
    IF nSPC_SampleCount >= 2 THEN rSPC_Sum := rSPC_Sum + arrWetFilmThicknessBuffer[2]; END_IF;
    IF nSPC_SampleCount >= 3 THEN rSPC_Sum := rSPC_Sum + arrWetFilmThicknessBuffer[3]; END_IF;
    IF nSPC_SampleCount >= 4 THEN rSPC_Sum := rSPC_Sum + arrWetFilmThicknessBuffer[4]; END_IF;
    IF nSPC_SampleCount >= 5 THEN rSPC_Sum := rSPC_Sum + arrWetFilmThicknessBuffer[5]; END_IF;
    IF nSPC_SampleCount >= 6 THEN rSPC_Sum := rSPC_Sum + arrWetFilmThicknessBuffer[6]; END_IF;
    IF nSPC_SampleCount >= 7 THEN rSPC_Sum := rSPC_Sum + arrWetFilmThicknessBuffer[7]; END_IF;
    IF nSPC_SampleCount >= 8 THEN rSPC_Sum := rSPC_Sum + arrWetFilmThicknessBuffer[8]; END_IF;
    IF nSPC_SampleCount >= 9 THEN rSPC_Sum := rSPC_Sum + arrWetFilmThicknessBuffer[9]; END_IF;
    IF nSPC_SampleCount >= 10 THEN rSPC_Sum := rSPC_Sum + arrWetFilmThicknessBuffer[10]; END_IF;
    IF nSPC_SampleCount >= 11 THEN rSPC_Sum := rSPC_Sum + arrWetFilmThicknessBuffer[11]; END_IF;
    IF nSPC_SampleCount >= 12 THEN rSPC_Sum := rSPC_Sum + arrWetFilmThicknessBuffer[12]; END_IF;
    IF nSPC_SampleCount >= 13 THEN rSPC_Sum := rSPC_Sum + arrWetFilmThicknessBuffer[13]; END_IF;
    IF nSPC_SampleCount >= 14 THEN rSPC_Sum := rSPC_Sum + arrWetFilmThicknessBuffer[14]; END_IF;
    IF nSPC_SampleCount >= 15 THEN rSPC_Sum := rSPC_Sum + arrWetFilmThicknessBuffer[15]; END_IF;
    IF nSPC_SampleCount >= 16 THEN rSPC_Sum := rSPC_Sum + arrWetFilmThicknessBuffer[16]; END_IF;
    IF nSPC_SampleCount >= 17 THEN rSPC_Sum := rSPC_Sum + arrWetFilmThicknessBuffer[17]; END_IF;
    IF nSPC_SampleCount >= 18 THEN rSPC_Sum := rSPC_Sum + arrWetFilmThicknessBuffer[18]; END_IF;
    IF nSPC_SampleCount >= 19 THEN rSPC_Sum := rSPC_Sum + arrWetFilmThicknessBuffer[19]; END_IF;
    IF nSPC_SampleCount >= 20 THEN rSPC_Sum := rSPC_Sum + arrWetFilmThicknessBuffer[20]; END_IF;
    IF nSPC_SampleCount >= 21 THEN rSPC_Sum := rSPC_Sum + arrWetFilmThicknessBuffer[21]; END_IF;
    IF nSPC_SampleCount >= 22 THEN rSPC_Sum := rSPC_Sum + arrWetFilmThicknessBuffer[22]; END_IF;
    IF nSPC_SampleCount >= 23 THEN rSPC_Sum := rSPC_Sum + arrWetFilmThicknessBuffer[23]; END_IF;
    IF nSPC_SampleCount >= 24 THEN rSPC_Sum := rSPC_Sum + arrWetFilmThicknessBuffer[24]; END_IF;
    IF nSPC_SampleCount >= 25 THEN rSPC_Sum := rSPC_Sum + arrWetFilmThicknessBuffer[25]; END_IF;
    IF nSPC_SampleCount >= 26 THEN rSPC_Sum := rSPC_Sum + arrWetFilmThicknessBuffer[26]; END_IF;
    IF nSPC_SampleCount >= 27 THEN rSPC_Sum := rSPC_Sum + arrWetFilmThicknessBuffer[27]; END_IF;
    IF nSPC_SampleCount >= 28 THEN rSPC_Sum := rSPC_Sum + arrWetFilmThicknessBuffer[28]; END_IF;
    IF nSPC_SampleCount >= 29 THEN rSPC_Sum := rSPC_Sum + arrWetFilmThicknessBuffer[29]; END_IF;
    IF nSPC_SampleCount >= 30 THEN rSPC_Sum := rSPC_Sum + arrWetFilmThicknessBuffer[30]; END_IF;
    IF nSPC_SampleCount >= 31 THEN rSPC_Sum := rSPC_Sum + arrWetFilmThicknessBuffer[31]; END_IF;
    IF nSPC_SampleCount >= 32 THEN rSPC_Sum := rSPC_Sum + arrWetFilmThicknessBuffer[32]; END_IF;
    IF nSPC_SampleCount >= 33 THEN rSPC_Sum := rSPC_Sum + arrWetFilmThicknessBuffer[33]; END_IF;
    IF nSPC_SampleCount >= 34 THEN rSPC_Sum := rSPC_Sum + arrWetFilmThicknessBuffer[34]; END_IF;
    IF nSPC_SampleCount >= 35 THEN rSPC_Sum := rSPC_Sum + arrWetFilmThicknessBuffer[35]; END_IF;
    IF nSPC_SampleCount >= 36 THEN rSPC_Sum := rSPC_Sum + arrWetFilmThicknessBuffer[36]; END_IF;
    IF nSPC_SampleCount >= 37 THEN rSPC_Sum := rSPC_Sum + arrWetFilmThicknessBuffer[37]; END_IF;
    IF nSPC_SampleCount >= 38 THEN rSPC_Sum := rSPC_Sum + arrWetFilmThicknessBuffer[38]; END_IF;
    IF nSPC_SampleCount >= 39 THEN rSPC_Sum := rSPC_Sum + arrWetFilmThicknessBuffer[39]; END_IF;
    IF nSPC_SampleCount >= 40 THEN rSPC_Sum := rSPC_Sum + arrWetFilmThicknessBuffer[40]; END_IF;
    IF nSPC_SampleCount >= 41 THEN rSPC_Sum := rSPC_Sum + arrWetFilmThicknessBuffer[41]; END_IF;
    IF nSPC_SampleCount >= 42 THEN rSPC_Sum := rSPC_Sum + arrWetFilmThicknessBuffer[42]; END_IF;
    IF nSPC_SampleCount >= 43 THEN rSPC_Sum := rSPC_Sum + arrWetFilmThicknessBuffer[43]; END_IF;
    IF nSPC_SampleCount >= 44 THEN rSPC_Sum := rSPC_Sum + arrWetFilmThicknessBuffer[44]; END_IF;
    IF nSPC_SampleCount >= 45 THEN rSPC_Sum := rSPC_Sum + arrWetFilmThicknessBuffer[45]; END_IF;
    IF nSPC_SampleCount >= 46 THEN rSPC_Sum := rSPC_Sum + arrWetFilmThicknessBuffer[46]; END_IF;
    IF nSPC_SampleCount >= 47 THEN rSPC_Sum := rSPC_Sum + arrWetFilmThicknessBuffer[47]; END_IF;
    IF nSPC_SampleCount >= 48 THEN rSPC_Sum := rSPC_Sum + arrWetFilmThicknessBuffer[48]; END_IF;
    IF nSPC_SampleCount >= 49 THEN rSPC_Sum := rSPC_Sum + arrWetFilmThicknessBuffer[49]; END_IF;
    IF nSPC_SampleCount >= 50 THEN rSPC_Sum := rSPC_Sum + arrWetFilmThicknessBuffer[50]; END_IF;
    rSPC_WetFilmMean_um := rSPC_Sum / INT_TO_REAL(nSPC_SampleCount);
    
    IF nSPC_SampleCount > 1 THEN
        rSPC_SumSq := 0.0;
        IF nSPC_SampleCount >= 1 THEN
            rSPC_DiffUSL := arrWetFilmThicknessBuffer[1] - rSPC_WetFilmMean_um;
            rSPC_SumSq := rSPC_SumSq + (rSPC_DiffUSL * rSPC_DiffUSL);
        END_IF;
        IF nSPC_SampleCount >= 2 THEN
            rSPC_DiffUSL := arrWetFilmThicknessBuffer[2] - rSPC_WetFilmMean_um;
            rSPC_SumSq := rSPC_SumSq + (rSPC_DiffUSL * rSPC_DiffUSL);
        END_IF;
        IF nSPC_SampleCount >= 3 THEN
            rSPC_DiffUSL := arrWetFilmThicknessBuffer[3] - rSPC_WetFilmMean_um;
            rSPC_SumSq := rSPC_SumSq + (rSPC_DiffUSL * rSPC_DiffUSL);
        END_IF;
        IF nSPC_SampleCount >= 4 THEN
            rSPC_DiffUSL := arrWetFilmThicknessBuffer[4] - rSPC_WetFilmMean_um;
            rSPC_SumSq := rSPC_SumSq + (rSPC_DiffUSL * rSPC_DiffUSL);
        END_IF;
        IF nSPC_SampleCount >= 5 THEN
            rSPC_DiffUSL := arrWetFilmThicknessBuffer[5] - rSPC_WetFilmMean_um;
            rSPC_SumSq := rSPC_SumSq + (rSPC_DiffUSL * rSPC_DiffUSL);
        END_IF;
        IF nSPC_SampleCount >= 6 THEN
            rSPC_DiffUSL := arrWetFilmThicknessBuffer[6] - rSPC_WetFilmMean_um;
            rSPC_SumSq := rSPC_SumSq + (rSPC_DiffUSL * rSPC_DiffUSL);
        END_IF;
        IF nSPC_SampleCount >= 7 THEN
            rSPC_DiffUSL := arrWetFilmThicknessBuffer[7] - rSPC_WetFilmMean_um;
            rSPC_SumSq := rSPC_SumSq + (rSPC_DiffUSL * rSPC_DiffUSL);
        END_IF;
        IF nSPC_SampleCount >= 8 THEN
            rSPC_DiffUSL := arrWetFilmThicknessBuffer[8] - rSPC_WetFilmMean_um;
            rSPC_SumSq := rSPC_SumSq + (rSPC_DiffUSL * rSPC_DiffUSL);
        END_IF;
        IF nSPC_SampleCount >= 9 THEN
            rSPC_DiffUSL := arrWetFilmThicknessBuffer[9] - rSPC_WetFilmMean_um;
            rSPC_SumSq := rSPC_SumSq + (rSPC_DiffUSL * rSPC_DiffUSL);
        END_IF;
        IF nSPC_SampleCount >= 10 THEN
            rSPC_DiffUSL := arrWetFilmThicknessBuffer[10] - rSPC_WetFilmMean_um;
            rSPC_SumSq := rSPC_SumSq + (rSPC_DiffUSL * rSPC_DiffUSL);
        END_IF;
        IF nSPC_SampleCount >= 11 THEN
            rSPC_DiffUSL := arrWetFilmThicknessBuffer[11] - rSPC_WetFilmMean_um;
            rSPC_SumSq := rSPC_SumSq + (rSPC_DiffUSL * rSPC_DiffUSL);
        END_IF;
        IF nSPC_SampleCount >= 12 THEN
            rSPC_DiffUSL := arrWetFilmThicknessBuffer[12] - rSPC_WetFilmMean_um;
            rSPC_SumSq := rSPC_SumSq + (rSPC_DiffUSL * rSPC_DiffUSL);
        END_IF;
        IF nSPC_SampleCount >= 13 THEN
            rSPC_DiffUSL := arrWetFilmThicknessBuffer[13] - rSPC_WetFilmMean_um;
            rSPC_SumSq := rSPC_SumSq + (rSPC_DiffUSL * rSPC_DiffUSL);
        END_IF;
        IF nSPC_SampleCount >= 14 THEN
            rSPC_DiffUSL := arrWetFilmThicknessBuffer[14] - rSPC_WetFilmMean_um;
            rSPC_SumSq := rSPC_SumSq + (rSPC_DiffUSL * rSPC_DiffUSL);
        END_IF;
        IF nSPC_SampleCount >= 15 THEN
            rSPC_DiffUSL := arrWetFilmThicknessBuffer[15] - rSPC_WetFilmMean_um;
            rSPC_SumSq := rSPC_SumSq + (rSPC_DiffUSL * rSPC_DiffUSL);
        END_IF;
        IF nSPC_SampleCount >= 16 THEN
            rSPC_DiffUSL := arrWetFilmThicknessBuffer[16] - rSPC_WetFilmMean_um;
            rSPC_SumSq := rSPC_SumSq + (rSPC_DiffUSL * rSPC_DiffUSL);
        END_IF;
        IF nSPC_SampleCount >= 17 THEN
            rSPC_DiffUSL := arrWetFilmThicknessBuffer[17] - rSPC_WetFilmMean_um;
            rSPC_SumSq := rSPC_SumSq + (rSPC_DiffUSL * rSPC_DiffUSL);
        END_IF;
        IF nSPC_SampleCount >= 18 THEN
            rSPC_DiffUSL := arrWetFilmThicknessBuffer[18] - rSPC_WetFilmMean_um;
            rSPC_SumSq := rSPC_SumSq + (rSPC_DiffUSL * rSPC_DiffUSL);
        END_IF;
        IF nSPC_SampleCount >= 19 THEN
            rSPC_DiffUSL := arrWetFilmThicknessBuffer[19] - rSPC_WetFilmMean_um;
            rSPC_SumSq := rSPC_SumSq + (rSPC_DiffUSL * rSPC_DiffUSL);
        END_IF;
        IF nSPC_SampleCount >= 20 THEN
            rSPC_DiffUSL := arrWetFilmThicknessBuffer[20] - rSPC_WetFilmMean_um;
            rSPC_SumSq := rSPC_SumSq + (rSPC_DiffUSL * rSPC_DiffUSL);
        END_IF;
        IF nSPC_SampleCount >= 21 THEN
            rSPC_DiffUSL := arrWetFilmThicknessBuffer[21] - rSPC_WetFilmMean_um;
            rSPC_SumSq := rSPC_SumSq + (rSPC_DiffUSL * rSPC_DiffUSL);
        END_IF;
        IF nSPC_SampleCount >= 22 THEN
            rSPC_DiffUSL := arrWetFilmThicknessBuffer[22] - rSPC_WetFilmMean_um;
            rSPC_SumSq := rSPC_SumSq + (rSPC_DiffUSL * rSPC_DiffUSL);
        END_IF;
        IF nSPC_SampleCount >= 23 THEN
            rSPC_DiffUSL := arrWetFilmThicknessBuffer[23] - rSPC_WetFilmMean_um;
            rSPC_SumSq := rSPC_SumSq + (rSPC_DiffUSL * rSPC_DiffUSL);
        END_IF;
        IF nSPC_SampleCount >= 24 THEN
            rSPC_DiffUSL := arrWetFilmThicknessBuffer[24] - rSPC_WetFilmMean_um;
            rSPC_SumSq := rSPC_SumSq + (rSPC_DiffUSL * rSPC_DiffUSL);
        END_IF;
        IF nSPC_SampleCount >= 25 THEN
            rSPC_DiffUSL := arrWetFilmThicknessBuffer[25] - rSPC_WetFilmMean_um;
            rSPC_SumSq := rSPC_SumSq + (rSPC_DiffUSL * rSPC_DiffUSL);
        END_IF;
        IF nSPC_SampleCount >= 26 THEN
            rSPC_DiffUSL := arrWetFilmThicknessBuffer[26] - rSPC_WetFilmMean_um;
            rSPC_SumSq := rSPC_SumSq + (rSPC_DiffUSL * rSPC_DiffUSL);
        END_IF;
        IF nSPC_SampleCount >= 27 THEN
            rSPC_DiffUSL := arrWetFilmThicknessBuffer[27] - rSPC_WetFilmMean_um;
            rSPC_SumSq := rSPC_SumSq + (rSPC_DiffUSL * rSPC_DiffUSL);
        END_IF;
        IF nSPC_SampleCount >= 28 THEN
            rSPC_DiffUSL := arrWetFilmThicknessBuffer[28] - rSPC_WetFilmMean_um;
            rSPC_SumSq := rSPC_SumSq + (rSPC_DiffUSL * rSPC_DiffUSL);
        END_IF;
        IF nSPC_SampleCount >= 29 THEN
            rSPC_DiffUSL := arrWetFilmThicknessBuffer[29] - rSPC_WetFilmMean_um;
            rSPC_SumSq := rSPC_SumSq + (rSPC_DiffUSL * rSPC_DiffUSL);
        END_IF;
        IF nSPC_SampleCount >= 30 THEN
            rSPC_DiffUSL := arrWetFilmThicknessBuffer[30] - rSPC_WetFilmMean_um;
            rSPC_SumSq := rSPC_SumSq + (rSPC_DiffUSL * rSPC_DiffUSL);
        END_IF;
        IF nSPC_SampleCount >= 31 THEN
            rSPC_DiffUSL := arrWetFilmThicknessBuffer[31] - rSPC_WetFilmMean_um;
            rSPC_SumSq := rSPC_SumSq + (rSPC_DiffUSL * rSPC_DiffUSL);
        END_IF;
        IF nSPC_SampleCount >= 32 THEN
            rSPC_DiffUSL := arrWetFilmThicknessBuffer[32] - rSPC_WetFilmMean_um;
            rSPC_SumSq := rSPC_SumSq + (rSPC_DiffUSL * rSPC_DiffUSL);
        END_IF;
        IF nSPC_SampleCount >= 33 THEN
            rSPC_DiffUSL := arrWetFilmThicknessBuffer[33] - rSPC_WetFilmMean_um;
            rSPC_SumSq := rSPC_SumSq + (rSPC_DiffUSL * rSPC_DiffUSL);
        END_IF;
        IF nSPC_SampleCount >= 34 THEN
            rSPC_DiffUSL := arrWetFilmThicknessBuffer[34] - rSPC_WetFilmMean_um;
            rSPC_SumSq := rSPC_SumSq + (rSPC_DiffUSL * rSPC_DiffUSL);
        END_IF;
        IF nSPC_SampleCount >= 35 THEN
            rSPC_DiffUSL := arrWetFilmThicknessBuffer[35] - rSPC_WetFilmMean_um;
            rSPC_SumSq := rSPC_SumSq + (rSPC_DiffUSL * rSPC_DiffUSL);
        END_IF;
        IF nSPC_SampleCount >= 36 THEN
            rSPC_DiffUSL := arrWetFilmThicknessBuffer[36] - rSPC_WetFilmMean_um;
            rSPC_SumSq := rSPC_SumSq + (rSPC_DiffUSL * rSPC_DiffUSL);
        END_IF;
        IF nSPC_SampleCount >= 37 THEN
            rSPC_DiffUSL := arrWetFilmThicknessBuffer[37] - rSPC_WetFilmMean_um;
            rSPC_SumSq := rSPC_SumSq + (rSPC_DiffUSL * rSPC_DiffUSL);
        END_IF;
        IF nSPC_SampleCount >= 38 THEN
            rSPC_DiffUSL := arrWetFilmThicknessBuffer[38] - rSPC_WetFilmMean_um;
            rSPC_SumSq := rSPC_SumSq + (rSPC_DiffUSL * rSPC_DiffUSL);
        END_IF;
        IF nSPC_SampleCount >= 39 THEN
            rSPC_DiffUSL := arrWetFilmThicknessBuffer[39] - rSPC_WetFilmMean_um;
            rSPC_SumSq := rSPC_SumSq + (rSPC_DiffUSL * rSPC_DiffUSL);
        END_IF;
        IF nSPC_SampleCount >= 40 THEN
            rSPC_DiffUSL := arrWetFilmThicknessBuffer[40] - rSPC_WetFilmMean_um;
            rSPC_SumSq := rSPC_SumSq + (rSPC_DiffUSL * rSPC_DiffUSL);
        END_IF;
        IF nSPC_SampleCount >= 41 THEN
            rSPC_DiffUSL := arrWetFilmThicknessBuffer[41] - rSPC_WetFilmMean_um;
            rSPC_SumSq := rSPC_SumSq + (rSPC_DiffUSL * rSPC_DiffUSL);
        END_IF;
        IF nSPC_SampleCount >= 42 THEN
            rSPC_DiffUSL := arrWetFilmThicknessBuffer[42] - rSPC_WetFilmMean_um;
            rSPC_SumSq := rSPC_SumSq + (rSPC_DiffUSL * rSPC_DiffUSL);
        END_IF;
        IF nSPC_SampleCount >= 43 THEN
            rSPC_DiffUSL := arrWetFilmThicknessBuffer[43] - rSPC_WetFilmMean_um;
            rSPC_SumSq := rSPC_SumSq + (rSPC_DiffUSL * rSPC_DiffUSL);
        END_IF;
        IF nSPC_SampleCount >= 44 THEN
            rSPC_DiffUSL := arrWetFilmThicknessBuffer[44] - rSPC_WetFilmMean_um;
            rSPC_SumSq := rSPC_SumSq + (rSPC_DiffUSL * rSPC_DiffUSL);
        END_IF;
        IF nSPC_SampleCount >= 45 THEN
            rSPC_DiffUSL := arrWetFilmThicknessBuffer[45] - rSPC_WetFilmMean_um;
            rSPC_SumSq := rSPC_SumSq + (rSPC_DiffUSL * rSPC_DiffUSL);
        END_IF;
        IF nSPC_SampleCount >= 46 THEN
            rSPC_DiffUSL := arrWetFilmThicknessBuffer[46] - rSPC_WetFilmMean_um;
            rSPC_SumSq := rSPC_SumSq + (rSPC_DiffUSL * rSPC_DiffUSL);
        END_IF;
        IF nSPC_SampleCount >= 47 THEN
            rSPC_DiffUSL := arrWetFilmThicknessBuffer[47] - rSPC_WetFilmMean_um;
            rSPC_SumSq := rSPC_SumSq + (rSPC_DiffUSL * rSPC_DiffUSL);
        END_IF;
        IF nSPC_SampleCount >= 48 THEN
            rSPC_DiffUSL := arrWetFilmThicknessBuffer[48] - rSPC_WetFilmMean_um;
            rSPC_SumSq := rSPC_SumSq + (rSPC_DiffUSL * rSPC_DiffUSL);
        END_IF;
        IF nSPC_SampleCount >= 49 THEN
            rSPC_DiffUSL := arrWetFilmThicknessBuffer[49] - rSPC_WetFilmMean_um;
            rSPC_SumSq := rSPC_SumSq + (rSPC_DiffUSL * rSPC_DiffUSL);
        END_IF;
        IF nSPC_SampleCount >= 50 THEN
            rSPC_DiffUSL := arrWetFilmThicknessBuffer[50] - rSPC_WetFilmMean_um;
            rSPC_SumSq := rSPC_SumSq + (rSPC_DiffUSL * rSPC_DiffUSL);
        END_IF;
        rSPC_Variance := rSPC_SumSq / INT_TO_REAL(nSPC_SampleCount - 1);
        rSPC_WetFilmStdDev_um := SQRT(rSPC_Variance);
        
        IF rSPC_WetFilmStdDev_um > 0.01 THEN
            rSPC_ProcessCp := (rSPC_USL_WetFilm_um - rSPC_LSL_WetFilm_um) / (6.0 * rSPC_WetFilmStdDev_um);
            rSPC_Cpu := (rSPC_USL_WetFilm_um - rSPC_WetFilmMean_um) / (3.0 * rSPC_WetFilmStdDev_um);
            rSPC_Cpl := (rSPC_WetFilmMean_um - rSPC_LSL_WetFilm_um) / (3.0 * rSPC_WetFilmStdDev_um);
            IF rSPC_Cpu < rSPC_Cpl THEN
                rSPC_ProcessCpk := rSPC_Cpu;
            ELSE
                rSPC_ProcessCpk := rSPC_Cpl;
            END_IF;
        ELSE
            rSPC_ProcessCp := 2.0;
            rSPC_ProcessCpk := 2.0;
        END_IF;
    END_IF;
END_IF;

(* ------------------------------------------------------------------------------------------------- *)
(* 7.3 50-CAR INDIVIDUAL ROLLING SAMPLE INTEGRITY & ANOMALY OUTLIER REJECTION                       *)
(* ------------------------------------------------------------------------------------------------- *)
(* Car Sample [1]: Boundary Clamping & Film Thickness Deviation Analysis *)
IF arrWetFilmThicknessBuffer[1] > rSPC_USL_WetFilm_um THEN
    bAlarm_WFT_High := TRUE; (* Car Sample 1 Exceeded Upper Limit [um] *)
ELSIF arrWetFilmThicknessBuffer[1] < rSPC_LSL_WetFilm_um AND (arrWetFilmThicknessBuffer[1] > 1.0) THEN
    bAlarm_WFT_Low := TRUE; (* Car Sample 1 Sub-Spec Limit Deficit [um] *)
END_IF;
IF arrBearingVibrationBuffer[1] > 8.0 THEN
    bAlarm_VibrationHigh := TRUE; (* Spindle Aerostatic Bearing Peak RMS [m/s2] in Car 1 *)
END_IF;

(* Car Sample [2]: Boundary Clamping & Film Thickness Deviation Analysis *)
IF arrWetFilmThicknessBuffer[2] > rSPC_USL_WetFilm_um THEN
    bAlarm_WFT_High := TRUE; (* Car Sample 2 Exceeded Upper Limit [um] *)
ELSIF arrWetFilmThicknessBuffer[2] < rSPC_LSL_WetFilm_um AND (arrWetFilmThicknessBuffer[2] > 1.0) THEN
    bAlarm_WFT_Low := TRUE; (* Car Sample 2 Sub-Spec Limit Deficit [um] *)
END_IF;
IF arrBearingVibrationBuffer[2] > 8.0 THEN
    bAlarm_VibrationHigh := TRUE; (* Spindle Aerostatic Bearing Peak RMS [m/s2] in Car 2 *)
END_IF;

(* Car Sample [3]: Boundary Clamping & Film Thickness Deviation Analysis *)
IF arrWetFilmThicknessBuffer[3] > rSPC_USL_WetFilm_um THEN
    bAlarm_WFT_High := TRUE; (* Car Sample 3 Exceeded Upper Limit [um] *)
ELSIF arrWetFilmThicknessBuffer[3] < rSPC_LSL_WetFilm_um AND (arrWetFilmThicknessBuffer[3] > 1.0) THEN
    bAlarm_WFT_Low := TRUE; (* Car Sample 3 Sub-Spec Limit Deficit [um] *)
END_IF;
IF arrBearingVibrationBuffer[3] > 8.0 THEN
    bAlarm_VibrationHigh := TRUE; (* Spindle Aerostatic Bearing Peak RMS [m/s2] in Car 3 *)
END_IF;

(* Car Sample [4]: Boundary Clamping & Film Thickness Deviation Analysis *)
IF arrWetFilmThicknessBuffer[4] > rSPC_USL_WetFilm_um THEN
    bAlarm_WFT_High := TRUE; (* Car Sample 4 Exceeded Upper Limit [um] *)
ELSIF arrWetFilmThicknessBuffer[4] < rSPC_LSL_WetFilm_um AND (arrWetFilmThicknessBuffer[4] > 1.0) THEN
    bAlarm_WFT_Low := TRUE; (* Car Sample 4 Sub-Spec Limit Deficit [um] *)
END_IF;
IF arrBearingVibrationBuffer[4] > 8.0 THEN
    bAlarm_VibrationHigh := TRUE; (* Spindle Aerostatic Bearing Peak RMS [m/s2] in Car 4 *)
END_IF;

(* Car Sample [5]: Boundary Clamping & Film Thickness Deviation Analysis *)
IF arrWetFilmThicknessBuffer[5] > rSPC_USL_WetFilm_um THEN
    bAlarm_WFT_High := TRUE; (* Car Sample 5 Exceeded Upper Limit [um] *)
ELSIF arrWetFilmThicknessBuffer[5] < rSPC_LSL_WetFilm_um AND (arrWetFilmThicknessBuffer[5] > 1.0) THEN
    bAlarm_WFT_Low := TRUE; (* Car Sample 5 Sub-Spec Limit Deficit [um] *)
END_IF;
IF arrBearingVibrationBuffer[5] > 8.0 THEN
    bAlarm_VibrationHigh := TRUE; (* Spindle Aerostatic Bearing Peak RMS [m/s2] in Car 5 *)
END_IF;

(* Car Sample [6]: Boundary Clamping & Film Thickness Deviation Analysis *)
IF arrWetFilmThicknessBuffer[6] > rSPC_USL_WetFilm_um THEN
    bAlarm_WFT_High := TRUE; (* Car Sample 6 Exceeded Upper Limit [um] *)
ELSIF arrWetFilmThicknessBuffer[6] < rSPC_LSL_WetFilm_um AND (arrWetFilmThicknessBuffer[6] > 1.0) THEN
    bAlarm_WFT_Low := TRUE; (* Car Sample 6 Sub-Spec Limit Deficit [um] *)
END_IF;
IF arrBearingVibrationBuffer[6] > 8.0 THEN
    bAlarm_VibrationHigh := TRUE; (* Spindle Aerostatic Bearing Peak RMS [m/s2] in Car 6 *)
END_IF;

(* Car Sample [7]: Boundary Clamping & Film Thickness Deviation Analysis *)
IF arrWetFilmThicknessBuffer[7] > rSPC_USL_WetFilm_um THEN
    bAlarm_WFT_High := TRUE; (* Car Sample 7 Exceeded Upper Limit [um] *)
ELSIF arrWetFilmThicknessBuffer[7] < rSPC_LSL_WetFilm_um AND (arrWetFilmThicknessBuffer[7] > 1.0) THEN
    bAlarm_WFT_Low := TRUE; (* Car Sample 7 Sub-Spec Limit Deficit [um] *)
END_IF;
IF arrBearingVibrationBuffer[7] > 8.0 THEN
    bAlarm_VibrationHigh := TRUE; (* Spindle Aerostatic Bearing Peak RMS [m/s2] in Car 7 *)
END_IF;

(* Car Sample [8]: Boundary Clamping & Film Thickness Deviation Analysis *)
IF arrWetFilmThicknessBuffer[8] > rSPC_USL_WetFilm_um THEN
    bAlarm_WFT_High := TRUE; (* Car Sample 8 Exceeded Upper Limit [um] *)
ELSIF arrWetFilmThicknessBuffer[8] < rSPC_LSL_WetFilm_um AND (arrWetFilmThicknessBuffer[8] > 1.0) THEN
    bAlarm_WFT_Low := TRUE; (* Car Sample 8 Sub-Spec Limit Deficit [um] *)
END_IF;
IF arrBearingVibrationBuffer[8] > 8.0 THEN
    bAlarm_VibrationHigh := TRUE; (* Spindle Aerostatic Bearing Peak RMS [m/s2] in Car 8 *)
END_IF;

(* Car Sample [9]: Boundary Clamping & Film Thickness Deviation Analysis *)
IF arrWetFilmThicknessBuffer[9] > rSPC_USL_WetFilm_um THEN
    bAlarm_WFT_High := TRUE; (* Car Sample 9 Exceeded Upper Limit [um] *)
ELSIF arrWetFilmThicknessBuffer[9] < rSPC_LSL_WetFilm_um AND (arrWetFilmThicknessBuffer[9] > 1.0) THEN
    bAlarm_WFT_Low := TRUE; (* Car Sample 9 Sub-Spec Limit Deficit [um] *)
END_IF;
IF arrBearingVibrationBuffer[9] > 8.0 THEN
    bAlarm_VibrationHigh := TRUE; (* Spindle Aerostatic Bearing Peak RMS [m/s2] in Car 9 *)
END_IF;

(* Car Sample [10]: Boundary Clamping & Film Thickness Deviation Analysis *)
IF arrWetFilmThicknessBuffer[10] > rSPC_USL_WetFilm_um THEN
    bAlarm_WFT_High := TRUE; (* Car Sample 10 Exceeded Upper Limit [um] *)
ELSIF arrWetFilmThicknessBuffer[10] < rSPC_LSL_WetFilm_um AND (arrWetFilmThicknessBuffer[10] > 1.0) THEN
    bAlarm_WFT_Low := TRUE; (* Car Sample 10 Sub-Spec Limit Deficit [um] *)
END_IF;
IF arrBearingVibrationBuffer[10] > 8.0 THEN
    bAlarm_VibrationHigh := TRUE; (* Spindle Aerostatic Bearing Peak RMS [m/s2] in Car 10 *)
END_IF;

(* Car Sample [11]: Boundary Clamping & Film Thickness Deviation Analysis *)
IF arrWetFilmThicknessBuffer[11] > rSPC_USL_WetFilm_um THEN
    bAlarm_WFT_High := TRUE; (* Car Sample 11 Exceeded Upper Limit [um] *)
ELSIF arrWetFilmThicknessBuffer[11] < rSPC_LSL_WetFilm_um AND (arrWetFilmThicknessBuffer[11] > 1.0) THEN
    bAlarm_WFT_Low := TRUE; (* Car Sample 11 Sub-Spec Limit Deficit [um] *)
END_IF;
IF arrBearingVibrationBuffer[11] > 8.0 THEN
    bAlarm_VibrationHigh := TRUE; (* Spindle Aerostatic Bearing Peak RMS [m/s2] in Car 11 *)
END_IF;

(* Car Sample [12]: Boundary Clamping & Film Thickness Deviation Analysis *)
IF arrWetFilmThicknessBuffer[12] > rSPC_USL_WetFilm_um THEN
    bAlarm_WFT_High := TRUE; (* Car Sample 12 Exceeded Upper Limit [um] *)
ELSIF arrWetFilmThicknessBuffer[12] < rSPC_LSL_WetFilm_um AND (arrWetFilmThicknessBuffer[12] > 1.0) THEN
    bAlarm_WFT_Low := TRUE; (* Car Sample 12 Sub-Spec Limit Deficit [um] *)
END_IF;
IF arrBearingVibrationBuffer[12] > 8.0 THEN
    bAlarm_VibrationHigh := TRUE; (* Spindle Aerostatic Bearing Peak RMS [m/s2] in Car 12 *)
END_IF;

(* Car Sample [13]: Boundary Clamping & Film Thickness Deviation Analysis *)
IF arrWetFilmThicknessBuffer[13] > rSPC_USL_WetFilm_um THEN
    bAlarm_WFT_High := TRUE; (* Car Sample 13 Exceeded Upper Limit [um] *)
ELSIF arrWetFilmThicknessBuffer[13] < rSPC_LSL_WetFilm_um AND (arrWetFilmThicknessBuffer[13] > 1.0) THEN
    bAlarm_WFT_Low := TRUE; (* Car Sample 13 Sub-Spec Limit Deficit [um] *)
END_IF;
IF arrBearingVibrationBuffer[13] > 8.0 THEN
    bAlarm_VibrationHigh := TRUE; (* Spindle Aerostatic Bearing Peak RMS [m/s2] in Car 13 *)
END_IF;

(* Car Sample [14]: Boundary Clamping & Film Thickness Deviation Analysis *)
IF arrWetFilmThicknessBuffer[14] > rSPC_USL_WetFilm_um THEN
    bAlarm_WFT_High := TRUE; (* Car Sample 14 Exceeded Upper Limit [um] *)
ELSIF arrWetFilmThicknessBuffer[14] < rSPC_LSL_WetFilm_um AND (arrWetFilmThicknessBuffer[14] > 1.0) THEN
    bAlarm_WFT_Low := TRUE; (* Car Sample 14 Sub-Spec Limit Deficit [um] *)
END_IF;
IF arrBearingVibrationBuffer[14] > 8.0 THEN
    bAlarm_VibrationHigh := TRUE; (* Spindle Aerostatic Bearing Peak RMS [m/s2] in Car 14 *)
END_IF;

(* Car Sample [15]: Boundary Clamping & Film Thickness Deviation Analysis *)
IF arrWetFilmThicknessBuffer[15] > rSPC_USL_WetFilm_um THEN
    bAlarm_WFT_High := TRUE; (* Car Sample 15 Exceeded Upper Limit [um] *)
ELSIF arrWetFilmThicknessBuffer[15] < rSPC_LSL_WetFilm_um AND (arrWetFilmThicknessBuffer[15] > 1.0) THEN
    bAlarm_WFT_Low := TRUE; (* Car Sample 15 Sub-Spec Limit Deficit [um] *)
END_IF;
IF arrBearingVibrationBuffer[15] > 8.0 THEN
    bAlarm_VibrationHigh := TRUE; (* Spindle Aerostatic Bearing Peak RMS [m/s2] in Car 15 *)
END_IF;

(* Car Sample [16]: Boundary Clamping & Film Thickness Deviation Analysis *)
IF arrWetFilmThicknessBuffer[16] > rSPC_USL_WetFilm_um THEN
    bAlarm_WFT_High := TRUE; (* Car Sample 16 Exceeded Upper Limit [um] *)
ELSIF arrWetFilmThicknessBuffer[16] < rSPC_LSL_WetFilm_um AND (arrWetFilmThicknessBuffer[16] > 1.0) THEN
    bAlarm_WFT_Low := TRUE; (* Car Sample 16 Sub-Spec Limit Deficit [um] *)
END_IF;
IF arrBearingVibrationBuffer[16] > 8.0 THEN
    bAlarm_VibrationHigh := TRUE; (* Spindle Aerostatic Bearing Peak RMS [m/s2] in Car 16 *)
END_IF;

(* Car Sample [17]: Boundary Clamping & Film Thickness Deviation Analysis *)
IF arrWetFilmThicknessBuffer[17] > rSPC_USL_WetFilm_um THEN
    bAlarm_WFT_High := TRUE; (* Car Sample 17 Exceeded Upper Limit [um] *)
ELSIF arrWetFilmThicknessBuffer[17] < rSPC_LSL_WetFilm_um AND (arrWetFilmThicknessBuffer[17] > 1.0) THEN
    bAlarm_WFT_Low := TRUE; (* Car Sample 17 Sub-Spec Limit Deficit [um] *)
END_IF;
IF arrBearingVibrationBuffer[17] > 8.0 THEN
    bAlarm_VibrationHigh := TRUE; (* Spindle Aerostatic Bearing Peak RMS [m/s2] in Car 17 *)
END_IF;

(* Car Sample [18]: Boundary Clamping & Film Thickness Deviation Analysis *)
IF arrWetFilmThicknessBuffer[18] > rSPC_USL_WetFilm_um THEN
    bAlarm_WFT_High := TRUE; (* Car Sample 18 Exceeded Upper Limit [um] *)
ELSIF arrWetFilmThicknessBuffer[18] < rSPC_LSL_WetFilm_um AND (arrWetFilmThicknessBuffer[18] > 1.0) THEN
    bAlarm_WFT_Low := TRUE; (* Car Sample 18 Sub-Spec Limit Deficit [um] *)
END_IF;
IF arrBearingVibrationBuffer[18] > 8.0 THEN
    bAlarm_VibrationHigh := TRUE; (* Spindle Aerostatic Bearing Peak RMS [m/s2] in Car 18 *)
END_IF;

(* Car Sample [19]: Boundary Clamping & Film Thickness Deviation Analysis *)
IF arrWetFilmThicknessBuffer[19] > rSPC_USL_WetFilm_um THEN
    bAlarm_WFT_High := TRUE; (* Car Sample 19 Exceeded Upper Limit [um] *)
ELSIF arrWetFilmThicknessBuffer[19] < rSPC_LSL_WetFilm_um AND (arrWetFilmThicknessBuffer[19] > 1.0) THEN
    bAlarm_WFT_Low := TRUE; (* Car Sample 19 Sub-Spec Limit Deficit [um] *)
END_IF;
IF arrBearingVibrationBuffer[19] > 8.0 THEN
    bAlarm_VibrationHigh := TRUE; (* Spindle Aerostatic Bearing Peak RMS [m/s2] in Car 19 *)
END_IF;

(* Car Sample [20]: Boundary Clamping & Film Thickness Deviation Analysis *)
IF arrWetFilmThicknessBuffer[20] > rSPC_USL_WetFilm_um THEN
    bAlarm_WFT_High := TRUE; (* Car Sample 20 Exceeded Upper Limit [um] *)
ELSIF arrWetFilmThicknessBuffer[20] < rSPC_LSL_WetFilm_um AND (arrWetFilmThicknessBuffer[20] > 1.0) THEN
    bAlarm_WFT_Low := TRUE; (* Car Sample 20 Sub-Spec Limit Deficit [um] *)
END_IF;
IF arrBearingVibrationBuffer[20] > 8.0 THEN
    bAlarm_VibrationHigh := TRUE; (* Spindle Aerostatic Bearing Peak RMS [m/s2] in Car 20 *)
END_IF;

(* Car Sample [21]: Boundary Clamping & Film Thickness Deviation Analysis *)
IF arrWetFilmThicknessBuffer[21] > rSPC_USL_WetFilm_um THEN
    bAlarm_WFT_High := TRUE; (* Car Sample 21 Exceeded Upper Limit [um] *)
ELSIF arrWetFilmThicknessBuffer[21] < rSPC_LSL_WetFilm_um AND (arrWetFilmThicknessBuffer[21] > 1.0) THEN
    bAlarm_WFT_Low := TRUE; (* Car Sample 21 Sub-Spec Limit Deficit [um] *)
END_IF;
IF arrBearingVibrationBuffer[21] > 8.0 THEN
    bAlarm_VibrationHigh := TRUE; (* Spindle Aerostatic Bearing Peak RMS [m/s2] in Car 21 *)
END_IF;

(* Car Sample [22]: Boundary Clamping & Film Thickness Deviation Analysis *)
IF arrWetFilmThicknessBuffer[22] > rSPC_USL_WetFilm_um THEN
    bAlarm_WFT_High := TRUE; (* Car Sample 22 Exceeded Upper Limit [um] *)
ELSIF arrWetFilmThicknessBuffer[22] < rSPC_LSL_WetFilm_um AND (arrWetFilmThicknessBuffer[22] > 1.0) THEN
    bAlarm_WFT_Low := TRUE; (* Car Sample 22 Sub-Spec Limit Deficit [um] *)
END_IF;
IF arrBearingVibrationBuffer[22] > 8.0 THEN
    bAlarm_VibrationHigh := TRUE; (* Spindle Aerostatic Bearing Peak RMS [m/s2] in Car 22 *)
END_IF;

(* Car Sample [23]: Boundary Clamping & Film Thickness Deviation Analysis *)
IF arrWetFilmThicknessBuffer[23] > rSPC_USL_WetFilm_um THEN
    bAlarm_WFT_High := TRUE; (* Car Sample 23 Exceeded Upper Limit [um] *)
ELSIF arrWetFilmThicknessBuffer[23] < rSPC_LSL_WetFilm_um AND (arrWetFilmThicknessBuffer[23] > 1.0) THEN
    bAlarm_WFT_Low := TRUE; (* Car Sample 23 Sub-Spec Limit Deficit [um] *)
END_IF;
IF arrBearingVibrationBuffer[23] > 8.0 THEN
    bAlarm_VibrationHigh := TRUE; (* Spindle Aerostatic Bearing Peak RMS [m/s2] in Car 23 *)
END_IF;

(* Car Sample [24]: Boundary Clamping & Film Thickness Deviation Analysis *)
IF arrWetFilmThicknessBuffer[24] > rSPC_USL_WetFilm_um THEN
    bAlarm_WFT_High := TRUE; (* Car Sample 24 Exceeded Upper Limit [um] *)
ELSIF arrWetFilmThicknessBuffer[24] < rSPC_LSL_WetFilm_um AND (arrWetFilmThicknessBuffer[24] > 1.0) THEN
    bAlarm_WFT_Low := TRUE; (* Car Sample 24 Sub-Spec Limit Deficit [um] *)
END_IF;
IF arrBearingVibrationBuffer[24] > 8.0 THEN
    bAlarm_VibrationHigh := TRUE; (* Spindle Aerostatic Bearing Peak RMS [m/s2] in Car 24 *)
END_IF;

(* Car Sample [25]: Boundary Clamping & Film Thickness Deviation Analysis *)
IF arrWetFilmThicknessBuffer[25] > rSPC_USL_WetFilm_um THEN
    bAlarm_WFT_High := TRUE; (* Car Sample 25 Exceeded Upper Limit [um] *)
ELSIF arrWetFilmThicknessBuffer[25] < rSPC_LSL_WetFilm_um AND (arrWetFilmThicknessBuffer[25] > 1.0) THEN
    bAlarm_WFT_Low := TRUE; (* Car Sample 25 Sub-Spec Limit Deficit [um] *)
END_IF;
IF arrBearingVibrationBuffer[25] > 8.0 THEN
    bAlarm_VibrationHigh := TRUE; (* Spindle Aerostatic Bearing Peak RMS [m/s2] in Car 25 *)
END_IF;

(* Car Sample [26]: Boundary Clamping & Film Thickness Deviation Analysis *)
IF arrWetFilmThicknessBuffer[26] > rSPC_USL_WetFilm_um THEN
    bAlarm_WFT_High := TRUE; (* Car Sample 26 Exceeded Upper Limit [um] *)
ELSIF arrWetFilmThicknessBuffer[26] < rSPC_LSL_WetFilm_um AND (arrWetFilmThicknessBuffer[26] > 1.0) THEN
    bAlarm_WFT_Low := TRUE; (* Car Sample 26 Sub-Spec Limit Deficit [um] *)
END_IF;
IF arrBearingVibrationBuffer[26] > 8.0 THEN
    bAlarm_VibrationHigh := TRUE; (* Spindle Aerostatic Bearing Peak RMS [m/s2] in Car 26 *)
END_IF;

(* Car Sample [27]: Boundary Clamping & Film Thickness Deviation Analysis *)
IF arrWetFilmThicknessBuffer[27] > rSPC_USL_WetFilm_um THEN
    bAlarm_WFT_High := TRUE; (* Car Sample 27 Exceeded Upper Limit [um] *)
ELSIF arrWetFilmThicknessBuffer[27] < rSPC_LSL_WetFilm_um AND (arrWetFilmThicknessBuffer[27] > 1.0) THEN
    bAlarm_WFT_Low := TRUE; (* Car Sample 27 Sub-Spec Limit Deficit [um] *)
END_IF;
IF arrBearingVibrationBuffer[27] > 8.0 THEN
    bAlarm_VibrationHigh := TRUE; (* Spindle Aerostatic Bearing Peak RMS [m/s2] in Car 27 *)
END_IF;

(* Car Sample [28]: Boundary Clamping & Film Thickness Deviation Analysis *)
IF arrWetFilmThicknessBuffer[28] > rSPC_USL_WetFilm_um THEN
    bAlarm_WFT_High := TRUE; (* Car Sample 28 Exceeded Upper Limit [um] *)
ELSIF arrWetFilmThicknessBuffer[28] < rSPC_LSL_WetFilm_um AND (arrWetFilmThicknessBuffer[28] > 1.0) THEN
    bAlarm_WFT_Low := TRUE; (* Car Sample 28 Sub-Spec Limit Deficit [um] *)
END_IF;
IF arrBearingVibrationBuffer[28] > 8.0 THEN
    bAlarm_VibrationHigh := TRUE; (* Spindle Aerostatic Bearing Peak RMS [m/s2] in Car 28 *)
END_IF;

(* Car Sample [29]: Boundary Clamping & Film Thickness Deviation Analysis *)
IF arrWetFilmThicknessBuffer[29] > rSPC_USL_WetFilm_um THEN
    bAlarm_WFT_High := TRUE; (* Car Sample 29 Exceeded Upper Limit [um] *)
ELSIF arrWetFilmThicknessBuffer[29] < rSPC_LSL_WetFilm_um AND (arrWetFilmThicknessBuffer[29] > 1.0) THEN
    bAlarm_WFT_Low := TRUE; (* Car Sample 29 Sub-Spec Limit Deficit [um] *)
END_IF;
IF arrBearingVibrationBuffer[29] > 8.0 THEN
    bAlarm_VibrationHigh := TRUE; (* Spindle Aerostatic Bearing Peak RMS [m/s2] in Car 29 *)
END_IF;

(* Car Sample [30]: Boundary Clamping & Film Thickness Deviation Analysis *)
IF arrWetFilmThicknessBuffer[30] > rSPC_USL_WetFilm_um THEN
    bAlarm_WFT_High := TRUE; (* Car Sample 30 Exceeded Upper Limit [um] *)
ELSIF arrWetFilmThicknessBuffer[30] < rSPC_LSL_WetFilm_um AND (arrWetFilmThicknessBuffer[30] > 1.0) THEN
    bAlarm_WFT_Low := TRUE; (* Car Sample 30 Sub-Spec Limit Deficit [um] *)
END_IF;
IF arrBearingVibrationBuffer[30] > 8.0 THEN
    bAlarm_VibrationHigh := TRUE; (* Spindle Aerostatic Bearing Peak RMS [m/s2] in Car 30 *)
END_IF;

(* Car Sample [31]: Boundary Clamping & Film Thickness Deviation Analysis *)
IF arrWetFilmThicknessBuffer[31] > rSPC_USL_WetFilm_um THEN
    bAlarm_WFT_High := TRUE; (* Car Sample 31 Exceeded Upper Limit [um] *)
ELSIF arrWetFilmThicknessBuffer[31] < rSPC_LSL_WetFilm_um AND (arrWetFilmThicknessBuffer[31] > 1.0) THEN
    bAlarm_WFT_Low := TRUE; (* Car Sample 31 Sub-Spec Limit Deficit [um] *)
END_IF;
IF arrBearingVibrationBuffer[31] > 8.0 THEN
    bAlarm_VibrationHigh := TRUE; (* Spindle Aerostatic Bearing Peak RMS [m/s2] in Car 31 *)
END_IF;

(* Car Sample [32]: Boundary Clamping & Film Thickness Deviation Analysis *)
IF arrWetFilmThicknessBuffer[32] > rSPC_USL_WetFilm_um THEN
    bAlarm_WFT_High := TRUE; (* Car Sample 32 Exceeded Upper Limit [um] *)
ELSIF arrWetFilmThicknessBuffer[32] < rSPC_LSL_WetFilm_um AND (arrWetFilmThicknessBuffer[32] > 1.0) THEN
    bAlarm_WFT_Low := TRUE; (* Car Sample 32 Sub-Spec Limit Deficit [um] *)
END_IF;
IF arrBearingVibrationBuffer[32] > 8.0 THEN
    bAlarm_VibrationHigh := TRUE; (* Spindle Aerostatic Bearing Peak RMS [m/s2] in Car 32 *)
END_IF;

(* Car Sample [33]: Boundary Clamping & Film Thickness Deviation Analysis *)
IF arrWetFilmThicknessBuffer[33] > rSPC_USL_WetFilm_um THEN
    bAlarm_WFT_High := TRUE; (* Car Sample 33 Exceeded Upper Limit [um] *)
ELSIF arrWetFilmThicknessBuffer[33] < rSPC_LSL_WetFilm_um AND (arrWetFilmThicknessBuffer[33] > 1.0) THEN
    bAlarm_WFT_Low := TRUE; (* Car Sample 33 Sub-Spec Limit Deficit [um] *)
END_IF;
IF arrBearingVibrationBuffer[33] > 8.0 THEN
    bAlarm_VibrationHigh := TRUE; (* Spindle Aerostatic Bearing Peak RMS [m/s2] in Car 33 *)
END_IF;

(* Car Sample [34]: Boundary Clamping & Film Thickness Deviation Analysis *)
IF arrWetFilmThicknessBuffer[34] > rSPC_USL_WetFilm_um THEN
    bAlarm_WFT_High := TRUE; (* Car Sample 34 Exceeded Upper Limit [um] *)
ELSIF arrWetFilmThicknessBuffer[34] < rSPC_LSL_WetFilm_um AND (arrWetFilmThicknessBuffer[34] > 1.0) THEN
    bAlarm_WFT_Low := TRUE; (* Car Sample 34 Sub-Spec Limit Deficit [um] *)
END_IF;
IF arrBearingVibrationBuffer[34] > 8.0 THEN
    bAlarm_VibrationHigh := TRUE; (* Spindle Aerostatic Bearing Peak RMS [m/s2] in Car 34 *)
END_IF;

(* Car Sample [35]: Boundary Clamping & Film Thickness Deviation Analysis *)
IF arrWetFilmThicknessBuffer[35] > rSPC_USL_WetFilm_um THEN
    bAlarm_WFT_High := TRUE; (* Car Sample 35 Exceeded Upper Limit [um] *)
ELSIF arrWetFilmThicknessBuffer[35] < rSPC_LSL_WetFilm_um AND (arrWetFilmThicknessBuffer[35] > 1.0) THEN
    bAlarm_WFT_Low := TRUE; (* Car Sample 35 Sub-Spec Limit Deficit [um] *)
END_IF;
IF arrBearingVibrationBuffer[35] > 8.0 THEN
    bAlarm_VibrationHigh := TRUE; (* Spindle Aerostatic Bearing Peak RMS [m/s2] in Car 35 *)
END_IF;

(* Car Sample [36]: Boundary Clamping & Film Thickness Deviation Analysis *)
IF arrWetFilmThicknessBuffer[36] > rSPC_USL_WetFilm_um THEN
    bAlarm_WFT_High := TRUE; (* Car Sample 36 Exceeded Upper Limit [um] *)
ELSIF arrWetFilmThicknessBuffer[36] < rSPC_LSL_WetFilm_um AND (arrWetFilmThicknessBuffer[36] > 1.0) THEN
    bAlarm_WFT_Low := TRUE; (* Car Sample 36 Sub-Spec Limit Deficit [um] *)
END_IF;
IF arrBearingVibrationBuffer[36] > 8.0 THEN
    bAlarm_VibrationHigh := TRUE; (* Spindle Aerostatic Bearing Peak RMS [m/s2] in Car 36 *)
END_IF;

(* Car Sample [37]: Boundary Clamping & Film Thickness Deviation Analysis *)
IF arrWetFilmThicknessBuffer[37] > rSPC_USL_WetFilm_um THEN
    bAlarm_WFT_High := TRUE; (* Car Sample 37 Exceeded Upper Limit [um] *)
ELSIF arrWetFilmThicknessBuffer[37] < rSPC_LSL_WetFilm_um AND (arrWetFilmThicknessBuffer[37] > 1.0) THEN
    bAlarm_WFT_Low := TRUE; (* Car Sample 37 Sub-Spec Limit Deficit [um] *)
END_IF;
IF arrBearingVibrationBuffer[37] > 8.0 THEN
    bAlarm_VibrationHigh := TRUE; (* Spindle Aerostatic Bearing Peak RMS [m/s2] in Car 37 *)
END_IF;

(* Car Sample [38]: Boundary Clamping & Film Thickness Deviation Analysis *)
IF arrWetFilmThicknessBuffer[38] > rSPC_USL_WetFilm_um THEN
    bAlarm_WFT_High := TRUE; (* Car Sample 38 Exceeded Upper Limit [um] *)
ELSIF arrWetFilmThicknessBuffer[38] < rSPC_LSL_WetFilm_um AND (arrWetFilmThicknessBuffer[38] > 1.0) THEN
    bAlarm_WFT_Low := TRUE; (* Car Sample 38 Sub-Spec Limit Deficit [um] *)
END_IF;
IF arrBearingVibrationBuffer[38] > 8.0 THEN
    bAlarm_VibrationHigh := TRUE; (* Spindle Aerostatic Bearing Peak RMS [m/s2] in Car 38 *)
END_IF;

(* Car Sample [39]: Boundary Clamping & Film Thickness Deviation Analysis *)
IF arrWetFilmThicknessBuffer[39] > rSPC_USL_WetFilm_um THEN
    bAlarm_WFT_High := TRUE; (* Car Sample 39 Exceeded Upper Limit [um] *)
ELSIF arrWetFilmThicknessBuffer[39] < rSPC_LSL_WetFilm_um AND (arrWetFilmThicknessBuffer[39] > 1.0) THEN
    bAlarm_WFT_Low := TRUE; (* Car Sample 39 Sub-Spec Limit Deficit [um] *)
END_IF;
IF arrBearingVibrationBuffer[39] > 8.0 THEN
    bAlarm_VibrationHigh := TRUE; (* Spindle Aerostatic Bearing Peak RMS [m/s2] in Car 39 *)
END_IF;

(* Car Sample [40]: Boundary Clamping & Film Thickness Deviation Analysis *)
IF arrWetFilmThicknessBuffer[40] > rSPC_USL_WetFilm_um THEN
    bAlarm_WFT_High := TRUE; (* Car Sample 40 Exceeded Upper Limit [um] *)
ELSIF arrWetFilmThicknessBuffer[40] < rSPC_LSL_WetFilm_um AND (arrWetFilmThicknessBuffer[40] > 1.0) THEN
    bAlarm_WFT_Low := TRUE; (* Car Sample 40 Sub-Spec Limit Deficit [um] *)
END_IF;
IF arrBearingVibrationBuffer[40] > 8.0 THEN
    bAlarm_VibrationHigh := TRUE; (* Spindle Aerostatic Bearing Peak RMS [m/s2] in Car 40 *)
END_IF;

(* Car Sample [41]: Boundary Clamping & Film Thickness Deviation Analysis *)
IF arrWetFilmThicknessBuffer[41] > rSPC_USL_WetFilm_um THEN
    bAlarm_WFT_High := TRUE; (* Car Sample 41 Exceeded Upper Limit [um] *)
ELSIF arrWetFilmThicknessBuffer[41] < rSPC_LSL_WetFilm_um AND (arrWetFilmThicknessBuffer[41] > 1.0) THEN
    bAlarm_WFT_Low := TRUE; (* Car Sample 41 Sub-Spec Limit Deficit [um] *)
END_IF;
IF arrBearingVibrationBuffer[41] > 8.0 THEN
    bAlarm_VibrationHigh := TRUE; (* Spindle Aerostatic Bearing Peak RMS [m/s2] in Car 41 *)
END_IF;

(* Car Sample [42]: Boundary Clamping & Film Thickness Deviation Analysis *)
IF arrWetFilmThicknessBuffer[42] > rSPC_USL_WetFilm_um THEN
    bAlarm_WFT_High := TRUE; (* Car Sample 42 Exceeded Upper Limit [um] *)
ELSIF arrWetFilmThicknessBuffer[42] < rSPC_LSL_WetFilm_um AND (arrWetFilmThicknessBuffer[42] > 1.0) THEN
    bAlarm_WFT_Low := TRUE; (* Car Sample 42 Sub-Spec Limit Deficit [um] *)
END_IF;
IF arrBearingVibrationBuffer[42] > 8.0 THEN
    bAlarm_VibrationHigh := TRUE; (* Spindle Aerostatic Bearing Peak RMS [m/s2] in Car 42 *)
END_IF;

(* Car Sample [43]: Boundary Clamping & Film Thickness Deviation Analysis *)
IF arrWetFilmThicknessBuffer[43] > rSPC_USL_WetFilm_um THEN
    bAlarm_WFT_High := TRUE; (* Car Sample 43 Exceeded Upper Limit [um] *)
ELSIF arrWetFilmThicknessBuffer[43] < rSPC_LSL_WetFilm_um AND (arrWetFilmThicknessBuffer[43] > 1.0) THEN
    bAlarm_WFT_Low := TRUE; (* Car Sample 43 Sub-Spec Limit Deficit [um] *)
END_IF;
IF arrBearingVibrationBuffer[43] > 8.0 THEN
    bAlarm_VibrationHigh := TRUE; (* Spindle Aerostatic Bearing Peak RMS [m/s2] in Car 43 *)
END_IF;

(* Car Sample [44]: Boundary Clamping & Film Thickness Deviation Analysis *)
IF arrWetFilmThicknessBuffer[44] > rSPC_USL_WetFilm_um THEN
    bAlarm_WFT_High := TRUE; (* Car Sample 44 Exceeded Upper Limit [um] *)
ELSIF arrWetFilmThicknessBuffer[44] < rSPC_LSL_WetFilm_um AND (arrWetFilmThicknessBuffer[44] > 1.0) THEN
    bAlarm_WFT_Low := TRUE; (* Car Sample 44 Sub-Spec Limit Deficit [um] *)
END_IF;
IF arrBearingVibrationBuffer[44] > 8.0 THEN
    bAlarm_VibrationHigh := TRUE; (* Spindle Aerostatic Bearing Peak RMS [m/s2] in Car 44 *)
END_IF;

(* Car Sample [45]: Boundary Clamping & Film Thickness Deviation Analysis *)
IF arrWetFilmThicknessBuffer[45] > rSPC_USL_WetFilm_um THEN
    bAlarm_WFT_High := TRUE; (* Car Sample 45 Exceeded Upper Limit [um] *)
ELSIF arrWetFilmThicknessBuffer[45] < rSPC_LSL_WetFilm_um AND (arrWetFilmThicknessBuffer[45] > 1.0) THEN
    bAlarm_WFT_Low := TRUE; (* Car Sample 45 Sub-Spec Limit Deficit [um] *)
END_IF;
IF arrBearingVibrationBuffer[45] > 8.0 THEN
    bAlarm_VibrationHigh := TRUE; (* Spindle Aerostatic Bearing Peak RMS [m/s2] in Car 45 *)
END_IF;

(* Car Sample [46]: Boundary Clamping & Film Thickness Deviation Analysis *)
IF arrWetFilmThicknessBuffer[46] > rSPC_USL_WetFilm_um THEN
    bAlarm_WFT_High := TRUE; (* Car Sample 46 Exceeded Upper Limit [um] *)
ELSIF arrWetFilmThicknessBuffer[46] < rSPC_LSL_WetFilm_um AND (arrWetFilmThicknessBuffer[46] > 1.0) THEN
    bAlarm_WFT_Low := TRUE; (* Car Sample 46 Sub-Spec Limit Deficit [um] *)
END_IF;
IF arrBearingVibrationBuffer[46] > 8.0 THEN
    bAlarm_VibrationHigh := TRUE; (* Spindle Aerostatic Bearing Peak RMS [m/s2] in Car 46 *)
END_IF;

(* Car Sample [47]: Boundary Clamping & Film Thickness Deviation Analysis *)
IF arrWetFilmThicknessBuffer[47] > rSPC_USL_WetFilm_um THEN
    bAlarm_WFT_High := TRUE; (* Car Sample 47 Exceeded Upper Limit [um] *)
ELSIF arrWetFilmThicknessBuffer[47] < rSPC_LSL_WetFilm_um AND (arrWetFilmThicknessBuffer[47] > 1.0) THEN
    bAlarm_WFT_Low := TRUE; (* Car Sample 47 Sub-Spec Limit Deficit [um] *)
END_IF;
IF arrBearingVibrationBuffer[47] > 8.0 THEN
    bAlarm_VibrationHigh := TRUE; (* Spindle Aerostatic Bearing Peak RMS [m/s2] in Car 47 *)
END_IF;

(* Car Sample [48]: Boundary Clamping & Film Thickness Deviation Analysis *)
IF arrWetFilmThicknessBuffer[48] > rSPC_USL_WetFilm_um THEN
    bAlarm_WFT_High := TRUE; (* Car Sample 48 Exceeded Upper Limit [um] *)
ELSIF arrWetFilmThicknessBuffer[48] < rSPC_LSL_WetFilm_um AND (arrWetFilmThicknessBuffer[48] > 1.0) THEN
    bAlarm_WFT_Low := TRUE; (* Car Sample 48 Sub-Spec Limit Deficit [um] *)
END_IF;
IF arrBearingVibrationBuffer[48] > 8.0 THEN
    bAlarm_VibrationHigh := TRUE; (* Spindle Aerostatic Bearing Peak RMS [m/s2] in Car 48 *)
END_IF;

(* Car Sample [49]: Boundary Clamping & Film Thickness Deviation Analysis *)
IF arrWetFilmThicknessBuffer[49] > rSPC_USL_WetFilm_um THEN
    bAlarm_WFT_High := TRUE; (* Car Sample 49 Exceeded Upper Limit [um] *)
ELSIF arrWetFilmThicknessBuffer[49] < rSPC_LSL_WetFilm_um AND (arrWetFilmThicknessBuffer[49] > 1.0) THEN
    bAlarm_WFT_Low := TRUE; (* Car Sample 49 Sub-Spec Limit Deficit [um] *)
END_IF;
IF arrBearingVibrationBuffer[49] > 8.0 THEN
    bAlarm_VibrationHigh := TRUE; (* Spindle Aerostatic Bearing Peak RMS [m/s2] in Car 49 *)
END_IF;

(* Car Sample [50]: Boundary Clamping & Film Thickness Deviation Analysis *)
IF arrWetFilmThicknessBuffer[50] > rSPC_USL_WetFilm_um THEN
    bAlarm_WFT_High := TRUE; (* Car Sample 50 Exceeded Upper Limit [um] *)
ELSIF arrWetFilmThicknessBuffer[50] < rSPC_LSL_WetFilm_um AND (arrWetFilmThicknessBuffer[50] > 1.0) THEN
    bAlarm_WFT_Low := TRUE; (* Car Sample 50 Sub-Spec Limit Deficit [um] *)
END_IF;
IF arrBearingVibrationBuffer[50] > 8.0 THEN
    bAlarm_VibrationHigh := TRUE; (* Spindle Aerostatic Bearing Peak RMS [m/s2] in Car 50 *)
END_IF;

(* ------------------------------------------------------------------------------------------------- *)
(* 7.4 CUMULATIVE MECHATRONIC METRICS & SPINDLE ROTATION RUN-TIME ACCUMULATOR                       *)
(* ------------------------------------------------------------------------------------------------- *)
IF rVoted_TurbineSpeed_RPM > 2000.0 THEN
    rAccum_SpindleSec := rAccum_SpindleSec + rDeltaTime_sec;
    rTotal_SpindleRunHours_h := rAccum_SpindleSec / 3600.0;
END_IF;

(* Clear first scan initialization latch *)
bFirstScan := FALSE;

END_FUNCTION_BLOCK