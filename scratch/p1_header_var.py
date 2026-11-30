# scratch/p1_header_var.py
# -*- coding: utf-8 -*-
"""
Part 1: Header and VAR Declarations for FB_Metallurgy_ContinuousCaster_DynamicSoftReductionSecondaryCooling
Strictly IEC 61131-3 Compliant.
"""

def get_header_and_var():
    return """FUNCTION_BLOCK FB_Metallurgy_ContinuousCaster_DynamicSoftReductionSecondaryCooling
(*
 ==============================================================================
 LUMINA ADVANCED INDUSTRIAL CYBER-PHYSICAL AUTOMATION ENGINE
 PRIMARY HEAVY METALLURGY & CONTINUOUS STEEL CASTING SUITE
 HIGH-THROUGHPUT HEAVY SLAB CONTINUOUS CASTER AUTOMATION PLATFORM
 SYSTEM: 250 mm x 2,000 mm Heavy Slab Caster (Casting Speed 0.30 - 1.80 m/min)
 COMPONENT: Dynamic Soft Reduction (DSR) & 12-Zone Secondary Spray Mist Air-Water Cooling
 ARCHITECTURAL RUNTIME: Safety-Certified IEC 61131-3 Dual-Redundant Controller
 CYCLE TIME (Ts): 20.000 ms (50 Hz Deterministic Task Execution Rate)
 DESIGN AUTHORITY: Principal Automation Fellow & Cyber-Physical Systems Chair (V7 Max-Persona)
 ==============================================================================
 SYSTEM PHENOMENOLOGICAL & METALLURGICAL OVERVIEW:
 1. Primary Solidification & Meniscus Dynamics:
    - Molten steel flows from Ladle via Tundish through Submerged Entry Nozzle (SEN)
      into water-cooled copper mold. Liquid steel level deviation is tightly controlled
      via electromagnetic brake (EMBr) and high-speed servo-hydraulic stopper rod / slide gate.
    - Mold heat flux extraction (~1.2 - 2.5 MW/m2) forms initial solidified steel shell
      (thickness d_shell ~ 12-25 mm at mold exit). Mold oscillation (sawtooth/sinusoidal,
      80-220 cpm, negative strip time t_neg ~ 0.08 - 0.15 s) prevents shell tearing and sticker breakouts.
 2. Multi-Zone Secondary Air-Mist Cooling (12 Dynamic Spray Mist Zones):
    - 12 dynamically decoupled secondary cooling zones along strand radius (Zone 1 to 12).
    - Water-to-air atomization nozzles generate fine mist droplets (Sauter Mean Diameter SMD 35-70 um).
    - Transient 1D Stefan Enthalpy Solidification Model across 16 discretization nodes:
      rho * cp * dT/dt = d/dz (k_eff * dT/dz) + Latent Heat release (L_f = 270 kJ/kg)
      between liquidus (T_liq ~ 1515 deg C) and solidus (T_sol ~ 1480 deg C).
    - Secondary cooling maintains slab surface temperature above austenite-to-ferrite
      transverse crack embrittlement trough (T_surf > 850 deg C at unbending zone).
 3. Dynamic Soft Reduction (DSR) & Crater End Tracking:
    - Solute partitioning (C, Mn, P, S) at solidifying dendritic front causes central
      solute enrichment and centerline V-segregation / porosity.
    - Real-time crater end observer tracks final solidus point (fs = 1.0) and mushy zone
      (fs = 0.2 to 0.8) along casting radius (arc length 18.0 m - 32.0 m).
    - Electro-hydraulic segment clamping cylinders apply precise roll gap taper reduction
      (rate 0.8 - 1.4 mm/m) across Segments 4 to 8 to compensate for solidification shrinkage
      and ferrostatic roll bulging strain, eliminating central porosity.
 4. Multi-Phase Control & Safety Architecture:
    - Phase 1: 2oo3 Triple Modular Redundancy (TMR) voting across 4 critical sensor triads.
    - Phase 2: 8x8 First-Principles Cyber-Physical Discrete State-Space & Solidification Observer.
    - Phase 3: Receding-Horizon Model Predictive Control (MPC) with unrolled N=8 horizon and PGD.
    - Phase 4: 16-Stage Deterministic Production PackML Finite State Machine (FSM).
    - Phase 5: ANSI/ISA-18.2 Multi-Tier Process Alarm Management Engine.
    - Phase 6: Safety Instrumented System (SIS / SIF) ISO 13849-1 Category 4 PL e Interlocks.
    - Phase 7: 32-Bit Bit-Packed Industrial Telemetry, Diagnostics & Status Registers.
 ==============================================================================
*)
VAR_INPUT
    (* Primary Supervisory & Operating Setpoints *)
    fCastingSpeed_mpmin : REAL; (* Actual measured strand withdrawal speed [m/min] *)
    fCastingSpeedSetpoint_mpmin : REAL; (* Supervisory strand speed setpoint [m/min] *)
    fTundishSuperheat_degC : REAL; (* Measured steel superheat above liquidus [deg C] *)
    fLiquidSteelLevel_mm : REAL; (* Mold meniscus level deviation from nominal [mm] *)
    fSlabWidth_mm : REAL; (* Active slab width format [mm] *)
    fSlabThickness_mm : REAL; (* Nominal cold slab thickness [mm] *)
    fSteelCarbonContent_pct : REAL; (* Steel carbon chemical concentration [pct] *)
    fSteelManganeseContent_pct : REAL; (* Steel manganese chemical concentration [pct] *)
    fSteelSiliconContent_pct : REAL; (* Steel silicon chemical concentration [pct] *)
    fWaterHeaderPressure_bar : REAL; (* Secondary cooling main water supply header pressure [bar] *)
    fAirHeaderPressure_bar : REAL; (* Secondary cooling main air supply header pressure [bar] *)
    fWaterInletTemp_degC : REAL; (* Secondary cooling spray water supply temperature [deg C] *)
    fAmbientTemp_degC : REAL; (* Caster spray chamber ambient environment temperature [deg C] *)

    (* 2oo3 TMR Triad 1: Strand Guide Roll Gap LVDT Position Transducers *)
    fRollGapLVDT_Triad1_ChA_mm : REAL; (* Roll gap LVDT Channel A [mm] *)
    fRollGapLVDT_Triad1_ChB_mm : REAL; (* Roll gap LVDT Channel B [mm] *)
    fRollGapLVDT_Triad1_ChC_mm : REAL; (* Roll gap LVDT Channel C [mm] *)

    (* 2oo3 TMR Triad 2: Segment Hydraulic Clamping Pressure Transducers *)
    fHydrPress_Triad2_ChA_bar : REAL; (* Hydraulic cylinder pressure Channel A [bar] *)
    fHydrPress_Triad2_ChB_bar : REAL; (* Hydraulic cylinder pressure Channel B [bar] *)
    fHydrPress_Triad2_ChC_bar : REAL; (* Hydraulic cylinder pressure Channel C [bar] *)

    (* 2oo3 TMR Triad 3: Slab Surface Optical Pyrometers (Unbending Zone) *)
    fPyrometer_Triad3_ChA_degC : REAL; (* Surface optical pyrometer Channel A [deg C] *)
    fPyrometer_Triad3_ChB_degC : REAL; (* Surface optical pyrometer Channel B [deg C] *)
    fPyrometer_Triad3_ChC_degC : REAL; (* Surface optical pyrometer Channel C [deg C] *)

    (* 2oo3 TMR Triad 4: Main Secondary Cooling Water Header Flow Meters *)
    fCoolFlow_Triad4_ChA_lpmin : REAL; (* Water header flow meter Channel A [l/min] *)
    fCoolFlow_Triad4_ChB_lpmin : REAL; (* Water header flow meter Channel B [l/min] *)
    fCoolFlow_Triad4_ChC_lpmin : REAL; (* Water header flow meter Channel C [l/min] *)

    (* 12-Zone Secondary Spray Mist Water Flow Feedbacks *)
    fZoneFlowFB_1_lpmin : REAL; (* Zone 1 (Mold Exit) water flow feedback [l/min] *)
    fZoneFlowFB_2_lpmin : REAL; (* Zone 2 (Bender Top) water flow feedback [l/min] *)
    fZoneFlowFB_3_lpmin : REAL; (* Zone 3 (Bender Bottom) water flow feedback [l/min] *)
    fZoneFlowFB_4_lpmin : REAL; (* Zone 4 (Bow Segment 1) water flow feedback [l/min] *)
    fZoneFlowFB_5_lpmin : REAL; (* Zone 5 (Bow Segment 2) water flow feedback [l/min] *)
    fZoneFlowFB_6_lpmin : REAL; (* Zone 6 (Bow Segment 3) water flow feedback [l/min] *)
    fZoneFlowFB_7_lpmin : REAL; (* Zone 7 (Unbending Segment 4) water flow feedback [l/min] *)
    fZoneFlowFB_8_lpmin : REAL; (* Zone 8 (Horizontal Segment 5) water flow feedback [l/min] *)
    fZoneFlowFB_9_lpmin : REAL; (* Zone 9 (DSR Segment 6) water flow feedback [l/min] *)
    fZoneFlowFB_10_lpmin : REAL; (* Zone 10 (DSR Segment 7) water flow feedback [l/min] *)
    fZoneFlowFB_11_lpmin : REAL; (* Zone 11 (DSR Segment 8) water flow feedback [l/min] *)
    fZoneFlowFB_12_lpmin : REAL; (* Zone 12 (Runout Segment 9) water flow feedback [l/min] *)

    (* 12-Zone Secondary Spray Mist Atomizing Air Pressure Feedbacks *)
    fZoneAirPressFB_1_bar : REAL; (* Zone 1 atomizing air pressure feedback [bar] *)
    fZoneAirPressFB_2_bar : REAL; (* Zone 2 atomizing air pressure feedback [bar] *)
    fZoneAirPressFB_3_bar : REAL; (* Zone 3 atomizing air pressure feedback [bar] *)
    fZoneAirPressFB_4_bar : REAL; (* Zone 4 atomizing air pressure feedback [bar] *)
    fZoneAirPressFB_5_bar : REAL; (* Zone 5 atomizing air pressure feedback [bar] *)
    fZoneAirPressFB_6_bar : REAL; (* Zone 6 atomizing air pressure feedback [bar] *)
    fZoneAirPressFB_7_bar : REAL; (* Zone 7 atomizing air pressure feedback [bar] *)
    fZoneAirPressFB_8_bar : REAL; (* Zone 8 atomizing air pressure feedback [bar] *)
    fZoneAirPressFB_9_bar : REAL; (* Zone 9 atomizing air pressure feedback [bar] *)
    fZoneAirPressFB_10_bar : REAL; (* Zone 10 atomizing air pressure feedback [bar] *)
    fZoneAirPressFB_11_bar : REAL; (* Zone 11 atomizing air pressure feedback [bar] *)
    fZoneAirPressFB_12_bar : REAL; (* Zone 12 atomizing air pressure feedback [bar] *)

    (* 8-Segment Hydraulic Clamping Force Feedbacks *)
    fSegmentForceFB_1_kN : REAL; (* Segment 1 measured clamping reaction force [kN] *)
    fSegmentForceFB_2_kN : REAL; (* Segment 2 measured clamping reaction force [kN] *)
    fSegmentForceFB_3_kN : REAL; (* Segment 3 measured clamping reaction force [kN] *)
    fSegmentForceFB_4_kN : REAL; (* Segment 4 measured clamping reaction force [kN] *)
    fSegmentForceFB_5_kN : REAL; (* Segment 5 measured clamping reaction force [kN] *)
    fSegmentForceFB_6_kN : REAL; (* Segment 6 measured clamping reaction force [kN] *)
    fSegmentForceFB_7_kN : REAL; (* Segment 7 measured clamping reaction force [kN] *)
    fSegmentForceFB_8_kN : REAL; (* Segment 8 measured clamping reaction force [kN] *)

    (* Mold Thermal Instrumentation & Sticker Breakout Sensors *)
    fMoldTC_UpperRow_Mean_degC : REAL; (* Mold copper upper row thermocouple mean temp [deg C] *)
    fMoldTC_LowerRow_Mean_degC : REAL; (* Mold copper lower row thermocouple mean temp [deg C] *)
    fMoldTC_MaxThermalInversion_degCps : REAL; (* Maximum thermocouple rate-of-rise thermal inversion [deg C/s] *)
    fMoldFrictionForce_kN : REAL; (* Mold oscillation mechanical friction force [kN] *)

    (* Discrete Supervisory Commands & Safety Inputs *)
    bAutoStart : BOOL; (* Sequence automatic start command trigger *)
    bAutoStop : BOOL; (* Controlled casting sequence stop command *)
    bEmergencyQuickOpenCmd : BOOL; (* Operator manual roll quick-open command *)
    bAlarmAck : BOOL; (* Master operator alarm acknowledge pushbutton *)
    bManualOverride : BOOL; (* Manual supervisory engineering override enable *)
    bDummyBarInserted : BOOL; (* Bottom dummy bar head locked in mold position *)
    bLadleTurretReady : BOOL; (* Ladle turret aligned over tundish and ready to pour *)
    bTundishSlideGateOpen : BOOL; (* Tundish molten steel metering slide gate open *)
    bFlyingTorchReady : BOOL; (* Downstream flying cut-off torch synchronized and ready *)

    (* Dual-Channel Safety Instrumented System (SIS) Cat 4 / PL e Inputs *)
    bEStop_ChA : BOOL; (* Safety emergency stop push button Channel A *)
    bEStop_ChB : BOOL; (* Safety emergency stop push button Channel B *)
    bTundishGateDump_ChA : BOOL; (* Tundish emergency dump gate interlock Channel A *)
    bTundishGateDump_ChB : BOOL; (* Tundish emergency dump gate interlock Channel B *)
    bChamberAccessGate_ChA : BOOL; (* Spray chamber safety perimeter gate Channel A *)
    bChamberAccessGate_ChB : BOOL; (* Spray chamber safety perimeter gate Channel B *)
    bHydrQuickDump_ChA : BOOL; (* Electro-hydraulic quick dump valve feedback Channel A *)
    bHydrQuickDump_ChB : BOOL; (* Electro-hydraulic quick dump valve feedback Channel B *)
END_VAR
VAR_OUTPUT
    (* Actuator Control: 12-Zone Secondary Spray Mist Water Flow Demands *)
    fZoneWaterFlowCmd_1_lpmin : REAL; (* Zone 1 water spray flow valve demand [l/min] *)
    fZoneWaterFlowCmd_2_lpmin : REAL; (* Zone 2 water spray flow valve demand [l/min] *)
    fZoneWaterFlowCmd_3_lpmin : REAL; (* Zone 3 water spray flow valve demand [l/min] *)
    fZoneWaterFlowCmd_4_lpmin : REAL; (* Zone 4 water spray flow valve demand [l/min] *)
    fZoneWaterFlowCmd_5_lpmin : REAL; (* Zone 5 water spray flow valve demand [l/min] *)
    fZoneWaterFlowCmd_6_lpmin : REAL; (* Zone 6 water spray flow valve demand [l/min] *)
    fZoneWaterFlowCmd_7_lpmin : REAL; (* Zone 7 water spray flow valve demand [l/min] *)
    fZoneWaterFlowCmd_8_lpmin : REAL; (* Zone 8 water spray flow valve demand [l/min] *)
    fZoneWaterFlowCmd_9_lpmin : REAL; (* Zone 9 water spray flow valve demand [l/min] *)
    fZoneWaterFlowCmd_10_lpmin : REAL; (* Zone 10 water spray flow valve demand [l/min] *)
    fZoneWaterFlowCmd_11_lpmin : REAL; (* Zone 11 water spray flow valve demand [l/min] *)
    fZoneWaterFlowCmd_12_lpmin : REAL; (* Zone 12 water spray flow valve demand [l/min] *)

    (* Actuator Control: 12-Zone Atomizing Air Pressure Demands *)
    fZoneAirPressCmd_1_bar : REAL; (* Zone 1 atomizing air valve demand [bar] *)
    fZoneAirPressCmd_2_bar : REAL; (* Zone 2 atomizing air valve demand [bar] *)
    fZoneAirPressCmd_3_bar : REAL; (* Zone 3 atomizing air valve demand [bar] *)
    fZoneAirPressCmd_4_bar : REAL; (* Zone 4 atomizing air valve demand [bar] *)
    fZoneAirPressCmd_5_bar : REAL; (* Zone 5 atomizing air valve demand [bar] *)
    fZoneAirPressCmd_6_bar : REAL; (* Zone 6 atomizing air valve demand [bar] *)
    fZoneAirPressCmd_7_bar : REAL; (* Zone 7 atomizing air valve demand [bar] *)
    fZoneAirPressCmd_8_bar : REAL; (* Zone 8 atomizing air valve demand [bar] *)
    fZoneAirPressCmd_9_bar : REAL; (* Zone 9 atomizing air valve demand [bar] *)
    fZoneAirPressCmd_10_bar : REAL; (* Zone 10 atomizing air valve demand [bar] *)
    fZoneAirPressCmd_11_bar : REAL; (* Zone 11 atomizing air valve demand [bar] *)
    fZoneAirPressCmd_12_bar : REAL; (* Zone 12 atomizing air valve demand [bar] *)

    (* Actuator Control: 8-Segment DSR Dynamic Roll Gap Taper Screwdown Setpoints *)
    fSegmentGapCmd_1_mm : REAL; (* Segment 1 roll gap position command [mm] *)
    fSegmentGapCmd_2_mm : REAL; (* Segment 2 roll gap position command [mm] *)
    fSegmentGapCmd_3_mm : REAL; (* Segment 3 roll gap position command [mm] *)
    fSegmentGapCmd_4_mm : REAL; (* Segment 4 roll gap position command [mm] *)
    fSegmentGapCmd_5_mm : REAL; (* Segment 5 roll gap position command [mm] *)
    fSegmentGapCmd_6_mm : REAL; (* Segment 6 roll gap position command [mm] *)
    fSegmentGapCmd_7_mm : REAL; (* Segment 7 roll gap position command [mm] *)
    fSegmentGapCmd_8_mm : REAL; (* Segment 8 roll gap position command [mm] *)

    (* Actuator Control: 8-Segment Hydraulic Clamping Pressure Setpoints *)
    fSegmentPressCmd_1_bar : REAL; (* Segment 1 hydraulic pressure command [bar] *)
    fSegmentPressCmd_2_bar : REAL; (* Segment 2 hydraulic pressure command [bar] *)
    fSegmentPressCmd_3_bar : REAL; (* Segment 3 hydraulic pressure command [bar] *)
    fSegmentPressCmd_4_bar : REAL; (* Segment 4 hydraulic pressure command [bar] *)
    fSegmentPressCmd_5_bar : REAL; (* Segment 5 hydraulic pressure command [bar] *)
    fSegmentPressCmd_6_bar : REAL; (* Segment 6 hydraulic pressure command [bar] *)
    fSegmentPressCmd_7_bar : REAL; (* Segment 7 hydraulic pressure command [bar] *)
    fSegmentPressCmd_8_bar : REAL; (* Segment 8 hydraulic pressure command [bar] *)

    (* Metallurgical State Estimation & Observer Outputs *)
    fEstimatedShellThickness_mm : REAL; (* Solidified shell thickness at mold exit [mm] *)
    fEstimatedCraterEndPos_m : REAL; (* Metallurgical crater end liquid pool length [m] *)
    fCoreLiquidFraction_AtDSR : REAL; (* Slab centerline liquid core fraction in DSR zone [ratio] *)
    fPredictedBulgingStrain_mm : REAL; (* Inter-roll ferrostatic bulging mechanical strain [mm] *)
    fSegregationPorosityIndex : REAL; (* Centerline solute segregation & porosity index [ratio] *)
    fSlabSurfaceTemp_Unbending_degC : REAL; (* Estimated surface temperature at unbending zone [deg C] *)

    (* Safety & System Status Flags *)
    bCasterRunning : BOOL; (* Caster continuous production cycle active *)
    bDynamicSoftReductionActive : BOOL; (* DSR dynamic roll gap taper active *)
    bSecondaryCoolingActive : BOOL; (* Multi-zone spray mist cooling active *)
    bQuickOpenTriggered : BOOL; (* Hydraulic roll quick-open emergency condition active *)
    bBreakoutStickerWarning : BOOL; (* Mold thermocouple sticker breakout early warning *)
    bSafetyInterlockTripped : BOOL; (* Safety Category 4 PL e interlock opened *)

    (* Industrial 32-Bit Bit-Packed Telemetry & Diagnostics *)
    dwStatusWord1 : DWORD; (* Machine operating mode & PackML state word *)
    dwStatusWord2 : DWORD; (* TMR sensor triad health & degradation word *)
    dwStatusWord3 : DWORD; (* DSR segment engagement & gap control status *)
    dwStatusWord4 : DWORD; (* Secondary cooling mist status & zone availability *)
    dwAlarmWord1 : DWORD; (* Meniscus level & sticker breakout alarm word *)
    dwAlarmWord2 : DWORD; (* Hydraulic pressure & roll clamping alarm word *)
    dwAlarmWord3 : DWORD; (* Secondary cooling water starvation & flow alarm word *)
    dwAlarmWord4 : DWORD; (* Secondary cooling compressed air header alarm word *)
    dwAlarmWord5 : DWORD; (* Slab surface thermal undercooling crack alarm word *)
    dwAlarmWord6 : DWORD; (* Segment roll bearing overheating alarm word *)
    dwAlarmWord7 : DWORD; (* Safety SIF Category 4 interlock trip & discrepancy word *)
    dwAlarmWord8 : DWORD; (* Actuator servo error & MPC optimization status word *)
END_VAR
VAR
    (* Discrete Execution Cycle Step Time *)
    fCycleTime_s : REAL := 0.02000000; (* Task scan cycle discrete step [s] *)
    nExecutionCounter : DINT := 0; (* Recurrent task execution scan counter *)

    (* Phase 1: 2oo3 TMR Voting Internal Data Structures *)
    (* Triad 1: Roll Gap LVDT *)
    fVoted_RollGap_mm : REAL; (* Voted roll gap position [mm] *)
    fRollGap_Prev_mm : REAL; (* Previous cycle voted gap [mm] *)
    nRollGap_TMR_State : INT; (* TMR Mode: 3=2oo3, 2=1oo2, 1=1oo1, 0=Trip *)
    bRollGap_ChA_Healthy : BOOL; (* Channel A health status *)
    bRollGap_ChB_Healthy : BOOL; (* Channel B health status *)
    bRollGap_ChC_Healthy : BOOL; (* Channel C health status *)
    tRollGap_DiscrepancyTimer_A_ms : REAL; (* Channel A discrepancy accumulation timer [ms] *)
    tRollGap_DiscrepancyTimer_B_ms : REAL; (* Channel B discrepancy accumulation timer [ms] *)
    tRollGap_DiscrepancyTimer_C_ms : REAL; (* Channel C discrepancy accumulation timer [ms] *)

    (* Triad 2: Segment Hydraulic Clamping Pressure *)
    fVoted_HydrPress_bar : REAL; (* Voted hydraulic clamping pressure [bar] *)
    fHydrPress_Prev_bar : REAL; (* Previous cycle voted hydraulic pressure [bar] *)
    nHydrPress_TMR_State : INT; (* TMR Mode: 3=2oo3, 2=1oo2, 1=1oo1, 0=Trip *)
    bHydrPress_ChA_Healthy : BOOL; (* Channel A health status *)
    bHydrPress_ChB_Healthy : BOOL; (* Channel B health status *)
    bHydrPress_ChC_Healthy : BOOL; (* Channel C health status *)
    tHydrPress_DiscrepancyTimer_A_ms : REAL; (* Channel A discrepancy timer [ms] *)
    tHydrPress_DiscrepancyTimer_B_ms : REAL; (* Channel B discrepancy timer [ms] *)
    tHydrPress_DiscrepancyTimer_C_ms : REAL; (* Channel C discrepancy timer [ms] *)

    (* Triad 3: Slab Surface Optical Pyrometer *)
    fVoted_Pyrometer_degC : REAL; (* Voted unbending surface temperature [deg C] *)
    fPyrometer_Prev_degC : REAL; (* Previous cycle voted temperature [deg C] *)
    nPyrometer_TMR_State : INT; (* TMR Mode: 3=2oo3, 2=1oo2, 1=1oo1, 0=Trip *)
    bPyrometer_ChA_Healthy : BOOL; (* Channel A health status *)
    bPyrometer_ChB_Healthy : BOOL; (* Channel B health status *)
    bPyrometer_ChC_Healthy : BOOL; (* Channel C health status *)
    tPyrometer_DiscrepancyTimer_A_ms : REAL; (* Channel A discrepancy timer [ms] *)
    tPyrometer_DiscrepancyTimer_B_ms : REAL; (* Channel B discrepancy timer [ms] *)
    tPyrometer_DiscrepancyTimer_C_ms : REAL; (* Channel C discrepancy timer [ms] *)

    (* Triad 4: Secondary Cooling Water Header Flow *)
    fVoted_CoolFlow_lpmin : REAL; (* Voted water header flow [l/min] *)
    fCoolFlow_Prev_lpmin : REAL; (* Previous cycle voted flow [l/min] *)
    nCoolFlow_TMR_State : INT; (* TMR Mode: 3=2oo3, 2=1oo2, 1=1oo1, 0=Trip *)
    bCoolFlow_ChA_Healthy : BOOL; (* Channel A health status *)
    bCoolFlow_ChB_Healthy : BOOL; (* Channel B health status *)
    bCoolFlow_ChC_Healthy : BOOL; (* Channel C health status *)
    tCoolFlow_DiscrepancyTimer_A_ms : REAL; (* Channel A discrepancy timer [ms] *)
    tCoolFlow_DiscrepancyTimer_B_ms : REAL; (* Channel B discrepancy timer [ms] *)
    tCoolFlow_DiscrepancyTimer_C_ms : REAL; (* Channel C discrepancy timer [ms] *)

    (* Phase 2: First-Principles 8x8 State-Space Internal Variables *)
    (* State Vector: x[1]=T_surf, x[2]=G_shell, x[3]=d_shell, x[4]=f_liquid, x[5]=delta_bulge, x[6]=eps_shrink, x[7]=F_hydr, x[8]=S_seg *)
    x_state : ARRAY[1..8] OF REAL; (* Discrete state vector x[k] *)
    x_next : ARRAY[1..8] OF REAL; (* Propagated state vector x[k+1] *)
    u_input : ARRAY[1..6] OF REAL; (* Discrete control input vector u[k] *)
    y_output : ARRAY[1..8] OF REAL; (* Discrete output vector y[k] *)
    x_ref : ARRAY[1..8] OF REAL; (* Target reference state vector x_ref *)

    (* State-Space System Matrices A(8x8), B(8x6), C(8x8), D(8x6) *)
    A_mat : ARRAY[1..8, 1..8] OF REAL; (* Discrete state transition matrix A *)
    B_mat : ARRAY[1..8, 1..6] OF REAL; (* Discrete input coupling matrix B *)
    C_mat : ARRAY[1..8, 1..8] OF REAL; (* Discrete output observation matrix C *)
    D_mat : ARRAY[1..8, 1..6] OF REAL; (* Discrete direct feedthrough matrix D *)

    (* Phase 2: 1D Transient Stefan Solidification Discretization (16 Spatial Nodes) *)
    T_slice : ARRAY[1..16] OF REAL; (* Temperature profile across half-thickness [deg C] *)
    H_slice : ARRAY[1..16] OF REAL; (* Enthalpy profile across half-thickness [J/kg] *)
    fs_slice : ARRAY[1..16] OF REAL; (* Solid fraction profile across half-thickness [ratio] *)
    q_cond : ARRAY[1..16] OF REAL; (* Radial heat conduction flux [W/m2] *)
    fDeltaZ_m : REAL := 0.00833333; (* Spatial node spacing (125 mm / 15 steps) [m] *)
    fDensity_kgpm3 : REAL := 7050.00000000; (* High temperature steel density [kg/m3] *)
    fLatentHeat_Jpkg : REAL := 270000.00000000; (* Solidification latent heat of fusion [J/kg] *)
    fT_Liquidus_degC : REAL := 1515.00000000; (* Liquidus transition temperature [deg C] *)
    fT_Solidus_degC : REAL := 1480.00000000; (* Solidus completion temperature [deg C] *)
    fCp_Solid_JpkgK : REAL := 680.00000000; (* Solid phase specific heat capacity [J/(kg*K)] *)
    fCp_Liquid_JpkgK : REAL := 825.00000000; (* Liquid phase specific heat capacity [J/(kg*K)] *)
    fThermalCond_Solid_WpmK : REAL := 32.50000000; (* Solid phase thermal conductivity [W/(m*K)] *)
    fThermalCond_Liquid_WpmK : REAL := 22.00000000; (* Liquid phase thermal conductivity [W/(m*K)] *)

    (* Shell Growth & Mechanical Deformation Observer Variables *)
    fSolidificationCoeff_K : REAL := 28.50000000; (* Parabolic solidification constant [mm/min^0.5] *)
    fCastingTime_min : REAL; (* Accumulated strand transit time [min] *)
    fFerrostaticHead_m : REAL := 12.85000000; (* Molten steel vertical metallurgical height [m] *)
    fFerrostaticPressure_bar : REAL; (* Ferrostatic pressure at unbending zone [bar] *)
    fRollPitch_m : REAL := 0.32000000; (* Strand guide roller pitch spacing [m] *)
    fYoungsModulus_MPa : REAL; (* Temperature-dependent steel Young's modulus [MPa] *)
    fCreepStrainRate_s : REAL; (* High-temperature secondary creep rate [1/s] *)
    fThermalContraction_mmpm : REAL; (* Slab transverse shrinkage contraction rate [mm/m] *)

    (* Phase 3: Receding-Horizon MPC Optimization Parameters & Vectors (Horizon N=8) *)
    Q_diag : ARRAY[1..8] OF REAL; (* State deviation quadratic penalty weights Q *)
    R_diag : ARRAY[1..6] OF REAL; (* Control effort rate quadratic penalty weights R *)
    P_diag : ARRAY[1..8] OF REAL; (* Terminal state quadratic penalty weights P *)
    x_traj : ARRAY[0..8, 1..8] OF REAL; (* Forward predicted state trajectory (N=8) *)
    u_traj : ARRAY[0..7, 1..6] OF REAL; (* Forward predicted control trajectory (N=8) *)
    lambda_traj : ARRAY[0..8, 1..8] OF REAL; (* Backward adjoint costate trajectory (N=8) *)
    grad_u : ARRAY[0..7, 1..6] OF REAL; (* Control Hamiltonian gradient trajectory (N=8) *)
    fMPC_StepSize_Alpha : REAL := 0.01500000; (* Projected gradient descent step size alpha *)
    nPGD_Iteration : INT := 0; (* Active PGD iteration index (1 to 4) *)

    (* Actuator Slew Rates & Clamping Constraints *)
    fMaxWaterSlew_lpminps : REAL := 25.00000000; (* Maximum water spray valve slew [l/(min*s)] *)
    fMaxGapSlew_mmps : REAL := 0.08000000; (* Maximum hydraulic roll gap screwdown speed [mm/s] *)
    fMinWaterFlow_lpmin : REAL := 15.00000000; (* Minimum nozzle atomization water limit [l/min] *)
    fMaxWaterFlow_lpmin : REAL := 450.00000000; (* Maximum water header valve capacity [l/min] *)
    fMinRollGap_mm : REAL := 238.00000000; (* Minimum physical mechanical roll gap stop [mm] *)
    fMaxRollGap_mm : REAL := 265.00000000; (* Maximum physical roll gap opening [mm] *)

    (* Phase 4: 16-Stage Deterministic Production PackML Finite State Machine *)
    ePackMLState : INT := 0; (* PackML current operational state (0 to 15) *)
    ePrevPackMLState : INT := 0; (* Previous operational state *)
    tStateDwell_s : REAL := 0.00000000; (* Active state accumulated dwell timer [s] *)
    bStateFirstScan : BOOL := TRUE; (* First execution cycle flag in current state *)
    bStateComplete : BOOL := FALSE; (* State completion criteria satisfied flag *)
    fSpeedRampTarget_mpmin : REAL := 0.00000000; (* Internal speed profile ramping target [m/min] *)
    fActiveSpeedDemand_mpmin : REAL := 0.00000000; (* Rate-limited speed demand [m/min] *)

    (* Phase 5: ANSI/ISA-18.2 Process Alarm Matrix Trip Points & Latches *)
    (* Trip Thresholds *)
    fMoldLevel_HH_mm : REAL := 15.00000000; (* Mold level trip high-high [mm] *)
    fMoldLevel_H_mm : REAL := 8.00000000; (* Mold level warning high [mm] *)
    fMoldLevel_L_mm : REAL := -8.00000000; (* Mold level warning low [mm] *)
    fMoldLevel_LL_mm : REAL := -15.00000000; (* Mold level trip low-low [mm] *)
    fMoldStickerRate_HH_degCps : REAL := 35.00000000; (* Thermocouple sticker inversion trip [deg C/s] *)
    fHydrPress_HH_bar : REAL := 280.00000000; (* Cylinder overpressure trip [bar] *)
    fHydrPress_H_bar : REAL := 250.00000000; (* Cylinder pressure warning high [bar] *)
    fHydrPress_L_bar : REAL := 120.00000000; (* Clamping pressure warning low [bar] *)
    fHydrPress_LL_bar : REAL := 90.00000000; (* Clamping pressure trip low-low [bar] *)
    fWaterHeader_L_bar : REAL := 14.00000000; (* Water supply warning low [bar] *)
    fWaterHeader_LL_bar : REAL := 10.00000000; (* Water supply critical trip low-low [bar] *)
    fAirHeader_L_bar : REAL := 4.00000000; (* Atomizing air warning low [bar] *)
    fAirHeader_LL_bar : REAL := 2.50000000; (* Atomizing air critical trip low-low [bar] *)
    fSurfaceTemp_LL_degC : REAL := 750.00000000; (* Unbending transverse crack trip [deg C] *)
    fRollBearing_HH_degC : REAL := 125.00000000; (* Segment roll bearing overtemp trip [deg C] *)

    (* Alarm Debounce Counters *)
    nDebounce_MoldLevel_HH : INT := 0;
    nDebounce_MoldLevel_LL : INT := 0;
    nDebounce_Sticker_HH : INT := 0;
    nDebounce_HydrPress_HH : INT := 0;
    nDebounce_HydrPress_LL : INT := 0;
    nDebounce_Water_LL : INT := 0;
    nDebounce_Air_LL : INT := 0;
    nDebounce_Surface_LL : INT := 0;
    nDebounce_Bearing_HH : INT := 0;

    (* Phase 6: Safety SIF Dual-Channel Cross-Monitoring Variables *)
    tEStop_DiscrepancyTimer_ms : REAL := 0.00000000;
    tTundishDump_DiscrepancyTimer_ms : REAL := 0.00000000;
    tGateInterlock_DiscrepancyTimer_ms : REAL := 0.00000000;
    tQuickDump_DiscrepancyTimer_ms : REAL := 0.00000000;
    bSIF_EStop_SafeState : BOOL := TRUE;
    bSIF_TundishDump_SafeState : BOOL := TRUE;
    bSIF_Gate_SafeState : BOOL := TRUE;
    bSIF_QuickDump_SafeState : BOOL := TRUE;

    (* General Mathematical Scratch & Intermediate Loop Registers *)
    idx_i : INT := 0;
    idx_j : INT := 0;
    idx_k : INT := 0;
    idx_m : INT := 0;
    fTempDiff : REAL := 0.00000000;
    fTempFlux : REAL := 0.00000000;
    fTempEnthalpy : REAL := 0.00000000;
    fTempSum : REAL := 0.00000000;
    fTempGrad : REAL := 0.00000000;
    fTempCand : REAL := 0.00000000;
    fH_Sol_Jpkg : REAL;
    fH_Liq_Jpkg : REAL;
    fInitialMatricesLoaded : BOOL := FALSE;
END_VAR
"""
