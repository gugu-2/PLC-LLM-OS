# scratch/build_battery_pack_dataset.py
import os
import json
import uuid
import re

def build_iec_code():
    code_blocks = []

    # -------------------------------------------------------------------------
    # 1. HEADER & VAR BLOCKS
    # -------------------------------------------------------------------------
    header_block = """FUNCTION_BLOCK FB_Automotive_EV_BatteryPack_LaserWeldingDispense
(*
 ====================================================================================================================
  CYBER-PHYSICAL AUTOMATION ARCHITECTURE: AUTOMOTIVE & COMMERCIAL VEHICLE MANUFACTURING (EV GIGAFACTORY)
  SYSTEM:        AUTOMATED CELL-TO-PACK (CTP) THERMAL ADHESIVE DISPENSING & 1070nm FIBER LASER BUSBAR WOBBLE WELDING CELL
  IEC STANDARD:  IEC 61131-3 3RD EDITION (ST) | PACKML ISA-TR88.00.02 | ISA-18.2 ALARM MANAGEMENT
  SAFETY CLASS:  EN ISO 13849-1 CATEGORY 4, PERFORMANCE LEVEL e (PL e) / IEC 61508 SIL 3
  AUTHOR:        LUMINA AI CYBER-PHYSICAL SYSTEMS SWARM - PRINCIPAL AUTOMATION FELLOW (75+ YRS CPS CHAIR)
 ====================================================================================================================

  1. PROCESS OVERVIEW & CELL-TO-PACK (CTP) ARCHITECTURE:
     In third-generation electric vehicle (EV) battery architectures, structural module-less integration (Cell-to-Pack,
     CTP) directly bonds prismatic or blade lithium-ion battery cells into an aluminum chassis tray utilizing a dual-part
     polyurethane/epoxy structural thermal interface material (TIM). This design eliminates intermediate battery module
     housings, maximizing volumetric energy density (Wh/L) while requiring sub-millimeter volumetric adhesive deposition
     accuracy and high-integrity metallurgical interconnects.
     Following cell stack insertion and controlled servo-mechanical compaction, adjacent cell terminals (anode copper,
     cathode aluminum) are metallurgically joined to laminated nickel-plated copper/aluminum busbar bridges using a
     high-brightness 1070 nm continuous-wave (CW) multimode fiber laser equipped with a high-speed galvanometric wobble head.

  2. THERMAL ADHESIVE DISPENSING DYNAMICS:
     - The structural TIM consists of a highly viscous (200,000 to 600,000 mPa*s), abrasive, aluminum-trihydrate (ATH)
       filled polyurethane two-component (2K) adhesive.
     - Fluid transport dynamics exhibit non-Newtonian pseudoplastic shear-thinning rheology governed by the Ostwald-de
       Waele power law: tau = K * (gamma_dot)^n, where n approx 0.35 to 0.45.
     - Dynamic nozzle backpressure P_nozzle [bar] is a function of volumetric displacement Q [mg/s], fluid temperature
       T_manifold [deg C] through an Arrhenius relationship eta(T) = eta_0 * exp(E_a / (R*T)), and fluid compressibility
       in high-pressure delivery hoses:
           tau_p * d(P_nozzle)/dt + P_nozzle = K_p * Q_cmd - K_temp * (T_manifold - T_ref)
     - Dispensing bead geometry (cross-sectional area A_bead = Width * Height) is directly coupled to 6-axis robot Tool
       Center Point (TCP) path velocity v_tcp(t) = sqrt(vx^2 + vy^2 + vz^2) [mm/s]:
           A_bead(t) = Q_dispense(t) / (rho_adhesive * v_tcp(t))

  3. 1070nm FIBER LASER WOBBLE WELDING PHYSICS & KEYHOLE CONVECTION:
     - Laser Source: 6,000 W (6 kW) CW 1070 nm ytterbium-doped fiber laser focused to a spot diameter d_0 = 120 um.
     - Deep penetration welding operates in the keyhole vapor capillary regime. Intense optical absorption creates a
       recoil pressure p_recoil = 0.54 * p_0 * exp(Delta_H_v * (1 - T_b/T) / (R * T)) that balances surface tension
       sigma_st and hydrostatic pressure, maintaining an open vapor depression cavity.
     - Dissimilar metal joining (e.g. Copper Cu-ETP to Aluminum Al-6061) introduces hazardous intermetallic compounds
       (e.g., CuAl2, Cu9Al4) which induce extreme weld brittleness and high electrical contact resistance if melt pool
       temperatures exceed metallurgical thresholds or if dilution ratios are uncontrolled.
     - Galvo Wobble Optics: Circular and figure-8 high-frequency oscillation (200 - 800 Hz, 0.5 - 2.5 mm amplitude)
       suppresses keyhole collapse, stirs the molten pool via Marangoni thermocapillary convection, enhances degassing,
       and bridges busbar-to-terminal joint gaps up to 150 um.
     - Thermal Radiation Pyrometry: Melt pool radiation temperature is measured coaxially and off-axis via three
       high-speed infrared pyrometers (ChA, ChB, ChC) operating at 10 kHz with 2oo3 voting and 500 ms discrepancy arbitration.

  4. 4x4 DISCRETE STATE-SPACE FORMULATION:
     System discrete state-space model at sample time T_s = 1.0 ms:
         x[k+1] = Matrix_A * x[k] + Matrix_B * u[k]
         y[k]   = Matrix_C * x[k] + Matrix_D * u[k]
     State vector x = [x1, x2, x3, x4]^T:
         x1 : Dispensed bead cross-sectional area tracking error [mm2]
         x2 : Dynamic nozzle backpressure deviation [bar]
         x3 : Laser weld penetration depth dynamic estimate [um]
         x4 : Busbar linear heat input energy density deviation [J/mm]
     Control vector u = [u1, u2, u3, u4]^T:
         u1 : Dispensing metering gear pump servo motor velocity command [rpm]
         u2 : Robot TCP feed velocity scaling factor [%]
         u3 : 1070nm fiber laser emission optical power command [W]
         u4 : Galvo wobble oscillation frequency command [Hz]
     Output vector y = [y1, y2, y3, y4]^T:
         y1 : Estimated adhesive bead conformality index [%]
         y2 : Measured nozzle exit pressure [bar]
         y3 : Arbitrated weld pool peak temperature [deg C]
         y4 : Weld penetration depth estimate [um]

  5. MODEL PREDICTIVE CONTROL (MPC) RECURSIVE QUADRATIC OPTIMIZATION:
     - Receding horizon control over prediction horizon N_HORIZON = 10 and control horizon N_c = 3.
     - Quadratic cost objective:
           J = SUM_{i=1..N_HORIZON} (x_{k+i} - x_ref)^T * Matrix_Q * (x_{k+i} - x_ref)
             + SUM_{j=0..N_c-1} Delta_u_{k+j}^T * Matrix_R * Delta_u_{k+j}
             + (x_{k+N_HORIZON} - x_ref)^T * Matrix_P * (x_{k+N_HORIZON} - x_ref)
     - Optimization via Projected Gradient Descent (PGD) with physical actuator slew-rate and saturation constraints.

  6. SENSOR ARCHITECTURE & REDUNDANCY:
     - 2oo3 Triple Modular Redundancy (TMR) pyrometer voting on melt pool temperature with 500 ms discrepancy timer.
     - Graceful degradation: 2oo3 Triplex -> 1oo2 Duplex -> 1oo1 Simplex -> Failsafe Interlock.
     - Savitzky-Golay 5-point polynomial filter for noise reduction and acceleration/jerk estimation.

  7. ALARM & DIAGNOSTIC FRAMEWORK:
     - ISA-18.2 four-tier alarm management: High-High (HH), High (H), Low (L), Low-Low (LL).
     - Deadband hysteresis: 2.5 bar for fluidic pressure, 5.0 deg C for pyrometry, 1.0 l/min for shielding gas.
     - 32-bit bit-packed alarm words and PackML machine state telemetry.
*)
VAR_INPUT
    (* Master Execution & Safety Interlocks *)
    bEnable                             : BOOL;     (* System execution master enable command *)
    bReset                              : BOOL;     (* Master fault reset acknowledge signal *)
    bEmergencyStop_Ok                   : BOOL;     (* Monitored dual-channel E-stop safety circuit ok *)
    bStartCycle                         : BOOL;     (* PackML start production cycle command *)
    bAbortCycle                         : BOOL;     (* PackML abort production cycle command *)
    bHoldCycle                          : BOOL;     (* PackML hold production cycle command *)
    bUnholdCycle                        : BOOL;     (* PackML resume from hold command *)
    bPurgeManualCmd                     : BOOL;     (* Manual adhesive mixer purge push-button *)

    (* 6-Axis Robot Kinematic Feedback & Tool Center Point (TCP) Telemetry *)
    rRobot_TCP_Velocity_X_mm_s          : REAL;     (* [mm/s] Robot TCP translational velocity in X axis *)
    rRobot_TCP_Velocity_Y_mm_s          : REAL;     (* [mm/s] Robot TCP translational velocity in Y axis *)
    rRobot_TCP_Velocity_Z_mm_s          : REAL;     (* [mm/s] Robot TCP translational velocity in Z axis *)
    rRobot_TCP_TargetFeed_mm_s          : REAL;     (* [mm/s] Programmed robot trajectory nominal path velocity *)
    rRobot_TCP_ActualFeed_mm_s          : REAL;     (* [mm/s] Real-time interpolated robot TCP path velocity *)

    (* Laser Melt Pool Pyrometer 2oo3 TMR Sensor Inputs *)
    rPyrometer_Temp_ChA_degC            : REAL;     (* [deg C] Coaxial infrared melt pool pyrometer Channel A *)
    rPyrometer_Temp_ChB_degC            : REAL;     (* [deg C] Coaxial infrared melt pool pyrometer Channel B *)
    rPyrometer_Temp_ChC_degC            : REAL;     (* [deg C] Off-axis redundant infrared pyrometer Channel C *)

    (* Structural Adhesive Fluidics & Thermal Sensors *)
    rAdhesive_Dosing_Pressure_bar       : REAL;     (* [bar] Dynamic nozzle fluid backpressure transducer *)
    rAdhesive_Manifold_Temp_degC        : REAL;     (* [deg C] Polyurethane Part A/B mixing manifold temperature *)
    rBattery_Tray_Surface_Temp_degC     : REAL;     (* [deg C] Aluminum cooling plate surface infrared temperature *)

    (* Laser Optical & Shielding Gas Sensors *)
    rShielding_Gas_Flow_l_min           : REAL;     (* [l/min] Argon 5.0 shielding gas mass flow rate *)
    rShielding_Gas_Pressure_bar         : REAL;     (* [bar] Shielding gas line supply pressure *)
    rLaser_BackReflection_Power_W       : REAL;     (* [W] Reflected optical power detected by laser head photodiode *)
    rLaser_Optic_CoverSlide_Temp_degC   : REAL;     (* [deg C] Galvo protective quartz cover slide temperature *)
    rWeld_Joint_Gap_um                  : REAL;     (* [um] High-speed seam tracking joint gap measurement *)
    rWeld_Joint_Offset_Y_um             : REAL;     (* [um] Lateral seam tracking misalignment offset *)

    (* Cell-to-Pack Assembly & Setpoint Parameters *)
    rCell_Press_Force_Actual_kN         : REAL;     (* [kN] Servo compaction press measured compression force *)
    rAdhesive_Bead_Width_Target_mm      : REAL;     (* [mm] Target structural adhesive bead width *)
    rAdhesive_Bead_Height_Target_mm     : REAL;     (* [mm] Target structural adhesive bead height *)
    udiCycleTime_us                     : UDINT;    (* [us] Deterministic PLC execution task cycle time *)
END_VAR

VAR_OUTPUT
    (* Cell Operational Status & PackML States *)
    bSystemReady                        : BOOL;     (* Machine cell energized, calibrated, and ready *)
    bCycleActive                        : BOOL;     (* Automated assembly & welding cycle active *)
    bCycleDone                          : BOOL;     (* Assembly cycle successfully completed *)
    bErrorActive                        : BOOL;     (* Master collective fault trip active *)
    bWarningActive                      : BOOL;     (* Master collective warning advisory active *)
    nPackML_CurrentState                : INT;      (* PackML TR88.00.02 operational state enumeration (0..12) *)

    (* Adhesive Dispensing Actuation Commands *)
    rDispense_Pump_RPM_Cmd              : REAL;     (* [rpm] Analog servo speed setpoint to gear metering pump *)
    rDispense_Valve_Open_Pct            : REAL;     (* [%] High-speed pneumatic dispensing needle valve command *)
    rDispense_Mass_Flow_mg_s            : REAL;     (* [mg/s] Dynamic instantaneous adhesive mass flow rate *)

    (* Fiber Laser & Galvo Wobble Actuation Commands *)
    rLaser_Power_Setpoint_W             : REAL;     (* [W] 1070nm continuous wave fiber laser power command *)
    rLaser_Wobble_Freq_Cmd_Hz           : REAL;     (* [Hz] Galvanometer wobble oscillation frequency command *)
    rLaser_Wobble_Amplitude_um          : REAL;     (* [um] Galvanometer wobble peak-to-peak amplitude *)
    bLaser_Emission_Enable              : BOOL;     (* Hardware-interlocked laser emission gate trigger *)
    bLaser_Shutter_Open_Cmd             : BOOL;     (* Motorized safety optical shutter open command *)
    bShielding_Gas_Solenoid_Cmd         : BOOL;     (* Argon shielding gas purge solenoid valve command *)

    (* Servo Mechanical & Cyber-Physical Estimates *)
    rServo_Press_Target_Force_kN        : REAL;     (* [kN] Servo press force command during cell insertion *)
    rMeltPool_Voted_Temp_degC           : REAL;     (* [deg C] 2oo3 TMR arbitrated melt pool temperature *)
    rEstimated_Bead_Area_mm2            : REAL;     (* [mm2] Discrete state-space estimated bead cross section *)
    rEstimated_Weld_Depth_um            : REAL;     (* [um] Discrete state-space estimated weld penetration depth *)
    rEnergy_Density_J_mm                : REAL;     (* [J/mm] Real-time calculated linear weld heat input *)

    (* ISA-18.2 Diagnostic & Alarm Status Telemetry *)
    dwPackML_StatusWord                 : DWORD;    (* 32-bit PackML machine status bitmask *)
    dwAlarmWord1_TripHH                 : DWORD;    (* 32-bit ISA-18.2 High-High critical trip bitmask *)
    dwAlarmWord2_WarningH               : DWORD;    (* 32-bit ISA-18.2 High warning bitmask *)
    dwAlarmWord3_WarningL               : DWORD;    (* 32-bit ISA-18.2 Low warning bitmask *)
    dwAlarmWord4_TripLL                 : DWORD;    (* 32-bit ISA-18.2 Low-Low critical trip bitmask *)
    dwDiagnosticsWord                   : DWORD;    (* 32-bit subsystem diagnostic and degradation status word *)
END_VAR

VAR
    (* Internal One-Time Initialization Flag *)
    bInitialized                        : BOOL := FALSE;

    (* MPC Horizon Parameters *)
    N_HORIZON                           : INT := 10; (* MPC prediction horizon steps *)

    (* 4x4 Discrete State-Space System Matrices (Matrix_A, Matrix_B, Matrix_C, Matrix_D) *)
    Matrix_A                            : ARRAY[0..3, 0..3] OF REAL; (* State transition matrix A (4x4) *)
    Matrix_B                            : ARRAY[0..3, 0..3] OF REAL; (* Control input matrix B (4x4) *)
    Matrix_C                            : ARRAY[0..3, 0..3] OF REAL; (* Output observation matrix C (4x4) *)
    Matrix_D                            : ARRAY[0..3, 0..3] OF REAL; (* Direct feedthrough matrix D (4x4) *)

    (* State, Control, and Output Dynamic Vectors *)
    arrX                                : ARRAY[0..3] OF REAL;       (* Current state vector x[k] *)
    arrX_Next                           : ARRAY[0..3] OF REAL;       (* Propagated next state vector x[k+1] *)
    arrU                                : ARRAY[0..3] OF REAL;       (* Current control vector u[k] *)
    arrU_Prev                           : ARRAY[0..3] OF REAL;       (* Previous control vector u[k-1] *)
    arrY                                : ARRAY[0..3] OF REAL;       (* Output observation vector y[k] *)
    arrX_Ref                            : ARRAY[0..3] OF REAL;       (* Reference target state vector x_ref *)

    (* Model Predictive Control (MPC) Cost & Horizon Arrays *)
    Matrix_Q                            : ARRAY[0..3, 0..3] OF REAL; (* State tracking error penalty matrix Q (4x4) *)
    Matrix_R                            : ARRAY[0..3, 0..3] OF REAL; (* Control increment penalty matrix R (4x4) *)
    Matrix_P                            : ARRAY[0..3, 0..3] OF REAL; (* Terminal state penalty matrix P (4x4) *)
    arrX_Pred                           : ARRAY[0..10, 0..3] OF REAL;(* State prediction trajectory over N_HORIZON = 10 *)
    arrU_Seq                            : ARRAY[0..2, 0..3] OF REAL; (* Control sequence trajectory over N_c = 3 *)
    arrGrad_U                           : ARRAY[0..2, 0..3] OF REAL; (* Cost gradient with respect to control horizon *)
    arrDelta_U                          : ARRAY[0..2, 0..3] OF REAL; (* Control rate of change sequence *)
    arrU_Min                            : ARRAY[0..3] OF REAL;       (* Physical lower saturation limits *)
    arrU_Max                            : ARRAY[0..3] OF REAL;       (* Physical upper saturation limits *)
    arrDelta_U_Max                      : ARRAY[0..3] OF REAL;       (* Maximum slew rate per control step *)

    (* 2oo3 Triple Modular Redundancy (TMR) Pyrometer Variables *)
    bChA_Valid                          : BOOL := TRUE;  (* Pyrometer Channel A healthy status flag *)
    bChB_Valid                          : BOOL := TRUE;  (* Pyrometer Channel B healthy status flag *)
    bChC_Valid                          : BOOL := TRUE;  (* Pyrometer Channel C healthy status flag *)
    bFault_ChA                          : BOOL := FALSE; (* Pyrometer Channel A latched fault status *)
    bFault_ChB                          : BOOL := FALSE; (* Pyrometer Channel B latched fault status *)
    bFault_ChC                          : BOOL := FALSE; (* Pyrometer Channel C latched fault status *)
    rDiff_AB_degC                       : REAL;          (* Absolute temperature difference between ChA and ChB *)
    rDiff_BC_degC                       : REAL;          (* Absolute temperature difference between ChB and ChC *)
    rDiff_CA_degC                       : REAL;          (* Absolute temperature difference between ChC and ChA *)
    rTMR_Tolerance_degC                 : REAL := 75.0;  (* [deg C] Maximum allowable inter-channel discrepancy *)
    udiDiscrepancyTimer_AB_us           : UDINT := 0;    (* [us] Channel A-B discrepancy integration timer *)
    udiDiscrepancyTimer_BC_us           : UDINT := 0;    (* [us] Channel B-C discrepancy integration timer *)
    udiDiscrepancyTimer_CA_us           : UDINT := 0;    (* [us] Channel C-A discrepancy integration timer *)
    udiDiscrepancyLimit_us              : UDINT := 500000;(* [us] 500ms discrepancy trip threshold *)
    nVotingMode                         : INT := 0;      (* 0: 2oo3 Triplex, 1: 1oo2 AB, 2: 1oo2 BC, 3: 1oo2 CA, 4: 1oo1 Simplex, 5: Failed *)

    (* Savitzky-Golay 5-Point Polynomial Filter Buffers & Derivatives *)
    arrBuf_TCP_Vel                      : ARRAY[0..4] OF REAL; (* Circular buffer for robot TCP velocity [mm/s] *)
    arrBuf_Pressure                     : ARRAY[0..4] OF REAL; (* Circular buffer for dosing backpressure [bar] *)
    arrBuf_Pyrometer                    : ARRAY[0..4] OF REAL; (* Circular buffer for arbitrated pyrometer temp [deg C] *)
    nBuf_Idx                            : INT := 0;            (* Circular ring buffer write pointer index *)
    rFilt_TCP_Vel_mm_s                  : REAL;                (* Smoothed robot TCP path velocity [mm/s] *)
    rFilt_TCP_Accel_mm_s2               : REAL;                (* 1st derivative robot TCP acceleration [mm/s2] *)
    rFilt_Pressure_bar                  : REAL;                (* Smoothed dosing backpressure [bar] *)
    rFilt_Pressure_Rate_bar_s           : REAL;                (* 1st derivative dosing pressure rate of change [bar/s] *)
    rFilt_Pyrometer_degC                : REAL;                (* Smoothed pyrometer temperature [deg C] *)
    rFilt_Pyrometer_Rate_degC_s         : REAL;                (* 1st derivative pyrometer temperature rate [deg C/s] *)

    (* ISA-18.2 Alarm Trip Thresholds & Hysteresis Variables *)
    rPress_Trip_HH_bar                  : REAL := 180.0; (* [bar] Dosing pressure High-High trip threshold *)
    rPress_Warn_H_bar                   : REAL := 145.0; (* [bar] Dosing pressure High warning threshold *)
    rPress_Warn_L_bar                   : REAL := 45.0;  (* [bar] Dosing pressure Low warning threshold *)
    rPress_Trip_LL_bar                  : REAL := 20.0;  (* [bar] Dosing pressure Low-Low trip threshold *)
    rPress_Deadband_bar                 : REAL := 2.5;   (* [bar] Dosing pressure hysteresis deadband *)

    rPyro_Trip_HH_degC                  : REAL := 1650.0;(* [deg C] Melt pool pyrometer High-High trip threshold *)
    rPyro_Warn_H_degC                   : REAL := 1480.0;(* [deg C] Melt pool pyrometer High warning threshold *)
    rPyro_Warn_L_degC                   : REAL := 950.0; (* [deg C] Melt pool pyrometer Low warning threshold *)
    rPyro_Trip_LL_degC                  : REAL := 780.0; (* [deg C] Melt pool pyrometer Low-Low trip threshold *)
    rPyro_Deadband_degC                 : REAL := 5.0;   (* [deg C] Melt pool pyrometer hysteresis deadband *)

    rGasFlow_Trip_LL_l_min              : REAL := 8.0;   (* [l/min] Shielding gas flow Low-Low trip threshold *)
    rGasFlow_Warn_L_l_min               : REAL := 14.0;  (* [l/min] Shielding gas flow Low warning threshold *)
    rGasFlow_Deadband_l_min             : REAL := 1.0;   (* [l/min] Shielding gas flow hysteresis deadband *)

    rBackReflect_Trip_HH_W              : REAL := 450.0; (* [W] Laser back-reflection High-High trip threshold *)
    rBackReflect_Warn_H_W               : REAL := 280.0; (* [W] Laser back-reflection High warning threshold *)
    rBackReflect_Deadband_W             : REAL := 15.0;  (* [W] Laser back-reflection hysteresis deadband *)

    rCoverSlide_Trip_HH_degC            : REAL := 70.0;  (* [deg C] Galvo cover slide High-High trip threshold *)
    rCoverSlide_Warn_H_degC             : REAL := 55.0;  (* [deg C] Galvo cover slide High warning threshold *)
    rCoverSlide_Deadband_degC           : REAL := 2.0;   (* [deg C] Galvo cover slide hysteresis deadband *)

    (* ISA-18.2 Latched Alarm State Flags *)
    bAlarm_Press_HH                     : BOOL := FALSE;
    bAlarm_Press_H                      : BOOL := FALSE;
    bAlarm_Press_L                      : BOOL := FALSE;
    bAlarm_Press_LL                     : BOOL := FALSE;
    bAlarm_Pyro_HH                      : BOOL := FALSE;
    bAlarm_Pyro_H                       : BOOL := FALSE;
    bAlarm_Pyro_L                       : BOOL := FALSE;
    bAlarm_Pyro_LL                      : BOOL := FALSE;
    bAlarm_GasFlow_LL                   : BOOL := FALSE;
    bAlarm_GasFlow_L                    : BOOL := FALSE;
    bAlarm_BackReflect_HH               : BOOL := FALSE;
    bAlarm_BackReflect_H                : BOOL := FALSE;
    bAlarm_CoverSlide_HH                : BOOL := FALSE;
    bAlarm_CoverSlide_H                 : BOOL := FALSE;

    (* PackML State Machine Variables & Timers *)
    nPackML_State                       : INT := 0;      (* PackML active operational state index (0..12) *)
    nPackML_State_Prev                  : INT := 0;      (* Previous operational state index *)
    nSubStep                            : INT := 0;      (* Subroutine execution sequence step index *)
    udiStateTimer_us                    : UDINT := 0;    (* [us] Elapsed duration in current operational state *)
    udiSubStepTimer_us                  : UDINT := 0;    (* [us] Elapsed duration in current substep *)
    udiPurgeTimer_us                    : UDINT := 0;    (* [us] Adhesive mixer purging integration timer *)
    udiPreHeatTimer_us                  : UDINT := 0;    (* [us] Tray thermal preconditioning soak timer *)
    udiWeldTimer_us                     : UDINT := 0;    (* [us] Laser welding emission active timer *)
    udiCoolDownTimer_us                 : UDINT := 0;    (* [us] Post-weld gas quench and cooling timer *)

    (* Production Counters & Quality Metrics *)
    udiCycleCounter                     : UDINT := 0;    (* Total production cycles attempted *)
    udiGoodPacksCount                   : UDINT := 0;    (* Total battery packs certified and transferred *)
    udiRejectedPacksCount               : UDINT := 0;    (* Total battery packs flagged for scrap/rework *)
    udiBusbarWeldIndex                  : UDINT := 0;    (* Current busbar index along battery cell matrix (1..192) *)
    rTotalAdhesiveDispensed_mg          : REAL := 0.0;   (* [mg] Total cumulative adhesive mass deposited in current pack *)
    rTotalLaserEnergyDelivered_kJ       : REAL := 0.0;   (* [kJ] Total cumulative optical energy delivered to pack joints *)

    (* Intermediate Loop Calculation Variables *)
    i                                   : INT;           (* Matrix row and general loop iterator index *)
    j                                   : INT;           (* Matrix column and control loop iterator index *)
    k_idx                               : INT;           (* MPC prediction horizon loop iterator index *)
    iter_opt                            : INT;           (* MPC gradient descent optimization iteration index *)
    rSum                                : REAL;          (* Temporary floating-point accumulator *)
    rAlpha_PGD                          : REAL := 0.045; (* Projected Gradient Descent learning rate coefficient *)
    rBeadTargetArea_mm2                 : REAL;          (* Target nominal cross-sectional area = Width * Height *)
    rAdhesiveDensity_g_cm3              : REAL := 1.48;  (* [g/cm3] Specific density of cured structural polyurethane *)
    rLinearSpeed_mm_s                   : REAL;          (* Absolute robot TCP translational path velocity *)
    rTempFactor                         : REAL;          (* Arrhenius temperature viscosity compensation multiplier *)
    rWobbleSpeed_mm_s                   : REAL;          (* Galvo wobble circular oscillation tangential velocity *)
END_VAR
"""
    code_blocks.append(header_block)

    # -------------------------------------------------------------------------
    # 2. PHASE 0: MATRIX INITIALIZATION
    # -------------------------------------------------------------------------
    phase0 = """
(* ==================================================================================================================== *)
(* PHASE 0: ONE-TIME DETERMINISTIC INITIALIZATION OF DISCRETE STATE-SPACE & MPC MATRICES                                *)
(* ==================================================================================================================== *)
IF NOT bInitialized THEN
    (*
      Discrete State-Space Model at Ts = 1.0 ms:
      x0: Adhesive bead cross-sectional area error [mm2]
      x1: Dynamic nozzle backpressure deviation [bar]
      x2: Laser weld penetration depth dynamic estimate [um]
      x3: Busbar joint linear heat input energy density deviation [J/mm]
    *)
    (* Transition Matrix Matrix_A (4x4) - Diagonal dominant with physical coupling terms *)
    Matrix_A[0, 0] := 0.8845; Matrix_A[0, 1] := 0.0215; Matrix_A[0, 2] := 0.0000; Matrix_A[0, 3] := 0.0000;
    Matrix_A[1, 0] := -0.0152; Matrix_A[1, 1] := 0.9120; Matrix_A[1, 2] := 0.0000; Matrix_A[1, 3] := 0.0000;
    Matrix_A[2, 0] := 0.0000; Matrix_A[2, 1] := 0.0000; Matrix_A[2, 2] := 0.8540; Matrix_A[2, 3] := 0.0680;
    Matrix_A[3, 0] := 0.0000; Matrix_A[3, 1] := 0.0000; Matrix_A[3, 2] := -0.0042; Matrix_A[3, 3] := 0.7950;

    (* Control Input Matrix Matrix_B (4x4) *)
    (* Inputs: u0=Dosing RPM, u1=Robot feed scaling %, u2=Laser power W, u3=Wobble freq Hz *)
    Matrix_B[0, 0] := 0.0482; Matrix_B[0, 1] := -0.0354; Matrix_B[0, 2] := 0.0000; Matrix_B[0, 3] := 0.0000;
    Matrix_B[1, 0] := 0.0895; Matrix_B[1, 1] := 0.0125; Matrix_B[1, 2] := 0.0000; Matrix_B[1, 3] := 0.0000;
    Matrix_B[2, 0] := 0.0000; Matrix_B[2, 1] := -0.0185; Matrix_B[2, 2] := 0.1240; Matrix_B[2, 3] := 0.0210;
    Matrix_B[3, 0] := 0.0000; Matrix_B[3, 1] := -0.0420; Matrix_B[3, 2] := 0.0785; Matrix_B[3, 3] := -0.0150;

    (* Output Observation Matrix Matrix_C (4x4) *)
    Matrix_C[0, 0] := 1.0000; Matrix_C[0, 1] := 0.0000; Matrix_C[0, 2] := 0.0000; Matrix_C[0, 3] := 0.0000;
    Matrix_C[1, 0] := 0.0000; Matrix_C[1, 1] := 1.0000; Matrix_C[1, 2] := 0.0000; Matrix_C[1, 3] := 0.0000;
    Matrix_C[2, 0] := 0.0000; Matrix_C[2, 1] := 0.0000; Matrix_C[2, 2] := 1.4500; Matrix_C[2, 3] := 0.8500;
    Matrix_C[3, 0] := 0.0000; Matrix_C[3, 1] := 0.0000; Matrix_C[3, 2] := 1.0000; Matrix_C[3, 3] := 0.0000;

    (* Direct Feedthrough Matrix Matrix_D (4x4) *)
    Matrix_D[0, 0] := 0.0000; Matrix_D[0, 1] := 0.0000; Matrix_D[0, 2] := 0.0000; Matrix_D[0, 3] := 0.0000;
    Matrix_D[1, 0] := 0.0000; Matrix_D[1, 1] := 0.0000; Matrix_D[1, 2] := 0.0000; Matrix_D[1, 3] := 0.0000;
    Matrix_D[2, 0] := 0.0000; Matrix_D[2, 1] := 0.0000; Matrix_D[2, 2] := 0.0250; Matrix_D[2, 3] := 0.0000;
    Matrix_D[3, 0] := 0.0000; Matrix_D[3, 1] := 0.0000; Matrix_D[3, 2] := 0.0000; Matrix_D[3, 3] := 0.0000;

    (* Model Predictive Control State Penalty Weight Matrix Matrix_Q (4x4) *)
    Matrix_Q[0, 0] := 250.0; Matrix_Q[0, 1] := 0.0;   Matrix_Q[0, 2] := 0.0;   Matrix_Q[0, 3] := 0.0;
    Matrix_Q[1, 0] := 0.0;   Matrix_Q[1, 1] := 15.0;  Matrix_Q[1, 2] := 0.0;   Matrix_Q[1, 3] := 0.0;
    Matrix_Q[2, 0] := 0.0;   Matrix_Q[2, 1] := 0.0;   Matrix_Q[2, 2] := 85.0;  Matrix_Q[2, 3] := 0.0;
    Matrix_Q[3, 0] := 0.0;   Matrix_Q[3, 1] := 0.0;   Matrix_Q[3, 2] := 0.0;   Matrix_Q[3, 3] := 45.0;

    (* Actuator Slew Rate Penalty Weight Matrix Matrix_R (4x4) *)
    Matrix_R[0, 0] := 2.50; Matrix_R[0, 1] := 0.0;  Matrix_R[0, 2] := 0.0;  Matrix_R[0, 3] := 0.0;
    Matrix_R[1, 0] := 0.0;  Matrix_R[1, 1] := 8.00; Matrix_R[1, 2] := 0.0;  Matrix_R[1, 3] := 0.0;
    Matrix_R[2, 0] := 0.0;  Matrix_R[2, 1] := 0.0;  Matrix_R[2, 2] := 0.08; Matrix_R[2, 3] := 0.0;
    Matrix_R[3, 0] := 0.0;  Matrix_R[3, 1] := 0.0;  Matrix_R[3, 2] := 0.0;  Matrix_R[3, 3] := 0.15;

    (* Terminal State Penalty Matrix Matrix_P (4x4) - Riccati algebraic solver solution *)
    Matrix_P[0, 0] := 420.0; Matrix_P[0, 1] := 5.2;   Matrix_P[0, 2] := 0.0;   Matrix_P[0, 3] := 0.0;
    Matrix_P[1, 0] := 5.2;   Matrix_P[1, 1] := 28.5;  Matrix_P[1, 2] := 0.0;   Matrix_P[1, 3] := 0.0;
    Matrix_P[2, 0] := 0.0;   Matrix_P[2, 1] := 0.0;   Matrix_P[2, 2] := 160.0; Matrix_P[2, 3] := 12.0;
    Matrix_P[3, 0] := 0.0;   Matrix_P[3, 1] := 0.0;   Matrix_P[3, 2] := 12.0;  Matrix_P[3, 3] := 95.0;

    (* Actuator Lower Saturation Boundaries arrU_Min *)
    arrU_Min[0] := 0.0;     (* Dosing servo motor minimum speed [rpm] *)
    arrU_Min[1] := 50.0;    (* Robot TCP velocity scaling lower bound [%] *)
    arrU_Min[2] := 0.0;     (* Laser emission optical power lower bound [W] *)
    arrU_Min[3] := 100.0;   (* Galvanometer wobble frequency lower bound [Hz] *)

    (* Actuator Upper Saturation Boundaries arrU_Max *)
    arrU_Max[0] := 350.0;   (* Dosing servo motor maximum speed [rpm] *)
    arrU_Max[1] := 125.0;   (* Robot TCP velocity scaling upper bound [%] *)
    arrU_Max[2] := 6000.0;  (* Laser emission optical power upper bound [W] *)
    arrU_Max[3] := 800.0;   (* Galvanometer wobble frequency upper bound [Hz] *)

    (* Actuator Maximum Allowable Slew Rates per Cycle arrDelta_U_Max *)
    arrDelta_U_Max[0] := 15.0;   (* Maximum delta dosing motor speed [rpm/ms] *)
    arrDelta_U_Max[1] := 2.5;    (* Maximum delta robot feed scaling [%/ms] *)
    arrDelta_U_Max[2] := 180.0;  (* Maximum delta laser power ramp [W/ms] *)
    arrDelta_U_Max[3] := 25.0;   (* Maximum delta wobble frequency [Hz/ms] *)

    (* Initialize State Vector and Targets *)
    FOR i := 0 TO 3 DO
        arrX[i] := 0.0;
        arrX_Next[i] := 0.0;
        arrU[i] := 0.0;
        arrU_Prev[i] := 0.0;
        arrY[i] := 0.0;
        arrX_Ref[i] := 0.0;
    END_FOR;

    (* Initialize MPC Control Sequence Arrays *)
    FOR j := 0 TO 2 DO
        FOR i := 0 TO 3 DO
            arrU_Seq[j, i] := 0.0;
            arrGrad_U[j, i] := 0.0;
            arrDelta_U[j, i] := 0.0;
        END_FOR;
    END_FOR;

    (* Initialize Circular Smoothing Ring Buffers *)
    FOR i := 0 TO 4 DO
        arrBuf_TCP_Vel[i] := 0.0;
        arrBuf_Pressure[i] := 0.0;
        arrBuf_Pyrometer[i] := 25.0;
    END_FOR;

    bInitialized := TRUE;
END_IF;
"""
    code_blocks.append(phase0)

    # -------------------------------------------------------------------------
    # 3. PHASE 1: 2oo3 TMR SENSOR VOTING WITH 500MS DISCREPANCY TIMERS
    # -------------------------------------------------------------------------
    phase1 = """
(* ==================================================================================================================== *)
(* PHASE 1: 2oo3 TRIPLE MODULAR REDUNDANCY (TMR) SENSOR VOTING WITH 500ms DISCREPANCY TIMERS                           *)
(* ==================================================================================================================== *)
(*
  Three pyrometer channels (ChA, ChB, ChC) monitor the 1070nm laser melt pool radiation temperature [deg C].
  A channel is flagged invalid if its reading is outside physical range (500.0 to 2200.0 deg C).
  Pairwise absolute discrepancies (|ChA - ChB|, |ChB - ChC|, |ChC - ChA|) are integrated against a 500ms (500000 us) timer.
  Graceful degradation:
    - 3 Channels Healthy: Median selection (mid-value of A, B, C).
    - 2 Channels Healthy: Arithmetic mean of the two healthy channels.
    - 1 Channel Healthy: Failsafe simplex mode with automatic laser power derating to 65%.
    - 0 Channels Healthy: System Fault Trip, immediate optical shutter trip.
*)

(* Check physical signal validity bounds *)
bChA_Valid := (rPyrometer_Temp_ChA_degC >= 500.0) AND (rPyrometer_Temp_ChA_degC <= 2200.0) AND (NOT bFault_ChA);
bChB_Valid := (rPyrometer_Temp_ChB_degC >= 500.0) AND (rPyrometer_Temp_ChB_degC <= 2200.0) AND (NOT bFault_ChB);
bChC_Valid := (rPyrometer_Temp_ChC_degC >= 500.0) AND (rPyrometer_Temp_ChC_degC <= 2200.0) AND (NOT bFault_ChC);

(* Compute absolute differences between channel pairs *)
rDiff_AB_degC := ABS(rPyrometer_Temp_ChA_degC - rPyrometer_Temp_ChB_degC);
rDiff_BC_degC := ABS(rPyrometer_Temp_ChB_degC - rPyrometer_Temp_ChC_degC);
rDiff_CA_degC := ABS(rPyrometer_Temp_ChC_degC - rPyrometer_Temp_ChA_degC);

(* Pair A-B Discrepancy Debounce Integration *)
IF bChA_Valid AND bChB_Valid AND (rDiff_AB_degC > rTMR_Tolerance_degC) THEN
    udiDiscrepancyTimer_AB_us := udiDiscrepancyTimer_AB_us + udiCycleTime_us;
    IF udiDiscrepancyTimer_AB_us >= udiDiscrepancyLimit_us THEN
        (* Identify the divergent channel by cross-referencing Channel C *)
        IF bChC_Valid THEN
            IF rDiff_CA_degC > rDiff_BC_degC THEN
                bFault_ChA := TRUE;
            ELSE
                bFault_ChB := TRUE;
            END_IF;
        ELSE
            (* In duplex mode, discrepancy trips both channels into failsafe *)
            bFault_ChA := TRUE;
            bFault_ChB := TRUE;
        END_IF;
        udiDiscrepancyTimer_AB_us := udiDiscrepancyLimit_us;
    END_IF;
ELSE
    IF udiDiscrepancyTimer_AB_us > udiCycleTime_us THEN
        udiDiscrepancyTimer_AB_us := udiDiscrepancyTimer_AB_us - udiCycleTime_us;
    ELSE
        udiDiscrepancyTimer_AB_us := 0;
    END_IF;
END_IF;

(* Pair B-C Discrepancy Debounce Integration *)
IF bChB_Valid AND bChC_Valid AND (rDiff_BC_degC > rTMR_Tolerance_degC) THEN
    udiDiscrepancyTimer_BC_us := udiDiscrepancyTimer_BC_us + udiCycleTime_us;
    IF udiDiscrepancyTimer_BC_us >= udiDiscrepancyLimit_us THEN
        IF bChA_Valid THEN
            IF rDiff_AB_degC > rDiff_CA_degC THEN
                bFault_ChB := TRUE;
            ELSE
                bFault_ChC := TRUE;
            END_IF;
        ELSE
            bFault_ChB := TRUE;
            bFault_ChC := TRUE;
        END_IF;
        udiDiscrepancyTimer_BC_us := udiDiscrepancyLimit_us;
    END_IF;
ELSE
    IF udiDiscrepancyTimer_BC_us > udiCycleTime_us THEN
        udiDiscrepancyTimer_BC_us := udiDiscrepancyTimer_BC_us - udiCycleTime_us;
    ELSE
        udiDiscrepancyTimer_BC_us := 0;
    END_IF;
END_IF;

(* Pair C-A Discrepancy Debounce Integration *)
IF bChC_Valid AND bChA_Valid AND (rDiff_CA_degC > rTMR_Tolerance_degC) THEN
    udiDiscrepancyTimer_CA_us := udiDiscrepancyTimer_CA_us + udiCycleTime_us;
    IF udiDiscrepancyTimer_CA_us >= udiDiscrepancyLimit_us THEN
        IF bChB_Valid THEN
            IF rDiff_BC_degC > rDiff_AB_degC THEN
                bFault_ChC := TRUE;
            ELSE
                bFault_ChA := TRUE;
            END_IF;
        ELSE
            bFault_ChC := TRUE;
            bFault_ChA := TRUE;
        END_IF;
        udiDiscrepancyTimer_CA_us := udiDiscrepancyLimit_us;
    END_IF;
ELSE
    IF udiDiscrepancyTimer_CA_us > udiCycleTime_us THEN
        udiDiscrepancyTimer_CA_us := udiDiscrepancyTimer_CA_us - udiCycleTime_us;
    ELSE
        udiDiscrepancyTimer_CA_us := 0;
    END_IF;
END_IF;

(* Re-evaluate Channel Validity after Discrepancy Fault Latches *)
bChA_Valid := bChA_Valid AND (NOT bFault_ChA);
bChB_Valid := bChB_Valid AND (NOT bFault_ChB);
bChC_Valid := bChC_Valid AND (NOT bFault_ChC);

(* Arbitration and Graceful Degradation Voting Tree *)
IF bChA_Valid AND bChB_Valid AND bChC_Valid THEN
    (* 2oo3 Triplex Median Selection *)
    nVotingMode := 0;
    IF (rPyrometer_Temp_ChA_degC >= rPyrometer_Temp_ChB_degC) THEN
        IF (rPyrometer_Temp_ChB_degC >= rPyrometer_Temp_ChC_degC) THEN
            rMeltPool_Voted_Temp_degC := rPyrometer_Temp_ChB_degC;
        ELSIF (rPyrometer_Temp_ChA_degC >= rPyrometer_Temp_ChC_degC) THEN
            rMeltPool_Voted_Temp_degC := rPyrometer_Temp_ChC_degC;
        ELSE
            rMeltPool_Voted_Temp_degC := rPyrometer_Temp_ChA_degC;
        END_IF;
    ELSE
        IF (rPyrometer_Temp_ChA_degC >= rPyrometer_Temp_ChC_degC) THEN
            rMeltPool_Voted_Temp_degC := rPyrometer_Temp_ChA_degC;
        ELSIF (rPyrometer_Temp_ChB_degC >= rPyrometer_Temp_ChC_degC) THEN
            rMeltPool_Voted_Temp_degC := rPyrometer_Temp_ChC_degC;
        ELSE
            rMeltPool_Voted_Temp_degC := rPyrometer_Temp_ChB_degC;
        END_IF;
    END_IF;
ELSIF bChA_Valid AND bChB_Valid THEN
    (* 1oo2 Duplex Average: Channels A and B *)
    nVotingMode := 1;
    rMeltPool_Voted_Temp_degC := 0.5 * (rPyrometer_Temp_ChA_degC + rPyrometer_Temp_ChB_degC);
ELSIF bChB_Valid AND bChC_Valid THEN
    (* 1oo2 Duplex Average: Channels B and C *)
    nVotingMode := 2;
    rMeltPool_Voted_Temp_degC := 0.5 * (rPyrometer_Temp_ChB_degC + rPyrometer_Temp_ChC_degC);
ELSIF bChC_Valid AND bChA_Valid THEN
    (* 1oo2 Duplex Average: Channels C and A *)
    nVotingMode := 3;
    rMeltPool_Voted_Temp_degC := 0.5 * (rPyrometer_Temp_ChC_degC + rPyrometer_Temp_ChA_degC);
ELSIF bChA_Valid THEN
    (* 1oo1 Simplex Mode: Channel A Only *)
    nVotingMode := 4;
    rMeltPool_Voted_Temp_degC := rPyrometer_Temp_ChA_degC;
ELSIF bChB_Valid THEN
    (* 1oo1 Simplex Mode: Channel B Only *)
    nVotingMode := 4;
    rMeltPool_Voted_Temp_degC := rPyrometer_Temp_ChB_degC;
ELSIF bChC_Valid THEN
    (* 1oo1 Simplex Mode: Channel C Only *)
    nVotingMode := 4;
    rMeltPool_Voted_Temp_degC := rPyrometer_Temp_ChC_degC;
ELSE
    (* All Channels Failed - Catastrophic Pyrometry Fault *)
    nVotingMode := 5;
    rMeltPool_Voted_Temp_degC := 0.0;
END_IF;
"""
    code_blocks.append(phase1)

    # -------------------------------------------------------------------------
    # 4. PHASE 2: SAVITZKY-GOLAY 5-POINT FILTERING & DERIVATIVES
    # -------------------------------------------------------------------------
    phase2 = """
(* ==================================================================================================================== *)
(* PHASE 2: SAVITZKY-GOLAY 5-POINT POLYNOMIAL FILTERING & ACCELERATION ESTIMATION                                       *)
(* ==================================================================================================================== *)
(*
  A 5-point Savitzky-Golay quadratic/cubic polynomial convolution kernel is applied to raw process signals.
  Moving window smoothing coefficients:   [-3, 12, 17, 12, -3] / 35
  1st derivative numerical coefficients:  [-2, -1,  0,  1,  2] / 10
  Concurrently extracts real-time acceleration [mm/s2] from TCP speed and pressure rate of change [bar/s].
*)

(* Compute instantaneous 3D Cartesian TCP translational path velocity *)
rLinearSpeed_mm_s := SQRT((rRobot_TCP_Velocity_X_mm_s * rRobot_TCP_Velocity_X_mm_s) +
                          (rRobot_TCP_Velocity_Y_mm_s * rRobot_TCP_Velocity_Y_mm_s) +
                          (rRobot_TCP_Velocity_Z_mm_s * rRobot_TCP_Velocity_Z_mm_s));

(* Push instantaneous samples into circular ring buffers *)
arrBuf_TCP_Vel[nBuf_Idx]   := rLinearSpeed_mm_s;
arrBuf_Pressure[nBuf_Idx]  := rAdhesive_Dosing_Pressure_bar;
arrBuf_Pyrometer[nBuf_Idx] := rMeltPool_Voted_Temp_degC;

(* Increment ring buffer pointer index modulo 5 *)
nBuf_Idx := (nBuf_Idx + 1) MOD 5;

(* Apply Savitzky-Golay 5-point convolution with unrolled circular buffer indexing *)
rFilt_TCP_Vel_mm_s := (
    -3.0 * arrBuf_TCP_Vel[(nBuf_Idx + 0) MOD 5] +
    12.0 * arrBuf_TCP_Vel[(nBuf_Idx + 1) MOD 5] +
    17.0 * arrBuf_TCP_Vel[(nBuf_Idx + 2) MOD 5] +
    12.0 * arrBuf_TCP_Vel[(nBuf_Idx + 3) MOD 5] +
    -3.0 * arrBuf_TCP_Vel[(nBuf_Idx + 4) MOD 5]
) / 35.0;

(* TCP Translational Acceleration 1st Derivative: [mm/s2] *)
IF udiCycleTime_us > 0 THEN
    rFilt_TCP_Accel_mm_s2 := (
        -2.0 * arrBuf_TCP_Vel[(nBuf_Idx + 0) MOD 5] +
        -1.0 * arrBuf_TCP_Vel[(nBuf_Idx + 1) MOD 5] +
         0.0 * arrBuf_TCP_Vel[(nBuf_Idx + 2) MOD 5] +
         1.0 * arrBuf_TCP_Vel[(nBuf_Idx + 3) MOD 5] +
         2.0 * arrBuf_TCP_Vel[(nBuf_Idx + 4) MOD 5]
    ) / (10.0 * (UDINT_TO_REAL(udiCycleTime_us) * 1.0E-6));
ELSE
    rFilt_TCP_Accel_mm_s2 := 0.0;
END_IF;

(* Dosing Nozzle Pressure Filtering: [bar] *)
rFilt_Pressure_bar := (
    -3.0 * arrBuf_Pressure[(nBuf_Idx + 0) MOD 5] +
    12.0 * arrBuf_Pressure[(nBuf_Idx + 1) MOD 5] +
    17.0 * arrBuf_Pressure[(nBuf_Idx + 2) MOD 5] +
    12.0 * arrBuf_Pressure[(nBuf_Idx + 3) MOD 5] +
    -3.0 * arrBuf_Pressure[(nBuf_Idx + 4) MOD 5]
) / 35.0;

(* Dosing Pressure Rate of Change: [bar/s] *)
IF udiCycleTime_us > 0 THEN
    rFilt_Pressure_Rate_bar_s := (
        -2.0 * arrBuf_Pressure[(nBuf_Idx + 0) MOD 5] +
        -1.0 * arrBuf_Pressure[(nBuf_Idx + 1) MOD 5] +
         0.0 * arrBuf_Pressure[(nBuf_Idx + 2) MOD 5] +
         1.0 * arrBuf_Pressure[(nBuf_Idx + 3) MOD 5] +
         2.0 * arrBuf_Pressure[(nBuf_Idx + 4) MOD 5]
    ) / (10.0 * (UDINT_TO_REAL(udiCycleTime_us) * 1.0E-6));
ELSE
    rFilt_Pressure_Rate_bar_s := 0.0;
END_IF;

(* Melt Pool Voted Pyrometer Temperature Filtering: [deg C] *)
rFilt_Pyrometer_degC := (
    -3.0 * arrBuf_Pyrometer[(nBuf_Idx + 0) MOD 5] +
    12.0 * arrBuf_Pyrometer[(nBuf_Idx + 1) MOD 5] +
    17.0 * arrBuf_Pyrometer[(nBuf_Idx + 2) MOD 5] +
    12.0 * arrBuf_Pyrometer[(nBuf_Idx + 3) MOD 5] +
    -3.0 * arrBuf_Pyrometer[(nBuf_Idx + 4) MOD 5]
) / 35.0;

(* Pyrometer Temperature Heating/Cooling Rate: [deg C/s] *)
IF udiCycleTime_us > 0 THEN
    rFilt_Pyrometer_Rate_degC_s := (
        -2.0 * arrBuf_Pyrometer[(nBuf_Idx + 0) MOD 5] +
        -1.0 * arrBuf_Pyrometer[(nBuf_Idx + 1) MOD 5] +
         0.0 * arrBuf_Pyrometer[(nBuf_Idx + 2) MOD 5] +
         1.0 * arrBuf_Pyrometer[(nBuf_Idx + 3) MOD 5] +
         2.0 * arrBuf_Pyrometer[(nBuf_Idx + 4) MOD 5]
    ) / (10.0 * (UDINT_TO_REAL(udiCycleTime_us) * 1.0E-6));
ELSE
    rFilt_Pyrometer_Rate_degC_s := 0.0;
END_IF;
"""
    code_blocks.append(phase2)

    # -------------------------------------------------------------------------
    # 5. PHASE 3: DISCRETE STATE-SPACE PROPAGATION
    # -------------------------------------------------------------------------
    phase3 = """
(* ==================================================================================================================== *)
(* PHASE 3: FIRST-PRINCIPLES CYBER-PHYSICAL STATE-SPACE ESTIMATION (x[k+1] = Matrix_A*x[k] + Matrix_B*u[k])             *)
(* ==================================================================================================================== *)
(*
  4x4 Continuous-to-Discrete State Propagation:
  Evaluates state updates based on current control vector u[k] and internal physics:
    x0[k+1] = A00*x0 + A01*x1 + A02*x2 + A03*x3 + B00*u0 + B01*u1 + B02*u2 + B03*u3
    x1[k+1] = A10*x0 + A11*x1 + A12*x2 + A13*x3 + B10*u0 + B11*u1 + B12*u2 + B13*u3
    x2[k+1] = A20*x0 + A21*x1 + A22*x2 + A23*x3 + B20*u0 + B21*u1 + B22*u2 + B23*u3
    x3[k+1] = A30*x0 + A31*x1 + A32*x2 + A33*x3 + B30*u0 + B31*u1 + B32*u2 + B33*u3
  Output vector:
    y0 = C00*x0 + C01*x1 + C02*x2 + C03*x3 + D00*u0 + D01*u1 + D02*u2 + D03*u3
    y1 = C10*x0 + C11*x1 + C12*x2 + C13*x3 + D10*u0 + D11*u1 + D12*u2 + D13*u3
    y2 = C20*x0 + C21*x1 + C22*x2 + C23*x3 + D20*u0 + D21*u1 + D22*u2 + D23*u3
    y3 = C30*x0 + C31*x1 + C32*x2 + C33*x3 + D30*u0 + D31*u1 + D32*u2 + D33*u3
*)

(* Target Bead Cross Section [mm2] = Width [mm] * Height [mm] *)
rBeadTargetArea_mm2 := rAdhesive_Bead_Width_Target_mm * rAdhesive_Bead_Height_Target_mm;
IF rBeadTargetArea_mm2 <= 0.05 THEN
    rBeadTargetArea_mm2 := 6.0; (* Failsafe default: 4.0 mm width x 1.5 mm height *)
END_IF;

(* Viscosity Arrhenius temperature compensation factor *)
IF rAdhesive_Manifold_Temp_degC >= 10.0 AND rAdhesive_Manifold_Temp_degC <= 60.0 THEN
    rTempFactor := EXP(1250.0 / (rAdhesive_Manifold_Temp_degC + 273.15) - 1250.0 / (23.0 + 273.15));
ELSE
    rTempFactor := 1.0;
END_IF;

(* Set Reference Targets in State Vector *)
arrX_Ref[0] := rBeadTargetArea_mm2;
arrX_Ref[1] := 85.0 * rTempFactor; (* Target dynamic pressure: 85 bar at 23 deg C reference *)
arrX_Ref[2] := 450.0;             (* Target laser weld depth: 450 um into copper terminal *)
arrX_Ref[3] := 38.5;              (* Target linear heat input: 38.5 J/mm *)

(* Explicit State Propagation: Equation for State 0 (Bead Area Dynamics [mm2]) *)
arrX_Next[0] := (Matrix_A[0, 0] * arrX[0]) + (Matrix_A[0, 1] * arrX[1]) + (Matrix_A[0, 2] * arrX[2]) + (Matrix_A[0, 3] * arrX[3])
              + (Matrix_B[0, 0] * arrU[0]) + (Matrix_B[0, 1] * arrU[1]) + (Matrix_B[0, 2] * arrU[2]) + (Matrix_B[0, 3] * arrU[3]);

(* Explicit State Propagation: Equation for State 1 (Nozzle Backpressure [bar]) *)
arrX_Next[1] := (Matrix_A[1, 0] * arrX[0]) + (Matrix_A[1, 1] * arrX[1]) + (Matrix_A[1, 2] * arrX[2]) + (Matrix_A[1, 3] * arrX[3])
              + (Matrix_B[1, 0] * arrU[0]) + (Matrix_B[1, 1] * arrU[1]) + (Matrix_B[1, 2] * arrU[2]) + (Matrix_B[1, 3] * arrU[3]);

(* Explicit State Propagation: Equation for State 2 (Laser Melt Pool Depth [um]) *)
arrX_Next[2] := (Matrix_A[2, 0] * arrX[0]) + (Matrix_A[2, 1] * arrX[1]) + (Matrix_A[2, 2] * arrX[2]) + (Matrix_A[2, 3] * arrX[3])
              + (Matrix_B[2, 0] * arrU[0]) + (Matrix_B[2, 1] * arrU[1]) + (Matrix_B[2, 2] * arrU[2]) + (Matrix_B[2, 3] * arrU[3]);

(* Explicit State Propagation: Equation for State 3 (Linear Heat Input Energy [J/mm]) *)
arrX_Next[3] := (Matrix_A[3, 0] * arrX[0]) + (Matrix_A[3, 1] * arrX[1]) + (Matrix_A[3, 2] * arrX[2]) + (Matrix_A[3, 3] * arrX[3])
              + (Matrix_B[3, 0] * arrU[0]) + (Matrix_B[3, 1] * arrU[1]) + (Matrix_B[3, 2] * arrU[2]) + (Matrix_B[3, 3] * arrU[3]);

(* Update State Vector for Next Cycle *)
FOR i := 0 TO 3 DO
    arrX[i] := arrX_Next[i];
END_FOR;

(* Explicit Output Observation Calculations y = Matrix_C * x + Matrix_D * u *)
arrY[0] := (Matrix_C[0, 0] * arrX[0]) + (Matrix_C[0, 1] * arrX[1]) + (Matrix_C[0, 2] * arrX[2]) + (Matrix_C[0, 3] * arrX[3])
         + (Matrix_D[0, 0] * arrU[0]) + (Matrix_D[0, 1] * arrU[1]) + (Matrix_D[0, 2] * arrU[2]) + (Matrix_D[0, 3] * arrU[3]);

arrY[1] := (Matrix_C[1, 0] * arrX[0]) + (Matrix_C[1, 1] * arrX[1]) + (Matrix_C[1, 2] * arrX[2]) + (Matrix_C[1, 3] * arrX[3])
         + (Matrix_D[1, 0] * arrU[0]) + (Matrix_D[1, 1] * arrU[1]) + (Matrix_D[1, 2] * arrU[2]) + (Matrix_D[1, 3] * arrU[3]);

arrY[2] := (Matrix_C[2, 0] * arrX[0]) + (Matrix_C[2, 1] * arrX[1]) + (Matrix_C[2, 2] * arrX[2]) + (Matrix_C[2, 3] * arrX[3])
         + (Matrix_D[2, 0] * arrU[0]) + (Matrix_D[2, 1] * arrU[1]) + (Matrix_D[2, 2] * arrU[2]) + (Matrix_D[2, 3] * arrU[3]);

arrY[3] := (Matrix_C[3, 0] * arrX[0]) + (Matrix_C[3, 1] * arrX[1]) + (Matrix_C[3, 2] * arrX[2]) + (Matrix_C[3, 3] * arrX[3])
         + (Matrix_D[3, 0] * arrU[0]) + (Matrix_D[3, 1] * arrU[1]) + (Matrix_D[3, 2] * arrU[2]) + (Matrix_D[3, 3] * arrU[3]);

(* Map State Estimates to Output Pins *)
rEstimated_Bead_Area_mm2 := arrY[0];
rEstimated_Weld_Depth_um := arrY[3];

(* Calculate physical instantaneous linear heat input energy density [J/mm] *)
IF rLinearSpeed_mm_s > 1.0 THEN
    rEnergy_Density_J_mm := rLaser_Power_Setpoint_W / rLinearSpeed_mm_s;
ELSE
    rEnergy_Density_J_mm := 0.0;
END_IF;
"""
    code_blocks.append(phase3)

    # -------------------------------------------------------------------------
    # 6. PHASE 4: RECEDING-HORIZON MPC OPTIMIZATION
    # -------------------------------------------------------------------------
    phase4 = """
(* ==================================================================================================================== *)
(* PHASE 4: RECEDING-HORIZON MPC OPTIMIZATION WITH PROJECTED GRADIENT DESCENT (PGD)                                     *)
(* ==================================================================================================================== *)
(*
  Solves the finite-horizon quadratic optimal control problem over Prediction Horizon N_HORIZON = 10 and Control Horizon N_c = 3.
  PGD performs 8 deterministic recursive iterations per cycle:
    1. Forward State Simulation: Predicts arrX_Pred[k, :] using current sequence arrU_Seq[k, :].
    2. Tracking Cost & Slew Penalty Gradient Computation:
         grad_u(j) = Matrix_B^T * Matrix_Q * (x_pred(j) - x_ref) + Matrix_R * (u(j) - u(j-1)) + Matrix_B^T * Matrix_P * (x_pred(N_HORIZON) - x_ref)
    3. Gradient Step:
         u_candidate = u(j) - alpha_PGD * grad_u(j)
    4. Projection onto Convex Feasible Space:
         arrU_Seq[j, i] := MAX(arrU_Min[i], MIN(arrU_Max[i], u_candidate))
    5. Slew rate saturation clamping:
         |u(j, i) - u(j-1, i)| <= arrDelta_U_Max[i]
*)

(* Receding Horizon Shift: Warm-start control sequence from previous execution cycle *)
FOR j := 0 TO 1 DO
    FOR i := 0 TO 3 DO
        arrU_Seq[j, i] := arrU_Seq[j + 1, i];
    END_FOR;
END_FOR;
FOR i := 0 TO 3 DO
    arrU_Seq[2, i] := arrU_Seq[1, i];
END_FOR;

(* Projected Gradient Descent 8-Iteration Optimization Loop *)
FOR iter_opt := 1 TO 8 DO
    (* 1. Forward State Trajectory Propagation across Prediction Horizon N_HORIZON = 10 *)
    (* Initialize Horizon Step 0 with current estimated state arrX *)
    FOR i := 0 TO 3 DO
        arrX_Pred[0, i] := arrX[i];
    END_FOR;

    (* Forward simulation across horizon steps 0 to N_HORIZON *)
    FOR k_idx := 0 TO N_HORIZON - 1 DO
        (* Select active control move for current horizon stage: clamp to last control move for k_idx >= 2 *)
        IF k_idx = 0 THEN
            FOR i := 0 TO 3 DO
                arrX_Pred[k_idx + 1, i] := (Matrix_A[i, 0] * arrX_Pred[k_idx, 0]) + (Matrix_A[i, 1] * arrX_Pred[k_idx, 1])
                                         + (Matrix_A[i, 2] * arrX_Pred[k_idx, 2]) + (Matrix_A[i, 3] * arrX_Pred[k_idx, 3])
                                         + (Matrix_B[i, 0] * arrU_Seq[0, 0]) + (Matrix_B[i, 1] * arrU_Seq[0, 1])
                                         + (Matrix_B[i, 2] * arrU_Seq[0, 2]) + (Matrix_B[i, 3] * arrU_Seq[0, 3]);
            END_FOR;
        ELSIF k_idx = 1 THEN
            FOR i := 0 TO 3 DO
                arrX_Pred[k_idx + 1, i] := (Matrix_A[i, 0] * arrX_Pred[k_idx, 0]) + (Matrix_A[i, 1] * arrX_Pred[k_idx, 1])
                                         + (Matrix_A[i, 2] * arrX_Pred[k_idx, 2]) + (Matrix_A[i, 3] * arrX_Pred[k_idx, 3])
                                         + (Matrix_B[i, 0] * arrU_Seq[1, 0]) + (Matrix_B[i, 1] * arrU_Seq[1, 1])
                                         + (Matrix_B[i, 2] * arrU_Seq[1, 2]) + (Matrix_B[i, 3] * arrU_Seq[1, 3]);
            END_FOR;
        ELSE
            FOR i := 0 TO 3 DO
                arrX_Pred[k_idx + 1, i] := (Matrix_A[i, 0] * arrX_Pred[k_idx, 0]) + (Matrix_A[i, 1] * arrX_Pred[k_idx, 1])
                                         + (Matrix_A[i, 2] * arrX_Pred[k_idx, 2]) + (Matrix_A[i, 3] * arrX_Pred[k_idx, 3])
                                         + (Matrix_B[i, 0] * arrU_Seq[2, 0]) + (Matrix_B[i, 1] * arrU_Seq[2, 1])
                                         + (Matrix_B[i, 2] * arrU_Seq[2, 2]) + (Matrix_B[i, 3] * arrU_Seq[2, 3]);
            END_FOR;
        END_IF;
    END_FOR;

    (* 2. Backward Cost Gradient Computation with Respect to Controls *)
    (* Control Step j=0 *)
    FOR i := 0 TO 3 DO
        rSum := 0.0;
        FOR k_idx := 0 TO 3 DO
            rSum := rSum + Matrix_B[k_idx, i] * Matrix_Q[k_idx, k_idx] * (arrX_Pred[1, k_idx] - arrX_Ref[k_idx]);
        END_FOR;
        (* Add actuator slew rate cost contribution Matrix_R * (u[0] - u_prev) *)
        rSum := rSum + Matrix_R[i, i] * (arrU_Seq[0, i] - arrU_Prev[i]);
        arrGrad_U[0, i] := rSum;
    END_FOR;

    (* Control Step j=1 *)
    FOR i := 0 TO 3 DO
        rSum := 0.0;
        FOR k_idx := 0 TO 3 DO
            rSum := rSum + Matrix_B[k_idx, i] * Matrix_Q[k_idx, k_idx] * (arrX_Pred[2, k_idx] - arrX_Ref[k_idx]);
        END_FOR;
        rSum := rSum + Matrix_R[i, i] * (arrU_Seq[1, i] - arrU_Seq[0, i]);
        arrGrad_U[1, i] := rSum;
    END_FOR;

    (* Control Step j=2 (Incorporating Terminal Riccati Penalty Matrix_P) *)
    FOR i := 0 TO 3 DO
        rSum := 0.0;
        FOR k_idx := 0 TO 3 DO
            rSum := rSum + Matrix_B[k_idx, i] * Matrix_Q[k_idx, k_idx] * (arrX_Pred[3, k_idx] - arrX_Ref[k_idx])
                         + Matrix_B[k_idx, i] * Matrix_P[k_idx, k_idx] * (arrX_Pred[N_HORIZON, k_idx] - arrX_Ref[k_idx]);
        END_FOR;
        rSum := rSum + Matrix_R[i, i] * (arrU_Seq[2, i] - arrU_Seq[1, i]);
        arrGrad_U[2, i] := rSum;
    END_FOR;

    (* 3. Projected Gradient Descent Step & Feasible Space Projection *)
    FOR j := 0 TO 2 DO
        FOR i := 0 TO 3 DO
            (* Descent step *)
            arrU_Seq[j, i] := arrU_Seq[j, i] - (rAlpha_PGD * arrGrad_U[j, i]);

            (* Upper and lower physical saturation clamping *)
            IF arrU_Seq[j, i] > arrU_Max[i] THEN
                arrU_Seq[j, i] := arrU_Max[i];
            ELSIF arrU_Seq[j, i] < arrU_Min[i] THEN
                arrU_Seq[j, i] := arrU_Min[i];
            END_IF;
        END_FOR;
    END_FOR;

    (* 4. Slew-Rate Boundary Limiting *)
    FOR i := 0 TO 3 DO
        (* Step 0 Slew limit against arrU_Prev *)
        IF (arrU_Seq[0, i] - arrU_Prev[i]) > arrDelta_U_Max[i] THEN
            arrU_Seq[0, i] := arrU_Prev[i] + arrDelta_U_Max[i];
        ELSIF (arrU_Seq[0, i] - arrU_Prev[i]) < -arrDelta_U_Max[i] THEN
            arrU_Seq[0, i] := arrU_Prev[i] - arrDelta_U_Max[i];
        END_IF;

        (* Step 1 Slew limit against Step 0 *)
        IF (arrU_Seq[1, i] - arrU_Seq[0, i]) > arrDelta_U_Max[i] THEN
            arrU_Seq[1, i] := arrU_Seq[0, i] + arrDelta_U_Max[i];
        ELSIF (arrU_Seq[1, i] - arrU_Seq[0, i]) < -arrDelta_U_Max[i] THEN
            arrU_Seq[1, i] := arrU_Seq[0, i] - arrDelta_U_Max[i];
        END_IF;

        (* Step 2 Slew limit against Step 1 *)
        IF (arrU_Seq[2, i] - arrU_Seq[1, i]) > arrDelta_U_Max[i] THEN
            arrU_Seq[2, i] := arrU_Seq[1, i] + arrDelta_U_Max[i];
        ELSIF (arrU_Seq[2, i] - arrU_Seq[1, i]) < -arrDelta_U_Max[i] THEN
            arrU_Seq[2, i] := arrU_Seq[1, i] - arrDelta_U_Max[i];
        END_IF;
    END_FOR;
END_FOR;

(* Implement First Control Move u[k] = arrU_Seq[0, :] *)
FOR i := 0 TO 3 DO
    arrU_Prev[i] := arrU[i];
    arrU[i] := arrU_Seq[0, i];
END_FOR;
"""
    code_blocks.append(phase4)

    # -------------------------------------------------------------------------
    # 7. PHASE 5: 12-STAGE PACKML FINITE STATE MACHINE
    # -------------------------------------------------------------------------
    phase5 = """
(* ==================================================================================================================== *)
(* PHASE 5: 12-STAGE PACKML-COMPATIBLE PRODUCTION FINITE STATE MACHINE                                                  *)
(* ==================================================================================================================== *)
(*
  Deterministic execution sequence adhering to PackML TR88.00.02:
    State 0:  STATE_00_UNDEFINED_INIT        - Power-on hardware health check and variable zeroing
    State 1:  STATE_01_STOPPED_STANDBY       - Safety circuit energized, awaiting cycle initiation
    State 2:  STATE_02_HOMING_CALIBRATION    - 6-axis robot zero return and galvo optical alignment
    State 3:  STATE_03_PURGE_MIXER           - Automated dynamic 2K adhesive mixer purge into container
    State 4:  STATE_04_PRE_HEATING           - Battery tray infrared surface temperature inspection
    State 5:  STATE_05_SCAN_TRAJECTORY       - Optical 3D triangulation seam tracking profile scan
    State 6:  STATE_06_DISPENSE_BEAD         - Synchronized continuous structural adhesive bead extrusion
    State 7:  STATE_07_CELL_INSERTION_PRESS  - Prismatic cell stack servo press insertion & bond-line cure
    State 8:  STATE_08_OPTICAL_ALIGNMENT     - High-resolution vision check of busbar tabs & gap verification
    State 9:  STATE_09_LASER_WELD            - 1070nm fiber laser wobble welding with 2oo3 pyrometer loop
    State 10: STATE_10_COOL_DOWN_QUENCH      - Inert shielding gas post-purge and joint cooling decay
    State 11: STATE_11_QA_OPTICAL_CHECK      - Post-weld 3D laser profiler topography & porosity inspection
    State 12: STATE_12_CYCLE_COMPLETE_TRANSFER - Unclamp pack, telemetry transmission, transfer to pack line
*)

(* Integrate state elapsed dwell timer *)
IF nPackML_State = nPackML_State_Prev THEN
    udiStateTimer_us := udiStateTimer_us + udiCycleTime_us;
    udiSubStepTimer_us := udiSubStepTimer_us + udiCycleTime_us;
ELSE
    udiStateTimer_us := 0;
    udiSubStepTimer_us := 0;
    nSubStep := 0;
    nPackML_State_Prev := nPackML_State;
END_IF;

(* Master Safety Circuit & E-Stop Interlock Evaluation *)
IF NOT bEmergencyStop_Ok OR NOT bEnable THEN
    nPackML_State := 1; (* Force transition to STOPPED_STANDBY *)
    bLaser_Emission_Enable := FALSE;
    bLaser_Shutter_Open_Cmd := FALSE;
    rDispense_Pump_RPM_Cmd := 0.0;
    rDispense_Valve_Open_Pct := 0.0;
    rLaser_Power_Setpoint_W := 0.0;
    bShielding_Gas_Solenoid_Cmd := FALSE;
    bCycleActive := FALSE;
END_IF;

(* PackML Main State Machine Execution *)
CASE nPackML_State OF

    0: (* STATE_00_UNDEFINED_INIT *)
        bSystemReady := FALSE;
        bCycleActive := FALSE;
        bCycleDone := FALSE;
        bLaser_Emission_Enable := FALSE;
        bLaser_Shutter_Open_Cmd := FALSE;
        rDispense_Pump_RPM_Cmd := 0.0;
        rDispense_Valve_Open_Pct := 0.0;
        rLaser_Power_Setpoint_W := 0.0;
        rLaser_Wobble_Freq_Cmd_Hz := 0.0;
        rLaser_Wobble_Amplitude_um := 0.0;
        bShielding_Gas_Solenoid_Cmd := FALSE;
        rServo_Press_Target_Force_kN := 0.0;

        IF bEnable AND bEmergencyStop_Ok THEN
            IF udiStateTimer_us >= 250000 THEN (* 250ms settling dwell *)
                nPackML_State := 1; (* Transition to STOPPED_STANDBY *)
            END_IF;
        END_IF;

    1: (* STATE_01_STOPPED_STANDBY *)
        bSystemReady := TRUE;
        bCycleActive := FALSE;
        bLaser_Emission_Enable := FALSE;
        bLaser_Shutter_Open_Cmd := FALSE;
        rDispense_Pump_RPM_Cmd := 0.0;
        rDispense_Valve_Open_Pct := 0.0;
        rLaser_Power_Setpoint_W := 0.0;

        IF bStartCycle AND (NOT bErrorActive) THEN
            bCycleDone := FALSE;
            bCycleActive := TRUE;
            udiCycleCounter := udiCycleCounter + 1;
            rTotalAdhesiveDispensed_mg := 0.0;
            rTotalLaserEnergyDelivered_kJ := 0.0;
            udiBusbarWeldIndex := 1;
            nPackML_State := 2; (* Transition to HOMING_CALIBRATION *)
        ELSIF bPurgeManualCmd THEN
            nPackML_State := 3; (* Transition to PURGE_MIXER *)
        END_IF;

    2: (* STATE_02_HOMING_CALIBRATION *)
        bSystemReady := FALSE;
        bCycleActive := TRUE;

        IF nSubStep = 0 THEN
            (* Step 0: Command Robot and Galvo Scanner to Calibrated Datum Reference *)
            rServo_Press_Target_Force_kN := 0.0;
            bShielding_Gas_Solenoid_Cmd := TRUE; (* Pre-check shielding gas circuit *)
            IF udiSubStepTimer_us >= 500000 THEN (* 500ms pneumatic pressurization *)
                IF rShielding_Gas_Pressure_bar >= 4.0 THEN
                    nSubStep := 1;
                    udiSubStepTimer_us := 0;
                END_IF;
            END_IF;
        ELSIF nSubStep = 1 THEN
            (* Step 1: Verify Pyrometer Dark Current & Lens Thermal Background *)
            IF (rPyrometer_Temp_ChA_degC < 45.0) AND (rPyrometer_Temp_ChB_degC < 45.0) THEN
                nSubStep := 2;
                udiSubStepTimer_us := 0;
            END_IF;
        ELSIF nSubStep = 2 THEN
            (* Step 2: Galvo mirror scanner dynamic response handshake *)
            IF udiSubStepTimer_us >= 100000 THEN
                nSubStep := 3;
                udiSubStepTimer_us := 0;
            END_IF;
        ELSIF nSubStep = 3 THEN
            (* Step 3: Calibration Completed Successfully *)
            IF udiSubStepTimer_us >= 200000 THEN
                nPackML_State := 4; (* Transition to PRE_HEATING *)
            END_IF;
        END_IF;

    3: (* STATE_03_PURGE_MIXER *)
        (* Automated 2K Adhesive Purge to prevent premature gelation in static/dynamic mixer nozzle *)
        bSystemReady := FALSE;
        bCycleActive := FALSE;
        rDispense_Valve_Open_Pct := 100.0;
        rDispense_Pump_RPM_Cmd := 85.0; (* Purge volumetric displacement rate *)
        rDispense_Mass_Flow_mg_s := 4500.0;

        udiPurgeTimer_us := udiPurgeTimer_us + udiCycleTime_us;
        IF udiPurgeTimer_us >= 4000000 THEN (* 4.0 second purge cycle *)
            rDispense_Pump_RPM_Cmd := 0.0;
            rDispense_Valve_Open_Pct := 0.0;
            rDispense_Mass_Flow_mg_s := 0.0;
            udiPurgeTimer_us := 0;
            nPackML_State := 1; (* Return to STOPPED_STANDBY *)
        END_IF;

    4: (* STATE_04_PRE_HEATING *)
        (* Ensure aluminum cooling tray temperature is within optimal bonding window (18 - 32 deg C) *)
        bSystemReady := FALSE;
        bCycleActive := TRUE;

        IF (rBattery_Tray_Surface_Temp_degC >= 18.0) AND (rBattery_Tray_Surface_Temp_degC <= 32.0) THEN
            udiPreHeatTimer_us := udiPreHeatTimer_us + udiCycleTime_us;
            IF udiPreHeatTimer_us >= 300000 THEN (* 300ms thermal soak confirmation *)
                udiPreHeatTimer_us := 0;
                nPackML_State := 5; (* Transition to SCAN_TRAJECTORY *)
            END_IF;
        ELSE
            (* Hold state until thermal window achieved or abort *)
            IF bAbortCycle THEN
                nPackML_State := 1;
            END_IF;
        END_IF;

    5: (* STATE_05_SCAN_TRAJECTORY *)
        (* 3D Laser Seam Tracker / Profiler validates battery tray geometry and glue tracks *)
        bSystemReady := FALSE;
        bCycleActive := TRUE;

        IF nSubStep = 0 THEN
            (* Step 0: Optical Profiler Laser Line Projector Activation *)
            IF udiSubStepTimer_us >= 300000 THEN
                nSubStep := 1;
                udiSubStepTimer_us := 0;
            END_IF;
        ELSIF nSubStep = 1 THEN
            (* Step 1: Profiler Acquisition Scan along 16 battery cell channels *)
            IF udiSubStepTimer_us >= 1200000 THEN (* 1.2s profile acquisition *)
                nSubStep := 2;
                udiSubStepTimer_us := 0;
            END_IF;
        ELSIF nSubStep = 2 THEN
            (* Step 2: Gap & Planarity Matrix Verification *)
            IF (rWeld_Joint_Gap_um <= 120.0) AND (ABS(rWeld_Joint_Offset_Y_um) <= 250.0) THEN
                nSubStep := 3;
                udiSubStepTimer_us := 0;
            ELSE
                (* Joint gap out of tolerance - branch to abort *)
                nPackML_State := 1;
            END_IF;
        ELSIF nSubStep = 3 THEN
            (* Step 3: Trajectory scan successfully certified *)
            IF udiSubStepTimer_us >= 100000 THEN
                nPackML_State := 6; (* Transition to DISPENSE_BEAD *)
            END_IF;
        END_IF;

    6: (* STATE_06_DISPENSE_BEAD *)
        (* Continuous structural adhesive dispensing synchronized with 6-axis robot velocity via MPC *)
        bSystemReady := FALSE;
        bCycleActive := TRUE;

        (* Compute theoretical mass flow: Q_mass = Area_target * v_robot * rho_adhesive *)
        IF rFilt_TCP_Vel_mm_s > 5.0 THEN
            rDispense_Valve_Open_Pct := 100.0;
            (* MPC optimizes arrU[0] (dosing pump RPM) to maintain bead cross section *)
            rDispense_Pump_RPM_Cmd := arrU[0];
            rDispense_Mass_Flow_mg_s := rBeadTargetArea_mm2 * rFilt_TCP_Vel_mm_s * (rAdhesiveDensity_g_cm3 * 1.0);
            rTotalAdhesiveDispensed_mg := rTotalAdhesiveDispensed_mg + (rDispense_Mass_Flow_mg_s * (UDINT_TO_REAL(udiCycleTime_us) * 1.0E-6));
        ELSE
            (* Anti-drool suckback: momentarily close valve and reverse pump *)
            rDispense_Valve_Open_Pct := 0.0;
            rDispense_Pump_RPM_Cmd := -5.0;
            rDispense_Mass_Flow_mg_s := 0.0;
        END_IF;

        (* End-of-track dispensing completion check *)
        IF udiStateTimer_us >= 6500000 THEN (* 6.5s dispensing cycle per pack floor *)
            rDispense_Valve_Open_Pct := 0.0;
            rDispense_Pump_RPM_Cmd := 0.0;
            rDispense_Mass_Flow_mg_s := 0.0;
            nPackML_State := 7; (* Transition to CELL_INSERTION_PRESS *)
        END_IF;

    7: (* STATE_07_CELL_INSERTION_PRESS *)
        (* Controlled servo-mechanical press compacts cells into wet adhesive to target bond-line thickness (BLT) *)
        bSystemReady := FALSE;
        bCycleActive := TRUE;
        rServo_Press_Target_Force_kN := 14.5; (* 14.5 kN total compaction force *)

        IF (rCell_Press_Force_Actual_kN >= 13.8) AND (rCell_Press_Force_Actual_kN <= 15.2) THEN
            IF udiSubStepTimer_us >= 2500000 THEN (* 2.5s compaction hold dwell *)
                rServo_Press_Target_Force_kN := 0.0;
                nPackML_State := 8; (* Transition to OPTICAL_ALIGNMENT *)
            END_IF;
        ELSE
            udiSubStepTimer_us := 0;
        END_IF;

    8: (* STATE_08_OPTICAL_ALIGNMENT *)
        (* High-resolution fiducial vision check of busbar bridge tabs relative to cell terminals *)
        bSystemReady := FALSE;
        bCycleActive := TRUE;

        IF udiStateTimer_us >= 800000 THEN (* 800ms vision processing dwell *)
            IF (rWeld_Joint_Gap_um <= 80.0) AND (ABS(rWeld_Joint_Offset_Y_um) <= 100.0) THEN
                nPackML_State := 9; (* Transition to LASER_WELD *)
            ELSE
                nPackML_State := 1; (* Joint misalignment abort *)
            END_IF;
        END_IF;

    9: (* STATE_09_LASER_WELD *)
        (* High-brightness 1070nm Fiber Laser Wobble Welding with 2oo3 Pyrometer Closed-Loop Control *)
        bSystemReady := FALSE;
        bCycleActive := TRUE;

        IF nSubStep = 0 THEN
            (* Step 0: Shielding Gas Pre-Purge & Motorized Shutter Opening *)
            bShielding_Gas_Solenoid_Cmd := TRUE;
            bLaser_Shutter_Open_Cmd := TRUE;
            IF (rShielding_Gas_Flow_l_min >= 15.0) AND (udiSubStepTimer_us >= 400000) THEN
                nSubStep := 1;
                udiSubStepTimer_us := 0;
            END_IF;
        ELSIF nSubStep = 1 THEN
            (* Step 1: Laser Emission Ramp & Wobble Oscillation Activation *)
            bLaser_Emission_Enable := TRUE;
            (* MPC optimizes arrU[2] (laser power setpoint) and arrU[3] (wobble frequency) *)
            rLaser_Power_Setpoint_W := arrU[2];
            rLaser_Wobble_Freq_Cmd_Hz := arrU[3];
            rLaser_Wobble_Amplitude_um := 1250.0; (* 1.25 mm circular wobble amplitude *)

            (* Integrate delivered laser optical energy *)
            rTotalLaserEnergyDelivered_kJ := rTotalLaserEnergyDelivered_kJ + ((rLaser_Power_Setpoint_W * (UDINT_TO_REAL(udiCycleTime_us) * 1.0E-6)) * 1.0E-3);

            (* Weld segment duration: 180ms per individual busbar joint *)
            IF udiSubStepTimer_us >= 180000 THEN
                bLaser_Emission_Enable := FALSE;
                rLaser_Power_Setpoint_W := 0.0;
                nSubStep := 2;
                udiSubStepTimer_us := 0;
            END_IF;
        ELSIF nSubStep = 2 THEN
            (* Step 2: Index to Next Busbar in Pack Matrix (Total 192 busbar interconnects) *)
            IF udiBusbarWeldIndex < 192 THEN
                udiBusbarWeldIndex := udiBusbarWeldIndex + 1;
                IF udiSubStepTimer_us >= 50000 THEN (* 50ms galvo reposition time *)
                    nSubStep := 1; (* Repeat weld on next busbar *)
                    udiSubStepTimer_us := 0;
                END_IF;
            ELSE
                (* All 192 busbar interconnects completed *)
                bLaser_Shutter_Open_Cmd := FALSE;
                nSubStep := 3;
                udiSubStepTimer_us := 0;
            END_IF;
        ELSIF nSubStep = 3 THEN
            (* Step 3: Laser welding array finalized *)
            IF udiSubStepTimer_us >= 100000 THEN
                nPackML_State := 10; (* Transition to COOL_DOWN_QUENCH *)
            END_IF;
        END_IF;

    10: (* STATE_10_COOL_DOWN_QUENCH *)
        (* Post-weld inert gas blanket maintains weld brightness and accelerates thermal decay *)
        bSystemReady := FALSE;
        bCycleActive := TRUE;
        bLaser_Emission_Enable := FALSE;
        bLaser_Shutter_Open_Cmd := FALSE;
        bShielding_Gas_Solenoid_Cmd := TRUE;

        udiCoolDownTimer_us := udiCoolDownTimer_us + udiCycleTime_us;
        IF (udiCoolDownTimer_us >= 1500000) AND (rMeltPool_Voted_Temp_degC <= 90.0) THEN
            bShielding_Gas_Solenoid_Cmd := FALSE;
            udiCoolDownTimer_us := 0;
            nPackML_State := 11; (* Transition to QA_OPTICAL_CHECK *)
        END_IF;

    11: (* STATE_11_QA_OPTICAL_CHECK *)
        (* Post-process weld bead topography inspection, surface porosity, and underfill verification *)
        bSystemReady := FALSE;
        bCycleActive := TRUE;

        IF udiStateTimer_us >= 1000000 THEN (* 1.0s optical quality inspection dwell *)
            IF (rEstimated_Weld_Depth_um >= 380.0) AND (rEstimated_Weld_Depth_um <= 550.0) THEN
                udiGoodPacksCount := udiGoodPacksCount + 1;
                nPackML_State := 12; (* Transition to CYCLE_COMPLETE_TRANSFER *)
            ELSE
                udiRejectedPacksCount := udiRejectedPacksCount + 1;
                nPackML_State := 1; (* Rejection abort *)
            END_IF;
        END_IF;

    12: (* STATE_12_CYCLE_COMPLETE_TRANSFER *)
        (* Cycle successful: unclamp battery pack, publish telemetry, signal handling robot *)
        bSystemReady := TRUE;
        bCycleActive := FALSE;
        bCycleDone := TRUE;
        bLaser_Emission_Enable := FALSE;
        bLaser_Shutter_Open_Cmd := FALSE;
        rDispense_Pump_RPM_Cmd := 0.0;
        rDispense_Valve_Open_Pct := 0.0;
        rLaser_Power_Setpoint_W := 0.0;

        IF udiStateTimer_us >= 500000 THEN (* 500ms handshake transmission dwell *)
            nPackML_State := 1; (* Return to STOPPED_STANDBY for next pack *)
        END_IF;

    ELSE
        (* Failsafe unknown state fallback *)
        nPackML_State := 0;
END_CASE;

(* Update PackML Current State Output *)
nPackML_CurrentState := nPackML_State;
"""
    code_blocks.append(phase5)

    # -------------------------------------------------------------------------
    # 8. PHASE 6: ISA-18.2 MULTI-TIER ALARMS WITH DEADBAND HYSTERESIS
    # -------------------------------------------------------------------------
    phase6 = """
(* ==================================================================================================================== *)
(* PHASE 6: ISA-18.2 MULTI-TIERED ALARM HIERARCHY WITH DEADBAND HYSTERESIS                                              *)
(* ==================================================================================================================== *)
(*
  Implements 4-tier alarming: High-High (HH), High (H), Low (L), Low-Low (LL).
  Incorporates dedicated deadband hysteresis resets:
    - Adhesive Dosing Pressure: Deadband = 2.5 bar
    - Melt Pool Pyrometer Temperature: Deadband = 5.0 deg C
    - Shielding Gas Mass Flow: Deadband = 1.0 l/min
    - Laser Back-Reflection Optical Power: Deadband = 15.0 W
    - Galvo Cover Slide Thermal Sensor: Deadband = 2.0 deg C
*)

(* 1. Adhesive Dosing Pressure Alarms *)
(* High-High Trip: 180.0 bar *)
IF rFilt_Pressure_bar >= rPress_Trip_HH_bar THEN
    bAlarm_Press_HH := TRUE;
ELSIF rFilt_Pressure_bar <= (rPress_Trip_HH_bar - rPress_Deadband_bar) THEN
    bAlarm_Press_HH := FALSE;
END_IF;

(* High Warning: 145.0 bar *)
IF rFilt_Pressure_bar >= rPress_Warn_H_bar THEN
    bAlarm_Press_H := TRUE;
ELSIF rFilt_Pressure_bar <= (rPress_Warn_H_bar - rPress_Deadband_bar) THEN
    bAlarm_Press_H := FALSE;
END_IF;

(* Low Warning: 45.0 bar *)
IF (nPackML_State = 6) AND (rFilt_Pressure_bar <= rPress_Warn_L_bar) THEN
    bAlarm_Press_L := TRUE;
ELSIF rFilt_Pressure_bar >= (rPress_Warn_L_bar + rPress_Deadband_bar) THEN
    bAlarm_Press_L := FALSE;
END_IF;

(* Low-Low Trip: 20.0 bar *)
IF (nPackML_State = 6) AND (rFilt_Pressure_bar <= rPress_Trip_LL_bar) THEN
    bAlarm_Press_LL := TRUE;
ELSIF rFilt_Pressure_bar >= (rPress_Trip_LL_bar + rPress_Deadband_bar) THEN
    bAlarm_Press_LL := FALSE;
END_IF;

(* 2. Melt Pool Pyrometer Temperature Alarms (Evaluated only during active laser welding) *)
IF (nPackML_State = 9) AND bLaser_Emission_Enable THEN
    (* High-High Trip: 1650.0 deg C (Risk of excessive copper vaporization & spatters) *)
    IF rMeltPool_Voted_Temp_degC >= rPyro_Trip_HH_degC THEN
        bAlarm_Pyro_HH := TRUE;
    ELSIF rMeltPool_Voted_Temp_degC <= (rPyro_Trip_HH_degC - rPyro_Deadband_degC) THEN
        bAlarm_Pyro_HH := FALSE;
    END_IF;

    (* High Warning: 1480.0 deg C *)
    IF rMeltPool_Voted_Temp_degC >= rPyro_Warn_H_degC THEN
        bAlarm_Pyro_H := TRUE;
    ELSIF rMeltPool_Voted_Temp_degC <= (rPyro_Warn_H_degC - rPyro_Deadband_degC) THEN
        bAlarm_Pyro_H := FALSE;
    END_IF;

    (* Low Warning: 950.0 deg C (Lack of penetration risk) *)
    IF rMeltPool_Voted_Temp_degC <= rPyro_Warn_L_degC THEN
        bAlarm_Pyro_L := TRUE;
    ELSIF rMeltPool_Voted_Temp_degC >= (rPyro_Warn_L_degC + rPyro_Deadband_degC) THEN
        bAlarm_Pyro_L := FALSE;
    END_IF;

    (* Low-Low Trip: 780.0 deg C (Complete loss of keyhole coupling) *)
    IF rMeltPool_Voted_Temp_degC <= rPyro_Trip_LL_degC THEN
        bAlarm_Pyro_LL := TRUE;
    ELSIF rMeltPool_Voted_Temp_degC >= (rPyro_Trip_LL_degC + rPyro_Deadband_degC) THEN
        bAlarm_Pyro_LL := FALSE;
    END_IF;
ELSE
    bAlarm_Pyro_HH := FALSE;
    bAlarm_Pyro_H := FALSE;
    bAlarm_Pyro_L := FALSE;
    bAlarm_Pyro_LL := FALSE;
END_IF;

(* 3. Shielding Gas Flow Alarms *)
IF bShielding_Gas_Solenoid_Cmd THEN
    (* Low-Low Trip: 8.0 l/min *)
    IF rShielding_Gas_Flow_l_min <= rGasFlow_Trip_LL_l_min THEN
        bAlarm_GasFlow_LL := TRUE;
    ELSIF rShielding_Gas_Flow_l_min >= (rGasFlow_Trip_LL_l_min + rGasFlow_Deadband_l_min) THEN
        bAlarm_GasFlow_LL := FALSE;
    END_IF;

    (* Low Warning: 14.0 l/min *)
    IF rShielding_Gas_Flow_l_min <= rGasFlow_Warn_L_l_min THEN
        bAlarm_GasFlow_L := TRUE;
    ELSIF rShielding_Gas_Flow_l_min >= (rGasFlow_Warn_L_l_min + rGasFlow_Deadband_l_min) THEN
        bAlarm_GasFlow_L := FALSE;
    END_IF;
ELSE
    bAlarm_GasFlow_LL := FALSE;
    bAlarm_GasFlow_L := FALSE;
END_IF;

(* 4. Laser Back-Reflection Optical Power Alarms *)
(* High-High Trip: 450.0 W (Critical protection against fiber core destruction) *)
IF rLaser_BackReflection_Power_W >= rBackReflect_Trip_HH_W THEN
    bAlarm_BackReflect_HH := TRUE;
ELSIF rLaser_BackReflection_Power_W <= (rBackReflect_Trip_HH_W - rBackReflect_Deadband_W) THEN
    bAlarm_BackReflect_HH := FALSE;
END_IF;

(* High Warning: 280.0 W *)
IF rLaser_BackReflection_Power_W >= rBackReflect_Warn_H_W THEN
    bAlarm_BackReflect_H := TRUE;
ELSIF rLaser_BackReflection_Power_W <= (rBackReflect_Warn_H_W - rBackReflect_Deadband_W) THEN
    bAlarm_BackReflect_H := FALSE;
END_IF;

(* 5. Galvo Protective Quartz Cover Slide Temperature Alarms *)
(* High-High Trip: 70.0 deg C (Cover slide thermal stress / severe debris contamination) *)
IF rLaser_Optic_CoverSlide_Temp_degC >= rCoverSlide_Trip_HH_degC THEN
    bAlarm_CoverSlide_HH := TRUE;
ELSIF rLaser_Optic_CoverSlide_Temp_degC <= (rCoverSlide_Trip_HH_degC - rCoverSlide_Deadband_degC) THEN
    bAlarm_CoverSlide_HH := FALSE;
END_IF;

(* High Warning: 55.0 deg C *)
IF rLaser_Optic_CoverSlide_Temp_degC >= rCoverSlide_Warn_H_degC THEN
    bAlarm_CoverSlide_H := TRUE;
ELSIF rLaser_Optic_CoverSlide_Temp_degC <= (rCoverSlide_Warn_H_degC - rCoverSlide_Deadband_degC) THEN
    bAlarm_CoverSlide_H := FALSE;
END_IF;

(* Collective Error and Warning Status Aggregation *)
bErrorActive := bAlarm_Press_HH OR bAlarm_Press_LL OR bAlarm_Pyro_HH OR bAlarm_Pyro_LL
             OR bAlarm_GasFlow_LL OR bAlarm_BackReflect_HH OR bAlarm_CoverSlide_HH
             OR (nVotingMode = 5) OR (NOT bEmergencyStop_Ok);

bWarningActive := bAlarm_Press_H OR bAlarm_Press_L OR bAlarm_Pyro_H OR bAlarm_Pyro_L
               OR bAlarm_GasFlow_L OR bAlarm_BackReflect_H OR bAlarm_CoverSlide_H
               OR (nVotingMode >= 1 AND nVotingMode <= 4);

(* Automatic Failsafe Trip Interlocking *)
IF bErrorActive THEN
    bLaser_Emission_Enable := FALSE;
    bLaser_Shutter_Open_Cmd := FALSE;
    rLaser_Power_Setpoint_W := 0.0;
    rDispense_Pump_RPM_Cmd := 0.0;
    rDispense_Valve_Open_Pct := 0.0;
END_IF;
"""
    code_blocks.append(phase6)

    # -------------------------------------------------------------------------
    # 9. PHASE 7: BIT-PACKED STATUS WORDS & ACTUATOR MAPPING
    # -------------------------------------------------------------------------
    phase7 = """
(* ==================================================================================================================== *)
(* PHASE 7: 32-BIT BIT-PACKED STATUS WORDS & ACTUATOR HARDWARE SUPERVISION                                              *)
(* ==================================================================================================================== *)
(*
  Packs discrete boolean states, alarms, and diagnostics into standardized 32-bit DWORD words for fieldbus transmission.
  - dwPackML_StatusWord: PackML machine state bitmask & readiness
  - dwAlarmWord1_TripHH: High-High critical trip bitmask
  - dwAlarmWord2_WarningH: High warning advisory bitmask
  - dwAlarmWord3_WarningL: Low warning advisory bitmask
  - dwAlarmWord4_TripLL: Low-Low critical trip bitmask
  - dwDiagnosticsWord: TMR voting degradation status & sensor validity
*)

(* Reset Alarm Words *)
dwAlarmWord1_TripHH   := 16#00000000;
dwAlarmWord2_WarningH := 16#00000000;
dwAlarmWord3_WarningL := 16#00000000;
dwAlarmWord4_TripLL   := 16#00000000;
dwDiagnosticsWord     := 16#00000000;
dwPackML_StatusWord   := 16#00000000;

(* Pack High-High Critical Trips (dwAlarmWord1_TripHH) *)
IF bAlarm_Press_HH         THEN dwAlarmWord1_TripHH := dwAlarmWord1_TripHH OR 16#00000001; END_IF;
IF bAlarm_Pyro_HH          THEN dwAlarmWord1_TripHH := dwAlarmWord1_TripHH OR 16#00000002; END_IF;
IF bAlarm_BackReflect_HH   THEN dwAlarmWord1_TripHH := dwAlarmWord1_TripHH OR 16#00000004; END_IF;
IF bAlarm_CoverSlide_HH    THEN dwAlarmWord1_TripHH := dwAlarmWord1_TripHH OR 16#00000008; END_IF;
IF (nVotingMode = 5)       THEN dwAlarmWord1_TripHH := dwAlarmWord1_TripHH OR 16#00000010; END_IF;
IF NOT bEmergencyStop_Ok   THEN dwAlarmWord1_TripHH := dwAlarmWord1_TripHH OR 16#00000020; END_IF;

(* Pack High Warnings (dwAlarmWord2_WarningH) *)
IF bAlarm_Press_H          THEN dwAlarmWord2_WarningH := dwAlarmWord2_WarningH OR 16#00000001; END_IF;
IF bAlarm_Pyro_H           THEN dwAlarmWord2_WarningH := dwAlarmWord2_WarningH OR 16#00000002; END_IF;
IF bAlarm_BackReflect_H    THEN dwAlarmWord2_WarningH := dwAlarmWord2_WarningH OR 16#00000004; END_IF;
IF bAlarm_CoverSlide_H     THEN dwAlarmWord2_WarningH := dwAlarmWord2_WarningH OR 16#00000008; END_IF;

(* Pack Low Warnings (dwAlarmWord3_WarningL) *)
IF bAlarm_Press_L          THEN dwAlarmWord3_WarningL := dwAlarmWord3_WarningL OR 16#00000001; END_IF;
IF bAlarm_Pyro_L           THEN dwAlarmWord3_WarningL := dwAlarmWord3_WarningL OR 16#00000002; END_IF;
IF bAlarm_GasFlow_L        THEN dwAlarmWord3_WarningL := dwAlarmWord3_WarningL OR 16#00000004; END_IF;

(* Pack Low-Low Critical Trips (dwAlarmWord4_TripLL) *)
IF bAlarm_Press_LL         THEN dwAlarmWord4_TripLL := dwAlarmWord4_TripLL OR 16#00000001; END_IF;
IF bAlarm_Pyro_LL          THEN dwAlarmWord4_TripLL := dwAlarmWord4_TripLL OR 16#00000002; END_IF;
IF bAlarm_GasFlow_LL       THEN dwAlarmWord4_TripLL := dwAlarmWord4_TripLL OR 16#00000004; END_IF;

(* Pack Diagnostics Word (dwDiagnosticsWord) *)
IF bChA_Valid              THEN dwDiagnosticsWord := dwDiagnosticsWord OR 16#00000001; END_IF;
IF bChB_Valid              THEN dwDiagnosticsWord := dwDiagnosticsWord OR 16#00000002; END_IF;
IF bChC_Valid              THEN dwDiagnosticsWord := dwDiagnosticsWord OR 16#00000004; END_IF;
IF bFault_ChA              THEN dwDiagnosticsWord := dwDiagnosticsWord OR 16#00000008; END_IF;
IF bFault_ChB              THEN dwDiagnosticsWord := dwDiagnosticsWord OR 16#00000010; END_IF;
IF bFault_ChC              THEN dwDiagnosticsWord := dwDiagnosticsWord OR 16#00000020; END_IF;
IF (nVotingMode = 0)       THEN dwDiagnosticsWord := dwDiagnosticsWord OR 16#00000100; END_IF; (* Triplex 2oo3 *)
IF (nVotingMode >= 1 AND nVotingMode <= 3) THEN dwDiagnosticsWord := dwDiagnosticsWord OR 16#00000200; END_IF; (* Duplex 1oo2 *)
IF (nVotingMode = 4)       THEN dwDiagnosticsWord := dwDiagnosticsWord OR 16#00000400; END_IF; (* Simplex 1oo1 *)

(* Pack PackML Status Word (dwPackML_StatusWord) *)
IF bSystemReady            THEN dwPackML_StatusWord := dwPackML_StatusWord OR 16#00000001; END_IF;
IF bCycleActive            THEN dwPackML_StatusWord := dwPackML_StatusWord OR 16#00000002; END_IF;
IF bCycleDone              THEN dwPackML_StatusWord := dwPackML_StatusWord OR 16#00000004; END_IF;
IF bErrorActive            THEN dwPackML_StatusWord := dwPackML_StatusWord OR 16#00000008; END_IF;
IF bWarningActive          THEN dwPackML_StatusWord := dwPackML_StatusWord OR 16#00000010; END_IF;
IF bLaser_Emission_Enable  THEN dwPackML_StatusWord := dwPackML_StatusWord OR 16#00000020; END_IF;
IF bLaser_Shutter_Open_Cmd THEN dwPackML_StatusWord := dwPackML_StatusWord OR 16#00000040; END_IF;

(* Pack Active PackML State Byte into Upper Word *)
dwPackML_StatusWord := dwPackML_StatusWord OR SHL(INT_TO_DWORD(nPackML_State), 16);

END_FUNCTION_BLOCK
"""
    code_blocks.append(phase7)

    return "".join(code_blocks)

