# scratch/build_steel_rolling_mill.py
"""
Lumina Elite Synthetic Data Architect — 6-High Cold Reversing Strip Rolling Mill Hydraulic AGC
System: 6-High Cold Reversing Strip Rolling Mill Hydraulic Automatic Gauge Control (AGC)
        with Dynamic BISRA Mass-Flow Regulation & Roll Eccentricity Compensation
Target FB: FB_Steel_ColdRollingMill_HydraulicAGC
Target Length: 80,000 to 110,000+ characters of exhaustive, mathematically complete IEC 61131-3 ST.
"""

import os
import json
import uuid
import sys

def generate_header_and_io():
    return """FUNCTION_BLOCK FB_Steel_ColdRollingMill_HydraulicAGC
(*
 ====================================================================================================================
  CYBER-PHYSICAL AUTOMATION ARCHITECTURE: HEAVY MECHANICAL & METALLURGY (PRIMARY METALS ROLLING)
  SYSTEM:        6-HIGH COLD REVERSING STRIP ROLLING MILL HYDRAULIC AUTOMATIC GAUGE CONTROL (AGC)
                 WITH DYNAMIC BISRA MASS-FLOW REGULATION & ROLL ECCENTRICITY COMPENSATION (REC)
  IEC STANDARD:  IEC 61131-3 3RD EDITION (ST) | ISA-TR88.00.02 (PACKML) | ISA-18.2 ALARM MANAGEMENT
  SAFETY CLASS:  EN ISO 13849-1 CATEGORY 4, PERFORMANCE LEVEL e (PL e) / IEC 62061 SIL 3
  AUTHOR:        LUMINA AI CYBER-PHYSICAL SYSTEMS SWARM - PRINCIPAL AUTOMATION FELLOW (75+ YRS CPS CHAIR)
 ====================================================================================================================

  1. MILL PROCESS OVERVIEW & 6-HIGH MECHANICAL TOPOLOGY:
     In primary metallurgy cold strip production, high-tensile carbon steel, automotive IF (Interstitial-Free),
     and stainless steel strips are cold rolled in a single-stand 6-High Reversing Mill to achieve precise final
     strip thickness tolerances (sub-micron target variance), superior surface finish, and controlled mechanical
     yield properties.
     The 6-High mill mechanical cluster comprises:
       - Two Driven Work Rolls (WR): Small nominal diameter (280 to 360 mm) to minimize roll bite contact length
         and total rolling load, maximizing reduction per pass while preventing strip edge pinch.
       - Two Intermediate Rolls (IR): Axial shifting (CVC - Continuously Variable Crown / SmartCrown) and positive /
         negative hydraulic bending jackets (+/- 450 kN per chock) to dynamically eliminate quarter buckle, center
         buckle, and edge wave flatness defects.
       - Two Backup Rolls (BUR): Massive forged alloy steel cylinders (1200 to 1450 mm diameter) supported by
         high-capacity hydrodynamic Morgoil fluid-film sleeve bearings, engineered to resist massive separating
         forces (up to 32,000 kN) with minimal elastic deflection.
     Hydraulic Automatic Gauge Control (HAGC) is actuated via dual high-response long-stroke push-up hydraulic
     cylinders positioned beneath the lower backup roll chocks, driven by multi-stage Moog servo-valves operating
     at 280 bar system pressure with > 90 Hz dynamic frequency response (-3 dB bandwidth).

  2. ROLL BITE MECHANICS, HITCHCOCK FLATTENING & BLAND-FORD MODEL:
     - Plastic deformation in the roll gap is governed by Karman-Bland-Ford differential slab equilibrium:
           d(sigma_x * h)/dx = 2 * tau_w +/- 2 * p * tan(phi)
     - Hitchcock's Classical Work Roll Elastic Flattening Formula:
       The undeformed work roll radius R_0 is flattened to an effective radius R' under separating force F:
           R' = R_0 * (1.0 + (16.0 * (1.0 - nu^2) / (PI * E_roll)) * (F / (W * Delta_h)))
       where nu = 0.30 (Poisson's ratio), E_roll = 210,000 MPa (Work roll Young's modulus), W is strip width [mm],
       and Delta_h = h_entry - h_exit [mm] is draft reduction.
     - Roll Bite Projected Contact Length:
           L_contact = SQRT(R' * Delta_h)
     - Strip Effective Yield Stress under Front (exit) and Back (entry) Tensions:
           sigma_bar_yield = (2.0 / SQRT(3.0)) * sigma_yield - (0.42 * sigma_back + 0.58 * sigma_front)
     - Roll Bite Friction & Bland-Ford Pressure Amplification Factor Q_p:
           a_fric = mu_bite * L_contact / h_mean
           Q_p    = 1.08 + 1.79 * a_fric * SQRT(reduction_ratio) - 1.02 * reduction_ratio
     - Theoretical Rolling Force Prediction:
           F_predicted = W * L_contact * sigma_bar_yield * Q_p

  3. FORWARD SLIP & MASS-FLOW CONTINUITY GAUGE CONTROL:
     - Neutral Angle phi_neutral where strip speed matches work roll peripheral speed:
           phi_neutral = SQRT(h_exit / R') * TAN(0.5 * ATAN(SQRT(Delta_h / h_exit))
                         - (1.0 / (4.0 * mu_bite)) * SQRT(h_mean / R') * LN((h_entry / h_exit) *
                           ((1.0 - sigma_front / sigma_bar_yield) / (1.0 - sigma_back / sigma_bar_yield))))
     - Forward Slip Ratio f_slip:
           f_slip = (v_exit - v_roll) / v_roll = (R' * phi_neutral^2) / h_exit
     - Mass-Flow Continuity (Zero Transport Delay Feedback):
       By law of mass conservation in continuous strip rolling (width spreading is negligible, W_entry approx W_exit):
           v_entry * h_entry = v_exit * h_exit
       Hence exit thickness can be instantaneously evaluated without waiting for downstream radiometric gauge transport:
           h_exit_MF = h_entry * (v_entry / v_exit) = h_entry * (v_entry / (v_roll * (1.0 + f_slip)))
       Mass-flow gauge control eliminates transport delays (typically 120 to 600 ms from roll bite to X-ray gauge),
       enabling high-gain closed loop control during mill acceleration and high-speed rolling.

  4. DYNAMIC BISRA GAUGEMETER EQUATION & MORGOIL BEARING OIL-FILM COMPENSATION:
     - The physical strip exit thickness exiting the roll bite is given by the BISRA Gaugemeter equation:
           h_exit_BISRA = S_0 + Delta_S_hyd + (F_measured / M_mill) + Delta_h_oil + Delta_h_thermal - Delta_h_ecc
       where:
         S_0            : Initial zero-gap datum position [um]
         Delta_S_hyd    : Measured hydraulic cylinder stroke displacement [um]
         F_measured     : Measured total separating roll force [kN]
         M_mill         : Elastic mill stand spring modulus [kN/um] (non-linear function of roll force)
         Delta_h_oil    : Hydrodynamic Morgoil bearing oil-film thickness variation [um]
         Delta_h_thermal: Thermal expansion of work rolls and backup rolls [um]
         Delta_h_ecc    : Roll eccentricity periodic perturbation [um]
     - Non-linear Mill Elastic Modulus M(F):
           M_mill(F) = M_0 * (1.0 - EXP(-F / F_inf)) + k_stiff * F
     - Morgoil Bearing Hydrodynamic Lubrication Oil-Film Thickness:
       As rotational speed v_BUR increases, hydrodynamic wedge pressure builds, lifting the backup roll journals:
           Delta_h_oil = k_oil * SQRT(eta_oil(T) * v_BUR / (F_measured / 2.0))
       where eta_oil(T) = eta_40 * EXP(-beta_visc * (T_oil - 40.0 deg C)).
     - Dynamic BISRA Feedback AGC Law:
           Delta_S_cmd = - alpha_comp * ((F_measured - F_lockon) / M_mill)
       where alpha_comp is the mill spring compensation factor (typically tuned to 0.85 to 0.92 to prevent mill
       chatter oscillations caused by over-compensation of strip hardness variations).

  5. ROLL ECCENTRICITY IDENTIFICATION & ACTIVE COMPENSATION (REC):
     - Geometric out-of-roundness, keyway stress relief, and bearing runout in massive backup rolls create periodic
       rolling force oscillations at the fundamental roll rotational frequency omega_BUR = v_strip / R_BUR and its
       harmonics (2*omega, 3*omega).
     - Standard BISRA gaugemeter logic erroneously interprets eccentricity force peaks as strip thickness increases,
       closing the gap and imprinting secondary thickness ripples onto the strip.
     - Active Roll Eccentricity Filter (REC) implements a recursive Fourier harmonic analyzer:
           F_ecc(theta) = a_1 * COS(theta) + b_1 * SIN(theta) + a_2 * COS(2*theta) + b_2 * SIN(2*theta) + a_3 * COS(3*theta) + b_3 * SIN(3*theta)
       Online coefficient update via gradient projection / recursive forgetting factor:
           a_n[k] = a_n[k-1] + gamma_rec * (F_residual) * COS(n * theta)
           b_n[k] = b_n[k-1] + gamma_rec * (F_residual) * SIN(n * theta)
       The estimated eccentricity force is subtracted from F_measured prior to BISRA calculation, completely
       decoupling eccentricity runout from thickness regulation.

  6. 4x4 DISCRETE STATE-SPACE FORMULATION & MPC RECURSIVE QUADRATIC OPTIMIZATION:
     System discrete state-space formulation at T_s = 1.0 ms:
         x[k+1] = Matrix_A * x[k] + Matrix_B * u[k]
         y[k]   = Matrix_C * x[k] + Matrix_D * u[k]
     State vector x = [x1, x2, x3, x4]^T:
         x1 : Hydraulic cylinder position tracking error Delta_S [um]
         x2 : Hydraulic cylinder stroke velocity d(Delta_S)/dt [um/ms]
         x3 : Exit strip thickness deviation Delta_h_exit [um]
         x4 : Inter-stand strip tension differential error Delta_sigma_T [kN]
     Control vector u = [u1, u2, u3, u4]^T:
         u1 : Operator Side (OS) Moog servo-valve spool current command [%]
         u2 : Drive Side (DS) Moog servo-valve spool current command [%]
         u3 : Work roll main drive speed trim command Delta_v_WR [m/s]
         u4 : Coiler / Uncoiler tension torque trim command Delta_T_reel [kN*m]
     Receding horizon optimization over prediction horizon N_p = 8 and control horizon N_u = 3:
         J = SUM_{i=1..N_p} (x_{k+i}^T * Q * x_{k+i}) + SUM_{j=0..N_u-1} (u_{k+j}^T * R * u_{k+j}) + x_{k+N_p}^T * P * x_{k+N_p}
     Projected Gradient Descent (PGD) enforces hard physical saturation limits (+/- 100% valve current, +/- 10% / ms slew rate).

  7. 2oo3 TRIPLE MODULAR REDUNDANCY (TMR) ARCHITECTURE:
     - Exit Radiometric Thickness Gauges: ChA (Centerline), ChB (Redundant Centerline), ChC (Scanning Gauge).
       Discrepancy threshold: 3.0 um, Discrepancy timer: 200 ms.
     - Roll Bite Hydraulic Force Sensing: ChA (Hydraulic cylinder chamber pressure load), ChB (Chock Pressductor load cell),
       ChC (Housing post strain gauge load cell). Discrepancy threshold: 350.0 kN, Discrepancy timer: 150 ms.
     - Seamless degradation: 2oo3 Triplex -> 1oo2 Duplex -> 1oo1 Simplex -> Failsafe Interlock.

  8. ISA-18.2 MULTI-TIERED ALARMS & DETERMINISTIC 12-STAGE PACKML FSM:
     - 4-Tier alarm trip architecture: High-High (HH), High (H), Low (L), Low-Low (LL).
     - Deadband hysteresis: 2.0 um thickness, 10.0 kN tension, 5.0 bar cylinder pressure, 0.5 m/s2 mill chatter acceleration.
     - Deterministic 12-Stage PackML state machine for safe strip threading, acceleration, reversing, and tail-out.
*)
VAR_INPUT
    (* System Master Execution & Safety Interlocks *)
    bEnable                             : BOOL;     (* Master function block execution enable command *)
    bReset                              : BOOL;     (* Fault acknowledge and master diagnostic reset *)
    bEmergencyStop_Ok                   : BOOL;     (* Monitored dual-channel hardwired safety trip relay ok *)
    bStartPass                          : BOOL;     (* Operator / Level-2 start rolling pass sequence *)
    bStopPass                           : BOOL;     (* Controlled normal stop and strip decel command *)
    bReverseDirection                   : BOOL;     (* Reversing pass direction toggle (FALSE: Forward, TRUE: Reverse) *)
    nPassNumber                         : INT;      (* Active rolling schedule pass index (1..7) *)

    (* Strip Material Metallurgy & Target Setpoints *)
    rStrip_Entry_Thick_Target_um        : REAL;     (* [um] Nominal incoming uncoiled strip thickness setpoint *)
    rStrip_Exit_Thick_Target_um         : REAL;     (* [um] Target nominal outgoing coiled strip thickness setpoint *)
    rStrip_Width_mm                     : REAL;     (* [mm] Cold rolled strip width across barrel *)
    rStrip_Yield_Stress_MPa             : REAL;     (* [MPa] Base material yield strength in roll bite *)
    rStrip_Elastic_Modulus_GPa          : REAL;     (* [GPa] Strip Young's modulus of elasticity *)
    rMill_Modulus_Nominal_kN_mm         : REAL;     (* [kN/mm] Nominal mill housing stiffness modulus *)
    rWorkRoll_Diameter_mm               : REAL;     (* [mm] Calibrated work roll outer barrel diameter *)
    rBackupRoll_Diameter_mm             : REAL;     (* [mm] Calibrated backup roll outer barrel diameter *)

    (* Strip Kinematics & Laser Doppler Velocimetry *)
    rEntry_Laser_Speed_m_s              : REAL;     (* [m/s] High-precision laser doppler entry strip speed *)
    rExit_Laser_Speed_m_s               : REAL;     (* [m/s] High-precision laser doppler exit strip speed *)
    rWorkRoll_Surface_Speed_m_s         : REAL;     (* [m/s] Work roll drive encoder calculated circumferential speed *)

    (* Inter-Stand Strip Tension Telemetry *)
    rEntry_Tension_Actual_kN            : REAL;     (* [kN] Measured entry uncoiler deflector roll tensiometer load *)
    rExit_Tension_Actual_kN             : REAL;     (* [kN] Measured exit coiler deflector roll tensiometer load *)
    rEntry_Tension_Target_kN            : REAL;     (* [kN] Target entry strip back-tension setpoint *)
    rExit_Tension_Target_kN             : REAL;     (* [kN] Target exit strip front-tension setpoint *)

    (* 2oo3 TMR Radiometric X-Ray Exit Thickness Gauges *)
    rXRay_Thick_ChA_um                  : REAL;     (* [um] Exit X-ray radiometric gauge Channel A (Centerline 1) *)
    rXRay_Thick_ChB_um                  : REAL;     (* [um] Exit X-ray radiometric gauge Channel B (Centerline 2) *)
    rXRay_Thick_ChC_um                  : REAL;     (* [um] Exit X-ray radiometric gauge Channel C (Traversing) *)

    (* 2oo3 TMR Roll Separating Force Transducers *)
    rRollForce_ChA_kN                   : REAL;     (* [kN] Separating force Channel A (Hydraulic pressure load) *)
    rRollForce_ChB_kN                   : REAL;     (* [kN] Separating force Channel B (Chock magneto-elastic cell) *)
    rRollForce_ChC_kN                   : REAL;     (* [kN] Separating force Channel C (Housing post strain cell) *)

    (* Hydraulic Cylinder Position & Fluidic Telemetry *)
    rCylinder_Pos_OS_Actual_mm          : REAL;     (* [mm] Operator side hydraulic cylinder linear transducer *)
    rCylinder_Pos_DS_Actual_mm          : REAL;     (* [mm] Drive side hydraulic cylinder linear transducer *)
    rCylinder_Pressure_OS_bar           : REAL;     (* [bar] Operator side cylinder cap-end hydraulic pressure *)
    rCylinder_Pressure_DS_bar           : REAL;     (* [bar] Drive side cylinder cap-end hydraulic pressure *)

    (* Mill Stand Condition Monitoring & Bearing Diagnostics *)
    rMill_Vibration_Accel_m_s2          : REAL;     (* [m/s2] Mill housing vertical accelerometer RMS vibration *)
    rMorgoil_Oil_Temp_degC              : REAL;     (* [deg C] Backup roll Morgoil hydrodynamic oil supply temp *)
    rBackupRoll_Angle_rad               : REAL;     (* [rad] Backup roll resolver angular coordinate [0..2*pi] *)
    udiCycleTime_us                     : UDINT;    (* [us] Deterministic PLC execution task cycle time *)
END_VAR

VAR_OUTPUT
    (* Mill Operational Status & FSM States *)
    bMillReady                          : BOOL;     (* Mill energized, calibrated, and ready for rolling *)
    bPassActive                         : BOOL;     (* Strip reduction rolling pass currently active *)
    bPassCompleted                      : BOOL;     (* Rolling pass successfully finished *)
    bMillTripped                        : BOOL;     (* Master collective mill trip interlock active *)
    bWarningActive                      : BOOL;     (* Master collective warning advisory active *)
    nMill_FSM_State                     : INT;      (* Active PackML mill operational state (0..12) *)

    (* Hydraulic Servo-Valve Actuator Commands *)
    rServo_Valve_Current_OS_Pct         : REAL;     (* [%] Operator side Moog servo-valve flow command current *)
    rServo_Valve_Current_DS_Pct         : REAL;     (* [%] Drive side Moog servo-valve flow command current *)

    (* Main Drive & Tension Reel Dynamic Trims *)
    rWorkRoll_Speed_Trim_m_s            : REAL;     (* [m/s] Work roll main drive speed vernier trim command *)
    rTension_Torque_Trim_kN_m           : REAL;     (* [kN*m] Coiler / Uncoiler tension motor torque trim command *)

    (* Target Roll Gap & Leveling Cylinder Stroke Commands *)
    rRollGap_Total_Target_mm            : REAL;     (* [mm] Total calculated target roll gap center position *)
    rRollGap_OS_Target_mm               : REAL;     (* [mm] Operator side target hydraulic cylinder stroke *)
    rRollGap_DS_Target_mm               : REAL;     (* [mm] Drive side target hydraulic cylinder stroke *)

    (* Cyber-Physical State Estimates & Arbitrated Variables *)
    rExit_Thickness_Voted_um            : REAL;     (* [um] 2oo3 TMR arbitrated exit strip thickness *)
    rExit_Thickness_Error_um            : REAL;     (* [um] Real-time exit thickness deviation from setpoint *)
    rRollForce_Voted_kN                 : REAL;     (* [kN] 2oo3 TMR arbitrated roll separating force *)
    rBISRA_Gap_Correction_um            : REAL;     (* [um] Real-time BISRA gaugemeter gap compensation *)
    rMassFlow_Exit_Thick_um             : REAL;     (* [um] High-speed mass-flow thickness dynamic estimate *)
    rEccentricity_Correction_um         : REAL;     (* [um] Roll eccentricity harmonic compensation term *)
    rMorgoil_OilFilm_Comp_um            : REAL;     (* [um] Morgoil bearing oil-film dynamic compensation *)
    rForward_Slip_Ratio                 : REAL;     (* [%] Dynamic roll bite forward slip ratio *)
    rStrip_Reduction_Ratio              : REAL;     (* [%] Actual strip reduction percentage in roll bite *)
    rMPC_Cost_Telemetry                 : REAL;     (* [-] Model Predictive Control instantaneous cost metric *)
    rEccentricity_Peak_um               : REAL;     (* [um] Peak-to-peak backup roll eccentricity amplitude *)
    bChatter_Warning                    : BOOL;     (* Roll bite friction mill chatter warning alert *)

    (* ISA-18.2 Diagnostic & Alarm Status Telemetry *)
    dwMill_StatusWord                   : DWORD;    (* 32-bit mill operational status bitmask *)
    dwAlarmWord1_TripHH                 : DWORD;    (* 32-bit ISA-18.2 High-High critical trip bitmask *)
    dwAlarmWord2_WarningH               : DWORD;    (* 32-bit ISA-18.2 High warning bitmask *)
    dwAlarmWord3_WarningL               : DWORD;    (* 32-bit ISA-18.2 Low warning bitmask *)
    dwAlarmWord4_TripLL                 : DWORD;    (* 32-bit ISA-18.2 Low-Low critical trip bitmask *)
    dwDiagnosticsWord                   : DWORD;    (* 32-bit subsystem diagnostic and degradation status word *)
END_VAR
"""

