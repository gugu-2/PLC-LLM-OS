# -*- coding: utf-8 -*-
"""
Full Generator for FB_Packaging_LiquidMonoblock_RotaryFillAndSeal
Industrial High-Speed Rotary Multi-Head Spindle Liquid Fill-and-Seal Monoblock (36,000 bph)
"""
import json
import uuid
import re
import os
import sys

def get_header():
    return """(*
========================================================================================================================
LUMINA CYBER-PHYSICAL AUTOMATION ENGINE - SYNTHETIC DATASET ARCHITECT (V7 MAX-PERSONA)
PRINCIPAL AUTOMATION FELLOW & CYBER-PHYSICAL SYSTEMS CHAIR (75+ YEARS INDUSTRIAL BENCHMARK)
DOMAINS OF REPUTE: HIGH-SPEED PACKAGING, ROTARY FILLING & MONOBLOCK ASEPTIC SEALING SYSTEMS
========================================================================================================================
SYSTEM SPECIFICATION:
  - Commercial Application: High-Speed Rotary Multi-Head Spindle Liquid Fill-and-Seal Monoblock (36,000 bph / 10 Hz)
  - Continuous Rotary Turret Configuration:
    * Filling Carousel: 60 identical hygienic electro-pneumatic dosing valve stations mounted on a 2,400 mm PCD turret.
    * Capping Carousel: 18 independent high-precision AC brushless servo capping spindles on a 960 mm PCD turret.
    * Pitch Kinematics: 36,000 containers/hour equates to exactly 10.0 containers/second (100.0 ms pocket pitch interval).
    * Carousel Linear Pitch: Turret rotational velocity = 10.0 RPM (60.0 deg/s angular pitch rate).
  - Advanced Measuring & Actuation Physics:
    * Manifold Header: Pressurized liquid distribution ring with 2oo3 Triple Modular Redundancy (TMR) piezoelectric
      pressure sensors (PT-101, PT-102, PT-103) maintaining laminar liquid hydraulic head between 2.80 and 3.40 [bar].
    * Dynamic Coriolis Mass Flow Metering: Real-time dual-tube Coriolis vibrating mass flow meters measuring fluid true
      mass rate [g/s], fluid density [kg/m3], and fluid temperature [deg C] independent of fluid rheology, viscosity,
      temperature gradients, or entrapped micro-gas bubbles.
    * Electro-Pneumatic Coarse/Fine Dosing Valve: Two-stage hygienic proportional seat valve with dynamic valve closure
      overshoot anticipation compensating for hydraulic momentum column and solenoid latency (tau_valve = 8.5 ms).
    * Anti-Drip & Foam Snift Solenoid: High-speed vacuum de-aeration pulse at fill termination suppressing headspace
      aeration, liquid splash, and bottleneck exterior wetting.
    * Multi-Axis Electronic Camming (Virtual Line Shaft): Infeed spacing scroll, infeed starwheel, main filler turret,
      intermediate transfer starwheel, capping turret, and discharge starwheel synchronized via 5th-order polynomial cams.
    * Servo Capping Head Kinematics: Multi-stage application cycle incorporating reverse search thread orientation,
      fast rundown speed, continuous dynamic torque ramping, dynamic slip clutch monitoring, and torque-angle window
      acceptance criteria for seal integrity verification (anti-strip and loose-cap detection).
    * In-Line Downstream High-Speed Machine Vision: 360-degree multi-camera optical inspection checking cap height [mm],
      cap skew tilt angle [deg], tamper-evident bridge fracture, and defective container discharge diversion.
  - Cyber-Physical Mathematical Architecture:
    * Phase 0: Deterministic initialization of 4x4 discrete state-space matrices (A, B, C, D) and MPC quadratic cost
      weighting matrices (Q, R, P) with zero memory allocations during execution.
    * Phase 1: 2oo3 Triple Modular Redundant (TMR) voting logic on filling manifold pressure with persistent discrepancy
      accumulation timers, bumpless single-channel failover, and dual-channel fail-safe trip.
    * Phase 2: Savitzky-Golay 5-point moving polynomial filtering for Coriolis noise filtering and 1st-derivative fluid
      acceleration tracking to prevent container frothing and slosh spills.
    * Phase 3: First-principles 4x4 discrete state-space propagation: x[k+1] = A*x[k] + B*u[k], y[k] = C*x[k] + D*u[k]
      governing turret synchronization error, mass fill deviation, capping torque response, and infeed pitch error.
    * Phase 4: Receding-horizon Model Predictive Control (MPC) optimization utilizing Projected Gradient Descent (PGD)
      with physical actuator saturation clamps and rate-of-change slew limiters.
    * Phase 5: PackML (ISA-TR88.00.02) compliant 12-stage deterministic finite state machine coordinating initialization,
      homing, pitch synchronization, tare zeroing, fast mass dosing, dribble cutoff, snift venting, chuck engagement,
      torque tightening, vision inspection, reject diverter pulsing, and automated CIP sanitization.
    * Phase 6: ISA-18.2 multi-tiered alarm matrix (HH, H, L, LL) with deadband hysteresis and 32-bit telemetry status words.
========================================================================================================================
*)"""

def get_var_input():
    return """VAR_INPUT
    (* Master Automation Supervisory Permissives & Controls *)
    bMasterRunPermissive              : BOOL := FALSE;    (* Global Monoblock Line Master Run Permissive [BOOL] *)
    bEmergencyStopCircuit_NC          : BOOL := TRUE;     (* Dual-Channel Safety E-Stop Circuit Normally Closed [BOOL] *)
    bSafetyGuardsClosed_NC            : BOOL := TRUE;     (* Interlocked Safety Enclosure Doors Closed Circuit [BOOL] *)
    bResetFaultLatches                : BOOL := FALSE;    (* Operator Unified Fault Reset Pushbutton Command [BOOL] *)
    
    (* Container Infeed Photometric Telemetry *)
    bInfeedBottlePresent_PE01         : BOOL := FALSE;    (* Primary Optical Infeed Container Presence Sensor [BOOL] *)
    bInfeedBottlePresent_PE02         : BOOL := FALSE;    (* Secondary Optical Infeed Container Presence Sensor [BOOL] *)
    bBottleAtFillStation              : BOOL := FALSE;    (* Proximity Sensor: Container Positioned in Fill Pocket [BOOL] *)
    bBottleAtCapperStation            : BOOL := FALSE;    (* Proximity Sensor: Container Positioned Under Capping Chuck [BOOL] *)
    rInfeedConveyorVelocity           : REAL := 0.0;      (* Infeed Slat Table Conveyor Linear Velocity [m/s] *)
    
    (* Rotary Turret Kinematic Encoders & Virtual Master *)
    rRotaryCarouselSpeedActual        : REAL := 0.0;      (* Filler Carousel Turret Main Speed Resolver [rpm] *)
    rRotaryCarouselAngleActual        : REAL := 0.0;      (* Filler Turret Master Absolute Angular Resolver [deg] *)
    rCapperTurretAngleActual          : REAL := 0.0;      (* Capper Turret Master Absolute Angular Resolver [deg] *)
    
    (* 2oo3 Triple Modular Redundancy (TMR) Liquid Header Pressure Sensors *)
    rLiquidHeaderPress_PT01           : REAL := 3.20;     (* Liquid Manifold Pressure Transmitter Channel 1 [bar] *)
    rLiquidHeaderPress_PT02           : REAL := 3.20;     (* Liquid Manifold Pressure Transmitter Channel 2 [bar] *)
    rLiquidHeaderPress_PT03           : REAL := 3.20;     (* Liquid Manifold Pressure Transmitter Channel 3 [bar] *)
    
    (* Coriolis Dynamic Mass Flow Metering & Fluid Properties *)
    rLiquidProductTemp                : REAL := 18.5;     (* Liquid Bulk Fluid Temperature [deg C] *)
    rLiquidProductDensity             : REAL := 1028.0;   (* Dynamic Fluid Density from Coriolis Resonator [kg/m3] *)
    rCoriolisMeasuredMassFlow         : REAL := 0.0;      (* Active Dosing Valve Instantaneous Mass Flow Rate [g/s] *)
    rTargetBottleFillMass             : REAL := 500.0;    (* Target Net Container Product Dosing Mass [g] *)
    rFastFillFlowRateSetpoint         : REAL := 280.0;    (* High-Speed Coarse Filling Flow Rate Target [g/s] *)
    rTrickleFlowRateSetpoint          : REAL := 42.0;     (* Fine Cutoff Dribble Filling Flow Rate Target [g/s] *)
    
    (* Rotary Servo Capping Head Dynamic Telemetry *)
    rCappingSpindleTorqueActual       : REAL := 0.0;      (* Capping Chuck Instantaneous Dynamic Reaction Torque [Nm] *)
    rCappingSpindleAngleActual        : REAL := 0.0;      (* Active Capping Spindle Accumulated Rotation Angle [deg] *)
    rCappingSpindleZAxisPos           : REAL := 0.0;      (* Capping Chuck Vertical Axial Stroke Position [mm] *)
    rCappingTargetTorqueSetpoint      : REAL := 2.85;     (* Prescribed Cap Application Sealing Torque Setpoint [Nm] *)
    rCappingTorqueHighTripLimit       : REAL := 3.50;     (* Stripped Thread / Over-Torque Rejection Limit [Nm] *)
    rCappingTorqueLowTripLimit        : REAL := 2.20;     (* Loose Seal / Under-Torque Rejection Limit [Nm] *)
    
    (* Downstream High-Speed Machine Vision Quality Sensors *)
    rVisionCapSkewAngleActual         : REAL := 0.0;      (* Optical Inspection Measured Cap Skew/Tilt Angle [deg] *)
    rVisionCapHeightActual            : REAL := 0.0;      (* Laser Triangulation Measured Cap Vertical Height [mm] *)
    
    (* Cleaning-In-Place / Sterilization-In-Place Requests *)
    bCIP_ModeRequested                : BOOL := FALSE;    (* Automated CIP/SIP Loop Execution Request [BOOL] *)
    rCycleTimeDelta_s                 : REAL := 0.002;    (* Discrete Real-Time Task Execution Scan Interval [s] *)
END_VAR"""

def get_var_output():
    return """VAR_OUTPUT
    (* Monoblock Master Operational Status *)
    bMonoblockReady                   : BOOL := FALSE;    (* Monoblock Line Ready for Automatic Operation [BOOL] *)
    bMonoblockRunning                 : BOOL := FALSE;    (* Monoblock in Continuous Automatic Execution [BOOL] *)
    bMonoblockFaulted                 : BOOL := FALSE;    (* Monoblock Tripped on Safety Interlock or Critical Fault [BOOL] *)
    nPackMLCurrentState               : INT := 0;         (* PackML Deterministic Active State Enumeration [INT] *)
    
    (* Rotary Synchronization & Motion Commands *)
    rInfeedScrollVelocityDemand       : REAL := 0.0;      (* Infeed Spacing Timing Screw Servo Speed Command [rpm] *)
    rCarouselServoTorqueDemand        : REAL := 0.0;      (* Main Carousel Direct-Drive Servo Motor Torque Feedforward [Nm] *)
    rCarouselServoVelocityDemand      : REAL := 0.0;      (* Main Carousel Direct-Drive Servo Motor Velocity Command [rpm] *)
    
    (* Dosing & Fluid Dispensing Actuation Commands *)
    rDosingValvePositionCommand       : REAL := 0.0;      (* Proportional Electro-Pneumatic Dosing Valve Stroke [%] *)
    bFastFillValveOpen                : BOOL := FALSE;    (* High-Flow Coarse Filling Digital Pilot Solenoid [BOOL] *)
    bTrickleFillValveOpen             : BOOL := FALSE;    (* Low-Flow Fine Dribble Filling Digital Pilot Solenoid [BOOL] *)
    bSniftVentValveOpen               : BOOL := FALSE;    (* Headspace De-Aeration Anti-Drip Vacuum Snift Solenoid [BOOL] *)
    
    (* Capping Spindle Multi-Axis Servo Commands *)
    rCappingSpindleTorqueDemand       : REAL := 0.0;      (* Capping Spindle Servo Drive Dynamic Torque Setpoint [Nm] *)
    rCappingSpindleSpeedDemand        : REAL := 0.0;      (* Capping Spindle Servo Drive Rotational Velocity Command [rpm] *)
    bCappingChuckGripEngage           : BOOL := FALSE;    (* Capping Chuck Pneumatic Collet Gripper Solenoid [BOOL] *)
    
    (* Downstream Discharge & Rejection Actuators *)
    bDischargeDivertRejectPulse       : BOOL := FALSE;    (* Pneumatic High-Speed Container Reject Blow-Off Diverter [BOOL] *)
    
    (* Process Telemetry & Validated Analytical States *)
    rVotedHeaderPressure              : REAL := 0.0;      (* 2oo3 TMR Arbitrated Manifold Supply Pressure [bar] *)
    rAccumulatedFillMass              : REAL := 0.0;      (* Numerically Integrated Real-Time Container Net Mass [g] *)
    rCurrentCycleFillTime             : REAL := 0.0;      (* Active Liquid Dispensing Elapsed Duration [ms] *)
    
    (* Bit-Packed 32-Bit Industrial Diagnostic Words *)
    dwSystemDiagnosticWord            : DWORD := 16#00000000; (* 32-Bit Packed Monoblock System Diagnostic Status [DWORD] *)
    dwAlarmStatusWord_ISA18_2         : DWORD := 16#00000000; (* 32-Bit Packed ISA-18.2 Process Alarm Status Word [DWORD] *)
    dwMotionCamDiagnosticWord         : DWORD := 16#00000000; (* 32-Bit Packed Multi-Axis Cam Synchronization Status [DWORD] *)
END_VAR"""

