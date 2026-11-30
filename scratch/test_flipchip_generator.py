# -*- coding: utf-8 -*-
"""
Generator script for FB_Semiconductor_FlipChip_SubmicronDieBonder
Sector: Electronics & Semiconductor Packaging
System: Automated Sub-Micron Precision Flip-Chip Die Bonder with Multi-Axis Direct-Drive Voice Coil Bond Head (0.1 um resolution),
        8-Channel Thermal Compression Heater (0-450 deg C, 150 deg C/s ramp), Dual-Field Machine Vision Sub-Pixel Feature Alignment,
        Dynamic Bond Force Closed-Loop Regulation (0.5 N to 250 N with Piezo Load Cell), and Inert Formic Acid / Nitrogen Reducing Atmosphere Chamber.
"""

import sys
import os
import json
import uuid
from pathlib import Path

def generate_iec_st():
    parts = []

    # =========================================================================
    # 1. HEADER & SYSTEM DOCUMENTATION
    # =========================================================================
    header = """FUNCTION_BLOCK FB_Semiconductor_FlipChip_SubmicronDieBonder
(*
 ====================================================================================================================
  CYBER-PHYSICAL SYSTEM ARCHITECTURAL SPECIFICATION & PRODUCTION BENCHMARK
 ====================================================================================================================
  Domain:        Electronics & Semiconductor Packaging
  System:        Automated Sub-Micron Precision Thermal Compression Flip-Chip Die Bonder (TCB)
  Target Module: Multi-Axis Direct-Drive Voice Coil Bond Head (0.1 um / 100 nm resolution),
                 8-Channel Ceramic Pulse Heater (0 - 450 [deg C], 150 [deg C/s] ramp rate),
                 Dual-Field Machine Vision Sub-Pixel Feature Alignment (Affine/Homography Compensation),
                 Dynamic Closed-Loop Bond Force Regulation (0.5 [N] to 250 [N] via Triplex Piezo Load Cells),
                 Inert Formic Acid (HCOOH) / Nitrogen (N2) Reducing Atmosphere Process Chamber.
  Author:        Lumina Advanced Automation Systems — Principal Cyber-Physical Systems Fellow (V7 Persona)
  Standard:      IEC 61131-3 (Structured Text), PackML / TR88.00.02, ANSI/ISA-18.2 Alarm Management
 ====================================================================================================================
  MATHEMATICAL FOUNDATIONS & FIRST-PRINCIPLES CYBER-PHYSICAL FORMULATIONS:

  1. DYNAMIC ELECTROMECHANICAL VOICE COIL ACTUATION (LORENTZ DIRECT DRIVE):
     The vertical Z-axis bond head is propelled by a moving-magnet direct-drive voice coil actuator (VCA):
       F_vca(t) = K_f * I_vca(t)
       m_head * d2z/dt2 + c_damping * dz/dt + F_contact(z, z_sub) = F_vca(t) - m_head * g
     where:
       m_head       = 2.450 [kg] total moving assembly mass including multi-channel heater collet
       K_f          = 42.50 [N/A] Voice Coil Motor Force Constant
       c_damping    = 18.20 [N*s/m] air-bearing viscous damping coefficient
       F_contact    = piecewise dynamic contact force: 0 when z < z_sub; k_bump * (z - z_sub) when in contact.

  2. FIRST-PRINCIPLES 4x4 DISCRETE STATE-SPACE OBSERVER (x[k+1] = A*x[k] + B*u[k]):
     State Vector x[k] in R^4:
       x_1 [um]      : Bond head vertical standoff displacement above substrate reference
       x_2 [um/ms]   : Bond head vertical velocity (1 [um/ms] = 1 [mm/s])
       x_3 [deg C]   : Silicon die micro-bump interface thermal junction temperature
       x_4 [um]      : Cumulative plastic collapse deformation of eutectic micro-bumps
     Input Vector u[k] in R^4:
       u_1 [A]       : Voice coil motor direct-drive current command
       u_2 [W]       : 8-Channel ceramic pulse heater electrical power command
       u_3 [N]       : Dynamic closed-loop bond force reference setpoint
       u_4 [sccm]    : Formic acid / N2 chamber reducing vapor mass flow rate
     Output Vector y[k] in R^4:
       y_1 [um]      : Voted laser interferometer displacement
       y_2 [N]       : Voted dynamic piezoelectric contact bond force
       y_3 [deg C]   : Voted dual-wavelength optical pyrometer interface temperature
       y_4 [um]      : Real-time observed micro-bump plastic collapse

  3. RECEDING-HORIZON MODEL PREDICTIVE CONTROL (MPC) WITH 5-STAGE PREDICTION HORIZON:
     Quadratic objective function unrolled over prediction horizon N = 5 (stages k = 0 .. 4):
       J = sum_{k=0}^{4} [ (x[k] - x_ref[k])^T * Q * (x[k] - x_ref[k]) + u[k]^T * R * u[k] ]
           + (x[5] - x_ref[5])^T * P * (x[5] - x_ref[5])
     Backward adjoint costate recursion:
       lambda[4] = P * (x[4] - x_ref[4])
       lambda[k] = Q * (x[k] - x_ref[k]) + A^T * lambda[k+1]   (for k = 3, 2, 1, 0)
     Control gradient evaluation & Projected Gradient Descent (PGD) with physical actuator clamping:
       g[k] = R * u[k] + B^T * lambda[k+1]
       u[k] := Clip( u[k] - alpha_pgd * g[k], u_min, u_max )
       Slew-rate limit: |u[k] - u_prev| <= Delta_u_max

  4. 2oo3 TRIPLE MODULAR REDUNDANCY (TMR) ARCHITECTURE:
     Implemented across three critical sensor groups:
       - Triplex Dynamic Piezoelectric Bond Force Sensors (Ch A, Ch B, Ch C) [N]
       - Triplex Dual-Wavelength High-Speed Optical Pyrometers (Ch A, Ch B, Ch C) [deg C]
       - Triplex Heterodyne Laser Interferometric Encoders (Ch A, Ch B, Ch C) [um]
     Features:
       - Pairwise discrepancy monitors (|A-B|, |B-C|, |C-A|) with independent integration timers.
       - Bumpless graceful degradation: Triplex (Median) -> Duplex (Average) -> Simplex (Single Healthy) -> Failsafe Trip.

  5. 12-STAGE DETERMINISTIC PRODUCTION PACKML FINITE STATE MACHINE:
       State 0  : STATE_IDLE_STANDBY
       State 1  : STATE_CHAMBER_PURGE (Formic acid vapor + N2 pre-purge, vacuum baseline < 15 [mbar])
       State 2  : STATE_COLLET_PICKUP_VAC (Die pickup collet vacuum verification, Delta_P > 650 [mbar])
       State 3  : STATE_VISION_ALIGN_CAL (Dual-field sub-pixel optical feature recognition, Affine homography)
       State 4  : STATE_SUBSTRATE_PREHEAT (Substrate stage chuck ramp to 160 [deg C] baseline)
       State 5  : STATE_RAPID_APPROACH (Voice coil direct-drive high-speed descent to standoff window 50 [um])
       State 6  : STATE_SOFT_LANDING (Touchdown detection threshold < 0.5 [N], contact debounce, damping)
       State 7  : STATE_FORCE_RAMP (Controlled dynamic bond force profile ramp from 0.5 [N] to setpoint)
       State 8  : STATE_EUTECTIC_PULSE (8-Channel thermal compression pulse ramp to 380-420 [deg C] at 150 [deg C/s])
       State 9  : STATE_SOLIDIFICATION_QUENCH (In-situ rapid active N2 quench cooling below solidus 217 [deg C])
       State 10 : STATE_COLLET_VAC_RELEASE (Collet positive N2 blow-off pulse, break surface stiction)
       State 11 : STATE_POST_BOND_INSPECT (Dual-interferometric coplanarity, post-bond residual tilt & BLT)
       State 12 : STATE_RETRACT_PURGE_COMPLETE (Z-axis safe retract to home, final chamber exhaust purge)
       State 99 : STATE_EMERGENCY_RETRACT_FAILSAFE (Piezo instantaneous unload, collet lift, safety interlocks)

  6. ANSI/ISA-18.2 MULTI-TIER ALARM MANAGEMENT & 32-BIT BIT-PACKED STATUS WORDS:
     Multi-tier alarm trips with symmetrical deadband hysteresis:
       - High-High (HH), High (H), Low (L), Low-Low (LL) trips on Force, Temperature, Tilt, Vacuum, and Gas Flow.
       - Fully packed 32-bit registers: dwStatusWord, dwAlarmWord1, dwAlarmWord2.
 ====================================================================================================================
*)
"""
    parts.append(header)

    # =========================================================================
    # 2. VAR_INPUT
    # =========================================================================
    var_input = """VAR_INPUT
    (* --- Master Automation & Supervisory Control Commands --- *)
    bEnable                             : BOOL;         (* Master Function Block Enable Command *)
    bStartCycle                         : BOOL;         (* Start Production Flip-Chip Bond Cycle Pulse *)
    bResetAlarms                        : BOOL;         (* Acknowledge and Clear Latched Alarms *)
    bEmergencyStop                      : BOOL;         (* Hardwired Category-4 Failsafe Emergency Stop [Active High] *)
    bInertGasPurgeEnable                : BOOL;         (* Enable Process Chamber Nitrogen Purge Cycle *)
    bFormicAcidEnable                   : BOOL;         (* Enable Formic Acid Reducing Vapor Injection *)
    bVacuumPickCommand                  : BOOL;         (* Manual / Automatic Collet Vacuum Pick Solenoid Command *)
    bBlowOffReleaseCommand              : BOOL;         (* Manual / Automatic Positive N2 Blow-Off Pulse Command *)
    bVisionAlignTrigger                 : BOOL;         (* Trigger Dual-Field Camera Sub-Pixel Optical Alignment *)
    bSimulateSensors                    : BOOL;         (* Internal Cyber-Physical Sensor Simulation Override Flag *)

    (* --- Triplex Piezoelectric Dynamic Bond Force Sensors (2oo3 TMR Group 1) --- *)
    rForce_Piezo_ChA_N                  : REAL;         (* Dynamic Bond Force Load Cell Channel A [N] *)
    rForce_Piezo_ChB_N                  : REAL;         (* Dynamic Bond Force Load Cell Channel B [N] *)
    rForce_Piezo_ChC_N                  : REAL;         (* Dynamic Bond Force Load Cell Channel C [N] *)

    (* --- Triplex High-Speed Dual-Wavelength Optical Pyrometers (2oo3 TMR Group 2) --- *)
    rTemp_Pyrometer_ChA_degC            : REAL;         (* High-Speed Die Interface Pyrometer Channel A [deg C] *)
    rTemp_Pyrometer_ChB_degC            : REAL;         (* High-Speed Die Interface Pyrometer Channel B [deg C] *)
    rTemp_Pyrometer_ChC_degC            : REAL;         (* High-Speed Die Interface Pyrometer Channel C [deg C] *)

    (* --- Triplex Heterodyne Laser Interferometric Encoders (2oo3 TMR Group 3) --- *)
    rLaser_Displacement_ChA_um          : REAL;         (* Bond Head Z-Axis Laser Displacement Channel A [um] *)
    rLaser_Displacement_ChB_um          : REAL;         (* Bond Head Z-Axis Laser Displacement Channel B [um] *)
    rLaser_Displacement_ChC_um          : REAL;         (* Bond Head Z-Axis Laser Displacement Channel C [um] *)

    (* --- 8-Channel Thermal Compression Heater Embedded Thermocouples --- *)
    rTemp_HeaterZone1_degC              : REAL;         (* Ceramic Heater Collet Zone 1 Temperature (Center) [deg C] *)
    rTemp_HeaterZone2_degC              : REAL;         (* Ceramic Heater Collet Zone 2 Temperature (North) [deg C] *)
    rTemp_HeaterZone3_degC              : REAL;         (* Ceramic Heater Collet Zone 3 Temperature (North-East) [deg C] *)
    rTemp_HeaterZone4_degC              : REAL;         (* Ceramic Heater Collet Zone 4 Temperature (East) [deg C] *)
    rTemp_HeaterZone5_degC              : REAL;         (* Ceramic Heater Collet Zone 5 Temperature (South-East) [deg C] *)
    rTemp_HeaterZone6_degC              : REAL;         (* Ceramic Heater Collet Zone 6 Temperature (South) [deg C] *)
    rTemp_HeaterZone7_degC              : REAL;         (* Ceramic Heater Collet Zone 7 Temperature (South-West) [deg C] *)
    rTemp_HeaterZone8_degC              : REAL;         (* Ceramic Heater Collet Zone 8 Temperature (West) [deg C] *)

    (* --- Substrate Pedestal & Chuck Environmental Sensors --- *)
    rTemp_SubstrateChuck_degC           : REAL;         (* Substrate Vacuum Chuck Pedestal Temperature [deg C] *)
    rVacuum_ColletTransducer_mbar       : REAL;         (* Pick-and-Place Collet Vacuum Sensor Pressure [mbar] *)
    rPressure_Chamber_mbar              : REAL;         (* Reducing Atmosphere Process Chamber Static Pressure [mbar] *)
    rFlow_N2_Purge_sccm                 : REAL;         (* Inert Nitrogen Shielding Gas Mass Flow Rate [sccm] *)
    rFlow_FormicAcid_sccm               : REAL;         (* Formic Acid (HCOOH) Reducing Vapor Mass Flow Rate [sccm] *)
    rConcentration_O2_ppm               : REAL;         (* Chamber Residual Trace Oxygen Concentration [ppm] *)

    (* --- Dual-Field Machine Vision Sub-Pixel Feature Alignment Feedback --- *)
    rVision_OffsetX_um                  : REAL;         (* Machine Vision Die-to-Substrate Offset in X-Axis [um] *)
    rVision_OffsetY_um                  : REAL;         (* Machine Vision Die-to-Substrate Offset in Y-Axis [um] *)
    rVision_OffsetTheta_mdeg            : REAL;         (* Machine Vision Die-to-Substrate Angular Offset [mdeg] *)
    bVision_AlignValid                  : BOOL;         (* Machine Vision Sub-Pixel Solution Validated Strobe *)

    (* --- Voice Coil Motor Direct-Drive Electrical Feedback --- *)
    rVCA_CurrentFeedback_A              : REAL;         (* Voice Coil Motor Amplifier Current Feedback [A] *)
    rVCA_CoilTemp_degC                  : REAL;         (* Voice Coil Winding Core Temperature [deg C] *)

    (* --- High-Mix Production Recipe Setpoint Parameters --- *)
    rRecipe_TargetBondForce_N           : REAL;         (* Recipe Programmed Steady-State Bond Force Setpoint [N] *)
    rRecipe_ForceRampRate_N_s           : REAL;         (* Recipe Dynamic Bond Force Ramp Rate [N/s] *)
    rRecipe_PeakTemp_degC               : REAL;         (* Recipe Eutectic Thermal Compression Peak Temperature [deg C] *)
    rRecipe_TempRampRate_degC_s         : REAL;         (* Recipe Peak Temperature Acceleration Ramp Rate [deg C/s] *)
    rRecipe_EutecticDwellTime_ms        : REAL;         (* Recipe Eutectic Liquidus Phase Dwell Duration [ms] *)
    rRecipe_TargetBLT_um                : REAL;         (* Recipe Target Bond Line Thickness (BLT) Dimension [um] *)
    rRecipe_MaxTiltTolerance_um         : REAL;         (* Recipe Permissible 4-Corner Die Coplanarity Tilt [um] *)
    rRecipe_QuenchTempThreshold_degC    : REAL;         (* Recipe Active Quench Completion Temperature [deg C] *)
    rScanTime_s                         : REAL;         (* PLC Deterministic Real-Time Task Scan Time Base [s] *)
END_VAR
"""
    parts.append(var_input)

    # =========================================================================
    # 3. VAR_OUTPUT
    # =========================================================================
    var_output = """VAR_OUTPUT
    (* --- Master Automation State & Handshake Outputs --- *)
    bReady                              : BOOL;         (* Bonder Subsystem Armed, Initialized and Ready for Cycle *)
    bBusy                               : BOOL;         (* Bonder Sequence Currently in Active Production Execution *)
    bCycleDone                          : BOOL;         (* High-Speed Single Die Bonding Cycle Completed Strobe *)
    bAlarmActive                        : BOOL;         (* Master Summary Process Alarm Trip Flag *)
    bEmergencyRetractActive             : BOOL;         (* Failsafe High-Speed Voice Coil Retract Active *)

    (* --- Direct-Drive Voice Coil Actuator & Motion Servo Commands --- *)
    rVCA_CurrentCommand_A               : REAL;         (* Voice Coil Motor Direct-Drive Current Command Output [A] *)
    rVCA_VelocityCommand_um_s           : REAL;         (* Voice Coil Closed-Loop Velocity Reference Command [um/s] *)
    rVCA_PositionTarget_um              : REAL;         (* Voice Coil Bond Head Target Z-Coordinate Position [um] *)

    (* --- 8-Channel Thermal Compression Pulse Heater Actuation Outputs --- *)
    rHeaterZonePower_W_01               : REAL;         (* Ceramic Pulse Heater Channel 1 Power Output [W] *)
    rHeaterZonePower_W_02               : REAL;         (* Ceramic Pulse Heater Channel 2 Power Output [W] *)
    rHeaterZonePower_W_03               : REAL;         (* Ceramic Pulse Heater Channel 3 Power Output [W] *)
    rHeaterZonePower_W_04               : REAL;         (* Ceramic Pulse Heater Channel 4 Power Output [W] *)
    rHeaterZonePower_W_05               : REAL;         (* Ceramic Pulse Heater Channel 5 Power Output [W] *)
    rHeaterZonePower_W_06               : REAL;         (* Ceramic Pulse Heater Channel 6 Power Output [W] *)
    rHeaterZonePower_W_07               : REAL;         (* Ceramic Pulse Heater Channel 7 Power Output [W] *)
    rHeaterZonePower_W_08               : REAL;         (* Ceramic Pulse Heater Channel 8 Power Output [W] *)
    rHeaterTotalPower_W                 : REAL;         (* Ceramic Pulse Heater Total Aggregate Power Output [W] *)
    rSubstrateChuckPower_W              : REAL;         (* Substrate Vacuum Chuck Pedestal Heating Power [W] *)

    (* --- Pneumatic, Atmosphere & Micro-Fluidic Solenoid Actuation --- *)
    bColletVacuumValve                  : BOOL;         (* Vacuum Pick Collet Solenoid Valve Command [Discrete] *)
    bColletBlowOffValve                 : BOOL;         (* Positive Nitrogen Die Blow-Off Solenoid Valve Command *)
    bQuenchGasValve                     : BOOL;         (* Active In-Situ Vortex N2 Rapid Quench Jet Solenoid Valve *)
    bChamberPurgeValve                  : BOOL;         (* Reducing Atmosphere N2 Main Purge Solenoid Valve *)
    bFormicAcidVaporValve               : BOOL;         (* Formic Acid Carrier Gas Injection Solenoid Valve *)
    bChamberExhaustValve                : BOOL;         (* Reducing Atmosphere Vacuum Exhaust Isolation Solenoid Valve *)

    (* --- Sub-Pixel Hexapod / Fine Motion Stage Alignment Corrections --- *)
    rStageCompensateX_um                : REAL;         (* Fine Piezo Stage X-Axis Translation Offset Command [um] *)
    rStageCompensateY_um                : REAL;         (* Fine Piezo Stage Y-Axis Translation Offset Command [um] *)
    rStageCompensateTheta_mdeg          : REAL;         (* Fine Piezo Stage Rotational Theta Offset Command [mdeg] *)

    (* --- Validated Cyber-Physical Metrology & TMR Voted Process Feedback --- *)
    rVoted_BondForce_N                  : REAL;         (* 2oo3 TMR Validated Dynamic Bond Contact Force [N] *)
    rVoted_InterfaceTemp_degC           : REAL;         (* 2oo3 TMR Validated Die-Substrate Junction Temperature [deg C] *)
    rVoted_HeadDisplacement_um          : REAL;         (* 2oo3 TMR Validated Bond Head Z-Displacement Position [um] *)
    rMeasured_BumpCollapse_um           : REAL;         (* Real-Time Solder Micro-Bump Plastic Collapse Dimension [um] *)
    rMeasured_BondLineThickness_um      : REAL;         (* Post-Bond In-Situ Final Bond Line Thickness (BLT) [um] *)
    rMeasured_ResidualTilt_um           : REAL;         (* Post-Bond In-Situ 4-Corner Die Coplanarity Residual Tilt [um] *)
    rCalculated_CycleTime_ms            : REAL;         (* Measured Total Production Cycle Execution Duration [ms] *)

    (* --- ANSI/ISA-18.2 Bit-Packed Status & Diagnostic Words --- *)
    dwStatusWord                        : DWORD;        (* 32-Bit Bit-Packed Subsystem Operation Status Word *)
    dwAlarmWord1                        : DWORD;        (* 32-Bit Bit-Packed Primary Process Limit Trip Alarm Word *)
    dwAlarmWord2                        : DWORD;        (* 32-Bit Bit-Packed Secondary Hardware & TMR Discrepancy Word *)
    nActiveState                        : INT;          (* Active Deterministic PackML FSM State Numeric Identifier *)
END_VAR
"""
    parts.append(var_output)

    # =========================================================================
    # 4. VAR (INTERNAL STATE MATRICES, MPC STRUCTURES, TIMERS, ALARMS)
    # =========================================================================
    var_internal = """VAR
    (* =========================================================================
       INTERNAL CYBER-PHYSICAL STATE-SPACE SYSTEM MATRICES (4x4 DISCRETE MODEL)
       x[k+1] = A * x[k] + B * u[k]
       y[k]   = C * x[k] + D * u[k]
       Sampling Period Ts = 0.001 [s] (1.00 [ms])
       ========================================================================= *)
    rMatA_11                            : REAL := 0.998412;     (* Position to Position Transition Factor *)
    rMatA_12                            : REAL := 0.000982;     (* Velocity to Position Integration Coupling *)
    rMatA_13                            : REAL := 0.000015;     (* Thermal Expansion to Position Cross-Coupling *)
    rMatA_14                            : REAL := -0.000120;    (* Solder Collapse to Position Geometric Coupling *)

    rMatA_21                            : REAL := -0.015240;    (* Contact Restoring Spring to Velocity Coupling *)
    rMatA_22                            : REAL := 0.978210;     (* Damping Deceleration Retention Factor *)
    rMatA_23                            : REAL := 0.000340;     (* Thermal Shock Velocity Disturbance *)
    rMatA_24                            : REAL := 0.002150;     (* Solder Yield Relaxation Velocity Feedback *)

    rMatA_31                            : REAL := 0.000045;     (* Bond Head Position Proximity Thermal Conductance *)
    rMatA_32                            : REAL := 0.000012;     (* Head Velocity Convective Air Displacement *)
    rMatA_33                            : REAL := 0.965400;     (* Thermal Dissipation & Interposer Heat Sink Factor *)
    rMatA_34                            : REAL := 0.001850;     (* Latent Heat of Fusion Micro-Bump Phase Change *)

    rMatA_41                            : REAL := 0.000085;     (* Head Displacement to Plastic Collapse Coupling *)
    rMatA_42                            : REAL := 0.000022;     (* Impact Momentum to Plastic Yield Factor *)
    rMatA_43                            : REAL := 0.003410;     (* Arrhenius Thermal Softening Collapse Coupling *)
    rMatA_44                            : REAL := 0.989200;     (* Visco-Plastic Deformation Retention Factor *)

    (* --- Input Transmission Matrix B (4x4) --- *)
    rMatB_11                            : REAL := 0.000854;     (* VCA Current to Position Acceleration Integral *)
    rMatB_12                            : REAL := 0.000005;     (* Pulse Heater Power to Thermal Expansion Offset *)
    rMatB_13                            : REAL := -0.000042;    (* Bond Force Setpoint Compliance Displacement *)
    rMatB_14                            : REAL := 0.000001;     (* Chamber Gas Flow Aerodynamic Buoyancy Effect *)

    rMatB_21                            : REAL := 0.173450;     (* VCA Current to Head Velocity Acceleration Gain *)
    rMatB_22                            : REAL := 0.000018;     (* Pulse Heater Power Thermal Acoustic Vibration *)
    rMatB_23                            : REAL := -0.012400;    (* Force Setpoint Dynamic Braking Gain *)
    rMatB_24                            : REAL := 0.000055;     (* Chamber Purge Flow Gas Drag Damping *)

    rMatB_31                            : REAL := 0.000120;     (* VCA Coil Ohmic Heat Conduction into Tooling *)
    rMatB_32                            : REAL := 0.245800;     (* 8-Channel Ceramic Pulse Heater Thermal Ramp Gain *)
    rMatB_33                            : REAL := 0.004500;     (* Bond Force Contact Thermal Conductance Enhancement *)
    rMatB_34                            : REAL := -0.018200;    (* Chamber Reducing Gas Forced Convection Cooling *)

    rMatB_41                            : REAL := 0.000210;     (* VCA Current Impact Plastic Yield Coefficient *)
    rMatB_42                            : REAL := 0.001950;     (* Pulse Heater Power to Solder Flow Softening *)
    rMatB_43                            : REAL := 0.008420;     (* Bond Force to Micro-Bump Compressive Plastic Flow *)
    rMatB_44                            : REAL := -0.000015;    (* Chamber Gas Pressure Back-Stress Resistance *)

    (* --- Output Observation Matrix C (4x4) --- *)
    rMatC_11                            : REAL := 1.000000;     (* State 1 to Laser Displacement Measurement *)
    rMatC_12                            : REAL := 0.000000;
    rMatC_13                            : REAL := 0.000000;
    rMatC_14                            : REAL := 0.000000;

    rMatC_21                            : REAL := 12.45000;     (* State 1 to Dynamic Contact Force Measurement *)
    rMatC_22                            : REAL := 0.850000;     (* State 2 to Dynamic Viscous Force Measurement *)
    rMatC_23                            : REAL := 0.015000;     (* State 3 to Thermal Stress Force Measurement *)
    rMatC_24                            : REAL := -12.4500;     (* State 4 Solder Collapse Force Relief *)

    rMatC_31                            : REAL := 0.000000;
    rMatC_32                            : REAL := 0.000000;
    rMatC_33                            : REAL := 1.000000;     (* State 3 to Optical Pyrometer Temperature *)
    rMatC_34                            : REAL := 0.000000;

    rMatC_41                            : REAL := 0.000000;
    rMatC_42                            : REAL := 0.000000;
    rMatC_43                            : REAL := 0.000000;
    rMatC_44                            : REAL := 1.000000;     (* State 4 to Real-Time Solder Collapse Metrology *)

    (* --- Direct Feedthrough Matrix D (4x4) --- *)
    rMatD_11                            : REAL := 0.000000;
    rMatD_12                            : REAL := 0.000000;
    rMatD_13                            : REAL := 0.000000;
    rMatD_14                            : REAL := 0.000000;

    rMatD_21                            : REAL := 0.045000;     (* VCA Direct Current Inertial Feedthrough to Piezo *)
    rMatD_22                            : REAL := 0.000000;
    rMatD_23                            : REAL := 0.000000;
    rMatD_24                            : REAL := 0.000000;

    rMatD_31                            : REAL := 0.000000;
    rMatD_32                            : REAL := 0.000000;
    rMatD_33                            : REAL := 0.000000;
    rMatD_34                            : REAL := 0.000000;

    rMatD_41                            : REAL := 0.000000;
    rMatD_42                            : REAL := 0.000000;
    rMatD_43                            : REAL := 0.000000;
    rMatD_44                            : REAL := 0.000000;

    (* --- Luenberger Cyber-Physical Observer Filter Gain Matrix L (4x4) --- *)
    rMatL_11                            : REAL := 0.285400;     (* Laser Innovation to State 1 Position Correction *)
    rMatL_12                            : REAL := 0.002150;     (* Force Innovation to State 1 Position Correction *)
    rMatL_13                            : REAL := 0.000010;     (* Pyrometer Innovation to State 1 Position Correction *)
    rMatL_14                            : REAL := -0.01540;     (* Collapse Innovation to State 1 Position Correction *)

    rMatL_21                            : REAL := 0.125000;     (* Laser Innovation to State 2 Velocity Correction *)
    rMatL_22                            : REAL := 0.045200;     (* Force Innovation to State 2 Velocity Correction *)
    rMatL_23                            : REAL := 0.000120;     (* Pyrometer Innovation to State 2 Velocity Correction *)
    rMatL_24                            : REAL := 0.003400;     (* Collapse Innovation to State 2 Velocity Correction *)

    rMatL_31                            : REAL := 0.000500;     (* Laser Innovation to State 3 Temperature Correction *)
    rMatL_32                            : REAL := 0.001850;     (* Force Innovation to State 3 Temperature Correction *)
    rMatL_33                            : REAL := 0.342100;     (* Pyrometer Innovation to State 3 Temperature Correction *)
    rMatL_34                            : REAL := 0.005100;     (* Collapse Innovation to State 3 Temperature Correction *)

    rMatL_41                            : REAL := -0.01250;     (* Laser Innovation to State 4 Collapse Correction *)
    rMatL_42                            : REAL := 0.008400;     (* Force Innovation to State 4 Collapse Correction *)
    rMatL_43                            : REAL := 0.004200;     (* Pyrometer Innovation to State 4 Collapse Correction *)
    rMatL_44                            : REAL := 0.395000;     (* Collapse Innovation to State 4 Collapse Correction *)

    (* --- Observer Internal Real-Time State & Prediction Vectors --- *)
    rX_est_1                            : REAL := 5000.00;      (* Filtered State 1: Head Standoff Position [um] *)
    rX_est_2                            : REAL := 0.000000;     (* Filtered State 2: Head Velocity [um/ms] *)
    rX_est_3                            : REAL := 25.00000;     (* Filtered State 3: Interface Temperature [deg C] *)
    rX_est_4                            : REAL := 0.000000;     (* Filtered State 4: Solder Plastic Collapse [um] *)

    rX_next_1                           : REAL := 5000.00;      (* A-Priori State 1 Propagation [um] *)
    rX_next_2                           : REAL := 0.000000;     (* A-Priori State 2 Propagation [um/ms] *)
    rX_next_3                           : REAL := 25.00000;     (* A-Priori State 3 Propagation [deg C] *)
    rX_next_4                           : REAL := 0.000000;     (* A-Priori State 4 Propagation [um] *)

    rY_est_1                            : REAL := 5000.00;      (* Observer Output Estimate 1: Displacement [um] *)
    rY_est_2                            : REAL := 0.000000;     (* Observer Output Estimate 2: Contact Force [N] *)
    rY_est_3                            : REAL := 25.00000;     (* Observer Output Estimate 3: Temperature [deg C] *)
    rY_est_4                            : REAL := 0.000000;     (* Observer Output Estimate 4: Collapse [um] *)

    rInnov_1                            : REAL := 0.000000;     (* Innovation Residual 1: Laser Displacement [um] *)
    rInnov_2                            : REAL := 0.000000;     (* Innovation Residual 2: Bond Contact Force [N] *)
    rInnov_3                            : REAL := 0.000000;     (* Innovation Residual 3: Interface Temp [deg C] *)
    rInnov_4                            : REAL := 0.000000;     (* Innovation Residual 4: Micro-Bump Collapse [um] *)

    (* =========================================================================
       MODEL PREDICTIVE CONTROL (MPC) RECURSIVE QUADRATIC OPTIMIZATION MATRICES
       Horizon N = 5 Stages (k = 0 .. 4)
       State Penalty Q, Actuator Penalty R, Terminal Cost P
       ========================================================================= *)
    rMatQ_11                            : REAL := 15.00000;     (* Penalty Weight on Position Standoff Tracking Error *)
    rMatQ_22                            : REAL := 2.500000;     (* Penalty Weight on Velocity Overshoot / Oscillation *)
    rMatQ_33                            : REAL := 8.000000;     (* Penalty Weight on Interface Temperature Tracking *)
    rMatQ_44                            : REAL := 25.00000;     (* Penalty Weight on Solder Bump Collapse Compliance *)

    rMatR_11                            : REAL := 0.450000;     (* Penalty on Voice Coil Motor Current Effort [1/A^2] *)
    rMatR_22                            : REAL := 0.002500;     (* Penalty on Ceramic Pulse Heater Power Rate [1/W^2] *)
    rMatR_33                            : REAL := 0.150000;     (* Penalty on Dynamic Bond Force Slew Rate [1/N^2] *)
    rMatR_44                            : REAL := 0.000100;     (* Penalty on Chamber Purge Mass Flow Energy [1/sccm^2] *)

    rMatP_11                            : REAL := 35.00000;     (* Terminal State Penalty on Position Terminal Error *)
    rMatP_22                            : REAL := 12.00000;     (* Terminal State Penalty on Residual Velocity Drift *)
    rMatP_33                            : REAL := 20.00000;     (* Terminal State Penalty on Terminal Thermal Deviation *)
    rMatP_44                            : REAL := 60.00000;     (* Terminal State Penalty on Terminal BLT Collapse Error *)

    rAlpha_PGD                          : REAL := 0.018500;     (* Projected Gradient Descent Numerical Step Size *)

    (* --- MPC Unrolled Trajectory State Predictions: x_pred[stage, state] --- *)
    rX_pred_0_1                         : REAL := 5000.00;
    rX_pred_0_2                         : REAL := 0.000000;
    rX_pred_0_3                         : REAL := 25.00000;
    rX_pred_0_4                         : REAL := 0.000000;

    rX_pred_1_1                         : REAL := 5000.00;
    rX_pred_1_2                         : REAL := 0.000000;
    rX_pred_1_3                         : REAL := 25.00000;
    rX_pred_1_4                         : REAL := 0.000000;

    rX_pred_2_1                         : REAL := 5000.00;
    rX_pred_2_2                         : REAL := 0.000000;
    rX_pred_2_3                         : REAL := 25.00000;
    rX_pred_2_4                         : REAL := 0.000000;

    rX_pred_3_1                         : REAL := 5000.00;
    rX_pred_3_2                         : REAL := 0.000000;
    rX_pred_3_3                         : REAL := 25.00000;
    rX_pred_3_4                         : REAL := 0.000000;

    rX_pred_4_1                         : REAL := 5000.00;
    rX_pred_4_2                         : REAL := 0.000000;
    rX_pred_4_3                         : REAL := 25.00000;
    rX_pred_4_4                         : REAL := 0.000000;

    (* --- MPC Target Reference Trajectory Vectors: x_ref[stage, state] --- *)
    rX_ref_0_1                          : REAL := 5000.00;
    rX_ref_0_2                          : REAL := 0.000000;
    rX_ref_0_3                          : REAL := 25.00000;
    rX_ref_0_4                          : REAL := 0.000000;

    rX_ref_1_1                          : REAL := 5000.00;
    rX_ref_1_2                          : REAL := 0.000000;
    rX_ref_1_3                          : REAL := 25.00000;
    rX_ref_1_4                          : REAL := 0.000000;

    rX_ref_2_1                          : REAL := 5000.00;
    rX_ref_2_2                          : REAL := 0.000000;
    rX_ref_2_3                          : REAL := 25.00000;
    rX_ref_2_4                          : REAL := 0.000000;

    rX_ref_3_1                          : REAL := 5000.00;
    rX_ref_3_2                          : REAL := 0.000000;
    rX_ref_3_3                          : REAL := 25.00000;
    rX_ref_3_4                          : REAL := 0.000000;

    rX_ref_4_1                          : REAL := 5000.00;
    rX_ref_4_2                          : REAL := 0.000000;
    rX_ref_4_3                          : REAL := 25.00000;
    rX_ref_4_4                          : REAL := 0.000000;

    (* --- MPC Unrolled Control Action Trajectories: u_mpc[stage, input] --- *)
    rU_mpc_0_1                          : REAL := 0.000000;     (* VCA Current [A] Stage 0 *)
    rU_mpc_0_2                          : REAL := 0.000000;     (* Heater Power [W] Stage 0 *)
    rU_mpc_0_3                          : REAL := 0.000000;     (* Bond Force [N] Stage 0 *)
    rU_mpc_0_4                          : REAL := 200.0000;     (* Gas Flow [sccm] Stage 0 *)

    rU_mpc_1_1                          : REAL := 0.000000;
    rU_mpc_1_2                          : REAL := 0.000000;
    rU_mpc_1_3                          : REAL := 0.000000;
    rU_mpc_1_4                          : REAL := 200.0000;

    rU_mpc_2_1                          : REAL := 0.000000;
    rU_mpc_2_2                          : REAL := 0.000000;
    rU_mpc_2_3                          : REAL := 0.000000;
    rU_mpc_2_4                          : REAL := 200.0000;

    rU_mpc_3_1                          : REAL := 0.000000;
    rU_mpc_3_2                          : REAL := 0.000000;
    rU_mpc_3_3                          : REAL := 0.000000;
    rU_mpc_3_4                          : REAL := 200.0000;

    rU_mpc_4_1                          : REAL := 0.000000;
    rU_mpc_4_2                          : REAL := 0.000000;
    rU_mpc_4_3                          : REAL := 0.000000;
    rU_mpc_4_4                          : REAL := 200.0000;

    (* --- MPC Backward Adjoint Costate Vectors: Lambda[stage, state] --- *)
    rLambda_4_1                         : REAL := 0.000000;
    rLambda_4_2                         : REAL := 0.000000;
    rLambda_4_3                         : REAL := 0.000000;
    rLambda_4_4                         : REAL := 0.000000;

    rLambda_3_1                         : REAL := 0.000000;
    rLambda_3_2                         : REAL := 0.000000;
    rLambda_3_3                         : REAL := 0.000000;
    rLambda_3_4                         : REAL := 0.000000;

    rLambda_2_1                         : REAL := 0.000000;
    rLambda_2_2                         : REAL := 0.000000;
    rLambda_2_3                         : REAL := 0.000000;
    rLambda_2_4                         : REAL := 0.000000;

    rLambda_1_1                         : REAL := 0.000000;
    rLambda_1_2                         : REAL := 0.000000;
    rLambda_1_3                         : REAL := 0.000000;
    rLambda_1_4                         : REAL := 0.000000;

    rLambda_0_1                         : REAL := 0.000000;
    rLambda_0_2                         : REAL := 0.000000;
    rLambda_0_3                         : REAL := 0.000000;
    rLambda_0_4                         : REAL := 0.000000;

    (* --- MPC Gradient Vectors: Grad[stage, input] --- *)
    rGrad_0_1                           : REAL := 0.000000;
    rGrad_0_2                           : REAL := 0.000000;
    rGrad_0_3                           : REAL := 0.000000;
    rGrad_0_4                           : REAL := 0.000000;

    (* --- Actuator Physical Saturation & Slew Rate Limits --- *)
    rVCA_CurrentMax_A                   : REAL := 8.000000;     (* Peak Voice Coil Current Upper Limit [A] *)
    rVCA_CurrentMin_A                   : REAL := -5.00000;     (* Peak Voice Coil Reverse Braking Limit [A] *)
    rVCA_CurrentSlewMax_A_cycle         : REAL := 0.400000;     (* VCA Current Permissible Step Limit [A/cycle] *)

    rHeater_PowerMax_W                  : REAL := 1200.000;     (* 8-Channel Heater Aggregate Power Upper Limit [W] *)
    rHeater_PowerMin_W                  : REAL := 0.000000;     (* Heater Minimum Clamping Limit [W] *)
    rHeater_PowerSlewMax_W_cycle        : REAL := 80.00000;     (* Heater Power Step Limit [W/cycle] *)

    rBondForce_Max_N                    : REAL := 250.0000;     (* Dynamic Bond Force Maximum Structural Limit [N] *)
    rBondForce_Min_N                    : REAL := 0.000000;     (* Minimum Bond Force Setpoint Limit [N] *)
    rBondForce_SlewMax_N_cycle          : REAL := 15.00000;     (* Dynamic Bond Force Step Limit [N/cycle] *)

    rChamberGas_Max_sccm                : REAL := 1000.000;     (* Maximum Total Chamber Gas Mass Flow [sccm] *)
    rChamberGas_Min_sccm                : REAL := 0.000000;     (* Minimum Gas Flow Clamping Limit [sccm] *)
    rChamberGas_SlewMax_sccm_cycle      : REAL := 50.00000;     (* Chamber Gas Flow Step Limit [sccm/cycle] *)

    (* --- Previous Actuator Output Registers (For Slew Enforcement) --- *)
    rPrev_VCA_Current_A                 : REAL := 0.000000;
    rPrev_Heater_Power_W                : REAL := 0.000000;
    rPrev_BondForce_N                   : REAL := 0.000000;
    rPrev_ChamberGas_sccm               : REAL := 200.0000;

    (* =========================================================================
       2oo3 TRIPLE MODULAR REDUNDANCY (TMR) SENSOR VOTING STRUCTURES
       ========================================================================= *)
    (* --- 1. Dynamic Piezoelectric Bond Force Sensors (Ch A, B, C) --- *)
    rDiff_Force_AB                      : REAL := 0.000000;     (* Pairwise Force Delta |A - B| [N] *)
    rDiff_Force_BC                      : REAL := 0.000000;     (* Pairwise Force Delta |B - C| [N] *)
    rDiff_Force_CA                      : REAL := 0.000000;     (* Pairwise Force Delta |C - A| [N] *)
    rTMR_ForceDiscrepancyLimit_N        : REAL := 2.500000;     (* Force Sensor Discrepancy Tolerance [N] *)
    tTimer_Force_Discrep_AB             : REAL := 0.000000;     (* Discrepancy Debounce Timer AB [s] *)
    tTimer_Force_Discrep_BC             : REAL := 0.000000;     (* Discrepancy Debounce Timer BC [s] *)
    tTimer_Force_Discrep_CA             : REAL := 0.000000;     (* Discrepancy Debounce Timer CA [s] *)
    bForce_Healthy_ChA                  : BOOL := TRUE;         (* Piezo Force Sensor Channel A Health Flag *)
    bForce_Healthy_ChB                  : BOOL := TRUE;         (* Piezo Force Sensor Channel B Health Flag *)
    bForce_Healthy_ChC                  : BOOL := TRUE;         (* Piezo Force Sensor Channel C Health Flag *)
    nForce_VotingDegradationMode        : INT := 3;             (* 3=Triplex (2oo3), 2=Duplex (1oo2), 1=Simplex, 0=Fail *)
    bDiscrepancy_Force_Latched          : BOOL := FALSE;        (* Latched Piezo Discrepancy Alarm Flag *)

    (* --- 2. Dual-Wavelength Optical Pyrometers (Ch A, B, C) --- *)
    rDiff_Temp_AB                       : REAL := 0.000000;     (* Pairwise Temp Delta |A - B| [deg C] *)
    rDiff_Temp_BC                       : REAL := 0.000000;     (* Pairwise Temp Delta |B - C| [deg C] *)
    rDiff_Temp_CA                       : REAL := 0.000000;     (* Pairwise Temp Delta |C - A| [deg C] *)
    rTMR_TempDiscrepancyLimit_degC      : REAL := 8.000000;     (* Pyrometer Discrepancy Tolerance [deg C] *)
    tTimer_Temp_Discrep_AB              : REAL := 0.000000;     (* Discrepancy Debounce Timer AB [s] *)
    tTimer_Temp_Discrep_BC              : REAL := 0.000000;     (* Discrepancy Debounce Timer BC [s] *)
    tTimer_Temp_Discrep_CA              : REAL := 0.000000;     (* Discrepancy Debounce Timer CA [s] *)
    bTemp_Healthy_ChA                   : BOOL := TRUE;         (* Optical Pyrometer Channel A Health Flag *)
    bTemp_Healthy_ChB                   : BOOL := TRUE;         (* Optical Pyrometer Channel B Health Flag *)
    bTemp_Healthy_ChC                   : BOOL := TRUE;         (* Optical Pyrometer Channel C Health Flag *)
    nTemp_VotingDegradationMode         : INT := 3;             (* 3=Triplex (2oo3), 2=Duplex (1oo2), 1=Simplex, 0=Fail *)
    bDiscrepancy_Temp_Latched           : BOOL := FALSE;        (* Latched Pyrometer Discrepancy Alarm Flag *)

    (* --- 3. Heterodyne Laser Displacement Encoders (Ch A, B, C) --- *)
    rDiff_Laser_AB                      : REAL := 0.000000;     (* Pairwise Laser Delta |A - B| [um] *)
    rDiff_Laser_BC                      : REAL := 0.000000;     (* Pairwise Laser Delta |B - C| [um] *)
    rDiff_Laser_CA                      : REAL := 0.000000;     (* Pairwise Laser Delta |C - A| [um] *)
    rTMR_LaserDiscrepancyLimit_um       : REAL := 0.350000;     (* Laser Encoder Discrepancy Tolerance [um] *)
    tTimer_Laser_Discrep_AB             : REAL := 0.000000;     (* Discrepancy Debounce Timer AB [s] *)
    tTimer_Laser_Discrep_BC             : REAL := 0.000000;     (* Discrepancy Debounce Timer BC [s] *)
    tTimer_Laser_Discrep_CA             : REAL := 0.000000;     (* Discrepancy Debounce Timer CA [s] *)
    bLaser_Healthy_ChA                  : BOOL := TRUE;         (* Laser Encoder Channel A Health Flag *)
    bLaser_Healthy_ChB                  : BOOL := TRUE;         (* Laser Encoder Channel B Health Flag *)
    bLaser_Healthy_ChC                  : BOOL := TRUE;         (* Laser Encoder Channel C Health Flag *)
    nLaser_VotingDegradationMode        : INT := 3;             (* 3=Triplex (2oo3), 2=Duplex (1oo2), 1=Simplex, 0=Fail *)
    bDiscrepancy_Laser_Latched          : BOOL := FALSE;        (* Latched Laser Encoder Discrepancy Alarm Flag *)

    tDiscrepancyFilterTime_s            : REAL := 0.015000;     (* Permissible Discrepancy Dwell Before Degrade [s] *)

    (* =========================================================================
       8-CHANNEL CERAMIC PULSE HEATER ZONE THERMAL EQUALIZATION
       ========================================================================= *)
    rZonePowerWeight_01                 : REAL := 1.150000;     (* Center Core Zone Emissivity Compensation Weight *)
    rZonePowerWeight_02                 : REAL := 1.000000;     (* North Zone Power Partition Weight *)
    rZonePowerWeight_03                 : REAL := 1.050000;     (* North-East Corner Heat Leak Compensation Weight *)
    rZonePowerWeight_04                 : REAL := 1.000000;     (* East Zone Power Partition Weight *)
    rZonePowerWeight_05                 : REAL := 1.050000;     (* South-East Corner Heat Leak Compensation Weight *)
    rZonePowerWeight_06                 : REAL := 1.000000;     (* South Zone Power Partition Weight *)
    rZonePowerWeight_07                 : REAL := 1.050000;     (* South-West Corner Heat Leak Compensation Weight *)
    rZonePowerWeight_08                 : REAL := 1.000000;     (* West Zone Power Partition Weight *)

    rZoneError_01                       : REAL := 0.000000;     (* Zone 1 Thermal Tracking Error [deg C] *)
    rZoneError_02                       : REAL := 0.000000;     (* Zone 2 Thermal Tracking Error [deg C] *)
    rZoneError_03                       : REAL := 0.000000;     (* Zone 3 Thermal Tracking Error [deg C] *)
    rZoneError_04                       : REAL := 0.000000;     (* Zone 4 Thermal Tracking Error [deg C] *)
    rZoneError_05                       : REAL := 0.000000;     (* Zone 5 Thermal Tracking Error [deg C] *)
    rZoneError_06                       : REAL := 0.000000;     (* Zone 6 Thermal Tracking Error [deg C] *)
    rZoneError_07                       : REAL := 0.000000;     (* Zone 7 Thermal Tracking Error [deg C] *)
    rZoneError_08                       : REAL := 0.000000;     (* Zone 8 Thermal Tracking Error [deg C] *)

    rZoneIntegral_01                    : REAL := 0.000000;     (* Zone 1 Error Integral Accumulator *)
    rZoneIntegral_02                    : REAL := 0.000000;     (* Zone 2 Error Integral Accumulator *)
    rZoneIntegral_03                    : REAL := 0.000000;     (* Zone 3 Error Integral Accumulator *)
    rZoneIntegral_04                    : REAL := 0.000000;     (* Zone 4 Error Integral Accumulator *)
    rZoneIntegral_05                    : REAL := 0.000000;     (* Zone 5 Error Integral Accumulator *)
    rZoneIntegral_06                    : REAL := 0.000000;     (* Zone 6 Error Integral Accumulator *)
    rZoneIntegral_07                    : REAL := 0.000000;     (* Zone 7 Error Integral Accumulator *)
    rZoneIntegral_08                    : REAL := 0.000000;     (* Zone 8 Error Integral Accumulator *)

    rZoneTrimGain_Kp                    : REAL := 1.250000;     (* Individual Zone Thermal Trim Proportional Gain *)
    rZoneTrimGain_Ki                    : REAL := 0.085000;     (* Individual Zone Thermal Trim Integral Gain *)

    (* =========================================================================
       TOUCHDOWN DETECTION, CONTACT METROLOGY & SOLDER COLLAPSE DYNAMICS
       ========================================================================= *)
    rTouchdownThreshold_N               : REAL := 0.500000;     (* Mechanical Touchdown Sensitivity Trigger [N] *)
    rTouchdownStandoff_Z0_um            : REAL := 0.000000;     (* Latched Touchdown Coordinate Baseline [um] *)
    bContactDetected                    : BOOL := FALSE;        (* Reliable Contact Established Latch *)
    nContactDebounceCount               : INT := 0;             (* Real-Time Touchdown Debounce Cycle Counter *)
    nContactDebounceTarget              : INT := 3;             (* Required Consecutive Cycles in Contact *)

    rSolderMeltingTemp_Solidus_degC     : REAL := 217.0000;     (* SAC305 / SnAg Eutectic Melting Point [deg C] *)
    rSolderLiquidusTemp_degC            : REAL := 221.0000;     (* SAC305 Liquidus Complete Phase Boundary [deg C] *)
    rSolderCollapseViscosityFactor      : REAL := 0.001450;     (* Empirical Micro-Bump Plastic Flow Parameter *)
    rInstantaneousCollapseRate_um_s     : REAL := 0.000000;     (* Calculated Solder Micro-Bump Yield Rate [um/s] *)
    rAccumulatedSolderCollapse_um       : REAL := 0.000000;     (* Integrated In-Situ Micro-Bump Collapse [um] *)

    (* =========================================================================
       DUAL-FIELD MACHINE VISION HOMOGRAPHY & FINE STAGE COMPENSATION
       ========================================================================= *)
    rHomo_H11                           : REAL := 0.999985;     (* Sub-Pixel Affine Homography Rotation Matrix Element *)
    rHomo_H12                           : REAL := -0.000142;    (* Sub-Pixel Affine Homography Shear Matrix Element *)
    rHomo_H21                           : REAL := 0.000142;     (* Sub-Pixel Affine Homography Skew Matrix Element *)
    rHomo_H22                           : REAL := 0.999985;     (* Sub-Pixel Affine Homography Scaling Matrix Element *)
    rVisionCompensatedX_um              : REAL := 0.000000;     (* Homography Corrected X Alignment Shift [um] *)
    rVisionCompensatedY_um              : REAL := 0.000000;     (* Homography Corrected Y Alignment Shift [um] *)
    rVisionCompensatedTheta_mdeg        : REAL := 0.000000;     (* Homography Corrected Theta Angular Rotation [mdeg] *)
    rMaxAllowedResidualAlign_um         : REAL := 0.250000;     (* Sub-Micron Fine Alignment Quality Threshold [um] *)
    rMaxAllowedResidualTheta_mdeg       : REAL := 5.000000;     (* Sub-Micron Angular Alignment Quality Threshold [mdeg] *)

    (* =========================================================================
       PACKML 12-STAGE FINITE STATE MACHINE MANAGEMENT & TIMERS
       ========================================================================= *)
    tStateTimer_s                       : REAL := 0.000000;     (* Elapsed Dwell Time in Active PackML State [s] *)
    tCycleTimer_ms                      : REAL := 0.000000;     (* Overall Single-Cycle Stopwatch [ms] *)
    tQuenchCoolingTimer_s               : REAL := 0.000000;     (* Active Vortex N2 Quench Jet Elapsed Time [s] *)
    tBlowOffPulseTimer_s                : REAL := 0.000000;     (* Positive N2 Collet Stiction Break Timer [s] *)
    tEutecticDwellTimer_s               : REAL := 0.000000;     (* Eutectic Liquidus Heating Phase Hold Timer [s] *)
    tPurgeTimer_s                       : REAL := 0.000000;     (* Reducing Atmosphere Chamber Purge Timer [s] *)

    bStateInit                          : BOOL := TRUE;         (* First Scan Strobe for Active PackML State *)
    nPrevState                          : INT := 0;             (* Previous Cycle PackML State Tracker *)
    nTotalPartsProduced                 : DINT := 0;            (* Aggregate Total Good Dies Successfully Bonded *)

    (* Dynamic Motion Trajectory Profile Generators *)
    rTraj_Z_Current_um                  : REAL := 5000.00;      (* Real-Time S-Curve Trajectory Position Profile [um] *)
    rTraj_Z_Velocity_um_s               : REAL := 0.000000;     (* Real-Time S-Curve Trajectory Velocity Profile [um/s] *)
    rTraj_Force_Current_N               : REAL := 0.000000;     (* Real-Time Dynamic Bond Force Profile Command [N] *)
    rTraj_Temp_Current_degC             : REAL := 25.00000;     (* Real-Time Ceramic Pulse Heater Profile [deg C] *)

    (* =========================================================================
       ANSI/ISA-18.2 MULTI-TIER PROCESS ALARM TRIPS & DEADBAND HYSTERESIS
       ========================================================================= *)
    (* 1. Dynamic Bond Force Trip Limits [N] *)
    rTrip_Force_HH_N                    : REAL := 240.0000;     (* Force High-High Critical Structural Overload [N] *)
    rTrip_Force_H_N                     : REAL := 195.0000;     (* Force High Warning Threshold [N] *)
    rTrip_Force_L_N                     : REAL := 0.400000;     (* Force Low Insufficient Contact Force [N] *)
    rTrip_Force_LL_N                    : REAL := 0.100000;     (* Force Low-Low Complete Contact Loss [N] *)
    rDeadband_Force_N                   : REAL := 1.500000;     (* Force Trip Deadband Hysteresis [N] *)

    (* 2. Thermal Compression Pulse Temperature Trip Limits [deg C] *)
    rTrip_Temp_HH_degC                  : REAL := 460.0000;     (* Temperature High-High Thermal Runaway [deg C] *)
    rTrip_Temp_H_degC                   : REAL := 435.0000;     (* Temperature High Silicon Stress Warning [deg C] *)
    rTrip_Temp_L_degC                   : REAL := 360.0000;     (* Temperature Low Cold Joint Liquation Warning [deg C] *)
    rTrip_Temp_LL_degC                  : REAL := 130.0000;     (* Temperature Low-Low Chuck Heater Freeze [deg C] *)
    rDeadband_Temp_degC                 : REAL := 3.000000;     (* Temperature Trip Deadband Hysteresis [deg C] *)

    (* 3. Post-Bond Residual Coplanarity Tilt Trip Limits [um] *)
    rTrip_Tilt_HH_um                    : REAL := 0.800000;     (* Tilt High-High Non-Coplanar Die Cracking Danger [um] *)
    rTrip_Tilt_H_um                     : REAL := 0.400000;     (* Tilt High Non-Uniform Solder Joint Warning [um] *)
    rDeadband_Tilt_um                   : REAL := 0.050000;     (* Coplanarity Tilt Trip Deadband Hysteresis [um] *)

    (* 4. Collet Vacuum Pressure Trip Limits [mbar] *)
    rTrip_Vac_LL_mbar                   : REAL := 400.0000;     (* Vacuum Low-Low Pick Seal Failure Trip [mbar drop] *)
    rDeadband_Vac_mbar                  : REAL := 25.00000;     (* Vacuum Deadband Hysteresis [mbar] *)

    (* 5. Chamber Reducing Gas & Formic Acid Limits *)
    rTrip_O2_HH_ppm                     : REAL := 25.00000;     (* Trace Oxygen High-High Oxidation Risk [ppm] *)
    rTrip_Formic_LL_sccm                : REAL := 20.00000;     (* Formic Vapor Flow Low-Low Starvation [sccm] *)
    rDeadband_Gas_ppm                   : REAL := 2.000000;     (* Gas Concentration Deadband [ppm] *)

    (* 6. Voice Coil Actuator Electrical Safety Limits *)
    rTrip_VCA_CoilTemp_HH_degC          : REAL := 95.00000;     (* VCA Coil Winding Thermal Runaway [deg C] *)
    rTrip_VCA_Current_HH_A              : REAL := 7.500000;     (* VCA Driver Overcurrent Trip [A] *)

    (* Internal Latched Alarm Flags *)
    bAlarm_Force_HH                     : BOOL := FALSE;
    bAlarm_Force_H                      : BOOL := FALSE;
    bAlarm_Force_L                      : BOOL := FALSE;
    bAlarm_Force_LL                     : BOOL := FALSE;

    bAlarm_Temp_HH                      : BOOL := FALSE;
    bAlarm_Temp_H                       : BOOL := FALSE;
    bAlarm_Temp_L                       : BOOL := FALSE;
    bAlarm_Temp_LL                      : BOOL := FALSE;

    bAlarm_Tilt_HH                      : BOOL := FALSE;
    bAlarm_Tilt_H                       : BOOL := FALSE;

    bAlarm_Vac_SealLoss                 : BOOL := FALSE;
    bAlarm_O2_Contamination             : BOOL := FALSE;
    bAlarm_Formic_Starvation            : BOOL := FALSE;
    bAlarm_VCA_OverTemp                 : BOOL := FALSE;
    bAlarm_VCA_OverCurrent              : BOOL := FALSE;
    bAlarm_Vision_Timeout               : BOOL := FALSE;
    bAlarm_EmergencyStopActive          : BOOL := FALSE;

    (* Diagnostic Iteration Loops & Temporary Scratch Variables *)
    i                                   : INT := 0;
    j                                   : INT := 0;
    rTempCalc1                          : REAL := 0.000000;
    rTempCalc2                          : REAL := 0.000000;
    rTempCalc3                          : REAL := 0.000000;
    rCandidate_U1                       : REAL := 0.000000;
    rCandidate_U2                       : REAL := 0.000000;
    rCandidate_U3                       : REAL := 0.000000;
    rCandidate_U4                       : REAL := 0.000000;
END_VAR
"""
    parts.append(var_internal)

    return parts

if __name__ == "__main__":
    p = generate_iec_st()
    print("Base generated parts:", len(p))
    total_len = sum(len(x) for x in p)
    print("Initial length:", total_len)