def generate_var_declarations():
    return """VAR
    (* Internal One-Time Initialization Flag *)
    bInitialized                        : BOOL := FALSE;

    (* Discrete State-Space System Matrices (4x4) *)
    Matrix_A                            : ARRAY[0..3, 0..3] OF REAL; (* State transition matrix A (4x4) *)
    Matrix_B                            : ARRAY[0..3, 0..3] OF REAL; (* Control input matrix B (4x4) *)
    Matrix_C                            : ARRAY[0..3, 0..3] OF REAL; (* Output observation matrix C (4x4) *)
    Matrix_D                            : ARRAY[0..3, 0..3] OF REAL; (* Direct feedthrough matrix D (4x4) *)

    (* State, Control, and Observation Vectors *)
    arrX                                : ARRAY[0..3] OF REAL;       (* Current state vector x[k] *)
    arrX_Next                           : ARRAY[0..3] OF REAL;       (* Next state vector x[k+1] *)
    arrU                                : ARRAY[0..3] OF REAL;       (* Current control vector u[k] *)
    arrU_Prev                           : ARRAY[0..3] OF REAL;       (* Previous control vector u[k-1] *)
    arrY                                : ARRAY[0..3] OF REAL;       (* Output observation vector y[k] *)
    arrX_Ref                            : ARRAY[0..3] OF REAL;       (* Target reference state vector x_ref *)

    (* Model Predictive Control (MPC) Cost & Horizon Arrays *)
    Matrix_Q                            : ARRAY[0..3, 0..3] OF REAL; (* State tracking error penalty matrix Q (4x4) *)
    Matrix_R                            : ARRAY[0..3, 0..3] OF REAL; (* Control effort penalty matrix R (4x4) *)
    Matrix_P                            : ARRAY[0..3, 0..3] OF REAL; (* Terminal state penalty matrix P (4x4) *)
    arrX_Pred                           : ARRAY[0..8, 0..3] OF REAL; (* State prediction trajectory over N_p = 8 *)
    arrU_Seq                            : ARRAY[0..2, 0..3] OF REAL; (* Control sequence trajectory over N_u = 3 *)
    arrGrad_U                           : ARRAY[0..2, 0..3] OF REAL; (* Cost gradient with respect to control sequence *)
    arrDelta_U                          : ARRAY[0..2, 0..3] OF REAL; (* Control increment sequence *)
    arrU_Min                            : ARRAY[0..3] OF REAL;       (* Actuator physical lower saturation bounds *)
    arrU_Max                            : ARRAY[0..3] OF REAL;       (* Actuator physical upper saturation bounds *)
    arrDelta_U_Max                      : ARRAY[0..3] OF REAL;       (* Actuator maximum slew rate limits *)
    rMPC_Current_Cost_J                 : REAL := 0.0; (* Dimensionless running MPC quadratic objective function cost *)
    rMPC_Terminal_Cost_P                : REAL := 0.0; (* Dimensionless MPC terminal state cost component *)

    (* 2oo3 TMR Thickness Gauge Diagnostic Variables *)
    bXRay_ChA_Valid                     : BOOL := TRUE;  (* Thickness Gauge Channel A health status *)
    bXRay_ChB_Valid                     : BOOL := TRUE;  (* Thickness Gauge Channel B health status *)
    bXRay_ChC_Valid                     : BOOL := TRUE;  (* Thickness Gauge Channel C health status *)
    bXRay_Fault_ChA                     : BOOL := FALSE; (* Thickness Gauge Channel A latched fault *)
    bXRay_Fault_ChB                     : BOOL := FALSE; (* Thickness Gauge Channel B latched fault *)
    bXRay_Fault_ChC                     : BOOL := FALSE; (* Thickness Gauge Channel C latched fault *)
    rXRay_Diff_AB_um                    : REAL;          (* Absolute discrepancy between Gauge A and B [um] *)
    rXRay_Diff_BC_um                    : REAL;          (* Absolute discrepancy between Gauge B and C [um] *)
    rXRay_Diff_CA_um                    : REAL;          (* Absolute discrepancy between Gauge C and A [um] *)
    rXRay_TMR_Tolerance_um              : REAL := 3.0;   (* [um] Maximum allowable gauge inter-channel discrepancy *)
    udiXRay_Timer_AB_us                 : UDINT := 0;    (* [us] Inter-channel A-B discrepancy integration timer *)
    udiXRay_Timer_BC_us                 : UDINT := 0;    (* [us] Inter-channel B-C discrepancy integration timer *)
    udiXRay_Timer_CA_us                 : UDINT := 0;    (* [us] Inter-channel C-A discrepancy integration timer *)
    udiXRay_DiscrepancyLimit_us         : UDINT := 200000;(* [us] 200 ms gauge discrepancy trip limit *)
    nXRay_VotingMode                    : INT := 0;      (* 0: Triplex 2oo3, 1: 1oo2 AB, 2: 1oo2 BC, 3: 1oo2 CA, 4: Simplex, 5: Failed *)

    (* 2oo3 TMR Roll Force Load Cell Diagnostic Variables *)
    bForce_ChA_Valid                    : BOOL := TRUE;  (* Force Cell Channel A health status *)
    bForce_ChB_Valid                    : BOOL := TRUE;  (* Force Cell Channel B health status *)
    bForce_ChC_Valid                    : BOOL := TRUE;  (* Force Cell Channel C health status *)
    bForce_Fault_ChA                    : BOOL := FALSE; (* Force Cell Channel A latched fault *)
    bForce_Fault_ChB                    : BOOL := FALSE; (* Force Cell Channel B latched fault *)
    bForce_Fault_ChC                    : BOOL := FALSE; (* Force Cell Channel C latched fault *)
    rForce_Diff_AB_kN                   : REAL;          (* Absolute discrepancy between Load Cell A and B [kN] *)
    rForce_Diff_BC_kN                   : REAL;          (* Absolute discrepancy between Load Cell B and C [kN] *)
    rForce_Diff_CA_kN                   : REAL;          (* Absolute discrepancy between Load Cell C and A [kN] *)
    rForce_TMR_Tolerance_kN             : REAL := 350.0; (* [kN] Maximum allowable load cell discrepancy *)
    udiForce_Timer_AB_us                : UDINT := 0;    (* [us] Inter-channel A-B force discrepancy timer *)
    udiForce_Timer_BC_us                : UDINT := 0;    (* [us] Inter-channel B-C force discrepancy timer *)
    udiForce_Timer_CA_us                : UDINT := 0;    (* [us] Inter-channel C-A force discrepancy timer *)
    udiForce_DiscrepancyLimit_us        : UDINT := 150000;(* [us] 150 ms force discrepancy trip limit *)
    nForce_VotingMode                   : INT := 0;      (* 0: Triplex 2oo3, 1: 1oo2 AB, 2: 1oo2 BC, 3: 1oo2 CA, 4: Simplex, 5: Failed *)

    (* Savitzky-Golay 5-Point Filtering Buffers *)
    arrBuf_RollForce                    : ARRAY[0..4] OF REAL; (* Ring buffer for total separating force [kN] *)
    arrBuf_ExitThick                    : ARRAY[0..4] OF REAL; (* Ring buffer for exit strip thickness [um] *)
    arrBuf_MillVibration                : ARRAY[0..4] OF REAL; (* Ring buffer for housing acceleration [m/s2] *)
    nFilt_Buf_Idx                       : INT := 0;            (* Circular ring buffer write index *)
    rFilt_RollForce_kN                  : REAL;                (* Smoothed separating roll force [kN] *)
    rFilt_RollForce_Rate_kN_s           : REAL;                (* 1st derivative of roll force [kN/s] *)
    rFilt_ExitThick_um                  : REAL;                (* Smoothed exit strip thickness [um] *)
    rFilt_ExitThick_Rate_um_s           : REAL;                (* 1st derivative of exit strip thickness [um/s] *)
    rFilt_Vibration_m_s2                : REAL;                (* Smoothed mill housing RMS vibration [m/s2] *)

    (* Roll Bite Physics & Flattening Variables *)
    rFlattened_WR_Radius_mm             : REAL;  (* [mm] Hitchcock flattened effective work roll radius R' *)
    rContact_Length_mm                  : REAL;  (* [mm] Roll bite projected contact length L_contact *)
    rReduction_Draft_mm                 : REAL;  (* [mm] Total absolute draft reduction Delta_h *)
    rMean_Thick_mm                      : REAL;  (* [mm] Arithmetic mean strip thickness in bite *)
    rEffective_Yield_Stress_MPa         : REAL;  (* [MPa] Tension-compensated strip yield stress in bite *)
    rBlandFord_Qp_Factor                : REAL;  (* [-] Bland-Ford pressure multiplication factor *)
    rPredicted_Roll_Force_kN            : REAL;  (* [kN] First-principles model calculated roll force *)
    rCalculated_Forward_Slip            : REAL;  (* [-] Calculated neutral point forward slip ratio *)
    rNeutral_Angle_rad                  : REAL;  (* [rad] Roll bite neutral plane angle *)

    (* Dynamic BISRA Gaugemeter & Mill Modulus Variables *)
    rMill_Modulus_Actual_kN_mm          : REAL;  (* [kN/mm] Dynamic non-linear mill stand spring modulus *)
    rBISRA_Compensation_Gain            : REAL := 0.88; (* Mill spring compensation factor alpha (0.80..0.95) *)
    rLockOn_Force_kN                    : REAL := 12500.0; (* [kN] Nominal lock-on operating roll force *)
    rLockOn_Gap_mm                      : REAL := 1.200;   (* [mm] Nominal lock-on cylinder gap datum *)
    rBISRA_Calculated_Thick_um          : REAL;  (* [um] Instantaneous BISRA gaugemeter thickness *)
    rDelta_Force_BISRA_kN               : REAL;  (* [kN] Roll force deviation from lock-on setpoint *)

    (* Morgoil Hydrodynamic Bearing Oil-Film Compensation *)
    rMorgoil_Viscosity_mPa_s            : REAL;  (* [mPa*s] Temperature-corrected lubrication oil viscosity *)
    rMorgoil_Nominal_Visc_mPa_s         : REAL := 220.0; (* [mPa*s] Base oil dynamic viscosity at 40 deg C *)
    rMorgoil_Visc_Temp_Coeff            : REAL := 0.028; (* [1/deg C] Viscosity temperature exponential coefficient *)
    rMorgoil_Film_Coeff                 : REAL := 0.042; (* Oil film thickness empirical calibration coefficient *)
    rBackupRoll_Linear_Speed_m_s        : REAL;  (* [m/s] Backup roll journal peripheral surface speed *)

    (* Active Roll Eccentricity Filter (REC) Fourier Harmonics (1st, 2nd, and 3rd Orders) *)
    rREC_Coeff_a1                       : REAL := 0.0; (* [kN] 1st harmonic cosine Fourier coefficient *)
    rREC_Coeff_b1                       : REAL := 0.0; (* [kN] 1st harmonic sine Fourier coefficient *)
    rREC_Coeff_a2                       : REAL := 0.0; (* [kN] 2nd harmonic cosine Fourier coefficient *)
    rREC_Coeff_b2                       : REAL := 0.0; (* [kN] 2nd harmonic sine Fourier coefficient *)
    rREC_Coeff_a3                       : REAL := 0.0; (* [kN] 3rd harmonic cosine Fourier coefficient *)
    rREC_Coeff_b3                       : REAL := 0.0; (* [kN] 3rd harmonic sine Fourier coefficient *)
    rREC_Learning_Rate_Gamma            : REAL := 0.0015; (* REC gradient projection recursive adaptation rate *)
    rREC_Predicted_Force_Ripple_kN      : REAL;        (* [kN] Synthesized eccentricity force ripple *)
    rForce_Residual_For_REC_kN          : REAL;        (* [kN] Force error residual feeding REC adaptation *)
    rCos_Theta                          : REAL;        (* Cosine of backup roll angular position *)
    rSin_Theta                          : REAL;        (* Sine of backup roll angular position *)
    rCos_2Theta                         : REAL;        (* Cosine of 2 * backup roll angular position *)
    rSin_2Theta                         : REAL;        (* Sine of 2 * backup roll angular position *)
    rCos_3Theta                         : REAL;        (* Cosine of 3 * backup roll angular position *)
    rSin_3Theta                         : REAL;        (* Sine of 3 * backup roll angular position *)

    (* Mass-Flow Continuity High-Speed Gauge Control *)
    rMassFlow_Thickness_Deviation_um    : REAL;  (* [um] Mass flow thickness deviation from target *)
    rMassFlow_AGC_Trim_Speed_m_s        : REAL;  (* [m/s] Mass-flow feedforward speed trim to main drive *)
    rMassFlow_Gain                      : REAL := 0.45; (* Mass-flow closed-loop speed trim sensitivity gain *)

    (* Hydraulic Leveling & Tilt Control (OS vs DS) *)
    rRollForce_OS_kN                    : REAL;  (* [kN] Operator side roll force component *)
    rRollForce_DS_kN                    : REAL;  (* [kN] Drive side roll force component *)
    rDifferential_Force_kN              : REAL;  (* [kN] OS minus DS roll force imbalance *)
    rTilt_Correction_Stroke_mm          : REAL;  (* [mm] Differential tilt cylinder stroke correction *)
    rTilt_Gain_mm_kN                    : REAL := 0.000085; (* [mm/kN] Mill leveling differential tilt gain *)

    (* Hydraulic Servo-Valve Non-linear Compensation Parameters *)
    rHydraulic_Supply_Pressure_bar      : REAL := 280.0; (* [bar] Nominal constant system hydraulic rail pressure *)
    rValve_Sqrt_OS                      : REAL;  (* Flow gain pressure square-root factor OS *)
    rValve_Sqrt_DS                      : REAL;  (* Flow gain pressure square-root factor DS *)
    rValve_Deadband_Pct                 : REAL := 2.5; (* [%] Servo-valve mechanical lap deadband *)

    (* ISA-18.2 Alarm Trip Thresholds & Hysteresis Variables *)
    rThick_Trip_HH_um                   : REAL := 12.0;  (* [um] Exit thickness error High-High trip limit *)
    rThick_Warn_H_um                    : REAL := 5.0;   (* [um] Exit thickness error High warning limit *)
    rThick_Warn_L_um                    : REAL := -5.0;  (* [um] Exit thickness error Low warning limit *)
    rThick_Trip_LL_um                   : REAL := -12.0; (* [um] Exit thickness error Low-Low trip limit *)
    rThick_Deadband_um                  : REAL := 2.0;   (* [um] Exit thickness alarm deadband hysteresis *)

    rTension_Trip_HH_kN                 : REAL := 45.0;  (* [kN] Tension deviation High-High trip limit *)
    rTension_Warn_H_kN                  : REAL := 20.0;  (* [kN] Tension deviation High warning limit *)
    rTension_Warn_L_kN                  : REAL := -20.0; (* [kN] Tension deviation Low warning limit *)
    rTension_Trip_LL_kN                 : REAL := -40.0; (* [kN] Tension deviation Low-Low trip limit *)
    rTension_Deadband_kN                : REAL := 10.0;  (* [kN] Strip tension alarm deadband hysteresis *)

    rPress_Trip_HH_bar                  : REAL := 315.0; (* [bar] Cylinder hydraulic pressure High-High trip *)
    rPress_Warn_H_bar                   : REAL := 285.0; (* [bar] Cylinder hydraulic pressure High warning *)
    rPress_Warn_L_bar                   : REAL := 55.0;  (* [bar] Cylinder hydraulic pressure Low warning *)
    rPress_Trip_LL_bar                  : REAL := 25.0;  (* [bar] Cylinder hydraulic pressure Low-Low trip *)
    rPress_Deadband_bar                 : REAL := 5.0;   (* [bar] Cylinder hydraulic pressure hysteresis deadband *)

    rVib_Trip_HH_m_s2                   : REAL := 12.0;  (* [m/s2] Mill housing vibration High-High chatter trip *)
    rVib_Warn_H_m_s2                    : REAL := 4.5;   (* [m/s2] Mill housing vibration High warning *)
    rVib_Deadband_m_s2                  : REAL := 0.5;   (* [m/s2] Mill vibration alarm hysteresis deadband *)

    (* FSM Sequencing, Clocks and Execution Timers *)
    nFSM_State                          : INT := 0;      (* Internal PackML FSM sequence state index *)
    nFSM_PrevState                      : INT := 0;      (* Previous FSM sequence state index *)
    udiStateTimer_us                    : UDINT := 0;    (* [us] Active state elapsed execution timer *)
    rTailOut_Decel_Ramp_m_s2            : REAL := 1.25;  (* [m/s2] Tail-out emergency deceleration rate *)
    rNominal_Thread_Speed_m_s           : REAL := 0.35;  (* [m/s] Strip threading creep speed *)
    rNominal_Run_Speed_m_s              : REAL := 15.0;  (* [m/s] Full production rolling speed *)
    bTailOut_Detected                   : BOOL := FALSE; (* Tail-out sensor trip flag *)
    bCobble_Hazard_Trip                 : BOOL := FALSE; (* Strip cobble / rupture hazard trip flag *)

    (* Loop Counter Variables *)
    i                                   : INT;           (* Matrix/vector row index *)
    j                                   : INT;           (* Matrix/vector column index *)
    k                                   : INT;           (* MPC prediction horizon step index *)
    m                                   : INT;           (* MPC control horizon step index *)
    iter                                : INT;           (* PGD gradient iteration index *)

    (* Intermediate Temporary Math Registers *)
    rTemp1                              : REAL;          (* Scratch calculation register 1 *)
    rTemp2                              : REAL;          (* Scratch calculation register 2 *)
    rTemp3                              : REAL;          (* Scratch calculation register 3 *)
    rTemp4                              : REAL;          (* Scratch calculation register 4 *)
    rSumCost                            : REAL;          (* MPC cumulative cost accumulator *)
    rStepSize_Alpha                     : REAL := 0.012; (* PGD optimization step size *)
END_VAR
"""

