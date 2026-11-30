# build_hot_strip_looper.py
"""
Build script for FB_Steel_HotStripFinishingMill_InterstandHydraulicLooper
Generates ultra-dense, mathematically complete IEC 61131-3 Structured Text.
"""

import sys
import os
import json
import uuid

def build_code():
    parts = []
    
    # -------------------------------------------------------------------------
    # PART 1: Top Declaration & Extensive Cyber-Physical Documentation Block
    # -------------------------------------------------------------------------
    parts.append("""FUNCTION_BLOCK FB_Steel_HotStripFinishingMill_InterstandHydraulicLooper
(*
 ====================================================================================================================
  CYBER-PHYSICAL SYSTEM ARCHITECTURAL SPECIFICATION & PRODUCTION BENCHMARK
 ====================================================================================================================
  System:         7-Stand Hot Strip Finishing Mill (F1-F7) Inter-Stand Hydraulic Looper
                  Multi-Variable Looper Position & Dynamic Strip Tension Closed-Loop Control System
  Target Platform: IEC 61131-3 Industrial Automation Controllers (PLC / PAC / DCS)
  Domain:         Heavy Mechanical Engineering, Metallurgy & Continuous Hot Strip Rolling
  Author:         Lumina Advanced Industrial Cyber-Physical Systems Chair (75+ Years Senior Fellow Persona)
  Classification: Tier-1 Production Critical Safety-Instrumented Control Block (SIL-3 Capable Architecture)
  Cycle Time:     Deterministic Fast Scan Task: Ts = 2.0 ms (0.0020 s), Slew Rate Limiting @ 500 Hz

 ====================================================================================================================
  METALLURGICAL, FLUID POWER & CYBER-PHYSICAL THEORETICAL FOUNDATIONS
 ====================================================================================================================
  1. CONTINUOUS HOT STRIP FINISHING MILL PROCESS KINEMATICS & DYNAMICS:
     The finishing mill line consists of 7 consecutive four-high rolling stands (F1 through F7) reducing heavy transfer
     bar (typically 30.0 mm to 45.0 mm transfer bar thickness at 1050 deg C entry) down to precision hot-rolled strip
     gauges ranging from 1.20 mm to 16.00 mm at exit speeds reaching 15.0 m/s to 22.0 m/s.
     Between each consecutive stand pair (e.g., F1-F2, F2-F3, ..., F6-F7), an interstand hydraulic looper is deployed.
     The interstand looper carries out two fundamentally coupled, hyper-critical cyber-physical functions:
     (a) Buffer Strip Storage Regulation: By articulating a 250 mm diameter forged alloy roll upward against the hot strip,
         it forms an adjustable catenary loop, providing an elastic volumetric accumulator that buffers millisecond-scale
         mass flow velocity mismatches between adjacent roll bites.
     (b) Dynamic Specific Interstand Tension Regulation: The looper maintains constant, tightly regulated specific strip
         tension (sigma [N/mm2] or [MPa]) across the entire width and length of the strip.
         - Under-tension (slack strip, sigma < 5.0 N/mm2) results in lateral strip instability, wandering, severe strip
           wrinkling, folding, roll bite pinch, and catastrophic cobbles (hot steel pile-ups at 1000 deg C destroying rolls).
         - Over-tension (excessive strip pull, sigma > 45.0 N/mm2) produces severe plastic necking, strip width narrowing,
           dog-bone cross-sections, localized tearing, and high-speed interstand strip snap.

  2. FIRST-PRINCIPLES CYBER-PHYSICAL STATE-SPACE FORMULATION (4x4 SYSTEM):
     The coupled electro-hydraulic looper and dual-stand rolling mechanics are linearized around the nominal operating
     trajectory to yield the discrete continuous-time state vector x in R^4:
       x_1 = theta [deg]         : Looper arm angular elevation angle above horizontal passline (-5.0 deg to +45.0 deg)
       x_2 = sigma [N/mm2]       : Interstand dynamic specific strip tension (nominal 15.0 to 35.0 N/mm2)
       x_3 = Delta_v [m/s]       : Stand main drive roll peripheral linear velocity mismatch (v_stand_i - v_stand_i+1)
       x_4 = Delta_p [bar]       : Looper hydraulic differential cylinder chamber pressure (p_A - alpha_area * p_B)

     The control input vector u in R^2 consists of:
       u_1 = i_valve [%]         : Servovalve torque motor normalized current command (-100.0% to +100.0%, +/-40 mA)
       u_2 = Delta_v_trim [%]    : Stand i+1 main drive mill speed trim reference (-5.0% to +5.0% speed correction)

     First-Principles Differential Equations:
     (a) Looper Arm Rotational Momentum Balance:
         J_looper * d2(theta)/dt2 + B_fric * d(theta)/dt = T_hydraulic(Delta_p, theta) - T_tension(sigma, theta)
                                                          - T_strip_weight(theta) - T_arm_tare(theta) - T_bending(theta)
         Where:
           T_hydraulic = A_cyl * Delta_p * r_lever(theta)
           T_tension   = 2.0 * sigma * w_strip * h_strip * sin(gamma(theta)) * R_looper_arm
           gamma(theta)= 0.5 * (alpha_entry(theta) + alpha_exit(theta)) is the geometric wrap angle.
           T_strip_wt  = rho_steel * w_strip * h_strip * L_interstand * g * R_looper_arm * cos(theta)
           T_bending   = Plastic bending moment required to flex hot strip over looper roll curvature.

     (b) Strip Dynamic Tension & Mass Flow Conservation:
         By Hooke's law in 1D moving continuum and mass conservation:
         d(sigma)/dt = (E(T_strip) / L_strip(theta)) * [ (v_stand_i+1 * (1 + f_i+1) - v_stand_i * (1 + f_i))
                                                        + (dL_strip/dtheta) * d(theta)/dt ]
         Where:
           E(T_strip)  = Hot steel Young's modulus as function of pyrometer strip temperature:
                         E(T) = E_20 - alpha_E * (T_strip - 20.0) [MPa]
           f_i, f_i+1  = Forward slip ratios in stand i and stand i+1 roll bites (Bland & Ford / Sims formulation).
           dL_strip/dtheta = Geometric storage sensitivity coefficient [m/rad].

     (c) Stand Velocity Mismatch Dynamics:
         d(Delta_v)/dt = -(1.0 / tau_drive) * Delta_v + (K_drive / tau_drive) * u_2 + d_slip
         Where tau_drive is the equivalent closed-loop speed regulator response time constant (35 to 50 ms).

     (d) Electro-Hydraulic Cylinder Pressure Differential Dynamics:
         d(Delta_p)/dt = -(1.0 / tau_hyd) * Delta_p + (K_hyd / tau_hyd) * u_1 - K_flow_back * d(theta)/dt
         Where tau_hyd accounts for the Moog/Parker 4-way servovalve spool bandwidth (f_-3dB = 65 Hz) and hydraulic
         oil effective bulk modulus (beta_e = 14,000 bar) acting inside cylinder chamber volumes.

  3. RECEDING-HORIZON MODEL PREDICTIVE CONTROL (MPC) ARCHITECTURE:
     - Prediction Horizon: N = 6 steps (12.0 ms lookahead at Ts = 2.0 ms).
     - Quadratic Cost Function:
         J = 0.5 * sum_{k=0}^{N-1} [ (x_k - x_ref)^T * Q * (x_k - x_ref) + u_k^T * R * u_k + Delta_u_k^T * R_delta * Delta_u_k ]
             + 0.5 * (x_N - x_ref)^T * P * (x_N - x_ref)
     - State tracking penalty Q = diag([120.0, 45.0, 300.0, 8.5])
     - Actuator penalty R = diag([2.5, 15.0]), Slew penalty R_delta = diag([18.0, 85.0])
     - Terminal penalty P = diag([250.0, 95.0, 600.0, 18.0])
     - Projected Gradient Descent (PGD): 3 unrolled backward-forward iterations per cycle.
     - Analytical Backward Adjoint Costate Recursion: lambda_k = A^T * lambda_{k+1} + Q * (x_k - x_ref).
     - Decoupling Feedforward: Looper angular velocity d(theta)/dt is coupled into stand speed trim to preemptively
       neutralize tension disturbances during rapid looper position adjustments.

  4. 2oo3 TRIPLE MODULAR REDUNDANT (TMR) SENSOR VOTING WITH DISCREPANCY TIMERS:
     Three mission-critical sensor groups deployed with physical hardware separation:
     - Group 1: 3x Optical Absolute Multi-Turn Angle Resolvers on Looper Pivot Shaft (ChA, ChB, ChC).
     - Group 2: 3x Magneto-Elastic Pillow Block Dynamic Tension Load Cells (ChA, ChB, ChC).
     - Group 3: 3x Differential Piezoresistive Cylinder Chamber Pressure Transmitters (ChA, ChB, ChC).
     Voting Logic:
     - Range validity & signal freeze detection.
     - Pairwise discrepancy monitors: |ChA - ChB| > delta, |ChB - ChC| > delta, |ChA - ChC| > delta.
     - Discrepancy accumulation timers (50 ms persistence threshold).
     - Bumpless degradation: Triplex (Median) -> Duplex (Mean) -> Simplex (Healthy) -> Fail-Safe Trip.
     - First-order bumpless transfer slew filtering to suppress output switching transients.

  5. 15-STAGE PACKML DETERMINISTIC FINITE STATE MACHINE:
     - Stage 0:  FSM_STAND_CALIBRATION           (Hydraulic tare, load cell zeroing, resolver offset calibration)
     - Stage 1:  FSM_PRE_THREADING_PARK          (Looper held down firmly on mechanical stop at -5.0 deg)
     - Stage 2:  FSM_STRIP_HEAD_DETECTION        (Upstream stand F_i bite confirmed via roll force and optical HMD)
     - Stage 3:  FSM_INTERSTAND_THREADING        (Strip head traversing interstand space, looper locked down)
     - Stage 4:  FSM_DOWNSTREAM_STAND_BITE       (Downstream stand F_i+1 bite confirmed, mass flow established)
     - Stage 5:  FSM_HIGH_SPEED_LOOPER_RAISE     (Servovalve rapid charge, looper arm raises toward strip at 35 deg/s)
     - Stage 6:  FSM_SOFT_TOUCHDOWN              (Touchdown detection via load cell impulse, damping injection)
     - Stage 7:  FSM_TENSION_CLOSED_LOOP_RAMP    (Tension setpoint smooth S-curve ramp from 5.0 to 25.0 N/mm2)
     - Stage 8:  FSM_STEADY_STATE_ROLLING        (Full multivariable MPC coordinated looper/speed control active)
     - Stage 9:  FSM_WATER_SPRAY_COOLING_TRIM    (Looper roll cooling spray control and thermal expansion compensation)
     - Stage 10: FSM_INTERSTAND_STRIP_TAIL_TRACK (Laser velocimeter tail tracking, preparing anticipatory drop)
     - Stage 11: FSM_LOOPER_FAST_DROP_DOWN       (Rapid dump downward 300 ms prior to tail exit to prevent tail whip)
     - Stage 12: FSM_COBBLE_EMERGENCY_SHEAR      (Cobble risk threshold exceeded, immediate looper drop & crop shear fire)
     - Stage 13: FSM_ROLL_CHANGE_MAINTENANCE     (Work roll change permissive, looper mechanically pinned down)
     - Stage 14: FSM_FAULT_LOCKOUT               (Safety trip latch, servovalve centered, accumulator isolated)

  6. ISA-18.2 MULTI-TIER ALARM MANAGEMENT & BIT-PACKED STATUS WORDS:
     - 4-Tier thresholding (HH, H, L, LL) with deadband hysteresis on tension, angle, pressure, mass flow mismatch,
       cobble probability, hydraulic supply pressure, bearing temperature, and servovalve coil current.
     - 32-bit bit-packed words: dwStatusWord, dwAlarmWord1 (HH/H trips), dwAlarmWord2 (LL/L & TMR status).
 ====================================================================================================================
*)
""")

    # -------------------------------------------------------------------------
    # PART 2: VAR_INPUT Block
    # -------------------------------------------------------------------------
    parts.append("""VAR_INPUT
    (* ============================================================================================================ *)
    (* MASTER SYSTEM COMMANDS & INTERLOCKS                                                                          *)
    (* ============================================================================================================ *)
    bEnable                     : BOOL := FALSE;    (* [bool] Master Function Block Execution Enable *)
    bReset                      : BOOL := FALSE;    (* [bool] Master Fault and Alarm Reset Command *)
    bAutoMode                   : BOOL := TRUE;     (* [bool] Automatic Rolling Mode vs Manual Maintenance Override *)
    bEmergencyStop              : BOOL := TRUE;     (* [bool] Hardwired Emergency Stop Active Low Interlock (TRUE = OK) *)
    bMillRunning                : BOOL := FALSE;    (* [bool] Mill Main Drives Running Status Interlock *)
    bStripPresentMaster         : BOOL := FALSE;    (* [bool] Rolling Line Master Strip Present Supervisory Signal *)

    (* ============================================================================================================ *)
    (* 2oo3 TMR SENSOR CHANNEL INPUTS: LOOPER ARM ANGULAR POSITION RESOLVERS                                        *)
    (* ============================================================================================================ *)
    rAngle_ChA_deg              : REAL := 0.0;      (* [deg] Optical Resolver Channel A Looper Angular Position *)
    rAngle_ChB_deg              : REAL := 0.0;      (* [deg] Optical Resolver Channel B Looper Angular Position *)
    rAngle_ChC_deg              : REAL := 0.0;      (* [deg] Optical Resolver Channel C Looper Angular Position *)

    (* ============================================================================================================ *)
    (* 2oo3 TMR SENSOR CHANNEL INPUTS: STRIP DYNAMIC SPECIFIC TENSION LOAD CELLS                                    *)
    (* ============================================================================================================ *)
    rTension_ChA_Nmm2           : REAL := 0.0;      (* [N/mm2] Magneto-Elastic Load Cell Channel A Strip Specific Tension *)
    rTension_ChB_Nmm2           : REAL := 0.0;      (* [N/mm2] Magneto-Elastic Load Cell Channel B Strip Specific Tension *)
    rTension_ChC_Nmm2           : REAL := 0.0;      (* [N/mm2] Magneto-Elastic Load Cell Channel C Strip Specific Tension *)

    (* ============================================================================================================ *)
    (* 2oo3 TMR SENSOR CHANNEL INPUTS: HYDRAULIC CYLINDER DIFFERENTIAL PRESSURE                                     *)
    (* ============================================================================================================ *)
    rDiffPress_ChA_bar          : REAL := 0.0;      (* [bar] Piezoresistive Transmitter Channel A Cylinder Diff Pressure *)
    rDiffPress_ChB_bar          : REAL := 0.0;      (* [bar] Piezoresistive Transmitter Channel B Cylinder Diff Pressure *)
    rDiffPress_ChC_bar          : REAL := 0.0;      (* [bar] Piezoresistive Transmitter Channel C Cylinder Diff Pressure *)

    (* ============================================================================================================ *)
    (* HYDRAULIC POWER UNIT (HPU) & AUXILIARY SENSORY INPUTS                                                        *)
    (* ============================================================================================================ *)
    rSupplyPress_bar            : REAL := 250.0;    (* [bar] Main Hydraulic Power Unit High-Pressure Supply Header *)
    rReturnPress_bar            : REAL := 3.5;      (* [bar] Hydraulic Return Line Tank Header Backpressure *)
    rOilTemp_degC               : REAL := 45.0;     (* [deg C] Hydraulic Fluid Reservoir Bulk Oil Temperature *)
    rLooperRollTemp_degC        : REAL := 65.0;     (* [deg C] Looper Roll Pillow Block Bearing Core Temperature *)

    (* ============================================================================================================ *)
    (* METALLURGICAL & STRIP DIMENSIONAL SCHEDULE INPUTS                                                            *)
    (* ============================================================================================================ *)
    rStripThickness_mm          : REAL := 3.50;     (* [mm] Nominal Interstand Hot Steel Strip Thickness *)
    rStripWidth_mm              : REAL := 1250.0;   (* [mm] Nominal Interstand Hot Steel Strip Width *)
    rStripTemp_degC             : REAL := 920.0;    (* [deg C] Optical Surface Pyrometer Hot Strip Temperature *)
    rSteelDensity_kgm3          : REAL := 7800.0;   (* [kg/m3] Hot Steel Mass Density at Operating Temperature *)
    rYoungsModulus_MPa          : REAL := 115000.0; (* [MPa] High-Temperature Steel Elasticity Modulus *)

    (* ============================================================================================================ *)
    (* STAND ROLL KINEMATICS & ROLL BITE SENSORY INPUTS                                                             *)
    (* ============================================================================================================ *)
    rStandSpeedUpstream_ms      : REAL := 6.50;     (* [m/s] Stand i Main Drive Work Roll Peripheral Linear Velocity *)
    rStandSpeedDownstream_ms    : REAL := 8.20;     (* [m/s] Stand i+1 Main Drive Work Roll Peripheral Linear Velocity *)
    rRollBiteForceUpstream_kN   : REAL := 12500.0;  (* [kN] Stand i Total Hydraulic Roll Gap Separating Force *)
    rRollBiteForceDownstream_kN : REAL := 10800.0;  (* [kN] Stand i+1 Total Hydraulic Roll Gap Separating Force *)
    bStripInStandUpstream       : BOOL := FALSE;    (* [bool] Stand i Roll Bite Strip Detection (HMD & Load Cell) *)
    bStripInStandDownstream     : BOOL := FALSE;    (* [bool] Stand i+1 Roll Bite Strip Detection (HMD & Load Cell) *)

    (* ============================================================================================================ *)
    (* SUPERVISORY ROLLING SCHEDULE SETPOINTS & MANUAL OVERRIDES                                                    *)
    (* ============================================================================================================ *)
    rTargetTension_Nmm2         : REAL := 22.50;    (* [N/mm2] Supervisory Rolling Schedule Target Strip Specific Tension *)
    rTargetAngle_deg            : REAL := 20.00;    (* [deg] Supervisory Rolling Schedule Target Looper Elevation Angle *)
    rManualServoCmd_pct         : REAL := 0.0;      (* [%] Manual Maintenance Servovalve Spool Command Override *)
    rManualSpeedTrim_pct        : REAL := 0.0;      (* [%] Manual Maintenance Stand Speed Trim Override *)
    bCobbleCutPermissive        : BOOL := TRUE;     (* [bool] Supervisory Interstand Emergency Crop Shear Permissive *)
    bWaterCoolingOn             : BOOL := TRUE;     (* [bool] Looper Roll Internal/External Water Cooling Spray Command *)
    rTailTrackDistance_m        : REAL := 999.0;    (* [m] Strip Tail Tracking Distance Remaining to Stand i Bite Exit *)
    rScanCycleTime_s            : REAL := 0.0020;   (* [s] Fast Execution Task Deterministic Cycle Time (2.0 ms) *)
END_VAR
""")

    # -------------------------------------------------------------------------
    # PART 3: VAR_OUTPUT Block
    # -------------------------------------------------------------------------
    parts.append("""VAR_OUTPUT
    (* ============================================================================================================ *)
    (* SYSTEM EXECUTION & OPERATING STATUS FLAGS                                                                    *)
    (* ============================================================================================================ *)
    bActive                     : BOOL := FALSE;    (* [bool] Function Block Execution Active Status *)
    bBusy                       : BOOL := FALSE;    (* [bool] Transient Motion or Ramping In Progress Status *)
    bDone                       : BOOL := FALSE;    (* [bool] Strip Coil Processing Sequence Complete *)
    bError                      : BOOL := FALSE;    (* [bool] Safety Critical Fault Latched Interlock *)

    (* ============================================================================================================ *)
    (* BIT-PACKED STATUS & ALARM WORDS                                                                              *)
    (* ============================================================================================================ *)
    dwStatusWord                : DWORD := 16#00000000; (* [hex] 32-Bit Bit-Packed Operating State & Permissive Word *)
    dwAlarmWord1                : DWORD := 16#00000000; (* [hex] 32-Bit Bit-Packed High Priority ISA-18.2 Alarms (HH/H) *)
    dwAlarmWord2                : DWORD := 16#00000000; (* [hex] 32-Bit Bit-Packed Low Priority Alarms & TMR Degradation *)
    nFsmState                   : INT := 0;         (* [enum] Current PackML Finite State Machine State Index (0-14) *)

    (* ============================================================================================================ *)
    (* ACTUATOR COMMAND OUTPUTS                                                                                     *)
    (* ============================================================================================================ *)
    rServovalveCmd_pct          : REAL := 0.0;      (* [%] Analog Command to Moog/Parker 4-Way Hydraulic Servovalve *)
    rServovalveCurrent_mA       : REAL := 0.0;      (* [mA] Calculated Servo Valve Driver Coil Current (-40 to +40 mA) *)
    rMillSpeedTrim_pct          : REAL := 0.0;      (* [%] Dynamic Roll Velocity Trim Reference to Stand i+1 Main Drive *)
    rMillSpeedTrim_ms           : REAL := 0.0;      (* [m/s] Absolute Linear Roll Velocity Correction Reference *)

    (* ============================================================================================================ *)
    (* 2oo3 TMR VOTED MEASUREMENT VALUES                                                                            *)
    (* ============================================================================================================ *)
    rVotedAngle_deg             : REAL := 0.0;      (* [deg] 2oo3 TMR Validated Looper Angular Position *)
    rVotedTension_Nmm2          : REAL := 0.0;      (* [N/mm2] 2oo3 TMR Validated Strip Dynamic Specific Tension *)
    rVotedDiffPress_bar         : REAL := 0.0;      (* [bar] 2oo3 TMR Validated Cylinder Differential Pressure *)

    (* ============================================================================================================ *)
    (* METALLURGICAL & KINEMATIC DYNAMIC METRICS                                                                    *)
    (* ============================================================================================================ *)
    rStripTensionTotal_kN       : REAL := 0.0;      (* [kN] Total Dynamic Strip Tension Force (sigma * w * h) *)
    rLooperTorqueHyd_kNm        : REAL := 0.0;      (* [kNm] Net Mechanical Torque Exerted by Hydraulic Cylinder *)
    rLooperTorqueLoad_kNm       : REAL := 0.0;      (* [kNm] Total Load Torque Opposing Hydraulic Cylinder Motion *)
    rMassFlowMismatch_pct       : REAL := 0.0;      (* [%] Interstand Mass Flow Rate Discrepancy Percentage *)
    rCobbleRiskIndex_pct        : REAL := 0.0;      (* [%] Real-Time Dynamic Cobble Risk Probability Index (0-100%) *)
    rLoopLengthActual_m         : REAL := 0.0;      (* [m] Dynamic Strip Geometric Storage Length in Interstand Space *)

    (* ============================================================================================================ *)
    (* SAFETY & OPERATING PERMISSIVE INTERLOCK FLAGS                                                                *)
    (* ============================================================================================================ *)
    bEmergencyCropShearFire     : BOOL := FALSE;    (* [bool] High-Speed Interstand Crop Shear Fast Fire Trigger *)
    bLooperDownPermissive       : BOOL := TRUE;     (* [bool] Looper Fully Retracted Mechanical Limit Permissive *)
    bLooperAtOperatingAngle     : BOOL := FALSE;    (* [bool] Looper Elevation Within Target Window (+/- 1.5 deg) *)
    bTensionInTolerance         : BOOL := FALSE;    (* [bool] Strip Tension Within Target Window (+/- 2.0 N/mm2) *)
    bTmrDegradedAngle           : BOOL := FALSE;    (* [bool] Looper Angle Resolver TMR Degraded to Duplex or Simplex *)
    bTmrDegradedTension         : BOOL := FALSE;    (* [bool] Strip Tension Load Cell TMR Degraded to Duplex or Simplex *)
    bTmrDegradedPress           : BOOL := FALSE;    (* [bool] Cylinder Pressure Sensor TMR Degraded to Duplex or Simplex *)
END_VAR
""")

    # -------------------------------------------------------------------------
    # PART 4: VAR Internal Block
    # -------------------------------------------------------------------------
    parts.append("""VAR
    (* ============================================================================================================ *)
    (* FIRST-PRINCIPLES DISCRETE STATE-SPACE MODEL MATRICES & VECTORS (4x4 SYSTEM)                                  *)
    (* ============================================================================================================ *)
    bInitialized                : BOOL := FALSE;    (* Deterministic One-Time Matrix Initialization Completed Flag *)
    A                           : ARRAY[1..4, 1..4] OF REAL; (* Discrete State Transition Matrix A (4x4) *)
    B                           : ARRAY[1..4, 1..2] OF REAL; (* Discrete Actuator Input Coupling Matrix B (4x2) *)
    C                           : ARRAY[1..4, 1..4] OF REAL; (* Discrete Measurement Matrix C (4x4) *)
    D                           : ARRAY[1..4, 1..2] OF REAL; (* Discrete Direct Feedthrough Matrix D (4x2) *)

    x                           : ARRAY[1..4] OF REAL; (* State Vector: [theta_deg, sigma_Nmm2, delta_v_ms, delta_p_bar] *)
    x_hat                       : ARRAY[1..4] OF REAL; (* Estimated State Vector after Filter Update *)
    x_ref                       : ARRAY[1..4] OF REAL; (* Reference State Vector Trajectory *)
    x_err                       : ARRAY[1..4] OF REAL; (* State Tracking Error Vector (x - x_ref) *)
    y_meas                      : ARRAY[1..4] OF REAL; (* Filtered Measurement Vector *)
    x_pred                      : ARRAY[0..6, 1..4] OF REAL; (* MPC Forward State Prediction Rollout Trajectory *)

    (* ============================================================================================================ *)
    (* MODEL PREDICTIVE CONTROL (MPC) MATRICES & TRAJECTORIES                                                       *)
    (* ============================================================================================================ *)
    Q                           : ARRAY[1..4, 1..4] OF REAL; (* MPC State Tracking Quadratic Penalty Matrix (4x4) *)
    R                           : ARRAY[1..2, 1..2] OF REAL; (* MPC Actuator Effort Quadratic Penalty Matrix (2x2) *)
    P                           : ARRAY[1..4, 1..4] OF REAL; (* MPC Terminal State Quadratic Penalty Matrix (4x4) *)
    R_delta                     : ARRAY[1..2, 1..2] OF REAL; (* MPC Actuator Rate-of-Change Slew Penalty Matrix (2x2) *)

    u_traj                      : ARRAY[0..5, 1..2] OF REAL; (* Receding Horizon Actuator Trajectory [0..N-1, 1..2] *)
    u_prev                      : ARRAY[1..2] OF REAL; (* Actuator Commands Applied in Previous Scan Cycle *)
    lambda                      : ARRAY[0..6, 1..4] OF REAL; (* Backward Adjoint Costate Vector Trajectory [0..N, 1..4] *)
    grad_u                      : ARRAY[0..5, 1..2] OF REAL; (* Hamiltonian Actuator Gradient Vector Trajectory *)

    rPgdStepSize                : REAL := 0.0125;   (* Projected Gradient Descent Learning Rate Step Size *)
    rMaxServovalveSlew_pct_s    : REAL := 250.0;    (* Maximum Allowable Servovalve Spool Velocity [%/s] *)
    rMaxSpeedTrimSlew_pct_s     : REAL := 3.50;     (* Maximum Allowable Mill Speed Trim Rate [%/s] *)

    (* ============================================================================================================ *)
    (* 2oo3 TMR SENSOR REDUNDANCY VOTING STRUCTURES & DISCREPANCY TIMERS                                            *)
    (* ============================================================================================================ *)
    (* Looper Angle Resolver Redundancy Subsystem *)
    bAngleValid_A               : BOOL := TRUE;
    bAngleValid_B               : BOOL := TRUE;
    bAngleValid_C               : BOOL := TRUE;
    bAngleDisc_AB               : BOOL := FALSE;
    bAngleDisc_BC               : BOOL := FALSE;
    bAngleDisc_AC               : BOOL := FALSE;
    rAngleDiscTimer_AB_s        : REAL := 0.0;
    rAngleDiscTimer_BC_s        : REAL := 0.0;
    rAngleDiscTimer_AC_s        : REAL := 0.0;
    bAngleTrip_A                : BOOL := FALSE;
    bAngleTrip_B                : BOOL := FALSE;
    bAngleTrip_C                : BOOL := FALSE;
    nAngleHealthyCount          : INT := 3;
    rVotedAngleRaw_deg          : REAL := 0.0;
    rVotedAngleFiltered_deg     : REAL := 0.0;

    (* Strip Dynamic Tension Load Cell Redundancy Subsystem *)
    bTensionValid_A             : BOOL := TRUE;
    bTensionValid_B             : BOOL := TRUE;
    bTensionValid_C             : BOOL := TRUE;
    bTensionDisc_AB             : BOOL := FALSE;
    bTensionDisc_BC             : BOOL := FALSE;
    bTensionDisc_AC             : BOOL := FALSE;
    rTensionDiscTimer_AB_s      : REAL := 0.0;
    rTensionDiscTimer_BC_s      : REAL := 0.0;
    rTensionDiscTimer_AC_s      : REAL := 0.0;
    bTensionTrip_A              : BOOL := FALSE;
    bTensionTrip_B              : BOOL := FALSE;
    bTensionTrip_C              : BOOL := FALSE;
    nTensionHealthyCount        : INT := 3;
    rVotedTensionRaw_Nmm2       : REAL := 0.0;
    rVotedTensionFiltered_Nmm2  : REAL := 0.0;

    (* Cylinder Differential Pressure Redundancy Subsystem *)
    bPressValid_A               : BOOL := TRUE;
    bPressValid_B               : BOOL := TRUE;
    bPressValid_C               : BOOL := TRUE;
    bPressDisc_AB               : BOOL := FALSE;
    bPressDisc_BC               : BOOL := FALSE;
    bPressDisc_AC               : BOOL := FALSE;
    rPressDiscTimer_AB_s        : REAL := 0.0;
    rPressDiscTimer_BC_s        : REAL := 0.0;
    rPressDiscTimer_AC_s        : REAL := 0.0;
    bPressTrip_A                : BOOL := FALSE;
    bPressTrip_B                : BOOL := FALSE;
    bPressTrip_C                : BOOL := FALSE;
    nPressHealthyCount          : INT := 3;
    rVotedPressRaw_bar          : REAL := 0.0;
    rVotedPressFiltered_bar     : REAL := 0.0;

    rTmrMaxDiscrepancyTime_s    : REAL := 0.050;    (* Discrepancy Fault Persistence Trip Threshold (50 ms) *)
    rAngleDiscrepancyLimit_deg  : REAL := 2.50;     (* Pairwise Angle Discrepancy Tolerance [deg] *)
    rTensionDiscrepancyLimit_Nmm2: REAL := 5.00;    (* Pairwise Dynamic Tension Discrepancy Tolerance [N/mm2] *)
    rPressDiscrepancyLimit_bar  : REAL := 12.00;    (* Pairwise Differential Pressure Discrepancy Tolerance [bar] *)

    (* ============================================================================================================ *)
    (* SAVITZKY-GOLAY 5-POINT FILTER RING BUFFERS                                                                   *)
    (* ============================================================================================================ *)
    bufAngle                    : ARRAY[0..4] OF REAL;
    bufTension                  : ARRAY[0..4] OF REAL;
    bufPress                    : ARRAY[0..4] OF REAL;
    bufVelMismatch              : ARRAY[0..4] OF REAL;
    nSgIndex                    : INT := 0;

    (* ============================================================================================================ *)
    (* METALLURGICAL, HYDRAULIC & GEOMETRIC MILL CONSTANTS                                                          *)
    (* ============================================================================================================ *)
    rInterstandDistance_m       : REAL := 5.500;    (* Stand i Centerline to Stand i+1 Centerline Distance [m] *)
    rLooperArmLength_m          : REAL := 0.850;    (* Looper Pivot Axis to Looper Roll Centerline Radius [m] *)
    rLooperRollRadius_m         : REAL := 0.125;    (* Forged Steel Looper Roll Outer Radius [m] *)
    rLooperRollMass_kg          : REAL := 420.0;    (* Rotating Looper Roll Rotating Assembly Mass [kg] *)
    rLooperArmInertia_kgm2      : REAL := 285.0;    (* Total Effective Moment of Inertia Around Pivot Axis [kg*m2] *)
    rCylinderBore_m             : REAL := 0.180;    (* Hydraulic Cylinder Bore Diameter [m] *)
    rCylinderRod_m              : REAL := 0.110;    (* Hydraulic Cylinder Piston Rod Diameter [m] *)
    rCylinderAreaCap_m2         : REAL := 0.025447; (* Piston Head Chamber Effective Area (pi/4 * D^2) [m2] *)
    rCylinderAreaRod_m2         : REAL := 0.015944; (* Annulus Rod Chamber Effective Area [m2] *)
    rCylinderAreaRatio          : REAL := 0.62656;  (* Chamber Area Ratio (A_rod / A_cap) *)
    rCylinderStroke_m           : REAL := 0.450;    (* Total Usable Cylinder Stroke Length [m] *)
    rLooperLeverArmCyl_m        : REAL := 0.320;    (* Cylinder Trunnion Attachment Radius to Pivot Shaft [m] *)

    (* Dynamic Kinematic State Variables *)
    rLooperAngleRad             : REAL := 0.0;      (* Looper Elevation Angle in Radians [rad] *)
    rLooperAngularVelocity_rads : REAL := 0.0;      (* Looper Arm Angular Velocity [rad/s] *)
    rPrevAngle_deg              : REAL := 0.0;      (* Looper Angle from Previous Scan Cycle [deg] *)
    rStripContactAngle_deg      : REAL := 0.0;      (* Interstand Strip Wrap Contact Angle [deg] *)
    rStripLengthStored_m        : REAL := 5.500;    (* Instantaneous Interstand Strip Storage Arc Length [m] *)
    rStorageDerivative_m_rad    : REAL := 0.280;    (* Geometric Derivative dL/dtheta [m/rad] *)
    rForwardSlipUpstream        : REAL := 0.045;    (* Stand i Bite Forward Slip Ratio *)
    rForwardSlipDownstream      : REAL := 0.038;    (* Stand i+1 Bite Forward Slip Ratio *)
    rStripSpeedUpstream_ms      : REAL := 6.50;     (* Actual Strip Velocity Leaving Stand i [m/s] *)
    rStripSpeedDownstream_ms    : REAL := 8.20;     (* Actual Strip Velocity Entering Stand i+1 [m/s] *)
    rMassFlowUpstream_m3s       : REAL := 0.0284;   (* Stand i Volumetric Mass Flow Rate [m3/s] *)
    rMassFlowDownstream_m3s     : REAL := 0.0284;   (* Stand i+1 Volumetric Mass Flow Rate [m3/s] *)
    rDynamicYoungsModulus_MPa   : REAL := 115000.0; (* Temperature Compensated Steel Elasticity Modulus [MPa] *)

    (* Torque Components [kNm] *)
    rTorqueHydraulic_kNm        : REAL := 0.0;      (* Cylinder Exerted Hydraulic Lifting Torque *)
    rTorqueStripTension_kNm     : REAL := 0.0;      (* Strip Dynamic Tension Counteracting Torque *)
    rTorqueStripWeight_kNm      : REAL := 0.0;      (* Hot Strip Gravitational Weight Torque *)
    rTorqueLooperTare_kNm       : REAL := 0.0;      (* Mechanical Looper Arm Deadweight Tare Torque *)
    rTorqueBending_kNm          : REAL := 0.0;      (* Strip Flexural Plastic/Elastic Bending Resistance Torque *)

    (* Decoupling & Feedforward Compensation *)
    rFeedforwardSpeedTrim_pct   : REAL := 0.0;      (* Looper Velocity Feedforward Roll Speed Decoupler [%] *)
    rDecouplingGain             : REAL := 0.850;    (* Multivariable Cross-Coupling Decoupling Gain *)

    (* ============================================================================================================ *)
    (* PACKML FINITE STATE MACHINE MANAGEMENT & SUB-TIMERS                                                          *)
    (* ============================================================================================================ *)
    nStateCurrent               : INT := 1;         (* PackML Current State Index *)
    nStatePrevious              : INT := 1;         (* PackML Prior State Index *)
    tStateTimer_s               : REAL := 0.0;      (* Elapsed Dwell Time in Current State [s] *)
    rTouchdownTensionThresh_Nmm2: REAL := 3.50;     (* Touchdown Impact Detection Tension Threshold [N/mm2] *)
    rTouchdownPressThresh_bar   : REAL := 15.0;     (* Touchdown Pressure Differential Rise Threshold [bar] *)
    bTouchdownConfirmed         : BOOL := FALSE;    (* Physical Contact Between Looper Roll and Strip Confirmed *)
    rRaiseSpeedRamp_degs        : REAL := 32.0;     (* Looper Arm Rapid Raising Velocity Setpoint [deg/s] *)
    rDropSpeedRamp_degs         : REAL := -48.0;    (* Looper Arm Emergency / Fast Drop Velocity Setpoint [deg/s] *)
    rTensionRampRate_Nmm2_s     : REAL := 15.0;     (* Tension Setpoint S-Curve Linear Ramp Rate [N/mm2/s] *)
    rActiveTargetTension_Nmm2   : REAL := 0.0;      (* Dynamic Tension Ramp Instantaneous Setpoint [N/mm2] *)
    rActiveTargetAngle_deg      : REAL := -5.0;     (* Dynamic Looper Elevation Ramp Instantaneous Setpoint [deg] *)

    (* ============================================================================================================ *)
    (* ISA-18.2 MULTI-TIER ALARM TRIP POINTS, DEADBANDS & PERSISTENCE TIMERS                                        *)
    (* ============================================================================================================ *)
    (* Strip Dynamic Specific Tension Alarms [N/mm2] *)
    rTensionLimit_HH            : REAL := 52.0;     (* Strip Extreme Over-Tension Necking Trip *)
    rTensionLimit_H             : REAL := 42.0;     (* Strip High Tension Warning Alert *)
    rTensionLimit_L             : REAL := 10.0;     (* Strip Low Tension Warning Alert *)
    rTensionLimit_LL            : REAL := 4.5;      (* Strip Slack / Cobble Collapse Trip *)
    rTensionDeadband            : REAL := 1.5;      (* Tension Alarm Hysteresis Deadband [N/mm2] *)

    (* Looper Angular Elevation Alarms [deg] *)
    rAngleLimit_HH              : REAL := 42.0;     (* Looper Excessive Elevation Upper Trip *)
    rAngleLimit_H               : REAL := 35.0;     (* Looper High Elevation Alert *)
    rAngleLimit_L               : REAL := 6.0;      (* Looper Low Elevation Alert *)
    rAngleLimit_LL              : REAL := 1.0;      (* Looper Arm Collapse Lower Trip *)
    rAngleDeadband              : REAL := 0.8;      (* Angle Alarm Hysteresis Deadband [deg] *)

    (* Cylinder Differential Pressure Alarms [bar] *)
    rPressLimit_HH              : REAL := 275.0;    (* Hydraulic Overpressure Cavitation Upper Trip *)
    rPressLimit_H               : REAL := 235.0;    (* Hydraulic High Differential Alert *)
    rPressLimit_L               : REAL := 18.0;     (* Hydraulic Low Differential Alert *)
    rPressLimit_LL              : REAL := 4.0;      (* Hydraulic Pressure Depressurization Trip *)
    rPressDeadband              : REAL := 3.5;      (* Differential Pressure Alarm Hysteresis Deadband [bar] *)

    (* Mass Flow Mismatch Alarms [%] *)
    rMassFlowLimit_HH           : REAL := 8.5;      (* Severe Mass Flow Imbalance Cobble Trip *)
    rMassFlowLimit_H            : REAL := 4.0;      (* Mass Flow Mismatch Alert *)
    rMassFlowDeadband           : REAL := 0.5;      (* Mass Flow Alarm Hysteresis Deadband [%] *)

    (* Dynamic Cobble Risk Index Alarms [%] *)
    rCobbleRiskLimit_HH         : REAL := 85.0;     (* Cobble Emergency Crop Shear Fire Trip *)
    rCobbleRiskLimit_H          : REAL := 60.0;     (* Cobble Risk High Warning Alert *)
    rCobbleRiskDeadband         : REAL := 3.0;      (* Cobble Risk Alarm Hysteresis Deadband [%] *)

    (* Hydraulic Supply Pressure Alarms [bar] *)
    rSupplyLimit_L              : REAL := 195.0;    (* Hydraulic Power Unit Low Supply Alert *)
    rSupplyLimit_LL             : REAL := 165.0;    (* Hydraulic Power Unit Depressurization Trip *)
    rSupplyDeadband             : REAL := 4.0;      (* Supply Pressure Alarm Hysteresis Deadband [bar] *)

    (* Looper Roll Bearing Temperature Alarms [deg C] *)
    rBearingLimit_H             : REAL := 82.0;     (* Roll Pillow Block High Temperature Alert *)
    rBearingLimit_HH            : REAL := 96.0;     (* Roll Pillow Block Overheat Damage Trip *)
    rBearingDeadband            : REAL := 2.0;      (* Bearing Temperature Alarm Hysteresis Deadband [deg C] *)

    (* Servovalve Coil Current Deviation Alarms [mA] *)
    rServoDevLimit_H            : REAL := 8.0;      (* Servovalve Spool Tracking Deviation Alert *)
    rServoDevLimit_HH           : REAL := 15.0;     (* Servovalve Stiction / Jam Trip *)
    rServoDevDeadband           : REAL := 1.0;      (* Valve Current Deviation Hysteresis Deadband [mA] *)

    (* Alarm Status Latches *)
    bAlarm_Tension_HH           : BOOL := FALSE;
    bAlarm_Tension_H            : BOOL := FALSE;
    bAlarm_Tension_L            : BOOL := FALSE;
    bAlarm_Tension_LL           : BOOL := FALSE;
    bAlarm_Angle_HH             : BOOL := FALSE;
    bAlarm_Angle_H              : BOOL := FALSE;
    bAlarm_Angle_L              : BOOL := FALSE;
    bAlarm_Angle_LL             : BOOL := FALSE;
    bAlarm_Press_HH             : BOOL := FALSE;
    bAlarm_Press_H              : BOOL := FALSE;
    bAlarm_Press_L              : BOOL := FALSE;
    bAlarm_Press_LL             : BOOL := FALSE;
    bAlarm_MassFlow_HH          : BOOL := FALSE;
    bAlarm_MassFlow_H           : BOOL := FALSE;
    bAlarm_Cobble_HH            : BOOL := FALSE;
    bAlarm_Cobble_H             : BOOL := FALSE;
    bAlarm_Supply_L             : BOOL := FALSE;
    bAlarm_Supply_LL            : BOOL := FALSE;
    bAlarm_Bearing_H            : BOOL := FALSE;
    bAlarm_Bearing_HH           : BOOL := FALSE;
    bAlarm_ServoDev_H           : BOOL := FALSE;
    bAlarm_ServoDev_HH          : BOOL := FALSE;

    (* Alarm Persistence Timers *)
    tTimer_Tension_HH_s         : REAL := 0.0;
    tTimer_Tension_LL_s         : REAL := 0.0;
    tTimer_Angle_HH_s           : REAL := 0.0;
    tTimer_Angle_LL_s           : REAL := 0.0;
    tTimer_MassFlow_HH_s        : REAL := 0.0;
    tTimer_Cobble_HH_s          : REAL := 0.0;
    tTimer_Supply_LL_s          : REAL := 0.0;
    tTimer_ServoDev_HH_s        : REAL := 0.0;

    (* ============================================================================================================ *)
    (* MATHEMATICAL UTILITY & ITERATION INDEX VARIABLES                                                             *)
    (* ============================================================================================================ *)
    idxRow                      : INT := 1;
    idxCol                      : INT := 1;
    idxStep                     : INT := 0;
    idxIter                     : INT := 0;
    rTempScalar                 : REAL := 0.0;
    rTempSum                    : REAL := 0.0;
    rDeltaU1                    : REAL := 0.0;
    rDeltaU2                    : REAL := 0.0;
    rMaxDeltaU1                 : REAL := 0.0;
    rMaxDeltaU2                 : REAL := 0.0;
END_VAR
""")

    # -------------------------------------------------------------------------
    # PART 5: PHASE 0 - Deterministic Matrix Initialization
    # -------------------------------------------------------------------------
    parts.append("""(* ============================================================================================================ *)
(* PHASE 0: DETERMINISTIC ONE-TIME INITIALIZATION OF DISCRETE STATE-SPACE & MPC MATRICES                         *)
(* ============================================================================================================ *)
IF NOT bInitialized THEN
    (* -------------------------------------------------------------------------------------------------------- *)
    (* 4x4 DISCRETE STATE TRANSITION MATRIX A (x[k+1] = A * x[k] + B * u[k])                                    *)
    (* Linearized continuous model discretized via bilinear Tustin / Euler integration at Ts = 0.0020 s:        *)
    (* Row 1: Looper Angular Elevation Dynamics (d(theta)/dt = omega_looper)                                    *)
    (* -------------------------------------------------------------------------------------------------------- *)
    A[1, 1] := 0.988450; (* Looper Arm Mechanical Stiffness & Inertial Damping Natural Decay Ratio *)
    A[1, 2] := -0.000428; (* Negative Coupling: Dynamic Strip Tension Retarding Looper Arm Elevation *)
    A[1, 3] := 0.006120; (* Mill Stand Roll Velocity Mismatch Transfer into Interstand Loop Kinematics *)
    A[1, 4] := 0.002485; (* Hydraulic Cylinder Differential Pressure Chamber Acceleration Coupling *)

    (* -------------------------------------------------------------------------------------------------------- *)
    (* Row 2: Strip Dynamic Specific Tension Dynamics (d(sigma)/dt = E/L * (Delta_v + dL/dtheta * d(theta)/dt)) *)
    (* -------------------------------------------------------------------------------------------------------- *)
    A[2, 1] := 0.048750; (* Geometric Looper Elevation Arc Growth Modulating Dynamic Strip Tension *)
    A[2, 2] := 0.974200; (* Viscoelastic Relaxation of High-Temperature Austenitic Strip Continuum *)
    A[2, 3] := -0.084500; (* Interstand Roll Velocity Mismatch Inducing Direct Dynamic Tension Strain *)
    A[2, 4] := 0.001150; (* Hydraulic Cylinder Dynamic Pressure Transient Elastic Deflection Feed *)

    (* -------------------------------------------------------------------------------------------------------- *)
    (* Row 3: Roll Peripheral Linear Velocity Mismatch Dynamics (d(Delta_v)/dt = -1/tau * Delta_v)              *)
    (* -------------------------------------------------------------------------------------------------------- *)
    A[3, 1] := 0.000085; (* Strip Tension Reaction Torque Reflected into Work Roll Motor Drive Spindle *)
    A[3, 2] := 0.000320; (* Stand Roll Bite Neutral Point Slip Migration due to Tension Fluctuations *)
    A[3, 3] := 0.952380; (* Main Stand 7000 kW AC Cycloconverter Drive Speed Loop Closed-Loop Response *)
    A[3, 4] := 0.000000; (* Direct Hydraulic Pressure Cross-Coupling into Roll Spindles (Negligible) *)

    (* -------------------------------------------------------------------------------------------------------- *)
    (* Row 4: Hydraulic Cylinder Differential Pressure Dynamics (d(Delta_p)/dt = -1/tau_hyd * Delta_p)         *)
    (* -------------------------------------------------------------------------------------------------------- *)
    A[4, 1] := -0.065200; (* Piston Displacement Volume Flow Counter-Emf Induced by Looper Angular Motion *)
    A[4, 2] := 0.008450; (* Load Reaction Backpressure Transmission through Cylinder Rod Linkage *)
    A[4, 3] := 0.000000; (* Direct Velocity Mismatch Feed into Hydraulic Manifold Fluid Cavity *)
    A[4, 4] := 0.925000; (* Moog D638 Servovalve Hydraulic Port Flow Compressibility Decay Constant *)

    (* -------------------------------------------------------------------------------------------------------- *)
    (* 4x2 DISCRETE ACTUATOR COUPLING MATRIX B (x[k+1] = A * x[k] + B * u[k])                                    *)
    (* Inputs: u_1 = Servovalve Command [%], u_2 = Stand i+1 Speed Trim [%]                                      *)
    (* -------------------------------------------------------------------------------------------------------- *)
    B[1, 1] := 0.018500; (* Servovalve Spool Displacement Flow Accurately Driving Looper Arm Angular Velocity *)
    B[1, 2] := -0.000150; (* Stand Speed Trim Indirect Influence on Looper Arm Geometric Trajectory *)

    B[2, 1] := 0.024500; (* Hydraulic Servovalve Acceleration Rapidly Straining Interstand Strip Span *)
    B[2, 2] := 0.125000; (* Stand i+1 Speed Trim Accurately Driving Longitudinal Elastic Strip Tension *)

    B[3, 1] := 0.000000; (* Looper Servovalve Decoupled from Stand Main Motor Cycloconverter Speed Spindle *)
    B[3, 2] := -0.047620; (* Stand i+1 Main Drive Motor Speed Closed-Loop Velocity Correction Gain *)

    B[4, 1] := 0.854000; (* Moog D638 Servovalve Direct Chamber Differential Pressure Building Coefficient *)
    B[4, 2] := 0.000000; (* Main Mill Stand Roll Motor Speed Trim Decoupled from Hydraulic Manifold Cavity *)

    (* -------------------------------------------------------------------------------------------------------- *)
    (* 4x4 MEASUREMENT COUPLING MATRIX C & 4x2 DIRECT FEEDTHROUGH MATRIX D                                      *)
    (* -------------------------------------------------------------------------------------------------------- *)
    C[1, 1] := 1.0; C[1, 2] := 0.0; C[1, 3] := 0.0; C[1, 4] := 0.0;
    C[2, 1] := 0.0; C[2, 2] := 1.0; C[2, 3] := 0.0; C[2, 4] := 0.0;
    C[3, 1] := 0.0; C[3, 2] := 0.0; C[3, 3] := 1.0; C[3, 4] := 0.0;
    C[4, 1] := 0.0; C[4, 2] := 0.0; C[4, 3] := 0.0; C[4, 4] := 1.0;

    D[1, 1] := 0.0; D[1, 2] := 0.0;
    D[2, 1] := 0.0; D[2, 2] := 0.0;
    D[3, 1] := 0.0; D[3, 2] := 0.0;
    D[4, 1] := 0.0; D[4, 2] := 0.0;

    (* -------------------------------------------------------------------------------------------------------- *)
    (* MODEL PREDICTIVE CONTROL (MPC) QUADRATIC PENALTY MATRICES: Q, R, P, R_delta                              *)
    (* -------------------------------------------------------------------------------------------------------- *)
    Q[1, 1] := 125.0; Q[1, 2] := 0.0;   Q[1, 3] := 0.0;   Q[1, 4] := 0.0;  (* Looper Arm Elevation Error Cost *)
    Q[2, 1] := 0.0;   Q[2, 2] := 48.0;  Q[2, 3] := 0.0;   Q[2, 4] := 0.0;  (* Strip Specific Tension Error Cost *)
    Q[3, 1] := 0.0;   Q[3, 2] := 0.0;   Q[3, 3] := 320.0; Q[3, 4] := 0.0;  (* Roll Linear Velocity Mismatch Cost *)
    Q[4, 1] := 0.0;   Q[4, 2] := 0.0;   Q[4, 3] := 0.0;   Q[4, 4] := 8.5;  (* Hydraulic Cylinder Pressure Error Cost *)

    R[1, 1] := 2.80;  R[1, 2] := 0.0;  (* Servovalve Spool Current Effort Penalty *)
    R[2, 1] := 0.0;   R[2, 2] := 16.50; (* Main Mill Drive Roll Speed Trim Effort Penalty *)

    P[1, 1] := 260.0; P[1, 2] := 0.0;   P[1, 3] := 0.0;   P[1, 4] := 0.0;  (* Looper Arm Elevation Terminal Cost *)
    P[2, 1] := 0.0;   P[2, 2] := 98.0;  P[2, 3] := 0.0;   P[2, 4] := 0.0;  (* Strip Specific Tension Terminal Cost *)
    P[3, 1] := 0.0;   P[3, 2] := 0.0;   P[3, 3] := 650.0; P[3, 4] := 0.0;  (* Velocity Mismatch Terminal Cost *)
    P[4, 1] := 0.0;   P[4, 2] := 0.0;   P[4, 3] := 0.0;   P[4, 4] := 18.5; (* Differential Pressure Terminal Cost *)

    R_delta[1, 1] := 18.50; R_delta[1, 2] := 0.0;   (* Servovalve Spool Velocity Slew Penalty *)
    R_delta[2, 1] := 0.0;   R_delta[2, 2] := 88.00;  (* Stand Roll Motor Acceleration Slew Penalty *)

    (* Initialize Filter Buffers to Baseline Neutral Conditions *)
    FOR idxStep := 0 TO 4 DO
        bufAngle[idxStep] := -5.0;
        bufTension[idxStep] := 0.0;
        bufPress[idxStep] := 0.0;
        bufVelMismatch[idxStep] := 0.0;
    END_FOR;

    (* Initialize Receding Horizon Trajectory Arrays *)
    FOR idxStep := 0 TO 5 DO
        u_traj[idxStep, 1] := 0.0;
        u_traj[idxStep, 2] := 0.0;
    END_FOR;

    bInitialized := TRUE;
END_IF;
""")

    # -------------------------------------------------------------------------
    # PART 6: PHASE 1 - 2oo3 TMR Sensor Redundancy Voting
    # -------------------------------------------------------------------------
    parts.append("""(* ============================================================================================================ *)
(* PHASE 1: 2oo3 TRIPLE MODULAR REDUNDANCY (TMR) SENSOR VOTING WITH DISCREPANCY TIMERS                          *)
(* ============================================================================================================ *)
(* Master Permissive Verification *)
IF NOT bEnable OR NOT bEmergencyStop THEN
    bActive := FALSE;
    bBusy := FALSE;
    bError := NOT bEmergencyStop;
    rServovalveCmd_pct := 0.0;
    rServovalveCurrent_mA := 0.0;
    rMillSpeedTrim_pct := 0.0;
    rMillSpeedTrim_ms := 0.0;
    nStateCurrent := 14; (* Safe Lockout Mode *)
    nFsmState := nStateCurrent;
    dwStatusWord := 16#00000000;
    RETURN;
END_IF;

bActive := TRUE;

(* ------------------------------------------------------------------------------------------------------------ *)
(* SUB-PHASE 1A: 2oo3 TMR VOTING ON LOOPER ARM ANGULAR POSITION RESOLVERS                                       *)
(* ------------------------------------------------------------------------------------------------------------ *)
(* 1. Individual Channel Validity Bounds Checking [-10.0 deg to +50.0 deg] *)
bAngleValid_A := (rAngle_ChA_deg >= -10.0) AND (rAngle_ChA_deg <= 50.0);
bAngleValid_B := (rAngle_ChB_deg >= -10.0) AND (rAngle_ChB_deg <= 50.0);
bAngleValid_C := (rAngle_ChC_deg >= -10.0) AND (rAngle_ChC_deg <= 50.0);

(* 2. Pairwise Discrepancy Monitoring *)
bAngleDisc_AB := ABS(rAngle_ChA_deg - rAngle_ChB_deg) > rAngleDiscrepancyLimit_deg;
bAngleDisc_BC := ABS(rAngle_ChB_deg - rAngle_ChC_deg) > rAngleDiscrepancyLimit_deg;
bAngleDisc_AC := ABS(rAngle_ChA_deg - rAngle_ChC_deg) > rAngleDiscrepancyLimit_deg;

(* Discrepancy Integration Timer AB *)
IF bAngleDisc_AB AND bAngleValid_A AND bAngleValid_B THEN
    rAngleDiscTimer_AB_s := rAngleDiscTimer_AB_s + rScanCycleTime_s;
ELSE
    rAngleDiscTimer_AB_s := MAX(0.0, rAngleDiscTimer_AB_s - (rScanCycleTime_s * 2.0));
END_IF;

(* Discrepancy Integration Timer BC *)
IF bAngleDisc_BC AND bAngleValid_B AND bAngleValid_C THEN
    rAngleDiscTimer_BC_s := rAngleDiscTimer_BC_s + rScanCycleTime_s;
ELSE
    rAngleDiscTimer_BC_s := MAX(0.0, rAngleDiscTimer_BC_s - (rScanCycleTime_s * 2.0));
END_IF;

(* Discrepancy Integration Timer AC *)
IF bAngleDisc_AC AND bAngleValid_A AND bAngleValid_C THEN
    rAngleDiscTimer_AC_s := rAngleDiscTimer_AC_s + rScanCycleTime_s;
ELSE
    rAngleDiscTimer_AC_s := MAX(0.0, rAngleDiscTimer_AC_s - (rScanCycleTime_s * 2.0));
END_IF;

(* Fault Isolation Logic: Identify Outlying Channel *)
IF (rAngleDiscTimer_AB_s > rTmrMaxDiscrepancyTime_s) AND (rAngleDiscTimer_AC_s > rTmrMaxDiscrepancyTime_s) THEN
    bAngleTrip_A := TRUE; (* Channel A Confirmed Faulty by Cross-Verification with B & C *)
END_IF;
IF (rAngleDiscTimer_AB_s > rTmrMaxDiscrepancyTime_s) AND (rAngleDiscTimer_BC_s > rTmrMaxDiscrepancyTime_s) THEN
    bAngleTrip_B := TRUE; (* Channel B Confirmed Faulty by Cross-Verification with A & C *)
END_IF;
IF (rAngleDiscTimer_BC_s > rTmrMaxDiscrepancyTime_s) AND (rAngleDiscTimer_AC_s > rTmrMaxDiscrepancyTime_s) THEN
    bAngleTrip_C := TRUE; (* Channel C Confirmed Faulty by Cross-Verification with A & B *)
END_IF;

(* Automatic Fault Reset Condition *)
IF bReset THEN
    bAngleTrip_A := FALSE;
    bAngleTrip_B := FALSE;
    bAngleTrip_C := FALSE;
    rAngleDiscTimer_AB_s := 0.0;
    rAngleDiscTimer_BC_s := 0.0;
    rAngleDiscTimer_AC_s := 0.0;
END_IF;

(* Count Healthy Available Angle Resolvers *)
nAngleHealthyCount := 0;
IF bAngleValid_A AND NOT bAngleTrip_A THEN nAngleHealthyCount := nAngleHealthyCount + 1; END_IF;
IF bAngleValid_B AND NOT bAngleTrip_B THEN nAngleHealthyCount := nAngleHealthyCount + 1; END_IF;
IF bAngleValid_C AND NOT bAngleTrip_C THEN nAngleHealthyCount := nAngleHealthyCount + 1; END_IF;

(* 3. Voting Selection & Bumpless Degradation *)
IF nAngleHealthyCount = 3 THEN
    (* Triplex Median Voting: Select Middle Numerical Value *)
    IF ((rAngle_ChA_deg >= rAngle_ChB_deg) AND (rAngle_ChA_deg <= rAngle_ChC_deg)) OR
       ((rAngle_ChA_deg <= rAngle_ChB_deg) AND (rAngle_ChA_deg >= rAngle_ChC_deg)) THEN
        rVotedAngleRaw_deg := rAngle_ChA_deg;
    ELSIF ((rAngle_ChB_deg >= rAngle_ChA_deg) AND (rAngle_ChB_deg <= rAngle_ChC_deg)) OR
          ((rAngle_ChB_deg <= rAngle_ChA_deg) AND (rAngle_ChB_deg >= rAngle_ChC_deg)) THEN
        rVotedAngleRaw_deg := rAngle_ChB_deg;
    ELSE
        rVotedAngleRaw_deg := rAngle_ChC_deg;
    END_IF;
    bTmrDegradedAngle := FALSE;
ELSIF nAngleHealthyCount = 2 THEN
    (* Duplex Degradation: Mean of Surviving Pair *)
    IF (bAngleValid_A AND NOT bAngleTrip_A) AND (bAngleValid_B AND NOT bAngleTrip_B) THEN
        rVotedAngleRaw_deg := (rAngle_ChA_deg + rAngle_ChB_deg) * 0.50;
    ELSIF (bAngleValid_B AND NOT bAngleTrip_B) AND (bAngleValid_C AND NOT bAngleTrip_C) THEN
        rVotedAngleRaw_deg := (rAngle_ChB_deg + rAngle_ChC_deg) * 0.50;
    ELSE
        rVotedAngleRaw_deg := (rAngle_ChA_deg + rAngle_ChC_deg) * 0.50;
    END_IF;
    bTmrDegradedAngle := TRUE;
ELSIF nAngleHealthyCount = 1 THEN
    (* Simplex Degradation: Pass Surviving Sensor with Warning *)
    IF bAngleValid_A AND NOT bAngleTrip_A THEN
        rVotedAngleRaw_deg := rAngle_ChA_deg;
    ELSIF bAngleValid_B AND NOT bAngleTrip_B THEN
        rVotedAngleRaw_deg := rAngle_ChB_deg;
    ELSE
        rVotedAngleRaw_deg := rAngle_ChC_deg;
    END_IF;
    bTmrDegradedAngle := TRUE;
ELSE
    (* Total Angle Sensor Failure: Safe Default & Fault Transition *)
    rVotedAngleRaw_deg := -5.0;
    bTmrDegradedAngle := TRUE;
    bError := TRUE;
END_IF;

(* First-Order Low-Pass Bumpless Filtering on Angle (Cutoff fc = 35 Hz) *)
rVotedAngleFiltered_deg := rVotedAngleFiltered_deg + 0.354 * (rVotedAngleRaw_deg - rVotedAngleFiltered_deg);
rVotedAngle_deg := rVotedAngleFiltered_deg;

(* ------------------------------------------------------------------------------------------------------------ *)
(* SUB-PHASE 1B: 2oo3 TMR VOTING ON STRIP DYNAMIC SPECIFIC TENSION LOAD CELLS                                   *)
(* ------------------------------------------------------------------------------------------------------------ *)
(* 1. Individual Channel Validity Bounds Checking [-5.0 N/mm2 to +80.0 N/mm2] *)
bTensionValid_A := (rTension_ChA_Nmm2 >= -5.0) AND (rTension_ChA_Nmm2 <= 80.0);
bTensionValid_B := (rTension_ChB_Nmm2 >= -5.0) AND (rTension_ChB_Nmm2 <= 80.0);
bTensionValid_C := (rTension_ChC_Nmm2 >= -5.0) AND (rTension_ChC_Nmm2 <= 80.0);

(* 2. Pairwise Discrepancy Monitoring *)
bTensionDisc_AB := ABS(rTension_ChA_Nmm2 - rTension_ChB_Nmm2) > rTensionDiscrepancyLimit_Nmm2;
bTensionDisc_BC := ABS(rTension_ChB_Nmm2 - rTension_ChC_Nmm2) > rTensionDiscrepancyLimit_Nmm2;
bTensionDisc_AC := ABS(rTension_ChA_Nmm2 - rTension_ChC_Nmm2) > rTensionDiscrepancyLimit_Nmm2;

(* Discrepancy Integration Timer AB *)
IF bTensionDisc_AB AND bTensionValid_A AND bTensionValid_B THEN
    rTensionDiscTimer_AB_s := rTensionDiscTimer_AB_s + rScanCycleTime_s;
ELSE
    rTensionDiscTimer_AB_s := MAX(0.0, rTensionDiscTimer_AB_s - (rScanCycleTime_s * 2.0));
END_IF;

(* Discrepancy Integration Timer BC *)
IF bTensionDisc_BC AND bTensionValid_B AND bTensionValid_C THEN
    rTensionDiscTimer_BC_s := rTensionDiscTimer_BC_s + rScanCycleTime_s;
ELSE
    rTensionDiscTimer_BC_s := MAX(0.0, rTensionDiscTimer_BC_s - (rScanCycleTime_s * 2.0));
END_IF;

(* Discrepancy Integration Timer AC *)
IF bTensionDisc_AC AND bTensionValid_A AND bTensionValid_C THEN
    rTensionDiscTimer_AC_s := rTensionDiscTimer_AC_s + rScanCycleTime_s;
ELSE
    rTensionDiscTimer_AC_s := MAX(0.0, rTensionDiscTimer_AC_s - (rScanCycleTime_s * 2.0));
END_IF;

(* Fault Isolation Logic: Identify Outlying Tension Sensor *)
IF (rTensionDiscTimer_AB_s > rTmrMaxDiscrepancyTime_s) AND (rTensionDiscTimer_AC_s > rTmrMaxDiscrepancyTime_s) THEN
    bTensionTrip_A := TRUE;
END_IF;
IF (rTensionDiscTimer_AB_s > rTmrMaxDiscrepancyTime_s) AND (rTensionDiscTimer_BC_s > rTmrMaxDiscrepancyTime_s) THEN
    bTensionTrip_B := TRUE;
END_IF;
IF (rTensionDiscTimer_BC_s > rTmrMaxDiscrepancyTime_s) AND (rTensionDiscTimer_AC_s > rTmrMaxDiscrepancyTime_s) THEN
    bTensionTrip_C := TRUE;
END_IF;

IF bReset THEN
    bTensionTrip_A := FALSE;
    bTensionTrip_B := FALSE;
    bTensionTrip_C := FALSE;
    rTensionDiscTimer_AB_s := 0.0;
    rTensionDiscTimer_BC_s := 0.0;
    rTensionDiscTimer_AC_s := 0.0;
END_IF;

(* Count Healthy Tension Load Cells *)
nTensionHealthyCount := 0;
IF bTensionValid_A AND NOT bTensionTrip_A THEN nTensionHealthyCount := nTensionHealthyCount + 1; END_IF;
IF bTensionValid_B AND NOT bTensionTrip_B THEN nTensionHealthyCount := nTensionHealthyCount + 1; END_IF;
IF bTensionValid_C AND NOT bTensionTrip_C THEN nTensionHealthyCount := nTensionHealthyCount + 1; END_IF;

(* Voting & Degradation Logic *)
IF nTensionHealthyCount = 3 THEN
    IF ((rTension_ChA_Nmm2 >= rTension_ChB_Nmm2) AND (rTension_ChA_Nmm2 <= rTension_ChC_Nmm2)) OR
       ((rTension_ChA_Nmm2 <= rTension_ChB_Nmm2) AND (rTension_ChA_Nmm2 >= rTension_ChC_Nmm2)) THEN
        rVotedTensionRaw_Nmm2 := rTension_ChA_Nmm2;
    ELSIF ((rTension_ChB_Nmm2 >= rTension_ChA_Nmm2) AND (rTension_ChB_Nmm2 <= rTension_ChC_Nmm2)) OR
          ((rTension_ChB_Nmm2 <= rTension_ChA_Nmm2) AND (rTension_ChB_Nmm2 >= rTension_ChC_Nmm2)) THEN
        rVotedTensionRaw_Nmm2 := rTension_ChB_Nmm2;
    ELSE
        rVotedTensionRaw_Nmm2 := rTension_ChC_Nmm2;
    END_IF;
    bTmrDegradedTension := FALSE;
ELSIF nTensionHealthyCount = 2 THEN
    IF (bTensionValid_A AND NOT bTensionTrip_A) AND (bTensionValid_B AND NOT bTensionTrip_B) THEN
        rVotedTensionRaw_Nmm2 := (rTension_ChA_Nmm2 + rTension_ChB_Nmm2) * 0.50;
    ELSIF (bTensionValid_B AND NOT bTensionTrip_B) AND (bTensionValid_C AND NOT bTensionTrip_C) THEN
        rVotedTensionRaw_Nmm2 := (rTension_ChB_Nmm2 + rTension_ChC_Nmm2) * 0.50;
    ELSE
        rVotedTensionRaw_Nmm2 := (rTension_ChA_Nmm2 + rTension_ChC_Nmm2) * 0.50;
    END_IF;
    bTmrDegradedTension := TRUE;
ELSIF nTensionHealthyCount = 1 THEN
    IF bTensionValid_A AND NOT bTensionTrip_A THEN
        rVotedTensionRaw_Nmm2 := rTension_ChA_Nmm2;
    ELSIF bTensionValid_B AND NOT bTensionTrip_B THEN
        rVotedTensionRaw_Nmm2 := rTension_ChB_Nmm2;
    ELSE
        rVotedTensionRaw_Nmm2 := rTension_ChC_Nmm2;
    END_IF;
    bTmrDegradedTension := TRUE;
ELSE
    rVotedTensionRaw_Nmm2 := 0.0;
    bTmrDegradedTension := TRUE;
    bError := TRUE;
END_IF;

rVotedTensionFiltered_Nmm2 := rVotedTensionFiltered_Nmm2 + 0.285 * (rVotedTensionRaw_Nmm2 - rVotedTensionFiltered_Nmm2);
rVotedTension_Nmm2 := rVotedTensionFiltered_Nmm2;

(* ------------------------------------------------------------------------------------------------------------ *)
(* SUB-PHASE 1C: 2oo3 TMR VOTING ON CYLINDER DIFFERENTIAL PRESSURE TRANSMITTERS                                 *)
(* ------------------------------------------------------------------------------------------------------------ *)
bPressValid_A := (rDiffPress_ChA_bar >= -20.0) AND (rDiffPress_ChA_bar <= 320.0);
bPressValid_B := (rDiffPress_ChB_bar >= -20.0) AND (rDiffPress_ChB_bar <= 320.0);
bPressValid_C := (rDiffPress_ChC_bar >= -20.0) AND (rDiffPress_ChC_bar <= 320.0);

bPressDisc_AB := ABS(rDiffPress_ChA_bar - rDiffPress_ChB_bar) > rPressDiscrepancyLimit_bar;
bPressDisc_BC := ABS(rDiffPress_ChB_bar - rDiffPress_ChC_bar) > rPressDiscrepancyLimit_bar;
bPressDisc_AC := ABS(rDiffPress_ChA_bar - rDiffPress_ChC_bar) > rPressDiscrepancyLimit_bar;

IF bPressDisc_AB AND bPressValid_A AND bPressValid_B THEN
    rPressDiscTimer_AB_s := rPressDiscTimer_AB_s + rScanCycleTime_s;
ELSE
    rPressDiscTimer_AB_s := MAX(0.0, rPressDiscTimer_AB_s - (rScanCycleTime_s * 2.0));
END_IF;

IF bPressDisc_BC AND bPressValid_B AND bPressValid_C THEN
    rPressDiscTimer_BC_s := rPressDiscTimer_BC_s + rScanCycleTime_s;
ELSE
    rPressDiscTimer_BC_s := MAX(0.0, rPressDiscTimer_BC_s - (rScanCycleTime_s * 2.0));
END_IF;

IF bPressDisc_AC AND bPressValid_A AND bPressValid_C THEN
    rPressDiscTimer_AC_s := rPressDiscTimer_AC_s + rScanCycleTime_s;
ELSE
    rPressDiscTimer_AC_s := MAX(0.0, rPressDiscTimer_AC_s - (rScanCycleTime_s * 2.0));
END_IF;

IF (rPressDiscTimer_AB_s > rTmrMaxDiscrepancyTime_s) AND (rPressDiscTimer_AC_s > rTmrMaxDiscrepancyTime_s) THEN
    bPressTrip_A := TRUE;
END_IF;
IF (rPressDiscTimer_AB_s > rTmrMaxDiscrepancyTime_s) AND (rPressDiscTimer_BC_s > rTmrMaxDiscrepancyTime_s) THEN
    bPressTrip_B := TRUE;
END_IF;
IF (rPressDiscTimer_BC_s > rTmrMaxDiscrepancyTime_s) AND (rPressDiscTimer_AC_s > rTmrMaxDiscrepancyTime_s) THEN
    bPressTrip_C := TRUE;
END_IF;

IF bReset THEN
    bPressTrip_A := FALSE;
    bPressTrip_B := FALSE;
    bPressTrip_C := FALSE;
    rPressDiscTimer_AB_s := 0.0;
    rPressDiscTimer_BC_s := 0.0;
    rPressDiscTimer_AC_s := 0.0;
END_IF;

nPressHealthyCount := 0;
IF bPressValid_A AND NOT bPressTrip_A THEN nPressHealthyCount := nPressHealthyCount + 1; END_IF;
IF bPressValid_B AND NOT bPressTrip_B THEN nPressHealthyCount := nPressHealthyCount + 1; END_IF;
IF bPressValid_C AND NOT bPressTrip_C THEN nPressHealthyCount := nPressHealthyCount + 1; END_IF;

IF nPressHealthyCount = 3 THEN
    IF ((rDiffPress_ChA_bar >= rDiffPress_ChB_bar) AND (rDiffPress_ChA_bar <= rDiffPress_ChC_bar)) OR
       ((rDiffPress_ChA_bar <= rDiffPress_ChB_bar) AND (rDiffPress_ChA_bar >= rDiffPress_ChC_bar)) THEN
        rVotedPressRaw_bar := rDiffPress_ChA_bar;
    ELSIF ((rDiffPress_ChB_bar >= rDiffPress_ChA_bar) AND (rDiffPress_ChB_bar <= rDiffPress_ChC_bar)) OR
          ((rDiffPress_ChB_bar <= rDiffPress_ChA_bar) AND (rDiffPress_ChB_bar >= rDiffPress_ChC_bar)) THEN
        rVotedPressRaw_bar := rDiffPress_ChB_bar;
    ELSE
        rVotedPressRaw_bar := rDiffPress_ChC_bar;
    END_IF;
    bTmrDegradedPress := FALSE;
ELSIF nPressHealthyCount = 2 THEN
    IF (bPressValid_A AND NOT bPressTrip_A) AND (bPressValid_B AND NOT bPressTrip_B) THEN
        rVotedPressRaw_bar := (rDiffPress_ChA_bar + rDiffPress_ChB_bar) * 0.50;
    ELSIF (bPressValid_B AND NOT bPressTrip_B) AND (bPressValid_C AND NOT bPressTrip_C) THEN
        rVotedPressRaw_bar := (rDiffPress_ChB_bar + rDiffPress_ChC_bar) * 0.50;
    ELSE
        rVotedPressRaw_bar := (rDiffPress_ChA_bar + rDiffPress_ChC_bar) * 0.50;
    END_IF;
    bTmrDegradedPress := TRUE;
ELSIF nPressHealthyCount = 1 THEN
    IF bPressValid_A AND NOT bPressTrip_A THEN
        rVotedPressRaw_bar := rDiffPress_ChA_bar;
    ELSIF bPressValid_B AND NOT bPressTrip_B THEN
        rVotedPressRaw_bar := rDiffPress_ChB_bar;
    ELSE
        rVotedPressRaw_bar := rDiffPress_ChC_bar;
    END_IF;
    bTmrDegradedPress := TRUE;
ELSE
    rVotedPressRaw_bar := 0.0;
    bTmrDegradedPress := TRUE;
    bError := TRUE;
END_IF;

rVotedPressFiltered_bar := rVotedPressFiltered_bar + 0.380 * (rVotedPressRaw_bar - rVotedPressFiltered_bar);
rVotedDiffPress_bar := rVotedPressFiltered_bar;
""")

    # -------------------------------------------------------------------------
    # PART 7: PHASE 2 - First-Principles Cyber-Physical Model & State-Space
    # -------------------------------------------------------------------------
    parts.append("""(* ============================================================================================================ *)
(* PHASE 2: FIRST-PRINCIPLES CYBER-PHYSICAL STATE-SPACE ESTIMATION & MASS FLOW MODEL                             *)
(* ============================================================================================================ *)
(* 1. High-Temperature Metallurgical Young's Modulus Compensation *)
(* Steel elastic modulus drops significantly from 210 GPa at 20 deg C to ~110-120 GPa at hot rolling temperatures *)
rDynamicYoungsModulus_MPa := MAX(75000.0, MIN(160000.0, 210000.0 - (105.0 * (rStripTemp_degC - 20.0))));

(* 2. Savitzky-Golay 5-Point Rolling Window Signal Conditioning *)
nSgIndex := (nSgIndex + 1) MOD 5;
bufAngle[nSgIndex] := rVotedAngle_deg;
bufTension[nSgIndex] := rVotedTension_Nmm2;
bufPress[nSgIndex] := rVotedDiffPress_bar;
bufVelMismatch[nSgIndex] := rStandSpeedUpstream_ms - rStandSpeedDownstream_ms;

(* Savitzky-Golay quadratic 5-point smoothing filter convolution coefficients: [-3, 12, 17, 12, -3] / 35 *)
y_meas[1] := ((-3.0 * bufAngle[(nSgIndex + 1) MOD 5]) +
              (12.0 * bufAngle[(nSgIndex + 2) MOD 5]) +
              (17.0 * bufAngle[(nSgIndex + 3) MOD 5]) +
              (12.0 * bufAngle[(nSgIndex + 4) MOD 5]) +
              (-3.0 * bufAngle[nSgIndex])) / 35.0;

y_meas[2] := ((-3.0 * bufTension[(nSgIndex + 1) MOD 5]) +
              (12.0 * bufTension[(nSgIndex + 2) MOD 5]) +
              (17.0 * bufTension[(nSgIndex + 3) MOD 5]) +
              (12.0 * bufTension[(nSgIndex + 4) MOD 5]) +
              (-3.0 * bufTension[nSgIndex])) / 35.0;

y_meas[3] := ((-3.0 * bufVelMismatch[(nSgIndex + 1) MOD 5]) +
              (12.0 * bufVelMismatch[(nSgIndex + 2) MOD 5]) +
              (17.0 * bufVelMismatch[(nSgIndex + 3) MOD 5]) +
              (12.0 * bufVelMismatch[(nSgIndex + 4) MOD 5]) +
              (-3.0 * bufVelMismatch[nSgIndex])) / 35.0;

y_meas[4] := ((-3.0 * bufPress[(nSgIndex + 1) MOD 5]) +
              (12.0 * bufPress[(nSgIndex + 2) MOD 5]) +
              (17.0 * bufPress[(nSgIndex + 3) MOD 5]) +
              (12.0 * bufPress[(nSgIndex + 4) MOD 5]) +
              (-3.0 * bufPress[nSgIndex])) / 35.0;

(* 3. Looper Mechanical Kinematics & Angular Velocity *)
rLooperAngleRad := y_meas[1] * 0.01745329; (* Convert deg to rad *)
rLooperAngularVelocity_rads := (y_meas[1] - rPrevAngle_deg) * 0.01745329 / rScanCycleTime_s;
rPrevAngle_deg := y_meas[1];

(* Geometric Interstand Strip Storage Arc Length Calculation *)
(* Interstand geometry: passline distance L_span = 5.5 m, looper pivot at 2.75 m *)
rStorageDerivative_m_rad := 2.0 * rLooperArmLength_m * SIN(MAX(0.01, rLooperAngleRad * 0.50));
rStripLengthStored_m := rInterstandDistance_m + (rStorageDerivative_m_rad * rLooperAngleRad);
rLoopLengthActual_m := rStripLengthStored_m;

(* Strip Contact Wrap Angle gamma(theta) *)
rStripContactAngle_deg := MAX(0.50, y_meas[1] * 0.925);

(* 4. Forward Slip & Actual Strip Surface Velocities (Bland & Ford / Sims Model) *)
rForwardSlipUpstream := 0.035 + (0.00085 * (rRollBiteForceUpstream_kN / MAX(100.0, rStripWidth_mm)));
rForwardSlipDownstream := 0.032 + (0.00078 * (rRollBiteForceDownstream_kN / MAX(100.0, rStripWidth_mm)));

rStripSpeedUpstream_ms := rStandSpeedUpstream_ms * (1.0 + rForwardSlipUpstream);
rStripSpeedDownstream_ms := rStandSpeedDownstream_ms * (1.0 + rForwardSlipDownstream);

(* Interstand Volumetric Mass Flow Rate Conservation *)
rMassFlowUpstream_m3s := rStripSpeedUpstream_ms * (rStripThickness_mm * 0.001) * (rStripWidth_mm * 0.001);
rMassFlowDownstream_m3s := rStripSpeedDownstream_ms * (rStripThickness_mm * 0.001) * (rStripWidth_mm * 0.001);

IF rMassFlowUpstream_m3s > 0.001 THEN
    rMassFlowMismatch_pct := ((rMassFlowUpstream_m3s - rMassFlowDownstream_m3s) / rMassFlowUpstream_m3s) * 100.0;
ELSE
    rMassFlowMismatch_pct := 0.0;
END_IF;

(* Dynamic Cobble Formation Probability Metric Calculation *)
(* Cobble risk surges when mass flow mismatch is positive (strip accumulation) and tension collapses *)
rCobbleRiskIndex_pct := MAX(0.0, MIN(100.0,
    (MAX(0.0, rMassFlowMismatch_pct) * 8.50) +
    (MAX(0.0, (12.0 - y_meas[2])) * 4.25) +
    (MAX(0.0, (-rLooperAngularVelocity_rads)) * 12.00)
));

(* 5. Total Strip Dynamic Tension Force & Mechanical Torque Balances *)
rStripTensionTotal_kN := y_meas[2] * (rStripThickness_mm * 0.001) * (rStripWidth_mm * 0.001) * 1000.0;

(* Hydraulic Net Lifting Torque: T_hyd = A_piston * Delta_p * r_lever *)
rTorqueHydraulic_kNm := (rCylinderAreaCap_m2 * (y_meas[4] * 100000.0) * rLooperLeverArmCyl_m) / 1000.0;

(* Strip Tension Reaction Torque: T_tension = 2.0 * F_tension * sin(gamma/2) * R_arm *)
rTorqueStripTension_kNm := 2.0 * rStripTensionTotal_kN * SIN(rStripContactAngle_deg * 0.01745329 * 0.50) * rLooperArmLength_m;

(* Deadweight Tare & Strip Gravity Torques *)
rTorqueLooperTare_kNm := (rLooperRollMass_kg * 9.81 * rLooperArmLength_m * COS(rLooperAngleRad)) / 1000.0;
rTorqueStripWeight_kNm := (rSteelDensity_kgm3 * (rStripThickness_mm * 0.001) * (rStripWidth_mm * 0.001) *
                          rInterstandDistance_m * 9.81 * rLooperArmLength_m * COS(rLooperAngleRad) * 0.50) / 1000.0;
rTorqueBending_kNm := (rDynamicYoungsModulus_MPa * (rStripWidth_mm * 0.001) * (rStripThickness_mm * 0.001)**3) /
                      (12.0 * rLooperRollRadius_m * 1000.0);

rLooperTorqueHyd_kNm := rTorqueHydraulic_kNm;
rLooperTorqueLoad_kNm := rTorqueStripTension_kNm + rTorqueLooperTare_kNm + rTorqueStripWeight_kNm + rTorqueBending_kNm;

(* 6. Explicit 4x4 State Space Observer Update *)
x[1] := y_meas[1]; (* Looper Angle [deg] *)
x[2] := y_meas[2]; (* Strip Tension [N/mm2] *)
x[3] := y_meas[3]; (* Roll Velocity Mismatch [m/s] *)
x[4] := y_meas[4]; (* Cylinder Differential Pressure [bar] *)

(* Discrete One-Step Ahead Explicit State Propagation (x_hat[k+1] = A * x[k] + B * u[k]) *)
x_hat[1] := (A[1, 1] * x[1]) + (A[1, 2] * x[2]) + (A[1, 3] * x[3]) + (A[1, 4] * x[4]) +
            (B[1, 1] * u_prev[1]) + (B[1, 2] * u_prev[2]);

x_hat[2] := (A[2, 1] * x[1]) + (A[2, 2] * x[2]) + (A[2, 3] * x[3]) + (A[2, 4] * x[4]) +
            (B[2, 1] * u_prev[1]) + (B[2, 2] * u_prev[2]);

x_hat[3] := (A[3, 1] * x[1]) + (A[3, 2] * x[2]) + (A[3, 3] * x[3]) + (A[3, 4] * x[4]) +
            (B[3, 1] * u_prev[1]) + (B[3, 2] * u_prev[2]);

x_hat[4] := (A[4, 1] * x[1]) + (A[4, 2] * x[2]) + (A[4, 3] * x[3]) + (A[4, 4] * x[4]) +
            (B[4, 1] * u_prev[1]) + (B[4, 2] * u_prev[2]);
""")

    # -------------------------------------------------------------------------
    # PART 8: PHASE 3 - Receding-Horizon MPC Optimization with PGD
    # -------------------------------------------------------------------------
    parts.append("""(* ============================================================================================================ *)
(* PHASE 3: RECEDING-HORIZON MPC OPTIMIZATION WITH PROJECTED GRADIENT DESCENT & SLEW LIMITS                     *)
(* ============================================================================================================ *)
(* Setup Reference State Vector Trajectory *)
x_ref[1] := rActiveTargetAngle_deg;
x_ref[2] := rActiveTargetTension_Nmm2;
x_ref[3] := 0.0; (* Zero Linear Velocity Mismatch Desired for Perfect Mass Balance *)
x_ref[4] := (rTorqueStripTension_kNm + rTorqueLooperTare_kNm) * 1000.0 /
            MAX(0.001, (rCylinderAreaCap_m2 * 100000.0 * rLooperLeverArmCyl_m)); (* Steady-State Counterbalance *)

(* Seed Initial Forward Prediction State from Current Filtered State *)
x_pred[0, 1] := x[1];
x_pred[0, 2] := x[2];
x_pred[0, 3] := x[3];
x_pred[0, 4] := x[4];

(* Projected Gradient Descent Optimization: 3 Unrolled Iterations for Real-Time Execution *)
FOR idxIter := 1 TO 3 DO
    (* 1. Forward State Prediction Rollout: x_pred[k+1] = A * x_pred[k] + B * u_traj[k] *)
    FOR idxStep := 0 TO 5 DO
        x_pred[idxStep + 1, 1] := (A[1, 1] * x_pred[idxStep, 1]) + (A[1, 2] * x_pred[idxStep, 2]) +
                                  (A[1, 3] * x_pred[idxStep, 3]) + (A[1, 4] * x_pred[idxStep, 4]) +
                                  (B[1, 1] * u_traj[idxStep, 1]) + (B[1, 2] * u_traj[idxStep, 2]);

        x_pred[idxStep + 1, 2] := (A[2, 1] * x_pred[idxStep, 1]) + (A[2, 2] * x_pred[idxStep, 2]) +
                                  (A[2, 3] * x_pred[idxStep, 3]) + (A[2, 4] * x_pred[idxStep, 4]) +
                                  (B[2, 1] * u_traj[idxStep, 1]) + (B[2, 2] * u_traj[idxStep, 2]);

        x_pred[idxStep + 1, 3] := (A[3, 1] * x_pred[idxStep, 1]) + (A[3, 2] * x_pred[idxStep, 2]) +
                                  (A[3, 3] * x_pred[idxStep, 3]) + (A[3, 4] * x_pred[idxStep, 4]) +
                                  (B[3, 1] * u_traj[idxStep, 1]) + (B[3, 2] * u_traj[idxStep, 2]);

        x_pred[idxStep + 1, 4] := (A[4, 1] * x_pred[idxStep, 1]) + (A[4, 2] * x_pred[idxStep, 2]) +
                                  (A[4, 3] * x_pred[idxStep, 3]) + (A[4, 4] * x_pred[idxStep, 4]) +
                                  (B[4, 1] * u_traj[idxStep, 1]) + (B[4, 2] * u_traj[idxStep, 2]);
    END_FOR;

    (* 2. Terminal Costate Boundary Condition: lambda[N] = P * (x_pred[N] - x_ref) *)
    lambda[6, 1] := P[1, 1] * (x_pred[6, 1] - x_ref[1]);
    lambda[6, 2] := P[2, 2] * (x_pred[6, 2] - x_ref[2]);
    lambda[6, 3] := P[3, 3] * (x_pred[6, 3] - x_ref[3]);
    lambda[6, 4] := P[4, 4] * (x_pred[6, 4] - x_ref[4]);

    (* 3. Backward Adjoint Costate Recursion: lambda[k] = A^T * lambda[k+1] + Q * (x_pred[k] - x_ref) *)
    FOR idxStep := 5 TO 0 BY -1 DO
        lambda[idxStep, 1] := (A[1, 1] * lambda[idxStep + 1, 1]) + (A[2, 1] * lambda[idxStep + 1, 2]) +
                              (A[3, 1] * lambda[idxStep + 1, 3]) + (A[4, 1] * lambda[idxStep + 1, 4]) +
                              (Q[1, 1] * (x_pred[idxStep, 1] - x_ref[1]));

        lambda[idxStep, 2] := (A[1, 2] * lambda[idxStep + 1, 1]) + (A[2, 2] * lambda[idxStep + 1, 2]) +
                              (A[3, 2] * lambda[idxStep + 1, 3]) + (A[4, 2] * lambda[idxStep + 1, 4]) +
                              (Q[2, 2] * (x_pred[idxStep, 2] - x_ref[2]));

        lambda[idxStep, 3] := (A[1, 3] * lambda[idxStep + 1, 1]) + (A[2, 3] * lambda[idxStep + 1, 2]) +
                              (A[3, 3] * lambda[idxStep + 1, 3]) + (A[4, 3] * lambda[idxStep + 1, 4]) +
                              (Q[3, 3] * (x_pred[idxStep, 3] - x_ref[3]));

        lambda[idxStep, 4] := (A[1, 4] * lambda[idxStep + 1, 1]) + (A[2, 4] * lambda[idxStep + 1, 2]) +
                              (A[3, 4] * lambda[idxStep + 1, 3]) + (A[4, 4] * lambda[idxStep + 1, 4]) +
                              (Q[4, 4] * (x_pred[idxStep, 4] - x_ref[4]));
    END_FOR;

    (* 4. Control Gradient Computation & Projected Descent Step *)
    FOR idxStep := 0 TO 5 DO
        (* Gradient with respect to u_1 (Servovalve command) *)
        grad_u[idxStep, 1] := (R[1, 1] * u_traj[idxStep, 1]) +
                              (B[1, 1] * lambda[idxStep + 1, 1]) +
                              (B[2, 1] * lambda[idxStep + 1, 2]) +
                              (B[3, 1] * lambda[idxStep + 1, 3]) +
                              (B[4, 1] * lambda[idxStep + 1, 4]) +
                              (R_delta[1, 1] * (u_traj[idxStep, 1] - u_prev[1]));

        (* Gradient with respect to u_2 (Mill Stand Speed Trim) *)
        grad_u[idxStep, 2] := (R[2, 2] * u_traj[idxStep, 2]) +
                              (B[1, 2] * lambda[idxStep + 1, 1]) +
                              (B[2, 2] * lambda[idxStep + 1, 2]) +
                              (B[3, 2] * lambda[idxStep + 1, 3]) +
                              (B[4, 2] * lambda[idxStep + 1, 4]) +
                              (R_delta[2, 2] * (u_traj[idxStep, 2] - u_prev[2]));

        (* Gradient Descent Update *)
        u_traj[idxStep, 1] := u_traj[idxStep, 1] - (rPgdStepSize * grad_u[idxStep, 1]);
        u_traj[idxStep, 2] := u_traj[idxStep, 2] - (rPgdStepSize * grad_u[idxStep, 2]);

        (* Actuator Box Saturation Constraints *)
        u_traj[idxStep, 1] := MAX(-100.0, MIN(100.0, u_traj[idxStep, 1])); (* Servovalve +/- 100% *)
        u_traj[idxStep, 2] := MAX(-5.0, MIN(5.0, u_traj[idxStep, 2]));       (* Speed Trim +/- 5.0% *)
    END_FOR;
END_FOR;

(* 5. Slew Rate Limiting on Optimal Commands (Ts = 0.0020 s) *)
rMaxDeltaU1 := rMaxServovalveSlew_pct_s * rScanCycleTime_s; (* 250 %/s * 0.002s = 0.50% / cycle *)
rMaxDeltaU2 := rMaxSpeedTrimSlew_pct_s * rScanCycleTime_s;  (* 3.5 %/s * 0.002s = 0.007% / cycle *)

rDeltaU1 := u_traj[0, 1] - u_prev[1];
rDeltaU2 := u_traj[0, 2] - u_prev[2];

rDeltaU1 := MAX(-rMaxDeltaU1, MIN(rMaxDeltaU1, rDeltaU1));
rDeltaU2 := MAX(-rMaxDeltaU2, MIN(rMaxDeltaU2, rDeltaU2));

(* Multivariable Decoupling Feedforward: Cancel Tension Transients from Looper Arm Motion *)
rFeedforwardSpeedTrim_pct := -rDecouplingGain * (rLooperAngularVelocity_rads * rStorageDerivative_m_rad) /
                             MAX(0.50, rStandSpeedDownstream_ms) * 100.0;
rFeedforwardSpeedTrim_pct := MAX(-1.50, MIN(1.50, rFeedforwardSpeedTrim_pct));

(* Active Controller Outputs (Prior to FSM Mode Gating) *)
IF bAutoMode THEN
    rServovalveCmd_pct := u_prev[1] + rDeltaU1;
    rMillSpeedTrim_pct := (u_prev[2] + rDeltaU2) + rFeedforwardSpeedTrim_pct;
ELSE
    rServovalveCmd_pct := MAX(-100.0, MIN(100.0, rManualServoCmd_pct));
    rMillSpeedTrim_pct := MAX(-5.0, MIN(5.0, rManualSpeedTrim_pct));
END_IF;

(* Bound Final Outputs *)
rServovalveCmd_pct := MAX(-100.0, MIN(100.0, rServovalveCmd_pct));
rMillSpeedTrim_pct := MAX(-5.0, MIN(5.0, rMillSpeedTrim_pct));
rServovalveCurrent_mA := rServovalveCmd_pct * 0.40; (* +/- 40 mA standard Moog servo coil *)
rMillSpeedTrim_ms := (rMillSpeedTrim_pct * 0.010) * rStandSpeedDownstream_ms;

(* Store for Subsequent Scan Cycle Gradient Calculation *)
u_prev[1] := rServovalveCmd_pct;
u_prev[2] := rMillSpeedTrim_pct;
""")

    # -------------------------------------------------------------------------
    # PART 9: PHASE 4 - 15-Stage PackML Finite State Machine
    # -------------------------------------------------------------------------
    parts.append("""(* ============================================================================================================ *)
(* PHASE 4: 15-STAGE PACKML DETERMINISTIC PRODUCTION FINITE STATE MACHINE (FSM)                                  *)
(* ============================================================================================================ *)
(* Update State Dwell Timer *)
IF nStateCurrent = nStatePrevious THEN
    tStateTimer_s := tStateTimer_s + rScanCycleTime_s;
ELSE
    tStateTimer_s := 0.0;
    nStatePrevious := nStateCurrent;
END_IF;

CASE nStateCurrent OF
    0: (* ---------------------------------------------------------------------------------------------------- *)
       (* FSM_STAND_CALIBRATION: Hydraulic Zeroing, Load Cell Tare & Resolver Baseline Check                   *)
       (* ---------------------------------------------------------------------------------------------------- *)
        bBusy := TRUE;
        bDone := FALSE;
        rActiveTargetAngle_deg := -5.0;
        rActiveTargetTension_Nmm2 := 0.0;
        rServovalveCmd_pct := -12.0; (* Negative Bias to Ensure Mechanical Stop Rest *)
        rMillSpeedTrim_pct := 0.0;
        bEmergencyCropShearFire := FALSE;

        IF tStateTimer_s >= 2.0 THEN
            (* Check sensor stability before transition *)
            IF (ABS(rVotedAngle_deg - (-5.0)) < 1.0) AND (ABS(rVotedTension_Nmm2) < 2.0) THEN
                nStateCurrent := 1; (* Transition to Pre-Threading Park Position *)
            END_IF;
        END_IF;

    1: (* ---------------------------------------------------------------------------------------------------- *)
       (* FSM_PRE_THREADING_PARK: Looper Held Down on Mechanical Bed Plates Waiting for Strip Entry             *)
       (* ---------------------------------------------------------------------------------------------------- *)
        bBusy := FALSE;
        bDone := FALSE;
        rActiveTargetAngle_deg := -5.0;
        rActiveTargetTension_Nmm2 := 0.0;
        rServovalveCmd_pct := -10.0; (* Hold firmly against bottom rest to prevent fluttering *)
        rMillSpeedTrim_pct := 0.0;
        bEmergencyCropShearFire := FALSE;
        bLooperDownPermissive := (rVotedAngle_deg <= -3.5);

        (* Trigger on upstream stand bite *)
        IF bStripInStandUpstream AND (rRollBiteForceUpstream_kN > 2500.0) THEN
            nStateCurrent := 2; (* Transition to Strip Head Detection *)
        END_IF;

    2: (* ---------------------------------------------------------------------------------------------------- *)
       (* FSM_STRIP_HEAD_DETECTION: Optical HMD & Roll Separating Force Confirming Upstream Bite                 *)
       (* ---------------------------------------------------------------------------------------------------- *)
        bBusy := TRUE;
        rActiveTargetAngle_deg := -5.0;
        rActiveTargetTension_Nmm2 := 0.0;
        rServovalveCmd_pct := -15.0; (* Firm hold down *)
        rMillSpeedTrim_pct := 0.0;
        bEmergencyCropShearFire := FALSE;

        IF bStripInStandUpstream THEN
            nStateCurrent := 3; (* Transition to Interstand Threading *)
        ELSIF tStateTimer_s > 3.0 THEN
            nStateCurrent := 1; (* Timeout fallback to park *)
        END_IF;

    3: (* ---------------------------------------------------------------------------------------------------- *)
       (* FSM_INTERSTAND_THREADING: Strip Head Flying Across Interstand Gap to Stand i+1 Roll Bite              *)
       (* ---------------------------------------------------------------------------------------------------- *)
        bBusy := TRUE;
        rActiveTargetAngle_deg := -5.0;
        rActiveTargetTension_Nmm2 := 0.0;
        rServovalveCmd_pct := -15.0; (* Prevent strip head collision with looper roll *)
        rMillSpeedTrim_pct := 0.0;
        bEmergencyCropShearFire := FALSE;

        (* Check downstream bite *)
        IF bStripInStandDownstream AND (rRollBiteForceDownstream_kN > 2500.0) THEN
            nStateCurrent := 4; (* Transition to Downstream Bite Confirmed *)
        ELSIF tStateTimer_s > 4.0 THEN
            (* Threading timeout cobble hazard: Strip missed bite *)
            nStateCurrent := 12; (* Cobble Emergency Shear *)
        END_IF;

    4: (* ---------------------------------------------------------------------------------------------------- *)
       (* FSM_DOWNSTREAM_STAND_BITE: Dual-Stand Interstand Strip Span Established                               *)
       (* ---------------------------------------------------------------------------------------------------- *)
        bBusy := TRUE;
        rActiveTargetAngle_deg := -5.0;
        rActiveTargetTension_Nmm2 := 0.0;
        rServovalveCmd_pct := 0.0; (* Neutralize cylinder spool in preparation for raise *)
        rMillSpeedTrim_pct := 0.0;
        bEmergencyCropShearFire := FALSE;

        (* Dwell for 60 ms to ensure roll bite stability *)
        IF tStateTimer_s >= 0.060 THEN
            nStateCurrent := 5; (* Transition to High-Speed Looper Raise *)
        END_IF;

    5: (* ---------------------------------------------------------------------------------------------------- *)
       (* FSM_HIGH_SPEED_LOOPER_RAISE: Rapid Cylinder Charge Articulating Arm Toward Moving Strip               *)
       (* ---------------------------------------------------------------------------------------------------- *)
        bBusy := TRUE;
        rActiveTargetAngle_deg := MIN(rTargetAngle_deg, rActiveTargetAngle_deg + (rRaiseSpeedRamp_degs * rScanCycleTime_s));
        rActiveTargetTension_Nmm2 := 4.0; (* Soft touch preload *)
        bEmergencyCropShearFire := FALSE;

        (* Touchdown Detection: Dynamic tension surge or pressure spike *)
        bTouchdownConfirmed := (rVotedTension_Nmm2 >= rTouchdownTensionThresh_Nmm2) OR
                               (rVotedDiffPress_bar >= rTouchdownPressThresh_bar);

        IF bTouchdownConfirmed OR (rVotedAngle_deg >= 8.0) THEN
            nStateCurrent := 6; (* Transition to Soft Touchdown *)
        ELSIF tStateTimer_s > 1.5 THEN
            (* Raise failed: Looper failed to touch strip *)
            nStateCurrent := 11; (* Abort raise and drop looper *)
        END_IF;

    6: (* ---------------------------------------------------------------------------------------------------- *)
       (* FSM_SOFT_TOUCHDOWN: Impact Damping Injection & Initial Strip Contact Stabilization                   *)
       (* ---------------------------------------------------------------------------------------------------- *)
        bBusy := TRUE;
        rActiveTargetAngle_deg := MAX(8.0, rVotedAngle_deg);
        rActiveTargetTension_Nmm2 := 6.0;
        bEmergencyCropShearFire := FALSE;

        (* Dwell 80 ms to damp contact oscillations *)
        IF tStateTimer_s >= 0.080 THEN
            nStateCurrent := 7; (* Transition to Tension Closed-Loop Ramp *)
        END_IF;

    7: (* ---------------------------------------------------------------------------------------------------- *)
       (* FSM_TENSION_CLOSED_LOOP_RAMP: Linear S-Curve Ramping to Supervisory Operating Tension                 *)
       (* ---------------------------------------------------------------------------------------------------- *)
        bBusy := TRUE;
        rActiveTargetAngle_deg := MIN(rTargetAngle_deg, rActiveTargetAngle_deg + (8.0 * rScanCycleTime_s));
        rActiveTargetTension_Nmm2 := MIN(rTargetTension_Nmm2, rActiveTargetTension_Nmm2 + (rTensionRampRate_Nmm2_s * rScanCycleTime_s));
        bEmergencyCropShearFire := FALSE;

        IF (rActiveTargetTension_Nmm2 >= (rTargetTension_Nmm2 - 0.50)) AND
           (ABS(rVotedAngle_deg - rTargetAngle_deg) <= 2.50) THEN
            nStateCurrent := 8; (* Transition to Steady State Rolling *)
        END_IF;

    8: (* ---------------------------------------------------------------------------------------------------- *)
       (* FSM_STEADY_STATE_ROLLING: Full Multivariable MPC Regulation of Tension & Looper Angle                 *)
       (* ---------------------------------------------------------------------------------------------------- *)
        bBusy := FALSE;
        rActiveTargetAngle_deg := rTargetAngle_deg;
        rActiveTargetTension_Nmm2 := rTargetTension_Nmm2;
        bEmergencyCropShearFire := FALSE;

        bLooperAtOperatingAngle := ABS(rVotedAngle_deg - rTargetAngle_deg) <= 1.50;
        bTensionInTolerance := ABS(rVotedTension_Nmm2 - rTargetTension_Nmm2) <= 2.00;

        (* Tail tracking trigger *)
        IF rTailTrackDistance_m <= 15.0 THEN
            nStateCurrent := 10; (* Transition to Strip Tail Tracking *)
        END_IF;

        (* Water spray trim condition *)
        IF bWaterCoolingOn AND (rLooperRollTemp_degC >= 75.0) THEN
            nStateCurrent := 9; (* Active Water Cooling Trim *)
        END_IF;

        (* Cobble risk emergency trip *)
        IF rCobbleRiskIndex_pct >= rCobbleRiskLimit_HH THEN
            nStateCurrent := 12; (* Cobble Emergency Shear *)
        END_IF;

    9: (* ---------------------------------------------------------------------------------------------------- *)
       (* FSM_WATER_SPRAY_COOLING_TRIM: Active Cooling Water Temperature Regulation                             *)
       (* ---------------------------------------------------------------------------------------------------- *)
        bBusy := FALSE;
        rActiveTargetAngle_deg := rTargetAngle_deg;
        rActiveTargetTension_Nmm2 := rTargetTension_Nmm2;
        bEmergencyCropShearFire := FALSE;

        IF rLooperRollTemp_degC < 65.0 THEN
            nStateCurrent := 8; (* Return to Standard Steady State *)
        END_IF;

        IF rTailTrackDistance_m <= 15.0 THEN
            nStateCurrent := 10; (* Transition to Tail Tracking *)
        END_IF;

    10: (* --------------------------------------------------------------------------------------------------- *)
        (* FSM_INTERSTAND_STRIP_TAIL_TRACKING: Precision Tail Position Tracking for Pre-Drop Sequence           *)
        (* --------------------------------------------------------------------------------------------------- *)
        bBusy := TRUE;
        rActiveTargetAngle_deg := rTargetAngle_deg;
        rActiveTargetTension_Nmm2 := rTargetTension_Nmm2;
        bEmergencyCropShearFire := FALSE;

        (* When tail is within 2.5 meters of stand i bite exit, drop looper immediately *)
        IF (rTailTrackDistance_m <= 2.50) OR NOT bStripInStandUpstream THEN
            nStateCurrent := 11; (* Transition to Fast Drop Down *)
        END_IF;

    11: (* --------------------------------------------------------------------------------------------------- *)
        (* FSM_LOOPER_FAST_DROP_DOWN: High-Speed Dump to Passline to Avoid Tail-Whip Roll Damage                *)
        (* --------------------------------------------------------------------------------------------------- *)
        bBusy := TRUE;
        rActiveTargetAngle_deg := -5.0;
        rActiveTargetTension_Nmm2 := 0.0;
        rServovalveCmd_pct := -65.0; (* Full Hydraulic Chamber De-energize / Fast Retract *)
        rMillSpeedTrim_pct := 0.0;
        bEmergencyCropShearFire := FALSE;

        IF rVotedAngle_deg <= -3.5 THEN
            bDone := TRUE;
            nStateCurrent := 1; (* Return to Pre-Threading Park for next coil *)
        ELSIF tStateTimer_s > 1.5 THEN
            nStateCurrent := 1; (* Timeout fallback to park *)
        END_IF;

    12: (* --------------------------------------------------------------------------------------------------- *)
        (* FSM_COBBLE_EMERGENCY_SHEAR: Catastrophic Strip Jam / Buckling Emergency Crop Shear Trigger           *)
        (* --------------------------------------------------------------------------------------------------- *)
        bBusy := FALSE;
        bError := TRUE;
        rActiveTargetAngle_deg := -5.0;
        rActiveTargetTension_Nmm2 := 0.0;
        rServovalveCmd_pct := -100.0; (* Emergency Hydraulic Dump Valve Open *)
        rMillSpeedTrim_pct := 0.0;

        (* Fire high-speed crop shear if permissive is set *)
        IF bCobbleCutPermissive THEN
            bEmergencyCropShearFire := TRUE;
        END_IF;

        IF bReset THEN
            bEmergencyCropShearFire := FALSE;
            nStateCurrent := 14; (* Lockout until manual acknowledge *)
        END_IF;

    13: (* --------------------------------------------------------------------------------------------------- *)
        (* FSM_ROLL_CHANGE_MAINTENANCE: Looper Mechanically Pinned Down for Work Roll Replacement               *)
        (* --------------------------------------------------------------------------------------------------- *)
        bBusy := FALSE;
        bDone := FALSE;
        rActiveTargetAngle_deg := -5.0;
        rActiveTargetTension_Nmm2 := 0.0;
        rServovalveCmd_pct := -5.0;
        rMillSpeedTrim_pct := 0.0;
        bEmergencyCropShearFire := FALSE;

        IF bAutoMode THEN
            nStateCurrent := 0; (* Recalibrate on exit from maintenance *)
        END_IF;

    14: (* --------------------------------------------------------------------------------------------------- *)
        (* FSM_FAULT_LOCKOUT: Safety Critical Latch Requiring Operator Manual Reset                             *)
        (* --------------------------------------------------------------------------------------------------- *)
        bBusy := FALSE;
        bError := TRUE;
        rActiveTargetAngle_deg := -5.0;
        rActiveTargetTension_Nmm2 := 0.0;
        rServovalveCmd_pct := -15.0;
        rMillSpeedTrim_pct := 0.0;
        bEmergencyCropShearFire := FALSE;

        IF bReset AND bEmergencyStop THEN
            bError := FALSE;
            nStateCurrent := 0; (* Return to Calibration *)
        END_IF;
ELSE
    nStateCurrent := 14; (* Safe fallback *)
END_CASE;

nFsmState := nStateCurrent;
""")

    # -------------------------------------------------------------------------
    # PART 10: PHASE 5 - ISA-18.2 Alarms & Bit-Packed Status Words
    # -------------------------------------------------------------------------
    parts.append("""(* ============================================================================================================ *)
(* PHASE 5: ISA-18.2 MULTI-TIER ALARMS WITH DEADBAND HYSTERESIS & 32-BIT BIT-PACKED WORDS                       *)
(* ============================================================================================================ *)
(* ------------------------------------------------------------------------------------------------------------ *)
(* 1. STRIP DYNAMIC SPECIFIC TENSION ALARMS [N/mm2]                                                             *)
(* ------------------------------------------------------------------------------------------------------------ *)
(* Tension HH: High-High Trip *)
IF rVotedTension_Nmm2 >= rTensionLimit_HH THEN
    bAlarm_Tension_HH := TRUE;
ELSIF rVotedTension_Nmm2 <= (rTensionLimit_HH - rTensionDeadband) THEN
    bAlarm_Tension_HH := FALSE;
END_IF;

(* Tension H: High Alert *)
IF rVotedTension_Nmm2 >= rTensionLimit_H THEN
    bAlarm_Tension_H := TRUE;
ELSIF rVotedTension_Nmm2 <= (rTensionLimit_H - rTensionDeadband) THEN
    bAlarm_Tension_H := FALSE;
END_IF;

(* Tension L: Low Alert (Active only in Steady Rolling FSM State 8 & 9) *)
IF (nStateCurrent = 8) OR (nStateCurrent = 9) THEN
    IF rVotedTension_Nmm2 <= rTensionLimit_L THEN
        bAlarm_Tension_L := TRUE;
    ELSIF rVotedTension_Nmm2 >= (rTensionLimit_L + rTensionDeadband) THEN
        bAlarm_Tension_L := FALSE;
    END_IF;

    (* Tension LL: Low-Low Trip (Slack Strip Cobble Danger) *)
    IF rVotedTension_Nmm2 <= rTensionLimit_LL THEN
        tTimer_Tension_LL_s := tTimer_Tension_LL_s + rScanCycleTime_s;
        IF tTimer_Tension_LL_s >= 0.040 THEN (* 40 ms persistence *)
            bAlarm_Tension_LL := TRUE;
        END_IF;
    ELSIF rVotedTension_Nmm2 >= (rTensionLimit_LL + rTensionDeadband) THEN
        tTimer_Tension_LL_s := 0.0;
        bAlarm_Tension_LL := FALSE;
    END_IF;
ELSE
    bAlarm_Tension_L := FALSE;
    bAlarm_Tension_LL := FALSE;
    tTimer_Tension_LL_s := 0.0;
END_IF;

(* ------------------------------------------------------------------------------------------------------------ *)
(* 2. LOOPER ARM ANGULAR ELEVATION ALARMS [deg]                                                                 *)
(* ------------------------------------------------------------------------------------------------------------ *)
(* Angle HH: High-High Upper Mechanical Overtravel Trip *)
IF rVotedAngle_deg >= rAngleLimit_HH THEN
    bAlarm_Angle_HH := TRUE;
ELSIF rVotedAngle_deg <= (rAngleLimit_HH - rAngleDeadband) THEN
    bAlarm_Angle_HH := FALSE;
END_IF;

(* Angle H: High Alert *)
IF rVotedAngle_deg >= rAngleLimit_H THEN
    bAlarm_Angle_H := TRUE;
ELSIF rVotedAngle_deg <= (rAngleLimit_H - rAngleDeadband) THEN
    bAlarm_Angle_H := FALSE;
END_IF;

(* Angle L: Low Alert (In Steady Rolling) *)
IF (nStateCurrent = 8) OR (nStateCurrent = 9) THEN
    IF rVotedAngle_deg <= rAngleLimit_L THEN
        bAlarm_Angle_L := TRUE;
    ELSIF rVotedAngle_deg >= (rAngleLimit_L + rAngleDeadband) THEN
        bAlarm_Angle_L := FALSE;
    END_IF;

    (* Angle LL: Low-Low Arm Collapse Trip *)
    IF rVotedAngle_deg <= rAngleLimit_LL THEN
        tTimer_Angle_LL_s := tTimer_Angle_LL_s + rScanCycleTime_s;
        IF tTimer_Angle_LL_s >= 0.050 THEN
            bAlarm_Angle_LL := TRUE;
        END_IF;
    ELSIF rVotedAngle_deg >= (rAngleLimit_LL + rAngleDeadband) THEN
        tTimer_Angle_LL_s := 0.0;
        bAlarm_Angle_LL := FALSE;
    END_IF;
ELSE
    bAlarm_Angle_L := FALSE;
    bAlarm_Angle_LL := FALSE;
    tTimer_Angle_LL_s := 0.0;
END_IF;

(* ------------------------------------------------------------------------------------------------------------ *)
(* 3. HYDRAULIC CYLINDER DIFFERENTIAL PRESSURE ALARMS [bar]                                                     *)
(* ------------------------------------------------------------------------------------------------------------ *)
IF rVotedDiffPress_bar >= rPressLimit_HH THEN
    bAlarm_Press_HH := TRUE;
ELSIF rVotedDiffPress_bar <= (rPressLimit_HH - rPressDeadband) THEN
    bAlarm_Press_HH := FALSE;
END_IF;

IF rVotedDiffPress_bar >= rPressLimit_H THEN
    bAlarm_Press_H := TRUE;
ELSIF rVotedDiffPress_bar <= (rPressLimit_H - rPressDeadband) THEN
    bAlarm_Press_H := FALSE;
END_IF;

(* ------------------------------------------------------------------------------------------------------------ *)
(* 4. INTERSTAND MASS FLOW MISMATCH ALARMS [%]                                                                  *)
(* ------------------------------------------------------------------------------------------------------------ *)
IF ABS(rMassFlowMismatch_pct) >= rMassFlowLimit_HH THEN
    tTimer_MassFlow_HH_s := tTimer_MassFlow_HH_s + rScanCycleTime_s;
    IF tTimer_MassFlow_HH_s >= 0.080 THEN
        bAlarm_MassFlow_HH := TRUE;
    END_IF;
ELSIF ABS(rMassFlowMismatch_pct) <= (rMassFlowLimit_HH - rMassFlowDeadband) THEN
    tTimer_MassFlow_HH_s := 0.0;
    bAlarm_MassFlow_HH := FALSE;
END_IF;

IF ABS(rMassFlowMismatch_pct) >= rMassFlowLimit_H THEN
    bAlarm_MassFlow_H := TRUE;
ELSIF ABS(rMassFlowMismatch_pct) <= (rMassFlowLimit_H - rMassFlowDeadband) THEN
    bAlarm_MassFlow_H := FALSE;
END_IF;

(* ------------------------------------------------------------------------------------------------------------ *)
(* 5. DYNAMIC COBBLE RISK INDEX ALARMS [%]                                                                      *)
(* ------------------------------------------------------------------------------------------------------------ *)
IF rCobbleRiskIndex_pct >= rCobbleRiskLimit_HH THEN
    bAlarm_Cobble_HH := TRUE;
ELSIF rCobbleRiskIndex_pct <= (rCobbleRiskLimit_HH - rCobbleRiskDeadband) THEN
    bAlarm_Cobble_HH := FALSE;
END_IF;

IF rCobbleRiskIndex_pct >= rCobbleRiskLimit_H THEN
    bAlarm_Cobble_H := TRUE;
ELSIF rCobbleRiskIndex_pct <= (rCobbleRiskLimit_H - rCobbleRiskDeadband) THEN
    bAlarm_Cobble_H := FALSE;
END_IF;

(* ------------------------------------------------------------------------------------------------------------ *)
(* 6. AUXILIARY HYDRAULIC & BEARING TEMPERATURE ALARMS                                                          *)
(* ------------------------------------------------------------------------------------------------------------ *)
(* Hydraulic Power Unit Low Supply Pressure *)
IF rSupplyPress_bar <= rSupplyLimit_LL THEN
    tTimer_Supply_LL_s := tTimer_Supply_LL_s + rScanCycleTime_s;
    IF tTimer_Supply_LL_s >= 0.100 THEN
        bAlarm_Supply_LL := TRUE;
    END_IF;
ELSIF rSupplyPress_bar >= (rSupplyLimit_LL + rSupplyDeadband) THEN
    tTimer_Supply_LL_s := 0.0;
    bAlarm_Supply_LL := FALSE;
END_IF;

IF rSupplyPress_bar <= rSupplyLimit_L THEN
    bAlarm_Supply_L := TRUE;
ELSIF rSupplyPress_bar >= (rSupplyLimit_L + rSupplyDeadband) THEN
    bAlarm_Supply_L := FALSE;
END_IF;

(* Looper Roll Bearing Temperature *)
IF rLooperRollTemp_degC >= rBearingLimit_HH THEN
    bAlarm_Bearing_HH := TRUE;
ELSIF rLooperRollTemp_degC <= (rBearingLimit_HH - rBearingDeadband) THEN
    bAlarm_Bearing_HH := FALSE;
END_IF;

IF rLooperRollTemp_degC >= rBearingLimit_H THEN
    bAlarm_Bearing_H := TRUE;
ELSIF rLooperRollTemp_degC <= (rBearingLimit_H - rBearingDeadband) THEN
    bAlarm_Bearing_H := FALSE;
END_IF;

(* Reset Logic for Latched Alarms *)
IF bReset THEN
    bAlarm_Tension_HH := FALSE;
    bAlarm_Tension_LL := FALSE;
    bAlarm_Angle_HH := FALSE;
    bAlarm_Angle_LL := FALSE;
    bAlarm_Press_HH := FALSE;
    bAlarm_MassFlow_HH := FALSE;
    bAlarm_Cobble_HH := FALSE;
    bAlarm_Supply_LL := FALSE;
    bAlarm_Bearing_HH := FALSE;
END_IF;

(* Safety Critical Fault Trip Evaluation *)
IF bAlarm_Tension_HH OR bAlarm_Tension_LL OR bAlarm_Angle_HH OR bAlarm_Angle_LL OR
   bAlarm_Cobble_HH OR bAlarm_Supply_LL OR bAlarm_Bearing_HH THEN
    bError := TRUE;
    IF (nStateCurrent <> 12) AND (nStateCurrent <> 14) THEN
        nStateCurrent := 14; (* Lockout Trip *)
    END_IF;
END_IF;

(* ------------------------------------------------------------------------------------------------------------ *)
(* 32-BIT BIT-PACKED STATUS WORD ENCODING (dwStatusWord)                                                        *)
(* ------------------------------------------------------------------------------------------------------------ *)
dwStatusWord := 16#00000000;
IF bActive                      THEN dwStatusWord := dwStatusWord OR 16#00000001; END_IF; (* Bit 0: Active *)
IF bBusy                        THEN dwStatusWord := dwStatusWord OR 16#00000002; END_IF; (* Bit 1: Busy *)
IF bDone                        THEN dwStatusWord := dwStatusWord OR 16#00000004; END_IF; (* Bit 2: Done *)
IF bError                       THEN dwStatusWord := dwStatusWord OR 16#00000008; END_IF; (* Bit 3: Critical Error *)
IF bAutoMode                    THEN dwStatusWord := dwStatusWord OR 16#00000010; END_IF; (* Bit 4: Auto Mode *)
IF bEmergencyStop               THEN dwStatusWord := dwStatusWord OR 16#00000020; END_IF; (* Bit 5: E-Stop Healthy *)
IF bStripInStandUpstream        THEN dwStatusWord := dwStatusWord OR 16#00000040; END_IF; (* Bit 6: Upstream Bite *)
IF bStripInStandDownstream      THEN dwStatusWord := dwStatusWord OR 16#00000080; END_IF; (* Bit 7: Downstream Bite *)
IF bTouchdownConfirmed          THEN dwStatusWord := dwStatusWord OR 16#00000100; END_IF; (* Bit 8: Touchdown Confirmed *)
IF bLooperAtOperatingAngle      THEN dwStatusWord := dwStatusWord OR 16#00000200; END_IF; (* Bit 9: Angle In Tolerance *)
IF bTensionInTolerance          THEN dwStatusWord := dwStatusWord OR 16#00000400; END_IF; (* Bit 10: Tension In Tolerance *)
IF bLooperDownPermissive        THEN dwStatusWord := dwStatusWord OR 16#00000800; END_IF; (* Bit 11: Retracted Permissive *)
IF bEmergencyCropShearFire      THEN dwStatusWord := dwStatusWord OR 16#00001000; END_IF; (* Bit 12: Crop Shear Fire *)
IF bWaterCoolingOn              THEN dwStatusWord := dwStatusWord OR 16#00002000; END_IF; (* Bit 13: Cooling Active *)
IF bTmrDegradedAngle            THEN dwStatusWord := dwStatusWord OR 16#00004000; END_IF; (* Bit 14: Angle TMR Degraded *)
IF bTmrDegradedTension          THEN dwStatusWord := dwStatusWord OR 16#00008000; END_IF; (* Bit 15: Tension TMR Degraded *)
(* Bits 16..20: Current PackML State Index *)
dwStatusWord := dwStatusWord OR SHL(TO_DWORD(nStateCurrent AND 16#1F), 16);

(* ------------------------------------------------------------------------------------------------------------ *)
(* 32-BIT BIT-PACKED HIGH PRIORITY ALARM WORD ENCODING (dwAlarmWord1 - ISA-18.2 HH & H)                         *)
(* ------------------------------------------------------------------------------------------------------------ *)
dwAlarmWord1 := 16#00000000;
IF bAlarm_Tension_HH            THEN dwAlarmWord1 := dwAlarmWord1 OR 16#00000001; END_IF; (* Bit 0: Tension HH *)
IF bAlarm_Tension_H             THEN dwAlarmWord1 := dwAlarmWord1 OR 16#00000002; END_IF; (* Bit 1: Tension H *)
IF bAlarm_Angle_HH              THEN dwAlarmWord1 := dwAlarmWord1 OR 16#00000004; END_IF; (* Bit 2: Angle HH *)
IF bAlarm_Angle_H               THEN dwAlarmWord1 := dwAlarmWord1 OR 16#00000008; END_IF; (* Bit 3: Angle H *)
IF bAlarm_Press_HH              THEN dwAlarmWord1 := dwAlarmWord1 OR 16#00000010; END_IF; (* Bit 4: Press HH *)
IF bAlarm_Press_H               THEN dwAlarmWord1 := dwAlarmWord1 OR 16#00000020; END_IF; (* Bit 5: Press H *)
IF bAlarm_MassFlow_HH           THEN dwAlarmWord1 := dwAlarmWord1 OR 16#00000040; END_IF; (* Bit 6: Mass Flow HH *)
IF bAlarm_MassFlow_H            THEN dwAlarmWord1 := dwAlarmWord1 OR 16#00000080; END_IF; (* Bit 7: Mass Flow H *)
IF bAlarm_Cobble_HH             THEN dwAlarmWord1 := dwAlarmWord1 OR 16#00000100; END_IF; (* Bit 8: Cobble HH Trip *)
IF bAlarm_Cobble_H              THEN dwAlarmWord1 := dwAlarmWord1 OR 16#00000200; END_IF; (* Bit 9: Cobble H Alert *)
IF bAlarm_Bearing_HH            THEN dwAlarmWord1 := dwAlarmWord1 OR 16#00000400; END_IF; (* Bit 10: Bearing HH *)
IF bAlarm_Bearing_H             THEN dwAlarmWord1 := dwAlarmWord1 OR 16#00000800; END_IF; (* Bit 11: Bearing H *)
IF bAlarm_ServoDev_HH           THEN dwAlarmWord1 := dwAlarmWord1 OR 16#00001000; END_IF; (* Bit 12: Servo Dev HH *)
IF bAlarm_ServoDev_H            THEN dwAlarmWord1 := dwAlarmWord1 OR 16#00002000; END_IF; (* Bit 13: Servo Dev H *)

(* ------------------------------------------------------------------------------------------------------------ *)
(* 32-BIT BIT-PACKED LOW PRIORITY ALARM & TMR STATUS WORD (dwAlarmWord2 - ISA-18.2 LL, L & TMR)                *)
(* ------------------------------------------------------------------------------------------------------------ *)
dwAlarmWord2 := 16#00000000;
IF bAlarm_Tension_LL            THEN dwAlarmWord2 := dwAlarmWord2 OR 16#00000001; END_IF; (* Bit 0: Tension LL *)
IF bAlarm_Tension_L             THEN dwAlarmWord2 := dwAlarmWord2 OR 16#00000002; END_IF; (* Bit 1: Tension L *)
IF bAlarm_Angle_LL              THEN dwAlarmWord2 := dwAlarmWord2 OR 16#00000004; END_IF; (* Bit 2: Angle LL *)
IF bAlarm_Angle_L               THEN dwAlarmWord2 := dwAlarmWord2 OR 16#00000008; END_IF; (* Bit 3: Angle L *)
IF bAlarm_Press_LL              THEN dwAlarmWord2 := dwAlarmWord2 OR 16#00000010; END_IF; (* Bit 4: Press LL *)
IF bAlarm_Press_L               THEN dwAlarmWord2 := dwAlarmWord2 OR 16#00000020; END_IF; (* Bit 5: Press L *)
IF bAlarm_Supply_LL             THEN dwAlarmWord2 := dwAlarmWord2 OR 16#00000040; END_IF; (* Bit 6: Supply LL *)
IF bAlarm_Supply_L              THEN dwAlarmWord2 := dwAlarmWord2 OR 16#00000080; END_IF; (* Bit 7: Supply L *)
IF bAngleTrip_A                 THEN dwAlarmWord2 := dwAlarmWord2 OR 16#00000100; END_IF; (* Bit 8: Angle ChA Fault *)
IF bAngleTrip_B                 THEN dwAlarmWord2 := dwAlarmWord2 OR 16#00000200; END_IF; (* Bit 9: Angle ChB Fault *)
IF bAngleTrip_C                 THEN dwAlarmWord2 := dwAlarmWord2 OR 16#00000400; END_IF; (* Bit 10: Angle ChC Fault *)
IF bTensionTrip_A               THEN dwAlarmWord2 := dwAlarmWord2 OR 16#00000800; END_IF; (* Bit 11: Tension ChA Fault *)
IF bTensionTrip_B               THEN dwAlarmWord2 := dwAlarmWord2 OR 16#00001000; END_IF; (* Bit 12: Tension ChB Fault *)
IF bTensionTrip_C               THEN dwAlarmWord2 := dwAlarmWord2 OR 16#00002000; END_IF; (* Bit 13: Tension ChC Fault *)
IF bPressTrip_A                 THEN dwAlarmWord2 := dwAlarmWord2 OR 16#00004000; END_IF; (* Bit 14: Press ChA Fault *)
IF bPressTrip_B                 THEN dwAlarmWord2 := dwAlarmWord2 OR 16#00008000; END_IF; (* Bit 15: Press ChB Fault *)
IF bPressTrip_C                 THEN dwAlarmWord2 := dwAlarmWord2 OR 16#00010000; END_IF; (* Bit 16: Press ChC Fault *)
IF bTmrDegradedPress            THEN dwAlarmWord2 := dwAlarmWord2 OR 16#00020000; END_IF; (* Bit 17: Press TMR Degraded *)

END_FUNCTION_BLOCK
""")

    return "".join(parts)

if __name__ == "__main__":
    code = build_code()
    print(f"Generated code length: {len(code)} characters.")
    print(f"First line: {code.splitlines()[0]}")
    print(f"Last line: {code.splitlines()[-1]}")
