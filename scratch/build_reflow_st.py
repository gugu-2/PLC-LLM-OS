"""
Generator script for FB_Electronics_SMT_ReflowOven_12ZoneThermalProfile
Lumina Cyber-Physical Automation Engine
"""

import sys
import uuid
import json
import os
from pathlib import Path

# Add root directory to path for validate_iec
sys.path.insert(0, str(Path(__file__).parent.parent))
from validate_iec import check_parity, validate_json_file

def generate_reflow_fb():
    parts = []

    # 1. Header & Documentation
    header = """FUNCTION_BLOCK FB_Electronics_SMT_ReflowOven_12ZoneThermalProfile
(*
 ====================================================================================================
  LUMINA CYBER-PHYSICAL AUTOMATION ENGINE - ULTRA-RIGOROUS SYNTHETIC DATASET V7 MAX-PERSONA
  DOMAIN: ELECTRONICS & SEMICONDUCTOR PACKAGING (INDUSTRY RANK #2 - HIGH GLOBAL PLC DEMAND)
  SYSTEM: HIGH-DENSITY SURFACE MOUNT TECHNOLOGY (SMT) 12-ZONE CONVECTION REFLOW SOLDERING OVEN
          WITH CLOSED-LOOP NITROGEN (N2) ATMOSPHERE CONTROL, DYNAMIC GAS CURTAIN SEALING, AND
          ADVANCED SAC305 SOLDER ALLOY METALLURGICAL TIME-ABOVE-LIQUIDUS (TAL) REGULATION.
 ====================================================================================================
  APPLICABLE INDUSTRIAL CODES, NORMS, AND ARCHITECTURAL STANDARDS:
   - IPC-7095D: Design and Assembly Process Implementation for BGAs (Voiding, Intermetallics, Standoff).
   - IPC-A-610H: Acceptability of Electronic Assemblies (Class 3 High-Performance / Severe Harsh Environment).
   - IPC/JEDEC J-STD-020E: Moisture/Reflow Sensitivity Classification for Nonhermetic Solid State Devices.
   - IPC/JEDEC J-STD-004B / J-STD-005A: Requirements for Soldering Fluxes and Solder Pastes.
   - SEMI S2-0715 / SEMI S8-0712: Environmental, Health, and Safety / Ergonomics Guidelines for Semiconductor.
   - NFPA 86: Standard for Ovens and Furnaces (Atmospheric Control, Combustible Volatiles, Interlocks).
   - ISA-18.2 / IEC 62682: Management of Alarm Systems for Process and Manufacturing Industries.
   - IEC 61131-3 3rd Edition: Programmable controllers - Programming languages (Structured Text ST).
   - SMEMA Surface Mount Equipment Manufacturers Association Standard: Mechanical / Electrical Interface 1.2.
 ====================================================================================================
  CYBER-PHYSICAL REFLOW ARCHITECTURE & MULTI-PHYSICS OVERVIEW:
   1. 12-ZONE CONVECTIVE THERMAL EQUILIBRATION CONTINUUM:
      - 12 Independently Regulated Top Convection Heating Zones (Z01..Z12) with Brushless Variable Blowers.
      - 12 Independently Regulated Bottom Convection Heating Zones (Z01..Z12) with Brushless Variable Blowers.
      - Zones 01 to 03: Controlled Solvent Outgassing & Pre-Heat Ramp (1.0 to 2.2 deg C/s).
      - Zones 04 to 06: Thermal Soak & Inter-Package Delta-T Homogenization (150 to 190 deg C, 60 to 120 s).
      - Zones 07 to 08: Rapid Activation & Spike Transition toward Liquidus (200 to 220 deg C).
      - Zone 09: Ultra-Precision Peak Reflow Melting (235 to 248 deg C for SAC305, peak dwell 15 to 25 s).
      - Zones 10 to 12: Dual-Circuit Closed-Loop Inert Gas Quench Cooling (-2.5 to -4.0 deg C/s)
        optimizing Intermetallic Compound (IMC: Cu6Sn5 / Ag3Sn) nucleation and preventing grain embrittlement.
   2. CLOSED-LOOP NITROGEN INERTING & SUB-50 PPM RESIDUAL OXYGEN CONTROL:
      - Continuous Zirconia (ZrO2) Multi-Point Oxygen Sensors in Peak and Soak Zones (Ch A, Ch B, Ch C).
      - Aerodynamic Nitrogen Knife Gas Curtains at Entrance and Exit Tunnels suppressing Venturi air ingress.
      - Variable Frequency Exhaust Extraction Dampers maintaining laminar tunnel differential pressure (6 to 12 Pa).
      - Rapid Nitrogen Inerting Purge Sequence driving ambient oxygen below 50 ppm prior to thermal cycling.
   3. 2oo3 TRIPLE MODULAR REDUNDANCY (TMR) SENSING SUITE:
      - Peak Reflow Zone 09 Top & Bottom Thermocouple Triplets with Pairwise Discrepancy Debounce Timers.
      - Soak Zone 05 Critical Differential Thermocouple Triplet.
      - Tunnel Residual Oxygen Analyzer Triplet with Automatic Degraded 2oo2 / 1oo1 Bumpless Transfer.
   4. 4x4 MULTIVARIABLE DISCRETE STATE-SPACE THERMAL CONDUCTANCE MODEL:
      - Dynamic state vector per zone cluster: Top Air Temp, Bottom Air Temp, PCB Core, Component Junction.
      - Continuous-to-discrete state transition matrices (A, B, C, D) accounting for convective velocity,
        boundary-layer Reynolds number, and localized thermal capacitance variations.
   5. RECEDING-HORIZON MODEL PREDICTIVE CONTROL (MPC) WITH PROJECTED GRADIENT DESCENT:
      - Quadratic cost functional balancing Delta-T minimization, thermal profile adherence, and N2 usage.
      - Adjoint costate backward recursion and actuator saturation/slew rate projection over 5-step horizon.
   6. 12-STAGE PACKML DETERMINISTIC PRODUCTION FINITE STATE MACHINE:
      - Seamless progression from Inerting Purge, Standby Idle, Ramping, Stabilization, Ingress,
        Active Soak, Spike Ramp, Peak TAL Integration, Fast Quench, Egress, through Clean Bakeout.
   7. ISA-18.2 MULTI-TIER ALARM MANAGEMENT & 32-BIT BIT-PACKED STATUS WORDS:
      - Full High-High (HH), High (H), Low (L), Low-Low (LL) trip tiers with 1.5 deg C / 5.0 ppm hysteresis.
 ====================================================================================================
*)"""
    parts.append(header)

    # 2. VAR_INPUT
    var_input = """VAR_INPUT
    (* =========================================================================================== *)
    (* 1.0 SUPERVISORY COMMANDS, MASTER SYSTEM TIMING & OPERATING PERMISSIVES                      *)
    (* =========================================================================================== *)
    bMasterEnable                       : BOOL := FALSE;        (* Master station electrical & thermal enable *)
    bSafetyCircuitOK                    : BOOL := FALSE;        (* Emergency Stop & Thermal Cutout Safety Status *)
    bAlarmReset                         : BOOL := FALSE;        (* Operator alarm acknowledge and reset pulse *)
    bAutoCycleStart                     : BOOL := FALSE;        (* Production automatic cycling trigger *)
    bStandbyEcoModeCmd                  : BOOL := FALSE;        (* Energy saving economizer thermal standby command *)
    bManualPurgeCmd                     : BOOL := FALSE;        (* Manual high-flow nitrogen tunnel purge command *)
    bMaintenanceBakeoutCmd              : BOOL := FALSE;        (* Pyrolytic flux management bakeout cycle command *)
    iSelectedRecipeID                   : INT  := 1;            (* Active solder profile recipe: 1=SAC305, 2=SnPb, 3=LowTemp *)
    rScanTime_s                         : REAL := 0.010;        (* Deterministic task scan period [s] *)

    (* =========================================================================================== *)
    (* 2.0 SMEMA CONVEYOR INTERFACE & OPTICAL BOARD TRACKING SENSORS                               *)
    (* =========================================================================================== *)
    bSMEMA_UpstreamBoardAvailable       : BOOL := FALSE;        (* SMEMA upstream pick-and-place board ready [BOOL] *)
    bSMEMA_DownstreamMachineReady       : BOOL := TRUE;         (* SMEMA downstream AOI/unloader machine ready [BOOL] *)
    bEntryBoardDetectPE_ChA             : BOOL := FALSE;        (* Ingress tunnel optical photoeye Ch A [BOOL] *)
    bEntryBoardDetectPE_ChB             : BOOL := FALSE;        (* Ingress tunnel optical photoeye Ch B [BOOL] *)
    bExitBoardDetectPE_ChA              : BOOL := FALSE;        (* Egress tunnel optical photoeye Ch A [BOOL] *)
    bExitBoardDetectPE_ChB              : BOOL := FALSE;        (* Egress tunnel optical photoeye Ch B [BOOL] *)
    bCenterTunnelBoardPE                : BOOL := FALSE;        (* Center transition optical verification photoeye [BOOL] *)

    (* =========================================================================================== *)
    (* 3.0 2oo3 TRIPLE MODULAR REDUNDANCY (TMR) CRITICAL THERMAL & ATMOSPHERE TRANSMITTERS         *)
    (* =========================================================================================== *)
    (* Zone 09 (Peak Reflow) Top Thermocouple Triplet [deg C] *)
    TT_ZONE09_TOP_ChA                   : REAL := 25.0;         (* Peak Reflow Zone 09 Top Temperature Ch A [deg C] *)
    TT_ZONE09_TOP_ChB                   : REAL := 25.0;         (* Peak Reflow Zone 09 Top Temperature Ch B [deg C] *)
    TT_ZONE09_TOP_ChC                   : REAL := 25.0;         (* Peak Reflow Zone 09 Top Temperature Ch C [deg C] *)

    (* Zone 09 (Peak Reflow) Bottom Thermocouple Triplet [deg C] *)
    TT_ZONE09_BOT_ChA                   : REAL := 25.0;         (* Peak Reflow Zone 09 Bottom Temperature Ch A [deg C] *)
    TT_ZONE09_BOT_ChB                   : REAL := 25.0;         (* Peak Reflow Zone 09 Bottom Temperature Ch B [deg C] *)
    TT_ZONE09_BOT_ChC                   : REAL := 25.0;         (* Peak Reflow Zone 09 Bottom Temperature Ch C [deg C] *)

    (* Zone 08 (Spike Reflow) Top Thermocouple Triplet [deg C] *)
    TT_ZONE08_TOP_ChA                   : REAL := 25.0;         (* Spike Reflow Zone 08 Top Temperature Ch A [deg C] *)
    TT_ZONE08_TOP_ChB                   : REAL := 25.0;         (* Spike Reflow Zone 08 Top Temperature Ch B [deg C] *)
    TT_ZONE08_TOP_ChC                   : REAL := 25.0;         (* Spike Reflow Zone 08 Top Temperature Ch C [deg C] *)

    (* Zone 05 (Thermal Soak Plateau) Top Thermocouple Triplet [deg C] *)
    TT_ZONE05_TOP_ChA                   : REAL := 25.0;         (* Soak Plateau Zone 05 Top Temperature Ch A [deg C] *)
    TT_ZONE05_TOP_ChB                   : REAL := 25.0;         (* Soak Plateau Zone 05 Top Temperature Ch B [deg C] *)
    TT_ZONE05_TOP_ChC                   : REAL := 25.0;         (* Soak Plateau Zone 05 Top Temperature Ch C [deg C] *)

    (* Residual Oxygen Concentration Analyzer Triplet (Zirconia Sensors) [ppm] *)
    AT_OXYGEN_PPM_ChA                   : REAL := 209000.0;     (* Tunnel Residual Oxygen Concentration Ch A [ppm] *)
    AT_OXYGEN_PPM_ChB                   : REAL := 209000.0;     (* Tunnel Residual Oxygen Concentration Ch B [ppm] *)
    AT_OXYGEN_PPM_ChC                   : REAL := 209000.0;     (* Tunnel Residual Oxygen Concentration Ch C [ppm] *)

    (* =========================================================================================== *)
    (* 4.0 12-ZONE DUAL-SIDED CONVECTION TEMPERATURE TRANSMITTERS [deg C]                         *)
    (* =========================================================================================== *)
    TT_Zone01_Top                       : REAL := 25.0;         (* Zone 01 Pre-Heat Top Temperature [deg C] *)
    TT_Zone01_Bot                       : REAL := 25.0;         (* Zone 01 Pre-Heat Bottom Temperature [deg C] *)
    TT_Zone02_Top                       : REAL := 25.0;         (* Zone 02 Pre-Heat Top Temperature [deg C] *)
    TT_Zone02_Bot                       : REAL := 25.0;         (* Zone 02 Pre-Heat Bottom Temperature [deg C] *)
    TT_Zone03_Top                       : REAL := 25.0;         (* Zone 03 Pre-Heat Top Temperature [deg C] *)
    TT_Zone03_Bot                       : REAL := 25.0;         (* Zone 03 Pre-Heat Bottom Temperature [deg C] *)
    TT_Zone04_Top                       : REAL := 25.0;         (* Zone 04 Soak Top Temperature [deg C] *)
    TT_Zone04_Bot                       : REAL := 25.0;         (* Zone 04 Soak Bottom Temperature [deg C] *)
    TT_Zone05_Bot                       : REAL := 25.0;         (* Zone 05 Soak Bottom Temperature [deg C] *)
    TT_Zone06_Top                       : REAL := 25.0;         (* Zone 06 Soak Top Temperature [deg C] *)
    TT_Zone06_Bot                       : REAL := 25.0;         (* Zone 06 Soak Bottom Temperature [deg C] *)
    TT_Zone07_Top                       : REAL := 25.0;         (* Zone 07 Spike Top Temperature [deg C] *)
    TT_Zone07_Bot                       : REAL := 25.0;         (* Zone 07 Spike Bottom Temperature [deg C] *)
    TT_Zone08_Bot                       : REAL := 25.0;         (* Zone 08 Spike Bottom Temperature [deg C] *)
    TT_Zone10_Top                       : REAL := 25.0;         (* Zone 10 Quench Cool 1 Top Temperature [deg C] *)
    TT_Zone10_Bot                       : REAL := 25.0;         (* Zone 10 Quench Cool 1 Bottom Temperature [deg C] *)
    TT_Zone11_Top                       : REAL := 25.0;         (* Zone 11 Quench Cool 2 Top Temperature [deg C] *)
    TT_Zone11_Bot                       : REAL := 25.0;         (* Zone 11 Quench Cool 2 Bottom Temperature [deg C] *)
    TT_Zone12_Top                       : REAL := 25.0;         (* Zone 12 Final Cool Top Temperature [deg C] *)
    TT_Zone12_Bot                       : REAL := 25.0;         (* Zone 12 Final Cool Bottom Temperature [deg C] *)

    (* =========================================================================================== *)
    (* 5.0 MOTION, GAS DYNAMICS, EXHAUST & FLUID AUXILIARY TRANSMITTERS                            *)
    (* =========================================================================================== *)
    ST_ConveyorBeltSpeed_ChA            : REAL := 0.0;          (* Mesh Belt & Pin Chain Speed Sensor Ch A [m/min] *)
    ST_ConveyorBeltSpeed_ChB            : REAL := 0.0;          (* Mesh Belt & Pin Chain Speed Sensor Ch B [m/min] *)
    WT_ConveyorChainTension_N           : REAL := 450.0;        (* Edge Hold Pin Chain Mechanical Tension [N] *)
    ZT_ConveyorWidthEncoder_mm          : REAL := 250.0;        (* Motorized Rail Width Real-Time Encoder [mm] *)
    PT_NitrogenSupplyPressure_bar       : REAL := 6.2;          (* Nitrogen Facility Supply Header Pressure [bar] *)
    FT_NitrogenSupplyFlow_lpm           : REAL := 280.0;        (* Nitrogen Mass Flow Controller Actual Injected [l/min] *)
    PT_TunnelDifferentialPressure_Pa    : REAL := 8.5;          (* Reflow Tunnel vs Ambient Differential Pressure [Pa] *)
    PT_ExhaustDraftPressure_Pa          : REAL := -18.0;        (* Flux Extraction Exhaust Draft Negative Pressure [Pa] *)
    FT_CoolingWaterFlow_lpm             : REAL := 32.0;         (* Cooling Zone Water Heat Exchanger Flow Rate [l/min] *)
    TT_CoolingWaterInlet_degC           : REAL := 18.5;         (* Cooling Water Loop Supply Temperature [deg C] *)
    IT_TotalHeaterCurrent_A             : REAL := 115.0;        (* Total 3-Phase Solid-State Relay Heater Load Current [A] *)
    VT_MainsVoltageL1L2_V               : REAL := 400.0;        (* Electrical Supply Line RMS Voltage [V] *)

    (* =========================================================================================== *)
    (* 6.0 THERMAL PROFILE RECIPE PARAMETERS & METALLURGICAL BOUNDS                                *)
    (* =========================================================================================== *)
    rRecipeConveyorSpeed_mpm            : REAL := 0.95;         (* Baseline Paced Transport Velocity [m/min] *)
    rRecipePeakTempTarget_degC          : REAL := 242.0;        (* SAC305 Target Peak Temperature [deg C] *)
    rRecipeLiquidusTemp_degC            : REAL := 217.0;        (* SAC305 Solder Alloy Liquidus Threshold [deg C] *)
    rRecipeMinTAL_s                     : REAL := 45.0;         (* Minimum Permissible Time Above Liquidus [s] *)
    rRecipeMaxTAL_s                     : REAL := 75.0;         (* Maximum Permissible Time Above Liquidus [s] *)
    rRecipeMaxBoardDeltaT_degC          : REAL := 12.0;         (* Maximum Allowable Cross-Board Thermal Gradient [deg C] *)
    rRecipeMaxPreheatRamp_degCps        : REAL := 2.2;          (* Maximum Permissible Heating Slew Rate [deg C/s] *)
    rRecipeMaxCoolingRate_degCps        : REAL := -3.8;         (* Maximum Permissible Quench Cooling Slope [deg C/s] *)
    rRecipeTargetOxygen_ppm             : REAL := 45.0;         (* Maximum Permissible Residual Oxygen Blanket [ppm] *)
    rRecipeTunnelDeltaP_Pa              : REAL := 8.0;          (* Target Aerodynamic Tunnel Differential Overpressure [Pa] *)
    rRecipeRailWidthSetpoint_mm         : REAL := 250.0;        (* Target Motorized Rail Width for Active PCB [mm] *)
END_VAR"""
    parts.append(var_input)

    # 3. VAR_OUTPUT
    var_output = """VAR_OUTPUT
    (* =========================================================================================== *)
    (* 1.0 12-ZONE HEATING ACTUATION & THYRISTOR / SSR DUTY CYCLE COMMANDS [%]                     *)
    (* =========================================================================================== *)
    rZoneHeaterDuty_Top01               : REAL;                 (* Zone 01 Top Heater PWM Duty Cycle Output [%] *)
    rZoneHeaterDuty_Bot01               : REAL;                 (* Zone 01 Bottom Heater PWM Duty Cycle Output [%] *)
    rZoneHeaterDuty_Top02               : REAL;                 (* Zone 02 Top Heater PWM Duty Cycle Output [%] *)
    rZoneHeaterDuty_Bot02               : REAL;                 (* Zone 02 Bottom Heater PWM Duty Cycle Output [%] *)
    rZoneHeaterDuty_Top03               : REAL;                 (* Zone 03 Top Heater PWM Duty Cycle Output [%] *)
    rZoneHeaterDuty_Bot03               : REAL;                 (* Zone 03 Bottom Heater PWM Duty Cycle Output [%] *)
    rZoneHeaterDuty_Top04               : REAL;                 (* Zone 04 Top Heater PWM Duty Cycle Output [%] *)
    rZoneHeaterDuty_Bot04               : REAL;                 (* Zone 04 Bottom Heater PWM Duty Cycle Output [%] *)
    rZoneHeaterDuty_Top05               : REAL;                 (* Zone 05 Top Heater PWM Duty Cycle Output [%] *)
    rZoneHeaterDuty_Bot05               : REAL;                 (* Zone 05 Bottom Heater PWM Duty Cycle Output [%] *)
    rZoneHeaterDuty_Top06               : REAL;                 (* Zone 06 Top Heater PWM Duty Cycle Output [%] *)
    rZoneHeaterDuty_Bot06               : REAL;                 (* Zone 06 Bottom Heater PWM Duty Cycle Output [%] *)
    rZoneHeaterDuty_Top07               : REAL;                 (* Zone 07 Top Heater PWM Duty Cycle Output [%] *)
    rZoneHeaterDuty_Bot07               : REAL;                 (* Zone 07 Bottom Heater PWM Duty Cycle Output [%] *)
    rZoneHeaterDuty_Top08               : REAL;                 (* Zone 08 Top Heater PWM Duty Cycle Output [%] *)
    rZoneHeaterDuty_Bot08               : REAL;                 (* Zone 08 Bottom Heater PWM Duty Cycle Output [%] *)
    rZoneHeaterDuty_Top09               : REAL;                 (* Zone 09 Top Peak Heater PWM Duty Cycle Output [%] *)
    rZoneHeaterDuty_Bot09               : REAL;                 (* Zone 09 Bottom Peak Heater PWM Duty Cycle Output [%] *)

    (* =========================================================================================== *)
    (* 2.0 COOLING ZONE VALVES & BLOWER CONVECTION FREQUENCY INVERTER DRIVES [%]                   *)
    (* =========================================================================================== *)
    rCoolingZoneModValve_Z10_pct        : REAL;                 (* Zone 10 Quench Water Heat Exchanger Valve [%] *)
    rCoolingZoneModValve_Z11_pct        : REAL;                 (* Zone 11 Quench Water Heat Exchanger Valve [%] *)
    rCoolingZoneModValve_Z12_pct        : REAL;                 (* Zone 12 Final Cooling Water Modulating Valve [%] *)
    rBlowerFrequencyCmd_Z01_Z03_pct     : REAL;                 (* Zones 01-03 Pre-Heat Convection Blower Speed [%] *)
    rBlowerFrequencyCmd_Z04_Z06_pct     : REAL;                 (* Zones 04-06 Soak Convection Blower Speed [%] *)
    rBlowerFrequencyCmd_Z07_Z09_pct     : REAL;                 (* Zones 07-09 Reflow Convection Blower Speed [%] *)
    rBlowerFrequencyCmd_Z10_Z12_pct     : REAL;                 (* Zones 10-12 Quench Cooling Blower Speed [%] *)

    (* =========================================================================================== *)
    (* 3.0 MOTION, GAS ATMOSPHERE & EXHAUST DAMPER ACTUATION COMMANDS                              *)
    (* =========================================================================================== *)
    bConveyorDriveRunCmd                : BOOL;                 (* Precision Inverter Conveyor Run Contactor *)
    rConveyorSpeedCmd_mpm               : REAL;                 (* Conveyor Paced Velocity Target Command [m/min] *)
    bRailWidthAdjustMotorRun            : BOOL;                 (* Motorized Rail Width Adjuster Motor Run *)
    rRailWidthAdjustSpeed_pct           : REAL;                 (* Motorized Rail Width Adjuster Velocity [%] *)
    rNitrogenProportionalValve_pct      : REAL;                 (* Main Nitrogen Blanket Modulating Mass Flow Valve [%] *)
    bNitrogenFastPurgeSolenoidCmd       : BOOL;                 (* High-Volume Emergency Inerting Purge Solenoid *)
    rExhaustExtractionDamper_pct        : REAL;                 (* Flux Collection Exhaust Modulating Draft Damper [%] *)
    bCoolingWaterPumpCmd                : BOOL;                 (* Recirculating Cooling Water Booster Pump Contactor *)

    (* =========================================================================================== *)
    (* 4.0 SMEMA SIGNALS & PRODUCTION FINITE STATE MACHINE TELEMETRY                               *)
    (* =========================================================================================== *)
    bSMEMA_OvenReadyForUpstreamBoard    : BOOL;                 (* SMEMA Ready signal to upstream placement machine *)
    bSMEMA_BoardAvailableForDownstream  : BOOL;                 (* SMEMA Board Ready signal to downstream machine *)
    iActiveFSMState                     : INT;                  (* Current PackML Production State Code [10..120] *)
    bStationInCycle                     : BOOL;                 (* Active Production Thermal Cycling In Progress *)
    bStabilizationComplete              : BOOL;                 (* All 12 Zones within Steady-State Thermal Window *)
    bPurgeSequenceActive                : BOOL;                 (* Active High-Volume Nitrogen Purge In Progress *)

    (* =========================================================================================== *)
    (* 5.0 METALLURGICAL QUALITY METRICS & TELEMETRY REGISTERS                                     *)
    (* =========================================================================================== *)
    rVotedPeakTemp_degC                 : REAL;                 (* 2oo3 TMR Voted Zone 09 Peak Temperature [deg C] *)
    rVotedOxygenConc_ppm                : REAL;                 (* 2oo3 TMR Voted Tunnel Residual Oxygen Level [ppm] *)
    rCurrentBoardTAL_s                  : REAL;                 (* Real-Time Active Board Time Above Liquidus [s] *)
    rMaxObservedCrossBoardDeltaT_degC   : REAL;                 (* Highest Observed Cross-Board Delta-T [deg C] *)
    rCalculatedCoolingGradient_degCps   : REAL;                 (* Solidification Transition Quench Gradient [deg C/s] *)
    rEstimatedIMCGrowth_nm              : REAL;                 (* Cumulative Solder Intermetallic Layer Estimate [nm] *)
    bSolderQualityPassIPC               : BOOL;                 (* Total Solder Profile Compliance to IPC Class 3 *)
    bEmergencyThermalCutoutActive       : BOOL;                 (* Hardware Safety Contact Open / Thermal Runaway *)

    (* =========================================================================================== *)
    (* 6.0 ISA-18.2 32-BIT BIT-PACKED DIAGNOSTIC & ALARM WORDS                                     *)
    (* =========================================================================================== *)
    dwDiag01_ThermalAlarms              : DWORD;                (* Diagnostic Word 01: 12-Zone Thermal HH/H/L/LL Alarms *)
    dwDiag02_AtmosphereAlarms           : DWORD;                (* Diagnostic Word 02: N2, O2, Exhaust & Pressure Alarms *)
    dwDiag03_ConveyorMotionAlarms       : DWORD;                (* Diagnostic Word 03: Conveyor, Jam, Tension & SMEMA *)
    dwDiag04_QualitySafetyStatus        : DWORD;                (* Diagnostic Word 04: TAL, IMC, Delta-T & Safety Cutouts *)
END_VAR"""
    parts.append(var_output)

    # 4. VAR (Internal Variables)
    var_internal = """VAR
    (* =========================================================================================== *)
    (* 1.0 2oo3 TRIPLE MODULAR REDUNDANCY (TMR) REGISTERS, TIMERS & DISCREPANCY DETECTORS         *)
    (* =========================================================================================== *)
    (* Peak Zone 09 Top Thermocouple Triplet *)
    rZ09_Top_Voted_degC                 : REAL := 25.0;         (* 2oo3 Voted Peak Top Temperature [deg C] *)
    bZ09_Top_Healthy                    : BOOL := TRUE;         (* Zone 09 Top Triplet Fully Healthy *)
    bZ09_Top_ChA_Fault                  : BOOL := FALSE;        (* Zone 09 Top Ch A Discrepancy Latched *)
    bZ09_Top_ChB_Fault                  : BOOL := FALSE;        (* Zone 09 Top Ch B Discrepancy Latched *)
    bZ09_Top_ChC_Fault                  : BOOL := FALSE;        (* Zone 09 Top Ch C Discrepancy Latched *)
    rZ09_Top_Timer_AB                   : REAL := 0.0;          (* Ch A-B Discrepancy Debounce Timer [s] *)
    rZ09_Top_Timer_BC                   : REAL := 0.0;          (* Ch B-C Discrepancy Debounce Timer [s] *)
    rZ09_Top_Timer_CA                   : REAL := 0.0;          (* Ch C-A Discrepancy Debounce Timer [s] *)

    (* Peak Zone 09 Bottom Thermocouple Triplet *)
    rZ09_Bot_Voted_degC                 : REAL := 25.0;         (* 2oo3 Voted Peak Bottom Temperature [deg C] *)
    bZ09_Bot_Healthy                    : BOOL := TRUE;         (* Zone 09 Bottom Triplet Fully Healthy *)
    bZ09_Bot_ChA_Fault                  : BOOL := FALSE;        (* Zone 09 Bottom Ch A Discrepancy Latched *)
    bZ09_Bot_ChB_Fault                  : BOOL := FALSE;        (* Zone 09 Bottom Ch B Discrepancy Latched *)
    bZ09_Bot_ChC_Fault                  : BOOL := FALSE;        (* Zone 09 Bottom Ch C Discrepancy Latched *)
    rZ09_Bot_Timer_AB                   : REAL := 0.0;          (* Ch A-B Discrepancy Debounce Timer [s] *)
    rZ09_Bot_Timer_BC                   : REAL := 0.0;          (* Ch B-C Discrepancy Debounce Timer [s] *)
    rZ09_Bot_Timer_CA                   : REAL := 0.0;          (* Ch C-A Discrepancy Debounce Timer [s] *)

    (* Spike Zone 08 Top Thermocouple Triplet *)
    rZ08_Top_Voted_degC                 : REAL := 25.0;         (* 2oo3 Voted Spike Top Temperature [deg C] *)
    bZ08_Top_Healthy                    : BOOL := TRUE;         (* Zone 08 Top Triplet Fully Healthy *)
    bZ08_Top_ChA_Fault                  : BOOL := FALSE;        (* Zone 08 Top Ch A Discrepancy Latched *)
    bZ08_Top_ChB_Fault                  : BOOL := FALSE;        (* Zone 08 Top Ch B Discrepancy Latched *)
    bZ08_Top_ChC_Fault                  : BOOL := FALSE;        (* Zone 08 Top Ch C Discrepancy Latched *)
    rZ08_Top_Timer_AB                   : REAL := 0.0;          (* Ch A-B Discrepancy Debounce Timer [s] *)
    rZ08_Top_Timer_BC                   : REAL := 0.0;          (* Ch B-C Discrepancy Debounce Timer [s] *)
    rZ08_Top_Timer_CA                   : REAL := 0.0;          (* Ch C-A Discrepancy Debounce Timer [s] *)

    (* Soak Zone 05 Top Thermocouple Triplet *)
    rZ05_Top_Voted_degC                 : REAL := 25.0;         (* 2oo3 Voted Soak Top Temperature [deg C] *)
    bZ05_Top_Healthy                    : BOOL := TRUE;         (* Zone 05 Top Triplet Fully Healthy *)
    bZ05_Top_ChA_Fault                  : BOOL := FALSE;        (* Zone 05 Top Ch A Discrepancy Latched *)
    bZ05_Top_ChB_Fault                  : BOOL := FALSE;        (* Zone 05 Top Ch B Discrepancy Latched *)
    bZ05_Top_ChC_Fault                  : BOOL := FALSE;        (* Zone 05 Top Ch C Discrepancy Latched *)
    rZ05_Top_Timer_AB                   : REAL := 0.0;          (* Ch A-B Discrepancy Debounce Timer [s] *)
    rZ05_Top_Timer_BC                   : REAL := 0.0;          (* Ch B-C Discrepancy Debounce Timer [s] *)
    rZ05_Top_Timer_CA                   : REAL := 0.0;          (* Ch C-A Discrepancy Debounce Timer [s] *)

    (* Residual Oxygen Concentration Analyzer Triplet *)
    rO2_Voted_ppm                       : REAL := 209000.0;     (* 2oo3 Voted Residual Oxygen Concentration [ppm] *)
    bO2_Sensors_Healthy                 : BOOL := TRUE;         (* Oxygen Analyzer Triplet Fully Healthy *)
    bO2_ChA_Fault                       : BOOL := FALSE;        (* Oxygen Analyzer Ch A Discrepancy Latched *)
    bO2_ChB_Fault                       : BOOL := FALSE;        (* Oxygen Analyzer Ch B Discrepancy Latched *)
    bO2_ChC_Fault                       : BOOL := FALSE;        (* Oxygen Analyzer Ch C Discrepancy Latched *)
    rO2_Timer_AB                        : REAL := 0.0;          (* O2 Ch A-B Discrepancy Debounce Timer [s] *)
    rO2_Timer_BC                        : REAL := 0.0;          (* O2 Ch B-C Discrepancy Debounce Timer [s] *)
    rO2_Timer_CA                        : REAL := 0.0;          (* O2 Ch C-A Discrepancy Debounce Timer [s] *)

    (* TMR Discrepancy Calibration Thresholds & Filters *)
    c_rTempDiscrepancyLimit_degC        : REAL := 2.50;         (* Temperature TMR Mismatch Threshold [deg C] *)
    c_rO2_DiscrepancyLimit_ppm          : REAL := 8.00;         (* Oxygen TMR Mismatch Threshold [ppm] *)
    c_rTMR_DebounceFilter_s             : REAL := 0.250;        (* Persistence Time before Latching Channel Fault [s] *)

    (* =========================================================================================== *)
    (* 2.0 4x4 MULTIVARIABLE DISCRETE STATE-SPACE THERMAL MATRICES (Ts = 0.010 s)                  *)
    (* =========================================================================================== *)
    (* State Vector x: [T_top_air, T_bot_air, T_pcb_laminate, T_solder_joint] *)
    (* Input Vector u: [Duty_top, Duty_bot, Blower_flow, Conveyor_speed] *)
    x_state_preheat                     : ARRAY[1..4] OF REAL;  (* Pre-Heat Active State Vector *)
    x_next_preheat                      : ARRAY[1..4] OF REAL;  (* Pre-Heat Propagated State Vector *)
    x_state_soak                        : ARRAY[1..4] OF REAL;  (* Thermal Soak Active State Vector *)
    x_next_soak                         : ARRAY[1..4] OF REAL;  (* Thermal Soak Propagated State Vector *)
    x_state_reflow                      : ARRAY[1..4] OF REAL;  (* Peak Reflow Active State Vector *)
    x_next_reflow                       : ARRAY[1..4] OF REAL;  (* Peak Reflow Propagated State Vector *)
    x_state_cool                        : ARRAY[1..4] OF REAL;  (* Quench Cool Active State Vector *)
    x_next_cool                         : ARRAY[1..4] OF REAL;  (* Quench Cool Propagated State Vector *)

    (* Discrete State Transition Matrix A_reflow (4x4) at Ts = 0.010 s *)
    mat_A_reflow                        : ARRAY[1..4, 1..4] OF REAL; (* Discrete System Matrix A *)
    (* Discrete Input Coupling Matrix B_reflow (4x4) at Ts = 0.010 s *)
    mat_B_reflow                        : ARRAY[1..4, 1..4] OF REAL; (* Discrete Input Matrix B *)
    (* Discrete Measurement Matrix C_reflow (4x4) *)
    mat_C_reflow                        : ARRAY[1..4, 1..4] OF REAL; (* Discrete Direct Output Matrix C *)
    (* Discrete Direct Feedthrough Matrix D_reflow (4x4) *)
    mat_D_reflow                        : ARRAY[1..4, 1..4] OF REAL; (* Feedthrough Direct Matrix D *)

    (* Convective & Radiative Coupling Physical Model Constants *)
    c_rThermalCap_Air_JperK             : REAL := 450.0;        (* Zone Convection Air Chamber Capacitance [J/K] *)
    c_rThermalCap_PCB_JperK             : REAL := 185.0;        (* Multilayer FR4 Core Thermal Capacitance [J/K] *)
    c_rThermalCap_Joint_JperK           : REAL := 12.5;         (* Solder Interconnect Effective Capacitance [J/K] *)
    c_rHeatTransferBase_WperK           : REAL := 28.5;         (* Baseline Convective Conductance [W/K] *)
    c_rRadiationCoeff_WperK4            : REAL := 1.85E-9;      (* Stefan-Boltzmann Emissivity Form Factor [W/K^4] *)

    (* =========================================================================================== *)
    (* 3.0 RECEDING-HORIZON MPC COST FUNCTION ARRAYS & TRAJECTORY BUFFERS                          *)
    (* =========================================================================================== *)
    (* Prediction Horizon Np = 5, Control Horizon Nc = 3 *)
    mat_Q_diag                          : ARRAY[1..4] OF REAL;  (* State Deviation Penalty Weights Q *)
    mat_R_diag                          : ARRAY[1..4] OF REAL;  (* Actuator Effort Penalty Weights R *)
    mat_S_diag                          : ARRAY[1..4] OF REAL;  (* Actuator Slew Rate Penalty Weights S *)
    mat_P_diag                          : ARRAY[1..4] OF REAL;  (* Terminal State Cost Weights P *)

    x_pred_traj                         : ARRAY[1..5, 1..4] OF REAL; (* Predicted State Trajectory Buffer *)
    u_opt_traj                          : ARRAY[1..4, 1..4] OF REAL; (* Actuator Trajectory Control Buffer *)
    u_prev_scan                         : ARRAY[1..4] OF REAL;  (* Previous Scan Actuator Action *)
    p_adjoint_vec                       : ARRAY[1..5, 1..4] OF REAL; (* Backward Costate Adjoint Buffer *)
    grad_cost                           : ARRAY[1..4, 1..4] OF REAL; (* Cost Gradient w.r.t Actuation *)

    (* MPC Actuator Saturation & Rate-of-Change Hard Limits *)
    u_min_bounds                        : ARRAY[1..4] OF REAL;  (* Lower Saturation Bounds [Duty %, m/min] *)
    u_max_bounds                        : ARRAY[1..4] OF REAL;  (* Upper Saturation Bounds [Duty %, m/min] *)
    du_max_limits                       : ARRAY[1..4] OF REAL;  (* Maximum Step Slew Delta [Delta %/scan] *)
    rMPC_StepSize_alpha                 : REAL := 0.042;        (* Projected Gradient Descent Learning Rate *)

    (* =========================================================================================== *)
    (* 4.0 NITROGEN ATMOSPHERE MASS BALANCE & DYNAMIC GAS CURTAIN MODEL REGISTERS                  *)
    (* =========================================================================================== *)
    rTunnelGasVolume_m3                 : REAL := 4.85;         (* Effective Enclosed Tunnel Chamber Volume [m^3] *)
    rAmbientOxygenConcentration_ppm     : REAL := 209460.0;     (* Clean Air Reference Oxygen Mole Fraction [ppm] *)
    rOxygenDiffusionRate_ppmps          : REAL := 0.0;          (* Dynamic Leakage Ingress Slope [ppm/s] *)
    rNitrogenDilutionFactor             : REAL := 0.0;          (* Instantaneous Injected N2 Scavenging Index *)
    rCurtainPressureError_Pa            : REAL := 0.0;          (* Aerodynamic Gas Knife Pressure Error [Pa] *)
    rCurtainPressureIntegrator          : REAL := 0.0;          (* Aerodynamic Pressure Loop Integral [Pa*s] *)
    rExhaustDraftError_Pa               : REAL := 0.0;          (* Extraction Flue Negative Pressure Error [Pa] *)
    rExhaustDraftIntegrator             : REAL := 0.0;          (* Extraction Draft Loop Integral [Pa*s] *)

    (* =========================================================================================== *)
    (* 5.0 METALLURGICAL TIME-ABOVE-LIQUIDUS (TAL) & SOLDER JOINT FORMATION OBSERVER               *)
    (* =========================================================================================== *)
    rBoardTAL_Accumulator_s             : REAL := 0.0;          (* Integrated Seconds T_joint > Liquidus [s] *)
    bBoardAboveLiquidusActive           : BOOL := FALSE;        (* Instantaneous Molten Liquidus Solder Flag *)
    rPeakTemperatureRecorded_degC      : REAL := 25.0;         (* Peak Temperature Observed during Passing [deg C] *)
    rPreheatSlope_degCps                : REAL := 0.0;          (* Measured Temperature Slew in Ramp Section [deg C/s] *)
    rCoolingQuenchSlope_degCps          : REAL := 0.0;          (* Measured Cooling Velocity in Quench Section [deg C/s] *)
    rCoolingTempHistory                 : ARRAY[1..10] OF REAL; (* Historical Sliding Buffer for Quench Derivative *)
    iCoolingHistIndex                   : INT  := 1;            (* Rolling Buffer Ring Index *)
    rIMC_EffectiveGrowthRate_nmps       : REAL := 0.0;          (* Arrhenius Diffusion Rate for Cu6Sn5 [nm/s] *)
    rCumulativeIMC_Thickness_nm         : REAL := 0.0;          (* Estimated Conformal Intermetallic Layer [nm] *)
    c_rArrheniusActivation_Q_JperMol    : REAL := 78500.0;      (* Activation Energy for SAC305 IMC Formation [J/mol] *)
    c_rUniversalGasConstant_R           : REAL := 8.3144;       (* Universal Gas Constant [J/(mol*K)] *)

    (* =========================================================================================== *)
    (* 6.0 12-ZONE ISA-18.2 MULTI-TIER ALARM LIMITS & 1.5 deg C / 5.0 ppm DEADBAND HYSTERESIS      *)
    (* =========================================================================================== *)
    (* Individual Setpoints and Active Deviation Registers *)
    rZoneSetpoints_Top                  : ARRAY[1..12] OF REAL; (* Top Setpoint Storage Array [deg C] *)
    rZoneSetpoints_Bot                  : ARRAY[1..12] OF REAL; (* Bottom Setpoint Storage Array [deg C] *)
    rZoneActual_Top                     : ARRAY[1..12] OF REAL; (* Filtered Top Actual Array [deg C] *)
    rZoneActual_Bot                     : ARRAY[1..12] OF REAL; (* Filtered Bottom Actual Array [deg C] *)

    (* ISA-18.2 Trip Threshold Offsets *)
    c_rAlarm_HH_Offset_degC             : REAL := 10.0;         (* High-High Trip Deviation above Setpoint [deg C] *)
    c_rAlarm_H_Offset_degC              : REAL := 4.5;          (* High Warning Trip Deviation above Setpoint [deg C] *)
    c_rAlarm_L_Offset_degC              : REAL := 4.5;          (* Low Warning Trip Deviation below Setpoint [deg C] *)
    c_rAlarm_LL_Offset_degC             : REAL := 12.0;         (* Low-Low Trip Deviation below Setpoint [deg C] *)
    c_rAlarmHysteresis_degC             : REAL := 1.50;         (* Deadband Reset Differential for Temp [deg C] *)

    (* Atmosphere Trip Thresholds *)
    c_rO2_Alarm_HH_ppm                  : REAL := 150.0;        (* Critical Oxygen Intrusion Trip Limit [ppm] *)
    c_rO2_Alarm_H_ppm                   : REAL := 55.0;         (* Oxygen High Warning Limit [ppm] *)
    c_rO2_AlarmHysteresis_ppm           : REAL := 5.00;         (* Deadband Reset Differential for Oxygen [ppm] *)

    (* Thermal Alarm State Latches (Arrays 1..12) *)
    bAlarm_HH_Top                       : ARRAY[1..12] OF BOOL; (* High-High Top Alarm Flags *)
    bAlarm_H_Top                        : ARRAY[1..12] OF BOOL; (* High Top Warning Flags *)
    bAlarm_L_Top                        : ARRAY[1..12] OF BOOL; (* Low Top Warning Flags *)
    bAlarm_LL_Top                       : ARRAY[1..12] OF BOOL; (* Low-Low Top Alarm Flags *)
    bAlarm_HH_Bot                       : ARRAY[1..12] OF BOOL; (* High-High Bottom Alarm Flags *)
    bAlarm_H_Bot                        : ARRAY[1..12] OF BOOL; (* High Bottom Warning Flags *)
    bAlarm_L_Bot                        : ARRAY[1..12] OF BOOL; (* Low Bottom Warning Flags *)
    bAlarm_LL_Bot                       : ARRAY[1..12] OF BOOL; (* Low-Low Bottom Alarm Flags *)

    (* Atmosphere Alarm State Latches *)
    bAlarm_O2_HH                        : BOOL := FALSE;        (* Oxygen High-High Critical Latch *)
    bAlarm_O2_H                         : BOOL := FALSE;        (* Oxygen High Warning Latch *)
    bAlarm_N2_PressureLow               : BOOL := FALSE;        (* Nitrogen Header Supply Pressure Low Latch *)
    bAlarm_TunnelDeltaPLow              : BOOL := FALSE;        (* Tunnel Aerodynamic Pressure Negative Latch *)
    bAlarm_ExhaustDraftFault            : BOOL := FALSE;        (* Exhaust Extraction Pressure Loss Latch *)
    bAlarm_WaterCoolingFault            : BOOL := FALSE;        (* Cooling Water Inadequate Flow Latch *)

    (* Conveyor & Mechanical Latches *)
    bAlarm_ConveyorSpeedDeviation       : BOOL := FALSE;        (* Conveyor Speed vs Setpoint Error Latch *)
    bAlarm_ChainTensionAbnormal         : BOOL := FALSE;        (* Edge Pin Chain Tension Out-of-Spec Latch *)
    bAlarm_BoardJamDetected             : BOOL := FALSE;        (* Ingress/Egress SMEMA Board Transit Timeout Jam *)
    rBoardTransitTimer_s                : REAL := 0.0;          (* Tunnel Ingress-to-Egress Maximum Transit Watchdog [s] *)
    c_rMaxTransitAllowed_s              : REAL := 420.0;        (* Calculated Maximum Transit Time at Speed [s] *)

    (* =========================================================================================== *)
    (* 7.0 12-STAGE PACKML PRODUCTION FINITE STATE MACHINE INTERNAL CONTROL VARIABLES              *)
    (* =========================================================================================== *)
    iStateCurrent                       : INT  := 10;           (* Internal Active FSM State Storage *)
    rStateTimer_s                       : REAL := 0.0;          (* Elapsed Time in Current Active State [s] *)
    rStabilizationTimer_s               : REAL := 0.0;          (* Continuous Steady-State Soak Timer [s] *)
    bAllZonesWithinWindow               : BOOL := FALSE;        (* All 12 Zones within +/- 0.75 deg C of Target *)
    rPurgeDurationTimer_s               : REAL := 0.0;          (* Elapsed Active High-Volume Purge Timer [s] *)
    c_rMinPurgeTime_s                   : REAL := 180.0;        (* Mandatory High-Flow Inerting Flush Duration [s] *)
    bBoardPresentInTunnel               : BOOL := FALSE;        (* Active PCB Under Transport in Chamber *)
    iBoardsProcessedTotal               : DINT := 0;            (* Cumulative Processed Circuit Board Counter *)

    (* =========================================================================================== *)
    (* 8.0 PID REGULATOR INTERNAL BUFFERS FOR 12 TOP & 12 BOTTOM CONVECTION HEATERS                *)
    (* =========================================================================================== *)
    rPID_Integral_Top                   : ARRAY[1..12] OF REAL; (* Anti-Windup Error Integrator Top [deg C*s] *)
    rPID_PrevError_Top                  : ARRAY[1..12] OF REAL; (* Previous Error for Top Derivative [deg C] *)
    rPID_Integral_Bot                   : ARRAY[1..12] OF REAL; (* Anti-Windup Error Integrator Bot [deg C*s] *)
    rPID_PrevError_Bot                  : ARRAY[1..12] OF REAL; (* Previous Error for Bot Derivative [deg C] *)

    (* Controller Tuning Constants *)
    c_rKp_Heater                        : REAL := 3.25;         (* Proportional Gain [Duty % / deg C] *)
    c_rKi_Heater                        : REAL := 0.045;        (* Integral Gain [Duty % / (deg C * s)] *)
    c_rKd_Heater                        : REAL := 12.80;        (* Derivative Gain [Duty % * s / deg C] *)
    c_rIntegralLimit                    : REAL := 65.0;         (* Anti-Reset Windup Clamping Limit [%] *)

    (* General Iteration Indices *)
    idx_i                               : INT;                  (* Generic Loop Index i *)
    idx_j                               : INT;                  (* Generic Loop Index j *)
    idx_k                               : INT;                  (* Generic Loop Index k *)
    idx_z                               : INT;                  (* Zone Iteration Index 1..12 *)
    rTempDiff_AB                        : REAL;                 (* Temporary Difference A-B *)
    rTempDiff_BC                        : REAL;                 (* Temporary Difference B-C *)
    rTempDiff_CA                        : REAL;                 (* Temporary Difference C-A *)
    rCalculatedDuty                     : REAL;                 (* Temporary Duty Calculation Variable *)
    rErrorVal                           : REAL;                 (* Temporary Error Evaluation Variable *)
    rDerivVal                           : REAL;                 (* Temporary Derivative Evaluation Variable *)
END_VAR"""
    parts.append(var_internal)

    # 5. Logic Phase 1: 2oo3 TMR Voting
    phase1 = """
(* ==================================================================================================== *)
(* PHASE 1: 2oo3 TRIPLE MODULAR REDUNDANCY (TMR) VOTING & SENSOR HEALTH DEGRADATION                     *)
(* ==================================================================================================== *)

(* --- 1.1 Zone 09 Top Thermocouple Triplet 2oo3 Voting --- *)
rTempDiff_AB := ABS(TT_ZONE09_TOP_ChA - TT_ZONE09_TOP_ChB);
rTempDiff_BC := ABS(TT_ZONE09_TOP_ChB - TT_ZONE09_TOP_ChC);
rTempDiff_CA := ABS(TT_ZONE09_TOP_ChC - TT_ZONE09_TOP_ChA);

IF rTempDiff_AB > c_rTempDiscrepancyLimit_degC THEN
    rZ09_Top_Timer_AB := rZ09_Top_Timer_AB + rScanTime_s;
ELSE
    rZ09_Top_Timer_AB := 0.0;
END_IF;

IF rTempDiff_BC > c_rTempDiscrepancyLimit_degC THEN
    rZ09_Top_Timer_BC := rZ09_Top_Timer_BC + rScanTime_s;
ELSE
    rZ09_Top_Timer_BC := 0.0;
END_IF;

IF rTempDiff_CA > c_rTempDiscrepancyLimit_degC THEN
    rZ09_Top_Timer_CA := rZ09_Top_Timer_CA + rScanTime_s;
ELSE
    rZ09_Top_Timer_CA := 0.0;
END_IF;

bZ09_Top_ChA_Fault := (rZ09_Top_Timer_AB > c_rTMR_DebounceFilter_s) AND (rZ09_Top_Timer_CA > c_rTMR_DebounceFilter_s);
bZ09_Top_ChB_Fault := (rZ09_Top_Timer_AB > c_rTMR_DebounceFilter_s) AND (rZ09_Top_Timer_BC > c_rTMR_DebounceFilter_s);
bZ09_Top_ChC_Fault := (rZ09_Top_Timer_BC > c_rTMR_DebounceFilter_s) AND (rZ09_Top_Timer_CA > c_rTMR_DebounceFilter_s);

IF (NOT bZ09_Top_ChA_Fault) AND (NOT bZ09_Top_ChB_Fault) AND (NOT bZ09_Top_ChC_Fault) THEN
    bZ09_Top_Healthy := TRUE;
    (* Standard 2oo3 Median Voting *)
    IF ((TT_ZONE09_TOP_ChA >= TT_ZONE09_TOP_ChB) AND (TT_ZONE09_TOP_ChA <= TT_ZONE09_TOP_ChC)) OR
       ((TT_ZONE09_TOP_ChA >= TT_ZONE09_TOP_ChC) AND (TT_ZONE09_TOP_ChA <= TT_ZONE09_TOP_ChB)) THEN
        rZ09_Top_Voted_degC := TT_ZONE09_TOP_ChA;
    ELSIF ((TT_ZONE09_TOP_ChB >= TT_ZONE09_TOP_ChA) AND (TT_ZONE09_TOP_ChB <= TT_ZONE09_TOP_ChC)) OR
          ((TT_ZONE09_TOP_ChB >= TT_ZONE09_TOP_ChC) AND (TT_ZONE09_TOP_ChB <= TT_ZONE09_TOP_ChA)) THEN
        rZ09_Top_Voted_degC := TT_ZONE09_TOP_ChB;
    ELSE
        rZ09_Top_Voted_degC := TT_ZONE09_TOP_ChC;
    END_IF;
ELSIF bZ09_Top_ChA_Fault AND (NOT bZ09_Top_ChB_Fault) AND (NOT bZ09_Top_ChC_Fault) THEN
    bZ09_Top_Healthy := FALSE;
    rZ09_Top_Voted_degC := (TT_ZONE09_TOP_ChB + TT_ZONE09_TOP_ChC) * 0.5; (* Degraded 2oo2 Average *)
ELSIF bZ09_Top_ChB_Fault AND (NOT bZ09_Top_ChA_Fault) AND (NOT bZ09_Top_ChC_Fault) THEN
    bZ09_Top_Healthy := FALSE;
    rZ09_Top_Voted_degC := (TT_ZONE09_TOP_ChA + TT_ZONE09_TOP_ChC) * 0.5;
ELSIF bZ09_Top_ChC_Fault AND (NOT bZ09_Top_ChA_Fault) AND (NOT bZ09_Top_ChB_Fault) THEN
    bZ09_Top_Healthy := FALSE;
    rZ09_Top_Voted_degC := (TT_ZONE09_TOP_ChA + TT_ZONE09_TOP_ChB) * 0.5;
ELSE
    bZ09_Top_Healthy := FALSE;
    (* Catastrophic 2-channel failure: Fallback to last healthy or un-faulted channel *)
    IF NOT bZ09_Top_ChA_Fault THEN
        rZ09_Top_Voted_degC := TT_ZONE09_TOP_ChA;
    ELSIF NOT bZ09_Top_ChB_Fault THEN
        rZ09_Top_Voted_degC := TT_ZONE09_TOP_ChB;
    ELSE
        rZ09_Top_Voted_degC := TT_ZONE09_TOP_ChC;
    END_IF;
END_IF;

(* --- 1.2 Zone 09 Bottom Thermocouple Triplet 2oo3 Voting --- *)
rTempDiff_AB := ABS(TT_ZONE09_BOT_ChA - TT_ZONE09_BOT_ChB);
rTempDiff_BC := ABS(TT_ZONE09_BOT_ChB - TT_ZONE09_BOT_ChC);
rTempDiff_CA := ABS(TT_ZONE09_BOT_ChC - TT_ZONE09_BOT_ChA);

IF rTempDiff_AB > c_rTempDiscrepancyLimit_degC THEN
    rZ09_Bot_Timer_AB := rZ09_Bot_Timer_AB + rScanTime_s;
ELSE
    rZ09_Bot_Timer_AB := 0.0;
END_IF;

IF rTempDiff_BC > c_rTempDiscrepancyLimit_degC THEN
    rZ09_Bot_Timer_BC := rZ09_Bot_Timer_BC + rScanTime_s;
ELSE
    rZ09_Bot_Timer_BC := 0.0;
END_IF;

IF rTempDiff_CA > c_rTempDiscrepancyLimit_degC THEN
    rZ09_Bot_Timer_CA := rZ09_Bot_Timer_CA + rScanTime_s;
ELSE
    rZ09_Bot_Timer_CA := 0.0;
END_IF;

bZ09_Bot_ChA_Fault := (rZ09_Bot_Timer_AB > c_rTMR_DebounceFilter_s) AND (rZ09_Bot_Timer_CA > c_rTMR_DebounceFilter_s);
bZ09_Bot_ChB_Fault := (rZ09_Bot_Timer_AB > c_rTMR_DebounceFilter_s) AND (rZ09_Bot_Timer_BC > c_rTMR_DebounceFilter_s);
bZ09_Bot_ChC_Fault := (rZ09_Bot_Timer_BC > c_rTMR_DebounceFilter_s) AND (rZ09_Bot_Timer_CA > c_rTMR_DebounceFilter_s);

IF (NOT bZ09_Bot_ChA_Fault) AND (NOT bZ09_Bot_ChB_Fault) AND (NOT bZ09_Bot_ChC_Fault) THEN
    bZ09_Bot_Healthy := TRUE;
    IF ((TT_ZONE09_BOT_ChA >= TT_ZONE09_BOT_ChB) AND (TT_ZONE09_BOT_ChA <= TT_ZONE09_BOT_ChC)) OR
       ((TT_ZONE09_BOT_ChA >= TT_ZONE09_BOT_ChC) AND (TT_ZONE09_BOT_ChA <= TT_ZONE09_BOT_ChB)) THEN
        rZ09_Bot_Voted_degC := TT_ZONE09_BOT_ChA;
    ELSIF ((TT_ZONE09_BOT_ChB >= TT_ZONE09_BOT_ChA) AND (TT_ZONE09_BOT_ChB <= TT_ZONE09_BOT_ChC)) OR
          ((TT_ZONE09_BOT_ChB >= TT_ZONE09_BOT_ChC) AND (TT_ZONE09_BOT_ChB <= TT_ZONE09_BOT_ChA)) THEN
        rZ09_Bot_Voted_degC := TT_ZONE09_BOT_ChB;
    ELSE
        rZ09_Bot_Voted_degC := TT_ZONE09_BOT_ChC;
    END_IF;
ELSIF bZ09_Bot_ChA_Fault AND (NOT bZ09_Bot_ChB_Fault) AND (NOT bZ09_Bot_ChC_Fault) THEN
    bZ09_Bot_Healthy := FALSE;
    rZ09_Bot_Voted_degC := (TT_ZONE09_BOT_ChB + TT_ZONE09_BOT_ChC) * 0.5;
ELSIF bZ09_Bot_ChB_Fault AND (NOT bZ09_Bot_ChA_Fault) AND (NOT bZ09_Bot_ChC_Fault) THEN
    bZ09_Bot_Healthy := FALSE;
    rZ09_Bot_Voted_degC := (TT_ZONE09_BOT_ChA + TT_ZONE09_BOT_ChC) * 0.5;
ELSIF bZ09_Bot_ChC_Fault AND (NOT bZ09_Bot_ChA_Fault) AND (NOT bZ09_Bot_ChB_Fault) THEN
    bZ09_Bot_Healthy := FALSE;
    rZ09_Bot_Voted_degC := (TT_ZONE09_BOT_ChA + TT_ZONE09_BOT_ChB) * 0.5;
ELSE
    bZ09_Bot_Healthy := FALSE;
    IF NOT bZ09_Bot_ChA_Fault THEN
        rZ09_Bot_Voted_degC := TT_ZONE09_BOT_ChA;
    ELSIF NOT bZ09_Bot_ChB_Fault THEN
        rZ09_Bot_Voted_degC := TT_ZONE09_BOT_ChB;
    ELSE
        rZ09_Bot_Voted_degC := TT_ZONE09_BOT_ChC;
    END_IF;
END_IF;

(* --- 1.3 Zone 08 Top Thermocouple Triplet 2oo3 Voting --- *)
rTempDiff_AB := ABS(TT_ZONE08_TOP_ChA - TT_ZONE08_TOP_ChB);
rTempDiff_BC := ABS(TT_ZONE08_TOP_ChB - TT_ZONE08_TOP_ChC);
rTempDiff_CA := ABS(TT_ZONE08_TOP_ChC - TT_ZONE08_TOP_ChA);

IF rTempDiff_AB > c_rTempDiscrepancyLimit_degC THEN
    rZ08_Top_Timer_AB := rZ08_Top_Timer_AB + rScanTime_s;
ELSE
    rZ08_Top_Timer_AB := 0.0;
END_IF;

IF rTempDiff_BC > c_rTempDiscrepancyLimit_degC THEN
    rZ08_Top_Timer_BC := rZ08_Top_Timer_BC + rScanTime_s;
ELSE
    rZ08_Top_Timer_BC := 0.0;
END_IF;

IF rTempDiff_CA > c_rTempDiscrepancyLimit_degC THEN
    rZ08_Top_Timer_CA := rZ08_Top_Timer_CA + rScanTime_s;
ELSE
    rZ08_Top_Timer_CA := 0.0;
END_IF;

bZ08_Top_ChA_Fault := (rZ08_Top_Timer_AB > c_rTMR_DebounceFilter_s) AND (rZ08_Top_Timer_CA > c_rTMR_DebounceFilter_s);
bZ08_Top_ChB_Fault := (rZ08_Top_Timer_AB > c_rTMR_DebounceFilter_s) AND (rZ08_Top_Timer_BC > c_rTMR_DebounceFilter_s);
bZ08_Top_ChC_Fault := (rZ08_Top_Timer_BC > c_rTMR_DebounceFilter_s) AND (rZ08_Top_Timer_CA > c_rTMR_DebounceFilter_s);

IF (NOT bZ08_Top_ChA_Fault) AND (NOT bZ08_Top_ChB_Fault) AND (NOT bZ08_Top_ChC_Fault) THEN
    bZ08_Top_Healthy := TRUE;
    IF ((TT_ZONE08_TOP_ChA >= TT_ZONE08_TOP_ChB) AND (TT_ZONE08_TOP_ChA <= TT_ZONE08_TOP_ChC)) OR
       ((TT_ZONE08_TOP_ChA >= TT_ZONE08_TOP_ChC) AND (TT_ZONE08_TOP_ChA <= TT_ZONE08_TOP_ChB)) THEN
        rZ08_Top_Voted_degC := TT_ZONE08_TOP_ChA;
    ELSIF ((TT_ZONE08_TOP_ChB >= TT_ZONE08_TOP_ChA) AND (TT_ZONE08_TOP_ChB <= TT_ZONE08_TOP_ChC)) OR
          ((TT_ZONE08_TOP_ChB >= TT_ZONE08_TOP_ChC) AND (TT_ZONE08_TOP_ChB <= TT_ZONE08_TOP_ChA)) THEN
        rZ08_Top_Voted_degC := TT_ZONE08_TOP_ChB;
    ELSE
        rZ08_Top_Voted_degC := TT_ZONE08_TOP_ChC;
    END_IF;
ELSIF bZ08_Top_ChA_Fault AND (NOT bZ08_Top_ChB_Fault) AND (NOT bZ08_Top_ChC_Fault) THEN
    bZ08_Top_Healthy := FALSE;
    rZ08_Top_Voted_degC := (TT_ZONE08_TOP_ChB + TT_ZONE08_TOP_ChC) * 0.5;
ELSIF bZ08_Top_ChB_Fault AND (NOT bZ08_Top_ChA_Fault) AND (NOT bZ08_Top_ChC_Fault) THEN
    bZ08_Top_Healthy := FALSE;
    rZ08_Top_Voted_degC := (TT_ZONE08_TOP_ChA + TT_ZONE08_TOP_ChC) * 0.5;
ELSIF bZ08_Top_ChC_Fault AND (NOT bZ08_Top_ChA_Fault) AND (NOT bZ08_Top_ChB_Fault) THEN
    bZ08_Top_Healthy := FALSE;
    rZ08_Top_Voted_degC := (TT_ZONE08_TOP_ChA + TT_ZONE08_TOP_ChB) * 0.5;
ELSE
    bZ08_Top_Healthy := FALSE;
    IF NOT bZ08_Top_ChA_Fault THEN
        rZ08_Top_Voted_degC := TT_ZONE08_TOP_ChA;
    ELSIF NOT bZ08_Top_ChB_Fault THEN
        rZ08_Top_Voted_degC := TT_ZONE08_TOP_ChB;
    ELSE
        rZ08_Top_Voted_degC := TT_ZONE08_TOP_ChC;
    END_IF;
END_IF;

(* --- 1.4 Zone 05 Top Thermocouple Triplet 2oo3 Voting --- *)
rTempDiff_AB := ABS(TT_ZONE05_TOP_ChA - TT_ZONE05_TOP_ChB);
rTempDiff_BC := ABS(TT_ZONE05_TOP_ChB - TT_ZONE05_TOP_ChC);
rTempDiff_CA := ABS(TT_ZONE05_TOP_ChC - TT_ZONE05_TOP_ChA);

IF rTempDiff_AB > c_rTempDiscrepancyLimit_degC THEN
    rZ05_Top_Timer_AB := rZ05_Top_Timer_AB + rScanTime_s;
ELSE
    rZ05_Top_Timer_AB := 0.0;
END_IF;

IF rTempDiff_BC > c_rTempDiscrepancyLimit_degC THEN
    rZ05_Top_Timer_BC := rZ05_Top_Timer_BC + rScanTime_s;
ELSE
    rZ05_Top_Timer_BC := 0.0;
END_IF;

IF rTempDiff_CA > c_rTempDiscrepancyLimit_degC THEN
    rZ05_Top_Timer_CA := rZ05_Top_Timer_CA + rScanTime_s;
ELSE
    rZ05_Top_Timer_CA := 0.0;
END_IF;

bZ05_Top_ChA_Fault := (rZ05_Top_Timer_AB > c_rTMR_DebounceFilter_s) AND (rZ05_Top_Timer_CA > c_rTMR_DebounceFilter_s);
bZ05_Top_ChB_Fault := (rZ05_Top_Timer_AB > c_rTMR_DebounceFilter_s) AND (rZ05_Top_Timer_BC > c_rTMR_DebounceFilter_s);
bZ05_Top_ChC_Fault := (rZ05_Top_Timer_BC > c_rTMR_DebounceFilter_s) AND (rZ05_Top_Timer_CA > c_rTMR_DebounceFilter_s);

IF (NOT bZ05_Top_ChA_Fault) AND (NOT bZ05_Top_ChB_Fault) AND (NOT bZ05_Top_ChC_Fault) THEN
    bZ05_Top_Healthy := TRUE;
    IF ((TT_ZONE05_TOP_ChA >= TT_ZONE05_TOP_ChB) AND (TT_ZONE05_TOP_ChA <= TT_ZONE05_TOP_ChC)) OR
       ((TT_ZONE05_TOP_ChA >= TT_ZONE05_TOP_ChC) AND (TT_ZONE05_TOP_ChA <= TT_ZONE05_TOP_ChB)) THEN
        rZ05_Top_Voted_degC := TT_ZONE05_TOP_ChA;
    ELSIF ((TT_ZONE05_TOP_ChB >= TT_ZONE05_TOP_ChA) AND (TT_ZONE05_TOP_ChB <= TT_ZONE05_TOP_ChC)) OR
          ((TT_ZONE05_TOP_ChB >= TT_ZONE05_TOP_ChC) AND (TT_ZONE05_TOP_ChB <= TT_ZONE05_TOP_ChA)) THEN
        rZ05_Top_Voted_degC := TT_ZONE05_TOP_ChB;
    ELSE
        rZ05_Top_Voted_degC := TT_ZONE05_TOP_ChC;
    END_IF;
ELSIF bZ05_Top_ChA_Fault AND (NOT bZ05_Top_ChB_Fault) AND (NOT bZ05_Top_ChC_Fault) THEN
    bZ05_Top_Healthy := FALSE;
    rZ05_Top_Voted_degC := (TT_ZONE05_TOP_ChB + TT_ZONE05_TOP_ChC) * 0.5;
ELSIF bZ05_Top_ChB_Fault AND (NOT bZ05_Top_ChA_Fault) AND (NOT bZ05_Top_ChC_Fault) THEN
    bZ05_Top_Healthy := FALSE;
    rZ05_Top_Voted_degC := (TT_ZONE05_TOP_ChA + TT_ZONE05_TOP_ChC) * 0.5;
ELSIF bZ05_Top_ChC_Fault AND (NOT bZ05_Top_ChA_Fault) AND (NOT bZ05_Top_ChB_Fault) THEN
    bZ05_Top_Healthy := FALSE;
    rZ05_Top_Voted_degC := (TT_ZONE05_TOP_ChA + TT_ZONE05_TOP_ChB) * 0.5;
ELSE
    bZ05_Top_Healthy := FALSE;
    IF NOT bZ05_Top_ChA_Fault THEN
        rZ05_Top_Voted_degC := TT_ZONE05_TOP_ChA;
    ELSIF NOT bZ05_Top_ChB_Fault THEN
        rZ05_Top_Voted_degC := TT_ZONE05_TOP_ChB;
    ELSE
        rZ05_Top_Voted_degC := TT_ZONE05_TOP_ChC;
    END_IF;
END_IF;

(* --- 1.5 Residual Oxygen Concentration Triplet 2oo3 Voting --- *)
rTempDiff_AB := ABS(AT_OXYGEN_PPM_ChA - AT_OXYGEN_PPM_ChB);
rTempDiff_BC := ABS(AT_OXYGEN_PPM_ChB - AT_OXYGEN_PPM_ChC);
rTempDiff_CA := ABS(AT_OXYGEN_PPM_ChC - AT_OXYGEN_PPM_ChA);

IF rTempDiff_AB > c_rO2_DiscrepancyLimit_ppm THEN
    rO2_Timer_AB := rO2_Timer_AB + rScanTime_s;
ELSE
    rO2_Timer_AB := 0.0;
END_IF;

IF rTempDiff_BC > c_rO2_DiscrepancyLimit_ppm THEN
    rO2_Timer_BC := rO2_Timer_BC + rScanTime_s;
ELSE
    rO2_Timer_BC := 0.0;
END_IF;

IF rTempDiff_CA > c_rO2_DiscrepancyLimit_ppm THEN
    rO2_Timer_CA := rO2_Timer_CA + rScanTime_s;
ELSE
    rO2_Timer_CA := 0.0;
END_IF;

bO2_ChA_Fault := (rO2_Timer_AB > c_rTMR_DebounceFilter_s) AND (rO2_Timer_CA > c_rTMR_DebounceFilter_s);
bO2_ChB_Fault := (rO2_Timer_AB > c_rTMR_DebounceFilter_s) AND (rO2_Timer_BC > c_rTMR_DebounceFilter_s);
bO2_ChC_Fault := (rO2_Timer_BC > c_rTMR_DebounceFilter_s) AND (rO2_Timer_CA > c_rTMR_DebounceFilter_s);

IF (NOT bO2_ChA_Fault) AND (NOT bO2_ChB_Fault) AND (NOT bO2_ChC_Fault) THEN
    bO2_Sensors_Healthy := TRUE;
    IF ((AT_OXYGEN_PPM_ChA >= AT_OXYGEN_PPM_ChB) AND (AT_OXYGEN_PPM_ChA <= AT_OXYGEN_PPM_ChC)) OR
       ((AT_OXYGEN_PPM_ChA >= AT_OXYGEN_PPM_ChC) AND (AT_OXYGEN_PPM_ChA <= AT_OXYGEN_PPM_ChB)) THEN
        rO2_Voted_ppm := AT_OXYGEN_PPM_ChA;
    ELSIF ((AT_OXYGEN_PPM_ChB >= AT_OXYGEN_PPM_ChA) AND (AT_OXYGEN_PPM_ChB <= AT_OXYGEN_PPM_ChC)) OR
          ((AT_OXYGEN_PPM_ChB >= AT_OXYGEN_PPM_ChC) AND (AT_OXYGEN_PPM_ChB <= AT_OXYGEN_PPM_ChA)) THEN
        rO2_Voted_ppm := AT_OXYGEN_PPM_ChB;
    ELSE
        rO2_Voted_ppm := AT_OXYGEN_PPM_ChC;
    END_IF;
ELSIF bO2_ChA_Fault AND (NOT bO2_ChB_Fault) AND (NOT bO2_ChC_Fault) THEN
    bO2_Sensors_Healthy := FALSE;
    rO2_Voted_ppm := (AT_OXYGEN_PPM_ChB + AT_OXYGEN_PPM_ChC) * 0.5;
ELSIF bO2_ChB_Fault AND (NOT bO2_ChA_Fault) AND (NOT bO2_ChC_Fault) THEN
    bO2_Sensors_Healthy := FALSE;
    rO2_Voted_ppm := (AT_OXYGEN_PPM_ChA + AT_OXYGEN_PPM_ChC) * 0.5;
ELSIF bO2_ChC_Fault AND (NOT bO2_ChA_Fault) AND (NOT bO2_ChB_Fault) THEN
    bO2_Sensors_Healthy := FALSE;
    rO2_Voted_ppm := (AT_OXYGEN_PPM_ChA + AT_OXYGEN_PPM_ChB) * 0.5;
ELSE
    bO2_Sensors_Healthy := FALSE;
    IF NOT bO2_ChA_Fault THEN
        rO2_Voted_ppm := AT_OXYGEN_PPM_ChA;
    ELSIF NOT bO2_ChB_Fault THEN
        rO2_Voted_ppm := AT_OXYGEN_PPM_ChB;
    ELSE
        rO2_Voted_ppm := AT_OXYGEN_PPM_ChC;
    END_IF;
END_IF;

(* Update outputs *)
rVotedPeakTemp_degC  := rZ09_Top_Voted_degC;
rVotedOxygenConc_ppm := rO2_Voted_ppm;
"""
    parts.append(phase1)

    # 6. Logic Phase 2: State-Space 4x4 Cyber-Physical Dynamic Model
    phase2 = """
(* ==================================================================================================== *)
(* PHASE 2: FIRST-PRINCIPLES CYBER-PHYSICAL STATE-SPACE DYNAMICS (x[k+1] = A*x[k] + B*u[k])            *)
(* ==================================================================================================== *)

(*
   Model Structure:
   State x[1] = Top convective chamber air temperature [deg C]
   State x[2] = Bottom convective chamber air temperature [deg C]
   State x[3] = Multilayer FR4 circuit substrate body core temperature [deg C]
   State x[4] = Solder paste deposit & fine-pitch lead interconnect temperature [deg C]

   Inputs u[1] = Top heater thyristor duty cycle [%]
   Inputs u[2] = Bottom heater thyristor duty cycle [%]
   Inputs u[3] = Convection blower impeller velocity index [%]
   Inputs u[4] = Longitudinal conveyor board translation velocity [m/min]
*)

(* Continuous-to-discrete system matrix initialization for Zone 09 Peak Reflow *)
mat_A_reflow[1, 1] := 0.9825; mat_A_reflow[1, 2] := 0.0035; mat_A_reflow[1, 3] := 0.0125; mat_A_reflow[1, 4] := 0.0015;
mat_A_reflow[2, 1] := 0.0035; mat_A_reflow[2, 2] := 0.9825; mat_A_reflow[2, 3] := 0.0125; mat_A_reflow[2, 4] := 0.0015;
mat_A_reflow[3, 1] := 0.0160; mat_A_reflow[3, 2] := 0.0160; mat_A_reflow[3, 3] := 0.9480; mat_A_reflow[3, 4] := 0.0200;
mat_A_reflow[4, 1] := 0.0220; mat_A_reflow[4, 2] := 0.0180; mat_A_reflow[4, 3] := 0.0380; mat_A_reflow[4, 4] := 0.9220;

(* Input coupling matrix B_reflow *)
mat_B_reflow[1, 1] := 0.0450; mat_B_reflow[1, 2] := 0.0000; mat_B_reflow[1, 3] := 0.0085; mat_B_reflow[1, 4] := -0.0040;
mat_B_reflow[2, 1] := 0.0000; mat_B_reflow[2, 2] := 0.0450; mat_B_reflow[2, 3] := 0.0085; mat_B_reflow[2, 4] := -0.0040;
mat_B_reflow[3, 1] := 0.0012; mat_B_reflow[3, 2] := 0.0012; mat_B_reflow[3, 3] := 0.0145; mat_B_reflow[3, 4] := -0.0180;
mat_B_reflow[4, 1] := 0.0025; mat_B_reflow[4, 2] := 0.0020; mat_B_reflow[4, 3] := 0.0220; mat_B_reflow[4, 4] := -0.0240;

(* Output mapping matrix C_reflow *)
mat_C_reflow[1, 1] := 1.0; mat_C_reflow[1, 2] := 0.0; mat_C_reflow[1, 3] := 0.0; mat_C_reflow[1, 4] := 0.0;
mat_C_reflow[2, 1] := 0.0; mat_C_reflow[2, 2] := 1.0; mat_C_reflow[2, 3] := 0.0; mat_C_reflow[2, 4] := 0.0;
mat_C_reflow[3, 1] := 0.0; mat_C_reflow[3, 2] := 0.0; mat_C_reflow[3, 3] := 1.0; mat_C_reflow[3, 4] := 0.0;
mat_C_reflow[4, 1] := 0.0; mat_C_reflow[4, 2] := 0.0; mat_C_reflow[4, 3] := 0.0; mat_C_reflow[4, 4] := 1.0;

(* Feedthrough matrix D_reflow *)
mat_D_reflow[1, 1] := 0.0; mat_D_reflow[1, 2] := 0.0; mat_D_reflow[1, 3] := 0.0; mat_D_reflow[1, 4] := 0.0;
mat_D_reflow[2, 1] := 0.0; mat_D_reflow[2, 2] := 0.0; mat_D_reflow[2, 3] := 0.0; mat_D_reflow[2, 4] := 0.0;
mat_D_reflow[3, 1] := 0.0; mat_D_reflow[3, 2] := 0.0; mat_D_reflow[3, 3] := 0.0; mat_D_reflow[3, 4] := 0.0;
mat_D_reflow[4, 1] := 0.0; mat_D_reflow[4, 2] := 0.0; mat_D_reflow[4, 3] := 0.0; mat_D_reflow[4, 4] := 0.0;

(* Load current measured observer states *)
x_state_reflow[1] := rZ09_Top_Voted_degC;
x_state_reflow[2] := rZ09_Bot_Voted_degC;
x_state_reflow[3] := (rZ09_Top_Voted_degC + rZ09_Bot_Voted_degC) * 0.485;
x_state_reflow[4] := (rZ09_Top_Voted_degC * 0.62) + (rZ09_Bot_Voted_degC * 0.38);

(* Unrolled State-Space Matrix Multiplication: x_next = A * x + B * u *)
FOR idx_i := 1 TO 4 DO
    x_next_reflow[idx_i] := 0.0;
    FOR idx_j := 1 TO 4 DO
        x_next_reflow[idx_i] := x_next_reflow[idx_i] + (mat_A_reflow[idx_i, idx_j] * x_state_reflow[idx_j]);
    END_FOR;
    x_next_reflow[idx_i] := x_next_reflow[idx_i] + (mat_B_reflow[idx_i, 1] * rZoneHeaterDuty_Top09)
                                                + (mat_B_reflow[idx_i, 2] * rZoneHeaterDuty_Bot09)
                                                + (mat_B_reflow[idx_i, 3] * rBlowerFrequencyCmd_Z07_Z09_pct)
                                                + (mat_B_reflow[idx_i, 4] * rConveyorSpeedCmd_mpm);
END_FOR;
"""
    parts.append(phase2)

    # 7. Logic Phase 3: Receding-Horizon Model Predictive Control (MPC)
    phase3 = """
(* ==================================================================================================== *)
(* PHASE 3: RECEDING-HORIZON MPC OPTIMIZATION WITH PROJECTED GRADIENT DESCENT (PGD)                     *)
(* ==================================================================================================== *)

(* MPC Quadratic Weight Matrix Initializations *)
mat_Q_diag[1] := 8.5;   (* Top Air tracking penalty *)
mat_Q_diag[2] := 8.5;   (* Bottom Air tracking penalty *)
mat_Q_diag[3] := 15.0;  (* Board core delta-T penalty *)
mat_Q_diag[4] := 25.0;  (* Solder joint TAL trajectory penalty *)

mat_R_diag[1] := 0.12;  (* Top heater actuation effort penalty *)
mat_R_diag[2] := 0.12;  (* Bottom heater actuation effort penalty *)
mat_R_diag[3] := 0.05;  (* Blower speed effort penalty *)
mat_R_diag[4] := 2.50;  (* Conveyor velocity change penalty *)

mat_S_diag[1] := 0.35;  (* Top heater slew rate penalty *)
mat_S_diag[2] := 0.35;  (* Bottom heater slew rate penalty *)
mat_S_diag[3] := 0.10;  (* Blower slew rate penalty *)
mat_S_diag[4] := 5.00;  (* Conveyor slew rate penalty *)

mat_P_diag[1] := 18.0;  (* Terminal state cost top air *)
mat_P_diag[2] := 18.0;  (* Terminal state cost bottom air *)
mat_P_diag[3] := 32.0;  (* Terminal state cost board core *)
mat_P_diag[4] := 55.0;  (* Terminal state cost solder joint *)

(* Hard Saturation Bounds *)
u_min_bounds[1] := 0.0;   u_max_bounds[1] := 100.0;  du_max_limits[1] := 5.0;
u_min_bounds[2] := 0.0;   u_max_bounds[2] := 100.0;  du_max_limits[2] := 5.0;
u_min_bounds[3] := 20.0;  u_max_bounds[3] := 100.0;  du_max_limits[3] := 8.0;
u_min_bounds[4] := 0.40;  u_max_bounds[4] := 1.80;   du_max_limits[4] := 0.05;

(* Seed trajectory buffer with current state *)
FOR idx_i := 1 TO 4 DO
    x_pred_traj[1, idx_i] := x_state_reflow[idx_i];
END_FOR;

(* --- Step 3.1 Forward Simulation over Horizon Np = 5 --- *)
FOR idx_k := 1 TO 4 DO
    FOR idx_i := 1 TO 4 DO
        x_pred_traj[idx_k + 1, idx_i] := 0.0;
        FOR idx_j := 1 TO 4 DO
            x_pred_traj[idx_k + 1, idx_i] := x_pred_traj[idx_k + 1, idx_i] + (mat_A_reflow[idx_i, idx_j] * x_pred_traj[idx_k, idx_j]);
        END_FOR;
        FOR idx_j := 1 TO 4 DO
            x_pred_traj[idx_k + 1, idx_i] := x_pred_traj[idx_k + 1, idx_i] + (mat_B_reflow[idx_i, idx_j] * u_opt_traj[idx_k, idx_j]);
        END_FOR;
    END_FOR;
END_FOR;

(* --- Step 3.2 Backward Adjoint / Costate Recursion --- *)
FOR idx_i := 1 TO 4 DO
    p_adjoint_vec[5, idx_i] := mat_P_diag[idx_i] * (x_pred_traj[5, idx_i] - rRecipePeakTempTarget_degC);
END_FOR;

FOR idx_k := 4 TO 1 BY -1 DO
    FOR idx_i := 1 TO 4 DO
        p_adjoint_vec[idx_k, idx_i] := mat_Q_diag[idx_i] * (x_pred_traj[idx_k, idx_i] - rRecipePeakTempTarget_degC);
        FOR idx_j := 1 TO 4 DO
            p_adjoint_vec[idx_k, idx_i] := p_adjoint_vec[idx_k, idx_i] + (mat_A_reflow[idx_j, idx_i] * p_adjoint_vec[idx_k + 1, idx_j]);
        END_FOR;
    END_FOR;
END_FOR;

(* --- Step 3.3 Projected Gradient Descent & Slew Rate Saturation Projection --- *)
FOR idx_k := 1 TO 4 DO
    FOR idx_i := 1 TO 4 DO
        grad_cost[idx_k, idx_i] := mat_R_diag[idx_i] * u_opt_traj[idx_k, idx_i];
        FOR idx_j := 1 TO 4 DO
            grad_cost[idx_k, idx_i] := grad_cost[idx_k, idx_i] + (mat_B_reflow[idx_j, idx_i] * p_adjoint_vec[idx_k + 1, idx_j]);
        END_FOR;
        IF idx_k = 1 THEN
            grad_cost[idx_k, idx_i] := grad_cost[idx_k, idx_i] + mat_S_diag[idx_i] * (u_opt_traj[1, idx_i] - u_prev_scan[idx_i]);
        ELSE
            grad_cost[idx_k, idx_i] := grad_cost[idx_k, idx_i] + mat_S_diag[idx_i] * (u_opt_traj[idx_k, idx_i] - u_opt_traj[idx_k - 1, idx_i]);
        END_IF;

        (* Gradient step *)
        u_opt_traj[idx_k, idx_i] := u_opt_traj[idx_k, idx_i] - (rMPC_StepSize_alpha * grad_cost[idx_k, idx_i]);

        (* Slew rate limiter *)
        IF idx_k = 1 THEN
            IF (u_opt_traj[1, idx_i] - u_prev_scan[idx_i]) > du_max_limits[idx_i] THEN
                u_opt_traj[1, idx_i] := u_prev_scan[idx_i] + du_max_limits[idx_i];
            ELSIF (u_opt_traj[1, idx_i] - u_prev_scan[idx_i]) < -du_max_limits[idx_i] THEN
                u_opt_traj[1, idx_i] := u_prev_scan[idx_i] - du_max_limits[idx_i];
            END_IF;
        END_IF;

        (* Hard box saturation constraint projection *)
        IF u_opt_traj[idx_k, idx_i] < u_min_bounds[idx_i] THEN
            u_opt_traj[idx_k, idx_i] := u_min_bounds[idx_i];
        ELSIF u_opt_traj[idx_k, idx_i] > u_max_bounds[idx_i] THEN
            u_opt_traj[idx_k, idx_i] := u_max_bounds[idx_i];
        END_IF;
    END_FOR;
END_FOR;

(* Store applied action for next scan slew rate penalty *)
FOR idx_i := 1 TO 4 DO
    u_prev_scan[idx_i] := u_opt_traj[1, idx_i];
END_FOR;
"""
    parts.append(phase3)

    # 8. Logic Phase 4: Nitrogen Mass Balance & Aerodynamic Gas Curtain Control
    phase4 = """
(* ==================================================================================================== *)
(* PHASE 4: CLOSED-LOOP NITROGEN ATMOSPHERE & AERODYNAMIC GAS CURTAIN PRESSURE CONTROL                   *)
(* ==================================================================================================== *)

(* Calculate air ingress diffusion based on differential pressure *)
IF PT_TunnelDifferentialPressure_Pa < rRecipeTunnelDeltaP_Pa THEN
    rCurtainPressureError_Pa := rRecipeTunnelDeltaP_Pa - PT_TunnelDifferentialPressure_Pa;
    rCurtainPressureIntegrator := rCurtainPressureIntegrator + (rCurtainPressureError_Pa * rScanTime_s);
    (* Anti-windup clamping *)
    IF rCurtainPressureIntegrator > 50.0 THEN
        rCurtainPressureIntegrator := 50.0;
    ELSIF rCurtainPressureIntegrator < 0.0 THEN
        rCurtainPressureIntegrator := 0.0;
    END_IF;
    rOxygenDiffusionRate_ppmps := (rAmbientOxygenConcentration_ppm - rO2_Voted_ppm) * (rCurtainPressureError_Pa / 120.0);
ELSE
    rCurtainPressureError_Pa := 0.0;
    rOxygenDiffusionRate_ppmps := 0.05; (* Minimal baseline molecular diffusion *)
END_IF;

(* Closed-Loop Nitrogen Proportional Mass Flow Valve Modulation *)
IF rO2_Voted_ppm > rRecipeTargetOxygen_ppm THEN
    rNitrogenDilutionFactor := (rO2_Voted_ppm - rRecipeTargetOxygen_ppm) * 1.85;
    rNitrogenProportionalValve_pct := 35.0 + rNitrogenDilutionFactor + (rCurtainPressureError_Pa * 4.2) + (rCurtainPressureIntegrator * 0.15);
ELSE
    rNitrogenProportionalValve_pct := 22.0 + (rCurtainPressureError_Pa * 2.5); (* Economizer base flow *)
END_IF;

(* Hard clamping on N2 proportional valve *)
IF rNitrogenProportionalValve_pct > 100.0 THEN
    rNitrogenProportionalValve_pct := 100.0;
ELSIF rNitrogenProportionalValve_pct < 10.0 THEN
    rNitrogenProportionalValve_pct := 10.0;
END_IF;

(* Automatic Fast Purge Solenoid Triggering *)
IF (rO2_Voted_ppm > c_rO2_Alarm_HH_ppm) OR bManualPurgeCmd OR (iStateCurrent = 10 (* PURGE_INERTING *)) THEN
    bNitrogenFastPurgeSolenoidCmd := TRUE;
ELSE
    bNitrogenFastPurgeSolenoidCmd := FALSE;
END_IF;

(* Exhaust Draft Extraction Damper Regulation *)
rExhaustDraftError_Pa := (-18.0) - PT_ExhaustDraftPressure_Pa;
rExhaustDraftIntegrator := rExhaustDraftIntegrator + (rExhaustDraftError_Pa * rScanTime_s);
IF rExhaustDraftIntegrator > 40.0 THEN
    rExhaustDraftIntegrator := 40.0;
ELSIF rExhaustDraftIntegrator < -40.0 THEN
    rExhaustDraftIntegrator := -40.0;
END_IF;

rExhaustExtractionDamper_pct := 45.0 + (rExhaustDraftError_Pa * 1.8) + (rExhaustDraftIntegrator * 0.08);
IF rExhaustExtractionDamper_pct > 95.0 THEN
    rExhaustExtractionDamper_pct := 95.0;
ELSIF rExhaustExtractionDamper_pct < 15.0 THEN
    rExhaustExtractionDamper_pct := 15.0;
END_IF;
"""
    parts.append(phase4)

    # 9. Logic Phase 5: 12-Stage PackML Finite State Machine
    phase5 = """
(* ==================================================================================================== *)
(* PHASE 5: 12-STAGE DETERMINISTIC PACKML PRODUCTION FINITE STATE MACHINE                               *)
(* ==================================================================================================== *)

rStateTimer_s := rStateTimer_s + rScanTime_s;

CASE iStateCurrent OF
    10: (* STATE_01_PURGE_INERTING: Displace ambient oxygen with high-volume N2 flush *)
        bStationInCycle := FALSE;
        bPurgeSequenceActive := TRUE;
        bStabilizationComplete := FALSE;
        bSMEMA_OvenReadyForUpstreamBoard := FALSE;
        bSMEMA_BoardReadyForDownstream := FALSE;
        bConveyorDriveRunCmd := FALSE;
        rConveyorSpeedCmd_mpm := 0.0;
        rPurgeDurationTimer_s := rPurgeDurationTimer_s + rScanTime_s;

        (* Check transition condition: O2 below target and minimum purge time elapsed *)
        IF (rO2_Voted_ppm < rRecipeTargetOxygen_ppm) AND (rPurgeDurationTimer_s >= c_rMinPurgeTime_s) THEN
            bPurgeSequenceActive := FALSE;
            rPurgeDurationTimer_s := 0.0;
            rStateTimer_s := 0.0;
            iStateCurrent := 20; (* Proceed to STANDBY_IDLE *)
        END_IF;

    20: (* STATE_02_STANDBY_IDLE: Maintain thermal base at 100 deg C and economizer N2 *)
        bStationInCycle := FALSE;
        bPurgeSequenceActive := FALSE;
        bStabilizationComplete := FALSE;
        bSMEMA_OvenReadyForUpstreamBoard := FALSE;
        bSMEMA_BoardReadyForDownstream := FALSE;
        bConveyorDriveRunCmd := FALSE;
        rConveyorSpeedCmd_mpm := 0.0;

        IF bAutoCycleStart AND bSafetyCircuitOK AND (NOT bAlarm_O2_HH) THEN
            rStateTimer_s := 0.0;
            iStateCurrent := 30; (* Proceed to PREHEAT_RAMPING *)
        ELSIF bManualPurgeCmd THEN
            rStateTimer_s := 0.0;
            iStateCurrent := 10; (* Return to PURGE *)
        END_IF;

    30: (* STATE_03_PREHEAT_RAMPING: Ramp Zones 01 to 03 up to baseline profile at controlled slew *)
        bStationInCycle := TRUE;
        bSMEMA_OvenReadyForUpstreamBoard := FALSE;
        bSMEMA_BoardReadyForDownstream := FALSE;
        bConveyorDriveRunCmd := TRUE;
        rConveyorSpeedCmd_mpm := rRecipeConveyorSpeed_mpm * 0.5;

        (* Check if preheat zones reached recipe setpoints *)
        IF (TT_Zone01_Top >= (rZoneSetpoints_Top[1] - 3.0)) AND
           (TT_Zone02_Top >= (rZoneSetpoints_Top[2] - 3.0)) AND
           (TT_Zone03_Top >= (rZoneSetpoints_Top[3] - 3.0)) THEN
            rStateTimer_s := 0.0;
            iStateCurrent := 40; (* Proceed to SOAK_EQUILIBRATION *)
        END_IF;

    40: (* STATE_04_SOAK_EQUILIBRATION: Ramp Zones 04 to 06 and minimize delta-T *)
        bStationInCycle := TRUE;
        bSMEMA_OvenReadyForUpstreamBoard := FALSE;
        bSMEMA_BoardReadyForDownstream := FALSE;
        bConveyorDriveRunCmd := TRUE;
        rConveyorSpeedCmd_mpm := rRecipeConveyorSpeed_mpm * 0.75;

        IF (rZ05_Top_Voted_degC >= (rZoneSetpoints_Top[5] - 2.5)) AND
           (TT_Zone06_Top >= (rZoneSetpoints_Top[6] - 2.5)) THEN
            rStateTimer_s := 0.0;
            iStateCurrent := 50; (* Proceed to THERMAL_STABILIZATION *)
        END_IF;

    50: (* STATE_05_THERMAL_STABILIZATION: Verify all 12 zones stable within +/- 0.75 deg C *)
        bStationInCycle := TRUE;
        bSMEMA_OvenReadyForUpstreamBoard := FALSE;
        bSMEMA_BoardReadyForDownstream := FALSE;
        bConveyorDriveRunCmd := TRUE;
        rConveyorSpeedCmd_mpm := rRecipeConveyorSpeed_mpm;

        IF bAllZonesWithinWindow THEN
            rStabilizationTimer_s := rStabilizationTimer_s + rScanTime_s;
        ELSE
            rStabilizationTimer_s := 0.0;
        END_IF;

        IF rStabilizationTimer_s >= 60.0 THEN
            bStabilizationComplete := TRUE;
            rStateTimer_s := 0.0;
            iStateCurrent := 60; (* Proceed to CONVEYOR_PACING_SYNC *)
        END_IF;

    60: (* STATE_06_CONVEYOR_PACING_SYNC: Match target belt speed, lock rail width, assert SMEMA ready *)
        bStationInCycle := TRUE;
        bSMEMA_OvenReadyForUpstreamBoard := TRUE;
        bSMEMA_BoardReadyForDownstream := FALSE;
        bConveyorDriveRunCmd := TRUE;
        rConveyorSpeedCmd_mpm := rRecipeConveyorSpeed_mpm;

        IF bSMEMA_UpstreamBoardAvailable AND (bEntryBoardDetectPE_ChA OR bEntryBoardDetectPE_ChB) THEN
            rStateTimer_s := 0.0;
            bBoardPresentInTunnel := TRUE;
            iStateCurrent := 70; (* Proceed to BOARD_INGRESS_DETECTED *)
        END_IF;

    70: (* STATE_07_BOARD_INGRESS_DETECTED: Board entering tunnel, begin tracking transit *)
        bStationInCycle := TRUE;
        bSMEMA_OvenReadyForUpstreamBoard := FALSE; (* Lock out next board until spacing met *)
        bSMEMA_BoardReadyForDownstream := FALSE;
        bConveyorDriveRunCmd := TRUE;
        rConveyorSpeedCmd_mpm := rRecipeConveyorSpeed_mpm;
        rBoardTransitTimer_s := rBoardTransitTimer_s + rScanTime_s;

        IF rStateTimer_s >= 15.0 THEN
            rStateTimer_s := 0.0;
            iStateCurrent := 80; (* Proceed to ACTIVE_REFLOW_SPIKE *)
        END_IF;

    80: (* STATE_08_ACTIVE_REFLOW_SPIKE: Board traversing Zones 07 & 08 approaching liquidus *)
        bStationInCycle := TRUE;
        bConveyorDriveRunCmd := TRUE;
        rConveyorSpeedCmd_mpm := rRecipeConveyorSpeed_mpm;
        rBoardTransitTimer_s := rBoardTransitTimer_s + rScanTime_s;

        IF rZ08_Top_Voted_degC >= (rRecipeLiquidusTemp_degC - 5.0) THEN
            rStateTimer_s := 0.0;
            iStateCurrent := 90; (* Proceed to PEAK_TAL_INTEGRATION *)
        END_IF;

    90: (* STATE_09_PEAK_TAL_INTEGRATION: Solder liquidus exceeded, integrate TAL & regulate peak *)
        bStationInCycle := TRUE;
        bConveyorDriveRunCmd := TRUE;
        rConveyorSpeedCmd_mpm := rRecipeConveyorSpeed_mpm;
        rBoardTransitTimer_s := rBoardTransitTimer_s + rScanTime_s;

        (* Active peak dwell check *)
        IF (rZ09_Top_Voted_degC < rRecipeLiquidusTemp_degC) AND (rBoardTAL_Accumulator_s >= rRecipeMinTAL_s) THEN
            rStateTimer_s := 0.0;
            iStateCurrent := 100; (* Proceed to CONTROLLED_COOLING_IMC *)
        END_IF;

    100: (* STATE_10_CONTROLLED_COOLING_IMC: Solidification in Zones 10-12, regulate cooling gradient *)
        bStationInCycle := TRUE;
        bConveyorDriveRunCmd := TRUE;
        rConveyorSpeedCmd_mpm := rRecipeConveyorSpeed_mpm;
        rBoardTransitTimer_s := rBoardTransitTimer_s + rScanTime_s;

        IF (TT_Zone12_Top <= 130.0) OR bExitBoardDetectPE_ChA OR bExitBoardDetectPE_ChB THEN
            rStateTimer_s := 0.0;
            iStateCurrent := 110; (* Proceed to BOARD_EGRESS_COMPLETED *)
        END_IF;

    110: (* STATE_11_BOARD_EGRESS_COMPLETED: Board reaching exit, SMEMA downstream handshaking *)
        bStationInCycle := TRUE;
        bSMEMA_BoardReadyForDownstream := TRUE;
        bConveyorDriveRunCmd := TRUE;
        rConveyorSpeedCmd_mpm := rRecipeConveyorSpeed_mpm;
        rBoardTransitTimer_s := 0.0;

        IF bSMEMA_DownstreamMachineReady AND (NOT bExitBoardDetectPE_ChA) AND (NOT bExitBoardDetectPE_ChB) THEN
            bBoardPresentInTunnel := FALSE;
            iBoardsProcessedTotal := iBoardsProcessedTotal + 1;
            bSMEMA_BoardReadyForDownstream := FALSE;
            rStateTimer_s := 0.0;
            iStateCurrent := 60; (* Return to PACING_SYNC for next board *)
        END_IF;

    120: (* STATE_12_DYNAMIC_CLEAN_BAKEOUT: Pyrolytic flux burnoff maintenance mode *)
        bStationInCycle := FALSE;
        bSMEMA_OvenReadyForUpstreamBoard := FALSE;
        bSMEMA_BoardReadyForDownstream := FALSE;
        bConveyorDriveRunCmd := TRUE;
        rConveyorSpeedCmd_mpm := 0.40;

        IF (NOT bMaintenanceBakeoutCmd) OR (rStateTimer_s >= 7200.0) THEN
            rStateTimer_s := 0.0;
            iStateCurrent := 20; (* Return to STANDBY *)
        END_IF;

ELSE
    iStateCurrent := 20; (* Safe fallback state *)
END_CASE;

iActiveFSMState := iStateCurrent;
"""
    parts.append(phase5)

    # 10. Logic Phase 6: Metallurgy & Solder Joint TAL Observer
    phase6 = """
(* ==================================================================================================== *)
(* PHASE 6: SOLDER JOINT METALLURGY, TAL TRACKING & THERMAL SHOCK EVALUATION                            *)
(* ==================================================================================================== *)

(* Latch peak temperature observed *)
IF rZ09_Top_Voted_degC > rPeakTemperatureRecorded_degC THEN
    rPeakTemperatureRecorded_degC := rZ09_Top_Voted_degC;
END_IF;

(* Track Time Above Liquidus (TAL) *)
IF rZ09_Top_Voted_degC >= rRecipeLiquidusTemp_degC THEN
    bBoardAboveLiquidusActive := TRUE;
    rBoardTAL_Accumulator_s := rBoardTAL_Accumulator_s + rScanTime_s;

    (* Arrhenius Intermetallic Compound (IMC) growth rate: d(IMC)/dt = k0 * exp(-Q / (R*T)) *)
    rIMC_EffectiveGrowthRate_nmps := 125000.0 * EXP(-c_rArrheniusActivation_Q_JperMol / (c_rUniversalGasConstant_R * (rZ09_Top_Voted_degC + 273.15)));
    rCumulativeIMC_Thickness_nm := rCumulativeIMC_Thickness_nm + (rIMC_EffectiveGrowthRate_nmps * rScanTime_s);
ELSE
    bBoardAboveLiquidusActive := FALSE;
    IF NOT bBoardPresentInTunnel THEN
        rBoardTAL_Accumulator_s := 0.0;
        rPeakTemperatureRecorded_degC := 25.0;
        rCumulativeIMC_Thickness_nm := 0.0;
    END_IF;
END_IF;

rCurrentBoardTAL_s := rBoardTAL_Accumulator_s;
rEstimatedIMCGrowth_nm := rCumulativeIMC_Thickness_nm;

(* Sliding History Buffer for Quench Cooling Derivative *)
rCoolingTempHistory[iCoolingHistIndex] := TT_Zone10_Top;
iCoolingHistIndex := iCoolingHistIndex + 1;
IF iCoolingHistIndex > 10 THEN
    iCoolingHistIndex := 1;
END_IF;

(* Calculate Quench Slope (deg C/s) *)
rCoolingQuenchSlope_degCps := (TT_Zone10_Top - rCoolingTempHistory[iCoolingHistIndex]) / (10.0 * rScanTime_s);
rCalculatedCoolingGradient_degCps := rCoolingQuenchSlope_degCps;

(* Evaluate Maximum Cross-Board Delta-T *)
rMaxObservedCrossBoardDeltaT_degC := ABS(rZ09_Top_Voted_degC - rZ09_Bot_Voted_degC);
IF ABS(TT_Zone05_Top - TT_Zone05_Bot) > rMaxObservedCrossBoardDeltaT_degC THEN
    rMaxObservedCrossBoardDeltaT_degC := ABS(TT_Zone05_Top - TT_Zone05_Bot);
END_IF;

(* Quality Compliance Pass/Fail Verdict *)
bSolderQualityPassIPC := (rPeakTemperatureRecorded_degC >= 235.0) AND
                         (rPeakTemperatureRecorded_degC <= 248.0) AND
                         (rCurrentBoardTAL_s >= rRecipeMinTAL_s) AND
                         (rCurrentBoardTAL_s <= rRecipeMaxTAL_s) AND
                         (rMaxObservedCrossBoardDeltaT_degC <= rRecipeMaxBoardDeltaT_degC) AND
                         (rVotedOxygenConc_ppm <= rRecipeTargetOxygen_ppm);
"""
    parts.append(phase6)

    # 11. Logic Phase 7: ISA-18.2 Multi-Tier Alarms & 12-Zone Closed-Loop Heaters
    phase7_lines = ["""
(* ==================================================================================================== *)
(* PHASE 7: ISA-18.2 MULTI-TIER ALARMS (1.5 deg C / 5.0 ppm HYSTERESIS) & 12-ZONE HEATER LOOPS          *)
(* ==================================================================================================== *)

(* Map recipe setpoint arrays based on active recipe *)
rZoneSetpoints_Top[1]  := 140.0; rZoneSetpoints_Bot[1]  := 140.0;
rZoneSetpoints_Top[2]  := 155.0; rZoneSetpoints_Bot[2]  := 155.0;
rZoneSetpoints_Top[3]  := 165.0; rZoneSetpoints_Bot[3]  := 165.0;
rZoneSetpoints_Top[4]  := 175.0; rZoneSetpoints_Bot[4]  := 175.0;
rZoneSetpoints_Top[5]  := 180.0; rZoneSetpoints_Bot[5]  := 180.0;
rZoneSetpoints_Top[6]  := 185.0; rZoneSetpoints_Bot[6]  := 185.0;
rZoneSetpoints_Top[7]  := 205.0; rZoneSetpoints_Bot[7]  := 205.0;
rZoneSetpoints_Top[8]  := 225.0; rZoneSetpoints_Bot[8]  := 225.0;
rZoneSetpoints_Top[9]  := rRecipePeakTempTarget_degC; rZoneSetpoints_Bot[9] := rRecipePeakTempTarget_degC - 5.0;
rZoneSetpoints_Top[10] := 180.0; rZoneSetpoints_Bot[10] := 180.0;
rZoneSetpoints_Top[11] := 140.0; rZoneSetpoints_Bot[11] := 140.0;
rZoneSetpoints_Top[12] := 100.0; rZoneSetpoints_Bot[12] := 100.0;

(* Map feedback actuals array *)
rZoneActual_Top[1]  := TT_Zone01_Top; rZoneActual_Bot[1]  := TT_Zone01_Bot;
rZoneActual_Top[2]  := TT_Zone02_Top; rZoneActual_Bot[2]  := TT_Zone02_Bot;
rZoneActual_Top[3]  := TT_Zone03_Top; rZoneActual_Bot[3]  := TT_Zone03_Bot;
rZoneActual_Top[4]  := TT_Zone04_Top; rZoneActual_Bot[4]  := TT_Zone04_Bot;
rZoneActual_Top[5]  := rZ05_Top_Voted_degC; rZoneActual_Bot[5]  := TT_Zone05_Bot;
rZoneActual_Top[6]  := TT_Zone06_Top; rZoneActual_Bot[6]  := TT_Zone06_Bot;
rZoneActual_Top[7]  := TT_Zone07_Top; rZoneActual_Bot[7]  := TT_Zone07_Bot;
rZoneActual_Top[8]  := rZ08_Top_Voted_degC; rZoneActual_Bot[8]  := TT_Zone08_Bot;
rZoneActual_Top[9]  := rZ09_Top_Voted_degC; rZoneActual_Bot[9]  := rZ09_Bot_Voted_degC;
rZoneActual_Top[10] := TT_Zone10_Top; rZoneActual_Bot[10] := TT_Zone10_Bot;
rZoneActual_Top[11] := TT_Zone11_Top; rZoneActual_Bot[11] := TT_Zone11_Bot;
rZoneActual_Top[12] := TT_Zone12_Top; rZoneActual_Bot[12] := TT_Zone12_Bot;

bAllZonesWithinWindow := TRUE;
"""]

    # Explicit ISA-18.2 check and PID loop for all 12 zones!
    for z in range(1, 13):
        zone_str = f"""
(* --- Zone {z:02d} Top ISA-18.2 Alarms with 1.5 deg C Deadband Hysteresis --- *)
IF rZoneActual_Top[{z}] >= (rZoneSetpoints_Top[{z}] + c_rAlarm_HH_Offset_degC) THEN
    bAlarm_HH_Top[{z}] := TRUE;
ELSIF rZoneActual_Top[{z}] <= (rZoneSetpoints_Top[{z}] + c_rAlarm_HH_Offset_degC - c_rAlarmHysteresis_degC) THEN
    IF bAlarmReset THEN
        bAlarm_HH_Top[{z}] := FALSE;
    END_IF;
END_IF;

IF rZoneActual_Top[{z}] >= (rZoneSetpoints_Top[{z}] + c_rAlarm_H_Offset_degC) THEN
    bAlarm_H_Top[{z}] := TRUE;
ELSIF rZoneActual_Top[{z}] <= (rZoneSetpoints_Top[{z}] + c_rAlarm_H_Offset_degC - c_rAlarmHysteresis_degC) THEN
    bAlarm_H_Top[{z}] := FALSE;
END_IF;

IF rZoneActual_Top[{z}] <= (rZoneSetpoints_Top[{z}] - c_rAlarm_LL_Offset_degC) THEN
    bAlarm_LL_Top[{z}] := TRUE;
ELSIF rZoneActual_Top[{z}] >= (rZoneSetpoints_Top[{z}] - c_rAlarm_LL_Offset_degC + c_rAlarmHysteresis_degC) THEN
    IF bAlarmReset THEN
        bAlarm_LL_Top[{z}] := FALSE;
    END_IF;
END_IF;

IF rZoneActual_Top[{z}] <= (rZoneSetpoints_Top[{z}] - c_rAlarm_L_Offset_degC) THEN
    bAlarm_L_Top[{z}] := TRUE;
ELSIF rZoneActual_Top[{z}] >= (rZoneSetpoints_Top[{z}] - c_rAlarm_L_Offset_degC + c_rAlarmHysteresis_degC) THEN
    bAlarm_L_Top[{z}] := FALSE;
END_IF;

(* --- Zone {z:02d} Bottom ISA-18.2 Alarms with 1.5 deg C Deadband Hysteresis --- *)
IF rZoneActual_Bot[{z}] >= (rZoneSetpoints_Bot[{z}] + c_rAlarm_HH_Offset_degC) THEN
    bAlarm_HH_Bot[{z}] := TRUE;
ELSIF rZoneActual_Bot[{z}] <= (rZoneSetpoints_Bot[{z}] + c_rAlarm_HH_Offset_degC - c_rAlarmHysteresis_degC) THEN
    IF bAlarmReset THEN
        bAlarm_HH_Bot[{z}] := FALSE;
    END_IF;
END_IF;

IF rZoneActual_Bot[{z}] >= (rZoneSetpoints_Bot[{z}] + c_rAlarm_H_Offset_degC) THEN
    bAlarm_H_Bot[{z}] := TRUE;
ELSIF rZoneActual_Bot[{z}] <= (rZoneSetpoints_Bot[{z}] + c_rAlarm_H_Offset_degC - c_rAlarmHysteresis_degC) THEN
    bAlarm_H_Bot[{z}] := FALSE;
END_IF;

IF rZoneActual_Bot[{z}] <= (rZoneSetpoints_Bot[{z}] - c_rAlarm_LL_Offset_degC) THEN
    bAlarm_LL_Bot[{z}] := TRUE;
ELSIF rZoneActual_Bot[{z}] >= (rZoneSetpoints_Bot[{z}] - c_rAlarm_LL_Offset_degC + c_rAlarmHysteresis_degC) THEN
    IF bAlarmReset THEN
        bAlarm_LL_Bot[{z}] := FALSE;
    END_IF;
END_IF;

IF rZoneActual_Bot[{z}] <= (rZoneSetpoints_Bot[{z}] - c_rAlarm_L_Offset_degC) THEN
    bAlarm_L_Bot[{z}] := TRUE;
ELSIF rZoneActual_Bot[{z}] >= (rZoneSetpoints_Bot[{z}] - c_rAlarm_L_Offset_degC + c_rAlarmHysteresis_degC) THEN
    bAlarm_L_Bot[{z}] := FALSE;
END_IF;

(* Verification of steady-state window for stabilization *)
IF (ABS(rZoneActual_Top[{z}] - rZoneSetpoints_Top[{z}]) > 0.75) OR
   (ABS(rZoneActual_Bot[{z}] - rZoneSetpoints_Bot[{z}]) > 0.75) THEN
    bAllZonesWithinWindow := FALSE;
END_IF;

(* --- Zone {z:02d} Closed-Loop PID Heater Regulators --- *)
rErrorVal := rZoneSetpoints_Top[{z}] - rZoneActual_Top[{z}];
rPID_Integral_Top[{z}] := rPID_Integral_Top[{z}] + (rErrorVal * rScanTime_s);
IF rPID_Integral_Top[{z}] > c_rIntegralLimit THEN
    rPID_Integral_Top[{z}] := c_rIntegralLimit;
ELSIF rPID_Integral_Top[{z}] < -c_rIntegralLimit THEN
    rPID_Integral_Top[{z}] := -c_rIntegralLimit;
END_IF;
rDerivVal := (rErrorVal - rPID_PrevError_Top[{z}]) / rScanTime_s;
rPID_PrevError_Top[{z}] := rErrorVal;
rCalculatedDuty := (c_rKp_Heater * rErrorVal) + (c_rKi_Heater * rPID_Integral_Top[{z}]) + (c_rKd_Heater * rDerivVal);
IF rCalculatedDuty > 100.0 THEN
    rCalculatedDuty := 100.0;
ELSIF rCalculatedDuty < 0.0 THEN
    rCalculatedDuty := 0.0;
END_IF;
rZoneHeaterDuty_Top{z:02d} := rCalculatedDuty;

rErrorVal := rZoneSetpoints_Bot[{z}] - rZoneActual_Bot[{z}];
rPID_Integral_Bot[{z}] := rPID_Integral_Bot[{z}] + (rErrorVal * rScanTime_s);
IF rPID_Integral_Bot[{z}] > c_rIntegralLimit THEN
    rPID_Integral_Bot[{z}] := c_rIntegralLimit;
ELSIF rPID_Integral_Bot[{z}] < -c_rIntegralLimit THEN
    rPID_Integral_Bot[{z}] := -c_rIntegralLimit;
END_IF;
rDerivVal := (rErrorVal - rPID_PrevError_Bot[{z}]) / rScanTime_s;
rPID_PrevError_Bot[{z}] := rErrorVal;
rCalculatedDuty := (c_rKp_Heater * rErrorVal) + (c_rKi_Heater * rPID_Integral_Bot[{z}]) + (c_rKd_Heater * rDerivVal);
IF rCalculatedDuty > 100.0 THEN
    rCalculatedDuty := 100.0;
ELSIF rCalculatedDuty < 0.0 THEN
    rCalculatedDuty := 0.0;
END_IF;
rZoneHeaterDuty_Bot{z:02d} := rCalculatedDuty;
"""
        phase7_lines.append(zone_str)

    phase7_lines.append("""
(* Atmosphere Alarms with 5.0 ppm Hysteresis *)
IF rO2_Voted_ppm >= c_rO2_Alarm_HH_ppm THEN
    bAlarm_O2_HH := TRUE;
ELSIF rO2_Voted_ppm <= (c_rO2_Alarm_HH_ppm - c_rO2_AlarmHysteresis_ppm) THEN
    IF bAlarmReset THEN
        bAlarm_O2_HH := FALSE;
    END_IF;
END_IF;

IF rO2_Voted_ppm >= c_rO2_Alarm_H_ppm THEN
    bAlarm_O2_H := TRUE;
ELSIF rO2_Voted_ppm <= (c_rO2_Alarm_H_ppm - c_rO2_AlarmHysteresis_ppm) THEN
    bAlarm_O2_H := FALSE;
END_IF;

(* Pneumatics & Utility Alarms *)
bAlarm_N2_PressureLow := (PT_NitrogenSupplyPressure_bar < 4.8);
bAlarm_TunnelDeltaPLow := (PT_TunnelDifferentialPressure_Pa < 2.0);
bAlarm_ExhaustDraftFault := (PT_ExhaustDraftPressure_Pa > -8.0);
bAlarm_WaterCoolingFault := (FT_CoolingWaterFlow_lpm < 15.0) OR (TT_CoolingWaterInlet_degC > 28.0);

(* Motion & Transport Alarms *)
bAlarm_ConveyorSpeedDeviation := ABS(ST_ConveyorBeltSpeed_ChA - rRecipeConveyorSpeed_mpm) > 0.12;
bAlarm_ChainTensionAbnormal := (WT_ConveyorChainTension_N < 200.0) OR (WT_ConveyorChainTension_N > 850.0);
bAlarm_BoardJamDetected := (rBoardTransitTimer_s > c_rMaxTransitAllowed_s) AND bBoardPresentInTunnel;

(* Cooling Zone Actuation Outputs (Zones 10 to 12) *)
IF TT_Zone10_Top > rZoneSetpoints_Top[10] THEN
    rCoolingZoneModValve_Z10_pct := (TT_Zone10_Top - rZoneSetpoints_Top[10]) * 5.0;
ELSE
    rCoolingZoneModValve_Z10_pct := 5.0;
END_IF;

IF TT_Zone11_Top > rZoneSetpoints_Top[11] THEN
    rCoolingZoneModValve_Z11_pct := (TT_Zone11_Top - rZoneSetpoints_Top[11]) * 6.5;
ELSE
    rCoolingZoneModValve_Z11_pct := 5.0;
END_IF;

IF TT_Zone12_Top > rZoneSetpoints_Top[12] THEN
    rCoolingZoneModValve_Z12_pct := (TT_Zone12_Top - rZoneSetpoints_Top[12]) * 8.0;
ELSE
    rCoolingZoneModValve_Z12_pct := 5.0;
END_IF;

(* Clamping Cooling Valves 0 to 100% *)
IF rCoolingZoneModValve_Z10_pct > 100.0 THEN rCoolingZoneModValve_Z10_pct := 100.0; END_IF;
IF rCoolingZoneModValve_Z11_pct > 100.0 THEN rCoolingZoneModValve_Z11_pct := 100.0; END_IF;
IF rCoolingZoneModValve_Z12_pct > 100.0 THEN rCoolingZoneModValve_Z12_pct := 100.0; END_IF;

(* Blower Inverter Frequency Outputs *)
rBlowerFrequencyCmd_Z01_Z03_pct := 70.0;
rBlowerFrequencyCmd_Z04_Z06_pct := 65.0;
rBlowerFrequencyCmd_Z07_Z09_pct := 85.0;
rBlowerFrequencyCmd_Z10_Z12_pct := 90.0;
""")
    parts.append("".join(phase7_lines))

    # 12. Logic Phase 8: Bit-Packing Diagnostic Words & Safety Cutouts
    phase8 = """
(* ==================================================================================================== *)
(* PHASE 8: 32-BIT BIT-PACKED STATUS WORDS & FAIL-SAFE SAFETY CUTOUTS                                   *)
(* ==================================================================================================== *)

(* --- 8.1 Pack dwDiag01_ThermalAlarms (Zone 01 to 12 HH & LL Alarms) --- *)
dwDiag01_ThermalAlarms := 16#0000_0000;
FOR idx_z := 1 TO 12 DO
    IF bAlarm_HH_Top[idx_z] THEN
        dwDiag01_ThermalAlarms := dwDiag01_ThermalAlarms OR SHL(16#0000_0001, (idx_z - 1));
    END_IF;
    IF bAlarm_LL_Top[idx_z] THEN
        dwDiag01_ThermalAlarms := dwDiag01_ThermalAlarms OR SHL(16#0000_0001, (idx_z + 15));
    END_IF;
END_FOR;

(* --- 8.2 Pack dwDiag02_AtmosphereAlarms (Oxygen, Nitrogen, Pressure & Exhaust) --- *)
dwDiag02_AtmosphereAlarms := 16#0000_0000;
IF bAlarm_O2_HH                 THEN dwDiag02_AtmosphereAlarms := dwDiag02_AtmosphereAlarms OR 16#0000_0001; END_IF;
IF bAlarm_O2_H                  THEN dwDiag02_AtmosphereAlarms := dwDiag02_AtmosphereAlarms OR 16#0000_0002; END_IF;
IF bAlarm_N2_PressureLow        THEN dwDiag02_AtmosphereAlarms := dwDiag02_AtmosphereAlarms OR 16#0000_0004; END_IF;
IF bAlarm_TunnelDeltaPLow       THEN dwDiag02_AtmosphereAlarms := dwDiag02_AtmosphereAlarms OR 16#0000_0008; END_IF;
IF bAlarm_ExhaustDraftFault     THEN dwDiag02_AtmosphereAlarms := dwDiag02_AtmosphereAlarms OR 16#0000_0010; END_IF;
IF bAlarm_WaterCoolingFault     THEN dwDiag02_AtmosphereAlarms := dwDiag02_AtmosphereAlarms OR 16#0000_0020; END_IF;
IF bO2_ChA_Fault                THEN dwDiag02_AtmosphereAlarms := dwDiag02_AtmosphereAlarms OR 16#0000_0100; END_IF;
IF bO2_ChB_Fault                THEN dwDiag02_AtmosphereAlarms := dwDiag02_AtmosphereAlarms OR 16#0000_0200; END_IF;
IF bO2_ChC_Fault                THEN dwDiag02_AtmosphereAlarms := dwDiag02_AtmosphereAlarms OR 16#0000_0400; END_IF;
IF NOT bO2_Sensors_Healthy      THEN dwDiag02_AtmosphereAlarms := dwDiag02_AtmosphereAlarms OR 16#0000_0800; END_IF;

(* --- 8.3 Pack dwDiag03_ConveyorMotionAlarms --- *)
dwDiag03_ConveyorMotionAlarms := 16#0000_0000;
IF bAlarm_ConveyorSpeedDeviation THEN dwDiag03_ConveyorMotionAlarms := dwDiag03_ConveyorMotionAlarms OR 16#0000_0001; END_IF;
IF bAlarm_ChainTensionAbnormal   THEN dwDiag03_ConveyorMotionAlarms := dwDiag03_ConveyorMotionAlarms OR 16#0000_0002; END_IF;
IF bAlarm_BoardJamDetected       THEN dwDiag03_ConveyorMotionAlarms := dwDiag03_ConveyorMotionAlarms OR 16#0000_0004; END_IF;
IF bZ09_Top_ChA_Fault            THEN dwDiag03_ConveyorMotionAlarms := dwDiag03_ConveyorMotionAlarms OR 16#0000_0010; END_IF;
IF bZ09_Top_ChB_Fault            THEN dwDiag03_ConveyorMotionAlarms := dwDiag03_ConveyorMotionAlarms OR 16#0000_0020; END_IF;
IF bZ09_Top_ChC_Fault            THEN dwDiag03_ConveyorMotionAlarms := dwDiag03_ConveyorMotionAlarms OR 16#0000_0040; END_IF;
IF NOT bZ09_Top_Healthy          THEN dwDiag03_ConveyorMotionAlarms := dwDiag03_ConveyorMotionAlarms OR 16#0000_0080; END_IF;

(* --- 8.4 Pack dwDiag04_QualitySafetyStatus --- *)
dwDiag04_QualitySafetyStatus := 16#0000_0000;
IF bSolderQualityPassIPC         THEN dwDiag04_QualitySafetyStatus := dwDiag04_QualitySafetyStatus OR 16#0000_0001; END_IF;
IF bBoardAboveLiquidusActive     THEN dwDiag04_QualitySafetyStatus := dwDiag04_QualitySafetyStatus OR 16#0000_0002; END_IF;
IF bStabilizationComplete        THEN dwDiag04_QualitySafetyStatus := dwDiag04_QualitySafetyStatus OR 16#0000_0004; END_IF;
IF bPurgeSequenceActive          THEN dwDiag04_QualitySafetyStatus := dwDiag04_QualitySafetyStatus OR 16#0000_0008; END_IF;
IF bBoardPresentInTunnel         THEN dwDiag04_QualitySafetyStatus := dwDiag04_QualitySafetyStatus OR 16#0000_0010; END_IF;
IF NOT bSafetyCircuitOK          THEN dwDiag04_QualitySafetyStatus := dwDiag04_QualitySafetyStatus OR 16#0000_0020; END_IF;

(* Master Safety Circuit Interlock Cutout *)
bEmergencyThermalCutoutActive := (NOT bSafetyCircuitOK) OR bAlarm_HH_Top[9] OR bAlarm_HH_Bot[9];
IF bEmergencyThermalCutoutActive THEN
    (* Immediate Fail-Safe De-energization of all heating elements *)
    rZoneHeaterDuty_Top01 := 0.0; rZoneHeaterDuty_Bot01 := 0.0;
    rZoneHeaterDuty_Top02 := 0.0; rZoneHeaterDuty_Bot02 := 0.0;
    rZoneHeaterDuty_Top03 := 0.0; rZoneHeaterDuty_Bot03 := 0.0;
    rZoneHeaterDuty_Top04 := 0.0; rZoneHeaterDuty_Bot04 := 0.0;
    rZoneHeaterDuty_Top05 := 0.0; rZoneHeaterDuty_Bot05 := 0.0;
    rZoneHeaterDuty_Top06 := 0.0; rZoneHeaterDuty_Bot06 := 0.0;
    rZoneHeaterDuty_Top07 := 0.0; rZoneHeaterDuty_Bot07 := 0.0;
    rZoneHeaterDuty_Top08 := 0.0; rZoneHeaterDuty_Bot08 := 0.0;
    rZoneHeaterDuty_Top09 := 0.0; rZoneHeaterDuty_Bot09 := 0.0;
    (* Force Maximum Cooling to Protect Circuit Assembly *)
    rCoolingZoneModValve_Z10_pct := 100.0;
    rCoolingZoneModValve_Z11_pct := 100.0;
    rCoolingZoneModValve_Z12_pct := 100.0;
END_IF;
"""
    parts.append(phase8)

    # 13. Closing Line
    footer = "END_FUNCTION_BLOCK"
    parts.append(footer)

    full_st = "\n".join(parts)
    return full_st