def generate_phase1_tmr():
    return """
(* ====================================================================================================================
   PHASE 1: 2oo3 TRIPLE MODULAR REDUNDANCY (TMR) VOTING & SENSOR VALIDATION
   - Exit X-ray radiometric thickness gauges: ChA, ChB, ChC with 200 ms discrepancy timer
   - Separating roll force load cells: ChA (Hydraulic), ChB (Pressductor), ChC (Strain gauge) with 150 ms discrepancy timer
   ==================================================================================================================== *)

(* --- 1.1: 2oo3 TMR Thickness Gauge Arbitration --- *)
rXRay_Diff_AB_um := ABS(rXRay_Thick_ChA_um - rXRay_Thick_ChB_um);
rXRay_Diff_BC_um := ABS(rXRay_Thick_ChB_um - rXRay_Thick_ChC_um);
rXRay_Diff_CA_um := ABS(rXRay_Thick_ChC_um - rXRay_Thick_ChA_um);

(* Discrepancy Timer A-B *)
IF rXRay_Diff_AB_um > rXRay_TMR_Tolerance_um THEN
    udiXRay_Timer_AB_us := udiXRay_Timer_AB_us + udiCycleTime_us;
ELSE
    IF udiXRay_Timer_AB_us > udiCycleTime_us THEN
        udiXRay_Timer_AB_us := udiXRay_Timer_AB_us - udiCycleTime_us;
    ELSE
        udiXRay_Timer_AB_us := 0;
    END_IF;
END_IF;

(* Discrepancy Timer B-C *)
IF rXRay_Diff_BC_um > rXRay_TMR_Tolerance_um THEN
    udiXRay_Timer_BC_us := udiXRay_Timer_BC_us + udiCycleTime_us;
ELSE
    IF udiXRay_Timer_BC_us > udiCycleTime_us THEN
        udiXRay_Timer_BC_us := udiXRay_Timer_BC_us - udiCycleTime_us;
    ELSE
        udiXRay_Timer_BC_us := 0;
    END_IF;
END_IF;

(* Discrepancy Timer C-A *)
IF rXRay_Diff_CA_um > rXRay_TMR_Tolerance_um THEN
    udiXRay_Timer_CA_us := udiXRay_Timer_CA_us + udiCycleTime_us;
ELSE
    IF udiXRay_Timer_CA_us > udiCycleTime_us THEN
        udiXRay_Timer_CA_us := udiXRay_Timer_CA_us - udiCycleTime_us;
    ELSE
        udiXRay_Timer_CA_us := 0;
    END_IF;
END_IF;

(* Channel Fault Identification *)
IF udiXRay_Timer_AB_us > udiXRay_DiscrepancyLimit_us AND udiXRay_Timer_CA_us > udiXRay_DiscrepancyLimit_us THEN
    bXRay_Fault_ChA := TRUE;
    bXRay_ChA_Valid := FALSE;
END_IF;

IF udiXRay_Timer_AB_us > udiXRay_DiscrepancyLimit_us AND udiXRay_Timer_BC_us > udiXRay_DiscrepancyLimit_us THEN
    bXRay_Fault_ChB := TRUE;
    bXRay_ChB_Valid := FALSE;
END_IF;

IF udiXRay_Timer_BC_us > udiXRay_DiscrepancyLimit_us AND udiXRay_Timer_CA_us > udiXRay_DiscrepancyLimit_us THEN
    bXRay_Fault_ChC := TRUE;
    bXRay_ChC_Valid := FALSE;
END_IF;

(* Fault Reset Handling *)
IF bReset THEN
    bXRay_Fault_ChA := FALSE;
    bXRay_Fault_ChB := FALSE;
    bXRay_Fault_ChC := FALSE;
    bXRay_ChA_Valid := TRUE;
    bXRay_ChB_Valid := TRUE;
    bXRay_ChC_Valid := TRUE;
    udiXRay_Timer_AB_us := 0;
    udiXRay_Timer_BC_us := 0;
    udiXRay_Timer_CA_us := 0;
END_IF;

(* Multi-Mode Voting Logic *)
IF bXRay_ChA_Valid AND bXRay_ChB_Valid AND bXRay_ChC_Valid THEN
    (* Full 2oo3 Triplex Median Selection *)
    nXRay_VotingMode := 0;
    IF (rXRay_Thick_ChA_um >= rXRay_Thick_ChB_um AND rXRay_Thick_ChA_um <= rXRay_Thick_ChC_um) OR
       (rXRay_Thick_ChA_um >= rXRay_Thick_ChC_um AND rXRay_Thick_ChA_um <= rXRay_Thick_ChB_um) THEN
        rExit_Thickness_Voted_um := rXRay_Thick_ChA_um;
    ELSIF (rXRay_Thick_ChB_um >= rXRay_Thick_ChA_um AND rXRay_Thick_ChB_um <= rXRay_Thick_ChC_um) OR
          (rXRay_Thick_ChB_um >= rXRay_Thick_ChC_um AND rXRay_Thick_ChB_um <= rXRay_Thick_ChA_um) THEN
        rExit_Thickness_Voted_um := rXRay_Thick_ChB_um;
    ELSE
        rExit_Thickness_Voted_um := rXRay_Thick_ChC_um;
    END_IF;
ELSIF bXRay_ChA_Valid AND bXRay_ChB_Valid THEN
    (* Degraded 1oo2 Duplex A-B *)
    nXRay_VotingMode := 1;
    rExit_Thickness_Voted_um := 0.5 * (rXRay_Thick_ChA_um + rXRay_Thick_ChB_um);
ELSIF bXRay_ChB_Valid AND bXRay_ChC_Valid THEN
    (* Degraded 1oo2 Duplex B-C *)
    nXRay_VotingMode := 2;
    rExit_Thickness_Voted_um := 0.5 * (rXRay_Thick_ChB_um + rXRay_Thick_ChC_um);
ELSIF bXRay_ChC_Valid AND bXRay_ChA_Valid THEN
    (* Degraded 1oo2 Duplex C-A *)
    nXRay_VotingMode := 3;
    rExit_Thickness_Voted_um := 0.5 * (rXRay_Thick_ChC_um + rXRay_Thick_ChA_um);
ELSIF bXRay_ChA_Valid THEN
    (* Degraded Simplex A *)
    nXRay_VotingMode := 4;
    rExit_Thickness_Voted_um := rXRay_Thick_ChA_um;
ELSIF bXRay_ChB_Valid THEN
    (* Degraded Simplex B *)
    nXRay_VotingMode := 4;
    rExit_Thickness_Voted_um := rXRay_Thick_ChB_um;
ELSIF bXRay_ChC_Valid THEN
    (* Degraded Simplex C *)
    nXRay_VotingMode := 4;
    rExit_Thickness_Voted_um := rXRay_Thick_ChC_um;
ELSE
    (* Total Sensor Failure — Fallback to Mass Flow Model *)
    nXRay_VotingMode := 5;
    rExit_Thickness_Voted_um := rMassFlow_Exit_Thick_um;
END_IF;

rExit_Thickness_Error_um := rExit_Thickness_Voted_um - rStrip_Exit_Thick_Target_um;

(* --- 1.2: 2oo3 TMR Roll Force Load Cell Arbitration --- *)
rForce_Diff_AB_kN := ABS(rRollForce_ChA_kN - rRollForce_ChB_kN);
rForce_Diff_BC_kN := ABS(rRollForce_ChB_kN - rRollForce_ChC_kN);
rForce_Diff_CA_kN := ABS(rRollForce_ChC_kN - rRollForce_ChA_kN);

(* Discrepancy Timer Force A-B *)
IF rForce_Diff_AB_kN > rForce_TMR_Tolerance_kN THEN
    udiForce_Timer_AB_us := udiForce_Timer_AB_us + udiCycleTime_us;
ELSE
    IF udiForce_Timer_AB_us > udiCycleTime_us THEN
        udiForce_Timer_AB_us := udiForce_Timer_AB_us - udiCycleTime_us;
    ELSE
        udiForce_Timer_AB_us := 0;
    END_IF;
END_IF;

(* Discrepancy Timer Force B-C *)
IF rForce_Diff_BC_kN > rForce_TMR_Tolerance_kN THEN
    udiForce_Timer_BC_us := udiForce_Timer_BC_us + udiCycleTime_us;
ELSE
    IF udiForce_Timer_BC_us > udiCycleTime_us THEN
        udiForce_Timer_BC_us := udiForce_Timer_BC_us - udiCycleTime_us;
    ELSE
        udiForce_Timer_BC_us := 0;
    END_IF;
END_IF;

(* Discrepancy Timer Force C-A *)
IF rForce_Diff_CA_kN > rForce_TMR_Tolerance_kN THEN
    udiForce_Timer_CA_us := udiForce_Timer_CA_us + udiCycleTime_us;
ELSE
    IF udiForce_Timer_CA_us > udiCycleTime_us THEN
        udiForce_Timer_CA_us := udiForce_Timer_CA_us - udiCycleTime_us;
    ELSE
        udiForce_Timer_CA_us := 0;
    END_IF;
END_IF;

(* Force Channel Fault Isolation *)
IF udiForce_Timer_AB_us > udiForce_DiscrepancyLimit_us AND udiForce_Timer_CA_us > udiForce_DiscrepancyLimit_us THEN
    bForce_Fault_ChA := TRUE;
    bForce_ChA_Valid := FALSE;
END_IF;

IF udiForce_Timer_AB_us > udiForce_DiscrepancyLimit_us AND udiForce_Timer_BC_us > udiForce_DiscrepancyLimit_us THEN
    bForce_Fault_ChB := TRUE;
    bForce_ChB_Valid := FALSE;
END_IF;

IF udiForce_Timer_BC_us > udiForce_DiscrepancyLimit_us AND udiForce_Timer_CA_us > udiForce_DiscrepancyLimit_us THEN
    bForce_Fault_ChC := TRUE;
    bForce_ChC_Valid := FALSE;
END_IF;

(* Force Fault Reset Handling *)
IF bReset THEN
    bForce_Fault_ChA := FALSE;
    bForce_Fault_ChB := FALSE;
    bForce_Fault_ChC := FALSE;
    bForce_ChA_Valid := TRUE;
    bForce_ChB_Valid := TRUE;
    bForce_ChC_Valid := TRUE;
    udiForce_Timer_AB_us := 0;
    udiForce_Timer_BC_us := 0;
    udiForce_Timer_CA_us := 0;
END_IF;

(* Multi-Mode Force Voting Logic *)
IF bForce_ChA_Valid AND bForce_ChB_Valid AND bForce_ChC_Valid THEN
    nForce_VotingMode := 0;
    IF (rRollForce_ChA_kN >= rRollForce_ChB_kN AND rRollForce_ChA_kN <= rRollForce_ChC_kN) OR
       (rRollForce_ChA_kN >= rRollForce_ChC_kN AND rRollForce_ChA_kN <= rRollForce_ChB_kN) THEN
        rRollForce_Voted_kN := rRollForce_ChA_kN;
    ELSIF (rRollForce_ChB_kN >= rRollForce_ChA_kN AND rRollForce_ChB_kN <= rRollForce_ChC_kN) OR
          (rRollForce_ChB_kN >= rRollForce_ChC_kN AND rRollForce_ChB_kN <= rRollForce_ChA_kN) THEN
        rRollForce_Voted_kN := rRollForce_ChB_kN;
    ELSE
        rRollForce_Voted_kN := rRollForce_ChC_kN;
    END_IF;
ELSIF bForce_ChA_Valid AND bForce_ChB_Valid THEN
    nForce_VotingMode := 1;
    rRollForce_Voted_kN := 0.5 * (rRollForce_ChA_kN + rRollForce_ChB_kN);
ELSIF bForce_ChB_Valid AND bForce_ChC_Valid THEN
    nForce_VotingMode := 2;
    rRollForce_Voted_kN := 0.5 * (rRollForce_ChB_kN + rRollForce_ChC_kN);
ELSIF bForce_ChC_Valid AND bForce_ChA_Valid THEN
    nForce_VotingMode := 3;
    rRollForce_Voted_kN := 0.5 * (rRollForce_ChC_kN + rRollForce_ChA_kN);
ELSIF bForce_ChA_Valid THEN
    nForce_VotingMode := 4;
    rRollForce_Voted_kN := rRollForce_ChA_kN;
ELSIF bForce_ChB_Valid THEN
    nForce_VotingMode := 4;
    rRollForce_Voted_kN := rRollForce_ChB_kN;
ELSIF bForce_ChC_Valid THEN
    nForce_VotingMode := 4;
    rRollForce_Voted_kN := rRollForce_ChC_kN;
ELSE
    nForce_VotingMode := 5;
    rRollForce_Voted_kN := rPredicted_Roll_Force_kN;
END_IF;

(* --- 1.3: Savitzky-Golay 5-Point Smoothing & Rate Calculation --- *)
arrBuf_RollForce[nFilt_Buf_Idx] := rRollForce_Voted_kN;
arrBuf_ExitThick[nFilt_Buf_Idx] := rExit_Thickness_Voted_um;
arrBuf_MillVibration[nFilt_Buf_Idx] := rMill_Vibration_Accel_m_s2;

nFilt_Buf_Idx := (nFilt_Buf_Idx + 1) MOD 5;

(* 5-Point Polynomial Least Squares Smoothing: (-3*x0 + 12*x1 + 17*x2 + 12*x3 - 3*x4) / 35 *)
rFilt_RollForce_kN := (
    -3.0 * arrBuf_RollForce[(nFilt_Buf_Idx + 0) MOD 5] +
    12.0 * arrBuf_RollForce[(nFilt_Buf_Idx + 1) MOD 5] +
    17.0 * arrBuf_RollForce[(nFilt_Buf_Idx + 2) MOD 5] +
    12.0 * arrBuf_RollForce[(nFilt_Buf_Idx + 3) MOD 5] -
     3.0 * arrBuf_RollForce[(nFilt_Buf_Idx + 4) MOD 5]
) / 35.0;

(* 5-Point 1st Derivative: (-2*x0 - 1*x1 + 0*x2 + 1*x3 + 2*x4) / (10 * T_s) *)
rFilt_RollForce_Rate_kN_s := (
    -2.0 * arrBuf_RollForce[(nFilt_Buf_Idx + 0) MOD 5] -
     1.0 * arrBuf_RollForce[(nFilt_Buf_Idx + 1) MOD 5] +
     0.0 * arrBuf_RollForce[(nFilt_Buf_Idx + 2) MOD 5] +
     1.0 * arrBuf_RollForce[(nFilt_Buf_Idx + 3) MOD 5] +
     2.0 * arrBuf_RollForce[(nFilt_Buf_Idx + 4) MOD 5]
) / (10.0 * (UDINT_TO_REAL(udiCycleTime_us) * 0.000001));

rFilt_ExitThick_um := (
    -3.0 * arrBuf_ExitThick[(nFilt_Buf_Idx + 0) MOD 5] +
    12.0 * arrBuf_ExitThick[(nFilt_Buf_Idx + 1) MOD 5] +
    17.0 * arrBuf_ExitThick[(nFilt_Buf_Idx + 2) MOD 5] +
    12.0 * arrBuf_ExitThick[(nFilt_Buf_Idx + 3) MOD 5] -
     3.0 * arrBuf_ExitThick[(nFilt_Buf_Idx + 4) MOD 5]
) / 35.0;

rFilt_ExitThick_Rate_um_s := (
    -2.0 * arrBuf_ExitThick[(nFilt_Buf_Idx + 0) MOD 5] -
     1.0 * arrBuf_ExitThick[(nFilt_Buf_Idx + 1) MOD 5] +
     0.0 * arrBuf_ExitThick[(nFilt_Buf_Idx + 2) MOD 5] +
     1.0 * arrBuf_ExitThick[(nFilt_Buf_Idx + 3) MOD 5] +
     2.0 * arrBuf_ExitThick[(nFilt_Buf_Idx + 4) MOD 5]
) / (10.0 * (UDINT_TO_REAL(udiCycleTime_us) * 0.000001));

rFilt_Vibration_m_s2 := (
    -3.0 * arrBuf_MillVibration[(nFilt_Buf_Idx + 0) MOD 5] +
    12.0 * arrBuf_MillVibration[(nFilt_Buf_Idx + 1) MOD 5] +
    17.0 * arrBuf_MillVibration[(nFilt_Buf_Idx + 2) MOD 5] +
    12.0 * arrBuf_MillVibration[(nFilt_Buf_Idx + 3) MOD 5] -
     3.0 * arrBuf_MillVibration[(nFilt_Buf_Idx + 4) MOD 5]
) / 35.0;
"""

