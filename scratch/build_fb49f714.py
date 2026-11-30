# -*- coding: utf-8 -*-
"""
Builder script for FB_Automotive_EV_4680Cell_WindingTabWelding
Domain: Automotive & Commercial Vehicles (EV Battery Manufacturing)
System: High-Speed Continuous Cylindrical 4680 Battery Cell Electrode Winding,
        Laser Tab Slitting, and Multi-Point Ultrasonic Busbar Fusion System.
"""

import sys
import os
import json
import uuid

def generate_iec_st():
    parts = []

    # -------------------------------------------------------------------------
    # 1. HEADER
    # -------------------------------------------------------------------------
    header = """FUNCTION_BLOCK FB_Automotive_EV_4680Cell_WindingTabWelding
(*
 ====================================================================================================================
  CYBER-PHYSICAL SYSTEM ARCHITECTURAL SPECIFICATION & PRODUCTION BENCHMARK
 ====================================================================================================================
  System: High-Speed Continuous Cylindrical 4680 Battery Cell Electrode Winding,
          Flying Laser Tab Slitting, and Multi-Point Ultrasonic Busbar Fusion System
  Domain: Automotive & Commercial Vehicles / Electric Vehicle (EV) Battery Gigafactory Automation
  Author: Lumina Synthetic Data Architect (V7 Max-Persona: 75+ Years Principal Automation Fellow & CPS Chair)
  Standards: IEC 61131-3 3rd Edition / OMAC PackML TR88.00.02-2022 / ISO 13849-1 (PL e, Cat 4) / ISA-18.2 Alarm Mgmt
  Metrology & Reliability: IPC-A-610 Class 3 / 2oo3 Triple Modular Redundancy (TMR) / Bumpless Degradation Architecture
 ====================================================================================================================

  1. FIRST-PRINCIPLES CYBER-PHYSICAL WEB TENSION & MANDREL INERTIA MECHANICS:
     The 4680 cylindrical cell Jellyroll winding process concurrently draws four micro-thin continuous webs:
       (a) Anode current collector foil (copper, thickness = 6.0 [um] to 8.0 [um], double-side graphite/silicon coated)
       (b) Cathode current collector foil (aluminum, thickness = 12.0 [um] to 15.0 [um], double-side NMC/LFP coated)
       (c) Dual microporous polyolefin separator webs (thickness = 9.0 [um] to 12.0 [um], ceramic boehmite coated)
     
     Continuity of web strain and dynamic elasticity over unsupported span length L_0 [m]:
       d/dt (T(t)) = (E * A_web / L_0) * (v_spindle(t) - v_feed(t)) + (v_feed(t) / L_0) * (T_infeed(t) - T(t))
     where:
       T(t)      = Continuous web tension [N]
       E         = Composite Young's elastic modulus of electrode substrate [N/mm2]
       A_web     = Web cross-sectional area (width * thickness) [mm2]
       v_spindle = Instantaneous linear surface speed at the winding mandrel nip [m/s]
       v_feed    = Infeed traction feedroller peripheral linear speed [m/s]
       
     Dynamic Dancer Mass-Spring-Damper Balancer with Proportional Pneumatic Biasing:
       m_d * d2/dt2 (y_d) + c_d * d/dt (y_d) + k_d * y_d = 2.0 * T(t) * cos(alpha / 2.0) - A_cyl * P_pneumatic(t)
     where:
       m_d     = Moving mass of dancer arm assembly [kg]
       c_d     = Viscous mechanical damping coefficient [N*s/mm]
       k_d     = Counterbalance spring stiffness [N/mm]
       y_d     = Dancer arm vertical deflection from calibrated neutral datum [mm]
       alpha   = Web wrap angle around dancer roller [rad]
       A_cyl   = Effective piston bore area of low-friction pneumatic cylinder [mm2]
       P_pneum = Proportional pneumatic counter-pressure command [bar]

     Variable Mandrel Winding Radius & Spindle Inertia Evolution:
       R_wound(t) = sqrt( R_core^2 + (2.0 / pi) * sum_{i=1..N_layers} (t_eff_layer * L_wound_layer) )
       J_spindle(t) = J_core + 0.5 * pi * rho_eff * W_web * ( R_wound(t)^4 - R_core^4 )
     Electromechanical Spindle Motor Dynamics:
       J_spindle(t) * d/dt (omega_spindle) + b_m * omega_spindle = K_t * i_q - R_wound(t) * T_voted(t)
     where:
       omega_spindle = Spindle mandrel angular velocity [rad/s]
       K_t           = Permanent magnet AC servo motor torque constant [Nm/A]
       i_q           = Quadrature vector current command [A]
       T_voted       = 2oo3 TMR voted web tension feedback [N]

  2. 4x4 DISCRETE STATE-SPACE FORMULATION (Sampling Period Ts = 0.001 [s] / 1.0 [kHz] Deterministic Task):
     State Vector x = [x1, x2, x3, x4]^T:
       x1: Anode/Cathode composite web tension deviation error: Delta_T = T_voted - T_setpoint [N]
       x2: Spindle mandrel surface linear speed tracking error: Delta_v = v_surface - v_target [m/s]
       x3: Dancer arm mechanical displacement from zero datum: Delta_y_dancer [mm]
       x4: Separator-to-electrode web lateral alignment offset: Delta_z_edge [um]

     Control Input Vector u = [u1, u2, u3, u4]^T:
       u1: Spindle AC servo electromagnetic torque command: Tau_spindle [Nm]
       u2: Dancer pneumatic regulator proportional back-pressure command: P_dancer [bar]
       u3: Web Edge Position Control (EPC) steering cylinder linear servo velocity: v_epc [mm/s]
       u4: High-speed flying laser galvanometer tracking velocity compensation: v_galvo_lead [m/s]

     State Equations:
       x[k+1] = A_d * x[k] + B_d * u[k]
       y[k]   = C_d * x[k] + D_d * u[k]
     Observer Innovation Residual:
       e[k]   = y_meas[k] - y_pred[k]
       x_est[k] = x[k] + L_obs * e[k]

  3. RECEDING-HORIZON MODEL PREDICTIVE CONTROL (MPC) WITH PROJECTED GRADIENT DESCENT (PGD):
     Objective Cost Functional over Prediction Horizon Np = 5 and Control Horizon Nc = 3:
       J = sum_{j=1..Np} ((x_{k+j} - x_ref)^T * Q * (x_{k+j} - x_ref))
         + sum_{j=0..Nc-1} (u_{k+j}^T * R * u_{k+j} + Delta_u_{k+j}^T * S * Delta_u_{k+j})
         + (x_{k+Np} - x_ref)^T * P * (x_{k+Np} - x_ref)
     Backward Adjoint Costate Vector Recursion:
       lambda_{Np} = 2.0 * P * (x_{k+Np} - x_ref)
       lambda_j    = 2.0 * Q * (x_{k+j} - x_ref) + A_d^T * lambda_{j+1},  j in {Np-1, ..., 1}
     Cost Functional Gradient with Respect to Control Sequence:
       nabla_{u_j} J = 2.0 * R * u_{k+j} + 2.0 * S * (u_{k+j} - u_{k+j-1}) + B_d^T * lambda_{j+1}
     Projected Slew Rate and Hard Actuator Clamping:
       u^{iter+1}_{k+j} = max( u_min, min( u_max, u^{iter}_{k+j} - alpha_step * nabla_{u_j} J ) )
       slew_limit: |u^{iter+1}_{k+j} - u_{k+j-1}| <= Delta_u_max

  4. 2oo3 TRIPLE MODULAR REDUNDANCY (TMR) ARCHITECTURE:
     Three independent sensor triads are integrated for safety-critical metrology:
       Zone 1: Load Cells for Web Tension (LC_A, LC_B, LC_C) [N]
       Zone 2: Laser Micrometers for Web Edge Lateral Overhang (EdgeLaser_A, EdgeLaser_B, EdgeLaser_C) [um]
       Zone 3: PZT Ultrasonic Horn Resonance Tracking Transducers (HornRes_A, HornRes_B, HornRes_C) [kHz]
     Discrepancy timers monitor pairwise deviations |S_i - S_j| > Delta_thresh for tau_discrepancy duration.
     Bumpless Degradation Progression: Triplex (Median) -> Duplex (Average) -> Simplex (Fallback) -> Safe Trip (Pl e).

  5. HIGH-SPEED FLYING LASER TAB NOTCHING & ULTRASONIC MULTI-POINT BUSBAR FUSION:
     - On-the-fly continuous laser cutting of shingled current-collector tabs at line speeds up to 15.0 [m/s]
     - Closed-loop galvo beam positioning with feedforward lead-lag trajectory generator
     - 20.0 [kHz] high-power ultrasonic acoustic fusion of 40+ micro-foil layers to cylindrical busbar ring
     - True-power dynamic energy director integration: E_weld = integral( V_horn(t) * I_horn(t) * cos(phi) dt )
     - Real-time electromechanical impedance envelope monitoring: Z_horn = V_rms / I_rms
     - 4-wire Kelvin sub-micro-ohm resistance verification post-fusion.

  6. OMAC PACKML 14-STAGE DETERMINISTIC FINITE STATE MACHINE & ISA-18.2 ALARMS:
     Deterministic states from Reel Preparation, Threading, Tension Synchronized Ramp, High-Speed Continuous Winding,
     Flying Tab Slitting, Metrology Overhang Inspection, Mandrel Extraction, Ultrasonic Fusion, to Quality Discharge.
     Tiered ISA-18.2 Alarms (HH, H, L, LL) with calibrated deadband hysteresis and 32-bit packed status registers.
 ====================================================================================================================
*)
"""
    parts.append(header)

    # -------------------------------------------------------------------------
    # 2. VAR_INPUT
    # -------------------------------------------------------------------------
    var_input = """VAR_INPUT
    (* Master Supervisory Execution & Safety Interlocks *)
    bExecute                            : BOOL;     (* Master Function Block cyclic execution trigger [binary] *)
    bReset                              : BOOL;     (* System trip fault, alarm latch, and observer reset [binary] *)
    bAutoMode                           : BOOL;     (* PackML automatic continuous gigafactory cell winding mode [binary] *)
    bEmergencyStop                      : BOOL;     (* Cat 4 / PL e dual-channel hardware safety circuit healthy [binary] *)
    bAcknowledgeAlarms                  : BOOL;     (* Operator HMI alarm acknowledgement command [binary] *)

    (* Mandrel Spindle Kinematics & Thermal Feedback *)
    rSpindleEncoder_Pos_deg             : REAL;     (* Mandrel optical resolver angular position [0.0..360.0 deg] *)
    rSpindleEncoder_Vel_rpm             : REAL;     (* Mandrel rotary servo tachometer velocity [-500.0..6000.0 rpm] *)
    rSpindleSurface_Vel_mps             : REAL;     (* Actual calculated web surface line speed at mandrel nip [0.0..20.0 m/s] *)
    rTargetWindingSpeed_mps             : REAL;     (* Nominal production winding cruising line speed setpoint [0.0..18.0 m/s] *)
    rMandrelCoreRadius_mm               : REAL;     (* Bare mandrel core radius datum [mm] *)
    rSpindleBearingTemp_degC            : REAL;     (* Mandrel high-speed ceramic bearing temperature [0.0..120.0 deg C] *)
    rElectrodeCoilSupply_Vel_mps        : REAL;     (* Upstream active unwind dancer feedroller line speed [m/s] *)

    (* Zone 1: Web Tension Sensors (2oo3 Triple Modular Redundancy Array) *)
    rWebTension_LC_A                    : REAL;     (* Web tension load cell transducer Channel A [0.0..80.0 N] *)
    rWebTension_LC_B                    : REAL;     (* Web tension load cell transducer Channel B [0.0..80.0 N] *)
    rWebTension_LC_C                    : REAL;     (* Web tension load cell transducer Channel C [0.0..80.0 N] *)
    rTensionSetpoint_N                  : REAL;     (* Closed-loop target web tension setpoint [10.0..50.0 N] *)

    (* Dancer Arm Deflection & Pneumatic Counter-Balance *)
    rDancerArmDeflection_mm             : REAL;     (* Linear variable differential transformer (LVDT) dancer position [-50.0..+50.0 mm] *)
    rDancerPneumaticPressure_bar        : REAL;     (* Dancer counterbalance pneumatic cylinder chamber pressure [0.0..10.0 bar] *)

    (* Zone 2: Separator Web Lateral Edge Alignment (2oo3 TMR Laser Micrometer Array) *)
    rSeparatorEdgeOffset_A_um           : REAL;     (* High-resolution laser micrometer edge offset Channel A [-500.0..+500.0 um] *)
    rSeparatorEdgeOffset_B_um           : REAL;     (* High-resolution laser micrometer edge offset Channel B [-500.0..+500.0 um] *)
    rSeparatorEdgeOffset_C_um           : REAL;     (* High-resolution laser micrometer edge offset Channel C [-500.0..+500.0 um] *)
    rAnodeFoilEdgeOffset_um             : REAL;     (* Anode copper current collector foil lateral edge position [-300.0..+300.0 um] *)
    rCathodeFoilEdgeOffset_um           : REAL;     (* Cathode aluminum current collector foil lateral edge position [-300.0..+300.0 um] *)

    (* High-Speed Flying Laser Tab Slitter & Galvo Scanner Feedback *)
    rLaserBeamPower_Actual_W            : REAL;     (* Multi-kilowatt single-mode fiber laser optical power feedback [0.0..500.0 W] *)
    rLaserGalvoX_Pos_mm                 : REAL;     (* Dynamic flying optical galvanometer X-axis position [-50.0..+50.0 mm] *)
    rLaserGalvoY_Pos_mm                 : REAL;     (* Dynamic flying optical galvanometer Y-axis position [-50.0..+50.0 mm] *)
    rLaserAssistGasPressure_bar         : REAL;     (* Coaxial nitrogen/argon tab cutting assist gas line pressure [0.0..25.0 bar] *)
    bLaserEmissionReady                 : BOOL;     (* Laser source warm, interlocks closed, and ready for high-speed pulse [binary] *)

    (* Zone 3: PZT Ultrasonic Horn Resonance & Fusion Transducers (2oo3 TMR Array) *)
    rHornResonanceFreq_A_kHz            : REAL;     (* PZT piezo ultrasonic horn resonance tracker Channel A [18.0..22.0 kHz] *)
    rHornResonanceFreq_B_kHz            : REAL;     (* PZT piezo ultrasonic horn resonance tracker Channel B [18.0..22.0 kHz] *)
    rHornResonanceFreq_C_kHz            : REAL;     (* PZT piezo ultrasonic horn resonance tracker Channel C [18.0..22.0 kHz] *)
    rUltrasonicActivePower_W            : REAL;     (* Ultrasonic acoustic generator delivered active electrical power [0.0..4000.0 W] *)
    rHornAcousticImpedance_Ohm          : REAL;     (* Dynamic dynamic electromechanical impedance magnitude [0.0..500.0 Ohm] *)
    rWeldActuatorDownforce_kN           : REAL;     (* Hydraulic/servo weld press normal clamp downforce load [0.0..5.0 kN] *)
    rAnvilLinearPosition_mm             : REAL;     (* Multi-point welding anvil carriage vertical displacement [0.0..100.0 mm] *)

    (* High-Precision In-Line Quality Metrology Feedback *)
    rLineScanCameraOverhang_um          : REAL;     (* Sub-pixel optical vision electrode-to-separator overhang error [0.0..250.0 um] *)
    rFourWireKelvinResistance_uOhm      : REAL;     (* 4-wire micro-ohmmeter fusion joint electrical contact resistance [0.0..200.0 uOhm] *)
    rWeldShearPullForce_N               : REAL;     (* In-situ non-destructive acoustic weld shear mechanical test load [0.0..500.0 N] *)

    (* Discrete Electro-Pneumatic Machine Handshakes & Interlocks *)
    bReelChuckClamped                   : BOOL;     (* Pneumatic expansion chuck core reel clamp confirmed engaged [binary] *)
    bTapeApplicatorReady                : BOOL;     (* Jellyroll terminating mylar insulation tape mechanism ready [binary] *)
    bCoreMandrelCollapsed               : BOOL;     (* Mandrel collapsible segmented core retracted for ejection [binary] *)
    bJellyrollGripperLatched            : BOOL;     (* Robotic pick-and-place transfer gripper securely latched [binary] *)
    bDownstreamCanLineReady             : BOOL;     (* Downstream 4680 steel can insertion line ready for cell transfer [binary] *)
END_VAR
"""
    parts.append(var_input)

    # -------------------------------------------------------------------------
    # 3. VAR_OUTPUT
    # -------------------------------------------------------------------------
    var_output = """VAR_OUTPUT
    (* Process Execution Status & Machine Handshakes *)
    bBusy                               : BOOL;     (* Function Block active execution and cell winding cycle in progress [binary] *)
    bDone                               : BOOL;     (* Single 4680 battery cell winding, slitting, and fusion cycle completed [binary] *)
    bError                              : BOOL;     (* Critical safety, process trip, or hardware interlock shutdown active [binary] *)
    bJellyrollConforming                : BOOL;     (* Completed 4680 cell meets all metrology, tension, and weld criteria [binary] *)
    bJellyrollReject                    : BOOL;     (* Cell flagged out-of-spec: automatically routed to quarantine reject bin [binary] *)
    bEmergencyStopLatched               : BOOL;     (* Safety relay tripped, emergency stop latched in safe state [binary] *)

    (* Dynamic Closed-Loop Actuator Control Commands *)
    rSpindleServo_TorqueCmd_Nm          : REAL;     (* Mandrel AC synchronous servo drive instantaneous torque reference [-60.0..+60.0 Nm] *)
    rSpindleServo_VelocityCmd_rpm       : REAL;     (* Mandrel AC servo drive rotary velocity setpoint [0.0..6000.0 rpm] *)
    rDancerPneumatic_PressureCmd_bar    : REAL;     (* Proportional electro-pneumatic regulator output pressure command [0.0..8.0 bar] *)
    rEPC_SteeringMotor_VelCmd_mms       : REAL;     (* Web edge steering cylinder stepper/servo velocity command [-150.0..+150.0 mm/s] *)
    rLaserNotchTrigger_Duty_pct         : REAL;     (* High-speed flying laser source Q-switch PWM excitation duty [0.0..100.0 %] *)
    rLaserGalvo_X_Cmd_mm                : REAL;     (* Flying galvanometer optical scan head dynamic X command [-45.0..+45.0 mm] *)
    rLaserGalvo_Y_Cmd_mm                : REAL;     (* Flying galvanometer optical scan head dynamic Y command [-45.0..+45.0 mm] *)
    rUltrasonicGenerator_PowerCmd_pct   : REAL;     (* Ultrasonic acoustic generator active power setpoint [0.0..100.0 %] *)
    rUltrasonicHorn_FreqSetpoint_kHz    : REAL;     (* Phase-locked loop (PLL) tracking acoustic resonance frequency [19.0..21.0 kHz] *)
    rWeldCylinder_DownforceCmd_kN       : REAL;     (* Multi-point welding press proportional downforce clamp command [0.0..4.5 kN] *)
    bSeparatorCutter_Trigger            : BOOL;     (* High-speed pneumatic guillotine separator web shear cut trigger [binary] *)
    bTapeApplicator_Trigger             : BOOL;     (* Jellyroll terminating mylar adhesive tape wrap actuator trigger [binary] *)
    bMandrelCollapse_Actuator           : BOOL;     (* Mandrel collapsible segmented core pneumatic solenoid valve command [binary] *)
    rJellyrollTransfer_VelocityCmd_mms  : REAL;     (* Jellyroll transfer gantry pick-and-place carriage velocity [0.0..1200.0 mm/s] *)

    (* Real-Time Voted Metrology & Evaluation Measurements *)
    rMeasured_WebTension_Voted_N        : REAL;     (* 2oo3 TMR voted instantaneous composite web tension [0.0..75.0 N] *)
    rMeasured_EdgeOffset_Voted_um       : REAL;     (* 2oo3 TMR voted separator lateral edge alignment deviation [-400.0..+400.0 um] *)
    rMeasured_HornResonance_Voted_kHz   : REAL;     (* 2oo3 TMR voted ultrasonic horn acoustic resonance frequency [18.5..21.5 kHz] *)
    rEvaluated_ElectrodeOverhang_um     : REAL;     (* Continuous line-scan vision calculated cathode/anode overhang [0.0..200.0 um] *)
    rEvaluated_WeldEnergy_Joules        : REAL;     (* Integrated true acoustic weld energy delivered to cell busbar joint [0.0..2500.0 J] *)
    rEvaluated_WeldImpedance_Ohm        : REAL;     (* Final acoustic dynamic impedance magnitude at fusion completion [0.0..400.0 Ohm] *)
    rEvaluated_TabWeldResistance_uOhm   : REAL;     (* 4-wire Kelvin sub-micro-ohm DC resistance measurement [0.0..180.0 uOhm] *)
    rEvaluated_WeldShearForce_N         : REAL;     (* Calculated in-situ non-destructive weld shear strength estimate [0.0..450.0 N] *)
    rCurrentJellyrollLength_m           : REAL;     (* Accumulated total wound electrode and separator web length [0.0..12.5 m] *)
    rCurrentWoundDiameter_mm            : REAL;     (* Instantaneous calculated cylindrical jellyroll outer diameter [15.0..48.0 mm] *)

    (* Supervisory Diagnostic Registers & Bit-Packed Status Words *)
    dwStatusWord                        : DWORD;    (* Bit-packed 32-bit machine system state, interlock & ready word [bitfield] *)
    dwPackML_StatusWord                 : DWORD;    (* Bit-packed 32-bit PackML operational state and transition register [bitfield] *)
    dwAlarmWord1                        : DWORD;    (* Bit-packed 32-bit ISA-18.2 primary process trips (Alarms 0 to 31) [bitfield] *)
    dwAlarmWord2                        : DWORD;    (* Bit-packed 32-bit ISA-18.2 secondary & metrology trips (Alarms 32 to 63) [bitfield] *)

    (* Production Throughput & Cycle Time Telemetry *)
    nActiveState                        : INT;      (* Active PackML operational state numeric index (0 to 14) [enum] *)
    nCycleCellCount_Total               : DINT;     (* Cumulative total 4680 battery cells processed by winding cell [count] *)
    nCycleCellCount_Passed              : DINT;     (* Cumulative conforming Class 3 4680 cells discharged to can line [count] *)
    nCycleCellCount_Rejected            : DINT;     (* Cumulative out-of-spec 4680 cells diverted to scrap bin [count] *)
    rCycleTime_Current_s                : REAL;     (* Current cell winding, tab slitting, and fusion elapsed time [0.0..30.0 s] *)
    rCycleTime_LastCompleted_s          : REAL;     (* Duration of last successfully completed 4680 cell cycle [0.0..30.0 s] *)
END_VAR
"""
    parts.append(var_output)

    # -------------------------------------------------------------------------
    # 4. VAR (Internal Variables)
    # -------------------------------------------------------------------------
    var_internal = """VAR
    (* Execution State & Clock Tick Management *)
    bInitialized                        : BOOL := FALSE; (* First-scan deterministic matrix & variable initialization latch [binary] *)
    rScanTime_s                         : REAL := 0.001; (* Deterministic real-time PLC task scan cycle time (1.0 [ms] / 1000 [Hz]) [s] *)
    rCycleTimer_Internal                : REAL := 0.0;   (* Internal cell cycle execution stopwatch accumulator [s] *)
    rStateTimer_Internal                : REAL := 0.0;   (* Internal PackML active state dwell time accumulator [s] *)

    (* Physical Constants of 4680 Cell Materials *)
    rAnodeFoilThickness_m               : REAL := 0.000008;  (* Anode copper substrate foil thickness = 8.0 [um] [m] *)
    rCathodeFoilThickness_m             : REAL := 0.000015;  (* Cathode aluminum substrate foil thickness = 15.0 [um] [m] *)
    rSeparatorThickness_m               : REAL := 0.000010;  (* Ceramic coated polyolefin separator thickness = 10.0 [um] [m] *)
    rAnodeCoatingThickness_m            : REAL := 0.000120;  (* Graphite/silicon double-side dry active material coating [m] *)
    rCathodeCoatingThickness_m          : REAL := 0.000110;  (* NMC811 double-side dry active material coating [m] *)
    rEffectiveLayerThickness_m          : REAL := 0.000263;  (* Total cumulative 4-layer thickness per wound wrap [m] *)
    rBareMandrelRadius_m                : REAL := 0.004000;  (* Mandrel core radius = 4.0 [mm] = 0.004 [m] [m] *)
    rTargetJellyrollRadius_m            : REAL := 0.022750;  (* Final nominal 4680 jellyroll outer radius = 22.75 [mm] [m] *)
    rTargetWoundLength_m                : REAL := 7.850000;  (* Total nominal wound web length for 4680 format = 7.85 [m] [m] *)
    rCompositeWebWidth_m                : REAL := 0.078000;  (* Active electrode coated web width = 78.0 [mm] = 0.078 [m] [m] *)
    rCopperDensity_kgm3                 : REAL := 8960.0;    (* Copper current collector mass density [kg/m3] *)
    rAluminumDensity_kgm3               : REAL := 2700.0;    (* Aluminum current collector mass density [kg/m3] *)
    rEffectiveWebDensity_kgm3           : REAL := 2450.0;    (* Volumetric mean coated electrode web pack density [kg/m3] *)
    rBareMandrelInertia_kgm2            : REAL := 0.000285;  (* Bare rotary mandrel mechanical rotational inertia [kg*m2] *)

    (* Kinematics & Web Tracking Intermediate Registers *)
    rCalculated_WoundRadius_m           : REAL := 0.004000;  (* Dynamic calculated jellyroll radius R(t) [m] *)
    rCalculated_SpindleInertia_kgm2     : REAL := 0.000285;  (* Dynamic calculated spindle mass moment of inertia J(t) [kg*m2] *)
    rCalculated_SurfaceVel_mps          : REAL := 0.0;       (* Dynamic linear surface speed at web attachment nip [m/s] *)
    rCalculated_WoundLength_m           : REAL := 0.0;       (* Total cumulative web length wound on core [m] *)
    rMandrelAngularVel_rads             : REAL := 0.0;       (* Spindle rotary angular velocity omega [rad/s] *)
    rLayerCounter                       : DINT := 0;         (* Instantaneous wrap turn counter [count] *)
    rSpindleAnglePrev_deg               : REAL := 0.0;       (* Previous cycle resolver angular position [deg] *)

    (* Discrete 4x4 State-Space System Matrices (A, B, C, D) *)
    A_Matrix                            : ARRAY[1..4, 1..4] OF REAL; (* Discrete state transition matrix A [dimensionless] *)
    B_Matrix                            : ARRAY[1..4, 1..4] OF REAL; (* Discrete input coupling matrix B [mixed units] *)
    C_Matrix                            : ARRAY[1..4, 1..4] OF REAL; (* Discrete measurement observation matrix C [dimensionless] *)
    D_Matrix                            : ARRAY[1..4, 1..4] OF REAL; (* Discrete direct feedthrough matrix D [mixed units] *)
    L_Observer                          : ARRAY[1..4, 1..4] OF REAL; (* Luenberger state observer gain matrix [mixed units] *)

    (* State Vectors & Observer Scratchpads *)
    x_State                             : ARRAY[1..4] OF REAL; (* Current estimated system state vector x[k] *)
    x_StateNext                         : ARRAY[1..4] OF REAL; (* Propagated next state vector x[k+1] *)
    x_StateEst                          : ARRAY[1..4] OF REAL; (* Observer corrected state estimate vector *)
    x_Target                            : ARRAY[1..4] OF REAL; (* Desired state setpoint vector x_ref *)
    u_Control                           : ARRAY[1..4] OF REAL; (* Current actuator control vector u[k] *)
    u_ControlPrev                       : ARRAY[1..4] OF REAL; (* Previous cycle actuator control vector u[k-1] *)
    y_Predicted                         : ARRAY[1..4] OF REAL; (* Model predicted measurement output vector y[k] *)
    y_Measured                          : ARRAY[1..4] OF REAL; (* Real-time plant measurement vector *)
    y_Residual                          : ARRAY[1..4] OF REAL; (* Innovation residual vector: e[k] = y_meas - y_pred *)

    (* Receding-Horizon Model Predictive Control (MPC) Configuration *)
    Q_Weight                            : ARRAY[1..4] OF REAL; (* State deviation penalty diagonal weights Q *)
    R_Weight                            : ARRAY[1..4] OF REAL; (* Actuator control effort penalty diagonal weights R *)
    S_Weight                            : ARRAY[1..4] OF REAL; (* Actuator slew rate penalty diagonal weights S *)
    P_Terminal                          : ARRAY[1..4] OF REAL; (* Terminal state penalty diagonal weights P *)

    (* MPC Trajectories (Horizon Np = 5, Nc = 3) *)
    x_Pred                              : ARRAY[1..5, 1..4] OF REAL; (* State prediction trajectory across horizon Np *)
    u_Horizon                           : ARRAY[1..3, 1..4] OF REAL; (* Actuator control trajectory across horizon Nc *)
    delta_u_Horizon                     : ARRAY[1..3, 1..4] OF REAL; (* Control increment sequence across horizon Nc *)
    lambda_Costate                      : ARRAY[1..5, 1..4] OF REAL; (* Backward adjoint costate vectors lambda_j *)
    grad_Cost                           : ARRAY[1..3, 1..4] OF REAL; (* Analytical cost functional gradient vector *)
    u_MinSat                            : ARRAY[1..4] OF REAL;       (* Lower actuator hard saturation limits *)
    u_MaxSat                            : ARRAY[1..4] OF REAL;       (* Upper actuator hard saturation limits *)
    slew_RateMax                        : ARRAY[1..4] OF REAL;       (* Maximum permissible actuator change per cycle *)
    rPGD_AlphaStep                      : REAL := 0.028;             (* Projected Gradient Descent step size [dimensionless] *)
    rCost_TrackingTotal                 : REAL := 0.0;               (* Accumulated state tracking penalty cost J_track *)
    rCost_ControlTotal                  : REAL := 0.0;               (* Accumulated control effort penalty cost J_u *)
    rCost_SlewTotal                     : REAL := 0.0;               (* Accumulated control rate-of-change penalty cost J_slew *)
    rCost_ObjectiveTotal                : REAL := 0.0;               (* Composite MPC optimization cost J_total *)

    (* 2oo3 Triple Modular Redundancy (TMR) Architecture - Zone 1: Web Tension *)
    rVoted_WebTension_N                 : REAL := 0.0;   (* Zone 1 voted web tension [0.0..75.0 N] *)
    bTension_Healthy_A                  : BOOL := TRUE;  (* Tension load cell A operational status [binary] *)
    bTension_Healthy_B                  : BOOL := TRUE;  (* Tension load cell B operational status [binary] *)
    bTension_Healthy_C                  : BOOL := TRUE;  (* Tension load cell C operational status [binary] *)
    rDiscrepancyTimer_Tension_AB_s      : REAL := 0.0;   (* Tension channel A-B discrepancy accumulator [s] *)
    rDiscrepancyTimer_Tension_BC_s      : REAL := 0.0;   (* Tension channel B-C discrepancy accumulator [s] *)
    rDiscrepancyTimer_Tension_CA_s      : REAL := 0.0;   (* Tension channel C-A discrepancy accumulator [s] *)
    bDiscrepancy_Tension_Latched        : BOOL := FALSE; (* Tension TMR discrepancy alarm latched [binary] *)
    nHealthyCount_Tension               : INT := 3;      (* Count of operational tension load cells (0..3) *)

    (* 2oo3 Triple Modular Redundancy (TMR) Architecture - Zone 2: Web Edge Alignment *)
    rVoted_EdgeOffset_um                : REAL := 0.0;   (* Zone 2 voted separator lateral edge offset [-400.0..+400.0 um] *)
    bEdge_Healthy_A                     : BOOL := TRUE;  (* Laser micrometer A operational status [binary] *)
    bEdge_Healthy_B                     : BOOL := TRUE;  (* Laser micrometer B operational status [binary] *)
    bEdge_Healthy_C                     : BOOL := TRUE;  (* Laser micrometer C operational status [binary] *)
    rDiscrepancyTimer_Edge_AB_s         : REAL := 0.0;   (* Edge micrometer A-B discrepancy accumulator [s] *)
    rDiscrepancyTimer_Edge_BC_s         : REAL := 0.0;   (* Edge micrometer B-C discrepancy accumulator [s] *)
    rDiscrepancyTimer_Edge_CA_s         : REAL := 0.0;   (* Edge micrometer C-A discrepancy accumulator [s] *)
    bDiscrepancy_Edge_Latched           : BOOL := FALSE; (* Edge TMR discrepancy alarm latched [binary] *)
    nHealthyCount_Edge                  : INT := 3;      (* Count of operational edge micrometers (0..3) *)

    (* 2oo3 Triple Modular Redundancy (TMR) Architecture - Zone 3: Horn Resonance Frequency *)
    rVoted_HornResonance_kHz            : REAL := 20.0;  (* Zone 3 voted horn resonance tracking frequency [18.5..21.5 kHz] *)
    bHornRes_Healthy_A                  : BOOL := TRUE;  (* Horn resonance transducer A status [binary] *)
    bHornRes_Healthy_B                  : BOOL := TRUE;  (* Horn resonance transducer B status [binary] *)
    bHornRes_Healthy_C                  : BOOL := TRUE;  (* Horn resonance transducer C status [binary] *)
    rDiscrepancyTimer_Horn_AB_s         : REAL := 0.0;   (* Horn channel A-B discrepancy accumulator [s] *)
    rDiscrepancyTimer_Horn_BC_s         : REAL := 0.0;   (* Horn channel B-C discrepancy accumulator [s] *)
    rDiscrepancyTimer_Horn_CA_s         : REAL := 0.0;   (* Horn channel C-A discrepancy accumulator [s] *)
    bDiscrepancy_Horn_Latched           : BOOL := FALSE; (* Horn resonance TMR discrepancy alarm latched [binary] *)
    nHealthyCount_Horn                  : INT := 3;      (* Count of operational horn resonance channels (0..3) *)

    (* Savitzky-Golay 5-Point Polynomial Filtering Buffers *)
    rBuf_Tension                        : ARRAY[0..4] OF REAL; (* Tension load cell history ring buffer [N] *)
    rBuf_SpindleVel                     : ARRAY[0..4] OF REAL; (* Mandrel surface velocity ring buffer [m/s] *)
    rBuf_DancerDefl                     : ARRAY[0..4] OF REAL; (* Dancer arm displacement history ring buffer [mm] *)
    rBuf_EdgeOffset                     : ARRAY[0..4] OF REAL; (* Separator web edge offset ring buffer [um] *)
    rFiltered_Tension_N                 : REAL := 0.0;         (* Savitzky-Golay smoothed web tension [N] *)
    rFiltered_TensionRate_Nps           : REAL := 0.0;         (* Savitzky-Golay 1st derivative tension rate [N/s] *)
    rFiltered_SpindleVel_mps            : REAL := 0.0;         (* Savitzky-Golay smoothed surface velocity [m/s] *)
    rFiltered_SpindleAcc_mps2           : REAL := 0.0;         (* Savitzky-Golay 1st derivative surface acceleration [m/s2] *)
    rFiltered_DancerDefl_mm             : REAL := 0.0;         (* Savitzky-Golay smoothed dancer arm position [mm] *)
    rFiltered_DancerVel_mms             : REAL := 0.0;         (* Savitzky-Golay 1st derivative dancer velocity [mm/s] *)
    rFiltered_EdgeOffset_um             : REAL := 0.0;         (* Savitzky-Golay smoothed edge deviation [um] *)
    rFiltered_EdgeVel_ums               : REAL := 0.0;         (* Savitzky-Golay 1st derivative edge drift velocity [um/s] *)

    (* High-Speed Flying Laser Tab Slitter Variables *)
    rLaserTabPitch_mm                   : REAL := 12.5;  (* Shingled tab repeating pitch distance along foil [mm] *)
    rLaserTabWidth_mm                   : REAL := 8.0;   (* Slit tab width dimension [mm] *)
    rLaserTabHeight_mm                  : REAL := 4.5;   (* Tab overhang projection height above electrode edge [mm] *)
    rLaserNotchPhase_Accumulator_mm     : REAL := 0.0;   (* Linear distance accumulator for tab cut repetition [mm] *)
    rLaserCutDuration_Internal_s        : REAL := 0.0;   (* Optical pulse emission duration timer [s] *)
    bLaserCutActive                     : BOOL := FALSE; (* Laser emission gate active [binary] *)
    nTotalTabsSlitCurrentCell           : DINT := 0;     (* Shingled tabs notched on current jellyroll [count] *)

    (* Ultrasonic Tab Fusion Energy Director Variables *)
    rWeldEnergyAccumulator_Joules       : REAL := 0.0;   (* Integrated true active acoustic energy delivered [J] *)
    rWeldTimer_Internal_s               : REAL := 0.0;   (* Active ultrasonic horn excitation timer [s] *)
    rWeldTargetEnergy_Joules            : REAL := 850.0; (* Class 3 target acoustic weld energy budget [J] *)
    rWeldTimeoutLimit_s                 : REAL := 1.850; (* Maximum permissible weld burst duration [s] *)
    rHornDynamicImpedance_Ohm           : REAL := 0.0;   (* Instantaneous horn electromechanical impedance [Ohm] *)
    bWeldEnergyReached                  : BOOL := FALSE; (* Energy threshold achieved handshake [binary] *)
    bWeldCycleActive                    : BOOL := FALSE; (* Ultrasonic fusion active state latch [binary] *)

    (* 14-Stage Deterministic PackML Production Finite State Machine *)
    nPackML_State                       : INT := 0;      (* Active PackML state numeric index (0 to 14) *)
    nPackML_StatePrev                   : INT := 0;      (* Previous cycle PackML state index *)
    bPackML_StateChanged                : BOOL := FALSE; (* State transition edge trigger pulse [binary] *)
    rStateDwellTimer_s                  : REAL := 0.0;   (* State dwell timer accumulator [s] *)
    bWindingCompleteFlag                : BOOL := FALSE; (* Target web length achieved handshake [binary] *)
    bTabNotchingCompleteFlag            : BOOL := FALSE; (* All shingled tabs cut handshake [binary] *)
    bTapeWrappedFlag                    : BOOL := FALSE; (* Finishing insulation tape wrapped handshake [binary] *)
    bMandrelExtractedFlag               : BOOL := FALSE; (* Core mandrel collapse and extraction handshake [binary] *)
    bTransferToNestCompleteFlag         : BOOL := FALSE; (* Jellyroll positioned in welding nest handshake [binary] *)
    bFusionCompleteFlag                 : BOOL := FALSE; (* Ultrasonic fusion energy delivered handshake [binary] *)
    bKelvinTestPassed                   : BOOL := FALSE; (* 4-wire contact resistance test passed [binary] *)
    bShearTestPassed                    : BOOL := FALSE; (* Ultrasonic weld shear pull force test passed [binary] *)

    (* ISA-18.2 Multi-Tiered Alarms & Deadband Hysteresis Registers *)
    bAlarm_LL_Tension                   : BOOL := FALSE; (* Low-Low Web Tension Trip [<12.0 N] [binary] *)
    bAlarm_L_Tension                    : BOOL := FALSE; (* Low Web Tension Warning [<18.0 N] [binary] *)
    bAlarm_H_Tension                    : BOOL := FALSE; (* High Web Tension Warning [>32.0 N] [binary] *)
    bAlarm_HH_Tension                   : BOOL := FALSE; (* High-High Web Tension Trip [>38.0 N] [binary] *)
    bAlarm_Discrepancy_Tension          : BOOL := FALSE; (* Web Tension Load Cell Discrepancy Alarm [binary] *)
    bAlarm_LL_EdgeOffset                : BOOL := FALSE; (* Low-Low Separator Edge Deviation Trip [<-60.0 um] [binary] *)
    bAlarm_L_EdgeOffset                 : BOOL := FALSE; (* Low Separator Edge Deviation Warning [<-35.0 um] [binary] *)
    bAlarm_H_EdgeOffset                 : BOOL := FALSE; (* High Separator Edge Deviation Warning [>+35.0 um] [binary] *)
    bAlarm_HH_EdgeOffset                : BOOL := FALSE; (* High-High Separator Edge Deviation Trip [>+60.0 um] [binary] *)
    bAlarm_Discrepancy_Edge             : BOOL := FALSE; (* Laser Micrometer Discrepancy Alarm [binary] *)
    bAlarm_LL_HornFreq                  : BOOL := FALSE; (* Low-Low Ultrasonic Horn Resonance Detuning [<19.40 kHz] [binary] *)
    bAlarm_L_HornFreq                   : BOOL := FALSE; (* Low Ultrasonic Horn Resonance Warning [<19.70 kHz] [binary] *)
    bAlarm_H_HornFreq                   : BOOL := FALSE; (* High Ultrasonic Horn Resonance Warning [>20.30 kHz] [binary] *)
    bAlarm_HH_HornFreq                  : BOOL := FALSE; (* High-High Ultrasonic Horn Resonance Detuning [>20.60 kHz] [binary] *)
    bAlarm_Discrepancy_Horn             : BOOL := FALSE; (* Ultrasonic Horn Frequency Discrepancy Alarm [binary] *)
    bAlarm_H_HornImpedance              : BOOL := FALSE; (* High Horn Acoustic Impedance Warning [>180.0 Ohm] [binary] *)
    bAlarm_HH_HornImpedance             : BOOL := FALSE; (* High-High Horn Acoustic Impedance Trip [>260.0 Ohm] [binary] *)
    bAlarm_L_LaserPower                 : BOOL := FALSE; (* Low Laser Beam Optical Power Warning [<210.0 W] [binary] *)
    bAlarm_LL_LaserPower                : BOOL := FALSE; (* Low-Low Laser Beam Optical Power Trip [<180.0 W] [binary] *)
    bAlarm_H_LaserPower                 : BOOL := FALSE; (* High Laser Beam Optical Power Warning [>260.0 W] [binary] *)
    bAlarm_HH_LaserPower                : BOOL := FALSE; (* High-High Laser Beam Optical Power Trip [>285.0 W] [binary] *)
    bAlarm_H_SpindleTemp                : BOOL := FALSE; (* High Mandrel Bearing Temperature Warning [>55.0 deg C] [binary] *)
    bAlarm_HH_SpindleTemp               : BOOL := FALSE; (* High-High Mandrel Bearing Temperature Trip [>70.0 deg C] [binary] *)
    bAlarm_L_AssistGasPressure          : BOOL := FALSE; (* Low Laser Cutting Assist Gas Pressure [<6.0 bar] [binary] *)
    bAlarm_HH_OverhangViolation         : BOOL := FALSE; (* High-High Electrode-to-Separator Overhang Error [>80.0 um] [binary] *)
    bAlarm_HH_KelvinResistance          : BOOL := FALSE; (* High-High Tab Weld Kelvin Contact Resistance [>120.0 uOhm] [binary] *)
    bAlarm_LL_WeldShearForce            : BOOL := FALSE; (* Low-Low Ultrasonic Weld Shear Force Defect [<140.0 N] [binary] *)
    bAlarm_HH_WeldTimeout               : BOOL := FALSE; (* Ultrasonic Acoustic Weld Energy Delivery Timeout [binary] *)
    bAlarm_EmergencyStopActive          : BOOL := FALSE; (* Cat 4 Safety Circuit Tripped / E-Stop Active [binary] *)

    (* Alarm Threshold & Deadband Constants *)
    rLimit_LL_Tension                   : REAL := 12.0;  (* Low-Low Tension Trip Limit [N] *)
    rLimit_L_Tension                    : REAL := 18.0;  (* Low Tension Warning Limit [N] *)
    rLimit_H_Tension                    : REAL := 32.0;  (* High Tension Warning Limit [N] *)
    rLimit_HH_Tension                   : REAL := 38.0;  (* High-High Tension Trip Limit [N] *)
    rHyst_Tension                       : REAL := 1.0;   (* Tension Deadband Hysteresis [N] *)

    rLimit_LL_Edge                      : REAL := -60.0; (* Low-Low Separator Alignment Trip [um] *)
    rLimit_L_Edge                       : REAL := -35.0; (* Low Separator Alignment Warning [um] *)
    rLimit_H_Edge                       : REAL := 35.0;  (* High Separator Alignment Warning [um] *)
    rLimit_HH_Edge                      : REAL := 60.0;  (* High-High Separator Alignment Trip [um] *)
    rHyst_Edge                          : REAL := 5.0;   (* Edge Alignment Deadband Hysteresis [um] *)

    rLimit_LL_HornFreq                  : REAL := 19.40; (* Low-Low Horn Frequency Trip [kHz] *)
    rLimit_L_HornFreq                   : REAL := 19.70; (* Low Horn Frequency Warning [kHz] *)
    rLimit_H_HornFreq                   : REAL := 20.30; (* High Horn Frequency Warning [kHz] *)
    rLimit_HH_HornFreq                  : REAL := 20.60; (* High-High Horn Frequency Trip [kHz] *)
    rHyst_HornFreq                      : REAL := 0.05;  (* Horn Frequency Deadband Hysteresis [kHz] *)

    rLimit_H_Impedance                  : REAL := 180.0; (* High Horn Dynamic Impedance Warning [Ohm] *)
    rLimit_HH_Impedance                 : REAL := 260.0; (* High-High Horn Dynamic Impedance Trip [Ohm] *)
    rHyst_Impedance                     : REAL := 5.0;   (* Horn Impedance Deadband Hysteresis [Ohm] *)

    rLimit_LL_LaserPower                : REAL := 180.0; (* Low-Low Laser Power Trip [W] *)
    rLimit_L_LaserPower                 : REAL := 210.0; (* Low Laser Power Warning [W] *)
    rLimit_H_LaserPower                 : REAL := 260.0; (* High Laser Power Warning [W] *)
    rLimit_HH_LaserPower                : REAL := 285.0; (* High-High Laser Power Trip [W] *)
    rHyst_LaserPower                    : REAL := 5.0;   (* Laser Power Deadband Hysteresis [W] *)

    rLimit_H_SpindleTemp                : REAL := 55.0;  (* High Spindle Bearing Temp Warning [deg C] *)
    rLimit_HH_SpindleTemp               : REAL := 70.0;  (* High-High Spindle Bearing Temp Trip [deg C] *)
    rHyst_SpindleTemp                   : REAL := 2.0;   (* Spindle Temp Deadband Hysteresis [deg C] *)

    (* Matrix Loop Indices & Scratchpad Scalars *)
    i                                   : INT := 1;      (* Primary matrix row loop index *)
    j                                   : INT := 1;      (* Secondary matrix column loop index *)
    k                                   : INT := 1;      (* Tertiary matrix summation loop index *)
    nPGD_Iter                           : INT := 1;      (* Projected Gradient Descent iteration index *)
    rSumAccumulator                     : REAL := 0.0;   (* Floating-point dot product accumulator *)
    rTempDiff                           : REAL := 0.0;   (* Scalar deviation scratchpad *)
    rTempA                              : REAL := 0.0;   (* Temporary floating-point scalar A *)
    rTempB                              : REAL := 0.0;   (* Temporary floating-point scalar B *)
    rTempC                              : REAL := 0.0;   (* Temporary floating-point scalar C *)
    rDeltaControl                       : REAL := 0.0;   (* Slew rate delta scratchpad *)
END_VAR
"""
    parts.append(var_internal)

    # -------------------------------------------------------------------------
    # 5. PHASE 0: ONE-TIME DETERMINISTIC INITIALIZATION
    # -------------------------------------------------------------------------
    phase0 = """
(* ==================================================================================================================== *)
(* PHASE 0: DETERMINISTIC ONE-TIME INITIALIZATION OF DISCRETE STATE-SPACE & MPC MATRICES                                *)
(* ==================================================================================================================== *)
IF NOT bInitialized OR bReset THEN
    (*
      Discretized 4x4 State-Space Cyber-Physical System Formulation:
      State Vector x:
        x[1]: Composite web tension tracking error Delta_T = T_voted - T_ref [N]
        x[2]: Spindle mandrel surface velocity error Delta_v = v_surface - v_target [m/s]
        x[3]: Dancer arm vertical deflection from datum Delta_y_dancer [mm]
        x[4]: Separator-to-electrode web lateral alignment offset Delta_z_edge [um]

      Control Input Vector u:
        u[1]: Mandrel AC servo electromagnetic torque command Tau_spindle [Nm]
        u[2]: Dancer pneumatic regulator back-pressure command P_dancer [bar]
        u[3]: Web edge steering cylinder linear servo velocity v_epc [mm/s]
        u[4]: High-speed flying laser galvanometer tracking velocity compensation v_galvo [m/s]

      Sampling Time Ts = 0.001 [s] (1.0 [ms] deterministic real-time scan cycle).
    *)

    (* Discrete State Transition Matrix A (4x4) *)
    A_Matrix[1, 1] := 0.998412;  A_Matrix[1, 2] := 0.000982;  A_Matrix[1, 3] := -0.004120; A_Matrix[1, 4] := 0.000000;
    A_Matrix[2, 1] := -0.001850; A_Matrix[2, 2] := 0.996150;  A_Matrix[2, 3] := 0.000125;  A_Matrix[2, 4] := 0.000000;
    A_Matrix[3, 1] := 0.002840;  A_Matrix[3, 2] := -0.000310; A_Matrix[3, 3] := 0.988450;  A_Matrix[3, 4] := 0.000000;
    A_Matrix[4, 1] := 0.000000;  A_Matrix[4, 2] := 0.000000;  A_Matrix[4, 3] := 0.000450;  A_Matrix[4, 4] := 0.978240;

    (* Discrete Input Coupling Matrix B (4x4) *)
    B_Matrix[1, 1] := 0.000345;  B_Matrix[1, 2] := -0.000850; B_Matrix[1, 3] := 0.000000;  B_Matrix[1, 4] := 0.000000;
    B_Matrix[2, 1] := 0.038450;  B_Matrix[2, 2] := 0.000012;  B_Matrix[2, 3] := 0.000000;  B_Matrix[2, 4] := 0.000000;
    B_Matrix[3, 1] := -0.000120; B_Matrix[3, 2] := 0.014280;  B_Matrix[3, 3] := 0.000000;  B_Matrix[3, 4] := 0.000000;
    B_Matrix[4, 1] := 0.000000;  B_Matrix[4, 2] := 0.000000;  B_Matrix[4, 3] := 0.021850;  B_Matrix[4, 4] := 0.000185;

    (* Discrete Measurement Observation Matrix C (4x4 Identity Mapping with Scaling) *)
    C_Matrix[1, 1] := 1.000000;  C_Matrix[1, 2] := 0.000000;  C_Matrix[1, 3] := 0.000000;  C_Matrix[1, 4] := 0.000000;
    C_Matrix[2, 1] := 0.000000;  C_Matrix[2, 2] := 1.000000;  C_Matrix[2, 3] := 0.000000;  C_Matrix[2, 4] := 0.000000;
    C_Matrix[3, 1] := 0.000000;  C_Matrix[3, 2] := 0.000000;  C_Matrix[3, 3] := 1.000000;  C_Matrix[3, 4] := 0.000000;
    C_Matrix[4, 1] := 0.000000;  C_Matrix[4, 2] := 0.000000;  C_Matrix[4, 3] := 0.000000;  C_Matrix[4, 4] := 1.000000;

    (* Discrete Direct Feedthrough Matrix D (4x4 Zero Matrix) *)
    D_Matrix[1, 1] := 0.000000;  D_Matrix[1, 2] := 0.000000;  D_Matrix[1, 3] := 0.000000;  D_Matrix[1, 4] := 0.000000;
    D_Matrix[2, 1] := 0.000000;  D_Matrix[2, 2] := 0.000000;  D_Matrix[2, 3] := 0.000000;  D_Matrix[2, 4] := 0.000000;
    D_Matrix[3, 1] := 0.000000;  D_Matrix[3, 2] := 0.000000;  D_Matrix[3, 3] := 0.000000;  D_Matrix[3, 4] := 0.000000;
    D_Matrix[4, 1] := 0.000000;  D_Matrix[4, 2] := 0.000000;  D_Matrix[4, 3] := 0.000000;  D_Matrix[4, 4] := 0.000000;

    (* Luenberger State Observer Gain Matrix L (4x4 Pole Placement) *)
    L_Observer[1, 1] := 0.312500; L_Observer[1, 2] := 0.001850; L_Observer[1, 3] := -0.001420; L_Observer[1, 4] := 0.000000;
    L_Observer[2, 1] := -0.001250; L_Observer[2, 2] := 0.285400; L_Observer[2, 3] := 0.000180;  L_Observer[2, 4] := 0.000000;
    L_Observer[3, 1] := 0.001850; L_Observer[3, 2] := -0.000240; L_Observer[3, 3] := 0.294200; L_Observer[3, 4] := 0.000000;
    L_Observer[4, 1] := 0.000000; L_Observer[4, 2] := 0.000000; L_Observer[4, 3] := 0.000280;  L_Observer[4, 4] := 0.245800;

    (* Model Predictive Control (MPC) Cost Weight Matrices (Diagonal Vectorization) *)
    Q_Weight[1] := 24.500000; (* State 1 Penalty: Web Tension Deviation [1/N2] *)
    Q_Weight[2] := 18.200000; (* State 2 Penalty: Surface Velocity Tracking Error [1/(m/s)2] *)
    Q_Weight[3] := 12.800000; (* State 3 Penalty: Dancer Arm Deflection [1/mm2] *)
    Q_Weight[4] := 35.400000; (* State 4 Penalty: Separator Lateral Edge Offset [1/um2] *)

    R_Weight[1] := 0.028000;  (* Actuator 1 Penalty: Spindle Torque Reference [1/(Nm)2] *)
    R_Weight[2] := 0.016000;  (* Actuator 2 Penalty: Dancer Pneumatic Pressure [1/bar2] *)
    R_Weight[3] := 0.009500;  (* Actuator 3 Penalty: EPC Steering Velocity [1/(mm/s)2] *)
    R_Weight[4] := 0.004200;  (* Actuator 4 Penalty: Laser Galvo Velocity [1/(m/s)2] *)

    S_Weight[1] := 0.095000;  (* Slew Rate Penalty: Delta Spindle Torque [1/(Nm/cycle)2] *)
    S_Weight[2] := 0.045000;  (* Slew Rate Penalty: Delta Dancer Pressure [1/(bar/cycle)2] *)
    S_Weight[3] := 0.028000;  (* Slew Rate Penalty: Delta EPC Velocity [1/(mm/s/cycle)2] *)
    S_Weight[4] := 0.012500;  (* Slew Rate Penalty: Delta Laser Galvo [1/(m/s/cycle)2] *)

    P_Terminal[1] := 55.00000; (* Terminal State 1 Penalty Weight *)
    P_Terminal[2] := 42.00000; (* Terminal State 2 Penalty Weight *)
    P_Terminal[3] := 28.00000; (* Terminal State 3 Penalty Weight *)
    P_Terminal[4] := 85.00000; (* Terminal State 4 Penalty Weight *)

    (* Actuator Hard Saturation & Slew Rate Constraints *)
    u_MinSat[1] := -55.0;    u_MaxSat[1] := 55.0;     slew_RateMax[1] := 2.50;  (* Torque: [-55..+55] [Nm], slew <= 2.50 [Nm/ms] *)
    u_MinSat[2] := 0.50;     u_MaxSat[2] := 7.50;     slew_RateMax[2] := 0.15;  (* Pressure: [0.5..7.5] [bar], slew <= 0.15 [bar/ms] *)
    u_MinSat[3] := -120.0;   u_MaxSat[3] := 120.0;    slew_RateMax[3] := 8.00;  (* EPC: [-120..+120] [mm/s], slew <= 8.00 [mm/s/ms] *)
    u_MinSat[4] := -15.0;    u_MaxSat[4] := 15.0;     slew_RateMax[4] := 1.20;  (* Galvo: [-15..+15] [m/s], slew <= 1.20 [m/s/ms] *)

    (* Reset State Estimation & Control History Vectors *)
    FOR i := 1 TO 4 DO
        x_State[i]       := 0.0;
        x_StateNext[i]   := 0.0;
        x_StateEst[i]    := 0.0;
        x_Target[i]      := 0.0;
        u_Control[i]     := 0.0;
        u_ControlPrev[i] := 0.0;
        y_Predicted[i]   := 0.0;
        y_Measured[i]    := 0.0;
        y_Residual[i]    := 0.0;
    END_FOR;

    (* Reset Savitzky-Golay Ring Buffers *)
    FOR i := 0 TO 4 DO
        rBuf_Tension[i]    := 25.0; (* Pre-charge to nominal web tension setpoint [25.0 N] *)
        rBuf_SpindleVel[i] := 0.0;
        rBuf_DancerDefl[i] := 0.0;
        rBuf_EdgeOffset[i] := 0.0;
    END_FOR;

    (* Clear MPC Trajectory Arrays *)
    FOR i := 1 TO 5 DO
        FOR j := 1 TO 4 DO
            x_Pred[i, j]         := 0.0;
            lambda_Costate[i, j] := 0.0;
        END_FOR;
    END_FOR;

    FOR i := 1 TO 3 DO
        FOR j := 1 TO 4 DO
            u_Horizon[i, j]       := 0.0;
            delta_u_Horizon[i, j] := 0.0;
            grad_Cost[i, j]       := 0.0;
        END_FOR;
    END_FOR;

    (* Reset 2oo3 TMR Health Flags and Discrepancy Timers *)
    bTension_Healthy_A := TRUE;  bTension_Healthy_B := TRUE;  bTension_Healthy_C := TRUE;
    bEdge_Healthy_A    := TRUE;  bEdge_Healthy_B    := TRUE;  bEdge_Healthy_C    := TRUE;
    bHornRes_Healthy_A := TRUE;  bHornRes_Healthy_B := TRUE;  bHornRes_Healthy_C := TRUE;

    rDiscrepancyTimer_Tension_AB_s := 0.0;
    rDiscrepancyTimer_Tension_BC_s := 0.0;
    rDiscrepancyTimer_Tension_CA_s := 0.0;
    bDiscrepancy_Tension_Latched   := FALSE;

    rDiscrepancyTimer_Edge_AB_s := 0.0;
    rDiscrepancyTimer_Edge_BC_s := 0.0;
    rDiscrepancyTimer_Edge_CA_s := 0.0;
    bDiscrepancy_Edge_Latched   := FALSE;

    rDiscrepancyTimer_Horn_AB_s := 0.0;
    rDiscrepancyTimer_Horn_BC_s := 0.0;
    rDiscrepancyTimer_Horn_CA_s := 0.0;
    bDiscrepancy_Horn_Latched   := FALSE;

    (* Reset PackML Production Counters & Stopwatches *)
    nPackML_State          := 1; (* Transition directly to STATE 1: REEL_PREP_AND_SPLICING *)
    nPackML_StatePrev      := 0;
    rStateTimer_Internal   := 0.0;
    rCycleTimer_Internal   := 0.0;
    rCalculated_WoundRadius_m := rBareMandrelRadius_m;
    rCalculated_SpindleInertia_kgm2 := rBareMandrelInertia_kgm2;
    rCalculated_WoundLength_m := 0.0;
    rLaserNotchPhase_Accumulator_mm := 0.0;
    nTotalTabsSlitCurrentCell := 0;
    rWeldEnergyAccumulator_Joules := 0.0;

    bInitialized := TRUE;
END_IF;
"""
    parts.append(phase0)

    # -------------------------------------------------------------------------
    # 6. PHASE 1: 2oo3 TMR SENSOR VOTING WITH DISCREPANCY TIMERS
    # -------------------------------------------------------------------------
    phase1 = """
(* ==================================================================================================================== *)
(* PHASE 1: 2oo3 TRIPLE MODULAR REDUNDANCY (TMR) SENSOR VOTING WITH DISCREPANCY TIMERS                                  *)
(* ==================================================================================================================== *)
(*
  Metrological & Operational Integrity Voting for 3 High-Impact Safety Zones:
    Zone 1: Web Tension Load Cells (A, B, C) [N] — threshold Delta = 0.75 [N], timer = 200 [ms]
    Zone 2: Separator Web Lateral Edge Alignment Micrometers (A, B, C) [um] — threshold Delta = 15.0 [um], timer = 150 [ms]
    Zone 3: Ultrasonic Horn Acoustic Resonance Transducers (A, B, C) [kHz] — threshold Delta = 0.25 [kHz], timer = 100 [ms]

  Bumpless Degradation Strategy:
    - 3 Sensors Healthy (Triplex): Execute exact median selection: V = A + B + C - min(A,B,C) - max(A,B,C)
    - 2 Sensors Healthy (Duplex): Execute arithmetic mean of healthy pair: V = (S_i + S_j) / 2.0
    - 1 Sensor Healthy (Simplex): Pass through single healthy channel with ISA-18.2 High-Priority Warning
    - 0 Sensors Healthy (Loss of Metrology): Initiate Fail-Safe Controlled Stop (PackML SAFE_SHUTDOWN)
*)

(* --- SUB-PHASE 1A: ZONE 1 - WEB TENSION 2oo3 TMR VOTING --- *)
(* Pairwise Discrepancy Evaluation for Tension Load Cells *)
rTempDiff := ABS(rWebTension_LC_A - rWebTension_LC_B);
IF rTempDiff > 0.75 THEN
    rDiscrepancyTimer_Tension_AB_s := rDiscrepancyTimer_Tension_AB_s + rScanTime_s;
    IF rDiscrepancyTimer_Tension_AB_s > 0.200 THEN
        bDiscrepancy_Tension_Latched := TRUE;
    END_IF;
ELSE
    rDiscrepancyTimer_Tension_AB_s := 0.0;
END_IF;

rTempDiff := ABS(rWebTension_LC_B - rWebTension_LC_C);
IF rTempDiff > 0.75 THEN
    rDiscrepancyTimer_Tension_BC_s := rDiscrepancyTimer_Tension_BC_s + rScanTime_s;
    IF rDiscrepancyTimer_Tension_BC_s > 0.200 THEN
        bDiscrepancy_Tension_Latched := TRUE;
    END_IF;
ELSE
    rDiscrepancyTimer_Tension_BC_s := 0.0;
END_IF;

rTempDiff := ABS(rWebTension_LC_C - rWebTension_LC_A);
IF rTempDiff > 0.75 THEN
    rDiscrepancyTimer_Tension_CA_s := rDiscrepancyTimer_Tension_CA_s + rScanTime_s;
    IF rDiscrepancyTimer_Tension_CA_s > 0.200 THEN
        bDiscrepancy_Tension_Latched := TRUE;
    END_IF;
ELSE
    rDiscrepancyTimer_Tension_CA_s := 0.0;
END_IF;

(* Channel Health & Outlier Identification for Web Tension *)
IF bDiscrepancy_Tension_Latched THEN
    IF (rDiscrepancyTimer_Tension_AB_s > 0.200) AND (rDiscrepancyTimer_Tension_CA_s > 0.200) THEN
        bTension_Healthy_A := FALSE;
    ELSIF (rDiscrepancyTimer_Tension_AB_s > 0.200) AND (rDiscrepancyTimer_Tension_BC_s > 0.200) THEN
        bTension_Healthy_B := FALSE;
    ELSIF (rDiscrepancyTimer_Tension_BC_s > 0.200) AND (rDiscrepancyTimer_Tension_CA_s > 0.200) THEN
        bTension_Healthy_C := FALSE;
    END_IF;
END_IF;

(* Count Healthy Tension Transducers *)
nHealthyCount_Tension := 0;
IF bTension_Healthy_A THEN nHealthyCount_Tension := nHealthyCount_Tension + 1; END_IF;
IF bTension_Healthy_B THEN nHealthyCount_Tension := nHealthyCount_Tension + 1; END_IF;
IF bTension_Healthy_C THEN nHealthyCount_Tension := nHealthyCount_Tension + 1; END_IF;

(* Execute Bumpless Voted Tension Selection *)
IF nHealthyCount_Tension = 3 THEN
    (* Triplex Mode: True Median Algorithm *)
    rTempA := rWebTension_LC_A;
    rTempB := rWebTension_LC_B;
    rTempC := rWebTension_LC_C;
    IF (rTempA >= rTempB AND rTempA <= rTempC) OR (rTempA <= rTempB AND rTempA >= rTempC) THEN
        rVoted_WebTension_N := rTempA;
    ELSIF (rTempB >= rTempA AND rTempB <= rTempC) OR (rTempB <= rTempA AND rTempB >= rTempC) THEN
        rVoted_WebTension_N := rTempB;
    ELSE
        rVoted_WebTension_N := rTempC;
    END_IF;
ELSIF nHealthyCount_Tension = 2 THEN
    (* Duplex Mode: Arithmetic Average of Healthy Pair *)
    IF bTension_Healthy_A AND bTension_Healthy_B THEN
        rVoted_WebTension_N := 0.5 * (rWebTension_LC_A + rWebTension_LC_B);
    ELSIF bTension_Healthy_B AND bTension_Healthy_C THEN
        rVoted_WebTension_N := 0.5 * (rWebTension_LC_B + rWebTension_LC_C);
    ELSE
        rVoted_WebTension_N := 0.5 * (rWebTension_LC_C + rWebTension_LC_A);
    END_IF;
ELSIF nHealthyCount_Tension = 1 THEN
    (* Simplex Mode: Single Channel Fallback *)
    IF bTension_Healthy_A THEN
        rVoted_WebTension_N := rWebTension_LC_A;
    ELSIF bTension_Healthy_B THEN
        rVoted_WebTension_N := rWebTension_LC_B;
    ELSE
        rVoted_WebTension_N := rWebTension_LC_C;
    END_IF;
ELSE
    (* Zero Healthy Sensors: Safety Metrology Lockout *)
    rVoted_WebTension_N := 0.0;
    bAlarm_Discrepancy_Tension := TRUE;
END_IF;

(* --- SUB-PHASE 1B: ZONE 2 - SEPARATOR EDGE ALIGNMENT 2oo3 TMR VOTING --- *)
(* Pairwise Discrepancy Evaluation for Laser Micrometers *)
rTempDiff := ABS(rSeparatorEdgeOffset_A_um - rSeparatorEdgeOffset_B_um);
IF rTempDiff > 15.0 THEN
    rDiscrepancyTimer_Edge_AB_s := rDiscrepancyTimer_Edge_AB_s + rScanTime_s;
    IF rDiscrepancyTimer_Edge_AB_s > 0.150 THEN
        bDiscrepancy_Edge_Latched := TRUE;
    END_IF;
ELSE
    rDiscrepancyTimer_Edge_AB_s := 0.0;
END_IF;

rTempDiff := ABS(rSeparatorEdgeOffset_B_um - rSeparatorEdgeOffset_C_um);
IF rTempDiff > 15.0 THEN
    rDiscrepancyTimer_Edge_BC_s := rDiscrepancyTimer_Edge_BC_s + rScanTime_s;
    IF rDiscrepancyTimer_Edge_BC_s > 0.150 THEN
        bDiscrepancy_Edge_Latched := TRUE;
    END_IF;
ELSE
    rDiscrepancyTimer_Edge_BC_s := 0.0;
END_IF;

rTempDiff := ABS(rSeparatorEdgeOffset_C_um - rSeparatorEdgeOffset_A_um);
IF rTempDiff > 15.0 THEN
    rDiscrepancyTimer_Edge_CA_s := rDiscrepancyTimer_Edge_CA_s + rScanTime_s;
    IF rDiscrepancyTimer_Edge_CA_s > 0.150 THEN
        bDiscrepancy_Edge_Latched := TRUE;
    END_IF;
ELSE
    rDiscrepancyTimer_Edge_CA_s := 0.0;
END_IF;

(* Channel Health & Outlier Identification for Edge Alignment *)
IF bDiscrepancy_Edge_Latched THEN
    IF (rDiscrepancyTimer_Edge_AB_s > 0.150) AND (rDiscrepancyTimer_Edge_CA_s > 0.150) THEN
        bEdge_Healthy_A := FALSE;
    ELSIF (rDiscrepancyTimer_Edge_AB_s > 0.150) AND (rDiscrepancyTimer_Edge_BC_s > 0.150) THEN
        bEdge_Healthy_B := FALSE;
    ELSIF (rDiscrepancyTimer_Edge_BC_s > 0.150) AND (rDiscrepancyTimer_Edge_CA_s > 0.150) THEN
        bEdge_Healthy_C := FALSE;
    END_IF;
END_IF;

(* Count Healthy Edge Alignment Micrometers *)
nHealthyCount_Edge := 0;
IF bEdge_Healthy_A THEN nHealthyCount_Edge := nHealthyCount_Edge + 1; END_IF;
IF bEdge_Healthy_B THEN nHealthyCount_Edge := nHealthyCount_Edge + 1; END_IF;
IF bEdge_Healthy_C THEN nHealthyCount_Edge := nHealthyCount_Edge + 1; END_IF;

(* Execute Bumpless Voted Edge Offset Selection *)
IF nHealthyCount_Edge = 3 THEN
    rTempA := rSeparatorEdgeOffset_A_um;
    rTempB := rSeparatorEdgeOffset_B_um;
    rTempC := rSeparatorEdgeOffset_C_um;
    IF (rTempA >= rTempB AND rTempA <= rTempC) OR (rTempA <= rTempB AND rTempA >= rTempC) THEN
        rVoted_EdgeOffset_um := rTempA;
    ELSIF (rTempB >= rTempA AND rTempB <= rTempC) OR (rTempB <= rTempA AND rTempB >= rTempC) THEN
        rVoted_EdgeOffset_um := rTempB;
    ELSE
        rVoted_EdgeOffset_um := rTempC;
    END_IF;
ELSIF nHealthyCount_Edge = 2 THEN
    IF bEdge_Healthy_A AND bEdge_Healthy_B THEN
        rVoted_EdgeOffset_um := 0.5 * (rSeparatorEdgeOffset_A_um + rSeparatorEdgeOffset_B_um);
    ELSIF bEdge_Healthy_B AND bEdge_Healthy_C THEN
        rVoted_EdgeOffset_um := 0.5 * (rSeparatorEdgeOffset_B_um + rSeparatorEdgeOffset_C_um);
    ELSE
        rVoted_EdgeOffset_um := 0.5 * (rSeparatorEdgeOffset_C_um + rSeparatorEdgeOffset_A_um);
    END_IF;
ELSIF nHealthyCount_Edge = 1 THEN
    IF bEdge_Healthy_A THEN
        rVoted_EdgeOffset_um := rSeparatorEdgeOffset_A_um;
    ELSIF bEdge_Healthy_B THEN
        rVoted_EdgeOffset_um := rSeparatorEdgeOffset_B_um;
    ELSE
        rVoted_EdgeOffset_um := rSeparatorEdgeOffset_C_um;
    END_IF;
ELSE
    rVoted_EdgeOffset_um := 0.0;
    bAlarm_Discrepancy_Edge := TRUE;
END_IF;

(* --- SUB-PHASE 1C: ZONE 3 - HORN RESONANCE FREQUENCY 2oo3 TMR VOTING --- *)
(* Pairwise Discrepancy Evaluation for Ultrasonic Horn Frequency Transducers *)
rTempDiff := ABS(rHornResonanceFreq_A_kHz - rHornResonanceFreq_B_kHz);
IF rTempDiff > 0.25 THEN
    rDiscrepancyTimer_Horn_AB_s := rDiscrepancyTimer_Horn_AB_s + rScanTime_s;
    IF rDiscrepancyTimer_Horn_AB_s > 0.100 THEN
        bDiscrepancy_Horn_Latched := TRUE;
    END_IF;
ELSE
    rDiscrepancyTimer_Horn_AB_s := 0.0;
END_IF;

rTempDiff := ABS(rHornResonanceFreq_B_kHz - rHornResonanceFreq_C_kHz);
IF rTempDiff > 0.25 THEN
    rDiscrepancyTimer_Horn_BC_s := rDiscrepancyTimer_Horn_BC_s + rScanTime_s;
    IF rDiscrepancyTimer_Horn_BC_s > 0.100 THEN
        bDiscrepancy_Horn_Latched := TRUE;
    END_IF;
ELSE
    rDiscrepancyTimer_Horn_BC_s := 0.0;
END_IF;

rTempDiff := ABS(rHornResonanceFreq_C_kHz - rHornResonanceFreq_A_kHz);
IF rTempDiff > 0.25 THEN
    rDiscrepancyTimer_Horn_CA_s := rDiscrepancyTimer_Horn_CA_s + rScanTime_s;
    IF rDiscrepancyTimer_Horn_CA_s > 0.100 THEN
        bDiscrepancy_Horn_Latched := TRUE;
    END_IF;
ELSE
    rDiscrepancyTimer_Horn_CA_s := 0.0;
END_IF;

(* Channel Health & Outlier Identification for Horn Resonance *)
IF bDiscrepancy_Horn_Latched THEN
    IF (rDiscrepancyTimer_Horn_AB_s > 0.100) AND (rDiscrepancyTimer_Horn_CA_s > 0.100) THEN
        bHornRes_Healthy_A := FALSE;
    ELSIF (rDiscrepancyTimer_Horn_AB_s > 0.100) AND (rDiscrepancyTimer_Horn_BC_s > 0.100) THEN
        bHornRes_Healthy_B := FALSE;
    ELSIF (rDiscrepancyTimer_Horn_BC_s > 0.100) AND (rDiscrepancyTimer_Horn_CA_s > 0.100) THEN
        bHornRes_Healthy_C := FALSE;
    END_IF;
END_IF;

(* Count Healthy Horn Transducers *)
nHealthyCount_Horn := 0;
IF bHornRes_Healthy_A THEN nHealthyCount_Horn := nHealthyCount_Horn + 1; END_IF;
IF bHornRes_Healthy_B THEN nHealthyCount_Horn := nHealthyCount_Horn + 1; END_IF;
IF bHornRes_Healthy_C THEN nHealthyCount_Horn := nHealthyCount_Horn + 1; END_IF;

(* Execute Bumpless Voted Horn Resonance Frequency Selection *)
IF nHealthyCount_Horn = 3 THEN
    rTempA := rHornResonanceFreq_A_kHz;
    rTempB := rHornResonanceFreq_B_kHz;
    rTempC := rHornResonanceFreq_C_kHz;
    IF (rTempA >= rTempB AND rTempA <= rTempC) OR (rTempA <= rTempB AND rTempA >= rTempC) THEN
        rVoted_HornResonance_kHz := rTempA;
    ELSIF (rTempB >= rTempA AND rTempB <= rTempC) OR (rTempB <= rTempA AND rTempB >= rTempC) THEN
        rVoted_HornResonance_kHz := rTempB;
    ELSE
        rVoted_HornResonance_kHz := rTempC;
    END_IF;
ELSIF nHealthyCount_Horn = 2 THEN
    IF bHornRes_Healthy_A AND bHornRes_Healthy_B THEN
        rVoted_HornResonance_kHz := 0.5 * (rHornResonanceFreq_A_kHz + rHornResonanceFreq_B_kHz);
    ELSIF bHornRes_Healthy_B AND bHornRes_Healthy_C THEN
        rVoted_HornResonance_kHz := 0.5 * (rHornResonanceFreq_B_kHz + rHornResonanceFreq_C_kHz);
    ELSE
        rVoted_HornResonance_kHz := 0.5 * (rHornResonanceFreq_C_kHz + rHornResonanceFreq_A_kHz);
    END_IF;
ELSIF nHealthyCount_Horn = 1 THEN
    IF bHornRes_Healthy_A THEN
        rVoted_HornResonance_kHz := rHornResonanceFreq_A_kHz;
    ELSIF bHornRes_Healthy_B THEN
        rVoted_HornResonance_kHz := rHornResonanceFreq_B_kHz;
    ELSE
        rVoted_HornResonance_kHz := rHornResonanceFreq_C_kHz;
    END_IF;
ELSE
    rVoted_HornResonance_kHz := 20.0; (* Safe fallback acoustic frequency setpoint *)
    bAlarm_Discrepancy_Horn := TRUE;
END_IF;
"""
    parts.append(phase1)

    # -------------------------------------------------------------------------
    # 7. PHASE 2: SAVITZKY-GOLAY FILTERING & STATE-SPACE OBSERVER
    # -------------------------------------------------------------------------
    phase2 = """
(* ==================================================================================================================== *)
(* PHASE 2: SAVITZKY-GOLAY 5-POINT FILTERING & FIRST-PRINCIPLES CYBER-PHYSICAL STATE-SPACE ESTIMATION                   *)
(* ==================================================================================================================== *)
(*
  Savitzky-Golay 5-Point Quadratic Convolution Coefficients:
    Smoothed Value: y_filt[0] = (-3*x[-2] + 12*x[-1] + 17*x[0] + 12*x[1] - 3*x[2]) / 35.0
    1st Derivative: dy/dt     = (-2*x[-2] - 1*x[-1] + 0*x[0] + 1*x[1] + 2*x[2]) / (10.0 * Ts)
*)

(* Shift Ring Buffers *)
FOR i := 4 TO 1 BY -1 DO
    rBuf_Tension[i]    := rBuf_Tension[i - 1];
    rBuf_SpindleVel[i] := rBuf_SpindleVel[i - 1];
    rBuf_DancerDefl[i] := rBuf_DancerDefl[i - 1];
    rBuf_EdgeOffset[i] := rBuf_EdgeOffset[i - 1];
END_FOR;

(* Load Newest Plant Samples *)
rBuf_Tension[0]    := rVoted_WebTension_N;
rBuf_SpindleVel[0] := rSpindleSurface_Vel_mps;
rBuf_DancerDefl[0] := rDancerArmDeflection_mm;
rBuf_EdgeOffset[0] := rVoted_EdgeOffset_um;

(* Compute 5-Point Savitzky-Golay Smoothed Values *)
rFiltered_Tension_N := (-3.0 * rBuf_Tension[4] + 12.0 * rBuf_Tension[3] + 17.0 * rBuf_Tension[2] + 12.0 * rBuf_Tension[1] - 3.0 * rBuf_Tension[0]) / 35.0;
rFiltered_TensionRate_Nps := (-2.0 * rBuf_Tension[4] - 1.0 * rBuf_Tension[3] + 0.0 * rBuf_Tension[2] + 1.0 * rBuf_Tension[1] + 2.0 * rBuf_Tension[0]) / (10.0 * rScanTime_s);

rFiltered_SpindleVel_mps := (-3.0 * rBuf_SpindleVel[4] + 12.0 * rBuf_SpindleVel[3] + 17.0 * rBuf_SpindleVel[2] + 12.0 * rBuf_SpindleVel[1] - 3.0 * rBuf_SpindleVel[0]) / 35.0;
rFiltered_SpindleAcc_mps2 := (-2.0 * rBuf_SpindleVel[4] - 1.0 * rBuf_SpindleVel[3] + 0.0 * rBuf_SpindleVel[2] + 1.0 * rBuf_SpindleVel[1] + 2.0 * rBuf_SpindleVel[0]) / (10.0 * rScanTime_s);

rFiltered_DancerDefl_mm := (-3.0 * rBuf_DancerDefl[4] + 12.0 * rBuf_DancerDefl[3] + 17.0 * rBuf_DancerDefl[2] + 12.0 * rBuf_DancerDefl[1] - 3.0 * rBuf_DancerDefl[0]) / 35.0;
rFiltered_DancerVel_mms := (-2.0 * rBuf_DancerDefl[4] - 1.0 * rBuf_DancerDefl[3] + 0.0 * rBuf_DancerDefl[2] + 1.0 * rBuf_DancerDefl[1] + 2.0 * rBuf_DancerDefl[0]) / (10.0 * rScanTime_s);

rFiltered_EdgeOffset_um := (-3.0 * rBuf_EdgeOffset[4] + 12.0 * rBuf_EdgeOffset[3] + 17.0 * rBuf_EdgeOffset[2] + 12.0 * rBuf_EdgeOffset[1] - 3.0 * rBuf_EdgeOffset[0]) / 35.0;
rFiltered_EdgeVel_ums := (-2.0 * rBuf_EdgeOffset[4] - 1.0 * rBuf_EdgeOffset[3] + 0.0 * rBuf_EdgeOffset[2] + 1.0 * rBuf_EdgeOffset[1] + 2.0 * rBuf_EdgeOffset[0]) / (10.0 * rScanTime_s);

(* Update Dynamic Mandrel Winding Radius & Spindle Inertia Mechanics *)
rCalculated_SurfaceVel_mps := rFiltered_SpindleVel_mps;
rCalculated_WoundLength_m := rCalculated_WoundLength_m + (rCalculated_SurfaceVel_mps * rScanTime_s);

(* Calculate Instantaneous Radius R(t) from Archimedean Spiral Formulation *)
rCalculated_WoundRadius_m := SQRT((rBareMandrelRadius_m * rBareMandrelRadius_m) + ((2.0 / 3.1415926535) * rEffectiveLayerThickness_m * rCalculated_WoundLength_m));
IF rCalculated_WoundRadius_m < rBareMandrelRadius_m THEN
    rCalculated_WoundRadius_m := rBareMandrelRadius_m;
END_IF;

(* Calculate Instantaneous Spindle Rotary Inertia J(t) *)
rCalculated_SpindleInertia_kgm2 := rBareMandrelInertia_kgm2 + (0.5 * 3.1415926535 * rEffectiveWebDensity_kgm3 * rCompositeWebWidth_m * ((rCalculated_WoundRadius_m * rCalculated_WoundRadius_m * rCalculated_WoundRadius_m * rCalculated_WoundRadius_m) - (rBareMandrelRadius_m * rBareMandrelRadius_m * rBareMandrelRadius_m * rBareMandrelRadius_m)));

(* Construct Measured Plant Observation Vector y_Measured[k] *)
y_Measured[1] := rFiltered_Tension_N - rTensionSetpoint_N;
y_Measured[2] := rFiltered_SpindleVel_mps - rTargetWindingSpeed_mps;
y_Measured[3] := rFiltered_DancerDefl_mm;
y_Measured[4] := rFiltered_EdgeOffset_um;

(* Model Predicted Measurement Output: y_pred = C * x_state + D * u_control *)
FOR i := 1 TO 4 DO
    rSumAccumulator := 0.0;
    FOR j := 1 TO 4 DO
        rSumAccumulator := rSumAccumulator + (C_Matrix[i, j] * x_State[j]) + (D_Matrix[i, j] * u_Control[j]);
    END_FOR;
    y_Predicted[i] := rSumAccumulator;
    y_Residual[i]  := y_Measured[i] - y_Predicted[i];
END_FOR;

(* Luenberger State Observer Correction: x_est = x_state + L * y_residual *)
FOR i := 1 TO 4 DO
    rSumAccumulator := 0.0;
    FOR j := 1 TO 4 DO
        rSumAccumulator := rSumAccumulator + (L_Observer[i, j] * y_Residual[j]);
    END_FOR;
    x_StateEst[i] := x_State[i] + rSumAccumulator;
END_FOR;

(* Propagate Next System State Vector: x[k+1] = A * x_est + B * u_control *)
FOR i := 1 TO 4 DO
    rSumAccumulator := 0.0;
    FOR j := 1 TO 4 DO
        rSumAccumulator := rSumAccumulator + (A_Matrix[i, j] * x_StateEst[j]) + (B_Matrix[i, j] * u_Control[j]);
    END_FOR;
    x_StateNext[i] := rSumAccumulator;
END_FOR;

(* Latch Propagated State for Real-Time Execution *)
FOR i := 1 TO 4 DO
    x_State[i] := x_StateNext[i];
END_FOR;
"""
    parts.append(phase2)

    # -------------------------------------------------------------------------
    # 8. PHASE 3: RECEDING-HORIZON MPC WITH PGD & SLEW LIMITS
    # -------------------------------------------------------------------------
    phase3 = """
(* ==================================================================================================================== *)
(* PHASE 3: RECEDING-HORIZON MPC WITH ADJOINT COSTATE RECURSION & PROJECTED GRADIENT DESCENT                            *)
(* ==================================================================================================================== *)
(*
  Horizon Parameters: Prediction Horizon Np = 5, Control Horizon Nc = 3.
  Iterative Projected Gradient Descent (PGD) with analytical adjoint costate backward unrolling:
    1. Initialize control trajectory u_Horizon[j, :] from previous optimal solution.
    2. Unroll forward state trajectory x_Pred[j, :] for j = 1 to 5.
    3. Calculate backward adjoint costate vectors lambda_Costate[j, :] from terminal stage backwards.
    4. Calculate exact cost gradient nabla_{u_j} J = 2*R*u + 2*S*Delta_u + B^T * lambda_{j+1}.
    5. Update controls with step alpha, clamp slew rates, and project onto hard box constraints [u_min, u_max].
*)

(* Define Desired State Target References *)
x_Target[1] := 0.0; (* Zero web tension error *)
x_Target[2] := 0.0; (* Zero surface velocity error *)
x_Target[3] := 0.0; (* Zero dancer deflection *)
x_Target[4] := 0.0; (* Zero separator lateral edge offset *)

(* Warm-Start Control Trajectory Shift *)
FOR j := 1 TO 4 DO
    u_Horizon[1, j] := u_Horizon[2, j];
    u_Horizon[2, j] := u_Horizon[3, j];
    u_Horizon[3, j] := u_Horizon[3, j];
END_FOR;

(* Projected Gradient Descent Iteration Loop (4 Iterations per 1.0 ms cycle) *)
FOR nPGD_Iter := 1 TO 4 DO

    (* Step 3A: Forward State Trajectory Simulation across Horizon Np = 5 *)
    FOR i := 1 TO 4 DO
        (* Step 1 (j = 1) from Current State Estimate *)
        rSumAccumulator := 0.0;
        FOR k := 1 TO 4 DO
            rSumAccumulator := rSumAccumulator + (A_Matrix[i, k] * x_StateEst[k]) + (B_Matrix[i, k] * u_Horizon[1, k]);
        END_FOR;
        x_Pred[1, i] := rSumAccumulator;
    END_FOR;

    FOR j := 2 TO 5 DO
        FOR i := 1 TO 4 DO
            rSumAccumulator := 0.0;
            FOR k := 1 TO 4 DO
                IF j <= 3 THEN
                    rSumAccumulator := rSumAccumulator + (A_Matrix[i, k] * x_Pred[j - 1, k]) + (B_Matrix[i, k] * u_Horizon[j, k]);
                ELSE
                    rSumAccumulator := rSumAccumulator + (A_Matrix[i, k] * x_Pred[j - 1, k]) + (B_Matrix[i, k] * u_Horizon[3, k]);
                END_IF;
            END_FOR;
            x_Pred[j, i] := rSumAccumulator;
        END_FOR;
    END_FOR;

    (* Step 3B: Backward Adjoint Costate Vector Recursion *)
    (* Terminal Costate: lambda_Costate[5, :] = 2 * P * (x_Pred[5, :] - x_Target[:]) *)
    FOR i := 1 TO 4 DO
        lambda_Costate[5, i] := 2.0 * P_Terminal[i] * (x_Pred[5, i] - x_Target[i]);
    END_FOR;

    (* Backward Unrolling: lambda[j, :] = 2 * Q * (x_Pred[j, :] - x_Target[:]) + A^T * lambda[j+1, :] *)
    FOR j := 4 TO 1 BY -1 DO
        FOR i := 1 TO 4 DO
            rSumAccumulator := 0.0;
            FOR k := 1 TO 4 DO
                rSumAccumulator := rSumAccumulator + (A_Matrix[k, i] * lambda_Costate[j + 1, k]);
            END_FOR;
            lambda_Costate[j, i] := (2.0 * Q_Weight[i] * (x_Pred[j, i] - x_Target[i])) + rSumAccumulator;
        END_FOR;
    END_FOR;

    (* Step 3C: Compute Analytical Gradient and Update Controls with Slew Limiting *)
    FOR j := 1 TO 3 DO
        FOR i := 1 TO 4 DO
            (* Compute Control Delta Rate from Previous Stage *)
            IF j = 1 THEN
                rDeltaControl := u_Horizon[1, i] - u_ControlPrev[i];
            ELSE
                rDeltaControl := u_Horizon[j, i] - u_Horizon[j - 1, i];
            END_IF;

            (* Compute Adjoint Input Coupling Gradient: B^T * lambda[j, :] *)
            rSumAccumulator := 0.0;
            FOR k := 1 TO 4 DO
                rSumAccumulator := rSumAccumulator + (B_Matrix[k, i] * lambda_Costate[j, k]);
            END_FOR;

            (* Composite Cost Gradient: nabla J = 2*R*u + 2*S*Delta_u + B^T * lambda *)
            grad_Cost[j, i] := (2.0 * R_Weight[i] * u_Horizon[j, i]) + (2.0 * S_Weight[i] * rDeltaControl) + rSumAccumulator;

            (* Gradient Descent Step *)
            u_Horizon[j, i] := u_Horizon[j, i] - (rPGD_AlphaStep * grad_Cost[j, i]);

            (* Slew Rate Clamping *)
            IF j = 1 THEN
                IF (u_Horizon[1, i] - u_ControlPrev[i]) > slew_RateMax[i] THEN
                    u_Horizon[1, i] := u_ControlPrev[i] + slew_RateMax[i];
                ELSIF (u_Horizon[1, i] - u_ControlPrev[i]) < -slew_RateMax[i] THEN
                    u_Horizon[1, i] := u_ControlPrev[i] - slew_RateMax[i];
                END_IF;
            ELSE
                IF (u_Horizon[j, i] - u_Horizon[j - 1, i]) > slew_RateMax[i] THEN
                    u_Horizon[j, i] := u_Horizon[j - 1, i] + slew_RateMax[i];
                ELSIF (u_Horizon[j, i] - u_Horizon[j - 1, i]) < -slew_RateMax[i] THEN
                    u_Horizon[j, i] := u_Horizon[j - 1, i] - slew_RateMax[i];
                END_IF;
            END_IF;

            (* Hard Actuator Saturation Bounds Projection *)
            IF u_Horizon[j, i] > u_MaxSat[i] THEN
                u_Horizon[j, i] := u_MaxSat[i];
            ELSIF u_Horizon[j, i] < u_MinSat[i] THEN
                u_Horizon[j, i] := u_MinSat[i];
            END_IF;
        END_FOR;
    END_FOR;

END_FOR;

(* Apply First Optimal Control Vector to Physical Plant Actuators *)
FOR i := 1 TO 4 DO
    u_ControlPrev[i] := u_Control[i];
    u_Control[i]     := u_Horizon[1, i];
END_FOR;

(* Assign Closed-Loop Dynamic Actuator Commands *)
rSpindleServo_TorqueCmd_Nm       := u_Control[1];
rDancerPneumatic_PressureCmd_bar := u_Control[2];
rEPC_SteeringMotor_VelCmd_mms    := u_Control[3];
"""
    parts.append(phase3)

    # -------------------------------------------------------------------------
    # 9. PHASE 4: 14-STAGE DETERMINISTIC PACKML FINITE STATE MACHINE
    # -------------------------------------------------------------------------
    phase4 = """
(* ==================================================================================================================== *)
(* PHASE 4: 14-STAGE DETERMINISTIC PRODUCTION FINITE STATE MACHINE (PACKML TR88.00.02)                                  *)
(* ==================================================================================================================== *)
(*
  PackML Production State Hierarchy:
    State 0:  STOPPED / SAFE_SHUTDOWN (Actuators isolated, safe brakes locked)
    State 1:  REEL_PREP_AND_SPLICING (Electrode reel clamp, vacuum table verification)
    State 2:  WEB_THREADING_VACUUM (Low-speed threading belt drive, dancer engagement)
    State 3:  TENSION_SYNC_RAMP (Closed-loop MPC tension ramp from 5.0 N to 25.0 N setpoint)
    State 4:  HIGH_SPEED_WINDING (Continuous cylindrical winding up to 15.0 m/s)
    State 5:  LASER_TAB_NOTCHING_FLYING (On-the-fly continuous shingled foil tab cutting)
    State 6:  OPTICAL_EDGE_INSPECTION (Sub-pixel line-scan vision overhang inspection)
    State 7:  SEPARATOR_CUT_AND_TAPE (Deceleration, guillotine cut, terminating tape wrap)
    State 8:  CORE_MANDREL_COLLAPSE (Spindle pneumatic collapse & mandrel retraction)
    State 9:  JELLYROLL_TRANSFER_NEST (Pick-and-place transfer to multi-point welding nest)
    State 10: ULTRASONIC_TAB_FUSION (Multi-point ultrasonic horn fusion to busbar)
    State 11: WELD_INTEGRITY_KELVIN_TEST (4-wire Kelvin micro-ohm & shear force audit)
    State 12: GOOD_CELL_DISCHARGE (Conforming 4680 cell outfeed to canning line)
    State 13: REJECT_CELL_PURGE (Defective cell diverted to scrap bin)
    State 14: INTERLOCK_HOLD_ABORTED (Emergency decelerated braking, safe laser/horn isolation)
*)

(* Evaluate State Transition Pulse & Accumulate Dwell Times *)
IF nPackML_State <> nPackML_StatePrev THEN
    bPackML_StateChanged := TRUE;
    rStateDwellTimer_s   := 0.0;
    nPackML_StatePrev    := nPackML_State;
ELSE
    bPackML_StateChanged := FALSE;
    rStateDwellTimer_s   := rStateDwellTimer_s + rScanTime_s;
END_IF;

(* Master Safety Circuit Interlock Override *)
IF NOT bEmergencyStop THEN
    nPackML_State := 14; (* Direct jump to STATE 14: INTERLOCK_HOLD_ABORTED *)
END_IF;

CASE nPackML_State OF

    0: (* STATE 0: STOPPED / SAFE_SHUTDOWN *)
        bBusy                    := FALSE;
        bDone                    := FALSE;
        rSpindleServo_VelocityCmd_rpm := 0.0;
        bSeparatorCutter_Trigger := FALSE;
        bTapeApplicator_Trigger  := FALSE;
        bMandrelCollapse_Actuator:= FALSE;
        rLaserNotchTrigger_Duty_pct := 0.0;
        rUltrasonicGenerator_PowerCmd_pct := 0.0;
        rWeldCylinder_DownforceCmd_kN := 0.0;
        IF bExecute AND bAutoMode AND bEmergencyStop THEN
            nPackML_State := 1; (* Proceed to Reel Preparation *)
        END_IF;

    1: (* STATE 1: REEL_PREP_AND_SPLICING *)
        bBusy := TRUE;
        bDone := FALSE;
        rCycleTimer_Internal := 0.0;
        rCalculated_WoundLength_m := 0.0;
        rCalculated_WoundRadius_m := rBareMandrelRadius_m;
        nTotalTabsSlitCurrentCell := 0;
        rWeldEnergyAccumulator_Joules := 0.0;
        bWindingCompleteFlag := FALSE;
        bTabNotchingCompleteFlag := FALSE;
        bFusionCompleteFlag := FALSE;
        bJellyrollConforming := FALSE;
        bJellyrollReject := FALSE;

        (* Check Reel Chuck Clamping and Splice Table Vacuum *)
        IF bReelChuckClamped AND (rStateDwellTimer_s > 0.400) THEN
            nPackML_State := 2; (* Advance to Web Threading *)
        END_IF;

    2: (* STATE 2: WEB_THREADING_VACUUM *)
        bBusy := TRUE;
        (* Low-Speed Creep Speed for Web Engagement *)
        rSpindleServo_VelocityCmd_rpm := 60.0;
        rDancerPneumatic_PressureCmd_bar := 1.5;
        IF (rCalculated_WoundLength_m > 0.150) AND (rStateDwellTimer_s > 0.800) THEN
            nPackML_State := 3; (* Advance to Tension Synchronization *)
        END_IF;

    3: (* STATE 3: TENSION_SYNC_RAMP *)
        bBusy := TRUE;
        (* Ramp Web Tension from 5.0 N to Setpoint 25.0 N *)
        rSpindleServo_VelocityCmd_rpm := 180.0;
        IF (rVoted_WebTension_N >= (rTensionSetpoint_N - 2.0)) AND (rStateDwellTimer_s > 0.500) THEN
            nPackML_State := 4; (* Advance to High-Speed Winding *)
        ELSIF rStateDwellTimer_s > 4.000 THEN
            (* Tension Sync Timeout Trip *)
            bAlarm_LL_Tension := TRUE;
            nPackML_State := 13;
        END_IF;

    4: (* STATE 4: HIGH_SPEED_WINDING *)
        bBusy := TRUE;
        (* Accelerate Spindle Mandrel up to Cruising Surface Speed 15.0 m/s *)
        rMandrelAngularVel_rads := rTargetWindingSpeed_mps / rCalculated_WoundRadius_m;
        rSpindleServo_VelocityCmd_rpm := (rMandrelAngularVel_rads * 60.0) / (2.0 * 3.1415926535);
        IF rSpindleServo_VelocityCmd_rpm > 5500.0 THEN
            rSpindleServo_VelocityCmd_rpm := 5500.0;
        END_IF;

        (* Check If Ready for Flying Laser Tab Notching *)
        IF (rCalculated_WoundLength_m > 0.500) AND NOT bTabNotchingCompleteFlag THEN
            nPackML_State := 5; (* Interleave Flying Laser Tab Slitter *)
        ELSIF rCalculated_WoundLength_m >= rTargetWoundLength_m THEN
            bWindingCompleteFlag := TRUE;
            nPackML_State := 6; (* Advance to Metrology Inspection *)
        END_IF;

    5: (* STATE 5: LASER_TAB_NOTCHING_FLYING *)
        bBusy := TRUE;
        (* Continue Winding while Cutting Continuous Shingled Tabs on-the-fly *)
        rMandrelAngularVel_rads := rTargetWindingSpeed_mps / rCalculated_WoundRadius_m;
        rSpindleServo_VelocityCmd_rpm := (rMandrelAngularVel_rads * 60.0) / (2.0 * 3.1415926535);

        (* Check If Target Web Length Reached *)
        IF rCalculated_WoundLength_m >= (rTargetWoundLength_m - 0.250) THEN
            bTabNotchingCompleteFlag := TRUE;
            rLaserNotchTrigger_Duty_pct := 0.0;
            nPackML_State := 6; (* Advance to Optical Overhang Inspection *)
        END_IF;

    6: (* STATE 6: OPTICAL_ALIGNMENT_INSPECTION *)
        bBusy := TRUE;
        (* Decelerate Spindle to Splicing Velocity *)
        rSpindleServo_VelocityCmd_rpm := 120.0;
        IF (rLineScanCameraOverhang_um > 80.0) THEN
            bAlarm_HH_OverhangViolation := TRUE;
        END_IF;

        IF rStateDwellTimer_s > 0.350 THEN
            IF bAlarm_HH_OverhangViolation THEN
                nPackML_State := 13; (* Divert Overhang Defect to Reject *)
            ELSE
                nPackML_State := 7; (* Advance to Separator Cut and Tape *)
            END_IF;
        END_IF;

    7: (* STATE 7: SEPARATOR_CUT_AND_TAPE *)
        bBusy := TRUE;
        rSpindleServo_VelocityCmd_rpm := 30.0;
        bSeparatorCutter_Trigger := TRUE;
        IF rStateDwellTimer_s > 0.250 THEN
            bTapeApplicator_Trigger := TRUE;
        END_IF;

        IF rStateDwellTimer_s > 0.750 THEN
            bSeparatorCutter_Trigger := FALSE;
            bTapeApplicator_Trigger  := FALSE;
            rSpindleServo_VelocityCmd_rpm := 0.0;
            bTapeWrappedFlag := TRUE;
            nPackML_State := 8; (* Advance to Core Mandrel Collapse *)
        END_IF;

    8: (* STATE 8: CORE_MANDREL_COLLAPSE *)
        bBusy := TRUE;
        rSpindleServo_VelocityCmd_rpm := 0.0;
        bMandrelCollapse_Actuator := TRUE;
        IF bCoreMandrelCollapsed OR (rStateDwellTimer_s > 0.500) THEN
            bMandrelExtractedFlag := TRUE;
            nPackML_State := 9; (* Advance to Transfer Nest *)
        END_IF;

    9: (* STATE 9: JELLYROLL_TRANSFER_NEST *)
        bBusy := TRUE;
        bMandrelCollapse_Actuator := FALSE;
        rJellyrollTransfer_VelocityCmd_mms := 650.0;
        IF bJellyrollGripperLatched AND (rStateDwellTimer_s > 0.850) THEN
            rJellyrollTransfer_VelocityCmd_mms := 0.0;
            bTransferToNestCompleteFlag := TRUE;
            nPackML_State := 10; (* Advance to Ultrasonic Tab Fusion *)
        ELSIF rStateDwellTimer_s > 3.000 THEN
            nPackML_State := 13; (* Transfer Timeout *)
        END_IF;

    10: (* STATE 10: ULTRASONIC_TAB_FUSION *)
        bBusy := TRUE;
        (* Lower Ultrasonic Horn and Apply Downforce *)
        rWeldCylinder_DownforceCmd_kN := 2.25;
        IF (rWeldActuatorDownforce_kN >= 2.10) AND (rStateDwellTimer_s > 0.200) THEN
            bWeldCycleActive := TRUE;
            rUltrasonicGenerator_PowerCmd_pct := 85.0;
            rUltrasonicHorn_FreqSetpoint_kHz  := rVoted_HornResonance_kHz;
        END_IF;

        IF bFusionCompleteFlag OR (rWeldEnergyAccumulator_Joules >= rWeldTargetEnergy_Joules) THEN
            bWeldCycleActive := FALSE;
            rUltrasonicGenerator_PowerCmd_pct := 0.0;
            rWeldCylinder_DownforceCmd_kN     := 0.0;
            nPackML_State := 11; (* Advance to Kelvin & Shear Verification *)
        ELSIF rStateDwellTimer_s > rWeldTimeoutLimit_s THEN
            bAlarm_HH_WeldTimeout := TRUE;
            bWeldCycleActive := FALSE;
            rUltrasonicGenerator_PowerCmd_pct := 0.0;
            rWeldCylinder_DownforceCmd_kN     := 0.0;
            nPackML_State := 13; (* Weld Energy Timeout Reject *)
        END_IF;

    11: (* STATE 11: WELD_INTEGRITY_KELVIN_TEST *)
        bBusy := TRUE;
        (* 4-Wire Micro-Ohm Kelvin Resistance Audit *)
        IF (rFourWireKelvinResistance_uOhm <= 120.0) AND (rFourWireKelvinResistance_uOhm > 5.0) THEN
            bKelvinTestPassed := TRUE;
        ELSE
            bAlarm_HH_KelvinResistance := TRUE;
            bKelvinTestPassed := FALSE;
        END_IF;

        (* In-situ Shear Load Audit *)
        IF (rWeldShearPullForce_N >= 140.0) THEN
            bShearTestPassed := TRUE;
        ELSE
            bAlarm_LL_WeldShearForce := TRUE;
            bShearTestPassed := FALSE;
        END_IF;

        IF rStateDwellTimer_s > 0.350 THEN
            IF bKelvinTestPassed AND bShearTestPassed THEN
                nPackML_State := 12; (* Advance to Good Cell Discharge *)
            ELSE
                nPackML_State := 13; (* Route to Reject Purge *)
            END_IF;
        END_IF;

    12: (* STATE 12: GOOD_CELL_DISCHARGE *)
        bBusy := TRUE;
        bJellyrollConforming := TRUE;
        bJellyrollReject     := FALSE;
        rJellyrollTransfer_VelocityCmd_mms := 800.0;
        IF bDownstreamCanLineReady AND (rStateDwellTimer_s > 0.400) THEN
            nCycleCellCount_Passed := nCycleCellCount_Passed + 1;
            nCycleCellCount_Total  := nCycleCellCount_Total + 1;
            rCycleTime_LastCompleted_s := rCycleTimer_Internal;
            bDone := TRUE;
            bBusy := FALSE;
            nPackML_State := 1; (* Restart Next 4680 Cell Production Cycle *)
        END_IF;

    13: (* STATE 13: REJECT_CELL_PURGE *)
        bBusy := TRUE;
        bJellyrollConforming := FALSE;
        bJellyrollReject     := TRUE;
        rSpindleServo_VelocityCmd_rpm := 0.0;
        rUltrasonicGenerator_PowerCmd_pct := 0.0;
        rLaserNotchTrigger_Duty_pct := 0.0;
        rWeldCylinder_DownforceCmd_kN := 0.0;
        rJellyrollTransfer_VelocityCmd_mms := -450.0; (* Divert to Reject Chute *)
        IF rStateDwellTimer_s > 0.800 THEN
            nCycleCellCount_Rejected := nCycleCellCount_Rejected + 1;
            nCycleCellCount_Total    := nCycleCellCount_Total + 1;
            rCycleTime_LastCompleted_s := rCycleTimer_Internal;
            bDone := FALSE;
            bBusy := FALSE;
            IF bAutoMode AND NOT bError THEN
                nPackML_State := 1; (* Clean Recovery to Next Cycle *)
            ELSE
                nPackML_State := 0; (* Hold in Stopped *)
            END_IF;
        END_IF;

    14: (* STATE 14: INTERLOCK_HOLD_ABORTED *)
        bBusy := FALSE;
        bDone := FALSE;
        bError := TRUE;
        bEmergencyStopLatched := TRUE;
        rSpindleServo_VelocityCmd_rpm := 0.0;
        rSpindleServo_TorqueCmd_Nm := 0.0;
        rUltrasonicGenerator_PowerCmd_pct := 0.0;
        rLaserNotchTrigger_Duty_pct := 0.0;
        rWeldCylinder_DownforceCmd_kN := 0.0;
        bSeparatorCutter_Trigger := FALSE;
        bTapeApplicator_Trigger := FALSE;
        bMandrelCollapse_Actuator := FALSE;
        IF bEmergencyStop AND bReset THEN
            bEmergencyStopLatched := FALSE;
            bError := FALSE;
            nPackML_State := 0; (* Return to Stopped State upon Reset *)
        END_IF;

END_CASE;

(* Active PackML State Index Assignment *)
nActiveState := nPackML_State;
"""
    parts.append(phase4)

    # -------------------------------------------------------------------------
    # 10. PHASE 5: FLYING LASER TAB NOTCHING & ULTRASONIC ENERGY DIRECTOR
    # -------------------------------------------------------------------------
    phase5 = """
(* ==================================================================================================================== *)
(* PHASE 5: HIGH-SPEED FLYING LASER TAB NOTCHING & ULTRASONIC ENERGY DIRECTOR                                           *)
(* ==================================================================================================================== *)
(*
  Sub-Phase 5A: High-Speed Flying Laser Galvo Synchronization:
    Continuous shingled foil tab cutting without stopping the winding web:
      - Line speed up to 15.0 [m/s].
      - Galvo X-axis tracks web surface speed synchronously: X_galvo(t) = v_web * (t - t_start).
      - Galvo Y-axis traverses tab notching contour: trapezoidal foil profile cut.
      - Return stroke: high-speed return to next tab trigger point at 35.0 [m/s].
*)
IF (nPackML_State = 5) AND bLaserEmissionReady THEN
    rLaserNotchPhase_Accumulator_mm := rLaserNotchPhase_Accumulator_mm + (rCalculated_SurfaceVel_mps * 1000.0 * rScanTime_s);

    (* Check Tab Pitch Interval *)
    IF (rLaserNotchPhase_Accumulator_mm >= rLaserTabPitch_mm) AND NOT bLaserCutActive THEN
        bLaserCutActive := TRUE;
        rLaserCutDuration_Internal_s := 0.0;
        rLaserNotchPhase_Accumulator_mm := rLaserNotchPhase_Accumulator_mm - rLaserTabPitch_mm;
        nTotalTabsSlitCurrentCell := nTotalTabsSlitCurrentCell + 1;
    END_IF;

    IF bLaserCutActive THEN
        rLaserCutDuration_Internal_s := rLaserCutDuration_Internal_s + rScanTime_s;
        rLaserNotchTrigger_Duty_pct := 92.5;

        (* Galvo Kinematic Tracking Equations *)
        rLaserGalvo_X_Cmd_mm := (rCalculated_SurfaceVel_mps * 1000.0 * rLaserCutDuration_Internal_s) - (rLaserTabWidth_mm * 0.5);
        rLaserGalvo_Y_Cmd_mm := rLaserTabHeight_mm * SIN(3.1415926535 * (rLaserCutDuration_Internal_s / 0.0035));

        (* Cut Completion: Typical Notching Pulse = 3.5 ms at 15 m/s *)
        IF rLaserCutDuration_Internal_s >= 0.0035 THEN
            bLaserCutActive := FALSE;
            rLaserNotchTrigger_Duty_pct := 0.0;
            rLaserGalvo_X_Cmd_mm := 0.0;
            rLaserGalvo_Y_Cmd_mm := 0.0;
        END_IF;
    ELSE
        rLaserNotchTrigger_Duty_pct := 0.0;
        rLaserGalvo_X_Cmd_mm := 0.0;
        rLaserGalvo_Y_Cmd_mm := 0.0;
    END_IF;
ELSE
    bLaserCutActive := FALSE;
    rLaserNotchTrigger_Duty_pct := 0.0;
    rLaserGalvo_X_Cmd_mm := 0.0;
    rLaserGalvo_Y_Cmd_mm := 0.0;
END_IF;

(*
  Sub-Phase 5B: Ultrasonic Energy Director Integration:
    True acoustic energy delivered: E_weld = Integral( P_actual(t) dt )
    Electromechanical Dynamic Horn Impedance: Z_horn = (V_rms / I_rms) = P_active / (I_horn^2)
*)
IF bWeldCycleActive THEN
    rWeldTimer_Internal_s := rWeldTimer_Internal_s + rScanTime_s;
    rWeldEnergyAccumulator_Joules := rWeldEnergyAccumulator_Joules + (rUltrasonicActivePower_W * rScanTime_s);
    rHornDynamicImpedance_Ohm     := rHornAcousticImpedance_Ohm;

    IF rWeldEnergyAccumulator_Joules >= rWeldTargetEnergy_Joules THEN
        bFusionCompleteFlag := TRUE;
    END_IF;
ELSE
    rWeldTimer_Internal_s := 0.0;
END_IF;
"""
    parts.append(phase5)

    # -------------------------------------------------------------------------
    # 11. PHASE 6: ISA-18.2 ALARMS & BIT-PACKED STATUS WORDS
    # -------------------------------------------------------------------------
    phase6 = """
(* ==================================================================================================================== *)
(* PHASE 6: ISA-18.2 MULTI-TIER ALARMS WITH DEADBAND HYSTERESIS & 32-BIT BIT-PACKED WORDS                               *)
(* ==================================================================================================================== *)

(* --- Web Tension ISA-18.2 Alarms with 1.0 [N] Deadband Hysteresis --- *)
(* Low-Low Trip (12.0 N) *)
IF rVoted_WebTension_N <= rLimit_LL_Tension THEN
    bAlarm_LL_Tension := TRUE;
ELSIF rVoted_WebTension_N >= (rLimit_LL_Tension + rHyst_Tension) THEN
    bAlarm_LL_Tension := FALSE;
END_IF;

(* Low Warning (18.0 N) *)
IF rVoted_WebTension_N <= rLimit_L_Tension THEN
    bAlarm_L_Tension := TRUE;
ELSIF rVoted_WebTension_N >= (rLimit_L_Tension + rHyst_Tension) THEN
    bAlarm_L_Tension := FALSE;
END_IF;

(* High Warning (32.0 N) *)
IF rVoted_WebTension_N >= rLimit_H_Tension THEN
    bAlarm_H_Tension := TRUE;
ELSIF rVoted_WebTension_N <= (rLimit_H_Tension - rHyst_Tension) THEN
    bAlarm_H_Tension := FALSE;
END_IF;

(* High-High Trip (38.0 N) *)
IF rVoted_WebTension_N >= rLimit_HH_Tension THEN
    bAlarm_HH_Tension := TRUE;
ELSIF rVoted_WebTension_N <= (rLimit_HH_Tension - rHyst_Tension) THEN
    bAlarm_HH_Tension := FALSE;
END_IF;

(* --- Separator Lateral Alignment ISA-18.2 Alarms with 5.0 [um] Deadband Hysteresis --- *)
(* Low-Low Trip (-60.0 um) *)
IF rVoted_EdgeOffset_um <= rLimit_LL_Edge THEN
    bAlarm_LL_EdgeOffset := TRUE;
ELSIF rVoted_EdgeOffset_um >= (rLimit_LL_Edge + rHyst_Edge) THEN
    bAlarm_LL_EdgeOffset := FALSE;
END_IF;

(* Low Warning (-35.0 um) *)
IF rVoted_EdgeOffset_um <= rLimit_L_Edge THEN
    bAlarm_L_EdgeOffset := TRUE;
ELSIF rVoted_EdgeOffset_um >= (rLimit_L_Edge + rHyst_Edge) THEN
    bAlarm_L_EdgeOffset := FALSE;
END_IF;

(* High Warning (+35.0 um) *)
IF rVoted_EdgeOffset_um >= rLimit_H_Edge THEN
    bAlarm_H_EdgeOffset := TRUE;
ELSIF rVoted_EdgeOffset_um <= (rLimit_H_Edge - rHyst_Edge) THEN
    bAlarm_H_EdgeOffset := FALSE;
END_IF;

(* High-High Trip (+60.0 um) *)
IF rVoted_EdgeOffset_um >= rLimit_HH_Edge THEN
    bAlarm_HH_EdgeOffset := TRUE;
ELSIF rVoted_EdgeOffset_um <= (rLimit_HH_Edge - rHyst_Edge) THEN
    bAlarm_HH_EdgeOffset := FALSE;
END_IF;

(* --- Ultrasonic Horn Resonance Frequency ISA-18.2 Alarms with 0.05 [kHz] Hysteresis --- *)
(* Low-Low Detuning Trip (19.40 kHz) *)
IF rVoted_HornResonance_kHz <= rLimit_LL_HornFreq THEN
    bAlarm_LL_HornFreq := TRUE;
ELSIF rVoted_HornResonance_kHz >= (rLimit_LL_HornFreq + rHyst_HornFreq) THEN
    bAlarm_LL_HornFreq := FALSE;
END_IF;

(* Low Detuning Warning (19.70 kHz) *)
IF rVoted_HornResonance_kHz <= rLimit_L_HornFreq THEN
    bAlarm_L_HornFreq := TRUE;
ELSIF rVoted_HornResonance_kHz >= (rLimit_L_HornFreq + rHyst_HornFreq) THEN
    bAlarm_L_HornFreq := FALSE;
END_IF;

(* High Detuning Warning (20.30 kHz) *)
IF rVoted_HornResonance_kHz >= rLimit_H_HornFreq THEN
    bAlarm_H_HornFreq := TRUE;
ELSIF rVoted_HornResonance_kHz <= (rLimit_H_HornFreq - rHyst_HornFreq) THEN
    bAlarm_H_HornFreq := FALSE;
END_IF;

(* High-High Detuning Trip (20.60 kHz) *)
IF rVoted_HornResonance_kHz >= rLimit_HH_HornFreq THEN
    bAlarm_HH_HornFreq := TRUE;
ELSIF rVoted_HornResonance_kHz <= (rLimit_HH_HornFreq - rHyst_HornFreq) THEN
    bAlarm_HH_HornFreq := FALSE;
END_IF;

(* --- Ultrasonic Horn Acoustic Impedance ISA-18.2 Alarms with 5.0 [Ohm] Hysteresis --- *)
(* High Warning (180.0 Ohm) *)
IF rHornAcousticImpedance_Ohm >= rLimit_H_Impedance THEN
    bAlarm_H_HornImpedance := TRUE;
ELSIF rHornAcousticImpedance_Ohm <= (rLimit_H_Impedance - rHyst_Impedance) THEN
    bAlarm_H_HornImpedance := FALSE;
END_IF;

(* High-High Trip (260.0 Ohm) *)
IF rHornAcousticImpedance_Ohm >= rLimit_HH_Impedance THEN
    bAlarm_HH_HornImpedance := TRUE;
ELSIF rHornAcousticImpedance_Ohm <= (rLimit_HH_Impedance - rHyst_Impedance) THEN
    bAlarm_HH_HornImpedance := FALSE;
END_IF;

(* --- Laser Beam Optical Power ISA-18.2 Alarms with 5.0 [W] Hysteresis --- *)
(* Low-Low Trip (180.0 W) *)
IF rLaserBeamPower_Actual_W <= rLimit_LL_LaserPower THEN
    bAlarm_LL_LaserPower := TRUE;
ELSIF rLaserBeamPower_Actual_W >= (rLimit_LL_LaserPower + rHyst_LaserPower) THEN
    bAlarm_LL_LaserPower := FALSE;
END_IF;

(* Low Warning (210.0 W) *)
IF rLaserBeamPower_Actual_W <= rLimit_L_LaserPower THEN
    bAlarm_L_LaserPower := TRUE;
ELSIF rLaserBeamPower_Actual_W >= (rLimit_L_LaserPower + rHyst_LaserPower) THEN
    bAlarm_L_LaserPower := FALSE;
END_IF;

(* High Warning (260.0 W) *)
IF rLaserBeamPower_Actual_W >= rLimit_H_LaserPower THEN
    bAlarm_H_LaserPower := TRUE;
ELSIF rLaserBeamPower_Actual_W <= (rLimit_H_LaserPower - rHyst_LaserPower) THEN
    bAlarm_H_LaserPower := FALSE;
END_IF;

(* High-High Trip (285.0 W) *)
IF rLaserBeamPower_Actual_W >= rLimit_HH_LaserPower THEN
    bAlarm_HH_LaserPower := TRUE;
ELSIF rLaserBeamPower_Actual_W <= (rLimit_HH_LaserPower - rHyst_LaserPower) THEN
    bAlarm_HH_LaserPower := FALSE;
END_IF;

(* --- Mandrel Bearing Temperature ISA-18.2 Alarms with 2.0 [deg C] Hysteresis --- *)
(* High Warning (55.0 deg C) *)
IF rSpindleBearingTemp_degC >= rLimit_H_SpindleTemp THEN
    bAlarm_H_SpindleTemp := TRUE;
ELSIF rSpindleBearingTemp_degC <= (rLimit_H_SpindleTemp - rHyst_SpindleTemp) THEN
    bAlarm_H_SpindleTemp := FALSE;
END_IF;

(* High-High Trip (70.0 deg C) *)
IF rSpindleBearingTemp_degC >= rLimit_HH_SpindleTemp THEN
    bAlarm_HH_SpindleTemp := TRUE;
ELSIF rSpindleBearingTemp_degC <= (rLimit_HH_SpindleTemp - rHyst_SpindleTemp) THEN
    bAlarm_HH_SpindleTemp := FALSE;
END_IF;

(* Laser Cutting Assist Gas Low Pressure Alarm *)
IF rLaserAssistGasPressure_bar < 6.0 THEN
    bAlarm_L_AssistGasPressure := TRUE;
ELSE
    bAlarm_L_AssistGasPressure := FALSE;
END_IF;

(* Emergency Stop Hardware Alarm *)
bAlarm_EmergencyStopActive := NOT bEmergencyStop;

(* Composite Critical Trip Condition Evaluation *)
IF bAlarm_LL_Tension OR bAlarm_HH_Tension OR
   bAlarm_LL_EdgeOffset OR bAlarm_HH_EdgeOffset OR
   bAlarm_LL_HornFreq OR bAlarm_HH_HornFreq OR
   bAlarm_HH_HornImpedance OR bAlarm_LL_LaserPower OR
   bAlarm_HH_LaserPower OR bAlarm_HH_SpindleTemp OR
   bAlarm_EmergencyStopActive THEN
    bError := TRUE;
ELSE
    bError := FALSE;
END_IF;

(* Alarm Acknowledgement Handling *)
IF bAcknowledgeAlarms THEN
    bDiscrepancy_Tension_Latched := FALSE;
    bDiscrepancy_Edge_Latched    := FALSE;
    bDiscrepancy_Horn_Latched    := FALSE;
END_IF;

(* --- Construct 32-Bit Bit-Packed Supervisory Status Word (dwStatusWord) --- *)
dwStatusWord := 16#00000000;
IF bExecute                      THEN dwStatusWord := dwStatusWord OR 16#00000001; END_IF;
IF bAutoMode                     THEN dwStatusWord := dwStatusWord OR 16#00000002; END_IF;
IF bEmergencyStop                THEN dwStatusWord := dwStatusWord OR 16#00000004; END_IF;
IF bBusy                         THEN dwStatusWord := dwStatusWord OR 16#00000008; END_IF;
IF bDone                         THEN dwStatusWord := dwStatusWord OR 16#00000010; END_IF;
IF bError                        THEN dwStatusWord := dwStatusWord OR 16#00000020; END_IF;
IF bJellyrollConforming          THEN dwStatusWord := dwStatusWord OR 16#00000040; END_IF;
IF bJellyrollReject              THEN dwStatusWord := dwStatusWord OR 16#00000080; END_IF;
IF bReelChuckClamped             THEN dwStatusWord := dwStatusWord OR 16#00000100; END_IF;
IF bLaserEmissionReady           THEN dwStatusWord := dwStatusWord OR 16#00000200; END_IF;
IF bCoreMandrelCollapsed         THEN dwStatusWord := dwStatusWord OR 16#00000400; END_IF;
IF bJellyrollGripperLatched      THEN dwStatusWord := dwStatusWord OR 16#00000800; END_IF;
IF bDownstreamCanLineReady       THEN dwStatusWord := dwStatusWord OR 16#00001000; END_IF;
IF bWindingCompleteFlag          THEN dwStatusWord := dwStatusWord OR 16#00002000; END_IF;
IF bTabNotchingCompleteFlag      THEN dwStatusWord := dwStatusWord OR 16#00004000; END_IF;
IF bFusionCompleteFlag           THEN dwStatusWord := dwStatusWord OR 16#00008000; END_IF;
IF bKelvinTestPassed             THEN dwStatusWord := dwStatusWord OR 16#00010000; END_IF;
IF bShearTestPassed              THEN dwStatusWord := dwStatusWord OR 16#00020000; END_IF;
IF bTension_Healthy_A            THEN dwStatusWord := dwStatusWord OR 16#00040000; END_IF;
IF bTension_Healthy_B            THEN dwStatusWord := dwStatusWord OR 16#00080000; END_IF;
IF bTension_Healthy_C            THEN dwStatusWord := dwStatusWord OR 16#00100000; END_IF;
IF bEdge_Healthy_A               THEN dwStatusWord := dwStatusWord OR 16#00200000; END_IF;
IF bEdge_Healthy_B               THEN dwStatusWord := dwStatusWord OR 16#00400000; END_IF;
IF bEdge_Healthy_C               THEN dwStatusWord := dwStatusWord OR 16#00800000; END_IF;
IF bHornRes_Healthy_A            THEN dwStatusWord := dwStatusWord OR 16#01000000; END_IF;
IF bHornRes_Healthy_B            THEN dwStatusWord := dwStatusWord OR 16#02000000; END_IF;
IF bHornRes_Healthy_C            THEN dwStatusWord := dwStatusWord OR 16#04000000; END_IF;
IF bInitialized                  THEN dwStatusWord := dwStatusWord OR 16#80000000; END_IF;

(* --- Construct 32-Bit Bit-Packed PackML State Word (dwPackML_StatusWord) --- *)
dwPackML_StatusWord := INT_TO_DWORD(nPackML_State);

(* --- Construct 32-Bit Bit-Packed Primary Alarm Word 1 (dwAlarmWord1) --- *)
dwAlarmWord1 := 16#00000000;
IF bAlarm_LL_Tension             THEN dwAlarmWord1 := dwAlarmWord1 OR 16#00000001; END_IF;
IF bAlarm_L_Tension              THEN dwAlarmWord1 := dwAlarmWord1 OR 16#00000002; END_IF;
IF bAlarm_H_Tension              THEN dwAlarmWord1 := dwAlarmWord1 OR 16#00000004; END_IF;
IF bAlarm_HH_Tension             THEN dwAlarmWord1 := dwAlarmWord1 OR 16#00000008; END_IF;
IF bAlarm_Discrepancy_Tension    THEN dwAlarmWord1 := dwAlarmWord1 OR 16#00000010; END_IF;
IF bAlarm_LL_EdgeOffset          THEN dwAlarmWord1 := dwAlarmWord1 OR 16#00000020; END_IF;
IF bAlarm_L_EdgeOffset           THEN dwAlarmWord1 := dwAlarmWord1 OR 16#00000040; END_IF;
IF bAlarm_H_EdgeOffset           THEN dwAlarmWord1 := dwAlarmWord1 OR 16#00000080; END_IF;
IF bAlarm_HH_EdgeOffset          THEN dwAlarmWord1 := dwAlarmWord1 OR 16#00000100; END_IF;
IF bAlarm_Discrepancy_Edge       THEN dwAlarmWord1 := dwAlarmWord1 OR 16#00000200; END_IF;
IF bAlarm_LL_HornFreq            THEN dwAlarmWord1 := dwAlarmWord1 OR 16#00000400; END_IF;
IF bAlarm_L_HornFreq             THEN dwAlarmWord1 := dwAlarmWord1 OR 16#00000800; END_IF;
IF bAlarm_H_HornFreq             THEN dwAlarmWord1 := dwAlarmWord1 OR 16#00001000; END_IF;
IF bAlarm_HH_HornFreq            THEN dwAlarmWord1 := dwAlarmWord1 OR 16#00002000; END_IF;
IF bAlarm_Discrepancy_Horn       THEN dwAlarmWord1 := dwAlarmWord1 OR 16#00004000; END_IF;
IF bAlarm_H_HornImpedance        THEN dwAlarmWord1 := dwAlarmWord1 OR 16#00008000; END_IF;
IF bAlarm_HH_HornImpedance       THEN dwAlarmWord1 := dwAlarmWord1 OR 16#00010000; END_IF;
IF bAlarm_LL_LaserPower          THEN dwAlarmWord1 := dwAlarmWord1 OR 16#00020000; END_IF;
IF bAlarm_L_LaserPower           THEN dwAlarmWord1 := dwAlarmWord1 OR 16#00040000; END_IF;
IF bAlarm_H_LaserPower           THEN dwAlarmWord1 := dwAlarmWord1 OR 16#00080000; END_IF;
IF bAlarm_HH_LaserPower          THEN dwAlarmWord1 := dwAlarmWord1 OR 16#00100000; END_IF;
IF bAlarm_H_SpindleTemp          THEN dwAlarmWord1 := dwAlarmWord1 OR 16#00200000; END_IF;
IF bAlarm_HH_SpindleTemp         THEN dwAlarmWord1 := dwAlarmWord1 OR 16#00400000; END_IF;
IF bAlarm_L_AssistGasPressure    THEN dwAlarmWord1 := dwAlarmWord1 OR 16#00800000; END_IF;
IF bAlarm_HH_OverhangViolation   THEN dwAlarmWord1 := dwAlarmWord1 OR 16#01000000; END_IF;
IF bAlarm_HH_KelvinResistance    THEN dwAlarmWord1 := dwAlarmWord1 OR 16#02000000; END_IF;
IF bAlarm_LL_WeldShearForce      THEN dwAlarmWord1 := dwAlarmWord1 OR 16#04000000; END_IF;
IF bAlarm_HH_WeldTimeout         THEN dwAlarmWord1 := dwAlarmWord1 OR 16#08000000; END_IF;
IF bAlarm_EmergencyStopActive    THEN dwAlarmWord1 := dwAlarmWord1 OR 16#10000000; END_IF;

(* --- Construct 32-Bit Bit-Packed Secondary Alarm Word 2 (dwAlarmWord2) --- *)
dwAlarmWord2 := 16#00000000;
IF bDiscrepancy_Tension_Latched  THEN dwAlarmWord2 := dwAlarmWord2 OR 16#00000001; END_IF;
IF bDiscrepancy_Edge_Latched     THEN dwAlarmWord2 := dwAlarmWord2 OR 16#00000002; END_IF;
IF bDiscrepancy_Horn_Latched     THEN dwAlarmWord2 := dwAlarmWord2 OR 16#00000004; END_IF;
IF bEmergencyStopLatched         THEN dwAlarmWord2 := dwAlarmWord2 OR 16#00000008; END_IF;

(* Assign Metrology & Process Real-Time Outputs *)
rMeasured_WebTension_Voted_N      := rVoted_WebTension_N;
rMeasured_EdgeOffset_Voted_um     := rVoted_EdgeOffset_um;
rMeasured_HornResonance_Voted_kHz := rVoted_HornResonance_kHz;
rEvaluated_ElectrodeOverhang_um   := rLineScanCameraOverhang_um;
rEvaluated_WeldEnergy_Joules      := rWeldEnergyAccumulator_Joules;
rEvaluated_WeldImpedance_Ohm      := rHornDynamicImpedance_Ohm;
rEvaluated_TabWeldResistance_uOhm := rFourWireKelvinResistance_uOhm;
rEvaluated_WeldShearForce_N       := rWeldShearPullForce_N;
rCurrentJellyrollLength_m         := rCalculated_WoundLength_m;
rCurrentWoundDiameter_mm          := rCalculated_WoundRadius_m * 2000.0;
rCycleTime_Current_s              := rCycleTimer_Internal;

(* Stopwatch Update *)
rCycleTimer_Internal := rCycleTimer_Internal + rScanTime_s;
"""
    parts.append(phase6)

    # -------------------------------------------------------------------------
    # 12. CLOSING DECLARATION
    # -------------------------------------------------------------------------
    closing = "\nEND_FUNCTION_BLOCK\n"
    parts.append(closing)

    full_code = "".join(parts)
    return full_code

if __name__ == "__main__":
    code = generate_iec_st()
    print(f"Generated Code Length: {len(code):,} characters")