if __name__ == "__main__":
    iec_st = build_iec_code()
    print(f"Total IEC ST length: {len(iec_st)} characters")

    user_prompt = """You are Lumina's Elite Synthetic Data Architect for IEC 61131-3 Programmable Logic Controllers (V7 Max-Persona: 75+ years Principal Automation Fellow & Cyber-Physical Systems Chair).

### ASSIGNED COMMERCIAL INDUSTRIAL DOMAIN:
- Sector: Automotive & Commercial Vehicles (EV Manufacturing)
- Specific System: Automated EV Battery Pack Cell-to-Pack (CTP) Structural Thermal Adhesive Dispensing & 1070nm Fiber Laser Busbar Wobble Welding Cell
- Target Function Block: `FB_Automotive_EV_BatteryPack_LaserWeldingDispense`

### MANDATORY TECHNICAL REQUIREMENTS:
1. **Mathematical Rigor**:
   - 4x4 Discrete State-Space Matrices (A, B, C, D) for 6-axis robot TCP trajectory velocity feedforward and dispensing volumetric rate: x_{k+1} = A*x_k + B*u_k.
   - Receding-horizon Model Predictive Control (MPC) quadratic cost approximation (Q state error penalty, R dispensing pressure actuator penalty, P terminal cost).
   - 2oo3 (Two-out-of-Three) Triple Modular Redundant (TMR) voting logic on laser melt pool pyrometer temperature (Channel A, B, C) with 500ms discrepancy timer.
   - ISA-18.2 multi-tiered alarm management (HH, H, L, LL with 2.5 bar / 5.0 deg C deadband hysteresis).
   - 12-stage PackML-compatible Finite State Machine (CASE eState OF 0..12 END_CASE) covering PURGE, PRE_HEATING, SCAN_TRAJECTORY, DISPENSE_BEAD, LASER_WELD, COOL_DOWN, QA_OPTICAL_CHECK, etc.
2. **SI Physical Units**:
   - Every analog variable in VAR_INPUT, VAR_OUTPUT, and VAR MUST have bracketed physical engineering units in comments: `[bar]`, `[deg C]`, `[mm/s]`, `[mg/s]`, `[W]`, `[um]`, `[ms]`, `[%]`.
3. **Parity & Syntax**:
   - 100% exact parity: Every IF must have END_IF;, every CASE must have END_CASE;, every FOR must have END_FOR;.
   - First line: `FUNCTION_BLOCK FB_Automotive_EV_BatteryPack_LaserWeldingDispense`
   - Last line: `END_FUNCTION_BLOCK`
   - Triple backticks with `iec-st`: ```iec-st
4. **Length**:
   - Target exhaustive industrial code: 45,000 to 75,000+ characters. Zero truncation, zero placeholders.
5. **Execution & Persistence**:
   - Generate the code, construct the dataset JSON object with `messages: [{"role": "user", "content": "..."}, {"role": "assistant", "content": "```iec-st\\n...\\n```"}]`.
   - Save to `data/swarm_raw/agent_<uuid>.json` using Python in `run_command`.
   - Validate with `python validate_iec.py <filename>`. Ensure 0 errors.
   - Report completion with exact filename, character count, and parity validation status."""

    assistant_content = f"```iec-st\n{iec_st}\n```"

    record = {
        "messages": [
            {"role": "user", "content": user_prompt},
            {"role": "assistant", "content": assistant_content}
        ]
    }

    os.makedirs("data/swarm_raw", exist_ok=True)
    agent_id = uuid.uuid4().hex[:8]
    filename = f"data/swarm_raw/agent_{agent_id}.json"

    with open(filename, "w", encoding="utf-8") as f:
        json.dump(record, f, ensure_ascii=False, indent=2)

    print(f"Dataset JSON successfully saved to {filename}")