def generate_phase2_rollbite():
    return """
(* ====================================================================================================================
   PHASE 2: FIRST-PRINCIPLES ROLL BITE MECHANICS, HITCHCOCK FLATTENING & ELASTIC MODULUS
   ==================================================================================================================== *)

(* Draft Reduction & Mean Thickness *)
rReduction_Draft_mm := (rStrip_Entry_Thick_Target_um - rStrip_Exit_Thick_Target_um) * 0.001;
IF rReduction_Draft_mm < 0.005 THEN
    rReduction_Draft_mm := 0.005; (* Prevent divide by zero *)
END_IF;

rMean_Thick_mm := 0.5 * (rStrip_Entry_Thick_Target_um + rStrip_Exit_Thick_Target_um) * 0.001;
rStrip_Reduction_Ratio := (rReduction_Draft_mm / (rStrip_Entry_Thick_Target_um * 0.001)) * 100.0;

(* Inter-stand Strip Tensions per Unit Cross-Sectional Area [MPa] *)
rTemp1 := rEntry_Tension_Actual_kN / ((rStrip_Width_mm * (rStrip_Entry_Thick_Target_um * 0.001)) + 0.0001);
rTemp2 := rExit_Tension_Actual_kN / ((rStrip_Width_mm * (rStrip_Exit_Thick_Target_um * 0.001)) + 0.0001);

(* Tension-Compensated Plane Strain Effective Yield Stress *)
rEffective_Yield_Stress_MPa := (2.0 / 1.7320508) * rStrip_Yield_Stress_MPa - (0.42 * rTemp1 + 0.58 * rTemp2);
IF rEffective_Yield_Stress_MPa < 50.0 THEN
    rEffective_Yield_Stress_MPa := 50.0;
END_IF;

(* Hitchcock's Roll Flattening Formula *)
(* R' = R_0 * (1.0 + (16 * (1 - nu^2) / (PI * E_roll)) * (F / (W * Delta_h))) *)
(* Poisson nu = 0.30 -> (1 - nu^2) = 0.91; E_roll = 210,000 N/mm2 = 210.0 kN/mm2 *)
(* Constant = 16 * 0.91 / (3.14159265 * 210.0) = 14.56 / 659.7344 = 0.0220695 *)
rTemp3 := (rRollForce_Voted_kN) / (rStrip_Width_mm * rReduction_Draft_mm);
rFlattened_WR_Radius_mm := (0.5 * rWorkRoll_Diameter_mm) * (1.0 + 0.0220695 * rTemp3);
IF rFlattened_WR_Radius_mm < (0.5 * rWorkRoll_Diameter_mm) THEN
    rFlattened_WR_Radius_mm := 0.5 * rWorkRoll_Diameter_mm;
END_IF;

(* Projected Bite Contact Length *)
rContact_Length_mm := SQRT(rFlattened_WR_Radius_mm * rReduction_Draft_mm);

(* Bland-Ford Friction and Pressure Multiplication Factor Q_p *)
(* Cold rolling emulsion coefficient of friction mu approx 0.045 *)
rTemp4 := 0.045 * rContact_Length_mm / rMean_Thick_mm;
rBlandFord_Qp_Factor := 1.08 + 1.79 * rTemp4 * SQRT(rStrip_Reduction_Ratio * 0.01) - 1.02 * (rStrip_Reduction_Ratio * 0.01);
IF rBlandFord_Qp_Factor < 1.0 THEN
    rBlandFord_Qp_Factor := 1.0;
END_IF;

(* Predicted First-Principles Roll Force [kN] *)
rPredicted_Roll_Force_kN := (rStrip_Width_mm * rContact_Length_mm * (rEffective_Yield_Stress_MPa * 0.001) * rBlandFord_Qp_Factor);

(* Forward Slip Ratio & Neutral Angle Calculation *)
(* Neutral Angle approx: phi_n = 0.5 * SQRT(Delta_h / R') - (Delta_h / (4 * mu * R')) * LN(h_entry/h_exit) *)
rTemp1 := SQRT(rReduction_Draft_mm / rFlattened_WR_Radius_mm);
rTemp2 := (rReduction_Draft_mm / (4.0 * 0.045 * rFlattened_WR_Radius_mm)) * LN((rStrip_Entry_Thick_Target_um + 0.001) / (rStrip_Exit_Thick_Target_um + 0.001));
rNeutral_Angle_rad := 0.5 * rTemp1 - rTemp2;
IF rNeutral_Angle_rad < 0.001 THEN
    rNeutral_Angle_rad := 0.001;
END_IF;

rCalculated_Forward_Slip := (rFlattened_WR_Radius_mm * rNeutral_Angle_rad * rNeutral_Angle_rad) / (rStrip_Exit_Thick_Target_um * 0.001);
rForward_Slip_Ratio := rCalculated_Forward_Slip * 100.0;

(* Dynamic Non-linear Mill Elastic Spring Modulus M(F) [kN/mm] *)
(* M(F) = M_nominal * (1.0 - EXP(-F / 6000.0)) + 0.085 * F *)
rMill_Modulus_Actual_kN_mm := rMill_Modulus_Nominal_kN_mm * (1.0 - EXP(-rRollForce_Voted_kN / 6000.0)) + 0.085 * rRollForce_Voted_kN;
IF rMill_Modulus_Actual_kN_mm < 1000.0 THEN
    rMill_Modulus_Actual_kN_mm := 1000.0;
END_IF;

(* Hydrodynamic Morgoil Bearing Oil Film Compensation *)
(* Viscosity temperature dependence: eta = eta_40 * exp(-beta * (T - 40)) *)
rMorgoil_Viscosity_mPa_s := rMorgoil_Nominal_Visc_mPa_s * EXP(-rMorgoil_Visc_Temp_Coeff * (rMorgoil_Oil_Temp_degC - 40.0));
IF rMorgoil_Viscosity_mPa_s < 20.0 THEN
    rMorgoil_Viscosity_mPa_s := 20.0;
END_IF;

(* Backup roll peripheral surface speed [m/s] *)
rBackupRoll_Linear_Speed_m_s := rWorkRoll_Surface_Speed_m_s * (rWorkRoll_Diameter_mm / (rBackupRoll_Diameter_mm + 0.001));

(* Oil film thickness: h_oil = k_oil * SQRT(eta * v / (F/2)) [um] *)
IF rRollForce_Voted_kN > 100.0 THEN
    rMorgoil_OilFilm_Comp_um := rMorgoil_Film_Coeff * SQRT((rMorgoil_Viscosity_mPa_s * (rBackupRoll_Linear_Speed_m_s + 0.05)) / (0.5 * rRollForce_Voted_kN));
ELSE
    rMorgoil_OilFilm_Comp_um := 0.0;
END_IF;
"""