print("Header, Input, Output defined.")

def get_var():
    return """VAR
    (* ============================================================================================================ *)
    (* INTERNAL CYBER-PHYSICAL STATE-SPACE & MPC OPTIMIZATION MATRICES (4x4 SYSTEM ARCHITECTURE)                   *)
    (* ============================================================================================================ *)
    (* State Vector: x = [e_theta (turret sync error [deg]),                                                       *)
    (*                    e_mass  (Coriolis net fill error [g]),                                                    *)
    (*                    e_torq  (capping spindle torque error [Nm]),                                              *)
    (*                    e_pitch (infeed timing screw pitch position error [mm])]                                  *)
    (* Control Vector: u = [u_turret (main carousel torque feedforward [Nm]),                                       *)
    (*                      u_valve  (proportional dosing valve stroke [%]),                                        *)
    (*                      u_capper (capping spindle current torque setpoint [Nm]),                                 *)
    (*                      u_scroll (infeed spacing screw servo velocity correction [rpm])]                        *)
    
    aA : ARRAY[0..3, 0..3] OF REAL; (* Discrete State Transition Matrix A (4x4) *)
    aB : ARRAY[0..3, 0..3] OF REAL; (* Control Input Coupling Matrix B (4x4) *)
    aC : ARRAY[0..3, 0..3] OF REAL; (* State Output Observation Matrix C (4x4) *)
    aD : ARRAY[0..3, 0..3] OF REAL; (* Direct Transmission Feedforward Matrix D (4x4) *)
    
    (* Receding-Horizon Model Predictive Control (MPC) Weighting Matrices *)
    aQ : ARRAY[0..3, 0..3] OF REAL; (* State Deviation Tracking Cost Matrix Q (4x4) *)
    aR : ARRAY[0..3, 0..3] OF REAL; (* Actuator Effort Energy Penalty Matrix R (4x4) *)
    aP : ARRAY[0..3, 0..3] OF REAL; (* Terminal Cost Riccati Bound Matrix P (4x4) *)
    
    (* State-Space Dynamic Vectors *)
    aState_x             : ARRAY[0..3] OF REAL; (* Current State Vector x[k] *)
    aState_x_next        : ARRAY[0..3] OF REAL; (* Propagated State Vector x[k+1] *)
    aState_x_ref         : ARRAY[0..3] OF REAL; (* Reference Setpoint Trajectory x_ref[k] *)
    aStateError          : ARRAY[0..3] OF REAL; (* State Tracking Error e[k] = x[k] - x_ref[k] *)
    aControl_u           : ARRAY[0..3] OF REAL; (* Active Control Vector u[k] *)
    aControl_u_prev      : ARRAY[0..3] OF REAL; (* Previous Control Vector u[k-1] for Slew Limiting *)
    aControl_u_trial     : ARRAY[0..3] OF REAL; (* Unconstrained Trial Actuator Vector in PGD *)
    aControl_u_clamped   : ARRAY[0..3] OF REAL; (* Rate-and-Box Clamped Actuator Vector *)
    aOutput_y            : ARRAY[0..3] OF REAL; (* Process Observable Output Vector y[k] *)
    aGrad_u              : ARRAY[0..3] OF REAL; (* Quadratic Cost Gradient Vector grad_J_u (4x1) *)
    
    (* Actuation Saturation and Slew Limits *)
    aU_min               : ARRAY[0..3] OF REAL; (* Lower Physical Actuation Boundaries *)
    aU_max               : ARRAY[0..3] OF REAL; (* Upper Physical Actuation Boundaries *)
    aDeltaU_max          : ARRAY[0..3] OF REAL; (* Maximum Allowable Dynamic Slew Rate per Cycle *)
    rMPC_StepSizeAlpha   : REAL := 0.0125;      (* Projected Gradient Descent Learning Rate Step Size *)
    rMPC_CalculatedCost  : REAL := 0.0;         (* Instantaneous Quadratic Objective Value J *)
    
    (* ============================================================================================================ *)
    (* 2oo3 TRIPLE MODULAR REDUNDANCY (TMR) DISCREPANCY & HEALTH MONITORING                                         *)
    (* ============================================================================================================ *)
    rDiff_P1_P2          : REAL := 0.0;         (* Absolute Deviation Between PT-101 and PT-102 [bar] *)
    rDiff_P2_P3          : REAL := 0.0;         (* Absolute Deviation Between PT-102 and PT-103 [bar] *)
    rDiff_P3_P1          : REAL := 0.0;         (* Absolute Deviation Between PT-103 and PT-101 [bar] *)
    rTimer_Discrep_12_ms : REAL := 0.0;         (* Discrepancy Persistence Integrator PT1-PT2 [ms] *)
    rTimer_Discrep_23_ms : REAL := 0.0;         (* Discrepancy Persistence Integrator PT2-PT3 [ms] *)
    rTimer_Discrep_31_ms : REAL := 0.0;         (* Discrepancy Persistence Integrator PT3-PT1 [ms] *)
    bPT01_Healthy        : BOOL := TRUE;        (* Pressure Sensor PT-101 Channel Integrity Flag [BOOL] *)
    bPT02_Healthy        : BOOL := TRUE;        (* Pressure Sensor PT-102 Channel Integrity Flag [BOOL] *)
    bPT03_Healthy        : BOOL := TRUE;        (* Pressure Sensor PT-103 Channel Integrity Flag [BOOL] *)
    bTMR_SingleDegraded  : BOOL := FALSE;       (* TMR Operating in 1oo2 Degraded Single Failure Mode [BOOL] *)
    bTMR_CriticalFailTrip: BOOL := FALSE;       (* TMR Operating in Dual-Channel Fail-Safe Lockout Trip [BOOL] *)
    rTMR_DiscrepancyLimit: REAL := 0.150;       (* Maximum Allowable Discrepancy Threshold [bar] *)
    rTMR_TripTimeout_ms  : REAL := 250.0;       (* Persistent Discrepancy Trip Delay Duration [ms] *)
    
    (* ============================================================================================================ *)
    (* SAVITZKY-GOLAY 5-POINT POLYNOMIAL SMOOTHING & NUMERICAL DIFFERENTIATION                                      *)
    (* ============================================================================================================ *)
    aTorqueHistoryBuffer : ARRAY[0..4] OF REAL; (* Rolling 5-Sample Buffer for Spindle Dynamic Reaction Torque [Nm] *)
    aFlowHistoryBuffer   : ARRAY[0..4] OF REAL; (* Rolling 5-Sample Buffer for Coriolis Raw Mass Flow Rate [g/s] *)
    rFilteredTorque_Nm   : REAL := 0.0;         (* Savitzky-Golay Filtered Smoothing Torque Output [Nm] *)
    rFilteredFlowRate_gs : REAL := 0.0;         (* Savitzky-Golay Filtered Smoothing Mass Flow Output [g/s] *)
    rTorqueDerivative_Nm_s: REAL := 0.0;        (* First-Derivative Rate-of-Change of Capping Reaction Torque [Nm/s] *)
    rFlowAcceleration_gs2: REAL := 0.0;         (* Second-Derivative Fluid Acceleration for Splash Suppression [g/s2] *)
    rPrevFilteredFlow_gs : REAL := 0.0;         (* Stored Prior Sample Filtered Flow for Acceleration Calculation [g/s] *)
    
    (* ============================================================================================================ *)
    (* CORIOLIS MASS INTEGRATION, TARE CALIBRATION & ANTICIPATED CUTOFF COMPENSATION                               *)
    (* ============================================================================================================ *)
    rTareMassOffset_g    : REAL := 0.0;         (* Dynamic Zero-Offset Calibrated Prior to Dosing Opening [g] *)
    rRawIntegratedMass_g : REAL := 0.0;         (* Trapezoidal Numerically Integrated Dosed Fluid Mass [g] *)
    rPreviousRawFlow_gs  : REAL := 0.0;         (* Stored Previous Sample Flow Rate for Trapezoidal Quadrature [g/s] *)
    rValveClosingDelay_s : REAL := 0.0085;      (* Characteristic Electro-Pneumatic Dosing Seat Closing Latency [s] *)
    rAnticipatedCutoffMass_g : REAL := 0.0;     (* Dynamically Computed Mass Setpoint Cutoff Threshold [g] *)
    rCoarseToFineSwitchMass_g : REAL := 0.0;    (* Dosing Threshold Switching from High-Flow to Low-Flow [g] *)
    rSniftPulseTimer_ms  : REAL := 0.0;         (* Elapsed Duration of Headspace De-Aeration Pulse [ms] *)
    
    (* ============================================================================================================ *)
    (* CAPPING HEAD ELECTRONIC CAM & DYNAMIC TORQUE PROFILING                                                       *)
    (* ============================================================================================================ *)
    rCapperPhaseAngle_deg: REAL := 0.0;         (* Capping Turret Synchronized Sector Electronic Cam Phase [deg] *)
    rChuckTargetZPos_mm  : REAL := 0.0;         (* 5th-Order Polynomial Computed Chuck Vertical Position Demand [mm] *)
    rCappingRundownAngle_deg : REAL := 0.0;     (* Accumulated Spindle Rotation Since Thread Catch [deg] *)
    rThreadCatchTorquePeak_Nm : REAL := 0.0;    (* Initial Dynamic Friction Spike Detected at Thread Engagement [Nm] *)
    bThreadEngagedSuccess: BOOL := FALSE;       (* Thread Catch Confirmation Flag [BOOL] *)
    bTorqueRampComplete  : BOOL := FALSE;       (* Final Application Torque Verified within Tolerance Window [BOOL] *)
    bCapStripDetected    : BOOL := FALSE;       (* Stripped Screw Cap Plastic Thread Failure Latched [BOOL] *)
    bLooseCapDetected    : BOOL := FALSE;       (* Insufficient Final Application Sealing Torque Latched [BOOL] *)
    
    (* ============================================================================================================ *)
    (* DETERMINISTIC PACKML FINITE STATE MACHINE REPERTOIRE                                                         *)
    (* ============================================================================================================ *)
    nFSM_PreviousState   : INT := 0;            (* Diagnostic Previous State Memory Index [INT] *)
    rStateTimer_ms       : REAL := 0.0;         (* High-Resolution Elapsed Dwell Time in Current State [ms] *)
    bStateFirstScanPulse : BOOL := TRUE;        (* One-Shot Transition Strobe on Entering New State [BOOL] *)
    bHomingComplete      : BOOL := FALSE;       (* Master Multi-Axis Homing Sequence Completed [BOOL] *)
    bBottleInfeedIndexed : BOOL := FALSE;       (* Container Successfully Pitch-Synchronized into Carousel Pocket [BOOL] *)
    bFillCycleComplete   : BOOL := FALSE;       (* Active Liquid Dosing Cycle Terminated and Snifted [BOOL] *)
    bCappingCycleComplete: BOOL := FALSE;       (* Active Spindle Capping Sealing Cycle Terminated [BOOL] *)
    bVisionQualityPassed : BOOL := FALSE;       (* Container Quality Validated by Downstream Vision System [BOOL] *)
    
    (* ============================================================================================================ *)
    (* ISA-18.2 MULTI-TIER ALARMS, DEADBANDS & ESCALATION REGISTERS                                                 *)
    (* ============================================================================================================ *)
    (* Header Pressure Alarms (Deadband = 0.10 bar) *)
    bAlarm_HeaderPress_HH: BOOL := FALSE;       (* High-High Pressure Emergency Trip (P > 4.20 bar) [BOOL] *)
    bAlarm_HeaderPress_H : BOOL := FALSE;       (* High Pressure Warning Advisory (P > 3.65 bar) [BOOL] *)
    bAlarm_HeaderPress_L : BOOL := FALSE;       (* Low Pressure Warning Advisory (P < 2.50 bar) [BOOL] *)
    bAlarm_HeaderPress_LL: BOOL := FALSE;       (* Low-Low Pressure Emergency Trip (P < 1.80 bar) [BOOL] *)
    rDeadband_Press_bar  : REAL := 0.100;       (* Pressure Switch Hysteresis Deadband [bar] *)
    
    (* Net Dosed Bottle Mass Alarms (Deadband = 0.50 g) *)
    bAlarm_FillMass_HH   : BOOL := FALSE;       (* High-High Overfill Container Rejection (Mass > +4.5 g) [BOOL] *)
    bAlarm_FillMass_H    : BOOL := FALSE;       (* High Overfill Warning Advisory (Mass > +2.0 g) [BOOL] *)
    bAlarm_FillMass_L    : BOOL := FALSE;       (* Low Underfill Warning Advisory (Mass < -2.0 g) [BOOL] *)
    bAlarm_FillMass_LL   : BOOL := FALSE;       (* Low-Low Underfill Container Rejection (Mass < -4.5 g) [BOOL] *)
    rDeadband_Mass_g     : REAL := 0.500;       (* Mass Switch Hysteresis Deadband [g] *)
    
    (* Capping Application Torque Alarms (Deadband = 0.050 Nm) *)
    bAlarm_CappingTorq_HH: BOOL := FALSE;       (* High-High Stripped Thread Rejection (Torque > 3.50 Nm) [BOOL] *)
    bAlarm_CappingTorq_H : BOOL := FALSE;       (* High Torque Warning Advisory (Torque > 3.20 Nm) [BOOL] *)
    bAlarm_CappingTorq_L : BOOL := FALSE;       (* Low Torque Warning Advisory (Torque < 2.50 Nm) [BOOL] *)
    bAlarm_CappingTorq_LL: BOOL := FALSE;       (* Loose Cap Rejection Under-Torque (Torque < 2.20 Nm) [BOOL] *)
    rDeadband_Torque_Nm  : REAL := 0.050;       (* Torque Switch Hysteresis Deadband [Nm] *)
    
    (* Product Fluid Temperature Alarms (Deadband = 0.50 deg C) *)
    bAlarm_ProductTemp_HH: BOOL := FALSE;       (* Product Over-Temperature Critical Trip (T > 28.0 deg C) [BOOL] *)
    bAlarm_ProductTemp_H : BOOL := FALSE;       (* Product Temperature High Warning Advisory (T > 24.0 deg C) [BOOL] *)
    rDeadband_Temp_degC  : REAL := 0.500;       (* Temperature Switch Hysteresis Deadband [deg C] *)
    
    (* Vision Quality Rejection Alarms *)
    bAlarm_VisionSkew_H  : BOOL := FALSE;       (* Vision Cap Cocked / Skew Angle Exceeded (Tilt > 2.50 deg) [BOOL] *)
    bAlarm_VisionHeight_HH: BOOL := FALSE;      (* Vision Cap High / Incomplete Seating (Delta Z > 1.80 mm) [BOOL] *)
    
    (* ============================================================================================================ *)
    (* DETERMINISTIC SYSTEM INITIALIZATION & DIAGNOSTIC INTERMEDIATES                                               *)
    (* ============================================================================================================ *)
    bSystemInitialized   : BOOL := FALSE;       (* Cold-Start Power-On Matrix Initialization Latch [BOOL] *)
    rScanDeltaSec        : REAL := 0.002;       (* Sanitized Floating-Point Task Execution Interval [s] *)
    rTempCalc1           : REAL := 0.0;         (* Generic Floating-Point Scratch Register 1 *)
    rTempCalc2           : REAL := 0.0;         (* Generic Floating-Point Scratch Register 2 *)
    rTempCalc3           : REAL := 0.0;         (* Generic Floating-Point Scratch Register 3 *)
    rTempGrad            : REAL := 0.0;         (* Gradient Calculation Intermediate Register *)
    iLoopIndex           : INT := 0;            (* Iterative Index Traverser *)
    iSubIndex            : INT := 0;            (* Secondary Matrix Index Traverser *)
END_VAR"""

