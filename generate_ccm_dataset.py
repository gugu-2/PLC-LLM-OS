# generate_ccm_dataset.py
import os
import sys
import json
import uuid
import re

def build_ccm_function_block():
    parts = []
    
    # -------------------------------------------------------------------------
    # PART 1: HEADER & SPECIFICATION
    # -------------------------------------------------------------------------
    parts.append("""FUNCTION_BLOCK FB_Metallurgy_ContinuousCasting_MoldLevelOscillation
(*
========================================================================================================================
LUMINA CYBER-PHYSICAL AUTOMATION ENGINE - SYNTHETIC DATASET ARCHITECT (V7 MAX-PERSONA)
PRINCIPAL AUTOMATION FELLOW & CYBER-PHYSICAL SYSTEMS CHAIR (75+ YEARS INDUSTRIAL BENCHMARK)
DOMAINS OF REPUTE: CONTINUOUS CASTING METALLURGY, HYDRODYNAMIC MOLD LEVEL CONTROL, NON-SINE OSCILLATION & M-EMS
========================================================================================================================
SYSTEM SPECIFICATION:
  - Commercial Sector: Heavy Mechanical Engineering & Metallurgy (Continuous Steel Billet / Bloom Casting)
  - Target Machine: Multi-Strand Billet Continuous Casting Machine (CCM) with Automated Mold Level Control (AMLC),
    Dynamic Non-Sinusoidal Hydraulic Mold Oscillation, and Mold Electromagnetic Stirring (M-EMS).
  - Target Function Block Name: FB_Metallurgy_ContinuousCasting_MoldLevelOscillation
  - Strand Physical Kinematics:
    * Billet Section Profile: 150 mm x 150 mm square billet (Cross-sectional Area A_mold = 0.0225 m2).
    * Casting Speed Operational Range: 0.00 to 3.20 [m/min] (Nominal Steady State = 2.20 [m/min]).
    * Tundish Working Capacity: 25.0 [t] gross molten steel head (Nominal ferrostatic head H_tundish = 0.85 to 1.15 [m]).
    * Liquid Steel Density: rho_steel = 7020.0 [kg/m3] at nominal superheat temperature (1540 [deg C]).
  - Primary Dynamic Subsystems & Physical Coupling:
    1. Automated Mold Level Control (AMLC):
       * High-speed proportional hydraulic servo cylinder regulating Submerged Entry Nozzle (SEN) stopper rod stroke.
       * Torricelli non-linear orifice discharge: Q_in = mu * A_sen(z_sr) * SQRT(2 * g * H_tundish) * (1.0 - f_clog).
       * Alumina deposition clogging factor (f_clog) and refractory erosion dynamic tracking via mass balance.
    2. Dynamic Non-Sinusoidal Hydraulic Mold Oscillation:
       * Dual servo-hydraulic vertical push-pull actuators oscillating the copper mold table.
       * Stroke amplitude: s = 4.0 to 10.0 [mm] peak-to-peak.
       * Oscillation frequency: f_osc = 1.2 to 4.5 [Hz], dynamically synchronous with casting speed (v_c).
       * Non-sinusoidal waveform modification factor: alpha = 0.20 to 0.35, targeting negative strip time t_N ~ 0.12 [s].
       * Friction force monitoring between copper mold wall and solidifying steel shell.
    3. Mold Electromagnetic Stirring (M-EMS):
       * 3-phase multi-pole internal mold stator coils generating rotating magnetic field (B_0 ~ 0.12 [T]).
       * Rotary Lorentz body force density: F_L = 0.5 * sigma * (omega_e - omega_steel) * B_0^2 * r.
       * Centrifugal parabolic meniscus vortex depression compensation.
    4. 2oo3 Triple Modular Redundancy (TMR) Sensor Suites:
       * Triplex Co-60 Radiometric Scintillation Mold Level Transmitters (ML_RAD_01, ML_RAD_02, ML_RAD_03).
       * Triplex High-Frequency Eddy-Current Meniscus Level Probes (ML_EDDY_01, ML_EDDY_02, ML_EDDY_03).
       * Triplex High-Response Stopper Cylinder LVDT Position Encoders (LVDT_01, LVDT_02, LVDT_03).
       * Pairwise discrepancy integration timers and bumpless degradation (Triplex -> Duplex -> Simplex -> Safe Lockout).
    5. Receding-Horizon Model Predictive Control (MPC):
       * 4x4 Discrete state-space matrices A, B, C, D explicitly multiplied: x[k+1] = A*x[k] + B*u[k].
       * Prediction horizon N = 6 with quadratic cost matrices Q, R, P.
       * Unrolled forward trajectory, backward adjoint costate recursion (lambda_k), and Projected Gradient Descent (PGD)
         with servovalve slew rate limits and wave sloshing anti-overflow boundaries.
    6. PackML Compliant 14-Stage Deterministic Finite State Machine:
       * Comprehensive production lifecycle handling Dummy Bar Insertion, Tundish Soak, Ladle Open, Radiometric Onset,
         Auto-AMLC Engage, Withdrawal Speed Ramp, Non-Sine Oscillation Ramp, M-EMS Energization, Steady Casting,
         Flying Ladle Exchange, Tundish Drain Runout, Dummy Bar Disconnect, Torch Cutting Sync, and BPS Emergency Gate Drop.
    7. ISA-18.2 Multi-Tier Alarms & 32-Bit Bit-Packed Words:
       * Meniscus level HH, H, L, LL with 0.5 mm deadband hysteresis, Breakout Prediction System (BPS) sticker alarm,
         cooling water flow LL, cooling water delta T HH, stopper hunting alarm, HPU pressure loss, and bit-packed status words.
========================================================================================================================
*)
VAR_INPUT
    (* Master Automation Supervisory Permissives & Safety Circuits *)
    bMasterAutoPermissive             : BOOL := FALSE;    (* Global CCM Strand Automation Master Run Permissive [BOOL] *)
    bEmergencyStop_NC                 : BOOL := TRUE;     (* Dual-Channel Safety E-Stop Circuit Normally Closed [BOOL] *)
    bSafetyGatesClosed_NC             : BOOL := TRUE;     (* Mold Casting Floor Safety Enclosure Interlock Doors [BOOL] *)
    bLadleSlideGateOpen               : BOOL := FALSE;    (* Ladle Shroud Slide Gate Hydraulic Cylinder Open Telemetry [BOOL] *)
    bBreakoutDetected_BPS             : BOOL := FALSE;    (* Breakout Prediction System Copper Mold Thermocouple Inversion Alarm [BOOL] *)
    
    (* Tundish Metallurgical Sensors & Hydraulic Telemetry *)
    rTundishSteelWeight_t             : REAL := 0.0;      (* Tundish Load Cell Measured Gross Liquid Steel Weight [t] *)
    rTundishSteelTemp_C               : REAL := 1540.0;   (* Tundish Immersion Thermocouple Steel Superheat Temperature [deg C] *)
    rTundishStopperPressure_bar       : REAL := 160.0;    (* Stopper Rod Hydraulic Servo Valve Supply Pressure [bar] *)
    rTundishArgonFlow_Lpm             : REAL := 6.5;      (* Stopper Rod Refractory Nose Argon Gas Purge Flow Rate [L/min] *)
    rTundishArgonBackPress_bar        : REAL := 2.8;      (* Stopper Rod Argon Gas Purge Line Back-Pressure [bar] *)
    
    (* 2oo3 Triple Modular Redundancy (TMR) Radiometric Scintillation Mold Level Sensors *)
    rRadiometricMoldLevel_CH1         : REAL := 0.0;      (* Co-60 Radiometric Scintillation Mold Level Channel 1 [mm] *)
    rRadiometricMoldLevel_CH2         : REAL := 0.0;      (* Co-60 Radiometric Scintillation Mold Level Channel 2 [mm] *)
    rRadiometricMoldLevel_CH3         : REAL := 0.0;      (* Co-60 Radiometric Scintillation Mold Level Channel 3 [mm] *)
    
    (* 2oo3 Triple Modular Redundancy (TMR) High-Frequency Eddy-Current Meniscus Probes *)
    rEddyCurrentMoldLevel_CH1         : REAL := 0.0;      (* High-Frequency Eddy-Current Meniscus Level Channel 1 [mm] *)
    rEddyCurrentMoldLevel_CH2         : REAL := 0.0;      (* High-Frequency Eddy-Current Meniscus Level Channel 2 [mm] *)
    rEddyCurrentMoldLevel_CH3         : REAL := 0.0;      (* High-Frequency Eddy-Current Meniscus Level Channel 3 [mm] *)
    
    (* 2oo3 Triple Modular Redundancy (TMR) Stopper Rod Hydraulic Cylinder LVDTs *)
    rStopperLVDT_CH1                  : REAL := 0.0;      (* Stopper Rod Actuator Hydraulic Cylinder LVDT Channel 1 [mm] *)
    rStopperLVDT_CH2                  : REAL := 0.0;      (* Stopper Rod Actuator Hydraulic Cylinder LVDT Channel 2 [mm] *)
    rStopperLVDT_CH3                  : REAL := 0.0;      (* Stopper Rod Actuator Hydraulic Cylinder LVDT Channel 3 [mm] *)
    
    (* Mold Meniscus Level & Casting Speed Setpoints *)
    rTargetMoldLevel_mm               : REAL := -100.0;   (* Mold Meniscus Target Level Below Mold Top Edge Setpoint [mm] *)
    rTargetCastingSpeed_mpm           : REAL := 2.20;     (* Target Billet Strand Withdrawal Speed Setpoint [m/min] *)
    
    (* Mold Primary Copper Cooling Water Circuit Telemetry *)
    rMoldCoolingWaterFlow_Lpm         : REAL := 2400.0;   (* Primary Mold Copper Jacket Cooling Water Flow Rate [L/min] *)
    rMoldCoolingWaterPress_bar        : REAL := 9.5;      (* Primary Mold Copper Jacket Cooling Water Supply Pressure [bar] *)
    rMoldCoolingWaterInTemp_C         : REAL := 28.5;     (* Mold Copper Cooling Water Infeed Supply Temperature [deg C] *)
    rMoldCoolingWaterOutTemp_C        : REAL := 35.0;     (* Mold Copper Cooling Water Discharge Temperature [deg C] *)
    
    (* Mold Hydraulic Oscillation Table Telemetry & Setpoints *)
    rOscillationHydraulicPress_bar    : REAL := 180.0;    (* Mold Hydraulic Oscillation Cylinder Manifold Pressure [bar] *)
    rOscillationStrokeTarget_mm       : REAL := 6.0;      (* Mold Oscillation Peak-to-Peak Stroke Amplitude [mm] *)
    rOscillationNonSinusoidalFactor   : REAL := 0.25;     (* Non-Sinusoidal Waveform Distortion Modification Alpha Factor [-] *)
    rMoldTableLVDT_ActualPos_mm       : REAL := 0.0;      (* Mold Table Actual Vertical Displacement from Frame LVDT [mm] *)
    
    (* Mold Electromagnetic Stirring (M-EMS) Inverter Telemetry & Targets *)
    rEMS_CoilCurrentActual_A          : REAL := 0.0;      (* M-EMS 3-Phase Mold Electromagnetic Stirring Active Current [A] *)
    rEMS_TargetCurrent_A              : REAL := 380.0;    (* M-EMS Nominal Electromagnetic Stirring Current Setpoint [A] *)
    rEMS_Frequency_Hz                 : REAL := 4.5;      (* M-EMS Inverter Stator Drive Magnetic Field Frequency [Hz] *)
    rEMS_CoilTemp_C                   : REAL := 42.0;     (* M-EMS Stator Winding Internal RTD Temperature [deg C] *)
    
    (* Operator Commands & Deterministic Scan Interval *)
    bResetFaultLatches                : BOOL := FALSE;    (* Operator Master Diagnostic Latch Reset Command [BOOL] *)
    rCycleTimeDelta_s                 : REAL := 0.002;    (* Deterministic Cyclic Execution Task Period Interval [s] *)
END_VAR
VAR_OUTPUT
    (* Continuous Casting Machine Master Operational Status *)
    bCCM_StrandReady                  : BOOL := FALSE;    (* Strand Machine Ready for Liquid Steel Auto-Start [BOOL] *)
    bCCM_StrandCastingActive          : BOOL := FALSE;    (* Strand in Continuous Casting Auto Production [BOOL] *)
    bCCM_StrandEmergencyTrip          : BOOL := FALSE;    (* Strand Emergency Trip / Auto-Emergency Shutter Cutoff [BOOL] *)
    nPackMLCastingState               : INT := 0;         (* Deterministic 14-Stage PackML Finite State Machine State Index [INT] *)
    
    (* Stopper Rod Hydraulic Servo Actuator Commands *)
    rStopperServovalveCmd_mA          : REAL := 0.0;      (* Stopper Rod Hydraulic High-Response Servovalve Current Command [-40..+40 mA] *)
    rStopperCylinderTargetPos_mm      : REAL := 0.0;      (* Stopper Rod Hydraulic Cylinder Position Demand [mm] *)
    
    (* Mold Hydraulic Oscillation Table Servovalve Commands *)
    rOscillationServovalveCmd_mA      : REAL := 0.0;      (* Mold Hydraulic Oscillation Table Servovalve Drive Command [-40..+40 mA] *)
    rOscillationTableVelocity_mms     : REAL := 0.0;      (* Instantaneous Mold Table Velocity Command [mm/s] *)
    rOscillationTablePosition_mm      : REAL := 0.0;      (* Instantaneous Mold Table Vertical Position Command [mm] *)
    
    (* Strand Pinch Roll Withdrawal Drive Velocity Command *)
    rStrandWithdrawalSpeedCmd_mpm     : REAL := 0.0;      (* Pinch Roll / Withdrawal Drive Casting Speed Command [m/min] *)
    
    (* Mold Electromagnetic Stirring Inverter Demands *)
    rEMS_DriveFrequencyCmd_Hz         : REAL := 0.0;      (* M-EMS Inverter Excitation Frequency Demand [Hz] *)
    rEMS_CurrentSetpointCmd_A         : REAL := 0.0;      (* M-EMS Inverter Stator Phase Current Amplitude Demand [A] *)
    
    (* Emergency Safety Actuation & Machine Interlocking *)
    bEmergencyShutoffGateDrop         : BOOL := FALSE;    (* Hydraulic Spring-Loaded Emergency Cutoff Knife Gate Release [BOOL] *)
    bDummyBarDisconnectCmd            : BOOL := FALSE;    (* Hydraulic Pinch Roll Dummy Bar Mechanical Disconnection Latch [BOOL] *)
    bTorchCuttingSyncPulse            : BOOL := FALSE;    (* Billet Strand Flying Torch Cutting Carriage Clamping Strobe [BOOL] *)
    
    (* Arbitrated Meniscus & Cylinder Telemetry *)
    rVotedMeniscusLevel_mm            : REAL := 0.0;      (* Voted Mold Meniscus Level from 2oo3 Sensor TMR Matrix [mm] *)
    rVotedStopperStroke_mm            : REAL := 0.0;      (* Voted Stopper Cylinder Stroke from 2oo3 LVDT Matrix [mm] *)
    
    (* Metallurgical Process Analytical States *)
    rEstimatedAluminaCloggingFactor   : REAL := 0.0;      (* Real-Time Estimated SEN Alumina Deposition Clogging Ratio [%] *)
    rNegativeStripTime_s              : REAL := 0.0;      (* Calculated Dynamic Mold Oscillation Negative Strip Time [s] *)
    rNegativeStripRatio_pct           : REAL := 0.0;      (* Dynamic Mold Oscillation Negative Strip Ratio [%] *)
    rMoldFrictionForce_kN             : REAL := 0.0;      (* Calculated Dynamic Copper Mold Friction Shear Force [kN] *)
    rMeniscusVortexDepression_mm      : REAL := 0.0;      (* M-EMS Meniscus Center Parabolic Vortex Depression Depth [mm] *)
    
    (* Bit-Packed 32-Bit Industrial Diagnostic Words *)
    dwStatusWord                      : DWORD := 16#00000000; (* 32-Bit Bit-Packed Continuous Casting Machine Operational Status [DWORD] *)
    dwAlarmWord1                      : DWORD := 16#00000000; (* 32-Bit Bit-Packed Primary Process & Sensor Discrepancy Alarms [DWORD] *)
    dwAlarmWord2                      : DWORD := 16#00000000; (* 32-Bit Bit-Packed Safety Interlock, BPS & Thermal Trips [DWORD] *)
END_VAR
VAR
    (* ============================================================================================================ *)
    (* INTERNAL CYBER-PHYSICAL STATE-SPACE & MPC OPTIMIZATION MATRICES (4x4 SYSTEM ARCHITECTURE)                   *)
    (* ============================================================================================================ *)
    (* State Vector: x = [e_h     (Meniscus level error [mm] = h_actual - h_setpoint),                             *)
    (*                    z_sr    (Stopper rod hydraulic cylinder stroke [mm]),                                     *)
    (*                    v_osc   (Mold oscillation table vertical velocity [mm/s]),                                *)
    (*                    v_c     (Strand withdrawal casting speed [m/min])]                                        *)
    (* Control Vector: u = [i_sr    (Stopper servovalve drive current [-40..+40 mA]),                               *)
    (*                      i_osc   (Mold table oscillation hydraulic servovalve current [-40..+40 mA]),            *)
    (*                      v_wd    (Withdrawal drive speed setpoint demand [m/min]),                               *)
    (*                      i_ems   (M-EMS inverter stator current setpoint [A])]                                   *)
    
    aA : ARRAY[0..3, 0..3] OF REAL; (* Discrete State Transition Matrix A (4x4) *)
    aB : ARRAY[0..3, 0..3] OF REAL; (* Control Input Coupling Matrix B (4x4) *)
    aC : ARRAY[0..3, 0..3] OF REAL; (* State Output Observation Matrix C (4x4) *)
    aD : ARRAY[0..3, 0..3] OF REAL; (* Direct Feedforward Transmission Matrix D (4x4) *)
    
    (* Receding-Horizon Model Predictive Control (MPC) Weighting Matrices *)
    aQ : ARRAY[0..3, 0..3] OF REAL; (* State Deviation Tracking Cost Matrix Q (4x4) *)
    aR : ARRAY[0..3, 0..3] OF REAL; (* Actuator Effort Energy Penalty Matrix R (4x4) *)
    aP : ARRAY[0..3, 0..3] OF REAL; (* Terminal Cost Riccati Bound Matrix P (4x4) *)
    
    (* MPC Horizon Prediction Trajectory Vectors (Horizon N = 6) *)
    aX_traj_0 : ARRAY[0..3] OF REAL; (* State Trajectory Step 0 (Initial Condition x[k]) *)
    aX_traj_1 : ARRAY[0..3] OF REAL; (* State Trajectory Step 1 *)
    aX_traj_2 : ARRAY[0..3] OF REAL; (* State Trajectory Step 2 *)
    aX_traj_3 : ARRAY[0..3] OF REAL; (* State Trajectory Step 3 *)
    aX_traj_4 : ARRAY[0..3] OF REAL; (* State Trajectory Step 4 *)
    aX_traj_5 : ARRAY[0..3] OF REAL; (* State Trajectory Step 5 *)
    aX_traj_6 : ARRAY[0..3] OF REAL; (* State Trajectory Step 6 (Terminal State) *)
    
    aX_ref    : ARRAY[0..3] OF REAL; (* Desired Target State Trajectory Vector x_ref *)
    
    aU_traj_0 : ARRAY[0..3] OF REAL; (* Control Input Vector Step 0 (Active Cycle u[k]) *)
    aU_traj_1 : ARRAY[0..3] OF REAL; (* Control Input Vector Step 1 *)
    aU_traj_2 : ARRAY[0..3] OF REAL; (* Control Input Vector Step 2 *)
    aU_traj_3 : ARRAY[0..3] OF REAL; (* Control Input Vector Step 3 *)
    aU_traj_4 : ARRAY[0..3] OF REAL; (* Control Input Vector Step 4 *)
    aU_traj_5 : ARRAY[0..3] OF REAL; (* Control Input Vector Step 5 *)
    
    aU_prev   : ARRAY[0..3] OF REAL; (* Stored Control Vector from Prior Cyclic Scan u[k-1] *)
    
    (* Backward Adjoint Costate Vectors lambda_k *)
    aLambda_0 : ARRAY[0..3] OF REAL; (* Costate Vector Step 0 *)
    aLambda_1 : ARRAY[0..3] OF REAL; (* Costate Vector Step 1 *)
    aLambda_2 : ARRAY[0..3] OF REAL; (* Costate Vector Step 2 *)
    aLambda_3 : ARRAY[0..3] OF REAL; (* Costate Vector Step 3 *)
    aLambda_4 : ARRAY[0..3] OF REAL; (* Costate Vector Step 4 *)
    aLambda_5 : ARRAY[0..3] OF REAL; (* Costate Vector Step 5 *)
    aLambda_6 : ARRAY[0..3] OF REAL; (* Terminal Costate Vector Step 6 = P * (x[6] - x_ref) *)
    
    (* Control Objective Gradient Vectors grad_J_u *)
    aGrad_0   : ARRAY[0..3] OF REAL; (* Control Gradient at Horizon Step 0 *)
    aGrad_1   : ARRAY[0..3] OF REAL; (* Control Gradient at Horizon Step 1 *)
    aGrad_2   : ARRAY[0..3] OF REAL; (* Control Gradient at Horizon Step 2 *)
    aGrad_3   : ARRAY[0..3] OF REAL; (* Control Gradient at Horizon Step 3 *)
    aGrad_4   : ARRAY[0..3] OF REAL; (* Control Gradient at Horizon Step 4 *)
    aGrad_5   : ARRAY[0..3] OF REAL; (* Control Gradient at Horizon Step 5 *)
    
    (* Physical Actuation Boundaries & Dynamic Rate Slew Limiters *)
    aU_min       : ARRAY[0..3] OF REAL; (* Lower Box Actuation Clamping Boundaries *)
    aU_max       : ARRAY[0..3] OF REAL; (* Upper Box Actuation Clamping Boundaries *)
    aDeltaU_max  : ARRAY[0..3] OF REAL; (* Maximum Dynamic Slew Rate per 2.0 ms Cycle *)
    rMPC_StepSizeGamma : REAL := 0.0085; (* Projected Gradient Descent Learning Rate Step Size *)
    rMPC_TotalCost     : REAL := 0.0;    (* Total Evaluated Horizon Quadratic Objective Value J *)
    rPredictedMeniscusMax_mm : REAL := 0.0; (* Peak Predicted Meniscus Elevation Over Horizon [mm] *)
    rPredictedMeniscusMin_mm : REAL := 0.0; (* Lowest Predicted Meniscus Depression Over Horizon [mm] *)
    
    (* ============================================================================================================ *)
    (* 2oo3 TRIPLE MODULAR REDUNDANCY (TMR) DISCREPANCY & HEALTH MONITORING STRUCTURES                              *)
    (* ============================================================================================================ *)
    (* Radiometric Mold Level Triplet (Co-60 / Cs-137 Scintillation) *)
    rDiff_Rad_12             : REAL := 0.0;      (* Absolute Discrepancy RAD-1 vs RAD-2 [mm] *)
    rDiff_Rad_23             : REAL := 0.0;      (* Absolute Discrepancy RAD-2 vs RAD-3 [mm] *)
    rDiff_Rad_31             : REAL := 0.0;      (* Absolute Discrepancy RAD-3 vs RAD-1 [mm] *)
    rTimer_Rad_Discrep_12_ms : REAL := 0.0;      (* Persistence Integrator RAD-1 vs RAD-2 [ms] *)
    rTimer_Rad_Discrep_23_ms : REAL := 0.0;      (* Persistence Integrator RAD-2 vs RAD-3 [ms] *)
    rTimer_Rad_Discrep_31_ms : REAL := 0.0;      (* Persistence Integrator RAD-3 vs RAD-1 [ms] *)
    bRad01_Healthy           : BOOL := TRUE;     (* Radiometric Transmitter Channel 1 Health Status [BOOL] *)
    bRad02_Healthy           : BOOL := TRUE;     (* Radiometric Transmitter Channel 2 Health Status [BOOL] *)
    bRad03_Healthy           : BOOL := TRUE;     (* Radiometric Transmitter Channel 3 Health Status [BOOL] *)
    bRad_DegradedDuplex      : BOOL := FALSE;    (* Radiometric Suite Operating in Degraded Duplex Mode [BOOL] *)
    bRad_CriticalTrip        : BOOL := FALSE;    (* Radiometric Suite Total Channel Lockout Alarm [BOOL] *)
    rVotedRadLevel_mm        : REAL := 0.0;      (* Arbitrated Radiometric Meniscus Elevation [mm] *)
    
    (* High-Frequency Eddy-Current Mold Level Triplet *)
    rDiff_Eddy_12            : REAL := 0.0;      (* Absolute Discrepancy EDDY-1 vs EDDY-2 [mm] *)
    rDiff_Eddy_23            : REAL := 0.0;      (* Absolute Discrepancy EDDY-2 vs EDDY-3 [mm] *)
    rDiff_Eddy_31            : REAL := 0.0;      (* Absolute Discrepancy EDDY-3 vs EDDY-1 [mm] *)
    rTimer_Eddy_Discrep_12_ms: REAL := 0.0;      (* Persistence Integrator EDDY-1 vs EDDY-2 [ms] *)
    rTimer_Eddy_Discrep_23_ms: REAL := 0.0;      (* Persistence Integrator EDDY-2 vs EDDY-3 [ms] *)
    rTimer_Eddy_Discrep_31_ms: REAL := 0.0;      (* Persistence Integrator EDDY-3 vs EDDY-1 [ms] *)
    bEddy01_Healthy          : BOOL := TRUE;     (* Eddy-Current Sensor Channel 1 Health Status [BOOL] *)
    bEddy02_Healthy          : BOOL := TRUE;     (* Eddy-Current Sensor Channel 2 Health Status [BOOL] *)
    bEddy03_Healthy          : BOOL := TRUE;     (* Eddy-Current Sensor Channel 3 Health Status [BOOL] *)
    bEddy_DegradedDuplex     : BOOL := FALSE;    (* Eddy-Current Suite Operating in Degraded Duplex Mode [BOOL] *)
    bEddy_CriticalTrip       : BOOL := FALSE;    (* Eddy-Current Suite Total Channel Lockout Alarm [BOOL] *)
    rVotedEddyLevel_mm       : REAL := 0.0;      (* Arbitrated Eddy-Current Meniscus Elevation [mm] *)
    
    (* Stopper Hydraulic Cylinder Position LVDT Triplet *)
    rDiff_LVDT_12            : REAL := 0.0;      (* Absolute Discrepancy LVDT-1 vs LVDT-2 [mm] *)
    rDiff_LVDT_23            : REAL := 0.0;      (* Absolute Discrepancy LVDT-2 vs LVDT-3 [mm] *)
    rDiff_LVDT_31            : REAL := 0.0;      (* Absolute Discrepancy LVDT-3 vs LVDT-1 [mm] *)
    rTimer_LVDT_Discrep_12_ms: REAL := 0.0;      (* Persistence Integrator LVDT-1 vs LVDT-2 [ms] *)
    rTimer_LVDT_Discrep_23_ms: REAL := 0.0;      (* Persistence Integrator LVDT-2 vs LVDT-3 [ms] *)
    rTimer_LVDT_Discrep_31_ms: REAL := 0.0;      (* Persistence Integrator LVDT-3 vs LVDT-1 [ms] *)
    bLVDT01_Healthy          : BOOL := TRUE;     (* Hydraulic Cylinder LVDT Channel 1 Health Status [BOOL] *)
    bLVDT02_Healthy          : BOOL := TRUE;     (* Hydraulic Cylinder LVDT Channel 2 Health Status [BOOL] *)
    bLVDT03_Healthy          : BOOL := TRUE;     (* Hydraulic Cylinder LVDT Channel 3 Health Status [BOOL] *)
    bLVDT_DegradedDuplex     : BOOL := FALSE;    (* Cylinder LVDT Suite Operating in Degraded Duplex Mode [BOOL] *)
    bLVDT_CriticalTrip       : BOOL := FALSE;    (* Cylinder LVDT Suite Total Channel Lockout Alarm [BOOL] *)
    
    (* Multi-Sensor Cross-Fading Weighting & Fusion *)
    rBlendingWeightEddy      : REAL := 0.0;      (* Dynamic Weighting Factor for Eddy Sensor Fusion (0.0 to 1.0) [-] *)
    rTMR_DiscrepancyLimit_Rad : REAL := 3.50;    (* Allowable Radiometric Channel Deviation Threshold [mm] *)
    rTMR_DiscrepancyLimit_Eddy: REAL := 2.50;    (* Allowable Eddy-Current Channel Deviation Threshold [mm] *)
    rTMR_DiscrepancyLimit_LVDT: REAL := 1.00;    (* Allowable Stopper Cylinder LVDT Deviation Threshold [mm] *)
    rTMR_TripPersistence_ms  : REAL := 250.0;    (* Sustained Discrepancy Fault Lockout Window [ms] *)
    
    (* ============================================================================================================ *)
    (* FIRST-PRINCIPLES METALLURGICAL HYDRODYNAMICS, TORRICELLI SEN FLOW & ALUMINA CLOGGING                         *)
    (* ============================================================================================================ *)
    rFerrostaticHead_m        : REAL := 1.05;     (* Computed Liquid Steel Ferrostatic Head in Tundish [m] *)
    rTundishCrossSection_m2   : REAL := 3.45;     (* Working Tundish Molten Steel Pool Surface Area [m2] *)
    rSEN_BoreDiameter_m       : REAL := 0.065;    (* Submerged Entry Nozzle Internal Bore Diameter [m] *)
    rSEN_PortDischargeAngle_deg: REAL := 15.0;   (* Submerged Entry Nozzle Downward Port Discharge Angle [deg] *)
    rSEN_DischargeCoefficient : REAL := 0.62;     (* Orifice Contraction & Discharge Flow Coefficient mu [-] *)
    rSEN_EffectiveArea_m2     : REAL := 0.0;      (* Dynamic Effective Throttle Port Opening Flow Area [m2] *)
    rTheoreticalTorricelliFlow_m3s: REAL := 0.0;  (* Theoretical Unclogged Torricelli Volume Inflow Rate [m3/s] *)
    rEstimatedInflow_m3s      : REAL := 0.0;      (* Real-Time Estimated Liquid Steel Inflow from Mass Balance [m3/s] *)
    rMeasuredOutflow_m3s      : REAL := 0.0;      (* Strand Solidification Withdrawal Volumetric Outflow [m3/s] *)
    rMeniscusLevelDerivative_mms: REAL := 0.0;    (* Numerically Differentiated Meniscus Rate of Rise/Fall [mm/s] *)
    rPrevMeniscusLevel_mm     : REAL := -100.0;   (* Meniscus Elevation at Prior Cyclic Scan for Derivative [mm] *)
    rAluminaCloggingRaw       : REAL := 0.0;      (* Unfiltered Instantaneous SEN Flow Restriction Ratio [-] *)
    rAluminaCloggingFiltered  : REAL := 0.0;      (* 1st-Order Low-Pass Filtered Alumina Clogging Factor [-] *)
    rBilletCrossSectionArea_m2: REAL := 0.0225;   (* 150 mm x 150 mm Square Billet Section Area [m2] *)
    
    (* ============================================================================================================ *)
    (* DYNAMIC NON-SINUSOIDAL HYDRAULIC MOLD OSCILLATION KINEMATICS & FRICTION MONITORING                           *)
    (* ============================================================================================================ *)
    rOscillationPhase_rad     : REAL := 0.0;      (* Continuous Running Oscillation Cycle Phase Angle [rad] *)
    rOscillationFrequency_Hz  : REAL := 2.20;     (* Dynamic Synchronous Mold Oscillation Cycle Frequency [Hz] *)
    rOscillationStroke_mm     : REAL := 6.00;     (* Active Peak-to-Peak Hydraulic Mold Stroke Length [mm] *)
    rOscillationAlpha         : REAL := 0.25;     (* Non-Sinusoidal Waveform Asymmetry Modification Factor [-] *)
    rTargetTableVelocity_mms  : REAL := 0.0;      (* Dynamic Profile Computed Vertical Mold Table Velocity [mm/s] *)
    rTargetTablePosition_mm   : REAL := 0.0;      (* Dynamic Profile Computed Vertical Mold Table Position [mm] *)
    rOscCycleTime_s           : REAL := 0.45;     (* Single Full Mold Oscillation Cycle Period Interval [s] *)
    rNegativeStripAccumulator_s: REAL := 0.0;     (* Real-Time Accumulated Negative Strip Duration per Cycle [s] *)
    rOscTableAcceleration_mms2: REAL := 0.0;      (* Mold Table Kinematic Inertial Acceleration Demand [mm/s2] *)
    rMoldInertiaMass_kg       : REAL := 1850.0;   (* Copper Mold, Jacket & Water Mass Inertial Weight [kg] *)
    rMoldHydraulicActuatorForce_kN: REAL := 0.0;  (* Total Measured Hydraulic Push-Pull Actuator Force [kN] *)
    rCalculatedMoldFriction_kN: REAL := 0.0;      (* Real-Time Copper-Shell Dynamic Interfacial Friction Shear [kN] *)
    bInNegativeStripZone      : BOOL := FALSE;    (* Flag: Mold Downward Velocity Exceeds Strand Casting Speed [BOOL] *)
    
    (* ============================================================================================================ *)
    (* MOLD ELECTROMAGNETIC STIRRING (M-EMS) LORENTZ BODY FORCE & MENISCUS SUPPRESSION                             *)
    (* ============================================================================================================ *)
    rLorentzForceDensity_Npm3 : REAL := 0.0;      (* Mean Rotary Azimuthal Lorentz Body Force Density [N/m3] *)
    rSteelSwirlVelocity_rads  : REAL := 0.0;      (* Estimated Liquid Steel Core Rotational Angular Velocity [rad/s] *)
    rEMS_SlipFrequency_rads   : REAL := 0.0;      (* Electromagnetic Slip Velocity Between Stator Field & Steel [rad/s] *)
    rMagneticFluxDensity_T    : REAL := 0.12;     (* Instantaneous Air-Gap Peak Magnetic Flux Density [T] *)
    rElectricalConductivity_Sm: REAL := 714000.0; (* Molten Liquid Steel Bulk Electrical Conductivity at 1540 C [S/m] *)
    rMoldCoreHydraulicRadius_m: REAL := 0.065;    (* Equivalent In-Mold Billet Cross-Section Hydraulic Radius [m] *)
    
    (* ============================================================================================================ *)
    (* DETERMINISTIC PACKML FINITE STATE MACHINE (14-STAGE LIFECYCLE REPERTOIRE)                                    *)
    (* ============================================================================================================ *)
    nFSM_ActiveState          : INT := 1;         (* PackML Active Production State Index (1 to 14) [INT] *)
    nFSM_PriorState           : INT := 0;         (* Diagnostic Prior State Memory Index [INT] *)
    rFSM_StateDwellTimer_s    : REAL := 0.0;      (* Elapsed Dwell Time Integrator in Active State [s] *)
    bStateFirstScan           : BOOL := TRUE;     (* One-Shot Transition Strobe on Entering New State [BOOL] *)
    rDummyBarInsertedDwell_s  : REAL := 0.0;      (* Dwell Integrator for Starter Bar Packing Verification [s] *)
    rTundishSoakTimer_s       : REAL := 0.0;      (* Tundish Refractory Preheating Dwell Integrator [s] *)
    rLadleFillTimer_s         : REAL := 0.0;      (* Ladle Shroud Steel Transfer Gross Head Integrator [s] *)
    rSteelFillDwell_s         : REAL := 0.0;      (* Initial Meniscus Rise & Chill Freezing Soak Integrator [s] *)
    rWithdrawalRampTimer_s    : REAL := 0.0;      (* Pinch Roll Acceleration Rate Profiling Integrator [s] *)
    rOscillationRampTimer_s   : REAL := 0.0;      (* Hydraulic Mold Oscillation Synchronization Ramp Integrator [s] *)
    rEMS_RampTimer_s          : REAL := 0.0;      (* M-EMS Magnetic Field Soft-Start Current Ramp Integrator [s] *)
    rFlyingExchangeTimer_s    : REAL := 0.0;      (* Flying Ladle Turret Turnaround Speed Throttling Integrator [s] *)
    rTailRunoutTimer_s        : REAL := 0.0;      (* Tundish Drain Cap & Tail Solidification Runout Integrator [s] *)
    rTorchCutPulseTimer_ms    : REAL := 0.0;      (* Flying Oxy-Gas Torch Clamping Pulse Strobe Duration [ms] *)
    rBilletCutLengthCounter_mm: REAL := 0.0;      (* Integrated Billet Strand Solidified Length Tracking [mm] *)
    rBilletPresetCutLength_mm : REAL := 6000.0;   (* Prescribed Standard Billet Discharge Cut Length [mm] *)
    
    (* ============================================================================================================ *)
    (* ISA-18.2 MULTI-TIER ALARMS, DEADBANDS & ESCALATION REGISTERS                                                 *)
    (* ============================================================================================================ *)
    (* Mold Meniscus Level Deviations (Deadband = 0.50 mm) *)
    bAlarm_Level_HH           : BOOL := FALSE;    (* High-High Meniscus Emergency Trip (Level Error > +8.0 mm) [BOOL] *)
    bAlarm_Level_H            : BOOL := FALSE;    (* High Meniscus Warning Advisory (Level Error > +3.0 mm) [BOOL] *)
    bAlarm_Level_L            : BOOL := FALSE;    (* Low Meniscus Warning Advisory (Level Error < -3.0 mm) [BOOL] *)
    bAlarm_Level_LL           : BOOL := FALSE;    (* Low-Low Meniscus Emergency Trip (Level Error < -8.0 mm) [BOOL] *)
    rDeadband_Level_mm        : REAL := 0.50;     (* Mold Meniscus Level Hysteresis Deadband [mm] *)
    
    (* Breakout Prediction System (BPS) Thermocouple Sticker Inversion *)
    bAlarm_BPS_StickerTrip    : BOOL := FALSE;    (* BPS Sticker Inversion Breakout Emergency Trip [BOOL] *)
    
    (* Primary Copper Mold Cooling Circuit Alarms (Deadband = 50 L/min, 0.50 C) *)
    bAlarm_CoolingWaterFlow_LL: BOOL := FALSE;    (* Primary Copper Mold Cooling Flow Low-Low Trip (Flow < 1800 L/min) [BOOL] *)
    bAlarm_CoolingWaterFlow_L : BOOL := FALSE;    (* Primary Copper Mold Cooling Flow Low Warning (Flow < 2100 L/min) [BOOL] *)
    bAlarm_CoolingWaterDeltaT_HH: BOOL := FALSE;  (* Mold Cooling Delta-T High-High Thermal Overload (DeltaT > 9.5 C) [BOOL] *)
    bAlarm_CoolingWaterDeltaT_H : BOOL := FALSE;  (* Mold Cooling Delta-T High Warning (DeltaT > 8.0 C) [BOOL] *)
    rDeadband_Flow_Lpm        : REAL := 50.0;     (* Cooling Water Flow Hysteresis Deadband [L/min] *)
    rDeadband_DeltaT_C        : REAL := 0.50;     (* Cooling Water Temperature Differential Deadband [deg C] *)
    
    (* Stopper Hydraulic Servovalve Dynamic Hunting & Wear Detection *)
    bAlarm_StopperHunting_H   : BOOL := FALSE;    (* Excessive Stopper Servovalve Dynamic Hunting Advisory [BOOL] *)
    rStopperTravelSum_mm      : REAL := 0.0;      (* Cumulative Stopper Rod Stroke Movement in 1.0 s Window [mm] *)
    rStopperReversalCount     : INT := 0;         (* Directional Reversal Counter within Sliding Window [-] *)
    rStopperHuntingTimer_s    : REAL := 0.0;      (* 1.0-Second Sliding Window Accumulator for Hunting [s] *)
    rPrevStopperVelocity_mms  : REAL := 0.0;      (* Previous Stopper Cylinder Calculated Velocity [mm/s] *)
    
    (* Hydraulic Power Unit (HPU) Supply Pressure Alarms (Deadband = 5.0 bar) *)
    bAlarm_HydraulicPress_LL  : BOOL := FALSE;    (* Stopper HPU Supply Pressure Low-Low Trip (Press < 120 bar) [BOOL] *)
    bAlarm_HydraulicPress_L   : BOOL := FALSE;    (* Stopper HPU Supply Pressure Low Warning (Press < 140 bar) [BOOL] *)
    bAlarm_OscPress_LL        : BOOL := FALSE;    (* Oscillation HPU Pressure Low-Low Trip (Press < 135 bar) [BOOL] *)
    rDeadband_Press_bar       : REAL := 5.0;      (* Hydraulic Pressure Hysteresis Deadband [bar] *)
    
    (* Strand Withdrawal & Solidification Trajectory Alarms *)
    bAlarm_StrandSpeedDev_H   : BOOL := FALSE;    (* Strand Withdrawal Speed Tracking Deviation Advisory [BOOL] *)
    bAlarm_EMS_OverTemp_HH    : BOOL := FALSE;    (* M-EMS Internal Winding Stator Thermal Overload Trip [BOOL] *)
    
    (* ============================================================================================================ *)
    (* DETERMINISTIC SYSTEM INITIALIZATION, SCRATCH REGISTERS & COMPILATION INTERMEDIATES                           *)
    (* ============================================================================================================ *)
    bSystemColdInitDone       : BOOL := FALSE;    (* Cold-Start Power-On State-Space Parameterization Flag [BOOL] *)
    rScanDeltaSec             : REAL := 0.002;    (* Sanitized Deterministic Floating-Point Scan Period [s] *)
    iIterIndex                : INT := 0;         (* Optimization Iteration Counter [-] *)
    iStageIndex               : INT := 0;         (* Prediction Horizon Step Index Traverser [-] *)
    iRowIndex                 : INT := 0;         (* Matrix Row Index Traverser [-] *)
    iColIndex                 : INT := 0;         (* Matrix Column Index Traverser [-] *)
    rScratchVal1              : REAL := 0.0;      (* Fast Scratch Computational Register 1 *)
    rScratchVal2              : REAL := 0.0;      (* Fast Scratch Computational Register 2 *)
    rScratchVal3              : REAL := 0.0;      (* Fast Scratch Computational Register 3 *)
    rScratchVal4              : REAL := 0.0;      (* Fast Scratch Computational Register 4 *)
    rScratchCost              : REAL := 0.0;      (* Quadratic Objective Evaluator Accumulator *)
    rClampedTrial             : REAL := 0.0;      (* Bounded Trial Actuation Register *)
    rStopperVelocityCalc      : REAL := 0.0;      (* Instantaneous Stopper Stroke Velocity [mm/s] *)
    rCoolingDeltaT_Actual     : REAL := 0.0;      (* Measured Mold Cooling Water In/Out Differential [deg C] *)
END_VAR
""")
    
    return "".join(parts)

if __name__ == "__main__":
    fb_text = build_ccm_function_block()
    print("Part 1 built successfully. Length:", len(fb_text))