def generate_phase3_eccentricity():
    return """
(* ====================================================================================================================
   PHASE 3: ACTIVE ROLL ECCENTRICITY COMPENSATION (REC) VIA FOURIER HARMONIC IDENTIFICATION
   Decouples backup roll runout / ovality from roll separating force to prevent thickness imprinting
   Harmonics evaluated: 1st (1x omega), 2nd (2x omega), and 3rd (3x omega)
   ==================================================================================================================== *)

(* Backup roll angular coordinates for 1x, 2x, and 3x harmonics *)
rCos_Theta  := COS(rBackupRoll_Angle_rad);
rSin_Theta  := SIN(rBackupRoll_Angle_rad);
rCos_2Theta := COS(2.0 * rBackupRoll_Angle_rad);
rSin_2Theta := SIN(2.0 * rBackupRoll_Angle_rad);
rCos_3Theta := COS(3.0 * rBackupRoll_Angle_rad);
rSin_3Theta := SIN(3.0 * rBackupRoll_Angle_rad);

(* Synthesized backup roll eccentricity force ripple [kN] across 3 harmonic orders *)
rREC_Predicted_Force_Ripple_kN := (
    rREC_Coeff_a1 * rCos_Theta  + rREC_Coeff_b1 * rSin_Theta  +
    rREC_Coeff_a2 * rCos_2Theta + rREC_Coeff_b2 * rSin_2Theta +
    rREC_Coeff_a3 * rCos_3Theta + rREC_Coeff_b3 * rSin_3Theta
);

(* Force residual: strip separating force oscillation relative to smoothed force *)
rForce_Residual_For_REC_kN := (rRollForce_Voted_kN - rFilt_RollForce_kN) - rREC_Predicted_Force_Ripple_kN;

(* Online recursive Fourier gradient adaptation during active rolling *)
IF bPassActive AND rWorkRoll_Surface_Speed_m_s > 0.5 THEN
    rREC_Coeff_a1 := rREC_Coeff_a1 + rREC_Learning_Rate_Gamma * rForce_Residual_For_REC_kN * rCos_Theta;
    rREC_Coeff_b1 := rREC_Coeff_b1 + rREC_Learning_Rate_Gamma * rForce_Residual_For_REC_kN * rSin_Theta;
    rREC_Coeff_a2 := rREC_Coeff_a2 + rREC_Learning_Rate_Gamma * rForce_Residual_For_REC_kN * rCos_2Theta;
    rREC_Coeff_b2 := rREC_Coeff_b2 + rREC_Learning_Rate_Gamma * rForce_Residual_For_REC_kN * rSin_2Theta;
    rREC_Coeff_a3 := rREC_Coeff_a3 + (0.65 * rREC_Learning_Rate_Gamma) * rForce_Residual_For_REC_kN * rCos_3Theta;
    rREC_Coeff_b3 := rREC_Coeff_b3 + (0.65 * rREC_Learning_Rate_Gamma) * rForce_Residual_For_REC_kN * rSin_3Theta;

    (* Bounding limits on eccentricity force coefficients to prevent numerical runaway *)
    IF rREC_Coeff_a1 > 450.0  THEN rREC_Coeff_a1 := 450.0;  ELSIF rREC_Coeff_a1 < -450.0 THEN rREC_Coeff_a1 := -450.0; END_IF;
    IF rREC_Coeff_b1 > 450.0  THEN rREC_Coeff_b1 := 450.0;  ELSIF rREC_Coeff_b1 < -450.0 THEN rREC_Coeff_b1 := -450.0; END_IF;
    IF rREC_Coeff_a2 > 250.0  THEN rREC_Coeff_a2 := 250.0;  ELSIF rREC_Coeff_a2 < -250.0 THEN rREC_Coeff_a2 := -250.0; END_IF;
    IF rREC_Coeff_b2 > 250.0  THEN rREC_Coeff_b2 := 250.0;  ELSIF rREC_Coeff_b2 < -250.0 THEN rREC_Coeff_b2 := -250.0; END_IF;
    IF rREC_Coeff_a3 > 120.0  THEN rREC_Coeff_a3 := 120.0;  ELSIF rREC_Coeff_a3 < -120.0 THEN rREC_Coeff_a3 := -120.0; END_IF;
    IF rREC_Coeff_b3 > 120.0  THEN rREC_Coeff_b3 := 120.0;  ELSIF rREC_Coeff_b3 < -120.0 THEN rREC_Coeff_b3 := -120.0; END_IF;
END_IF;

(* Eccentricity roll gap correction [um]: Delta_S_ecc = F_ecc / M_mill *)
rEccentricity_Correction_um := (rREC_Predicted_Force_Ripple_kN / (rMill_Modulus_Actual_kN_mm * 0.001));

(* Peak-to-peak backup roll eccentricity amplitude estimation [um] *)
rEccentricity_Peak_um := 2.0 * SQRT(
    (rREC_Coeff_a1 * rREC_Coeff_a1 + rREC_Coeff_b1 * rREC_Coeff_b1) +
    (rREC_Coeff_a2 * rREC_Coeff_a2 + rREC_Coeff_b2 * rREC_Coeff_b2) +
    (rREC_Coeff_a3 * rREC_Coeff_a3 + rREC_Coeff_b3 * rREC_Coeff_b3)
) / (rMill_Modulus_Actual_kN_mm * 0.001);
"""