def get_preamble_and_phase0():
    return """
(* Convert Task Scan Interval to Floating-Point Real Seconds *)
IF rCycleTimeDelta_s > 0.0001 THEN
    rScanDeltaSec := rCycleTimeDelta_s;
ELSE
    rScanDeltaSec := 0.002; (* Default 2.0 ms High-Speed Deterministic Task Interval *)
END_IF;

(* Master Safety and Functional Run Interlocks *)
IF (NOT bMasterRunPermissive) OR (NOT bEmergencyStopCircuit_NC) OR (NOT bSafetyGuardsClosed_NC) THEN
    bMonoblockReady             := FALSE;
    bMonoblockRunning           := FALSE;
    bMonoblockFaulted           := (NOT bEmergencyStopCircuit_NC) OR (NOT bSafetyGuardsClosed_NC);
    nPackMLCurrentState         := 0; (* STATE_PACKML_STOPPED_STANDBY *)
    rInfeedScrollVelocityDemand := 0.0;
    rCarouselServoTorqueDemand  := 0.0;
    rCarouselServoVelocityDemand:= 0.0;
    rDosingValvePositionCommand := 0.0;
    bFastFillValveOpen          := FALSE;
    bTrickleFillValveOpen       := FALSE;
    bSniftVentValveOpen         := FALSE;
    rCappingSpindleTorqueDemand := 0.0;
    rCappingSpindleSpeedDemand  := 0.0;
    bCappingChuckGripEngage     := FALSE;
    bDischargeDivertRejectPulse := FALSE;
    dwSystemDiagnosticWord      := 16#00000001; (* Tripped on Safety Interlock *)
    RETURN;
END_IF;

(* ============================================================================================================ *)
(* === PHASE 0: ONE-TIME DETERMINISTIC INITIALIZATION OF DISCRETE STATE-SPACE & MPC MATRICES                === *)
(* ============================================================================================================ *)
IF NOT bSystemInitialized THEN
    (* -------------------------------------------------------------------------------------------------------- *)
    (* Discrete State Transition Matrix A (4x4) Parameterization                                                *)
    (* States: x[0]=Theta_Turret_Err [deg], x[1]=Mass_Fill_Err [g], x[2]=Torque_Capper_Err [Nm], x[3]=Pitch_Err [mm] *)
    (* -------------------------------------------------------------------------------------------------------- *)
    aA[0,0] := 0.9820; (* Main Rotary Carousel Angular Inertia Dampening Pole *)
    aA[0,1] := 0.0000; (* Fluid Mass Decoupling from Turret Mechanical Cam *)
    aA[0,2] := 0.0015; (* Capping Head Reactive Dynamic Friction Drag on Carousel *)
    aA[0,3] := -0.0080; (* Infeed Timing Screw Lead-in Pitch Mismatch Coupling *)
    
    aA[1,0] := 0.0040; (* Centrifugal Coriolis Radial Acceleration Cross-Coupling *)
    aA[1,1] := 0.9350; (* Electro-Pneumatic Dosing Valve Hydrodynamic Column Damping *)
    aA[1,2] := 0.0000; (* Spindle Reaction Torque Decoupling from Dosing Fluid *)
    aA[1,3] := 0.0000; (* Infeed Container Pitch Decoupling from Dosing Cavity *)
    
    aA[2,0] := 0.0025; (* Turret Angular Velocity Harmonic Jitter into Spindle Torque *)
    aA[2,1] := 0.0000; (* Dosing Mass Decoupling from Capping Dynamics *)
    aA[2,2] := 0.8920; (* Capping Servo Closed-Loop Current / Torque Loop Bandwidth Decay *)
    aA[2,3] := 0.0000; (* Infeed Pitch Decoupling from Capping Station *)
    
    aA[3,0] := -0.0120; (* Turret Pitch Angular Error Feeding into Infeed Pocket Position *)
    aA[3,1] := 0.0000; (* Dosing Mass Decoupling *)
    aA[3,2] := 0.0000; (* Capper Torque Decoupling *)
    aA[3,3] := 0.9640; (* Infeed Spacing Scroll Conveyor Dynamic Position Tracking Pole *)
    
    (* -------------------------------------------------------------------------------------------------------- *)
    (* Control Input Coupling Matrix B (4x4) Parameterization                                                   *)
    (* Inputs: u[0]=Turret_Torque [Nm], u[1]=Valve_Stroke [%], u[2]=Spindle_Torque [Nm], u[3]=Scroll_Speed [rpm]  *)
    (* -------------------------------------------------------------------------------------------------------- *)
    aB[0,0] := 0.0450; (* Main Turret Direct-Drive Servo Motor Torque Input Gain [deg/Nm] *)
    aB[0,1] := 0.0000; (* Valve Stroke Decoupling *)
    aB[0,2] := -0.0010; (* Capper Torque Reactive Reaction into Turret *)
    aB[0,3] := 0.0035; (* Infeed Timing Screw Velocity Assist into Turret Pitch *)
    
    aB[1,0] := 0.0000; (* Turret Torque Decoupling from Mass Dosing *)
    aB[1,1] := 0.1250; (* Proportional Dosing Valve Opening Stroke to Mass Flow Gain [g/%] *)
    aB[1,2] := 0.0000; (* Capper Spindle Decoupling from Mass Dosing *)
    aB[1,3] := 0.0000; (* Scroll Speed Decoupling from Mass Dosing *)
    
    aB[2,0] := 0.0012; (* Turret Torque Perturbation into Spindle Reaction *)
    aB[2,1] := 0.0000; (* Valve Stroke Decoupling *)
    aB[2,2] := 0.2850; (* Capping Servo Current Demand to Dynamic Sealing Torque Gain [Nm/Nm] *)
    aB[2,3] := 0.0000; (* Scroll Speed Decoupling *)
    
    aB[3,0] := -0.0045; (* Turret Torque Feedforward Interaction with Infeed Pocket *)
    aB[3,1] := 0.0000; (* Valve Stroke Decoupling *)
    aB[3,2] := 0.0000; (* Capper Torque Decoupling *)
    aB[3,3] := 0.0780; (* Infeed Timing Screw Velocity Command to Linear Pitch Gain [mm/rpm] *)
    
    (* -------------------------------------------------------------------------------------------------------- *)
    (* State Output Observation Matrix C (4x4) Parameterization                                                *)
    (* -------------------------------------------------------------------------------------------------------- *)
    aC[0,0] := 1.0000; aC[0,1] := 0.0000; aC[0,2] := 0.0000; aC[0,3] := 0.0000;
    aC[1,0] := 0.0000; aC[1,1] := 1.0000; aC[1,2] := 0.0000; aC[1,3] := 0.0000;
    aC[2,0] := 0.0000; aC[2,1] := 0.0000; aC[2,2] := 1.0000; aC[2,3] := 0.0000;
    aC[3,0] := 0.0000; aC[3,1] := 0.0000; aC[3,2] := 0.0000; aC[3,3] := 1.0000;
    
    (* -------------------------------------------------------------------------------------------------------- *)
    (* Direct Transmission Feedforward Matrix D (4x4) Parameterization                                         *)
    (* -------------------------------------------------------------------------------------------------------- *)
    aD[0,0] := 0.0000; aD[0,1] := 0.0000; aD[0,2] := 0.0000; aD[0,3] := 0.0000;
    aD[1,0] := 0.0000; aD[1,1] := 0.0000; aD[1,2] := 0.0000; aD[1,3] := 0.0000;
    aD[2,0] := 0.0000; aD[2,1] := 0.0000; aD[2,2] := 0.0000; aD[2,3] := 0.0000;
    aD[3,0] := 0.0000; aD[3,1] := 0.0000; aD[3,2] := 0.0000; aD[3,3] := 0.0000;
    
    (* -------------------------------------------------------------------------------------------------------- *)
    (* Receding-Horizon MPC State Penalty Matrix Q (4x4) Parameterization                                      *)
    (* -------------------------------------------------------------------------------------------------------- *)
    aQ[0,0] := 140.0;  (* High Penalty on Turret Angular Jitter & Electronic Cam Tracking Error *)
    aQ[0,1] := 0.0;    aQ[0,2] := 0.0;    aQ[0,3] := 0.0;
    aQ[1,0] := 0.0;
    aQ[1,1] := 280.0;  (* Heavy Penalty on Container Net Fill Mass Dosing Deviation *)
    aQ[1,2] := 0.0;    aQ[1,3] := 0.0;
    aQ[2,0] := 0.0;    aQ[2,1] := 0.0;
    aQ[2,2] := 195.0;  (* Heavy Penalty on Cap Sealing Torque Error (Anti-Strip & Anti-Leak) *)
    aQ[2,3] := 0.0;
    aQ[3,0] := 0.0;    aQ[3,1] := 0.0;    aQ[3,2] := 0.0;
    aQ[3,3] := 110.0;  (* Penalty on Infeed Timing Scroll Pocket Pitch Positional Deviation *)
    
    (* -------------------------------------------------------------------------------------------------------- *)
    (* Receding-Horizon MPC Actuator Effort Penalty Matrix R (4x4) Parameterization                             *)
    (* -------------------------------------------------------------------------------------------------------- *)
    aR[0,0] := 0.0450; (* Turret Direct-Drive Torque Expenditure Penalty *)
    aR[0,1] := 0.0000; aR[0,2] := 0.0000; aR[0,3] := 0.0000;
    aR[1,0] := 0.0000;
    aR[1,1] := 0.0750; (* Dosing Valve Throttling Wear & Splash Churn Penalty *)
    aR[1,2] := 0.0000; aR[1,3] := 0.0000;
    aR[2,0] := 0.0000; aR[2,1] := 0.0000;
    aR[2,2] := 0.0650; (* Capping Servo Motor Joule Heating & Mechanical Jack Penalty *)
    aR[2,3] := 0.0000;
    aR[3,0] := 0.0000; aR[3,1] := 0.0000; aR[3,2] := 0.0000;
    aR[3,3] := 0.0380; (* Infeed Metering Scroll Velocity Acceleration Jerk Penalty *)
    
    (* -------------------------------------------------------------------------------------------------------- *)
    (* Receding-Horizon MPC Terminal Cost Matrix P (4x4) Parameterization                                       *)
    (* -------------------------------------------------------------------------------------------------------- *)
    aP[0,0] := 380.0;  (* Terminal Bound on Carousel Angular Synchronism *)
    aP[0,1] := 0.0;    aP[0,2] := 0.0;    aP[0,3] := 0.0;
    aP[1,0] := 0.0;
    aP[1,1] := 720.0;  (* Terminal Bound on Final Dosed Bottle Net Mass Accuracy *)
    aP[1,2] := 0.0;    aP[1,3] := 0.0;
    aP[2,0] := 0.0;    aP[2,1] := 0.0;
    aP[2,2] := 540.0;  (* Terminal Bound on Cap Sealing Torque Window *)
    aP[2,3] := 0.0;
    aP[3,0] := 0.0;    aP[3,1] := 0.0;    aP[3,2] := 0.0;
    aP[3,3] := 310.0;  (* Terminal Bound on Infeed Pitch Spacing Error *)
    
    (* -------------------------------------------------------------------------------------------------------- *)
    (* Actuation Saturation Boundaries & Slew Rate Limit Vector Configuration                                   *)
    (* -------------------------------------------------------------------------------------------------------- *)
    aU_min[0] := -250.0; (* Minimum Turret Direct-Drive Torque Command [Nm] *)
    aU_max[0] :=  250.0; (* Maximum Turret Direct-Drive Torque Command [Nm] *)
    aDeltaU_max[0] := 18.5; (* Maximum Allowable Turret Torque Slew Rate per 2ms Scan [Nm] *)
    
    aU_min[1] :=   0.0;  (* Minimum Dosing Proportional Valve Position [%] *)
    aU_max[1] := 100.0;  (* Maximum Dosing Proportional Valve Position [%] *)
    aDeltaU_max[1] := 8.5; (* Maximum Allowable Valve Stroke Slew Rate per 2ms Scan [%] *)
    
    aU_min[2] :=   0.0;  (* Minimum Capping Spindle Torque Command [Nm] *)
    aU_max[2] :=   4.8;  (* Maximum Capping Spindle Torque Command [Nm] *)
    aDeltaU_max[2] := 0.35; (* Maximum Allowable Capper Torque Slew Rate per 2ms Scan [Nm] *)
    
    aU_min[3] :=   0.0;  (* Minimum Infeed Timing Scroll Velocity Command [rpm] *)
    aU_max[3] := 600.0;  (* Maximum Infeed Timing Scroll Velocity Command [rpm] *)
    aDeltaU_max[3] := 22.0; (* Maximum Allowable Timing Scroll Velocity Slew Rate per 2ms Scan [rpm] *)
    
    (* Clear Rolling Filter Buffers *)
    FOR iLoopIndex := 0 TO 4 DO
        aTorqueHistoryBuffer[iLoopIndex] := 0.0;
        aFlowHistoryBuffer[iLoopIndex]   := 0.0;
    END_FOR;
    
    bSystemInitialized := TRUE;
END_IF;"""

