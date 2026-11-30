#!/usr/bin/env python3
"""
Generator script for FB_Semiconductor_WireBonding_ThermosonicTransducerControl
Target: 80,000 to 120,000+ characters
Full IEC 61131-3 Structured Text compliance, 100% control parity.
"""
import uuid
import json
import os
import re

def build_code():
    parts = []
    
    # -------------------------------------------------------------
    # HEADER & DECLARATION
    # -------------------------------------------------------------
    parts.append("""FUNCTION_BLOCK FB_Semiconductor_WireBonding_ThermosonicTransducerControl
(*
========================================================================================================================
LUMINA CYBER-PHYSICAL AUTOMATION ENGINE - SYNTHETIC DATASET ARCHITECT (V7 MAX-PERSONA)
PRINCIPAL AUTOMATION FELLOW & CYBER-PHYSICAL SYSTEMS CHAIR - 75+ YEARS CUMULATIVE INDUSTRIAL BENCHMARK
SECTOR: ELECTRONICS & SEMICONDUCTOR MANUFACTURING (IC PACKAGING & MICROELECTRONIC ASSEMBLY)
SYSTEM: ULTRA-HIGH-SPEED AUTOMATED THERMOSONIC GOLD/COPPER BALL WIRE BONDER (16 WIRES/SEC, 45 um ULTRA-FINE PITCH)
TARGET FB: FB_Semiconductor_WireBonding_ThermosonicTransducerControl

CORE CYBER-PHYSICAL ARCHITECTURAL CAPABILITIES:
1. 2oo3 TRIPLE MODULAR REDUNDANCY (TMR) SENSOR VOTING WITH DISCREPANCY TIMERS & BUMPLESS DEGRADATION:
   - Triad 1: Triplex Piezoelectric Normal Force Dynamometers (F1, F2, F3) [mN]
   - Triad 2: Triplex Laser Doppler Vibrometers / Capacitive Displacement Gauges (Z1, Z2, Z3) [um]
   - Triad 3: Triplex High-Frequency Transducer RF Power / Current Directional Couplers (P1, P2, P3) [mW]
2. FIRST-PRINCIPLES CYBER-PHYSICAL 4x4 DISCRETE STATE-SPACE MODEL & OBSERVER:
   - State Vector: x = [Z_piezo [um], Normal_Force [mN], Resonant_Impedance [Ohm], Scrub_Velocity [mm/s]]^T
   - Input Vector: u = [V_piezo [V], V_ultrasonic [V], I_vcm [mA], Duty_heater [%]]^T
   - Dynamic System Matrix Propagation: x[k+1] = A * x[k] + B * u[k], y[k] = C * x[k] + D * u[k]
   - Luenberger Observer Matrix Correction: x_hat[k+1] = x_model[k+1] + L * (y_voted[k] - y_est[k])
3. CLOSED-LOOP ULTRASONIC TRANSDUCER RESONANCE TRACKING (138 kHz NOMINAL):
   - High-Speed Digital Phase Locked Loop (PLL) Phase Angle Difference Demodulation (phi_V - phi_I)
   - Admittance Circle Locus Vector Tracking: Y = G + jB, Conductance G, Susceptance B -> 0 at Resonance
   - Acoustic Scrub Power Dissipation: P_us = V_rms * I_rms * cos(Delta_phi) = I_rms^2 * R_eff [mW]
4. RECEDING-HORIZON MODEL PREDICTIVE CONTROL (MPC) WITH PROJECTED GRADIENT DESCENT (PGD):
   - 5-Step Prediction Horizon (N = 5) with Quadratic Penalty Matrices Q (State), R (Actuator), P (Terminal)
   - Forward State Trajectory Unrolling & Backward Costate Adjoint Recursion (lambda_k = Q*e_k + A^T*lambda_{k+1})
   - Explicit Quadratic Cost Functional Evaluation: J = sum(e_k^T * Q * e_k + u_k^T * R * u_k) + e_N^T * P * e_N
   - Iterative Multi-Pass Projected Gradient Descent with Slew-Rate Limits & Voltage Saturation Clamps
   - Sub-Millisecond Impact Force Soft-Landing Braking to Suppress Silicon Crater & Die Pad Cracking
5. 14-STAGE PACKML DETERMINISTIC PRODUCTION FINITE STATE MACHINE (FSM):
   - High-Throughput 62.5 ms Full Wire Bonding Cycle Sequence (16 wires/second):
     * State 1:  STATE_DIE_ALIGN_VERIFY (PR Vision Alignment & Substrate Vacuum Check)
     * State 2:  STATE_WIRE_CLAMP_FEED (Wire Clamp Actuation & Tail Feed Spool Tensioning)
     * State 3:  STATE_EFO_SPARK_BALL_FORMATION (Negative 2.5 kV Spark Discharge, Free Air Ball FAB)
     * State 4:  STATE_FAB_OPTICAL_INSPECT (Optical PR Ball Diameter & Concentricity Verification)
     * State 5:  STATE_RAPID_DESCENT_APPROACH (Fast Z Descent to Search Height at 1200 mm/s)
     * State 6:  STATE_TOUCHDOWN_DETECTION (Sub-Millisecond Impact Force Sensing < 250 us)
     * State 7:  STATE_ULTRASONIC_SCRUB_BURST_1_BALL (Die Ball Bond Ultrasonic Scrub & IMC Growth)
     * State 8:  STATE_WIRE_LOOP_PROFILE_SHAPING (Multi-Segment Kink, Reverse Trajectory & Arch Forming)
     * State 9:  STATE_2ND_BOND_RAPID_DESCENT (Approach to Leadframe Crescent Stitch Pad)
     * State 10: STATE_TOUCHDOWN_DETECTION_2ND (Leadframe Touchdown Dampening & Normal Clamping)
     * State 11: STATE_ULTRASONIC_SCRUB_BURST_2_CRESCENT (Stitch Bond Scrub & Wedge Deformation)
     * State 12: STATE_WIRE_CLAMP_TEAR_TAIL_FEED (Clamp Pull Wire Neck Tearing & Tail Extension)
     * State 13: STATE_CAPILLARY_LIFT_CYCLE_COMPLETE (Clearance Retract & Wire Counter Increment)
     * State 14: STATE_REJECT_WIRE_SNARL_TRIP (Non-Stick Pad/Lead Safe Abort & EFO Spark Trip)
6. ISA-18.2 MULTI-TIER ALARM SYSTEM & 32-BIT SERIALIZED BIT-PACKED STATUS WORDS:
   - Multi-Tier Trip Points: High-High (HH), High (H), Low (L), Low-Low (LL) with Deadband Hysteresis
   - Process Alarms: Force Error, Frequency Detune, Transducer Impedance, FAB Diameter, Heater Temp, Tension
   - Telemetry Bitmasks: dwStatusWord, dwAlarmWord1 (Process Alarms), dwAlarmWord2 (Sensor & Hardware Interlocks)
========================================================================================================================
*)
VAR_INPUT
    (* Supervisory Commands & Safety Signals *)
    bEnable                         : BOOL;     (* System master execution enable command [-] *)
    bAutoCycleStart                 : BOOL;     (* Automatic continuous wire cycle start trigger [-] *)
    bEStopEmergencyStop             : BOOL;     (* Hardwired SIL-3 emergency stop circuit [active LOW] *)
    bResetAlarms                    : BOOL;     (* Master fault reset and alarm unlatch command [-] *)
    bManualJogZ                     : BOOL;     (* Manual bondhead Z-axis jog mode active [-] *)
    rManualJogVelocity              : REAL;     (* Manual jog velocity setpoint [mm/s] *)
    
    (* Process Setpoints *)
    rTargetBondForce_Ball           : REAL;     (* Setpoint normal bonding force for 1st ball bond [mN] *)
    rTargetBondForce_Crescent       : REAL;     (* Setpoint normal bonding force for 2nd crescent bond [mN] *)
    rTargetUltrasonicPower_Ball     : REAL;     (* Setpoint acoustic scrub power for 1st bond [mW] *)
    rTargetUltrasonicPower_Crescent : REAL;     (* Setpoint acoustic scrub power for 2nd bond [mW] *)
    rTargetResonanceFreq            : REAL;     (* Nominal ultrasonic horn resonance frequency [kHz] *)
    rHeaterStageTempSetpoint        : REAL;     (* Thermal chuck heating base plate setpoint [deg C] *)
    rWireFeedTensionSetpoint        : REAL;     (* Wire spool hysteresis tensioner back-pull setpoint [mN] *)
    rEFOSparkEnergySetpoint         : REAL;     (* Dynamic EFO spark target discharge energy [uJ] *)
    rTargetFABDiameter              : REAL;     (* Expected Free Air Ball spherical diameter [um] *)
    
    (* Trajectory Coordinates & Clearance Offsets *)
    rSearchHeightZ                  : REAL;     (* Fast descent transition search height coordinate [um] *)
    rDieBondZPosition               : REAL;     (* Die 1st bond target substrate pad plane coordinate [um] *)
    rLeadframeBondZPosition         : REAL;     (* Leadframe 2nd bond stitch pad plane coordinate [um] *)
    rWireLoopHeight                 : REAL;     (* Wire loop arch trajectory kink peak elevation [um] *)
    rWireLoopSpanLength             : REAL;     (* Horizontal wire loop span length from die to lead [um] *)
    rCapillaryRetractHeight         : REAL;     (* Capillary home clearance height above workpiece [um] *)
    
    (* 2oo3 TMR Sensor Inputs: Triad 1 - Dynamic Bonding Normal Force *)
    rForceTransducer_CH1            : REAL;     (* Piezo force sensor Channel 1 raw reading [mN] *)
    rForceTransducer_CH2            : REAL;     (* Piezo force sensor Channel 2 raw reading [mN] *)
    rForceTransducer_CH3            : REAL;     (* Piezo force sensor Channel 3 raw reading [mN] *)
    
    (* 2oo3 TMR Sensor Inputs: Triad 2 - Direct Z-Axis Displacement *)
    rLaserVibrometerZ_CH1           : REAL;     (* Laser vibrometer displacement Channel 1 raw reading [um] *)
    rLaserVibrometerZ_CH2           : REAL;     (* Laser vibrometer displacement Channel 2 raw reading [um] *)
    rLaserVibrometerZ_CH3           : REAL;     (* Laser vibrometer displacement Channel 3 raw reading [um] *)
    
    (* 2oo3 TMR Sensor Inputs: Triad 3 - Ultrasonic Acoustic Power & Current *)
    rTransducerRFPower_CH1          : REAL;     (* RF power directional coupler Channel 1 raw reading [mW] *)
    rTransducerRFPower_CH2          : REAL;     (* RF power directional coupler Channel 2 raw reading [mW] *)
    rTransducerRFPower_CH3          : REAL;     (* RF power directional coupler Channel 3 raw reading [mW] *)
    
    (* Environmental, Thermal, Vision & Auxiliary Sensors *)
    rHeaterStageTemp_PV             : REAL;     (* Substrate thermal chuck thermocouple temperature [deg C] *)
    rWireSpoolTension_PV            : REAL;     (* Micro-cantilever strain gauge wire feed tension [mN] *)
    rEFOSparkVoltage_PV             : REAL;     (* EFO high-voltage electrode instantaneous potential [V] *)
    rEFOSparkCurrent_PV             : REAL;     (* EFO spark discharge pulse instantaneous current [mA] *)
    rOpticalFABDiameter_PV          : REAL;     (* High-speed optical PR vision measured ball diameter [um] *)
    bVisionDiePR_Done               : BOOL;     (* Vision die pad pattern recognition match confirmed [-] *)
    bSubstrateVacuumClamped         : BOOL;     (* Workpiece vacuum chuck differential pressure switch [-] *)
    bWireSpoolRunoutSensor          : BOOL;     (* Wire spool empty optical photomicrosensor [-] *)
    rTransducerPhaseAngle_PV        : REAL;     (* High-speed RF phase detector measured angle difference [deg] *)
    tTaskCycleTime                  : TIME;     (* Deterministic PLC interrupt task period [ms] *)
END_VAR
VAR_OUTPUT
    (* Supervisory Status & Operating State *)
    bSystemReady                    : BOOL;     (* Transducer, piezo stages and safety interlocks ready [-] *)
    bBondCycleActive                : BOOL;     (* High-speed automatic wire cycle currently executing [-] *)
    bCycleComplete                  : BOOL;     (* Single wire bonding cycle completed strobe [pulse] *)
    bEFOFiredSuccess                : BOOL;     (* Free air ball spark discharge successfully verified [-] *)
    bTouchdownDetected              : BOOL;     (* Sub-millisecond impact touchdown contact detected [-] *)
    bWireSnarlFault                 : BOOL;     (* Wire tail tear failure or non-stick fault latched [-] *)
    nBondingState_Out               : INT;      (* Active PackML operational state ID [1..14] *)
    diWireCounter                   : DINT;     (* Lifetime successfully bonded wire count [wires] *)
    rCycleDuration_ms               : REAL;     (* Execution duration of the last wire bond cycle [ms] *)
    
    (* Actuator Drives & Analog Commands *)
    rPiezoDriveVoltage_Cmd          : REAL;     (* Direct-drive Z-axis piezo amplifier control voltage [V] *)
    rVCMDriveCurrent_Cmd            : REAL;     (* Voice coil motor coarse positioning current command [mA] *)
    rUltrasonicAmplitude_Cmd        : REAL;     (* Ultrasonic generator RF drive voltage amplitude [V] *)
    rUltrasonicFreq_Cmd             : REAL;     (* Ultrasonic generator PLL synthesized frequency [kHz] *)
    rHeaterDuty_Cmd                 : REAL;     (* Substrate thermal chuck solid-state relay PWM duty [%] *)
    rWireSpoolBrake_Cmd             : REAL;     (* Spool hysteresis tensioner electromagnetic brake [mN] *)
    bWireClampActuator_Cmd          : BOOL;     (* Fast piezo wire clamp actuator solenoid command [HIGH=Clamped] *)
    bEFOHighVoltageEnable_Cmd       : BOOL;     (* High-voltage negative spark generation trigger gate [-] *)
    
    (* Cyber-Physical Voted & Estimated States *)
    rVotedBondForce                 : REAL;     (* 2oo3 TMR validated bonding normal force [mN] *)
    rVotedZPosition                 : REAL;     (* 2oo3 TMR validated Z-axis bondhead displacement [um] *)
    rVotedTransducerPower           : REAL;     (* 2oo3 TMR validated ultrasonic acoustic power [mW] *)
    rResonantImpedance              : REAL;     (* Estimated ultrasonic horn electromechanical impedance [Ohm] *)
    rScrubVelocity                  : REAL;     (* Estimated ultrasonic lateral micro-scrub tip velocity [mm/s] *)
    rIMCFormationIndex              : REAL;     (* Intermetallic compound bond growth progress metric [%] *)
    
    (* ISA-18.2 Bit-Packed Telemetry Words *)
    dwStatusWord                    : DWORD;    (* 32-bit bit-packed system status telemetry word [-] *)
    dwAlarmWord1                    : DWORD;    (* 32-bit ISA-18.2 process alarm bitmask [-] *)
    dwAlarmWord2                    : DWORD;    (* 32-bit sensor voting & hardware fault bitmask [-] *)
END_VAR
VAR
    (* ========================================================================= *)
    (* INTERNAL CYBER-PHYSICAL STATE-SPACE MATRICES & ESTIMATION VECTORS         *)
    (* ========================================================================= *)
    (* State vector: x = [Z_piezo [um], Normal_Force [mN], Resonant_Z [Ohm], Scrub_Vel [mm/s]] *)
    rState_x1                       : REAL;     (* x1: Bondhead piezo Z displacement [um] *)
    rState_x2                       : REAL;     (* x2: Dynamic bonding normal force [mN] *)
    rState_x3                       : REAL;     (* x3: Transducer resonant impedance magnitude [Ohm] *)
    rState_x4                       : REAL;     (* x4: Bonding interface scrub velocity [mm/s] *)
    
    rStateNext_x1                   : REAL;     (* x1[k+1] unrolled next state [um] *)
    rStateNext_x2                   : REAL;     (* x2[k+1] unrolled next state [mN] *)
    rStateNext_x3                   : REAL;     (* x3[k+1] unrolled next state [Ohm] *)
    rStateNext_x4                   : REAL;     (* x4[k+1] unrolled next state [mm/s] *)
    
    (* Plant Discrete State-Space System Matrix A (4x4) *)
    rMatA_11                        : REAL;     (* A[1,1] Piezo mechanical pole damping decay [-] *)
    rMatA_12                        : REAL;     (* A[1,2] Substrate compliance reaction coupling [um/mN] *)
    rMatA_13                        : REAL;     (* A[1,3] Piezo dielectric thermal impedance drift [um/Ohm] *)
    rMatA_14                        : REAL;     (* A[1,4] Ultrasonic scrub dynamic Z dilation [um/(mm/s)] *)
    rMatA_21                        : REAL;     (* A[2,1] Gold ball elastoplastic stiffness [mN/um] *)
    rMatA_22                        : REAL;     (* A[2,2] Contact viscous dissipation damping [-] *)
    rMatA_23                        : REAL;     (* A[2,3] Acoustic softening yield stress reduction [mN/Ohm] *)
    rMatA_24                        : REAL;     (* A[2,4] Dynamic scrubbing shear friction reaction [mN/(mm/s)] *)
    rMatA_31                        : REAL;     (* A[3,1] Capillary deflection acoustic detune [Ohm/um] *)
    rMatA_32                        : REAL;     (* A[3,2] Acoustic horn mechanical clamping load [Ohm/mN] *)
    rMatA_33                        : REAL;     (* A[3,3] Langevin PZT ceramic resonance decay [-] *)
    rMatA_34                        : REAL;     (* A[3,4] Micro-scrub boundary lubrication factor [Ohm/(mm/s)] *)
    rMatA_41                        : REAL;     (* A[4,1] Capillary flexure scrub velocity coupling [(mm/s)/um] *)
    rMatA_42                        : REAL;     (* A[4,2] Coulomb friction braking deceleration [(mm/s)/mN] *)
    rMatA_43                        : REAL;     (* A[4,3] Acoustic impedance mismatch reflection [(mm/s)/Ohm] *)
    rMatA_44                        : REAL;     (* A[4,4] High-frequency scrub velocity inertia pole [-] *)
    
    (* Plant Discrete Input Coupling Matrix B (4x4) *)
    rMatB_11                        : REAL;     (* B[1,1] Piezo d33 inverse piezoelectric expansion [um/V] *)
    rMatB_12                        : REAL;     (* B[1,2] Ultrasonic acoustic back-EMF Z reaction [um/V] *)
    rMatB_13                        : REAL;     (* B[1,3] VCM coarse flexure linkage compliance [um/mA] *)
    rMatB_14                        : REAL;     (* B[1,4] Thermal expansion of bondhead horn [um/%] *)
    rMatB_21                        : REAL;     (* B[2,1] Piezo voltage normal force authority [mN/V] *)
    rMatB_22                        : REAL;     (* B[2,2] Acoustic levitation force transient [mN/V] *)
    rMatB_23                        : REAL;     (* B[2,3] VCM drive current force authority [mN/mA] *)
    rMatB_24                        : REAL;     (* B[2,4] Thermal chuck expansion force bias [mN/%] *)
    rMatB_31                        : REAL;     (* B[3,1] Piezo drive voltage dielectric coupling [Ohm/V] *)
    rMatB_32                        : REAL;     (* B[3,2] Transducer voltage non-linear loss [Ohm/V] *)
    rMatB_33                        : REAL;     (* B[3,3] VCM magnetic cross-talk impedance [Ohm/mA] *)
    rMatB_34                        : REAL;     (* B[3,4] Thermal chuck heat transfer impedance shift [Ohm/%] *)
    rMatB_41                        : REAL;     (* B[4,1] Piezo step scrub velocity shock [(mm/s)/V] *)
    rMatB_42                        : REAL;     (* B[4,2] Ultrasonic horn tip acoustic velocity gain [(mm/s)/V] *)
    rMatB_43                        : REAL;     (* B[4,3] VCM high-frequency dither velocity [(mm/s)/mA] *)
    rMatB_44                        : REAL;     (* B[4,4] Thermal scrub boundary layer softening [(mm/s)/%] *)
    
    (* Plant Discrete Output Matrix C (4x4) *)
    rMatC_11                        : REAL;     (* C[1,1] Z displacement observation gain [um/um] *)
    rMatC_22                        : REAL;     (* C[2,2] Normal force observation gain [mN/mN] *)
    rMatC_33                        : REAL;     (* C[3,3] Transducer impedance observation gain [Ohm/Ohm] *)
    rMatC_42                        : REAL;     (* C[4,2] Acoustic power normal force coupling [mW/mN] *)
    rMatC_43                        : REAL;     (* C[4,3] Acoustic power impedance dissipation [mW/Ohm] *)
    rMatC_44                        : REAL;     (* C[4,4] Acoustic power lateral scrub dissipation [mW/(mm/s)] *)
    
    (* Plant Direct Feedthrough Matrix D (4x4) *)
    rMatD_42                        : REAL;     (* D[4,2] Transducer direct voltage RF power conversion [mW/V] *)
    
    (* Luenberger State Observer Gain Matrix L (4x4) *)
    rMatL_11                        : REAL;     (* L[1,1] Z displacement observer correction gain [-] *)
    rMatL_12                        : REAL;     (* L[1,2] Force to Z displacement observer cross-gain [um/mN] *)
    rMatL_21                        : REAL;     (* L[2,1] Z displacement to force observer cross-gain [mN/um] *)
    rMatL_22                        : REAL;     (* L[2,2] Normal force observer correction gain [-] *)
    rMatL_33                        : REAL;     (* L[3,3] Impedance observer correction gain [-] *)
    rMatL_43                        : REAL;     (* L[4,3] Impedance to scrub velocity observer gain [(mm/s)/Ohm] *)
    rMatL_44                        : REAL;     (* L[4,4] Acoustic power to scrub velocity observer gain [(mm/s)/mW] *)
    
    (* Model Output Estimations & Innovation Errors *)
    rEstOutput_y1                   : REAL;     (* Estimated Z position [um] *)
    rEstOutput_y2                   : REAL;     (* Estimated normal force [mN] *)
    rEstOutput_y3                   : REAL;     (* Estimated resonant impedance [Ohm] *)
    rEstOutput_y4                   : REAL;     (* Estimated acoustic power dissipation [mW] *)
    rInnov_e1                       : REAL;     (* Innovation error on Z position [um] *)
    rInnov_e2                       : REAL;     (* Innovation error on normal force [mN] *)
    rInnov_e3                       : REAL;     (* Innovation error on resonant impedance [Ohm] *)
    rInnov_e4                       : REAL;     (* Innovation error on acoustic power [mW] *)
    
    (* ========================================================================= *)
    (* RECEDING-HORIZON MPC OPTIMIZATION VARIABLES (HORIZON N = 5)               *)
    (* ========================================================================= *)
    (* MPC Quadratic Penalty Weights *)
    rMPC_Q11                        : REAL;     (* Q[1,1] Z tracking error penalty [(1/um)^2] *)
    rMPC_Q12                        : REAL;     (* Q[1,2] Z-Force cross-coupling overshoot penalty *)
    rMPC_Q21                        : REAL;     (* Q[2,1] Force-Z cross-coupling penalty *)
    rMPC_Q22                        : REAL;     (* Q[2,2] Normal force error penalty [(1/mN)^2] *)
    rMPC_Q33                        : REAL;     (* Q[3,3] Transducer impedance detuning penalty [(1/Ohm)^2] *)
    rMPC_Q44                        : REAL;     (* Q[4,4] Scrub velocity error penalty [(s/mm)^2] *)
    
    rMPC_R11                        : REAL;     (* R[1,1] Piezo drive voltage effort penalty [(1/V)^2] *)
    rMPC_R22                        : REAL;     (* R[2,2] Ultrasonic generator voltage effort penalty [(1/V)^2] *)
    rMPC_R33                        : REAL;     (* R[3,3] VCM current effort penalty [(1/mA)^2] *)
    rMPC_R44                        : REAL;     (* R[4,4] Heater duty effort penalty [(1/% variance)^2] *)
    
    rMPC_P11                        : REAL;     (* P[1,1] Terminal Z tracking error penalty *)
    rMPC_P22                        : REAL;     (* P[2,2] Terminal normal force error penalty *)
    rMPC_P33                        : REAL;     (* P[3,3] Terminal impedance error penalty *)
    rMPC_P44                        : REAL;     (* P[4,4] Terminal scrub velocity error penalty *)
    
    rMPC_AlphaPGD                   : REAL;     (* Projected gradient descent step size learning rate [-] *)
    rMPC_TotalCost_J                : REAL;     (* Computed scalar total quadratic cost J [-] *)
    rMPC_StateCost_J                : REAL;     (* State tracking error cost component [-] *)
    rMPC_ActuatorCost_J             : REAL;     (* Control actuation effort cost component [-] *)
    rMPC_TerminalCost_J             : REAL;     (* Terminal horizon state penalty component [-] *)
    
    (* Horizon Reference Trajectories: x_ref[0..5][1..4] *)
    rRefTraj_x1_k0                  : REAL;     (* Reference Z position at k=0 [um] *)
    rRefTraj_x1_k1                  : REAL;     (* Reference Z position at k=1 [um] *)
    rRefTraj_x1_k2                  : REAL;     (* Reference Z position at k=2 [um] *)
    rRefTraj_x1_k3                  : REAL;     (* Reference Z position at k=3 [um] *)
    rRefTraj_x1_k4                  : REAL;     (* Reference Z position at k=4 [um] *)
    rRefTraj_x1_k5                  : REAL;     (* Reference Z position at k=5 [um] *)
    
    rRefTraj_x2_k0                  : REAL;     (* Reference force at k=0 [mN] *)
    rRefTraj_x2_k1                  : REAL;     (* Reference force at k=1 [mN] *)
    rRefTraj_x2_k2                  : REAL;     (* Reference force at k=2 [mN] *)
    rRefTraj_x2_k3                  : REAL;     (* Reference force at k=3 [mN] *)
    rRefTraj_x2_k4                  : REAL;     (* Reference force at k=4 [mN] *)
    rRefTraj_x2_k5                  : REAL;     (* Reference force at k=5 [mN] *)
    
    rRefTraj_x3_k0                  : REAL;     (* Reference impedance at k=0 [Ohm] *)
    rRefTraj_x3_k1                  : REAL;     (* Reference impedance at k=1 [Ohm] *)
    rRefTraj_x3_k2                  : REAL;     (* Reference impedance at k=2 [Ohm] *)
    rRefTraj_x3_k3                  : REAL;     (* Reference impedance at k=3 [Ohm] *)
    rRefTraj_x3_k4                  : REAL;     (* Reference impedance at k=4 [Ohm] *)
    rRefTraj_x3_k5                  : REAL;     (* Reference impedance at k=5 [Ohm] *)
    
    rRefTraj_x4_k0                  : REAL;     (* Reference scrub velocity at k=0 [mm/s] *)
    rRefTraj_x4_k1                  : REAL;     (* Reference scrub velocity at k=1 [mm/s] *)
    rRefTraj_x4_k2                  : REAL;     (* Reference scrub velocity at k=2 [mm/s] *)
    rRefTraj_x4_k3                  : REAL;     (* Reference scrub velocity at k=3 [mm/s] *)
    rRefTraj_x4_k4                  : REAL;     (* Reference scrub velocity at k=4 [mm/s] *)
    rRefTraj_x4_k5                  : REAL;     (* Reference scrub velocity at k=5 [mm/s] *)
    
    (* Forward Predicted State Trajectory: x_pred[0..5][1..4] *)
    rPred_x1_k0                     : REAL;     (* Predicted Z position k=0 [um] *)
    rPred_x1_k1                     : REAL;     (* Predicted Z position k=1 [um] *)
    rPred_x1_k2                     : REAL;     (* Predicted Z position k=2 [um] *)
    rPred_x1_k3                     : REAL;     (* Predicted Z position k=3 [um] *)
    rPred_x1_k4                     : REAL;     (* Predicted Z position k=4 [um] *)
    rPred_x1_k5                     : REAL;     (* Predicted Z position k=5 [um] *)
    
    rPred_x2_k0                     : REAL;     (* Predicted normal force k=0 [mN] *)
    rPred_x2_k1                     : REAL;     (* Predicted normal force k=1 [mN] *)
    rPred_x2_k2                     : REAL;     (* Predicted normal force k=2 [mN] *)
    rPred_x2_k3                     : REAL;     (* Predicted normal force k=3 [mN] *)
    rPred_x2_k4                     : REAL;     (* Predicted normal force k=4 [mN] *)
    rPred_x2_k5                     : REAL;     (* Predicted normal force k=5 [mN] *)
    
    rPred_x3_k0                     : REAL;     (* Predicted impedance k=0 [Ohm] *)
    rPred_x3_k1                     : REAL;     (* Predicted impedance k=1 [Ohm] *)
    rPred_x3_k2                     : REAL;     (* Predicted impedance k=2 [Ohm] *)
    rPred_x3_k3                     : REAL;     (* Predicted impedance k=3 [Ohm] *)
    rPred_x3_k4                     : REAL;     (* Predicted impedance k=4 [Ohm] *)
    rPred_x3_k5                     : REAL;     (* Predicted impedance k=5 [Ohm] *)
    
    rPred_x4_k0                     : REAL;     (* Predicted scrub velocity k=0 [mm/s] *)
    rPred_x4_k1                     : REAL;     (* Predicted scrub velocity k=1 [mm/s] *)
    rPred_x4_k2                     : REAL;     (* Predicted scrub velocity k=2 [mm/s] *)
    rPred_x4_k3                     : REAL;     (* Predicted scrub velocity k=3 [mm/s] *)
    rPred_x4_k4                     : REAL;     (* Predicted scrub velocity k=4 [mm/s] *)
    rPred_x4_k5                     : REAL;     (* Predicted scrub velocity k=5 [mm/s] *)
    
    (* Forward Predicted Control Trajectory: u_pred[0..4][1..4] *)
    rCtrl_u1_k0                     : REAL;     (* Actuator command u1 Piezo Voltage k=0 [V] *)
    rCtrl_u1_k1                     : REAL;     (* Actuator command u1 Piezo Voltage k=1 [V] *)
    rCtrl_u1_k2                     : REAL;     (* Actuator command u1 Piezo Voltage k=2 [V] *)
    rCtrl_u1_k3                     : REAL;     (* Actuator command u1 Piezo Voltage k=3 [V] *)
    rCtrl_u1_k4                     : REAL;     (* Actuator command u1 Piezo Voltage k=4 [V] *)
    
    rCtrl_u2_k0                     : REAL;     (* Actuator command u2 Ultrasonic Amp k=0 [V] *)
    rCtrl_u2_k1                     : REAL;     (* Actuator command u2 Ultrasonic Amp k=1 [V] *)
    rCtrl_u2_k2                     : REAL;     (* Actuator command u2 Ultrasonic Amp k=2 [V] *)
    rCtrl_u2_k3                     : REAL;     (* Actuator command u2 Ultrasonic Amp k=3 [V] *)
    rCtrl_u2_k4                     : REAL;     (* Actuator command u2 Ultrasonic Amp k=4 [V] *)
    
    rCtrl_u3_k0                     : REAL;     (* Actuator command u3 VCM Current k=0 [mA] *)
    rCtrl_u3_k1                     : REAL;     (* Actuator command u3 VCM Current k=1 [mA] *)
    rCtrl_u3_k2                     : REAL;     (* Actuator command u3 VCM Current k=2 [mA] *)
    rCtrl_u3_k3                     : REAL;     (* Actuator command u3 VCM Current k=3 [mA] *)
    rCtrl_u3_k4                     : REAL;     (* Actuator command u3 VCM Current k=4 [mA] *)
    
    rCtrl_u4_k0                     : REAL;     (* Actuator command u4 Heater Duty k=0 [%] *)
    rCtrl_u4_k1                     : REAL;     (* Actuator command u4 Heater Duty k=1 [%] *)
    rCtrl_u4_k2                     : REAL;     (* Actuator command u4 Heater Duty k=2 [%] *)
    rCtrl_u4_k3                     : REAL;     (* Actuator command u4 Heater Duty k=3 [%] *)
    rCtrl_u4_k4                     : REAL;     (* Actuator command u4 Heater Duty k=4 [%] *)
    
    (* Tracking Errors: e[0..5][1..4] *)
    rErr_x1_k0                      : REAL;     (* e1 at k=0 [um] *)
    rErr_x1_k1                      : REAL;     (* e1 at k=1 [um] *)
    rErr_x1_k2                      : REAL;     (* e1 at k=2 [um] *)
    rErr_x1_k3                      : REAL;     (* e1 at k=3 [um] *)
    rErr_x1_k4                      : REAL;     (* e1 at k=4 [um] *)
    rErr_x1_k5                      : REAL;     (* e1 at k=5 [um] *)
    
    rErr_x2_k0                      : REAL;     (* e2 at k=0 [mN] *)
    rErr_x2_k1                      : REAL;     (* e2 at k=1 [mN] *)
    rErr_x2_k2                      : REAL;     (* e2 at k=2 [mN] *)
    rErr_x2_k3                      : REAL;     (* e2 at k=3 [mN] *)
    rErr_x2_k4                      : REAL;     (* e2 at k=4 [mN] *)
    rErr_x2_k5                      : REAL;     (* e2 at k=5 [mN] *)
    
    rErr_x3_k0                      : REAL;     (* e3 at k=0 [Ohm] *)
    rErr_x3_k1                      : REAL;     (* e3 at k=1 [Ohm] *)
    rErr_x3_k2                      : REAL;     (* e3 at k=2 [Ohm] *)
    rErr_x3_k3                      : REAL;     (* e3 at k=3 [Ohm] *)
    rErr_x3_k4                      : REAL;     (* e3 at k=4 [Ohm] *)
    rErr_x3_k5                      : REAL;     (* e3 at k=5 [Ohm] *)
    
    rErr_x4_k0                      : REAL;     (* e4 at k=0 [mm/s] *)
    rErr_x4_k1                      : REAL;     (* e4 at k=1 [mm/s] *)
    rErr_x4_k2                      : REAL;     (* e4 at k=2 [mm/s] *)
    rErr_x4_k3                      : REAL;     (* e4 at k=3 [mm/s] *)
    rErr_x4_k4                      : REAL;     (* e4 at k=4 [mm/s] *)
    rErr_x4_k5                      : REAL;     (* e4 at k=5 [mm/s] *)
    
    (* Adjoint Costate Vectors: lambda[0..5][1..4] *)
    rLambda_1_k0                    : REAL;     (* lambda 1 at k=0 *)
    rLambda_1_k1                    : REAL;     (* lambda 1 at k=1 *)
    rLambda_1_k2                    : REAL;     (* lambda 1 at k=2 *)
    rLambda_1_k3                    : REAL;     (* lambda 1 at k=3 *)
    rLambda_1_k4                    : REAL;     (* lambda 1 at k=4 *)
    rLambda_1_k5                    : REAL;     (* lambda 1 at k=5 (Terminal) *)
    
    rLambda_2_k0                    : REAL;     (* lambda 2 at k=0 *)
    rLambda_2_k1                    : REAL;     (* lambda 2 at k=1 *)
    rLambda_2_k2                    : REAL;     (* lambda 2 at k=2 *)
    rLambda_2_k3                    : REAL;     (* lambda 2 at k=3 *)
    rLambda_2_k4                    : REAL;     (* lambda 2 at k=4 *)
    rLambda_2_k5                    : REAL;     (* lambda 2 at k=5 (Terminal) *)
    
    rLambda_3_k0                    : REAL;     (* lambda 3 at k=0 *)
    rLambda_3_k1                    : REAL;     (* lambda 3 at k=1 *)
    rLambda_3_k2                    : REAL;     (* lambda 3 at k=2 *)
    rLambda_3_k3                    : REAL;     (* lambda 3 at k=3 *)
    rLambda_3_k4                    : REAL;     (* lambda 3 at k=4 *)
    rLambda_3_k5                    : REAL;     (* lambda 3 at k=5 (Terminal) *)
    
    rLambda_4_k0                    : REAL;     (* lambda 4 at k=0 *)
    rLambda_4_k1                    : REAL;     (* lambda 4 at k=1 *)
    rLambda_4_k2                    : REAL;     (* lambda 4 at k=2 *)
    rLambda_4_k3                    : REAL;     (* lambda 4 at k=3 *)
    rLambda_4_k4                    : REAL;     (* lambda 4 at k=4 *)
    rLambda_4_k5                    : REAL;     (* lambda 4 at k=5 (Terminal) *)
    
    (* Gradient of Quadratic Cost w.r.t Controls: Grad[0..4][1..4] *)
    rGrad_u1_k0                     : REAL;     (* dJ/du1 at k=0 *)
    rGrad_u1_k1                     : REAL;     (* dJ/du1 at k=1 *)
    rGrad_u1_k2                     : REAL;     (* dJ/du1 at k=2 *)
    rGrad_u1_k3                     : REAL;     (* dJ/du1 at k=3 *)
    rGrad_u1_k4                     : REAL;     (* dJ/du1 at k=4 *)
    
    rGrad_u2_k0                     : REAL;     (* dJ/du2 at k=0 *)
    rGrad_u2_k1                     : REAL;     (* dJ/du2 at k=1 *)
    rGrad_u2_k2                     : REAL;     (* dJ/du2 at k=2 *)
    rGrad_u2_k3                     : REAL;     (* dJ/du2 at k=3 *)
    rGrad_u2_k4                     : REAL;     (* dJ/du2 at k=4 *)
    
    rGrad_u3_k0                     : REAL;     (* dJ/du3 at k=0 *)
    rGrad_u3_k1                     : REAL;     (* dJ/du3 at k=1 *)
    rGrad_u3_k2                     : REAL;     (* dJ/du3 at k=2 *)
    rGrad_u3_k3                     : REAL;     (* dJ/du3 at k=3 *)
    rGrad_u3_k4                     : REAL;     (* dJ/du3 at k=4 *)
    
    rGrad_u4_k0                     : REAL;     (* dJ/du4 at k=0 *)
    rGrad_u4_k1                     : REAL;     (* dJ/du4 at k=1 *)
    rGrad_u4_k2                     : REAL;     (* dJ/du4 at k=2 *)
    rGrad_u4_k3                     : REAL;     (* dJ/du4 at k=3 *)
    rGrad_u4_k4                     : REAL;     (* dJ/du4 at k=4 *)
    
    (* Actuator Slew Rate Bounds and Hard Physical Limits *)
    rMaxPiezoVoltage                : REAL;     (* Maximum forward piezo voltage clamp [V] *)
    rMinPiezoVoltage                : REAL;     (* Minimum reverse piezo voltage clamp [V] *)
    rMaxPiezoSlewRate               : REAL;     (* Maximum piezo voltage delta per step [V/step] *)
    rMaxUltrasonicAmp               : REAL;     (* Maximum ultrasonic drive amplitude [V] *)
    rMaxUltrasonicSlewRate          : REAL;     (* Maximum ultrasonic amplitude slew [V/step] *)
    rMaxVCMCurrent                  : REAL;     (* Maximum VCM coil current [mA] *)
    rMinVCMCurrent                  : REAL;     (* Minimum reverse VCM coil current [mA] *)
    rMaxVCMSlewRate                 : REAL;     (* Maximum VCM current step [mA/step] *)
    rPrevPiezoCmd                   : REAL;     (* Historical previous step piezo voltage [V] *)
    rPrevUltrasonicCmd              : REAL;     (* Historical previous step ultrasonic amplitude [V] *)
    rPrevVCMCmd                     : REAL;     (* Historical previous step VCM current [mA] *)
    rPrevHeaterCmd                  : REAL;     (* Historical previous step heater duty [%] *)
    
    (* ========================================================================= *)
    (* 2oo3 TRIPLE MODULAR REDUNDANCY (TMR) SENSOR VOTING STRUCTURES             *)
    (* ========================================================================= *)
    (* Triad 1: Piezo Dynamic Normal Force Transducers *)
    rForce_Dev12                    : REAL;     (* Force deviation |CH1 - CH2| [mN] *)
    rForce_Dev23                    : REAL;     (* Force deviation |CH2 - CH3| [mN] *)
    rForce_Dev13                    : REAL;     (* Force deviation |CH1 - CH3| [mN] *)
    rForce_Tolerance                : REAL;     (* Maximum permissible force discrepancy [mN] *)
    nForce_DiscrepTimer12           : DINT;     (* Discrepancy persistence counter CH1 vs CH2 [cycles] *)
    nForce_DiscrepTimer23           : DINT;     (* Discrepancy persistence counter CH2 vs CH3 [cycles] *)
    nForce_DiscrepTimer13           : DINT;     (* Discrepancy persistence counter CH1 vs CH3 [cycles] *)
    bForce_CH1_Fault                : BOOL;     (* Force sensor channel 1 hardware failure latch *)
    bForce_CH2_Fault                : BOOL;     (* Force sensor channel 2 hardware failure latch *)
    bForce_CH3_Fault                : BOOL;     (* Force sensor channel 3 hardware failure latch *)
    nForce_TMRMode                  : INT;      (* Active voting mode: 3=Triplex, 2=Duplex, 1=Simplex, 0=Fail *)
    
    (* Triad 2: Z-Axis Laser Vibrometers / Capacitive Displacement Gauges *)
    rZ_Dev12                        : REAL;     (* Z displacement deviation |CH1 - CH2| [um] *)
    rZ_Dev23                        : REAL;     (* Z displacement deviation |CH2 - CH3| [um] *)
    rZ_Dev13                        : REAL;     (* Z displacement deviation |CH1 - CH3| [um] *)
    rZ_Tolerance                    : REAL;     (* Maximum permissible Z discrepancy [um] *)
    nZ_DiscrepTimer12               : DINT;     (* Discrepancy persistence counter CH1 vs CH2 [cycles] *)
    nZ_DiscrepTimer23               : DINT;     (* Discrepancy persistence counter CH2 vs CH3 [cycles] *)
    nZ_DiscrepTimer13               : DINT;     (* Discrepancy persistence counter CH1 vs CH3 [cycles] *)
    bZ_CH1_Fault                    : BOOL;     (* Z sensor channel 1 hardware failure latch *)
    bZ_CH2_Fault                    : BOOL;     (* Z sensor channel 2 hardware failure latch *)
    bZ_CH3_Fault                    : BOOL;     (* Z sensor channel 3 hardware failure latch *)
    nZ_TMRMode                      : INT;      (* Active voting mode: 3=Triplex, 2=Duplex, 1=Simplex, 0=Fail *)
    
    (* Triad 3: Ultrasonic Transducer RF Directional Coupler Power Sensors *)
    rP_Dev12                        : REAL;     (* Power deviation |CH1 - CH2| [mW] *)
    rP_Dev23                        : REAL;     (* Power deviation |CH2 - CH3| [mW] *)
    rP_Dev13                        : REAL;     (* Power deviation |CH1 - CH3| [mW] *)
    rP_Tolerance                    : REAL;     (* Maximum permissible RF power discrepancy [mW] *)
    nP_DiscrepTimer12               : DINT;     (* Discrepancy persistence counter CH1 vs CH2 [cycles] *)
    nP_DiscrepTimer23               : DINT;     (* Discrepancy persistence counter CH2 vs CH3 [cycles] *)
    nP_DiscrepTimer13               : DINT;     (* Discrepancy persistence counter CH1 vs CH3 [cycles] *)
    bP_CH1_Fault                    : BOOL;     (* Power sensor channel 1 hardware failure latch *)
    bP_CH2_Fault                    : BOOL;     (* Power sensor channel 2 hardware failure latch *)
    bP_CH3_Fault                    : BOOL;     (* Power sensor channel 3 hardware failure latch *)
    nP_TMRMode                      : INT;      (* Active voting mode: 3=Triplex, 2=Duplex, 1=Simplex, 0=Fail *)
    
    nDiscrepancyTripCycles          : DINT;     (* Discrepancy timer trip limit [cycles] *)
    
    (* ========================================================================= *)
    (* ULTRASONIC PHASE LOCKED LOOP (PLL) & ADMITTANCE TRACKING VARIABLES        *)
    (* ========================================================================= *)
    rPLL_PhaseError                 : REAL;     (* Phase angle error Delta_phi = phi_V - phi_I [deg] *)
    rPLL_Integral                   : REAL;     (* Digital PLL frequency integrator accumulator [kHz] *)
    rPLL_Kp                         : REAL;     (* PLL proportional tracking gain [kHz/deg] *)
    rPLL_Ki                         : REAL;     (* PLL integral tracking gain [kHz/(deg*ms)] *)
    rPLL_MinFreq                    : REAL;     (* Minimum horn series resonance search clamp [kHz] *)
    rPLL_MaxFreq                    : REAL;     (* Maximum horn parallel resonance search clamp [kHz] *)
    rTransducerAdmittance_G         : REAL;     (* Real electrical conductance G = R / |Z|^2 [mS] *)
    rTransducerSusceptance_B        : REAL;     (* Imaginary electrical susceptance B = -X / |Z|^2 [mS] *)
    rTransducerImpedancePhase       : REAL;     (* Estimated acoustic load phase angle [deg] *)
    rAcousticEnergyAccumulator      : REAL;     (* Integrated ultrasonic energy delivered to bond [mJ] *)
    
    (* ========================================================================= *)
    (* ELECTRONIC FLAME-OFF (EFO) SPARK GENERATOR STATE VARIABLES                *)
    (* ========================================================================= *)
    rEFOSparkEnergyIntegral         : REAL;     (* Integrated spark discharge energy [uJ] *)
    rEFOSparkDuration_us            : REAL;     (* Active spark ionization discharge pulse duration [us] *)
    nEFOSparkTimer_us               : DINT;     (* High-resolution spark pulse timer counter [us] *)
    bEFODischargeComplete           : BOOL;     (* EFO spark discharge cycle complete flag *)
    bEFOSparkMissFlag               : BOOL;     (* Open circuit misfire detected *)
    bEFOSparkClumpFlag              : BOOL;     (* Short circuit wire clump detected *)
    
    (* ========================================================================= *)
    (* PACKML FINITE STATE MACHINE (FSM) & TRAJECTORY GENERATOR                  *)
    (* ========================================================================= *)
    nBondingState                   : INT;      (* Active operational FSM state [1..14] *)
    nPreviousState                  : INT;      (* Previous operational state for transition audits *)
    rStateTimer_ms                  : REAL;     (* Continuous dwell timer in current state [ms] *)
    rCycleTimer_ms                  : REAL;     (* Total single wire bond execution stopwatch [ms] *)
    rTrajectoryZ_Target             : REAL;     (* Active dynamic Z trajectory coordinate [um] *)
    rTrajectoryZ_Vel                : REAL;     (* Active Z-axis command velocity [mm/s] *)
    rLoopStepProgress               : REAL;     (* Normalized wire loop trajectory progress [0.0..1.0] *)
    nLoopProfilePhase               : INT;      (* Wire loop kink phase: 1=Lift, 2=Kink, 3=Reverse, 4=Arch *)
    bTouchdownLatched               : BOOL;     (* Normal impact force contact verified flag *)
    rTouchdownThresholdForce        : REAL;     (* Impact sensitivity contact trigger threshold [mN] *)
    rTouchdownBrakeDecel            : REAL;     (* Piezo dynamic deceleration soft-landing limit [mN/us] *)
    
    (* ========================================================================= *)
    (* ISA-18.2 MULTI-TIER ALARM LIMITS & DEADBAND HYSTERESIS                    *)
    (* ========================================================================= *)
    (* Force Error Alarms [mN] *)
    rAlarmForce_HH_Limit            : REAL;     (* Force error High-High trip threshold [mN] *)
    rAlarmForce_H_Limit             : REAL;     (* Force error High warning threshold [mN] *)
    rAlarmForce_Deadband            : REAL;     (* Force error deadband hysteresis [mN] *)
    bAlarmForce_HH_Active           : BOOL;     (* Force High-High trip active *)
    bAlarmForce_H_Active            : BOOL;     (* Force High warning active *)
    
    (* Ultrasonic Frequency Detune Alarms [kHz] *)
    rAlarmFreq_HH_Limit             : REAL;     (* Frequency detune High-High trip limit [kHz] *)
    rAlarmFreq_H_Limit              : REAL;     (* Frequency detune High warning limit [kHz] *)
    rAlarmFreq_Deadband             : REAL;     (* Frequency deadband hysteresis [kHz] *)
    bAlarmFreq_HH_Active            : BOOL;     (* Frequency High-High trip active *)
    bAlarmFreq_H_Active             : BOOL;     (* Frequency High warning active *)
    
    (* Transducer Impedance Alarms [Ohm] *)
    rAlarmZ_HH_Limit                : REAL;     (* Impedance High-High trip threshold [Ohm] *)
    rAlarmZ_H_Limit                 : REAL;     (* Impedance High warning threshold [Ohm] *)
    rAlarmZ_L_Limit                 : REAL;     (* Impedance Low warning threshold [Ohm] *)
    rAlarmZ_LL_Limit                : REAL;     (* Impedance Low-Low trip threshold [Ohm] *)
    rAlarmZ_Deadband                : REAL;     (* Impedance deadband hysteresis [Ohm] *)
    bAlarmZ_HH_Active               : BOOL;     (* Impedance High-High active *)
    bAlarmZ_H_Active                : BOOL;     (* Impedance High active *)
    bAlarmZ_L_Active                : BOOL;     (* Impedance Low active *)
    bAlarmZ_LL_Active               : BOOL;     (* Impedance Low-Low active *)
    
    (* Free Air Ball (FAB) Diameter Alarms [um] *)
    rAlarmFAB_HH_Limit              : REAL;     (* FAB diameter too large High-High limit [um] *)
    rAlarmFAB_H_Limit               : REAL;     (* FAB diameter oversize High warning limit [um] *)
    rAlarmFAB_L_Limit               : REAL;     (* FAB diameter undersize Low warning limit [um] *)
    rAlarmFAB_LL_Limit              : REAL;     (* FAB diameter missing/no-ball Low-Low limit [um] *)
    rAlarmFAB_Deadband              : REAL;     (* FAB diameter deadband hysteresis [um] *)
    bAlarmFAB_HH_Active             : BOOL;     (* FAB High-High active *)
    bAlarmFAB_H_Active              : BOOL;     (* FAB High active *)
    bAlarmFAB_L_Active              : BOOL;     (* FAB Low active *)
    bAlarmFAB_LL_Active             : BOOL;     (* FAB Low-Low active *)
    
    (* Thermal Chuck Heating Base Plate Temperature Alarms [deg C] *)
    rAlarmTemp_HH_Limit             : REAL;     (* Chuck temperature High-High trip limit [deg C] *)
    rAlarmTemp_H_Limit              : REAL;     (* Chuck temperature High warning limit [deg C] *)
    rAlarmTemp_L_Limit              : REAL;     (* Chuck temperature Low warning limit [deg C] *)
    rAlarmTemp_LL_Limit             : REAL;     (* Chuck temperature Low-Low trip limit [deg C] *)
    rAlarmTemp_Deadband             : REAL;     (* Chuck temperature deadband hysteresis [deg C] *)
    bAlarmTemp_HH_Active            : BOOL;     (* Chuck Temp High-High active *)
    bAlarmTemp_H_Active             : BOOL;     (* Chuck Temp High active *)
    bAlarmTemp_L_Active             : BOOL;     (* Chuck Temp Low active *)
    bAlarmTemp_LL_Active            : BOOL;     (* Chuck Temp Low-Low active *)
    
    (* Wire Spool Tension Alarms [mN] *)
    rAlarmTension_HH_Limit          : REAL;     (* Wire tension High-High jam trip limit [mN] *)
    rAlarmTension_H_Limit           : REAL;     (* Wire tension High warning limit [mN] *)
    rAlarmTension_L_Limit           : REAL;     (* Wire tension Low warning loose wire [mN] *)
    rAlarmTension_LL_Limit          : REAL;     (* Wire tension Low-Low wire break trip limit [mN] *)
    rAlarmTension_Deadband          : REAL;     (* Wire tension deadband hysteresis [mN] *)
    bAlarmTension_HH_Active         : BOOL;     (* Wire tension High-High active *)
    bAlarmTension_H_Active          : BOOL;     (* Wire tension High active *)
    bAlarmTension_L_Active          : BOOL;     (* Wire tension Low active *)
    bAlarmTension_LL_Active         : BOOL;     (* Wire tension Low-Low active *)
    
    (* Alarm Latching, Escalation & Diagnostic Timers *)
    rAlarmEscalationTimer_ms        : REAL;     (* Unacknowledged warning escalation stopwatch [ms] *)
    bMasterSafetyInterlock          : BOOL;     (* Aggregated emergency interlock status *)
    
    (* ========================================================================= *)
    (* TEMPORARY CALCULATION VARIABLES & ITERATION INDICES                       *)
    (* ========================================================================= *)
    rDeltaT_sec                     : REAL;     (* Discretized task period [s] *)
    rDeltaT_ms                      : REAL;     (* Discretized task period [ms] *)
    rTemp_GradStep                  : REAL;     (* PGD candidate update value *)
    rTemp_SlewDelta                 : REAL;     (* Candidate actuator slew difference *)
    rTemp_Median1                   : REAL;     (* Sorting register 1 for TMR *)
    rTemp_Median2                   : REAL;     (* Sorting register 2 for TMR *)
    rTemp_Median3                   : REAL;     (* Sorting register 3 for TMR *)
    rTemp_ForceErr                  : REAL;     (* Working force error [mN] *)
    rTemp_FreqErr                   : REAL;     (* Working frequency error [kHz] *)
    rTemp_FABErr                    : REAL;     (* Working FAB diameter deviation [um] *)
    rTemp_TempErr                   : REAL;     (* Working thermal error [deg C] *)
    rTemp_TensionErr                : REAL;     (* Working tension deviation [mN] *)
    nIterIndex                      : INT;      (* Optimization iteration loop index *)
    bFirstScanInitialized           : BOOL;     (* Cold-start matrix initialization latch *)
END_VAR
""")

    # -------------------------------------------------------------
    # PHASE 0: COLD-START PARAMETER INITIALIZATION
    # -------------------------------------------------------------
    parts.append("""
(* ==================================================================================================================== *)
(* PHASE 0: DETERMINISTIC COLD-START COEFFICIENT INITIALIZATION & CALIBRATION MATRIX SEEDING                            *)
(* ==================================================================================================================== *)
IF NOT bFirstScanInitialized THEN
    (* Task Cycle Time Discretization *)
    IF tTaskCycleTime = T#0MS THEN
        rDeltaT_sec := 0.00025; (* Default 250 us interrupt task period [s] *)
    ELSE
        rDeltaT_sec := TIME_TO_REAL(tTaskCycleTime) / 1000.0;
    END_IF;
    rDeltaT_ms := rDeltaT_sec * 1000.0;
    
    (* 4x4 State-Space Plant Matrix A (Discretized at 250 us interrupt rate) *)
    rMatA_11 := 0.94250000; (* Piezo mechanical damping decay pole [-] *)
    rMatA_12 := -0.00385000; (* Substrate elastic compliance reaction coupling [um/mN] *)
    rMatA_13 := 0.00012500; (* Piezo dielectric thermal impedance drift [um/Ohm] *)
    rMatA_14 := 0.00542000; (* Ultrasonic scrub micro-slip geometric Z dilation [um/(mm/s)] *)
    
    rMatA_21 := 14.8500000; (* Gold ball elastoplastic strain hardening stiffness [mN/um] *)
    rMatA_22 := 0.88500000; (* Dynamic contact force dissipation damping [-] *)
    rMatA_23 := -0.14250000; (* Acoustic softening effect (Blaha effect yield drop) [mN/Ohm] *)
    rMatA_24 := -0.32000000; (* Dynamic frictional scrubbing shear reaction [mN/(mm/s)] *)
    
    rMatA_31 := 0.00850000; (* Capillary flexure acoustic resonant detuning [Ohm/um] *)
    rMatA_32 := 0.04250000; (* Horn tip mechanical contact clamping load [Ohm/mN] *)
    rMatA_33 := 0.92000000; (* Langevin piezoelectric ceramic resonance decay pole [-] *)
    rMatA_34 := -0.06500000; (* Micro-scrub interface boundary lubrication impedance drop [Ohm/(mm/s)] *)
    
    rMatA_41 := 0.01500000; (* Flexural coupling to lateral scrub velocity [(mm/s)/um] *)
    rMatA_42 := -0.01850000; (* Coulomb normal friction braking deceleration [(mm/s)/mN] *)
    rMatA_43 := -0.02400000; (* Acoustic impedance mismatch reflection velocity loss [(mm/s)/Ohm] *)
    rMatA_44 := 0.76000000; (* High-frequency lateral scrub inertia decay pole [-] *)
    
    (* 4x4 Input Coupling Matrix B *)
    rMatB_11 := 2.45000000; (* Direct inverse piezoelectric d33 expansion [um/V] *)
    rMatB_12 := 0.01500000; (* Transducer back-EMF cross-axis Z dilation [um/V] *)
    rMatB_13 := 0.12800000; (* Voice coil motor flexure mechanical compliance [um/mA] *)
    rMatB_14 := 0.00045000; (* Thermal expansion coefficient of horn bracket [um/%] *)
    
    rMatB_21 := 36.4000000; (* Direct piezo drive normal force authority [mN/V] *)
    rMatB_22 := -0.52000000; (* Ultrasonic acoustic levitation transient force drop [mN/V] *)
    rMatB_23 := 1.95000000; (* Voice coil dynamic force authority [mN/mA] *)
    rMatB_24 := 0.02500000; (* Thermal stage expansion pre-load bias [mN/%] *)
    
    rMatB_31 := 0.01200000; (* Piezo voltage stack dielectric cross-talk [Ohm/V] *)
    rMatB_32 := 0.28500000; (* Ultrasonic drive voltage non-linear PZT loss tangent [Ohm/V] *)
    rMatB_33 := 0.00400000; (* VCM magnetic field eddy current impedance shift [Ohm/mA] *)
    rMatB_34 := 0.01800000; (* Thermal chuck heat dissipation impedance shift [Ohm/%] *)
    
    rMatB_41 := 0.05500000; (* Piezo step scrub velocity shock [(mm/s)/V] *)
    rMatB_42 := 1.84000000; (* Ultrasonic horn tip acoustic scrub velocity authority [(mm/s)/V] *)
    rMatB_43 := 0.02000000; (* VCM coarse tracking velocity coupling [(mm/s)/mA] *)
    rMatB_44 := 0.00800000; (* Thermal boundary layer scrubbing viscosity gain [(mm/s)/%] *)
    
    (* 4x4 Output Matrix C *)
    rMatC_11 := 1.00000000; (* Measured Z capillary displacement direct identity [um/um] *)
    rMatC_22 := 1.00000000; (* Measured normal bonding force direct identity [mN/mN] *)
    rMatC_33 := 1.00000000; (* Measured resonant impedance direct identity [Ohm/Ohm] *)
    rMatC_42 := 0.12500000; (* Acoustic scrub power normal force dissipation component [mW/mN] *)
    rMatC_43 := 1.65000000; (* Acoustic scrub power impedance dissipation component [mW/Ohm] *)
    rMatC_44 := 2.40000000; (* Acoustic scrub power interface scrub velocity component [mW/(mm/s)] *)
    
    (* 4x4 Direct Feedthrough Matrix D *)
    rMatD_42 := 0.35000000; (* Direct RF excitation voltage acoustic power feedthrough [mW/V] *)
    
    (* 4x4 Luenberger Observer Matrix L *)
    rMatL_11 := 0.42000000; (* Z position innovation correction gain [-] *)
    rMatL_12 := -0.00120000; (* Force innovation to Z position cross-correction [um/mN] *)
    rMatL_21 := 1.85000000; (* Z innovation to normal force cross-correction [mN/um] *)
    rMatL_22 := 0.58000000; (* Normal force innovation correction gain [-] *)
    rMatL_33 := 0.48000000; (* Transducer impedance innovation correction gain [-] *)
    rMatL_43 := -0.01500000; (* Impedance innovation to scrub velocity correction [(mm/s)/Ohm] *)
    rMatL_44 := 0.03800000; (* Acoustic power innovation to scrub velocity gain [(mm/s)/mW] *)
    
    (* MPC Quadratic Penalty Matrices (Q, R, P) *)
    rMPC_Q11 := 45.0000000; (* Z position tracking error weight *)
    rMPC_Q12 := -0.5000000; (* Cross-coupling penalty: suppress Z overshoot during impact *)
    rMPC_Q21 := -0.5000000; (* Symmetric cross-coupling penalty *)
    rMPC_Q22 := 8.50000000; (* Dynamic bonding force tracking error weight *)
    rMPC_Q33 := 1.25000000; (* Ultrasonic resonant impedance detune penalty *)
    rMPC_Q44 := 15.0000000; (* Ultrasonic scrubbing interface velocity weight *)
    
    rMPC_R11 := 0.25000000; (* Piezo drive voltage actuation penalty *)
    rMPC_R22 := 0.15000000; (* Ultrasonic generator drive voltage penalty *)
    rMPC_R33 := 0.08000000; (* Voice coil motor drive current penalty *)
    rMPC_R44 := 0.02000000; (* Thermal chuck heating duty penalty *)
    
    rMPC_P11 := 125.000000; (* Terminal Z position tracking penalty *)
    rMPC_P22 := 28.0000000; (* Terminal bonding force tracking penalty *)
    rMPC_P33 := 3.50000000; (* Terminal impedance tracking penalty *)
    rMPC_P44 := 35.0000000; (* Terminal scrub velocity tracking penalty *)
    
    rMPC_AlphaPGD := 0.0185000; (* Projected gradient descent step size learning rate *)
    
    (* Actuator Slew Rate Bounds & Saturation Clamps *)
    rMaxPiezoVoltage := 150.0;     (* Piezo amplifier forward saturation ceiling [V] *)
    rMinPiezoVoltage := -20.0;     (* Piezo amplifier reverse polarization floor [V] *)
    rMaxPiezoSlewRate := 12.5;     (* Maximum permissible piezo slew rate [V/step] *)
    rMaxUltrasonicAmp := 48.0;     (* Ultrasonic generator maximum RMS drive voltage [V] *)
    rMaxUltrasonicSlewRate := 4.0; (* Ultrasonic generator amplitude slew limit [V/step] *)
    rMaxVCMCurrent := 2500.0;      (* Voice coil motor continuous current ceiling [mA] *)
    rMinVCMCurrent := -2500.0;     (* Voice coil motor reverse braking limit [mA] *)
    rMaxVCMSlewRate := 250.0;      (* Voice coil current step slew limit [mA/step] *)
    
    (* 2oo3 TMR Voting Tolerances & Discrepancy Limits *)
    rForce_Tolerance := 15.0;      (* 15.0 mN force discrepancy tolerance between redundant sensors *)
    rZ_Tolerance := 0.45;          (* 0.45 um Z position discrepancy tolerance *)
    rP_Tolerance := 12.0;          (* 12.0 mW RF ultrasonic power discrepancy tolerance *)
    nDiscrepancyTripCycles := 50;  (* 50 interrupt cycles (12.5 ms) persistence triggers sensor fault *)
    
    (* Digital PLL Synthesizer Coefficients (138.0 kHz Nominal Resonance) *)
    rPLL_Kp := 0.085000;           (* PLL proportional tracking gain [kHz/deg] *)
    rPLL_Ki := 0.012500;           (* PLL integral tracking gain [kHz/(deg*ms)] *)
    rPLL_MinFreq := 134.50;        (* PLL minimum series resonance frequency clamp [kHz] *)
    rPLL_MaxFreq := 142.50;        (* PLL maximum parallel resonance frequency clamp [kHz] *)
    
    (* Touchdown Impact Detection & Braking Limits *)
    rTouchdownThresholdForce := 16.0; (* 16.0 mN impact threshold triggers touchdown soft landing *)
    rTouchdownBrakeDecel := 4.5;      (* 4.5 mN/us maximum force rate before cratering protection trips *)
    
    (* ISA-18.2 Process Alarm Limits & Deadbands *)
    rAlarmForce_HH_Limit := 45.0;  (* Normal force tracking error High-High trip limit [mN] *)
    rAlarmForce_H_Limit := 22.5;   (* Normal force tracking error High warning limit [mN] *)
    rAlarmForce_Deadband := 2.5;   (* Force error deadband hysteresis [mN] *)
    
    rAlarmFreq_HH_Limit := 3.50;   (* Ultrasonic frequency detune High-High trip limit [kHz] *)
    rAlarmFreq_H_Limit := 1.80;    (* Ultrasonic frequency detune High warning limit [kHz] *)
    rAlarmFreq_Deadband := 0.20;   (* Frequency detune deadband hysteresis [kHz] *)
    
    rAlarmZ_HH_Limit := 85.0;      (* Resonant impedance High-High trip threshold [Ohm] *)
    rAlarmZ_H_Limit := 65.0;       (* Resonant impedance High warning threshold [Ohm] *)
    rAlarmZ_L_Limit := 18.0;       (* Resonant impedance Low warning threshold [Ohm] *)
    rAlarmZ_LL_Limit := 10.0;      (* Resonant impedance Low-Low trip threshold [Ohm] *)
    rAlarmZ_Deadband := 2.0;       (* Resonant impedance deadband hysteresis [Ohm] *)
    
    rAlarmFAB_HH_Limit := 32.0;    (* FAB diameter oversize High-High trip limit [um] *)
    rAlarmFAB_H_Limit := 28.5;     (* FAB diameter oversize High warning limit [um] *)
    rAlarmFAB_L_Limit := 20.5;     (* FAB diameter undersize Low warning limit [um] *)
    rAlarmFAB_LL_Limit := 16.0;    (* FAB missing/no-ball Low-Low trip limit [um] *)
    rAlarmFAB_Deadband := 0.8;     (* FAB diameter deadband hysteresis [um] *)
    
    rAlarmTemp_HH_Limit := 260.0;  (* Substrate chuck temperature High-High trip limit [deg C] *)
    rAlarmTemp_H_Limit := 245.0;   (* Substrate chuck temperature High warning limit [deg C] *)
    rAlarmTemp_L_Limit := 215.0;   (* Substrate chuck temperature Low warning limit [deg C] *)
    rAlarmTemp_LL_Limit := 195.0;  (* Substrate chuck temperature Low-Low trip limit [deg C] *)
    rAlarmTemp_Deadband := 2.5;    (* Chuck temperature deadband hysteresis [deg C] *)
    
    rAlarmTension_HH_Limit := 180.0; (* Wire feed tension High-High jam trip limit [mN] *)
    rAlarmTension_H_Limit := 140.0;  (* Wire feed tension High warning limit [mN] *)
    rAlarmTension_L_Limit := 40.0;   (* Wire feed tension Low warning loose wire [mN] *)
    rAlarmTension_LL_Limit := 15.0;  (* Wire feed tension Low-Low wire break trip limit [mN] *)
    rAlarmTension_Deadband := 5.0;   (* Wire tension deadband hysteresis [mN] *)
    
    (* Initialize State Variables *)
    rState_x1 := 0.0;
    rState_x2 := 0.0;
    rState_x3 := 35.0; (* 35.0 Ohm nominal horn free air impedance *)
    rState_x4 := 0.0;
    
    nBondingState := 1; (* STATE_DIE_ALIGN_VERIFY *)
    nPreviousState := 1;
    rStateTimer_ms := 0.0;
    rCycleTimer_ms := 0.0;
    diWireCounter := 0;
    bFirstScanInitialized := TRUE;
END_IF;
""")

    # -------------------------------------------------------------
    # PHASE 1: 2oo3 TMR SENSOR VOTING WITH DISCREPANCY TIMERS
    # -------------------------------------------------------------
    parts.append("""
(* ==================================================================================================================== *)
(* PHASE 1: 2oo3 TRIPLE MODULAR REDUNDANCY (TMR) SENSOR VOTING WITH DISCREPANCY TIMERS & BUMPLESS DEGRADATION         *)
(* ==================================================================================================================== *)
(* --- TRIAD 1: DYNAMIC NORMAL BONDING FORCE TRANSDUCERS (F1, F2, F3) [mN] --- *)
rForce_Dev12 := ABS(rForceTransducer_CH1 - rForceTransducer_CH2);
rForce_Dev23 := ABS(rForceTransducer_CH2 - rForceTransducer_CH3);
rForce_Dev13 := ABS(rForceTransducer_CH1 - rForceTransducer_CH3);

(* Discrepancy Timer CH1 vs CH2 *)
IF rForce_Dev12 > rForce_Tolerance THEN
    nForce_DiscrepTimer12 := nForce_DiscrepTimer12 + 1;
    IF nForce_DiscrepTimer12 > nDiscrepancyTripCycles THEN
        IF rForce_Dev13 > rForce_Tolerance AND rForce_Dev23 <= rForce_Tolerance THEN
            bForce_CH1_Fault := TRUE;
        ELSIF rForce_Dev23 > rForce_Tolerance AND rForce_Dev13 <= rForce_Tolerance THEN
            bForce_CH2_Fault := TRUE;
        END_IF;
    END_IF;
ELSE
    IF nForce_DiscrepTimer12 > 0 THEN
        nForce_DiscrepTimer12 := nForce_DiscrepTimer12 - 1;
    END_IF;
END_IF;

(* Discrepancy Timer CH2 vs CH3 *)
IF rForce_Dev23 > rForce_Tolerance THEN
    nForce_DiscrepTimer23 := nForce_DiscrepTimer23 + 1;
    IF nForce_DiscrepTimer23 > nDiscrepancyTripCycles THEN
        IF rForce_Dev12 > rForce_Tolerance AND rForce_Dev13 <= rForce_Tolerance THEN
            bForce_CH2_Fault := TRUE;
        ELSIF rForce_Dev13 > rForce_Tolerance AND rForce_Dev12 <= rForce_Tolerance THEN
            bForce_CH3_Fault := TRUE;
        END_IF;
    END_IF;
ELSE
    IF nForce_DiscrepTimer23 > 0 THEN
        nForce_DiscrepTimer23 := nForce_DiscrepTimer23 - 1;
    END_IF;
END_IF;

(* Discrepancy Timer CH1 vs CH3 *)
IF rForce_Dev13 > rForce_Tolerance THEN
    nForce_DiscrepTimer13 := nForce_DiscrepTimer13 + 1;
    IF nForce_DiscrepTimer13 > nDiscrepancyTripCycles THEN
        IF rForce_Dev12 > rForce_Tolerance AND rForce_Dev23 <= rForce_Tolerance THEN
            bForce_CH1_Fault := TRUE;
        ELSIF rForce_Dev23 > rForce_Tolerance AND rForce_Dev12 <= rForce_Tolerance THEN
            bForce_CH3_Fault := TRUE;
        END_IF;
    END_IF;
ELSE
    IF nForce_DiscrepTimer13 > 0 THEN
        nForce_DiscrepTimer13 := nForce_DiscrepTimer13 - 1;
    END_IF;
END_IF;

(* Evaluate Active TMR Voting Mode for Normal Force *)
IF NOT bForce_CH1_Fault AND NOT bForce_CH2_Fault AND NOT bForce_CH3_Fault THEN
    nForce_TMRMode := 3; (* Triplex Mode: Robust Median Voting *)
    IF (rForceTransducer_CH1 >= rForceTransducer_CH2 AND rForceTransducer_CH1 <= rForceTransducer_CH3) OR
       (rForceTransducer_CH1 <= rForceTransducer_CH2 AND rForceTransducer_CH1 >= rForceTransducer_CH3) THEN
        rVotedBondForce := rForceTransducer_CH1;
    ELSIF (rForceTransducer_CH2 >= rForceTransducer_CH1 AND rForceTransducer_CH2 <= rForceTransducer_CH3) OR
          (rForceTransducer_CH2 <= rForceTransducer_CH1 AND rForceTransducer_CH2 >= rForceTransducer_CH3) THEN
        rVotedBondForce := rForceTransducer_CH2;
    ELSE
        rVotedBondForce := rForceTransducer_CH3;
    END_IF;
ELSIF bForce_CH1_Fault AND NOT bForce_CH2_Fault AND NOT bForce_CH3_Fault THEN
    nForce_TMRMode := 2; (* Duplex Mode: Average CH2 & CH3 *)
    IF rForce_Dev23 <= (rForce_Tolerance * 1.5) THEN
        rVotedBondForce := (rForceTransducer_CH2 + rForceTransducer_CH3) * 0.5;
    ELSE
        rVotedBondForce := rForceTransducer_CH2;
        bForce_CH3_Fault := TRUE; (* Escalate on unresolvable duplex discrepancy *)
    END_IF;
ELSIF NOT bForce_CH1_Fault AND bForce_CH2_Fault AND NOT bForce_CH3_Fault THEN
    nForce_TMRMode := 2; (* Duplex Mode: Average CH1 & CH3 *)
    IF rForce_Dev13 <= (rForce_Tolerance * 1.5) THEN
        rVotedBondForce := (rForceTransducer_CH1 + rForceTransducer_CH3) * 0.5;
    ELSE
        rVotedBondForce := rForceTransducer_CH1;
        bForce_CH3_Fault := TRUE;
    END_IF;
ELSIF NOT bForce_CH1_Fault AND NOT bForce_CH2_Fault AND bForce_CH3_Fault THEN
    nForce_TMRMode := 2; (* Duplex Mode: Average CH1 & CH2 *)
    IF rForce_Dev12 <= (rForce_Tolerance * 1.5) THEN
        rVotedBondForce := (rForceTransducer_CH1 + rForceTransducer_CH2) * 0.5;
    ELSE
        rVotedBondForce := rForceTransducer_CH1;
        bForce_CH2_Fault := TRUE;
    END_IF;
ELSIF NOT bForce_CH1_Fault AND bForce_CH2_Fault AND bForce_CH3_Fault THEN
    nForce_TMRMode := 1; (* Simplex Mode: CH1 Sole Survivor *)
    rVotedBondForce := rForceTransducer_CH1;
ELSIF bForce_CH1_Fault AND NOT bForce_CH2_Fault AND bForce_CH3_Fault THEN
    nForce_TMRMode := 1; (* Simplex Mode: CH2 Sole Survivor *)
    rVotedBondForce := rForceTransducer_CH2;
ELSIF bForce_CH1_Fault AND bForce_CH2_Fault AND NOT bForce_CH3_Fault THEN
    nForce_TMRMode := 1; (* Simplex Mode: CH3 Sole Survivor *)
    rVotedBondForce := rForceTransducer_CH3;
ELSE
    nForce_TMRMode := 0; (* All Channels Faulted: Trigger Emergency Trip *)
    rVotedBondForce := 0.0;
    bMasterSafetyInterlock := TRUE;
END_IF;

(* --- TRIAD 2: Z-AXIS DISPLACEMENT LASER VIBROMETERS / CAP GAUGES (Z1, Z2, Z3) [um] --- *)
rZ_Dev12 := ABS(rLaserVibrometerZ_CH1 - rLaserVibrometerZ_CH2);
rZ_Dev23 := ABS(rLaserVibrometerZ_CH2 - rLaserVibrometerZ_CH3);
rZ_Dev13 := ABS(rLaserVibrometerZ_CH1 - rLaserVibrometerZ_CH3);

(* Discrepancy Timer Z CH1 vs CH2 *)
IF rZ_Dev12 > rZ_Tolerance THEN
    nZ_DiscrepTimer12 := nZ_DiscrepTimer12 + 1;
    IF nZ_DiscrepTimer12 > nDiscrepancyTripCycles THEN
        IF rZ_Dev13 > rZ_Tolerance AND rZ_Dev23 <= rZ_Tolerance THEN
            bZ_CH1_Fault := TRUE;
        ELSIF rZ_Dev23 > rZ_Tolerance AND rZ_Dev13 <= rZ_Tolerance THEN
            bZ_CH2_Fault := TRUE;
        END_IF;
    END_IF;
ELSE
    IF nZ_DiscrepTimer12 > 0 THEN
        nZ_DiscrepTimer12 := nZ_DiscrepTimer12 - 1;
    END_IF;
END_IF;

(* Discrepancy Timer Z CH2 vs CH3 *)
IF rZ_Dev23 > rZ_Tolerance THEN
    nZ_DiscrepTimer23 := nZ_DiscrepTimer23 + 1;
    IF nZ_DiscrepTimer23 > nDiscrepancyTripCycles THEN
        IF rZ_Dev12 > rZ_Tolerance AND rZ_Dev13 <= rZ_Tolerance THEN
            bZ_CH2_Fault := TRUE;
        ELSIF rZ_Dev13 > rZ_Tolerance AND rZ_Dev12 <= rZ_Tolerance THEN
            bZ_CH3_Fault := TRUE;
        END_IF;
    END_IF;
ELSE
    IF nZ_DiscrepTimer23 > 0 THEN
        nZ_DiscrepTimer23 := nZ_DiscrepTimer23 - 1;
    END_IF;
END_IF;

(* Discrepancy Timer Z CH1 vs CH3 *)
IF rZ_Dev13 > rZ_Tolerance THEN
    nZ_DiscrepTimer13 := nZ_DiscrepTimer13 + 1;
    IF nZ_DiscrepTimer13 > nDiscrepancyTripCycles THEN
        IF rZ_Dev12 > rZ_Tolerance AND rZ_Dev23 <= rZ_Tolerance THEN
            bZ_CH1_Fault := TRUE;
        ELSIF rZ_Dev23 > rZ_Tolerance AND rZ_Dev12 <= rZ_Tolerance THEN
            bZ_CH3_Fault := TRUE;
        END_IF;
    END_IF;
ELSE
    IF nZ_DiscrepTimer13 > 0 THEN
        nZ_DiscrepTimer13 := nZ_DiscrepTimer13 - 1;
    END_IF;
END_IF;

(* Evaluate Active TMR Voting Mode for Z-Axis Displacement *)
IF NOT bZ_CH1_Fault AND NOT bZ_CH2_Fault AND NOT bZ_CH3_Fault THEN
    nZ_TMRMode := 3; (* Triplex Mode: Median Voting *)
    IF (rLaserVibrometerZ_CH1 >= rLaserVibrometerZ_CH2 AND rLaserVibrometerZ_CH1 <= rLaserVibrometerZ_CH3) OR
       (rLaserVibrometerZ_CH1 <= rLaserVibrometerZ_CH2 AND rLaserVibrometerZ_CH1 >= rLaserVibrometerZ_CH3) THEN
        rVotedZPosition := rLaserVibrometerZ_CH1;
    ELSIF (rLaserVibrometerZ_CH2 >= rLaserVibrometerZ_CH1 AND rLaserVibrometerZ_CH2 <= rLaserVibrometerZ_CH3) OR
          (rLaserVibrometerZ_CH2 <= rLaserVibrometerZ_CH1 AND rLaserVibrometerZ_CH2 >= rLaserVibrometerZ_CH3) THEN
        rVotedZPosition := rLaserVibrometerZ_CH2;
    ELSE
        rVotedZPosition := rLaserVibrometerZ_CH3;
    END_IF;
ELSIF bZ_CH1_Fault AND NOT bZ_CH2_Fault AND NOT bZ_CH3_Fault THEN
    nZ_TMRMode := 2; (* Duplex Mode: Average CH2 & CH3 *)
    IF rZ_Dev23 <= (rZ_Tolerance * 1.5) THEN
        rVotedZPosition := (rLaserVibrometerZ_CH2 + rLaserVibrometerZ_CH3) * 0.5;
    ELSE
        rVotedZPosition := rLaserVibrometerZ_CH2;
        bZ_CH3_Fault := TRUE;
    END_IF;
ELSIF NOT bZ_CH1_Fault AND bZ_CH2_Fault AND NOT bZ_CH3_Fault THEN
    nZ_TMRMode := 2; (* Duplex Mode: Average CH1 & CH3 *)
    IF rZ_Dev13 <= (rZ_Tolerance * 1.5) THEN
        rVotedZPosition := (rLaserVibrometerZ_CH1 + rLaserVibrometerZ_CH3) * 0.5;
    ELSE
        rVotedZPosition := rLaserVibrometerZ_CH1;
        bZ_CH3_Fault := TRUE;
    END_IF;
ELSIF NOT bZ_CH1_Fault AND NOT bZ_CH2_Fault AND bZ_CH3_Fault THEN
    nZ_TMRMode := 2; (* Duplex Mode: Average CH1 & CH2 *)
    IF rZ_Dev12 <= (rZ_Tolerance * 1.5) THEN
        rVotedZPosition := (rLaserVibrometerZ_CH1 + rLaserVibrometerZ_CH2) * 0.5;
    ELSE
        rVotedZPosition := rLaserVibrometerZ_CH1;
        bZ_CH2_Fault := TRUE;
    END_IF;
ELSIF NOT bZ_CH1_Fault AND bZ_CH2_Fault AND bZ_CH3_Fault THEN
    nZ_TMRMode := 1; (* Simplex Mode: CH1 Sole Survivor *)
    rVotedZPosition := rLaserVibrometerZ_CH1;
ELSIF bZ_CH1_Fault AND NOT bZ_CH2_Fault AND bZ_CH3_Fault THEN
    nZ_TMRMode := 1; (* Simplex Mode: CH2 Sole Survivor *)
    rVotedZPosition := rLaserVibrometerZ_CH2;
ELSIF bZ_CH1_Fault AND bZ_CH2_Fault AND NOT bZ_CH3_Fault THEN
    nZ_TMRMode := 1; (* Simplex Mode: CH3 Sole Survivor *)
    rVotedZPosition := rLaserVibrometerZ_CH3;
ELSE
    nZ_TMRMode := 0; (* All Z Sensors Faulted: Emergency Trip *)
    rVotedZPosition := 0.0;
    bMasterSafetyInterlock := TRUE;
END_IF;

(* --- TRIAD 3: ULTRASONIC TRANSDUCER RF ACOUSTIC POWER SENSORS (P1, P2, P3) [mW] --- *)
rP_Dev12 := ABS(rTransducerRFPower_CH1 - rTransducerRFPower_CH2);
rP_Dev23 := ABS(rTransducerRFPower_CH2 - rTransducerRFPower_CH3);
rP_Dev13 := ABS(rTransducerRFPower_CH1 - rTransducerRFPower_CH3);

(* Discrepancy Timer RF Power CH1 vs CH2 *)
IF rP_Dev12 > rP_Tolerance THEN
    nP_DiscrepTimer12 := nP_DiscrepTimer12 + 1;
    IF nP_DiscrepTimer12 > nDiscrepancyTripCycles THEN
        IF rP_Dev13 > rP_Tolerance AND rP_Dev23 <= rP_Tolerance THEN
            bP_CH1_Fault := TRUE;
        ELSIF rP_Dev23 > rP_Tolerance AND rP_Dev13 <= rP_Tolerance THEN
            bP_CH2_Fault := TRUE;
        END_IF;
    END_IF;
ELSE
    IF nP_DiscrepTimer12 > 0 THEN
        nP_DiscrepTimer12 := nP_DiscrepTimer12 - 1;
    END_IF;
END_IF;

(* Discrepancy Timer RF Power CH2 vs CH3 *)
IF rP_Dev23 > rP_Tolerance THEN
    nP_DiscrepTimer23 := nP_DiscrepTimer23 + 1;
    IF nP_DiscrepTimer23 > nDiscrepancyTripCycles THEN
        IF rP_Dev12 > rP_Tolerance AND rP_Dev13 <= rP_Tolerance THEN
            bP_CH2_Fault := TRUE;
        ELSIF rP_Dev13 > rP_Tolerance AND rP_Dev12 <= rP_Tolerance THEN
            bP_CH3_Fault := TRUE;
        END_IF;
    END_IF;
ELSE
    IF nP_DiscrepTimer23 > 0 THEN
        nP_DiscrepTimer23 := nP_DiscrepTimer23 - 1;
    END_IF;
END_IF;

(* Discrepancy Timer RF Power CH1 vs CH3 *)
IF rP_Dev13 > rP_Tolerance THEN
    nP_DiscrepTimer13 := nP_DiscrepTimer13 + 1;
    IF nP_DiscrepTimer13 > nDiscrepancyTripCycles THEN
        IF rP_Dev12 > rP_Tolerance AND rP_Dev23 <= rP_Tolerance THEN
            bP_CH1_Fault := TRUE;
        ELSIF rP_Dev23 > rP_Tolerance AND rP_Dev12 <= rP_Tolerance THEN
            bP_CH3_Fault := TRUE;
        END_IF;
    END_IF;
ELSE
    IF nP_DiscrepTimer13 > 0 THEN
        nP_DiscrepTimer13 := nP_DiscrepTimer13 - 1;
    END_IF;
END_IF;

(* Evaluate Active TMR Voting Mode for RF Acoustic Power *)
IF NOT bP_CH1_Fault AND NOT bP_CH2_Fault AND NOT bP_CH3_Fault THEN
    nP_TMRMode := 3; (* Triplex Mode: Median Voting *)
    IF (rTransducerRFPower_CH1 >= rTransducerRFPower_CH2 AND rTransducerRFPower_CH1 <= rTransducerRFPower_CH3) OR
       (rTransducerRFPower_CH1 <= rTransducerRFPower_CH2 AND rTransducerRFPower_CH1 >= rTransducerRFPower_CH3) THEN
        rVotedTransducerPower := rTransducerRFPower_CH1;
    ELSIF (rTransducerRFPower_CH2 >= rTransducerRFPower_CH1 AND rTransducerRFPower_CH2 <= rTransducerRFPower_CH3) OR
          (rTransducerRFPower_CH2 <= rTransducerRFPower_CH1 AND rTransducerRFPower_CH2 >= rTransducerRFPower_CH3) THEN
        rVotedTransducerPower := rTransducerRFPower_CH2;
    ELSE
        rVotedTransducerPower := rTransducerRFPower_CH3;
    END_IF;
ELSIF bP_CH1_Fault AND NOT bP_CH2_Fault AND NOT bP_CH3_Fault THEN
    nP_TMRMode := 2; (* Duplex Mode: Average CH2 & CH3 *)
    IF rP_Dev23 <= (rP_Tolerance * 1.5) THEN
        rVotedTransducerPower := (rTransducerRFPower_CH2 + rTransducerRFPower_CH3) * 0.5;
    ELSE
        rVotedTransducerPower := rTransducerRFPower_CH2;
        bP_CH3_Fault := TRUE;
    END_IF;
ELSIF NOT bP_CH1_Fault AND bP_CH2_Fault AND NOT bP_CH3_Fault THEN
    nP_TMRMode := 2; (* Duplex Mode: Average CH1 & CH3 *)
    IF rP_Dev13 <= (rP_Tolerance * 1.5) THEN
        rVotedTransducerPower := (rTransducerRFPower_CH1 + rTransducerRFPower_CH3) * 0.5;
    ELSE
        rVotedTransducerPower := rTransducerRFPower_CH1;
        bP_CH3_Fault := TRUE;
    END_IF;
ELSIF NOT bP_CH1_Fault AND NOT bP_CH2_Fault AND bP_CH3_Fault THEN
    nP_TMRMode := 2; (* Duplex Mode: Average CH1 & CH2 *)
    IF rP_Dev12 <= (rP_Tolerance * 1.5) THEN
        rVotedTransducerPower := (rTransducerRFPower_CH1 + rTransducerRFPower_CH2) * 0.5;
    ELSE
        rVotedTransducerPower := rTransducerRFPower_CH1;
        bP_CH2_Fault := TRUE;
    END_IF;
ELSIF NOT bP_CH1_Fault AND bP_CH2_Fault AND bP_CH3_Fault THEN
    nP_TMRMode := 1; (* Simplex Mode: CH1 Sole Survivor *)
    rVotedTransducerPower := rTransducerRFPower_CH1;
ELSIF bP_CH1_Fault AND NOT bP_CH2_Fault AND bP_CH3_Fault THEN
    nP_TMRMode := 1; (* Simplex Mode: CH2 Sole Survivor *)
    rVotedTransducerPower := rTransducerRFPower_CH2;
ELSIF bP_CH1_Fault AND bP_CH2_Fault AND NOT bP_CH3_Fault THEN
    nP_TMRMode := 1; (* Simplex Mode: CH3 Sole Survivor *)
    rVotedTransducerPower := rTransducerRFPower_CH3;
ELSE
    nP_TMRMode := 0; (* All Power Sensors Faulted: Emergency Trip *)
    rVotedTransducerPower := 0.0;
    bMasterSafetyInterlock := TRUE;
END_IF;
""")

    # -------------------------------------------------------------
    # PHASE 2: FIRST-PRINCIPLES CYBER-PHYSICAL STATE-SPACE ESTIMATION
    # -------------------------------------------------------------
    parts.append("""
(* ==================================================================================================================== *)
(* PHASE 2: FIRST-PRINCIPLES CYBER-PHYSICAL 4x4 DISCRETE STATE-SPACE MODEL & LUENBERGER OBSERVER                       *)
(* ==================================================================================================================== *)
(* State Vector:                                                                                                        *)
(*   x1: Direct Z-axis piezo displacement [um]                                                                          *)
(*   x2: Dynamic contact normal bonding force [mN]                                                                      *)
(*   x3: Ultrasonic horn electromechanical resonant impedance [Ohm]                                                     *)
(*   x4: Lateral micro-scrub tip relative velocity [mm/s]                                                               *)
(* Actuator Input Vector:                                                                                               *)
(*   u1: Piezo drive amplifier voltage [V]                                                                              *)
(*   u2: Ultrasonic generator RF drive voltage amplitude [V]                                                            *)
(*   u3: Voice coil motor dynamic current [mA]                                                                          *)
(*   u4: Substrate thermal chuck heater duty cycle [%]                                                                  *)

(* 1. Compute Forward Model Estimated Measurement Outputs: y_est = C * x + D * u *)
rEstOutput_y1 := rMatC_11 * rState_x1;
rEstOutput_y2 := rMatC_22 * rState_x2;
rEstOutput_y3 := rMatC_33 * rState_x3;
rEstOutput_y4 := (rMatC_42 * rState_x2) + (rMatC_43 * rState_x3) + (rMatC_44 * rState_x4) + (rMatD_42 * rPrevUltrasonicCmd);

(* 2. Compute Observer Innovation Residuals: e_innov = y_voted - y_est *)
rInnov_e1 := rVotedZPosition - rEstOutput_y1;
rInnov_e2 := rVotedBondForce - rEstOutput_y2;
rInnov_e3 := rResonantImpedance - rEstOutput_y3;
rInnov_e4 := rVotedTransducerPower - rEstOutput_y4;

(* 3. Explicit 4x4 State Propagation: x[k+1] = A * x[k] + B * u[k] + L * e_innov[k] *)
rStateNext_x1 := (rMatA_11 * rState_x1) + (rMatA_12 * rState_x2) + (rMatA_13 * rState_x3) + (rMatA_14 * rState_x4)
               + (rMatB_11 * rPrevPiezoCmd) + (rMatB_12 * rPrevUltrasonicCmd) + (rMatB_13 * rPrevVCMCmd) + (rMatB_14 * rPrevHeaterCmd)
               + (rMatL_11 * rInnov_e1) + (rMatL_12 * rInnov_e2);

rStateNext_x2 := (rMatA_21 * rState_x1) + (rMatA_22 * rState_x2) + (rMatA_23 * rState_x3) + (rMatA_24 * rState_x4)
               + (rMatB_21 * rPrevPiezoCmd) + (rMatB_22 * rPrevUltrasonicCmd) + (rMatB_23 * rPrevVCMCmd) + (rMatB_24 * rPrevHeaterCmd)
               + (rMatL_21 * rInnov_e1) + (rMatL_22 * rInnov_e2);

rStateNext_x3 := (rMatA_31 * rState_x1) + (rMatA_32 * rState_x2) + (rMatA_33 * rState_x3) + (rMatA_34 * rState_x4)
               + (rMatB_31 * rPrevPiezoCmd) + (rMatB_32 * rPrevUltrasonicCmd) + (rMatB_33 * rPrevVCMCmd) + (rMatB_34 * rPrevHeaterCmd)
               + (rMatL_33 * rInnov_e3);

rStateNext_x4 := (rMatA_41 * rState_x1) + (rMatA_42 * rState_x2) + (rMatA_43 * rState_x3) + (rMatA_44 * rState_x4)
               + (rMatB_41 * rPrevPiezoCmd) + (rMatB_42 * rPrevUltrasonicCmd) + (rMatB_43 * rPrevVCMCmd) + (rMatB_44 * rPrevHeaterCmd)
               + (rMatL_43 * rInnov_e3) + (rMatL_44 * rInnov_e4);

(* Update State Integrators *)
rState_x1 := rStateNext_x1;
rState_x2 := rStateNext_x2;
rState_x3 := rStateNext_x3;
rState_x4 := rStateNext_x4;

(* Clamp Physical State Constraints *)
IF rState_x2 < 0.0 THEN
    rState_x2 := 0.0; (* Normal force cannot be negative during non-contact flight *)
END_IF;
IF rState_x3 < 5.0 THEN
    rState_x3 := 5.0; (* Minimum horn ceramic electrical series resistance clamp [Ohm] *)
END_IF;

(* Expose Cyber-Physical State Estimates *)
rResonantImpedance := rState_x3;
rScrubVelocity := rState_x4;
""")

    # -------------------------------------------------------------
    # PHASE 3: ULTRASONIC TRANSDUCER PLL & ADMITTANCE TRACKING (138 kHz)
    # -------------------------------------------------------------
    parts.append("""
(* ==================================================================================================================== *)
(* PHASE 3: HIGH-SPEED ULTRASONIC TRANSDUCER PHASE LOCKED LOOP (PLL) & ADMITTANCE CIRCLE TRACKING                      *)
(* ==================================================================================================================== *)
(* Digital Phase Error Demodulation *)
rPLL_PhaseError := rTransducerPhaseAngle_PV; (* Phase angle difference Delta_phi = phi_V - phi_I [deg] *)

(* Discrete PI Frequency Tracking Integrator *)
rPLL_Integral := rPLL_Integral + (rPLL_Ki * rPLL_PhaseError * rDeltaT_ms);

(* Anti-Windup Clamping on Integrator *)
IF rPLL_Integral > (rPLL_MaxFreq - rTargetResonanceFreq) THEN
    rPLL_Integral := rPLL_MaxFreq - rTargetResonanceFreq;
ELSIF rPLL_Integral < (rPLL_MinFreq - rTargetResonanceFreq) THEN
    rPLL_Integral := rPLL_MinFreq - rTargetResonanceFreq;
END_IF;

(* Compute Dynamic Resonance Output Frequency *)
rUltrasonicFreq_Cmd := rTargetResonanceFreq + (rPLL_Kp * rPLL_PhaseError) + rPLL_Integral;

(* Saturated Frequency Clamping *)
IF rUltrasonicFreq_Cmd > rPLL_MaxFreq THEN
    rUltrasonicFreq_Cmd := rPLL_MaxFreq;
ELSIF rUltrasonicFreq_Cmd < rPLL_MinFreq THEN
    rUltrasonicFreq_Cmd := rPLL_MinFreq;
END_IF;

(* Electrical Admittance Vector Components: Y = 1 / Z = G + jB *)
IF rResonantImpedance > 1.0 THEN
    (* Conductance G [mS] and Susceptance B [mS] *)
    rTransducerImpedancePhase := rPLL_PhaseError * 0.01745329; (* Convert to radians *)
    rTransducerAdmittance_G := (1000.0 / rResonantImpedance) * COS(rTransducerImpedancePhase);
    rTransducerSusceptance_B := -(1000.0 / rResonantImpedance) * SIN(rTransducerImpedancePhase);
ELSE
    rTransducerAdmittance_G := 1000.0;
    rTransducerSusceptance_B := 0.0;
END_IF;

(* Acoustic Scrub Power Dissipation: P_us = V_rms * I_rms * cos(Delta_phi) = I_rms^2 * R_eff [mW] *)
IF rUltrasonicAmplitude_Cmd > 0.1 AND rResonantImpedance > 1.0 THEN
    rAcousticEnergyAccumulator := rAcousticEnergyAccumulator + (rVotedTransducerPower * rDeltaT_sec);
    (* Intermetallic Compound (IMC) Formation Index Progress [%] *)
    IF rTargetBondForce_Ball > 1.0 THEN
        rIMCFormationIndex := (rAcousticEnergyAccumulator / 1.250) * 100.0; (* 1.250 mJ nominal saturation energy *)
        IF rIMCFormationIndex > 100.0 THEN
            rIMCFormationIndex := 100.0;
        END_IF;
    END_IF;
ELSE
    IF nBondingState = 1 OR nBondingState = 13 THEN
        rAcousticEnergyAccumulator := 0.0;
        rIMCFormationIndex := 0.0;
    END_IF;
END_IF;
""")

    # -------------------------------------------------------------
    # PHASE 4: RECEDING-HORIZON MPC OPTIMIZATION WITH PGD & SLEW LIMITS
    # -------------------------------------------------------------
    parts.append("""
(* ==================================================================================================================== *)
(* PHASE 4: RECEDING-HORIZON MODEL PREDICTIVE CONTROL (MPC) WITH MULTI-PASS PROJECTED GRADIENT DESCENT                  *)
(* ==================================================================================================================== *)
(* Horizon N = 5 Unrolled Receding Horizon Trajectory Optimization with 3 Iterative Gradient Descent Passes             *)

FOR nIterIndex := 1 TO 3 DO
    (* Step 1: Forward State Trajectory Propagation from Current Estimated State x[k] *)
    rPred_x1_k0 := rState_x1;
    rPred_x2_k0 := rState_x2;
    rPred_x3_k0 := rState_x3;
    rPred_x4_k0 := rState_x4;

    (* Forward Propagation Step k=0 -> k=1 *)
    rPred_x1_k1 := (rMatA_11 * rPred_x1_k0) + (rMatA_12 * rPred_x2_k0) + (rMatA_13 * rPred_x3_k0) + (rMatA_14 * rPred_x4_k0)
                 + (rMatB_11 * rCtrl_u1_k0) + (rMatB_12 * rCtrl_u2_k0) + (rMatB_13 * rCtrl_u3_k0) + (rMatB_14 * rCtrl_u4_k0);
    rPred_x2_k1 := (rMatA_21 * rPred_x1_k0) + (rMatA_22 * rPred_x2_k0) + (rMatA_23 * rPred_x3_k0) + (rMatA_24 * rPred_x4_k0)
                 + (rMatB_21 * rCtrl_u1_k0) + (rMatB_22 * rCtrl_u2_k0) + (rMatB_23 * rCtrl_u3_k0) + (rMatB_24 * rCtrl_u4_k0);
    rPred_x3_k1 := (rMatA_31 * rPred_x1_k0) + (rMatA_32 * rPred_x2_k0) + (rMatA_33 * rPred_x3_k0) + (rMatA_34 * rPred_x4_k0)
                 + (rMatB_31 * rCtrl_u1_k0) + (rMatB_32 * rCtrl_u2_k0) + (rMatB_33 * rCtrl_u3_k0) + (rMatB_34 * rCtrl_u4_k0);
    rPred_x4_k1 := (rMatA_41 * rPred_x1_k0) + (rMatA_42 * rPred_x2_k0) + (rMatA_43 * rPred_x3_k0) + (rMatA_44 * rPred_x4_k0)
                 + (rMatB_41 * rCtrl_u1_k0) + (rMatB_42 * rCtrl_u2_k0) + (rMatB_43 * rCtrl_u3_k0) + (rMatB_44 * rCtrl_u4_k0);

    (* Forward Propagation Step k=1 -> k=2 *)
    rPred_x1_k2 := (rMatA_11 * rPred_x1_k1) + (rMatA_12 * rPred_x2_k1) + (rMatA_13 * rPred_x3_k1) + (rMatA_14 * rPred_x4_k1)
                 + (rMatB_11 * rCtrl_u1_k1) + (rMatB_12 * rCtrl_u2_k1) + (rMatB_13 * rCtrl_u3_k1) + (rMatB_14 * rCtrl_u4_k1);
    rPred_x2_k2 := (rMatA_21 * rPred_x1_k1) + (rMatA_22 * rPred_x2_k1) + (rMatA_23 * rPred_x3_k1) + (rMatA_24 * rPred_x4_k1)
                 + (rMatB_21 * rCtrl_u1_k1) + (rMatB_22 * rCtrl_u2_k1) + (rMatB_23 * rCtrl_u3_k1) + (rMatB_24 * rCtrl_u4_k1);
    rPred_x3_k2 := (rMatA_31 * rPred_x1_k1) + (rMatA_32 * rPred_x2_k1) + (rMatA_33 * rPred_x3_k1) + (rMatA_34 * rPred_x4_k1)
                 + (rMatB_31 * rCtrl_u1_k1) + (rMatB_32 * rCtrl_u2_k1) + (rMatB_33 * rCtrl_u3_k1) + (rMatB_34 * rCtrl_u4_k1);
    rPred_x4_k2 := (rMatA_41 * rPred_x1_k1) + (rMatA_42 * rPred_x2_k1) + (rMatA_43 * rPred_x3_k1) + (rMatA_44 * rPred_x4_k1)
                 + (rMatB_41 * rCtrl_u1_k1) + (rMatB_42 * rCtrl_u2_k1) + (rMatB_43 * rCtrl_u3_k1) + (rMatB_44 * rCtrl_u4_k1);

    (* Forward Propagation Step k=2 -> k=3 *)
    rPred_x1_k3 := (rMatA_11 * rPred_x1_k2) + (rMatA_12 * rPred_x2_k2) + (rMatA_13 * rPred_x3_k2) + (rMatA_14 * rPred_x4_k2)
                 + (rMatB_11 * rCtrl_u1_k2) + (rMatB_12 * rCtrl_u2_k2) + (rMatB_13 * rCtrl_u3_k2) + (rMatB_14 * rCtrl_u4_k2);
    rPred_x2_k3 := (rMatA_21 * rPred_x1_k2) + (rMatA_22 * rPred_x2_k2) + (rMatA_23 * rPred_x3_k2) + (rMatA_24 * rPred_x4_k2)
                 + (rMatB_21 * rCtrl_u1_k2) + (rMatB_22 * rCtrl_u2_k2) + (rMatB_23 * rCtrl_u3_k2) + (rMatB_24 * rCtrl_u4_k2);
    rPred_x3_k3 := (rMatA_31 * rPred_x1_k2) + (rMatA_32 * rPred_x2_k2) + (rMatA_33 * rPred_x3_k2) + (rMatA_34 * rPred_x4_k2)
                 + (rMatB_31 * rCtrl_u1_k2) + (rMatB_32 * rCtrl_u2_k2) + (rMatB_33 * rCtrl_u3_k2) + (rMatB_34 * rCtrl_u4_k2);
    rPred_x4_k3 := (rMatA_41 * rPred_x1_k2) + (rMatA_42 * rPred_x2_k2) + (rMatA_43 * rPred_x3_k2) + (rMatA_44 * rPred_x4_k2)
                 + (rMatB_41 * rCtrl_u1_k2) + (rMatB_42 * rCtrl_u2_k2) + (rMatB_43 * rCtrl_u3_k2) + (rMatB_44 * rCtrl_u4_k2);

    (* Forward Propagation Step k=3 -> k=4 *)
    rPred_x1_k4 := (rMatA_11 * rPred_x1_k3) + (rMatA_12 * rPred_x2_k3) + (rMatA_13 * rPred_x3_k3) + (rMatA_14 * rPred_x4_k3)
                 + (rMatB_11 * rCtrl_u1_k3) + (rMatB_12 * rCtrl_u2_k3) + (rMatB_13 * rCtrl_u3_k3) + (rMatB_14 * rCtrl_u4_k3);
    rPred_x2_k4 := (rMatA_21 * rPred_x1_k3) + (rMatA_22 * rPred_x2_k3) + (rMatA_23 * rPred_x3_k3) + (rMatA_24 * rPred_x4_k3)
                 + (rMatB_21 * rCtrl_u1_k3) + (rMatB_22 * rCtrl_u2_k3) + (rMatB_23 * rCtrl_u3_k3) + (rMatB_24 * rCtrl_u4_k3);
    rPred_x3_k4 := (rMatA_31 * rPred_x1_k3) + (rMatA_32 * rPred_x2_k3) + (rMatA_33 * rPred_x3_k3) + (rMatA_34 * rPred_x4_k3)
                 + (rMatB_31 * rCtrl_u1_k3) + (rMatB_32 * rCtrl_u2_k3) + (rMatB_33 * rCtrl_u3_k3) + (rMatB_34 * rCtrl_u4_k3);
    rPred_x4_k4 := (rMatA_41 * rPred_x1_k3) + (rMatA_42 * rPred_x2_k3) + (rMatA_43 * rPred_x3_k3) + (rMatA_44 * rPred_x4_k3)
                 + (rMatB_41 * rCtrl_u1_k3) + (rMatB_42 * rCtrl_u2_k3) + (rMatB_43 * rCtrl_u3_k3) + (rMatB_44 * rCtrl_u4_k3);

    (* Forward Propagation Step k=4 -> k=5 (Terminal Horizon State) *)
    rPred_x1_k5 := (rMatA_11 * rPred_x1_k4) + (rMatA_12 * rPred_x2_k4) + (rMatA_13 * rPred_x3_k4) + (rMatA_14 * rPred_x4_k4)
                 + (rMatB_11 * rCtrl_u1_k4) + (rMatB_12 * rCtrl_u2_k4) + (rMatB_13 * rCtrl_u3_k4) + (rMatB_14 * rCtrl_u4_k4);
    rPred_x2_k5 := (rMatA_21 * rPred_x1_k4) + (rMatA_22 * rPred_x2_k4) + (rMatA_23 * rPred_x3_k4) + (rMatA_24 * rPred_x4_k4)
                 + (rMatB_21 * rCtrl_u1_k4) + (rMatB_22 * rCtrl_u2_k4) + (rMatB_23 * rCtrl_u3_k4) + (rMatB_24 * rCtrl_u4_k4);
    rPred_x3_k5 := (rMatA_31 * rPred_x1_k4) + (rMatA_32 * rPred_x2_k4) + (rMatA_33 * rPred_x3_k4) + (rMatA_34 * rPred_x4_k4)
                 + (rMatB_31 * rCtrl_u1_k4) + (rMatB_32 * rCtrl_u2_k4) + (rMatB_33 * rCtrl_u3_k4) + (rMatB_34 * rCtrl_u4_k4);
    rPred_x4_k5 := (rMatA_41 * rPred_x1_k4) + (rMatA_42 * rPred_x2_k4) + (rMatA_43 * rPred_x3_k4) + (rMatA_44 * rPred_x4_k4)
                 + (rMatB_41 * rCtrl_u1_k4) + (rMatB_42 * rCtrl_u2_k4) + (rMatB_43 * rCtrl_u3_k4) + (rMatB_44 * rCtrl_u4_k4);

    (* Step 2: Compute Horizon State Tracking Errors e[k] = x_pred[k] - x_ref[k] *)
    rErr_x1_k0 := rPred_x1_k0 - rRefTraj_x1_k0;
    rErr_x2_k0 := rPred_x2_k0 - rRefTraj_x2_k0;
    rErr_x3_k0 := rPred_x3_k0 - rRefTraj_x3_k0;
    rErr_x4_k0 := rPred_x4_k0 - rRefTraj_x4_k0;

    rErr_x1_k1 := rPred_x1_k1 - rRefTraj_x1_k1;
    rErr_x2_k1 := rPred_x2_k1 - rRefTraj_x2_k1;
    rErr_x3_k1 := rPred_x3_k1 - rRefTraj_x3_k1;
    rErr_x4_k1 := rPred_x4_k1 - rRefTraj_x4_k1;

    rErr_x1_k2 := rPred_x1_k2 - rRefTraj_x1_k2;
    rErr_x2_k2 := rPred_x2_k2 - rRefTraj_x2_k2;
    rErr_x3_k2 := rPred_x3_k2 - rRefTraj_x3_k2;
    rErr_x4_k2 := rPred_x4_k2 - rRefTraj_x4_k2;

    rErr_x1_k3 := rPred_x1_k3 - rRefTraj_x1_k3;
    rErr_x2_k3 := rPred_x2_k3 - rRefTraj_x2_k3;
    rErr_x3_k3 := rPred_x3_k3 - rRefTraj_x3_k3;
    rErr_x4_k3 := rPred_x4_k3 - rRefTraj_x4_k3;

    rErr_x1_k4 := rPred_x1_k4 - rRefTraj_x1_k4;
    rErr_x2_k4 := rPred_x2_k4 - rRefTraj_x2_k4;
    rErr_x3_k4 := rPred_x3_k4 - rRefTraj_x3_k4;
    rErr_x4_k4 := rPred_x4_k4 - rRefTraj_x4_k4;

    rErr_x1_k5 := rPred_x1_k5 - rRefTraj_x1_k5;
    rErr_x2_k5 := rPred_x2_k5 - rRefTraj_x2_k5;
    rErr_x3_k5 := rPred_x3_k5 - rRefTraj_x3_k5;
    rErr_x4_k5 := rPred_x4_k5 - rRefTraj_x4_k5;

    (* Step 3: Explicit Quadratic Cost Functional Evaluation *)
    rMPC_StateCost_J := (rMPC_Q11 * rErr_x1_k0 * rErr_x1_k0) + (2.0 * rMPC_Q12 * rErr_x1_k0 * rErr_x2_k0) + (rMPC_Q22 * rErr_x2_k0 * rErr_x2_k0)
                      + (rMPC_Q33 * rErr_x3_k0 * rErr_x3_k0) + (rMPC_Q44 * rErr_x4_k0 * rErr_x4_k0)
                      + (rMPC_Q11 * rErr_x1_k1 * rErr_x1_k1) + (2.0 * rMPC_Q12 * rErr_x1_k1 * rErr_x2_k1) + (rMPC_Q22 * rErr_x2_k1 * rErr_x2_k1)
                      + (rMPC_Q33 * rErr_x3_k1 * rErr_x3_k1) + (rMPC_Q44 * rErr_x4_k1 * rErr_x4_k1)
                      + (rMPC_Q11 * rErr_x1_k2 * rErr_x1_k2) + (2.0 * rMPC_Q12 * rErr_x1_k2 * rErr_x2_k2) + (rMPC_Q22 * rErr_x2_k2 * rErr_x2_k2)
                      + (rMPC_Q33 * rErr_x3_k2 * rErr_x3_k2) + (rMPC_Q44 * rErr_x4_k2 * rErr_x4_k2)
                      + (rMPC_Q11 * rErr_x1_k3 * rErr_x1_k3) + (2.0 * rMPC_Q12 * rErr_x1_k3 * rErr_x2_k3) + (rMPC_Q22 * rErr_x2_k3 * rErr_x2_k3)
                      + (rMPC_Q33 * rErr_x3_k3 * rErr_x3_k3) + (rMPC_Q44 * rErr_x4_k3 * rErr_x4_k3)
                      + (rMPC_Q11 * rErr_x1_k4 * rErr_x1_k4) + (2.0 * rMPC_Q12 * rErr_x1_k4 * rErr_x2_k4) + (rMPC_Q22 * rErr_x2_k4 * rErr_x2_k4)
                      + (rMPC_Q33 * rErr_x3_k4 * rErr_x3_k4) + (rMPC_Q44 * rErr_x4_k4 * rErr_x4_k4);

    rMPC_ActuatorCost_J := (rMPC_R11 * rCtrl_u1_k0 * rCtrl_u1_k0) + (rMPC_R22 * rCtrl_u2_k0 * rCtrl_u2_k0)
                         + (rMPC_R33 * rCtrl_u3_k0 * rCtrl_u3_k0) + (rMPC_R44 * rCtrl_u4_k0 * rCtrl_u4_k0)
                         + (rMPC_R11 * rCtrl_u1_k1 * rCtrl_u1_k1) + (rMPC_R22 * rCtrl_u2_k1 * rCtrl_u2_k1)
                         + (rMPC_R33 * rCtrl_u3_k1 * rCtrl_u3_k1) + (rMPC_R44 * rCtrl_u4_k1 * rCtrl_u4_k1)
                         + (rMPC_R11 * rCtrl_u1_k2 * rCtrl_u1_k2) + (rMPC_R22 * rCtrl_u2_k2 * rCtrl_u2_k2)
                         + (rMPC_R33 * rCtrl_u3_k2 * rCtrl_u3_k2) + (rMPC_R44 * rCtrl_u4_k2 * rCtrl_u4_k2)
                         + (rMPC_R11 * rCtrl_u1_k3 * rCtrl_u1_k3) + (rMPC_R22 * rCtrl_u2_k3 * rCtrl_u2_k3)
                         + (rMPC_R33 * rCtrl_u3_k3 * rCtrl_u3_k3) + (rMPC_R44 * rCtrl_u4_k3 * rCtrl_u4_k3)
                         + (rMPC_R11 * rCtrl_u1_k4 * rCtrl_u1_k4) + (rMPC_R22 * rCtrl_u2_k4 * rCtrl_u2_k4)
                         + (rMPC_R33 * rCtrl_u3_k4 * rCtrl_u3_k4) + (rMPC_R44 * rCtrl_u4_k4 * rCtrl_u4_k4);

    rMPC_TerminalCost_J := (rMPC_P11 * rErr_x1_k5 * rErr_x1_k5) + (rMPC_P22 * rErr_x2_k5 * rErr_x2_k5)
                         + (rMPC_P33 * rErr_x3_k5 * rErr_x3_k5) + (rMPC_P44 * rErr_x4_k5 * rErr_x4_k5);

    rMPC_TotalCost_J := rMPC_StateCost_J + rMPC_ActuatorCost_J + rMPC_TerminalCost_J;

    (* Step 4: Backward Adjoint Costate Recursion (lambda_k = Q * e_k + A^T * lambda_{k+1}) *)
    (* Terminal Costate at Horizon k=5 *)
    rLambda_1_k5 := rMPC_P11 * rErr_x1_k5;
    rLambda_2_k5 := rMPC_P22 * rErr_x2_k5;
    rLambda_3_k5 := rMPC_P33 * rErr_x3_k5;
    rLambda_4_k5 := rMPC_P44 * rErr_x4_k5;

    (* Recursion Step k=4 *)
    rLambda_1_k4 := (rMPC_Q11 * rErr_x1_k4) + (rMPC_Q12 * rErr_x2_k4)
                  + (rMatA_11 * rLambda_1_k5) + (rMatA_21 * rLambda_2_k5) + (rMatA_31 * rLambda_3_k5) + (rMatA_41 * rLambda_4_k5);
    rLambda_2_k4 := (rMPC_Q21 * rErr_x1_k4) + (rMPC_Q22 * rErr_x2_k4)
                  + (rMatA_12 * rLambda_1_k5) + (rMatA_22 * rLambda_2_k5) + (rMatA_32 * rLambda_3_k5) + (rMatA_42 * rLambda_4_k5);
    rLambda_3_k4 := (rMPC_Q33 * rErr_x3_k4)
                  + (rMatA_13 * rLambda_1_k5) + (rMatA_23 * rLambda_2_k5) + (rMatA_33 * rLambda_3_k5) + (rMatA_43 * rLambda_4_k5);
    rLambda_4_k4 := (rMPC_Q44 * rErr_x4_k4)
                  + (rMatA_14 * rLambda_1_k5) + (rMatA_24 * rLambda_2_k5) + (rMatA_34 * rLambda_3_k5) + (rMatA_44 * rLambda_4_k5);

    (* Recursion Step k=3 *)
    rLambda_1_k3 := (rMPC_Q11 * rErr_x1_k3) + (rMPC_Q12 * rErr_x2_k3)
                  + (rMatA_11 * rLambda_1_k4) + (rMatA_21 * rLambda_2_k4) + (rMatA_31 * rLambda_3_k4) + (rMatA_41 * rLambda_4_k4);
    rLambda_2_k3 := (rMPC_Q21 * rErr_x1_k3) + (rMPC_Q22 * rErr_x2_k3)
                  + (rMatA_12 * rLambda_1_k4) + (rMatA_22 * rLambda_2_k4) + (rMatA_32 * rLambda_3_k4) + (rMatA_42 * rLambda_4_k4);
    rLambda_3_k3 := (rMPC_Q33 * rErr_x3_k3)
                  + (rMatA_13 * rLambda_1_k4) + (rMatA_23 * rLambda_2_k4) + (rMatA_33 * rLambda_3_k4) + (rMatA_43 * rLambda_4_k4);
    rLambda_4_k3 := (rMPC_Q44 * rErr_x4_k3)
                  + (rMatA_14 * rLambda_1_k4) + (rMatA_24 * rLambda_2_k4) + (rMatA_34 * rLambda_3_k4) + (rMatA_44 * rLambda_4_k4);

    (* Recursion Step k=2 *)
    rLambda_1_k2 := (rMPC_Q11 * rErr_x1_k2) + (rMPC_Q12 * rErr_x2_k2)
                  + (rMatA_11 * rLambda_1_k3) + (rMatA_21 * rLambda_2_k3) + (rMatA_31 * rLambda_3_k3) + (rMatA_41 * rLambda_4_k3);
    rLambda_2_k2 := (rMPC_Q21 * rErr_x1_k2) + (rMPC_Q22 * rErr_x2_k2)
                  + (rMatA_12 * rLambda_1_k3) + (rMatA_22 * rLambda_2_k3) + (rMatA_32 * rLambda_3_k3) + (rMatA_42 * rLambda_4_k3);
    rLambda_3_k2 := (rMPC_Q33 * rErr_x3_k2)
                  + (rMatA_13 * rLambda_1_k3) + (rMatA_23 * rLambda_2_k3) + (rMatA_33 * rLambda_3_k3) + (rMatA_43 * rLambda_4_k3);
    rLambda_4_k2 := (rMPC_Q44 * rErr_x4_k2)
                  + (rMatA_14 * rLambda_1_k3) + (rMatA_24 * rLambda_2_k3) + (rMatA_34 * rLambda_3_k3) + (rMatA_44 * rLambda_4_k3);

    (* Recursion Step k=1 *)
    rLambda_1_k1 := (rMPC_Q11 * rErr_x1_k1) + (rMPC_Q12 * rErr_x2_k1)
                  + (rMatA_11 * rLambda_1_k2) + (rMatA_21 * rLambda_2_k2) + (rMatA_31 * rLambda_3_k2) + (rMatA_41 * rLambda_4_k2);
    rLambda_2_k1 := (rMPC_Q21 * rErr_x1_k1) + (rMPC_Q22 * rErr_x2_k1)
                  + (rMatA_12 * rLambda_1_k2) + (rMatA_22 * rLambda_2_k2) + (rMatA_32 * rLambda_3_k2) + (rMatA_42 * rLambda_4_k2);
    rLambda_3_k1 := (rMPC_Q33 * rErr_x3_k1)
                  + (rMatA_13 * rLambda_1_k2) + (rMatA_23 * rLambda_2_k2) + (rMatA_33 * rLambda_3_k2) + (rMatA_43 * rLambda_4_k2);
    rLambda_4_k1 := (rMPC_Q44 * rErr_x4_k1)
                  + (rMatA_14 * rLambda_1_k2) + (rMatA_24 * rLambda_2_k2) + (rMatA_34 * rLambda_3_k2) + (rMatA_44 * rLambda_4_k2);

    (* Recursion Step k=0 *)
    rLambda_1_k0 := (rMPC_Q11 * rErr_x1_k0) + (rMPC_Q12 * rErr_x2_k0)
                  + (rMatA_11 * rLambda_1_k1) + (rMatA_21 * rLambda_2_k1) + (rMatA_31 * rLambda_3_k1) + (rMatA_41 * rLambda_4_k1);
    rLambda_2_k0 := (rMPC_Q21 * rErr_x1_k0) + (rMPC_Q22 * rErr_x2_k0)
                  + (rMatA_12 * rLambda_1_k1) + (rMatA_22 * rLambda_2_k1) + (rMatA_32 * rLambda_3_k1) + (rMatA_42 * rLambda_4_k1);
    rLambda_3_k0 := (rMPC_Q33 * rErr_x3_k0)
                  + (rMatA_13 * rLambda_1_k1) + (rMatA_23 * rLambda_2_k1) + (rMatA_33 * rLambda_3_k1) + (rMatA_43 * rLambda_4_k1);
    rLambda_4_k0 := (rMPC_Q44 * rErr_x4_k0)
                  + (rMatA_14 * rLambda_1_k1) + (rMatA_24 * rLambda_2_k1) + (rMatA_34 * rLambda_3_k1) + (rMatA_44 * rLambda_4_k1);

    (* Step 5: Compute Analytical Cost Gradients w.r.t Control Vectors: Grad_u = R * u + B^T * lambda_{k+1} *)
    (* Horizon Step k=0 Gradients *)
    rGrad_u1_k0 := (rMPC_R11 * rCtrl_u1_k0)
                 + (rMatB_11 * rLambda_1_k1) + (rMatB_21 * rLambda_2_k1) + (rMatB_31 * rLambda_3_k1) + (rMatB_41 * rLambda_4_k1);
    rGrad_u2_k0 := (rMPC_R22 * rCtrl_u2_k0)
                 + (rMatB_12 * rLambda_1_k1) + (rMatB_22 * rLambda_2_k1) + (rMatB_32 * rLambda_3_k1) + (rMatB_42 * rLambda_4_k1);
    rGrad_u3_k0 := (rMPC_R33 * rCtrl_u3_k0)
                 + (rMatB_13 * rLambda_1_k1) + (rMatB_23 * rLambda_2_k1) + (rMatB_33 * rLambda_3_k1) + (rMatB_43 * rLambda_4_k1);
    rGrad_u4_k0 := (rMPC_R44 * rCtrl_u4_k0)
                 + (rMatB_14 * rLambda_1_k1) + (rMatB_24 * rLambda_2_k1) + (rMatB_34 * rLambda_3_k1) + (rMatB_44 * rLambda_4_k1);

    (* Horizon Step k=1 Gradients *)
    rGrad_u1_k1 := (rMPC_R11 * rCtrl_u1_k1)
                 + (rMatB_11 * rLambda_1_k2) + (rMatB_21 * rLambda_2_k2) + (rMatB_31 * rLambda_3_k2) + (rMatB_41 * rLambda_4_k2);
    rGrad_u2_k1 := (rMPC_R22 * rCtrl_u2_k1)
                 + (rMatB_12 * rLambda_1_k2) + (rMatB_22 * rLambda_2_k2) + (rMatB_32 * rLambda_3_k2) + (rMatB_42 * rLambda_4_k2);
    rGrad_u3_k1 := (rMPC_R33 * rCtrl_u3_k1)
                 + (rMatB_13 * rLambda_1_k2) + (rMatB_23 * rLambda_2_k2) + (rMatB_33 * rLambda_3_k2) + (rMatB_43 * rLambda_4_k2);
    rGrad_u4_k1 := (rMPC_R44 * rCtrl_u4_k1)
                 + (rMatB_14 * rLambda_1_k2) + (rMatB_24 * rLambda_2_k2) + (rMatB_34 * rLambda_3_k2) + (rMatB_44 * rLambda_4_k2);

    (* Horizon Step k=2 Gradients *)
    rGrad_u1_k2 := (rMPC_R11 * rCtrl_u1_k2)
                 + (rMatB_11 * rLambda_1_k3) + (rMatB_21 * rLambda_2_k3) + (rMatB_31 * rLambda_3_k3) + (rMatB_41 * rLambda_4_k3);
    rGrad_u2_k2 := (rMPC_R22 * rCtrl_u2_k2)
                 + (rMatB_12 * rLambda_1_k3) + (rMatB_22 * rLambda_2_k3) + (rMatB_32 * rLambda_3_k3) + (rMatB_42 * rLambda_4_k3);
    rGrad_u3_k2 := (rMPC_R33 * rCtrl_u3_k2)
                 + (rMatB_13 * rLambda_1_k3) + (rMatB_23 * rLambda_2_k3) + (rMatB_33 * rLambda_3_k3) + (rMatB_43 * rLambda_4_k3);
    rGrad_u4_k2 := (rMPC_R44 * rCtrl_u4_k2)
                 + (rMatB_14 * rLambda_1_k3) + (rMatB_24 * rLambda_2_k3) + (rMatB_34 * rLambda_3_k3) + (rMatB_44 * rLambda_4_k3);

    (* Horizon Step k=3 Gradients *)
    rGrad_u1_k3 := (rMPC_R11 * rCtrl_u1_k3)
                 + (rMatB_11 * rLambda_1_k4) + (rMatB_21 * rLambda_2_k4) + (rMatB_31 * rLambda_3_k4) + (rMatB_41 * rLambda_4_k4);
    rGrad_u2_k3 := (rMPC_R22 * rCtrl_u2_k3)
                 + (rMatB_12 * rLambda_1_k4) + (rMatB_22 * rLambda_2_k4) + (rMatB_32 * rLambda_3_k4) + (rMatB_42 * rLambda_4_k4);
    rGrad_u3_k3 := (rMPC_R33 * rCtrl_u3_k3)
                 + (rMatB_13 * rLambda_1_k4) + (rMatB_23 * rLambda_2_k4) + (rMatB_33 * rLambda_3_k4) + (rMatB_43 * rLambda_4_k4);
    rGrad_u4_k3 := (rMPC_R44 * rCtrl_u4_k3)
                 + (rMatB_14 * rLambda_1_k4) + (rMatB_24 * rLambda_2_k4) + (rMatB_34 * rLambda_3_k4) + (rMatB_44 * rLambda_4_k4);

    (* Horizon Step k=4 Gradients *)
    rGrad_u1_k4 := (rMPC_R11 * rCtrl_u1_k4)
                 + (rMatB_11 * rLambda_1_k5) + (rMatB_21 * rLambda_2_k5) + (rMatB_31 * rLambda_3_k5) + (rMatB_41 * rLambda_4_k5);
    rGrad_u2_k4 := (rMPC_R22 * rCtrl_u2_k4)
                 + (rMatB_12 * rLambda_1_k5) + (rMatB_22 * rLambda_2_k5) + (rMatB_32 * rLambda_3_k5) + (rMatB_42 * rLambda_4_k5);
    rGrad_u3_k4 := (rMPC_R33 * rCtrl_u3_k4)
                 + (rMatB_13 * rLambda_1_k5) + (rMatB_23 * rLambda_2_k5) + (rMatB_33 * rLambda_3_k5) + (rMatB_43 * rLambda_4_k5);
    rGrad_u4_k4 := (rMPC_R44 * rCtrl_u4_k4)
                 + (rMatB_14 * rLambda_1_k5) + (rMatB_24 * rLambda_2_k5) + (rMatB_34 * rLambda_3_k5) + (rMatB_44 * rLambda_4_k5);

    (* Step 6: Projected Gradient Descent Control Trajectory Updates *)
    (* --- Update k=0 Controls --- *)
    rTemp_GradStep := rCtrl_u1_k0 - (rMPC_AlphaPGD * rGrad_u1_k0);
    rTemp_SlewDelta := rTemp_GradStep - rPrevPiezoCmd;
    IF rTemp_SlewDelta > rMaxPiezoSlewRate THEN
        rTemp_GradStep := rPrevPiezoCmd + rMaxPiezoSlewRate;
    ELSIF rTemp_SlewDelta < -rMaxPiezoSlewRate THEN
        rTemp_GradStep := rPrevPiezoCmd - rMaxPiezoSlewRate;
    END_IF;
    IF rTemp_GradStep > rMaxPiezoVoltage THEN
        rTemp_GradStep := rMaxPiezoVoltage;
    ELSIF rTemp_GradStep < rMinPiezoVoltage THEN
        rTemp_GradStep := rMinPiezoVoltage;
    END_IF;
    rCtrl_u1_k0 := rTemp_GradStep;

    rTemp_GradStep := rCtrl_u2_k0 - (rMPC_AlphaPGD * rGrad_u2_k0);
    rTemp_SlewDelta := rTemp_GradStep - rPrevUltrasonicCmd;
    IF rTemp_SlewDelta > rMaxUltrasonicSlewRate THEN
        rTemp_GradStep := rPrevUltrasonicCmd + rMaxUltrasonicSlewRate;
    ELSIF rTemp_SlewDelta < -rMaxUltrasonicSlewRate THEN
        rTemp_GradStep := rPrevUltrasonicCmd - rMaxUltrasonicSlewRate;
    END_IF;
    IF rTemp_GradStep > rMaxUltrasonicAmp THEN
        rTemp_GradStep := rMaxUltrasonicAmp;
    ELSIF rTemp_GradStep < 0.0 THEN
        rTemp_GradStep := 0.0;
    END_IF;
    rCtrl_u2_k0 := rTemp_GradStep;

    rTemp_GradStep := rCtrl_u3_k0 - (rMPC_AlphaPGD * rGrad_u3_k0);
    rTemp_SlewDelta := rTemp_GradStep - rPrevVCMCmd;
    IF rTemp_SlewDelta > rMaxVCMSlewRate THEN
        rTemp_GradStep := rPrevVCMCmd + rMaxVCMSlewRate;
    ELSIF rTemp_SlewDelta < -rMaxVCMSlewRate THEN
        rTemp_GradStep := rPrevVCMCmd - rMaxVCMSlewRate;
    END_IF;
    IF rTemp_GradStep > rMaxVCMCurrent THEN
        rTemp_GradStep := rMaxVCMCurrent;
    ELSIF rTemp_GradStep < rMinVCMCurrent THEN
        rTemp_GradStep := rMinVCMCurrent;
    END_IF;
    rCtrl_u3_k0 := rTemp_GradStep;

    (* --- Update k=1 Controls --- *)
    rTemp_GradStep := rCtrl_u1_k1 - (rMPC_AlphaPGD * rGrad_u1_k1);
    IF rTemp_GradStep > rMaxPiezoVoltage THEN
        rTemp_GradStep := rMaxPiezoVoltage;
    ELSIF rTemp_GradStep < rMinPiezoVoltage THEN
        rTemp_GradStep := rMinPiezoVoltage;
    END_IF;
    rCtrl_u1_k1 := rTemp_GradStep;

    rTemp_GradStep := rCtrl_u2_k1 - (rMPC_AlphaPGD * rGrad_u2_k1);
    IF rTemp_GradStep > rMaxUltrasonicAmp THEN
        rTemp_GradStep := rMaxUltrasonicAmp;
    ELSIF rTemp_GradStep < 0.0 THEN
        rTemp_GradStep := 0.0;
    END_IF;
    rCtrl_u2_k1 := rTemp_GradStep;

    rTemp_GradStep := rCtrl_u3_k1 - (rMPC_AlphaPGD * rGrad_u3_k1);
    IF rTemp_GradStep > rMaxVCMCurrent THEN
        rTemp_GradStep := rMaxVCMCurrent;
    ELSIF rTemp_GradStep < rMinVCMCurrent THEN
        rTemp_GradStep := rMinVCMCurrent;
    END_IF;
    rCtrl_u3_k1 := rTemp_GradStep;

    (* --- Update k=2 Controls --- *)
    rTemp_GradStep := rCtrl_u1_k2 - (rMPC_AlphaPGD * rGrad_u1_k2);
    IF rTemp_GradStep > rMaxPiezoVoltage THEN
        rTemp_GradStep := rMaxPiezoVoltage;
    ELSIF rTemp_GradStep < rMinPiezoVoltage THEN
        rTemp_GradStep := rMinPiezoVoltage;
    END_IF;
    rCtrl_u1_k2 := rTemp_GradStep;

    rTemp_GradStep := rCtrl_u2_k2 - (rMPC_AlphaPGD * rGrad_u2_k2);
    IF rTemp_GradStep > rMaxUltrasonicAmp THEN
        rTemp_GradStep := rMaxUltrasonicAmp;
    ELSIF rTemp_GradStep < 0.0 THEN
        rTemp_GradStep := 0.0;
    END_IF;
    rCtrl_u2_k2 := rTemp_GradStep;

    rTemp_GradStep := rCtrl_u3_k2 - (rMPC_AlphaPGD * rGrad_u3_k2);
    IF rTemp_GradStep > rMaxVCMCurrent THEN
        rTemp_GradStep := rMaxVCMCurrent;
    ELSIF rTemp_GradStep < rMinVCMCurrent THEN
        rTemp_GradStep := rMinVCMCurrent;
    END_IF;
    rCtrl_u3_k2 := rTemp_GradStep;

    (* --- Update k=3 Controls --- *)
    rTemp_GradStep := rCtrl_u1_k3 - (rMPC_AlphaPGD * rGrad_u1_k3);
    IF rTemp_GradStep > rMaxPiezoVoltage THEN
        rTemp_GradStep := rMaxPiezoVoltage;
    ELSIF rTemp_GradStep < rMinPiezoVoltage THEN
        rTemp_GradStep := rMinPiezoVoltage;
    END_IF;
    rCtrl_u1_k3 := rTemp_GradStep;

    rTemp_GradStep := rCtrl_u2_k3 - (rMPC_AlphaPGD * rGrad_u2_k3);
    IF rTemp_GradStep > rMaxUltrasonicAmp THEN
        rTemp_GradStep := rMaxUltrasonicAmp;
    ELSIF rTemp_GradStep < 0.0 THEN
        rTemp_GradStep := 0.0;
    END_IF;
    rCtrl_u2_k3 := rTemp_GradStep;

    rTemp_GradStep := rCtrl_u3_k3 - (rMPC_AlphaPGD * rGrad_u3_k3);
    IF rTemp_GradStep > rMaxVCMCurrent THEN
        rTemp_GradStep := rMaxVCMCurrent;
    ELSIF rTemp_GradStep < rMinVCMCurrent THEN
        rTemp_GradStep := rMinVCMCurrent;
    END_IF;
    rCtrl_u3_k3 := rTemp_GradStep;

    (* --- Update k=4 Controls --- *)
    rTemp_GradStep := rCtrl_u1_k4 - (rMPC_AlphaPGD * rGrad_u1_k4);
    IF rTemp_GradStep > rMaxPiezoVoltage THEN
        rTemp_GradStep := rMaxPiezoVoltage;
    ELSIF rTemp_GradStep < rMinPiezoVoltage THEN
        rTemp_GradStep := rMinPiezoVoltage;
    END_IF;
    rCtrl_u1_k4 := rTemp_GradStep;

    rTemp_GradStep := rCtrl_u2_k4 - (rMPC_AlphaPGD * rGrad_u2_k4);
    IF rTemp_GradStep > rMaxUltrasonicAmp THEN
        rTemp_GradStep := rMaxUltrasonicAmp;
    ELSIF rTemp_GradStep < 0.0 THEN
        rTemp_GradStep := 0.0;
    END_IF;
    rCtrl_u2_k4 := rTemp_GradStep;

    rTemp_GradStep := rCtrl_u3_k4 - (rMPC_AlphaPGD * rGrad_u3_k4);
    IF rTemp_GradStep > rMaxVCMCurrent THEN
        rTemp_GradStep := rMaxVCMCurrent;
    ELSIF rTemp_GradStep < rMinVCMCurrent THEN
        rTemp_GradStep := rMinVCMCurrent;
    END_IF;
    rCtrl_u3_k4 := rTemp_GradStep;

END_FOR;

(* Apply Optimized Optimal Control Commands to Physical Actuators *)
rPiezoDriveVoltage_Cmd := rCtrl_u1_k0;
rUltrasonicAmplitude_Cmd := rCtrl_u2_k0;
rVCMDriveCurrent_Cmd := rCtrl_u3_k0;
rHeaterDuty_Cmd := rCtrl_u4_k0;

(* Update Historical Actuator Feedback Buffers *)
rPrevPiezoCmd := rPiezoDriveVoltage_Cmd;
rPrevUltrasonicCmd := rUltrasonicAmplitude_Cmd;
rPrevVCMCmd := rVCMDriveCurrent_Cmd;
rPrevHeaterCmd := rHeaterDuty_Cmd;
""")

    # -------------------------------------------------------------
    # PHASE 5: 14-STAGE PACKML DETERMINISTIC PRODUCTION FSM
    # -------------------------------------------------------------
    parts.append("""
(* ==================================================================================================================== *)
(* PHASE 5: 14-STAGE PACKML DETERMINISTIC HIGH-SPEED WIRE BONDING FINITE STATE MACHINE (FSM)                            *)
(* ==================================================================================================================== *)
(* Update State Stopwatch Timers *)
rStateTimer_ms := rStateTimer_ms + rDeltaT_ms;
rCycleTimer_ms := rCycleTimer_ms + rDeltaT_ms;

(* Master E-Stop or Safety Interlock Hardware Trip Priority Override *)
IF NOT bEStopEmergencyStop OR bMasterSafetyInterlock THEN
    nBondingState := 14; (* Direct branch to STATE_REJECT_WIRE_SNARL_TRIP *)
END_IF;

CASE nBondingState OF
    1: (* STATE_DIE_ALIGN_VERIFY: Vision Alignment, Substrate Vacuum Clamping & Thermal Ready *)
        bBondCycleActive := FALSE;
        bCycleComplete := FALSE;
        bTouchdownDetected := FALSE;
        bWireClampActuator_Cmd := TRUE; (* Keep clamp engaged during standby *)
        bEFOHighVoltageEnable_Cmd := FALSE;
        
        (* Trajectory Reference Targets *)
        rRefTraj_x1_k0 := rCapillaryRetractHeight;
        rRefTraj_x1_k1 := rCapillaryRetractHeight;
        rRefTraj_x1_k2 := rCapillaryRetractHeight;
        rRefTraj_x1_k3 := rCapillaryRetractHeight;
        rRefTraj_x1_k4 := rCapillaryRetractHeight;
        rRefTraj_x1_k5 := rCapillaryRetractHeight;
        
        rRefTraj_x2_k0 := 0.0;
        rRefTraj_x2_k1 := 0.0;
        rRefTraj_x2_k2 := 0.0;
        rRefTraj_x2_k3 := 0.0;
        rRefTraj_x2_k4 := 0.0;
        rRefTraj_x2_k5 := 0.0;
        
        rRefTraj_x3_k0 := 35.0;
        rRefTraj_x3_k1 := 35.0;
        rRefTraj_x3_k2 := 35.0;
        rRefTraj_x3_k3 := 35.0;
        rRefTraj_x3_k4 := 35.0;
        rRefTraj_x3_k5 := 35.0;
        
        rRefTraj_x4_k0 := 0.0;
        rRefTraj_x4_k1 := 0.0;
        rRefTraj_x4_k2 := 0.0;
        rRefTraj_x4_k3 := 0.0;
        rRefTraj_x4_k4 := 0.0;
        rRefTraj_x4_k5 := 0.0;
        
        (* Check Readiness Conditions *)
        IF bEnable AND bVisionDiePR_Done AND bSubstrateVacuumClamped AND 
           (rHeaterStageTemp_PV >= (rHeaterStageTempSetpoint - 3.5)) AND 
           NOT bWireSpoolRunoutSensor AND bAutoCycleStart THEN
            bSystemReady := TRUE;
            bBondCycleActive := TRUE;
            rCycleTimer_ms := 0.0;
            rStateTimer_ms := 0.0;
            nPreviousState := 1;
            nBondingState := 2; (* Advance to STATE_WIRE_CLAMP_FEED *)
        ELSE
            bSystemReady := FALSE;
        END_IF;

    2: (* STATE_WIRE_CLAMP_FEED: Wire Clamp Open, Tail Length Feed & Spool Tension Stabilization *)
        bWireClampActuator_Cmd := FALSE; (* Open clamp to allow wire feed *)
        rWireSpoolBrake_Cmd := rWireFeedTensionSetpoint;
        
        (* Trajectory: Maintain Retract Height *)
        rRefTraj_x1_k0 := rCapillaryRetractHeight;
        rRefTraj_x1_k1 := rCapillaryRetractHeight;
        rRefTraj_x1_k2 := rCapillaryRetractHeight;
        rRefTraj_x1_k3 := rCapillaryRetractHeight;
        rRefTraj_x1_k4 := rCapillaryRetractHeight;
        rRefTraj_x1_k5 := rCapillaryRetractHeight;
        
        IF rStateTimer_ms >= 1.5 THEN (* 1.5 ms clamp release and wire tail extension *)
            bWireClampActuator_Cmd := TRUE; (* Lock clamp on tail *)
            rStateTimer_ms := 0.0;
            nPreviousState := 2;
            nBondingState := 3; (* Advance to STATE_EFO_SPARK_BALL_FORMATION *)
        END_IF;

    3: (* STATE_EFO_SPARK_BALL_FORMATION: Electronic Flame-Off Negative Spark Ionization Discharge *)
        bEFOHighVoltageEnable_Cmd := TRUE; (* Fire high-voltage spark electrode *)
        
        (* Integrate Spark Discharge Energy: E = Integral(V_efo * I_efo * dt) [uJ] *)
        rEFOSparkEnergyIntegral := rEFOSparkEnergyIntegral + (ABS(rEFOSparkVoltage_PV) * rEFOSparkCurrent_PV * rDeltaT_sec);
        
        (* Verify Spark Current Ionization *)
        IF rEFOSparkCurrent_PV > 5.0 THEN
            rEFOSparkDuration_us := rEFOSparkDuration_us + (rDeltaT_sec * 1000000.0);
        END_IF;
        
        (* Check Spark Energy Completion or Timeout *)
        IF rEFOSparkEnergyIntegral >= rEFOSparkEnergySetpoint OR rStateTimer_ms >= 1.25 THEN
            bEFOHighVoltageEnable_Cmd := FALSE;
            IF rEFOSparkEnergyIntegral < (rEFOSparkEnergySetpoint * 0.45) THEN
                bEFOSparkMissFlag := TRUE;
                nPreviousState := 3;
                nBondingState := 14; (* Misfire abort *)
            ELSE
                bEFOFiredSuccess := TRUE;
                rStateTimer_ms := 0.0;
                nPreviousState := 3;
                nBondingState := 4; (* Advance to STATE_FAB_OPTICAL_INSPECT *)
            END_IF;
        END_IF;

    4: (* STATE_FAB_OPTICAL_INSPECT: Optical PR Vision Verification of Free Air Ball Diameter *)
        bEFOHighVoltageEnable_Cmd := FALSE;
        
        (* Verify Free Air Ball (FAB) Diameter *)
        IF rOpticalFABDiameter_PV >= (rTargetFABDiameter - 3.5) AND 
           rOpticalFABDiameter_PV <= (rTargetFABDiameter + 3.5) THEN
            rStateTimer_ms := 0.0;
            nPreviousState := 4;
            nBondingState := 5; (* Advance to STATE_RAPID_DESCENT_APPROACH *)
        ELSIF rStateTimer_ms >= 2.0 THEN
            (* Vision FAB inspection timeout or ball diameter out of tolerance *)
            nPreviousState := 4;
            nBondingState := 14; (* Abort to reject *)
        END_IF;

    5: (* STATE_RAPID_DESCENT_APPROACH: High-Speed Z Descent (1200 mm/s) to Search Height *)
        bWireClampActuator_Cmd := TRUE; (* Wire clamped during high-speed descent *)
        
        (* Decelerating Approach Profile *)
        IF rTrajectoryZ_Target > rSearchHeightZ THEN
            rTrajectoryZ_Target := rTrajectoryZ_Target - (1200.0 * rDeltaT_sec * 1000.0);
            IF rTrajectoryZ_Target < rSearchHeightZ THEN
                rTrajectoryZ_Target := rSearchHeightZ;
            END_IF;
        ELSE
            rTrajectoryZ_Target := rSearchHeightZ;
        END_IF;
        
        rRefTraj_x1_k0 := rTrajectoryZ_Target;
        rRefTraj_x1_k1 := rTrajectoryZ_Target;
        rRefTraj_x1_k2 := rTrajectoryZ_Target;
        rRefTraj_x1_k3 := rTrajectoryZ_Target;
        rRefTraj_x1_k4 := rTrajectoryZ_Target;
        rRefTraj_x1_k5 := rTrajectoryZ_Target;
        
        IF ABS(rVotedZPosition - rSearchHeightZ) <= 2.5 OR rStateTimer_ms >= 6.5 THEN
            bWireClampActuator_Cmd := FALSE; (* Unclamp wire just prior to touchdown search *)
            rStateTimer_ms := 0.0;
            nPreviousState := 5;
            nBondingState := 6; (* Advance to STATE_TOUCHDOWN_DETECTION *)
        END_IF;

    6: (* STATE_TOUCHDOWN_DETECTION: Sub-Millisecond Impact Detection (< 250 us) & Soft-Landing Brake *)
        bWireClampActuator_Cmd := FALSE;
        
        (* Constant-Velocity Slow Search Descent at 35 mm/s *)
        rTrajectoryZ_Target := rTrajectoryZ_Target - (35.0 * rDeltaT_sec * 1000.0);
        rRefTraj_x1_k0 := rTrajectoryZ_Target;
        rRefTraj_x1_k1 := rTrajectoryZ_Target;
        rRefTraj_x1_k2 := rTrajectoryZ_Target;
        rRefTraj_x1_k3 := rTrajectoryZ_Target;
        rRefTraj_x1_k4 := rTrajectoryZ_Target;
        rRefTraj_x1_k5 := rTrajectoryZ_Target;
        
        (* High-Speed Impact Contact Verification *)
        IF rVotedBondForce >= rTouchdownThresholdForce THEN
            bTouchdownDetected := TRUE;
            bTouchdownLatched := TRUE;
            (* Freeze Z trajectory target at contact substrate coordinate *)
            rDieBondZPosition := rVotedZPosition;
            rStateTimer_ms := 0.0;
            nPreviousState := 6;
            nBondingState := 7; (* Advance to STATE_ULTRASONIC_SCRUB_BURST_1_BALL *)
        ELSIF rStateTimer_ms >= 5.0 THEN
            (* Touchdown search timeout: Die missing or capillary broken *)
            nPreviousState := 6;
            nBondingState := 14; (* Reject snarl trip *)
        END_IF;

    7: (* STATE_ULTRASONIC_SCRUB_BURST_1_BALL: 1st Ball Bond Scrub Burst & IMC Intermetallic Growth *)
        bTouchdownDetected := TRUE;
        bWireClampActuator_Cmd := FALSE;
        
        (* Apply Ramp Normal Bonding Force and Acoustic Scrub Velocity Targets *)
        rRefTraj_x1_k0 := rDieBondZPosition;
        rRefTraj_x1_k1 := rDieBondZPosition;
        rRefTraj_x1_k2 := rDieBondZPosition;
        rRefTraj_x1_k3 := rDieBondZPosition;
        rRefTraj_x1_k4 := rDieBondZPosition;
        rRefTraj_x1_k5 := rDieBondZPosition;
        
        rRefTraj_x2_k0 := rTargetBondForce_Ball;
        rRefTraj_x2_k1 := rTargetBondForce_Ball;
        rRefTraj_x2_k2 := rTargetBondForce_Ball;
        rRefTraj_x2_k3 := rTargetBondForce_Ball;
        rRefTraj_x2_k4 := rTargetBondForce_Ball;
        rRefTraj_x2_k5 := rTargetBondForce_Ball;
        
        rRefTraj_x4_k0 := 12.5; (* 12.5 mm/s high-frequency scrub tip velocity *)
        rRefTraj_x4_k1 := 12.5;
        rRefTraj_x4_k2 := 12.5;
        rRefTraj_x4_k3 := 12.5;
        rRefTraj_x4_k4 := 12.5;
        rRefTraj_x4_k5 := 12.5;
        
        (* Activate Ultrasonic Generator Drive *)
        rCtrl_u2_k0 := 24.5; (* Ultrasonic drive amplitude [V] *)
        
        (* Verify Intermetallic Growth and Burst Duration (10-14 ms) *)
        IF rStateTimer_ms >= 12.5 OR rIMCFormationIndex >= 95.0 THEN
            rCtrl_u2_k0 := 0.0; (* Shut off ultrasonic scrub *)
            rStateTimer_ms := 0.0;
            nLoopProfilePhase := 1;
            nPreviousState := 7;
            nBondingState := 8; (* Advance to STATE_WIRE_LOOP_PROFILE_SHAPING *)
        END_IF;

    8: (* STATE_WIRE_LOOP_PROFILE_SHAPING: Multi-Segment Kink, Reverse Trajectory & Arch Trajectory *)
        bWireClampActuator_Cmd := FALSE; (* Clamp open allowing wire feed from spool *)
        bTouchdownDetected := FALSE;
        
        (* 4-Phase Wire Loop Trajectory Shaping *)
        CASE nLoopProfilePhase OF
            1: (* Capillary Vertical Lift to Kink Height *)
                rTrajectoryZ_Target := rDieBondZPosition + (rWireLoopHeight * 0.35);
                IF rVotedZPosition >= (rDieBondZPosition + (rWireLoopHeight * 0.35) - 2.0) OR rStateTimer_ms >= 4.0 THEN
                    nLoopProfilePhase := 2;
                    rStateTimer_ms := 0.0;
                END_IF;
                
            2: (* Reverse Motion Kink Deformation for Wire Neck Crystallization *)
                rTrajectoryZ_Target := rDieBondZPosition + (rWireLoopHeight * 0.55);
                IF rVotedZPosition >= (rDieBondZPosition + (rWireLoopHeight * 0.55) - 2.0) OR rStateTimer_ms >= 3.5 THEN
                    nLoopProfilePhase := 3;
                    rStateTimer_ms := 0.0;
                END_IF;
                
            3: (* Forward Span Arch Lift to Loop Apex *)
                rTrajectoryZ_Target := rDieBondZPosition + rWireLoopHeight;
                IF rVotedZPosition >= (rDieBondZPosition + rWireLoopHeight - 2.0) OR rStateTimer_ms >= 4.5 THEN
                    nLoopProfilePhase := 4;
                    rStateTimer_ms := 0.0;
                END_IF;
                
            4: (* Traverse toward 2nd Bond Pad *)
                rTrajectoryZ_Target := rDieBondZPosition + (rWireLoopHeight * 0.75);
                IF rStateTimer_ms >= 4.0 THEN
                    rStateTimer_ms := 0.0;
                    nPreviousState := 8;
                    nBondingState := 9; (* Advance to STATE_2ND_BOND_RAPID_DESCENT *)
                END_IF;
        END_CASE;
        
        rRefTraj_x1_k0 := rTrajectoryZ_Target;
        rRefTraj_x1_k1 := rTrajectoryZ_Target;
        rRefTraj_x1_k2 := rTrajectoryZ_Target;
        rRefTraj_x1_k3 := rTrajectoryZ_Target;
        rRefTraj_x1_k4 := rTrajectoryZ_Target;
        rRefTraj_x1_k5 := rTrajectoryZ_Target;
        rRefTraj_x2_k0 := 0.0;

    9: (* STATE_2ND_BOND_RAPID_DESCENT: Approach to Leadframe Crescent Stitch Pad *)
        bWireClampActuator_Cmd := FALSE;
        
        (* Rapid Descent to Leadframe Search Height *)
        IF rTrajectoryZ_Target > (rLeadframeBondZPosition + 25.0) THEN
            rTrajectoryZ_Target := rTrajectoryZ_Target - (850.0 * rDeltaT_sec * 1000.0);
        ELSE
            rTrajectoryZ_Target := rLeadframeBondZPosition + 25.0;
        END_IF;
        
        rRefTraj_x1_k0 := rTrajectoryZ_Target;
        rRefTraj_x1_k1 := rTrajectoryZ_Target;
        rRefTraj_x1_k2 := rTrajectoryZ_Target;
        rRefTraj_x1_k3 := rTrajectoryZ_Target;
        rRefTraj_x1_k4 := rTrajectoryZ_Target;
        rRefTraj_x1_k5 := rTrajectoryZ_Target;
        
        IF ABS(rVotedZPosition - (rLeadframeBondZPosition + 25.0)) <= 3.0 OR rStateTimer_ms >= 5.0 THEN
            rStateTimer_ms := 0.0;
            nPreviousState := 9;
            nBondingState := 10; (* Advance to STATE_TOUCHDOWN_DETECTION_2ND *)
        END_IF;

    10: (* STATE_TOUCHDOWN_DETECTION_2ND: Leadframe Touchdown Dampening & Normal Clamping *)
        bWireClampActuator_Cmd := FALSE;
        
        (* Controlled Search Descent at 25 mm/s *)
        rTrajectoryZ_Target := rTrajectoryZ_Target - (25.0 * rDeltaT_sec * 1000.0);
        rRefTraj_x1_k0 := rTrajectoryZ_Target;
        rRefTraj_x1_k1 := rTrajectoryZ_Target;
        rRefTraj_x1_k2 := rTrajectoryZ_Target;
        rRefTraj_x1_k3 := rTrajectoryZ_Target;
        rRefTraj_x1_k4 := rTrajectoryZ_Target;
        rRefTraj_x1_k5 := rTrajectoryZ_Target;
        
        IF rVotedBondForce >= (rTouchdownThresholdForce * 1.25) THEN
            bTouchdownDetected := TRUE;
            rLeadframeBondZPosition := rVotedZPosition;
            rStateTimer_ms := 0.0;
            nPreviousState := 10;
            nBondingState := 11; (* Advance to STATE_ULTRASONIC_SCRUB_BURST_2_CRESCENT *)
        ELSIF rStateTimer_ms >= 4.5 THEN
            (* Non-stick on lead or missed contact *)
            nPreviousState := 10;
            nBondingState := 14; (* Reject trip *)
        END_IF;

    11: (* STATE_ULTRASONIC_SCRUB_BURST_2_CRESCENT: Crescent Stitch Bond Scrub & Wedge Deformation *)
        bTouchdownDetected := TRUE;
        bWireClampActuator_Cmd := FALSE;
        
        (* Apply Crescent High Clamping Force & High Acoustic Power *)
        rRefTraj_x1_k0 := rLeadframeBondZPosition;
        rRefTraj_x1_k1 := rLeadframeBondZPosition;
        rRefTraj_x1_k2 := rLeadframeBondZPosition;
        rRefTraj_x1_k3 := rLeadframeBondZPosition;
        rRefTraj_x1_k4 := rLeadframeBondZPosition;
        rRefTraj_x1_k5 := rLeadframeBondZPosition;
        
        rRefTraj_x2_k0 := rTargetBondForce_Crescent;
        rRefTraj_x2_k1 := rTargetBondForce_Crescent;
        rRefTraj_x2_k2 := rTargetBondForce_Crescent;
        rRefTraj_x2_k3 := rTargetBondForce_Crescent;
        rRefTraj_x2_k4 := rTargetBondForce_Crescent;
        rRefTraj_x2_k5 := rTargetBondForce_Crescent;
        
        rRefTraj_x4_k0 := 16.5; (* 16.5 mm/s scrub velocity for crescent metallurgical stitch *)
        rRefTraj_x4_k1 := 16.5;
        rRefTraj_x4_k2 := 16.5;
        rRefTraj_x4_k3 := 16.5;
        rRefTraj_x4_k4 := 16.5;
        rRefTraj_x4_k5 := 16.5;
        
        (* High-Power Ultrasonic Excitation *)
        rCtrl_u2_k0 := 32.0; (* 32 V drive amplitude for crescent bond *)
        
        IF rStateTimer_ms >= 14.0 THEN
            rCtrl_u2_k0 := 0.0;
            bWireClampActuator_Cmd := TRUE; (* Lock wire clamp prior to tail tear *)
            rStateTimer_ms := 0.0;
            nPreviousState := 11;
            nBondingState := 12; (* Advance to STATE_WIRE_CLAMP_TEAR_TAIL_FEED *)
        END_IF;

    12: (* STATE_WIRE_CLAMP_TEAR_TAIL_FEED: Capillary Lift with Clamp Closed to Tear Crescent Heel *)
        bWireClampActuator_Cmd := TRUE; (* Wire firmly clamped *)
        bTouchdownDetected := FALSE;
        
        (* Upward Pull to Break Wire at Crescent Heel Notch *)
        rTrajectoryZ_Target := rLeadframeBondZPosition + 45.0;
        rRefTraj_x1_k0 := rTrajectoryZ_Target;
        rRefTraj_x1_k1 := rTrajectoryZ_Target;
        rRefTraj_x1_k2 := rTrajectoryZ_Target;
        rRefTraj_x1_k3 := rTrajectoryZ_Target;
        rRefTraj_x1_k4 := rTrajectoryZ_Target;
        rRefTraj_x1_k5 := rTrajectoryZ_Target;
        
        (* Verify Wire Tail Separation *)
        IF rVotedBondForce <= 5.0 AND (rVotedZPosition >= (rLeadframeBondZPosition + 35.0)) THEN
            rStateTimer_ms := 0.0;
            nPreviousState := 12;
            nBondingState := 13; (* Advance to STATE_CAPILLARY_LIFT_CYCLE_COMPLETE *)
        ELSIF rStateTimer_ms >= 4.0 THEN
            (* Wire did not break clean or tail snarl occurred *)
            bWireSnarlFault := TRUE;
            nPreviousState := 12;
            nBondingState := 14; (* Reject snarl trip *)
        END_IF;

    13: (* STATE_CAPILLARY_LIFT_CYCLE_COMPLETE: Retract to Clearance Height & Increment Counter *)
        bWireClampActuator_Cmd := TRUE;
        bTouchdownDetected := FALSE;
        
        (* Fast Return to Capillary Clearance Home *)
        rTrajectoryZ_Target := rCapillaryRetractHeight;
        rRefTraj_x1_k0 := rTrajectoryZ_Target;
        rRefTraj_x1_k1 := rTrajectoryZ_Target;
        rRefTraj_x1_k2 := rTrajectoryZ_Target;
        rRefTraj_x1_k3 := rTrajectoryZ_Target;
        rRefTraj_x1_k4 := rTrajectoryZ_Target;
        rRefTraj_x1_k5 := rTrajectoryZ_Target;
        
        IF ABS(rVotedZPosition - rCapillaryRetractHeight) <= 3.0 OR rStateTimer_ms >= 3.5 THEN
            diWireCounter := diWireCounter + 1;
            rCycleDuration_ms := rCycleTimer_ms;
            bCycleComplete := TRUE;
            rStateTimer_ms := 0.0;
            rCycleTimer_ms := 0.0;
            nPreviousState := 13;
            IF bAutoCycleStart AND bEnable AND NOT bMasterSafetyInterlock THEN
                nBondingState := 2; (* Immediate seamless loop to next wire: 16 wires/second *)
            ELSE
                nBondingState := 1; (* Return to ready idle *)
            END_IF;
        END_IF;

    14: (* STATE_REJECT_WIRE_SNARL_TRIP: Non-Stick on Pad/Lead Abort & Controlled E-Stop *)
        bBondCycleActive := FALSE;
        bCycleComplete := FALSE;
        bTouchdownDetected := FALSE;
        bEFOHighVoltageEnable_Cmd := FALSE;
        bWireClampActuator_Cmd := TRUE; (* Lock clamp to prevent wire unraveling *)
        
        (* Zero Actuator Commands *)
        rCtrl_u1_k0 := 0.0;
        rCtrl_u2_k0 := 0.0;
        rCtrl_u3_k0 := 0.0;
        rPiezoDriveVoltage_Cmd := 0.0;
        rUltrasonicAmplitude_Cmd := 0.0;
        rVCMDriveCurrent_Cmd := 0.0;
        
        (* Retract Z Stage Gently *)
        rRefTraj_x1_k0 := rCapillaryRetractHeight;
        rRefTraj_x1_k1 := rCapillaryRetractHeight;
        rRefTraj_x1_k2 := rCapillaryRetractHeight;
        rRefTraj_x1_k3 := rCapillaryRetractHeight;
        rRefTraj_x1_k4 := rCapillaryRetractHeight;
        rRefTraj_x1_k5 := rCapillaryRetractHeight;
        
        IF bResetAlarms THEN
            bWireSnarlFault := FALSE;
            bEFOSparkMissFlag := FALSE;
            bEFOSparkClumpFlag := FALSE;
            bMasterSafetyInterlock := FALSE;
            rStateTimer_ms := 0.0;
            nPreviousState := 14;
            nBondingState := 1; (* Return to STATE_DIE_ALIGN_VERIFY *)
        END_IF;

END_CASE;

(* Expose Active FSM State ID *)
nBondingState_Out := nBondingState;
""")

    # -------------------------------------------------------------
    # PHASE 6: ISA-18.2 MULTI-TIER ALARM MANAGEMENT WITH DEADBAND
    # -------------------------------------------------------------
    parts.append("""
(* ==================================================================================================================== *)
(* PHASE 6: ISA-18.2 MULTI-TIER ALARM MANAGEMENT WITH DEADBAND HYSTERESIS & PRIORITY ESCALATION                         *)
(* ==================================================================================================================== *)
(* --- 1. DYNAMIC NORMAL BONDING FORCE ERROR SUPERVISION [mN] --- *)
IF bTouchdownDetected THEN
    rTemp_ForceErr := ABS(rVotedBondForce - rRefTraj_x2_k0);
ELSE
    rTemp_ForceErr := 0.0;
END_IF;

(* High-High Trip Evaluation *)
IF rTemp_ForceErr >= rAlarmForce_HH_Limit THEN
    bAlarmForce_HH_Active := TRUE;
    bMasterSafetyInterlock := TRUE; (* Force cratering interlock trip *)
ELSIF rTemp_ForceErr <= (rAlarmForce_HH_Limit - rAlarmForce_Deadband) THEN
    IF NOT bWireSnarlFault THEN
        bAlarmForce_HH_Active := FALSE;
    END_IF;
END_IF;

(* High Warning Evaluation *)
IF rTemp_ForceErr >= rAlarmForce_H_Limit THEN
    bAlarmForce_H_Active := TRUE;
ELSIF rTemp_ForceErr <= (rAlarmForce_H_Limit - rAlarmForce_Deadband) THEN
    bAlarmForce_H_Active := FALSE;
END_IF;

(* --- 2. ULTRASONIC RESONANCE FREQUENCY DETUNE SUPERVISION [kHz] --- *)
rTemp_FreqErr := ABS(rUltrasonicFreq_Cmd - rTargetResonanceFreq);

IF rTemp_FreqErr >= rAlarmFreq_HH_Limit THEN
    bAlarmFreq_HH_Active := TRUE;
    bMasterSafetyInterlock := TRUE; (* Transducer out-of-lock trip *)
ELSIF rTemp_FreqErr <= (rAlarmFreq_HH_Limit - rAlarmFreq_Deadband) THEN
    bAlarmFreq_HH_Active := FALSE;
END_IF;

IF rTemp_FreqErr >= rAlarmFreq_H_Limit THEN
    bAlarmFreq_H_Active := TRUE;
ELSIF rTemp_FreqErr <= (rAlarmFreq_H_Limit - rAlarmFreq_Deadband) THEN
    bAlarmFreq_H_Active := FALSE;
END_IF;

(* --- 3. TRANSDUCER ELECTROMECHANICAL RESONANT IMPEDANCE SUPERVISION [Ohm] --- *)
(* High-High Trip (Open Horn or Delamination) *)
IF rResonantImpedance >= rAlarmZ_HH_Limit THEN
    bAlarmZ_HH_Active := TRUE;
    bMasterSafetyInterlock := TRUE;
ELSIF rResonantImpedance <= (rAlarmZ_HH_Limit - rAlarmZ_Deadband) THEN
    bAlarmZ_HH_Active := FALSE;
END_IF;

(* High Warning *)
IF rResonantImpedance >= rAlarmZ_H_Limit THEN
    bAlarmZ_H_Active := TRUE;
ELSIF rResonantImpedance <= (rAlarmZ_H_Limit - rAlarmZ_Deadband) THEN
    bAlarmZ_H_Active := FALSE;
END_IF;

(* Low Warning *)
IF rResonantImpedance <= rAlarmZ_L_Limit THEN
    bAlarmZ_L_Active := TRUE;
ELSIF rResonantImpedance >= (rAlarmZ_L_Limit + rAlarmZ_Deadband) THEN
    bAlarmZ_L_Active := FALSE;
END_IF;

(* Low-Low Trip (Shorted PZT Stack) *)
IF rResonantImpedance <= rAlarmZ_LL_Limit THEN
    bAlarmZ_LL_Active := TRUE;
    bMasterSafetyInterlock := TRUE;
ELSIF rResonantImpedance >= (rAlarmZ_LL_Limit + rAlarmZ_Deadband) THEN
    bAlarmZ_LL_Active := FALSE;
END_IF;

(* --- 4. FREE AIR BALL (FAB) SPHERICAL DIAMETER SUPERVISION [um] --- *)
IF bEFOFiredSuccess THEN
    rTemp_FABErr := rOpticalFABDiameter_PV;
    
    (* High-High Trip: Gross Oversize Ball (Pad Bridging Hazard) *)
    IF rTemp_FABErr >= rAlarmFAB_HH_Limit THEN
        bAlarmFAB_HH_Active := TRUE;
        bMasterSafetyInterlock := TRUE;
    ELSIF rTemp_FABErr <= (rAlarmFAB_HH_Limit - rAlarmFAB_Deadband) THEN
        bAlarmFAB_HH_Active := FALSE;
    END_IF;
    
    (* High Warning: Oversize Ball *)
    IF rTemp_FABErr >= rAlarmFAB_H_Limit THEN
        bAlarmFAB_H_Active := TRUE;
    ELSIF rTemp_FABErr <= (rAlarmFAB_H_Limit - rAlarmFAB_Deadband) THEN
        bAlarmFAB_H_Active := FALSE;
    END_IF;
    
    (* Low Warning: Undersize Ball *)
    IF rTemp_FABErr <= rAlarmFAB_L_Limit THEN
        bAlarmFAB_L_Active := TRUE;
    ELSIF rTemp_FABErr >= (rAlarmFAB_L_Limit + rAlarmFAB_Deadband) THEN
        bAlarmFAB_L_Active := FALSE;
    END_IF;
    
    (* Low-Low Trip: Missing Ball / Spark Failed (Silicon Crater Hazard) *)
    IF rTemp_FABErr <= rAlarmFAB_LL_Limit THEN
        bAlarmFAB_LL_Active := TRUE;
        bMasterSafetyInterlock := TRUE;
    ELSIF rTemp_FABErr >= (rAlarmFAB_LL_Limit + rAlarmFAB_Deadband) THEN
        bAlarmFAB_LL_Active := FALSE;
    END_IF;
END_IF;

(* --- 5. THERMAL CHUCK BASE PLATE TEMPERATURE SUPERVISION [deg C] --- *)
rTemp_TempErr := rHeaterStageTemp_PV;

IF rTemp_TempErr >= rAlarmTemp_HH_Limit THEN
    bAlarmTemp_HH_Active := TRUE;
    bMasterSafetyInterlock := TRUE;
ELSIF rTemp_TempErr <= (rAlarmTemp_HH_Limit - rAlarmTemp_Deadband) THEN
    bAlarmTemp_HH_Active := FALSE;
END_IF;

IF rTemp_TempErr >= rAlarmTemp_H_Limit THEN
    bAlarmTemp_H_Active := TRUE;
ELSIF rTemp_TempErr <= (rAlarmTemp_H_Limit - rAlarmTemp_Deadband) THEN
    bAlarmTemp_H_Active := FALSE;
END_IF;

IF rTemp_TempErr <= rAlarmTemp_L_Limit THEN
    bAlarmTemp_L_Active := TRUE;
ELSIF rTemp_TempErr >= (rAlarmTemp_L_Limit + rAlarmTemp_Deadband) THEN
    bAlarmTemp_L_Active := FALSE;
END_IF;

IF rTemp_TempErr <= rAlarmTemp_LL_Limit THEN
    bAlarmTemp_LL_Active := TRUE;
    bMasterSafetyInterlock := TRUE;
ELSIF rTemp_TempErr >= (rAlarmTemp_LL_Limit + rAlarmTemp_Deadband) THEN
    bAlarmTemp_LL_Active := FALSE;
END_IF;

(* --- 6. WIRE SPOOL TENSION MONITORING [mN] --- *)
rTemp_TensionErr := rWireSpoolTension_PV;

IF rTemp_TensionErr >= rAlarmTension_HH_Limit THEN
    bAlarmTension_HH_Active := TRUE;
    bMasterSafetyInterlock := TRUE; (* Wire spool jam trip *)
ELSIF rTemp_TensionErr <= (rAlarmTension_HH_Limit - rAlarmTension_Deadband) THEN
    bAlarmTension_HH_Active := FALSE;
END_IF;

IF rTemp_TensionErr >= rAlarmTension_H_Limit THEN
    bAlarmTension_H_Active := TRUE;
ELSIF rTemp_TensionErr <= (rAlarmTension_H_Limit - rAlarmTension_Deadband) THEN
    bAlarmTension_H_Active := FALSE;
END_IF;

IF rTemp_TensionErr <= rAlarmTension_L_Limit THEN
    bAlarmTension_L_Active := TRUE;
ELSIF rTemp_TensionErr >= (rAlarmTension_L_Limit + rAlarmTension_Deadband) THEN
    bAlarmTension_L_Active := FALSE;
END_IF;

IF rTemp_TensionErr <= rAlarmTension_LL_Limit THEN
    bAlarmTension_LL_Active := TRUE;
    bMasterSafetyInterlock := TRUE; (* Wire broken / spool runout trip *)
ELSIF rTemp_TensionErr >= (rAlarmTension_LL_Limit + rAlarmTension_Deadband) THEN
    bAlarmTension_LL_Active := FALSE;
END_IF;
""")

    # -------------------------------------------------------------
    # PHASE 7: 32-BIT BIT-PACKED SERIALIZATION
    # -------------------------------------------------------------
    parts.append("""
(* ==================================================================================================================== *)
(* PHASE 7: 32-BIT BIT-PACKED TELEMETRY & ALARM STATUS SERIALIZATION                                                   *)
(* ==================================================================================================================== *)
(* --- 1. SYSTEM STATUS WORD (dwStatusWord) --- *)
dwStatusWord := 16#00000000;
IF bSystemReady THEN
    dwStatusWord := dwStatusWord OR 16#00000001; (* Bit 0: System Initialized & Ready *)
END_IF;
IF bBondCycleActive THEN
    dwStatusWord := dwStatusWord OR 16#00000002; (* Bit 1: Automatic Wire Cycle Active *)
END_IF;
IF ABS(rPLL_PhaseError) < 2.5 THEN
    dwStatusWord := dwStatusWord OR 16#00000004; (* Bit 2: Ultrasonic PLL Locked (< 2.5 deg) *)
END_IF;
IF bEFOFiredSuccess THEN
    dwStatusWord := dwStatusWord OR 16#00000008; (* Bit 3: EFO Spark Fired Successfully *)
END_IF;
IF bTouchdownDetected THEN
    dwStatusWord := dwStatusWord OR 16#00000010; (* Bit 4: Capillary Touchdown Contact Active *)
END_IF;
IF bWireClampActuator_Cmd THEN
    dwStatusWord := dwStatusWord OR 16#00000020; (* Bit 5: Wire Clamp Solenoid Engaged *)
END_IF;
IF bVisionDiePR_Done THEN
    dwStatusWord := dwStatusWord OR 16#00000040; (* Bit 6: Die Vision PR Alignment Confirmed *)
END_IF;
IF bSubstrateVacuumClamped THEN
    dwStatusWord := dwStatusWord OR 16#00000080; (* Bit 7: Substrate Vacuum Chuck Clamped *)
END_IF;
IF (rHeaterStageTemp_PV >= (rHeaterStageTempSetpoint - 2.5)) AND 
   (rHeaterStageTemp_PV <= (rHeaterStageTempSetpoint + 2.5)) THEN
    dwStatusWord := dwStatusWord OR 16#00000100; (* Bit 8: Thermal Chuck at Setpoint *)
END_IF;
IF nForce_TMRMode = 3 THEN
    dwStatusWord := dwStatusWord OR 16#00000200; (* Bit 9: Force TMR Triplex Mode *)
END_IF;
IF nZ_TMRMode = 3 THEN
    dwStatusWord := dwStatusWord OR 16#00000400; (* Bit 10: Z Displacement TMR Triplex Mode *)
END_IF;
IF nP_TMRMode = 3 THEN
    dwStatusWord := dwStatusWord OR 16#00000800; (* Bit 11: RF Power TMR Triplex Mode *)
END_IF;
IF rIMCFormationIndex >= 90.0 THEN
    dwStatusWord := dwStatusWord OR 16#00001000; (* Bit 12: Intermetallic IMC Formation Complete *)
END_IF;
IF bCycleComplete THEN
    dwStatusWord := dwStatusWord OR 16#00002000; (* Bit 13: Wire Cycle Complete Strobe *)
END_IF;
IF bEStopEmergencyStop THEN
    dwStatusWord := dwStatusWord OR 16#00004000; (* Bit 14: Emergency Stop Circuit Healthy *)
END_IF;
IF NOT bMasterSafetyInterlock THEN
    dwStatusWord := dwStatusWord OR 16#00008000; (* Bit 15: Safety Interlocks Clear *)
END_IF;

(* Encode Active FSM State into Bits 16..29 *)
CASE nBondingState OF
    1:  dwStatusWord := dwStatusWord OR 16#00010000; (* Bit 16: STATE_DIE_ALIGN_VERIFY *)
    2:  dwStatusWord := dwStatusWord OR 16#00020000; (* Bit 17: STATE_WIRE_CLAMP_FEED *)
    3:  dwStatusWord := dwStatusWord OR 16#00040000; (* Bit 18: STATE_EFO_SPARK_BALL_FORMATION *)
    4:  dwStatusWord := dwStatusWord OR 16#00080000; (* Bit 19: STATE_FAB_OPTICAL_INSPECT *)
    5:  dwStatusWord := dwStatusWord OR 16#00100000; (* Bit 20: STATE_RAPID_DESCENT_APPROACH *)
    6:  dwStatusWord := dwStatusWord OR 16#00200000; (* Bit 21: STATE_TOUCHDOWN_DETECTION *)
    7:  dwStatusWord := dwStatusWord OR 16#00400000; (* Bit 22: STATE_ULTRASONIC_SCRUB_BURST_1_BALL *)
    8:  dwStatusWord := dwStatusWord OR 16#00800000; (* Bit 23: STATE_WIRE_LOOP_PROFILE_SHAPING *)
    9:  dwStatusWord := dwStatusWord OR 16#01000000; (* Bit 24: STATE_2ND_BOND_RAPID_DESCENT *)
    10: dwStatusWord := dwStatusWord OR 16#02000000; (* Bit 25: STATE_TOUCHDOWN_DETECTION_2ND *)
    11: dwStatusWord := dwStatusWord OR 16#04000000; (* Bit 26: STATE_ULTRASONIC_SCRUB_BURST_2_CRESCENT *)
    12: dwStatusWord := dwStatusWord OR 16#08000000; (* Bit 27: STATE_WIRE_CLAMP_TEAR_TAIL_FEED *)
    13: dwStatusWord := dwStatusWord OR 16#10000000; (* Bit 28: STATE_CAPILLARY_LIFT_CYCLE_COMPLETE *)
    14: dwStatusWord := dwStatusWord OR 16#20000000; (* Bit 29: STATE_REJECT_WIRE_SNARL_TRIP *)
END_CASE;

IF bAlarmForce_H_Active OR bAlarmFreq_H_Active OR bAlarmZ_H_Active OR bAlarmFAB_H_Active THEN
    dwStatusWord := dwStatusWord OR 16#40000000; (* Bit 30: Process Warning Active *)
END_IF;
IF bMasterSafetyInterlock OR bWireSnarlFault THEN
    dwStatusWord := dwStatusWord OR 16#80000000; (* Bit 31: General Machine Trip Active *)
END_IF;

(* --- 2. ISA-18.2 PROCESS ALARMS WORD (dwAlarmWord1) --- *)
dwAlarmWord1 := 16#00000000;
IF bAlarmForce_HH_Active THEN
    dwAlarmWord1 := dwAlarmWord1 OR 16#00000001; (* Bit 0: Normal Force High-High Trip *)
END_IF;
IF bAlarmForce_H_Active THEN
    dwAlarmWord1 := dwAlarmWord1 OR 16#00000002; (* Bit 1: Normal Force High Warning *)
END_IF;
IF bAlarmFreq_HH_Active THEN
    dwAlarmWord1 := dwAlarmWord1 OR 16#00000004; (* Bit 2: Ultrasonic Frequency Detune HH Trip *)
END_IF;
IF bAlarmFreq_H_Active THEN
    dwAlarmWord1 := dwAlarmWord1 OR 16#00000008; (* Bit 3: Ultrasonic Frequency Detune H Warning *)
END_IF;
IF bAlarmZ_HH_Active THEN
    dwAlarmWord1 := dwAlarmWord1 OR 16#00000010; (* Bit 4: Resonant Impedance High-High Trip *)
END_IF;
IF bAlarmZ_H_Active THEN
    dwAlarmWord1 := dwAlarmWord1 OR 16#00000020; (* Bit 5: Resonant Impedance High Warning *)
END_IF;
IF bAlarmZ_L_Active THEN
    dwAlarmWord1 := dwAlarmWord1 OR 16#00000040; (* Bit 6: Resonant Impedance Low Warning *)
END_IF;
IF bAlarmZ_LL_Active THEN
    dwAlarmWord1 := dwAlarmWord1 OR 16#00000080; (* Bit 7: Resonant Impedance Low-Low Trip *)
END_IF;
IF bAlarmFAB_HH_Active THEN
    dwAlarmWord1 := dwAlarmWord1 OR 16#00000100; (* Bit 8: FAB Ball Diameter Oversize HH Trip *)
END_IF;
IF bAlarmFAB_H_Active THEN
    dwAlarmWord1 := dwAlarmWord1 OR 16#00000200; (* Bit 9: FAB Ball Diameter Large Warning *)
END_IF;
IF bAlarmFAB_L_Active THEN
    dwAlarmWord1 := dwAlarmWord1 OR 16#00000400; (* Bit 10: FAB Ball Diameter Undersize Warning *)
END_IF;
IF bAlarmFAB_LL_Active THEN
    dwAlarmWord1 := dwAlarmWord1 OR 16#00000800; (* Bit 11: FAB Missing Ball Low-Low Trip *)
END_IF;
IF bAlarmTemp_HH_Active THEN
    dwAlarmWord1 := dwAlarmWord1 OR 16#00001000; (* Bit 12: Substrate Chuck Temp High-High Trip *)
END_IF;
IF bAlarmTemp_H_Active THEN
    dwAlarmWord1 := dwAlarmWord1 OR 16#00002000; (* Bit 13: Substrate Chuck Temp High Warning *)
END_IF;
IF bAlarmTemp_L_Active THEN
    dwAlarmWord1 := dwAlarmWord1 OR 16#00004000; (* Bit 14: Substrate Chuck Temp Low Warning *)
END_IF;
IF bAlarmTemp_LL_Active THEN
    dwAlarmWord1 := dwAlarmWord1 OR 16#00008000; (* Bit 15: Substrate Chuck Temp Low-Low Trip *)
END_IF;
IF bAlarmTension_HH_Active THEN
    dwAlarmWord1 := dwAlarmWord1 OR 16#00010000; (* Bit 16: Spool Wire Tension High-High Jam Trip *)
END_IF;
IF bAlarmTension_H_Active THEN
    dwAlarmWord1 := dwAlarmWord1 OR 16#00020000; (* Bit 17: Wire Tension High Warning *)
END_IF;
IF bAlarmTension_L_Active THEN
    dwAlarmWord1 := dwAlarmWord1 OR 16#00040000; (* Bit 18: Wire Tension Low Warning (Loose Wire) *)
END_IF;
IF bAlarmTension_LL_Active THEN
    dwAlarmWord1 := dwAlarmWord1 OR 16#00080000; (* Bit 19: Wire Tension Low-Low Wire Break Trip *)
END_IF;
IF bWireSnarlFault THEN
    dwAlarmWord1 := dwAlarmWord1 OR 16#00100000; (* Bit 20: Wire Tail Snarl or Pull Fault *)
END_IF;
IF bEFOSparkMissFlag THEN
    dwAlarmWord1 := dwAlarmWord1 OR 16#00200000; (* Bit 21: EFO High-Voltage Arc Open Misfire *)
END_IF;
IF bEFOSparkClumpFlag THEN
    dwAlarmWord1 := dwAlarmWord1 OR 16#00400000; (* Bit 22: EFO Short-Circuit Clump Discharge *)
END_IF;
IF nBondingState = 6 AND rStateTimer_ms >= 5.0 THEN
    dwAlarmWord1 := dwAlarmWord1 OR 16#00800000; (* Bit 23: Non-Stick on Pad (NSOP) Touchdown Timeout *)
END_IF;
IF nBondingState = 10 AND rStateTimer_ms >= 4.5 THEN
    dwAlarmWord1 := dwAlarmWord1 OR 16#01000000; (* Bit 24: Non-Stick on Lead (NSOL) Crescent Timeout *)
END_IF;
IF bWireSpoolRunoutSensor THEN
    dwAlarmWord1 := dwAlarmWord1 OR 16#02000000; (* Bit 25: Wire Spool Exhausted (Runout Trip) *)
END_IF;
IF NOT bSubstrateVacuumClamped AND bBondCycleActive THEN
    dwAlarmWord1 := dwAlarmWord1 OR 16#04000000; (* Bit 26: Substrate Chuck Vacuum Lost in Cycle *)
END_IF;
IF NOT bVisionDiePR_Done AND bAutoCycleStart THEN
    dwAlarmWord1 := dwAlarmWord1 OR 16#08000000; (* Bit 27: PR Vision Die Pattern Recognition Failed *)
END_IF;
IF NOT bEStopEmergencyStop THEN
    dwAlarmWord1 := dwAlarmWord1 OR 16#10000000; (* Bit 28: Hardware Emergency Stop Button Pressed *)
END_IF;
IF bMasterSafetyInterlock THEN
    dwAlarmWord1 := dwAlarmWord1 OR 16#80000000; (* Bit 31: Global Interlock Active *)
END_IF;

(* --- 3. HARDWARE & SENSOR TMR FAULT WORD (dwAlarmWord2) --- *)
dwAlarmWord2 := 16#00000000;
IF bForce_CH1_Fault THEN
    dwAlarmWord2 := dwAlarmWord2 OR 16#00000001; (* Bit 0: Normal Force Transducer CH1 Fault *)
END_IF;
IF bForce_CH2_Fault THEN
    dwAlarmWord2 := dwAlarmWord2 OR 16#00000002; (* Bit 1: Normal Force Transducer CH2 Fault *)
END_IF;
IF bForce_CH3_Fault THEN
    dwAlarmWord2 := dwAlarmWord2 OR 16#00000004; (* Bit 2: Normal Force Transducer CH3 Fault *)
END_IF;
IF nForce_TMRMode = 2 THEN
    dwAlarmWord2 := dwAlarmWord2 OR 16#00000008; (* Bit 3: Force TMR Degraded to Duplex *)
END_IF;
IF nForce_TMRMode = 1 THEN
    dwAlarmWord2 := dwAlarmWord2 OR 16#00000010; (* Bit 4: Force TMR Degraded to Simplex *)
END_IF;
IF nForce_TMRMode = 0 THEN
    dwAlarmWord2 := dwAlarmWord2 OR 16#00000020; (* Bit 5: Force TMR Complete Channel Failure Trip *)
END_IF;

IF bZ_CH1_Fault THEN
    dwAlarmWord2 := dwAlarmWord2 OR 16#00000040; (* Bit 6: Z Laser Vibrometer CH1 Fault *)
END_IF;
IF bZ_CH2_Fault THEN
    dwAlarmWord2 := dwAlarmWord2 OR 16#00000080; (* Bit 7: Z Laser Vibrometer CH2 Fault *)
END_IF;
IF bZ_CH3_Fault THEN
    dwAlarmWord2 := dwAlarmWord2 OR 16#00000100; (* Bit 8: Z Laser Vibrometer CH3 Fault *)
END_IF;
IF nZ_TMRMode = 2 THEN
    dwAlarmWord2 := dwAlarmWord2 OR 16#00000200; (* Bit 9: Z Displacement TMR Degraded to Duplex *)
END_IF;
IF nZ_TMRMode = 1 THEN
    dwAlarmWord2 := dwAlarmWord2 OR 16#00000400; (* Bit 10: Z Displacement TMR Degraded to Simplex *)
END_IF;
IF nZ_TMRMode = 0 THEN
    dwAlarmWord2 := dwAlarmWord2 OR 16#00000800; (* Bit 11: Z Displacement Complete Failure Trip *)
END_IF;

IF bP_CH1_Fault THEN
    dwAlarmWord2 := dwAlarmWord2 OR 16#00001000; (* Bit 12: RF Ultrasonic Power Sensor CH1 Fault *)
END_IF;
IF bP_CH2_Fault THEN
    dwAlarmWord2 := dwAlarmWord2 OR 16#00002000; (* Bit 13: RF Ultrasonic Power Sensor CH2 Fault *)
END_IF;
IF bP_CH3_Fault THEN
    dwAlarmWord2 := dwAlarmWord2 OR 16#00004000; (* Bit 14: RF Ultrasonic Power Sensor CH3 Fault *)
END_IF;
IF nP_TMRMode = 2 THEN
    dwAlarmWord2 := dwAlarmWord2 OR 16#00008000; (* Bit 15: Power TMR Degraded to Duplex *)
END_IF;
IF nP_TMRMode = 1 THEN
    dwAlarmWord2 := dwAlarmWord2 OR 16#00010000; (* Bit 16: Power TMR Degraded to Simplex *)
END_IF;
IF nP_TMRMode = 0 THEN
    dwAlarmWord2 := dwAlarmWord2 OR 16#00020000; (* Bit 17: Power TMR Complete Failure Trip *)
END_IF;

IF rPiezoDriveVoltage_Cmd >= rMaxPiezoVoltage THEN
    dwAlarmWord2 := dwAlarmWord2 OR 16#00040000; (* Bit 18: Piezo Driver Positive Saturation *)
END_IF;
IF rPiezoDriveVoltage_Cmd <= rMinPiezoVoltage THEN
    dwAlarmWord2 := dwAlarmWord2 OR 16#00080000; (* Bit 19: Piezo Driver Negative Saturation *)
END_IF;
IF rVCMDriveCurrent_Cmd >= rMaxVCMCurrent OR rVCMDriveCurrent_Cmd <= rMinVCMCurrent THEN
    dwAlarmWord2 := dwAlarmWord2 OR 16#00100000; (* Bit 20: Voice Coil Driver Current Saturation *)
END_IF;
IF rUltrasonicAmplitude_Cmd >= rMaxUltrasonicAmp THEN
    dwAlarmWord2 := dwAlarmWord2 OR 16#00200000; (* Bit 21: Ultrasonic Generator Output Saturation *)
END_IF;
IF rCycleTimer_ms >= 85.0 THEN
    dwAlarmWord2 := dwAlarmWord2 OR 16#00400000; (* Bit 22: Wire Cycle Execution Overrun (> 85 ms) *)
END_IF;
IF bManualJogZ THEN
    dwAlarmWord2 := dwAlarmWord2 OR 16#00800000; (* Bit 23: Manual Maintenance Jog Mode Active *)
END_IF;
IF diWireCounter > 1000000 THEN
    dwAlarmWord2 := dwAlarmWord2 OR 16#01000000; (* Bit 24: Capillary Tool Wear Replacement Due *)
END_IF;
IF bAlarmForce_HH_Active OR bAlarmFreq_HH_Active OR bAlarmZ_HH_Active OR bAlarmFAB_HH_Active THEN
    dwAlarmWord2 := dwAlarmWord2 OR 16#80000000; (* Bit 31: Safety Shutdown Active *)
END_IF;
""")

    # -------------------------------------------------------------
    # FOOTER: END_FUNCTION_BLOCK
    # -------------------------------------------------------------
    parts.append("""
END_FUNCTION_BLOCK
""")

    code = "".join(parts)
    return code

if __name__ == "__main__":
    code = build_code()
    print(f"Generated code length: {len(code)} characters")