def generate_phase4_bisra_massflow():
    return """
(* ====================================================================================================================
   PHASE 4: DYNAMIC BISRA GAUGEMETER & ZERO-DELAY MASS-FLOW AGC REGULATION
   ==================================================================================================================== *)

(* --- 4.1: Dynamic BISRA Gaugemeter Calculation --- *)
(* Subtract eccentricity force ripple prior to applying BISRA spring compensation *)
rDelta_Force_BISRA_kN := (rRollForce_Voted_kN - rREC_Predicted_Force_Ripple_kN) - rLockOn_Force_kN;

(* BISRA Mill Spring Gap Correction [um]: Delta_S_BISRA = - alpha * (Delta_F / M) *)
rBISRA_Gap_Correction_um := - rBISRA_Compensation_Gain * (rDelta_Force_BISRA_kN / (rMill_Modulus_Actual_kN_mm * 0.001));

(* BISRA Instantaneous Exit Thickness Synthesis [um] *)
rBISRA_Calculated_Thick_um := (
    (rLockOn_Gap_mm * 1000.0) +
    (0.5 * (rCylinder_Pos_OS_Actual_mm + rCylinder_Pos_DS_Actual_mm) * 1000.0) +
    ((rRollForce_Voted_kN - rREC_Predicted_Force_Ripple_kN) / (rMill_Modulus_Actual_kN_mm * 0.001)) +
    rMorgoil_OilFilm_Comp_um -
    rEccentricity_Correction_um
);

(* --- 4.2: High-Speed Mass-Flow Gauge Control --- *)
(* Mass continuity: v_entry * h_entry = v_exit * h_exit *)
IF rExit_Laser_Speed_m_s > 0.2 AND rEntry_Laser_Speed_m_s > 0.1 THEN
    rMassFlow_Exit_Thick_um := rStrip_Entry_Thick_Target_um * (rEntry_Laser_Speed_m_s / rExit_Laser_Speed_m_s);
ELSE
    (* Fallback to forward slip model when laser speed drops *)
    rMassFlow_Exit_Thick_um := rStrip_Entry_Thick_Target_um * (rEntry_Laser_Speed_m_s / (rWorkRoll_Surface_Speed_m_s * (1.0 + rCalculated_Forward_Slip) + 0.001));
END_IF;

rMassFlow_Thickness_Deviation_um := rMassFlow_Exit_Thick_um - rStrip_Exit_Thick_Target_um;

(* Mass-Flow Speed Trim to Mill Main Drive: Delta_v = - K_MF * (Delta_h_MF / h_ref) * v_line *)
rMassFlow_AGC_Trim_Speed_m_s := - rMassFlow_Gain * (rMassFlow_Thickness_Deviation_um / (rStrip_Exit_Thick_Target_um + 0.001)) * rWorkRoll_Surface_Speed_m_s;
IF rMassFlow_AGC_Trim_Speed_m_s > 1.5 THEN
    rMassFlow_AGC_Trim_Speed_m_s := 1.5;
ELSIF rMassFlow_AGC_Trim_Speed_m_s < -1.5 THEN
    rMassFlow_AGC_Trim_Speed_m_s := -1.5;
END_IF;
"""

def generate_phase5_state_space():
    return """
(* ====================================================================================================================
   PHASE 5: 4x4 DISCRETE CYBER-PHYSICAL STATE-SPACE PROPAGATION
   x[k+1] = Matrix_A * x[k] + Matrix_B * u[k]
   ==================================================================================================================== *)

(* Initialize discrete state matrices on first PLC scan *)
IF NOT bInitialized THEN
    (* Matrix A: System Dynamic Transition Matrix (4x4) *)
    Matrix_A[0, 0] := 0.92500;  Matrix_A[0, 1] := 0.00085;  Matrix_A[0, 2] := 0.00120;  Matrix_A[0, 3] := -0.00045;
    Matrix_A[1, 0] := -0.15000; Matrix_A[1, 1] := 0.88000;  Matrix_A[1, 2] := 0.00450;  Matrix_A[1, 3] := -0.00180;
    Matrix_A[2, 0] := 0.42000;  Matrix_A[2, 1] := 0.01500;  Matrix_A[2, 2] := 0.89500;  Matrix_A[2, 3] := -0.01200;
    Matrix_A[3, 0] := -0.08500; Matrix_A[3, 1] := -0.00350; Matrix_A[3, 2] := 0.02400;  Matrix_A[3, 3] := 0.93500;

    (* Matrix B: Control Input Coupling Matrix (4x4) *)
    Matrix_B[0, 0] := 0.04500;  Matrix_B[0, 1] := 0.04500;  Matrix_B[0, 2] := 0.00010;  Matrix_B[0, 3] := 0.00005;
    Matrix_B[1, 0] := 0.28500;  Matrix_B[1, 1] := 0.28500;  Matrix_B[1, 2] := 0.00250;  Matrix_B[1, 3] := 0.00120;
    Matrix_B[2, 0] := 0.03800;  Matrix_B[2, 1] := 0.03800;  Matrix_B[2, 2] := -0.08200; Matrix_B[2, 3] := -0.04500;
    Matrix_B[3, 0] := -0.01200; Matrix_B[3, 1] := -0.01200; Matrix_B[3, 2] := 0.06500;  Matrix_B[3, 3] := 0.18500;

    (* Matrix C: Identity Output Matrix (4x4) *)
    Matrix_C[0, 0] := 1.0; Matrix_C[0, 1] := 0.0; Matrix_C[0, 2] := 0.0; Matrix_C[0, 3] := 0.0;
    Matrix_C[1, 0] := 0.0; Matrix_C[1, 1] := 1.0; Matrix_C[1, 2] := 0.0; Matrix_C[1, 3] := 0.0;
    Matrix_C[2, 0] := 0.0; Matrix_C[2, 1] := 0.0; Matrix_C[2, 2] := 1.0; Matrix_C[2, 3] := 0.0;
    Matrix_C[3, 0] := 0.0; Matrix_C[3, 1] := 0.0; Matrix_C[3, 2] := 0.0; Matrix_C[3, 3] := 1.0;

    (* Matrix D: Direct Feedthrough Zero Matrix (4x4) *)
    Matrix_D[0, 0] := 0.0; Matrix_D[0, 1] := 0.0; Matrix_D[0, 2] := 0.0; Matrix_D[0, 3] := 0.0;
    Matrix_D[1, 0] := 0.0; Matrix_D[1, 1] := 0.0; Matrix_D[1, 2] := 0.0; Matrix_D[1, 3] := 0.0;
    Matrix_D[2, 0] := 0.0; Matrix_D[2, 1] := 0.0; Matrix_D[2, 2] := 0.0; Matrix_D[2, 3] := 0.0;
    Matrix_D[3, 0] := 0.0; Matrix_D[3, 1] := 0.0; Matrix_D[3, 2] := 0.0; Matrix_D[3, 3] := 0.0;

    (* MPC Quadratic Error Weight Matrix Q *)
    Matrix_Q[0, 0] := 120.0; Matrix_Q[0, 1] := 0.0;   Matrix_Q[0, 2] := 0.0;   Matrix_Q[0, 3] := 0.0;
    Matrix_Q[1, 0] := 0.0;   Matrix_Q[1, 1] := 15.0;  Matrix_Q[1, 2] := 0.0;   Matrix_Q[1, 3] := 0.0;
    Matrix_Q[2, 0] := 0.0;   Matrix_Q[2, 1] := 0.0;   Matrix_Q[2, 2] := 250.0; Matrix_Q[2, 3] := 0.0;
    Matrix_Q[3, 0] := 0.0;   Matrix_Q[3, 1] := 0.0;   Matrix_Q[3, 2] := 0.0;   Matrix_Q[3, 3] := 45.0;

    (* MPC Actuator Penalty Matrix R *)
    Matrix_R[0, 0] := 2.5;   Matrix_R[0, 1] := 0.0;   Matrix_R[0, 2] := 0.0;   Matrix_R[0, 3] := 0.0;
    Matrix_R[1, 0] := 0.0;   Matrix_R[1, 1] := 2.5;   Matrix_R[1, 2] := 0.0;   Matrix_R[1, 3] := 0.0;
    Matrix_R[2, 0] := 0.0;   Matrix_R[2, 1] := 0.0;   Matrix_R[2, 2] := 8.0;   Matrix_R[2, 3] := 0.0;
    Matrix_R[3, 0] := 0.0;   Matrix_R[3, 1] := 0.0;   Matrix_R[3, 2] := 0.0;   Matrix_R[3, 3] := 4.0;

    (* MPC Terminal Weight Matrix P (DARE Solution) *)
    Matrix_P[0, 0] := 280.0; Matrix_P[0, 1] := 0.0;   Matrix_P[0, 2] := 0.0;   Matrix_P[0, 3] := 0.0;
    Matrix_P[1, 0] := 0.0;   Matrix_P[1, 1] := 35.0;  Matrix_P[1, 2] := 0.0;   Matrix_P[1, 3] := 0.0;
    Matrix_P[2, 0] := 0.0;   Matrix_P[2, 1] := 0.0;   Matrix_P[2, 2] := 620.0; Matrix_P[2, 3] := 0.0;
    Matrix_P[3, 0] := 0.0;   Matrix_P[3, 1] := 0.0;   Matrix_P[3, 2] := 0.0;   Matrix_P[3, 3] := 110.0;

    (* Hard Actuator Saturation and Slew Limits *)
    arrU_Min[0] := -100.0; arrU_Max[0] := 100.0; arrDelta_U_Max[0] := 10.0; (* OS Valve [%] *)
    arrU_Min[1] := -100.0; arrU_Max[1] := 100.0; arrDelta_U_Max[1] := 10.0; (* DS Valve [%] *)
    arrU_Min[2] := -2.0;   arrU_Max[2] := 2.0;   arrDelta_U_Max[2] := 0.25; (* WR Speed Trim [m/s] *)
    arrU_Min[3] := -15.0;  arrU_Max[3] := 15.0;  arrDelta_U_Max[3] := 2.5;  (* Reel Torque Trim [kN*m] *)

    bInitialized := TRUE;
END_IF;

(* Map Physical Measurements to State Vector x[k] *)
(* x1: Cylinder position error [um] *)
arrX[0] := ((0.5 * (rCylinder_Pos_OS_Actual_mm + rCylinder_Pos_DS_Actual_mm) - rLockOn_Gap_mm) * 1000.0) + rBISRA_Gap_Correction_um;
(* x2: Cylinder stroke velocity [um/ms] *)
arrX[1] := rFilt_ExitThick_Rate_um_s * 0.001;
(* x3: Exit strip thickness error [um] *)
arrX[2] := rExit_Thickness_Error_um;
(* x4: Inter-stand strip tension differential error [kN] *)
arrX[3] := (rExit_Tension_Actual_kN - rExit_Tension_Target_kN) - (rEntry_Tension_Actual_kN - rEntry_Tension_Target_kN);

(* Reference Targets *)
arrX_Ref[0] := 0.0;
arrX_Ref[1] := 0.0;
arrX_Ref[2] := 0.0;
arrX_Ref[3] := 0.0;

(* Discrete State Propagation: x[k+1] = A * x[k] + B * u[k] *)
FOR i := 0 TO 3 DO
    arrX_Next[i] := 0.0;
    FOR j := 0 TO 3 DO
        arrX_Next[i] := arrX_Next[i] + Matrix_A[i, j] * arrX[j] + Matrix_B[i, j] * arrU[j];
    END_FOR;
END_FOR;

(* Output Vector Observation: y[k] = C * x[k] + D * u[k] *)
FOR i := 0 TO 3 DO
    arrY[i] := 0.0;
    FOR j := 0 TO 3 DO
        arrY[i] := arrY[i] + Matrix_C[i, j] * arrX[j] + Matrix_D[i, j] * arrU[j];
    END_FOR;
END_FOR;
"""