def get_phase1_tmr_voting():
    return """
(* ============================================================================================================ *)
(* === PHASE 1: 2oo3 TMR SENSOR VOTING WITH DISCREPANCY TIMERS                                              === *)
(* ============================================================================================================ *)
(* Operator Unified Reset of Latched Transducer Faults *)
IF bResetFaultLatches THEN
    bPT01_Healthy := TRUE;
    bPT02_Healthy := TRUE;
    bPT03_Healthy := TRUE;
    rTimer_Discrep_12_ms := 0.0;
    rTimer_Discrep_23_ms := 0.0;
    rTimer_Discrep_31_ms := 0.0;
    bTMR_CriticalFailTrip := FALSE;
    bTMR_SingleDegraded := FALSE;
END_IF;

(* Individual Channel Plausibility Boundary Verification (0.20 to 8.00 bar) *)
IF (rLiquidHeaderPress_PT01 < 0.20) OR (rLiquidHeaderPress_PT01 > 8.00) THEN
    bPT01_Healthy := FALSE;
END_IF;

IF (rLiquidHeaderPress_PT02 < 0.20) OR (rLiquidHeaderPress_PT02 > 8.00) THEN
    bPT02_Healthy := FALSE;
END_IF;

IF (rLiquidHeaderPress_PT03 < 0.20) OR (rLiquidHeaderPress_PT03 > 8.00) THEN
    bPT03_Healthy := FALSE;
END_IF;

(* Compute Pairwise Absolute Differential Discrepancies *)
rDiff_P1_P2 := ABS(rLiquidHeaderPress_PT01 - rLiquidHeaderPress_PT02);
rDiff_P2_P3 := ABS(rLiquidHeaderPress_PT02 - rLiquidHeaderPress_PT03);
rDiff_P3_P1 := ABS(rLiquidHeaderPress_PT03 - rLiquidHeaderPress_PT01);

(* Persistent Discrepancy Integrators (250 ms Persistence Window) *)
IF rDiff_P1_P2 > rTMR_DiscrepancyLimit THEN
    rTimer_Discrep_12_ms := rTimer_Discrep_12_ms + (rScanDeltaSec * 1000.0);
ELSE
    rTimer_Discrep_12_ms := 0.0;
END_IF;

IF rDiff_P2_P3 > rTMR_DiscrepancyLimit THEN
    rTimer_Discrep_23_ms := rTimer_Discrep_23_ms + (rScanDeltaSec * 1000.0);
ELSE
    rTimer_Discrep_23_ms := 0.0;
END_IF;

IF rDiff_P3_P1 > rTMR_DiscrepancyLimit THEN
    rTimer_Discrep_31_ms := rTimer_Discrep_31_ms + (rScanDeltaSec * 1000.0);
ELSE
    rTimer_Discrep_31_ms := 0.0;
END_IF;

(* Isolate Faulted Transducer via Pairwise Intersection Triangulation *)
IF (rTimer_Discrep_12_ms >= rTMR_TripTimeout_ms) AND (rTimer_Discrep_31_ms >= rTMR_TripTimeout_ms) AND (rTimer_Discrep_23_ms < rTMR_TripTimeout_ms) THEN
    bPT01_Healthy := FALSE;
END_IF;

IF (rTimer_Discrep_12_ms >= rTMR_TripTimeout_ms) AND (rTimer_Discrep_23_ms >= rTMR_TripTimeout_ms) AND (rTimer_Discrep_31_ms < rTMR_TripTimeout_ms) THEN
    bPT02_Healthy := FALSE;
END_IF;

IF (rTimer_Discrep_23_ms >= rTMR_TripTimeout_ms) AND (rTimer_Discrep_31_ms >= rTMR_TripTimeout_ms) AND (rTimer_Discrep_12_ms < rTMR_TripTimeout_ms) THEN
    bPT03_Healthy := FALSE;
END_IF;

(* Fault-Tolerant Voting & Bumpless Degradation Decision Matrix *)
IF bPT01_Healthy AND bPT02_Healthy AND bPT03_Healthy THEN
    (* All Three Transducers Fully Operational: Exact Median Selection *)
    rVotedHeaderPressure := MAX(MIN(rLiquidHeaderPress_PT01, rLiquidHeaderPress_PT02),
                                MIN(MAX(rLiquidHeaderPress_PT01, rLiquidHeaderPress_PT02), rLiquidHeaderPress_PT03));
    bTMR_SingleDegraded   := FALSE;
    bTMR_CriticalFailTrip := FALSE;
ELSIF (NOT bPT01_Healthy) AND bPT02_Healthy AND bPT03_Healthy THEN
    (* Channel PT-101 Degraded: 1oo2 Mean of PT-102 and PT-103 *)
    rVotedHeaderPressure  := (rLiquidHeaderPress_PT02 + rLiquidHeaderPress_PT03) * 0.50;
    bTMR_SingleDegraded   := TRUE;
    bTMR_CriticalFailTrip := FALSE;
ELSIF bPT01_Healthy AND (NOT bPT02_Healthy) AND bPT03_Healthy THEN
    (* Channel PT-102 Degraded: 1oo2 Mean of PT-101 and PT-103 *)
    rVotedHeaderPressure  := (rLiquidHeaderPress_PT01 + rLiquidHeaderPress_PT03) * 0.50;
    bTMR_SingleDegraded   := TRUE;
    bTMR_CriticalFailTrip := FALSE;
ELSIF bPT01_Healthy AND bPT02_Healthy AND (NOT bPT03_Healthy) THEN
    (* Channel PT-103 Degraded: 1oo2 Mean of PT-101 and PT-102 *)
    rVotedHeaderPressure  := (rLiquidHeaderPress_PT01 + rLiquidHeaderPress_PT02) * 0.50;
    bTMR_SingleDegraded   := TRUE;
    bTMR_CriticalFailTrip := FALSE;
ELSIF bPT01_Healthy AND (NOT bPT02_Healthy) AND (NOT bPT03_Healthy) THEN
    (* Dual Failure: Failover to Sole Surviving Channel PT-101 with Advisory *)
    rVotedHeaderPressure  := rLiquidHeaderPress_PT01;
    bTMR_SingleDegraded   := TRUE;
    bTMR_CriticalFailTrip := FALSE;
ELSIF (NOT bPT01_Healthy) AND bPT02_Healthy AND (NOT bPT03_Healthy) THEN
    (* Dual Failure: Failover to Sole Surviving Channel PT-102 with Advisory *)
    rVotedHeaderPressure  := rLiquidHeaderPress_PT02;
    bTMR_SingleDegraded   := TRUE;
    bTMR_CriticalFailTrip := FALSE;
ELSIF (NOT bPT01_Healthy) AND (NOT bPT02_Healthy) AND bPT03_Healthy THEN
    (* Dual Failure: Failover to Sole Surviving Channel PT-103 with Advisory *)
    rVotedHeaderPressure  := rLiquidHeaderPress_PT03;
    bTMR_SingleDegraded   := TRUE;
    bTMR_CriticalFailTrip := FALSE;
ELSE
    (* Total Sensor Triplet Collapse: Class 1E Critical Fail-Safe Lockout *)
    rVotedHeaderPressure  := 0.0;
    bTMR_SingleDegraded   := FALSE;
    bTMR_CriticalFailTrip := TRUE;
    bMonoblockFaulted     := TRUE;
END_IF;"""

