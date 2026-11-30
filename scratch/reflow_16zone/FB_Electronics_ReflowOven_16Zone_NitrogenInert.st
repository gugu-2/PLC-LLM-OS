FUNCTION_BLOCK FB_Electronics_ReflowOven_16Zone_NitrogenInert
(* ============================================================================ *)
(* SYSTEM: 16-Zone High-Precision Forced Convection Nitrogen Inert PCB Reflow   *)
(*         Soldering Oven (SMT Electronics & Semiconductor Packaging Line)      *)
(* STANDARD: IEC 61131-3 Structured Text | OMAC PackML (17-State) | ANSI/ISA-18.2 *)
(*           ISO 13849-1 Cat 4 PL e | IPC/JEDEC J-STD-020E Reflow Profiling     *)
(* ARCHITECTURE:                                                                *)
(*   - 16 Independent Top/Bottom Forced Convection Zones (32 Closed-Loop PIDs)  *)
(*   - 2 Water-Cooled Radiator Chilling Zones with Dynamic Dewpoint Guard       *)
(*   - Residual Oxygen O2 Regulation < 50 [ppm] via Proportional N2 Manifolds   *)
(*   - Dual-Lane Pin-Chain & Mesh Belt Servo Sync (< 0.1 [mm/s] Tracking Error) *)
(*   - 8x8 Discrete Cyber-Physical State-Space Observer (x[k+1]=Ax[k]+Bu[k])    *)
(*   - Unrolled Receding-Horizon MPC (N=8) with Costates & Slew Rate Clamping   *)
(*   - 4x 2oo3 Triple Modular Redundancy (TMR) Sensor Triads w/ Discrepancy     *)
(*   - Rolling 50-Board Statistical Process Control (SPC) Cpk Quality Engine    *)
(* ============================================================================ *)

VAR_INPUT
    (* --- System Executive, Scan Timing & PackML Operator Commands --- *)
    bEnableController         : BOOL := FALSE;          (* Master PLC block enable flag [-] *)
    rCycleTime_ms             : LREAL := 50.0;          (* Deterministic PLC task scan period [ms] *)
    bCmdStart                 : BOOL := FALSE;          (* PackML Start command from Line MES / HMI [-] *)
    bCmdStop                  : BOOL := FALSE;          (* PackML Controlled Stop command [-] *)
    bCmdHold                  : BOOL := FALSE;          (* PackML Hold command [-] *)
    bCmdUnhold                : BOOL := FALSE;          (* PackML Unhold command [-] *)
    bCmdSuspend               : BOOL := FALSE;          (* PackML Upstream/Downstream Suspend command [-] *)
    bCmdUnsuspend             : BOOL := FALSE;          (* PackML Unsuspend command [-] *)
    bCmdAbort                 : BOOL := FALSE;          (* PackML Immediate Abort command [-] *)
    bCmdClear                 : BOOL := FALSE;          (* PackML Fault Clear command [-] *)
    bCmdReset                 : BOOL := FALSE;          (* PackML Reset to Idle/Standby command [-] *)
    bCmdComplete              : BOOL := FALSE;          (* PackML Lot Complete drain command [-] *)
    bAlarmAckAll              : BOOL := FALSE;          (* ISA-18.2 Global Operator Alarm Acknowledge [-] *)
    bSafetyResetPulse         : BOOL := FALSE;          (* Cat 4 PL e Manual Safety Relay Reset Pulse [-] *)
    bInertModeEnable          : BOOL := TRUE;           (* Enable Nitrogen N2 Inert Atmosphere Mode [-] *)
    iActiveRecipeID           : DINT := 305;            (* Active Solder Profile Recipe ID (305=SAC305) [-] *)

    (* --- Recipe Target Setpoints & Board Physical Characteristics --- *)
    rTargetBeltSpeed_mm_s     : LREAL := 18.5;          (* Target conveyor line velocity [mm/s] *)
    rTargetO2_ppm             : LREAL := 35.0;          (* Target reflow peak residual O2 concentration [ppm] *)
    rTargetPeakBoardTemp_degC : LREAL := 242.0;         (* Target PCB solder joint peak temperature [deg C] *)
    rTargetTAL_s              : LREAL := 60.0;          (* Target Time Above Liquidus (>217 deg C) [s] *)
    rBoardLength_mm           : LREAL := 320.0;         (* PCB panel length along conveyor axis [mm] *)
    rBoardWidth_mm            : LREAL := 240.0;         (* PCB panel width transverse [mm] *)
    rBoardThickness_mm        : LREAL := 1.6;           (* PCB FR-4 laminate thickness [mm] *)
    rBoardMass_g              : LREAL := 420.0;         (* PCB populated assembly mass [g] *)
    rBoardThermalCp_J_kgK     : LREAL := 980.0;         (* Effective PCB composite specific heat [J/kgK] *)
    bBoardEntrySensor         : BOOL := FALSE;          (* SMEMA optical PCB entry trigger at Zone 1 [-] *)
    bBoardExitSensor          : BOOL := FALSE;          (* SMEMA optical PCB exit trigger at Cooling 2 [-] *)
    bSMEMA_UpstreamReady      : BOOL := TRUE;           (* Upstream Pick-and-Place board available [-] *)
    bSMEMA_DownstreamReady    : BOOL := TRUE;           (* Downstream AOI buffer ready to receive [-] *)
    bLane2Enable              : BOOL := TRUE;           (* Enable Dual-Lane Pin-Chain synchronous rail [-] *)

    (* --- Zone 01..16 Top & Bottom Heating Setpoints, RTD Temps & Blower Speeds --- *)
    rZone01_TopSP_degC        : LREAL := 135.0;         (* Zone 01 Top convection target temp [deg C] *)
    rZone01_BotSP_degC        : LREAL := 135.0;         (* Zone 01 Bottom convection target temp [deg C] *)
    rZone01_TopTemp_degC      : LREAL := 25.0;          (* Zone 01 Top Type-K/PT100 sensor temp [deg C] *)
    rZone01_BotTemp_degC      : LREAL := 25.0;          (* Zone 01 Bottom Type-K/PT100 sensor temp [deg C] *)
    rZone01_TopCurrent_A      : LREAL := 0.0;           (* Zone 01 Top heater SCR RMS current [A] *)
    rZone01_BotCurrent_A      : LREAL := 0.0;           (* Zone 01 Bottom heater SCR RMS current [A] *)
    rZone01_BlowerFdbk_Hz     : LREAL := 50.0;          (* Zone 01 Recirculation blower VFD freq [Hz] *)
    rZone02_TopSP_degC        : LREAL := 155.0;         (* Zone 02 Top convection target temp [deg C] *)
    rZone02_BotSP_degC        : LREAL := 155.0;         (* Zone 02 Bottom convection target temp [deg C] *)
    rZone02_TopTemp_degC      : LREAL := 25.0;          (* Zone 02 Top Type-K/PT100 sensor temp [deg C] *)
    rZone02_BotTemp_degC      : LREAL := 25.0;          (* Zone 02 Bottom Type-K/PT100 sensor temp [deg C] *)
    rZone02_TopCurrent_A      : LREAL := 0.0;           (* Zone 02 Top heater SCR RMS current [A] *)
    rZone02_BotCurrent_A      : LREAL := 0.0;           (* Zone 02 Bottom heater SCR RMS current [A] *)
    rZone02_BlowerFdbk_Hz     : LREAL := 50.0;          (* Zone 02 Recirculation blower VFD freq [Hz] *)
    rZone03_TopSP_degC        : LREAL := 175.0;         (* Zone 03 Top convection target temp [deg C] *)
    rZone03_BotSP_degC        : LREAL := 175.0;         (* Zone 03 Bottom convection target temp [deg C] *)
    rZone03_TopTemp_degC      : LREAL := 25.0;          (* Zone 03 Top Type-K/PT100 sensor temp [deg C] *)
    rZone03_BotTemp_degC      : LREAL := 25.0;          (* Zone 03 Bottom Type-K/PT100 sensor temp [deg C] *)
    rZone03_TopCurrent_A      : LREAL := 0.0;           (* Zone 03 Top heater SCR RMS current [A] *)
    rZone03_BotCurrent_A      : LREAL := 0.0;           (* Zone 03 Bottom heater SCR RMS current [A] *)
    rZone03_BlowerFdbk_Hz     : LREAL := 50.0;          (* Zone 03 Recirculation blower VFD freq [Hz] *)
    rZone04_TopSP_degC        : LREAL := 185.0;         (* Zone 04 Top convection target temp [deg C] *)
    rZone04_BotSP_degC        : LREAL := 185.0;         (* Zone 04 Bottom convection target temp [deg C] *)
    rZone04_TopTemp_degC      : LREAL := 25.0;          (* Zone 04 Top Type-K/PT100 sensor temp [deg C] *)
    rZone04_BotTemp_degC      : LREAL := 25.0;          (* Zone 04 Bottom Type-K/PT100 sensor temp [deg C] *)
    rZone04_TopCurrent_A      : LREAL := 0.0;           (* Zone 04 Top heater SCR RMS current [A] *)
    rZone04_BotCurrent_A      : LREAL := 0.0;           (* Zone 04 Bottom heater SCR RMS current [A] *)
    rZone04_BlowerFdbk_Hz     : LREAL := 50.0;          (* Zone 04 Recirculation blower VFD freq [Hz] *)
    rZone05_TopSP_degC        : LREAL := 185.0;         (* Zone 05 Top convection target temp [deg C] *)
    rZone05_BotSP_degC        : LREAL := 185.0;         (* Zone 05 Bottom convection target temp [deg C] *)
    rZone05_TopTemp_degC      : LREAL := 25.0;          (* Zone 05 Top Type-K/PT100 sensor temp [deg C] *)
    rZone05_BotTemp_degC      : LREAL := 25.0;          (* Zone 05 Bottom Type-K/PT100 sensor temp [deg C] *)
    rZone05_TopCurrent_A      : LREAL := 0.0;           (* Zone 05 Top heater SCR RMS current [A] *)
    rZone05_BotCurrent_A      : LREAL := 0.0;           (* Zone 05 Bottom heater SCR RMS current [A] *)
    rZone05_BlowerFdbk_Hz     : LREAL := 50.0;          (* Zone 05 Recirculation blower VFD freq [Hz] *)
    rZone06_TopSP_degC        : LREAL := 190.0;         (* Zone 06 Top convection target temp [deg C] *)
    rZone06_BotSP_degC        : LREAL := 190.0;         (* Zone 06 Bottom convection target temp [deg C] *)
    rZone06_TopTemp_degC      : LREAL := 25.0;          (* Zone 06 Top Type-K/PT100 sensor temp [deg C] *)
    rZone06_BotTemp_degC      : LREAL := 25.0;          (* Zone 06 Bottom Type-K/PT100 sensor temp [deg C] *)
    rZone06_TopCurrent_A      : LREAL := 0.0;           (* Zone 06 Top heater SCR RMS current [A] *)
    rZone06_BotCurrent_A      : LREAL := 0.0;           (* Zone 06 Bottom heater SCR RMS current [A] *)
    rZone06_BlowerFdbk_Hz     : LREAL := 50.0;          (* Zone 06 Recirculation blower VFD freq [Hz] *)
    rZone07_TopSP_degC        : LREAL := 195.0;         (* Zone 07 Top convection target temp [deg C] *)
    rZone07_BotSP_degC        : LREAL := 195.0;         (* Zone 07 Bottom convection target temp [deg C] *)
    rZone07_TopTemp_degC      : LREAL := 25.0;          (* Zone 07 Top Type-K/PT100 sensor temp [deg C] *)
    rZone07_BotTemp_degC      : LREAL := 25.0;          (* Zone 07 Bottom Type-K/PT100 sensor temp [deg C] *)
    rZone07_TopCurrent_A      : LREAL := 0.0;           (* Zone 07 Top heater SCR RMS current [A] *)
    rZone07_BotCurrent_A      : LREAL := 0.0;           (* Zone 07 Bottom heater SCR RMS current [A] *)
    rZone07_BlowerFdbk_Hz     : LREAL := 50.0;          (* Zone 07 Recirculation blower VFD freq [Hz] *)
    rZone08_TopSP_degC        : LREAL := 200.0;         (* Zone 08 Top convection target temp [deg C] *)
    rZone08_BotSP_degC        : LREAL := 200.0;         (* Zone 08 Bottom convection target temp [deg C] *)
    rZone08_TopTemp_degC      : LREAL := 25.0;          (* Zone 08 Top Type-K/PT100 sensor temp [deg C] *)
    rZone08_BotTemp_degC      : LREAL := 25.0;          (* Zone 08 Bottom Type-K/PT100 sensor temp [deg C] *)
    rZone08_TopCurrent_A      : LREAL := 0.0;           (* Zone 08 Top heater SCR RMS current [A] *)
    rZone08_BotCurrent_A      : LREAL := 0.0;           (* Zone 08 Bottom heater SCR RMS current [A] *)
    rZone08_BlowerFdbk_Hz     : LREAL := 50.0;          (* Zone 08 Recirculation blower VFD freq [Hz] *)
    rZone09_TopSP_degC        : LREAL := 225.0;         (* Zone 09 Top convection target temp [deg C] *)
    rZone09_BotSP_degC        : LREAL := 222.0;         (* Zone 09 Bottom convection target temp [deg C] *)
    rZone09_TopTemp_degC      : LREAL := 25.0;          (* Zone 09 Top Type-K/PT100 sensor temp [deg C] *)
    rZone09_BotTemp_degC      : LREAL := 25.0;          (* Zone 09 Bottom Type-K/PT100 sensor temp [deg C] *)
    rZone09_TopCurrent_A      : LREAL := 0.0;           (* Zone 09 Top heater SCR RMS current [A] *)
    rZone09_BotCurrent_A      : LREAL := 0.0;           (* Zone 09 Bottom heater SCR RMS current [A] *)
    rZone09_BlowerFdbk_Hz     : LREAL := 50.0;          (* Zone 09 Recirculation blower VFD freq [Hz] *)
    rZone10_TopSP_degC        : LREAL := 255.0;         (* Zone 10 Top convection target temp [deg C] *)
    rZone10_BotSP_degC        : LREAL := 252.0;         (* Zone 10 Bottom convection target temp [deg C] *)
    rZone10_TopTemp_degC      : LREAL := 25.0;          (* Zone 10 Top Type-K/PT100 sensor temp [deg C] *)
    rZone10_BotTemp_degC      : LREAL := 25.0;          (* Zone 10 Bottom Type-K/PT100 sensor temp [deg C] *)
    rZone10_TopCurrent_A      : LREAL := 0.0;           (* Zone 10 Top heater SCR RMS current [A] *)
    rZone10_BotCurrent_A      : LREAL := 0.0;           (* Zone 10 Bottom heater SCR RMS current [A] *)
    rZone10_BlowerFdbk_Hz     : LREAL := 50.0;          (* Zone 10 Recirculation blower VFD freq [Hz] *)
    rZone11_TopSP_degC        : LREAL := 265.0;         (* Zone 11 Top convection target temp [deg C] *)
    rZone11_BotSP_degC        : LREAL := 262.0;         (* Zone 11 Bottom convection target temp [deg C] *)
    rZone11_TopTemp_degC      : LREAL := 25.0;          (* Zone 11 Top Type-K/PT100 sensor temp [deg C] *)
    rZone11_BotTemp_degC      : LREAL := 25.0;          (* Zone 11 Bottom Type-K/PT100 sensor temp [deg C] *)
    rZone11_TopCurrent_A      : LREAL := 0.0;           (* Zone 11 Top heater SCR RMS current [A] *)
    rZone11_BotCurrent_A      : LREAL := 0.0;           (* Zone 11 Bottom heater SCR RMS current [A] *)
    rZone11_BlowerFdbk_Hz     : LREAL := 50.0;          (* Zone 11 Recirculation blower VFD freq [Hz] *)
    rZone12_TopSP_degC        : LREAL := 270.0;         (* Zone 12 Top convection target temp [deg C] *)
    rZone12_BotSP_degC        : LREAL := 267.0;         (* Zone 12 Bottom convection target temp [deg C] *)
    rZone12_TopTemp_degC      : LREAL := 25.0;          (* Zone 12 Top Type-K/PT100 sensor temp [deg C] *)
    rZone12_BotTemp_degC      : LREAL := 25.0;          (* Zone 12 Bottom Type-K/PT100 sensor temp [deg C] *)
    rZone12_TopCurrent_A      : LREAL := 0.0;           (* Zone 12 Top heater SCR RMS current [A] *)
    rZone12_BotCurrent_A      : LREAL := 0.0;           (* Zone 12 Bottom heater SCR RMS current [A] *)
    rZone12_BlowerFdbk_Hz     : LREAL := 50.0;          (* Zone 12 Recirculation blower VFD freq [Hz] *)
    rZone13_TopSP_degC        : LREAL := 268.0;         (* Zone 13 Top convection target temp [deg C] *)
    rZone13_BotSP_degC        : LREAL := 265.0;         (* Zone 13 Bottom convection target temp [deg C] *)
    rZone13_TopTemp_degC      : LREAL := 25.0;          (* Zone 13 Top Type-K/PT100 sensor temp [deg C] *)
    rZone13_BotTemp_degC      : LREAL := 25.0;          (* Zone 13 Bottom Type-K/PT100 sensor temp [deg C] *)
    rZone13_TopCurrent_A      : LREAL := 0.0;           (* Zone 13 Top heater SCR RMS current [A] *)
    rZone13_BotCurrent_A      : LREAL := 0.0;           (* Zone 13 Bottom heater SCR RMS current [A] *)
    rZone13_BlowerFdbk_Hz     : LREAL := 50.0;          (* Zone 13 Recirculation blower VFD freq [Hz] *)
    rZone14_TopSP_degC        : LREAL := 250.0;         (* Zone 14 Top convection target temp [deg C] *)
    rZone14_BotSP_degC        : LREAL := 248.0;         (* Zone 14 Bottom convection target temp [deg C] *)
    rZone14_TopTemp_degC      : LREAL := 25.0;          (* Zone 14 Top Type-K/PT100 sensor temp [deg C] *)
    rZone14_BotTemp_degC      : LREAL := 25.0;          (* Zone 14 Bottom Type-K/PT100 sensor temp [deg C] *)
    rZone14_TopCurrent_A      : LREAL := 0.0;           (* Zone 14 Top heater SCR RMS current [A] *)
    rZone14_BotCurrent_A      : LREAL := 0.0;           (* Zone 14 Bottom heater SCR RMS current [A] *)
    rZone14_BlowerFdbk_Hz     : LREAL := 50.0;          (* Zone 14 Recirculation blower VFD freq [Hz] *)
    rZone15_TopSP_degC        : LREAL := 225.0;         (* Zone 15 Top convection target temp [deg C] *)
    rZone15_BotSP_degC        : LREAL := 222.0;         (* Zone 15 Bottom convection target temp [deg C] *)
    rZone15_TopTemp_degC      : LREAL := 25.0;          (* Zone 15 Top Type-K/PT100 sensor temp [deg C] *)
    rZone15_BotTemp_degC      : LREAL := 25.0;          (* Zone 15 Bottom Type-K/PT100 sensor temp [deg C] *)
    rZone15_TopCurrent_A      : LREAL := 0.0;           (* Zone 15 Top heater SCR RMS current [A] *)
    rZone15_BotCurrent_A      : LREAL := 0.0;           (* Zone 15 Bottom heater SCR RMS current [A] *)
    rZone15_BlowerFdbk_Hz     : LREAL := 50.0;          (* Zone 15 Recirculation blower VFD freq [Hz] *)
    rZone16_TopSP_degC        : LREAL := 205.0;         (* Zone 16 Top convection target temp [deg C] *)
    rZone16_BotSP_degC        : LREAL := 202.0;         (* Zone 16 Bottom convection target temp [deg C] *)
    rZone16_TopTemp_degC      : LREAL := 25.0;          (* Zone 16 Top Type-K/PT100 sensor temp [deg C] *)
    rZone16_BotTemp_degC      : LREAL := 25.0;          (* Zone 16 Bottom Type-K/PT100 sensor temp [deg C] *)
    rZone16_TopCurrent_A      : LREAL := 0.0;           (* Zone 16 Top heater SCR RMS current [A] *)
    rZone16_BotCurrent_A      : LREAL := 0.0;           (* Zone 16 Bottom heater SCR RMS current [A] *)
    rZone16_BlowerFdbk_Hz     : LREAL := 50.0;          (* Zone 16 Recirculation blower VFD freq [Hz] *)

    (* --- Dual Water-Cooled Cooling Zones & Radiator Chiller Telemetry --- *)
    rCool1_AirTemp_degC       : LREAL := 35.0;          (* Cooling Zone 1 chamber air temp [deg C] *)
    rCool2_AirTemp_degC       : LREAL := 28.0;          (* Cooling Zone 2 exit chamber air temp [deg C] *)
    rCool1_SP_degC            : LREAL := 45.0;          (* Cooling Zone 1 air setpoint [deg C] *)
    rCool2_SP_degC            : LREAL := 32.0;          (* Cooling Zone 2 air setpoint [deg C] *)
    rChillerSupplyTemp_degC   : LREAL := 16.0;          (* Chilled water supply header temperature [deg C] *)
    rChillerReturnTemp_degC   : LREAL := 21.0;          (* Chilled water return header temperature [deg C] *)
    rChillerFlow_L_min        : LREAL := 42.0;          (* Total radiator cooling water flowrate [L/min] *)
    rAmbientDewpoint_degC     : LREAL := 11.5;          (* Cleanroom ambient dewpoint temperature [deg C] *)

    (* --- 4x 2oo3 Triple Modular Redundancy (TMR) Critical Sensor Triads --- *)
    (* Triad 1: Pre-Reflow Soak/Transition Residual Oxygen O2 [ppm] *)
    rO2_Pre_ChA_ppm           : LREAL := 40.0;          (* Pre-Reflow O2 Zirconia analyzer Ch A [ppm] *)
    rO2_Pre_ChB_ppm           : LREAL := 40.0;          (* Pre-Reflow O2 Zirconia analyzer Ch B [ppm] *)
    rO2_Pre_ChC_ppm           : LREAL := 40.0;          (* Pre-Reflow O2 Zirconia analyzer Ch C [ppm] *)
    (* Triad 2: Reflow Peak Zone Residual Oxygen O2 [ppm] *)
    rO2_Peak_ChA_ppm          : LREAL := 35.0;          (* Peak Zone O2 Zirconia analyzer Ch A [ppm] *)
    rO2_Peak_ChB_ppm          : LREAL := 35.0;          (* Peak Zone O2 Zirconia analyzer Ch B [ppm] *)
    rO2_Peak_ChC_ppm          : LREAL := 35.0;          (* Peak Zone O2 Zirconia analyzer Ch C [ppm] *)
    (* Triad 3: Reflow Peak Thermal Zone 12/13 Core Redundant Thermocouples [deg C] *)
    rPeakThermal_ChA_degC     : LREAL := 25.0;          (* Peak Zone 12/13 Core Safety RTD Ch A [deg C] *)
    rPeakThermal_ChB_degC     : LREAL := 25.0;          (* Peak Zone 12/13 Core Safety RTD Ch B [deg C] *)
    rPeakThermal_ChC_degC     : LREAL := 25.0;          (* Peak Zone 12/13 Core Safety RTD Ch C [deg C] *)
    (* Triad 4: Nitrogen N2 Main Supply Header Pressure [Pa] *)
    rN2_Press_ChA_Pa          : LREAL := 550000.0;      (* N2 Supply header pressure transmitter Ch A [Pa] *)
    rN2_Press_ChB_Pa          : LREAL := 550000.0;      (* N2 Supply header pressure transmitter Ch B [Pa] *)
    rN2_Press_ChC_Pa          : LREAL := 550000.0;      (* N2 Supply header pressure transmitter Ch C [Pa] *)

    (* --- Nitrogen Flow Meters, Conveyor Encoders & Flux Exhaust Filtration --- *)
    rN2_TotalFlow_m3_h        : LREAL := 28.0;          (* Total mass flow N2 consumption [m3/h] *)
    rMeshBelt_SpeedFdbk_mm_s  : LREAL := 0.0;           (* Mesh belt high-res encoder speed [mm/s] *)
    rLane1Chain_SpeedFdbk_mm_s: LREAL := 0.0;           (* Lane 1 pin-chain servo encoder speed [mm/s] *)
    rLane2Chain_SpeedFdbk_mm_s: LREAL := 0.0;           (* Lane 2 pin-chain servo encoder speed [mm/s] *)
    rLane1RailWidth_mm        : LREAL := 240.0;         (* Lane 1 motorized rail width position [mm] *)
    rLane2RailWidth_mm        : LREAL := 240.0;         (* Lane 2 motorized rail width position [mm] *)
    rFluxCondenserDeltaP_Pa   : LREAL := 180.0;         (* Flux trap HEPA/demister diff pressure [Pa] *)
    rFluxCondenserTemp_degC   : LREAL := 38.0;          (* Flux cold-trap condensation temp [deg C] *)
    rExhaustHeaderPress_Pa    : LREAL := -120.0;        (* Plant exhaust negative draft pressure [Pa] *)

    (* --- ISO 13849-1 Cat 4 PL e Dual-Channel Safety Inputs --- *)
    bEStop_ChA_OK             : BOOL := TRUE;           (* E-Stop dual-channel loop A (TRUE=Healthy) [-] *)
    bEStop_ChB_OK             : BOOL := TRUE;           (* E-Stop dual-channel loop B (TRUE=Healthy) [-] *)
    bHoodInterlock_ChA_OK     : BOOL := TRUE;           (* Oven clamshell hood lock switch Ch A [-] *)
    bHoodInterlock_ChB_OK     : BOOL := TRUE;           (* Oven clamshell hood lock switch Ch B [-] *)
    bExhaustSafeFlow_ChA_OK   : BOOL := TRUE;           (* N2/Flux exhaust flow switch Ch A [-] *)
    bExhaustSafeFlow_ChB_OK   : BOOL := TRUE;           (* N2/Flux exhaust flow switch Ch B [-] *)
    bHW_OverTemp_ChA_OK       : BOOL := TRUE;           (* Hardware limit controller thermal fuse Ch A [-] *)
    bHW_OverTemp_ChB_OK       : BOOL := TRUE;           (* Hardware limit controller thermal fuse Ch B [-] *)
    bContactor_EDM_Fdbk       : BOOL := FALSE;          (* Main heater K1/K2 contactor NC mirror feedback [-] *)
END_VAR

VAR_OUTPUT
    (* --- Zone 01..16 Top/Bottom SCR Heater & Blower VFD Actuator Commands --- *)
    rZone01_TopHeaterCmd_pct  : LREAL := 0.0;           (* Zone 01 Top SCR heater duty command [%] *)
    rZone01_BotHeaterCmd_pct  : LREAL := 0.0;           (* Zone 01 Bottom SCR heater duty command [%] *)
    rZone01_BlowerCmd_pct     : LREAL := 0.0;           (* Zone 01 Convection blower VFD command [%] *)
    rZone02_TopHeaterCmd_pct  : LREAL := 0.0;           (* Zone 02 Top SCR heater duty command [%] *)
    rZone02_BotHeaterCmd_pct  : LREAL := 0.0;           (* Zone 02 Bottom SCR heater duty command [%] *)
    rZone02_BlowerCmd_pct     : LREAL := 0.0;           (* Zone 02 Convection blower VFD command [%] *)
    rZone03_TopHeaterCmd_pct  : LREAL := 0.0;           (* Zone 03 Top SCR heater duty command [%] *)
    rZone03_BotHeaterCmd_pct  : LREAL := 0.0;           (* Zone 03 Bottom SCR heater duty command [%] *)
    rZone03_BlowerCmd_pct     : LREAL := 0.0;           (* Zone 03 Convection blower VFD command [%] *)
    rZone04_TopHeaterCmd_pct  : LREAL := 0.0;           (* Zone 04 Top SCR heater duty command [%] *)
    rZone04_BotHeaterCmd_pct  : LREAL := 0.0;           (* Zone 04 Bottom SCR heater duty command [%] *)
    rZone04_BlowerCmd_pct     : LREAL := 0.0;           (* Zone 04 Convection blower VFD command [%] *)
    rZone05_TopHeaterCmd_pct  : LREAL := 0.0;           (* Zone 05 Top SCR heater duty command [%] *)
    rZone05_BotHeaterCmd_pct  : LREAL := 0.0;           (* Zone 05 Bottom SCR heater duty command [%] *)
    rZone05_BlowerCmd_pct     : LREAL := 0.0;           (* Zone 05 Convection blower VFD command [%] *)
    rZone06_TopHeaterCmd_pct  : LREAL := 0.0;           (* Zone 06 Top SCR heater duty command [%] *)
    rZone06_BotHeaterCmd_pct  : LREAL := 0.0;           (* Zone 06 Bottom SCR heater duty command [%] *)
    rZone06_BlowerCmd_pct     : LREAL := 0.0;           (* Zone 06 Convection blower VFD command [%] *)
    rZone07_TopHeaterCmd_pct  : LREAL := 0.0;           (* Zone 07 Top SCR heater duty command [%] *)
    rZone07_BotHeaterCmd_pct  : LREAL := 0.0;           (* Zone 07 Bottom SCR heater duty command [%] *)
    rZone07_BlowerCmd_pct     : LREAL := 0.0;           (* Zone 07 Convection blower VFD command [%] *)
    rZone08_TopHeaterCmd_pct  : LREAL := 0.0;           (* Zone 08 Top SCR heater duty command [%] *)
    rZone08_BotHeaterCmd_pct  : LREAL := 0.0;           (* Zone 08 Bottom SCR heater duty command [%] *)
    rZone08_BlowerCmd_pct     : LREAL := 0.0;           (* Zone 08 Convection blower VFD command [%] *)
    rZone09_TopHeaterCmd_pct  : LREAL := 0.0;           (* Zone 09 Top SCR heater duty command [%] *)
    rZone09_BotHeaterCmd_pct  : LREAL := 0.0;           (* Zone 09 Bottom SCR heater duty command [%] *)
    rZone09_BlowerCmd_pct     : LREAL := 0.0;           (* Zone 09 Convection blower VFD command [%] *)
    rZone10_TopHeaterCmd_pct  : LREAL := 0.0;           (* Zone 10 Top SCR heater duty command [%] *)
    rZone10_BotHeaterCmd_pct  : LREAL := 0.0;           (* Zone 10 Bottom SCR heater duty command [%] *)
    rZone10_BlowerCmd_pct     : LREAL := 0.0;           (* Zone 10 Convection blower VFD command [%] *)
    rZone11_TopHeaterCmd_pct  : LREAL := 0.0;           (* Zone 11 Top SCR heater duty command [%] *)
    rZone11_BotHeaterCmd_pct  : LREAL := 0.0;           (* Zone 11 Bottom SCR heater duty command [%] *)
    rZone11_BlowerCmd_pct     : LREAL := 0.0;           (* Zone 11 Convection blower VFD command [%] *)
    rZone12_TopHeaterCmd_pct  : LREAL := 0.0;           (* Zone 12 Top SCR heater duty command [%] *)
    rZone12_BotHeaterCmd_pct  : LREAL := 0.0;           (* Zone 12 Bottom SCR heater duty command [%] *)
    rZone12_BlowerCmd_pct     : LREAL := 0.0;           (* Zone 12 Convection blower VFD command [%] *)
    rZone13_TopHeaterCmd_pct  : LREAL := 0.0;           (* Zone 13 Top SCR heater duty command [%] *)
    rZone13_BotHeaterCmd_pct  : LREAL := 0.0;           (* Zone 13 Bottom SCR heater duty command [%] *)
    rZone13_BlowerCmd_pct     : LREAL := 0.0;           (* Zone 13 Convection blower VFD command [%] *)
    rZone14_TopHeaterCmd_pct  : LREAL := 0.0;           (* Zone 14 Top SCR heater duty command [%] *)
    rZone14_BotHeaterCmd_pct  : LREAL := 0.0;           (* Zone 14 Bottom SCR heater duty command [%] *)
    rZone14_BlowerCmd_pct     : LREAL := 0.0;           (* Zone 14 Convection blower VFD command [%] *)
    rZone15_TopHeaterCmd_pct  : LREAL := 0.0;           (* Zone 15 Top SCR heater duty command [%] *)
    rZone15_BotHeaterCmd_pct  : LREAL := 0.0;           (* Zone 15 Bottom SCR heater duty command [%] *)
    rZone15_BlowerCmd_pct     : LREAL := 0.0;           (* Zone 15 Convection blower VFD command [%] *)
    rZone16_TopHeaterCmd_pct  : LREAL := 0.0;           (* Zone 16 Top SCR heater duty command [%] *)
    rZone16_BotHeaterCmd_pct  : LREAL := 0.0;           (* Zone 16 Bottom SCR heater duty command [%] *)
    rZone16_BlowerCmd_pct     : LREAL := 0.0;           (* Zone 16 Convection blower VFD command [%] *)

    (* --- Cooling Radiator Valves, N2 Inerting Valves & Conveyor Commands --- *)
    rCool1_WaterValveCmd_pct  : LREAL := 0.0;           (* Cooling Zone 1 proportional chilled water valve [%] *)
    rCool2_WaterValveCmd_pct  : LREAL := 0.0;           (* Cooling Zone 2 proportional chilled water valve [%] *)
    rCool1_BlowerCmd_pct      : LREAL := 0.0;           (* Cooling Zone 1 radiator recirculation fan [%] *)
    rCool2_BlowerCmd_pct      : LREAL := 0.0;           (* Cooling Zone 2 radiator recirculation fan [%] *)
    rN2_EntryCurtainCmd_pct   : LREAL := 0.0;           (* N2 Entry gas-curtain proportional valve [%] *)
    rN2_PreheatValveCmd_pct   : LREAL := 0.0;           (* N2 Preheat zone manifold proportional valve [%] *)
    rN2_SoakValveCmd_pct      : LREAL := 0.0;           (* N2 Soak zone manifold proportional valve [%] *)
    rN2_PeakValveCmd_pct      : LREAL := 0.0;           (* N2 Reflow Peak manifold proportional valve [%] *)
    rN2_CoolingValveCmd_pct   : LREAL := 0.0;           (* N2 Cooling exit curtain proportional valve [%] *)
    rN2_TargetFlow_m3_h       : LREAL := 0.0;           (* Total MPC-commanded N2 flow setpoint [m3/h] *)
    rMeshBelt_SpeedCmd_mm_s   : LREAL := 0.0;           (* Mesh belt servo velocity command [mm/s] *)
    rLane1Chain_SpeedCmd_mm_s : LREAL := 0.0;           (* Lane 1 pin-chain servo velocity command [mm/s] *)
    rLane2Chain_SpeedCmd_mm_s : LREAL := 0.0;           (* Lane 2 pin-chain servo velocity command [mm/s] *)
    rFluxBlower_Cmd_pct       : LREAL := 0.0;           (* Flux exhaust extraction damper/VFD command [%] *)

    (* --- Safety Outputs, PackML Status, Real-Time Thermal Profile & SPC --- *)
    bSafetyHeaterEnableOut    : BOOL := FALSE;          (* Cat 4 PL e Dual-Channel Heater Contactor Permit [-] *)
    bSafetyConveyorSTO_OK     : BOOL := FALSE;          (* Cat 4 PL e Conveyor Safe Torque Off Permit [-] *)
    bSafetyN2MainValveOpen    : BOOL := FALSE;          (* Safety N2 Main Supply Solenoid Permit [-] *)
    iPackML_State             : INT := 0;               (* Current 17-state PackML FSM code [0..17] [-] *)
    bReadyForProduction       : BOOL := FALSE;          (* Oven thermally stabilized & O2 < 50 ppm [-] *)
    bSMEMA_BoardAvailableOut  : BOOL := FALSE;          (* SMEMA board ready for downstream AOI [-] *)
    bSMEMA_ReadyToReceiveOut  : BOOL := FALSE;          (* SMEMA oven ready to accept upstream PCB [-] *)
    rVoted_O2_Pre_ppm         : LREAL := 0.0;           (* 2oo3 Voted Pre-Reflow O2 concentration [ppm] *)
    rVoted_O2_Peak_ppm        : LREAL := 0.0;           (* 2oo3 Voted Peak Zone O2 concentration [ppm] *)
    rVoted_PeakTemp_degC      : LREAL := 0.0;           (* 2oo3 Voted Peak Zone core temp [deg C] *)
    rVoted_N2_Press_Pa        : LREAL := 0.0;           (* 2oo3 Voted N2 header pressure [Pa] *)
    rObs_BoardPeakTemp_degC   : LREAL := 0.0;           (* Observed transient board peak solder temp [deg C] *)
    rObs_BoardTAL_s           : LREAL := 0.0;           (* Observed Time Above Liquidus (>217 deg C) [s] *)
    rObs_BoardMaxSlope_degC_s : LREAL := 0.0;           (* Observed max preheat ramp slope [deg C/s] *)
    rTotalPower_kW            : LREAL := 0.0;           (* Instantaneous total electrical heating power [kW] *)
    rEnergyConsumed_kWh       : LREAL := 0.0;           (* Cumulative active thermal energy [kWh] *)
    rN2_Consumed_Nm3          : LREAL := 0.0;           (* Cumulative Nitrogen gas consumed [Nm3] *)
    rSPC_PeakTemp_Mean_degC   : LREAL := 0.0;           (* 50-board rolling mean peak temperature [deg C] *)
    rSPC_PeakTemp_Cpk         : LREAL := 0.0;           (* 50-board rolling Cpk for peak temp [-] *)
    rSPC_TAL_Cpk              : LREAL := 0.0;           (* 50-board rolling Cpk for Time Above Liquidus [-] *)
    rSPC_O2_Cpk               : LREAL := 0.0;           (* 50-board rolling Cpk for Peak O2 < 50 ppm [-] *)
    iActiveAlarmCount         : INT := 0;               (* Total active unacknowledged/present alarms [-] *)
    iHighestAlarmPriority     : INT := 0;               (* Highest active ISA-18.2 alarm priority [1..4] [-] *)
    dwStatusWord0             : DWORD := 16#00000000;   (* 32-bit packed operational & PackML telemetry [-] *)
    dwStatusWord1             : DWORD := 16#00000000;   (* 32-bit packed TMR, MPC & conveyor sync status [-] *)
    dwAlarmWord0              : DWORD := 16#00000000;   (* 32-bit packed Zones 1..16 thermal alarm flags [-] *)
    dwAlarmWord1              : DWORD := 16#00000000;   (* 32-bit packed O2, cooling, flux & drive alarms [-] *)
    dwSafetyWord              : DWORD := 16#00000000;   (* 32-bit packed ISO 13849-1 Cat 4 PL e interlocks [-] *)
    dwDiagWord                : DWORD := 16#00000000;   (* 32-bit packed sensor & SCR diagnostics [-] *)
END_VAR

VAR
    (* --- Timing & Scan Normalization --- *)
    rTs_s                     : LREAL := 0.05;          (* Normalized scan interval [s] *)
    rSysUptime_s              : LREAL := 0.0;           (* Total controller run time [s] *)
    bFirstScanDone            : BOOL := FALSE;          (* Cold-start initialization latch [-] *)
    idx_i                     : INT := 0;               (* General matrix row loop index [-] *)
    idx_j                     : INT := 0;               (* General matrix column loop index [-] *)
    idx_k                     : INT := 0;               (* General horizon/sample loop index [-] *)
    rTmpSum                   : LREAL := 0.0;           (* General math accumulator [-] *)
    rTmpVal                   : LREAL := 0.0;           (* General intermediate scalar [-] *)

    (* --- 8x8 Discrete Cyber-Physical State-Space Matrices (A, B, C, D) --- *)
    (* State Vector x_k [8]:                                                  *)
    (*   x[0]: Preheat Tunnel Air/Shroud Mean Temp [deg C]                    *)
    (*   x[1]: Thermal Soak Tunnel Mean Temp [deg C]                          *)
    (*   x[2]: Reflow Peak Chamber Mean Temp [deg C]                          *)
    (*   x[3]: Active PCB Surface Virtual Coupon Temp [deg C]                 *)
    (*   x[4]: Active PCB Solder Joint Core Liquidus Temp [deg C]             *)
    (*   x[5]: Reflow Peak Chamber Residual O2 Concentration [ppm]            *)
    (*   x[6]: Cooling Zone 1 Gas Exit Temp [deg C]                           *)
    (*   x[7]: Cooling Zone 2 Gas Exit Temp [deg C]                           *)
    (* Control Vector u_k [8]:                                                *)
    (*   u[0]: Preheat Group Heater Power Demand [%]                          *)
    (*   u[1]: Soak Group Heater Power Demand [%]                             *)
    (*   u[2]: Reflow Transition Group Power Demand [%]                       *)
    (*   u[3]: Reflow Peak Group Heater Power Demand [%]                      *)
    (*   u[4]: Cooling Zone 1 Chilled Water Valve [%]                         *)
    (*   u[5]: Cooling Zone 2 Chilled Water Valve [%]                         *)
    (*   u[6]: Inerting N2 Total Purge Flow Demand [m3/h]                     *)
    (*   u[7]: Conveyor Velocity Trim Delta [mm/s]                            *)
    A_Mat                     : ARRAY[0..7, 0..7] OF LREAL; (* 8x8 Discrete State Transition Matrix A [-] *)
    B_Mat                     : ARRAY[0..7, 0..7] OF LREAL; (* 8x8 Discrete Input Coupling Matrix B [-] *)
    C_Mat                     : ARRAY[0..7, 0..7] OF LREAL; (* 8x8 Discrete Output Observation Matrix C [-] *)
    D_Mat                     : ARRAY[0..7, 0..7] OF LREAL; (* 8x8 Direct Feedthrough Matrix D [-] *)
    L_Obs_Gain                : ARRAY[0..7, 0..7] OF LREAL; (* 8x8 Luenberger Observer Gain Matrix L [-] *)
    x_k                       : ARRAY[0..7] OF LREAL;       (* Current estimated state vector x[k] *)
    x_k1                      : ARRAY[0..7] OF LREAL;       (* Propagated state vector x[k+1] *)
    y_hat                     : ARRAY[0..7] OF LREAL;       (* Estimated output vector y_hat[k] *)
    y_meas                    : ARRAY[0..7] OF LREAL;       (* Measured sensor output vector y_meas[k] *)
    y_innov                   : ARRAY[0..7] OF LREAL;       (* Observer innovation (y_meas - y_hat) *)
    u_k                       : ARRAY[0..7] OF LREAL;       (* Active plant control vector u[k] *)
    w_dist                    : ARRAY[0..7] OF LREAL;       (* Thermal load & ambient disturbance vector *)

    (* --- Unrolled Receding-Horizon MPC (N=8) Quadratic Matrices & Vectors --- *)
    N_MPC_HORIZON             : INT := 8;                   (* Receding prediction horizon steps N=8 [-] *)
    Q_Mat                     : ARRAY[0..7, 0..7] OF LREAL; (* 8x8 State Tracking Penalty Matrix Q [-] *)
    R_Mat                     : ARRAY[0..7, 0..7] OF LREAL; (* 8x8 Control Effort Penalty Matrix R [-] *)
    P_Mat                     : ARRAY[0..7, 0..7] OF LREAL; (* 8x8 Terminal Cost Riccati Matrix P [-] *)
    x_ref                     : ARRAY[0..7] OF LREAL;       (* MPC target reference state vector *)
    u_ref                     : ARRAY[0..7] OF LREAL;       (* MPC steady-state control reference *)
    x_pred                    : ARRAY[0..8, 0..7] OF LREAL; (* Unrolled predicted states k=0..8 *)
    u_pred                    : ARRAY[0..7, 0..7] OF LREAL; (* Unrolled control sequence k=0..7 *)
    u_prev_step               : ARRAY[0..7] OF LREAL;       (* Previous cycle control for slew clamp *)
    lambda_costate            : ARRAY[0..8, 0..7] OF LREAL; (* Backward adjoint costates k=0..8 *)
    grad_u                    : ARRAY[0..7, 0..7] OF LREAL; (* Unrolled objective gradient dJ/du *)
    u_min_lim                 : ARRAY[0..7] OF LREAL;       (* Control lower box bounds *)
    u_max_lim                 : ARRAY[0..7] OF LREAL;       (* Control upper box bounds *)
    du_slew_lim               : ARRAY[0..7] OF LREAL;       (* Control slew rate limit per cycle *)
    rMPC_StepSize             : LREAL := 0.018;         (* Projected Gradient Descent step alpha [-] *)
    rMPC_TotalCost_J          : LREAL := 0.0;           (* Evaluated receding horizon cost J [-] *)
    rMPC_StageCost            : LREAL := 0.0;           (* Stage cost accumulator [-] *)
    rMPC_TerminalCost         : LREAL := 0.0;           (* Terminal cost accumulator [-] *)
    rMPC_GradNorm             : LREAL := 0.0;           (* Euclidean norm of gradient vector [-] *)

    (* --- 4x 2oo3 Triple Modular Redundancy (TMR) Voting Structures --- *)
    (* TMR Triad: Pre-Reflow O2 [ppm] *)
    rTMR_O2_Pre_Tol           : LREAL := 5.0;        (* Max allowable channel deviation [ppm] *)
    rTMR_O2_Pre_DiscLimit_ms  : LREAL := 500.0;      (* Discrepancy debounce limit [ms] *)
    rTMR_O2_Pre_SafeDef       : LREAL := 40.0;  (* Fail-safe default value [ppm] *)
    rTMR_O2_Pre_DiscAB_ms     : LREAL := 0.0;         (* ChA-ChB discrepancy timer [ms] *)
    rTMR_O2_Pre_DiscBC_ms     : LREAL := 0.0;         (* ChB-ChC discrepancy timer [ms] *)
    rTMR_O2_Pre_DiscAC_ms     : LREAL := 0.0;         (* ChA-ChC discrepancy timer [ms] *)
    bTMR_O2_Pre_ChA_Fault     : BOOL := FALSE;        (* ChA isolated/faulted flag [-] *)
    bTMR_O2_Pre_ChB_Fault     : BOOL := FALSE;        (* ChB isolated/faulted flag [-] *)
    bTMR_O2_Pre_ChC_Fault     : BOOL := FALSE;        (* ChC isolated/faulted flag [-] *)
    bTMR_O2_Pre_Degraded      : BOOL := FALSE;        (* Operating in 1oo2 degraded mode [-] *)
    bTMR_O2_Pre_Tripped       : BOOL := FALSE;        (* 2+ channels failed: TMR fault [-] *)
    iTMR_O2_Pre_Mode          : INT := 3;             (* Active channels count [3=2oo3,2=1oo2,0=Fail] [-] *)
    rTMR_O2_Pre_LastGood      : LREAL := 40.0;  (* Bumpless hold last valid output [ppm] *)
    (* TMR Triad: Peak Zone O2 [ppm] *)
    rTMR_O2_Peak_Tol           : LREAL := 5.0;        (* Max allowable channel deviation [ppm] *)
    rTMR_O2_Peak_DiscLimit_ms  : LREAL := 500.0;      (* Discrepancy debounce limit [ms] *)
    rTMR_O2_Peak_SafeDef       : LREAL := 35.0;  (* Fail-safe default value [ppm] *)
    rTMR_O2_Peak_DiscAB_ms     : LREAL := 0.0;         (* ChA-ChB discrepancy timer [ms] *)
    rTMR_O2_Peak_DiscBC_ms     : LREAL := 0.0;         (* ChB-ChC discrepancy timer [ms] *)
    rTMR_O2_Peak_DiscAC_ms     : LREAL := 0.0;         (* ChA-ChC discrepancy timer [ms] *)
    bTMR_O2_Peak_ChA_Fault     : BOOL := FALSE;        (* ChA isolated/faulted flag [-] *)
    bTMR_O2_Peak_ChB_Fault     : BOOL := FALSE;        (* ChB isolated/faulted flag [-] *)
    bTMR_O2_Peak_ChC_Fault     : BOOL := FALSE;        (* ChC isolated/faulted flag [-] *)
    bTMR_O2_Peak_Degraded      : BOOL := FALSE;        (* Operating in 1oo2 degraded mode [-] *)
    bTMR_O2_Peak_Tripped       : BOOL := FALSE;        (* 2+ channels failed: TMR fault [-] *)
    iTMR_O2_Peak_Mode          : INT := 3;             (* Active channels count [3=2oo3,2=1oo2,0=Fail] [-] *)
    rTMR_O2_Peak_LastGood      : LREAL := 35.0;  (* Bumpless hold last valid output [ppm] *)
    (* TMR Triad: Peak Zone Thermal [deg C] *)
    rTMR_PeakTemp_Tol           : LREAL := 4.0;        (* Max allowable channel deviation [deg C] *)
    rTMR_PeakTemp_DiscLimit_ms  : LREAL := 500.0;      (* Discrepancy debounce limit [ms] *)
    rTMR_PeakTemp_SafeDef       : LREAL := 25.0;  (* Fail-safe default value [deg C] *)
    rTMR_PeakTemp_DiscAB_ms     : LREAL := 0.0;         (* ChA-ChB discrepancy timer [ms] *)
    rTMR_PeakTemp_DiscBC_ms     : LREAL := 0.0;         (* ChB-ChC discrepancy timer [ms] *)
    rTMR_PeakTemp_DiscAC_ms     : LREAL := 0.0;         (* ChA-ChC discrepancy timer [ms] *)
    bTMR_PeakTemp_ChA_Fault     : BOOL := FALSE;        (* ChA isolated/faulted flag [-] *)
    bTMR_PeakTemp_ChB_Fault     : BOOL := FALSE;        (* ChB isolated/faulted flag [-] *)
    bTMR_PeakTemp_ChC_Fault     : BOOL := FALSE;        (* ChC isolated/faulted flag [-] *)
    bTMR_PeakTemp_Degraded      : BOOL := FALSE;        (* Operating in 1oo2 degraded mode [-] *)
    bTMR_PeakTemp_Tripped       : BOOL := FALSE;        (* 2+ channels failed: TMR fault [-] *)
    iTMR_PeakTemp_Mode          : INT := 3;             (* Active channels count [3=2oo3,2=1oo2,0=Fail] [-] *)
    rTMR_PeakTemp_LastGood      : LREAL := 25.0;  (* Bumpless hold last valid output [deg C] *)
    (* TMR Triad: N2 Header Pressure [Pa] *)
    rTMR_N2_Press_Tol           : LREAL := 25000.0;        (* Max allowable channel deviation [Pa] *)
    rTMR_N2_Press_DiscLimit_ms  : LREAL := 500.0;      (* Discrepancy debounce limit [ms] *)
    rTMR_N2_Press_SafeDef       : LREAL := 550000.0;  (* Fail-safe default value [Pa] *)
    rTMR_N2_Press_DiscAB_ms     : LREAL := 0.0;         (* ChA-ChB discrepancy timer [ms] *)
    rTMR_N2_Press_DiscBC_ms     : LREAL := 0.0;         (* ChB-ChC discrepancy timer [ms] *)
    rTMR_N2_Press_DiscAC_ms     : LREAL := 0.0;         (* ChA-ChC discrepancy timer [ms] *)
    bTMR_N2_Press_ChA_Fault     : BOOL := FALSE;        (* ChA isolated/faulted flag [-] *)
    bTMR_N2_Press_ChB_Fault     : BOOL := FALSE;        (* ChB isolated/faulted flag [-] *)
    bTMR_N2_Press_ChC_Fault     : BOOL := FALSE;        (* ChC isolated/faulted flag [-] *)
    bTMR_N2_Press_Degraded      : BOOL := FALSE;        (* Operating in 1oo2 degraded mode [-] *)
    bTMR_N2_Press_Tripped       : BOOL := FALSE;        (* 2+ channels failed: TMR fault [-] *)
    iTMR_N2_Press_Mode          : INT := 3;             (* Active channels count [3=2oo3,2=1oo2,0=Fail] [-] *)
    rTMR_N2_Press_LastGood      : LREAL := 550000.0;  (* Bumpless hold last valid output [Pa] *)

    (* --- 32 Independent Zone Heating PIDs (Zones 01..16 Top & Bottom) --- *)
    rPID_Z01_Top_Kp        : LREAL := 3.2;           (* Zone 01 Top proportional gain [%/deg C] *)
    rPID_Z01_Top_Ki        : LREAL := 0.14;          (* Zone 01 Top integral gain [%/deg C*s] *)
    rPID_Z01_Top_Kd        : LREAL := 1.8;           (* Zone 01 Top derivative gain [%/deg C/s] *)
    rPID_Z01_Top_Int       : LREAL := 0.0;           (* Zone 01 Top integral accumulator [%] *)
    rPID_Z01_Top_PrevPV    : LREAL := 25.0;          (* Zone 01 Top previous PV [deg C] *)
    rPID_Z01_Top_D_Filt    : LREAL := 0.0;           (* Zone 01 Top filtered derivative [deg C/s] *)
    rPID_Z01_Top_FF        : LREAL := 0.0;           (* Zone 01 Top board load feedforward [%] *)
    rPID_Z01_Top_Out       : LREAL := 0.0;           (* Zone 01 Top PID command output [%] *)
    rZone01_Top_Filt_degC  : LREAL := 25.0;          (* Zone 01 Top PT1 filtered temp [deg C] *)
    bZone01_Top_SensorFlt  : BOOL := FALSE;          (* Zone 01 Top open/short TC fault [-] *)
    bZone01_Top_SCR_Flt    : BOOL := FALSE;          (* Zone 01 Top SCR open/overcurrent fault [-] *)
    rPID_Z01_Bot_Kp        : LREAL := 3.2;           (* Zone 01 Bot proportional gain [%/deg C] *)
    rPID_Z01_Bot_Ki        : LREAL := 0.14;          (* Zone 01 Bot integral gain [%/deg C*s] *)
    rPID_Z01_Bot_Kd        : LREAL := 1.8;           (* Zone 01 Bot derivative gain [%/deg C/s] *)
    rPID_Z01_Bot_Int       : LREAL := 0.0;           (* Zone 01 Bot integral accumulator [%] *)
    rPID_Z01_Bot_PrevPV    : LREAL := 25.0;          (* Zone 01 Bot previous PV [deg C] *)
    rPID_Z01_Bot_D_Filt    : LREAL := 0.0;           (* Zone 01 Bot filtered derivative [deg C/s] *)
    rPID_Z01_Bot_FF        : LREAL := 0.0;           (* Zone 01 Bot board load feedforward [%] *)
    rPID_Z01_Bot_Out       : LREAL := 0.0;           (* Zone 01 Bot PID command output [%] *)
    rZone01_Bot_Filt_degC  : LREAL := 25.0;          (* Zone 01 Bot PT1 filtered temp [deg C] *)
    bZone01_Bot_SensorFlt  : BOOL := FALSE;          (* Zone 01 Bot open/short TC fault [-] *)
    bZone01_Bot_SCR_Flt    : BOOL := FALSE;          (* Zone 01 Bot SCR open/overcurrent fault [-] *)
    rPID_Z02_Top_Kp        : LREAL := 3.2;           (* Zone 02 Top proportional gain [%/deg C] *)
    rPID_Z02_Top_Ki        : LREAL := 0.14;          (* Zone 02 Top integral gain [%/deg C*s] *)
    rPID_Z02_Top_Kd        : LREAL := 1.8;           (* Zone 02 Top derivative gain [%/deg C/s] *)
    rPID_Z02_Top_Int       : LREAL := 0.0;           (* Zone 02 Top integral accumulator [%] *)
    rPID_Z02_Top_PrevPV    : LREAL := 25.0;          (* Zone 02 Top previous PV [deg C] *)
    rPID_Z02_Top_D_Filt    : LREAL := 0.0;           (* Zone 02 Top filtered derivative [deg C/s] *)
    rPID_Z02_Top_FF        : LREAL := 0.0;           (* Zone 02 Top board load feedforward [%] *)
    rPID_Z02_Top_Out       : LREAL := 0.0;           (* Zone 02 Top PID command output [%] *)
    rZone02_Top_Filt_degC  : LREAL := 25.0;          (* Zone 02 Top PT1 filtered temp [deg C] *)
    bZone02_Top_SensorFlt  : BOOL := FALSE;          (* Zone 02 Top open/short TC fault [-] *)
    bZone02_Top_SCR_Flt    : BOOL := FALSE;          (* Zone 02 Top SCR open/overcurrent fault [-] *)
    rPID_Z02_Bot_Kp        : LREAL := 3.2;           (* Zone 02 Bot proportional gain [%/deg C] *)
    rPID_Z02_Bot_Ki        : LREAL := 0.14;          (* Zone 02 Bot integral gain [%/deg C*s] *)
    rPID_Z02_Bot_Kd        : LREAL := 1.8;           (* Zone 02 Bot derivative gain [%/deg C/s] *)
    rPID_Z02_Bot_Int       : LREAL := 0.0;           (* Zone 02 Bot integral accumulator [%] *)
    rPID_Z02_Bot_PrevPV    : LREAL := 25.0;          (* Zone 02 Bot previous PV [deg C] *)
    rPID_Z02_Bot_D_Filt    : LREAL := 0.0;           (* Zone 02 Bot filtered derivative [deg C/s] *)
    rPID_Z02_Bot_FF        : LREAL := 0.0;           (* Zone 02 Bot board load feedforward [%] *)
    rPID_Z02_Bot_Out       : LREAL := 0.0;           (* Zone 02 Bot PID command output [%] *)
    rZone02_Bot_Filt_degC  : LREAL := 25.0;          (* Zone 02 Bot PT1 filtered temp [deg C] *)
    bZone02_Bot_SensorFlt  : BOOL := FALSE;          (* Zone 02 Bot open/short TC fault [-] *)
    bZone02_Bot_SCR_Flt    : BOOL := FALSE;          (* Zone 02 Bot SCR open/overcurrent fault [-] *)
    rPID_Z03_Top_Kp        : LREAL := 3.2;           (* Zone 03 Top proportional gain [%/deg C] *)
    rPID_Z03_Top_Ki        : LREAL := 0.14;          (* Zone 03 Top integral gain [%/deg C*s] *)
    rPID_Z03_Top_Kd        : LREAL := 1.8;           (* Zone 03 Top derivative gain [%/deg C/s] *)
    rPID_Z03_Top_Int       : LREAL := 0.0;           (* Zone 03 Top integral accumulator [%] *)
    rPID_Z03_Top_PrevPV    : LREAL := 25.0;          (* Zone 03 Top previous PV [deg C] *)
    rPID_Z03_Top_D_Filt    : LREAL := 0.0;           (* Zone 03 Top filtered derivative [deg C/s] *)
    rPID_Z03_Top_FF        : LREAL := 0.0;           (* Zone 03 Top board load feedforward [%] *)
    rPID_Z03_Top_Out       : LREAL := 0.0;           (* Zone 03 Top PID command output [%] *)
    rZone03_Top_Filt_degC  : LREAL := 25.0;          (* Zone 03 Top PT1 filtered temp [deg C] *)
    bZone03_Top_SensorFlt  : BOOL := FALSE;          (* Zone 03 Top open/short TC fault [-] *)
    bZone03_Top_SCR_Flt    : BOOL := FALSE;          (* Zone 03 Top SCR open/overcurrent fault [-] *)
    rPID_Z03_Bot_Kp        : LREAL := 3.2;           (* Zone 03 Bot proportional gain [%/deg C] *)
    rPID_Z03_Bot_Ki        : LREAL := 0.14;          (* Zone 03 Bot integral gain [%/deg C*s] *)
    rPID_Z03_Bot_Kd        : LREAL := 1.8;           (* Zone 03 Bot derivative gain [%/deg C/s] *)
    rPID_Z03_Bot_Int       : LREAL := 0.0;           (* Zone 03 Bot integral accumulator [%] *)
    rPID_Z03_Bot_PrevPV    : LREAL := 25.0;          (* Zone 03 Bot previous PV [deg C] *)
    rPID_Z03_Bot_D_Filt    : LREAL := 0.0;           (* Zone 03 Bot filtered derivative [deg C/s] *)
    rPID_Z03_Bot_FF        : LREAL := 0.0;           (* Zone 03 Bot board load feedforward [%] *)
    rPID_Z03_Bot_Out       : LREAL := 0.0;           (* Zone 03 Bot PID command output [%] *)
    rZone03_Bot_Filt_degC  : LREAL := 25.0;          (* Zone 03 Bot PT1 filtered temp [deg C] *)
    bZone03_Bot_SensorFlt  : BOOL := FALSE;          (* Zone 03 Bot open/short TC fault [-] *)
    bZone03_Bot_SCR_Flt    : BOOL := FALSE;          (* Zone 03 Bot SCR open/overcurrent fault [-] *)
    rPID_Z04_Top_Kp        : LREAL := 3.2;           (* Zone 04 Top proportional gain [%/deg C] *)
    rPID_Z04_Top_Ki        : LREAL := 0.14;          (* Zone 04 Top integral gain [%/deg C*s] *)
    rPID_Z04_Top_Kd        : LREAL := 1.8;           (* Zone 04 Top derivative gain [%/deg C/s] *)
    rPID_Z04_Top_Int       : LREAL := 0.0;           (* Zone 04 Top integral accumulator [%] *)
    rPID_Z04_Top_PrevPV    : LREAL := 25.0;          (* Zone 04 Top previous PV [deg C] *)
    rPID_Z04_Top_D_Filt    : LREAL := 0.0;           (* Zone 04 Top filtered derivative [deg C/s] *)
    rPID_Z04_Top_FF        : LREAL := 0.0;           (* Zone 04 Top board load feedforward [%] *)
    rPID_Z04_Top_Out       : LREAL := 0.0;           (* Zone 04 Top PID command output [%] *)
    rZone04_Top_Filt_degC  : LREAL := 25.0;          (* Zone 04 Top PT1 filtered temp [deg C] *)
    bZone04_Top_SensorFlt  : BOOL := FALSE;          (* Zone 04 Top open/short TC fault [-] *)
    bZone04_Top_SCR_Flt    : BOOL := FALSE;          (* Zone 04 Top SCR open/overcurrent fault [-] *)
    rPID_Z04_Bot_Kp        : LREAL := 3.2;           (* Zone 04 Bot proportional gain [%/deg C] *)
    rPID_Z04_Bot_Ki        : LREAL := 0.14;          (* Zone 04 Bot integral gain [%/deg C*s] *)
    rPID_Z04_Bot_Kd        : LREAL := 1.8;           (* Zone 04 Bot derivative gain [%/deg C/s] *)
    rPID_Z04_Bot_Int       : LREAL := 0.0;           (* Zone 04 Bot integral accumulator [%] *)
    rPID_Z04_Bot_PrevPV    : LREAL := 25.0;          (* Zone 04 Bot previous PV [deg C] *)
    rPID_Z04_Bot_D_Filt    : LREAL := 0.0;           (* Zone 04 Bot filtered derivative [deg C/s] *)
    rPID_Z04_Bot_FF        : LREAL := 0.0;           (* Zone 04 Bot board load feedforward [%] *)
    rPID_Z04_Bot_Out       : LREAL := 0.0;           (* Zone 04 Bot PID command output [%] *)
    rZone04_Bot_Filt_degC  : LREAL := 25.0;          (* Zone 04 Bot PT1 filtered temp [deg C] *)
    bZone04_Bot_SensorFlt  : BOOL := FALSE;          (* Zone 04 Bot open/short TC fault [-] *)
    bZone04_Bot_SCR_Flt    : BOOL := FALSE;          (* Zone 04 Bot SCR open/overcurrent fault [-] *)
    rPID_Z05_Top_Kp        : LREAL := 3.2;           (* Zone 05 Top proportional gain [%/deg C] *)
    rPID_Z05_Top_Ki        : LREAL := 0.14;          (* Zone 05 Top integral gain [%/deg C*s] *)
    rPID_Z05_Top_Kd        : LREAL := 1.8;           (* Zone 05 Top derivative gain [%/deg C/s] *)
    rPID_Z05_Top_Int       : LREAL := 0.0;           (* Zone 05 Top integral accumulator [%] *)
    rPID_Z05_Top_PrevPV    : LREAL := 25.0;          (* Zone 05 Top previous PV [deg C] *)
    rPID_Z05_Top_D_Filt    : LREAL := 0.0;           (* Zone 05 Top filtered derivative [deg C/s] *)
    rPID_Z05_Top_FF        : LREAL := 0.0;           (* Zone 05 Top board load feedforward [%] *)
    rPID_Z05_Top_Out       : LREAL := 0.0;           (* Zone 05 Top PID command output [%] *)
    rZone05_Top_Filt_degC  : LREAL := 25.0;          (* Zone 05 Top PT1 filtered temp [deg C] *)
    bZone05_Top_SensorFlt  : BOOL := FALSE;          (* Zone 05 Top open/short TC fault [-] *)
    bZone05_Top_SCR_Flt    : BOOL := FALSE;          (* Zone 05 Top SCR open/overcurrent fault [-] *)
    rPID_Z05_Bot_Kp        : LREAL := 3.2;           (* Zone 05 Bot proportional gain [%/deg C] *)
    rPID_Z05_Bot_Ki        : LREAL := 0.14;          (* Zone 05 Bot integral gain [%/deg C*s] *)
    rPID_Z05_Bot_Kd        : LREAL := 1.8;           (* Zone 05 Bot derivative gain [%/deg C/s] *)
    rPID_Z05_Bot_Int       : LREAL := 0.0;           (* Zone 05 Bot integral accumulator [%] *)
    rPID_Z05_Bot_PrevPV    : LREAL := 25.0;          (* Zone 05 Bot previous PV [deg C] *)
    rPID_Z05_Bot_D_Filt    : LREAL := 0.0;           (* Zone 05 Bot filtered derivative [deg C/s] *)
    rPID_Z05_Bot_FF        : LREAL := 0.0;           (* Zone 05 Bot board load feedforward [%] *)
    rPID_Z05_Bot_Out       : LREAL := 0.0;           (* Zone 05 Bot PID command output [%] *)
    rZone05_Bot_Filt_degC  : LREAL := 25.0;          (* Zone 05 Bot PT1 filtered temp [deg C] *)
    bZone05_Bot_SensorFlt  : BOOL := FALSE;          (* Zone 05 Bot open/short TC fault [-] *)
    bZone05_Bot_SCR_Flt    : BOOL := FALSE;          (* Zone 05 Bot SCR open/overcurrent fault [-] *)
    rPID_Z06_Top_Kp        : LREAL := 3.2;           (* Zone 06 Top proportional gain [%/deg C] *)
    rPID_Z06_Top_Ki        : LREAL := 0.14;          (* Zone 06 Top integral gain [%/deg C*s] *)
    rPID_Z06_Top_Kd        : LREAL := 1.8;           (* Zone 06 Top derivative gain [%/deg C/s] *)
    rPID_Z06_Top_Int       : LREAL := 0.0;           (* Zone 06 Top integral accumulator [%] *)
    rPID_Z06_Top_PrevPV    : LREAL := 25.0;          (* Zone 06 Top previous PV [deg C] *)
    rPID_Z06_Top_D_Filt    : LREAL := 0.0;           (* Zone 06 Top filtered derivative [deg C/s] *)
    rPID_Z06_Top_FF        : LREAL := 0.0;           (* Zone 06 Top board load feedforward [%] *)
    rPID_Z06_Top_Out       : LREAL := 0.0;           (* Zone 06 Top PID command output [%] *)
    rZone06_Top_Filt_degC  : LREAL := 25.0;          (* Zone 06 Top PT1 filtered temp [deg C] *)
    bZone06_Top_SensorFlt  : BOOL := FALSE;          (* Zone 06 Top open/short TC fault [-] *)
    bZone06_Top_SCR_Flt    : BOOL := FALSE;          (* Zone 06 Top SCR open/overcurrent fault [-] *)
    rPID_Z06_Bot_Kp        : LREAL := 3.2;           (* Zone 06 Bot proportional gain [%/deg C] *)
    rPID_Z06_Bot_Ki        : LREAL := 0.14;          (* Zone 06 Bot integral gain [%/deg C*s] *)
    rPID_Z06_Bot_Kd        : LREAL := 1.8;           (* Zone 06 Bot derivative gain [%/deg C/s] *)
    rPID_Z06_Bot_Int       : LREAL := 0.0;           (* Zone 06 Bot integral accumulator [%] *)
    rPID_Z06_Bot_PrevPV    : LREAL := 25.0;          (* Zone 06 Bot previous PV [deg C] *)
    rPID_Z06_Bot_D_Filt    : LREAL := 0.0;           (* Zone 06 Bot filtered derivative [deg C/s] *)
    rPID_Z06_Bot_FF        : LREAL := 0.0;           (* Zone 06 Bot board load feedforward [%] *)
    rPID_Z06_Bot_Out       : LREAL := 0.0;           (* Zone 06 Bot PID command output [%] *)
    rZone06_Bot_Filt_degC  : LREAL := 25.0;          (* Zone 06 Bot PT1 filtered temp [deg C] *)
    bZone06_Bot_SensorFlt  : BOOL := FALSE;          (* Zone 06 Bot open/short TC fault [-] *)
    bZone06_Bot_SCR_Flt    : BOOL := FALSE;          (* Zone 06 Bot SCR open/overcurrent fault [-] *)
    rPID_Z07_Top_Kp        : LREAL := 3.2;           (* Zone 07 Top proportional gain [%/deg C] *)
    rPID_Z07_Top_Ki        : LREAL := 0.14;          (* Zone 07 Top integral gain [%/deg C*s] *)
    rPID_Z07_Top_Kd        : LREAL := 1.8;           (* Zone 07 Top derivative gain [%/deg C/s] *)
    rPID_Z07_Top_Int       : LREAL := 0.0;           (* Zone 07 Top integral accumulator [%] *)
    rPID_Z07_Top_PrevPV    : LREAL := 25.0;          (* Zone 07 Top previous PV [deg C] *)
    rPID_Z07_Top_D_Filt    : LREAL := 0.0;           (* Zone 07 Top filtered derivative [deg C/s] *)
    rPID_Z07_Top_FF        : LREAL := 0.0;           (* Zone 07 Top board load feedforward [%] *)
    rPID_Z07_Top_Out       : LREAL := 0.0;           (* Zone 07 Top PID command output [%] *)
    rZone07_Top_Filt_degC  : LREAL := 25.0;          (* Zone 07 Top PT1 filtered temp [deg C] *)
    bZone07_Top_SensorFlt  : BOOL := FALSE;          (* Zone 07 Top open/short TC fault [-] *)
    bZone07_Top_SCR_Flt    : BOOL := FALSE;          (* Zone 07 Top SCR open/overcurrent fault [-] *)
    rPID_Z07_Bot_Kp        : LREAL := 3.2;           (* Zone 07 Bot proportional gain [%/deg C] *)
    rPID_Z07_Bot_Ki        : LREAL := 0.14;          (* Zone 07 Bot integral gain [%/deg C*s] *)
    rPID_Z07_Bot_Kd        : LREAL := 1.8;           (* Zone 07 Bot derivative gain [%/deg C/s] *)
    rPID_Z07_Bot_Int       : LREAL := 0.0;           (* Zone 07 Bot integral accumulator [%] *)
    rPID_Z07_Bot_PrevPV    : LREAL := 25.0;          (* Zone 07 Bot previous PV [deg C] *)
    rPID_Z07_Bot_D_Filt    : LREAL := 0.0;           (* Zone 07 Bot filtered derivative [deg C/s] *)
    rPID_Z07_Bot_FF        : LREAL := 0.0;           (* Zone 07 Bot board load feedforward [%] *)
    rPID_Z07_Bot_Out       : LREAL := 0.0;           (* Zone 07 Bot PID command output [%] *)
    rZone07_Bot_Filt_degC  : LREAL := 25.0;          (* Zone 07 Bot PT1 filtered temp [deg C] *)
    bZone07_Bot_SensorFlt  : BOOL := FALSE;          (* Zone 07 Bot open/short TC fault [-] *)
    bZone07_Bot_SCR_Flt    : BOOL := FALSE;          (* Zone 07 Bot SCR open/overcurrent fault [-] *)
    rPID_Z08_Top_Kp        : LREAL := 3.2;           (* Zone 08 Top proportional gain [%/deg C] *)
    rPID_Z08_Top_Ki        : LREAL := 0.14;          (* Zone 08 Top integral gain [%/deg C*s] *)
    rPID_Z08_Top_Kd        : LREAL := 1.8;           (* Zone 08 Top derivative gain [%/deg C/s] *)
    rPID_Z08_Top_Int       : LREAL := 0.0;           (* Zone 08 Top integral accumulator [%] *)
    rPID_Z08_Top_PrevPV    : LREAL := 25.0;          (* Zone 08 Top previous PV [deg C] *)
    rPID_Z08_Top_D_Filt    : LREAL := 0.0;           (* Zone 08 Top filtered derivative [deg C/s] *)
    rPID_Z08_Top_FF        : LREAL := 0.0;           (* Zone 08 Top board load feedforward [%] *)
    rPID_Z08_Top_Out       : LREAL := 0.0;           (* Zone 08 Top PID command output [%] *)
    rZone08_Top_Filt_degC  : LREAL := 25.0;          (* Zone 08 Top PT1 filtered temp [deg C] *)
    bZone08_Top_SensorFlt  : BOOL := FALSE;          (* Zone 08 Top open/short TC fault [-] *)
    bZone08_Top_SCR_Flt    : BOOL := FALSE;          (* Zone 08 Top SCR open/overcurrent fault [-] *)
    rPID_Z08_Bot_Kp        : LREAL := 3.2;           (* Zone 08 Bot proportional gain [%/deg C] *)
    rPID_Z08_Bot_Ki        : LREAL := 0.14;          (* Zone 08 Bot integral gain [%/deg C*s] *)
    rPID_Z08_Bot_Kd        : LREAL := 1.8;           (* Zone 08 Bot derivative gain [%/deg C/s] *)
    rPID_Z08_Bot_Int       : LREAL := 0.0;           (* Zone 08 Bot integral accumulator [%] *)
    rPID_Z08_Bot_PrevPV    : LREAL := 25.0;          (* Zone 08 Bot previous PV [deg C] *)
    rPID_Z08_Bot_D_Filt    : LREAL := 0.0;           (* Zone 08 Bot filtered derivative [deg C/s] *)
    rPID_Z08_Bot_FF        : LREAL := 0.0;           (* Zone 08 Bot board load feedforward [%] *)
    rPID_Z08_Bot_Out       : LREAL := 0.0;           (* Zone 08 Bot PID command output [%] *)
    rZone08_Bot_Filt_degC  : LREAL := 25.0;          (* Zone 08 Bot PT1 filtered temp [deg C] *)
    bZone08_Bot_SensorFlt  : BOOL := FALSE;          (* Zone 08 Bot open/short TC fault [-] *)
    bZone08_Bot_SCR_Flt    : BOOL := FALSE;          (* Zone 08 Bot SCR open/overcurrent fault [-] *)
    rPID_Z09_Top_Kp        : LREAL := 3.2;           (* Zone 09 Top proportional gain [%/deg C] *)
    rPID_Z09_Top_Ki        : LREAL := 0.14;          (* Zone 09 Top integral gain [%/deg C*s] *)
    rPID_Z09_Top_Kd        : LREAL := 1.8;           (* Zone 09 Top derivative gain [%/deg C/s] *)
    rPID_Z09_Top_Int       : LREAL := 0.0;           (* Zone 09 Top integral accumulator [%] *)
    rPID_Z09_Top_PrevPV    : LREAL := 25.0;          (* Zone 09 Top previous PV [deg C] *)
    rPID_Z09_Top_D_Filt    : LREAL := 0.0;           (* Zone 09 Top filtered derivative [deg C/s] *)
    rPID_Z09_Top_FF        : LREAL := 0.0;           (* Zone 09 Top board load feedforward [%] *)
    rPID_Z09_Top_Out       : LREAL := 0.0;           (* Zone 09 Top PID command output [%] *)
    rZone09_Top_Filt_degC  : LREAL := 25.0;          (* Zone 09 Top PT1 filtered temp [deg C] *)
    bZone09_Top_SensorFlt  : BOOL := FALSE;          (* Zone 09 Top open/short TC fault [-] *)
    bZone09_Top_SCR_Flt    : BOOL := FALSE;          (* Zone 09 Top SCR open/overcurrent fault [-] *)
    rPID_Z09_Bot_Kp        : LREAL := 3.2;           (* Zone 09 Bot proportional gain [%/deg C] *)
    rPID_Z09_Bot_Ki        : LREAL := 0.14;          (* Zone 09 Bot integral gain [%/deg C*s] *)
    rPID_Z09_Bot_Kd        : LREAL := 1.8;           (* Zone 09 Bot derivative gain [%/deg C/s] *)
    rPID_Z09_Bot_Int       : LREAL := 0.0;           (* Zone 09 Bot integral accumulator [%] *)
    rPID_Z09_Bot_PrevPV    : LREAL := 25.0;          (* Zone 09 Bot previous PV [deg C] *)
    rPID_Z09_Bot_D_Filt    : LREAL := 0.0;           (* Zone 09 Bot filtered derivative [deg C/s] *)
    rPID_Z09_Bot_FF        : LREAL := 0.0;           (* Zone 09 Bot board load feedforward [%] *)
    rPID_Z09_Bot_Out       : LREAL := 0.0;           (* Zone 09 Bot PID command output [%] *)
    rZone09_Bot_Filt_degC  : LREAL := 25.0;          (* Zone 09 Bot PT1 filtered temp [deg C] *)
    bZone09_Bot_SensorFlt  : BOOL := FALSE;          (* Zone 09 Bot open/short TC fault [-] *)
    bZone09_Bot_SCR_Flt    : BOOL := FALSE;          (* Zone 09 Bot SCR open/overcurrent fault [-] *)
    rPID_Z10_Top_Kp        : LREAL := 3.2;           (* Zone 10 Top proportional gain [%/deg C] *)
    rPID_Z10_Top_Ki        : LREAL := 0.14;          (* Zone 10 Top integral gain [%/deg C*s] *)
    rPID_Z10_Top_Kd        : LREAL := 1.8;           (* Zone 10 Top derivative gain [%/deg C/s] *)
    rPID_Z10_Top_Int       : LREAL := 0.0;           (* Zone 10 Top integral accumulator [%] *)
    rPID_Z10_Top_PrevPV    : LREAL := 25.0;          (* Zone 10 Top previous PV [deg C] *)
    rPID_Z10_Top_D_Filt    : LREAL := 0.0;           (* Zone 10 Top filtered derivative [deg C/s] *)
    rPID_Z10_Top_FF        : LREAL := 0.0;           (* Zone 10 Top board load feedforward [%] *)
    rPID_Z10_Top_Out       : LREAL := 0.0;           (* Zone 10 Top PID command output [%] *)
    rZone10_Top_Filt_degC  : LREAL := 25.0;          (* Zone 10 Top PT1 filtered temp [deg C] *)
    bZone10_Top_SensorFlt  : BOOL := FALSE;          (* Zone 10 Top open/short TC fault [-] *)
    bZone10_Top_SCR_Flt    : BOOL := FALSE;          (* Zone 10 Top SCR open/overcurrent fault [-] *)
    rPID_Z10_Bot_Kp        : LREAL := 3.2;           (* Zone 10 Bot proportional gain [%/deg C] *)
    rPID_Z10_Bot_Ki        : LREAL := 0.14;          (* Zone 10 Bot integral gain [%/deg C*s] *)
    rPID_Z10_Bot_Kd        : LREAL := 1.8;           (* Zone 10 Bot derivative gain [%/deg C/s] *)
    rPID_Z10_Bot_Int       : LREAL := 0.0;           (* Zone 10 Bot integral accumulator [%] *)
    rPID_Z10_Bot_PrevPV    : LREAL := 25.0;          (* Zone 10 Bot previous PV [deg C] *)
    rPID_Z10_Bot_D_Filt    : LREAL := 0.0;           (* Zone 10 Bot filtered derivative [deg C/s] *)
    rPID_Z10_Bot_FF        : LREAL := 0.0;           (* Zone 10 Bot board load feedforward [%] *)
    rPID_Z10_Bot_Out       : LREAL := 0.0;           (* Zone 10 Bot PID command output [%] *)
    rZone10_Bot_Filt_degC  : LREAL := 25.0;          (* Zone 10 Bot PT1 filtered temp [deg C] *)
    bZone10_Bot_SensorFlt  : BOOL := FALSE;          (* Zone 10 Bot open/short TC fault [-] *)
    bZone10_Bot_SCR_Flt    : BOOL := FALSE;          (* Zone 10 Bot SCR open/overcurrent fault [-] *)
    rPID_Z11_Top_Kp        : LREAL := 3.2;           (* Zone 11 Top proportional gain [%/deg C] *)
    rPID_Z11_Top_Ki        : LREAL := 0.14;          (* Zone 11 Top integral gain [%/deg C*s] *)
    rPID_Z11_Top_Kd        : LREAL := 1.8;           (* Zone 11 Top derivative gain [%/deg C/s] *)
    rPID_Z11_Top_Int       : LREAL := 0.0;           (* Zone 11 Top integral accumulator [%] *)
    rPID_Z11_Top_PrevPV    : LREAL := 25.0;          (* Zone 11 Top previous PV [deg C] *)
    rPID_Z11_Top_D_Filt    : LREAL := 0.0;           (* Zone 11 Top filtered derivative [deg C/s] *)
    rPID_Z11_Top_FF        : LREAL := 0.0;           (* Zone 11 Top board load feedforward [%] *)
    rPID_Z11_Top_Out       : LREAL := 0.0;           (* Zone 11 Top PID command output [%] *)
    rZone11_Top_Filt_degC  : LREAL := 25.0;          (* Zone 11 Top PT1 filtered temp [deg C] *)
    bZone11_Top_SensorFlt  : BOOL := FALSE;          (* Zone 11 Top open/short TC fault [-] *)
    bZone11_Top_SCR_Flt    : BOOL := FALSE;          (* Zone 11 Top SCR open/overcurrent fault [-] *)
    rPID_Z11_Bot_Kp        : LREAL := 3.2;           (* Zone 11 Bot proportional gain [%/deg C] *)
    rPID_Z11_Bot_Ki        : LREAL := 0.14;          (* Zone 11 Bot integral gain [%/deg C*s] *)
    rPID_Z11_Bot_Kd        : LREAL := 1.8;           (* Zone 11 Bot derivative gain [%/deg C/s] *)
    rPID_Z11_Bot_Int       : LREAL := 0.0;           (* Zone 11 Bot integral accumulator [%] *)
    rPID_Z11_Bot_PrevPV    : LREAL := 25.0;          (* Zone 11 Bot previous PV [deg C] *)
    rPID_Z11_Bot_D_Filt    : LREAL := 0.0;           (* Zone 11 Bot filtered derivative [deg C/s] *)
    rPID_Z11_Bot_FF        : LREAL := 0.0;           (* Zone 11 Bot board load feedforward [%] *)
    rPID_Z11_Bot_Out       : LREAL := 0.0;           (* Zone 11 Bot PID command output [%] *)
    rZone11_Bot_Filt_degC  : LREAL := 25.0;          (* Zone 11 Bot PT1 filtered temp [deg C] *)
    bZone11_Bot_SensorFlt  : BOOL := FALSE;          (* Zone 11 Bot open/short TC fault [-] *)
    bZone11_Bot_SCR_Flt    : BOOL := FALSE;          (* Zone 11 Bot SCR open/overcurrent fault [-] *)
    rPID_Z12_Top_Kp        : LREAL := 3.2;           (* Zone 12 Top proportional gain [%/deg C] *)
    rPID_Z12_Top_Ki        : LREAL := 0.14;          (* Zone 12 Top integral gain [%/deg C*s] *)
    rPID_Z12_Top_Kd        : LREAL := 1.8;           (* Zone 12 Top derivative gain [%/deg C/s] *)
    rPID_Z12_Top_Int       : LREAL := 0.0;           (* Zone 12 Top integral accumulator [%] *)
    rPID_Z12_Top_PrevPV    : LREAL := 25.0;          (* Zone 12 Top previous PV [deg C] *)
    rPID_Z12_Top_D_Filt    : LREAL := 0.0;           (* Zone 12 Top filtered derivative [deg C/s] *)
    rPID_Z12_Top_FF        : LREAL := 0.0;           (* Zone 12 Top board load feedforward [%] *)
    rPID_Z12_Top_Out       : LREAL := 0.0;           (* Zone 12 Top PID command output [%] *)
    rZone12_Top_Filt_degC  : LREAL := 25.0;          (* Zone 12 Top PT1 filtered temp [deg C] *)
    bZone12_Top_SensorFlt  : BOOL := FALSE;          (* Zone 12 Top open/short TC fault [-] *)
    bZone12_Top_SCR_Flt    : BOOL := FALSE;          (* Zone 12 Top SCR open/overcurrent fault [-] *)
    rPID_Z12_Bot_Kp        : LREAL := 3.2;           (* Zone 12 Bot proportional gain [%/deg C] *)
    rPID_Z12_Bot_Ki        : LREAL := 0.14;          (* Zone 12 Bot integral gain [%/deg C*s] *)
    rPID_Z12_Bot_Kd        : LREAL := 1.8;           (* Zone 12 Bot derivative gain [%/deg C/s] *)
    rPID_Z12_Bot_Int       : LREAL := 0.0;           (* Zone 12 Bot integral accumulator [%] *)
    rPID_Z12_Bot_PrevPV    : LREAL := 25.0;          (* Zone 12 Bot previous PV [deg C] *)
    rPID_Z12_Bot_D_Filt    : LREAL := 0.0;           (* Zone 12 Bot filtered derivative [deg C/s] *)
    rPID_Z12_Bot_FF        : LREAL := 0.0;           (* Zone 12 Bot board load feedforward [%] *)
    rPID_Z12_Bot_Out       : LREAL := 0.0;           (* Zone 12 Bot PID command output [%] *)
    rZone12_Bot_Filt_degC  : LREAL := 25.0;          (* Zone 12 Bot PT1 filtered temp [deg C] *)
    bZone12_Bot_SensorFlt  : BOOL := FALSE;          (* Zone 12 Bot open/short TC fault [-] *)
    bZone12_Bot_SCR_Flt    : BOOL := FALSE;          (* Zone 12 Bot SCR open/overcurrent fault [-] *)
    rPID_Z13_Top_Kp        : LREAL := 3.2;           (* Zone 13 Top proportional gain [%/deg C] *)
    rPID_Z13_Top_Ki        : LREAL := 0.14;          (* Zone 13 Top integral gain [%/deg C*s] *)
    rPID_Z13_Top_Kd        : LREAL := 1.8;           (* Zone 13 Top derivative gain [%/deg C/s] *)
    rPID_Z13_Top_Int       : LREAL := 0.0;           (* Zone 13 Top integral accumulator [%] *)
    rPID_Z13_Top_PrevPV    : LREAL := 25.0;          (* Zone 13 Top previous PV [deg C] *)
    rPID_Z13_Top_D_Filt    : LREAL := 0.0;           (* Zone 13 Top filtered derivative [deg C/s] *)
    rPID_Z13_Top_FF        : LREAL := 0.0;           (* Zone 13 Top board load feedforward [%] *)
    rPID_Z13_Top_Out       : LREAL := 0.0;           (* Zone 13 Top PID command output [%] *)
    rZone13_Top_Filt_degC  : LREAL := 25.0;          (* Zone 13 Top PT1 filtered temp [deg C] *)
    bZone13_Top_SensorFlt  : BOOL := FALSE;          (* Zone 13 Top open/short TC fault [-] *)
    bZone13_Top_SCR_Flt    : BOOL := FALSE;          (* Zone 13 Top SCR open/overcurrent fault [-] *)
    rPID_Z13_Bot_Kp        : LREAL := 3.2;           (* Zone 13 Bot proportional gain [%/deg C] *)
    rPID_Z13_Bot_Ki        : LREAL := 0.14;          (* Zone 13 Bot integral gain [%/deg C*s] *)
    rPID_Z13_Bot_Kd        : LREAL := 1.8;           (* Zone 13 Bot derivative gain [%/deg C/s] *)
    rPID_Z13_Bot_Int       : LREAL := 0.0;           (* Zone 13 Bot integral accumulator [%] *)
    rPID_Z13_Bot_PrevPV    : LREAL := 25.0;          (* Zone 13 Bot previous PV [deg C] *)
    rPID_Z13_Bot_D_Filt    : LREAL := 0.0;           (* Zone 13 Bot filtered derivative [deg C/s] *)
    rPID_Z13_Bot_FF        : LREAL := 0.0;           (* Zone 13 Bot board load feedforward [%] *)
    rPID_Z13_Bot_Out       : LREAL := 0.0;           (* Zone 13 Bot PID command output [%] *)
    rZone13_Bot_Filt_degC  : LREAL := 25.0;          (* Zone 13 Bot PT1 filtered temp [deg C] *)
    bZone13_Bot_SensorFlt  : BOOL := FALSE;          (* Zone 13 Bot open/short TC fault [-] *)
    bZone13_Bot_SCR_Flt    : BOOL := FALSE;          (* Zone 13 Bot SCR open/overcurrent fault [-] *)
    rPID_Z14_Top_Kp        : LREAL := 3.2;           (* Zone 14 Top proportional gain [%/deg C] *)
    rPID_Z14_Top_Ki        : LREAL := 0.14;          (* Zone 14 Top integral gain [%/deg C*s] *)
    rPID_Z14_Top_Kd        : LREAL := 1.8;           (* Zone 14 Top derivative gain [%/deg C/s] *)
    rPID_Z14_Top_Int       : LREAL := 0.0;           (* Zone 14 Top integral accumulator [%] *)
    rPID_Z14_Top_PrevPV    : LREAL := 25.0;          (* Zone 14 Top previous PV [deg C] *)
    rPID_Z14_Top_D_Filt    : LREAL := 0.0;           (* Zone 14 Top filtered derivative [deg C/s] *)
    rPID_Z14_Top_FF        : LREAL := 0.0;           (* Zone 14 Top board load feedforward [%] *)
    rPID_Z14_Top_Out       : LREAL := 0.0;           (* Zone 14 Top PID command output [%] *)
    rZone14_Top_Filt_degC  : LREAL := 25.0;          (* Zone 14 Top PT1 filtered temp [deg C] *)
    bZone14_Top_SensorFlt  : BOOL := FALSE;          (* Zone 14 Top open/short TC fault [-] *)
    bZone14_Top_SCR_Flt    : BOOL := FALSE;          (* Zone 14 Top SCR open/overcurrent fault [-] *)
    rPID_Z14_Bot_Kp        : LREAL := 3.2;           (* Zone 14 Bot proportional gain [%/deg C] *)
    rPID_Z14_Bot_Ki        : LREAL := 0.14;          (* Zone 14 Bot integral gain [%/deg C*s] *)
    rPID_Z14_Bot_Kd        : LREAL := 1.8;           (* Zone 14 Bot derivative gain [%/deg C/s] *)
    rPID_Z14_Bot_Int       : LREAL := 0.0;           (* Zone 14 Bot integral accumulator [%] *)
    rPID_Z14_Bot_PrevPV    : LREAL := 25.0;          (* Zone 14 Bot previous PV [deg C] *)
    rPID_Z14_Bot_D_Filt    : LREAL := 0.0;           (* Zone 14 Bot filtered derivative [deg C/s] *)
    rPID_Z14_Bot_FF        : LREAL := 0.0;           (* Zone 14 Bot board load feedforward [%] *)
    rPID_Z14_Bot_Out       : LREAL := 0.0;           (* Zone 14 Bot PID command output [%] *)
    rZone14_Bot_Filt_degC  : LREAL := 25.0;          (* Zone 14 Bot PT1 filtered temp [deg C] *)
    bZone14_Bot_SensorFlt  : BOOL := FALSE;          (* Zone 14 Bot open/short TC fault [-] *)
    bZone14_Bot_SCR_Flt    : BOOL := FALSE;          (* Zone 14 Bot SCR open/overcurrent fault [-] *)
    rPID_Z15_Top_Kp        : LREAL := 3.2;           (* Zone 15 Top proportional gain [%/deg C] *)
    rPID_Z15_Top_Ki        : LREAL := 0.14;          (* Zone 15 Top integral gain [%/deg C*s] *)
    rPID_Z15_Top_Kd        : LREAL := 1.8;           (* Zone 15 Top derivative gain [%/deg C/s] *)
    rPID_Z15_Top_Int       : LREAL := 0.0;           (* Zone 15 Top integral accumulator [%] *)
    rPID_Z15_Top_PrevPV    : LREAL := 25.0;          (* Zone 15 Top previous PV [deg C] *)
    rPID_Z15_Top_D_Filt    : LREAL := 0.0;           (* Zone 15 Top filtered derivative [deg C/s] *)
    rPID_Z15_Top_FF        : LREAL := 0.0;           (* Zone 15 Top board load feedforward [%] *)
    rPID_Z15_Top_Out       : LREAL := 0.0;           (* Zone 15 Top PID command output [%] *)
    rZone15_Top_Filt_degC  : LREAL := 25.0;          (* Zone 15 Top PT1 filtered temp [deg C] *)
    bZone15_Top_SensorFlt  : BOOL := FALSE;          (* Zone 15 Top open/short TC fault [-] *)
    bZone15_Top_SCR_Flt    : BOOL := FALSE;          (* Zone 15 Top SCR open/overcurrent fault [-] *)
    rPID_Z15_Bot_Kp        : LREAL := 3.2;           (* Zone 15 Bot proportional gain [%/deg C] *)
    rPID_Z15_Bot_Ki        : LREAL := 0.14;          (* Zone 15 Bot integral gain [%/deg C*s] *)
    rPID_Z15_Bot_Kd        : LREAL := 1.8;           (* Zone 15 Bot derivative gain [%/deg C/s] *)
    rPID_Z15_Bot_Int       : LREAL := 0.0;           (* Zone 15 Bot integral accumulator [%] *)
    rPID_Z15_Bot_PrevPV    : LREAL := 25.0;          (* Zone 15 Bot previous PV [deg C] *)
    rPID_Z15_Bot_D_Filt    : LREAL := 0.0;           (* Zone 15 Bot filtered derivative [deg C/s] *)
    rPID_Z15_Bot_FF        : LREAL := 0.0;           (* Zone 15 Bot board load feedforward [%] *)
    rPID_Z15_Bot_Out       : LREAL := 0.0;           (* Zone 15 Bot PID command output [%] *)
    rZone15_Bot_Filt_degC  : LREAL := 25.0;          (* Zone 15 Bot PT1 filtered temp [deg C] *)
    bZone15_Bot_SensorFlt  : BOOL := FALSE;          (* Zone 15 Bot open/short TC fault [-] *)
    bZone15_Bot_SCR_Flt    : BOOL := FALSE;          (* Zone 15 Bot SCR open/overcurrent fault [-] *)
    rPID_Z16_Top_Kp        : LREAL := 3.2;           (* Zone 16 Top proportional gain [%/deg C] *)
    rPID_Z16_Top_Ki        : LREAL := 0.14;          (* Zone 16 Top integral gain [%/deg C*s] *)
    rPID_Z16_Top_Kd        : LREAL := 1.8;           (* Zone 16 Top derivative gain [%/deg C/s] *)
    rPID_Z16_Top_Int       : LREAL := 0.0;           (* Zone 16 Top integral accumulator [%] *)
    rPID_Z16_Top_PrevPV    : LREAL := 25.0;          (* Zone 16 Top previous PV [deg C] *)
    rPID_Z16_Top_D_Filt    : LREAL := 0.0;           (* Zone 16 Top filtered derivative [deg C/s] *)
    rPID_Z16_Top_FF        : LREAL := 0.0;           (* Zone 16 Top board load feedforward [%] *)
    rPID_Z16_Top_Out       : LREAL := 0.0;           (* Zone 16 Top PID command output [%] *)
    rZone16_Top_Filt_degC  : LREAL := 25.0;          (* Zone 16 Top PT1 filtered temp [deg C] *)
    bZone16_Top_SensorFlt  : BOOL := FALSE;          (* Zone 16 Top open/short TC fault [-] *)
    bZone16_Top_SCR_Flt    : BOOL := FALSE;          (* Zone 16 Top SCR open/overcurrent fault [-] *)
    rPID_Z16_Bot_Kp        : LREAL := 3.2;           (* Zone 16 Bot proportional gain [%/deg C] *)
    rPID_Z16_Bot_Ki        : LREAL := 0.14;          (* Zone 16 Bot integral gain [%/deg C*s] *)
    rPID_Z16_Bot_Kd        : LREAL := 1.8;           (* Zone 16 Bot derivative gain [%/deg C/s] *)
    rPID_Z16_Bot_Int       : LREAL := 0.0;           (* Zone 16 Bot integral accumulator [%] *)
    rPID_Z16_Bot_PrevPV    : LREAL := 25.0;          (* Zone 16 Bot previous PV [deg C] *)
    rPID_Z16_Bot_D_Filt    : LREAL := 0.0;           (* Zone 16 Bot filtered derivative [deg C/s] *)
    rPID_Z16_Bot_FF        : LREAL := 0.0;           (* Zone 16 Bot board load feedforward [%] *)
    rPID_Z16_Bot_Out       : LREAL := 0.0;           (* Zone 16 Bot PID command output [%] *)
    rZone16_Bot_Filt_degC  : LREAL := 25.0;          (* Zone 16 Bot PT1 filtered temp [deg C] *)
    bZone16_Bot_SensorFlt  : BOOL := FALSE;          (* Zone 16 Bot open/short TC fault [-] *)
    bZone16_Bot_SCR_Flt    : BOOL := FALSE;          (* Zone 16 Bot SCR open/overcurrent fault [-] *)

    (* --- Cooling Zone PIDs, O2 Cascade PIDs & Conveyor Sync PIDs --- *)
    rPID_Cool1_Int            : LREAL := 0.0;           (* Cooling Zone 1 integral term [%] *)
    rPID_Cool1_PrevPV         : LREAL := 35.0;          (* Cooling Zone 1 prev air temp [deg C] *)
    rPID_Cool2_Int            : LREAL := 0.0;           (* Cooling Zone 2 integral term [%] *)
    rPID_Cool2_PrevPV         : LREAL := 28.0;          (* Cooling Zone 2 prev air temp [deg C] *)
    rPID_O2_Peak_Int          : LREAL := 0.0;           (* Peak O2 cascade integral term [m3/h] *)
    rPID_O2_Peak_PrevPV       : LREAL := 35.0;          (* Peak O2 prev ppm [ppm] *)
    rPID_O2_Pre_Int           : LREAL := 0.0;           (* Pre-Reflow O2 cascade integral term [m3/h] *)
    rPID_O2_Pre_PrevPV        : LREAL := 40.0;          (* Pre-Reflow O2 prev ppm [ppm] *)
    rPID_Belt_Int             : LREAL := 0.0;           (* Mesh belt velocity integral trim [mm/s] *)
    rPID_Lane1_Sync_Int       : LREAL := 0.0;           (* Lane 1 pin-chain sync integral [mm/s] *)
    rPID_Lane2_Sync_Int       : LREAL := 0.0;           (* Lane 2 pin-chain sync integral [mm/s] *)
    rBeltSpeedFilt_mm_s       : LREAL := 0.0;           (* Filtered mesh belt velocity [mm/s] *)
    rLane1SpeedFilt_mm_s      : LREAL := 0.0;           (* Filtered Lane 1 velocity [mm/s] *)
    rLane2SpeedFilt_mm_s      : LREAL := 0.0;           (* Filtered Lane 2 velocity [mm/s] *)

    (* --- Board Transient Thermal Profiler & SAC305 Liquidus Observer --- *)
    rBoardPos_mm              : LREAL := 0.0;           (* Active tracked PCB position along 6400mm tunnel [mm] *)
    bBoardTrackingActive      : BOOL := FALSE;          (* Active virtual thermal coupon tracking flag [-] *)
    bBoardEntryPrev           : BOOL := FALSE;          (* Rising-edge detector for SMEMA entry [-] *)
    rCoupon_TopTemp_degC      : LREAL := 25.0;          (* Virtual PCB top surface temp [deg C] *)
    rCoupon_CoreTemp_degC     : LREAL := 25.0;          (* Virtual PCB BGA solder joint temp [deg C] *)
    rCoupon_BotTemp_degC      : LREAL := 25.0;          (* Virtual PCB bottom surface temp [deg C] *)
    rCoupon_PrevTemp_degC     : LREAL := 25.0;          (* Previous scan core temp for dT/dt [deg C] *)
    rCoupon_Slope_degC_s      : LREAL := 0.0;           (* Instantaneous board heating/cooling rate [deg C/s] *)
    rCoupon_MaxSlope_degC_s   : LREAL := 0.0;           (* Tracked max positive ramp slope [deg C/s] *)
    rCoupon_MinSlope_degC_s   : LREAL := 0.0;           (* Tracked max cooling slope [deg C/s] *)
    rCoupon_PeakTemp_degC     : LREAL := 25.0;          (* Tracked peak solder joint temp [deg C] *)
    rCoupon_TAL_ms            : LREAL := 0.0;           (* Tracked Time Above Liquidus (>217 deg C) [ms] *)
    rCoupon_SoakTime_ms       : LREAL := 0.0;           (* Tracked Soak time (150..200 deg C) [ms] *)
    iActiveBoardZone          : INT := 0;               (* Current oven zone [1..18] occupied by PCB [-] *)
    iBoardsProcessedTotal     : DINT := 0;              (* Total PCB panels processed counter [-] *)
    iBoardsInTunnel           : INT := 0;               (* Estimated concurrent boards in tunnel [-] *)
    rConvCoeff_Z              : ARRAY[1..16] OF LREAL;  (* Convective heat transfer coeff per zone [W/m2K] *)

    (* --- Rolling 50-Board Statistical Process Control (SPC) Buffers --- *)
    rSPC_Buf_PeakTemp         : ARRAY[0..49] OF LREAL;  (* Last 50 boards peak temperature [deg C] *)
    rSPC_Buf_TAL              : ARRAY[0..49] OF LREAL;  (* Last 50 boards TAL [s] *)
    rSPC_Buf_O2               : ARRAY[0..49] OF LREAL;  (* Last 50 boards peak zone O2 [ppm] *)
    rSPC_Buf_Slope            : ARRAY[0..49] OF LREAL;  (* Last 50 boards max ramp slope [deg C/s] *)
    iSPC_HeadIdx              : INT := 0;               (* Circular ring buffer write index [0..49] [-] *)
    iSPC_SampleCount          : INT := 0;               (* Valid sample count [0..50] [-] *)
    rSPC_TAL_Mean_s           : LREAL := 0.0;           (* Mean TAL across rolling window [s] *)
    rSPC_O2_Mean_ppm          : LREAL := 0.0;           (* Mean Peak O2 across rolling window [ppm] *)
    rSPC_Slope_Mean_degC_s    : LREAL := 0.0;           (* Mean max ramp slope [deg C/s] *)

    (* --- 17-State OMAC PackML Finite State Machine Variables --- *)
    ePackMLState              : INT := 2;               (* 2=STOPPED initial state [0..17] [-] *)
    ePackMLPrevState          : INT := 0;               (* Previous scan PackML state [-] *)
    rStateDwell_ms            : LREAL := 0.0;           (* Dwell time in current PackML state [ms] *)
    bThermalStable            : BOOL := FALSE;          (* All 16 zones within +/-2.0 deg C of SP [-] *)
    bO2InertStable            : BOOL := FALSE;          (* Voted O2 < 50 ppm for >= 15 s [-] *)
    rThermalStableTimer_ms    : LREAL := 0.0;           (* Thermal soak stability timer [ms] *)
    rO2StableTimer_ms         : LREAL := 0.0;           (* Inert O2 stability timer [ms] *)
    rCooldownTimer_ms         : LREAL := 0.0;           (* Controlled shutdown cool-down timer [ms] *)
    bCriticalFaultActive      : BOOL := FALSE;          (* Aggregated Priority 1 / Safety fault flag [-] *)
    bHoldConditionActive      : BOOL := FALSE;          (* Aggregated Process Hold condition [-] *)
    bSuspendConditionActive   : BOOL := FALSE;          (* Aggregated SMEMA Suspend condition [-] *)

    (* --- ANSI/ISA-18.2 Multi-Tier Alarm Arrays (48 Managed Tags) --- *)
    (* Indices: 1..16=Top Zones, 17..32=Bot Zones, 33=Cool1, 34=Cool2,        *)
    (*   35=O2_Peak, 36=O2_Pre, 37=N2_Press, 38=BeltSync, 39=Lane1Sync,       *)
    (*   40=Lane2Sync, 41=ChillerFlow, 42=Dewpoint, 43=FluxDeltaP,            *)
    (*   44=FluxTemp, 45=ExhaustPress, 46=BoardPeak, 47=BoardTAL, 48=Safety   *)
    rAlm_HH_Limit             : ARRAY[1..48] OF LREAL;  (* High-High trip limit [EU] *)
    rAlm_H_Limit              : ARRAY[1..48] OF LREAL;  (* High warning limit [EU] *)
    rAlm_L_Limit              : ARRAY[1..48] OF LREAL;  (* Low warning limit [EU] *)
    rAlm_LL_Limit             : ARRAY[1..48] OF LREAL;  (* Low-Low trip limit [EU] *)
    rAlm_Deadband             : ARRAY[1..48] OF LREAL;  (* Hysteresis deadband [EU] *)
    rAlm_OnDelay_ms           : ARRAY[1..48] OF LREAL;  (* Debounce activation timer [ms] *)
    rAlm_Timer_ms             : ARRAY[1..48] OF LREAL;  (* Active debounce accumulator [ms] *)
    bAlm_HH_Active            : ARRAY[1..48] OF BOOL;   (* Latched/Active HH alarm flag [-] *)
    bAlm_H_Active             : ARRAY[1..48] OF BOOL;   (* Latched/Active H alarm flag [-] *)
    bAlm_L_Active             : ARRAY[1..48] OF BOOL;   (* Latched/Active L alarm flag [-] *)
    bAlm_LL_Active            : ARRAY[1..48] OF BOOL;   (* Latched/Active LL alarm flag [-] *)
    bAlm_Acked                : ARRAY[1..48] OF BOOL;   (* Operator acknowledged state [-] *)
    iAlm_Priority             : ARRAY[1..48] OF INT;    (* ISA-18.2 Priority [1=Crit..4=Diag] [-] *)

    (* --- ISO 13849-1 Cat 4 PL e Dual-Channel Safety Discrepancy Timers --- *)
    rSafe_EStopDisc_ms        : LREAL := 0.0;           (* E-Stop ChA/ChB discrepancy timer [ms] *)
    rSafe_HoodDisc_ms         : LREAL := 0.0;           (* Hood lock ChA/ChB discrepancy timer [ms] *)
    rSafe_ExhaustDisc_ms      : LREAL := 0.0;           (* Exhaust flow ChA/ChB discrepancy timer [ms] *)
    rSafe_OverTempDisc_ms     : LREAL := 0.0;           (* HW OverTemp ChA/ChB discrepancy timer [ms] *)
    rSafe_EDM_Fault_ms        : LREAL := 0.0;           (* Contactor EDM weld detection timer [ms] *)
    bSafe_EStopTrip           : BOOL := FALSE;          (* Latched E-Stop safety trip [-] *)
    bSafe_HoodTrip            : BOOL := FALSE;          (* Latched Hood interlock safety trip [-] *)
    bSafe_ExhaustTrip         : BOOL := FALSE;          (* Latched Exhaust safety trip [-] *)
    bSafe_OverTempTrip        : BOOL := FALSE;          (* Latched Hardware OverTemp safety trip [-] *)
    bSafe_EDM_Trip            : BOOL := FALSE;          (* Latched Contactor EDM weld trip [-] *)
    bSafe_ChainHealthy        : BOOL := FALSE;          (* Master Cat 4 PL e safety chain OK [-] *)
    rSafetyResetHold_ms       : LREAL := 0.0;           (* Manual reset pulse qualification timer [ms] *)
END_VAR

(* ============================================================================ *)
(* PHASE 0: SCAN NORMALIZATION & COLD-START MATRIX / PARAMETER INITIALIZATION   *)
(* ============================================================================ *)
IF NOT bEnableController THEN
    (* Controller disabled: force safe zero outputs while preserving diagnostics *)
    rZone01_TopHeaterCmd_pct := 0.0;
    rZone01_BotHeaterCmd_pct := 0.0;
    rZone01_BlowerCmd_pct    := 0.0;
    rZone02_TopHeaterCmd_pct := 0.0;
    rZone02_BotHeaterCmd_pct := 0.0;
    rZone02_BlowerCmd_pct    := 0.0;
    rZone03_TopHeaterCmd_pct := 0.0;
    rZone03_BotHeaterCmd_pct := 0.0;
    rZone03_BlowerCmd_pct    := 0.0;
    rZone04_TopHeaterCmd_pct := 0.0;
    rZone04_BotHeaterCmd_pct := 0.0;
    rZone04_BlowerCmd_pct    := 0.0;
    rZone05_TopHeaterCmd_pct := 0.0;
    rZone05_BotHeaterCmd_pct := 0.0;
    rZone05_BlowerCmd_pct    := 0.0;
    rZone06_TopHeaterCmd_pct := 0.0;
    rZone06_BotHeaterCmd_pct := 0.0;
    rZone06_BlowerCmd_pct    := 0.0;
    rZone07_TopHeaterCmd_pct := 0.0;
    rZone07_BotHeaterCmd_pct := 0.0;
    rZone07_BlowerCmd_pct    := 0.0;
    rZone08_TopHeaterCmd_pct := 0.0;
    rZone08_BotHeaterCmd_pct := 0.0;
    rZone08_BlowerCmd_pct    := 0.0;
    rZone09_TopHeaterCmd_pct := 0.0;
    rZone09_BotHeaterCmd_pct := 0.0;
    rZone09_BlowerCmd_pct    := 0.0;
    rZone10_TopHeaterCmd_pct := 0.0;
    rZone10_BotHeaterCmd_pct := 0.0;
    rZone10_BlowerCmd_pct    := 0.0;
    rZone11_TopHeaterCmd_pct := 0.0;
    rZone11_BotHeaterCmd_pct := 0.0;
    rZone11_BlowerCmd_pct    := 0.0;
    rZone12_TopHeaterCmd_pct := 0.0;
    rZone12_BotHeaterCmd_pct := 0.0;
    rZone12_BlowerCmd_pct    := 0.0;
    rZone13_TopHeaterCmd_pct := 0.0;
    rZone13_BotHeaterCmd_pct := 0.0;
    rZone13_BlowerCmd_pct    := 0.0;
    rZone14_TopHeaterCmd_pct := 0.0;
    rZone14_BotHeaterCmd_pct := 0.0;
    rZone14_BlowerCmd_pct    := 0.0;
    rZone15_TopHeaterCmd_pct := 0.0;
    rZone15_BotHeaterCmd_pct := 0.0;
    rZone15_BlowerCmd_pct    := 0.0;
    rZone16_TopHeaterCmd_pct := 0.0;
    rZone16_BotHeaterCmd_pct := 0.0;
    rZone16_BlowerCmd_pct    := 0.0;
    rCool1_WaterValveCmd_pct  := 0.0;
    rCool2_WaterValveCmd_pct  := 0.0;
    rCool1_BlowerCmd_pct      := 0.0;
    rCool2_BlowerCmd_pct      := 0.0;
    rN2_EntryCurtainCmd_pct   := 0.0;
    rN2_PreheatValveCmd_pct   := 0.0;
    rN2_SoakValveCmd_pct      := 0.0;
    rN2_PeakValveCmd_pct      := 0.0;
    rN2_CoolingValveCmd_pct   := 0.0;
    rMeshBelt_SpeedCmd_mm_s   := 0.0;
    rLane1Chain_SpeedCmd_mm_s := 0.0;
    rLane2Chain_SpeedCmd_mm_s := 0.0;
    rFluxBlower_Cmd_pct       := 0.0;
    bSafetyHeaterEnableOut    := FALSE;
    bSafetyConveyorSTO_OK     := FALSE;
    bSafetyN2MainValveOpen    := FALSE;
    ePackMLState              := 2;
    iPackML_State             := ePackMLState;
    RETURN;
END_IF;

(* Clamp scan time [ms] to physical deterministic bounds [10.0 .. 250.0 ms] *)
IF rCycleTime_ms < 10.0 THEN
    rTs_s := 0.010;
ELSIF rCycleTime_ms > 250.0 THEN
    rTs_s := 0.250;
ELSE
    rTs_s := rCycleTime_ms / 1000.0;
END_IF;
rSysUptime_s := rSysUptime_s + rTs_s;

IF NOT bFirstScanDone THEN
    (* --- Initialize 8x8 Discrete State Transition Matrix A_Mat (Ts = 0.05 s) --- *)
    (* States: 0=Preheat, 1=Soak, 2=PeakAir, 3=PCB_Surf, 4=PCB_Core, 5=O2_ppm, 6=Cool1, 7=Cool2 *)
    A_Mat[0,0] := 0.988500; A_Mat[0,1] := 0.004200; A_Mat[0,2] := 0.000500; A_Mat[0,3] := 0.001200; A_Mat[0,4] := 0.000000; A_Mat[0,5] := 0.000000; A_Mat[0,6] := 0.000000; A_Mat[0,7] := 0.000000; (* Row 0 state transition [-] *)
    A_Mat[1,0] := 0.005800; A_Mat[1,1] := 0.989200; A_Mat[1,2] := 0.004800; A_Mat[1,3] := 0.001500; A_Mat[1,4] := 0.000000; A_Mat[1,5] := 0.000000; A_Mat[1,6] := 0.000000; A_Mat[1,7] := 0.000000; (* Row 1 state transition [-] *)
    A_Mat[2,0] := 0.000600; A_Mat[2,1] := 0.006500; A_Mat[2,2] := 0.986000; A_Mat[2,3] := 0.002400; A_Mat[2,4] := 0.000800; A_Mat[2,5] := 0.000000; A_Mat[2,6] := 0.001800; A_Mat[2,7] := 0.000000; (* Row 2 state transition [-] *)
    A_Mat[3,0] := 0.011000; A_Mat[3,1] := 0.014500; A_Mat[3,2] := 0.022000; A_Mat[3,3] := 0.942000; A_Mat[3,4] := 0.008500; A_Mat[3,5] := 0.000000; A_Mat[3,6] := 0.001000; A_Mat[3,7] := 0.000000; (* Row 3 state transition [-] *)
    A_Mat[4,0] := 0.001200; A_Mat[4,1] := 0.003500; A_Mat[4,2] := 0.006000; A_Mat[4,3] := 0.028000; A_Mat[4,4] := 0.961000; A_Mat[4,5] := 0.000000; A_Mat[4,6] := 0.000200; A_Mat[4,7] := 0.000000; (* Row 4 state transition [-] *)
    A_Mat[5,0] := 0.000000; A_Mat[5,1] := 0.000000; A_Mat[5,2] := 0.000800; A_Mat[5,3] := 0.000000; A_Mat[5,4] := 0.000000; A_Mat[5,5] := 0.965000; A_Mat[5,6] := 0.000000; A_Mat[5,7] := 0.000000; (* Row 5 state transition [-] *)
    A_Mat[6,0] := 0.000000; A_Mat[6,1] := 0.000000; A_Mat[6,2] := 0.004500; A_Mat[6,3] := 0.001800; A_Mat[6,4] := 0.000500; A_Mat[6,5] := 0.000000; A_Mat[6,6] := 0.979000; A_Mat[6,7] := 0.005500; (* Row 6 state transition [-] *)
    A_Mat[7,0] := 0.000000; A_Mat[7,1] := 0.000000; A_Mat[7,2] := 0.000000; A_Mat[7,3] := 0.000800; A_Mat[7,4] := 0.000200; A_Mat[7,5] := 0.000000; A_Mat[7,6] := 0.007200; A_Mat[7,7] := 0.984000; (* Row 7 state transition [-] *)

    (* --- Initialize 8x8 Discrete Input Coupling Matrix B_Mat [EU/%] --- *)
    B_Mat[0,0] := 0.024500; B_Mat[0,1] := 0.002200; B_Mat[0,2] := 0.000000; B_Mat[0,3] := 0.000000; B_Mat[0,4] := 0.000000; B_Mat[0,5] := 0.000000; B_Mat[0,6] := -0.003500; B_Mat[0,7] := -0.004000; (* Row 0 input gain [EU/%] *)
    B_Mat[1,0] := 0.002500; B_Mat[1,1] := 0.023000; B_Mat[1,2] := 0.002800; B_Mat[1,3] := 0.000000; B_Mat[1,4] := 0.000000; B_Mat[1,5] := 0.000000; B_Mat[1,6] := -0.003000; B_Mat[1,7] := -0.003200; (* Row 1 input gain [EU/%] *)
    B_Mat[2,0] := 0.000000; B_Mat[2,1] := 0.003200; B_Mat[2,2] := 0.019500; B_Mat[2,3] := 0.028500; B_Mat[2,4] := -0.001500; B_Mat[2,5] := 0.000000; B_Mat[2,6] := -0.004500; B_Mat[2,7] := -0.005000; (* Row 2 input gain [EU/%] *)
    B_Mat[3,0] := 0.004200; B_Mat[3,1] := 0.005500; B_Mat[3,2] := 0.008500; B_Mat[3,3] := 0.012500; B_Mat[3,4] := -0.003800; B_Mat[3,5] := -0.001200; B_Mat[3,6] := -0.002000; B_Mat[3,7] := -0.018500; (* Row 3 input gain [EU/%] *)
    B_Mat[4,0] := 0.000800; B_Mat[4,1] := 0.001500; B_Mat[4,2] := 0.002500; B_Mat[4,3] := 0.004000; B_Mat[4,4] := -0.001000; B_Mat[4,5] := -0.000400; B_Mat[4,6] := -0.000800; B_Mat[4,7] := -0.012000; (* Row 4 input gain [EU/%] *)
    B_Mat[5,0] := 0.000000; B_Mat[5,1] := 0.000000; B_Mat[5,2] := 0.000000; B_Mat[5,3] := 0.000000; B_Mat[5,4] := 0.000000; B_Mat[5,5] := 0.000000; B_Mat[5,6] := -0.145000; B_Mat[5,7] := 0.032000; (* Row 5 input gain [EU/%] *)
    B_Mat[6,0] := 0.000000; B_Mat[6,1] := 0.000000; B_Mat[6,2] := 0.000000; B_Mat[6,3] := 0.001200; B_Mat[6,4] := -0.026500; B_Mat[6,5] := -0.003200; B_Mat[6,6] := -0.002500; B_Mat[6,7] := 0.006500; (* Row 6 input gain [EU/%] *)
    B_Mat[7,0] := 0.000000; B_Mat[7,1] := 0.000000; B_Mat[7,2] := 0.000000; B_Mat[7,3] := 0.000000; B_Mat[7,4] := -0.004500; B_Mat[7,5] := -0.024000; B_Mat[7,6] := -0.002000; B_Mat[7,7] := 0.004800; (* Row 7 input gain [EU/%] *)

    (* --- Initialize 8x8 Output Observation Matrix C_Mat & Feedthrough D_Mat [-] --- *)
    C_Mat[0,0] := 1.0000; C_Mat[0,1] := 0.0000; C_Mat[0,2] := 0.0000; C_Mat[0,3] := 0.0000; C_Mat[0,4] := 0.0000; C_Mat[0,5] := 0.0000; C_Mat[0,6] := 0.0000; C_Mat[0,7] := 0.0000;
    D_Mat[0,0] := 0.0005; D_Mat[0,1] := 0.0000; D_Mat[0,2] := 0.0000; D_Mat[0,3] := 0.0000; D_Mat[0,4] := 0.0000; D_Mat[0,5] := 0.0000; D_Mat[0,6] := 0.0000; D_Mat[0,7] := 0.0000;
    C_Mat[1,0] := 0.0000; C_Mat[1,1] := 1.0000; C_Mat[1,2] := 0.0000; C_Mat[1,3] := 0.0000; C_Mat[1,4] := 0.0000; C_Mat[1,5] := 0.0000; C_Mat[1,6] := 0.0000; C_Mat[1,7] := 0.0000;
    D_Mat[1,0] := 0.0000; D_Mat[1,1] := 0.0005; D_Mat[1,2] := 0.0000; D_Mat[1,3] := 0.0000; D_Mat[1,4] := 0.0000; D_Mat[1,5] := 0.0000; D_Mat[1,6] := 0.0000; D_Mat[1,7] := 0.0000;
    C_Mat[2,0] := 0.0000; C_Mat[2,1] := 0.0000; C_Mat[2,2] := 1.0000; C_Mat[2,3] := 0.0000; C_Mat[2,4] := 0.0000; C_Mat[2,5] := 0.0000; C_Mat[2,6] := 0.0000; C_Mat[2,7] := 0.0000;
    D_Mat[2,0] := 0.0000; D_Mat[2,1] := 0.0000; D_Mat[2,2] := 0.0005; D_Mat[2,3] := 0.0000; D_Mat[2,4] := 0.0000; D_Mat[2,5] := 0.0000; D_Mat[2,6] := 0.0000; D_Mat[2,7] := 0.0000;
    C_Mat[3,0] := 0.0000; C_Mat[3,1] := 0.0000; C_Mat[3,2] := 0.0200; C_Mat[3,3] := 0.9800; C_Mat[3,4] := 0.0000; C_Mat[3,5] := 0.0000; C_Mat[3,6] := 0.0000; C_Mat[3,7] := 0.0000;
    D_Mat[3,0] := 0.0000; D_Mat[3,1] := 0.0000; D_Mat[3,2] := 0.0000; D_Mat[3,3] := 0.0005; D_Mat[3,4] := 0.0000; D_Mat[3,5] := 0.0000; D_Mat[3,6] := 0.0000; D_Mat[3,7] := 0.0000;
    C_Mat[4,0] := 0.0000; C_Mat[4,1] := 0.0000; C_Mat[4,2] := 0.0000; C_Mat[4,3] := 0.0500; C_Mat[4,4] := 0.9500; C_Mat[4,5] := 0.0000; C_Mat[4,6] := 0.0000; C_Mat[4,7] := 0.0000;
    D_Mat[4,0] := 0.0000; D_Mat[4,1] := 0.0000; D_Mat[4,2] := 0.0000; D_Mat[4,3] := 0.0000; D_Mat[4,4] := 0.0005; D_Mat[4,5] := 0.0000; D_Mat[4,6] := 0.0000; D_Mat[4,7] := 0.0000;
    C_Mat[5,0] := 0.0000; C_Mat[5,1] := 0.0000; C_Mat[5,2] := 0.0000; C_Mat[5,3] := 0.0000; C_Mat[5,4] := 0.0000; C_Mat[5,5] := 1.0000; C_Mat[5,6] := 0.0000; C_Mat[5,7] := 0.0000;
    D_Mat[5,0] := 0.0000; D_Mat[5,1] := 0.0000; D_Mat[5,2] := 0.0000; D_Mat[5,3] := 0.0000; D_Mat[5,4] := 0.0000; D_Mat[5,5] := 0.0005; D_Mat[5,6] := 0.0000; D_Mat[5,7] := 0.0000;
    C_Mat[6,0] := 0.0000; C_Mat[6,1] := 0.0000; C_Mat[6,2] := 0.0000; C_Mat[6,3] := 0.0000; C_Mat[6,4] := 0.0000; C_Mat[6,5] := 0.0000; C_Mat[6,6] := 1.0000; C_Mat[6,7] := 0.0000;
    D_Mat[6,0] := 0.0000; D_Mat[6,1] := 0.0000; D_Mat[6,2] := 0.0000; D_Mat[6,3] := 0.0000; D_Mat[6,4] := 0.0000; D_Mat[6,5] := 0.0000; D_Mat[6,6] := 0.0005; D_Mat[6,7] := 0.0000;
    C_Mat[7,0] := 0.0000; C_Mat[7,1] := 0.0000; C_Mat[7,2] := 0.0000; C_Mat[7,3] := 0.0000; C_Mat[7,4] := 0.0000; C_Mat[7,5] := 0.0000; C_Mat[7,6] := 0.0000; C_Mat[7,7] := 1.0000;
    D_Mat[7,0] := 0.0000; D_Mat[7,1] := 0.0000; D_Mat[7,2] := 0.0000; D_Mat[7,3] := 0.0000; D_Mat[7,4] := 0.0000; D_Mat[7,5] := 0.0000; D_Mat[7,6] := 0.0000; D_Mat[7,7] := 0.0005;

    (* --- Initialize 8x8 Luenberger Observer Gain Matrix L_Obs_Gain [-] --- *)
    L_Obs_Gain[0,0] := 0.3500; L_Obs_Gain[0,1] := 0.0000; L_Obs_Gain[0,2] := 0.0000; L_Obs_Gain[0,3] := 0.0000; L_Obs_Gain[0,4] := 0.0000; L_Obs_Gain[0,5] := 0.0000; L_Obs_Gain[0,6] := 0.0000; L_Obs_Gain[0,7] := 0.0000;
    L_Obs_Gain[1,0] := 0.0000; L_Obs_Gain[1,1] := 0.3500; L_Obs_Gain[1,2] := 0.0000; L_Obs_Gain[1,3] := 0.0000; L_Obs_Gain[1,4] := 0.0000; L_Obs_Gain[1,5] := 0.0000; L_Obs_Gain[1,6] := 0.0000; L_Obs_Gain[1,7] := 0.0000;
    L_Obs_Gain[2,0] := 0.0000; L_Obs_Gain[2,1] := 0.0000; L_Obs_Gain[2,2] := 0.3500; L_Obs_Gain[2,3] := 0.0000; L_Obs_Gain[2,4] := 0.0000; L_Obs_Gain[2,5] := 0.0000; L_Obs_Gain[2,6] := 0.0000; L_Obs_Gain[2,7] := 0.0000;
    L_Obs_Gain[3,0] := 0.0000; L_Obs_Gain[3,1] := 0.0000; L_Obs_Gain[3,2] := 0.0800; L_Obs_Gain[3,3] := 0.1800; L_Obs_Gain[3,4] := 0.0000; L_Obs_Gain[3,5] := 0.0000; L_Obs_Gain[3,6] := 0.0000; L_Obs_Gain[3,7] := 0.0000;
    L_Obs_Gain[4,0] := 0.0000; L_Obs_Gain[4,1] := 0.0000; L_Obs_Gain[4,2] := 0.0800; L_Obs_Gain[4,3] := 0.0000; L_Obs_Gain[4,4] := 0.1800; L_Obs_Gain[4,5] := 0.0000; L_Obs_Gain[4,6] := 0.0000; L_Obs_Gain[4,7] := 0.0000;
    L_Obs_Gain[5,0] := 0.0000; L_Obs_Gain[5,1] := 0.0000; L_Obs_Gain[5,2] := 0.0000; L_Obs_Gain[5,3] := 0.0000; L_Obs_Gain[5,4] := 0.0000; L_Obs_Gain[5,5] := 0.3500; L_Obs_Gain[5,6] := 0.0000; L_Obs_Gain[5,7] := 0.0000;
    L_Obs_Gain[6,0] := 0.0000; L_Obs_Gain[6,1] := 0.0000; L_Obs_Gain[6,2] := 0.0000; L_Obs_Gain[6,3] := 0.0000; L_Obs_Gain[6,4] := 0.0000; L_Obs_Gain[6,5] := 0.0000; L_Obs_Gain[6,6] := 0.3500; L_Obs_Gain[6,7] := 0.0000;
    L_Obs_Gain[7,0] := 0.0000; L_Obs_Gain[7,1] := 0.0000; L_Obs_Gain[7,2] := 0.0000; L_Obs_Gain[7,3] := 0.0000; L_Obs_Gain[7,4] := 0.0000; L_Obs_Gain[7,5] := 0.0000; L_Obs_Gain[7,6] := 0.0000; L_Obs_Gain[7,7] := 0.3500;

    (* --- Initialize 8x8 MPC Quadratic Cost Matrices Q_Mat, R_Mat, P_Mat [-] --- *)
    Q_Mat[0,0] := 4.00; Q_Mat[0,1] := 0.00; Q_Mat[0,2] := 0.00; Q_Mat[0,3] := 0.00; Q_Mat[0,4] := 0.00; Q_Mat[0,5] := 0.00; Q_Mat[0,6] := 0.00; Q_Mat[0,7] := 0.00;
    R_Mat[0,0] := 0.25; R_Mat[0,1] := 0.00; R_Mat[0,2] := 0.00; R_Mat[0,3] := 0.00; R_Mat[0,4] := 0.00; R_Mat[0,5] := 0.00; R_Mat[0,6] := 0.00; R_Mat[0,7] := 0.00;
    P_Mat[0,0] := 12.00; P_Mat[0,1] := 0.00; P_Mat[0,2] := 0.00; P_Mat[0,3] := 0.00; P_Mat[0,4] := 0.00; P_Mat[0,5] := 0.00; P_Mat[0,6] := 0.00; P_Mat[0,7] := 0.00;
    Q_Mat[1,0] := 0.00; Q_Mat[1,1] := 6.00; Q_Mat[1,2] := 0.00; Q_Mat[1,3] := 0.00; Q_Mat[1,4] := 0.00; Q_Mat[1,5] := 0.00; Q_Mat[1,6] := 0.00; Q_Mat[1,7] := 0.00;
    R_Mat[1,0] := 0.00; R_Mat[1,1] := 0.25; R_Mat[1,2] := 0.00; R_Mat[1,3] := 0.00; R_Mat[1,4] := 0.00; R_Mat[1,5] := 0.00; R_Mat[1,6] := 0.00; R_Mat[1,7] := 0.00;
    P_Mat[1,0] := 0.00; P_Mat[1,1] := 18.00; P_Mat[1,2] := 0.00; P_Mat[1,3] := 0.00; P_Mat[1,4] := 0.00; P_Mat[1,5] := 0.00; P_Mat[1,6] := 0.00; P_Mat[1,7] := 0.00;
    Q_Mat[2,0] := 0.00; Q_Mat[2,1] := 0.00; Q_Mat[2,2] := 12.00; Q_Mat[2,3] := 0.00; Q_Mat[2,4] := 0.00; Q_Mat[2,5] := 0.00; Q_Mat[2,6] := 0.00; Q_Mat[2,7] := 0.00;
    R_Mat[2,0] := 0.00; R_Mat[2,1] := 0.00; R_Mat[2,2] := 0.30; R_Mat[2,3] := 0.00; R_Mat[2,4] := 0.00; R_Mat[2,5] := 0.00; R_Mat[2,6] := 0.00; R_Mat[2,7] := 0.00;
    P_Mat[2,0] := 0.00; P_Mat[2,1] := 0.00; P_Mat[2,2] := 36.00; P_Mat[2,3] := 0.00; P_Mat[2,4] := 0.00; P_Mat[2,5] := 0.00; P_Mat[2,6] := 0.00; P_Mat[2,7] := 0.00;
    Q_Mat[3,0] := 0.00; Q_Mat[3,1] := 0.00; Q_Mat[3,2] := 0.00; Q_Mat[3,3] := 16.00; Q_Mat[3,4] := 1.20; Q_Mat[3,5] := 0.00; Q_Mat[3,6] := 0.00; Q_Mat[3,7] := 0.00;
    R_Mat[3,0] := 0.00; R_Mat[3,1] := 0.00; R_Mat[3,2] := 0.00; R_Mat[3,3] := 0.20; R_Mat[3,4] := 0.00; R_Mat[3,5] := 0.00; R_Mat[3,6] := 0.00; R_Mat[3,7] := 0.00;
    P_Mat[3,0] := 0.00; P_Mat[3,1] := 0.00; P_Mat[3,2] := 0.00; P_Mat[3,3] := 48.00; P_Mat[3,4] := 3.50; P_Mat[3,5] := 0.00; P_Mat[3,6] := 0.00; P_Mat[3,7] := 0.00;
    Q_Mat[4,0] := 0.00; Q_Mat[4,1] := 0.00; Q_Mat[4,2] := 0.00; Q_Mat[4,3] := 1.20; Q_Mat[4,4] := 28.00; Q_Mat[4,5] := 0.00; Q_Mat[4,6] := 0.00; Q_Mat[4,7] := 0.00;
    R_Mat[4,0] := 0.00; R_Mat[4,1] := 0.00; R_Mat[4,2] := 0.00; R_Mat[4,3] := 0.00; R_Mat[4,4] := 0.35; R_Mat[4,5] := 0.00; R_Mat[4,6] := 0.00; R_Mat[4,7] := 0.00;
    P_Mat[4,0] := 0.00; P_Mat[4,1] := 0.00; P_Mat[4,2] := 0.00; P_Mat[4,3] := 3.50; P_Mat[4,4] := 84.00; P_Mat[4,5] := 0.00; P_Mat[4,6] := 0.00; P_Mat[4,7] := 0.00;
    Q_Mat[5,0] := 0.00; Q_Mat[5,1] := 0.00; Q_Mat[5,2] := 0.00; Q_Mat[5,3] := 0.00; Q_Mat[5,4] := 0.00; Q_Mat[5,5] := 22.00; Q_Mat[5,6] := 0.00; Q_Mat[5,7] := 0.00;
    R_Mat[5,0] := 0.00; R_Mat[5,1] := 0.00; R_Mat[5,2] := 0.00; R_Mat[5,3] := 0.00; R_Mat[5,4] := 0.00; R_Mat[5,5] := 0.35; R_Mat[5,6] := 0.00; R_Mat[5,7] := 0.00;
    P_Mat[5,0] := 0.00; P_Mat[5,1] := 0.00; P_Mat[5,2] := 0.00; P_Mat[5,3] := 0.00; P_Mat[5,4] := 0.00; P_Mat[5,5] := 66.00; P_Mat[5,6] := 0.00; P_Mat[5,7] := 0.00;
    Q_Mat[6,0] := 0.00; Q_Mat[6,1] := 0.00; Q_Mat[6,2] := 0.00; Q_Mat[6,3] := 0.00; Q_Mat[6,4] := 0.00; Q_Mat[6,5] := 0.00; Q_Mat[6,6] := 5.00; Q_Mat[6,7] := 0.00;
    R_Mat[6,0] := 0.00; R_Mat[6,1] := 0.00; R_Mat[6,2] := 0.00; R_Mat[6,3] := 0.00; R_Mat[6,4] := 0.00; R_Mat[6,5] := 0.00; R_Mat[6,6] := 0.18; R_Mat[6,7] := 0.00;
    P_Mat[6,0] := 0.00; P_Mat[6,1] := 0.00; P_Mat[6,2] := 0.00; P_Mat[6,3] := 0.00; P_Mat[6,4] := 0.00; P_Mat[6,5] := 0.00; P_Mat[6,6] := 15.00; P_Mat[6,7] := 0.00;
    Q_Mat[7,0] := 0.00; Q_Mat[7,1] := 0.00; Q_Mat[7,2] := 0.00; Q_Mat[7,3] := 0.00; Q_Mat[7,4] := 0.00; Q_Mat[7,5] := 0.00; Q_Mat[7,6] := 0.00; Q_Mat[7,7] := 5.00;
    R_Mat[7,0] := 0.00; R_Mat[7,1] := 0.00; R_Mat[7,2] := 0.00; R_Mat[7,3] := 0.00; R_Mat[7,4] := 0.00; R_Mat[7,5] := 0.00; R_Mat[7,6] := 0.00; R_Mat[7,7] := 1.50;
    P_Mat[7,0] := 0.00; P_Mat[7,1] := 0.00; P_Mat[7,2] := 0.00; P_Mat[7,3] := 0.00; P_Mat[7,4] := 0.00; P_Mat[7,5] := 0.00; P_Mat[7,6] := 0.00; P_Mat[7,7] := 15.00;

    (* --- Initialize MPC Actuator Box Bounds & Slew Limits --- *)
    u_min_lim[0]   := 0.00;
    u_max_lim[0]   := 100.00;
    du_slew_lim[0] := 2.50;
    u_prev_step[0] := 0.0;
    u_k[0]         := 0.0;
    x_k[0]         := 25.0;
    u_min_lim[1]   := 0.00;
    u_max_lim[1]   := 100.00;
    du_slew_lim[1] := 2.50;
    u_prev_step[1] := 0.0;
    u_k[1]         := 0.0;
    x_k[1]         := 25.0;
    u_min_lim[2]   := 0.00;
    u_max_lim[2]   := 100.00;
    du_slew_lim[2] := 3.00;
    u_prev_step[2] := 0.0;
    u_k[2]         := 0.0;
    x_k[2]         := 25.0;
    u_min_lim[3]   := 0.00;
    u_max_lim[3]   := 100.00;
    du_slew_lim[3] := 3.50;
    u_prev_step[3] := 0.0;
    u_k[3]         := 0.0;
    x_k[3]         := 25.0;
    u_min_lim[4]   := 0.00;
    u_max_lim[4]   := 100.00;
    du_slew_lim[4] := 3.00;
    u_prev_step[4] := 0.0;
    u_k[4]         := 0.0;
    x_k[4]         := 25.0;
    u_min_lim[5]   := 0.00;
    u_max_lim[5]   := 100.00;
    du_slew_lim[5] := 3.00;
    u_prev_step[5] := 0.0;
    u_k[5]         := 0.0;
    x_k[5]         := 25.0;
    u_min_lim[6]   := 5.00;
    u_max_lim[6]   := 65.00;
    du_slew_lim[6] := 1.80;
    u_prev_step[6] := 0.0;
    u_k[6]         := 0.0;
    x_k[6]         := 25.0;
    u_min_lim[7]   := -3.00;
    u_max_lim[7]   := 3.00;
    du_slew_lim[7] := 0.15;
    u_prev_step[7] := 0.0;
    u_k[7]         := 0.0;
    x_k[7]         := 25.0;
    x_k[5] := 209000.0; (* Initial ambient air O2 ~20.9% = 209000 [ppm] *)

    (* --- Initialize Zone 1..16 Convective Coefficients [W/m2K] & PID Gains --- *)
    rConvCoeff_Z[1] := 48.0; (* Zone 01 nominal forced convection coeff [W/m2K] *)
    rPID_Z01_Top_Kp := 3.10; rPID_Z01_Top_Ki := 0.130; rPID_Z01_Top_Kd := 1.60;
    rPID_Z01_Bot_Kp := 3.10; rPID_Z01_Bot_Ki := 0.130; rPID_Z01_Bot_Kd := 1.60;
    rConvCoeff_Z[2] := 52.0; (* Zone 02 nominal forced convection coeff [W/m2K] *)
    rPID_Z02_Top_Kp := 3.10; rPID_Z02_Top_Ki := 0.130; rPID_Z02_Top_Kd := 1.60;
    rPID_Z02_Bot_Kp := 3.10; rPID_Z02_Bot_Ki := 0.130; rPID_Z02_Bot_Kd := 1.60;
    rConvCoeff_Z[3] := 56.0; (* Zone 03 nominal forced convection coeff [W/m2K] *)
    rPID_Z03_Top_Kp := 3.10; rPID_Z03_Top_Ki := 0.130; rPID_Z03_Top_Kd := 1.60;
    rPID_Z03_Bot_Kp := 3.10; rPID_Z03_Bot_Ki := 0.130; rPID_Z03_Bot_Kd := 1.60;
    rConvCoeff_Z[4] := 58.0; (* Zone 04 nominal forced convection coeff [W/m2K] *)
    rPID_Z04_Top_Kp := 3.10; rPID_Z04_Top_Ki := 0.130; rPID_Z04_Top_Kd := 1.60;
    rPID_Z04_Bot_Kp := 3.10; rPID_Z04_Bot_Ki := 0.130; rPID_Z04_Bot_Kd := 1.60;
    rConvCoeff_Z[5] := 54.0; (* Zone 05 nominal forced convection coeff [W/m2K] *)
    rPID_Z05_Top_Kp := 3.10; rPID_Z05_Top_Ki := 0.130; rPID_Z05_Top_Kd := 1.60;
    rPID_Z05_Bot_Kp := 3.10; rPID_Z05_Bot_Ki := 0.130; rPID_Z05_Bot_Kd := 1.60;
    rConvCoeff_Z[6] := 54.0; (* Zone 06 nominal forced convection coeff [W/m2K] *)
    rPID_Z06_Top_Kp := 3.10; rPID_Z06_Top_Ki := 0.130; rPID_Z06_Top_Kd := 1.60;
    rPID_Z06_Bot_Kp := 3.10; rPID_Z06_Bot_Ki := 0.130; rPID_Z06_Bot_Kd := 1.60;
    rConvCoeff_Z[7] := 54.0; (* Zone 07 nominal forced convection coeff [W/m2K] *)
    rPID_Z07_Top_Kp := 3.10; rPID_Z07_Top_Ki := 0.130; rPID_Z07_Top_Kd := 1.60;
    rPID_Z07_Bot_Kp := 3.10; rPID_Z07_Bot_Ki := 0.130; rPID_Z07_Bot_Kd := 1.60;
    rConvCoeff_Z[8] := 56.0; (* Zone 08 nominal forced convection coeff [W/m2K] *)
    rPID_Z08_Top_Kp := 3.10; rPID_Z08_Top_Ki := 0.130; rPID_Z08_Top_Kd := 1.60;
    rPID_Z08_Bot_Kp := 3.10; rPID_Z08_Bot_Ki := 0.130; rPID_Z08_Bot_Kd := 1.60;
    rConvCoeff_Z[9] := 64.0; (* Zone 09 nominal forced convection coeff [W/m2K] *)
    rPID_Z09_Top_Kp := 3.80; rPID_Z09_Top_Ki := 0.180; rPID_Z09_Top_Kd := 2.10;
    rPID_Z09_Bot_Kp := 3.80; rPID_Z09_Bot_Ki := 0.180; rPID_Z09_Bot_Kd := 2.10;
    rConvCoeff_Z[10] := 70.0; (* Zone 10 nominal forced convection coeff [W/m2K] *)
    rPID_Z10_Top_Kp := 3.80; rPID_Z10_Top_Ki := 0.180; rPID_Z10_Top_Kd := 2.10;
    rPID_Z10_Bot_Kp := 3.80; rPID_Z10_Bot_Ki := 0.180; rPID_Z10_Bot_Kd := 2.10;
    rConvCoeff_Z[11] := 74.0; (* Zone 11 nominal forced convection coeff [W/m2K] *)
    rPID_Z11_Top_Kp := 3.80; rPID_Z11_Top_Ki := 0.180; rPID_Z11_Top_Kd := 2.10;
    rPID_Z11_Bot_Kp := 3.80; rPID_Z11_Bot_Ki := 0.180; rPID_Z11_Bot_Kd := 2.10;
    rConvCoeff_Z[12] := 76.0; (* Zone 12 nominal forced convection coeff [W/m2K] *)
    rPID_Z12_Top_Kp := 3.80; rPID_Z12_Top_Ki := 0.180; rPID_Z12_Top_Kd := 2.10;
    rPID_Z12_Bot_Kp := 3.80; rPID_Z12_Bot_Ki := 0.180; rPID_Z12_Bot_Kd := 2.10;
    rConvCoeff_Z[13] := 75.0; (* Zone 13 nominal forced convection coeff [W/m2K] *)
    rPID_Z13_Top_Kp := 3.80; rPID_Z13_Top_Ki := 0.180; rPID_Z13_Top_Kd := 2.10;
    rPID_Z13_Bot_Kp := 3.80; rPID_Z13_Bot_Ki := 0.180; rPID_Z13_Bot_Kd := 2.10;
    rConvCoeff_Z[14] := 68.0; (* Zone 14 nominal forced convection coeff [W/m2K] *)
    rPID_Z14_Top_Kp := 3.80; rPID_Z14_Top_Ki := 0.180; rPID_Z14_Top_Kd := 2.10;
    rPID_Z14_Bot_Kp := 3.80; rPID_Z14_Bot_Ki := 0.180; rPID_Z14_Bot_Kd := 2.10;
    rConvCoeff_Z[15] := 58.0; (* Zone 15 nominal forced convection coeff [W/m2K] *)
    rPID_Z15_Top_Kp := 3.10; rPID_Z15_Top_Ki := 0.130; rPID_Z15_Top_Kd := 1.60;
    rPID_Z15_Bot_Kp := 3.10; rPID_Z15_Bot_Ki := 0.130; rPID_Z15_Bot_Kd := 1.60;
    rConvCoeff_Z[16] := 50.0; (* Zone 16 nominal forced convection coeff [W/m2K] *)
    rPID_Z16_Top_Kp := 3.10; rPID_Z16_Top_Ki := 0.130; rPID_Z16_Top_Kd := 1.60;
    rPID_Z16_Bot_Kp := 3.10; rPID_Z16_Bot_Ki := 0.130; rPID_Z16_Bot_Kd := 1.60;

    (* --- Initialize 48 ANSI/ISA-18.2 Alarm Trip Limits, Deadbands & Priorities --- *)
    rAlm_HH_Limit[1] := 315.0; rAlm_H_Limit[1] := 295.0; rAlm_L_Limit[1] := 80.0; rAlm_LL_Limit[1] := 15.0;
    rAlm_Deadband[1] := 2.5; rAlm_OnDelay_ms[1] := 1500.0; iAlm_Priority[1] := 2;
    rAlm_HH_Limit[17] := 315.0; rAlm_H_Limit[17] := 295.0; rAlm_L_Limit[17] := 80.0; rAlm_LL_Limit[17] := 15.0;
    rAlm_Deadband[17] := 2.5; rAlm_OnDelay_ms[17] := 1500.0; iAlm_Priority[17] := 2;
    rAlm_HH_Limit[2] := 315.0; rAlm_H_Limit[2] := 295.0; rAlm_L_Limit[2] := 80.0; rAlm_LL_Limit[2] := 15.0;
    rAlm_Deadband[2] := 2.5; rAlm_OnDelay_ms[2] := 1500.0; iAlm_Priority[2] := 2;
    rAlm_HH_Limit[18] := 315.0; rAlm_H_Limit[18] := 295.0; rAlm_L_Limit[18] := 80.0; rAlm_LL_Limit[18] := 15.0;
    rAlm_Deadband[18] := 2.5; rAlm_OnDelay_ms[18] := 1500.0; iAlm_Priority[18] := 2;
    rAlm_HH_Limit[3] := 315.0; rAlm_H_Limit[3] := 295.0; rAlm_L_Limit[3] := 80.0; rAlm_LL_Limit[3] := 15.0;
    rAlm_Deadband[3] := 2.5; rAlm_OnDelay_ms[3] := 1500.0; iAlm_Priority[3] := 2;
    rAlm_HH_Limit[19] := 315.0; rAlm_H_Limit[19] := 295.0; rAlm_L_Limit[19] := 80.0; rAlm_LL_Limit[19] := 15.0;
    rAlm_Deadband[19] := 2.5; rAlm_OnDelay_ms[19] := 1500.0; iAlm_Priority[19] := 2;
    rAlm_HH_Limit[4] := 315.0; rAlm_H_Limit[4] := 295.0; rAlm_L_Limit[4] := 80.0; rAlm_LL_Limit[4] := 15.0;
    rAlm_Deadband[4] := 2.5; rAlm_OnDelay_ms[4] := 1500.0; iAlm_Priority[4] := 2;
    rAlm_HH_Limit[20] := 315.0; rAlm_H_Limit[20] := 295.0; rAlm_L_Limit[20] := 80.0; rAlm_LL_Limit[20] := 15.0;
    rAlm_Deadband[20] := 2.5; rAlm_OnDelay_ms[20] := 1500.0; iAlm_Priority[20] := 2;
    rAlm_HH_Limit[5] := 315.0; rAlm_H_Limit[5] := 295.0; rAlm_L_Limit[5] := 80.0; rAlm_LL_Limit[5] := 15.0;
    rAlm_Deadband[5] := 2.5; rAlm_OnDelay_ms[5] := 1500.0; iAlm_Priority[5] := 2;
    rAlm_HH_Limit[21] := 315.0; rAlm_H_Limit[21] := 295.0; rAlm_L_Limit[21] := 80.0; rAlm_LL_Limit[21] := 15.0;
    rAlm_Deadband[21] := 2.5; rAlm_OnDelay_ms[21] := 1500.0; iAlm_Priority[21] := 2;
    rAlm_HH_Limit[6] := 315.0; rAlm_H_Limit[6] := 295.0; rAlm_L_Limit[6] := 80.0; rAlm_LL_Limit[6] := 15.0;
    rAlm_Deadband[6] := 2.5; rAlm_OnDelay_ms[6] := 1500.0; iAlm_Priority[6] := 2;
    rAlm_HH_Limit[22] := 315.0; rAlm_H_Limit[22] := 295.0; rAlm_L_Limit[22] := 80.0; rAlm_LL_Limit[22] := 15.0;
    rAlm_Deadband[22] := 2.5; rAlm_OnDelay_ms[22] := 1500.0; iAlm_Priority[22] := 2;
    rAlm_HH_Limit[7] := 315.0; rAlm_H_Limit[7] := 295.0; rAlm_L_Limit[7] := 80.0; rAlm_LL_Limit[7] := 15.0;
    rAlm_Deadband[7] := 2.5; rAlm_OnDelay_ms[7] := 1500.0; iAlm_Priority[7] := 2;
    rAlm_HH_Limit[23] := 315.0; rAlm_H_Limit[23] := 295.0; rAlm_L_Limit[23] := 80.0; rAlm_LL_Limit[23] := 15.0;
    rAlm_Deadband[23] := 2.5; rAlm_OnDelay_ms[23] := 1500.0; iAlm_Priority[23] := 2;
    rAlm_HH_Limit[8] := 315.0; rAlm_H_Limit[8] := 295.0; rAlm_L_Limit[8] := 80.0; rAlm_LL_Limit[8] := 15.0;
    rAlm_Deadband[8] := 2.5; rAlm_OnDelay_ms[8] := 1500.0; iAlm_Priority[8] := 2;
    rAlm_HH_Limit[24] := 315.0; rAlm_H_Limit[24] := 295.0; rAlm_L_Limit[24] := 80.0; rAlm_LL_Limit[24] := 15.0;
    rAlm_Deadband[24] := 2.5; rAlm_OnDelay_ms[24] := 1500.0; iAlm_Priority[24] := 2;
    rAlm_HH_Limit[9] := 315.0; rAlm_H_Limit[9] := 295.0; rAlm_L_Limit[9] := 80.0; rAlm_LL_Limit[9] := 15.0;
    rAlm_Deadband[9] := 2.5; rAlm_OnDelay_ms[9] := 1500.0; iAlm_Priority[9] := 2;
    rAlm_HH_Limit[25] := 315.0; rAlm_H_Limit[25] := 295.0; rAlm_L_Limit[25] := 80.0; rAlm_LL_Limit[25] := 15.0;
    rAlm_Deadband[25] := 2.5; rAlm_OnDelay_ms[25] := 1500.0; iAlm_Priority[25] := 2;
    rAlm_HH_Limit[10] := 315.0; rAlm_H_Limit[10] := 295.0; rAlm_L_Limit[10] := 80.0; rAlm_LL_Limit[10] := 15.0;
    rAlm_Deadband[10] := 2.5; rAlm_OnDelay_ms[10] := 1500.0; iAlm_Priority[10] := 2;
    rAlm_HH_Limit[26] := 315.0; rAlm_H_Limit[26] := 295.0; rAlm_L_Limit[26] := 80.0; rAlm_LL_Limit[26] := 15.0;
    rAlm_Deadband[26] := 2.5; rAlm_OnDelay_ms[26] := 1500.0; iAlm_Priority[26] := 2;
    rAlm_HH_Limit[11] := 315.0; rAlm_H_Limit[11] := 295.0; rAlm_L_Limit[11] := 80.0; rAlm_LL_Limit[11] := 15.0;
    rAlm_Deadband[11] := 2.5; rAlm_OnDelay_ms[11] := 1500.0; iAlm_Priority[11] := 2;
    rAlm_HH_Limit[27] := 315.0; rAlm_H_Limit[27] := 295.0; rAlm_L_Limit[27] := 80.0; rAlm_LL_Limit[27] := 15.0;
    rAlm_Deadband[27] := 2.5; rAlm_OnDelay_ms[27] := 1500.0; iAlm_Priority[27] := 2;
    rAlm_HH_Limit[12] := 315.0; rAlm_H_Limit[12] := 295.0; rAlm_L_Limit[12] := 80.0; rAlm_LL_Limit[12] := 15.0;
    rAlm_Deadband[12] := 2.5; rAlm_OnDelay_ms[12] := 1500.0; iAlm_Priority[12] := 2;
    rAlm_HH_Limit[28] := 315.0; rAlm_H_Limit[28] := 295.0; rAlm_L_Limit[28] := 80.0; rAlm_LL_Limit[28] := 15.0;
    rAlm_Deadband[28] := 2.5; rAlm_OnDelay_ms[28] := 1500.0; iAlm_Priority[28] := 2;
    rAlm_HH_Limit[13] := 315.0; rAlm_H_Limit[13] := 295.0; rAlm_L_Limit[13] := 80.0; rAlm_LL_Limit[13] := 15.0;
    rAlm_Deadband[13] := 2.5; rAlm_OnDelay_ms[13] := 1500.0; iAlm_Priority[13] := 2;
    rAlm_HH_Limit[29] := 315.0; rAlm_H_Limit[29] := 295.0; rAlm_L_Limit[29] := 80.0; rAlm_LL_Limit[29] := 15.0;
    rAlm_Deadband[29] := 2.5; rAlm_OnDelay_ms[29] := 1500.0; iAlm_Priority[29] := 2;
    rAlm_HH_Limit[14] := 315.0; rAlm_H_Limit[14] := 295.0; rAlm_L_Limit[14] := 80.0; rAlm_LL_Limit[14] := 15.0;
    rAlm_Deadband[14] := 2.5; rAlm_OnDelay_ms[14] := 1500.0; iAlm_Priority[14] := 2;
    rAlm_HH_Limit[30] := 315.0; rAlm_H_Limit[30] := 295.0; rAlm_L_Limit[30] := 80.0; rAlm_LL_Limit[30] := 15.0;
    rAlm_Deadband[30] := 2.5; rAlm_OnDelay_ms[30] := 1500.0; iAlm_Priority[30] := 2;
    rAlm_HH_Limit[15] := 315.0; rAlm_H_Limit[15] := 295.0; rAlm_L_Limit[15] := 80.0; rAlm_LL_Limit[15] := 15.0;
    rAlm_Deadband[15] := 2.5; rAlm_OnDelay_ms[15] := 1500.0; iAlm_Priority[15] := 2;
    rAlm_HH_Limit[31] := 315.0; rAlm_H_Limit[31] := 295.0; rAlm_L_Limit[31] := 80.0; rAlm_LL_Limit[31] := 15.0;
    rAlm_Deadband[31] := 2.5; rAlm_OnDelay_ms[31] := 1500.0; iAlm_Priority[31] := 2;
    rAlm_HH_Limit[16] := 315.0; rAlm_H_Limit[16] := 295.0; rAlm_L_Limit[16] := 80.0; rAlm_LL_Limit[16] := 15.0;
    rAlm_Deadband[16] := 2.5; rAlm_OnDelay_ms[16] := 1500.0; iAlm_Priority[16] := 2;
    rAlm_HH_Limit[32] := 315.0; rAlm_H_Limit[32] := 295.0; rAlm_L_Limit[32] := 80.0; rAlm_LL_Limit[32] := 15.0;
    rAlm_Deadband[32] := 2.5; rAlm_OnDelay_ms[32] := 1500.0; iAlm_Priority[32] := 2;
    (* Tag 33: Cool1 Air Temp [deg C] *)
    rAlm_HH_Limit[33] := 75.00; rAlm_H_Limit[33] := 62.00; rAlm_L_Limit[33] := 20.00; rAlm_LL_Limit[33] := 12.00;
    rAlm_Deadband[33] := 1.50; rAlm_OnDelay_ms[33] := 2000.0; iAlm_Priority[33] := 2;
    (* Tag 34: Cool2 Air Temp [deg C] *)
    rAlm_HH_Limit[34] := 55.00; rAlm_H_Limit[34] := 44.00; rAlm_L_Limit[34] := 16.00; rAlm_LL_Limit[34] := 10.00;
    rAlm_Deadband[34] := 1.50; rAlm_OnDelay_ms[34] := 2000.0; iAlm_Priority[34] := 2;
    (* Tag 35: Reflow Peak Zone O2 [ppm] *)
    rAlm_HH_Limit[35] := 100.00; rAlm_H_Limit[35] := 50.00; rAlm_L_Limit[35] := 0.00; rAlm_LL_Limit[35] := -1.00;
    rAlm_Deadband[35] := 3.00; rAlm_OnDelay_ms[35] := 2000.0; iAlm_Priority[35] := 1;
    (* Tag 36: Pre-Reflow Zone O2 [ppm] *)
    rAlm_HH_Limit[36] := 150.00; rAlm_H_Limit[36] := 80.00; rAlm_L_Limit[36] := 0.00; rAlm_LL_Limit[36] := -1.00;
    rAlm_Deadband[36] := 5.00; rAlm_OnDelay_ms[36] := 2000.0; iAlm_Priority[36] := 2;
    (* Tag 37: N2 Supply Pressure [Pa] *)
    rAlm_HH_Limit[37] := 800000.00; rAlm_H_Limit[37] := 720000.00; rAlm_L_Limit[37] := 420000.00; rAlm_LL_Limit[37] := 350000.00;
    rAlm_Deadband[37] := 10000.00; rAlm_OnDelay_ms[37] := 1000.0; iAlm_Priority[37] := 1;
    (* Tag 38: Mesh Belt Sync Error [mm/s] *)
    rAlm_HH_Limit[38] := 1.00; rAlm_H_Limit[38] := 0.25; rAlm_L_Limit[38] := -0.25; rAlm_LL_Limit[38] := -1.00;
    rAlm_Deadband[38] := 0.03; rAlm_OnDelay_ms[38] := 500.0; iAlm_Priority[38] := 2;
    (* Tag 39: Lane 1 Pin-Chain Sync Error [mm/s] *)
    rAlm_HH_Limit[39] := 0.50; rAlm_H_Limit[39] := 0.10; rAlm_L_Limit[39] := -0.10; rAlm_LL_Limit[39] := -0.50;
    rAlm_Deadband[39] := 0.02; rAlm_OnDelay_ms[39] := 500.0; iAlm_Priority[39] := 2;
    (* Tag 40: Lane 2 Pin-Chain Sync Error [mm/s] *)
    rAlm_HH_Limit[40] := 0.50; rAlm_H_Limit[40] := 0.10; rAlm_L_Limit[40] := -0.10; rAlm_LL_Limit[40] := -0.50;
    rAlm_Deadband[40] := 0.02; rAlm_OnDelay_ms[40] := 500.0; iAlm_Priority[40] := 2;
    (* Tag 41: Chiller Water Flow [L/min] *)
    rAlm_HH_Limit[41] := 80.00; rAlm_H_Limit[41] := 65.00; rAlm_L_Limit[41] := 25.00; rAlm_LL_Limit[41] := 15.00;
    rAlm_Deadband[41] := 1.50; rAlm_OnDelay_ms[41] := 1500.0; iAlm_Priority[41] := 1;
    (* Tag 42: Chiller-Dewpoint Margin [deg C] *)
    rAlm_HH_Limit[42] := 30.00; rAlm_H_Limit[42] := 25.00; rAlm_L_Limit[42] := 2.00; rAlm_LL_Limit[42] := 0.50;
    rAlm_Deadband[42] := 0.50; rAlm_OnDelay_ms[42] := 2000.0; iAlm_Priority[42] := 2;
    (* Tag 43: Flux Condenser Delta-P [Pa] *)
    rAlm_HH_Limit[43] := 950.00; rAlm_H_Limit[43] := 700.00; rAlm_L_Limit[43] := 40.00; rAlm_LL_Limit[43] := 10.00;
    rAlm_Deadband[43] := 25.00; rAlm_OnDelay_ms[43] := 3000.0; iAlm_Priority[43] := 3;
    (* Tag 44: Flux Cold-Trap Temp [deg C] *)
    rAlm_HH_Limit[44] := 68.00; rAlm_H_Limit[44] := 55.00; rAlm_L_Limit[44] := 18.00; rAlm_LL_Limit[44] := 10.00;
    rAlm_Deadband[44] := 2.00; rAlm_OnDelay_ms[44] := 2500.0; iAlm_Priority[44] := 3;
    (* Tag 45: Exhaust Draft Pressure [Pa] *)
    rAlm_HH_Limit[45] := 5.00; rAlm_H_Limit[45] := -20.00; rAlm_L_Limit[45] := -350.00; rAlm_LL_Limit[45] := -450.00;
    rAlm_Deadband[45] := 10.00; rAlm_OnDelay_ms[45] := 1500.0; iAlm_Priority[45] := 1;
    (* Tag 46: Observed Board Peak Temp [deg C] *)
    rAlm_HH_Limit[46] := 260.00; rAlm_H_Limit[46] := 250.00; rAlm_L_Limit[46] := 232.00; rAlm_LL_Limit[46] := 225.00;
    rAlm_Deadband[46] := 1.50; rAlm_OnDelay_ms[46] := 200.0; iAlm_Priority[46] := 2;
    (* Tag 47: Observed Board TAL [s] *)
    rAlm_HH_Limit[47] := 90.00; rAlm_H_Limit[47] := 75.00; rAlm_L_Limit[47] := 45.00; rAlm_LL_Limit[47] := 35.00;
    rAlm_Deadband[47] := 2.00; rAlm_OnDelay_ms[47] := 200.0; iAlm_Priority[47] := 2;
    (* Tag 48: Cat 4 PL e Safety Fault Flag [-] *)
    rAlm_HH_Limit[48] := 1.50; rAlm_H_Limit[48] := 0.50; rAlm_L_Limit[48] := -0.50; rAlm_LL_Limit[48] := -1.50;
    rAlm_Deadband[48] := 0.10; rAlm_OnDelay_ms[48] := 100.0; iAlm_Priority[48] := 1;
    bFirstScanDone := TRUE;
END_IF;

(* ============================================================================ *)
(* PHASE 1A: SIGNAL CONDITIONING, PT1 FILTERING & SENSOR/SCR FAULT DIAGNOSTICS  *)
(* ============================================================================ *)
(* Zone 01 Top & Bottom Thermocouple Range Diagnostics [-10 .. +420 deg C] & PT1 Filter *)
IF (rZone01_TopTemp_degC < -10.0) OR (rZone01_TopTemp_degC > 420.0) THEN
    bZone01_Top_SensorFlt := TRUE;
ELSE
    bZone01_Top_SensorFlt := FALSE;
    rZone01_Top_Filt_degC := rZone01_Top_Filt_degC + (rTs_s / (0.35 + rTs_s)) * (rZone01_TopTemp_degC - rZone01_Top_Filt_degC);
END_IF;
IF ((rZone01_TopHeaterCmd_pct > 25.0) AND (rZone01_TopCurrent_A < 0.4)) OR (rZone01_TopCurrent_A > 48.0) THEN
    bZone01_Top_SCR_Flt := TRUE;
ELSE
    bZone01_Top_SCR_Flt := FALSE;
END_IF;
IF (rZone01_BotTemp_degC < -10.0) OR (rZone01_BotTemp_degC > 420.0) THEN
    bZone01_Bot_SensorFlt := TRUE;
ELSE
    bZone01_Bot_SensorFlt := FALSE;
    rZone01_Bot_Filt_degC := rZone01_Bot_Filt_degC + (rTs_s / (0.35 + rTs_s)) * (rZone01_BotTemp_degC - rZone01_Bot_Filt_degC);
END_IF;
IF ((rZone01_BotHeaterCmd_pct > 25.0) AND (rZone01_BotCurrent_A < 0.4)) OR (rZone01_BotCurrent_A > 48.0) THEN
    bZone01_Bot_SCR_Flt := TRUE;
ELSE
    bZone01_Bot_SCR_Flt := FALSE;
END_IF;
(* Zone 02 Top & Bottom Thermocouple Range Diagnostics [-10 .. +420 deg C] & PT1 Filter *)
IF (rZone02_TopTemp_degC < -10.0) OR (rZone02_TopTemp_degC > 420.0) THEN
    bZone02_Top_SensorFlt := TRUE;
ELSE
    bZone02_Top_SensorFlt := FALSE;
    rZone02_Top_Filt_degC := rZone02_Top_Filt_degC + (rTs_s / (0.35 + rTs_s)) * (rZone02_TopTemp_degC - rZone02_Top_Filt_degC);
END_IF;
IF ((rZone02_TopHeaterCmd_pct > 25.0) AND (rZone02_TopCurrent_A < 0.4)) OR (rZone02_TopCurrent_A > 48.0) THEN
    bZone02_Top_SCR_Flt := TRUE;
ELSE
    bZone02_Top_SCR_Flt := FALSE;
END_IF;
IF (rZone02_BotTemp_degC < -10.0) OR (rZone02_BotTemp_degC > 420.0) THEN
    bZone02_Bot_SensorFlt := TRUE;
ELSE
    bZone02_Bot_SensorFlt := FALSE;
    rZone02_Bot_Filt_degC := rZone02_Bot_Filt_degC + (rTs_s / (0.35 + rTs_s)) * (rZone02_BotTemp_degC - rZone02_Bot_Filt_degC);
END_IF;
IF ((rZone02_BotHeaterCmd_pct > 25.0) AND (rZone02_BotCurrent_A < 0.4)) OR (rZone02_BotCurrent_A > 48.0) THEN
    bZone02_Bot_SCR_Flt := TRUE;
ELSE
    bZone02_Bot_SCR_Flt := FALSE;
END_IF;
(* Zone 03 Top & Bottom Thermocouple Range Diagnostics [-10 .. +420 deg C] & PT1 Filter *)
IF (rZone03_TopTemp_degC < -10.0) OR (rZone03_TopTemp_degC > 420.0) THEN
    bZone03_Top_SensorFlt := TRUE;
ELSE
    bZone03_Top_SensorFlt := FALSE;
    rZone03_Top_Filt_degC := rZone03_Top_Filt_degC + (rTs_s / (0.35 + rTs_s)) * (rZone03_TopTemp_degC - rZone03_Top_Filt_degC);
END_IF;
IF ((rZone03_TopHeaterCmd_pct > 25.0) AND (rZone03_TopCurrent_A < 0.4)) OR (rZone03_TopCurrent_A > 48.0) THEN
    bZone03_Top_SCR_Flt := TRUE;
ELSE
    bZone03_Top_SCR_Flt := FALSE;
END_IF;
IF (rZone03_BotTemp_degC < -10.0) OR (rZone03_BotTemp_degC > 420.0) THEN
    bZone03_Bot_SensorFlt := TRUE;
ELSE
    bZone03_Bot_SensorFlt := FALSE;
    rZone03_Bot_Filt_degC := rZone03_Bot_Filt_degC + (rTs_s / (0.35 + rTs_s)) * (rZone03_BotTemp_degC - rZone03_Bot_Filt_degC);
END_IF;
IF ((rZone03_BotHeaterCmd_pct > 25.0) AND (rZone03_BotCurrent_A < 0.4)) OR (rZone03_BotCurrent_A > 48.0) THEN
    bZone03_Bot_SCR_Flt := TRUE;
ELSE
    bZone03_Bot_SCR_Flt := FALSE;
END_IF;
(* Zone 04 Top & Bottom Thermocouple Range Diagnostics [-10 .. +420 deg C] & PT1 Filter *)
IF (rZone04_TopTemp_degC < -10.0) OR (rZone04_TopTemp_degC > 420.0) THEN
    bZone04_Top_SensorFlt := TRUE;
ELSE
    bZone04_Top_SensorFlt := FALSE;
    rZone04_Top_Filt_degC := rZone04_Top_Filt_degC + (rTs_s / (0.35 + rTs_s)) * (rZone04_TopTemp_degC - rZone04_Top_Filt_degC);
END_IF;
IF ((rZone04_TopHeaterCmd_pct > 25.0) AND (rZone04_TopCurrent_A < 0.4)) OR (rZone04_TopCurrent_A > 48.0) THEN
    bZone04_Top_SCR_Flt := TRUE;
ELSE
    bZone04_Top_SCR_Flt := FALSE;
END_IF;
IF (rZone04_BotTemp_degC < -10.0) OR (rZone04_BotTemp_degC > 420.0) THEN
    bZone04_Bot_SensorFlt := TRUE;
ELSE
    bZone04_Bot_SensorFlt := FALSE;
    rZone04_Bot_Filt_degC := rZone04_Bot_Filt_degC + (rTs_s / (0.35 + rTs_s)) * (rZone04_BotTemp_degC - rZone04_Bot_Filt_degC);
END_IF;
IF ((rZone04_BotHeaterCmd_pct > 25.0) AND (rZone04_BotCurrent_A < 0.4)) OR (rZone04_BotCurrent_A > 48.0) THEN
    bZone04_Bot_SCR_Flt := TRUE;
ELSE
    bZone04_Bot_SCR_Flt := FALSE;
END_IF;
(* Zone 05 Top & Bottom Thermocouple Range Diagnostics [-10 .. +420 deg C] & PT1 Filter *)
IF (rZone05_TopTemp_degC < -10.0) OR (rZone05_TopTemp_degC > 420.0) THEN
    bZone05_Top_SensorFlt := TRUE;
ELSE
    bZone05_Top_SensorFlt := FALSE;
    rZone05_Top_Filt_degC := rZone05_Top_Filt_degC + (rTs_s / (0.35 + rTs_s)) * (rZone05_TopTemp_degC - rZone05_Top_Filt_degC);
END_IF;
IF ((rZone05_TopHeaterCmd_pct > 25.0) AND (rZone05_TopCurrent_A < 0.4)) OR (rZone05_TopCurrent_A > 48.0) THEN
    bZone05_Top_SCR_Flt := TRUE;
ELSE
    bZone05_Top_SCR_Flt := FALSE;
END_IF;
IF (rZone05_BotTemp_degC < -10.0) OR (rZone05_BotTemp_degC > 420.0) THEN
    bZone05_Bot_SensorFlt := TRUE;
ELSE
    bZone05_Bot_SensorFlt := FALSE;
    rZone05_Bot_Filt_degC := rZone05_Bot_Filt_degC + (rTs_s / (0.35 + rTs_s)) * (rZone05_BotTemp_degC - rZone05_Bot_Filt_degC);
END_IF;
IF ((rZone05_BotHeaterCmd_pct > 25.0) AND (rZone05_BotCurrent_A < 0.4)) OR (rZone05_BotCurrent_A > 48.0) THEN
    bZone05_Bot_SCR_Flt := TRUE;
ELSE
    bZone05_Bot_SCR_Flt := FALSE;
END_IF;
(* Zone 06 Top & Bottom Thermocouple Range Diagnostics [-10 .. +420 deg C] & PT1 Filter *)
IF (rZone06_TopTemp_degC < -10.0) OR (rZone06_TopTemp_degC > 420.0) THEN
    bZone06_Top_SensorFlt := TRUE;
ELSE
    bZone06_Top_SensorFlt := FALSE;
    rZone06_Top_Filt_degC := rZone06_Top_Filt_degC + (rTs_s / (0.35 + rTs_s)) * (rZone06_TopTemp_degC - rZone06_Top_Filt_degC);
END_IF;
IF ((rZone06_TopHeaterCmd_pct > 25.0) AND (rZone06_TopCurrent_A < 0.4)) OR (rZone06_TopCurrent_A > 48.0) THEN
    bZone06_Top_SCR_Flt := TRUE;
ELSE
    bZone06_Top_SCR_Flt := FALSE;
END_IF;
IF (rZone06_BotTemp_degC < -10.0) OR (rZone06_BotTemp_degC > 420.0) THEN
    bZone06_Bot_SensorFlt := TRUE;
ELSE
    bZone06_Bot_SensorFlt := FALSE;
    rZone06_Bot_Filt_degC := rZone06_Bot_Filt_degC + (rTs_s / (0.35 + rTs_s)) * (rZone06_BotTemp_degC - rZone06_Bot_Filt_degC);
END_IF;
IF ((rZone06_BotHeaterCmd_pct > 25.0) AND (rZone06_BotCurrent_A < 0.4)) OR (rZone06_BotCurrent_A > 48.0) THEN
    bZone06_Bot_SCR_Flt := TRUE;
ELSE
    bZone06_Bot_SCR_Flt := FALSE;
END_IF;
(* Zone 07 Top & Bottom Thermocouple Range Diagnostics [-10 .. +420 deg C] & PT1 Filter *)
IF (rZone07_TopTemp_degC < -10.0) OR (rZone07_TopTemp_degC > 420.0) THEN
    bZone07_Top_SensorFlt := TRUE;
ELSE
    bZone07_Top_SensorFlt := FALSE;
    rZone07_Top_Filt_degC := rZone07_Top_Filt_degC + (rTs_s / (0.35 + rTs_s)) * (rZone07_TopTemp_degC - rZone07_Top_Filt_degC);
END_IF;
IF ((rZone07_TopHeaterCmd_pct > 25.0) AND (rZone07_TopCurrent_A < 0.4)) OR (rZone07_TopCurrent_A > 48.0) THEN
    bZone07_Top_SCR_Flt := TRUE;
ELSE
    bZone07_Top_SCR_Flt := FALSE;
END_IF;
IF (rZone07_BotTemp_degC < -10.0) OR (rZone07_BotTemp_degC > 420.0) THEN
    bZone07_Bot_SensorFlt := TRUE;
ELSE
    bZone07_Bot_SensorFlt := FALSE;
    rZone07_Bot_Filt_degC := rZone07_Bot_Filt_degC + (rTs_s / (0.35 + rTs_s)) * (rZone07_BotTemp_degC - rZone07_Bot_Filt_degC);
END_IF;
IF ((rZone07_BotHeaterCmd_pct > 25.0) AND (rZone07_BotCurrent_A < 0.4)) OR (rZone07_BotCurrent_A > 48.0) THEN
    bZone07_Bot_SCR_Flt := TRUE;
ELSE
    bZone07_Bot_SCR_Flt := FALSE;
END_IF;
(* Zone 08 Top & Bottom Thermocouple Range Diagnostics [-10 .. +420 deg C] & PT1 Filter *)
IF (rZone08_TopTemp_degC < -10.0) OR (rZone08_TopTemp_degC > 420.0) THEN
    bZone08_Top_SensorFlt := TRUE;
ELSE
    bZone08_Top_SensorFlt := FALSE;
    rZone08_Top_Filt_degC := rZone08_Top_Filt_degC + (rTs_s / (0.35 + rTs_s)) * (rZone08_TopTemp_degC - rZone08_Top_Filt_degC);
END_IF;
IF ((rZone08_TopHeaterCmd_pct > 25.0) AND (rZone08_TopCurrent_A < 0.4)) OR (rZone08_TopCurrent_A > 48.0) THEN
    bZone08_Top_SCR_Flt := TRUE;
ELSE
    bZone08_Top_SCR_Flt := FALSE;
END_IF;
IF (rZone08_BotTemp_degC < -10.0) OR (rZone08_BotTemp_degC > 420.0) THEN
    bZone08_Bot_SensorFlt := TRUE;
ELSE
    bZone08_Bot_SensorFlt := FALSE;
    rZone08_Bot_Filt_degC := rZone08_Bot_Filt_degC + (rTs_s / (0.35 + rTs_s)) * (rZone08_BotTemp_degC - rZone08_Bot_Filt_degC);
END_IF;
IF ((rZone08_BotHeaterCmd_pct > 25.0) AND (rZone08_BotCurrent_A < 0.4)) OR (rZone08_BotCurrent_A > 48.0) THEN
    bZone08_Bot_SCR_Flt := TRUE;
ELSE
    bZone08_Bot_SCR_Flt := FALSE;
END_IF;
(* Zone 09 Top & Bottom Thermocouple Range Diagnostics [-10 .. +420 deg C] & PT1 Filter *)
IF (rZone09_TopTemp_degC < -10.0) OR (rZone09_TopTemp_degC > 420.0) THEN
    bZone09_Top_SensorFlt := TRUE;
ELSE
    bZone09_Top_SensorFlt := FALSE;
    rZone09_Top_Filt_degC := rZone09_Top_Filt_degC + (rTs_s / (0.35 + rTs_s)) * (rZone09_TopTemp_degC - rZone09_Top_Filt_degC);
END_IF;
IF ((rZone09_TopHeaterCmd_pct > 25.0) AND (rZone09_TopCurrent_A < 0.4)) OR (rZone09_TopCurrent_A > 48.0) THEN
    bZone09_Top_SCR_Flt := TRUE;
ELSE
    bZone09_Top_SCR_Flt := FALSE;
END_IF;
IF (rZone09_BotTemp_degC < -10.0) OR (rZone09_BotTemp_degC > 420.0) THEN
    bZone09_Bot_SensorFlt := TRUE;
ELSE
    bZone09_Bot_SensorFlt := FALSE;
    rZone09_Bot_Filt_degC := rZone09_Bot_Filt_degC + (rTs_s / (0.35 + rTs_s)) * (rZone09_BotTemp_degC - rZone09_Bot_Filt_degC);
END_IF;
IF ((rZone09_BotHeaterCmd_pct > 25.0) AND (rZone09_BotCurrent_A < 0.4)) OR (rZone09_BotCurrent_A > 48.0) THEN
    bZone09_Bot_SCR_Flt := TRUE;
ELSE
    bZone09_Bot_SCR_Flt := FALSE;
END_IF;
(* Zone 10 Top & Bottom Thermocouple Range Diagnostics [-10 .. +420 deg C] & PT1 Filter *)
IF (rZone10_TopTemp_degC < -10.0) OR (rZone10_TopTemp_degC > 420.0) THEN
    bZone10_Top_SensorFlt := TRUE;
ELSE
    bZone10_Top_SensorFlt := FALSE;
    rZone10_Top_Filt_degC := rZone10_Top_Filt_degC + (rTs_s / (0.35 + rTs_s)) * (rZone10_TopTemp_degC - rZone10_Top_Filt_degC);
END_IF;
IF ((rZone10_TopHeaterCmd_pct > 25.0) AND (rZone10_TopCurrent_A < 0.4)) OR (rZone10_TopCurrent_A > 48.0) THEN
    bZone10_Top_SCR_Flt := TRUE;
ELSE
    bZone10_Top_SCR_Flt := FALSE;
END_IF;
IF (rZone10_BotTemp_degC < -10.0) OR (rZone10_BotTemp_degC > 420.0) THEN
    bZone10_Bot_SensorFlt := TRUE;
ELSE
    bZone10_Bot_SensorFlt := FALSE;
    rZone10_Bot_Filt_degC := rZone10_Bot_Filt_degC + (rTs_s / (0.35 + rTs_s)) * (rZone10_BotTemp_degC - rZone10_Bot_Filt_degC);
END_IF;
IF ((rZone10_BotHeaterCmd_pct > 25.0) AND (rZone10_BotCurrent_A < 0.4)) OR (rZone10_BotCurrent_A > 48.0) THEN
    bZone10_Bot_SCR_Flt := TRUE;
ELSE
    bZone10_Bot_SCR_Flt := FALSE;
END_IF;
(* Zone 11 Top & Bottom Thermocouple Range Diagnostics [-10 .. +420 deg C] & PT1 Filter *)
IF (rZone11_TopTemp_degC < -10.0) OR (rZone11_TopTemp_degC > 420.0) THEN
    bZone11_Top_SensorFlt := TRUE;
ELSE
    bZone11_Top_SensorFlt := FALSE;
    rZone11_Top_Filt_degC := rZone11_Top_Filt_degC + (rTs_s / (0.35 + rTs_s)) * (rZone11_TopTemp_degC - rZone11_Top_Filt_degC);
END_IF;
IF ((rZone11_TopHeaterCmd_pct > 25.0) AND (rZone11_TopCurrent_A < 0.4)) OR (rZone11_TopCurrent_A > 48.0) THEN
    bZone11_Top_SCR_Flt := TRUE;
ELSE
    bZone11_Top_SCR_Flt := FALSE;
END_IF;
IF (rZone11_BotTemp_degC < -10.0) OR (rZone11_BotTemp_degC > 420.0) THEN
    bZone11_Bot_SensorFlt := TRUE;
ELSE
    bZone11_Bot_SensorFlt := FALSE;
    rZone11_Bot_Filt_degC := rZone11_Bot_Filt_degC + (rTs_s / (0.35 + rTs_s)) * (rZone11_BotTemp_degC - rZone11_Bot_Filt_degC);
END_IF;
IF ((rZone11_BotHeaterCmd_pct > 25.0) AND (rZone11_BotCurrent_A < 0.4)) OR (rZone11_BotCurrent_A > 48.0) THEN
    bZone11_Bot_SCR_Flt := TRUE;
ELSE
    bZone11_Bot_SCR_Flt := FALSE;
END_IF;
(* Zone 12 Top & Bottom Thermocouple Range Diagnostics [-10 .. +420 deg C] & PT1 Filter *)
IF (rZone12_TopTemp_degC < -10.0) OR (rZone12_TopTemp_degC > 420.0) THEN
    bZone12_Top_SensorFlt := TRUE;
ELSE
    bZone12_Top_SensorFlt := FALSE;
    rZone12_Top_Filt_degC := rZone12_Top_Filt_degC + (rTs_s / (0.35 + rTs_s)) * (rZone12_TopTemp_degC - rZone12_Top_Filt_degC);
END_IF;
IF ((rZone12_TopHeaterCmd_pct > 25.0) AND (rZone12_TopCurrent_A < 0.4)) OR (rZone12_TopCurrent_A > 48.0) THEN
    bZone12_Top_SCR_Flt := TRUE;
ELSE
    bZone12_Top_SCR_Flt := FALSE;
END_IF;
IF (rZone12_BotTemp_degC < -10.0) OR (rZone12_BotTemp_degC > 420.0) THEN
    bZone12_Bot_SensorFlt := TRUE;
ELSE
    bZone12_Bot_SensorFlt := FALSE;
    rZone12_Bot_Filt_degC := rZone12_Bot_Filt_degC + (rTs_s / (0.35 + rTs_s)) * (rZone12_BotTemp_degC - rZone12_Bot_Filt_degC);
END_IF;
IF ((rZone12_BotHeaterCmd_pct > 25.0) AND (rZone12_BotCurrent_A < 0.4)) OR (rZone12_BotCurrent_A > 48.0) THEN
    bZone12_Bot_SCR_Flt := TRUE;
ELSE
    bZone12_Bot_SCR_Flt := FALSE;
END_IF;
(* Zone 13 Top & Bottom Thermocouple Range Diagnostics [-10 .. +420 deg C] & PT1 Filter *)
IF (rZone13_TopTemp_degC < -10.0) OR (rZone13_TopTemp_degC > 420.0) THEN
    bZone13_Top_SensorFlt := TRUE;
ELSE
    bZone13_Top_SensorFlt := FALSE;
    rZone13_Top_Filt_degC := rZone13_Top_Filt_degC + (rTs_s / (0.35 + rTs_s)) * (rZone13_TopTemp_degC - rZone13_Top_Filt_degC);
END_IF;
IF ((rZone13_TopHeaterCmd_pct > 25.0) AND (rZone13_TopCurrent_A < 0.4)) OR (rZone13_TopCurrent_A > 48.0) THEN
    bZone13_Top_SCR_Flt := TRUE;
ELSE
    bZone13_Top_SCR_Flt := FALSE;
END_IF;
IF (rZone13_BotTemp_degC < -10.0) OR (rZone13_BotTemp_degC > 420.0) THEN
    bZone13_Bot_SensorFlt := TRUE;
ELSE
    bZone13_Bot_SensorFlt := FALSE;
    rZone13_Bot_Filt_degC := rZone13_Bot_Filt_degC + (rTs_s / (0.35 + rTs_s)) * (rZone13_BotTemp_degC - rZone13_Bot_Filt_degC);
END_IF;
IF ((rZone13_BotHeaterCmd_pct > 25.0) AND (rZone13_BotCurrent_A < 0.4)) OR (rZone13_BotCurrent_A > 48.0) THEN
    bZone13_Bot_SCR_Flt := TRUE;
ELSE
    bZone13_Bot_SCR_Flt := FALSE;
END_IF;
(* Zone 14 Top & Bottom Thermocouple Range Diagnostics [-10 .. +420 deg C] & PT1 Filter *)
IF (rZone14_TopTemp_degC < -10.0) OR (rZone14_TopTemp_degC > 420.0) THEN
    bZone14_Top_SensorFlt := TRUE;
ELSE
    bZone14_Top_SensorFlt := FALSE;
    rZone14_Top_Filt_degC := rZone14_Top_Filt_degC + (rTs_s / (0.35 + rTs_s)) * (rZone14_TopTemp_degC - rZone14_Top_Filt_degC);
END_IF;
IF ((rZone14_TopHeaterCmd_pct > 25.0) AND (rZone14_TopCurrent_A < 0.4)) OR (rZone14_TopCurrent_A > 48.0) THEN
    bZone14_Top_SCR_Flt := TRUE;
ELSE
    bZone14_Top_SCR_Flt := FALSE;
END_IF;
IF (rZone14_BotTemp_degC < -10.0) OR (rZone14_BotTemp_degC > 420.0) THEN
    bZone14_Bot_SensorFlt := TRUE;
ELSE
    bZone14_Bot_SensorFlt := FALSE;
    rZone14_Bot_Filt_degC := rZone14_Bot_Filt_degC + (rTs_s / (0.35 + rTs_s)) * (rZone14_BotTemp_degC - rZone14_Bot_Filt_degC);
END_IF;
IF ((rZone14_BotHeaterCmd_pct > 25.0) AND (rZone14_BotCurrent_A < 0.4)) OR (rZone14_BotCurrent_A > 48.0) THEN
    bZone14_Bot_SCR_Flt := TRUE;
ELSE
    bZone14_Bot_SCR_Flt := FALSE;
END_IF;
(* Zone 15 Top & Bottom Thermocouple Range Diagnostics [-10 .. +420 deg C] & PT1 Filter *)
IF (rZone15_TopTemp_degC < -10.0) OR (rZone15_TopTemp_degC > 420.0) THEN
    bZone15_Top_SensorFlt := TRUE;
ELSE
    bZone15_Top_SensorFlt := FALSE;
    rZone15_Top_Filt_degC := rZone15_Top_Filt_degC + (rTs_s / (0.35 + rTs_s)) * (rZone15_TopTemp_degC - rZone15_Top_Filt_degC);
END_IF;
IF ((rZone15_TopHeaterCmd_pct > 25.0) AND (rZone15_TopCurrent_A < 0.4)) OR (rZone15_TopCurrent_A > 48.0) THEN
    bZone15_Top_SCR_Flt := TRUE;
ELSE
    bZone15_Top_SCR_Flt := FALSE;
END_IF;
IF (rZone15_BotTemp_degC < -10.0) OR (rZone15_BotTemp_degC > 420.0) THEN
    bZone15_Bot_SensorFlt := TRUE;
ELSE
    bZone15_Bot_SensorFlt := FALSE;
    rZone15_Bot_Filt_degC := rZone15_Bot_Filt_degC + (rTs_s / (0.35 + rTs_s)) * (rZone15_BotTemp_degC - rZone15_Bot_Filt_degC);
END_IF;
IF ((rZone15_BotHeaterCmd_pct > 25.0) AND (rZone15_BotCurrent_A < 0.4)) OR (rZone15_BotCurrent_A > 48.0) THEN
    bZone15_Bot_SCR_Flt := TRUE;
ELSE
    bZone15_Bot_SCR_Flt := FALSE;
END_IF;
(* Zone 16 Top & Bottom Thermocouple Range Diagnostics [-10 .. +420 deg C] & PT1 Filter *)
IF (rZone16_TopTemp_degC < -10.0) OR (rZone16_TopTemp_degC > 420.0) THEN
    bZone16_Top_SensorFlt := TRUE;
ELSE
    bZone16_Top_SensorFlt := FALSE;
    rZone16_Top_Filt_degC := rZone16_Top_Filt_degC + (rTs_s / (0.35 + rTs_s)) * (rZone16_TopTemp_degC - rZone16_Top_Filt_degC);
END_IF;
IF ((rZone16_TopHeaterCmd_pct > 25.0) AND (rZone16_TopCurrent_A < 0.4)) OR (rZone16_TopCurrent_A > 48.0) THEN
    bZone16_Top_SCR_Flt := TRUE;
ELSE
    bZone16_Top_SCR_Flt := FALSE;
END_IF;
IF (rZone16_BotTemp_degC < -10.0) OR (rZone16_BotTemp_degC > 420.0) THEN
    bZone16_Bot_SensorFlt := TRUE;
ELSE
    bZone16_Bot_SensorFlt := FALSE;
    rZone16_Bot_Filt_degC := rZone16_Bot_Filt_degC + (rTs_s / (0.35 + rTs_s)) * (rZone16_BotTemp_degC - rZone16_Bot_Filt_degC);
END_IF;
IF ((rZone16_BotHeaterCmd_pct > 25.0) AND (rZone16_BotCurrent_A < 0.4)) OR (rZone16_BotCurrent_A > 48.0) THEN
    bZone16_Bot_SCR_Flt := TRUE;
ELSE
    bZone16_Bot_SCR_Flt := FALSE;
END_IF;

(* Filter Mesh Belt & Dual-Lane Pin-Chain Encoder Velocities [mm/s] *)
rBeltSpeedFilt_mm_s  := rBeltSpeedFilt_mm_s + (rTs_s / (0.12 + rTs_s)) * (rMeshBelt_SpeedFdbk_mm_s - rBeltSpeedFilt_mm_s);
rLane1SpeedFilt_mm_s := rLane1SpeedFilt_mm_s + (rTs_s / (0.12 + rTs_s)) * (rLane1Chain_SpeedFdbk_mm_s - rLane1SpeedFilt_mm_s);
rLane2SpeedFilt_mm_s := rLane2SpeedFilt_mm_s + (rTs_s / (0.12 + rTs_s)) * (rLane2Chain_SpeedFdbk_mm_s - rLane2SpeedFilt_mm_s);

(* ============================================================================ *)
(* PHASE 1B: 4x 2oo3 TRIPLE MODULAR REDUNDANCY (TMR) VOTING & DISCREPANCY LOGIC *)
(* ============================================================================ *)
(* --- TMR Triad: Pre-Reflow O2 [ppm] --- *)
(* Step 1: Out-of-range hardware validity per channel *)
IF (rO2_Pre_ChA_ppm < 0.0) OR (rO2_Pre_ChA_ppm > 250000.0) THEN bTMR_O2_Pre_ChA_Fault := TRUE; END_IF;
IF (rO2_Pre_ChB_ppm < 0.0) OR (rO2_Pre_ChB_ppm > 250000.0) THEN bTMR_O2_Pre_ChB_Fault := TRUE; END_IF;
IF (rO2_Pre_ChC_ppm < 0.0) OR (rO2_Pre_ChC_ppm > 250000.0) THEN bTMR_O2_Pre_ChC_Fault := TRUE; END_IF;

(* Step 2: Pairwise deviation evaluation & Discrepancy Timer integration [ms] *)
IF ABS(rO2_Pre_ChA_ppm - rO2_Pre_ChB_ppm) > rTMR_O2_Pre_Tol THEN
    rTMR_O2_Pre_DiscAB_ms := rTMR_O2_Pre_DiscAB_ms + rCycleTime_ms;
ELSE
    rTMR_O2_Pre_DiscAB_ms := 0.0;
END_IF;
IF ABS(rO2_Pre_ChB_ppm - rO2_Pre_ChC_ppm) > rTMR_O2_Pre_Tol THEN
    rTMR_O2_Pre_DiscBC_ms := rTMR_O2_Pre_DiscBC_ms + rCycleTime_ms;
ELSE
    rTMR_O2_Pre_DiscBC_ms := 0.0;
END_IF;
IF ABS(rO2_Pre_ChA_ppm - rO2_Pre_ChC_ppm) > rTMR_O2_Pre_Tol THEN
    rTMR_O2_Pre_DiscAC_ms := rTMR_O2_Pre_DiscAC_ms + rCycleTime_ms;
ELSE
    rTMR_O2_Pre_DiscAC_ms := 0.0;
END_IF;

(* Step 3: Isolate single drifted channel when two pairs exceed discrepancy limit *)
IF (rTMR_O2_Pre_DiscAB_ms >= rTMR_O2_Pre_DiscLimit_ms) AND (rTMR_O2_Pre_DiscAC_ms >= rTMR_O2_Pre_DiscLimit_ms) AND (rTMR_O2_Pre_DiscBC_ms < rTMR_O2_Pre_DiscLimit_ms) THEN
    bTMR_O2_Pre_ChA_Fault := TRUE;
ELSIF (rTMR_O2_Pre_DiscAB_ms >= rTMR_O2_Pre_DiscLimit_ms) AND (rTMR_O2_Pre_DiscBC_ms >= rTMR_O2_Pre_DiscLimit_ms) AND (rTMR_O2_Pre_DiscAC_ms < rTMR_O2_Pre_DiscLimit_ms) THEN
    bTMR_O2_Pre_ChB_Fault := TRUE;
ELSIF (rTMR_O2_Pre_DiscAC_ms >= rTMR_O2_Pre_DiscLimit_ms) AND (rTMR_O2_Pre_DiscBC_ms >= rTMR_O2_Pre_DiscLimit_ms) AND (rTMR_O2_Pre_DiscAB_ms < rTMR_O2_Pre_DiscLimit_ms) THEN
    bTMR_O2_Pre_ChC_Fault := TRUE;
END_IF;

(* Bumpless Re-integration when channel returns inside physical & deviation bounds *)
IF bCmdClear THEN
    IF (rO2_Pre_ChA_ppm >= 0.0) AND (rO2_Pre_ChA_ppm <= 250000.0) AND (rTMR_O2_Pre_DiscAB_ms = 0.0) AND (rTMR_O2_Pre_DiscAC_ms = 0.0) THEN bTMR_O2_Pre_ChA_Fault := FALSE; END_IF;
    IF (rO2_Pre_ChB_ppm >= 0.0) AND (rO2_Pre_ChB_ppm <= 250000.0) AND (rTMR_O2_Pre_DiscAB_ms = 0.0) AND (rTMR_O2_Pre_DiscBC_ms = 0.0) THEN bTMR_O2_Pre_ChB_Fault := FALSE; END_IF;
    IF (rO2_Pre_ChC_ppm >= 0.0) AND (rO2_Pre_ChC_ppm <= 250000.0) AND (rTMR_O2_Pre_DiscAC_ms = 0.0) AND (rTMR_O2_Pre_DiscBC_ms = 0.0) THEN bTMR_O2_Pre_ChC_Fault := FALSE; END_IF;
END_IF;

(* Step 4: 2oo3 Median Voting / 1oo2 Bumpless Degradation / 2+ Fault Safe Fallback *)
IF (NOT bTMR_O2_Pre_ChA_Fault) AND (NOT bTMR_O2_Pre_ChB_Fault) AND (NOT bTMR_O2_Pre_ChC_Fault) THEN
    (* All 3 healthy: exact 2oo3 median selection *)
    IF ((rO2_Pre_ChA_ppm >= rO2_Pre_ChB_ppm) AND (rO2_Pre_ChA_ppm <= rO2_Pre_ChC_ppm)) OR ((rO2_Pre_ChA_ppm <= rO2_Pre_ChB_ppm) AND (rO2_Pre_ChA_ppm >= rO2_Pre_ChC_ppm)) THEN
        rVoted_O2_Pre_ppm := rO2_Pre_ChA_ppm;
    ELSIF ((rO2_Pre_ChB_ppm >= rO2_Pre_ChA_ppm) AND (rO2_Pre_ChB_ppm <= rO2_Pre_ChC_ppm)) OR ((rO2_Pre_ChB_ppm <= rO2_Pre_ChA_ppm) AND (rO2_Pre_ChB_ppm >= rO2_Pre_ChC_ppm)) THEN
        rVoted_O2_Pre_ppm := rO2_Pre_ChB_ppm;
    ELSE
        rVoted_O2_Pre_ppm := rO2_Pre_ChC_ppm;
    END_IF;
    bTMR_O2_Pre_Degraded := FALSE;
    bTMR_O2_Pre_Tripped  := FALSE;
    iTMR_O2_Pre_Mode     := 3;
    rTMR_O2_Pre_LastGood := rVoted_O2_Pre_ppm;
ELSIF bTMR_O2_Pre_ChA_Fault AND (NOT bTMR_O2_Pre_ChB_Fault) AND (NOT bTMR_O2_Pre_ChC_Fault) THEN
    (* 1oo2 Degraded: ChB & ChC active, bumpless blend *)
    rTmpVal := 0.5 * (rO2_Pre_ChB_ppm + rO2_Pre_ChC_ppm);
    rVoted_O2_Pre_ppm := rTMR_O2_Pre_LastGood + 0.25 * (rTmpVal - rTMR_O2_Pre_LastGood);
    bTMR_O2_Pre_Degraded := TRUE;
    bTMR_O2_Pre_Tripped  := FALSE;
    iTMR_O2_Pre_Mode     := 2;
    rTMR_O2_Pre_LastGood := rVoted_O2_Pre_ppm;
ELSIF (NOT bTMR_O2_Pre_ChA_Fault) AND bTMR_O2_Pre_ChB_Fault AND (NOT bTMR_O2_Pre_ChC_Fault) THEN
    (* 1oo2 Degraded: ChA & ChC active *)
    rTmpVal := 0.5 * (rO2_Pre_ChA_ppm + rO2_Pre_ChC_ppm);
    rVoted_O2_Pre_ppm := rTMR_O2_Pre_LastGood + 0.25 * (rTmpVal - rTMR_O2_Pre_LastGood);
    bTMR_O2_Pre_Degraded := TRUE;
    bTMR_O2_Pre_Tripped  := FALSE;
    iTMR_O2_Pre_Mode     := 2;
    rTMR_O2_Pre_LastGood := rVoted_O2_Pre_ppm;
ELSIF (NOT bTMR_O2_Pre_ChA_Fault) AND (NOT bTMR_O2_Pre_ChB_Fault) AND bTMR_O2_Pre_ChC_Fault THEN
    (* 1oo2 Degraded: ChA & ChB active *)
    rTmpVal := 0.5 * (rO2_Pre_ChA_ppm + rO2_Pre_ChB_ppm);
    rVoted_O2_Pre_ppm := rTMR_O2_Pre_LastGood + 0.25 * (rTmpVal - rTMR_O2_Pre_LastGood);
    bTMR_O2_Pre_Degraded := TRUE;
    bTMR_O2_Pre_Tripped  := FALSE;
    iTMR_O2_Pre_Mode     := 2;
    rTMR_O2_Pre_LastGood := rVoted_O2_Pre_ppm;
ELSE
    (* 2 or 3 channels failed: Trip TMR triad & hold bumpless safe value *)
    rVoted_O2_Pre_ppm := rTMR_O2_Pre_LastGood;
    bTMR_O2_Pre_Degraded := TRUE;
    bTMR_O2_Pre_Tripped  := TRUE;
    iTMR_O2_Pre_Mode     := 0;
END_IF;

(* --- TMR Triad: Peak Zone O2 [ppm] --- *)
(* Step 1: Out-of-range hardware validity per channel *)
IF (rO2_Peak_ChA_ppm < 0.0) OR (rO2_Peak_ChA_ppm > 250000.0) THEN bTMR_O2_Peak_ChA_Fault := TRUE; END_IF;
IF (rO2_Peak_ChB_ppm < 0.0) OR (rO2_Peak_ChB_ppm > 250000.0) THEN bTMR_O2_Peak_ChB_Fault := TRUE; END_IF;
IF (rO2_Peak_ChC_ppm < 0.0) OR (rO2_Peak_ChC_ppm > 250000.0) THEN bTMR_O2_Peak_ChC_Fault := TRUE; END_IF;

(* Step 2: Pairwise deviation evaluation & Discrepancy Timer integration [ms] *)
IF ABS(rO2_Peak_ChA_ppm - rO2_Peak_ChB_ppm) > rTMR_O2_Peak_Tol THEN
    rTMR_O2_Peak_DiscAB_ms := rTMR_O2_Peak_DiscAB_ms + rCycleTime_ms;
ELSE
    rTMR_O2_Peak_DiscAB_ms := 0.0;
END_IF;
IF ABS(rO2_Peak_ChB_ppm - rO2_Peak_ChC_ppm) > rTMR_O2_Peak_Tol THEN
    rTMR_O2_Peak_DiscBC_ms := rTMR_O2_Peak_DiscBC_ms + rCycleTime_ms;
ELSE
    rTMR_O2_Peak_DiscBC_ms := 0.0;
END_IF;
IF ABS(rO2_Peak_ChA_ppm - rO2_Peak_ChC_ppm) > rTMR_O2_Peak_Tol THEN
    rTMR_O2_Peak_DiscAC_ms := rTMR_O2_Peak_DiscAC_ms + rCycleTime_ms;
ELSE
    rTMR_O2_Peak_DiscAC_ms := 0.0;
END_IF;

(* Step 3: Isolate single drifted channel when two pairs exceed discrepancy limit *)
IF (rTMR_O2_Peak_DiscAB_ms >= rTMR_O2_Peak_DiscLimit_ms) AND (rTMR_O2_Peak_DiscAC_ms >= rTMR_O2_Peak_DiscLimit_ms) AND (rTMR_O2_Peak_DiscBC_ms < rTMR_O2_Peak_DiscLimit_ms) THEN
    bTMR_O2_Peak_ChA_Fault := TRUE;
ELSIF (rTMR_O2_Peak_DiscAB_ms >= rTMR_O2_Peak_DiscLimit_ms) AND (rTMR_O2_Peak_DiscBC_ms >= rTMR_O2_Peak_DiscLimit_ms) AND (rTMR_O2_Peak_DiscAC_ms < rTMR_O2_Peak_DiscLimit_ms) THEN
    bTMR_O2_Peak_ChB_Fault := TRUE;
ELSIF (rTMR_O2_Peak_DiscAC_ms >= rTMR_O2_Peak_DiscLimit_ms) AND (rTMR_O2_Peak_DiscBC_ms >= rTMR_O2_Peak_DiscLimit_ms) AND (rTMR_O2_Peak_DiscAB_ms < rTMR_O2_Peak_DiscLimit_ms) THEN
    bTMR_O2_Peak_ChC_Fault := TRUE;
END_IF;

(* Bumpless Re-integration when channel returns inside physical & deviation bounds *)
IF bCmdClear THEN
    IF (rO2_Peak_ChA_ppm >= 0.0) AND (rO2_Peak_ChA_ppm <= 250000.0) AND (rTMR_O2_Peak_DiscAB_ms = 0.0) AND (rTMR_O2_Peak_DiscAC_ms = 0.0) THEN bTMR_O2_Peak_ChA_Fault := FALSE; END_IF;
    IF (rO2_Peak_ChB_ppm >= 0.0) AND (rO2_Peak_ChB_ppm <= 250000.0) AND (rTMR_O2_Peak_DiscAB_ms = 0.0) AND (rTMR_O2_Peak_DiscBC_ms = 0.0) THEN bTMR_O2_Peak_ChB_Fault := FALSE; END_IF;
    IF (rO2_Peak_ChC_ppm >= 0.0) AND (rO2_Peak_ChC_ppm <= 250000.0) AND (rTMR_O2_Peak_DiscAC_ms = 0.0) AND (rTMR_O2_Peak_DiscBC_ms = 0.0) THEN bTMR_O2_Peak_ChC_Fault := FALSE; END_IF;
END_IF;

(* Step 4: 2oo3 Median Voting / 1oo2 Bumpless Degradation / 2+ Fault Safe Fallback *)
IF (NOT bTMR_O2_Peak_ChA_Fault) AND (NOT bTMR_O2_Peak_ChB_Fault) AND (NOT bTMR_O2_Peak_ChC_Fault) THEN
    (* All 3 healthy: exact 2oo3 median selection *)
    IF ((rO2_Peak_ChA_ppm >= rO2_Peak_ChB_ppm) AND (rO2_Peak_ChA_ppm <= rO2_Peak_ChC_ppm)) OR ((rO2_Peak_ChA_ppm <= rO2_Peak_ChB_ppm) AND (rO2_Peak_ChA_ppm >= rO2_Peak_ChC_ppm)) THEN
        rVoted_O2_Peak_ppm := rO2_Peak_ChA_ppm;
    ELSIF ((rO2_Peak_ChB_ppm >= rO2_Peak_ChA_ppm) AND (rO2_Peak_ChB_ppm <= rO2_Peak_ChC_ppm)) OR ((rO2_Peak_ChB_ppm <= rO2_Peak_ChA_ppm) AND (rO2_Peak_ChB_ppm >= rO2_Peak_ChC_ppm)) THEN
        rVoted_O2_Peak_ppm := rO2_Peak_ChB_ppm;
    ELSE
        rVoted_O2_Peak_ppm := rO2_Peak_ChC_ppm;
    END_IF;
    bTMR_O2_Peak_Degraded := FALSE;
    bTMR_O2_Peak_Tripped  := FALSE;
    iTMR_O2_Peak_Mode     := 3;
    rTMR_O2_Peak_LastGood := rVoted_O2_Peak_ppm;
ELSIF bTMR_O2_Peak_ChA_Fault AND (NOT bTMR_O2_Peak_ChB_Fault) AND (NOT bTMR_O2_Peak_ChC_Fault) THEN
    (* 1oo2 Degraded: ChB & ChC active, bumpless blend *)
    rTmpVal := 0.5 * (rO2_Peak_ChB_ppm + rO2_Peak_ChC_ppm);
    rVoted_O2_Peak_ppm := rTMR_O2_Peak_LastGood + 0.25 * (rTmpVal - rTMR_O2_Peak_LastGood);
    bTMR_O2_Peak_Degraded := TRUE;
    bTMR_O2_Peak_Tripped  := FALSE;
    iTMR_O2_Peak_Mode     := 2;
    rTMR_O2_Peak_LastGood := rVoted_O2_Peak_ppm;
ELSIF (NOT bTMR_O2_Peak_ChA_Fault) AND bTMR_O2_Peak_ChB_Fault AND (NOT bTMR_O2_Peak_ChC_Fault) THEN
    (* 1oo2 Degraded: ChA & ChC active *)
    rTmpVal := 0.5 * (rO2_Peak_ChA_ppm + rO2_Peak_ChC_ppm);
    rVoted_O2_Peak_ppm := rTMR_O2_Peak_LastGood + 0.25 * (rTmpVal - rTMR_O2_Peak_LastGood);
    bTMR_O2_Peak_Degraded := TRUE;
    bTMR_O2_Peak_Tripped  := FALSE;
    iTMR_O2_Peak_Mode     := 2;
    rTMR_O2_Peak_LastGood := rVoted_O2_Peak_ppm;
ELSIF (NOT bTMR_O2_Peak_ChA_Fault) AND (NOT bTMR_O2_Peak_ChB_Fault) AND bTMR_O2_Peak_ChC_Fault THEN
    (* 1oo2 Degraded: ChA & ChB active *)
    rTmpVal := 0.5 * (rO2_Peak_ChA_ppm + rO2_Peak_ChB_ppm);
    rVoted_O2_Peak_ppm := rTMR_O2_Peak_LastGood + 0.25 * (rTmpVal - rTMR_O2_Peak_LastGood);
    bTMR_O2_Peak_Degraded := TRUE;
    bTMR_O2_Peak_Tripped  := FALSE;
    iTMR_O2_Peak_Mode     := 2;
    rTMR_O2_Peak_LastGood := rVoted_O2_Peak_ppm;
ELSE
    (* 2 or 3 channels failed: Trip TMR triad & hold bumpless safe value *)
    rVoted_O2_Peak_ppm := rTMR_O2_Peak_LastGood;
    bTMR_O2_Peak_Degraded := TRUE;
    bTMR_O2_Peak_Tripped  := TRUE;
    iTMR_O2_Peak_Mode     := 0;
END_IF;

(* --- TMR Triad: Peak Thermal Core [deg C] --- *)
(* Step 1: Out-of-range hardware validity per channel *)
IF (rPeakThermal_ChA_degC < -10.0) OR (rPeakThermal_ChA_degC > 420.0) THEN bTMR_PeakTemp_ChA_Fault := TRUE; END_IF;
IF (rPeakThermal_ChB_degC < -10.0) OR (rPeakThermal_ChB_degC > 420.0) THEN bTMR_PeakTemp_ChB_Fault := TRUE; END_IF;
IF (rPeakThermal_ChC_degC < -10.0) OR (rPeakThermal_ChC_degC > 420.0) THEN bTMR_PeakTemp_ChC_Fault := TRUE; END_IF;

(* Step 2: Pairwise deviation evaluation & Discrepancy Timer integration [ms] *)
IF ABS(rPeakThermal_ChA_degC - rPeakThermal_ChB_degC) > rTMR_PeakTemp_Tol THEN
    rTMR_PeakTemp_DiscAB_ms := rTMR_PeakTemp_DiscAB_ms + rCycleTime_ms;
ELSE
    rTMR_PeakTemp_DiscAB_ms := 0.0;
END_IF;
IF ABS(rPeakThermal_ChB_degC - rPeakThermal_ChC_degC) > rTMR_PeakTemp_Tol THEN
    rTMR_PeakTemp_DiscBC_ms := rTMR_PeakTemp_DiscBC_ms + rCycleTime_ms;
ELSE
    rTMR_PeakTemp_DiscBC_ms := 0.0;
END_IF;
IF ABS(rPeakThermal_ChA_degC - rPeakThermal_ChC_degC) > rTMR_PeakTemp_Tol THEN
    rTMR_PeakTemp_DiscAC_ms := rTMR_PeakTemp_DiscAC_ms + rCycleTime_ms;
ELSE
    rTMR_PeakTemp_DiscAC_ms := 0.0;
END_IF;

(* Step 3: Isolate single drifted channel when two pairs exceed discrepancy limit *)
IF (rTMR_PeakTemp_DiscAB_ms >= rTMR_PeakTemp_DiscLimit_ms) AND (rTMR_PeakTemp_DiscAC_ms >= rTMR_PeakTemp_DiscLimit_ms) AND (rTMR_PeakTemp_DiscBC_ms < rTMR_PeakTemp_DiscLimit_ms) THEN
    bTMR_PeakTemp_ChA_Fault := TRUE;
ELSIF (rTMR_PeakTemp_DiscAB_ms >= rTMR_PeakTemp_DiscLimit_ms) AND (rTMR_PeakTemp_DiscBC_ms >= rTMR_PeakTemp_DiscLimit_ms) AND (rTMR_PeakTemp_DiscAC_ms < rTMR_PeakTemp_DiscLimit_ms) THEN
    bTMR_PeakTemp_ChB_Fault := TRUE;
ELSIF (rTMR_PeakTemp_DiscAC_ms >= rTMR_PeakTemp_DiscLimit_ms) AND (rTMR_PeakTemp_DiscBC_ms >= rTMR_PeakTemp_DiscLimit_ms) AND (rTMR_PeakTemp_DiscAB_ms < rTMR_PeakTemp_DiscLimit_ms) THEN
    bTMR_PeakTemp_ChC_Fault := TRUE;
END_IF;

(* Bumpless Re-integration when channel returns inside physical & deviation bounds *)
IF bCmdClear THEN
    IF (rPeakThermal_ChA_degC >= -10.0) AND (rPeakThermal_ChA_degC <= 420.0) AND (rTMR_PeakTemp_DiscAB_ms = 0.0) AND (rTMR_PeakTemp_DiscAC_ms = 0.0) THEN bTMR_PeakTemp_ChA_Fault := FALSE; END_IF;
    IF (rPeakThermal_ChB_degC >= -10.0) AND (rPeakThermal_ChB_degC <= 420.0) AND (rTMR_PeakTemp_DiscAB_ms = 0.0) AND (rTMR_PeakTemp_DiscBC_ms = 0.0) THEN bTMR_PeakTemp_ChB_Fault := FALSE; END_IF;
    IF (rPeakThermal_ChC_degC >= -10.0) AND (rPeakThermal_ChC_degC <= 420.0) AND (rTMR_PeakTemp_DiscAC_ms = 0.0) AND (rTMR_PeakTemp_DiscBC_ms = 0.0) THEN bTMR_PeakTemp_ChC_Fault := FALSE; END_IF;
END_IF;

(* Step 4: 2oo3 Median Voting / 1oo2 Bumpless Degradation / 2+ Fault Safe Fallback *)
IF (NOT bTMR_PeakTemp_ChA_Fault) AND (NOT bTMR_PeakTemp_ChB_Fault) AND (NOT bTMR_PeakTemp_ChC_Fault) THEN
    (* All 3 healthy: exact 2oo3 median selection *)
    IF ((rPeakThermal_ChA_degC >= rPeakThermal_ChB_degC) AND (rPeakThermal_ChA_degC <= rPeakThermal_ChC_degC)) OR ((rPeakThermal_ChA_degC <= rPeakThermal_ChB_degC) AND (rPeakThermal_ChA_degC >= rPeakThermal_ChC_degC)) THEN
        rVoted_PeakTemp_degC := rPeakThermal_ChA_degC;
    ELSIF ((rPeakThermal_ChB_degC >= rPeakThermal_ChA_degC) AND (rPeakThermal_ChB_degC <= rPeakThermal_ChC_degC)) OR ((rPeakThermal_ChB_degC <= rPeakThermal_ChA_degC) AND (rPeakThermal_ChB_degC >= rPeakThermal_ChC_degC)) THEN
        rVoted_PeakTemp_degC := rPeakThermal_ChB_degC;
    ELSE
        rVoted_PeakTemp_degC := rPeakThermal_ChC_degC;
    END_IF;
    bTMR_PeakTemp_Degraded := FALSE;
    bTMR_PeakTemp_Tripped  := FALSE;
    iTMR_PeakTemp_Mode     := 3;
    rTMR_PeakTemp_LastGood := rVoted_PeakTemp_degC;
ELSIF bTMR_PeakTemp_ChA_Fault AND (NOT bTMR_PeakTemp_ChB_Fault) AND (NOT bTMR_PeakTemp_ChC_Fault) THEN
    (* 1oo2 Degraded: ChB & ChC active, bumpless blend *)
    rTmpVal := 0.5 * (rPeakThermal_ChB_degC + rPeakThermal_ChC_degC);
    rVoted_PeakTemp_degC := rTMR_PeakTemp_LastGood + 0.25 * (rTmpVal - rTMR_PeakTemp_LastGood);
    bTMR_PeakTemp_Degraded := TRUE;
    bTMR_PeakTemp_Tripped  := FALSE;
    iTMR_PeakTemp_Mode     := 2;
    rTMR_PeakTemp_LastGood := rVoted_PeakTemp_degC;
ELSIF (NOT bTMR_PeakTemp_ChA_Fault) AND bTMR_PeakTemp_ChB_Fault AND (NOT bTMR_PeakTemp_ChC_Fault) THEN
    (* 1oo2 Degraded: ChA & ChC active *)
    rTmpVal := 0.5 * (rPeakThermal_ChA_degC + rPeakThermal_ChC_degC);
    rVoted_PeakTemp_degC := rTMR_PeakTemp_LastGood + 0.25 * (rTmpVal - rTMR_PeakTemp_LastGood);
    bTMR_PeakTemp_Degraded := TRUE;
    bTMR_PeakTemp_Tripped  := FALSE;
    iTMR_PeakTemp_Mode     := 2;
    rTMR_PeakTemp_LastGood := rVoted_PeakTemp_degC;
ELSIF (NOT bTMR_PeakTemp_ChA_Fault) AND (NOT bTMR_PeakTemp_ChB_Fault) AND bTMR_PeakTemp_ChC_Fault THEN
    (* 1oo2 Degraded: ChA & ChB active *)
    rTmpVal := 0.5 * (rPeakThermal_ChA_degC + rPeakThermal_ChB_degC);
    rVoted_PeakTemp_degC := rTMR_PeakTemp_LastGood + 0.25 * (rTmpVal - rTMR_PeakTemp_LastGood);
    bTMR_PeakTemp_Degraded := TRUE;
    bTMR_PeakTemp_Tripped  := FALSE;
    iTMR_PeakTemp_Mode     := 2;
    rTMR_PeakTemp_LastGood := rVoted_PeakTemp_degC;
ELSE
    (* 2 or 3 channels failed: Trip TMR triad & hold bumpless safe value *)
    rVoted_PeakTemp_degC := rTMR_PeakTemp_LastGood;
    bTMR_PeakTemp_Degraded := TRUE;
    bTMR_PeakTemp_Tripped  := TRUE;
    iTMR_PeakTemp_Mode     := 0;
END_IF;

(* --- TMR Triad: N2 Header Pressure [Pa] --- *)
(* Step 1: Out-of-range hardware validity per channel *)
IF (rN2_Press_ChA_Pa < 0.0) OR (rN2_Press_ChA_Pa > 1200000.0) THEN bTMR_N2_Press_ChA_Fault := TRUE; END_IF;
IF (rN2_Press_ChB_Pa < 0.0) OR (rN2_Press_ChB_Pa > 1200000.0) THEN bTMR_N2_Press_ChB_Fault := TRUE; END_IF;
IF (rN2_Press_ChC_Pa < 0.0) OR (rN2_Press_ChC_Pa > 1200000.0) THEN bTMR_N2_Press_ChC_Fault := TRUE; END_IF;

(* Step 2: Pairwise deviation evaluation & Discrepancy Timer integration [ms] *)
IF ABS(rN2_Press_ChA_Pa - rN2_Press_ChB_Pa) > rTMR_N2_Press_Tol THEN
    rTMR_N2_Press_DiscAB_ms := rTMR_N2_Press_DiscAB_ms + rCycleTime_ms;
ELSE
    rTMR_N2_Press_DiscAB_ms := 0.0;
END_IF;
IF ABS(rN2_Press_ChB_Pa - rN2_Press_ChC_Pa) > rTMR_N2_Press_Tol THEN
    rTMR_N2_Press_DiscBC_ms := rTMR_N2_Press_DiscBC_ms + rCycleTime_ms;
ELSE
    rTMR_N2_Press_DiscBC_ms := 0.0;
END_IF;
IF ABS(rN2_Press_ChA_Pa - rN2_Press_ChC_Pa) > rTMR_N2_Press_Tol THEN
    rTMR_N2_Press_DiscAC_ms := rTMR_N2_Press_DiscAC_ms + rCycleTime_ms;
ELSE
    rTMR_N2_Press_DiscAC_ms := 0.0;
END_IF;

(* Step 3: Isolate single drifted channel when two pairs exceed discrepancy limit *)
IF (rTMR_N2_Press_DiscAB_ms >= rTMR_N2_Press_DiscLimit_ms) AND (rTMR_N2_Press_DiscAC_ms >= rTMR_N2_Press_DiscLimit_ms) AND (rTMR_N2_Press_DiscBC_ms < rTMR_N2_Press_DiscLimit_ms) THEN
    bTMR_N2_Press_ChA_Fault := TRUE;
ELSIF (rTMR_N2_Press_DiscAB_ms >= rTMR_N2_Press_DiscLimit_ms) AND (rTMR_N2_Press_DiscBC_ms >= rTMR_N2_Press_DiscLimit_ms) AND (rTMR_N2_Press_DiscAC_ms < rTMR_N2_Press_DiscLimit_ms) THEN
    bTMR_N2_Press_ChB_Fault := TRUE;
ELSIF (rTMR_N2_Press_DiscAC_ms >= rTMR_N2_Press_DiscLimit_ms) AND (rTMR_N2_Press_DiscBC_ms >= rTMR_N2_Press_DiscLimit_ms) AND (rTMR_N2_Press_DiscAB_ms < rTMR_N2_Press_DiscLimit_ms) THEN
    bTMR_N2_Press_ChC_Fault := TRUE;
END_IF;

(* Bumpless Re-integration when channel returns inside physical & deviation bounds *)
IF bCmdClear THEN
    IF (rN2_Press_ChA_Pa >= 0.0) AND (rN2_Press_ChA_Pa <= 1200000.0) AND (rTMR_N2_Press_DiscAB_ms = 0.0) AND (rTMR_N2_Press_DiscAC_ms = 0.0) THEN bTMR_N2_Press_ChA_Fault := FALSE; END_IF;
    IF (rN2_Press_ChB_Pa >= 0.0) AND (rN2_Press_ChB_Pa <= 1200000.0) AND (rTMR_N2_Press_DiscAB_ms = 0.0) AND (rTMR_N2_Press_DiscBC_ms = 0.0) THEN bTMR_N2_Press_ChB_Fault := FALSE; END_IF;
    IF (rN2_Press_ChC_Pa >= 0.0) AND (rN2_Press_ChC_Pa <= 1200000.0) AND (rTMR_N2_Press_DiscAC_ms = 0.0) AND (rTMR_N2_Press_DiscBC_ms = 0.0) THEN bTMR_N2_Press_ChC_Fault := FALSE; END_IF;
END_IF;

(* Step 4: 2oo3 Median Voting / 1oo2 Bumpless Degradation / 2+ Fault Safe Fallback *)
IF (NOT bTMR_N2_Press_ChA_Fault) AND (NOT bTMR_N2_Press_ChB_Fault) AND (NOT bTMR_N2_Press_ChC_Fault) THEN
    (* All 3 healthy: exact 2oo3 median selection *)
    IF ((rN2_Press_ChA_Pa >= rN2_Press_ChB_Pa) AND (rN2_Press_ChA_Pa <= rN2_Press_ChC_Pa)) OR ((rN2_Press_ChA_Pa <= rN2_Press_ChB_Pa) AND (rN2_Press_ChA_Pa >= rN2_Press_ChC_Pa)) THEN
        rVoted_N2_Press_Pa := rN2_Press_ChA_Pa;
    ELSIF ((rN2_Press_ChB_Pa >= rN2_Press_ChA_Pa) AND (rN2_Press_ChB_Pa <= rN2_Press_ChC_Pa)) OR ((rN2_Press_ChB_Pa <= rN2_Press_ChA_Pa) AND (rN2_Press_ChB_Pa >= rN2_Press_ChC_Pa)) THEN
        rVoted_N2_Press_Pa := rN2_Press_ChB_Pa;
    ELSE
        rVoted_N2_Press_Pa := rN2_Press_ChC_Pa;
    END_IF;
    bTMR_N2_Press_Degraded := FALSE;
    bTMR_N2_Press_Tripped  := FALSE;
    iTMR_N2_Press_Mode     := 3;
    rTMR_N2_Press_LastGood := rVoted_N2_Press_Pa;
ELSIF bTMR_N2_Press_ChA_Fault AND (NOT bTMR_N2_Press_ChB_Fault) AND (NOT bTMR_N2_Press_ChC_Fault) THEN
    (* 1oo2 Degraded: ChB & ChC active, bumpless blend *)
    rTmpVal := 0.5 * (rN2_Press_ChB_Pa + rN2_Press_ChC_Pa);
    rVoted_N2_Press_Pa := rTMR_N2_Press_LastGood + 0.25 * (rTmpVal - rTMR_N2_Press_LastGood);
    bTMR_N2_Press_Degraded := TRUE;
    bTMR_N2_Press_Tripped  := FALSE;
    iTMR_N2_Press_Mode     := 2;
    rTMR_N2_Press_LastGood := rVoted_N2_Press_Pa;
ELSIF (NOT bTMR_N2_Press_ChA_Fault) AND bTMR_N2_Press_ChB_Fault AND (NOT bTMR_N2_Press_ChC_Fault) THEN
    (* 1oo2 Degraded: ChA & ChC active *)
    rTmpVal := 0.5 * (rN2_Press_ChA_Pa + rN2_Press_ChC_Pa);
    rVoted_N2_Press_Pa := rTMR_N2_Press_LastGood + 0.25 * (rTmpVal - rTMR_N2_Press_LastGood);
    bTMR_N2_Press_Degraded := TRUE;
    bTMR_N2_Press_Tripped  := FALSE;
    iTMR_N2_Press_Mode     := 2;
    rTMR_N2_Press_LastGood := rVoted_N2_Press_Pa;
ELSIF (NOT bTMR_N2_Press_ChA_Fault) AND (NOT bTMR_N2_Press_ChB_Fault) AND bTMR_N2_Press_ChC_Fault THEN
    (* 1oo2 Degraded: ChA & ChB active *)
    rTmpVal := 0.5 * (rN2_Press_ChA_Pa + rN2_Press_ChB_Pa);
    rVoted_N2_Press_Pa := rTMR_N2_Press_LastGood + 0.25 * (rTmpVal - rTMR_N2_Press_LastGood);
    bTMR_N2_Press_Degraded := TRUE;
    bTMR_N2_Press_Tripped  := FALSE;
    iTMR_N2_Press_Mode     := 2;
    rTMR_N2_Press_LastGood := rVoted_N2_Press_Pa;
ELSE
    (* 2 or 3 channels failed: Trip TMR triad & hold bumpless safe value *)
    rVoted_N2_Press_Pa := rTMR_N2_Press_LastGood;
    bTMR_N2_Press_Degraded := TRUE;
    bTMR_N2_Press_Tripped  := TRUE;
    iTMR_N2_Press_Mode     := 0;
END_IF;

(* ============================================================================ *)
(* PHASE 2: FIRST-PRINCIPLES CYBER-PHYSICAL 8x8 STATE-SPACE OBSERVER           *)
(*          x[k+1] = A*x[k] + B*u[k] + L*(y_meas - y_hat) + w_dist            *)
(*          y_hat[k] = C*x[k] + D*u[k]                                        *)
(* ============================================================================ *)

(* --- Phase 2A: Construct Measured Output Vector y_meas[0..7] & Disturbance --- *)
(* y_meas[0]: Preheat Group Mean Temp (Zones 1..4 Top/Bot average) [deg C] *)
y_meas[0] := 0.125 * (rZone01_Top_Filt_degC + rZone01_Bot_Filt_degC +
                      rZone02_Top_Filt_degC + rZone02_Bot_Filt_degC +
                      rZone03_Top_Filt_degC + rZone03_Bot_Filt_degC +
                      rZone04_Top_Filt_degC + rZone04_Bot_Filt_degC);
(* y_meas[1]: Soak Group Mean Temp (Zones 5..8 Top/Bot average) [deg C] *)
y_meas[1] := 0.125 * (rZone05_Top_Filt_degC + rZone05_Bot_Filt_degC +
                      rZone06_Top_Filt_degC + rZone06_Bot_Filt_degC +
                      rZone07_Top_Filt_degC + rZone07_Bot_Filt_degC +
                      rZone08_Top_Filt_degC + rZone08_Bot_Filt_degC);
(* y_meas[2]: Reflow Peak Group Mean Temp (Zones 9..16 weighted w/ 2oo3 Peak) [deg C] *)
y_meas[2] := 0.0625 * (rZone09_Top_Filt_degC + rZone09_Bot_Filt_degC +
                       rZone10_Top_Filt_degC + rZone10_Bot_Filt_degC +
                       rZone11_Top_Filt_degC + rZone11_Bot_Filt_degC +
                       rZone12_Top_Filt_degC + rZone12_Bot_Filt_degC +
                       rZone13_Top_Filt_degC + rZone13_Bot_Filt_degC +
                       rZone14_Top_Filt_degC + rZone14_Bot_Filt_degC +
                       rZone15_Top_Filt_degC + rZone15_Bot_Filt_degC +
                       rZone16_Top_Filt_degC + rZone16_Bot_Filt_degC);
y_meas[2] := 0.70 * y_meas[2] + 0.30 * rVoted_PeakTemp_degC;
(* y_meas[3]: Virtual PCB Surface Temp Proxy [deg C] *)
y_meas[3] := rCoupon_TopTemp_degC;
(* y_meas[4]: Virtual PCB Solder Core Temp Proxy [deg C] *)
y_meas[4] := rCoupon_CoreTemp_degC;
(* y_meas[5]: 2oo3 Voted Reflow Peak Residual O2 [ppm] *)
y_meas[5] := rVoted_O2_Peak_ppm;
(* y_meas[6]: Cooling Zone 1 Air Temperature [deg C] *)
y_meas[6] := rCool1_AirTemp_degC;
(* y_meas[7]: Cooling Zone 2 Air Temperature [deg C] *)
y_meas[7] := rCool2_AirTemp_degC;

(* --- Online Gain-Scheduled Matrix Adaptation (Conveyor Speed & Thermal Load) --- *)
(* Estimate convective coupling gain from PCB mass & belt velocity *)
IF rBoardMass_g > 50.0 THEN
    rTmpVal := 420.0 / rBoardMass_g;
ELSE
    rTmpVal := 1.0;
END_IF;
IF rTmpVal < 0.45 THEN rTmpVal := 0.45; END_IF;
IF rTmpVal > 2.20 THEN rTmpVal := 2.20; END_IF;

(* Update convective heat transfer coefficients [W/m2K] per blower VFD frequency *)
rConvCoeff_Z[1] := 51.0 * (0.40 + 0.60 * (LIMIT(15.0, rZone01_BlowerFdbk_Hz, 65.0) / 50.0));
rConvCoeff_Z[2] := 54.0 * (0.40 + 0.60 * (LIMIT(15.0, rZone02_BlowerFdbk_Hz, 65.0) / 50.0));
rConvCoeff_Z[3] := 57.0 * (0.40 + 0.60 * (LIMIT(15.0, rZone03_BlowerFdbk_Hz, 65.0) / 50.0));
rConvCoeff_Z[4] := 48.0 * (0.40 + 0.60 * (LIMIT(15.0, rZone04_BlowerFdbk_Hz, 65.0) / 50.0));
rConvCoeff_Z[5] := 51.0 * (0.40 + 0.60 * (LIMIT(15.0, rZone05_BlowerFdbk_Hz, 65.0) / 50.0));
rConvCoeff_Z[6] := 54.0 * (0.40 + 0.60 * (LIMIT(15.0, rZone06_BlowerFdbk_Hz, 65.0) / 50.0));
rConvCoeff_Z[7] := 57.0 * (0.40 + 0.60 * (LIMIT(15.0, rZone07_BlowerFdbk_Hz, 65.0) / 50.0));
rConvCoeff_Z[8] := 48.0 * (0.40 + 0.60 * (LIMIT(15.0, rZone08_BlowerFdbk_Hz, 65.0) / 50.0));
rConvCoeff_Z[9] := 86.5 * (0.40 + 0.60 * (LIMIT(15.0, rZone09_BlowerFdbk_Hz, 65.0) / 50.0));
rConvCoeff_Z[10] := 89.0 * (0.40 + 0.60 * (LIMIT(15.0, rZone10_BlowerFdbk_Hz, 65.0) / 50.0));
rConvCoeff_Z[11] := 91.5 * (0.40 + 0.60 * (LIMIT(15.0, rZone11_BlowerFdbk_Hz, 65.0) / 50.0));
rConvCoeff_Z[12] := 94.0 * (0.40 + 0.60 * (LIMIT(15.0, rZone12_BlowerFdbk_Hz, 65.0) / 50.0));
rConvCoeff_Z[13] := 91.5 * (0.40 + 0.60 * (LIMIT(15.0, rZone13_BlowerFdbk_Hz, 65.0) / 50.0));
rConvCoeff_Z[14] := 89.0 * (0.40 + 0.60 * (LIMIT(15.0, rZone14_BlowerFdbk_Hz, 65.0) / 50.0));
rConvCoeff_Z[15] := 86.5 * (0.40 + 0.60 * (LIMIT(15.0, rZone15_BlowerFdbk_Hz, 65.0) / 50.0));
rConvCoeff_Z[16] := 84.0 * (0.40 + 0.60 * (LIMIT(15.0, rZone16_BlowerFdbk_Hz, 65.0) / 50.0));

(* Adapt PCB state rows A_Mat[3,*] & A_Mat[4,*] for current PCB thermal capacitance *)
A_Mat[3,0] := 0.0110 * rTmpVal;
A_Mat[3,1] := 0.0145 * rTmpVal;
A_Mat[3,2] := 0.0220 * rTmpVal;
A_Mat[3,3] := 1.0 - (0.0475 * rTmpVal) - 0.0105;
A_Mat[4,3] := 0.0280 * rTmpVal;
A_Mat[4,4] := 1.0 - (0.0280 * rTmpVal) - 0.0110;
B_Mat[5,6] := -0.1450 * (0.85 + 0.15 * (rVoted_N2_Press_Pa / 550000.0));

(* Disturbance vector w_dist[0..7] from active board loading, N2 advection & ambient loss *)
w_dist[0] := -0.012 * INT_TO_LREAL(iBoardsInTunnel) - 0.008 * (x_k[0] - 25.0) * rTs_s;
w_dist[1] := -0.015 * INT_TO_LREAL(iBoardsInTunnel) - 0.007 * (x_k[1] - 25.0) * rTs_s;
w_dist[2] := -0.022 * INT_TO_LREAL(iBoardsInTunnel) - 0.009 * (x_k[2] - 25.0) * rTs_s;
w_dist[3] := -0.005 * (rBeltSpeedFilt_mm_s - rTargetBeltSpeed_mm_s);
w_dist[4] := -0.003 * (rBeltSpeedFilt_mm_s - rTargetBeltSpeed_mm_s);
w_dist[5] := 4.8 * (rBeltSpeedFilt_mm_s / 20.0) + 1.2 * (209000.0 - x_k[5]) * 0.00008;
w_dist[6] := 0.015 * (rChillerSupplyTemp_degC - 16.0) + 0.004 * (x_k[6] - 25.0);
w_dist[7] := 0.012 * (rChillerSupplyTemp_degC - 16.0) + 0.004 * (x_k[7] - 25.0);

(* --- Phase 2B: Explicit Unrolled 8x8 Output Model y_hat[k] = C*x[k] + D*u[k] --- *)
(* Output y_hat[0] explicit 8-state & 8-input projection *)
y_hat[0] := (C_Mat[0,0] * x_k[0] + C_Mat[0,1] * x_k[1] + C_Mat[0,2] * x_k[2] + C_Mat[0,3] * x_k[3] + C_Mat[0,4] * x_k[4] + C_Mat[0,5] * x_k[5] + C_Mat[0,6] * x_k[6] + C_Mat[0,7] * x_k[7])
          + (D_Mat[0,0] * u_k[0] + D_Mat[0,1] * u_k[1] + D_Mat[0,2] * u_k[2] + D_Mat[0,3] * u_k[3] + D_Mat[0,4] * u_k[4] + D_Mat[0,5] * u_k[5] + D_Mat[0,6] * u_k[6] + D_Mat[0,7] * u_k[7]);
y_innov[0] := y_meas[0] - y_hat[0];
(* Output y_hat[1] explicit 8-state & 8-input projection *)
y_hat[1] := (C_Mat[1,0] * x_k[0] + C_Mat[1,1] * x_k[1] + C_Mat[1,2] * x_k[2] + C_Mat[1,3] * x_k[3] + C_Mat[1,4] * x_k[4] + C_Mat[1,5] * x_k[5] + C_Mat[1,6] * x_k[6] + C_Mat[1,7] * x_k[7])
          + (D_Mat[1,0] * u_k[0] + D_Mat[1,1] * u_k[1] + D_Mat[1,2] * u_k[2] + D_Mat[1,3] * u_k[3] + D_Mat[1,4] * u_k[4] + D_Mat[1,5] * u_k[5] + D_Mat[1,6] * u_k[6] + D_Mat[1,7] * u_k[7]);
y_innov[1] := y_meas[1] - y_hat[1];
(* Output y_hat[2] explicit 8-state & 8-input projection *)
y_hat[2] := (C_Mat[2,0] * x_k[0] + C_Mat[2,1] * x_k[1] + C_Mat[2,2] * x_k[2] + C_Mat[2,3] * x_k[3] + C_Mat[2,4] * x_k[4] + C_Mat[2,5] * x_k[5] + C_Mat[2,6] * x_k[6] + C_Mat[2,7] * x_k[7])
          + (D_Mat[2,0] * u_k[0] + D_Mat[2,1] * u_k[1] + D_Mat[2,2] * u_k[2] + D_Mat[2,3] * u_k[3] + D_Mat[2,4] * u_k[4] + D_Mat[2,5] * u_k[5] + D_Mat[2,6] * u_k[6] + D_Mat[2,7] * u_k[7]);
y_innov[2] := y_meas[2] - y_hat[2];
(* Output y_hat[3] explicit 8-state & 8-input projection *)
y_hat[3] := (C_Mat[3,0] * x_k[0] + C_Mat[3,1] * x_k[1] + C_Mat[3,2] * x_k[2] + C_Mat[3,3] * x_k[3] + C_Mat[3,4] * x_k[4] + C_Mat[3,5] * x_k[5] + C_Mat[3,6] * x_k[6] + C_Mat[3,7] * x_k[7])
          + (D_Mat[3,0] * u_k[0] + D_Mat[3,1] * u_k[1] + D_Mat[3,2] * u_k[2] + D_Mat[3,3] * u_k[3] + D_Mat[3,4] * u_k[4] + D_Mat[3,5] * u_k[5] + D_Mat[3,6] * u_k[6] + D_Mat[3,7] * u_k[7]);
y_innov[3] := y_meas[3] - y_hat[3];
(* Output y_hat[4] explicit 8-state & 8-input projection *)
y_hat[4] := (C_Mat[4,0] * x_k[0] + C_Mat[4,1] * x_k[1] + C_Mat[4,2] * x_k[2] + C_Mat[4,3] * x_k[3] + C_Mat[4,4] * x_k[4] + C_Mat[4,5] * x_k[5] + C_Mat[4,6] * x_k[6] + C_Mat[4,7] * x_k[7])
          + (D_Mat[4,0] * u_k[0] + D_Mat[4,1] * u_k[1] + D_Mat[4,2] * u_k[2] + D_Mat[4,3] * u_k[3] + D_Mat[4,4] * u_k[4] + D_Mat[4,5] * u_k[5] + D_Mat[4,6] * u_k[6] + D_Mat[4,7] * u_k[7]);
y_innov[4] := y_meas[4] - y_hat[4];
(* Output y_hat[5] explicit 8-state & 8-input projection *)
y_hat[5] := (C_Mat[5,0] * x_k[0] + C_Mat[5,1] * x_k[1] + C_Mat[5,2] * x_k[2] + C_Mat[5,3] * x_k[3] + C_Mat[5,4] * x_k[4] + C_Mat[5,5] * x_k[5] + C_Mat[5,6] * x_k[6] + C_Mat[5,7] * x_k[7])
          + (D_Mat[5,0] * u_k[0] + D_Mat[5,1] * u_k[1] + D_Mat[5,2] * u_k[2] + D_Mat[5,3] * u_k[3] + D_Mat[5,4] * u_k[4] + D_Mat[5,5] * u_k[5] + D_Mat[5,6] * u_k[6] + D_Mat[5,7] * u_k[7]);
y_innov[5] := y_meas[5] - y_hat[5];
(* Output y_hat[6] explicit 8-state & 8-input projection *)
y_hat[6] := (C_Mat[6,0] * x_k[0] + C_Mat[6,1] * x_k[1] + C_Mat[6,2] * x_k[2] + C_Mat[6,3] * x_k[3] + C_Mat[6,4] * x_k[4] + C_Mat[6,5] * x_k[5] + C_Mat[6,6] * x_k[6] + C_Mat[6,7] * x_k[7])
          + (D_Mat[6,0] * u_k[0] + D_Mat[6,1] * u_k[1] + D_Mat[6,2] * u_k[2] + D_Mat[6,3] * u_k[3] + D_Mat[6,4] * u_k[4] + D_Mat[6,5] * u_k[5] + D_Mat[6,6] * u_k[6] + D_Mat[6,7] * u_k[7]);
y_innov[6] := y_meas[6] - y_hat[6];
(* Output y_hat[7] explicit 8-state & 8-input projection *)
y_hat[7] := (C_Mat[7,0] * x_k[0] + C_Mat[7,1] * x_k[1] + C_Mat[7,2] * x_k[2] + C_Mat[7,3] * x_k[3] + C_Mat[7,4] * x_k[4] + C_Mat[7,5] * x_k[5] + C_Mat[7,6] * x_k[6] + C_Mat[7,7] * x_k[7])
          + (D_Mat[7,0] * u_k[0] + D_Mat[7,1] * u_k[1] + D_Mat[7,2] * u_k[2] + D_Mat[7,3] * u_k[3] + D_Mat[7,4] * u_k[4] + D_Mat[7,5] * u_k[5] + D_Mat[7,6] * u_k[6] + D_Mat[7,7] * u_k[7]);
y_innov[7] := y_meas[7] - y_hat[7];

(* --- Phase 2C: Explicit Unrolled 8x8 State Propagation x[k+1] = A*x[k] + B*u[k] + L*innov + w --- *)
(* State Row 0 Explicit Unrolled Propagation *)
x_k1[0] := (A_Mat[0,0] * x_k[0] + A_Mat[0,1] * x_k[1] + A_Mat[0,2] * x_k[2] + A_Mat[0,3] * x_k[3] + A_Mat[0,4] * x_k[4] + A_Mat[0,5] * x_k[5] + A_Mat[0,6] * x_k[6] + A_Mat[0,7] * x_k[7])
         + (B_Mat[0,0] * u_k[0] + B_Mat[0,1] * u_k[1] + B_Mat[0,2] * u_k[2] + B_Mat[0,3] * u_k[3] + B_Mat[0,4] * u_k[4] + B_Mat[0,5] * u_k[5] + B_Mat[0,6] * u_k[6] + B_Mat[0,7] * u_k[7])
         + (L_Obs_Gain[0,0] * y_innov[0] + L_Obs_Gain[0,1] * y_innov[1] + L_Obs_Gain[0,2] * y_innov[2] + L_Obs_Gain[0,3] * y_innov[3] + L_Obs_Gain[0,4] * y_innov[4] + L_Obs_Gain[0,5] * y_innov[5] + L_Obs_Gain[0,6] * y_innov[6] + L_Obs_Gain[0,7] * y_innov[7]) + w_dist[0];
(* State Row 1 Explicit Unrolled Propagation *)
x_k1[1] := (A_Mat[1,0] * x_k[0] + A_Mat[1,1] * x_k[1] + A_Mat[1,2] * x_k[2] + A_Mat[1,3] * x_k[3] + A_Mat[1,4] * x_k[4] + A_Mat[1,5] * x_k[5] + A_Mat[1,6] * x_k[6] + A_Mat[1,7] * x_k[7])
         + (B_Mat[1,0] * u_k[0] + B_Mat[1,1] * u_k[1] + B_Mat[1,2] * u_k[2] + B_Mat[1,3] * u_k[3] + B_Mat[1,4] * u_k[4] + B_Mat[1,5] * u_k[5] + B_Mat[1,6] * u_k[6] + B_Mat[1,7] * u_k[7])
         + (L_Obs_Gain[1,0] * y_innov[0] + L_Obs_Gain[1,1] * y_innov[1] + L_Obs_Gain[1,2] * y_innov[2] + L_Obs_Gain[1,3] * y_innov[3] + L_Obs_Gain[1,4] * y_innov[4] + L_Obs_Gain[1,5] * y_innov[5] + L_Obs_Gain[1,6] * y_innov[6] + L_Obs_Gain[1,7] * y_innov[7]) + w_dist[1];
(* State Row 2 Explicit Unrolled Propagation *)
x_k1[2] := (A_Mat[2,0] * x_k[0] + A_Mat[2,1] * x_k[1] + A_Mat[2,2] * x_k[2] + A_Mat[2,3] * x_k[3] + A_Mat[2,4] * x_k[4] + A_Mat[2,5] * x_k[5] + A_Mat[2,6] * x_k[6] + A_Mat[2,7] * x_k[7])
         + (B_Mat[2,0] * u_k[0] + B_Mat[2,1] * u_k[1] + B_Mat[2,2] * u_k[2] + B_Mat[2,3] * u_k[3] + B_Mat[2,4] * u_k[4] + B_Mat[2,5] * u_k[5] + B_Mat[2,6] * u_k[6] + B_Mat[2,7] * u_k[7])
         + (L_Obs_Gain[2,0] * y_innov[0] + L_Obs_Gain[2,1] * y_innov[1] + L_Obs_Gain[2,2] * y_innov[2] + L_Obs_Gain[2,3] * y_innov[3] + L_Obs_Gain[2,4] * y_innov[4] + L_Obs_Gain[2,5] * y_innov[5] + L_Obs_Gain[2,6] * y_innov[6] + L_Obs_Gain[2,7] * y_innov[7]) + w_dist[2];
(* State Row 3 Explicit Unrolled Propagation *)
x_k1[3] := (A_Mat[3,0] * x_k[0] + A_Mat[3,1] * x_k[1] + A_Mat[3,2] * x_k[2] + A_Mat[3,3] * x_k[3] + A_Mat[3,4] * x_k[4] + A_Mat[3,5] * x_k[5] + A_Mat[3,6] * x_k[6] + A_Mat[3,7] * x_k[7])
         + (B_Mat[3,0] * u_k[0] + B_Mat[3,1] * u_k[1] + B_Mat[3,2] * u_k[2] + B_Mat[3,3] * u_k[3] + B_Mat[3,4] * u_k[4] + B_Mat[3,5] * u_k[5] + B_Mat[3,6] * u_k[6] + B_Mat[3,7] * u_k[7])
         + (L_Obs_Gain[3,0] * y_innov[0] + L_Obs_Gain[3,1] * y_innov[1] + L_Obs_Gain[3,2] * y_innov[2] + L_Obs_Gain[3,3] * y_innov[3] + L_Obs_Gain[3,4] * y_innov[4] + L_Obs_Gain[3,5] * y_innov[5] + L_Obs_Gain[3,6] * y_innov[6] + L_Obs_Gain[3,7] * y_innov[7]) + w_dist[3];
(* State Row 4 Explicit Unrolled Propagation *)
x_k1[4] := (A_Mat[4,0] * x_k[0] + A_Mat[4,1] * x_k[1] + A_Mat[4,2] * x_k[2] + A_Mat[4,3] * x_k[3] + A_Mat[4,4] * x_k[4] + A_Mat[4,5] * x_k[5] + A_Mat[4,6] * x_k[6] + A_Mat[4,7] * x_k[7])
         + (B_Mat[4,0] * u_k[0] + B_Mat[4,1] * u_k[1] + B_Mat[4,2] * u_k[2] + B_Mat[4,3] * u_k[3] + B_Mat[4,4] * u_k[4] + B_Mat[4,5] * u_k[5] + B_Mat[4,6] * u_k[6] + B_Mat[4,7] * u_k[7])
         + (L_Obs_Gain[4,0] * y_innov[0] + L_Obs_Gain[4,1] * y_innov[1] + L_Obs_Gain[4,2] * y_innov[2] + L_Obs_Gain[4,3] * y_innov[3] + L_Obs_Gain[4,4] * y_innov[4] + L_Obs_Gain[4,5] * y_innov[5] + L_Obs_Gain[4,6] * y_innov[6] + L_Obs_Gain[4,7] * y_innov[7]) + w_dist[4];
(* State Row 5 Explicit Unrolled Propagation *)
x_k1[5] := (A_Mat[5,0] * x_k[0] + A_Mat[5,1] * x_k[1] + A_Mat[5,2] * x_k[2] + A_Mat[5,3] * x_k[3] + A_Mat[5,4] * x_k[4] + A_Mat[5,5] * x_k[5] + A_Mat[5,6] * x_k[6] + A_Mat[5,7] * x_k[7])
         + (B_Mat[5,0] * u_k[0] + B_Mat[5,1] * u_k[1] + B_Mat[5,2] * u_k[2] + B_Mat[5,3] * u_k[3] + B_Mat[5,4] * u_k[4] + B_Mat[5,5] * u_k[5] + B_Mat[5,6] * u_k[6] + B_Mat[5,7] * u_k[7])
         + (L_Obs_Gain[5,0] * y_innov[0] + L_Obs_Gain[5,1] * y_innov[1] + L_Obs_Gain[5,2] * y_innov[2] + L_Obs_Gain[5,3] * y_innov[3] + L_Obs_Gain[5,4] * y_innov[4] + L_Obs_Gain[5,5] * y_innov[5] + L_Obs_Gain[5,6] * y_innov[6] + L_Obs_Gain[5,7] * y_innov[7]) + w_dist[5];
(* State Row 6 Explicit Unrolled Propagation *)
x_k1[6] := (A_Mat[6,0] * x_k[0] + A_Mat[6,1] * x_k[1] + A_Mat[6,2] * x_k[2] + A_Mat[6,3] * x_k[3] + A_Mat[6,4] * x_k[4] + A_Mat[6,5] * x_k[5] + A_Mat[6,6] * x_k[6] + A_Mat[6,7] * x_k[7])
         + (B_Mat[6,0] * u_k[0] + B_Mat[6,1] * u_k[1] + B_Mat[6,2] * u_k[2] + B_Mat[6,3] * u_k[3] + B_Mat[6,4] * u_k[4] + B_Mat[6,5] * u_k[5] + B_Mat[6,6] * u_k[6] + B_Mat[6,7] * u_k[7])
         + (L_Obs_Gain[6,0] * y_innov[0] + L_Obs_Gain[6,1] * y_innov[1] + L_Obs_Gain[6,2] * y_innov[2] + L_Obs_Gain[6,3] * y_innov[3] + L_Obs_Gain[6,4] * y_innov[4] + L_Obs_Gain[6,5] * y_innov[5] + L_Obs_Gain[6,6] * y_innov[6] + L_Obs_Gain[6,7] * y_innov[7]) + w_dist[6];
(* State Row 7 Explicit Unrolled Propagation *)
x_k1[7] := (A_Mat[7,0] * x_k[0] + A_Mat[7,1] * x_k[1] + A_Mat[7,2] * x_k[2] + A_Mat[7,3] * x_k[3] + A_Mat[7,4] * x_k[4] + A_Mat[7,5] * x_k[5] + A_Mat[7,6] * x_k[6] + A_Mat[7,7] * x_k[7])
         + (B_Mat[7,0] * u_k[0] + B_Mat[7,1] * u_k[1] + B_Mat[7,2] * u_k[2] + B_Mat[7,3] * u_k[3] + B_Mat[7,4] * u_k[4] + B_Mat[7,5] * u_k[5] + B_Mat[7,6] * u_k[6] + B_Mat[7,7] * u_k[7])
         + (L_Obs_Gain[7,0] * y_innov[0] + L_Obs_Gain[7,1] * y_innov[1] + L_Obs_Gain[7,2] * y_innov[2] + L_Obs_Gain[7,3] * y_innov[3] + L_Obs_Gain[7,4] * y_innov[4] + L_Obs_Gain[7,5] * y_innov[5] + L_Obs_Gain[7,6] * y_innov[6] + L_Obs_Gain[7,7] * y_innov[7]) + w_dist[7];

(* Apply physical thermodynamic bounds to estimated states x_k[0..7] *)
x_k[0] := LIMIT(-10.0, x_k1[0], 400.0);   (* Thermal state bounded [-10..400 deg C] *)
x_k[1] := LIMIT(-10.0, x_k1[1], 400.0);   (* Thermal state bounded [-10..400 deg C] *)
x_k[2] := LIMIT(-10.0, x_k1[2], 400.0);   (* Thermal state bounded [-10..400 deg C] *)
x_k[3] := LIMIT(-10.0, x_k1[3], 400.0);   (* Thermal state bounded [-10..400 deg C] *)
x_k[4] := LIMIT(-10.0, x_k1[4], 400.0);   (* Thermal state bounded [-10..400 deg C] *)
x_k[5] := LIMIT(0.0, x_k1[5], 210000.0); (* Residual O2 bounded [0..210000 ppm] *)
x_k[6] := LIMIT(-10.0, x_k1[6], 400.0);   (* Thermal state bounded [-10..400 deg C] *)
x_k[7] := LIMIT(-10.0, x_k1[7], 400.0);   (* Thermal state bounded [-10..400 deg C] *)

(* ============================================================================ *)
(* PHASE 2D: REAL-TIME PCB TRANSIENT THERMAL PROFILER & SAC305 LIQUIDUS OBSERVER *)
(*           Tunnel Length = 6,400 [mm] (16x320mm Heating + 2x640mm Cooling)    *)
(* ============================================================================ *)
(* Detect rising edge on optical SMEMA board entry sensor to spawn virtual coupon *)
IF bBoardEntrySensor AND (NOT bBoardEntryPrev) THEN
    iBoardsInTunnel         := iBoardsInTunnel + 1;
    IF NOT bBoardTrackingActive THEN
        bBoardTrackingActive    := TRUE;
        rBoardPos_mm            := 0.0;
        rCoupon_TopTemp_degC    := 26.0;
        rCoupon_CoreTemp_degC   := 25.5;
        rCoupon_BotTemp_degC    := 26.0;
        rCoupon_PrevTemp_degC   := 25.5;
        rCoupon_MaxSlope_degC_s := 0.0;
        rCoupon_MinSlope_degC_s := 0.0;
        rCoupon_PeakTemp_degC   := 25.5;
        rCoupon_TAL_ms          := 0.0;
        rCoupon_SoakTime_ms     := 0.0;
        iActiveBoardZone        := 1;
    END_IF;
END_IF;
bBoardEntryPrev := bBoardEntrySensor;

IF bBoardTrackingActive THEN
    (* Advance PCB virtual thermal coupon by actual encoder distance dx = v * dt [mm] *)
    rBoardPos_mm := rBoardPos_mm + (rBeltSpeedFilt_mm_s * rTs_s);
    rCoupon_PrevTemp_degC := rCoupon_CoreTemp_degC;

    (* Explicit 18-Zone Spatial Mapping & Convective/Radiative Heat Transfer Integration *)
    (* Effective thermal conductance factor: 2*A_surf / (m_pcb * Cp_pcb) scaled for FR4+Cu *)
    IF (rBoardMass_g * rBoardThermalCp_J_kgK) > 1000.0 THEN
        rTmpSum := (2.0 * (rBoardLength_mm * 0.001) * (rBoardWidth_mm * 0.001)) / ((rBoardMass_g * 0.001) * rBoardThermalCp_J_kgK);
    ELSE
        rTmpSum := 0.00038;
    END_IF;

    IF (rBoardPos_mm >= 0.0) AND (rBoardPos_mm < 320.0) THEN
        (* Zone 01 Forced Convection + IR Shroud Radiation Coupling *)
        iActiveBoardZone := 1;
        rCoupon_TopTemp_degC := rCoupon_TopTemp_degC + rTs_s * (rConvCoeff_Z[1] * rTmpSum * (rZone01_Top_Filt_degC - rCoupon_TopTemp_degC) + 0.018 * (rZone01_Top_Filt_degC - rCoupon_TopTemp_degC));
        rCoupon_BotTemp_degC := rCoupon_BotTemp_degC + rTs_s * (rConvCoeff_Z[1] * rTmpSum * (rZone01_Bot_Filt_degC - rCoupon_BotTemp_degC) + 0.016 * (rZone01_Bot_Filt_degC - rCoupon_BotTemp_degC));
        rCoupon_CoreTemp_degC := rCoupon_CoreTemp_degC + rTs_s * (0.42 / LIMIT(0.4, rBoardThickness_mm, 4.0)) * (0.5 * (rCoupon_TopTemp_degC + rCoupon_BotTemp_degC) - rCoupon_CoreTemp_degC);
    ELSIF (rBoardPos_mm >= 320.0) AND (rBoardPos_mm < 640.0) THEN
        (* Zone 02 Forced Convection + IR Shroud Radiation Coupling *)
        iActiveBoardZone := 2;
        rCoupon_TopTemp_degC := rCoupon_TopTemp_degC + rTs_s * (rConvCoeff_Z[2] * rTmpSum * (rZone02_Top_Filt_degC - rCoupon_TopTemp_degC) + 0.018 * (rZone02_Top_Filt_degC - rCoupon_TopTemp_degC));
        rCoupon_BotTemp_degC := rCoupon_BotTemp_degC + rTs_s * (rConvCoeff_Z[2] * rTmpSum * (rZone02_Bot_Filt_degC - rCoupon_BotTemp_degC) + 0.016 * (rZone02_Bot_Filt_degC - rCoupon_BotTemp_degC));
        rCoupon_CoreTemp_degC := rCoupon_CoreTemp_degC + rTs_s * (0.42 / LIMIT(0.4, rBoardThickness_mm, 4.0)) * (0.5 * (rCoupon_TopTemp_degC + rCoupon_BotTemp_degC) - rCoupon_CoreTemp_degC);
    ELSIF (rBoardPos_mm >= 640.0) AND (rBoardPos_mm < 960.0) THEN
        (* Zone 03 Forced Convection + IR Shroud Radiation Coupling *)
        iActiveBoardZone := 3;
        rCoupon_TopTemp_degC := rCoupon_TopTemp_degC + rTs_s * (rConvCoeff_Z[3] * rTmpSum * (rZone03_Top_Filt_degC - rCoupon_TopTemp_degC) + 0.018 * (rZone03_Top_Filt_degC - rCoupon_TopTemp_degC));
        rCoupon_BotTemp_degC := rCoupon_BotTemp_degC + rTs_s * (rConvCoeff_Z[3] * rTmpSum * (rZone03_Bot_Filt_degC - rCoupon_BotTemp_degC) + 0.016 * (rZone03_Bot_Filt_degC - rCoupon_BotTemp_degC));
        rCoupon_CoreTemp_degC := rCoupon_CoreTemp_degC + rTs_s * (0.42 / LIMIT(0.4, rBoardThickness_mm, 4.0)) * (0.5 * (rCoupon_TopTemp_degC + rCoupon_BotTemp_degC) - rCoupon_CoreTemp_degC);
    ELSIF (rBoardPos_mm >= 960.0) AND (rBoardPos_mm < 1280.0) THEN
        (* Zone 04 Forced Convection + IR Shroud Radiation Coupling *)
        iActiveBoardZone := 4;
        rCoupon_TopTemp_degC := rCoupon_TopTemp_degC + rTs_s * (rConvCoeff_Z[4] * rTmpSum * (rZone04_Top_Filt_degC - rCoupon_TopTemp_degC) + 0.018 * (rZone04_Top_Filt_degC - rCoupon_TopTemp_degC));
        rCoupon_BotTemp_degC := rCoupon_BotTemp_degC + rTs_s * (rConvCoeff_Z[4] * rTmpSum * (rZone04_Bot_Filt_degC - rCoupon_BotTemp_degC) + 0.016 * (rZone04_Bot_Filt_degC - rCoupon_BotTemp_degC));
        rCoupon_CoreTemp_degC := rCoupon_CoreTemp_degC + rTs_s * (0.42 / LIMIT(0.4, rBoardThickness_mm, 4.0)) * (0.5 * (rCoupon_TopTemp_degC + rCoupon_BotTemp_degC) - rCoupon_CoreTemp_degC);
    ELSIF (rBoardPos_mm >= 1280.0) AND (rBoardPos_mm < 1600.0) THEN
        (* Zone 05 Forced Convection + IR Shroud Radiation Coupling *)
        iActiveBoardZone := 5;
        rCoupon_TopTemp_degC := rCoupon_TopTemp_degC + rTs_s * (rConvCoeff_Z[5] * rTmpSum * (rZone05_Top_Filt_degC - rCoupon_TopTemp_degC) + 0.018 * (rZone05_Top_Filt_degC - rCoupon_TopTemp_degC));
        rCoupon_BotTemp_degC := rCoupon_BotTemp_degC + rTs_s * (rConvCoeff_Z[5] * rTmpSum * (rZone05_Bot_Filt_degC - rCoupon_BotTemp_degC) + 0.016 * (rZone05_Bot_Filt_degC - rCoupon_BotTemp_degC));
        rCoupon_CoreTemp_degC := rCoupon_CoreTemp_degC + rTs_s * (0.42 / LIMIT(0.4, rBoardThickness_mm, 4.0)) * (0.5 * (rCoupon_TopTemp_degC + rCoupon_BotTemp_degC) - rCoupon_CoreTemp_degC);
    ELSIF (rBoardPos_mm >= 1600.0) AND (rBoardPos_mm < 1920.0) THEN
        (* Zone 06 Forced Convection + IR Shroud Radiation Coupling *)
        iActiveBoardZone := 6;
        rCoupon_TopTemp_degC := rCoupon_TopTemp_degC + rTs_s * (rConvCoeff_Z[6] * rTmpSum * (rZone06_Top_Filt_degC - rCoupon_TopTemp_degC) + 0.018 * (rZone06_Top_Filt_degC - rCoupon_TopTemp_degC));
        rCoupon_BotTemp_degC := rCoupon_BotTemp_degC + rTs_s * (rConvCoeff_Z[6] * rTmpSum * (rZone06_Bot_Filt_degC - rCoupon_BotTemp_degC) + 0.016 * (rZone06_Bot_Filt_degC - rCoupon_BotTemp_degC));
        rCoupon_CoreTemp_degC := rCoupon_CoreTemp_degC + rTs_s * (0.42 / LIMIT(0.4, rBoardThickness_mm, 4.0)) * (0.5 * (rCoupon_TopTemp_degC + rCoupon_BotTemp_degC) - rCoupon_CoreTemp_degC);
    ELSIF (rBoardPos_mm >= 1920.0) AND (rBoardPos_mm < 2240.0) THEN
        (* Zone 07 Forced Convection + IR Shroud Radiation Coupling *)
        iActiveBoardZone := 7;
        rCoupon_TopTemp_degC := rCoupon_TopTemp_degC + rTs_s * (rConvCoeff_Z[7] * rTmpSum * (rZone07_Top_Filt_degC - rCoupon_TopTemp_degC) + 0.018 * (rZone07_Top_Filt_degC - rCoupon_TopTemp_degC));
        rCoupon_BotTemp_degC := rCoupon_BotTemp_degC + rTs_s * (rConvCoeff_Z[7] * rTmpSum * (rZone07_Bot_Filt_degC - rCoupon_BotTemp_degC) + 0.016 * (rZone07_Bot_Filt_degC - rCoupon_BotTemp_degC));
        rCoupon_CoreTemp_degC := rCoupon_CoreTemp_degC + rTs_s * (0.42 / LIMIT(0.4, rBoardThickness_mm, 4.0)) * (0.5 * (rCoupon_TopTemp_degC + rCoupon_BotTemp_degC) - rCoupon_CoreTemp_degC);
    ELSIF (rBoardPos_mm >= 2240.0) AND (rBoardPos_mm < 2560.0) THEN
        (* Zone 08 Forced Convection + IR Shroud Radiation Coupling *)
        iActiveBoardZone := 8;
        rCoupon_TopTemp_degC := rCoupon_TopTemp_degC + rTs_s * (rConvCoeff_Z[8] * rTmpSum * (rZone08_Top_Filt_degC - rCoupon_TopTemp_degC) + 0.018 * (rZone08_Top_Filt_degC - rCoupon_TopTemp_degC));
        rCoupon_BotTemp_degC := rCoupon_BotTemp_degC + rTs_s * (rConvCoeff_Z[8] * rTmpSum * (rZone08_Bot_Filt_degC - rCoupon_BotTemp_degC) + 0.016 * (rZone08_Bot_Filt_degC - rCoupon_BotTemp_degC));
        rCoupon_CoreTemp_degC := rCoupon_CoreTemp_degC + rTs_s * (0.42 / LIMIT(0.4, rBoardThickness_mm, 4.0)) * (0.5 * (rCoupon_TopTemp_degC + rCoupon_BotTemp_degC) - rCoupon_CoreTemp_degC);
    ELSIF (rBoardPos_mm >= 2560.0) AND (rBoardPos_mm < 2880.0) THEN
        (* Zone 09 Forced Convection + IR Shroud Radiation Coupling *)
        iActiveBoardZone := 9;
        rCoupon_TopTemp_degC := rCoupon_TopTemp_degC + rTs_s * (rConvCoeff_Z[9] * rTmpSum * (rZone09_Top_Filt_degC - rCoupon_TopTemp_degC) + 0.018 * (rZone09_Top_Filt_degC - rCoupon_TopTemp_degC));
        rCoupon_BotTemp_degC := rCoupon_BotTemp_degC + rTs_s * (rConvCoeff_Z[9] * rTmpSum * (rZone09_Bot_Filt_degC - rCoupon_BotTemp_degC) + 0.016 * (rZone09_Bot_Filt_degC - rCoupon_BotTemp_degC));
        rCoupon_CoreTemp_degC := rCoupon_CoreTemp_degC + rTs_s * (0.42 / LIMIT(0.4, rBoardThickness_mm, 4.0)) * (0.5 * (rCoupon_TopTemp_degC + rCoupon_BotTemp_degC) - rCoupon_CoreTemp_degC);
    ELSIF (rBoardPos_mm >= 2880.0) AND (rBoardPos_mm < 3200.0) THEN
        (* Zone 10 Forced Convection + IR Shroud Radiation Coupling *)
        iActiveBoardZone := 10;
        rCoupon_TopTemp_degC := rCoupon_TopTemp_degC + rTs_s * (rConvCoeff_Z[10] * rTmpSum * (rZone10_Top_Filt_degC - rCoupon_TopTemp_degC) + 0.018 * (rZone10_Top_Filt_degC - rCoupon_TopTemp_degC));
        rCoupon_BotTemp_degC := rCoupon_BotTemp_degC + rTs_s * (rConvCoeff_Z[10] * rTmpSum * (rZone10_Bot_Filt_degC - rCoupon_BotTemp_degC) + 0.016 * (rZone10_Bot_Filt_degC - rCoupon_BotTemp_degC));
        rCoupon_CoreTemp_degC := rCoupon_CoreTemp_degC + rTs_s * (0.42 / LIMIT(0.4, rBoardThickness_mm, 4.0)) * (0.5 * (rCoupon_TopTemp_degC + rCoupon_BotTemp_degC) - rCoupon_CoreTemp_degC);
    ELSIF (rBoardPos_mm >= 3200.0) AND (rBoardPos_mm < 3520.0) THEN
        (* Zone 11 Forced Convection + IR Shroud Radiation Coupling *)
        iActiveBoardZone := 11;
        rCoupon_TopTemp_degC := rCoupon_TopTemp_degC + rTs_s * (rConvCoeff_Z[11] * rTmpSum * (rZone11_Top_Filt_degC - rCoupon_TopTemp_degC) + 0.018 * (rZone11_Top_Filt_degC - rCoupon_TopTemp_degC));
        rCoupon_BotTemp_degC := rCoupon_BotTemp_degC + rTs_s * (rConvCoeff_Z[11] * rTmpSum * (rZone11_Bot_Filt_degC - rCoupon_BotTemp_degC) + 0.016 * (rZone11_Bot_Filt_degC - rCoupon_BotTemp_degC));
        rCoupon_CoreTemp_degC := rCoupon_CoreTemp_degC + rTs_s * (0.42 / LIMIT(0.4, rBoardThickness_mm, 4.0)) * (0.5 * (rCoupon_TopTemp_degC + rCoupon_BotTemp_degC) - rCoupon_CoreTemp_degC);
    ELSIF (rBoardPos_mm >= 3520.0) AND (rBoardPos_mm < 3840.0) THEN
        (* Zone 12 Forced Convection + IR Shroud Radiation Coupling *)
        iActiveBoardZone := 12;
        rCoupon_TopTemp_degC := rCoupon_TopTemp_degC + rTs_s * (rConvCoeff_Z[12] * rTmpSum * (rZone12_Top_Filt_degC - rCoupon_TopTemp_degC) + 0.018 * (rZone12_Top_Filt_degC - rCoupon_TopTemp_degC));
        rCoupon_BotTemp_degC := rCoupon_BotTemp_degC + rTs_s * (rConvCoeff_Z[12] * rTmpSum * (rZone12_Bot_Filt_degC - rCoupon_BotTemp_degC) + 0.016 * (rZone12_Bot_Filt_degC - rCoupon_BotTemp_degC));
        rCoupon_CoreTemp_degC := rCoupon_CoreTemp_degC + rTs_s * (0.42 / LIMIT(0.4, rBoardThickness_mm, 4.0)) * (0.5 * (rCoupon_TopTemp_degC + rCoupon_BotTemp_degC) - rCoupon_CoreTemp_degC);
    ELSIF (rBoardPos_mm >= 3840.0) AND (rBoardPos_mm < 4160.0) THEN
        (* Zone 13 Forced Convection + IR Shroud Radiation Coupling *)
        iActiveBoardZone := 13;
        rCoupon_TopTemp_degC := rCoupon_TopTemp_degC + rTs_s * (rConvCoeff_Z[13] * rTmpSum * (rZone13_Top_Filt_degC - rCoupon_TopTemp_degC) + 0.018 * (rZone13_Top_Filt_degC - rCoupon_TopTemp_degC));
        rCoupon_BotTemp_degC := rCoupon_BotTemp_degC + rTs_s * (rConvCoeff_Z[13] * rTmpSum * (rZone13_Bot_Filt_degC - rCoupon_BotTemp_degC) + 0.016 * (rZone13_Bot_Filt_degC - rCoupon_BotTemp_degC));
        rCoupon_CoreTemp_degC := rCoupon_CoreTemp_degC + rTs_s * (0.42 / LIMIT(0.4, rBoardThickness_mm, 4.0)) * (0.5 * (rCoupon_TopTemp_degC + rCoupon_BotTemp_degC) - rCoupon_CoreTemp_degC);
    ELSIF (rBoardPos_mm >= 4160.0) AND (rBoardPos_mm < 4480.0) THEN
        (* Zone 14 Forced Convection + IR Shroud Radiation Coupling *)
        iActiveBoardZone := 14;
        rCoupon_TopTemp_degC := rCoupon_TopTemp_degC + rTs_s * (rConvCoeff_Z[14] * rTmpSum * (rZone14_Top_Filt_degC - rCoupon_TopTemp_degC) + 0.018 * (rZone14_Top_Filt_degC - rCoupon_TopTemp_degC));
        rCoupon_BotTemp_degC := rCoupon_BotTemp_degC + rTs_s * (rConvCoeff_Z[14] * rTmpSum * (rZone14_Bot_Filt_degC - rCoupon_BotTemp_degC) + 0.016 * (rZone14_Bot_Filt_degC - rCoupon_BotTemp_degC));
        rCoupon_CoreTemp_degC := rCoupon_CoreTemp_degC + rTs_s * (0.42 / LIMIT(0.4, rBoardThickness_mm, 4.0)) * (0.5 * (rCoupon_TopTemp_degC + rCoupon_BotTemp_degC) - rCoupon_CoreTemp_degC);
    ELSIF (rBoardPos_mm >= 4480.0) AND (rBoardPos_mm < 4800.0) THEN
        (* Zone 15 Forced Convection + IR Shroud Radiation Coupling *)
        iActiveBoardZone := 15;
        rCoupon_TopTemp_degC := rCoupon_TopTemp_degC + rTs_s * (rConvCoeff_Z[15] * rTmpSum * (rZone15_Top_Filt_degC - rCoupon_TopTemp_degC) + 0.018 * (rZone15_Top_Filt_degC - rCoupon_TopTemp_degC));
        rCoupon_BotTemp_degC := rCoupon_BotTemp_degC + rTs_s * (rConvCoeff_Z[15] * rTmpSum * (rZone15_Bot_Filt_degC - rCoupon_BotTemp_degC) + 0.016 * (rZone15_Bot_Filt_degC - rCoupon_BotTemp_degC));
        rCoupon_CoreTemp_degC := rCoupon_CoreTemp_degC + rTs_s * (0.42 / LIMIT(0.4, rBoardThickness_mm, 4.0)) * (0.5 * (rCoupon_TopTemp_degC + rCoupon_BotTemp_degC) - rCoupon_CoreTemp_degC);
    ELSIF (rBoardPos_mm >= 4800.0) AND (rBoardPos_mm < 5120.0) THEN
        (* Zone 16 Forced Convection + IR Shroud Radiation Coupling *)
        iActiveBoardZone := 16;
        rCoupon_TopTemp_degC := rCoupon_TopTemp_degC + rTs_s * (rConvCoeff_Z[16] * rTmpSum * (rZone16_Top_Filt_degC - rCoupon_TopTemp_degC) + 0.018 * (rZone16_Top_Filt_degC - rCoupon_TopTemp_degC));
        rCoupon_BotTemp_degC := rCoupon_BotTemp_degC + rTs_s * (rConvCoeff_Z[16] * rTmpSum * (rZone16_Bot_Filt_degC - rCoupon_BotTemp_degC) + 0.016 * (rZone16_Bot_Filt_degC - rCoupon_BotTemp_degC));
        rCoupon_CoreTemp_degC := rCoupon_CoreTemp_degC + rTs_s * (0.42 / LIMIT(0.4, rBoardThickness_mm, 4.0)) * (0.5 * (rCoupon_TopTemp_degC + rCoupon_BotTemp_degC) - rCoupon_CoreTemp_degC);
    ELSIF (rBoardPos_mm >= 5120.0) AND (rBoardPos_mm < 5760.0) THEN
        (* Cooling Zone 1: Water-Cooled Heat Exchanger Forced Cooling *)
        iActiveBoardZone := 17;
        rCoupon_TopTemp_degC := rCoupon_TopTemp_degC + rTs_s * (82.0 * rTmpSum * (rCool1_AirTemp_degC - rCoupon_TopTemp_degC));
        rCoupon_BotTemp_degC := rCoupon_BotTemp_degC + rTs_s * (78.0 * rTmpSum * (rCool1_AirTemp_degC - rCoupon_BotTemp_degC));
        rCoupon_CoreTemp_degC := rCoupon_CoreTemp_degC + rTs_s * (0.42 / LIMIT(0.4, rBoardThickness_mm, 4.0)) * (0.5 * (rCoupon_TopTemp_degC + rCoupon_BotTemp_degC) - rCoupon_CoreTemp_degC);
    ELSIF (rBoardPos_mm >= 5760.0) AND (rBoardPos_mm < 6400.0) THEN
        (* Cooling Zone 2: Final Stabilization Before AOI Transfer *)
        iActiveBoardZone := 18;
        rCoupon_TopTemp_degC := rCoupon_TopTemp_degC + rTs_s * (76.0 * rTmpSum * (rCool2_AirTemp_degC - rCoupon_TopTemp_degC));
        rCoupon_BotTemp_degC := rCoupon_BotTemp_degC + rTs_s * (72.0 * rTmpSum * (rCool2_AirTemp_degC - rCoupon_BotTemp_degC));
        rCoupon_CoreTemp_degC := rCoupon_CoreTemp_degC + rTs_s * (0.42 / LIMIT(0.4, rBoardThickness_mm, 4.0)) * (0.5 * (rCoupon_TopTemp_degC + rCoupon_BotTemp_degC) - rCoupon_CoreTemp_degC);
    ELSE
        (* Board exited 6400mm tunnel: finalize thermal profile metrics & push to 50-board SPC *)
        iActiveBoardZone := 0;
        bBoardTrackingActive := FALSE;
        iBoardsProcessedTotal := iBoardsProcessedTotal + 1;
        IF iBoardsInTunnel > 0 THEN iBoardsInTunnel := iBoardsInTunnel - 1; END_IF;
        rObs_BoardPeakTemp_degC   := rCoupon_PeakTemp_degC;
        rObs_BoardTAL_s           := rCoupon_TAL_ms / 1000.0;
        rObs_BoardMaxSlope_degC_s := rCoupon_MaxSlope_degC_s;
        (* Push completed board metrics into 50-board rolling SPC ring buffers *)
        rSPC_Buf_PeakTemp[iSPC_HeadIdx] := rObs_BoardPeakTemp_degC;
        rSPC_Buf_TAL[iSPC_HeadIdx]      := rObs_BoardTAL_s;
        rSPC_Buf_O2[iSPC_HeadIdx]       := rVoted_O2_Peak_ppm;
        rSPC_Buf_Slope[iSPC_HeadIdx]    := rObs_BoardMaxSlope_degC_s;
        iSPC_HeadIdx := (iSPC_HeadIdx + 1) MOD 50;
        IF iSPC_SampleCount < 50 THEN iSPC_SampleCount := iSPC_SampleCount + 1; END_IF;
    END_IF;

    (* Track instantaneous slope [deg C/s], Peak Temp [deg C], Soak [ms] & SAC305 Liquidus TAL [ms] *)
    rCoupon_Slope_degC_s := (rCoupon_CoreTemp_degC - rCoupon_PrevTemp_degC) / rTs_s;
    IF rCoupon_Slope_degC_s > rCoupon_MaxSlope_degC_s THEN rCoupon_MaxSlope_degC_s := rCoupon_Slope_degC_s; END_IF;
    IF rCoupon_Slope_degC_s < rCoupon_MinSlope_degC_s THEN rCoupon_MinSlope_degC_s := rCoupon_Slope_degC_s; END_IF;
    IF rCoupon_CoreTemp_degC > rCoupon_PeakTemp_degC THEN rCoupon_PeakTemp_degC := rCoupon_CoreTemp_degC; END_IF;
    IF (rCoupon_CoreTemp_degC >= 150.0) AND (rCoupon_CoreTemp_degC <= 200.0) THEN
        rCoupon_SoakTime_ms := rCoupon_SoakTime_ms + rCycleTime_ms;
    END_IF;
    IF rCoupon_CoreTemp_degC >= 217.0 THEN
        (* SAC305 Eutectic-Like Liquidus Threshold = 217.0 deg C *)
        rCoupon_TAL_ms := rCoupon_TAL_ms + rCycleTime_ms;
    END_IF;
    rObs_BoardPeakTemp_degC   := rCoupon_PeakTemp_degC;
    rObs_BoardTAL_s           := rCoupon_TAL_ms / 1000.0;
    rObs_BoardMaxSlope_degC_s := rCoupon_MaxSlope_degC_s;
END_IF;

(* ============================================================================ *)
(* PHASE 3: RECEDING-HORIZON MPC (N=8) WITH UNROLLED PGD & ACTUATOR SLEW      *)
(* ============================================================================ *)
(* --- Phase 3A: Construct Dynamic MPC Target Reference x_ref[0..7] & u_ref --- *)
x_ref[0] := 0.25 * (rZone01_TopSP_degC + rZone02_TopSP_degC + rZone03_TopSP_degC + rZone04_TopSP_degC);
x_ref[1] := 0.25 * (rZone05_TopSP_degC + rZone06_TopSP_degC + rZone07_TopSP_degC + rZone08_TopSP_degC);
x_ref[2] := 0.25 * (rZone10_TopSP_degC + rZone11_TopSP_degC + rZone12_TopSP_degC + rZone13_TopSP_degC);
x_ref[3] := rTargetPeakBoardTemp_degC + 2.0;
x_ref[4] := rTargetPeakBoardTemp_degC;
IF bInertModeEnable THEN
    x_ref[5] := LIMIT(10.0, rTargetO2_ppm, 48.0); (* Strictly < 50 ppm O2 mandate *)
ELSE
    x_ref[5] := 209000.0;
END_IF;
x_ref[6] := rCool1_SP_degC;
x_ref[7] := rCool2_SP_degC;

u_ref[0] := 42.0; u_ref[1] := 38.0; u_ref[2] := 48.0; u_ref[3] := 56.0;
u_ref[4] := 45.0; u_ref[5] := 40.0; u_ref[6] := 28.0; u_ref[7] := 0.0;

(* Initialize horizon root state x_pred[0, 0..7] & warm-shift control sequence *)
x_pred[0,0] := x_k[0];
x_pred[0,1] := x_k[1];
x_pred[0,2] := x_k[2];
x_pred[0,3] := x_k[3];
x_pred[0,4] := x_k[4];
x_pred[0,5] := x_k[5];
x_pred[0,6] := x_k[6];
x_pred[0,7] := x_k[7];
u_pred[0,0] := LIMIT(u_min_lim[0], u_pred[1,0], u_max_lim[0]);
u_pred[0,1] := LIMIT(u_min_lim[1], u_pred[1,1], u_max_lim[1]);
u_pred[0,2] := LIMIT(u_min_lim[2], u_pred[1,2], u_max_lim[2]);
u_pred[0,3] := LIMIT(u_min_lim[3], u_pred[1,3], u_max_lim[3]);
u_pred[0,4] := LIMIT(u_min_lim[4], u_pred[1,4], u_max_lim[4]);
u_pred[0,5] := LIMIT(u_min_lim[5], u_pred[1,5], u_max_lim[5]);
u_pred[0,6] := LIMIT(u_min_lim[6], u_pred[1,6], u_max_lim[6]);
u_pred[0,7] := LIMIT(u_min_lim[7], u_pred[1,7], u_max_lim[7]);
u_pred[1,0] := LIMIT(u_min_lim[0], u_pred[2,0], u_max_lim[0]);
u_pred[1,1] := LIMIT(u_min_lim[1], u_pred[2,1], u_max_lim[1]);
u_pred[1,2] := LIMIT(u_min_lim[2], u_pred[2,2], u_max_lim[2]);
u_pred[1,3] := LIMIT(u_min_lim[3], u_pred[2,3], u_max_lim[3]);
u_pred[1,4] := LIMIT(u_min_lim[4], u_pred[2,4], u_max_lim[4]);
u_pred[1,5] := LIMIT(u_min_lim[5], u_pred[2,5], u_max_lim[5]);
u_pred[1,6] := LIMIT(u_min_lim[6], u_pred[2,6], u_max_lim[6]);
u_pred[1,7] := LIMIT(u_min_lim[7], u_pred[2,7], u_max_lim[7]);
u_pred[2,0] := LIMIT(u_min_lim[0], u_pred[3,0], u_max_lim[0]);
u_pred[2,1] := LIMIT(u_min_lim[1], u_pred[3,1], u_max_lim[1]);
u_pred[2,2] := LIMIT(u_min_lim[2], u_pred[3,2], u_max_lim[2]);
u_pred[2,3] := LIMIT(u_min_lim[3], u_pred[3,3], u_max_lim[3]);
u_pred[2,4] := LIMIT(u_min_lim[4], u_pred[3,4], u_max_lim[4]);
u_pred[2,5] := LIMIT(u_min_lim[5], u_pred[3,5], u_max_lim[5]);
u_pred[2,6] := LIMIT(u_min_lim[6], u_pred[3,6], u_max_lim[6]);
u_pred[2,7] := LIMIT(u_min_lim[7], u_pred[3,7], u_max_lim[7]);
u_pred[3,0] := LIMIT(u_min_lim[0], u_pred[4,0], u_max_lim[0]);
u_pred[3,1] := LIMIT(u_min_lim[1], u_pred[4,1], u_max_lim[1]);
u_pred[3,2] := LIMIT(u_min_lim[2], u_pred[4,2], u_max_lim[2]);
u_pred[3,3] := LIMIT(u_min_lim[3], u_pred[4,3], u_max_lim[3]);
u_pred[3,4] := LIMIT(u_min_lim[4], u_pred[4,4], u_max_lim[4]);
u_pred[3,5] := LIMIT(u_min_lim[5], u_pred[4,5], u_max_lim[5]);
u_pred[3,6] := LIMIT(u_min_lim[6], u_pred[4,6], u_max_lim[6]);
u_pred[3,7] := LIMIT(u_min_lim[7], u_pred[4,7], u_max_lim[7]);
u_pred[4,0] := LIMIT(u_min_lim[0], u_pred[5,0], u_max_lim[0]);
u_pred[4,1] := LIMIT(u_min_lim[1], u_pred[5,1], u_max_lim[1]);
u_pred[4,2] := LIMIT(u_min_lim[2], u_pred[5,2], u_max_lim[2]);
u_pred[4,3] := LIMIT(u_min_lim[3], u_pred[5,3], u_max_lim[3]);
u_pred[4,4] := LIMIT(u_min_lim[4], u_pred[5,4], u_max_lim[4]);
u_pred[4,5] := LIMIT(u_min_lim[5], u_pred[5,5], u_max_lim[5]);
u_pred[4,6] := LIMIT(u_min_lim[6], u_pred[5,6], u_max_lim[6]);
u_pred[4,7] := LIMIT(u_min_lim[7], u_pred[5,7], u_max_lim[7]);
u_pred[5,0] := LIMIT(u_min_lim[0], u_pred[6,0], u_max_lim[0]);
u_pred[5,1] := LIMIT(u_min_lim[1], u_pred[6,1], u_max_lim[1]);
u_pred[5,2] := LIMIT(u_min_lim[2], u_pred[6,2], u_max_lim[2]);
u_pred[5,3] := LIMIT(u_min_lim[3], u_pred[6,3], u_max_lim[3]);
u_pred[5,4] := LIMIT(u_min_lim[4], u_pred[6,4], u_max_lim[4]);
u_pred[5,5] := LIMIT(u_min_lim[5], u_pred[6,5], u_max_lim[5]);
u_pred[5,6] := LIMIT(u_min_lim[6], u_pred[6,6], u_max_lim[6]);
u_pred[5,7] := LIMIT(u_min_lim[7], u_pred[6,7], u_max_lim[7]);
u_pred[6,0] := LIMIT(u_min_lim[0], u_pred[7,0], u_max_lim[0]);
u_pred[6,1] := LIMIT(u_min_lim[1], u_pred[7,1], u_max_lim[1]);
u_pred[6,2] := LIMIT(u_min_lim[2], u_pred[7,2], u_max_lim[2]);
u_pred[6,3] := LIMIT(u_min_lim[3], u_pred[7,3], u_max_lim[3]);
u_pred[6,4] := LIMIT(u_min_lim[4], u_pred[7,4], u_max_lim[4]);
u_pred[6,5] := LIMIT(u_min_lim[5], u_pred[7,5], u_max_lim[5]);
u_pred[6,6] := LIMIT(u_min_lim[6], u_pred[7,6], u_max_lim[6]);
u_pred[6,7] := LIMIT(u_min_lim[7], u_pred[7,7], u_max_lim[7]);
u_pred[7,0] := LIMIT(u_min_lim[0], u_ref[0], u_max_lim[0]);
u_pred[7,1] := LIMIT(u_min_lim[1], u_ref[1], u_max_lim[1]);
u_pred[7,2] := LIMIT(u_min_lim[2], u_ref[2], u_max_lim[2]);
u_pred[7,3] := LIMIT(u_min_lim[3], u_ref[3], u_max_lim[3]);
u_pred[7,4] := LIMIT(u_min_lim[4], u_ref[4], u_max_lim[4]);
u_pred[7,5] := LIMIT(u_min_lim[5], u_ref[5], u_max_lim[5]);
u_pred[7,6] := LIMIT(u_min_lim[6], u_ref[6], u_max_lim[6]);
u_pred[7,7] := LIMIT(u_min_lim[7], u_ref[7], u_max_lim[7]);

(* --- Phase 3B: Explicit Unrolled N=8 Forward Dynamics & Quadratic Stage Cost --- *)
rMPC_StageCost := 0.0;
(* Horizon Step k = 0 -> 1 Explicit State Rollout *)
x_pred[1,0] := (A_Mat[0,0]*x_pred[0,0] + A_Mat[0,1]*x_pred[0,1] + A_Mat[0,2]*x_pred[0,2] + A_Mat[0,3]*x_pred[0,3] + A_Mat[0,4]*x_pred[0,4] + A_Mat[0,5]*x_pred[0,5] + A_Mat[0,6]*x_pred[0,6] + A_Mat[0,7]*x_pred[0,7]) + (B_Mat[0,0]*u_pred[0,0] + B_Mat[0,1]*u_pred[0,1] + B_Mat[0,2]*u_pred[0,2] + B_Mat[0,3]*u_pred[0,3] + B_Mat[0,4]*u_pred[0,4] + B_Mat[0,5]*u_pred[0,5] + B_Mat[0,6]*u_pred[0,6] + B_Mat[0,7]*u_pred[0,7]) + w_dist[0];
x_pred[1,1] := (A_Mat[1,0]*x_pred[0,0] + A_Mat[1,1]*x_pred[0,1] + A_Mat[1,2]*x_pred[0,2] + A_Mat[1,3]*x_pred[0,3] + A_Mat[1,4]*x_pred[0,4] + A_Mat[1,5]*x_pred[0,5] + A_Mat[1,6]*x_pred[0,6] + A_Mat[1,7]*x_pred[0,7]) + (B_Mat[1,0]*u_pred[0,0] + B_Mat[1,1]*u_pred[0,1] + B_Mat[1,2]*u_pred[0,2] + B_Mat[1,3]*u_pred[0,3] + B_Mat[1,4]*u_pred[0,4] + B_Mat[1,5]*u_pred[0,5] + B_Mat[1,6]*u_pred[0,6] + B_Mat[1,7]*u_pred[0,7]) + w_dist[1];
x_pred[1,2] := (A_Mat[2,0]*x_pred[0,0] + A_Mat[2,1]*x_pred[0,1] + A_Mat[2,2]*x_pred[0,2] + A_Mat[2,3]*x_pred[0,3] + A_Mat[2,4]*x_pred[0,4] + A_Mat[2,5]*x_pred[0,5] + A_Mat[2,6]*x_pred[0,6] + A_Mat[2,7]*x_pred[0,7]) + (B_Mat[2,0]*u_pred[0,0] + B_Mat[2,1]*u_pred[0,1] + B_Mat[2,2]*u_pred[0,2] + B_Mat[2,3]*u_pred[0,3] + B_Mat[2,4]*u_pred[0,4] + B_Mat[2,5]*u_pred[0,5] + B_Mat[2,6]*u_pred[0,6] + B_Mat[2,7]*u_pred[0,7]) + w_dist[2];
x_pred[1,3] := (A_Mat[3,0]*x_pred[0,0] + A_Mat[3,1]*x_pred[0,1] + A_Mat[3,2]*x_pred[0,2] + A_Mat[3,3]*x_pred[0,3] + A_Mat[3,4]*x_pred[0,4] + A_Mat[3,5]*x_pred[0,5] + A_Mat[3,6]*x_pred[0,6] + A_Mat[3,7]*x_pred[0,7]) + (B_Mat[3,0]*u_pred[0,0] + B_Mat[3,1]*u_pred[0,1] + B_Mat[3,2]*u_pred[0,2] + B_Mat[3,3]*u_pred[0,3] + B_Mat[3,4]*u_pred[0,4] + B_Mat[3,5]*u_pred[0,5] + B_Mat[3,6]*u_pred[0,6] + B_Mat[3,7]*u_pred[0,7]) + w_dist[3];
x_pred[1,4] := (A_Mat[4,0]*x_pred[0,0] + A_Mat[4,1]*x_pred[0,1] + A_Mat[4,2]*x_pred[0,2] + A_Mat[4,3]*x_pred[0,3] + A_Mat[4,4]*x_pred[0,4] + A_Mat[4,5]*x_pred[0,5] + A_Mat[4,6]*x_pred[0,6] + A_Mat[4,7]*x_pred[0,7]) + (B_Mat[4,0]*u_pred[0,0] + B_Mat[4,1]*u_pred[0,1] + B_Mat[4,2]*u_pred[0,2] + B_Mat[4,3]*u_pred[0,3] + B_Mat[4,4]*u_pred[0,4] + B_Mat[4,5]*u_pred[0,5] + B_Mat[4,6]*u_pred[0,6] + B_Mat[4,7]*u_pred[0,7]) + w_dist[4];
x_pred[1,5] := (A_Mat[5,0]*x_pred[0,0] + A_Mat[5,1]*x_pred[0,1] + A_Mat[5,2]*x_pred[0,2] + A_Mat[5,3]*x_pred[0,3] + A_Mat[5,4]*x_pred[0,4] + A_Mat[5,5]*x_pred[0,5] + A_Mat[5,6]*x_pred[0,6] + A_Mat[5,7]*x_pred[0,7]) + (B_Mat[5,0]*u_pred[0,0] + B_Mat[5,1]*u_pred[0,1] + B_Mat[5,2]*u_pred[0,2] + B_Mat[5,3]*u_pred[0,3] + B_Mat[5,4]*u_pred[0,4] + B_Mat[5,5]*u_pred[0,5] + B_Mat[5,6]*u_pred[0,6] + B_Mat[5,7]*u_pred[0,7]) + w_dist[5];
x_pred[1,6] := (A_Mat[6,0]*x_pred[0,0] + A_Mat[6,1]*x_pred[0,1] + A_Mat[6,2]*x_pred[0,2] + A_Mat[6,3]*x_pred[0,3] + A_Mat[6,4]*x_pred[0,4] + A_Mat[6,5]*x_pred[0,5] + A_Mat[6,6]*x_pred[0,6] + A_Mat[6,7]*x_pred[0,7]) + (B_Mat[6,0]*u_pred[0,0] + B_Mat[6,1]*u_pred[0,1] + B_Mat[6,2]*u_pred[0,2] + B_Mat[6,3]*u_pred[0,3] + B_Mat[6,4]*u_pred[0,4] + B_Mat[6,5]*u_pred[0,5] + B_Mat[6,6]*u_pred[0,6] + B_Mat[6,7]*u_pred[0,7]) + w_dist[6];
x_pred[1,7] := (A_Mat[7,0]*x_pred[0,0] + A_Mat[7,1]*x_pred[0,1] + A_Mat[7,2]*x_pred[0,2] + A_Mat[7,3]*x_pred[0,3] + A_Mat[7,4]*x_pred[0,4] + A_Mat[7,5]*x_pred[0,5] + A_Mat[7,6]*x_pred[0,6] + A_Mat[7,7]*x_pred[0,7]) + (B_Mat[7,0]*u_pred[0,0] + B_Mat[7,1]*u_pred[0,1] + B_Mat[7,2]*u_pred[0,2] + B_Mat[7,3]*u_pred[0,3] + B_Mat[7,4]*u_pred[0,4] + B_Mat[7,5]*u_pred[0,5] + B_Mat[7,6]*u_pred[0,6] + B_Mat[7,7]*u_pred[0,7]) + w_dist[7];
rMPC_StageCost := rMPC_StageCost + Q_Mat[0,0]*(x_pred[0,0]-x_ref[0])*(x_pred[0,0]-x_ref[0]) + R_Mat[0,0]*(u_pred[0,0]-u_ref[0])*(u_pred[0,0]-u_ref[0]);
rMPC_StageCost := rMPC_StageCost + Q_Mat[1,1]*(x_pred[0,1]-x_ref[1])*(x_pred[0,1]-x_ref[1]) + R_Mat[1,1]*(u_pred[0,1]-u_ref[1])*(u_pred[0,1]-u_ref[1]);
rMPC_StageCost := rMPC_StageCost + Q_Mat[2,2]*(x_pred[0,2]-x_ref[2])*(x_pred[0,2]-x_ref[2]) + R_Mat[2,2]*(u_pred[0,2]-u_ref[2])*(u_pred[0,2]-u_ref[2]);
rMPC_StageCost := rMPC_StageCost + Q_Mat[3,3]*(x_pred[0,3]-x_ref[3])*(x_pred[0,3]-x_ref[3]) + R_Mat[3,3]*(u_pred[0,3]-u_ref[3])*(u_pred[0,3]-u_ref[3]);
rMPC_StageCost := rMPC_StageCost + Q_Mat[4,4]*(x_pred[0,4]-x_ref[4])*(x_pred[0,4]-x_ref[4]) + R_Mat[4,4]*(u_pred[0,4]-u_ref[4])*(u_pred[0,4]-u_ref[4]);
rMPC_StageCost := rMPC_StageCost + Q_Mat[5,5]*(x_pred[0,5]-x_ref[5])*(x_pred[0,5]-x_ref[5]) + R_Mat[5,5]*(u_pred[0,5]-u_ref[5])*(u_pred[0,5]-u_ref[5]);
rMPC_StageCost := rMPC_StageCost + Q_Mat[6,6]*(x_pred[0,6]-x_ref[6])*(x_pred[0,6]-x_ref[6]) + R_Mat[6,6]*(u_pred[0,6]-u_ref[6])*(u_pred[0,6]-u_ref[6]);
rMPC_StageCost := rMPC_StageCost + Q_Mat[7,7]*(x_pred[0,7]-x_ref[7])*(x_pred[0,7]-x_ref[7]) + R_Mat[7,7]*(u_pred[0,7]-u_ref[7])*(u_pred[0,7]-u_ref[7]);
rMPC_StageCost := rMPC_StageCost + 2.0*Q_Mat[3,4]*(x_pred[0,3]-x_ref[3])*(x_pred[0,4]-x_ref[4]);

(* Horizon Step k = 1 -> 2 Explicit State Rollout *)
x_pred[2,0] := (A_Mat[0,0]*x_pred[1,0] + A_Mat[0,1]*x_pred[1,1] + A_Mat[0,2]*x_pred[1,2] + A_Mat[0,3]*x_pred[1,3] + A_Mat[0,4]*x_pred[1,4] + A_Mat[0,5]*x_pred[1,5] + A_Mat[0,6]*x_pred[1,6] + A_Mat[0,7]*x_pred[1,7]) + (B_Mat[0,0]*u_pred[1,0] + B_Mat[0,1]*u_pred[1,1] + B_Mat[0,2]*u_pred[1,2] + B_Mat[0,3]*u_pred[1,3] + B_Mat[0,4]*u_pred[1,4] + B_Mat[0,5]*u_pred[1,5] + B_Mat[0,6]*u_pred[1,6] + B_Mat[0,7]*u_pred[1,7]) + w_dist[0];
x_pred[2,1] := (A_Mat[1,0]*x_pred[1,0] + A_Mat[1,1]*x_pred[1,1] + A_Mat[1,2]*x_pred[1,2] + A_Mat[1,3]*x_pred[1,3] + A_Mat[1,4]*x_pred[1,4] + A_Mat[1,5]*x_pred[1,5] + A_Mat[1,6]*x_pred[1,6] + A_Mat[1,7]*x_pred[1,7]) + (B_Mat[1,0]*u_pred[1,0] + B_Mat[1,1]*u_pred[1,1] + B_Mat[1,2]*u_pred[1,2] + B_Mat[1,3]*u_pred[1,3] + B_Mat[1,4]*u_pred[1,4] + B_Mat[1,5]*u_pred[1,5] + B_Mat[1,6]*u_pred[1,6] + B_Mat[1,7]*u_pred[1,7]) + w_dist[1];
x_pred[2,2] := (A_Mat[2,0]*x_pred[1,0] + A_Mat[2,1]*x_pred[1,1] + A_Mat[2,2]*x_pred[1,2] + A_Mat[2,3]*x_pred[1,3] + A_Mat[2,4]*x_pred[1,4] + A_Mat[2,5]*x_pred[1,5] + A_Mat[2,6]*x_pred[1,6] + A_Mat[2,7]*x_pred[1,7]) + (B_Mat[2,0]*u_pred[1,0] + B_Mat[2,1]*u_pred[1,1] + B_Mat[2,2]*u_pred[1,2] + B_Mat[2,3]*u_pred[1,3] + B_Mat[2,4]*u_pred[1,4] + B_Mat[2,5]*u_pred[1,5] + B_Mat[2,6]*u_pred[1,6] + B_Mat[2,7]*u_pred[1,7]) + w_dist[2];
x_pred[2,3] := (A_Mat[3,0]*x_pred[1,0] + A_Mat[3,1]*x_pred[1,1] + A_Mat[3,2]*x_pred[1,2] + A_Mat[3,3]*x_pred[1,3] + A_Mat[3,4]*x_pred[1,4] + A_Mat[3,5]*x_pred[1,5] + A_Mat[3,6]*x_pred[1,6] + A_Mat[3,7]*x_pred[1,7]) + (B_Mat[3,0]*u_pred[1,0] + B_Mat[3,1]*u_pred[1,1] + B_Mat[3,2]*u_pred[1,2] + B_Mat[3,3]*u_pred[1,3] + B_Mat[3,4]*u_pred[1,4] + B_Mat[3,5]*u_pred[1,5] + B_Mat[3,6]*u_pred[1,6] + B_Mat[3,7]*u_pred[1,7]) + w_dist[3];
x_pred[2,4] := (A_Mat[4,0]*x_pred[1,0] + A_Mat[4,1]*x_pred[1,1] + A_Mat[4,2]*x_pred[1,2] + A_Mat[4,3]*x_pred[1,3] + A_Mat[4,4]*x_pred[1,4] + A_Mat[4,5]*x_pred[1,5] + A_Mat[4,6]*x_pred[1,6] + A_Mat[4,7]*x_pred[1,7]) + (B_Mat[4,0]*u_pred[1,0] + B_Mat[4,1]*u_pred[1,1] + B_Mat[4,2]*u_pred[1,2] + B_Mat[4,3]*u_pred[1,3] + B_Mat[4,4]*u_pred[1,4] + B_Mat[4,5]*u_pred[1,5] + B_Mat[4,6]*u_pred[1,6] + B_Mat[4,7]*u_pred[1,7]) + w_dist[4];
x_pred[2,5] := (A_Mat[5,0]*x_pred[1,0] + A_Mat[5,1]*x_pred[1,1] + A_Mat[5,2]*x_pred[1,2] + A_Mat[5,3]*x_pred[1,3] + A_Mat[5,4]*x_pred[1,4] + A_Mat[5,5]*x_pred[1,5] + A_Mat[5,6]*x_pred[1,6] + A_Mat[5,7]*x_pred[1,7]) + (B_Mat[5,0]*u_pred[1,0] + B_Mat[5,1]*u_pred[1,1] + B_Mat[5,2]*u_pred[1,2] + B_Mat[5,3]*u_pred[1,3] + B_Mat[5,4]*u_pred[1,4] + B_Mat[5,5]*u_pred[1,5] + B_Mat[5,6]*u_pred[1,6] + B_Mat[5,7]*u_pred[1,7]) + w_dist[5];
x_pred[2,6] := (A_Mat[6,0]*x_pred[1,0] + A_Mat[6,1]*x_pred[1,1] + A_Mat[6,2]*x_pred[1,2] + A_Mat[6,3]*x_pred[1,3] + A_Mat[6,4]*x_pred[1,4] + A_Mat[6,5]*x_pred[1,5] + A_Mat[6,6]*x_pred[1,6] + A_Mat[6,7]*x_pred[1,7]) + (B_Mat[6,0]*u_pred[1,0] + B_Mat[6,1]*u_pred[1,1] + B_Mat[6,2]*u_pred[1,2] + B_Mat[6,3]*u_pred[1,3] + B_Mat[6,4]*u_pred[1,4] + B_Mat[6,5]*u_pred[1,5] + B_Mat[6,6]*u_pred[1,6] + B_Mat[6,7]*u_pred[1,7]) + w_dist[6];
x_pred[2,7] := (A_Mat[7,0]*x_pred[1,0] + A_Mat[7,1]*x_pred[1,1] + A_Mat[7,2]*x_pred[1,2] + A_Mat[7,3]*x_pred[1,3] + A_Mat[7,4]*x_pred[1,4] + A_Mat[7,5]*x_pred[1,5] + A_Mat[7,6]*x_pred[1,6] + A_Mat[7,7]*x_pred[1,7]) + (B_Mat[7,0]*u_pred[1,0] + B_Mat[7,1]*u_pred[1,1] + B_Mat[7,2]*u_pred[1,2] + B_Mat[7,3]*u_pred[1,3] + B_Mat[7,4]*u_pred[1,4] + B_Mat[7,5]*u_pred[1,5] + B_Mat[7,6]*u_pred[1,6] + B_Mat[7,7]*u_pred[1,7]) + w_dist[7];
rMPC_StageCost := rMPC_StageCost + Q_Mat[0,0]*(x_pred[1,0]-x_ref[0])*(x_pred[1,0]-x_ref[0]) + R_Mat[0,0]*(u_pred[1,0]-u_ref[0])*(u_pred[1,0]-u_ref[0]);
rMPC_StageCost := rMPC_StageCost + Q_Mat[1,1]*(x_pred[1,1]-x_ref[1])*(x_pred[1,1]-x_ref[1]) + R_Mat[1,1]*(u_pred[1,1]-u_ref[1])*(u_pred[1,1]-u_ref[1]);
rMPC_StageCost := rMPC_StageCost + Q_Mat[2,2]*(x_pred[1,2]-x_ref[2])*(x_pred[1,2]-x_ref[2]) + R_Mat[2,2]*(u_pred[1,2]-u_ref[2])*(u_pred[1,2]-u_ref[2]);
rMPC_StageCost := rMPC_StageCost + Q_Mat[3,3]*(x_pred[1,3]-x_ref[3])*(x_pred[1,3]-x_ref[3]) + R_Mat[3,3]*(u_pred[1,3]-u_ref[3])*(u_pred[1,3]-u_ref[3]);
rMPC_StageCost := rMPC_StageCost + Q_Mat[4,4]*(x_pred[1,4]-x_ref[4])*(x_pred[1,4]-x_ref[4]) + R_Mat[4,4]*(u_pred[1,4]-u_ref[4])*(u_pred[1,4]-u_ref[4]);
rMPC_StageCost := rMPC_StageCost + Q_Mat[5,5]*(x_pred[1,5]-x_ref[5])*(x_pred[1,5]-x_ref[5]) + R_Mat[5,5]*(u_pred[1,5]-u_ref[5])*(u_pred[1,5]-u_ref[5]);
rMPC_StageCost := rMPC_StageCost + Q_Mat[6,6]*(x_pred[1,6]-x_ref[6])*(x_pred[1,6]-x_ref[6]) + R_Mat[6,6]*(u_pred[1,6]-u_ref[6])*(u_pred[1,6]-u_ref[6]);
rMPC_StageCost := rMPC_StageCost + Q_Mat[7,7]*(x_pred[1,7]-x_ref[7])*(x_pred[1,7]-x_ref[7]) + R_Mat[7,7]*(u_pred[1,7]-u_ref[7])*(u_pred[1,7]-u_ref[7]);
rMPC_StageCost := rMPC_StageCost + 2.0*Q_Mat[3,4]*(x_pred[1,3]-x_ref[3])*(x_pred[1,4]-x_ref[4]);

(* Horizon Step k = 2 -> 3 Explicit State Rollout *)
x_pred[3,0] := (A_Mat[0,0]*x_pred[2,0] + A_Mat[0,1]*x_pred[2,1] + A_Mat[0,2]*x_pred[2,2] + A_Mat[0,3]*x_pred[2,3] + A_Mat[0,4]*x_pred[2,4] + A_Mat[0,5]*x_pred[2,5] + A_Mat[0,6]*x_pred[2,6] + A_Mat[0,7]*x_pred[2,7]) + (B_Mat[0,0]*u_pred[2,0] + B_Mat[0,1]*u_pred[2,1] + B_Mat[0,2]*u_pred[2,2] + B_Mat[0,3]*u_pred[2,3] + B_Mat[0,4]*u_pred[2,4] + B_Mat[0,5]*u_pred[2,5] + B_Mat[0,6]*u_pred[2,6] + B_Mat[0,7]*u_pred[2,7]) + w_dist[0];
x_pred[3,1] := (A_Mat[1,0]*x_pred[2,0] + A_Mat[1,1]*x_pred[2,1] + A_Mat[1,2]*x_pred[2,2] + A_Mat[1,3]*x_pred[2,3] + A_Mat[1,4]*x_pred[2,4] + A_Mat[1,5]*x_pred[2,5] + A_Mat[1,6]*x_pred[2,6] + A_Mat[1,7]*x_pred[2,7]) + (B_Mat[1,0]*u_pred[2,0] + B_Mat[1,1]*u_pred[2,1] + B_Mat[1,2]*u_pred[2,2] + B_Mat[1,3]*u_pred[2,3] + B_Mat[1,4]*u_pred[2,4] + B_Mat[1,5]*u_pred[2,5] + B_Mat[1,6]*u_pred[2,6] + B_Mat[1,7]*u_pred[2,7]) + w_dist[1];
x_pred[3,2] := (A_Mat[2,0]*x_pred[2,0] + A_Mat[2,1]*x_pred[2,1] + A_Mat[2,2]*x_pred[2,2] + A_Mat[2,3]*x_pred[2,3] + A_Mat[2,4]*x_pred[2,4] + A_Mat[2,5]*x_pred[2,5] + A_Mat[2,6]*x_pred[2,6] + A_Mat[2,7]*x_pred[2,7]) + (B_Mat[2,0]*u_pred[2,0] + B_Mat[2,1]*u_pred[2,1] + B_Mat[2,2]*u_pred[2,2] + B_Mat[2,3]*u_pred[2,3] + B_Mat[2,4]*u_pred[2,4] + B_Mat[2,5]*u_pred[2,5] + B_Mat[2,6]*u_pred[2,6] + B_Mat[2,7]*u_pred[2,7]) + w_dist[2];
x_pred[3,3] := (A_Mat[3,0]*x_pred[2,0] + A_Mat[3,1]*x_pred[2,1] + A_Mat[3,2]*x_pred[2,2] + A_Mat[3,3]*x_pred[2,3] + A_Mat[3,4]*x_pred[2,4] + A_Mat[3,5]*x_pred[2,5] + A_Mat[3,6]*x_pred[2,6] + A_Mat[3,7]*x_pred[2,7]) + (B_Mat[3,0]*u_pred[2,0] + B_Mat[3,1]*u_pred[2,1] + B_Mat[3,2]*u_pred[2,2] + B_Mat[3,3]*u_pred[2,3] + B_Mat[3,4]*u_pred[2,4] + B_Mat[3,5]*u_pred[2,5] + B_Mat[3,6]*u_pred[2,6] + B_Mat[3,7]*u_pred[2,7]) + w_dist[3];
x_pred[3,4] := (A_Mat[4,0]*x_pred[2,0] + A_Mat[4,1]*x_pred[2,1] + A_Mat[4,2]*x_pred[2,2] + A_Mat[4,3]*x_pred[2,3] + A_Mat[4,4]*x_pred[2,4] + A_Mat[4,5]*x_pred[2,5] + A_Mat[4,6]*x_pred[2,6] + A_Mat[4,7]*x_pred[2,7]) + (B_Mat[4,0]*u_pred[2,0] + B_Mat[4,1]*u_pred[2,1] + B_Mat[4,2]*u_pred[2,2] + B_Mat[4,3]*u_pred[2,3] + B_Mat[4,4]*u_pred[2,4] + B_Mat[4,5]*u_pred[2,5] + B_Mat[4,6]*u_pred[2,6] + B_Mat[4,7]*u_pred[2,7]) + w_dist[4];
x_pred[3,5] := (A_Mat[5,0]*x_pred[2,0] + A_Mat[5,1]*x_pred[2,1] + A_Mat[5,2]*x_pred[2,2] + A_Mat[5,3]*x_pred[2,3] + A_Mat[5,4]*x_pred[2,4] + A_Mat[5,5]*x_pred[2,5] + A_Mat[5,6]*x_pred[2,6] + A_Mat[5,7]*x_pred[2,7]) + (B_Mat[5,0]*u_pred[2,0] + B_Mat[5,1]*u_pred[2,1] + B_Mat[5,2]*u_pred[2,2] + B_Mat[5,3]*u_pred[2,3] + B_Mat[5,4]*u_pred[2,4] + B_Mat[5,5]*u_pred[2,5] + B_Mat[5,6]*u_pred[2,6] + B_Mat[5,7]*u_pred[2,7]) + w_dist[5];
x_pred[3,6] := (A_Mat[6,0]*x_pred[2,0] + A_Mat[6,1]*x_pred[2,1] + A_Mat[6,2]*x_pred[2,2] + A_Mat[6,3]*x_pred[2,3] + A_Mat[6,4]*x_pred[2,4] + A_Mat[6,5]*x_pred[2,5] + A_Mat[6,6]*x_pred[2,6] + A_Mat[6,7]*x_pred[2,7]) + (B_Mat[6,0]*u_pred[2,0] + B_Mat[6,1]*u_pred[2,1] + B_Mat[6,2]*u_pred[2,2] + B_Mat[6,3]*u_pred[2,3] + B_Mat[6,4]*u_pred[2,4] + B_Mat[6,5]*u_pred[2,5] + B_Mat[6,6]*u_pred[2,6] + B_Mat[6,7]*u_pred[2,7]) + w_dist[6];
x_pred[3,7] := (A_Mat[7,0]*x_pred[2,0] + A_Mat[7,1]*x_pred[2,1] + A_Mat[7,2]*x_pred[2,2] + A_Mat[7,3]*x_pred[2,3] + A_Mat[7,4]*x_pred[2,4] + A_Mat[7,5]*x_pred[2,5] + A_Mat[7,6]*x_pred[2,6] + A_Mat[7,7]*x_pred[2,7]) + (B_Mat[7,0]*u_pred[2,0] + B_Mat[7,1]*u_pred[2,1] + B_Mat[7,2]*u_pred[2,2] + B_Mat[7,3]*u_pred[2,3] + B_Mat[7,4]*u_pred[2,4] + B_Mat[7,5]*u_pred[2,5] + B_Mat[7,6]*u_pred[2,6] + B_Mat[7,7]*u_pred[2,7]) + w_dist[7];
rMPC_StageCost := rMPC_StageCost + Q_Mat[0,0]*(x_pred[2,0]-x_ref[0])*(x_pred[2,0]-x_ref[0]) + R_Mat[0,0]*(u_pred[2,0]-u_ref[0])*(u_pred[2,0]-u_ref[0]);
rMPC_StageCost := rMPC_StageCost + Q_Mat[1,1]*(x_pred[2,1]-x_ref[1])*(x_pred[2,1]-x_ref[1]) + R_Mat[1,1]*(u_pred[2,1]-u_ref[1])*(u_pred[2,1]-u_ref[1]);
rMPC_StageCost := rMPC_StageCost + Q_Mat[2,2]*(x_pred[2,2]-x_ref[2])*(x_pred[2,2]-x_ref[2]) + R_Mat[2,2]*(u_pred[2,2]-u_ref[2])*(u_pred[2,2]-u_ref[2]);
rMPC_StageCost := rMPC_StageCost + Q_Mat[3,3]*(x_pred[2,3]-x_ref[3])*(x_pred[2,3]-x_ref[3]) + R_Mat[3,3]*(u_pred[2,3]-u_ref[3])*(u_pred[2,3]-u_ref[3]);
rMPC_StageCost := rMPC_StageCost + Q_Mat[4,4]*(x_pred[2,4]-x_ref[4])*(x_pred[2,4]-x_ref[4]) + R_Mat[4,4]*(u_pred[2,4]-u_ref[4])*(u_pred[2,4]-u_ref[4]);
rMPC_StageCost := rMPC_StageCost + Q_Mat[5,5]*(x_pred[2,5]-x_ref[5])*(x_pred[2,5]-x_ref[5]) + R_Mat[5,5]*(u_pred[2,5]-u_ref[5])*(u_pred[2,5]-u_ref[5]);
rMPC_StageCost := rMPC_StageCost + Q_Mat[6,6]*(x_pred[2,6]-x_ref[6])*(x_pred[2,6]-x_ref[6]) + R_Mat[6,6]*(u_pred[2,6]-u_ref[6])*(u_pred[2,6]-u_ref[6]);
rMPC_StageCost := rMPC_StageCost + Q_Mat[7,7]*(x_pred[2,7]-x_ref[7])*(x_pred[2,7]-x_ref[7]) + R_Mat[7,7]*(u_pred[2,7]-u_ref[7])*(u_pred[2,7]-u_ref[7]);
rMPC_StageCost := rMPC_StageCost + 2.0*Q_Mat[3,4]*(x_pred[2,3]-x_ref[3])*(x_pred[2,4]-x_ref[4]);

(* Horizon Step k = 3 -> 4 Explicit State Rollout *)
x_pred[4,0] := (A_Mat[0,0]*x_pred[3,0] + A_Mat[0,1]*x_pred[3,1] + A_Mat[0,2]*x_pred[3,2] + A_Mat[0,3]*x_pred[3,3] + A_Mat[0,4]*x_pred[3,4] + A_Mat[0,5]*x_pred[3,5] + A_Mat[0,6]*x_pred[3,6] + A_Mat[0,7]*x_pred[3,7]) + (B_Mat[0,0]*u_pred[3,0] + B_Mat[0,1]*u_pred[3,1] + B_Mat[0,2]*u_pred[3,2] + B_Mat[0,3]*u_pred[3,3] + B_Mat[0,4]*u_pred[3,4] + B_Mat[0,5]*u_pred[3,5] + B_Mat[0,6]*u_pred[3,6] + B_Mat[0,7]*u_pred[3,7]) + w_dist[0];
x_pred[4,1] := (A_Mat[1,0]*x_pred[3,0] + A_Mat[1,1]*x_pred[3,1] + A_Mat[1,2]*x_pred[3,2] + A_Mat[1,3]*x_pred[3,3] + A_Mat[1,4]*x_pred[3,4] + A_Mat[1,5]*x_pred[3,5] + A_Mat[1,6]*x_pred[3,6] + A_Mat[1,7]*x_pred[3,7]) + (B_Mat[1,0]*u_pred[3,0] + B_Mat[1,1]*u_pred[3,1] + B_Mat[1,2]*u_pred[3,2] + B_Mat[1,3]*u_pred[3,3] + B_Mat[1,4]*u_pred[3,4] + B_Mat[1,5]*u_pred[3,5] + B_Mat[1,6]*u_pred[3,6] + B_Mat[1,7]*u_pred[3,7]) + w_dist[1];
x_pred[4,2] := (A_Mat[2,0]*x_pred[3,0] + A_Mat[2,1]*x_pred[3,1] + A_Mat[2,2]*x_pred[3,2] + A_Mat[2,3]*x_pred[3,3] + A_Mat[2,4]*x_pred[3,4] + A_Mat[2,5]*x_pred[3,5] + A_Mat[2,6]*x_pred[3,6] + A_Mat[2,7]*x_pred[3,7]) + (B_Mat[2,0]*u_pred[3,0] + B_Mat[2,1]*u_pred[3,1] + B_Mat[2,2]*u_pred[3,2] + B_Mat[2,3]*u_pred[3,3] + B_Mat[2,4]*u_pred[3,4] + B_Mat[2,5]*u_pred[3,5] + B_Mat[2,6]*u_pred[3,6] + B_Mat[2,7]*u_pred[3,7]) + w_dist[2];
x_pred[4,3] := (A_Mat[3,0]*x_pred[3,0] + A_Mat[3,1]*x_pred[3,1] + A_Mat[3,2]*x_pred[3,2] + A_Mat[3,3]*x_pred[3,3] + A_Mat[3,4]*x_pred[3,4] + A_Mat[3,5]*x_pred[3,5] + A_Mat[3,6]*x_pred[3,6] + A_Mat[3,7]*x_pred[3,7]) + (B_Mat[3,0]*u_pred[3,0] + B_Mat[3,1]*u_pred[3,1] + B_Mat[3,2]*u_pred[3,2] + B_Mat[3,3]*u_pred[3,3] + B_Mat[3,4]*u_pred[3,4] + B_Mat[3,5]*u_pred[3,5] + B_Mat[3,6]*u_pred[3,6] + B_Mat[3,7]*u_pred[3,7]) + w_dist[3];
x_pred[4,4] := (A_Mat[4,0]*x_pred[3,0] + A_Mat[4,1]*x_pred[3,1] + A_Mat[4,2]*x_pred[3,2] + A_Mat[4,3]*x_pred[3,3] + A_Mat[4,4]*x_pred[3,4] + A_Mat[4,5]*x_pred[3,5] + A_Mat[4,6]*x_pred[3,6] + A_Mat[4,7]*x_pred[3,7]) + (B_Mat[4,0]*u_pred[3,0] + B_Mat[4,1]*u_pred[3,1] + B_Mat[4,2]*u_pred[3,2] + B_Mat[4,3]*u_pred[3,3] + B_Mat[4,4]*u_pred[3,4] + B_Mat[4,5]*u_pred[3,5] + B_Mat[4,6]*u_pred[3,6] + B_Mat[4,7]*u_pred[3,7]) + w_dist[4];
x_pred[4,5] := (A_Mat[5,0]*x_pred[3,0] + A_Mat[5,1]*x_pred[3,1] + A_Mat[5,2]*x_pred[3,2] + A_Mat[5,3]*x_pred[3,3] + A_Mat[5,4]*x_pred[3,4] + A_Mat[5,5]*x_pred[3,5] + A_Mat[5,6]*x_pred[3,6] + A_Mat[5,7]*x_pred[3,7]) + (B_Mat[5,0]*u_pred[3,0] + B_Mat[5,1]*u_pred[3,1] + B_Mat[5,2]*u_pred[3,2] + B_Mat[5,3]*u_pred[3,3] + B_Mat[5,4]*u_pred[3,4] + B_Mat[5,5]*u_pred[3,5] + B_Mat[5,6]*u_pred[3,6] + B_Mat[5,7]*u_pred[3,7]) + w_dist[5];
x_pred[4,6] := (A_Mat[6,0]*x_pred[3,0] + A_Mat[6,1]*x_pred[3,1] + A_Mat[6,2]*x_pred[3,2] + A_Mat[6,3]*x_pred[3,3] + A_Mat[6,4]*x_pred[3,4] + A_Mat[6,5]*x_pred[3,5] + A_Mat[6,6]*x_pred[3,6] + A_Mat[6,7]*x_pred[3,7]) + (B_Mat[6,0]*u_pred[3,0] + B_Mat[6,1]*u_pred[3,1] + B_Mat[6,2]*u_pred[3,2] + B_Mat[6,3]*u_pred[3,3] + B_Mat[6,4]*u_pred[3,4] + B_Mat[6,5]*u_pred[3,5] + B_Mat[6,6]*u_pred[3,6] + B_Mat[6,7]*u_pred[3,7]) + w_dist[6];
x_pred[4,7] := (A_Mat[7,0]*x_pred[3,0] + A_Mat[7,1]*x_pred[3,1] + A_Mat[7,2]*x_pred[3,2] + A_Mat[7,3]*x_pred[3,3] + A_Mat[7,4]*x_pred[3,4] + A_Mat[7,5]*x_pred[3,5] + A_Mat[7,6]*x_pred[3,6] + A_Mat[7,7]*x_pred[3,7]) + (B_Mat[7,0]*u_pred[3,0] + B_Mat[7,1]*u_pred[3,1] + B_Mat[7,2]*u_pred[3,2] + B_Mat[7,3]*u_pred[3,3] + B_Mat[7,4]*u_pred[3,4] + B_Mat[7,5]*u_pred[3,5] + B_Mat[7,6]*u_pred[3,6] + B_Mat[7,7]*u_pred[3,7]) + w_dist[7];
rMPC_StageCost := rMPC_StageCost + Q_Mat[0,0]*(x_pred[3,0]-x_ref[0])*(x_pred[3,0]-x_ref[0]) + R_Mat[0,0]*(u_pred[3,0]-u_ref[0])*(u_pred[3,0]-u_ref[0]);
rMPC_StageCost := rMPC_StageCost + Q_Mat[1,1]*(x_pred[3,1]-x_ref[1])*(x_pred[3,1]-x_ref[1]) + R_Mat[1,1]*(u_pred[3,1]-u_ref[1])*(u_pred[3,1]-u_ref[1]);
rMPC_StageCost := rMPC_StageCost + Q_Mat[2,2]*(x_pred[3,2]-x_ref[2])*(x_pred[3,2]-x_ref[2]) + R_Mat[2,2]*(u_pred[3,2]-u_ref[2])*(u_pred[3,2]-u_ref[2]);
rMPC_StageCost := rMPC_StageCost + Q_Mat[3,3]*(x_pred[3,3]-x_ref[3])*(x_pred[3,3]-x_ref[3]) + R_Mat[3,3]*(u_pred[3,3]-u_ref[3])*(u_pred[3,3]-u_ref[3]);
rMPC_StageCost := rMPC_StageCost + Q_Mat[4,4]*(x_pred[3,4]-x_ref[4])*(x_pred[3,4]-x_ref[4]) + R_Mat[4,4]*(u_pred[3,4]-u_ref[4])*(u_pred[3,4]-u_ref[4]);
rMPC_StageCost := rMPC_StageCost + Q_Mat[5,5]*(x_pred[3,5]-x_ref[5])*(x_pred[3,5]-x_ref[5]) + R_Mat[5,5]*(u_pred[3,5]-u_ref[5])*(u_pred[3,5]-u_ref[5]);
rMPC_StageCost := rMPC_StageCost + Q_Mat[6,6]*(x_pred[3,6]-x_ref[6])*(x_pred[3,6]-x_ref[6]) + R_Mat[6,6]*(u_pred[3,6]-u_ref[6])*(u_pred[3,6]-u_ref[6]);
rMPC_StageCost := rMPC_StageCost + Q_Mat[7,7]*(x_pred[3,7]-x_ref[7])*(x_pred[3,7]-x_ref[7]) + R_Mat[7,7]*(u_pred[3,7]-u_ref[7])*(u_pred[3,7]-u_ref[7]);
rMPC_StageCost := rMPC_StageCost + 2.0*Q_Mat[3,4]*(x_pred[3,3]-x_ref[3])*(x_pred[3,4]-x_ref[4]);

(* Horizon Step k = 4 -> 5 Explicit State Rollout *)
x_pred[5,0] := (A_Mat[0,0]*x_pred[4,0] + A_Mat[0,1]*x_pred[4,1] + A_Mat[0,2]*x_pred[4,2] + A_Mat[0,3]*x_pred[4,3] + A_Mat[0,4]*x_pred[4,4] + A_Mat[0,5]*x_pred[4,5] + A_Mat[0,6]*x_pred[4,6] + A_Mat[0,7]*x_pred[4,7]) + (B_Mat[0,0]*u_pred[4,0] + B_Mat[0,1]*u_pred[4,1] + B_Mat[0,2]*u_pred[4,2] + B_Mat[0,3]*u_pred[4,3] + B_Mat[0,4]*u_pred[4,4] + B_Mat[0,5]*u_pred[4,5] + B_Mat[0,6]*u_pred[4,6] + B_Mat[0,7]*u_pred[4,7]) + w_dist[0];
x_pred[5,1] := (A_Mat[1,0]*x_pred[4,0] + A_Mat[1,1]*x_pred[4,1] + A_Mat[1,2]*x_pred[4,2] + A_Mat[1,3]*x_pred[4,3] + A_Mat[1,4]*x_pred[4,4] + A_Mat[1,5]*x_pred[4,5] + A_Mat[1,6]*x_pred[4,6] + A_Mat[1,7]*x_pred[4,7]) + (B_Mat[1,0]*u_pred[4,0] + B_Mat[1,1]*u_pred[4,1] + B_Mat[1,2]*u_pred[4,2] + B_Mat[1,3]*u_pred[4,3] + B_Mat[1,4]*u_pred[4,4] + B_Mat[1,5]*u_pred[4,5] + B_Mat[1,6]*u_pred[4,6] + B_Mat[1,7]*u_pred[4,7]) + w_dist[1];
x_pred[5,2] := (A_Mat[2,0]*x_pred[4,0] + A_Mat[2,1]*x_pred[4,1] + A_Mat[2,2]*x_pred[4,2] + A_Mat[2,3]*x_pred[4,3] + A_Mat[2,4]*x_pred[4,4] + A_Mat[2,5]*x_pred[4,5] + A_Mat[2,6]*x_pred[4,6] + A_Mat[2,7]*x_pred[4,7]) + (B_Mat[2,0]*u_pred[4,0] + B_Mat[2,1]*u_pred[4,1] + B_Mat[2,2]*u_pred[4,2] + B_Mat[2,3]*u_pred[4,3] + B_Mat[2,4]*u_pred[4,4] + B_Mat[2,5]*u_pred[4,5] + B_Mat[2,6]*u_pred[4,6] + B_Mat[2,7]*u_pred[4,7]) + w_dist[2];
x_pred[5,3] := (A_Mat[3,0]*x_pred[4,0] + A_Mat[3,1]*x_pred[4,1] + A_Mat[3,2]*x_pred[4,2] + A_Mat[3,3]*x_pred[4,3] + A_Mat[3,4]*x_pred[4,4] + A_Mat[3,5]*x_pred[4,5] + A_Mat[3,6]*x_pred[4,6] + A_Mat[3,7]*x_pred[4,7]) + (B_Mat[3,0]*u_pred[4,0] + B_Mat[3,1]*u_pred[4,1] + B_Mat[3,2]*u_pred[4,2] + B_Mat[3,3]*u_pred[4,3] + B_Mat[3,4]*u_pred[4,4] + B_Mat[3,5]*u_pred[4,5] + B_Mat[3,6]*u_pred[4,6] + B_Mat[3,7]*u_pred[4,7]) + w_dist[3];
x_pred[5,4] := (A_Mat[4,0]*x_pred[4,0] + A_Mat[4,1]*x_pred[4,1] + A_Mat[4,2]*x_pred[4,2] + A_Mat[4,3]*x_pred[4,3] + A_Mat[4,4]*x_pred[4,4] + A_Mat[4,5]*x_pred[4,5] + A_Mat[4,6]*x_pred[4,6] + A_Mat[4,7]*x_pred[4,7]) + (B_Mat[4,0]*u_pred[4,0] + B_Mat[4,1]*u_pred[4,1] + B_Mat[4,2]*u_pred[4,2] + B_Mat[4,3]*u_pred[4,3] + B_Mat[4,4]*u_pred[4,4] + B_Mat[4,5]*u_pred[4,5] + B_Mat[4,6]*u_pred[4,6] + B_Mat[4,7]*u_pred[4,7]) + w_dist[4];
x_pred[5,5] := (A_Mat[5,0]*x_pred[4,0] + A_Mat[5,1]*x_pred[4,1] + A_Mat[5,2]*x_pred[4,2] + A_Mat[5,3]*x_pred[4,3] + A_Mat[5,4]*x_pred[4,4] + A_Mat[5,5]*x_pred[4,5] + A_Mat[5,6]*x_pred[4,6] + A_Mat[5,7]*x_pred[4,7]) + (B_Mat[5,0]*u_pred[4,0] + B_Mat[5,1]*u_pred[4,1] + B_Mat[5,2]*u_pred[4,2] + B_Mat[5,3]*u_pred[4,3] + B_Mat[5,4]*u_pred[4,4] + B_Mat[5,5]*u_pred[4,5] + B_Mat[5,6]*u_pred[4,6] + B_Mat[5,7]*u_pred[4,7]) + w_dist[5];
x_pred[5,6] := (A_Mat[6,0]*x_pred[4,0] + A_Mat[6,1]*x_pred[4,1] + A_Mat[6,2]*x_pred[4,2] + A_Mat[6,3]*x_pred[4,3] + A_Mat[6,4]*x_pred[4,4] + A_Mat[6,5]*x_pred[4,5] + A_Mat[6,6]*x_pred[4,6] + A_Mat[6,7]*x_pred[4,7]) + (B_Mat[6,0]*u_pred[4,0] + B_Mat[6,1]*u_pred[4,1] + B_Mat[6,2]*u_pred[4,2] + B_Mat[6,3]*u_pred[4,3] + B_Mat[6,4]*u_pred[4,4] + B_Mat[6,5]*u_pred[4,5] + B_Mat[6,6]*u_pred[4,6] + B_Mat[6,7]*u_pred[4,7]) + w_dist[6];
x_pred[5,7] := (A_Mat[7,0]*x_pred[4,0] + A_Mat[7,1]*x_pred[4,1] + A_Mat[7,2]*x_pred[4,2] + A_Mat[7,3]*x_pred[4,3] + A_Mat[7,4]*x_pred[4,4] + A_Mat[7,5]*x_pred[4,5] + A_Mat[7,6]*x_pred[4,6] + A_Mat[7,7]*x_pred[4,7]) + (B_Mat[7,0]*u_pred[4,0] + B_Mat[7,1]*u_pred[4,1] + B_Mat[7,2]*u_pred[4,2] + B_Mat[7,3]*u_pred[4,3] + B_Mat[7,4]*u_pred[4,4] + B_Mat[7,5]*u_pred[4,5] + B_Mat[7,6]*u_pred[4,6] + B_Mat[7,7]*u_pred[4,7]) + w_dist[7];
rMPC_StageCost := rMPC_StageCost + Q_Mat[0,0]*(x_pred[4,0]-x_ref[0])*(x_pred[4,0]-x_ref[0]) + R_Mat[0,0]*(u_pred[4,0]-u_ref[0])*(u_pred[4,0]-u_ref[0]);
rMPC_StageCost := rMPC_StageCost + Q_Mat[1,1]*(x_pred[4,1]-x_ref[1])*(x_pred[4,1]-x_ref[1]) + R_Mat[1,1]*(u_pred[4,1]-u_ref[1])*(u_pred[4,1]-u_ref[1]);
rMPC_StageCost := rMPC_StageCost + Q_Mat[2,2]*(x_pred[4,2]-x_ref[2])*(x_pred[4,2]-x_ref[2]) + R_Mat[2,2]*(u_pred[4,2]-u_ref[2])*(u_pred[4,2]-u_ref[2]);
rMPC_StageCost := rMPC_StageCost + Q_Mat[3,3]*(x_pred[4,3]-x_ref[3])*(x_pred[4,3]-x_ref[3]) + R_Mat[3,3]*(u_pred[4,3]-u_ref[3])*(u_pred[4,3]-u_ref[3]);
rMPC_StageCost := rMPC_StageCost + Q_Mat[4,4]*(x_pred[4,4]-x_ref[4])*(x_pred[4,4]-x_ref[4]) + R_Mat[4,4]*(u_pred[4,4]-u_ref[4])*(u_pred[4,4]-u_ref[4]);
rMPC_StageCost := rMPC_StageCost + Q_Mat[5,5]*(x_pred[4,5]-x_ref[5])*(x_pred[4,5]-x_ref[5]) + R_Mat[5,5]*(u_pred[4,5]-u_ref[5])*(u_pred[4,5]-u_ref[5]);
rMPC_StageCost := rMPC_StageCost + Q_Mat[6,6]*(x_pred[4,6]-x_ref[6])*(x_pred[4,6]-x_ref[6]) + R_Mat[6,6]*(u_pred[4,6]-u_ref[6])*(u_pred[4,6]-u_ref[6]);
rMPC_StageCost := rMPC_StageCost + Q_Mat[7,7]*(x_pred[4,7]-x_ref[7])*(x_pred[4,7]-x_ref[7]) + R_Mat[7,7]*(u_pred[4,7]-u_ref[7])*(u_pred[4,7]-u_ref[7]);
rMPC_StageCost := rMPC_StageCost + 2.0*Q_Mat[3,4]*(x_pred[4,3]-x_ref[3])*(x_pred[4,4]-x_ref[4]);

(* Horizon Step k = 5 -> 6 Explicit State Rollout *)
x_pred[6,0] := (A_Mat[0,0]*x_pred[5,0] + A_Mat[0,1]*x_pred[5,1] + A_Mat[0,2]*x_pred[5,2] + A_Mat[0,3]*x_pred[5,3] + A_Mat[0,4]*x_pred[5,4] + A_Mat[0,5]*x_pred[5,5] + A_Mat[0,6]*x_pred[5,6] + A_Mat[0,7]*x_pred[5,7]) + (B_Mat[0,0]*u_pred[5,0] + B_Mat[0,1]*u_pred[5,1] + B_Mat[0,2]*u_pred[5,2] + B_Mat[0,3]*u_pred[5,3] + B_Mat[0,4]*u_pred[5,4] + B_Mat[0,5]*u_pred[5,5] + B_Mat[0,6]*u_pred[5,6] + B_Mat[0,7]*u_pred[5,7]) + w_dist[0];
x_pred[6,1] := (A_Mat[1,0]*x_pred[5,0] + A_Mat[1,1]*x_pred[5,1] + A_Mat[1,2]*x_pred[5,2] + A_Mat[1,3]*x_pred[5,3] + A_Mat[1,4]*x_pred[5,4] + A_Mat[1,5]*x_pred[5,5] + A_Mat[1,6]*x_pred[5,6] + A_Mat[1,7]*x_pred[5,7]) + (B_Mat[1,0]*u_pred[5,0] + B_Mat[1,1]*u_pred[5,1] + B_Mat[1,2]*u_pred[5,2] + B_Mat[1,3]*u_pred[5,3] + B_Mat[1,4]*u_pred[5,4] + B_Mat[1,5]*u_pred[5,5] + B_Mat[1,6]*u_pred[5,6] + B_Mat[1,7]*u_pred[5,7]) + w_dist[1];
x_pred[6,2] := (A_Mat[2,0]*x_pred[5,0] + A_Mat[2,1]*x_pred[5,1] + A_Mat[2,2]*x_pred[5,2] + A_Mat[2,3]*x_pred[5,3] + A_Mat[2,4]*x_pred[5,4] + A_Mat[2,5]*x_pred[5,5] + A_Mat[2,6]*x_pred[5,6] + A_Mat[2,7]*x_pred[5,7]) + (B_Mat[2,0]*u_pred[5,0] + B_Mat[2,1]*u_pred[5,1] + B_Mat[2,2]*u_pred[5,2] + B_Mat[2,3]*u_pred[5,3] + B_Mat[2,4]*u_pred[5,4] + B_Mat[2,5]*u_pred[5,5] + B_Mat[2,6]*u_pred[5,6] + B_Mat[2,7]*u_pred[5,7]) + w_dist[2];
x_pred[6,3] := (A_Mat[3,0]*x_pred[5,0] + A_Mat[3,1]*x_pred[5,1] + A_Mat[3,2]*x_pred[5,2] + A_Mat[3,3]*x_pred[5,3] + A_Mat[3,4]*x_pred[5,4] + A_Mat[3,5]*x_pred[5,5] + A_Mat[3,6]*x_pred[5,6] + A_Mat[3,7]*x_pred[5,7]) + (B_Mat[3,0]*u_pred[5,0] + B_Mat[3,1]*u_pred[5,1] + B_Mat[3,2]*u_pred[5,2] + B_Mat[3,3]*u_pred[5,3] + B_Mat[3,4]*u_pred[5,4] + B_Mat[3,5]*u_pred[5,5] + B_Mat[3,6]*u_pred[5,6] + B_Mat[3,7]*u_pred[5,7]) + w_dist[3];
x_pred[6,4] := (A_Mat[4,0]*x_pred[5,0] + A_Mat[4,1]*x_pred[5,1] + A_Mat[4,2]*x_pred[5,2] + A_Mat[4,3]*x_pred[5,3] + A_Mat[4,4]*x_pred[5,4] + A_Mat[4,5]*x_pred[5,5] + A_Mat[4,6]*x_pred[5,6] + A_Mat[4,7]*x_pred[5,7]) + (B_Mat[4,0]*u_pred[5,0] + B_Mat[4,1]*u_pred[5,1] + B_Mat[4,2]*u_pred[5,2] + B_Mat[4,3]*u_pred[5,3] + B_Mat[4,4]*u_pred[5,4] + B_Mat[4,5]*u_pred[5,5] + B_Mat[4,6]*u_pred[5,6] + B_Mat[4,7]*u_pred[5,7]) + w_dist[4];
x_pred[6,5] := (A_Mat[5,0]*x_pred[5,0] + A_Mat[5,1]*x_pred[5,1] + A_Mat[5,2]*x_pred[5,2] + A_Mat[5,3]*x_pred[5,3] + A_Mat[5,4]*x_pred[5,4] + A_Mat[5,5]*x_pred[5,5] + A_Mat[5,6]*x_pred[5,6] + A_Mat[5,7]*x_pred[5,7]) + (B_Mat[5,0]*u_pred[5,0] + B_Mat[5,1]*u_pred[5,1] + B_Mat[5,2]*u_pred[5,2] + B_Mat[5,3]*u_pred[5,3] + B_Mat[5,4]*u_pred[5,4] + B_Mat[5,5]*u_pred[5,5] + B_Mat[5,6]*u_pred[5,6] + B_Mat[5,7]*u_pred[5,7]) + w_dist[5];
x_pred[6,6] := (A_Mat[6,0]*x_pred[5,0] + A_Mat[6,1]*x_pred[5,1] + A_Mat[6,2]*x_pred[5,2] + A_Mat[6,3]*x_pred[5,3] + A_Mat[6,4]*x_pred[5,4] + A_Mat[6,5]*x_pred[5,5] + A_Mat[6,6]*x_pred[5,6] + A_Mat[6,7]*x_pred[5,7]) + (B_Mat[6,0]*u_pred[5,0] + B_Mat[6,1]*u_pred[5,1] + B_Mat[6,2]*u_pred[5,2] + B_Mat[6,3]*u_pred[5,3] + B_Mat[6,4]*u_pred[5,4] + B_Mat[6,5]*u_pred[5,5] + B_Mat[6,6]*u_pred[5,6] + B_Mat[6,7]*u_pred[5,7]) + w_dist[6];
x_pred[6,7] := (A_Mat[7,0]*x_pred[5,0] + A_Mat[7,1]*x_pred[5,1] + A_Mat[7,2]*x_pred[5,2] + A_Mat[7,3]*x_pred[5,3] + A_Mat[7,4]*x_pred[5,4] + A_Mat[7,5]*x_pred[5,5] + A_Mat[7,6]*x_pred[5,6] + A_Mat[7,7]*x_pred[5,7]) + (B_Mat[7,0]*u_pred[5,0] + B_Mat[7,1]*u_pred[5,1] + B_Mat[7,2]*u_pred[5,2] + B_Mat[7,3]*u_pred[5,3] + B_Mat[7,4]*u_pred[5,4] + B_Mat[7,5]*u_pred[5,5] + B_Mat[7,6]*u_pred[5,6] + B_Mat[7,7]*u_pred[5,7]) + w_dist[7];
rMPC_StageCost := rMPC_StageCost + Q_Mat[0,0]*(x_pred[5,0]-x_ref[0])*(x_pred[5,0]-x_ref[0]) + R_Mat[0,0]*(u_pred[5,0]-u_ref[0])*(u_pred[5,0]-u_ref[0]);
rMPC_StageCost := rMPC_StageCost + Q_Mat[1,1]*(x_pred[5,1]-x_ref[1])*(x_pred[5,1]-x_ref[1]) + R_Mat[1,1]*(u_pred[5,1]-u_ref[1])*(u_pred[5,1]-u_ref[1]);
rMPC_StageCost := rMPC_StageCost + Q_Mat[2,2]*(x_pred[5,2]-x_ref[2])*(x_pred[5,2]-x_ref[2]) + R_Mat[2,2]*(u_pred[5,2]-u_ref[2])*(u_pred[5,2]-u_ref[2]);
rMPC_StageCost := rMPC_StageCost + Q_Mat[3,3]*(x_pred[5,3]-x_ref[3])*(x_pred[5,3]-x_ref[3]) + R_Mat[3,3]*(u_pred[5,3]-u_ref[3])*(u_pred[5,3]-u_ref[3]);
rMPC_StageCost := rMPC_StageCost + Q_Mat[4,4]*(x_pred[5,4]-x_ref[4])*(x_pred[5,4]-x_ref[4]) + R_Mat[4,4]*(u_pred[5,4]-u_ref[4])*(u_pred[5,4]-u_ref[4]);
rMPC_StageCost := rMPC_StageCost + Q_Mat[5,5]*(x_pred[5,5]-x_ref[5])*(x_pred[5,5]-x_ref[5]) + R_Mat[5,5]*(u_pred[5,5]-u_ref[5])*(u_pred[5,5]-u_ref[5]);
rMPC_StageCost := rMPC_StageCost + Q_Mat[6,6]*(x_pred[5,6]-x_ref[6])*(x_pred[5,6]-x_ref[6]) + R_Mat[6,6]*(u_pred[5,6]-u_ref[6])*(u_pred[5,6]-u_ref[6]);
rMPC_StageCost := rMPC_StageCost + Q_Mat[7,7]*(x_pred[5,7]-x_ref[7])*(x_pred[5,7]-x_ref[7]) + R_Mat[7,7]*(u_pred[5,7]-u_ref[7])*(u_pred[5,7]-u_ref[7]);
rMPC_StageCost := rMPC_StageCost + 2.0*Q_Mat[3,4]*(x_pred[5,3]-x_ref[3])*(x_pred[5,4]-x_ref[4]);

(* Horizon Step k = 6 -> 7 Explicit State Rollout *)
x_pred[7,0] := (A_Mat[0,0]*x_pred[6,0] + A_Mat[0,1]*x_pred[6,1] + A_Mat[0,2]*x_pred[6,2] + A_Mat[0,3]*x_pred[6,3] + A_Mat[0,4]*x_pred[6,4] + A_Mat[0,5]*x_pred[6,5] + A_Mat[0,6]*x_pred[6,6] + A_Mat[0,7]*x_pred[6,7]) + (B_Mat[0,0]*u_pred[6,0] + B_Mat[0,1]*u_pred[6,1] + B_Mat[0,2]*u_pred[6,2] + B_Mat[0,3]*u_pred[6,3] + B_Mat[0,4]*u_pred[6,4] + B_Mat[0,5]*u_pred[6,5] + B_Mat[0,6]*u_pred[6,6] + B_Mat[0,7]*u_pred[6,7]) + w_dist[0];
x_pred[7,1] := (A_Mat[1,0]*x_pred[6,0] + A_Mat[1,1]*x_pred[6,1] + A_Mat[1,2]*x_pred[6,2] + A_Mat[1,3]*x_pred[6,3] + A_Mat[1,4]*x_pred[6,4] + A_Mat[1,5]*x_pred[6,5] + A_Mat[1,6]*x_pred[6,6] + A_Mat[1,7]*x_pred[6,7]) + (B_Mat[1,0]*u_pred[6,0] + B_Mat[1,1]*u_pred[6,1] + B_Mat[1,2]*u_pred[6,2] + B_Mat[1,3]*u_pred[6,3] + B_Mat[1,4]*u_pred[6,4] + B_Mat[1,5]*u_pred[6,5] + B_Mat[1,6]*u_pred[6,6] + B_Mat[1,7]*u_pred[6,7]) + w_dist[1];
x_pred[7,2] := (A_Mat[2,0]*x_pred[6,0] + A_Mat[2,1]*x_pred[6,1] + A_Mat[2,2]*x_pred[6,2] + A_Mat[2,3]*x_pred[6,3] + A_Mat[2,4]*x_pred[6,4] + A_Mat[2,5]*x_pred[6,5] + A_Mat[2,6]*x_pred[6,6] + A_Mat[2,7]*x_pred[6,7]) + (B_Mat[2,0]*u_pred[6,0] + B_Mat[2,1]*u_pred[6,1] + B_Mat[2,2]*u_pred[6,2] + B_Mat[2,3]*u_pred[6,3] + B_Mat[2,4]*u_pred[6,4] + B_Mat[2,5]*u_pred[6,5] + B_Mat[2,6]*u_pred[6,6] + B_Mat[2,7]*u_pred[6,7]) + w_dist[2];
x_pred[7,3] := (A_Mat[3,0]*x_pred[6,0] + A_Mat[3,1]*x_pred[6,1] + A_Mat[3,2]*x_pred[6,2] + A_Mat[3,3]*x_pred[6,3] + A_Mat[3,4]*x_pred[6,4] + A_Mat[3,5]*x_pred[6,5] + A_Mat[3,6]*x_pred[6,6] + A_Mat[3,7]*x_pred[6,7]) + (B_Mat[3,0]*u_pred[6,0] + B_Mat[3,1]*u_pred[6,1] + B_Mat[3,2]*u_pred[6,2] + B_Mat[3,3]*u_pred[6,3] + B_Mat[3,4]*u_pred[6,4] + B_Mat[3,5]*u_pred[6,5] + B_Mat[3,6]*u_pred[6,6] + B_Mat[3,7]*u_pred[6,7]) + w_dist[3];
x_pred[7,4] := (A_Mat[4,0]*x_pred[6,0] + A_Mat[4,1]*x_pred[6,1] + A_Mat[4,2]*x_pred[6,2] + A_Mat[4,3]*x_pred[6,3] + A_Mat[4,4]*x_pred[6,4] + A_Mat[4,5]*x_pred[6,5] + A_Mat[4,6]*x_pred[6,6] + A_Mat[4,7]*x_pred[6,7]) + (B_Mat[4,0]*u_pred[6,0] + B_Mat[4,1]*u_pred[6,1] + B_Mat[4,2]*u_pred[6,2] + B_Mat[4,3]*u_pred[6,3] + B_Mat[4,4]*u_pred[6,4] + B_Mat[4,5]*u_pred[6,5] + B_Mat[4,6]*u_pred[6,6] + B_Mat[4,7]*u_pred[6,7]) + w_dist[4];
x_pred[7,5] := (A_Mat[5,0]*x_pred[6,0] + A_Mat[5,1]*x_pred[6,1] + A_Mat[5,2]*x_pred[6,2] + A_Mat[5,3]*x_pred[6,3] + A_Mat[5,4]*x_pred[6,4] + A_Mat[5,5]*x_pred[6,5] + A_Mat[5,6]*x_pred[6,6] + A_Mat[5,7]*x_pred[6,7]) + (B_Mat[5,0]*u_pred[6,0] + B_Mat[5,1]*u_pred[6,1] + B_Mat[5,2]*u_pred[6,2] + B_Mat[5,3]*u_pred[6,3] + B_Mat[5,4]*u_pred[6,4] + B_Mat[5,5]*u_pred[6,5] + B_Mat[5,6]*u_pred[6,6] + B_Mat[5,7]*u_pred[6,7]) + w_dist[5];
x_pred[7,6] := (A_Mat[6,0]*x_pred[6,0] + A_Mat[6,1]*x_pred[6,1] + A_Mat[6,2]*x_pred[6,2] + A_Mat[6,3]*x_pred[6,3] + A_Mat[6,4]*x_pred[6,4] + A_Mat[6,5]*x_pred[6,5] + A_Mat[6,6]*x_pred[6,6] + A_Mat[6,7]*x_pred[6,7]) + (B_Mat[6,0]*u_pred[6,0] + B_Mat[6,1]*u_pred[6,1] + B_Mat[6,2]*u_pred[6,2] + B_Mat[6,3]*u_pred[6,3] + B_Mat[6,4]*u_pred[6,4] + B_Mat[6,5]*u_pred[6,5] + B_Mat[6,6]*u_pred[6,6] + B_Mat[6,7]*u_pred[6,7]) + w_dist[6];
x_pred[7,7] := (A_Mat[7,0]*x_pred[6,0] + A_Mat[7,1]*x_pred[6,1] + A_Mat[7,2]*x_pred[6,2] + A_Mat[7,3]*x_pred[6,3] + A_Mat[7,4]*x_pred[6,4] + A_Mat[7,5]*x_pred[6,5] + A_Mat[7,6]*x_pred[6,6] + A_Mat[7,7]*x_pred[6,7]) + (B_Mat[7,0]*u_pred[6,0] + B_Mat[7,1]*u_pred[6,1] + B_Mat[7,2]*u_pred[6,2] + B_Mat[7,3]*u_pred[6,3] + B_Mat[7,4]*u_pred[6,4] + B_Mat[7,5]*u_pred[6,5] + B_Mat[7,6]*u_pred[6,6] + B_Mat[7,7]*u_pred[6,7]) + w_dist[7];
rMPC_StageCost := rMPC_StageCost + Q_Mat[0,0]*(x_pred[6,0]-x_ref[0])*(x_pred[6,0]-x_ref[0]) + R_Mat[0,0]*(u_pred[6,0]-u_ref[0])*(u_pred[6,0]-u_ref[0]);
rMPC_StageCost := rMPC_StageCost + Q_Mat[1,1]*(x_pred[6,1]-x_ref[1])*(x_pred[6,1]-x_ref[1]) + R_Mat[1,1]*(u_pred[6,1]-u_ref[1])*(u_pred[6,1]-u_ref[1]);
rMPC_StageCost := rMPC_StageCost + Q_Mat[2,2]*(x_pred[6,2]-x_ref[2])*(x_pred[6,2]-x_ref[2]) + R_Mat[2,2]*(u_pred[6,2]-u_ref[2])*(u_pred[6,2]-u_ref[2]);
rMPC_StageCost := rMPC_StageCost + Q_Mat[3,3]*(x_pred[6,3]-x_ref[3])*(x_pred[6,3]-x_ref[3]) + R_Mat[3,3]*(u_pred[6,3]-u_ref[3])*(u_pred[6,3]-u_ref[3]);
rMPC_StageCost := rMPC_StageCost + Q_Mat[4,4]*(x_pred[6,4]-x_ref[4])*(x_pred[6,4]-x_ref[4]) + R_Mat[4,4]*(u_pred[6,4]-u_ref[4])*(u_pred[6,4]-u_ref[4]);
rMPC_StageCost := rMPC_StageCost + Q_Mat[5,5]*(x_pred[6,5]-x_ref[5])*(x_pred[6,5]-x_ref[5]) + R_Mat[5,5]*(u_pred[6,5]-u_ref[5])*(u_pred[6,5]-u_ref[5]);
rMPC_StageCost := rMPC_StageCost + Q_Mat[6,6]*(x_pred[6,6]-x_ref[6])*(x_pred[6,6]-x_ref[6]) + R_Mat[6,6]*(u_pred[6,6]-u_ref[6])*(u_pred[6,6]-u_ref[6]);
rMPC_StageCost := rMPC_StageCost + Q_Mat[7,7]*(x_pred[6,7]-x_ref[7])*(x_pred[6,7]-x_ref[7]) + R_Mat[7,7]*(u_pred[6,7]-u_ref[7])*(u_pred[6,7]-u_ref[7]);
rMPC_StageCost := rMPC_StageCost + 2.0*Q_Mat[3,4]*(x_pred[6,3]-x_ref[3])*(x_pred[6,4]-x_ref[4]);

(* Horizon Step k = 7 -> 8 Explicit State Rollout *)
x_pred[8,0] := (A_Mat[0,0]*x_pred[7,0] + A_Mat[0,1]*x_pred[7,1] + A_Mat[0,2]*x_pred[7,2] + A_Mat[0,3]*x_pred[7,3] + A_Mat[0,4]*x_pred[7,4] + A_Mat[0,5]*x_pred[7,5] + A_Mat[0,6]*x_pred[7,6] + A_Mat[0,7]*x_pred[7,7]) + (B_Mat[0,0]*u_pred[7,0] + B_Mat[0,1]*u_pred[7,1] + B_Mat[0,2]*u_pred[7,2] + B_Mat[0,3]*u_pred[7,3] + B_Mat[0,4]*u_pred[7,4] + B_Mat[0,5]*u_pred[7,5] + B_Mat[0,6]*u_pred[7,6] + B_Mat[0,7]*u_pred[7,7]) + w_dist[0];
x_pred[8,1] := (A_Mat[1,0]*x_pred[7,0] + A_Mat[1,1]*x_pred[7,1] + A_Mat[1,2]*x_pred[7,2] + A_Mat[1,3]*x_pred[7,3] + A_Mat[1,4]*x_pred[7,4] + A_Mat[1,5]*x_pred[7,5] + A_Mat[1,6]*x_pred[7,6] + A_Mat[1,7]*x_pred[7,7]) + (B_Mat[1,0]*u_pred[7,0] + B_Mat[1,1]*u_pred[7,1] + B_Mat[1,2]*u_pred[7,2] + B_Mat[1,3]*u_pred[7,3] + B_Mat[1,4]*u_pred[7,4] + B_Mat[1,5]*u_pred[7,5] + B_Mat[1,6]*u_pred[7,6] + B_Mat[1,7]*u_pred[7,7]) + w_dist[1];
x_pred[8,2] := (A_Mat[2,0]*x_pred[7,0] + A_Mat[2,1]*x_pred[7,1] + A_Mat[2,2]*x_pred[7,2] + A_Mat[2,3]*x_pred[7,3] + A_Mat[2,4]*x_pred[7,4] + A_Mat[2,5]*x_pred[7,5] + A_Mat[2,6]*x_pred[7,6] + A_Mat[2,7]*x_pred[7,7]) + (B_Mat[2,0]*u_pred[7,0] + B_Mat[2,1]*u_pred[7,1] + B_Mat[2,2]*u_pred[7,2] + B_Mat[2,3]*u_pred[7,3] + B_Mat[2,4]*u_pred[7,4] + B_Mat[2,5]*u_pred[7,5] + B_Mat[2,6]*u_pred[7,6] + B_Mat[2,7]*u_pred[7,7]) + w_dist[2];
x_pred[8,3] := (A_Mat[3,0]*x_pred[7,0] + A_Mat[3,1]*x_pred[7,1] + A_Mat[3,2]*x_pred[7,2] + A_Mat[3,3]*x_pred[7,3] + A_Mat[3,4]*x_pred[7,4] + A_Mat[3,5]*x_pred[7,5] + A_Mat[3,6]*x_pred[7,6] + A_Mat[3,7]*x_pred[7,7]) + (B_Mat[3,0]*u_pred[7,0] + B_Mat[3,1]*u_pred[7,1] + B_Mat[3,2]*u_pred[7,2] + B_Mat[3,3]*u_pred[7,3] + B_Mat[3,4]*u_pred[7,4] + B_Mat[3,5]*u_pred[7,5] + B_Mat[3,6]*u_pred[7,6] + B_Mat[3,7]*u_pred[7,7]) + w_dist[3];
x_pred[8,4] := (A_Mat[4,0]*x_pred[7,0] + A_Mat[4,1]*x_pred[7,1] + A_Mat[4,2]*x_pred[7,2] + A_Mat[4,3]*x_pred[7,3] + A_Mat[4,4]*x_pred[7,4] + A_Mat[4,5]*x_pred[7,5] + A_Mat[4,6]*x_pred[7,6] + A_Mat[4,7]*x_pred[7,7]) + (B_Mat[4,0]*u_pred[7,0] + B_Mat[4,1]*u_pred[7,1] + B_Mat[4,2]*u_pred[7,2] + B_Mat[4,3]*u_pred[7,3] + B_Mat[4,4]*u_pred[7,4] + B_Mat[4,5]*u_pred[7,5] + B_Mat[4,6]*u_pred[7,6] + B_Mat[4,7]*u_pred[7,7]) + w_dist[4];
x_pred[8,5] := (A_Mat[5,0]*x_pred[7,0] + A_Mat[5,1]*x_pred[7,1] + A_Mat[5,2]*x_pred[7,2] + A_Mat[5,3]*x_pred[7,3] + A_Mat[5,4]*x_pred[7,4] + A_Mat[5,5]*x_pred[7,5] + A_Mat[5,6]*x_pred[7,6] + A_Mat[5,7]*x_pred[7,7]) + (B_Mat[5,0]*u_pred[7,0] + B_Mat[5,1]*u_pred[7,1] + B_Mat[5,2]*u_pred[7,2] + B_Mat[5,3]*u_pred[7,3] + B_Mat[5,4]*u_pred[7,4] + B_Mat[5,5]*u_pred[7,5] + B_Mat[5,6]*u_pred[7,6] + B_Mat[5,7]*u_pred[7,7]) + w_dist[5];
x_pred[8,6] := (A_Mat[6,0]*x_pred[7,0] + A_Mat[6,1]*x_pred[7,1] + A_Mat[6,2]*x_pred[7,2] + A_Mat[6,3]*x_pred[7,3] + A_Mat[6,4]*x_pred[7,4] + A_Mat[6,5]*x_pred[7,5] + A_Mat[6,6]*x_pred[7,6] + A_Mat[6,7]*x_pred[7,7]) + (B_Mat[6,0]*u_pred[7,0] + B_Mat[6,1]*u_pred[7,1] + B_Mat[6,2]*u_pred[7,2] + B_Mat[6,3]*u_pred[7,3] + B_Mat[6,4]*u_pred[7,4] + B_Mat[6,5]*u_pred[7,5] + B_Mat[6,6]*u_pred[7,6] + B_Mat[6,7]*u_pred[7,7]) + w_dist[6];
x_pred[8,7] := (A_Mat[7,0]*x_pred[7,0] + A_Mat[7,1]*x_pred[7,1] + A_Mat[7,2]*x_pred[7,2] + A_Mat[7,3]*x_pred[7,3] + A_Mat[7,4]*x_pred[7,4] + A_Mat[7,5]*x_pred[7,5] + A_Mat[7,6]*x_pred[7,6] + A_Mat[7,7]*x_pred[7,7]) + (B_Mat[7,0]*u_pred[7,0] + B_Mat[7,1]*u_pred[7,1] + B_Mat[7,2]*u_pred[7,2] + B_Mat[7,3]*u_pred[7,3] + B_Mat[7,4]*u_pred[7,4] + B_Mat[7,5]*u_pred[7,5] + B_Mat[7,6]*u_pred[7,6] + B_Mat[7,7]*u_pred[7,7]) + w_dist[7];
rMPC_StageCost := rMPC_StageCost + Q_Mat[0,0]*(x_pred[7,0]-x_ref[0])*(x_pred[7,0]-x_ref[0]) + R_Mat[0,0]*(u_pred[7,0]-u_ref[0])*(u_pred[7,0]-u_ref[0]);
rMPC_StageCost := rMPC_StageCost + Q_Mat[1,1]*(x_pred[7,1]-x_ref[1])*(x_pred[7,1]-x_ref[1]) + R_Mat[1,1]*(u_pred[7,1]-u_ref[1])*(u_pred[7,1]-u_ref[1]);
rMPC_StageCost := rMPC_StageCost + Q_Mat[2,2]*(x_pred[7,2]-x_ref[2])*(x_pred[7,2]-x_ref[2]) + R_Mat[2,2]*(u_pred[7,2]-u_ref[2])*(u_pred[7,2]-u_ref[2]);
rMPC_StageCost := rMPC_StageCost + Q_Mat[3,3]*(x_pred[7,3]-x_ref[3])*(x_pred[7,3]-x_ref[3]) + R_Mat[3,3]*(u_pred[7,3]-u_ref[3])*(u_pred[7,3]-u_ref[3]);
rMPC_StageCost := rMPC_StageCost + Q_Mat[4,4]*(x_pred[7,4]-x_ref[4])*(x_pred[7,4]-x_ref[4]) + R_Mat[4,4]*(u_pred[7,4]-u_ref[4])*(u_pred[7,4]-u_ref[4]);
rMPC_StageCost := rMPC_StageCost + Q_Mat[5,5]*(x_pred[7,5]-x_ref[5])*(x_pred[7,5]-x_ref[5]) + R_Mat[5,5]*(u_pred[7,5]-u_ref[5])*(u_pred[7,5]-u_ref[5]);
rMPC_StageCost := rMPC_StageCost + Q_Mat[6,6]*(x_pred[7,6]-x_ref[6])*(x_pred[7,6]-x_ref[6]) + R_Mat[6,6]*(u_pred[7,6]-u_ref[6])*(u_pred[7,6]-u_ref[6]);
rMPC_StageCost := rMPC_StageCost + Q_Mat[7,7]*(x_pred[7,7]-x_ref[7])*(x_pred[7,7]-x_ref[7]) + R_Mat[7,7]*(u_pred[7,7]-u_ref[7])*(u_pred[7,7]-u_ref[7]);
rMPC_StageCost := rMPC_StageCost + 2.0*Q_Mat[3,4]*(x_pred[7,3]-x_ref[3])*(x_pred[7,4]-x_ref[4]);

(* Terminal Cost at Horizon End k = N = 8: (x_pred[8]-xref)^T P (x_pred[8]-xref) *)
rMPC_TerminalCost := 0.0;
rMPC_TerminalCost := rMPC_TerminalCost + P_Mat[0,0]*(x_pred[8,0]-x_ref[0])*(x_pred[8,0]-x_ref[0]);
rMPC_TerminalCost := rMPC_TerminalCost + P_Mat[1,1]*(x_pred[8,1]-x_ref[1])*(x_pred[8,1]-x_ref[1]);
rMPC_TerminalCost := rMPC_TerminalCost + P_Mat[2,2]*(x_pred[8,2]-x_ref[2])*(x_pred[8,2]-x_ref[2]);
rMPC_TerminalCost := rMPC_TerminalCost + P_Mat[3,3]*(x_pred[8,3]-x_ref[3])*(x_pred[8,3]-x_ref[3]);
rMPC_TerminalCost := rMPC_TerminalCost + P_Mat[4,4]*(x_pred[8,4]-x_ref[4])*(x_pred[8,4]-x_ref[4]);
rMPC_TerminalCost := rMPC_TerminalCost + P_Mat[5,5]*(x_pred[8,5]-x_ref[5])*(x_pred[8,5]-x_ref[5]);
rMPC_TerminalCost := rMPC_TerminalCost + P_Mat[6,6]*(x_pred[8,6]-x_ref[6])*(x_pred[8,6]-x_ref[6]);
rMPC_TerminalCost := rMPC_TerminalCost + P_Mat[7,7]*(x_pred[8,7]-x_ref[7])*(x_pred[8,7]-x_ref[7]);
rMPC_TerminalCost := rMPC_TerminalCost + 2.0*P_Mat[3,4]*(x_pred[8,3]-x_ref[3])*(x_pred[8,4]-x_ref[4]);
rMPC_TotalCost_J := rMPC_StageCost + rMPC_TerminalCost;

(* --- Phase 3C: Explicit Unrolled Backward Adjoint Costate Sweep (k = 8 down to 0) --- *)
(* Terminal Costate Boundary Condition lambda_costate[8, 0..7] = 2 * P * (x[8] - x_ref) *)
lambda_costate[8,0] := 2.0*(P_Mat[0,0]*(x_pred[8,0]-x_ref[0]) + P_Mat[0,1]*(x_pred[8,1]-x_ref[1]) + P_Mat[0,2]*(x_pred[8,2]-x_ref[2]) + P_Mat[0,3]*(x_pred[8,3]-x_ref[3]) + P_Mat[0,4]*(x_pred[8,4]-x_ref[4]) + P_Mat[0,5]*(x_pred[8,5]-x_ref[5]) + P_Mat[0,6]*(x_pred[8,6]-x_ref[6]) + P_Mat[0,7]*(x_pred[8,7]-x_ref[7]));
lambda_costate[8,1] := 2.0*(P_Mat[1,0]*(x_pred[8,0]-x_ref[0]) + P_Mat[1,1]*(x_pred[8,1]-x_ref[1]) + P_Mat[1,2]*(x_pred[8,2]-x_ref[2]) + P_Mat[1,3]*(x_pred[8,3]-x_ref[3]) + P_Mat[1,4]*(x_pred[8,4]-x_ref[4]) + P_Mat[1,5]*(x_pred[8,5]-x_ref[5]) + P_Mat[1,6]*(x_pred[8,6]-x_ref[6]) + P_Mat[1,7]*(x_pred[8,7]-x_ref[7]));
lambda_costate[8,2] := 2.0*(P_Mat[2,0]*(x_pred[8,0]-x_ref[0]) + P_Mat[2,1]*(x_pred[8,1]-x_ref[1]) + P_Mat[2,2]*(x_pred[8,2]-x_ref[2]) + P_Mat[2,3]*(x_pred[8,3]-x_ref[3]) + P_Mat[2,4]*(x_pred[8,4]-x_ref[4]) + P_Mat[2,5]*(x_pred[8,5]-x_ref[5]) + P_Mat[2,6]*(x_pred[8,6]-x_ref[6]) + P_Mat[2,7]*(x_pred[8,7]-x_ref[7]));
lambda_costate[8,3] := 2.0*(P_Mat[3,0]*(x_pred[8,0]-x_ref[0]) + P_Mat[3,1]*(x_pred[8,1]-x_ref[1]) + P_Mat[3,2]*(x_pred[8,2]-x_ref[2]) + P_Mat[3,3]*(x_pred[8,3]-x_ref[3]) + P_Mat[3,4]*(x_pred[8,4]-x_ref[4]) + P_Mat[3,5]*(x_pred[8,5]-x_ref[5]) + P_Mat[3,6]*(x_pred[8,6]-x_ref[6]) + P_Mat[3,7]*(x_pred[8,7]-x_ref[7]));
lambda_costate[8,4] := 2.0*(P_Mat[4,0]*(x_pred[8,0]-x_ref[0]) + P_Mat[4,1]*(x_pred[8,1]-x_ref[1]) + P_Mat[4,2]*(x_pred[8,2]-x_ref[2]) + P_Mat[4,3]*(x_pred[8,3]-x_ref[3]) + P_Mat[4,4]*(x_pred[8,4]-x_ref[4]) + P_Mat[4,5]*(x_pred[8,5]-x_ref[5]) + P_Mat[4,6]*(x_pred[8,6]-x_ref[6]) + P_Mat[4,7]*(x_pred[8,7]-x_ref[7]));
lambda_costate[8,5] := 2.0*(P_Mat[5,0]*(x_pred[8,0]-x_ref[0]) + P_Mat[5,1]*(x_pred[8,1]-x_ref[1]) + P_Mat[5,2]*(x_pred[8,2]-x_ref[2]) + P_Mat[5,3]*(x_pred[8,3]-x_ref[3]) + P_Mat[5,4]*(x_pred[8,4]-x_ref[4]) + P_Mat[5,5]*(x_pred[8,5]-x_ref[5]) + P_Mat[5,6]*(x_pred[8,6]-x_ref[6]) + P_Mat[5,7]*(x_pred[8,7]-x_ref[7]));
lambda_costate[8,6] := 2.0*(P_Mat[6,0]*(x_pred[8,0]-x_ref[0]) + P_Mat[6,1]*(x_pred[8,1]-x_ref[1]) + P_Mat[6,2]*(x_pred[8,2]-x_ref[2]) + P_Mat[6,3]*(x_pred[8,3]-x_ref[3]) + P_Mat[6,4]*(x_pred[8,4]-x_ref[4]) + P_Mat[6,5]*(x_pred[8,5]-x_ref[5]) + P_Mat[6,6]*(x_pred[8,6]-x_ref[6]) + P_Mat[6,7]*(x_pred[8,7]-x_ref[7]));
lambda_costate[8,7] := 2.0*(P_Mat[7,0]*(x_pred[8,0]-x_ref[0]) + P_Mat[7,1]*(x_pred[8,1]-x_ref[1]) + P_Mat[7,2]*(x_pred[8,2]-x_ref[2]) + P_Mat[7,3]*(x_pred[8,3]-x_ref[3]) + P_Mat[7,4]*(x_pred[8,4]-x_ref[4]) + P_Mat[7,5]*(x_pred[8,5]-x_ref[5]) + P_Mat[7,6]*(x_pred[8,6]-x_ref[6]) + P_Mat[7,7]*(x_pred[8,7]-x_ref[7]));

(* Backward Costate & Control Gradient at Horizon Step k = 7 *)
grad_u[7,0] := 2.0*(R_Mat[0,0]*(u_pred[7,0]-u_ref[0]) + R_Mat[0,1]*(u_pred[7,1]-u_ref[1]) + R_Mat[0,2]*(u_pred[7,2]-u_ref[2]) + R_Mat[0,3]*(u_pred[7,3]-u_ref[3]) + R_Mat[0,4]*(u_pred[7,4]-u_ref[4]) + R_Mat[0,5]*(u_pred[7,5]-u_ref[5]) + R_Mat[0,6]*(u_pred[7,6]-u_ref[6]) + R_Mat[0,7]*(u_pred[7,7]-u_ref[7])) + (B_Mat[0,0]*lambda_costate[8,0] + B_Mat[1,0]*lambda_costate[8,1] + B_Mat[2,0]*lambda_costate[8,2] + B_Mat[3,0]*lambda_costate[8,3] + B_Mat[4,0]*lambda_costate[8,4] + B_Mat[5,0]*lambda_costate[8,5] + B_Mat[6,0]*lambda_costate[8,6] + B_Mat[7,0]*lambda_costate[8,7]);
grad_u[7,1] := 2.0*(R_Mat[1,0]*(u_pred[7,0]-u_ref[0]) + R_Mat[1,1]*(u_pred[7,1]-u_ref[1]) + R_Mat[1,2]*(u_pred[7,2]-u_ref[2]) + R_Mat[1,3]*(u_pred[7,3]-u_ref[3]) + R_Mat[1,4]*(u_pred[7,4]-u_ref[4]) + R_Mat[1,5]*(u_pred[7,5]-u_ref[5]) + R_Mat[1,6]*(u_pred[7,6]-u_ref[6]) + R_Mat[1,7]*(u_pred[7,7]-u_ref[7])) + (B_Mat[0,1]*lambda_costate[8,0] + B_Mat[1,1]*lambda_costate[8,1] + B_Mat[2,1]*lambda_costate[8,2] + B_Mat[3,1]*lambda_costate[8,3] + B_Mat[4,1]*lambda_costate[8,4] + B_Mat[5,1]*lambda_costate[8,5] + B_Mat[6,1]*lambda_costate[8,6] + B_Mat[7,1]*lambda_costate[8,7]);
grad_u[7,2] := 2.0*(R_Mat[2,0]*(u_pred[7,0]-u_ref[0]) + R_Mat[2,1]*(u_pred[7,1]-u_ref[1]) + R_Mat[2,2]*(u_pred[7,2]-u_ref[2]) + R_Mat[2,3]*(u_pred[7,3]-u_ref[3]) + R_Mat[2,4]*(u_pred[7,4]-u_ref[4]) + R_Mat[2,5]*(u_pred[7,5]-u_ref[5]) + R_Mat[2,6]*(u_pred[7,6]-u_ref[6]) + R_Mat[2,7]*(u_pred[7,7]-u_ref[7])) + (B_Mat[0,2]*lambda_costate[8,0] + B_Mat[1,2]*lambda_costate[8,1] + B_Mat[2,2]*lambda_costate[8,2] + B_Mat[3,2]*lambda_costate[8,3] + B_Mat[4,2]*lambda_costate[8,4] + B_Mat[5,2]*lambda_costate[8,5] + B_Mat[6,2]*lambda_costate[8,6] + B_Mat[7,2]*lambda_costate[8,7]);
grad_u[7,3] := 2.0*(R_Mat[3,0]*(u_pred[7,0]-u_ref[0]) + R_Mat[3,1]*(u_pred[7,1]-u_ref[1]) + R_Mat[3,2]*(u_pred[7,2]-u_ref[2]) + R_Mat[3,3]*(u_pred[7,3]-u_ref[3]) + R_Mat[3,4]*(u_pred[7,4]-u_ref[4]) + R_Mat[3,5]*(u_pred[7,5]-u_ref[5]) + R_Mat[3,6]*(u_pred[7,6]-u_ref[6]) + R_Mat[3,7]*(u_pred[7,7]-u_ref[7])) + (B_Mat[0,3]*lambda_costate[8,0] + B_Mat[1,3]*lambda_costate[8,1] + B_Mat[2,3]*lambda_costate[8,2] + B_Mat[3,3]*lambda_costate[8,3] + B_Mat[4,3]*lambda_costate[8,4] + B_Mat[5,3]*lambda_costate[8,5] + B_Mat[6,3]*lambda_costate[8,6] + B_Mat[7,3]*lambda_costate[8,7]);
grad_u[7,4] := 2.0*(R_Mat[4,0]*(u_pred[7,0]-u_ref[0]) + R_Mat[4,1]*(u_pred[7,1]-u_ref[1]) + R_Mat[4,2]*(u_pred[7,2]-u_ref[2]) + R_Mat[4,3]*(u_pred[7,3]-u_ref[3]) + R_Mat[4,4]*(u_pred[7,4]-u_ref[4]) + R_Mat[4,5]*(u_pred[7,5]-u_ref[5]) + R_Mat[4,6]*(u_pred[7,6]-u_ref[6]) + R_Mat[4,7]*(u_pred[7,7]-u_ref[7])) + (B_Mat[0,4]*lambda_costate[8,0] + B_Mat[1,4]*lambda_costate[8,1] + B_Mat[2,4]*lambda_costate[8,2] + B_Mat[3,4]*lambda_costate[8,3] + B_Mat[4,4]*lambda_costate[8,4] + B_Mat[5,4]*lambda_costate[8,5] + B_Mat[6,4]*lambda_costate[8,6] + B_Mat[7,4]*lambda_costate[8,7]);
grad_u[7,5] := 2.0*(R_Mat[5,0]*(u_pred[7,0]-u_ref[0]) + R_Mat[5,1]*(u_pred[7,1]-u_ref[1]) + R_Mat[5,2]*(u_pred[7,2]-u_ref[2]) + R_Mat[5,3]*(u_pred[7,3]-u_ref[3]) + R_Mat[5,4]*(u_pred[7,4]-u_ref[4]) + R_Mat[5,5]*(u_pred[7,5]-u_ref[5]) + R_Mat[5,6]*(u_pred[7,6]-u_ref[6]) + R_Mat[5,7]*(u_pred[7,7]-u_ref[7])) + (B_Mat[0,5]*lambda_costate[8,0] + B_Mat[1,5]*lambda_costate[8,1] + B_Mat[2,5]*lambda_costate[8,2] + B_Mat[3,5]*lambda_costate[8,3] + B_Mat[4,5]*lambda_costate[8,4] + B_Mat[5,5]*lambda_costate[8,5] + B_Mat[6,5]*lambda_costate[8,6] + B_Mat[7,5]*lambda_costate[8,7]);
grad_u[7,6] := 2.0*(R_Mat[6,0]*(u_pred[7,0]-u_ref[0]) + R_Mat[6,1]*(u_pred[7,1]-u_ref[1]) + R_Mat[6,2]*(u_pred[7,2]-u_ref[2]) + R_Mat[6,3]*(u_pred[7,3]-u_ref[3]) + R_Mat[6,4]*(u_pred[7,4]-u_ref[4]) + R_Mat[6,5]*(u_pred[7,5]-u_ref[5]) + R_Mat[6,6]*(u_pred[7,6]-u_ref[6]) + R_Mat[6,7]*(u_pred[7,7]-u_ref[7])) + (B_Mat[0,6]*lambda_costate[8,0] + B_Mat[1,6]*lambda_costate[8,1] + B_Mat[2,6]*lambda_costate[8,2] + B_Mat[3,6]*lambda_costate[8,3] + B_Mat[4,6]*lambda_costate[8,4] + B_Mat[5,6]*lambda_costate[8,5] + B_Mat[6,6]*lambda_costate[8,6] + B_Mat[7,6]*lambda_costate[8,7]);
grad_u[7,7] := 2.0*(R_Mat[7,0]*(u_pred[7,0]-u_ref[0]) + R_Mat[7,1]*(u_pred[7,1]-u_ref[1]) + R_Mat[7,2]*(u_pred[7,2]-u_ref[2]) + R_Mat[7,3]*(u_pred[7,3]-u_ref[3]) + R_Mat[7,4]*(u_pred[7,4]-u_ref[4]) + R_Mat[7,5]*(u_pred[7,5]-u_ref[5]) + R_Mat[7,6]*(u_pred[7,6]-u_ref[6]) + R_Mat[7,7]*(u_pred[7,7]-u_ref[7])) + (B_Mat[0,7]*lambda_costate[8,0] + B_Mat[1,7]*lambda_costate[8,1] + B_Mat[2,7]*lambda_costate[8,2] + B_Mat[3,7]*lambda_costate[8,3] + B_Mat[4,7]*lambda_costate[8,4] + B_Mat[5,7]*lambda_costate[8,5] + B_Mat[6,7]*lambda_costate[8,6] + B_Mat[7,7]*lambda_costate[8,7]);
lambda_costate[7,0] := 2.0*(Q_Mat[0,0]*(x_pred[7,0]-x_ref[0]) + Q_Mat[0,1]*(x_pred[7,1]-x_ref[1]) + Q_Mat[0,2]*(x_pred[7,2]-x_ref[2]) + Q_Mat[0,3]*(x_pred[7,3]-x_ref[3]) + Q_Mat[0,4]*(x_pred[7,4]-x_ref[4]) + Q_Mat[0,5]*(x_pred[7,5]-x_ref[5]) + Q_Mat[0,6]*(x_pred[7,6]-x_ref[6]) + Q_Mat[0,7]*(x_pred[7,7]-x_ref[7])) + (A_Mat[0,0]*lambda_costate[8,0] + A_Mat[1,0]*lambda_costate[8,1] + A_Mat[2,0]*lambda_costate[8,2] + A_Mat[3,0]*lambda_costate[8,3] + A_Mat[4,0]*lambda_costate[8,4] + A_Mat[5,0]*lambda_costate[8,5] + A_Mat[6,0]*lambda_costate[8,6] + A_Mat[7,0]*lambda_costate[8,7]);
lambda_costate[7,1] := 2.0*(Q_Mat[1,0]*(x_pred[7,0]-x_ref[0]) + Q_Mat[1,1]*(x_pred[7,1]-x_ref[1]) + Q_Mat[1,2]*(x_pred[7,2]-x_ref[2]) + Q_Mat[1,3]*(x_pred[7,3]-x_ref[3]) + Q_Mat[1,4]*(x_pred[7,4]-x_ref[4]) + Q_Mat[1,5]*(x_pred[7,5]-x_ref[5]) + Q_Mat[1,6]*(x_pred[7,6]-x_ref[6]) + Q_Mat[1,7]*(x_pred[7,7]-x_ref[7])) + (A_Mat[0,1]*lambda_costate[8,0] + A_Mat[1,1]*lambda_costate[8,1] + A_Mat[2,1]*lambda_costate[8,2] + A_Mat[3,1]*lambda_costate[8,3] + A_Mat[4,1]*lambda_costate[8,4] + A_Mat[5,1]*lambda_costate[8,5] + A_Mat[6,1]*lambda_costate[8,6] + A_Mat[7,1]*lambda_costate[8,7]);
lambda_costate[7,2] := 2.0*(Q_Mat[2,0]*(x_pred[7,0]-x_ref[0]) + Q_Mat[2,1]*(x_pred[7,1]-x_ref[1]) + Q_Mat[2,2]*(x_pred[7,2]-x_ref[2]) + Q_Mat[2,3]*(x_pred[7,3]-x_ref[3]) + Q_Mat[2,4]*(x_pred[7,4]-x_ref[4]) + Q_Mat[2,5]*(x_pred[7,5]-x_ref[5]) + Q_Mat[2,6]*(x_pred[7,6]-x_ref[6]) + Q_Mat[2,7]*(x_pred[7,7]-x_ref[7])) + (A_Mat[0,2]*lambda_costate[8,0] + A_Mat[1,2]*lambda_costate[8,1] + A_Mat[2,2]*lambda_costate[8,2] + A_Mat[3,2]*lambda_costate[8,3] + A_Mat[4,2]*lambda_costate[8,4] + A_Mat[5,2]*lambda_costate[8,5] + A_Mat[6,2]*lambda_costate[8,6] + A_Mat[7,2]*lambda_costate[8,7]);
lambda_costate[7,3] := 2.0*(Q_Mat[3,0]*(x_pred[7,0]-x_ref[0]) + Q_Mat[3,1]*(x_pred[7,1]-x_ref[1]) + Q_Mat[3,2]*(x_pred[7,2]-x_ref[2]) + Q_Mat[3,3]*(x_pred[7,3]-x_ref[3]) + Q_Mat[3,4]*(x_pred[7,4]-x_ref[4]) + Q_Mat[3,5]*(x_pred[7,5]-x_ref[5]) + Q_Mat[3,6]*(x_pred[7,6]-x_ref[6]) + Q_Mat[3,7]*(x_pred[7,7]-x_ref[7])) + (A_Mat[0,3]*lambda_costate[8,0] + A_Mat[1,3]*lambda_costate[8,1] + A_Mat[2,3]*lambda_costate[8,2] + A_Mat[3,3]*lambda_costate[8,3] + A_Mat[4,3]*lambda_costate[8,4] + A_Mat[5,3]*lambda_costate[8,5] + A_Mat[6,3]*lambda_costate[8,6] + A_Mat[7,3]*lambda_costate[8,7]);
lambda_costate[7,4] := 2.0*(Q_Mat[4,0]*(x_pred[7,0]-x_ref[0]) + Q_Mat[4,1]*(x_pred[7,1]-x_ref[1]) + Q_Mat[4,2]*(x_pred[7,2]-x_ref[2]) + Q_Mat[4,3]*(x_pred[7,3]-x_ref[3]) + Q_Mat[4,4]*(x_pred[7,4]-x_ref[4]) + Q_Mat[4,5]*(x_pred[7,5]-x_ref[5]) + Q_Mat[4,6]*(x_pred[7,6]-x_ref[6]) + Q_Mat[4,7]*(x_pred[7,7]-x_ref[7])) + (A_Mat[0,4]*lambda_costate[8,0] + A_Mat[1,4]*lambda_costate[8,1] + A_Mat[2,4]*lambda_costate[8,2] + A_Mat[3,4]*lambda_costate[8,3] + A_Mat[4,4]*lambda_costate[8,4] + A_Mat[5,4]*lambda_costate[8,5] + A_Mat[6,4]*lambda_costate[8,6] + A_Mat[7,4]*lambda_costate[8,7]);
lambda_costate[7,5] := 2.0*(Q_Mat[5,0]*(x_pred[7,0]-x_ref[0]) + Q_Mat[5,1]*(x_pred[7,1]-x_ref[1]) + Q_Mat[5,2]*(x_pred[7,2]-x_ref[2]) + Q_Mat[5,3]*(x_pred[7,3]-x_ref[3]) + Q_Mat[5,4]*(x_pred[7,4]-x_ref[4]) + Q_Mat[5,5]*(x_pred[7,5]-x_ref[5]) + Q_Mat[5,6]*(x_pred[7,6]-x_ref[6]) + Q_Mat[5,7]*(x_pred[7,7]-x_ref[7])) + (A_Mat[0,5]*lambda_costate[8,0] + A_Mat[1,5]*lambda_costate[8,1] + A_Mat[2,5]*lambda_costate[8,2] + A_Mat[3,5]*lambda_costate[8,3] + A_Mat[4,5]*lambda_costate[8,4] + A_Mat[5,5]*lambda_costate[8,5] + A_Mat[6,5]*lambda_costate[8,6] + A_Mat[7,5]*lambda_costate[8,7]);
lambda_costate[7,6] := 2.0*(Q_Mat[6,0]*(x_pred[7,0]-x_ref[0]) + Q_Mat[6,1]*(x_pred[7,1]-x_ref[1]) + Q_Mat[6,2]*(x_pred[7,2]-x_ref[2]) + Q_Mat[6,3]*(x_pred[7,3]-x_ref[3]) + Q_Mat[6,4]*(x_pred[7,4]-x_ref[4]) + Q_Mat[6,5]*(x_pred[7,5]-x_ref[5]) + Q_Mat[6,6]*(x_pred[7,6]-x_ref[6]) + Q_Mat[6,7]*(x_pred[7,7]-x_ref[7])) + (A_Mat[0,6]*lambda_costate[8,0] + A_Mat[1,6]*lambda_costate[8,1] + A_Mat[2,6]*lambda_costate[8,2] + A_Mat[3,6]*lambda_costate[8,3] + A_Mat[4,6]*lambda_costate[8,4] + A_Mat[5,6]*lambda_costate[8,5] + A_Mat[6,6]*lambda_costate[8,6] + A_Mat[7,6]*lambda_costate[8,7]);
lambda_costate[7,7] := 2.0*(Q_Mat[7,0]*(x_pred[7,0]-x_ref[0]) + Q_Mat[7,1]*(x_pred[7,1]-x_ref[1]) + Q_Mat[7,2]*(x_pred[7,2]-x_ref[2]) + Q_Mat[7,3]*(x_pred[7,3]-x_ref[3]) + Q_Mat[7,4]*(x_pred[7,4]-x_ref[4]) + Q_Mat[7,5]*(x_pred[7,5]-x_ref[5]) + Q_Mat[7,6]*(x_pred[7,6]-x_ref[6]) + Q_Mat[7,7]*(x_pred[7,7]-x_ref[7])) + (A_Mat[0,7]*lambda_costate[8,0] + A_Mat[1,7]*lambda_costate[8,1] + A_Mat[2,7]*lambda_costate[8,2] + A_Mat[3,7]*lambda_costate[8,3] + A_Mat[4,7]*lambda_costate[8,4] + A_Mat[5,7]*lambda_costate[8,5] + A_Mat[6,7]*lambda_costate[8,6] + A_Mat[7,7]*lambda_costate[8,7]);

(* Backward Costate & Control Gradient at Horizon Step k = 6 *)
grad_u[6,0] := 2.0*(R_Mat[0,0]*(u_pred[6,0]-u_ref[0]) + R_Mat[0,1]*(u_pred[6,1]-u_ref[1]) + R_Mat[0,2]*(u_pred[6,2]-u_ref[2]) + R_Mat[0,3]*(u_pred[6,3]-u_ref[3]) + R_Mat[0,4]*(u_pred[6,4]-u_ref[4]) + R_Mat[0,5]*(u_pred[6,5]-u_ref[5]) + R_Mat[0,6]*(u_pred[6,6]-u_ref[6]) + R_Mat[0,7]*(u_pred[6,7]-u_ref[7])) + (B_Mat[0,0]*lambda_costate[7,0] + B_Mat[1,0]*lambda_costate[7,1] + B_Mat[2,0]*lambda_costate[7,2] + B_Mat[3,0]*lambda_costate[7,3] + B_Mat[4,0]*lambda_costate[7,4] + B_Mat[5,0]*lambda_costate[7,5] + B_Mat[6,0]*lambda_costate[7,6] + B_Mat[7,0]*lambda_costate[7,7]);
grad_u[6,1] := 2.0*(R_Mat[1,0]*(u_pred[6,0]-u_ref[0]) + R_Mat[1,1]*(u_pred[6,1]-u_ref[1]) + R_Mat[1,2]*(u_pred[6,2]-u_ref[2]) + R_Mat[1,3]*(u_pred[6,3]-u_ref[3]) + R_Mat[1,4]*(u_pred[6,4]-u_ref[4]) + R_Mat[1,5]*(u_pred[6,5]-u_ref[5]) + R_Mat[1,6]*(u_pred[6,6]-u_ref[6]) + R_Mat[1,7]*(u_pred[6,7]-u_ref[7])) + (B_Mat[0,1]*lambda_costate[7,0] + B_Mat[1,1]*lambda_costate[7,1] + B_Mat[2,1]*lambda_costate[7,2] + B_Mat[3,1]*lambda_costate[7,3] + B_Mat[4,1]*lambda_costate[7,4] + B_Mat[5,1]*lambda_costate[7,5] + B_Mat[6,1]*lambda_costate[7,6] + B_Mat[7,1]*lambda_costate[7,7]);
grad_u[6,2] := 2.0*(R_Mat[2,0]*(u_pred[6,0]-u_ref[0]) + R_Mat[2,1]*(u_pred[6,1]-u_ref[1]) + R_Mat[2,2]*(u_pred[6,2]-u_ref[2]) + R_Mat[2,3]*(u_pred[6,3]-u_ref[3]) + R_Mat[2,4]*(u_pred[6,4]-u_ref[4]) + R_Mat[2,5]*(u_pred[6,5]-u_ref[5]) + R_Mat[2,6]*(u_pred[6,6]-u_ref[6]) + R_Mat[2,7]*(u_pred[6,7]-u_ref[7])) + (B_Mat[0,2]*lambda_costate[7,0] + B_Mat[1,2]*lambda_costate[7,1] + B_Mat[2,2]*lambda_costate[7,2] + B_Mat[3,2]*lambda_costate[7,3] + B_Mat[4,2]*lambda_costate[7,4] + B_Mat[5,2]*lambda_costate[7,5] + B_Mat[6,2]*lambda_costate[7,6] + B_Mat[7,2]*lambda_costate[7,7]);
grad_u[6,3] := 2.0*(R_Mat[3,0]*(u_pred[6,0]-u_ref[0]) + R_Mat[3,1]*(u_pred[6,1]-u_ref[1]) + R_Mat[3,2]*(u_pred[6,2]-u_ref[2]) + R_Mat[3,3]*(u_pred[6,3]-u_ref[3]) + R_Mat[3,4]*(u_pred[6,4]-u_ref[4]) + R_Mat[3,5]*(u_pred[6,5]-u_ref[5]) + R_Mat[3,6]*(u_pred[6,6]-u_ref[6]) + R_Mat[3,7]*(u_pred[6,7]-u_ref[7])) + (B_Mat[0,3]*lambda_costate[7,0] + B_Mat[1,3]*lambda_costate[7,1] + B_Mat[2,3]*lambda_costate[7,2] + B_Mat[3,3]*lambda_costate[7,3] + B_Mat[4,3]*lambda_costate[7,4] + B_Mat[5,3]*lambda_costate[7,5] + B_Mat[6,3]*lambda_costate[7,6] + B_Mat[7,3]*lambda_costate[7,7]);
grad_u[6,4] := 2.0*(R_Mat[4,0]*(u_pred[6,0]-u_ref[0]) + R_Mat[4,1]*(u_pred[6,1]-u_ref[1]) + R_Mat[4,2]*(u_pred[6,2]-u_ref[2]) + R_Mat[4,3]*(u_pred[6,3]-u_ref[3]) + R_Mat[4,4]*(u_pred[6,4]-u_ref[4]) + R_Mat[4,5]*(u_pred[6,5]-u_ref[5]) + R_Mat[4,6]*(u_pred[6,6]-u_ref[6]) + R_Mat[4,7]*(u_pred[6,7]-u_ref[7])) + (B_Mat[0,4]*lambda_costate[7,0] + B_Mat[1,4]*lambda_costate[7,1] + B_Mat[2,4]*lambda_costate[7,2] + B_Mat[3,4]*lambda_costate[7,3] + B_Mat[4,4]*lambda_costate[7,4] + B_Mat[5,4]*lambda_costate[7,5] + B_Mat[6,4]*lambda_costate[7,6] + B_Mat[7,4]*lambda_costate[7,7]);
grad_u[6,5] := 2.0*(R_Mat[5,0]*(u_pred[6,0]-u_ref[0]) + R_Mat[5,1]*(u_pred[6,1]-u_ref[1]) + R_Mat[5,2]*(u_pred[6,2]-u_ref[2]) + R_Mat[5,3]*(u_pred[6,3]-u_ref[3]) + R_Mat[5,4]*(u_pred[6,4]-u_ref[4]) + R_Mat[5,5]*(u_pred[6,5]-u_ref[5]) + R_Mat[5,6]*(u_pred[6,6]-u_ref[6]) + R_Mat[5,7]*(u_pred[6,7]-u_ref[7])) + (B_Mat[0,5]*lambda_costate[7,0] + B_Mat[1,5]*lambda_costate[7,1] + B_Mat[2,5]*lambda_costate[7,2] + B_Mat[3,5]*lambda_costate[7,3] + B_Mat[4,5]*lambda_costate[7,4] + B_Mat[5,5]*lambda_costate[7,5] + B_Mat[6,5]*lambda_costate[7,6] + B_Mat[7,5]*lambda_costate[7,7]);
grad_u[6,6] := 2.0*(R_Mat[6,0]*(u_pred[6,0]-u_ref[0]) + R_Mat[6,1]*(u_pred[6,1]-u_ref[1]) + R_Mat[6,2]*(u_pred[6,2]-u_ref[2]) + R_Mat[6,3]*(u_pred[6,3]-u_ref[3]) + R_Mat[6,4]*(u_pred[6,4]-u_ref[4]) + R_Mat[6,5]*(u_pred[6,5]-u_ref[5]) + R_Mat[6,6]*(u_pred[6,6]-u_ref[6]) + R_Mat[6,7]*(u_pred[6,7]-u_ref[7])) + (B_Mat[0,6]*lambda_costate[7,0] + B_Mat[1,6]*lambda_costate[7,1] + B_Mat[2,6]*lambda_costate[7,2] + B_Mat[3,6]*lambda_costate[7,3] + B_Mat[4,6]*lambda_costate[7,4] + B_Mat[5,6]*lambda_costate[7,5] + B_Mat[6,6]*lambda_costate[7,6] + B_Mat[7,6]*lambda_costate[7,7]);
grad_u[6,7] := 2.0*(R_Mat[7,0]*(u_pred[6,0]-u_ref[0]) + R_Mat[7,1]*(u_pred[6,1]-u_ref[1]) + R_Mat[7,2]*(u_pred[6,2]-u_ref[2]) + R_Mat[7,3]*(u_pred[6,3]-u_ref[3]) + R_Mat[7,4]*(u_pred[6,4]-u_ref[4]) + R_Mat[7,5]*(u_pred[6,5]-u_ref[5]) + R_Mat[7,6]*(u_pred[6,6]-u_ref[6]) + R_Mat[7,7]*(u_pred[6,7]-u_ref[7])) + (B_Mat[0,7]*lambda_costate[7,0] + B_Mat[1,7]*lambda_costate[7,1] + B_Mat[2,7]*lambda_costate[7,2] + B_Mat[3,7]*lambda_costate[7,3] + B_Mat[4,7]*lambda_costate[7,4] + B_Mat[5,7]*lambda_costate[7,5] + B_Mat[6,7]*lambda_costate[7,6] + B_Mat[7,7]*lambda_costate[7,7]);
lambda_costate[6,0] := 2.0*(Q_Mat[0,0]*(x_pred[6,0]-x_ref[0]) + Q_Mat[0,1]*(x_pred[6,1]-x_ref[1]) + Q_Mat[0,2]*(x_pred[6,2]-x_ref[2]) + Q_Mat[0,3]*(x_pred[6,3]-x_ref[3]) + Q_Mat[0,4]*(x_pred[6,4]-x_ref[4]) + Q_Mat[0,5]*(x_pred[6,5]-x_ref[5]) + Q_Mat[0,6]*(x_pred[6,6]-x_ref[6]) + Q_Mat[0,7]*(x_pred[6,7]-x_ref[7])) + (A_Mat[0,0]*lambda_costate[7,0] + A_Mat[1,0]*lambda_costate[7,1] + A_Mat[2,0]*lambda_costate[7,2] + A_Mat[3,0]*lambda_costate[7,3] + A_Mat[4,0]*lambda_costate[7,4] + A_Mat[5,0]*lambda_costate[7,5] + A_Mat[6,0]*lambda_costate[7,6] + A_Mat[7,0]*lambda_costate[7,7]);
lambda_costate[6,1] := 2.0*(Q_Mat[1,0]*(x_pred[6,0]-x_ref[0]) + Q_Mat[1,1]*(x_pred[6,1]-x_ref[1]) + Q_Mat[1,2]*(x_pred[6,2]-x_ref[2]) + Q_Mat[1,3]*(x_pred[6,3]-x_ref[3]) + Q_Mat[1,4]*(x_pred[6,4]-x_ref[4]) + Q_Mat[1,5]*(x_pred[6,5]-x_ref[5]) + Q_Mat[1,6]*(x_pred[6,6]-x_ref[6]) + Q_Mat[1,7]*(x_pred[6,7]-x_ref[7])) + (A_Mat[0,1]*lambda_costate[7,0] + A_Mat[1,1]*lambda_costate[7,1] + A_Mat[2,1]*lambda_costate[7,2] + A_Mat[3,1]*lambda_costate[7,3] + A_Mat[4,1]*lambda_costate[7,4] + A_Mat[5,1]*lambda_costate[7,5] + A_Mat[6,1]*lambda_costate[7,6] + A_Mat[7,1]*lambda_costate[7,7]);
lambda_costate[6,2] := 2.0*(Q_Mat[2,0]*(x_pred[6,0]-x_ref[0]) + Q_Mat[2,1]*(x_pred[6,1]-x_ref[1]) + Q_Mat[2,2]*(x_pred[6,2]-x_ref[2]) + Q_Mat[2,3]*(x_pred[6,3]-x_ref[3]) + Q_Mat[2,4]*(x_pred[6,4]-x_ref[4]) + Q_Mat[2,5]*(x_pred[6,5]-x_ref[5]) + Q_Mat[2,6]*(x_pred[6,6]-x_ref[6]) + Q_Mat[2,7]*(x_pred[6,7]-x_ref[7])) + (A_Mat[0,2]*lambda_costate[7,0] + A_Mat[1,2]*lambda_costate[7,1] + A_Mat[2,2]*lambda_costate[7,2] + A_Mat[3,2]*lambda_costate[7,3] + A_Mat[4,2]*lambda_costate[7,4] + A_Mat[5,2]*lambda_costate[7,5] + A_Mat[6,2]*lambda_costate[7,6] + A_Mat[7,2]*lambda_costate[7,7]);
lambda_costate[6,3] := 2.0*(Q_Mat[3,0]*(x_pred[6,0]-x_ref[0]) + Q_Mat[3,1]*(x_pred[6,1]-x_ref[1]) + Q_Mat[3,2]*(x_pred[6,2]-x_ref[2]) + Q_Mat[3,3]*(x_pred[6,3]-x_ref[3]) + Q_Mat[3,4]*(x_pred[6,4]-x_ref[4]) + Q_Mat[3,5]*(x_pred[6,5]-x_ref[5]) + Q_Mat[3,6]*(x_pred[6,6]-x_ref[6]) + Q_Mat[3,7]*(x_pred[6,7]-x_ref[7])) + (A_Mat[0,3]*lambda_costate[7,0] + A_Mat[1,3]*lambda_costate[7,1] + A_Mat[2,3]*lambda_costate[7,2] + A_Mat[3,3]*lambda_costate[7,3] + A_Mat[4,3]*lambda_costate[7,4] + A_Mat[5,3]*lambda_costate[7,5] + A_Mat[6,3]*lambda_costate[7,6] + A_Mat[7,3]*lambda_costate[7,7]);
lambda_costate[6,4] := 2.0*(Q_Mat[4,0]*(x_pred[6,0]-x_ref[0]) + Q_Mat[4,1]*(x_pred[6,1]-x_ref[1]) + Q_Mat[4,2]*(x_pred[6,2]-x_ref[2]) + Q_Mat[4,3]*(x_pred[6,3]-x_ref[3]) + Q_Mat[4,4]*(x_pred[6,4]-x_ref[4]) + Q_Mat[4,5]*(x_pred[6,5]-x_ref[5]) + Q_Mat[4,6]*(x_pred[6,6]-x_ref[6]) + Q_Mat[4,7]*(x_pred[6,7]-x_ref[7])) + (A_Mat[0,4]*lambda_costate[7,0] + A_Mat[1,4]*lambda_costate[7,1] + A_Mat[2,4]*lambda_costate[7,2] + A_Mat[3,4]*lambda_costate[7,3] + A_Mat[4,4]*lambda_costate[7,4] + A_Mat[5,4]*lambda_costate[7,5] + A_Mat[6,4]*lambda_costate[7,6] + A_Mat[7,4]*lambda_costate[7,7]);
lambda_costate[6,5] := 2.0*(Q_Mat[5,0]*(x_pred[6,0]-x_ref[0]) + Q_Mat[5,1]*(x_pred[6,1]-x_ref[1]) + Q_Mat[5,2]*(x_pred[6,2]-x_ref[2]) + Q_Mat[5,3]*(x_pred[6,3]-x_ref[3]) + Q_Mat[5,4]*(x_pred[6,4]-x_ref[4]) + Q_Mat[5,5]*(x_pred[6,5]-x_ref[5]) + Q_Mat[5,6]*(x_pred[6,6]-x_ref[6]) + Q_Mat[5,7]*(x_pred[6,7]-x_ref[7])) + (A_Mat[0,5]*lambda_costate[7,0] + A_Mat[1,5]*lambda_costate[7,1] + A_Mat[2,5]*lambda_costate[7,2] + A_Mat[3,5]*lambda_costate[7,3] + A_Mat[4,5]*lambda_costate[7,4] + A_Mat[5,5]*lambda_costate[7,5] + A_Mat[6,5]*lambda_costate[7,6] + A_Mat[7,5]*lambda_costate[7,7]);
lambda_costate[6,6] := 2.0*(Q_Mat[6,0]*(x_pred[6,0]-x_ref[0]) + Q_Mat[6,1]*(x_pred[6,1]-x_ref[1]) + Q_Mat[6,2]*(x_pred[6,2]-x_ref[2]) + Q_Mat[6,3]*(x_pred[6,3]-x_ref[3]) + Q_Mat[6,4]*(x_pred[6,4]-x_ref[4]) + Q_Mat[6,5]*(x_pred[6,5]-x_ref[5]) + Q_Mat[6,6]*(x_pred[6,6]-x_ref[6]) + Q_Mat[6,7]*(x_pred[6,7]-x_ref[7])) + (A_Mat[0,6]*lambda_costate[7,0] + A_Mat[1,6]*lambda_costate[7,1] + A_Mat[2,6]*lambda_costate[7,2] + A_Mat[3,6]*lambda_costate[7,3] + A_Mat[4,6]*lambda_costate[7,4] + A_Mat[5,6]*lambda_costate[7,5] + A_Mat[6,6]*lambda_costate[7,6] + A_Mat[7,6]*lambda_costate[7,7]);
lambda_costate[6,7] := 2.0*(Q_Mat[7,0]*(x_pred[6,0]-x_ref[0]) + Q_Mat[7,1]*(x_pred[6,1]-x_ref[1]) + Q_Mat[7,2]*(x_pred[6,2]-x_ref[2]) + Q_Mat[7,3]*(x_pred[6,3]-x_ref[3]) + Q_Mat[7,4]*(x_pred[6,4]-x_ref[4]) + Q_Mat[7,5]*(x_pred[6,5]-x_ref[5]) + Q_Mat[7,6]*(x_pred[6,6]-x_ref[6]) + Q_Mat[7,7]*(x_pred[6,7]-x_ref[7])) + (A_Mat[0,7]*lambda_costate[7,0] + A_Mat[1,7]*lambda_costate[7,1] + A_Mat[2,7]*lambda_costate[7,2] + A_Mat[3,7]*lambda_costate[7,3] + A_Mat[4,7]*lambda_costate[7,4] + A_Mat[5,7]*lambda_costate[7,5] + A_Mat[6,7]*lambda_costate[7,6] + A_Mat[7,7]*lambda_costate[7,7]);

(* Backward Costate & Control Gradient at Horizon Step k = 5 *)
grad_u[5,0] := 2.0*(R_Mat[0,0]*(u_pred[5,0]-u_ref[0]) + R_Mat[0,1]*(u_pred[5,1]-u_ref[1]) + R_Mat[0,2]*(u_pred[5,2]-u_ref[2]) + R_Mat[0,3]*(u_pred[5,3]-u_ref[3]) + R_Mat[0,4]*(u_pred[5,4]-u_ref[4]) + R_Mat[0,5]*(u_pred[5,5]-u_ref[5]) + R_Mat[0,6]*(u_pred[5,6]-u_ref[6]) + R_Mat[0,7]*(u_pred[5,7]-u_ref[7])) + (B_Mat[0,0]*lambda_costate[6,0] + B_Mat[1,0]*lambda_costate[6,1] + B_Mat[2,0]*lambda_costate[6,2] + B_Mat[3,0]*lambda_costate[6,3] + B_Mat[4,0]*lambda_costate[6,4] + B_Mat[5,0]*lambda_costate[6,5] + B_Mat[6,0]*lambda_costate[6,6] + B_Mat[7,0]*lambda_costate[6,7]);
grad_u[5,1] := 2.0*(R_Mat[1,0]*(u_pred[5,0]-u_ref[0]) + R_Mat[1,1]*(u_pred[5,1]-u_ref[1]) + R_Mat[1,2]*(u_pred[5,2]-u_ref[2]) + R_Mat[1,3]*(u_pred[5,3]-u_ref[3]) + R_Mat[1,4]*(u_pred[5,4]-u_ref[4]) + R_Mat[1,5]*(u_pred[5,5]-u_ref[5]) + R_Mat[1,6]*(u_pred[5,6]-u_ref[6]) + R_Mat[1,7]*(u_pred[5,7]-u_ref[7])) + (B_Mat[0,1]*lambda_costate[6,0] + B_Mat[1,1]*lambda_costate[6,1] + B_Mat[2,1]*lambda_costate[6,2] + B_Mat[3,1]*lambda_costate[6,3] + B_Mat[4,1]*lambda_costate[6,4] + B_Mat[5,1]*lambda_costate[6,5] + B_Mat[6,1]*lambda_costate[6,6] + B_Mat[7,1]*lambda_costate[6,7]);
grad_u[5,2] := 2.0*(R_Mat[2,0]*(u_pred[5,0]-u_ref[0]) + R_Mat[2,1]*(u_pred[5,1]-u_ref[1]) + R_Mat[2,2]*(u_pred[5,2]-u_ref[2]) + R_Mat[2,3]*(u_pred[5,3]-u_ref[3]) + R_Mat[2,4]*(u_pred[5,4]-u_ref[4]) + R_Mat[2,5]*(u_pred[5,5]-u_ref[5]) + R_Mat[2,6]*(u_pred[5,6]-u_ref[6]) + R_Mat[2,7]*(u_pred[5,7]-u_ref[7])) + (B_Mat[0,2]*lambda_costate[6,0] + B_Mat[1,2]*lambda_costate[6,1] + B_Mat[2,2]*lambda_costate[6,2] + B_Mat[3,2]*lambda_costate[6,3] + B_Mat[4,2]*lambda_costate[6,4] + B_Mat[5,2]*lambda_costate[6,5] + B_Mat[6,2]*lambda_costate[6,6] + B_Mat[7,2]*lambda_costate[6,7]);
grad_u[5,3] := 2.0*(R_Mat[3,0]*(u_pred[5,0]-u_ref[0]) + R_Mat[3,1]*(u_pred[5,1]-u_ref[1]) + R_Mat[3,2]*(u_pred[5,2]-u_ref[2]) + R_Mat[3,3]*(u_pred[5,3]-u_ref[3]) + R_Mat[3,4]*(u_pred[5,4]-u_ref[4]) + R_Mat[3,5]*(u_pred[5,5]-u_ref[5]) + R_Mat[3,6]*(u_pred[5,6]-u_ref[6]) + R_Mat[3,7]*(u_pred[5,7]-u_ref[7])) + (B_Mat[0,3]*lambda_costate[6,0] + B_Mat[1,3]*lambda_costate[6,1] + B_Mat[2,3]*lambda_costate[6,2] + B_Mat[3,3]*lambda_costate[6,3] + B_Mat[4,3]*lambda_costate[6,4] + B_Mat[5,3]*lambda_costate[6,5] + B_Mat[6,3]*lambda_costate[6,6] + B_Mat[7,3]*lambda_costate[6,7]);
grad_u[5,4] := 2.0*(R_Mat[4,0]*(u_pred[5,0]-u_ref[0]) + R_Mat[4,1]*(u_pred[5,1]-u_ref[1]) + R_Mat[4,2]*(u_pred[5,2]-u_ref[2]) + R_Mat[4,3]*(u_pred[5,3]-u_ref[3]) + R_Mat[4,4]*(u_pred[5,4]-u_ref[4]) + R_Mat[4,5]*(u_pred[5,5]-u_ref[5]) + R_Mat[4,6]*(u_pred[5,6]-u_ref[6]) + R_Mat[4,7]*(u_pred[5,7]-u_ref[7])) + (B_Mat[0,4]*lambda_costate[6,0] + B_Mat[1,4]*lambda_costate[6,1] + B_Mat[2,4]*lambda_costate[6,2] + B_Mat[3,4]*lambda_costate[6,3] + B_Mat[4,4]*lambda_costate[6,4] + B_Mat[5,4]*lambda_costate[6,5] + B_Mat[6,4]*lambda_costate[6,6] + B_Mat[7,4]*lambda_costate[6,7]);
grad_u[5,5] := 2.0*(R_Mat[5,0]*(u_pred[5,0]-u_ref[0]) + R_Mat[5,1]*(u_pred[5,1]-u_ref[1]) + R_Mat[5,2]*(u_pred[5,2]-u_ref[2]) + R_Mat[5,3]*(u_pred[5,3]-u_ref[3]) + R_Mat[5,4]*(u_pred[5,4]-u_ref[4]) + R_Mat[5,5]*(u_pred[5,5]-u_ref[5]) + R_Mat[5,6]*(u_pred[5,6]-u_ref[6]) + R_Mat[5,7]*(u_pred[5,7]-u_ref[7])) + (B_Mat[0,5]*lambda_costate[6,0] + B_Mat[1,5]*lambda_costate[6,1] + B_Mat[2,5]*lambda_costate[6,2] + B_Mat[3,5]*lambda_costate[6,3] + B_Mat[4,5]*lambda_costate[6,4] + B_Mat[5,5]*lambda_costate[6,5] + B_Mat[6,5]*lambda_costate[6,6] + B_Mat[7,5]*lambda_costate[6,7]);
grad_u[5,6] := 2.0*(R_Mat[6,0]*(u_pred[5,0]-u_ref[0]) + R_Mat[6,1]*(u_pred[5,1]-u_ref[1]) + R_Mat[6,2]*(u_pred[5,2]-u_ref[2]) + R_Mat[6,3]*(u_pred[5,3]-u_ref[3]) + R_Mat[6,4]*(u_pred[5,4]-u_ref[4]) + R_Mat[6,5]*(u_pred[5,5]-u_ref[5]) + R_Mat[6,6]*(u_pred[5,6]-u_ref[6]) + R_Mat[6,7]*(u_pred[5,7]-u_ref[7])) + (B_Mat[0,6]*lambda_costate[6,0] + B_Mat[1,6]*lambda_costate[6,1] + B_Mat[2,6]*lambda_costate[6,2] + B_Mat[3,6]*lambda_costate[6,3] + B_Mat[4,6]*lambda_costate[6,4] + B_Mat[5,6]*lambda_costate[6,5] + B_Mat[6,6]*lambda_costate[6,6] + B_Mat[7,6]*lambda_costate[6,7]);
grad_u[5,7] := 2.0*(R_Mat[7,0]*(u_pred[5,0]-u_ref[0]) + R_Mat[7,1]*(u_pred[5,1]-u_ref[1]) + R_Mat[7,2]*(u_pred[5,2]-u_ref[2]) + R_Mat[7,3]*(u_pred[5,3]-u_ref[3]) + R_Mat[7,4]*(u_pred[5,4]-u_ref[4]) + R_Mat[7,5]*(u_pred[5,5]-u_ref[5]) + R_Mat[7,6]*(u_pred[5,6]-u_ref[6]) + R_Mat[7,7]*(u_pred[5,7]-u_ref[7])) + (B_Mat[0,7]*lambda_costate[6,0] + B_Mat[1,7]*lambda_costate[6,1] + B_Mat[2,7]*lambda_costate[6,2] + B_Mat[3,7]*lambda_costate[6,3] + B_Mat[4,7]*lambda_costate[6,4] + B_Mat[5,7]*lambda_costate[6,5] + B_Mat[6,7]*lambda_costate[6,6] + B_Mat[7,7]*lambda_costate[6,7]);
lambda_costate[5,0] := 2.0*(Q_Mat[0,0]*(x_pred[5,0]-x_ref[0]) + Q_Mat[0,1]*(x_pred[5,1]-x_ref[1]) + Q_Mat[0,2]*(x_pred[5,2]-x_ref[2]) + Q_Mat[0,3]*(x_pred[5,3]-x_ref[3]) + Q_Mat[0,4]*(x_pred[5,4]-x_ref[4]) + Q_Mat[0,5]*(x_pred[5,5]-x_ref[5]) + Q_Mat[0,6]*(x_pred[5,6]-x_ref[6]) + Q_Mat[0,7]*(x_pred[5,7]-x_ref[7])) + (A_Mat[0,0]*lambda_costate[6,0] + A_Mat[1,0]*lambda_costate[6,1] + A_Mat[2,0]*lambda_costate[6,2] + A_Mat[3,0]*lambda_costate[6,3] + A_Mat[4,0]*lambda_costate[6,4] + A_Mat[5,0]*lambda_costate[6,5] + A_Mat[6,0]*lambda_costate[6,6] + A_Mat[7,0]*lambda_costate[6,7]);
lambda_costate[5,1] := 2.0*(Q_Mat[1,0]*(x_pred[5,0]-x_ref[0]) + Q_Mat[1,1]*(x_pred[5,1]-x_ref[1]) + Q_Mat[1,2]*(x_pred[5,2]-x_ref[2]) + Q_Mat[1,3]*(x_pred[5,3]-x_ref[3]) + Q_Mat[1,4]*(x_pred[5,4]-x_ref[4]) + Q_Mat[1,5]*(x_pred[5,5]-x_ref[5]) + Q_Mat[1,6]*(x_pred[5,6]-x_ref[6]) + Q_Mat[1,7]*(x_pred[5,7]-x_ref[7])) + (A_Mat[0,1]*lambda_costate[6,0] + A_Mat[1,1]*lambda_costate[6,1] + A_Mat[2,1]*lambda_costate[6,2] + A_Mat[3,1]*lambda_costate[6,3] + A_Mat[4,1]*lambda_costate[6,4] + A_Mat[5,1]*lambda_costate[6,5] + A_Mat[6,1]*lambda_costate[6,6] + A_Mat[7,1]*lambda_costate[6,7]);
lambda_costate[5,2] := 2.0*(Q_Mat[2,0]*(x_pred[5,0]-x_ref[0]) + Q_Mat[2,1]*(x_pred[5,1]-x_ref[1]) + Q_Mat[2,2]*(x_pred[5,2]-x_ref[2]) + Q_Mat[2,3]*(x_pred[5,3]-x_ref[3]) + Q_Mat[2,4]*(x_pred[5,4]-x_ref[4]) + Q_Mat[2,5]*(x_pred[5,5]-x_ref[5]) + Q_Mat[2,6]*(x_pred[5,6]-x_ref[6]) + Q_Mat[2,7]*(x_pred[5,7]-x_ref[7])) + (A_Mat[0,2]*lambda_costate[6,0] + A_Mat[1,2]*lambda_costate[6,1] + A_Mat[2,2]*lambda_costate[6,2] + A_Mat[3,2]*lambda_costate[6,3] + A_Mat[4,2]*lambda_costate[6,4] + A_Mat[5,2]*lambda_costate[6,5] + A_Mat[6,2]*lambda_costate[6,6] + A_Mat[7,2]*lambda_costate[6,7]);
lambda_costate[5,3] := 2.0*(Q_Mat[3,0]*(x_pred[5,0]-x_ref[0]) + Q_Mat[3,1]*(x_pred[5,1]-x_ref[1]) + Q_Mat[3,2]*(x_pred[5,2]-x_ref[2]) + Q_Mat[3,3]*(x_pred[5,3]-x_ref[3]) + Q_Mat[3,4]*(x_pred[5,4]-x_ref[4]) + Q_Mat[3,5]*(x_pred[5,5]-x_ref[5]) + Q_Mat[3,6]*(x_pred[5,6]-x_ref[6]) + Q_Mat[3,7]*(x_pred[5,7]-x_ref[7])) + (A_Mat[0,3]*lambda_costate[6,0] + A_Mat[1,3]*lambda_costate[6,1] + A_Mat[2,3]*lambda_costate[6,2] + A_Mat[3,3]*lambda_costate[6,3] + A_Mat[4,3]*lambda_costate[6,4] + A_Mat[5,3]*lambda_costate[6,5] + A_Mat[6,3]*lambda_costate[6,6] + A_Mat[7,3]*lambda_costate[6,7]);
lambda_costate[5,4] := 2.0*(Q_Mat[4,0]*(x_pred[5,0]-x_ref[0]) + Q_Mat[4,1]*(x_pred[5,1]-x_ref[1]) + Q_Mat[4,2]*(x_pred[5,2]-x_ref[2]) + Q_Mat[4,3]*(x_pred[5,3]-x_ref[3]) + Q_Mat[4,4]*(x_pred[5,4]-x_ref[4]) + Q_Mat[4,5]*(x_pred[5,5]-x_ref[5]) + Q_Mat[4,6]*(x_pred[5,6]-x_ref[6]) + Q_Mat[4,7]*(x_pred[5,7]-x_ref[7])) + (A_Mat[0,4]*lambda_costate[6,0] + A_Mat[1,4]*lambda_costate[6,1] + A_Mat[2,4]*lambda_costate[6,2] + A_Mat[3,4]*lambda_costate[6,3] + A_Mat[4,4]*lambda_costate[6,4] + A_Mat[5,4]*lambda_costate[6,5] + A_Mat[6,4]*lambda_costate[6,6] + A_Mat[7,4]*lambda_costate[6,7]);
lambda_costate[5,5] := 2.0*(Q_Mat[5,0]*(x_pred[5,0]-x_ref[0]) + Q_Mat[5,1]*(x_pred[5,1]-x_ref[1]) + Q_Mat[5,2]*(x_pred[5,2]-x_ref[2]) + Q_Mat[5,3]*(x_pred[5,3]-x_ref[3]) + Q_Mat[5,4]*(x_pred[5,4]-x_ref[4]) + Q_Mat[5,5]*(x_pred[5,5]-x_ref[5]) + Q_Mat[5,6]*(x_pred[5,6]-x_ref[6]) + Q_Mat[5,7]*(x_pred[5,7]-x_ref[7])) + (A_Mat[0,5]*lambda_costate[6,0] + A_Mat[1,5]*lambda_costate[6,1] + A_Mat[2,5]*lambda_costate[6,2] + A_Mat[3,5]*lambda_costate[6,3] + A_Mat[4,5]*lambda_costate[6,4] + A_Mat[5,5]*lambda_costate[6,5] + A_Mat[6,5]*lambda_costate[6,6] + A_Mat[7,5]*lambda_costate[6,7]);
lambda_costate[5,6] := 2.0*(Q_Mat[6,0]*(x_pred[5,0]-x_ref[0]) + Q_Mat[6,1]*(x_pred[5,1]-x_ref[1]) + Q_Mat[6,2]*(x_pred[5,2]-x_ref[2]) + Q_Mat[6,3]*(x_pred[5,3]-x_ref[3]) + Q_Mat[6,4]*(x_pred[5,4]-x_ref[4]) + Q_Mat[6,5]*(x_pred[5,5]-x_ref[5]) + Q_Mat[6,6]*(x_pred[5,6]-x_ref[6]) + Q_Mat[6,7]*(x_pred[5,7]-x_ref[7])) + (A_Mat[0,6]*lambda_costate[6,0] + A_Mat[1,6]*lambda_costate[6,1] + A_Mat[2,6]*lambda_costate[6,2] + A_Mat[3,6]*lambda_costate[6,3] + A_Mat[4,6]*lambda_costate[6,4] + A_Mat[5,6]*lambda_costate[6,5] + A_Mat[6,6]*lambda_costate[6,6] + A_Mat[7,6]*lambda_costate[6,7]);
lambda_costate[5,7] := 2.0*(Q_Mat[7,0]*(x_pred[5,0]-x_ref[0]) + Q_Mat[7,1]*(x_pred[5,1]-x_ref[1]) + Q_Mat[7,2]*(x_pred[5,2]-x_ref[2]) + Q_Mat[7,3]*(x_pred[5,3]-x_ref[3]) + Q_Mat[7,4]*(x_pred[5,4]-x_ref[4]) + Q_Mat[7,5]*(x_pred[5,5]-x_ref[5]) + Q_Mat[7,6]*(x_pred[5,6]-x_ref[6]) + Q_Mat[7,7]*(x_pred[5,7]-x_ref[7])) + (A_Mat[0,7]*lambda_costate[6,0] + A_Mat[1,7]*lambda_costate[6,1] + A_Mat[2,7]*lambda_costate[6,2] + A_Mat[3,7]*lambda_costate[6,3] + A_Mat[4,7]*lambda_costate[6,4] + A_Mat[5,7]*lambda_costate[6,5] + A_Mat[6,7]*lambda_costate[6,6] + A_Mat[7,7]*lambda_costate[6,7]);

(* Backward Costate & Control Gradient at Horizon Step k = 4 *)
grad_u[4,0] := 2.0*(R_Mat[0,0]*(u_pred[4,0]-u_ref[0]) + R_Mat[0,1]*(u_pred[4,1]-u_ref[1]) + R_Mat[0,2]*(u_pred[4,2]-u_ref[2]) + R_Mat[0,3]*(u_pred[4,3]-u_ref[3]) + R_Mat[0,4]*(u_pred[4,4]-u_ref[4]) + R_Mat[0,5]*(u_pred[4,5]-u_ref[5]) + R_Mat[0,6]*(u_pred[4,6]-u_ref[6]) + R_Mat[0,7]*(u_pred[4,7]-u_ref[7])) + (B_Mat[0,0]*lambda_costate[5,0] + B_Mat[1,0]*lambda_costate[5,1] + B_Mat[2,0]*lambda_costate[5,2] + B_Mat[3,0]*lambda_costate[5,3] + B_Mat[4,0]*lambda_costate[5,4] + B_Mat[5,0]*lambda_costate[5,5] + B_Mat[6,0]*lambda_costate[5,6] + B_Mat[7,0]*lambda_costate[5,7]);
grad_u[4,1] := 2.0*(R_Mat[1,0]*(u_pred[4,0]-u_ref[0]) + R_Mat[1,1]*(u_pred[4,1]-u_ref[1]) + R_Mat[1,2]*(u_pred[4,2]-u_ref[2]) + R_Mat[1,3]*(u_pred[4,3]-u_ref[3]) + R_Mat[1,4]*(u_pred[4,4]-u_ref[4]) + R_Mat[1,5]*(u_pred[4,5]-u_ref[5]) + R_Mat[1,6]*(u_pred[4,6]-u_ref[6]) + R_Mat[1,7]*(u_pred[4,7]-u_ref[7])) + (B_Mat[0,1]*lambda_costate[5,0] + B_Mat[1,1]*lambda_costate[5,1] + B_Mat[2,1]*lambda_costate[5,2] + B_Mat[3,1]*lambda_costate[5,3] + B_Mat[4,1]*lambda_costate[5,4] + B_Mat[5,1]*lambda_costate[5,5] + B_Mat[6,1]*lambda_costate[5,6] + B_Mat[7,1]*lambda_costate[5,7]);
grad_u[4,2] := 2.0*(R_Mat[2,0]*(u_pred[4,0]-u_ref[0]) + R_Mat[2,1]*(u_pred[4,1]-u_ref[1]) + R_Mat[2,2]*(u_pred[4,2]-u_ref[2]) + R_Mat[2,3]*(u_pred[4,3]-u_ref[3]) + R_Mat[2,4]*(u_pred[4,4]-u_ref[4]) + R_Mat[2,5]*(u_pred[4,5]-u_ref[5]) + R_Mat[2,6]*(u_pred[4,6]-u_ref[6]) + R_Mat[2,7]*(u_pred[4,7]-u_ref[7])) + (B_Mat[0,2]*lambda_costate[5,0] + B_Mat[1,2]*lambda_costate[5,1] + B_Mat[2,2]*lambda_costate[5,2] + B_Mat[3,2]*lambda_costate[5,3] + B_Mat[4,2]*lambda_costate[5,4] + B_Mat[5,2]*lambda_costate[5,5] + B_Mat[6,2]*lambda_costate[5,6] + B_Mat[7,2]*lambda_costate[5,7]);
grad_u[4,3] := 2.0*(R_Mat[3,0]*(u_pred[4,0]-u_ref[0]) + R_Mat[3,1]*(u_pred[4,1]-u_ref[1]) + R_Mat[3,2]*(u_pred[4,2]-u_ref[2]) + R_Mat[3,3]*(u_pred[4,3]-u_ref[3]) + R_Mat[3,4]*(u_pred[4,4]-u_ref[4]) + R_Mat[3,5]*(u_pred[4,5]-u_ref[5]) + R_Mat[3,6]*(u_pred[4,6]-u_ref[6]) + R_Mat[3,7]*(u_pred[4,7]-u_ref[7])) + (B_Mat[0,3]*lambda_costate[5,0] + B_Mat[1,3]*lambda_costate[5,1] + B_Mat[2,3]*lambda_costate[5,2] + B_Mat[3,3]*lambda_costate[5,3] + B_Mat[4,3]*lambda_costate[5,4] + B_Mat[5,3]*lambda_costate[5,5] + B_Mat[6,3]*lambda_costate[5,6] + B_Mat[7,3]*lambda_costate[5,7]);
grad_u[4,4] := 2.0*(R_Mat[4,0]*(u_pred[4,0]-u_ref[0]) + R_Mat[4,1]*(u_pred[4,1]-u_ref[1]) + R_Mat[4,2]*(u_pred[4,2]-u_ref[2]) + R_Mat[4,3]*(u_pred[4,3]-u_ref[3]) + R_Mat[4,4]*(u_pred[4,4]-u_ref[4]) + R_Mat[4,5]*(u_pred[4,5]-u_ref[5]) + R_Mat[4,6]*(u_pred[4,6]-u_ref[6]) + R_Mat[4,7]*(u_pred[4,7]-u_ref[7])) + (B_Mat[0,4]*lambda_costate[5,0] + B_Mat[1,4]*lambda_costate[5,1] + B_Mat[2,4]*lambda_costate[5,2] + B_Mat[3,4]*lambda_costate[5,3] + B_Mat[4,4]*lambda_costate[5,4] + B_Mat[5,4]*lambda_costate[5,5] + B_Mat[6,4]*lambda_costate[5,6] + B_Mat[7,4]*lambda_costate[5,7]);
grad_u[4,5] := 2.0*(R_Mat[5,0]*(u_pred[4,0]-u_ref[0]) + R_Mat[5,1]*(u_pred[4,1]-u_ref[1]) + R_Mat[5,2]*(u_pred[4,2]-u_ref[2]) + R_Mat[5,3]*(u_pred[4,3]-u_ref[3]) + R_Mat[5,4]*(u_pred[4,4]-u_ref[4]) + R_Mat[5,5]*(u_pred[4,5]-u_ref[5]) + R_Mat[5,6]*(u_pred[4,6]-u_ref[6]) + R_Mat[5,7]*(u_pred[4,7]-u_ref[7])) + (B_Mat[0,5]*lambda_costate[5,0] + B_Mat[1,5]*lambda_costate[5,1] + B_Mat[2,5]*lambda_costate[5,2] + B_Mat[3,5]*lambda_costate[5,3] + B_Mat[4,5]*lambda_costate[5,4] + B_Mat[5,5]*lambda_costate[5,5] + B_Mat[6,5]*lambda_costate[5,6] + B_Mat[7,5]*lambda_costate[5,7]);
grad_u[4,6] := 2.0*(R_Mat[6,0]*(u_pred[4,0]-u_ref[0]) + R_Mat[6,1]*(u_pred[4,1]-u_ref[1]) + R_Mat[6,2]*(u_pred[4,2]-u_ref[2]) + R_Mat[6,3]*(u_pred[4,3]-u_ref[3]) + R_Mat[6,4]*(u_pred[4,4]-u_ref[4]) + R_Mat[6,5]*(u_pred[4,5]-u_ref[5]) + R_Mat[6,6]*(u_pred[4,6]-u_ref[6]) + R_Mat[6,7]*(u_pred[4,7]-u_ref[7])) + (B_Mat[0,6]*lambda_costate[5,0] + B_Mat[1,6]*lambda_costate[5,1] + B_Mat[2,6]*lambda_costate[5,2] + B_Mat[3,6]*lambda_costate[5,3] + B_Mat[4,6]*lambda_costate[5,4] + B_Mat[5,6]*lambda_costate[5,5] + B_Mat[6,6]*lambda_costate[5,6] + B_Mat[7,6]*lambda_costate[5,7]);
grad_u[4,7] := 2.0*(R_Mat[7,0]*(u_pred[4,0]-u_ref[0]) + R_Mat[7,1]*(u_pred[4,1]-u_ref[1]) + R_Mat[7,2]*(u_pred[4,2]-u_ref[2]) + R_Mat[7,3]*(u_pred[4,3]-u_ref[3]) + R_Mat[7,4]*(u_pred[4,4]-u_ref[4]) + R_Mat[7,5]*(u_pred[4,5]-u_ref[5]) + R_Mat[7,6]*(u_pred[4,6]-u_ref[6]) + R_Mat[7,7]*(u_pred[4,7]-u_ref[7])) + (B_Mat[0,7]*lambda_costate[5,0] + B_Mat[1,7]*lambda_costate[5,1] + B_Mat[2,7]*lambda_costate[5,2] + B_Mat[3,7]*lambda_costate[5,3] + B_Mat[4,7]*lambda_costate[5,4] + B_Mat[5,7]*lambda_costate[5,5] + B_Mat[6,7]*lambda_costate[5,6] + B_Mat[7,7]*lambda_costate[5,7]);
lambda_costate[4,0] := 2.0*(Q_Mat[0,0]*(x_pred[4,0]-x_ref[0]) + Q_Mat[0,1]*(x_pred[4,1]-x_ref[1]) + Q_Mat[0,2]*(x_pred[4,2]-x_ref[2]) + Q_Mat[0,3]*(x_pred[4,3]-x_ref[3]) + Q_Mat[0,4]*(x_pred[4,4]-x_ref[4]) + Q_Mat[0,5]*(x_pred[4,5]-x_ref[5]) + Q_Mat[0,6]*(x_pred[4,6]-x_ref[6]) + Q_Mat[0,7]*(x_pred[4,7]-x_ref[7])) + (A_Mat[0,0]*lambda_costate[5,0] + A_Mat[1,0]*lambda_costate[5,1] + A_Mat[2,0]*lambda_costate[5,2] + A_Mat[3,0]*lambda_costate[5,3] + A_Mat[4,0]*lambda_costate[5,4] + A_Mat[5,0]*lambda_costate[5,5] + A_Mat[6,0]*lambda_costate[5,6] + A_Mat[7,0]*lambda_costate[5,7]);
lambda_costate[4,1] := 2.0*(Q_Mat[1,0]*(x_pred[4,0]-x_ref[0]) + Q_Mat[1,1]*(x_pred[4,1]-x_ref[1]) + Q_Mat[1,2]*(x_pred[4,2]-x_ref[2]) + Q_Mat[1,3]*(x_pred[4,3]-x_ref[3]) + Q_Mat[1,4]*(x_pred[4,4]-x_ref[4]) + Q_Mat[1,5]*(x_pred[4,5]-x_ref[5]) + Q_Mat[1,6]*(x_pred[4,6]-x_ref[6]) + Q_Mat[1,7]*(x_pred[4,7]-x_ref[7])) + (A_Mat[0,1]*lambda_costate[5,0] + A_Mat[1,1]*lambda_costate[5,1] + A_Mat[2,1]*lambda_costate[5,2] + A_Mat[3,1]*lambda_costate[5,3] + A_Mat[4,1]*lambda_costate[5,4] + A_Mat[5,1]*lambda_costate[5,5] + A_Mat[6,1]*lambda_costate[5,6] + A_Mat[7,1]*lambda_costate[5,7]);
lambda_costate[4,2] := 2.0*(Q_Mat[2,0]*(x_pred[4,0]-x_ref[0]) + Q_Mat[2,1]*(x_pred[4,1]-x_ref[1]) + Q_Mat[2,2]*(x_pred[4,2]-x_ref[2]) + Q_Mat[2,3]*(x_pred[4,3]-x_ref[3]) + Q_Mat[2,4]*(x_pred[4,4]-x_ref[4]) + Q_Mat[2,5]*(x_pred[4,5]-x_ref[5]) + Q_Mat[2,6]*(x_pred[4,6]-x_ref[6]) + Q_Mat[2,7]*(x_pred[4,7]-x_ref[7])) + (A_Mat[0,2]*lambda_costate[5,0] + A_Mat[1,2]*lambda_costate[5,1] + A_Mat[2,2]*lambda_costate[5,2] + A_Mat[3,2]*lambda_costate[5,3] + A_Mat[4,2]*lambda_costate[5,4] + A_Mat[5,2]*lambda_costate[5,5] + A_Mat[6,2]*lambda_costate[5,6] + A_Mat[7,2]*lambda_costate[5,7]);
lambda_costate[4,3] := 2.0*(Q_Mat[3,0]*(x_pred[4,0]-x_ref[0]) + Q_Mat[3,1]*(x_pred[4,1]-x_ref[1]) + Q_Mat[3,2]*(x_pred[4,2]-x_ref[2]) + Q_Mat[3,3]*(x_pred[4,3]-x_ref[3]) + Q_Mat[3,4]*(x_pred[4,4]-x_ref[4]) + Q_Mat[3,5]*(x_pred[4,5]-x_ref[5]) + Q_Mat[3,6]*(x_pred[4,6]-x_ref[6]) + Q_Mat[3,7]*(x_pred[4,7]-x_ref[7])) + (A_Mat[0,3]*lambda_costate[5,0] + A_Mat[1,3]*lambda_costate[5,1] + A_Mat[2,3]*lambda_costate[5,2] + A_Mat[3,3]*lambda_costate[5,3] + A_Mat[4,3]*lambda_costate[5,4] + A_Mat[5,3]*lambda_costate[5,5] + A_Mat[6,3]*lambda_costate[5,6] + A_Mat[7,3]*lambda_costate[5,7]);
lambda_costate[4,4] := 2.0*(Q_Mat[4,0]*(x_pred[4,0]-x_ref[0]) + Q_Mat[4,1]*(x_pred[4,1]-x_ref[1]) + Q_Mat[4,2]*(x_pred[4,2]-x_ref[2]) + Q_Mat[4,3]*(x_pred[4,3]-x_ref[3]) + Q_Mat[4,4]*(x_pred[4,4]-x_ref[4]) + Q_Mat[4,5]*(x_pred[4,5]-x_ref[5]) + Q_Mat[4,6]*(x_pred[4,6]-x_ref[6]) + Q_Mat[4,7]*(x_pred[4,7]-x_ref[7])) + (A_Mat[0,4]*lambda_costate[5,0] + A_Mat[1,4]*lambda_costate[5,1] + A_Mat[2,4]*lambda_costate[5,2] + A_Mat[3,4]*lambda_costate[5,3] + A_Mat[4,4]*lambda_costate[5,4] + A_Mat[5,4]*lambda_costate[5,5] + A_Mat[6,4]*lambda_costate[5,6] + A_Mat[7,4]*lambda_costate[5,7]);
lambda_costate[4,5] := 2.0*(Q_Mat[5,0]*(x_pred[4,0]-x_ref[0]) + Q_Mat[5,1]*(x_pred[4,1]-x_ref[1]) + Q_Mat[5,2]*(x_pred[4,2]-x_ref[2]) + Q_Mat[5,3]*(x_pred[4,3]-x_ref[3]) + Q_Mat[5,4]*(x_pred[4,4]-x_ref[4]) + Q_Mat[5,5]*(x_pred[4,5]-x_ref[5]) + Q_Mat[5,6]*(x_pred[4,6]-x_ref[6]) + Q_Mat[5,7]*(x_pred[4,7]-x_ref[7])) + (A_Mat[0,5]*lambda_costate[5,0] + A_Mat[1,5]*lambda_costate[5,1] + A_Mat[2,5]*lambda_costate[5,2] + A_Mat[3,5]*lambda_costate[5,3] + A_Mat[4,5]*lambda_costate[5,4] + A_Mat[5,5]*lambda_costate[5,5] + A_Mat[6,5]*lambda_costate[5,6] + A_Mat[7,5]*lambda_costate[5,7]);
lambda_costate[4,6] := 2.0*(Q_Mat[6,0]*(x_pred[4,0]-x_ref[0]) + Q_Mat[6,1]*(x_pred[4,1]-x_ref[1]) + Q_Mat[6,2]*(x_pred[4,2]-x_ref[2]) + Q_Mat[6,3]*(x_pred[4,3]-x_ref[3]) + Q_Mat[6,4]*(x_pred[4,4]-x_ref[4]) + Q_Mat[6,5]*(x_pred[4,5]-x_ref[5]) + Q_Mat[6,6]*(x_pred[4,6]-x_ref[6]) + Q_Mat[6,7]*(x_pred[4,7]-x_ref[7])) + (A_Mat[0,6]*lambda_costate[5,0] + A_Mat[1,6]*lambda_costate[5,1] + A_Mat[2,6]*lambda_costate[5,2] + A_Mat[3,6]*lambda_costate[5,3] + A_Mat[4,6]*lambda_costate[5,4] + A_Mat[5,6]*lambda_costate[5,5] + A_Mat[6,6]*lambda_costate[5,6] + A_Mat[7,6]*lambda_costate[5,7]);
lambda_costate[4,7] := 2.0*(Q_Mat[7,0]*(x_pred[4,0]-x_ref[0]) + Q_Mat[7,1]*(x_pred[4,1]-x_ref[1]) + Q_Mat[7,2]*(x_pred[4,2]-x_ref[2]) + Q_Mat[7,3]*(x_pred[4,3]-x_ref[3]) + Q_Mat[7,4]*(x_pred[4,4]-x_ref[4]) + Q_Mat[7,5]*(x_pred[4,5]-x_ref[5]) + Q_Mat[7,6]*(x_pred[4,6]-x_ref[6]) + Q_Mat[7,7]*(x_pred[4,7]-x_ref[7])) + (A_Mat[0,7]*lambda_costate[5,0] + A_Mat[1,7]*lambda_costate[5,1] + A_Mat[2,7]*lambda_costate[5,2] + A_Mat[3,7]*lambda_costate[5,3] + A_Mat[4,7]*lambda_costate[5,4] + A_Mat[5,7]*lambda_costate[5,5] + A_Mat[6,7]*lambda_costate[5,6] + A_Mat[7,7]*lambda_costate[5,7]);

(* Backward Costate & Control Gradient at Horizon Step k = 3 *)
grad_u[3,0] := 2.0*(R_Mat[0,0]*(u_pred[3,0]-u_ref[0]) + R_Mat[0,1]*(u_pred[3,1]-u_ref[1]) + R_Mat[0,2]*(u_pred[3,2]-u_ref[2]) + R_Mat[0,3]*(u_pred[3,3]-u_ref[3]) + R_Mat[0,4]*(u_pred[3,4]-u_ref[4]) + R_Mat[0,5]*(u_pred[3,5]-u_ref[5]) + R_Mat[0,6]*(u_pred[3,6]-u_ref[6]) + R_Mat[0,7]*(u_pred[3,7]-u_ref[7])) + (B_Mat[0,0]*lambda_costate[4,0] + B_Mat[1,0]*lambda_costate[4,1] + B_Mat[2,0]*lambda_costate[4,2] + B_Mat[3,0]*lambda_costate[4,3] + B_Mat[4,0]*lambda_costate[4,4] + B_Mat[5,0]*lambda_costate[4,5] + B_Mat[6,0]*lambda_costate[4,6] + B_Mat[7,0]*lambda_costate[4,7]);
grad_u[3,1] := 2.0*(R_Mat[1,0]*(u_pred[3,0]-u_ref[0]) + R_Mat[1,1]*(u_pred[3,1]-u_ref[1]) + R_Mat[1,2]*(u_pred[3,2]-u_ref[2]) + R_Mat[1,3]*(u_pred[3,3]-u_ref[3]) + R_Mat[1,4]*(u_pred[3,4]-u_ref[4]) + R_Mat[1,5]*(u_pred[3,5]-u_ref[5]) + R_Mat[1,6]*(u_pred[3,6]-u_ref[6]) + R_Mat[1,7]*(u_pred[3,7]-u_ref[7])) + (B_Mat[0,1]*lambda_costate[4,0] + B_Mat[1,1]*lambda_costate[4,1] + B_Mat[2,1]*lambda_costate[4,2] + B_Mat[3,1]*lambda_costate[4,3] + B_Mat[4,1]*lambda_costate[4,4] + B_Mat[5,1]*lambda_costate[4,5] + B_Mat[6,1]*lambda_costate[4,6] + B_Mat[7,1]*lambda_costate[4,7]);
grad_u[3,2] := 2.0*(R_Mat[2,0]*(u_pred[3,0]-u_ref[0]) + R_Mat[2,1]*(u_pred[3,1]-u_ref[1]) + R_Mat[2,2]*(u_pred[3,2]-u_ref[2]) + R_Mat[2,3]*(u_pred[3,3]-u_ref[3]) + R_Mat[2,4]*(u_pred[3,4]-u_ref[4]) + R_Mat[2,5]*(u_pred[3,5]-u_ref[5]) + R_Mat[2,6]*(u_pred[3,6]-u_ref[6]) + R_Mat[2,7]*(u_pred[3,7]-u_ref[7])) + (B_Mat[0,2]*lambda_costate[4,0] + B_Mat[1,2]*lambda_costate[4,1] + B_Mat[2,2]*lambda_costate[4,2] + B_Mat[3,2]*lambda_costate[4,3] + B_Mat[4,2]*lambda_costate[4,4] + B_Mat[5,2]*lambda_costate[4,5] + B_Mat[6,2]*lambda_costate[4,6] + B_Mat[7,2]*lambda_costate[4,7]);
grad_u[3,3] := 2.0*(R_Mat[3,0]*(u_pred[3,0]-u_ref[0]) + R_Mat[3,1]*(u_pred[3,1]-u_ref[1]) + R_Mat[3,2]*(u_pred[3,2]-u_ref[2]) + R_Mat[3,3]*(u_pred[3,3]-u_ref[3]) + R_Mat[3,4]*(u_pred[3,4]-u_ref[4]) + R_Mat[3,5]*(u_pred[3,5]-u_ref[5]) + R_Mat[3,6]*(u_pred[3,6]-u_ref[6]) + R_Mat[3,7]*(u_pred[3,7]-u_ref[7])) + (B_Mat[0,3]*lambda_costate[4,0] + B_Mat[1,3]*lambda_costate[4,1] + B_Mat[2,3]*lambda_costate[4,2] + B_Mat[3,3]*lambda_costate[4,3] + B_Mat[4,3]*lambda_costate[4,4] + B_Mat[5,3]*lambda_costate[4,5] + B_Mat[6,3]*lambda_costate[4,6] + B_Mat[7,3]*lambda_costate[4,7]);
grad_u[3,4] := 2.0*(R_Mat[4,0]*(u_pred[3,0]-u_ref[0]) + R_Mat[4,1]*(u_pred[3,1]-u_ref[1]) + R_Mat[4,2]*(u_pred[3,2]-u_ref[2]) + R_Mat[4,3]*(u_pred[3,3]-u_ref[3]) + R_Mat[4,4]*(u_pred[3,4]-u_ref[4]) + R_Mat[4,5]*(u_pred[3,5]-u_ref[5]) + R_Mat[4,6]*(u_pred[3,6]-u_ref[6]) + R_Mat[4,7]*(u_pred[3,7]-u_ref[7])) + (B_Mat[0,4]*lambda_costate[4,0] + B_Mat[1,4]*lambda_costate[4,1] + B_Mat[2,4]*lambda_costate[4,2] + B_Mat[3,4]*lambda_costate[4,3] + B_Mat[4,4]*lambda_costate[4,4] + B_Mat[5,4]*lambda_costate[4,5] + B_Mat[6,4]*lambda_costate[4,6] + B_Mat[7,4]*lambda_costate[4,7]);
grad_u[3,5] := 2.0*(R_Mat[5,0]*(u_pred[3,0]-u_ref[0]) + R_Mat[5,1]*(u_pred[3,1]-u_ref[1]) + R_Mat[5,2]*(u_pred[3,2]-u_ref[2]) + R_Mat[5,3]*(u_pred[3,3]-u_ref[3]) + R_Mat[5,4]*(u_pred[3,4]-u_ref[4]) + R_Mat[5,5]*(u_pred[3,5]-u_ref[5]) + R_Mat[5,6]*(u_pred[3,6]-u_ref[6]) + R_Mat[5,7]*(u_pred[3,7]-u_ref[7])) + (B_Mat[0,5]*lambda_costate[4,0] + B_Mat[1,5]*lambda_costate[4,1] + B_Mat[2,5]*lambda_costate[4,2] + B_Mat[3,5]*lambda_costate[4,3] + B_Mat[4,5]*lambda_costate[4,4] + B_Mat[5,5]*lambda_costate[4,5] + B_Mat[6,5]*lambda_costate[4,6] + B_Mat[7,5]*lambda_costate[4,7]);
grad_u[3,6] := 2.0*(R_Mat[6,0]*(u_pred[3,0]-u_ref[0]) + R_Mat[6,1]*(u_pred[3,1]-u_ref[1]) + R_Mat[6,2]*(u_pred[3,2]-u_ref[2]) + R_Mat[6,3]*(u_pred[3,3]-u_ref[3]) + R_Mat[6,4]*(u_pred[3,4]-u_ref[4]) + R_Mat[6,5]*(u_pred[3,5]-u_ref[5]) + R_Mat[6,6]*(u_pred[3,6]-u_ref[6]) + R_Mat[6,7]*(u_pred[3,7]-u_ref[7])) + (B_Mat[0,6]*lambda_costate[4,0] + B_Mat[1,6]*lambda_costate[4,1] + B_Mat[2,6]*lambda_costate[4,2] + B_Mat[3,6]*lambda_costate[4,3] + B_Mat[4,6]*lambda_costate[4,4] + B_Mat[5,6]*lambda_costate[4,5] + B_Mat[6,6]*lambda_costate[4,6] + B_Mat[7,6]*lambda_costate[4,7]);
grad_u[3,7] := 2.0*(R_Mat[7,0]*(u_pred[3,0]-u_ref[0]) + R_Mat[7,1]*(u_pred[3,1]-u_ref[1]) + R_Mat[7,2]*(u_pred[3,2]-u_ref[2]) + R_Mat[7,3]*(u_pred[3,3]-u_ref[3]) + R_Mat[7,4]*(u_pred[3,4]-u_ref[4]) + R_Mat[7,5]*(u_pred[3,5]-u_ref[5]) + R_Mat[7,6]*(u_pred[3,6]-u_ref[6]) + R_Mat[7,7]*(u_pred[3,7]-u_ref[7])) + (B_Mat[0,7]*lambda_costate[4,0] + B_Mat[1,7]*lambda_costate[4,1] + B_Mat[2,7]*lambda_costate[4,2] + B_Mat[3,7]*lambda_costate[4,3] + B_Mat[4,7]*lambda_costate[4,4] + B_Mat[5,7]*lambda_costate[4,5] + B_Mat[6,7]*lambda_costate[4,6] + B_Mat[7,7]*lambda_costate[4,7]);
lambda_costate[3,0] := 2.0*(Q_Mat[0,0]*(x_pred[3,0]-x_ref[0]) + Q_Mat[0,1]*(x_pred[3,1]-x_ref[1]) + Q_Mat[0,2]*(x_pred[3,2]-x_ref[2]) + Q_Mat[0,3]*(x_pred[3,3]-x_ref[3]) + Q_Mat[0,4]*(x_pred[3,4]-x_ref[4]) + Q_Mat[0,5]*(x_pred[3,5]-x_ref[5]) + Q_Mat[0,6]*(x_pred[3,6]-x_ref[6]) + Q_Mat[0,7]*(x_pred[3,7]-x_ref[7])) + (A_Mat[0,0]*lambda_costate[4,0] + A_Mat[1,0]*lambda_costate[4,1] + A_Mat[2,0]*lambda_costate[4,2] + A_Mat[3,0]*lambda_costate[4,3] + A_Mat[4,0]*lambda_costate[4,4] + A_Mat[5,0]*lambda_costate[4,5] + A_Mat[6,0]*lambda_costate[4,6] + A_Mat[7,0]*lambda_costate[4,7]);
lambda_costate[3,1] := 2.0*(Q_Mat[1,0]*(x_pred[3,0]-x_ref[0]) + Q_Mat[1,1]*(x_pred[3,1]-x_ref[1]) + Q_Mat[1,2]*(x_pred[3,2]-x_ref[2]) + Q_Mat[1,3]*(x_pred[3,3]-x_ref[3]) + Q_Mat[1,4]*(x_pred[3,4]-x_ref[4]) + Q_Mat[1,5]*(x_pred[3,5]-x_ref[5]) + Q_Mat[1,6]*(x_pred[3,6]-x_ref[6]) + Q_Mat[1,7]*(x_pred[3,7]-x_ref[7])) + (A_Mat[0,1]*lambda_costate[4,0] + A_Mat[1,1]*lambda_costate[4,1] + A_Mat[2,1]*lambda_costate[4,2] + A_Mat[3,1]*lambda_costate[4,3] + A_Mat[4,1]*lambda_costate[4,4] + A_Mat[5,1]*lambda_costate[4,5] + A_Mat[6,1]*lambda_costate[4,6] + A_Mat[7,1]*lambda_costate[4,7]);
lambda_costate[3,2] := 2.0*(Q_Mat[2,0]*(x_pred[3,0]-x_ref[0]) + Q_Mat[2,1]*(x_pred[3,1]-x_ref[1]) + Q_Mat[2,2]*(x_pred[3,2]-x_ref[2]) + Q_Mat[2,3]*(x_pred[3,3]-x_ref[3]) + Q_Mat[2,4]*(x_pred[3,4]-x_ref[4]) + Q_Mat[2,5]*(x_pred[3,5]-x_ref[5]) + Q_Mat[2,6]*(x_pred[3,6]-x_ref[6]) + Q_Mat[2,7]*(x_pred[3,7]-x_ref[7])) + (A_Mat[0,2]*lambda_costate[4,0] + A_Mat[1,2]*lambda_costate[4,1] + A_Mat[2,2]*lambda_costate[4,2] + A_Mat[3,2]*lambda_costate[4,3] + A_Mat[4,2]*lambda_costate[4,4] + A_Mat[5,2]*lambda_costate[4,5] + A_Mat[6,2]*lambda_costate[4,6] + A_Mat[7,2]*lambda_costate[4,7]);
lambda_costate[3,3] := 2.0*(Q_Mat[3,0]*(x_pred[3,0]-x_ref[0]) + Q_Mat[3,1]*(x_pred[3,1]-x_ref[1]) + Q_Mat[3,2]*(x_pred[3,2]-x_ref[2]) + Q_Mat[3,3]*(x_pred[3,3]-x_ref[3]) + Q_Mat[3,4]*(x_pred[3,4]-x_ref[4]) + Q_Mat[3,5]*(x_pred[3,5]-x_ref[5]) + Q_Mat[3,6]*(x_pred[3,6]-x_ref[6]) + Q_Mat[3,7]*(x_pred[3,7]-x_ref[7])) + (A_Mat[0,3]*lambda_costate[4,0] + A_Mat[1,3]*lambda_costate[4,1] + A_Mat[2,3]*lambda_costate[4,2] + A_Mat[3,3]*lambda_costate[4,3] + A_Mat[4,3]*lambda_costate[4,4] + A_Mat[5,3]*lambda_costate[4,5] + A_Mat[6,3]*lambda_costate[4,6] + A_Mat[7,3]*lambda_costate[4,7]);
lambda_costate[3,4] := 2.0*(Q_Mat[4,0]*(x_pred[3,0]-x_ref[0]) + Q_Mat[4,1]*(x_pred[3,1]-x_ref[1]) + Q_Mat[4,2]*(x_pred[3,2]-x_ref[2]) + Q_Mat[4,3]*(x_pred[3,3]-x_ref[3]) + Q_Mat[4,4]*(x_pred[3,4]-x_ref[4]) + Q_Mat[4,5]*(x_pred[3,5]-x_ref[5]) + Q_Mat[4,6]*(x_pred[3,6]-x_ref[6]) + Q_Mat[4,7]*(x_pred[3,7]-x_ref[7])) + (A_Mat[0,4]*lambda_costate[4,0] + A_Mat[1,4]*lambda_costate[4,1] + A_Mat[2,4]*lambda_costate[4,2] + A_Mat[3,4]*lambda_costate[4,3] + A_Mat[4,4]*lambda_costate[4,4] + A_Mat[5,4]*lambda_costate[4,5] + A_Mat[6,4]*lambda_costate[4,6] + A_Mat[7,4]*lambda_costate[4,7]);
lambda_costate[3,5] := 2.0*(Q_Mat[5,0]*(x_pred[3,0]-x_ref[0]) + Q_Mat[5,1]*(x_pred[3,1]-x_ref[1]) + Q_Mat[5,2]*(x_pred[3,2]-x_ref[2]) + Q_Mat[5,3]*(x_pred[3,3]-x_ref[3]) + Q_Mat[5,4]*(x_pred[3,4]-x_ref[4]) + Q_Mat[5,5]*(x_pred[3,5]-x_ref[5]) + Q_Mat[5,6]*(x_pred[3,6]-x_ref[6]) + Q_Mat[5,7]*(x_pred[3,7]-x_ref[7])) + (A_Mat[0,5]*lambda_costate[4,0] + A_Mat[1,5]*lambda_costate[4,1] + A_Mat[2,5]*lambda_costate[4,2] + A_Mat[3,5]*lambda_costate[4,3] + A_Mat[4,5]*lambda_costate[4,4] + A_Mat[5,5]*lambda_costate[4,5] + A_Mat[6,5]*lambda_costate[4,6] + A_Mat[7,5]*lambda_costate[4,7]);
lambda_costate[3,6] := 2.0*(Q_Mat[6,0]*(x_pred[3,0]-x_ref[0]) + Q_Mat[6,1]*(x_pred[3,1]-x_ref[1]) + Q_Mat[6,2]*(x_pred[3,2]-x_ref[2]) + Q_Mat[6,3]*(x_pred[3,3]-x_ref[3]) + Q_Mat[6,4]*(x_pred[3,4]-x_ref[4]) + Q_Mat[6,5]*(x_pred[3,5]-x_ref[5]) + Q_Mat[6,6]*(x_pred[3,6]-x_ref[6]) + Q_Mat[6,7]*(x_pred[3,7]-x_ref[7])) + (A_Mat[0,6]*lambda_costate[4,0] + A_Mat[1,6]*lambda_costate[4,1] + A_Mat[2,6]*lambda_costate[4,2] + A_Mat[3,6]*lambda_costate[4,3] + A_Mat[4,6]*lambda_costate[4,4] + A_Mat[5,6]*lambda_costate[4,5] + A_Mat[6,6]*lambda_costate[4,6] + A_Mat[7,6]*lambda_costate[4,7]);
lambda_costate[3,7] := 2.0*(Q_Mat[7,0]*(x_pred[3,0]-x_ref[0]) + Q_Mat[7,1]*(x_pred[3,1]-x_ref[1]) + Q_Mat[7,2]*(x_pred[3,2]-x_ref[2]) + Q_Mat[7,3]*(x_pred[3,3]-x_ref[3]) + Q_Mat[7,4]*(x_pred[3,4]-x_ref[4]) + Q_Mat[7,5]*(x_pred[3,5]-x_ref[5]) + Q_Mat[7,6]*(x_pred[3,6]-x_ref[6]) + Q_Mat[7,7]*(x_pred[3,7]-x_ref[7])) + (A_Mat[0,7]*lambda_costate[4,0] + A_Mat[1,7]*lambda_costate[4,1] + A_Mat[2,7]*lambda_costate[4,2] + A_Mat[3,7]*lambda_costate[4,3] + A_Mat[4,7]*lambda_costate[4,4] + A_Mat[5,7]*lambda_costate[4,5] + A_Mat[6,7]*lambda_costate[4,6] + A_Mat[7,7]*lambda_costate[4,7]);

(* Backward Costate & Control Gradient at Horizon Step k = 2 *)
grad_u[2,0] := 2.0*(R_Mat[0,0]*(u_pred[2,0]-u_ref[0]) + R_Mat[0,1]*(u_pred[2,1]-u_ref[1]) + R_Mat[0,2]*(u_pred[2,2]-u_ref[2]) + R_Mat[0,3]*(u_pred[2,3]-u_ref[3]) + R_Mat[0,4]*(u_pred[2,4]-u_ref[4]) + R_Mat[0,5]*(u_pred[2,5]-u_ref[5]) + R_Mat[0,6]*(u_pred[2,6]-u_ref[6]) + R_Mat[0,7]*(u_pred[2,7]-u_ref[7])) + (B_Mat[0,0]*lambda_costate[3,0] + B_Mat[1,0]*lambda_costate[3,1] + B_Mat[2,0]*lambda_costate[3,2] + B_Mat[3,0]*lambda_costate[3,3] + B_Mat[4,0]*lambda_costate[3,4] + B_Mat[5,0]*lambda_costate[3,5] + B_Mat[6,0]*lambda_costate[3,6] + B_Mat[7,0]*lambda_costate[3,7]);
grad_u[2,1] := 2.0*(R_Mat[1,0]*(u_pred[2,0]-u_ref[0]) + R_Mat[1,1]*(u_pred[2,1]-u_ref[1]) + R_Mat[1,2]*(u_pred[2,2]-u_ref[2]) + R_Mat[1,3]*(u_pred[2,3]-u_ref[3]) + R_Mat[1,4]*(u_pred[2,4]-u_ref[4]) + R_Mat[1,5]*(u_pred[2,5]-u_ref[5]) + R_Mat[1,6]*(u_pred[2,6]-u_ref[6]) + R_Mat[1,7]*(u_pred[2,7]-u_ref[7])) + (B_Mat[0,1]*lambda_costate[3,0] + B_Mat[1,1]*lambda_costate[3,1] + B_Mat[2,1]*lambda_costate[3,2] + B_Mat[3,1]*lambda_costate[3,3] + B_Mat[4,1]*lambda_costate[3,4] + B_Mat[5,1]*lambda_costate[3,5] + B_Mat[6,1]*lambda_costate[3,6] + B_Mat[7,1]*lambda_costate[3,7]);
grad_u[2,2] := 2.0*(R_Mat[2,0]*(u_pred[2,0]-u_ref[0]) + R_Mat[2,1]*(u_pred[2,1]-u_ref[1]) + R_Mat[2,2]*(u_pred[2,2]-u_ref[2]) + R_Mat[2,3]*(u_pred[2,3]-u_ref[3]) + R_Mat[2,4]*(u_pred[2,4]-u_ref[4]) + R_Mat[2,5]*(u_pred[2,5]-u_ref[5]) + R_Mat[2,6]*(u_pred[2,6]-u_ref[6]) + R_Mat[2,7]*(u_pred[2,7]-u_ref[7])) + (B_Mat[0,2]*lambda_costate[3,0] + B_Mat[1,2]*lambda_costate[3,1] + B_Mat[2,2]*lambda_costate[3,2] + B_Mat[3,2]*lambda_costate[3,3] + B_Mat[4,2]*lambda_costate[3,4] + B_Mat[5,2]*lambda_costate[3,5] + B_Mat[6,2]*lambda_costate[3,6] + B_Mat[7,2]*lambda_costate[3,7]);
grad_u[2,3] := 2.0*(R_Mat[3,0]*(u_pred[2,0]-u_ref[0]) + R_Mat[3,1]*(u_pred[2,1]-u_ref[1]) + R_Mat[3,2]*(u_pred[2,2]-u_ref[2]) + R_Mat[3,3]*(u_pred[2,3]-u_ref[3]) + R_Mat[3,4]*(u_pred[2,4]-u_ref[4]) + R_Mat[3,5]*(u_pred[2,5]-u_ref[5]) + R_Mat[3,6]*(u_pred[2,6]-u_ref[6]) + R_Mat[3,7]*(u_pred[2,7]-u_ref[7])) + (B_Mat[0,3]*lambda_costate[3,0] + B_Mat[1,3]*lambda_costate[3,1] + B_Mat[2,3]*lambda_costate[3,2] + B_Mat[3,3]*lambda_costate[3,3] + B_Mat[4,3]*lambda_costate[3,4] + B_Mat[5,3]*lambda_costate[3,5] + B_Mat[6,3]*lambda_costate[3,6] + B_Mat[7,3]*lambda_costate[3,7]);
grad_u[2,4] := 2.0*(R_Mat[4,0]*(u_pred[2,0]-u_ref[0]) + R_Mat[4,1]*(u_pred[2,1]-u_ref[1]) + R_Mat[4,2]*(u_pred[2,2]-u_ref[2]) + R_Mat[4,3]*(u_pred[2,3]-u_ref[3]) + R_Mat[4,4]*(u_pred[2,4]-u_ref[4]) + R_Mat[4,5]*(u_pred[2,5]-u_ref[5]) + R_Mat[4,6]*(u_pred[2,6]-u_ref[6]) + R_Mat[4,7]*(u_pred[2,7]-u_ref[7])) + (B_Mat[0,4]*lambda_costate[3,0] + B_Mat[1,4]*lambda_costate[3,1] + B_Mat[2,4]*lambda_costate[3,2] + B_Mat[3,4]*lambda_costate[3,3] + B_Mat[4,4]*lambda_costate[3,4] + B_Mat[5,4]*lambda_costate[3,5] + B_Mat[6,4]*lambda_costate[3,6] + B_Mat[7,4]*lambda_costate[3,7]);
grad_u[2,5] := 2.0*(R_Mat[5,0]*(u_pred[2,0]-u_ref[0]) + R_Mat[5,1]*(u_pred[2,1]-u_ref[1]) + R_Mat[5,2]*(u_pred[2,2]-u_ref[2]) + R_Mat[5,3]*(u_pred[2,3]-u_ref[3]) + R_Mat[5,4]*(u_pred[2,4]-u_ref[4]) + R_Mat[5,5]*(u_pred[2,5]-u_ref[5]) + R_Mat[5,6]*(u_pred[2,6]-u_ref[6]) + R_Mat[5,7]*(u_pred[2,7]-u_ref[7])) + (B_Mat[0,5]*lambda_costate[3,0] + B_Mat[1,5]*lambda_costate[3,1] + B_Mat[2,5]*lambda_costate[3,2] + B_Mat[3,5]*lambda_costate[3,3] + B_Mat[4,5]*lambda_costate[3,4] + B_Mat[5,5]*lambda_costate[3,5] + B_Mat[6,5]*lambda_costate[3,6] + B_Mat[7,5]*lambda_costate[3,7]);
grad_u[2,6] := 2.0*(R_Mat[6,0]*(u_pred[2,0]-u_ref[0]) + R_Mat[6,1]*(u_pred[2,1]-u_ref[1]) + R_Mat[6,2]*(u_pred[2,2]-u_ref[2]) + R_Mat[6,3]*(u_pred[2,3]-u_ref[3]) + R_Mat[6,4]*(u_pred[2,4]-u_ref[4]) + R_Mat[6,5]*(u_pred[2,5]-u_ref[5]) + R_Mat[6,6]*(u_pred[2,6]-u_ref[6]) + R_Mat[6,7]*(u_pred[2,7]-u_ref[7])) + (B_Mat[0,6]*lambda_costate[3,0] + B_Mat[1,6]*lambda_costate[3,1] + B_Mat[2,6]*lambda_costate[3,2] + B_Mat[3,6]*lambda_costate[3,3] + B_Mat[4,6]*lambda_costate[3,4] + B_Mat[5,6]*lambda_costate[3,5] + B_Mat[6,6]*lambda_costate[3,6] + B_Mat[7,6]*lambda_costate[3,7]);
grad_u[2,7] := 2.0*(R_Mat[7,0]*(u_pred[2,0]-u_ref[0]) + R_Mat[7,1]*(u_pred[2,1]-u_ref[1]) + R_Mat[7,2]*(u_pred[2,2]-u_ref[2]) + R_Mat[7,3]*(u_pred[2,3]-u_ref[3]) + R_Mat[7,4]*(u_pred[2,4]-u_ref[4]) + R_Mat[7,5]*(u_pred[2,5]-u_ref[5]) + R_Mat[7,6]*(u_pred[2,6]-u_ref[6]) + R_Mat[7,7]*(u_pred[2,7]-u_ref[7])) + (B_Mat[0,7]*lambda_costate[3,0] + B_Mat[1,7]*lambda_costate[3,1] + B_Mat[2,7]*lambda_costate[3,2] + B_Mat[3,7]*lambda_costate[3,3] + B_Mat[4,7]*lambda_costate[3,4] + B_Mat[5,7]*lambda_costate[3,5] + B_Mat[6,7]*lambda_costate[3,6] + B_Mat[7,7]*lambda_costate[3,7]);
lambda_costate[2,0] := 2.0*(Q_Mat[0,0]*(x_pred[2,0]-x_ref[0]) + Q_Mat[0,1]*(x_pred[2,1]-x_ref[1]) + Q_Mat[0,2]*(x_pred[2,2]-x_ref[2]) + Q_Mat[0,3]*(x_pred[2,3]-x_ref[3]) + Q_Mat[0,4]*(x_pred[2,4]-x_ref[4]) + Q_Mat[0,5]*(x_pred[2,5]-x_ref[5]) + Q_Mat[0,6]*(x_pred[2,6]-x_ref[6]) + Q_Mat[0,7]*(x_pred[2,7]-x_ref[7])) + (A_Mat[0,0]*lambda_costate[3,0] + A_Mat[1,0]*lambda_costate[3,1] + A_Mat[2,0]*lambda_costate[3,2] + A_Mat[3,0]*lambda_costate[3,3] + A_Mat[4,0]*lambda_costate[3,4] + A_Mat[5,0]*lambda_costate[3,5] + A_Mat[6,0]*lambda_costate[3,6] + A_Mat[7,0]*lambda_costate[3,7]);
lambda_costate[2,1] := 2.0*(Q_Mat[1,0]*(x_pred[2,0]-x_ref[0]) + Q_Mat[1,1]*(x_pred[2,1]-x_ref[1]) + Q_Mat[1,2]*(x_pred[2,2]-x_ref[2]) + Q_Mat[1,3]*(x_pred[2,3]-x_ref[3]) + Q_Mat[1,4]*(x_pred[2,4]-x_ref[4]) + Q_Mat[1,5]*(x_pred[2,5]-x_ref[5]) + Q_Mat[1,6]*(x_pred[2,6]-x_ref[6]) + Q_Mat[1,7]*(x_pred[2,7]-x_ref[7])) + (A_Mat[0,1]*lambda_costate[3,0] + A_Mat[1,1]*lambda_costate[3,1] + A_Mat[2,1]*lambda_costate[3,2] + A_Mat[3,1]*lambda_costate[3,3] + A_Mat[4,1]*lambda_costate[3,4] + A_Mat[5,1]*lambda_costate[3,5] + A_Mat[6,1]*lambda_costate[3,6] + A_Mat[7,1]*lambda_costate[3,7]);
lambda_costate[2,2] := 2.0*(Q_Mat[2,0]*(x_pred[2,0]-x_ref[0]) + Q_Mat[2,1]*(x_pred[2,1]-x_ref[1]) + Q_Mat[2,2]*(x_pred[2,2]-x_ref[2]) + Q_Mat[2,3]*(x_pred[2,3]-x_ref[3]) + Q_Mat[2,4]*(x_pred[2,4]-x_ref[4]) + Q_Mat[2,5]*(x_pred[2,5]-x_ref[5]) + Q_Mat[2,6]*(x_pred[2,6]-x_ref[6]) + Q_Mat[2,7]*(x_pred[2,7]-x_ref[7])) + (A_Mat[0,2]*lambda_costate[3,0] + A_Mat[1,2]*lambda_costate[3,1] + A_Mat[2,2]*lambda_costate[3,2] + A_Mat[3,2]*lambda_costate[3,3] + A_Mat[4,2]*lambda_costate[3,4] + A_Mat[5,2]*lambda_costate[3,5] + A_Mat[6,2]*lambda_costate[3,6] + A_Mat[7,2]*lambda_costate[3,7]);
lambda_costate[2,3] := 2.0*(Q_Mat[3,0]*(x_pred[2,0]-x_ref[0]) + Q_Mat[3,1]*(x_pred[2,1]-x_ref[1]) + Q_Mat[3,2]*(x_pred[2,2]-x_ref[2]) + Q_Mat[3,3]*(x_pred[2,3]-x_ref[3]) + Q_Mat[3,4]*(x_pred[2,4]-x_ref[4]) + Q_Mat[3,5]*(x_pred[2,5]-x_ref[5]) + Q_Mat[3,6]*(x_pred[2,6]-x_ref[6]) + Q_Mat[3,7]*(x_pred[2,7]-x_ref[7])) + (A_Mat[0,3]*lambda_costate[3,0] + A_Mat[1,3]*lambda_costate[3,1] + A_Mat[2,3]*lambda_costate[3,2] + A_Mat[3,3]*lambda_costate[3,3] + A_Mat[4,3]*lambda_costate[3,4] + A_Mat[5,3]*lambda_costate[3,5] + A_Mat[6,3]*lambda_costate[3,6] + A_Mat[7,3]*lambda_costate[3,7]);
lambda_costate[2,4] := 2.0*(Q_Mat[4,0]*(x_pred[2,0]-x_ref[0]) + Q_Mat[4,1]*(x_pred[2,1]-x_ref[1]) + Q_Mat[4,2]*(x_pred[2,2]-x_ref[2]) + Q_Mat[4,3]*(x_pred[2,3]-x_ref[3]) + Q_Mat[4,4]*(x_pred[2,4]-x_ref[4]) + Q_Mat[4,5]*(x_pred[2,5]-x_ref[5]) + Q_Mat[4,6]*(x_pred[2,6]-x_ref[6]) + Q_Mat[4,7]*(x_pred[2,7]-x_ref[7])) + (A_Mat[0,4]*lambda_costate[3,0] + A_Mat[1,4]*lambda_costate[3,1] + A_Mat[2,4]*lambda_costate[3,2] + A_Mat[3,4]*lambda_costate[3,3] + A_Mat[4,4]*lambda_costate[3,4] + A_Mat[5,4]*lambda_costate[3,5] + A_Mat[6,4]*lambda_costate[3,6] + A_Mat[7,4]*lambda_costate[3,7]);
lambda_costate[2,5] := 2.0*(Q_Mat[5,0]*(x_pred[2,0]-x_ref[0]) + Q_Mat[5,1]*(x_pred[2,1]-x_ref[1]) + Q_Mat[5,2]*(x_pred[2,2]-x_ref[2]) + Q_Mat[5,3]*(x_pred[2,3]-x_ref[3]) + Q_Mat[5,4]*(x_pred[2,4]-x_ref[4]) + Q_Mat[5,5]*(x_pred[2,5]-x_ref[5]) + Q_Mat[5,6]*(x_pred[2,6]-x_ref[6]) + Q_Mat[5,7]*(x_pred[2,7]-x_ref[7])) + (A_Mat[0,5]*lambda_costate[3,0] + A_Mat[1,5]*lambda_costate[3,1] + A_Mat[2,5]*lambda_costate[3,2] + A_Mat[3,5]*lambda_costate[3,3] + A_Mat[4,5]*lambda_costate[3,4] + A_Mat[5,5]*lambda_costate[3,5] + A_Mat[6,5]*lambda_costate[3,6] + A_Mat[7,5]*lambda_costate[3,7]);
lambda_costate[2,6] := 2.0*(Q_Mat[6,0]*(x_pred[2,0]-x_ref[0]) + Q_Mat[6,1]*(x_pred[2,1]-x_ref[1]) + Q_Mat[6,2]*(x_pred[2,2]-x_ref[2]) + Q_Mat[6,3]*(x_pred[2,3]-x_ref[3]) + Q_Mat[6,4]*(x_pred[2,4]-x_ref[4]) + Q_Mat[6,5]*(x_pred[2,5]-x_ref[5]) + Q_Mat[6,6]*(x_pred[2,6]-x_ref[6]) + Q_Mat[6,7]*(x_pred[2,7]-x_ref[7])) + (A_Mat[0,6]*lambda_costate[3,0] + A_Mat[1,6]*lambda_costate[3,1] + A_Mat[2,6]*lambda_costate[3,2] + A_Mat[3,6]*lambda_costate[3,3] + A_Mat[4,6]*lambda_costate[3,4] + A_Mat[5,6]*lambda_costate[3,5] + A_Mat[6,6]*lambda_costate[3,6] + A_Mat[7,6]*lambda_costate[3,7]);
lambda_costate[2,7] := 2.0*(Q_Mat[7,0]*(x_pred[2,0]-x_ref[0]) + Q_Mat[7,1]*(x_pred[2,1]-x_ref[1]) + Q_Mat[7,2]*(x_pred[2,2]-x_ref[2]) + Q_Mat[7,3]*(x_pred[2,3]-x_ref[3]) + Q_Mat[7,4]*(x_pred[2,4]-x_ref[4]) + Q_Mat[7,5]*(x_pred[2,5]-x_ref[5]) + Q_Mat[7,6]*(x_pred[2,6]-x_ref[6]) + Q_Mat[7,7]*(x_pred[2,7]-x_ref[7])) + (A_Mat[0,7]*lambda_costate[3,0] + A_Mat[1,7]*lambda_costate[3,1] + A_Mat[2,7]*lambda_costate[3,2] + A_Mat[3,7]*lambda_costate[3,3] + A_Mat[4,7]*lambda_costate[3,4] + A_Mat[5,7]*lambda_costate[3,5] + A_Mat[6,7]*lambda_costate[3,6] + A_Mat[7,7]*lambda_costate[3,7]);

(* Backward Costate & Control Gradient at Horizon Step k = 1 *)
grad_u[1,0] := 2.0*(R_Mat[0,0]*(u_pred[1,0]-u_ref[0]) + R_Mat[0,1]*(u_pred[1,1]-u_ref[1]) + R_Mat[0,2]*(u_pred[1,2]-u_ref[2]) + R_Mat[0,3]*(u_pred[1,3]-u_ref[3]) + R_Mat[0,4]*(u_pred[1,4]-u_ref[4]) + R_Mat[0,5]*(u_pred[1,5]-u_ref[5]) + R_Mat[0,6]*(u_pred[1,6]-u_ref[6]) + R_Mat[0,7]*(u_pred[1,7]-u_ref[7])) + (B_Mat[0,0]*lambda_costate[2,0] + B_Mat[1,0]*lambda_costate[2,1] + B_Mat[2,0]*lambda_costate[2,2] + B_Mat[3,0]*lambda_costate[2,3] + B_Mat[4,0]*lambda_costate[2,4] + B_Mat[5,0]*lambda_costate[2,5] + B_Mat[6,0]*lambda_costate[2,6] + B_Mat[7,0]*lambda_costate[2,7]);
grad_u[1,1] := 2.0*(R_Mat[1,0]*(u_pred[1,0]-u_ref[0]) + R_Mat[1,1]*(u_pred[1,1]-u_ref[1]) + R_Mat[1,2]*(u_pred[1,2]-u_ref[2]) + R_Mat[1,3]*(u_pred[1,3]-u_ref[3]) + R_Mat[1,4]*(u_pred[1,4]-u_ref[4]) + R_Mat[1,5]*(u_pred[1,5]-u_ref[5]) + R_Mat[1,6]*(u_pred[1,6]-u_ref[6]) + R_Mat[1,7]*(u_pred[1,7]-u_ref[7])) + (B_Mat[0,1]*lambda_costate[2,0] + B_Mat[1,1]*lambda_costate[2,1] + B_Mat[2,1]*lambda_costate[2,2] + B_Mat[3,1]*lambda_costate[2,3] + B_Mat[4,1]*lambda_costate[2,4] + B_Mat[5,1]*lambda_costate[2,5] + B_Mat[6,1]*lambda_costate[2,6] + B_Mat[7,1]*lambda_costate[2,7]);
grad_u[1,2] := 2.0*(R_Mat[2,0]*(u_pred[1,0]-u_ref[0]) + R_Mat[2,1]*(u_pred[1,1]-u_ref[1]) + R_Mat[2,2]*(u_pred[1,2]-u_ref[2]) + R_Mat[2,3]*(u_pred[1,3]-u_ref[3]) + R_Mat[2,4]*(u_pred[1,4]-u_ref[4]) + R_Mat[2,5]*(u_pred[1,5]-u_ref[5]) + R_Mat[2,6]*(u_pred[1,6]-u_ref[6]) + R_Mat[2,7]*(u_pred[1,7]-u_ref[7])) + (B_Mat[0,2]*lambda_costate[2,0] + B_Mat[1,2]*lambda_costate[2,1] + B_Mat[2,2]*lambda_costate[2,2] + B_Mat[3,2]*lambda_costate[2,3] + B_Mat[4,2]*lambda_costate[2,4] + B_Mat[5,2]*lambda_costate[2,5] + B_Mat[6,2]*lambda_costate[2,6] + B_Mat[7,2]*lambda_costate[2,7]);
grad_u[1,3] := 2.0*(R_Mat[3,0]*(u_pred[1,0]-u_ref[0]) + R_Mat[3,1]*(u_pred[1,1]-u_ref[1]) + R_Mat[3,2]*(u_pred[1,2]-u_ref[2]) + R_Mat[3,3]*(u_pred[1,3]-u_ref[3]) + R_Mat[3,4]*(u_pred[1,4]-u_ref[4]) + R_Mat[3,5]*(u_pred[1,5]-u_ref[5]) + R_Mat[3,6]*(u_pred[1,6]-u_ref[6]) + R_Mat[3,7]*(u_pred[1,7]-u_ref[7])) + (B_Mat[0,3]*lambda_costate[2,0] + B_Mat[1,3]*lambda_costate[2,1] + B_Mat[2,3]*lambda_costate[2,2] + B_Mat[3,3]*lambda_costate[2,3] + B_Mat[4,3]*lambda_costate[2,4] + B_Mat[5,3]*lambda_costate[2,5] + B_Mat[6,3]*lambda_costate[2,6] + B_Mat[7,3]*lambda_costate[2,7]);
grad_u[1,4] := 2.0*(R_Mat[4,0]*(u_pred[1,0]-u_ref[0]) + R_Mat[4,1]*(u_pred[1,1]-u_ref[1]) + R_Mat[4,2]*(u_pred[1,2]-u_ref[2]) + R_Mat[4,3]*(u_pred[1,3]-u_ref[3]) + R_Mat[4,4]*(u_pred[1,4]-u_ref[4]) + R_Mat[4,5]*(u_pred[1,5]-u_ref[5]) + R_Mat[4,6]*(u_pred[1,6]-u_ref[6]) + R_Mat[4,7]*(u_pred[1,7]-u_ref[7])) + (B_Mat[0,4]*lambda_costate[2,0] + B_Mat[1,4]*lambda_costate[2,1] + B_Mat[2,4]*lambda_costate[2,2] + B_Mat[3,4]*lambda_costate[2,3] + B_Mat[4,4]*lambda_costate[2,4] + B_Mat[5,4]*lambda_costate[2,5] + B_Mat[6,4]*lambda_costate[2,6] + B_Mat[7,4]*lambda_costate[2,7]);
grad_u[1,5] := 2.0*(R_Mat[5,0]*(u_pred[1,0]-u_ref[0]) + R_Mat[5,1]*(u_pred[1,1]-u_ref[1]) + R_Mat[5,2]*(u_pred[1,2]-u_ref[2]) + R_Mat[5,3]*(u_pred[1,3]-u_ref[3]) + R_Mat[5,4]*(u_pred[1,4]-u_ref[4]) + R_Mat[5,5]*(u_pred[1,5]-u_ref[5]) + R_Mat[5,6]*(u_pred[1,6]-u_ref[6]) + R_Mat[5,7]*(u_pred[1,7]-u_ref[7])) + (B_Mat[0,5]*lambda_costate[2,0] + B_Mat[1,5]*lambda_costate[2,1] + B_Mat[2,5]*lambda_costate[2,2] + B_Mat[3,5]*lambda_costate[2,3] + B_Mat[4,5]*lambda_costate[2,4] + B_Mat[5,5]*lambda_costate[2,5] + B_Mat[6,5]*lambda_costate[2,6] + B_Mat[7,5]*lambda_costate[2,7]);
grad_u[1,6] := 2.0*(R_Mat[6,0]*(u_pred[1,0]-u_ref[0]) + R_Mat[6,1]*(u_pred[1,1]-u_ref[1]) + R_Mat[6,2]*(u_pred[1,2]-u_ref[2]) + R_Mat[6,3]*(u_pred[1,3]-u_ref[3]) + R_Mat[6,4]*(u_pred[1,4]-u_ref[4]) + R_Mat[6,5]*(u_pred[1,5]-u_ref[5]) + R_Mat[6,6]*(u_pred[1,6]-u_ref[6]) + R_Mat[6,7]*(u_pred[1,7]-u_ref[7])) + (B_Mat[0,6]*lambda_costate[2,0] + B_Mat[1,6]*lambda_costate[2,1] + B_Mat[2,6]*lambda_costate[2,2] + B_Mat[3,6]*lambda_costate[2,3] + B_Mat[4,6]*lambda_costate[2,4] + B_Mat[5,6]*lambda_costate[2,5] + B_Mat[6,6]*lambda_costate[2,6] + B_Mat[7,6]*lambda_costate[2,7]);
grad_u[1,7] := 2.0*(R_Mat[7,0]*(u_pred[1,0]-u_ref[0]) + R_Mat[7,1]*(u_pred[1,1]-u_ref[1]) + R_Mat[7,2]*(u_pred[1,2]-u_ref[2]) + R_Mat[7,3]*(u_pred[1,3]-u_ref[3]) + R_Mat[7,4]*(u_pred[1,4]-u_ref[4]) + R_Mat[7,5]*(u_pred[1,5]-u_ref[5]) + R_Mat[7,6]*(u_pred[1,6]-u_ref[6]) + R_Mat[7,7]*(u_pred[1,7]-u_ref[7])) + (B_Mat[0,7]*lambda_costate[2,0] + B_Mat[1,7]*lambda_costate[2,1] + B_Mat[2,7]*lambda_costate[2,2] + B_Mat[3,7]*lambda_costate[2,3] + B_Mat[4,7]*lambda_costate[2,4] + B_Mat[5,7]*lambda_costate[2,5] + B_Mat[6,7]*lambda_costate[2,6] + B_Mat[7,7]*lambda_costate[2,7]);
lambda_costate[1,0] := 2.0*(Q_Mat[0,0]*(x_pred[1,0]-x_ref[0]) + Q_Mat[0,1]*(x_pred[1,1]-x_ref[1]) + Q_Mat[0,2]*(x_pred[1,2]-x_ref[2]) + Q_Mat[0,3]*(x_pred[1,3]-x_ref[3]) + Q_Mat[0,4]*(x_pred[1,4]-x_ref[4]) + Q_Mat[0,5]*(x_pred[1,5]-x_ref[5]) + Q_Mat[0,6]*(x_pred[1,6]-x_ref[6]) + Q_Mat[0,7]*(x_pred[1,7]-x_ref[7])) + (A_Mat[0,0]*lambda_costate[2,0] + A_Mat[1,0]*lambda_costate[2,1] + A_Mat[2,0]*lambda_costate[2,2] + A_Mat[3,0]*lambda_costate[2,3] + A_Mat[4,0]*lambda_costate[2,4] + A_Mat[5,0]*lambda_costate[2,5] + A_Mat[6,0]*lambda_costate[2,6] + A_Mat[7,0]*lambda_costate[2,7]);
lambda_costate[1,1] := 2.0*(Q_Mat[1,0]*(x_pred[1,0]-x_ref[0]) + Q_Mat[1,1]*(x_pred[1,1]-x_ref[1]) + Q_Mat[1,2]*(x_pred[1,2]-x_ref[2]) + Q_Mat[1,3]*(x_pred[1,3]-x_ref[3]) + Q_Mat[1,4]*(x_pred[1,4]-x_ref[4]) + Q_Mat[1,5]*(x_pred[1,5]-x_ref[5]) + Q_Mat[1,6]*(x_pred[1,6]-x_ref[6]) + Q_Mat[1,7]*(x_pred[1,7]-x_ref[7])) + (A_Mat[0,1]*lambda_costate[2,0] + A_Mat[1,1]*lambda_costate[2,1] + A_Mat[2,1]*lambda_costate[2,2] + A_Mat[3,1]*lambda_costate[2,3] + A_Mat[4,1]*lambda_costate[2,4] + A_Mat[5,1]*lambda_costate[2,5] + A_Mat[6,1]*lambda_costate[2,6] + A_Mat[7,1]*lambda_costate[2,7]);
lambda_costate[1,2] := 2.0*(Q_Mat[2,0]*(x_pred[1,0]-x_ref[0]) + Q_Mat[2,1]*(x_pred[1,1]-x_ref[1]) + Q_Mat[2,2]*(x_pred[1,2]-x_ref[2]) + Q_Mat[2,3]*(x_pred[1,3]-x_ref[3]) + Q_Mat[2,4]*(x_pred[1,4]-x_ref[4]) + Q_Mat[2,5]*(x_pred[1,5]-x_ref[5]) + Q_Mat[2,6]*(x_pred[1,6]-x_ref[6]) + Q_Mat[2,7]*(x_pred[1,7]-x_ref[7])) + (A_Mat[0,2]*lambda_costate[2,0] + A_Mat[1,2]*lambda_costate[2,1] + A_Mat[2,2]*lambda_costate[2,2] + A_Mat[3,2]*lambda_costate[2,3] + A_Mat[4,2]*lambda_costate[2,4] + A_Mat[5,2]*lambda_costate[2,5] + A_Mat[6,2]*lambda_costate[2,6] + A_Mat[7,2]*lambda_costate[2,7]);
lambda_costate[1,3] := 2.0*(Q_Mat[3,0]*(x_pred[1,0]-x_ref[0]) + Q_Mat[3,1]*(x_pred[1,1]-x_ref[1]) + Q_Mat[3,2]*(x_pred[1,2]-x_ref[2]) + Q_Mat[3,3]*(x_pred[1,3]-x_ref[3]) + Q_Mat[3,4]*(x_pred[1,4]-x_ref[4]) + Q_Mat[3,5]*(x_pred[1,5]-x_ref[5]) + Q_Mat[3,6]*(x_pred[1,6]-x_ref[6]) + Q_Mat[3,7]*(x_pred[1,7]-x_ref[7])) + (A_Mat[0,3]*lambda_costate[2,0] + A_Mat[1,3]*lambda_costate[2,1] + A_Mat[2,3]*lambda_costate[2,2] + A_Mat[3,3]*lambda_costate[2,3] + A_Mat[4,3]*lambda_costate[2,4] + A_Mat[5,3]*lambda_costate[2,5] + A_Mat[6,3]*lambda_costate[2,6] + A_Mat[7,3]*lambda_costate[2,7]);
lambda_costate[1,4] := 2.0*(Q_Mat[4,0]*(x_pred[1,0]-x_ref[0]) + Q_Mat[4,1]*(x_pred[1,1]-x_ref[1]) + Q_Mat[4,2]*(x_pred[1,2]-x_ref[2]) + Q_Mat[4,3]*(x_pred[1,3]-x_ref[3]) + Q_Mat[4,4]*(x_pred[1,4]-x_ref[4]) + Q_Mat[4,5]*(x_pred[1,5]-x_ref[5]) + Q_Mat[4,6]*(x_pred[1,6]-x_ref[6]) + Q_Mat[4,7]*(x_pred[1,7]-x_ref[7])) + (A_Mat[0,4]*lambda_costate[2,0] + A_Mat[1,4]*lambda_costate[2,1] + A_Mat[2,4]*lambda_costate[2,2] + A_Mat[3,4]*lambda_costate[2,3] + A_Mat[4,4]*lambda_costate[2,4] + A_Mat[5,4]*lambda_costate[2,5] + A_Mat[6,4]*lambda_costate[2,6] + A_Mat[7,4]*lambda_costate[2,7]);
lambda_costate[1,5] := 2.0*(Q_Mat[5,0]*(x_pred[1,0]-x_ref[0]) + Q_Mat[5,1]*(x_pred[1,1]-x_ref[1]) + Q_Mat[5,2]*(x_pred[1,2]-x_ref[2]) + Q_Mat[5,3]*(x_pred[1,3]-x_ref[3]) + Q_Mat[5,4]*(x_pred[1,4]-x_ref[4]) + Q_Mat[5,5]*(x_pred[1,5]-x_ref[5]) + Q_Mat[5,6]*(x_pred[1,6]-x_ref[6]) + Q_Mat[5,7]*(x_pred[1,7]-x_ref[7])) + (A_Mat[0,5]*lambda_costate[2,0] + A_Mat[1,5]*lambda_costate[2,1] + A_Mat[2,5]*lambda_costate[2,2] + A_Mat[3,5]*lambda_costate[2,3] + A_Mat[4,5]*lambda_costate[2,4] + A_Mat[5,5]*lambda_costate[2,5] + A_Mat[6,5]*lambda_costate[2,6] + A_Mat[7,5]*lambda_costate[2,7]);
lambda_costate[1,6] := 2.0*(Q_Mat[6,0]*(x_pred[1,0]-x_ref[0]) + Q_Mat[6,1]*(x_pred[1,1]-x_ref[1]) + Q_Mat[6,2]*(x_pred[1,2]-x_ref[2]) + Q_Mat[6,3]*(x_pred[1,3]-x_ref[3]) + Q_Mat[6,4]*(x_pred[1,4]-x_ref[4]) + Q_Mat[6,5]*(x_pred[1,5]-x_ref[5]) + Q_Mat[6,6]*(x_pred[1,6]-x_ref[6]) + Q_Mat[6,7]*(x_pred[1,7]-x_ref[7])) + (A_Mat[0,6]*lambda_costate[2,0] + A_Mat[1,6]*lambda_costate[2,1] + A_Mat[2,6]*lambda_costate[2,2] + A_Mat[3,6]*lambda_costate[2,3] + A_Mat[4,6]*lambda_costate[2,4] + A_Mat[5,6]*lambda_costate[2,5] + A_Mat[6,6]*lambda_costate[2,6] + A_Mat[7,6]*lambda_costate[2,7]);
lambda_costate[1,7] := 2.0*(Q_Mat[7,0]*(x_pred[1,0]-x_ref[0]) + Q_Mat[7,1]*(x_pred[1,1]-x_ref[1]) + Q_Mat[7,2]*(x_pred[1,2]-x_ref[2]) + Q_Mat[7,3]*(x_pred[1,3]-x_ref[3]) + Q_Mat[7,4]*(x_pred[1,4]-x_ref[4]) + Q_Mat[7,5]*(x_pred[1,5]-x_ref[5]) + Q_Mat[7,6]*(x_pred[1,6]-x_ref[6]) + Q_Mat[7,7]*(x_pred[1,7]-x_ref[7])) + (A_Mat[0,7]*lambda_costate[2,0] + A_Mat[1,7]*lambda_costate[2,1] + A_Mat[2,7]*lambda_costate[2,2] + A_Mat[3,7]*lambda_costate[2,3] + A_Mat[4,7]*lambda_costate[2,4] + A_Mat[5,7]*lambda_costate[2,5] + A_Mat[6,7]*lambda_costate[2,6] + A_Mat[7,7]*lambda_costate[2,7]);

(* Backward Costate & Control Gradient at Horizon Step k = 0 *)
grad_u[0,0] := 2.0*(R_Mat[0,0]*(u_pred[0,0]-u_ref[0]) + R_Mat[0,1]*(u_pred[0,1]-u_ref[1]) + R_Mat[0,2]*(u_pred[0,2]-u_ref[2]) + R_Mat[0,3]*(u_pred[0,3]-u_ref[3]) + R_Mat[0,4]*(u_pred[0,4]-u_ref[4]) + R_Mat[0,5]*(u_pred[0,5]-u_ref[5]) + R_Mat[0,6]*(u_pred[0,6]-u_ref[6]) + R_Mat[0,7]*(u_pred[0,7]-u_ref[7])) + (B_Mat[0,0]*lambda_costate[1,0] + B_Mat[1,0]*lambda_costate[1,1] + B_Mat[2,0]*lambda_costate[1,2] + B_Mat[3,0]*lambda_costate[1,3] + B_Mat[4,0]*lambda_costate[1,4] + B_Mat[5,0]*lambda_costate[1,5] + B_Mat[6,0]*lambda_costate[1,6] + B_Mat[7,0]*lambda_costate[1,7]);
grad_u[0,1] := 2.0*(R_Mat[1,0]*(u_pred[0,0]-u_ref[0]) + R_Mat[1,1]*(u_pred[0,1]-u_ref[1]) + R_Mat[1,2]*(u_pred[0,2]-u_ref[2]) + R_Mat[1,3]*(u_pred[0,3]-u_ref[3]) + R_Mat[1,4]*(u_pred[0,4]-u_ref[4]) + R_Mat[1,5]*(u_pred[0,5]-u_ref[5]) + R_Mat[1,6]*(u_pred[0,6]-u_ref[6]) + R_Mat[1,7]*(u_pred[0,7]-u_ref[7])) + (B_Mat[0,1]*lambda_costate[1,0] + B_Mat[1,1]*lambda_costate[1,1] + B_Mat[2,1]*lambda_costate[1,2] + B_Mat[3,1]*lambda_costate[1,3] + B_Mat[4,1]*lambda_costate[1,4] + B_Mat[5,1]*lambda_costate[1,5] + B_Mat[6,1]*lambda_costate[1,6] + B_Mat[7,1]*lambda_costate[1,7]);
grad_u[0,2] := 2.0*(R_Mat[2,0]*(u_pred[0,0]-u_ref[0]) + R_Mat[2,1]*(u_pred[0,1]-u_ref[1]) + R_Mat[2,2]*(u_pred[0,2]-u_ref[2]) + R_Mat[2,3]*(u_pred[0,3]-u_ref[3]) + R_Mat[2,4]*(u_pred[0,4]-u_ref[4]) + R_Mat[2,5]*(u_pred[0,5]-u_ref[5]) + R_Mat[2,6]*(u_pred[0,6]-u_ref[6]) + R_Mat[2,7]*(u_pred[0,7]-u_ref[7])) + (B_Mat[0,2]*lambda_costate[1,0] + B_Mat[1,2]*lambda_costate[1,1] + B_Mat[2,2]*lambda_costate[1,2] + B_Mat[3,2]*lambda_costate[1,3] + B_Mat[4,2]*lambda_costate[1,4] + B_Mat[5,2]*lambda_costate[1,5] + B_Mat[6,2]*lambda_costate[1,6] + B_Mat[7,2]*lambda_costate[1,7]);
grad_u[0,3] := 2.0*(R_Mat[3,0]*(u_pred[0,0]-u_ref[0]) + R_Mat[3,1]*(u_pred[0,1]-u_ref[1]) + R_Mat[3,2]*(u_pred[0,2]-u_ref[2]) + R_Mat[3,3]*(u_pred[0,3]-u_ref[3]) + R_Mat[3,4]*(u_pred[0,4]-u_ref[4]) + R_Mat[3,5]*(u_pred[0,5]-u_ref[5]) + R_Mat[3,6]*(u_pred[0,6]-u_ref[6]) + R_Mat[3,7]*(u_pred[0,7]-u_ref[7])) + (B_Mat[0,3]*lambda_costate[1,0] + B_Mat[1,3]*lambda_costate[1,1] + B_Mat[2,3]*lambda_costate[1,2] + B_Mat[3,3]*lambda_costate[1,3] + B_Mat[4,3]*lambda_costate[1,4] + B_Mat[5,3]*lambda_costate[1,5] + B_Mat[6,3]*lambda_costate[1,6] + B_Mat[7,3]*lambda_costate[1,7]);
grad_u[0,4] := 2.0*(R_Mat[4,0]*(u_pred[0,0]-u_ref[0]) + R_Mat[4,1]*(u_pred[0,1]-u_ref[1]) + R_Mat[4,2]*(u_pred[0,2]-u_ref[2]) + R_Mat[4,3]*(u_pred[0,3]-u_ref[3]) + R_Mat[4,4]*(u_pred[0,4]-u_ref[4]) + R_Mat[4,5]*(u_pred[0,5]-u_ref[5]) + R_Mat[4,6]*(u_pred[0,6]-u_ref[6]) + R_Mat[4,7]*(u_pred[0,7]-u_ref[7])) + (B_Mat[0,4]*lambda_costate[1,0] + B_Mat[1,4]*lambda_costate[1,1] + B_Mat[2,4]*lambda_costate[1,2] + B_Mat[3,4]*lambda_costate[1,3] + B_Mat[4,4]*lambda_costate[1,4] + B_Mat[5,4]*lambda_costate[1,5] + B_Mat[6,4]*lambda_costate[1,6] + B_Mat[7,4]*lambda_costate[1,7]);
grad_u[0,5] := 2.0*(R_Mat[5,0]*(u_pred[0,0]-u_ref[0]) + R_Mat[5,1]*(u_pred[0,1]-u_ref[1]) + R_Mat[5,2]*(u_pred[0,2]-u_ref[2]) + R_Mat[5,3]*(u_pred[0,3]-u_ref[3]) + R_Mat[5,4]*(u_pred[0,4]-u_ref[4]) + R_Mat[5,5]*(u_pred[0,5]-u_ref[5]) + R_Mat[5,6]*(u_pred[0,6]-u_ref[6]) + R_Mat[5,7]*(u_pred[0,7]-u_ref[7])) + (B_Mat[0,5]*lambda_costate[1,0] + B_Mat[1,5]*lambda_costate[1,1] + B_Mat[2,5]*lambda_costate[1,2] + B_Mat[3,5]*lambda_costate[1,3] + B_Mat[4,5]*lambda_costate[1,4] + B_Mat[5,5]*lambda_costate[1,5] + B_Mat[6,5]*lambda_costate[1,6] + B_Mat[7,5]*lambda_costate[1,7]);
grad_u[0,6] := 2.0*(R_Mat[6,0]*(u_pred[0,0]-u_ref[0]) + R_Mat[6,1]*(u_pred[0,1]-u_ref[1]) + R_Mat[6,2]*(u_pred[0,2]-u_ref[2]) + R_Mat[6,3]*(u_pred[0,3]-u_ref[3]) + R_Mat[6,4]*(u_pred[0,4]-u_ref[4]) + R_Mat[6,5]*(u_pred[0,5]-u_ref[5]) + R_Mat[6,6]*(u_pred[0,6]-u_ref[6]) + R_Mat[6,7]*(u_pred[0,7]-u_ref[7])) + (B_Mat[0,6]*lambda_costate[1,0] + B_Mat[1,6]*lambda_costate[1,1] + B_Mat[2,6]*lambda_costate[1,2] + B_Mat[3,6]*lambda_costate[1,3] + B_Mat[4,6]*lambda_costate[1,4] + B_Mat[5,6]*lambda_costate[1,5] + B_Mat[6,6]*lambda_costate[1,6] + B_Mat[7,6]*lambda_costate[1,7]);
grad_u[0,7] := 2.0*(R_Mat[7,0]*(u_pred[0,0]-u_ref[0]) + R_Mat[7,1]*(u_pred[0,1]-u_ref[1]) + R_Mat[7,2]*(u_pred[0,2]-u_ref[2]) + R_Mat[7,3]*(u_pred[0,3]-u_ref[3]) + R_Mat[7,4]*(u_pred[0,4]-u_ref[4]) + R_Mat[7,5]*(u_pred[0,5]-u_ref[5]) + R_Mat[7,6]*(u_pred[0,6]-u_ref[6]) + R_Mat[7,7]*(u_pred[0,7]-u_ref[7])) + (B_Mat[0,7]*lambda_costate[1,0] + B_Mat[1,7]*lambda_costate[1,1] + B_Mat[2,7]*lambda_costate[1,2] + B_Mat[3,7]*lambda_costate[1,3] + B_Mat[4,7]*lambda_costate[1,4] + B_Mat[5,7]*lambda_costate[1,5] + B_Mat[6,7]*lambda_costate[1,6] + B_Mat[7,7]*lambda_costate[1,7]);

(* --- Phase 3D: Projected Gradient Descent Update, Box Projection & Slew Clamping --- *)
rMPC_GradNorm := 0.0;
rMPC_GradNorm := rMPC_GradNorm + (grad_u[0,0] * grad_u[0,0]);
u_pred[0,0] := LIMIT(u_min_lim[0], u_pred[0,0] - rMPC_StepSize * grad_u[0,0], u_max_lim[0]);
rMPC_GradNorm := rMPC_GradNorm + (grad_u[0,1] * grad_u[0,1]);
u_pred[0,1] := LIMIT(u_min_lim[1], u_pred[0,1] - rMPC_StepSize * grad_u[0,1], u_max_lim[1]);
rMPC_GradNorm := rMPC_GradNorm + (grad_u[0,2] * grad_u[0,2]);
u_pred[0,2] := LIMIT(u_min_lim[2], u_pred[0,2] - rMPC_StepSize * grad_u[0,2], u_max_lim[2]);
rMPC_GradNorm := rMPC_GradNorm + (grad_u[0,3] * grad_u[0,3]);
u_pred[0,3] := LIMIT(u_min_lim[3], u_pred[0,3] - rMPC_StepSize * grad_u[0,3], u_max_lim[3]);
rMPC_GradNorm := rMPC_GradNorm + (grad_u[0,4] * grad_u[0,4]);
u_pred[0,4] := LIMIT(u_min_lim[4], u_pred[0,4] - rMPC_StepSize * grad_u[0,4], u_max_lim[4]);
rMPC_GradNorm := rMPC_GradNorm + (grad_u[0,5] * grad_u[0,5]);
u_pred[0,5] := LIMIT(u_min_lim[5], u_pred[0,5] - rMPC_StepSize * grad_u[0,5], u_max_lim[5]);
rMPC_GradNorm := rMPC_GradNorm + (grad_u[0,6] * grad_u[0,6]);
u_pred[0,6] := LIMIT(u_min_lim[6], u_pred[0,6] - rMPC_StepSize * grad_u[0,6], u_max_lim[6]);
rMPC_GradNorm := rMPC_GradNorm + (grad_u[0,7] * grad_u[0,7]);
u_pred[0,7] := LIMIT(u_min_lim[7], u_pred[0,7] - rMPC_StepSize * grad_u[0,7], u_max_lim[7]);
rMPC_GradNorm := rMPC_GradNorm + (grad_u[1,0] * grad_u[1,0]);
u_pred[1,0] := LIMIT(u_min_lim[0], u_pred[1,0] - rMPC_StepSize * grad_u[1,0], u_max_lim[0]);
rMPC_GradNorm := rMPC_GradNorm + (grad_u[1,1] * grad_u[1,1]);
u_pred[1,1] := LIMIT(u_min_lim[1], u_pred[1,1] - rMPC_StepSize * grad_u[1,1], u_max_lim[1]);
rMPC_GradNorm := rMPC_GradNorm + (grad_u[1,2] * grad_u[1,2]);
u_pred[1,2] := LIMIT(u_min_lim[2], u_pred[1,2] - rMPC_StepSize * grad_u[1,2], u_max_lim[2]);
rMPC_GradNorm := rMPC_GradNorm + (grad_u[1,3] * grad_u[1,3]);
u_pred[1,3] := LIMIT(u_min_lim[3], u_pred[1,3] - rMPC_StepSize * grad_u[1,3], u_max_lim[3]);
rMPC_GradNorm := rMPC_GradNorm + (grad_u[1,4] * grad_u[1,4]);
u_pred[1,4] := LIMIT(u_min_lim[4], u_pred[1,4] - rMPC_StepSize * grad_u[1,4], u_max_lim[4]);
rMPC_GradNorm := rMPC_GradNorm + (grad_u[1,5] * grad_u[1,5]);
u_pred[1,5] := LIMIT(u_min_lim[5], u_pred[1,5] - rMPC_StepSize * grad_u[1,5], u_max_lim[5]);
rMPC_GradNorm := rMPC_GradNorm + (grad_u[1,6] * grad_u[1,6]);
u_pred[1,6] := LIMIT(u_min_lim[6], u_pred[1,6] - rMPC_StepSize * grad_u[1,6], u_max_lim[6]);
rMPC_GradNorm := rMPC_GradNorm + (grad_u[1,7] * grad_u[1,7]);
u_pred[1,7] := LIMIT(u_min_lim[7], u_pred[1,7] - rMPC_StepSize * grad_u[1,7], u_max_lim[7]);
rMPC_GradNorm := rMPC_GradNorm + (grad_u[2,0] * grad_u[2,0]);
u_pred[2,0] := LIMIT(u_min_lim[0], u_pred[2,0] - rMPC_StepSize * grad_u[2,0], u_max_lim[0]);
rMPC_GradNorm := rMPC_GradNorm + (grad_u[2,1] * grad_u[2,1]);
u_pred[2,1] := LIMIT(u_min_lim[1], u_pred[2,1] - rMPC_StepSize * grad_u[2,1], u_max_lim[1]);
rMPC_GradNorm := rMPC_GradNorm + (grad_u[2,2] * grad_u[2,2]);
u_pred[2,2] := LIMIT(u_min_lim[2], u_pred[2,2] - rMPC_StepSize * grad_u[2,2], u_max_lim[2]);
rMPC_GradNorm := rMPC_GradNorm + (grad_u[2,3] * grad_u[2,3]);
u_pred[2,3] := LIMIT(u_min_lim[3], u_pred[2,3] - rMPC_StepSize * grad_u[2,3], u_max_lim[3]);
rMPC_GradNorm := rMPC_GradNorm + (grad_u[2,4] * grad_u[2,4]);
u_pred[2,4] := LIMIT(u_min_lim[4], u_pred[2,4] - rMPC_StepSize * grad_u[2,4], u_max_lim[4]);
rMPC_GradNorm := rMPC_GradNorm + (grad_u[2,5] * grad_u[2,5]);
u_pred[2,5] := LIMIT(u_min_lim[5], u_pred[2,5] - rMPC_StepSize * grad_u[2,5], u_max_lim[5]);
rMPC_GradNorm := rMPC_GradNorm + (grad_u[2,6] * grad_u[2,6]);
u_pred[2,6] := LIMIT(u_min_lim[6], u_pred[2,6] - rMPC_StepSize * grad_u[2,6], u_max_lim[6]);
rMPC_GradNorm := rMPC_GradNorm + (grad_u[2,7] * grad_u[2,7]);
u_pred[2,7] := LIMIT(u_min_lim[7], u_pred[2,7] - rMPC_StepSize * grad_u[2,7], u_max_lim[7]);
rMPC_GradNorm := rMPC_GradNorm + (grad_u[3,0] * grad_u[3,0]);
u_pred[3,0] := LIMIT(u_min_lim[0], u_pred[3,0] - rMPC_StepSize * grad_u[3,0], u_max_lim[0]);
rMPC_GradNorm := rMPC_GradNorm + (grad_u[3,1] * grad_u[3,1]);
u_pred[3,1] := LIMIT(u_min_lim[1], u_pred[3,1] - rMPC_StepSize * grad_u[3,1], u_max_lim[1]);
rMPC_GradNorm := rMPC_GradNorm + (grad_u[3,2] * grad_u[3,2]);
u_pred[3,2] := LIMIT(u_min_lim[2], u_pred[3,2] - rMPC_StepSize * grad_u[3,2], u_max_lim[2]);
rMPC_GradNorm := rMPC_GradNorm + (grad_u[3,3] * grad_u[3,3]);
u_pred[3,3] := LIMIT(u_min_lim[3], u_pred[3,3] - rMPC_StepSize * grad_u[3,3], u_max_lim[3]);
rMPC_GradNorm := rMPC_GradNorm + (grad_u[3,4] * grad_u[3,4]);
u_pred[3,4] := LIMIT(u_min_lim[4], u_pred[3,4] - rMPC_StepSize * grad_u[3,4], u_max_lim[4]);
rMPC_GradNorm := rMPC_GradNorm + (grad_u[3,5] * grad_u[3,5]);
u_pred[3,5] := LIMIT(u_min_lim[5], u_pred[3,5] - rMPC_StepSize * grad_u[3,5], u_max_lim[5]);
rMPC_GradNorm := rMPC_GradNorm + (grad_u[3,6] * grad_u[3,6]);
u_pred[3,6] := LIMIT(u_min_lim[6], u_pred[3,6] - rMPC_StepSize * grad_u[3,6], u_max_lim[6]);
rMPC_GradNorm := rMPC_GradNorm + (grad_u[3,7] * grad_u[3,7]);
u_pred[3,7] := LIMIT(u_min_lim[7], u_pred[3,7] - rMPC_StepSize * grad_u[3,7], u_max_lim[7]);
rMPC_GradNorm := rMPC_GradNorm + (grad_u[4,0] * grad_u[4,0]);
u_pred[4,0] := LIMIT(u_min_lim[0], u_pred[4,0] - rMPC_StepSize * grad_u[4,0], u_max_lim[0]);
rMPC_GradNorm := rMPC_GradNorm + (grad_u[4,1] * grad_u[4,1]);
u_pred[4,1] := LIMIT(u_min_lim[1], u_pred[4,1] - rMPC_StepSize * grad_u[4,1], u_max_lim[1]);
rMPC_GradNorm := rMPC_GradNorm + (grad_u[4,2] * grad_u[4,2]);
u_pred[4,2] := LIMIT(u_min_lim[2], u_pred[4,2] - rMPC_StepSize * grad_u[4,2], u_max_lim[2]);
rMPC_GradNorm := rMPC_GradNorm + (grad_u[4,3] * grad_u[4,3]);
u_pred[4,3] := LIMIT(u_min_lim[3], u_pred[4,3] - rMPC_StepSize * grad_u[4,3], u_max_lim[3]);
rMPC_GradNorm := rMPC_GradNorm + (grad_u[4,4] * grad_u[4,4]);
u_pred[4,4] := LIMIT(u_min_lim[4], u_pred[4,4] - rMPC_StepSize * grad_u[4,4], u_max_lim[4]);
rMPC_GradNorm := rMPC_GradNorm + (grad_u[4,5] * grad_u[4,5]);
u_pred[4,5] := LIMIT(u_min_lim[5], u_pred[4,5] - rMPC_StepSize * grad_u[4,5], u_max_lim[5]);
rMPC_GradNorm := rMPC_GradNorm + (grad_u[4,6] * grad_u[4,6]);
u_pred[4,6] := LIMIT(u_min_lim[6], u_pred[4,6] - rMPC_StepSize * grad_u[4,6], u_max_lim[6]);
rMPC_GradNorm := rMPC_GradNorm + (grad_u[4,7] * grad_u[4,7]);
u_pred[4,7] := LIMIT(u_min_lim[7], u_pred[4,7] - rMPC_StepSize * grad_u[4,7], u_max_lim[7]);
rMPC_GradNorm := rMPC_GradNorm + (grad_u[5,0] * grad_u[5,0]);
u_pred[5,0] := LIMIT(u_min_lim[0], u_pred[5,0] - rMPC_StepSize * grad_u[5,0], u_max_lim[0]);
rMPC_GradNorm := rMPC_GradNorm + (grad_u[5,1] * grad_u[5,1]);
u_pred[5,1] := LIMIT(u_min_lim[1], u_pred[5,1] - rMPC_StepSize * grad_u[5,1], u_max_lim[1]);
rMPC_GradNorm := rMPC_GradNorm + (grad_u[5,2] * grad_u[5,2]);
u_pred[5,2] := LIMIT(u_min_lim[2], u_pred[5,2] - rMPC_StepSize * grad_u[5,2], u_max_lim[2]);
rMPC_GradNorm := rMPC_GradNorm + (grad_u[5,3] * grad_u[5,3]);
u_pred[5,3] := LIMIT(u_min_lim[3], u_pred[5,3] - rMPC_StepSize * grad_u[5,3], u_max_lim[3]);
rMPC_GradNorm := rMPC_GradNorm + (grad_u[5,4] * grad_u[5,4]);
u_pred[5,4] := LIMIT(u_min_lim[4], u_pred[5,4] - rMPC_StepSize * grad_u[5,4], u_max_lim[4]);
rMPC_GradNorm := rMPC_GradNorm + (grad_u[5,5] * grad_u[5,5]);
u_pred[5,5] := LIMIT(u_min_lim[5], u_pred[5,5] - rMPC_StepSize * grad_u[5,5], u_max_lim[5]);
rMPC_GradNorm := rMPC_GradNorm + (grad_u[5,6] * grad_u[5,6]);
u_pred[5,6] := LIMIT(u_min_lim[6], u_pred[5,6] - rMPC_StepSize * grad_u[5,6], u_max_lim[6]);
rMPC_GradNorm := rMPC_GradNorm + (grad_u[5,7] * grad_u[5,7]);
u_pred[5,7] := LIMIT(u_min_lim[7], u_pred[5,7] - rMPC_StepSize * grad_u[5,7], u_max_lim[7]);
rMPC_GradNorm := rMPC_GradNorm + (grad_u[6,0] * grad_u[6,0]);
u_pred[6,0] := LIMIT(u_min_lim[0], u_pred[6,0] - rMPC_StepSize * grad_u[6,0], u_max_lim[0]);
rMPC_GradNorm := rMPC_GradNorm + (grad_u[6,1] * grad_u[6,1]);
u_pred[6,1] := LIMIT(u_min_lim[1], u_pred[6,1] - rMPC_StepSize * grad_u[6,1], u_max_lim[1]);
rMPC_GradNorm := rMPC_GradNorm + (grad_u[6,2] * grad_u[6,2]);
u_pred[6,2] := LIMIT(u_min_lim[2], u_pred[6,2] - rMPC_StepSize * grad_u[6,2], u_max_lim[2]);
rMPC_GradNorm := rMPC_GradNorm + (grad_u[6,3] * grad_u[6,3]);
u_pred[6,3] := LIMIT(u_min_lim[3], u_pred[6,3] - rMPC_StepSize * grad_u[6,3], u_max_lim[3]);
rMPC_GradNorm := rMPC_GradNorm + (grad_u[6,4] * grad_u[6,4]);
u_pred[6,4] := LIMIT(u_min_lim[4], u_pred[6,4] - rMPC_StepSize * grad_u[6,4], u_max_lim[4]);
rMPC_GradNorm := rMPC_GradNorm + (grad_u[6,5] * grad_u[6,5]);
u_pred[6,5] := LIMIT(u_min_lim[5], u_pred[6,5] - rMPC_StepSize * grad_u[6,5], u_max_lim[5]);
rMPC_GradNorm := rMPC_GradNorm + (grad_u[6,6] * grad_u[6,6]);
u_pred[6,6] := LIMIT(u_min_lim[6], u_pred[6,6] - rMPC_StepSize * grad_u[6,6], u_max_lim[6]);
rMPC_GradNorm := rMPC_GradNorm + (grad_u[6,7] * grad_u[6,7]);
u_pred[6,7] := LIMIT(u_min_lim[7], u_pred[6,7] - rMPC_StepSize * grad_u[6,7], u_max_lim[7]);
rMPC_GradNorm := rMPC_GradNorm + (grad_u[7,0] * grad_u[7,0]);
u_pred[7,0] := LIMIT(u_min_lim[0], u_pred[7,0] - rMPC_StepSize * grad_u[7,0], u_max_lim[0]);
rMPC_GradNorm := rMPC_GradNorm + (grad_u[7,1] * grad_u[7,1]);
u_pred[7,1] := LIMIT(u_min_lim[1], u_pred[7,1] - rMPC_StepSize * grad_u[7,1], u_max_lim[1]);
rMPC_GradNorm := rMPC_GradNorm + (grad_u[7,2] * grad_u[7,2]);
u_pred[7,2] := LIMIT(u_min_lim[2], u_pred[7,2] - rMPC_StepSize * grad_u[7,2], u_max_lim[2]);
rMPC_GradNorm := rMPC_GradNorm + (grad_u[7,3] * grad_u[7,3]);
u_pred[7,3] := LIMIT(u_min_lim[3], u_pred[7,3] - rMPC_StepSize * grad_u[7,3], u_max_lim[3]);
rMPC_GradNorm := rMPC_GradNorm + (grad_u[7,4] * grad_u[7,4]);
u_pred[7,4] := LIMIT(u_min_lim[4], u_pred[7,4] - rMPC_StepSize * grad_u[7,4], u_max_lim[4]);
rMPC_GradNorm := rMPC_GradNorm + (grad_u[7,5] * grad_u[7,5]);
u_pred[7,5] := LIMIT(u_min_lim[5], u_pred[7,5] - rMPC_StepSize * grad_u[7,5], u_max_lim[5]);
rMPC_GradNorm := rMPC_GradNorm + (grad_u[7,6] * grad_u[7,6]);
u_pred[7,6] := LIMIT(u_min_lim[6], u_pred[7,6] - rMPC_StepSize * grad_u[7,6], u_max_lim[6]);
rMPC_GradNorm := rMPC_GradNorm + (grad_u[7,7] * grad_u[7,7]);
u_pred[7,7] := LIMIT(u_min_lim[7], u_pred[7,7] - rMPC_StepSize * grad_u[7,7], u_max_lim[7]);
rMPC_GradNorm := SQRT(rMPC_GradNorm);

(* Apply first horizon control u_pred[0, 0..7] with strict actuator slew-rate clamping *)
rTmpVal := u_pred[0,0] - u_prev_step[0];
IF rTmpVal > du_slew_lim[0] THEN rTmpVal := du_slew_lim[0]; END_IF;
IF rTmpVal < -du_slew_lim[0] THEN rTmpVal := -du_slew_lim[0]; END_IF;
u_k[0] := LIMIT(u_min_lim[0], u_prev_step[0] + rTmpVal, u_max_lim[0]);
u_prev_step[0] := u_k[0];
rTmpVal := u_pred[0,1] - u_prev_step[1];
IF rTmpVal > du_slew_lim[1] THEN rTmpVal := du_slew_lim[1]; END_IF;
IF rTmpVal < -du_slew_lim[1] THEN rTmpVal := -du_slew_lim[1]; END_IF;
u_k[1] := LIMIT(u_min_lim[1], u_prev_step[1] + rTmpVal, u_max_lim[1]);
u_prev_step[1] := u_k[1];
rTmpVal := u_pred[0,2] - u_prev_step[2];
IF rTmpVal > du_slew_lim[2] THEN rTmpVal := du_slew_lim[2]; END_IF;
IF rTmpVal < -du_slew_lim[2] THEN rTmpVal := -du_slew_lim[2]; END_IF;
u_k[2] := LIMIT(u_min_lim[2], u_prev_step[2] + rTmpVal, u_max_lim[2]);
u_prev_step[2] := u_k[2];
rTmpVal := u_pred[0,3] - u_prev_step[3];
IF rTmpVal > du_slew_lim[3] THEN rTmpVal := du_slew_lim[3]; END_IF;
IF rTmpVal < -du_slew_lim[3] THEN rTmpVal := -du_slew_lim[3]; END_IF;
u_k[3] := LIMIT(u_min_lim[3], u_prev_step[3] + rTmpVal, u_max_lim[3]);
u_prev_step[3] := u_k[3];
rTmpVal := u_pred[0,4] - u_prev_step[4];
IF rTmpVal > du_slew_lim[4] THEN rTmpVal := du_slew_lim[4]; END_IF;
IF rTmpVal < -du_slew_lim[4] THEN rTmpVal := -du_slew_lim[4]; END_IF;
u_k[4] := LIMIT(u_min_lim[4], u_prev_step[4] + rTmpVal, u_max_lim[4]);
u_prev_step[4] := u_k[4];
rTmpVal := u_pred[0,5] - u_prev_step[5];
IF rTmpVal > du_slew_lim[5] THEN rTmpVal := du_slew_lim[5]; END_IF;
IF rTmpVal < -du_slew_lim[5] THEN rTmpVal := -du_slew_lim[5]; END_IF;
u_k[5] := LIMIT(u_min_lim[5], u_prev_step[5] + rTmpVal, u_max_lim[5]);
u_prev_step[5] := u_k[5];
rTmpVal := u_pred[0,6] - u_prev_step[6];
IF rTmpVal > du_slew_lim[6] THEN rTmpVal := du_slew_lim[6]; END_IF;
IF rTmpVal < -du_slew_lim[6] THEN rTmpVal := -du_slew_lim[6]; END_IF;
u_k[6] := LIMIT(u_min_lim[6], u_prev_step[6] + rTmpVal, u_max_lim[6]);
u_prev_step[6] := u_k[6];
rTmpVal := u_pred[0,7] - u_prev_step[7];
IF rTmpVal > du_slew_lim[7] THEN rTmpVal := du_slew_lim[7]; END_IF;
IF rTmpVal < -du_slew_lim[7] THEN rTmpVal := -du_slew_lim[7]; END_IF;
u_k[7] := LIMIT(u_min_lim[7], u_prev_step[7] + rTmpVal, u_max_lim[7]);
u_prev_step[7] := u_k[7];

(* ============================================================================ *)
(* PHASE 3E: 32 CLOSED-LOOP ZONE PID REGULATORS (ZONES 01..16 TOP & BOTTOM)     *)
(*           With MPC Supervisory Trim, Board Load Feedforward & Anti-Windup  *)
(* ============================================================================ *)
IF bSafe_ChainHealthy AND ((ePackMLState = 3) OR (ePackMLState = 4) OR (ePackMLState = 5) OR (ePackMLState = 6) OR (ePackMLState = 10) OR (ePackMLState = 11) OR (ePackMLState = 12) OR (ePackMLState = 13) OR (ePackMLState = 14) OR (ePackMLState = 16)) THEN
    (* --- Zone 01 Top & Bottom Independent PID Loops --- *)
    IF NOT bZone01_Top_SensorFlt THEN
        rTmpVal := rZone01_TopSP_degC - rZone01_Top_Filt_degC;
        rTmpSum := (rZone01_Top_Filt_degC - rPID_Z01_Top_PrevPV) / rTs_s;
        rPID_Z01_Top_D_Filt := rPID_Z01_Top_D_Filt + (rTs_s / (0.25 + rTs_s)) * (rTmpSum - rPID_Z01_Top_D_Filt);
        rPID_Z01_Top_PrevPV := rZone01_Top_Filt_degC;
        IF iActiveBoardZone = 1 THEN rPID_Z01_Top_FF := 4.2 + 0.12*(u_k[0]-u_ref[0]); ELSE rPID_Z01_Top_FF := 0.12*(u_k[0]-u_ref[0]); END_IF;
        rTmpSum := (rPID_Z01_Top_Kp * rTmpVal) + rPID_Z01_Top_Int - (rPID_Z01_Top_Kd * rPID_Z01_Top_D_Filt) + rPID_Z01_Top_FF;
        IF ((rTmpSum < 100.0) AND (rTmpVal > 0.0)) OR ((rTmpSum > 0.0) AND (rTmpVal < 0.0)) THEN
            rPID_Z01_Top_Int := LIMIT(-35.0, rPID_Z01_Top_Int + (rPID_Z01_Top_Ki * rTmpVal * rTs_s), 65.0);
        END_IF;
        rPID_Z01_Top_Out := LIMIT(0.0, (rPID_Z01_Top_Kp * rTmpVal) + rPID_Z01_Top_Int - (rPID_Z01_Top_Kd * rPID_Z01_Top_D_Filt) + rPID_Z01_Top_FF, 100.0);
        IF (ePackMLState = 5) OR (ePackMLState = 11) THEN rZone01_TopHeaterCmd_pct := rPID_Z01_Top_Out * 0.85; ELSE rZone01_TopHeaterCmd_pct := rPID_Z01_Top_Out; END_IF;
        IF bZone01_Top_SCR_Flt THEN rZone01_TopHeaterCmd_pct := 0.0; END_IF;
    ELSE
        rZone01_TopHeaterCmd_pct := 0.0;
    END_IF;
    IF NOT bZone01_Bot_SensorFlt THEN
        rTmpVal := rZone01_BotSP_degC - rZone01_Bot_Filt_degC;
        rTmpSum := (rZone01_Bot_Filt_degC - rPID_Z01_Bot_PrevPV) / rTs_s;
        rPID_Z01_Bot_D_Filt := rPID_Z01_Bot_D_Filt + (rTs_s / (0.25 + rTs_s)) * (rTmpSum - rPID_Z01_Bot_D_Filt);
        rPID_Z01_Bot_PrevPV := rZone01_Bot_Filt_degC;
        IF iActiveBoardZone = 1 THEN rPID_Z01_Bot_FF := 4.2 + 0.12*(u_k[0]-u_ref[0]); ELSE rPID_Z01_Bot_FF := 0.12*(u_k[0]-u_ref[0]); END_IF;
        rTmpSum := (rPID_Z01_Bot_Kp * rTmpVal) + rPID_Z01_Bot_Int - (rPID_Z01_Bot_Kd * rPID_Z01_Bot_D_Filt) + rPID_Z01_Bot_FF;
        IF ((rTmpSum < 100.0) AND (rTmpVal > 0.0)) OR ((rTmpSum > 0.0) AND (rTmpVal < 0.0)) THEN
            rPID_Z01_Bot_Int := LIMIT(-35.0, rPID_Z01_Bot_Int + (rPID_Z01_Bot_Ki * rTmpVal * rTs_s), 65.0);
        END_IF;
        rPID_Z01_Bot_Out := LIMIT(0.0, (rPID_Z01_Bot_Kp * rTmpVal) + rPID_Z01_Bot_Int - (rPID_Z01_Bot_Kd * rPID_Z01_Bot_D_Filt) + rPID_Z01_Bot_FF, 100.0);
        IF (ePackMLState = 5) OR (ePackMLState = 11) THEN rZone01_BotHeaterCmd_pct := rPID_Z01_Bot_Out * 0.85; ELSE rZone01_BotHeaterCmd_pct := rPID_Z01_Bot_Out; END_IF;
        IF bZone01_Bot_SCR_Flt THEN rZone01_BotHeaterCmd_pct := 0.0; END_IF;
    ELSE
        rZone01_BotHeaterCmd_pct := 0.0;
    END_IF;
    (* Zone 01 Forced Convection Recirculation Blower VFD Command [%] *)
    IF (ePackMLState = 6) OR (ePackMLState = 3) THEN
        rZone01_BlowerCmd_pct := 65.0;
    ELSE
        rZone01_BlowerCmd_pct := 45.0;
    END_IF;
    (* --- Zone 02 Top & Bottom Independent PID Loops --- *)
    IF NOT bZone02_Top_SensorFlt THEN
        rTmpVal := rZone02_TopSP_degC - rZone02_Top_Filt_degC;
        rTmpSum := (rZone02_Top_Filt_degC - rPID_Z02_Top_PrevPV) / rTs_s;
        rPID_Z02_Top_D_Filt := rPID_Z02_Top_D_Filt + (rTs_s / (0.25 + rTs_s)) * (rTmpSum - rPID_Z02_Top_D_Filt);
        rPID_Z02_Top_PrevPV := rZone02_Top_Filt_degC;
        IF iActiveBoardZone = 2 THEN rPID_Z02_Top_FF := 4.2 + 0.12*(u_k[0]-u_ref[0]); ELSE rPID_Z02_Top_FF := 0.12*(u_k[0]-u_ref[0]); END_IF;
        rTmpSum := (rPID_Z02_Top_Kp * rTmpVal) + rPID_Z02_Top_Int - (rPID_Z02_Top_Kd * rPID_Z02_Top_D_Filt) + rPID_Z02_Top_FF;
        IF ((rTmpSum < 100.0) AND (rTmpVal > 0.0)) OR ((rTmpSum > 0.0) AND (rTmpVal < 0.0)) THEN
            rPID_Z02_Top_Int := LIMIT(-35.0, rPID_Z02_Top_Int + (rPID_Z02_Top_Ki * rTmpVal * rTs_s), 65.0);
        END_IF;
        rPID_Z02_Top_Out := LIMIT(0.0, (rPID_Z02_Top_Kp * rTmpVal) + rPID_Z02_Top_Int - (rPID_Z02_Top_Kd * rPID_Z02_Top_D_Filt) + rPID_Z02_Top_FF, 100.0);
        IF (ePackMLState = 5) OR (ePackMLState = 11) THEN rZone02_TopHeaterCmd_pct := rPID_Z02_Top_Out * 0.85; ELSE rZone02_TopHeaterCmd_pct := rPID_Z02_Top_Out; END_IF;
        IF bZone02_Top_SCR_Flt THEN rZone02_TopHeaterCmd_pct := 0.0; END_IF;
    ELSE
        rZone02_TopHeaterCmd_pct := 0.0;
    END_IF;
    IF NOT bZone02_Bot_SensorFlt THEN
        rTmpVal := rZone02_BotSP_degC - rZone02_Bot_Filt_degC;
        rTmpSum := (rZone02_Bot_Filt_degC - rPID_Z02_Bot_PrevPV) / rTs_s;
        rPID_Z02_Bot_D_Filt := rPID_Z02_Bot_D_Filt + (rTs_s / (0.25 + rTs_s)) * (rTmpSum - rPID_Z02_Bot_D_Filt);
        rPID_Z02_Bot_PrevPV := rZone02_Bot_Filt_degC;
        IF iActiveBoardZone = 2 THEN rPID_Z02_Bot_FF := 4.2 + 0.12*(u_k[0]-u_ref[0]); ELSE rPID_Z02_Bot_FF := 0.12*(u_k[0]-u_ref[0]); END_IF;
        rTmpSum := (rPID_Z02_Bot_Kp * rTmpVal) + rPID_Z02_Bot_Int - (rPID_Z02_Bot_Kd * rPID_Z02_Bot_D_Filt) + rPID_Z02_Bot_FF;
        IF ((rTmpSum < 100.0) AND (rTmpVal > 0.0)) OR ((rTmpSum > 0.0) AND (rTmpVal < 0.0)) THEN
            rPID_Z02_Bot_Int := LIMIT(-35.0, rPID_Z02_Bot_Int + (rPID_Z02_Bot_Ki * rTmpVal * rTs_s), 65.0);
        END_IF;
        rPID_Z02_Bot_Out := LIMIT(0.0, (rPID_Z02_Bot_Kp * rTmpVal) + rPID_Z02_Bot_Int - (rPID_Z02_Bot_Kd * rPID_Z02_Bot_D_Filt) + rPID_Z02_Bot_FF, 100.0);
        IF (ePackMLState = 5) OR (ePackMLState = 11) THEN rZone02_BotHeaterCmd_pct := rPID_Z02_Bot_Out * 0.85; ELSE rZone02_BotHeaterCmd_pct := rPID_Z02_Bot_Out; END_IF;
        IF bZone02_Bot_SCR_Flt THEN rZone02_BotHeaterCmd_pct := 0.0; END_IF;
    ELSE
        rZone02_BotHeaterCmd_pct := 0.0;
    END_IF;
    (* Zone 02 Forced Convection Recirculation Blower VFD Command [%] *)
    IF (ePackMLState = 6) OR (ePackMLState = 3) THEN
        rZone02_BlowerCmd_pct := 65.0;
    ELSE
        rZone02_BlowerCmd_pct := 45.0;
    END_IF;
    (* --- Zone 03 Top & Bottom Independent PID Loops --- *)
    IF NOT bZone03_Top_SensorFlt THEN
        rTmpVal := rZone03_TopSP_degC - rZone03_Top_Filt_degC;
        rTmpSum := (rZone03_Top_Filt_degC - rPID_Z03_Top_PrevPV) / rTs_s;
        rPID_Z03_Top_D_Filt := rPID_Z03_Top_D_Filt + (rTs_s / (0.25 + rTs_s)) * (rTmpSum - rPID_Z03_Top_D_Filt);
        rPID_Z03_Top_PrevPV := rZone03_Top_Filt_degC;
        IF iActiveBoardZone = 3 THEN rPID_Z03_Top_FF := 4.2 + 0.12*(u_k[0]-u_ref[0]); ELSE rPID_Z03_Top_FF := 0.12*(u_k[0]-u_ref[0]); END_IF;
        rTmpSum := (rPID_Z03_Top_Kp * rTmpVal) + rPID_Z03_Top_Int - (rPID_Z03_Top_Kd * rPID_Z03_Top_D_Filt) + rPID_Z03_Top_FF;
        IF ((rTmpSum < 100.0) AND (rTmpVal > 0.0)) OR ((rTmpSum > 0.0) AND (rTmpVal < 0.0)) THEN
            rPID_Z03_Top_Int := LIMIT(-35.0, rPID_Z03_Top_Int + (rPID_Z03_Top_Ki * rTmpVal * rTs_s), 65.0);
        END_IF;
        rPID_Z03_Top_Out := LIMIT(0.0, (rPID_Z03_Top_Kp * rTmpVal) + rPID_Z03_Top_Int - (rPID_Z03_Top_Kd * rPID_Z03_Top_D_Filt) + rPID_Z03_Top_FF, 100.0);
        IF (ePackMLState = 5) OR (ePackMLState = 11) THEN rZone03_TopHeaterCmd_pct := rPID_Z03_Top_Out * 0.85; ELSE rZone03_TopHeaterCmd_pct := rPID_Z03_Top_Out; END_IF;
        IF bZone03_Top_SCR_Flt THEN rZone03_TopHeaterCmd_pct := 0.0; END_IF;
    ELSE
        rZone03_TopHeaterCmd_pct := 0.0;
    END_IF;
    IF NOT bZone03_Bot_SensorFlt THEN
        rTmpVal := rZone03_BotSP_degC - rZone03_Bot_Filt_degC;
        rTmpSum := (rZone03_Bot_Filt_degC - rPID_Z03_Bot_PrevPV) / rTs_s;
        rPID_Z03_Bot_D_Filt := rPID_Z03_Bot_D_Filt + (rTs_s / (0.25 + rTs_s)) * (rTmpSum - rPID_Z03_Bot_D_Filt);
        rPID_Z03_Bot_PrevPV := rZone03_Bot_Filt_degC;
        IF iActiveBoardZone = 3 THEN rPID_Z03_Bot_FF := 4.2 + 0.12*(u_k[0]-u_ref[0]); ELSE rPID_Z03_Bot_FF := 0.12*(u_k[0]-u_ref[0]); END_IF;
        rTmpSum := (rPID_Z03_Bot_Kp * rTmpVal) + rPID_Z03_Bot_Int - (rPID_Z03_Bot_Kd * rPID_Z03_Bot_D_Filt) + rPID_Z03_Bot_FF;
        IF ((rTmpSum < 100.0) AND (rTmpVal > 0.0)) OR ((rTmpSum > 0.0) AND (rTmpVal < 0.0)) THEN
            rPID_Z03_Bot_Int := LIMIT(-35.0, rPID_Z03_Bot_Int + (rPID_Z03_Bot_Ki * rTmpVal * rTs_s), 65.0);
        END_IF;
        rPID_Z03_Bot_Out := LIMIT(0.0, (rPID_Z03_Bot_Kp * rTmpVal) + rPID_Z03_Bot_Int - (rPID_Z03_Bot_Kd * rPID_Z03_Bot_D_Filt) + rPID_Z03_Bot_FF, 100.0);
        IF (ePackMLState = 5) OR (ePackMLState = 11) THEN rZone03_BotHeaterCmd_pct := rPID_Z03_Bot_Out * 0.85; ELSE rZone03_BotHeaterCmd_pct := rPID_Z03_Bot_Out; END_IF;
        IF bZone03_Bot_SCR_Flt THEN rZone03_BotHeaterCmd_pct := 0.0; END_IF;
    ELSE
        rZone03_BotHeaterCmd_pct := 0.0;
    END_IF;
    (* Zone 03 Forced Convection Recirculation Blower VFD Command [%] *)
    IF (ePackMLState = 6) OR (ePackMLState = 3) THEN
        rZone03_BlowerCmd_pct := 65.0;
    ELSE
        rZone03_BlowerCmd_pct := 45.0;
    END_IF;
    (* --- Zone 04 Top & Bottom Independent PID Loops --- *)
    IF NOT bZone04_Top_SensorFlt THEN
        rTmpVal := rZone04_TopSP_degC - rZone04_Top_Filt_degC;
        rTmpSum := (rZone04_Top_Filt_degC - rPID_Z04_Top_PrevPV) / rTs_s;
        rPID_Z04_Top_D_Filt := rPID_Z04_Top_D_Filt + (rTs_s / (0.25 + rTs_s)) * (rTmpSum - rPID_Z04_Top_D_Filt);
        rPID_Z04_Top_PrevPV := rZone04_Top_Filt_degC;
        IF iActiveBoardZone = 4 THEN rPID_Z04_Top_FF := 4.2 + 0.12*(u_k[0]-u_ref[0]); ELSE rPID_Z04_Top_FF := 0.12*(u_k[0]-u_ref[0]); END_IF;
        rTmpSum := (rPID_Z04_Top_Kp * rTmpVal) + rPID_Z04_Top_Int - (rPID_Z04_Top_Kd * rPID_Z04_Top_D_Filt) + rPID_Z04_Top_FF;
        IF ((rTmpSum < 100.0) AND (rTmpVal > 0.0)) OR ((rTmpSum > 0.0) AND (rTmpVal < 0.0)) THEN
            rPID_Z04_Top_Int := LIMIT(-35.0, rPID_Z04_Top_Int + (rPID_Z04_Top_Ki * rTmpVal * rTs_s), 65.0);
        END_IF;
        rPID_Z04_Top_Out := LIMIT(0.0, (rPID_Z04_Top_Kp * rTmpVal) + rPID_Z04_Top_Int - (rPID_Z04_Top_Kd * rPID_Z04_Top_D_Filt) + rPID_Z04_Top_FF, 100.0);
        IF (ePackMLState = 5) OR (ePackMLState = 11) THEN rZone04_TopHeaterCmd_pct := rPID_Z04_Top_Out * 0.85; ELSE rZone04_TopHeaterCmd_pct := rPID_Z04_Top_Out; END_IF;
        IF bZone04_Top_SCR_Flt THEN rZone04_TopHeaterCmd_pct := 0.0; END_IF;
    ELSE
        rZone04_TopHeaterCmd_pct := 0.0;
    END_IF;
    IF NOT bZone04_Bot_SensorFlt THEN
        rTmpVal := rZone04_BotSP_degC - rZone04_Bot_Filt_degC;
        rTmpSum := (rZone04_Bot_Filt_degC - rPID_Z04_Bot_PrevPV) / rTs_s;
        rPID_Z04_Bot_D_Filt := rPID_Z04_Bot_D_Filt + (rTs_s / (0.25 + rTs_s)) * (rTmpSum - rPID_Z04_Bot_D_Filt);
        rPID_Z04_Bot_PrevPV := rZone04_Bot_Filt_degC;
        IF iActiveBoardZone = 4 THEN rPID_Z04_Bot_FF := 4.2 + 0.12*(u_k[0]-u_ref[0]); ELSE rPID_Z04_Bot_FF := 0.12*(u_k[0]-u_ref[0]); END_IF;
        rTmpSum := (rPID_Z04_Bot_Kp * rTmpVal) + rPID_Z04_Bot_Int - (rPID_Z04_Bot_Kd * rPID_Z04_Bot_D_Filt) + rPID_Z04_Bot_FF;
        IF ((rTmpSum < 100.0) AND (rTmpVal > 0.0)) OR ((rTmpSum > 0.0) AND (rTmpVal < 0.0)) THEN
            rPID_Z04_Bot_Int := LIMIT(-35.0, rPID_Z04_Bot_Int + (rPID_Z04_Bot_Ki * rTmpVal * rTs_s), 65.0);
        END_IF;
        rPID_Z04_Bot_Out := LIMIT(0.0, (rPID_Z04_Bot_Kp * rTmpVal) + rPID_Z04_Bot_Int - (rPID_Z04_Bot_Kd * rPID_Z04_Bot_D_Filt) + rPID_Z04_Bot_FF, 100.0);
        IF (ePackMLState = 5) OR (ePackMLState = 11) THEN rZone04_BotHeaterCmd_pct := rPID_Z04_Bot_Out * 0.85; ELSE rZone04_BotHeaterCmd_pct := rPID_Z04_Bot_Out; END_IF;
        IF bZone04_Bot_SCR_Flt THEN rZone04_BotHeaterCmd_pct := 0.0; END_IF;
    ELSE
        rZone04_BotHeaterCmd_pct := 0.0;
    END_IF;
    (* Zone 04 Forced Convection Recirculation Blower VFD Command [%] *)
    IF (ePackMLState = 6) OR (ePackMLState = 3) THEN
        rZone04_BlowerCmd_pct := 65.0;
    ELSE
        rZone04_BlowerCmd_pct := 45.0;
    END_IF;
    (* --- Zone 05 Top & Bottom Independent PID Loops --- *)
    IF NOT bZone05_Top_SensorFlt THEN
        rTmpVal := rZone05_TopSP_degC - rZone05_Top_Filt_degC;
        rTmpSum := (rZone05_Top_Filt_degC - rPID_Z05_Top_PrevPV) / rTs_s;
        rPID_Z05_Top_D_Filt := rPID_Z05_Top_D_Filt + (rTs_s / (0.25 + rTs_s)) * (rTmpSum - rPID_Z05_Top_D_Filt);
        rPID_Z05_Top_PrevPV := rZone05_Top_Filt_degC;
        IF iActiveBoardZone = 5 THEN rPID_Z05_Top_FF := 4.2 + 0.12*(u_k[1]-u_ref[1]); ELSE rPID_Z05_Top_FF := 0.12*(u_k[1]-u_ref[1]); END_IF;
        rTmpSum := (rPID_Z05_Top_Kp * rTmpVal) + rPID_Z05_Top_Int - (rPID_Z05_Top_Kd * rPID_Z05_Top_D_Filt) + rPID_Z05_Top_FF;
        IF ((rTmpSum < 100.0) AND (rTmpVal > 0.0)) OR ((rTmpSum > 0.0) AND (rTmpVal < 0.0)) THEN
            rPID_Z05_Top_Int := LIMIT(-35.0, rPID_Z05_Top_Int + (rPID_Z05_Top_Ki * rTmpVal * rTs_s), 65.0);
        END_IF;
        rPID_Z05_Top_Out := LIMIT(0.0, (rPID_Z05_Top_Kp * rTmpVal) + rPID_Z05_Top_Int - (rPID_Z05_Top_Kd * rPID_Z05_Top_D_Filt) + rPID_Z05_Top_FF, 100.0);
        IF (ePackMLState = 5) OR (ePackMLState = 11) THEN rZone05_TopHeaterCmd_pct := rPID_Z05_Top_Out * 0.85; ELSE rZone05_TopHeaterCmd_pct := rPID_Z05_Top_Out; END_IF;
        IF bZone05_Top_SCR_Flt THEN rZone05_TopHeaterCmd_pct := 0.0; END_IF;
    ELSE
        rZone05_TopHeaterCmd_pct := 0.0;
    END_IF;
    IF NOT bZone05_Bot_SensorFlt THEN
        rTmpVal := rZone05_BotSP_degC - rZone05_Bot_Filt_degC;
        rTmpSum := (rZone05_Bot_Filt_degC - rPID_Z05_Bot_PrevPV) / rTs_s;
        rPID_Z05_Bot_D_Filt := rPID_Z05_Bot_D_Filt + (rTs_s / (0.25 + rTs_s)) * (rTmpSum - rPID_Z05_Bot_D_Filt);
        rPID_Z05_Bot_PrevPV := rZone05_Bot_Filt_degC;
        IF iActiveBoardZone = 5 THEN rPID_Z05_Bot_FF := 4.2 + 0.12*(u_k[1]-u_ref[1]); ELSE rPID_Z05_Bot_FF := 0.12*(u_k[1]-u_ref[1]); END_IF;
        rTmpSum := (rPID_Z05_Bot_Kp * rTmpVal) + rPID_Z05_Bot_Int - (rPID_Z05_Bot_Kd * rPID_Z05_Bot_D_Filt) + rPID_Z05_Bot_FF;
        IF ((rTmpSum < 100.0) AND (rTmpVal > 0.0)) OR ((rTmpSum > 0.0) AND (rTmpVal < 0.0)) THEN
            rPID_Z05_Bot_Int := LIMIT(-35.0, rPID_Z05_Bot_Int + (rPID_Z05_Bot_Ki * rTmpVal * rTs_s), 65.0);
        END_IF;
        rPID_Z05_Bot_Out := LIMIT(0.0, (rPID_Z05_Bot_Kp * rTmpVal) + rPID_Z05_Bot_Int - (rPID_Z05_Bot_Kd * rPID_Z05_Bot_D_Filt) + rPID_Z05_Bot_FF, 100.0);
        IF (ePackMLState = 5) OR (ePackMLState = 11) THEN rZone05_BotHeaterCmd_pct := rPID_Z05_Bot_Out * 0.85; ELSE rZone05_BotHeaterCmd_pct := rPID_Z05_Bot_Out; END_IF;
        IF bZone05_Bot_SCR_Flt THEN rZone05_BotHeaterCmd_pct := 0.0; END_IF;
    ELSE
        rZone05_BotHeaterCmd_pct := 0.0;
    END_IF;
    (* Zone 05 Forced Convection Recirculation Blower VFD Command [%] *)
    IF (ePackMLState = 6) OR (ePackMLState = 3) THEN
        rZone05_BlowerCmd_pct := 65.0;
    ELSE
        rZone05_BlowerCmd_pct := 45.0;
    END_IF;
    (* --- Zone 06 Top & Bottom Independent PID Loops --- *)
    IF NOT bZone06_Top_SensorFlt THEN
        rTmpVal := rZone06_TopSP_degC - rZone06_Top_Filt_degC;
        rTmpSum := (rZone06_Top_Filt_degC - rPID_Z06_Top_PrevPV) / rTs_s;
        rPID_Z06_Top_D_Filt := rPID_Z06_Top_D_Filt + (rTs_s / (0.25 + rTs_s)) * (rTmpSum - rPID_Z06_Top_D_Filt);
        rPID_Z06_Top_PrevPV := rZone06_Top_Filt_degC;
        IF iActiveBoardZone = 6 THEN rPID_Z06_Top_FF := 4.2 + 0.12*(u_k[1]-u_ref[1]); ELSE rPID_Z06_Top_FF := 0.12*(u_k[1]-u_ref[1]); END_IF;
        rTmpSum := (rPID_Z06_Top_Kp * rTmpVal) + rPID_Z06_Top_Int - (rPID_Z06_Top_Kd * rPID_Z06_Top_D_Filt) + rPID_Z06_Top_FF;
        IF ((rTmpSum < 100.0) AND (rTmpVal > 0.0)) OR ((rTmpSum > 0.0) AND (rTmpVal < 0.0)) THEN
            rPID_Z06_Top_Int := LIMIT(-35.0, rPID_Z06_Top_Int + (rPID_Z06_Top_Ki * rTmpVal * rTs_s), 65.0);
        END_IF;
        rPID_Z06_Top_Out := LIMIT(0.0, (rPID_Z06_Top_Kp * rTmpVal) + rPID_Z06_Top_Int - (rPID_Z06_Top_Kd * rPID_Z06_Top_D_Filt) + rPID_Z06_Top_FF, 100.0);
        IF (ePackMLState = 5) OR (ePackMLState = 11) THEN rZone06_TopHeaterCmd_pct := rPID_Z06_Top_Out * 0.85; ELSE rZone06_TopHeaterCmd_pct := rPID_Z06_Top_Out; END_IF;
        IF bZone06_Top_SCR_Flt THEN rZone06_TopHeaterCmd_pct := 0.0; END_IF;
    ELSE
        rZone06_TopHeaterCmd_pct := 0.0;
    END_IF;
    IF NOT bZone06_Bot_SensorFlt THEN
        rTmpVal := rZone06_BotSP_degC - rZone06_Bot_Filt_degC;
        rTmpSum := (rZone06_Bot_Filt_degC - rPID_Z06_Bot_PrevPV) / rTs_s;
        rPID_Z06_Bot_D_Filt := rPID_Z06_Bot_D_Filt + (rTs_s / (0.25 + rTs_s)) * (rTmpSum - rPID_Z06_Bot_D_Filt);
        rPID_Z06_Bot_PrevPV := rZone06_Bot_Filt_degC;
        IF iActiveBoardZone = 6 THEN rPID_Z06_Bot_FF := 4.2 + 0.12*(u_k[1]-u_ref[1]); ELSE rPID_Z06_Bot_FF := 0.12*(u_k[1]-u_ref[1]); END_IF;
        rTmpSum := (rPID_Z06_Bot_Kp * rTmpVal) + rPID_Z06_Bot_Int - (rPID_Z06_Bot_Kd * rPID_Z06_Bot_D_Filt) + rPID_Z06_Bot_FF;
        IF ((rTmpSum < 100.0) AND (rTmpVal > 0.0)) OR ((rTmpSum > 0.0) AND (rTmpVal < 0.0)) THEN
            rPID_Z06_Bot_Int := LIMIT(-35.0, rPID_Z06_Bot_Int + (rPID_Z06_Bot_Ki * rTmpVal * rTs_s), 65.0);
        END_IF;
        rPID_Z06_Bot_Out := LIMIT(0.0, (rPID_Z06_Bot_Kp * rTmpVal) + rPID_Z06_Bot_Int - (rPID_Z06_Bot_Kd * rPID_Z06_Bot_D_Filt) + rPID_Z06_Bot_FF, 100.0);
        IF (ePackMLState = 5) OR (ePackMLState = 11) THEN rZone06_BotHeaterCmd_pct := rPID_Z06_Bot_Out * 0.85; ELSE rZone06_BotHeaterCmd_pct := rPID_Z06_Bot_Out; END_IF;
        IF bZone06_Bot_SCR_Flt THEN rZone06_BotHeaterCmd_pct := 0.0; END_IF;
    ELSE
        rZone06_BotHeaterCmd_pct := 0.0;
    END_IF;
    (* Zone 06 Forced Convection Recirculation Blower VFD Command [%] *)
    IF (ePackMLState = 6) OR (ePackMLState = 3) THEN
        rZone06_BlowerCmd_pct := 65.0;
    ELSE
        rZone06_BlowerCmd_pct := 45.0;
    END_IF;
    (* --- Zone 07 Top & Bottom Independent PID Loops --- *)
    IF NOT bZone07_Top_SensorFlt THEN
        rTmpVal := rZone07_TopSP_degC - rZone07_Top_Filt_degC;
        rTmpSum := (rZone07_Top_Filt_degC - rPID_Z07_Top_PrevPV) / rTs_s;
        rPID_Z07_Top_D_Filt := rPID_Z07_Top_D_Filt + (rTs_s / (0.25 + rTs_s)) * (rTmpSum - rPID_Z07_Top_D_Filt);
        rPID_Z07_Top_PrevPV := rZone07_Top_Filt_degC;
        IF iActiveBoardZone = 7 THEN rPID_Z07_Top_FF := 4.2 + 0.12*(u_k[1]-u_ref[1]); ELSE rPID_Z07_Top_FF := 0.12*(u_k[1]-u_ref[1]); END_IF;
        rTmpSum := (rPID_Z07_Top_Kp * rTmpVal) + rPID_Z07_Top_Int - (rPID_Z07_Top_Kd * rPID_Z07_Top_D_Filt) + rPID_Z07_Top_FF;
        IF ((rTmpSum < 100.0) AND (rTmpVal > 0.0)) OR ((rTmpSum > 0.0) AND (rTmpVal < 0.0)) THEN
            rPID_Z07_Top_Int := LIMIT(-35.0, rPID_Z07_Top_Int + (rPID_Z07_Top_Ki * rTmpVal * rTs_s), 65.0);
        END_IF;
        rPID_Z07_Top_Out := LIMIT(0.0, (rPID_Z07_Top_Kp * rTmpVal) + rPID_Z07_Top_Int - (rPID_Z07_Top_Kd * rPID_Z07_Top_D_Filt) + rPID_Z07_Top_FF, 100.0);
        IF (ePackMLState = 5) OR (ePackMLState = 11) THEN rZone07_TopHeaterCmd_pct := rPID_Z07_Top_Out * 0.85; ELSE rZone07_TopHeaterCmd_pct := rPID_Z07_Top_Out; END_IF;
        IF bZone07_Top_SCR_Flt THEN rZone07_TopHeaterCmd_pct := 0.0; END_IF;
    ELSE
        rZone07_TopHeaterCmd_pct := 0.0;
    END_IF;
    IF NOT bZone07_Bot_SensorFlt THEN
        rTmpVal := rZone07_BotSP_degC - rZone07_Bot_Filt_degC;
        rTmpSum := (rZone07_Bot_Filt_degC - rPID_Z07_Bot_PrevPV) / rTs_s;
        rPID_Z07_Bot_D_Filt := rPID_Z07_Bot_D_Filt + (rTs_s / (0.25 + rTs_s)) * (rTmpSum - rPID_Z07_Bot_D_Filt);
        rPID_Z07_Bot_PrevPV := rZone07_Bot_Filt_degC;
        IF iActiveBoardZone = 7 THEN rPID_Z07_Bot_FF := 4.2 + 0.12*(u_k[1]-u_ref[1]); ELSE rPID_Z07_Bot_FF := 0.12*(u_k[1]-u_ref[1]); END_IF;
        rTmpSum := (rPID_Z07_Bot_Kp * rTmpVal) + rPID_Z07_Bot_Int - (rPID_Z07_Bot_Kd * rPID_Z07_Bot_D_Filt) + rPID_Z07_Bot_FF;
        IF ((rTmpSum < 100.0) AND (rTmpVal > 0.0)) OR ((rTmpSum > 0.0) AND (rTmpVal < 0.0)) THEN
            rPID_Z07_Bot_Int := LIMIT(-35.0, rPID_Z07_Bot_Int + (rPID_Z07_Bot_Ki * rTmpVal * rTs_s), 65.0);
        END_IF;
        rPID_Z07_Bot_Out := LIMIT(0.0, (rPID_Z07_Bot_Kp * rTmpVal) + rPID_Z07_Bot_Int - (rPID_Z07_Bot_Kd * rPID_Z07_Bot_D_Filt) + rPID_Z07_Bot_FF, 100.0);
        IF (ePackMLState = 5) OR (ePackMLState = 11) THEN rZone07_BotHeaterCmd_pct := rPID_Z07_Bot_Out * 0.85; ELSE rZone07_BotHeaterCmd_pct := rPID_Z07_Bot_Out; END_IF;
        IF bZone07_Bot_SCR_Flt THEN rZone07_BotHeaterCmd_pct := 0.0; END_IF;
    ELSE
        rZone07_BotHeaterCmd_pct := 0.0;
    END_IF;
    (* Zone 07 Forced Convection Recirculation Blower VFD Command [%] *)
    IF (ePackMLState = 6) OR (ePackMLState = 3) THEN
        rZone07_BlowerCmd_pct := 65.0;
    ELSE
        rZone07_BlowerCmd_pct := 45.0;
    END_IF;
    (* --- Zone 08 Top & Bottom Independent PID Loops --- *)
    IF NOT bZone08_Top_SensorFlt THEN
        rTmpVal := rZone08_TopSP_degC - rZone08_Top_Filt_degC;
        rTmpSum := (rZone08_Top_Filt_degC - rPID_Z08_Top_PrevPV) / rTs_s;
        rPID_Z08_Top_D_Filt := rPID_Z08_Top_D_Filt + (rTs_s / (0.25 + rTs_s)) * (rTmpSum - rPID_Z08_Top_D_Filt);
        rPID_Z08_Top_PrevPV := rZone08_Top_Filt_degC;
        IF iActiveBoardZone = 8 THEN rPID_Z08_Top_FF := 4.2 + 0.12*(u_k[1]-u_ref[1]); ELSE rPID_Z08_Top_FF := 0.12*(u_k[1]-u_ref[1]); END_IF;
        rTmpSum := (rPID_Z08_Top_Kp * rTmpVal) + rPID_Z08_Top_Int - (rPID_Z08_Top_Kd * rPID_Z08_Top_D_Filt) + rPID_Z08_Top_FF;
        IF ((rTmpSum < 100.0) AND (rTmpVal > 0.0)) OR ((rTmpSum > 0.0) AND (rTmpVal < 0.0)) THEN
            rPID_Z08_Top_Int := LIMIT(-35.0, rPID_Z08_Top_Int + (rPID_Z08_Top_Ki * rTmpVal * rTs_s), 65.0);
        END_IF;
        rPID_Z08_Top_Out := LIMIT(0.0, (rPID_Z08_Top_Kp * rTmpVal) + rPID_Z08_Top_Int - (rPID_Z08_Top_Kd * rPID_Z08_Top_D_Filt) + rPID_Z08_Top_FF, 100.0);
        IF (ePackMLState = 5) OR (ePackMLState = 11) THEN rZone08_TopHeaterCmd_pct := rPID_Z08_Top_Out * 0.85; ELSE rZone08_TopHeaterCmd_pct := rPID_Z08_Top_Out; END_IF;
        IF bZone08_Top_SCR_Flt THEN rZone08_TopHeaterCmd_pct := 0.0; END_IF;
    ELSE
        rZone08_TopHeaterCmd_pct := 0.0;
    END_IF;
    IF NOT bZone08_Bot_SensorFlt THEN
        rTmpVal := rZone08_BotSP_degC - rZone08_Bot_Filt_degC;
        rTmpSum := (rZone08_Bot_Filt_degC - rPID_Z08_Bot_PrevPV) / rTs_s;
        rPID_Z08_Bot_D_Filt := rPID_Z08_Bot_D_Filt + (rTs_s / (0.25 + rTs_s)) * (rTmpSum - rPID_Z08_Bot_D_Filt);
        rPID_Z08_Bot_PrevPV := rZone08_Bot_Filt_degC;
        IF iActiveBoardZone = 8 THEN rPID_Z08_Bot_FF := 4.2 + 0.12*(u_k[1]-u_ref[1]); ELSE rPID_Z08_Bot_FF := 0.12*(u_k[1]-u_ref[1]); END_IF;
        rTmpSum := (rPID_Z08_Bot_Kp * rTmpVal) + rPID_Z08_Bot_Int - (rPID_Z08_Bot_Kd * rPID_Z08_Bot_D_Filt) + rPID_Z08_Bot_FF;
        IF ((rTmpSum < 100.0) AND (rTmpVal > 0.0)) OR ((rTmpSum > 0.0) AND (rTmpVal < 0.0)) THEN
            rPID_Z08_Bot_Int := LIMIT(-35.0, rPID_Z08_Bot_Int + (rPID_Z08_Bot_Ki * rTmpVal * rTs_s), 65.0);
        END_IF;
        rPID_Z08_Bot_Out := LIMIT(0.0, (rPID_Z08_Bot_Kp * rTmpVal) + rPID_Z08_Bot_Int - (rPID_Z08_Bot_Kd * rPID_Z08_Bot_D_Filt) + rPID_Z08_Bot_FF, 100.0);
        IF (ePackMLState = 5) OR (ePackMLState = 11) THEN rZone08_BotHeaterCmd_pct := rPID_Z08_Bot_Out * 0.85; ELSE rZone08_BotHeaterCmd_pct := rPID_Z08_Bot_Out; END_IF;
        IF bZone08_Bot_SCR_Flt THEN rZone08_BotHeaterCmd_pct := 0.0; END_IF;
    ELSE
        rZone08_BotHeaterCmd_pct := 0.0;
    END_IF;
    (* Zone 08 Forced Convection Recirculation Blower VFD Command [%] *)
    IF (ePackMLState = 6) OR (ePackMLState = 3) THEN
        rZone08_BlowerCmd_pct := 65.0;
    ELSE
        rZone08_BlowerCmd_pct := 45.0;
    END_IF;
    (* --- Zone 09 Top & Bottom Independent PID Loops --- *)
    IF NOT bZone09_Top_SensorFlt THEN
        rTmpVal := rZone09_TopSP_degC - rZone09_Top_Filt_degC;
        rTmpSum := (rZone09_Top_Filt_degC - rPID_Z09_Top_PrevPV) / rTs_s;
        rPID_Z09_Top_D_Filt := rPID_Z09_Top_D_Filt + (rTs_s / (0.25 + rTs_s)) * (rTmpSum - rPID_Z09_Top_D_Filt);
        rPID_Z09_Top_PrevPV := rZone09_Top_Filt_degC;
        IF iActiveBoardZone = 9 THEN rPID_Z09_Top_FF := 4.2 + 0.12*(u_k[2]-u_ref[2]); ELSE rPID_Z09_Top_FF := 0.12*(u_k[2]-u_ref[2]); END_IF;
        rTmpSum := (rPID_Z09_Top_Kp * rTmpVal) + rPID_Z09_Top_Int - (rPID_Z09_Top_Kd * rPID_Z09_Top_D_Filt) + rPID_Z09_Top_FF;
        IF ((rTmpSum < 100.0) AND (rTmpVal > 0.0)) OR ((rTmpSum > 0.0) AND (rTmpVal < 0.0)) THEN
            rPID_Z09_Top_Int := LIMIT(-35.0, rPID_Z09_Top_Int + (rPID_Z09_Top_Ki * rTmpVal * rTs_s), 65.0);
        END_IF;
        rPID_Z09_Top_Out := LIMIT(0.0, (rPID_Z09_Top_Kp * rTmpVal) + rPID_Z09_Top_Int - (rPID_Z09_Top_Kd * rPID_Z09_Top_D_Filt) + rPID_Z09_Top_FF, 100.0);
        IF (ePackMLState = 5) OR (ePackMLState = 11) THEN rZone09_TopHeaterCmd_pct := rPID_Z09_Top_Out * 0.85; ELSE rZone09_TopHeaterCmd_pct := rPID_Z09_Top_Out; END_IF;
        IF bZone09_Top_SCR_Flt THEN rZone09_TopHeaterCmd_pct := 0.0; END_IF;
    ELSE
        rZone09_TopHeaterCmd_pct := 0.0;
    END_IF;
    IF NOT bZone09_Bot_SensorFlt THEN
        rTmpVal := rZone09_BotSP_degC - rZone09_Bot_Filt_degC;
        rTmpSum := (rZone09_Bot_Filt_degC - rPID_Z09_Bot_PrevPV) / rTs_s;
        rPID_Z09_Bot_D_Filt := rPID_Z09_Bot_D_Filt + (rTs_s / (0.25 + rTs_s)) * (rTmpSum - rPID_Z09_Bot_D_Filt);
        rPID_Z09_Bot_PrevPV := rZone09_Bot_Filt_degC;
        IF iActiveBoardZone = 9 THEN rPID_Z09_Bot_FF := 4.2 + 0.12*(u_k[2]-u_ref[2]); ELSE rPID_Z09_Bot_FF := 0.12*(u_k[2]-u_ref[2]); END_IF;
        rTmpSum := (rPID_Z09_Bot_Kp * rTmpVal) + rPID_Z09_Bot_Int - (rPID_Z09_Bot_Kd * rPID_Z09_Bot_D_Filt) + rPID_Z09_Bot_FF;
        IF ((rTmpSum < 100.0) AND (rTmpVal > 0.0)) OR ((rTmpSum > 0.0) AND (rTmpVal < 0.0)) THEN
            rPID_Z09_Bot_Int := LIMIT(-35.0, rPID_Z09_Bot_Int + (rPID_Z09_Bot_Ki * rTmpVal * rTs_s), 65.0);
        END_IF;
        rPID_Z09_Bot_Out := LIMIT(0.0, (rPID_Z09_Bot_Kp * rTmpVal) + rPID_Z09_Bot_Int - (rPID_Z09_Bot_Kd * rPID_Z09_Bot_D_Filt) + rPID_Z09_Bot_FF, 100.0);
        IF (ePackMLState = 5) OR (ePackMLState = 11) THEN rZone09_BotHeaterCmd_pct := rPID_Z09_Bot_Out * 0.85; ELSE rZone09_BotHeaterCmd_pct := rPID_Z09_Bot_Out; END_IF;
        IF bZone09_Bot_SCR_Flt THEN rZone09_BotHeaterCmd_pct := 0.0; END_IF;
    ELSE
        rZone09_BotHeaterCmd_pct := 0.0;
    END_IF;
    (* Zone 09 Forced Convection Recirculation Blower VFD Command [%] *)
    IF (ePackMLState = 6) OR (ePackMLState = 3) THEN
        rZone09_BlowerCmd_pct := 82.0;
    ELSE
        rZone09_BlowerCmd_pct := 45.0;
    END_IF;
    (* --- Zone 10 Top & Bottom Independent PID Loops --- *)
    IF NOT bZone10_Top_SensorFlt THEN
        rTmpVal := rZone10_TopSP_degC - rZone10_Top_Filt_degC;
        rTmpSum := (rZone10_Top_Filt_degC - rPID_Z10_Top_PrevPV) / rTs_s;
        rPID_Z10_Top_D_Filt := rPID_Z10_Top_D_Filt + (rTs_s / (0.25 + rTs_s)) * (rTmpSum - rPID_Z10_Top_D_Filt);
        rPID_Z10_Top_PrevPV := rZone10_Top_Filt_degC;
        IF iActiveBoardZone = 10 THEN rPID_Z10_Top_FF := 4.2 + 0.12*(u_k[2]-u_ref[2]); ELSE rPID_Z10_Top_FF := 0.12*(u_k[2]-u_ref[2]); END_IF;
        rTmpSum := (rPID_Z10_Top_Kp * rTmpVal) + rPID_Z10_Top_Int - (rPID_Z10_Top_Kd * rPID_Z10_Top_D_Filt) + rPID_Z10_Top_FF;
        IF ((rTmpSum < 100.0) AND (rTmpVal > 0.0)) OR ((rTmpSum > 0.0) AND (rTmpVal < 0.0)) THEN
            rPID_Z10_Top_Int := LIMIT(-35.0, rPID_Z10_Top_Int + (rPID_Z10_Top_Ki * rTmpVal * rTs_s), 65.0);
        END_IF;
        rPID_Z10_Top_Out := LIMIT(0.0, (rPID_Z10_Top_Kp * rTmpVal) + rPID_Z10_Top_Int - (rPID_Z10_Top_Kd * rPID_Z10_Top_D_Filt) + rPID_Z10_Top_FF, 100.0);
        IF (ePackMLState = 5) OR (ePackMLState = 11) THEN rZone10_TopHeaterCmd_pct := rPID_Z10_Top_Out * 0.85; ELSE rZone10_TopHeaterCmd_pct := rPID_Z10_Top_Out; END_IF;
        IF bZone10_Top_SCR_Flt THEN rZone10_TopHeaterCmd_pct := 0.0; END_IF;
    ELSE
        rZone10_TopHeaterCmd_pct := 0.0;
    END_IF;
    IF NOT bZone10_Bot_SensorFlt THEN
        rTmpVal := rZone10_BotSP_degC - rZone10_Bot_Filt_degC;
        rTmpSum := (rZone10_Bot_Filt_degC - rPID_Z10_Bot_PrevPV) / rTs_s;
        rPID_Z10_Bot_D_Filt := rPID_Z10_Bot_D_Filt + (rTs_s / (0.25 + rTs_s)) * (rTmpSum - rPID_Z10_Bot_D_Filt);
        rPID_Z10_Bot_PrevPV := rZone10_Bot_Filt_degC;
        IF iActiveBoardZone = 10 THEN rPID_Z10_Bot_FF := 4.2 + 0.12*(u_k[2]-u_ref[2]); ELSE rPID_Z10_Bot_FF := 0.12*(u_k[2]-u_ref[2]); END_IF;
        rTmpSum := (rPID_Z10_Bot_Kp * rTmpVal) + rPID_Z10_Bot_Int - (rPID_Z10_Bot_Kd * rPID_Z10_Bot_D_Filt) + rPID_Z10_Bot_FF;
        IF ((rTmpSum < 100.0) AND (rTmpVal > 0.0)) OR ((rTmpSum > 0.0) AND (rTmpVal < 0.0)) THEN
            rPID_Z10_Bot_Int := LIMIT(-35.0, rPID_Z10_Bot_Int + (rPID_Z10_Bot_Ki * rTmpVal * rTs_s), 65.0);
        END_IF;
        rPID_Z10_Bot_Out := LIMIT(0.0, (rPID_Z10_Bot_Kp * rTmpVal) + rPID_Z10_Bot_Int - (rPID_Z10_Bot_Kd * rPID_Z10_Bot_D_Filt) + rPID_Z10_Bot_FF, 100.0);
        IF (ePackMLState = 5) OR (ePackMLState = 11) THEN rZone10_BotHeaterCmd_pct := rPID_Z10_Bot_Out * 0.85; ELSE rZone10_BotHeaterCmd_pct := rPID_Z10_Bot_Out; END_IF;
        IF bZone10_Bot_SCR_Flt THEN rZone10_BotHeaterCmd_pct := 0.0; END_IF;
    ELSE
        rZone10_BotHeaterCmd_pct := 0.0;
    END_IF;
    (* Zone 10 Forced Convection Recirculation Blower VFD Command [%] *)
    IF (ePackMLState = 6) OR (ePackMLState = 3) THEN
        rZone10_BlowerCmd_pct := 82.0;
    ELSE
        rZone10_BlowerCmd_pct := 45.0;
    END_IF;
    (* --- Zone 11 Top & Bottom Independent PID Loops --- *)
    IF NOT bZone11_Top_SensorFlt THEN
        rTmpVal := rZone11_TopSP_degC - rZone11_Top_Filt_degC;
        rTmpSum := (rZone11_Top_Filt_degC - rPID_Z11_Top_PrevPV) / rTs_s;
        rPID_Z11_Top_D_Filt := rPID_Z11_Top_D_Filt + (rTs_s / (0.25 + rTs_s)) * (rTmpSum - rPID_Z11_Top_D_Filt);
        rPID_Z11_Top_PrevPV := rZone11_Top_Filt_degC;
        IF iActiveBoardZone = 11 THEN rPID_Z11_Top_FF := 4.2 + 0.12*(u_k[2]-u_ref[2]); ELSE rPID_Z11_Top_FF := 0.12*(u_k[2]-u_ref[2]); END_IF;
        rTmpSum := (rPID_Z11_Top_Kp * rTmpVal) + rPID_Z11_Top_Int - (rPID_Z11_Top_Kd * rPID_Z11_Top_D_Filt) + rPID_Z11_Top_FF;
        IF ((rTmpSum < 100.0) AND (rTmpVal > 0.0)) OR ((rTmpSum > 0.0) AND (rTmpVal < 0.0)) THEN
            rPID_Z11_Top_Int := LIMIT(-35.0, rPID_Z11_Top_Int + (rPID_Z11_Top_Ki * rTmpVal * rTs_s), 65.0);
        END_IF;
        rPID_Z11_Top_Out := LIMIT(0.0, (rPID_Z11_Top_Kp * rTmpVal) + rPID_Z11_Top_Int - (rPID_Z11_Top_Kd * rPID_Z11_Top_D_Filt) + rPID_Z11_Top_FF, 100.0);
        IF (ePackMLState = 5) OR (ePackMLState = 11) THEN rZone11_TopHeaterCmd_pct := rPID_Z11_Top_Out * 0.85; ELSE rZone11_TopHeaterCmd_pct := rPID_Z11_Top_Out; END_IF;
        IF bZone11_Top_SCR_Flt THEN rZone11_TopHeaterCmd_pct := 0.0; END_IF;
    ELSE
        rZone11_TopHeaterCmd_pct := 0.0;
    END_IF;
    IF NOT bZone11_Bot_SensorFlt THEN
        rTmpVal := rZone11_BotSP_degC - rZone11_Bot_Filt_degC;
        rTmpSum := (rZone11_Bot_Filt_degC - rPID_Z11_Bot_PrevPV) / rTs_s;
        rPID_Z11_Bot_D_Filt := rPID_Z11_Bot_D_Filt + (rTs_s / (0.25 + rTs_s)) * (rTmpSum - rPID_Z11_Bot_D_Filt);
        rPID_Z11_Bot_PrevPV := rZone11_Bot_Filt_degC;
        IF iActiveBoardZone = 11 THEN rPID_Z11_Bot_FF := 4.2 + 0.12*(u_k[2]-u_ref[2]); ELSE rPID_Z11_Bot_FF := 0.12*(u_k[2]-u_ref[2]); END_IF;
        rTmpSum := (rPID_Z11_Bot_Kp * rTmpVal) + rPID_Z11_Bot_Int - (rPID_Z11_Bot_Kd * rPID_Z11_Bot_D_Filt) + rPID_Z11_Bot_FF;
        IF ((rTmpSum < 100.0) AND (rTmpVal > 0.0)) OR ((rTmpSum > 0.0) AND (rTmpVal < 0.0)) THEN
            rPID_Z11_Bot_Int := LIMIT(-35.0, rPID_Z11_Bot_Int + (rPID_Z11_Bot_Ki * rTmpVal * rTs_s), 65.0);
        END_IF;
        rPID_Z11_Bot_Out := LIMIT(0.0, (rPID_Z11_Bot_Kp * rTmpVal) + rPID_Z11_Bot_Int - (rPID_Z11_Bot_Kd * rPID_Z11_Bot_D_Filt) + rPID_Z11_Bot_FF, 100.0);
        IF (ePackMLState = 5) OR (ePackMLState = 11) THEN rZone11_BotHeaterCmd_pct := rPID_Z11_Bot_Out * 0.85; ELSE rZone11_BotHeaterCmd_pct := rPID_Z11_Bot_Out; END_IF;
        IF bZone11_Bot_SCR_Flt THEN rZone11_BotHeaterCmd_pct := 0.0; END_IF;
    ELSE
        rZone11_BotHeaterCmd_pct := 0.0;
    END_IF;
    (* Zone 11 Forced Convection Recirculation Blower VFD Command [%] *)
    IF (ePackMLState = 6) OR (ePackMLState = 3) THEN
        rZone11_BlowerCmd_pct := 82.0;
    ELSE
        rZone11_BlowerCmd_pct := 45.0;
    END_IF;
    (* --- Zone 12 Top & Bottom Independent PID Loops --- *)
    IF NOT bZone12_Top_SensorFlt THEN
        rTmpVal := rZone12_TopSP_degC - rZone12_Top_Filt_degC;
        rTmpSum := (rZone12_Top_Filt_degC - rPID_Z12_Top_PrevPV) / rTs_s;
        rPID_Z12_Top_D_Filt := rPID_Z12_Top_D_Filt + (rTs_s / (0.25 + rTs_s)) * (rTmpSum - rPID_Z12_Top_D_Filt);
        rPID_Z12_Top_PrevPV := rZone12_Top_Filt_degC;
        IF iActiveBoardZone = 12 THEN rPID_Z12_Top_FF := 4.2 + 0.12*(u_k[3]-u_ref[3]); ELSE rPID_Z12_Top_FF := 0.12*(u_k[3]-u_ref[3]); END_IF;
        rTmpSum := (rPID_Z12_Top_Kp * rTmpVal) + rPID_Z12_Top_Int - (rPID_Z12_Top_Kd * rPID_Z12_Top_D_Filt) + rPID_Z12_Top_FF;
        IF ((rTmpSum < 100.0) AND (rTmpVal > 0.0)) OR ((rTmpSum > 0.0) AND (rTmpVal < 0.0)) THEN
            rPID_Z12_Top_Int := LIMIT(-35.0, rPID_Z12_Top_Int + (rPID_Z12_Top_Ki * rTmpVal * rTs_s), 65.0);
        END_IF;
        rPID_Z12_Top_Out := LIMIT(0.0, (rPID_Z12_Top_Kp * rTmpVal) + rPID_Z12_Top_Int - (rPID_Z12_Top_Kd * rPID_Z12_Top_D_Filt) + rPID_Z12_Top_FF, 100.0);
        IF (ePackMLState = 5) OR (ePackMLState = 11) THEN rZone12_TopHeaterCmd_pct := rPID_Z12_Top_Out * 0.85; ELSE rZone12_TopHeaterCmd_pct := rPID_Z12_Top_Out; END_IF;
        IF bZone12_Top_SCR_Flt THEN rZone12_TopHeaterCmd_pct := 0.0; END_IF;
    ELSE
        rZone12_TopHeaterCmd_pct := 0.0;
    END_IF;
    IF NOT bZone12_Bot_SensorFlt THEN
        rTmpVal := rZone12_BotSP_degC - rZone12_Bot_Filt_degC;
        rTmpSum := (rZone12_Bot_Filt_degC - rPID_Z12_Bot_PrevPV) / rTs_s;
        rPID_Z12_Bot_D_Filt := rPID_Z12_Bot_D_Filt + (rTs_s / (0.25 + rTs_s)) * (rTmpSum - rPID_Z12_Bot_D_Filt);
        rPID_Z12_Bot_PrevPV := rZone12_Bot_Filt_degC;
        IF iActiveBoardZone = 12 THEN rPID_Z12_Bot_FF := 4.2 + 0.12*(u_k[3]-u_ref[3]); ELSE rPID_Z12_Bot_FF := 0.12*(u_k[3]-u_ref[3]); END_IF;
        rTmpSum := (rPID_Z12_Bot_Kp * rTmpVal) + rPID_Z12_Bot_Int - (rPID_Z12_Bot_Kd * rPID_Z12_Bot_D_Filt) + rPID_Z12_Bot_FF;
        IF ((rTmpSum < 100.0) AND (rTmpVal > 0.0)) OR ((rTmpSum > 0.0) AND (rTmpVal < 0.0)) THEN
            rPID_Z12_Bot_Int := LIMIT(-35.0, rPID_Z12_Bot_Int + (rPID_Z12_Bot_Ki * rTmpVal * rTs_s), 65.0);
        END_IF;
        rPID_Z12_Bot_Out := LIMIT(0.0, (rPID_Z12_Bot_Kp * rTmpVal) + rPID_Z12_Bot_Int - (rPID_Z12_Bot_Kd * rPID_Z12_Bot_D_Filt) + rPID_Z12_Bot_FF, 100.0);
        IF (ePackMLState = 5) OR (ePackMLState = 11) THEN rZone12_BotHeaterCmd_pct := rPID_Z12_Bot_Out * 0.85; ELSE rZone12_BotHeaterCmd_pct := rPID_Z12_Bot_Out; END_IF;
        IF bZone12_Bot_SCR_Flt THEN rZone12_BotHeaterCmd_pct := 0.0; END_IF;
    ELSE
        rZone12_BotHeaterCmd_pct := 0.0;
    END_IF;
    (* Zone 12 Forced Convection Recirculation Blower VFD Command [%] *)
    IF (ePackMLState = 6) OR (ePackMLState = 3) THEN
        rZone12_BlowerCmd_pct := 82.0;
    ELSE
        rZone12_BlowerCmd_pct := 45.0;
    END_IF;
    (* --- Zone 13 Top & Bottom Independent PID Loops --- *)
    IF NOT bZone13_Top_SensorFlt THEN
        rTmpVal := rZone13_TopSP_degC - rZone13_Top_Filt_degC;
        rTmpSum := (rZone13_Top_Filt_degC - rPID_Z13_Top_PrevPV) / rTs_s;
        rPID_Z13_Top_D_Filt := rPID_Z13_Top_D_Filt + (rTs_s / (0.25 + rTs_s)) * (rTmpSum - rPID_Z13_Top_D_Filt);
        rPID_Z13_Top_PrevPV := rZone13_Top_Filt_degC;
        IF iActiveBoardZone = 13 THEN rPID_Z13_Top_FF := 4.2 + 0.12*(u_k[3]-u_ref[3]); ELSE rPID_Z13_Top_FF := 0.12*(u_k[3]-u_ref[3]); END_IF;
        rTmpSum := (rPID_Z13_Top_Kp * rTmpVal) + rPID_Z13_Top_Int - (rPID_Z13_Top_Kd * rPID_Z13_Top_D_Filt) + rPID_Z13_Top_FF;
        IF ((rTmpSum < 100.0) AND (rTmpVal > 0.0)) OR ((rTmpSum > 0.0) AND (rTmpVal < 0.0)) THEN
            rPID_Z13_Top_Int := LIMIT(-35.0, rPID_Z13_Top_Int + (rPID_Z13_Top_Ki * rTmpVal * rTs_s), 65.0);
        END_IF;
        rPID_Z13_Top_Out := LIMIT(0.0, (rPID_Z13_Top_Kp * rTmpVal) + rPID_Z13_Top_Int - (rPID_Z13_Top_Kd * rPID_Z13_Top_D_Filt) + rPID_Z13_Top_FF, 100.0);
        IF (ePackMLState = 5) OR (ePackMLState = 11) THEN rZone13_TopHeaterCmd_pct := rPID_Z13_Top_Out * 0.85; ELSE rZone13_TopHeaterCmd_pct := rPID_Z13_Top_Out; END_IF;
        IF bZone13_Top_SCR_Flt THEN rZone13_TopHeaterCmd_pct := 0.0; END_IF;
    ELSE
        rZone13_TopHeaterCmd_pct := 0.0;
    END_IF;
    IF NOT bZone13_Bot_SensorFlt THEN
        rTmpVal := rZone13_BotSP_degC - rZone13_Bot_Filt_degC;
        rTmpSum := (rZone13_Bot_Filt_degC - rPID_Z13_Bot_PrevPV) / rTs_s;
        rPID_Z13_Bot_D_Filt := rPID_Z13_Bot_D_Filt + (rTs_s / (0.25 + rTs_s)) * (rTmpSum - rPID_Z13_Bot_D_Filt);
        rPID_Z13_Bot_PrevPV := rZone13_Bot_Filt_degC;
        IF iActiveBoardZone = 13 THEN rPID_Z13_Bot_FF := 4.2 + 0.12*(u_k[3]-u_ref[3]); ELSE rPID_Z13_Bot_FF := 0.12*(u_k[3]-u_ref[3]); END_IF;
        rTmpSum := (rPID_Z13_Bot_Kp * rTmpVal) + rPID_Z13_Bot_Int - (rPID_Z13_Bot_Kd * rPID_Z13_Bot_D_Filt) + rPID_Z13_Bot_FF;
        IF ((rTmpSum < 100.0) AND (rTmpVal > 0.0)) OR ((rTmpSum > 0.0) AND (rTmpVal < 0.0)) THEN
            rPID_Z13_Bot_Int := LIMIT(-35.0, rPID_Z13_Bot_Int + (rPID_Z13_Bot_Ki * rTmpVal * rTs_s), 65.0);
        END_IF;
        rPID_Z13_Bot_Out := LIMIT(0.0, (rPID_Z13_Bot_Kp * rTmpVal) + rPID_Z13_Bot_Int - (rPID_Z13_Bot_Kd * rPID_Z13_Bot_D_Filt) + rPID_Z13_Bot_FF, 100.0);
        IF (ePackMLState = 5) OR (ePackMLState = 11) THEN rZone13_BotHeaterCmd_pct := rPID_Z13_Bot_Out * 0.85; ELSE rZone13_BotHeaterCmd_pct := rPID_Z13_Bot_Out; END_IF;
        IF bZone13_Bot_SCR_Flt THEN rZone13_BotHeaterCmd_pct := 0.0; END_IF;
    ELSE
        rZone13_BotHeaterCmd_pct := 0.0;
    END_IF;
    (* Zone 13 Forced Convection Recirculation Blower VFD Command [%] *)
    IF (ePackMLState = 6) OR (ePackMLState = 3) THEN
        rZone13_BlowerCmd_pct := 82.0;
    ELSE
        rZone13_BlowerCmd_pct := 45.0;
    END_IF;
    (* --- Zone 14 Top & Bottom Independent PID Loops --- *)
    IF NOT bZone14_Top_SensorFlt THEN
        rTmpVal := rZone14_TopSP_degC - rZone14_Top_Filt_degC;
        rTmpSum := (rZone14_Top_Filt_degC - rPID_Z14_Top_PrevPV) / rTs_s;
        rPID_Z14_Top_D_Filt := rPID_Z14_Top_D_Filt + (rTs_s / (0.25 + rTs_s)) * (rTmpSum - rPID_Z14_Top_D_Filt);
        rPID_Z14_Top_PrevPV := rZone14_Top_Filt_degC;
        IF iActiveBoardZone = 14 THEN rPID_Z14_Top_FF := 4.2 + 0.12*(u_k[3]-u_ref[3]); ELSE rPID_Z14_Top_FF := 0.12*(u_k[3]-u_ref[3]); END_IF;
        rTmpSum := (rPID_Z14_Top_Kp * rTmpVal) + rPID_Z14_Top_Int - (rPID_Z14_Top_Kd * rPID_Z14_Top_D_Filt) + rPID_Z14_Top_FF;
        IF ((rTmpSum < 100.0) AND (rTmpVal > 0.0)) OR ((rTmpSum > 0.0) AND (rTmpVal < 0.0)) THEN
            rPID_Z14_Top_Int := LIMIT(-35.0, rPID_Z14_Top_Int + (rPID_Z14_Top_Ki * rTmpVal * rTs_s), 65.0);
        END_IF;
        rPID_Z14_Top_Out := LIMIT(0.0, (rPID_Z14_Top_Kp * rTmpVal) + rPID_Z14_Top_Int - (rPID_Z14_Top_Kd * rPID_Z14_Top_D_Filt) + rPID_Z14_Top_FF, 100.0);
        IF (ePackMLState = 5) OR (ePackMLState = 11) THEN rZone14_TopHeaterCmd_pct := rPID_Z14_Top_Out * 0.85; ELSE rZone14_TopHeaterCmd_pct := rPID_Z14_Top_Out; END_IF;
        IF bZone14_Top_SCR_Flt THEN rZone14_TopHeaterCmd_pct := 0.0; END_IF;
    ELSE
        rZone14_TopHeaterCmd_pct := 0.0;
    END_IF;
    IF NOT bZone14_Bot_SensorFlt THEN
        rTmpVal := rZone14_BotSP_degC - rZone14_Bot_Filt_degC;
        rTmpSum := (rZone14_Bot_Filt_degC - rPID_Z14_Bot_PrevPV) / rTs_s;
        rPID_Z14_Bot_D_Filt := rPID_Z14_Bot_D_Filt + (rTs_s / (0.25 + rTs_s)) * (rTmpSum - rPID_Z14_Bot_D_Filt);
        rPID_Z14_Bot_PrevPV := rZone14_Bot_Filt_degC;
        IF iActiveBoardZone = 14 THEN rPID_Z14_Bot_FF := 4.2 + 0.12*(u_k[3]-u_ref[3]); ELSE rPID_Z14_Bot_FF := 0.12*(u_k[3]-u_ref[3]); END_IF;
        rTmpSum := (rPID_Z14_Bot_Kp * rTmpVal) + rPID_Z14_Bot_Int - (rPID_Z14_Bot_Kd * rPID_Z14_Bot_D_Filt) + rPID_Z14_Bot_FF;
        IF ((rTmpSum < 100.0) AND (rTmpVal > 0.0)) OR ((rTmpSum > 0.0) AND (rTmpVal < 0.0)) THEN
            rPID_Z14_Bot_Int := LIMIT(-35.0, rPID_Z14_Bot_Int + (rPID_Z14_Bot_Ki * rTmpVal * rTs_s), 65.0);
        END_IF;
        rPID_Z14_Bot_Out := LIMIT(0.0, (rPID_Z14_Bot_Kp * rTmpVal) + rPID_Z14_Bot_Int - (rPID_Z14_Bot_Kd * rPID_Z14_Bot_D_Filt) + rPID_Z14_Bot_FF, 100.0);
        IF (ePackMLState = 5) OR (ePackMLState = 11) THEN rZone14_BotHeaterCmd_pct := rPID_Z14_Bot_Out * 0.85; ELSE rZone14_BotHeaterCmd_pct := rPID_Z14_Bot_Out; END_IF;
        IF bZone14_Bot_SCR_Flt THEN rZone14_BotHeaterCmd_pct := 0.0; END_IF;
    ELSE
        rZone14_BotHeaterCmd_pct := 0.0;
    END_IF;
    (* Zone 14 Forced Convection Recirculation Blower VFD Command [%] *)
    IF (ePackMLState = 6) OR (ePackMLState = 3) THEN
        rZone14_BlowerCmd_pct := 82.0;
    ELSE
        rZone14_BlowerCmd_pct := 45.0;
    END_IF;
    (* --- Zone 15 Top & Bottom Independent PID Loops --- *)
    IF NOT bZone15_Top_SensorFlt THEN
        rTmpVal := rZone15_TopSP_degC - rZone15_Top_Filt_degC;
        rTmpSum := (rZone15_Top_Filt_degC - rPID_Z15_Top_PrevPV) / rTs_s;
        rPID_Z15_Top_D_Filt := rPID_Z15_Top_D_Filt + (rTs_s / (0.25 + rTs_s)) * (rTmpSum - rPID_Z15_Top_D_Filt);
        rPID_Z15_Top_PrevPV := rZone15_Top_Filt_degC;
        IF iActiveBoardZone = 15 THEN rPID_Z15_Top_FF := 4.2 + 0.12*(u_k[3]-u_ref[3]); ELSE rPID_Z15_Top_FF := 0.12*(u_k[3]-u_ref[3]); END_IF;
        rTmpSum := (rPID_Z15_Top_Kp * rTmpVal) + rPID_Z15_Top_Int - (rPID_Z15_Top_Kd * rPID_Z15_Top_D_Filt) + rPID_Z15_Top_FF;
        IF ((rTmpSum < 100.0) AND (rTmpVal > 0.0)) OR ((rTmpSum > 0.0) AND (rTmpVal < 0.0)) THEN
            rPID_Z15_Top_Int := LIMIT(-35.0, rPID_Z15_Top_Int + (rPID_Z15_Top_Ki * rTmpVal * rTs_s), 65.0);
        END_IF;
        rPID_Z15_Top_Out := LIMIT(0.0, (rPID_Z15_Top_Kp * rTmpVal) + rPID_Z15_Top_Int - (rPID_Z15_Top_Kd * rPID_Z15_Top_D_Filt) + rPID_Z15_Top_FF, 100.0);
        IF (ePackMLState = 5) OR (ePackMLState = 11) THEN rZone15_TopHeaterCmd_pct := rPID_Z15_Top_Out * 0.85; ELSE rZone15_TopHeaterCmd_pct := rPID_Z15_Top_Out; END_IF;
        IF bZone15_Top_SCR_Flt THEN rZone15_TopHeaterCmd_pct := 0.0; END_IF;
    ELSE
        rZone15_TopHeaterCmd_pct := 0.0;
    END_IF;
    IF NOT bZone15_Bot_SensorFlt THEN
        rTmpVal := rZone15_BotSP_degC - rZone15_Bot_Filt_degC;
        rTmpSum := (rZone15_Bot_Filt_degC - rPID_Z15_Bot_PrevPV) / rTs_s;
        rPID_Z15_Bot_D_Filt := rPID_Z15_Bot_D_Filt + (rTs_s / (0.25 + rTs_s)) * (rTmpSum - rPID_Z15_Bot_D_Filt);
        rPID_Z15_Bot_PrevPV := rZone15_Bot_Filt_degC;
        IF iActiveBoardZone = 15 THEN rPID_Z15_Bot_FF := 4.2 + 0.12*(u_k[3]-u_ref[3]); ELSE rPID_Z15_Bot_FF := 0.12*(u_k[3]-u_ref[3]); END_IF;
        rTmpSum := (rPID_Z15_Bot_Kp * rTmpVal) + rPID_Z15_Bot_Int - (rPID_Z15_Bot_Kd * rPID_Z15_Bot_D_Filt) + rPID_Z15_Bot_FF;
        IF ((rTmpSum < 100.0) AND (rTmpVal > 0.0)) OR ((rTmpSum > 0.0) AND (rTmpVal < 0.0)) THEN
            rPID_Z15_Bot_Int := LIMIT(-35.0, rPID_Z15_Bot_Int + (rPID_Z15_Bot_Ki * rTmpVal * rTs_s), 65.0);
        END_IF;
        rPID_Z15_Bot_Out := LIMIT(0.0, (rPID_Z15_Bot_Kp * rTmpVal) + rPID_Z15_Bot_Int - (rPID_Z15_Bot_Kd * rPID_Z15_Bot_D_Filt) + rPID_Z15_Bot_FF, 100.0);
        IF (ePackMLState = 5) OR (ePackMLState = 11) THEN rZone15_BotHeaterCmd_pct := rPID_Z15_Bot_Out * 0.85; ELSE rZone15_BotHeaterCmd_pct := rPID_Z15_Bot_Out; END_IF;
        IF bZone15_Bot_SCR_Flt THEN rZone15_BotHeaterCmd_pct := 0.0; END_IF;
    ELSE
        rZone15_BotHeaterCmd_pct := 0.0;
    END_IF;
    (* Zone 15 Forced Convection Recirculation Blower VFD Command [%] *)
    IF (ePackMLState = 6) OR (ePackMLState = 3) THEN
        rZone15_BlowerCmd_pct := 70.0;
    ELSE
        rZone15_BlowerCmd_pct := 45.0;
    END_IF;
    (* --- Zone 16 Top & Bottom Independent PID Loops --- *)
    IF NOT bZone16_Top_SensorFlt THEN
        rTmpVal := rZone16_TopSP_degC - rZone16_Top_Filt_degC;
        rTmpSum := (rZone16_Top_Filt_degC - rPID_Z16_Top_PrevPV) / rTs_s;
        rPID_Z16_Top_D_Filt := rPID_Z16_Top_D_Filt + (rTs_s / (0.25 + rTs_s)) * (rTmpSum - rPID_Z16_Top_D_Filt);
        rPID_Z16_Top_PrevPV := rZone16_Top_Filt_degC;
        IF iActiveBoardZone = 16 THEN rPID_Z16_Top_FF := 4.2 + 0.12*(u_k[3]-u_ref[3]); ELSE rPID_Z16_Top_FF := 0.12*(u_k[3]-u_ref[3]); END_IF;
        rTmpSum := (rPID_Z16_Top_Kp * rTmpVal) + rPID_Z16_Top_Int - (rPID_Z16_Top_Kd * rPID_Z16_Top_D_Filt) + rPID_Z16_Top_FF;
        IF ((rTmpSum < 100.0) AND (rTmpVal > 0.0)) OR ((rTmpSum > 0.0) AND (rTmpVal < 0.0)) THEN
            rPID_Z16_Top_Int := LIMIT(-35.0, rPID_Z16_Top_Int + (rPID_Z16_Top_Ki * rTmpVal * rTs_s), 65.0);
        END_IF;
        rPID_Z16_Top_Out := LIMIT(0.0, (rPID_Z16_Top_Kp * rTmpVal) + rPID_Z16_Top_Int - (rPID_Z16_Top_Kd * rPID_Z16_Top_D_Filt) + rPID_Z16_Top_FF, 100.0);
        IF (ePackMLState = 5) OR (ePackMLState = 11) THEN rZone16_TopHeaterCmd_pct := rPID_Z16_Top_Out * 0.85; ELSE rZone16_TopHeaterCmd_pct := rPID_Z16_Top_Out; END_IF;
        IF bZone16_Top_SCR_Flt THEN rZone16_TopHeaterCmd_pct := 0.0; END_IF;
    ELSE
        rZone16_TopHeaterCmd_pct := 0.0;
    END_IF;
    IF NOT bZone16_Bot_SensorFlt THEN
        rTmpVal := rZone16_BotSP_degC - rZone16_Bot_Filt_degC;
        rTmpSum := (rZone16_Bot_Filt_degC - rPID_Z16_Bot_PrevPV) / rTs_s;
        rPID_Z16_Bot_D_Filt := rPID_Z16_Bot_D_Filt + (rTs_s / (0.25 + rTs_s)) * (rTmpSum - rPID_Z16_Bot_D_Filt);
        rPID_Z16_Bot_PrevPV := rZone16_Bot_Filt_degC;
        IF iActiveBoardZone = 16 THEN rPID_Z16_Bot_FF := 4.2 + 0.12*(u_k[3]-u_ref[3]); ELSE rPID_Z16_Bot_FF := 0.12*(u_k[3]-u_ref[3]); END_IF;
        rTmpSum := (rPID_Z16_Bot_Kp * rTmpVal) + rPID_Z16_Bot_Int - (rPID_Z16_Bot_Kd * rPID_Z16_Bot_D_Filt) + rPID_Z16_Bot_FF;
        IF ((rTmpSum < 100.0) AND (rTmpVal > 0.0)) OR ((rTmpSum > 0.0) AND (rTmpVal < 0.0)) THEN
            rPID_Z16_Bot_Int := LIMIT(-35.0, rPID_Z16_Bot_Int + (rPID_Z16_Bot_Ki * rTmpVal * rTs_s), 65.0);
        END_IF;
        rPID_Z16_Bot_Out := LIMIT(0.0, (rPID_Z16_Bot_Kp * rTmpVal) + rPID_Z16_Bot_Int - (rPID_Z16_Bot_Kd * rPID_Z16_Bot_D_Filt) + rPID_Z16_Bot_FF, 100.0);
        IF (ePackMLState = 5) OR (ePackMLState = 11) THEN rZone16_BotHeaterCmd_pct := rPID_Z16_Bot_Out * 0.85; ELSE rZone16_BotHeaterCmd_pct := rPID_Z16_Bot_Out; END_IF;
        IF bZone16_Bot_SCR_Flt THEN rZone16_BotHeaterCmd_pct := 0.0; END_IF;
    ELSE
        rZone16_BotHeaterCmd_pct := 0.0;
    END_IF;
    (* Zone 16 Forced Convection Recirculation Blower VFD Command [%] *)
    IF (ePackMLState = 6) OR (ePackMLState = 3) THEN
        rZone16_BlowerCmd_pct := 70.0;
    ELSE
        rZone16_BlowerCmd_pct := 45.0;
    END_IF;
ELSE
    (* Safety Interlock Open or Stopped/Aborted: Zero All 32 SCR Heaters *)
    rZone01_TopHeaterCmd_pct := 0.0; rZone01_BotHeaterCmd_pct := 0.0;
    IF rZone01_Top_Filt_degC > 65.0 THEN rZone01_BlowerCmd_pct := 60.0; ELSE rZone01_BlowerCmd_pct := 0.0; END_IF;
    rZone02_TopHeaterCmd_pct := 0.0; rZone02_BotHeaterCmd_pct := 0.0;
    IF rZone02_Top_Filt_degC > 65.0 THEN rZone02_BlowerCmd_pct := 60.0; ELSE rZone02_BlowerCmd_pct := 0.0; END_IF;
    rZone03_TopHeaterCmd_pct := 0.0; rZone03_BotHeaterCmd_pct := 0.0;
    IF rZone03_Top_Filt_degC > 65.0 THEN rZone03_BlowerCmd_pct := 60.0; ELSE rZone03_BlowerCmd_pct := 0.0; END_IF;
    rZone04_TopHeaterCmd_pct := 0.0; rZone04_BotHeaterCmd_pct := 0.0;
    IF rZone04_Top_Filt_degC > 65.0 THEN rZone04_BlowerCmd_pct := 60.0; ELSE rZone04_BlowerCmd_pct := 0.0; END_IF;
    rZone05_TopHeaterCmd_pct := 0.0; rZone05_BotHeaterCmd_pct := 0.0;
    IF rZone05_Top_Filt_degC > 65.0 THEN rZone05_BlowerCmd_pct := 60.0; ELSE rZone05_BlowerCmd_pct := 0.0; END_IF;
    rZone06_TopHeaterCmd_pct := 0.0; rZone06_BotHeaterCmd_pct := 0.0;
    IF rZone06_Top_Filt_degC > 65.0 THEN rZone06_BlowerCmd_pct := 60.0; ELSE rZone06_BlowerCmd_pct := 0.0; END_IF;
    rZone07_TopHeaterCmd_pct := 0.0; rZone07_BotHeaterCmd_pct := 0.0;
    IF rZone07_Top_Filt_degC > 65.0 THEN rZone07_BlowerCmd_pct := 60.0; ELSE rZone07_BlowerCmd_pct := 0.0; END_IF;
    rZone08_TopHeaterCmd_pct := 0.0; rZone08_BotHeaterCmd_pct := 0.0;
    IF rZone08_Top_Filt_degC > 65.0 THEN rZone08_BlowerCmd_pct := 60.0; ELSE rZone08_BlowerCmd_pct := 0.0; END_IF;
    rZone09_TopHeaterCmd_pct := 0.0; rZone09_BotHeaterCmd_pct := 0.0;
    IF rZone09_Top_Filt_degC > 65.0 THEN rZone09_BlowerCmd_pct := 60.0; ELSE rZone09_BlowerCmd_pct := 0.0; END_IF;
    rZone10_TopHeaterCmd_pct := 0.0; rZone10_BotHeaterCmd_pct := 0.0;
    IF rZone10_Top_Filt_degC > 65.0 THEN rZone10_BlowerCmd_pct := 60.0; ELSE rZone10_BlowerCmd_pct := 0.0; END_IF;
    rZone11_TopHeaterCmd_pct := 0.0; rZone11_BotHeaterCmd_pct := 0.0;
    IF rZone11_Top_Filt_degC > 65.0 THEN rZone11_BlowerCmd_pct := 60.0; ELSE rZone11_BlowerCmd_pct := 0.0; END_IF;
    rZone12_TopHeaterCmd_pct := 0.0; rZone12_BotHeaterCmd_pct := 0.0;
    IF rZone12_Top_Filt_degC > 65.0 THEN rZone12_BlowerCmd_pct := 60.0; ELSE rZone12_BlowerCmd_pct := 0.0; END_IF;
    rZone13_TopHeaterCmd_pct := 0.0; rZone13_BotHeaterCmd_pct := 0.0;
    IF rZone13_Top_Filt_degC > 65.0 THEN rZone13_BlowerCmd_pct := 60.0; ELSE rZone13_BlowerCmd_pct := 0.0; END_IF;
    rZone14_TopHeaterCmd_pct := 0.0; rZone14_BotHeaterCmd_pct := 0.0;
    IF rZone14_Top_Filt_degC > 65.0 THEN rZone14_BlowerCmd_pct := 60.0; ELSE rZone14_BlowerCmd_pct := 0.0; END_IF;
    rZone15_TopHeaterCmd_pct := 0.0; rZone15_BotHeaterCmd_pct := 0.0;
    IF rZone15_Top_Filt_degC > 65.0 THEN rZone15_BlowerCmd_pct := 60.0; ELSE rZone15_BlowerCmd_pct := 0.0; END_IF;
    rZone16_TopHeaterCmd_pct := 0.0; rZone16_BotHeaterCmd_pct := 0.0;
    IF rZone16_Top_Filt_degC > 65.0 THEN rZone16_BlowerCmd_pct := 60.0; ELSE rZone16_BlowerCmd_pct := 0.0; END_IF;
END_IF;

(* ============================================================================ *)
(* PHASE 3F: DUAL WATER-COOLED RADIATORS, N2 O2 CASCADE & CONVEYOR SYNC         *)
(* ============================================================================ *)
(* --- 1. Cooling Zones 1 & 2 Proportional Chilled Water + Dewpoint Guard --- *)
IF (ePackMLState = 6) OR (ePackMLState = 3) OR (ePackMLState = 7) OR (ePackMLState = 16) THEN
    (* Cooling Zone 1 Reverse-Acting PID + MPC u_k[4] Trim *)
    rTmpVal := rCool1_AirTemp_degC - rCool1_SP_degC;
    rPID_Cool1_Int := LIMIT(0.0, rPID_Cool1_Int + 0.16 * rTmpVal * rTs_s, 75.0);
    rCool1_WaterValveCmd_pct := LIMIT(5.0, (4.2 * rTmpVal) + rPID_Cool1_Int + 0.25 * u_k[4], 100.0);
    rCool1_BlowerCmd_pct     := 85.0;

    (* Cooling Zone 2 Reverse-Acting PID + MPC u_k[5] Trim *)
    rTmpVal := rCool2_AirTemp_degC - rCool2_SP_degC;
    rPID_Cool2_Int := LIMIT(0.0, rPID_Cool2_Int + 0.14 * rTmpVal * rTs_s, 75.0);
    rCool2_WaterValveCmd_pct := LIMIT(5.0, (4.0 * rTmpVal) + rPID_Cool2_Int + 0.25 * u_k[5], 100.0);
    rCool2_BlowerCmd_pct     := 80.0;

    (* Dynamic Dewpoint Condensation Protection: limit cooling if supply approaches dewpoint + 2.0 deg C *)
    IF rChillerSupplyTemp_degC < (rAmbientDewpoint_degC + 2.0) THEN
        rCool1_WaterValveCmd_pct := MIN(rCool1_WaterValveCmd_pct, 20.0);
        rCool2_WaterValveCmd_pct := MIN(rCool2_WaterValveCmd_pct, 15.0);
    END_IF;
ELSE
    rCool1_WaterValveCmd_pct := 0.0;
    rCool2_WaterValveCmd_pct := 0.0;
    rCool1_BlowerCmd_pct     := 0.0;
    rCool2_BlowerCmd_pct     := 0.0;
END_IF;

(* --- 2. Residual O2 < 50 ppm Cascade N2 Inerting Purge Manifold Control --- *)
IF bInertModeEnable AND bSafe_ChainHealthy AND ((ePackMLState = 3) OR (ePackMLState = 4) OR (ePackMLState = 5) OR (ePackMLState = 6) OR (ePackMLState = 10) OR (ePackMLState = 11) OR (ePackMLState = 12) OR (ePackMLState = 13) OR (ePackMLState = 14) OR (ePackMLState = 16)) THEN
    (* Peak Zone O2 Feedback Cascade using 2oo3 Voted O2 [ppm] *)
    rTmpVal := rVoted_O2_Peak_ppm - rTargetO2_ppm;
    rPID_O2_Peak_Int := LIMIT(0.0, rPID_O2_Peak_Int + 0.045 * rTmpVal * rTs_s, 35.0);
    rTmpSum := u_k[6] + (0.38 * rTmpVal) + rPID_O2_Peak_Int;
    (* Pre-Reflow O2 Feedback Cascade *)
    rTmpVal := rVoted_O2_Pre_ppm - (rTargetO2_ppm + 10.0);
    rPID_O2_Pre_Int := LIMIT(0.0, rPID_O2_Pre_Int + 0.035 * rTmpVal * rTs_s, 25.0);
    (* Boost purge if O2 approaches 45 ppm ceiling *)
    IF rVoted_O2_Peak_ppm > 45.0 THEN rTmpSum := rTmpSum + 12.0; END_IF;
    rN2_TargetFlow_m3_h := LIMIT(8.0, rTmpSum, 65.0);
    (* Distribute flow across 5 proportional manifolds *)
    rN2_EntryCurtainCmd_pct := LIMIT(15.0, 22.0 + 0.85 * rN2_TargetFlow_m3_h, 95.0);
    rN2_PreheatValveCmd_pct := LIMIT(10.0, 14.0 + 0.65 * rN2_TargetFlow_m3_h + 0.25 * rPID_O2_Pre_Int, 90.0);
    rN2_SoakValveCmd_pct    := LIMIT(12.0, 18.0 + 0.78 * rN2_TargetFlow_m3_h + 0.30 * rPID_O2_Pre_Int, 92.0);
    rN2_PeakValveCmd_pct    := LIMIT(20.0, 28.0 + 1.05 * rN2_TargetFlow_m3_h, 100.0);
    rN2_CoolingValveCmd_pct := LIMIT(15.0, 20.0 + 0.72 * rN2_TargetFlow_m3_h, 92.0);
ELSE
    rN2_TargetFlow_m3_h     := 0.0;
    rN2_EntryCurtainCmd_pct := 0.0;
    rN2_PreheatValveCmd_pct := 0.0;
    rN2_SoakValveCmd_pct    := 0.0;
    rN2_PeakValveCmd_pct    := 0.0;
    rN2_CoolingValveCmd_pct := 0.0;
END_IF;

(* --- 3. Mesh Belt & Dual-Lane Pin-Chain Electronic Gearing Sync (< 0.1 mm/s) --- *)
IF bSafe_ChainHealthy AND ((ePackMLState = 6) OR (ePackMLState = 16)) THEN
    (* Master reference = recipe belt speed + MPC velocity trim u_k[7] *)
    rTmpVal := LIMIT(5.0, rTargetBeltSpeed_mm_s + u_k[7], 35.0);
    (* Mesh belt closed-loop velocity trim *)
    rTmpSum := rTmpVal - rBeltSpeedFilt_mm_s;
    rPID_Belt_Int := LIMIT(-2.5, rPID_Belt_Int + 0.85 * rTmpSum * rTs_s, 2.5);
    rMeshBelt_SpeedCmd_mm_s := LIMIT(0.0, rTmpVal + (0.65 * rTmpSum) + rPID_Belt_Int, 40.0);
    (* Lane 1 Pin-Chain electronic gearing locked to Mesh Belt actual feedback *)
    rTmpSum := rBeltSpeedFilt_mm_s - rLane1SpeedFilt_mm_s;
    rPID_Lane1_Sync_Int := LIMIT(-2.0, rPID_Lane1_Sync_Int + 1.45 * rTmpSum * rTs_s, 2.0);
    rLane1Chain_SpeedCmd_mm_s := LIMIT(0.0, rMeshBelt_SpeedCmd_mm_s + (1.20 * rTmpSum) + rPID_Lane1_Sync_Int, 40.0);
    (* Lane 2 Pin-Chain electronic gearing locked to Lane 1 if enabled *)
    IF bLane2Enable THEN
        rTmpSum := rLane1SpeedFilt_mm_s - rLane2SpeedFilt_mm_s;
        rPID_Lane2_Sync_Int := LIMIT(-2.0, rPID_Lane2_Sync_Int + 1.45 * rTmpSum * rTs_s, 2.0);
        rLane2Chain_SpeedCmd_mm_s := LIMIT(0.0, rLane1Chain_SpeedCmd_mm_s + (1.20 * rTmpSum) + rPID_Lane2_Sync_Int, 40.0);
    ELSE
        rLane2Chain_SpeedCmd_mm_s := 0.0;
    END_IF;
    (* Flux Exhaust Condensation Extraction VFD Modulation *)
    rFluxBlower_Cmd_pct := LIMIT(35.0, 55.0 + 0.04 * (rFluxCondenserDeltaP_Pa - 150.0), 100.0);
ELSE
    rMeshBelt_SpeedCmd_mm_s   := 0.0;
    rLane1Chain_SpeedCmd_mm_s := 0.0;
    rLane2Chain_SpeedCmd_mm_s := 0.0;
    IF (ePackMLState = 3) OR (ePackMLState = 4) OR (ePackMLState = 7) THEN
        rFluxBlower_Cmd_pct := 50.0;
    ELSE
        rFluxBlower_Cmd_pct := 0.0;
    END_IF;
END_IF;

(* ============================================================================ *)
(* PHASE 4: 17-STATE DETERMINISTIC OMAC PACKML FINITE STATE MACHINE           *)
(* ============================================================================ *)
(* --- Phase 4A: Thermal Stabilization & Inert O2 Readiness Verification --- *)
rTmpVal := 0.0; (* Max zone absolute tracking error across all 32 loops [deg C] *)
rTmpVal := MAX(rTmpVal, ABS(rZone01_TopSP_degC - rZone01_Top_Filt_degC));
rTmpVal := MAX(rTmpVal, ABS(rZone01_BotSP_degC - rZone01_Bot_Filt_degC));
rTmpVal := MAX(rTmpVal, ABS(rZone02_TopSP_degC - rZone02_Top_Filt_degC));
rTmpVal := MAX(rTmpVal, ABS(rZone02_BotSP_degC - rZone02_Bot_Filt_degC));
rTmpVal := MAX(rTmpVal, ABS(rZone03_TopSP_degC - rZone03_Top_Filt_degC));
rTmpVal := MAX(rTmpVal, ABS(rZone03_BotSP_degC - rZone03_Bot_Filt_degC));
rTmpVal := MAX(rTmpVal, ABS(rZone04_TopSP_degC - rZone04_Top_Filt_degC));
rTmpVal := MAX(rTmpVal, ABS(rZone04_BotSP_degC - rZone04_Bot_Filt_degC));
rTmpVal := MAX(rTmpVal, ABS(rZone05_TopSP_degC - rZone05_Top_Filt_degC));
rTmpVal := MAX(rTmpVal, ABS(rZone05_BotSP_degC - rZone05_Bot_Filt_degC));
rTmpVal := MAX(rTmpVal, ABS(rZone06_TopSP_degC - rZone06_Top_Filt_degC));
rTmpVal := MAX(rTmpVal, ABS(rZone06_BotSP_degC - rZone06_Bot_Filt_degC));
rTmpVal := MAX(rTmpVal, ABS(rZone07_TopSP_degC - rZone07_Top_Filt_degC));
rTmpVal := MAX(rTmpVal, ABS(rZone07_BotSP_degC - rZone07_Bot_Filt_degC));
rTmpVal := MAX(rTmpVal, ABS(rZone08_TopSP_degC - rZone08_Top_Filt_degC));
rTmpVal := MAX(rTmpVal, ABS(rZone08_BotSP_degC - rZone08_Bot_Filt_degC));
rTmpVal := MAX(rTmpVal, ABS(rZone09_TopSP_degC - rZone09_Top_Filt_degC));
rTmpVal := MAX(rTmpVal, ABS(rZone09_BotSP_degC - rZone09_Bot_Filt_degC));
rTmpVal := MAX(rTmpVal, ABS(rZone10_TopSP_degC - rZone10_Top_Filt_degC));
rTmpVal := MAX(rTmpVal, ABS(rZone10_BotSP_degC - rZone10_Bot_Filt_degC));
rTmpVal := MAX(rTmpVal, ABS(rZone11_TopSP_degC - rZone11_Top_Filt_degC));
rTmpVal := MAX(rTmpVal, ABS(rZone11_BotSP_degC - rZone11_Bot_Filt_degC));
rTmpVal := MAX(rTmpVal, ABS(rZone12_TopSP_degC - rZone12_Top_Filt_degC));
rTmpVal := MAX(rTmpVal, ABS(rZone12_BotSP_degC - rZone12_Bot_Filt_degC));
rTmpVal := MAX(rTmpVal, ABS(rZone13_TopSP_degC - rZone13_Top_Filt_degC));
rTmpVal := MAX(rTmpVal, ABS(rZone13_BotSP_degC - rZone13_Bot_Filt_degC));
rTmpVal := MAX(rTmpVal, ABS(rZone14_TopSP_degC - rZone14_Top_Filt_degC));
rTmpVal := MAX(rTmpVal, ABS(rZone14_BotSP_degC - rZone14_Bot_Filt_degC));
rTmpVal := MAX(rTmpVal, ABS(rZone15_TopSP_degC - rZone15_Top_Filt_degC));
rTmpVal := MAX(rTmpVal, ABS(rZone15_BotSP_degC - rZone15_Bot_Filt_degC));
rTmpVal := MAX(rTmpVal, ABS(rZone16_TopSP_degC - rZone16_Top_Filt_degC));
rTmpVal := MAX(rTmpVal, ABS(rZone16_BotSP_degC - rZone16_Bot_Filt_degC));
IF rTmpVal <= 2.5 THEN
    rThermalStableTimer_ms := MIN(60000.0, rThermalStableTimer_ms + rCycleTime_ms);
ELSE
    rThermalStableTimer_ms := 0.0;
END_IF;
bThermalStable := (rThermalStableTimer_ms >= 10000.0);

IF (NOT bInertModeEnable) OR ((rVoted_O2_Peak_ppm <= 50.0) AND (rVoted_O2_Pre_ppm <= 80.0)) THEN
    rO2StableTimer_ms := MIN(60000.0, rO2StableTimer_ms + rCycleTime_ms);
ELSE
    rO2StableTimer_ms := 0.0;
END_IF;
bO2InertStable := (rO2StableTimer_ms >= 15000.0);
bReadyForProduction := bThermalStable AND bO2InertStable AND bSafe_ChainHealthy;

(* Aggregate PackML supervisory interlock conditions *)
bCriticalFaultActive := (NOT bSafe_ChainHealthy) OR bTMR_PeakTemp_Tripped OR bTMR_N2_Press_Tripped OR bAlm_HH_Active[35] OR bAlm_LL_Active[41];
bHoldConditionActive := bAlm_HH_Active[46] OR bAlm_LL_Active[46] OR bAlm_HH_Active[47] OR bAlm_LL_Active[47] OR bAlm_H_Active[39] OR bAlm_H_Active[40];
bSuspendConditionActive := (NOT bSMEMA_DownstreamReady) OR (NOT bSMEMA_UpstreamReady AND (iBoardsInTunnel = 0));

IF ePackMLState <> ePackMLPrevState THEN
    rStateDwell_ms := 0.0;
    ePackMLPrevState := ePackMLState;
ELSE
    rStateDwell_ms := rStateDwell_ms + rCycleTime_ms;
END_IF;

(* --- Phase 4B: 17-State OMAC PackML CASE Transition Engine --- *)
CASE ePackMLState OF
    0: (* UNDEFINED: Initialize cleanly to STOPPED *)
        bSMEMA_ReadyToReceiveOut := FALSE;
        bSMEMA_BoardAvailableOut := FALSE;
        ePackMLState := 2;

    1: (* CLEARING: Reset fault latches and verify safety circuit *)
        bSMEMA_ReadyToReceiveOut := FALSE;
        bSMEMA_BoardAvailableOut := FALSE;
        IF bCmdAbort OR (NOT bSafe_ChainHealthy) THEN
            ePackMLState := 8;
        ELSIF (rStateDwell_ms >= 500.0) AND bSafe_ChainHealthy THEN
            ePackMLState := 2;
        END_IF;

    2: (* STOPPED: Heaters & conveyor off, awaiting Reset *)
        bSMEMA_ReadyToReceiveOut := FALSE;
        bSMEMA_BoardAvailableOut := FALSE;
        IF bCmdAbort OR bCriticalFaultActive THEN
            ePackMLState := 8;
        ELSIF bCmdReset AND bSafe_ChainHealthy THEN
            ePackMLState := 15;
        END_IF;

    3: (* STARTING: Heat-up 16 zones & inert N2 purge to < 50 ppm *)
        bSMEMA_ReadyToReceiveOut := FALSE;
        bSMEMA_BoardAvailableOut := FALSE;
        IF bCmdAbort OR bCriticalFaultActive THEN
            ePackMLState := 8;
        ELSIF bCmdStop THEN
            ePackMLState := 7;
        ELSIF bReadyForProduction AND (rStateDwell_ms >= 2000.0) THEN
            ePackMLState := 6;
        END_IF;

    4: (* IDLE: Thermally stabilized & inert, awaiting Start *)
        bSMEMA_ReadyToReceiveOut := FALSE;
        bSMEMA_BoardAvailableOut := FALSE;
        IF bCmdAbort OR bCriticalFaultActive THEN
            ePackMLState := 8;
        ELSIF bCmdStop THEN
            ePackMLState := 7;
        ELSIF bCmdStart AND bReadyForProduction THEN
            ePackMLState := 6;
        ELSIF bCmdStart AND (NOT bReadyForProduction) THEN
            ePackMLState := 3;
        END_IF;

    5: (* SUSPENDED: Energy setback while SMEMA upstream/downstream blocked *)
        bSMEMA_ReadyToReceiveOut := FALSE;
        bSMEMA_BoardAvailableOut := bBoardExitSensor;
        IF bCmdAbort OR bCriticalFaultActive THEN
            ePackMLState := 8;
        ELSIF bCmdStop THEN
            ePackMLState := 7;
        ELSIF bCmdUnsuspend OR (NOT bSuspendConditionActive) THEN
            ePackMLState := 14;
        END_IF;

    6: (* EXECUTE: Active PCB reflow production & SMEMA handshaking *)
        bSMEMA_ReadyToReceiveOut := bReadyForProduction AND bSMEMA_DownstreamReady;
        bSMEMA_BoardAvailableOut := bBoardExitSensor;
        IF bCmdAbort OR bCriticalFaultActive THEN
            ePackMLState := 8;
        ELSIF bCmdStop THEN
            ePackMLState := 7;
        ELSIF bCmdHold OR bHoldConditionActive THEN
            ePackMLState := 10;
        ELSIF bCmdSuspend OR bSuspendConditionActive THEN
            ePackMLState := 13;
        ELSIF bCmdComplete THEN
            ePackMLState := 16;
        END_IF;

    7: (* STOPPING: Controlled cool-down & conveyor drain *)
        bSMEMA_ReadyToReceiveOut := FALSE;
        bSMEMA_BoardAvailableOut := bBoardExitSensor;
        rCooldownTimer_ms := rCooldownTimer_ms + rCycleTime_ms;
        IF bCmdAbort OR (NOT bSafe_ChainHealthy) THEN
            ePackMLState := 8;
        ELSIF (iBoardsInTunnel = 0) AND (rCooldownTimer_ms >= 5000.0) THEN
            rCooldownTimer_ms := 0.0;
            ePackMLState := 2;
        END_IF;

    8: (* ABORTING: Immediate Cat 4 PL e shutdown of heaters & drives *)
        bSMEMA_ReadyToReceiveOut := FALSE;
        bSMEMA_BoardAvailableOut := FALSE;
        IF rStateDwell_ms >= 200.0 THEN
            ePackMLState := 9;
        END_IF;

    9: (* ABORTED: Latched safe state until fault cleared *)
        bSMEMA_ReadyToReceiveOut := FALSE;
        bSMEMA_BoardAvailableOut := FALSE;
        IF bCmdClear AND bSafe_ChainHealthy THEN
            ePackMLState := 1;
        END_IF;

    10: (* HOLDING: Transition to held state, halt new board entry *)
        bSMEMA_ReadyToReceiveOut := FALSE;
        bSMEMA_BoardAvailableOut := bBoardExitSensor;
        IF bCmdAbort OR bCriticalFaultActive THEN
            ePackMLState := 8;
        ELSIF rStateDwell_ms >= 1000.0 THEN
            ePackMLState := 11;
        END_IF;

    11: (* HELD: Process held awaiting operator Unhold *)
        bSMEMA_ReadyToReceiveOut := FALSE;
        bSMEMA_BoardAvailableOut := FALSE;
        IF bCmdAbort OR bCriticalFaultActive THEN
            ePackMLState := 8;
        ELSIF bCmdStop THEN
            ePackMLState := 7;
        ELSIF bCmdUnhold AND (NOT bHoldConditionActive) THEN
            ePackMLState := 12;
        END_IF;

    12: (* UNHOLDING: Re-stabilize thermal profile & conveyor gearing *)
        bSMEMA_ReadyToReceiveOut := FALSE;
        bSMEMA_BoardAvailableOut := FALSE;
        IF bCmdAbort OR bCriticalFaultActive THEN
            ePackMLState := 8;
        ELSIF bCmdStop THEN
            ePackMLState := 7;
        ELSIF bReadyForProduction AND (rStateDwell_ms >= 1500.0) THEN
            ePackMLState := 6;
        END_IF;

    13: (* SUSPENDING: Smoothly pause SMEMA board intake *)
        bSMEMA_ReadyToReceiveOut := FALSE;
        bSMEMA_BoardAvailableOut := bBoardExitSensor;
        IF bCmdAbort OR bCriticalFaultActive THEN
            ePackMLState := 8;
        ELSIF bCmdStop THEN
            ePackMLState := 7;
        ELSIF rStateDwell_ms >= 1000.0 THEN
            ePackMLState := 5;
        END_IF;

    14: (* UNSUSPENDING: Restore full thermal power & conveyor speed *)
        bSMEMA_ReadyToReceiveOut := FALSE;
        bSMEMA_BoardAvailableOut := FALSE;
        IF bCmdAbort OR bCriticalFaultActive THEN
            ePackMLState := 8;
        ELSIF bCmdStop THEN
            ePackMLState := 7;
        ELSIF bReadyForProduction AND (rStateDwell_ms >= 1000.0) THEN
            ePackMLState := 6;
        END_IF;

    15: (* RESETTING: Initialize PIDs, TMR diagnostics & transition to IDLE *)
        bSMEMA_ReadyToReceiveOut := FALSE;
        bSMEMA_BoardAvailableOut := FALSE;
        IF bCmdAbort OR (NOT bSafe_ChainHealthy) THEN
            ePackMLState := 8;
        ELSIF bCmdStop THEN
            ePackMLState := 7;
        ELSIF rStateDwell_ms >= 1000.0 THEN
            IF bCmdStart THEN ePackMLState := 3; ELSE ePackMLState := 4; END_IF;
        END_IF;

    16: (* COMPLETING: Drain final PCBs from 6400mm heated/cooled tunnel *)
        bSMEMA_ReadyToReceiveOut := FALSE;
        bSMEMA_BoardAvailableOut := bBoardExitSensor;
        IF bCmdAbort OR bCriticalFaultActive THEN
            ePackMLState := 8;
        ELSIF bCmdStop THEN
            ePackMLState := 7;
        ELSIF (iBoardsInTunnel = 0) AND (rStateDwell_ms >= 2000.0) THEN
            ePackMLState := 17;
        END_IF;

    17: (* COMPLETE: Batch finished cleanly, awaiting Reset or Stop *)
        bSMEMA_ReadyToReceiveOut := FALSE;
        bSMEMA_BoardAvailableOut := FALSE;
        IF bCmdAbort OR bCriticalFaultActive THEN
            ePackMLState := 8;
        ELSIF bCmdStop THEN
            ePackMLState := 7;
        ELSIF bCmdReset THEN
            ePackMLState := 15;
        END_IF;
ELSE
    ePackMLState := 8;
END_CASE;
iPackML_State := ePackMLState;

(* ============================================================================ *)
(* PHASE 5: ANSI/ISA-18.2 MULTI-TIER PROCESS ALARMS WITH HYSTERESIS & DEBOUNCE  *)
(* ============================================================================ *)
IF bAlarmAckAll THEN
    FOR idx_i := 1 TO 48 DO
        bAlm_Acked[idx_i] := TRUE;
    END_FOR;
END_IF;

(* ISA-18.2 Tag 01: Zone 01 Top Temp [deg C] *)
rTmpVal := rZone01_Top_Filt_degC;
IF (rTmpVal >= rAlm_HH_Limit[1]) OR (rTmpVal >= rAlm_H_Limit[1]) OR (rTmpVal <= rAlm_LL_Limit[1]) OR (rTmpVal <= rAlm_L_Limit[1]) THEN
    rAlm_Timer_ms[1] := MIN(60000.0, rAlm_Timer_ms[1] + rCycleTime_ms);
ELSE
    rAlm_Timer_ms[1] := 0.0;
END_IF;
IF rAlm_Timer_ms[1] >= rAlm_OnDelay_ms[1] THEN
    IF rTmpVal >= rAlm_HH_Limit[1] THEN bAlm_HH_Active[1] := TRUE; bAlm_Acked[1] := FALSE; END_IF;
    IF rTmpVal >= rAlm_H_Limit[1] THEN bAlm_H_Active[1] := TRUE; END_IF;
    IF rTmpVal <= rAlm_LL_Limit[1] THEN bAlm_LL_Active[1] := TRUE; bAlm_Acked[1] := FALSE; END_IF;
    IF rTmpVal <= rAlm_L_Limit[1] THEN bAlm_L_Active[1] := TRUE; END_IF;
END_IF;
(* Deadband Hysteresis Recovery *)
IF bAlm_HH_Active[1] AND (rTmpVal < (rAlm_HH_Limit[1] - rAlm_Deadband[1])) AND bAlm_Acked[1] THEN bAlm_HH_Active[1] := FALSE; END_IF;
IF bAlm_H_Active[1] AND (rTmpVal < (rAlm_H_Limit[1] - rAlm_Deadband[1])) THEN bAlm_H_Active[1] := FALSE; END_IF;
IF bAlm_LL_Active[1] AND (rTmpVal > (rAlm_LL_Limit[1] + rAlm_Deadband[1])) AND bAlm_Acked[1] THEN bAlm_LL_Active[1] := FALSE; END_IF;
IF bAlm_L_Active[1] AND (rTmpVal > (rAlm_L_Limit[1] + rAlm_Deadband[1])) THEN bAlm_L_Active[1] := FALSE; END_IF;

(* ISA-18.2 Tag 02: Zone 02 Top Temp [deg C] *)
rTmpVal := rZone02_Top_Filt_degC;
IF (rTmpVal >= rAlm_HH_Limit[2]) OR (rTmpVal >= rAlm_H_Limit[2]) OR (rTmpVal <= rAlm_LL_Limit[2]) OR (rTmpVal <= rAlm_L_Limit[2]) THEN
    rAlm_Timer_ms[2] := MIN(60000.0, rAlm_Timer_ms[2] + rCycleTime_ms);
ELSE
    rAlm_Timer_ms[2] := 0.0;
END_IF;
IF rAlm_Timer_ms[2] >= rAlm_OnDelay_ms[2] THEN
    IF rTmpVal >= rAlm_HH_Limit[2] THEN bAlm_HH_Active[2] := TRUE; bAlm_Acked[2] := FALSE; END_IF;
    IF rTmpVal >= rAlm_H_Limit[2] THEN bAlm_H_Active[2] := TRUE; END_IF;
    IF rTmpVal <= rAlm_LL_Limit[2] THEN bAlm_LL_Active[2] := TRUE; bAlm_Acked[2] := FALSE; END_IF;
    IF rTmpVal <= rAlm_L_Limit[2] THEN bAlm_L_Active[2] := TRUE; END_IF;
END_IF;
(* Deadband Hysteresis Recovery *)
IF bAlm_HH_Active[2] AND (rTmpVal < (rAlm_HH_Limit[2] - rAlm_Deadband[2])) AND bAlm_Acked[2] THEN bAlm_HH_Active[2] := FALSE; END_IF;
IF bAlm_H_Active[2] AND (rTmpVal < (rAlm_H_Limit[2] - rAlm_Deadband[2])) THEN bAlm_H_Active[2] := FALSE; END_IF;
IF bAlm_LL_Active[2] AND (rTmpVal > (rAlm_LL_Limit[2] + rAlm_Deadband[2])) AND bAlm_Acked[2] THEN bAlm_LL_Active[2] := FALSE; END_IF;
IF bAlm_L_Active[2] AND (rTmpVal > (rAlm_L_Limit[2] + rAlm_Deadband[2])) THEN bAlm_L_Active[2] := FALSE; END_IF;

(* ISA-18.2 Tag 03: Zone 03 Top Temp [deg C] *)
rTmpVal := rZone03_Top_Filt_degC;
IF (rTmpVal >= rAlm_HH_Limit[3]) OR (rTmpVal >= rAlm_H_Limit[3]) OR (rTmpVal <= rAlm_LL_Limit[3]) OR (rTmpVal <= rAlm_L_Limit[3]) THEN
    rAlm_Timer_ms[3] := MIN(60000.0, rAlm_Timer_ms[3] + rCycleTime_ms);
ELSE
    rAlm_Timer_ms[3] := 0.0;
END_IF;
IF rAlm_Timer_ms[3] >= rAlm_OnDelay_ms[3] THEN
    IF rTmpVal >= rAlm_HH_Limit[3] THEN bAlm_HH_Active[3] := TRUE; bAlm_Acked[3] := FALSE; END_IF;
    IF rTmpVal >= rAlm_H_Limit[3] THEN bAlm_H_Active[3] := TRUE; END_IF;
    IF rTmpVal <= rAlm_LL_Limit[3] THEN bAlm_LL_Active[3] := TRUE; bAlm_Acked[3] := FALSE; END_IF;
    IF rTmpVal <= rAlm_L_Limit[3] THEN bAlm_L_Active[3] := TRUE; END_IF;
END_IF;
(* Deadband Hysteresis Recovery *)
IF bAlm_HH_Active[3] AND (rTmpVal < (rAlm_HH_Limit[3] - rAlm_Deadband[3])) AND bAlm_Acked[3] THEN bAlm_HH_Active[3] := FALSE; END_IF;
IF bAlm_H_Active[3] AND (rTmpVal < (rAlm_H_Limit[3] - rAlm_Deadband[3])) THEN bAlm_H_Active[3] := FALSE; END_IF;
IF bAlm_LL_Active[3] AND (rTmpVal > (rAlm_LL_Limit[3] + rAlm_Deadband[3])) AND bAlm_Acked[3] THEN bAlm_LL_Active[3] := FALSE; END_IF;
IF bAlm_L_Active[3] AND (rTmpVal > (rAlm_L_Limit[3] + rAlm_Deadband[3])) THEN bAlm_L_Active[3] := FALSE; END_IF;

(* ISA-18.2 Tag 04: Zone 04 Top Temp [deg C] *)
rTmpVal := rZone04_Top_Filt_degC;
IF (rTmpVal >= rAlm_HH_Limit[4]) OR (rTmpVal >= rAlm_H_Limit[4]) OR (rTmpVal <= rAlm_LL_Limit[4]) OR (rTmpVal <= rAlm_L_Limit[4]) THEN
    rAlm_Timer_ms[4] := MIN(60000.0, rAlm_Timer_ms[4] + rCycleTime_ms);
ELSE
    rAlm_Timer_ms[4] := 0.0;
END_IF;
IF rAlm_Timer_ms[4] >= rAlm_OnDelay_ms[4] THEN
    IF rTmpVal >= rAlm_HH_Limit[4] THEN bAlm_HH_Active[4] := TRUE; bAlm_Acked[4] := FALSE; END_IF;
    IF rTmpVal >= rAlm_H_Limit[4] THEN bAlm_H_Active[4] := TRUE; END_IF;
    IF rTmpVal <= rAlm_LL_Limit[4] THEN bAlm_LL_Active[4] := TRUE; bAlm_Acked[4] := FALSE; END_IF;
    IF rTmpVal <= rAlm_L_Limit[4] THEN bAlm_L_Active[4] := TRUE; END_IF;
END_IF;
(* Deadband Hysteresis Recovery *)
IF bAlm_HH_Active[4] AND (rTmpVal < (rAlm_HH_Limit[4] - rAlm_Deadband[4])) AND bAlm_Acked[4] THEN bAlm_HH_Active[4] := FALSE; END_IF;
IF bAlm_H_Active[4] AND (rTmpVal < (rAlm_H_Limit[4] - rAlm_Deadband[4])) THEN bAlm_H_Active[4] := FALSE; END_IF;
IF bAlm_LL_Active[4] AND (rTmpVal > (rAlm_LL_Limit[4] + rAlm_Deadband[4])) AND bAlm_Acked[4] THEN bAlm_LL_Active[4] := FALSE; END_IF;
IF bAlm_L_Active[4] AND (rTmpVal > (rAlm_L_Limit[4] + rAlm_Deadband[4])) THEN bAlm_L_Active[4] := FALSE; END_IF;

(* ISA-18.2 Tag 05: Zone 05 Top Temp [deg C] *)
rTmpVal := rZone05_Top_Filt_degC;
IF (rTmpVal >= rAlm_HH_Limit[5]) OR (rTmpVal >= rAlm_H_Limit[5]) OR (rTmpVal <= rAlm_LL_Limit[5]) OR (rTmpVal <= rAlm_L_Limit[5]) THEN
    rAlm_Timer_ms[5] := MIN(60000.0, rAlm_Timer_ms[5] + rCycleTime_ms);
ELSE
    rAlm_Timer_ms[5] := 0.0;
END_IF;
IF rAlm_Timer_ms[5] >= rAlm_OnDelay_ms[5] THEN
    IF rTmpVal >= rAlm_HH_Limit[5] THEN bAlm_HH_Active[5] := TRUE; bAlm_Acked[5] := FALSE; END_IF;
    IF rTmpVal >= rAlm_H_Limit[5] THEN bAlm_H_Active[5] := TRUE; END_IF;
    IF rTmpVal <= rAlm_LL_Limit[5] THEN bAlm_LL_Active[5] := TRUE; bAlm_Acked[5] := FALSE; END_IF;
    IF rTmpVal <= rAlm_L_Limit[5] THEN bAlm_L_Active[5] := TRUE; END_IF;
END_IF;
(* Deadband Hysteresis Recovery *)
IF bAlm_HH_Active[5] AND (rTmpVal < (rAlm_HH_Limit[5] - rAlm_Deadband[5])) AND bAlm_Acked[5] THEN bAlm_HH_Active[5] := FALSE; END_IF;
IF bAlm_H_Active[5] AND (rTmpVal < (rAlm_H_Limit[5] - rAlm_Deadband[5])) THEN bAlm_H_Active[5] := FALSE; END_IF;
IF bAlm_LL_Active[5] AND (rTmpVal > (rAlm_LL_Limit[5] + rAlm_Deadband[5])) AND bAlm_Acked[5] THEN bAlm_LL_Active[5] := FALSE; END_IF;
IF bAlm_L_Active[5] AND (rTmpVal > (rAlm_L_Limit[5] + rAlm_Deadband[5])) THEN bAlm_L_Active[5] := FALSE; END_IF;

(* ISA-18.2 Tag 06: Zone 06 Top Temp [deg C] *)
rTmpVal := rZone06_Top_Filt_degC;
IF (rTmpVal >= rAlm_HH_Limit[6]) OR (rTmpVal >= rAlm_H_Limit[6]) OR (rTmpVal <= rAlm_LL_Limit[6]) OR (rTmpVal <= rAlm_L_Limit[6]) THEN
    rAlm_Timer_ms[6] := MIN(60000.0, rAlm_Timer_ms[6] + rCycleTime_ms);
ELSE
    rAlm_Timer_ms[6] := 0.0;
END_IF;
IF rAlm_Timer_ms[6] >= rAlm_OnDelay_ms[6] THEN
    IF rTmpVal >= rAlm_HH_Limit[6] THEN bAlm_HH_Active[6] := TRUE; bAlm_Acked[6] := FALSE; END_IF;
    IF rTmpVal >= rAlm_H_Limit[6] THEN bAlm_H_Active[6] := TRUE; END_IF;
    IF rTmpVal <= rAlm_LL_Limit[6] THEN bAlm_LL_Active[6] := TRUE; bAlm_Acked[6] := FALSE; END_IF;
    IF rTmpVal <= rAlm_L_Limit[6] THEN bAlm_L_Active[6] := TRUE; END_IF;
END_IF;
(* Deadband Hysteresis Recovery *)
IF bAlm_HH_Active[6] AND (rTmpVal < (rAlm_HH_Limit[6] - rAlm_Deadband[6])) AND bAlm_Acked[6] THEN bAlm_HH_Active[6] := FALSE; END_IF;
IF bAlm_H_Active[6] AND (rTmpVal < (rAlm_H_Limit[6] - rAlm_Deadband[6])) THEN bAlm_H_Active[6] := FALSE; END_IF;
IF bAlm_LL_Active[6] AND (rTmpVal > (rAlm_LL_Limit[6] + rAlm_Deadband[6])) AND bAlm_Acked[6] THEN bAlm_LL_Active[6] := FALSE; END_IF;
IF bAlm_L_Active[6] AND (rTmpVal > (rAlm_L_Limit[6] + rAlm_Deadband[6])) THEN bAlm_L_Active[6] := FALSE; END_IF;

(* ISA-18.2 Tag 07: Zone 07 Top Temp [deg C] *)
rTmpVal := rZone07_Top_Filt_degC;
IF (rTmpVal >= rAlm_HH_Limit[7]) OR (rTmpVal >= rAlm_H_Limit[7]) OR (rTmpVal <= rAlm_LL_Limit[7]) OR (rTmpVal <= rAlm_L_Limit[7]) THEN
    rAlm_Timer_ms[7] := MIN(60000.0, rAlm_Timer_ms[7] + rCycleTime_ms);
ELSE
    rAlm_Timer_ms[7] := 0.0;
END_IF;
IF rAlm_Timer_ms[7] >= rAlm_OnDelay_ms[7] THEN
    IF rTmpVal >= rAlm_HH_Limit[7] THEN bAlm_HH_Active[7] := TRUE; bAlm_Acked[7] := FALSE; END_IF;
    IF rTmpVal >= rAlm_H_Limit[7] THEN bAlm_H_Active[7] := TRUE; END_IF;
    IF rTmpVal <= rAlm_LL_Limit[7] THEN bAlm_LL_Active[7] := TRUE; bAlm_Acked[7] := FALSE; END_IF;
    IF rTmpVal <= rAlm_L_Limit[7] THEN bAlm_L_Active[7] := TRUE; END_IF;
END_IF;
(* Deadband Hysteresis Recovery *)
IF bAlm_HH_Active[7] AND (rTmpVal < (rAlm_HH_Limit[7] - rAlm_Deadband[7])) AND bAlm_Acked[7] THEN bAlm_HH_Active[7] := FALSE; END_IF;
IF bAlm_H_Active[7] AND (rTmpVal < (rAlm_H_Limit[7] - rAlm_Deadband[7])) THEN bAlm_H_Active[7] := FALSE; END_IF;
IF bAlm_LL_Active[7] AND (rTmpVal > (rAlm_LL_Limit[7] + rAlm_Deadband[7])) AND bAlm_Acked[7] THEN bAlm_LL_Active[7] := FALSE; END_IF;
IF bAlm_L_Active[7] AND (rTmpVal > (rAlm_L_Limit[7] + rAlm_Deadband[7])) THEN bAlm_L_Active[7] := FALSE; END_IF;

(* ISA-18.2 Tag 08: Zone 08 Top Temp [deg C] *)
rTmpVal := rZone08_Top_Filt_degC;
IF (rTmpVal >= rAlm_HH_Limit[8]) OR (rTmpVal >= rAlm_H_Limit[8]) OR (rTmpVal <= rAlm_LL_Limit[8]) OR (rTmpVal <= rAlm_L_Limit[8]) THEN
    rAlm_Timer_ms[8] := MIN(60000.0, rAlm_Timer_ms[8] + rCycleTime_ms);
ELSE
    rAlm_Timer_ms[8] := 0.0;
END_IF;
IF rAlm_Timer_ms[8] >= rAlm_OnDelay_ms[8] THEN
    IF rTmpVal >= rAlm_HH_Limit[8] THEN bAlm_HH_Active[8] := TRUE; bAlm_Acked[8] := FALSE; END_IF;
    IF rTmpVal >= rAlm_H_Limit[8] THEN bAlm_H_Active[8] := TRUE; END_IF;
    IF rTmpVal <= rAlm_LL_Limit[8] THEN bAlm_LL_Active[8] := TRUE; bAlm_Acked[8] := FALSE; END_IF;
    IF rTmpVal <= rAlm_L_Limit[8] THEN bAlm_L_Active[8] := TRUE; END_IF;
END_IF;
(* Deadband Hysteresis Recovery *)
IF bAlm_HH_Active[8] AND (rTmpVal < (rAlm_HH_Limit[8] - rAlm_Deadband[8])) AND bAlm_Acked[8] THEN bAlm_HH_Active[8] := FALSE; END_IF;
IF bAlm_H_Active[8] AND (rTmpVal < (rAlm_H_Limit[8] - rAlm_Deadband[8])) THEN bAlm_H_Active[8] := FALSE; END_IF;
IF bAlm_LL_Active[8] AND (rTmpVal > (rAlm_LL_Limit[8] + rAlm_Deadband[8])) AND bAlm_Acked[8] THEN bAlm_LL_Active[8] := FALSE; END_IF;
IF bAlm_L_Active[8] AND (rTmpVal > (rAlm_L_Limit[8] + rAlm_Deadband[8])) THEN bAlm_L_Active[8] := FALSE; END_IF;

(* ISA-18.2 Tag 09: Zone 09 Top Temp [deg C] *)
rTmpVal := rZone09_Top_Filt_degC;
IF (rTmpVal >= rAlm_HH_Limit[9]) OR (rTmpVal >= rAlm_H_Limit[9]) OR (rTmpVal <= rAlm_LL_Limit[9]) OR (rTmpVal <= rAlm_L_Limit[9]) THEN
    rAlm_Timer_ms[9] := MIN(60000.0, rAlm_Timer_ms[9] + rCycleTime_ms);
ELSE
    rAlm_Timer_ms[9] := 0.0;
END_IF;
IF rAlm_Timer_ms[9] >= rAlm_OnDelay_ms[9] THEN
    IF rTmpVal >= rAlm_HH_Limit[9] THEN bAlm_HH_Active[9] := TRUE; bAlm_Acked[9] := FALSE; END_IF;
    IF rTmpVal >= rAlm_H_Limit[9] THEN bAlm_H_Active[9] := TRUE; END_IF;
    IF rTmpVal <= rAlm_LL_Limit[9] THEN bAlm_LL_Active[9] := TRUE; bAlm_Acked[9] := FALSE; END_IF;
    IF rTmpVal <= rAlm_L_Limit[9] THEN bAlm_L_Active[9] := TRUE; END_IF;
END_IF;
(* Deadband Hysteresis Recovery *)
IF bAlm_HH_Active[9] AND (rTmpVal < (rAlm_HH_Limit[9] - rAlm_Deadband[9])) AND bAlm_Acked[9] THEN bAlm_HH_Active[9] := FALSE; END_IF;
IF bAlm_H_Active[9] AND (rTmpVal < (rAlm_H_Limit[9] - rAlm_Deadband[9])) THEN bAlm_H_Active[9] := FALSE; END_IF;
IF bAlm_LL_Active[9] AND (rTmpVal > (rAlm_LL_Limit[9] + rAlm_Deadband[9])) AND bAlm_Acked[9] THEN bAlm_LL_Active[9] := FALSE; END_IF;
IF bAlm_L_Active[9] AND (rTmpVal > (rAlm_L_Limit[9] + rAlm_Deadband[9])) THEN bAlm_L_Active[9] := FALSE; END_IF;

(* ISA-18.2 Tag 10: Zone 10 Top Temp [deg C] *)
rTmpVal := rZone10_Top_Filt_degC;
IF (rTmpVal >= rAlm_HH_Limit[10]) OR (rTmpVal >= rAlm_H_Limit[10]) OR (rTmpVal <= rAlm_LL_Limit[10]) OR (rTmpVal <= rAlm_L_Limit[10]) THEN
    rAlm_Timer_ms[10] := MIN(60000.0, rAlm_Timer_ms[10] + rCycleTime_ms);
ELSE
    rAlm_Timer_ms[10] := 0.0;
END_IF;
IF rAlm_Timer_ms[10] >= rAlm_OnDelay_ms[10] THEN
    IF rTmpVal >= rAlm_HH_Limit[10] THEN bAlm_HH_Active[10] := TRUE; bAlm_Acked[10] := FALSE; END_IF;
    IF rTmpVal >= rAlm_H_Limit[10] THEN bAlm_H_Active[10] := TRUE; END_IF;
    IF rTmpVal <= rAlm_LL_Limit[10] THEN bAlm_LL_Active[10] := TRUE; bAlm_Acked[10] := FALSE; END_IF;
    IF rTmpVal <= rAlm_L_Limit[10] THEN bAlm_L_Active[10] := TRUE; END_IF;
END_IF;
(* Deadband Hysteresis Recovery *)
IF bAlm_HH_Active[10] AND (rTmpVal < (rAlm_HH_Limit[10] - rAlm_Deadband[10])) AND bAlm_Acked[10] THEN bAlm_HH_Active[10] := FALSE; END_IF;
IF bAlm_H_Active[10] AND (rTmpVal < (rAlm_H_Limit[10] - rAlm_Deadband[10])) THEN bAlm_H_Active[10] := FALSE; END_IF;
IF bAlm_LL_Active[10] AND (rTmpVal > (rAlm_LL_Limit[10] + rAlm_Deadband[10])) AND bAlm_Acked[10] THEN bAlm_LL_Active[10] := FALSE; END_IF;
IF bAlm_L_Active[10] AND (rTmpVal > (rAlm_L_Limit[10] + rAlm_Deadband[10])) THEN bAlm_L_Active[10] := FALSE; END_IF;

(* ISA-18.2 Tag 11: Zone 11 Top Temp [deg C] *)
rTmpVal := rZone11_Top_Filt_degC;
IF (rTmpVal >= rAlm_HH_Limit[11]) OR (rTmpVal >= rAlm_H_Limit[11]) OR (rTmpVal <= rAlm_LL_Limit[11]) OR (rTmpVal <= rAlm_L_Limit[11]) THEN
    rAlm_Timer_ms[11] := MIN(60000.0, rAlm_Timer_ms[11] + rCycleTime_ms);
ELSE
    rAlm_Timer_ms[11] := 0.0;
END_IF;
IF rAlm_Timer_ms[11] >= rAlm_OnDelay_ms[11] THEN
    IF rTmpVal >= rAlm_HH_Limit[11] THEN bAlm_HH_Active[11] := TRUE; bAlm_Acked[11] := FALSE; END_IF;
    IF rTmpVal >= rAlm_H_Limit[11] THEN bAlm_H_Active[11] := TRUE; END_IF;
    IF rTmpVal <= rAlm_LL_Limit[11] THEN bAlm_LL_Active[11] := TRUE; bAlm_Acked[11] := FALSE; END_IF;
    IF rTmpVal <= rAlm_L_Limit[11] THEN bAlm_L_Active[11] := TRUE; END_IF;
END_IF;
(* Deadband Hysteresis Recovery *)
IF bAlm_HH_Active[11] AND (rTmpVal < (rAlm_HH_Limit[11] - rAlm_Deadband[11])) AND bAlm_Acked[11] THEN bAlm_HH_Active[11] := FALSE; END_IF;
IF bAlm_H_Active[11] AND (rTmpVal < (rAlm_H_Limit[11] - rAlm_Deadband[11])) THEN bAlm_H_Active[11] := FALSE; END_IF;
IF bAlm_LL_Active[11] AND (rTmpVal > (rAlm_LL_Limit[11] + rAlm_Deadband[11])) AND bAlm_Acked[11] THEN bAlm_LL_Active[11] := FALSE; END_IF;
IF bAlm_L_Active[11] AND (rTmpVal > (rAlm_L_Limit[11] + rAlm_Deadband[11])) THEN bAlm_L_Active[11] := FALSE; END_IF;

(* ISA-18.2 Tag 12: Zone 12 Top Temp [deg C] *)
rTmpVal := rZone12_Top_Filt_degC;
IF (rTmpVal >= rAlm_HH_Limit[12]) OR (rTmpVal >= rAlm_H_Limit[12]) OR (rTmpVal <= rAlm_LL_Limit[12]) OR (rTmpVal <= rAlm_L_Limit[12]) THEN
    rAlm_Timer_ms[12] := MIN(60000.0, rAlm_Timer_ms[12] + rCycleTime_ms);
ELSE
    rAlm_Timer_ms[12] := 0.0;
END_IF;
IF rAlm_Timer_ms[12] >= rAlm_OnDelay_ms[12] THEN
    IF rTmpVal >= rAlm_HH_Limit[12] THEN bAlm_HH_Active[12] := TRUE; bAlm_Acked[12] := FALSE; END_IF;
    IF rTmpVal >= rAlm_H_Limit[12] THEN bAlm_H_Active[12] := TRUE; END_IF;
    IF rTmpVal <= rAlm_LL_Limit[12] THEN bAlm_LL_Active[12] := TRUE; bAlm_Acked[12] := FALSE; END_IF;
    IF rTmpVal <= rAlm_L_Limit[12] THEN bAlm_L_Active[12] := TRUE; END_IF;
END_IF;
(* Deadband Hysteresis Recovery *)
IF bAlm_HH_Active[12] AND (rTmpVal < (rAlm_HH_Limit[12] - rAlm_Deadband[12])) AND bAlm_Acked[12] THEN bAlm_HH_Active[12] := FALSE; END_IF;
IF bAlm_H_Active[12] AND (rTmpVal < (rAlm_H_Limit[12] - rAlm_Deadband[12])) THEN bAlm_H_Active[12] := FALSE; END_IF;
IF bAlm_LL_Active[12] AND (rTmpVal > (rAlm_LL_Limit[12] + rAlm_Deadband[12])) AND bAlm_Acked[12] THEN bAlm_LL_Active[12] := FALSE; END_IF;
IF bAlm_L_Active[12] AND (rTmpVal > (rAlm_L_Limit[12] + rAlm_Deadband[12])) THEN bAlm_L_Active[12] := FALSE; END_IF;

(* ISA-18.2 Tag 13: Zone 13 Top Temp [deg C] *)
rTmpVal := rZone13_Top_Filt_degC;
IF (rTmpVal >= rAlm_HH_Limit[13]) OR (rTmpVal >= rAlm_H_Limit[13]) OR (rTmpVal <= rAlm_LL_Limit[13]) OR (rTmpVal <= rAlm_L_Limit[13]) THEN
    rAlm_Timer_ms[13] := MIN(60000.0, rAlm_Timer_ms[13] + rCycleTime_ms);
ELSE
    rAlm_Timer_ms[13] := 0.0;
END_IF;
IF rAlm_Timer_ms[13] >= rAlm_OnDelay_ms[13] THEN
    IF rTmpVal >= rAlm_HH_Limit[13] THEN bAlm_HH_Active[13] := TRUE; bAlm_Acked[13] := FALSE; END_IF;
    IF rTmpVal >= rAlm_H_Limit[13] THEN bAlm_H_Active[13] := TRUE; END_IF;
    IF rTmpVal <= rAlm_LL_Limit[13] THEN bAlm_LL_Active[13] := TRUE; bAlm_Acked[13] := FALSE; END_IF;
    IF rTmpVal <= rAlm_L_Limit[13] THEN bAlm_L_Active[13] := TRUE; END_IF;
END_IF;
(* Deadband Hysteresis Recovery *)
IF bAlm_HH_Active[13] AND (rTmpVal < (rAlm_HH_Limit[13] - rAlm_Deadband[13])) AND bAlm_Acked[13] THEN bAlm_HH_Active[13] := FALSE; END_IF;
IF bAlm_H_Active[13] AND (rTmpVal < (rAlm_H_Limit[13] - rAlm_Deadband[13])) THEN bAlm_H_Active[13] := FALSE; END_IF;
IF bAlm_LL_Active[13] AND (rTmpVal > (rAlm_LL_Limit[13] + rAlm_Deadband[13])) AND bAlm_Acked[13] THEN bAlm_LL_Active[13] := FALSE; END_IF;
IF bAlm_L_Active[13] AND (rTmpVal > (rAlm_L_Limit[13] + rAlm_Deadband[13])) THEN bAlm_L_Active[13] := FALSE; END_IF;

(* ISA-18.2 Tag 14: Zone 14 Top Temp [deg C] *)
rTmpVal := rZone14_Top_Filt_degC;
IF (rTmpVal >= rAlm_HH_Limit[14]) OR (rTmpVal >= rAlm_H_Limit[14]) OR (rTmpVal <= rAlm_LL_Limit[14]) OR (rTmpVal <= rAlm_L_Limit[14]) THEN
    rAlm_Timer_ms[14] := MIN(60000.0, rAlm_Timer_ms[14] + rCycleTime_ms);
ELSE
    rAlm_Timer_ms[14] := 0.0;
END_IF;
IF rAlm_Timer_ms[14] >= rAlm_OnDelay_ms[14] THEN
    IF rTmpVal >= rAlm_HH_Limit[14] THEN bAlm_HH_Active[14] := TRUE; bAlm_Acked[14] := FALSE; END_IF;
    IF rTmpVal >= rAlm_H_Limit[14] THEN bAlm_H_Active[14] := TRUE; END_IF;
    IF rTmpVal <= rAlm_LL_Limit[14] THEN bAlm_LL_Active[14] := TRUE; bAlm_Acked[14] := FALSE; END_IF;
    IF rTmpVal <= rAlm_L_Limit[14] THEN bAlm_L_Active[14] := TRUE; END_IF;
END_IF;
(* Deadband Hysteresis Recovery *)
IF bAlm_HH_Active[14] AND (rTmpVal < (rAlm_HH_Limit[14] - rAlm_Deadband[14])) AND bAlm_Acked[14] THEN bAlm_HH_Active[14] := FALSE; END_IF;
IF bAlm_H_Active[14] AND (rTmpVal < (rAlm_H_Limit[14] - rAlm_Deadband[14])) THEN bAlm_H_Active[14] := FALSE; END_IF;
IF bAlm_LL_Active[14] AND (rTmpVal > (rAlm_LL_Limit[14] + rAlm_Deadband[14])) AND bAlm_Acked[14] THEN bAlm_LL_Active[14] := FALSE; END_IF;
IF bAlm_L_Active[14] AND (rTmpVal > (rAlm_L_Limit[14] + rAlm_Deadband[14])) THEN bAlm_L_Active[14] := FALSE; END_IF;

(* ISA-18.2 Tag 15: Zone 15 Top Temp [deg C] *)
rTmpVal := rZone15_Top_Filt_degC;
IF (rTmpVal >= rAlm_HH_Limit[15]) OR (rTmpVal >= rAlm_H_Limit[15]) OR (rTmpVal <= rAlm_LL_Limit[15]) OR (rTmpVal <= rAlm_L_Limit[15]) THEN
    rAlm_Timer_ms[15] := MIN(60000.0, rAlm_Timer_ms[15] + rCycleTime_ms);
ELSE
    rAlm_Timer_ms[15] := 0.0;
END_IF;
IF rAlm_Timer_ms[15] >= rAlm_OnDelay_ms[15] THEN
    IF rTmpVal >= rAlm_HH_Limit[15] THEN bAlm_HH_Active[15] := TRUE; bAlm_Acked[15] := FALSE; END_IF;
    IF rTmpVal >= rAlm_H_Limit[15] THEN bAlm_H_Active[15] := TRUE; END_IF;
    IF rTmpVal <= rAlm_LL_Limit[15] THEN bAlm_LL_Active[15] := TRUE; bAlm_Acked[15] := FALSE; END_IF;
    IF rTmpVal <= rAlm_L_Limit[15] THEN bAlm_L_Active[15] := TRUE; END_IF;
END_IF;
(* Deadband Hysteresis Recovery *)
IF bAlm_HH_Active[15] AND (rTmpVal < (rAlm_HH_Limit[15] - rAlm_Deadband[15])) AND bAlm_Acked[15] THEN bAlm_HH_Active[15] := FALSE; END_IF;
IF bAlm_H_Active[15] AND (rTmpVal < (rAlm_H_Limit[15] - rAlm_Deadband[15])) THEN bAlm_H_Active[15] := FALSE; END_IF;
IF bAlm_LL_Active[15] AND (rTmpVal > (rAlm_LL_Limit[15] + rAlm_Deadband[15])) AND bAlm_Acked[15] THEN bAlm_LL_Active[15] := FALSE; END_IF;
IF bAlm_L_Active[15] AND (rTmpVal > (rAlm_L_Limit[15] + rAlm_Deadband[15])) THEN bAlm_L_Active[15] := FALSE; END_IF;

(* ISA-18.2 Tag 16: Zone 16 Top Temp [deg C] *)
rTmpVal := rZone16_Top_Filt_degC;
IF (rTmpVal >= rAlm_HH_Limit[16]) OR (rTmpVal >= rAlm_H_Limit[16]) OR (rTmpVal <= rAlm_LL_Limit[16]) OR (rTmpVal <= rAlm_L_Limit[16]) THEN
    rAlm_Timer_ms[16] := MIN(60000.0, rAlm_Timer_ms[16] + rCycleTime_ms);
ELSE
    rAlm_Timer_ms[16] := 0.0;
END_IF;
IF rAlm_Timer_ms[16] >= rAlm_OnDelay_ms[16] THEN
    IF rTmpVal >= rAlm_HH_Limit[16] THEN bAlm_HH_Active[16] := TRUE; bAlm_Acked[16] := FALSE; END_IF;
    IF rTmpVal >= rAlm_H_Limit[16] THEN bAlm_H_Active[16] := TRUE; END_IF;
    IF rTmpVal <= rAlm_LL_Limit[16] THEN bAlm_LL_Active[16] := TRUE; bAlm_Acked[16] := FALSE; END_IF;
    IF rTmpVal <= rAlm_L_Limit[16] THEN bAlm_L_Active[16] := TRUE; END_IF;
END_IF;
(* Deadband Hysteresis Recovery *)
IF bAlm_HH_Active[16] AND (rTmpVal < (rAlm_HH_Limit[16] - rAlm_Deadband[16])) AND bAlm_Acked[16] THEN bAlm_HH_Active[16] := FALSE; END_IF;
IF bAlm_H_Active[16] AND (rTmpVal < (rAlm_H_Limit[16] - rAlm_Deadband[16])) THEN bAlm_H_Active[16] := FALSE; END_IF;
IF bAlm_LL_Active[16] AND (rTmpVal > (rAlm_LL_Limit[16] + rAlm_Deadband[16])) AND bAlm_Acked[16] THEN bAlm_LL_Active[16] := FALSE; END_IF;
IF bAlm_L_Active[16] AND (rTmpVal > (rAlm_L_Limit[16] + rAlm_Deadband[16])) THEN bAlm_L_Active[16] := FALSE; END_IF;

(* ISA-18.2 Tag 17: Zone 01 Bot Temp [deg C] *)
rTmpVal := rZone01_Bot_Filt_degC;
IF (rTmpVal >= rAlm_HH_Limit[17]) OR (rTmpVal >= rAlm_H_Limit[17]) OR (rTmpVal <= rAlm_LL_Limit[17]) OR (rTmpVal <= rAlm_L_Limit[17]) THEN
    rAlm_Timer_ms[17] := MIN(60000.0, rAlm_Timer_ms[17] + rCycleTime_ms);
ELSE
    rAlm_Timer_ms[17] := 0.0;
END_IF;
IF rAlm_Timer_ms[17] >= rAlm_OnDelay_ms[17] THEN
    IF rTmpVal >= rAlm_HH_Limit[17] THEN bAlm_HH_Active[17] := TRUE; bAlm_Acked[17] := FALSE; END_IF;
    IF rTmpVal >= rAlm_H_Limit[17] THEN bAlm_H_Active[17] := TRUE; END_IF;
    IF rTmpVal <= rAlm_LL_Limit[17] THEN bAlm_LL_Active[17] := TRUE; bAlm_Acked[17] := FALSE; END_IF;
    IF rTmpVal <= rAlm_L_Limit[17] THEN bAlm_L_Active[17] := TRUE; END_IF;
END_IF;
(* Deadband Hysteresis Recovery *)
IF bAlm_HH_Active[17] AND (rTmpVal < (rAlm_HH_Limit[17] - rAlm_Deadband[17])) AND bAlm_Acked[17] THEN bAlm_HH_Active[17] := FALSE; END_IF;
IF bAlm_H_Active[17] AND (rTmpVal < (rAlm_H_Limit[17] - rAlm_Deadband[17])) THEN bAlm_H_Active[17] := FALSE; END_IF;
IF bAlm_LL_Active[17] AND (rTmpVal > (rAlm_LL_Limit[17] + rAlm_Deadband[17])) AND bAlm_Acked[17] THEN bAlm_LL_Active[17] := FALSE; END_IF;
IF bAlm_L_Active[17] AND (rTmpVal > (rAlm_L_Limit[17] + rAlm_Deadband[17])) THEN bAlm_L_Active[17] := FALSE; END_IF;

(* ISA-18.2 Tag 18: Zone 02 Bot Temp [deg C] *)
rTmpVal := rZone02_Bot_Filt_degC;
IF (rTmpVal >= rAlm_HH_Limit[18]) OR (rTmpVal >= rAlm_H_Limit[18]) OR (rTmpVal <= rAlm_LL_Limit[18]) OR (rTmpVal <= rAlm_L_Limit[18]) THEN
    rAlm_Timer_ms[18] := MIN(60000.0, rAlm_Timer_ms[18] + rCycleTime_ms);
ELSE
    rAlm_Timer_ms[18] := 0.0;
END_IF;
IF rAlm_Timer_ms[18] >= rAlm_OnDelay_ms[18] THEN
    IF rTmpVal >= rAlm_HH_Limit[18] THEN bAlm_HH_Active[18] := TRUE; bAlm_Acked[18] := FALSE; END_IF;
    IF rTmpVal >= rAlm_H_Limit[18] THEN bAlm_H_Active[18] := TRUE; END_IF;
    IF rTmpVal <= rAlm_LL_Limit[18] THEN bAlm_LL_Active[18] := TRUE; bAlm_Acked[18] := FALSE; END_IF;
    IF rTmpVal <= rAlm_L_Limit[18] THEN bAlm_L_Active[18] := TRUE; END_IF;
END_IF;
(* Deadband Hysteresis Recovery *)
IF bAlm_HH_Active[18] AND (rTmpVal < (rAlm_HH_Limit[18] - rAlm_Deadband[18])) AND bAlm_Acked[18] THEN bAlm_HH_Active[18] := FALSE; END_IF;
IF bAlm_H_Active[18] AND (rTmpVal < (rAlm_H_Limit[18] - rAlm_Deadband[18])) THEN bAlm_H_Active[18] := FALSE; END_IF;
IF bAlm_LL_Active[18] AND (rTmpVal > (rAlm_LL_Limit[18] + rAlm_Deadband[18])) AND bAlm_Acked[18] THEN bAlm_LL_Active[18] := FALSE; END_IF;
IF bAlm_L_Active[18] AND (rTmpVal > (rAlm_L_Limit[18] + rAlm_Deadband[18])) THEN bAlm_L_Active[18] := FALSE; END_IF;

(* ISA-18.2 Tag 19: Zone 03 Bot Temp [deg C] *)
rTmpVal := rZone03_Bot_Filt_degC;
IF (rTmpVal >= rAlm_HH_Limit[19]) OR (rTmpVal >= rAlm_H_Limit[19]) OR (rTmpVal <= rAlm_LL_Limit[19]) OR (rTmpVal <= rAlm_L_Limit[19]) THEN
    rAlm_Timer_ms[19] := MIN(60000.0, rAlm_Timer_ms[19] + rCycleTime_ms);
ELSE
    rAlm_Timer_ms[19] := 0.0;
END_IF;
IF rAlm_Timer_ms[19] >= rAlm_OnDelay_ms[19] THEN
    IF rTmpVal >= rAlm_HH_Limit[19] THEN bAlm_HH_Active[19] := TRUE; bAlm_Acked[19] := FALSE; END_IF;
    IF rTmpVal >= rAlm_H_Limit[19] THEN bAlm_H_Active[19] := TRUE; END_IF;
    IF rTmpVal <= rAlm_LL_Limit[19] THEN bAlm_LL_Active[19] := TRUE; bAlm_Acked[19] := FALSE; END_IF;
    IF rTmpVal <= rAlm_L_Limit[19] THEN bAlm_L_Active[19] := TRUE; END_IF;
END_IF;
(* Deadband Hysteresis Recovery *)
IF bAlm_HH_Active[19] AND (rTmpVal < (rAlm_HH_Limit[19] - rAlm_Deadband[19])) AND bAlm_Acked[19] THEN bAlm_HH_Active[19] := FALSE; END_IF;
IF bAlm_H_Active[19] AND (rTmpVal < (rAlm_H_Limit[19] - rAlm_Deadband[19])) THEN bAlm_H_Active[19] := FALSE; END_IF;
IF bAlm_LL_Active[19] AND (rTmpVal > (rAlm_LL_Limit[19] + rAlm_Deadband[19])) AND bAlm_Acked[19] THEN bAlm_LL_Active[19] := FALSE; END_IF;
IF bAlm_L_Active[19] AND (rTmpVal > (rAlm_L_Limit[19] + rAlm_Deadband[19])) THEN bAlm_L_Active[19] := FALSE; END_IF;

(* ISA-18.2 Tag 20: Zone 04 Bot Temp [deg C] *)
rTmpVal := rZone04_Bot_Filt_degC;
IF (rTmpVal >= rAlm_HH_Limit[20]) OR (rTmpVal >= rAlm_H_Limit[20]) OR (rTmpVal <= rAlm_LL_Limit[20]) OR (rTmpVal <= rAlm_L_Limit[20]) THEN
    rAlm_Timer_ms[20] := MIN(60000.0, rAlm_Timer_ms[20] + rCycleTime_ms);
ELSE
    rAlm_Timer_ms[20] := 0.0;
END_IF;
IF rAlm_Timer_ms[20] >= rAlm_OnDelay_ms[20] THEN
    IF rTmpVal >= rAlm_HH_Limit[20] THEN bAlm_HH_Active[20] := TRUE; bAlm_Acked[20] := FALSE; END_IF;
    IF rTmpVal >= rAlm_H_Limit[20] THEN bAlm_H_Active[20] := TRUE; END_IF;
    IF rTmpVal <= rAlm_LL_Limit[20] THEN bAlm_LL_Active[20] := TRUE; bAlm_Acked[20] := FALSE; END_IF;
    IF rTmpVal <= rAlm_L_Limit[20] THEN bAlm_L_Active[20] := TRUE; END_IF;
END_IF;
(* Deadband Hysteresis Recovery *)
IF bAlm_HH_Active[20] AND (rTmpVal < (rAlm_HH_Limit[20] - rAlm_Deadband[20])) AND bAlm_Acked[20] THEN bAlm_HH_Active[20] := FALSE; END_IF;
IF bAlm_H_Active[20] AND (rTmpVal < (rAlm_H_Limit[20] - rAlm_Deadband[20])) THEN bAlm_H_Active[20] := FALSE; END_IF;
IF bAlm_LL_Active[20] AND (rTmpVal > (rAlm_LL_Limit[20] + rAlm_Deadband[20])) AND bAlm_Acked[20] THEN bAlm_LL_Active[20] := FALSE; END_IF;
IF bAlm_L_Active[20] AND (rTmpVal > (rAlm_L_Limit[20] + rAlm_Deadband[20])) THEN bAlm_L_Active[20] := FALSE; END_IF;

(* ISA-18.2 Tag 21: Zone 05 Bot Temp [deg C] *)
rTmpVal := rZone05_Bot_Filt_degC;
IF (rTmpVal >= rAlm_HH_Limit[21]) OR (rTmpVal >= rAlm_H_Limit[21]) OR (rTmpVal <= rAlm_LL_Limit[21]) OR (rTmpVal <= rAlm_L_Limit[21]) THEN
    rAlm_Timer_ms[21] := MIN(60000.0, rAlm_Timer_ms[21] + rCycleTime_ms);
ELSE
    rAlm_Timer_ms[21] := 0.0;
END_IF;
IF rAlm_Timer_ms[21] >= rAlm_OnDelay_ms[21] THEN
    IF rTmpVal >= rAlm_HH_Limit[21] THEN bAlm_HH_Active[21] := TRUE; bAlm_Acked[21] := FALSE; END_IF;
    IF rTmpVal >= rAlm_H_Limit[21] THEN bAlm_H_Active[21] := TRUE; END_IF;
    IF rTmpVal <= rAlm_LL_Limit[21] THEN bAlm_LL_Active[21] := TRUE; bAlm_Acked[21] := FALSE; END_IF;
    IF rTmpVal <= rAlm_L_Limit[21] THEN bAlm_L_Active[21] := TRUE; END_IF;
END_IF;
(* Deadband Hysteresis Recovery *)
IF bAlm_HH_Active[21] AND (rTmpVal < (rAlm_HH_Limit[21] - rAlm_Deadband[21])) AND bAlm_Acked[21] THEN bAlm_HH_Active[21] := FALSE; END_IF;
IF bAlm_H_Active[21] AND (rTmpVal < (rAlm_H_Limit[21] - rAlm_Deadband[21])) THEN bAlm_H_Active[21] := FALSE; END_IF;
IF bAlm_LL_Active[21] AND (rTmpVal > (rAlm_LL_Limit[21] + rAlm_Deadband[21])) AND bAlm_Acked[21] THEN bAlm_LL_Active[21] := FALSE; END_IF;
IF bAlm_L_Active[21] AND (rTmpVal > (rAlm_L_Limit[21] + rAlm_Deadband[21])) THEN bAlm_L_Active[21] := FALSE; END_IF;

(* ISA-18.2 Tag 22: Zone 06 Bot Temp [deg C] *)
rTmpVal := rZone06_Bot_Filt_degC;
IF (rTmpVal >= rAlm_HH_Limit[22]) OR (rTmpVal >= rAlm_H_Limit[22]) OR (rTmpVal <= rAlm_LL_Limit[22]) OR (rTmpVal <= rAlm_L_Limit[22]) THEN
    rAlm_Timer_ms[22] := MIN(60000.0, rAlm_Timer_ms[22] + rCycleTime_ms);
ELSE
    rAlm_Timer_ms[22] := 0.0;
END_IF;
IF rAlm_Timer_ms[22] >= rAlm_OnDelay_ms[22] THEN
    IF rTmpVal >= rAlm_HH_Limit[22] THEN bAlm_HH_Active[22] := TRUE; bAlm_Acked[22] := FALSE; END_IF;
    IF rTmpVal >= rAlm_H_Limit[22] THEN bAlm_H_Active[22] := TRUE; END_IF;
    IF rTmpVal <= rAlm_LL_Limit[22] THEN bAlm_LL_Active[22] := TRUE; bAlm_Acked[22] := FALSE; END_IF;
    IF rTmpVal <= rAlm_L_Limit[22] THEN bAlm_L_Active[22] := TRUE; END_IF;
END_IF;
(* Deadband Hysteresis Recovery *)
IF bAlm_HH_Active[22] AND (rTmpVal < (rAlm_HH_Limit[22] - rAlm_Deadband[22])) AND bAlm_Acked[22] THEN bAlm_HH_Active[22] := FALSE; END_IF;
IF bAlm_H_Active[22] AND (rTmpVal < (rAlm_H_Limit[22] - rAlm_Deadband[22])) THEN bAlm_H_Active[22] := FALSE; END_IF;
IF bAlm_LL_Active[22] AND (rTmpVal > (rAlm_LL_Limit[22] + rAlm_Deadband[22])) AND bAlm_Acked[22] THEN bAlm_LL_Active[22] := FALSE; END_IF;
IF bAlm_L_Active[22] AND (rTmpVal > (rAlm_L_Limit[22] + rAlm_Deadband[22])) THEN bAlm_L_Active[22] := FALSE; END_IF;

(* ISA-18.2 Tag 23: Zone 07 Bot Temp [deg C] *)
rTmpVal := rZone07_Bot_Filt_degC;
IF (rTmpVal >= rAlm_HH_Limit[23]) OR (rTmpVal >= rAlm_H_Limit[23]) OR (rTmpVal <= rAlm_LL_Limit[23]) OR (rTmpVal <= rAlm_L_Limit[23]) THEN
    rAlm_Timer_ms[23] := MIN(60000.0, rAlm_Timer_ms[23] + rCycleTime_ms);
ELSE
    rAlm_Timer_ms[23] := 0.0;
END_IF;
IF rAlm_Timer_ms[23] >= rAlm_OnDelay_ms[23] THEN
    IF rTmpVal >= rAlm_HH_Limit[23] THEN bAlm_HH_Active[23] := TRUE; bAlm_Acked[23] := FALSE; END_IF;
    IF rTmpVal >= rAlm_H_Limit[23] THEN bAlm_H_Active[23] := TRUE; END_IF;
    IF rTmpVal <= rAlm_LL_Limit[23] THEN bAlm_LL_Active[23] := TRUE; bAlm_Acked[23] := FALSE; END_IF;
    IF rTmpVal <= rAlm_L_Limit[23] THEN bAlm_L_Active[23] := TRUE; END_IF;
END_IF;
(* Deadband Hysteresis Recovery *)
IF bAlm_HH_Active[23] AND (rTmpVal < (rAlm_HH_Limit[23] - rAlm_Deadband[23])) AND bAlm_Acked[23] THEN bAlm_HH_Active[23] := FALSE; END_IF;
IF bAlm_H_Active[23] AND (rTmpVal < (rAlm_H_Limit[23] - rAlm_Deadband[23])) THEN bAlm_H_Active[23] := FALSE; END_IF;
IF bAlm_LL_Active[23] AND (rTmpVal > (rAlm_LL_Limit[23] + rAlm_Deadband[23])) AND bAlm_Acked[23] THEN bAlm_LL_Active[23] := FALSE; END_IF;
IF bAlm_L_Active[23] AND (rTmpVal > (rAlm_L_Limit[23] + rAlm_Deadband[23])) THEN bAlm_L_Active[23] := FALSE; END_IF;

(* ISA-18.2 Tag 24: Zone 08 Bot Temp [deg C] *)
rTmpVal := rZone08_Bot_Filt_degC;
IF (rTmpVal >= rAlm_HH_Limit[24]) OR (rTmpVal >= rAlm_H_Limit[24]) OR (rTmpVal <= rAlm_LL_Limit[24]) OR (rTmpVal <= rAlm_L_Limit[24]) THEN
    rAlm_Timer_ms[24] := MIN(60000.0, rAlm_Timer_ms[24] + rCycleTime_ms);
ELSE
    rAlm_Timer_ms[24] := 0.0;
END_IF;
IF rAlm_Timer_ms[24] >= rAlm_OnDelay_ms[24] THEN
    IF rTmpVal >= rAlm_HH_Limit[24] THEN bAlm_HH_Active[24] := TRUE; bAlm_Acked[24] := FALSE; END_IF;
    IF rTmpVal >= rAlm_H_Limit[24] THEN bAlm_H_Active[24] := TRUE; END_IF;
    IF rTmpVal <= rAlm_LL_Limit[24] THEN bAlm_LL_Active[24] := TRUE; bAlm_Acked[24] := FALSE; END_IF;
    IF rTmpVal <= rAlm_L_Limit[24] THEN bAlm_L_Active[24] := TRUE; END_IF;
END_IF;
(* Deadband Hysteresis Recovery *)
IF bAlm_HH_Active[24] AND (rTmpVal < (rAlm_HH_Limit[24] - rAlm_Deadband[24])) AND bAlm_Acked[24] THEN bAlm_HH_Active[24] := FALSE; END_IF;
IF bAlm_H_Active[24] AND (rTmpVal < (rAlm_H_Limit[24] - rAlm_Deadband[24])) THEN bAlm_H_Active[24] := FALSE; END_IF;
IF bAlm_LL_Active[24] AND (rTmpVal > (rAlm_LL_Limit[24] + rAlm_Deadband[24])) AND bAlm_Acked[24] THEN bAlm_LL_Active[24] := FALSE; END_IF;
IF bAlm_L_Active[24] AND (rTmpVal > (rAlm_L_Limit[24] + rAlm_Deadband[24])) THEN bAlm_L_Active[24] := FALSE; END_IF;

(* ISA-18.2 Tag 25: Zone 09 Bot Temp [deg C] *)
rTmpVal := rZone09_Bot_Filt_degC;
IF (rTmpVal >= rAlm_HH_Limit[25]) OR (rTmpVal >= rAlm_H_Limit[25]) OR (rTmpVal <= rAlm_LL_Limit[25]) OR (rTmpVal <= rAlm_L_Limit[25]) THEN
    rAlm_Timer_ms[25] := MIN(60000.0, rAlm_Timer_ms[25] + rCycleTime_ms);
ELSE
    rAlm_Timer_ms[25] := 0.0;
END_IF;
IF rAlm_Timer_ms[25] >= rAlm_OnDelay_ms[25] THEN
    IF rTmpVal >= rAlm_HH_Limit[25] THEN bAlm_HH_Active[25] := TRUE; bAlm_Acked[25] := FALSE; END_IF;
    IF rTmpVal >= rAlm_H_Limit[25] THEN bAlm_H_Active[25] := TRUE; END_IF;
    IF rTmpVal <= rAlm_LL_Limit[25] THEN bAlm_LL_Active[25] := TRUE; bAlm_Acked[25] := FALSE; END_IF;
    IF rTmpVal <= rAlm_L_Limit[25] THEN bAlm_L_Active[25] := TRUE; END_IF;
END_IF;
(* Deadband Hysteresis Recovery *)
IF bAlm_HH_Active[25] AND (rTmpVal < (rAlm_HH_Limit[25] - rAlm_Deadband[25])) AND bAlm_Acked[25] THEN bAlm_HH_Active[25] := FALSE; END_IF;
IF bAlm_H_Active[25] AND (rTmpVal < (rAlm_H_Limit[25] - rAlm_Deadband[25])) THEN bAlm_H_Active[25] := FALSE; END_IF;
IF bAlm_LL_Active[25] AND (rTmpVal > (rAlm_LL_Limit[25] + rAlm_Deadband[25])) AND bAlm_Acked[25] THEN bAlm_LL_Active[25] := FALSE; END_IF;
IF bAlm_L_Active[25] AND (rTmpVal > (rAlm_L_Limit[25] + rAlm_Deadband[25])) THEN bAlm_L_Active[25] := FALSE; END_IF;

(* ISA-18.2 Tag 26: Zone 10 Bot Temp [deg C] *)
rTmpVal := rZone10_Bot_Filt_degC;
IF (rTmpVal >= rAlm_HH_Limit[26]) OR (rTmpVal >= rAlm_H_Limit[26]) OR (rTmpVal <= rAlm_LL_Limit[26]) OR (rTmpVal <= rAlm_L_Limit[26]) THEN
    rAlm_Timer_ms[26] := MIN(60000.0, rAlm_Timer_ms[26] + rCycleTime_ms);
ELSE
    rAlm_Timer_ms[26] := 0.0;
END_IF;
IF rAlm_Timer_ms[26] >= rAlm_OnDelay_ms[26] THEN
    IF rTmpVal >= rAlm_HH_Limit[26] THEN bAlm_HH_Active[26] := TRUE; bAlm_Acked[26] := FALSE; END_IF;
    IF rTmpVal >= rAlm_H_Limit[26] THEN bAlm_H_Active[26] := TRUE; END_IF;
    IF rTmpVal <= rAlm_LL_Limit[26] THEN bAlm_LL_Active[26] := TRUE; bAlm_Acked[26] := FALSE; END_IF;
    IF rTmpVal <= rAlm_L_Limit[26] THEN bAlm_L_Active[26] := TRUE; END_IF;
END_IF;
(* Deadband Hysteresis Recovery *)
IF bAlm_HH_Active[26] AND (rTmpVal < (rAlm_HH_Limit[26] - rAlm_Deadband[26])) AND bAlm_Acked[26] THEN bAlm_HH_Active[26] := FALSE; END_IF;
IF bAlm_H_Active[26] AND (rTmpVal < (rAlm_H_Limit[26] - rAlm_Deadband[26])) THEN bAlm_H_Active[26] := FALSE; END_IF;
IF bAlm_LL_Active[26] AND (rTmpVal > (rAlm_LL_Limit[26] + rAlm_Deadband[26])) AND bAlm_Acked[26] THEN bAlm_LL_Active[26] := FALSE; END_IF;
IF bAlm_L_Active[26] AND (rTmpVal > (rAlm_L_Limit[26] + rAlm_Deadband[26])) THEN bAlm_L_Active[26] := FALSE; END_IF;

(* ISA-18.2 Tag 27: Zone 11 Bot Temp [deg C] *)
rTmpVal := rZone11_Bot_Filt_degC;
IF (rTmpVal >= rAlm_HH_Limit[27]) OR (rTmpVal >= rAlm_H_Limit[27]) OR (rTmpVal <= rAlm_LL_Limit[27]) OR (rTmpVal <= rAlm_L_Limit[27]) THEN
    rAlm_Timer_ms[27] := MIN(60000.0, rAlm_Timer_ms[27] + rCycleTime_ms);
ELSE
    rAlm_Timer_ms[27] := 0.0;
END_IF;
IF rAlm_Timer_ms[27] >= rAlm_OnDelay_ms[27] THEN
    IF rTmpVal >= rAlm_HH_Limit[27] THEN bAlm_HH_Active[27] := TRUE; bAlm_Acked[27] := FALSE; END_IF;
    IF rTmpVal >= rAlm_H_Limit[27] THEN bAlm_H_Active[27] := TRUE; END_IF;
    IF rTmpVal <= rAlm_LL_Limit[27] THEN bAlm_LL_Active[27] := TRUE; bAlm_Acked[27] := FALSE; END_IF;
    IF rTmpVal <= rAlm_L_Limit[27] THEN bAlm_L_Active[27] := TRUE; END_IF;
END_IF;
(* Deadband Hysteresis Recovery *)
IF bAlm_HH_Active[27] AND (rTmpVal < (rAlm_HH_Limit[27] - rAlm_Deadband[27])) AND bAlm_Acked[27] THEN bAlm_HH_Active[27] := FALSE; END_IF;
IF bAlm_H_Active[27] AND (rTmpVal < (rAlm_H_Limit[27] - rAlm_Deadband[27])) THEN bAlm_H_Active[27] := FALSE; END_IF;
IF bAlm_LL_Active[27] AND (rTmpVal > (rAlm_LL_Limit[27] + rAlm_Deadband[27])) AND bAlm_Acked[27] THEN bAlm_LL_Active[27] := FALSE; END_IF;
IF bAlm_L_Active[27] AND (rTmpVal > (rAlm_L_Limit[27] + rAlm_Deadband[27])) THEN bAlm_L_Active[27] := FALSE; END_IF;

(* ISA-18.2 Tag 28: Zone 12 Bot Temp [deg C] *)
rTmpVal := rZone12_Bot_Filt_degC;
IF (rTmpVal >= rAlm_HH_Limit[28]) OR (rTmpVal >= rAlm_H_Limit[28]) OR (rTmpVal <= rAlm_LL_Limit[28]) OR (rTmpVal <= rAlm_L_Limit[28]) THEN
    rAlm_Timer_ms[28] := MIN(60000.0, rAlm_Timer_ms[28] + rCycleTime_ms);
ELSE
    rAlm_Timer_ms[28] := 0.0;
END_IF;
IF rAlm_Timer_ms[28] >= rAlm_OnDelay_ms[28] THEN
    IF rTmpVal >= rAlm_HH_Limit[28] THEN bAlm_HH_Active[28] := TRUE; bAlm_Acked[28] := FALSE; END_IF;
    IF rTmpVal >= rAlm_H_Limit[28] THEN bAlm_H_Active[28] := TRUE; END_IF;
    IF rTmpVal <= rAlm_LL_Limit[28] THEN bAlm_LL_Active[28] := TRUE; bAlm_Acked[28] := FALSE; END_IF;
    IF rTmpVal <= rAlm_L_Limit[28] THEN bAlm_L_Active[28] := TRUE; END_IF;
END_IF;
(* Deadband Hysteresis Recovery *)
IF bAlm_HH_Active[28] AND (rTmpVal < (rAlm_HH_Limit[28] - rAlm_Deadband[28])) AND bAlm_Acked[28] THEN bAlm_HH_Active[28] := FALSE; END_IF;
IF bAlm_H_Active[28] AND (rTmpVal < (rAlm_H_Limit[28] - rAlm_Deadband[28])) THEN bAlm_H_Active[28] := FALSE; END_IF;
IF bAlm_LL_Active[28] AND (rTmpVal > (rAlm_LL_Limit[28] + rAlm_Deadband[28])) AND bAlm_Acked[28] THEN bAlm_LL_Active[28] := FALSE; END_IF;
IF bAlm_L_Active[28] AND (rTmpVal > (rAlm_L_Limit[28] + rAlm_Deadband[28])) THEN bAlm_L_Active[28] := FALSE; END_IF;

(* ISA-18.2 Tag 29: Zone 13 Bot Temp [deg C] *)
rTmpVal := rZone13_Bot_Filt_degC;
IF (rTmpVal >= rAlm_HH_Limit[29]) OR (rTmpVal >= rAlm_H_Limit[29]) OR (rTmpVal <= rAlm_LL_Limit[29]) OR (rTmpVal <= rAlm_L_Limit[29]) THEN
    rAlm_Timer_ms[29] := MIN(60000.0, rAlm_Timer_ms[29] + rCycleTime_ms);
ELSE
    rAlm_Timer_ms[29] := 0.0;
END_IF;
IF rAlm_Timer_ms[29] >= rAlm_OnDelay_ms[29] THEN
    IF rTmpVal >= rAlm_HH_Limit[29] THEN bAlm_HH_Active[29] := TRUE; bAlm_Acked[29] := FALSE; END_IF;
    IF rTmpVal >= rAlm_H_Limit[29] THEN bAlm_H_Active[29] := TRUE; END_IF;
    IF rTmpVal <= rAlm_LL_Limit[29] THEN bAlm_LL_Active[29] := TRUE; bAlm_Acked[29] := FALSE; END_IF;
    IF rTmpVal <= rAlm_L_Limit[29] THEN bAlm_L_Active[29] := TRUE; END_IF;
END_IF;
(* Deadband Hysteresis Recovery *)
IF bAlm_HH_Active[29] AND (rTmpVal < (rAlm_HH_Limit[29] - rAlm_Deadband[29])) AND bAlm_Acked[29] THEN bAlm_HH_Active[29] := FALSE; END_IF;
IF bAlm_H_Active[29] AND (rTmpVal < (rAlm_H_Limit[29] - rAlm_Deadband[29])) THEN bAlm_H_Active[29] := FALSE; END_IF;
IF bAlm_LL_Active[29] AND (rTmpVal > (rAlm_LL_Limit[29] + rAlm_Deadband[29])) AND bAlm_Acked[29] THEN bAlm_LL_Active[29] := FALSE; END_IF;
IF bAlm_L_Active[29] AND (rTmpVal > (rAlm_L_Limit[29] + rAlm_Deadband[29])) THEN bAlm_L_Active[29] := FALSE; END_IF;

(* ISA-18.2 Tag 30: Zone 14 Bot Temp [deg C] *)
rTmpVal := rZone14_Bot_Filt_degC;
IF (rTmpVal >= rAlm_HH_Limit[30]) OR (rTmpVal >= rAlm_H_Limit[30]) OR (rTmpVal <= rAlm_LL_Limit[30]) OR (rTmpVal <= rAlm_L_Limit[30]) THEN
    rAlm_Timer_ms[30] := MIN(60000.0, rAlm_Timer_ms[30] + rCycleTime_ms);
ELSE
    rAlm_Timer_ms[30] := 0.0;
END_IF;
IF rAlm_Timer_ms[30] >= rAlm_OnDelay_ms[30] THEN
    IF rTmpVal >= rAlm_HH_Limit[30] THEN bAlm_HH_Active[30] := TRUE; bAlm_Acked[30] := FALSE; END_IF;
    IF rTmpVal >= rAlm_H_Limit[30] THEN bAlm_H_Active[30] := TRUE; END_IF;
    IF rTmpVal <= rAlm_LL_Limit[30] THEN bAlm_LL_Active[30] := TRUE; bAlm_Acked[30] := FALSE; END_IF;
    IF rTmpVal <= rAlm_L_Limit[30] THEN bAlm_L_Active[30] := TRUE; END_IF;
END_IF;
(* Deadband Hysteresis Recovery *)
IF bAlm_HH_Active[30] AND (rTmpVal < (rAlm_HH_Limit[30] - rAlm_Deadband[30])) AND bAlm_Acked[30] THEN bAlm_HH_Active[30] := FALSE; END_IF;
IF bAlm_H_Active[30] AND (rTmpVal < (rAlm_H_Limit[30] - rAlm_Deadband[30])) THEN bAlm_H_Active[30] := FALSE; END_IF;
IF bAlm_LL_Active[30] AND (rTmpVal > (rAlm_LL_Limit[30] + rAlm_Deadband[30])) AND bAlm_Acked[30] THEN bAlm_LL_Active[30] := FALSE; END_IF;
IF bAlm_L_Active[30] AND (rTmpVal > (rAlm_L_Limit[30] + rAlm_Deadband[30])) THEN bAlm_L_Active[30] := FALSE; END_IF;

(* ISA-18.2 Tag 31: Zone 15 Bot Temp [deg C] *)
rTmpVal := rZone15_Bot_Filt_degC;
IF (rTmpVal >= rAlm_HH_Limit[31]) OR (rTmpVal >= rAlm_H_Limit[31]) OR (rTmpVal <= rAlm_LL_Limit[31]) OR (rTmpVal <= rAlm_L_Limit[31]) THEN
    rAlm_Timer_ms[31] := MIN(60000.0, rAlm_Timer_ms[31] + rCycleTime_ms);
ELSE
    rAlm_Timer_ms[31] := 0.0;
END_IF;
IF rAlm_Timer_ms[31] >= rAlm_OnDelay_ms[31] THEN
    IF rTmpVal >= rAlm_HH_Limit[31] THEN bAlm_HH_Active[31] := TRUE; bAlm_Acked[31] := FALSE; END_IF;
    IF rTmpVal >= rAlm_H_Limit[31] THEN bAlm_H_Active[31] := TRUE; END_IF;
    IF rTmpVal <= rAlm_LL_Limit[31] THEN bAlm_LL_Active[31] := TRUE; bAlm_Acked[31] := FALSE; END_IF;
    IF rTmpVal <= rAlm_L_Limit[31] THEN bAlm_L_Active[31] := TRUE; END_IF;
END_IF;
(* Deadband Hysteresis Recovery *)
IF bAlm_HH_Active[31] AND (rTmpVal < (rAlm_HH_Limit[31] - rAlm_Deadband[31])) AND bAlm_Acked[31] THEN bAlm_HH_Active[31] := FALSE; END_IF;
IF bAlm_H_Active[31] AND (rTmpVal < (rAlm_H_Limit[31] - rAlm_Deadband[31])) THEN bAlm_H_Active[31] := FALSE; END_IF;
IF bAlm_LL_Active[31] AND (rTmpVal > (rAlm_LL_Limit[31] + rAlm_Deadband[31])) AND bAlm_Acked[31] THEN bAlm_LL_Active[31] := FALSE; END_IF;
IF bAlm_L_Active[31] AND (rTmpVal > (rAlm_L_Limit[31] + rAlm_Deadband[31])) THEN bAlm_L_Active[31] := FALSE; END_IF;

(* ISA-18.2 Tag 32: Zone 16 Bot Temp [deg C] *)
rTmpVal := rZone16_Bot_Filt_degC;
IF (rTmpVal >= rAlm_HH_Limit[32]) OR (rTmpVal >= rAlm_H_Limit[32]) OR (rTmpVal <= rAlm_LL_Limit[32]) OR (rTmpVal <= rAlm_L_Limit[32]) THEN
    rAlm_Timer_ms[32] := MIN(60000.0, rAlm_Timer_ms[32] + rCycleTime_ms);
ELSE
    rAlm_Timer_ms[32] := 0.0;
END_IF;
IF rAlm_Timer_ms[32] >= rAlm_OnDelay_ms[32] THEN
    IF rTmpVal >= rAlm_HH_Limit[32] THEN bAlm_HH_Active[32] := TRUE; bAlm_Acked[32] := FALSE; END_IF;
    IF rTmpVal >= rAlm_H_Limit[32] THEN bAlm_H_Active[32] := TRUE; END_IF;
    IF rTmpVal <= rAlm_LL_Limit[32] THEN bAlm_LL_Active[32] := TRUE; bAlm_Acked[32] := FALSE; END_IF;
    IF rTmpVal <= rAlm_L_Limit[32] THEN bAlm_L_Active[32] := TRUE; END_IF;
END_IF;
(* Deadband Hysteresis Recovery *)
IF bAlm_HH_Active[32] AND (rTmpVal < (rAlm_HH_Limit[32] - rAlm_Deadband[32])) AND bAlm_Acked[32] THEN bAlm_HH_Active[32] := FALSE; END_IF;
IF bAlm_H_Active[32] AND (rTmpVal < (rAlm_H_Limit[32] - rAlm_Deadband[32])) THEN bAlm_H_Active[32] := FALSE; END_IF;
IF bAlm_LL_Active[32] AND (rTmpVal > (rAlm_LL_Limit[32] + rAlm_Deadband[32])) AND bAlm_Acked[32] THEN bAlm_LL_Active[32] := FALSE; END_IF;
IF bAlm_L_Active[32] AND (rTmpVal > (rAlm_L_Limit[32] + rAlm_Deadband[32])) THEN bAlm_L_Active[32] := FALSE; END_IF;

(* ISA-18.2 Tag 33: Cooling Zone 1 Temp [deg C] *)
rTmpVal := rCool1_AirTemp_degC;
IF (rTmpVal >= rAlm_HH_Limit[33]) OR (rTmpVal >= rAlm_H_Limit[33]) OR (rTmpVal <= rAlm_LL_Limit[33]) OR (rTmpVal <= rAlm_L_Limit[33]) THEN
    rAlm_Timer_ms[33] := MIN(60000.0, rAlm_Timer_ms[33] + rCycleTime_ms);
ELSE
    rAlm_Timer_ms[33] := 0.0;
END_IF;
IF rAlm_Timer_ms[33] >= rAlm_OnDelay_ms[33] THEN
    IF rTmpVal >= rAlm_HH_Limit[33] THEN bAlm_HH_Active[33] := TRUE; bAlm_Acked[33] := FALSE; END_IF;
    IF rTmpVal >= rAlm_H_Limit[33] THEN bAlm_H_Active[33] := TRUE; END_IF;
    IF rTmpVal <= rAlm_LL_Limit[33] THEN bAlm_LL_Active[33] := TRUE; bAlm_Acked[33] := FALSE; END_IF;
    IF rTmpVal <= rAlm_L_Limit[33] THEN bAlm_L_Active[33] := TRUE; END_IF;
END_IF;
(* Deadband Hysteresis Recovery *)
IF bAlm_HH_Active[33] AND (rTmpVal < (rAlm_HH_Limit[33] - rAlm_Deadband[33])) AND bAlm_Acked[33] THEN bAlm_HH_Active[33] := FALSE; END_IF;
IF bAlm_H_Active[33] AND (rTmpVal < (rAlm_H_Limit[33] - rAlm_Deadband[33])) THEN bAlm_H_Active[33] := FALSE; END_IF;
IF bAlm_LL_Active[33] AND (rTmpVal > (rAlm_LL_Limit[33] + rAlm_Deadband[33])) AND bAlm_Acked[33] THEN bAlm_LL_Active[33] := FALSE; END_IF;
IF bAlm_L_Active[33] AND (rTmpVal > (rAlm_L_Limit[33] + rAlm_Deadband[33])) THEN bAlm_L_Active[33] := FALSE; END_IF;

(* ISA-18.2 Tag 34: Cooling Zone 2 Temp [deg C] *)
rTmpVal := rCool2_AirTemp_degC;
IF (rTmpVal >= rAlm_HH_Limit[34]) OR (rTmpVal >= rAlm_H_Limit[34]) OR (rTmpVal <= rAlm_LL_Limit[34]) OR (rTmpVal <= rAlm_L_Limit[34]) THEN
    rAlm_Timer_ms[34] := MIN(60000.0, rAlm_Timer_ms[34] + rCycleTime_ms);
ELSE
    rAlm_Timer_ms[34] := 0.0;
END_IF;
IF rAlm_Timer_ms[34] >= rAlm_OnDelay_ms[34] THEN
    IF rTmpVal >= rAlm_HH_Limit[34] THEN bAlm_HH_Active[34] := TRUE; bAlm_Acked[34] := FALSE; END_IF;
    IF rTmpVal >= rAlm_H_Limit[34] THEN bAlm_H_Active[34] := TRUE; END_IF;
    IF rTmpVal <= rAlm_LL_Limit[34] THEN bAlm_LL_Active[34] := TRUE; bAlm_Acked[34] := FALSE; END_IF;
    IF rTmpVal <= rAlm_L_Limit[34] THEN bAlm_L_Active[34] := TRUE; END_IF;
END_IF;
(* Deadband Hysteresis Recovery *)
IF bAlm_HH_Active[34] AND (rTmpVal < (rAlm_HH_Limit[34] - rAlm_Deadband[34])) AND bAlm_Acked[34] THEN bAlm_HH_Active[34] := FALSE; END_IF;
IF bAlm_H_Active[34] AND (rTmpVal < (rAlm_H_Limit[34] - rAlm_Deadband[34])) THEN bAlm_H_Active[34] := FALSE; END_IF;
IF bAlm_LL_Active[34] AND (rTmpVal > (rAlm_LL_Limit[34] + rAlm_Deadband[34])) AND bAlm_Acked[34] THEN bAlm_LL_Active[34] := FALSE; END_IF;
IF bAlm_L_Active[34] AND (rTmpVal > (rAlm_L_Limit[34] + rAlm_Deadband[34])) THEN bAlm_L_Active[34] := FALSE; END_IF;

(* ISA-18.2 Tag 35: Peak Zone 2oo3 O2 [ppm] *)
rTmpVal := rVoted_O2_Peak_ppm;
IF (rTmpVal >= rAlm_HH_Limit[35]) OR (rTmpVal >= rAlm_H_Limit[35]) OR (rTmpVal <= rAlm_LL_Limit[35]) OR (rTmpVal <= rAlm_L_Limit[35]) THEN
    rAlm_Timer_ms[35] := MIN(60000.0, rAlm_Timer_ms[35] + rCycleTime_ms);
ELSE
    rAlm_Timer_ms[35] := 0.0;
END_IF;
IF rAlm_Timer_ms[35] >= rAlm_OnDelay_ms[35] THEN
    IF rTmpVal >= rAlm_HH_Limit[35] THEN bAlm_HH_Active[35] := TRUE; bAlm_Acked[35] := FALSE; END_IF;
    IF rTmpVal >= rAlm_H_Limit[35] THEN bAlm_H_Active[35] := TRUE; END_IF;
    IF rTmpVal <= rAlm_LL_Limit[35] THEN bAlm_LL_Active[35] := TRUE; bAlm_Acked[35] := FALSE; END_IF;
    IF rTmpVal <= rAlm_L_Limit[35] THEN bAlm_L_Active[35] := TRUE; END_IF;
END_IF;
(* Deadband Hysteresis Recovery *)
IF bAlm_HH_Active[35] AND (rTmpVal < (rAlm_HH_Limit[35] - rAlm_Deadband[35])) AND bAlm_Acked[35] THEN bAlm_HH_Active[35] := FALSE; END_IF;
IF bAlm_H_Active[35] AND (rTmpVal < (rAlm_H_Limit[35] - rAlm_Deadband[35])) THEN bAlm_H_Active[35] := FALSE; END_IF;
IF bAlm_LL_Active[35] AND (rTmpVal > (rAlm_LL_Limit[35] + rAlm_Deadband[35])) AND bAlm_Acked[35] THEN bAlm_LL_Active[35] := FALSE; END_IF;
IF bAlm_L_Active[35] AND (rTmpVal > (rAlm_L_Limit[35] + rAlm_Deadband[35])) THEN bAlm_L_Active[35] := FALSE; END_IF;

(* ISA-18.2 Tag 36: Pre-Reflow 2oo3 O2 [ppm] *)
rTmpVal := rVoted_O2_Pre_ppm;
IF (rTmpVal >= rAlm_HH_Limit[36]) OR (rTmpVal >= rAlm_H_Limit[36]) OR (rTmpVal <= rAlm_LL_Limit[36]) OR (rTmpVal <= rAlm_L_Limit[36]) THEN
    rAlm_Timer_ms[36] := MIN(60000.0, rAlm_Timer_ms[36] + rCycleTime_ms);
ELSE
    rAlm_Timer_ms[36] := 0.0;
END_IF;
IF rAlm_Timer_ms[36] >= rAlm_OnDelay_ms[36] THEN
    IF rTmpVal >= rAlm_HH_Limit[36] THEN bAlm_HH_Active[36] := TRUE; bAlm_Acked[36] := FALSE; END_IF;
    IF rTmpVal >= rAlm_H_Limit[36] THEN bAlm_H_Active[36] := TRUE; END_IF;
    IF rTmpVal <= rAlm_LL_Limit[36] THEN bAlm_LL_Active[36] := TRUE; bAlm_Acked[36] := FALSE; END_IF;
    IF rTmpVal <= rAlm_L_Limit[36] THEN bAlm_L_Active[36] := TRUE; END_IF;
END_IF;
(* Deadband Hysteresis Recovery *)
IF bAlm_HH_Active[36] AND (rTmpVal < (rAlm_HH_Limit[36] - rAlm_Deadband[36])) AND bAlm_Acked[36] THEN bAlm_HH_Active[36] := FALSE; END_IF;
IF bAlm_H_Active[36] AND (rTmpVal < (rAlm_H_Limit[36] - rAlm_Deadband[36])) THEN bAlm_H_Active[36] := FALSE; END_IF;
IF bAlm_LL_Active[36] AND (rTmpVal > (rAlm_LL_Limit[36] + rAlm_Deadband[36])) AND bAlm_Acked[36] THEN bAlm_LL_Active[36] := FALSE; END_IF;
IF bAlm_L_Active[36] AND (rTmpVal > (rAlm_L_Limit[36] + rAlm_Deadband[36])) THEN bAlm_L_Active[36] := FALSE; END_IF;

(* ISA-18.2 Tag 37: N2 Supply Pressure [Pa] *)
rTmpVal := rVoted_N2_Press_Pa;
IF (rTmpVal >= rAlm_HH_Limit[37]) OR (rTmpVal >= rAlm_H_Limit[37]) OR (rTmpVal <= rAlm_LL_Limit[37]) OR (rTmpVal <= rAlm_L_Limit[37]) THEN
    rAlm_Timer_ms[37] := MIN(60000.0, rAlm_Timer_ms[37] + rCycleTime_ms);
ELSE
    rAlm_Timer_ms[37] := 0.0;
END_IF;
IF rAlm_Timer_ms[37] >= rAlm_OnDelay_ms[37] THEN
    IF rTmpVal >= rAlm_HH_Limit[37] THEN bAlm_HH_Active[37] := TRUE; bAlm_Acked[37] := FALSE; END_IF;
    IF rTmpVal >= rAlm_H_Limit[37] THEN bAlm_H_Active[37] := TRUE; END_IF;
    IF rTmpVal <= rAlm_LL_Limit[37] THEN bAlm_LL_Active[37] := TRUE; bAlm_Acked[37] := FALSE; END_IF;
    IF rTmpVal <= rAlm_L_Limit[37] THEN bAlm_L_Active[37] := TRUE; END_IF;
END_IF;
(* Deadband Hysteresis Recovery *)
IF bAlm_HH_Active[37] AND (rTmpVal < (rAlm_HH_Limit[37] - rAlm_Deadband[37])) AND bAlm_Acked[37] THEN bAlm_HH_Active[37] := FALSE; END_IF;
IF bAlm_H_Active[37] AND (rTmpVal < (rAlm_H_Limit[37] - rAlm_Deadband[37])) THEN bAlm_H_Active[37] := FALSE; END_IF;
IF bAlm_LL_Active[37] AND (rTmpVal > (rAlm_LL_Limit[37] + rAlm_Deadband[37])) AND bAlm_Acked[37] THEN bAlm_LL_Active[37] := FALSE; END_IF;
IF bAlm_L_Active[37] AND (rTmpVal > (rAlm_L_Limit[37] + rAlm_Deadband[37])) THEN bAlm_L_Active[37] := FALSE; END_IF;

(* ISA-18.2 Tag 38: Mesh Belt Sync Err [mm/s] *)
rTmpVal := (rMeshBelt_SpeedCmd_mm_s - rBeltSpeedFilt_mm_s);
IF (rTmpVal >= rAlm_HH_Limit[38]) OR (rTmpVal >= rAlm_H_Limit[38]) OR (rTmpVal <= rAlm_LL_Limit[38]) OR (rTmpVal <= rAlm_L_Limit[38]) THEN
    rAlm_Timer_ms[38] := MIN(60000.0, rAlm_Timer_ms[38] + rCycleTime_ms);
ELSE
    rAlm_Timer_ms[38] := 0.0;
END_IF;
IF rAlm_Timer_ms[38] >= rAlm_OnDelay_ms[38] THEN
    IF rTmpVal >= rAlm_HH_Limit[38] THEN bAlm_HH_Active[38] := TRUE; bAlm_Acked[38] := FALSE; END_IF;
    IF rTmpVal >= rAlm_H_Limit[38] THEN bAlm_H_Active[38] := TRUE; END_IF;
    IF rTmpVal <= rAlm_LL_Limit[38] THEN bAlm_LL_Active[38] := TRUE; bAlm_Acked[38] := FALSE; END_IF;
    IF rTmpVal <= rAlm_L_Limit[38] THEN bAlm_L_Active[38] := TRUE; END_IF;
END_IF;
(* Deadband Hysteresis Recovery *)
IF bAlm_HH_Active[38] AND (rTmpVal < (rAlm_HH_Limit[38] - rAlm_Deadband[38])) AND bAlm_Acked[38] THEN bAlm_HH_Active[38] := FALSE; END_IF;
IF bAlm_H_Active[38] AND (rTmpVal < (rAlm_H_Limit[38] - rAlm_Deadband[38])) THEN bAlm_H_Active[38] := FALSE; END_IF;
IF bAlm_LL_Active[38] AND (rTmpVal > (rAlm_LL_Limit[38] + rAlm_Deadband[38])) AND bAlm_Acked[38] THEN bAlm_LL_Active[38] := FALSE; END_IF;
IF bAlm_L_Active[38] AND (rTmpVal > (rAlm_L_Limit[38] + rAlm_Deadband[38])) THEN bAlm_L_Active[38] := FALSE; END_IF;

(* ISA-18.2 Tag 39: Lane 1 Sync Err [mm/s] *)
rTmpVal := (rBeltSpeedFilt_mm_s - rLane1SpeedFilt_mm_s);
IF (rTmpVal >= rAlm_HH_Limit[39]) OR (rTmpVal >= rAlm_H_Limit[39]) OR (rTmpVal <= rAlm_LL_Limit[39]) OR (rTmpVal <= rAlm_L_Limit[39]) THEN
    rAlm_Timer_ms[39] := MIN(60000.0, rAlm_Timer_ms[39] + rCycleTime_ms);
ELSE
    rAlm_Timer_ms[39] := 0.0;
END_IF;
IF rAlm_Timer_ms[39] >= rAlm_OnDelay_ms[39] THEN
    IF rTmpVal >= rAlm_HH_Limit[39] THEN bAlm_HH_Active[39] := TRUE; bAlm_Acked[39] := FALSE; END_IF;
    IF rTmpVal >= rAlm_H_Limit[39] THEN bAlm_H_Active[39] := TRUE; END_IF;
    IF rTmpVal <= rAlm_LL_Limit[39] THEN bAlm_LL_Active[39] := TRUE; bAlm_Acked[39] := FALSE; END_IF;
    IF rTmpVal <= rAlm_L_Limit[39] THEN bAlm_L_Active[39] := TRUE; END_IF;
END_IF;
(* Deadband Hysteresis Recovery *)
IF bAlm_HH_Active[39] AND (rTmpVal < (rAlm_HH_Limit[39] - rAlm_Deadband[39])) AND bAlm_Acked[39] THEN bAlm_HH_Active[39] := FALSE; END_IF;
IF bAlm_H_Active[39] AND (rTmpVal < (rAlm_H_Limit[39] - rAlm_Deadband[39])) THEN bAlm_H_Active[39] := FALSE; END_IF;
IF bAlm_LL_Active[39] AND (rTmpVal > (rAlm_LL_Limit[39] + rAlm_Deadband[39])) AND bAlm_Acked[39] THEN bAlm_LL_Active[39] := FALSE; END_IF;
IF bAlm_L_Active[39] AND (rTmpVal > (rAlm_L_Limit[39] + rAlm_Deadband[39])) THEN bAlm_L_Active[39] := FALSE; END_IF;

(* ISA-18.2 Tag 40: Lane 2 Sync Err [mm/s] *)
rTmpVal := (rLane1SpeedFilt_mm_s - rLane2SpeedFilt_mm_s);
IF (rTmpVal >= rAlm_HH_Limit[40]) OR (rTmpVal >= rAlm_H_Limit[40]) OR (rTmpVal <= rAlm_LL_Limit[40]) OR (rTmpVal <= rAlm_L_Limit[40]) THEN
    rAlm_Timer_ms[40] := MIN(60000.0, rAlm_Timer_ms[40] + rCycleTime_ms);
ELSE
    rAlm_Timer_ms[40] := 0.0;
END_IF;
IF rAlm_Timer_ms[40] >= rAlm_OnDelay_ms[40] THEN
    IF rTmpVal >= rAlm_HH_Limit[40] THEN bAlm_HH_Active[40] := TRUE; bAlm_Acked[40] := FALSE; END_IF;
    IF rTmpVal >= rAlm_H_Limit[40] THEN bAlm_H_Active[40] := TRUE; END_IF;
    IF rTmpVal <= rAlm_LL_Limit[40] THEN bAlm_LL_Active[40] := TRUE; bAlm_Acked[40] := FALSE; END_IF;
    IF rTmpVal <= rAlm_L_Limit[40] THEN bAlm_L_Active[40] := TRUE; END_IF;
END_IF;
(* Deadband Hysteresis Recovery *)
IF bAlm_HH_Active[40] AND (rTmpVal < (rAlm_HH_Limit[40] - rAlm_Deadband[40])) AND bAlm_Acked[40] THEN bAlm_HH_Active[40] := FALSE; END_IF;
IF bAlm_H_Active[40] AND (rTmpVal < (rAlm_H_Limit[40] - rAlm_Deadband[40])) THEN bAlm_H_Active[40] := FALSE; END_IF;
IF bAlm_LL_Active[40] AND (rTmpVal > (rAlm_LL_Limit[40] + rAlm_Deadband[40])) AND bAlm_Acked[40] THEN bAlm_LL_Active[40] := FALSE; END_IF;
IF bAlm_L_Active[40] AND (rTmpVal > (rAlm_L_Limit[40] + rAlm_Deadband[40])) THEN bAlm_L_Active[40] := FALSE; END_IF;

(* ISA-18.2 Tag 41: Chiller Water Flow [L/min] *)
rTmpVal := rChillerFlow_L_min;
IF (rTmpVal >= rAlm_HH_Limit[41]) OR (rTmpVal >= rAlm_H_Limit[41]) OR (rTmpVal <= rAlm_LL_Limit[41]) OR (rTmpVal <= rAlm_L_Limit[41]) THEN
    rAlm_Timer_ms[41] := MIN(60000.0, rAlm_Timer_ms[41] + rCycleTime_ms);
ELSE
    rAlm_Timer_ms[41] := 0.0;
END_IF;
IF rAlm_Timer_ms[41] >= rAlm_OnDelay_ms[41] THEN
    IF rTmpVal >= rAlm_HH_Limit[41] THEN bAlm_HH_Active[41] := TRUE; bAlm_Acked[41] := FALSE; END_IF;
    IF rTmpVal >= rAlm_H_Limit[41] THEN bAlm_H_Active[41] := TRUE; END_IF;
    IF rTmpVal <= rAlm_LL_Limit[41] THEN bAlm_LL_Active[41] := TRUE; bAlm_Acked[41] := FALSE; END_IF;
    IF rTmpVal <= rAlm_L_Limit[41] THEN bAlm_L_Active[41] := TRUE; END_IF;
END_IF;
(* Deadband Hysteresis Recovery *)
IF bAlm_HH_Active[41] AND (rTmpVal < (rAlm_HH_Limit[41] - rAlm_Deadband[41])) AND bAlm_Acked[41] THEN bAlm_HH_Active[41] := FALSE; END_IF;
IF bAlm_H_Active[41] AND (rTmpVal < (rAlm_H_Limit[41] - rAlm_Deadband[41])) THEN bAlm_H_Active[41] := FALSE; END_IF;
IF bAlm_LL_Active[41] AND (rTmpVal > (rAlm_LL_Limit[41] + rAlm_Deadband[41])) AND bAlm_Acked[41] THEN bAlm_LL_Active[41] := FALSE; END_IF;
IF bAlm_L_Active[41] AND (rTmpVal > (rAlm_L_Limit[41] + rAlm_Deadband[41])) THEN bAlm_L_Active[41] := FALSE; END_IF;

(* ISA-18.2 Tag 42: Dewpoint Margin [deg C] *)
rTmpVal := (rChillerSupplyTemp_degC - rAmbientDewpoint_degC);
IF (rTmpVal >= rAlm_HH_Limit[42]) OR (rTmpVal >= rAlm_H_Limit[42]) OR (rTmpVal <= rAlm_LL_Limit[42]) OR (rTmpVal <= rAlm_L_Limit[42]) THEN
    rAlm_Timer_ms[42] := MIN(60000.0, rAlm_Timer_ms[42] + rCycleTime_ms);
ELSE
    rAlm_Timer_ms[42] := 0.0;
END_IF;
IF rAlm_Timer_ms[42] >= rAlm_OnDelay_ms[42] THEN
    IF rTmpVal >= rAlm_HH_Limit[42] THEN bAlm_HH_Active[42] := TRUE; bAlm_Acked[42] := FALSE; END_IF;
    IF rTmpVal >= rAlm_H_Limit[42] THEN bAlm_H_Active[42] := TRUE; END_IF;
    IF rTmpVal <= rAlm_LL_Limit[42] THEN bAlm_LL_Active[42] := TRUE; bAlm_Acked[42] := FALSE; END_IF;
    IF rTmpVal <= rAlm_L_Limit[42] THEN bAlm_L_Active[42] := TRUE; END_IF;
END_IF;
(* Deadband Hysteresis Recovery *)
IF bAlm_HH_Active[42] AND (rTmpVal < (rAlm_HH_Limit[42] - rAlm_Deadband[42])) AND bAlm_Acked[42] THEN bAlm_HH_Active[42] := FALSE; END_IF;
IF bAlm_H_Active[42] AND (rTmpVal < (rAlm_H_Limit[42] - rAlm_Deadband[42])) THEN bAlm_H_Active[42] := FALSE; END_IF;
IF bAlm_LL_Active[42] AND (rTmpVal > (rAlm_LL_Limit[42] + rAlm_Deadband[42])) AND bAlm_Acked[42] THEN bAlm_LL_Active[42] := FALSE; END_IF;
IF bAlm_L_Active[42] AND (rTmpVal > (rAlm_L_Limit[42] + rAlm_Deadband[42])) THEN bAlm_L_Active[42] := FALSE; END_IF;

(* ISA-18.2 Tag 43: Flux Condenser DeltaP [Pa] *)
rTmpVal := rFluxCondenserDeltaP_Pa;
IF (rTmpVal >= rAlm_HH_Limit[43]) OR (rTmpVal >= rAlm_H_Limit[43]) OR (rTmpVal <= rAlm_LL_Limit[43]) OR (rTmpVal <= rAlm_L_Limit[43]) THEN
    rAlm_Timer_ms[43] := MIN(60000.0, rAlm_Timer_ms[43] + rCycleTime_ms);
ELSE
    rAlm_Timer_ms[43] := 0.0;
END_IF;
IF rAlm_Timer_ms[43] >= rAlm_OnDelay_ms[43] THEN
    IF rTmpVal >= rAlm_HH_Limit[43] THEN bAlm_HH_Active[43] := TRUE; bAlm_Acked[43] := FALSE; END_IF;
    IF rTmpVal >= rAlm_H_Limit[43] THEN bAlm_H_Active[43] := TRUE; END_IF;
    IF rTmpVal <= rAlm_LL_Limit[43] THEN bAlm_LL_Active[43] := TRUE; bAlm_Acked[43] := FALSE; END_IF;
    IF rTmpVal <= rAlm_L_Limit[43] THEN bAlm_L_Active[43] := TRUE; END_IF;
END_IF;
(* Deadband Hysteresis Recovery *)
IF bAlm_HH_Active[43] AND (rTmpVal < (rAlm_HH_Limit[43] - rAlm_Deadband[43])) AND bAlm_Acked[43] THEN bAlm_HH_Active[43] := FALSE; END_IF;
IF bAlm_H_Active[43] AND (rTmpVal < (rAlm_H_Limit[43] - rAlm_Deadband[43])) THEN bAlm_H_Active[43] := FALSE; END_IF;
IF bAlm_LL_Active[43] AND (rTmpVal > (rAlm_LL_Limit[43] + rAlm_Deadband[43])) AND bAlm_Acked[43] THEN bAlm_LL_Active[43] := FALSE; END_IF;
IF bAlm_L_Active[43] AND (rTmpVal > (rAlm_L_Limit[43] + rAlm_Deadband[43])) THEN bAlm_L_Active[43] := FALSE; END_IF;

(* ISA-18.2 Tag 44: Flux Trap Temp [deg C] *)
rTmpVal := rFluxCondenserTemp_degC;
IF (rTmpVal >= rAlm_HH_Limit[44]) OR (rTmpVal >= rAlm_H_Limit[44]) OR (rTmpVal <= rAlm_LL_Limit[44]) OR (rTmpVal <= rAlm_L_Limit[44]) THEN
    rAlm_Timer_ms[44] := MIN(60000.0, rAlm_Timer_ms[44] + rCycleTime_ms);
ELSE
    rAlm_Timer_ms[44] := 0.0;
END_IF;
IF rAlm_Timer_ms[44] >= rAlm_OnDelay_ms[44] THEN
    IF rTmpVal >= rAlm_HH_Limit[44] THEN bAlm_HH_Active[44] := TRUE; bAlm_Acked[44] := FALSE; END_IF;
    IF rTmpVal >= rAlm_H_Limit[44] THEN bAlm_H_Active[44] := TRUE; END_IF;
    IF rTmpVal <= rAlm_LL_Limit[44] THEN bAlm_LL_Active[44] := TRUE; bAlm_Acked[44] := FALSE; END_IF;
    IF rTmpVal <= rAlm_L_Limit[44] THEN bAlm_L_Active[44] := TRUE; END_IF;
END_IF;
(* Deadband Hysteresis Recovery *)
IF bAlm_HH_Active[44] AND (rTmpVal < (rAlm_HH_Limit[44] - rAlm_Deadband[44])) AND bAlm_Acked[44] THEN bAlm_HH_Active[44] := FALSE; END_IF;
IF bAlm_H_Active[44] AND (rTmpVal < (rAlm_H_Limit[44] - rAlm_Deadband[44])) THEN bAlm_H_Active[44] := FALSE; END_IF;
IF bAlm_LL_Active[44] AND (rTmpVal > (rAlm_LL_Limit[44] + rAlm_Deadband[44])) AND bAlm_Acked[44] THEN bAlm_LL_Active[44] := FALSE; END_IF;
IF bAlm_L_Active[44] AND (rTmpVal > (rAlm_L_Limit[44] + rAlm_Deadband[44])) THEN bAlm_L_Active[44] := FALSE; END_IF;

(* ISA-18.2 Tag 45: Exhaust Draft Press [Pa] *)
rTmpVal := rExhaustHeaderPress_Pa;
IF (rTmpVal >= rAlm_HH_Limit[45]) OR (rTmpVal >= rAlm_H_Limit[45]) OR (rTmpVal <= rAlm_LL_Limit[45]) OR (rTmpVal <= rAlm_L_Limit[45]) THEN
    rAlm_Timer_ms[45] := MIN(60000.0, rAlm_Timer_ms[45] + rCycleTime_ms);
ELSE
    rAlm_Timer_ms[45] := 0.0;
END_IF;
IF rAlm_Timer_ms[45] >= rAlm_OnDelay_ms[45] THEN
    IF rTmpVal >= rAlm_HH_Limit[45] THEN bAlm_HH_Active[45] := TRUE; bAlm_Acked[45] := FALSE; END_IF;
    IF rTmpVal >= rAlm_H_Limit[45] THEN bAlm_H_Active[45] := TRUE; END_IF;
    IF rTmpVal <= rAlm_LL_Limit[45] THEN bAlm_LL_Active[45] := TRUE; bAlm_Acked[45] := FALSE; END_IF;
    IF rTmpVal <= rAlm_L_Limit[45] THEN bAlm_L_Active[45] := TRUE; END_IF;
END_IF;
(* Deadband Hysteresis Recovery *)
IF bAlm_HH_Active[45] AND (rTmpVal < (rAlm_HH_Limit[45] - rAlm_Deadband[45])) AND bAlm_Acked[45] THEN bAlm_HH_Active[45] := FALSE; END_IF;
IF bAlm_H_Active[45] AND (rTmpVal < (rAlm_H_Limit[45] - rAlm_Deadband[45])) THEN bAlm_H_Active[45] := FALSE; END_IF;
IF bAlm_LL_Active[45] AND (rTmpVal > (rAlm_LL_Limit[45] + rAlm_Deadband[45])) AND bAlm_Acked[45] THEN bAlm_LL_Active[45] := FALSE; END_IF;
IF bAlm_L_Active[45] AND (rTmpVal > (rAlm_L_Limit[45] + rAlm_Deadband[45])) THEN bAlm_L_Active[45] := FALSE; END_IF;

(* ISA-18.2 Tag 46: Board Peak Temp [deg C] *)
rTmpVal := rObs_BoardPeakTemp_degC;
IF (rTmpVal >= rAlm_HH_Limit[46]) OR (rTmpVal >= rAlm_H_Limit[46]) OR (rTmpVal <= rAlm_LL_Limit[46]) OR (rTmpVal <= rAlm_L_Limit[46]) THEN
    rAlm_Timer_ms[46] := MIN(60000.0, rAlm_Timer_ms[46] + rCycleTime_ms);
ELSE
    rAlm_Timer_ms[46] := 0.0;
END_IF;
IF rAlm_Timer_ms[46] >= rAlm_OnDelay_ms[46] THEN
    IF rTmpVal >= rAlm_HH_Limit[46] THEN bAlm_HH_Active[46] := TRUE; bAlm_Acked[46] := FALSE; END_IF;
    IF rTmpVal >= rAlm_H_Limit[46] THEN bAlm_H_Active[46] := TRUE; END_IF;
    IF rTmpVal <= rAlm_LL_Limit[46] THEN bAlm_LL_Active[46] := TRUE; bAlm_Acked[46] := FALSE; END_IF;
    IF rTmpVal <= rAlm_L_Limit[46] THEN bAlm_L_Active[46] := TRUE; END_IF;
END_IF;
(* Deadband Hysteresis Recovery *)
IF bAlm_HH_Active[46] AND (rTmpVal < (rAlm_HH_Limit[46] - rAlm_Deadband[46])) AND bAlm_Acked[46] THEN bAlm_HH_Active[46] := FALSE; END_IF;
IF bAlm_H_Active[46] AND (rTmpVal < (rAlm_H_Limit[46] - rAlm_Deadband[46])) THEN bAlm_H_Active[46] := FALSE; END_IF;
IF bAlm_LL_Active[46] AND (rTmpVal > (rAlm_LL_Limit[46] + rAlm_Deadband[46])) AND bAlm_Acked[46] THEN bAlm_LL_Active[46] := FALSE; END_IF;
IF bAlm_L_Active[46] AND (rTmpVal > (rAlm_L_Limit[46] + rAlm_Deadband[46])) THEN bAlm_L_Active[46] := FALSE; END_IF;

(* ISA-18.2 Tag 47: Board TAL [s] *)
rTmpVal := rObs_BoardTAL_s;
IF (rTmpVal >= rAlm_HH_Limit[47]) OR (rTmpVal >= rAlm_H_Limit[47]) OR (rTmpVal <= rAlm_LL_Limit[47]) OR (rTmpVal <= rAlm_L_Limit[47]) THEN
    rAlm_Timer_ms[47] := MIN(60000.0, rAlm_Timer_ms[47] + rCycleTime_ms);
ELSE
    rAlm_Timer_ms[47] := 0.0;
END_IF;
IF rAlm_Timer_ms[47] >= rAlm_OnDelay_ms[47] THEN
    IF rTmpVal >= rAlm_HH_Limit[47] THEN bAlm_HH_Active[47] := TRUE; bAlm_Acked[47] := FALSE; END_IF;
    IF rTmpVal >= rAlm_H_Limit[47] THEN bAlm_H_Active[47] := TRUE; END_IF;
    IF rTmpVal <= rAlm_LL_Limit[47] THEN bAlm_LL_Active[47] := TRUE; bAlm_Acked[47] := FALSE; END_IF;
    IF rTmpVal <= rAlm_L_Limit[47] THEN bAlm_L_Active[47] := TRUE; END_IF;
END_IF;
(* Deadband Hysteresis Recovery *)
IF bAlm_HH_Active[47] AND (rTmpVal < (rAlm_HH_Limit[47] - rAlm_Deadband[47])) AND bAlm_Acked[47] THEN bAlm_HH_Active[47] := FALSE; END_IF;
IF bAlm_H_Active[47] AND (rTmpVal < (rAlm_H_Limit[47] - rAlm_Deadband[47])) THEN bAlm_H_Active[47] := FALSE; END_IF;
IF bAlm_LL_Active[47] AND (rTmpVal > (rAlm_LL_Limit[47] + rAlm_Deadband[47])) AND bAlm_Acked[47] THEN bAlm_LL_Active[47] := FALSE; END_IF;
IF bAlm_L_Active[47] AND (rTmpVal > (rAlm_L_Limit[47] + rAlm_Deadband[47])) THEN bAlm_L_Active[47] := FALSE; END_IF;

(* ISA-18.2 Tag 48: Safety Chain Fault [-] *)
rTmpVal := SEL(bSafe_ChainHealthy, 2.0, 0.0);
IF (rTmpVal >= rAlm_HH_Limit[48]) OR (rTmpVal >= rAlm_H_Limit[48]) OR (rTmpVal <= rAlm_LL_Limit[48]) OR (rTmpVal <= rAlm_L_Limit[48]) THEN
    rAlm_Timer_ms[48] := MIN(60000.0, rAlm_Timer_ms[48] + rCycleTime_ms);
ELSE
    rAlm_Timer_ms[48] := 0.0;
END_IF;
IF rAlm_Timer_ms[48] >= rAlm_OnDelay_ms[48] THEN
    IF rTmpVal >= rAlm_HH_Limit[48] THEN bAlm_HH_Active[48] := TRUE; bAlm_Acked[48] := FALSE; END_IF;
    IF rTmpVal >= rAlm_H_Limit[48] THEN bAlm_H_Active[48] := TRUE; END_IF;
    IF rTmpVal <= rAlm_LL_Limit[48] THEN bAlm_LL_Active[48] := TRUE; bAlm_Acked[48] := FALSE; END_IF;
    IF rTmpVal <= rAlm_L_Limit[48] THEN bAlm_L_Active[48] := TRUE; END_IF;
END_IF;
(* Deadband Hysteresis Recovery *)
IF bAlm_HH_Active[48] AND (rTmpVal < (rAlm_HH_Limit[48] - rAlm_Deadband[48])) AND bAlm_Acked[48] THEN bAlm_HH_Active[48] := FALSE; END_IF;
IF bAlm_H_Active[48] AND (rTmpVal < (rAlm_H_Limit[48] - rAlm_Deadband[48])) THEN bAlm_H_Active[48] := FALSE; END_IF;
IF bAlm_LL_Active[48] AND (rTmpVal > (rAlm_LL_Limit[48] + rAlm_Deadband[48])) AND bAlm_Acked[48] THEN bAlm_LL_Active[48] := FALSE; END_IF;
IF bAlm_L_Active[48] AND (rTmpVal > (rAlm_L_Limit[48] + rAlm_Deadband[48])) THEN bAlm_L_Active[48] := FALSE; END_IF;

(* Aggregate Active ISA-18.2 Alarm Count & Highest Priority Escalation *)
iActiveAlarmCount     := 0;
iHighestAlarmPriority := 0;
FOR idx_i := 1 TO 48 DO
    IF bAlm_HH_Active[idx_i] OR bAlm_H_Active[idx_i] OR bAlm_L_Active[idx_i] OR bAlm_LL_Active[idx_i] THEN
        iActiveAlarmCount := iActiveAlarmCount + 1;
        IF (iHighestAlarmPriority = 0) OR (iAlm_Priority[idx_i] < iHighestAlarmPriority) THEN
            iHighestAlarmPriority := iAlm_Priority[idx_i];
        END_IF;
        (* Priority Escalation if HH/LL unacknowledged during production *)
        IF (bAlm_HH_Active[idx_i] OR bAlm_LL_Active[idx_i]) AND (NOT bAlm_Acked[idx_i]) AND (iHighestAlarmPriority > 1) THEN
            iHighestAlarmPriority := 1;
        END_IF;
    END_IF;
END_FOR;

(* ============================================================================ *)
(* PHASE 6: SAFETY INSTRUMENTED SYSTEM (SIS/SIF) ISO 13849-1 CAT 4 PL e        *)
(* ============================================================================ *)
(* --- 1. E-Stop Dual-Channel Discrepancy & Cross-Fault Supervision (<=500ms) --- *)
IF bEStop_ChA_OK XOR bEStop_ChB_OK THEN
    rSafe_EStopDisc_ms := rSafe_EStopDisc_ms + rCycleTime_ms;
ELSE
    rSafe_EStopDisc_ms := 0.0;
END_IF;
IF (NOT bEStop_ChA_OK) OR (NOT bEStop_ChB_OK) OR (rSafe_EStopDisc_ms > 500.0) THEN
    bSafe_EStopTrip := TRUE;
END_IF;

(* --- 2. Clamshell Oven Hood Interlock Dual-Channel Supervision (<=500ms) --- *)
IF bHoodInterlock_ChA_OK XOR bHoodInterlock_ChB_OK THEN
    rSafe_HoodDisc_ms := rSafe_HoodDisc_ms + rCycleTime_ms;
ELSE
    rSafe_HoodDisc_ms := 0.0;
END_IF;
IF (NOT bHoodInterlock_ChA_OK) OR (NOT bHoodInterlock_ChB_OK) OR (rSafe_HoodDisc_ms > 500.0) THEN
    bSafe_HoodTrip := TRUE;
END_IF;

(* --- 3. N2 & Flux Exhaust Extraction Safe Flow Supervision (<=500ms) --- *)
IF bExhaustSafeFlow_ChA_OK XOR bExhaustSafeFlow_ChB_OK THEN
    rSafe_ExhaustDisc_ms := rSafe_ExhaustDisc_ms + rCycleTime_ms;
ELSE
    rSafe_ExhaustDisc_ms := 0.0;
END_IF;
IF (NOT bExhaustSafeFlow_ChA_OK) OR (NOT bExhaustSafeFlow_ChB_OK) OR (rSafe_ExhaustDisc_ms > 500.0) THEN
    bSafe_ExhaustTrip := TRUE;
END_IF;

(* --- 4. Hardware Independent Over-Temperature Thermal Fuse Supervision --- *)
IF bHW_OverTemp_ChA_OK XOR bHW_OverTemp_ChB_OK THEN
    rSafe_OverTempDisc_ms := rSafe_OverTempDisc_ms + rCycleTime_ms;
ELSE
    rSafe_OverTempDisc_ms := 0.0;
END_IF;
IF (NOT bHW_OverTemp_ChA_OK) OR (NOT bHW_OverTemp_ChB_OK) OR (rSafe_OverTempDisc_ms > 500.0) THEN
    bSafe_OverTempTrip := TRUE;
END_IF;

(* --- 5. Main Contactor K1/K2 External Device Monitoring (EDM) Weld Check --- *)
(* Mirror NC contact bContactor_EDM_Fdbk must be TRUE when heater permit is FALSE *)
IF (NOT bSafetyHeaterEnableOut) AND (NOT bContactor_EDM_Fdbk) THEN
    rSafe_EDM_Fault_ms := rSafe_EDM_Fault_ms + rCycleTime_ms;
ELSE
    rSafe_EDM_Fault_ms := 0.0;
END_IF;
IF rSafe_EDM_Fault_ms > 350.0 THEN
    bSafe_EDM_Trip := TRUE;
END_IF;

(* --- 6. Qualified Manual Safety Reset Sequence & Safe-State Outputs --- *)
IF bSafetyResetPulse THEN
    rSafetyResetHold_ms := rSafetyResetHold_ms + rCycleTime_ms;
ELSE
    rSafetyResetHold_ms := 0.0;
END_IF;
IF (rSafetyResetHold_ms >= 200.0) AND bEStop_ChA_OK AND bEStop_ChB_OK AND bHoodInterlock_ChA_OK AND bHoodInterlock_ChB_OK AND bExhaustSafeFlow_ChA_OK AND bExhaustSafeFlow_ChB_OK AND bHW_OverTemp_ChA_OK AND bHW_OverTemp_ChB_OK THEN
    bSafe_EStopTrip    := FALSE;
    bSafe_HoodTrip     := FALSE;
    bSafe_ExhaustTrip  := FALSE;
    bSafe_OverTempTrip := FALSE;
    IF bContactor_EDM_Fdbk THEN bSafe_EDM_Trip := FALSE; END_IF;
END_IF;

bSafe_ChainHealthy := (NOT bSafe_EStopTrip) AND (NOT bSafe_HoodTrip) AND (NOT bSafe_ExhaustTrip) AND (NOT bSafe_OverTempTrip) AND (NOT bSafe_EDM_Trip);
bSafetyHeaterEnableOut := bSafe_ChainHealthy AND ((ePackMLState = 3) OR (ePackMLState = 4) OR (ePackMLState = 5) OR (ePackMLState = 6) OR (ePackMLState = 10) OR (ePackMLState = 11) OR (ePackMLState = 12) OR (ePackMLState = 13) OR (ePackMLState = 14) OR (ePackMLState = 16));
bSafetyConveyorSTO_OK  := bSafe_ChainHealthy AND ((ePackMLState = 6) OR (ePackMLState = 16));
bSafetyN2MainValveOpen := bSafe_ChainHealthy AND bInertModeEnable AND (NOT bSafe_ExhaustTrip) AND (ePackMLState <> 2) AND (ePackMLState <> 8) AND (ePackMLState <> 9);

(* ============================================================================ *)
(* PHASE 7: ROLLING 50-BOARD STATISTICAL PROCESS CONTROL (SPC) Cpk ENGINE       *)
(* ============================================================================ *)
IF iSPC_SampleCount >= 2 THEN
    (* 1. Compute rolling means across iSPC_SampleCount (up to 50 boards) *)
    rTmpSum := 0.0; rTmpVal := 0.0;
    rSPC_O2_Mean_ppm := 0.0; rSPC_Slope_Mean_degC_s := 0.0;
    FOR idx_i := 0 TO iSPC_SampleCount - 1 DO
        rTmpSum := rTmpSum + rSPC_Buf_PeakTemp[idx_i];
        rTmpVal := rTmpVal + rSPC_Buf_TAL[idx_i];
        rSPC_O2_Mean_ppm       := rSPC_O2_Mean_ppm + rSPC_Buf_O2[idx_i];
        rSPC_Slope_Mean_degC_s := rSPC_Slope_Mean_degC_s + rSPC_Buf_Slope[idx_i];
    END_FOR;
    rSPC_PeakTemp_Mean_degC := rTmpSum / INT_TO_LREAL(iSPC_SampleCount);
    rSPC_TAL_Mean_s         := rTmpVal / INT_TO_LREAL(iSPC_SampleCount);
    rSPC_O2_Mean_ppm        := rSPC_O2_Mean_ppm / INT_TO_LREAL(iSPC_SampleCount);
    rSPC_Slope_Mean_degC_s  := rSPC_Slope_Mean_degC_s / INT_TO_LREAL(iSPC_SampleCount);

    (* 2. Compute Peak Temp Variance & Cpk (SAC305 Spec: LSL=232 deg C, USL=252 deg C) *)
    rTmpSum := 0.0;
    FOR idx_i := 0 TO iSPC_SampleCount - 1 DO
        rTmpSum := rTmpSum + ((rSPC_Buf_PeakTemp[idx_i] - rSPC_PeakTemp_Mean_degC) * (rSPC_Buf_PeakTemp[idx_i] - rSPC_PeakTemp_Mean_degC));
    END_FOR;
    rTmpVal := SQRT(rTmpSum / INT_TO_LREAL(iSPC_SampleCount - 1));
    IF rTmpVal > 0.05 THEN
        rSPC_PeakTemp_Cpk := MIN((252.0 - rSPC_PeakTemp_Mean_degC) / (3.0 * rTmpVal), (rSPC_PeakTemp_Mean_degC - 232.0) / (3.0 * rTmpVal));
    ELSE
        rSPC_PeakTemp_Cpk := 2.0;
    END_IF;

    (* 3. Compute Time Above Liquidus Cpk (Spec: LSL=45.0 s, USL=75.0 s) *)
    rTmpSum := 0.0;
    FOR idx_i := 0 TO iSPC_SampleCount - 1 DO
        rTmpSum := rTmpSum + ((rSPC_Buf_TAL[idx_i] - rSPC_TAL_Mean_s) * (rSPC_Buf_TAL[idx_i] - rSPC_TAL_Mean_s));
    END_FOR;
    rTmpVal := SQRT(rTmpSum / INT_TO_LREAL(iSPC_SampleCount - 1));
    IF rTmpVal > 0.1 THEN
        rSPC_TAL_Cpk := MIN((75.0 - rSPC_TAL_Mean_s) / (3.0 * rTmpVal), (rSPC_TAL_Mean_s - 45.0) / (3.0 * rTmpVal));
    ELSE
        rSPC_TAL_Cpk := 2.0;
    END_IF;

    (* 4. Compute One-Sided Upper Cpk for Peak O2 < 50.0 ppm *)
    rTmpSum := 0.0;
    FOR idx_i := 0 TO iSPC_SampleCount - 1 DO
        rTmpSum := rTmpSum + ((rSPC_Buf_O2[idx_i] - rSPC_O2_Mean_ppm) * (rSPC_Buf_O2[idx_i] - rSPC_O2_Mean_ppm));
    END_FOR;
    rTmpVal := SQRT(rTmpSum / INT_TO_LREAL(iSPC_SampleCount - 1));
    IF rTmpVal > 0.25 THEN
        rSPC_O2_Cpk := (50.0 - rSPC_O2_Mean_ppm) / (3.0 * rTmpVal);
    ELSE
        rSPC_O2_Cpk := 2.0;
    END_IF;
END_IF;

(* ============================================================================ *)
(* PHASE 8: POWER/GAS ACCOUNTING & 32-BIT BIT-PACKED TELEMETRY REGISTERS        *)
(* ============================================================================ *)
(* Compute active 3-phase 400V heater power [kW] across all 32 SCR channels *)
rTotalPower_kW := 0.0;
rTotalPower_kW := rTotalPower_kW + 0.400 * 1.73205 * (rZone01_TopCurrent_A + rZone01_BotCurrent_A) * 0.98;
rTotalPower_kW := rTotalPower_kW + 0.400 * 1.73205 * (rZone02_TopCurrent_A + rZone02_BotCurrent_A) * 0.98;
rTotalPower_kW := rTotalPower_kW + 0.400 * 1.73205 * (rZone03_TopCurrent_A + rZone03_BotCurrent_A) * 0.98;
rTotalPower_kW := rTotalPower_kW + 0.400 * 1.73205 * (rZone04_TopCurrent_A + rZone04_BotCurrent_A) * 0.98;
rTotalPower_kW := rTotalPower_kW + 0.400 * 1.73205 * (rZone05_TopCurrent_A + rZone05_BotCurrent_A) * 0.98;
rTotalPower_kW := rTotalPower_kW + 0.400 * 1.73205 * (rZone06_TopCurrent_A + rZone06_BotCurrent_A) * 0.98;
rTotalPower_kW := rTotalPower_kW + 0.400 * 1.73205 * (rZone07_TopCurrent_A + rZone07_BotCurrent_A) * 0.98;
rTotalPower_kW := rTotalPower_kW + 0.400 * 1.73205 * (rZone08_TopCurrent_A + rZone08_BotCurrent_A) * 0.98;
rTotalPower_kW := rTotalPower_kW + 0.400 * 1.73205 * (rZone09_TopCurrent_A + rZone09_BotCurrent_A) * 0.98;
rTotalPower_kW := rTotalPower_kW + 0.400 * 1.73205 * (rZone10_TopCurrent_A + rZone10_BotCurrent_A) * 0.98;
rTotalPower_kW := rTotalPower_kW + 0.400 * 1.73205 * (rZone11_TopCurrent_A + rZone11_BotCurrent_A) * 0.98;
rTotalPower_kW := rTotalPower_kW + 0.400 * 1.73205 * (rZone12_TopCurrent_A + rZone12_BotCurrent_A) * 0.98;
rTotalPower_kW := rTotalPower_kW + 0.400 * 1.73205 * (rZone13_TopCurrent_A + rZone13_BotCurrent_A) * 0.98;
rTotalPower_kW := rTotalPower_kW + 0.400 * 1.73205 * (rZone14_TopCurrent_A + rZone14_BotCurrent_A) * 0.98;
rTotalPower_kW := rTotalPower_kW + 0.400 * 1.73205 * (rZone15_TopCurrent_A + rZone15_BotCurrent_A) * 0.98;
rTotalPower_kW := rTotalPower_kW + 0.400 * 1.73205 * (rZone16_TopCurrent_A + rZone16_BotCurrent_A) * 0.98;
rEnergyConsumed_kWh := rEnergyConsumed_kWh + (rTotalPower_kW * (rTs_s / 3600.0));
rN2_Consumed_Nm3    := rN2_Consumed_Nm3 + (rN2_TotalFlow_m3_h * (rTs_s / 3600.0));

(* Pack 32-bit Telemetry Register dwStatusWord0 (PackML, Readiness, SMEMA & Modes) *)
dwStatusWord0 := INT_TO_DWORD(ePackMLState);
IF bReadyForProduction       THEN dwStatusWord0 := dwStatusWord0 OR 16#00000100; END_IF;
IF bThermalStable            THEN dwStatusWord0 := dwStatusWord0 OR 16#00000200; END_IF;
IF bO2InertStable            THEN dwStatusWord0 := dwStatusWord0 OR 16#00000400; END_IF;
IF bInertModeEnable          THEN dwStatusWord0 := dwStatusWord0 OR 16#00000800; END_IF;
IF bSMEMA_ReadyToReceiveOut  THEN dwStatusWord0 := dwStatusWord0 OR 16#00001000; END_IF;
IF bSMEMA_BoardAvailableOut  THEN dwStatusWord0 := dwStatusWord0 OR 16#00002000; END_IF;
IF bBoardTrackingActive      THEN dwStatusWord0 := dwStatusWord0 OR 16#00004000; END_IF;
IF bLane2Enable              THEN dwStatusWord0 := dwStatusWord0 OR 16#00008000; END_IF;

(* Pack 32-bit Telemetry Register dwStatusWord1 (TMR Degradation, Trips & Sync) *)
dwStatusWord1 := 16#00000000;
IF bTMR_O2_Pre_Degraded      THEN dwStatusWord1 := dwStatusWord1 OR 16#00000001; END_IF;
IF bTMR_O2_Peak_Degraded     THEN dwStatusWord1 := dwStatusWord1 OR 16#00000002; END_IF;
IF bTMR_PeakTemp_Degraded    THEN dwStatusWord1 := dwStatusWord1 OR 16#00000004; END_IF;
IF bTMR_N2_Press_Degraded    THEN dwStatusWord1 := dwStatusWord1 OR 16#00000008; END_IF;
IF bTMR_O2_Pre_Tripped       THEN dwStatusWord1 := dwStatusWord1 OR 16#00000010; END_IF;
IF bTMR_O2_Peak_Tripped      THEN dwStatusWord1 := dwStatusWord1 OR 16#00000020; END_IF;
IF bTMR_PeakTemp_Tripped     THEN dwStatusWord1 := dwStatusWord1 OR 16#00000040; END_IF;
IF bTMR_N2_Press_Tripped     THEN dwStatusWord1 := dwStatusWord1 OR 16#00000080; END_IF;
IF ABS(rBeltSpeedFilt_mm_s - rLane1SpeedFilt_mm_s) <= 0.1 THEN dwStatusWord1 := dwStatusWord1 OR 16#00000100; END_IF;
IF ABS(rLane1SpeedFilt_mm_s - rLane2SpeedFilt_mm_s) <= 0.1 THEN dwStatusWord1 := dwStatusWord1 OR 16#00000200; END_IF;

(* Pack 32-bit Alarm Word dwAlarmWord0 (Bits 0..15 = Top Zones 1..16, 16..31 = Bot Zones 1..16) *)
dwAlarmWord0 := 16#00000000;
IF bAlm_HH_Active[1] OR bAlm_H_Active[1] OR bAlm_L_Active[1] OR bAlm_LL_Active[1] THEN dwAlarmWord0 := dwAlarmWord0 OR SHL(DWORD#1, 0); END_IF;
IF bAlm_HH_Active[17] OR bAlm_H_Active[17] OR bAlm_L_Active[17] OR bAlm_LL_Active[17] THEN dwAlarmWord0 := dwAlarmWord0 OR SHL(DWORD#1, 16); END_IF;
IF bAlm_HH_Active[2] OR bAlm_H_Active[2] OR bAlm_L_Active[2] OR bAlm_LL_Active[2] THEN dwAlarmWord0 := dwAlarmWord0 OR SHL(DWORD#1, 1); END_IF;
IF bAlm_HH_Active[18] OR bAlm_H_Active[18] OR bAlm_L_Active[18] OR bAlm_LL_Active[18] THEN dwAlarmWord0 := dwAlarmWord0 OR SHL(DWORD#1, 17); END_IF;
IF bAlm_HH_Active[3] OR bAlm_H_Active[3] OR bAlm_L_Active[3] OR bAlm_LL_Active[3] THEN dwAlarmWord0 := dwAlarmWord0 OR SHL(DWORD#1, 2); END_IF;
IF bAlm_HH_Active[19] OR bAlm_H_Active[19] OR bAlm_L_Active[19] OR bAlm_LL_Active[19] THEN dwAlarmWord0 := dwAlarmWord0 OR SHL(DWORD#1, 18); END_IF;
IF bAlm_HH_Active[4] OR bAlm_H_Active[4] OR bAlm_L_Active[4] OR bAlm_LL_Active[4] THEN dwAlarmWord0 := dwAlarmWord0 OR SHL(DWORD#1, 3); END_IF;
IF bAlm_HH_Active[20] OR bAlm_H_Active[20] OR bAlm_L_Active[20] OR bAlm_LL_Active[20] THEN dwAlarmWord0 := dwAlarmWord0 OR SHL(DWORD#1, 19); END_IF;
IF bAlm_HH_Active[5] OR bAlm_H_Active[5] OR bAlm_L_Active[5] OR bAlm_LL_Active[5] THEN dwAlarmWord0 := dwAlarmWord0 OR SHL(DWORD#1, 4); END_IF;
IF bAlm_HH_Active[21] OR bAlm_H_Active[21] OR bAlm_L_Active[21] OR bAlm_LL_Active[21] THEN dwAlarmWord0 := dwAlarmWord0 OR SHL(DWORD#1, 20); END_IF;
IF bAlm_HH_Active[6] OR bAlm_H_Active[6] OR bAlm_L_Active[6] OR bAlm_LL_Active[6] THEN dwAlarmWord0 := dwAlarmWord0 OR SHL(DWORD#1, 5); END_IF;
IF bAlm_HH_Active[22] OR bAlm_H_Active[22] OR bAlm_L_Active[22] OR bAlm_LL_Active[22] THEN dwAlarmWord0 := dwAlarmWord0 OR SHL(DWORD#1, 21); END_IF;
IF bAlm_HH_Active[7] OR bAlm_H_Active[7] OR bAlm_L_Active[7] OR bAlm_LL_Active[7] THEN dwAlarmWord0 := dwAlarmWord0 OR SHL(DWORD#1, 6); END_IF;
IF bAlm_HH_Active[23] OR bAlm_H_Active[23] OR bAlm_L_Active[23] OR bAlm_LL_Active[23] THEN dwAlarmWord0 := dwAlarmWord0 OR SHL(DWORD#1, 22); END_IF;
IF bAlm_HH_Active[8] OR bAlm_H_Active[8] OR bAlm_L_Active[8] OR bAlm_LL_Active[8] THEN dwAlarmWord0 := dwAlarmWord0 OR SHL(DWORD#1, 7); END_IF;
IF bAlm_HH_Active[24] OR bAlm_H_Active[24] OR bAlm_L_Active[24] OR bAlm_LL_Active[24] THEN dwAlarmWord0 := dwAlarmWord0 OR SHL(DWORD#1, 23); END_IF;
IF bAlm_HH_Active[9] OR bAlm_H_Active[9] OR bAlm_L_Active[9] OR bAlm_LL_Active[9] THEN dwAlarmWord0 := dwAlarmWord0 OR SHL(DWORD#1, 8); END_IF;
IF bAlm_HH_Active[25] OR bAlm_H_Active[25] OR bAlm_L_Active[25] OR bAlm_LL_Active[25] THEN dwAlarmWord0 := dwAlarmWord0 OR SHL(DWORD#1, 24); END_IF;
IF bAlm_HH_Active[10] OR bAlm_H_Active[10] OR bAlm_L_Active[10] OR bAlm_LL_Active[10] THEN dwAlarmWord0 := dwAlarmWord0 OR SHL(DWORD#1, 9); END_IF;
IF bAlm_HH_Active[26] OR bAlm_H_Active[26] OR bAlm_L_Active[26] OR bAlm_LL_Active[26] THEN dwAlarmWord0 := dwAlarmWord0 OR SHL(DWORD#1, 25); END_IF;
IF bAlm_HH_Active[11] OR bAlm_H_Active[11] OR bAlm_L_Active[11] OR bAlm_LL_Active[11] THEN dwAlarmWord0 := dwAlarmWord0 OR SHL(DWORD#1, 10); END_IF;
IF bAlm_HH_Active[27] OR bAlm_H_Active[27] OR bAlm_L_Active[27] OR bAlm_LL_Active[27] THEN dwAlarmWord0 := dwAlarmWord0 OR SHL(DWORD#1, 26); END_IF;
IF bAlm_HH_Active[12] OR bAlm_H_Active[12] OR bAlm_L_Active[12] OR bAlm_LL_Active[12] THEN dwAlarmWord0 := dwAlarmWord0 OR SHL(DWORD#1, 11); END_IF;
IF bAlm_HH_Active[28] OR bAlm_H_Active[28] OR bAlm_L_Active[28] OR bAlm_LL_Active[28] THEN dwAlarmWord0 := dwAlarmWord0 OR SHL(DWORD#1, 27); END_IF;
IF bAlm_HH_Active[13] OR bAlm_H_Active[13] OR bAlm_L_Active[13] OR bAlm_LL_Active[13] THEN dwAlarmWord0 := dwAlarmWord0 OR SHL(DWORD#1, 12); END_IF;
IF bAlm_HH_Active[29] OR bAlm_H_Active[29] OR bAlm_L_Active[29] OR bAlm_LL_Active[29] THEN dwAlarmWord0 := dwAlarmWord0 OR SHL(DWORD#1, 28); END_IF;
IF bAlm_HH_Active[14] OR bAlm_H_Active[14] OR bAlm_L_Active[14] OR bAlm_LL_Active[14] THEN dwAlarmWord0 := dwAlarmWord0 OR SHL(DWORD#1, 13); END_IF;
IF bAlm_HH_Active[30] OR bAlm_H_Active[30] OR bAlm_L_Active[30] OR bAlm_LL_Active[30] THEN dwAlarmWord0 := dwAlarmWord0 OR SHL(DWORD#1, 29); END_IF;
IF bAlm_HH_Active[15] OR bAlm_H_Active[15] OR bAlm_L_Active[15] OR bAlm_LL_Active[15] THEN dwAlarmWord0 := dwAlarmWord0 OR SHL(DWORD#1, 14); END_IF;
IF bAlm_HH_Active[31] OR bAlm_H_Active[31] OR bAlm_L_Active[31] OR bAlm_LL_Active[31] THEN dwAlarmWord0 := dwAlarmWord0 OR SHL(DWORD#1, 30); END_IF;
IF bAlm_HH_Active[16] OR bAlm_H_Active[16] OR bAlm_L_Active[16] OR bAlm_LL_Active[16] THEN dwAlarmWord0 := dwAlarmWord0 OR SHL(DWORD#1, 15); END_IF;
IF bAlm_HH_Active[32] OR bAlm_H_Active[32] OR bAlm_L_Active[32] OR bAlm_LL_Active[32] THEN dwAlarmWord0 := dwAlarmWord0 OR SHL(DWORD#1, 31); END_IF;

(* Pack 32-bit Alarm Word dwAlarmWord1 (Process Tags 33..48) *)
dwAlarmWord1 := 16#00000000;
IF bAlm_HH_Active[33] OR bAlm_H_Active[33] OR bAlm_L_Active[33] OR bAlm_LL_Active[33] THEN dwAlarmWord1 := dwAlarmWord1 OR SHL(DWORD#1, 0); END_IF;
IF bAlm_HH_Active[34] OR bAlm_H_Active[34] OR bAlm_L_Active[34] OR bAlm_LL_Active[34] THEN dwAlarmWord1 := dwAlarmWord1 OR SHL(DWORD#1, 1); END_IF;
IF bAlm_HH_Active[35] OR bAlm_H_Active[35] OR bAlm_L_Active[35] OR bAlm_LL_Active[35] THEN dwAlarmWord1 := dwAlarmWord1 OR SHL(DWORD#1, 2); END_IF;
IF bAlm_HH_Active[36] OR bAlm_H_Active[36] OR bAlm_L_Active[36] OR bAlm_LL_Active[36] THEN dwAlarmWord1 := dwAlarmWord1 OR SHL(DWORD#1, 3); END_IF;
IF bAlm_HH_Active[37] OR bAlm_H_Active[37] OR bAlm_L_Active[37] OR bAlm_LL_Active[37] THEN dwAlarmWord1 := dwAlarmWord1 OR SHL(DWORD#1, 4); END_IF;
IF bAlm_HH_Active[38] OR bAlm_H_Active[38] OR bAlm_L_Active[38] OR bAlm_LL_Active[38] THEN dwAlarmWord1 := dwAlarmWord1 OR SHL(DWORD#1, 5); END_IF;
IF bAlm_HH_Active[39] OR bAlm_H_Active[39] OR bAlm_L_Active[39] OR bAlm_LL_Active[39] THEN dwAlarmWord1 := dwAlarmWord1 OR SHL(DWORD#1, 6); END_IF;
IF bAlm_HH_Active[40] OR bAlm_H_Active[40] OR bAlm_L_Active[40] OR bAlm_LL_Active[40] THEN dwAlarmWord1 := dwAlarmWord1 OR SHL(DWORD#1, 7); END_IF;
IF bAlm_HH_Active[41] OR bAlm_H_Active[41] OR bAlm_L_Active[41] OR bAlm_LL_Active[41] THEN dwAlarmWord1 := dwAlarmWord1 OR SHL(DWORD#1, 8); END_IF;
IF bAlm_HH_Active[42] OR bAlm_H_Active[42] OR bAlm_L_Active[42] OR bAlm_LL_Active[42] THEN dwAlarmWord1 := dwAlarmWord1 OR SHL(DWORD#1, 9); END_IF;
IF bAlm_HH_Active[43] OR bAlm_H_Active[43] OR bAlm_L_Active[43] OR bAlm_LL_Active[43] THEN dwAlarmWord1 := dwAlarmWord1 OR SHL(DWORD#1, 10); END_IF;
IF bAlm_HH_Active[44] OR bAlm_H_Active[44] OR bAlm_L_Active[44] OR bAlm_LL_Active[44] THEN dwAlarmWord1 := dwAlarmWord1 OR SHL(DWORD#1, 11); END_IF;
IF bAlm_HH_Active[45] OR bAlm_H_Active[45] OR bAlm_L_Active[45] OR bAlm_LL_Active[45] THEN dwAlarmWord1 := dwAlarmWord1 OR SHL(DWORD#1, 12); END_IF;
IF bAlm_HH_Active[46] OR bAlm_H_Active[46] OR bAlm_L_Active[46] OR bAlm_LL_Active[46] THEN dwAlarmWord1 := dwAlarmWord1 OR SHL(DWORD#1, 13); END_IF;
IF bAlm_HH_Active[47] OR bAlm_H_Active[47] OR bAlm_L_Active[47] OR bAlm_LL_Active[47] THEN dwAlarmWord1 := dwAlarmWord1 OR SHL(DWORD#1, 14); END_IF;
IF bAlm_HH_Active[48] OR bAlm_H_Active[48] OR bAlm_L_Active[48] OR bAlm_LL_Active[48] THEN dwAlarmWord1 := dwAlarmWord1 OR SHL(DWORD#1, 15); END_IF;

(* Pack 32-bit Cat 4 PL e Safety Word dwSafetyWord & Sensor Diagnostic Word dwDiagWord *)
dwSafetyWord := 16#00000000;
IF bSafe_ChainHealthy     THEN dwSafetyWord := dwSafetyWord OR 16#00000001; END_IF;
IF bSafetyHeaterEnableOut THEN dwSafetyWord := dwSafetyWord OR 16#00000002; END_IF;
IF bSafetyConveyorSTO_OK  THEN dwSafetyWord := dwSafetyWord OR 16#00000004; END_IF;
IF bSafetyN2MainValveOpen THEN dwSafetyWord := dwSafetyWord OR 16#00000008; END_IF;
IF bSafe_EStopTrip        THEN dwSafetyWord := dwSafetyWord OR 16#00000010; END_IF;
IF bSafe_HoodTrip         THEN dwSafetyWord := dwSafetyWord OR 16#00000020; END_IF;
IF bSafe_ExhaustTrip      THEN dwSafetyWord := dwSafetyWord OR 16#00000040; END_IF;
IF bSafe_OverTempTrip     THEN dwSafetyWord := dwSafetyWord OR 16#00000080; END_IF;
IF bSafe_EDM_Trip         THEN dwSafetyWord := dwSafetyWord OR 16#00000100; END_IF;

dwDiagWord := 16#00000000;
IF bZone01_Top_SensorFlt OR bZone01_Bot_SensorFlt THEN dwDiagWord := dwDiagWord OR SHL(DWORD#1, 0); END_IF;
IF bZone01_Top_SCR_Flt    OR bZone01_Bot_SCR_Flt    THEN dwDiagWord := dwDiagWord OR SHL(DWORD#1, 16); END_IF;
IF bZone02_Top_SensorFlt OR bZone02_Bot_SensorFlt THEN dwDiagWord := dwDiagWord OR SHL(DWORD#1, 1); END_IF;
IF bZone02_Top_SCR_Flt    OR bZone02_Bot_SCR_Flt    THEN dwDiagWord := dwDiagWord OR SHL(DWORD#1, 17); END_IF;
IF bZone03_Top_SensorFlt OR bZone03_Bot_SensorFlt THEN dwDiagWord := dwDiagWord OR SHL(DWORD#1, 2); END_IF;
IF bZone03_Top_SCR_Flt    OR bZone03_Bot_SCR_Flt    THEN dwDiagWord := dwDiagWord OR SHL(DWORD#1, 18); END_IF;
IF bZone04_Top_SensorFlt OR bZone04_Bot_SensorFlt THEN dwDiagWord := dwDiagWord OR SHL(DWORD#1, 3); END_IF;
IF bZone04_Top_SCR_Flt    OR bZone04_Bot_SCR_Flt    THEN dwDiagWord := dwDiagWord OR SHL(DWORD#1, 19); END_IF;
IF bZone05_Top_SensorFlt OR bZone05_Bot_SensorFlt THEN dwDiagWord := dwDiagWord OR SHL(DWORD#1, 4); END_IF;
IF bZone05_Top_SCR_Flt    OR bZone05_Bot_SCR_Flt    THEN dwDiagWord := dwDiagWord OR SHL(DWORD#1, 20); END_IF;
IF bZone06_Top_SensorFlt OR bZone06_Bot_SensorFlt THEN dwDiagWord := dwDiagWord OR SHL(DWORD#1, 5); END_IF;
IF bZone06_Top_SCR_Flt    OR bZone06_Bot_SCR_Flt    THEN dwDiagWord := dwDiagWord OR SHL(DWORD#1, 21); END_IF;
IF bZone07_Top_SensorFlt OR bZone07_Bot_SensorFlt THEN dwDiagWord := dwDiagWord OR SHL(DWORD#1, 6); END_IF;
IF bZone07_Top_SCR_Flt    OR bZone07_Bot_SCR_Flt    THEN dwDiagWord := dwDiagWord OR SHL(DWORD#1, 22); END_IF;
IF bZone08_Top_SensorFlt OR bZone08_Bot_SensorFlt THEN dwDiagWord := dwDiagWord OR SHL(DWORD#1, 7); END_IF;
IF bZone08_Top_SCR_Flt    OR bZone08_Bot_SCR_Flt    THEN dwDiagWord := dwDiagWord OR SHL(DWORD#1, 23); END_IF;
IF bZone09_Top_SensorFlt OR bZone09_Bot_SensorFlt THEN dwDiagWord := dwDiagWord OR SHL(DWORD#1, 8); END_IF;
IF bZone09_Top_SCR_Flt    OR bZone09_Bot_SCR_Flt    THEN dwDiagWord := dwDiagWord OR SHL(DWORD#1, 24); END_IF;
IF bZone10_Top_SensorFlt OR bZone10_Bot_SensorFlt THEN dwDiagWord := dwDiagWord OR SHL(DWORD#1, 9); END_IF;
IF bZone10_Top_SCR_Flt    OR bZone10_Bot_SCR_Flt    THEN dwDiagWord := dwDiagWord OR SHL(DWORD#1, 25); END_IF;
IF bZone11_Top_SensorFlt OR bZone11_Bot_SensorFlt THEN dwDiagWord := dwDiagWord OR SHL(DWORD#1, 10); END_IF;
IF bZone11_Top_SCR_Flt    OR bZone11_Bot_SCR_Flt    THEN dwDiagWord := dwDiagWord OR SHL(DWORD#1, 26); END_IF;
IF bZone12_Top_SensorFlt OR bZone12_Bot_SensorFlt THEN dwDiagWord := dwDiagWord OR SHL(DWORD#1, 11); END_IF;
IF bZone12_Top_SCR_Flt    OR bZone12_Bot_SCR_Flt    THEN dwDiagWord := dwDiagWord OR SHL(DWORD#1, 27); END_IF;
IF bZone13_Top_SensorFlt OR bZone13_Bot_SensorFlt THEN dwDiagWord := dwDiagWord OR SHL(DWORD#1, 12); END_IF;
IF bZone13_Top_SCR_Flt    OR bZone13_Bot_SCR_Flt    THEN dwDiagWord := dwDiagWord OR SHL(DWORD#1, 28); END_IF;
IF bZone14_Top_SensorFlt OR bZone14_Bot_SensorFlt THEN dwDiagWord := dwDiagWord OR SHL(DWORD#1, 13); END_IF;
IF bZone14_Top_SCR_Flt    OR bZone14_Bot_SCR_Flt    THEN dwDiagWord := dwDiagWord OR SHL(DWORD#1, 29); END_IF;
IF bZone15_Top_SensorFlt OR bZone15_Bot_SensorFlt THEN dwDiagWord := dwDiagWord OR SHL(DWORD#1, 14); END_IF;
IF bZone15_Top_SCR_Flt    OR bZone15_Bot_SCR_Flt    THEN dwDiagWord := dwDiagWord OR SHL(DWORD#1, 30); END_IF;
IF bZone16_Top_SensorFlt OR bZone16_Bot_SensorFlt THEN dwDiagWord := dwDiagWord OR SHL(DWORD#1, 15); END_IF;
IF bZone16_Top_SCR_Flt    OR bZone16_Bot_SCR_Flt    THEN dwDiagWord := dwDiagWord OR SHL(DWORD#1, 31); END_IF;

END_FUNCTION_BLOCK