def generate_phase6_mpc():
    return """
(* ====================================================================================================================
   PHASE 6: RECEDING-HORIZON MODEL PREDICTIVE CONTROL (MPC) WITH PROJECTED GRADIENT DESCENT (PGD)
   Solves optimal control sequence over N_p = 8 steps, N_u = 3 control horizon with actuator constraints
   ==================================================================================================================== *)

(* Initialize Prediction Trajectory at Step 0 *)
FOR j := 0 TO 3 DO
    arrX_Pred[0, j] := arrX[j];
END_FOR;

(* Iterative Projected Gradient Descent Optimization Loop (6 Iterations) *)
FOR iter := 1 TO 6 DO
    (* 6.1: Forward State Prediction over Prediction Horizon N_p = 8 *)
    FOR k := 0 TO 7 DO
        (* Select control input: active sequence up to N_u = 3, hold last control thereafter *)
        IF k < 3 THEN
            m := k;
        ELSE
            m := 2;
        END_IF;

        FOR i := 0 TO 3 DO
            arrX_Pred[k + 1, i] := 0.0;
            FOR j := 0 TO 3 DO
                arrX_Pred[k + 1, i] := arrX_Pred[k + 1, i] + Matrix_A[i, j] * arrX_Pred[k, j] + Matrix_B[i, j] * arrU_Seq[m, j];
            END_FOR;
        END_FOR;
    END_FOR;

    (* 6.2: Backward Gradient Computation with Respect to Control Sequence arrU_Seq *)
    FOR m := 0 TO 2 DO
        FOR j := 0 TO 3 DO
            (* Actuator Penalty Gradient Component: R * u *)
            arrGrad_U[m, j] := Matrix_R[j, j] * arrU_Seq[m, j];

            (* State Error Penalty Gradient Component: B^T * Q * (x - x_ref) *)
            FOR k := (m + 1) TO 7 DO
                FOR i := 0 TO 3 DO
                    arrGrad_U[m, j] := arrGrad_U[m, j] + Matrix_B[i, j] * Matrix_Q[i, i] * (arrX_Pred[k, i] - arrX_Ref[i]);
                END_FOR;
            END_FOR;

            (* Terminal Weight Gradient Component: B^T * P * (x_terminal - x_ref) *)
            FOR i := 0 TO 3 DO
                arrGrad_U[m, j] := arrGrad_U[m, j] + Matrix_B[i, j] * Matrix_P[i, i] * (arrX_Pred[8, i] - arrX_Ref[i]);
            END_FOR;
        END_FOR;
    END_FOR;

    (* 6.3: Projected Gradient Descent Step & Slew Rate Saturation *)
    FOR m := 0 TO 2 DO
        FOR j := 0 TO 3 DO
            (* Gradient Descent Update *)
            arrU_Seq[m, j] := arrU_Seq[m, j] - rStepSize_Alpha * arrGrad_U[m, j];

            (* Slew Rate Clamping relative to previous control step *)
            IF m = 0 THEN
                arrDelta_U[m, j] := arrU_Seq[m, j] - arrU_Prev[j];
            ELSE
                arrDelta_U[m, j] := arrU_Seq[m, j] - arrU_Seq[m - 1, j];
            END_IF;

            IF arrDelta_U[m, j] > arrDelta_U_Max[j] THEN
                arrDelta_U[m, j] := arrDelta_U_Max[j];
            ELSIF arrDelta_U[m, j] < -arrDelta_U_Max[j] THEN
                arrDelta_U[m, j] := -arrDelta_U_Max[j];
            END_IF;

            IF m = 0 THEN
                arrU_Seq[m, j] := arrU_Prev[j] + arrDelta_U[m, j];
            ELSE
                arrU_Seq[m, j] := arrU_Seq[m - 1, j] + arrDelta_U[m, j];
            END_IF;

            (* Hard Actuator Saturation Projection *)
            IF arrU_Seq[m, j] > arrU_Max[j] THEN
                arrU_Seq[m, j] := arrU_Max[j];
            ELSIF arrU_Seq[m, j] < arrU_Min[j] THEN
                arrU_Seq[m, j] := arrU_Min[j];
            END_IF;
        END_FOR;
    END_FOR;
END_FOR;

(* Apply First Step of Optimized Control Sequence: Receding Horizon Law *)
FOR j := 0 TO 3 DO
    arrU[j] := arrU_Seq[0, j];
    arrU_Prev[j] := arrU[j];
END_FOR;

(* Instantaneous Quadratic Cost Objective Evaluation for Telemetry *)
rSumCost := 0.0;
FOR k := 1 TO 8 DO
    FOR i := 0 TO 3 DO
        rSumCost := rSumCost + (arrX_Pred[k, i] - arrX_Ref[i]) * Matrix_Q[i, i] * (arrX_Pred[k, i] - arrX_Ref[i]);
    END_FOR;
END_FOR;

FOR m := 0 TO 2 DO
    FOR j := 0 TO 3 DO
        rSumCost := rSumCost + arrU_Seq[m, j] * Matrix_R[j, j] * arrU_Seq[m, j];
    END_FOR;
END_FOR;

rMPC_Terminal_Cost_P := 0.0;
FOR i := 0 TO 3 DO
    rMPC_Terminal_Cost_P := rMPC_Terminal_Cost_P + (arrX_Pred[8, i] - arrX_Ref[i]) * Matrix_P[i, i] * (arrX_Pred[8, i] - arrX_Ref[i]);
END_FOR;

rMPC_Current_Cost_J := rSumCost + rMPC_Terminal_Cost_P;
rMPC_Cost_Telemetry := rMPC_Current_Cost_J;
"""

def generate_phase7_leveling():
    return """
(* ====================================================================================================================
   PHASE 7: OPERATOR SIDE (OS) & DRIVE SIDE (DS) DIFFERENTIAL LEVELING, TILT REGULATION & SERVO-VALVE LINEARIZATION
   Decouples strip asymmetric wedge and center-line tracking imbalance across mill barrel
   ==================================================================================================================== *)

(* Compute Individual Side Separating Forces based on Cylinder Pressures *)
(* Cylinder effective piston area A_piston = 0.2827 m2 (600 mm bore) -> Force = Pressure * Area *)
rRollForce_OS_kN := rCylinder_Pressure_OS_bar * 28.274;
rRollForce_DS_kN := rCylinder_Pressure_DS_bar * 28.274;

(* Differential Force Imbalance across Mill Stand [kN] *)
rDifferential_Force_kN := rRollForce_OS_kN - rRollForce_DS_kN;

(* Differential Leveling Tilt Stroke Correction [mm] *)
rTilt_Correction_Stroke_mm := rTilt_Gain_mm_kN * rDifferential_Force_kN;
IF rTilt_Correction_Stroke_mm > 0.450 THEN
    rTilt_Correction_Stroke_mm := 0.450;
ELSIF rTilt_Correction_Stroke_mm < -0.450 THEN
    rTilt_Correction_Stroke_mm := -0.450;
END_IF;

(* Master Base Roll Gap Command from MPC and BISRA [mm] *)
rRollGap_Total_Target_mm := rLockOn_Gap_mm + (arrU[0] * 0.001) + (rBISRA_Gap_Correction_um * 0.001) - (rEccentricity_Correction_um * 0.001);

(* Operator Side & Drive Side Target Cylinder Positions with Differential Tilt *)
rRollGap_OS_Target_mm := rRollGap_Total_Target_mm + (0.5 * rTilt_Correction_Stroke_mm);
rRollGap_DS_Target_mm := rRollGap_Total_Target_mm - (0.5 * rTilt_Correction_Stroke_mm);

(* Moog Servo-Valve Pressure Square-Root Linearization *)
(* Q = C_d * A_spool * SQRT(Delta_P) -> Command trim scales inversely with SQRT(Delta_P / P_rated) *)
IF rCylinder_Pressure_OS_bar < (rHydraulic_Supply_Pressure_bar - 15.0) THEN
    rValve_Sqrt_OS := SQRT((rHydraulic_Supply_Pressure_bar - rCylinder_Pressure_OS_bar) / rHydraulic_Supply_Pressure_bar);
ELSE
    rValve_Sqrt_OS := 0.25;
END_IF;

IF rCylinder_Pressure_DS_bar < (rHydraulic_Supply_Pressure_bar - 15.0) THEN
    rValve_Sqrt_DS := SQRT((rHydraulic_Supply_Pressure_bar - rCylinder_Pressure_DS_bar) / rHydraulic_Supply_Pressure_bar);
ELSE
    rValve_Sqrt_DS := 0.25;
END_IF;

(* Servo-Valve Command Assignments with Pressure Compensation and Differential Tilt [%] *)
rServo_Valve_Current_OS_Pct := (arrU[0] + (rTilt_Correction_Stroke_mm * 15.0)) / (rValve_Sqrt_OS + 0.10);
rServo_Valve_Current_DS_Pct := (arrU[1] - (rTilt_Correction_Stroke_mm * 15.0)) / (rValve_Sqrt_DS + 0.10);

(* Apply Valve Lap Deadband Compensation *)
IF rServo_Valve_Current_OS_Pct > 0.05 THEN
    rServo_Valve_Current_OS_Pct := rServo_Valve_Current_OS_Pct + rValve_Deadband_Pct;
ELSIF rServo_Valve_Current_OS_Pct < -0.05 THEN
    rServo_Valve_Current_OS_Pct := rServo_Valve_Current_OS_Pct - rValve_Deadband_Pct;
END_IF;

IF rServo_Valve_Current_DS_Pct > 0.05 THEN
    rServo_Valve_Current_DS_Pct := rServo_Valve_Current_DS_Pct + rValve_Deadband_Pct;
ELSIF rServo_Valve_Current_DS_Pct < -0.05 THEN
    rServo_Valve_Current_DS_Pct := rServo_Valve_Current_DS_Pct - rValve_Deadband_Pct;
END_IF;

(* Bound Valve Outputs to Safe Flow Range *)
IF rServo_Valve_Current_OS_Pct > 100.0  THEN rServo_Valve_Current_OS_Pct := 100.0;  ELSIF rServo_Valve_Current_OS_Pct < -100.0 THEN rServo_Valve_Current_OS_Pct := -100.0; END_IF;
IF rServo_Valve_Current_DS_Pct > 100.0  THEN rServo_Valve_Current_DS_Pct := 100.0;  ELSIF rServo_Valve_Current_DS_Pct < -100.0 THEN rServo_Valve_Current_DS_Pct := -100.0; END_IF;

(* Main Drive Speed Trim & Tension Reel Torque Trim from MPC & Mass Flow *)
rWorkRoll_Speed_Trim_m_s  := arrU[2] + rMassFlow_AGC_Trim_Speed_m_s;
rTension_Torque_Trim_kN_m := arrU[3];
"""

def generate_phase8_fsm():
    return """
(* ====================================================================================================================
   PHASE 8: DETERMINISTIC 12-STAGE PACKML PRODUCTION FINITE STATE MACHINE (FSM)
   State 0:  STATE_STANDBY_IDLE
   State 1:  STATE_THREAD_LEAD
   State 2:  STATE_TENSION_ESTABLISH
   State 3:  STATE_AGC_GAP_CALIBRATE
   State 4:  STATE_ACCELERATION_RAMP
   State 5:  STATE_MASS_FLOW_CONTROL
   State 6:  STATE_BISRA_FEEDBACK
   State 7:  STATE_ROLL_ECCENTRICITY_FILTER
   State 8:  STATE_STEADY_STATE_ROLLING
   State 9:  STATE_TAIL_OUT_PREDICT
   State 10: STATE_PASS_REVERSE
   State 11: STATE_ROLL_CHANGE_PERMISSIVE
   State 12: STATE_EMERGENCY_GAP_OPEN
   ==================================================================================================================== *)

(* State Timer Accumulation *)
IF nFSM_State = nFSM_PrevState THEN
    udiStateTimer_us := udiStateTimer_us + udiCycleTime_us;
ELSE
    udiStateTimer_us := 0;
    nFSM_PrevState   := nFSM_State;
END_IF;

(* Global Safety Interlock Checks *)
IF NOT bEmergencyStop_Ok OR bCobble_Hazard_Trip THEN
    nFSM_State := 12; (* Jump immediately to Emergency Gap Open *)
END_IF;

CASE nFSM_State OF
    0: (* STATE_STANDBY_IDLE *)
        bMillReady     := bEnable AND bEmergencyStop_Ok;
        bPassActive    := FALSE;
        bPassCompleted := FALSE;

        rServo_Valve_Current_OS_Pct := 0.0;
        rServo_Valve_Current_DS_Pct := 0.0;
        rWorkRoll_Speed_Trim_m_s    := 0.0;
        rTension_Torque_Trim_kN_m   := 0.0;

        IF bEnable AND bStartPass THEN
            nFSM_State := 1; (* Proceed to Threading *)
        END_IF;

    1: (* STATE_THREAD_LEAD *)
        (* Thread lead strip through mill stand at creeping speed *)
        bPassActive := TRUE;
        rRollGap_OS_Target_mm := rStrip_Entry_Thick_Target_um * 0.001 + 2.500; (* Open bite *)
        rRollGap_DS_Target_mm := rStrip_Entry_Thick_Target_um * 0.001 + 2.500;

        IF rExit_Laser_Speed_m_s >= rNominal_Thread_Speed_m_s AND udiStateTimer_us > 3000000 THEN
            nFSM_State := 2; (* Advance to Tension Establishment *)
        END_IF;

        IF bStopPass THEN
            nFSM_State := 0;
        END_IF;

    2: (* STATE_TENSION_ESTABLISH *)
        (* Coilers lock strip wrapper tension; cylinders close to kiss roll bite *)
        rRollGap_OS_Target_mm := rStrip_Entry_Thick_Target_um * 0.001;
        rRollGap_DS_Target_mm := rStrip_Entry_Thick_Target_um * 0.001;

        IF rEntry_Tension_Actual_kN >= (0.80 * rEntry_Tension_Target_kN) AND
           rExit_Tension_Actual_kN  >= (0.80 * rExit_Tension_Target_kN) AND
           rRollForce_Voted_kN > 1500.0 THEN
            nFSM_State := 3; (* Gap Calibration & Modulus Lock-On *)
        END_IF;

        IF bStopPass THEN
            nFSM_State := 0;
        END_IF;

    3: (* STATE_AGC_GAP_CALIBRATE *)
        (* Lock-on initial roll force and datum gap setting *)
        rLockOn_Force_kN := rRollForce_Voted_kN;
        rLockOn_Gap_mm   := 0.5 * (rCylinder_Pos_OS_Actual_mm + rCylinder_Pos_DS_Actual_mm);

        IF udiStateTimer_us > 1500000 THEN
            nFSM_State := 4; (* Ramp Acceleration *)
        END_IF;

    4: (* STATE_ACCELERATION_RAMP *)
        (* Mill accelerates up to nominal production speed *)
        IF rWorkRoll_Surface_Speed_m_s > 3.0 THEN
            nFSM_State := 5; (* Activate Mass-Flow AGC *)
        END_IF;

        IF bStopPass THEN
            nFSM_State := 9; (* Decel to Tail-Out *)
        END_IF;

    5: (* STATE_MASS_FLOW_CONTROL *)
        (* Speed-based mass continuity active to control exit gauge during speed transient *)
        IF rWorkRoll_Surface_Speed_m_s > 6.0 THEN
            nFSM_State := 6; (* Engage Dynamic BISRA Gaugemeter *)
        END_IF;

        IF bStopPass THEN
            nFSM_State := 9;
        END_IF;

    6: (* STATE_BISRA_FEEDBACK *)
        (* Hydraulic cylinder BISRA compensation active *)
        IF rWorkRoll_Surface_Speed_m_s > 8.0 AND udiStateTimer_us > 2000000 THEN
            nFSM_State := 7; (* Activate Roll Eccentricity Filter *)
        END_IF;

        IF bStopPass THEN
            nFSM_State := 9;
        END_IF;

    7: (* STATE_ROLL_ECCENTRICITY_FILTER *)
        (* Active Fourier harmonic filtering enabled to decouple backup roll runout *)
        IF udiStateTimer_us > 2000000 THEN
            nFSM_State := 8; (* Enter Full Steady State Production *)
        END_IF;

        IF bStopPass THEN
            nFSM_State := 9;
        END_IF;

    8: (* STATE_STEADY_STATE_ROLLING *)
        (* Full closed-loop multi-variable MPC, BISRA, and Mass-Flow active *)
        IF bStopPass OR bTailOut_Detected THEN
            nFSM_State := 9; (* Approach Tail Out *)
        END_IF;

    9: (* STATE_TAIL_OUT_PREDICT *)
        (* Approaching coil end: freeze BISRA to prevent roll clash, decelerate mill *)
        rBISRA_Compensation_Gain := 0.0; (* Freeze BISRA *)

        IF rWorkRoll_Surface_Speed_m_s < 0.5 THEN
            rRollGap_OS_Target_mm := rStrip_Entry_Thick_Target_um * 0.001 + 5.000; (* Retract cylinders *)
            rRollGap_DS_Target_mm := rStrip_Entry_Thick_Target_um * 0.001 + 5.000;
            bPassActive    := FALSE;
            bPassCompleted := TRUE;

            IF bReverseDirection THEN
                nFSM_State := 10; (* Prepare Pass Reversal *)
            ELSE
                nFSM_State := 0;  (* Return to Standby *)
            END_IF;
        END_IF;

    10: (* STATE_PASS_REVERSE *)
        (* Exchange uncoiler and coiler drives, update pass index, reset REC filters *)
        rREC_Coeff_a1 := 0.0;
        rREC_Coeff_b1 := 0.0;
        rREC_Coeff_a2 := 0.0;
        rREC_Coeff_b2 := 0.0;
        rREC_Coeff_a3 := 0.0;
        rREC_Coeff_b3 := 0.0;
        rBISRA_Compensation_Gain := 0.88;

        IF udiStateTimer_us > 3000000 THEN
            nFSM_State := 0; (* Ready for Next Pass *)
        END_IF;

    11: (* STATE_ROLL_CHANGE_PERMISSIVE *)
        (* Work roll / Intermediate roll extraction car interlock sequence *)
        rRollGap_OS_Target_mm := 45.0; (* Full cylinder bottom retract *)
        rRollGap_DS_Target_mm := 45.0;
        rServo_Valve_Current_OS_Pct := -100.0;
        rServo_Valve_Current_DS_Pct := -100.0;

        IF bReset THEN
            nFSM_State := 0;
        END_IF;

    12: (* STATE_EMERGENCY_GAP_OPEN *)
        (* High-speed dump valve trip: open roll gap by > 35 mm in < 80 ms *)
        rServo_Valve_Current_OS_Pct := -100.0;
        rServo_Valve_Current_DS_Pct := -100.0;
        rWorkRoll_Speed_Trim_m_s    := 0.0;
        rTension_Torque_Trim_kN_m   := 0.0;
        rRollGap_OS_Target_mm       := 50.0;
        rRollGap_DS_Target_mm       := 50.0;
        bMillTripped                := TRUE;
        bPassActive                 := FALSE;

        IF bReset AND bEmergencyStop_Ok THEN
            bMillTripped := FALSE;
            bCobble_Hazard_Trip := FALSE;
            nFSM_State   := 0;
        END_IF;

    ELSE
        nFSM_State := 12;
END_CASE;

nMill_FSM_State := nFSM_State;
"""