def get_phase2_coriolis_and_filtering():
    return """
(* ============================================================================================================ *)
(* === PHASE 2: CORIOLIS MASS FLOW INTEGRATION & SAVITZKY-GOLAY POLYNOMIAL FILTERING                        === *)
(* ============================================================================================================ *)
(* Rolling FIFO Register Shift for Spindle Dynamic Torque Samples *)
aTorqueHistoryBuffer[4] := aTorqueHistoryBuffer[3];
aTorqueHistoryBuffer[3] := aTorqueHistoryBuffer[2];
aTorqueHistoryBuffer[2] := aTorqueHistoryBuffer[1];
aTorqueHistoryBuffer[1] := aTorqueHistoryBuffer[0];
aTorqueHistoryBuffer[0] := rCappingSpindleTorqueActual;

(* Rolling FIFO Register Shift for Coriolis Instantaneous Mass Flow Samples *)
aFlowHistoryBuffer[4] := aFlowHistoryBuffer[3];
aFlowHistoryBuffer[3] := aFlowHistoryBuffer[2];
aFlowHistoryBuffer[2] := aFlowHistoryBuffer[1];
aFlowHistoryBuffer[1] := aFlowHistoryBuffer[0];
aFlowHistoryBuffer[0] := rCoriolisMeasuredMassFlow;

(* 5-Point Quadratic/Cubic Savitzky-Golay Smoothing Filter Convolution *)
(* Kernel Coefficients: [-3, +12, +17, +12, -3] / 35 *)
rFilteredTorque_Nm := (-3.0 * aTorqueHistoryBuffer[4] +
                       12.0 * aTorqueHistoryBuffer[3] +
                       17.0 * aTorqueHistoryBuffer[2] +
                       12.0 * aTorqueHistoryBuffer[1] -
                        3.0 * aTorqueHistoryBuffer[0]) / 35.0;

rFilteredFlowRate_gs := (-3.0 * aFlowHistoryBuffer[4] +
                         12.0 * aFlowHistoryBuffer[3] +
                         17.0 * aFlowHistoryBuffer[2] +
                         12.0 * aFlowHistoryBuffer[1] -
                          3.0 * aFlowHistoryBuffer[0]) / 35.0;

(* Suppress Numerical Undershoot Below Absolute Zero Flow *)
IF rFilteredFlowRate_gs < 0.0 THEN
    rFilteredFlowRate_gs := 0.0;
END_IF;

(* Savitzky-Golay 1st-Derivative Numerical Differentiating Convolution *)
(* Kernel Coefficients: [+2, +1, 0, -1, -2] / (10 * Delta_t) *)
rTorqueDerivative_Nm_s := ( 2.0 * aTorqueHistoryBuffer[0] +
                            1.0 * aTorqueHistoryBuffer[1] -
                            1.0 * aTorqueHistoryBuffer[3] -
                            2.0 * aTorqueHistoryBuffer[4]) / (10.0 * rScanDeltaSec);

(* Second-Order Fluid Acceleration Calculation for Dynamic Anti-Splash Damping *)
rFlowAcceleration_gs2 := (rFilteredFlowRate_gs - rPrevFilteredFlow_gs) / rScanDeltaSec;
rPrevFilteredFlow_gs  := rFilteredFlowRate_gs;

(* High-Precision Trapezoidal Quadrature Real-Time Mass Integration *)
IF bFastFillValveOpen OR bTrickleFillValveOpen THEN
    rRawIntegratedMass_g  := rRawIntegratedMass_g + (0.50 * (rFilteredFlowRate_gs + rPreviousRawFlow_gs) * rScanDeltaSec);
    rCurrentCycleFillTime := rCurrentCycleFillTime + (rScanDeltaSec * 1000.0);
END_IF;
rPreviousRawFlow_gs := rFilteredFlowRate_gs;

(* Compute Dynamic Net Product Fill Mass Compensated with Tare Offset *)
rAccumulatedFillMass := rRawIntegratedMass_g - rTareMassOffset_g;
IF rAccumulatedFillMass < 0.0 THEN
    rAccumulatedFillMass := 0.0;
END_IF;

(* Dynamic Hydrodynamic Column Inertia Cutoff Anticipation Equation *)
(* Cutoff = Target - (FlowRate * Delay + 0.5 * FlowAcceleration * Delay^2) *)
rAnticipatedCutoffMass_g := rTargetBottleFillMass - (rFilteredFlowRate_gs * rValveClosingDelay_s +
                                                     0.50 * rFlowAcceleration_gs2 * (rValveClosingDelay_s * rValveClosingDelay_s));

(* Coarse-to-Fine Switching Threshold (85% of Prescribed Net Target) *)
rCoarseToFineSwitchMass_g := rTargetBottleFillMass * 0.850;"""

def get_phase3_state_space():
    return """
(* ============================================================================================================ *)
(* === PHASE 3: FIRST-PRINCIPLES 4x4 DISCRETE STATE-SPACE PROPAGATION                                       === *)
(* ============================================================================================================ *)
(* Assemble Current Measured State Vector x[k] *)
(* State 0: Rotary Turret Master Angular Tracking Error [deg] *)
aState_x[0] := rRotaryCarouselAngleActual - (rRotaryCarouselSpeedActual * 6.000 * rScanDeltaSec);

(* State 1: Instantaneous Dynamic Coriolis Net Mass Dosing Error [g] *)
aState_x[1] := rAccumulatedFillMass - rTargetBottleFillMass;

(* State 2: Active Capping Spindle Dynamic Reaction Torque Deviation [Nm] *)
aState_x[2] := rFilteredTorque_Nm - rCappingTargetTorqueSetpoint;

(* State 3: Infeed Bottle Conveyor Pocket Linear Pitch Spacing Error [mm] *)
aState_x[3] := (rInfeedConveyorVelocity * 1000.0 * rScanDeltaSec) - 100.00;

(* Synchronize Active Control Input Vector u[k] *)
aControl_u[0] := rCarouselServoTorqueDemand;
aControl_u[1] := rDosingValvePositionCommand;
aControl_u[2] := rCappingSpindleTorqueDemand;
aControl_u[3] := rInfeedScrollVelocityDemand;

(* Compute State Deviation Tracking Errors e[k] = x[k] - x_ref[k] *)
aState_x_ref[0] := 0.0;
aState_x_ref[1] := 0.0;
aState_x_ref[2] := 0.0;
aState_x_ref[3] := 0.0;

aStateError[0] := aState_x[0] - aState_x_ref[0];
aStateError[1] := aState_x[1] - aState_x_ref[1];
aStateError[2] := aState_x[2] - aState_x_ref[2];
aStateError[3] := aState_x[3] - aState_x_ref[3];

(* ------------------------------------------------------------------------------------------------------------ *)
(* Explicit Analytical Matrix Multiplication for State Propagation: x[k+1] = A * x[k] + B * u[k]              *)
(* Fully Expanded with Zero Placeholders or Truncations                                                         *)
(* ------------------------------------------------------------------------------------------------------------ *)
aState_x_next[0] := aA[0,0] * aState_x[0] + aA[0,1] * aState_x[1] + aA[0,2] * aState_x[2] + aA[0,3] * aState_x[3] +
                    aB[0,0] * aControl_u[0] + aB[0,1] * aControl_u[1] + aB[0,2] * aControl_u[2] + aB[0,3] * aControl_u[3];

aState_x_next[1] := aA[1,0] * aState_x[0] + aA[1,1] * aState_x[1] + aA[1,2] * aState_x[2] + aA[1,3] * aState_x[3] +
                    aB[1,0] * aControl_u[0] + aB[1,1] * aControl_u[1] + aB[1,2] * aControl_u[2] + aB[1,3] * aControl_u[3];

aState_x_next[2] := aA[2,0] * aState_x[0] + aA[2,1] * aState_x[1] + aA[2,2] * aState_x[2] + aA[2,3] * aState_x[3] +
                    aB[2,0] * aControl_u[0] + aB[2,1] * aControl_u[1] + aB[2,2] * aControl_u[2] + aB[2,3] * aControl_u[3];

aState_x_next[3] := aA[3,0] * aState_x[0] + aA[3,1] * aState_x[1] + aA[3,2] * aState_x[2] + aA[3,3] * aState_x[3] +
                    aB[3,0] * aControl_u[0] + aB[3,1] * aControl_u[1] + aB[3,2] * aControl_u[2] + aB[3,3] * aControl_u[3];

(* ------------------------------------------------------------------------------------------------------------ *)
(* Explicit Analytical Matrix Multiplication for Process Observation: y[k] = C * x[k] + D * u[k]              *)
(* ------------------------------------------------------------------------------------------------------------ *)
aOutput_y[0] := aC[0,0] * aState_x[0] + aC[0,1] * aState_x[1] + aC[0,2] * aState_x[2] + aC[0,3] * aState_x[3] +
                aD[0,0] * aControl_u[0] + aD[0,1] * aControl_u[1] + aD[0,2] * aControl_u[2] + aD[0,3] * aControl_u[3];

aOutput_y[1] := aC[1,0] * aState_x[0] + aC[1,1] * aState_x[1] + aC[1,2] * aState_x[2] + aC[1,3] * aState_x[3] +
                aD[1,0] * aControl_u[0] + aD[1,1] * aControl_u[1] + aD[1,2] * aControl_u[2] + aD[1,3] * aControl_u[3];

aOutput_y[2] := aC[2,0] * aState_x[0] + aC[2,1] * aState_x[1] + aC[2,2] * aState_x[2] + aC[2,3] * aState_x[3] +
                aD[2,0] * aControl_u[0] + aD[2,1] * aControl_u[1] + aD[2,2] * aControl_u[2] + aD[2,3] * aControl_u[3];

aOutput_y[3] := aC[3,0] * aState_x[0] + aC[3,1] * aState_x[1] + aC[3,2] * aState_x[2] + aC[3,3] * aState_x[3] +
                aD[3,0] * aControl_u[0] + aD[3,1] * aControl_u[1] + aD[3,2] * aControl_u[2] + aD[3,3] * aControl_u[3];"""

def get_phase4_mpc():
    return """
(* ============================================================================================================ *)
(* === PHASE 4: RECEDING-HORIZON MPC OPTIMIZATION WITH PROJECTED GRADIENT DESCENT                            === *)
(* ============================================================================================================ *)
(* ------------------------------------------------------------------------------------------------------------ *)
(* Compute Quadratic Objective Value J = e^T * Q * e + u^T * R * u + x_next^T * P * x_next                      *)
(* ------------------------------------------------------------------------------------------------------------ *)
rMPC_CalculatedCost := (aQ[0,0] * aStateError[0] * aStateError[0] +
                        aQ[1,1] * aStateError[1] * aStateError[1] +
                        aQ[2,2] * aStateError[2] * aStateError[2] +
                        aQ[3,3] * aStateError[3] * aStateError[3]) +
                       (aR[0,0] * aControl_u[0] * aControl_u[0] +
                        aR[1,1] * aControl_u[1] * aControl_u[1] +
                        aR[2,2] * aControl_u[2] * aControl_u[2] +
                        aR[3,3] * aControl_u[3] * aControl_u[3]) +
                       (aP[0,0] * aState_x_next[0] * aState_x_next[0] +
                        aP[1,1] * aState_x_next[1] * aState_x_next[1] +
                        aP[2,2] * aState_x_next[2] * aState_x_next[2] +
                        aP[3,3] * aState_x_next[3] * aState_x_next[3]);

(* ------------------------------------------------------------------------------------------------------------ *)
(* Exact Analytical Evaluation of Cost Function Gradient Vector grad_J_u (4x1)                                  *)
(* grad_u[i] = 2 * R[i,i] * u[i] + 2 * SUM_k ( B[k,i] * P[k,k] * x_next[k] )                                   *)
(* ------------------------------------------------------------------------------------------------------------ *)
(* Gradient Term for Control 0: Carousel Direct-Drive Servo Motor Torque Command [Nm] *)
aGrad_u[0] := 2.0 * aR[0,0] * aControl_u[0] +
              2.0 * (aB[0,0] * aP[0,0] * aState_x_next[0] +
                     aB[1,0] * aP[1,1] * aState_x_next[1] +
                     aB[2,0] * aP[2,2] * aState_x_next[2] +
                     aB[3,0] * aP[3,3] * aState_x_next[3]);

(* Gradient Term for Control 1: Proportional Dosing Valve Opening Stroke [%] *)
aGrad_u[1] := 2.0 * aR[1,1] * aControl_u[1] +
              2.0 * (aB[0,1] * aP[0,0] * aState_x_next[0] +
                     aB[1,1] * aP[1,1] * aState_x_next[1] +
                     aB[2,1] * aP[2,2] * aState_x_next[2] +
                     aB[3,1] * aP[3,3] * aState_x_next[3]);

(* Gradient Term for Control 2: Capping Spindle Servo Drive Torque Setpoint [Nm] *)
aGrad_u[2] := 2.0 * aR[2,2] * aControl_u[2] +
              2.0 * (aB[0,2] * aP[0,0] * aState_x_next[0] +
                     aB[1,2] * aP[1,1] * aState_x_next[1] +
                     aB[2,2] * aP[2,2] * aState_x_next[2] +
                     aB[3,2] * aP[3,3] * aState_x_next[3]);

(* Gradient Term for Control 3: Infeed Timing Scroll Velocity Command [rpm] *)
aGrad_u[3] := 2.0 * aR[3,3] * aControl_u[3] +
              2.0 * (aB[0,3] * aP[0,0] * aState_x_next[0] +
                     aB[1,3] * aP[1,1] * aState_x_next[1] +
                     aB[2,3] * aP[2,2] * aState_x_next[2] +
                     aB[3,3] * aP[3,3] * aState_x_next[3]);

(* ------------------------------------------------------------------------------------------------------------ *)
(* Projected Gradient Descent Unconstrained Trial Step: u_trial = u - alpha * grad_u                           *)
(* ------------------------------------------------------------------------------------------------------------ *)
aControl_u_trial[0] := aControl_u[0] - (rMPC_StepSizeAlpha * aGrad_u[0]);
aControl_u_trial[1] := aControl_u[1] - (rMPC_StepSizeAlpha * aGrad_u[1]);
aControl_u_trial[2] := aControl_u[2] - (rMPC_StepSizeAlpha * aGrad_u[2]);
aControl_u_trial[3] := aControl_u[3] - (rMPC_StepSizeAlpha * aGrad_u[3]);

(* ------------------------------------------------------------------------------------------------------------ *)
(* Projection Onto Dynamic Slew-Rate Limits and Physical Actuation Saturation Boxes                             *)
(* ------------------------------------------------------------------------------------------------------------ *)
FOR iLoopIndex := 0 TO 3 DO
    (* Calculate Actuator Delta Increment *)
    rTempCalc1 := aControl_u_trial[iLoopIndex] - aControl_u_prev[iLoopIndex];
    
    (* Apply Actuator Slew Rate Clamping *)
    IF rTempCalc1 > aDeltaU_max[iLoopIndex] THEN
        rTempCalc1 := aDeltaU_max[iLoopIndex];
    ELSIF rTempCalc1 < -aDeltaU_max[iLoopIndex] THEN
        rTempCalc1 := -aDeltaU_max[iLoopIndex];
    END_IF;
    
    aControl_u_clamped[iLoopIndex] := aControl_u_prev[iLoopIndex] + rTempCalc1;
    
    (* Apply Physical Saturation Box Boundary Clamping *)
    IF aControl_u_clamped[iLoopIndex] > aU_max[iLoopIndex] THEN
        aControl_u_clamped[iLoopIndex] := aU_max[iLoopIndex];
    ELSIF aControl_u_clamped[iLoopIndex] < aU_min[iLoopIndex] THEN
        aControl_u_clamped[iLoopIndex] := aU_min[iLoopIndex];
    END_IF;
END_FOR;

(* Fluid Aeration & Splash Froth Suppression Constraint *)
(* If Measured Fluid Acceleration Exceeds 320.0 g/s^2, Force Slew Ceiling on Valve Opening *)
IF rFlowAcceleration_gs2 > 320.0 THEN
    IF aControl_u_clamped[1] > (aControl_u_prev[1] + 1.20) THEN
        aControl_u_clamped[1] := aControl_u_prev[1] + 1.20;
    END_IF;
END_IF;

(* Persist Clamped Actuators for Backward Slew Differentiation *)
FOR iLoopIndex := 0 TO 3 DO
    aControl_u_prev[iLoopIndex] := aControl_u_clamped[iLoopIndex];
END_FOR;"""

