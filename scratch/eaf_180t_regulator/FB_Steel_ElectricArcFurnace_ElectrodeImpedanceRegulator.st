FUNCTION_BLOCK FB_Steel_ElectricArcFurnace_ElectrodeImpedanceRegulator
(*
========================================================================================================================
  ASSET:          180-TON AC ELECTRIC ARC FURNACE (EAF) ELECTRODE HYDRAULIC IMPEDANCE & ARC LENGTH REGULATOR
  DOMAIN:         HEAVY METALLURGY & PRIMARY STEELMAKING (140 MVA TRANSFORMER / 32-STEP OLTC / <15 ms SERVO MASTS)
  STANDARD:       IEC 61131-3 STRUCTURED TEXT | ANSI/ISA-88 PACKML | ANSI/ISA-18.2 | ISO 13849-1 CAT 4 PL e | IEC 61508 SIL 3
  DESIGN BASIS:   - Furnace Capacity: 180.0 [t] liquid steel tap weight, 3 x 610 [mm] UHP graphite electrodes
                  - Transformer: 140.0 [MVA] ONAN/OFWF, 33.0 [kV] primary, 32-step OLTC (480.0 [V] to 1280.0 [V] L-L)
                  - Hydraulic Actuation: 3-phase proportional servo-valves (<15 [ms] 10-90% step response, 210.0 [bar])
                  - High-Speed Observer: 1 [kHz] sampled arc voltage/current FFT harmonics (2nd/3rd/5th/7th + DC offset)
                  - Foamy Slag Observer: Multi-band shell acoustic [dB], vibration [mm/s], 12-zone water-panel delta-T [deg C]
                  - Discrete State-Space: 8x8 linear/LPV observer (A, B, C, D, L_obs) + N=8 unrolled PGD-MPC optimizer
                  - Redundancy: 12 x 2oo3 Triple Modular Redundant (TMR) sensor triads with discrepancy timers
                  - Safety Instrumented System: ISO 13849-1 Category 4 PL e dual-channel E-Stop, Buchholz, 87T, leak trip
                  - Telemetry & SPC: 6 x 32-bit DWORD status registers + rolling 50-heat Cpk capability engine
========================================================================================================================
*)

VAR_INPUT
    (* === SYSTEM TIMING & GLOBAL OPERATOR COMMANDS === *)
    rScanTime_ms                  : REAL := 5.0;       (* Deterministic PLC cyclic execution period [ms] *)
    bSysEnable                    : BOOL := FALSE;     (* Master regulator enable permit from Level-2 MES/HMI [-] *)
    bResetFaults                  : BOOL := FALSE;     (* Rising-edge operator fault & safety latch reset command [-] *)
    bAutoModeReq                  : BOOL := FALSE;     (* Request automatic impedance MPC control mode [-] *)
    bManualModeReq                : BOOL := FALSE;     (* Request manual mast jog control mode [-] *)
    rManualMastCmdA_pct           : REAL := 0.0;       (* Manual jog valve command Phase A (-100..+100) [%] *)
    rManualMastCmdB_pct           : REAL := 0.0;       (* Manual jog valve command Phase B (-100..+100) [%] *)
    rManualMastCmdC_pct           : REAL := 0.0;       (* Manual jog valve command Phase C (-100..+100) [%] *)
    iMeltProfileReq               : INT := 1;          (* Target metallurgical melt profile (1=BoreIn,2=Melt,3=FlatBath,4=Refine) [-] *)
    iOLTC_ManualStepReq           : INT := 12;         (* Manual OLTC tap target step (1..32) [-] *)
    bOLTC_AutoEnable              : BOOL := TRUE;      (* Permit automatic OLTC tap-step scheduling [-] *)
    bPowerOnPermit                : BOOL := FALSE;     (* Level-2 melt-shop power-on demand permit [-] *)
    rTargetImpedanceSet_mOhm      : REAL := 4.85;      (* Base phase-to-neutral arc impedance setpoint [mOhm] *)
    rTargetActivePower_MW         : REAL := 105.0;     (* Target 3-phase arc active power [MW] *)
    rScrapChargeWeight_t          : REAL := 192.0;     (* Charged scrap & DRI bucket total weight [t] *)
    rTargetHeatEnergy_kWh         : REAL := 68500.0;   (* Target electrical energy per heat [kWh] *)
    rActualHeatEnergy_kWh         : REAL := 0.0;       (* Accumulated electrical energy in current heat [kWh] *)
    bHeatCompletedPulse           : BOOL := FALSE;     (* One-shot pulse at tap-end to latch 50-heat SPC buffer [-] *)

    (* === PACKML DETERMINISTIC STATE COMMANDS === *)
    bCmdStart                     : BOOL := FALSE;     (* PackML Start command [-] *)
    bCmdStop                      : BOOL := FALSE;     (* PackML Stop command [-] *)
    bCmdHold                      : BOOL := FALSE;     (* PackML Hold command [-] *)
    bCmdUnhold                    : BOOL := FALSE;     (* PackML Unhold command [-] *)
    bCmdSuspend                   : BOOL := FALSE;     (* PackML Suspend (scrap recharge / sampling) command [-] *)
    bCmdUnsuspend                 : BOOL := FALSE;     (* PackML Unsuspend command [-] *)
    bCmdAbort                     : BOOL := FALSE;     (* PackML Abort command [-] *)
    bCmdClear                     : BOOL := FALSE;     (* PackML Clear command [-] *)
    bCmdReset                     : BOOL := FALSE;     (* PackML Reset command [-] *)

    (* === TMR TRIAD 1..3: SECONDARY ARC VOLTAGE RMS [V] (PHASE A, B, C - PHASE-TO-HEARTH) === *)
    rVoltA_Ch1_V                  : REAL := 0.0;       (* Phase A arc voltage transducer Ch1 [V] *)
    rVoltA_Ch2_V                  : REAL := 0.0;       (* Phase A arc voltage transducer Ch2 [V] *)
    rVoltA_Ch3_V                  : REAL := 0.0;       (* Phase A arc voltage transducer Ch3 [V] *)
    rVoltB_Ch1_V                  : REAL := 0.0;       (* Phase B arc voltage transducer Ch1 [V] *)
    rVoltB_Ch2_V                  : REAL := 0.0;       (* Phase B arc voltage transducer Ch2 [V] *)
    rVoltB_Ch3_V                  : REAL := 0.0;       (* Phase B arc voltage transducer Ch3 [V] *)
    rVoltC_Ch1_V                  : REAL := 0.0;       (* Phase C arc voltage transducer Ch1 [V] *)
    rVoltC_Ch2_V                  : REAL := 0.0;       (* Phase C arc voltage transducer Ch2 [V] *)
    rVoltC_Ch3_V                  : REAL := 0.0;       (* Phase C arc voltage transducer Ch3 [V] *)

    (* === TMR TRIAD 4..6: SECONDARY ELECTRODE CURRENT RMS [kA] (PHASE A, B, C) === *)
    rCurrA_Ch1_kA                 : REAL := 0.0;       (* Phase A Rogowski/CT secondary current Ch1 [kA] *)
    rCurrA_Ch2_kA                 : REAL := 0.0;       (* Phase A Rogowski/CT secondary current Ch2 [kA] *)
    rCurrA_Ch3_kA                 : REAL := 0.0;       (* Phase A Rogowski/CT secondary current Ch3 [kA] *)
    rCurrB_Ch1_kA                 : REAL := 0.0;       (* Phase B Rogowski/CT secondary current Ch1 [kA] *)
    rCurrB_Ch2_kA                 : REAL := 0.0;       (* Phase B Rogowski/CT secondary current Ch2 [kA] *)
    rCurrB_Ch3_kA                 : REAL := 0.0;       (* Phase B Rogowski/CT secondary current Ch3 [kA] *)
    rCurrC_Ch1_kA                 : REAL := 0.0;       (* Phase C Rogowski/CT secondary current Ch1 [kA] *)
    rCurrC_Ch2_kA                 : REAL := 0.0;       (* Phase C Rogowski/CT secondary current Ch2 [kA] *)
    rCurrC_Ch3_kA                 : REAL := 0.0;       (* Phase C Rogowski/CT secondary current Ch3 [kA] *)

    (* === TMR TRIAD 7..9: ELECTRODE MAST HYDRAULIC CYLINDER POSITION [mm] (PHASE A, B, C) === *)
    rMastPosA_Ch1_mm              : REAL := 3200.0;    (* Phase A mast magnetostrictive LVDT Ch1 [mm] *)
    rMastPosA_Ch2_mm              : REAL := 3200.0;    (* Phase A mast magnetostrictive LVDT Ch2 [mm] *)
    rMastPosA_Ch3_mm              : REAL := 3200.0;    (* Phase A mast magnetostrictive LVDT Ch3 [mm] *)
    rMastPosB_Ch1_mm              : REAL := 3200.0;    (* Phase B mast magnetostrictive LVDT Ch1 [mm] *)
    rMastPosB_Ch2_mm              : REAL := 3200.0;    (* Phase B mast magnetostrictive LVDT Ch2 [mm] *)
    rMastPosB_Ch3_mm              : REAL := 3200.0;    (* Phase B mast magnetostrictive LVDT Ch3 [mm] *)
    rMastPosC_Ch1_mm              : REAL := 3200.0;    (* Phase C mast magnetostrictive LVDT Ch1 [mm] *)
    rMastPosC_Ch2_mm              : REAL := 3200.0;    (* Phase C mast magnetostrictive LVDT Ch2 [mm] *)
    rMastPosC_Ch3_mm              : REAL := 3200.0;    (* Phase C mast magnetostrictive LVDT Ch3 [mm] *)

    (* === TMR TRIAD 10..12: HYDRAULIC CYLINDER DIFFERENTIAL PRESSURE [bar] (PHASE A, B, C) === *)
    rHydPressA_Ch1_bar            : REAL := 145.0;     (* Phase A hydraulic cylinder load pressure Ch1 [bar] *)
    rHydPressA_Ch2_bar            : REAL := 145.0;     (* Phase A hydraulic cylinder load pressure Ch2 [bar] *)
    rHydPressA_Ch3_bar            : REAL := 145.0;     (* Phase A hydraulic cylinder load pressure Ch3 [bar] *)
    rHydPressB_Ch1_bar            : REAL := 145.0;     (* Phase B hydraulic cylinder load pressure Ch1 [bar] *)
    rHydPressB_Ch2_bar            : REAL := 145.0;     (* Phase B hydraulic cylinder load pressure Ch2 [bar] *)
    rHydPressB_Ch3_bar            : REAL := 145.0;     (* Phase B hydraulic cylinder load pressure Ch3 [bar] *)
    rHydPressC_Ch1_bar            : REAL := 145.0;     (* Phase C hydraulic cylinder load pressure Ch1 [bar] *)
    rHydPressC_Ch2_bar            : REAL := 145.0;     (* Phase C hydraulic cylinder load pressure Ch2 [bar] *)
    rHydPressC_Ch3_bar            : REAL := 145.0;     (* Phase C hydraulic cylinder load pressure Ch3 [bar] *)

    (* === HIGH-SPEED 1 kHz FFT HARMONIC & ARC PHASE ANGLE INPUTS === *)
    rPhaseAngleA_deg              : REAL := 28.5;      (* Phase A V-I phase displacement angle [deg] *)
    rPhaseAngleB_deg              : REAL := 28.5;      (* Phase B V-I phase displacement angle [deg] *)
    rPhaseAngleC_deg              : REAL := 28.5;      (* Phase C V-I phase displacement angle [deg] *)
    rVoltA_Harm2_pct              : REAL := 2.1;       (* Phase A 2nd harmonic arc voltage distortion [%] *)
    rVoltA_Harm3_pct              : REAL := 4.8;       (* Phase A 3rd harmonic arc voltage distortion [%] *)
    rVoltA_Harm5_pct              : REAL := 3.2;       (* Phase A 5th harmonic arc voltage distortion [%] *)
    rVoltA_Harm7_pct              : REAL := 1.9;       (* Phase A 7th harmonic arc voltage distortion [%] *)
    rVoltB_Harm2_pct              : REAL := 2.1;       (* Phase B 2nd harmonic arc voltage distortion [%] *)
    rVoltB_Harm3_pct              : REAL := 4.8;       (* Phase B 3rd harmonic arc voltage distortion [%] *)
    rVoltB_Harm5_pct              : REAL := 3.2;       (* Phase B 5th harmonic arc voltage distortion [%] *)
    rVoltB_Harm7_pct              : REAL := 1.9;       (* Phase B 7th harmonic arc voltage distortion [%] *)
    rVoltC_Harm2_pct              : REAL := 2.1;       (* Phase C 2nd harmonic arc voltage distortion [%] *)
    rVoltC_Harm3_pct              : REAL := 4.8;       (* Phase C 3rd harmonic arc voltage distortion [%] *)
    rVoltC_Harm5_pct              : REAL := 3.2;       (* Phase C 5th harmonic arc voltage distortion [%] *)
    rVoltC_Harm7_pct              : REAL := 1.9;       (* Phase C 7th harmonic arc voltage distortion [%] *)
    rArcDC_OffsetA_V              : REAL := 8.5;       (* Phase A asymmetric DC arc rectification voltage [V] *)
    rArcDC_OffsetB_V              : REAL := 8.5;       (* Phase B asymmetric DC arc rectification voltage [V] *)
    rArcDC_OffsetC_V              : REAL := 8.5;       (* Phase C asymmetric DC arc rectification voltage [V] *)
    rCurrA_HarmTHD_pct            : REAL := 7.4;       (* Phase A secondary current Total Harmonic Distortion [%] *)
    rCurrB_HarmTHD_pct            : REAL := 7.4;       (* Phase B secondary current Total Harmonic Distortion [%] *)
    rCurrC_HarmTHD_pct            : REAL := 7.4;       (* Phase C secondary current Total Harmonic Distortion [%] *)

    (* === ACOUSTIC, FOAMY SLAG & WATER-COOLED PANEL THERMAL INPUTS === *)
    rAcousticZoneA_dB             : REAL := 98.0;      (* Shell acoustic sensor Sector A sound pressure [dB] *)
    rAcousticZoneB_dB             : REAL := 98.0;      (* Shell acoustic sensor Sector B sound pressure [dB] *)
    rAcousticZoneC_dB             : REAL := 98.0;      (* Shell acoustic sensor Sector C sound pressure [dB] *)
    rShellVibRMS_mm_s             : REAL := 4.2;       (* Upper shell triaxial accelerometer RMS velocity [mm/s] *)
    rCarbonInjRate_kg_min         : REAL := 42.0;      (* Pneumatic foamy-slag carbon fines injection rate [kg/min] *)
    rO2LanceFlow_Nm3_h            : REAL := 3800.0;    (* Supersonic coherent O2 lance flow rate [Nm3/h] *)
    rPanelCoolingFlow_L_min       : REAL := 18500.0;   (* Total sidewall & roof cooling water flow [L/min] *)
    rPanelReturnFlow_L_min        : REAL := 18495.0;   (* Total return cooling water flow (leak balance) [L/min] *)
    rPanelInletTemp_degC          : REAL := 29.5;      (* Common cooling supply header temperature [deg C] *)
    rPanelMaxOutletTemp_degC      : REAL := 46.0;      (* Hottest water-cooled panel outlet temperature [deg C] *)
    rPanelZone1_DeltaT_degC       : REAL := 12.0;      (* Sector 1 hot-spot panel differential temp [deg C] *)
    rPanelZone2_DeltaT_degC       : REAL := 12.5;      (* Sector 2 hot-spot panel differential temp [deg C] *)
    rPanelZone3_DeltaT_degC       : REAL := 11.8;      (* Sector 3 hot-spot panel differential temp [deg C] *)

    (* === 140 MVA TRANSFORMER, 32-STEP OLTC & HYDRAULIC POWER UNIT (HPU) INPUTS === *)
    rPrimaryBusVolt_kV            : REAL := 33.0;      (* Primary HV busbar RMS voltage [kV] *)
    rPrimaryBusFreq_Hz            : REAL := 50.0;      (* Grid supply frequency [Hz] *)
    iOLTC_ActualTapStep           : INT := 16;         (* Actual mechanical OLTC tap position feedback (1..32) [-] *)
    bOLTC_InTransition            : BOOL := FALSE;     (* OLTC diverter switch motor in transition flag [-] *)
    rXfrmTopOilTemp_degC          : REAL := 62.0;      (* 140 MVA transformer top oil temperature [deg C] *)
    rXfrmWindingHotSpot_degC      : REAL := 78.0;      (* 140 MVA transformer winding hot-spot temperature [deg C] *)
    rOLTC_DiverterTemp_degC       : REAL := 54.0;      (* OLTC diverter compartment oil temperature [deg C] *)
    rHPU_HeaderPress_bar          : REAL := 210.0;     (* Hydraulic Power Unit main manifold pressure [bar] *)
    rHPU_TankLevel_pct            : REAL := 84.0;      (* Hydraulic reservoir fluid level [%] *)
    rHPU_OilTemp_degC             : REAL := 44.0;      (* Hydraulic reservoir fluid temperature [deg C] *)
    rHPU_FilterDeltaP_bar         : REAL := 1.1;       (* High-pressure return filter differential pressure [bar] *)

    (* === CATEGORY 4 PL e SAFETY INSTRUMENTED SYSTEM (SIS) HARDWARE INTERLOCKS === *)
    bEStop_ChA_NC                 : BOOL := TRUE;      (* Dual-channel E-Stop contact ChA (TRUE=Healthy) [-] *)
    bEStop_ChB_NC                 : BOOL := TRUE;      (* Dual-channel E-Stop contact ChB (TRUE=Healthy) [-] *)
    bPrimaryBreakerClosed_FB      : BOOL := FALSE;     (* 33 kV vacuum circuit breaker auxiliary closed status [-] *)
    bPrimaryBreakerEDM_NC         : BOOL := TRUE;      (* 33 kV breaker External Device Monitoring mirror contact [-] *)
    bBuchholzGasTrip_ChA_NC       : BOOL := TRUE;      (* Transformer Buchholz gas/surge relay ChA (TRUE=Healthy) [-] *)
    bBuchholzGasTrip_ChB_NC       : BOOL := TRUE;      (* Transformer Buchholz gas/surge relay ChB (TRUE=Healthy) [-] *)
    bDiffProt87T_Trip_ChA_NC      : BOOL := TRUE;      (* Differential protection 87T relay ChA (TRUE=Healthy) [-] *)
    bDiffProt87T_Trip_ChB_NC      : BOOL := TRUE;      (* Differential protection 87T relay ChB (TRUE=Healthy) [-] *)
    bPressReliefTrip_NC           : BOOL := TRUE;      (* Transformer tank sudden pressure relief device (TRUE=Healthy) [-] *)
    bFurnaceRoofClosed_Safe       : BOOL := TRUE;      (* Furnace roof swung closed & locked proximity interlock [-] *)
    bMastGantryClear_Safe         : BOOL := TRUE;      (* Electrode clamp/gantry maintenance gate closed [-] *)
    bHydDumpValve_EDM_ChA         : BOOL := TRUE;      (* Cat 4 safety hydraulic dump valve A feedback [-] *)
    bHydDumpValve_EDM_ChB         : BOOL := TRUE;      (* Cat 4 safety hydraulic dump valve B feedback [-] *)
END_VAR

VAR_OUTPUT
    (* === PRIMARY SERVO-PROPORTIONAL VALVE & OLTC ACTUATOR COMMANDS === *)
    rValveCmdA_pct                : REAL := 0.0;       (* Phase A servo-proportional valve command (-100..+100) [%] *)
    rValveCmdB_pct                : REAL := 0.0;       (* Phase B servo-proportional valve command (-100..+100) [%] *)
    rValveCmdC_pct                : REAL := 0.0;       (* Phase C servo-proportional valve command (-100..+100) [%] *)
    rValveCmdA_mA                 : REAL := 12.0;      (* Phase A 4-20 mA analog loop output (12.0=null) [mA] *)
    rValveCmdB_mA                 : REAL := 12.0;      (* Phase B 4-20 mA analog loop output (12.0=null) [mA] *)
    rValveCmdC_mA                 : REAL := 12.0;      (* Phase C 4-20 mA analog loop output (12.0=null) [mA] *)
    rMastVelTargetA_mm_s          : REAL := 0.0;       (* Phase A predicted mast velocity [mm/s] *)
    rMastVelTargetB_mm_s          : REAL := 0.0;       (* Phase B predicted mast velocity [mm/s] *)
    rMastVelTargetC_mm_s          : REAL := 0.0;       (* Phase C predicted mast velocity [mm/s] *)
    iOLTC_TargetStepCmd           : INT := 16;         (* Scheduled OLTC tap step target (1..32) [-] *)
    bOLTC_StepRaiseCmd            : BOOL := FALSE;     (* Discrete OLTC step raise pulse command [-] *)
    bOLTC_StepLowerCmd            : BOOL := FALSE;     (* Discrete OLTC step lower pulse command [-] *)
    bHydProportionalEnable        : BOOL := FALSE;     (* Enable hydraulic proportional amplifier cards [-] *)

    (* === VOTED & OBSERVED ELECTRO-METALLURGICAL PROCESS TELEMETRY === *)
    rVotedVoltA_V                 : REAL := 0.0;       (* 2oo3 voted Phase A arc voltage [V] *)
    rVotedVoltB_V                 : REAL := 0.0;       (* 2oo3 voted Phase B arc voltage [V] *)
    rVotedVoltC_V                 : REAL := 0.0;       (* 2oo3 voted Phase C arc voltage [V] *)
    rVotedCurrA_kA                : REAL := 0.0;       (* 2oo3 voted Phase A electrode current [kA] *)
    rVotedCurrB_kA                : REAL := 0.0;       (* 2oo3 voted Phase B electrode current [kA] *)
    rVotedCurrC_kA                : REAL := 0.0;       (* 2oo3 voted Phase C electrode current [kA] *)
    rVotedMastPosA_mm             : REAL := 3200.0;    (* 2oo3 voted Phase A mast stroke position [mm] *)
    rVotedMastPosB_mm             : REAL := 3200.0;    (* 2oo3 voted Phase B mast stroke position [mm] *)
    rVotedMastPosC_mm             : REAL := 3200.0;    (* 2oo3 voted Phase C mast stroke position [mm] *)
    rArcImpedanceA_mOhm           : REAL := 0.0;       (* Phase A apparent impedance Z_A [mOhm] *)
    rArcImpedanceB_mOhm           : REAL := 0.0;       (* Phase B apparent impedance Z_B [mOhm] *)
    rArcImpedanceC_mOhm           : REAL := 0.0;       (* Phase C apparent impedance Z_C [mOhm] *)
    rArcLengthEstA_mm             : REAL := 0.0;       (* Phase A Cassie-Mayr arc length estimate [mm] *)
    rArcLengthEstB_mm             : REAL := 0.0;       (* Phase B Cassie-Mayr arc length estimate [mm] *)
    rArcLengthEstC_mm             : REAL := 0.0;       (* Phase C Cassie-Mayr arc length estimate [mm] *)
    rTotalActivePower_MW          : REAL := 0.0;       (* 3-phase total active arc power [MW] *)
    rTotalReactivePower_MVAr      : REAL := 0.0;       (* 3-phase total reactive power [MVAr] *)
    rTotalApparentPower_MVA       : REAL := 0.0;       (* 3-phase total transformer MVA load [MVA] *)
    rPowerFactor_Avg              : REAL := 0.0;       (* Average 3-phase arc power factor [-] *)
    rFoamySlagHeight_mm           : REAL := 0.0;       (* Observed dynamic foamy slag blanket height [mm] *)
    rFoamySlagIndex_pct           : REAL := 0.0;       (* Observed arc-immersion slag coverage index [%] *)
    rPanelHeatLoad_MW             : REAL := 0.0;       (* Water-cooled wall & roof heat extraction [MW] *)
    rMPC_CostValue                : REAL := 0.0;       (* Evaluated N=8 receding-horizon MPC quadratic cost J [-] *)

    (* === PACKML STATE, SAFETY INTERLOCK & ALARM OUTPUTS === *)
    iPackML_State                 : INT := 2;          (* Active PackML state ID (0..17, 2=Stopped) [-] *)
    iMeltSubState                 : INT := 0;          (* Active EAF melt-stage substate (0..7) [-] *)
    bSafeTorqueOff_STO            : BOOL := TRUE;      (* Cat 4 PL e Hydraulic Safe Torque Off active (TRUE=Tripped) [-] *)
    bXfrmEmergencyTrip_Out        : BOOL := FALSE;     (* Cat 4 PL e 33 kV primary breaker hard trip command [-] *)
    bHydDumpValve_Cmd             : BOOL := FALSE;     (* Cat 4 PL e hydraulic pressure isolation command (TRUE=Energize) [-] *)
    bSafetyInterlockHealthy       : BOOL := FALSE;     (* Composite ISO 13849-1 PL e healthy permissive [-] *)
    iActiveAlarmCount             : INT := 0;          (* Total active unrecovered ISA-18.2 alarms [-] *)
    iHighestAlarmPriority         : INT := 0;          (* Highest active ISA-18.2 priority (1=Crit..4=Low, 0=None) [-] *)
    bCriticalAlarmActive          : BOOL := FALSE;     (* Priority-1 Critical ISA-18.2 alarm active [-] *)

    (* === 32-BIT TELEMETRY REGISTERS & ROLLING 50-HEAT SPC KPIS === *)
    dwStatusWord_Main             : DWORD := 16#00000000; (* 32-bit main operational & PackML telemetry register [-] *)
    dwStatusWord_Safety           : DWORD := 16#00000000; (* 32-bit Cat 4 PL e SIS channel & trip telemetry register [-] *)
    dwStatusWord_TMR_Faults       : DWORD := 16#00000000; (* 32-bit 2oo3 TMR triad health & degradation register [-] *)
    dwStatusWord_Alarms_Low       : DWORD := 16#00000000; (* 32-bit ISA-18.2 Alarms 01..32 active bitmask [-] *)
    dwStatusWord_Alarms_High      : DWORD := 16#00000000; (* 32-bit ISA-18.2 Alarms 33..40 & escalation bitmask [-] *)
    dwStatusWord_Diagnostics      : DWORD := 16#00000000; (* 32-bit MPC, FFT, slag observer & SPC health register [-] *)
    rSPC_SpecificEnergy_kWh_t     : REAL := 0.0;       (* Rolling 50-heat mean specific electrical energy [kWh/t] *)
    rSPC_Cpk_Energy               : REAL := 0.0;       (* Rolling 50-heat Process Capability Index Cpk (Energy) [-] *)
    rSPC_Cpk_Impedance            : REAL := 0.0;       (* Rolling 50-heat Process Capability Index Cpk (Impedance) [-] *)
END_VAR

VAR
    (* === DISCRETE TIMEBASE & EDGE TRIGGERS === *)
    rDt_s                         : REAL := 0.005;     (* Clamped execution step dt [s] *)
    bFirstScanInit                : BOOL := TRUE;      (* First-scan matrix & buffer initialization flag [-] *)
    bPrevResetFaults              : BOOL := FALSE;     (* Edge detector memory for bResetFaults [-] *)
    bResetFaultsEdge              : BOOL := FALSE;     (* Rising-edge pulse of bResetFaults [-] *)
    bPrevHeatCompleted            : BOOL := FALSE;     (* Edge detector memory for bHeatCompletedPulse [-] *)
    bHeatCompletedEdge            : BOOL := FALSE;     (* Rising-edge pulse of bHeatCompletedPulse [-] *)

    (* === 12 x 2oo3 TMR VOTING INTERNAL STRUCTURES (TRIADS 1..12) === *)
    arTMR_Val1                    : ARRAY[1..12] OF REAL;
    arTMR_Val2                    : ARRAY[1..12] OF REAL;
    arTMR_Val3                    : ARRAY[1..12] OF REAL;
    arTMR_Voted                   : ARRAY[1..12] OF REAL;
    arTMR_PrevVoted               : ARRAY[1..12] OF REAL;
    abTMR_Ch1Valid                : ARRAY[1..12] OF BOOL;
    abTMR_Ch2Valid                : ARRAY[1..12] OF BOOL;
    abTMR_Ch3Valid                : ARRAY[1..12] OF BOOL;
    arTMR_DiscrepTimer12_ms       : ARRAY[1..12] OF REAL;
    arTMR_DiscrepTimer23_ms       : ARRAY[1..12] OF REAL;
    arTMR_DiscrepTimer13_ms       : ARRAY[1..12] OF REAL;
    abTMR_DiscrepFault12          : ARRAY[1..12] OF BOOL;
    abTMR_DiscrepFault23          : ARRAY[1..12] OF BOOL;
    abTMR_DiscrepFault13          : ARRAY[1..12] OF BOOL;
    aiTMR_HealthMode              : ARRAY[1..12] OF INT; (* 3=3oo3, 2=2oo3 Degraded, 1=1oo3 Hold, 0=Fault *)
    arTMR_MinLim                  : ARRAY[1..12] OF REAL;
    arTMR_MaxLim                  : ARRAY[1..12] OF REAL;
    arTMR_DiscrepTol              : ARRAY[1..12] OF REAL;
    rTMR_DiscrepDelay_ms          : REAL := 150.0;     (* TMR pairwise discrepancy trip dwell time [ms] *)

    (* === 32-STEP OLTC TRANSFORMER CHARACTERISTICS === *)
    arOLTC_VoltLL_V               : ARRAY[1..32] OF REAL;
    arOLTC_MaxCurr_kA             : ARRAY[1..32] OF REAL;
    arOLTC_Reactance_mOhm         : ARRAY[1..32] OF REAL;
    arOLTC_ImpedanceSP_mOhm       : ARRAY[1..32] OF REAL;
    rOLTC_DwellTimer_s            : REAL := 0.0;       (* Minimum inter-tap switching dwell timer [s] *)
    rOLTC_PulseTimer_ms           : REAL := 0.0;       (* Tap raise/lower pulse duration timer [ms] *)
    iOLTC_PendingTarget           : INT := 16;         (* Latched target tap step during transition [-] *)
    bOLTC_StepBlocked             : BOOL := FALSE;     (* Tap change blocked due to high secondary current [-] *)

    (* === 8x8 DISCRETE STATE-SPACE OBSERVER MATRICES (A, B, C, D, L_obs) === *)
    (* State vector x[1..8]: [Z_err_A(mOhm), Z_err_B(mOhm), Z_err_C(mOhm), PosA(mm), PosB(mm), PosC(mm), SlagH(mm), PanelQ(MW)] *)
    arSS_A                        : ARRAY[1..8, 1..8] OF REAL;
    arSS_B                        : ARRAY[1..8, 1..4] OF REAL;
    arSS_C                        : ARRAY[1..8, 1..8] OF REAL;
    arSS_D                        : ARRAY[1..8, 1..4] OF REAL;
    arSS_L_Obs                    : ARRAY[1..8, 1..8] OF REAL;
    arSS_X_Hat                    : ARRAY[1..8] OF REAL;
    arSS_X_Next                   : ARRAY[1..8] OF REAL;
    arSS_U                        : ARRAY[1..4] OF REAL;
    arSS_Y_Meas                   : ARRAY[1..8] OF REAL;
    arSS_Y_Hat                    : ARRAY[1..8] OF REAL;
    arSS_Innov                    : ARRAY[1..8] OF REAL;

    (* === RECEDING-HORIZON MPC (N=8) QUADRATIC COST & PGD ARRAYS === *)
    arMPC_Q                       : ARRAY[1..8] OF REAL;  (* Stage state penalty weights [-] *)
    arMPC_R                       : ARRAY[1..4] OF REAL;  (* Stage control effort weights [-] *)
    arMPC_P                       : ARRAY[1..8] OF REAL;  (* Terminal Lyapunov state penalty weights [-] *)
    arMPC_X_Ref                   : ARRAY[1..8] OF REAL;  (* Desired state trajectory reference [-] *)
    arMPC_U_Ref                   : ARRAY[1..4] OF REAL;  (* Desired input equilibrium reference [-] *)
    arMPC_X_Hor                   : ARRAY[0..8, 1..8] OF REAL; (* Unrolled horizon states k=0..8 *)
    arMPC_U_Hor                   : ARRAY[0..7, 1..4] OF REAL; (* Unrolled control sequence k=0..7 *)
    arMPC_Lambda                  : ARRAY[0..8, 1..8] OF REAL; (* Adjoint co-state vectors k=8..0 *)
    arMPC_GradU                   : ARRAY[0..7, 1..4] OF REAL; (* Control gradients k=0..7 *)
    rMPC_StepAlpha                : REAL := 0.14;      (* Projected Gradient Descent step size [-] *)
    rValvePrevA_pct               : REAL := 0.0;       (* Previous cycle valve A output for slew limit [%] *)
    rValvePrevB_pct               : REAL := 0.0;       (* Previous cycle valve B output for slew limit [%] *)
    rValvePrevC_pct               : REAL := 0.0;       (* Previous cycle valve C output for slew limit [%] *)
    rValveMaxSlew_pct_s           : REAL := 4500.0;    (* Max spool slew rate (<15 ms full stroke response) [%/s] *)

    (* === ELECTRICAL, HARMONIC, ACOUSTIC & THERMAL INTERNAL SIGNALS === *)
    rVotedPressA_bar              : REAL := 145.0;     (* Voted hydraulic pressure Phase A [bar] *)
    rVotedPressB_bar              : REAL := 145.0;     (* Voted hydraulic pressure Phase B [bar] *)
    rVotedPressC_bar              : REAL := 145.0;     (* Voted hydraulic pressure Phase C [bar] *)
    rArcResistA_mOhm              : REAL := 0.0;       (* Phase A arc resistance R_A [mOhm] *)
    rArcResistB_mOhm              : REAL := 0.0;       (* Phase B arc resistance R_B [mOhm] *)
    rArcResistC_mOhm              : REAL := 0.0;       (* Phase C arc resistance R_C [mOhm] *)
    rArcReactA_mOhm               : REAL := 0.0;       (* Phase A circuit reactance X_A [mOhm] *)
    rArcReactB_mOhm               : REAL := 0.0;       (* Phase B circuit reactance X_B [mOhm] *)
    rArcReactC_mOhm               : REAL := 0.0;       (* Phase C circuit reactance X_C [mOhm] *)
    rPowerA_MW                    : REAL := 0.0;       (* Phase A active arc power [MW] *)
    rPowerB_MW                    : REAL := 0.0;       (* Phase B active arc power [MW] *)
    rPowerC_MW                    : REAL := 0.0;       (* Phase C active arc power [MW] *)
    rReactA_MVAr                  : REAL := 0.0;       (* Phase A reactive power [MVAr] *)
    rReactB_MVAr                  : REAL := 0.0;       (* Phase B reactive power [MVAr] *)
    rReactC_MVAr                  : REAL := 0.0;       (* Phase C reactive power [MVAr] *)
    rVoltTHD_A_pct                : REAL := 0.0;       (* Phase A computed voltage THD [%] *)
    rVoltTHD_B_pct                : REAL := 0.0;       (* Phase B computed voltage THD [%] *)
    rVoltTHD_C_pct                : REAL := 0.0;       (* Phase C computed voltage THD [%] *)
    rOddEvenRatio_A               : REAL := 1.0;       (* Phase A odd-to-even harmonic ratio [-] *)
    rOddEvenRatio_B               : REAL := 1.0;       (* Phase B odd-to-even harmonic ratio [-] *)
    rOddEvenRatio_C               : REAL := 1.0;       (* Phase C odd-to-even harmonic ratio [-] *)
    rArcStabilityIdx_A            : REAL := 100.0;     (* Phase A arc stability metric (0..100) [%] *)
    rArcStabilityIdx_B            : REAL := 100.0;     (* Phase B arc stability metric (0..100) [%] *)
    rArcStabilityIdx_C            : REAL := 100.0;     (* Phase C arc stability metric (0..100) [%] *)
    rPanelLeakDiff_L_min          : REAL := 0.0;       (* Cooling supply minus return flow differential [L/min] *)
    rSlagHeightFiltered_mm        : REAL := 220.0;     (* Low-pass filtered foamy slag height [mm] *)
    bScrapCaveInA_Detected        : BOOL := FALSE;     (* Phase A scrap cave-in short-circuit flag [-] *)
    bScrapCaveInB_Detected        : BOOL := FALSE;     (* Phase B scrap cave-in short-circuit flag [-] *)
    bScrapCaveInC_Detected        : BOOL := FALSE;     (* Phase C scrap cave-in short-circuit flag [-] *)
    bArcExtinctionA               : BOOL := FALSE;     (* Phase A open-circuit arc extinction flag [-] *)
    bArcExtinctionB               : BOOL := FALSE;     (* Phase B open-circuit arc extinction flag [-] *)
    bArcExtinctionC               : BOOL := FALSE;     (* Phase C open-circuit arc extinction flag [-] *)

    (* === 17-STATE PACKML FSM & MELT SEQUENCER TIMERS === *)
    iPackML_PrevState             : INT := 2;          (* Previous scan PackML state [-] *)
    rPackML_StateDwell_s          : REAL := 0.0;       (* Elapsed dwell time in active PackML state [s] *)
    rMeltSubStateTimer_s          : REAL := 0.0;       (* Elapsed time in active metallurgical substate [s] *)
    bPackML_TransitionOK          : BOOL := FALSE;     (* Internal PackML transition handshake flag [-] *)
    rScheduledImpSP_A_mOhm        : REAL := 4.85;      (* Dynamic scheduled impedance setpoint Phase A [mOhm] *)
    rScheduledImpSP_B_mOhm        : REAL := 4.85;      (* Dynamic scheduled impedance setpoint Phase B [mOhm] *)
    rScheduledImpSP_C_mOhm        : REAL := 4.85;      (* Dynamic scheduled impedance setpoint Phase C [mOhm] *)
    rImpErrA_mOhm                 : REAL := 0.0;       (* Phase A impedance tracking error [mOhm] *)
    rImpErrB_mOhm                 : REAL := 0.0;       (* Phase B impedance tracking error [mOhm] *)
    rImpErrC_mOhm                 : REAL := 0.0;       (* Phase C impedance tracking error [mOhm] *)

    (* === ANSI/ISA-18.2 40-CHANNEL ALARM MANAGEMENT MATRIX === *)
    abAlm_Active                  : ARRAY[1..40] OF BOOL;
    abAlm_Latched                 : ARRAY[1..40] OF BOOL;
    abAlm_Acked                   : ARRAY[1..40] OF BOOL;
    abAlm_Shelved                 : ARRAY[1..40] OF BOOL;
    abAlm_Escalated               : ARRAY[1..40] OF BOOL;
    aiAlm_Priority                : ARRAY[1..40] OF INT;
    arAlm_OnTimer_ms              : ARRAY[1..40] OF REAL;
    arAlm_OffTimer_ms             : ARRAY[1..40] OF REAL;
    arAlm_EscTimer_s              : ARRAY[1..40] OF REAL;
    rAlm_OnDelayDefault_ms        : REAL := 200.0;     (* Default alarm on-delay debounce [ms] *)
    rAlm_OffDelayDefault_ms       : REAL := 500.0;     (* Default alarm off-delay hysteresis [ms] *)
    rAlm_EscTimeout_s             : REAL := 300.0;     (* Unacknowledged priority escalation timeout [s] *)

    (* === CATEGORY 4 PL e DUAL-CHANNEL INTERLOCK TIMERS & LATCHES === *)
    rEStop_DiscrepTimer_ms        : REAL := 0.0;       (* E-Stop ChA/ChB cross-monitoring timer [ms] *)
    bEStop_FaultLatch             : BOOL := FALSE;     (* Latched Cat 4 E-Stop safety trip [-] *)
    rBuchholz_DiscrepTimer_ms     : REAL := 0.0;       (* Buchholz ChA/ChB cross-monitoring timer [ms] *)
    bBuchholz_TripLatch           : BOOL := FALSE;     (* Latched Buchholz transformer gas trip [-] *)
    rDiff87T_DiscrepTimer_ms      : REAL := 0.0;       (* 87T differential ChA/ChB cross-monitoring timer [ms] *)
    bDiff87T_TripLatch            : BOOL := FALSE;     (* Latched 87T differential transformer trip [-] *)
    bLeakCatastrophicLatch        : BOOL := FALSE;     (* Latched panel water-leak explosion trip [-] *)
    rEDM_BreakerTimer_ms          : REAL := 0.0;       (* 33 kV breaker EDM mismatch timer [ms] *)
    bEDM_BreakerFaultLatch        : BOOL := FALSE;     (* Latched 33 kV breaker EDM weld fault [-] *)
    rEDM_HydDumpTimer_ms          : REAL := 0.0;       (* Hydraulic dump valve EDM mismatch timer [ms] *)
    bEDM_HydDumpFaultLatch        : BOOL := FALSE;     (* Latched hydraulic dump valve EDM fault [-] *)

    (* === ROLLING 50-HEAT SPC RING BUFFERS === *)
    arSPC_Energy_kWh_t            : ARRAY[1..50] OF REAL;
    arSPC_ImpRMSE_mOhm            : ARRAY[1..50] OF REAL;
    arSPC_PowerOnPct              : ARRAY[1..50] OF REAL;
    arSPC_THD_Pct                 : ARRAY[1..50] OF REAL;
    iSPC_WriteIdx                 : INT := 1;          (* Next ring buffer write pointer (1..50) [-] *)
    iSPC_ValidCount               : INT := 0;          (* Populated heat sample count (0..50) [-] *)
    rHeatImpSqSum_mOhm2           : REAL := 0.0;       (* Accumulated squared impedance error in heat [mOhm^2] *)
    liHeatSampleCount             : DINT := 0;         (* Sample counter within current heat [-] *)
    rHeatPowerOnTime_s            : REAL := 0.0;       (* Active arcing duration within current heat [s] *)
    rHeatTotalTime_s              : REAL := 0.0;       (* Total tap-to-tap duration within current heat [s] *)
    rSPC_MeanEnergy               : REAL := 0.0;
    rSPC_StdEnergy                : REAL := 0.0;
    rSPC_MeanImp                  : REAL := 0.0;
    rSPC_StdImp                   : REAL := 0.0;
    iIdx                          : INT := 1;          (* General bounded loop index [-] *)
    iIdx2                         : INT := 1;          (* Secondary bounded loop index [-] *)
END_VAR

(* ==================================================================================================================== *)
(* PHASE 0: DETERMINISTIC SCAN TIMEBASE, EDGE TRIGGERS & FIRST-SCAN MATRIX / 32-STEP OLTC INITIALIZATION               *)
(* ==================================================================================================================== *)
IF rScanTime_ms < 1.0 THEN
    rDt_s := 0.001;
ELSIF rScanTime_ms > 50.0 THEN
    rDt_s := 0.050;
ELSE
    rDt_s := rScanTime_ms * 0.001;
END_IF;

bResetFaultsEdge := bResetFaults AND NOT bPrevResetFaults;
bPrevResetFaults := bResetFaults;
bHeatCompletedEdge := bHeatCompletedPulse AND NOT bPrevHeatCompleted;
bPrevHeatCompleted := bHeatCompletedPulse;

IF bFirstScanInit THEN
    bFirstScanInit := FALSE;
    (* --- 12 x TMR Triad Physical Range & Discrepancy Tolerances --- *)
    (* Triads 1..3: Arc Voltage Phase A, B, C [V] *)
    arTMR_MinLim[1] := 0.0;      arTMR_MaxLim[1] := 1100.0;   arTMR_DiscrepTol[1] := 25.0;
    arTMR_MinLim[2] := 0.0;      arTMR_MaxLim[2] := 1100.0;   arTMR_DiscrepTol[2] := 25.0;
    arTMR_MinLim[3] := 0.0;      arTMR_MaxLim[3] := 1100.0;   arTMR_DiscrepTol[3] := 25.0;
    (* Triads 4..6: Secondary Electrode Current Phase A, B, C [kA] *)
    arTMR_MinLim[4] := 0.0;      arTMR_MaxLim[4] := 135.0;    arTMR_DiscrepTol[4] := 3.5;
    arTMR_MinLim[5] := 0.0;      arTMR_MaxLim[5] := 135.0;    arTMR_DiscrepTol[5] := 3.5;
    arTMR_MinLim[6] := 0.0;      arTMR_MaxLim[6] := 135.0;    arTMR_DiscrepTol[6] := 3.5;
    (* Triads 7..9: Hydraulic Mast Stroke LVDT Phase A, B, C [mm] *)
    arTMR_MinLim[7] := -20.0;    arTMR_MaxLim[7] := 5400.0;   arTMR_DiscrepTol[7] := 12.0;
    arTMR_MinLim[8] := -20.0;    arTMR_MaxLim[8] := 5400.0;   arTMR_DiscrepTol[8] := 12.0;
    arTMR_MinLim[9] := -20.0;    arTMR_MaxLim[9] := 5400.0;   arTMR_DiscrepTol[9] := 12.0;
    (* Triads 10..12: Hydraulic Cylinder Load Pressure Phase A, B, C [bar] *)
    arTMR_MinLim[10] := 5.0;     arTMR_MaxLim[10] := 250.0;   arTMR_DiscrepTol[10] := 6.0;
    arTMR_MinLim[11] := 5.0;     arTMR_MaxLim[11] := 250.0;   arTMR_DiscrepTol[11] := 6.0;
    arTMR_MinLim[12] := 5.0;     arTMR_MaxLim[12] := 250.0;   arTMR_DiscrepTol[12] := 6.0;

    FOR iIdx := 1 TO 12 DO
        arTMR_PrevVoted[iIdx] := 0.0;
        arTMR_DiscrepTimer12_ms[iIdx] := 0.0;
        arTMR_DiscrepTimer23_ms[iIdx] := 0.0;
        arTMR_DiscrepTimer13_ms[iIdx] := 0.0;
        abTMR_DiscrepFault12[iIdx] := FALSE;
        abTMR_DiscrepFault23[iIdx] := FALSE;
        abTMR_DiscrepFault13[iIdx] := FALSE;
        aiTMR_HealthMode[iIdx] := 3;
    END_FOR;
    arTMR_PrevVoted[7] := 3200.0; arTMR_PrevVoted[8] := 3200.0; arTMR_PrevVoted[9] := 3200.0;
    arTMR_PrevVoted[10] := 145.0; arTMR_PrevVoted[11] := 145.0; arTMR_PrevVoted[12] := 145.0;

    (* --- 140 MVA 32-Step On-Load Tap Changer (OLTC) Lookup Tables --- *)
    (* Tap 1 = 480.0 [V] L-L -> Tap 32 = 1280.0 [V] L-L (25.806 [V/step]) *)
    arOLTC_VoltLL_V[ 1] :=  480.000;  arOLTC_MaxCurr_kA[ 1] :=  72.000;  arOLTC_Reactance_mOhm[ 1] :=  2.650;  arOLTC_ImpedanceSP_mOhm[ 1] :=  4.374;
    arOLTC_VoltLL_V[ 2] :=  505.806;  arOLTC_MaxCurr_kA[ 2] :=  72.000;  arOLTC_Reactance_mOhm[ 2] :=  2.692;  arOLTC_ImpedanceSP_mOhm[ 2] :=  4.609;
    arOLTC_VoltLL_V[ 3] :=  531.613;  arOLTC_MaxCurr_kA[ 3] :=  72.000;  arOLTC_Reactance_mOhm[ 3] :=  2.734;  arOLTC_ImpedanceSP_mOhm[ 3] :=  4.844;
    arOLTC_VoltLL_V[ 4] :=  557.419;  arOLTC_MaxCurr_kA[ 4] :=  72.000;  arOLTC_Reactance_mOhm[ 4] :=  2.776;  arOLTC_ImpedanceSP_mOhm[ 4] :=  5.079;
    arOLTC_VoltLL_V[ 5] :=  583.226;  arOLTC_MaxCurr_kA[ 5] :=  72.000;  arOLTC_Reactance_mOhm[ 5] :=  2.818;  arOLTC_ImpedanceSP_mOhm[ 5] :=  5.314;
    arOLTC_VoltLL_V[ 6] :=  609.032;  arOLTC_MaxCurr_kA[ 6] :=  72.000;  arOLTC_Reactance_mOhm[ 6] :=  2.860;  arOLTC_ImpedanceSP_mOhm[ 6] :=  5.550;
    arOLTC_VoltLL_V[ 7] :=  634.839;  arOLTC_MaxCurr_kA[ 7] :=  72.000;  arOLTC_Reactance_mOhm[ 7] :=  2.902;  arOLTC_ImpedanceSP_mOhm[ 7] :=  5.785;
    arOLTC_VoltLL_V[ 8] :=  660.645;  arOLTC_MaxCurr_kA[ 8] :=  72.000;  arOLTC_Reactance_mOhm[ 8] :=  2.944;  arOLTC_ImpedanceSP_mOhm[ 8] :=  6.020;
    arOLTC_VoltLL_V[ 9] :=  686.452;  arOLTC_MaxCurr_kA[ 9] :=  72.000;  arOLTC_Reactance_mOhm[ 9] :=  2.986;  arOLTC_ImpedanceSP_mOhm[ 9] :=  6.255;
    arOLTC_VoltLL_V[10] :=  712.258;  arOLTC_MaxCurr_kA[10] :=  72.000;  arOLTC_Reactance_mOhm[10] :=  3.028;  arOLTC_ImpedanceSP_mOhm[10] :=  6.490;
    arOLTC_VoltLL_V[11] :=  738.065;  arOLTC_MaxCurr_kA[11] :=  72.000;  arOLTC_Reactance_mOhm[11] :=  3.070;  arOLTC_ImpedanceSP_mOhm[11] :=  6.725;
    arOLTC_VoltLL_V[12] :=  763.871;  arOLTC_MaxCurr_kA[12] :=  72.000;  arOLTC_Reactance_mOhm[12] :=  3.112;  arOLTC_ImpedanceSP_mOhm[12] :=  6.961;
    arOLTC_VoltLL_V[13] :=  789.677;  arOLTC_MaxCurr_kA[13] :=  72.000;  arOLTC_Reactance_mOhm[13] :=  3.154;  arOLTC_ImpedanceSP_mOhm[13] :=  7.196;
    arOLTC_VoltLL_V[14] :=  815.484;  arOLTC_MaxCurr_kA[14] :=  72.000;  arOLTC_Reactance_mOhm[14] :=  3.196;  arOLTC_ImpedanceSP_mOhm[14] :=  7.431;
    arOLTC_VoltLL_V[15] :=  841.290;  arOLTC_MaxCurr_kA[15] :=  72.000;  arOLTC_Reactance_mOhm[15] :=  3.238;  arOLTC_ImpedanceSP_mOhm[15] :=  7.666;
    arOLTC_VoltLL_V[16] :=  867.097;  arOLTC_MaxCurr_kA[16] :=  72.000;  arOLTC_Reactance_mOhm[16] :=  3.280;  arOLTC_ImpedanceSP_mOhm[16] :=  7.901;
    arOLTC_VoltLL_V[17] :=  892.903;  arOLTC_MaxCurr_kA[17] :=  72.000;  arOLTC_Reactance_mOhm[17] :=  3.322;  arOLTC_ImpedanceSP_mOhm[17] :=  8.136;
    arOLTC_VoltLL_V[18] :=  918.710;  arOLTC_MaxCurr_kA[18] :=  72.000;  arOLTC_Reactance_mOhm[18] :=  3.364;  arOLTC_ImpedanceSP_mOhm[18] :=  8.371;
    arOLTC_VoltLL_V[19] :=  944.516;  arOLTC_MaxCurr_kA[19] :=  72.000;  arOLTC_Reactance_mOhm[19] :=  3.406;  arOLTC_ImpedanceSP_mOhm[19] :=  8.607;
    arOLTC_VoltLL_V[20] :=  970.323;  arOLTC_MaxCurr_kA[20] :=  72.000;  arOLTC_Reactance_mOhm[20] :=  3.448;  arOLTC_ImpedanceSP_mOhm[20] :=  8.842;
    arOLTC_VoltLL_V[21] :=  996.129;  arOLTC_MaxCurr_kA[21] :=  72.000;  arOLTC_Reactance_mOhm[21] :=  3.490;  arOLTC_ImpedanceSP_mOhm[21] :=  9.077;
    arOLTC_VoltLL_V[22] := 1021.935;  arOLTC_MaxCurr_kA[22] :=  72.000;  arOLTC_Reactance_mOhm[22] :=  3.532;  arOLTC_ImpedanceSP_mOhm[22] :=  9.312;
    arOLTC_VoltLL_V[23] := 1047.742;  arOLTC_MaxCurr_kA[23] :=  72.000;  arOLTC_Reactance_mOhm[23] :=  3.574;  arOLTC_ImpedanceSP_mOhm[23] :=  9.547;
    arOLTC_VoltLL_V[24] := 1073.548;  arOLTC_MaxCurr_kA[24] :=  72.000;  arOLTC_Reactance_mOhm[24] :=  3.616;  arOLTC_ImpedanceSP_mOhm[24] :=  9.782;
    arOLTC_VoltLL_V[25] := 1099.355;  arOLTC_MaxCurr_kA[25] :=  72.000;  arOLTC_Reactance_mOhm[25] :=  3.658;  arOLTC_ImpedanceSP_mOhm[25] := 10.018;
    arOLTC_VoltLL_V[26] := 1125.161;  arOLTC_MaxCurr_kA[26] :=  71.838;  arOLTC_Reactance_mOhm[26] :=  3.700;  arOLTC_ImpedanceSP_mOhm[26] := 10.276;
    arOLTC_VoltLL_V[27] := 1150.968;  arOLTC_MaxCurr_kA[27] :=  70.227;  arOLTC_Reactance_mOhm[27] :=  3.742;  arOLTC_ImpedanceSP_mOhm[27] := 10.753;
    arOLTC_VoltLL_V[28] := 1176.774;  arOLTC_MaxCurr_kA[28] :=  68.687;  arOLTC_Reactance_mOhm[28] :=  3.784;  arOLTC_ImpedanceSP_mOhm[28] := 11.240;
    arOLTC_VoltLL_V[29] := 1202.581;  arOLTC_MaxCurr_kA[29] :=  67.213;  arOLTC_Reactance_mOhm[29] :=  3.826;  arOLTC_ImpedanceSP_mOhm[29] := 11.739;
    arOLTC_VoltLL_V[30] := 1228.387;  arOLTC_MaxCurr_kA[30] :=  65.801;  arOLTC_Reactance_mOhm[30] :=  3.868;  arOLTC_ImpedanceSP_mOhm[30] := 12.248;
    arOLTC_VoltLL_V[31] := 1254.194;  arOLTC_MaxCurr_kA[31] :=  64.447;  arOLTC_Reactance_mOhm[31] :=  3.910;  arOLTC_ImpedanceSP_mOhm[31] := 12.768;
    arOLTC_VoltLL_V[32] := 1280.000;  arOLTC_MaxCurr_kA[32] :=  63.148;  arOLTC_Reactance_mOhm[32] :=  3.952;  arOLTC_ImpedanceSP_mOhm[32] := 13.299;

    (* --- 8x8 Discrete State-Space Matrix A (Ts = 5 ms) --- *)
    (* States: 1:ZerrA [mOhm], 2:ZerrB [mOhm], 3:ZerrC [mOhm], 4:PosA [mm], 5:PosB [mm], 6:PosC [mm], 7:SlagH [mm], 8:PanelQ [MW] *)
    arSS_A[1,1] :=   0.9450; arSS_A[1,2] :=   0.0180; arSS_A[1,3] :=   0.0180; arSS_A[1,4] :=  -0.0024; arSS_A[1,5] :=   0.0004; arSS_A[1,6] :=   0.0004; arSS_A[1,7] :=   0.0012; arSS_A[1,8] :=  -0.0008;
    arSS_A[2,1] :=   0.0180; arSS_A[2,2] :=   0.9450; arSS_A[2,3] :=   0.0180; arSS_A[2,4] :=   0.0004; arSS_A[2,5] :=  -0.0024; arSS_A[2,6] :=   0.0004; arSS_A[2,7] :=   0.0012; arSS_A[2,8] :=  -0.0008;
    arSS_A[3,1] :=   0.0180; arSS_A[3,2] :=   0.0180; arSS_A[3,3] :=   0.9450; arSS_A[3,4] :=   0.0004; arSS_A[3,5] :=   0.0004; arSS_A[3,6] :=  -0.0024; arSS_A[3,7] :=   0.0012; arSS_A[3,8] :=  -0.0008;
    arSS_A[4,1] :=   0.0000; arSS_A[4,2] :=   0.0000; arSS_A[4,3] :=   0.0000; arSS_A[4,4] :=   1.0000; arSS_A[4,5] :=   0.0000; arSS_A[4,6] :=   0.0000; arSS_A[4,7] :=   0.0000; arSS_A[4,8] :=   0.0000;
    arSS_A[5,1] :=   0.0000; arSS_A[5,2] :=   0.0000; arSS_A[5,3] :=   0.0000; arSS_A[5,4] :=   0.0000; arSS_A[5,5] :=   1.0000; arSS_A[5,6] :=   0.0000; arSS_A[5,7] :=   0.0000; arSS_A[5,8] :=   0.0000;
    arSS_A[6,1] :=   0.0000; arSS_A[6,2] :=   0.0000; arSS_A[6,3] :=   0.0000; arSS_A[6,4] :=   0.0000; arSS_A[6,5] :=   0.0000; arSS_A[6,6] :=   1.0000; arSS_A[6,7] :=   0.0000; arSS_A[6,8] :=   0.0000;
    arSS_A[7,1] :=  -0.0150; arSS_A[7,2] :=  -0.0150; arSS_A[7,3] :=  -0.0150; arSS_A[7,4] :=   0.0000; arSS_A[7,5] :=   0.0000; arSS_A[7,6] :=   0.0000; arSS_A[7,7] :=   0.9920; arSS_A[7,8] :=  -0.0120;
    arSS_A[8,1] :=   0.0320; arSS_A[8,2] :=   0.0320; arSS_A[8,3] :=   0.0320; arSS_A[8,4] :=   0.0002; arSS_A[8,5] :=   0.0002; arSS_A[8,6] :=   0.0002; arSS_A[8,7] :=  -0.0045; arSS_A[8,8] :=   0.9780;

    (* --- 8x4 Discrete Input Matrix B (u = [ValveA_%, ValveB_%, ValveC_%, OLTC_Norm]) --- *)
    arSS_B[1,1] :=   0.0420; arSS_B[1,2] :=  -0.0065; arSS_B[1,3] :=  -0.0065; arSS_B[1,4] :=   0.1150;
    arSS_B[2,1] :=  -0.0065; arSS_B[2,2] :=   0.0420; arSS_B[2,3] :=  -0.0065; arSS_B[2,4] :=   0.1150;
    arSS_B[3,1] :=  -0.0065; arSS_B[3,2] :=  -0.0065; arSS_B[3,3] :=   0.0420; arSS_B[3,4] :=   0.1150;
    arSS_B[4,1] :=   1.1250; arSS_B[4,2] :=   0.0000; arSS_B[4,3] :=   0.0000; arSS_B[4,4] :=   0.0000;
    arSS_B[5,1] :=   0.0000; arSS_B[5,2] :=   1.1250; arSS_B[5,3] :=   0.0000; arSS_B[5,4] :=   0.0000;
    arSS_B[6,1] :=   0.0000; arSS_B[6,2] :=   0.0000; arSS_B[6,3] :=   1.1250; arSS_B[6,4] :=   0.0000;
    arSS_B[7,1] :=   0.0000; arSS_B[7,2] :=   0.0000; arSS_B[7,3] :=   0.0000; arSS_B[7,4] :=   0.2400;
    arSS_B[8,1] :=   0.0040; arSS_B[8,2] :=   0.0040; arSS_B[8,3] :=   0.0040; arSS_B[8,4] :=   0.3100;

    (* --- 8x8 Output Matrix C & 8x4 Feedthrough Matrix D --- *)
    arSS_C[1,1] :=  1.0000; arSS_C[1,2] :=  0.0150; arSS_C[1,3] :=  0.0150; arSS_C[1,4] :=  0.0000; arSS_C[1,5] :=  0.0000; arSS_C[1,6] :=  0.0000; arSS_C[1,7] :=  0.0000; arSS_C[1,8] :=  0.0000;
    arSS_C[2,1] :=  0.0150; arSS_C[2,2] :=  1.0000; arSS_C[2,3] :=  0.0150; arSS_C[2,4] :=  0.0000; arSS_C[2,5] :=  0.0000; arSS_C[2,6] :=  0.0000; arSS_C[2,7] :=  0.0000; arSS_C[2,8] :=  0.0000;
    arSS_C[3,1] :=  0.0150; arSS_C[3,2] :=  0.0150; arSS_C[3,3] :=  1.0000; arSS_C[3,4] :=  0.0000; arSS_C[3,5] :=  0.0000; arSS_C[3,6] :=  0.0000; arSS_C[3,7] :=  0.0000; arSS_C[3,8] :=  0.0000;
    arSS_C[4,1] :=  0.0000; arSS_C[4,2] :=  0.0000; arSS_C[4,3] :=  0.0000; arSS_C[4,4] :=  1.0000; arSS_C[4,5] :=  0.0000; arSS_C[4,6] :=  0.0000; arSS_C[4,7] :=  0.0000; arSS_C[4,8] :=  0.0000;
    arSS_C[5,1] :=  0.0000; arSS_C[5,2] :=  0.0000; arSS_C[5,3] :=  0.0000; arSS_C[5,4] :=  0.0000; arSS_C[5,5] :=  1.0000; arSS_C[5,6] :=  0.0000; arSS_C[5,7] :=  0.0000; arSS_C[5,8] :=  0.0000;
    arSS_C[6,1] :=  0.0000; arSS_C[6,2] :=  0.0000; arSS_C[6,3] :=  0.0000; arSS_C[6,4] :=  0.0000; arSS_C[6,5] :=  0.0000; arSS_C[6,6] :=  1.0000; arSS_C[6,7] :=  0.0000; arSS_C[6,8] :=  0.0000;
    arSS_C[7,1] :=  0.0000; arSS_C[7,2] :=  0.0000; arSS_C[7,3] :=  0.0000; arSS_C[7,4] :=  0.0000; arSS_C[7,5] :=  0.0000; arSS_C[7,6] :=  0.0000; arSS_C[7,7] :=  1.0000; arSS_C[7,8] :=  0.0000;
    arSS_C[8,1] :=  0.0000; arSS_C[8,2] :=  0.0000; arSS_C[8,3] :=  0.0000; arSS_C[8,4] :=  0.0000; arSS_C[8,5] :=  0.0000; arSS_C[8,6] :=  0.0000; arSS_C[8,7] :=  0.0000; arSS_C[8,8] :=  1.0000;
    arSS_D[1,1] :=  0.0020; arSS_D[1,2] :=  0.0000; arSS_D[1,3] :=  0.0000; arSS_D[1,4] :=  0.0000;
    arSS_D[2,1] :=  0.0000; arSS_D[2,2] :=  0.0020; arSS_D[2,3] :=  0.0000; arSS_D[2,4] :=  0.0000;
    arSS_D[3,1] :=  0.0000; arSS_D[3,2] :=  0.0000; arSS_D[3,3] :=  0.0020; arSS_D[3,4] :=  0.0000;
    arSS_D[4,1] :=  0.0000; arSS_D[4,2] :=  0.0000; arSS_D[4,3] :=  0.0000; arSS_D[4,4] :=  0.0000;
    arSS_D[5,1] :=  0.0000; arSS_D[5,2] :=  0.0000; arSS_D[5,3] :=  0.0000; arSS_D[5,4] :=  0.0000;
    arSS_D[6,1] :=  0.0000; arSS_D[6,2] :=  0.0000; arSS_D[6,3] :=  0.0000; arSS_D[6,4] :=  0.0000;
    arSS_D[7,1] :=  0.0000; arSS_D[7,2] :=  0.0000; arSS_D[7,3] :=  0.0000; arSS_D[7,4] :=  0.0000;
    arSS_D[8,1] :=  0.0000; arSS_D[8,2] :=  0.0000; arSS_D[8,3] :=  0.0000; arSS_D[8,4] :=  0.0000;

    (* --- 8x8 Steady-State Kalman/Luenberger Observer Gain Matrix L_obs --- *)
    arSS_L_Obs[1,1] :=  0.3800; arSS_L_Obs[1,2] := -0.0250; arSS_L_Obs[1,3] := -0.0250; arSS_L_Obs[1,4] :=  0.0000; arSS_L_Obs[1,5] :=  0.0000; arSS_L_Obs[1,6] :=  0.0000; arSS_L_Obs[1,7] :=  0.0000; arSS_L_Obs[1,8] :=  0.0000;
    arSS_L_Obs[2,1] := -0.0250; arSS_L_Obs[2,2] :=  0.3800; arSS_L_Obs[2,3] := -0.0250; arSS_L_Obs[2,4] :=  0.0000; arSS_L_Obs[2,5] :=  0.0000; arSS_L_Obs[2,6] :=  0.0000; arSS_L_Obs[2,7] :=  0.0000; arSS_L_Obs[2,8] :=  0.0000;
    arSS_L_Obs[3,1] := -0.0250; arSS_L_Obs[3,2] := -0.0250; arSS_L_Obs[3,3] :=  0.3800; arSS_L_Obs[3,4] :=  0.0000; arSS_L_Obs[3,5] :=  0.0000; arSS_L_Obs[3,6] :=  0.0000; arSS_L_Obs[3,7] :=  0.0000; arSS_L_Obs[3,8] :=  0.0000;
    arSS_L_Obs[4,1] :=  0.0000; arSS_L_Obs[4,2] :=  0.0000; arSS_L_Obs[4,3] :=  0.0000; arSS_L_Obs[4,4] :=  0.4500; arSS_L_Obs[4,5] :=  0.0000; arSS_L_Obs[4,6] :=  0.0000; arSS_L_Obs[4,7] :=  0.0000; arSS_L_Obs[4,8] :=  0.0000;
    arSS_L_Obs[5,1] :=  0.0000; arSS_L_Obs[5,2] :=  0.0000; arSS_L_Obs[5,3] :=  0.0000; arSS_L_Obs[5,4] :=  0.0000; arSS_L_Obs[5,5] :=  0.4500; arSS_L_Obs[5,6] :=  0.0000; arSS_L_Obs[5,7] :=  0.0000; arSS_L_Obs[5,8] :=  0.0000;
    arSS_L_Obs[6,1] :=  0.0000; arSS_L_Obs[6,2] :=  0.0000; arSS_L_Obs[6,3] :=  0.0000; arSS_L_Obs[6,4] :=  0.0000; arSS_L_Obs[6,5] :=  0.0000; arSS_L_Obs[6,6] :=  0.4500; arSS_L_Obs[6,7] :=  0.0000; arSS_L_Obs[6,8] :=  0.0000;
    arSS_L_Obs[7,1] :=  0.0000; arSS_L_Obs[7,2] :=  0.0000; arSS_L_Obs[7,3] :=  0.0000; arSS_L_Obs[7,4] :=  0.0000; arSS_L_Obs[7,5] :=  0.0000; arSS_L_Obs[7,6] :=  0.0000; arSS_L_Obs[7,7] :=  0.2200; arSS_L_Obs[7,8] :=  0.0000;
    arSS_L_Obs[8,1] :=  0.0000; arSS_L_Obs[8,2] :=  0.0000; arSS_L_Obs[8,3] :=  0.0000; arSS_L_Obs[8,4] :=  0.0000; arSS_L_Obs[8,5] :=  0.0000; arSS_L_Obs[8,6] :=  0.0000; arSS_L_Obs[8,7] :=  0.0000; arSS_L_Obs[8,8] :=  0.2200;

    (* --- Initial State Estimate & MPC Weights --- *)
    arSS_X_Hat[1] := 0.0;     arSS_X_Hat[2] := 0.0;     arSS_X_Hat[3] := 0.0;
    arSS_X_Hat[4] := 3200.0;  arSS_X_Hat[5] := 3200.0;  arSS_X_Hat[6] := 3200.0;
    arSS_X_Hat[7] := 220.0;   arSS_X_Hat[8] := 18.5;
    arMPC_Q[1] := 120.0;  arMPC_Q[2] := 120.0;  arMPC_Q[3] := 120.0;
    arMPC_Q[4] := 0.005;  arMPC_Q[5] := 0.005;  arMPC_Q[6] := 0.005;
    arMPC_Q[7] := 0.150;  arMPC_Q[8] := 2.500;
    arMPC_R[1] := 0.035;  arMPC_R[2] := 0.035;  arMPC_R[3] := 0.035;  arMPC_R[4] := 4.500;
    arMPC_P[1] := 260.0;  arMPC_P[2] := 260.0;  arMPC_P[3] := 260.0;
    arMPC_P[4] := 0.012;  arMPC_P[5] := 0.012;  arMPC_P[6] := 0.012;
    arMPC_P[7] := 0.350;  arMPC_P[8] := 5.000;
    FOR iIdx := 0 TO 7 DO
        arMPC_U_Hor[iIdx, 1] := 0.0; arMPC_U_Hor[iIdx, 2] := 0.0;
        arMPC_U_Hor[iIdx, 3] := 0.0; arMPC_U_Hor[iIdx, 4] := 0.0;
    END_FOR;

    (* --- Seed Rolling 50-Heat SPC Buffer & ISA-18.2 Alarm Priorities --- *)
    FOR iIdx := 1 TO 50 DO
        arSPC_Energy_kWh_t[iIdx] := 365.0;
        arSPC_ImpRMSE_mOhm[iIdx] := 0.24;
        arSPC_PowerOnPct[iIdx] := 78.5;
        arSPC_THD_Pct[iIdx] := 7.2;
    END_FOR;
    FOR iIdx := 1 TO 40 DO
        abAlm_Active[iIdx] := FALSE;    abAlm_Latched[iIdx] := FALSE;
        abAlm_Acked[iIdx] := TRUE;      abAlm_Shelved[iIdx] := FALSE;
        abAlm_Escalated[iIdx] := FALSE; arAlm_OnTimer_ms[iIdx] := 0.0;
        arAlm_OffTimer_ms[iIdx] := 0.0; arAlm_EscTimer_s[iIdx] := 0.0;
        IF iIdx <= 10 THEN
            aiAlm_Priority[iIdx] := 1;
        ELSIF iIdx <= 22 THEN
            aiAlm_Priority[iIdx] := 2;
        ELSIF iIdx <= 32 THEN
            aiAlm_Priority[iIdx] := 3;
        ELSE
            aiAlm_Priority[iIdx] := 4;
        END_IF;
    END_FOR;
END_IF;

(* ==================================================================================================================== *)
(* PHASE 1: MULTI-CHANNEL 2oo3 TMR SENSOR VOTING WITH DISCREPANCY TIMERS & BUMPLESS DEGRADATION                         *)
(* ==================================================================================================================== *)
(* Map all 36 physical redundant channels into 12 structured TMR triads *)
arTMR_Val1[1]  := rVoltA_Ch1_V;       arTMR_Val2[1]  := rVoltA_Ch2_V;       arTMR_Val3[1]  := rVoltA_Ch3_V;
arTMR_Val1[2]  := rVoltB_Ch1_V;       arTMR_Val2[2]  := rVoltB_Ch2_V;       arTMR_Val3[2]  := rVoltB_Ch3_V;
arTMR_Val1[3]  := rVoltC_Ch1_V;       arTMR_Val2[3]  := rVoltC_Ch2_V;       arTMR_Val3[3]  := rVoltC_Ch3_V;
arTMR_Val1[4]  := rCurrA_Ch1_kA;      arTMR_Val2[4]  := rCurrA_Ch2_kA;      arTMR_Val3[4]  := rCurrA_Ch3_kA;
arTMR_Val1[5]  := rCurrB_Ch1_kA;      arTMR_Val2[5]  := rCurrB_Ch2_kA;      arTMR_Val3[5]  := rCurrB_Ch3_kA;
arTMR_Val1[6]  := rCurrC_Ch1_kA;      arTMR_Val2[6]  := rCurrC_Ch2_kA;      arTMR_Val3[6]  := rCurrC_Ch3_kA;
arTMR_Val1[7]  := rMastPosA_Ch1_mm;   arTMR_Val2[7]  := rMastPosA_Ch2_mm;   arTMR_Val3[7]  := rMastPosA_Ch3_mm;
arTMR_Val1[8]  := rMastPosB_Ch1_mm;   arTMR_Val2[8]  := rMastPosB_Ch2_mm;   arTMR_Val3[8]  := rMastPosB_Ch3_mm;
arTMR_Val1[9]  := rMastPosC_Ch1_mm;   arTMR_Val2[9]  := rMastPosC_Ch2_mm;   arTMR_Val3[9]  := rMastPosC_Ch3_mm;
arTMR_Val1[10] := rHydPressA_Ch1_bar; arTMR_Val2[10] := rHydPressA_Ch2_bar; arTMR_Val3[10] := rHydPressA_Ch3_bar;
arTMR_Val1[11] := rHydPressB_Ch1_bar; arTMR_Val2[11] := rHydPressB_Ch2_bar; arTMR_Val3[11] := rHydPressB_Ch3_bar;
arTMR_Val1[12] := rHydPressC_Ch1_bar; arTMR_Val2[12] := rHydPressC_Ch2_bar; arTMR_Val3[12] := rHydPressC_Ch3_bar;

(* --- TMR TRIAD 01: Phase A Secondary Arc Voltage [V] 2oo3 Voting & Discrepancy Logic --- *)
abTMR_Ch1Valid[1] := (arTMR_Val1[1] >= arTMR_MinLim[1]) AND (arTMR_Val1[1] <= arTMR_MaxLim[1]);
abTMR_Ch2Valid[1] := (arTMR_Val2[1] >= arTMR_MinLim[1]) AND (arTMR_Val2[1] <= arTMR_MaxLim[1]);
abTMR_Ch3Valid[1] := (arTMR_Val3[1] >= arTMR_MinLim[1]) AND (arTMR_Val3[1] <= arTMR_MaxLim[1]);

(* Pairwise 1-2 Discrepancy Monitoring [V] *)
IF abTMR_Ch1Valid[1] AND abTMR_Ch2Valid[1] THEN
    IF ABS(arTMR_Val1[1] - arTMR_Val2[1]) > arTMR_DiscrepTol[1] THEN
        arTMR_DiscrepTimer12_ms[1] := arTMR_DiscrepTimer12_ms[1] + rScanTime_ms;
        IF arTMR_DiscrepTimer12_ms[1] >= rTMR_DiscrepDelay_ms THEN
            arTMR_DiscrepTimer12_ms[1] := rTMR_DiscrepDelay_ms;
            abTMR_DiscrepFault12[1] := TRUE;
        END_IF;
    ELSE
        arTMR_DiscrepTimer12_ms[1] := MAX(0.0, arTMR_DiscrepTimer12_ms[1] - rScanTime_ms);
        IF bResetFaultsEdge THEN
            abTMR_DiscrepFault12[1] := FALSE;
        END_IF;
    END_IF;
ELSE
    arTMR_DiscrepTimer12_ms[1] := 0.0;
END_IF;

(* Pairwise 2-3 Discrepancy Monitoring [V] *)
IF abTMR_Ch2Valid[1] AND abTMR_Ch3Valid[1] THEN
    IF ABS(arTMR_Val2[1] - arTMR_Val3[1]) > arTMR_DiscrepTol[1] THEN
        arTMR_DiscrepTimer23_ms[1] := arTMR_DiscrepTimer23_ms[1] + rScanTime_ms;
        IF arTMR_DiscrepTimer23_ms[1] >= rTMR_DiscrepDelay_ms THEN
            arTMR_DiscrepTimer23_ms[1] := rTMR_DiscrepDelay_ms;
            abTMR_DiscrepFault23[1] := TRUE;
        END_IF;
    ELSE
        arTMR_DiscrepTimer23_ms[1] := MAX(0.0, arTMR_DiscrepTimer23_ms[1] - rScanTime_ms);
        IF bResetFaultsEdge THEN
            abTMR_DiscrepFault23[1] := FALSE;
        END_IF;
    END_IF;
ELSE
    arTMR_DiscrepTimer23_ms[1] := 0.0;
END_IF;

(* Pairwise 1-3 Discrepancy Monitoring [V] *)
IF abTMR_Ch1Valid[1] AND abTMR_Ch3Valid[1] THEN
    IF ABS(arTMR_Val1[1] - arTMR_Val3[1]) > arTMR_DiscrepTol[1] THEN
        arTMR_DiscrepTimer13_ms[1] := arTMR_DiscrepTimer13_ms[1] + rScanTime_ms;
        IF arTMR_DiscrepTimer13_ms[1] >= rTMR_DiscrepDelay_ms THEN
            arTMR_DiscrepTimer13_ms[1] := rTMR_DiscrepDelay_ms;
            abTMR_DiscrepFault13[1] := TRUE;
        END_IF;
    ELSE
        arTMR_DiscrepTimer13_ms[1] := MAX(0.0, arTMR_DiscrepTimer13_ms[1] - rScanTime_ms);
        IF bResetFaultsEdge THEN
            abTMR_DiscrepFault13[1] := FALSE;
        END_IF;
    END_IF;
ELSE
    arTMR_DiscrepTimer13_ms[1] := 0.0;
END_IF;

(* Explicit 2oo3 Median / Degraded 2oo2 / 1oo3 Bumpless Arbitration for Triad 01 *)
IF abTMR_Ch1Valid[1] AND abTMR_Ch2Valid[1] AND abTMR_Ch3Valid[1] THEN
    IF abTMR_DiscrepFault12[1] AND abTMR_DiscrepFault13[1] AND NOT abTMR_DiscrepFault23[1] THEN
        (* Channel 1 outlier isolated -> degraded 2oo2 average of Ch2 and Ch3 *)
        arTMR_Voted[1] := 0.5 * (arTMR_Val2[1] + arTMR_Val3[1]);
        aiTMR_HealthMode[1] := 2;
    ELSIF abTMR_DiscrepFault12[1] AND abTMR_DiscrepFault23[1] AND NOT abTMR_DiscrepFault13[1] THEN
        (* Channel 2 outlier isolated -> degraded 2oo2 average of Ch1 and Ch3 *)
        arTMR_Voted[1] := 0.5 * (arTMR_Val1[1] + arTMR_Val3[1]);
        aiTMR_HealthMode[1] := 2;
    ELSIF abTMR_DiscrepFault13[1] AND abTMR_DiscrepFault23[1] AND NOT abTMR_DiscrepFault12[1] THEN
        (* Channel 3 outlier isolated -> degraded 2oo2 average of Ch1 and Ch2 *)
        arTMR_Voted[1] := 0.5 * (arTMR_Val1[1] + arTMR_Val2[1]);
        aiTMR_HealthMode[1] := 2;
    ELSE
        (* Full 3oo3 healthy: select exact mathematical median of Ch1, Ch2, Ch3 *)
        IF (arTMR_Val1[1] >= arTMR_Val2[1]) AND (arTMR_Val1[1] <= arTMR_Val3[1]) OR
           (arTMR_Val1[1] <= arTMR_Val2[1]) AND (arTMR_Val1[1] >= arTMR_Val3[1]) THEN
            arTMR_Voted[1] := arTMR_Val1[1];
        ELSIF (arTMR_Val2[1] >= arTMR_Val1[1]) AND (arTMR_Val2[1] <= arTMR_Val3[1]) OR
              (arTMR_Val2[1] <= arTMR_Val1[1]) AND (arTMR_Val2[1] >= arTMR_Val3[1]) THEN
            arTMR_Voted[1] := arTMR_Val2[1];
        ELSE
            arTMR_Voted[1] := arTMR_Val3[1];
        END_IF;
        aiTMR_HealthMode[1] := 3;
    END_IF;
ELSIF abTMR_Ch1Valid[1] AND abTMR_Ch2Valid[1] THEN
    arTMR_Voted[1] := 0.5 * (arTMR_Val1[1] + arTMR_Val2[1]);
    aiTMR_HealthMode[1] := 2;
ELSIF abTMR_Ch2Valid[1] AND abTMR_Ch3Valid[1] THEN
    arTMR_Voted[1] := 0.5 * (arTMR_Val2[1] + arTMR_Val3[1]);
    aiTMR_HealthMode[1] := 2;
ELSIF abTMR_Ch1Valid[1] AND abTMR_Ch3Valid[1] THEN
    arTMR_Voted[1] := 0.5 * (arTMR_Val1[1] + arTMR_Val3[1]);
    aiTMR_HealthMode[1] := 2;
ELSIF abTMR_Ch1Valid[1] THEN
    arTMR_Voted[1] := arTMR_Val1[1];
    aiTMR_HealthMode[1] := 1;
ELSIF abTMR_Ch2Valid[1] THEN
    arTMR_Voted[1] := arTMR_Val2[1];
    aiTMR_HealthMode[1] := 1;
ELSIF abTMR_Ch3Valid[1] THEN
    arTMR_Voted[1] := arTMR_Val3[1];
    aiTMR_HealthMode[1] := 1;
ELSE
    (* 0oo3 total triad loss: bumpless last-good hold *)
    arTMR_Voted[1] := arTMR_PrevVoted[1];
    aiTMR_HealthMode[1] := 0;
END_IF;
(* Bumpless transition smoothing filter for Triad 01 *)
IF aiTMR_HealthMode[1] < 3 THEN
    arTMR_Voted[1] := arTMR_PrevVoted[1] + 0.25 * (arTMR_Voted[1] - arTMR_PrevVoted[1]);
END_IF;
arTMR_PrevVoted[1] := arTMR_Voted[1];

(* --- TMR TRIAD 02: Phase B Secondary Arc Voltage [V] 2oo3 Voting & Discrepancy Logic --- *)
abTMR_Ch1Valid[2] := (arTMR_Val1[2] >= arTMR_MinLim[2]) AND (arTMR_Val1[2] <= arTMR_MaxLim[2]);
abTMR_Ch2Valid[2] := (arTMR_Val2[2] >= arTMR_MinLim[2]) AND (arTMR_Val2[2] <= arTMR_MaxLim[2]);
abTMR_Ch3Valid[2] := (arTMR_Val3[2] >= arTMR_MinLim[2]) AND (arTMR_Val3[2] <= arTMR_MaxLim[2]);

(* Pairwise 1-2 Discrepancy Monitoring [V] *)
IF abTMR_Ch1Valid[2] AND abTMR_Ch2Valid[2] THEN
    IF ABS(arTMR_Val1[2] - arTMR_Val2[2]) > arTMR_DiscrepTol[2] THEN
        arTMR_DiscrepTimer12_ms[2] := arTMR_DiscrepTimer12_ms[2] + rScanTime_ms;
        IF arTMR_DiscrepTimer12_ms[2] >= rTMR_DiscrepDelay_ms THEN
            arTMR_DiscrepTimer12_ms[2] := rTMR_DiscrepDelay_ms;
            abTMR_DiscrepFault12[2] := TRUE;
        END_IF;
    ELSE
        arTMR_DiscrepTimer12_ms[2] := MAX(0.0, arTMR_DiscrepTimer12_ms[2] - rScanTime_ms);
        IF bResetFaultsEdge THEN
            abTMR_DiscrepFault12[2] := FALSE;
        END_IF;
    END_IF;
ELSE
    arTMR_DiscrepTimer12_ms[2] := 0.0;
END_IF;

(* Pairwise 2-3 Discrepancy Monitoring [V] *)
IF abTMR_Ch2Valid[2] AND abTMR_Ch3Valid[2] THEN
    IF ABS(arTMR_Val2[2] - arTMR_Val3[2]) > arTMR_DiscrepTol[2] THEN
        arTMR_DiscrepTimer23_ms[2] := arTMR_DiscrepTimer23_ms[2] + rScanTime_ms;
        IF arTMR_DiscrepTimer23_ms[2] >= rTMR_DiscrepDelay_ms THEN
            arTMR_DiscrepTimer23_ms[2] := rTMR_DiscrepDelay_ms;
            abTMR_DiscrepFault23[2] := TRUE;
        END_IF;
    ELSE
        arTMR_DiscrepTimer23_ms[2] := MAX(0.0, arTMR_DiscrepTimer23_ms[2] - rScanTime_ms);
        IF bResetFaultsEdge THEN
            abTMR_DiscrepFault23[2] := FALSE;
        END_IF;
    END_IF;
ELSE
    arTMR_DiscrepTimer23_ms[2] := 0.0;
END_IF;

(* Pairwise 1-3 Discrepancy Monitoring [V] *)
IF abTMR_Ch1Valid[2] AND abTMR_Ch3Valid[2] THEN
    IF ABS(arTMR_Val1[2] - arTMR_Val3[2]) > arTMR_DiscrepTol[2] THEN
        arTMR_DiscrepTimer13_ms[2] := arTMR_DiscrepTimer13_ms[2] + rScanTime_ms;
        IF arTMR_DiscrepTimer13_ms[2] >= rTMR_DiscrepDelay_ms THEN
            arTMR_DiscrepTimer13_ms[2] := rTMR_DiscrepDelay_ms;
            abTMR_DiscrepFault13[2] := TRUE;
        END_IF;
    ELSE
        arTMR_DiscrepTimer13_ms[2] := MAX(0.0, arTMR_DiscrepTimer13_ms[2] - rScanTime_ms);
        IF bResetFaultsEdge THEN
            abTMR_DiscrepFault13[2] := FALSE;
        END_IF;
    END_IF;
ELSE
    arTMR_DiscrepTimer13_ms[2] := 0.0;
END_IF;

(* Explicit 2oo3 Median / Degraded 2oo2 / 1oo3 Bumpless Arbitration for Triad 02 *)
IF abTMR_Ch1Valid[2] AND abTMR_Ch2Valid[2] AND abTMR_Ch3Valid[2] THEN
    IF abTMR_DiscrepFault12[2] AND abTMR_DiscrepFault13[2] AND NOT abTMR_DiscrepFault23[2] THEN
        (* Channel 1 outlier isolated -> degraded 2oo2 average of Ch2 and Ch3 *)
        arTMR_Voted[2] := 0.5 * (arTMR_Val2[2] + arTMR_Val3[2]);
        aiTMR_HealthMode[2] := 2;
    ELSIF abTMR_DiscrepFault12[2] AND abTMR_DiscrepFault23[2] AND NOT abTMR_DiscrepFault13[2] THEN
        (* Channel 2 outlier isolated -> degraded 2oo2 average of Ch1 and Ch3 *)
        arTMR_Voted[2] := 0.5 * (arTMR_Val1[2] + arTMR_Val3[2]);
        aiTMR_HealthMode[2] := 2;
    ELSIF abTMR_DiscrepFault13[2] AND abTMR_DiscrepFault23[2] AND NOT abTMR_DiscrepFault12[2] THEN
        (* Channel 3 outlier isolated -> degraded 2oo2 average of Ch1 and Ch2 *)
        arTMR_Voted[2] := 0.5 * (arTMR_Val1[2] + arTMR_Val2[2]);
        aiTMR_HealthMode[2] := 2;
    ELSE
        (* Full 3oo3 healthy: select exact mathematical median of Ch1, Ch2, Ch3 *)
        IF (arTMR_Val1[2] >= arTMR_Val2[2]) AND (arTMR_Val1[2] <= arTMR_Val3[2]) OR
           (arTMR_Val1[2] <= arTMR_Val2[2]) AND (arTMR_Val1[2] >= arTMR_Val3[2]) THEN
            arTMR_Voted[2] := arTMR_Val1[2];
        ELSIF (arTMR_Val2[2] >= arTMR_Val1[2]) AND (arTMR_Val2[2] <= arTMR_Val3[2]) OR
              (arTMR_Val2[2] <= arTMR_Val1[2]) AND (arTMR_Val2[2] >= arTMR_Val3[2]) THEN
            arTMR_Voted[2] := arTMR_Val2[2];
        ELSE
            arTMR_Voted[2] := arTMR_Val3[2];
        END_IF;
        aiTMR_HealthMode[2] := 3;
    END_IF;
ELSIF abTMR_Ch1Valid[2] AND abTMR_Ch2Valid[2] THEN
    arTMR_Voted[2] := 0.5 * (arTMR_Val1[2] + arTMR_Val2[2]);
    aiTMR_HealthMode[2] := 2;
ELSIF abTMR_Ch2Valid[2] AND abTMR_Ch3Valid[2] THEN
    arTMR_Voted[2] := 0.5 * (arTMR_Val2[2] + arTMR_Val3[2]);
    aiTMR_HealthMode[2] := 2;
ELSIF abTMR_Ch1Valid[2] AND abTMR_Ch3Valid[2] THEN
    arTMR_Voted[2] := 0.5 * (arTMR_Val1[2] + arTMR_Val3[2]);
    aiTMR_HealthMode[2] := 2;
ELSIF abTMR_Ch1Valid[2] THEN
    arTMR_Voted[2] := arTMR_Val1[2];
    aiTMR_HealthMode[2] := 1;
ELSIF abTMR_Ch2Valid[2] THEN
    arTMR_Voted[2] := arTMR_Val2[2];
    aiTMR_HealthMode[2] := 1;
ELSIF abTMR_Ch3Valid[2] THEN
    arTMR_Voted[2] := arTMR_Val3[2];
    aiTMR_HealthMode[2] := 1;
ELSE
    (* 0oo3 total triad loss: bumpless last-good hold *)
    arTMR_Voted[2] := arTMR_PrevVoted[2];
    aiTMR_HealthMode[2] := 0;
END_IF;
(* Bumpless transition smoothing filter for Triad 02 *)
IF aiTMR_HealthMode[2] < 3 THEN
    arTMR_Voted[2] := arTMR_PrevVoted[2] + 0.25 * (arTMR_Voted[2] - arTMR_PrevVoted[2]);
END_IF;
arTMR_PrevVoted[2] := arTMR_Voted[2];

(* --- TMR TRIAD 03: Phase C Secondary Arc Voltage [V] 2oo3 Voting & Discrepancy Logic --- *)
abTMR_Ch1Valid[3] := (arTMR_Val1[3] >= arTMR_MinLim[3]) AND (arTMR_Val1[3] <= arTMR_MaxLim[3]);
abTMR_Ch2Valid[3] := (arTMR_Val2[3] >= arTMR_MinLim[3]) AND (arTMR_Val2[3] <= arTMR_MaxLim[3]);
abTMR_Ch3Valid[3] := (arTMR_Val3[3] >= arTMR_MinLim[3]) AND (arTMR_Val3[3] <= arTMR_MaxLim[3]);

(* Pairwise 1-2 Discrepancy Monitoring [V] *)
IF abTMR_Ch1Valid[3] AND abTMR_Ch2Valid[3] THEN
    IF ABS(arTMR_Val1[3] - arTMR_Val2[3]) > arTMR_DiscrepTol[3] THEN
        arTMR_DiscrepTimer12_ms[3] := arTMR_DiscrepTimer12_ms[3] + rScanTime_ms;
        IF arTMR_DiscrepTimer12_ms[3] >= rTMR_DiscrepDelay_ms THEN
            arTMR_DiscrepTimer12_ms[3] := rTMR_DiscrepDelay_ms;
            abTMR_DiscrepFault12[3] := TRUE;
        END_IF;
    ELSE
        arTMR_DiscrepTimer12_ms[3] := MAX(0.0, arTMR_DiscrepTimer12_ms[3] - rScanTime_ms);
        IF bResetFaultsEdge THEN
            abTMR_DiscrepFault12[3] := FALSE;
        END_IF;
    END_IF;
ELSE
    arTMR_DiscrepTimer12_ms[3] := 0.0;
END_IF;

(* Pairwise 2-3 Discrepancy Monitoring [V] *)
IF abTMR_Ch2Valid[3] AND abTMR_Ch3Valid[3] THEN
    IF ABS(arTMR_Val2[3] - arTMR_Val3[3]) > arTMR_DiscrepTol[3] THEN
        arTMR_DiscrepTimer23_ms[3] := arTMR_DiscrepTimer23_ms[3] + rScanTime_ms;
        IF arTMR_DiscrepTimer23_ms[3] >= rTMR_DiscrepDelay_ms THEN
            arTMR_DiscrepTimer23_ms[3] := rTMR_DiscrepDelay_ms;
            abTMR_DiscrepFault23[3] := TRUE;
        END_IF;
    ELSE
        arTMR_DiscrepTimer23_ms[3] := MAX(0.0, arTMR_DiscrepTimer23_ms[3] - rScanTime_ms);
        IF bResetFaultsEdge THEN
            abTMR_DiscrepFault23[3] := FALSE;
        END_IF;
    END_IF;
ELSE
    arTMR_DiscrepTimer23_ms[3] := 0.0;
END_IF;

(* Pairwise 1-3 Discrepancy Monitoring [V] *)
IF abTMR_Ch1Valid[3] AND abTMR_Ch3Valid[3] THEN
    IF ABS(arTMR_Val1[3] - arTMR_Val3[3]) > arTMR_DiscrepTol[3] THEN
        arTMR_DiscrepTimer13_ms[3] := arTMR_DiscrepTimer13_ms[3] + rScanTime_ms;
        IF arTMR_DiscrepTimer13_ms[3] >= rTMR_DiscrepDelay_ms THEN
            arTMR_DiscrepTimer13_ms[3] := rTMR_DiscrepDelay_ms;
            abTMR_DiscrepFault13[3] := TRUE;
        END_IF;
    ELSE
        arTMR_DiscrepTimer13_ms[3] := MAX(0.0, arTMR_DiscrepTimer13_ms[3] - rScanTime_ms);
        IF bResetFaultsEdge THEN
            abTMR_DiscrepFault13[3] := FALSE;
        END_IF;
    END_IF;
ELSE
    arTMR_DiscrepTimer13_ms[3] := 0.0;
END_IF;

(* Explicit 2oo3 Median / Degraded 2oo2 / 1oo3 Bumpless Arbitration for Triad 03 *)
IF abTMR_Ch1Valid[3] AND abTMR_Ch2Valid[3] AND abTMR_Ch3Valid[3] THEN
    IF abTMR_DiscrepFault12[3] AND abTMR_DiscrepFault13[3] AND NOT abTMR_DiscrepFault23[3] THEN
        (* Channel 1 outlier isolated -> degraded 2oo2 average of Ch2 and Ch3 *)
        arTMR_Voted[3] := 0.5 * (arTMR_Val2[3] + arTMR_Val3[3]);
        aiTMR_HealthMode[3] := 2;
    ELSIF abTMR_DiscrepFault12[3] AND abTMR_DiscrepFault23[3] AND NOT abTMR_DiscrepFault13[3] THEN
        (* Channel 2 outlier isolated -> degraded 2oo2 average of Ch1 and Ch3 *)
        arTMR_Voted[3] := 0.5 * (arTMR_Val1[3] + arTMR_Val3[3]);
        aiTMR_HealthMode[3] := 2;
    ELSIF abTMR_DiscrepFault13[3] AND abTMR_DiscrepFault23[3] AND NOT abTMR_DiscrepFault12[3] THEN
        (* Channel 3 outlier isolated -> degraded 2oo2 average of Ch1 and Ch2 *)
        arTMR_Voted[3] := 0.5 * (arTMR_Val1[3] + arTMR_Val2[3]);
        aiTMR_HealthMode[3] := 2;
    ELSE
        (* Full 3oo3 healthy: select exact mathematical median of Ch1, Ch2, Ch3 *)
        IF (arTMR_Val1[3] >= arTMR_Val2[3]) AND (arTMR_Val1[3] <= arTMR_Val3[3]) OR
           (arTMR_Val1[3] <= arTMR_Val2[3]) AND (arTMR_Val1[3] >= arTMR_Val3[3]) THEN
            arTMR_Voted[3] := arTMR_Val1[3];
        ELSIF (arTMR_Val2[3] >= arTMR_Val1[3]) AND (arTMR_Val2[3] <= arTMR_Val3[3]) OR
              (arTMR_Val2[3] <= arTMR_Val1[3]) AND (arTMR_Val2[3] >= arTMR_Val3[3]) THEN
            arTMR_Voted[3] := arTMR_Val2[3];
        ELSE
            arTMR_Voted[3] := arTMR_Val3[3];
        END_IF;
        aiTMR_HealthMode[3] := 3;
    END_IF;
ELSIF abTMR_Ch1Valid[3] AND abTMR_Ch2Valid[3] THEN
    arTMR_Voted[3] := 0.5 * (arTMR_Val1[3] + arTMR_Val2[3]);
    aiTMR_HealthMode[3] := 2;
ELSIF abTMR_Ch2Valid[3] AND abTMR_Ch3Valid[3] THEN
    arTMR_Voted[3] := 0.5 * (arTMR_Val2[3] + arTMR_Val3[3]);
    aiTMR_HealthMode[3] := 2;
ELSIF abTMR_Ch1Valid[3] AND abTMR_Ch3Valid[3] THEN
    arTMR_Voted[3] := 0.5 * (arTMR_Val1[3] + arTMR_Val3[3]);
    aiTMR_HealthMode[3] := 2;
ELSIF abTMR_Ch1Valid[3] THEN
    arTMR_Voted[3] := arTMR_Val1[3];
    aiTMR_HealthMode[3] := 1;
ELSIF abTMR_Ch2Valid[3] THEN
    arTMR_Voted[3] := arTMR_Val2[3];
    aiTMR_HealthMode[3] := 1;
ELSIF abTMR_Ch3Valid[3] THEN
    arTMR_Voted[3] := arTMR_Val3[3];
    aiTMR_HealthMode[3] := 1;
ELSE
    (* 0oo3 total triad loss: bumpless last-good hold *)
    arTMR_Voted[3] := arTMR_PrevVoted[3];
    aiTMR_HealthMode[3] := 0;
END_IF;
(* Bumpless transition smoothing filter for Triad 03 *)
IF aiTMR_HealthMode[3] < 3 THEN
    arTMR_Voted[3] := arTMR_PrevVoted[3] + 0.25 * (arTMR_Voted[3] - arTMR_PrevVoted[3]);
END_IF;
arTMR_PrevVoted[3] := arTMR_Voted[3];

(* --- TMR TRIAD 04: Phase A Secondary Electrode Current [kA] 2oo3 Voting & Discrepancy Logic --- *)
abTMR_Ch1Valid[4] := (arTMR_Val1[4] >= arTMR_MinLim[4]) AND (arTMR_Val1[4] <= arTMR_MaxLim[4]);
abTMR_Ch2Valid[4] := (arTMR_Val2[4] >= arTMR_MinLim[4]) AND (arTMR_Val2[4] <= arTMR_MaxLim[4]);
abTMR_Ch3Valid[4] := (arTMR_Val3[4] >= arTMR_MinLim[4]) AND (arTMR_Val3[4] <= arTMR_MaxLim[4]);

(* Pairwise 1-2 Discrepancy Monitoring [kA] *)
IF abTMR_Ch1Valid[4] AND abTMR_Ch2Valid[4] THEN
    IF ABS(arTMR_Val1[4] - arTMR_Val2[4]) > arTMR_DiscrepTol[4] THEN
        arTMR_DiscrepTimer12_ms[4] := arTMR_DiscrepTimer12_ms[4] + rScanTime_ms;
        IF arTMR_DiscrepTimer12_ms[4] >= rTMR_DiscrepDelay_ms THEN
            arTMR_DiscrepTimer12_ms[4] := rTMR_DiscrepDelay_ms;
            abTMR_DiscrepFault12[4] := TRUE;
        END_IF;
    ELSE
        arTMR_DiscrepTimer12_ms[4] := MAX(0.0, arTMR_DiscrepTimer12_ms[4] - rScanTime_ms);
        IF bResetFaultsEdge THEN
            abTMR_DiscrepFault12[4] := FALSE;
        END_IF;
    END_IF;
ELSE
    arTMR_DiscrepTimer12_ms[4] := 0.0;
END_IF;

(* Pairwise 2-3 Discrepancy Monitoring [kA] *)
IF abTMR_Ch2Valid[4] AND abTMR_Ch3Valid[4] THEN
    IF ABS(arTMR_Val2[4] - arTMR_Val3[4]) > arTMR_DiscrepTol[4] THEN
        arTMR_DiscrepTimer23_ms[4] := arTMR_DiscrepTimer23_ms[4] + rScanTime_ms;
        IF arTMR_DiscrepTimer23_ms[4] >= rTMR_DiscrepDelay_ms THEN
            arTMR_DiscrepTimer23_ms[4] := rTMR_DiscrepDelay_ms;
            abTMR_DiscrepFault23[4] := TRUE;
        END_IF;
    ELSE
        arTMR_DiscrepTimer23_ms[4] := MAX(0.0, arTMR_DiscrepTimer23_ms[4] - rScanTime_ms);
        IF bResetFaultsEdge THEN
            abTMR_DiscrepFault23[4] := FALSE;
        END_IF;
    END_IF;
ELSE
    arTMR_DiscrepTimer23_ms[4] := 0.0;
END_IF;

(* Pairwise 1-3 Discrepancy Monitoring [kA] *)
IF abTMR_Ch1Valid[4] AND abTMR_Ch3Valid[4] THEN
    IF ABS(arTMR_Val1[4] - arTMR_Val3[4]) > arTMR_DiscrepTol[4] THEN
        arTMR_DiscrepTimer13_ms[4] := arTMR_DiscrepTimer13_ms[4] + rScanTime_ms;
        IF arTMR_DiscrepTimer13_ms[4] >= rTMR_DiscrepDelay_ms THEN
            arTMR_DiscrepTimer13_ms[4] := rTMR_DiscrepDelay_ms;
            abTMR_DiscrepFault13[4] := TRUE;
        END_IF;
    ELSE
        arTMR_DiscrepTimer13_ms[4] := MAX(0.0, arTMR_DiscrepTimer13_ms[4] - rScanTime_ms);
        IF bResetFaultsEdge THEN
            abTMR_DiscrepFault13[4] := FALSE;
        END_IF;
    END_IF;
ELSE
    arTMR_DiscrepTimer13_ms[4] := 0.0;
END_IF;

(* Explicit 2oo3 Median / Degraded 2oo2 / 1oo3 Bumpless Arbitration for Triad 04 *)
IF abTMR_Ch1Valid[4] AND abTMR_Ch2Valid[4] AND abTMR_Ch3Valid[4] THEN
    IF abTMR_DiscrepFault12[4] AND abTMR_DiscrepFault13[4] AND NOT abTMR_DiscrepFault23[4] THEN
        (* Channel 1 outlier isolated -> degraded 2oo2 average of Ch2 and Ch3 *)
        arTMR_Voted[4] := 0.5 * (arTMR_Val2[4] + arTMR_Val3[4]);
        aiTMR_HealthMode[4] := 2;
    ELSIF abTMR_DiscrepFault12[4] AND abTMR_DiscrepFault23[4] AND NOT abTMR_DiscrepFault13[4] THEN
        (* Channel 2 outlier isolated -> degraded 2oo2 average of Ch1 and Ch3 *)
        arTMR_Voted[4] := 0.5 * (arTMR_Val1[4] + arTMR_Val3[4]);
        aiTMR_HealthMode[4] := 2;
    ELSIF abTMR_DiscrepFault13[4] AND abTMR_DiscrepFault23[4] AND NOT abTMR_DiscrepFault12[4] THEN
        (* Channel 3 outlier isolated -> degraded 2oo2 average of Ch1 and Ch2 *)
        arTMR_Voted[4] := 0.5 * (arTMR_Val1[4] + arTMR_Val2[4]);
        aiTMR_HealthMode[4] := 2;
    ELSE
        (* Full 3oo3 healthy: select exact mathematical median of Ch1, Ch2, Ch3 *)
        IF (arTMR_Val1[4] >= arTMR_Val2[4]) AND (arTMR_Val1[4] <= arTMR_Val3[4]) OR
           (arTMR_Val1[4] <= arTMR_Val2[4]) AND (arTMR_Val1[4] >= arTMR_Val3[4]) THEN
            arTMR_Voted[4] := arTMR_Val1[4];
        ELSIF (arTMR_Val2[4] >= arTMR_Val1[4]) AND (arTMR_Val2[4] <= arTMR_Val3[4]) OR
              (arTMR_Val2[4] <= arTMR_Val1[4]) AND (arTMR_Val2[4] >= arTMR_Val3[4]) THEN
            arTMR_Voted[4] := arTMR_Val2[4];
        ELSE
            arTMR_Voted[4] := arTMR_Val3[4];
        END_IF;
        aiTMR_HealthMode[4] := 3;
    END_IF;
ELSIF abTMR_Ch1Valid[4] AND abTMR_Ch2Valid[4] THEN
    arTMR_Voted[4] := 0.5 * (arTMR_Val1[4] + arTMR_Val2[4]);
    aiTMR_HealthMode[4] := 2;
ELSIF abTMR_Ch2Valid[4] AND abTMR_Ch3Valid[4] THEN
    arTMR_Voted[4] := 0.5 * (arTMR_Val2[4] + arTMR_Val3[4]);
    aiTMR_HealthMode[4] := 2;
ELSIF abTMR_Ch1Valid[4] AND abTMR_Ch3Valid[4] THEN
    arTMR_Voted[4] := 0.5 * (arTMR_Val1[4] + arTMR_Val3[4]);
    aiTMR_HealthMode[4] := 2;
ELSIF abTMR_Ch1Valid[4] THEN
    arTMR_Voted[4] := arTMR_Val1[4];
    aiTMR_HealthMode[4] := 1;
ELSIF abTMR_Ch2Valid[4] THEN
    arTMR_Voted[4] := arTMR_Val2[4];
    aiTMR_HealthMode[4] := 1;
ELSIF abTMR_Ch3Valid[4] THEN
    arTMR_Voted[4] := arTMR_Val3[4];
    aiTMR_HealthMode[4] := 1;
ELSE
    (* 0oo3 total triad loss: bumpless last-good hold *)
    arTMR_Voted[4] := arTMR_PrevVoted[4];
    aiTMR_HealthMode[4] := 0;
END_IF;
(* Bumpless transition smoothing filter for Triad 04 *)
IF aiTMR_HealthMode[4] < 3 THEN
    arTMR_Voted[4] := arTMR_PrevVoted[4] + 0.30 * (arTMR_Voted[4] - arTMR_PrevVoted[4]);
END_IF;
arTMR_PrevVoted[4] := arTMR_Voted[4];

(* --- TMR TRIAD 05: Phase B Secondary Electrode Current [kA] 2oo3 Voting & Discrepancy Logic --- *)
abTMR_Ch1Valid[5] := (arTMR_Val1[5] >= arTMR_MinLim[5]) AND (arTMR_Val1[5] <= arTMR_MaxLim[5]);
abTMR_Ch2Valid[5] := (arTMR_Val2[5] >= arTMR_MinLim[5]) AND (arTMR_Val2[5] <= arTMR_MaxLim[5]);
abTMR_Ch3Valid[5] := (arTMR_Val3[5] >= arTMR_MinLim[5]) AND (arTMR_Val3[5] <= arTMR_MaxLim[5]);

(* Pairwise 1-2 Discrepancy Monitoring [kA] *)
IF abTMR_Ch1Valid[5] AND abTMR_Ch2Valid[5] THEN
    IF ABS(arTMR_Val1[5] - arTMR_Val2[5]) > arTMR_DiscrepTol[5] THEN
        arTMR_DiscrepTimer12_ms[5] := arTMR_DiscrepTimer12_ms[5] + rScanTime_ms;
        IF arTMR_DiscrepTimer12_ms[5] >= rTMR_DiscrepDelay_ms THEN
            arTMR_DiscrepTimer12_ms[5] := rTMR_DiscrepDelay_ms;
            abTMR_DiscrepFault12[5] := TRUE;
        END_IF;
    ELSE
        arTMR_DiscrepTimer12_ms[5] := MAX(0.0, arTMR_DiscrepTimer12_ms[5] - rScanTime_ms);
        IF bResetFaultsEdge THEN
            abTMR_DiscrepFault12[5] := FALSE;
        END_IF;
    END_IF;
ELSE
    arTMR_DiscrepTimer12_ms[5] := 0.0;
END_IF;

(* Pairwise 2-3 Discrepancy Monitoring [kA] *)
IF abTMR_Ch2Valid[5] AND abTMR_Ch3Valid[5] THEN
    IF ABS(arTMR_Val2[5] - arTMR_Val3[5]) > arTMR_DiscrepTol[5] THEN
        arTMR_DiscrepTimer23_ms[5] := arTMR_DiscrepTimer23_ms[5] + rScanTime_ms;
        IF arTMR_DiscrepTimer23_ms[5] >= rTMR_DiscrepDelay_ms THEN
            arTMR_DiscrepTimer23_ms[5] := rTMR_DiscrepDelay_ms;
            abTMR_DiscrepFault23[5] := TRUE;
        END_IF;
    ELSE
        arTMR_DiscrepTimer23_ms[5] := MAX(0.0, arTMR_DiscrepTimer23_ms[5] - rScanTime_ms);
        IF bResetFaultsEdge THEN
            abTMR_DiscrepFault23[5] := FALSE;
        END_IF;
    END_IF;
ELSE
    arTMR_DiscrepTimer23_ms[5] := 0.0;
END_IF;

(* Pairwise 1-3 Discrepancy Monitoring [kA] *)
IF abTMR_Ch1Valid[5] AND abTMR_Ch3Valid[5] THEN
    IF ABS(arTMR_Val1[5] - arTMR_Val3[5]) > arTMR_DiscrepTol[5] THEN
        arTMR_DiscrepTimer13_ms[5] := arTMR_DiscrepTimer13_ms[5] + rScanTime_ms;
        IF arTMR_DiscrepTimer13_ms[5] >= rTMR_DiscrepDelay_ms THEN
            arTMR_DiscrepTimer13_ms[5] := rTMR_DiscrepDelay_ms;
            abTMR_DiscrepFault13[5] := TRUE;
        END_IF;
    ELSE
        arTMR_DiscrepTimer13_ms[5] := MAX(0.0, arTMR_DiscrepTimer13_ms[5] - rScanTime_ms);
        IF bResetFaultsEdge THEN
            abTMR_DiscrepFault13[5] := FALSE;
        END_IF;
    END_IF;
ELSE
    arTMR_DiscrepTimer13_ms[5] := 0.0;
END_IF;

(* Explicit 2oo3 Median / Degraded 2oo2 / 1oo3 Bumpless Arbitration for Triad 05 *)
IF abTMR_Ch1Valid[5] AND abTMR_Ch2Valid[5] AND abTMR_Ch3Valid[5] THEN
    IF abTMR_DiscrepFault12[5] AND abTMR_DiscrepFault13[5] AND NOT abTMR_DiscrepFault23[5] THEN
        (* Channel 1 outlier isolated -> degraded 2oo2 average of Ch2 and Ch3 *)
        arTMR_Voted[5] := 0.5 * (arTMR_Val2[5] + arTMR_Val3[5]);
        aiTMR_HealthMode[5] := 2;
    ELSIF abTMR_DiscrepFault12[5] AND abTMR_DiscrepFault23[5] AND NOT abTMR_DiscrepFault13[5] THEN
        (* Channel 2 outlier isolated -> degraded 2oo2 average of Ch1 and Ch3 *)
        arTMR_Voted[5] := 0.5 * (arTMR_Val1[5] + arTMR_Val3[5]);
        aiTMR_HealthMode[5] := 2;
    ELSIF abTMR_DiscrepFault13[5] AND abTMR_DiscrepFault23[5] AND NOT abTMR_DiscrepFault12[5] THEN
        (* Channel 3 outlier isolated -> degraded 2oo2 average of Ch1 and Ch2 *)
        arTMR_Voted[5] := 0.5 * (arTMR_Val1[5] + arTMR_Val2[5]);
        aiTMR_HealthMode[5] := 2;
    ELSE
        (* Full 3oo3 healthy: select exact mathematical median of Ch1, Ch2, Ch3 *)
        IF (arTMR_Val1[5] >= arTMR_Val2[5]) AND (arTMR_Val1[5] <= arTMR_Val3[5]) OR
           (arTMR_Val1[5] <= arTMR_Val2[5]) AND (arTMR_Val1[5] >= arTMR_Val3[5]) THEN
            arTMR_Voted[5] := arTMR_Val1[5];
        ELSIF (arTMR_Val2[5] >= arTMR_Val1[5]) AND (arTMR_Val2[5] <= arTMR_Val3[5]) OR
              (arTMR_Val2[5] <= arTMR_Val1[5]) AND (arTMR_Val2[5] >= arTMR_Val3[5]) THEN
            arTMR_Voted[5] := arTMR_Val2[5];
        ELSE
            arTMR_Voted[5] := arTMR_Val3[5];
        END_IF;
        aiTMR_HealthMode[5] := 3;
    END_IF;
ELSIF abTMR_Ch1Valid[5] AND abTMR_Ch2Valid[5] THEN
    arTMR_Voted[5] := 0.5 * (arTMR_Val1[5] + arTMR_Val2[5]);
    aiTMR_HealthMode[5] := 2;
ELSIF abTMR_Ch2Valid[5] AND abTMR_Ch3Valid[5] THEN
    arTMR_Voted[5] := 0.5 * (arTMR_Val2[5] + arTMR_Val3[5]);
    aiTMR_HealthMode[5] := 2;
ELSIF abTMR_Ch1Valid[5] AND abTMR_Ch3Valid[5] THEN
    arTMR_Voted[5] := 0.5 * (arTMR_Val1[5] + arTMR_Val3[5]);
    aiTMR_HealthMode[5] := 2;
ELSIF abTMR_Ch1Valid[5] THEN
    arTMR_Voted[5] := arTMR_Val1[5];
    aiTMR_HealthMode[5] := 1;
ELSIF abTMR_Ch2Valid[5] THEN
    arTMR_Voted[5] := arTMR_Val2[5];
    aiTMR_HealthMode[5] := 1;
ELSIF abTMR_Ch3Valid[5] THEN
    arTMR_Voted[5] := arTMR_Val3[5];
    aiTMR_HealthMode[5] := 1;
ELSE
    (* 0oo3 total triad loss: bumpless last-good hold *)
    arTMR_Voted[5] := arTMR_PrevVoted[5];
    aiTMR_HealthMode[5] := 0;
END_IF;
(* Bumpless transition smoothing filter for Triad 05 *)
IF aiTMR_HealthMode[5] < 3 THEN
    arTMR_Voted[5] := arTMR_PrevVoted[5] + 0.30 * (arTMR_Voted[5] - arTMR_PrevVoted[5]);
END_IF;
arTMR_PrevVoted[5] := arTMR_Voted[5];

(* --- TMR TRIAD 06: Phase C Secondary Electrode Current [kA] 2oo3 Voting & Discrepancy Logic --- *)
abTMR_Ch1Valid[6] := (arTMR_Val1[6] >= arTMR_MinLim[6]) AND (arTMR_Val1[6] <= arTMR_MaxLim[6]);
abTMR_Ch2Valid[6] := (arTMR_Val2[6] >= arTMR_MinLim[6]) AND (arTMR_Val2[6] <= arTMR_MaxLim[6]);
abTMR_Ch3Valid[6] := (arTMR_Val3[6] >= arTMR_MinLim[6]) AND (arTMR_Val3[6] <= arTMR_MaxLim[6]);

(* Pairwise 1-2 Discrepancy Monitoring [kA] *)
IF abTMR_Ch1Valid[6] AND abTMR_Ch2Valid[6] THEN
    IF ABS(arTMR_Val1[6] - arTMR_Val2[6]) > arTMR_DiscrepTol[6] THEN
        arTMR_DiscrepTimer12_ms[6] := arTMR_DiscrepTimer12_ms[6] + rScanTime_ms;
        IF arTMR_DiscrepTimer12_ms[6] >= rTMR_DiscrepDelay_ms THEN
            arTMR_DiscrepTimer12_ms[6] := rTMR_DiscrepDelay_ms;
            abTMR_DiscrepFault12[6] := TRUE;
        END_IF;
    ELSE
        arTMR_DiscrepTimer12_ms[6] := MAX(0.0, arTMR_DiscrepTimer12_ms[6] - rScanTime_ms);
        IF bResetFaultsEdge THEN
            abTMR_DiscrepFault12[6] := FALSE;
        END_IF;
    END_IF;
ELSE
    arTMR_DiscrepTimer12_ms[6] := 0.0;
END_IF;

(* Pairwise 2-3 Discrepancy Monitoring [kA] *)
IF abTMR_Ch2Valid[6] AND abTMR_Ch3Valid[6] THEN
    IF ABS(arTMR_Val2[6] - arTMR_Val3[6]) > arTMR_DiscrepTol[6] THEN
        arTMR_DiscrepTimer23_ms[6] := arTMR_DiscrepTimer23_ms[6] + rScanTime_ms;
        IF arTMR_DiscrepTimer23_ms[6] >= rTMR_DiscrepDelay_ms THEN
            arTMR_DiscrepTimer23_ms[6] := rTMR_DiscrepDelay_ms;
            abTMR_DiscrepFault23[6] := TRUE;
        END_IF;
    ELSE
        arTMR_DiscrepTimer23_ms[6] := MAX(0.0, arTMR_DiscrepTimer23_ms[6] - rScanTime_ms);
        IF bResetFaultsEdge THEN
            abTMR_DiscrepFault23[6] := FALSE;
        END_IF;
    END_IF;
ELSE
    arTMR_DiscrepTimer23_ms[6] := 0.0;
END_IF;

(* Pairwise 1-3 Discrepancy Monitoring [kA] *)
IF abTMR_Ch1Valid[6] AND abTMR_Ch3Valid[6] THEN
    IF ABS(arTMR_Val1[6] - arTMR_Val3[6]) > arTMR_DiscrepTol[6] THEN
        arTMR_DiscrepTimer13_ms[6] := arTMR_DiscrepTimer13_ms[6] + rScanTime_ms;
        IF arTMR_DiscrepTimer13_ms[6] >= rTMR_DiscrepDelay_ms THEN
            arTMR_DiscrepTimer13_ms[6] := rTMR_DiscrepDelay_ms;
            abTMR_DiscrepFault13[6] := TRUE;
        END_IF;
    ELSE
        arTMR_DiscrepTimer13_ms[6] := MAX(0.0, arTMR_DiscrepTimer13_ms[6] - rScanTime_ms);
        IF bResetFaultsEdge THEN
            abTMR_DiscrepFault13[6] := FALSE;
        END_IF;
    END_IF;
ELSE
    arTMR_DiscrepTimer13_ms[6] := 0.0;
END_IF;

(* Explicit 2oo3 Median / Degraded 2oo2 / 1oo3 Bumpless Arbitration for Triad 06 *)
IF abTMR_Ch1Valid[6] AND abTMR_Ch2Valid[6] AND abTMR_Ch3Valid[6] THEN
    IF abTMR_DiscrepFault12[6] AND abTMR_DiscrepFault13[6] AND NOT abTMR_DiscrepFault23[6] THEN
        (* Channel 1 outlier isolated -> degraded 2oo2 average of Ch2 and Ch3 *)
        arTMR_Voted[6] := 0.5 * (arTMR_Val2[6] + arTMR_Val3[6]);
        aiTMR_HealthMode[6] := 2;
    ELSIF abTMR_DiscrepFault12[6] AND abTMR_DiscrepFault23[6] AND NOT abTMR_DiscrepFault13[6] THEN
        (* Channel 2 outlier isolated -> degraded 2oo2 average of Ch1 and Ch3 *)
        arTMR_Voted[6] := 0.5 * (arTMR_Val1[6] + arTMR_Val3[6]);
        aiTMR_HealthMode[6] := 2;
    ELSIF abTMR_DiscrepFault13[6] AND abTMR_DiscrepFault23[6] AND NOT abTMR_DiscrepFault12[6] THEN
        (* Channel 3 outlier isolated -> degraded 2oo2 average of Ch1 and Ch2 *)
        arTMR_Voted[6] := 0.5 * (arTMR_Val1[6] + arTMR_Val2[6]);
        aiTMR_HealthMode[6] := 2;
    ELSE
        (* Full 3oo3 healthy: select exact mathematical median of Ch1, Ch2, Ch3 *)
        IF (arTMR_Val1[6] >= arTMR_Val2[6]) AND (arTMR_Val1[6] <= arTMR_Val3[6]) OR
           (arTMR_Val1[6] <= arTMR_Val2[6]) AND (arTMR_Val1[6] >= arTMR_Val3[6]) THEN
            arTMR_Voted[6] := arTMR_Val1[6];
        ELSIF (arTMR_Val2[6] >= arTMR_Val1[6]) AND (arTMR_Val2[6] <= arTMR_Val3[6]) OR
              (arTMR_Val2[6] <= arTMR_Val1[6]) AND (arTMR_Val2[6] >= arTMR_Val3[6]) THEN
            arTMR_Voted[6] := arTMR_Val2[6];
        ELSE
            arTMR_Voted[6] := arTMR_Val3[6];
        END_IF;
        aiTMR_HealthMode[6] := 3;
    END_IF;
ELSIF abTMR_Ch1Valid[6] AND abTMR_Ch2Valid[6] THEN
    arTMR_Voted[6] := 0.5 * (arTMR_Val1[6] + arTMR_Val2[6]);
    aiTMR_HealthMode[6] := 2;
ELSIF abTMR_Ch2Valid[6] AND abTMR_Ch3Valid[6] THEN
    arTMR_Voted[6] := 0.5 * (arTMR_Val2[6] + arTMR_Val3[6]);
    aiTMR_HealthMode[6] := 2;
ELSIF abTMR_Ch1Valid[6] AND abTMR_Ch3Valid[6] THEN
    arTMR_Voted[6] := 0.5 * (arTMR_Val1[6] + arTMR_Val3[6]);
    aiTMR_HealthMode[6] := 2;
ELSIF abTMR_Ch1Valid[6] THEN
    arTMR_Voted[6] := arTMR_Val1[6];
    aiTMR_HealthMode[6] := 1;
ELSIF abTMR_Ch2Valid[6] THEN
    arTMR_Voted[6] := arTMR_Val2[6];
    aiTMR_HealthMode[6] := 1;
ELSIF abTMR_Ch3Valid[6] THEN
    arTMR_Voted[6] := arTMR_Val3[6];
    aiTMR_HealthMode[6] := 1;
ELSE
    (* 0oo3 total triad loss: bumpless last-good hold *)
    arTMR_Voted[6] := arTMR_PrevVoted[6];
    aiTMR_HealthMode[6] := 0;
END_IF;
(* Bumpless transition smoothing filter for Triad 06 *)
IF aiTMR_HealthMode[6] < 3 THEN
    arTMR_Voted[6] := arTMR_PrevVoted[6] + 0.30 * (arTMR_Voted[6] - arTMR_PrevVoted[6]);
END_IF;
arTMR_PrevVoted[6] := arTMR_Voted[6];

(* --- TMR TRIAD 07: Phase A Hydraulic Mast Position LVDT [mm] 2oo3 Voting & Discrepancy Logic --- *)
abTMR_Ch1Valid[7] := (arTMR_Val1[7] >= arTMR_MinLim[7]) AND (arTMR_Val1[7] <= arTMR_MaxLim[7]);
abTMR_Ch2Valid[7] := (arTMR_Val2[7] >= arTMR_MinLim[7]) AND (arTMR_Val2[7] <= arTMR_MaxLim[7]);
abTMR_Ch3Valid[7] := (arTMR_Val3[7] >= arTMR_MinLim[7]) AND (arTMR_Val3[7] <= arTMR_MaxLim[7]);

(* Pairwise 1-2 Discrepancy Monitoring [mm] *)
IF abTMR_Ch1Valid[7] AND abTMR_Ch2Valid[7] THEN
    IF ABS(arTMR_Val1[7] - arTMR_Val2[7]) > arTMR_DiscrepTol[7] THEN
        arTMR_DiscrepTimer12_ms[7] := arTMR_DiscrepTimer12_ms[7] + rScanTime_ms;
        IF arTMR_DiscrepTimer12_ms[7] >= rTMR_DiscrepDelay_ms THEN
            arTMR_DiscrepTimer12_ms[7] := rTMR_DiscrepDelay_ms;
            abTMR_DiscrepFault12[7] := TRUE;
        END_IF;
    ELSE
        arTMR_DiscrepTimer12_ms[7] := MAX(0.0, arTMR_DiscrepTimer12_ms[7] - rScanTime_ms);
        IF bResetFaultsEdge THEN
            abTMR_DiscrepFault12[7] := FALSE;
        END_IF;
    END_IF;
ELSE
    arTMR_DiscrepTimer12_ms[7] := 0.0;
END_IF;

(* Pairwise 2-3 Discrepancy Monitoring [mm] *)
IF abTMR_Ch2Valid[7] AND abTMR_Ch3Valid[7] THEN
    IF ABS(arTMR_Val2[7] - arTMR_Val3[7]) > arTMR_DiscrepTol[7] THEN
        arTMR_DiscrepTimer23_ms[7] := arTMR_DiscrepTimer23_ms[7] + rScanTime_ms;
        IF arTMR_DiscrepTimer23_ms[7] >= rTMR_DiscrepDelay_ms THEN
            arTMR_DiscrepTimer23_ms[7] := rTMR_DiscrepDelay_ms;
            abTMR_DiscrepFault23[7] := TRUE;
        END_IF;
    ELSE
        arTMR_DiscrepTimer23_ms[7] := MAX(0.0, arTMR_DiscrepTimer23_ms[7] - rScanTime_ms);
        IF bResetFaultsEdge THEN
            abTMR_DiscrepFault23[7] := FALSE;
        END_IF;
    END_IF;
ELSE
    arTMR_DiscrepTimer23_ms[7] := 0.0;
END_IF;

(* Pairwise 1-3 Discrepancy Monitoring [mm] *)
IF abTMR_Ch1Valid[7] AND abTMR_Ch3Valid[7] THEN
    IF ABS(arTMR_Val1[7] - arTMR_Val3[7]) > arTMR_DiscrepTol[7] THEN
        arTMR_DiscrepTimer13_ms[7] := arTMR_DiscrepTimer13_ms[7] + rScanTime_ms;
        IF arTMR_DiscrepTimer13_ms[7] >= rTMR_DiscrepDelay_ms THEN
            arTMR_DiscrepTimer13_ms[7] := rTMR_DiscrepDelay_ms;
            abTMR_DiscrepFault13[7] := TRUE;
        END_IF;
    ELSE
        arTMR_DiscrepTimer13_ms[7] := MAX(0.0, arTMR_DiscrepTimer13_ms[7] - rScanTime_ms);
        IF bResetFaultsEdge THEN
            abTMR_DiscrepFault13[7] := FALSE;
        END_IF;
    END_IF;
ELSE
    arTMR_DiscrepTimer13_ms[7] := 0.0;
END_IF;

(* Explicit 2oo3 Median / Degraded 2oo2 / 1oo3 Bumpless Arbitration for Triad 07 *)
IF abTMR_Ch1Valid[7] AND abTMR_Ch2Valid[7] AND abTMR_Ch3Valid[7] THEN
    IF abTMR_DiscrepFault12[7] AND abTMR_DiscrepFault13[7] AND NOT abTMR_DiscrepFault23[7] THEN
        (* Channel 1 outlier isolated -> degraded 2oo2 average of Ch2 and Ch3 *)
        arTMR_Voted[7] := 0.5 * (arTMR_Val2[7] + arTMR_Val3[7]);
        aiTMR_HealthMode[7] := 2;
    ELSIF abTMR_DiscrepFault12[7] AND abTMR_DiscrepFault23[7] AND NOT abTMR_DiscrepFault13[7] THEN
        (* Channel 2 outlier isolated -> degraded 2oo2 average of Ch1 and Ch3 *)
        arTMR_Voted[7] := 0.5 * (arTMR_Val1[7] + arTMR_Val3[7]);
        aiTMR_HealthMode[7] := 2;
    ELSIF abTMR_DiscrepFault13[7] AND abTMR_DiscrepFault23[7] AND NOT abTMR_DiscrepFault12[7] THEN
        (* Channel 3 outlier isolated -> degraded 2oo2 average of Ch1 and Ch2 *)
        arTMR_Voted[7] := 0.5 * (arTMR_Val1[7] + arTMR_Val2[7]);
        aiTMR_HealthMode[7] := 2;
    ELSE
        (* Full 3oo3 healthy: select exact mathematical median of Ch1, Ch2, Ch3 *)
        IF (arTMR_Val1[7] >= arTMR_Val2[7]) AND (arTMR_Val1[7] <= arTMR_Val3[7]) OR
           (arTMR_Val1[7] <= arTMR_Val2[7]) AND (arTMR_Val1[7] >= arTMR_Val3[7]) THEN
            arTMR_Voted[7] := arTMR_Val1[7];
        ELSIF (arTMR_Val2[7] >= arTMR_Val1[7]) AND (arTMR_Val2[7] <= arTMR_Val3[7]) OR
              (arTMR_Val2[7] <= arTMR_Val1[7]) AND (arTMR_Val2[7] >= arTMR_Val3[7]) THEN
            arTMR_Voted[7] := arTMR_Val2[7];
        ELSE
            arTMR_Voted[7] := arTMR_Val3[7];
        END_IF;
        aiTMR_HealthMode[7] := 3;
    END_IF;
ELSIF abTMR_Ch1Valid[7] AND abTMR_Ch2Valid[7] THEN
    arTMR_Voted[7] := 0.5 * (arTMR_Val1[7] + arTMR_Val2[7]);
    aiTMR_HealthMode[7] := 2;
ELSIF abTMR_Ch2Valid[7] AND abTMR_Ch3Valid[7] THEN
    arTMR_Voted[7] := 0.5 * (arTMR_Val2[7] + arTMR_Val3[7]);
    aiTMR_HealthMode[7] := 2;
ELSIF abTMR_Ch1Valid[7] AND abTMR_Ch3Valid[7] THEN
    arTMR_Voted[7] := 0.5 * (arTMR_Val1[7] + arTMR_Val3[7]);
    aiTMR_HealthMode[7] := 2;
ELSIF abTMR_Ch1Valid[7] THEN
    arTMR_Voted[7] := arTMR_Val1[7];
    aiTMR_HealthMode[7] := 1;
ELSIF abTMR_Ch2Valid[7] THEN
    arTMR_Voted[7] := arTMR_Val2[7];
    aiTMR_HealthMode[7] := 1;
ELSIF abTMR_Ch3Valid[7] THEN
    arTMR_Voted[7] := arTMR_Val3[7];
    aiTMR_HealthMode[7] := 1;
ELSE
    (* 0oo3 total triad loss: bumpless last-good hold *)
    arTMR_Voted[7] := arTMR_PrevVoted[7];
    aiTMR_HealthMode[7] := 0;
END_IF;
(* Bumpless transition smoothing filter for Triad 07 *)
IF aiTMR_HealthMode[7] < 3 THEN
    arTMR_Voted[7] := arTMR_PrevVoted[7] + 0.35 * (arTMR_Voted[7] - arTMR_PrevVoted[7]);
END_IF;
arTMR_PrevVoted[7] := arTMR_Voted[7];

(* --- TMR TRIAD 08: Phase B Hydraulic Mast Position LVDT [mm] 2oo3 Voting & Discrepancy Logic --- *)
abTMR_Ch1Valid[8] := (arTMR_Val1[8] >= arTMR_MinLim[8]) AND (arTMR_Val1[8] <= arTMR_MaxLim[8]);
abTMR_Ch2Valid[8] := (arTMR_Val2[8] >= arTMR_MinLim[8]) AND (arTMR_Val2[8] <= arTMR_MaxLim[8]);
abTMR_Ch3Valid[8] := (arTMR_Val3[8] >= arTMR_MinLim[8]) AND (arTMR_Val3[8] <= arTMR_MaxLim[8]);

(* Pairwise 1-2 Discrepancy Monitoring [mm] *)
IF abTMR_Ch1Valid[8] AND abTMR_Ch2Valid[8] THEN
    IF ABS(arTMR_Val1[8] - arTMR_Val2[8]) > arTMR_DiscrepTol[8] THEN
        arTMR_DiscrepTimer12_ms[8] := arTMR_DiscrepTimer12_ms[8] + rScanTime_ms;
        IF arTMR_DiscrepTimer12_ms[8] >= rTMR_DiscrepDelay_ms THEN
            arTMR_DiscrepTimer12_ms[8] := rTMR_DiscrepDelay_ms;
            abTMR_DiscrepFault12[8] := TRUE;
        END_IF;
    ELSE
        arTMR_DiscrepTimer12_ms[8] := MAX(0.0, arTMR_DiscrepTimer12_ms[8] - rScanTime_ms);
        IF bResetFaultsEdge THEN
            abTMR_DiscrepFault12[8] := FALSE;
        END_IF;
    END_IF;
ELSE
    arTMR_DiscrepTimer12_ms[8] := 0.0;
END_IF;

(* Pairwise 2-3 Discrepancy Monitoring [mm] *)
IF abTMR_Ch2Valid[8] AND abTMR_Ch3Valid[8] THEN
    IF ABS(arTMR_Val2[8] - arTMR_Val3[8]) > arTMR_DiscrepTol[8] THEN
        arTMR_DiscrepTimer23_ms[8] := arTMR_DiscrepTimer23_ms[8] + rScanTime_ms;
        IF arTMR_DiscrepTimer23_ms[8] >= rTMR_DiscrepDelay_ms THEN
            arTMR_DiscrepTimer23_ms[8] := rTMR_DiscrepDelay_ms;
            abTMR_DiscrepFault23[8] := TRUE;
        END_IF;
    ELSE
        arTMR_DiscrepTimer23_ms[8] := MAX(0.0, arTMR_DiscrepTimer23_ms[8] - rScanTime_ms);
        IF bResetFaultsEdge THEN
            abTMR_DiscrepFault23[8] := FALSE;
        END_IF;
    END_IF;
ELSE
    arTMR_DiscrepTimer23_ms[8] := 0.0;
END_IF;

(* Pairwise 1-3 Discrepancy Monitoring [mm] *)
IF abTMR_Ch1Valid[8] AND abTMR_Ch3Valid[8] THEN
    IF ABS(arTMR_Val1[8] - arTMR_Val3[8]) > arTMR_DiscrepTol[8] THEN
        arTMR_DiscrepTimer13_ms[8] := arTMR_DiscrepTimer13_ms[8] + rScanTime_ms;
        IF arTMR_DiscrepTimer13_ms[8] >= rTMR_DiscrepDelay_ms THEN
            arTMR_DiscrepTimer13_ms[8] := rTMR_DiscrepDelay_ms;
            abTMR_DiscrepFault13[8] := TRUE;
        END_IF;
    ELSE
        arTMR_DiscrepTimer13_ms[8] := MAX(0.0, arTMR_DiscrepTimer13_ms[8] - rScanTime_ms);
        IF bResetFaultsEdge THEN
            abTMR_DiscrepFault13[8] := FALSE;
        END_IF;
    END_IF;
ELSE
    arTMR_DiscrepTimer13_ms[8] := 0.0;
END_IF;

(* Explicit 2oo3 Median / Degraded 2oo2 / 1oo3 Bumpless Arbitration for Triad 08 *)
IF abTMR_Ch1Valid[8] AND abTMR_Ch2Valid[8] AND abTMR_Ch3Valid[8] THEN
    IF abTMR_DiscrepFault12[8] AND abTMR_DiscrepFault13[8] AND NOT abTMR_DiscrepFault23[8] THEN
        (* Channel 1 outlier isolated -> degraded 2oo2 average of Ch2 and Ch3 *)
        arTMR_Voted[8] := 0.5 * (arTMR_Val2[8] + arTMR_Val3[8]);
        aiTMR_HealthMode[8] := 2;
    ELSIF abTMR_DiscrepFault12[8] AND abTMR_DiscrepFault23[8] AND NOT abTMR_DiscrepFault13[8] THEN
        (* Channel 2 outlier isolated -> degraded 2oo2 average of Ch1 and Ch3 *)
        arTMR_Voted[8] := 0.5 * (arTMR_Val1[8] + arTMR_Val3[8]);
        aiTMR_HealthMode[8] := 2;
    ELSIF abTMR_DiscrepFault13[8] AND abTMR_DiscrepFault23[8] AND NOT abTMR_DiscrepFault12[8] THEN
        (* Channel 3 outlier isolated -> degraded 2oo2 average of Ch1 and Ch2 *)
        arTMR_Voted[8] := 0.5 * (arTMR_Val1[8] + arTMR_Val2[8]);
        aiTMR_HealthMode[8] := 2;
    ELSE
        (* Full 3oo3 healthy: select exact mathematical median of Ch1, Ch2, Ch3 *)
        IF (arTMR_Val1[8] >= arTMR_Val2[8]) AND (arTMR_Val1[8] <= arTMR_Val3[8]) OR
           (arTMR_Val1[8] <= arTMR_Val2[8]) AND (arTMR_Val1[8] >= arTMR_Val3[8]) THEN
            arTMR_Voted[8] := arTMR_Val1[8];
        ELSIF (arTMR_Val2[8] >= arTMR_Val1[8]) AND (arTMR_Val2[8] <= arTMR_Val3[8]) OR
              (arTMR_Val2[8] <= arTMR_Val1[8]) AND (arTMR_Val2[8] >= arTMR_Val3[8]) THEN
            arTMR_Voted[8] := arTMR_Val2[8];
        ELSE
            arTMR_Voted[8] := arTMR_Val3[8];
        END_IF;
        aiTMR_HealthMode[8] := 3;
    END_IF;
ELSIF abTMR_Ch1Valid[8] AND abTMR_Ch2Valid[8] THEN
    arTMR_Voted[8] := 0.5 * (arTMR_Val1[8] + arTMR_Val2[8]);
    aiTMR_HealthMode[8] := 2;
ELSIF abTMR_Ch2Valid[8] AND abTMR_Ch3Valid[8] THEN
    arTMR_Voted[8] := 0.5 * (arTMR_Val2[8] + arTMR_Val3[8]);
    aiTMR_HealthMode[8] := 2;
ELSIF abTMR_Ch1Valid[8] AND abTMR_Ch3Valid[8] THEN
    arTMR_Voted[8] := 0.5 * (arTMR_Val1[8] + arTMR_Val3[8]);
    aiTMR_HealthMode[8] := 2;
ELSIF abTMR_Ch1Valid[8] THEN
    arTMR_Voted[8] := arTMR_Val1[8];
    aiTMR_HealthMode[8] := 1;
ELSIF abTMR_Ch2Valid[8] THEN
    arTMR_Voted[8] := arTMR_Val2[8];
    aiTMR_HealthMode[8] := 1;
ELSIF abTMR_Ch3Valid[8] THEN
    arTMR_Voted[8] := arTMR_Val3[8];
    aiTMR_HealthMode[8] := 1;
ELSE
    (* 0oo3 total triad loss: bumpless last-good hold *)
    arTMR_Voted[8] := arTMR_PrevVoted[8];
    aiTMR_HealthMode[8] := 0;
END_IF;
(* Bumpless transition smoothing filter for Triad 08 *)
IF aiTMR_HealthMode[8] < 3 THEN
    arTMR_Voted[8] := arTMR_PrevVoted[8] + 0.35 * (arTMR_Voted[8] - arTMR_PrevVoted[8]);
END_IF;
arTMR_PrevVoted[8] := arTMR_Voted[8];

(* --- TMR TRIAD 09: Phase C Hydraulic Mast Position LVDT [mm] 2oo3 Voting & Discrepancy Logic --- *)
abTMR_Ch1Valid[9] := (arTMR_Val1[9] >= arTMR_MinLim[9]) AND (arTMR_Val1[9] <= arTMR_MaxLim[9]);
abTMR_Ch2Valid[9] := (arTMR_Val2[9] >= arTMR_MinLim[9]) AND (arTMR_Val2[9] <= arTMR_MaxLim[9]);
abTMR_Ch3Valid[9] := (arTMR_Val3[9] >= arTMR_MinLim[9]) AND (arTMR_Val3[9] <= arTMR_MaxLim[9]);

(* Pairwise 1-2 Discrepancy Monitoring [mm] *)
IF abTMR_Ch1Valid[9] AND abTMR_Ch2Valid[9] THEN
    IF ABS(arTMR_Val1[9] - arTMR_Val2[9]) > arTMR_DiscrepTol[9] THEN
        arTMR_DiscrepTimer12_ms[9] := arTMR_DiscrepTimer12_ms[9] + rScanTime_ms;
        IF arTMR_DiscrepTimer12_ms[9] >= rTMR_DiscrepDelay_ms THEN
            arTMR_DiscrepTimer12_ms[9] := rTMR_DiscrepDelay_ms;
            abTMR_DiscrepFault12[9] := TRUE;
        END_IF;
    ELSE
        arTMR_DiscrepTimer12_ms[9] := MAX(0.0, arTMR_DiscrepTimer12_ms[9] - rScanTime_ms);
        IF bResetFaultsEdge THEN
            abTMR_DiscrepFault12[9] := FALSE;
        END_IF;
    END_IF;
ELSE
    arTMR_DiscrepTimer12_ms[9] := 0.0;
END_IF;

(* Pairwise 2-3 Discrepancy Monitoring [mm] *)
IF abTMR_Ch2Valid[9] AND abTMR_Ch3Valid[9] THEN
    IF ABS(arTMR_Val2[9] - arTMR_Val3[9]) > arTMR_DiscrepTol[9] THEN
        arTMR_DiscrepTimer23_ms[9] := arTMR_DiscrepTimer23_ms[9] + rScanTime_ms;
        IF arTMR_DiscrepTimer23_ms[9] >= rTMR_DiscrepDelay_ms THEN
            arTMR_DiscrepTimer23_ms[9] := rTMR_DiscrepDelay_ms;
            abTMR_DiscrepFault23[9] := TRUE;
        END_IF;
    ELSE
        arTMR_DiscrepTimer23_ms[9] := MAX(0.0, arTMR_DiscrepTimer23_ms[9] - rScanTime_ms);
        IF bResetFaultsEdge THEN
            abTMR_DiscrepFault23[9] := FALSE;
        END_IF;
    END_IF;
ELSE
    arTMR_DiscrepTimer23_ms[9] := 0.0;
END_IF;

(* Pairwise 1-3 Discrepancy Monitoring [mm] *)
IF abTMR_Ch1Valid[9] AND abTMR_Ch3Valid[9] THEN
    IF ABS(arTMR_Val1[9] - arTMR_Val3[9]) > arTMR_DiscrepTol[9] THEN
        arTMR_DiscrepTimer13_ms[9] := arTMR_DiscrepTimer13_ms[9] + rScanTime_ms;
        IF arTMR_DiscrepTimer13_ms[9] >= rTMR_DiscrepDelay_ms THEN
            arTMR_DiscrepTimer13_ms[9] := rTMR_DiscrepDelay_ms;
            abTMR_DiscrepFault13[9] := TRUE;
        END_IF;
    ELSE
        arTMR_DiscrepTimer13_ms[9] := MAX(0.0, arTMR_DiscrepTimer13_ms[9] - rScanTime_ms);
        IF bResetFaultsEdge THEN
            abTMR_DiscrepFault13[9] := FALSE;
        END_IF;
    END_IF;
ELSE
    arTMR_DiscrepTimer13_ms[9] := 0.0;
END_IF;

(* Explicit 2oo3 Median / Degraded 2oo2 / 1oo3 Bumpless Arbitration for Triad 09 *)
IF abTMR_Ch1Valid[9] AND abTMR_Ch2Valid[9] AND abTMR_Ch3Valid[9] THEN
    IF abTMR_DiscrepFault12[9] AND abTMR_DiscrepFault13[9] AND NOT abTMR_DiscrepFault23[9] THEN
        (* Channel 1 outlier isolated -> degraded 2oo2 average of Ch2 and Ch3 *)
        arTMR_Voted[9] := 0.5 * (arTMR_Val2[9] + arTMR_Val3[9]);
        aiTMR_HealthMode[9] := 2;
    ELSIF abTMR_DiscrepFault12[9] AND abTMR_DiscrepFault23[9] AND NOT abTMR_DiscrepFault13[9] THEN
        (* Channel 2 outlier isolated -> degraded 2oo2 average of Ch1 and Ch3 *)
        arTMR_Voted[9] := 0.5 * (arTMR_Val1[9] + arTMR_Val3[9]);
        aiTMR_HealthMode[9] := 2;
    ELSIF abTMR_DiscrepFault13[9] AND abTMR_DiscrepFault23[9] AND NOT abTMR_DiscrepFault12[9] THEN
        (* Channel 3 outlier isolated -> degraded 2oo2 average of Ch1 and Ch2 *)
        arTMR_Voted[9] := 0.5 * (arTMR_Val1[9] + arTMR_Val2[9]);
        aiTMR_HealthMode[9] := 2;
    ELSE
        (* Full 3oo3 healthy: select exact mathematical median of Ch1, Ch2, Ch3 *)
        IF (arTMR_Val1[9] >= arTMR_Val2[9]) AND (arTMR_Val1[9] <= arTMR_Val3[9]) OR
           (arTMR_Val1[9] <= arTMR_Val2[9]) AND (arTMR_Val1[9] >= arTMR_Val3[9]) THEN
            arTMR_Voted[9] := arTMR_Val1[9];
        ELSIF (arTMR_Val2[9] >= arTMR_Val1[9]) AND (arTMR_Val2[9] <= arTMR_Val3[9]) OR
              (arTMR_Val2[9] <= arTMR_Val1[9]) AND (arTMR_Val2[9] >= arTMR_Val3[9]) THEN
            arTMR_Voted[9] := arTMR_Val2[9];
        ELSE
            arTMR_Voted[9] := arTMR_Val3[9];
        END_IF;
        aiTMR_HealthMode[9] := 3;
    END_IF;
ELSIF abTMR_Ch1Valid[9] AND abTMR_Ch2Valid[9] THEN
    arTMR_Voted[9] := 0.5 * (arTMR_Val1[9] + arTMR_Val2[9]);
    aiTMR_HealthMode[9] := 2;
ELSIF abTMR_Ch2Valid[9] AND abTMR_Ch3Valid[9] THEN
    arTMR_Voted[9] := 0.5 * (arTMR_Val2[9] + arTMR_Val3[9]);
    aiTMR_HealthMode[9] := 2;
ELSIF abTMR_Ch1Valid[9] AND abTMR_Ch3Valid[9] THEN
    arTMR_Voted[9] := 0.5 * (arTMR_Val1[9] + arTMR_Val3[9]);
    aiTMR_HealthMode[9] := 2;
ELSIF abTMR_Ch1Valid[9] THEN
    arTMR_Voted[9] := arTMR_Val1[9];
    aiTMR_HealthMode[9] := 1;
ELSIF abTMR_Ch2Valid[9] THEN
    arTMR_Voted[9] := arTMR_Val2[9];
    aiTMR_HealthMode[9] := 1;
ELSIF abTMR_Ch3Valid[9] THEN
    arTMR_Voted[9] := arTMR_Val3[9];
    aiTMR_HealthMode[9] := 1;
ELSE
    (* 0oo3 total triad loss: bumpless last-good hold *)
    arTMR_Voted[9] := arTMR_PrevVoted[9];
    aiTMR_HealthMode[9] := 0;
END_IF;
(* Bumpless transition smoothing filter for Triad 09 *)
IF aiTMR_HealthMode[9] < 3 THEN
    arTMR_Voted[9] := arTMR_PrevVoted[9] + 0.35 * (arTMR_Voted[9] - arTMR_PrevVoted[9]);
END_IF;
arTMR_PrevVoted[9] := arTMR_Voted[9];

(* --- TMR TRIAD 10: Phase A Hydraulic Load Pressure [bar] 2oo3 Voting & Discrepancy Logic --- *)
abTMR_Ch1Valid[10] := (arTMR_Val1[10] >= arTMR_MinLim[10]) AND (arTMR_Val1[10] <= arTMR_MaxLim[10]);
abTMR_Ch2Valid[10] := (arTMR_Val2[10] >= arTMR_MinLim[10]) AND (arTMR_Val2[10] <= arTMR_MaxLim[10]);
abTMR_Ch3Valid[10] := (arTMR_Val3[10] >= arTMR_MinLim[10]) AND (arTMR_Val3[10] <= arTMR_MaxLim[10]);

(* Pairwise 1-2 Discrepancy Monitoring [bar] *)
IF abTMR_Ch1Valid[10] AND abTMR_Ch2Valid[10] THEN
    IF ABS(arTMR_Val1[10] - arTMR_Val2[10]) > arTMR_DiscrepTol[10] THEN
        arTMR_DiscrepTimer12_ms[10] := arTMR_DiscrepTimer12_ms[10] + rScanTime_ms;
        IF arTMR_DiscrepTimer12_ms[10] >= rTMR_DiscrepDelay_ms THEN
            arTMR_DiscrepTimer12_ms[10] := rTMR_DiscrepDelay_ms;
            abTMR_DiscrepFault12[10] := TRUE;
        END_IF;
    ELSE
        arTMR_DiscrepTimer12_ms[10] := MAX(0.0, arTMR_DiscrepTimer12_ms[10] - rScanTime_ms);
        IF bResetFaultsEdge THEN
            abTMR_DiscrepFault12[10] := FALSE;
        END_IF;
    END_IF;
ELSE
    arTMR_DiscrepTimer12_ms[10] := 0.0;
END_IF;

(* Pairwise 2-3 Discrepancy Monitoring [bar] *)
IF abTMR_Ch2Valid[10] AND abTMR_Ch3Valid[10] THEN
    IF ABS(arTMR_Val2[10] - arTMR_Val3[10]) > arTMR_DiscrepTol[10] THEN
        arTMR_DiscrepTimer23_ms[10] := arTMR_DiscrepTimer23_ms[10] + rScanTime_ms;
        IF arTMR_DiscrepTimer23_ms[10] >= rTMR_DiscrepDelay_ms THEN
            arTMR_DiscrepTimer23_ms[10] := rTMR_DiscrepDelay_ms;
            abTMR_DiscrepFault23[10] := TRUE;
        END_IF;
    ELSE
        arTMR_DiscrepTimer23_ms[10] := MAX(0.0, arTMR_DiscrepTimer23_ms[10] - rScanTime_ms);
        IF bResetFaultsEdge THEN
            abTMR_DiscrepFault23[10] := FALSE;
        END_IF;
    END_IF;
ELSE
    arTMR_DiscrepTimer23_ms[10] := 0.0;
END_IF;

(* Pairwise 1-3 Discrepancy Monitoring [bar] *)
IF abTMR_Ch1Valid[10] AND abTMR_Ch3Valid[10] THEN
    IF ABS(arTMR_Val1[10] - arTMR_Val3[10]) > arTMR_DiscrepTol[10] THEN
        arTMR_DiscrepTimer13_ms[10] := arTMR_DiscrepTimer13_ms[10] + rScanTime_ms;
        IF arTMR_DiscrepTimer13_ms[10] >= rTMR_DiscrepDelay_ms THEN
            arTMR_DiscrepTimer13_ms[10] := rTMR_DiscrepDelay_ms;
            abTMR_DiscrepFault13[10] := TRUE;
        END_IF;
    ELSE
        arTMR_DiscrepTimer13_ms[10] := MAX(0.0, arTMR_DiscrepTimer13_ms[10] - rScanTime_ms);
        IF bResetFaultsEdge THEN
            abTMR_DiscrepFault13[10] := FALSE;
        END_IF;
    END_IF;
ELSE
    arTMR_DiscrepTimer13_ms[10] := 0.0;
END_IF;

(* Explicit 2oo3 Median / Degraded 2oo2 / 1oo3 Bumpless Arbitration for Triad 10 *)
IF abTMR_Ch1Valid[10] AND abTMR_Ch2Valid[10] AND abTMR_Ch3Valid[10] THEN
    IF abTMR_DiscrepFault12[10] AND abTMR_DiscrepFault13[10] AND NOT abTMR_DiscrepFault23[10] THEN
        (* Channel 1 outlier isolated -> degraded 2oo2 average of Ch2 and Ch3 *)
        arTMR_Voted[10] := 0.5 * (arTMR_Val2[10] + arTMR_Val3[10]);
        aiTMR_HealthMode[10] := 2;
    ELSIF abTMR_DiscrepFault12[10] AND abTMR_DiscrepFault23[10] AND NOT abTMR_DiscrepFault13[10] THEN
        (* Channel 2 outlier isolated -> degraded 2oo2 average of Ch1 and Ch3 *)
        arTMR_Voted[10] := 0.5 * (arTMR_Val1[10] + arTMR_Val3[10]);
        aiTMR_HealthMode[10] := 2;
    ELSIF abTMR_DiscrepFault13[10] AND abTMR_DiscrepFault23[10] AND NOT abTMR_DiscrepFault12[10] THEN
        (* Channel 3 outlier isolated -> degraded 2oo2 average of Ch1 and Ch2 *)
        arTMR_Voted[10] := 0.5 * (arTMR_Val1[10] + arTMR_Val2[10]);
        aiTMR_HealthMode[10] := 2;
    ELSE
        (* Full 3oo3 healthy: select exact mathematical median of Ch1, Ch2, Ch3 *)
        IF (arTMR_Val1[10] >= arTMR_Val2[10]) AND (arTMR_Val1[10] <= arTMR_Val3[10]) OR
           (arTMR_Val1[10] <= arTMR_Val2[10]) AND (arTMR_Val1[10] >= arTMR_Val3[10]) THEN
            arTMR_Voted[10] := arTMR_Val1[10];
        ELSIF (arTMR_Val2[10] >= arTMR_Val1[10]) AND (arTMR_Val2[10] <= arTMR_Val3[10]) OR
              (arTMR_Val2[10] <= arTMR_Val1[10]) AND (arTMR_Val2[10] >= arTMR_Val3[10]) THEN
            arTMR_Voted[10] := arTMR_Val2[10];
        ELSE
            arTMR_Voted[10] := arTMR_Val3[10];
        END_IF;
        aiTMR_HealthMode[10] := 3;
    END_IF;
ELSIF abTMR_Ch1Valid[10] AND abTMR_Ch2Valid[10] THEN
    arTMR_Voted[10] := 0.5 * (arTMR_Val1[10] + arTMR_Val2[10]);
    aiTMR_HealthMode[10] := 2;
ELSIF abTMR_Ch2Valid[10] AND abTMR_Ch3Valid[10] THEN
    arTMR_Voted[10] := 0.5 * (arTMR_Val2[10] + arTMR_Val3[10]);
    aiTMR_HealthMode[10] := 2;
ELSIF abTMR_Ch1Valid[10] AND abTMR_Ch3Valid[10] THEN
    arTMR_Voted[10] := 0.5 * (arTMR_Val1[10] + arTMR_Val3[10]);
    aiTMR_HealthMode[10] := 2;
ELSIF abTMR_Ch1Valid[10] THEN
    arTMR_Voted[10] := arTMR_Val1[10];
    aiTMR_HealthMode[10] := 1;
ELSIF abTMR_Ch2Valid[10] THEN
    arTMR_Voted[10] := arTMR_Val2[10];
    aiTMR_HealthMode[10] := 1;
ELSIF abTMR_Ch3Valid[10] THEN
    arTMR_Voted[10] := arTMR_Val3[10];
    aiTMR_HealthMode[10] := 1;
ELSE
    (* 0oo3 total triad loss: bumpless last-good hold *)
    arTMR_Voted[10] := arTMR_PrevVoted[10];
    aiTMR_HealthMode[10] := 0;
END_IF;
(* Bumpless transition smoothing filter for Triad 10 *)
IF aiTMR_HealthMode[10] < 3 THEN
    arTMR_Voted[10] := arTMR_PrevVoted[10] + 0.25 * (arTMR_Voted[10] - arTMR_PrevVoted[10]);
END_IF;
arTMR_PrevVoted[10] := arTMR_Voted[10];

(* --- TMR TRIAD 11: Phase B Hydraulic Load Pressure [bar] 2oo3 Voting & Discrepancy Logic --- *)
abTMR_Ch1Valid[11] := (arTMR_Val1[11] >= arTMR_MinLim[11]) AND (arTMR_Val1[11] <= arTMR_MaxLim[11]);
abTMR_Ch2Valid[11] := (arTMR_Val2[11] >= arTMR_MinLim[11]) AND (arTMR_Val2[11] <= arTMR_MaxLim[11]);
abTMR_Ch3Valid[11] := (arTMR_Val3[11] >= arTMR_MinLim[11]) AND (arTMR_Val3[11] <= arTMR_MaxLim[11]);

(* Pairwise 1-2 Discrepancy Monitoring [bar] *)
IF abTMR_Ch1Valid[11] AND abTMR_Ch2Valid[11] THEN
    IF ABS(arTMR_Val1[11] - arTMR_Val2[11]) > arTMR_DiscrepTol[11] THEN
        arTMR_DiscrepTimer12_ms[11] := arTMR_DiscrepTimer12_ms[11] + rScanTime_ms;
        IF arTMR_DiscrepTimer12_ms[11] >= rTMR_DiscrepDelay_ms THEN
            arTMR_DiscrepTimer12_ms[11] := rTMR_DiscrepDelay_ms;
            abTMR_DiscrepFault12[11] := TRUE;
        END_IF;
    ELSE
        arTMR_DiscrepTimer12_ms[11] := MAX(0.0, arTMR_DiscrepTimer12_ms[11] - rScanTime_ms);
        IF bResetFaultsEdge THEN
            abTMR_DiscrepFault12[11] := FALSE;
        END_IF;
    END_IF;
ELSE
    arTMR_DiscrepTimer12_ms[11] := 0.0;
END_IF;

(* Pairwise 2-3 Discrepancy Monitoring [bar] *)
IF abTMR_Ch2Valid[11] AND abTMR_Ch3Valid[11] THEN
    IF ABS(arTMR_Val2[11] - arTMR_Val3[11]) > arTMR_DiscrepTol[11] THEN
        arTMR_DiscrepTimer23_ms[11] := arTMR_DiscrepTimer23_ms[11] + rScanTime_ms;
        IF arTMR_DiscrepTimer23_ms[11] >= rTMR_DiscrepDelay_ms THEN
            arTMR_DiscrepTimer23_ms[11] := rTMR_DiscrepDelay_ms;
            abTMR_DiscrepFault23[11] := TRUE;
        END_IF;
    ELSE
        arTMR_DiscrepTimer23_ms[11] := MAX(0.0, arTMR_DiscrepTimer23_ms[11] - rScanTime_ms);
        IF bResetFaultsEdge THEN
            abTMR_DiscrepFault23[11] := FALSE;
        END_IF;
    END_IF;
ELSE
    arTMR_DiscrepTimer23_ms[11] := 0.0;
END_IF;

(* Pairwise 1-3 Discrepancy Monitoring [bar] *)
IF abTMR_Ch1Valid[11] AND abTMR_Ch3Valid[11] THEN
    IF ABS(arTMR_Val1[11] - arTMR_Val3[11]) > arTMR_DiscrepTol[11] THEN
        arTMR_DiscrepTimer13_ms[11] := arTMR_DiscrepTimer13_ms[11] + rScanTime_ms;
        IF arTMR_DiscrepTimer13_ms[11] >= rTMR_DiscrepDelay_ms THEN
            arTMR_DiscrepTimer13_ms[11] := rTMR_DiscrepDelay_ms;
            abTMR_DiscrepFault13[11] := TRUE;
        END_IF;
    ELSE
        arTMR_DiscrepTimer13_ms[11] := MAX(0.0, arTMR_DiscrepTimer13_ms[11] - rScanTime_ms);
        IF bResetFaultsEdge THEN
            abTMR_DiscrepFault13[11] := FALSE;
        END_IF;
    END_IF;
ELSE
    arTMR_DiscrepTimer13_ms[11] := 0.0;
END_IF;

(* Explicit 2oo3 Median / Degraded 2oo2 / 1oo3 Bumpless Arbitration for Triad 11 *)
IF abTMR_Ch1Valid[11] AND abTMR_Ch2Valid[11] AND abTMR_Ch3Valid[11] THEN
    IF abTMR_DiscrepFault12[11] AND abTMR_DiscrepFault13[11] AND NOT abTMR_DiscrepFault23[11] THEN
        (* Channel 1 outlier isolated -> degraded 2oo2 average of Ch2 and Ch3 *)
        arTMR_Voted[11] := 0.5 * (arTMR_Val2[11] + arTMR_Val3[11]);
        aiTMR_HealthMode[11] := 2;
    ELSIF abTMR_DiscrepFault12[11] AND abTMR_DiscrepFault23[11] AND NOT abTMR_DiscrepFault13[11] THEN
        (* Channel 2 outlier isolated -> degraded 2oo2 average of Ch1 and Ch3 *)
        arTMR_Voted[11] := 0.5 * (arTMR_Val1[11] + arTMR_Val3[11]);
        aiTMR_HealthMode[11] := 2;
    ELSIF abTMR_DiscrepFault13[11] AND abTMR_DiscrepFault23[11] AND NOT abTMR_DiscrepFault12[11] THEN
        (* Channel 3 outlier isolated -> degraded 2oo2 average of Ch1 and Ch2 *)
        arTMR_Voted[11] := 0.5 * (arTMR_Val1[11] + arTMR_Val2[11]);
        aiTMR_HealthMode[11] := 2;
    ELSE
        (* Full 3oo3 healthy: select exact mathematical median of Ch1, Ch2, Ch3 *)
        IF (arTMR_Val1[11] >= arTMR_Val2[11]) AND (arTMR_Val1[11] <= arTMR_Val3[11]) OR
           (arTMR_Val1[11] <= arTMR_Val2[11]) AND (arTMR_Val1[11] >= arTMR_Val3[11]) THEN
            arTMR_Voted[11] := arTMR_Val1[11];
        ELSIF (arTMR_Val2[11] >= arTMR_Val1[11]) AND (arTMR_Val2[11] <= arTMR_Val3[11]) OR
              (arTMR_Val2[11] <= arTMR_Val1[11]) AND (arTMR_Val2[11] >= arTMR_Val3[11]) THEN
            arTMR_Voted[11] := arTMR_Val2[11];
        ELSE
            arTMR_Voted[11] := arTMR_Val3[11];
        END_IF;
        aiTMR_HealthMode[11] := 3;
    END_IF;
ELSIF abTMR_Ch1Valid[11] AND abTMR_Ch2Valid[11] THEN
    arTMR_Voted[11] := 0.5 * (arTMR_Val1[11] + arTMR_Val2[11]);
    aiTMR_HealthMode[11] := 2;
ELSIF abTMR_Ch2Valid[11] AND abTMR_Ch3Valid[11] THEN
    arTMR_Voted[11] := 0.5 * (arTMR_Val2[11] + arTMR_Val3[11]);
    aiTMR_HealthMode[11] := 2;
ELSIF abTMR_Ch1Valid[11] AND abTMR_Ch3Valid[11] THEN
    arTMR_Voted[11] := 0.5 * (arTMR_Val1[11] + arTMR_Val3[11]);
    aiTMR_HealthMode[11] := 2;
ELSIF abTMR_Ch1Valid[11] THEN
    arTMR_Voted[11] := arTMR_Val1[11];
    aiTMR_HealthMode[11] := 1;
ELSIF abTMR_Ch2Valid[11] THEN
    arTMR_Voted[11] := arTMR_Val2[11];
    aiTMR_HealthMode[11] := 1;
ELSIF abTMR_Ch3Valid[11] THEN
    arTMR_Voted[11] := arTMR_Val3[11];
    aiTMR_HealthMode[11] := 1;
ELSE
    (* 0oo3 total triad loss: bumpless last-good hold *)
    arTMR_Voted[11] := arTMR_PrevVoted[11];
    aiTMR_HealthMode[11] := 0;
END_IF;
(* Bumpless transition smoothing filter for Triad 11 *)
IF aiTMR_HealthMode[11] < 3 THEN
    arTMR_Voted[11] := arTMR_PrevVoted[11] + 0.25 * (arTMR_Voted[11] - arTMR_PrevVoted[11]);
END_IF;
arTMR_PrevVoted[11] := arTMR_Voted[11];

(* --- TMR TRIAD 12: Phase C Hydraulic Load Pressure [bar] 2oo3 Voting & Discrepancy Logic --- *)
abTMR_Ch1Valid[12] := (arTMR_Val1[12] >= arTMR_MinLim[12]) AND (arTMR_Val1[12] <= arTMR_MaxLim[12]);
abTMR_Ch2Valid[12] := (arTMR_Val2[12] >= arTMR_MinLim[12]) AND (arTMR_Val2[12] <= arTMR_MaxLim[12]);
abTMR_Ch3Valid[12] := (arTMR_Val3[12] >= arTMR_MinLim[12]) AND (arTMR_Val3[12] <= arTMR_MaxLim[12]);

(* Pairwise 1-2 Discrepancy Monitoring [bar] *)
IF abTMR_Ch1Valid[12] AND abTMR_Ch2Valid[12] THEN
    IF ABS(arTMR_Val1[12] - arTMR_Val2[12]) > arTMR_DiscrepTol[12] THEN
        arTMR_DiscrepTimer12_ms[12] := arTMR_DiscrepTimer12_ms[12] + rScanTime_ms;
        IF arTMR_DiscrepTimer12_ms[12] >= rTMR_DiscrepDelay_ms THEN
            arTMR_DiscrepTimer12_ms[12] := rTMR_DiscrepDelay_ms;
            abTMR_DiscrepFault12[12] := TRUE;
        END_IF;
    ELSE
        arTMR_DiscrepTimer12_ms[12] := MAX(0.0, arTMR_DiscrepTimer12_ms[12] - rScanTime_ms);
        IF bResetFaultsEdge THEN
            abTMR_DiscrepFault12[12] := FALSE;
        END_IF;
    END_IF;
ELSE
    arTMR_DiscrepTimer12_ms[12] := 0.0;
END_IF;

(* Pairwise 2-3 Discrepancy Monitoring [bar] *)
IF abTMR_Ch2Valid[12] AND abTMR_Ch3Valid[12] THEN
    IF ABS(arTMR_Val2[12] - arTMR_Val3[12]) > arTMR_DiscrepTol[12] THEN
        arTMR_DiscrepTimer23_ms[12] := arTMR_DiscrepTimer23_ms[12] + rScanTime_ms;
        IF arTMR_DiscrepTimer23_ms[12] >= rTMR_DiscrepDelay_ms THEN
            arTMR_DiscrepTimer23_ms[12] := rTMR_DiscrepDelay_ms;
            abTMR_DiscrepFault23[12] := TRUE;
        END_IF;
    ELSE
        arTMR_DiscrepTimer23_ms[12] := MAX(0.0, arTMR_DiscrepTimer23_ms[12] - rScanTime_ms);
        IF bResetFaultsEdge THEN
            abTMR_DiscrepFault23[12] := FALSE;
        END_IF;
    END_IF;
ELSE
    arTMR_DiscrepTimer23_ms[12] := 0.0;
END_IF;

(* Pairwise 1-3 Discrepancy Monitoring [bar] *)
IF abTMR_Ch1Valid[12] AND abTMR_Ch3Valid[12] THEN
    IF ABS(arTMR_Val1[12] - arTMR_Val3[12]) > arTMR_DiscrepTol[12] THEN
        arTMR_DiscrepTimer13_ms[12] := arTMR_DiscrepTimer13_ms[12] + rScanTime_ms;
        IF arTMR_DiscrepTimer13_ms[12] >= rTMR_DiscrepDelay_ms THEN
            arTMR_DiscrepTimer13_ms[12] := rTMR_DiscrepDelay_ms;
            abTMR_DiscrepFault13[12] := TRUE;
        END_IF;
    ELSE
        arTMR_DiscrepTimer13_ms[12] := MAX(0.0, arTMR_DiscrepTimer13_ms[12] - rScanTime_ms);
        IF bResetFaultsEdge THEN
            abTMR_DiscrepFault13[12] := FALSE;
        END_IF;
    END_IF;
ELSE
    arTMR_DiscrepTimer13_ms[12] := 0.0;
END_IF;

(* Explicit 2oo3 Median / Degraded 2oo2 / 1oo3 Bumpless Arbitration for Triad 12 *)
IF abTMR_Ch1Valid[12] AND abTMR_Ch2Valid[12] AND abTMR_Ch3Valid[12] THEN
    IF abTMR_DiscrepFault12[12] AND abTMR_DiscrepFault13[12] AND NOT abTMR_DiscrepFault23[12] THEN
        (* Channel 1 outlier isolated -> degraded 2oo2 average of Ch2 and Ch3 *)
        arTMR_Voted[12] := 0.5 * (arTMR_Val2[12] + arTMR_Val3[12]);
        aiTMR_HealthMode[12] := 2;
    ELSIF abTMR_DiscrepFault12[12] AND abTMR_DiscrepFault23[12] AND NOT abTMR_DiscrepFault13[12] THEN
        (* Channel 2 outlier isolated -> degraded 2oo2 average of Ch1 and Ch3 *)
        arTMR_Voted[12] := 0.5 * (arTMR_Val1[12] + arTMR_Val3[12]);
        aiTMR_HealthMode[12] := 2;
    ELSIF abTMR_DiscrepFault13[12] AND abTMR_DiscrepFault23[12] AND NOT abTMR_DiscrepFault12[12] THEN
        (* Channel 3 outlier isolated -> degraded 2oo2 average of Ch1 and Ch2 *)
        arTMR_Voted[12] := 0.5 * (arTMR_Val1[12] + arTMR_Val2[12]);
        aiTMR_HealthMode[12] := 2;
    ELSE
        (* Full 3oo3 healthy: select exact mathematical median of Ch1, Ch2, Ch3 *)
        IF (arTMR_Val1[12] >= arTMR_Val2[12]) AND (arTMR_Val1[12] <= arTMR_Val3[12]) OR
           (arTMR_Val1[12] <= arTMR_Val2[12]) AND (arTMR_Val1[12] >= arTMR_Val3[12]) THEN
            arTMR_Voted[12] := arTMR_Val1[12];
        ELSIF (arTMR_Val2[12] >= arTMR_Val1[12]) AND (arTMR_Val2[12] <= arTMR_Val3[12]) OR
              (arTMR_Val2[12] <= arTMR_Val1[12]) AND (arTMR_Val2[12] >= arTMR_Val3[12]) THEN
            arTMR_Voted[12] := arTMR_Val2[12];
        ELSE
            arTMR_Voted[12] := arTMR_Val3[12];
        END_IF;
        aiTMR_HealthMode[12] := 3;
    END_IF;
ELSIF abTMR_Ch1Valid[12] AND abTMR_Ch2Valid[12] THEN
    arTMR_Voted[12] := 0.5 * (arTMR_Val1[12] + arTMR_Val2[12]);
    aiTMR_HealthMode[12] := 2;
ELSIF abTMR_Ch2Valid[12] AND abTMR_Ch3Valid[12] THEN
    arTMR_Voted[12] := 0.5 * (arTMR_Val2[12] + arTMR_Val3[12]);
    aiTMR_HealthMode[12] := 2;
ELSIF abTMR_Ch1Valid[12] AND abTMR_Ch3Valid[12] THEN
    arTMR_Voted[12] := 0.5 * (arTMR_Val1[12] + arTMR_Val3[12]);
    aiTMR_HealthMode[12] := 2;
ELSIF abTMR_Ch1Valid[12] THEN
    arTMR_Voted[12] := arTMR_Val1[12];
    aiTMR_HealthMode[12] := 1;
ELSIF abTMR_Ch2Valid[12] THEN
    arTMR_Voted[12] := arTMR_Val2[12];
    aiTMR_HealthMode[12] := 1;
ELSIF abTMR_Ch3Valid[12] THEN
    arTMR_Voted[12] := arTMR_Val3[12];
    aiTMR_HealthMode[12] := 1;
ELSE
    (* 0oo3 total triad loss: bumpless last-good hold *)
    arTMR_Voted[12] := arTMR_PrevVoted[12];
    aiTMR_HealthMode[12] := 0;
END_IF;
(* Bumpless transition smoothing filter for Triad 12 *)
IF aiTMR_HealthMode[12] < 3 THEN
    arTMR_Voted[12] := arTMR_PrevVoted[12] + 0.25 * (arTMR_Voted[12] - arTMR_PrevVoted[12]);
END_IF;
arTMR_PrevVoted[12] := arTMR_Voted[12];

(* Export Voted Process Signals *)
rVotedVoltA_V     := arTMR_Voted[1];
rVotedVoltB_V     := arTMR_Voted[2];
rVotedVoltC_V     := arTMR_Voted[3];
rVotedCurrA_kA    := arTMR_Voted[4];
rVotedCurrB_kA    := arTMR_Voted[5];
rVotedCurrC_kA    := arTMR_Voted[6];
rVotedMastPosA_mm := arTMR_Voted[7];
rVotedMastPosB_mm := arTMR_Voted[8];
rVotedMastPosC_mm := arTMR_Voted[9];
rVotedPressA_bar  := arTMR_Voted[10];
rVotedPressB_bar  := arTMR_Voted[11];
rVotedPressC_bar  := arTMR_Voted[12];

(* ==================================================================================================================== *)
(* PHASE 2: FIRST-PRINCIPLES CYBER-PHYSICAL STATE-SPACE ESTIMATION, FFT HARMONICS & FOAMY SLAG OBSERVER                 *)
(* ==================================================================================================================== *)

(* --- 2.1: 3-Phase Electro-Metallurgical Arc Impedance, Power & Cassie-Mayr Arc Length Physics --- *)
(* Phase A Arc Electrical & Cassie-Mayr Arc Length Calculation *)
IF rVotedCurrA_kA > 1.2 THEN
    rArcImpedanceA_mOhm := rVotedVoltA_V / rVotedCurrA_kA; (* V[V] / I[kA] = Z[mOhm] *)
    rArcResistA_mOhm := rArcImpedanceA_mOhm * COS(rPhaseAngleA_deg * 0.01745329); (* R = Z*cos(phi) [mOhm] *)
    rArcReactA_mOhm := rArcImpedanceA_mOhm * SIN(rPhaseAngleA_deg * 0.01745329); (* X = Z*sin(phi) [mOhm] *)
    rPowerA_MW := (rVotedVoltA_V * rVotedCurrA_kA * COS(rPhaseAngleA_deg * 0.01745329)) * 0.001; (* [MW] *)
    rReactA_MVAr := (rVotedVoltA_V * rVotedCurrA_kA * SIN(rPhaseAngleA_deg * 0.01745329)) * 0.001; (* [MVAr] *)
    (* Cassie-Mayr Arc Column Gradient: ~1.15 [V/mm] in air, ~1.35 [V/mm] under foamy slag; anode+cathode drop ~38 [V] *)
    rArcLengthEstA_mm := MAX(0.0, (rVotedVoltA_V - 38.0) / (1.15 + 0.0022 * rSlagHeightFiltered_mm)); (* [mm] *)
    bArcExtinctionA := FALSE;
ELSE
    rArcImpedanceA_mOhm := 50.0; (* Open-circuit arc extinction clamped [mOhm] *)
    rArcResistA_mOhm := 45.0;
    rArcReactA_mOhm := 21.8;
    rPowerA_MW := 0.0;
    rReactA_MVAr := 0.0;
    rArcLengthEstA_mm := 0.0;
    IF bPrimaryBreakerClosed_FB THEN
        bArcExtinctionA := TRUE;
    ELSE
        bArcExtinctionA := FALSE;
    END_IF;
END_IF;

(* Phase A 1 kHz FFT Harmonic & Asymmetric Rectification Observer *)
rVoltTHD_A_pct := SQRT((rVoltA_Harm2_pct * rVoltA_Harm2_pct) + (rVoltA_Harm3_pct * rVoltA_Harm3_pct) + (rVoltA_Harm5_pct * rVoltA_Harm5_pct) + (rVoltA_Harm7_pct * rVoltA_Harm7_pct)); (* [%] *)
rOddEvenRatio_A := (rVoltA_Harm3_pct + rVoltA_Harm5_pct + rVoltA_Harm7_pct) / MAX(0.25, rVoltA_Harm2_pct); (* Odd/Even harmonic ratio [-] *)
rArcStabilityIdx_A := 100.0 - (1.85 * rVoltTHD_A_pct) - (1.40 * rCurrA_HarmTHD_pct) - (0.65 * ABS(rArcDC_OffsetA_V)); (* [%] *)
IF rArcStabilityIdx_A < 0.0 THEN
    rArcStabilityIdx_A := 0.0;
ELSIF rArcStabilityIdx_A > 100.0 THEN
    rArcStabilityIdx_A := 100.0;
END_IF;
(* Scrap Cave-In Detection: Current > 1.38*Imax OR (Z < 1.65 [mOhm] AND V < 165 [V]) *)
IF bPrimaryBreakerClosed_FB AND ((rVotedCurrA_kA > 98.0) OR ((rArcImpedanceA_mOhm < 1.65) AND (rVotedVoltA_V < 165.0) AND (rVotedCurrA_kA > 25.0))) THEN
    bScrapCaveInA_Detected := TRUE;
ELSE
    bScrapCaveInA_Detected := FALSE;
END_IF;

(* Phase B Arc Electrical & Cassie-Mayr Arc Length Calculation *)
IF rVotedCurrB_kA > 1.2 THEN
    rArcImpedanceB_mOhm := rVotedVoltB_V / rVotedCurrB_kA; (* V[V] / I[kA] = Z[mOhm] *)
    rArcResistB_mOhm := rArcImpedanceB_mOhm * COS(rPhaseAngleB_deg * 0.01745329); (* R = Z*cos(phi) [mOhm] *)
    rArcReactB_mOhm := rArcImpedanceB_mOhm * SIN(rPhaseAngleB_deg * 0.01745329); (* X = Z*sin(phi) [mOhm] *)
    rPowerB_MW := (rVotedVoltB_V * rVotedCurrB_kA * COS(rPhaseAngleB_deg * 0.01745329)) * 0.001; (* [MW] *)
    rReactB_MVAr := (rVotedVoltB_V * rVotedCurrB_kA * SIN(rPhaseAngleB_deg * 0.01745329)) * 0.001; (* [MVAr] *)
    (* Cassie-Mayr Arc Column Gradient: ~1.15 [V/mm] in air, ~1.35 [V/mm] under foamy slag; anode+cathode drop ~38 [V] *)
    rArcLengthEstB_mm := MAX(0.0, (rVotedVoltB_V - 38.0) / (1.15 + 0.0022 * rSlagHeightFiltered_mm)); (* [mm] *)
    bArcExtinctionB := FALSE;
ELSE
    rArcImpedanceB_mOhm := 50.0; (* Open-circuit arc extinction clamped [mOhm] *)
    rArcResistB_mOhm := 45.0;
    rArcReactB_mOhm := 21.8;
    rPowerB_MW := 0.0;
    rReactB_MVAr := 0.0;
    rArcLengthEstB_mm := 0.0;
    IF bPrimaryBreakerClosed_FB THEN
        bArcExtinctionB := TRUE;
    ELSE
        bArcExtinctionB := FALSE;
    END_IF;
END_IF;

(* Phase B 1 kHz FFT Harmonic & Asymmetric Rectification Observer *)
rVoltTHD_B_pct := SQRT((rVoltB_Harm2_pct * rVoltB_Harm2_pct) + (rVoltB_Harm3_pct * rVoltB_Harm3_pct) + (rVoltB_Harm5_pct * rVoltB_Harm5_pct) + (rVoltB_Harm7_pct * rVoltB_Harm7_pct)); (* [%] *)
rOddEvenRatio_B := (rVoltB_Harm3_pct + rVoltB_Harm5_pct + rVoltB_Harm7_pct) / MAX(0.25, rVoltB_Harm2_pct); (* Odd/Even harmonic ratio [-] *)
rArcStabilityIdx_B := 100.0 - (1.85 * rVoltTHD_B_pct) - (1.40 * rCurrB_HarmTHD_pct) - (0.65 * ABS(rArcDC_OffsetB_V)); (* [%] *)
IF rArcStabilityIdx_B < 0.0 THEN
    rArcStabilityIdx_B := 0.0;
ELSIF rArcStabilityIdx_B > 100.0 THEN
    rArcStabilityIdx_B := 100.0;
END_IF;
(* Scrap Cave-In Detection: Current > 1.38*Imax OR (Z < 1.65 [mOhm] AND V < 165 [V]) *)
IF bPrimaryBreakerClosed_FB AND ((rVotedCurrB_kA > 98.0) OR ((rArcImpedanceB_mOhm < 1.65) AND (rVotedVoltB_V < 165.0) AND (rVotedCurrB_kA > 25.0))) THEN
    bScrapCaveInB_Detected := TRUE;
ELSE
    bScrapCaveInB_Detected := FALSE;
END_IF;

(* Phase C Arc Electrical & Cassie-Mayr Arc Length Calculation *)
IF rVotedCurrC_kA > 1.2 THEN
    rArcImpedanceC_mOhm := rVotedVoltC_V / rVotedCurrC_kA; (* V[V] / I[kA] = Z[mOhm] *)
    rArcResistC_mOhm := rArcImpedanceC_mOhm * COS(rPhaseAngleC_deg * 0.01745329); (* R = Z*cos(phi) [mOhm] *)
    rArcReactC_mOhm := rArcImpedanceC_mOhm * SIN(rPhaseAngleC_deg * 0.01745329); (* X = Z*sin(phi) [mOhm] *)
    rPowerC_MW := (rVotedVoltC_V * rVotedCurrC_kA * COS(rPhaseAngleC_deg * 0.01745329)) * 0.001; (* [MW] *)
    rReactC_MVAr := (rVotedVoltC_V * rVotedCurrC_kA * SIN(rPhaseAngleC_deg * 0.01745329)) * 0.001; (* [MVAr] *)
    (* Cassie-Mayr Arc Column Gradient: ~1.15 [V/mm] in air, ~1.35 [V/mm] under foamy slag; anode+cathode drop ~38 [V] *)
    rArcLengthEstC_mm := MAX(0.0, (rVotedVoltC_V - 38.0) / (1.15 + 0.0022 * rSlagHeightFiltered_mm)); (* [mm] *)
    bArcExtinctionC := FALSE;
ELSE
    rArcImpedanceC_mOhm := 50.0; (* Open-circuit arc extinction clamped [mOhm] *)
    rArcResistC_mOhm := 45.0;
    rArcReactC_mOhm := 21.8;
    rPowerC_MW := 0.0;
    rReactC_MVAr := 0.0;
    rArcLengthEstC_mm := 0.0;
    IF bPrimaryBreakerClosed_FB THEN
        bArcExtinctionC := TRUE;
    ELSE
        bArcExtinctionC := FALSE;
    END_IF;
END_IF;

(* Phase C 1 kHz FFT Harmonic & Asymmetric Rectification Observer *)
rVoltTHD_C_pct := SQRT((rVoltC_Harm2_pct * rVoltC_Harm2_pct) + (rVoltC_Harm3_pct * rVoltC_Harm3_pct) + (rVoltC_Harm5_pct * rVoltC_Harm5_pct) + (rVoltC_Harm7_pct * rVoltC_Harm7_pct)); (* [%] *)
rOddEvenRatio_C := (rVoltC_Harm3_pct + rVoltC_Harm5_pct + rVoltC_Harm7_pct) / MAX(0.25, rVoltC_Harm2_pct); (* Odd/Even harmonic ratio [-] *)
rArcStabilityIdx_C := 100.0 - (1.85 * rVoltTHD_C_pct) - (1.40 * rCurrC_HarmTHD_pct) - (0.65 * ABS(rArcDC_OffsetC_V)); (* [%] *)
IF rArcStabilityIdx_C < 0.0 THEN
    rArcStabilityIdx_C := 0.0;
ELSIF rArcStabilityIdx_C > 100.0 THEN
    rArcStabilityIdx_C := 100.0;
END_IF;
(* Scrap Cave-In Detection: Current > 1.38*Imax OR (Z < 1.65 [mOhm] AND V < 165 [V]) *)
IF bPrimaryBreakerClosed_FB AND ((rVotedCurrC_kA > 98.0) OR ((rArcImpedanceC_mOhm < 1.65) AND (rVotedVoltC_V < 165.0) AND (rVotedCurrC_kA > 25.0))) THEN
    bScrapCaveInC_Detected := TRUE;
ELSE
    bScrapCaveInC_Detected := FALSE;
END_IF;

(* 3-Phase Composite Electrical Power Totals *)
rTotalActivePower_MW   := rPowerA_MW + rPowerB_MW + rPowerC_MW; (* [MW] *)
rTotalReactivePower_MVAr := rReactA_MVAr + rReactB_MVAr + rReactC_MVAr; (* [MVAr] *)
rTotalApparentPower_MVA := SQRT((rTotalActivePower_MW * rTotalActivePower_MW) + (rTotalReactivePower_MVAr * rTotalReactivePower_MVAr)); (* [MVA] *)
IF rTotalApparentPower_MVA > 0.5 THEN
    rPowerFactor_Avg := rTotalActivePower_MW / rTotalApparentPower_MVA; (* [-] *)
ELSE
    rPowerFactor_Avg := 0.0;
END_IF;

(* --- 2.2: Dynamic Foamy Slag Acoustic & 12-Panel Water-Cooled Thermal Heat-Flux Observer --- *)
(* Acoustic sound pressure drops from ~118 [dB] (open arc radiation) to ~84 [dB] (fully submerged arc in foamy slag) *)
rPanelLeakDiff_L_min := rPanelCoolingFlow_L_min - rPanelReturnFlow_L_min; (* [L/min] *)
rPanelHeatLoad_MW := rPanelCoolingFlow_L_min * 0.06976 * ((rPanelZone1_DeltaT_degC + rPanelZone2_DeltaT_degC + rPanelZone3_DeltaT_degC) / 3.0) * 0.001; (* [MW] *)

(* Estimate instantaneous foamy slag height [mm] from multi-zone acoustic attenuation, vibration & THD damping *)
rFoamySlagIndex_pct := 100.0 - 2.65 * (((rAcousticZoneA_dB + rAcousticZoneB_dB + rAcousticZoneC_dB) / 3.0) - 82.0)
                       - 1.80 * (rShellVibRMS_mm_s - 2.5) + 0.35 * (rCarbonInjRate_kg_min - 30.0); (* [%] *)
IF rFoamySlagIndex_pct < 0.0 THEN
    rFoamySlagIndex_pct := 0.0;
ELSIF rFoamySlagIndex_pct > 100.0 THEN
    rFoamySlagIndex_pct := 100.0;
END_IF;
rFoamySlagHeight_mm := 4.8 * rFoamySlagIndex_pct; (* 0..480 [mm] foamy slag blanket height *)
rSlagHeightFiltered_mm := rSlagHeightFiltered_mm + 0.08 * (rFoamySlagHeight_mm - rSlagHeightFiltered_mm); (* [mm] *)

(* --- 2.3: 32-Step OLTC Lookup & Melt-Profile Dynamic Impedance Setpoint Scheduling --- *)
IF (iOLTC_ActualTapStep >= 1) AND (iOLTC_ActualTapStep <= 32) THEN
    CASE iMeltProfileReq OF
        1: (* Bore-In Stage: higher impedance / shorter stable arc to protect roof panels *)
            rScheduledImpSP_A_mOhm := arOLTC_ImpedanceSP_mOhm[iOLTC_ActualTapStep] * 0.92;
        2: (* Main Scrap Meltdown: high active power transfer & rapid penetration *)
            rScheduledImpSP_A_mOhm := arOLTC_ImpedanceSP_mOhm[iOLTC_ActualTapStep] * 1.00;
        3: (* Flat Bath / Foamy Slag Submergence: longer high-voltage arc buried in slag *)
            rScheduledImpSP_A_mOhm := arOLTC_ImpedanceSP_mOhm[iOLTC_ActualTapStep] * 1.12;
        4: (* Refining & Superheating: tight arc length & low refractory index *)
            rScheduledImpSP_A_mOhm := arOLTC_ImpedanceSP_mOhm[iOLTC_ActualTapStep] * 0.96;
    ELSE
        rScheduledImpSP_A_mOhm := rTargetImpedanceSet_mOhm;
    END_CASE;
ELSE
    rScheduledImpSP_A_mOhm := rTargetImpedanceSet_mOhm;
END_IF;
(* Compensate phase impedance setpoint slightly for 3-phase hot-spot cooling thermal balance *)
rScheduledImpSP_B_mOhm := rScheduledImpSP_A_mOhm * (1.0 + 0.008 * (rPanelZone2_DeltaT_degC - rPanelZone1_DeltaT_degC)); (* [mOhm] *)
rScheduledImpSP_C_mOhm := rScheduledImpSP_A_mOhm * (1.0 + 0.008 * (rPanelZone3_DeltaT_degC - rPanelZone1_DeltaT_degC)); (* [mOhm] *)
rScheduledImpSP_A_mOhm := MAX(2.10, MIN(12.50, rScheduledImpSP_A_mOhm));
rScheduledImpSP_B_mOhm := MAX(2.10, MIN(12.50, rScheduledImpSP_B_mOhm));
rScheduledImpSP_C_mOhm := MAX(2.10, MIN(12.50, rScheduledImpSP_C_mOhm));

rImpErrA_mOhm := rArcImpedanceA_mOhm - rScheduledImpSP_A_mOhm; (* [mOhm] *)
rImpErrB_mOhm := rArcImpedanceB_mOhm - rScheduledImpSP_B_mOhm; (* [mOhm] *)
rImpErrC_mOhm := rArcImpedanceC_mOhm - rScheduledImpSP_C_mOhm; (* [mOhm] *)

(* --- 2.4: FULLY UNROLLED 8x8 DISCRETE STATE-SPACE OBSERVER (y_hat = C*x + D*u; x_next = A*x + B*u + L*(y - y_hat)) --- *)
arSS_U[1] := rValvePrevA_pct;
arSS_U[2] := rValvePrevB_pct;
arSS_U[3] := rValvePrevC_pct;
arSS_U[4] := INT_TO_REAL(iOLTC_ActualTapStep - 16) / 16.0;

arSS_Y_Meas[1] := rImpErrA_mOhm;
arSS_Y_Meas[2] := rImpErrB_mOhm;
arSS_Y_Meas[3] := rImpErrC_mOhm;
arSS_Y_Meas[4] := rVotedMastPosA_mm;
arSS_Y_Meas[5] := rVotedMastPosB_mm;
arSS_Y_Meas[6] := rVotedMastPosC_mm;
arSS_Y_Meas[7] := rSlagHeightFiltered_mm;
arSS_Y_Meas[8] := rPanelHeatLoad_MW;

(* Step 2.4.1: Explicitly Unrolled Output Prediction y_hat[1..8] = C*x_hat + D*u *)
arSS_Y_Hat[1] := (arSS_C[1,1] * arSS_X_Hat[1]) + (arSS_C[1,2] * arSS_X_Hat[2]) + (arSS_C[1,3] * arSS_X_Hat[3]) + (arSS_C[1,4] * arSS_X_Hat[4]) + (arSS_C[1,5] * arSS_X_Hat[5]) + (arSS_C[1,6] * arSS_X_Hat[6]) + (arSS_C[1,7] * arSS_X_Hat[7]) + (arSS_C[1,8] * arSS_X_Hat[8])
                 + (arSS_D[1,1] * arSS_U[1]) + (arSS_D[1,2] * arSS_U[2]) + (arSS_D[1,3] * arSS_U[3]) + (arSS_D[1,4] * arSS_U[4]);
arSS_Innov[1] := arSS_Y_Meas[1] - arSS_Y_Hat[1];
arSS_Y_Hat[2] := (arSS_C[2,1] * arSS_X_Hat[1]) + (arSS_C[2,2] * arSS_X_Hat[2]) + (arSS_C[2,3] * arSS_X_Hat[3]) + (arSS_C[2,4] * arSS_X_Hat[4]) + (arSS_C[2,5] * arSS_X_Hat[5]) + (arSS_C[2,6] * arSS_X_Hat[6]) + (arSS_C[2,7] * arSS_X_Hat[7]) + (arSS_C[2,8] * arSS_X_Hat[8])
                 + (arSS_D[2,1] * arSS_U[1]) + (arSS_D[2,2] * arSS_U[2]) + (arSS_D[2,3] * arSS_U[3]) + (arSS_D[2,4] * arSS_U[4]);
arSS_Innov[2] := arSS_Y_Meas[2] - arSS_Y_Hat[2];
arSS_Y_Hat[3] := (arSS_C[3,1] * arSS_X_Hat[1]) + (arSS_C[3,2] * arSS_X_Hat[2]) + (arSS_C[3,3] * arSS_X_Hat[3]) + (arSS_C[3,4] * arSS_X_Hat[4]) + (arSS_C[3,5] * arSS_X_Hat[5]) + (arSS_C[3,6] * arSS_X_Hat[6]) + (arSS_C[3,7] * arSS_X_Hat[7]) + (arSS_C[3,8] * arSS_X_Hat[8])
                 + (arSS_D[3,1] * arSS_U[1]) + (arSS_D[3,2] * arSS_U[2]) + (arSS_D[3,3] * arSS_U[3]) + (arSS_D[3,4] * arSS_U[4]);
arSS_Innov[3] := arSS_Y_Meas[3] - arSS_Y_Hat[3];
arSS_Y_Hat[4] := (arSS_C[4,1] * arSS_X_Hat[1]) + (arSS_C[4,2] * arSS_X_Hat[2]) + (arSS_C[4,3] * arSS_X_Hat[3]) + (arSS_C[4,4] * arSS_X_Hat[4]) + (arSS_C[4,5] * arSS_X_Hat[5]) + (arSS_C[4,6] * arSS_X_Hat[6]) + (arSS_C[4,7] * arSS_X_Hat[7]) + (arSS_C[4,8] * arSS_X_Hat[8])
                 + (arSS_D[4,1] * arSS_U[1]) + (arSS_D[4,2] * arSS_U[2]) + (arSS_D[4,3] * arSS_U[3]) + (arSS_D[4,4] * arSS_U[4]);
arSS_Innov[4] := arSS_Y_Meas[4] - arSS_Y_Hat[4];
arSS_Y_Hat[5] := (arSS_C[5,1] * arSS_X_Hat[1]) + (arSS_C[5,2] * arSS_X_Hat[2]) + (arSS_C[5,3] * arSS_X_Hat[3]) + (arSS_C[5,4] * arSS_X_Hat[4]) + (arSS_C[5,5] * arSS_X_Hat[5]) + (arSS_C[5,6] * arSS_X_Hat[6]) + (arSS_C[5,7] * arSS_X_Hat[7]) + (arSS_C[5,8] * arSS_X_Hat[8])
                 + (arSS_D[5,1] * arSS_U[1]) + (arSS_D[5,2] * arSS_U[2]) + (arSS_D[5,3] * arSS_U[3]) + (arSS_D[5,4] * arSS_U[4]);
arSS_Innov[5] := arSS_Y_Meas[5] - arSS_Y_Hat[5];
arSS_Y_Hat[6] := (arSS_C[6,1] * arSS_X_Hat[1]) + (arSS_C[6,2] * arSS_X_Hat[2]) + (arSS_C[6,3] * arSS_X_Hat[3]) + (arSS_C[6,4] * arSS_X_Hat[4]) + (arSS_C[6,5] * arSS_X_Hat[5]) + (arSS_C[6,6] * arSS_X_Hat[6]) + (arSS_C[6,7] * arSS_X_Hat[7]) + (arSS_C[6,8] * arSS_X_Hat[8])
                 + (arSS_D[6,1] * arSS_U[1]) + (arSS_D[6,2] * arSS_U[2]) + (arSS_D[6,3] * arSS_U[3]) + (arSS_D[6,4] * arSS_U[4]);
arSS_Innov[6] := arSS_Y_Meas[6] - arSS_Y_Hat[6];
arSS_Y_Hat[7] := (arSS_C[7,1] * arSS_X_Hat[1]) + (arSS_C[7,2] * arSS_X_Hat[2]) + (arSS_C[7,3] * arSS_X_Hat[3]) + (arSS_C[7,4] * arSS_X_Hat[4]) + (arSS_C[7,5] * arSS_X_Hat[5]) + (arSS_C[7,6] * arSS_X_Hat[6]) + (arSS_C[7,7] * arSS_X_Hat[7]) + (arSS_C[7,8] * arSS_X_Hat[8])
                 + (arSS_D[7,1] * arSS_U[1]) + (arSS_D[7,2] * arSS_U[2]) + (arSS_D[7,3] * arSS_U[3]) + (arSS_D[7,4] * arSS_U[4]);
arSS_Innov[7] := arSS_Y_Meas[7] - arSS_Y_Hat[7];
arSS_Y_Hat[8] := (arSS_C[8,1] * arSS_X_Hat[1]) + (arSS_C[8,2] * arSS_X_Hat[2]) + (arSS_C[8,3] * arSS_X_Hat[3]) + (arSS_C[8,4] * arSS_X_Hat[4]) + (arSS_C[8,5] * arSS_X_Hat[5]) + (arSS_C[8,6] * arSS_X_Hat[6]) + (arSS_C[8,7] * arSS_X_Hat[7]) + (arSS_C[8,8] * arSS_X_Hat[8])
                 + (arSS_D[8,1] * arSS_U[1]) + (arSS_D[8,2] * arSS_U[2]) + (arSS_D[8,3] * arSS_U[3]) + (arSS_D[8,4] * arSS_U[4]);
arSS_Innov[8] := arSS_Y_Meas[8] - arSS_Y_Hat[8];

(* Step 2.4.2: Explicitly Unrolled State Update x_next[1..8] = A*x_hat + B*u + L_obs*innov *)
arSS_X_Next[1] := (arSS_A[1,1] * arSS_X_Hat[1]) + (arSS_A[1,2] * arSS_X_Hat[2]) + (arSS_A[1,3] * arSS_X_Hat[3]) + (arSS_A[1,4] * arSS_X_Hat[4]) + (arSS_A[1,5] * arSS_X_Hat[5]) + (arSS_A[1,6] * arSS_X_Hat[6]) + (arSS_A[1,7] * arSS_X_Hat[7]) + (arSS_A[1,8] * arSS_X_Hat[8])
                  + (arSS_B[1,1] * arSS_U[1]) + (arSS_B[1,2] * arSS_U[2]) + (arSS_B[1,3] * arSS_U[3]) + (arSS_B[1,4] * arSS_U[4])
                  + (arSS_L_Obs[1,1] * arSS_Innov[1]) + (arSS_L_Obs[1,2] * arSS_Innov[2]) + (arSS_L_Obs[1,3] * arSS_Innov[3]) + (arSS_L_Obs[1,4] * arSS_Innov[4]) + (arSS_L_Obs[1,5] * arSS_Innov[5]) + (arSS_L_Obs[1,6] * arSS_Innov[6]) + (arSS_L_Obs[1,7] * arSS_Innov[7]) + (arSS_L_Obs[1,8] * arSS_Innov[8]);
arSS_X_Next[2] := (arSS_A[2,1] * arSS_X_Hat[1]) + (arSS_A[2,2] * arSS_X_Hat[2]) + (arSS_A[2,3] * arSS_X_Hat[3]) + (arSS_A[2,4] * arSS_X_Hat[4]) + (arSS_A[2,5] * arSS_X_Hat[5]) + (arSS_A[2,6] * arSS_X_Hat[6]) + (arSS_A[2,7] * arSS_X_Hat[7]) + (arSS_A[2,8] * arSS_X_Hat[8])
                  + (arSS_B[2,1] * arSS_U[1]) + (arSS_B[2,2] * arSS_U[2]) + (arSS_B[2,3] * arSS_U[3]) + (arSS_B[2,4] * arSS_U[4])
                  + (arSS_L_Obs[2,1] * arSS_Innov[1]) + (arSS_L_Obs[2,2] * arSS_Innov[2]) + (arSS_L_Obs[2,3] * arSS_Innov[3]) + (arSS_L_Obs[2,4] * arSS_Innov[4]) + (arSS_L_Obs[2,5] * arSS_Innov[5]) + (arSS_L_Obs[2,6] * arSS_Innov[6]) + (arSS_L_Obs[2,7] * arSS_Innov[7]) + (arSS_L_Obs[2,8] * arSS_Innov[8]);
arSS_X_Next[3] := (arSS_A[3,1] * arSS_X_Hat[1]) + (arSS_A[3,2] * arSS_X_Hat[2]) + (arSS_A[3,3] * arSS_X_Hat[3]) + (arSS_A[3,4] * arSS_X_Hat[4]) + (arSS_A[3,5] * arSS_X_Hat[5]) + (arSS_A[3,6] * arSS_X_Hat[6]) + (arSS_A[3,7] * arSS_X_Hat[7]) + (arSS_A[3,8] * arSS_X_Hat[8])
                  + (arSS_B[3,1] * arSS_U[1]) + (arSS_B[3,2] * arSS_U[2]) + (arSS_B[3,3] * arSS_U[3]) + (arSS_B[3,4] * arSS_U[4])
                  + (arSS_L_Obs[3,1] * arSS_Innov[1]) + (arSS_L_Obs[3,2] * arSS_Innov[2]) + (arSS_L_Obs[3,3] * arSS_Innov[3]) + (arSS_L_Obs[3,4] * arSS_Innov[4]) + (arSS_L_Obs[3,5] * arSS_Innov[5]) + (arSS_L_Obs[3,6] * arSS_Innov[6]) + (arSS_L_Obs[3,7] * arSS_Innov[7]) + (arSS_L_Obs[3,8] * arSS_Innov[8]);
arSS_X_Next[4] := (arSS_A[4,1] * arSS_X_Hat[1]) + (arSS_A[4,2] * arSS_X_Hat[2]) + (arSS_A[4,3] * arSS_X_Hat[3]) + (arSS_A[4,4] * arSS_X_Hat[4]) + (arSS_A[4,5] * arSS_X_Hat[5]) + (arSS_A[4,6] * arSS_X_Hat[6]) + (arSS_A[4,7] * arSS_X_Hat[7]) + (arSS_A[4,8] * arSS_X_Hat[8])
                  + (arSS_B[4,1] * arSS_U[1]) + (arSS_B[4,2] * arSS_U[2]) + (arSS_B[4,3] * arSS_U[3]) + (arSS_B[4,4] * arSS_U[4])
                  + (arSS_L_Obs[4,1] * arSS_Innov[1]) + (arSS_L_Obs[4,2] * arSS_Innov[2]) + (arSS_L_Obs[4,3] * arSS_Innov[3]) + (arSS_L_Obs[4,4] * arSS_Innov[4]) + (arSS_L_Obs[4,5] * arSS_Innov[5]) + (arSS_L_Obs[4,6] * arSS_Innov[6]) + (arSS_L_Obs[4,7] * arSS_Innov[7]) + (arSS_L_Obs[4,8] * arSS_Innov[8]);
arSS_X_Next[5] := (arSS_A[5,1] * arSS_X_Hat[1]) + (arSS_A[5,2] * arSS_X_Hat[2]) + (arSS_A[5,3] * arSS_X_Hat[3]) + (arSS_A[5,4] * arSS_X_Hat[4]) + (arSS_A[5,5] * arSS_X_Hat[5]) + (arSS_A[5,6] * arSS_X_Hat[6]) + (arSS_A[5,7] * arSS_X_Hat[7]) + (arSS_A[5,8] * arSS_X_Hat[8])
                  + (arSS_B[5,1] * arSS_U[1]) + (arSS_B[5,2] * arSS_U[2]) + (arSS_B[5,3] * arSS_U[3]) + (arSS_B[5,4] * arSS_U[4])
                  + (arSS_L_Obs[5,1] * arSS_Innov[1]) + (arSS_L_Obs[5,2] * arSS_Innov[2]) + (arSS_L_Obs[5,3] * arSS_Innov[3]) + (arSS_L_Obs[5,4] * arSS_Innov[4]) + (arSS_L_Obs[5,5] * arSS_Innov[5]) + (arSS_L_Obs[5,6] * arSS_Innov[6]) + (arSS_L_Obs[5,7] * arSS_Innov[7]) + (arSS_L_Obs[5,8] * arSS_Innov[8]);
arSS_X_Next[6] := (arSS_A[6,1] * arSS_X_Hat[1]) + (arSS_A[6,2] * arSS_X_Hat[2]) + (arSS_A[6,3] * arSS_X_Hat[3]) + (arSS_A[6,4] * arSS_X_Hat[4]) + (arSS_A[6,5] * arSS_X_Hat[5]) + (arSS_A[6,6] * arSS_X_Hat[6]) + (arSS_A[6,7] * arSS_X_Hat[7]) + (arSS_A[6,8] * arSS_X_Hat[8])
                  + (arSS_B[6,1] * arSS_U[1]) + (arSS_B[6,2] * arSS_U[2]) + (arSS_B[6,3] * arSS_U[3]) + (arSS_B[6,4] * arSS_U[4])
                  + (arSS_L_Obs[6,1] * arSS_Innov[1]) + (arSS_L_Obs[6,2] * arSS_Innov[2]) + (arSS_L_Obs[6,3] * arSS_Innov[3]) + (arSS_L_Obs[6,4] * arSS_Innov[4]) + (arSS_L_Obs[6,5] * arSS_Innov[5]) + (arSS_L_Obs[6,6] * arSS_Innov[6]) + (arSS_L_Obs[6,7] * arSS_Innov[7]) + (arSS_L_Obs[6,8] * arSS_Innov[8]);
arSS_X_Next[7] := (arSS_A[7,1] * arSS_X_Hat[1]) + (arSS_A[7,2] * arSS_X_Hat[2]) + (arSS_A[7,3] * arSS_X_Hat[3]) + (arSS_A[7,4] * arSS_X_Hat[4]) + (arSS_A[7,5] * arSS_X_Hat[5]) + (arSS_A[7,6] * arSS_X_Hat[6]) + (arSS_A[7,7] * arSS_X_Hat[7]) + (arSS_A[7,8] * arSS_X_Hat[8])
                  + (arSS_B[7,1] * arSS_U[1]) + (arSS_B[7,2] * arSS_U[2]) + (arSS_B[7,3] * arSS_U[3]) + (arSS_B[7,4] * arSS_U[4])
                  + (arSS_L_Obs[7,1] * arSS_Innov[1]) + (arSS_L_Obs[7,2] * arSS_Innov[2]) + (arSS_L_Obs[7,3] * arSS_Innov[3]) + (arSS_L_Obs[7,4] * arSS_Innov[4]) + (arSS_L_Obs[7,5] * arSS_Innov[5]) + (arSS_L_Obs[7,6] * arSS_Innov[6]) + (arSS_L_Obs[7,7] * arSS_Innov[7]) + (arSS_L_Obs[7,8] * arSS_Innov[8]);
arSS_X_Next[8] := (arSS_A[8,1] * arSS_X_Hat[1]) + (arSS_A[8,2] * arSS_X_Hat[2]) + (arSS_A[8,3] * arSS_X_Hat[3]) + (arSS_A[8,4] * arSS_X_Hat[4]) + (arSS_A[8,5] * arSS_X_Hat[5]) + (arSS_A[8,6] * arSS_X_Hat[6]) + (arSS_A[8,7] * arSS_X_Hat[7]) + (arSS_A[8,8] * arSS_X_Hat[8])
                  + (arSS_B[8,1] * arSS_U[1]) + (arSS_B[8,2] * arSS_U[2]) + (arSS_B[8,3] * arSS_U[3]) + (arSS_B[8,4] * arSS_U[4])
                  + (arSS_L_Obs[8,1] * arSS_Innov[1]) + (arSS_L_Obs[8,2] * arSS_Innov[2]) + (arSS_L_Obs[8,3] * arSS_Innov[3]) + (arSS_L_Obs[8,4] * arSS_Innov[4]) + (arSS_L_Obs[8,5] * arSS_Innov[5]) + (arSS_L_Obs[8,6] * arSS_Innov[6]) + (arSS_L_Obs[8,7] * arSS_Innov[7]) + (arSS_L_Obs[8,8] * arSS_Innov[8]);

(* Commit & Bound Observer State Estimate x_hat[k+1] *)
arSS_X_Hat[1] := MAX(-15.0, MIN(45.0, arSS_X_Next[1])); (* Z_err_A [mOhm] *)
arSS_X_Hat[2] := MAX(-15.0, MIN(45.0, arSS_X_Next[2])); (* Z_err_B [mOhm] *)
arSS_X_Hat[3] := MAX(-15.0, MIN(45.0, arSS_X_Next[3])); (* Z_err_C [mOhm] *)
arSS_X_Hat[4] := MAX(0.0,   MIN(5300.0, arSS_X_Next[4])); (* MastPos_A [mm] *)
arSS_X_Hat[5] := MAX(0.0,   MIN(5300.0, arSS_X_Next[5])); (* MastPos_B [mm] *)
arSS_X_Hat[6] := MAX(0.0,   MIN(5300.0, arSS_X_Next[6])); (* MastPos_C [mm] *)
arSS_X_Hat[7] := MAX(0.0,   MIN(500.0, arSS_X_Next[7]));  (* SlagH [mm] *)
arSS_X_Hat[8] := MAX(0.0,   MIN(65.0, arSS_X_Next[8]));   (* PanelQ [MW] *)

(* ==================================================================================================================== *)
(* PHASE 3: RECEDING-HORIZON MPC OPTIMIZATION (N=8) WITH UNROLLED PGD, ANTI-BREAKAGE & 32-STEP OLTC SCHEDULING        *)
(* ==================================================================================================================== *)

(* --- 3.1: Melt-Profile & Foamy-Slag Adaptive MPC Cost Weight Adaptation --- *)
arMPC_X_Ref[1] := 0.0; (* Target Phase A Impedance Error [mOhm] *)
arMPC_X_Ref[2] := 0.0; (* Target Phase B Impedance Error [mOhm] *)
arMPC_X_Ref[3] := 0.0; (* Target Phase C Impedance Error [mOhm] *)
arMPC_X_Ref[4] := rVotedMastPosA_mm; (* Keep smooth mast tracking [mm] *)
arMPC_X_Ref[5] := rVotedMastPosB_mm;
arMPC_X_Ref[6] := rVotedMastPosC_mm;
arMPC_X_Ref[7] := 280.0; (* Target Foamy Slag Blanket Height [mm] *)
arMPC_X_Ref[8] := 21.5;  (* Target Cooling Wall Thermal Extraction Budget [MW] *)

arMPC_U_Ref[1] := 0.0; arMPC_U_Ref[2] := 0.0; arMPC_U_Ref[3] := 0.0;
arMPC_U_Ref[4] := INT_TO_REAL(iOLTC_ActualTapStep - 16) / 16.0;

IF iMeltProfileReq = 1 THEN
    (* Bore-In: stiffer impedance penalty, conservative hydraulic effort *)
    arMPC_Q[1] := 145.0; arMPC_Q[2] := 145.0; arMPC_Q[3] := 145.0;
    arMPC_R[1] := 0.045; arMPC_R[2] := 0.045; arMPC_R[3] := 0.045;
ELSIF iMeltProfileReq = 2 THEN
    (* Main Meltdown: high responsiveness to scrap collapse *)
    arMPC_Q[1] := 175.0; arMPC_Q[2] := 175.0; arMPC_Q[3] := 175.0;
    arMPC_R[1] := 0.025; arMPC_R[2] := 0.025; arMPC_R[3] := 0.025;
ELSIF iMeltProfileReq = 3 THEN
    (* Flat Bath / Foamy Slag: smooth arc length tracking *)
    arMPC_Q[1] := 110.0; arMPC_Q[2] := 110.0; arMPC_Q[3] := 110.0;
    arMPC_R[1] := 0.055; arMPC_R[2] := 0.055; arMPC_R[3] := 0.055;
ELSE
    (* Superheat Refining: tightest steady-state thermal damping *)
    arMPC_Q[1] := 130.0; arMPC_Q[2] := 130.0; arMPC_Q[3] := 130.0;
    arMPC_R[1] := 0.040; arMPC_R[2] := 0.040; arMPC_R[3] := 0.040;
END_IF;

(* Warm-start horizon initial state x_0 = arSS_X_Hat and shift previous optimal control sequence *)
FOR iIdx := 1 TO 8 DO
    arMPC_X_Hor[0, iIdx] := arSS_X_Hat[iIdx];
END_FOR;
FOR iIdx := 0 TO 6 DO
    arMPC_U_Hor[iIdx, 1] := arMPC_U_Hor[iIdx + 1, 1];
    arMPC_U_Hor[iIdx, 2] := arMPC_U_Hor[iIdx + 1, 2];
    arMPC_U_Hor[iIdx, 3] := arMPC_U_Hor[iIdx + 1, 3];
    arMPC_U_Hor[iIdx, 4] := arMPC_U_Hor[iIdx + 1, 4];
END_FOR;

(* --- 3.2.1: UNROLLED N=8 MPC PROJECTED GRADIENT DESCENT SWEEP #1 --- *)
(* Sweep 1 Forward Prediction Step k=0 -> k+1=1 *)
arMPC_X_Hor[1,1] := (arSS_A[1,1] * arMPC_X_Hor[0,1]) + (arSS_A[1,2] * arMPC_X_Hor[0,2]) + (arSS_A[1,3] * arMPC_X_Hor[0,3]) + (arSS_A[1,4] * arMPC_X_Hor[0,4]) + (arSS_A[1,5] * arMPC_X_Hor[0,5]) + (arSS_A[1,6] * arMPC_X_Hor[0,6]) + (arSS_A[1,7] * arMPC_X_Hor[0,7]) + (arSS_A[1,8] * arMPC_X_Hor[0,8]) + (arSS_B[1,1] * arMPC_U_Hor[0,1]) + (arSS_B[1,2] * arMPC_U_Hor[0,2]) + (arSS_B[1,3] * arMPC_U_Hor[0,3]) + (arSS_B[1,4] * arMPC_U_Hor[0,4]);
arMPC_X_Hor[1,2] := (arSS_A[2,1] * arMPC_X_Hor[0,1]) + (arSS_A[2,2] * arMPC_X_Hor[0,2]) + (arSS_A[2,3] * arMPC_X_Hor[0,3]) + (arSS_A[2,4] * arMPC_X_Hor[0,4]) + (arSS_A[2,5] * arMPC_X_Hor[0,5]) + (arSS_A[2,6] * arMPC_X_Hor[0,6]) + (arSS_A[2,7] * arMPC_X_Hor[0,7]) + (arSS_A[2,8] * arMPC_X_Hor[0,8]) + (arSS_B[2,1] * arMPC_U_Hor[0,1]) + (arSS_B[2,2] * arMPC_U_Hor[0,2]) + (arSS_B[2,3] * arMPC_U_Hor[0,3]) + (arSS_B[2,4] * arMPC_U_Hor[0,4]);
arMPC_X_Hor[1,3] := (arSS_A[3,1] * arMPC_X_Hor[0,1]) + (arSS_A[3,2] * arMPC_X_Hor[0,2]) + (arSS_A[3,3] * arMPC_X_Hor[0,3]) + (arSS_A[3,4] * arMPC_X_Hor[0,4]) + (arSS_A[3,5] * arMPC_X_Hor[0,5]) + (arSS_A[3,6] * arMPC_X_Hor[0,6]) + (arSS_A[3,7] * arMPC_X_Hor[0,7]) + (arSS_A[3,8] * arMPC_X_Hor[0,8]) + (arSS_B[3,1] * arMPC_U_Hor[0,1]) + (arSS_B[3,2] * arMPC_U_Hor[0,2]) + (arSS_B[3,3] * arMPC_U_Hor[0,3]) + (arSS_B[3,4] * arMPC_U_Hor[0,4]);
arMPC_X_Hor[1,4] := (arSS_A[4,1] * arMPC_X_Hor[0,1]) + (arSS_A[4,2] * arMPC_X_Hor[0,2]) + (arSS_A[4,3] * arMPC_X_Hor[0,3]) + (arSS_A[4,4] * arMPC_X_Hor[0,4]) + (arSS_A[4,5] * arMPC_X_Hor[0,5]) + (arSS_A[4,6] * arMPC_X_Hor[0,6]) + (arSS_A[4,7] * arMPC_X_Hor[0,7]) + (arSS_A[4,8] * arMPC_X_Hor[0,8]) + (arSS_B[4,1] * arMPC_U_Hor[0,1]) + (arSS_B[4,2] * arMPC_U_Hor[0,2]) + (arSS_B[4,3] * arMPC_U_Hor[0,3]) + (arSS_B[4,4] * arMPC_U_Hor[0,4]);
arMPC_X_Hor[1,5] := (arSS_A[5,1] * arMPC_X_Hor[0,1]) + (arSS_A[5,2] * arMPC_X_Hor[0,2]) + (arSS_A[5,3] * arMPC_X_Hor[0,3]) + (arSS_A[5,4] * arMPC_X_Hor[0,4]) + (arSS_A[5,5] * arMPC_X_Hor[0,5]) + (arSS_A[5,6] * arMPC_X_Hor[0,6]) + (arSS_A[5,7] * arMPC_X_Hor[0,7]) + (arSS_A[5,8] * arMPC_X_Hor[0,8]) + (arSS_B[5,1] * arMPC_U_Hor[0,1]) + (arSS_B[5,2] * arMPC_U_Hor[0,2]) + (arSS_B[5,3] * arMPC_U_Hor[0,3]) + (arSS_B[5,4] * arMPC_U_Hor[0,4]);
arMPC_X_Hor[1,6] := (arSS_A[6,1] * arMPC_X_Hor[0,1]) + (arSS_A[6,2] * arMPC_X_Hor[0,2]) + (arSS_A[6,3] * arMPC_X_Hor[0,3]) + (arSS_A[6,4] * arMPC_X_Hor[0,4]) + (arSS_A[6,5] * arMPC_X_Hor[0,5]) + (arSS_A[6,6] * arMPC_X_Hor[0,6]) + (arSS_A[6,7] * arMPC_X_Hor[0,7]) + (arSS_A[6,8] * arMPC_X_Hor[0,8]) + (arSS_B[6,1] * arMPC_U_Hor[0,1]) + (arSS_B[6,2] * arMPC_U_Hor[0,2]) + (arSS_B[6,3] * arMPC_U_Hor[0,3]) + (arSS_B[6,4] * arMPC_U_Hor[0,4]);
arMPC_X_Hor[1,7] := (arSS_A[7,1] * arMPC_X_Hor[0,1]) + (arSS_A[7,2] * arMPC_X_Hor[0,2]) + (arSS_A[7,3] * arMPC_X_Hor[0,3]) + (arSS_A[7,4] * arMPC_X_Hor[0,4]) + (arSS_A[7,5] * arMPC_X_Hor[0,5]) + (arSS_A[7,6] * arMPC_X_Hor[0,6]) + (arSS_A[7,7] * arMPC_X_Hor[0,7]) + (arSS_A[7,8] * arMPC_X_Hor[0,8]) + (arSS_B[7,1] * arMPC_U_Hor[0,1]) + (arSS_B[7,2] * arMPC_U_Hor[0,2]) + (arSS_B[7,3] * arMPC_U_Hor[0,3]) + (arSS_B[7,4] * arMPC_U_Hor[0,4]);
arMPC_X_Hor[1,8] := (arSS_A[8,1] * arMPC_X_Hor[0,1]) + (arSS_A[8,2] * arMPC_X_Hor[0,2]) + (arSS_A[8,3] * arMPC_X_Hor[0,3]) + (arSS_A[8,4] * arMPC_X_Hor[0,4]) + (arSS_A[8,5] * arMPC_X_Hor[0,5]) + (arSS_A[8,6] * arMPC_X_Hor[0,6]) + (arSS_A[8,7] * arMPC_X_Hor[0,7]) + (arSS_A[8,8] * arMPC_X_Hor[0,8]) + (arSS_B[8,1] * arMPC_U_Hor[0,1]) + (arSS_B[8,2] * arMPC_U_Hor[0,2]) + (arSS_B[8,3] * arMPC_U_Hor[0,3]) + (arSS_B[8,4] * arMPC_U_Hor[0,4]);
(* Sweep 1 Forward Prediction Step k=1 -> k+1=2 *)
arMPC_X_Hor[2,1] := (arSS_A[1,1] * arMPC_X_Hor[1,1]) + (arSS_A[1,2] * arMPC_X_Hor[1,2]) + (arSS_A[1,3] * arMPC_X_Hor[1,3]) + (arSS_A[1,4] * arMPC_X_Hor[1,4]) + (arSS_A[1,5] * arMPC_X_Hor[1,5]) + (arSS_A[1,6] * arMPC_X_Hor[1,6]) + (arSS_A[1,7] * arMPC_X_Hor[1,7]) + (arSS_A[1,8] * arMPC_X_Hor[1,8]) + (arSS_B[1,1] * arMPC_U_Hor[1,1]) + (arSS_B[1,2] * arMPC_U_Hor[1,2]) + (arSS_B[1,3] * arMPC_U_Hor[1,3]) + (arSS_B[1,4] * arMPC_U_Hor[1,4]);
arMPC_X_Hor[2,2] := (arSS_A[2,1] * arMPC_X_Hor[1,1]) + (arSS_A[2,2] * arMPC_X_Hor[1,2]) + (arSS_A[2,3] * arMPC_X_Hor[1,3]) + (arSS_A[2,4] * arMPC_X_Hor[1,4]) + (arSS_A[2,5] * arMPC_X_Hor[1,5]) + (arSS_A[2,6] * arMPC_X_Hor[1,6]) + (arSS_A[2,7] * arMPC_X_Hor[1,7]) + (arSS_A[2,8] * arMPC_X_Hor[1,8]) + (arSS_B[2,1] * arMPC_U_Hor[1,1]) + (arSS_B[2,2] * arMPC_U_Hor[1,2]) + (arSS_B[2,3] * arMPC_U_Hor[1,3]) + (arSS_B[2,4] * arMPC_U_Hor[1,4]);
arMPC_X_Hor[2,3] := (arSS_A[3,1] * arMPC_X_Hor[1,1]) + (arSS_A[3,2] * arMPC_X_Hor[1,2]) + (arSS_A[3,3] * arMPC_X_Hor[1,3]) + (arSS_A[3,4] * arMPC_X_Hor[1,4]) + (arSS_A[3,5] * arMPC_X_Hor[1,5]) + (arSS_A[3,6] * arMPC_X_Hor[1,6]) + (arSS_A[3,7] * arMPC_X_Hor[1,7]) + (arSS_A[3,8] * arMPC_X_Hor[1,8]) + (arSS_B[3,1] * arMPC_U_Hor[1,1]) + (arSS_B[3,2] * arMPC_U_Hor[1,2]) + (arSS_B[3,3] * arMPC_U_Hor[1,3]) + (arSS_B[3,4] * arMPC_U_Hor[1,4]);
arMPC_X_Hor[2,4] := (arSS_A[4,1] * arMPC_X_Hor[1,1]) + (arSS_A[4,2] * arMPC_X_Hor[1,2]) + (arSS_A[4,3] * arMPC_X_Hor[1,3]) + (arSS_A[4,4] * arMPC_X_Hor[1,4]) + (arSS_A[4,5] * arMPC_X_Hor[1,5]) + (arSS_A[4,6] * arMPC_X_Hor[1,6]) + (arSS_A[4,7] * arMPC_X_Hor[1,7]) + (arSS_A[4,8] * arMPC_X_Hor[1,8]) + (arSS_B[4,1] * arMPC_U_Hor[1,1]) + (arSS_B[4,2] * arMPC_U_Hor[1,2]) + (arSS_B[4,3] * arMPC_U_Hor[1,3]) + (arSS_B[4,4] * arMPC_U_Hor[1,4]);
arMPC_X_Hor[2,5] := (arSS_A[5,1] * arMPC_X_Hor[1,1]) + (arSS_A[5,2] * arMPC_X_Hor[1,2]) + (arSS_A[5,3] * arMPC_X_Hor[1,3]) + (arSS_A[5,4] * arMPC_X_Hor[1,4]) + (arSS_A[5,5] * arMPC_X_Hor[1,5]) + (arSS_A[5,6] * arMPC_X_Hor[1,6]) + (arSS_A[5,7] * arMPC_X_Hor[1,7]) + (arSS_A[5,8] * arMPC_X_Hor[1,8]) + (arSS_B[5,1] * arMPC_U_Hor[1,1]) + (arSS_B[5,2] * arMPC_U_Hor[1,2]) + (arSS_B[5,3] * arMPC_U_Hor[1,3]) + (arSS_B[5,4] * arMPC_U_Hor[1,4]);
arMPC_X_Hor[2,6] := (arSS_A[6,1] * arMPC_X_Hor[1,1]) + (arSS_A[6,2] * arMPC_X_Hor[1,2]) + (arSS_A[6,3] * arMPC_X_Hor[1,3]) + (arSS_A[6,4] * arMPC_X_Hor[1,4]) + (arSS_A[6,5] * arMPC_X_Hor[1,5]) + (arSS_A[6,6] * arMPC_X_Hor[1,6]) + (arSS_A[6,7] * arMPC_X_Hor[1,7]) + (arSS_A[6,8] * arMPC_X_Hor[1,8]) + (arSS_B[6,1] * arMPC_U_Hor[1,1]) + (arSS_B[6,2] * arMPC_U_Hor[1,2]) + (arSS_B[6,3] * arMPC_U_Hor[1,3]) + (arSS_B[6,4] * arMPC_U_Hor[1,4]);
arMPC_X_Hor[2,7] := (arSS_A[7,1] * arMPC_X_Hor[1,1]) + (arSS_A[7,2] * arMPC_X_Hor[1,2]) + (arSS_A[7,3] * arMPC_X_Hor[1,3]) + (arSS_A[7,4] * arMPC_X_Hor[1,4]) + (arSS_A[7,5] * arMPC_X_Hor[1,5]) + (arSS_A[7,6] * arMPC_X_Hor[1,6]) + (arSS_A[7,7] * arMPC_X_Hor[1,7]) + (arSS_A[7,8] * arMPC_X_Hor[1,8]) + (arSS_B[7,1] * arMPC_U_Hor[1,1]) + (arSS_B[7,2] * arMPC_U_Hor[1,2]) + (arSS_B[7,3] * arMPC_U_Hor[1,3]) + (arSS_B[7,4] * arMPC_U_Hor[1,4]);
arMPC_X_Hor[2,8] := (arSS_A[8,1] * arMPC_X_Hor[1,1]) + (arSS_A[8,2] * arMPC_X_Hor[1,2]) + (arSS_A[8,3] * arMPC_X_Hor[1,3]) + (arSS_A[8,4] * arMPC_X_Hor[1,4]) + (arSS_A[8,5] * arMPC_X_Hor[1,5]) + (arSS_A[8,6] * arMPC_X_Hor[1,6]) + (arSS_A[8,7] * arMPC_X_Hor[1,7]) + (arSS_A[8,8] * arMPC_X_Hor[1,8]) + (arSS_B[8,1] * arMPC_U_Hor[1,1]) + (arSS_B[8,2] * arMPC_U_Hor[1,2]) + (arSS_B[8,3] * arMPC_U_Hor[1,3]) + (arSS_B[8,4] * arMPC_U_Hor[1,4]);
(* Sweep 1 Forward Prediction Step k=2 -> k+1=3 *)
arMPC_X_Hor[3,1] := (arSS_A[1,1] * arMPC_X_Hor[2,1]) + (arSS_A[1,2] * arMPC_X_Hor[2,2]) + (arSS_A[1,3] * arMPC_X_Hor[2,3]) + (arSS_A[1,4] * arMPC_X_Hor[2,4]) + (arSS_A[1,5] * arMPC_X_Hor[2,5]) + (arSS_A[1,6] * arMPC_X_Hor[2,6]) + (arSS_A[1,7] * arMPC_X_Hor[2,7]) + (arSS_A[1,8] * arMPC_X_Hor[2,8]) + (arSS_B[1,1] * arMPC_U_Hor[2,1]) + (arSS_B[1,2] * arMPC_U_Hor[2,2]) + (arSS_B[1,3] * arMPC_U_Hor[2,3]) + (arSS_B[1,4] * arMPC_U_Hor[2,4]);
arMPC_X_Hor[3,2] := (arSS_A[2,1] * arMPC_X_Hor[2,1]) + (arSS_A[2,2] * arMPC_X_Hor[2,2]) + (arSS_A[2,3] * arMPC_X_Hor[2,3]) + (arSS_A[2,4] * arMPC_X_Hor[2,4]) + (arSS_A[2,5] * arMPC_X_Hor[2,5]) + (arSS_A[2,6] * arMPC_X_Hor[2,6]) + (arSS_A[2,7] * arMPC_X_Hor[2,7]) + (arSS_A[2,8] * arMPC_X_Hor[2,8]) + (arSS_B[2,1] * arMPC_U_Hor[2,1]) + (arSS_B[2,2] * arMPC_U_Hor[2,2]) + (arSS_B[2,3] * arMPC_U_Hor[2,3]) + (arSS_B[2,4] * arMPC_U_Hor[2,4]);
arMPC_X_Hor[3,3] := (arSS_A[3,1] * arMPC_X_Hor[2,1]) + (arSS_A[3,2] * arMPC_X_Hor[2,2]) + (arSS_A[3,3] * arMPC_X_Hor[2,3]) + (arSS_A[3,4] * arMPC_X_Hor[2,4]) + (arSS_A[3,5] * arMPC_X_Hor[2,5]) + (arSS_A[3,6] * arMPC_X_Hor[2,6]) + (arSS_A[3,7] * arMPC_X_Hor[2,7]) + (arSS_A[3,8] * arMPC_X_Hor[2,8]) + (arSS_B[3,1] * arMPC_U_Hor[2,1]) + (arSS_B[3,2] * arMPC_U_Hor[2,2]) + (arSS_B[3,3] * arMPC_U_Hor[2,3]) + (arSS_B[3,4] * arMPC_U_Hor[2,4]);
arMPC_X_Hor[3,4] := (arSS_A[4,1] * arMPC_X_Hor[2,1]) + (arSS_A[4,2] * arMPC_X_Hor[2,2]) + (arSS_A[4,3] * arMPC_X_Hor[2,3]) + (arSS_A[4,4] * arMPC_X_Hor[2,4]) + (arSS_A[4,5] * arMPC_X_Hor[2,5]) + (arSS_A[4,6] * arMPC_X_Hor[2,6]) + (arSS_A[4,7] * arMPC_X_Hor[2,7]) + (arSS_A[4,8] * arMPC_X_Hor[2,8]) + (arSS_B[4,1] * arMPC_U_Hor[2,1]) + (arSS_B[4,2] * arMPC_U_Hor[2,2]) + (arSS_B[4,3] * arMPC_U_Hor[2,3]) + (arSS_B[4,4] * arMPC_U_Hor[2,4]);
arMPC_X_Hor[3,5] := (arSS_A[5,1] * arMPC_X_Hor[2,1]) + (arSS_A[5,2] * arMPC_X_Hor[2,2]) + (arSS_A[5,3] * arMPC_X_Hor[2,3]) + (arSS_A[5,4] * arMPC_X_Hor[2,4]) + (arSS_A[5,5] * arMPC_X_Hor[2,5]) + (arSS_A[5,6] * arMPC_X_Hor[2,6]) + (arSS_A[5,7] * arMPC_X_Hor[2,7]) + (arSS_A[5,8] * arMPC_X_Hor[2,8]) + (arSS_B[5,1] * arMPC_U_Hor[2,1]) + (arSS_B[5,2] * arMPC_U_Hor[2,2]) + (arSS_B[5,3] * arMPC_U_Hor[2,3]) + (arSS_B[5,4] * arMPC_U_Hor[2,4]);
arMPC_X_Hor[3,6] := (arSS_A[6,1] * arMPC_X_Hor[2,1]) + (arSS_A[6,2] * arMPC_X_Hor[2,2]) + (arSS_A[6,3] * arMPC_X_Hor[2,3]) + (arSS_A[6,4] * arMPC_X_Hor[2,4]) + (arSS_A[6,5] * arMPC_X_Hor[2,5]) + (arSS_A[6,6] * arMPC_X_Hor[2,6]) + (arSS_A[6,7] * arMPC_X_Hor[2,7]) + (arSS_A[6,8] * arMPC_X_Hor[2,8]) + (arSS_B[6,1] * arMPC_U_Hor[2,1]) + (arSS_B[6,2] * arMPC_U_Hor[2,2]) + (arSS_B[6,3] * arMPC_U_Hor[2,3]) + (arSS_B[6,4] * arMPC_U_Hor[2,4]);
arMPC_X_Hor[3,7] := (arSS_A[7,1] * arMPC_X_Hor[2,1]) + (arSS_A[7,2] * arMPC_X_Hor[2,2]) + (arSS_A[7,3] * arMPC_X_Hor[2,3]) + (arSS_A[7,4] * arMPC_X_Hor[2,4]) + (arSS_A[7,5] * arMPC_X_Hor[2,5]) + (arSS_A[7,6] * arMPC_X_Hor[2,6]) + (arSS_A[7,7] * arMPC_X_Hor[2,7]) + (arSS_A[7,8] * arMPC_X_Hor[2,8]) + (arSS_B[7,1] * arMPC_U_Hor[2,1]) + (arSS_B[7,2] * arMPC_U_Hor[2,2]) + (arSS_B[7,3] * arMPC_U_Hor[2,3]) + (arSS_B[7,4] * arMPC_U_Hor[2,4]);
arMPC_X_Hor[3,8] := (arSS_A[8,1] * arMPC_X_Hor[2,1]) + (arSS_A[8,2] * arMPC_X_Hor[2,2]) + (arSS_A[8,3] * arMPC_X_Hor[2,3]) + (arSS_A[8,4] * arMPC_X_Hor[2,4]) + (arSS_A[8,5] * arMPC_X_Hor[2,5]) + (arSS_A[8,6] * arMPC_X_Hor[2,6]) + (arSS_A[8,7] * arMPC_X_Hor[2,7]) + (arSS_A[8,8] * arMPC_X_Hor[2,8]) + (arSS_B[8,1] * arMPC_U_Hor[2,1]) + (arSS_B[8,2] * arMPC_U_Hor[2,2]) + (arSS_B[8,3] * arMPC_U_Hor[2,3]) + (arSS_B[8,4] * arMPC_U_Hor[2,4]);
(* Sweep 1 Forward Prediction Step k=3 -> k+1=4 *)
arMPC_X_Hor[4,1] := (arSS_A[1,1] * arMPC_X_Hor[3,1]) + (arSS_A[1,2] * arMPC_X_Hor[3,2]) + (arSS_A[1,3] * arMPC_X_Hor[3,3]) + (arSS_A[1,4] * arMPC_X_Hor[3,4]) + (arSS_A[1,5] * arMPC_X_Hor[3,5]) + (arSS_A[1,6] * arMPC_X_Hor[3,6]) + (arSS_A[1,7] * arMPC_X_Hor[3,7]) + (arSS_A[1,8] * arMPC_X_Hor[3,8]) + (arSS_B[1,1] * arMPC_U_Hor[3,1]) + (arSS_B[1,2] * arMPC_U_Hor[3,2]) + (arSS_B[1,3] * arMPC_U_Hor[3,3]) + (arSS_B[1,4] * arMPC_U_Hor[3,4]);
arMPC_X_Hor[4,2] := (arSS_A[2,1] * arMPC_X_Hor[3,1]) + (arSS_A[2,2] * arMPC_X_Hor[3,2]) + (arSS_A[2,3] * arMPC_X_Hor[3,3]) + (arSS_A[2,4] * arMPC_X_Hor[3,4]) + (arSS_A[2,5] * arMPC_X_Hor[3,5]) + (arSS_A[2,6] * arMPC_X_Hor[3,6]) + (arSS_A[2,7] * arMPC_X_Hor[3,7]) + (arSS_A[2,8] * arMPC_X_Hor[3,8]) + (arSS_B[2,1] * arMPC_U_Hor[3,1]) + (arSS_B[2,2] * arMPC_U_Hor[3,2]) + (arSS_B[2,3] * arMPC_U_Hor[3,3]) + (arSS_B[2,4] * arMPC_U_Hor[3,4]);
arMPC_X_Hor[4,3] := (arSS_A[3,1] * arMPC_X_Hor[3,1]) + (arSS_A[3,2] * arMPC_X_Hor[3,2]) + (arSS_A[3,3] * arMPC_X_Hor[3,3]) + (arSS_A[3,4] * arMPC_X_Hor[3,4]) + (arSS_A[3,5] * arMPC_X_Hor[3,5]) + (arSS_A[3,6] * arMPC_X_Hor[3,6]) + (arSS_A[3,7] * arMPC_X_Hor[3,7]) + (arSS_A[3,8] * arMPC_X_Hor[3,8]) + (arSS_B[3,1] * arMPC_U_Hor[3,1]) + (arSS_B[3,2] * arMPC_U_Hor[3,2]) + (arSS_B[3,3] * arMPC_U_Hor[3,3]) + (arSS_B[3,4] * arMPC_U_Hor[3,4]);
arMPC_X_Hor[4,4] := (arSS_A[4,1] * arMPC_X_Hor[3,1]) + (arSS_A[4,2] * arMPC_X_Hor[3,2]) + (arSS_A[4,3] * arMPC_X_Hor[3,3]) + (arSS_A[4,4] * arMPC_X_Hor[3,4]) + (arSS_A[4,5] * arMPC_X_Hor[3,5]) + (arSS_A[4,6] * arMPC_X_Hor[3,6]) + (arSS_A[4,7] * arMPC_X_Hor[3,7]) + (arSS_A[4,8] * arMPC_X_Hor[3,8]) + (arSS_B[4,1] * arMPC_U_Hor[3,1]) + (arSS_B[4,2] * arMPC_U_Hor[3,2]) + (arSS_B[4,3] * arMPC_U_Hor[3,3]) + (arSS_B[4,4] * arMPC_U_Hor[3,4]);
arMPC_X_Hor[4,5] := (arSS_A[5,1] * arMPC_X_Hor[3,1]) + (arSS_A[5,2] * arMPC_X_Hor[3,2]) + (arSS_A[5,3] * arMPC_X_Hor[3,3]) + (arSS_A[5,4] * arMPC_X_Hor[3,4]) + (arSS_A[5,5] * arMPC_X_Hor[3,5]) + (arSS_A[5,6] * arMPC_X_Hor[3,6]) + (arSS_A[5,7] * arMPC_X_Hor[3,7]) + (arSS_A[5,8] * arMPC_X_Hor[3,8]) + (arSS_B[5,1] * arMPC_U_Hor[3,1]) + (arSS_B[5,2] * arMPC_U_Hor[3,2]) + (arSS_B[5,3] * arMPC_U_Hor[3,3]) + (arSS_B[5,4] * arMPC_U_Hor[3,4]);
arMPC_X_Hor[4,6] := (arSS_A[6,1] * arMPC_X_Hor[3,1]) + (arSS_A[6,2] * arMPC_X_Hor[3,2]) + (arSS_A[6,3] * arMPC_X_Hor[3,3]) + (arSS_A[6,4] * arMPC_X_Hor[3,4]) + (arSS_A[6,5] * arMPC_X_Hor[3,5]) + (arSS_A[6,6] * arMPC_X_Hor[3,6]) + (arSS_A[6,7] * arMPC_X_Hor[3,7]) + (arSS_A[6,8] * arMPC_X_Hor[3,8]) + (arSS_B[6,1] * arMPC_U_Hor[3,1]) + (arSS_B[6,2] * arMPC_U_Hor[3,2]) + (arSS_B[6,3] * arMPC_U_Hor[3,3]) + (arSS_B[6,4] * arMPC_U_Hor[3,4]);
arMPC_X_Hor[4,7] := (arSS_A[7,1] * arMPC_X_Hor[3,1]) + (arSS_A[7,2] * arMPC_X_Hor[3,2]) + (arSS_A[7,3] * arMPC_X_Hor[3,3]) + (arSS_A[7,4] * arMPC_X_Hor[3,4]) + (arSS_A[7,5] * arMPC_X_Hor[3,5]) + (arSS_A[7,6] * arMPC_X_Hor[3,6]) + (arSS_A[7,7] * arMPC_X_Hor[3,7]) + (arSS_A[7,8] * arMPC_X_Hor[3,8]) + (arSS_B[7,1] * arMPC_U_Hor[3,1]) + (arSS_B[7,2] * arMPC_U_Hor[3,2]) + (arSS_B[7,3] * arMPC_U_Hor[3,3]) + (arSS_B[7,4] * arMPC_U_Hor[3,4]);
arMPC_X_Hor[4,8] := (arSS_A[8,1] * arMPC_X_Hor[3,1]) + (arSS_A[8,2] * arMPC_X_Hor[3,2]) + (arSS_A[8,3] * arMPC_X_Hor[3,3]) + (arSS_A[8,4] * arMPC_X_Hor[3,4]) + (arSS_A[8,5] * arMPC_X_Hor[3,5]) + (arSS_A[8,6] * arMPC_X_Hor[3,6]) + (arSS_A[8,7] * arMPC_X_Hor[3,7]) + (arSS_A[8,8] * arMPC_X_Hor[3,8]) + (arSS_B[8,1] * arMPC_U_Hor[3,1]) + (arSS_B[8,2] * arMPC_U_Hor[3,2]) + (arSS_B[8,3] * arMPC_U_Hor[3,3]) + (arSS_B[8,4] * arMPC_U_Hor[3,4]);
(* Sweep 1 Forward Prediction Step k=4 -> k+1=5 *)
arMPC_X_Hor[5,1] := (arSS_A[1,1] * arMPC_X_Hor[4,1]) + (arSS_A[1,2] * arMPC_X_Hor[4,2]) + (arSS_A[1,3] * arMPC_X_Hor[4,3]) + (arSS_A[1,4] * arMPC_X_Hor[4,4]) + (arSS_A[1,5] * arMPC_X_Hor[4,5]) + (arSS_A[1,6] * arMPC_X_Hor[4,6]) + (arSS_A[1,7] * arMPC_X_Hor[4,7]) + (arSS_A[1,8] * arMPC_X_Hor[4,8]) + (arSS_B[1,1] * arMPC_U_Hor[4,1]) + (arSS_B[1,2] * arMPC_U_Hor[4,2]) + (arSS_B[1,3] * arMPC_U_Hor[4,3]) + (arSS_B[1,4] * arMPC_U_Hor[4,4]);
arMPC_X_Hor[5,2] := (arSS_A[2,1] * arMPC_X_Hor[4,1]) + (arSS_A[2,2] * arMPC_X_Hor[4,2]) + (arSS_A[2,3] * arMPC_X_Hor[4,3]) + (arSS_A[2,4] * arMPC_X_Hor[4,4]) + (arSS_A[2,5] * arMPC_X_Hor[4,5]) + (arSS_A[2,6] * arMPC_X_Hor[4,6]) + (arSS_A[2,7] * arMPC_X_Hor[4,7]) + (arSS_A[2,8] * arMPC_X_Hor[4,8]) + (arSS_B[2,1] * arMPC_U_Hor[4,1]) + (arSS_B[2,2] * arMPC_U_Hor[4,2]) + (arSS_B[2,3] * arMPC_U_Hor[4,3]) + (arSS_B[2,4] * arMPC_U_Hor[4,4]);
arMPC_X_Hor[5,3] := (arSS_A[3,1] * arMPC_X_Hor[4,1]) + (arSS_A[3,2] * arMPC_X_Hor[4,2]) + (arSS_A[3,3] * arMPC_X_Hor[4,3]) + (arSS_A[3,4] * arMPC_X_Hor[4,4]) + (arSS_A[3,5] * arMPC_X_Hor[4,5]) + (arSS_A[3,6] * arMPC_X_Hor[4,6]) + (arSS_A[3,7] * arMPC_X_Hor[4,7]) + (arSS_A[3,8] * arMPC_X_Hor[4,8]) + (arSS_B[3,1] * arMPC_U_Hor[4,1]) + (arSS_B[3,2] * arMPC_U_Hor[4,2]) + (arSS_B[3,3] * arMPC_U_Hor[4,3]) + (arSS_B[3,4] * arMPC_U_Hor[4,4]);
arMPC_X_Hor[5,4] := (arSS_A[4,1] * arMPC_X_Hor[4,1]) + (arSS_A[4,2] * arMPC_X_Hor[4,2]) + (arSS_A[4,3] * arMPC_X_Hor[4,3]) + (arSS_A[4,4] * arMPC_X_Hor[4,4]) + (arSS_A[4,5] * arMPC_X_Hor[4,5]) + (arSS_A[4,6] * arMPC_X_Hor[4,6]) + (arSS_A[4,7] * arMPC_X_Hor[4,7]) + (arSS_A[4,8] * arMPC_X_Hor[4,8]) + (arSS_B[4,1] * arMPC_U_Hor[4,1]) + (arSS_B[4,2] * arMPC_U_Hor[4,2]) + (arSS_B[4,3] * arMPC_U_Hor[4,3]) + (arSS_B[4,4] * arMPC_U_Hor[4,4]);
arMPC_X_Hor[5,5] := (arSS_A[5,1] * arMPC_X_Hor[4,1]) + (arSS_A[5,2] * arMPC_X_Hor[4,2]) + (arSS_A[5,3] * arMPC_X_Hor[4,3]) + (arSS_A[5,4] * arMPC_X_Hor[4,4]) + (arSS_A[5,5] * arMPC_X_Hor[4,5]) + (arSS_A[5,6] * arMPC_X_Hor[4,6]) + (arSS_A[5,7] * arMPC_X_Hor[4,7]) + (arSS_A[5,8] * arMPC_X_Hor[4,8]) + (arSS_B[5,1] * arMPC_U_Hor[4,1]) + (arSS_B[5,2] * arMPC_U_Hor[4,2]) + (arSS_B[5,3] * arMPC_U_Hor[4,3]) + (arSS_B[5,4] * arMPC_U_Hor[4,4]);
arMPC_X_Hor[5,6] := (arSS_A[6,1] * arMPC_X_Hor[4,1]) + (arSS_A[6,2] * arMPC_X_Hor[4,2]) + (arSS_A[6,3] * arMPC_X_Hor[4,3]) + (arSS_A[6,4] * arMPC_X_Hor[4,4]) + (arSS_A[6,5] * arMPC_X_Hor[4,5]) + (arSS_A[6,6] * arMPC_X_Hor[4,6]) + (arSS_A[6,7] * arMPC_X_Hor[4,7]) + (arSS_A[6,8] * arMPC_X_Hor[4,8]) + (arSS_B[6,1] * arMPC_U_Hor[4,1]) + (arSS_B[6,2] * arMPC_U_Hor[4,2]) + (arSS_B[6,3] * arMPC_U_Hor[4,3]) + (arSS_B[6,4] * arMPC_U_Hor[4,4]);
arMPC_X_Hor[5,7] := (arSS_A[7,1] * arMPC_X_Hor[4,1]) + (arSS_A[7,2] * arMPC_X_Hor[4,2]) + (arSS_A[7,3] * arMPC_X_Hor[4,3]) + (arSS_A[7,4] * arMPC_X_Hor[4,4]) + (arSS_A[7,5] * arMPC_X_Hor[4,5]) + (arSS_A[7,6] * arMPC_X_Hor[4,6]) + (arSS_A[7,7] * arMPC_X_Hor[4,7]) + (arSS_A[7,8] * arMPC_X_Hor[4,8]) + (arSS_B[7,1] * arMPC_U_Hor[4,1]) + (arSS_B[7,2] * arMPC_U_Hor[4,2]) + (arSS_B[7,3] * arMPC_U_Hor[4,3]) + (arSS_B[7,4] * arMPC_U_Hor[4,4]);
arMPC_X_Hor[5,8] := (arSS_A[8,1] * arMPC_X_Hor[4,1]) + (arSS_A[8,2] * arMPC_X_Hor[4,2]) + (arSS_A[8,3] * arMPC_X_Hor[4,3]) + (arSS_A[8,4] * arMPC_X_Hor[4,4]) + (arSS_A[8,5] * arMPC_X_Hor[4,5]) + (arSS_A[8,6] * arMPC_X_Hor[4,6]) + (arSS_A[8,7] * arMPC_X_Hor[4,7]) + (arSS_A[8,8] * arMPC_X_Hor[4,8]) + (arSS_B[8,1] * arMPC_U_Hor[4,1]) + (arSS_B[8,2] * arMPC_U_Hor[4,2]) + (arSS_B[8,3] * arMPC_U_Hor[4,3]) + (arSS_B[8,4] * arMPC_U_Hor[4,4]);
(* Sweep 1 Forward Prediction Step k=5 -> k+1=6 *)
arMPC_X_Hor[6,1] := (arSS_A[1,1] * arMPC_X_Hor[5,1]) + (arSS_A[1,2] * arMPC_X_Hor[5,2]) + (arSS_A[1,3] * arMPC_X_Hor[5,3]) + (arSS_A[1,4] * arMPC_X_Hor[5,4]) + (arSS_A[1,5] * arMPC_X_Hor[5,5]) + (arSS_A[1,6] * arMPC_X_Hor[5,6]) + (arSS_A[1,7] * arMPC_X_Hor[5,7]) + (arSS_A[1,8] * arMPC_X_Hor[5,8]) + (arSS_B[1,1] * arMPC_U_Hor[5,1]) + (arSS_B[1,2] * arMPC_U_Hor[5,2]) + (arSS_B[1,3] * arMPC_U_Hor[5,3]) + (arSS_B[1,4] * arMPC_U_Hor[5,4]);
arMPC_X_Hor[6,2] := (arSS_A[2,1] * arMPC_X_Hor[5,1]) + (arSS_A[2,2] * arMPC_X_Hor[5,2]) + (arSS_A[2,3] * arMPC_X_Hor[5,3]) + (arSS_A[2,4] * arMPC_X_Hor[5,4]) + (arSS_A[2,5] * arMPC_X_Hor[5,5]) + (arSS_A[2,6] * arMPC_X_Hor[5,6]) + (arSS_A[2,7] * arMPC_X_Hor[5,7]) + (arSS_A[2,8] * arMPC_X_Hor[5,8]) + (arSS_B[2,1] * arMPC_U_Hor[5,1]) + (arSS_B[2,2] * arMPC_U_Hor[5,2]) + (arSS_B[2,3] * arMPC_U_Hor[5,3]) + (arSS_B[2,4] * arMPC_U_Hor[5,4]);
arMPC_X_Hor[6,3] := (arSS_A[3,1] * arMPC_X_Hor[5,1]) + (arSS_A[3,2] * arMPC_X_Hor[5,2]) + (arSS_A[3,3] * arMPC_X_Hor[5,3]) + (arSS_A[3,4] * arMPC_X_Hor[5,4]) + (arSS_A[3,5] * arMPC_X_Hor[5,5]) + (arSS_A[3,6] * arMPC_X_Hor[5,6]) + (arSS_A[3,7] * arMPC_X_Hor[5,7]) + (arSS_A[3,8] * arMPC_X_Hor[5,8]) + (arSS_B[3,1] * arMPC_U_Hor[5,1]) + (arSS_B[3,2] * arMPC_U_Hor[5,2]) + (arSS_B[3,3] * arMPC_U_Hor[5,3]) + (arSS_B[3,4] * arMPC_U_Hor[5,4]);
arMPC_X_Hor[6,4] := (arSS_A[4,1] * arMPC_X_Hor[5,1]) + (arSS_A[4,2] * arMPC_X_Hor[5,2]) + (arSS_A[4,3] * arMPC_X_Hor[5,3]) + (arSS_A[4,4] * arMPC_X_Hor[5,4]) + (arSS_A[4,5] * arMPC_X_Hor[5,5]) + (arSS_A[4,6] * arMPC_X_Hor[5,6]) + (arSS_A[4,7] * arMPC_X_Hor[5,7]) + (arSS_A[4,8] * arMPC_X_Hor[5,8]) + (arSS_B[4,1] * arMPC_U_Hor[5,1]) + (arSS_B[4,2] * arMPC_U_Hor[5,2]) + (arSS_B[4,3] * arMPC_U_Hor[5,3]) + (arSS_B[4,4] * arMPC_U_Hor[5,4]);
arMPC_X_Hor[6,5] := (arSS_A[5,1] * arMPC_X_Hor[5,1]) + (arSS_A[5,2] * arMPC_X_Hor[5,2]) + (arSS_A[5,3] * arMPC_X_Hor[5,3]) + (arSS_A[5,4] * arMPC_X_Hor[5,4]) + (arSS_A[5,5] * arMPC_X_Hor[5,5]) + (arSS_A[5,6] * arMPC_X_Hor[5,6]) + (arSS_A[5,7] * arMPC_X_Hor[5,7]) + (arSS_A[5,8] * arMPC_X_Hor[5,8]) + (arSS_B[5,1] * arMPC_U_Hor[5,1]) + (arSS_B[5,2] * arMPC_U_Hor[5,2]) + (arSS_B[5,3] * arMPC_U_Hor[5,3]) + (arSS_B[5,4] * arMPC_U_Hor[5,4]);
arMPC_X_Hor[6,6] := (arSS_A[6,1] * arMPC_X_Hor[5,1]) + (arSS_A[6,2] * arMPC_X_Hor[5,2]) + (arSS_A[6,3] * arMPC_X_Hor[5,3]) + (arSS_A[6,4] * arMPC_X_Hor[5,4]) + (arSS_A[6,5] * arMPC_X_Hor[5,5]) + (arSS_A[6,6] * arMPC_X_Hor[5,6]) + (arSS_A[6,7] * arMPC_X_Hor[5,7]) + (arSS_A[6,8] * arMPC_X_Hor[5,8]) + (arSS_B[6,1] * arMPC_U_Hor[5,1]) + (arSS_B[6,2] * arMPC_U_Hor[5,2]) + (arSS_B[6,3] * arMPC_U_Hor[5,3]) + (arSS_B[6,4] * arMPC_U_Hor[5,4]);
arMPC_X_Hor[6,7] := (arSS_A[7,1] * arMPC_X_Hor[5,1]) + (arSS_A[7,2] * arMPC_X_Hor[5,2]) + (arSS_A[7,3] * arMPC_X_Hor[5,3]) + (arSS_A[7,4] * arMPC_X_Hor[5,4]) + (arSS_A[7,5] * arMPC_X_Hor[5,5]) + (arSS_A[7,6] * arMPC_X_Hor[5,6]) + (arSS_A[7,7] * arMPC_X_Hor[5,7]) + (arSS_A[7,8] * arMPC_X_Hor[5,8]) + (arSS_B[7,1] * arMPC_U_Hor[5,1]) + (arSS_B[7,2] * arMPC_U_Hor[5,2]) + (arSS_B[7,3] * arMPC_U_Hor[5,3]) + (arSS_B[7,4] * arMPC_U_Hor[5,4]);
arMPC_X_Hor[6,8] := (arSS_A[8,1] * arMPC_X_Hor[5,1]) + (arSS_A[8,2] * arMPC_X_Hor[5,2]) + (arSS_A[8,3] * arMPC_X_Hor[5,3]) + (arSS_A[8,4] * arMPC_X_Hor[5,4]) + (arSS_A[8,5] * arMPC_X_Hor[5,5]) + (arSS_A[8,6] * arMPC_X_Hor[5,6]) + (arSS_A[8,7] * arMPC_X_Hor[5,7]) + (arSS_A[8,8] * arMPC_X_Hor[5,8]) + (arSS_B[8,1] * arMPC_U_Hor[5,1]) + (arSS_B[8,2] * arMPC_U_Hor[5,2]) + (arSS_B[8,3] * arMPC_U_Hor[5,3]) + (arSS_B[8,4] * arMPC_U_Hor[5,4]);
(* Sweep 1 Forward Prediction Step k=6 -> k+1=7 *)
arMPC_X_Hor[7,1] := (arSS_A[1,1] * arMPC_X_Hor[6,1]) + (arSS_A[1,2] * arMPC_X_Hor[6,2]) + (arSS_A[1,3] * arMPC_X_Hor[6,3]) + (arSS_A[1,4] * arMPC_X_Hor[6,4]) + (arSS_A[1,5] * arMPC_X_Hor[6,5]) + (arSS_A[1,6] * arMPC_X_Hor[6,6]) + (arSS_A[1,7] * arMPC_X_Hor[6,7]) + (arSS_A[1,8] * arMPC_X_Hor[6,8]) + (arSS_B[1,1] * arMPC_U_Hor[6,1]) + (arSS_B[1,2] * arMPC_U_Hor[6,2]) + (arSS_B[1,3] * arMPC_U_Hor[6,3]) + (arSS_B[1,4] * arMPC_U_Hor[6,4]);
arMPC_X_Hor[7,2] := (arSS_A[2,1] * arMPC_X_Hor[6,1]) + (arSS_A[2,2] * arMPC_X_Hor[6,2]) + (arSS_A[2,3] * arMPC_X_Hor[6,3]) + (arSS_A[2,4] * arMPC_X_Hor[6,4]) + (arSS_A[2,5] * arMPC_X_Hor[6,5]) + (arSS_A[2,6] * arMPC_X_Hor[6,6]) + (arSS_A[2,7] * arMPC_X_Hor[6,7]) + (arSS_A[2,8] * arMPC_X_Hor[6,8]) + (arSS_B[2,1] * arMPC_U_Hor[6,1]) + (arSS_B[2,2] * arMPC_U_Hor[6,2]) + (arSS_B[2,3] * arMPC_U_Hor[6,3]) + (arSS_B[2,4] * arMPC_U_Hor[6,4]);
arMPC_X_Hor[7,3] := (arSS_A[3,1] * arMPC_X_Hor[6,1]) + (arSS_A[3,2] * arMPC_X_Hor[6,2]) + (arSS_A[3,3] * arMPC_X_Hor[6,3]) + (arSS_A[3,4] * arMPC_X_Hor[6,4]) + (arSS_A[3,5] * arMPC_X_Hor[6,5]) + (arSS_A[3,6] * arMPC_X_Hor[6,6]) + (arSS_A[3,7] * arMPC_X_Hor[6,7]) + (arSS_A[3,8] * arMPC_X_Hor[6,8]) + (arSS_B[3,1] * arMPC_U_Hor[6,1]) + (arSS_B[3,2] * arMPC_U_Hor[6,2]) + (arSS_B[3,3] * arMPC_U_Hor[6,3]) + (arSS_B[3,4] * arMPC_U_Hor[6,4]);
arMPC_X_Hor[7,4] := (arSS_A[4,1] * arMPC_X_Hor[6,1]) + (arSS_A[4,2] * arMPC_X_Hor[6,2]) + (arSS_A[4,3] * arMPC_X_Hor[6,3]) + (arSS_A[4,4] * arMPC_X_Hor[6,4]) + (arSS_A[4,5] * arMPC_X_Hor[6,5]) + (arSS_A[4,6] * arMPC_X_Hor[6,6]) + (arSS_A[4,7] * arMPC_X_Hor[6,7]) + (arSS_A[4,8] * arMPC_X_Hor[6,8]) + (arSS_B[4,1] * arMPC_U_Hor[6,1]) + (arSS_B[4,2] * arMPC_U_Hor[6,2]) + (arSS_B[4,3] * arMPC_U_Hor[6,3]) + (arSS_B[4,4] * arMPC_U_Hor[6,4]);
arMPC_X_Hor[7,5] := (arSS_A[5,1] * arMPC_X_Hor[6,1]) + (arSS_A[5,2] * arMPC_X_Hor[6,2]) + (arSS_A[5,3] * arMPC_X_Hor[6,3]) + (arSS_A[5,4] * arMPC_X_Hor[6,4]) + (arSS_A[5,5] * arMPC_X_Hor[6,5]) + (arSS_A[5,6] * arMPC_X_Hor[6,6]) + (arSS_A[5,7] * arMPC_X_Hor[6,7]) + (arSS_A[5,8] * arMPC_X_Hor[6,8]) + (arSS_B[5,1] * arMPC_U_Hor[6,1]) + (arSS_B[5,2] * arMPC_U_Hor[6,2]) + (arSS_B[5,3] * arMPC_U_Hor[6,3]) + (arSS_B[5,4] * arMPC_U_Hor[6,4]);
arMPC_X_Hor[7,6] := (arSS_A[6,1] * arMPC_X_Hor[6,1]) + (arSS_A[6,2] * arMPC_X_Hor[6,2]) + (arSS_A[6,3] * arMPC_X_Hor[6,3]) + (arSS_A[6,4] * arMPC_X_Hor[6,4]) + (arSS_A[6,5] * arMPC_X_Hor[6,5]) + (arSS_A[6,6] * arMPC_X_Hor[6,6]) + (arSS_A[6,7] * arMPC_X_Hor[6,7]) + (arSS_A[6,8] * arMPC_X_Hor[6,8]) + (arSS_B[6,1] * arMPC_U_Hor[6,1]) + (arSS_B[6,2] * arMPC_U_Hor[6,2]) + (arSS_B[6,3] * arMPC_U_Hor[6,3]) + (arSS_B[6,4] * arMPC_U_Hor[6,4]);
arMPC_X_Hor[7,7] := (arSS_A[7,1] * arMPC_X_Hor[6,1]) + (arSS_A[7,2] * arMPC_X_Hor[6,2]) + (arSS_A[7,3] * arMPC_X_Hor[6,3]) + (arSS_A[7,4] * arMPC_X_Hor[6,4]) + (arSS_A[7,5] * arMPC_X_Hor[6,5]) + (arSS_A[7,6] * arMPC_X_Hor[6,6]) + (arSS_A[7,7] * arMPC_X_Hor[6,7]) + (arSS_A[7,8] * arMPC_X_Hor[6,8]) + (arSS_B[7,1] * arMPC_U_Hor[6,1]) + (arSS_B[7,2] * arMPC_U_Hor[6,2]) + (arSS_B[7,3] * arMPC_U_Hor[6,3]) + (arSS_B[7,4] * arMPC_U_Hor[6,4]);
arMPC_X_Hor[7,8] := (arSS_A[8,1] * arMPC_X_Hor[6,1]) + (arSS_A[8,2] * arMPC_X_Hor[6,2]) + (arSS_A[8,3] * arMPC_X_Hor[6,3]) + (arSS_A[8,4] * arMPC_X_Hor[6,4]) + (arSS_A[8,5] * arMPC_X_Hor[6,5]) + (arSS_A[8,6] * arMPC_X_Hor[6,6]) + (arSS_A[8,7] * arMPC_X_Hor[6,7]) + (arSS_A[8,8] * arMPC_X_Hor[6,8]) + (arSS_B[8,1] * arMPC_U_Hor[6,1]) + (arSS_B[8,2] * arMPC_U_Hor[6,2]) + (arSS_B[8,3] * arMPC_U_Hor[6,3]) + (arSS_B[8,4] * arMPC_U_Hor[6,4]);
(* Sweep 1 Forward Prediction Step k=7 -> k+1=8 *)
arMPC_X_Hor[8,1] := (arSS_A[1,1] * arMPC_X_Hor[7,1]) + (arSS_A[1,2] * arMPC_X_Hor[7,2]) + (arSS_A[1,3] * arMPC_X_Hor[7,3]) + (arSS_A[1,4] * arMPC_X_Hor[7,4]) + (arSS_A[1,5] * arMPC_X_Hor[7,5]) + (arSS_A[1,6] * arMPC_X_Hor[7,6]) + (arSS_A[1,7] * arMPC_X_Hor[7,7]) + (arSS_A[1,8] * arMPC_X_Hor[7,8]) + (arSS_B[1,1] * arMPC_U_Hor[7,1]) + (arSS_B[1,2] * arMPC_U_Hor[7,2]) + (arSS_B[1,3] * arMPC_U_Hor[7,3]) + (arSS_B[1,4] * arMPC_U_Hor[7,4]);
arMPC_X_Hor[8,2] := (arSS_A[2,1] * arMPC_X_Hor[7,1]) + (arSS_A[2,2] * arMPC_X_Hor[7,2]) + (arSS_A[2,3] * arMPC_X_Hor[7,3]) + (arSS_A[2,4] * arMPC_X_Hor[7,4]) + (arSS_A[2,5] * arMPC_X_Hor[7,5]) + (arSS_A[2,6] * arMPC_X_Hor[7,6]) + (arSS_A[2,7] * arMPC_X_Hor[7,7]) + (arSS_A[2,8] * arMPC_X_Hor[7,8]) + (arSS_B[2,1] * arMPC_U_Hor[7,1]) + (arSS_B[2,2] * arMPC_U_Hor[7,2]) + (arSS_B[2,3] * arMPC_U_Hor[7,3]) + (arSS_B[2,4] * arMPC_U_Hor[7,4]);
arMPC_X_Hor[8,3] := (arSS_A[3,1] * arMPC_X_Hor[7,1]) + (arSS_A[3,2] * arMPC_X_Hor[7,2]) + (arSS_A[3,3] * arMPC_X_Hor[7,3]) + (arSS_A[3,4] * arMPC_X_Hor[7,4]) + (arSS_A[3,5] * arMPC_X_Hor[7,5]) + (arSS_A[3,6] * arMPC_X_Hor[7,6]) + (arSS_A[3,7] * arMPC_X_Hor[7,7]) + (arSS_A[3,8] * arMPC_X_Hor[7,8]) + (arSS_B[3,1] * arMPC_U_Hor[7,1]) + (arSS_B[3,2] * arMPC_U_Hor[7,2]) + (arSS_B[3,3] * arMPC_U_Hor[7,3]) + (arSS_B[3,4] * arMPC_U_Hor[7,4]);
arMPC_X_Hor[8,4] := (arSS_A[4,1] * arMPC_X_Hor[7,1]) + (arSS_A[4,2] * arMPC_X_Hor[7,2]) + (arSS_A[4,3] * arMPC_X_Hor[7,3]) + (arSS_A[4,4] * arMPC_X_Hor[7,4]) + (arSS_A[4,5] * arMPC_X_Hor[7,5]) + (arSS_A[4,6] * arMPC_X_Hor[7,6]) + (arSS_A[4,7] * arMPC_X_Hor[7,7]) + (arSS_A[4,8] * arMPC_X_Hor[7,8]) + (arSS_B[4,1] * arMPC_U_Hor[7,1]) + (arSS_B[4,2] * arMPC_U_Hor[7,2]) + (arSS_B[4,3] * arMPC_U_Hor[7,3]) + (arSS_B[4,4] * arMPC_U_Hor[7,4]);
arMPC_X_Hor[8,5] := (arSS_A[5,1] * arMPC_X_Hor[7,1]) + (arSS_A[5,2] * arMPC_X_Hor[7,2]) + (arSS_A[5,3] * arMPC_X_Hor[7,3]) + (arSS_A[5,4] * arMPC_X_Hor[7,4]) + (arSS_A[5,5] * arMPC_X_Hor[7,5]) + (arSS_A[5,6] * arMPC_X_Hor[7,6]) + (arSS_A[5,7] * arMPC_X_Hor[7,7]) + (arSS_A[5,8] * arMPC_X_Hor[7,8]) + (arSS_B[5,1] * arMPC_U_Hor[7,1]) + (arSS_B[5,2] * arMPC_U_Hor[7,2]) + (arSS_B[5,3] * arMPC_U_Hor[7,3]) + (arSS_B[5,4] * arMPC_U_Hor[7,4]);
arMPC_X_Hor[8,6] := (arSS_A[6,1] * arMPC_X_Hor[7,1]) + (arSS_A[6,2] * arMPC_X_Hor[7,2]) + (arSS_A[6,3] * arMPC_X_Hor[7,3]) + (arSS_A[6,4] * arMPC_X_Hor[7,4]) + (arSS_A[6,5] * arMPC_X_Hor[7,5]) + (arSS_A[6,6] * arMPC_X_Hor[7,6]) + (arSS_A[6,7] * arMPC_X_Hor[7,7]) + (arSS_A[6,8] * arMPC_X_Hor[7,8]) + (arSS_B[6,1] * arMPC_U_Hor[7,1]) + (arSS_B[6,2] * arMPC_U_Hor[7,2]) + (arSS_B[6,3] * arMPC_U_Hor[7,3]) + (arSS_B[6,4] * arMPC_U_Hor[7,4]);
arMPC_X_Hor[8,7] := (arSS_A[7,1] * arMPC_X_Hor[7,1]) + (arSS_A[7,2] * arMPC_X_Hor[7,2]) + (arSS_A[7,3] * arMPC_X_Hor[7,3]) + (arSS_A[7,4] * arMPC_X_Hor[7,4]) + (arSS_A[7,5] * arMPC_X_Hor[7,5]) + (arSS_A[7,6] * arMPC_X_Hor[7,6]) + (arSS_A[7,7] * arMPC_X_Hor[7,7]) + (arSS_A[7,8] * arMPC_X_Hor[7,8]) + (arSS_B[7,1] * arMPC_U_Hor[7,1]) + (arSS_B[7,2] * arMPC_U_Hor[7,2]) + (arSS_B[7,3] * arMPC_U_Hor[7,3]) + (arSS_B[7,4] * arMPC_U_Hor[7,4]);
arMPC_X_Hor[8,8] := (arSS_A[8,1] * arMPC_X_Hor[7,1]) + (arSS_A[8,2] * arMPC_X_Hor[7,2]) + (arSS_A[8,3] * arMPC_X_Hor[7,3]) + (arSS_A[8,4] * arMPC_X_Hor[7,4]) + (arSS_A[8,5] * arMPC_X_Hor[7,5]) + (arSS_A[8,6] * arMPC_X_Hor[7,6]) + (arSS_A[8,7] * arMPC_X_Hor[7,7]) + (arSS_A[8,8] * arMPC_X_Hor[7,8]) + (arSS_B[8,1] * arMPC_U_Hor[7,1]) + (arSS_B[8,2] * arMPC_U_Hor[7,2]) + (arSS_B[8,3] * arMPC_U_Hor[7,3]) + (arSS_B[8,4] * arMPC_U_Hor[7,4]);

(* Sweep 1 Terminal Co-State Lambda[8] = 2 * P * (X[8] - X_ref) *)
arMPC_Lambda[8,1] := 2.0 * arMPC_P[1] * (arMPC_X_Hor[8,1] - arMPC_X_Ref[1]);
arMPC_Lambda[8,2] := 2.0 * arMPC_P[2] * (arMPC_X_Hor[8,2] - arMPC_X_Ref[2]);
arMPC_Lambda[8,3] := 2.0 * arMPC_P[3] * (arMPC_X_Hor[8,3] - arMPC_X_Ref[3]);
arMPC_Lambda[8,4] := 2.0 * arMPC_P[4] * (arMPC_X_Hor[8,4] - arMPC_X_Ref[4]);
arMPC_Lambda[8,5] := 2.0 * arMPC_P[5] * (arMPC_X_Hor[8,5] - arMPC_X_Ref[5]);
arMPC_Lambda[8,6] := 2.0 * arMPC_P[6] * (arMPC_X_Hor[8,6] - arMPC_X_Ref[6]);
arMPC_Lambda[8,7] := 2.0 * arMPC_P[7] * (arMPC_X_Hor[8,7] - arMPC_X_Ref[7]);
arMPC_Lambda[8,8] := 2.0 * arMPC_P[8] * (arMPC_X_Hor[8,8] - arMPC_X_Ref[8]);

(* Sweep 1 Backward Adjoint & PGD Step k=7 *)
arMPC_Lambda[7,1] := 2.0 * arMPC_Q[1] * (arMPC_X_Hor[7,1] - arMPC_X_Ref[1]) + (arSS_A[1,1] * arMPC_Lambda[8,1]) + (arSS_A[2,1] * arMPC_Lambda[8,2]) + (arSS_A[3,1] * arMPC_Lambda[8,3]) + (arSS_A[4,1] * arMPC_Lambda[8,4]) + (arSS_A[5,1] * arMPC_Lambda[8,5]) + (arSS_A[6,1] * arMPC_Lambda[8,6]) + (arSS_A[7,1] * arMPC_Lambda[8,7]) + (arSS_A[8,1] * arMPC_Lambda[8,8]);
arMPC_Lambda[7,2] := 2.0 * arMPC_Q[2] * (arMPC_X_Hor[7,2] - arMPC_X_Ref[2]) + (arSS_A[1,2] * arMPC_Lambda[8,1]) + (arSS_A[2,2] * arMPC_Lambda[8,2]) + (arSS_A[3,2] * arMPC_Lambda[8,3]) + (arSS_A[4,2] * arMPC_Lambda[8,4]) + (arSS_A[5,2] * arMPC_Lambda[8,5]) + (arSS_A[6,2] * arMPC_Lambda[8,6]) + (arSS_A[7,2] * arMPC_Lambda[8,7]) + (arSS_A[8,2] * arMPC_Lambda[8,8]);
arMPC_Lambda[7,3] := 2.0 * arMPC_Q[3] * (arMPC_X_Hor[7,3] - arMPC_X_Ref[3]) + (arSS_A[1,3] * arMPC_Lambda[8,1]) + (arSS_A[2,3] * arMPC_Lambda[8,2]) + (arSS_A[3,3] * arMPC_Lambda[8,3]) + (arSS_A[4,3] * arMPC_Lambda[8,4]) + (arSS_A[5,3] * arMPC_Lambda[8,5]) + (arSS_A[6,3] * arMPC_Lambda[8,6]) + (arSS_A[7,3] * arMPC_Lambda[8,7]) + (arSS_A[8,3] * arMPC_Lambda[8,8]);
arMPC_Lambda[7,4] := 2.0 * arMPC_Q[4] * (arMPC_X_Hor[7,4] - arMPC_X_Ref[4]) + (arSS_A[1,4] * arMPC_Lambda[8,1]) + (arSS_A[2,4] * arMPC_Lambda[8,2]) + (arSS_A[3,4] * arMPC_Lambda[8,3]) + (arSS_A[4,4] * arMPC_Lambda[8,4]) + (arSS_A[5,4] * arMPC_Lambda[8,5]) + (arSS_A[6,4] * arMPC_Lambda[8,6]) + (arSS_A[7,4] * arMPC_Lambda[8,7]) + (arSS_A[8,4] * arMPC_Lambda[8,8]);
arMPC_Lambda[7,5] := 2.0 * arMPC_Q[5] * (arMPC_X_Hor[7,5] - arMPC_X_Ref[5]) + (arSS_A[1,5] * arMPC_Lambda[8,1]) + (arSS_A[2,5] * arMPC_Lambda[8,2]) + (arSS_A[3,5] * arMPC_Lambda[8,3]) + (arSS_A[4,5] * arMPC_Lambda[8,4]) + (arSS_A[5,5] * arMPC_Lambda[8,5]) + (arSS_A[6,5] * arMPC_Lambda[8,6]) + (arSS_A[7,5] * arMPC_Lambda[8,7]) + (arSS_A[8,5] * arMPC_Lambda[8,8]);
arMPC_Lambda[7,6] := 2.0 * arMPC_Q[6] * (arMPC_X_Hor[7,6] - arMPC_X_Ref[6]) + (arSS_A[1,6] * arMPC_Lambda[8,1]) + (arSS_A[2,6] * arMPC_Lambda[8,2]) + (arSS_A[3,6] * arMPC_Lambda[8,3]) + (arSS_A[4,6] * arMPC_Lambda[8,4]) + (arSS_A[5,6] * arMPC_Lambda[8,5]) + (arSS_A[6,6] * arMPC_Lambda[8,6]) + (arSS_A[7,6] * arMPC_Lambda[8,7]) + (arSS_A[8,6] * arMPC_Lambda[8,8]);
arMPC_Lambda[7,7] := 2.0 * arMPC_Q[7] * (arMPC_X_Hor[7,7] - arMPC_X_Ref[7]) + (arSS_A[1,7] * arMPC_Lambda[8,1]) + (arSS_A[2,7] * arMPC_Lambda[8,2]) + (arSS_A[3,7] * arMPC_Lambda[8,3]) + (arSS_A[4,7] * arMPC_Lambda[8,4]) + (arSS_A[5,7] * arMPC_Lambda[8,5]) + (arSS_A[6,7] * arMPC_Lambda[8,6]) + (arSS_A[7,7] * arMPC_Lambda[8,7]) + (arSS_A[8,7] * arMPC_Lambda[8,8]);
arMPC_Lambda[7,8] := 2.0 * arMPC_Q[8] * (arMPC_X_Hor[7,8] - arMPC_X_Ref[8]) + (arSS_A[1,8] * arMPC_Lambda[8,1]) + (arSS_A[2,8] * arMPC_Lambda[8,2]) + (arSS_A[3,8] * arMPC_Lambda[8,3]) + (arSS_A[4,8] * arMPC_Lambda[8,4]) + (arSS_A[5,8] * arMPC_Lambda[8,5]) + (arSS_A[6,8] * arMPC_Lambda[8,6]) + (arSS_A[7,8] * arMPC_Lambda[8,7]) + (arSS_A[8,8] * arMPC_Lambda[8,8]);
arMPC_GradU[7,1] := 2.0 * arMPC_R[1] * (arMPC_U_Hor[7,1] - arMPC_U_Ref[1]) + (arSS_B[1,1] * arMPC_Lambda[8,1]) + (arSS_B[2,1] * arMPC_Lambda[8,2]) + (arSS_B[3,1] * arMPC_Lambda[8,3]) + (arSS_B[4,1] * arMPC_Lambda[8,4]) + (arSS_B[5,1] * arMPC_Lambda[8,5]) + (arSS_B[6,1] * arMPC_Lambda[8,6]) + (arSS_B[7,1] * arMPC_Lambda[8,7]) + (arSS_B[8,1] * arMPC_Lambda[8,8]);
arMPC_U_Hor[7,1] := arMPC_U_Hor[7,1] - (rMPC_StepAlpha * arMPC_GradU[7,1]);
arMPC_U_Hor[7,1] := MAX(-100.0, MIN(100.0, arMPC_U_Hor[7,1])); (* Clamp valve 1 [%] *)
arMPC_GradU[7,2] := 2.0 * arMPC_R[2] * (arMPC_U_Hor[7,2] - arMPC_U_Ref[2]) + (arSS_B[1,2] * arMPC_Lambda[8,1]) + (arSS_B[2,2] * arMPC_Lambda[8,2]) + (arSS_B[3,2] * arMPC_Lambda[8,3]) + (arSS_B[4,2] * arMPC_Lambda[8,4]) + (arSS_B[5,2] * arMPC_Lambda[8,5]) + (arSS_B[6,2] * arMPC_Lambda[8,6]) + (arSS_B[7,2] * arMPC_Lambda[8,7]) + (arSS_B[8,2] * arMPC_Lambda[8,8]);
arMPC_U_Hor[7,2] := arMPC_U_Hor[7,2] - (rMPC_StepAlpha * arMPC_GradU[7,2]);
arMPC_U_Hor[7,2] := MAX(-100.0, MIN(100.0, arMPC_U_Hor[7,2])); (* Clamp valve 2 [%] *)
arMPC_GradU[7,3] := 2.0 * arMPC_R[3] * (arMPC_U_Hor[7,3] - arMPC_U_Ref[3]) + (arSS_B[1,3] * arMPC_Lambda[8,1]) + (arSS_B[2,3] * arMPC_Lambda[8,2]) + (arSS_B[3,3] * arMPC_Lambda[8,3]) + (arSS_B[4,3] * arMPC_Lambda[8,4]) + (arSS_B[5,3] * arMPC_Lambda[8,5]) + (arSS_B[6,3] * arMPC_Lambda[8,6]) + (arSS_B[7,3] * arMPC_Lambda[8,7]) + (arSS_B[8,3] * arMPC_Lambda[8,8]);
arMPC_U_Hor[7,3] := arMPC_U_Hor[7,3] - (rMPC_StepAlpha * arMPC_GradU[7,3]);
arMPC_U_Hor[7,3] := MAX(-100.0, MIN(100.0, arMPC_U_Hor[7,3])); (* Clamp valve 3 [%] *)
arMPC_GradU[7,4] := 2.0 * arMPC_R[4] * (arMPC_U_Hor[7,4] - arMPC_U_Ref[4]) + (arSS_B[1,4] * arMPC_Lambda[8,1]) + (arSS_B[2,4] * arMPC_Lambda[8,2]) + (arSS_B[3,4] * arMPC_Lambda[8,3]) + (arSS_B[4,4] * arMPC_Lambda[8,4]) + (arSS_B[5,4] * arMPC_Lambda[8,5]) + (arSS_B[6,4] * arMPC_Lambda[8,6]) + (arSS_B[7,4] * arMPC_Lambda[8,7]) + (arSS_B[8,4] * arMPC_Lambda[8,8]);
arMPC_U_Hor[7,4] := arMPC_U_Hor[7,4] - (rMPC_StepAlpha * arMPC_GradU[7,4]);
arMPC_U_Hor[7,4] := MAX(-1.0, MIN(1.0, arMPC_U_Hor[7,4])); (* Clamp OLTC norm [-] *)

(* Sweep 1 Backward Adjoint & PGD Step k=6 *)
arMPC_Lambda[6,1] := 2.0 * arMPC_Q[1] * (arMPC_X_Hor[6,1] - arMPC_X_Ref[1]) + (arSS_A[1,1] * arMPC_Lambda[7,1]) + (arSS_A[2,1] * arMPC_Lambda[7,2]) + (arSS_A[3,1] * arMPC_Lambda[7,3]) + (arSS_A[4,1] * arMPC_Lambda[7,4]) + (arSS_A[5,1] * arMPC_Lambda[7,5]) + (arSS_A[6,1] * arMPC_Lambda[7,6]) + (arSS_A[7,1] * arMPC_Lambda[7,7]) + (arSS_A[8,1] * arMPC_Lambda[7,8]);
arMPC_Lambda[6,2] := 2.0 * arMPC_Q[2] * (arMPC_X_Hor[6,2] - arMPC_X_Ref[2]) + (arSS_A[1,2] * arMPC_Lambda[7,1]) + (arSS_A[2,2] * arMPC_Lambda[7,2]) + (arSS_A[3,2] * arMPC_Lambda[7,3]) + (arSS_A[4,2] * arMPC_Lambda[7,4]) + (arSS_A[5,2] * arMPC_Lambda[7,5]) + (arSS_A[6,2] * arMPC_Lambda[7,6]) + (arSS_A[7,2] * arMPC_Lambda[7,7]) + (arSS_A[8,2] * arMPC_Lambda[7,8]);
arMPC_Lambda[6,3] := 2.0 * arMPC_Q[3] * (arMPC_X_Hor[6,3] - arMPC_X_Ref[3]) + (arSS_A[1,3] * arMPC_Lambda[7,1]) + (arSS_A[2,3] * arMPC_Lambda[7,2]) + (arSS_A[3,3] * arMPC_Lambda[7,3]) + (arSS_A[4,3] * arMPC_Lambda[7,4]) + (arSS_A[5,3] * arMPC_Lambda[7,5]) + (arSS_A[6,3] * arMPC_Lambda[7,6]) + (arSS_A[7,3] * arMPC_Lambda[7,7]) + (arSS_A[8,3] * arMPC_Lambda[7,8]);
arMPC_Lambda[6,4] := 2.0 * arMPC_Q[4] * (arMPC_X_Hor[6,4] - arMPC_X_Ref[4]) + (arSS_A[1,4] * arMPC_Lambda[7,1]) + (arSS_A[2,4] * arMPC_Lambda[7,2]) + (arSS_A[3,4] * arMPC_Lambda[7,3]) + (arSS_A[4,4] * arMPC_Lambda[7,4]) + (arSS_A[5,4] * arMPC_Lambda[7,5]) + (arSS_A[6,4] * arMPC_Lambda[7,6]) + (arSS_A[7,4] * arMPC_Lambda[7,7]) + (arSS_A[8,4] * arMPC_Lambda[7,8]);
arMPC_Lambda[6,5] := 2.0 * arMPC_Q[5] * (arMPC_X_Hor[6,5] - arMPC_X_Ref[5]) + (arSS_A[1,5] * arMPC_Lambda[7,1]) + (arSS_A[2,5] * arMPC_Lambda[7,2]) + (arSS_A[3,5] * arMPC_Lambda[7,3]) + (arSS_A[4,5] * arMPC_Lambda[7,4]) + (arSS_A[5,5] * arMPC_Lambda[7,5]) + (arSS_A[6,5] * arMPC_Lambda[7,6]) + (arSS_A[7,5] * arMPC_Lambda[7,7]) + (arSS_A[8,5] * arMPC_Lambda[7,8]);
arMPC_Lambda[6,6] := 2.0 * arMPC_Q[6] * (arMPC_X_Hor[6,6] - arMPC_X_Ref[6]) + (arSS_A[1,6] * arMPC_Lambda[7,1]) + (arSS_A[2,6] * arMPC_Lambda[7,2]) + (arSS_A[3,6] * arMPC_Lambda[7,3]) + (arSS_A[4,6] * arMPC_Lambda[7,4]) + (arSS_A[5,6] * arMPC_Lambda[7,5]) + (arSS_A[6,6] * arMPC_Lambda[7,6]) + (arSS_A[7,6] * arMPC_Lambda[7,7]) + (arSS_A[8,6] * arMPC_Lambda[7,8]);
arMPC_Lambda[6,7] := 2.0 * arMPC_Q[7] * (arMPC_X_Hor[6,7] - arMPC_X_Ref[7]) + (arSS_A[1,7] * arMPC_Lambda[7,1]) + (arSS_A[2,7] * arMPC_Lambda[7,2]) + (arSS_A[3,7] * arMPC_Lambda[7,3]) + (arSS_A[4,7] * arMPC_Lambda[7,4]) + (arSS_A[5,7] * arMPC_Lambda[7,5]) + (arSS_A[6,7] * arMPC_Lambda[7,6]) + (arSS_A[7,7] * arMPC_Lambda[7,7]) + (arSS_A[8,7] * arMPC_Lambda[7,8]);
arMPC_Lambda[6,8] := 2.0 * arMPC_Q[8] * (arMPC_X_Hor[6,8] - arMPC_X_Ref[8]) + (arSS_A[1,8] * arMPC_Lambda[7,1]) + (arSS_A[2,8] * arMPC_Lambda[7,2]) + (arSS_A[3,8] * arMPC_Lambda[7,3]) + (arSS_A[4,8] * arMPC_Lambda[7,4]) + (arSS_A[5,8] * arMPC_Lambda[7,5]) + (arSS_A[6,8] * arMPC_Lambda[7,6]) + (arSS_A[7,8] * arMPC_Lambda[7,7]) + (arSS_A[8,8] * arMPC_Lambda[7,8]);
arMPC_GradU[6,1] := 2.0 * arMPC_R[1] * (arMPC_U_Hor[6,1] - arMPC_U_Ref[1]) + (arSS_B[1,1] * arMPC_Lambda[7,1]) + (arSS_B[2,1] * arMPC_Lambda[7,2]) + (arSS_B[3,1] * arMPC_Lambda[7,3]) + (arSS_B[4,1] * arMPC_Lambda[7,4]) + (arSS_B[5,1] * arMPC_Lambda[7,5]) + (arSS_B[6,1] * arMPC_Lambda[7,6]) + (arSS_B[7,1] * arMPC_Lambda[7,7]) + (arSS_B[8,1] * arMPC_Lambda[7,8]);
arMPC_U_Hor[6,1] := arMPC_U_Hor[6,1] - (rMPC_StepAlpha * arMPC_GradU[6,1]);
arMPC_U_Hor[6,1] := MAX(-100.0, MIN(100.0, arMPC_U_Hor[6,1])); (* Clamp valve 1 [%] *)
arMPC_GradU[6,2] := 2.0 * arMPC_R[2] * (arMPC_U_Hor[6,2] - arMPC_U_Ref[2]) + (arSS_B[1,2] * arMPC_Lambda[7,1]) + (arSS_B[2,2] * arMPC_Lambda[7,2]) + (arSS_B[3,2] * arMPC_Lambda[7,3]) + (arSS_B[4,2] * arMPC_Lambda[7,4]) + (arSS_B[5,2] * arMPC_Lambda[7,5]) + (arSS_B[6,2] * arMPC_Lambda[7,6]) + (arSS_B[7,2] * arMPC_Lambda[7,7]) + (arSS_B[8,2] * arMPC_Lambda[7,8]);
arMPC_U_Hor[6,2] := arMPC_U_Hor[6,2] - (rMPC_StepAlpha * arMPC_GradU[6,2]);
arMPC_U_Hor[6,2] := MAX(-100.0, MIN(100.0, arMPC_U_Hor[6,2])); (* Clamp valve 2 [%] *)
arMPC_GradU[6,3] := 2.0 * arMPC_R[3] * (arMPC_U_Hor[6,3] - arMPC_U_Ref[3]) + (arSS_B[1,3] * arMPC_Lambda[7,1]) + (arSS_B[2,3] * arMPC_Lambda[7,2]) + (arSS_B[3,3] * arMPC_Lambda[7,3]) + (arSS_B[4,3] * arMPC_Lambda[7,4]) + (arSS_B[5,3] * arMPC_Lambda[7,5]) + (arSS_B[6,3] * arMPC_Lambda[7,6]) + (arSS_B[7,3] * arMPC_Lambda[7,7]) + (arSS_B[8,3] * arMPC_Lambda[7,8]);
arMPC_U_Hor[6,3] := arMPC_U_Hor[6,3] - (rMPC_StepAlpha * arMPC_GradU[6,3]);
arMPC_U_Hor[6,3] := MAX(-100.0, MIN(100.0, arMPC_U_Hor[6,3])); (* Clamp valve 3 [%] *)
arMPC_GradU[6,4] := 2.0 * arMPC_R[4] * (arMPC_U_Hor[6,4] - arMPC_U_Ref[4]) + (arSS_B[1,4] * arMPC_Lambda[7,1]) + (arSS_B[2,4] * arMPC_Lambda[7,2]) + (arSS_B[3,4] * arMPC_Lambda[7,3]) + (arSS_B[4,4] * arMPC_Lambda[7,4]) + (arSS_B[5,4] * arMPC_Lambda[7,5]) + (arSS_B[6,4] * arMPC_Lambda[7,6]) + (arSS_B[7,4] * arMPC_Lambda[7,7]) + (arSS_B[8,4] * arMPC_Lambda[7,8]);
arMPC_U_Hor[6,4] := arMPC_U_Hor[6,4] - (rMPC_StepAlpha * arMPC_GradU[6,4]);
arMPC_U_Hor[6,4] := MAX(-1.0, MIN(1.0, arMPC_U_Hor[6,4])); (* Clamp OLTC norm [-] *)

(* Sweep 1 Backward Adjoint & PGD Step k=5 *)
arMPC_Lambda[5,1] := 2.0 * arMPC_Q[1] * (arMPC_X_Hor[5,1] - arMPC_X_Ref[1]) + (arSS_A[1,1] * arMPC_Lambda[6,1]) + (arSS_A[2,1] * arMPC_Lambda[6,2]) + (arSS_A[3,1] * arMPC_Lambda[6,3]) + (arSS_A[4,1] * arMPC_Lambda[6,4]) + (arSS_A[5,1] * arMPC_Lambda[6,5]) + (arSS_A[6,1] * arMPC_Lambda[6,6]) + (arSS_A[7,1] * arMPC_Lambda[6,7]) + (arSS_A[8,1] * arMPC_Lambda[6,8]);
arMPC_Lambda[5,2] := 2.0 * arMPC_Q[2] * (arMPC_X_Hor[5,2] - arMPC_X_Ref[2]) + (arSS_A[1,2] * arMPC_Lambda[6,1]) + (arSS_A[2,2] * arMPC_Lambda[6,2]) + (arSS_A[3,2] * arMPC_Lambda[6,3]) + (arSS_A[4,2] * arMPC_Lambda[6,4]) + (arSS_A[5,2] * arMPC_Lambda[6,5]) + (arSS_A[6,2] * arMPC_Lambda[6,6]) + (arSS_A[7,2] * arMPC_Lambda[6,7]) + (arSS_A[8,2] * arMPC_Lambda[6,8]);
arMPC_Lambda[5,3] := 2.0 * arMPC_Q[3] * (arMPC_X_Hor[5,3] - arMPC_X_Ref[3]) + (arSS_A[1,3] * arMPC_Lambda[6,1]) + (arSS_A[2,3] * arMPC_Lambda[6,2]) + (arSS_A[3,3] * arMPC_Lambda[6,3]) + (arSS_A[4,3] * arMPC_Lambda[6,4]) + (arSS_A[5,3] * arMPC_Lambda[6,5]) + (arSS_A[6,3] * arMPC_Lambda[6,6]) + (arSS_A[7,3] * arMPC_Lambda[6,7]) + (arSS_A[8,3] * arMPC_Lambda[6,8]);
arMPC_Lambda[5,4] := 2.0 * arMPC_Q[4] * (arMPC_X_Hor[5,4] - arMPC_X_Ref[4]) + (arSS_A[1,4] * arMPC_Lambda[6,1]) + (arSS_A[2,4] * arMPC_Lambda[6,2]) + (arSS_A[3,4] * arMPC_Lambda[6,3]) + (arSS_A[4,4] * arMPC_Lambda[6,4]) + (arSS_A[5,4] * arMPC_Lambda[6,5]) + (arSS_A[6,4] * arMPC_Lambda[6,6]) + (arSS_A[7,4] * arMPC_Lambda[6,7]) + (arSS_A[8,4] * arMPC_Lambda[6,8]);
arMPC_Lambda[5,5] := 2.0 * arMPC_Q[5] * (arMPC_X_Hor[5,5] - arMPC_X_Ref[5]) + (arSS_A[1,5] * arMPC_Lambda[6,1]) + (arSS_A[2,5] * arMPC_Lambda[6,2]) + (arSS_A[3,5] * arMPC_Lambda[6,3]) + (arSS_A[4,5] * arMPC_Lambda[6,4]) + (arSS_A[5,5] * arMPC_Lambda[6,5]) + (arSS_A[6,5] * arMPC_Lambda[6,6]) + (arSS_A[7,5] * arMPC_Lambda[6,7]) + (arSS_A[8,5] * arMPC_Lambda[6,8]);
arMPC_Lambda[5,6] := 2.0 * arMPC_Q[6] * (arMPC_X_Hor[5,6] - arMPC_X_Ref[6]) + (arSS_A[1,6] * arMPC_Lambda[6,1]) + (arSS_A[2,6] * arMPC_Lambda[6,2]) + (arSS_A[3,6] * arMPC_Lambda[6,3]) + (arSS_A[4,6] * arMPC_Lambda[6,4]) + (arSS_A[5,6] * arMPC_Lambda[6,5]) + (arSS_A[6,6] * arMPC_Lambda[6,6]) + (arSS_A[7,6] * arMPC_Lambda[6,7]) + (arSS_A[8,6] * arMPC_Lambda[6,8]);
arMPC_Lambda[5,7] := 2.0 * arMPC_Q[7] * (arMPC_X_Hor[5,7] - arMPC_X_Ref[7]) + (arSS_A[1,7] * arMPC_Lambda[6,1]) + (arSS_A[2,7] * arMPC_Lambda[6,2]) + (arSS_A[3,7] * arMPC_Lambda[6,3]) + (arSS_A[4,7] * arMPC_Lambda[6,4]) + (arSS_A[5,7] * arMPC_Lambda[6,5]) + (arSS_A[6,7] * arMPC_Lambda[6,6]) + (arSS_A[7,7] * arMPC_Lambda[6,7]) + (arSS_A[8,7] * arMPC_Lambda[6,8]);
arMPC_Lambda[5,8] := 2.0 * arMPC_Q[8] * (arMPC_X_Hor[5,8] - arMPC_X_Ref[8]) + (arSS_A[1,8] * arMPC_Lambda[6,1]) + (arSS_A[2,8] * arMPC_Lambda[6,2]) + (arSS_A[3,8] * arMPC_Lambda[6,3]) + (arSS_A[4,8] * arMPC_Lambda[6,4]) + (arSS_A[5,8] * arMPC_Lambda[6,5]) + (arSS_A[6,8] * arMPC_Lambda[6,6]) + (arSS_A[7,8] * arMPC_Lambda[6,7]) + (arSS_A[8,8] * arMPC_Lambda[6,8]);
arMPC_GradU[5,1] := 2.0 * arMPC_R[1] * (arMPC_U_Hor[5,1] - arMPC_U_Ref[1]) + (arSS_B[1,1] * arMPC_Lambda[6,1]) + (arSS_B[2,1] * arMPC_Lambda[6,2]) + (arSS_B[3,1] * arMPC_Lambda[6,3]) + (arSS_B[4,1] * arMPC_Lambda[6,4]) + (arSS_B[5,1] * arMPC_Lambda[6,5]) + (arSS_B[6,1] * arMPC_Lambda[6,6]) + (arSS_B[7,1] * arMPC_Lambda[6,7]) + (arSS_B[8,1] * arMPC_Lambda[6,8]);
arMPC_U_Hor[5,1] := arMPC_U_Hor[5,1] - (rMPC_StepAlpha * arMPC_GradU[5,1]);
arMPC_U_Hor[5,1] := MAX(-100.0, MIN(100.0, arMPC_U_Hor[5,1])); (* Clamp valve 1 [%] *)
arMPC_GradU[5,2] := 2.0 * arMPC_R[2] * (arMPC_U_Hor[5,2] - arMPC_U_Ref[2]) + (arSS_B[1,2] * arMPC_Lambda[6,1]) + (arSS_B[2,2] * arMPC_Lambda[6,2]) + (arSS_B[3,2] * arMPC_Lambda[6,3]) + (arSS_B[4,2] * arMPC_Lambda[6,4]) + (arSS_B[5,2] * arMPC_Lambda[6,5]) + (arSS_B[6,2] * arMPC_Lambda[6,6]) + (arSS_B[7,2] * arMPC_Lambda[6,7]) + (arSS_B[8,2] * arMPC_Lambda[6,8]);
arMPC_U_Hor[5,2] := arMPC_U_Hor[5,2] - (rMPC_StepAlpha * arMPC_GradU[5,2]);
arMPC_U_Hor[5,2] := MAX(-100.0, MIN(100.0, arMPC_U_Hor[5,2])); (* Clamp valve 2 [%] *)
arMPC_GradU[5,3] := 2.0 * arMPC_R[3] * (arMPC_U_Hor[5,3] - arMPC_U_Ref[3]) + (arSS_B[1,3] * arMPC_Lambda[6,1]) + (arSS_B[2,3] * arMPC_Lambda[6,2]) + (arSS_B[3,3] * arMPC_Lambda[6,3]) + (arSS_B[4,3] * arMPC_Lambda[6,4]) + (arSS_B[5,3] * arMPC_Lambda[6,5]) + (arSS_B[6,3] * arMPC_Lambda[6,6]) + (arSS_B[7,3] * arMPC_Lambda[6,7]) + (arSS_B[8,3] * arMPC_Lambda[6,8]);
arMPC_U_Hor[5,3] := arMPC_U_Hor[5,3] - (rMPC_StepAlpha * arMPC_GradU[5,3]);
arMPC_U_Hor[5,3] := MAX(-100.0, MIN(100.0, arMPC_U_Hor[5,3])); (* Clamp valve 3 [%] *)
arMPC_GradU[5,4] := 2.0 * arMPC_R[4] * (arMPC_U_Hor[5,4] - arMPC_U_Ref[4]) + (arSS_B[1,4] * arMPC_Lambda[6,1]) + (arSS_B[2,4] * arMPC_Lambda[6,2]) + (arSS_B[3,4] * arMPC_Lambda[6,3]) + (arSS_B[4,4] * arMPC_Lambda[6,4]) + (arSS_B[5,4] * arMPC_Lambda[6,5]) + (arSS_B[6,4] * arMPC_Lambda[6,6]) + (arSS_B[7,4] * arMPC_Lambda[6,7]) + (arSS_B[8,4] * arMPC_Lambda[6,8]);
arMPC_U_Hor[5,4] := arMPC_U_Hor[5,4] - (rMPC_StepAlpha * arMPC_GradU[5,4]);
arMPC_U_Hor[5,4] := MAX(-1.0, MIN(1.0, arMPC_U_Hor[5,4])); (* Clamp OLTC norm [-] *)

(* Sweep 1 Backward Adjoint & PGD Step k=4 *)
arMPC_Lambda[4,1] := 2.0 * arMPC_Q[1] * (arMPC_X_Hor[4,1] - arMPC_X_Ref[1]) + (arSS_A[1,1] * arMPC_Lambda[5,1]) + (arSS_A[2,1] * arMPC_Lambda[5,2]) + (arSS_A[3,1] * arMPC_Lambda[5,3]) + (arSS_A[4,1] * arMPC_Lambda[5,4]) + (arSS_A[5,1] * arMPC_Lambda[5,5]) + (arSS_A[6,1] * arMPC_Lambda[5,6]) + (arSS_A[7,1] * arMPC_Lambda[5,7]) + (arSS_A[8,1] * arMPC_Lambda[5,8]);
arMPC_Lambda[4,2] := 2.0 * arMPC_Q[2] * (arMPC_X_Hor[4,2] - arMPC_X_Ref[2]) + (arSS_A[1,2] * arMPC_Lambda[5,1]) + (arSS_A[2,2] * arMPC_Lambda[5,2]) + (arSS_A[3,2] * arMPC_Lambda[5,3]) + (arSS_A[4,2] * arMPC_Lambda[5,4]) + (arSS_A[5,2] * arMPC_Lambda[5,5]) + (arSS_A[6,2] * arMPC_Lambda[5,6]) + (arSS_A[7,2] * arMPC_Lambda[5,7]) + (arSS_A[8,2] * arMPC_Lambda[5,8]);
arMPC_Lambda[4,3] := 2.0 * arMPC_Q[3] * (arMPC_X_Hor[4,3] - arMPC_X_Ref[3]) + (arSS_A[1,3] * arMPC_Lambda[5,1]) + (arSS_A[2,3] * arMPC_Lambda[5,2]) + (arSS_A[3,3] * arMPC_Lambda[5,3]) + (arSS_A[4,3] * arMPC_Lambda[5,4]) + (arSS_A[5,3] * arMPC_Lambda[5,5]) + (arSS_A[6,3] * arMPC_Lambda[5,6]) + (arSS_A[7,3] * arMPC_Lambda[5,7]) + (arSS_A[8,3] * arMPC_Lambda[5,8]);
arMPC_Lambda[4,4] := 2.0 * arMPC_Q[4] * (arMPC_X_Hor[4,4] - arMPC_X_Ref[4]) + (arSS_A[1,4] * arMPC_Lambda[5,1]) + (arSS_A[2,4] * arMPC_Lambda[5,2]) + (arSS_A[3,4] * arMPC_Lambda[5,3]) + (arSS_A[4,4] * arMPC_Lambda[5,4]) + (arSS_A[5,4] * arMPC_Lambda[5,5]) + (arSS_A[6,4] * arMPC_Lambda[5,6]) + (arSS_A[7,4] * arMPC_Lambda[5,7]) + (arSS_A[8,4] * arMPC_Lambda[5,8]);
arMPC_Lambda[4,5] := 2.0 * arMPC_Q[5] * (arMPC_X_Hor[4,5] - arMPC_X_Ref[5]) + (arSS_A[1,5] * arMPC_Lambda[5,1]) + (arSS_A[2,5] * arMPC_Lambda[5,2]) + (arSS_A[3,5] * arMPC_Lambda[5,3]) + (arSS_A[4,5] * arMPC_Lambda[5,4]) + (arSS_A[5,5] * arMPC_Lambda[5,5]) + (arSS_A[6,5] * arMPC_Lambda[5,6]) + (arSS_A[7,5] * arMPC_Lambda[5,7]) + (arSS_A[8,5] * arMPC_Lambda[5,8]);
arMPC_Lambda[4,6] := 2.0 * arMPC_Q[6] * (arMPC_X_Hor[4,6] - arMPC_X_Ref[6]) + (arSS_A[1,6] * arMPC_Lambda[5,1]) + (arSS_A[2,6] * arMPC_Lambda[5,2]) + (arSS_A[3,6] * arMPC_Lambda[5,3]) + (arSS_A[4,6] * arMPC_Lambda[5,4]) + (arSS_A[5,6] * arMPC_Lambda[5,5]) + (arSS_A[6,6] * arMPC_Lambda[5,6]) + (arSS_A[7,6] * arMPC_Lambda[5,7]) + (arSS_A[8,6] * arMPC_Lambda[5,8]);
arMPC_Lambda[4,7] := 2.0 * arMPC_Q[7] * (arMPC_X_Hor[4,7] - arMPC_X_Ref[7]) + (arSS_A[1,7] * arMPC_Lambda[5,1]) + (arSS_A[2,7] * arMPC_Lambda[5,2]) + (arSS_A[3,7] * arMPC_Lambda[5,3]) + (arSS_A[4,7] * arMPC_Lambda[5,4]) + (arSS_A[5,7] * arMPC_Lambda[5,5]) + (arSS_A[6,7] * arMPC_Lambda[5,6]) + (arSS_A[7,7] * arMPC_Lambda[5,7]) + (arSS_A[8,7] * arMPC_Lambda[5,8]);
arMPC_Lambda[4,8] := 2.0 * arMPC_Q[8] * (arMPC_X_Hor[4,8] - arMPC_X_Ref[8]) + (arSS_A[1,8] * arMPC_Lambda[5,1]) + (arSS_A[2,8] * arMPC_Lambda[5,2]) + (arSS_A[3,8] * arMPC_Lambda[5,3]) + (arSS_A[4,8] * arMPC_Lambda[5,4]) + (arSS_A[5,8] * arMPC_Lambda[5,5]) + (arSS_A[6,8] * arMPC_Lambda[5,6]) + (arSS_A[7,8] * arMPC_Lambda[5,7]) + (arSS_A[8,8] * arMPC_Lambda[5,8]);
arMPC_GradU[4,1] := 2.0 * arMPC_R[1] * (arMPC_U_Hor[4,1] - arMPC_U_Ref[1]) + (arSS_B[1,1] * arMPC_Lambda[5,1]) + (arSS_B[2,1] * arMPC_Lambda[5,2]) + (arSS_B[3,1] * arMPC_Lambda[5,3]) + (arSS_B[4,1] * arMPC_Lambda[5,4]) + (arSS_B[5,1] * arMPC_Lambda[5,5]) + (arSS_B[6,1] * arMPC_Lambda[5,6]) + (arSS_B[7,1] * arMPC_Lambda[5,7]) + (arSS_B[8,1] * arMPC_Lambda[5,8]);
arMPC_U_Hor[4,1] := arMPC_U_Hor[4,1] - (rMPC_StepAlpha * arMPC_GradU[4,1]);
arMPC_U_Hor[4,1] := MAX(-100.0, MIN(100.0, arMPC_U_Hor[4,1])); (* Clamp valve 1 [%] *)
arMPC_GradU[4,2] := 2.0 * arMPC_R[2] * (arMPC_U_Hor[4,2] - arMPC_U_Ref[2]) + (arSS_B[1,2] * arMPC_Lambda[5,1]) + (arSS_B[2,2] * arMPC_Lambda[5,2]) + (arSS_B[3,2] * arMPC_Lambda[5,3]) + (arSS_B[4,2] * arMPC_Lambda[5,4]) + (arSS_B[5,2] * arMPC_Lambda[5,5]) + (arSS_B[6,2] * arMPC_Lambda[5,6]) + (arSS_B[7,2] * arMPC_Lambda[5,7]) + (arSS_B[8,2] * arMPC_Lambda[5,8]);
arMPC_U_Hor[4,2] := arMPC_U_Hor[4,2] - (rMPC_StepAlpha * arMPC_GradU[4,2]);
arMPC_U_Hor[4,2] := MAX(-100.0, MIN(100.0, arMPC_U_Hor[4,2])); (* Clamp valve 2 [%] *)
arMPC_GradU[4,3] := 2.0 * arMPC_R[3] * (arMPC_U_Hor[4,3] - arMPC_U_Ref[3]) + (arSS_B[1,3] * arMPC_Lambda[5,1]) + (arSS_B[2,3] * arMPC_Lambda[5,2]) + (arSS_B[3,3] * arMPC_Lambda[5,3]) + (arSS_B[4,3] * arMPC_Lambda[5,4]) + (arSS_B[5,3] * arMPC_Lambda[5,5]) + (arSS_B[6,3] * arMPC_Lambda[5,6]) + (arSS_B[7,3] * arMPC_Lambda[5,7]) + (arSS_B[8,3] * arMPC_Lambda[5,8]);
arMPC_U_Hor[4,3] := arMPC_U_Hor[4,3] - (rMPC_StepAlpha * arMPC_GradU[4,3]);
arMPC_U_Hor[4,3] := MAX(-100.0, MIN(100.0, arMPC_U_Hor[4,3])); (* Clamp valve 3 [%] *)
arMPC_GradU[4,4] := 2.0 * arMPC_R[4] * (arMPC_U_Hor[4,4] - arMPC_U_Ref[4]) + (arSS_B[1,4] * arMPC_Lambda[5,1]) + (arSS_B[2,4] * arMPC_Lambda[5,2]) + (arSS_B[3,4] * arMPC_Lambda[5,3]) + (arSS_B[4,4] * arMPC_Lambda[5,4]) + (arSS_B[5,4] * arMPC_Lambda[5,5]) + (arSS_B[6,4] * arMPC_Lambda[5,6]) + (arSS_B[7,4] * arMPC_Lambda[5,7]) + (arSS_B[8,4] * arMPC_Lambda[5,8]);
arMPC_U_Hor[4,4] := arMPC_U_Hor[4,4] - (rMPC_StepAlpha * arMPC_GradU[4,4]);
arMPC_U_Hor[4,4] := MAX(-1.0, MIN(1.0, arMPC_U_Hor[4,4])); (* Clamp OLTC norm [-] *)

(* Sweep 1 Backward Adjoint & PGD Step k=3 *)
arMPC_Lambda[3,1] := 2.0 * arMPC_Q[1] * (arMPC_X_Hor[3,1] - arMPC_X_Ref[1]) + (arSS_A[1,1] * arMPC_Lambda[4,1]) + (arSS_A[2,1] * arMPC_Lambda[4,2]) + (arSS_A[3,1] * arMPC_Lambda[4,3]) + (arSS_A[4,1] * arMPC_Lambda[4,4]) + (arSS_A[5,1] * arMPC_Lambda[4,5]) + (arSS_A[6,1] * arMPC_Lambda[4,6]) + (arSS_A[7,1] * arMPC_Lambda[4,7]) + (arSS_A[8,1] * arMPC_Lambda[4,8]);
arMPC_Lambda[3,2] := 2.0 * arMPC_Q[2] * (arMPC_X_Hor[3,2] - arMPC_X_Ref[2]) + (arSS_A[1,2] * arMPC_Lambda[4,1]) + (arSS_A[2,2] * arMPC_Lambda[4,2]) + (arSS_A[3,2] * arMPC_Lambda[4,3]) + (arSS_A[4,2] * arMPC_Lambda[4,4]) + (arSS_A[5,2] * arMPC_Lambda[4,5]) + (arSS_A[6,2] * arMPC_Lambda[4,6]) + (arSS_A[7,2] * arMPC_Lambda[4,7]) + (arSS_A[8,2] * arMPC_Lambda[4,8]);
arMPC_Lambda[3,3] := 2.0 * arMPC_Q[3] * (arMPC_X_Hor[3,3] - arMPC_X_Ref[3]) + (arSS_A[1,3] * arMPC_Lambda[4,1]) + (arSS_A[2,3] * arMPC_Lambda[4,2]) + (arSS_A[3,3] * arMPC_Lambda[4,3]) + (arSS_A[4,3] * arMPC_Lambda[4,4]) + (arSS_A[5,3] * arMPC_Lambda[4,5]) + (arSS_A[6,3] * arMPC_Lambda[4,6]) + (arSS_A[7,3] * arMPC_Lambda[4,7]) + (arSS_A[8,3] * arMPC_Lambda[4,8]);
arMPC_Lambda[3,4] := 2.0 * arMPC_Q[4] * (arMPC_X_Hor[3,4] - arMPC_X_Ref[4]) + (arSS_A[1,4] * arMPC_Lambda[4,1]) + (arSS_A[2,4] * arMPC_Lambda[4,2]) + (arSS_A[3,4] * arMPC_Lambda[4,3]) + (arSS_A[4,4] * arMPC_Lambda[4,4]) + (arSS_A[5,4] * arMPC_Lambda[4,5]) + (arSS_A[6,4] * arMPC_Lambda[4,6]) + (arSS_A[7,4] * arMPC_Lambda[4,7]) + (arSS_A[8,4] * arMPC_Lambda[4,8]);
arMPC_Lambda[3,5] := 2.0 * arMPC_Q[5] * (arMPC_X_Hor[3,5] - arMPC_X_Ref[5]) + (arSS_A[1,5] * arMPC_Lambda[4,1]) + (arSS_A[2,5] * arMPC_Lambda[4,2]) + (arSS_A[3,5] * arMPC_Lambda[4,3]) + (arSS_A[4,5] * arMPC_Lambda[4,4]) + (arSS_A[5,5] * arMPC_Lambda[4,5]) + (arSS_A[6,5] * arMPC_Lambda[4,6]) + (arSS_A[7,5] * arMPC_Lambda[4,7]) + (arSS_A[8,5] * arMPC_Lambda[4,8]);
arMPC_Lambda[3,6] := 2.0 * arMPC_Q[6] * (arMPC_X_Hor[3,6] - arMPC_X_Ref[6]) + (arSS_A[1,6] * arMPC_Lambda[4,1]) + (arSS_A[2,6] * arMPC_Lambda[4,2]) + (arSS_A[3,6] * arMPC_Lambda[4,3]) + (arSS_A[4,6] * arMPC_Lambda[4,4]) + (arSS_A[5,6] * arMPC_Lambda[4,5]) + (arSS_A[6,6] * arMPC_Lambda[4,6]) + (arSS_A[7,6] * arMPC_Lambda[4,7]) + (arSS_A[8,6] * arMPC_Lambda[4,8]);
arMPC_Lambda[3,7] := 2.0 * arMPC_Q[7] * (arMPC_X_Hor[3,7] - arMPC_X_Ref[7]) + (arSS_A[1,7] * arMPC_Lambda[4,1]) + (arSS_A[2,7] * arMPC_Lambda[4,2]) + (arSS_A[3,7] * arMPC_Lambda[4,3]) + (arSS_A[4,7] * arMPC_Lambda[4,4]) + (arSS_A[5,7] * arMPC_Lambda[4,5]) + (arSS_A[6,7] * arMPC_Lambda[4,6]) + (arSS_A[7,7] * arMPC_Lambda[4,7]) + (arSS_A[8,7] * arMPC_Lambda[4,8]);
arMPC_Lambda[3,8] := 2.0 * arMPC_Q[8] * (arMPC_X_Hor[3,8] - arMPC_X_Ref[8]) + (arSS_A[1,8] * arMPC_Lambda[4,1]) + (arSS_A[2,8] * arMPC_Lambda[4,2]) + (arSS_A[3,8] * arMPC_Lambda[4,3]) + (arSS_A[4,8] * arMPC_Lambda[4,4]) + (arSS_A[5,8] * arMPC_Lambda[4,5]) + (arSS_A[6,8] * arMPC_Lambda[4,6]) + (arSS_A[7,8] * arMPC_Lambda[4,7]) + (arSS_A[8,8] * arMPC_Lambda[4,8]);
arMPC_GradU[3,1] := 2.0 * arMPC_R[1] * (arMPC_U_Hor[3,1] - arMPC_U_Ref[1]) + (arSS_B[1,1] * arMPC_Lambda[4,1]) + (arSS_B[2,1] * arMPC_Lambda[4,2]) + (arSS_B[3,1] * arMPC_Lambda[4,3]) + (arSS_B[4,1] * arMPC_Lambda[4,4]) + (arSS_B[5,1] * arMPC_Lambda[4,5]) + (arSS_B[6,1] * arMPC_Lambda[4,6]) + (arSS_B[7,1] * arMPC_Lambda[4,7]) + (arSS_B[8,1] * arMPC_Lambda[4,8]);
arMPC_U_Hor[3,1] := arMPC_U_Hor[3,1] - (rMPC_StepAlpha * arMPC_GradU[3,1]);
arMPC_U_Hor[3,1] := MAX(-100.0, MIN(100.0, arMPC_U_Hor[3,1])); (* Clamp valve 1 [%] *)
arMPC_GradU[3,2] := 2.0 * arMPC_R[2] * (arMPC_U_Hor[3,2] - arMPC_U_Ref[2]) + (arSS_B[1,2] * arMPC_Lambda[4,1]) + (arSS_B[2,2] * arMPC_Lambda[4,2]) + (arSS_B[3,2] * arMPC_Lambda[4,3]) + (arSS_B[4,2] * arMPC_Lambda[4,4]) + (arSS_B[5,2] * arMPC_Lambda[4,5]) + (arSS_B[6,2] * arMPC_Lambda[4,6]) + (arSS_B[7,2] * arMPC_Lambda[4,7]) + (arSS_B[8,2] * arMPC_Lambda[4,8]);
arMPC_U_Hor[3,2] := arMPC_U_Hor[3,2] - (rMPC_StepAlpha * arMPC_GradU[3,2]);
arMPC_U_Hor[3,2] := MAX(-100.0, MIN(100.0, arMPC_U_Hor[3,2])); (* Clamp valve 2 [%] *)
arMPC_GradU[3,3] := 2.0 * arMPC_R[3] * (arMPC_U_Hor[3,3] - arMPC_U_Ref[3]) + (arSS_B[1,3] * arMPC_Lambda[4,1]) + (arSS_B[2,3] * arMPC_Lambda[4,2]) + (arSS_B[3,3] * arMPC_Lambda[4,3]) + (arSS_B[4,3] * arMPC_Lambda[4,4]) + (arSS_B[5,3] * arMPC_Lambda[4,5]) + (arSS_B[6,3] * arMPC_Lambda[4,6]) + (arSS_B[7,3] * arMPC_Lambda[4,7]) + (arSS_B[8,3] * arMPC_Lambda[4,8]);
arMPC_U_Hor[3,3] := arMPC_U_Hor[3,3] - (rMPC_StepAlpha * arMPC_GradU[3,3]);
arMPC_U_Hor[3,3] := MAX(-100.0, MIN(100.0, arMPC_U_Hor[3,3])); (* Clamp valve 3 [%] *)
arMPC_GradU[3,4] := 2.0 * arMPC_R[4] * (arMPC_U_Hor[3,4] - arMPC_U_Ref[4]) + (arSS_B[1,4] * arMPC_Lambda[4,1]) + (arSS_B[2,4] * arMPC_Lambda[4,2]) + (arSS_B[3,4] * arMPC_Lambda[4,3]) + (arSS_B[4,4] * arMPC_Lambda[4,4]) + (arSS_B[5,4] * arMPC_Lambda[4,5]) + (arSS_B[6,4] * arMPC_Lambda[4,6]) + (arSS_B[7,4] * arMPC_Lambda[4,7]) + (arSS_B[8,4] * arMPC_Lambda[4,8]);
arMPC_U_Hor[3,4] := arMPC_U_Hor[3,4] - (rMPC_StepAlpha * arMPC_GradU[3,4]);
arMPC_U_Hor[3,4] := MAX(-1.0, MIN(1.0, arMPC_U_Hor[3,4])); (* Clamp OLTC norm [-] *)

(* Sweep 1 Backward Adjoint & PGD Step k=2 *)
arMPC_Lambda[2,1] := 2.0 * arMPC_Q[1] * (arMPC_X_Hor[2,1] - arMPC_X_Ref[1]) + (arSS_A[1,1] * arMPC_Lambda[3,1]) + (arSS_A[2,1] * arMPC_Lambda[3,2]) + (arSS_A[3,1] * arMPC_Lambda[3,3]) + (arSS_A[4,1] * arMPC_Lambda[3,4]) + (arSS_A[5,1] * arMPC_Lambda[3,5]) + (arSS_A[6,1] * arMPC_Lambda[3,6]) + (arSS_A[7,1] * arMPC_Lambda[3,7]) + (arSS_A[8,1] * arMPC_Lambda[3,8]);
arMPC_Lambda[2,2] := 2.0 * arMPC_Q[2] * (arMPC_X_Hor[2,2] - arMPC_X_Ref[2]) + (arSS_A[1,2] * arMPC_Lambda[3,1]) + (arSS_A[2,2] * arMPC_Lambda[3,2]) + (arSS_A[3,2] * arMPC_Lambda[3,3]) + (arSS_A[4,2] * arMPC_Lambda[3,4]) + (arSS_A[5,2] * arMPC_Lambda[3,5]) + (arSS_A[6,2] * arMPC_Lambda[3,6]) + (arSS_A[7,2] * arMPC_Lambda[3,7]) + (arSS_A[8,2] * arMPC_Lambda[3,8]);
arMPC_Lambda[2,3] := 2.0 * arMPC_Q[3] * (arMPC_X_Hor[2,3] - arMPC_X_Ref[3]) + (arSS_A[1,3] * arMPC_Lambda[3,1]) + (arSS_A[2,3] * arMPC_Lambda[3,2]) + (arSS_A[3,3] * arMPC_Lambda[3,3]) + (arSS_A[4,3] * arMPC_Lambda[3,4]) + (arSS_A[5,3] * arMPC_Lambda[3,5]) + (arSS_A[6,3] * arMPC_Lambda[3,6]) + (arSS_A[7,3] * arMPC_Lambda[3,7]) + (arSS_A[8,3] * arMPC_Lambda[3,8]);
arMPC_Lambda[2,4] := 2.0 * arMPC_Q[4] * (arMPC_X_Hor[2,4] - arMPC_X_Ref[4]) + (arSS_A[1,4] * arMPC_Lambda[3,1]) + (arSS_A[2,4] * arMPC_Lambda[3,2]) + (arSS_A[3,4] * arMPC_Lambda[3,3]) + (arSS_A[4,4] * arMPC_Lambda[3,4]) + (arSS_A[5,4] * arMPC_Lambda[3,5]) + (arSS_A[6,4] * arMPC_Lambda[3,6]) + (arSS_A[7,4] * arMPC_Lambda[3,7]) + (arSS_A[8,4] * arMPC_Lambda[3,8]);
arMPC_Lambda[2,5] := 2.0 * arMPC_Q[5] * (arMPC_X_Hor[2,5] - arMPC_X_Ref[5]) + (arSS_A[1,5] * arMPC_Lambda[3,1]) + (arSS_A[2,5] * arMPC_Lambda[3,2]) + (arSS_A[3,5] * arMPC_Lambda[3,3]) + (arSS_A[4,5] * arMPC_Lambda[3,4]) + (arSS_A[5,5] * arMPC_Lambda[3,5]) + (arSS_A[6,5] * arMPC_Lambda[3,6]) + (arSS_A[7,5] * arMPC_Lambda[3,7]) + (arSS_A[8,5] * arMPC_Lambda[3,8]);
arMPC_Lambda[2,6] := 2.0 * arMPC_Q[6] * (arMPC_X_Hor[2,6] - arMPC_X_Ref[6]) + (arSS_A[1,6] * arMPC_Lambda[3,1]) + (arSS_A[2,6] * arMPC_Lambda[3,2]) + (arSS_A[3,6] * arMPC_Lambda[3,3]) + (arSS_A[4,6] * arMPC_Lambda[3,4]) + (arSS_A[5,6] * arMPC_Lambda[3,5]) + (arSS_A[6,6] * arMPC_Lambda[3,6]) + (arSS_A[7,6] * arMPC_Lambda[3,7]) + (arSS_A[8,6] * arMPC_Lambda[3,8]);
arMPC_Lambda[2,7] := 2.0 * arMPC_Q[7] * (arMPC_X_Hor[2,7] - arMPC_X_Ref[7]) + (arSS_A[1,7] * arMPC_Lambda[3,1]) + (arSS_A[2,7] * arMPC_Lambda[3,2]) + (arSS_A[3,7] * arMPC_Lambda[3,3]) + (arSS_A[4,7] * arMPC_Lambda[3,4]) + (arSS_A[5,7] * arMPC_Lambda[3,5]) + (arSS_A[6,7] * arMPC_Lambda[3,6]) + (arSS_A[7,7] * arMPC_Lambda[3,7]) + (arSS_A[8,7] * arMPC_Lambda[3,8]);
arMPC_Lambda[2,8] := 2.0 * arMPC_Q[8] * (arMPC_X_Hor[2,8] - arMPC_X_Ref[8]) + (arSS_A[1,8] * arMPC_Lambda[3,1]) + (arSS_A[2,8] * arMPC_Lambda[3,2]) + (arSS_A[3,8] * arMPC_Lambda[3,3]) + (arSS_A[4,8] * arMPC_Lambda[3,4]) + (arSS_A[5,8] * arMPC_Lambda[3,5]) + (arSS_A[6,8] * arMPC_Lambda[3,6]) + (arSS_A[7,8] * arMPC_Lambda[3,7]) + (arSS_A[8,8] * arMPC_Lambda[3,8]);
arMPC_GradU[2,1] := 2.0 * arMPC_R[1] * (arMPC_U_Hor[2,1] - arMPC_U_Ref[1]) + (arSS_B[1,1] * arMPC_Lambda[3,1]) + (arSS_B[2,1] * arMPC_Lambda[3,2]) + (arSS_B[3,1] * arMPC_Lambda[3,3]) + (arSS_B[4,1] * arMPC_Lambda[3,4]) + (arSS_B[5,1] * arMPC_Lambda[3,5]) + (arSS_B[6,1] * arMPC_Lambda[3,6]) + (arSS_B[7,1] * arMPC_Lambda[3,7]) + (arSS_B[8,1] * arMPC_Lambda[3,8]);
arMPC_U_Hor[2,1] := arMPC_U_Hor[2,1] - (rMPC_StepAlpha * arMPC_GradU[2,1]);
arMPC_U_Hor[2,1] := MAX(-100.0, MIN(100.0, arMPC_U_Hor[2,1])); (* Clamp valve 1 [%] *)
arMPC_GradU[2,2] := 2.0 * arMPC_R[2] * (arMPC_U_Hor[2,2] - arMPC_U_Ref[2]) + (arSS_B[1,2] * arMPC_Lambda[3,1]) + (arSS_B[2,2] * arMPC_Lambda[3,2]) + (arSS_B[3,2] * arMPC_Lambda[3,3]) + (arSS_B[4,2] * arMPC_Lambda[3,4]) + (arSS_B[5,2] * arMPC_Lambda[3,5]) + (arSS_B[6,2] * arMPC_Lambda[3,6]) + (arSS_B[7,2] * arMPC_Lambda[3,7]) + (arSS_B[8,2] * arMPC_Lambda[3,8]);
arMPC_U_Hor[2,2] := arMPC_U_Hor[2,2] - (rMPC_StepAlpha * arMPC_GradU[2,2]);
arMPC_U_Hor[2,2] := MAX(-100.0, MIN(100.0, arMPC_U_Hor[2,2])); (* Clamp valve 2 [%] *)
arMPC_GradU[2,3] := 2.0 * arMPC_R[3] * (arMPC_U_Hor[2,3] - arMPC_U_Ref[3]) + (arSS_B[1,3] * arMPC_Lambda[3,1]) + (arSS_B[2,3] * arMPC_Lambda[3,2]) + (arSS_B[3,3] * arMPC_Lambda[3,3]) + (arSS_B[4,3] * arMPC_Lambda[3,4]) + (arSS_B[5,3] * arMPC_Lambda[3,5]) + (arSS_B[6,3] * arMPC_Lambda[3,6]) + (arSS_B[7,3] * arMPC_Lambda[3,7]) + (arSS_B[8,3] * arMPC_Lambda[3,8]);
arMPC_U_Hor[2,3] := arMPC_U_Hor[2,3] - (rMPC_StepAlpha * arMPC_GradU[2,3]);
arMPC_U_Hor[2,3] := MAX(-100.0, MIN(100.0, arMPC_U_Hor[2,3])); (* Clamp valve 3 [%] *)
arMPC_GradU[2,4] := 2.0 * arMPC_R[4] * (arMPC_U_Hor[2,4] - arMPC_U_Ref[4]) + (arSS_B[1,4] * arMPC_Lambda[3,1]) + (arSS_B[2,4] * arMPC_Lambda[3,2]) + (arSS_B[3,4] * arMPC_Lambda[3,3]) + (arSS_B[4,4] * arMPC_Lambda[3,4]) + (arSS_B[5,4] * arMPC_Lambda[3,5]) + (arSS_B[6,4] * arMPC_Lambda[3,6]) + (arSS_B[7,4] * arMPC_Lambda[3,7]) + (arSS_B[8,4] * arMPC_Lambda[3,8]);
arMPC_U_Hor[2,4] := arMPC_U_Hor[2,4] - (rMPC_StepAlpha * arMPC_GradU[2,4]);
arMPC_U_Hor[2,4] := MAX(-1.0, MIN(1.0, arMPC_U_Hor[2,4])); (* Clamp OLTC norm [-] *)

(* Sweep 1 Backward Adjoint & PGD Step k=1 *)
arMPC_Lambda[1,1] := 2.0 * arMPC_Q[1] * (arMPC_X_Hor[1,1] - arMPC_X_Ref[1]) + (arSS_A[1,1] * arMPC_Lambda[2,1]) + (arSS_A[2,1] * arMPC_Lambda[2,2]) + (arSS_A[3,1] * arMPC_Lambda[2,3]) + (arSS_A[4,1] * arMPC_Lambda[2,4]) + (arSS_A[5,1] * arMPC_Lambda[2,5]) + (arSS_A[6,1] * arMPC_Lambda[2,6]) + (arSS_A[7,1] * arMPC_Lambda[2,7]) + (arSS_A[8,1] * arMPC_Lambda[2,8]);
arMPC_Lambda[1,2] := 2.0 * arMPC_Q[2] * (arMPC_X_Hor[1,2] - arMPC_X_Ref[2]) + (arSS_A[1,2] * arMPC_Lambda[2,1]) + (arSS_A[2,2] * arMPC_Lambda[2,2]) + (arSS_A[3,2] * arMPC_Lambda[2,3]) + (arSS_A[4,2] * arMPC_Lambda[2,4]) + (arSS_A[5,2] * arMPC_Lambda[2,5]) + (arSS_A[6,2] * arMPC_Lambda[2,6]) + (arSS_A[7,2] * arMPC_Lambda[2,7]) + (arSS_A[8,2] * arMPC_Lambda[2,8]);
arMPC_Lambda[1,3] := 2.0 * arMPC_Q[3] * (arMPC_X_Hor[1,3] - arMPC_X_Ref[3]) + (arSS_A[1,3] * arMPC_Lambda[2,1]) + (arSS_A[2,3] * arMPC_Lambda[2,2]) + (arSS_A[3,3] * arMPC_Lambda[2,3]) + (arSS_A[4,3] * arMPC_Lambda[2,4]) + (arSS_A[5,3] * arMPC_Lambda[2,5]) + (arSS_A[6,3] * arMPC_Lambda[2,6]) + (arSS_A[7,3] * arMPC_Lambda[2,7]) + (arSS_A[8,3] * arMPC_Lambda[2,8]);
arMPC_Lambda[1,4] := 2.0 * arMPC_Q[4] * (arMPC_X_Hor[1,4] - arMPC_X_Ref[4]) + (arSS_A[1,4] * arMPC_Lambda[2,1]) + (arSS_A[2,4] * arMPC_Lambda[2,2]) + (arSS_A[3,4] * arMPC_Lambda[2,3]) + (arSS_A[4,4] * arMPC_Lambda[2,4]) + (arSS_A[5,4] * arMPC_Lambda[2,5]) + (arSS_A[6,4] * arMPC_Lambda[2,6]) + (arSS_A[7,4] * arMPC_Lambda[2,7]) + (arSS_A[8,4] * arMPC_Lambda[2,8]);
arMPC_Lambda[1,5] := 2.0 * arMPC_Q[5] * (arMPC_X_Hor[1,5] - arMPC_X_Ref[5]) + (arSS_A[1,5] * arMPC_Lambda[2,1]) + (arSS_A[2,5] * arMPC_Lambda[2,2]) + (arSS_A[3,5] * arMPC_Lambda[2,3]) + (arSS_A[4,5] * arMPC_Lambda[2,4]) + (arSS_A[5,5] * arMPC_Lambda[2,5]) + (arSS_A[6,5] * arMPC_Lambda[2,6]) + (arSS_A[7,5] * arMPC_Lambda[2,7]) + (arSS_A[8,5] * arMPC_Lambda[2,8]);
arMPC_Lambda[1,6] := 2.0 * arMPC_Q[6] * (arMPC_X_Hor[1,6] - arMPC_X_Ref[6]) + (arSS_A[1,6] * arMPC_Lambda[2,1]) + (arSS_A[2,6] * arMPC_Lambda[2,2]) + (arSS_A[3,6] * arMPC_Lambda[2,3]) + (arSS_A[4,6] * arMPC_Lambda[2,4]) + (arSS_A[5,6] * arMPC_Lambda[2,5]) + (arSS_A[6,6] * arMPC_Lambda[2,6]) + (arSS_A[7,6] * arMPC_Lambda[2,7]) + (arSS_A[8,6] * arMPC_Lambda[2,8]);
arMPC_Lambda[1,7] := 2.0 * arMPC_Q[7] * (arMPC_X_Hor[1,7] - arMPC_X_Ref[7]) + (arSS_A[1,7] * arMPC_Lambda[2,1]) + (arSS_A[2,7] * arMPC_Lambda[2,2]) + (arSS_A[3,7] * arMPC_Lambda[2,3]) + (arSS_A[4,7] * arMPC_Lambda[2,4]) + (arSS_A[5,7] * arMPC_Lambda[2,5]) + (arSS_A[6,7] * arMPC_Lambda[2,6]) + (arSS_A[7,7] * arMPC_Lambda[2,7]) + (arSS_A[8,7] * arMPC_Lambda[2,8]);
arMPC_Lambda[1,8] := 2.0 * arMPC_Q[8] * (arMPC_X_Hor[1,8] - arMPC_X_Ref[8]) + (arSS_A[1,8] * arMPC_Lambda[2,1]) + (arSS_A[2,8] * arMPC_Lambda[2,2]) + (arSS_A[3,8] * arMPC_Lambda[2,3]) + (arSS_A[4,8] * arMPC_Lambda[2,4]) + (arSS_A[5,8] * arMPC_Lambda[2,5]) + (arSS_A[6,8] * arMPC_Lambda[2,6]) + (arSS_A[7,8] * arMPC_Lambda[2,7]) + (arSS_A[8,8] * arMPC_Lambda[2,8]);
arMPC_GradU[1,1] := 2.0 * arMPC_R[1] * (arMPC_U_Hor[1,1] - arMPC_U_Ref[1]) + (arSS_B[1,1] * arMPC_Lambda[2,1]) + (arSS_B[2,1] * arMPC_Lambda[2,2]) + (arSS_B[3,1] * arMPC_Lambda[2,3]) + (arSS_B[4,1] * arMPC_Lambda[2,4]) + (arSS_B[5,1] * arMPC_Lambda[2,5]) + (arSS_B[6,1] * arMPC_Lambda[2,6]) + (arSS_B[7,1] * arMPC_Lambda[2,7]) + (arSS_B[8,1] * arMPC_Lambda[2,8]);
arMPC_U_Hor[1,1] := arMPC_U_Hor[1,1] - (rMPC_StepAlpha * arMPC_GradU[1,1]);
arMPC_U_Hor[1,1] := MAX(-100.0, MIN(100.0, arMPC_U_Hor[1,1])); (* Clamp valve 1 [%] *)
arMPC_GradU[1,2] := 2.0 * arMPC_R[2] * (arMPC_U_Hor[1,2] - arMPC_U_Ref[2]) + (arSS_B[1,2] * arMPC_Lambda[2,1]) + (arSS_B[2,2] * arMPC_Lambda[2,2]) + (arSS_B[3,2] * arMPC_Lambda[2,3]) + (arSS_B[4,2] * arMPC_Lambda[2,4]) + (arSS_B[5,2] * arMPC_Lambda[2,5]) + (arSS_B[6,2] * arMPC_Lambda[2,6]) + (arSS_B[7,2] * arMPC_Lambda[2,7]) + (arSS_B[8,2] * arMPC_Lambda[2,8]);
arMPC_U_Hor[1,2] := arMPC_U_Hor[1,2] - (rMPC_StepAlpha * arMPC_GradU[1,2]);
arMPC_U_Hor[1,2] := MAX(-100.0, MIN(100.0, arMPC_U_Hor[1,2])); (* Clamp valve 2 [%] *)
arMPC_GradU[1,3] := 2.0 * arMPC_R[3] * (arMPC_U_Hor[1,3] - arMPC_U_Ref[3]) + (arSS_B[1,3] * arMPC_Lambda[2,1]) + (arSS_B[2,3] * arMPC_Lambda[2,2]) + (arSS_B[3,3] * arMPC_Lambda[2,3]) + (arSS_B[4,3] * arMPC_Lambda[2,4]) + (arSS_B[5,3] * arMPC_Lambda[2,5]) + (arSS_B[6,3] * arMPC_Lambda[2,6]) + (arSS_B[7,3] * arMPC_Lambda[2,7]) + (arSS_B[8,3] * arMPC_Lambda[2,8]);
arMPC_U_Hor[1,3] := arMPC_U_Hor[1,3] - (rMPC_StepAlpha * arMPC_GradU[1,3]);
arMPC_U_Hor[1,3] := MAX(-100.0, MIN(100.0, arMPC_U_Hor[1,3])); (* Clamp valve 3 [%] *)
arMPC_GradU[1,4] := 2.0 * arMPC_R[4] * (arMPC_U_Hor[1,4] - arMPC_U_Ref[4]) + (arSS_B[1,4] * arMPC_Lambda[2,1]) + (arSS_B[2,4] * arMPC_Lambda[2,2]) + (arSS_B[3,4] * arMPC_Lambda[2,3]) + (arSS_B[4,4] * arMPC_Lambda[2,4]) + (arSS_B[5,4] * arMPC_Lambda[2,5]) + (arSS_B[6,4] * arMPC_Lambda[2,6]) + (arSS_B[7,4] * arMPC_Lambda[2,7]) + (arSS_B[8,4] * arMPC_Lambda[2,8]);
arMPC_U_Hor[1,4] := arMPC_U_Hor[1,4] - (rMPC_StepAlpha * arMPC_GradU[1,4]);
arMPC_U_Hor[1,4] := MAX(-1.0, MIN(1.0, arMPC_U_Hor[1,4])); (* Clamp OLTC norm [-] *)

(* Sweep 1 Backward Adjoint & PGD Step k=0 *)
arMPC_Lambda[0,1] := 2.0 * arMPC_Q[1] * (arMPC_X_Hor[0,1] - arMPC_X_Ref[1]) + (arSS_A[1,1] * arMPC_Lambda[1,1]) + (arSS_A[2,1] * arMPC_Lambda[1,2]) + (arSS_A[3,1] * arMPC_Lambda[1,3]) + (arSS_A[4,1] * arMPC_Lambda[1,4]) + (arSS_A[5,1] * arMPC_Lambda[1,5]) + (arSS_A[6,1] * arMPC_Lambda[1,6]) + (arSS_A[7,1] * arMPC_Lambda[1,7]) + (arSS_A[8,1] * arMPC_Lambda[1,8]);
arMPC_Lambda[0,2] := 2.0 * arMPC_Q[2] * (arMPC_X_Hor[0,2] - arMPC_X_Ref[2]) + (arSS_A[1,2] * arMPC_Lambda[1,1]) + (arSS_A[2,2] * arMPC_Lambda[1,2]) + (arSS_A[3,2] * arMPC_Lambda[1,3]) + (arSS_A[4,2] * arMPC_Lambda[1,4]) + (arSS_A[5,2] * arMPC_Lambda[1,5]) + (arSS_A[6,2] * arMPC_Lambda[1,6]) + (arSS_A[7,2] * arMPC_Lambda[1,7]) + (arSS_A[8,2] * arMPC_Lambda[1,8]);
arMPC_Lambda[0,3] := 2.0 * arMPC_Q[3] * (arMPC_X_Hor[0,3] - arMPC_X_Ref[3]) + (arSS_A[1,3] * arMPC_Lambda[1,1]) + (arSS_A[2,3] * arMPC_Lambda[1,2]) + (arSS_A[3,3] * arMPC_Lambda[1,3]) + (arSS_A[4,3] * arMPC_Lambda[1,4]) + (arSS_A[5,3] * arMPC_Lambda[1,5]) + (arSS_A[6,3] * arMPC_Lambda[1,6]) + (arSS_A[7,3] * arMPC_Lambda[1,7]) + (arSS_A[8,3] * arMPC_Lambda[1,8]);
arMPC_Lambda[0,4] := 2.0 * arMPC_Q[4] * (arMPC_X_Hor[0,4] - arMPC_X_Ref[4]) + (arSS_A[1,4] * arMPC_Lambda[1,1]) + (arSS_A[2,4] * arMPC_Lambda[1,2]) + (arSS_A[3,4] * arMPC_Lambda[1,3]) + (arSS_A[4,4] * arMPC_Lambda[1,4]) + (arSS_A[5,4] * arMPC_Lambda[1,5]) + (arSS_A[6,4] * arMPC_Lambda[1,6]) + (arSS_A[7,4] * arMPC_Lambda[1,7]) + (arSS_A[8,4] * arMPC_Lambda[1,8]);
arMPC_Lambda[0,5] := 2.0 * arMPC_Q[5] * (arMPC_X_Hor[0,5] - arMPC_X_Ref[5]) + (arSS_A[1,5] * arMPC_Lambda[1,1]) + (arSS_A[2,5] * arMPC_Lambda[1,2]) + (arSS_A[3,5] * arMPC_Lambda[1,3]) + (arSS_A[4,5] * arMPC_Lambda[1,4]) + (arSS_A[5,5] * arMPC_Lambda[1,5]) + (arSS_A[6,5] * arMPC_Lambda[1,6]) + (arSS_A[7,5] * arMPC_Lambda[1,7]) + (arSS_A[8,5] * arMPC_Lambda[1,8]);
arMPC_Lambda[0,6] := 2.0 * arMPC_Q[6] * (arMPC_X_Hor[0,6] - arMPC_X_Ref[6]) + (arSS_A[1,6] * arMPC_Lambda[1,1]) + (arSS_A[2,6] * arMPC_Lambda[1,2]) + (arSS_A[3,6] * arMPC_Lambda[1,3]) + (arSS_A[4,6] * arMPC_Lambda[1,4]) + (arSS_A[5,6] * arMPC_Lambda[1,5]) + (arSS_A[6,6] * arMPC_Lambda[1,6]) + (arSS_A[7,6] * arMPC_Lambda[1,7]) + (arSS_A[8,6] * arMPC_Lambda[1,8]);
arMPC_Lambda[0,7] := 2.0 * arMPC_Q[7] * (arMPC_X_Hor[0,7] - arMPC_X_Ref[7]) + (arSS_A[1,7] * arMPC_Lambda[1,1]) + (arSS_A[2,7] * arMPC_Lambda[1,2]) + (arSS_A[3,7] * arMPC_Lambda[1,3]) + (arSS_A[4,7] * arMPC_Lambda[1,4]) + (arSS_A[5,7] * arMPC_Lambda[1,5]) + (arSS_A[6,7] * arMPC_Lambda[1,6]) + (arSS_A[7,7] * arMPC_Lambda[1,7]) + (arSS_A[8,7] * arMPC_Lambda[1,8]);
arMPC_Lambda[0,8] := 2.0 * arMPC_Q[8] * (arMPC_X_Hor[0,8] - arMPC_X_Ref[8]) + (arSS_A[1,8] * arMPC_Lambda[1,1]) + (arSS_A[2,8] * arMPC_Lambda[1,2]) + (arSS_A[3,8] * arMPC_Lambda[1,3]) + (arSS_A[4,8] * arMPC_Lambda[1,4]) + (arSS_A[5,8] * arMPC_Lambda[1,5]) + (arSS_A[6,8] * arMPC_Lambda[1,6]) + (arSS_A[7,8] * arMPC_Lambda[1,7]) + (arSS_A[8,8] * arMPC_Lambda[1,8]);
arMPC_GradU[0,1] := 2.0 * arMPC_R[1] * (arMPC_U_Hor[0,1] - arMPC_U_Ref[1]) + (arSS_B[1,1] * arMPC_Lambda[1,1]) + (arSS_B[2,1] * arMPC_Lambda[1,2]) + (arSS_B[3,1] * arMPC_Lambda[1,3]) + (arSS_B[4,1] * arMPC_Lambda[1,4]) + (arSS_B[5,1] * arMPC_Lambda[1,5]) + (arSS_B[6,1] * arMPC_Lambda[1,6]) + (arSS_B[7,1] * arMPC_Lambda[1,7]) + (arSS_B[8,1] * arMPC_Lambda[1,8]);
arMPC_U_Hor[0,1] := arMPC_U_Hor[0,1] - (rMPC_StepAlpha * arMPC_GradU[0,1]);
arMPC_U_Hor[0,1] := MAX(-100.0, MIN(100.0, arMPC_U_Hor[0,1])); (* Clamp valve 1 [%] *)
arMPC_GradU[0,2] := 2.0 * arMPC_R[2] * (arMPC_U_Hor[0,2] - arMPC_U_Ref[2]) + (arSS_B[1,2] * arMPC_Lambda[1,1]) + (arSS_B[2,2] * arMPC_Lambda[1,2]) + (arSS_B[3,2] * arMPC_Lambda[1,3]) + (arSS_B[4,2] * arMPC_Lambda[1,4]) + (arSS_B[5,2] * arMPC_Lambda[1,5]) + (arSS_B[6,2] * arMPC_Lambda[1,6]) + (arSS_B[7,2] * arMPC_Lambda[1,7]) + (arSS_B[8,2] * arMPC_Lambda[1,8]);
arMPC_U_Hor[0,2] := arMPC_U_Hor[0,2] - (rMPC_StepAlpha * arMPC_GradU[0,2]);
arMPC_U_Hor[0,2] := MAX(-100.0, MIN(100.0, arMPC_U_Hor[0,2])); (* Clamp valve 2 [%] *)
arMPC_GradU[0,3] := 2.0 * arMPC_R[3] * (arMPC_U_Hor[0,3] - arMPC_U_Ref[3]) + (arSS_B[1,3] * arMPC_Lambda[1,1]) + (arSS_B[2,3] * arMPC_Lambda[1,2]) + (arSS_B[3,3] * arMPC_Lambda[1,3]) + (arSS_B[4,3] * arMPC_Lambda[1,4]) + (arSS_B[5,3] * arMPC_Lambda[1,5]) + (arSS_B[6,3] * arMPC_Lambda[1,6]) + (arSS_B[7,3] * arMPC_Lambda[1,7]) + (arSS_B[8,3] * arMPC_Lambda[1,8]);
arMPC_U_Hor[0,3] := arMPC_U_Hor[0,3] - (rMPC_StepAlpha * arMPC_GradU[0,3]);
arMPC_U_Hor[0,3] := MAX(-100.0, MIN(100.0, arMPC_U_Hor[0,3])); (* Clamp valve 3 [%] *)
arMPC_GradU[0,4] := 2.0 * arMPC_R[4] * (arMPC_U_Hor[0,4] - arMPC_U_Ref[4]) + (arSS_B[1,4] * arMPC_Lambda[1,1]) + (arSS_B[2,4] * arMPC_Lambda[1,2]) + (arSS_B[3,4] * arMPC_Lambda[1,3]) + (arSS_B[4,4] * arMPC_Lambda[1,4]) + (arSS_B[5,4] * arMPC_Lambda[1,5]) + (arSS_B[6,4] * arMPC_Lambda[1,6]) + (arSS_B[7,4] * arMPC_Lambda[1,7]) + (arSS_B[8,4] * arMPC_Lambda[1,8]);
arMPC_U_Hor[0,4] := arMPC_U_Hor[0,4] - (rMPC_StepAlpha * arMPC_GradU[0,4]);
arMPC_U_Hor[0,4] := MAX(-1.0, MIN(1.0, arMPC_U_Hor[0,4])); (* Clamp OLTC norm [-] *)

(* --- 3.2.2: UNROLLED N=8 MPC PROJECTED GRADIENT DESCENT SWEEP #2 --- *)
(* Sweep 2 Forward Prediction Step k=0 -> k+1=1 *)
arMPC_X_Hor[1,1] := (arSS_A[1,1] * arMPC_X_Hor[0,1]) + (arSS_A[1,2] * arMPC_X_Hor[0,2]) + (arSS_A[1,3] * arMPC_X_Hor[0,3]) + (arSS_A[1,4] * arMPC_X_Hor[0,4]) + (arSS_A[1,5] * arMPC_X_Hor[0,5]) + (arSS_A[1,6] * arMPC_X_Hor[0,6]) + (arSS_A[1,7] * arMPC_X_Hor[0,7]) + (arSS_A[1,8] * arMPC_X_Hor[0,8]) + (arSS_B[1,1] * arMPC_U_Hor[0,1]) + (arSS_B[1,2] * arMPC_U_Hor[0,2]) + (arSS_B[1,3] * arMPC_U_Hor[0,3]) + (arSS_B[1,4] * arMPC_U_Hor[0,4]);
arMPC_X_Hor[1,2] := (arSS_A[2,1] * arMPC_X_Hor[0,1]) + (arSS_A[2,2] * arMPC_X_Hor[0,2]) + (arSS_A[2,3] * arMPC_X_Hor[0,3]) + (arSS_A[2,4] * arMPC_X_Hor[0,4]) + (arSS_A[2,5] * arMPC_X_Hor[0,5]) + (arSS_A[2,6] * arMPC_X_Hor[0,6]) + (arSS_A[2,7] * arMPC_X_Hor[0,7]) + (arSS_A[2,8] * arMPC_X_Hor[0,8]) + (arSS_B[2,1] * arMPC_U_Hor[0,1]) + (arSS_B[2,2] * arMPC_U_Hor[0,2]) + (arSS_B[2,3] * arMPC_U_Hor[0,3]) + (arSS_B[2,4] * arMPC_U_Hor[0,4]);
arMPC_X_Hor[1,3] := (arSS_A[3,1] * arMPC_X_Hor[0,1]) + (arSS_A[3,2] * arMPC_X_Hor[0,2]) + (arSS_A[3,3] * arMPC_X_Hor[0,3]) + (arSS_A[3,4] * arMPC_X_Hor[0,4]) + (arSS_A[3,5] * arMPC_X_Hor[0,5]) + (arSS_A[3,6] * arMPC_X_Hor[0,6]) + (arSS_A[3,7] * arMPC_X_Hor[0,7]) + (arSS_A[3,8] * arMPC_X_Hor[0,8]) + (arSS_B[3,1] * arMPC_U_Hor[0,1]) + (arSS_B[3,2] * arMPC_U_Hor[0,2]) + (arSS_B[3,3] * arMPC_U_Hor[0,3]) + (arSS_B[3,4] * arMPC_U_Hor[0,4]);
arMPC_X_Hor[1,4] := (arSS_A[4,1] * arMPC_X_Hor[0,1]) + (arSS_A[4,2] * arMPC_X_Hor[0,2]) + (arSS_A[4,3] * arMPC_X_Hor[0,3]) + (arSS_A[4,4] * arMPC_X_Hor[0,4]) + (arSS_A[4,5] * arMPC_X_Hor[0,5]) + (arSS_A[4,6] * arMPC_X_Hor[0,6]) + (arSS_A[4,7] * arMPC_X_Hor[0,7]) + (arSS_A[4,8] * arMPC_X_Hor[0,8]) + (arSS_B[4,1] * arMPC_U_Hor[0,1]) + (arSS_B[4,2] * arMPC_U_Hor[0,2]) + (arSS_B[4,3] * arMPC_U_Hor[0,3]) + (arSS_B[4,4] * arMPC_U_Hor[0,4]);
arMPC_X_Hor[1,5] := (arSS_A[5,1] * arMPC_X_Hor[0,1]) + (arSS_A[5,2] * arMPC_X_Hor[0,2]) + (arSS_A[5,3] * arMPC_X_Hor[0,3]) + (arSS_A[5,4] * arMPC_X_Hor[0,4]) + (arSS_A[5,5] * arMPC_X_Hor[0,5]) + (arSS_A[5,6] * arMPC_X_Hor[0,6]) + (arSS_A[5,7] * arMPC_X_Hor[0,7]) + (arSS_A[5,8] * arMPC_X_Hor[0,8]) + (arSS_B[5,1] * arMPC_U_Hor[0,1]) + (arSS_B[5,2] * arMPC_U_Hor[0,2]) + (arSS_B[5,3] * arMPC_U_Hor[0,3]) + (arSS_B[5,4] * arMPC_U_Hor[0,4]);
arMPC_X_Hor[1,6] := (arSS_A[6,1] * arMPC_X_Hor[0,1]) + (arSS_A[6,2] * arMPC_X_Hor[0,2]) + (arSS_A[6,3] * arMPC_X_Hor[0,3]) + (arSS_A[6,4] * arMPC_X_Hor[0,4]) + (arSS_A[6,5] * arMPC_X_Hor[0,5]) + (arSS_A[6,6] * arMPC_X_Hor[0,6]) + (arSS_A[6,7] * arMPC_X_Hor[0,7]) + (arSS_A[6,8] * arMPC_X_Hor[0,8]) + (arSS_B[6,1] * arMPC_U_Hor[0,1]) + (arSS_B[6,2] * arMPC_U_Hor[0,2]) + (arSS_B[6,3] * arMPC_U_Hor[0,3]) + (arSS_B[6,4] * arMPC_U_Hor[0,4]);
arMPC_X_Hor[1,7] := (arSS_A[7,1] * arMPC_X_Hor[0,1]) + (arSS_A[7,2] * arMPC_X_Hor[0,2]) + (arSS_A[7,3] * arMPC_X_Hor[0,3]) + (arSS_A[7,4] * arMPC_X_Hor[0,4]) + (arSS_A[7,5] * arMPC_X_Hor[0,5]) + (arSS_A[7,6] * arMPC_X_Hor[0,6]) + (arSS_A[7,7] * arMPC_X_Hor[0,7]) + (arSS_A[7,8] * arMPC_X_Hor[0,8]) + (arSS_B[7,1] * arMPC_U_Hor[0,1]) + (arSS_B[7,2] * arMPC_U_Hor[0,2]) + (arSS_B[7,3] * arMPC_U_Hor[0,3]) + (arSS_B[7,4] * arMPC_U_Hor[0,4]);
arMPC_X_Hor[1,8] := (arSS_A[8,1] * arMPC_X_Hor[0,1]) + (arSS_A[8,2] * arMPC_X_Hor[0,2]) + (arSS_A[8,3] * arMPC_X_Hor[0,3]) + (arSS_A[8,4] * arMPC_X_Hor[0,4]) + (arSS_A[8,5] * arMPC_X_Hor[0,5]) + (arSS_A[8,6] * arMPC_X_Hor[0,6]) + (arSS_A[8,7] * arMPC_X_Hor[0,7]) + (arSS_A[8,8] * arMPC_X_Hor[0,8]) + (arSS_B[8,1] * arMPC_U_Hor[0,1]) + (arSS_B[8,2] * arMPC_U_Hor[0,2]) + (arSS_B[8,3] * arMPC_U_Hor[0,3]) + (arSS_B[8,4] * arMPC_U_Hor[0,4]);
(* Sweep 2 Forward Prediction Step k=1 -> k+1=2 *)
arMPC_X_Hor[2,1] := (arSS_A[1,1] * arMPC_X_Hor[1,1]) + (arSS_A[1,2] * arMPC_X_Hor[1,2]) + (arSS_A[1,3] * arMPC_X_Hor[1,3]) + (arSS_A[1,4] * arMPC_X_Hor[1,4]) + (arSS_A[1,5] * arMPC_X_Hor[1,5]) + (arSS_A[1,6] * arMPC_X_Hor[1,6]) + (arSS_A[1,7] * arMPC_X_Hor[1,7]) + (arSS_A[1,8] * arMPC_X_Hor[1,8]) + (arSS_B[1,1] * arMPC_U_Hor[1,1]) + (arSS_B[1,2] * arMPC_U_Hor[1,2]) + (arSS_B[1,3] * arMPC_U_Hor[1,3]) + (arSS_B[1,4] * arMPC_U_Hor[1,4]);
arMPC_X_Hor[2,2] := (arSS_A[2,1] * arMPC_X_Hor[1,1]) + (arSS_A[2,2] * arMPC_X_Hor[1,2]) + (arSS_A[2,3] * arMPC_X_Hor[1,3]) + (arSS_A[2,4] * arMPC_X_Hor[1,4]) + (arSS_A[2,5] * arMPC_X_Hor[1,5]) + (arSS_A[2,6] * arMPC_X_Hor[1,6]) + (arSS_A[2,7] * arMPC_X_Hor[1,7]) + (arSS_A[2,8] * arMPC_X_Hor[1,8]) + (arSS_B[2,1] * arMPC_U_Hor[1,1]) + (arSS_B[2,2] * arMPC_U_Hor[1,2]) + (arSS_B[2,3] * arMPC_U_Hor[1,3]) + (arSS_B[2,4] * arMPC_U_Hor[1,4]);
arMPC_X_Hor[2,3] := (arSS_A[3,1] * arMPC_X_Hor[1,1]) + (arSS_A[3,2] * arMPC_X_Hor[1,2]) + (arSS_A[3,3] * arMPC_X_Hor[1,3]) + (arSS_A[3,4] * arMPC_X_Hor[1,4]) + (arSS_A[3,5] * arMPC_X_Hor[1,5]) + (arSS_A[3,6] * arMPC_X_Hor[1,6]) + (arSS_A[3,7] * arMPC_X_Hor[1,7]) + (arSS_A[3,8] * arMPC_X_Hor[1,8]) + (arSS_B[3,1] * arMPC_U_Hor[1,1]) + (arSS_B[3,2] * arMPC_U_Hor[1,2]) + (arSS_B[3,3] * arMPC_U_Hor[1,3]) + (arSS_B[3,4] * arMPC_U_Hor[1,4]);
arMPC_X_Hor[2,4] := (arSS_A[4,1] * arMPC_X_Hor[1,1]) + (arSS_A[4,2] * arMPC_X_Hor[1,2]) + (arSS_A[4,3] * arMPC_X_Hor[1,3]) + (arSS_A[4,4] * arMPC_X_Hor[1,4]) + (arSS_A[4,5] * arMPC_X_Hor[1,5]) + (arSS_A[4,6] * arMPC_X_Hor[1,6]) + (arSS_A[4,7] * arMPC_X_Hor[1,7]) + (arSS_A[4,8] * arMPC_X_Hor[1,8]) + (arSS_B[4,1] * arMPC_U_Hor[1,1]) + (arSS_B[4,2] * arMPC_U_Hor[1,2]) + (arSS_B[4,3] * arMPC_U_Hor[1,3]) + (arSS_B[4,4] * arMPC_U_Hor[1,4]);
arMPC_X_Hor[2,5] := (arSS_A[5,1] * arMPC_X_Hor[1,1]) + (arSS_A[5,2] * arMPC_X_Hor[1,2]) + (arSS_A[5,3] * arMPC_X_Hor[1,3]) + (arSS_A[5,4] * arMPC_X_Hor[1,4]) + (arSS_A[5,5] * arMPC_X_Hor[1,5]) + (arSS_A[5,6] * arMPC_X_Hor[1,6]) + (arSS_A[5,7] * arMPC_X_Hor[1,7]) + (arSS_A[5,8] * arMPC_X_Hor[1,8]) + (arSS_B[5,1] * arMPC_U_Hor[1,1]) + (arSS_B[5,2] * arMPC_U_Hor[1,2]) + (arSS_B[5,3] * arMPC_U_Hor[1,3]) + (arSS_B[5,4] * arMPC_U_Hor[1,4]);
arMPC_X_Hor[2,6] := (arSS_A[6,1] * arMPC_X_Hor[1,1]) + (arSS_A[6,2] * arMPC_X_Hor[1,2]) + (arSS_A[6,3] * arMPC_X_Hor[1,3]) + (arSS_A[6,4] * arMPC_X_Hor[1,4]) + (arSS_A[6,5] * arMPC_X_Hor[1,5]) + (arSS_A[6,6] * arMPC_X_Hor[1,6]) + (arSS_A[6,7] * arMPC_X_Hor[1,7]) + (arSS_A[6,8] * arMPC_X_Hor[1,8]) + (arSS_B[6,1] * arMPC_U_Hor[1,1]) + (arSS_B[6,2] * arMPC_U_Hor[1,2]) + (arSS_B[6,3] * arMPC_U_Hor[1,3]) + (arSS_B[6,4] * arMPC_U_Hor[1,4]);
arMPC_X_Hor[2,7] := (arSS_A[7,1] * arMPC_X_Hor[1,1]) + (arSS_A[7,2] * arMPC_X_Hor[1,2]) + (arSS_A[7,3] * arMPC_X_Hor[1,3]) + (arSS_A[7,4] * arMPC_X_Hor[1,4]) + (arSS_A[7,5] * arMPC_X_Hor[1,5]) + (arSS_A[7,6] * arMPC_X_Hor[1,6]) + (arSS_A[7,7] * arMPC_X_Hor[1,7]) + (arSS_A[7,8] * arMPC_X_Hor[1,8]) + (arSS_B[7,1] * arMPC_U_Hor[1,1]) + (arSS_B[7,2] * arMPC_U_Hor[1,2]) + (arSS_B[7,3] * arMPC_U_Hor[1,3]) + (arSS_B[7,4] * arMPC_U_Hor[1,4]);
arMPC_X_Hor[2,8] := (arSS_A[8,1] * arMPC_X_Hor[1,1]) + (arSS_A[8,2] * arMPC_X_Hor[1,2]) + (arSS_A[8,3] * arMPC_X_Hor[1,3]) + (arSS_A[8,4] * arMPC_X_Hor[1,4]) + (arSS_A[8,5] * arMPC_X_Hor[1,5]) + (arSS_A[8,6] * arMPC_X_Hor[1,6]) + (arSS_A[8,7] * arMPC_X_Hor[1,7]) + (arSS_A[8,8] * arMPC_X_Hor[1,8]) + (arSS_B[8,1] * arMPC_U_Hor[1,1]) + (arSS_B[8,2] * arMPC_U_Hor[1,2]) + (arSS_B[8,3] * arMPC_U_Hor[1,3]) + (arSS_B[8,4] * arMPC_U_Hor[1,4]);
(* Sweep 2 Forward Prediction Step k=2 -> k+1=3 *)
arMPC_X_Hor[3,1] := (arSS_A[1,1] * arMPC_X_Hor[2,1]) + (arSS_A[1,2] * arMPC_X_Hor[2,2]) + (arSS_A[1,3] * arMPC_X_Hor[2,3]) + (arSS_A[1,4] * arMPC_X_Hor[2,4]) + (arSS_A[1,5] * arMPC_X_Hor[2,5]) + (arSS_A[1,6] * arMPC_X_Hor[2,6]) + (arSS_A[1,7] * arMPC_X_Hor[2,7]) + (arSS_A[1,8] * arMPC_X_Hor[2,8]) + (arSS_B[1,1] * arMPC_U_Hor[2,1]) + (arSS_B[1,2] * arMPC_U_Hor[2,2]) + (arSS_B[1,3] * arMPC_U_Hor[2,3]) + (arSS_B[1,4] * arMPC_U_Hor[2,4]);
arMPC_X_Hor[3,2] := (arSS_A[2,1] * arMPC_X_Hor[2,1]) + (arSS_A[2,2] * arMPC_X_Hor[2,2]) + (arSS_A[2,3] * arMPC_X_Hor[2,3]) + (arSS_A[2,4] * arMPC_X_Hor[2,4]) + (arSS_A[2,5] * arMPC_X_Hor[2,5]) + (arSS_A[2,6] * arMPC_X_Hor[2,6]) + (arSS_A[2,7] * arMPC_X_Hor[2,7]) + (arSS_A[2,8] * arMPC_X_Hor[2,8]) + (arSS_B[2,1] * arMPC_U_Hor[2,1]) + (arSS_B[2,2] * arMPC_U_Hor[2,2]) + (arSS_B[2,3] * arMPC_U_Hor[2,3]) + (arSS_B[2,4] * arMPC_U_Hor[2,4]);
arMPC_X_Hor[3,3] := (arSS_A[3,1] * arMPC_X_Hor[2,1]) + (arSS_A[3,2] * arMPC_X_Hor[2,2]) + (arSS_A[3,3] * arMPC_X_Hor[2,3]) + (arSS_A[3,4] * arMPC_X_Hor[2,4]) + (arSS_A[3,5] * arMPC_X_Hor[2,5]) + (arSS_A[3,6] * arMPC_X_Hor[2,6]) + (arSS_A[3,7] * arMPC_X_Hor[2,7]) + (arSS_A[3,8] * arMPC_X_Hor[2,8]) + (arSS_B[3,1] * arMPC_U_Hor[2,1]) + (arSS_B[3,2] * arMPC_U_Hor[2,2]) + (arSS_B[3,3] * arMPC_U_Hor[2,3]) + (arSS_B[3,4] * arMPC_U_Hor[2,4]);
arMPC_X_Hor[3,4] := (arSS_A[4,1] * arMPC_X_Hor[2,1]) + (arSS_A[4,2] * arMPC_X_Hor[2,2]) + (arSS_A[4,3] * arMPC_X_Hor[2,3]) + (arSS_A[4,4] * arMPC_X_Hor[2,4]) + (arSS_A[4,5] * arMPC_X_Hor[2,5]) + (arSS_A[4,6] * arMPC_X_Hor[2,6]) + (arSS_A[4,7] * arMPC_X_Hor[2,7]) + (arSS_A[4,8] * arMPC_X_Hor[2,8]) + (arSS_B[4,1] * arMPC_U_Hor[2,1]) + (arSS_B[4,2] * arMPC_U_Hor[2,2]) + (arSS_B[4,3] * arMPC_U_Hor[2,3]) + (arSS_B[4,4] * arMPC_U_Hor[2,4]);
arMPC_X_Hor[3,5] := (arSS_A[5,1] * arMPC_X_Hor[2,1]) + (arSS_A[5,2] * arMPC_X_Hor[2,2]) + (arSS_A[5,3] * arMPC_X_Hor[2,3]) + (arSS_A[5,4] * arMPC_X_Hor[2,4]) + (arSS_A[5,5] * arMPC_X_Hor[2,5]) + (arSS_A[5,6] * arMPC_X_Hor[2,6]) + (arSS_A[5,7] * arMPC_X_Hor[2,7]) + (arSS_A[5,8] * arMPC_X_Hor[2,8]) + (arSS_B[5,1] * arMPC_U_Hor[2,1]) + (arSS_B[5,2] * arMPC_U_Hor[2,2]) + (arSS_B[5,3] * arMPC_U_Hor[2,3]) + (arSS_B[5,4] * arMPC_U_Hor[2,4]);
arMPC_X_Hor[3,6] := (arSS_A[6,1] * arMPC_X_Hor[2,1]) + (arSS_A[6,2] * arMPC_X_Hor[2,2]) + (arSS_A[6,3] * arMPC_X_Hor[2,3]) + (arSS_A[6,4] * arMPC_X_Hor[2,4]) + (arSS_A[6,5] * arMPC_X_Hor[2,5]) + (arSS_A[6,6] * arMPC_X_Hor[2,6]) + (arSS_A[6,7] * arMPC_X_Hor[2,7]) + (arSS_A[6,8] * arMPC_X_Hor[2,8]) + (arSS_B[6,1] * arMPC_U_Hor[2,1]) + (arSS_B[6,2] * arMPC_U_Hor[2,2]) + (arSS_B[6,3] * arMPC_U_Hor[2,3]) + (arSS_B[6,4] * arMPC_U_Hor[2,4]);
arMPC_X_Hor[3,7] := (arSS_A[7,1] * arMPC_X_Hor[2,1]) + (arSS_A[7,2] * arMPC_X_Hor[2,2]) + (arSS_A[7,3] * arMPC_X_Hor[2,3]) + (arSS_A[7,4] * arMPC_X_Hor[2,4]) + (arSS_A[7,5] * arMPC_X_Hor[2,5]) + (arSS_A[7,6] * arMPC_X_Hor[2,6]) + (arSS_A[7,7] * arMPC_X_Hor[2,7]) + (arSS_A[7,8] * arMPC_X_Hor[2,8]) + (arSS_B[7,1] * arMPC_U_Hor[2,1]) + (arSS_B[7,2] * arMPC_U_Hor[2,2]) + (arSS_B[7,3] * arMPC_U_Hor[2,3]) + (arSS_B[7,4] * arMPC_U_Hor[2,4]);
arMPC_X_Hor[3,8] := (arSS_A[8,1] * arMPC_X_Hor[2,1]) + (arSS_A[8,2] * arMPC_X_Hor[2,2]) + (arSS_A[8,3] * arMPC_X_Hor[2,3]) + (arSS_A[8,4] * arMPC_X_Hor[2,4]) + (arSS_A[8,5] * arMPC_X_Hor[2,5]) + (arSS_A[8,6] * arMPC_X_Hor[2,6]) + (arSS_A[8,7] * arMPC_X_Hor[2,7]) + (arSS_A[8,8] * arMPC_X_Hor[2,8]) + (arSS_B[8,1] * arMPC_U_Hor[2,1]) + (arSS_B[8,2] * arMPC_U_Hor[2,2]) + (arSS_B[8,3] * arMPC_U_Hor[2,3]) + (arSS_B[8,4] * arMPC_U_Hor[2,4]);
(* Sweep 2 Forward Prediction Step k=3 -> k+1=4 *)
arMPC_X_Hor[4,1] := (arSS_A[1,1] * arMPC_X_Hor[3,1]) + (arSS_A[1,2] * arMPC_X_Hor[3,2]) + (arSS_A[1,3] * arMPC_X_Hor[3,3]) + (arSS_A[1,4] * arMPC_X_Hor[3,4]) + (arSS_A[1,5] * arMPC_X_Hor[3,5]) + (arSS_A[1,6] * arMPC_X_Hor[3,6]) + (arSS_A[1,7] * arMPC_X_Hor[3,7]) + (arSS_A[1,8] * arMPC_X_Hor[3,8]) + (arSS_B[1,1] * arMPC_U_Hor[3,1]) + (arSS_B[1,2] * arMPC_U_Hor[3,2]) + (arSS_B[1,3] * arMPC_U_Hor[3,3]) + (arSS_B[1,4] * arMPC_U_Hor[3,4]);
arMPC_X_Hor[4,2] := (arSS_A[2,1] * arMPC_X_Hor[3,1]) + (arSS_A[2,2] * arMPC_X_Hor[3,2]) + (arSS_A[2,3] * arMPC_X_Hor[3,3]) + (arSS_A[2,4] * arMPC_X_Hor[3,4]) + (arSS_A[2,5] * arMPC_X_Hor[3,5]) + (arSS_A[2,6] * arMPC_X_Hor[3,6]) + (arSS_A[2,7] * arMPC_X_Hor[3,7]) + (arSS_A[2,8] * arMPC_X_Hor[3,8]) + (arSS_B[2,1] * arMPC_U_Hor[3,1]) + (arSS_B[2,2] * arMPC_U_Hor[3,2]) + (arSS_B[2,3] * arMPC_U_Hor[3,3]) + (arSS_B[2,4] * arMPC_U_Hor[3,4]);
arMPC_X_Hor[4,3] := (arSS_A[3,1] * arMPC_X_Hor[3,1]) + (arSS_A[3,2] * arMPC_X_Hor[3,2]) + (arSS_A[3,3] * arMPC_X_Hor[3,3]) + (arSS_A[3,4] * arMPC_X_Hor[3,4]) + (arSS_A[3,5] * arMPC_X_Hor[3,5]) + (arSS_A[3,6] * arMPC_X_Hor[3,6]) + (arSS_A[3,7] * arMPC_X_Hor[3,7]) + (arSS_A[3,8] * arMPC_X_Hor[3,8]) + (arSS_B[3,1] * arMPC_U_Hor[3,1]) + (arSS_B[3,2] * arMPC_U_Hor[3,2]) + (arSS_B[3,3] * arMPC_U_Hor[3,3]) + (arSS_B[3,4] * arMPC_U_Hor[3,4]);
arMPC_X_Hor[4,4] := (arSS_A[4,1] * arMPC_X_Hor[3,1]) + (arSS_A[4,2] * arMPC_X_Hor[3,2]) + (arSS_A[4,3] * arMPC_X_Hor[3,3]) + (arSS_A[4,4] * arMPC_X_Hor[3,4]) + (arSS_A[4,5] * arMPC_X_Hor[3,5]) + (arSS_A[4,6] * arMPC_X_Hor[3,6]) + (arSS_A[4,7] * arMPC_X_Hor[3,7]) + (arSS_A[4,8] * arMPC_X_Hor[3,8]) + (arSS_B[4,1] * arMPC_U_Hor[3,1]) + (arSS_B[4,2] * arMPC_U_Hor[3,2]) + (arSS_B[4,3] * arMPC_U_Hor[3,3]) + (arSS_B[4,4] * arMPC_U_Hor[3,4]);
arMPC_X_Hor[4,5] := (arSS_A[5,1] * arMPC_X_Hor[3,1]) + (arSS_A[5,2] * arMPC_X_Hor[3,2]) + (arSS_A[5,3] * arMPC_X_Hor[3,3]) + (arSS_A[5,4] * arMPC_X_Hor[3,4]) + (arSS_A[5,5] * arMPC_X_Hor[3,5]) + (arSS_A[5,6] * arMPC_X_Hor[3,6]) + (arSS_A[5,7] * arMPC_X_Hor[3,7]) + (arSS_A[5,8] * arMPC_X_Hor[3,8]) + (arSS_B[5,1] * arMPC_U_Hor[3,1]) + (arSS_B[5,2] * arMPC_U_Hor[3,2]) + (arSS_B[5,3] * arMPC_U_Hor[3,3]) + (arSS_B[5,4] * arMPC_U_Hor[3,4]);
arMPC_X_Hor[4,6] := (arSS_A[6,1] * arMPC_X_Hor[3,1]) + (arSS_A[6,2] * arMPC_X_Hor[3,2]) + (arSS_A[6,3] * arMPC_X_Hor[3,3]) + (arSS_A[6,4] * arMPC_X_Hor[3,4]) + (arSS_A[6,5] * arMPC_X_Hor[3,5]) + (arSS_A[6,6] * arMPC_X_Hor[3,6]) + (arSS_A[6,7] * arMPC_X_Hor[3,7]) + (arSS_A[6,8] * arMPC_X_Hor[3,8]) + (arSS_B[6,1] * arMPC_U_Hor[3,1]) + (arSS_B[6,2] * arMPC_U_Hor[3,2]) + (arSS_B[6,3] * arMPC_U_Hor[3,3]) + (arSS_B[6,4] * arMPC_U_Hor[3,4]);
arMPC_X_Hor[4,7] := (arSS_A[7,1] * arMPC_X_Hor[3,1]) + (arSS_A[7,2] * arMPC_X_Hor[3,2]) + (arSS_A[7,3] * arMPC_X_Hor[3,3]) + (arSS_A[7,4] * arMPC_X_Hor[3,4]) + (arSS_A[7,5] * arMPC_X_Hor[3,5]) + (arSS_A[7,6] * arMPC_X_Hor[3,6]) + (arSS_A[7,7] * arMPC_X_Hor[3,7]) + (arSS_A[7,8] * arMPC_X_Hor[3,8]) + (arSS_B[7,1] * arMPC_U_Hor[3,1]) + (arSS_B[7,2] * arMPC_U_Hor[3,2]) + (arSS_B[7,3] * arMPC_U_Hor[3,3]) + (arSS_B[7,4] * arMPC_U_Hor[3,4]);
arMPC_X_Hor[4,8] := (arSS_A[8,1] * arMPC_X_Hor[3,1]) + (arSS_A[8,2] * arMPC_X_Hor[3,2]) + (arSS_A[8,3] * arMPC_X_Hor[3,3]) + (arSS_A[8,4] * arMPC_X_Hor[3,4]) + (arSS_A[8,5] * arMPC_X_Hor[3,5]) + (arSS_A[8,6] * arMPC_X_Hor[3,6]) + (arSS_A[8,7] * arMPC_X_Hor[3,7]) + (arSS_A[8,8] * arMPC_X_Hor[3,8]) + (arSS_B[8,1] * arMPC_U_Hor[3,1]) + (arSS_B[8,2] * arMPC_U_Hor[3,2]) + (arSS_B[8,3] * arMPC_U_Hor[3,3]) + (arSS_B[8,4] * arMPC_U_Hor[3,4]);
(* Sweep 2 Forward Prediction Step k=4 -> k+1=5 *)
arMPC_X_Hor[5,1] := (arSS_A[1,1] * arMPC_X_Hor[4,1]) + (arSS_A[1,2] * arMPC_X_Hor[4,2]) + (arSS_A[1,3] * arMPC_X_Hor[4,3]) + (arSS_A[1,4] * arMPC_X_Hor[4,4]) + (arSS_A[1,5] * arMPC_X_Hor[4,5]) + (arSS_A[1,6] * arMPC_X_Hor[4,6]) + (arSS_A[1,7] * arMPC_X_Hor[4,7]) + (arSS_A[1,8] * arMPC_X_Hor[4,8]) + (arSS_B[1,1] * arMPC_U_Hor[4,1]) + (arSS_B[1,2] * arMPC_U_Hor[4,2]) + (arSS_B[1,3] * arMPC_U_Hor[4,3]) + (arSS_B[1,4] * arMPC_U_Hor[4,4]);
arMPC_X_Hor[5,2] := (arSS_A[2,1] * arMPC_X_Hor[4,1]) + (arSS_A[2,2] * arMPC_X_Hor[4,2]) + (arSS_A[2,3] * arMPC_X_Hor[4,3]) + (arSS_A[2,4] * arMPC_X_Hor[4,4]) + (arSS_A[2,5] * arMPC_X_Hor[4,5]) + (arSS_A[2,6] * arMPC_X_Hor[4,6]) + (arSS_A[2,7] * arMPC_X_Hor[4,7]) + (arSS_A[2,8] * arMPC_X_Hor[4,8]) + (arSS_B[2,1] * arMPC_U_Hor[4,1]) + (arSS_B[2,2] * arMPC_U_Hor[4,2]) + (arSS_B[2,3] * arMPC_U_Hor[4,3]) + (arSS_B[2,4] * arMPC_U_Hor[4,4]);
arMPC_X_Hor[5,3] := (arSS_A[3,1] * arMPC_X_Hor[4,1]) + (arSS_A[3,2] * arMPC_X_Hor[4,2]) + (arSS_A[3,3] * arMPC_X_Hor[4,3]) + (arSS_A[3,4] * arMPC_X_Hor[4,4]) + (arSS_A[3,5] * arMPC_X_Hor[4,5]) + (arSS_A[3,6] * arMPC_X_Hor[4,6]) + (arSS_A[3,7] * arMPC_X_Hor[4,7]) + (arSS_A[3,8] * arMPC_X_Hor[4,8]) + (arSS_B[3,1] * arMPC_U_Hor[4,1]) + (arSS_B[3,2] * arMPC_U_Hor[4,2]) + (arSS_B[3,3] * arMPC_U_Hor[4,3]) + (arSS_B[3,4] * arMPC_U_Hor[4,4]);
arMPC_X_Hor[5,4] := (arSS_A[4,1] * arMPC_X_Hor[4,1]) + (arSS_A[4,2] * arMPC_X_Hor[4,2]) + (arSS_A[4,3] * arMPC_X_Hor[4,3]) + (arSS_A[4,4] * arMPC_X_Hor[4,4]) + (arSS_A[4,5] * arMPC_X_Hor[4,5]) + (arSS_A[4,6] * arMPC_X_Hor[4,6]) + (arSS_A[4,7] * arMPC_X_Hor[4,7]) + (arSS_A[4,8] * arMPC_X_Hor[4,8]) + (arSS_B[4,1] * arMPC_U_Hor[4,1]) + (arSS_B[4,2] * arMPC_U_Hor[4,2]) + (arSS_B[4,3] * arMPC_U_Hor[4,3]) + (arSS_B[4,4] * arMPC_U_Hor[4,4]);
arMPC_X_Hor[5,5] := (arSS_A[5,1] * arMPC_X_Hor[4,1]) + (arSS_A[5,2] * arMPC_X_Hor[4,2]) + (arSS_A[5,3] * arMPC_X_Hor[4,3]) + (arSS_A[5,4] * arMPC_X_Hor[4,4]) + (arSS_A[5,5] * arMPC_X_Hor[4,5]) + (arSS_A[5,6] * arMPC_X_Hor[4,6]) + (arSS_A[5,7] * arMPC_X_Hor[4,7]) + (arSS_A[5,8] * arMPC_X_Hor[4,8]) + (arSS_B[5,1] * arMPC_U_Hor[4,1]) + (arSS_B[5,2] * arMPC_U_Hor[4,2]) + (arSS_B[5,3] * arMPC_U_Hor[4,3]) + (arSS_B[5,4] * arMPC_U_Hor[4,4]);
arMPC_X_Hor[5,6] := (arSS_A[6,1] * arMPC_X_Hor[4,1]) + (arSS_A[6,2] * arMPC_X_Hor[4,2]) + (arSS_A[6,3] * arMPC_X_Hor[4,3]) + (arSS_A[6,4] * arMPC_X_Hor[4,4]) + (arSS_A[6,5] * arMPC_X_Hor[4,5]) + (arSS_A[6,6] * arMPC_X_Hor[4,6]) + (arSS_A[6,7] * arMPC_X_Hor[4,7]) + (arSS_A[6,8] * arMPC_X_Hor[4,8]) + (arSS_B[6,1] * arMPC_U_Hor[4,1]) + (arSS_B[6,2] * arMPC_U_Hor[4,2]) + (arSS_B[6,3] * arMPC_U_Hor[4,3]) + (arSS_B[6,4] * arMPC_U_Hor[4,4]);
arMPC_X_Hor[5,7] := (arSS_A[7,1] * arMPC_X_Hor[4,1]) + (arSS_A[7,2] * arMPC_X_Hor[4,2]) + (arSS_A[7,3] * arMPC_X_Hor[4,3]) + (arSS_A[7,4] * arMPC_X_Hor[4,4]) + (arSS_A[7,5] * arMPC_X_Hor[4,5]) + (arSS_A[7,6] * arMPC_X_Hor[4,6]) + (arSS_A[7,7] * arMPC_X_Hor[4,7]) + (arSS_A[7,8] * arMPC_X_Hor[4,8]) + (arSS_B[7,1] * arMPC_U_Hor[4,1]) + (arSS_B[7,2] * arMPC_U_Hor[4,2]) + (arSS_B[7,3] * arMPC_U_Hor[4,3]) + (arSS_B[7,4] * arMPC_U_Hor[4,4]);
arMPC_X_Hor[5,8] := (arSS_A[8,1] * arMPC_X_Hor[4,1]) + (arSS_A[8,2] * arMPC_X_Hor[4,2]) + (arSS_A[8,3] * arMPC_X_Hor[4,3]) + (arSS_A[8,4] * arMPC_X_Hor[4,4]) + (arSS_A[8,5] * arMPC_X_Hor[4,5]) + (arSS_A[8,6] * arMPC_X_Hor[4,6]) + (arSS_A[8,7] * arMPC_X_Hor[4,7]) + (arSS_A[8,8] * arMPC_X_Hor[4,8]) + (arSS_B[8,1] * arMPC_U_Hor[4,1]) + (arSS_B[8,2] * arMPC_U_Hor[4,2]) + (arSS_B[8,3] * arMPC_U_Hor[4,3]) + (arSS_B[8,4] * arMPC_U_Hor[4,4]);
(* Sweep 2 Forward Prediction Step k=5 -> k+1=6 *)
arMPC_X_Hor[6,1] := (arSS_A[1,1] * arMPC_X_Hor[5,1]) + (arSS_A[1,2] * arMPC_X_Hor[5,2]) + (arSS_A[1,3] * arMPC_X_Hor[5,3]) + (arSS_A[1,4] * arMPC_X_Hor[5,4]) + (arSS_A[1,5] * arMPC_X_Hor[5,5]) + (arSS_A[1,6] * arMPC_X_Hor[5,6]) + (arSS_A[1,7] * arMPC_X_Hor[5,7]) + (arSS_A[1,8] * arMPC_X_Hor[5,8]) + (arSS_B[1,1] * arMPC_U_Hor[5,1]) + (arSS_B[1,2] * arMPC_U_Hor[5,2]) + (arSS_B[1,3] * arMPC_U_Hor[5,3]) + (arSS_B[1,4] * arMPC_U_Hor[5,4]);
arMPC_X_Hor[6,2] := (arSS_A[2,1] * arMPC_X_Hor[5,1]) + (arSS_A[2,2] * arMPC_X_Hor[5,2]) + (arSS_A[2,3] * arMPC_X_Hor[5,3]) + (arSS_A[2,4] * arMPC_X_Hor[5,4]) + (arSS_A[2,5] * arMPC_X_Hor[5,5]) + (arSS_A[2,6] * arMPC_X_Hor[5,6]) + (arSS_A[2,7] * arMPC_X_Hor[5,7]) + (arSS_A[2,8] * arMPC_X_Hor[5,8]) + (arSS_B[2,1] * arMPC_U_Hor[5,1]) + (arSS_B[2,2] * arMPC_U_Hor[5,2]) + (arSS_B[2,3] * arMPC_U_Hor[5,3]) + (arSS_B[2,4] * arMPC_U_Hor[5,4]);
arMPC_X_Hor[6,3] := (arSS_A[3,1] * arMPC_X_Hor[5,1]) + (arSS_A[3,2] * arMPC_X_Hor[5,2]) + (arSS_A[3,3] * arMPC_X_Hor[5,3]) + (arSS_A[3,4] * arMPC_X_Hor[5,4]) + (arSS_A[3,5] * arMPC_X_Hor[5,5]) + (arSS_A[3,6] * arMPC_X_Hor[5,6]) + (arSS_A[3,7] * arMPC_X_Hor[5,7]) + (arSS_A[3,8] * arMPC_X_Hor[5,8]) + (arSS_B[3,1] * arMPC_U_Hor[5,1]) + (arSS_B[3,2] * arMPC_U_Hor[5,2]) + (arSS_B[3,3] * arMPC_U_Hor[5,3]) + (arSS_B[3,4] * arMPC_U_Hor[5,4]);
arMPC_X_Hor[6,4] := (arSS_A[4,1] * arMPC_X_Hor[5,1]) + (arSS_A[4,2] * arMPC_X_Hor[5,2]) + (arSS_A[4,3] * arMPC_X_Hor[5,3]) + (arSS_A[4,4] * arMPC_X_Hor[5,4]) + (arSS_A[4,5] * arMPC_X_Hor[5,5]) + (arSS_A[4,6] * arMPC_X_Hor[5,6]) + (arSS_A[4,7] * arMPC_X_Hor[5,7]) + (arSS_A[4,8] * arMPC_X_Hor[5,8]) + (arSS_B[4,1] * arMPC_U_Hor[5,1]) + (arSS_B[4,2] * arMPC_U_Hor[5,2]) + (arSS_B[4,3] * arMPC_U_Hor[5,3]) + (arSS_B[4,4] * arMPC_U_Hor[5,4]);
arMPC_X_Hor[6,5] := (arSS_A[5,1] * arMPC_X_Hor[5,1]) + (arSS_A[5,2] * arMPC_X_Hor[5,2]) + (arSS_A[5,3] * arMPC_X_Hor[5,3]) + (arSS_A[5,4] * arMPC_X_Hor[5,4]) + (arSS_A[5,5] * arMPC_X_Hor[5,5]) + (arSS_A[5,6] * arMPC_X_Hor[5,6]) + (arSS_A[5,7] * arMPC_X_Hor[5,7]) + (arSS_A[5,8] * arMPC_X_Hor[5,8]) + (arSS_B[5,1] * arMPC_U_Hor[5,1]) + (arSS_B[5,2] * arMPC_U_Hor[5,2]) + (arSS_B[5,3] * arMPC_U_Hor[5,3]) + (arSS_B[5,4] * arMPC_U_Hor[5,4]);
arMPC_X_Hor[6,6] := (arSS_A[6,1] * arMPC_X_Hor[5,1]) + (arSS_A[6,2] * arMPC_X_Hor[5,2]) + (arSS_A[6,3] * arMPC_X_Hor[5,3]) + (arSS_A[6,4] * arMPC_X_Hor[5,4]) + (arSS_A[6,5] * arMPC_X_Hor[5,5]) + (arSS_A[6,6] * arMPC_X_Hor[5,6]) + (arSS_A[6,7] * arMPC_X_Hor[5,7]) + (arSS_A[6,8] * arMPC_X_Hor[5,8]) + (arSS_B[6,1] * arMPC_U_Hor[5,1]) + (arSS_B[6,2] * arMPC_U_Hor[5,2]) + (arSS_B[6,3] * arMPC_U_Hor[5,3]) + (arSS_B[6,4] * arMPC_U_Hor[5,4]);
arMPC_X_Hor[6,7] := (arSS_A[7,1] * arMPC_X_Hor[5,1]) + (arSS_A[7,2] * arMPC_X_Hor[5,2]) + (arSS_A[7,3] * arMPC_X_Hor[5,3]) + (arSS_A[7,4] * arMPC_X_Hor[5,4]) + (arSS_A[7,5] * arMPC_X_Hor[5,5]) + (arSS_A[7,6] * arMPC_X_Hor[5,6]) + (arSS_A[7,7] * arMPC_X_Hor[5,7]) + (arSS_A[7,8] * arMPC_X_Hor[5,8]) + (arSS_B[7,1] * arMPC_U_Hor[5,1]) + (arSS_B[7,2] * arMPC_U_Hor[5,2]) + (arSS_B[7,3] * arMPC_U_Hor[5,3]) + (arSS_B[7,4] * arMPC_U_Hor[5,4]);
arMPC_X_Hor[6,8] := (arSS_A[8,1] * arMPC_X_Hor[5,1]) + (arSS_A[8,2] * arMPC_X_Hor[5,2]) + (arSS_A[8,3] * arMPC_X_Hor[5,3]) + (arSS_A[8,4] * arMPC_X_Hor[5,4]) + (arSS_A[8,5] * arMPC_X_Hor[5,5]) + (arSS_A[8,6] * arMPC_X_Hor[5,6]) + (arSS_A[8,7] * arMPC_X_Hor[5,7]) + (arSS_A[8,8] * arMPC_X_Hor[5,8]) + (arSS_B[8,1] * arMPC_U_Hor[5,1]) + (arSS_B[8,2] * arMPC_U_Hor[5,2]) + (arSS_B[8,3] * arMPC_U_Hor[5,3]) + (arSS_B[8,4] * arMPC_U_Hor[5,4]);
(* Sweep 2 Forward Prediction Step k=6 -> k+1=7 *)
arMPC_X_Hor[7,1] := (arSS_A[1,1] * arMPC_X_Hor[6,1]) + (arSS_A[1,2] * arMPC_X_Hor[6,2]) + (arSS_A[1,3] * arMPC_X_Hor[6,3]) + (arSS_A[1,4] * arMPC_X_Hor[6,4]) + (arSS_A[1,5] * arMPC_X_Hor[6,5]) + (arSS_A[1,6] * arMPC_X_Hor[6,6]) + (arSS_A[1,7] * arMPC_X_Hor[6,7]) + (arSS_A[1,8] * arMPC_X_Hor[6,8]) + (arSS_B[1,1] * arMPC_U_Hor[6,1]) + (arSS_B[1,2] * arMPC_U_Hor[6,2]) + (arSS_B[1,3] * arMPC_U_Hor[6,3]) + (arSS_B[1,4] * arMPC_U_Hor[6,4]);
arMPC_X_Hor[7,2] := (arSS_A[2,1] * arMPC_X_Hor[6,1]) + (arSS_A[2,2] * arMPC_X_Hor[6,2]) + (arSS_A[2,3] * arMPC_X_Hor[6,3]) + (arSS_A[2,4] * arMPC_X_Hor[6,4]) + (arSS_A[2,5] * arMPC_X_Hor[6,5]) + (arSS_A[2,6] * arMPC_X_Hor[6,6]) + (arSS_A[2,7] * arMPC_X_Hor[6,7]) + (arSS_A[2,8] * arMPC_X_Hor[6,8]) + (arSS_B[2,1] * arMPC_U_Hor[6,1]) + (arSS_B[2,2] * arMPC_U_Hor[6,2]) + (arSS_B[2,3] * arMPC_U_Hor[6,3]) + (arSS_B[2,4] * arMPC_U_Hor[6,4]);
arMPC_X_Hor[7,3] := (arSS_A[3,1] * arMPC_X_Hor[6,1]) + (arSS_A[3,2] * arMPC_X_Hor[6,2]) + (arSS_A[3,3] * arMPC_X_Hor[6,3]) + (arSS_A[3,4] * arMPC_X_Hor[6,4]) + (arSS_A[3,5] * arMPC_X_Hor[6,5]) + (arSS_A[3,6] * arMPC_X_Hor[6,6]) + (arSS_A[3,7] * arMPC_X_Hor[6,7]) + (arSS_A[3,8] * arMPC_X_Hor[6,8]) + (arSS_B[3,1] * arMPC_U_Hor[6,1]) + (arSS_B[3,2] * arMPC_U_Hor[6,2]) + (arSS_B[3,3] * arMPC_U_Hor[6,3]) + (arSS_B[3,4] * arMPC_U_Hor[6,4]);
arMPC_X_Hor[7,4] := (arSS_A[4,1] * arMPC_X_Hor[6,1]) + (arSS_A[4,2] * arMPC_X_Hor[6,2]) + (arSS_A[4,3] * arMPC_X_Hor[6,3]) + (arSS_A[4,4] * arMPC_X_Hor[6,4]) + (arSS_A[4,5] * arMPC_X_Hor[6,5]) + (arSS_A[4,6] * arMPC_X_Hor[6,6]) + (arSS_A[4,7] * arMPC_X_Hor[6,7]) + (arSS_A[4,8] * arMPC_X_Hor[6,8]) + (arSS_B[4,1] * arMPC_U_Hor[6,1]) + (arSS_B[4,2] * arMPC_U_Hor[6,2]) + (arSS_B[4,3] * arMPC_U_Hor[6,3]) + (arSS_B[4,4] * arMPC_U_Hor[6,4]);
arMPC_X_Hor[7,5] := (arSS_A[5,1] * arMPC_X_Hor[6,1]) + (arSS_A[5,2] * arMPC_X_Hor[6,2]) + (arSS_A[5,3] * arMPC_X_Hor[6,3]) + (arSS_A[5,4] * arMPC_X_Hor[6,4]) + (arSS_A[5,5] * arMPC_X_Hor[6,5]) + (arSS_A[5,6] * arMPC_X_Hor[6,6]) + (arSS_A[5,7] * arMPC_X_Hor[6,7]) + (arSS_A[5,8] * arMPC_X_Hor[6,8]) + (arSS_B[5,1] * arMPC_U_Hor[6,1]) + (arSS_B[5,2] * arMPC_U_Hor[6,2]) + (arSS_B[5,3] * arMPC_U_Hor[6,3]) + (arSS_B[5,4] * arMPC_U_Hor[6,4]);
arMPC_X_Hor[7,6] := (arSS_A[6,1] * arMPC_X_Hor[6,1]) + (arSS_A[6,2] * arMPC_X_Hor[6,2]) + (arSS_A[6,3] * arMPC_X_Hor[6,3]) + (arSS_A[6,4] * arMPC_X_Hor[6,4]) + (arSS_A[6,5] * arMPC_X_Hor[6,5]) + (arSS_A[6,6] * arMPC_X_Hor[6,6]) + (arSS_A[6,7] * arMPC_X_Hor[6,7]) + (arSS_A[6,8] * arMPC_X_Hor[6,8]) + (arSS_B[6,1] * arMPC_U_Hor[6,1]) + (arSS_B[6,2] * arMPC_U_Hor[6,2]) + (arSS_B[6,3] * arMPC_U_Hor[6,3]) + (arSS_B[6,4] * arMPC_U_Hor[6,4]);
arMPC_X_Hor[7,7] := (arSS_A[7,1] * arMPC_X_Hor[6,1]) + (arSS_A[7,2] * arMPC_X_Hor[6,2]) + (arSS_A[7,3] * arMPC_X_Hor[6,3]) + (arSS_A[7,4] * arMPC_X_Hor[6,4]) + (arSS_A[7,5] * arMPC_X_Hor[6,5]) + (arSS_A[7,6] * arMPC_X_Hor[6,6]) + (arSS_A[7,7] * arMPC_X_Hor[6,7]) + (arSS_A[7,8] * arMPC_X_Hor[6,8]) + (arSS_B[7,1] * arMPC_U_Hor[6,1]) + (arSS_B[7,2] * arMPC_U_Hor[6,2]) + (arSS_B[7,3] * arMPC_U_Hor[6,3]) + (arSS_B[7,4] * arMPC_U_Hor[6,4]);
arMPC_X_Hor[7,8] := (arSS_A[8,1] * arMPC_X_Hor[6,1]) + (arSS_A[8,2] * arMPC_X_Hor[6,2]) + (arSS_A[8,3] * arMPC_X_Hor[6,3]) + (arSS_A[8,4] * arMPC_X_Hor[6,4]) + (arSS_A[8,5] * arMPC_X_Hor[6,5]) + (arSS_A[8,6] * arMPC_X_Hor[6,6]) + (arSS_A[8,7] * arMPC_X_Hor[6,7]) + (arSS_A[8,8] * arMPC_X_Hor[6,8]) + (arSS_B[8,1] * arMPC_U_Hor[6,1]) + (arSS_B[8,2] * arMPC_U_Hor[6,2]) + (arSS_B[8,3] * arMPC_U_Hor[6,3]) + (arSS_B[8,4] * arMPC_U_Hor[6,4]);
(* Sweep 2 Forward Prediction Step k=7 -> k+1=8 *)
arMPC_X_Hor[8,1] := (arSS_A[1,1] * arMPC_X_Hor[7,1]) + (arSS_A[1,2] * arMPC_X_Hor[7,2]) + (arSS_A[1,3] * arMPC_X_Hor[7,3]) + (arSS_A[1,4] * arMPC_X_Hor[7,4]) + (arSS_A[1,5] * arMPC_X_Hor[7,5]) + (arSS_A[1,6] * arMPC_X_Hor[7,6]) + (arSS_A[1,7] * arMPC_X_Hor[7,7]) + (arSS_A[1,8] * arMPC_X_Hor[7,8]) + (arSS_B[1,1] * arMPC_U_Hor[7,1]) + (arSS_B[1,2] * arMPC_U_Hor[7,2]) + (arSS_B[1,3] * arMPC_U_Hor[7,3]) + (arSS_B[1,4] * arMPC_U_Hor[7,4]);
arMPC_X_Hor[8,2] := (arSS_A[2,1] * arMPC_X_Hor[7,1]) + (arSS_A[2,2] * arMPC_X_Hor[7,2]) + (arSS_A[2,3] * arMPC_X_Hor[7,3]) + (arSS_A[2,4] * arMPC_X_Hor[7,4]) + (arSS_A[2,5] * arMPC_X_Hor[7,5]) + (arSS_A[2,6] * arMPC_X_Hor[7,6]) + (arSS_A[2,7] * arMPC_X_Hor[7,7]) + (arSS_A[2,8] * arMPC_X_Hor[7,8]) + (arSS_B[2,1] * arMPC_U_Hor[7,1]) + (arSS_B[2,2] * arMPC_U_Hor[7,2]) + (arSS_B[2,3] * arMPC_U_Hor[7,3]) + (arSS_B[2,4] * arMPC_U_Hor[7,4]);
arMPC_X_Hor[8,3] := (arSS_A[3,1] * arMPC_X_Hor[7,1]) + (arSS_A[3,2] * arMPC_X_Hor[7,2]) + (arSS_A[3,3] * arMPC_X_Hor[7,3]) + (arSS_A[3,4] * arMPC_X_Hor[7,4]) + (arSS_A[3,5] * arMPC_X_Hor[7,5]) + (arSS_A[3,6] * arMPC_X_Hor[7,6]) + (arSS_A[3,7] * arMPC_X_Hor[7,7]) + (arSS_A[3,8] * arMPC_X_Hor[7,8]) + (arSS_B[3,1] * arMPC_U_Hor[7,1]) + (arSS_B[3,2] * arMPC_U_Hor[7,2]) + (arSS_B[3,3] * arMPC_U_Hor[7,3]) + (arSS_B[3,4] * arMPC_U_Hor[7,4]);
arMPC_X_Hor[8,4] := (arSS_A[4,1] * arMPC_X_Hor[7,1]) + (arSS_A[4,2] * arMPC_X_Hor[7,2]) + (arSS_A[4,3] * arMPC_X_Hor[7,3]) + (arSS_A[4,4] * arMPC_X_Hor[7,4]) + (arSS_A[4,5] * arMPC_X_Hor[7,5]) + (arSS_A[4,6] * arMPC_X_Hor[7,6]) + (arSS_A[4,7] * arMPC_X_Hor[7,7]) + (arSS_A[4,8] * arMPC_X_Hor[7,8]) + (arSS_B[4,1] * arMPC_U_Hor[7,1]) + (arSS_B[4,2] * arMPC_U_Hor[7,2]) + (arSS_B[4,3] * arMPC_U_Hor[7,3]) + (arSS_B[4,4] * arMPC_U_Hor[7,4]);
arMPC_X_Hor[8,5] := (arSS_A[5,1] * arMPC_X_Hor[7,1]) + (arSS_A[5,2] * arMPC_X_Hor[7,2]) + (arSS_A[5,3] * arMPC_X_Hor[7,3]) + (arSS_A[5,4] * arMPC_X_Hor[7,4]) + (arSS_A[5,5] * arMPC_X_Hor[7,5]) + (arSS_A[5,6] * arMPC_X_Hor[7,6]) + (arSS_A[5,7] * arMPC_X_Hor[7,7]) + (arSS_A[5,8] * arMPC_X_Hor[7,8]) + (arSS_B[5,1] * arMPC_U_Hor[7,1]) + (arSS_B[5,2] * arMPC_U_Hor[7,2]) + (arSS_B[5,3] * arMPC_U_Hor[7,3]) + (arSS_B[5,4] * arMPC_U_Hor[7,4]);
arMPC_X_Hor[8,6] := (arSS_A[6,1] * arMPC_X_Hor[7,1]) + (arSS_A[6,2] * arMPC_X_Hor[7,2]) + (arSS_A[6,3] * arMPC_X_Hor[7,3]) + (arSS_A[6,4] * arMPC_X_Hor[7,4]) + (arSS_A[6,5] * arMPC_X_Hor[7,5]) + (arSS_A[6,6] * arMPC_X_Hor[7,6]) + (arSS_A[6,7] * arMPC_X_Hor[7,7]) + (arSS_A[6,8] * arMPC_X_Hor[7,8]) + (arSS_B[6,1] * arMPC_U_Hor[7,1]) + (arSS_B[6,2] * arMPC_U_Hor[7,2]) + (arSS_B[6,3] * arMPC_U_Hor[7,3]) + (arSS_B[6,4] * arMPC_U_Hor[7,4]);
arMPC_X_Hor[8,7] := (arSS_A[7,1] * arMPC_X_Hor[7,1]) + (arSS_A[7,2] * arMPC_X_Hor[7,2]) + (arSS_A[7,3] * arMPC_X_Hor[7,3]) + (arSS_A[7,4] * arMPC_X_Hor[7,4]) + (arSS_A[7,5] * arMPC_X_Hor[7,5]) + (arSS_A[7,6] * arMPC_X_Hor[7,6]) + (arSS_A[7,7] * arMPC_X_Hor[7,7]) + (arSS_A[7,8] * arMPC_X_Hor[7,8]) + (arSS_B[7,1] * arMPC_U_Hor[7,1]) + (arSS_B[7,2] * arMPC_U_Hor[7,2]) + (arSS_B[7,3] * arMPC_U_Hor[7,3]) + (arSS_B[7,4] * arMPC_U_Hor[7,4]);
arMPC_X_Hor[8,8] := (arSS_A[8,1] * arMPC_X_Hor[7,1]) + (arSS_A[8,2] * arMPC_X_Hor[7,2]) + (arSS_A[8,3] * arMPC_X_Hor[7,3]) + (arSS_A[8,4] * arMPC_X_Hor[7,4]) + (arSS_A[8,5] * arMPC_X_Hor[7,5]) + (arSS_A[8,6] * arMPC_X_Hor[7,6]) + (arSS_A[8,7] * arMPC_X_Hor[7,7]) + (arSS_A[8,8] * arMPC_X_Hor[7,8]) + (arSS_B[8,1] * arMPC_U_Hor[7,1]) + (arSS_B[8,2] * arMPC_U_Hor[7,2]) + (arSS_B[8,3] * arMPC_U_Hor[7,3]) + (arSS_B[8,4] * arMPC_U_Hor[7,4]);

(* Sweep 2 Terminal Co-State Lambda[8] = 2 * P * (X[8] - X_ref) *)
arMPC_Lambda[8,1] := 2.0 * arMPC_P[1] * (arMPC_X_Hor[8,1] - arMPC_X_Ref[1]);
arMPC_Lambda[8,2] := 2.0 * arMPC_P[2] * (arMPC_X_Hor[8,2] - arMPC_X_Ref[2]);
arMPC_Lambda[8,3] := 2.0 * arMPC_P[3] * (arMPC_X_Hor[8,3] - arMPC_X_Ref[3]);
arMPC_Lambda[8,4] := 2.0 * arMPC_P[4] * (arMPC_X_Hor[8,4] - arMPC_X_Ref[4]);
arMPC_Lambda[8,5] := 2.0 * arMPC_P[5] * (arMPC_X_Hor[8,5] - arMPC_X_Ref[5]);
arMPC_Lambda[8,6] := 2.0 * arMPC_P[6] * (arMPC_X_Hor[8,6] - arMPC_X_Ref[6]);
arMPC_Lambda[8,7] := 2.0 * arMPC_P[7] * (arMPC_X_Hor[8,7] - arMPC_X_Ref[7]);
arMPC_Lambda[8,8] := 2.0 * arMPC_P[8] * (arMPC_X_Hor[8,8] - arMPC_X_Ref[8]);

(* Sweep 2 Backward Adjoint & PGD Step k=7 *)
arMPC_Lambda[7,1] := 2.0 * arMPC_Q[1] * (arMPC_X_Hor[7,1] - arMPC_X_Ref[1]) + (arSS_A[1,1] * arMPC_Lambda[8,1]) + (arSS_A[2,1] * arMPC_Lambda[8,2]) + (arSS_A[3,1] * arMPC_Lambda[8,3]) + (arSS_A[4,1] * arMPC_Lambda[8,4]) + (arSS_A[5,1] * arMPC_Lambda[8,5]) + (arSS_A[6,1] * arMPC_Lambda[8,6]) + (arSS_A[7,1] * arMPC_Lambda[8,7]) + (arSS_A[8,1] * arMPC_Lambda[8,8]);
arMPC_Lambda[7,2] := 2.0 * arMPC_Q[2] * (arMPC_X_Hor[7,2] - arMPC_X_Ref[2]) + (arSS_A[1,2] * arMPC_Lambda[8,1]) + (arSS_A[2,2] * arMPC_Lambda[8,2]) + (arSS_A[3,2] * arMPC_Lambda[8,3]) + (arSS_A[4,2] * arMPC_Lambda[8,4]) + (arSS_A[5,2] * arMPC_Lambda[8,5]) + (arSS_A[6,2] * arMPC_Lambda[8,6]) + (arSS_A[7,2] * arMPC_Lambda[8,7]) + (arSS_A[8,2] * arMPC_Lambda[8,8]);
arMPC_Lambda[7,3] := 2.0 * arMPC_Q[3] * (arMPC_X_Hor[7,3] - arMPC_X_Ref[3]) + (arSS_A[1,3] * arMPC_Lambda[8,1]) + (arSS_A[2,3] * arMPC_Lambda[8,2]) + (arSS_A[3,3] * arMPC_Lambda[8,3]) + (arSS_A[4,3] * arMPC_Lambda[8,4]) + (arSS_A[5,3] * arMPC_Lambda[8,5]) + (arSS_A[6,3] * arMPC_Lambda[8,6]) + (arSS_A[7,3] * arMPC_Lambda[8,7]) + (arSS_A[8,3] * arMPC_Lambda[8,8]);
arMPC_Lambda[7,4] := 2.0 * arMPC_Q[4] * (arMPC_X_Hor[7,4] - arMPC_X_Ref[4]) + (arSS_A[1,4] * arMPC_Lambda[8,1]) + (arSS_A[2,4] * arMPC_Lambda[8,2]) + (arSS_A[3,4] * arMPC_Lambda[8,3]) + (arSS_A[4,4] * arMPC_Lambda[8,4]) + (arSS_A[5,4] * arMPC_Lambda[8,5]) + (arSS_A[6,4] * arMPC_Lambda[8,6]) + (arSS_A[7,4] * arMPC_Lambda[8,7]) + (arSS_A[8,4] * arMPC_Lambda[8,8]);
arMPC_Lambda[7,5] := 2.0 * arMPC_Q[5] * (arMPC_X_Hor[7,5] - arMPC_X_Ref[5]) + (arSS_A[1,5] * arMPC_Lambda[8,1]) + (arSS_A[2,5] * arMPC_Lambda[8,2]) + (arSS_A[3,5] * arMPC_Lambda[8,3]) + (arSS_A[4,5] * arMPC_Lambda[8,4]) + (arSS_A[5,5] * arMPC_Lambda[8,5]) + (arSS_A[6,5] * arMPC_Lambda[8,6]) + (arSS_A[7,5] * arMPC_Lambda[8,7]) + (arSS_A[8,5] * arMPC_Lambda[8,8]);
arMPC_Lambda[7,6] := 2.0 * arMPC_Q[6] * (arMPC_X_Hor[7,6] - arMPC_X_Ref[6]) + (arSS_A[1,6] * arMPC_Lambda[8,1]) + (arSS_A[2,6] * arMPC_Lambda[8,2]) + (arSS_A[3,6] * arMPC_Lambda[8,3]) + (arSS_A[4,6] * arMPC_Lambda[8,4]) + (arSS_A[5,6] * arMPC_Lambda[8,5]) + (arSS_A[6,6] * arMPC_Lambda[8,6]) + (arSS_A[7,6] * arMPC_Lambda[8,7]) + (arSS_A[8,6] * arMPC_Lambda[8,8]);
arMPC_Lambda[7,7] := 2.0 * arMPC_Q[7] * (arMPC_X_Hor[7,7] - arMPC_X_Ref[7]) + (arSS_A[1,7] * arMPC_Lambda[8,1]) + (arSS_A[2,7] * arMPC_Lambda[8,2]) + (arSS_A[3,7] * arMPC_Lambda[8,3]) + (arSS_A[4,7] * arMPC_Lambda[8,4]) + (arSS_A[5,7] * arMPC_Lambda[8,5]) + (arSS_A[6,7] * arMPC_Lambda[8,6]) + (arSS_A[7,7] * arMPC_Lambda[8,7]) + (arSS_A[8,7] * arMPC_Lambda[8,8]);
arMPC_Lambda[7,8] := 2.0 * arMPC_Q[8] * (arMPC_X_Hor[7,8] - arMPC_X_Ref[8]) + (arSS_A[1,8] * arMPC_Lambda[8,1]) + (arSS_A[2,8] * arMPC_Lambda[8,2]) + (arSS_A[3,8] * arMPC_Lambda[8,3]) + (arSS_A[4,8] * arMPC_Lambda[8,4]) + (arSS_A[5,8] * arMPC_Lambda[8,5]) + (arSS_A[6,8] * arMPC_Lambda[8,6]) + (arSS_A[7,8] * arMPC_Lambda[8,7]) + (arSS_A[8,8] * arMPC_Lambda[8,8]);
arMPC_GradU[7,1] := 2.0 * arMPC_R[1] * (arMPC_U_Hor[7,1] - arMPC_U_Ref[1]) + (arSS_B[1,1] * arMPC_Lambda[8,1]) + (arSS_B[2,1] * arMPC_Lambda[8,2]) + (arSS_B[3,1] * arMPC_Lambda[8,3]) + (arSS_B[4,1] * arMPC_Lambda[8,4]) + (arSS_B[5,1] * arMPC_Lambda[8,5]) + (arSS_B[6,1] * arMPC_Lambda[8,6]) + (arSS_B[7,1] * arMPC_Lambda[8,7]) + (arSS_B[8,1] * arMPC_Lambda[8,8]);
arMPC_U_Hor[7,1] := arMPC_U_Hor[7,1] - (rMPC_StepAlpha * arMPC_GradU[7,1]);
arMPC_U_Hor[7,1] := MAX(-100.0, MIN(100.0, arMPC_U_Hor[7,1])); (* Clamp valve 1 [%] *)
arMPC_GradU[7,2] := 2.0 * arMPC_R[2] * (arMPC_U_Hor[7,2] - arMPC_U_Ref[2]) + (arSS_B[1,2] * arMPC_Lambda[8,1]) + (arSS_B[2,2] * arMPC_Lambda[8,2]) + (arSS_B[3,2] * arMPC_Lambda[8,3]) + (arSS_B[4,2] * arMPC_Lambda[8,4]) + (arSS_B[5,2] * arMPC_Lambda[8,5]) + (arSS_B[6,2] * arMPC_Lambda[8,6]) + (arSS_B[7,2] * arMPC_Lambda[8,7]) + (arSS_B[8,2] * arMPC_Lambda[8,8]);
arMPC_U_Hor[7,2] := arMPC_U_Hor[7,2] - (rMPC_StepAlpha * arMPC_GradU[7,2]);
arMPC_U_Hor[7,2] := MAX(-100.0, MIN(100.0, arMPC_U_Hor[7,2])); (* Clamp valve 2 [%] *)
arMPC_GradU[7,3] := 2.0 * arMPC_R[3] * (arMPC_U_Hor[7,3] - arMPC_U_Ref[3]) + (arSS_B[1,3] * arMPC_Lambda[8,1]) + (arSS_B[2,3] * arMPC_Lambda[8,2]) + (arSS_B[3,3] * arMPC_Lambda[8,3]) + (arSS_B[4,3] * arMPC_Lambda[8,4]) + (arSS_B[5,3] * arMPC_Lambda[8,5]) + (arSS_B[6,3] * arMPC_Lambda[8,6]) + (arSS_B[7,3] * arMPC_Lambda[8,7]) + (arSS_B[8,3] * arMPC_Lambda[8,8]);
arMPC_U_Hor[7,3] := arMPC_U_Hor[7,3] - (rMPC_StepAlpha * arMPC_GradU[7,3]);
arMPC_U_Hor[7,3] := MAX(-100.0, MIN(100.0, arMPC_U_Hor[7,3])); (* Clamp valve 3 [%] *)
arMPC_GradU[7,4] := 2.0 * arMPC_R[4] * (arMPC_U_Hor[7,4] - arMPC_U_Ref[4]) + (arSS_B[1,4] * arMPC_Lambda[8,1]) + (arSS_B[2,4] * arMPC_Lambda[8,2]) + (arSS_B[3,4] * arMPC_Lambda[8,3]) + (arSS_B[4,4] * arMPC_Lambda[8,4]) + (arSS_B[5,4] * arMPC_Lambda[8,5]) + (arSS_B[6,4] * arMPC_Lambda[8,6]) + (arSS_B[7,4] * arMPC_Lambda[8,7]) + (arSS_B[8,4] * arMPC_Lambda[8,8]);
arMPC_U_Hor[7,4] := arMPC_U_Hor[7,4] - (rMPC_StepAlpha * arMPC_GradU[7,4]);
arMPC_U_Hor[7,4] := MAX(-1.0, MIN(1.0, arMPC_U_Hor[7,4])); (* Clamp OLTC norm [-] *)

(* Sweep 2 Backward Adjoint & PGD Step k=6 *)
arMPC_Lambda[6,1] := 2.0 * arMPC_Q[1] * (arMPC_X_Hor[6,1] - arMPC_X_Ref[1]) + (arSS_A[1,1] * arMPC_Lambda[7,1]) + (arSS_A[2,1] * arMPC_Lambda[7,2]) + (arSS_A[3,1] * arMPC_Lambda[7,3]) + (arSS_A[4,1] * arMPC_Lambda[7,4]) + (arSS_A[5,1] * arMPC_Lambda[7,5]) + (arSS_A[6,1] * arMPC_Lambda[7,6]) + (arSS_A[7,1] * arMPC_Lambda[7,7]) + (arSS_A[8,1] * arMPC_Lambda[7,8]);
arMPC_Lambda[6,2] := 2.0 * arMPC_Q[2] * (arMPC_X_Hor[6,2] - arMPC_X_Ref[2]) + (arSS_A[1,2] * arMPC_Lambda[7,1]) + (arSS_A[2,2] * arMPC_Lambda[7,2]) + (arSS_A[3,2] * arMPC_Lambda[7,3]) + (arSS_A[4,2] * arMPC_Lambda[7,4]) + (arSS_A[5,2] * arMPC_Lambda[7,5]) + (arSS_A[6,2] * arMPC_Lambda[7,6]) + (arSS_A[7,2] * arMPC_Lambda[7,7]) + (arSS_A[8,2] * arMPC_Lambda[7,8]);
arMPC_Lambda[6,3] := 2.0 * arMPC_Q[3] * (arMPC_X_Hor[6,3] - arMPC_X_Ref[3]) + (arSS_A[1,3] * arMPC_Lambda[7,1]) + (arSS_A[2,3] * arMPC_Lambda[7,2]) + (arSS_A[3,3] * arMPC_Lambda[7,3]) + (arSS_A[4,3] * arMPC_Lambda[7,4]) + (arSS_A[5,3] * arMPC_Lambda[7,5]) + (arSS_A[6,3] * arMPC_Lambda[7,6]) + (arSS_A[7,3] * arMPC_Lambda[7,7]) + (arSS_A[8,3] * arMPC_Lambda[7,8]);
arMPC_Lambda[6,4] := 2.0 * arMPC_Q[4] * (arMPC_X_Hor[6,4] - arMPC_X_Ref[4]) + (arSS_A[1,4] * arMPC_Lambda[7,1]) + (arSS_A[2,4] * arMPC_Lambda[7,2]) + (arSS_A[3,4] * arMPC_Lambda[7,3]) + (arSS_A[4,4] * arMPC_Lambda[7,4]) + (arSS_A[5,4] * arMPC_Lambda[7,5]) + (arSS_A[6,4] * arMPC_Lambda[7,6]) + (arSS_A[7,4] * arMPC_Lambda[7,7]) + (arSS_A[8,4] * arMPC_Lambda[7,8]);
arMPC_Lambda[6,5] := 2.0 * arMPC_Q[5] * (arMPC_X_Hor[6,5] - arMPC_X_Ref[5]) + (arSS_A[1,5] * arMPC_Lambda[7,1]) + (arSS_A[2,5] * arMPC_Lambda[7,2]) + (arSS_A[3,5] * arMPC_Lambda[7,3]) + (arSS_A[4,5] * arMPC_Lambda[7,4]) + (arSS_A[5,5] * arMPC_Lambda[7,5]) + (arSS_A[6,5] * arMPC_Lambda[7,6]) + (arSS_A[7,5] * arMPC_Lambda[7,7]) + (arSS_A[8,5] * arMPC_Lambda[7,8]);
arMPC_Lambda[6,6] := 2.0 * arMPC_Q[6] * (arMPC_X_Hor[6,6] - arMPC_X_Ref[6]) + (arSS_A[1,6] * arMPC_Lambda[7,1]) + (arSS_A[2,6] * arMPC_Lambda[7,2]) + (arSS_A[3,6] * arMPC_Lambda[7,3]) + (arSS_A[4,6] * arMPC_Lambda[7,4]) + (arSS_A[5,6] * arMPC_Lambda[7,5]) + (arSS_A[6,6] * arMPC_Lambda[7,6]) + (arSS_A[7,6] * arMPC_Lambda[7,7]) + (arSS_A[8,6] * arMPC_Lambda[7,8]);
arMPC_Lambda[6,7] := 2.0 * arMPC_Q[7] * (arMPC_X_Hor[6,7] - arMPC_X_Ref[7]) + (arSS_A[1,7] * arMPC_Lambda[7,1]) + (arSS_A[2,7] * arMPC_Lambda[7,2]) + (arSS_A[3,7] * arMPC_Lambda[7,3]) + (arSS_A[4,7] * arMPC_Lambda[7,4]) + (arSS_A[5,7] * arMPC_Lambda[7,5]) + (arSS_A[6,7] * arMPC_Lambda[7,6]) + (arSS_A[7,7] * arMPC_Lambda[7,7]) + (arSS_A[8,7] * arMPC_Lambda[7,8]);
arMPC_Lambda[6,8] := 2.0 * arMPC_Q[8] * (arMPC_X_Hor[6,8] - arMPC_X_Ref[8]) + (arSS_A[1,8] * arMPC_Lambda[7,1]) + (arSS_A[2,8] * arMPC_Lambda[7,2]) + (arSS_A[3,8] * arMPC_Lambda[7,3]) + (arSS_A[4,8] * arMPC_Lambda[7,4]) + (arSS_A[5,8] * arMPC_Lambda[7,5]) + (arSS_A[6,8] * arMPC_Lambda[7,6]) + (arSS_A[7,8] * arMPC_Lambda[7,7]) + (arSS_A[8,8] * arMPC_Lambda[7,8]);
arMPC_GradU[6,1] := 2.0 * arMPC_R[1] * (arMPC_U_Hor[6,1] - arMPC_U_Ref[1]) + (arSS_B[1,1] * arMPC_Lambda[7,1]) + (arSS_B[2,1] * arMPC_Lambda[7,2]) + (arSS_B[3,1] * arMPC_Lambda[7,3]) + (arSS_B[4,1] * arMPC_Lambda[7,4]) + (arSS_B[5,1] * arMPC_Lambda[7,5]) + (arSS_B[6,1] * arMPC_Lambda[7,6]) + (arSS_B[7,1] * arMPC_Lambda[7,7]) + (arSS_B[8,1] * arMPC_Lambda[7,8]);
arMPC_U_Hor[6,1] := arMPC_U_Hor[6,1] - (rMPC_StepAlpha * arMPC_GradU[6,1]);
arMPC_U_Hor[6,1] := MAX(-100.0, MIN(100.0, arMPC_U_Hor[6,1])); (* Clamp valve 1 [%] *)
arMPC_GradU[6,2] := 2.0 * arMPC_R[2] * (arMPC_U_Hor[6,2] - arMPC_U_Ref[2]) + (arSS_B[1,2] * arMPC_Lambda[7,1]) + (arSS_B[2,2] * arMPC_Lambda[7,2]) + (arSS_B[3,2] * arMPC_Lambda[7,3]) + (arSS_B[4,2] * arMPC_Lambda[7,4]) + (arSS_B[5,2] * arMPC_Lambda[7,5]) + (arSS_B[6,2] * arMPC_Lambda[7,6]) + (arSS_B[7,2] * arMPC_Lambda[7,7]) + (arSS_B[8,2] * arMPC_Lambda[7,8]);
arMPC_U_Hor[6,2] := arMPC_U_Hor[6,2] - (rMPC_StepAlpha * arMPC_GradU[6,2]);
arMPC_U_Hor[6,2] := MAX(-100.0, MIN(100.0, arMPC_U_Hor[6,2])); (* Clamp valve 2 [%] *)
arMPC_GradU[6,3] := 2.0 * arMPC_R[3] * (arMPC_U_Hor[6,3] - arMPC_U_Ref[3]) + (arSS_B[1,3] * arMPC_Lambda[7,1]) + (arSS_B[2,3] * arMPC_Lambda[7,2]) + (arSS_B[3,3] * arMPC_Lambda[7,3]) + (arSS_B[4,3] * arMPC_Lambda[7,4]) + (arSS_B[5,3] * arMPC_Lambda[7,5]) + (arSS_B[6,3] * arMPC_Lambda[7,6]) + (arSS_B[7,3] * arMPC_Lambda[7,7]) + (arSS_B[8,3] * arMPC_Lambda[7,8]);
arMPC_U_Hor[6,3] := arMPC_U_Hor[6,3] - (rMPC_StepAlpha * arMPC_GradU[6,3]);
arMPC_U_Hor[6,3] := MAX(-100.0, MIN(100.0, arMPC_U_Hor[6,3])); (* Clamp valve 3 [%] *)
arMPC_GradU[6,4] := 2.0 * arMPC_R[4] * (arMPC_U_Hor[6,4] - arMPC_U_Ref[4]) + (arSS_B[1,4] * arMPC_Lambda[7,1]) + (arSS_B[2,4] * arMPC_Lambda[7,2]) + (arSS_B[3,4] * arMPC_Lambda[7,3]) + (arSS_B[4,4] * arMPC_Lambda[7,4]) + (arSS_B[5,4] * arMPC_Lambda[7,5]) + (arSS_B[6,4] * arMPC_Lambda[7,6]) + (arSS_B[7,4] * arMPC_Lambda[7,7]) + (arSS_B[8,4] * arMPC_Lambda[7,8]);
arMPC_U_Hor[6,4] := arMPC_U_Hor[6,4] - (rMPC_StepAlpha * arMPC_GradU[6,4]);
arMPC_U_Hor[6,4] := MAX(-1.0, MIN(1.0, arMPC_U_Hor[6,4])); (* Clamp OLTC norm [-] *)

(* Sweep 2 Backward Adjoint & PGD Step k=5 *)
arMPC_Lambda[5,1] := 2.0 * arMPC_Q[1] * (arMPC_X_Hor[5,1] - arMPC_X_Ref[1]) + (arSS_A[1,1] * arMPC_Lambda[6,1]) + (arSS_A[2,1] * arMPC_Lambda[6,2]) + (arSS_A[3,1] * arMPC_Lambda[6,3]) + (arSS_A[4,1] * arMPC_Lambda[6,4]) + (arSS_A[5,1] * arMPC_Lambda[6,5]) + (arSS_A[6,1] * arMPC_Lambda[6,6]) + (arSS_A[7,1] * arMPC_Lambda[6,7]) + (arSS_A[8,1] * arMPC_Lambda[6,8]);
arMPC_Lambda[5,2] := 2.0 * arMPC_Q[2] * (arMPC_X_Hor[5,2] - arMPC_X_Ref[2]) + (arSS_A[1,2] * arMPC_Lambda[6,1]) + (arSS_A[2,2] * arMPC_Lambda[6,2]) + (arSS_A[3,2] * arMPC_Lambda[6,3]) + (arSS_A[4,2] * arMPC_Lambda[6,4]) + (arSS_A[5,2] * arMPC_Lambda[6,5]) + (arSS_A[6,2] * arMPC_Lambda[6,6]) + (arSS_A[7,2] * arMPC_Lambda[6,7]) + (arSS_A[8,2] * arMPC_Lambda[6,8]);
arMPC_Lambda[5,3] := 2.0 * arMPC_Q[3] * (arMPC_X_Hor[5,3] - arMPC_X_Ref[3]) + (arSS_A[1,3] * arMPC_Lambda[6,1]) + (arSS_A[2,3] * arMPC_Lambda[6,2]) + (arSS_A[3,3] * arMPC_Lambda[6,3]) + (arSS_A[4,3] * arMPC_Lambda[6,4]) + (arSS_A[5,3] * arMPC_Lambda[6,5]) + (arSS_A[6,3] * arMPC_Lambda[6,6]) + (arSS_A[7,3] * arMPC_Lambda[6,7]) + (arSS_A[8,3] * arMPC_Lambda[6,8]);
arMPC_Lambda[5,4] := 2.0 * arMPC_Q[4] * (arMPC_X_Hor[5,4] - arMPC_X_Ref[4]) + (arSS_A[1,4] * arMPC_Lambda[6,1]) + (arSS_A[2,4] * arMPC_Lambda[6,2]) + (arSS_A[3,4] * arMPC_Lambda[6,3]) + (arSS_A[4,4] * arMPC_Lambda[6,4]) + (arSS_A[5,4] * arMPC_Lambda[6,5]) + (arSS_A[6,4] * arMPC_Lambda[6,6]) + (arSS_A[7,4] * arMPC_Lambda[6,7]) + (arSS_A[8,4] * arMPC_Lambda[6,8]);
arMPC_Lambda[5,5] := 2.0 * arMPC_Q[5] * (arMPC_X_Hor[5,5] - arMPC_X_Ref[5]) + (arSS_A[1,5] * arMPC_Lambda[6,1]) + (arSS_A[2,5] * arMPC_Lambda[6,2]) + (arSS_A[3,5] * arMPC_Lambda[6,3]) + (arSS_A[4,5] * arMPC_Lambda[6,4]) + (arSS_A[5,5] * arMPC_Lambda[6,5]) + (arSS_A[6,5] * arMPC_Lambda[6,6]) + (arSS_A[7,5] * arMPC_Lambda[6,7]) + (arSS_A[8,5] * arMPC_Lambda[6,8]);
arMPC_Lambda[5,6] := 2.0 * arMPC_Q[6] * (arMPC_X_Hor[5,6] - arMPC_X_Ref[6]) + (arSS_A[1,6] * arMPC_Lambda[6,1]) + (arSS_A[2,6] * arMPC_Lambda[6,2]) + (arSS_A[3,6] * arMPC_Lambda[6,3]) + (arSS_A[4,6] * arMPC_Lambda[6,4]) + (arSS_A[5,6] * arMPC_Lambda[6,5]) + (arSS_A[6,6] * arMPC_Lambda[6,6]) + (arSS_A[7,6] * arMPC_Lambda[6,7]) + (arSS_A[8,6] * arMPC_Lambda[6,8]);
arMPC_Lambda[5,7] := 2.0 * arMPC_Q[7] * (arMPC_X_Hor[5,7] - arMPC_X_Ref[7]) + (arSS_A[1,7] * arMPC_Lambda[6,1]) + (arSS_A[2,7] * arMPC_Lambda[6,2]) + (arSS_A[3,7] * arMPC_Lambda[6,3]) + (arSS_A[4,7] * arMPC_Lambda[6,4]) + (arSS_A[5,7] * arMPC_Lambda[6,5]) + (arSS_A[6,7] * arMPC_Lambda[6,6]) + (arSS_A[7,7] * arMPC_Lambda[6,7]) + (arSS_A[8,7] * arMPC_Lambda[6,8]);
arMPC_Lambda[5,8] := 2.0 * arMPC_Q[8] * (arMPC_X_Hor[5,8] - arMPC_X_Ref[8]) + (arSS_A[1,8] * arMPC_Lambda[6,1]) + (arSS_A[2,8] * arMPC_Lambda[6,2]) + (arSS_A[3,8] * arMPC_Lambda[6,3]) + (arSS_A[4,8] * arMPC_Lambda[6,4]) + (arSS_A[5,8] * arMPC_Lambda[6,5]) + (arSS_A[6,8] * arMPC_Lambda[6,6]) + (arSS_A[7,8] * arMPC_Lambda[6,7]) + (arSS_A[8,8] * arMPC_Lambda[6,8]);
arMPC_GradU[5,1] := 2.0 * arMPC_R[1] * (arMPC_U_Hor[5,1] - arMPC_U_Ref[1]) + (arSS_B[1,1] * arMPC_Lambda[6,1]) + (arSS_B[2,1] * arMPC_Lambda[6,2]) + (arSS_B[3,1] * arMPC_Lambda[6,3]) + (arSS_B[4,1] * arMPC_Lambda[6,4]) + (arSS_B[5,1] * arMPC_Lambda[6,5]) + (arSS_B[6,1] * arMPC_Lambda[6,6]) + (arSS_B[7,1] * arMPC_Lambda[6,7]) + (arSS_B[8,1] * arMPC_Lambda[6,8]);
arMPC_U_Hor[5,1] := arMPC_U_Hor[5,1] - (rMPC_StepAlpha * arMPC_GradU[5,1]);
arMPC_U_Hor[5,1] := MAX(-100.0, MIN(100.0, arMPC_U_Hor[5,1])); (* Clamp valve 1 [%] *)
arMPC_GradU[5,2] := 2.0 * arMPC_R[2] * (arMPC_U_Hor[5,2] - arMPC_U_Ref[2]) + (arSS_B[1,2] * arMPC_Lambda[6,1]) + (arSS_B[2,2] * arMPC_Lambda[6,2]) + (arSS_B[3,2] * arMPC_Lambda[6,3]) + (arSS_B[4,2] * arMPC_Lambda[6,4]) + (arSS_B[5,2] * arMPC_Lambda[6,5]) + (arSS_B[6,2] * arMPC_Lambda[6,6]) + (arSS_B[7,2] * arMPC_Lambda[6,7]) + (arSS_B[8,2] * arMPC_Lambda[6,8]);
arMPC_U_Hor[5,2] := arMPC_U_Hor[5,2] - (rMPC_StepAlpha * arMPC_GradU[5,2]);
arMPC_U_Hor[5,2] := MAX(-100.0, MIN(100.0, arMPC_U_Hor[5,2])); (* Clamp valve 2 [%] *)
arMPC_GradU[5,3] := 2.0 * arMPC_R[3] * (arMPC_U_Hor[5,3] - arMPC_U_Ref[3]) + (arSS_B[1,3] * arMPC_Lambda[6,1]) + (arSS_B[2,3] * arMPC_Lambda[6,2]) + (arSS_B[3,3] * arMPC_Lambda[6,3]) + (arSS_B[4,3] * arMPC_Lambda[6,4]) + (arSS_B[5,3] * arMPC_Lambda[6,5]) + (arSS_B[6,3] * arMPC_Lambda[6,6]) + (arSS_B[7,3] * arMPC_Lambda[6,7]) + (arSS_B[8,3] * arMPC_Lambda[6,8]);
arMPC_U_Hor[5,3] := arMPC_U_Hor[5,3] - (rMPC_StepAlpha * arMPC_GradU[5,3]);
arMPC_U_Hor[5,3] := MAX(-100.0, MIN(100.0, arMPC_U_Hor[5,3])); (* Clamp valve 3 [%] *)
arMPC_GradU[5,4] := 2.0 * arMPC_R[4] * (arMPC_U_Hor[5,4] - arMPC_U_Ref[4]) + (arSS_B[1,4] * arMPC_Lambda[6,1]) + (arSS_B[2,4] * arMPC_Lambda[6,2]) + (arSS_B[3,4] * arMPC_Lambda[6,3]) + (arSS_B[4,4] * arMPC_Lambda[6,4]) + (arSS_B[5,4] * arMPC_Lambda[6,5]) + (arSS_B[6,4] * arMPC_Lambda[6,6]) + (arSS_B[7,4] * arMPC_Lambda[6,7]) + (arSS_B[8,4] * arMPC_Lambda[6,8]);
arMPC_U_Hor[5,4] := arMPC_U_Hor[5,4] - (rMPC_StepAlpha * arMPC_GradU[5,4]);
arMPC_U_Hor[5,4] := MAX(-1.0, MIN(1.0, arMPC_U_Hor[5,4])); (* Clamp OLTC norm [-] *)

(* Sweep 2 Backward Adjoint & PGD Step k=4 *)
arMPC_Lambda[4,1] := 2.0 * arMPC_Q[1] * (arMPC_X_Hor[4,1] - arMPC_X_Ref[1]) + (arSS_A[1,1] * arMPC_Lambda[5,1]) + (arSS_A[2,1] * arMPC_Lambda[5,2]) + (arSS_A[3,1] * arMPC_Lambda[5,3]) + (arSS_A[4,1] * arMPC_Lambda[5,4]) + (arSS_A[5,1] * arMPC_Lambda[5,5]) + (arSS_A[6,1] * arMPC_Lambda[5,6]) + (arSS_A[7,1] * arMPC_Lambda[5,7]) + (arSS_A[8,1] * arMPC_Lambda[5,8]);
arMPC_Lambda[4,2] := 2.0 * arMPC_Q[2] * (arMPC_X_Hor[4,2] - arMPC_X_Ref[2]) + (arSS_A[1,2] * arMPC_Lambda[5,1]) + (arSS_A[2,2] * arMPC_Lambda[5,2]) + (arSS_A[3,2] * arMPC_Lambda[5,3]) + (arSS_A[4,2] * arMPC_Lambda[5,4]) + (arSS_A[5,2] * arMPC_Lambda[5,5]) + (arSS_A[6,2] * arMPC_Lambda[5,6]) + (arSS_A[7,2] * arMPC_Lambda[5,7]) + (arSS_A[8,2] * arMPC_Lambda[5,8]);
arMPC_Lambda[4,3] := 2.0 * arMPC_Q[3] * (arMPC_X_Hor[4,3] - arMPC_X_Ref[3]) + (arSS_A[1,3] * arMPC_Lambda[5,1]) + (arSS_A[2,3] * arMPC_Lambda[5,2]) + (arSS_A[3,3] * arMPC_Lambda[5,3]) + (arSS_A[4,3] * arMPC_Lambda[5,4]) + (arSS_A[5,3] * arMPC_Lambda[5,5]) + (arSS_A[6,3] * arMPC_Lambda[5,6]) + (arSS_A[7,3] * arMPC_Lambda[5,7]) + (arSS_A[8,3] * arMPC_Lambda[5,8]);
arMPC_Lambda[4,4] := 2.0 * arMPC_Q[4] * (arMPC_X_Hor[4,4] - arMPC_X_Ref[4]) + (arSS_A[1,4] * arMPC_Lambda[5,1]) + (arSS_A[2,4] * arMPC_Lambda[5,2]) + (arSS_A[3,4] * arMPC_Lambda[5,3]) + (arSS_A[4,4] * arMPC_Lambda[5,4]) + (arSS_A[5,4] * arMPC_Lambda[5,5]) + (arSS_A[6,4] * arMPC_Lambda[5,6]) + (arSS_A[7,4] * arMPC_Lambda[5,7]) + (arSS_A[8,4] * arMPC_Lambda[5,8]);
arMPC_Lambda[4,5] := 2.0 * arMPC_Q[5] * (arMPC_X_Hor[4,5] - arMPC_X_Ref[5]) + (arSS_A[1,5] * arMPC_Lambda[5,1]) + (arSS_A[2,5] * arMPC_Lambda[5,2]) + (arSS_A[3,5] * arMPC_Lambda[5,3]) + (arSS_A[4,5] * arMPC_Lambda[5,4]) + (arSS_A[5,5] * arMPC_Lambda[5,5]) + (arSS_A[6,5] * arMPC_Lambda[5,6]) + (arSS_A[7,5] * arMPC_Lambda[5,7]) + (arSS_A[8,5] * arMPC_Lambda[5,8]);
arMPC_Lambda[4,6] := 2.0 * arMPC_Q[6] * (arMPC_X_Hor[4,6] - arMPC_X_Ref[6]) + (arSS_A[1,6] * arMPC_Lambda[5,1]) + (arSS_A[2,6] * arMPC_Lambda[5,2]) + (arSS_A[3,6] * arMPC_Lambda[5,3]) + (arSS_A[4,6] * arMPC_Lambda[5,4]) + (arSS_A[5,6] * arMPC_Lambda[5,5]) + (arSS_A[6,6] * arMPC_Lambda[5,6]) + (arSS_A[7,6] * arMPC_Lambda[5,7]) + (arSS_A[8,6] * arMPC_Lambda[5,8]);
arMPC_Lambda[4,7] := 2.0 * arMPC_Q[7] * (arMPC_X_Hor[4,7] - arMPC_X_Ref[7]) + (arSS_A[1,7] * arMPC_Lambda[5,1]) + (arSS_A[2,7] * arMPC_Lambda[5,2]) + (arSS_A[3,7] * arMPC_Lambda[5,3]) + (arSS_A[4,7] * arMPC_Lambda[5,4]) + (arSS_A[5,7] * arMPC_Lambda[5,5]) + (arSS_A[6,7] * arMPC_Lambda[5,6]) + (arSS_A[7,7] * arMPC_Lambda[5,7]) + (arSS_A[8,7] * arMPC_Lambda[5,8]);
arMPC_Lambda[4,8] := 2.0 * arMPC_Q[8] * (arMPC_X_Hor[4,8] - arMPC_X_Ref[8]) + (arSS_A[1,8] * arMPC_Lambda[5,1]) + (arSS_A[2,8] * arMPC_Lambda[5,2]) + (arSS_A[3,8] * arMPC_Lambda[5,3]) + (arSS_A[4,8] * arMPC_Lambda[5,4]) + (arSS_A[5,8] * arMPC_Lambda[5,5]) + (arSS_A[6,8] * arMPC_Lambda[5,6]) + (arSS_A[7,8] * arMPC_Lambda[5,7]) + (arSS_A[8,8] * arMPC_Lambda[5,8]);
arMPC_GradU[4,1] := 2.0 * arMPC_R[1] * (arMPC_U_Hor[4,1] - arMPC_U_Ref[1]) + (arSS_B[1,1] * arMPC_Lambda[5,1]) + (arSS_B[2,1] * arMPC_Lambda[5,2]) + (arSS_B[3,1] * arMPC_Lambda[5,3]) + (arSS_B[4,1] * arMPC_Lambda[5,4]) + (arSS_B[5,1] * arMPC_Lambda[5,5]) + (arSS_B[6,1] * arMPC_Lambda[5,6]) + (arSS_B[7,1] * arMPC_Lambda[5,7]) + (arSS_B[8,1] * arMPC_Lambda[5,8]);
arMPC_U_Hor[4,1] := arMPC_U_Hor[4,1] - (rMPC_StepAlpha * arMPC_GradU[4,1]);
arMPC_U_Hor[4,1] := MAX(-100.0, MIN(100.0, arMPC_U_Hor[4,1])); (* Clamp valve 1 [%] *)
arMPC_GradU[4,2] := 2.0 * arMPC_R[2] * (arMPC_U_Hor[4,2] - arMPC_U_Ref[2]) + (arSS_B[1,2] * arMPC_Lambda[5,1]) + (arSS_B[2,2] * arMPC_Lambda[5,2]) + (arSS_B[3,2] * arMPC_Lambda[5,3]) + (arSS_B[4,2] * arMPC_Lambda[5,4]) + (arSS_B[5,2] * arMPC_Lambda[5,5]) + (arSS_B[6,2] * arMPC_Lambda[5,6]) + (arSS_B[7,2] * arMPC_Lambda[5,7]) + (arSS_B[8,2] * arMPC_Lambda[5,8]);
arMPC_U_Hor[4,2] := arMPC_U_Hor[4,2] - (rMPC_StepAlpha * arMPC_GradU[4,2]);
arMPC_U_Hor[4,2] := MAX(-100.0, MIN(100.0, arMPC_U_Hor[4,2])); (* Clamp valve 2 [%] *)
arMPC_GradU[4,3] := 2.0 * arMPC_R[3] * (arMPC_U_Hor[4,3] - arMPC_U_Ref[3]) + (arSS_B[1,3] * arMPC_Lambda[5,1]) + (arSS_B[2,3] * arMPC_Lambda[5,2]) + (arSS_B[3,3] * arMPC_Lambda[5,3]) + (arSS_B[4,3] * arMPC_Lambda[5,4]) + (arSS_B[5,3] * arMPC_Lambda[5,5]) + (arSS_B[6,3] * arMPC_Lambda[5,6]) + (arSS_B[7,3] * arMPC_Lambda[5,7]) + (arSS_B[8,3] * arMPC_Lambda[5,8]);
arMPC_U_Hor[4,3] := arMPC_U_Hor[4,3] - (rMPC_StepAlpha * arMPC_GradU[4,3]);
arMPC_U_Hor[4,3] := MAX(-100.0, MIN(100.0, arMPC_U_Hor[4,3])); (* Clamp valve 3 [%] *)
arMPC_GradU[4,4] := 2.0 * arMPC_R[4] * (arMPC_U_Hor[4,4] - arMPC_U_Ref[4]) + (arSS_B[1,4] * arMPC_Lambda[5,1]) + (arSS_B[2,4] * arMPC_Lambda[5,2]) + (arSS_B[3,4] * arMPC_Lambda[5,3]) + (arSS_B[4,4] * arMPC_Lambda[5,4]) + (arSS_B[5,4] * arMPC_Lambda[5,5]) + (arSS_B[6,4] * arMPC_Lambda[5,6]) + (arSS_B[7,4] * arMPC_Lambda[5,7]) + (arSS_B[8,4] * arMPC_Lambda[5,8]);
arMPC_U_Hor[4,4] := arMPC_U_Hor[4,4] - (rMPC_StepAlpha * arMPC_GradU[4,4]);
arMPC_U_Hor[4,4] := MAX(-1.0, MIN(1.0, arMPC_U_Hor[4,4])); (* Clamp OLTC norm [-] *)

(* Sweep 2 Backward Adjoint & PGD Step k=3 *)
arMPC_Lambda[3,1] := 2.0 * arMPC_Q[1] * (arMPC_X_Hor[3,1] - arMPC_X_Ref[1]) + (arSS_A[1,1] * arMPC_Lambda[4,1]) + (arSS_A[2,1] * arMPC_Lambda[4,2]) + (arSS_A[3,1] * arMPC_Lambda[4,3]) + (arSS_A[4,1] * arMPC_Lambda[4,4]) + (arSS_A[5,1] * arMPC_Lambda[4,5]) + (arSS_A[6,1] * arMPC_Lambda[4,6]) + (arSS_A[7,1] * arMPC_Lambda[4,7]) + (arSS_A[8,1] * arMPC_Lambda[4,8]);
arMPC_Lambda[3,2] := 2.0 * arMPC_Q[2] * (arMPC_X_Hor[3,2] - arMPC_X_Ref[2]) + (arSS_A[1,2] * arMPC_Lambda[4,1]) + (arSS_A[2,2] * arMPC_Lambda[4,2]) + (arSS_A[3,2] * arMPC_Lambda[4,3]) + (arSS_A[4,2] * arMPC_Lambda[4,4]) + (arSS_A[5,2] * arMPC_Lambda[4,5]) + (arSS_A[6,2] * arMPC_Lambda[4,6]) + (arSS_A[7,2] * arMPC_Lambda[4,7]) + (arSS_A[8,2] * arMPC_Lambda[4,8]);
arMPC_Lambda[3,3] := 2.0 * arMPC_Q[3] * (arMPC_X_Hor[3,3] - arMPC_X_Ref[3]) + (arSS_A[1,3] * arMPC_Lambda[4,1]) + (arSS_A[2,3] * arMPC_Lambda[4,2]) + (arSS_A[3,3] * arMPC_Lambda[4,3]) + (arSS_A[4,3] * arMPC_Lambda[4,4]) + (arSS_A[5,3] * arMPC_Lambda[4,5]) + (arSS_A[6,3] * arMPC_Lambda[4,6]) + (arSS_A[7,3] * arMPC_Lambda[4,7]) + (arSS_A[8,3] * arMPC_Lambda[4,8]);
arMPC_Lambda[3,4] := 2.0 * arMPC_Q[4] * (arMPC_X_Hor[3,4] - arMPC_X_Ref[4]) + (arSS_A[1,4] * arMPC_Lambda[4,1]) + (arSS_A[2,4] * arMPC_Lambda[4,2]) + (arSS_A[3,4] * arMPC_Lambda[4,3]) + (arSS_A[4,4] * arMPC_Lambda[4,4]) + (arSS_A[5,4] * arMPC_Lambda[4,5]) + (arSS_A[6,4] * arMPC_Lambda[4,6]) + (arSS_A[7,4] * arMPC_Lambda[4,7]) + (arSS_A[8,4] * arMPC_Lambda[4,8]);
arMPC_Lambda[3,5] := 2.0 * arMPC_Q[5] * (arMPC_X_Hor[3,5] - arMPC_X_Ref[5]) + (arSS_A[1,5] * arMPC_Lambda[4,1]) + (arSS_A[2,5] * arMPC_Lambda[4,2]) + (arSS_A[3,5] * arMPC_Lambda[4,3]) + (arSS_A[4,5] * arMPC_Lambda[4,4]) + (arSS_A[5,5] * arMPC_Lambda[4,5]) + (arSS_A[6,5] * arMPC_Lambda[4,6]) + (arSS_A[7,5] * arMPC_Lambda[4,7]) + (arSS_A[8,5] * arMPC_Lambda[4,8]);
arMPC_Lambda[3,6] := 2.0 * arMPC_Q[6] * (arMPC_X_Hor[3,6] - arMPC_X_Ref[6]) + (arSS_A[1,6] * arMPC_Lambda[4,1]) + (arSS_A[2,6] * arMPC_Lambda[4,2]) + (arSS_A[3,6] * arMPC_Lambda[4,3]) + (arSS_A[4,6] * arMPC_Lambda[4,4]) + (arSS_A[5,6] * arMPC_Lambda[4,5]) + (arSS_A[6,6] * arMPC_Lambda[4,6]) + (arSS_A[7,6] * arMPC_Lambda[4,7]) + (arSS_A[8,6] * arMPC_Lambda[4,8]);
arMPC_Lambda[3,7] := 2.0 * arMPC_Q[7] * (arMPC_X_Hor[3,7] - arMPC_X_Ref[7]) + (arSS_A[1,7] * arMPC_Lambda[4,1]) + (arSS_A[2,7] * arMPC_Lambda[4,2]) + (arSS_A[3,7] * arMPC_Lambda[4,3]) + (arSS_A[4,7] * arMPC_Lambda[4,4]) + (arSS_A[5,7] * arMPC_Lambda[4,5]) + (arSS_A[6,7] * arMPC_Lambda[4,6]) + (arSS_A[7,7] * arMPC_Lambda[4,7]) + (arSS_A[8,7] * arMPC_Lambda[4,8]);
arMPC_Lambda[3,8] := 2.0 * arMPC_Q[8] * (arMPC_X_Hor[3,8] - arMPC_X_Ref[8]) + (arSS_A[1,8] * arMPC_Lambda[4,1]) + (arSS_A[2,8] * arMPC_Lambda[4,2]) + (arSS_A[3,8] * arMPC_Lambda[4,3]) + (arSS_A[4,8] * arMPC_Lambda[4,4]) + (arSS_A[5,8] * arMPC_Lambda[4,5]) + (arSS_A[6,8] * arMPC_Lambda[4,6]) + (arSS_A[7,8] * arMPC_Lambda[4,7]) + (arSS_A[8,8] * arMPC_Lambda[4,8]);
arMPC_GradU[3,1] := 2.0 * arMPC_R[1] * (arMPC_U_Hor[3,1] - arMPC_U_Ref[1]) + (arSS_B[1,1] * arMPC_Lambda[4,1]) + (arSS_B[2,1] * arMPC_Lambda[4,2]) + (arSS_B[3,1] * arMPC_Lambda[4,3]) + (arSS_B[4,1] * arMPC_Lambda[4,4]) + (arSS_B[5,1] * arMPC_Lambda[4,5]) + (arSS_B[6,1] * arMPC_Lambda[4,6]) + (arSS_B[7,1] * arMPC_Lambda[4,7]) + (arSS_B[8,1] * arMPC_Lambda[4,8]);
arMPC_U_Hor[3,1] := arMPC_U_Hor[3,1] - (rMPC_StepAlpha * arMPC_GradU[3,1]);
arMPC_U_Hor[3,1] := MAX(-100.0, MIN(100.0, arMPC_U_Hor[3,1])); (* Clamp valve 1 [%] *)
arMPC_GradU[3,2] := 2.0 * arMPC_R[2] * (arMPC_U_Hor[3,2] - arMPC_U_Ref[2]) + (arSS_B[1,2] * arMPC_Lambda[4,1]) + (arSS_B[2,2] * arMPC_Lambda[4,2]) + (arSS_B[3,2] * arMPC_Lambda[4,3]) + (arSS_B[4,2] * arMPC_Lambda[4,4]) + (arSS_B[5,2] * arMPC_Lambda[4,5]) + (arSS_B[6,2] * arMPC_Lambda[4,6]) + (arSS_B[7,2] * arMPC_Lambda[4,7]) + (arSS_B[8,2] * arMPC_Lambda[4,8]);
arMPC_U_Hor[3,2] := arMPC_U_Hor[3,2] - (rMPC_StepAlpha * arMPC_GradU[3,2]);
arMPC_U_Hor[3,2] := MAX(-100.0, MIN(100.0, arMPC_U_Hor[3,2])); (* Clamp valve 2 [%] *)
arMPC_GradU[3,3] := 2.0 * arMPC_R[3] * (arMPC_U_Hor[3,3] - arMPC_U_Ref[3]) + (arSS_B[1,3] * arMPC_Lambda[4,1]) + (arSS_B[2,3] * arMPC_Lambda[4,2]) + (arSS_B[3,3] * arMPC_Lambda[4,3]) + (arSS_B[4,3] * arMPC_Lambda[4,4]) + (arSS_B[5,3] * arMPC_Lambda[4,5]) + (arSS_B[6,3] * arMPC_Lambda[4,6]) + (arSS_B[7,3] * arMPC_Lambda[4,7]) + (arSS_B[8,3] * arMPC_Lambda[4,8]);
arMPC_U_Hor[3,3] := arMPC_U_Hor[3,3] - (rMPC_StepAlpha * arMPC_GradU[3,3]);
arMPC_U_Hor[3,3] := MAX(-100.0, MIN(100.0, arMPC_U_Hor[3,3])); (* Clamp valve 3 [%] *)
arMPC_GradU[3,4] := 2.0 * arMPC_R[4] * (arMPC_U_Hor[3,4] - arMPC_U_Ref[4]) + (arSS_B[1,4] * arMPC_Lambda[4,1]) + (arSS_B[2,4] * arMPC_Lambda[4,2]) + (arSS_B[3,4] * arMPC_Lambda[4,3]) + (arSS_B[4,4] * arMPC_Lambda[4,4]) + (arSS_B[5,4] * arMPC_Lambda[4,5]) + (arSS_B[6,4] * arMPC_Lambda[4,6]) + (arSS_B[7,4] * arMPC_Lambda[4,7]) + (arSS_B[8,4] * arMPC_Lambda[4,8]);
arMPC_U_Hor[3,4] := arMPC_U_Hor[3,4] - (rMPC_StepAlpha * arMPC_GradU[3,4]);
arMPC_U_Hor[3,4] := MAX(-1.0, MIN(1.0, arMPC_U_Hor[3,4])); (* Clamp OLTC norm [-] *)

(* Sweep 2 Backward Adjoint & PGD Step k=2 *)
arMPC_Lambda[2,1] := 2.0 * arMPC_Q[1] * (arMPC_X_Hor[2,1] - arMPC_X_Ref[1]) + (arSS_A[1,1] * arMPC_Lambda[3,1]) + (arSS_A[2,1] * arMPC_Lambda[3,2]) + (arSS_A[3,1] * arMPC_Lambda[3,3]) + (arSS_A[4,1] * arMPC_Lambda[3,4]) + (arSS_A[5,1] * arMPC_Lambda[3,5]) + (arSS_A[6,1] * arMPC_Lambda[3,6]) + (arSS_A[7,1] * arMPC_Lambda[3,7]) + (arSS_A[8,1] * arMPC_Lambda[3,8]);
arMPC_Lambda[2,2] := 2.0 * arMPC_Q[2] * (arMPC_X_Hor[2,2] - arMPC_X_Ref[2]) + (arSS_A[1,2] * arMPC_Lambda[3,1]) + (arSS_A[2,2] * arMPC_Lambda[3,2]) + (arSS_A[3,2] * arMPC_Lambda[3,3]) + (arSS_A[4,2] * arMPC_Lambda[3,4]) + (arSS_A[5,2] * arMPC_Lambda[3,5]) + (arSS_A[6,2] * arMPC_Lambda[3,6]) + (arSS_A[7,2] * arMPC_Lambda[3,7]) + (arSS_A[8,2] * arMPC_Lambda[3,8]);
arMPC_Lambda[2,3] := 2.0 * arMPC_Q[3] * (arMPC_X_Hor[2,3] - arMPC_X_Ref[3]) + (arSS_A[1,3] * arMPC_Lambda[3,1]) + (arSS_A[2,3] * arMPC_Lambda[3,2]) + (arSS_A[3,3] * arMPC_Lambda[3,3]) + (arSS_A[4,3] * arMPC_Lambda[3,4]) + (arSS_A[5,3] * arMPC_Lambda[3,5]) + (arSS_A[6,3] * arMPC_Lambda[3,6]) + (arSS_A[7,3] * arMPC_Lambda[3,7]) + (arSS_A[8,3] * arMPC_Lambda[3,8]);
arMPC_Lambda[2,4] := 2.0 * arMPC_Q[4] * (arMPC_X_Hor[2,4] - arMPC_X_Ref[4]) + (arSS_A[1,4] * arMPC_Lambda[3,1]) + (arSS_A[2,4] * arMPC_Lambda[3,2]) + (arSS_A[3,4] * arMPC_Lambda[3,3]) + (arSS_A[4,4] * arMPC_Lambda[3,4]) + (arSS_A[5,4] * arMPC_Lambda[3,5]) + (arSS_A[6,4] * arMPC_Lambda[3,6]) + (arSS_A[7,4] * arMPC_Lambda[3,7]) + (arSS_A[8,4] * arMPC_Lambda[3,8]);
arMPC_Lambda[2,5] := 2.0 * arMPC_Q[5] * (arMPC_X_Hor[2,5] - arMPC_X_Ref[5]) + (arSS_A[1,5] * arMPC_Lambda[3,1]) + (arSS_A[2,5] * arMPC_Lambda[3,2]) + (arSS_A[3,5] * arMPC_Lambda[3,3]) + (arSS_A[4,5] * arMPC_Lambda[3,4]) + (arSS_A[5,5] * arMPC_Lambda[3,5]) + (arSS_A[6,5] * arMPC_Lambda[3,6]) + (arSS_A[7,5] * arMPC_Lambda[3,7]) + (arSS_A[8,5] * arMPC_Lambda[3,8]);
arMPC_Lambda[2,6] := 2.0 * arMPC_Q[6] * (arMPC_X_Hor[2,6] - arMPC_X_Ref[6]) + (arSS_A[1,6] * arMPC_Lambda[3,1]) + (arSS_A[2,6] * arMPC_Lambda[3,2]) + (arSS_A[3,6] * arMPC_Lambda[3,3]) + (arSS_A[4,6] * arMPC_Lambda[3,4]) + (arSS_A[5,6] * arMPC_Lambda[3,5]) + (arSS_A[6,6] * arMPC_Lambda[3,6]) + (arSS_A[7,6] * arMPC_Lambda[3,7]) + (arSS_A[8,6] * arMPC_Lambda[3,8]);
arMPC_Lambda[2,7] := 2.0 * arMPC_Q[7] * (arMPC_X_Hor[2,7] - arMPC_X_Ref[7]) + (arSS_A[1,7] * arMPC_Lambda[3,1]) + (arSS_A[2,7] * arMPC_Lambda[3,2]) + (arSS_A[3,7] * arMPC_Lambda[3,3]) + (arSS_A[4,7] * arMPC_Lambda[3,4]) + (arSS_A[5,7] * arMPC_Lambda[3,5]) + (arSS_A[6,7] * arMPC_Lambda[3,6]) + (arSS_A[7,7] * arMPC_Lambda[3,7]) + (arSS_A[8,7] * arMPC_Lambda[3,8]);
arMPC_Lambda[2,8] := 2.0 * arMPC_Q[8] * (arMPC_X_Hor[2,8] - arMPC_X_Ref[8]) + (arSS_A[1,8] * arMPC_Lambda[3,1]) + (arSS_A[2,8] * arMPC_Lambda[3,2]) + (arSS_A[3,8] * arMPC_Lambda[3,3]) + (arSS_A[4,8] * arMPC_Lambda[3,4]) + (arSS_A[5,8] * arMPC_Lambda[3,5]) + (arSS_A[6,8] * arMPC_Lambda[3,6]) + (arSS_A[7,8] * arMPC_Lambda[3,7]) + (arSS_A[8,8] * arMPC_Lambda[3,8]);
arMPC_GradU[2,1] := 2.0 * arMPC_R[1] * (arMPC_U_Hor[2,1] - arMPC_U_Ref[1]) + (arSS_B[1,1] * arMPC_Lambda[3,1]) + (arSS_B[2,1] * arMPC_Lambda[3,2]) + (arSS_B[3,1] * arMPC_Lambda[3,3]) + (arSS_B[4,1] * arMPC_Lambda[3,4]) + (arSS_B[5,1] * arMPC_Lambda[3,5]) + (arSS_B[6,1] * arMPC_Lambda[3,6]) + (arSS_B[7,1] * arMPC_Lambda[3,7]) + (arSS_B[8,1] * arMPC_Lambda[3,8]);
arMPC_U_Hor[2,1] := arMPC_U_Hor[2,1] - (rMPC_StepAlpha * arMPC_GradU[2,1]);
arMPC_U_Hor[2,1] := MAX(-100.0, MIN(100.0, arMPC_U_Hor[2,1])); (* Clamp valve 1 [%] *)
arMPC_GradU[2,2] := 2.0 * arMPC_R[2] * (arMPC_U_Hor[2,2] - arMPC_U_Ref[2]) + (arSS_B[1,2] * arMPC_Lambda[3,1]) + (arSS_B[2,2] * arMPC_Lambda[3,2]) + (arSS_B[3,2] * arMPC_Lambda[3,3]) + (arSS_B[4,2] * arMPC_Lambda[3,4]) + (arSS_B[5,2] * arMPC_Lambda[3,5]) + (arSS_B[6,2] * arMPC_Lambda[3,6]) + (arSS_B[7,2] * arMPC_Lambda[3,7]) + (arSS_B[8,2] * arMPC_Lambda[3,8]);
arMPC_U_Hor[2,2] := arMPC_U_Hor[2,2] - (rMPC_StepAlpha * arMPC_GradU[2,2]);
arMPC_U_Hor[2,2] := MAX(-100.0, MIN(100.0, arMPC_U_Hor[2,2])); (* Clamp valve 2 [%] *)
arMPC_GradU[2,3] := 2.0 * arMPC_R[3] * (arMPC_U_Hor[2,3] - arMPC_U_Ref[3]) + (arSS_B[1,3] * arMPC_Lambda[3,1]) + (arSS_B[2,3] * arMPC_Lambda[3,2]) + (arSS_B[3,3] * arMPC_Lambda[3,3]) + (arSS_B[4,3] * arMPC_Lambda[3,4]) + (arSS_B[5,3] * arMPC_Lambda[3,5]) + (arSS_B[6,3] * arMPC_Lambda[3,6]) + (arSS_B[7,3] * arMPC_Lambda[3,7]) + (arSS_B[8,3] * arMPC_Lambda[3,8]);
arMPC_U_Hor[2,3] := arMPC_U_Hor[2,3] - (rMPC_StepAlpha * arMPC_GradU[2,3]);
arMPC_U_Hor[2,3] := MAX(-100.0, MIN(100.0, arMPC_U_Hor[2,3])); (* Clamp valve 3 [%] *)
arMPC_GradU[2,4] := 2.0 * arMPC_R[4] * (arMPC_U_Hor[2,4] - arMPC_U_Ref[4]) + (arSS_B[1,4] * arMPC_Lambda[3,1]) + (arSS_B[2,4] * arMPC_Lambda[3,2]) + (arSS_B[3,4] * arMPC_Lambda[3,3]) + (arSS_B[4,4] * arMPC_Lambda[3,4]) + (arSS_B[5,4] * arMPC_Lambda[3,5]) + (arSS_B[6,4] * arMPC_Lambda[3,6]) + (arSS_B[7,4] * arMPC_Lambda[3,7]) + (arSS_B[8,4] * arMPC_Lambda[3,8]);
arMPC_U_Hor[2,4] := arMPC_U_Hor[2,4] - (rMPC_StepAlpha * arMPC_GradU[2,4]);
arMPC_U_Hor[2,4] := MAX(-1.0, MIN(1.0, arMPC_U_Hor[2,4])); (* Clamp OLTC norm [-] *)

(* Sweep 2 Backward Adjoint & PGD Step k=1 *)
arMPC_Lambda[1,1] := 2.0 * arMPC_Q[1] * (arMPC_X_Hor[1,1] - arMPC_X_Ref[1]) + (arSS_A[1,1] * arMPC_Lambda[2,1]) + (arSS_A[2,1] * arMPC_Lambda[2,2]) + (arSS_A[3,1] * arMPC_Lambda[2,3]) + (arSS_A[4,1] * arMPC_Lambda[2,4]) + (arSS_A[5,1] * arMPC_Lambda[2,5]) + (arSS_A[6,1] * arMPC_Lambda[2,6]) + (arSS_A[7,1] * arMPC_Lambda[2,7]) + (arSS_A[8,1] * arMPC_Lambda[2,8]);
arMPC_Lambda[1,2] := 2.0 * arMPC_Q[2] * (arMPC_X_Hor[1,2] - arMPC_X_Ref[2]) + (arSS_A[1,2] * arMPC_Lambda[2,1]) + (arSS_A[2,2] * arMPC_Lambda[2,2]) + (arSS_A[3,2] * arMPC_Lambda[2,3]) + (arSS_A[4,2] * arMPC_Lambda[2,4]) + (arSS_A[5,2] * arMPC_Lambda[2,5]) + (arSS_A[6,2] * arMPC_Lambda[2,6]) + (arSS_A[7,2] * arMPC_Lambda[2,7]) + (arSS_A[8,2] * arMPC_Lambda[2,8]);
arMPC_Lambda[1,3] := 2.0 * arMPC_Q[3] * (arMPC_X_Hor[1,3] - arMPC_X_Ref[3]) + (arSS_A[1,3] * arMPC_Lambda[2,1]) + (arSS_A[2,3] * arMPC_Lambda[2,2]) + (arSS_A[3,3] * arMPC_Lambda[2,3]) + (arSS_A[4,3] * arMPC_Lambda[2,4]) + (arSS_A[5,3] * arMPC_Lambda[2,5]) + (arSS_A[6,3] * arMPC_Lambda[2,6]) + (arSS_A[7,3] * arMPC_Lambda[2,7]) + (arSS_A[8,3] * arMPC_Lambda[2,8]);
arMPC_Lambda[1,4] := 2.0 * arMPC_Q[4] * (arMPC_X_Hor[1,4] - arMPC_X_Ref[4]) + (arSS_A[1,4] * arMPC_Lambda[2,1]) + (arSS_A[2,4] * arMPC_Lambda[2,2]) + (arSS_A[3,4] * arMPC_Lambda[2,3]) + (arSS_A[4,4] * arMPC_Lambda[2,4]) + (arSS_A[5,4] * arMPC_Lambda[2,5]) + (arSS_A[6,4] * arMPC_Lambda[2,6]) + (arSS_A[7,4] * arMPC_Lambda[2,7]) + (arSS_A[8,4] * arMPC_Lambda[2,8]);
arMPC_Lambda[1,5] := 2.0 * arMPC_Q[5] * (arMPC_X_Hor[1,5] - arMPC_X_Ref[5]) + (arSS_A[1,5] * arMPC_Lambda[2,1]) + (arSS_A[2,5] * arMPC_Lambda[2,2]) + (arSS_A[3,5] * arMPC_Lambda[2,3]) + (arSS_A[4,5] * arMPC_Lambda[2,4]) + (arSS_A[5,5] * arMPC_Lambda[2,5]) + (arSS_A[6,5] * arMPC_Lambda[2,6]) + (arSS_A[7,5] * arMPC_Lambda[2,7]) + (arSS_A[8,5] * arMPC_Lambda[2,8]);
arMPC_Lambda[1,6] := 2.0 * arMPC_Q[6] * (arMPC_X_Hor[1,6] - arMPC_X_Ref[6]) + (arSS_A[1,6] * arMPC_Lambda[2,1]) + (arSS_A[2,6] * arMPC_Lambda[2,2]) + (arSS_A[3,6] * arMPC_Lambda[2,3]) + (arSS_A[4,6] * arMPC_Lambda[2,4]) + (arSS_A[5,6] * arMPC_Lambda[2,5]) + (arSS_A[6,6] * arMPC_Lambda[2,6]) + (arSS_A[7,6] * arMPC_Lambda[2,7]) + (arSS_A[8,6] * arMPC_Lambda[2,8]);
arMPC_Lambda[1,7] := 2.0 * arMPC_Q[7] * (arMPC_X_Hor[1,7] - arMPC_X_Ref[7]) + (arSS_A[1,7] * arMPC_Lambda[2,1]) + (arSS_A[2,7] * arMPC_Lambda[2,2]) + (arSS_A[3,7] * arMPC_Lambda[2,3]) + (arSS_A[4,7] * arMPC_Lambda[2,4]) + (arSS_A[5,7] * arMPC_Lambda[2,5]) + (arSS_A[6,7] * arMPC_Lambda[2,6]) + (arSS_A[7,7] * arMPC_Lambda[2,7]) + (arSS_A[8,7] * arMPC_Lambda[2,8]);
arMPC_Lambda[1,8] := 2.0 * arMPC_Q[8] * (arMPC_X_Hor[1,8] - arMPC_X_Ref[8]) + (arSS_A[1,8] * arMPC_Lambda[2,1]) + (arSS_A[2,8] * arMPC_Lambda[2,2]) + (arSS_A[3,8] * arMPC_Lambda[2,3]) + (arSS_A[4,8] * arMPC_Lambda[2,4]) + (arSS_A[5,8] * arMPC_Lambda[2,5]) + (arSS_A[6,8] * arMPC_Lambda[2,6]) + (arSS_A[7,8] * arMPC_Lambda[2,7]) + (arSS_A[8,8] * arMPC_Lambda[2,8]);
arMPC_GradU[1,1] := 2.0 * arMPC_R[1] * (arMPC_U_Hor[1,1] - arMPC_U_Ref[1]) + (arSS_B[1,1] * arMPC_Lambda[2,1]) + (arSS_B[2,1] * arMPC_Lambda[2,2]) + (arSS_B[3,1] * arMPC_Lambda[2,3]) + (arSS_B[4,1] * arMPC_Lambda[2,4]) + (arSS_B[5,1] * arMPC_Lambda[2,5]) + (arSS_B[6,1] * arMPC_Lambda[2,6]) + (arSS_B[7,1] * arMPC_Lambda[2,7]) + (arSS_B[8,1] * arMPC_Lambda[2,8]);
arMPC_U_Hor[1,1] := arMPC_U_Hor[1,1] - (rMPC_StepAlpha * arMPC_GradU[1,1]);
arMPC_U_Hor[1,1] := MAX(-100.0, MIN(100.0, arMPC_U_Hor[1,1])); (* Clamp valve 1 [%] *)
arMPC_GradU[1,2] := 2.0 * arMPC_R[2] * (arMPC_U_Hor[1,2] - arMPC_U_Ref[2]) + (arSS_B[1,2] * arMPC_Lambda[2,1]) + (arSS_B[2,2] * arMPC_Lambda[2,2]) + (arSS_B[3,2] * arMPC_Lambda[2,3]) + (arSS_B[4,2] * arMPC_Lambda[2,4]) + (arSS_B[5,2] * arMPC_Lambda[2,5]) + (arSS_B[6,2] * arMPC_Lambda[2,6]) + (arSS_B[7,2] * arMPC_Lambda[2,7]) + (arSS_B[8,2] * arMPC_Lambda[2,8]);
arMPC_U_Hor[1,2] := arMPC_U_Hor[1,2] - (rMPC_StepAlpha * arMPC_GradU[1,2]);
arMPC_U_Hor[1,2] := MAX(-100.0, MIN(100.0, arMPC_U_Hor[1,2])); (* Clamp valve 2 [%] *)
arMPC_GradU[1,3] := 2.0 * arMPC_R[3] * (arMPC_U_Hor[1,3] - arMPC_U_Ref[3]) + (arSS_B[1,3] * arMPC_Lambda[2,1]) + (arSS_B[2,3] * arMPC_Lambda[2,2]) + (arSS_B[3,3] * arMPC_Lambda[2,3]) + (arSS_B[4,3] * arMPC_Lambda[2,4]) + (arSS_B[5,3] * arMPC_Lambda[2,5]) + (arSS_B[6,3] * arMPC_Lambda[2,6]) + (arSS_B[7,3] * arMPC_Lambda[2,7]) + (arSS_B[8,3] * arMPC_Lambda[2,8]);
arMPC_U_Hor[1,3] := arMPC_U_Hor[1,3] - (rMPC_StepAlpha * arMPC_GradU[1,3]);
arMPC_U_Hor[1,3] := MAX(-100.0, MIN(100.0, arMPC_U_Hor[1,3])); (* Clamp valve 3 [%] *)
arMPC_GradU[1,4] := 2.0 * arMPC_R[4] * (arMPC_U_Hor[1,4] - arMPC_U_Ref[4]) + (arSS_B[1,4] * arMPC_Lambda[2,1]) + (arSS_B[2,4] * arMPC_Lambda[2,2]) + (arSS_B[3,4] * arMPC_Lambda[2,3]) + (arSS_B[4,4] * arMPC_Lambda[2,4]) + (arSS_B[5,4] * arMPC_Lambda[2,5]) + (arSS_B[6,4] * arMPC_Lambda[2,6]) + (arSS_B[7,4] * arMPC_Lambda[2,7]) + (arSS_B[8,4] * arMPC_Lambda[2,8]);
arMPC_U_Hor[1,4] := arMPC_U_Hor[1,4] - (rMPC_StepAlpha * arMPC_GradU[1,4]);
arMPC_U_Hor[1,4] := MAX(-1.0, MIN(1.0, arMPC_U_Hor[1,4])); (* Clamp OLTC norm [-] *)

(* Sweep 2 Backward Adjoint & PGD Step k=0 *)
arMPC_Lambda[0,1] := 2.0 * arMPC_Q[1] * (arMPC_X_Hor[0,1] - arMPC_X_Ref[1]) + (arSS_A[1,1] * arMPC_Lambda[1,1]) + (arSS_A[2,1] * arMPC_Lambda[1,2]) + (arSS_A[3,1] * arMPC_Lambda[1,3]) + (arSS_A[4,1] * arMPC_Lambda[1,4]) + (arSS_A[5,1] * arMPC_Lambda[1,5]) + (arSS_A[6,1] * arMPC_Lambda[1,6]) + (arSS_A[7,1] * arMPC_Lambda[1,7]) + (arSS_A[8,1] * arMPC_Lambda[1,8]);
arMPC_Lambda[0,2] := 2.0 * arMPC_Q[2] * (arMPC_X_Hor[0,2] - arMPC_X_Ref[2]) + (arSS_A[1,2] * arMPC_Lambda[1,1]) + (arSS_A[2,2] * arMPC_Lambda[1,2]) + (arSS_A[3,2] * arMPC_Lambda[1,3]) + (arSS_A[4,2] * arMPC_Lambda[1,4]) + (arSS_A[5,2] * arMPC_Lambda[1,5]) + (arSS_A[6,2] * arMPC_Lambda[1,6]) + (arSS_A[7,2] * arMPC_Lambda[1,7]) + (arSS_A[8,2] * arMPC_Lambda[1,8]);
arMPC_Lambda[0,3] := 2.0 * arMPC_Q[3] * (arMPC_X_Hor[0,3] - arMPC_X_Ref[3]) + (arSS_A[1,3] * arMPC_Lambda[1,1]) + (arSS_A[2,3] * arMPC_Lambda[1,2]) + (arSS_A[3,3] * arMPC_Lambda[1,3]) + (arSS_A[4,3] * arMPC_Lambda[1,4]) + (arSS_A[5,3] * arMPC_Lambda[1,5]) + (arSS_A[6,3] * arMPC_Lambda[1,6]) + (arSS_A[7,3] * arMPC_Lambda[1,7]) + (arSS_A[8,3] * arMPC_Lambda[1,8]);
arMPC_Lambda[0,4] := 2.0 * arMPC_Q[4] * (arMPC_X_Hor[0,4] - arMPC_X_Ref[4]) + (arSS_A[1,4] * arMPC_Lambda[1,1]) + (arSS_A[2,4] * arMPC_Lambda[1,2]) + (arSS_A[3,4] * arMPC_Lambda[1,3]) + (arSS_A[4,4] * arMPC_Lambda[1,4]) + (arSS_A[5,4] * arMPC_Lambda[1,5]) + (arSS_A[6,4] * arMPC_Lambda[1,6]) + (arSS_A[7,4] * arMPC_Lambda[1,7]) + (arSS_A[8,4] * arMPC_Lambda[1,8]);
arMPC_Lambda[0,5] := 2.0 * arMPC_Q[5] * (arMPC_X_Hor[0,5] - arMPC_X_Ref[5]) + (arSS_A[1,5] * arMPC_Lambda[1,1]) + (arSS_A[2,5] * arMPC_Lambda[1,2]) + (arSS_A[3,5] * arMPC_Lambda[1,3]) + (arSS_A[4,5] * arMPC_Lambda[1,4]) + (arSS_A[5,5] * arMPC_Lambda[1,5]) + (arSS_A[6,5] * arMPC_Lambda[1,6]) + (arSS_A[7,5] * arMPC_Lambda[1,7]) + (arSS_A[8,5] * arMPC_Lambda[1,8]);
arMPC_Lambda[0,6] := 2.0 * arMPC_Q[6] * (arMPC_X_Hor[0,6] - arMPC_X_Ref[6]) + (arSS_A[1,6] * arMPC_Lambda[1,1]) + (arSS_A[2,6] * arMPC_Lambda[1,2]) + (arSS_A[3,6] * arMPC_Lambda[1,3]) + (arSS_A[4,6] * arMPC_Lambda[1,4]) + (arSS_A[5,6] * arMPC_Lambda[1,5]) + (arSS_A[6,6] * arMPC_Lambda[1,6]) + (arSS_A[7,6] * arMPC_Lambda[1,7]) + (arSS_A[8,6] * arMPC_Lambda[1,8]);
arMPC_Lambda[0,7] := 2.0 * arMPC_Q[7] * (arMPC_X_Hor[0,7] - arMPC_X_Ref[7]) + (arSS_A[1,7] * arMPC_Lambda[1,1]) + (arSS_A[2,7] * arMPC_Lambda[1,2]) + (arSS_A[3,7] * arMPC_Lambda[1,3]) + (arSS_A[4,7] * arMPC_Lambda[1,4]) + (arSS_A[5,7] * arMPC_Lambda[1,5]) + (arSS_A[6,7] * arMPC_Lambda[1,6]) + (arSS_A[7,7] * arMPC_Lambda[1,7]) + (arSS_A[8,7] * arMPC_Lambda[1,8]);
arMPC_Lambda[0,8] := 2.0 * arMPC_Q[8] * (arMPC_X_Hor[0,8] - arMPC_X_Ref[8]) + (arSS_A[1,8] * arMPC_Lambda[1,1]) + (arSS_A[2,8] * arMPC_Lambda[1,2]) + (arSS_A[3,8] * arMPC_Lambda[1,3]) + (arSS_A[4,8] * arMPC_Lambda[1,4]) + (arSS_A[5,8] * arMPC_Lambda[1,5]) + (arSS_A[6,8] * arMPC_Lambda[1,6]) + (arSS_A[7,8] * arMPC_Lambda[1,7]) + (arSS_A[8,8] * arMPC_Lambda[1,8]);
arMPC_GradU[0,1] := 2.0 * arMPC_R[1] * (arMPC_U_Hor[0,1] - arMPC_U_Ref[1]) + (arSS_B[1,1] * arMPC_Lambda[1,1]) + (arSS_B[2,1] * arMPC_Lambda[1,2]) + (arSS_B[3,1] * arMPC_Lambda[1,3]) + (arSS_B[4,1] * arMPC_Lambda[1,4]) + (arSS_B[5,1] * arMPC_Lambda[1,5]) + (arSS_B[6,1] * arMPC_Lambda[1,6]) + (arSS_B[7,1] * arMPC_Lambda[1,7]) + (arSS_B[8,1] * arMPC_Lambda[1,8]);
arMPC_U_Hor[0,1] := arMPC_U_Hor[0,1] - (rMPC_StepAlpha * arMPC_GradU[0,1]);
arMPC_U_Hor[0,1] := MAX(-100.0, MIN(100.0, arMPC_U_Hor[0,1])); (* Clamp valve 1 [%] *)
arMPC_GradU[0,2] := 2.0 * arMPC_R[2] * (arMPC_U_Hor[0,2] - arMPC_U_Ref[2]) + (arSS_B[1,2] * arMPC_Lambda[1,1]) + (arSS_B[2,2] * arMPC_Lambda[1,2]) + (arSS_B[3,2] * arMPC_Lambda[1,3]) + (arSS_B[4,2] * arMPC_Lambda[1,4]) + (arSS_B[5,2] * arMPC_Lambda[1,5]) + (arSS_B[6,2] * arMPC_Lambda[1,6]) + (arSS_B[7,2] * arMPC_Lambda[1,7]) + (arSS_B[8,2] * arMPC_Lambda[1,8]);
arMPC_U_Hor[0,2] := arMPC_U_Hor[0,2] - (rMPC_StepAlpha * arMPC_GradU[0,2]);
arMPC_U_Hor[0,2] := MAX(-100.0, MIN(100.0, arMPC_U_Hor[0,2])); (* Clamp valve 2 [%] *)
arMPC_GradU[0,3] := 2.0 * arMPC_R[3] * (arMPC_U_Hor[0,3] - arMPC_U_Ref[3]) + (arSS_B[1,3] * arMPC_Lambda[1,1]) + (arSS_B[2,3] * arMPC_Lambda[1,2]) + (arSS_B[3,3] * arMPC_Lambda[1,3]) + (arSS_B[4,3] * arMPC_Lambda[1,4]) + (arSS_B[5,3] * arMPC_Lambda[1,5]) + (arSS_B[6,3] * arMPC_Lambda[1,6]) + (arSS_B[7,3] * arMPC_Lambda[1,7]) + (arSS_B[8,3] * arMPC_Lambda[1,8]);
arMPC_U_Hor[0,3] := arMPC_U_Hor[0,3] - (rMPC_StepAlpha * arMPC_GradU[0,3]);
arMPC_U_Hor[0,3] := MAX(-100.0, MIN(100.0, arMPC_U_Hor[0,3])); (* Clamp valve 3 [%] *)
arMPC_GradU[0,4] := 2.0 * arMPC_R[4] * (arMPC_U_Hor[0,4] - arMPC_U_Ref[4]) + (arSS_B[1,4] * arMPC_Lambda[1,1]) + (arSS_B[2,4] * arMPC_Lambda[1,2]) + (arSS_B[3,4] * arMPC_Lambda[1,3]) + (arSS_B[4,4] * arMPC_Lambda[1,4]) + (arSS_B[5,4] * arMPC_Lambda[1,5]) + (arSS_B[6,4] * arMPC_Lambda[1,6]) + (arSS_B[7,4] * arMPC_Lambda[1,7]) + (arSS_B[8,4] * arMPC_Lambda[1,8]);
arMPC_U_Hor[0,4] := arMPC_U_Hor[0,4] - (rMPC_StepAlpha * arMPC_GradU[0,4]);
arMPC_U_Hor[0,4] := MAX(-1.0, MIN(1.0, arMPC_U_Hor[0,4])); (* Clamp OLTC norm [-] *)

(* --- 3.2.3: UNROLLED N=8 MPC PROJECTED GRADIENT DESCENT SWEEP #3 --- *)
(* Sweep 3 Forward Prediction Step k=0 -> k+1=1 *)
arMPC_X_Hor[1,1] := (arSS_A[1,1] * arMPC_X_Hor[0,1]) + (arSS_A[1,2] * arMPC_X_Hor[0,2]) + (arSS_A[1,3] * arMPC_X_Hor[0,3]) + (arSS_A[1,4] * arMPC_X_Hor[0,4]) + (arSS_A[1,5] * arMPC_X_Hor[0,5]) + (arSS_A[1,6] * arMPC_X_Hor[0,6]) + (arSS_A[1,7] * arMPC_X_Hor[0,7]) + (arSS_A[1,8] * arMPC_X_Hor[0,8]) + (arSS_B[1,1] * arMPC_U_Hor[0,1]) + (arSS_B[1,2] * arMPC_U_Hor[0,2]) + (arSS_B[1,3] * arMPC_U_Hor[0,3]) + (arSS_B[1,4] * arMPC_U_Hor[0,4]);
arMPC_X_Hor[1,2] := (arSS_A[2,1] * arMPC_X_Hor[0,1]) + (arSS_A[2,2] * arMPC_X_Hor[0,2]) + (arSS_A[2,3] * arMPC_X_Hor[0,3]) + (arSS_A[2,4] * arMPC_X_Hor[0,4]) + (arSS_A[2,5] * arMPC_X_Hor[0,5]) + (arSS_A[2,6] * arMPC_X_Hor[0,6]) + (arSS_A[2,7] * arMPC_X_Hor[0,7]) + (arSS_A[2,8] * arMPC_X_Hor[0,8]) + (arSS_B[2,1] * arMPC_U_Hor[0,1]) + (arSS_B[2,2] * arMPC_U_Hor[0,2]) + (arSS_B[2,3] * arMPC_U_Hor[0,3]) + (arSS_B[2,4] * arMPC_U_Hor[0,4]);
arMPC_X_Hor[1,3] := (arSS_A[3,1] * arMPC_X_Hor[0,1]) + (arSS_A[3,2] * arMPC_X_Hor[0,2]) + (arSS_A[3,3] * arMPC_X_Hor[0,3]) + (arSS_A[3,4] * arMPC_X_Hor[0,4]) + (arSS_A[3,5] * arMPC_X_Hor[0,5]) + (arSS_A[3,6] * arMPC_X_Hor[0,6]) + (arSS_A[3,7] * arMPC_X_Hor[0,7]) + (arSS_A[3,8] * arMPC_X_Hor[0,8]) + (arSS_B[3,1] * arMPC_U_Hor[0,1]) + (arSS_B[3,2] * arMPC_U_Hor[0,2]) + (arSS_B[3,3] * arMPC_U_Hor[0,3]) + (arSS_B[3,4] * arMPC_U_Hor[0,4]);
arMPC_X_Hor[1,4] := (arSS_A[4,1] * arMPC_X_Hor[0,1]) + (arSS_A[4,2] * arMPC_X_Hor[0,2]) + (arSS_A[4,3] * arMPC_X_Hor[0,3]) + (arSS_A[4,4] * arMPC_X_Hor[0,4]) + (arSS_A[4,5] * arMPC_X_Hor[0,5]) + (arSS_A[4,6] * arMPC_X_Hor[0,6]) + (arSS_A[4,7] * arMPC_X_Hor[0,7]) + (arSS_A[4,8] * arMPC_X_Hor[0,8]) + (arSS_B[4,1] * arMPC_U_Hor[0,1]) + (arSS_B[4,2] * arMPC_U_Hor[0,2]) + (arSS_B[4,3] * arMPC_U_Hor[0,3]) + (arSS_B[4,4] * arMPC_U_Hor[0,4]);
arMPC_X_Hor[1,5] := (arSS_A[5,1] * arMPC_X_Hor[0,1]) + (arSS_A[5,2] * arMPC_X_Hor[0,2]) + (arSS_A[5,3] * arMPC_X_Hor[0,3]) + (arSS_A[5,4] * arMPC_X_Hor[0,4]) + (arSS_A[5,5] * arMPC_X_Hor[0,5]) + (arSS_A[5,6] * arMPC_X_Hor[0,6]) + (arSS_A[5,7] * arMPC_X_Hor[0,7]) + (arSS_A[5,8] * arMPC_X_Hor[0,8]) + (arSS_B[5,1] * arMPC_U_Hor[0,1]) + (arSS_B[5,2] * arMPC_U_Hor[0,2]) + (arSS_B[5,3] * arMPC_U_Hor[0,3]) + (arSS_B[5,4] * arMPC_U_Hor[0,4]);
arMPC_X_Hor[1,6] := (arSS_A[6,1] * arMPC_X_Hor[0,1]) + (arSS_A[6,2] * arMPC_X_Hor[0,2]) + (arSS_A[6,3] * arMPC_X_Hor[0,3]) + (arSS_A[6,4] * arMPC_X_Hor[0,4]) + (arSS_A[6,5] * arMPC_X_Hor[0,5]) + (arSS_A[6,6] * arMPC_X_Hor[0,6]) + (arSS_A[6,7] * arMPC_X_Hor[0,7]) + (arSS_A[6,8] * arMPC_X_Hor[0,8]) + (arSS_B[6,1] * arMPC_U_Hor[0,1]) + (arSS_B[6,2] * arMPC_U_Hor[0,2]) + (arSS_B[6,3] * arMPC_U_Hor[0,3]) + (arSS_B[6,4] * arMPC_U_Hor[0,4]);
arMPC_X_Hor[1,7] := (arSS_A[7,1] * arMPC_X_Hor[0,1]) + (arSS_A[7,2] * arMPC_X_Hor[0,2]) + (arSS_A[7,3] * arMPC_X_Hor[0,3]) + (arSS_A[7,4] * arMPC_X_Hor[0,4]) + (arSS_A[7,5] * arMPC_X_Hor[0,5]) + (arSS_A[7,6] * arMPC_X_Hor[0,6]) + (arSS_A[7,7] * arMPC_X_Hor[0,7]) + (arSS_A[7,8] * arMPC_X_Hor[0,8]) + (arSS_B[7,1] * arMPC_U_Hor[0,1]) + (arSS_B[7,2] * arMPC_U_Hor[0,2]) + (arSS_B[7,3] * arMPC_U_Hor[0,3]) + (arSS_B[7,4] * arMPC_U_Hor[0,4]);
arMPC_X_Hor[1,8] := (arSS_A[8,1] * arMPC_X_Hor[0,1]) + (arSS_A[8,2] * arMPC_X_Hor[0,2]) + (arSS_A[8,3] * arMPC_X_Hor[0,3]) + (arSS_A[8,4] * arMPC_X_Hor[0,4]) + (arSS_A[8,5] * arMPC_X_Hor[0,5]) + (arSS_A[8,6] * arMPC_X_Hor[0,6]) + (arSS_A[8,7] * arMPC_X_Hor[0,7]) + (arSS_A[8,8] * arMPC_X_Hor[0,8]) + (arSS_B[8,1] * arMPC_U_Hor[0,1]) + (arSS_B[8,2] * arMPC_U_Hor[0,2]) + (arSS_B[8,3] * arMPC_U_Hor[0,3]) + (arSS_B[8,4] * arMPC_U_Hor[0,4]);
(* Sweep 3 Forward Prediction Step k=1 -> k+1=2 *)
arMPC_X_Hor[2,1] := (arSS_A[1,1] * arMPC_X_Hor[1,1]) + (arSS_A[1,2] * arMPC_X_Hor[1,2]) + (arSS_A[1,3] * arMPC_X_Hor[1,3]) + (arSS_A[1,4] * arMPC_X_Hor[1,4]) + (arSS_A[1,5] * arMPC_X_Hor[1,5]) + (arSS_A[1,6] * arMPC_X_Hor[1,6]) + (arSS_A[1,7] * arMPC_X_Hor[1,7]) + (arSS_A[1,8] * arMPC_X_Hor[1,8]) + (arSS_B[1,1] * arMPC_U_Hor[1,1]) + (arSS_B[1,2] * arMPC_U_Hor[1,2]) + (arSS_B[1,3] * arMPC_U_Hor[1,3]) + (arSS_B[1,4] * arMPC_U_Hor[1,4]);
arMPC_X_Hor[2,2] := (arSS_A[2,1] * arMPC_X_Hor[1,1]) + (arSS_A[2,2] * arMPC_X_Hor[1,2]) + (arSS_A[2,3] * arMPC_X_Hor[1,3]) + (arSS_A[2,4] * arMPC_X_Hor[1,4]) + (arSS_A[2,5] * arMPC_X_Hor[1,5]) + (arSS_A[2,6] * arMPC_X_Hor[1,6]) + (arSS_A[2,7] * arMPC_X_Hor[1,7]) + (arSS_A[2,8] * arMPC_X_Hor[1,8]) + (arSS_B[2,1] * arMPC_U_Hor[1,1]) + (arSS_B[2,2] * arMPC_U_Hor[1,2]) + (arSS_B[2,3] * arMPC_U_Hor[1,3]) + (arSS_B[2,4] * arMPC_U_Hor[1,4]);
arMPC_X_Hor[2,3] := (arSS_A[3,1] * arMPC_X_Hor[1,1]) + (arSS_A[3,2] * arMPC_X_Hor[1,2]) + (arSS_A[3,3] * arMPC_X_Hor[1,3]) + (arSS_A[3,4] * arMPC_X_Hor[1,4]) + (arSS_A[3,5] * arMPC_X_Hor[1,5]) + (arSS_A[3,6] * arMPC_X_Hor[1,6]) + (arSS_A[3,7] * arMPC_X_Hor[1,7]) + (arSS_A[3,8] * arMPC_X_Hor[1,8]) + (arSS_B[3,1] * arMPC_U_Hor[1,1]) + (arSS_B[3,2] * arMPC_U_Hor[1,2]) + (arSS_B[3,3] * arMPC_U_Hor[1,3]) + (arSS_B[3,4] * arMPC_U_Hor[1,4]);
arMPC_X_Hor[2,4] := (arSS_A[4,1] * arMPC_X_Hor[1,1]) + (arSS_A[4,2] * arMPC_X_Hor[1,2]) + (arSS_A[4,3] * arMPC_X_Hor[1,3]) + (arSS_A[4,4] * arMPC_X_Hor[1,4]) + (arSS_A[4,5] * arMPC_X_Hor[1,5]) + (arSS_A[4,6] * arMPC_X_Hor[1,6]) + (arSS_A[4,7] * arMPC_X_Hor[1,7]) + (arSS_A[4,8] * arMPC_X_Hor[1,8]) + (arSS_B[4,1] * arMPC_U_Hor[1,1]) + (arSS_B[4,2] * arMPC_U_Hor[1,2]) + (arSS_B[4,3] * arMPC_U_Hor[1,3]) + (arSS_B[4,4] * arMPC_U_Hor[1,4]);
arMPC_X_Hor[2,5] := (arSS_A[5,1] * arMPC_X_Hor[1,1]) + (arSS_A[5,2] * arMPC_X_Hor[1,2]) + (arSS_A[5,3] * arMPC_X_Hor[1,3]) + (arSS_A[5,4] * arMPC_X_Hor[1,4]) + (arSS_A[5,5] * arMPC_X_Hor[1,5]) + (arSS_A[5,6] * arMPC_X_Hor[1,6]) + (arSS_A[5,7] * arMPC_X_Hor[1,7]) + (arSS_A[5,8] * arMPC_X_Hor[1,8]) + (arSS_B[5,1] * arMPC_U_Hor[1,1]) + (arSS_B[5,2] * arMPC_U_Hor[1,2]) + (arSS_B[5,3] * arMPC_U_Hor[1,3]) + (arSS_B[5,4] * arMPC_U_Hor[1,4]);
arMPC_X_Hor[2,6] := (arSS_A[6,1] * arMPC_X_Hor[1,1]) + (arSS_A[6,2] * arMPC_X_Hor[1,2]) + (arSS_A[6,3] * arMPC_X_Hor[1,3]) + (arSS_A[6,4] * arMPC_X_Hor[1,4]) + (arSS_A[6,5] * arMPC_X_Hor[1,5]) + (arSS_A[6,6] * arMPC_X_Hor[1,6]) + (arSS_A[6,7] * arMPC_X_Hor[1,7]) + (arSS_A[6,8] * arMPC_X_Hor[1,8]) + (arSS_B[6,1] * arMPC_U_Hor[1,1]) + (arSS_B[6,2] * arMPC_U_Hor[1,2]) + (arSS_B[6,3] * arMPC_U_Hor[1,3]) + (arSS_B[6,4] * arMPC_U_Hor[1,4]);
arMPC_X_Hor[2,7] := (arSS_A[7,1] * arMPC_X_Hor[1,1]) + (arSS_A[7,2] * arMPC_X_Hor[1,2]) + (arSS_A[7,3] * arMPC_X_Hor[1,3]) + (arSS_A[7,4] * arMPC_X_Hor[1,4]) + (arSS_A[7,5] * arMPC_X_Hor[1,5]) + (arSS_A[7,6] * arMPC_X_Hor[1,6]) + (arSS_A[7,7] * arMPC_X_Hor[1,7]) + (arSS_A[7,8] * arMPC_X_Hor[1,8]) + (arSS_B[7,1] * arMPC_U_Hor[1,1]) + (arSS_B[7,2] * arMPC_U_Hor[1,2]) + (arSS_B[7,3] * arMPC_U_Hor[1,3]) + (arSS_B[7,4] * arMPC_U_Hor[1,4]);
arMPC_X_Hor[2,8] := (arSS_A[8,1] * arMPC_X_Hor[1,1]) + (arSS_A[8,2] * arMPC_X_Hor[1,2]) + (arSS_A[8,3] * arMPC_X_Hor[1,3]) + (arSS_A[8,4] * arMPC_X_Hor[1,4]) + (arSS_A[8,5] * arMPC_X_Hor[1,5]) + (arSS_A[8,6] * arMPC_X_Hor[1,6]) + (arSS_A[8,7] * arMPC_X_Hor[1,7]) + (arSS_A[8,8] * arMPC_X_Hor[1,8]) + (arSS_B[8,1] * arMPC_U_Hor[1,1]) + (arSS_B[8,2] * arMPC_U_Hor[1,2]) + (arSS_B[8,3] * arMPC_U_Hor[1,3]) + (arSS_B[8,4] * arMPC_U_Hor[1,4]);
(* Sweep 3 Forward Prediction Step k=2 -> k+1=3 *)
arMPC_X_Hor[3,1] := (arSS_A[1,1] * arMPC_X_Hor[2,1]) + (arSS_A[1,2] * arMPC_X_Hor[2,2]) + (arSS_A[1,3] * arMPC_X_Hor[2,3]) + (arSS_A[1,4] * arMPC_X_Hor[2,4]) + (arSS_A[1,5] * arMPC_X_Hor[2,5]) + (arSS_A[1,6] * arMPC_X_Hor[2,6]) + (arSS_A[1,7] * arMPC_X_Hor[2,7]) + (arSS_A[1,8] * arMPC_X_Hor[2,8]) + (arSS_B[1,1] * arMPC_U_Hor[2,1]) + (arSS_B[1,2] * arMPC_U_Hor[2,2]) + (arSS_B[1,3] * arMPC_U_Hor[2,3]) + (arSS_B[1,4] * arMPC_U_Hor[2,4]);
arMPC_X_Hor[3,2] := (arSS_A[2,1] * arMPC_X_Hor[2,1]) + (arSS_A[2,2] * arMPC_X_Hor[2,2]) + (arSS_A[2,3] * arMPC_X_Hor[2,3]) + (arSS_A[2,4] * arMPC_X_Hor[2,4]) + (arSS_A[2,5] * arMPC_X_Hor[2,5]) + (arSS_A[2,6] * arMPC_X_Hor[2,6]) + (arSS_A[2,7] * arMPC_X_Hor[2,7]) + (arSS_A[2,8] * arMPC_X_Hor[2,8]) + (arSS_B[2,1] * arMPC_U_Hor[2,1]) + (arSS_B[2,2] * arMPC_U_Hor[2,2]) + (arSS_B[2,3] * arMPC_U_Hor[2,3]) + (arSS_B[2,4] * arMPC_U_Hor[2,4]);
arMPC_X_Hor[3,3] := (arSS_A[3,1] * arMPC_X_Hor[2,1]) + (arSS_A[3,2] * arMPC_X_Hor[2,2]) + (arSS_A[3,3] * arMPC_X_Hor[2,3]) + (arSS_A[3,4] * arMPC_X_Hor[2,4]) + (arSS_A[3,5] * arMPC_X_Hor[2,5]) + (arSS_A[3,6] * arMPC_X_Hor[2,6]) + (arSS_A[3,7] * arMPC_X_Hor[2,7]) + (arSS_A[3,8] * arMPC_X_Hor[2,8]) + (arSS_B[3,1] * arMPC_U_Hor[2,1]) + (arSS_B[3,2] * arMPC_U_Hor[2,2]) + (arSS_B[3,3] * arMPC_U_Hor[2,3]) + (arSS_B[3,4] * arMPC_U_Hor[2,4]);
arMPC_X_Hor[3,4] := (arSS_A[4,1] * arMPC_X_Hor[2,1]) + (arSS_A[4,2] * arMPC_X_Hor[2,2]) + (arSS_A[4,3] * arMPC_X_Hor[2,3]) + (arSS_A[4,4] * arMPC_X_Hor[2,4]) + (arSS_A[4,5] * arMPC_X_Hor[2,5]) + (arSS_A[4,6] * arMPC_X_Hor[2,6]) + (arSS_A[4,7] * arMPC_X_Hor[2,7]) + (arSS_A[4,8] * arMPC_X_Hor[2,8]) + (arSS_B[4,1] * arMPC_U_Hor[2,1]) + (arSS_B[4,2] * arMPC_U_Hor[2,2]) + (arSS_B[4,3] * arMPC_U_Hor[2,3]) + (arSS_B[4,4] * arMPC_U_Hor[2,4]);
arMPC_X_Hor[3,5] := (arSS_A[5,1] * arMPC_X_Hor[2,1]) + (arSS_A[5,2] * arMPC_X_Hor[2,2]) + (arSS_A[5,3] * arMPC_X_Hor[2,3]) + (arSS_A[5,4] * arMPC_X_Hor[2,4]) + (arSS_A[5,5] * arMPC_X_Hor[2,5]) + (arSS_A[5,6] * arMPC_X_Hor[2,6]) + (arSS_A[5,7] * arMPC_X_Hor[2,7]) + (arSS_A[5,8] * arMPC_X_Hor[2,8]) + (arSS_B[5,1] * arMPC_U_Hor[2,1]) + (arSS_B[5,2] * arMPC_U_Hor[2,2]) + (arSS_B[5,3] * arMPC_U_Hor[2,3]) + (arSS_B[5,4] * arMPC_U_Hor[2,4]);
arMPC_X_Hor[3,6] := (arSS_A[6,1] * arMPC_X_Hor[2,1]) + (arSS_A[6,2] * arMPC_X_Hor[2,2]) + (arSS_A[6,3] * arMPC_X_Hor[2,3]) + (arSS_A[6,4] * arMPC_X_Hor[2,4]) + (arSS_A[6,5] * arMPC_X_Hor[2,5]) + (arSS_A[6,6] * arMPC_X_Hor[2,6]) + (arSS_A[6,7] * arMPC_X_Hor[2,7]) + (arSS_A[6,8] * arMPC_X_Hor[2,8]) + (arSS_B[6,1] * arMPC_U_Hor[2,1]) + (arSS_B[6,2] * arMPC_U_Hor[2,2]) + (arSS_B[6,3] * arMPC_U_Hor[2,3]) + (arSS_B[6,4] * arMPC_U_Hor[2,4]);
arMPC_X_Hor[3,7] := (arSS_A[7,1] * arMPC_X_Hor[2,1]) + (arSS_A[7,2] * arMPC_X_Hor[2,2]) + (arSS_A[7,3] * arMPC_X_Hor[2,3]) + (arSS_A[7,4] * arMPC_X_Hor[2,4]) + (arSS_A[7,5] * arMPC_X_Hor[2,5]) + (arSS_A[7,6] * arMPC_X_Hor[2,6]) + (arSS_A[7,7] * arMPC_X_Hor[2,7]) + (arSS_A[7,8] * arMPC_X_Hor[2,8]) + (arSS_B[7,1] * arMPC_U_Hor[2,1]) + (arSS_B[7,2] * arMPC_U_Hor[2,2]) + (arSS_B[7,3] * arMPC_U_Hor[2,3]) + (arSS_B[7,4] * arMPC_U_Hor[2,4]);
arMPC_X_Hor[3,8] := (arSS_A[8,1] * arMPC_X_Hor[2,1]) + (arSS_A[8,2] * arMPC_X_Hor[2,2]) + (arSS_A[8,3] * arMPC_X_Hor[2,3]) + (arSS_A[8,4] * arMPC_X_Hor[2,4]) + (arSS_A[8,5] * arMPC_X_Hor[2,5]) + (arSS_A[8,6] * arMPC_X_Hor[2,6]) + (arSS_A[8,7] * arMPC_X_Hor[2,7]) + (arSS_A[8,8] * arMPC_X_Hor[2,8]) + (arSS_B[8,1] * arMPC_U_Hor[2,1]) + (arSS_B[8,2] * arMPC_U_Hor[2,2]) + (arSS_B[8,3] * arMPC_U_Hor[2,3]) + (arSS_B[8,4] * arMPC_U_Hor[2,4]);
(* Sweep 3 Forward Prediction Step k=3 -> k+1=4 *)
arMPC_X_Hor[4,1] := (arSS_A[1,1] * arMPC_X_Hor[3,1]) + (arSS_A[1,2] * arMPC_X_Hor[3,2]) + (arSS_A[1,3] * arMPC_X_Hor[3,3]) + (arSS_A[1,4] * arMPC_X_Hor[3,4]) + (arSS_A[1,5] * arMPC_X_Hor[3,5]) + (arSS_A[1,6] * arMPC_X_Hor[3,6]) + (arSS_A[1,7] * arMPC_X_Hor[3,7]) + (arSS_A[1,8] * arMPC_X_Hor[3,8]) + (arSS_B[1,1] * arMPC_U_Hor[3,1]) + (arSS_B[1,2] * arMPC_U_Hor[3,2]) + (arSS_B[1,3] * arMPC_U_Hor[3,3]) + (arSS_B[1,4] * arMPC_U_Hor[3,4]);
arMPC_X_Hor[4,2] := (arSS_A[2,1] * arMPC_X_Hor[3,1]) + (arSS_A[2,2] * arMPC_X_Hor[3,2]) + (arSS_A[2,3] * arMPC_X_Hor[3,3]) + (arSS_A[2,4] * arMPC_X_Hor[3,4]) + (arSS_A[2,5] * arMPC_X_Hor[3,5]) + (arSS_A[2,6] * arMPC_X_Hor[3,6]) + (arSS_A[2,7] * arMPC_X_Hor[3,7]) + (arSS_A[2,8] * arMPC_X_Hor[3,8]) + (arSS_B[2,1] * arMPC_U_Hor[3,1]) + (arSS_B[2,2] * arMPC_U_Hor[3,2]) + (arSS_B[2,3] * arMPC_U_Hor[3,3]) + (arSS_B[2,4] * arMPC_U_Hor[3,4]);
arMPC_X_Hor[4,3] := (arSS_A[3,1] * arMPC_X_Hor[3,1]) + (arSS_A[3,2] * arMPC_X_Hor[3,2]) + (arSS_A[3,3] * arMPC_X_Hor[3,3]) + (arSS_A[3,4] * arMPC_X_Hor[3,4]) + (arSS_A[3,5] * arMPC_X_Hor[3,5]) + (arSS_A[3,6] * arMPC_X_Hor[3,6]) + (arSS_A[3,7] * arMPC_X_Hor[3,7]) + (arSS_A[3,8] * arMPC_X_Hor[3,8]) + (arSS_B[3,1] * arMPC_U_Hor[3,1]) + (arSS_B[3,2] * arMPC_U_Hor[3,2]) + (arSS_B[3,3] * arMPC_U_Hor[3,3]) + (arSS_B[3,4] * arMPC_U_Hor[3,4]);
arMPC_X_Hor[4,4] := (arSS_A[4,1] * arMPC_X_Hor[3,1]) + (arSS_A[4,2] * arMPC_X_Hor[3,2]) + (arSS_A[4,3] * arMPC_X_Hor[3,3]) + (arSS_A[4,4] * arMPC_X_Hor[3,4]) + (arSS_A[4,5] * arMPC_X_Hor[3,5]) + (arSS_A[4,6] * arMPC_X_Hor[3,6]) + (arSS_A[4,7] * arMPC_X_Hor[3,7]) + (arSS_A[4,8] * arMPC_X_Hor[3,8]) + (arSS_B[4,1] * arMPC_U_Hor[3,1]) + (arSS_B[4,2] * arMPC_U_Hor[3,2]) + (arSS_B[4,3] * arMPC_U_Hor[3,3]) + (arSS_B[4,4] * arMPC_U_Hor[3,4]);
arMPC_X_Hor[4,5] := (arSS_A[5,1] * arMPC_X_Hor[3,1]) + (arSS_A[5,2] * arMPC_X_Hor[3,2]) + (arSS_A[5,3] * arMPC_X_Hor[3,3]) + (arSS_A[5,4] * arMPC_X_Hor[3,4]) + (arSS_A[5,5] * arMPC_X_Hor[3,5]) + (arSS_A[5,6] * arMPC_X_Hor[3,6]) + (arSS_A[5,7] * arMPC_X_Hor[3,7]) + (arSS_A[5,8] * arMPC_X_Hor[3,8]) + (arSS_B[5,1] * arMPC_U_Hor[3,1]) + (arSS_B[5,2] * arMPC_U_Hor[3,2]) + (arSS_B[5,3] * arMPC_U_Hor[3,3]) + (arSS_B[5,4] * arMPC_U_Hor[3,4]);
arMPC_X_Hor[4,6] := (arSS_A[6,1] * arMPC_X_Hor[3,1]) + (arSS_A[6,2] * arMPC_X_Hor[3,2]) + (arSS_A[6,3] * arMPC_X_Hor[3,3]) + (arSS_A[6,4] * arMPC_X_Hor[3,4]) + (arSS_A[6,5] * arMPC_X_Hor[3,5]) + (arSS_A[6,6] * arMPC_X_Hor[3,6]) + (arSS_A[6,7] * arMPC_X_Hor[3,7]) + (arSS_A[6,8] * arMPC_X_Hor[3,8]) + (arSS_B[6,1] * arMPC_U_Hor[3,1]) + (arSS_B[6,2] * arMPC_U_Hor[3,2]) + (arSS_B[6,3] * arMPC_U_Hor[3,3]) + (arSS_B[6,4] * arMPC_U_Hor[3,4]);
arMPC_X_Hor[4,7] := (arSS_A[7,1] * arMPC_X_Hor[3,1]) + (arSS_A[7,2] * arMPC_X_Hor[3,2]) + (arSS_A[7,3] * arMPC_X_Hor[3,3]) + (arSS_A[7,4] * arMPC_X_Hor[3,4]) + (arSS_A[7,5] * arMPC_X_Hor[3,5]) + (arSS_A[7,6] * arMPC_X_Hor[3,6]) + (arSS_A[7,7] * arMPC_X_Hor[3,7]) + (arSS_A[7,8] * arMPC_X_Hor[3,8]) + (arSS_B[7,1] * arMPC_U_Hor[3,1]) + (arSS_B[7,2] * arMPC_U_Hor[3,2]) + (arSS_B[7,3] * arMPC_U_Hor[3,3]) + (arSS_B[7,4] * arMPC_U_Hor[3,4]);
arMPC_X_Hor[4,8] := (arSS_A[8,1] * arMPC_X_Hor[3,1]) + (arSS_A[8,2] * arMPC_X_Hor[3,2]) + (arSS_A[8,3] * arMPC_X_Hor[3,3]) + (arSS_A[8,4] * arMPC_X_Hor[3,4]) + (arSS_A[8,5] * arMPC_X_Hor[3,5]) + (arSS_A[8,6] * arMPC_X_Hor[3,6]) + (arSS_A[8,7] * arMPC_X_Hor[3,7]) + (arSS_A[8,8] * arMPC_X_Hor[3,8]) + (arSS_B[8,1] * arMPC_U_Hor[3,1]) + (arSS_B[8,2] * arMPC_U_Hor[3,2]) + (arSS_B[8,3] * arMPC_U_Hor[3,3]) + (arSS_B[8,4] * arMPC_U_Hor[3,4]);
(* Sweep 3 Forward Prediction Step k=4 -> k+1=5 *)
arMPC_X_Hor[5,1] := (arSS_A[1,1] * arMPC_X_Hor[4,1]) + (arSS_A[1,2] * arMPC_X_Hor[4,2]) + (arSS_A[1,3] * arMPC_X_Hor[4,3]) + (arSS_A[1,4] * arMPC_X_Hor[4,4]) + (arSS_A[1,5] * arMPC_X_Hor[4,5]) + (arSS_A[1,6] * arMPC_X_Hor[4,6]) + (arSS_A[1,7] * arMPC_X_Hor[4,7]) + (arSS_A[1,8] * arMPC_X_Hor[4,8]) + (arSS_B[1,1] * arMPC_U_Hor[4,1]) + (arSS_B[1,2] * arMPC_U_Hor[4,2]) + (arSS_B[1,3] * arMPC_U_Hor[4,3]) + (arSS_B[1,4] * arMPC_U_Hor[4,4]);
arMPC_X_Hor[5,2] := (arSS_A[2,1] * arMPC_X_Hor[4,1]) + (arSS_A[2,2] * arMPC_X_Hor[4,2]) + (arSS_A[2,3] * arMPC_X_Hor[4,3]) + (arSS_A[2,4] * arMPC_X_Hor[4,4]) + (arSS_A[2,5] * arMPC_X_Hor[4,5]) + (arSS_A[2,6] * arMPC_X_Hor[4,6]) + (arSS_A[2,7] * arMPC_X_Hor[4,7]) + (arSS_A[2,8] * arMPC_X_Hor[4,8]) + (arSS_B[2,1] * arMPC_U_Hor[4,1]) + (arSS_B[2,2] * arMPC_U_Hor[4,2]) + (arSS_B[2,3] * arMPC_U_Hor[4,3]) + (arSS_B[2,4] * arMPC_U_Hor[4,4]);
arMPC_X_Hor[5,3] := (arSS_A[3,1] * arMPC_X_Hor[4,1]) + (arSS_A[3,2] * arMPC_X_Hor[4,2]) + (arSS_A[3,3] * arMPC_X_Hor[4,3]) + (arSS_A[3,4] * arMPC_X_Hor[4,4]) + (arSS_A[3,5] * arMPC_X_Hor[4,5]) + (arSS_A[3,6] * arMPC_X_Hor[4,6]) + (arSS_A[3,7] * arMPC_X_Hor[4,7]) + (arSS_A[3,8] * arMPC_X_Hor[4,8]) + (arSS_B[3,1] * arMPC_U_Hor[4,1]) + (arSS_B[3,2] * arMPC_U_Hor[4,2]) + (arSS_B[3,3] * arMPC_U_Hor[4,3]) + (arSS_B[3,4] * arMPC_U_Hor[4,4]);
arMPC_X_Hor[5,4] := (arSS_A[4,1] * arMPC_X_Hor[4,1]) + (arSS_A[4,2] * arMPC_X_Hor[4,2]) + (arSS_A[4,3] * arMPC_X_Hor[4,3]) + (arSS_A[4,4] * arMPC_X_Hor[4,4]) + (arSS_A[4,5] * arMPC_X_Hor[4,5]) + (arSS_A[4,6] * arMPC_X_Hor[4,6]) + (arSS_A[4,7] * arMPC_X_Hor[4,7]) + (arSS_A[4,8] * arMPC_X_Hor[4,8]) + (arSS_B[4,1] * arMPC_U_Hor[4,1]) + (arSS_B[4,2] * arMPC_U_Hor[4,2]) + (arSS_B[4,3] * arMPC_U_Hor[4,3]) + (arSS_B[4,4] * arMPC_U_Hor[4,4]);
arMPC_X_Hor[5,5] := (arSS_A[5,1] * arMPC_X_Hor[4,1]) + (arSS_A[5,2] * arMPC_X_Hor[4,2]) + (arSS_A[5,3] * arMPC_X_Hor[4,3]) + (arSS_A[5,4] * arMPC_X_Hor[4,4]) + (arSS_A[5,5] * arMPC_X_Hor[4,5]) + (arSS_A[5,6] * arMPC_X_Hor[4,6]) + (arSS_A[5,7] * arMPC_X_Hor[4,7]) + (arSS_A[5,8] * arMPC_X_Hor[4,8]) + (arSS_B[5,1] * arMPC_U_Hor[4,1]) + (arSS_B[5,2] * arMPC_U_Hor[4,2]) + (arSS_B[5,3] * arMPC_U_Hor[4,3]) + (arSS_B[5,4] * arMPC_U_Hor[4,4]);
arMPC_X_Hor[5,6] := (arSS_A[6,1] * arMPC_X_Hor[4,1]) + (arSS_A[6,2] * arMPC_X_Hor[4,2]) + (arSS_A[6,3] * arMPC_X_Hor[4,3]) + (arSS_A[6,4] * arMPC_X_Hor[4,4]) + (arSS_A[6,5] * arMPC_X_Hor[4,5]) + (arSS_A[6,6] * arMPC_X_Hor[4,6]) + (arSS_A[6,7] * arMPC_X_Hor[4,7]) + (arSS_A[6,8] * arMPC_X_Hor[4,8]) + (arSS_B[6,1] * arMPC_U_Hor[4,1]) + (arSS_B[6,2] * arMPC_U_Hor[4,2]) + (arSS_B[6,3] * arMPC_U_Hor[4,3]) + (arSS_B[6,4] * arMPC_U_Hor[4,4]);
arMPC_X_Hor[5,7] := (arSS_A[7,1] * arMPC_X_Hor[4,1]) + (arSS_A[7,2] * arMPC_X_Hor[4,2]) + (arSS_A[7,3] * arMPC_X_Hor[4,3]) + (arSS_A[7,4] * arMPC_X_Hor[4,4]) + (arSS_A[7,5] * arMPC_X_Hor[4,5]) + (arSS_A[7,6] * arMPC_X_Hor[4,6]) + (arSS_A[7,7] * arMPC_X_Hor[4,7]) + (arSS_A[7,8] * arMPC_X_Hor[4,8]) + (arSS_B[7,1] * arMPC_U_Hor[4,1]) + (arSS_B[7,2] * arMPC_U_Hor[4,2]) + (arSS_B[7,3] * arMPC_U_Hor[4,3]) + (arSS_B[7,4] * arMPC_U_Hor[4,4]);
arMPC_X_Hor[5,8] := (arSS_A[8,1] * arMPC_X_Hor[4,1]) + (arSS_A[8,2] * arMPC_X_Hor[4,2]) + (arSS_A[8,3] * arMPC_X_Hor[4,3]) + (arSS_A[8,4] * arMPC_X_Hor[4,4]) + (arSS_A[8,5] * arMPC_X_Hor[4,5]) + (arSS_A[8,6] * arMPC_X_Hor[4,6]) + (arSS_A[8,7] * arMPC_X_Hor[4,7]) + (arSS_A[8,8] * arMPC_X_Hor[4,8]) + (arSS_B[8,1] * arMPC_U_Hor[4,1]) + (arSS_B[8,2] * arMPC_U_Hor[4,2]) + (arSS_B[8,3] * arMPC_U_Hor[4,3]) + (arSS_B[8,4] * arMPC_U_Hor[4,4]);
(* Sweep 3 Forward Prediction Step k=5 -> k+1=6 *)
arMPC_X_Hor[6,1] := (arSS_A[1,1] * arMPC_X_Hor[5,1]) + (arSS_A[1,2] * arMPC_X_Hor[5,2]) + (arSS_A[1,3] * arMPC_X_Hor[5,3]) + (arSS_A[1,4] * arMPC_X_Hor[5,4]) + (arSS_A[1,5] * arMPC_X_Hor[5,5]) + (arSS_A[1,6] * arMPC_X_Hor[5,6]) + (arSS_A[1,7] * arMPC_X_Hor[5,7]) + (arSS_A[1,8] * arMPC_X_Hor[5,8]) + (arSS_B[1,1] * arMPC_U_Hor[5,1]) + (arSS_B[1,2] * arMPC_U_Hor[5,2]) + (arSS_B[1,3] * arMPC_U_Hor[5,3]) + (arSS_B[1,4] * arMPC_U_Hor[5,4]);
arMPC_X_Hor[6,2] := (arSS_A[2,1] * arMPC_X_Hor[5,1]) + (arSS_A[2,2] * arMPC_X_Hor[5,2]) + (arSS_A[2,3] * arMPC_X_Hor[5,3]) + (arSS_A[2,4] * arMPC_X_Hor[5,4]) + (arSS_A[2,5] * arMPC_X_Hor[5,5]) + (arSS_A[2,6] * arMPC_X_Hor[5,6]) + (arSS_A[2,7] * arMPC_X_Hor[5,7]) + (arSS_A[2,8] * arMPC_X_Hor[5,8]) + (arSS_B[2,1] * arMPC_U_Hor[5,1]) + (arSS_B[2,2] * arMPC_U_Hor[5,2]) + (arSS_B[2,3] * arMPC_U_Hor[5,3]) + (arSS_B[2,4] * arMPC_U_Hor[5,4]);
arMPC_X_Hor[6,3] := (arSS_A[3,1] * arMPC_X_Hor[5,1]) + (arSS_A[3,2] * arMPC_X_Hor[5,2]) + (arSS_A[3,3] * arMPC_X_Hor[5,3]) + (arSS_A[3,4] * arMPC_X_Hor[5,4]) + (arSS_A[3,5] * arMPC_X_Hor[5,5]) + (arSS_A[3,6] * arMPC_X_Hor[5,6]) + (arSS_A[3,7] * arMPC_X_Hor[5,7]) + (arSS_A[3,8] * arMPC_X_Hor[5,8]) + (arSS_B[3,1] * arMPC_U_Hor[5,1]) + (arSS_B[3,2] * arMPC_U_Hor[5,2]) + (arSS_B[3,3] * arMPC_U_Hor[5,3]) + (arSS_B[3,4] * arMPC_U_Hor[5,4]);
arMPC_X_Hor[6,4] := (arSS_A[4,1] * arMPC_X_Hor[5,1]) + (arSS_A[4,2] * arMPC_X_Hor[5,2]) + (arSS_A[4,3] * arMPC_X_Hor[5,3]) + (arSS_A[4,4] * arMPC_X_Hor[5,4]) + (arSS_A[4,5] * arMPC_X_Hor[5,5]) + (arSS_A[4,6] * arMPC_X_Hor[5,6]) + (arSS_A[4,7] * arMPC_X_Hor[5,7]) + (arSS_A[4,8] * arMPC_X_Hor[5,8]) + (arSS_B[4,1] * arMPC_U_Hor[5,1]) + (arSS_B[4,2] * arMPC_U_Hor[5,2]) + (arSS_B[4,3] * arMPC_U_Hor[5,3]) + (arSS_B[4,4] * arMPC_U_Hor[5,4]);
arMPC_X_Hor[6,5] := (arSS_A[5,1] * arMPC_X_Hor[5,1]) + (arSS_A[5,2] * arMPC_X_Hor[5,2]) + (arSS_A[5,3] * arMPC_X_Hor[5,3]) + (arSS_A[5,4] * arMPC_X_Hor[5,4]) + (arSS_A[5,5] * arMPC_X_Hor[5,5]) + (arSS_A[5,6] * arMPC_X_Hor[5,6]) + (arSS_A[5,7] * arMPC_X_Hor[5,7]) + (arSS_A[5,8] * arMPC_X_Hor[5,8]) + (arSS_B[5,1] * arMPC_U_Hor[5,1]) + (arSS_B[5,2] * arMPC_U_Hor[5,2]) + (arSS_B[5,3] * arMPC_U_Hor[5,3]) + (arSS_B[5,4] * arMPC_U_Hor[5,4]);
arMPC_X_Hor[6,6] := (arSS_A[6,1] * arMPC_X_Hor[5,1]) + (arSS_A[6,2] * arMPC_X_Hor[5,2]) + (arSS_A[6,3] * arMPC_X_Hor[5,3]) + (arSS_A[6,4] * arMPC_X_Hor[5,4]) + (arSS_A[6,5] * arMPC_X_Hor[5,5]) + (arSS_A[6,6] * arMPC_X_Hor[5,6]) + (arSS_A[6,7] * arMPC_X_Hor[5,7]) + (arSS_A[6,8] * arMPC_X_Hor[5,8]) + (arSS_B[6,1] * arMPC_U_Hor[5,1]) + (arSS_B[6,2] * arMPC_U_Hor[5,2]) + (arSS_B[6,3] * arMPC_U_Hor[5,3]) + (arSS_B[6,4] * arMPC_U_Hor[5,4]);
arMPC_X_Hor[6,7] := (arSS_A[7,1] * arMPC_X_Hor[5,1]) + (arSS_A[7,2] * arMPC_X_Hor[5,2]) + (arSS_A[7,3] * arMPC_X_Hor[5,3]) + (arSS_A[7,4] * arMPC_X_Hor[5,4]) + (arSS_A[7,5] * arMPC_X_Hor[5,5]) + (arSS_A[7,6] * arMPC_X_Hor[5,6]) + (arSS_A[7,7] * arMPC_X_Hor[5,7]) + (arSS_A[7,8] * arMPC_X_Hor[5,8]) + (arSS_B[7,1] * arMPC_U_Hor[5,1]) + (arSS_B[7,2] * arMPC_U_Hor[5,2]) + (arSS_B[7,3] * arMPC_U_Hor[5,3]) + (arSS_B[7,4] * arMPC_U_Hor[5,4]);
arMPC_X_Hor[6,8] := (arSS_A[8,1] * arMPC_X_Hor[5,1]) + (arSS_A[8,2] * arMPC_X_Hor[5,2]) + (arSS_A[8,3] * arMPC_X_Hor[5,3]) + (arSS_A[8,4] * arMPC_X_Hor[5,4]) + (arSS_A[8,5] * arMPC_X_Hor[5,5]) + (arSS_A[8,6] * arMPC_X_Hor[5,6]) + (arSS_A[8,7] * arMPC_X_Hor[5,7]) + (arSS_A[8,8] * arMPC_X_Hor[5,8]) + (arSS_B[8,1] * arMPC_U_Hor[5,1]) + (arSS_B[8,2] * arMPC_U_Hor[5,2]) + (arSS_B[8,3] * arMPC_U_Hor[5,3]) + (arSS_B[8,4] * arMPC_U_Hor[5,4]);
(* Sweep 3 Forward Prediction Step k=6 -> k+1=7 *)
arMPC_X_Hor[7,1] := (arSS_A[1,1] * arMPC_X_Hor[6,1]) + (arSS_A[1,2] * arMPC_X_Hor[6,2]) + (arSS_A[1,3] * arMPC_X_Hor[6,3]) + (arSS_A[1,4] * arMPC_X_Hor[6,4]) + (arSS_A[1,5] * arMPC_X_Hor[6,5]) + (arSS_A[1,6] * arMPC_X_Hor[6,6]) + (arSS_A[1,7] * arMPC_X_Hor[6,7]) + (arSS_A[1,8] * arMPC_X_Hor[6,8]) + (arSS_B[1,1] * arMPC_U_Hor[6,1]) + (arSS_B[1,2] * arMPC_U_Hor[6,2]) + (arSS_B[1,3] * arMPC_U_Hor[6,3]) + (arSS_B[1,4] * arMPC_U_Hor[6,4]);
arMPC_X_Hor[7,2] := (arSS_A[2,1] * arMPC_X_Hor[6,1]) + (arSS_A[2,2] * arMPC_X_Hor[6,2]) + (arSS_A[2,3] * arMPC_X_Hor[6,3]) + (arSS_A[2,4] * arMPC_X_Hor[6,4]) + (arSS_A[2,5] * arMPC_X_Hor[6,5]) + (arSS_A[2,6] * arMPC_X_Hor[6,6]) + (arSS_A[2,7] * arMPC_X_Hor[6,7]) + (arSS_A[2,8] * arMPC_X_Hor[6,8]) + (arSS_B[2,1] * arMPC_U_Hor[6,1]) + (arSS_B[2,2] * arMPC_U_Hor[6,2]) + (arSS_B[2,3] * arMPC_U_Hor[6,3]) + (arSS_B[2,4] * arMPC_U_Hor[6,4]);
arMPC_X_Hor[7,3] := (arSS_A[3,1] * arMPC_X_Hor[6,1]) + (arSS_A[3,2] * arMPC_X_Hor[6,2]) + (arSS_A[3,3] * arMPC_X_Hor[6,3]) + (arSS_A[3,4] * arMPC_X_Hor[6,4]) + (arSS_A[3,5] * arMPC_X_Hor[6,5]) + (arSS_A[3,6] * arMPC_X_Hor[6,6]) + (arSS_A[3,7] * arMPC_X_Hor[6,7]) + (arSS_A[3,8] * arMPC_X_Hor[6,8]) + (arSS_B[3,1] * arMPC_U_Hor[6,1]) + (arSS_B[3,2] * arMPC_U_Hor[6,2]) + (arSS_B[3,3] * arMPC_U_Hor[6,3]) + (arSS_B[3,4] * arMPC_U_Hor[6,4]);
arMPC_X_Hor[7,4] := (arSS_A[4,1] * arMPC_X_Hor[6,1]) + (arSS_A[4,2] * arMPC_X_Hor[6,2]) + (arSS_A[4,3] * arMPC_X_Hor[6,3]) + (arSS_A[4,4] * arMPC_X_Hor[6,4]) + (arSS_A[4,5] * arMPC_X_Hor[6,5]) + (arSS_A[4,6] * arMPC_X_Hor[6,6]) + (arSS_A[4,7] * arMPC_X_Hor[6,7]) + (arSS_A[4,8] * arMPC_X_Hor[6,8]) + (arSS_B[4,1] * arMPC_U_Hor[6,1]) + (arSS_B[4,2] * arMPC_U_Hor[6,2]) + (arSS_B[4,3] * arMPC_U_Hor[6,3]) + (arSS_B[4,4] * arMPC_U_Hor[6,4]);
arMPC_X_Hor[7,5] := (arSS_A[5,1] * arMPC_X_Hor[6,1]) + (arSS_A[5,2] * arMPC_X_Hor[6,2]) + (arSS_A[5,3] * arMPC_X_Hor[6,3]) + (arSS_A[5,4] * arMPC_X_Hor[6,4]) + (arSS_A[5,5] * arMPC_X_Hor[6,5]) + (arSS_A[5,6] * arMPC_X_Hor[6,6]) + (arSS_A[5,7] * arMPC_X_Hor[6,7]) + (arSS_A[5,8] * arMPC_X_Hor[6,8]) + (arSS_B[5,1] * arMPC_U_Hor[6,1]) + (arSS_B[5,2] * arMPC_U_Hor[6,2]) + (arSS_B[5,3] * arMPC_U_Hor[6,3]) + (arSS_B[5,4] * arMPC_U_Hor[6,4]);
arMPC_X_Hor[7,6] := (arSS_A[6,1] * arMPC_X_Hor[6,1]) + (arSS_A[6,2] * arMPC_X_Hor[6,2]) + (arSS_A[6,3] * arMPC_X_Hor[6,3]) + (arSS_A[6,4] * arMPC_X_Hor[6,4]) + (arSS_A[6,5] * arMPC_X_Hor[6,5]) + (arSS_A[6,6] * arMPC_X_Hor[6,6]) + (arSS_A[6,7] * arMPC_X_Hor[6,7]) + (arSS_A[6,8] * arMPC_X_Hor[6,8]) + (arSS_B[6,1] * arMPC_U_Hor[6,1]) + (arSS_B[6,2] * arMPC_U_Hor[6,2]) + (arSS_B[6,3] * arMPC_U_Hor[6,3]) + (arSS_B[6,4] * arMPC_U_Hor[6,4]);
arMPC_X_Hor[7,7] := (arSS_A[7,1] * arMPC_X_Hor[6,1]) + (arSS_A[7,2] * arMPC_X_Hor[6,2]) + (arSS_A[7,3] * arMPC_X_Hor[6,3]) + (arSS_A[7,4] * arMPC_X_Hor[6,4]) + (arSS_A[7,5] * arMPC_X_Hor[6,5]) + (arSS_A[7,6] * arMPC_X_Hor[6,6]) + (arSS_A[7,7] * arMPC_X_Hor[6,7]) + (arSS_A[7,8] * arMPC_X_Hor[6,8]) + (arSS_B[7,1] * arMPC_U_Hor[6,1]) + (arSS_B[7,2] * arMPC_U_Hor[6,2]) + (arSS_B[7,3] * arMPC_U_Hor[6,3]) + (arSS_B[7,4] * arMPC_U_Hor[6,4]);
arMPC_X_Hor[7,8] := (arSS_A[8,1] * arMPC_X_Hor[6,1]) + (arSS_A[8,2] * arMPC_X_Hor[6,2]) + (arSS_A[8,3] * arMPC_X_Hor[6,3]) + (arSS_A[8,4] * arMPC_X_Hor[6,4]) + (arSS_A[8,5] * arMPC_X_Hor[6,5]) + (arSS_A[8,6] * arMPC_X_Hor[6,6]) + (arSS_A[8,7] * arMPC_X_Hor[6,7]) + (arSS_A[8,8] * arMPC_X_Hor[6,8]) + (arSS_B[8,1] * arMPC_U_Hor[6,1]) + (arSS_B[8,2] * arMPC_U_Hor[6,2]) + (arSS_B[8,3] * arMPC_U_Hor[6,3]) + (arSS_B[8,4] * arMPC_U_Hor[6,4]);
(* Sweep 3 Forward Prediction Step k=7 -> k+1=8 *)
arMPC_X_Hor[8,1] := (arSS_A[1,1] * arMPC_X_Hor[7,1]) + (arSS_A[1,2] * arMPC_X_Hor[7,2]) + (arSS_A[1,3] * arMPC_X_Hor[7,3]) + (arSS_A[1,4] * arMPC_X_Hor[7,4]) + (arSS_A[1,5] * arMPC_X_Hor[7,5]) + (arSS_A[1,6] * arMPC_X_Hor[7,6]) + (arSS_A[1,7] * arMPC_X_Hor[7,7]) + (arSS_A[1,8] * arMPC_X_Hor[7,8]) + (arSS_B[1,1] * arMPC_U_Hor[7,1]) + (arSS_B[1,2] * arMPC_U_Hor[7,2]) + (arSS_B[1,3] * arMPC_U_Hor[7,3]) + (arSS_B[1,4] * arMPC_U_Hor[7,4]);
arMPC_X_Hor[8,2] := (arSS_A[2,1] * arMPC_X_Hor[7,1]) + (arSS_A[2,2] * arMPC_X_Hor[7,2]) + (arSS_A[2,3] * arMPC_X_Hor[7,3]) + (arSS_A[2,4] * arMPC_X_Hor[7,4]) + (arSS_A[2,5] * arMPC_X_Hor[7,5]) + (arSS_A[2,6] * arMPC_X_Hor[7,6]) + (arSS_A[2,7] * arMPC_X_Hor[7,7]) + (arSS_A[2,8] * arMPC_X_Hor[7,8]) + (arSS_B[2,1] * arMPC_U_Hor[7,1]) + (arSS_B[2,2] * arMPC_U_Hor[7,2]) + (arSS_B[2,3] * arMPC_U_Hor[7,3]) + (arSS_B[2,4] * arMPC_U_Hor[7,4]);
arMPC_X_Hor[8,3] := (arSS_A[3,1] * arMPC_X_Hor[7,1]) + (arSS_A[3,2] * arMPC_X_Hor[7,2]) + (arSS_A[3,3] * arMPC_X_Hor[7,3]) + (arSS_A[3,4] * arMPC_X_Hor[7,4]) + (arSS_A[3,5] * arMPC_X_Hor[7,5]) + (arSS_A[3,6] * arMPC_X_Hor[7,6]) + (arSS_A[3,7] * arMPC_X_Hor[7,7]) + (arSS_A[3,8] * arMPC_X_Hor[7,8]) + (arSS_B[3,1] * arMPC_U_Hor[7,1]) + (arSS_B[3,2] * arMPC_U_Hor[7,2]) + (arSS_B[3,3] * arMPC_U_Hor[7,3]) + (arSS_B[3,4] * arMPC_U_Hor[7,4]);
arMPC_X_Hor[8,4] := (arSS_A[4,1] * arMPC_X_Hor[7,1]) + (arSS_A[4,2] * arMPC_X_Hor[7,2]) + (arSS_A[4,3] * arMPC_X_Hor[7,3]) + (arSS_A[4,4] * arMPC_X_Hor[7,4]) + (arSS_A[4,5] * arMPC_X_Hor[7,5]) + (arSS_A[4,6] * arMPC_X_Hor[7,6]) + (arSS_A[4,7] * arMPC_X_Hor[7,7]) + (arSS_A[4,8] * arMPC_X_Hor[7,8]) + (arSS_B[4,1] * arMPC_U_Hor[7,1]) + (arSS_B[4,2] * arMPC_U_Hor[7,2]) + (arSS_B[4,3] * arMPC_U_Hor[7,3]) + (arSS_B[4,4] * arMPC_U_Hor[7,4]);
arMPC_X_Hor[8,5] := (arSS_A[5,1] * arMPC_X_Hor[7,1]) + (arSS_A[5,2] * arMPC_X_Hor[7,2]) + (arSS_A[5,3] * arMPC_X_Hor[7,3]) + (arSS_A[5,4] * arMPC_X_Hor[7,4]) + (arSS_A[5,5] * arMPC_X_Hor[7,5]) + (arSS_A[5,6] * arMPC_X_Hor[7,6]) + (arSS_A[5,7] * arMPC_X_Hor[7,7]) + (arSS_A[5,8] * arMPC_X_Hor[7,8]) + (arSS_B[5,1] * arMPC_U_Hor[7,1]) + (arSS_B[5,2] * arMPC_U_Hor[7,2]) + (arSS_B[5,3] * arMPC_U_Hor[7,3]) + (arSS_B[5,4] * arMPC_U_Hor[7,4]);
arMPC_X_Hor[8,6] := (arSS_A[6,1] * arMPC_X_Hor[7,1]) + (arSS_A[6,2] * arMPC_X_Hor[7,2]) + (arSS_A[6,3] * arMPC_X_Hor[7,3]) + (arSS_A[6,4] * arMPC_X_Hor[7,4]) + (arSS_A[6,5] * arMPC_X_Hor[7,5]) + (arSS_A[6,6] * arMPC_X_Hor[7,6]) + (arSS_A[6,7] * arMPC_X_Hor[7,7]) + (arSS_A[6,8] * arMPC_X_Hor[7,8]) + (arSS_B[6,1] * arMPC_U_Hor[7,1]) + (arSS_B[6,2] * arMPC_U_Hor[7,2]) + (arSS_B[6,3] * arMPC_U_Hor[7,3]) + (arSS_B[6,4] * arMPC_U_Hor[7,4]);
arMPC_X_Hor[8,7] := (arSS_A[7,1] * arMPC_X_Hor[7,1]) + (arSS_A[7,2] * arMPC_X_Hor[7,2]) + (arSS_A[7,3] * arMPC_X_Hor[7,3]) + (arSS_A[7,4] * arMPC_X_Hor[7,4]) + (arSS_A[7,5] * arMPC_X_Hor[7,5]) + (arSS_A[7,6] * arMPC_X_Hor[7,6]) + (arSS_A[7,7] * arMPC_X_Hor[7,7]) + (arSS_A[7,8] * arMPC_X_Hor[7,8]) + (arSS_B[7,1] * arMPC_U_Hor[7,1]) + (arSS_B[7,2] * arMPC_U_Hor[7,2]) + (arSS_B[7,3] * arMPC_U_Hor[7,3]) + (arSS_B[7,4] * arMPC_U_Hor[7,4]);
arMPC_X_Hor[8,8] := (arSS_A[8,1] * arMPC_X_Hor[7,1]) + (arSS_A[8,2] * arMPC_X_Hor[7,2]) + (arSS_A[8,3] * arMPC_X_Hor[7,3]) + (arSS_A[8,4] * arMPC_X_Hor[7,4]) + (arSS_A[8,5] * arMPC_X_Hor[7,5]) + (arSS_A[8,6] * arMPC_X_Hor[7,6]) + (arSS_A[8,7] * arMPC_X_Hor[7,7]) + (arSS_A[8,8] * arMPC_X_Hor[7,8]) + (arSS_B[8,1] * arMPC_U_Hor[7,1]) + (arSS_B[8,2] * arMPC_U_Hor[7,2]) + (arSS_B[8,3] * arMPC_U_Hor[7,3]) + (arSS_B[8,4] * arMPC_U_Hor[7,4]);

(* Sweep 3 Terminal Co-State Lambda[8] = 2 * P * (X[8] - X_ref) *)
arMPC_Lambda[8,1] := 2.0 * arMPC_P[1] * (arMPC_X_Hor[8,1] - arMPC_X_Ref[1]);
arMPC_Lambda[8,2] := 2.0 * arMPC_P[2] * (arMPC_X_Hor[8,2] - arMPC_X_Ref[2]);
arMPC_Lambda[8,3] := 2.0 * arMPC_P[3] * (arMPC_X_Hor[8,3] - arMPC_X_Ref[3]);
arMPC_Lambda[8,4] := 2.0 * arMPC_P[4] * (arMPC_X_Hor[8,4] - arMPC_X_Ref[4]);
arMPC_Lambda[8,5] := 2.0 * arMPC_P[5] * (arMPC_X_Hor[8,5] - arMPC_X_Ref[5]);
arMPC_Lambda[8,6] := 2.0 * arMPC_P[6] * (arMPC_X_Hor[8,6] - arMPC_X_Ref[6]);
arMPC_Lambda[8,7] := 2.0 * arMPC_P[7] * (arMPC_X_Hor[8,7] - arMPC_X_Ref[7]);
arMPC_Lambda[8,8] := 2.0 * arMPC_P[8] * (arMPC_X_Hor[8,8] - arMPC_X_Ref[8]);

(* Sweep 3 Backward Adjoint & PGD Step k=7 *)
arMPC_Lambda[7,1] := 2.0 * arMPC_Q[1] * (arMPC_X_Hor[7,1] - arMPC_X_Ref[1]) + (arSS_A[1,1] * arMPC_Lambda[8,1]) + (arSS_A[2,1] * arMPC_Lambda[8,2]) + (arSS_A[3,1] * arMPC_Lambda[8,3]) + (arSS_A[4,1] * arMPC_Lambda[8,4]) + (arSS_A[5,1] * arMPC_Lambda[8,5]) + (arSS_A[6,1] * arMPC_Lambda[8,6]) + (arSS_A[7,1] * arMPC_Lambda[8,7]) + (arSS_A[8,1] * arMPC_Lambda[8,8]);
arMPC_Lambda[7,2] := 2.0 * arMPC_Q[2] * (arMPC_X_Hor[7,2] - arMPC_X_Ref[2]) + (arSS_A[1,2] * arMPC_Lambda[8,1]) + (arSS_A[2,2] * arMPC_Lambda[8,2]) + (arSS_A[3,2] * arMPC_Lambda[8,3]) + (arSS_A[4,2] * arMPC_Lambda[8,4]) + (arSS_A[5,2] * arMPC_Lambda[8,5]) + (arSS_A[6,2] * arMPC_Lambda[8,6]) + (arSS_A[7,2] * arMPC_Lambda[8,7]) + (arSS_A[8,2] * arMPC_Lambda[8,8]);
arMPC_Lambda[7,3] := 2.0 * arMPC_Q[3] * (arMPC_X_Hor[7,3] - arMPC_X_Ref[3]) + (arSS_A[1,3] * arMPC_Lambda[8,1]) + (arSS_A[2,3] * arMPC_Lambda[8,2]) + (arSS_A[3,3] * arMPC_Lambda[8,3]) + (arSS_A[4,3] * arMPC_Lambda[8,4]) + (arSS_A[5,3] * arMPC_Lambda[8,5]) + (arSS_A[6,3] * arMPC_Lambda[8,6]) + (arSS_A[7,3] * arMPC_Lambda[8,7]) + (arSS_A[8,3] * arMPC_Lambda[8,8]);
arMPC_Lambda[7,4] := 2.0 * arMPC_Q[4] * (arMPC_X_Hor[7,4] - arMPC_X_Ref[4]) + (arSS_A[1,4] * arMPC_Lambda[8,1]) + (arSS_A[2,4] * arMPC_Lambda[8,2]) + (arSS_A[3,4] * arMPC_Lambda[8,3]) + (arSS_A[4,4] * arMPC_Lambda[8,4]) + (arSS_A[5,4] * arMPC_Lambda[8,5]) + (arSS_A[6,4] * arMPC_Lambda[8,6]) + (arSS_A[7,4] * arMPC_Lambda[8,7]) + (arSS_A[8,4] * arMPC_Lambda[8,8]);
arMPC_Lambda[7,5] := 2.0 * arMPC_Q[5] * (arMPC_X_Hor[7,5] - arMPC_X_Ref[5]) + (arSS_A[1,5] * arMPC_Lambda[8,1]) + (arSS_A[2,5] * arMPC_Lambda[8,2]) + (arSS_A[3,5] * arMPC_Lambda[8,3]) + (arSS_A[4,5] * arMPC_Lambda[8,4]) + (arSS_A[5,5] * arMPC_Lambda[8,5]) + (arSS_A[6,5] * arMPC_Lambda[8,6]) + (arSS_A[7,5] * arMPC_Lambda[8,7]) + (arSS_A[8,5] * arMPC_Lambda[8,8]);
arMPC_Lambda[7,6] := 2.0 * arMPC_Q[6] * (arMPC_X_Hor[7,6] - arMPC_X_Ref[6]) + (arSS_A[1,6] * arMPC_Lambda[8,1]) + (arSS_A[2,6] * arMPC_Lambda[8,2]) + (arSS_A[3,6] * arMPC_Lambda[8,3]) + (arSS_A[4,6] * arMPC_Lambda[8,4]) + (arSS_A[5,6] * arMPC_Lambda[8,5]) + (arSS_A[6,6] * arMPC_Lambda[8,6]) + (arSS_A[7,6] * arMPC_Lambda[8,7]) + (arSS_A[8,6] * arMPC_Lambda[8,8]);
arMPC_Lambda[7,7] := 2.0 * arMPC_Q[7] * (arMPC_X_Hor[7,7] - arMPC_X_Ref[7]) + (arSS_A[1,7] * arMPC_Lambda[8,1]) + (arSS_A[2,7] * arMPC_Lambda[8,2]) + (arSS_A[3,7] * arMPC_Lambda[8,3]) + (arSS_A[4,7] * arMPC_Lambda[8,4]) + (arSS_A[5,7] * arMPC_Lambda[8,5]) + (arSS_A[6,7] * arMPC_Lambda[8,6]) + (arSS_A[7,7] * arMPC_Lambda[8,7]) + (arSS_A[8,7] * arMPC_Lambda[8,8]);
arMPC_Lambda[7,8] := 2.0 * arMPC_Q[8] * (arMPC_X_Hor[7,8] - arMPC_X_Ref[8]) + (arSS_A[1,8] * arMPC_Lambda[8,1]) + (arSS_A[2,8] * arMPC_Lambda[8,2]) + (arSS_A[3,8] * arMPC_Lambda[8,3]) + (arSS_A[4,8] * arMPC_Lambda[8,4]) + (arSS_A[5,8] * arMPC_Lambda[8,5]) + (arSS_A[6,8] * arMPC_Lambda[8,6]) + (arSS_A[7,8] * arMPC_Lambda[8,7]) + (arSS_A[8,8] * arMPC_Lambda[8,8]);
arMPC_GradU[7,1] := 2.0 * arMPC_R[1] * (arMPC_U_Hor[7,1] - arMPC_U_Ref[1]) + (arSS_B[1,1] * arMPC_Lambda[8,1]) + (arSS_B[2,1] * arMPC_Lambda[8,2]) + (arSS_B[3,1] * arMPC_Lambda[8,3]) + (arSS_B[4,1] * arMPC_Lambda[8,4]) + (arSS_B[5,1] * arMPC_Lambda[8,5]) + (arSS_B[6,1] * arMPC_Lambda[8,6]) + (arSS_B[7,1] * arMPC_Lambda[8,7]) + (arSS_B[8,1] * arMPC_Lambda[8,8]);
arMPC_U_Hor[7,1] := arMPC_U_Hor[7,1] - (rMPC_StepAlpha * arMPC_GradU[7,1]);
arMPC_U_Hor[7,1] := MAX(-100.0, MIN(100.0, arMPC_U_Hor[7,1])); (* Clamp valve 1 [%] *)
arMPC_GradU[7,2] := 2.0 * arMPC_R[2] * (arMPC_U_Hor[7,2] - arMPC_U_Ref[2]) + (arSS_B[1,2] * arMPC_Lambda[8,1]) + (arSS_B[2,2] * arMPC_Lambda[8,2]) + (arSS_B[3,2] * arMPC_Lambda[8,3]) + (arSS_B[4,2] * arMPC_Lambda[8,4]) + (arSS_B[5,2] * arMPC_Lambda[8,5]) + (arSS_B[6,2] * arMPC_Lambda[8,6]) + (arSS_B[7,2] * arMPC_Lambda[8,7]) + (arSS_B[8,2] * arMPC_Lambda[8,8]);
arMPC_U_Hor[7,2] := arMPC_U_Hor[7,2] - (rMPC_StepAlpha * arMPC_GradU[7,2]);
arMPC_U_Hor[7,2] := MAX(-100.0, MIN(100.0, arMPC_U_Hor[7,2])); (* Clamp valve 2 [%] *)
arMPC_GradU[7,3] := 2.0 * arMPC_R[3] * (arMPC_U_Hor[7,3] - arMPC_U_Ref[3]) + (arSS_B[1,3] * arMPC_Lambda[8,1]) + (arSS_B[2,3] * arMPC_Lambda[8,2]) + (arSS_B[3,3] * arMPC_Lambda[8,3]) + (arSS_B[4,3] * arMPC_Lambda[8,4]) + (arSS_B[5,3] * arMPC_Lambda[8,5]) + (arSS_B[6,3] * arMPC_Lambda[8,6]) + (arSS_B[7,3] * arMPC_Lambda[8,7]) + (arSS_B[8,3] * arMPC_Lambda[8,8]);
arMPC_U_Hor[7,3] := arMPC_U_Hor[7,3] - (rMPC_StepAlpha * arMPC_GradU[7,3]);
arMPC_U_Hor[7,3] := MAX(-100.0, MIN(100.0, arMPC_U_Hor[7,3])); (* Clamp valve 3 [%] *)
arMPC_GradU[7,4] := 2.0 * arMPC_R[4] * (arMPC_U_Hor[7,4] - arMPC_U_Ref[4]) + (arSS_B[1,4] * arMPC_Lambda[8,1]) + (arSS_B[2,4] * arMPC_Lambda[8,2]) + (arSS_B[3,4] * arMPC_Lambda[8,3]) + (arSS_B[4,4] * arMPC_Lambda[8,4]) + (arSS_B[5,4] * arMPC_Lambda[8,5]) + (arSS_B[6,4] * arMPC_Lambda[8,6]) + (arSS_B[7,4] * arMPC_Lambda[8,7]) + (arSS_B[8,4] * arMPC_Lambda[8,8]);
arMPC_U_Hor[7,4] := arMPC_U_Hor[7,4] - (rMPC_StepAlpha * arMPC_GradU[7,4]);
arMPC_U_Hor[7,4] := MAX(-1.0, MIN(1.0, arMPC_U_Hor[7,4])); (* Clamp OLTC norm [-] *)

(* Sweep 3 Backward Adjoint & PGD Step k=6 *)
arMPC_Lambda[6,1] := 2.0 * arMPC_Q[1] * (arMPC_X_Hor[6,1] - arMPC_X_Ref[1]) + (arSS_A[1,1] * arMPC_Lambda[7,1]) + (arSS_A[2,1] * arMPC_Lambda[7,2]) + (arSS_A[3,1] * arMPC_Lambda[7,3]) + (arSS_A[4,1] * arMPC_Lambda[7,4]) + (arSS_A[5,1] * arMPC_Lambda[7,5]) + (arSS_A[6,1] * arMPC_Lambda[7,6]) + (arSS_A[7,1] * arMPC_Lambda[7,7]) + (arSS_A[8,1] * arMPC_Lambda[7,8]);
arMPC_Lambda[6,2] := 2.0 * arMPC_Q[2] * (arMPC_X_Hor[6,2] - arMPC_X_Ref[2]) + (arSS_A[1,2] * arMPC_Lambda[7,1]) + (arSS_A[2,2] * arMPC_Lambda[7,2]) + (arSS_A[3,2] * arMPC_Lambda[7,3]) + (arSS_A[4,2] * arMPC_Lambda[7,4]) + (arSS_A[5,2] * arMPC_Lambda[7,5]) + (arSS_A[6,2] * arMPC_Lambda[7,6]) + (arSS_A[7,2] * arMPC_Lambda[7,7]) + (arSS_A[8,2] * arMPC_Lambda[7,8]);
arMPC_Lambda[6,3] := 2.0 * arMPC_Q[3] * (arMPC_X_Hor[6,3] - arMPC_X_Ref[3]) + (arSS_A[1,3] * arMPC_Lambda[7,1]) + (arSS_A[2,3] * arMPC_Lambda[7,2]) + (arSS_A[3,3] * arMPC_Lambda[7,3]) + (arSS_A[4,3] * arMPC_Lambda[7,4]) + (arSS_A[5,3] * arMPC_Lambda[7,5]) + (arSS_A[6,3] * arMPC_Lambda[7,6]) + (arSS_A[7,3] * arMPC_Lambda[7,7]) + (arSS_A[8,3] * arMPC_Lambda[7,8]);
arMPC_Lambda[6,4] := 2.0 * arMPC_Q[4] * (arMPC_X_Hor[6,4] - arMPC_X_Ref[4]) + (arSS_A[1,4] * arMPC_Lambda[7,1]) + (arSS_A[2,4] * arMPC_Lambda[7,2]) + (arSS_A[3,4] * arMPC_Lambda[7,3]) + (arSS_A[4,4] * arMPC_Lambda[7,4]) + (arSS_A[5,4] * arMPC_Lambda[7,5]) + (arSS_A[6,4] * arMPC_Lambda[7,6]) + (arSS_A[7,4] * arMPC_Lambda[7,7]) + (arSS_A[8,4] * arMPC_Lambda[7,8]);
arMPC_Lambda[6,5] := 2.0 * arMPC_Q[5] * (arMPC_X_Hor[6,5] - arMPC_X_Ref[5]) + (arSS_A[1,5] * arMPC_Lambda[7,1]) + (arSS_A[2,5] * arMPC_Lambda[7,2]) + (arSS_A[3,5] * arMPC_Lambda[7,3]) + (arSS_A[4,5] * arMPC_Lambda[7,4]) + (arSS_A[5,5] * arMPC_Lambda[7,5]) + (arSS_A[6,5] * arMPC_Lambda[7,6]) + (arSS_A[7,5] * arMPC_Lambda[7,7]) + (arSS_A[8,5] * arMPC_Lambda[7,8]);
arMPC_Lambda[6,6] := 2.0 * arMPC_Q[6] * (arMPC_X_Hor[6,6] - arMPC_X_Ref[6]) + (arSS_A[1,6] * arMPC_Lambda[7,1]) + (arSS_A[2,6] * arMPC_Lambda[7,2]) + (arSS_A[3,6] * arMPC_Lambda[7,3]) + (arSS_A[4,6] * arMPC_Lambda[7,4]) + (arSS_A[5,6] * arMPC_Lambda[7,5]) + (arSS_A[6,6] * arMPC_Lambda[7,6]) + (arSS_A[7,6] * arMPC_Lambda[7,7]) + (arSS_A[8,6] * arMPC_Lambda[7,8]);
arMPC_Lambda[6,7] := 2.0 * arMPC_Q[7] * (arMPC_X_Hor[6,7] - arMPC_X_Ref[7]) + (arSS_A[1,7] * arMPC_Lambda[7,1]) + (arSS_A[2,7] * arMPC_Lambda[7,2]) + (arSS_A[3,7] * arMPC_Lambda[7,3]) + (arSS_A[4,7] * arMPC_Lambda[7,4]) + (arSS_A[5,7] * arMPC_Lambda[7,5]) + (arSS_A[6,7] * arMPC_Lambda[7,6]) + (arSS_A[7,7] * arMPC_Lambda[7,7]) + (arSS_A[8,7] * arMPC_Lambda[7,8]);
arMPC_Lambda[6,8] := 2.0 * arMPC_Q[8] * (arMPC_X_Hor[6,8] - arMPC_X_Ref[8]) + (arSS_A[1,8] * arMPC_Lambda[7,1]) + (arSS_A[2,8] * arMPC_Lambda[7,2]) + (arSS_A[3,8] * arMPC_Lambda[7,3]) + (arSS_A[4,8] * arMPC_Lambda[7,4]) + (arSS_A[5,8] * arMPC_Lambda[7,5]) + (arSS_A[6,8] * arMPC_Lambda[7,6]) + (arSS_A[7,8] * arMPC_Lambda[7,7]) + (arSS_A[8,8] * arMPC_Lambda[7,8]);
arMPC_GradU[6,1] := 2.0 * arMPC_R[1] * (arMPC_U_Hor[6,1] - arMPC_U_Ref[1]) + (arSS_B[1,1] * arMPC_Lambda[7,1]) + (arSS_B[2,1] * arMPC_Lambda[7,2]) + (arSS_B[3,1] * arMPC_Lambda[7,3]) + (arSS_B[4,1] * arMPC_Lambda[7,4]) + (arSS_B[5,1] * arMPC_Lambda[7,5]) + (arSS_B[6,1] * arMPC_Lambda[7,6]) + (arSS_B[7,1] * arMPC_Lambda[7,7]) + (arSS_B[8,1] * arMPC_Lambda[7,8]);
arMPC_U_Hor[6,1] := arMPC_U_Hor[6,1] - (rMPC_StepAlpha * arMPC_GradU[6,1]);
arMPC_U_Hor[6,1] := MAX(-100.0, MIN(100.0, arMPC_U_Hor[6,1])); (* Clamp valve 1 [%] *)
arMPC_GradU[6,2] := 2.0 * arMPC_R[2] * (arMPC_U_Hor[6,2] - arMPC_U_Ref[2]) + (arSS_B[1,2] * arMPC_Lambda[7,1]) + (arSS_B[2,2] * arMPC_Lambda[7,2]) + (arSS_B[3,2] * arMPC_Lambda[7,3]) + (arSS_B[4,2] * arMPC_Lambda[7,4]) + (arSS_B[5,2] * arMPC_Lambda[7,5]) + (arSS_B[6,2] * arMPC_Lambda[7,6]) + (arSS_B[7,2] * arMPC_Lambda[7,7]) + (arSS_B[8,2] * arMPC_Lambda[7,8]);
arMPC_U_Hor[6,2] := arMPC_U_Hor[6,2] - (rMPC_StepAlpha * arMPC_GradU[6,2]);
arMPC_U_Hor[6,2] := MAX(-100.0, MIN(100.0, arMPC_U_Hor[6,2])); (* Clamp valve 2 [%] *)
arMPC_GradU[6,3] := 2.0 * arMPC_R[3] * (arMPC_U_Hor[6,3] - arMPC_U_Ref[3]) + (arSS_B[1,3] * arMPC_Lambda[7,1]) + (arSS_B[2,3] * arMPC_Lambda[7,2]) + (arSS_B[3,3] * arMPC_Lambda[7,3]) + (arSS_B[4,3] * arMPC_Lambda[7,4]) + (arSS_B[5,3] * arMPC_Lambda[7,5]) + (arSS_B[6,3] * arMPC_Lambda[7,6]) + (arSS_B[7,3] * arMPC_Lambda[7,7]) + (arSS_B[8,3] * arMPC_Lambda[7,8]);
arMPC_U_Hor[6,3] := arMPC_U_Hor[6,3] - (rMPC_StepAlpha * arMPC_GradU[6,3]);
arMPC_U_Hor[6,3] := MAX(-100.0, MIN(100.0, arMPC_U_Hor[6,3])); (* Clamp valve 3 [%] *)
arMPC_GradU[6,4] := 2.0 * arMPC_R[4] * (arMPC_U_Hor[6,4] - arMPC_U_Ref[4]) + (arSS_B[1,4] * arMPC_Lambda[7,1]) + (arSS_B[2,4] * arMPC_Lambda[7,2]) + (arSS_B[3,4] * arMPC_Lambda[7,3]) + (arSS_B[4,4] * arMPC_Lambda[7,4]) + (arSS_B[5,4] * arMPC_Lambda[7,5]) + (arSS_B[6,4] * arMPC_Lambda[7,6]) + (arSS_B[7,4] * arMPC_Lambda[7,7]) + (arSS_B[8,4] * arMPC_Lambda[7,8]);
arMPC_U_Hor[6,4] := arMPC_U_Hor[6,4] - (rMPC_StepAlpha * arMPC_GradU[6,4]);
arMPC_U_Hor[6,4] := MAX(-1.0, MIN(1.0, arMPC_U_Hor[6,4])); (* Clamp OLTC norm [-] *)

(* Sweep 3 Backward Adjoint & PGD Step k=5 *)
arMPC_Lambda[5,1] := 2.0 * arMPC_Q[1] * (arMPC_X_Hor[5,1] - arMPC_X_Ref[1]) + (arSS_A[1,1] * arMPC_Lambda[6,1]) + (arSS_A[2,1] * arMPC_Lambda[6,2]) + (arSS_A[3,1] * arMPC_Lambda[6,3]) + (arSS_A[4,1] * arMPC_Lambda[6,4]) + (arSS_A[5,1] * arMPC_Lambda[6,5]) + (arSS_A[6,1] * arMPC_Lambda[6,6]) + (arSS_A[7,1] * arMPC_Lambda[6,7]) + (arSS_A[8,1] * arMPC_Lambda[6,8]);
arMPC_Lambda[5,2] := 2.0 * arMPC_Q[2] * (arMPC_X_Hor[5,2] - arMPC_X_Ref[2]) + (arSS_A[1,2] * arMPC_Lambda[6,1]) + (arSS_A[2,2] * arMPC_Lambda[6,2]) + (arSS_A[3,2] * arMPC_Lambda[6,3]) + (arSS_A[4,2] * arMPC_Lambda[6,4]) + (arSS_A[5,2] * arMPC_Lambda[6,5]) + (arSS_A[6,2] * arMPC_Lambda[6,6]) + (arSS_A[7,2] * arMPC_Lambda[6,7]) + (arSS_A[8,2] * arMPC_Lambda[6,8]);
arMPC_Lambda[5,3] := 2.0 * arMPC_Q[3] * (arMPC_X_Hor[5,3] - arMPC_X_Ref[3]) + (arSS_A[1,3] * arMPC_Lambda[6,1]) + (arSS_A[2,3] * arMPC_Lambda[6,2]) + (arSS_A[3,3] * arMPC_Lambda[6,3]) + (arSS_A[4,3] * arMPC_Lambda[6,4]) + (arSS_A[5,3] * arMPC_Lambda[6,5]) + (arSS_A[6,3] * arMPC_Lambda[6,6]) + (arSS_A[7,3] * arMPC_Lambda[6,7]) + (arSS_A[8,3] * arMPC_Lambda[6,8]);
arMPC_Lambda[5,4] := 2.0 * arMPC_Q[4] * (arMPC_X_Hor[5,4] - arMPC_X_Ref[4]) + (arSS_A[1,4] * arMPC_Lambda[6,1]) + (arSS_A[2,4] * arMPC_Lambda[6,2]) + (arSS_A[3,4] * arMPC_Lambda[6,3]) + (arSS_A[4,4] * arMPC_Lambda[6,4]) + (arSS_A[5,4] * arMPC_Lambda[6,5]) + (arSS_A[6,4] * arMPC_Lambda[6,6]) + (arSS_A[7,4] * arMPC_Lambda[6,7]) + (arSS_A[8,4] * arMPC_Lambda[6,8]);
arMPC_Lambda[5,5] := 2.0 * arMPC_Q[5] * (arMPC_X_Hor[5,5] - arMPC_X_Ref[5]) + (arSS_A[1,5] * arMPC_Lambda[6,1]) + (arSS_A[2,5] * arMPC_Lambda[6,2]) + (arSS_A[3,5] * arMPC_Lambda[6,3]) + (arSS_A[4,5] * arMPC_Lambda[6,4]) + (arSS_A[5,5] * arMPC_Lambda[6,5]) + (arSS_A[6,5] * arMPC_Lambda[6,6]) + (arSS_A[7,5] * arMPC_Lambda[6,7]) + (arSS_A[8,5] * arMPC_Lambda[6,8]);
arMPC_Lambda[5,6] := 2.0 * arMPC_Q[6] * (arMPC_X_Hor[5,6] - arMPC_X_Ref[6]) + (arSS_A[1,6] * arMPC_Lambda[6,1]) + (arSS_A[2,6] * arMPC_Lambda[6,2]) + (arSS_A[3,6] * arMPC_Lambda[6,3]) + (arSS_A[4,6] * arMPC_Lambda[6,4]) + (arSS_A[5,6] * arMPC_Lambda[6,5]) + (arSS_A[6,6] * arMPC_Lambda[6,6]) + (arSS_A[7,6] * arMPC_Lambda[6,7]) + (arSS_A[8,6] * arMPC_Lambda[6,8]);
arMPC_Lambda[5,7] := 2.0 * arMPC_Q[7] * (arMPC_X_Hor[5,7] - arMPC_X_Ref[7]) + (arSS_A[1,7] * arMPC_Lambda[6,1]) + (arSS_A[2,7] * arMPC_Lambda[6,2]) + (arSS_A[3,7] * arMPC_Lambda[6,3]) + (arSS_A[4,7] * arMPC_Lambda[6,4]) + (arSS_A[5,7] * arMPC_Lambda[6,5]) + (arSS_A[6,7] * arMPC_Lambda[6,6]) + (arSS_A[7,7] * arMPC_Lambda[6,7]) + (arSS_A[8,7] * arMPC_Lambda[6,8]);
arMPC_Lambda[5,8] := 2.0 * arMPC_Q[8] * (arMPC_X_Hor[5,8] - arMPC_X_Ref[8]) + (arSS_A[1,8] * arMPC_Lambda[6,1]) + (arSS_A[2,8] * arMPC_Lambda[6,2]) + (arSS_A[3,8] * arMPC_Lambda[6,3]) + (arSS_A[4,8] * arMPC_Lambda[6,4]) + (arSS_A[5,8] * arMPC_Lambda[6,5]) + (arSS_A[6,8] * arMPC_Lambda[6,6]) + (arSS_A[7,8] * arMPC_Lambda[6,7]) + (arSS_A[8,8] * arMPC_Lambda[6,8]);
arMPC_GradU[5,1] := 2.0 * arMPC_R[1] * (arMPC_U_Hor[5,1] - arMPC_U_Ref[1]) + (arSS_B[1,1] * arMPC_Lambda[6,1]) + (arSS_B[2,1] * arMPC_Lambda[6,2]) + (arSS_B[3,1] * arMPC_Lambda[6,3]) + (arSS_B[4,1] * arMPC_Lambda[6,4]) + (arSS_B[5,1] * arMPC_Lambda[6,5]) + (arSS_B[6,1] * arMPC_Lambda[6,6]) + (arSS_B[7,1] * arMPC_Lambda[6,7]) + (arSS_B[8,1] * arMPC_Lambda[6,8]);
arMPC_U_Hor[5,1] := arMPC_U_Hor[5,1] - (rMPC_StepAlpha * arMPC_GradU[5,1]);
arMPC_U_Hor[5,1] := MAX(-100.0, MIN(100.0, arMPC_U_Hor[5,1])); (* Clamp valve 1 [%] *)
arMPC_GradU[5,2] := 2.0 * arMPC_R[2] * (arMPC_U_Hor[5,2] - arMPC_U_Ref[2]) + (arSS_B[1,2] * arMPC_Lambda[6,1]) + (arSS_B[2,2] * arMPC_Lambda[6,2]) + (arSS_B[3,2] * arMPC_Lambda[6,3]) + (arSS_B[4,2] * arMPC_Lambda[6,4]) + (arSS_B[5,2] * arMPC_Lambda[6,5]) + (arSS_B[6,2] * arMPC_Lambda[6,6]) + (arSS_B[7,2] * arMPC_Lambda[6,7]) + (arSS_B[8,2] * arMPC_Lambda[6,8]);
arMPC_U_Hor[5,2] := arMPC_U_Hor[5,2] - (rMPC_StepAlpha * arMPC_GradU[5,2]);
arMPC_U_Hor[5,2] := MAX(-100.0, MIN(100.0, arMPC_U_Hor[5,2])); (* Clamp valve 2 [%] *)
arMPC_GradU[5,3] := 2.0 * arMPC_R[3] * (arMPC_U_Hor[5,3] - arMPC_U_Ref[3]) + (arSS_B[1,3] * arMPC_Lambda[6,1]) + (arSS_B[2,3] * arMPC_Lambda[6,2]) + (arSS_B[3,3] * arMPC_Lambda[6,3]) + (arSS_B[4,3] * arMPC_Lambda[6,4]) + (arSS_B[5,3] * arMPC_Lambda[6,5]) + (arSS_B[6,3] * arMPC_Lambda[6,6]) + (arSS_B[7,3] * arMPC_Lambda[6,7]) + (arSS_B[8,3] * arMPC_Lambda[6,8]);
arMPC_U_Hor[5,3] := arMPC_U_Hor[5,3] - (rMPC_StepAlpha * arMPC_GradU[5,3]);
arMPC_U_Hor[5,3] := MAX(-100.0, MIN(100.0, arMPC_U_Hor[5,3])); (* Clamp valve 3 [%] *)
arMPC_GradU[5,4] := 2.0 * arMPC_R[4] * (arMPC_U_Hor[5,4] - arMPC_U_Ref[4]) + (arSS_B[1,4] * arMPC_Lambda[6,1]) + (arSS_B[2,4] * arMPC_Lambda[6,2]) + (arSS_B[3,4] * arMPC_Lambda[6,3]) + (arSS_B[4,4] * arMPC_Lambda[6,4]) + (arSS_B[5,4] * arMPC_Lambda[6,5]) + (arSS_B[6,4] * arMPC_Lambda[6,6]) + (arSS_B[7,4] * arMPC_Lambda[6,7]) + (arSS_B[8,4] * arMPC_Lambda[6,8]);
arMPC_U_Hor[5,4] := arMPC_U_Hor[5,4] - (rMPC_StepAlpha * arMPC_GradU[5,4]);
arMPC_U_Hor[5,4] := MAX(-1.0, MIN(1.0, arMPC_U_Hor[5,4])); (* Clamp OLTC norm [-] *)

(* Sweep 3 Backward Adjoint & PGD Step k=4 *)
arMPC_Lambda[4,1] := 2.0 * arMPC_Q[1] * (arMPC_X_Hor[4,1] - arMPC_X_Ref[1]) + (arSS_A[1,1] * arMPC_Lambda[5,1]) + (arSS_A[2,1] * arMPC_Lambda[5,2]) + (arSS_A[3,1] * arMPC_Lambda[5,3]) + (arSS_A[4,1] * arMPC_Lambda[5,4]) + (arSS_A[5,1] * arMPC_Lambda[5,5]) + (arSS_A[6,1] * arMPC_Lambda[5,6]) + (arSS_A[7,1] * arMPC_Lambda[5,7]) + (arSS_A[8,1] * arMPC_Lambda[5,8]);
arMPC_Lambda[4,2] := 2.0 * arMPC_Q[2] * (arMPC_X_Hor[4,2] - arMPC_X_Ref[2]) + (arSS_A[1,2] * arMPC_Lambda[5,1]) + (arSS_A[2,2] * arMPC_Lambda[5,2]) + (arSS_A[3,2] * arMPC_Lambda[5,3]) + (arSS_A[4,2] * arMPC_Lambda[5,4]) + (arSS_A[5,2] * arMPC_Lambda[5,5]) + (arSS_A[6,2] * arMPC_Lambda[5,6]) + (arSS_A[7,2] * arMPC_Lambda[5,7]) + (arSS_A[8,2] * arMPC_Lambda[5,8]);
arMPC_Lambda[4,3] := 2.0 * arMPC_Q[3] * (arMPC_X_Hor[4,3] - arMPC_X_Ref[3]) + (arSS_A[1,3] * arMPC_Lambda[5,1]) + (arSS_A[2,3] * arMPC_Lambda[5,2]) + (arSS_A[3,3] * arMPC_Lambda[5,3]) + (arSS_A[4,3] * arMPC_Lambda[5,4]) + (arSS_A[5,3] * arMPC_Lambda[5,5]) + (arSS_A[6,3] * arMPC_Lambda[5,6]) + (arSS_A[7,3] * arMPC_Lambda[5,7]) + (arSS_A[8,3] * arMPC_Lambda[5,8]);
arMPC_Lambda[4,4] := 2.0 * arMPC_Q[4] * (arMPC_X_Hor[4,4] - arMPC_X_Ref[4]) + (arSS_A[1,4] * arMPC_Lambda[5,1]) + (arSS_A[2,4] * arMPC_Lambda[5,2]) + (arSS_A[3,4] * arMPC_Lambda[5,3]) + (arSS_A[4,4] * arMPC_Lambda[5,4]) + (arSS_A[5,4] * arMPC_Lambda[5,5]) + (arSS_A[6,4] * arMPC_Lambda[5,6]) + (arSS_A[7,4] * arMPC_Lambda[5,7]) + (arSS_A[8,4] * arMPC_Lambda[5,8]);
arMPC_Lambda[4,5] := 2.0 * arMPC_Q[5] * (arMPC_X_Hor[4,5] - arMPC_X_Ref[5]) + (arSS_A[1,5] * arMPC_Lambda[5,1]) + (arSS_A[2,5] * arMPC_Lambda[5,2]) + (arSS_A[3,5] * arMPC_Lambda[5,3]) + (arSS_A[4,5] * arMPC_Lambda[5,4]) + (arSS_A[5,5] * arMPC_Lambda[5,5]) + (arSS_A[6,5] * arMPC_Lambda[5,6]) + (arSS_A[7,5] * arMPC_Lambda[5,7]) + (arSS_A[8,5] * arMPC_Lambda[5,8]);
arMPC_Lambda[4,6] := 2.0 * arMPC_Q[6] * (arMPC_X_Hor[4,6] - arMPC_X_Ref[6]) + (arSS_A[1,6] * arMPC_Lambda[5,1]) + (arSS_A[2,6] * arMPC_Lambda[5,2]) + (arSS_A[3,6] * arMPC_Lambda[5,3]) + (arSS_A[4,6] * arMPC_Lambda[5,4]) + (arSS_A[5,6] * arMPC_Lambda[5,5]) + (arSS_A[6,6] * arMPC_Lambda[5,6]) + (arSS_A[7,6] * arMPC_Lambda[5,7]) + (arSS_A[8,6] * arMPC_Lambda[5,8]);
arMPC_Lambda[4,7] := 2.0 * arMPC_Q[7] * (arMPC_X_Hor[4,7] - arMPC_X_Ref[7]) + (arSS_A[1,7] * arMPC_Lambda[5,1]) + (arSS_A[2,7] * arMPC_Lambda[5,2]) + (arSS_A[3,7] * arMPC_Lambda[5,3]) + (arSS_A[4,7] * arMPC_Lambda[5,4]) + (arSS_A[5,7] * arMPC_Lambda[5,5]) + (arSS_A[6,7] * arMPC_Lambda[5,6]) + (arSS_A[7,7] * arMPC_Lambda[5,7]) + (arSS_A[8,7] * arMPC_Lambda[5,8]);
arMPC_Lambda[4,8] := 2.0 * arMPC_Q[8] * (arMPC_X_Hor[4,8] - arMPC_X_Ref[8]) + (arSS_A[1,8] * arMPC_Lambda[5,1]) + (arSS_A[2,8] * arMPC_Lambda[5,2]) + (arSS_A[3,8] * arMPC_Lambda[5,3]) + (arSS_A[4,8] * arMPC_Lambda[5,4]) + (arSS_A[5,8] * arMPC_Lambda[5,5]) + (arSS_A[6,8] * arMPC_Lambda[5,6]) + (arSS_A[7,8] * arMPC_Lambda[5,7]) + (arSS_A[8,8] * arMPC_Lambda[5,8]);
arMPC_GradU[4,1] := 2.0 * arMPC_R[1] * (arMPC_U_Hor[4,1] - arMPC_U_Ref[1]) + (arSS_B[1,1] * arMPC_Lambda[5,1]) + (arSS_B[2,1] * arMPC_Lambda[5,2]) + (arSS_B[3,1] * arMPC_Lambda[5,3]) + (arSS_B[4,1] * arMPC_Lambda[5,4]) + (arSS_B[5,1] * arMPC_Lambda[5,5]) + (arSS_B[6,1] * arMPC_Lambda[5,6]) + (arSS_B[7,1] * arMPC_Lambda[5,7]) + (arSS_B[8,1] * arMPC_Lambda[5,8]);
arMPC_U_Hor[4,1] := arMPC_U_Hor[4,1] - (rMPC_StepAlpha * arMPC_GradU[4,1]);
arMPC_U_Hor[4,1] := MAX(-100.0, MIN(100.0, arMPC_U_Hor[4,1])); (* Clamp valve 1 [%] *)
arMPC_GradU[4,2] := 2.0 * arMPC_R[2] * (arMPC_U_Hor[4,2] - arMPC_U_Ref[2]) + (arSS_B[1,2] * arMPC_Lambda[5,1]) + (arSS_B[2,2] * arMPC_Lambda[5,2]) + (arSS_B[3,2] * arMPC_Lambda[5,3]) + (arSS_B[4,2] * arMPC_Lambda[5,4]) + (arSS_B[5,2] * arMPC_Lambda[5,5]) + (arSS_B[6,2] * arMPC_Lambda[5,6]) + (arSS_B[7,2] * arMPC_Lambda[5,7]) + (arSS_B[8,2] * arMPC_Lambda[5,8]);
arMPC_U_Hor[4,2] := arMPC_U_Hor[4,2] - (rMPC_StepAlpha * arMPC_GradU[4,2]);
arMPC_U_Hor[4,2] := MAX(-100.0, MIN(100.0, arMPC_U_Hor[4,2])); (* Clamp valve 2 [%] *)
arMPC_GradU[4,3] := 2.0 * arMPC_R[3] * (arMPC_U_Hor[4,3] - arMPC_U_Ref[3]) + (arSS_B[1,3] * arMPC_Lambda[5,1]) + (arSS_B[2,3] * arMPC_Lambda[5,2]) + (arSS_B[3,3] * arMPC_Lambda[5,3]) + (arSS_B[4,3] * arMPC_Lambda[5,4]) + (arSS_B[5,3] * arMPC_Lambda[5,5]) + (arSS_B[6,3] * arMPC_Lambda[5,6]) + (arSS_B[7,3] * arMPC_Lambda[5,7]) + (arSS_B[8,3] * arMPC_Lambda[5,8]);
arMPC_U_Hor[4,3] := arMPC_U_Hor[4,3] - (rMPC_StepAlpha * arMPC_GradU[4,3]);
arMPC_U_Hor[4,3] := MAX(-100.0, MIN(100.0, arMPC_U_Hor[4,3])); (* Clamp valve 3 [%] *)
arMPC_GradU[4,4] := 2.0 * arMPC_R[4] * (arMPC_U_Hor[4,4] - arMPC_U_Ref[4]) + (arSS_B[1,4] * arMPC_Lambda[5,1]) + (arSS_B[2,4] * arMPC_Lambda[5,2]) + (arSS_B[3,4] * arMPC_Lambda[5,3]) + (arSS_B[4,4] * arMPC_Lambda[5,4]) + (arSS_B[5,4] * arMPC_Lambda[5,5]) + (arSS_B[6,4] * arMPC_Lambda[5,6]) + (arSS_B[7,4] * arMPC_Lambda[5,7]) + (arSS_B[8,4] * arMPC_Lambda[5,8]);
arMPC_U_Hor[4,4] := arMPC_U_Hor[4,4] - (rMPC_StepAlpha * arMPC_GradU[4,4]);
arMPC_U_Hor[4,4] := MAX(-1.0, MIN(1.0, arMPC_U_Hor[4,4])); (* Clamp OLTC norm [-] *)

(* Sweep 3 Backward Adjoint & PGD Step k=3 *)
arMPC_Lambda[3,1] := 2.0 * arMPC_Q[1] * (arMPC_X_Hor[3,1] - arMPC_X_Ref[1]) + (arSS_A[1,1] * arMPC_Lambda[4,1]) + (arSS_A[2,1] * arMPC_Lambda[4,2]) + (arSS_A[3,1] * arMPC_Lambda[4,3]) + (arSS_A[4,1] * arMPC_Lambda[4,4]) + (arSS_A[5,1] * arMPC_Lambda[4,5]) + (arSS_A[6,1] * arMPC_Lambda[4,6]) + (arSS_A[7,1] * arMPC_Lambda[4,7]) + (arSS_A[8,1] * arMPC_Lambda[4,8]);
arMPC_Lambda[3,2] := 2.0 * arMPC_Q[2] * (arMPC_X_Hor[3,2] - arMPC_X_Ref[2]) + (arSS_A[1,2] * arMPC_Lambda[4,1]) + (arSS_A[2,2] * arMPC_Lambda[4,2]) + (arSS_A[3,2] * arMPC_Lambda[4,3]) + (arSS_A[4,2] * arMPC_Lambda[4,4]) + (arSS_A[5,2] * arMPC_Lambda[4,5]) + (arSS_A[6,2] * arMPC_Lambda[4,6]) + (arSS_A[7,2] * arMPC_Lambda[4,7]) + (arSS_A[8,2] * arMPC_Lambda[4,8]);
arMPC_Lambda[3,3] := 2.0 * arMPC_Q[3] * (arMPC_X_Hor[3,3] - arMPC_X_Ref[3]) + (arSS_A[1,3] * arMPC_Lambda[4,1]) + (arSS_A[2,3] * arMPC_Lambda[4,2]) + (arSS_A[3,3] * arMPC_Lambda[4,3]) + (arSS_A[4,3] * arMPC_Lambda[4,4]) + (arSS_A[5,3] * arMPC_Lambda[4,5]) + (arSS_A[6,3] * arMPC_Lambda[4,6]) + (arSS_A[7,3] * arMPC_Lambda[4,7]) + (arSS_A[8,3] * arMPC_Lambda[4,8]);
arMPC_Lambda[3,4] := 2.0 * arMPC_Q[4] * (arMPC_X_Hor[3,4] - arMPC_X_Ref[4]) + (arSS_A[1,4] * arMPC_Lambda[4,1]) + (arSS_A[2,4] * arMPC_Lambda[4,2]) + (arSS_A[3,4] * arMPC_Lambda[4,3]) + (arSS_A[4,4] * arMPC_Lambda[4,4]) + (arSS_A[5,4] * arMPC_Lambda[4,5]) + (arSS_A[6,4] * arMPC_Lambda[4,6]) + (arSS_A[7,4] * arMPC_Lambda[4,7]) + (arSS_A[8,4] * arMPC_Lambda[4,8]);
arMPC_Lambda[3,5] := 2.0 * arMPC_Q[5] * (arMPC_X_Hor[3,5] - arMPC_X_Ref[5]) + (arSS_A[1,5] * arMPC_Lambda[4,1]) + (arSS_A[2,5] * arMPC_Lambda[4,2]) + (arSS_A[3,5] * arMPC_Lambda[4,3]) + (arSS_A[4,5] * arMPC_Lambda[4,4]) + (arSS_A[5,5] * arMPC_Lambda[4,5]) + (arSS_A[6,5] * arMPC_Lambda[4,6]) + (arSS_A[7,5] * arMPC_Lambda[4,7]) + (arSS_A[8,5] * arMPC_Lambda[4,8]);
arMPC_Lambda[3,6] := 2.0 * arMPC_Q[6] * (arMPC_X_Hor[3,6] - arMPC_X_Ref[6]) + (arSS_A[1,6] * arMPC_Lambda[4,1]) + (arSS_A[2,6] * arMPC_Lambda[4,2]) + (arSS_A[3,6] * arMPC_Lambda[4,3]) + (arSS_A[4,6] * arMPC_Lambda[4,4]) + (arSS_A[5,6] * arMPC_Lambda[4,5]) + (arSS_A[6,6] * arMPC_Lambda[4,6]) + (arSS_A[7,6] * arMPC_Lambda[4,7]) + (arSS_A[8,6] * arMPC_Lambda[4,8]);
arMPC_Lambda[3,7] := 2.0 * arMPC_Q[7] * (arMPC_X_Hor[3,7] - arMPC_X_Ref[7]) + (arSS_A[1,7] * arMPC_Lambda[4,1]) + (arSS_A[2,7] * arMPC_Lambda[4,2]) + (arSS_A[3,7] * arMPC_Lambda[4,3]) + (arSS_A[4,7] * arMPC_Lambda[4,4]) + (arSS_A[5,7] * arMPC_Lambda[4,5]) + (arSS_A[6,7] * arMPC_Lambda[4,6]) + (arSS_A[7,7] * arMPC_Lambda[4,7]) + (arSS_A[8,7] * arMPC_Lambda[4,8]);
arMPC_Lambda[3,8] := 2.0 * arMPC_Q[8] * (arMPC_X_Hor[3,8] - arMPC_X_Ref[8]) + (arSS_A[1,8] * arMPC_Lambda[4,1]) + (arSS_A[2,8] * arMPC_Lambda[4,2]) + (arSS_A[3,8] * arMPC_Lambda[4,3]) + (arSS_A[4,8] * arMPC_Lambda[4,4]) + (arSS_A[5,8] * arMPC_Lambda[4,5]) + (arSS_A[6,8] * arMPC_Lambda[4,6]) + (arSS_A[7,8] * arMPC_Lambda[4,7]) + (arSS_A[8,8] * arMPC_Lambda[4,8]);
arMPC_GradU[3,1] := 2.0 * arMPC_R[1] * (arMPC_U_Hor[3,1] - arMPC_U_Ref[1]) + (arSS_B[1,1] * arMPC_Lambda[4,1]) + (arSS_B[2,1] * arMPC_Lambda[4,2]) + (arSS_B[3,1] * arMPC_Lambda[4,3]) + (arSS_B[4,1] * arMPC_Lambda[4,4]) + (arSS_B[5,1] * arMPC_Lambda[4,5]) + (arSS_B[6,1] * arMPC_Lambda[4,6]) + (arSS_B[7,1] * arMPC_Lambda[4,7]) + (arSS_B[8,1] * arMPC_Lambda[4,8]);
arMPC_U_Hor[3,1] := arMPC_U_Hor[3,1] - (rMPC_StepAlpha * arMPC_GradU[3,1]);
arMPC_U_Hor[3,1] := MAX(-100.0, MIN(100.0, arMPC_U_Hor[3,1])); (* Clamp valve 1 [%] *)
arMPC_GradU[3,2] := 2.0 * arMPC_R[2] * (arMPC_U_Hor[3,2] - arMPC_U_Ref[2]) + (arSS_B[1,2] * arMPC_Lambda[4,1]) + (arSS_B[2,2] * arMPC_Lambda[4,2]) + (arSS_B[3,2] * arMPC_Lambda[4,3]) + (arSS_B[4,2] * arMPC_Lambda[4,4]) + (arSS_B[5,2] * arMPC_Lambda[4,5]) + (arSS_B[6,2] * arMPC_Lambda[4,6]) + (arSS_B[7,2] * arMPC_Lambda[4,7]) + (arSS_B[8,2] * arMPC_Lambda[4,8]);
arMPC_U_Hor[3,2] := arMPC_U_Hor[3,2] - (rMPC_StepAlpha * arMPC_GradU[3,2]);
arMPC_U_Hor[3,2] := MAX(-100.0, MIN(100.0, arMPC_U_Hor[3,2])); (* Clamp valve 2 [%] *)
arMPC_GradU[3,3] := 2.0 * arMPC_R[3] * (arMPC_U_Hor[3,3] - arMPC_U_Ref[3]) + (arSS_B[1,3] * arMPC_Lambda[4,1]) + (arSS_B[2,3] * arMPC_Lambda[4,2]) + (arSS_B[3,3] * arMPC_Lambda[4,3]) + (arSS_B[4,3] * arMPC_Lambda[4,4]) + (arSS_B[5,3] * arMPC_Lambda[4,5]) + (arSS_B[6,3] * arMPC_Lambda[4,6]) + (arSS_B[7,3] * arMPC_Lambda[4,7]) + (arSS_B[8,3] * arMPC_Lambda[4,8]);
arMPC_U_Hor[3,3] := arMPC_U_Hor[3,3] - (rMPC_StepAlpha * arMPC_GradU[3,3]);
arMPC_U_Hor[3,3] := MAX(-100.0, MIN(100.0, arMPC_U_Hor[3,3])); (* Clamp valve 3 [%] *)
arMPC_GradU[3,4] := 2.0 * arMPC_R[4] * (arMPC_U_Hor[3,4] - arMPC_U_Ref[4]) + (arSS_B[1,4] * arMPC_Lambda[4,1]) + (arSS_B[2,4] * arMPC_Lambda[4,2]) + (arSS_B[3,4] * arMPC_Lambda[4,3]) + (arSS_B[4,4] * arMPC_Lambda[4,4]) + (arSS_B[5,4] * arMPC_Lambda[4,5]) + (arSS_B[6,4] * arMPC_Lambda[4,6]) + (arSS_B[7,4] * arMPC_Lambda[4,7]) + (arSS_B[8,4] * arMPC_Lambda[4,8]);
arMPC_U_Hor[3,4] := arMPC_U_Hor[3,4] - (rMPC_StepAlpha * arMPC_GradU[3,4]);
arMPC_U_Hor[3,4] := MAX(-1.0, MIN(1.0, arMPC_U_Hor[3,4])); (* Clamp OLTC norm [-] *)

(* Sweep 3 Backward Adjoint & PGD Step k=2 *)
arMPC_Lambda[2,1] := 2.0 * arMPC_Q[1] * (arMPC_X_Hor[2,1] - arMPC_X_Ref[1]) + (arSS_A[1,1] * arMPC_Lambda[3,1]) + (arSS_A[2,1] * arMPC_Lambda[3,2]) + (arSS_A[3,1] * arMPC_Lambda[3,3]) + (arSS_A[4,1] * arMPC_Lambda[3,4]) + (arSS_A[5,1] * arMPC_Lambda[3,5]) + (arSS_A[6,1] * arMPC_Lambda[3,6]) + (arSS_A[7,1] * arMPC_Lambda[3,7]) + (arSS_A[8,1] * arMPC_Lambda[3,8]);
arMPC_Lambda[2,2] := 2.0 * arMPC_Q[2] * (arMPC_X_Hor[2,2] - arMPC_X_Ref[2]) + (arSS_A[1,2] * arMPC_Lambda[3,1]) + (arSS_A[2,2] * arMPC_Lambda[3,2]) + (arSS_A[3,2] * arMPC_Lambda[3,3]) + (arSS_A[4,2] * arMPC_Lambda[3,4]) + (arSS_A[5,2] * arMPC_Lambda[3,5]) + (arSS_A[6,2] * arMPC_Lambda[3,6]) + (arSS_A[7,2] * arMPC_Lambda[3,7]) + (arSS_A[8,2] * arMPC_Lambda[3,8]);
arMPC_Lambda[2,3] := 2.0 * arMPC_Q[3] * (arMPC_X_Hor[2,3] - arMPC_X_Ref[3]) + (arSS_A[1,3] * arMPC_Lambda[3,1]) + (arSS_A[2,3] * arMPC_Lambda[3,2]) + (arSS_A[3,3] * arMPC_Lambda[3,3]) + (arSS_A[4,3] * arMPC_Lambda[3,4]) + (arSS_A[5,3] * arMPC_Lambda[3,5]) + (arSS_A[6,3] * arMPC_Lambda[3,6]) + (arSS_A[7,3] * arMPC_Lambda[3,7]) + (arSS_A[8,3] * arMPC_Lambda[3,8]);
arMPC_Lambda[2,4] := 2.0 * arMPC_Q[4] * (arMPC_X_Hor[2,4] - arMPC_X_Ref[4]) + (arSS_A[1,4] * arMPC_Lambda[3,1]) + (arSS_A[2,4] * arMPC_Lambda[3,2]) + (arSS_A[3,4] * arMPC_Lambda[3,3]) + (arSS_A[4,4] * arMPC_Lambda[3,4]) + (arSS_A[5,4] * arMPC_Lambda[3,5]) + (arSS_A[6,4] * arMPC_Lambda[3,6]) + (arSS_A[7,4] * arMPC_Lambda[3,7]) + (arSS_A[8,4] * arMPC_Lambda[3,8]);
arMPC_Lambda[2,5] := 2.0 * arMPC_Q[5] * (arMPC_X_Hor[2,5] - arMPC_X_Ref[5]) + (arSS_A[1,5] * arMPC_Lambda[3,1]) + (arSS_A[2,5] * arMPC_Lambda[3,2]) + (arSS_A[3,5] * arMPC_Lambda[3,3]) + (arSS_A[4,5] * arMPC_Lambda[3,4]) + (arSS_A[5,5] * arMPC_Lambda[3,5]) + (arSS_A[6,5] * arMPC_Lambda[3,6]) + (arSS_A[7,5] * arMPC_Lambda[3,7]) + (arSS_A[8,5] * arMPC_Lambda[3,8]);
arMPC_Lambda[2,6] := 2.0 * arMPC_Q[6] * (arMPC_X_Hor[2,6] - arMPC_X_Ref[6]) + (arSS_A[1,6] * arMPC_Lambda[3,1]) + (arSS_A[2,6] * arMPC_Lambda[3,2]) + (arSS_A[3,6] * arMPC_Lambda[3,3]) + (arSS_A[4,6] * arMPC_Lambda[3,4]) + (arSS_A[5,6] * arMPC_Lambda[3,5]) + (arSS_A[6,6] * arMPC_Lambda[3,6]) + (arSS_A[7,6] * arMPC_Lambda[3,7]) + (arSS_A[8,6] * arMPC_Lambda[3,8]);
arMPC_Lambda[2,7] := 2.0 * arMPC_Q[7] * (arMPC_X_Hor[2,7] - arMPC_X_Ref[7]) + (arSS_A[1,7] * arMPC_Lambda[3,1]) + (arSS_A[2,7] * arMPC_Lambda[3,2]) + (arSS_A[3,7] * arMPC_Lambda[3,3]) + (arSS_A[4,7] * arMPC_Lambda[3,4]) + (arSS_A[5,7] * arMPC_Lambda[3,5]) + (arSS_A[6,7] * arMPC_Lambda[3,6]) + (arSS_A[7,7] * arMPC_Lambda[3,7]) + (arSS_A[8,7] * arMPC_Lambda[3,8]);
arMPC_Lambda[2,8] := 2.0 * arMPC_Q[8] * (arMPC_X_Hor[2,8] - arMPC_X_Ref[8]) + (arSS_A[1,8] * arMPC_Lambda[3,1]) + (arSS_A[2,8] * arMPC_Lambda[3,2]) + (arSS_A[3,8] * arMPC_Lambda[3,3]) + (arSS_A[4,8] * arMPC_Lambda[3,4]) + (arSS_A[5,8] * arMPC_Lambda[3,5]) + (arSS_A[6,8] * arMPC_Lambda[3,6]) + (arSS_A[7,8] * arMPC_Lambda[3,7]) + (arSS_A[8,8] * arMPC_Lambda[3,8]);
arMPC_GradU[2,1] := 2.0 * arMPC_R[1] * (arMPC_U_Hor[2,1] - arMPC_U_Ref[1]) + (arSS_B[1,1] * arMPC_Lambda[3,1]) + (arSS_B[2,1] * arMPC_Lambda[3,2]) + (arSS_B[3,1] * arMPC_Lambda[3,3]) + (arSS_B[4,1] * arMPC_Lambda[3,4]) + (arSS_B[5,1] * arMPC_Lambda[3,5]) + (arSS_B[6,1] * arMPC_Lambda[3,6]) + (arSS_B[7,1] * arMPC_Lambda[3,7]) + (arSS_B[8,1] * arMPC_Lambda[3,8]);
arMPC_U_Hor[2,1] := arMPC_U_Hor[2,1] - (rMPC_StepAlpha * arMPC_GradU[2,1]);
arMPC_U_Hor[2,1] := MAX(-100.0, MIN(100.0, arMPC_U_Hor[2,1])); (* Clamp valve 1 [%] *)
arMPC_GradU[2,2] := 2.0 * arMPC_R[2] * (arMPC_U_Hor[2,2] - arMPC_U_Ref[2]) + (arSS_B[1,2] * arMPC_Lambda[3,1]) + (arSS_B[2,2] * arMPC_Lambda[3,2]) + (arSS_B[3,2] * arMPC_Lambda[3,3]) + (arSS_B[4,2] * arMPC_Lambda[3,4]) + (arSS_B[5,2] * arMPC_Lambda[3,5]) + (arSS_B[6,2] * arMPC_Lambda[3,6]) + (arSS_B[7,2] * arMPC_Lambda[3,7]) + (arSS_B[8,2] * arMPC_Lambda[3,8]);
arMPC_U_Hor[2,2] := arMPC_U_Hor[2,2] - (rMPC_StepAlpha * arMPC_GradU[2,2]);
arMPC_U_Hor[2,2] := MAX(-100.0, MIN(100.0, arMPC_U_Hor[2,2])); (* Clamp valve 2 [%] *)
arMPC_GradU[2,3] := 2.0 * arMPC_R[3] * (arMPC_U_Hor[2,3] - arMPC_U_Ref[3]) + (arSS_B[1,3] * arMPC_Lambda[3,1]) + (arSS_B[2,3] * arMPC_Lambda[3,2]) + (arSS_B[3,3] * arMPC_Lambda[3,3]) + (arSS_B[4,3] * arMPC_Lambda[3,4]) + (arSS_B[5,3] * arMPC_Lambda[3,5]) + (arSS_B[6,3] * arMPC_Lambda[3,6]) + (arSS_B[7,3] * arMPC_Lambda[3,7]) + (arSS_B[8,3] * arMPC_Lambda[3,8]);
arMPC_U_Hor[2,3] := arMPC_U_Hor[2,3] - (rMPC_StepAlpha * arMPC_GradU[2,3]);
arMPC_U_Hor[2,3] := MAX(-100.0, MIN(100.0, arMPC_U_Hor[2,3])); (* Clamp valve 3 [%] *)
arMPC_GradU[2,4] := 2.0 * arMPC_R[4] * (arMPC_U_Hor[2,4] - arMPC_U_Ref[4]) + (arSS_B[1,4] * arMPC_Lambda[3,1]) + (arSS_B[2,4] * arMPC_Lambda[3,2]) + (arSS_B[3,4] * arMPC_Lambda[3,3]) + (arSS_B[4,4] * arMPC_Lambda[3,4]) + (arSS_B[5,4] * arMPC_Lambda[3,5]) + (arSS_B[6,4] * arMPC_Lambda[3,6]) + (arSS_B[7,4] * arMPC_Lambda[3,7]) + (arSS_B[8,4] * arMPC_Lambda[3,8]);
arMPC_U_Hor[2,4] := arMPC_U_Hor[2,4] - (rMPC_StepAlpha * arMPC_GradU[2,4]);
arMPC_U_Hor[2,4] := MAX(-1.0, MIN(1.0, arMPC_U_Hor[2,4])); (* Clamp OLTC norm [-] *)

(* Sweep 3 Backward Adjoint & PGD Step k=1 *)
arMPC_Lambda[1,1] := 2.0 * arMPC_Q[1] * (arMPC_X_Hor[1,1] - arMPC_X_Ref[1]) + (arSS_A[1,1] * arMPC_Lambda[2,1]) + (arSS_A[2,1] * arMPC_Lambda[2,2]) + (arSS_A[3,1] * arMPC_Lambda[2,3]) + (arSS_A[4,1] * arMPC_Lambda[2,4]) + (arSS_A[5,1] * arMPC_Lambda[2,5]) + (arSS_A[6,1] * arMPC_Lambda[2,6]) + (arSS_A[7,1] * arMPC_Lambda[2,7]) + (arSS_A[8,1] * arMPC_Lambda[2,8]);
arMPC_Lambda[1,2] := 2.0 * arMPC_Q[2] * (arMPC_X_Hor[1,2] - arMPC_X_Ref[2]) + (arSS_A[1,2] * arMPC_Lambda[2,1]) + (arSS_A[2,2] * arMPC_Lambda[2,2]) + (arSS_A[3,2] * arMPC_Lambda[2,3]) + (arSS_A[4,2] * arMPC_Lambda[2,4]) + (arSS_A[5,2] * arMPC_Lambda[2,5]) + (arSS_A[6,2] * arMPC_Lambda[2,6]) + (arSS_A[7,2] * arMPC_Lambda[2,7]) + (arSS_A[8,2] * arMPC_Lambda[2,8]);
arMPC_Lambda[1,3] := 2.0 * arMPC_Q[3] * (arMPC_X_Hor[1,3] - arMPC_X_Ref[3]) + (arSS_A[1,3] * arMPC_Lambda[2,1]) + (arSS_A[2,3] * arMPC_Lambda[2,2]) + (arSS_A[3,3] * arMPC_Lambda[2,3]) + (arSS_A[4,3] * arMPC_Lambda[2,4]) + (arSS_A[5,3] * arMPC_Lambda[2,5]) + (arSS_A[6,3] * arMPC_Lambda[2,6]) + (arSS_A[7,3] * arMPC_Lambda[2,7]) + (arSS_A[8,3] * arMPC_Lambda[2,8]);
arMPC_Lambda[1,4] := 2.0 * arMPC_Q[4] * (arMPC_X_Hor[1,4] - arMPC_X_Ref[4]) + (arSS_A[1,4] * arMPC_Lambda[2,1]) + (arSS_A[2,4] * arMPC_Lambda[2,2]) + (arSS_A[3,4] * arMPC_Lambda[2,3]) + (arSS_A[4,4] * arMPC_Lambda[2,4]) + (arSS_A[5,4] * arMPC_Lambda[2,5]) + (arSS_A[6,4] * arMPC_Lambda[2,6]) + (arSS_A[7,4] * arMPC_Lambda[2,7]) + (arSS_A[8,4] * arMPC_Lambda[2,8]);
arMPC_Lambda[1,5] := 2.0 * arMPC_Q[5] * (arMPC_X_Hor[1,5] - arMPC_X_Ref[5]) + (arSS_A[1,5] * arMPC_Lambda[2,1]) + (arSS_A[2,5] * arMPC_Lambda[2,2]) + (arSS_A[3,5] * arMPC_Lambda[2,3]) + (arSS_A[4,5] * arMPC_Lambda[2,4]) + (arSS_A[5,5] * arMPC_Lambda[2,5]) + (arSS_A[6,5] * arMPC_Lambda[2,6]) + (arSS_A[7,5] * arMPC_Lambda[2,7]) + (arSS_A[8,5] * arMPC_Lambda[2,8]);
arMPC_Lambda[1,6] := 2.0 * arMPC_Q[6] * (arMPC_X_Hor[1,6] - arMPC_X_Ref[6]) + (arSS_A[1,6] * arMPC_Lambda[2,1]) + (arSS_A[2,6] * arMPC_Lambda[2,2]) + (arSS_A[3,6] * arMPC_Lambda[2,3]) + (arSS_A[4,6] * arMPC_Lambda[2,4]) + (arSS_A[5,6] * arMPC_Lambda[2,5]) + (arSS_A[6,6] * arMPC_Lambda[2,6]) + (arSS_A[7,6] * arMPC_Lambda[2,7]) + (arSS_A[8,6] * arMPC_Lambda[2,8]);
arMPC_Lambda[1,7] := 2.0 * arMPC_Q[7] * (arMPC_X_Hor[1,7] - arMPC_X_Ref[7]) + (arSS_A[1,7] * arMPC_Lambda[2,1]) + (arSS_A[2,7] * arMPC_Lambda[2,2]) + (arSS_A[3,7] * arMPC_Lambda[2,3]) + (arSS_A[4,7] * arMPC_Lambda[2,4]) + (arSS_A[5,7] * arMPC_Lambda[2,5]) + (arSS_A[6,7] * arMPC_Lambda[2,6]) + (arSS_A[7,7] * arMPC_Lambda[2,7]) + (arSS_A[8,7] * arMPC_Lambda[2,8]);
arMPC_Lambda[1,8] := 2.0 * arMPC_Q[8] * (arMPC_X_Hor[1,8] - arMPC_X_Ref[8]) + (arSS_A[1,8] * arMPC_Lambda[2,1]) + (arSS_A[2,8] * arMPC_Lambda[2,2]) + (arSS_A[3,8] * arMPC_Lambda[2,3]) + (arSS_A[4,8] * arMPC_Lambda[2,4]) + (arSS_A[5,8] * arMPC_Lambda[2,5]) + (arSS_A[6,8] * arMPC_Lambda[2,6]) + (arSS_A[7,8] * arMPC_Lambda[2,7]) + (arSS_A[8,8] * arMPC_Lambda[2,8]);
arMPC_GradU[1,1] := 2.0 * arMPC_R[1] * (arMPC_U_Hor[1,1] - arMPC_U_Ref[1]) + (arSS_B[1,1] * arMPC_Lambda[2,1]) + (arSS_B[2,1] * arMPC_Lambda[2,2]) + (arSS_B[3,1] * arMPC_Lambda[2,3]) + (arSS_B[4,1] * arMPC_Lambda[2,4]) + (arSS_B[5,1] * arMPC_Lambda[2,5]) + (arSS_B[6,1] * arMPC_Lambda[2,6]) + (arSS_B[7,1] * arMPC_Lambda[2,7]) + (arSS_B[8,1] * arMPC_Lambda[2,8]);
arMPC_U_Hor[1,1] := arMPC_U_Hor[1,1] - (rMPC_StepAlpha * arMPC_GradU[1,1]);
arMPC_U_Hor[1,1] := MAX(-100.0, MIN(100.0, arMPC_U_Hor[1,1])); (* Clamp valve 1 [%] *)
arMPC_GradU[1,2] := 2.0 * arMPC_R[2] * (arMPC_U_Hor[1,2] - arMPC_U_Ref[2]) + (arSS_B[1,2] * arMPC_Lambda[2,1]) + (arSS_B[2,2] * arMPC_Lambda[2,2]) + (arSS_B[3,2] * arMPC_Lambda[2,3]) + (arSS_B[4,2] * arMPC_Lambda[2,4]) + (arSS_B[5,2] * arMPC_Lambda[2,5]) + (arSS_B[6,2] * arMPC_Lambda[2,6]) + (arSS_B[7,2] * arMPC_Lambda[2,7]) + (arSS_B[8,2] * arMPC_Lambda[2,8]);
arMPC_U_Hor[1,2] := arMPC_U_Hor[1,2] - (rMPC_StepAlpha * arMPC_GradU[1,2]);
arMPC_U_Hor[1,2] := MAX(-100.0, MIN(100.0, arMPC_U_Hor[1,2])); (* Clamp valve 2 [%] *)
arMPC_GradU[1,3] := 2.0 * arMPC_R[3] * (arMPC_U_Hor[1,3] - arMPC_U_Ref[3]) + (arSS_B[1,3] * arMPC_Lambda[2,1]) + (arSS_B[2,3] * arMPC_Lambda[2,2]) + (arSS_B[3,3] * arMPC_Lambda[2,3]) + (arSS_B[4,3] * arMPC_Lambda[2,4]) + (arSS_B[5,3] * arMPC_Lambda[2,5]) + (arSS_B[6,3] * arMPC_Lambda[2,6]) + (arSS_B[7,3] * arMPC_Lambda[2,7]) + (arSS_B[8,3] * arMPC_Lambda[2,8]);
arMPC_U_Hor[1,3] := arMPC_U_Hor[1,3] - (rMPC_StepAlpha * arMPC_GradU[1,3]);
arMPC_U_Hor[1,3] := MAX(-100.0, MIN(100.0, arMPC_U_Hor[1,3])); (* Clamp valve 3 [%] *)
arMPC_GradU[1,4] := 2.0 * arMPC_R[4] * (arMPC_U_Hor[1,4] - arMPC_U_Ref[4]) + (arSS_B[1,4] * arMPC_Lambda[2,1]) + (arSS_B[2,4] * arMPC_Lambda[2,2]) + (arSS_B[3,4] * arMPC_Lambda[2,3]) + (arSS_B[4,4] * arMPC_Lambda[2,4]) + (arSS_B[5,4] * arMPC_Lambda[2,5]) + (arSS_B[6,4] * arMPC_Lambda[2,6]) + (arSS_B[7,4] * arMPC_Lambda[2,7]) + (arSS_B[8,4] * arMPC_Lambda[2,8]);
arMPC_U_Hor[1,4] := arMPC_U_Hor[1,4] - (rMPC_StepAlpha * arMPC_GradU[1,4]);
arMPC_U_Hor[1,4] := MAX(-1.0, MIN(1.0, arMPC_U_Hor[1,4])); (* Clamp OLTC norm [-] *)

(* Sweep 3 Backward Adjoint & PGD Step k=0 *)
arMPC_Lambda[0,1] := 2.0 * arMPC_Q[1] * (arMPC_X_Hor[0,1] - arMPC_X_Ref[1]) + (arSS_A[1,1] * arMPC_Lambda[1,1]) + (arSS_A[2,1] * arMPC_Lambda[1,2]) + (arSS_A[3,1] * arMPC_Lambda[1,3]) + (arSS_A[4,1] * arMPC_Lambda[1,4]) + (arSS_A[5,1] * arMPC_Lambda[1,5]) + (arSS_A[6,1] * arMPC_Lambda[1,6]) + (arSS_A[7,1] * arMPC_Lambda[1,7]) + (arSS_A[8,1] * arMPC_Lambda[1,8]);
arMPC_Lambda[0,2] := 2.0 * arMPC_Q[2] * (arMPC_X_Hor[0,2] - arMPC_X_Ref[2]) + (arSS_A[1,2] * arMPC_Lambda[1,1]) + (arSS_A[2,2] * arMPC_Lambda[1,2]) + (arSS_A[3,2] * arMPC_Lambda[1,3]) + (arSS_A[4,2] * arMPC_Lambda[1,4]) + (arSS_A[5,2] * arMPC_Lambda[1,5]) + (arSS_A[6,2] * arMPC_Lambda[1,6]) + (arSS_A[7,2] * arMPC_Lambda[1,7]) + (arSS_A[8,2] * arMPC_Lambda[1,8]);
arMPC_Lambda[0,3] := 2.0 * arMPC_Q[3] * (arMPC_X_Hor[0,3] - arMPC_X_Ref[3]) + (arSS_A[1,3] * arMPC_Lambda[1,1]) + (arSS_A[2,3] * arMPC_Lambda[1,2]) + (arSS_A[3,3] * arMPC_Lambda[1,3]) + (arSS_A[4,3] * arMPC_Lambda[1,4]) + (arSS_A[5,3] * arMPC_Lambda[1,5]) + (arSS_A[6,3] * arMPC_Lambda[1,6]) + (arSS_A[7,3] * arMPC_Lambda[1,7]) + (arSS_A[8,3] * arMPC_Lambda[1,8]);
arMPC_Lambda[0,4] := 2.0 * arMPC_Q[4] * (arMPC_X_Hor[0,4] - arMPC_X_Ref[4]) + (arSS_A[1,4] * arMPC_Lambda[1,1]) + (arSS_A[2,4] * arMPC_Lambda[1,2]) + (arSS_A[3,4] * arMPC_Lambda[1,3]) + (arSS_A[4,4] * arMPC_Lambda[1,4]) + (arSS_A[5,4] * arMPC_Lambda[1,5]) + (arSS_A[6,4] * arMPC_Lambda[1,6]) + (arSS_A[7,4] * arMPC_Lambda[1,7]) + (arSS_A[8,4] * arMPC_Lambda[1,8]);
arMPC_Lambda[0,5] := 2.0 * arMPC_Q[5] * (arMPC_X_Hor[0,5] - arMPC_X_Ref[5]) + (arSS_A[1,5] * arMPC_Lambda[1,1]) + (arSS_A[2,5] * arMPC_Lambda[1,2]) + (arSS_A[3,5] * arMPC_Lambda[1,3]) + (arSS_A[4,5] * arMPC_Lambda[1,4]) + (arSS_A[5,5] * arMPC_Lambda[1,5]) + (arSS_A[6,5] * arMPC_Lambda[1,6]) + (arSS_A[7,5] * arMPC_Lambda[1,7]) + (arSS_A[8,5] * arMPC_Lambda[1,8]);
arMPC_Lambda[0,6] := 2.0 * arMPC_Q[6] * (arMPC_X_Hor[0,6] - arMPC_X_Ref[6]) + (arSS_A[1,6] * arMPC_Lambda[1,1]) + (arSS_A[2,6] * arMPC_Lambda[1,2]) + (arSS_A[3,6] * arMPC_Lambda[1,3]) + (arSS_A[4,6] * arMPC_Lambda[1,4]) + (arSS_A[5,6] * arMPC_Lambda[1,5]) + (arSS_A[6,6] * arMPC_Lambda[1,6]) + (arSS_A[7,6] * arMPC_Lambda[1,7]) + (arSS_A[8,6] * arMPC_Lambda[1,8]);
arMPC_Lambda[0,7] := 2.0 * arMPC_Q[7] * (arMPC_X_Hor[0,7] - arMPC_X_Ref[7]) + (arSS_A[1,7] * arMPC_Lambda[1,1]) + (arSS_A[2,7] * arMPC_Lambda[1,2]) + (arSS_A[3,7] * arMPC_Lambda[1,3]) + (arSS_A[4,7] * arMPC_Lambda[1,4]) + (arSS_A[5,7] * arMPC_Lambda[1,5]) + (arSS_A[6,7] * arMPC_Lambda[1,6]) + (arSS_A[7,7] * arMPC_Lambda[1,7]) + (arSS_A[8,7] * arMPC_Lambda[1,8]);
arMPC_Lambda[0,8] := 2.0 * arMPC_Q[8] * (arMPC_X_Hor[0,8] - arMPC_X_Ref[8]) + (arSS_A[1,8] * arMPC_Lambda[1,1]) + (arSS_A[2,8] * arMPC_Lambda[1,2]) + (arSS_A[3,8] * arMPC_Lambda[1,3]) + (arSS_A[4,8] * arMPC_Lambda[1,4]) + (arSS_A[5,8] * arMPC_Lambda[1,5]) + (arSS_A[6,8] * arMPC_Lambda[1,6]) + (arSS_A[7,8] * arMPC_Lambda[1,7]) + (arSS_A[8,8] * arMPC_Lambda[1,8]);
arMPC_GradU[0,1] := 2.0 * arMPC_R[1] * (arMPC_U_Hor[0,1] - arMPC_U_Ref[1]) + (arSS_B[1,1] * arMPC_Lambda[1,1]) + (arSS_B[2,1] * arMPC_Lambda[1,2]) + (arSS_B[3,1] * arMPC_Lambda[1,3]) + (arSS_B[4,1] * arMPC_Lambda[1,4]) + (arSS_B[5,1] * arMPC_Lambda[1,5]) + (arSS_B[6,1] * arMPC_Lambda[1,6]) + (arSS_B[7,1] * arMPC_Lambda[1,7]) + (arSS_B[8,1] * arMPC_Lambda[1,8]);
arMPC_U_Hor[0,1] := arMPC_U_Hor[0,1] - (rMPC_StepAlpha * arMPC_GradU[0,1]);
arMPC_U_Hor[0,1] := MAX(-100.0, MIN(100.0, arMPC_U_Hor[0,1])); (* Clamp valve 1 [%] *)
arMPC_GradU[0,2] := 2.0 * arMPC_R[2] * (arMPC_U_Hor[0,2] - arMPC_U_Ref[2]) + (arSS_B[1,2] * arMPC_Lambda[1,1]) + (arSS_B[2,2] * arMPC_Lambda[1,2]) + (arSS_B[3,2] * arMPC_Lambda[1,3]) + (arSS_B[4,2] * arMPC_Lambda[1,4]) + (arSS_B[5,2] * arMPC_Lambda[1,5]) + (arSS_B[6,2] * arMPC_Lambda[1,6]) + (arSS_B[7,2] * arMPC_Lambda[1,7]) + (arSS_B[8,2] * arMPC_Lambda[1,8]);
arMPC_U_Hor[0,2] := arMPC_U_Hor[0,2] - (rMPC_StepAlpha * arMPC_GradU[0,2]);
arMPC_U_Hor[0,2] := MAX(-100.0, MIN(100.0, arMPC_U_Hor[0,2])); (* Clamp valve 2 [%] *)
arMPC_GradU[0,3] := 2.0 * arMPC_R[3] * (arMPC_U_Hor[0,3] - arMPC_U_Ref[3]) + (arSS_B[1,3] * arMPC_Lambda[1,1]) + (arSS_B[2,3] * arMPC_Lambda[1,2]) + (arSS_B[3,3] * arMPC_Lambda[1,3]) + (arSS_B[4,3] * arMPC_Lambda[1,4]) + (arSS_B[5,3] * arMPC_Lambda[1,5]) + (arSS_B[6,3] * arMPC_Lambda[1,6]) + (arSS_B[7,3] * arMPC_Lambda[1,7]) + (arSS_B[8,3] * arMPC_Lambda[1,8]);
arMPC_U_Hor[0,3] := arMPC_U_Hor[0,3] - (rMPC_StepAlpha * arMPC_GradU[0,3]);
arMPC_U_Hor[0,3] := MAX(-100.0, MIN(100.0, arMPC_U_Hor[0,3])); (* Clamp valve 3 [%] *)
arMPC_GradU[0,4] := 2.0 * arMPC_R[4] * (arMPC_U_Hor[0,4] - arMPC_U_Ref[4]) + (arSS_B[1,4] * arMPC_Lambda[1,1]) + (arSS_B[2,4] * arMPC_Lambda[1,2]) + (arSS_B[3,4] * arMPC_Lambda[1,3]) + (arSS_B[4,4] * arMPC_Lambda[1,4]) + (arSS_B[5,4] * arMPC_Lambda[1,5]) + (arSS_B[6,4] * arMPC_Lambda[1,6]) + (arSS_B[7,4] * arMPC_Lambda[1,7]) + (arSS_B[8,4] * arMPC_Lambda[1,8]);
arMPC_U_Hor[0,4] := arMPC_U_Hor[0,4] - (rMPC_StepAlpha * arMPC_GradU[0,4]);
arMPC_U_Hor[0,4] := MAX(-1.0, MIN(1.0, arMPC_U_Hor[0,4])); (* Clamp OLTC norm [-] *)

(* --- 3.3: Explicit Evaluation of Final N=8 Receding-Horizon Quadratic Cost J --- *)
rMPC_CostValue := 0.0;
rMPC_CostValue := rMPC_CostValue + (arMPC_Q[1] * (arMPC_X_Hor[0,1] - arMPC_X_Ref[1]) * (arMPC_X_Hor[0,1] - arMPC_X_Ref[1])) + (arMPC_Q[2] * (arMPC_X_Hor[0,2] - arMPC_X_Ref[2]) * (arMPC_X_Hor[0,2] - arMPC_X_Ref[2])) + (arMPC_Q[3] * (arMPC_X_Hor[0,3] - arMPC_X_Ref[3]) * (arMPC_X_Hor[0,3] - arMPC_X_Ref[3])) + (arMPC_Q[4] * (arMPC_X_Hor[0,4] - arMPC_X_Ref[4]) * (arMPC_X_Hor[0,4] - arMPC_X_Ref[4])) + (arMPC_Q[5] * (arMPC_X_Hor[0,5] - arMPC_X_Ref[5]) * (arMPC_X_Hor[0,5] - arMPC_X_Ref[5])) + (arMPC_Q[6] * (arMPC_X_Hor[0,6] - arMPC_X_Ref[6]) * (arMPC_X_Hor[0,6] - arMPC_X_Ref[6])) + (arMPC_Q[7] * (arMPC_X_Hor[0,7] - arMPC_X_Ref[7]) * (arMPC_X_Hor[0,7] - arMPC_X_Ref[7])) + (arMPC_Q[8] * (arMPC_X_Hor[0,8] - arMPC_X_Ref[8]) * (arMPC_X_Hor[0,8] - arMPC_X_Ref[8])) + (arMPC_R[1] * (arMPC_U_Hor[0,1] - arMPC_U_Ref[1]) * (arMPC_U_Hor[0,1] - arMPC_U_Ref[1])) + (arMPC_R[2] * (arMPC_U_Hor[0,2] - arMPC_U_Ref[2]) * (arMPC_U_Hor[0,2] - arMPC_U_Ref[2])) + (arMPC_R[3] * (arMPC_U_Hor[0,3] - arMPC_U_Ref[3]) * (arMPC_U_Hor[0,3] - arMPC_U_Ref[3])) + (arMPC_R[4] * (arMPC_U_Hor[0,4] - arMPC_U_Ref[4]) * (arMPC_U_Hor[0,4] - arMPC_U_Ref[4]));
rMPC_CostValue := rMPC_CostValue + (arMPC_Q[1] * (arMPC_X_Hor[1,1] - arMPC_X_Ref[1]) * (arMPC_X_Hor[1,1] - arMPC_X_Ref[1])) + (arMPC_Q[2] * (arMPC_X_Hor[1,2] - arMPC_X_Ref[2]) * (arMPC_X_Hor[1,2] - arMPC_X_Ref[2])) + (arMPC_Q[3] * (arMPC_X_Hor[1,3] - arMPC_X_Ref[3]) * (arMPC_X_Hor[1,3] - arMPC_X_Ref[3])) + (arMPC_Q[4] * (arMPC_X_Hor[1,4] - arMPC_X_Ref[4]) * (arMPC_X_Hor[1,4] - arMPC_X_Ref[4])) + (arMPC_Q[5] * (arMPC_X_Hor[1,5] - arMPC_X_Ref[5]) * (arMPC_X_Hor[1,5] - arMPC_X_Ref[5])) + (arMPC_Q[6] * (arMPC_X_Hor[1,6] - arMPC_X_Ref[6]) * (arMPC_X_Hor[1,6] - arMPC_X_Ref[6])) + (arMPC_Q[7] * (arMPC_X_Hor[1,7] - arMPC_X_Ref[7]) * (arMPC_X_Hor[1,7] - arMPC_X_Ref[7])) + (arMPC_Q[8] * (arMPC_X_Hor[1,8] - arMPC_X_Ref[8]) * (arMPC_X_Hor[1,8] - arMPC_X_Ref[8])) + (arMPC_R[1] * (arMPC_U_Hor[1,1] - arMPC_U_Ref[1]) * (arMPC_U_Hor[1,1] - arMPC_U_Ref[1])) + (arMPC_R[2] * (arMPC_U_Hor[1,2] - arMPC_U_Ref[2]) * (arMPC_U_Hor[1,2] - arMPC_U_Ref[2])) + (arMPC_R[3] * (arMPC_U_Hor[1,3] - arMPC_U_Ref[3]) * (arMPC_U_Hor[1,3] - arMPC_U_Ref[3])) + (arMPC_R[4] * (arMPC_U_Hor[1,4] - arMPC_U_Ref[4]) * (arMPC_U_Hor[1,4] - arMPC_U_Ref[4]));
rMPC_CostValue := rMPC_CostValue + (arMPC_Q[1] * (arMPC_X_Hor[2,1] - arMPC_X_Ref[1]) * (arMPC_X_Hor[2,1] - arMPC_X_Ref[1])) + (arMPC_Q[2] * (arMPC_X_Hor[2,2] - arMPC_X_Ref[2]) * (arMPC_X_Hor[2,2] - arMPC_X_Ref[2])) + (arMPC_Q[3] * (arMPC_X_Hor[2,3] - arMPC_X_Ref[3]) * (arMPC_X_Hor[2,3] - arMPC_X_Ref[3])) + (arMPC_Q[4] * (arMPC_X_Hor[2,4] - arMPC_X_Ref[4]) * (arMPC_X_Hor[2,4] - arMPC_X_Ref[4])) + (arMPC_Q[5] * (arMPC_X_Hor[2,5] - arMPC_X_Ref[5]) * (arMPC_X_Hor[2,5] - arMPC_X_Ref[5])) + (arMPC_Q[6] * (arMPC_X_Hor[2,6] - arMPC_X_Ref[6]) * (arMPC_X_Hor[2,6] - arMPC_X_Ref[6])) + (arMPC_Q[7] * (arMPC_X_Hor[2,7] - arMPC_X_Ref[7]) * (arMPC_X_Hor[2,7] - arMPC_X_Ref[7])) + (arMPC_Q[8] * (arMPC_X_Hor[2,8] - arMPC_X_Ref[8]) * (arMPC_X_Hor[2,8] - arMPC_X_Ref[8])) + (arMPC_R[1] * (arMPC_U_Hor[2,1] - arMPC_U_Ref[1]) * (arMPC_U_Hor[2,1] - arMPC_U_Ref[1])) + (arMPC_R[2] * (arMPC_U_Hor[2,2] - arMPC_U_Ref[2]) * (arMPC_U_Hor[2,2] - arMPC_U_Ref[2])) + (arMPC_R[3] * (arMPC_U_Hor[2,3] - arMPC_U_Ref[3]) * (arMPC_U_Hor[2,3] - arMPC_U_Ref[3])) + (arMPC_R[4] * (arMPC_U_Hor[2,4] - arMPC_U_Ref[4]) * (arMPC_U_Hor[2,4] - arMPC_U_Ref[4]));
rMPC_CostValue := rMPC_CostValue + (arMPC_Q[1] * (arMPC_X_Hor[3,1] - arMPC_X_Ref[1]) * (arMPC_X_Hor[3,1] - arMPC_X_Ref[1])) + (arMPC_Q[2] * (arMPC_X_Hor[3,2] - arMPC_X_Ref[2]) * (arMPC_X_Hor[3,2] - arMPC_X_Ref[2])) + (arMPC_Q[3] * (arMPC_X_Hor[3,3] - arMPC_X_Ref[3]) * (arMPC_X_Hor[3,3] - arMPC_X_Ref[3])) + (arMPC_Q[4] * (arMPC_X_Hor[3,4] - arMPC_X_Ref[4]) * (arMPC_X_Hor[3,4] - arMPC_X_Ref[4])) + (arMPC_Q[5] * (arMPC_X_Hor[3,5] - arMPC_X_Ref[5]) * (arMPC_X_Hor[3,5] - arMPC_X_Ref[5])) + (arMPC_Q[6] * (arMPC_X_Hor[3,6] - arMPC_X_Ref[6]) * (arMPC_X_Hor[3,6] - arMPC_X_Ref[6])) + (arMPC_Q[7] * (arMPC_X_Hor[3,7] - arMPC_X_Ref[7]) * (arMPC_X_Hor[3,7] - arMPC_X_Ref[7])) + (arMPC_Q[8] * (arMPC_X_Hor[3,8] - arMPC_X_Ref[8]) * (arMPC_X_Hor[3,8] - arMPC_X_Ref[8])) + (arMPC_R[1] * (arMPC_U_Hor[3,1] - arMPC_U_Ref[1]) * (arMPC_U_Hor[3,1] - arMPC_U_Ref[1])) + (arMPC_R[2] * (arMPC_U_Hor[3,2] - arMPC_U_Ref[2]) * (arMPC_U_Hor[3,2] - arMPC_U_Ref[2])) + (arMPC_R[3] * (arMPC_U_Hor[3,3] - arMPC_U_Ref[3]) * (arMPC_U_Hor[3,3] - arMPC_U_Ref[3])) + (arMPC_R[4] * (arMPC_U_Hor[3,4] - arMPC_U_Ref[4]) * (arMPC_U_Hor[3,4] - arMPC_U_Ref[4]));
rMPC_CostValue := rMPC_CostValue + (arMPC_Q[1] * (arMPC_X_Hor[4,1] - arMPC_X_Ref[1]) * (arMPC_X_Hor[4,1] - arMPC_X_Ref[1])) + (arMPC_Q[2] * (arMPC_X_Hor[4,2] - arMPC_X_Ref[2]) * (arMPC_X_Hor[4,2] - arMPC_X_Ref[2])) + (arMPC_Q[3] * (arMPC_X_Hor[4,3] - arMPC_X_Ref[3]) * (arMPC_X_Hor[4,3] - arMPC_X_Ref[3])) + (arMPC_Q[4] * (arMPC_X_Hor[4,4] - arMPC_X_Ref[4]) * (arMPC_X_Hor[4,4] - arMPC_X_Ref[4])) + (arMPC_Q[5] * (arMPC_X_Hor[4,5] - arMPC_X_Ref[5]) * (arMPC_X_Hor[4,5] - arMPC_X_Ref[5])) + (arMPC_Q[6] * (arMPC_X_Hor[4,6] - arMPC_X_Ref[6]) * (arMPC_X_Hor[4,6] - arMPC_X_Ref[6])) + (arMPC_Q[7] * (arMPC_X_Hor[4,7] - arMPC_X_Ref[7]) * (arMPC_X_Hor[4,7] - arMPC_X_Ref[7])) + (arMPC_Q[8] * (arMPC_X_Hor[4,8] - arMPC_X_Ref[8]) * (arMPC_X_Hor[4,8] - arMPC_X_Ref[8])) + (arMPC_R[1] * (arMPC_U_Hor[4,1] - arMPC_U_Ref[1]) * (arMPC_U_Hor[4,1] - arMPC_U_Ref[1])) + (arMPC_R[2] * (arMPC_U_Hor[4,2] - arMPC_U_Ref[2]) * (arMPC_U_Hor[4,2] - arMPC_U_Ref[2])) + (arMPC_R[3] * (arMPC_U_Hor[4,3] - arMPC_U_Ref[3]) * (arMPC_U_Hor[4,3] - arMPC_U_Ref[3])) + (arMPC_R[4] * (arMPC_U_Hor[4,4] - arMPC_U_Ref[4]) * (arMPC_U_Hor[4,4] - arMPC_U_Ref[4]));
rMPC_CostValue := rMPC_CostValue + (arMPC_Q[1] * (arMPC_X_Hor[5,1] - arMPC_X_Ref[1]) * (arMPC_X_Hor[5,1] - arMPC_X_Ref[1])) + (arMPC_Q[2] * (arMPC_X_Hor[5,2] - arMPC_X_Ref[2]) * (arMPC_X_Hor[5,2] - arMPC_X_Ref[2])) + (arMPC_Q[3] * (arMPC_X_Hor[5,3] - arMPC_X_Ref[3]) * (arMPC_X_Hor[5,3] - arMPC_X_Ref[3])) + (arMPC_Q[4] * (arMPC_X_Hor[5,4] - arMPC_X_Ref[4]) * (arMPC_X_Hor[5,4] - arMPC_X_Ref[4])) + (arMPC_Q[5] * (arMPC_X_Hor[5,5] - arMPC_X_Ref[5]) * (arMPC_X_Hor[5,5] - arMPC_X_Ref[5])) + (arMPC_Q[6] * (arMPC_X_Hor[5,6] - arMPC_X_Ref[6]) * (arMPC_X_Hor[5,6] - arMPC_X_Ref[6])) + (arMPC_Q[7] * (arMPC_X_Hor[5,7] - arMPC_X_Ref[7]) * (arMPC_X_Hor[5,7] - arMPC_X_Ref[7])) + (arMPC_Q[8] * (arMPC_X_Hor[5,8] - arMPC_X_Ref[8]) * (arMPC_X_Hor[5,8] - arMPC_X_Ref[8])) + (arMPC_R[1] * (arMPC_U_Hor[5,1] - arMPC_U_Ref[1]) * (arMPC_U_Hor[5,1] - arMPC_U_Ref[1])) + (arMPC_R[2] * (arMPC_U_Hor[5,2] - arMPC_U_Ref[2]) * (arMPC_U_Hor[5,2] - arMPC_U_Ref[2])) + (arMPC_R[3] * (arMPC_U_Hor[5,3] - arMPC_U_Ref[3]) * (arMPC_U_Hor[5,3] - arMPC_U_Ref[3])) + (arMPC_R[4] * (arMPC_U_Hor[5,4] - arMPC_U_Ref[4]) * (arMPC_U_Hor[5,4] - arMPC_U_Ref[4]));
rMPC_CostValue := rMPC_CostValue + (arMPC_Q[1] * (arMPC_X_Hor[6,1] - arMPC_X_Ref[1]) * (arMPC_X_Hor[6,1] - arMPC_X_Ref[1])) + (arMPC_Q[2] * (arMPC_X_Hor[6,2] - arMPC_X_Ref[2]) * (arMPC_X_Hor[6,2] - arMPC_X_Ref[2])) + (arMPC_Q[3] * (arMPC_X_Hor[6,3] - arMPC_X_Ref[3]) * (arMPC_X_Hor[6,3] - arMPC_X_Ref[3])) + (arMPC_Q[4] * (arMPC_X_Hor[6,4] - arMPC_X_Ref[4]) * (arMPC_X_Hor[6,4] - arMPC_X_Ref[4])) + (arMPC_Q[5] * (arMPC_X_Hor[6,5] - arMPC_X_Ref[5]) * (arMPC_X_Hor[6,5] - arMPC_X_Ref[5])) + (arMPC_Q[6] * (arMPC_X_Hor[6,6] - arMPC_X_Ref[6]) * (arMPC_X_Hor[6,6] - arMPC_X_Ref[6])) + (arMPC_Q[7] * (arMPC_X_Hor[6,7] - arMPC_X_Ref[7]) * (arMPC_X_Hor[6,7] - arMPC_X_Ref[7])) + (arMPC_Q[8] * (arMPC_X_Hor[6,8] - arMPC_X_Ref[8]) * (arMPC_X_Hor[6,8] - arMPC_X_Ref[8])) + (arMPC_R[1] * (arMPC_U_Hor[6,1] - arMPC_U_Ref[1]) * (arMPC_U_Hor[6,1] - arMPC_U_Ref[1])) + (arMPC_R[2] * (arMPC_U_Hor[6,2] - arMPC_U_Ref[2]) * (arMPC_U_Hor[6,2] - arMPC_U_Ref[2])) + (arMPC_R[3] * (arMPC_U_Hor[6,3] - arMPC_U_Ref[3]) * (arMPC_U_Hor[6,3] - arMPC_U_Ref[3])) + (arMPC_R[4] * (arMPC_U_Hor[6,4] - arMPC_U_Ref[4]) * (arMPC_U_Hor[6,4] - arMPC_U_Ref[4]));
rMPC_CostValue := rMPC_CostValue + (arMPC_Q[1] * (arMPC_X_Hor[7,1] - arMPC_X_Ref[1]) * (arMPC_X_Hor[7,1] - arMPC_X_Ref[1])) + (arMPC_Q[2] * (arMPC_X_Hor[7,2] - arMPC_X_Ref[2]) * (arMPC_X_Hor[7,2] - arMPC_X_Ref[2])) + (arMPC_Q[3] * (arMPC_X_Hor[7,3] - arMPC_X_Ref[3]) * (arMPC_X_Hor[7,3] - arMPC_X_Ref[3])) + (arMPC_Q[4] * (arMPC_X_Hor[7,4] - arMPC_X_Ref[4]) * (arMPC_X_Hor[7,4] - arMPC_X_Ref[4])) + (arMPC_Q[5] * (arMPC_X_Hor[7,5] - arMPC_X_Ref[5]) * (arMPC_X_Hor[7,5] - arMPC_X_Ref[5])) + (arMPC_Q[6] * (arMPC_X_Hor[7,6] - arMPC_X_Ref[6]) * (arMPC_X_Hor[7,6] - arMPC_X_Ref[6])) + (arMPC_Q[7] * (arMPC_X_Hor[7,7] - arMPC_X_Ref[7]) * (arMPC_X_Hor[7,7] - arMPC_X_Ref[7])) + (arMPC_Q[8] * (arMPC_X_Hor[7,8] - arMPC_X_Ref[8]) * (arMPC_X_Hor[7,8] - arMPC_X_Ref[8])) + (arMPC_R[1] * (arMPC_U_Hor[7,1] - arMPC_U_Ref[1]) * (arMPC_U_Hor[7,1] - arMPC_U_Ref[1])) + (arMPC_R[2] * (arMPC_U_Hor[7,2] - arMPC_U_Ref[2]) * (arMPC_U_Hor[7,2] - arMPC_U_Ref[2])) + (arMPC_R[3] * (arMPC_U_Hor[7,3] - arMPC_U_Ref[3]) * (arMPC_U_Hor[7,3] - arMPC_U_Ref[3])) + (arMPC_R[4] * (arMPC_U_Hor[7,4] - arMPC_U_Ref[4]) * (arMPC_U_Hor[7,4] - arMPC_U_Ref[4]));
rMPC_CostValue := rMPC_CostValue + (arMPC_P[1] * (arMPC_X_Hor[8,1] - arMPC_X_Ref[1]) * (arMPC_X_Hor[8,1] - arMPC_X_Ref[1])) + (arMPC_P[2] * (arMPC_X_Hor[8,2] - arMPC_X_Ref[2]) * (arMPC_X_Hor[8,2] - arMPC_X_Ref[2])) + (arMPC_P[3] * (arMPC_X_Hor[8,3] - arMPC_X_Ref[3]) * (arMPC_X_Hor[8,3] - arMPC_X_Ref[3])) + (arMPC_P[4] * (arMPC_X_Hor[8,4] - arMPC_X_Ref[4]) * (arMPC_X_Hor[8,4] - arMPC_X_Ref[4])) + (arMPC_P[5] * (arMPC_X_Hor[8,5] - arMPC_X_Ref[5]) * (arMPC_X_Hor[8,5] - arMPC_X_Ref[5])) + (arMPC_P[6] * (arMPC_X_Hor[8,6] - arMPC_X_Ref[6]) * (arMPC_X_Hor[8,6] - arMPC_X_Ref[6])) + (arMPC_P[7] * (arMPC_X_Hor[8,7] - arMPC_X_Ref[7]) * (arMPC_X_Hor[8,7] - arMPC_X_Ref[7])) + (arMPC_P[8] * (arMPC_X_Hor[8,8] - arMPC_X_Ref[8]) * (arMPC_X_Hor[8,8] - arMPC_X_Ref[8]));

(* --- 3.4: Actuator Command Arbitration, Anti-Breakage Cave-In Override, Cushioning & 15 ms Slew Limiter --- *)
(* Phase A Hydraulic Servo-Proportional Valve Command Arbitration & Protection *)
IF bSafeTorqueOff_STO OR NOT bSafetyInterlockHealthy OR (iPackML_State = 9) OR (iPackML_State = 10) THEN
    (* Category 4 Safe Torque Off or Abort: immediate zero-flow safe neutral *)
    rValveCmdA_pct := 0.0;
ELSIF (iPackML_State = 6) AND bAutoModeReq AND bPrimaryBreakerClosed_FB THEN
    (* Automatic Receding-Horizon MPC Active Control *)
    rValveCmdA_pct := arMPC_U_Hor[0, 1];
    (* Anti-Breakage Scrap Cave-In Rapid Retraction Override: >1.4x current surge *)
    IF bScrapCaveInA_Detected THEN
        rValveCmdA_pct := 95.0; (* Full-speed upward retraction [%] *)
    ELSIF bArcExtinctionA THEN
        (* Open-Circuit Arc Extinction Strike Recovery: controlled downward feed *)
        rValveCmdA_pct := -62.0;
    END_IF;
    (* Hydraulic Cylinder Load-Pressure Protection: prevent cavitation or column buckling *)
    IF (rVotedPressA_bar < 45.0) AND (rValveCmdA_pct < 0.0) THEN
        rValveCmdA_pct := 0.0; (* Electrode resting on scrap pile -> block downward push to prevent graphite fracture! *)
    END_IF;
ELSIF bManualModeReq AND ((iPackML_State = 4) OR (iPackML_State = 6) OR (iPackML_State = 11) OR (iPackML_State = 12)) THEN
    (* Operator Manual Mast Jog Mode *)
    rValveCmdA_pct := MAX(-65.0, MIN(65.0, rManualMastCmdA_pct));
ELSE
    rValveCmdA_pct := 0.0;
END_IF;

(* End-of-Stroke Hydraulic Cylinder Soft Cushioning [mm] *)
IF (rVotedMastPosA_mm >= 5050.0) AND (rValveCmdA_pct > 0.0) THEN
    rValveCmdA_pct := rValveCmdA_pct * MAX(0.0, (5250.0 - rVotedMastPosA_mm) / 200.0);
ELSIF (rVotedMastPosA_mm <= 220.0) AND (rValveCmdA_pct < 0.0) THEN
    rValveCmdA_pct := rValveCmdA_pct * MAX(0.0, (rVotedMastPosA_mm - 40.0) / 180.0);
END_IF;

(* Asymmetric Servo-Proportional Slew Rate Limiter (<15 ms spool response = 4500 [%/s]) *)
IF (rValveCmdA_pct - rValvePrevA_pct) > (rValveMaxSlew_pct_s * rDt_s) THEN
    rValveCmdA_pct := rValvePrevA_pct + (rValveMaxSlew_pct_s * rDt_s);
ELSIF (rValvePrevA_pct - rValveCmdA_pct) > (rValveMaxSlew_pct_s * rDt_s) THEN
    rValveCmdA_pct := rValvePrevA_pct - (rValveMaxSlew_pct_s * rDt_s);
END_IF;
rValveCmdA_pct := MAX(-100.0, MIN(100.0, rValveCmdA_pct));
rValvePrevA_pct := rValveCmdA_pct;
(* 4-20 [mA] Proportional Amplifier Scaling (12.0 mA = Null Deadband Center) *)
rValveCmdA_mA := 12.0 + (0.08 * rValveCmdA_pct); (* [mA] *)
(* Asymmetric Hydraulic Velocity Conversion: +240 [mm/s] raise, -165 [mm/s] lower *)
IF rValveCmdA_pct >= 0.0 THEN
    rMastVelTargetA_mm_s := 2.40 * rValveCmdA_pct; (* [mm/s] *)
ELSE
    rMastVelTargetA_mm_s := 1.65 * rValveCmdA_pct; (* [mm/s] *)
END_IF;

(* Phase B Hydraulic Servo-Proportional Valve Command Arbitration & Protection *)
IF bSafeTorqueOff_STO OR NOT bSafetyInterlockHealthy OR (iPackML_State = 9) OR (iPackML_State = 10) THEN
    (* Category 4 Safe Torque Off or Abort: immediate zero-flow safe neutral *)
    rValveCmdB_pct := 0.0;
ELSIF (iPackML_State = 6) AND bAutoModeReq AND bPrimaryBreakerClosed_FB THEN
    (* Automatic Receding-Horizon MPC Active Control *)
    rValveCmdB_pct := arMPC_U_Hor[0, 2];
    (* Anti-Breakage Scrap Cave-In Rapid Retraction Override: >1.4x current surge *)
    IF bScrapCaveInB_Detected THEN
        rValveCmdB_pct := 95.0; (* Full-speed upward retraction [%] *)
    ELSIF bArcExtinctionB THEN
        (* Open-Circuit Arc Extinction Strike Recovery: controlled downward feed *)
        rValveCmdB_pct := -62.0;
    END_IF;
    (* Hydraulic Cylinder Load-Pressure Protection: prevent cavitation or column buckling *)
    IF (rVotedPressB_bar < 45.0) AND (rValveCmdB_pct < 0.0) THEN
        rValveCmdB_pct := 0.0; (* Electrode resting on scrap pile -> block downward push to prevent graphite fracture! *)
    END_IF;
ELSIF bManualModeReq AND ((iPackML_State = 4) OR (iPackML_State = 6) OR (iPackML_State = 11) OR (iPackML_State = 12)) THEN
    (* Operator Manual Mast Jog Mode *)
    rValveCmdB_pct := MAX(-65.0, MIN(65.0, rManualMastCmdB_pct));
ELSE
    rValveCmdB_pct := 0.0;
END_IF;

(* End-of-Stroke Hydraulic Cylinder Soft Cushioning [mm] *)
IF (rVotedMastPosB_mm >= 5050.0) AND (rValveCmdB_pct > 0.0) THEN
    rValveCmdB_pct := rValveCmdB_pct * MAX(0.0, (5250.0 - rVotedMastPosB_mm) / 200.0);
ELSIF (rVotedMastPosB_mm <= 220.0) AND (rValveCmdB_pct < 0.0) THEN
    rValveCmdB_pct := rValveCmdB_pct * MAX(0.0, (rVotedMastPosB_mm - 40.0) / 180.0);
END_IF;

(* Asymmetric Servo-Proportional Slew Rate Limiter (<15 ms spool response = 4500 [%/s]) *)
IF (rValveCmdB_pct - rValvePrevB_pct) > (rValveMaxSlew_pct_s * rDt_s) THEN
    rValveCmdB_pct := rValvePrevB_pct + (rValveMaxSlew_pct_s * rDt_s);
ELSIF (rValvePrevB_pct - rValveCmdB_pct) > (rValveMaxSlew_pct_s * rDt_s) THEN
    rValveCmdB_pct := rValvePrevB_pct - (rValveMaxSlew_pct_s * rDt_s);
END_IF;
rValveCmdB_pct := MAX(-100.0, MIN(100.0, rValveCmdB_pct));
rValvePrevB_pct := rValveCmdB_pct;
(* 4-20 [mA] Proportional Amplifier Scaling (12.0 mA = Null Deadband Center) *)
rValveCmdB_mA := 12.0 + (0.08 * rValveCmdB_pct); (* [mA] *)
(* Asymmetric Hydraulic Velocity Conversion: +240 [mm/s] raise, -165 [mm/s] lower *)
IF rValveCmdB_pct >= 0.0 THEN
    rMastVelTargetB_mm_s := 2.40 * rValveCmdB_pct; (* [mm/s] *)
ELSE
    rMastVelTargetB_mm_s := 1.65 * rValveCmdB_pct; (* [mm/s] *)
END_IF;

(* Phase C Hydraulic Servo-Proportional Valve Command Arbitration & Protection *)
IF bSafeTorqueOff_STO OR NOT bSafetyInterlockHealthy OR (iPackML_State = 9) OR (iPackML_State = 10) THEN
    (* Category 4 Safe Torque Off or Abort: immediate zero-flow safe neutral *)
    rValveCmdC_pct := 0.0;
ELSIF (iPackML_State = 6) AND bAutoModeReq AND bPrimaryBreakerClosed_FB THEN
    (* Automatic Receding-Horizon MPC Active Control *)
    rValveCmdC_pct := arMPC_U_Hor[0, 3];
    (* Anti-Breakage Scrap Cave-In Rapid Retraction Override: >1.4x current surge *)
    IF bScrapCaveInC_Detected THEN
        rValveCmdC_pct := 95.0; (* Full-speed upward retraction [%] *)
    ELSIF bArcExtinctionC THEN
        (* Open-Circuit Arc Extinction Strike Recovery: controlled downward feed *)
        rValveCmdC_pct := -62.0;
    END_IF;
    (* Hydraulic Cylinder Load-Pressure Protection: prevent cavitation or column buckling *)
    IF (rVotedPressC_bar < 45.0) AND (rValveCmdC_pct < 0.0) THEN
        rValveCmdC_pct := 0.0; (* Electrode resting on scrap pile -> block downward push to prevent graphite fracture! *)
    END_IF;
ELSIF bManualModeReq AND ((iPackML_State = 4) OR (iPackML_State = 6) OR (iPackML_State = 11) OR (iPackML_State = 12)) THEN
    (* Operator Manual Mast Jog Mode *)
    rValveCmdC_pct := MAX(-65.0, MIN(65.0, rManualMastCmdC_pct));
ELSE
    rValveCmdC_pct := 0.0;
END_IF;

(* End-of-Stroke Hydraulic Cylinder Soft Cushioning [mm] *)
IF (rVotedMastPosC_mm >= 5050.0) AND (rValveCmdC_pct > 0.0) THEN
    rValveCmdC_pct := rValveCmdC_pct * MAX(0.0, (5250.0 - rVotedMastPosC_mm) / 200.0);
ELSIF (rVotedMastPosC_mm <= 220.0) AND (rValveCmdC_pct < 0.0) THEN
    rValveCmdC_pct := rValveCmdC_pct * MAX(0.0, (rVotedMastPosC_mm - 40.0) / 180.0);
END_IF;

(* Asymmetric Servo-Proportional Slew Rate Limiter (<15 ms spool response = 4500 [%/s]) *)
IF (rValveCmdC_pct - rValvePrevC_pct) > (rValveMaxSlew_pct_s * rDt_s) THEN
    rValveCmdC_pct := rValvePrevC_pct + (rValveMaxSlew_pct_s * rDt_s);
ELSIF (rValvePrevC_pct - rValveCmdC_pct) > (rValveMaxSlew_pct_s * rDt_s) THEN
    rValveCmdC_pct := rValvePrevC_pct - (rValveMaxSlew_pct_s * rDt_s);
END_IF;
rValveCmdC_pct := MAX(-100.0, MIN(100.0, rValveCmdC_pct));
rValvePrevC_pct := rValveCmdC_pct;
(* 4-20 [mA] Proportional Amplifier Scaling (12.0 mA = Null Deadband Center) *)
rValveCmdC_mA := 12.0 + (0.08 * rValveCmdC_pct); (* [mA] *)
(* Asymmetric Hydraulic Velocity Conversion: +240 [mm/s] raise, -165 [mm/s] lower *)
IF rValveCmdC_pct >= 0.0 THEN
    rMastVelTargetC_mm_s := 2.40 * rValveCmdC_pct; (* [mm/s] *)
ELSE
    rMastVelTargetC_mm_s := 1.65 * rValveCmdC_pct; (* [mm/s] *)
END_IF;

(* --- 3.5: 32-Step On-Load Tap Changer (OLTC) Automatic Scheduling & High-Current Blocking --- *)
rOLTC_DwellTimer_s := rOLTC_DwellTimer_s + rDt_s;
bOLTC_StepBlocked := (rVotedCurrA_kA > 78.0) OR (rVotedCurrB_kA > 78.0) OR (rVotedCurrC_kA > 78.0) OR bOLTC_InTransition;

IF bOLTC_AutoEnable AND (iPackML_State = 6) AND bPrimaryBreakerClosed_FB THEN
    (* Select optimal tap step from melt profile & MPC tap bias *)
    CASE iMeltProfileReq OF
        1: iOLTC_PendingTarget := 12; (* Bore-In: ~764 [V] L-L *)
        2: iOLTC_PendingTarget := 28; (* Main Meltdown: ~1177 [V] L-L max power *)
        3: iOLTC_PendingTarget := 24; (* Flat Bath Foamy Slag: ~1074 [V] L-L *)
        4: iOLTC_PendingTarget := 16; (* Refining Superheat: ~867 [V] L-L *)
    ELSE
        iOLTC_PendingTarget := iOLTC_ManualStepReq;
    END_CASE;
    (* Thermal Transformer Derating: step down tap if top oil > 82 [deg C] or winding > 98 [deg C] *)
    IF (rXfrmTopOilTemp_degC > 82.0) OR (rXfrmWindingHotSpot_degC > 98.0) THEN
        iOLTC_PendingTarget := MIN(iOLTC_PendingTarget, 18);
    END_IF;
ELSE
    iOLTC_PendingTarget := iOLTC_ManualStepReq;
END_IF;
iOLTC_PendingTarget := MAX(1, MIN(32, iOLTC_PendingTarget));
iOLTC_TargetStepCmd := iOLTC_PendingTarget;

IF (NOT bOLTC_StepBlocked) AND (rOLTC_DwellTimer_s >= 4.0) AND bSafetyInterlockHealthy THEN
    IF iOLTC_PendingTarget > iOLTC_ActualTapStep THEN
        bOLTC_StepRaiseCmd := TRUE;
        bOLTC_StepLowerCmd := FALSE;
        rOLTC_PulseTimer_ms := rOLTC_PulseTimer_ms + rScanTime_ms;
        IF rOLTC_PulseTimer_ms >= 350.0 THEN
            bOLTC_StepRaiseCmd := FALSE;
            rOLTC_PulseTimer_ms := 0.0;
            rOLTC_DwellTimer_s := 0.0;
        END_IF;
    ELSIF iOLTC_PendingTarget < iOLTC_ActualTapStep THEN
        bOLTC_StepRaiseCmd := FALSE;
        bOLTC_StepLowerCmd := TRUE;
        rOLTC_PulseTimer_ms := rOLTC_PulseTimer_ms + rScanTime_ms;
        IF rOLTC_PulseTimer_ms >= 350.0 THEN
            bOLTC_StepLowerCmd := FALSE;
            rOLTC_PulseTimer_ms := 0.0;
            rOLTC_DwellTimer_s := 0.0;
        END_IF;
    ELSE
        bOLTC_StepRaiseCmd := FALSE;
        bOLTC_StepLowerCmd := FALSE;
        rOLTC_PulseTimer_ms := 0.0;
    END_IF;
ELSE
    bOLTC_StepRaiseCmd := FALSE;
    bOLTC_StepLowerCmd := FALSE;
    rOLTC_PulseTimer_ms := 0.0;
END_IF;

(* ==================================================================================================================== *)
(* PHASE 4: 17-STATE DETERMINISTIC PRODUCTION PACKML FINITE STATE MACHINE & EAF MELT-PROFILE SEQUENCER                *)
(* ==================================================================================================================== *)

IF iPackML_State = iPackML_PrevState THEN
    rPackML_StateDwell_s := rPackML_StateDwell_s + rDt_s;
ELSE
    rPackML_StateDwell_s := 0.0;
END_IF;
iPackML_PrevState := iPackML_State;

(* Global Highest-Priority PackML Safety & Operator Abort / Stop Pre-emption *)
IF (NOT bSafetyInterlockHealthy OR bSafeTorqueOff_STO OR bCmdAbort) AND (iPackML_State <> 8) AND (iPackML_State <> 9) AND (iPackML_State <> 1) THEN
    iPackML_State := 8; (* Transition immediately to ABORTING *)
ELSIF bCmdStop AND (iPackML_State <> 2) AND (iPackML_State <> 7) AND (iPackML_State <> 8) AND (iPackML_State <> 9) AND (iPackML_State <> 1) THEN
    iPackML_State := 7; (* Transition to STOPPING *)
END_IF;

CASE iPackML_State OF
    0: (* UNDEFINED -> Initialize deterministically into STOPPED or ABORTED *)
        bHydProportionalEnable := FALSE;
        iMeltSubState := 0;
        IF bSafetyInterlockHealthy AND NOT bSafeTorqueOff_STO THEN
            iPackML_State := 2; (* STOPPED *)
        ELSE
            iPackML_State := 9; (* ABORTED *)
        END_IF;

    1: (* CLEARING -> Verify safety latches cleared & HPU ready before entering STOPPED *)
        bHydProportionalEnable := FALSE;
        iMeltSubState := 0;
        IF bSafetyInterlockHealthy AND NOT bSafeTorqueOff_STO AND (rPackML_StateDwell_s >= 1.5) THEN
            iPackML_State := 2; (* STOPPED *)
        END_IF;

    2: (* STOPPED -> Electrode masts parked at safe upper stroke, awaiting RESET *)
        bHydProportionalEnable := FALSE;
        iMeltSubState := 0;
        IF bCmdReset AND bSysEnable AND bSafetyInterlockHealthy THEN
            iPackML_State := 15; (* RESETTING *)
        END_IF;

    15: (* RESETTING -> Verify HPU pressure >= 180 [bar], cooling flow nominal, TMR healthy *)
        bHydProportionalEnable := FALSE;
        IF (rHPU_HeaderPress_bar >= 180.0) AND (rPanelCoolingFlow_L_min >= 14000.0) AND (rPackML_StateDwell_s >= 2.0) THEN
            iPackML_State := 4; (* IDLE *)
        END_IF;

    4: (* IDLE -> Furnace charged, roof closed, hydraulic power primed, awaiting START *)
        bHydProportionalEnable := bManualModeReq;
        IF bCmdStart AND bSysEnable AND bPowerOnPermit AND bFurnaceRoofClosed_Safe AND bMastGantryClear_Safe THEN
            iPackML_State := 3; (* STARTING *)
        END_IF;

    3: (* STARTING -> Energize proportional servo amplifiers, pre-position OLTC tap, verify breaker *)
        bHydProportionalEnable := TRUE;
        IF bPrimaryBreakerClosed_FB AND (rPackML_StateDwell_s >= 1.0) THEN
            iMeltSubState := 1; (* Begin Bore-In *)
            rMeltSubStateTimer_s := 0.0;
            iPackML_State := 6; (* EXECUTE *)
        ELSIF rPackML_StateDwell_s >= 30.0 THEN
            (* Startup timeout if 33 kV breaker fails to close within 30 [s] *)
            iPackML_State := 7; (* STOPPING *)
        END_IF;

    6: (* EXECUTE -> Active 180-Ton EAF Closed-Loop Impedance MPC & Melt Sequencer *)
        bHydProportionalEnable := TRUE;
        rMeltSubStateTimer_s := rMeltSubStateTimer_s + rDt_s;
        (* Nested EAF Metallurgical Sub-Profile State Machine *)
        CASE iMeltSubState OF
            0: (* Substate 0: Standby Arc Strike Ready *)
                IF bPrimaryBreakerClosed_FB THEN
                    iMeltSubState := 1;
                    rMeltSubStateTimer_s := 0.0;
                END_IF;
            1: (* Substate 1: Bore-In Initial Scrap Penetration (protect roof panels) *)
                IF (rActualHeatEnergy_kWh >= (0.14 * rTargetHeatEnergy_kWh)) OR (iMeltProfileReq >= 2) THEN
                    iMeltSubState := 2;
                    rMeltSubStateTimer_s := 0.0;
                END_IF;
            2: (* Substate 2: High-Power Main Scrap Meltdown (140 MVA peak transfer) *)
                IF (rActualHeatEnergy_kWh >= (0.58 * rTargetHeatEnergy_kWh)) OR (iMeltProfileReq >= 3) THEN
                    iMeltSubState := 3;
                    rMeltSubStateTimer_s := 0.0;
                END_IF;
            3: (* Substate 3: Flat Bath Formation & Foamy Slag Carbon/O2 Co-Injection *)
                IF (rActualHeatEnergy_kWh >= (0.86 * rTargetHeatEnergy_kWh)) OR (iMeltProfileReq = 4) THEN
                    iMeltSubState := 4;
                    rMeltSubStateTimer_s := 0.0;
                END_IF;
            4: (* Substate 4: Refining & Liquid Steel Superheating (1640 [deg C] target) *)
                IF rActualHeatEnergy_kWh >= rTargetHeatEnergy_kWh THEN
                    iMeltSubState := 5;
                    rMeltSubStateTimer_s := 0.0;
                END_IF;
            5: (* Substate 5: Target Tap Energy Achieved -> Power-Off & Retract Electrodes *)
                IF rMeltSubStateTimer_s >= 2.0 THEN
                    iPackML_State := 16; (* COMPLETING *)
                END_IF;
        ELSE
            iMeltSubState := 1;
        END_CASE;

        (* PackML EXECUTE Exit Transitions *)
        IF bCmdHold THEN
            iPackML_State := 10; (* HOLDING *)
        ELSIF bCmdSuspend THEN
            iPackML_State := 5;  (* SUSPENDING *)
        ELSIF NOT bPowerOnPermit THEN
            iPackML_State := 16; (* COMPLETING *)
        END_IF;

    10: (* HOLDING -> Retract electrodes safely & pause arc power *)
        bHydProportionalEnable := TRUE;
        IF (rVotedCurrA_kA < 1.5) AND (rVotedCurrB_kA < 1.5) AND (rVotedCurrC_kA < 1.5) AND (rPackML_StateDwell_s >= 1.5) THEN
            iPackML_State := 11; (* HELD *)
        END_IF;

    11: (* HELD -> Furnace held safe for metallurgical sampling or roof inspection *)
        bHydProportionalEnable := bManualModeReq;
        IF bCmdUnhold AND bPowerOnPermit AND bFurnaceRoofClosed_Safe THEN
            iPackML_State := 12; (* UNHOLDING *)
        END_IF;

    12: (* UNHOLDING -> Re-enable servo regulators & return to EXECUTE *)
        bHydProportionalEnable := TRUE;
        IF bPrimaryBreakerClosed_FB AND (rPackML_StateDwell_s >= 1.0) THEN
            iPackML_State := 6; (* EXECUTE *)
        END_IF;

    5: (* SUSPENDING -> Retract masts to top stroke for second scrap bucket recharge *)
        bHydProportionalEnable := TRUE;
        IF (rVotedMastPosA_mm >= 4850.0) AND (rVotedMastPosB_mm >= 4850.0) AND (rVotedMastPosC_mm >= 4850.0) THEN
            iPackML_State := 13; (* SUSPENDED *)
        ELSIF rPackML_StateDwell_s >= 12.0 THEN
            iPackML_State := 13; (* SUSPENDED *)
        END_IF;

    13: (* SUSPENDED -> Masts raised clear, awaiting bucket charge & roof re-close *)
        bHydProportionalEnable := FALSE;
        IF bCmdUnsuspend AND bFurnaceRoofClosed_Safe AND bMastGantryClear_Safe THEN
            iPackML_State := 14; (* UNSUSPENDING *)
        END_IF;

    14: (* UNSUSPENDING -> Re-prime servo valves & resume EXECUTE *)
        bHydProportionalEnable := TRUE;
        IF bPrimaryBreakerClosed_FB AND (rPackML_StateDwell_s >= 1.0) THEN
            iPackML_State := 6; (* EXECUTE *)
        END_IF;

    16: (* COMPLETING -> Raise electrodes clear for EBT eccentric bottom tapping *)
        bHydProportionalEnable := TRUE;
        IF (rVotedCurrA_kA < 1.0) AND (rVotedCurrB_kA < 1.0) AND (rVotedCurrC_kA < 1.0) AND (rPackML_StateDwell_s >= 2.0) THEN
            iPackML_State := 17; (* COMPLETE *)
        END_IF;

    17: (* COMPLETE -> Heat tapping complete, awaiting RESET for next heat *)
        bHydProportionalEnable := FALSE;
        IF bCmdReset THEN
            iPackML_State := 15; (* RESETTING *)
        END_IF;

    7: (* STOPPING -> Controlled shutdown of hydraulic servos & OLTC *)
        bHydProportionalEnable := FALSE;
        IF rPackML_StateDwell_s >= 1.5 THEN
            iPackML_State := 2; (* STOPPED *)
        END_IF;

    8: (* ABORTING -> Emergency Cat 4 Safe Stop, de-energize proportional valves *)
        bHydProportionalEnable := FALSE;
        IF rPackML_StateDwell_s >= 0.5 THEN
            iPackML_State := 9; (* ABORTED *)
        END_IF;

    9: (* ABORTED -> Latched fault state, requires CLEAR command after safety restoration *)
        bHydProportionalEnable := FALSE;
        IF bCmdClear AND bSafetyInterlockHealthy AND NOT bSafeTorqueOff_STO THEN
            iPackML_State := 1; (* CLEARING *)
        END_IF;
ELSE
    iPackML_State := 0;
END_CASE;

(* ==================================================================================================================== *)
(* PHASE 5: ANSI/ISA-18.2 MULTI-TIER PROCESS ALARMS WITH DEADBAND HYSTERESIS, DEBOUNCE & PRIORITY ESCALATION            *)
(* ==================================================================================================================== *)

(* --- ISA-18.2 CHANNEL 01 [ALM01_CurrA_HH | P1]: Phase A Arc Overcurrent HH >= 102.0 [kA] --- *)
IF NOT abAlm_Shelved[1] THEN
    IF rVotedCurrA_kA >= 102.0 THEN
        arAlm_OffTimer_ms[1] := 0.0;
        arAlm_OnTimer_ms[1] := arAlm_OnTimer_ms[1] + rScanTime_ms;
        IF arAlm_OnTimer_ms[1] >= 80.0 THEN
            arAlm_OnTimer_ms[1] := 80.0;
            IF NOT abAlm_Active[1] THEN
                abAlm_Active[1] := TRUE;
                abAlm_Latched[1] := TRUE;
                abAlm_Acked[1] := FALSE;
                arAlm_EscTimer_s[1] := 0.0;
                abAlm_Escalated[1] := FALSE;
            END_IF;
        END_IF;
    ELSIF rVotedCurrA_kA <= 92.0 THEN
        arAlm_OnTimer_ms[1] := 0.0;
        arAlm_OffTimer_ms[1] := arAlm_OffTimer_ms[1] + rScanTime_ms;
        IF arAlm_OffTimer_ms[1] >= 400.0 THEN
            arAlm_OffTimer_ms[1] := 400.0;
            abAlm_Active[1] := FALSE;
        END_IF;
    ELSE
        arAlm_OnTimer_ms[1] := MAX(0.0, arAlm_OnTimer_ms[1] - rScanTime_ms);
        arAlm_OffTimer_ms[1] := MAX(0.0, arAlm_OffTimer_ms[1] - rScanTime_ms);
    END_IF;
ELSE
    abAlm_Active[1] := FALSE;
    arAlm_OnTimer_ms[1] := 0.0;
END_IF;
(* Operator Acknowledgment, Latch Reset & Priority Escalation for Channel 01 *)
IF bResetFaultsEdge THEN
    abAlm_Acked[1] := TRUE;
    abAlm_Escalated[1] := FALSE;
    arAlm_EscTimer_s[1] := 0.0;
    IF NOT abAlm_Active[1] THEN
        abAlm_Latched[1] := FALSE;
    END_IF;
END_IF;
IF abAlm_Active[1] AND NOT abAlm_Acked[1] THEN
    arAlm_EscTimer_s[1] := arAlm_EscTimer_s[1] + rDt_s;
    IF arAlm_EscTimer_s[1] >= rAlm_EscTimeout_s THEN
        abAlm_Escalated[1] := TRUE;
    END_IF;
END_IF;

(* --- ISA-18.2 CHANNEL 02 [ALM02_CurrB_HH | P1]: Phase B Arc Overcurrent HH >= 102.0 [kA] --- *)
IF NOT abAlm_Shelved[2] THEN
    IF rVotedCurrB_kA >= 102.0 THEN
        arAlm_OffTimer_ms[2] := 0.0;
        arAlm_OnTimer_ms[2] := arAlm_OnTimer_ms[2] + rScanTime_ms;
        IF arAlm_OnTimer_ms[2] >= 80.0 THEN
            arAlm_OnTimer_ms[2] := 80.0;
            IF NOT abAlm_Active[2] THEN
                abAlm_Active[2] := TRUE;
                abAlm_Latched[2] := TRUE;
                abAlm_Acked[2] := FALSE;
                arAlm_EscTimer_s[2] := 0.0;
                abAlm_Escalated[2] := FALSE;
            END_IF;
        END_IF;
    ELSIF rVotedCurrB_kA <= 92.0 THEN
        arAlm_OnTimer_ms[2] := 0.0;
        arAlm_OffTimer_ms[2] := arAlm_OffTimer_ms[2] + rScanTime_ms;
        IF arAlm_OffTimer_ms[2] >= 400.0 THEN
            arAlm_OffTimer_ms[2] := 400.0;
            abAlm_Active[2] := FALSE;
        END_IF;
    ELSE
        arAlm_OnTimer_ms[2] := MAX(0.0, arAlm_OnTimer_ms[2] - rScanTime_ms);
        arAlm_OffTimer_ms[2] := MAX(0.0, arAlm_OffTimer_ms[2] - rScanTime_ms);
    END_IF;
ELSE
    abAlm_Active[2] := FALSE;
    arAlm_OnTimer_ms[2] := 0.0;
END_IF;
(* Operator Acknowledgment, Latch Reset & Priority Escalation for Channel 02 *)
IF bResetFaultsEdge THEN
    abAlm_Acked[2] := TRUE;
    abAlm_Escalated[2] := FALSE;
    arAlm_EscTimer_s[2] := 0.0;
    IF NOT abAlm_Active[2] THEN
        abAlm_Latched[2] := FALSE;
    END_IF;
END_IF;
IF abAlm_Active[2] AND NOT abAlm_Acked[2] THEN
    arAlm_EscTimer_s[2] := arAlm_EscTimer_s[2] + rDt_s;
    IF arAlm_EscTimer_s[2] >= rAlm_EscTimeout_s THEN
        abAlm_Escalated[2] := TRUE;
    END_IF;
END_IF;

(* --- ISA-18.2 CHANNEL 03 [ALM03_CurrC_HH | P1]: Phase C Arc Overcurrent HH >= 102.0 [kA] --- *)
IF NOT abAlm_Shelved[3] THEN
    IF rVotedCurrC_kA >= 102.0 THEN
        arAlm_OffTimer_ms[3] := 0.0;
        arAlm_OnTimer_ms[3] := arAlm_OnTimer_ms[3] + rScanTime_ms;
        IF arAlm_OnTimer_ms[3] >= 80.0 THEN
            arAlm_OnTimer_ms[3] := 80.0;
            IF NOT abAlm_Active[3] THEN
                abAlm_Active[3] := TRUE;
                abAlm_Latched[3] := TRUE;
                abAlm_Acked[3] := FALSE;
                arAlm_EscTimer_s[3] := 0.0;
                abAlm_Escalated[3] := FALSE;
            END_IF;
        END_IF;
    ELSIF rVotedCurrC_kA <= 92.0 THEN
        arAlm_OnTimer_ms[3] := 0.0;
        arAlm_OffTimer_ms[3] := arAlm_OffTimer_ms[3] + rScanTime_ms;
        IF arAlm_OffTimer_ms[3] >= 400.0 THEN
            arAlm_OffTimer_ms[3] := 400.0;
            abAlm_Active[3] := FALSE;
        END_IF;
    ELSE
        arAlm_OnTimer_ms[3] := MAX(0.0, arAlm_OnTimer_ms[3] - rScanTime_ms);
        arAlm_OffTimer_ms[3] := MAX(0.0, arAlm_OffTimer_ms[3] - rScanTime_ms);
    END_IF;
ELSE
    abAlm_Active[3] := FALSE;
    arAlm_OnTimer_ms[3] := 0.0;
END_IF;
(* Operator Acknowledgment, Latch Reset & Priority Escalation for Channel 03 *)
IF bResetFaultsEdge THEN
    abAlm_Acked[3] := TRUE;
    abAlm_Escalated[3] := FALSE;
    arAlm_EscTimer_s[3] := 0.0;
    IF NOT abAlm_Active[3] THEN
        abAlm_Latched[3] := FALSE;
    END_IF;
END_IF;
IF abAlm_Active[3] AND NOT abAlm_Acked[3] THEN
    arAlm_EscTimer_s[3] := arAlm_EscTimer_s[3] + rDt_s;
    IF arAlm_EscTimer_s[3] >= rAlm_EscTimeout_s THEN
        abAlm_Escalated[3] := TRUE;
    END_IF;
END_IF;

(* --- ISA-18.2 CHANNEL 04 [ALM04_XfrmWinding_HH | P1]: 140 MVA Transformer Winding Hot-Spot HH >= 115.0 [deg C] --- *)
IF NOT abAlm_Shelved[4] THEN
    IF rXfrmWindingHotSpot_degC >= 115.0 THEN
        arAlm_OffTimer_ms[4] := 0.0;
        arAlm_OnTimer_ms[4] := arAlm_OnTimer_ms[4] + rScanTime_ms;
        IF arAlm_OnTimer_ms[4] >= 500.0 THEN
            arAlm_OnTimer_ms[4] := 500.0;
            IF NOT abAlm_Active[4] THEN
                abAlm_Active[4] := TRUE;
                abAlm_Latched[4] := TRUE;
                abAlm_Acked[4] := FALSE;
                arAlm_EscTimer_s[4] := 0.0;
                abAlm_Escalated[4] := FALSE;
            END_IF;
        END_IF;
    ELSIF rXfrmWindingHotSpot_degC <= 105.0 THEN
        arAlm_OnTimer_ms[4] := 0.0;
        arAlm_OffTimer_ms[4] := arAlm_OffTimer_ms[4] + rScanTime_ms;
        IF arAlm_OffTimer_ms[4] >= 1500.0 THEN
            arAlm_OffTimer_ms[4] := 1500.0;
            abAlm_Active[4] := FALSE;
        END_IF;
    ELSE
        arAlm_OnTimer_ms[4] := MAX(0.0, arAlm_OnTimer_ms[4] - rScanTime_ms);
        arAlm_OffTimer_ms[4] := MAX(0.0, arAlm_OffTimer_ms[4] - rScanTime_ms);
    END_IF;
ELSE
    abAlm_Active[4] := FALSE;
    arAlm_OnTimer_ms[4] := 0.0;
END_IF;
(* Operator Acknowledgment, Latch Reset & Priority Escalation for Channel 04 *)
IF bResetFaultsEdge THEN
    abAlm_Acked[4] := TRUE;
    abAlm_Escalated[4] := FALSE;
    arAlm_EscTimer_s[4] := 0.0;
    IF NOT abAlm_Active[4] THEN
        abAlm_Latched[4] := FALSE;
    END_IF;
END_IF;
IF abAlm_Active[4] AND NOT abAlm_Acked[4] THEN
    arAlm_EscTimer_s[4] := arAlm_EscTimer_s[4] + rDt_s;
    IF arAlm_EscTimer_s[4] >= rAlm_EscTimeout_s THEN
        abAlm_Escalated[4] := TRUE;
    END_IF;
END_IF;

(* --- ISA-18.2 CHANNEL 05 [ALM05_XfrmTopOil_HH | P1]: 140 MVA Transformer Top Oil Temp HH >= 95.0 [deg C] --- *)
IF NOT abAlm_Shelved[5] THEN
    IF rXfrmTopOilTemp_degC >= 95.0 THEN
        arAlm_OffTimer_ms[5] := 0.0;
        arAlm_OnTimer_ms[5] := arAlm_OnTimer_ms[5] + rScanTime_ms;
        IF arAlm_OnTimer_ms[5] >= 500.0 THEN
            arAlm_OnTimer_ms[5] := 500.0;
            IF NOT abAlm_Active[5] THEN
                abAlm_Active[5] := TRUE;
                abAlm_Latched[5] := TRUE;
                abAlm_Acked[5] := FALSE;
                arAlm_EscTimer_s[5] := 0.0;
                abAlm_Escalated[5] := FALSE;
            END_IF;
        END_IF;
    ELSIF rXfrmTopOilTemp_degC <= 88.0 THEN
        arAlm_OnTimer_ms[5] := 0.0;
        arAlm_OffTimer_ms[5] := arAlm_OffTimer_ms[5] + rScanTime_ms;
        IF arAlm_OffTimer_ms[5] >= 1500.0 THEN
            arAlm_OffTimer_ms[5] := 1500.0;
            abAlm_Active[5] := FALSE;
        END_IF;
    ELSE
        arAlm_OnTimer_ms[5] := MAX(0.0, arAlm_OnTimer_ms[5] - rScanTime_ms);
        arAlm_OffTimer_ms[5] := MAX(0.0, arAlm_OffTimer_ms[5] - rScanTime_ms);
    END_IF;
ELSE
    abAlm_Active[5] := FALSE;
    arAlm_OnTimer_ms[5] := 0.0;
END_IF;
(* Operator Acknowledgment, Latch Reset & Priority Escalation for Channel 05 *)
IF bResetFaultsEdge THEN
    abAlm_Acked[5] := TRUE;
    abAlm_Escalated[5] := FALSE;
    arAlm_EscTimer_s[5] := 0.0;
    IF NOT abAlm_Active[5] THEN
        abAlm_Latched[5] := FALSE;
    END_IF;
END_IF;
IF abAlm_Active[5] AND NOT abAlm_Acked[5] THEN
    arAlm_EscTimer_s[5] := arAlm_EscTimer_s[5] + rDt_s;
    IF arAlm_EscTimer_s[5] >= rAlm_EscTimeout_s THEN
        abAlm_Escalated[5] := TRUE;
    END_IF;
END_IF;

(* --- ISA-18.2 CHANNEL 06 [ALM06_PanelLeak_HH | P1]: Water-Cooled Panel Leak Differential HH >= 25.0 [L/min] --- *)
IF NOT abAlm_Shelved[6] THEN
    IF rPanelLeakDiff_L_min >= 25.0 THEN
        arAlm_OffTimer_ms[6] := 0.0;
        arAlm_OnTimer_ms[6] := arAlm_OnTimer_ms[6] + rScanTime_ms;
        IF arAlm_OnTimer_ms[6] >= 200.0 THEN
            arAlm_OnTimer_ms[6] := 200.0;
            IF NOT abAlm_Active[6] THEN
                abAlm_Active[6] := TRUE;
                abAlm_Latched[6] := TRUE;
                abAlm_Acked[6] := FALSE;
                arAlm_EscTimer_s[6] := 0.0;
                abAlm_Escalated[6] := FALSE;
            END_IF;
        END_IF;
    ELSIF rPanelLeakDiff_L_min <= 10.0 THEN
        arAlm_OnTimer_ms[6] := 0.0;
        arAlm_OffTimer_ms[6] := arAlm_OffTimer_ms[6] + rScanTime_ms;
        IF arAlm_OffTimer_ms[6] >= 1000.0 THEN
            arAlm_OffTimer_ms[6] := 1000.0;
            abAlm_Active[6] := FALSE;
        END_IF;
    ELSE
        arAlm_OnTimer_ms[6] := MAX(0.0, arAlm_OnTimer_ms[6] - rScanTime_ms);
        arAlm_OffTimer_ms[6] := MAX(0.0, arAlm_OffTimer_ms[6] - rScanTime_ms);
    END_IF;
ELSE
    abAlm_Active[6] := FALSE;
    arAlm_OnTimer_ms[6] := 0.0;
END_IF;
(* Operator Acknowledgment, Latch Reset & Priority Escalation for Channel 06 *)
IF bResetFaultsEdge THEN
    abAlm_Acked[6] := TRUE;
    abAlm_Escalated[6] := FALSE;
    arAlm_EscTimer_s[6] := 0.0;
    IF NOT abAlm_Active[6] THEN
        abAlm_Latched[6] := FALSE;
    END_IF;
END_IF;
IF abAlm_Active[6] AND NOT abAlm_Acked[6] THEN
    arAlm_EscTimer_s[6] := arAlm_EscTimer_s[6] + rDt_s;
    IF arAlm_EscTimer_s[6] >= rAlm_EscTimeout_s THEN
        abAlm_Escalated[6] := TRUE;
    END_IF;
END_IF;

(* --- ISA-18.2 CHANNEL 07 [ALM07_PanelFlow_LL | P1]: Cooling Water Header Flow LL <= 11500.0 [L/min] --- *)
IF NOT abAlm_Shelved[7] THEN
    IF rPanelCoolingFlow_L_min <= 11500.0 THEN
        arAlm_OffTimer_ms[7] := 0.0;
        arAlm_OnTimer_ms[7] := arAlm_OnTimer_ms[7] + rScanTime_ms;
        IF arAlm_OnTimer_ms[7] >= 250.0 THEN
            arAlm_OnTimer_ms[7] := 250.0;
            IF NOT abAlm_Active[7] THEN
                abAlm_Active[7] := TRUE;
                abAlm_Latched[7] := TRUE;
                abAlm_Acked[7] := FALSE;
                arAlm_EscTimer_s[7] := 0.0;
                abAlm_Escalated[7] := FALSE;
            END_IF;
        END_IF;
    ELSIF rPanelCoolingFlow_L_min >= 12800.0 THEN
        arAlm_OnTimer_ms[7] := 0.0;
        arAlm_OffTimer_ms[7] := arAlm_OffTimer_ms[7] + rScanTime_ms;
        IF arAlm_OffTimer_ms[7] >= 800.0 THEN
            arAlm_OffTimer_ms[7] := 800.0;
            abAlm_Active[7] := FALSE;
        END_IF;
    ELSE
        arAlm_OnTimer_ms[7] := MAX(0.0, arAlm_OnTimer_ms[7] - rScanTime_ms);
        arAlm_OffTimer_ms[7] := MAX(0.0, arAlm_OffTimer_ms[7] - rScanTime_ms);
    END_IF;
ELSE
    abAlm_Active[7] := FALSE;
    arAlm_OnTimer_ms[7] := 0.0;
END_IF;
(* Operator Acknowledgment, Latch Reset & Priority Escalation for Channel 07 *)
IF bResetFaultsEdge THEN
    abAlm_Acked[7] := TRUE;
    abAlm_Escalated[7] := FALSE;
    arAlm_EscTimer_s[7] := 0.0;
    IF NOT abAlm_Active[7] THEN
        abAlm_Latched[7] := FALSE;
    END_IF;
END_IF;
IF abAlm_Active[7] AND NOT abAlm_Acked[7] THEN
    arAlm_EscTimer_s[7] := arAlm_EscTimer_s[7] + rDt_s;
    IF arAlm_EscTimer_s[7] >= rAlm_EscTimeout_s THEN
        abAlm_Escalated[7] := TRUE;
    END_IF;
END_IF;

(* --- ISA-18.2 CHANNEL 08 [ALM08_HPUPress_LL | P1]: HPU Manifold Pressure LL <= 135.0 [bar] --- *)
IF NOT abAlm_Shelved[8] THEN
    IF rHPU_HeaderPress_bar <= 135.0 THEN
        arAlm_OffTimer_ms[8] := 0.0;
        arAlm_OnTimer_ms[8] := arAlm_OnTimer_ms[8] + rScanTime_ms;
        IF arAlm_OnTimer_ms[8] >= 200.0 THEN
            arAlm_OnTimer_ms[8] := 200.0;
            IF NOT abAlm_Active[8] THEN
                abAlm_Active[8] := TRUE;
                abAlm_Latched[8] := TRUE;
                abAlm_Acked[8] := FALSE;
                arAlm_EscTimer_s[8] := 0.0;
                abAlm_Escalated[8] := FALSE;
            END_IF;
        END_IF;
    ELSIF rHPU_HeaderPress_bar >= 155.0 THEN
        arAlm_OnTimer_ms[8] := 0.0;
        arAlm_OffTimer_ms[8] := arAlm_OffTimer_ms[8] + rScanTime_ms;
        IF arAlm_OffTimer_ms[8] >= 800.0 THEN
            arAlm_OffTimer_ms[8] := 800.0;
            abAlm_Active[8] := FALSE;
        END_IF;
    ELSE
        arAlm_OnTimer_ms[8] := MAX(0.0, arAlm_OnTimer_ms[8] - rScanTime_ms);
        arAlm_OffTimer_ms[8] := MAX(0.0, arAlm_OffTimer_ms[8] - rScanTime_ms);
    END_IF;
ELSE
    abAlm_Active[8] := FALSE;
    arAlm_OnTimer_ms[8] := 0.0;
END_IF;
(* Operator Acknowledgment, Latch Reset & Priority Escalation for Channel 08 *)
IF bResetFaultsEdge THEN
    abAlm_Acked[8] := TRUE;
    abAlm_Escalated[8] := FALSE;
    arAlm_EscTimer_s[8] := 0.0;
    IF NOT abAlm_Active[8] THEN
        abAlm_Latched[8] := FALSE;
    END_IF;
END_IF;
IF abAlm_Active[8] AND NOT abAlm_Acked[8] THEN
    arAlm_EscTimer_s[8] := arAlm_EscTimer_s[8] + rDt_s;
    IF arAlm_EscTimer_s[8] >= rAlm_EscTimeout_s THEN
        abAlm_Escalated[8] := TRUE;
    END_IF;
END_IF;

(* --- ISA-18.2 CHANNEL 09 [ALM09_HPUTankLvl_LL | P1]: HPU Reservoir Oil Level LL <= 30.0 [%] --- *)
IF NOT abAlm_Shelved[9] THEN
    IF rHPU_TankLevel_pct <= 30.0 THEN
        arAlm_OffTimer_ms[9] := 0.0;
        arAlm_OnTimer_ms[9] := arAlm_OnTimer_ms[9] + rScanTime_ms;
        IF arAlm_OnTimer_ms[9] >= 500.0 THEN
            arAlm_OnTimer_ms[9] := 500.0;
            IF NOT abAlm_Active[9] THEN
                abAlm_Active[9] := TRUE;
                abAlm_Latched[9] := TRUE;
                abAlm_Acked[9] := FALSE;
                arAlm_EscTimer_s[9] := 0.0;
                abAlm_Escalated[9] := FALSE;
            END_IF;
        END_IF;
    ELSIF rHPU_TankLevel_pct >= 40.0 THEN
        arAlm_OnTimer_ms[9] := 0.0;
        arAlm_OffTimer_ms[9] := arAlm_OffTimer_ms[9] + rScanTime_ms;
        IF arAlm_OffTimer_ms[9] >= 1000.0 THEN
            arAlm_OffTimer_ms[9] := 1000.0;
            abAlm_Active[9] := FALSE;
        END_IF;
    ELSE
        arAlm_OnTimer_ms[9] := MAX(0.0, arAlm_OnTimer_ms[9] - rScanTime_ms);
        arAlm_OffTimer_ms[9] := MAX(0.0, arAlm_OffTimer_ms[9] - rScanTime_ms);
    END_IF;
ELSE
    abAlm_Active[9] := FALSE;
    arAlm_OnTimer_ms[9] := 0.0;
END_IF;
(* Operator Acknowledgment, Latch Reset & Priority Escalation for Channel 09 *)
IF bResetFaultsEdge THEN
    abAlm_Acked[9] := TRUE;
    abAlm_Escalated[9] := FALSE;
    arAlm_EscTimer_s[9] := 0.0;
    IF NOT abAlm_Active[9] THEN
        abAlm_Latched[9] := FALSE;
    END_IF;
END_IF;
IF abAlm_Active[9] AND NOT abAlm_Acked[9] THEN
    arAlm_EscTimer_s[9] := arAlm_EscTimer_s[9] + rDt_s;
    IF arAlm_EscTimer_s[9] >= rAlm_EscTimeout_s THEN
        abAlm_Escalated[9] := TRUE;
    END_IF;
END_IF;

(* --- ISA-18.2 CHANNEL 10 [ALM10_XfrmMVA_HH | P1]: Transformer Apparent Power Overload HH >= 152.0 [MVA] --- *)
IF NOT abAlm_Shelved[10] THEN
    IF rTotalApparentPower_MVA >= 152.0 THEN
        arAlm_OffTimer_ms[10] := 0.0;
        arAlm_OnTimer_ms[10] := arAlm_OnTimer_ms[10] + rScanTime_ms;
        IF arAlm_OnTimer_ms[10] >= 250.0 THEN
            arAlm_OnTimer_ms[10] := 250.0;
            IF NOT abAlm_Active[10] THEN
                abAlm_Active[10] := TRUE;
                abAlm_Latched[10] := TRUE;
                abAlm_Acked[10] := FALSE;
                arAlm_EscTimer_s[10] := 0.0;
                abAlm_Escalated[10] := FALSE;
            END_IF;
        END_IF;
    ELSIF rTotalApparentPower_MVA <= 142.0 THEN
        arAlm_OnTimer_ms[10] := 0.0;
        arAlm_OffTimer_ms[10] := arAlm_OffTimer_ms[10] + rScanTime_ms;
        IF arAlm_OffTimer_ms[10] >= 800.0 THEN
            arAlm_OffTimer_ms[10] := 800.0;
            abAlm_Active[10] := FALSE;
        END_IF;
    ELSE
        arAlm_OnTimer_ms[10] := MAX(0.0, arAlm_OnTimer_ms[10] - rScanTime_ms);
        arAlm_OffTimer_ms[10] := MAX(0.0, arAlm_OffTimer_ms[10] - rScanTime_ms);
    END_IF;
ELSE
    abAlm_Active[10] := FALSE;
    arAlm_OnTimer_ms[10] := 0.0;
END_IF;
(* Operator Acknowledgment, Latch Reset & Priority Escalation for Channel 10 *)
IF bResetFaultsEdge THEN
    abAlm_Acked[10] := TRUE;
    abAlm_Escalated[10] := FALSE;
    arAlm_EscTimer_s[10] := 0.0;
    IF NOT abAlm_Active[10] THEN
        abAlm_Latched[10] := FALSE;
    END_IF;
END_IF;
IF abAlm_Active[10] AND NOT abAlm_Acked[10] THEN
    arAlm_EscTimer_s[10] := arAlm_EscTimer_s[10] + rDt_s;
    IF arAlm_EscTimer_s[10] >= rAlm_EscTimeout_s THEN
        abAlm_Escalated[10] := TRUE;
    END_IF;
END_IF;

(* --- ISA-18.2 CHANNEL 11 [ALM11_CurrA_H | P2]: Phase A Electrode Current H >= 86.0 [kA] --- *)
IF NOT abAlm_Shelved[11] THEN
    IF rVotedCurrA_kA >= 86.0 THEN
        arAlm_OffTimer_ms[11] := 0.0;
        arAlm_OnTimer_ms[11] := arAlm_OnTimer_ms[11] + rScanTime_ms;
        IF arAlm_OnTimer_ms[11] >= 150.0 THEN
            arAlm_OnTimer_ms[11] := 150.0;
            IF NOT abAlm_Active[11] THEN
                abAlm_Active[11] := TRUE;
                abAlm_Latched[11] := TRUE;
                abAlm_Acked[11] := FALSE;
                arAlm_EscTimer_s[11] := 0.0;
                abAlm_Escalated[11] := FALSE;
            END_IF;
        END_IF;
    ELSIF rVotedCurrA_kA <= 80.0 THEN
        arAlm_OnTimer_ms[11] := 0.0;
        arAlm_OffTimer_ms[11] := arAlm_OffTimer_ms[11] + rScanTime_ms;
        IF arAlm_OffTimer_ms[11] >= 500.0 THEN
            arAlm_OffTimer_ms[11] := 500.0;
            abAlm_Active[11] := FALSE;
        END_IF;
    ELSE
        arAlm_OnTimer_ms[11] := MAX(0.0, arAlm_OnTimer_ms[11] - rScanTime_ms);
        arAlm_OffTimer_ms[11] := MAX(0.0, arAlm_OffTimer_ms[11] - rScanTime_ms);
    END_IF;
ELSE
    abAlm_Active[11] := FALSE;
    arAlm_OnTimer_ms[11] := 0.0;
END_IF;
(* Operator Acknowledgment, Latch Reset & Priority Escalation for Channel 11 *)
IF bResetFaultsEdge THEN
    abAlm_Acked[11] := TRUE;
    abAlm_Escalated[11] := FALSE;
    arAlm_EscTimer_s[11] := 0.0;
    IF NOT abAlm_Active[11] THEN
        abAlm_Latched[11] := FALSE;
    END_IF;
END_IF;
IF abAlm_Active[11] AND NOT abAlm_Acked[11] THEN
    arAlm_EscTimer_s[11] := arAlm_EscTimer_s[11] + rDt_s;
    IF arAlm_EscTimer_s[11] >= rAlm_EscTimeout_s THEN
        abAlm_Escalated[11] := TRUE;
    END_IF;
END_IF;

(* --- ISA-18.2 CHANNEL 12 [ALM12_CurrB_H | P2]: Phase B Electrode Current H >= 86.0 [kA] --- *)
IF NOT abAlm_Shelved[12] THEN
    IF rVotedCurrB_kA >= 86.0 THEN
        arAlm_OffTimer_ms[12] := 0.0;
        arAlm_OnTimer_ms[12] := arAlm_OnTimer_ms[12] + rScanTime_ms;
        IF arAlm_OnTimer_ms[12] >= 150.0 THEN
            arAlm_OnTimer_ms[12] := 150.0;
            IF NOT abAlm_Active[12] THEN
                abAlm_Active[12] := TRUE;
                abAlm_Latched[12] := TRUE;
                abAlm_Acked[12] := FALSE;
                arAlm_EscTimer_s[12] := 0.0;
                abAlm_Escalated[12] := FALSE;
            END_IF;
        END_IF;
    ELSIF rVotedCurrB_kA <= 80.0 THEN
        arAlm_OnTimer_ms[12] := 0.0;
        arAlm_OffTimer_ms[12] := arAlm_OffTimer_ms[12] + rScanTime_ms;
        IF arAlm_OffTimer_ms[12] >= 500.0 THEN
            arAlm_OffTimer_ms[12] := 500.0;
            abAlm_Active[12] := FALSE;
        END_IF;
    ELSE
        arAlm_OnTimer_ms[12] := MAX(0.0, arAlm_OnTimer_ms[12] - rScanTime_ms);
        arAlm_OffTimer_ms[12] := MAX(0.0, arAlm_OffTimer_ms[12] - rScanTime_ms);
    END_IF;
ELSE
    abAlm_Active[12] := FALSE;
    arAlm_OnTimer_ms[12] := 0.0;
END_IF;
(* Operator Acknowledgment, Latch Reset & Priority Escalation for Channel 12 *)
IF bResetFaultsEdge THEN
    abAlm_Acked[12] := TRUE;
    abAlm_Escalated[12] := FALSE;
    arAlm_EscTimer_s[12] := 0.0;
    IF NOT abAlm_Active[12] THEN
        abAlm_Latched[12] := FALSE;
    END_IF;
END_IF;
IF abAlm_Active[12] AND NOT abAlm_Acked[12] THEN
    arAlm_EscTimer_s[12] := arAlm_EscTimer_s[12] + rDt_s;
    IF arAlm_EscTimer_s[12] >= rAlm_EscTimeout_s THEN
        abAlm_Escalated[12] := TRUE;
    END_IF;
END_IF;

(* --- ISA-18.2 CHANNEL 13 [ALM13_CurrC_H | P2]: Phase C Electrode Current H >= 86.0 [kA] --- *)
IF NOT abAlm_Shelved[13] THEN
    IF rVotedCurrC_kA >= 86.0 THEN
        arAlm_OffTimer_ms[13] := 0.0;
        arAlm_OnTimer_ms[13] := arAlm_OnTimer_ms[13] + rScanTime_ms;
        IF arAlm_OnTimer_ms[13] >= 150.0 THEN
            arAlm_OnTimer_ms[13] := 150.0;
            IF NOT abAlm_Active[13] THEN
                abAlm_Active[13] := TRUE;
                abAlm_Latched[13] := TRUE;
                abAlm_Acked[13] := FALSE;
                arAlm_EscTimer_s[13] := 0.0;
                abAlm_Escalated[13] := FALSE;
            END_IF;
        END_IF;
    ELSIF rVotedCurrC_kA <= 80.0 THEN
        arAlm_OnTimer_ms[13] := 0.0;
        arAlm_OffTimer_ms[13] := arAlm_OffTimer_ms[13] + rScanTime_ms;
        IF arAlm_OffTimer_ms[13] >= 500.0 THEN
            arAlm_OffTimer_ms[13] := 500.0;
            abAlm_Active[13] := FALSE;
        END_IF;
    ELSE
        arAlm_OnTimer_ms[13] := MAX(0.0, arAlm_OnTimer_ms[13] - rScanTime_ms);
        arAlm_OffTimer_ms[13] := MAX(0.0, arAlm_OffTimer_ms[13] - rScanTime_ms);
    END_IF;
ELSE
    abAlm_Active[13] := FALSE;
    arAlm_OnTimer_ms[13] := 0.0;
END_IF;
(* Operator Acknowledgment, Latch Reset & Priority Escalation for Channel 13 *)
IF bResetFaultsEdge THEN
    abAlm_Acked[13] := TRUE;
    abAlm_Escalated[13] := FALSE;
    arAlm_EscTimer_s[13] := 0.0;
    IF NOT abAlm_Active[13] THEN
        abAlm_Latched[13] := FALSE;
    END_IF;
END_IF;
IF abAlm_Active[13] AND NOT abAlm_Acked[13] THEN
    arAlm_EscTimer_s[13] := arAlm_EscTimer_s[13] + rDt_s;
    IF arAlm_EscTimer_s[13] >= rAlm_EscTimeout_s THEN
        abAlm_Escalated[13] := TRUE;
    END_IF;
END_IF;

(* --- ISA-18.2 CHANNEL 14 [ALM14_ImpDevA_H | P2]: Phase A Impedance Deviation H >= 1.85 [mOhm] --- *)
IF NOT abAlm_Shelved[14] THEN
    IF ABS(rImpErrA_mOhm) >= 1.85 THEN
        arAlm_OffTimer_ms[14] := 0.0;
        arAlm_OnTimer_ms[14] := arAlm_OnTimer_ms[14] + rScanTime_ms;
        IF arAlm_OnTimer_ms[14] >= 400.0 THEN
            arAlm_OnTimer_ms[14] := 400.0;
            IF NOT abAlm_Active[14] THEN
                abAlm_Active[14] := TRUE;
                abAlm_Latched[14] := TRUE;
                abAlm_Acked[14] := FALSE;
                arAlm_EscTimer_s[14] := 0.0;
                abAlm_Escalated[14] := FALSE;
            END_IF;
        END_IF;
    ELSIF ABS(rImpErrA_mOhm) <= 1.20 THEN
        arAlm_OnTimer_ms[14] := 0.0;
        arAlm_OffTimer_ms[14] := arAlm_OffTimer_ms[14] + rScanTime_ms;
        IF arAlm_OffTimer_ms[14] >= 600.0 THEN
            arAlm_OffTimer_ms[14] := 600.0;
            abAlm_Active[14] := FALSE;
        END_IF;
    ELSE
        arAlm_OnTimer_ms[14] := MAX(0.0, arAlm_OnTimer_ms[14] - rScanTime_ms);
        arAlm_OffTimer_ms[14] := MAX(0.0, arAlm_OffTimer_ms[14] - rScanTime_ms);
    END_IF;
ELSE
    abAlm_Active[14] := FALSE;
    arAlm_OnTimer_ms[14] := 0.0;
END_IF;
(* Operator Acknowledgment, Latch Reset & Priority Escalation for Channel 14 *)
IF bResetFaultsEdge THEN
    abAlm_Acked[14] := TRUE;
    abAlm_Escalated[14] := FALSE;
    arAlm_EscTimer_s[14] := 0.0;
    IF NOT abAlm_Active[14] THEN
        abAlm_Latched[14] := FALSE;
    END_IF;
END_IF;
IF abAlm_Active[14] AND NOT abAlm_Acked[14] THEN
    arAlm_EscTimer_s[14] := arAlm_EscTimer_s[14] + rDt_s;
    IF arAlm_EscTimer_s[14] >= rAlm_EscTimeout_s THEN
        abAlm_Escalated[14] := TRUE;
    END_IF;
END_IF;

(* --- ISA-18.2 CHANNEL 15 [ALM15_ImpDevB_H | P2]: Phase B Impedance Deviation H >= 1.85 [mOhm] --- *)
IF NOT abAlm_Shelved[15] THEN
    IF ABS(rImpErrB_mOhm) >= 1.85 THEN
        arAlm_OffTimer_ms[15] := 0.0;
        arAlm_OnTimer_ms[15] := arAlm_OnTimer_ms[15] + rScanTime_ms;
        IF arAlm_OnTimer_ms[15] >= 400.0 THEN
            arAlm_OnTimer_ms[15] := 400.0;
            IF NOT abAlm_Active[15] THEN
                abAlm_Active[15] := TRUE;
                abAlm_Latched[15] := TRUE;
                abAlm_Acked[15] := FALSE;
                arAlm_EscTimer_s[15] := 0.0;
                abAlm_Escalated[15] := FALSE;
            END_IF;
        END_IF;
    ELSIF ABS(rImpErrB_mOhm) <= 1.20 THEN
        arAlm_OnTimer_ms[15] := 0.0;
        arAlm_OffTimer_ms[15] := arAlm_OffTimer_ms[15] + rScanTime_ms;
        IF arAlm_OffTimer_ms[15] >= 600.0 THEN
            arAlm_OffTimer_ms[15] := 600.0;
            abAlm_Active[15] := FALSE;
        END_IF;
    ELSE
        arAlm_OnTimer_ms[15] := MAX(0.0, arAlm_OnTimer_ms[15] - rScanTime_ms);
        arAlm_OffTimer_ms[15] := MAX(0.0, arAlm_OffTimer_ms[15] - rScanTime_ms);
    END_IF;
ELSE
    abAlm_Active[15] := FALSE;
    arAlm_OnTimer_ms[15] := 0.0;
END_IF;
(* Operator Acknowledgment, Latch Reset & Priority Escalation for Channel 15 *)
IF bResetFaultsEdge THEN
    abAlm_Acked[15] := TRUE;
    abAlm_Escalated[15] := FALSE;
    arAlm_EscTimer_s[15] := 0.0;
    IF NOT abAlm_Active[15] THEN
        abAlm_Latched[15] := FALSE;
    END_IF;
END_IF;
IF abAlm_Active[15] AND NOT abAlm_Acked[15] THEN
    arAlm_EscTimer_s[15] := arAlm_EscTimer_s[15] + rDt_s;
    IF arAlm_EscTimer_s[15] >= rAlm_EscTimeout_s THEN
        abAlm_Escalated[15] := TRUE;
    END_IF;
END_IF;

(* --- ISA-18.2 CHANNEL 16 [ALM16_ImpDevC_H | P2]: Phase C Impedance Deviation H >= 1.85 [mOhm] --- *)
IF NOT abAlm_Shelved[16] THEN
    IF ABS(rImpErrC_mOhm) >= 1.85 THEN
        arAlm_OffTimer_ms[16] := 0.0;
        arAlm_OnTimer_ms[16] := arAlm_OnTimer_ms[16] + rScanTime_ms;
        IF arAlm_OnTimer_ms[16] >= 400.0 THEN
            arAlm_OnTimer_ms[16] := 400.0;
            IF NOT abAlm_Active[16] THEN
                abAlm_Active[16] := TRUE;
                abAlm_Latched[16] := TRUE;
                abAlm_Acked[16] := FALSE;
                arAlm_EscTimer_s[16] := 0.0;
                abAlm_Escalated[16] := FALSE;
            END_IF;
        END_IF;
    ELSIF ABS(rImpErrC_mOhm) <= 1.20 THEN
        arAlm_OnTimer_ms[16] := 0.0;
        arAlm_OffTimer_ms[16] := arAlm_OffTimer_ms[16] + rScanTime_ms;
        IF arAlm_OffTimer_ms[16] >= 600.0 THEN
            arAlm_OffTimer_ms[16] := 600.0;
            abAlm_Active[16] := FALSE;
        END_IF;
    ELSE
        arAlm_OnTimer_ms[16] := MAX(0.0, arAlm_OnTimer_ms[16] - rScanTime_ms);
        arAlm_OffTimer_ms[16] := MAX(0.0, arAlm_OffTimer_ms[16] - rScanTime_ms);
    END_IF;
ELSE
    abAlm_Active[16] := FALSE;
    arAlm_OnTimer_ms[16] := 0.0;
END_IF;
(* Operator Acknowledgment, Latch Reset & Priority Escalation for Channel 16 *)
IF bResetFaultsEdge THEN
    abAlm_Acked[16] := TRUE;
    abAlm_Escalated[16] := FALSE;
    arAlm_EscTimer_s[16] := 0.0;
    IF NOT abAlm_Active[16] THEN
        abAlm_Latched[16] := FALSE;
    END_IF;
END_IF;
IF abAlm_Active[16] AND NOT abAlm_Acked[16] THEN
    arAlm_EscTimer_s[16] := arAlm_EscTimer_s[16] + rDt_s;
    IF arAlm_EscTimer_s[16] >= rAlm_EscTimeout_s THEN
        abAlm_Escalated[16] := TRUE;
    END_IF;
END_IF;

(* --- ISA-18.2 CHANNEL 17 [ALM17_PanelDeltaT_H | P2]: Sidewall Panel Differential Temp H >= 22.0 [deg C] --- *)
IF NOT abAlm_Shelved[17] THEN
    IF MAX(rPanelZone1_DeltaT_degC, MAX(rPanelZone2_DeltaT_degC, rPanelZone3_DeltaT_degC)) >= 22.0 THEN
        arAlm_OffTimer_ms[17] := 0.0;
        arAlm_OnTimer_ms[17] := arAlm_OnTimer_ms[17] + rScanTime_ms;
        IF arAlm_OnTimer_ms[17] >= 500.0 THEN
            arAlm_OnTimer_ms[17] := 500.0;
            IF NOT abAlm_Active[17] THEN
                abAlm_Active[17] := TRUE;
                abAlm_Latched[17] := TRUE;
                abAlm_Acked[17] := FALSE;
                arAlm_EscTimer_s[17] := 0.0;
                abAlm_Escalated[17] := FALSE;
            END_IF;
        END_IF;
    ELSIF MAX(rPanelZone1_DeltaT_degC, MAX(rPanelZone2_DeltaT_degC, rPanelZone3_DeltaT_degC)) <= 18.5 THEN
        arAlm_OnTimer_ms[17] := 0.0;
        arAlm_OffTimer_ms[17] := arAlm_OffTimer_ms[17] + rScanTime_ms;
        IF arAlm_OffTimer_ms[17] >= 1000.0 THEN
            arAlm_OffTimer_ms[17] := 1000.0;
            abAlm_Active[17] := FALSE;
        END_IF;
    ELSE
        arAlm_OnTimer_ms[17] := MAX(0.0, arAlm_OnTimer_ms[17] - rScanTime_ms);
        arAlm_OffTimer_ms[17] := MAX(0.0, arAlm_OffTimer_ms[17] - rScanTime_ms);
    END_IF;
ELSE
    abAlm_Active[17] := FALSE;
    arAlm_OnTimer_ms[17] := 0.0;
END_IF;
(* Operator Acknowledgment, Latch Reset & Priority Escalation for Channel 17 *)
IF bResetFaultsEdge THEN
    abAlm_Acked[17] := TRUE;
    abAlm_Escalated[17] := FALSE;
    arAlm_EscTimer_s[17] := 0.0;
    IF NOT abAlm_Active[17] THEN
        abAlm_Latched[17] := FALSE;
    END_IF;
END_IF;
IF abAlm_Active[17] AND NOT abAlm_Acked[17] THEN
    arAlm_EscTimer_s[17] := arAlm_EscTimer_s[17] + rDt_s;
    IF arAlm_EscTimer_s[17] >= rAlm_EscTimeout_s THEN
        abAlm_Escalated[17] := TRUE;
    END_IF;
END_IF;

(* --- ISA-18.2 CHANNEL 18 [ALM18_PanelOutT_H | P2]: Panel Max Outlet Temp H >= 58.0 [deg C] --- *)
IF NOT abAlm_Shelved[18] THEN
    IF rPanelMaxOutletTemp_degC >= 58.0 THEN
        arAlm_OffTimer_ms[18] := 0.0;
        arAlm_OnTimer_ms[18] := arAlm_OnTimer_ms[18] + rScanTime_ms;
        IF arAlm_OnTimer_ms[18] >= 500.0 THEN
            arAlm_OnTimer_ms[18] := 500.0;
            IF NOT abAlm_Active[18] THEN
                abAlm_Active[18] := TRUE;
                abAlm_Latched[18] := TRUE;
                abAlm_Acked[18] := FALSE;
                arAlm_EscTimer_s[18] := 0.0;
                abAlm_Escalated[18] := FALSE;
            END_IF;
        END_IF;
    ELSIF rPanelMaxOutletTemp_degC <= 53.0 THEN
        arAlm_OnTimer_ms[18] := 0.0;
        arAlm_OffTimer_ms[18] := arAlm_OffTimer_ms[18] + rScanTime_ms;
        IF arAlm_OffTimer_ms[18] >= 1000.0 THEN
            arAlm_OffTimer_ms[18] := 1000.0;
            abAlm_Active[18] := FALSE;
        END_IF;
    ELSE
        arAlm_OnTimer_ms[18] := MAX(0.0, arAlm_OnTimer_ms[18] - rScanTime_ms);
        arAlm_OffTimer_ms[18] := MAX(0.0, arAlm_OffTimer_ms[18] - rScanTime_ms);
    END_IF;
ELSE
    abAlm_Active[18] := FALSE;
    arAlm_OnTimer_ms[18] := 0.0;
END_IF;
(* Operator Acknowledgment, Latch Reset & Priority Escalation for Channel 18 *)
IF bResetFaultsEdge THEN
    abAlm_Acked[18] := TRUE;
    abAlm_Escalated[18] := FALSE;
    arAlm_EscTimer_s[18] := 0.0;
    IF NOT abAlm_Active[18] THEN
        abAlm_Latched[18] := FALSE;
    END_IF;
END_IF;
IF abAlm_Active[18] AND NOT abAlm_Acked[18] THEN
    arAlm_EscTimer_s[18] := arAlm_EscTimer_s[18] + rDt_s;
    IF arAlm_EscTimer_s[18] >= rAlm_EscTimeout_s THEN
        abAlm_Escalated[18] := TRUE;
    END_IF;
END_IF;

(* --- ISA-18.2 CHANNEL 19 [ALM19_OLTC_OilT_H | P2]: OLTC Diverter Oil Temp H >= 85.0 [deg C] --- *)
IF NOT abAlm_Shelved[19] THEN
    IF rOLTC_DiverterTemp_degC >= 85.0 THEN
        arAlm_OffTimer_ms[19] := 0.0;
        arAlm_OnTimer_ms[19] := arAlm_OnTimer_ms[19] + rScanTime_ms;
        IF arAlm_OnTimer_ms[19] >= 1000.0 THEN
            arAlm_OnTimer_ms[19] := 1000.0;
            IF NOT abAlm_Active[19] THEN
                abAlm_Active[19] := TRUE;
                abAlm_Latched[19] := TRUE;
                abAlm_Acked[19] := FALSE;
                arAlm_EscTimer_s[19] := 0.0;
                abAlm_Escalated[19] := FALSE;
            END_IF;
        END_IF;
    ELSIF rOLTC_DiverterTemp_degC <= 78.0 THEN
        arAlm_OnTimer_ms[19] := 0.0;
        arAlm_OffTimer_ms[19] := arAlm_OffTimer_ms[19] + rScanTime_ms;
        IF arAlm_OffTimer_ms[19] >= 2000.0 THEN
            arAlm_OffTimer_ms[19] := 2000.0;
            abAlm_Active[19] := FALSE;
        END_IF;
    ELSE
        arAlm_OnTimer_ms[19] := MAX(0.0, arAlm_OnTimer_ms[19] - rScanTime_ms);
        arAlm_OffTimer_ms[19] := MAX(0.0, arAlm_OffTimer_ms[19] - rScanTime_ms);
    END_IF;
ELSE
    abAlm_Active[19] := FALSE;
    arAlm_OnTimer_ms[19] := 0.0;
END_IF;
(* Operator Acknowledgment, Latch Reset & Priority Escalation for Channel 19 *)
IF bResetFaultsEdge THEN
    abAlm_Acked[19] := TRUE;
    abAlm_Escalated[19] := FALSE;
    arAlm_EscTimer_s[19] := 0.0;
    IF NOT abAlm_Active[19] THEN
        abAlm_Latched[19] := FALSE;
    END_IF;
END_IF;
IF abAlm_Active[19] AND NOT abAlm_Acked[19] THEN
    arAlm_EscTimer_s[19] := arAlm_EscTimer_s[19] + rDt_s;
    IF arAlm_EscTimer_s[19] >= rAlm_EscTimeout_s THEN
        abAlm_Escalated[19] := TRUE;
    END_IF;
END_IF;

(* --- ISA-18.2 CHANNEL 20 [ALM20_HPU_OilTemp_H | P2]: Hydraulic Oil Temperature H >= 65.0 [deg C] --- *)
IF NOT abAlm_Shelved[20] THEN
    IF rHPU_OilTemp_degC >= 65.0 THEN
        arAlm_OffTimer_ms[20] := 0.0;
        arAlm_OnTimer_ms[20] := arAlm_OnTimer_ms[20] + rScanTime_ms;
        IF arAlm_OnTimer_ms[20] >= 1000.0 THEN
            arAlm_OnTimer_ms[20] := 1000.0;
            IF NOT abAlm_Active[20] THEN
                abAlm_Active[20] := TRUE;
                abAlm_Latched[20] := TRUE;
                abAlm_Acked[20] := FALSE;
                arAlm_EscTimer_s[20] := 0.0;
                abAlm_Escalated[20] := FALSE;
            END_IF;
        END_IF;
    ELSIF rHPU_OilTemp_degC <= 58.0 THEN
        arAlm_OnTimer_ms[20] := 0.0;
        arAlm_OffTimer_ms[20] := arAlm_OffTimer_ms[20] + rScanTime_ms;
        IF arAlm_OffTimer_ms[20] >= 2000.0 THEN
            arAlm_OffTimer_ms[20] := 2000.0;
            abAlm_Active[20] := FALSE;
        END_IF;
    ELSE
        arAlm_OnTimer_ms[20] := MAX(0.0, arAlm_OnTimer_ms[20] - rScanTime_ms);
        arAlm_OffTimer_ms[20] := MAX(0.0, arAlm_OffTimer_ms[20] - rScanTime_ms);
    END_IF;
ELSE
    abAlm_Active[20] := FALSE;
    arAlm_OnTimer_ms[20] := 0.0;
END_IF;
(* Operator Acknowledgment, Latch Reset & Priority Escalation for Channel 20 *)
IF bResetFaultsEdge THEN
    abAlm_Acked[20] := TRUE;
    abAlm_Escalated[20] := FALSE;
    arAlm_EscTimer_s[20] := 0.0;
    IF NOT abAlm_Active[20] THEN
        abAlm_Latched[20] := FALSE;
    END_IF;
END_IF;
IF abAlm_Active[20] AND NOT abAlm_Acked[20] THEN
    arAlm_EscTimer_s[20] := arAlm_EscTimer_s[20] + rDt_s;
    IF arAlm_EscTimer_s[20] >= rAlm_EscTimeout_s THEN
        abAlm_Escalated[20] := TRUE;
    END_IF;
END_IF;

(* --- ISA-18.2 CHANNEL 21 [ALM21_HydPress_L | P2]: Mast Cylinder Load Pressure L <= 40.0 [bar] --- *)
IF NOT abAlm_Shelved[21] THEN
    IF MIN(rVotedPressA_bar, MIN(rVotedPressB_bar, rVotedPressC_bar)) <= 40.0 THEN
        arAlm_OffTimer_ms[21] := 0.0;
        arAlm_OnTimer_ms[21] := arAlm_OnTimer_ms[21] + rScanTime_ms;
        IF arAlm_OnTimer_ms[21] >= 200.0 THEN
            arAlm_OnTimer_ms[21] := 200.0;
            IF NOT abAlm_Active[21] THEN
                abAlm_Active[21] := TRUE;
                abAlm_Latched[21] := TRUE;
                abAlm_Acked[21] := FALSE;
                arAlm_EscTimer_s[21] := 0.0;
                abAlm_Escalated[21] := FALSE;
            END_IF;
        END_IF;
    ELSIF MIN(rVotedPressA_bar, MIN(rVotedPressB_bar, rVotedPressC_bar)) >= 55.0 THEN
        arAlm_OnTimer_ms[21] := 0.0;
        arAlm_OffTimer_ms[21] := arAlm_OffTimer_ms[21] + rScanTime_ms;
        IF arAlm_OffTimer_ms[21] >= 500.0 THEN
            arAlm_OffTimer_ms[21] := 500.0;
            abAlm_Active[21] := FALSE;
        END_IF;
    ELSE
        arAlm_OnTimer_ms[21] := MAX(0.0, arAlm_OnTimer_ms[21] - rScanTime_ms);
        arAlm_OffTimer_ms[21] := MAX(0.0, arAlm_OffTimer_ms[21] - rScanTime_ms);
    END_IF;
ELSE
    abAlm_Active[21] := FALSE;
    arAlm_OnTimer_ms[21] := 0.0;
END_IF;
(* Operator Acknowledgment, Latch Reset & Priority Escalation for Channel 21 *)
IF bResetFaultsEdge THEN
    abAlm_Acked[21] := TRUE;
    abAlm_Escalated[21] := FALSE;
    arAlm_EscTimer_s[21] := 0.0;
    IF NOT abAlm_Active[21] THEN
        abAlm_Latched[21] := FALSE;
    END_IF;
END_IF;
IF abAlm_Active[21] AND NOT abAlm_Acked[21] THEN
    arAlm_EscTimer_s[21] := arAlm_EscTimer_s[21] + rDt_s;
    IF arAlm_EscTimer_s[21] >= rAlm_EscTimeout_s THEN
        abAlm_Escalated[21] := TRUE;
    END_IF;
END_IF;

(* --- ISA-18.2 CHANNEL 22 [ALM22_XfrmWinding_H | P2]: Transformer Winding Hot-Spot H >= 100.0 [deg C] --- *)
IF NOT abAlm_Shelved[22] THEN
    IF rXfrmWindingHotSpot_degC >= 100.0 THEN
        arAlm_OffTimer_ms[22] := 0.0;
        arAlm_OnTimer_ms[22] := arAlm_OnTimer_ms[22] + rScanTime_ms;
        IF arAlm_OnTimer_ms[22] >= 500.0 THEN
            arAlm_OnTimer_ms[22] := 500.0;
            IF NOT abAlm_Active[22] THEN
                abAlm_Active[22] := TRUE;
                abAlm_Latched[22] := TRUE;
                abAlm_Acked[22] := FALSE;
                arAlm_EscTimer_s[22] := 0.0;
                abAlm_Escalated[22] := FALSE;
            END_IF;
        END_IF;
    ELSIF rXfrmWindingHotSpot_degC <= 93.0 THEN
        arAlm_OnTimer_ms[22] := 0.0;
        arAlm_OffTimer_ms[22] := arAlm_OffTimer_ms[22] + rScanTime_ms;
        IF arAlm_OffTimer_ms[22] >= 1000.0 THEN
            arAlm_OffTimer_ms[22] := 1000.0;
            abAlm_Active[22] := FALSE;
        END_IF;
    ELSE
        arAlm_OnTimer_ms[22] := MAX(0.0, arAlm_OnTimer_ms[22] - rScanTime_ms);
        arAlm_OffTimer_ms[22] := MAX(0.0, arAlm_OffTimer_ms[22] - rScanTime_ms);
    END_IF;
ELSE
    abAlm_Active[22] := FALSE;
    arAlm_OnTimer_ms[22] := 0.0;
END_IF;
(* Operator Acknowledgment, Latch Reset & Priority Escalation for Channel 22 *)
IF bResetFaultsEdge THEN
    abAlm_Acked[22] := TRUE;
    abAlm_Escalated[22] := FALSE;
    arAlm_EscTimer_s[22] := 0.0;
    IF NOT abAlm_Active[22] THEN
        abAlm_Latched[22] := FALSE;
    END_IF;
END_IF;
IF abAlm_Active[22] AND NOT abAlm_Acked[22] THEN
    arAlm_EscTimer_s[22] := arAlm_EscTimer_s[22] + rDt_s;
    IF arAlm_EscTimer_s[22] >= rAlm_EscTimeout_s THEN
        abAlm_Escalated[22] := TRUE;
    END_IF;
END_IF;

(* --- ISA-18.2 CHANNEL 23 [ALM23_CaveIn_A | P3]: Phase A Scrap Cave-In Short-Circuit Detected [-] --- *)
IF NOT abAlm_Shelved[23] THEN
    IF bScrapCaveInA_Detected THEN
        arAlm_OffTimer_ms[23] := 0.0;
        arAlm_OnTimer_ms[23] := arAlm_OnTimer_ms[23] + rScanTime_ms;
        IF arAlm_OnTimer_ms[23] >= 50.0 THEN
            arAlm_OnTimer_ms[23] := 50.0;
            IF NOT abAlm_Active[23] THEN
                abAlm_Active[23] := TRUE;
                abAlm_Latched[23] := TRUE;
                abAlm_Acked[23] := FALSE;
                arAlm_EscTimer_s[23] := 0.0;
                abAlm_Escalated[23] := FALSE;
            END_IF;
        END_IF;
    ELSIF NOT bScrapCaveInA_Detected THEN
        arAlm_OnTimer_ms[23] := 0.0;
        arAlm_OffTimer_ms[23] := arAlm_OffTimer_ms[23] + rScanTime_ms;
        IF arAlm_OffTimer_ms[23] >= 600.0 THEN
            arAlm_OffTimer_ms[23] := 600.0;
            abAlm_Active[23] := FALSE;
        END_IF;
    ELSE
        arAlm_OnTimer_ms[23] := MAX(0.0, arAlm_OnTimer_ms[23] - rScanTime_ms);
        arAlm_OffTimer_ms[23] := MAX(0.0, arAlm_OffTimer_ms[23] - rScanTime_ms);
    END_IF;
ELSE
    abAlm_Active[23] := FALSE;
    arAlm_OnTimer_ms[23] := 0.0;
END_IF;
(* Operator Acknowledgment, Latch Reset & Priority Escalation for Channel 23 *)
IF bResetFaultsEdge THEN
    abAlm_Acked[23] := TRUE;
    abAlm_Escalated[23] := FALSE;
    arAlm_EscTimer_s[23] := 0.0;
    IF NOT abAlm_Active[23] THEN
        abAlm_Latched[23] := FALSE;
    END_IF;
END_IF;
IF abAlm_Active[23] AND NOT abAlm_Acked[23] THEN
    arAlm_EscTimer_s[23] := arAlm_EscTimer_s[23] + rDt_s;
    IF arAlm_EscTimer_s[23] >= rAlm_EscTimeout_s THEN
        abAlm_Escalated[23] := TRUE;
    END_IF;
END_IF;

(* --- ISA-18.2 CHANNEL 24 [ALM24_CaveIn_B | P3]: Phase B Scrap Cave-In Short-Circuit Detected [-] --- *)
IF NOT abAlm_Shelved[24] THEN
    IF bScrapCaveInB_Detected THEN
        arAlm_OffTimer_ms[24] := 0.0;
        arAlm_OnTimer_ms[24] := arAlm_OnTimer_ms[24] + rScanTime_ms;
        IF arAlm_OnTimer_ms[24] >= 50.0 THEN
            arAlm_OnTimer_ms[24] := 50.0;
            IF NOT abAlm_Active[24] THEN
                abAlm_Active[24] := TRUE;
                abAlm_Latched[24] := TRUE;
                abAlm_Acked[24] := FALSE;
                arAlm_EscTimer_s[24] := 0.0;
                abAlm_Escalated[24] := FALSE;
            END_IF;
        END_IF;
    ELSIF NOT bScrapCaveInB_Detected THEN
        arAlm_OnTimer_ms[24] := 0.0;
        arAlm_OffTimer_ms[24] := arAlm_OffTimer_ms[24] + rScanTime_ms;
        IF arAlm_OffTimer_ms[24] >= 600.0 THEN
            arAlm_OffTimer_ms[24] := 600.0;
            abAlm_Active[24] := FALSE;
        END_IF;
    ELSE
        arAlm_OnTimer_ms[24] := MAX(0.0, arAlm_OnTimer_ms[24] - rScanTime_ms);
        arAlm_OffTimer_ms[24] := MAX(0.0, arAlm_OffTimer_ms[24] - rScanTime_ms);
    END_IF;
ELSE
    abAlm_Active[24] := FALSE;
    arAlm_OnTimer_ms[24] := 0.0;
END_IF;
(* Operator Acknowledgment, Latch Reset & Priority Escalation for Channel 24 *)
IF bResetFaultsEdge THEN
    abAlm_Acked[24] := TRUE;
    abAlm_Escalated[24] := FALSE;
    arAlm_EscTimer_s[24] := 0.0;
    IF NOT abAlm_Active[24] THEN
        abAlm_Latched[24] := FALSE;
    END_IF;
END_IF;
IF abAlm_Active[24] AND NOT abAlm_Acked[24] THEN
    arAlm_EscTimer_s[24] := arAlm_EscTimer_s[24] + rDt_s;
    IF arAlm_EscTimer_s[24] >= rAlm_EscTimeout_s THEN
        abAlm_Escalated[24] := TRUE;
    END_IF;
END_IF;

(* --- ISA-18.2 CHANNEL 25 [ALM25_CaveIn_C | P3]: Phase C Scrap Cave-In Short-Circuit Detected [-] --- *)
IF NOT abAlm_Shelved[25] THEN
    IF bScrapCaveInC_Detected THEN
        arAlm_OffTimer_ms[25] := 0.0;
        arAlm_OnTimer_ms[25] := arAlm_OnTimer_ms[25] + rScanTime_ms;
        IF arAlm_OnTimer_ms[25] >= 50.0 THEN
            arAlm_OnTimer_ms[25] := 50.0;
            IF NOT abAlm_Active[25] THEN
                abAlm_Active[25] := TRUE;
                abAlm_Latched[25] := TRUE;
                abAlm_Acked[25] := FALSE;
                arAlm_EscTimer_s[25] := 0.0;
                abAlm_Escalated[25] := FALSE;
            END_IF;
        END_IF;
    ELSIF NOT bScrapCaveInC_Detected THEN
        arAlm_OnTimer_ms[25] := 0.0;
        arAlm_OffTimer_ms[25] := arAlm_OffTimer_ms[25] + rScanTime_ms;
        IF arAlm_OffTimer_ms[25] >= 600.0 THEN
            arAlm_OffTimer_ms[25] := 600.0;
            abAlm_Active[25] := FALSE;
        END_IF;
    ELSE
        arAlm_OnTimer_ms[25] := MAX(0.0, arAlm_OnTimer_ms[25] - rScanTime_ms);
        arAlm_OffTimer_ms[25] := MAX(0.0, arAlm_OffTimer_ms[25] - rScanTime_ms);
    END_IF;
ELSE
    abAlm_Active[25] := FALSE;
    arAlm_OnTimer_ms[25] := 0.0;
END_IF;
(* Operator Acknowledgment, Latch Reset & Priority Escalation for Channel 25 *)
IF bResetFaultsEdge THEN
    abAlm_Acked[25] := TRUE;
    abAlm_Escalated[25] := FALSE;
    arAlm_EscTimer_s[25] := 0.0;
    IF NOT abAlm_Active[25] THEN
        abAlm_Latched[25] := FALSE;
    END_IF;
END_IF;
IF abAlm_Active[25] AND NOT abAlm_Acked[25] THEN
    arAlm_EscTimer_s[25] := arAlm_EscTimer_s[25] + rDt_s;
    IF arAlm_EscTimer_s[25] >= rAlm_EscTimeout_s THEN
        abAlm_Escalated[25] := TRUE;
    END_IF;
END_IF;

(* --- ISA-18.2 CHANNEL 26 [ALM26_ArcExtinct_A | P3]: Phase A Open-Circuit Arc Extinction [-] --- *)
IF NOT abAlm_Shelved[26] THEN
    IF bArcExtinctionA THEN
        arAlm_OffTimer_ms[26] := 0.0;
        arAlm_OnTimer_ms[26] := arAlm_OnTimer_ms[26] + rScanTime_ms;
        IF arAlm_OnTimer_ms[26] >= 120.0 THEN
            arAlm_OnTimer_ms[26] := 120.0;
            IF NOT abAlm_Active[26] THEN
                abAlm_Active[26] := TRUE;
                abAlm_Latched[26] := TRUE;
                abAlm_Acked[26] := FALSE;
                arAlm_EscTimer_s[26] := 0.0;
                abAlm_Escalated[26] := FALSE;
            END_IF;
        END_IF;
    ELSIF NOT bArcExtinctionA THEN
        arAlm_OnTimer_ms[26] := 0.0;
        arAlm_OffTimer_ms[26] := arAlm_OffTimer_ms[26] + rScanTime_ms;
        IF arAlm_OffTimer_ms[26] >= 400.0 THEN
            arAlm_OffTimer_ms[26] := 400.0;
            abAlm_Active[26] := FALSE;
        END_IF;
    ELSE
        arAlm_OnTimer_ms[26] := MAX(0.0, arAlm_OnTimer_ms[26] - rScanTime_ms);
        arAlm_OffTimer_ms[26] := MAX(0.0, arAlm_OffTimer_ms[26] - rScanTime_ms);
    END_IF;
ELSE
    abAlm_Active[26] := FALSE;
    arAlm_OnTimer_ms[26] := 0.0;
END_IF;
(* Operator Acknowledgment, Latch Reset & Priority Escalation for Channel 26 *)
IF bResetFaultsEdge THEN
    abAlm_Acked[26] := TRUE;
    abAlm_Escalated[26] := FALSE;
    arAlm_EscTimer_s[26] := 0.0;
    IF NOT abAlm_Active[26] THEN
        abAlm_Latched[26] := FALSE;
    END_IF;
END_IF;
IF abAlm_Active[26] AND NOT abAlm_Acked[26] THEN
    arAlm_EscTimer_s[26] := arAlm_EscTimer_s[26] + rDt_s;
    IF arAlm_EscTimer_s[26] >= rAlm_EscTimeout_s THEN
        abAlm_Escalated[26] := TRUE;
    END_IF;
END_IF;

(* --- ISA-18.2 CHANNEL 27 [ALM27_ArcExtinct_B | P3]: Phase B Open-Circuit Arc Extinction [-] --- *)
IF NOT abAlm_Shelved[27] THEN
    IF bArcExtinctionB THEN
        arAlm_OffTimer_ms[27] := 0.0;
        arAlm_OnTimer_ms[27] := arAlm_OnTimer_ms[27] + rScanTime_ms;
        IF arAlm_OnTimer_ms[27] >= 120.0 THEN
            arAlm_OnTimer_ms[27] := 120.0;
            IF NOT abAlm_Active[27] THEN
                abAlm_Active[27] := TRUE;
                abAlm_Latched[27] := TRUE;
                abAlm_Acked[27] := FALSE;
                arAlm_EscTimer_s[27] := 0.0;
                abAlm_Escalated[27] := FALSE;
            END_IF;
        END_IF;
    ELSIF NOT bArcExtinctionB THEN
        arAlm_OnTimer_ms[27] := 0.0;
        arAlm_OffTimer_ms[27] := arAlm_OffTimer_ms[27] + rScanTime_ms;
        IF arAlm_OffTimer_ms[27] >= 400.0 THEN
            arAlm_OffTimer_ms[27] := 400.0;
            abAlm_Active[27] := FALSE;
        END_IF;
    ELSE
        arAlm_OnTimer_ms[27] := MAX(0.0, arAlm_OnTimer_ms[27] - rScanTime_ms);
        arAlm_OffTimer_ms[27] := MAX(0.0, arAlm_OffTimer_ms[27] - rScanTime_ms);
    END_IF;
ELSE
    abAlm_Active[27] := FALSE;
    arAlm_OnTimer_ms[27] := 0.0;
END_IF;
(* Operator Acknowledgment, Latch Reset & Priority Escalation for Channel 27 *)
IF bResetFaultsEdge THEN
    abAlm_Acked[27] := TRUE;
    abAlm_Escalated[27] := FALSE;
    arAlm_EscTimer_s[27] := 0.0;
    IF NOT abAlm_Active[27] THEN
        abAlm_Latched[27] := FALSE;
    END_IF;
END_IF;
IF abAlm_Active[27] AND NOT abAlm_Acked[27] THEN
    arAlm_EscTimer_s[27] := arAlm_EscTimer_s[27] + rDt_s;
    IF arAlm_EscTimer_s[27] >= rAlm_EscTimeout_s THEN
        abAlm_Escalated[27] := TRUE;
    END_IF;
END_IF;

(* --- ISA-18.2 CHANNEL 28 [ALM28_ArcExtinct_C | P3]: Phase C Open-Circuit Arc Extinction [-] --- *)
IF NOT abAlm_Shelved[28] THEN
    IF bArcExtinctionC THEN
        arAlm_OffTimer_ms[28] := 0.0;
        arAlm_OnTimer_ms[28] := arAlm_OnTimer_ms[28] + rScanTime_ms;
        IF arAlm_OnTimer_ms[28] >= 120.0 THEN
            arAlm_OnTimer_ms[28] := 120.0;
            IF NOT abAlm_Active[28] THEN
                abAlm_Active[28] := TRUE;
                abAlm_Latched[28] := TRUE;
                abAlm_Acked[28] := FALSE;
                arAlm_EscTimer_s[28] := 0.0;
                abAlm_Escalated[28] := FALSE;
            END_IF;
        END_IF;
    ELSIF NOT bArcExtinctionC THEN
        arAlm_OnTimer_ms[28] := 0.0;
        arAlm_OffTimer_ms[28] := arAlm_OffTimer_ms[28] + rScanTime_ms;
        IF arAlm_OffTimer_ms[28] >= 400.0 THEN
            arAlm_OffTimer_ms[28] := 400.0;
            abAlm_Active[28] := FALSE;
        END_IF;
    ELSE
        arAlm_OnTimer_ms[28] := MAX(0.0, arAlm_OnTimer_ms[28] - rScanTime_ms);
        arAlm_OffTimer_ms[28] := MAX(0.0, arAlm_OffTimer_ms[28] - rScanTime_ms);
    END_IF;
ELSE
    abAlm_Active[28] := FALSE;
    arAlm_OnTimer_ms[28] := 0.0;
END_IF;
(* Operator Acknowledgment, Latch Reset & Priority Escalation for Channel 28 *)
IF bResetFaultsEdge THEN
    abAlm_Acked[28] := TRUE;
    abAlm_Escalated[28] := FALSE;
    arAlm_EscTimer_s[28] := 0.0;
    IF NOT abAlm_Active[28] THEN
        abAlm_Latched[28] := FALSE;
    END_IF;
END_IF;
IF abAlm_Active[28] AND NOT abAlm_Acked[28] THEN
    arAlm_EscTimer_s[28] := arAlm_EscTimer_s[28] + rDt_s;
    IF arAlm_EscTimer_s[28] >= rAlm_EscTimeout_s THEN
        abAlm_Escalated[28] := TRUE;
    END_IF;
END_IF;

(* --- ISA-18.2 CHANNEL 29 [ALM29_FoamySlag_L | P3]: Flat-Bath Foamy Slag Coverage Low <= 32.0 [%] --- *)
IF NOT abAlm_Shelved[29] THEN
    IF (iMeltSubState = 3) AND (rFoamySlagIndex_pct <= 32.0) THEN
        arAlm_OffTimer_ms[29] := 0.0;
        arAlm_OnTimer_ms[29] := arAlm_OnTimer_ms[29] + rScanTime_ms;
        IF arAlm_OnTimer_ms[29] >= 1500.0 THEN
            arAlm_OnTimer_ms[29] := 1500.0;
            IF NOT abAlm_Active[29] THEN
                abAlm_Active[29] := TRUE;
                abAlm_Latched[29] := TRUE;
                abAlm_Acked[29] := FALSE;
                arAlm_EscTimer_s[29] := 0.0;
                abAlm_Escalated[29] := FALSE;
            END_IF;
        END_IF;
    ELSIF rFoamySlagIndex_pct >= 45.0 THEN
        arAlm_OnTimer_ms[29] := 0.0;
        arAlm_OffTimer_ms[29] := arAlm_OffTimer_ms[29] + rScanTime_ms;
        IF arAlm_OffTimer_ms[29] >= 2000.0 THEN
            arAlm_OffTimer_ms[29] := 2000.0;
            abAlm_Active[29] := FALSE;
        END_IF;
    ELSE
        arAlm_OnTimer_ms[29] := MAX(0.0, arAlm_OnTimer_ms[29] - rScanTime_ms);
        arAlm_OffTimer_ms[29] := MAX(0.0, arAlm_OffTimer_ms[29] - rScanTime_ms);
    END_IF;
ELSE
    abAlm_Active[29] := FALSE;
    arAlm_OnTimer_ms[29] := 0.0;
END_IF;
(* Operator Acknowledgment, Latch Reset & Priority Escalation for Channel 29 *)
IF bResetFaultsEdge THEN
    abAlm_Acked[29] := TRUE;
    abAlm_Escalated[29] := FALSE;
    arAlm_EscTimer_s[29] := 0.0;
    IF NOT abAlm_Active[29] THEN
        abAlm_Latched[29] := FALSE;
    END_IF;
END_IF;
IF abAlm_Active[29] AND NOT abAlm_Acked[29] THEN
    arAlm_EscTimer_s[29] := arAlm_EscTimer_s[29] + rDt_s;
    IF arAlm_EscTimer_s[29] >= rAlm_EscTimeout_s THEN
        abAlm_Escalated[29] := TRUE;
    END_IF;
END_IF;

(* --- ISA-18.2 CHANNEL 30 [ALM30_HarmTHD_H | P3]: Arc Voltage Harmonic THD High >= 16.5 [%] --- *)
IF NOT abAlm_Shelved[30] THEN
    IF MAX(rVoltTHD_A_pct, MAX(rVoltTHD_B_pct, rVoltTHD_C_pct)) >= 16.5 THEN
        arAlm_OffTimer_ms[30] := 0.0;
        arAlm_OnTimer_ms[30] := arAlm_OnTimer_ms[30] + rScanTime_ms;
        IF arAlm_OnTimer_ms[30] >= 400.0 THEN
            arAlm_OnTimer_ms[30] := 400.0;
            IF NOT abAlm_Active[30] THEN
                abAlm_Active[30] := TRUE;
                abAlm_Latched[30] := TRUE;
                abAlm_Acked[30] := FALSE;
                arAlm_EscTimer_s[30] := 0.0;
                abAlm_Escalated[30] := FALSE;
            END_IF;
        END_IF;
    ELSIF MAX(rVoltTHD_A_pct, MAX(rVoltTHD_B_pct, rVoltTHD_C_pct)) <= 12.5 THEN
        arAlm_OnTimer_ms[30] := 0.0;
        arAlm_OffTimer_ms[30] := arAlm_OffTimer_ms[30] + rScanTime_ms;
        IF arAlm_OffTimer_ms[30] >= 800.0 THEN
            arAlm_OffTimer_ms[30] := 800.0;
            abAlm_Active[30] := FALSE;
        END_IF;
    ELSE
        arAlm_OnTimer_ms[30] := MAX(0.0, arAlm_OnTimer_ms[30] - rScanTime_ms);
        arAlm_OffTimer_ms[30] := MAX(0.0, arAlm_OffTimer_ms[30] - rScanTime_ms);
    END_IF;
ELSE
    abAlm_Active[30] := FALSE;
    arAlm_OnTimer_ms[30] := 0.0;
END_IF;
(* Operator Acknowledgment, Latch Reset & Priority Escalation for Channel 30 *)
IF bResetFaultsEdge THEN
    abAlm_Acked[30] := TRUE;
    abAlm_Escalated[30] := FALSE;
    arAlm_EscTimer_s[30] := 0.0;
    IF NOT abAlm_Active[30] THEN
        abAlm_Latched[30] := FALSE;
    END_IF;
END_IF;
IF abAlm_Active[30] AND NOT abAlm_Acked[30] THEN
    arAlm_EscTimer_s[30] := arAlm_EscTimer_s[30] + rDt_s;
    IF arAlm_EscTimer_s[30] >= rAlm_EscTimeout_s THEN
        abAlm_Escalated[30] := TRUE;
    END_IF;
END_IF;

(* --- ISA-18.2 CHANNEL 31 [ALM31_DC_Offset_H | P3]: Asymmetric DC Arc Rectification Offset H >= 32.0 [V] --- *)
IF NOT abAlm_Shelved[31] THEN
    IF MAX(ABS(rArcDC_OffsetA_V), MAX(ABS(rArcDC_OffsetB_V), ABS(rArcDC_OffsetC_V))) >= 32.0 THEN
        arAlm_OffTimer_ms[31] := 0.0;
        arAlm_OnTimer_ms[31] := arAlm_OnTimer_ms[31] + rScanTime_ms;
        IF arAlm_OnTimer_ms[31] >= 300.0 THEN
            arAlm_OnTimer_ms[31] := 300.0;
            IF NOT abAlm_Active[31] THEN
                abAlm_Active[31] := TRUE;
                abAlm_Latched[31] := TRUE;
                abAlm_Acked[31] := FALSE;
                arAlm_EscTimer_s[31] := 0.0;
                abAlm_Escalated[31] := FALSE;
            END_IF;
        END_IF;
    ELSIF MAX(ABS(rArcDC_OffsetA_V), MAX(ABS(rArcDC_OffsetB_V), ABS(rArcDC_OffsetC_V))) <= 22.0 THEN
        arAlm_OnTimer_ms[31] := 0.0;
        arAlm_OffTimer_ms[31] := arAlm_OffTimer_ms[31] + rScanTime_ms;
        IF arAlm_OffTimer_ms[31] >= 600.0 THEN
            arAlm_OffTimer_ms[31] := 600.0;
            abAlm_Active[31] := FALSE;
        END_IF;
    ELSE
        arAlm_OnTimer_ms[31] := MAX(0.0, arAlm_OnTimer_ms[31] - rScanTime_ms);
        arAlm_OffTimer_ms[31] := MAX(0.0, arAlm_OffTimer_ms[31] - rScanTime_ms);
    END_IF;
ELSE
    abAlm_Active[31] := FALSE;
    arAlm_OnTimer_ms[31] := 0.0;
END_IF;
(* Operator Acknowledgment, Latch Reset & Priority Escalation for Channel 31 *)
IF bResetFaultsEdge THEN
    abAlm_Acked[31] := TRUE;
    abAlm_Escalated[31] := FALSE;
    arAlm_EscTimer_s[31] := 0.0;
    IF NOT abAlm_Active[31] THEN
        abAlm_Latched[31] := FALSE;
    END_IF;
END_IF;
IF abAlm_Active[31] AND NOT abAlm_Acked[31] THEN
    arAlm_EscTimer_s[31] := arAlm_EscTimer_s[31] + rDt_s;
    IF arAlm_EscTimer_s[31] >= rAlm_EscTimeout_s THEN
        abAlm_Escalated[31] := TRUE;
    END_IF;
END_IF;

(* --- ISA-18.2 CHANNEL 32 [ALM32_FilterDP_H | P3]: HPU Return Filter Delta-P Clogged >= 3.2 [bar] --- *)
IF NOT abAlm_Shelved[32] THEN
    IF rHPU_FilterDeltaP_bar >= 3.2 THEN
        arAlm_OffTimer_ms[32] := 0.0;
        arAlm_OnTimer_ms[32] := arAlm_OnTimer_ms[32] + rScanTime_ms;
        IF arAlm_OnTimer_ms[32] >= 1000.0 THEN
            arAlm_OnTimer_ms[32] := 1000.0;
            IF NOT abAlm_Active[32] THEN
                abAlm_Active[32] := TRUE;
                abAlm_Latched[32] := TRUE;
                abAlm_Acked[32] := FALSE;
                arAlm_EscTimer_s[32] := 0.0;
                abAlm_Escalated[32] := FALSE;
            END_IF;
        END_IF;
    ELSIF rHPU_FilterDeltaP_bar <= 2.4 THEN
        arAlm_OnTimer_ms[32] := 0.0;
        arAlm_OffTimer_ms[32] := arAlm_OffTimer_ms[32] + rScanTime_ms;
        IF arAlm_OffTimer_ms[32] >= 2000.0 THEN
            arAlm_OffTimer_ms[32] := 2000.0;
            abAlm_Active[32] := FALSE;
        END_IF;
    ELSE
        arAlm_OnTimer_ms[32] := MAX(0.0, arAlm_OnTimer_ms[32] - rScanTime_ms);
        arAlm_OffTimer_ms[32] := MAX(0.0, arAlm_OffTimer_ms[32] - rScanTime_ms);
    END_IF;
ELSE
    abAlm_Active[32] := FALSE;
    arAlm_OnTimer_ms[32] := 0.0;
END_IF;
(* Operator Acknowledgment, Latch Reset & Priority Escalation for Channel 32 *)
IF bResetFaultsEdge THEN
    abAlm_Acked[32] := TRUE;
    abAlm_Escalated[32] := FALSE;
    arAlm_EscTimer_s[32] := 0.0;
    IF NOT abAlm_Active[32] THEN
        abAlm_Latched[32] := FALSE;
    END_IF;
END_IF;
IF abAlm_Active[32] AND NOT abAlm_Acked[32] THEN
    arAlm_EscTimer_s[32] := arAlm_EscTimer_s[32] + rDt_s;
    IF arAlm_EscTimer_s[32] >= rAlm_EscTimeout_s THEN
        abAlm_Escalated[32] := TRUE;
    END_IF;
END_IF;

(* --- ISA-18.2 CHANNEL 33 [ALM33_TMR_Volt_Deg | P4]: Arc Voltage TMR Triad Degraded (<3oo3) [-] --- *)
IF NOT abAlm_Shelved[33] THEN
    IF (aiTMR_HealthMode[1] < 3) OR (aiTMR_HealthMode[2] < 3) OR (aiTMR_HealthMode[3] < 3) THEN
        arAlm_OffTimer_ms[33] := 0.0;
        arAlm_OnTimer_ms[33] := arAlm_OnTimer_ms[33] + rScanTime_ms;
        IF arAlm_OnTimer_ms[33] >= 150.0 THEN
            arAlm_OnTimer_ms[33] := 150.0;
            IF NOT abAlm_Active[33] THEN
                abAlm_Active[33] := TRUE;
                abAlm_Latched[33] := TRUE;
                abAlm_Acked[33] := FALSE;
                arAlm_EscTimer_s[33] := 0.0;
                abAlm_Escalated[33] := FALSE;
            END_IF;
        END_IF;
    ELSIF (aiTMR_HealthMode[1] = 3) AND (aiTMR_HealthMode[2] = 3) AND (aiTMR_HealthMode[3] = 3) THEN
        arAlm_OnTimer_ms[33] := 0.0;
        arAlm_OffTimer_ms[33] := arAlm_OffTimer_ms[33] + rScanTime_ms;
        IF arAlm_OffTimer_ms[33] >= 500.0 THEN
            arAlm_OffTimer_ms[33] := 500.0;
            abAlm_Active[33] := FALSE;
        END_IF;
    ELSE
        arAlm_OnTimer_ms[33] := MAX(0.0, arAlm_OnTimer_ms[33] - rScanTime_ms);
        arAlm_OffTimer_ms[33] := MAX(0.0, arAlm_OffTimer_ms[33] - rScanTime_ms);
    END_IF;
ELSE
    abAlm_Active[33] := FALSE;
    arAlm_OnTimer_ms[33] := 0.0;
END_IF;
(* Operator Acknowledgment, Latch Reset & Priority Escalation for Channel 33 *)
IF bResetFaultsEdge THEN
    abAlm_Acked[33] := TRUE;
    abAlm_Escalated[33] := FALSE;
    arAlm_EscTimer_s[33] := 0.0;
    IF NOT abAlm_Active[33] THEN
        abAlm_Latched[33] := FALSE;
    END_IF;
END_IF;
IF abAlm_Active[33] AND NOT abAlm_Acked[33] THEN
    arAlm_EscTimer_s[33] := arAlm_EscTimer_s[33] + rDt_s;
    IF arAlm_EscTimer_s[33] >= rAlm_EscTimeout_s THEN
        abAlm_Escalated[33] := TRUE;
    END_IF;
END_IF;

(* --- ISA-18.2 CHANNEL 34 [ALM34_TMR_Curr_Deg | P4]: Electrode Current TMR Triad Degraded (<3oo3) [-] --- *)
IF NOT abAlm_Shelved[34] THEN
    IF (aiTMR_HealthMode[4] < 3) OR (aiTMR_HealthMode[5] < 3) OR (aiTMR_HealthMode[6] < 3) THEN
        arAlm_OffTimer_ms[34] := 0.0;
        arAlm_OnTimer_ms[34] := arAlm_OnTimer_ms[34] + rScanTime_ms;
        IF arAlm_OnTimer_ms[34] >= 150.0 THEN
            arAlm_OnTimer_ms[34] := 150.0;
            IF NOT abAlm_Active[34] THEN
                abAlm_Active[34] := TRUE;
                abAlm_Latched[34] := TRUE;
                abAlm_Acked[34] := FALSE;
                arAlm_EscTimer_s[34] := 0.0;
                abAlm_Escalated[34] := FALSE;
            END_IF;
        END_IF;
    ELSIF (aiTMR_HealthMode[4] = 3) AND (aiTMR_HealthMode[5] = 3) AND (aiTMR_HealthMode[6] = 3) THEN
        arAlm_OnTimer_ms[34] := 0.0;
        arAlm_OffTimer_ms[34] := arAlm_OffTimer_ms[34] + rScanTime_ms;
        IF arAlm_OffTimer_ms[34] >= 500.0 THEN
            arAlm_OffTimer_ms[34] := 500.0;
            abAlm_Active[34] := FALSE;
        END_IF;
    ELSE
        arAlm_OnTimer_ms[34] := MAX(0.0, arAlm_OnTimer_ms[34] - rScanTime_ms);
        arAlm_OffTimer_ms[34] := MAX(0.0, arAlm_OffTimer_ms[34] - rScanTime_ms);
    END_IF;
ELSE
    abAlm_Active[34] := FALSE;
    arAlm_OnTimer_ms[34] := 0.0;
END_IF;
(* Operator Acknowledgment, Latch Reset & Priority Escalation for Channel 34 *)
IF bResetFaultsEdge THEN
    abAlm_Acked[34] := TRUE;
    abAlm_Escalated[34] := FALSE;
    arAlm_EscTimer_s[34] := 0.0;
    IF NOT abAlm_Active[34] THEN
        abAlm_Latched[34] := FALSE;
    END_IF;
END_IF;
IF abAlm_Active[34] AND NOT abAlm_Acked[34] THEN
    arAlm_EscTimer_s[34] := arAlm_EscTimer_s[34] + rDt_s;
    IF arAlm_EscTimer_s[34] >= rAlm_EscTimeout_s THEN
        abAlm_Escalated[34] := TRUE;
    END_IF;
END_IF;

(* --- ISA-18.2 CHANNEL 35 [ALM35_TMR_Pos_Deg | P4]: Mast LVDT TMR Triad Degraded (<3oo3) [-] --- *)
IF NOT abAlm_Shelved[35] THEN
    IF (aiTMR_HealthMode[7] < 3) OR (aiTMR_HealthMode[8] < 3) OR (aiTMR_HealthMode[9] < 3) THEN
        arAlm_OffTimer_ms[35] := 0.0;
        arAlm_OnTimer_ms[35] := arAlm_OnTimer_ms[35] + rScanTime_ms;
        IF arAlm_OnTimer_ms[35] >= 150.0 THEN
            arAlm_OnTimer_ms[35] := 150.0;
            IF NOT abAlm_Active[35] THEN
                abAlm_Active[35] := TRUE;
                abAlm_Latched[35] := TRUE;
                abAlm_Acked[35] := FALSE;
                arAlm_EscTimer_s[35] := 0.0;
                abAlm_Escalated[35] := FALSE;
            END_IF;
        END_IF;
    ELSIF (aiTMR_HealthMode[7] = 3) AND (aiTMR_HealthMode[8] = 3) AND (aiTMR_HealthMode[9] = 3) THEN
        arAlm_OnTimer_ms[35] := 0.0;
        arAlm_OffTimer_ms[35] := arAlm_OffTimer_ms[35] + rScanTime_ms;
        IF arAlm_OffTimer_ms[35] >= 500.0 THEN
            arAlm_OffTimer_ms[35] := 500.0;
            abAlm_Active[35] := FALSE;
        END_IF;
    ELSE
        arAlm_OnTimer_ms[35] := MAX(0.0, arAlm_OnTimer_ms[35] - rScanTime_ms);
        arAlm_OffTimer_ms[35] := MAX(0.0, arAlm_OffTimer_ms[35] - rScanTime_ms);
    END_IF;
ELSE
    abAlm_Active[35] := FALSE;
    arAlm_OnTimer_ms[35] := 0.0;
END_IF;
(* Operator Acknowledgment, Latch Reset & Priority Escalation for Channel 35 *)
IF bResetFaultsEdge THEN
    abAlm_Acked[35] := TRUE;
    abAlm_Escalated[35] := FALSE;
    arAlm_EscTimer_s[35] := 0.0;
    IF NOT abAlm_Active[35] THEN
        abAlm_Latched[35] := FALSE;
    END_IF;
END_IF;
IF abAlm_Active[35] AND NOT abAlm_Acked[35] THEN
    arAlm_EscTimer_s[35] := arAlm_EscTimer_s[35] + rDt_s;
    IF arAlm_EscTimer_s[35] >= rAlm_EscTimeout_s THEN
        abAlm_Escalated[35] := TRUE;
    END_IF;
END_IF;

(* --- ISA-18.2 CHANNEL 36 [ALM36_TMR_Press_Deg | P4]: Hydraulic Pressure TMR Triad Degraded (<3oo3) [-] --- *)
IF NOT abAlm_Shelved[36] THEN
    IF (aiTMR_HealthMode[10] < 3) OR (aiTMR_HealthMode[11] < 3) OR (aiTMR_HealthMode[12] < 3) THEN
        arAlm_OffTimer_ms[36] := 0.0;
        arAlm_OnTimer_ms[36] := arAlm_OnTimer_ms[36] + rScanTime_ms;
        IF arAlm_OnTimer_ms[36] >= 150.0 THEN
            arAlm_OnTimer_ms[36] := 150.0;
            IF NOT abAlm_Active[36] THEN
                abAlm_Active[36] := TRUE;
                abAlm_Latched[36] := TRUE;
                abAlm_Acked[36] := FALSE;
                arAlm_EscTimer_s[36] := 0.0;
                abAlm_Escalated[36] := FALSE;
            END_IF;
        END_IF;
    ELSIF (aiTMR_HealthMode[10] = 3) AND (aiTMR_HealthMode[11] = 3) AND (aiTMR_HealthMode[12] = 3) THEN
        arAlm_OnTimer_ms[36] := 0.0;
        arAlm_OffTimer_ms[36] := arAlm_OffTimer_ms[36] + rScanTime_ms;
        IF arAlm_OffTimer_ms[36] >= 500.0 THEN
            arAlm_OffTimer_ms[36] := 500.0;
            abAlm_Active[36] := FALSE;
        END_IF;
    ELSE
        arAlm_OnTimer_ms[36] := MAX(0.0, arAlm_OnTimer_ms[36] - rScanTime_ms);
        arAlm_OffTimer_ms[36] := MAX(0.0, arAlm_OffTimer_ms[36] - rScanTime_ms);
    END_IF;
ELSE
    abAlm_Active[36] := FALSE;
    arAlm_OnTimer_ms[36] := 0.0;
END_IF;
(* Operator Acknowledgment, Latch Reset & Priority Escalation for Channel 36 *)
IF bResetFaultsEdge THEN
    abAlm_Acked[36] := TRUE;
    abAlm_Escalated[36] := FALSE;
    arAlm_EscTimer_s[36] := 0.0;
    IF NOT abAlm_Active[36] THEN
        abAlm_Latched[36] := FALSE;
    END_IF;
END_IF;
IF abAlm_Active[36] AND NOT abAlm_Acked[36] THEN
    arAlm_EscTimer_s[36] := arAlm_EscTimer_s[36] + rDt_s;
    IF arAlm_EscTimer_s[36] >= rAlm_EscTimeout_s THEN
        abAlm_Escalated[36] := TRUE;
    END_IF;
END_IF;

(* --- ISA-18.2 CHANNEL 37 [ALM37_MastHighLim | P4]: Mast Upper Stroke Limit Approached >= 5180 [mm] --- *)
IF NOT abAlm_Shelved[37] THEN
    IF (rVotedMastPosA_mm >= 5180.0) OR (rVotedMastPosB_mm >= 5180.0) OR (rVotedMastPosC_mm >= 5180.0) THEN
        arAlm_OffTimer_ms[37] := 0.0;
        arAlm_OnTimer_ms[37] := arAlm_OnTimer_ms[37] + rScanTime_ms;
        IF arAlm_OnTimer_ms[37] >= 100.0 THEN
            arAlm_OnTimer_ms[37] := 100.0;
            IF NOT abAlm_Active[37] THEN
                abAlm_Active[37] := TRUE;
                abAlm_Latched[37] := TRUE;
                abAlm_Acked[37] := FALSE;
                arAlm_EscTimer_s[37] := 0.0;
                abAlm_Escalated[37] := FALSE;
            END_IF;
        END_IF;
    ELSIF (rVotedMastPosA_mm <= 5100.0) AND (rVotedMastPosB_mm <= 5100.0) AND (rVotedMastPosC_mm <= 5100.0) THEN
        arAlm_OnTimer_ms[37] := 0.0;
        arAlm_OffTimer_ms[37] := arAlm_OffTimer_ms[37] + rScanTime_ms;
        IF arAlm_OffTimer_ms[37] >= 400.0 THEN
            arAlm_OffTimer_ms[37] := 400.0;
            abAlm_Active[37] := FALSE;
        END_IF;
    ELSE
        arAlm_OnTimer_ms[37] := MAX(0.0, arAlm_OnTimer_ms[37] - rScanTime_ms);
        arAlm_OffTimer_ms[37] := MAX(0.0, arAlm_OffTimer_ms[37] - rScanTime_ms);
    END_IF;
ELSE
    abAlm_Active[37] := FALSE;
    arAlm_OnTimer_ms[37] := 0.0;
END_IF;
(* Operator Acknowledgment, Latch Reset & Priority Escalation for Channel 37 *)
IF bResetFaultsEdge THEN
    abAlm_Acked[37] := TRUE;
    abAlm_Escalated[37] := FALSE;
    arAlm_EscTimer_s[37] := 0.0;
    IF NOT abAlm_Active[37] THEN
        abAlm_Latched[37] := FALSE;
    END_IF;
END_IF;
IF abAlm_Active[37] AND NOT abAlm_Acked[37] THEN
    arAlm_EscTimer_s[37] := arAlm_EscTimer_s[37] + rDt_s;
    IF arAlm_EscTimer_s[37] >= rAlm_EscTimeout_s THEN
        abAlm_Escalated[37] := TRUE;
    END_IF;
END_IF;

(* --- ISA-18.2 CHANNEL 38 [ALM38_MastLowLim | P4]: Mast Lower Stroke Limit Approached <= 85 [mm] --- *)
IF NOT abAlm_Shelved[38] THEN
    IF (rVotedMastPosA_mm <= 85.0) OR (rVotedMastPosB_mm <= 85.0) OR (rVotedMastPosC_mm <= 85.0) THEN
        arAlm_OffTimer_ms[38] := 0.0;
        arAlm_OnTimer_ms[38] := arAlm_OnTimer_ms[38] + rScanTime_ms;
        IF arAlm_OnTimer_ms[38] >= 100.0 THEN
            arAlm_OnTimer_ms[38] := 100.0;
            IF NOT abAlm_Active[38] THEN
                abAlm_Active[38] := TRUE;
                abAlm_Latched[38] := TRUE;
                abAlm_Acked[38] := FALSE;
                arAlm_EscTimer_s[38] := 0.0;
                abAlm_Escalated[38] := FALSE;
            END_IF;
        END_IF;
    ELSIF (rVotedMastPosA_mm >= 140.0) AND (rVotedMastPosB_mm >= 140.0) AND (rVotedMastPosC_mm >= 140.0) THEN
        arAlm_OnTimer_ms[38] := 0.0;
        arAlm_OffTimer_ms[38] := arAlm_OffTimer_ms[38] + rScanTime_ms;
        IF arAlm_OffTimer_ms[38] >= 400.0 THEN
            arAlm_OffTimer_ms[38] := 400.0;
            abAlm_Active[38] := FALSE;
        END_IF;
    ELSE
        arAlm_OnTimer_ms[38] := MAX(0.0, arAlm_OnTimer_ms[38] - rScanTime_ms);
        arAlm_OffTimer_ms[38] := MAX(0.0, arAlm_OffTimer_ms[38] - rScanTime_ms);
    END_IF;
ELSE
    abAlm_Active[38] := FALSE;
    arAlm_OnTimer_ms[38] := 0.0;
END_IF;
(* Operator Acknowledgment, Latch Reset & Priority Escalation for Channel 38 *)
IF bResetFaultsEdge THEN
    abAlm_Acked[38] := TRUE;
    abAlm_Escalated[38] := FALSE;
    arAlm_EscTimer_s[38] := 0.0;
    IF NOT abAlm_Active[38] THEN
        abAlm_Latched[38] := FALSE;
    END_IF;
END_IF;
IF abAlm_Active[38] AND NOT abAlm_Acked[38] THEN
    arAlm_EscTimer_s[38] := arAlm_EscTimer_s[38] + rDt_s;
    IF arAlm_EscTimer_s[38] >= rAlm_EscTimeout_s THEN
        abAlm_Escalated[38] := TRUE;
    END_IF;
END_IF;

(* --- ISA-18.2 CHANNEL 39 [ALM39_GridBusVolt_OOR | P4]: 33 kV Primary Bus Voltage Out-of-Range [kV] --- *)
IF NOT abAlm_Shelved[39] THEN
    IF (rPrimaryBusVolt_kV < 30.5) OR (rPrimaryBusVolt_kV > 35.5) THEN
        arAlm_OffTimer_ms[39] := 0.0;
        arAlm_OnTimer_ms[39] := arAlm_OnTimer_ms[39] + rScanTime_ms;
        IF arAlm_OnTimer_ms[39] >= 500.0 THEN
            arAlm_OnTimer_ms[39] := 500.0;
            IF NOT abAlm_Active[39] THEN
                abAlm_Active[39] := TRUE;
                abAlm_Latched[39] := TRUE;
                abAlm_Acked[39] := FALSE;
                arAlm_EscTimer_s[39] := 0.0;
                abAlm_Escalated[39] := FALSE;
            END_IF;
        END_IF;
    ELSIF (rPrimaryBusVolt_kV >= 31.2) AND (rPrimaryBusVolt_kV <= 34.8) THEN
        arAlm_OnTimer_ms[39] := 0.0;
        arAlm_OffTimer_ms[39] := arAlm_OffTimer_ms[39] + rScanTime_ms;
        IF arAlm_OffTimer_ms[39] >= 1000.0 THEN
            arAlm_OffTimer_ms[39] := 1000.0;
            abAlm_Active[39] := FALSE;
        END_IF;
    ELSE
        arAlm_OnTimer_ms[39] := MAX(0.0, arAlm_OnTimer_ms[39] - rScanTime_ms);
        arAlm_OffTimer_ms[39] := MAX(0.0, arAlm_OffTimer_ms[39] - rScanTime_ms);
    END_IF;
ELSE
    abAlm_Active[39] := FALSE;
    arAlm_OnTimer_ms[39] := 0.0;
END_IF;
(* Operator Acknowledgment, Latch Reset & Priority Escalation for Channel 39 *)
IF bResetFaultsEdge THEN
    abAlm_Acked[39] := TRUE;
    abAlm_Escalated[39] := FALSE;
    arAlm_EscTimer_s[39] := 0.0;
    IF NOT abAlm_Active[39] THEN
        abAlm_Latched[39] := FALSE;
    END_IF;
END_IF;
IF abAlm_Active[39] AND NOT abAlm_Acked[39] THEN
    arAlm_EscTimer_s[39] := arAlm_EscTimer_s[39] + rDt_s;
    IF arAlm_EscTimer_s[39] >= rAlm_EscTimeout_s THEN
        abAlm_Escalated[39] := TRUE;
    END_IF;
END_IF;

(* --- ISA-18.2 CHANNEL 40 [ALM40_ShellVib_H | P4]: Furnace Upper Shell Vibration High >= 14.5 [mm/s] --- *)
IF NOT abAlm_Shelved[40] THEN
    IF rShellVibRMS_mm_s >= 14.5 THEN
        arAlm_OffTimer_ms[40] := 0.0;
        arAlm_OnTimer_ms[40] := arAlm_OnTimer_ms[40] + rScanTime_ms;
        IF arAlm_OnTimer_ms[40] >= 400.0 THEN
            arAlm_OnTimer_ms[40] := 400.0;
            IF NOT abAlm_Active[40] THEN
                abAlm_Active[40] := TRUE;
                abAlm_Latched[40] := TRUE;
                abAlm_Acked[40] := FALSE;
                arAlm_EscTimer_s[40] := 0.0;
                abAlm_Escalated[40] := FALSE;
            END_IF;
        END_IF;
    ELSIF rShellVibRMS_mm_s <= 11.0 THEN
        arAlm_OnTimer_ms[40] := 0.0;
        arAlm_OffTimer_ms[40] := arAlm_OffTimer_ms[40] + rScanTime_ms;
        IF arAlm_OffTimer_ms[40] >= 1000.0 THEN
            arAlm_OffTimer_ms[40] := 1000.0;
            abAlm_Active[40] := FALSE;
        END_IF;
    ELSE
        arAlm_OnTimer_ms[40] := MAX(0.0, arAlm_OnTimer_ms[40] - rScanTime_ms);
        arAlm_OffTimer_ms[40] := MAX(0.0, arAlm_OffTimer_ms[40] - rScanTime_ms);
    END_IF;
ELSE
    abAlm_Active[40] := FALSE;
    arAlm_OnTimer_ms[40] := 0.0;
END_IF;
(* Operator Acknowledgment, Latch Reset & Priority Escalation for Channel 40 *)
IF bResetFaultsEdge THEN
    abAlm_Acked[40] := TRUE;
    abAlm_Escalated[40] := FALSE;
    arAlm_EscTimer_s[40] := 0.0;
    IF NOT abAlm_Active[40] THEN
        abAlm_Latched[40] := FALSE;
    END_IF;
END_IF;
IF abAlm_Active[40] AND NOT abAlm_Acked[40] THEN
    arAlm_EscTimer_s[40] := arAlm_EscTimer_s[40] + rDt_s;
    IF arAlm_EscTimer_s[40] >= rAlm_EscTimeout_s THEN
        abAlm_Escalated[40] := TRUE;
    END_IF;
END_IF;

(* Aggregate ISA-18.2 Active Alarm Count & Highest Active Severity *)
iActiveAlarmCount := 0;
iHighestAlarmPriority := 0;
bCriticalAlarmActive := FALSE;
FOR iIdx := 1 TO 40 DO
    IF abAlm_Active[iIdx] OR abAlm_Latched[iIdx] THEN
        iActiveAlarmCount := iActiveAlarmCount + 1;
        IF (iHighestAlarmPriority = 0) OR (aiAlm_Priority[iIdx] < iHighestAlarmPriority) THEN
            iHighestAlarmPriority := aiAlm_Priority[iIdx];
        END_IF;
        IF aiAlm_Priority[iIdx] = 1 THEN
            bCriticalAlarmActive := TRUE;
        END_IF;
    END_IF;
END_FOR;

(* ==================================================================================================================== *)
(* PHASE 6: SAFETY INSTRUMENTED SYSTEM (SIS / SIF) ISO 13849-1 CATEGORY 4 PL e INTERLOCKS                               *)
(* ==================================================================================================================== *)

(* --- 6.1: Dual-Channel Cross-Monitored E-Stop (ChA & ChB, 50 [ms] Discrepancy Window) --- *)
IF NOT bEStop_ChA_NC OR NOT bEStop_ChB_NC THEN
    bEStop_FaultLatch := TRUE;
END_IF;
IF bEStop_ChA_NC <> bEStop_ChB_NC THEN
    rEStop_DiscrepTimer_ms := rEStop_DiscrepTimer_ms + rScanTime_ms;
    IF rEStop_DiscrepTimer_ms >= 50.0 THEN
        rEStop_DiscrepTimer_ms := 50.0;
        bEStop_FaultLatch := TRUE;
    END_IF;
ELSE
    rEStop_DiscrepTimer_ms := 0.0;
END_IF;

(* --- 6.2: 140 MVA Transformer Buchholz Gas & 87T Differential Dual-Channel Cat 4 Protection --- *)
IF NOT bBuchholzGasTrip_ChA_NC OR NOT bBuchholzGasTrip_ChB_NC OR NOT bPressReliefTrip_NC THEN
    bBuchholz_TripLatch := TRUE;
END_IF;
IF bBuchholzGasTrip_ChA_NC <> bBuchholzGasTrip_ChB_NC THEN
    rBuchholz_DiscrepTimer_ms := rBuchholz_DiscrepTimer_ms + rScanTime_ms;
    IF rBuchholz_DiscrepTimer_ms >= 50.0 THEN
        bBuchholz_TripLatch := TRUE;
    END_IF;
ELSE
    rBuchholz_DiscrepTimer_ms := 0.0;
END_IF;

IF NOT bDiffProt87T_Trip_ChA_NC OR NOT bDiffProt87T_Trip_ChB_NC THEN
    bDiff87T_TripLatch := TRUE;
END_IF;
IF bDiffProt87T_Trip_ChA_NC <> bDiffProt87T_Trip_ChB_NC THEN
    rDiff87T_DiscrepTimer_ms := rDiff87T_DiscrepTimer_ms + rScanTime_ms;
    IF rDiff87T_DiscrepTimer_ms >= 50.0 THEN
        bDiff87T_TripLatch := TRUE;
    END_IF;
ELSE
    rDiff87T_DiscrepTimer_ms := 0.0;
END_IF;

(* --- 6.3: Catastrophic Water-Cooled Panel Leak Trip (Steam Explosion Prevention) --- *)
IF (rPanelLeakDiff_L_min >= 45.0) OR (rPanelCoolingFlow_L_min <= 9500.0) THEN
    bLeakCatastrophicLatch := TRUE;
END_IF;

(* --- 6.4: External Device Monitoring (EDM) for 33 kV Breaker & Hydraulic Dump Valves --- *)
IF bPrimaryBreakerClosed_FB = bPrimaryBreakerEDM_NC THEN
    (* Mirror contact mismatch detected between main auxiliary and NC mirror *)
    rEDM_BreakerTimer_ms := rEDM_BreakerTimer_ms + rScanTime_ms;
    IF rEDM_BreakerTimer_ms >= 100.0 THEN
        bEDM_BreakerFaultLatch := TRUE;
    END_IF;
ELSE
    rEDM_BreakerTimer_ms := 0.0;
END_IF;

IF (bHydDumpValve_Cmd = bHydDumpValve_EDM_ChA) OR (bHydDumpValve_Cmd = bHydDumpValve_EDM_ChB) THEN
    (* NC feedback must oppose energized dump coil; persistent mismatch indicates welded/stuck spool *)
    rEDM_HydDumpTimer_ms := rEDM_HydDumpTimer_ms + rScanTime_ms;
    IF rEDM_HydDumpTimer_ms >= 150.0 THEN
        bEDM_HydDumpFaultLatch := TRUE;
    END_IF;
ELSE
    rEDM_HydDumpTimer_ms := 0.0;
END_IF;

(* --- 6.5: Safety Reset Handshake (Requires All Dual-Channel Inputs Restored Healthy) --- *)
IF bResetFaultsEdge THEN
    IF bEStop_ChA_NC AND bEStop_ChB_NC AND (rEStop_DiscrepTimer_ms = 0.0) THEN
        bEStop_FaultLatch := FALSE;
    END_IF;
    IF bBuchholzGasTrip_ChA_NC AND bBuchholzGasTrip_ChB_NC AND bPressReliefTrip_NC THEN
        bBuchholz_TripLatch := FALSE;
    END_IF;
    IF bDiffProt87T_Trip_ChA_NC AND bDiffProt87T_Trip_ChB_NC THEN
        bDiff87T_TripLatch := FALSE;
    END_IF;
    IF (rPanelLeakDiff_L_min < 15.0) AND (rPanelCoolingFlow_L_min > 12500.0) THEN
        bLeakCatastrophicLatch := FALSE;
    END_IF;
    IF bPrimaryBreakerClosed_FB <> bPrimaryBreakerEDM_NC THEN
        bEDM_BreakerFaultLatch := FALSE;
    END_IF;
    IF (bHydDumpValve_Cmd <> bHydDumpValve_EDM_ChA) AND (bHydDumpValve_Cmd <> bHydDumpValve_EDM_ChB) THEN
        bEDM_HydDumpFaultLatch := FALSE;
    END_IF;
END_IF;

(* --- 6.6: Composite Category 4 PL e Safety Output Matrix --- *)
bSafetyInterlockHealthy := NOT bEStop_FaultLatch AND NOT bBuchholz_TripLatch AND NOT bDiff87T_TripLatch
                           AND NOT bLeakCatastrophicLatch AND NOT bEDM_BreakerFaultLatch AND NOT bEDM_HydDumpFaultLatch
                           AND bFurnaceRoofClosed_Safe AND bMastGantryClear_Safe
                           AND (abAlm_Active[4] = FALSE) AND (abAlm_Active[6] = FALSE) AND (abAlm_Active[7] = FALSE);

bXfrmEmergencyTrip_Out := bEStop_FaultLatch OR bBuchholz_TripLatch OR bDiff87T_TripLatch OR bLeakCatastrophicLatch OR bEDM_BreakerFaultLatch;
bSafeTorqueOff_STO     := NOT bSafetyInterlockHealthy;
bHydDumpValve_Cmd      := bSafetyInterlockHealthy AND bHydProportionalEnable;

(* ==================================================================================================================== *)
(* PHASE 7: 32-BIT BIT-PACKED INDUSTRIAL TELEMETRY & ROLLING 50-HEAT SPC Cpk CAPABILITY ENGINE                          *)
(* ==================================================================================================================== *)

(* --- 7.1: Accumulate Within-Heat Performance Metrics & Commit 50-Heat Ring Buffer on Tap-End Pulse --- *)
rHeatTotalTime_s := rHeatTotalTime_s + rDt_s;
IF (iPackML_State = 6) AND bPrimaryBreakerClosed_FB THEN
    rHeatPowerOnTime_s := rHeatPowerOnTime_s + rDt_s;
    rHeatImpSqSum_mOhm2 := rHeatImpSqSum_mOhm2 + ((rImpErrA_mOhm * rImpErrA_mOhm) + (rImpErrB_mOhm * rImpErrB_mOhm) + (rImpErrC_mOhm * rImpErrC_mOhm)) / 3.0;
    liHeatSampleCount := liHeatSampleCount + 1;
END_IF;

IF bHeatCompletedEdge THEN
    arSPC_Energy_kWh_t[iSPC_WriteIdx] := rActualHeatEnergy_kWh / MAX(80.0, rScrapChargeWeight_t); (* [kWh/t] *)
    IF liHeatSampleCount > 0 THEN
        arSPC_ImpRMSE_mOhm[iSPC_WriteIdx] := SQRT(rHeatImpSqSum_mOhm2 / DINT_TO_REAL(liHeatSampleCount)); (* [mOhm] *)
    ELSE
        arSPC_ImpRMSE_mOhm[iSPC_WriteIdx] := 0.25;
    END_IF;
    IF rHeatTotalTime_s > 10.0 THEN
        arSPC_PowerOnPct[iSPC_WriteIdx] := 100.0 * (rHeatPowerOnTime_s / rHeatTotalTime_s); (* [%] *)
    ELSE
        arSPC_PowerOnPct[iSPC_WriteIdx] := 0.0;
    END_IF;
    arSPC_THD_Pct[iSPC_WriteIdx] := (rVoltTHD_A_pct + rVoltTHD_B_pct + rVoltTHD_C_pct) / 3.0; (* [%] *)

    iSPC_WriteIdx := iSPC_WriteIdx + 1;
    IF iSPC_WriteIdx > 50 THEN
        iSPC_WriteIdx := 1;
    END_IF;
    IF iSPC_ValidCount < 50 THEN
        iSPC_ValidCount := iSPC_ValidCount + 1;
    END_IF;
    (* Reset Heat Accumulators for Next 180-Ton Heat *)
    rHeatImpSqSum_mOhm2 := 0.0;
    liHeatSampleCount := 0;
    rHeatPowerOnTime_s := 0.0;
    rHeatTotalTime_s := 0.0;
END_IF;

(* Compute Rolling 50-Heat Mean, Standard Deviation & Cpk (USL_Energy = 410 [kWh/t], LSL_Energy = 320 [kWh/t], USL_Imp = 0.65 [mOhm]) *)
rSPC_MeanEnergy := 0.0;
rSPC_MeanImp    := 0.0;
FOR iIdx := 1 TO 50 DO
    rSPC_MeanEnergy := rSPC_MeanEnergy + arSPC_Energy_kWh_t[iIdx];
    rSPC_MeanImp    := rSPC_MeanImp    + arSPC_ImpRMSE_mOhm[iIdx];
END_FOR;
rSPC_MeanEnergy := rSPC_MeanEnergy / 50.0;
rSPC_MeanImp    := rSPC_MeanImp / 50.0;
rSPC_SpecificEnergy_kWh_t := rSPC_MeanEnergy;

rSPC_StdEnergy := 0.0;
rSPC_StdImp    := 0.0;
FOR iIdx := 1 TO 50 DO
    rSPC_StdEnergy := rSPC_StdEnergy + ((arSPC_Energy_kWh_t[iIdx] - rSPC_MeanEnergy) * (arSPC_Energy_kWh_t[iIdx] - rSPC_MeanEnergy));
    rSPC_StdImp    := rSPC_StdImp    + ((arSPC_ImpRMSE_mOhm[iIdx] - rSPC_MeanImp) * (arSPC_ImpRMSE_mOhm[iIdx] - rSPC_MeanImp));
END_FOR;
rSPC_StdEnergy := SQRT(rSPC_StdEnergy / 49.0);
rSPC_StdImp    := SQRT(rSPC_StdImp / 49.0);
rSPC_Cpk_Energy := MIN((410.0 - rSPC_MeanEnergy) / MAX(0.5, 3.0 * rSPC_StdEnergy), (rSPC_MeanEnergy - 320.0) / MAX(0.5, 3.0 * rSPC_StdEnergy));
rSPC_Cpk_Impedance := (0.65 - rSPC_MeanImp) / MAX(0.02, 3.0 * rSPC_StdImp);

(* --- 7.2: 6 x 32-Bit DWORD Bit-Packed Industrial Telemetry Registers --- *)
dwStatusWord_Main        := 16#00000000;
dwStatusWord_Safety      := 16#00000000;
dwStatusWord_TMR_Faults  := 16#00000000;
dwStatusWord_Alarms_Low  := 16#00000000;
dwStatusWord_Alarms_High := 16#00000000;
dwStatusWord_Diagnostics := 16#00000000;

(* Register 1: dwStatusWord_Main (PackML, Modes, Actuators, OLTC) *)
IF bSysEnable THEN dwStatusWord_Main := dwStatusWord_Main OR 16#00000001; END_IF;
IF bAutoModeReq THEN dwStatusWord_Main := dwStatusWord_Main OR 16#00000002; END_IF;
IF bManualModeReq THEN dwStatusWord_Main := dwStatusWord_Main OR 16#00000004; END_IF;
IF bPowerOnPermit THEN dwStatusWord_Main := dwStatusWord_Main OR 16#00000008; END_IF;
IF bPrimaryBreakerClosed_FB THEN dwStatusWord_Main := dwStatusWord_Main OR 16#00000010; END_IF;
IF bHydProportionalEnable THEN dwStatusWord_Main := dwStatusWord_Main OR 16#00000020; END_IF;
IF bOLTC_AutoEnable THEN dwStatusWord_Main := dwStatusWord_Main OR 16#00000040; END_IF;
IF bOLTC_InTransition THEN dwStatusWord_Main := dwStatusWord_Main OR 16#00000080; END_IF;
IF bOLTC_StepRaiseCmd THEN dwStatusWord_Main := dwStatusWord_Main OR 16#00000100; END_IF;
IF bOLTC_StepLowerCmd THEN dwStatusWord_Main := dwStatusWord_Main OR 16#00000200; END_IF;
IF bOLTC_StepBlocked THEN dwStatusWord_Main := dwStatusWord_Main OR 16#00000400; END_IF;
IF bScrapCaveInA_Detected THEN dwStatusWord_Main := dwStatusWord_Main OR 16#00000800; END_IF;
IF bScrapCaveInB_Detected THEN dwStatusWord_Main := dwStatusWord_Main OR 16#00001000; END_IF;
IF bScrapCaveInC_Detected THEN dwStatusWord_Main := dwStatusWord_Main OR 16#00002000; END_IF;
IF bArcExtinctionA THEN dwStatusWord_Main := dwStatusWord_Main OR 16#00004000; END_IF;
IF bArcExtinctionB THEN dwStatusWord_Main := dwStatusWord_Main OR 16#00008000; END_IF;
IF bArcExtinctionC THEN dwStatusWord_Main := dwStatusWord_Main OR 16#00010000; END_IF;
IF (iPackML_State = 2) THEN dwStatusWord_Main := dwStatusWord_Main OR 16#00020000; END_IF;
IF (iPackML_State = 4) THEN dwStatusWord_Main := dwStatusWord_Main OR 16#00040000; END_IF;
IF (iPackML_State = 6) THEN dwStatusWord_Main := dwStatusWord_Main OR 16#00080000; END_IF;
IF (iPackML_State = 9) THEN dwStatusWord_Main := dwStatusWord_Main OR 16#00100000; END_IF;
IF (iPackML_State = 11) THEN dwStatusWord_Main := dwStatusWord_Main OR 16#00200000; END_IF;
IF (iPackML_State = 13) THEN dwStatusWord_Main := dwStatusWord_Main OR 16#00400000; END_IF;
IF (iPackML_State = 17) THEN dwStatusWord_Main := dwStatusWord_Main OR 16#00800000; END_IF;
IF (iMeltSubState = 1) THEN dwStatusWord_Main := dwStatusWord_Main OR 16#01000000; END_IF;
IF (iMeltSubState = 2) THEN dwStatusWord_Main := dwStatusWord_Main OR 16#02000000; END_IF;
IF (iMeltSubState = 3) THEN dwStatusWord_Main := dwStatusWord_Main OR 16#04000000; END_IF;
IF (iMeltSubState = 4) THEN dwStatusWord_Main := dwStatusWord_Main OR 16#08000000; END_IF;
IF bCriticalAlarmActive THEN dwStatusWord_Main := dwStatusWord_Main OR 16#10000000; END_IF;
IF (rFoamySlagIndex_pct >= 50.0) THEN dwStatusWord_Main := dwStatusWord_Main OR 16#20000000; END_IF;
IF (rTotalActivePower_MW >= 80.0) THEN dwStatusWord_Main := dwStatusWord_Main OR 16#40000000; END_IF;
IF bSafetyInterlockHealthy THEN dwStatusWord_Main := dwStatusWord_Main OR 16#80000000; END_IF;

(* Register 2: dwStatusWord_Safety (ISO 13849-1 Cat 4 PL e Hardware & Latches) *)
IF bSafetyInterlockHealthy THEN dwStatusWord_Safety := dwStatusWord_Safety OR 16#00000001; END_IF;
IF bSafeTorqueOff_STO THEN dwStatusWord_Safety := dwStatusWord_Safety OR 16#00000002; END_IF;
IF bXfrmEmergencyTrip_Out THEN dwStatusWord_Safety := dwStatusWord_Safety OR 16#00000004; END_IF;
IF bHydDumpValve_Cmd THEN dwStatusWord_Safety := dwStatusWord_Safety OR 16#00000008; END_IF;
IF bEStop_ChA_NC THEN dwStatusWord_Safety := dwStatusWord_Safety OR 16#00000010; END_IF;
IF bEStop_ChB_NC THEN dwStatusWord_Safety := dwStatusWord_Safety OR 16#00000020; END_IF;
IF bEStop_FaultLatch THEN dwStatusWord_Safety := dwStatusWord_Safety OR 16#00000040; END_IF;
IF bBuchholzGasTrip_ChA_NC THEN dwStatusWord_Safety := dwStatusWord_Safety OR 16#00000080; END_IF;
IF bBuchholzGasTrip_ChB_NC THEN dwStatusWord_Safety := dwStatusWord_Safety OR 16#00000100; END_IF;
IF bBuchholz_TripLatch THEN dwStatusWord_Safety := dwStatusWord_Safety OR 16#00000200; END_IF;
IF bDiffProt87T_Trip_ChA_NC THEN dwStatusWord_Safety := dwStatusWord_Safety OR 16#00000400; END_IF;
IF bDiffProt87T_Trip_ChB_NC THEN dwStatusWord_Safety := dwStatusWord_Safety OR 16#00000800; END_IF;
IF bDiff87T_TripLatch THEN dwStatusWord_Safety := dwStatusWord_Safety OR 16#00001000; END_IF;
IF bPressReliefTrip_NC THEN dwStatusWord_Safety := dwStatusWord_Safety OR 16#00002000; END_IF;
IF bFurnaceRoofClosed_Safe THEN dwStatusWord_Safety := dwStatusWord_Safety OR 16#00004000; END_IF;
IF bMastGantryClear_Safe THEN dwStatusWord_Safety := dwStatusWord_Safety OR 16#00008000; END_IF;
IF bLeakCatastrophicLatch THEN dwStatusWord_Safety := dwStatusWord_Safety OR 16#00010000; END_IF;
IF bEDM_BreakerFaultLatch THEN dwStatusWord_Safety := dwStatusWord_Safety OR 16#00020000; END_IF;
IF bEDM_HydDumpFaultLatch THEN dwStatusWord_Safety := dwStatusWord_Safety OR 16#00040000; END_IF;
IF bHydDumpValve_EDM_ChA THEN dwStatusWord_Safety := dwStatusWord_Safety OR 16#00080000; END_IF;
IF bHydDumpValve_EDM_ChB THEN dwStatusWord_Safety := dwStatusWord_Safety OR 16#00100000; END_IF;
IF bPrimaryBreakerEDM_NC THEN dwStatusWord_Safety := dwStatusWord_Safety OR 16#00200000; END_IF;

(* Register 3: dwStatusWord_TMR_Faults (Triads 1..12 Degradation & Pairwise Discrepancy) *)
IF aiTMR_HealthMode[1] < 3 THEN dwStatusWord_TMR_Faults := dwStatusWord_TMR_Faults OR 16#00000001; END_IF;
IF aiTMR_HealthMode[1] = 0 THEN dwStatusWord_TMR_Faults := dwStatusWord_TMR_Faults OR 16#00001000; END_IF;
IF aiTMR_HealthMode[2] < 3 THEN dwStatusWord_TMR_Faults := dwStatusWord_TMR_Faults OR 16#00000002; END_IF;
IF aiTMR_HealthMode[2] = 0 THEN dwStatusWord_TMR_Faults := dwStatusWord_TMR_Faults OR 16#00002000; END_IF;
IF aiTMR_HealthMode[3] < 3 THEN dwStatusWord_TMR_Faults := dwStatusWord_TMR_Faults OR 16#00000004; END_IF;
IF aiTMR_HealthMode[3] = 0 THEN dwStatusWord_TMR_Faults := dwStatusWord_TMR_Faults OR 16#00004000; END_IF;
IF aiTMR_HealthMode[4] < 3 THEN dwStatusWord_TMR_Faults := dwStatusWord_TMR_Faults OR 16#00000008; END_IF;
IF aiTMR_HealthMode[4] = 0 THEN dwStatusWord_TMR_Faults := dwStatusWord_TMR_Faults OR 16#00008000; END_IF;
IF aiTMR_HealthMode[5] < 3 THEN dwStatusWord_TMR_Faults := dwStatusWord_TMR_Faults OR 16#00000010; END_IF;
IF aiTMR_HealthMode[5] = 0 THEN dwStatusWord_TMR_Faults := dwStatusWord_TMR_Faults OR 16#00010000; END_IF;
IF aiTMR_HealthMode[6] < 3 THEN dwStatusWord_TMR_Faults := dwStatusWord_TMR_Faults OR 16#00000020; END_IF;
IF aiTMR_HealthMode[6] = 0 THEN dwStatusWord_TMR_Faults := dwStatusWord_TMR_Faults OR 16#00020000; END_IF;
IF aiTMR_HealthMode[7] < 3 THEN dwStatusWord_TMR_Faults := dwStatusWord_TMR_Faults OR 16#00000040; END_IF;
IF aiTMR_HealthMode[7] = 0 THEN dwStatusWord_TMR_Faults := dwStatusWord_TMR_Faults OR 16#00040000; END_IF;
IF aiTMR_HealthMode[8] < 3 THEN dwStatusWord_TMR_Faults := dwStatusWord_TMR_Faults OR 16#00000080; END_IF;
IF aiTMR_HealthMode[8] = 0 THEN dwStatusWord_TMR_Faults := dwStatusWord_TMR_Faults OR 16#00080000; END_IF;
IF aiTMR_HealthMode[9] < 3 THEN dwStatusWord_TMR_Faults := dwStatusWord_TMR_Faults OR 16#00000100; END_IF;
IF aiTMR_HealthMode[9] = 0 THEN dwStatusWord_TMR_Faults := dwStatusWord_TMR_Faults OR 16#00100000; END_IF;
IF aiTMR_HealthMode[10] < 3 THEN dwStatusWord_TMR_Faults := dwStatusWord_TMR_Faults OR 16#00000200; END_IF;
IF aiTMR_HealthMode[10] = 0 THEN dwStatusWord_TMR_Faults := dwStatusWord_TMR_Faults OR 16#00200000; END_IF;
IF aiTMR_HealthMode[11] < 3 THEN dwStatusWord_TMR_Faults := dwStatusWord_TMR_Faults OR 16#00000400; END_IF;
IF aiTMR_HealthMode[11] = 0 THEN dwStatusWord_TMR_Faults := dwStatusWord_TMR_Faults OR 16#00400000; END_IF;
IF aiTMR_HealthMode[12] < 3 THEN dwStatusWord_TMR_Faults := dwStatusWord_TMR_Faults OR 16#00000800; END_IF;
IF aiTMR_HealthMode[12] = 0 THEN dwStatusWord_TMR_Faults := dwStatusWord_TMR_Faults OR 16#00800000; END_IF;

(* Register 4: dwStatusWord_Alarms_Low (ISA-18.2 Channels 01..32 Active Bitmask) *)
IF abAlm_Active[1] THEN dwStatusWord_Alarms_Low := dwStatusWord_Alarms_Low OR 16#00000001; END_IF;
IF abAlm_Active[2] THEN dwStatusWord_Alarms_Low := dwStatusWord_Alarms_Low OR 16#00000002; END_IF;
IF abAlm_Active[3] THEN dwStatusWord_Alarms_Low := dwStatusWord_Alarms_Low OR 16#00000004; END_IF;
IF abAlm_Active[4] THEN dwStatusWord_Alarms_Low := dwStatusWord_Alarms_Low OR 16#00000008; END_IF;
IF abAlm_Active[5] THEN dwStatusWord_Alarms_Low := dwStatusWord_Alarms_Low OR 16#00000010; END_IF;
IF abAlm_Active[6] THEN dwStatusWord_Alarms_Low := dwStatusWord_Alarms_Low OR 16#00000020; END_IF;
IF abAlm_Active[7] THEN dwStatusWord_Alarms_Low := dwStatusWord_Alarms_Low OR 16#00000040; END_IF;
IF abAlm_Active[8] THEN dwStatusWord_Alarms_Low := dwStatusWord_Alarms_Low OR 16#00000080; END_IF;
IF abAlm_Active[9] THEN dwStatusWord_Alarms_Low := dwStatusWord_Alarms_Low OR 16#00000100; END_IF;
IF abAlm_Active[10] THEN dwStatusWord_Alarms_Low := dwStatusWord_Alarms_Low OR 16#00000200; END_IF;
IF abAlm_Active[11] THEN dwStatusWord_Alarms_Low := dwStatusWord_Alarms_Low OR 16#00000400; END_IF;
IF abAlm_Active[12] THEN dwStatusWord_Alarms_Low := dwStatusWord_Alarms_Low OR 16#00000800; END_IF;
IF abAlm_Active[13] THEN dwStatusWord_Alarms_Low := dwStatusWord_Alarms_Low OR 16#00001000; END_IF;
IF abAlm_Active[14] THEN dwStatusWord_Alarms_Low := dwStatusWord_Alarms_Low OR 16#00002000; END_IF;
IF abAlm_Active[15] THEN dwStatusWord_Alarms_Low := dwStatusWord_Alarms_Low OR 16#00004000; END_IF;
IF abAlm_Active[16] THEN dwStatusWord_Alarms_Low := dwStatusWord_Alarms_Low OR 16#00008000; END_IF;
IF abAlm_Active[17] THEN dwStatusWord_Alarms_Low := dwStatusWord_Alarms_Low OR 16#00010000; END_IF;
IF abAlm_Active[18] THEN dwStatusWord_Alarms_Low := dwStatusWord_Alarms_Low OR 16#00020000; END_IF;
IF abAlm_Active[19] THEN dwStatusWord_Alarms_Low := dwStatusWord_Alarms_Low OR 16#00040000; END_IF;
IF abAlm_Active[20] THEN dwStatusWord_Alarms_Low := dwStatusWord_Alarms_Low OR 16#00080000; END_IF;
IF abAlm_Active[21] THEN dwStatusWord_Alarms_Low := dwStatusWord_Alarms_Low OR 16#00100000; END_IF;
IF abAlm_Active[22] THEN dwStatusWord_Alarms_Low := dwStatusWord_Alarms_Low OR 16#00200000; END_IF;
IF abAlm_Active[23] THEN dwStatusWord_Alarms_Low := dwStatusWord_Alarms_Low OR 16#00400000; END_IF;
IF abAlm_Active[24] THEN dwStatusWord_Alarms_Low := dwStatusWord_Alarms_Low OR 16#00800000; END_IF;
IF abAlm_Active[25] THEN dwStatusWord_Alarms_Low := dwStatusWord_Alarms_Low OR 16#01000000; END_IF;
IF abAlm_Active[26] THEN dwStatusWord_Alarms_Low := dwStatusWord_Alarms_Low OR 16#02000000; END_IF;
IF abAlm_Active[27] THEN dwStatusWord_Alarms_Low := dwStatusWord_Alarms_Low OR 16#04000000; END_IF;
IF abAlm_Active[28] THEN dwStatusWord_Alarms_Low := dwStatusWord_Alarms_Low OR 16#08000000; END_IF;
IF abAlm_Active[29] THEN dwStatusWord_Alarms_Low := dwStatusWord_Alarms_Low OR 16#10000000; END_IF;
IF abAlm_Active[30] THEN dwStatusWord_Alarms_Low := dwStatusWord_Alarms_Low OR 16#20000000; END_IF;
IF abAlm_Active[31] THEN dwStatusWord_Alarms_Low := dwStatusWord_Alarms_Low OR 16#40000000; END_IF;
IF abAlm_Active[32] THEN dwStatusWord_Alarms_Low := dwStatusWord_Alarms_Low OR 16#80000000; END_IF;

(* Register 5: dwStatusWord_Alarms_High (ISA-18.2 Channels 33..40 + Latched/Escalated Summary) *)
IF abAlm_Active[33] THEN dwStatusWord_Alarms_High := dwStatusWord_Alarms_High OR 16#00000001; END_IF;
IF abAlm_Active[34] THEN dwStatusWord_Alarms_High := dwStatusWord_Alarms_High OR 16#00000002; END_IF;
IF abAlm_Active[35] THEN dwStatusWord_Alarms_High := dwStatusWord_Alarms_High OR 16#00000004; END_IF;
IF abAlm_Active[36] THEN dwStatusWord_Alarms_High := dwStatusWord_Alarms_High OR 16#00000008; END_IF;
IF abAlm_Active[37] THEN dwStatusWord_Alarms_High := dwStatusWord_Alarms_High OR 16#00000010; END_IF;
IF abAlm_Active[38] THEN dwStatusWord_Alarms_High := dwStatusWord_Alarms_High OR 16#00000020; END_IF;
IF abAlm_Active[39] THEN dwStatusWord_Alarms_High := dwStatusWord_Alarms_High OR 16#00000040; END_IF;
IF abAlm_Active[40] THEN dwStatusWord_Alarms_High := dwStatusWord_Alarms_High OR 16#00000080; END_IF;
IF bCriticalAlarmActive THEN dwStatusWord_Alarms_High := dwStatusWord_Alarms_High OR 16#00010000; END_IF;
IF iHighestAlarmPriority = 2 THEN dwStatusWord_Alarms_High := dwStatusWord_Alarms_High OR 16#00020000; END_IF;
IF iHighestAlarmPriority = 3 THEN dwStatusWord_Alarms_High := dwStatusWord_Alarms_High OR 16#00040000; END_IF;
IF iHighestAlarmPriority = 4 THEN dwStatusWord_Alarms_High := dwStatusWord_Alarms_High OR 16#00080000; END_IF;

(* Register 6: dwStatusWord_Diagnostics (MPC, FFT, Foamy Slag & SPC Capability Flags) *)
IF (rMPC_CostValue < 50.0) THEN dwStatusWord_Diagnostics := dwStatusWord_Diagnostics OR 16#00000001; END_IF;
IF (rMPC_CostValue >= 250.0) THEN dwStatusWord_Diagnostics := dwStatusWord_Diagnostics OR 16#00000002; END_IF;
IF (rArcStabilityIdx_A >= 75.0) THEN dwStatusWord_Diagnostics := dwStatusWord_Diagnostics OR 16#00000004; END_IF;
IF (rArcStabilityIdx_B >= 75.0) THEN dwStatusWord_Diagnostics := dwStatusWord_Diagnostics OR 16#00000008; END_IF;
IF (rArcStabilityIdx_C >= 75.0) THEN dwStatusWord_Diagnostics := dwStatusWord_Diagnostics OR 16#00000010; END_IF;
IF (rFoamySlagHeight_mm >= 250.0) THEN dwStatusWord_Diagnostics := dwStatusWord_Diagnostics OR 16#00000020; END_IF;
IF (rSPC_Cpk_Energy >= 1.33) THEN dwStatusWord_Diagnostics := dwStatusWord_Diagnostics OR 16#00000040; END_IF;
IF (rSPC_Cpk_Impedance >= 1.33) THEN dwStatusWord_Diagnostics := dwStatusWord_Diagnostics OR 16#00000080; END_IF;
IF (iSPC_ValidCount >= 50) THEN dwStatusWord_Diagnostics := dwStatusWord_Diagnostics OR 16#00000100; END_IF;
IF (rPowerFactor_Avg >= 0.80) THEN dwStatusWord_Diagnostics := dwStatusWord_Diagnostics OR 16#00000200; END_IF;
IF (rPanelHeatLoad_MW <= 26.0) THEN dwStatusWord_Diagnostics := dwStatusWord_Diagnostics OR 16#00000400; END_IF;
IF (rXfrmWindingHotSpot_degC <= 95.0) THEN dwStatusWord_Diagnostics := dwStatusWord_Diagnostics OR 16#00000800; END_IF;

END_FUNCTION_BLOCK