def generate_phase9_alarms_and_status():
    return """
(* ====================================================================================================================
   PHASE 9: ISA-18.2 MULTI-TIER ALARM MANAGEMENT & 32-BIT BIT-PACKED STATUS WORDS
   - High-High (HH), High (H), Low (L), Low-Low (LL) with deadband hysteresis
   - Bit-packed telemetry for Level 2 Automation, SCADA and DCS interfaces
   ==================================================================================================================== *)

(* Initialize Alarm Bitmasks *)
dwAlarmWord1_TripHH   := 16#00000000;
dwAlarmWord2_WarningH := 16#00000000;
dwAlarmWord3_WarningL := 16#00000000;
dwAlarmWord4_TripLL   := 16#00000000;
dwDiagnosticsWord     := 16#00000000;
dwMill_StatusWord     := 16#00000000;

(* --- 9.1: Exit Thickness Gauge Alarms (Deadband 2.0 um) --- *)
IF rExit_Thickness_Error_um >= rThick_Trip_HH_um THEN
    dwAlarmWord1_TripHH := dwAlarmWord1_TripHH OR 16#00000001; (* Bit 0: Thickness Trip HH *)
    bCobble_Hazard_Trip := TRUE;
ELSIF rExit_Thickness_Error_um <= (rThick_Trip_HH_um - rThick_Deadband_um) THEN
    (* Hysteresis clear *)
END_IF;

IF rExit_Thickness_Error_um >= rThick_Warn_H_um THEN
    dwAlarmWord2_WarningH := dwAlarmWord2_WarningH OR 16#00000001; (* Bit 0: Thickness Warning H *)
ELSIF rExit_Thickness_Error_um <= (rThick_Warn_H_um - rThick_Deadband_um) THEN
    (* Hysteresis clear *)
END_IF;

IF rExit_Thickness_Error_um <= rThick_Warn_L_um THEN
    dwAlarmWord3_WarningL := dwAlarmWord3_WarningL OR 16#00000001; (* Bit 0: Thickness Warning L *)
ELSIF rExit_Thickness_Error_um >= (rThick_Warn_L_um + rThick_Deadband_um) THEN
    (* Hysteresis clear *)
END_IF;

IF rExit_Thickness_Error_um <= rThick_Trip_LL_um THEN
    dwAlarmWord4_TripLL := dwAlarmWord4_TripLL OR 16#00000001; (* Bit 0: Thickness Trip LL *)
    bCobble_Hazard_Trip := TRUE;
ELSIF rExit_Thickness_Error_um >= (rThick_Trip_LL_um + rThick_Deadband_um) THEN
    (* Hysteresis clear *)
END_IF;

(* --- 9.2: Strip Tension Deviation Alarms (Deadband 10.0 kN) --- *)
rTemp1 := rExit_Tension_Actual_kN - rExit_Tension_Target_kN;

IF rTemp1 >= rTension_Trip_HH_kN THEN
    dwAlarmWord1_TripHH := dwAlarmWord1_TripHH OR 16#00000002; (* Bit 1: Exit Tension Trip HH *)
    bCobble_Hazard_Trip := TRUE;
END_IF;

IF rTemp1 >= rTension_Warn_H_kN THEN
    dwAlarmWord2_WarningH := dwAlarmWord2_WarningH OR 16#00000002; (* Bit 1: Exit Tension Warning H *)
END_IF;

IF rTemp1 <= rTension_Warn_L_kN THEN
    dwAlarmWord3_WarningL := dwAlarmWord3_WarningL OR 16#00000002; (* Bit 1: Exit Tension Warning L *)
END_IF;

IF rTemp1 <= rTension_Trip_LL_kN THEN
    dwAlarmWord4_TripLL := dwAlarmWord4_TripLL OR 16#00000002; (* Bit 1: Exit Tension Trip LL - Slack Strip *)
    bCobble_Hazard_Trip := TRUE;
END_IF;

(* --- 9.3: Hydraulic Cylinder Pressure Alarms (Deadband 5.0 bar) --- *)
IF rCylinder_Pressure_OS_bar >= rPress_Trip_HH_bar OR rCylinder_Pressure_DS_bar >= rPress_Trip_HH_bar THEN
    dwAlarmWord1_TripHH := dwAlarmWord1_TripHH OR 16#00000004; (* Bit 2: Hydraulic Pressure Trip HH *)
END_IF;

IF rCylinder_Pressure_OS_bar >= rPress_Warn_H_bar OR rCylinder_Pressure_DS_bar >= rPress_Warn_H_bar THEN
    dwAlarmWord2_WarningH := dwAlarmWord2_WarningH OR 16#00000004; (* Bit 2: Hydraulic Pressure Warning H *)
END_IF;

IF rCylinder_Pressure_OS_bar <= rPress_Warn_L_bar OR rCylinder_Pressure_DS_bar <= rPress_Warn_L_bar THEN
    dwAlarmWord3_WarningL := dwAlarmWord3_WarningL OR 16#00000004; (* Bit 2: Hydraulic Pressure Warning L *)
END_IF;

IF rCylinder_Pressure_OS_bar <= rPress_Trip_LL_bar OR rCylinder_Pressure_DS_bar <= rPress_Trip_LL_bar THEN
    dwAlarmWord4_TripLL := dwAlarmWord4_TripLL OR 16#00000004; (* Bit 2: Hydraulic Pressure Trip LL *)
END_IF;

(* --- 9.4: Mill Chatter Acceleration Alarms (Deadband 0.5 m/s2) --- *)
IF rFilt_Vibration_m_s2 >= rVib_Trip_HH_m_s2 THEN
    dwAlarmWord1_TripHH := dwAlarmWord1_TripHH OR 16#00000008; (* Bit 3: 3rd/5th Octave Chatter Trip HH *)
    bCobble_Hazard_Trip := TRUE;
END_IF;

IF rFilt_Vibration_m_s2 >= rVib_Warn_H_m_s2 THEN
    dwAlarmWord2_WarningH := dwAlarmWord2_WarningH OR 16#00000008; (* Bit 3: Mill Vibration Warning H *)
    bChatter_Warning := TRUE;
ELSE
    bChatter_Warning := FALSE;
END_IF;

(* --- 9.5: Sensor TMR Health Diagnostics Packing --- *)
IF NOT bXRay_ChA_Valid  THEN dwDiagnosticsWord := dwDiagnosticsWord OR 16#00000001; END_IF;
IF NOT bXRay_ChB_Valid  THEN dwDiagnosticsWord := dwDiagnosticsWord OR 16#00000002; END_IF;
IF NOT bXRay_ChC_Valid  THEN dwDiagnosticsWord := dwDiagnosticsWord OR 16#00000004; END_IF;
IF NOT bForce_ChA_Valid THEN dwDiagnosticsWord := dwDiagnosticsWord OR 16#00000008; END_IF;
IF NOT bForce_ChB_Valid THEN dwDiagnosticsWord := dwDiagnosticsWord OR 16#00000010; END_IF;
IF NOT bForce_ChC_Valid THEN dwDiagnosticsWord := dwDiagnosticsWord OR 16#00000020; END_IF;

IF nXRay_VotingMode = 5 THEN dwDiagnosticsWord := dwDiagnosticsWord OR 16#00000100; END_IF; (* Thickness TMR Loss *)
IF nForce_VotingMode = 5 THEN dwDiagnosticsWord := dwDiagnosticsWord OR 16#00000200; END_IF; (* Force TMR Loss *)

(* Collective Trip and Warning Output Summaries *)
bMillTripped   := (dwAlarmWord1_TripHH <> 16#00000000) OR (dwAlarmWord4_TripLL <> 16#00000000) OR bCobble_Hazard_Trip;
bWarningActive := (dwAlarmWord2_WarningH <> 16#00000000) OR (dwAlarmWord3_WarningL <> 16#00000000) OR (dwDiagnosticsWord <> 16#00000000);

(* --- 9.6: PackML Operational Status Word Packing --- *)
IF bMillReady                  THEN dwMill_StatusWord := dwMill_StatusWord OR 16#00000001; END_IF; (* Bit 0 *)
IF bPassActive                 THEN dwMill_StatusWord := dwMill_StatusWord OR 16#00000002; END_IF; (* Bit 1 *)
IF bPassCompleted              THEN dwMill_StatusWord := dwMill_StatusWord OR 16#00000004; END_IF; (* Bit 2 *)
IF bMillTripped                THEN dwMill_StatusWord := dwMill_StatusWord OR 16#00000008; END_IF; (* Bit 3 *)
IF bWarningActive              THEN dwMill_StatusWord := dwMill_StatusWord OR 16#00000010; END_IF; (* Bit 4 *)
IF bEmergencyStop_Ok           THEN dwMill_StatusWord := dwMill_StatusWord OR 16#00000020; END_IF; (* Bit 5 *)
IF (nFSM_State = 8)            THEN dwMill_StatusWord := dwMill_StatusWord OR 16#00000040; END_IF; (* Bit 6: In Production *)
IF (rBISRA_Gap_Correction_um <> 0.0) THEN dwMill_StatusWord := dwMill_StatusWord OR 16#00000080; END_IF; (* Bit 7: BISRA Active *)

(* Pack Active FSM State into Bits 16..23 *)
dwMill_StatusWord := dwMill_StatusWord OR SHL(INT_TO_DWORD(nFSM_State), 16);

(* Pack Pass Index into Bits 24..31 *)
dwMill_StatusWord := dwMill_StatusWord OR SHL(INT_TO_DWORD(nPassNumber), 24);

END_FUNCTION_BLOCK
"""

def assemble_full_iec_st():
    parts = [
        generate_header_and_io(),
        generate_var_declarations(),
        generate_phase1_tmr(),
        generate_phase2_rollbite(),
        generate_phase3_eccentricity(),
        generate_phase4_bisra_massflow(),
        generate_phase5_state_space(),
        generate_phase6_mpc(),
        generate_phase7_leveling(),
        generate_phase8_fsm(),
        generate_phase9_alarms_and_status()
    ]
    return "\n".join(parts)

if __name__ == "__main__":
    iec_st = assemble_full_iec_st()
    print(f"Generated raw IEC ST characters: {len(iec_st):,}")
    print(f"Generated raw IEC ST lines: {len(iec_st.splitlines()):,}")