def get_phase5_fsm():
    return """
(* ============================================================================================================ *)
(* === PHASE 5: 12-STAGE PACKML DETERMINISTIC STATE MACHINE                                                  === *)
(* ============================================================================================================ *)
(* State Boundary High-Resolution Transition Detection & Timer Reset *)
IF nPackMLCurrentState <> nFSM_PreviousState THEN
    bStateFirstScanPulse := TRUE;
    rStateTimer_ms       := 0.0;
    nFSM_PreviousState   := nPackMLCurrentState;
ELSE
    bStateFirstScanPulse := FALSE;
    rStateTimer_ms       := rStateTimer_ms + (rScanDeltaSec * 1000.0);
END_IF;

CASE nPackMLCurrentState OF
    (* -------------------------------------------------------------------------------------------------------- *)
    0: (* STATE_PACKML_STOPPED_STANDBY: Line at Zero Energy State Ready for Bootstrapping                     *)
    (* -------------------------------------------------------------------------------------------------------- *)
    bMonoblockReady             := FALSE;
    bMonoblockRunning           := FALSE;
    rInfeedScrollVelocityDemand := 0.0;
    rCarouselServoTorqueDemand  := 0.0;
    rCarouselServoVelocityDemand:= 0.0;
    rDosingValvePositionCommand := 0.0;
    bFastFillValveOpen          := FALSE;
    bTrickleFillValveOpen       := FALSE;
    bSniftVentValveOpen         := FALSE;
    rCappingSpindleTorqueDemand := 0.0;
    rCappingSpindleSpeedDemand  := 0.0;
    bCappingChuckGripEngage     := FALSE;
    bDischargeDivertRejectPulse := FALSE;
    
    IF bMasterRunPermissive AND bEmergencyStopCircuit_NC AND bSafetyGuardsClosed_NC AND (NOT bTMR_CriticalFailTrip) THEN
        bMonoblockReady := TRUE;
        IF bCIP_ModeRequested THEN
            nPackMLCurrentState := 12; (* Jump to CIP Sanitization Loop *)
        ELSE
            nPackMLCurrentState := 1;  (* Proceed to Turret Homing *)
        END_IF;
    END_IF;

    (* -------------------------------------------------------------------------------------------------------- *)
    1: (* STATE_PACKML_TURRET_HOMING_CALIBRATION: Absolute Multi-Axis Synchronous Alignment                    *)
    (* -------------------------------------------------------------------------------------------------------- *)
    bMonoblockReady             := TRUE;
    bMonoblockRunning           := FALSE;
    rCarouselServoVelocityDemand:= 2.50; (* Creep Speed for Resolver Zero Synchronization [rpm] *)
    rCarouselServoTorqueDemand  := aControl_u_clamped[0];
    rInfeedScrollVelocityDemand := 0.0;
    rDosingValvePositionCommand := 0.0;
    bFastFillValveOpen          := FALSE;
    bTrickleFillValveOpen       := FALSE;
    bSniftVentValveOpen         := FALSE;
    bCappingChuckGripEngage     := FALSE;
    
    (* Check for Zero Resolver Notch Index Alignment *)
    IF (rRotaryCarouselAngleActual >= 0.0) AND (rRotaryCarouselAngleActual < 1.50) AND (rStateTimer_ms >= 500.0) THEN
        bHomingComplete     := TRUE;
        nPackMLCurrentState := 2; (* Proceed to Infeed Timing Screw Synchronization *)
    ELSIF rStateTimer_ms > 15000.0 THEN
        (* Homing Sequence Timeout Alarm Trip *)
        bMonoblockFaulted   := TRUE;
        nPackMLCurrentState := 0;
    END_IF;

    (* -------------------------------------------------------------------------------------------------------- *)
    2: (* STATE_PACKML_INFEED_SPACING_SYNCHRONIZATION: Electronic Camming of Container Infeed Scroll           *)
    (* -------------------------------------------------------------------------------------------------------- *)
    bMonoblockReady             := TRUE;
    bMonoblockRunning           := TRUE;
    rCarouselServoVelocityDemand:= 10.00; (* Full Production Nominal Turret Speed (36,000 bph) [rpm] *)
    rCarouselServoTorqueDemand  := aControl_u_clamped[0];
    
    (* Synchronize Infeed Timing Screw to Infeed Slat Table Conveyor Velocity *)
    rInfeedScrollVelocityDemand := (rInfeedConveyorVelocity * 380.0) + aControl_u_clamped[3];
    IF rInfeedScrollVelocityDemand > 600.0 THEN
        rInfeedScrollVelocityDemand := 600.0;
    END_IF;
    
    (* Detect Container Infeed Photometric Handshake and Pocket Transfer *)
    IF bInfeedBottlePresent_PE01 AND bInfeedBottlePresent_PE02 THEN
        IF bBottleAtFillStation OR (rStateTimer_ms >= 85.0) THEN
            bBottleInfeedIndexed := TRUE;
            nPackMLCurrentState  := 3; (* Proceed to Dynamic Tare Calibration *)
        END_IF;
    END_IF;

    (* -------------------------------------------------------------------------------------------------------- *)
    3: (* STATE_PACKML_TARE_CORIOLIS_ZEROING: High-Precision Dynamic Zero-Offset Latching                       *)
    (* -------------------------------------------------------------------------------------------------------- *)
    bMonoblockReady             := TRUE;
    bMonoblockRunning           := TRUE;
    rCarouselServoVelocityDemand:= 10.00;
    rCarouselServoTorqueDemand  := aControl_u_clamped[0];
    rInfeedScrollVelocityDemand := aControl_u_clamped[3];
    rDosingValvePositionCommand := 0.0;
    bFastFillValveOpen          := FALSE;
    bTrickleFillValveOpen       := FALSE;
    bSniftVentValveOpen         := FALSE;
    
    (* Capture Current Integrated Gross Mass as Container Empty Tare Offset *)
    IF bStateFirstScanPulse THEN
        rTareMassOffset_g    := rRawIntegratedMass_g;
        rCurrentCycleFillTime:= 0.0;
    END_IF;
    
    (* Dwell 12.0 ms to Guarantee Hydraulic Quiescence Prior to Seat Lift *)
    IF rStateTimer_ms >= 12.0 THEN
        nPackMLCurrentState := 4; (* Trigger High-Flow Coarse Dosing Stage *)
    END_IF;

    (* -------------------------------------------------------------------------------------------------------- *)
    4: (* STATE_PACKML_FAST_MASS_FILL_STAGE: High-Speed Coriolis Dosing (Coarse 85% Volume Transfer)           *)
    (* -------------------------------------------------------------------------------------------------------- *)
    bMonoblockReady             := TRUE;
    bMonoblockRunning           := TRUE;
    rCarouselServoVelocityDemand:= 10.00;
    rCarouselServoTorqueDemand  := aControl_u_clamped[0];
    rInfeedScrollVelocityDemand := aControl_u_clamped[3];
    
    (* Open High-Flow Pilot and Modulate Proportional Dosing Valve with MPC Command *)
    bFastFillValveOpen          := TRUE;
    bTrickleFillValveOpen       := FALSE;
    bSniftVentValveOpen         := FALSE;
    rDosingValvePositionCommand := aControl_u_clamped[1];
    
    (* Evaluate Coarse-to-Fine Switching Threshold *)
    IF rAccumulatedFillMass >= rCoarseToFineSwitchMass_g THEN
        bFastFillValveOpen  := FALSE;
        nPackMLCurrentState := 5; (* Handover to Fine Cutoff Dribble Stage *)
    ELSIF rCurrentCycleFillTime > 350.0 THEN
        (* Dosing Stagnation Fault Protection *)
        bFastFillValveOpen  := FALSE;
        nPackMLCurrentState := 5;
    END_IF;

    (* -------------------------------------------------------------------------------------------------------- *)
    5: (* STATE_PACKML_TRICKLE_DRIBBLE_CUTOFF: Fine Cutoff Anticipation Dribble Dosing                         *)
    (* -------------------------------------------------------------------------------------------------------- *)
    bMonoblockReady             := TRUE;
    bMonoblockRunning           := TRUE;
    rCarouselServoVelocityDemand:= 10.00;
    rCarouselServoTorqueDemand  := aControl_u_clamped[0];
    bFastFillValveOpen          := FALSE;
    bTrickleFillValveOpen       := TRUE;
    
    (* Modulate Low-Flow Port with Anti-Churn Restricted Stroke *)
    rDosingValvePositionCommand := 18.50;
    
    (* Evaluate Dynamic Anticipated Cutoff Criterion *)
    IF rAccumulatedFillMass >= rAnticipatedCutoffMass_g THEN
        bTrickleFillValveOpen       := FALSE;
        rDosingValvePositionCommand := 0.0;
        nPackMLCurrentState         := 6; (* Trigger Anti-Drip Snift Pulse *)
    ELSIF rAccumulatedFillMass >= (rTargetBottleFillMass + 3.0) THEN
        (* Hard Safety Cutoff Trip *)
        bTrickleFillValveOpen       := FALSE;
        rDosingValvePositionCommand := 0.0;
        nPackMLCurrentState         := 6;
    END_IF;

    (* -------------------------------------------------------------------------------------------------------- *)
    6: (* STATE_PACKML_SNIFT_DEPRESSURE_PULSE: Controlled Vacuum Anti-Drip & Headspace De-Aeration Pulse       *)
    (* -------------------------------------------------------------------------------------------------------- *)
    bMonoblockReady             := TRUE;
    bMonoblockRunning           := TRUE;
    rCarouselServoVelocityDemand:= 10.00;
    rCarouselServoTorqueDemand  := aControl_u_clamped[0];
    bFastFillValveOpen          := FALSE;
    bTrickleFillValveOpen       := FALSE;
    bSniftVentValveOpen         := TRUE; (* Assert High-Speed Snift Vacuum Exhaust *)
    rDosingValvePositionCommand := 0.0;
    
    (* 22.0 ms Precise De-Aeration Snift Duration *)
    IF rStateTimer_ms >= 22.0 THEN
        bSniftVentValveOpen := FALSE;
        bFillCycleComplete  := TRUE;
        nPackMLCurrentState := 7; (* Handover to Intermediate Transfer Starwheel *)
    END_IF;

    (* -------------------------------------------------------------------------------------------------------- *)
    7: (* STATE_PACKML_STARWHEEL_TRANSFER_HANDOFF: Pitch Synchronized Carousel-to-Capper Transition            *)
    (* -------------------------------------------------------------------------------------------------------- *)
    bMonoblockReady             := TRUE;
    bMonoblockRunning           := TRUE;
    rCarouselServoVelocityDemand:= 10.00;
    rCarouselServoTorqueDemand  := aControl_u_clamped[0];
    rDosingValvePositionCommand := 0.0;
    bSniftVentValveOpen         := FALSE;
    bCappingChuckGripEngage     := FALSE;
    rCappingSpindleSpeedDemand  := 0.0;
    rCappingSpindleTorqueDemand := 0.0;
    
    (* Detect Container Interlock at Rotary Capping Station Pocket *)
    IF bBottleAtCapperStation OR (rStateTimer_ms >= 55.0) THEN
        nPackMLCurrentState := 8; (* Lower Capping Chuck and Catch Thread *)
    END_IF;

    (* -------------------------------------------------------------------------------------------------------- *)
    8: (* STATE_PACKML_CAPPING_CHUCK_ENGAGE: 5th-Order Cam Descent & Reverse Thread Catch Optimization         *)
    (* -------------------------------------------------------------------------------------------------------- *)
    bMonoblockReady             := TRUE;
    bMonoblockRunning           := TRUE;
    rCarouselServoVelocityDemand:= 10.00;
    rCarouselServoTorqueDemand  := aControl_u_clamped[0];
    bCappingChuckGripEngage     := TRUE; (* Clamp Cap Gripping Collet *)
    
    (* Reverse Thread-Catch Rotation (-45 rpm Counter-Clockwise to Locate Start of Thread) *)
    rCappingSpindleSpeedDemand  := -45.0;
    rCappingSpindleTorqueDemand := 0.85; (* Soft Torque Window for Thread Drop *)
    
    (* Detect Dynamic Thread Drop Friction Step *)
    IF (rFilteredTorque_Nm >= 0.420) AND (rStateTimer_ms >= 18.0) THEN
        bThreadEngagedSuccess := TRUE;
        nPackMLCurrentState   := 9; (* Proceed to Forward Torque Ramping *)
    ELSIF rStateTimer_ms >= 42.0 THEN
        (* Fallback Timeout: Proceed to Forward Rundown *)
        bThreadEngagedSuccess := TRUE;
        nPackMLCurrentState   := 9;
    END_IF;

    (* -------------------------------------------------------------------------------------------------------- *)
    9: (* STATE_PACKML_SERVO_TORQUE_RAMP_TIGHTEN: Precision Rundown & Closed-Loop Sealing Torque Ramping      *)
    (* -------------------------------------------------------------------------------------------------------- *)
    bMonoblockReady             := TRUE;
    bMonoblockRunning           := TRUE;
    rCarouselServoVelocityDemand:= 10.00;
    rCarouselServoTorqueDemand  := aControl_u_clamped[0];
    bCappingChuckGripEngage     := TRUE;
    
    (* High-Speed Forward Screw Rundown (380 rpm) Transitioning to Torque Ramp *)
    IF rFilteredTorque_Nm < 1.40 THEN
        rCappingSpindleSpeedDemand  := 380.0;
        rCappingSpindleTorqueDemand := aControl_u_clamped[2];
    ELSE
        (* Terminal Sealing Torque Creep Stage (45 rpm Tightening Ramp) *)
        rCappingSpindleSpeedDemand  := 45.0;
        rCappingSpindleTorqueDemand := aControl_u_clamped[2];
    END_IF;
    
    (* Evaluate Target Application Torque Window *)
    IF rFilteredTorque_Nm >= rCappingTargetTorqueSetpoint THEN
        bTorqueRampComplete := TRUE;
        
        (* Verify Torque Limits for Plastic Strip or Under-Torque *)
        IF rFilteredTorque_Nm > rCappingTorqueHighTripLimit THEN
            bCapStripDetected := TRUE;
        ELSIF rFilteredTorque_Nm < rCappingTorqueLowTripLimit THEN
            bLooseCapDetected := TRUE;
        ELSE
            bCapStripDetected := FALSE;
            bLooseCapDetected := FALSE;
        END_IF;
        
        (* Disengage Collet Gripper and Ascend Chuck *)
        bCappingChuckGripEngage     := FALSE;
        rCappingSpindleSpeedDemand  := 0.0;
        rCappingSpindleTorqueDemand := 0.0;
        bCappingCycleComplete       := TRUE;
        nPackMLCurrentState         := 10; (* Pass to Downstream Machine Vision Inspection *)
    ELSIF rStateTimer_ms >= 95.0 THEN
        (* Tightening Duration Limit Reached: Loose Cap Fault Latched *)
        bLooseCapDetected           := TRUE;
        bCappingChuckGripEngage     := FALSE;
        rCappingSpindleSpeedDemand  := 0.0;
        rCappingSpindleTorqueDemand := 0.0;
        bCappingCycleComplete       := TRUE;
        nPackMLCurrentState         := 10;
    END_IF;

    (* -------------------------------------------------------------------------------------------------------- *)
    10: (* STATE_PACKML_VISION_CAP_SKEW_INSPECTION: High-Speed Optical Skew & Height Defect Verification        *)
    (* -------------------------------------------------------------------------------------------------------- *)
    bMonoblockReady             := TRUE;
    bMonoblockRunning           := TRUE;
    rCarouselServoVelocityDemand:= 10.00;
    rCarouselServoTorqueDemand  := aControl_u_clamped[0];
    bCappingChuckGripEngage     := FALSE;
    rCappingSpindleSpeedDemand  := 0.0;
    
    (* Evaluate High-Speed Vision Sensor Criteria *)
    IF (ABS(rVisionCapSkewAngleActual) <= 2.20) AND
       (ABS(rVisionCapHeightActual) <= 1.40) AND
       (NOT bCapStripDetected) AND
       (NOT bLooseCapDetected) AND
       (ABS(rAccumulatedFillMass - rTargetBottleFillMass) <= 3.50) THEN
        bVisionQualityPassed := TRUE;
    ELSE
        bVisionQualityPassed := FALSE;
    END_IF;
    
    (* Inspection Interlock Dwell *)
    IF rStateTimer_ms >= 18.0 THEN
        nPackMLCurrentState := 11; (* Proceed to Container Discharge / Rejection Diverter *)
    END_IF;

    (* -------------------------------------------------------------------------------------------------------- *)
    11: (* STATE_PACKML_DISCHARGE_PNEUMATIC_DIVERT: Defective Container Ejection or Production Outfeed         *)
    (* -------------------------------------------------------------------------------------------------------- *)
    bMonoblockReady             := TRUE;
    bMonoblockRunning           := TRUE;
    rCarouselServoVelocityDemand:= 10.00;
    rCarouselServoTorqueDemand  := aControl_u_clamped[0];
    
    (* If Quality Check Failed, Fire High-Speed Pneumatic Rejection Blow-Off Diverter *)
    IF NOT bVisionQualityPassed THEN
        bDischargeDivertRejectPulse := TRUE;
    ELSE
        bDischargeDivertRejectPulse := FALSE;
    END_IF;
    
    (* Complete Discharge Strobe Duration *)
    IF rStateTimer_ms >= 25.0 THEN
        bDischargeDivertRejectPulse := FALSE;
        nPackMLCurrentState         := 13; (* Complete Cycle and Transition to Next Pocket *)
    END_IF;

    (* -------------------------------------------------------------------------------------------------------- *)
    12: (* STATE_PACKML_CIP_SIP_SANITIZATION_LOOP: Automated Closed-Circuit Caustic / Steam Sterilization      *)
    (* -------------------------------------------------------------------------------------------------------- *)
    bMonoblockReady             := FALSE;
    bMonoblockRunning           := TRUE;
    rInfeedScrollVelocityDemand := 0.0;
    rCarouselServoVelocityDemand:= 1.20; (* Slow Sanitization Rotation [rpm] *)
    rCarouselServoTorqueDemand  := aControl_u_clamped[0];
    rCappingSpindleSpeedDemand  := 0.0;
    rCappingSpindleTorqueDemand := 0.0;
    bCappingChuckGripEngage     := FALSE;
    bDischargeDivertRejectPulse := FALSE;
    
    (* Modulate Dosing Valves for High-Turbulence Sanitization Circulation *)
    bFastFillValveOpen          := TRUE;
    bTrickleFillValveOpen       := TRUE;
    bSniftVentValveOpen         := TRUE;
    rDosingValvePositionCommand := 100.0;
    
    (* Terminate CIP when Requested Flag De-Asserted *)
    IF NOT bCIP_ModeRequested THEN
        bFastFillValveOpen          := FALSE;
        bTrickleFillValveOpen       := FALSE;
        bSniftVentValveOpen         := FALSE;
        rDosingValvePositionCommand := 0.0;
        nPackMLCurrentState         := 0; (* Return to Stopped Standby *)
    END_IF;

    (* -------------------------------------------------------------------------------------------------------- *)
    13: (* STATE_PACKML_CYCLE_COMPLETE_AND_HOLD: Continuous Multi-Head Packaging Loop Re-Arming                 *)
    (* -------------------------------------------------------------------------------------------------------- *)
    bMonoblockReady             := TRUE;
    bMonoblockRunning           := TRUE;
    rCarouselServoVelocityDemand:= 10.00;
    rCarouselServoTorqueDemand  := aControl_u_clamped[0];
    bFastFillValveOpen          := FALSE;
    bTrickleFillValveOpen       := FALSE;
    bSniftVentValveOpen         := FALSE;
    bDischargeDivertRejectPulse := FALSE;
    
    (* Clear Cycle Latches and Seamlessly Re-Arm for Next Consecutive Infeed Pocket *)
    bBottleInfeedIndexed := FALSE;
    bFillCycleComplete   := FALSE;
    bCappingCycleComplete:= FALSE;
    bCapStripDetected    := FALSE;
    bLooseCapDetected    := FALSE;
    bThreadEngagedSuccess:= FALSE;
    bTorqueRampComplete  := FALSE;
    
    IF bMasterRunPermissive AND (NOT bMonoblockFaulted) THEN
        nPackMLCurrentState := 2; (* Immediate Continuous Re-Entry into Infeed Spacing State *)
    ELSE
        nPackMLCurrentState := 0; (* Graceful Descent into Standby *)
    END_IF;

ELSE
    (* Trap Unhandled FSM States: Revert to Safe Standby *)
    nPackMLCurrentState := 0;
END_CASE;"""

