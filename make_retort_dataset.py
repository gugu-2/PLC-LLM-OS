# make_retort_dataset.py
import os
import sys
import uuid
import json
import re
from pathlib import Path

def generate_iec_code():
    parts = []

    # --------------------------------------------------------------------------------------------------
    # HEADER & ARCHITECTURAL OVERVIEW
    # --------------------------------------------------------------------------------------------------
    header = """FUNCTION_BLOCK FB_FoodBev_RetortAutoclave_SterilizationCooling
(*
 ====================================================================================================================
  CYBER-PHYSICAL AUTOMATION ARCHITECTURE: FOOD & BEVERAGE THERMAL PROCESSING (CONTINUOUS RETORT STERILIZATION)
  SYSTEM:        CONTINUOUS RETORT STEAM AUTOCLAVE STERILIZER WITH OVERPRESSURE AIR BALLAST & DYNAMIC HYDROLOCK COOLING
  IEC STANDARD:  IEC 61131-3 3RD EDITION (STRUCTURED TEXT) | PACKML ISA-TR88.00.02 | ISA-18.2 ALARM MANAGEMENT
  SAFETY CLASS:  EN ISO 13849-1 CATEGORY 4, PL e / IEC 61508 SIL 3 / FDA 21 CFR PART 113 / EHEDG SANITARY
  AUTHOR:        LUMINA AI CYBER-PHYSICAL SYSTEMS SWARM - PRINCIPAL AUTOMATION FELLOW (75+ YRS CPS CHAIR)
 ====================================================================================================================

  1. PROCESS OVERVIEW & LOW-ACID FOOD THERMAL STERILIZATION:
     Industrial steam retort autoclaves operate in the high-temperature/short-time (HTST) and ultra-pasteurization
     regimes to eliminate heat-resistant, spore-forming pathogenic microorganisms—primarily Clostridium botulinum
     endospores—in hermetically sealed low-acid food packaging (tinplate cans, retort flexible pouches, composite bowls).
     Under FDA 21 CFR Part 113 regulations, commercial sterility mandates delivering a verified minimum thermal
     lethality accumulation (F0 >= 6.00 min to 12.00 min depending on product rheology and can geometry).
     Thermal death kinetics follow the Bigelow log-linear model with reference temperature T_ref = 121.11 [deg C] (250 [deg F])
     and thermal inactivation temperature coefficient z = 10.0 [deg C] (18.0 [deg F]):
         F0 = INTEGRAL_0^t 10^((T_core(tau) - 121.11) / 10.0) d(tau)   [min]
     The discrete Riemann/Simpson integration evaluates lethality per execution interval Ts [s]:
         Delta_F0[k] = 10^((T_core[k] - 121.11) / 10.0) * (Ts / 60.0)    [min]

  2. STEAM THERMODYNAMICS, ANTOINE VAPOR PRESSURE & CAN EXPANSION MECHANICS:
     - Retort heating utilizes latent heat of condensation from saturated dry steam (x_quality >= 0.98).
     - Saturated steam vapor pressure P_sat(T) is calculated in real time using the Antoine equation:
           log10(P_sat [bar]) = A_ant - (B_ant / (T_chamber [deg C] + C_ant))
           where A_ant = 5.11564, B_ant = 1687.537, C_ant = 230.17
     - Internal Container Pressure Dynamics:
       Hermetically sealed packaging contains product moisture and entrapped headspace air. During rapid heating,
       internal pressure P_can [bar] escalates due to thermal expansion of the food matrix, ideal gas expansion of
       headspace air (P_headspace = P_0 * (T_core + 273.15) / (T_fill + 273.15)), and vapor pressure generation:
           P_can(t) = P_sat(T_core) + P_headspace(t)
     - Container Wall Structural Integrity:
       Differential pressure Delta_P = P_can - P_retort determines container wall mechanical stresses.
       * If Delta_P > +0.45 [bar], internal overpressure causes pouch seal bursting, tinplate can double-seam peaking,
         and micro-fissure leakage.
       * If Delta_P < -0.60 [bar], external vessel overpressure collapses container sidewalls (can paneling/implosion).
     - Air Ballast Overpressure Cushion:
       To maintain structural integrity, an active compressed air ballast injection modulates vessel pressure:
           P_retort_target = P_sat(T_vessel) + Delta_P_ballast   where Delta_P_ballast = 0.80 [bar]

  3. DYNAMIC HYDROLOCK COOLING & THERMAL SHOCK PACING:
     - Following sterilization hold, continuous carrier baskets transition through a dynamic hydrostatic water lock
       (hydrolock) cooling column with counter-current sterile chilled water cascade spray curtains.
     - As steam condenses rapidly upon cold water introduction, vessel pressure tends to collapse instantly.
       High-speed air ballast injection compensates for steam condensation collapse, maintaining positive overpressure
       until container cold-spot core temperature drops below 85.0 [deg C], preventing structural implosion.
     - Quench water spray flow is modulated via receding-horizon MPC to throttle thermal shock gradient:
           |d(T_core)/dt| <= 3.5 [deg C/min] to prevent thermal fracture in glass containers and severe can buckling.

  4. 4x4 DISCRETE STATE-SPACE CYBER-PHYSICAL FORMULATION:
     System discrete-time state-space dynamics at Ts = 0.100 [s]:
         x[k+1] = A * x[k] + B * u[k]
         y[k]   = C * x[k] + D * u[k]
     State vector x = [x1, x2, x3, x4]^T:
         x1 : Retort chamber steam atmosphere temperature error (T_chamber - T_sp) [deg C]
         x2 : Retort chamber total pressure error (P_chamber - P_sp_ballast) [bar]
         x3 : Can cold-spot core internal temperature dynamic model error [deg C]
         x4 : Cumulative thermal lethality tracking error (F0 - F0_target) [min]
     Control vector u = [u1, u2, u3, u4]^T:
         u1 : High-pressure saturated steam modulating valve position [0.0 - 100.0 %]
         u2 : Compressed air ballast injection modulating valve position [0.0 - 100.0 %]
         u3 : Top chamber overpressure relief vent modulating valve position [0.0 - 100.0 %]
         u4 : Sterile chilled water hydrolock quench spray modulating valve position [0.0 - 100.0 %]
     Output vector y = [y1, y2, y3, y4]^T:
         y1 : Retort chamber temperature estimate [deg C]
         y2 : Retort chamber pressure estimate [bar]
         y3 : Container core temperature estimate [deg C]
         y4 : Real-time accumulated F0 lethality estimate [min]

  5. RECEDING-HORIZON MODEL PREDICTIVE CONTROL (MPC) RECURSIVE QUADRATIC OPTIMIZATION:
     - Prediction Horizon: N_p = 5 steps; Control Horizon: N_c = 3 steps.
     - Objective: Minimize quadratic stage cost J = Sum(x^T * Q * x) + Sum(Delta_u^T * R * Delta_u) + x_Np^T * P * x_Np
     - Solved per scan using 6 unrolled iterations of Projected Gradient Descent (PGD) with actuator slew limits:
           |Delta_u1| <= 2.0 %/scan (Steam),  |Delta_u2| <= 3.0 %/scan (Air Ballast),
           |Delta_u3| <= 4.0 %/scan (Vent),   |Delta_u4| <= 2.5 %/scan (Quench Water)
       subject to box constraints 0.0 <= u_i <= 100.0 %.

  6. TRIPLE MODULAR REDUNDANCY (2oo3 TMR) SENSOR VOTING & DISCREPANCY ARBITRATION:
     - Triplicated PT100 RTD transmitters for retort chamber temperature (TT101A, TT101B, TT101C) [deg C].
     - Triplicated piezoresistive pressure transmitters for vessel pressure (PT101A, PT101B, PT101C) [bar].
     - Triplicated wireless basket telemetry probes for product core cold-spot temperature (TT102A, TT102B, TT102C) [deg C].
     - Pairwise deviation arbitration with 500 [ms] persistent discrepancy timers. Bumpless fallback to dual-channel
       averaging or single-channel safe trip upon sensor failure.

  7. PACKML 12-STAGE PRODUCTION FINITE STATE MACHINE:
     - 10: STATE_01_VESSEL_LOAD
     - 20: STATE_02_DOOR_SEAL_PRESSURIZE
     - 30: STATE_03_VENT_STEAM_SWEEP
     - 40: STATE_04_PRESSURE_BUILD_RAMP
     - 50: STATE_05_AIR_BALLAST_INJECT
     - 60: STATE_06_STERILIZATION_HOLD_F0
     - 70: STATE_07_HOT_WATER_DRAIN_PRECOOL
     - 80: STATE_08_AIR_BALLAST_COOLING_HOLD
     - 90: STATE_09_COLD_WATER_QUENCH
     - 100: STATE_10_PRESSURE_RELIEF_VENT
     - 110: STATE_11_DOOR_UNSEAL_DEFLATE
     - 120: STATE_12_BASKET_DISCHARGE
     - 990: STATE_99_ABORT_EMERGENCY_DEPRESS
*)
"""
    parts.append(header)

    # --------------------------------------------------------------------------------------------------
    # VAR_INPUT
    # --------------------------------------------------------------------------------------------------
    var_input = """VAR_INPUT
    (* Master Execution Commands & Safety Permissives *)
    bEnable                         : BOOL;     (* System Global Execution Enable Permissive [BOOL] *)
    bStartCycle                     : BOOL;     (* Retort Thermal Process Batch Start Command [BOOL] *)
    bStopCycle                      : BOOL;     (* Controlled Cycle Abort / Normal Cycle Termination [BOOL] *)
    bAckAlarm                       : BOOL;     (* Operator Alarm Acknowledge / Fault Reset Pulse [BOOL] *)
    bEmergencyStop_NC               : BOOL;     (* Safety Dual-Channel Emergency Stop Contact (True = Healthy) [BOOL] *)

    (* Autoclave Mechanical Vessel & Door Seal Interlocks *)
    bDoorClosed_LS1                 : BOOL;     (* Autoclave Pressure Vessel Door Closed Primary Limit Switch [BOOL] *)
    bDoorClosed_LS2                 : BOOL;     (* Autoclave Pressure Vessel Door Closed Redundant Limit Switch [BOOL] *)
    rDoorGasket_Pressure            : REAL;     (* Inflatable Pneumatic Door Gasket Seal Pressure [bar] *)

    (* Factory Utility Header Supplies *)
    rSteamHeaderSupply_Pressure     : REAL;     (* Factory High-Pressure Saturated Steam Header Supply Pressure [bar] *)
    rAirBallastSupply_Pressure      : REAL;     (* Factory Compressed Air Overpressure Ballast Supply Header [bar] *)
    rQuenchWaterSupply_Pressure     : REAL;     (* Sterile Chilled Cooling Water Header Supply Pressure [bar] *)
    rQuenchWaterSupply_Temp         : REAL;     (* Sterile Chilled Cooling Water Header Supply Temperature [deg C] *)

    (* 2oo3 Triple Modular Redundancy (TMR) Vessel Pressure Sensors *)
    rVesselPressure_PT101A          : REAL;     (* Retort Autoclave Vessel Pressure Transmitter Channel A [bar] *)
    rVesselPressure_PT101B          : REAL;     (* Retort Autoclave Vessel Pressure Transmitter Channel B [bar] *)
    rVesselPressure_PT101C          : REAL;     (* Retort Autoclave Vessel Pressure Transmitter Channel C [bar] *)

    (* 2oo3 Triple Modular Redundancy (TMR) Retort Atmosphere Temperature Sensors *)
    rVesselTemp_TT101A              : REAL;     (* Retort Vessel Internal Steam Atmosphere RTD PT100 Sensor Channel A [deg C] *)
    rVesselTemp_TT101B              : REAL;     (* Retort Vessel Internal Steam Atmosphere RTD PT100 Sensor Channel B [deg C] *)
    rVesselTemp_TT101C              : REAL;     (* Retort Vessel Internal Steam Atmosphere RTD PT100 Sensor Channel C [deg C] *)

    (* 2oo3 Triple Modular Redundancy (TMR) Multi-Basket Can Cold-Spot Telemetry Sensors *)
    rCanCoreTemp_TT102A             : REAL;     (* Multi-Basket Center Cold-Spot Food Can Telemetry Probe Channel A [deg C] *)
    rCanCoreTemp_TT102B             : REAL;     (* Multi-Basket Center Cold-Spot Food Can Telemetry Probe Channel B [deg C] *)
    rCanCoreTemp_TT102C             : REAL;     (* Multi-Basket Center Cold-Spot Food Can Telemetry Probe Channel C [deg C] *)

    (* Thermal Process Recipe Parameters *)
    rTargetSterilTemp               : REAL;     (* Target Recipe Thermal Sterilization Temperature Setpoint [deg C] *)
    rTargetF0_Lethality             : REAL;     (* Target Minimum Cumulative Thermal Microbial Lethality F0 [min] *)
    rOverpressureOffset             : REAL;     (* Regulated Air Ballast Overpressure Margin above Saturated Vapor Pressure [bar] *)
    rMaxAllowableDeltaP             : REAL;     (* Maximum Allowable Container Internal-to-External Differential Pressure [bar] *)
    rInitialHeadspacePressure       : REAL;     (* Sealed Can Initial Headspace Air Partial Pressure at Room Temperature [bar] *)
    rSealingTemp_Fill               : REAL;     (* Food Product Package Initial Hot-Fill / Sealing Temperature [deg C] *)
    rCycleTimeStep_Ts               : REAL;     (* Discrete Deterministic Task Cycle Time Step [s] *)

    (* Multi-Basket Hydrolock Material Handling Interlocks *)
    bBasketInfeedReady              : BOOL;     (* Upstream Hydrolock Infeed Conveyor Basket Transfer Ready Interlock [BOOL] *)
    bBasketOutfeedClear             : BOOL;     (* Downstream Dynamic Hydrolock Outfeed Conveyor Clearance Interlock [BOOL] *)
END_VAR
"""
    parts.append(var_input)

    # --------------------------------------------------------------------------------------------------
    # VAR_OUTPUT
    # --------------------------------------------------------------------------------------------------
    var_output = """VAR_OUTPUT
    (* Modulating Proportional Actuator Commands *)
    rModSteamValve_Cmd              : REAL;     (* Saturated Steam Inflow Proportional Modulating Control Valve Position [0.0 - 100.0 %] *)
    rModAirBallastValve_Cmd         : REAL;     (* Compressed Air Overpressure Ballast Proportional Valve Position [0.0 - 100.0 %] *)
    rModReliefVentValve_Cmd         : REAL;     (* Autoclave Top Overpressure Relief Vent Proportional Valve Position [0.0 - 100.0 %] *)
    rModQuenchWaterValve_Cmd        : REAL;     (* Sterile Chilled Water Hydrolock Quench Spray Modulating Valve Position [0.0 - 100.0 %] *)

    (* Discrete Pneumatic & Solenoid Digital Commands *)
    bDoorGasketInflate_Cmd          : BOOL;     (* Pneumatic Inflatable Gasket Seal Pressurization Solenoid Valve [BOOL] *)
    bDoorGasketDeflate_Cmd          : BOOL;     (* Pneumatic Inflatable Gasket Seal Rapid Deflation Vent Solenoid Valve [BOOL] *)
    bBottomCondensateDrain_Cmd      : BOOL;     (* Autoclave Sump Steam Condensate Trap Bypass High-Flow Drain Solenoid [BOOL] *)
    bHydrolockInfeedConveyor_Cmd    : BOOL;     (* Multi-Basket Infeed Conveyor Indexing Drive Run Command [BOOL] *)
    bHydrolockOutfeedConveyor_Cmd   : BOOL;     (* Multi-Basket Outfeed Hydrolock Cooling Conveyor Indexing Drive Run Command [BOOL] *)
    bAirVentExhaust_Cmd             : BOOL;     (* Top Atmospheric Steam Air Sweep Exhaust Purge Solenoid [BOOL] *)
    bCirculationPump_Cmd            : BOOL;     (* Hot Water / Saturated Steam Atmosphere Recirculation Fan / Pump Run Command [BOOL] *)

    (* Arbitrated Cyber-Physical Process Variables *)
    rVoted_VesselPressure           : REAL;     (* 2oo3 Arbitrated Retort Autoclave Internal Vessel Pressure [bar] *)
    rVoted_VesselTemp               : REAL;     (* 2oo3 Arbitrated Retort Autoclave Internal Atmosphere Temperature [deg C] *)
    rVoted_CanCoreTemp              : REAL;     (* 2oo3 Arbitrated Multi-Basket Cold-Spot Product Core Temperature [deg C] *)
    rAccumulated_F0                 : REAL;     (* Real-Time Accumulated Microbial Thermal Lethality F0 Value [min] *)
    rCalculated_Psat                : REAL;     (* Real-Time Saturated Steam Vapor Pressure at Voted Chamber Temperature [bar] *)
    rEstimated_Pcan                 : REAL;     (* First-Principles Model Estimated Food Container Internal Pressure [bar] *)
    rDifferentialPressure           : REAL;     (* Critical Container Wall Differential Pressure (Pcan - Pchamber) [bar] *)
    rSterilizationTimer_Current     : REAL;     (* Active Sterilization Phase Cumulative Execution Timer [s] *)
    rHoldRemainingTime              : REAL;     (* Estimated Remaining Sterilization Hold Time to Reach Target F0 [s] *)

    (* PackML State & Diagnostic Bit-Packed Words *)
    nPackML_State                   : INT;      (* PackML Operating State Machine Enumeration Value [10..120, 990] *)
    dwPackML_StatusWord             : DWORD;    (* 32-Bit Bit-Packed Machine PackML & Subsystem Status Word [DWORD] *)
    dwSensorFaultWord               : DWORD;    (* 32-Bit Bit-Packed 2oo3 TMR Sensor Health & Discrepancy Fault Word [DWORD] *)
    dwAlarmWord_HH                  : DWORD;    (* 32-Bit Bit-Packed ISA-18.2 Priority 1 High-High Alarm Bit Register [DWORD] *)
    dwAlarmWord_H                   : DWORD;    (* 32-Bit Bit-Packed ISA-18.2 Priority 2 High Alarm Bit Register [DWORD] *)
    dwAlarmWord_L                   : DWORD;    (* 32-Bit Bit-Packed ISA-18.2 Priority 3 Low Alarm Bit Register [DWORD] *)
    dwAlarmWord_LL                  : DWORD;    (* 32-Bit Bit-Packed ISA-18.2 Priority 1 Low-Low Alarm Bit Register [DWORD] *)
    bCycleComplete                  : BOOL;     (* Thermal Retort Autoclave Sterilization & Cooling Cycle Completed Successfully [BOOL] *)
    bBatchAborted                   : BOOL;     (* Batch Thermal Process Terminated Abnormally via Abort / Safety Trip [BOOL] *)
END_VAR
"""
    parts.append(var_output)

    # --------------------------------------------------------------------------------------------------
    # VAR (INTERNAL VARIABLES)
    # --------------------------------------------------------------------------------------------------
    var_internal = """VAR
    (* One-Time Initialization Supervisory Flag *)
    bInitialized                    : BOOL := FALSE; (* First-Scan Initialization Latch Flag [BOOL] *)

    (* 4x4 Discrete State-Space Cyber-Physical Matrices *)
    matA                            : ARRAY[1..4, 1..4] OF REAL; (* Discrete State Transition Matrix A [dimless] *)
    matB                            : ARRAY[1..4, 1..4] OF REAL; (* Discrete Control Input Coupling Matrix B [dimless] *)
    matC                            : ARRAY[1..4, 1..4] OF REAL; (* Discrete Measurement Observation Matrix C [dimless] *)
    matD                            : ARRAY[1..4, 1..4] OF REAL; (* Discrete Direct Feedthrough Matrix D [dimless] *)

    (* Model Predictive Control (MPC) Cost Function Matrices *)
    matQ                            : ARRAY[1..4, 1..4] OF REAL; (* Quadratic State Tracking Penalty Matrix Q [weight] *)
    matR                            : ARRAY[1..4, 1..4] OF REAL; (* Quadratic Actuator Slew Penalty Matrix R [weight] *)
    matP                            : ARRAY[1..4, 1..4] OF REAL; (* Terminal State Cost Horizon Matrix P [weight] *)

    (* State, Control, and Error Vectors *)
    vecX                            : ARRAY[1..4] OF REAL;       (* Dynamic State Tracking Error Vector x[k] *)
    vecX_Next                       : ARRAY[1..4] OF REAL;       (* Propagated State Error Vector x[k+1] *)
    vecX_Hat                        : ARRAY[1..4] OF REAL;       (* Observer Reconstructed Cyber-Physical State *)
    vecX_Ref                        : ARRAY[1..4] OF REAL;       (* Dynamic Process Trajectory Setpoint References *)
    vecU_Current                    : ARRAY[1..4] OF REAL;       (* Current Actuator Output Vector u[k] [%] *)
    vecU_Prev                       : ARRAY[1..4] OF REAL;       (* Previous Scan Actuator Output Vector u[k-1] [%] *)
    vecDeltaU                       : ARRAY[1..4] OF REAL;       (* Computed Optimal Actuator Slew Vector Delta_u [%] *)
    vecGradJ                        : ARRAY[1..4] OF REAL;       (* Quadratic Cost Function Analytical Gradient Vector *)

    (* Receding-Horizon Prediction Trajectory Vectors *)
    vecX_Pred1                      : ARRAY[1..4] OF REAL;       (* 1-Step Horizon State Prediction Vector *)
    vecX_Pred2                      : ARRAY[1..4] OF REAL;       (* 2-Step Horizon State Prediction Vector *)
    vecX_Pred3                      : ARRAY[1..4] OF REAL;       (* 3-Step Horizon State Prediction Vector *)
    vecX_Pred4                      : ARRAY[1..4] OF REAL;       (* 4-Step Horizon State Prediction Vector *)
    vecX_Pred5                      : ARRAY[1..4] OF REAL;       (* 5-Step Terminal Horizon State Prediction Vector *)

    (* 2oo3 TMR Sensor Redundancy Management - Vessel Pressure PT101 *)
    rDiff_PT_AB                     : REAL := 0.0; (* Pressure Sensor Absolute Deviation |A - B| [bar] *)
    rDiff_PT_BC                     : REAL := 0.0; (* Pressure Sensor Absolute Deviation |B - C| [bar] *)
    rDiff_PT_CA                     : REAL := 0.0; (* Pressure Sensor Absolute Deviation |C - A| [bar] *)
    tTimer_PT_DiscAB                : REAL := 0.0; (* Channel AB Discrepancy Persistence Accumulation Timer [s] *)
    tTimer_PT_DiscBC                : REAL := 0.0; (* Channel BC Discrepancy Persistence Accumulation Timer [s] *)
    tTimer_PT_DiscCA                : REAL := 0.0; (* Channel CA Discrepancy Persistence Accumulation Timer [s] *)
    bHealth_PTA                     : BOOL := TRUE; (* Retort Vessel Pressure Sensor Channel A Integrity Status [BOOL] *)
    bHealth_PTB                     : BOOL := TRUE; (* Retort Vessel Pressure Sensor Channel B Integrity Status [BOOL] *)
    bHealth_PTC                     : BOOL := TRUE; (* Retort Vessel Pressure Sensor Channel C Integrity Status [BOOL] *)
    nHealthyCount_PT                : INT  := 3;    (* Total Active Healthy Pressure Transmitters Count [1..3] *)

    (* 2oo3 TMR Sensor Redundancy Management - Vessel Temperature TT101 *)
    rDiff_TT_AB                     : REAL := 0.0; (* Temperature Sensor Absolute Deviation |A - B| [deg C] *)
    rDiff_TT_BC                     : REAL := 0.0; (* Temperature Sensor Absolute Deviation |B - C| [deg C] *)
    rDiff_TT_CA                     : REAL := 0.0; (* Temperature Sensor Absolute Deviation |C - A| [deg C] *)
    tTimer_TT_DiscAB                : REAL := 0.0; (* Channel AB Discrepancy Persistence Accumulation Timer [s] *)
    tTimer_TT_DiscBC                : REAL := 0.0; (* Channel BC Discrepancy Persistence Accumulation Timer [s] *)
    tTimer_TT_DiscCA                : REAL := 0.0; (* Channel CA Discrepancy Persistence Accumulation Timer [s] *)
    bHealth_TTA                     : BOOL := TRUE; (* Retort Vessel Temperature Sensor Channel A Integrity Status [BOOL] *)
    bHealth_TTB                     : BOOL := TRUE; (* Retort Vessel Temperature Sensor Channel B Integrity Status [BOOL] *)
    bHealth_TTC                     : BOOL := TRUE; (* Retort Vessel Temperature Sensor Channel C Integrity Status [BOOL] *)
    nHealthyCount_TT                : INT  := 3;    (* Total Active Healthy Temperature Transmitters Count [1..3] *)

    (* 2oo3 TMR Sensor Redundancy Management - Can Core Temperature TT102 *)
    rDiff_CT_AB                     : REAL := 0.0; (* Core Telemetry Absolute Deviation |A - B| [deg C] *)
    rDiff_CT_BC                     : REAL := 0.0; (* Core Telemetry Absolute Deviation |B - C| [deg C] *)
    rDiff_CT_CA                     : REAL := 0.0; (* Core Telemetry Absolute Deviation |C - A| [deg C] *)
    tTimer_CT_DiscAB                : REAL := 0.0; (* Channel AB Discrepancy Persistence Accumulation Timer [s] *)
    tTimer_CT_DiscBC                : REAL := 0.0; (* Channel BC Discrepancy Persistence Accumulation Timer [s] *)
    tTimer_CT_DiscCA                : REAL := 0.0; (* Channel CA Discrepancy Persistence Accumulation Timer [s] *)
    bHealth_CTA                     : BOOL := TRUE; (* Can Cold-Spot Telemetry Probe Channel A Integrity Status [BOOL] *)
    bHealth_CTB                     : BOOL := TRUE; (* Can Cold-Spot Telemetry Probe Channel B Integrity Status [BOOL] *)
    bHealth_CTC                     : BOOL := TRUE; (* Can Cold-Spot Telemetry Probe Channel C Integrity Status [BOOL] *)
    nHealthyCount_CT                : INT  := 3;    (* Total Active Healthy Can Core Telemetry Probes Count [1..3] *)

    (* Savitzky-Golay 5-Point Polynomial Smoothing & Differentiation Shift Registers *)
    rPT_Hist                        : ARRAY[0..4] OF REAL; (* Historical Shift Register for Retort Vessel Pressure [bar] *)
    rTT_Hist                        : ARRAY[0..4] OF REAL; (* Historical Shift Register for Retort Temperature [deg C] *)
    rPT_Filtered                    : REAL := 0.0; (* Polynomial Filtered Smoothed Retort Vessel Pressure [bar] *)
    rTT_Filtered                    : REAL := 0.0; (* Polynomial Filtered Smoothed Retort Vessel Temperature [deg C] *)
    rPT_DerivRate                   : REAL := 0.0; (* Real-Time Retort Pressure First-Derivative Rate [bar/s] *)
    rTT_DerivRate                   : REAL := 0.0; (* Real-Time Retort Temperature First-Derivative Rate [deg C/s] *)

    (* Saturated Steam Antoine Equation & Thermal Death Kinetic Constants *)
    rAntoine_A                      : REAL := 5.11564;  (* Antoine Vapor Pressure Equation Empirical Coefficient A *)
    rAntoine_B                      : REAL := 1687.537;  (* Antoine Vapor Pressure Equation Empirical Coefficient B *)
    rAntoine_C                      : REAL := 230.170;   (* Antoine Vapor Pressure Equation Empirical Coefficient C *)
    rLethality_Z_Val                : REAL := 10.00;     (* Clostridium botulinum Thermal Destruction Z-Value [deg C] *)
    rLethality_T_Ref                : REAL := 121.11;    (* Standard Thermal Sterilization Reference Temperature [deg C] *)
    rCanCore_ThermalTau             : REAL := 185.0;     (* Lumped Biot-Fourier Food Package Thermal Conduction Time Constant [s] *)
    rEstimated_CoreModelTemp        : REAL := 20.0;      (* Dynamic First-Principles Conduction Cold-Spot Core Temp Model [deg C] *)
    rInstantaneousLethalityRate     : REAL := 0.0;      (* Instantaneous Microbial Lethality Rate L = 10^((T-121.11)/10) [min/min] *)
    rPrevLethalityRate              : REAL := 0.0;      (* Previous Scan Lethality Rate for Trapezoidal Integration [min/min] *)

    (* PackML Multi-Stage Sequence Timers & Phase Tracking *)
    tPackML_StateTimer              : REAL := 0.0; (* Current PackML Operating State Duration Timer [s] *)
    tPurgeSweepDuration             : REAL := 0.0; (* Saturated Steam Atmospheric Air Purge Sweep Timer [s] *)
    tInfeedTransferTimer            : REAL := 0.0; (* Multi-Basket Infeed Loading Sequence Timer [s] *)
    tOutfeedTransferTimer           : REAL := 0.0; (* Multi-Basket Outfeed Hydrolock Transfer Sequence Timer [s] *)
    tEmergencyDepressTimer          : REAL := 0.0; (* Emergency Depressurization Safe State Timer [s] *)
    nBatchSequenceCounter           : INT  := 0;   (* Sterilization Production Cycle Batch Index Counter *)

    (* Projected Gradient Descent MPC Tuning & Actuator Bounds *)
    rPGD_Alpha_Step                 : REAL := 0.0150; (* PGD Optimization Convergence Step Size Alpha *)
    rMaxSlew_SteamValve             : REAL := 2.0;    (* Maximum Allowable Steam Valve Slew Rate [ % / scan ] *)
    rMaxSlew_AirValve               : REAL := 3.0;    (* Maximum Allowable Air Ballast Valve Slew Rate [ % / scan ] *)
    rMaxSlew_ReliefValve            : REAL := 4.0;    (* Maximum Allowable Relief Vent Valve Slew Rate [ % / scan ] *)
    rMaxSlew_QuenchValve            : REAL := 2.5;    (* Maximum Allowable Quench Water Valve Slew Rate [ % / scan ] *)
    rTempCmd_Steam                  : REAL := 0.0;    (* Intermediate PGD Steam Valve Actuator Scratch Variable [%] *)
    rTempCmd_Air                    : REAL := 0.0;    (* Intermediate PGD Air Ballast Actuator Scratch Variable [%] *)
    rTempCmd_Relief                 : REAL := 0.0;    (* Intermediate PGD Relief Vent Actuator Scratch Variable [%] *)
    rTempCmd_Quench                 : REAL := 0.0;    (* Intermediate PGD Quench Water Actuator Scratch Variable [%] *)

    (* ISA-18.2 Multi-Tiered Alarm Thresholds & Hysteresis State Variables *)
    bAlarmHH_Pressure_Active        : BOOL := FALSE; (* Retort Vessel Chamber High-High Pressure Alarm Active [BOOL] *)
    bAlarmH_Pressure_Active         : BOOL := FALSE; (* Retort Vessel Chamber High Pressure Alarm Active [BOOL] *)
    bAlarmL_Pressure_Active         : BOOL := FALSE; (* Retort Vessel Chamber Low Pressure Alarm Active [BOOL] *)
    bAlarmLL_Pressure_Active        : BOOL := FALSE; (* Retort Vessel Chamber Low-Low Pressure Alarm Active [BOOL] *)
    bAlarmHH_Temp_Active            : BOOL := FALSE; (* Retort Vessel High-High Temperature Alarm Active [BOOL] *)
    bAlarmH_Temp_Active             : BOOL := FALSE; (* Retort Vessel High Temperature Alarm Active [BOOL] *)
    bAlarmL_Temp_Active             : BOOL := FALSE; (* Retort Vessel Low Temperature Alarm Active [BOOL] *)
    bAlarmLL_Temp_Active            : BOOL := FALSE; (* Retort Vessel Low-Low Temperature Alarm Active [BOOL] *)
    bAlarmHH_DeltaP_Active          : BOOL := FALSE; (* Container Seam Burst Hazard High-High Differential Pressure [BOOL] *)
    bAlarmLL_DeltaP_Active          : BOOL := FALSE; (* Container Paneling Implosion Hazard Low-Low Differential Pressure [BOOL] *)
    bAlarmLL_DoorGasket_Active      : BOOL := FALSE; (* Pneumatic Door Inflatable Gasket Seal Low-Low Pressure Loss [BOOL] *)
    bAlarmHH_Estop_Active           : BOOL := FALSE; (* Safety Emergency Stop Circuit Tripped Alarm [BOOL] *)

    rDeadband_Pressure              : REAL := 0.10;  (* ISA-18.2 Retort Chamber Pressure Trip Deadband Hysteresis [bar] *)
    rDeadband_Temp                  : REAL := 0.50;  (* ISA-18.2 Retort Chamber Temperature Trip Deadband Hysteresis [deg C] *)
    rDeadband_DeltaP                : REAL := 0.05;  (* ISA-18.2 Container Wall Differential Pressure Trip Deadband [bar] *)
    rDeadband_Gasket                : REAL := 0.20;  (* Inflatable Door Gasket Seal Trip Deadband Hysteresis [bar] *)

    (* Actuator Hardware Safety Interlock & Clamping Auxiliaries *)
    rRawSteamCmd                    : REAL := 0.0; (* Unclamped MPC Steam Modulating Valve Command [%] *)
    rRawAirCmd                      : REAL := 0.0; (* Unclamped MPC Air Ballast Modulating Valve Command [%] *)
    rRawReliefCmd                   : REAL := 0.0; (* Unclamped MPC Overpressure Relief Modulating Valve Command [%] *)
    rRawQuenchCmd                   : REAL := 0.0; (* Unclamped MPC Quench Water Modulating Valve Command [%] *)
END_VAR
"""
    parts.append(var_internal)

    # --------------------------------------------------------------------------------------------------
    # PHASE 0: ONE-TIME DETERMINISTIC INITIALIZATION
    # --------------------------------------------------------------------------------------------------
    phase0 = """
(* ==================================================================================================================== *)
(* PHASE 0: ONE-TIME DETERMINISTIC INITIALIZATION OF DISCRETE STATE-SPACE & MPC MATRICES                                *)
(* ==================================================================================================================== *)
IF NOT bInitialized THEN
    (* -------------------------------------------------------------------------------------------------------------- *)
    (* 4x4 Discrete State-Space Model Matrix A (Dynamic Plant Poles & Thermal Capacitance Transitions)                *)
    (* States: x1: Temp Error [deg C], x2: Pressure Error [bar], x3: Can Core Model Error [deg C], x4: Lethality F0   *)
    (* -------------------------------------------------------------------------------------------------------------- *)
    matA[1, 1] := 0.96250; matA[1, 2] := 0.04120; matA[1, 3] := 0.01500; matA[1, 4] := 0.00000;
    matA[2, 1] := 0.03800; matA[2, 2] := 0.91500; matA[2, 3] := 0.00000; matA[2, 4] := 0.00000;
    matA[3, 1] := 0.08200; matA[3, 2] := 0.00000; matA[3, 3] := 0.91800; matA[3, 4] := 0.00000;
    matA[4, 1] := 0.00000; matA[4, 2] := 0.00000; matA[4, 3] := 0.01450; matA[4, 4] := 1.00000;

    (* -------------------------------------------------------------------------------------------------------------- *)
    (* 4x4 Discrete Control Input Coupling Matrix B (Steam, Air Ballast, Relief Vent, Quench Water Valves)           *)
    (* Inputs: u1: Steam [%], u2: Air Ballast [%], u3: Relief Vent [%], u4: Quench Water [%]                          *)
    (* -------------------------------------------------------------------------------------------------------------- *)
    matB[1, 1] := 0.05200; matB[1, 2] := -0.00800; matB[1, 3] := -0.04100; matB[1, 4] := -0.06500;
    matB[2, 1] := 0.08500; matB[2, 2] :=  0.11200; matB[2, 3] := -0.14500; matB[2, 4] := -0.09200;
    matB[3, 1] := 0.00420; matB[3, 2] :=  0.00000; matB[3, 3] := -0.00250; matB[3, 4] := -0.01800;
    matB[4, 1] := 0.00000; matB[4, 2] :=  0.00000; matB[4, 3] :=  0.00000; matB[4, 4] :=  0.00000;

    (* -------------------------------------------------------------------------------------------------------------- *)
    (* 4x4 Discrete Measurement Output Matrix C (State Observation Mapping)                                           *)
    (* -------------------------------------------------------------------------------------------------------------- *)
    matC[1, 1] := 1.00000; matC[1, 2] := 0.00000; matC[1, 3] := 0.00000; matC[1, 4] := 0.00000;
    matC[2, 1] := 0.00000; matC[2, 2] := 1.00000; matC[2, 3] := 0.00000; matC[2, 4] := 0.00000;
    matC[3, 1] := 0.00000; matC[3, 2] := 0.00000; matC[3, 3] := 1.00000; matC[3, 4] := 0.00000;
    matC[4, 1] := 0.00000; matC[4, 2] := 0.00000; matC[4, 3] := 0.00000; matC[4, 4] := 1.00000;

    (* -------------------------------------------------------------------------------------------------------------- *)
    (* 4x4 Discrete Feedthrough Direct Coupling Matrix D                                                              *)
    (* -------------------------------------------------------------------------------------------------------------- *)
    matD[1, 1] := 0.00000; matD[1, 2] := 0.00000; matD[1, 3] := 0.00000; matD[1, 4] := 0.00000;
    matD[2, 1] := 0.00000; matD[2, 2] := 0.00000; matD[2, 3] := 0.00000; matD[2, 4] := 0.00000;
    matD[3, 1] := 0.00000; matD[3, 2] := 0.00000; matD[3, 3] := 0.00000; matD[3, 4] := 0.00000;
    matD[4, 1] := 0.00000; matD[4, 2] := 0.00000; matD[4, 3] := 0.00000; matD[4, 4] := 0.00000;

    (* -------------------------------------------------------------------------------------------------------------- *)
    (* Model Predictive Control Quadratic Cost State Penalty Weighting Matrix Q                                       *)
    (* -------------------------------------------------------------------------------------------------------------- *)
    matQ[1, 1] := 15.0000; matQ[1, 2] :=  0.0000; matQ[1, 3] :=  0.0000; matQ[1, 4] :=  0.0000;
    matQ[2, 1] :=  0.0000; matQ[2, 2] := 35.0000; matQ[2, 3] :=  0.0000; matQ[2, 4] :=  0.0000;
    matQ[3, 1] :=  0.0000; matQ[3, 2] :=  0.0000; matQ[3, 3] := 20.0000; matQ[3, 4] :=  0.0000;
    matQ[4, 1] :=  0.0000; matQ[4, 2] :=  0.0000; matQ[4, 3] :=  0.0000; matQ[4, 4] := 50.0000;

    (* -------------------------------------------------------------------------------------------------------------- *)
    (* Model Predictive Control Actuator Slew Rate Suppression Penalty Matrix R                                       *)
    (* -------------------------------------------------------------------------------------------------------------- *)
    matR[1, 1] := 0.80000; matR[1, 2] := 0.00000; matR[1, 3] := 0.00000; matR[1, 4] := 0.00000;
    matR[2, 1] := 0.00000; matR[2, 2] := 1.20000; matR[2, 3] := 0.00000; matR[2, 4] := 0.00000;
    matR[3, 1] := 0.00000; matR[3, 2] := 0.00000; matR[3, 3] := 1.50000; matR[3, 4] := 0.00000;
    matR[4, 1] := 0.00000; matR[4, 2] := 0.00000; matR[4, 3] := 0.00000; matR[4, 4] := 0.50000;

    (* -------------------------------------------------------------------------------------------------------------- *)
    (* Model Predictive Control Terminal Horizon State Penalty Matrix P                                               *)
    (* -------------------------------------------------------------------------------------------------------------- *)
    matP[1, 1] := 30.0000; matP[1, 2] :=  0.0000; matP[1, 3] :=  0.0000; matP[1, 4] :=   0.0000;
    matP[2, 1] :=  0.0000; matP[2, 2] := 70.0000; matP[2, 3] :=  0.0000; matP[2, 4] :=   0.0000;
    matP[3, 1] :=  0.0000; matP[3, 2] :=  0.0000; matP[3, 3] := 40.0000; matP[3, 4] :=   0.0000;
    matP[4, 1] :=  0.0000; matP[4, 2] :=  0.0000; matP[4, 3] :=  0.0000; matP[4, 4] := 100.0000;

    (* Initialize Historical Smoothing Buffers *)
    rPT_Hist[0] := 0.0; rPT_Hist[1] := 0.0; rPT_Hist[2] := 0.0; rPT_Hist[3] := 0.0; rPT_Hist[4] := 0.0;
    rTT_Hist[0] := 20.0; rTT_Hist[1] := 20.0; rTT_Hist[2] := 20.0; rTT_Hist[3] := 20.0; rTT_Hist[4] := 20.0;

    (* Default State Machine Assignment *)
    nPackML_State := 10; (* Initial State: STATE_01_VESSEL_LOAD *)
    bInitialized := TRUE;
END_IF;
"""
    parts.append(phase0)

    # --------------------------------------------------------------------------------------------------
    # PHASE 1: 2oo3 TMR SENSOR VOTING WITH 500ms DISCREPANCY TIMERS
    # --------------------------------------------------------------------------------------------------
    phase1 = """
(* ==================================================================================================================== *)
(* PHASE 1: 2oo3 TRIPLE MODULAR REDUNDANCY (TMR) SENSOR VOTING WITH 500ms DISCREPANCY TIMERS                           *)
(* ==================================================================================================================== *)

(* ------------------------------------------------------------------------------------------------------------------ *)
(* SUB-SECTION 1.1: RETORT VESSEL PRESSURE SENSORS (PT101A, PT101B, PT101C) ARBITRATION                              *)
(* ------------------------------------------------------------------------------------------------------------------ *)
rDiff_PT_AB := ABS(rVesselPressure_PT101A - rVesselPressure_PT101B);
rDiff_PT_BC := ABS(rVesselPressure_PT101B - rVesselPressure_PT101C);
rDiff_PT_CA := ABS(rVesselPressure_PT101C - rVesselPressure_PT101A);

(* Discrepancy Debounce Timers (Preset = 0.500 s, Threshold = 0.150 bar) *)
IF rDiff_PT_AB > 0.150 THEN
    tTimer_PT_DiscAB := tTimer_PT_DiscAB + rCycleTimeStep_Ts;
ELSE
    tTimer_PT_DiscAB := 0.0;
END_IF;

IF rDiff_PT_BC > 0.150 THEN
    tTimer_PT_DiscBC := tTimer_PT_DiscBC + rCycleTimeStep_Ts;
ELSE
    tTimer_PT_DiscBC := 0.0;
END_IF;

IF rDiff_PT_CA > 0.150 THEN
    tTimer_PT_DiscCA := tTimer_PT_DiscCA + rCycleTimeStep_Ts;
ELSE
    tTimer_PT_DiscCA := 0.0;
END_IF;

(* Channel Fault Discrimination Based on Pairwise Persistence (500 ms) *)
IF (tTimer_PT_DiscAB > 0.500) AND (tTimer_PT_DiscCA > 0.500) THEN
    bHealth_PTA := FALSE; (* Channel A Diverged from Both B and C *)
END_IF;

IF (tTimer_PT_DiscAB > 0.500) AND (tTimer_PT_DiscBC > 0.500) THEN
    bHealth_PTB := FALSE; (* Channel B Diverged from Both A and C *)
END_IF;

IF (tTimer_PT_DiscBC > 0.500) AND (tTimer_PT_DiscCA > 0.500) THEN
    bHealth_PTC := FALSE; (* Channel C Diverged from Both A and B *)
END_IF;

(* Operator Fault Reset Logic *)
IF bAckAlarm THEN
    bHealth_PTA := TRUE;
    bHealth_PTB := TRUE;
    bHealth_PTC := TRUE;
    tTimer_PT_DiscAB := 0.0;
    tTimer_PT_DiscBC := 0.0;
    tTimer_PT_DiscCA := 0.0;
END_IF;

(* Healthy Channel Count Computation *)
nHealthyCount_PT := 0;
IF bHealth_PTA THEN nHealthyCount_PT := nHealthyCount_PT + 1; END_IF;
IF bHealth_PTB THEN nHealthyCount_PT := nHealthyCount_PT + 1; END_IF;
IF bHealth_PTC THEN nHealthyCount_PT := nHealthyCount_PT + 1; END_IF;

(* 2oo3 Median Voting & Graceful Degradation Logic *)
IF nHealthyCount_PT = 3 THEN
    (* Full Triple Modular Redundancy - Standard Median Selection *)
    IF ((rVesselPressure_PT101A >= rVesselPressure_PT101B) AND (rVesselPressure_PT101A <= rVesselPressure_PT101C)) OR
       ((rVesselPressure_PT101A <= rVesselPressure_PT101B) AND (rVesselPressure_PT101A >= rVesselPressure_PT101C)) THEN
        rVoted_VesselPressure := rVesselPressure_PT101A;
    ELSIF ((rVesselPressure_PT101B >= rVesselPressure_PT101A) AND (rVesselPressure_PT101B <= rVesselPressure_PT101C)) OR
          ((rVesselPressure_PT101B <= rVesselPressure_PT101A) AND (rVesselPressure_PT101B >= rVesselPressure_PT101C)) THEN
        rVoted_VesselPressure := rVesselPressure_PT101B;
    ELSE
        rVoted_VesselPressure := rVesselPressure_PT101C;
    END_IF;
ELSIF nHealthyCount_PT = 2 THEN
    (* Bumpless Degradation to 2-Channel Dual Redundancy Arithmetic Mean *)
    IF bHealth_PTA AND bHealth_PTB THEN
        rVoted_VesselPressure := 0.50 * (rVesselPressure_PT101A + rVesselPressure_PT101B);
    ELSIF bHealth_PTB AND bHealth_PTC THEN
        rVoted_VesselPressure := 0.50 * (rVesselPressure_PT101B + rVesselPressure_PT101C);
    ELSE
        rVoted_VesselPressure := 0.50 * (rVesselPressure_PT101C + rVesselPressure_PT101A);
    END_IF;
ELSIF nHealthyCount_PT = 1 THEN
    (* Single Channel Fallback with Warning Flag *)
    IF bHealth_PTA THEN
        rVoted_VesselPressure := rVesselPressure_PT101A;
    ELSIF bHealth_PTB THEN
        rVoted_VesselPressure := rVesselPressure_PT101B;
    ELSE
        rVoted_VesselPressure := rVesselPressure_PT101C;
    END_IF;
ELSE
    (* Total Sensor Bus Collapse: Force Safe Default & Trip *)
    rVoted_VesselPressure := 4.50; (* Force Overpressure Trip Condition *)
END_IF;


(* ------------------------------------------------------------------------------------------------------------------ *)
(* SUB-SECTION 1.2: RETORT VESSEL TEMPERATURE SENSORS (TT101A, TT101B, TT101C) ARBITRATION                           *)
(* ------------------------------------------------------------------------------------------------------------------ *)
rDiff_TT_AB := ABS(rVesselTemp_TT101A - rVesselTemp_TT101B);
rDiff_TT_BC := ABS(rVesselTemp_TT101B - rVesselTemp_TT101C);
rDiff_TT_CA := ABS(rVesselTemp_TT101C - rVesselTemp_TT101A);

(* Discrepancy Debounce Timers (Preset = 0.500 s, Threshold = 0.800 deg C) *)
IF rDiff_TT_AB > 0.800 THEN
    tTimer_TT_DiscAB := tTimer_TT_DiscAB + rCycleTimeStep_Ts;
ELSE
    tTimer_TT_DiscAB := 0.0;
END_IF;

IF rDiff_TT_BC > 0.800 THEN
    tTimer_TT_DiscBC := tTimer_TT_DiscBC + rCycleTimeStep_Ts;
ELSE
    tTimer_TT_DiscBC := 0.0;
END_IF;

IF rDiff_TT_CA > 0.800 THEN
    tTimer_TT_DiscCA := tTimer_TT_DiscCA + rCycleTimeStep_Ts;
ELSE
    tTimer_TT_DiscCA := 0.0;
END_IF;

(* Temperature Channel Fault Discrimination *)
IF (tTimer_TT_DiscAB > 0.500) AND (tTimer_TT_DiscCA > 0.500) THEN
    bHealth_TTA := FALSE;
END_IF;

IF (tTimer_TT_DiscAB > 0.500) AND (tTimer_TT_DiscBC > 0.500) THEN
    bHealth_TTB := FALSE;
END_IF;

IF (tTimer_TT_DiscBC > 0.500) AND (tTimer_TT_DiscCA > 0.500) THEN
    bHealth_TTC := FALSE;
END_IF;

IF bAckAlarm THEN
    bHealth_TTA := TRUE;
    bHealth_TTB := TRUE;
    bHealth_TTC := TRUE;
    tTimer_TT_DiscAB := 0.0;
    tTimer_TT_DiscBC := 0.0;
    tTimer_TT_DiscCA := 0.0;
END_IF;

nHealthyCount_TT := 0;
IF bHealth_TTA THEN nHealthyCount_TT := nHealthyCount_TT + 1; END_IF;
IF bHealth_TTB THEN nHealthyCount_TT := nHealthyCount_TT + 1; END_IF;
IF bHealth_TTC THEN nHealthyCount_TT := nHealthyCount_TT + 1; END_IF;

(* 2oo3 Temperature Median Voting *)
IF nHealthyCount_TT = 3 THEN
    IF ((rVesselTemp_TT101A >= rVesselTemp_TT101B) AND (rVesselTemp_TT101A <= rVesselTemp_TT101C)) OR
       ((rVesselTemp_TT101A <= rVesselTemp_TT101B) AND (rVesselTemp_TT101A >= rVesselTemp_TT101C)) THEN
        rVoted_VesselTemp := rVesselTemp_TT101A;
    ELSIF ((rVesselTemp_TT101B >= rVesselTemp_TT101A) AND (rVesselTemp_TT101B <= rVesselTemp_TT101C)) OR
          ((rVesselTemp_TT101B <= rVesselTemp_TT101A) AND (rVesselTemp_TT101B >= rVesselTemp_TT101C)) THEN
        rVoted_VesselTemp := rVesselTemp_TT101B;
    ELSE
        rVoted_VesselTemp := rVesselTemp_TT101C;
    END_IF;
ELSIF nHealthyCount_TT = 2 THEN
    IF bHealth_TTA AND bHealth_TTB THEN
        rVoted_VesselTemp := 0.50 * (rVesselTemp_TT101A + rVesselTemp_TT101B);
    ELSIF bHealth_TTB AND bHealth_TTC THEN
        rVoted_VesselTemp := 0.50 * (rVesselTemp_TT101B + rVesselTemp_TT101C);
    ELSE
        rVoted_VesselTemp := 0.50 * (rVesselTemp_TT101C + rVesselTemp_TT101A);
    END_IF;
ELSIF nHealthyCount_TT = 1 THEN
    IF bHealth_TTA THEN
        rVoted_VesselTemp := rVesselTemp_TT101A;
    ELSIF bHealth_TTB THEN
        rVoted_VesselTemp := rVesselTemp_TT101B;
    ELSE
        rVoted_VesselTemp := rVesselTemp_TT101C;
    END_IF;
ELSE
    rVoted_VesselTemp := 140.0; (* Force Over-Temperature Emergency Safe Trip *)
END_IF;


(* ------------------------------------------------------------------------------------------------------------------ *)
(* SUB-SECTION 1.3: PRODUCT COLD-SPOT CAN CORE TELEMETRY SENSORS (TT102A, TT102B, TT102C) ARBITRATION                *)
(* ------------------------------------------------------------------------------------------------------------------ *)
rDiff_CT_AB := ABS(rCanCoreTemp_TT102A - rCanCoreTemp_TT102B);
rDiff_CT_BC := ABS(rCanCoreTemp_TT102B - rCanCoreTemp_TT102C);
rDiff_CT_CA := ABS(rCanCoreTemp_TT102C - rCanCoreTemp_TT102A);

(* Core Telemetry Discrepancy Debounce (Preset = 0.500 s, Threshold = 1.200 deg C) *)
IF rDiff_CT_AB > 1.200 THEN
    tTimer_CT_DiscAB := tTimer_CT_DiscAB + rCycleTimeStep_Ts;
ELSE
    tTimer_CT_DiscAB := 0.0;
END_IF;

IF rDiff_CT_BC > 1.200 THEN
    tTimer_CT_DiscBC := tTimer_CT_DiscBC + rCycleTimeStep_Ts;
ELSE
    tTimer_CT_DiscBC := 0.0;
END_IF;

IF rDiff_CT_CA > 1.200 THEN
    tTimer_CT_DiscCA := tTimer_CT_DiscCA + rCycleTimeStep_Ts;
ELSE
    tTimer_CT_DiscCA := 0.0;
END_IF;

IF (tTimer_CT_DiscAB > 0.500) AND (tTimer_CT_DiscCA > 0.500) THEN
    bHealth_CTA := FALSE;
END_IF;

IF (tTimer_CT_DiscAB > 0.500) AND (tTimer_CT_DiscBC > 0.500) THEN
    bHealth_CTB := FALSE;
END_IF;

IF (tTimer_CT_DiscBC > 0.500) AND (tTimer_CT_DiscCA > 0.500) THEN
    bHealth_CTC := FALSE;
END_IF;

IF bAckAlarm THEN
    bHealth_CTA := TRUE;
    bHealth_CTB := TRUE;
    bHealth_CTC := TRUE;
    tTimer_CT_DiscAB := 0.0;
    tTimer_CT_DiscBC := 0.0;
    tTimer_CT_DiscCA := 0.0;
END_IF;

nHealthyCount_CT := 0;
IF bHealth_CTA THEN nHealthyCount_CT := nHealthyCount_CT + 1; END_IF;
IF bHealth_CTB THEN nHealthyCount_CT := nHealthyCount_CT + 1; END_IF;
IF bHealth_CTC THEN nHealthyCount_CT := nHealthyCount_CT + 1; END_IF;

(* For Food Safety Conservatism: Cold-Spot Temperature is Evaluated as Minimum of Healthy Sensors *)
IF nHealthyCount_CT = 3 THEN
    (* Select Minimum Temperature to Guarantee Minimum Delivered Thermal Lethality *)
    IF (rCanCoreTemp_TT102A <= rCanCoreTemp_TT102B) AND (rCanCoreTemp_TT102A <= rCanCoreTemp_TT102C) THEN
        rVoted_CanCoreTemp := rCanCoreTemp_TT102A;
    ELSIF (rCanCoreTemp_TT102B <= rCanCoreTemp_TT102A) AND (rCanCoreTemp_TT102B <= rCanCoreTemp_TT102C) THEN
        rVoted_CanCoreTemp := rCanCoreTemp_TT102B;
    ELSE
        rVoted_CanCoreTemp := rCanCoreTemp_TT102C;
    END_IF;
ELSIF nHealthyCount_CT = 2 THEN
    IF bHealth_CTA AND bHealth_CTB THEN
        IF rCanCoreTemp_TT102A < rCanCoreTemp_TT102B THEN
            rVoted_CanCoreTemp := rCanCoreTemp_TT102A;
        ELSE
            rVoted_CanCoreTemp := rCanCoreTemp_TT102B;
        END_IF;
    ELSIF bHealth_CTB AND bHealth_CTC THEN
        IF rCanCoreTemp_TT102B < rCanCoreTemp_TT102C THEN
            rVoted_CanCoreTemp := rCanCoreTemp_TT102B;
        ELSE
            rVoted_CanCoreTemp := rCanCoreTemp_TT102C;
        END_IF;
    ELSE
        IF rCanCoreTemp_TT102C < rCanCoreTemp_TT102A THEN
            rVoted_CanCoreTemp := rCanCoreTemp_TT102C;
        ELSE
            rVoted_CanCoreTemp := rCanCoreTemp_TT102A;
        END_IF;
    END_IF;
ELSIF nHealthyCount_CT = 1 THEN
    IF bHealth_CTA THEN
        rVoted_CanCoreTemp := rCanCoreTemp_TT102A;
    ELSIF bHealth_CTB THEN
        rVoted_CanCoreTemp := rCanCoreTemp_TT102B;
    ELSE
        rVoted_CanCoreTemp := rCanCoreTemp_TT102C;
    END_IF;
ELSE
    (* Model-Based Fallback when All Telemetry Probes are Unavailable *)
    rVoted_CanCoreTemp := rEstimated_CoreModelTemp;
END_IF;

(* Pack Diagnostic Bits into dwSensorFaultWord *)
dwSensorFaultWord := 16#00000000;
IF NOT bHealth_PTA THEN dwSensorFaultWord := dwSensorFaultWord OR 16#00000001; END_IF;
IF NOT bHealth_PTB THEN dwSensorFaultWord := dwSensorFaultWord OR 16#00000002; END_IF;
IF NOT bHealth_PTC THEN dwSensorFaultWord := dwSensorFaultWord OR 16#00000004; END_IF;
IF NOT bHealth_TTA THEN dwSensorFaultWord := dwSensorFaultWord OR 16#00000010; END_IF;
IF NOT bHealth_TTB THEN dwSensorFaultWord := dwSensorFaultWord OR 16#00000020; END_IF;
IF NOT bHealth_TTC THEN dwSensorFaultWord := dwSensorFaultWord OR 16#00000040; END_IF;
IF NOT bHealth_CTA THEN dwSensorFaultWord := dwSensorFaultWord OR 16#00000100; END_IF;
IF NOT bHealth_CTB THEN dwSensorFaultWord := dwSensorFaultWord OR 16#00000200; END_IF;
IF NOT bHealth_CTC THEN dwSensorFaultWord := dwSensorFaultWord OR 16#00000400; END_IF;
"""
    parts.append(phase1)

    # --------------------------------------------------------------------------------------------------
    # PHASE 2: FIRST-PRINCIPLES THERMODYNAMICS, ANTOINE VAPOR PRESSURE & CAN EXPANSION
    # --------------------------------------------------------------------------------------------------
    phase2 = """
(* ==================================================================================================================== *)
(* PHASE 2: FIRST-PRINCIPLES THERMODYNAMICS, ANTOINE VAPOR PRESSURE & CAN EXPANSION                                    *)
(* ==================================================================================================================== *)

(* ------------------------------------------------------------------------------------------------------------------ *)
(* SUB-SECTION 2.1: REAL-TIME SATURATED STEAM VAPOR PRESSURE CALCULATION (ANTOINE EQUATION)                           *)
(* log10(P_sat [bar]) = A - (B / (T [deg C] + C))                                                                     *)
(* ------------------------------------------------------------------------------------------------------------------ *)
IF rVoted_VesselTemp > 0.0 THEN
    rCalculated_Psat := EXPT(10.0, (rAntoine_A - (rAntoine_B / (rVoted_VesselTemp + rAntoine_C))));
ELSE
    rCalculated_Psat := 0.01;
END_IF;

(* ------------------------------------------------------------------------------------------------------------------ *)
(* SUB-SECTION 2.2: LUMPED BIOT-FOURIER THERMAL CONDUCTION MODEL FOR PRODUCT COLD-SPOT                                *)
(* dT_core/dt = (1 / tau_can) * (T_chamber - T_core)                                                                  *)
(* ------------------------------------------------------------------------------------------------------------------ *)
rEstimated_CoreModelTemp := rEstimated_CoreModelTemp + (rCycleTimeStep_Ts / rCanCore_ThermalTau) * (rVoted_VesselTemp - rEstimated_CoreModelTemp);

(* ------------------------------------------------------------------------------------------------------------------ *)
(* SUB-SECTION 2.3: FIRST-PRINCIPLES FOOD CONTAINER INTERNAL PRESSURE MODEL                                            *)
(* P_can = P_sat(T_core) + P_headspace0 * ((T_core + 273.15) / (T_fill + 273.15))                                     *)
(* ------------------------------------------------------------------------------------------------------------------ *)
IF rVoted_CanCoreTemp > 0.0 THEN
    rEstimated_Pcan := EXPT(10.0, (rAntoine_A - (rAntoine_B / (rVoted_CanCoreTemp + rAntoine_C)))) +
                       rInitialHeadspacePressure * ((rVoted_CanCoreTemp + 273.15) / (rSealingTemp_Fill + 273.15));
ELSE
    rEstimated_Pcan := rInitialHeadspacePressure;
END_IF;

(* Differential Pressure Across Packaging Walls: Delta_P = P_can - P_vessel *)
rDifferentialPressure := rEstimated_Pcan - rVoted_VesselPressure;

(* ------------------------------------------------------------------------------------------------------------------ *)
(* SUB-SECTION 2.4: CONTINUOUS MICROBIAL THERMAL LETHALITY F0 INTEGRATION                                             *)
(* L = 10^((T_core - 121.11) / 10.0)                                                                                  *)
(* Delta_F0 = 0.5 * (L[k] + L[k-1]) * (Ts / 60.0) [min]                                                               *)
(* ------------------------------------------------------------------------------------------------------------------ *)
IF rVoted_CanCoreTemp >= 90.0 THEN
    rInstantaneousLethalityRate := EXPT(10.0, ((rVoted_CanCoreTemp - rLethality_T_Ref) / rLethality_Z_Val));
ELSE
    rInstantaneousLethalityRate := 0.0;
END_IF;

(* Execute Trapezoidal Numerical Integration *)
IF (nPackML_State >= 40) AND (nPackML_State <= 90) THEN
    rAccumulated_F0 := rAccumulated_F0 + 0.50 * (rInstantaneousLethalityRate + rPrevLethalityRate) * (rCycleTimeStep_Ts / 60.0);
END_IF;
rPrevLethalityRate := rInstantaneousLethalityRate;

(* Estimated Remaining Sterilization Hold Time *)
IF (rInstantaneousLethalityRate > 0.05) AND (rAccumulated_F0 < rTargetF0_Lethality) THEN
    rHoldRemainingTime := ((rTargetF0_Lethality - rAccumulated_F0) / rInstantaneousLethalityRate) * 60.0;
ELSIF rAccumulated_F0 >= rTargetF0_Lethality THEN
    rHoldRemainingTime := 0.0;
ELSE
    rHoldRemainingTime := 999.0;
END_IF;
"""
    parts.append(phase2)

    # --------------------------------------------------------------------------------------------------
    # PHASE 3: SAVITZKY-GOLAY 5-POINT POLYNOMIAL FILTERING & DERIVATIVE ESTIMATION
    # --------------------------------------------------------------------------------------------------
    phase3 = """
(* ==================================================================================================================== *)
(* PHASE 3: SAVITZKY-GOLAY 5-POINT POLYNOMIAL FILTERING & DERIVATIVE ESTIMATION                                         *)
(* ==================================================================================================================== *)

(* Update Shift Registers (History Window: 0 = Current, 4 = Oldest) *)
rPT_Hist[4] := rPT_Hist[3];
rPT_Hist[3] := rPT_Hist[2];
rPT_Hist[2] := rPT_Hist[1];
rPT_Hist[1] := rPT_Hist[0];
rPT_Hist[0] := rVoted_VesselPressure;

rTT_Hist[4] := rTT_Hist[3];
rTT_Hist[3] := rTT_Hist[2];
rTT_Hist[2] := rTT_Hist[1];
rTT_Hist[1] := rTT_Hist[0];
rTT_Hist[0] := rVoted_VesselTemp;

(* ------------------------------------------------------------------------------------------------------------------ *)
(* Savitzky-Golay 5-Point Quadratic Smoothing Convolution:                                                            *)
(* Y_filt = (-3*x0 + 12*x1 + 17*x2 + 12*x3 - 3*x4) / 35                                                               *)
(* ------------------------------------------------------------------------------------------------------------------ *)
rPT_Filtered := (-3.0 * rPT_Hist[4] + 12.0 * rPT_Hist[3] + 17.0 * rPT_Hist[2] + 12.0 * rPT_Hist[1] - 3.0 * rPT_Hist[0]) / 35.0;
rTT_Filtered := (-3.0 * rTT_Hist[4] + 12.0 * rTT_Hist[3] + 17.0 * rTT_Hist[2] + 12.0 * rTT_Hist[1] - 3.0 * rTT_Hist[0]) / 35.0;

(* ------------------------------------------------------------------------------------------------------------------ *)
(* Savitzky-Golay 5-Point First-Derivative Convolution:                                                               *)
(* dY/dt = (-2*x4 - 1*x3 + 0*x2 + 1*x1 + 2*x0) / (10 * Ts)                                                           *)
(* ------------------------------------------------------------------------------------------------------------------ *)
IF rCycleTimeStep_Ts > 0.001 THEN
    rPT_DerivRate := (-2.0 * rPT_Hist[4] - 1.0 * rPT_Hist[3] + 1.0 * rPT_Hist[1] + 2.0 * rPT_Hist[0]) / (10.0 * rCycleTimeStep_Ts);
    rTT_DerivRate := (-2.0 * rTT_Hist[4] - 1.0 * rTT_Hist[3] + 1.0 * rTT_Hist[1] + 2.0 * rTT_Hist[0]) / (10.0 * rCycleTimeStep_Ts);
ELSE
    rPT_DerivRate := 0.0;
    rTT_DerivRate := 0.0;
END_IF;
"""
    parts.append(phase3)

    # --------------------------------------------------------------------------------------------------
    # PHASE 4: FIRST-PRINCIPLES CYBER-PHYSICAL STATE-SPACE ESTIMATION (x[k+1] = A*x[k] + B*u[k])
    # --------------------------------------------------------------------------------------------------
    phase4 = """
(* ==================================================================================================================== *)
(* PHASE 4: FIRST-PRINCIPLES CYBER-PHYSICAL STATE-SPACE ESTIMATION (x[k+1] = A*x[k] + B*u[k])                           *)
(* ==================================================================================================================== *)

(* ------------------------------------------------------------------------------------------------------------------ *)
(* State Tracking Errors Relative to Dynamic Recipe Trajectories:                                                     *)
(* x1 = T_chamber - T_ref                                                                                             *)
(* x2 = P_chamber - (P_sat + OverpressureOffset)                                                                      *)
(* x3 = T_core - T_core_model                                                                                         *)
(* x4 = F0 - F0_target                                                                                                *)
(* ------------------------------------------------------------------------------------------------------------------ *)
vecX[1] := rVoted_VesselTemp - vecX_Ref[1];
vecX[2] := rVoted_VesselPressure - vecX_Ref[2];
vecX[3] := rVoted_CanCoreTemp - rEstimated_CoreModelTemp;
vecX[4] := rAccumulated_F0 - vecX_Ref[4];

(* ------------------------------------------------------------------------------------------------------------------ *)
(* Unrolled Discrete State Propagation: x[k+1] = A * x[k] + B * u[k]                                                  *)
(* ------------------------------------------------------------------------------------------------------------------ *)
vecX_Next[1] := (matA[1, 1] * vecX[1] + matA[1, 2] * vecX[2] + matA[1, 3] * vecX[3] + matA[1, 4] * vecX[4]) +
                (matB[1, 1] * vecU_Current[1] + matB[1, 2] * vecU_Current[2] + matB[1, 3] * vecU_Current[3] + matB[1, 4] * vecU_Current[4]);

vecX_Next[2] := (matA[2, 1] * vecX[1] + matA[2, 2] * vecX[2] + matA[2, 3] * vecX[3] + matA[2, 4] * vecX[4]) +
                (matB[2, 1] * vecU_Current[1] + matB[2, 2] * vecU_Current[2] + matB[2, 3] * vecU_Current[3] + matB[2, 4] * vecU_Current[4]);

vecX_Next[3] := (matA[3, 1] * vecX[1] + matA[3, 2] * vecX[2] + matA[3, 3] * vecX[3] + matA[3, 4] * vecX[4]) +
                (matB[3, 1] * vecU_Current[1] + matB[3, 2] * vecU_Current[2] + matB[3, 3] * vecU_Current[3] + matB[3, 4] * vecU_Current[4]);

vecX_Next[4] := (matA[4, 1] * vecX[1] + matA[4, 2] * vecX[2] + matA[4, 3] * vecX[3] + matA[4, 4] * vecX[4]) +
                (matB[4, 1] * vecU_Current[1] + matB[4, 2] * vecU_Current[2] + matB[4, 3] * vecU_Current[3] + matB[4, 4] * vecU_Current[4]);

(* ------------------------------------------------------------------------------------------------------------------ *)
(* Cyber-Physical Observation Reconstruction: y = C * x + D * u                                                       *)
(* ------------------------------------------------------------------------------------------------------------------ *)
vecX_Hat[1] := (matC[1, 1] * vecX[1] + matC[1, 2] * vecX[2] + matC[1, 3] * vecX[3] + matC[1, 4] * vecX[4]);
vecX_Hat[2] := (matC[2, 1] * vecX[1] + matC[2, 2] * vecX[2] + matC[2, 3] * vecX[3] + matC[2, 4] * vecX[4]);
vecX_Hat[3] := (matC[3, 1] * vecX[1] + matC[3, 2] * vecX[2] + matC[3, 3] * vecX[3] + matC[3, 4] * vecX[4]);
vecX_Hat[4] := (matC[4, 1] * vecX[1] + matC[4, 2] * vecX[2] + matC[4, 3] * vecX[3] + matC[4, 4] * vecX[4]);
"""
    parts.append(phase4)

    # --------------------------------------------------------------------------------------------------
    # PHASE 5: RECEDING-HORIZON MPC OPTIMIZATION WITH PROJECTED GRADIENT DESCENT (PGD)
    # --------------------------------------------------------------------------------------------------
    phase5 = """
(* ==================================================================================================================== *)
(* PHASE 5: RECEDING-HORIZON MPC OPTIMIZATION WITH PROJECTED GRADIENT DESCENT (PGD)                                     *)
(* ==================================================================================================================== *)

(* ------------------------------------------------------------------------------------------------------------------ *)
(* SUB-SECTION 5.1: RECURSIVE FORWARD TRAJECTORY PREDICTION (HORIZON Np = 5)                                          *)
(* ------------------------------------------------------------------------------------------------------------------ *)
(* Horizon Step 1 Prediction *)
vecX_Pred1[1] := (matA[1, 1] * vecX[1] + matA[1, 2] * vecX[2] + matA[1, 3] * vecX[3] + matA[1, 4] * vecX[4]) +
                 (matB[1, 1] * vecU_Prev[1] + matB[1, 2] * vecU_Prev[2] + matB[1, 3] * vecU_Prev[3] + matB[1, 4] * vecU_Prev[4]);
vecX_Pred1[2] := (matA[2, 1] * vecX[1] + matA[2, 2] * vecX[2] + matA[2, 3] * vecX[3] + matA[2, 4] * vecX[4]) +
                 (matB[2, 1] * vecU_Prev[1] + matB[2, 2] * vecU_Prev[2] + matB[2, 3] * vecU_Prev[3] + matB[2, 4] * vecU_Prev[4]);
vecX_Pred1[3] := (matA[3, 1] * vecX[1] + matA[3, 2] * vecX[2] + matA[3, 3] * vecX[3] + matA[3, 4] * vecX[4]) +
                 (matB[3, 1] * vecU_Prev[1] + matB[3, 2] * vecU_Prev[2] + matB[3, 3] * vecU_Prev[3] + matB[3, 4] * vecU_Prev[4]);
vecX_Pred1[4] := (matA[4, 1] * vecX[1] + matA[4, 2] * vecX[2] + matA[4, 3] * vecX[3] + matA[4, 4] * vecX[4]) +
                 (matB[4, 1] * vecU_Prev[1] + matB[4, 2] * vecU_Prev[2] + matB[4, 3] * vecU_Prev[3] + matB[4, 4] * vecU_Prev[4]);

(* Horizon Step 2 Prediction *)
vecX_Pred2[1] := (matA[1, 1] * vecX_Pred1[1] + matA[1, 2] * vecX_Pred1[2] + matA[1, 3] * vecX_Pred1[3] + matA[1, 4] * vecX_Pred1[4]) +
                 (matB[1, 1] * vecU_Prev[1] + matB[1, 2] * vecU_Prev[2] + matB[1, 3] * vecU_Prev[3] + matB[1, 4] * vecU_Prev[4]);
vecX_Pred2[2] := (matA[2, 1] * vecX_Pred1[1] + matA[2, 2] * vecX_Pred1[2] + matA[2, 3] * vecX_Pred1[3] + matA[2, 4] * vecX_Pred1[4]) +
                 (matB[2, 1] * vecU_Prev[1] + matB[2, 2] * vecU_Prev[2] + matB[2, 3] * vecU_Prev[3] + matB[2, 4] * vecU_Prev[4]);
vecX_Pred2[3] := (matA[3, 1] * vecX_Pred1[1] + matA[3, 2] * vecX_Pred1[2] + matA[3, 3] * vecX_Pred1[3] + matA[3, 4] * vecX_Pred1[4]) +
                 (matB[3, 1] * vecU_Prev[1] + matB[3, 2] * vecU_Prev[2] + matB[3, 3] * vecU_Prev[3] + matB[3, 4] * vecU_Prev[4]);
vecX_Pred2[4] := (matA[4, 1] * vecX_Pred1[1] + matA[4, 2] * vecX_Pred1[2] + matA[4, 3] * vecX_Pred1[3] + matA[4, 4] * vecX_Pred1[4]) +
                 (matB[4, 1] * vecU_Prev[1] + matB[4, 2] * vecU_Prev[2] + matB[4, 3] * vecU_Prev[3] + matB[4, 4] * vecU_Prev[4]);

(* Horizon Step 3 Prediction *)
vecX_Pred3[1] := (matA[1, 1] * vecX_Pred2[1] + matA[1, 2] * vecX_Pred2[2] + matA[1, 3] * vecX_Pred2[3] + matA[1, 4] * vecX_Pred2[4]) +
                 (matB[1, 1] * vecU_Prev[1] + matB[1, 2] * vecU_Prev[2] + matB[1, 3] * vecU_Prev[3] + matB[1, 4] * vecU_Prev[4]);
vecX_Pred3[2] := (matA[2, 1] * vecX_Pred2[1] + matA[2, 2] * vecX_Pred2[2] + matA[2, 3] * vecX_Pred2[3] + matA[2, 4] * vecX_Pred2[4]) +
                 (matB[2, 1] * vecU_Prev[1] + matB[2, 2] * vecU_Prev[2] + matB[2, 3] * vecU_Prev[3] + matB[2, 4] * vecU_Prev[4]);
vecX_Pred3[3] := (matA[3, 1] * vecX_Pred2[1] + matA[3, 2] * vecX_Pred2[2] + matA[3, 3] * vecX_Pred2[3] + matA[3, 4] * vecX_Pred2[4]) +
                 (matB[3, 1] * vecU_Prev[1] + matB[3, 2] * vecU_Prev[2] + matB[3, 3] * vecU_Prev[3] + matB[3, 4] * vecU_Prev[4]);
vecX_Pred3[4] := (matA[4, 1] * vecX_Pred2[1] + matA[4, 2] * vecX_Pred2[2] + matA[4, 3] * vecX_Pred2[3] + matA[4, 4] * vecX_Pred2[4]) +
                 (matB[4, 1] * vecU_Prev[1] + matB[4, 2] * vecU_Prev[2] + matB[4, 3] * vecU_Prev[3] + matB[4, 4] * vecU_Prev[4]);

(* Horizon Step 4 Prediction *)
vecX_Pred4[1] := (matA[1, 1] * vecX_Pred3[1] + matA[1, 2] * vecX_Pred3[2] + matA[1, 3] * vecX_Pred3[3] + matA[1, 4] * vecX_Pred3[4]);
vecX_Pred4[2] := (matA[2, 1] * vecX_Pred3[1] + matA[2, 2] * vecX_Pred3[2] + matA[2, 3] * vecX_Pred3[3] + matA[2, 4] * vecX_Pred3[4]);
vecX_Pred4[3] := (matA[3, 1] * vecX_Pred3[1] + matA[3, 2] * vecX_Pred3[2] + matA[3, 3] * vecX_Pred3[3] + matA[3, 4] * vecX_Pred3[4]);
vecX_Pred4[4] := (matA[4, 1] * vecX_Pred3[1] + matA[4, 2] * vecX_Pred3[2] + matA[4, 3] * vecX_Pred3[3] + matA[4, 4] * vecX_Pred3[4]);

(* Horizon Step 5 Terminal Prediction *)
vecX_Pred5[1] := (matA[1, 1] * vecX_Pred4[1] + matA[1, 2] * vecX_Pred4[2] + matA[1, 3] * vecX_Pred4[3] + matA[1, 4] * vecX_Pred4[4]);
vecX_Pred5[2] := (matA[2, 1] * vecX_Pred4[1] + matA[2, 2] * vecX_Pred4[2] + matA[2, 3] * vecX_Pred4[3] + matA[2, 4] * vecX_Pred4[4]);
vecX_Pred5[3] := (matA[3, 1] * vecX_Pred4[1] + matA[3, 2] * vecX_Pred4[2] + matA[3, 3] * vecX_Pred4[3] + matA[3, 4] * vecX_Pred4[4]);
vecX_Pred5[4] := (matA[4, 1] * vecX_Pred4[1] + matA[4, 2] * vecX_Pred4[2] + matA[4, 3] * vecX_Pred4[3] + matA[4, 4] * vecX_Pred4[4]);


(* ------------------------------------------------------------------------------------------------------------------ *)
(* SUB-SECTION 5.2: ANALYTICAL QUADRATIC COST GRADIENT COMPUTATION                                                    *)
(* Grad_J = 2 * (B^T * Q * x_pred + R * Delta_u + B^T * P * x_pred5)                                                  *)
(* ------------------------------------------------------------------------------------------------------------------ *)
vecGradJ[1] := 2.0 * (matB[1, 1] * matQ[1, 1] * vecX_Pred1[1] + matB[2, 1] * matQ[2, 2] * vecX_Pred1[2] +
                      matB[3, 1] * matQ[3, 3] * vecX_Pred1[3] + matB[1, 1] * matP[1, 1] * vecX_Pred5[1] +
                      matR[1, 1] * vecDeltaU[1]);

vecGradJ[2] := 2.0 * (matB[1, 2] * matQ[1, 1] * vecX_Pred1[1] + matB[2, 2] * matQ[2, 2] * vecX_Pred1[2] +
                      matB[3, 2] * matQ[3, 3] * vecX_Pred1[3] + matB[2, 2] * matP[2, 2] * vecX_Pred5[2] +
                      matR[2, 2] * vecDeltaU[2]);

vecGradJ[3] := 2.0 * (matB[1, 3] * matQ[1, 1] * vecX_Pred1[1] + matB[2, 3] * matQ[2, 2] * vecX_Pred1[2] +
                      matB[3, 3] * matQ[3, 3] * vecX_Pred1[3] + matB[2, 3] * matP[2, 2] * vecX_Pred5[2] +
                      matR[3, 3] * vecDeltaU[3]);

vecGradJ[4] := 2.0 * (matB[1, 4] * matQ[1, 1] * vecX_Pred1[1] + matB[2, 4] * matQ[2, 2] * vecX_Pred1[2] +
                      matB[3, 4] * matQ[3, 3] * vecX_Pred1[3] + matB[1, 4] * matP[1, 1] * vecX_Pred5[1] +
                      matR[4, 4] * vecDeltaU[4]);


(* ------------------------------------------------------------------------------------------------------------------ *)
(* SUB-SECTION 5.3: UNROLLED PROJECTED GRADIENT DESCENT (PGD) ITERATIONS (6 CYCLES)                                   *)
(* ------------------------------------------------------------------------------------------------------------------ *)

(* PGD Iteration 1 *)
vecDeltaU[1] := vecDeltaU[1] - rPGD_Alpha_Step * vecGradJ[1];
vecDeltaU[2] := vecDeltaU[2] - rPGD_Alpha_Step * vecGradJ[2];
vecDeltaU[3] := vecDeltaU[3] - rPGD_Alpha_Step * vecGradJ[3];
vecDeltaU[4] := vecDeltaU[4] - rPGD_Alpha_Step * vecGradJ[4];

(* Slew Limitation Projection Iteration 1 *)
IF vecDeltaU[1] > rMaxSlew_SteamValve THEN vecDeltaU[1] := rMaxSlew_SteamValve; END_IF;
IF vecDeltaU[1] < -rMaxSlew_SteamValve THEN vecDeltaU[1] := -rMaxSlew_SteamValve; END_IF;
IF vecDeltaU[2] > rMaxSlew_AirValve THEN vecDeltaU[2] := rMaxSlew_AirValve; END_IF;
IF vecDeltaU[2] < -rMaxSlew_AirValve THEN vecDeltaU[2] := -rMaxSlew_AirValve; END_IF;
IF vecDeltaU[3] > rMaxSlew_ReliefValve THEN vecDeltaU[3] := rMaxSlew_ReliefValve; END_IF;
IF vecDeltaU[3] < -rMaxSlew_ReliefValve THEN vecDeltaU[3] := -rMaxSlew_ReliefValve; END_IF;
IF vecDeltaU[4] > rMaxSlew_QuenchValve THEN vecDeltaU[4] := rMaxSlew_QuenchValve; END_IF;
IF vecDeltaU[4] < -rMaxSlew_QuenchValve THEN vecDeltaU[4] := -rMaxSlew_QuenchValve; END_IF;

(* Box Projection Iteration 1 *)
rTempCmd_Steam  := vecU_Prev[1] + vecDeltaU[1];
rTempCmd_Air    := vecU_Prev[2] + vecDeltaU[2];
rTempCmd_Relief := vecU_Prev[3] + vecDeltaU[3];
rTempCmd_Quench := vecU_Prev[4] + vecDeltaU[4];

IF rTempCmd_Steam > 100.0 THEN rTempCmd_Steam := 100.0; ELSIF rTempCmd_Steam < 0.0 THEN rTempCmd_Steam := 0.0; END_IF;
IF rTempCmd_Air > 100.0 THEN rTempCmd_Air := 100.0; ELSIF rTempCmd_Air < 0.0 THEN rTempCmd_Air := 0.0; END_IF;
IF rTempCmd_Relief > 100.0 THEN rTempCmd_Relief := 100.0; ELSIF rTempCmd_Relief < 0.0 THEN rTempCmd_Relief := 0.0; END_IF;
IF rTempCmd_Quench > 100.0 THEN rTempCmd_Quench := 100.0; ELSIF rTempCmd_Quench < 0.0 THEN rTempCmd_Quench := 0.0; END_IF;

vecDeltaU[1] := rTempCmd_Steam - vecU_Prev[1];
vecDeltaU[2] := rTempCmd_Air - vecU_Prev[2];
vecDeltaU[3] := rTempCmd_Relief - vecU_Prev[3];
vecDeltaU[4] := rTempCmd_Quench - vecU_Prev[4];


(* PGD Iteration 2 *)
vecDeltaU[1] := vecDeltaU[1] - (rPGD_Alpha_Step * 0.85) * vecGradJ[1];
vecDeltaU[2] := vecDeltaU[2] - (rPGD_Alpha_Step * 0.85) * vecGradJ[2];
vecDeltaU[3] := vecDeltaU[3] - (rPGD_Alpha_Step * 0.85) * vecGradJ[3];
vecDeltaU[4] := vecDeltaU[4] - (rPGD_Alpha_Step * 0.85) * vecGradJ[4];

IF vecDeltaU[1] > rMaxSlew_SteamValve THEN vecDeltaU[1] := rMaxSlew_SteamValve; END_IF;
IF vecDeltaU[1] < -rMaxSlew_SteamValve THEN vecDeltaU[1] := -rMaxSlew_SteamValve; END_IF;
IF vecDeltaU[2] > rMaxSlew_AirValve THEN vecDeltaU[2] := rMaxSlew_AirValve; END_IF;
IF vecDeltaU[2] < -rMaxSlew_AirValve THEN vecDeltaU[2] := -rMaxSlew_AirValve; END_IF;
IF vecDeltaU[3] > rMaxSlew_ReliefValve THEN vecDeltaU[3] := rMaxSlew_ReliefValve; END_IF;
IF vecDeltaU[3] < -rMaxSlew_ReliefValve THEN vecDeltaU[3] := -rMaxSlew_ReliefValve; END_IF;
IF vecDeltaU[4] > rMaxSlew_QuenchValve THEN vecDeltaU[4] := rMaxSlew_QuenchValve; END_IF;
IF vecDeltaU[4] < -rMaxSlew_QuenchValve THEN vecDeltaU[4] := -rMaxSlew_QuenchValve; END_IF;

rTempCmd_Steam  := vecU_Prev[1] + vecDeltaU[1];
rTempCmd_Air    := vecU_Prev[2] + vecDeltaU[2];
rTempCmd_Relief := vecU_Prev[3] + vecDeltaU[3];
rTempCmd_Quench := vecU_Prev[4] + vecDeltaU[4];

IF rTempCmd_Steam > 100.0 THEN rTempCmd_Steam := 100.0; ELSIF rTempCmd_Steam < 0.0 THEN rTempCmd_Steam := 0.0; END_IF;
IF rTempCmd_Air > 100.0 THEN rTempCmd_Air := 100.0; ELSIF rTempCmd_Air < 0.0 THEN rTempCmd_Air := 0.0; END_IF;
IF rTempCmd_Relief > 100.0 THEN rTempCmd_Relief := 100.0; ELSIF rTempCmd_Relief < 0.0 THEN rTempCmd_Relief := 0.0; END_IF;
IF rTempCmd_Quench > 100.0 THEN rTempCmd_Quench := 100.0; ELSIF rTempCmd_Quench < 0.0 THEN rTempCmd_Quench := 0.0; END_IF;

vecDeltaU[1] := rTempCmd_Steam - vecU_Prev[1];
vecDeltaU[2] := rTempCmd_Air - vecU_Prev[2];
vecDeltaU[3] := rTempCmd_Relief - vecU_Prev[3];
vecDeltaU[4] := rTempCmd_Quench - vecU_Prev[4];


(* PGD Iteration 3 *)
vecDeltaU[1] := vecDeltaU[1] - (rPGD_Alpha_Step * 0.70) * vecGradJ[1];
vecDeltaU[2] := vecDeltaU[2] - (rPGD_Alpha_Step * 0.70) * vecGradJ[2];
vecDeltaU[3] := vecDeltaU[3] - (rPGD_Alpha_Step * 0.70) * vecGradJ[3];
vecDeltaU[4] := vecDeltaU[4] - (rPGD_Alpha_Step * 0.70) * vecGradJ[4];

IF vecDeltaU[1] > rMaxSlew_SteamValve THEN vecDeltaU[1] := rMaxSlew_SteamValve; END_IF;
IF vecDeltaU[1] < -rMaxSlew_SteamValve THEN vecDeltaU[1] := -rMaxSlew_SteamValve; END_IF;
IF vecDeltaU[2] > rMaxSlew_AirValve THEN vecDeltaU[2] := rMaxSlew_AirValve; END_IF;
IF vecDeltaU[2] < -rMaxSlew_AirValve THEN vecDeltaU[2] := -rMaxSlew_AirValve; END_IF;
IF vecDeltaU[3] > rMaxSlew_ReliefValve THEN vecDeltaU[3] := rMaxSlew_ReliefValve; END_IF;
IF vecDeltaU[3] < -rMaxSlew_ReliefValve THEN vecDeltaU[3] := -rMaxSlew_ReliefValve; END_IF;
IF vecDeltaU[4] > rMaxSlew_QuenchValve THEN vecDeltaU[4] := rMaxSlew_QuenchValve; END_IF;
IF vecDeltaU[4] < -rMaxSlew_QuenchValve THEN vecDeltaU[4] := -rMaxSlew_QuenchValve; END_IF;

rTempCmd_Steam  := vecU_Prev[1] + vecDeltaU[1];
rTempCmd_Air    := vecU_Prev[2] + vecDeltaU[2];
rTempCmd_Relief := vecU_Prev[3] + vecDeltaU[3];
rTempCmd_Quench := vecU_Prev[4] + vecDeltaU[4];

IF rTempCmd_Steam > 100.0 THEN rTempCmd_Steam := 100.0; ELSIF rTempCmd_Steam < 0.0 THEN rTempCmd_Steam := 0.0; END_IF;
IF rTempCmd_Air > 100.0 THEN rTempCmd_Air := 100.0; ELSIF rTempCmd_Air < 0.0 THEN rTempCmd_Air := 0.0; END_IF;
IF rTempCmd_Relief > 100.0 THEN rTempCmd_Relief := 100.0; ELSIF rTempCmd_Relief < 0.0 THEN rTempCmd_Relief := 0.0; END_IF;
IF rTempCmd_Quench > 100.0 THEN rTempCmd_Quench := 100.0; ELSIF rTempCmd_Quench < 0.0 THEN rTempCmd_Quench := 0.0; END_IF;

vecDeltaU[1] := rTempCmd_Steam - vecU_Prev[1];
vecDeltaU[2] := rTempCmd_Air - vecU_Prev[2];
vecDeltaU[3] := rTempCmd_Relief - vecU_Prev[3];
vecDeltaU[4] := rTempCmd_Quench - vecU_Prev[4];


(* PGD Iteration 4 *)
vecDeltaU[1] := vecDeltaU[1] - (rPGD_Alpha_Step * 0.55) * vecGradJ[1];
vecDeltaU[2] := vecDeltaU[2] - (rPGD_Alpha_Step * 0.55) * vecGradJ[2];
vecDeltaU[3] := vecDeltaU[3] - (rPGD_Alpha_Step * 0.55) * vecGradJ[3];
vecDeltaU[4] := vecDeltaU[4] - (rPGD_Alpha_Step * 0.55) * vecGradJ[4];

IF vecDeltaU[1] > rMaxSlew_SteamValve THEN vecDeltaU[1] := rMaxSlew_SteamValve; END_IF;
IF vecDeltaU[1] < -rMaxSlew_SteamValve THEN vecDeltaU[1] := -rMaxSlew_SteamValve; END_IF;
IF vecDeltaU[2] > rMaxSlew_AirValve THEN vecDeltaU[2] := rMaxSlew_AirValve; END_IF;
IF vecDeltaU[2] < -rMaxSlew_AirValve THEN vecDeltaU[2] := -rMaxSlew_AirValve; END_IF;
IF vecDeltaU[3] > rMaxSlew_ReliefValve THEN vecDeltaU[3] := rMaxSlew_ReliefValve; END_IF;
IF vecDeltaU[3] < -rMaxSlew_ReliefValve THEN vecDeltaU[3] := -rMaxSlew_ReliefValve; END_IF;
IF vecDeltaU[4] > rMaxSlew_QuenchValve THEN vecDeltaU[4] := rMaxSlew_QuenchValve; END_IF;
IF vecDeltaU[4] < -rMaxSlew_QuenchValve THEN vecDeltaU[4] := -rMaxSlew_QuenchValve; END_IF;

rTempCmd_Steam  := vecU_Prev[1] + vecDeltaU[1];
rTempCmd_Air    := vecU_Prev[2] + vecDeltaU[2];
rTempCmd_Relief := vecU_Prev[3] + vecDeltaU[3];
rTempCmd_Quench := vecU_Prev[4] + vecDeltaU[4];

IF rTempCmd_Steam > 100.0 THEN rTempCmd_Steam := 100.0; ELSIF rTempCmd_Steam < 0.0 THEN rTempCmd_Steam := 0.0; END_IF;
IF rTempCmd_Air > 100.0 THEN rTempCmd_Air := 100.0; ELSIF rTempCmd_Air < 0.0 THEN rTempCmd_Air := 0.0; END_IF;
IF rTempCmd_Relief > 100.0 THEN rTempCmd_Relief := 100.0; ELSIF rTempCmd_Relief < 0.0 THEN rTempCmd_Relief := 0.0; END_IF;
IF rTempCmd_Quench > 100.0 THEN rTempCmd_Quench := 100.0; ELSIF rTempCmd_Quench < 0.0 THEN rTempCmd_Quench := 0.0; END_IF;

vecDeltaU[1] := rTempCmd_Steam - vecU_Prev[1];
vecDeltaU[2] := rTempCmd_Air - vecU_Prev[2];
vecDeltaU[3] := rTempCmd_Relief - vecU_Prev[3];
vecDeltaU[4] := rTempCmd_Quench - vecU_Prev[4];


(* PGD Iteration 5 *)
vecDeltaU[1] := vecDeltaU[1] - (rPGD_Alpha_Step * 0.40) * vecGradJ[1];
vecDeltaU[2] := vecDeltaU[2] - (rPGD_Alpha_Step * 0.40) * vecGradJ[2];
vecDeltaU[3] := vecDeltaU[3] - (rPGD_Alpha_Step * 0.40) * vecGradJ[3];
vecDeltaU[4] := vecDeltaU[4] - (rPGD_Alpha_Step * 0.40) * vecGradJ[4];

IF vecDeltaU[1] > rMaxSlew_SteamValve THEN vecDeltaU[1] := rMaxSlew_SteamValve; END_IF;
IF vecDeltaU[1] < -rMaxSlew_SteamValve THEN vecDeltaU[1] := -rMaxSlew_SteamValve; END_IF;
IF vecDeltaU[2] > rMaxSlew_AirValve THEN vecDeltaU[2] := rMaxSlew_AirValve; END_IF;
IF vecDeltaU[2] < -rMaxSlew_AirValve THEN vecDeltaU[2] := -rMaxSlew_AirValve; END_IF;
IF vecDeltaU[3] > rMaxSlew_ReliefValve THEN vecDeltaU[3] := rMaxSlew_ReliefValve; END_IF;
IF vecDeltaU[3] < -rMaxSlew_ReliefValve THEN vecDeltaU[3] := -rMaxSlew_ReliefValve; END_IF;
IF vecDeltaU[4] > rMaxSlew_QuenchValve THEN vecDeltaU[4] := rMaxSlew_QuenchValve; END_IF;
IF vecDeltaU[4] < -rMaxSlew_QuenchValve THEN vecDeltaU[4] := -rMaxSlew_QuenchValve; END_IF;

rTempCmd_Steam  := vecU_Prev[1] + vecDeltaU[1];
rTempCmd_Air    := vecU_Prev[2] + vecDeltaU[2];
rTempCmd_Relief := vecU_Prev[3] + vecDeltaU[3];
rTempCmd_Quench := vecU_Prev[4] + vecDeltaU[4];

IF rTempCmd_Steam > 100.0 THEN rTempCmd_Steam := 100.0; ELSIF rTempCmd_Steam < 0.0 THEN rTempCmd_Steam := 0.0; END_IF;
IF rTempCmd_Air > 100.0 THEN rTempCmd_Air := 100.0; ELSIF rTempCmd_Air < 0.0 THEN rTempCmd_Air := 0.0; END_IF;
IF rTempCmd_Relief > 100.0 THEN rTempCmd_Relief := 100.0; ELSIF rTempCmd_Relief < 0.0 THEN rTempCmd_Relief := 0.0; END_IF;
IF rTempCmd_Quench > 100.0 THEN rTempCmd_Quench := 100.0; ELSIF rTempCmd_Quench < 0.0 THEN rTempCmd_Quench := 0.0; END_IF;

vecDeltaU[1] := rTempCmd_Steam - vecU_Prev[1];
vecDeltaU[2] := rTempCmd_Air - vecU_Prev[2];
vecDeltaU[3] := rTempCmd_Relief - vecU_Prev[3];
vecDeltaU[4] := rTempCmd_Quench - vecU_Prev[4];


(* PGD Iteration 6 (Terminal Convergence Step) *)
vecDeltaU[1] := vecDeltaU[1] - (rPGD_Alpha_Step * 0.25) * vecGradJ[1];
vecDeltaU[2] := vecDeltaU[2] - (rPGD_Alpha_Step * 0.25) * vecGradJ[2];
vecDeltaU[3] := vecDeltaU[3] - (rPGD_Alpha_Step * 0.25) * vecGradJ[3];
vecDeltaU[4] := vecDeltaU[4] - (rPGD_Alpha_Step * 0.25) * vecGradJ[4];

IF vecDeltaU[1] > rMaxSlew_SteamValve THEN vecDeltaU[1] := rMaxSlew_SteamValve; END_IF;
IF vecDeltaU[1] < -rMaxSlew_SteamValve THEN vecDeltaU[1] := -rMaxSlew_SteamValve; END_IF;
IF vecDeltaU[2] > rMaxSlew_AirValve THEN vecDeltaU[2] := rMaxSlew_AirValve; END_IF;
IF vecDeltaU[2] < -rMaxSlew_AirValve THEN vecDeltaU[2] := -rMaxSlew_AirValve; END_IF;
IF vecDeltaU[3] > rMaxSlew_ReliefValve THEN vecDeltaU[3] := rMaxSlew_ReliefValve; END_IF;
IF vecDeltaU[3] < -rMaxSlew_ReliefValve THEN vecDeltaU[3] := -rMaxSlew_ReliefValve; END_IF;
IF vecDeltaU[4] > rMaxSlew_QuenchValve THEN vecDeltaU[4] := rMaxSlew_QuenchValve; END_IF;
IF vecDeltaU[4] < -rMaxSlew_QuenchValve THEN vecDeltaU[4] := -rMaxSlew_QuenchValve; END_IF;

rTempCmd_Steam  := vecU_Prev[1] + vecDeltaU[1];
rTempCmd_Air    := vecU_Prev[2] + vecDeltaU[2];
rTempCmd_Relief := vecU_Prev[3] + vecDeltaU[3];
rTempCmd_Quench := vecU_Prev[4] + vecDeltaU[4];

IF rTempCmd_Steam > 100.0 THEN rTempCmd_Steam := 100.0; ELSIF rTempCmd_Steam < 0.0 THEN rTempCmd_Steam := 0.0; END_IF;
IF rTempCmd_Air > 100.0 THEN rTempCmd_Air := 100.0; ELSIF rTempCmd_Air < 0.0 THEN rTempCmd_Air := 0.0; END_IF;
IF rTempCmd_Relief > 100.0 THEN rTempCmd_Relief := 100.0; ELSIF rTempCmd_Relief < 0.0 THEN rTempCmd_Relief := 0.0; END_IF;
IF rTempCmd_Quench > 100.0 THEN rTempCmd_Quench := 100.0; ELSIF rTempCmd_Quench < 0.0 THEN rTempCmd_Quench := 0.0; END_IF;

vecDeltaU[1] := rTempCmd_Steam - vecU_Prev[1];
vecDeltaU[2] := rTempCmd_Air - vecU_Prev[2];
vecDeltaU[3] := rTempCmd_Relief - vecU_Prev[3];
vecDeltaU[4] := rTempCmd_Quench - vecU_Prev[4];

(* Assign Optimal Control Commands to vecU_Current *)
vecU_Current[1] := vecU_Prev[1] + vecDeltaU[1];
vecU_Current[2] := vecU_Prev[2] + vecDeltaU[2];
vecU_Current[3] := vecU_Prev[3] + vecDeltaU[3];
vecU_Current[4] := vecU_Prev[4] + vecDeltaU[4];
"""
    parts.append(phase5)

    # --------------------------------------------------------------------------------------------------
    # PHASE 6: 12-STAGE PACKML-COMPATIBLE PRODUCTION FINITE STATE MACHINE
    # --------------------------------------------------------------------------------------------------
    phase6 = """
(* ==================================================================================================================== *)
(* PHASE 6: 12-STAGE PACKML-COMPATIBLE PRODUCTION FINITE STATE MACHINE                                                  *)
(* ==================================================================================================================== *)

(* Advance State Timer Each Deterministic Cycle *)
tPackML_StateTimer := tPackML_StateTimer + rCycleTimeStep_Ts;

CASE nPackML_State OF

    (* -------------------------------------------------------------------------------------------------------------- *)
    (* STATE 10: STATE_01_VESSEL_LOAD                                                                                 *)
    (* Multi-Basket Automated Infeed Conveyor Indexing & Retort Vessel Chamber Loading                                *)
    (* -------------------------------------------------------------------------------------------------------------- *)
    10:
        (* De-energize Pressurization & Steam Valves *)
        rRawSteamCmd := 0.0;
        rRawAirCmd := 0.0;
        rRawReliefCmd := 100.0; (* Keep Chamber Vent Open at Atmosphere *)
        rRawQuenchCmd := 0.0;
        bDoorGasketInflate_Cmd := FALSE;
        bDoorGasketDeflate_Cmd := TRUE; (* Door Seal Must Be Deflated for Basket Insertion *)
        bBottomCondensateDrain_Cmd := TRUE;
        bAirVentExhaust_Cmd := TRUE;
        bCirculationPump_Cmd := FALSE;
        bHydrolockOutfeedConveyor_Cmd := FALSE;
        bCycleComplete := FALSE;

        (* Setpoint References at Ambient Initial Conditions *)
        vecX_Ref[1] := 20.0; (* [deg C] *)
        vecX_Ref[2] := 0.00; (* [bar gauge] *)
        vecX_Ref[3] := 20.0; (* [deg C] *)
        vecX_Ref[4] := 0.00; (* [min] *)

        (* Infeed Conveyor Indexing Activation *)
        IF bBasketInfeedReady AND (rDoorGasket_Pressure < 0.50) THEN
            bHydrolockInfeedConveyor_Cmd := TRUE;
            tInfeedTransferTimer := tInfeedTransferTimer + rCycleTimeStep_Ts;
        ELSE
            bHydrolockInfeedConveyor_Cmd := FALSE;
        END_IF;

        (* Transition to Door Seal Pressurization *)
        IF bEnable AND bStartCycle AND (tInfeedTransferTimer >= 15.0) AND bDoorClosed_LS1 AND bDoorClosed_LS2 THEN
            bHydrolockInfeedConveyor_Cmd := FALSE;
            tInfeedTransferTimer := 0.0;
            tPackML_StateTimer := 0.0;
            nPackML_State := 20; (* Transition to STATE_02_DOOR_SEAL_PRESSURIZE *)
        END_IF;


    (* -------------------------------------------------------------------------------------------------------------- *)
    (* STATE 20: STATE_02_DOOR_SEAL_PRESSURIZE                                                                        *)
    (* Pneumatic Inflatable Gasket Pressurization (Target: 6.00 bar) & Hermetic Verification                          *)
    (* -------------------------------------------------------------------------------------------------------------- *)
    20:
        rRawSteamCmd := 0.0;
        rRawAirCmd := 0.0;
        rRawReliefCmd := 100.0;
        rRawQuenchCmd := 0.0;
        bDoorGasketInflate_Cmd := TRUE; (* Energize 6.0 bar Pneumatic Supply Solenoid *)
        bDoorGasketDeflate_Cmd := FALSE;
        bBottomCondensateDrain_Cmd := TRUE;
        bHydrolockInfeedConveyor_Cmd := FALSE;
        bHydrolockOutfeedConveyor_Cmd := FALSE;

        (* Verify Mechanical Dual Interlocks Remain Closed *)
        IF (NOT bDoorClosed_LS1) OR (NOT bDoorClosed_LS2) THEN
            nPackML_State := 990; (* Abort: Mechanical Interlock Lost During Seal Inflation *)
        END_IF;

        (* Verify Inflatable Door Gasket Seal Pressure Achieved (Threshold = 5.50 bar) *)
        IF (rDoorGasket_Pressure >= 5.50) AND (tPackML_StateTimer >= 8.0) THEN
            tPackML_StateTimer := 0.0;
            tPurgeSweepDuration := 0.0;
            nPackML_State := 30; (* Transition to STATE_03_VENT_STEAM_SWEEP *)
        END_IF;


    (* -------------------------------------------------------------------------------------------------------------- *)
    (* STATE 30: STATE_03_VENT_STEAM_SWEEP                                                                            *)
    (* Atmospheric Steam Displacement Sweep Purge (Removes Insulating Non-Condensable Air)                          *)
    (* -------------------------------------------------------------------------------------------------------------- *)
    30:
        rRawSteamCmd := 55.0; (* Inject Saturated Steam Inflow to Sweep Chamber *)
        rRawAirCmd := 0.0;    (* Air Inflow Prohibited During Air Purge *)
        rRawReliefCmd := 100.0; (* Exhaust Vent Fully Open for Air Purge *)
        rRawQuenchCmd := 0.0;
        bAirVentExhaust_Cmd := TRUE;
        bBottomCondensateDrain_Cmd := TRUE; (* Continuous Sump Condensate Purge *)
        bCirculationPump_Cmd := TRUE;
        bDoorGasketInflate_Cmd := TRUE;
        bDoorGasketDeflate_Cmd := FALSE;

        vecX_Ref[1] := 100.5; (* Steam Sweep Saturation Target [deg C] *)
        vecX_Ref[2] := 0.05;  (* Open Atmosphere Venting Pressure [bar] *)

        tPurgeSweepDuration := tPurgeSweepDuration + rCycleTimeStep_Ts;

        (* Steam Purge Success Criteria: Vent Temp >= 100.0 deg C and Duration >= 180 s *)
        IF (rVoted_VesselTemp >= 100.0) AND (tPurgeSweepDuration >= 180.0) THEN
            tPackML_StateTimer := 0.0;
            nPackML_State := 40; (* Transition to STATE_04_PRESSURE_BUILD_RAMP *)
        END_IF;


    (* -------------------------------------------------------------------------------------------------------------- *)
    (* STATE 40: STATE_04_PRESSURE_BUILD_RAMP                                                                         *)
    (* High-Rate Saturated Steam Header Ramp Toward 121.1 deg C with Steam Trap Condensate Removal                    *)
    (* -------------------------------------------------------------------------------------------------------------- *)
    40:
        bAirVentExhaust_Cmd := FALSE; (* Close Atmospheric Sweep Vent *)
        bBottomCondensateDrain_Cmd := FALSE; (* Engage Sump Float Trap *)
        bCirculationPump_Cmd := TRUE;
        bDoorGasketInflate_Cmd := TRUE;
        bDoorGasketDeflate_Cmd := FALSE;

        (* Modulate Saturated Steam via MPC to Track Temperature Ramp *)
        vecX_Ref[1] := rTargetSterilTemp; (* 121.11 [deg C] *)
        vecX_Ref[2] := rCalculated_Psat + 0.30; (* Steam Saturation Pressure Cushion [bar] *)
        vecX_Ref[4] := rTargetF0_Lethality;

        rRawSteamCmd := vecU_Current[1];
        rRawAirCmd := 0.0;
        rRawReliefCmd := vecU_Current[3];
        rRawQuenchCmd := 0.0;

        (* Transition to Air Ballast Overpressure Stabilization *)
        IF (rVoted_VesselTemp >= (rTargetSterilTemp - 2.50)) THEN
            tPackML_StateTimer := 0.0;
            nPackML_State := 50; (* Transition to STATE_05_AIR_BALLAST_INJECT *)
        END_IF;


    (* -------------------------------------------------------------------------------------------------------------- *)
    (* STATE 50: STATE_05_AIR_BALLAST_INJECT                                                                          *)
    (* Compressed Air Injection: Establish Overpressure Cushion (Psat + 0.80 bar) Prior to Isothermal Hold            *)
    (* -------------------------------------------------------------------------------------------------------------- *)
    50:
        bAirVentExhaust_Cmd := FALSE;
        bBottomCondensateDrain_Cmd := FALSE;
        bCirculationPump_Cmd := TRUE;
        bDoorGasketInflate_Cmd := TRUE;
        bDoorGasketDeflate_Cmd := FALSE;

        (* Overpressure Setpoint: Psat + Overpressure Offset (0.80 bar) *)
        vecX_Ref[1] := rTargetSterilTemp;
        vecX_Ref[2] := rCalculated_Psat + rOverpressureOffset;
        vecX_Ref[4] := rTargetF0_Lethality;

        rRawSteamCmd := vecU_Current[1];
        rRawAirCmd := vecU_Current[2]; (* Active Air Ballast Proportional Modulation *)
        rRawReliefCmd := vecU_Current[3];
        rRawQuenchCmd := 0.0;

        (* Overpressure Established and Temperature Reached *)
        IF (rVoted_VesselTemp >= (rTargetSterilTemp - 0.20)) AND
           (rVoted_VesselPressure >= (rCalculated_Psat + rOverpressureOffset - 0.08)) THEN
            tPackML_StateTimer := 0.0;
            rSterilizationTimer_Current := 0.0;
            nPackML_State := 60; (* Transition to STATE_06_STERILIZATION_HOLD_F0 *)
        END_IF;


    (* -------------------------------------------------------------------------------------------------------------- *)
    (* STATE 60: STATE_06_STERILIZATION_HOLD_F0                                                                       *)
    (* Precision Isothermal Hold at 121.1 deg C with Continuous Cumulative F0 Lethality Integration                   *)
    (* -------------------------------------------------------------------------------------------------------------- *)
    60:
        bAirVentExhaust_Cmd := FALSE;
        bBottomCondensateDrain_Cmd := FALSE;
        bCirculationPump_Cmd := TRUE;
        bDoorGasketInflate_Cmd := TRUE;
        bDoorGasketDeflate_Cmd := FALSE;

        rSterilizationTimer_Current := rSterilizationTimer_Current + rCycleTimeStep_Ts;

        (* Dynamic Setpoint References *)
        vecX_Ref[1] := rTargetSterilTemp;
        vecX_Ref[2] := rCalculated_Psat + rOverpressureOffset;
        vecX_Ref[4] := rTargetF0_Lethality;

        (* Receding Horizon MPC Governs Steam, Air Ballast, and Relief Vent *)
        rRawSteamCmd := vecU_Current[1];
        rRawAirCmd := vecU_Current[2];
        rRawReliefCmd := vecU_Current[3];
        rRawQuenchCmd := 0.0;

        (* Successful Sterilization Criteria: Cumulative F0 Reaches Target Setpoint *)
        IF (rAccumulated_F0 >= rTargetF0_Lethality) THEN
            tPackML_StateTimer := 0.0;
            nPackML_State := 70; (* Transition to STATE_07_HOT_WATER_DRAIN_PRECOOL *)
        END_IF;


    (* -------------------------------------------------------------------------------------------------------------- *)
    (* STATE 70: STATE_07_HOT_WATER_DRAIN_PRECOOL                                                                     *)
    (* Steam Supply Isolation & High-Capacity Bottom Condensate Drain with Air Ballast Pressure Lock                  *)
    (* -------------------------------------------------------------------------------------------------------------- *)
    70:
        rRawSteamCmd := 0.0; (* Steam Supply Positively Isolated *)
        bBottomCondensateDrain_Cmd := TRUE; (* Open Sump Drain to Expel Condensate *)
        bCirculationPump_Cmd := TRUE;
        bDoorGasketInflate_Cmd := TRUE;
        bDoorGasketDeflate_Cmd := FALSE;

        (* Maintain Full Overpressure Cushion (Air Ballast Modulates Heavily to Prevent Vacuum Collapse) *)
        vecX_Ref[1] := 115.0;
        vecX_Ref[2] := rCalculated_Psat + rOverpressureOffset;

        rRawAirCmd := vecU_Current[2];
        rRawReliefCmd := vecU_Current[3];
        rRawQuenchCmd := 0.0;

        IF tPackML_StateTimer >= 30.0 THEN
            tPackML_StateTimer := 0.0;
            nPackML_State := 80; (* Transition to STATE_08_AIR_BALLAST_COOLING_HOLD *)
        END_IF;


    (* -------------------------------------------------------------------------------------------------------------- *)
    (* STATE 80: STATE_08_AIR_BALLAST_COOLING_HOLD                                                                    *)
    (* Critical Pressure Ballast Hold: Pre-Quench Water Injection Air Cushion to Suppress Can Deformation            *)
    (* -------------------------------------------------------------------------------------------------------------- *)
    80:
        rRawSteamCmd := 0.0;
        bBottomCondensateDrain_Cmd := TRUE;
        bCirculationPump_Cmd := TRUE;
        bDoorGasketInflate_Cmd := TRUE;
        bDoorGasketDeflate_Cmd := FALSE;

        (* Maximum Air Ballast Cushion to Compensate Impending Steam Collapse *)
        vecX_Ref[1] := 105.0;
        vecX_Ref[2] := rCalculated_Psat + rOverpressureOffset + 0.15;

        rRawAirCmd := vecU_Current[2];
        rRawReliefCmd := vecU_Current[3];
        rRawQuenchCmd := 5.0; (* Pre-wetting Fine Mist *)

        IF (rVoted_VesselPressure >= (rCalculated_Psat + rOverpressureOffset)) AND (tPackML_StateTimer >= 20.0) THEN
            tPackML_StateTimer := 0.0;
            nPackML_State := 90; (* Transition to STATE_09_COLD_WATER_QUENCH *)
        END_IF;


    (* -------------------------------------------------------------------------------------------------------------- *)
    (* STATE 90: STATE_09_COLD_WATER_QUENCH                                                                           *)
    (* Full Hydrolock Cooling Water Spray Cascade with Dynamic Rate Pacing (Target: Core Temp < 40.0 deg C)           *)
    (* -------------------------------------------------------------------------------------------------------------- *)
    90:
        rRawSteamCmd := 0.0;
        bBottomCondensateDrain_Cmd := TRUE;
        bCirculationPump_Cmd := TRUE;
        bDoorGasketInflate_Cmd := TRUE;
        bDoorGasketDeflate_Cmd := FALSE;

        (* Quench Water Modulating Flow Under MPC Thermal Shock Slew Supervision *)
        vecX_Ref[1] := 35.0; (* Chamber Water Temperature Target [deg C] *)
        vecX_Ref[2] := 1.20; (* Retort Pressure Cushion Maintained until Core Drops Below 85.0 deg C *)

        rRawQuenchCmd := vecU_Current[4];

        (* Throttled Air Ballast Support During Cooling Phase *)
        IF rVoted_CanCoreTemp > 85.0 THEN
            rRawAirCmd := vecU_Current[2];
            rRawReliefCmd := vecU_Current[3];
        ELSE
            rRawAirCmd := 0.0;
            rRawReliefCmd := 25.0; (* Gradual Overpressure Release *)
        END_IF;

        (* Core Temperature Successfully Quenched to Below 40.0 deg C *)
        IF (rVoted_CanCoreTemp <= 40.0) AND (tPackML_StateTimer >= 120.0) THEN
            tPackML_StateTimer := 0.0;
            nPackML_State := 100; (* Transition to STATE_10_PRESSURE_RELIEF_VENT *)
        END_IF;


    (* -------------------------------------------------------------------------------------------------------------- *)
    (* STATE 100: STATE_10_PRESSURE_RELIEF_VENT                                                                       *)
    (* Controlled Atmospheric Depressurization Down to < 0.05 bar gauge                                              *)
    (* -------------------------------------------------------------------------------------------------------------- *)
    100:
        rRawSteamCmd := 0.0;
        rRawAirCmd := 0.0;
        rRawReliefCmd := 100.0; (* Full Top Vent Depressurization *)
        rRawQuenchCmd := 0.0;
        bAirVentExhaust_Cmd := TRUE;
        bBottomCondensateDrain_Cmd := TRUE;
        bCirculationPump_Cmd := FALSE;
        bDoorGasketInflate_Cmd := TRUE;
        bDoorGasketDeflate_Cmd := FALSE;

        vecX_Ref[1] := 25.0;
        vecX_Ref[2] := 0.00;

        (* Chamber Completely Depressurized Criteria *)
        IF (rVoted_VesselPressure <= 0.05) AND (tPackML_StateTimer >= 15.0) THEN
            tPackML_StateTimer := 0.0;
            nPackML_State := 110; (* Transition to STATE_11_DOOR_UNSEAL_DEFLATE *)
        END_IF;


    (* -------------------------------------------------------------------------------------------------------------- *)
    (* STATE 110: STATE_11_DOOR_UNSEAL_DEFLATE                                                                        *)
    (* Inflatable Door Gasket Rapid Deflation & Mechanical Safety Lock Release Verification                           *)
    (* -------------------------------------------------------------------------------------------------------------- *)
    110:
        rRawSteamCmd := 0.0;
        rRawAirCmd := 0.0;
        rRawReliefCmd := 100.0;
        rRawQuenchCmd := 0.0;
        bDoorGasketInflate_Cmd := FALSE;
        bDoorGasketDeflate_Cmd := TRUE; (* Open Pneumatic Rapid Exhaust Solenoid *)
        bBottomCondensateDrain_Cmd := TRUE;
        bAirVentExhaust_Cmd := TRUE;

        (* Gasket Pressure Safely Depressurized Below 0.30 bar *)
        IF (rDoorGasket_Pressure <= 0.30) AND (tPackML_StateTimer >= 10.0) THEN
            tPackML_StateTimer := 0.0;
            tOutfeedTransferTimer := 0.0;
            nPackML_State := 120; (* Transition to STATE_12_BASKET_DISCHARGE *)
        END_IF;


    (* -------------------------------------------------------------------------------------------------------------- *)
    (* STATE 120: STATE_12_BASKET_DISCHARGE                                                                           *)
    (* Multi-Basket Discharge Conveyor Transfer to Downstream Packaging Line & Batch Complete Handshake               *)
    (* -------------------------------------------------------------------------------------------------------------- *)
    120:
        rRawSteamCmd := 0.0;
        rRawAirCmd := 0.0;
        rRawReliefCmd := 100.0;
        rRawQuenchCmd := 0.0;
        bDoorGasketInflate_Cmd := FALSE;
        bDoorGasketDeflate_Cmd := TRUE;
        bBottomCondensateDrain_Cmd := TRUE;

        (* Outfeed Indexing Transfer Conveyor Drive Activation *)
        IF bBasketOutfeedClear THEN
            bHydrolockOutfeedConveyor_Cmd := TRUE;
            tOutfeedTransferTimer := tOutfeedTransferTimer + rCycleTimeStep_Ts;
        ELSE
            bHydrolockOutfeedConveyor_Cmd := FALSE;
        END_IF;

        (* Discharge Completed Successfully *)
        IF (tOutfeedTransferTimer >= 20.0) THEN
            bHydrolockOutfeedConveyor_Cmd := FALSE;
            bCycleComplete := TRUE;
            nBatchSequenceCounter := nBatchSequenceCounter + 1;
            tPackML_StateTimer := 0.0;
            nPackML_State := 10; (* Return to STATE_01_VESSEL_LOAD for Next Production Basket *)
        END_IF;


    (* -------------------------------------------------------------------------------------------------------------- *)
    (* STATE 990: STATE_99_ABORT_EMERGENCY_DEPRESS                                                                    *)
    (* Fail-Safe Emergency Depressurization, Steam Isolation & High-Flow Quench Safeguarding                          *)
    (* -------------------------------------------------------------------------------------------------------------- *)
    990:
        rRawSteamCmd := 0.0;            (* Positively Close Steam Supply *)
        rRawAirCmd := 0.0;              (* Positively Close Air Ballast *)
        rRawReliefCmd := 100.0;         (* 100% Emergency Vent Valve Open *)
        rRawQuenchCmd := 100.0;         (* 100% Emergency Cooling Water Injection *)
        bBottomCondensateDrain_Cmd := TRUE; (* Open Sump Drain *)
        bAirVentExhaust_Cmd := TRUE;    (* Open Atmospheric Exhaust *)
        bDoorGasketInflate_Cmd := TRUE; (* Maintain Door Seal Clamped Under Pressure! *)
        bDoorGasketDeflate_Cmd := FALSE;
        bHydrolockInfeedConveyor_Cmd := FALSE;
        bHydrolockOutfeedConveyor_Cmd := FALSE;
        bBatchAborted := TRUE;
        tEmergencyDepressTimer := tEmergencyDepressTimer + rCycleTimeStep_Ts;

        (* Operator Reset Handshake Once Pressure Falls to Atmospheric and Core < 50.0 deg C *)
        IF bAckAlarm AND (rVoted_VesselPressure <= 0.08) AND (rVoted_CanCoreTemp <= 50.0) AND (tEmergencyDepressTimer >= 30.0) THEN
            bBatchAborted := FALSE;
            tEmergencyDepressTimer := 0.0;
            tPackML_StateTimer := 0.0;
            nPackML_State := 10; (* Return to Base Loading State *)
        END_IF;

    ELSE
        (* Trap Corrupt State Register *)
        nPackML_State := 990;
END_CASE;
"""
    parts.append(phase6)

    # --------------------------------------------------------------------------------------------------
    # PHASE 7: ISA-18.2 MULTI-TIERED ALARM HIERARCHY WITH DEADBAND HYSTERESIS
    # --------------------------------------------------------------------------------------------------
    phase7 = """
(* ==================================================================================================================== *)
(* PHASE 7: ISA-18.2 MULTI-TIERED ALARM HIERARCHY WITH DEADBAND HYSTERESIS                                              *)
(* ==================================================================================================================== *)

(* ------------------------------------------------------------------------------------------------------------------ *)
(* SUB-SECTION 7.1: RETORT VESSEL PRESSURE ALARMS (HH: 4.20 bar, H: 3.80 bar, L: Psat+0.25 bar, LL: 0.05 bar)        *)
(* ------------------------------------------------------------------------------------------------------------------ *)
(* High-High Pressure Alarm (HH: 4.20 bar, Deadband: 0.10 bar) *)
IF rVoted_VesselPressure >= 4.20 THEN
    bAlarmHH_Pressure_Active := TRUE;
ELSIF rVoted_VesselPressure <= (4.20 - rDeadband_Pressure) THEN
    bAlarmHH_Pressure_Active := FALSE;
END_IF;

(* High Pressure Alarm (H: 3.80 bar, Deadband: 0.10 bar) *)
IF rVoted_VesselPressure >= 3.80 THEN
    bAlarmH_Pressure_Active := TRUE;
ELSIF rVoted_VesselPressure <= (3.80 - rDeadband_Pressure) THEN
    bAlarmH_Pressure_Active := FALSE;
END_IF;

(* Low Pressure Alarm during Pressurized States (L: Psat + 0.25 bar, Deadband: 0.10 bar) *)
IF (nPackML_State >= 50) AND (nPackML_State <= 80) THEN
    IF rVoted_VesselPressure <= (rCalculated_Psat + 0.25) THEN
        bAlarmL_Pressure_Active := TRUE;
    ELSIF rVoted_VesselPressure >= (rCalculated_Psat + 0.25 + rDeadband_Pressure) THEN
        bAlarmL_Pressure_Active := FALSE;
    END_IF;
ELSE
    bAlarmL_Pressure_Active := FALSE;
END_IF;

(* Low-Low Pressure Loss Alarm during Sterilization Hold (LL: 1.80 bar, Deadband: 0.10 bar) *)
IF (nPackML_State = 60) THEN
    IF rVoted_VesselPressure <= 1.80 THEN
        bAlarmLL_Pressure_Active := TRUE;
    ELSIF rVoted_VesselPressure >= (1.80 + rDeadband_Pressure) THEN
        bAlarmLL_Pressure_Active := FALSE;
    END_IF;
ELSE
    bAlarmLL_Pressure_Active := FALSE;
END_IF;


(* ------------------------------------------------------------------------------------------------------------------ *)
(* SUB-SECTION 7.2: RETORT VESSEL TEMPERATURE ALARMS (HH: 135.0 deg C, H: 124.5 deg C, L: 120.5 deg C, LL: 15.0 deg C)*)
(* ------------------------------------------------------------------------------------------------------------------ *)
(* High-High Temperature Alarm (HH: 135.0 deg C, Deadband: 0.50 deg C) *)
IF rVoted_VesselTemp >= 135.0 THEN
    bAlarmHH_Temp_Active := TRUE;
ELSIF rVoted_VesselTemp <= (135.0 - rDeadband_Temp) THEN
    bAlarmHH_Temp_Active := FALSE;
END_IF;

(* High Temperature Alarm (H: 124.5 deg C, Deadband: 0.50 deg C) *)
IF rVoted_VesselTemp >= 124.5 THEN
    bAlarmH_Temp_Active := TRUE;
ELSIF rVoted_VesselTemp <= (124.5 - rDeadband_Temp) THEN
    bAlarmH_Temp_Active := FALSE;
END_IF;

(* Low Temperature Hold Deviation Alarm (L: 120.5 deg C during Hold State 60, Deadband: 0.50 deg C) *)
IF (nPackML_State = 60) THEN
    IF rVoted_VesselTemp <= 120.5 THEN
        bAlarmL_Temp_Active := TRUE;
    ELSIF rVoted_VesselTemp >= (120.5 + rDeadband_Temp) THEN
        bAlarmL_Temp_Active := FALSE;
    END_IF;
ELSE
    bAlarmL_Temp_Active := FALSE;
END_IF;

(* Low-Low Temperature Sensor Break / Freeze Alarm (LL: 10.0 deg C, Deadband: 0.50 deg C) *)
IF rVoted_VesselTemp <= 10.0 THEN
    bAlarmLL_Temp_Active := TRUE;
ELSIF rVoted_VesselTemp >= (10.0 + rDeadband_Temp) THEN
    bAlarmLL_Temp_Active := FALSE;
END_IF;


(* ------------------------------------------------------------------------------------------------------------------ *)
(* SUB-SECTION 7.3: CONTAINER DIFFERENTIAL PRESSURE STRESS ALARMS (BURST HH / PANELING LL)                            *)
(* ------------------------------------------------------------------------------------------------------------------ *)
(* Can Seam Burst Hazard Alarm (HH: DeltaP >= +0.45 bar, Deadband: 0.05 bar) *)
IF rDifferentialPressure >= 0.45 THEN
    bAlarmHH_DeltaP_Active := TRUE;
ELSIF rDifferentialPressure <= (0.45 - rDeadband_DeltaP) THEN
    bAlarmHH_DeltaP_Active := FALSE;
END_IF;

(* Can Sidewall Paneling Implosion Hazard Alarm (LL: DeltaP <= -0.60 bar, Deadband: 0.05 bar) *)
IF rDifferentialPressure <= -0.60 THEN
    bAlarmLL_DeltaP_Active := TRUE;
ELSIF rDifferentialPressure >= (-0.60 + rDeadband_DeltaP) THEN
    bAlarmLL_DeltaP_Active := FALSE;
END_IF;


(* ------------------------------------------------------------------------------------------------------------------ *)
(* SUB-SECTION 7.4: PNEUMATIC DOOR GASKET SEAL INTEGRITY ALARM (LL: 4.80 bar)                                         *)
(* ------------------------------------------------------------------------------------------------------------------ *)
IF (nPackML_State >= 30) AND (nPackML_State <= 100) THEN
    IF rDoorGasket_Pressure <= 4.80 THEN
        bAlarmLL_DoorGasket_Active := TRUE;
    ELSIF rDoorGasket_Pressure >= (4.80 + rDeadband_Gasket) THEN
        bAlarmLL_DoorGasket_Active := FALSE;
    END_IF;
ELSE
    bAlarmLL_DoorGasket_Active := FALSE;
END_IF;

(* Emergency Stop Safety Circuit Supervision *)
IF NOT bEmergencyStop_NC THEN
    bAlarmHH_Estop_Active := TRUE;
ELSE
    bAlarmHH_Estop_Active := FALSE;
END_IF;

(* Safety Trip Priority Escalation: Force State Machine Abort on Critical Alarms *)
IF bAlarmHH_Pressure_Active OR bAlarmHH_Temp_Active OR bAlarmLL_DoorGasket_Active OR bAlarmHH_Estop_Active THEN
    nPackML_State := 990; (* Immediate Abort *)
END_IF;

(* ------------------------------------------------------------------------------------------------------------------ *)
(* SUB-SECTION 7.5: 32-BIT BIT-PACKED ISA-18.2 ALARM WORD REGISTERS                                                   *)
(* ------------------------------------------------------------------------------------------------------------------ *)
dwAlarmWord_HH := 16#00000000;
IF bAlarmHH_Pressure_Active THEN dwAlarmWord_HH := dwAlarmWord_HH OR 16#00000001; END_IF;
IF bAlarmHH_Temp_Active THEN dwAlarmWord_HH := dwAlarmWord_HH OR 16#00000002; END_IF;
IF bAlarmHH_DeltaP_Active THEN dwAlarmWord_HH := dwAlarmWord_HH OR 16#00000004; END_IF;
IF bAlarmHH_Estop_Active THEN dwAlarmWord_HH := dwAlarmWord_HH OR 16#00000008; END_IF;

dwAlarmWord_H := 16#00000000;
IF bAlarmH_Pressure_Active THEN dwAlarmWord_H := dwAlarmWord_H OR 16#00000001; END_IF;
IF bAlarmH_Temp_Active THEN dwAlarmWord_H := dwAlarmWord_H OR 16#00000002; END_IF;

dwAlarmWord_L := 16#00000000;
IF bAlarmL_Pressure_Active THEN dwAlarmWord_L := dwAlarmWord_L OR 16#00000001; END_IF;
IF bAlarmL_Temp_Active THEN dwAlarmWord_L := dwAlarmWord_L OR 16#00000002; END_IF;

dwAlarmWord_LL := 16#00000000;
IF bAlarmLL_Pressure_Active THEN dwAlarmWord_LL := dwAlarmWord_LL OR 16#00000001; END_IF;
IF bAlarmLL_Temp_Active THEN dwAlarmWord_LL := dwAlarmWord_LL OR 16#00000002; END_IF;
IF bAlarmLL_DeltaP_Active THEN dwAlarmWord_LL := dwAlarmWord_LL OR 16#00000004; END_IF;
IF bAlarmLL_DoorGasket_Active THEN dwAlarmWord_LL := dwAlarmWord_LL OR 16#00000008; END_IF;
"""
    parts.append(phase7)

    # --------------------------------------------------------------------------------------------------
    # PHASE 8: 32-BIT BIT-PACKED STATUS WORDS & ACTUATOR HARDWARE SUPERVISION
    # --------------------------------------------------------------------------------------------------
    phase8 = """
(* ==================================================================================================================== *)
(* PHASE 8: 32-BIT BIT-PACKED STATUS WORDS & ACTUATOR HARDWARE SUPERVISION                                              *)
(* ==================================================================================================================== *)

(* Actuator Range Clamping [0.0 % to 100.0 %] *)
IF rRawSteamCmd > 100.0 THEN rModSteamValve_Cmd := 100.0; ELSIF rRawSteamCmd < 0.0 THEN rModSteamValve_Cmd := 0.0; ELSE rModSteamValve_Cmd := rRawSteamCmd; END_IF;
IF rRawAirCmd > 100.0 THEN rModAirBallastValve_Cmd := 100.0; ELSIF rRawAirCmd < 0.0 THEN rModAirBallastValve_Cmd := 0.0; ELSE rModAirBallastValve_Cmd := rRawAirCmd; END_IF;
IF rRawReliefCmd > 100.0 THEN rModReliefVentValve_Cmd := 100.0; ELSIF rRawReliefCmd < 0.0 THEN rModReliefVentValve_Cmd := 0.0; ELSE rModReliefVentValve_Cmd := rRawReliefCmd; END_IF;
IF rRawQuenchCmd > 100.0 THEN rModQuenchWaterValve_Cmd := 100.0; ELSIF rRawQuenchCmd < 0.0 THEN rModQuenchWaterValve_Cmd := 0.0; ELSE rModQuenchWaterValve_Cmd := rRawQuenchCmd; END_IF;

(* Update Previous Actuator Vector for Next Cycle Slew Rate Computation *)
vecU_Prev[1] := rModSteamValve_Cmd;
vecU_Prev[2] := rModAirBallastValve_Cmd;
vecU_Prev[3] := rModReliefVentValve_Cmd;
vecU_Prev[4] := rModQuenchWaterValve_Cmd;

(* Pack Master PackML & Subsystem Status Word (dwPackML_StatusWord) *)
dwPackML_StatusWord := 16#00000000;
IF bEnable THEN dwPackML_StatusWord := dwPackML_StatusWord OR 16#00000001; END_IF;
IF (nPackML_State > 10) AND (nPackML_State < 120) THEN dwPackML_StatusWord := dwPackML_StatusWord OR 16#00000002; END_IF; (* Cycle Active *)
IF (nPackML_State = 60) THEN dwPackML_StatusWord := dwPackML_StatusWord OR 16#00000004; END_IF; (* Hold Active *)
IF (nPackML_State = 90) THEN dwPackML_StatusWord := dwPackML_StatusWord OR 16#00000008; END_IF; (* Quench Active *)
IF bCycleComplete THEN dwPackML_StatusWord := dwPackML_StatusWord OR 16#00000010; END_IF;
IF bBatchAborted THEN dwPackML_StatusWord := dwPackML_StatusWord OR 16#00000020; END_IF;
IF (rDoorGasket_Pressure >= 5.50) THEN dwPackML_StatusWord := dwPackML_StatusWord OR 16#00000040; END_IF; (* Gasket Sealed *)
IF (rAccumulated_F0 >= rTargetF0_Lethality) THEN dwPackML_StatusWord := dwPackML_StatusWord OR 16#00000080; END_IF; (* F0 Lethality Reached *)
IF bHydrolockInfeedConveyor_Cmd THEN dwPackML_StatusWord := dwPackML_StatusWord OR 16#00000100; END_IF;
IF bHydrolockOutfeedConveyor_Cmd THEN dwPackML_StatusWord := dwPackML_StatusWord OR 16#00000200; END_IF;
IF bBottomCondensateDrain_Cmd THEN dwPackML_StatusWord := dwPackML_StatusWord OR 16#00000400; END_IF;
IF bCirculationPump_Cmd THEN dwPackML_StatusWord := dwPackML_StatusWord OR 16#00000800; END_IF;

(* Pack Active PackML State Byte into Upper Word (Bits 16..23) *)
dwPackML_StatusWord := dwPackML_StatusWord OR SHL(INT_TO_DWORD(nPackML_State), 16);

(* Pack Production Batch Counter into Upper Byte (Bits 24..31) *)
dwPackML_StatusWord := dwPackML_StatusWord OR SHL(INT_TO_DWORD(nBatchSequenceCounter AND 16#FF), 24);

END_FUNCTION_BLOCK
"""
    parts.append(phase8)

    full_code = "".join(parts)
    return full_code