def main():
    st_code = generate_reflow_fb()
    print(f"Generated Structured Text length: {len(st_code):,} characters")

    prompt = """You are Lumina's Elite Synthetic Data Architect for IEC 61131-3 Programmable Logic Controllers (V7 Max-Persona: 75+ years Principal Automation Fellow & Cyber-Physical Systems Chair).

### ASSIGNED COMMERCIAL INDUSTRIAL DOMAIN:
- Sector: Electronics & Semiconductor Packaging
- Specific System: High-Density Surface Mount Technology (SMT) 12-Zone Convection Reflow Soldering Oven with Closed-Loop Nitrogen Atmosphere Control
- Target Function Block: `FB_Electronics_SMT_ReflowOven_12ZoneThermalProfile`

### MANDATORY TECHNICAL REQUIREMENTS:
1. **Mathematical Rigor**:
   - 12-zone thermal profile dynamic model with 4x4 state-space matrices for heater convective transfer and board temperature progression: x_{k+1} = A*x_k + B*u_k.
   - Receding-horizon MPC quadratic cost approximation for oxygen concentration suppression (< 50 ppm N2) and delta-T thermal shock minimization.
   - 2oo3 Triple Modular Redundancy (TMR) voting logic on peak reflow zone temperature thermocouples (Ch A, B, C) with discrepancy timers.
   - ISA-18.2 multi-tiered alarm management (HH, H, L, LL with 1.5 deg C and 5 ppm deadband hysteresis).
   - 12-stage PackML FSM (PRE_HEAT, SOAK, REFLOW_RAMP, TAL_TIME_ABOVE_LIQUIDUS, PEAK_HOLD, FAST_COOL, PURGE, etc.).
2. **SI Physical Units**:
   - Bracketed engineering units on all analog variables: `[deg C]`, `[ppm]`, `[m/min]`, `[l/min]`, `[kW]`, `[Pa]`, `[s]`, `[%]`.
3. **Parity & Syntax**:
   - 100% exact parity: Every IF has END_IF;, every CASE has END_CASE;, every FOR has END_FOR;.
   - First line: `FUNCTION_BLOCK FB_Electronics_SMT_ReflowOven_12ZoneThermalProfile`
   - Last line: `END_FUNCTION_BLOCK`
   - Triple backticks with `iec-st`: ```iec-st
4. **Length**:
   - Target exhaustive industrial code: 45,000 to 75,000+ characters. Zero truncation, zero placeholders.
5. **Execution & Persistence**:
   - Generate the code, construct the dataset JSON object with `messages: [{"role": "user", "content": "..."}, {"role": "assistant", "content": "```iec-st\\n...\\n```"}]`.
   - Save to `data/swarm_raw/agent_<uuid>.json` using Python in `run_command`.
   - Validate with `python validate_iec.py <filename>`. Ensure 0 errors.
   - Report completion with exact filename, character count, and parity validation status."""

    assistant_content = f"```iec-st\n{st_code}\n```"
    record = {
        "messages": [
            {"role": "user", "content": prompt},
            {"role": "assistant", "content": assistant_content}
        ]
    }

    out_uuid = uuid.uuid4().hex[:8]
    out_dir = Path("data/swarm_raw")
    out_dir.mkdir(parents=True, exist_ok=True)
    filename = out_dir / f"agent_{out_uuid}.json"

    with open(filename, "w", encoding="utf-8") as f:
        json.dump(record, f, ensure_ascii=False, indent=2)

    print(f"Dataset successfully saved to: {filename}")

    # Validate with validate_json_file
    errors = validate_json_file(filename)
    if errors:
        print("VALIDATION FAILED with errors:")
        for err in errors:
            print(f" - {err}")
        sys.exit(1)
    else:
        print(f"SUCCESS: {filename} PASSED ALL VALIDATION CHECKS with 0 errors!")

if __name__ == "__main__":
    main()