def get_phase6_alarms_and_status():
    return """
(* ============================================================================================================ *)
(* === PHASE 6: ISA-18.2 MULTI-TIER ALARMS & BIT-PACKED STATUS WORDS                                        === *)
(* ============================================================================================================ *)
(* ------------------------------------------------------------------------------------------------------------ *)
(* Manifold Header Supply Pressure ISA-18.2 Alarm Tiers (Deadband = 0.10 bar)                                  *)
(* ------------------------------------------------------------------------------------------------------------ *)
(* High-High Critical Trip Alarm (4.20 bar) *)
IF rVotedHeaderPressure >= 4.200 THEN
    bAlarm_HeaderPress_HH := TRUE;
ELSIF rVotedHeaderPressure <= (4.200 - rDeadband_Press_bar) THEN
    bAlarm_HeaderPress_HH := FALSE;
END_IF;

(* High Advisory Warning Alarm (3.65 bar) *)
IF rVotedHeaderPressure >= 3.650 THEN
    bAlarm_HeaderPress_H := TRUE;
ELSIF rVotedHeaderPressure <= (3.650 - rDeadband_Press_bar) THEN
    bAlarm_HeaderPress_H := FALSE;
END_IF;

(* Low Advisory Warning Alarm (2.50 bar) *)
IF rVotedHeaderPressure <= 2.500 THEN
    bAlarm_HeaderPress_L := TRUE;
ELSIF rVotedHeaderPressure >= (2.500 + rDeadband_Press_bar) THEN
    bAlarm_HeaderPress_L := FALSE;
END_IF;

(* Low-Low Critical Trip Alarm (1.80 bar) *)
IF rVotedHeaderPressure <= 1.800 THEN
    bAlarm_HeaderPress_LL := TRUE;
ELSIF rVotedHeaderPressure >= (1.800 + rDeadband_Press_bar) THEN
    bAlarm_HeaderPress_LL := FALSE;
END_IF;

(* ------------------------------------------------------------------------------------------------------------ *)
(* Net Dosed Container Fill Mass ISA-18.2 Alarm Tiers (Deadband = 0.50 g)                                       *)
(* ------------------------------------------------------------------------------------------------------------ *)
(* High-High Overfill Container Rejection (+4.50 g) *)
IF (rAccumulatedFillMass - rTargetBottleFillMass) >= 4.500 THEN
    bAlarm_FillMass_HH := TRUE;
ELSIF (rAccumulatedFillMass - rTargetBottleFillMass) <= (4.500 - rDeadband_Mass_g) THEN
    bAlarm_FillMass_HH := FALSE;
END_IF;

(* High Overfill Advisory (+2.00 g) *)
IF (rAccumulatedFillMass - rTargetBottleFillMass) >= 2.000 THEN
    bAlarm_FillMass_H := TRUE;
ELSIF (rAccumulatedFillMass - rTargetBottleFillMass) <= (2.000 - rDeadband_Mass_g) THEN
    bAlarm_FillMass_H := FALSE;
END_IF;

(* Low Underfill Advisory (-2.00 g) *)
IF (rAccumulatedFillMass - rTargetBottleFillMass) <= -2.000 THEN
    bAlarm_FillMass_L := TRUE;
ELSIF (rAccumulatedFillMass - rTargetBottleFillMass) >= (-2.000 + rDeadband_Mass_g) THEN
    bAlarm_FillMass_L := FALSE;
END_IF;

(* Low-Low Underfill Container Rejection (-4.50 g) *)
IF (rAccumulatedFillMass - rTargetBottleFillMass) <= -4.500 THEN
    bAlarm_FillMass_LL := TRUE;
ELSIF (rAccumulatedFillMass - rTargetBottleFillMass) >= (-4.500 + rDeadband_Mass_g) THEN
    bAlarm_FillMass_LL := FALSE;
END_IF;

(* ------------------------------------------------------------------------------------------------------------ *)
(* Capping Application Torque ISA-18.2 Alarm Tiers (Deadband = 0.050 Nm)                                        *)
(* ------------------------------------------------------------------------------------------------------------ *)
(* High-High Stripped Thread Rejection Alarm (3.50 Nm) *)
IF rFilteredTorque_Nm >= 3.500 THEN
    bAlarm_CappingTorq_HH := TRUE;
ELSIF rFilteredTorque_Nm <= (3.500 - rDeadband_Torque_Nm) THEN
    bAlarm_CappingTorq_HH := FALSE;
END_IF;

(* High Torque Warning Advisory (3.20 Nm) *)
IF rFilteredTorque_Nm >= 3.200 THEN
    bAlarm_CappingTorq_H := TRUE;
ELSIF rFilteredTorque_Nm <= (3.200 - rDeadband_Torque_Nm) THEN
    bAlarm_CappingTorq_H := FALSE;
END_IF;

(* Low Torque Warning Advisory (2.50 Nm) *)
IF rFilteredTorque_Nm <= 2.500 THEN
    bAlarm_CappingTorq_L := TRUE;
ELSIF rFilteredTorque_Nm >= (2.500 + rDeadband_Torque_Nm) THEN
    bAlarm_CappingTorq_L := FALSE;
END_IF;

(* Low-Low Loose Cap Rejection Alarm (2.20 Nm) *)
IF rFilteredTorque_Nm <= 2.200 THEN
    bAlarm_CappingTorq_LL := TRUE;
ELSIF rFilteredTorque_Nm >= (2.200 + rDeadband_Torque_Nm) THEN
    bAlarm_CappingTorq_LL := FALSE;
END_IF;

(* ------------------------------------------------------------------------------------------------------------ *)
(* Bulk Product Fluid Temperature ISA-18.2 Alarm Tiers (Deadband = 0.50 deg C)                                  *)
(* ------------------------------------------------------------------------------------------------------------ *)
(* Product Over-Temperature Critical Trip (28.00 deg C) *)
IF rLiquidProductTemp >= 28.00 THEN
    bAlarm_ProductTemp_HH := TRUE;
ELSIF rLiquidProductTemp <= (28.00 - rDeadband_Temp_degC) THEN
    bAlarm_ProductTemp_HH := FALSE;
END_IF;

(* Product High Temperature Warning Advisory (24.00 deg C) *)
IF rLiquidProductTemp >= 24.00 THEN
    bAlarm_ProductTemp_H := TRUE;
ELSIF rLiquidProductTemp <= (24.00 - rDeadband_Temp_degC) THEN
    bAlarm_ProductTemp_H := FALSE;
END_IF;

(* ------------------------------------------------------------------------------------------------------------ *)
(* Machine Vision Defect Flags                                                                                  *)
(* ------------------------------------------------------------------------------------------------------------ *)
IF ABS(rVisionCapSkewAngleActual) > 2.50 THEN
    bAlarm_VisionSkew_H := TRUE;
ELSE
    bAlarm_VisionSkew_H := FALSE;
END_IF;

IF ABS(rVisionCapHeightActual) > 1.80 THEN
    bAlarm_VisionHeight_HH := TRUE;
ELSE
    bAlarm_VisionHeight_HH := FALSE;
END_IF;

(* Evaluate Global Fault Lockout Tripping Conditions *)
IF bAlarm_HeaderPress_HH OR bAlarm_HeaderPress_LL OR bAlarm_ProductTemp_HH OR bTMR_CriticalFailTrip THEN
    bMonoblockFaulted := TRUE;
END_IF;

(* ------------------------------------------------------------------------------------------------------------ *)
(* Bit-Packed 32-Bit Telemetry Status Word Encoding                                                            *)
(* ------------------------------------------------------------------------------------------------------------ *)
dwSystemDiagnosticWord := 16#00000000;
IF bMonoblockReady             THEN dwSystemDiagnosticWord := dwSystemDiagnosticWord OR 16#00000001; END_IF;
IF bMonoblockRunning           THEN dwSystemDiagnosticWord := dwSystemDiagnosticWord OR 16#00000002; END_IF;
IF bMonoblockFaulted           THEN dwSystemDiagnosticWord := dwSystemDiagnosticWord OR 16#00000004; END_IF;
IF bHomingComplete             THEN dwSystemDiagnosticWord := dwSystemDiagnosticWord OR 16#00000008; END_IF;
IF bBottleInfeedIndexed        THEN dwSystemDiagnosticWord := dwSystemDiagnosticWord OR 16#00000010; END_IF;
IF bFastFillValveOpen          THEN dwSystemDiagnosticWord := dwSystemDiagnosticWord OR 16#00000020; END_IF;
IF bTrickleFillValveOpen       THEN dwSystemDiagnosticWord := dwSystemDiagnosticWord OR 16#00000040; END_IF;
IF bSniftVentValveOpen         THEN dwSystemDiagnosticWord := dwSystemDiagnosticWord OR 16#00000080; END_IF;
IF bCappingChuckGripEngage     THEN dwSystemDiagnosticWord := dwSystemDiagnosticWord OR 16#00000100; END_IF;
IF bDischargeDivertRejectPulse THEN dwSystemDiagnosticWord := dwSystemDiagnosticWord OR 16#00000200; END_IF;
IF bPT01_Healthy               THEN dwSystemDiagnosticWord := dwSystemDiagnosticWord OR 16#00000400; END_IF;
IF bPT02_Healthy               THEN dwSystemDiagnosticWord := dwSystemDiagnosticWord OR 16#00000800; END_IF;
IF bPT03_Healthy               THEN dwSystemDiagnosticWord := dwSystemDiagnosticWord OR 16#00001000; END_IF;
IF bTMR_SingleDegraded         THEN dwSystemDiagnosticWord := dwSystemDiagnosticWord OR 16#00002000; END_IF;
IF bTMR_CriticalFailTrip       THEN dwSystemDiagnosticWord := dwSystemDiagnosticWord OR 16#00004000; END_IF;
IF bCIP_ModeRequested          THEN dwSystemDiagnosticWord := dwSystemDiagnosticWord OR 16#00008000; END_IF;
(* Embed Active PackML State in High Byte *)
dwSystemDiagnosticWord := dwSystemDiagnosticWord OR SHL(INT_TO_DWORD(nPackMLCurrentState), 16);

(* ------------------------------------------------------------------------------------------------------------ *)
(* Bit-Packed 32-Bit ISA-18.2 Process Alarm Status Word Encoding                                                *)
(* ------------------------------------------------------------------------------------------------------------ *)
dwAlarmStatusWord_ISA18_2 := 16#00000000;
IF bAlarm_HeaderPress_HH THEN dwAlarmStatusWord_ISA18_2 := dwAlarmStatusWord_ISA18_2 OR 16#00000001; END_IF;
IF bAlarm_HeaderPress_H  THEN dwAlarmStatusWord_ISA18_2 := dwAlarmStatusWord_ISA18_2 OR 16#00000002; END_IF;
IF bAlarm_HeaderPress_L  THEN dwAlarmStatusWord_ISA18_2 := dwAlarmStatusWord_ISA18_2 OR 16#00000004; END_IF;
IF bAlarm_HeaderPress_LL THEN dwAlarmStatusWord_ISA18_2 := dwAlarmStatusWord_ISA18_2 OR 16#00000008; END_IF;
IF bAlarm_FillMass_HH    THEN dwAlarmStatusWord_ISA18_2 := dwAlarmStatusWord_ISA18_2 OR 16#00000010; END_IF;
IF bAlarm_FillMass_H     THEN dwAlarmStatusWord_ISA18_2 := dwAlarmStatusWord_ISA18_2 OR 16#00000020; END_IF;
IF bAlarm_FillMass_L     THEN dwAlarmStatusWord_ISA18_2 := dwAlarmStatusWord_ISA18_2 OR 16#00000040; END_IF;
IF bAlarm_FillMass_LL    THEN dwAlarmStatusWord_ISA18_2 := dwAlarmStatusWord_ISA18_2 OR 16#00000080; END_IF;
IF bAlarm_CappingTorq_HH THEN dwAlarmStatusWord_ISA18_2 := dwAlarmStatusWord_ISA18_2 OR 16#00000100; END_IF;
IF bAlarm_CappingTorq_H  THEN dwAlarmStatusWord_ISA18_2 := dwAlarmStatusWord_ISA18_2 OR 16#00000200; END_IF;
IF bAlarm_CappingTorq_L  THEN dwAlarmStatusWord_ISA18_2 := dwAlarmStatusWord_ISA18_2 OR 16#00000400; END_IF;
IF bAlarm_CappingTorq_LL THEN dwAlarmStatusWord_ISA18_2 := dwAlarmStatusWord_ISA18_2 OR 16#00000800; END_IF;
IF bAlarm_ProductTemp_HH THEN dwAlarmStatusWord_ISA18_2 := dwAlarmStatusWord_ISA18_2 OR 16#00001000; END_IF;
IF bAlarm_ProductTemp_H  THEN dwAlarmStatusWord_ISA18_2 := dwAlarmStatusWord_ISA18_2 OR 16#00002000; END_IF;
IF bAlarm_VisionSkew_H   THEN dwAlarmStatusWord_ISA18_2 := dwAlarmStatusWord_ISA18_2 OR 16#00004000; END_IF;
IF bAlarm_VisionHeight_HH THEN dwAlarmStatusWord_ISA18_2 := dwAlarmStatusWord_ISA18_2 OR 16#00008000; END_IF;
IF bCapStripDetected     THEN dwAlarmStatusWord_ISA18_2 := dwAlarmStatusWord_ISA18_2 OR 16#00010000; END_IF;
IF bLooseCapDetected     THEN dwAlarmStatusWord_ISA18_2 := dwAlarmStatusWord_ISA18_2 OR 16#00020000; END_IF;

(* ------------------------------------------------------------------------------------------------------------ *)
(* Bit-Packed 32-Bit Motion Cam Synchronization Diagnostic Word                                                 *)
(* ------------------------------------------------------------------------------------------------------------ *)
dwMotionCamDiagnosticWord := 16#00000000;
IF (rRotaryCarouselSpeedActual >= 9.80) AND (rRotaryCarouselSpeedActual <= 10.20) THEN
    dwMotionCamDiagnosticWord := dwMotionCamDiagnosticWord OR 16#00000001; (* Turret Speed Synchronized *)
END_IF;
IF bThreadEngagedSuccess THEN
    dwMotionCamDiagnosticWord := dwMotionCamDiagnosticWord OR 16#00000002; (* Spindle Thread Orient Synchronized *)
END_IF;
IF bTorqueRampComplete THEN
    dwMotionCamDiagnosticWord := dwMotionCamDiagnosticWord OR 16#00000004; (* Sealing Torque Synchronized *)
END_IF;
"""

def get_footer():
    return "END_FUNCTION_BLOCK"

def assemble_code():
    parts = [
        "FUNCTION_BLOCK FB_Packaging_LiquidMonoblock_RotaryFillAndSeal",
        get_header(),
        get_var_input(),
        get_var_output(),
        get_var(),
        get_preamble_and_phase0(),
        get_phase1_tmr_voting(),
        get_phase2_coriolis_and_filtering(),
        get_phase3_state_space(),
        get_phase4_mpc(),
        get_phase5_fsm(),
        get_phase6_alarms_and_status(),
        get_footer()
    ]
    return "\n".join(parts)

if __name__ == "__main__":
    code = assemble_code()
    print(f"Total Character Count: {len(code):,}")