if __name__ == "__main__":
    code = generate_iec_code()
    print("Generated code length:", len(code), "characters")
    print("First line:", code.splitlines()[0])
    print("Last line:", code.splitlines()[-1])

    assistant_content = f"```iec-st\n{code}\n```"

    prompt_exact = """You are Lumina's Elite Synthetic Data Architect for IEC 61131-3 Programmable Logic Controllers (V7 Max-Persona: 75+ years Principal Automation Fellow & Cyber-Physical Systems Chair).

### ASSIGNED COMMERCIAL INDUSTRIAL DOMAIN:
- Sector: Food & Beverage Processing
- Specific System: Continuous Retort Steam Autoclave Sterilizer with Overpressure Air Ballast & Multi-Basket Dynamic Hydrolock Cooling
- Target Function Block: `FB_FoodBev_RetortAutoclave_SterilizationCooling`

### MANDATORY TECHNICAL REQUIREMENTS:
1. **Mathematical Rigor**:
   - 4x4 Discrete State-Space Matrices (A, B, C, D) for can internal core temperature lethality F0 calculation (z=10°C, T_ref=121.1°C), steam header pressure dynamics, and air ballast overpressure balancing (P_air - P_sat(T) = 0.8 bar): x_{k+1} = A*x_k + B*u_k.
   - Receding-horizon MPC quadratic cost approximation for dynamic temperature ramp (121.1°C hold), pressure spike suppression (preventing can deformation/buckling), and sterile cold water quench pacing.
   - 2oo3 Triple Modular Redundancy (TMR) voting logic on retort vessel pressure and core temperature PT100 sensors with discrepancy timers.
   - ISA-18.2 multi-tiered alarm management (HH, H, L, LL with 0.1 bar / 0.5 deg C deadband hysteresis).
   - 12-stage PackML FSM (VESSEL_LOAD, DOOR_SEAL_PRESSURIZE, VENT_STEAM_SWEEP, PRESSURE_BUILD, STERILIZATION_HOLD_F0, AIR_BALLAST_INJECT, HOT_WATER_DRAIN, COLD_WATER_QUENCH, PRESSURE_RELIEF_VENT, DRAIN_RECOVERY, DOOR_UNSEAL, BASKET_DISCHARGE, etc.).
2. **SI Physical Units**:
   - Bracketed engineering units on all analog variables: `[bar]`, `[deg C]`, `[min]`, `[s]`, `[m3/h]`, `[l/min]`, `[ms]`, `[%]`.
3. **Parity & Syntax**:
   - 100% exact parity: Every IF has END_IF;, every CASE has END_CASE;, every FOR has END_FOR;.
   - First line: `FUNCTION_BLOCK FB_FoodBev_RetortAutoclave_SterilizationCooling`
   - Last line: `END_FUNCTION_BLOCK`
   - Triple backticks with `iec-st`: ```iec-st
4. **Length**:
   - Target exhaustive industrial code: 45,000 to 80,000+ characters. Zero truncation, zero placeholders.
5. **Execution & Persistence**:
   - Generate the code, construct the dataset JSON object with `messages: [{"role": "user", "content": "..."}, {"role": "assistant", "content": "```iec-st\n...\n```"}]`.
   - Save to `data/swarm_raw/agent_<uuid>.json` using Python in `run_command`.
   - Validate with `python validate_iec.py <filename>`. Ensure 0 errors.
   - Report completion with exact filename, character count, and parity validation status."""

    record = {
        "messages": [
            {"role": "user", "content": prompt_exact},
            {"role": "assistant", "content": f"```iec-st\n{code}\n```"}
        ]
    }

    file_uuid = uuid.uuid4().hex[:8]
    output_dir = Path("data/swarm_raw")
    output_dir.mkdir(parents=True, exist_ok=True)
    out_file = output_dir / f"agent_{file_uuid}.json"

    with open(out_file, "w", encoding="utf-8") as f:
        json.dump(record, f, ensure_ascii=False, indent=2)

    print(f"Successfully saved to {out_file} ({out_file.stat().st_size:,} bytes)")
