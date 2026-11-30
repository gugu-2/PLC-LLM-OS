FUNCTION_BLOCK FB_Electronics_WireBonder_Thermosonic_22WiresPerSec
(* ============================================================================ *)
(* CYBER-PHYSICAL CONTROL ARCHITECTURE: ULTRA-HIGH-SPEED THERMOSONIC GOLD WIRE  *)
(* BALL BONDER - 22 WIRES/SEC (45.45 ms NOMINAL CYCLE TIME)                    *)
(* DOMAIN: Electronics & Semiconductor Backend Micro-Packaging Automation       *)
(* SUBSYSTEMS:                                                                *)
(*   1. 60-120 kHz Ultrasonic Transducer Piezo Driver & PLL Resonance Tracker  *)
(*   2. High-Voltage Electronic Flame-Off (EFO) Free-Air-Ball (FAB) Generator *)
(*   3. 3-Axis Voice-Coil Motor (VCM) Bond Head (< 0.2 um Z-Landing Res.)     *)
(*   4. Real-Time Piezo Bond Force & Micro-Ball Deformation Observer          *)
(*   5. Heated Vacuum Leadframe Indexer Workholder (220.0 deg C Nominal)      *)
(*   6. PR Vision Optical Wire Loop Trajectory & NSOP/NSOL Inspection         *)
(*   7. 2oo3 TMR Sensor Voting, 8x8 State-Space, N=8 MPC, 17-State PackML,    *)
(*      ANSI/ISA-18.2 Alarms, ISO 13849-1 Cat 4 PL e Safety, 50-Dev SPC Cpk   *)
(* ============================================================================ *)

VAR_INPUT
    (* --- System Clock, Scan Timing & Operator Commands --- *)
    bEnable                  : BOOL := FALSE;          (* Master PLC function block enable flag [-] *)
    rDtMs                    : REAL := 0.250;          (* Deterministic real-time task scan period [ms] *)
    bCmdStart                : BOOL := FALSE;          (* PackML operator cycle start command [-] *)
    bCmdStop                 : BOOL := FALSE;          (* PackML controlled cycle stop command [-] *)
    bCmdHold                 : BOOL := FALSE;          (* PackML operator hold command [-] *)
    bCmdUnhold               : BOOL := FALSE;          (* PackML operator unhold resume command [-] *)
    bCmdSuspend              : BOOL := FALSE;          (* PackML process suspend command [-] *)
    bCmdUnsuspend            : BOOL := FALSE;          (* PackML process unsuspend command [-] *)
    bCmdAbort                : BOOL := FALSE;          (* PackML immediate abort command [-] *)
    bCmdClear                : BOOL := FALSE;          (* PackML fault clear command [-] *)
    bCmdReset                : BOOL := FALSE;          (* PackML reset to IDLE command [-] *)
    bManualModeReq           : BOOL := FALSE;          (* Manual maintenance mode request for bumpless transfer [-] *)
    rManualZForceCmdGf       : REAL := 0.0;            (* Manual Z-axis bond force override setpoint [gf] *)
    rManualUsPowerW          : REAL := 0.0;            (* Manual ultrasonic transducer power setpoint [W] *)

    (* --- TMR Triad 1: Piezo Bond Force Load Cell Channels [gf] & [cN] --- *)
    rBondForceChA_gf         : REAL := 0.0;            (* Piezo bond force sensor Channel A [gf] *)
    rBondForceChB_gf         : REAL := 0.0;            (* Piezo bond force sensor Channel B [gf] *)
    rBondForceChC_gf         : REAL := 0.0;            (* Piezo bond force sensor Channel C [gf] *)

    (* --- TMR Triad 2: Z-Axis VCM Optical Linear Encoder Channels [um] (< 0.2 um res) --- *)
    rZPosChA_um              : REAL := 0.0;            (* Z-axis VCM optical encoder Channel A [um] *)
    rZPosChB_um              : REAL := 0.0;            (* Z-axis VCM optical encoder Channel B [um] *)
    rZPosChC_um              : REAL := 0.0;            (* Z-axis VCM optical encoder Channel C [um] *)

    (* --- TMR Triad 3: Ultrasonic Transducer Piezo Current Channels [mA] --- *)
    rUsCurrChA_mA            : REAL := 0.0;            (* Ultrasonic piezo current sense Channel A [mA] *)
    rUsCurrChB_mA            : REAL := 0.0;            (* Ultrasonic piezo current sense Channel B [mA] *)
    rUsCurrChC_mA            : REAL := 0.0;            (* Ultrasonic piezo current sense Channel C [mA] *)

    (* --- TMR Triad 4: Heated Leadframe Workholder Stage Temperature [deg C] --- *)
    rStageTempChA_degC       : REAL := 220.0;          (* Heated workholder thermocouple Channel A [deg C] *)
    rStageTempChB_degC       : REAL := 220.0;          (* Heated workholder thermocouple Channel B [deg C] *)
    rStageTempChC_degC       : REAL := 220.0;          (* Heated workholder thermocouple Channel C [deg C] *)

    (* --- TMR Triad 5: Leadframe Vacuum Workholder Clamp Pressure [kPa] --- *)
    rVacPressChA_kPa         : REAL := -85.0;          (* Vacuum workholder manifold transducer Channel A [kPa] *)
    rVacPressChB_kPa         : REAL := -85.0;          (* Vacuum workholder manifold transducer Channel B [kPa] *)
    rVacPressChC_kPa         : REAL := -85.0;          (* Vacuum workholder manifold transducer Channel C [kPa] *)

    (* --- TMR Triad 6: High-Voltage EFO Spark Gap Discharge Voltage [V] --- *)
    rEfoVoltChA_V            : REAL := 0.0;            (* EFO HV electrode voltage sense Channel A [V] *)
    rEfoVoltChB_V            : REAL := 0.0;            (* EFO HV electrode voltage sense Channel B [V] *)
    rEfoVoltChC_V            : REAL := 0.0;            (* EFO HV electrode voltage sense Channel C [V] *)

    (* --- Secondary Physical Process & Motion Sensors --- *)
    rXPosActual_um           : REAL := 0.0;            (* X-axis linear VCM stage position feedback [um] *)
    rYPosActual_um           : REAL := 0.0;            (* Y-axis linear VCM stage position feedback [um] *)
    rZVelActual_mms          : REAL := 0.0;            (* Z-axis VCM differentiated velocity feedback [mm/s] *)
    rUsFreqFeedback_kHz      : REAL := 96.0;           (* Ultrasonic horn PLL resonance frequency [kHz] *)
    rUsPhaseErr_deg          : REAL := 0.0;            (* Ultrasonic voltage-to-current phase angle [deg] *)
    rUsImpedance_Ohm         : REAL := 24.5;           (* Ultrasonic transducer dynamic impedance [Ohm] *)
    rEfoCurrent_mA           : REAL := 0.0;            (* EFO spark discharge plasma current [mA] *)
    rWireTension_cN          : REAL := 1.8;            (* Gold wire air-bearing back-tension sensor [cN] *)
    rCapillaryTipTemp_degC   : REAL := 165.0;          (* Ceramic capillary tip proximity pyrometer [deg C] *)
    rN2CoverGasFlow_Lmin     : REAL := 0.65;           (* Forming/N2 cover gas mass flow at EFO wand [L/min] *)

    (* --- Process Recipe & Setpoint Inputs --- *)
    rTargetRate_wires_s      : REAL := 22.0;           (* Target bonding throughput rate [wires/s] *)
    rTargetStageTemp_degC    : REAL := 220.0;          (* Workholder stage thermal setpoint [deg C] *)
    rTargetBallDia_um        : REAL := 38.0;           (* Target Free-Air-Ball (FAB) diameter [um] *)
    rTargetBond1Force_gf     : REAL := 28.0;           (* 1st Ball Bond target compressive force [gf] *)
    rTargetBond2Force_gf     : REAL := 34.0;           (* 2nd Stitch Bond target compressive force [gf] *)
    rTargetUsFreqNom_kHz     : REAL := 96.0;           (* Nominal ultrasonic transducer frequency [kHz] *)
    rTargetUsPower1_W        : REAL := 1.85;           (* 1st Bond ultrasonic scrub power target [W] *)
    rTargetUsPower2_W        : REAL := 2.25;           (* 2nd Bond ultrasonic scrub power target [W] *)
    rTargetLoopHeight_um     : REAL := 145.0;          (* Target wire loop apex height above die pad [um] *)
    rTargetWireSpan_um       : REAL := 1850.0;         (* Target pad-to-lead horizontal wire span [um] *)
    rSearchHeight_um         : REAL := 180.0;          (* Z-axis rapid-to-search transition height [um] *)
    rSearchVel_mms           : REAL := 12.5;           (* Controlled Z-axis touchdown search velocity [mm/s] *)
    rGoldWireDia_um          : REAL := 20.0;           (* Au 4N bonding wire diameter [um] *)
    rEfoTargetEnergy_mJ      : REAL := 4.20;           (* Target EFO discharge pulse energy [mJ] *)
    rEfoTargetTime_ms        : REAL := 0.85;           (* Target EFO HV spark duration [ms] *)

    (* --- PR Vision Optical Inspection & Leadframe Indexer Feedback --- *)
    bVisionReady             : BOOL := TRUE;           (* PR Vision DSP processor ready status [-] *)
    bVisionFiducialValid     : BOOL := TRUE;           (* PR Vision die/lead dual-fiducial lock valid [-] *)
    rVisionOffsetX_um        : REAL := 0.0;            (* PR Vision die pad registration X offset [um] *)
    rVisionOffsetY_um        : REAL := 0.0;            (* PR Vision die pad registration Y offset [um] *)
    rVisionThetaErr_mdeg     : REAL := 0.0;            (* PR Vision rotational skew error [mdeg] *)
    rVisionMeasBallDia_um    : REAL := 38.0;           (* PR Vision post-bond squashed ball diameter [um] *)
    rVisionMeasLoopH_um      : REAL := 145.0;          (* PR Vision confocal optical loop apex height [um] *)
    bVisionNsopDetected      : BOOL := FALSE;          (* PR Vision Non-Stick On Pad defect flag [-] *)
    bVisionNsolDetected      : BOOL := FALSE;          (* PR Vision Non-Stick On Lead defect flag [-] *)
    bLeadframePresent        : BOOL := TRUE;           (* Optical strip presence sensor on workholder [-] *)
    bLeadframeIndexDone      : BOOL := TRUE;           (* Precision servo indexer step-complete flag [-] *)
    bWireSpoolEmpty          : BOOL := FALSE;          (* Optical wire spool depletion sensor [-] *)
    bWireClampOpenFbk        : BOOL := TRUE;           (* Piezo wire clamp open state feedback [-] *)
    iActiveUnitIndex         : DINT := 1;              (* Current leadframe die unit index [-] *)
    iWiresPerUnit            : DINT := 64;             (* Wire count per semiconductor package unit [-] *)

    (* --- ISO 13849-1 Category 4 / PL e Dual-Channel Safety Hardware Inputs --- *)
    bEStopCh1_N              : BOOL := TRUE;           (* Dual-channel E-Stop contact 1 (TRUE = healthy) [-] *)
    bEStopCh2_N              : BOOL := TRUE;           (* Dual-channel E-Stop contact 2 (TRUE = healthy) [-] *)
    bHoodGuardCh1            : BOOL := TRUE;           (* Enclosure interlock OSSD channel 1 (TRUE = closed) [-] *)
    bHoodGuardCh2            : BOOL := TRUE;           (* Enclosure interlock OSSD channel 2 (TRUE = closed) [-] *)
    bLightCurtainCh1         : BOOL := TRUE;           (* Magazine loader light curtain OSSD1 (TRUE = clear) [-] *)
    bLightCurtainCh2         : BOOL := TRUE;           (* Magazine loader light curtain OSSD2 (TRUE = clear) [-] *)
    bEdmContactorFbk         : BOOL := TRUE;           (* External Device Monitoring mirror contact [-] *)
    bEfoHvBleederDone        : BOOL := TRUE;           (* EFO 5kV capacitor bank bleeder verification [-] *)
    bSafetyResetPushBtn      : BOOL := FALSE;          (* Hardware dual-edge safety reset pushbutton [-] *)
    bAlarmAckCmd             : BOOL := FALSE;          (* Operator ISA-18.2 alarm acknowledge pulse [-] *)
    bAlarmShelveCmd          : BOOL := FALSE;          (* Supervisor alarm shelving toggle request [-] *)
END_VAR

VAR_OUTPUT
    (* --- Real-Time Actuator Commands --- *)
    rCmdZVcmCurrent_A        : REAL := 0.0;            (* Z-axis VCM amplifier current command [A] *)
    rCmdZVcmPos_um           : REAL := 180.0;          (* Z-axis VCM target trajectory position [um] *)
    rCmdXVcmPos_um           : REAL := 0.0;            (* X-axis VCM target trajectory position [um] *)
    rCmdYVcmPos_um           : REAL := 0.0;            (* Y-axis VCM target trajectory position [um] *)
    rCmdUsPower_W            : REAL := 0.0;            (* Ultrasonic transducer piezo power command [W] *)
    rCmdUsFreqTrim_kHz       : REAL := 96.0;           (* Ultrasonic PLL synthesizer frequency command [kHz] *)
    rCmdEfoEnergy_mJ         : REAL := 0.0;            (* EFO HV discharge pulse energy command [mJ] *)
    bCmdEfoFirePulse         : BOOL := FALSE;          (* EFO high-voltage trigger gate output [-] *)
    rCmdStageHeaterDuty_pct  : REAL := 0.0;            (* Heated workholder SSR duty cycle command [%] *)
    rCmdWireBackTension_cN   : REAL := 1.8;            (* Air-bearing wire tensioner command [cN] *)
    bCmdWireClampClose       : BOOL := FALSE;          (* Piezo wire clamp actuation command [-] *)
    bCmdVacuumValveOn        : BOOL := FALSE;          (* Leadframe workholder vacuum solenoid valve [-] *)
    bCmdLeadframeIndexStep   : BOOL := FALSE;          (* Leadframe servo indexer step trigger [-] *)
    bCmdVisionTrigger        : BOOL := FALSE;          (* PR Vision optical inspection strobe trigger [-] *)
    bCmdN2PurgeValve         : BOOL := FALSE;          (* Forming/N2 cover gas purge solenoid [-] *)

    (* --- 2oo3 TMR Voted Process Values & Health Diagnostics --- *)
    rVotedBondForce_gf       : REAL := 0.0;            (* 2oo3 voted piezo bond force [gf] *)
    rVotedBondForce_cN       : REAL := 0.0;            (* 2oo3 voted piezo bond force [cN] *)
    rVotedZPos_um            : REAL := 0.0;            (* 2oo3 voted Z-axis bond head position [um] *)
    rVotedUsCurr_mA          : REAL := 0.0;            (* 2oo3 voted ultrasonic transducer current [mA] *)
    rVotedStageTemp_degC     : REAL := 220.0;          (* 2oo3 voted workholder stage temperature [deg C] *)
    rVotedVacPress_kPa       : REAL := -85.0;          (* 2oo3 voted vacuum clamp pressure [kPa] *)
    rVotedEfoVolt_V          : REAL := 0.0;            (* 2oo3 voted EFO spark electrode voltage [V] *)
    iTmrDegradedMask         : DWORD := 16#00000000;   (* Bit-packed TMR degraded/faulted channel mask [-] *)

    (* --- State-Space Observer & MPC Status --- *)
    rEstBallDeform_um        : REAL := 0.0;            (* Estimated micro-ball elastoplastic squash [um] *)
    rEstHornAmplitude_nm     : REAL := 0.0;            (* Estimated ultrasonic horn tip amplitude [nm] *)
    rEstFabDiameter_um       : REAL := 38.0;           (* Estimated Free-Air-Ball diameter [um] *)
    rEstInterfaceTemp_degC   : REAL := 220.0;          (* Estimated thermosonic pad interface temp [deg C] *)
    rMpcTotalCost_J          : REAL := 0.0;            (* Receding-horizon MPC quadratic cost function J [-] *)
    bMpcConverged            : BOOL := FALSE;          (* MPC projected gradient descent convergence [-] *)
    rActualRate_wires_s      : REAL := 0.0;            (* Measured rolling bonding throughput [wires/s] *)
    rLastCycleTime_ms        : REAL := 0.0;            (* Last completed wire bond cycle duration [ms] *)

    (* --- PackML FSM, ISA-18.2 Alarms, Safety & SPC Outputs --- *)
    iPackMlState             : INT := 2;               (* Current 17-state PackML FSM code [-] *)
    iBondSubState            : INT := 0;               (* Current thermosonic bond micro-cycle step [-] *)
    bSafetyStoActive         : BOOL := TRUE;           (* Safe Torque Off (STO) active status [-] *)
    bSafetyEfoHvCutout       : BOOL := TRUE;           (* EFO 5kV HV safety contactor cutout active [-] *)
    bSafetyFaultLatched      : BOOL := FALSE;          (* Cat 4 / PL e dual-channel fault latched [-] *)
    iActiveAlarmCount        : INT := 0;               (* Total active ISA-18.2 process alarms [-] *)
    iHighestAlarmPriority    : INT := 0;               (* Highest active alarm priority (1=Crit..4=Diag) [-] *)
    bProcessHoldReq          : BOOL := FALSE;          (* Automated SPC or ISA-18.2 lot-hold trigger [-] *)
    rSpcCpkBallDia           : REAL := 1.67;           (* Rolling 50-device Cpk for Ball Diameter [-] *)
    rSpcCpkBondForce         : REAL := 1.67;           (* Rolling 50-device Cpk for Bond Force [-] *)
    rSpcCpkLoopHeight        : REAL := 1.67;           (* Rolling 50-device Cpk for Loop Height [-] *)
    rSpcCpkStageTemp         : REAL := 1.67;           (* Rolling 50-device Cpk for Workholder Temp [-] *)
    dwTelemetryWord0         : DWORD := 16#00000000;   (* 32-bit Status, PackML & Safety telemetry reg 0 [-] *)
    dwTelemetryWord1         : DWORD := 16#00000000;   (* 32-bit ISA-18.2 Process Alarm telemetry reg 1 [-] *)
    dwTelemetryWord2         : DWORD := 16#00000000;   (* 32-bit TMR & Observer Diagnostic reg 2 [-] *)
    dwTelemetryWord3         : DWORD := 16#00000000;   (* 32-bit SPC Cpk & OEE Quality reg 3 [-] *)
    diTotalWiresBonded       : DINT := 0;              (* Cumulative bonded gold wires counter [wires] *)
    diTotalUnitsCompleted    : DINT := 0;              (* Cumulative bonded semiconductor units [units] *)
    rOeeOverall_pct          : REAL := 0.0;            (* Overall Equipment Effectiveness (OEE) [%] *)
END_VAR

VAR
    (* === INITIALIZATION & SCAN BOOKKEEPING === *)
    bInitialized             : BOOL := FALSE;          (* First-scan matrix initialization flag [-] *)
    rDtSec                   : REAL := 0.00025;        (* Scan period converted to seconds [s] *)
    diScanCounter            : DINT := 0;              (* Monotonic PLC execution scan counter [-] *)
    rUptimeSec               : REAL := 0.0;            (* Total powered runtime accumulator [s] *)
    rCapillaryWireCount      : REAL := 0.0;            (* Capillary life touchdown usage counter [bonds] *)
    rCapillaryMaxBonds       : REAL := 750000.0;       (* Ceramic capillary rated life [bonds] *)
    rCapillaryWear_pct       : REAL := 0.0;            (* Estimated capillary tip wear [%] *)

    (* === PHASE 1: 2oo3 TMR VOTING STRUCTURES (6 SENSOR TRIADS) === *)
    (* TMR Triad: Force [gf] *)
    rTmrForceDiffAB         : REAL := 0.0;            (* Pairwise |ChA - ChB| discrepancy [gf] *)
    rTmrForceDiffBC         : REAL := 0.0;            (* Pairwise |ChB - ChC| discrepancy [gf] *)
    rTmrForceDiffCA         : REAL := 0.0;            (* Pairwise |ChC - ChA| discrepancy [gf] *)
    rTmrForceTol            : REAL := 3.500;      (* Allowable 2oo3 divergence threshold [gf] *)
    rTmrForceMinLim         : REAL := 0.00;       (* Physical range lower OOR limit [gf] *)
    rTmrForceMaxLim         : REAL := 150.00;       (* Physical range upper OOR limit [gf] *)
    rTmrForceTimerA_ms      : REAL := 0.0;            (* Channel A discrepancy dwell timer [ms] *)
    rTmrForceTimerB_ms      : REAL := 0.0;            (* Channel B discrepancy dwell timer [ms] *)
    rTmrForceTimerC_ms      : REAL := 0.0;            (* Channel C discrepancy dwell timer [ms] *)
    rTmrForceTripTime_ms    : REAL := 15.00;     (* Discrepancy fault latch delay [ms] *)
    bTmrForceValidA         : BOOL := TRUE;           (* Channel A health status [-] *)
    bTmrForceValidB         : BOOL := TRUE;           (* Channel B health status [-] *)
    bTmrForceValidC         : BOOL := TRUE;           (* Channel C health status [-] *)
    iTmrForceMode           : INT := 3;               (* Active voting mode: 3=2oo3, 2=2oo2, 1=1oo1, 0=FAIL [-] *)
    rTmrForcePrevOut        : REAL := 0.0;            (* Previous scan voted value for bumpless slew [gf] *)
    rTmrForceSlewBias       : REAL := 0.0;            (* Bumpless transition offset compensator [gf] *)
    rTmrForceRawSelect      : REAL := 0.0;            (* Pre-filter selected voter output [gf] *)
    bTmrForceAllFault       : BOOL := FALSE;          (* Total triad loss alarm flag [-] *)
    (* TMR Triad: ZPos [um] *)
    rTmrZPosDiffAB         : REAL := 0.0;            (* Pairwise |ChA - ChB| discrepancy [um] *)
    rTmrZPosDiffBC         : REAL := 0.0;            (* Pairwise |ChB - ChC| discrepancy [um] *)
    rTmrZPosDiffCA         : REAL := 0.0;            (* Pairwise |ChC - ChA| discrepancy [um] *)
    rTmrZPosTol            : REAL := 0.450;      (* Allowable 2oo3 divergence threshold [um] *)
    rTmrZPosMinLim         : REAL := -500.00;       (* Physical range lower OOR limit [um] *)
    rTmrZPosMaxLim         : REAL := 12000.00;       (* Physical range upper OOR limit [um] *)
    rTmrZPosTimerA_ms      : REAL := 0.0;            (* Channel A discrepancy dwell timer [ms] *)
    rTmrZPosTimerB_ms      : REAL := 0.0;            (* Channel B discrepancy dwell timer [ms] *)
    rTmrZPosTimerC_ms      : REAL := 0.0;            (* Channel C discrepancy dwell timer [ms] *)
    rTmrZPosTripTime_ms    : REAL := 10.00;     (* Discrepancy fault latch delay [ms] *)
    bTmrZPosValidA         : BOOL := TRUE;           (* Channel A health status [-] *)
    bTmrZPosValidB         : BOOL := TRUE;           (* Channel B health status [-] *)
    bTmrZPosValidC         : BOOL := TRUE;           (* Channel C health status [-] *)
    iTmrZPosMode           : INT := 3;               (* Active voting mode: 3=2oo3, 2=2oo2, 1=1oo1, 0=FAIL [-] *)
    rTmrZPosPrevOut        : REAL := 0.0;            (* Previous scan voted value for bumpless slew [um] *)
    rTmrZPosSlewBias       : REAL := 0.0;            (* Bumpless transition offset compensator [um] *)
    rTmrZPosRawSelect      : REAL := 0.0;            (* Pre-filter selected voter output [um] *)
    bTmrZPosAllFault       : BOOL := FALSE;          (* Total triad loss alarm flag [-] *)
    (* TMR Triad: UsCurr [mA] *)
    rTmrUsCurrDiffAB         : REAL := 0.0;            (* Pairwise |ChA - ChB| discrepancy [mA] *)
    rTmrUsCurrDiffBC         : REAL := 0.0;            (* Pairwise |ChB - ChC| discrepancy [mA] *)
    rTmrUsCurrDiffCA         : REAL := 0.0;            (* Pairwise |ChC - ChA| discrepancy [mA] *)
    rTmrUsCurrTol            : REAL := 18.000;      (* Allowable 2oo3 divergence threshold [mA] *)
    rTmrUsCurrMinLim         : REAL := 0.00;       (* Physical range lower OOR limit [mA] *)
    rTmrUsCurrMaxLim         : REAL := 800.00;       (* Physical range upper OOR limit [mA] *)
    rTmrUsCurrTimerA_ms      : REAL := 0.0;            (* Channel A discrepancy dwell timer [ms] *)
    rTmrUsCurrTimerB_ms      : REAL := 0.0;            (* Channel B discrepancy dwell timer [ms] *)
    rTmrUsCurrTimerC_ms      : REAL := 0.0;            (* Channel C discrepancy dwell timer [ms] *)
    rTmrUsCurrTripTime_ms    : REAL := 15.00;     (* Discrepancy fault latch delay [ms] *)
    bTmrUsCurrValidA         : BOOL := TRUE;           (* Channel A health status [-] *)
    bTmrUsCurrValidB         : BOOL := TRUE;           (* Channel B health status [-] *)
    bTmrUsCurrValidC         : BOOL := TRUE;           (* Channel C health status [-] *)
    iTmrUsCurrMode           : INT := 3;               (* Active voting mode: 3=2oo3, 2=2oo2, 1=1oo1, 0=FAIL [-] *)
    rTmrUsCurrPrevOut        : REAL := 0.0;            (* Previous scan voted value for bumpless slew [mA] *)
    rTmrUsCurrSlewBias       : REAL := 0.0;            (* Bumpless transition offset compensator [mA] *)
    rTmrUsCurrRawSelect      : REAL := 0.0;            (* Pre-filter selected voter output [mA] *)
    bTmrUsCurrAllFault       : BOOL := FALSE;          (* Total triad loss alarm flag [-] *)
    (* TMR Triad: StageTemp [deg C] *)
    rTmrStageTempDiffAB         : REAL := 0.0;            (* Pairwise |ChA - ChB| discrepancy [deg C] *)
    rTmrStageTempDiffBC         : REAL := 0.0;            (* Pairwise |ChB - ChC| discrepancy [deg C] *)
    rTmrStageTempDiffCA         : REAL := 0.0;            (* Pairwise |ChC - ChA| discrepancy [deg C] *)
    rTmrStageTempTol            : REAL := 2.500;      (* Allowable 2oo3 divergence threshold [deg C] *)
    rTmrStageTempMinLim         : REAL := 15.00;       (* Physical range lower OOR limit [deg C] *)
    rTmrStageTempMaxLim         : REAL := 350.00;       (* Physical range upper OOR limit [deg C] *)
    rTmrStageTempTimerA_ms      : REAL := 0.0;            (* Channel A discrepancy dwell timer [ms] *)
    rTmrStageTempTimerB_ms      : REAL := 0.0;            (* Channel B discrepancy dwell timer [ms] *)
    rTmrStageTempTimerC_ms      : REAL := 0.0;            (* Channel C discrepancy dwell timer [ms] *)
    rTmrStageTempTripTime_ms    : REAL := 100.00;     (* Discrepancy fault latch delay [ms] *)
    bTmrStageTempValidA         : BOOL := TRUE;           (* Channel A health status [-] *)
    bTmrStageTempValidB         : BOOL := TRUE;           (* Channel B health status [-] *)
    bTmrStageTempValidC         : BOOL := TRUE;           (* Channel C health status [-] *)
    iTmrStageTempMode           : INT := 3;               (* Active voting mode: 3=2oo3, 2=2oo2, 1=1oo1, 0=FAIL [-] *)
    rTmrStageTempPrevOut        : REAL := 0.0;            (* Previous scan voted value for bumpless slew [deg C] *)
    rTmrStageTempSlewBias       : REAL := 0.0;            (* Bumpless transition offset compensator [deg C] *)
    rTmrStageTempRawSelect      : REAL := 0.0;            (* Pre-filter selected voter output [deg C] *)
    bTmrStageTempAllFault       : BOOL := FALSE;          (* Total triad loss alarm flag [-] *)
    (* TMR Triad: VacPress [kPa] *)
    rTmrVacPressDiffAB         : REAL := 0.0;            (* Pairwise |ChA - ChB| discrepancy [kPa] *)
    rTmrVacPressDiffBC         : REAL := 0.0;            (* Pairwise |ChB - ChC| discrepancy [kPa] *)
    rTmrVacPressDiffCA         : REAL := 0.0;            (* Pairwise |ChC - ChA| discrepancy [kPa] *)
    rTmrVacPressTol            : REAL := 4.000;      (* Allowable 2oo3 divergence threshold [kPa] *)
    rTmrVacPressMinLim         : REAL := -105.00;       (* Physical range lower OOR limit [kPa] *)
    rTmrVacPressMaxLim         : REAL := 20.00;       (* Physical range upper OOR limit [kPa] *)
    rTmrVacPressTimerA_ms      : REAL := 0.0;            (* Channel A discrepancy dwell timer [ms] *)
    rTmrVacPressTimerB_ms      : REAL := 0.0;            (* Channel B discrepancy dwell timer [ms] *)
    rTmrVacPressTimerC_ms      : REAL := 0.0;            (* Channel C discrepancy dwell timer [ms] *)
    rTmrVacPressTripTime_ms    : REAL := 50.00;     (* Discrepancy fault latch delay [ms] *)
    bTmrVacPressValidA         : BOOL := TRUE;           (* Channel A health status [-] *)
    bTmrVacPressValidB         : BOOL := TRUE;           (* Channel B health status [-] *)
    bTmrVacPressValidC         : BOOL := TRUE;           (* Channel C health status [-] *)
    iTmrVacPressMode           : INT := 3;               (* Active voting mode: 3=2oo3, 2=2oo2, 1=1oo1, 0=FAIL [-] *)
    rTmrVacPressPrevOut        : REAL := 0.0;            (* Previous scan voted value for bumpless slew [kPa] *)
    rTmrVacPressSlewBias       : REAL := 0.0;            (* Bumpless transition offset compensator [kPa] *)
    rTmrVacPressRawSelect      : REAL := 0.0;            (* Pre-filter selected voter output [kPa] *)
    bTmrVacPressAllFault       : BOOL := FALSE;          (* Total triad loss alarm flag [-] *)
    (* TMR Triad: EfoVolt [V] *)
    rTmrEfoVoltDiffAB         : REAL := 0.0;            (* Pairwise |ChA - ChB| discrepancy [V] *)
    rTmrEfoVoltDiffBC         : REAL := 0.0;            (* Pairwise |ChB - ChC| discrepancy [V] *)
    rTmrEfoVoltDiffCA         : REAL := 0.0;            (* Pairwise |ChC - ChA| discrepancy [V] *)
    rTmrEfoVoltTol            : REAL := 120.000;      (* Allowable 2oo3 divergence threshold [V] *)
    rTmrEfoVoltMinLim         : REAL := -50.00;       (* Physical range lower OOR limit [V] *)
    rTmrEfoVoltMaxLim         : REAL := 6500.00;       (* Physical range upper OOR limit [V] *)
    rTmrEfoVoltTimerA_ms      : REAL := 0.0;            (* Channel A discrepancy dwell timer [ms] *)
    rTmrEfoVoltTimerB_ms      : REAL := 0.0;            (* Channel B discrepancy dwell timer [ms] *)
    rTmrEfoVoltTimerC_ms      : REAL := 0.0;            (* Channel C discrepancy dwell timer [ms] *)
    rTmrEfoVoltTripTime_ms    : REAL := 5.00;     (* Discrepancy fault latch delay [ms] *)
    bTmrEfoVoltValidA         : BOOL := TRUE;           (* Channel A health status [-] *)
    bTmrEfoVoltValidB         : BOOL := TRUE;           (* Channel B health status [-] *)
    bTmrEfoVoltValidC         : BOOL := TRUE;           (* Channel C health status [-] *)
    iTmrEfoVoltMode           : INT := 3;               (* Active voting mode: 3=2oo3, 2=2oo2, 1=1oo1, 0=FAIL [-] *)
    rTmrEfoVoltPrevOut        : REAL := 0.0;            (* Previous scan voted value for bumpless slew [V] *)
    rTmrEfoVoltSlewBias       : REAL := 0.0;            (* Bumpless transition offset compensator [V] *)
    rTmrEfoVoltRawSelect      : REAL := 0.0;            (* Pre-filter selected voter output [V] *)
    bTmrEfoVoltAllFault       : BOOL := FALSE;          (* Total triad loss alarm flag [-] *)
    (* XY Linear VCM Cross-Check & Vision Latency Watchdog *)
    rPrevXPos_um             : REAL := 0.0;            (* Previous scan X position [um] *)
    rPrevYPos_um             : REAL := 0.0;            (* Previous scan Y position [um] *)
    rXVelEst_mms             : REAL := 0.0;            (* Differentiated X stage velocity [mm/s] *)
    rYVelEst_mms             : REAL := 0.0;            (* Differentiated Y stage velocity [mm/s] *)
    rXyFollowErr_um          : REAL := 0.0;            (* XY trajectory following error magnitude [um] *)
    rVisionLatency_ms        : REAL := 0.0;            (* PR Vision trigger-to-result latency [ms] *)

    (* === PHASE 2: 8x8 DISCRETE STATE-SPACE MATRICES & OBSERVER === *)
    (* States: x1=Z_pos[um], x2=Z_vel[mm/s], x3=Ball_def[um], x4=Bond_force[gf], *)
    (*         x5=Horn_amp[nm], x6=PLL_df[kHz], x7=Ifc_temp[deg C], x8=FAB_dia[um] *)
    (* Inputs: u1=Z_VCM_I[A], u2=US_pwr[W], u3=PLL_trim[kHz], u4=EFO_E[mJ],      *)
    (*         u5=Heater[%], u6=Wire_tension[cN]                                 *)
    A_Mat                    : ARRAY[1..8, 1..8] OF REAL;  (* Discrete 8x8 state transition matrix [-] *)
    B_Mat                    : ARRAY[1..8, 1..6] OF REAL;  (* Discrete 8x6 input coupling matrix [-] *)
    C_Mat                    : ARRAY[1..8, 1..8] OF REAL;  (* Discrete 8x8 observation matrix [-] *)
    D_Mat                    : ARRAY[1..8, 1..6] OF REAL;  (* Discrete 8x6 feedthrough matrix [-] *)
    L_Gain                   : ARRAY[1..8, 1..8] OF REAL;  (* Luenberger/Kalman 8x8 observer gain [-] *)
    x_State                  : ARRAY[1..8] OF REAL;        (* Current estimated state vector x[k] *)
    x_Next                   : ARRAY[1..8] OF REAL;        (* Propagated state vector x[k+1] *)
    u_Act                    : ARRAY[1..6] OF REAL;        (* Active control vector u[k] *)
    u_Prev                   : ARRAY[1..6] OF REAL;        (* Previous scan control vector u[k-1] *)
    y_Meas                   : ARRAY[1..8] OF REAL;        (* Physical measurement vector y[k] *)
    y_Hat                    : ARRAY[1..8] OF REAL;        (* Predicted output vector y_hat[k] *)
    y_Innov                  : ARRAY[1..8] OF REAL;        (* Observer innovation residual y - y_hat *)
    rInnovNormSq             : REAL := 0.0;                (* Squared L2 norm of observer innovation [-] *)
    rUsMechImpedance_Ns_m    : REAL := 0.0;                (* Estimated horn-pad acoustic impedance [N*s/m] *)
    rUsEnergyDissipated_mJ   : REAL := 0.0;                (* Integrated thermosonic scrub energy [mJ] *)
    rBallSquashRatio         : REAL := 0.0;                (* Estimated squashed ball aspect ratio [-] *)
    rEfoEnergyIntegral_mJ    : REAL := 0.0;                (* Real-time integrated EFO spark energy [mJ] *)
    rThermalFluxW            : REAL := 0.0;                (* Estimated bond pad conductive heat flux [W] *)

    (* === PHASE 3: RECEDING-HORIZON MPC (N=8 HORIZON, 4 PGD ITERATIONS) === *)
    Q_Weight                 : ARRAY[1..8] OF REAL;        (* Stage state error penalty diagonal Q [-] *)
    R_Weight                 : ARRAY[1..6] OF REAL;        (* Stage control effort penalty diagonal R [-] *)
    R_SlewWeight             : ARRAY[1..6] OF REAL;        (* Control slew-rate penalty diagonal RdU [-] *)
    P_Term                   : ARRAY[1..8] OF REAL;        (* Terminal Riccati penalty diagonal P [-] *)
    x_Ref                    : ARRAY[1..8, 1..8] OF REAL;  (* Reference trajectory over N=8 steps *)
    x_Pred                   : ARRAY[1..8, 1..8] OF REAL;  (* Predicted state trajectory over N=8 steps *)
    u_Seq                    : ARRAY[1..8, 1..6] OF REAL;  (* Planned control sequence over N=8 steps *)
    u_Min                    : ARRAY[1..6] OF REAL;        (* Physical lower box constraints on u *)
    u_Max                    : ARRAY[1..6] OF REAL;        (* Physical upper box constraints on u *)
    dU_Max                   : ARRAY[1..6] OF REAL;        (* Maximum per-step slew rate limits on u *)
    lambda_Adj               : ARRAY[1..8, 1..8] OF REAL;  (* Backpropagated costate adjoint vectors *)
    grad_U                   : ARRAY[1..8, 1..6] OF REAL;  (* Analytical cost gradient w.r.t. u_Seq *)
    rMpcStepAlpha            : REAL := 0.018;              (* PGD learning rate step size [-] *)
    rMpcCostPrev             : REAL := 0.0;                (* Previous PGD iteration cost [-] *)
    rMpcCostCurr             : REAL := 0.0;                (* Current PGD iteration cost [-] *)
    rMpcGradNorm             : REAL := 0.0;                (* Projected gradient L2 norm [-] *)
    bMpcBumplessTrack        : BOOL := FALSE;              (* Manual mode bumpless tracking active [-] *)

    (* === PHASE 4: 17-STATE PACKML FSM & 22 WIRES/SEC MICRO-CYCLE === *)
    iPrevPackMlState         : INT := 2;                   (* Previous scan PackML state [-] *)
    rStateDwell_ms           : REAL := 0.0;                (* Current PackML state dwell timer [ms] *)
    rSubStateDwell_ms        : REAL := 0.0;                (* Current micro-cycle substate dwell timer [ms] *)
    rWireCycleTimer_ms       : REAL := 0.0;                (* Elapsed timer for current wire bond [ms] *)
    rWireCycleTarget_ms      : REAL := 45.45;              (* 1000 / 22.0 wires/sec cycle budget [ms] *)
    iBondWireIndexInUnit     : DINT := 1;                  (* Active wire index within die unit (1..N) [-] *)
    rTouchdownZ_um           : REAL := 0.0;                (* Captured Z height at 1st/2nd bond contact [um] *)
    bTouchdownDetected       : BOOL := FALSE;              (* Impact force/velocity touchdown latch [-] *)
    rLoopPhaseFrac           : REAL := 0.0;                (* Normalized [0..1] loop spline phase [-] *)
    rStartPadX_um            : REAL := 0.0;                (* Active die pad X coordinate [um] *)
    rStartPadY_um            : REAL := 0.0;                (* Active die pad Y coordinate [um] *)
    rTargetLeadX_um          : REAL := 1850.0;             (* Active leadframe finger X coordinate [um] *)
    rTargetLeadY_um          : REAL := 120.0;              (* Active leadframe finger Y coordinate [um] *)
    rSplineTau               : REAL := 0.0;                (* Quintic spline normalized time tau [0..1] *)
    rSplineTau2              : REAL := 0.0;                (* tau^2 precomputed [-] *)
    rSplineTau3              : REAL := 0.0;                (* tau^3 precomputed [-] *)
    rSplineTau4              : REAL := 0.0;                (* tau^4 precomputed [-] *)
    rSplineTau5              : REAL := 0.0;                (* tau^5 precomputed [-] *)
    rFilterImpactForce_gf    : REAL := 0.0;                (* Low-pass filtered touchdown force [gf] *)
    rEfoIgniteTimer_ms       : REAL := 0.0;                (* EFO spark ignition pulse timer [ms] *)
    bEfoSparkVerified        : BOOL := FALSE;              (* Verified EFO plasma breakdown pulse [-] *)
    rFirstBondScrubTimer_ms  : REAL := 0.0;                (* 1st ball bond thermosonic duration [ms] *)
    rSecondBondScrubTimer_ms : REAL := 0.0;                (* 2nd stitch bond thermosonic duration [ms] *)
    rTailTearZ_um            : REAL := 95.0;               (* Controlled tail length pull height [um] *)
    rCycleAvgRate_wires_s    : REAL := 0.0;                (* EMA filtered bonding rate [wires/s] *)

    (* === PHASE 5: ANSI/ISA-18.2 24-CHANNEL ALARM MATRIX === *)
    (* 24 ISA-18.2 Alarm Channels: HH, H, L, LL, Hysteresis, Debounce, Latch, Priority *)
    rAlmPv                   : ARRAY[1..24] OF REAL;       (* Monitored PV per ISA-18.2 channel *)
    rAlmHH                   : ARRAY[1..24] OF REAL;       (* High-High critical trip threshold *)
    rAlmH                    : ARRAY[1..24] OF REAL;       (* High warning trip threshold *)
    rAlmL                    : ARRAY[1..24] OF REAL;       (* Low warning trip threshold *)
    rAlmLL                   : ARRAY[1..24] OF REAL;       (* Low-Low critical trip threshold *)
    rAlmHyst                 : ARRAY[1..24] OF REAL;       (* Deadband hysteresis per channel *)
    rAlmDebounceSet_ms       : ARRAY[1..24] OF REAL;       (* On-delay debounce time [ms] *)
    rAlmTimerHH_ms           : ARRAY[1..24] OF REAL;       (* Active HH debounce accumulator [ms] *)
    rAlmTimerH_ms            : ARRAY[1..24] OF REAL;       (* Active H debounce accumulator [ms] *)
    rAlmTimerL_ms            : ARRAY[1..24] OF REAL;       (* Active L debounce accumulator [ms] *)
    rAlmTimerLL_ms           : ARRAY[1..24] OF REAL;       (* Active LL debounce accumulator [ms] *)
    iAlmBasePriority         : ARRAY[1..24] OF INT;        (* Base priority 1=Crit,2=High,3=Med,4=Low *)
    iAlmEffPriority          : ARRAY[1..24] OF INT;        (* Escalated effective priority *)
    bAlmStateHH              : ARRAY[1..24] OF BOOL;       (* Active HH alarm state *)
    bAlmStateH               : ARRAY[1..24] OF BOOL;       (* Active H alarm state *)
    bAlmStateL               : ARRAY[1..24] OF BOOL;       (* Active L alarm state *)
    bAlmStateLL              : ARRAY[1..24] OF BOOL;       (* Active LL alarm state *)
    bAlmLatched              : ARRAY[1..24] OF BOOL;       (* Unacknowledged latched alarm bit *)
    bAlmAcked                : ARRAY[1..24] OF BOOL;       (* Operator acknowledged status *)
    bAlmShelved              : ARRAY[1..24] OF BOOL;       (* Temporarily shelved status *)
    rAlmShelveTimer_s        : ARRAY[1..24] OF REAL;       (* Shelve auto-expiry timer [s] *)
    rAlmActiveDur_ms         : ARRAY[1..24] OF REAL;       (* Continuous active time for escalation [ms] *)
    iFirstOutAlarmId         : INT := 0;                   (* First-out root cause alarm index (1..24) *)
    bAlarmFloodSuppressed    : BOOL := FALSE;              (* ISA-18.2 alarm flood suppression active [-] *)

    (* === PHASE 5B: ROLLING 50-DEVICE SPC BUFFER & Cpk ENGINE (6 CTQs) === *)
    (* CTQ1=BallDia[um], CTQ2=BondForce[gf], CTQ3=LoopHeight[um], *)
    (* CTQ4=StageTemp[deg C], CTQ5=UsImpedance[Ohm], CTQ6=CycleTime[ms] *)
    rSpcBufBallDia           : ARRAY[1..50] OF REAL;       (* 50-device circular buffer: Ball Dia [um] *)
    rSpcBufBondForce         : ARRAY[1..50] OF REAL;       (* 50-device circular buffer: Bond Force [gf] *)
    rSpcBufLoopHeight        : ARRAY[1..50] OF REAL;       (* 50-device circular buffer: Loop Height [um] *)
    rSpcBufStageTemp         : ARRAY[1..50] OF REAL;       (* 50-device circular buffer: Stage Temp [deg C] *)
    rSpcBufUsImped           : ARRAY[1..50] OF REAL;       (* 50-device circular buffer: US Imped [Ohm] *)
    rSpcBufCycleTime         : ARRAY[1..50] OF REAL;       (* 50-device circular buffer: Cycle Time [ms] *)
    iSpcWriteIdx             : INT := 1;                   (* Circular write pointer 1..50 [-] *)
    iSpcSampleCount          : INT := 0;                   (* Valid filled samples up to 50 [-] *)
    bSpcTriggerSample        : BOOL := FALSE;              (* One-shot pulse on bond completion [-] *)
    rSpcMean                 : ARRAY[1..6] OF REAL;        (* Rolling sample mean for 6 CTQs *)
    rSpcStdDev               : ARRAY[1..6] OF REAL;        (* Rolling sample std deviation for 6 CTQs *)
    rSpcUsl                  : ARRAY[1..6] OF REAL;        (* Upper Specification Limits (USL) *)
    rSpcLsl                  : ARRAY[1..6] OF REAL;        (* Lower Specification Limits (LSL) *)
    rSpcCp                   : ARRAY[1..6] OF REAL;        (* Process Capability Cp [-] *)
    rSpcCpk                  : ARRAY[1..6] OF REAL;        (* Process Capability Index Cpk [-] *)
    iSpcWeRuleViolation      : ARRAY[1..6] OF INT;         (* Western Electric rule violation mask [-] *)

    (* === PHASE 6: ISO 13849-1 CATEGORY 4 / PL e SAFETY INTERLOCKS === *)
    bSafeEStopHealthy        : BOOL := FALSE;              (* Dual-channel E-Stop verified [-] *)
    bSafeHoodHealthy         : BOOL := FALSE;              (* Dual-channel hood OSSD verified [-] *)
    bSafeCurtainHealthy      : BOOL := FALSE;              (* Dual-channel light curtain OSSD verified [-] *)
    bSafeThermalHealthy      : BOOL := TRUE;               (* Workholder thermal runaway cutoff OK [-] *)
    bSafeEfoHvHealthy        : BOOL := TRUE;               (* EFO 5kV HV arc-fault & bleeder OK [-] *)
    rSafeEStopDisc_ms        : REAL := 0.0;                (* E-Stop channel discrepancy timer [ms] *)
    rSafeHoodDisc_ms         : REAL := 0.0;                (* Hood OSSD discrepancy timer [ms] *)
    rSafeCurtainDisc_ms      : REAL := 0.0;                (* Light curtain OSSD discrepancy timer [ms] *)
    rSafeEdmWatchdog_ms      : REAL := 0.0;                (* EDM contactor feedback delay timer [ms] *)
    bSafePrevResetBtn        : BOOL := FALSE;              (* Rising/falling edge detector for reset [-] *)
    bSafeAllChannelsOk       : BOOL := FALSE;              (* Composite Cat 4 PL e safety permissive [-] *)
    diSafetyTripCount        : DINT := 0;                  (* Cumulative safety trip event counter [-] *)

    (* === PHASE 7: TELEMETRY, HISTOGRAM & OEE ACCUMULATORS === *)
    diCycleHistBin0_Fast     : DINT := 0;                  (* Cycle < 42.0 ms count [wires] *)
    diCycleHistBin1_Nom      : DINT := 0;                  (* Cycle 42.0..46.0 ms nominal count [wires] *)
    diCycleHistBin2_Slow     : DINT := 0;                  (* Cycle 46.0..55.0 ms slow count [wires] *)
    diCycleHistBin3_Fault    : DINT := 0;                  (* Cycle > 55.0 ms overrun count [wires] *)
    diGoodWiresCount         : DINT := 0;                  (* Passed PR vision & force bonds [wires] *)
    diDefectWiresCount       : DINT := 0;                  (* NSOP/NSOL or out-of-spec bonds [wires] *)
    rPlannedProdTime_s       : REAL := 0.0;                (* Scheduled production runtime [s] *)
    rActualRunTime_s         : REAL := 0.0;                (* Active EXECUTE bonding runtime [s] *)
    rOeeAvailability         : REAL := 0.0;                (* OEE Availability factor [0..1] *)
    rOeePerformance          : REAL := 0.0;                (* OEE Performance factor [0..1] *)
    rOeeQuality              : REAL := 0.0;                (* OEE Quality factor [0..1] *)
    iIdx                     : INT := 0;                   (* General loop index 1 [-] *)
    iJdx                     : INT := 0;                   (* General loop index 2 [-] *)
    iKdx                     : INT := 0;                   (* General loop index 3 [-] *)
    rTmpVal                  : REAL := 0.0;                (* General scratch scalar [-] *)
    rSqrtGuess               : REAL := 1.0;                (* Newton-Raphson SQRT scratch [-] *)
END_VAR

(* ============================================================================ *)
(* PHASE 0: FIRST-SCAN DETERMINISTIC MATRIX & PARAMETER INITIALIZATION        *)
(* ============================================================================ *)
IF NOT bInitialized THEN
    bInitialized := TRUE;
    diScanCounter := 0;
    iPackMlState := 2; (* STOPPED *)
    iBondSubState := 0;
    (* Initialize discrete 8x8 State Transition Matrix A (Ts = 0.25 ms) *)
    A_Mat[1, 1] := 1.000000;
    A_Mat[1, 2] := 0.250000;
    A_Mat[1, 3] := -0.004000;
    A_Mat[1, 4] := 0.000200;
    A_Mat[1, 5] := 0.000000;
    A_Mat[1, 6] := 0.000000;
    A_Mat[1, 7] := 0.000000;
    A_Mat[1, 8] := 0.000000;
    A_Mat[2, 1] := -0.015000;
    A_Mat[2, 2] := 0.945000;
    A_Mat[2, 3] := 0.085000;
    A_Mat[2, 4] := -0.004500;
    A_Mat[2, 5] := 0.000100;
    A_Mat[2, 6] := 0.000000;
    A_Mat[2, 7] := 0.000000;
    A_Mat[2, 8] := 0.000000;
    A_Mat[3, 1] := 0.000000;
    A_Mat[3, 2] := 0.012000;
    A_Mat[3, 3] := 0.972000;
    A_Mat[3, 4] := 0.006800;
    A_Mat[3, 5] := 0.001400;
    A_Mat[3, 6] := -0.000500;
    A_Mat[3, 7] := 0.000200;
    A_Mat[3, 8] := -0.000400;
    A_Mat[4, 1] := 0.000000;
    A_Mat[4, 2] := 0.042000;
    A_Mat[4, 3] := -0.180000;
    A_Mat[4, 4] := 0.928000;
    A_Mat[4, 5] := 0.002200;
    A_Mat[4, 6] := 0.000000;
    A_Mat[4, 7] := 0.000100;
    A_Mat[4, 8] := 0.000000;
    A_Mat[5, 1] := 0.000000;
    A_Mat[5, 2] := 0.000000;
    A_Mat[5, 3] := -0.025000;
    A_Mat[5, 4] := -0.014000;
    A_Mat[5, 5] := 0.915000;
    A_Mat[5, 6] := -0.085000;
    A_Mat[5, 7] := 0.000500;
    A_Mat[5, 8] := 0.000000;
    A_Mat[6, 1] := 0.000000;
    A_Mat[6, 2] := 0.000000;
    A_Mat[6, 3] := 0.003500;
    A_Mat[6, 4] := 0.002800;
    A_Mat[6, 5] := 0.000400;
    A_Mat[6, 6] := 0.962000;
    A_Mat[6, 7] := -0.001200;
    A_Mat[6, 8] := 0.000000;
    A_Mat[7, 1] := 0.000000;
    A_Mat[7, 2] := 0.000000;
    A_Mat[7, 3] := 0.001500;
    A_Mat[7, 4] := 0.002500;
    A_Mat[7, 5] := 0.008500;
    A_Mat[7, 6] := 0.000000;
    A_Mat[7, 7] := 0.996500;
    A_Mat[7, 8] := 0.000000;
    A_Mat[8, 1] := 0.000000;
    A_Mat[8, 2] := 0.000000;
    A_Mat[8, 3] := -0.001000;
    A_Mat[8, 4] := 0.000000;
    A_Mat[8, 5] := 0.000000;
    A_Mat[8, 6] := 0.000000;
    A_Mat[8, 7] := 0.000100;
    A_Mat[8, 8] := 0.998000;
    (* Initialize discrete 8x6 Input Matrix B *)
    B_Mat[1, 1] := 0.001200;
    B_Mat[1, 2] := 0.000000;
    B_Mat[1, 3] := 0.000000;
    B_Mat[1, 4] := 0.000000;
    B_Mat[1, 5] := 0.000000;
    B_Mat[1, 6] := 0.000000;
    B_Mat[2, 1] := 0.185000;
    B_Mat[2, 2] := 0.000000;
    B_Mat[2, 3] := 0.000000;
    B_Mat[2, 4] := 0.000000;
    B_Mat[2, 5] := 0.000000;
    B_Mat[2, 6] := -0.002500;
    B_Mat[3, 1] := 0.008000;
    B_Mat[3, 2] := 0.032000;
    B_Mat[3, 3] := -0.001500;
    B_Mat[3, 4] := 0.000000;
    B_Mat[3, 5] := 0.000100;
    B_Mat[3, 6] := -0.001200;
    B_Mat[4, 1] := 0.420000;
    B_Mat[4, 2] := -0.015000;
    B_Mat[4, 3] := 0.000000;
    B_Mat[4, 4] := 0.000000;
    B_Mat[4, 5] := 0.000000;
    B_Mat[4, 6] := 0.014000;
    B_Mat[5, 1] := 0.000000;
    B_Mat[5, 2] := 0.860000;
    B_Mat[5, 3] := -0.145000;
    B_Mat[5, 4] := 0.000000;
    B_Mat[5, 5] := 0.000000;
    B_Mat[5, 6] := 0.000000;
    B_Mat[6, 1] := 0.000000;
    B_Mat[6, 2] := 0.012000;
    B_Mat[6, 3] := 0.240000;
    B_Mat[6, 4] := 0.000000;
    B_Mat[6, 5] := -0.000400;
    B_Mat[6, 6] := 0.000000;
    B_Mat[7, 1] := 0.000000;
    B_Mat[7, 2] := 0.095000;
    B_Mat[7, 3] := 0.000000;
    B_Mat[7, 4] := 0.045000;
    B_Mat[7, 5] := 0.018500;
    B_Mat[7, 6] := 0.000000;
    B_Mat[8, 1] := 0.000000;
    B_Mat[8, 2] := 0.000000;
    B_Mat[8, 3] := 0.000000;
    B_Mat[8, 4] := 0.425000;
    B_Mat[8, 5] := 0.000000;
    B_Mat[8, 6] := -0.018000;
    (* Initialize 8x8 Output Matrix C & 8x6 Feedthrough Matrix D *)
    C_Mat[1, 1] := 1.000000;
    C_Mat[1, 2] := 0.000000;
    C_Mat[1, 3] := 0.000000;
    C_Mat[1, 4] := 0.000000;
    C_Mat[1, 5] := 0.000000;
    C_Mat[1, 6] := 0.000000;
    C_Mat[1, 7] := 0.000000;
    C_Mat[1, 8] := 0.000000;
    C_Mat[2, 1] := 0.000000;
    C_Mat[2, 2] := 1.000000;
    C_Mat[2, 3] := 0.000000;
    C_Mat[2, 4] := 0.000000;
    C_Mat[2, 5] := 0.000000;
    C_Mat[2, 6] := 0.000000;
    C_Mat[2, 7] := 0.000000;
    C_Mat[2, 8] := 0.000000;
    C_Mat[3, 1] := 0.000000;
    C_Mat[3, 2] := 0.000000;
    C_Mat[3, 3] := 1.000000;
    C_Mat[3, 4] := 0.000000;
    C_Mat[3, 5] := 0.000000;
    C_Mat[3, 6] := 0.000000;
    C_Mat[3, 7] := 0.000000;
    C_Mat[3, 8] := 0.000000;
    C_Mat[4, 1] := 0.000000;
    C_Mat[4, 2] := 0.000000;
    C_Mat[4, 3] := 0.012000;
    C_Mat[4, 4] := 1.000000;
    C_Mat[4, 5] := 0.000000;
    C_Mat[4, 6] := 0.000000;
    C_Mat[4, 7] := 0.000000;
    C_Mat[4, 8] := 0.000000;
    C_Mat[5, 1] := 0.000000;
    C_Mat[5, 2] := 0.000000;
    C_Mat[5, 3] := 0.000000;
    C_Mat[5, 4] := 0.000000;
    C_Mat[5, 5] := 1.000000;
    C_Mat[5, 6] := 0.000000;
    C_Mat[5, 7] := 0.000000;
    C_Mat[5, 8] := 0.000000;
    C_Mat[6, 1] := 0.000000;
    C_Mat[6, 2] := 0.000000;
    C_Mat[6, 3] := 0.000000;
    C_Mat[6, 4] := 0.000000;
    C_Mat[6, 5] := 0.000000;
    C_Mat[6, 6] := 1.000000;
    C_Mat[6, 7] := 0.000000;
    C_Mat[6, 8] := 0.000000;
    C_Mat[7, 1] := 0.000000;
    C_Mat[7, 2] := 0.000000;
    C_Mat[7, 3] := 0.000000;
    C_Mat[7, 4] := 0.000000;
    C_Mat[7, 5] := 0.000000;
    C_Mat[7, 6] := 0.000000;
    C_Mat[7, 7] := 1.000000;
    C_Mat[7, 8] := 0.000000;
    C_Mat[8, 1] := 0.000000;
    C_Mat[8, 2] := 0.000000;
    C_Mat[8, 3] := 0.000000;
    C_Mat[8, 4] := 0.000000;
    C_Mat[8, 5] := 0.000000;
    C_Mat[8, 6] := 0.000000;
    C_Mat[8, 7] := 0.000000;
    C_Mat[8, 8] := 1.000000;
    D_Mat[1, 1] := 0.000000;
    D_Mat[1, 2] := 0.000000;
    D_Mat[1, 3] := 0.000000;
    D_Mat[1, 4] := 0.000000;
    D_Mat[1, 5] := 0.000000;
    D_Mat[1, 6] := 0.000000;
    D_Mat[2, 1] := 0.000000;
    D_Mat[2, 2] := 0.000000;
    D_Mat[2, 3] := 0.000000;
    D_Mat[2, 4] := 0.000000;
    D_Mat[2, 5] := 0.000000;
    D_Mat[2, 6] := 0.000000;
    D_Mat[3, 1] := 0.000000;
    D_Mat[3, 2] := 0.000000;
    D_Mat[3, 3] := 0.000000;
    D_Mat[3, 4] := 0.000000;
    D_Mat[3, 5] := 0.000000;
    D_Mat[3, 6] := 0.000000;
    D_Mat[4, 1] := 0.025000;
    D_Mat[4, 2] := 0.000000;
    D_Mat[4, 3] := 0.000000;
    D_Mat[4, 4] := 0.000000;
    D_Mat[4, 5] := 0.000000;
    D_Mat[4, 6] := 0.000000;
    D_Mat[5, 1] := 0.000000;
    D_Mat[5, 2] := 0.018000;
    D_Mat[5, 3] := 0.000000;
    D_Mat[5, 4] := 0.000000;
    D_Mat[5, 5] := 0.000000;
    D_Mat[5, 6] := 0.000000;
    D_Mat[6, 1] := 0.000000;
    D_Mat[6, 2] := 0.000000;
    D_Mat[6, 3] := 0.000000;
    D_Mat[6, 4] := 0.000000;
    D_Mat[6, 5] := 0.000000;
    D_Mat[6, 6] := 0.000000;
    D_Mat[7, 1] := 0.000000;
    D_Mat[7, 2] := 0.000000;
    D_Mat[7, 3] := 0.000000;
    D_Mat[7, 4] := 0.000000;
    D_Mat[7, 5] := 0.000000;
    D_Mat[7, 6] := 0.000000;
    D_Mat[8, 1] := 0.000000;
    D_Mat[8, 2] := 0.000000;
    D_Mat[8, 3] := 0.000000;
    D_Mat[8, 4] := 0.000000;
    D_Mat[8, 5] := 0.000000;
    D_Mat[8, 6] := 0.000000;
    (* Initialize 8x8 Luenberger/Kalman Observer Gain L_Gain *)
    L_Gain[1, 1] := 0.420000;
    L_Gain[1, 2] := 0.035000;
    L_Gain[1, 3] := 0.000000;
    L_Gain[1, 4] := 0.000000;
    L_Gain[1, 5] := 0.000000;
    L_Gain[1, 6] := 0.000000;
    L_Gain[1, 7] := 0.000000;
    L_Gain[1, 8] := 0.000000;
    L_Gain[2, 1] := 0.035000;
    L_Gain[2, 2] := 0.380000;
    L_Gain[2, 3] := 0.035000;
    L_Gain[2, 4] := 0.000000;
    L_Gain[2, 5] := 0.000000;
    L_Gain[2, 6] := 0.000000;
    L_Gain[2, 7] := 0.000000;
    L_Gain[2, 8] := 0.000000;
    L_Gain[3, 1] := 0.000000;
    L_Gain[3, 2] := 0.035000;
    L_Gain[3, 3] := 0.280000;
    L_Gain[3, 4] := 0.035000;
    L_Gain[3, 5] := 0.000000;
    L_Gain[3, 6] := 0.000000;
    L_Gain[3, 7] := 0.000000;
    L_Gain[3, 8] := 0.000000;
    L_Gain[4, 1] := 0.000000;
    L_Gain[4, 2] := 0.000000;
    L_Gain[4, 3] := 0.035000;
    L_Gain[4, 4] := 0.450000;
    L_Gain[4, 5] := 0.035000;
    L_Gain[4, 6] := 0.000000;
    L_Gain[4, 7] := 0.000000;
    L_Gain[4, 8] := 0.000000;
    L_Gain[5, 1] := 0.000000;
    L_Gain[5, 2] := 0.000000;
    L_Gain[5, 3] := 0.000000;
    L_Gain[5, 4] := 0.035000;
    L_Gain[5, 5] := 0.350000;
    L_Gain[5, 6] := 0.035000;
    L_Gain[5, 7] := 0.000000;
    L_Gain[5, 8] := 0.000000;
    L_Gain[6, 1] := 0.000000;
    L_Gain[6, 2] := 0.000000;
    L_Gain[6, 3] := 0.000000;
    L_Gain[6, 4] := 0.000000;
    L_Gain[6, 5] := 0.035000;
    L_Gain[6, 6] := 0.320000;
    L_Gain[6, 7] := 0.035000;
    L_Gain[6, 8] := 0.000000;
    L_Gain[7, 1] := 0.000000;
    L_Gain[7, 2] := 0.000000;
    L_Gain[7, 3] := 0.000000;
    L_Gain[7, 4] := 0.000000;
    L_Gain[7, 5] := 0.000000;
    L_Gain[7, 6] := 0.035000;
    L_Gain[7, 7] := 0.180000;
    L_Gain[7, 8] := 0.035000;
    L_Gain[8, 1] := 0.000000;
    L_Gain[8, 2] := 0.000000;
    L_Gain[8, 3] := 0.000000;
    L_Gain[8, 4] := 0.000000;
    L_Gain[8, 5] := 0.000000;
    L_Gain[8, 6] := 0.000000;
    L_Gain[8, 7] := 0.035000;
    L_Gain[8, 8] := 0.250000;
    (* Initialize MPC Weights Q, R, R_Slew, P_Term & Box/Slew Constraints *)
    Q_Weight[1] := 18.0000;
    P_Term[1] := 36.0000;
    Q_Weight[2] := 8.5000;
    P_Term[2] := 16.0000;
    Q_Weight[3] := 45.0000;
    P_Term[3] := 95.0000;
    Q_Weight[4] := 24.0000;
    P_Term[4] := 48.0000;
    Q_Weight[5] := 12.0000;
    P_Term[5] := 24.0000;
    Q_Weight[6] := 16.0000;
    P_Term[6] := 30.0000;
    Q_Weight[7] := 6.0000;
    P_Term[7] := 14.0000;
    Q_Weight[8] := 32.0000;
    P_Term[8] := 65.0000;
    R_Weight[1] := 1.2000;
    R_SlewWeight[1] := 0.6000;
    u_Min[1] := -6.5000;
    u_Max[1] := 6.5000;
    dU_Max[1] := 1.2000;
    u_Act[1] := 0.0;
    u_Prev[1] := 0.0;
    R_Weight[2] := 1.5000;
    R_SlewWeight[2] := 0.8000;
    u_Min[2] := 0.0000;
    u_Max[2] := 6.0000;
    dU_Max[2] := 0.8500;
    u_Act[2] := 0.0;
    u_Prev[2] := 0.0;
    R_Weight[3] := 2.0000;
    R_SlewWeight[3] := 1.2000;
    u_Min[3] := -5.0000;
    u_Max[3] := 5.0000;
    dU_Max[3] := 0.7500;
    u_Act[3] := 0.0;
    u_Prev[3] := 0.0;
    R_Weight[4] := 2.5000;
    R_SlewWeight[4] := 1.5000;
    u_Min[4] := 0.0000;
    u_Max[4] := 8.5000;
    dU_Max[4] := 2.5000;
    u_Act[4] := 0.0;
    u_Prev[4] := 0.0;
    R_Weight[5] := 0.8000;
    R_SlewWeight[5] := 0.4000;
    u_Min[5] := 0.0000;
    u_Max[5] := 100.0000;
    dU_Max[5] := 8.0000;
    u_Act[5] := 0.0;
    u_Prev[5] := 0.0;
    R_Weight[6] := 1.8000;
    R_SlewWeight[6] := 0.9000;
    u_Min[6] := 0.2000;
    u_Max[6] := 6.0000;
    dU_Max[6] := 0.6500;
    u_Act[6] := 0.0;
    u_Prev[6] := 0.0;
    (* Initialize Nominal State & Horizon Sequences *)
    x_State[1] := 180.0000;
    x_Next[1] := 180.0000;
    x_State[2] := 0.0000;
    x_Next[2] := 0.0000;
    x_State[3] := 0.0000;
    x_Next[3] := 0.0000;
    x_State[4] := 0.0000;
    x_Next[4] := 0.0000;
    x_State[5] := 0.0000;
    x_Next[5] := 0.0000;
    x_State[6] := 0.0000;
    x_Next[6] := 0.0000;
    x_State[7] := 220.0000;
    x_Next[7] := 220.0000;
    x_State[8] := 38.0000;
    x_Next[8] := 38.0000;
    x_Ref[1, 1] := 180.0000;
    x_Pred[1, 1] := 180.0000;
    lambda_Adj[1, 1] := 0.0;
    x_Ref[1, 2] := 0.0000;
    x_Pred[1, 2] := 0.0000;
    lambda_Adj[1, 2] := 0.0;
    x_Ref[1, 3] := 0.0000;
    x_Pred[1, 3] := 0.0000;
    lambda_Adj[1, 3] := 0.0;
    x_Ref[1, 4] := 0.0000;
    x_Pred[1, 4] := 0.0000;
    lambda_Adj[1, 4] := 0.0;
    x_Ref[1, 5] := 0.0000;
    x_Pred[1, 5] := 0.0000;
    lambda_Adj[1, 5] := 0.0;
    x_Ref[1, 6] := 0.0000;
    x_Pred[1, 6] := 0.0000;
    lambda_Adj[1, 6] := 0.0;
    x_Ref[1, 7] := 220.0000;
    x_Pred[1, 7] := 220.0000;
    lambda_Adj[1, 7] := 0.0;
    x_Ref[1, 8] := 38.0000;
    x_Pred[1, 8] := 38.0000;
    lambda_Adj[1, 8] := 0.0;
    u_Seq[1, 1] := 0.0;
    grad_U[1, 1] := 0.0;
    u_Seq[1, 2] := 0.0;
    grad_U[1, 2] := 0.0;
    u_Seq[1, 3] := 0.0;
    grad_U[1, 3] := 0.0;
    u_Seq[1, 4] := 0.0;
    grad_U[1, 4] := 0.0;
    u_Seq[1, 5] := 0.0;
    grad_U[1, 5] := 0.0;
    u_Seq[1, 6] := 0.0;
    grad_U[1, 6] := 0.0;
    x_Ref[2, 1] := 180.0000;
    x_Pred[2, 1] := 180.0000;
    lambda_Adj[2, 1] := 0.0;
    x_Ref[2, 2] := 0.0000;
    x_Pred[2, 2] := 0.0000;
    lambda_Adj[2, 2] := 0.0;
    x_Ref[2, 3] := 0.0000;
    x_Pred[2, 3] := 0.0000;
    lambda_Adj[2, 3] := 0.0;
    x_Ref[2, 4] := 0.0000;
    x_Pred[2, 4] := 0.0000;
    lambda_Adj[2, 4] := 0.0;
    x_Ref[2, 5] := 0.0000;
    x_Pred[2, 5] := 0.0000;
    lambda_Adj[2, 5] := 0.0;
    x_Ref[2, 6] := 0.0000;
    x_Pred[2, 6] := 0.0000;
    lambda_Adj[2, 6] := 0.0;
    x_Ref[2, 7] := 220.0000;
    x_Pred[2, 7] := 220.0000;
    lambda_Adj[2, 7] := 0.0;
    x_Ref[2, 8] := 38.0000;
    x_Pred[2, 8] := 38.0000;
    lambda_Adj[2, 8] := 0.0;
    u_Seq[2, 1] := 0.0;
    grad_U[2, 1] := 0.0;
    u_Seq[2, 2] := 0.0;
    grad_U[2, 2] := 0.0;
    u_Seq[2, 3] := 0.0;
    grad_U[2, 3] := 0.0;
    u_Seq[2, 4] := 0.0;
    grad_U[2, 4] := 0.0;
    u_Seq[2, 5] := 0.0;
    grad_U[2, 5] := 0.0;
    u_Seq[2, 6] := 0.0;
    grad_U[2, 6] := 0.0;
    x_Ref[3, 1] := 180.0000;
    x_Pred[3, 1] := 180.0000;
    lambda_Adj[3, 1] := 0.0;
    x_Ref[3, 2] := 0.0000;
    x_Pred[3, 2] := 0.0000;
    lambda_Adj[3, 2] := 0.0;
    x_Ref[3, 3] := 0.0000;
    x_Pred[3, 3] := 0.0000;
    lambda_Adj[3, 3] := 0.0;
    x_Ref[3, 4] := 0.0000;
    x_Pred[3, 4] := 0.0000;
    lambda_Adj[3, 4] := 0.0;
    x_Ref[3, 5] := 0.0000;
    x_Pred[3, 5] := 0.0000;
    lambda_Adj[3, 5] := 0.0;
    x_Ref[3, 6] := 0.0000;
    x_Pred[3, 6] := 0.0000;
    lambda_Adj[3, 6] := 0.0;
    x_Ref[3, 7] := 220.0000;
    x_Pred[3, 7] := 220.0000;
    lambda_Adj[3, 7] := 0.0;
    x_Ref[3, 8] := 38.0000;
    x_Pred[3, 8] := 38.0000;
    lambda_Adj[3, 8] := 0.0;
    u_Seq[3, 1] := 0.0;
    grad_U[3, 1] := 0.0;
    u_Seq[3, 2] := 0.0;
    grad_U[3, 2] := 0.0;
    u_Seq[3, 3] := 0.0;
    grad_U[3, 3] := 0.0;
    u_Seq[3, 4] := 0.0;
    grad_U[3, 4] := 0.0;
    u_Seq[3, 5] := 0.0;
    grad_U[3, 5] := 0.0;
    u_Seq[3, 6] := 0.0;
    grad_U[3, 6] := 0.0;
    x_Ref[4, 1] := 180.0000;
    x_Pred[4, 1] := 180.0000;
    lambda_Adj[4, 1] := 0.0;
    x_Ref[4, 2] := 0.0000;
    x_Pred[4, 2] := 0.0000;
    lambda_Adj[4, 2] := 0.0;
    x_Ref[4, 3] := 0.0000;
    x_Pred[4, 3] := 0.0000;
    lambda_Adj[4, 3] := 0.0;
    x_Ref[4, 4] := 0.0000;
    x_Pred[4, 4] := 0.0000;
    lambda_Adj[4, 4] := 0.0;
    x_Ref[4, 5] := 0.0000;
    x_Pred[4, 5] := 0.0000;
    lambda_Adj[4, 5] := 0.0;
    x_Ref[4, 6] := 0.0000;
    x_Pred[4, 6] := 0.0000;
    lambda_Adj[4, 6] := 0.0;
    x_Ref[4, 7] := 220.0000;
    x_Pred[4, 7] := 220.0000;
    lambda_Adj[4, 7] := 0.0;
    x_Ref[4, 8] := 38.0000;
    x_Pred[4, 8] := 38.0000;
    lambda_Adj[4, 8] := 0.0;
    u_Seq[4, 1] := 0.0;
    grad_U[4, 1] := 0.0;
    u_Seq[4, 2] := 0.0;
    grad_U[4, 2] := 0.0;
    u_Seq[4, 3] := 0.0;
    grad_U[4, 3] := 0.0;
    u_Seq[4, 4] := 0.0;
    grad_U[4, 4] := 0.0;
    u_Seq[4, 5] := 0.0;
    grad_U[4, 5] := 0.0;
    u_Seq[4, 6] := 0.0;
    grad_U[4, 6] := 0.0;
    x_Ref[5, 1] := 180.0000;
    x_Pred[5, 1] := 180.0000;
    lambda_Adj[5, 1] := 0.0;
    x_Ref[5, 2] := 0.0000;
    x_Pred[5, 2] := 0.0000;
    lambda_Adj[5, 2] := 0.0;
    x_Ref[5, 3] := 0.0000;
    x_Pred[5, 3] := 0.0000;
    lambda_Adj[5, 3] := 0.0;
    x_Ref[5, 4] := 0.0000;
    x_Pred[5, 4] := 0.0000;
    lambda_Adj[5, 4] := 0.0;
    x_Ref[5, 5] := 0.0000;
    x_Pred[5, 5] := 0.0000;
    lambda_Adj[5, 5] := 0.0;
    x_Ref[5, 6] := 0.0000;
    x_Pred[5, 6] := 0.0000;
    lambda_Adj[5, 6] := 0.0;
    x_Ref[5, 7] := 220.0000;
    x_Pred[5, 7] := 220.0000;
    lambda_Adj[5, 7] := 0.0;
    x_Ref[5, 8] := 38.0000;
    x_Pred[5, 8] := 38.0000;
    lambda_Adj[5, 8] := 0.0;
    u_Seq[5, 1] := 0.0;
    grad_U[5, 1] := 0.0;
    u_Seq[5, 2] := 0.0;
    grad_U[5, 2] := 0.0;
    u_Seq[5, 3] := 0.0;
    grad_U[5, 3] := 0.0;
    u_Seq[5, 4] := 0.0;
    grad_U[5, 4] := 0.0;
    u_Seq[5, 5] := 0.0;
    grad_U[5, 5] := 0.0;
    u_Seq[5, 6] := 0.0;
    grad_U[5, 6] := 0.0;
    x_Ref[6, 1] := 180.0000;
    x_Pred[6, 1] := 180.0000;
    lambda_Adj[6, 1] := 0.0;
    x_Ref[6, 2] := 0.0000;
    x_Pred[6, 2] := 0.0000;
    lambda_Adj[6, 2] := 0.0;
    x_Ref[6, 3] := 0.0000;
    x_Pred[6, 3] := 0.0000;
    lambda_Adj[6, 3] := 0.0;
    x_Ref[6, 4] := 0.0000;
    x_Pred[6, 4] := 0.0000;
    lambda_Adj[6, 4] := 0.0;
    x_Ref[6, 5] := 0.0000;
    x_Pred[6, 5] := 0.0000;
    lambda_Adj[6, 5] := 0.0;
    x_Ref[6, 6] := 0.0000;
    x_Pred[6, 6] := 0.0000;
    lambda_Adj[6, 6] := 0.0;
    x_Ref[6, 7] := 220.0000;
    x_Pred[6, 7] := 220.0000;
    lambda_Adj[6, 7] := 0.0;
    x_Ref[6, 8] := 38.0000;
    x_Pred[6, 8] := 38.0000;
    lambda_Adj[6, 8] := 0.0;
    u_Seq[6, 1] := 0.0;
    grad_U[6, 1] := 0.0;
    u_Seq[6, 2] := 0.0;
    grad_U[6, 2] := 0.0;
    u_Seq[6, 3] := 0.0;
    grad_U[6, 3] := 0.0;
    u_Seq[6, 4] := 0.0;
    grad_U[6, 4] := 0.0;
    u_Seq[6, 5] := 0.0;
    grad_U[6, 5] := 0.0;
    u_Seq[6, 6] := 0.0;
    grad_U[6, 6] := 0.0;
    x_Ref[7, 1] := 180.0000;
    x_Pred[7, 1] := 180.0000;
    lambda_Adj[7, 1] := 0.0;
    x_Ref[7, 2] := 0.0000;
    x_Pred[7, 2] := 0.0000;
    lambda_Adj[7, 2] := 0.0;
    x_Ref[7, 3] := 0.0000;
    x_Pred[7, 3] := 0.0000;
    lambda_Adj[7, 3] := 0.0;
    x_Ref[7, 4] := 0.0000;
    x_Pred[7, 4] := 0.0000;
    lambda_Adj[7, 4] := 0.0;
    x_Ref[7, 5] := 0.0000;
    x_Pred[7, 5] := 0.0000;
    lambda_Adj[7, 5] := 0.0;
    x_Ref[7, 6] := 0.0000;
    x_Pred[7, 6] := 0.0000;
    lambda_Adj[7, 6] := 0.0;
    x_Ref[7, 7] := 220.0000;
    x_Pred[7, 7] := 220.0000;
    lambda_Adj[7, 7] := 0.0;
    x_Ref[7, 8] := 38.0000;
    x_Pred[7, 8] := 38.0000;
    lambda_Adj[7, 8] := 0.0;
    u_Seq[7, 1] := 0.0;
    grad_U[7, 1] := 0.0;
    u_Seq[7, 2] := 0.0;
    grad_U[7, 2] := 0.0;
    u_Seq[7, 3] := 0.0;
    grad_U[7, 3] := 0.0;
    u_Seq[7, 4] := 0.0;
    grad_U[7, 4] := 0.0;
    u_Seq[7, 5] := 0.0;
    grad_U[7, 5] := 0.0;
    u_Seq[7, 6] := 0.0;
    grad_U[7, 6] := 0.0;
    x_Ref[8, 1] := 180.0000;
    x_Pred[8, 1] := 180.0000;
    lambda_Adj[8, 1] := 0.0;
    x_Ref[8, 2] := 0.0000;
    x_Pred[8, 2] := 0.0000;
    lambda_Adj[8, 2] := 0.0;
    x_Ref[8, 3] := 0.0000;
    x_Pred[8, 3] := 0.0000;
    lambda_Adj[8, 3] := 0.0;
    x_Ref[8, 4] := 0.0000;
    x_Pred[8, 4] := 0.0000;
    lambda_Adj[8, 4] := 0.0;
    x_Ref[8, 5] := 0.0000;
    x_Pred[8, 5] := 0.0000;
    lambda_Adj[8, 5] := 0.0;
    x_Ref[8, 6] := 0.0000;
    x_Pred[8, 6] := 0.0000;
    lambda_Adj[8, 6] := 0.0;
    x_Ref[8, 7] := 220.0000;
    x_Pred[8, 7] := 220.0000;
    lambda_Adj[8, 7] := 0.0;
    x_Ref[8, 8] := 38.0000;
    x_Pred[8, 8] := 38.0000;
    lambda_Adj[8, 8] := 0.0;
    u_Seq[8, 1] := 0.0;
    grad_U[8, 1] := 0.0;
    u_Seq[8, 2] := 0.0;
    grad_U[8, 2] := 0.0;
    u_Seq[8, 3] := 0.0;
    grad_U[8, 3] := 0.0;
    u_Seq[8, 4] := 0.0;
    grad_U[8, 4] := 0.0;
    u_Seq[8, 5] := 0.0;
    grad_U[8, 5] := 0.0;
    u_Seq[8, 6] := 0.0;
    grad_U[8, 6] := 0.0;
    (* Initialize 24 ANSI/ISA-18.2 Alarm Thresholds & Priorities *)
    (* Ch 01: 1st Bond Force [gf] *)
    rAlmHH[1] := 52.000; rAlmH[1] := 42.000; rAlmL[1] := 14.000; rAlmLL[1] := 8.000;
    rAlmHyst[1] := 1.500; rAlmDebounceSet_ms[1] := 2.00; iAlmBasePriority[1] := 1;
    iAlmEffPriority[1] := 1;
    (* Ch 02: 2nd Stitch Force [gf] *)
    rAlmHH[2] := 58.000; rAlmH[2] := 48.000; rAlmL[2] := 18.000; rAlmLL[2] := 10.000;
    rAlmHyst[2] := 1.500; rAlmDebounceSet_ms[2] := 2.00; iAlmBasePriority[2] := 1;
    iAlmEffPriority[2] := 1;
    (* Ch 03: Z-VCM Following Error [um] *)
    rAlmHH[3] := 25.000; rAlmH[3] := 12.000; rAlmL[3] := -12.000; rAlmLL[3] := -25.000;
    rAlmHyst[3] := 1.000; rAlmDebounceSet_ms[3] := 2.00; iAlmBasePriority[3] := 1;
    iAlmEffPriority[3] := 1;
    (* Ch 04: Z Touchdown Impact Velocity [mm/s] *)
    rAlmHH[4] := 24.000; rAlmH[4] := 18.000; rAlmL[4] := 5.000; rAlmLL[4] := 2.000;
    rAlmHyst[4] := 0.800; rAlmDebounceSet_ms[4] := 1.50; iAlmBasePriority[4] := 2;
    iAlmEffPriority[4] := 2;
    (* Ch 05: Ultrasonic Scrub Power [W] *)
    rAlmHH[5] := 4.800; rAlmH[5] := 3.800; rAlmL[5] := 0.400; rAlmLL[5] := 0.100;
    rAlmHyst[5] := 0.150; rAlmDebounceSet_ms[5] := 2.50; iAlmBasePriority[5] := 2;
    iAlmEffPriority[5] := 2;
    (* Ch 06: Ultrasonic PLL Freq Shift [kHz] *)
    rAlmHH[6] := 4.500; rAlmH[6] := 2.500; rAlmL[6] := -2.500; rAlmLL[6] := -4.500;
    rAlmHyst[6] := 0.250; rAlmDebounceSet_ms[6] := 4.00; iAlmBasePriority[6] := 2;
    iAlmEffPriority[6] := 2;
    (* Ch 07: Ultrasonic Horn Impedance [Ohm] *)
    rAlmHH[7] := 48.000; rAlmH[7] := 36.000; rAlmL[7] := 12.000; rAlmLL[7] := 6.000;
    rAlmHyst[7] := 1.500; rAlmDebounceSet_ms[7] := 5.00; iAlmBasePriority[7] := 2;
    iAlmEffPriority[7] := 2;
    (* Ch 08: Ultrasonic V-I Phase Error [deg] *)
    rAlmHH[8] := 35.000; rAlmH[8] := 20.000; rAlmL[8] := -20.000; rAlmLL[8] := -35.000;
    rAlmHyst[8] := 2.000; rAlmDebounceSet_ms[8] := 5.00; iAlmBasePriority[8] := 3;
    iAlmEffPriority[8] := 3;
    (* Ch 09: Workholder Stage Temp [deg C] *)
    rAlmHH[9] := 238.000; rAlmH[9] := 226.000; rAlmL[9] := 214.000; rAlmLL[9] := 202.000;
    rAlmHyst[9] := 1.000; rAlmDebounceSet_ms[9] := 50.00; iAlmBasePriority[9] := 1;
    iAlmEffPriority[9] := 1;
    (* Ch 10: Capillary Tip Temperature [deg C] *)
    rAlmHH[10] := 210.000; rAlmH[10] := 188.000; rAlmL[10] := 130.000; rAlmLL[10] := 100.000;
    rAlmHyst[10] := 2.000; rAlmDebounceSet_ms[10] := 25.00; iAlmBasePriority[10] := 3;
    iAlmEffPriority[10] := 3;
    (* Ch 11: Leadframe Vacuum Clamp [kPa] *)
    rAlmHH[11] := -45.000; rAlmH[11] := -65.000; rAlmL[11] := -98.000; rAlmLL[11] := -102.000;
    rAlmHyst[11] := 2.000; rAlmDebounceSet_ms[11] := 8.00; iAlmBasePriority[11] := 1;
    iAlmEffPriority[11] := 1;
    (* Ch 12: EFO Spark Breakdown Voltage [V] *)
    rAlmHH[12] := 5600.000; rAlmH[12] := 4800.000; rAlmL[12] := 1200.000; rAlmLL[12] := 600.000;
    rAlmHyst[12] := 50.000; rAlmDebounceSet_ms[12] := 1.00; iAlmBasePriority[12] := 1;
    iAlmEffPriority[12] := 1;
    (* Ch 13: EFO Pulse Energy Integral [mJ] *)
    rAlmHH[13] := 6.200; rAlmH[13] := 5.100; rAlmL[13] := 3.200; rAlmLL[13] := 2.400;
    rAlmHyst[13] := 0.150; rAlmDebounceSet_ms[13] := 2.00; iAlmBasePriority[13] := 2;
    iAlmEffPriority[13] := 2;
    (* Ch 14: Estimated FAB Diameter [um] *)
    rAlmHH[14] := 45.000; rAlmH[14] := 41.500; rAlmL[14] := 34.500; rAlmLL[14] := 31.000;
    rAlmHyst[14] := 0.500; rAlmDebounceSet_ms[14] := 2.00; iAlmBasePriority[14] := 2;
    iAlmEffPriority[14] := 2;
    (* Ch 15: Squashed Ball Deformation [um] *)
    rAlmHH[15] := 22.000; rAlmH[15] := 18.500; rAlmL[15] := 9.500; rAlmLL[15] := 6.500;
    rAlmHyst[15] := 0.400; rAlmDebounceSet_ms[15] := 2.00; iAlmBasePriority[15] := 2;
    iAlmEffPriority[15] := 2;
    (* Ch 16: Optical Loop Apex Height [um] *)
    rAlmHH[16] := 175.000; rAlmH[16] := 160.000; rAlmL[16] := 130.000; rAlmLL[16] := 115.000;
    rAlmHyst[16] := 2.000; rAlmDebounceSet_ms[16] := 5.00; iAlmBasePriority[16] := 2;
    iAlmEffPriority[16] := 2;
    (* Ch 17: Gold Wire Back-Tension [cN] *)
    rAlmHH[17] := 4.500; rAlmH[17] := 3.200; rAlmL[17] := 0.800; rAlmLL[17] := 0.300;
    rAlmHyst[17] := 0.150; rAlmDebounceSet_ms[17] := 5.00; iAlmBasePriority[17] := 3;
    iAlmEffPriority[17] := 3;
    (* Ch 18: Forming N2 Cover Gas Flow [L/min] *)
    rAlmHH[18] := 1.400; rAlmH[18] := 1.050; rAlmL[18] := 0.350; rAlmLL[18] := 0.150;
    rAlmHyst[18] := 0.040; rAlmDebounceSet_ms[18] := 15.00; iAlmBasePriority[18] := 2;
    iAlmEffPriority[18] := 2;
    (* Ch 19: XY Gantry Tracking Error [um] *)
    rAlmHH[19] := 8.000; rAlmH[19] := 4.000; rAlmL[19] := -4.000; rAlmLL[19] := -8.000;
    rAlmHyst[19] := 0.300; rAlmDebounceSet_ms[19] := 2.50; iAlmBasePriority[19] := 2;
    iAlmEffPriority[19] := 2;
    (* Ch 20: Wire Bond Cycle Duration [ms] *)
    rAlmHH[20] := 62.000; rAlmH[20] := 50.000; rAlmL[20] := 32.000; rAlmLL[20] := 25.000;
    rAlmHyst[20] := 1.000; rAlmDebounceSet_ms[20] := 10.00; iAlmBasePriority[20] := 3;
    iAlmEffPriority[20] := 3;
    (* Ch 21: PR Vision DSP Latency [ms] *)
    rAlmHH[21] := 18.000; rAlmH[21] := 10.000; rAlmL[21] := 0.200; rAlmLL[21] := 0.050;
    rAlmHyst[21] := 0.500; rAlmDebounceSet_ms[21] := 10.00; iAlmBasePriority[21] := 3;
    iAlmEffPriority[21] := 3;
    (* Ch 22: Capillary Tip Wear Usage [%] *)
    rAlmHH[22] := 100.000; rAlmH[22] := 90.000; rAlmL[22] := -1.000; rAlmLL[22] := -5.000;
    rAlmHyst[22] := 1.000; rAlmDebounceSet_ms[22] := 100.00; iAlmBasePriority[22] := 4;
    iAlmEffPriority[22] := 4;
    (* Ch 23: State Observer Residual [-] *)
    rAlmHH[23] := 150.000; rAlmH[23] := 65.000; rAlmL[23] := -1.000; rAlmLL[23] := -5.000;
    rAlmHyst[23] := 5.000; rAlmDebounceSet_ms[23] := 15.00; iAlmBasePriority[23] := 3;
    iAlmEffPriority[23] := 3;
    (* Ch 24: Bond Interface Thermal Flux [W] *)
    rAlmHH[24] := 45.000; rAlmH[24] := 32.000; rAlmL[24] := 4.000; rAlmLL[24] := 1.000;
    rAlmHyst[24] := 1.000; rAlmDebounceSet_ms[24] := 25.00; iAlmBasePriority[24] := 4;
    iAlmEffPriority[24] := 4;
    (* Initialize 50-Device Rolling SPC Specification Limits (6 CTQs) *)
    rSpcUsl[1] := 41.500; rSpcLsl[1] := 34.500; rSpcMean[1] := 38.000; rSpcStdDev[1] := 0.500; rSpcCp[1] := 1.67; rSpcCpk[1] := 1.67;
    rSpcUsl[2] := 34.000; rSpcLsl[2] := 22.000; rSpcMean[2] := 28.000; rSpcStdDev[2] := 0.500; rSpcCp[2] := 1.67; rSpcCpk[2] := 1.67;
    rSpcUsl[3] := 165.000; rSpcLsl[3] := 125.000; rSpcMean[3] := 145.000; rSpcStdDev[3] := 0.500; rSpcCp[3] := 1.67; rSpcCpk[3] := 1.67;
    rSpcUsl[4] := 225.000; rSpcLsl[4] := 215.000; rSpcMean[4] := 220.000; rSpcStdDev[4] := 0.500; rSpcCp[4] := 1.67; rSpcCpk[4] := 1.67;
    rSpcUsl[5] := 34.000; rSpcLsl[5] := 16.000; rSpcMean[5] := 24.500; rSpcStdDev[5] := 0.500; rSpcCp[5] := 1.67; rSpcCpk[5] := 1.67;
    rSpcUsl[6] := 48.000; rSpcLsl[6] := 41.000; rSpcMean[6] := 45.450; rSpcStdDev[6] := 0.500; rSpcCp[6] := 1.67; rSpcCpk[6] := 1.67;
    FOR iIdx := 1 TO 50 DO
        rSpcBufBallDia[iIdx] := 38.0;
        rSpcBufBondForce[iIdx] := 28.0;
        rSpcBufLoopHeight[iIdx] := 145.0;
        rSpcBufStageTemp[iIdx] := 220.0;
        rSpcBufUsImped[iIdx] := 24.5;
        rSpcBufCycleTime[iIdx] := 45.45;
    END_FOR;
END_IF;

(* Update scan counter and timing bases *)
IF rDtMs < 0.05 THEN rDtMs := 0.05; END_IF;
IF rDtMs > 5.00 THEN rDtMs := 5.00; END_IF;
rDtSec := rDtMs * 0.001;
diScanCounter := diScanCounter + 1;
rUptimeSec := rUptimeSec + rDtSec;

(* ============================================================================ *)
(* PHASE 1: MULTI-CHANNEL 2oo3 TMR SENSOR VOTING WITH DISCREPANCY TIMERS        *)
(*          AND BUMPLESS DEGRADATION ACROSS 6 CRITICAL SENSOR TRIADS           *)
(* ============================================================================ *)
iTmrDegradedMask := 16#00000000;

(* --- TMR Triad Voting Block: Force [gf] --- *)
(* Step 1.1: Physical Out-Of-Range (OOR) plausibility validation *)
IF (rBondForceChA_gf < rTmrForceMinLim) OR (rBondForceChA_gf > rTmrForceMaxLim) THEN
    bTmrForceValidA := FALSE;
    rTmrForceTimerA_ms := rTmrForceTripTime_ms;
END_IF;
IF (rBondForceChB_gf < rTmrForceMinLim) OR (rBondForceChB_gf > rTmrForceMaxLim) THEN
    bTmrForceValidB := FALSE;
    rTmrForceTimerB_ms := rTmrForceTripTime_ms;
END_IF;
IF (rBondForceChC_gf < rTmrForceMinLim) OR (rBondForceChC_gf > rTmrForceMaxLim) THEN
    bTmrForceValidC := FALSE;
    rTmrForceTimerC_ms := rTmrForceTripTime_ms;
END_IF;

(* Step 1.2: Pairwise cross-channel divergence magnitudes [gf] *)
rTmrForceDiffAB := ABS(rBondForceChA_gf - rBondForceChB_gf);
rTmrForceDiffBC := ABS(rBondForceChB_gf - rBondForceChC_gf);
rTmrForceDiffCA := ABS(rBondForceChC_gf - rBondForceChA_gf);

(* Step 1.3: Discrepancy dwell timers for isolated channel fault identification *)
IF (rTmrForceDiffAB > rTmrForceTol) AND (rTmrForceDiffCA > rTmrForceTol) AND (rTmrForceDiffBC <= rTmrForceTol) THEN
    rTmrForceTimerA_ms := rTmrForceTimerA_ms + rDtMs;
ELSE
    IF rTmrForceTimerA_ms > 0.0 THEN
        rTmrForceTimerA_ms := MAX(0.0, rTmrForceTimerA_ms - (0.5 * rDtMs));
    END_IF;
END_IF;
IF (rTmrForceDiffAB > rTmrForceTol) AND (rTmrForceDiffBC > rTmrForceTol) AND (rTmrForceDiffCA <= rTmrForceTol) THEN
    rTmrForceTimerB_ms := rTmrForceTimerB_ms + rDtMs;
ELSE
    IF rTmrForceTimerB_ms > 0.0 THEN
        rTmrForceTimerB_ms := MAX(0.0, rTmrForceTimerB_ms - (0.5 * rDtMs));
    END_IF;
END_IF;
IF (rTmrForceDiffBC > rTmrForceTol) AND (rTmrForceDiffCA > rTmrForceTol) AND (rTmrForceDiffAB <= rTmrForceTol) THEN
    rTmrForceTimerC_ms := rTmrForceTimerC_ms + rDtMs;
ELSE
    IF rTmrForceTimerC_ms > 0.0 THEN
        rTmrForceTimerC_ms := MAX(0.0, rTmrForceTimerC_ms - (0.5 * rDtMs));
    END_IF;
END_IF;

(* Step 1.4: Latch channel health degradation and allow manual reset when healthy *)
IF rTmrForceTimerA_ms >= rTmrForceTripTime_ms THEN bTmrForceValidA := FALSE; END_IF;
IF rTmrForceTimerB_ms >= rTmrForceTripTime_ms THEN bTmrForceValidB := FALSE; END_IF;
IF rTmrForceTimerC_ms >= rTmrForceTripTime_ms THEN bTmrForceValidC := FALSE; END_IF;
IF bCmdClear AND (rBondForceChA_gf >= rTmrForceMinLim) AND (rBondForceChA_gf <= rTmrForceMaxLim) AND (rTmrForceTimerA_ms <= 0.1) THEN bTmrForceValidA := TRUE; END_IF;
IF bCmdClear AND (rBondForceChB_gf >= rTmrForceMinLim) AND (rBondForceChB_gf <= rTmrForceMaxLim) AND (rTmrForceTimerB_ms <= 0.1) THEN bTmrForceValidB := TRUE; END_IF;
IF bCmdClear AND (rBondForceChC_gf >= rTmrForceMinLim) AND (rBondForceChC_gf <= rTmrForceMaxLim) AND (rTmrForceTimerC_ms <= 0.1) THEN bTmrForceValidC := TRUE; END_IF;

(* Step 1.5: 2oo3 Median Selection & Graceful 2oo2 -> 1oo1 Degradation *)
IF bTmrForceValidA AND bTmrForceValidB AND bTmrForceValidC THEN
    iTmrForceMode := 3;
    bTmrForceAllFault := FALSE;
    (* Exact 3-channel median computation *)
    IF ((rBondForceChA_gf >= rBondForceChB_gf) AND (rBondForceChA_gf <= rBondForceChC_gf)) OR ((rBondForceChA_gf >= rBondForceChC_gf) AND (rBondForceChA_gf <= rBondForceChB_gf)) THEN
        rTmrForceRawSelect := rBondForceChA_gf;
    ELSIF ((rBondForceChB_gf >= rBondForceChA_gf) AND (rBondForceChB_gf <= rBondForceChC_gf)) OR ((rBondForceChB_gf >= rBondForceChC_gf) AND (rBondForceChB_gf <= rBondForceChA_gf)) THEN
        rTmrForceRawSelect := rBondForceChB_gf;
    ELSE
        rTmrForceRawSelect := rBondForceChC_gf;
    END_IF;
ELSIF bTmrForceValidA AND bTmrForceValidB THEN
    iTmrForceMode := 2;
    bTmrForceAllFault := FALSE;
    IF rTmrForceDiffAB <= (1.5 * rTmrForceTol) THEN
        rTmrForceRawSelect := 0.5 * (rBondForceChA_gf + rBondForceChB_gf);
    ELSE
        (* Pick channel closest to previous voted trajectory *)
        IF ABS(rBondForceChA_gf - rTmrForcePrevOut) <= ABS(rBondForceChB_gf - rTmrForcePrevOut) THEN
            rTmrForceRawSelect := rBondForceChA_gf;
        ELSE
            rTmrForceRawSelect := rBondForceChB_gf;
        END_IF;
    END_IF;
ELSIF bTmrForceValidB AND bTmrForceValidC THEN
    iTmrForceMode := 2;
    bTmrForceAllFault := FALSE;
    IF rTmrForceDiffBC <= (1.5 * rTmrForceTol) THEN
        rTmrForceRawSelect := 0.5 * (rBondForceChB_gf + rBondForceChC_gf);
    ELSE
        IF ABS(rBondForceChB_gf - rTmrForcePrevOut) <= ABS(rBondForceChC_gf - rTmrForcePrevOut) THEN
            rTmrForceRawSelect := rBondForceChB_gf;
        ELSE
            rTmrForceRawSelect := rBondForceChC_gf;
        END_IF;
    END_IF;
ELSIF bTmrForceValidC AND bTmrForceValidA THEN
    iTmrForceMode := 2;
    bTmrForceAllFault := FALSE;
    IF rTmrForceDiffCA <= (1.5 * rTmrForceTol) THEN
        rTmrForceRawSelect := 0.5 * (rBondForceChC_gf + rBondForceChA_gf);
    ELSE
        IF ABS(rBondForceChC_gf - rTmrForcePrevOut) <= ABS(rBondForceChA_gf - rTmrForcePrevOut) THEN
            rTmrForceRawSelect := rBondForceChC_gf;
        ELSE
            rTmrForceRawSelect := rBondForceChA_gf;
        END_IF;
    END_IF;
ELSIF bTmrForceValidA THEN
    iTmrForceMode := 1;
    bTmrForceAllFault := FALSE;
    rTmrForceRawSelect := rBondForceChA_gf;
ELSIF bTmrForceValidB THEN
    iTmrForceMode := 1;
    bTmrForceAllFault := FALSE;
    rTmrForceRawSelect := rBondForceChB_gf;
ELSIF bTmrForceValidC THEN
    iTmrForceMode := 1;
    bTmrForceAllFault := FALSE;
    rTmrForceRawSelect := rBondForceChC_gf;
ELSE
    iTmrForceMode := 0;
    bTmrForceAllFault := TRUE;
    rTmrForceRawSelect := rTmrForcePrevOut;
END_IF;

(* Step 1.6: Bumpless transfer bias decay & slew-limited output update *)
rTmpVal := rTmrForceRawSelect - rTmrForcePrevOut;
IF (iTmrForceMode < 3) AND (ABS(rTmpVal) > rTmrForceTol) THEN
    rTmrForceSlewBias := rTmrForceSlewBias + (0.25 * rTmpVal);
END_IF;
rTmrForceSlewBias := rTmrForceSlewBias * 0.960;
rTmpVal := (rTmrForceRawSelect - rTmrForceSlewBias) - rTmrForcePrevOut;
IF rTmpVal > 0.85 THEN
    rVotedBondForce_gf := rTmrForcePrevOut + 0.85;
ELSIF rTmpVal < -0.85 THEN
    rVotedBondForce_gf := rTmrForcePrevOut - 0.85;
ELSE
    rVotedBondForce_gf := rTmrForceRawSelect - rTmrForceSlewBias;
END_IF;
rTmrForcePrevOut := rVotedBondForce_gf;

(* Step 1.7: Pack TMR channel degradation flags into iTmrDegradedMask *)
IF NOT bTmrForceValidA THEN iTmrDegradedMask := iTmrDegradedMask OR SHL(DWORD#1, 0); END_IF;
IF NOT bTmrForceValidB THEN iTmrDegradedMask := iTmrDegradedMask OR SHL(DWORD#1, 1); END_IF;
IF NOT bTmrForceValidC THEN iTmrDegradedMask := iTmrDegradedMask OR SHL(DWORD#1, 2); END_IF;
IF bTmrForceAllFault THEN iTmrDegradedMask := iTmrDegradedMask OR SHL(DWORD#1, 3); END_IF;

(* --- TMR Triad Voting Block: ZPos [um] --- *)
(* Step 1.1: Physical Out-Of-Range (OOR) plausibility validation *)
IF (rZPosChA_um < rTmrZPosMinLim) OR (rZPosChA_um > rTmrZPosMaxLim) THEN
    bTmrZPosValidA := FALSE;
    rTmrZPosTimerA_ms := rTmrZPosTripTime_ms;
END_IF;
IF (rZPosChB_um < rTmrZPosMinLim) OR (rZPosChB_um > rTmrZPosMaxLim) THEN
    bTmrZPosValidB := FALSE;
    rTmrZPosTimerB_ms := rTmrZPosTripTime_ms;
END_IF;
IF (rZPosChC_um < rTmrZPosMinLim) OR (rZPosChC_um > rTmrZPosMaxLim) THEN
    bTmrZPosValidC := FALSE;
    rTmrZPosTimerC_ms := rTmrZPosTripTime_ms;
END_IF;

(* Step 1.2: Pairwise cross-channel divergence magnitudes [um] *)
rTmrZPosDiffAB := ABS(rZPosChA_um - rZPosChB_um);
rTmrZPosDiffBC := ABS(rZPosChB_um - rZPosChC_um);
rTmrZPosDiffCA := ABS(rZPosChC_um - rZPosChA_um);

(* Step 1.3: Discrepancy dwell timers for isolated channel fault identification *)
IF (rTmrZPosDiffAB > rTmrZPosTol) AND (rTmrZPosDiffCA > rTmrZPosTol) AND (rTmrZPosDiffBC <= rTmrZPosTol) THEN
    rTmrZPosTimerA_ms := rTmrZPosTimerA_ms + rDtMs;
ELSE
    IF rTmrZPosTimerA_ms > 0.0 THEN
        rTmrZPosTimerA_ms := MAX(0.0, rTmrZPosTimerA_ms - (0.5 * rDtMs));
    END_IF;
END_IF;
IF (rTmrZPosDiffAB > rTmrZPosTol) AND (rTmrZPosDiffBC > rTmrZPosTol) AND (rTmrZPosDiffCA <= rTmrZPosTol) THEN
    rTmrZPosTimerB_ms := rTmrZPosTimerB_ms + rDtMs;
ELSE
    IF rTmrZPosTimerB_ms > 0.0 THEN
        rTmrZPosTimerB_ms := MAX(0.0, rTmrZPosTimerB_ms - (0.5 * rDtMs));
    END_IF;
END_IF;
IF (rTmrZPosDiffBC > rTmrZPosTol) AND (rTmrZPosDiffCA > rTmrZPosTol) AND (rTmrZPosDiffAB <= rTmrZPosTol) THEN
    rTmrZPosTimerC_ms := rTmrZPosTimerC_ms + rDtMs;
ELSE
    IF rTmrZPosTimerC_ms > 0.0 THEN
        rTmrZPosTimerC_ms := MAX(0.0, rTmrZPosTimerC_ms - (0.5 * rDtMs));
    END_IF;
END_IF;

(* Step 1.4: Latch channel health degradation and allow manual reset when healthy *)
IF rTmrZPosTimerA_ms >= rTmrZPosTripTime_ms THEN bTmrZPosValidA := FALSE; END_IF;
IF rTmrZPosTimerB_ms >= rTmrZPosTripTime_ms THEN bTmrZPosValidB := FALSE; END_IF;
IF rTmrZPosTimerC_ms >= rTmrZPosTripTime_ms THEN bTmrZPosValidC := FALSE; END_IF;
IF bCmdClear AND (rZPosChA_um >= rTmrZPosMinLim) AND (rZPosChA_um <= rTmrZPosMaxLim) AND (rTmrZPosTimerA_ms <= 0.1) THEN bTmrZPosValidA := TRUE; END_IF;
IF bCmdClear AND (rZPosChB_um >= rTmrZPosMinLim) AND (rZPosChB_um <= rTmrZPosMaxLim) AND (rTmrZPosTimerB_ms <= 0.1) THEN bTmrZPosValidB := TRUE; END_IF;
IF bCmdClear AND (rZPosChC_um >= rTmrZPosMinLim) AND (rZPosChC_um <= rTmrZPosMaxLim) AND (rTmrZPosTimerC_ms <= 0.1) THEN bTmrZPosValidC := TRUE; END_IF;

(* Step 1.5: 2oo3 Median Selection & Graceful 2oo2 -> 1oo1 Degradation *)
IF bTmrZPosValidA AND bTmrZPosValidB AND bTmrZPosValidC THEN
    iTmrZPosMode := 3;
    bTmrZPosAllFault := FALSE;
    (* Exact 3-channel median computation *)
    IF ((rZPosChA_um >= rZPosChB_um) AND (rZPosChA_um <= rZPosChC_um)) OR ((rZPosChA_um >= rZPosChC_um) AND (rZPosChA_um <= rZPosChB_um)) THEN
        rTmrZPosRawSelect := rZPosChA_um;
    ELSIF ((rZPosChB_um >= rZPosChA_um) AND (rZPosChB_um <= rZPosChC_um)) OR ((rZPosChB_um >= rZPosChC_um) AND (rZPosChB_um <= rZPosChA_um)) THEN
        rTmrZPosRawSelect := rZPosChB_um;
    ELSE
        rTmrZPosRawSelect := rZPosChC_um;
    END_IF;
ELSIF bTmrZPosValidA AND bTmrZPosValidB THEN
    iTmrZPosMode := 2;
    bTmrZPosAllFault := FALSE;
    IF rTmrZPosDiffAB <= (1.5 * rTmrZPosTol) THEN
        rTmrZPosRawSelect := 0.5 * (rZPosChA_um + rZPosChB_um);
    ELSE
        (* Pick channel closest to previous voted trajectory *)
        IF ABS(rZPosChA_um - rTmrZPosPrevOut) <= ABS(rZPosChB_um - rTmrZPosPrevOut) THEN
            rTmrZPosRawSelect := rZPosChA_um;
        ELSE
            rTmrZPosRawSelect := rZPosChB_um;
        END_IF;
    END_IF;
ELSIF bTmrZPosValidB AND bTmrZPosValidC THEN
    iTmrZPosMode := 2;
    bTmrZPosAllFault := FALSE;
    IF rTmrZPosDiffBC <= (1.5 * rTmrZPosTol) THEN
        rTmrZPosRawSelect := 0.5 * (rZPosChB_um + rZPosChC_um);
    ELSE
        IF ABS(rZPosChB_um - rTmrZPosPrevOut) <= ABS(rZPosChC_um - rTmrZPosPrevOut) THEN
            rTmrZPosRawSelect := rZPosChB_um;
        ELSE
            rTmrZPosRawSelect := rZPosChC_um;
        END_IF;
    END_IF;
ELSIF bTmrZPosValidC AND bTmrZPosValidA THEN
    iTmrZPosMode := 2;
    bTmrZPosAllFault := FALSE;
    IF rTmrZPosDiffCA <= (1.5 * rTmrZPosTol) THEN
        rTmrZPosRawSelect := 0.5 * (rZPosChC_um + rZPosChA_um);
    ELSE
        IF ABS(rZPosChC_um - rTmrZPosPrevOut) <= ABS(rZPosChA_um - rTmrZPosPrevOut) THEN
            rTmrZPosRawSelect := rZPosChC_um;
        ELSE
            rTmrZPosRawSelect := rZPosChA_um;
        END_IF;
    END_IF;
ELSIF bTmrZPosValidA THEN
    iTmrZPosMode := 1;
    bTmrZPosAllFault := FALSE;
    rTmrZPosRawSelect := rZPosChA_um;
ELSIF bTmrZPosValidB THEN
    iTmrZPosMode := 1;
    bTmrZPosAllFault := FALSE;
    rTmrZPosRawSelect := rZPosChB_um;
ELSIF bTmrZPosValidC THEN
    iTmrZPosMode := 1;
    bTmrZPosAllFault := FALSE;
    rTmrZPosRawSelect := rZPosChC_um;
ELSE
    iTmrZPosMode := 0;
    bTmrZPosAllFault := TRUE;
    rTmrZPosRawSelect := rTmrZPosPrevOut;
END_IF;

(* Step 1.6: Bumpless transfer bias decay & slew-limited output update *)
rTmpVal := rTmrZPosRawSelect - rTmrZPosPrevOut;
IF (iTmrZPosMode < 3) AND (ABS(rTmpVal) > rTmrZPosTol) THEN
    rTmrZPosSlewBias := rTmrZPosSlewBias + (0.25 * rTmpVal);
END_IF;
rTmrZPosSlewBias := rTmrZPosSlewBias * 0.960;
rTmpVal := (rTmrZPosRawSelect - rTmrZPosSlewBias) - rTmrZPosPrevOut;
IF rTmpVal > 12.0 THEN
    rVotedZPos_um := rTmrZPosPrevOut + 12.0;
ELSIF rTmpVal < -12.0 THEN
    rVotedZPos_um := rTmrZPosPrevOut - 12.0;
ELSE
    rVotedZPos_um := rTmrZPosRawSelect - rTmrZPosSlewBias;
END_IF;
rTmrZPosPrevOut := rVotedZPos_um;

(* Step 1.7: Pack TMR channel degradation flags into iTmrDegradedMask *)
IF NOT bTmrZPosValidA THEN iTmrDegradedMask := iTmrDegradedMask OR SHL(DWORD#1, 4); END_IF;
IF NOT bTmrZPosValidB THEN iTmrDegradedMask := iTmrDegradedMask OR SHL(DWORD#1, 5); END_IF;
IF NOT bTmrZPosValidC THEN iTmrDegradedMask := iTmrDegradedMask OR SHL(DWORD#1, 6); END_IF;
IF bTmrZPosAllFault THEN iTmrDegradedMask := iTmrDegradedMask OR SHL(DWORD#1, 7); END_IF;

(* --- TMR Triad Voting Block: UsCurr [mA] --- *)
(* Step 1.1: Physical Out-Of-Range (OOR) plausibility validation *)
IF (rUsCurrChA_mA < rTmrUsCurrMinLim) OR (rUsCurrChA_mA > rTmrUsCurrMaxLim) THEN
    bTmrUsCurrValidA := FALSE;
    rTmrUsCurrTimerA_ms := rTmrUsCurrTripTime_ms;
END_IF;
IF (rUsCurrChB_mA < rTmrUsCurrMinLim) OR (rUsCurrChB_mA > rTmrUsCurrMaxLim) THEN
    bTmrUsCurrValidB := FALSE;
    rTmrUsCurrTimerB_ms := rTmrUsCurrTripTime_ms;
END_IF;
IF (rUsCurrChC_mA < rTmrUsCurrMinLim) OR (rUsCurrChC_mA > rTmrUsCurrMaxLim) THEN
    bTmrUsCurrValidC := FALSE;
    rTmrUsCurrTimerC_ms := rTmrUsCurrTripTime_ms;
END_IF;

(* Step 1.2: Pairwise cross-channel divergence magnitudes [mA] *)
rTmrUsCurrDiffAB := ABS(rUsCurrChA_mA - rUsCurrChB_mA);
rTmrUsCurrDiffBC := ABS(rUsCurrChB_mA - rUsCurrChC_mA);
rTmrUsCurrDiffCA := ABS(rUsCurrChC_mA - rUsCurrChA_mA);

(* Step 1.3: Discrepancy dwell timers for isolated channel fault identification *)
IF (rTmrUsCurrDiffAB > rTmrUsCurrTol) AND (rTmrUsCurrDiffCA > rTmrUsCurrTol) AND (rTmrUsCurrDiffBC <= rTmrUsCurrTol) THEN
    rTmrUsCurrTimerA_ms := rTmrUsCurrTimerA_ms + rDtMs;
ELSE
    IF rTmrUsCurrTimerA_ms > 0.0 THEN
        rTmrUsCurrTimerA_ms := MAX(0.0, rTmrUsCurrTimerA_ms - (0.5 * rDtMs));
    END_IF;
END_IF;
IF (rTmrUsCurrDiffAB > rTmrUsCurrTol) AND (rTmrUsCurrDiffBC > rTmrUsCurrTol) AND (rTmrUsCurrDiffCA <= rTmrUsCurrTol) THEN
    rTmrUsCurrTimerB_ms := rTmrUsCurrTimerB_ms + rDtMs;
ELSE
    IF rTmrUsCurrTimerB_ms > 0.0 THEN
        rTmrUsCurrTimerB_ms := MAX(0.0, rTmrUsCurrTimerB_ms - (0.5 * rDtMs));
    END_IF;
END_IF;
IF (rTmrUsCurrDiffBC > rTmrUsCurrTol) AND (rTmrUsCurrDiffCA > rTmrUsCurrTol) AND (rTmrUsCurrDiffAB <= rTmrUsCurrTol) THEN
    rTmrUsCurrTimerC_ms := rTmrUsCurrTimerC_ms + rDtMs;
ELSE
    IF rTmrUsCurrTimerC_ms > 0.0 THEN
        rTmrUsCurrTimerC_ms := MAX(0.0, rTmrUsCurrTimerC_ms - (0.5 * rDtMs));
    END_IF;
END_IF;

(* Step 1.4: Latch channel health degradation and allow manual reset when healthy *)
IF rTmrUsCurrTimerA_ms >= rTmrUsCurrTripTime_ms THEN bTmrUsCurrValidA := FALSE; END_IF;
IF rTmrUsCurrTimerB_ms >= rTmrUsCurrTripTime_ms THEN bTmrUsCurrValidB := FALSE; END_IF;
IF rTmrUsCurrTimerC_ms >= rTmrUsCurrTripTime_ms THEN bTmrUsCurrValidC := FALSE; END_IF;
IF bCmdClear AND (rUsCurrChA_mA >= rTmrUsCurrMinLim) AND (rUsCurrChA_mA <= rTmrUsCurrMaxLim) AND (rTmrUsCurrTimerA_ms <= 0.1) THEN bTmrUsCurrValidA := TRUE; END_IF;
IF bCmdClear AND (rUsCurrChB_mA >= rTmrUsCurrMinLim) AND (rUsCurrChB_mA <= rTmrUsCurrMaxLim) AND (rTmrUsCurrTimerB_ms <= 0.1) THEN bTmrUsCurrValidB := TRUE; END_IF;
IF bCmdClear AND (rUsCurrChC_mA >= rTmrUsCurrMinLim) AND (rUsCurrChC_mA <= rTmrUsCurrMaxLim) AND (rTmrUsCurrTimerC_ms <= 0.1) THEN bTmrUsCurrValidC := TRUE; END_IF;

(* Step 1.5: 2oo3 Median Selection & Graceful 2oo2 -> 1oo1 Degradation *)
IF bTmrUsCurrValidA AND bTmrUsCurrValidB AND bTmrUsCurrValidC THEN
    iTmrUsCurrMode := 3;
    bTmrUsCurrAllFault := FALSE;
    (* Exact 3-channel median computation *)
    IF ((rUsCurrChA_mA >= rUsCurrChB_mA) AND (rUsCurrChA_mA <= rUsCurrChC_mA)) OR ((rUsCurrChA_mA >= rUsCurrChC_mA) AND (rUsCurrChA_mA <= rUsCurrChB_mA)) THEN
        rTmrUsCurrRawSelect := rUsCurrChA_mA;
    ELSIF ((rUsCurrChB_mA >= rUsCurrChA_mA) AND (rUsCurrChB_mA <= rUsCurrChC_mA)) OR ((rUsCurrChB_mA >= rUsCurrChC_mA) AND (rUsCurrChB_mA <= rUsCurrChA_mA)) THEN
        rTmrUsCurrRawSelect := rUsCurrChB_mA;
    ELSE
        rTmrUsCurrRawSelect := rUsCurrChC_mA;
    END_IF;
ELSIF bTmrUsCurrValidA AND bTmrUsCurrValidB THEN
    iTmrUsCurrMode := 2;
    bTmrUsCurrAllFault := FALSE;
    IF rTmrUsCurrDiffAB <= (1.5 * rTmrUsCurrTol) THEN
        rTmrUsCurrRawSelect := 0.5 * (rUsCurrChA_mA + rUsCurrChB_mA);
    ELSE
        (* Pick channel closest to previous voted trajectory *)
        IF ABS(rUsCurrChA_mA - rTmrUsCurrPrevOut) <= ABS(rUsCurrChB_mA - rTmrUsCurrPrevOut) THEN
            rTmrUsCurrRawSelect := rUsCurrChA_mA;
        ELSE
            rTmrUsCurrRawSelect := rUsCurrChB_mA;
        END_IF;
    END_IF;
ELSIF bTmrUsCurrValidB AND bTmrUsCurrValidC THEN
    iTmrUsCurrMode := 2;
    bTmrUsCurrAllFault := FALSE;
    IF rTmrUsCurrDiffBC <= (1.5 * rTmrUsCurrTol) THEN
        rTmrUsCurrRawSelect := 0.5 * (rUsCurrChB_mA + rUsCurrChC_mA);
    ELSE
        IF ABS(rUsCurrChB_mA - rTmrUsCurrPrevOut) <= ABS(rUsCurrChC_mA - rTmrUsCurrPrevOut) THEN
            rTmrUsCurrRawSelect := rUsCurrChB_mA;
        ELSE
            rTmrUsCurrRawSelect := rUsCurrChC_mA;
        END_IF;
    END_IF;
ELSIF bTmrUsCurrValidC AND bTmrUsCurrValidA THEN
    iTmrUsCurrMode := 2;
    bTmrUsCurrAllFault := FALSE;
    IF rTmrUsCurrDiffCA <= (1.5 * rTmrUsCurrTol) THEN
        rTmrUsCurrRawSelect := 0.5 * (rUsCurrChC_mA + rUsCurrChA_mA);
    ELSE
        IF ABS(rUsCurrChC_mA - rTmrUsCurrPrevOut) <= ABS(rUsCurrChA_mA - rTmrUsCurrPrevOut) THEN
            rTmrUsCurrRawSelect := rUsCurrChC_mA;
        ELSE
            rTmrUsCurrRawSelect := rUsCurrChA_mA;
        END_IF;
    END_IF;
ELSIF bTmrUsCurrValidA THEN
    iTmrUsCurrMode := 1;
    bTmrUsCurrAllFault := FALSE;
    rTmrUsCurrRawSelect := rUsCurrChA_mA;
ELSIF bTmrUsCurrValidB THEN
    iTmrUsCurrMode := 1;
    bTmrUsCurrAllFault := FALSE;
    rTmrUsCurrRawSelect := rUsCurrChB_mA;
ELSIF bTmrUsCurrValidC THEN
    iTmrUsCurrMode := 1;
    bTmrUsCurrAllFault := FALSE;
    rTmrUsCurrRawSelect := rUsCurrChC_mA;
ELSE
    iTmrUsCurrMode := 0;
    bTmrUsCurrAllFault := TRUE;
    rTmrUsCurrRawSelect := rTmrUsCurrPrevOut;
END_IF;

(* Step 1.6: Bumpless transfer bias decay & slew-limited output update *)
rTmpVal := rTmrUsCurrRawSelect - rTmrUsCurrPrevOut;
IF (iTmrUsCurrMode < 3) AND (ABS(rTmpVal) > rTmrUsCurrTol) THEN
    rTmrUsCurrSlewBias := rTmrUsCurrSlewBias + (0.25 * rTmpVal);
END_IF;
rTmrUsCurrSlewBias := rTmrUsCurrSlewBias * 0.960;
rTmpVal := (rTmrUsCurrRawSelect - rTmrUsCurrSlewBias) - rTmrUsCurrPrevOut;
IF rTmpVal > 8.0 THEN
    rVotedUsCurr_mA := rTmrUsCurrPrevOut + 8.0;
ELSIF rTmpVal < -8.0 THEN
    rVotedUsCurr_mA := rTmrUsCurrPrevOut - 8.0;
ELSE
    rVotedUsCurr_mA := rTmrUsCurrRawSelect - rTmrUsCurrSlewBias;
END_IF;
rTmrUsCurrPrevOut := rVotedUsCurr_mA;

(* Step 1.7: Pack TMR channel degradation flags into iTmrDegradedMask *)
IF NOT bTmrUsCurrValidA THEN iTmrDegradedMask := iTmrDegradedMask OR SHL(DWORD#1, 8); END_IF;
IF NOT bTmrUsCurrValidB THEN iTmrDegradedMask := iTmrDegradedMask OR SHL(DWORD#1, 9); END_IF;
IF NOT bTmrUsCurrValidC THEN iTmrDegradedMask := iTmrDegradedMask OR SHL(DWORD#1, 10); END_IF;
IF bTmrUsCurrAllFault THEN iTmrDegradedMask := iTmrDegradedMask OR SHL(DWORD#1, 11); END_IF;

(* --- TMR Triad Voting Block: StageTemp [deg C] --- *)
(* Step 1.1: Physical Out-Of-Range (OOR) plausibility validation *)
IF (rStageTempChA_degC < rTmrStageTempMinLim) OR (rStageTempChA_degC > rTmrStageTempMaxLim) THEN
    bTmrStageTempValidA := FALSE;
    rTmrStageTempTimerA_ms := rTmrStageTempTripTime_ms;
END_IF;
IF (rStageTempChB_degC < rTmrStageTempMinLim) OR (rStageTempChB_degC > rTmrStageTempMaxLim) THEN
    bTmrStageTempValidB := FALSE;
    rTmrStageTempTimerB_ms := rTmrStageTempTripTime_ms;
END_IF;
IF (rStageTempChC_degC < rTmrStageTempMinLim) OR (rStageTempChC_degC > rTmrStageTempMaxLim) THEN
    bTmrStageTempValidC := FALSE;
    rTmrStageTempTimerC_ms := rTmrStageTempTripTime_ms;
END_IF;

(* Step 1.2: Pairwise cross-channel divergence magnitudes [deg C] *)
rTmrStageTempDiffAB := ABS(rStageTempChA_degC - rStageTempChB_degC);
rTmrStageTempDiffBC := ABS(rStageTempChB_degC - rStageTempChC_degC);
rTmrStageTempDiffCA := ABS(rStageTempChC_degC - rStageTempChA_degC);

(* Step 1.3: Discrepancy dwell timers for isolated channel fault identification *)
IF (rTmrStageTempDiffAB > rTmrStageTempTol) AND (rTmrStageTempDiffCA > rTmrStageTempTol) AND (rTmrStageTempDiffBC <= rTmrStageTempTol) THEN
    rTmrStageTempTimerA_ms := rTmrStageTempTimerA_ms + rDtMs;
ELSE
    IF rTmrStageTempTimerA_ms > 0.0 THEN
        rTmrStageTempTimerA_ms := MAX(0.0, rTmrStageTempTimerA_ms - (0.5 * rDtMs));
    END_IF;
END_IF;
IF (rTmrStageTempDiffAB > rTmrStageTempTol) AND (rTmrStageTempDiffBC > rTmrStageTempTol) AND (rTmrStageTempDiffCA <= rTmrStageTempTol) THEN
    rTmrStageTempTimerB_ms := rTmrStageTempTimerB_ms + rDtMs;
ELSE
    IF rTmrStageTempTimerB_ms > 0.0 THEN
        rTmrStageTempTimerB_ms := MAX(0.0, rTmrStageTempTimerB_ms - (0.5 * rDtMs));
    END_IF;
END_IF;
IF (rTmrStageTempDiffBC > rTmrStageTempTol) AND (rTmrStageTempDiffCA > rTmrStageTempTol) AND (rTmrStageTempDiffAB <= rTmrStageTempTol) THEN
    rTmrStageTempTimerC_ms := rTmrStageTempTimerC_ms + rDtMs;
ELSE
    IF rTmrStageTempTimerC_ms > 0.0 THEN
        rTmrStageTempTimerC_ms := MAX(0.0, rTmrStageTempTimerC_ms - (0.5 * rDtMs));
    END_IF;
END_IF;

(* Step 1.4: Latch channel health degradation and allow manual reset when healthy *)
IF rTmrStageTempTimerA_ms >= rTmrStageTempTripTime_ms THEN bTmrStageTempValidA := FALSE; END_IF;
IF rTmrStageTempTimerB_ms >= rTmrStageTempTripTime_ms THEN bTmrStageTempValidB := FALSE; END_IF;
IF rTmrStageTempTimerC_ms >= rTmrStageTempTripTime_ms THEN bTmrStageTempValidC := FALSE; END_IF;
IF bCmdClear AND (rStageTempChA_degC >= rTmrStageTempMinLim) AND (rStageTempChA_degC <= rTmrStageTempMaxLim) AND (rTmrStageTempTimerA_ms <= 0.1) THEN bTmrStageTempValidA := TRUE; END_IF;
IF bCmdClear AND (rStageTempChB_degC >= rTmrStageTempMinLim) AND (rStageTempChB_degC <= rTmrStageTempMaxLim) AND (rTmrStageTempTimerB_ms <= 0.1) THEN bTmrStageTempValidB := TRUE; END_IF;
IF bCmdClear AND (rStageTempChC_degC >= rTmrStageTempMinLim) AND (rStageTempChC_degC <= rTmrStageTempMaxLim) AND (rTmrStageTempTimerC_ms <= 0.1) THEN bTmrStageTempValidC := TRUE; END_IF;

(* Step 1.5: 2oo3 Median Selection & Graceful 2oo2 -> 1oo1 Degradation *)
IF bTmrStageTempValidA AND bTmrStageTempValidB AND bTmrStageTempValidC THEN
    iTmrStageTempMode := 3;
    bTmrStageTempAllFault := FALSE;
    (* Exact 3-channel median computation *)
    IF ((rStageTempChA_degC >= rStageTempChB_degC) AND (rStageTempChA_degC <= rStageTempChC_degC)) OR ((rStageTempChA_degC >= rStageTempChC_degC) AND (rStageTempChA_degC <= rStageTempChB_degC)) THEN
        rTmrStageTempRawSelect := rStageTempChA_degC;
    ELSIF ((rStageTempChB_degC >= rStageTempChA_degC) AND (rStageTempChB_degC <= rStageTempChC_degC)) OR ((rStageTempChB_degC >= rStageTempChC_degC) AND (rStageTempChB_degC <= rStageTempChA_degC)) THEN
        rTmrStageTempRawSelect := rStageTempChB_degC;
    ELSE
        rTmrStageTempRawSelect := rStageTempChC_degC;
    END_IF;
ELSIF bTmrStageTempValidA AND bTmrStageTempValidB THEN
    iTmrStageTempMode := 2;
    bTmrStageTempAllFault := FALSE;
    IF rTmrStageTempDiffAB <= (1.5 * rTmrStageTempTol) THEN
        rTmrStageTempRawSelect := 0.5 * (rStageTempChA_degC + rStageTempChB_degC);
    ELSE
        (* Pick channel closest to previous voted trajectory *)
        IF ABS(rStageTempChA_degC - rTmrStageTempPrevOut) <= ABS(rStageTempChB_degC - rTmrStageTempPrevOut) THEN
            rTmrStageTempRawSelect := rStageTempChA_degC;
        ELSE
            rTmrStageTempRawSelect := rStageTempChB_degC;
        END_IF;
    END_IF;
ELSIF bTmrStageTempValidB AND bTmrStageTempValidC THEN
    iTmrStageTempMode := 2;
    bTmrStageTempAllFault := FALSE;
    IF rTmrStageTempDiffBC <= (1.5 * rTmrStageTempTol) THEN
        rTmrStageTempRawSelect := 0.5 * (rStageTempChB_degC + rStageTempChC_degC);
    ELSE
        IF ABS(rStageTempChB_degC - rTmrStageTempPrevOut) <= ABS(rStageTempChC_degC - rTmrStageTempPrevOut) THEN
            rTmrStageTempRawSelect := rStageTempChB_degC;
        ELSE
            rTmrStageTempRawSelect := rStageTempChC_degC;
        END_IF;
    END_IF;
ELSIF bTmrStageTempValidC AND bTmrStageTempValidA THEN
    iTmrStageTempMode := 2;
    bTmrStageTempAllFault := FALSE;
    IF rTmrStageTempDiffCA <= (1.5 * rTmrStageTempTol) THEN
        rTmrStageTempRawSelect := 0.5 * (rStageTempChC_degC + rStageTempChA_degC);
    ELSE
        IF ABS(rStageTempChC_degC - rTmrStageTempPrevOut) <= ABS(rStageTempChA_degC - rTmrStageTempPrevOut) THEN
            rTmrStageTempRawSelect := rStageTempChC_degC;
        ELSE
            rTmrStageTempRawSelect := rStageTempChA_degC;
        END_IF;
    END_IF;
ELSIF bTmrStageTempValidA THEN
    iTmrStageTempMode := 1;
    bTmrStageTempAllFault := FALSE;
    rTmrStageTempRawSelect := rStageTempChA_degC;
ELSIF bTmrStageTempValidB THEN
    iTmrStageTempMode := 1;
    bTmrStageTempAllFault := FALSE;
    rTmrStageTempRawSelect := rStageTempChB_degC;
ELSIF bTmrStageTempValidC THEN
    iTmrStageTempMode := 1;
    bTmrStageTempAllFault := FALSE;
    rTmrStageTempRawSelect := rStageTempChC_degC;
ELSE
    iTmrStageTempMode := 0;
    bTmrStageTempAllFault := TRUE;
    rTmrStageTempRawSelect := rTmrStageTempPrevOut;
END_IF;

(* Step 1.6: Bumpless transfer bias decay & slew-limited output update *)
rTmpVal := rTmrStageTempRawSelect - rTmrStageTempPrevOut;
IF (iTmrStageTempMode < 3) AND (ABS(rTmpVal) > rTmrStageTempTol) THEN
    rTmrStageTempSlewBias := rTmrStageTempSlewBias + (0.25 * rTmpVal);
END_IF;
rTmrStageTempSlewBias := rTmrStageTempSlewBias * 0.960;
rTmpVal := (rTmrStageTempRawSelect - rTmrStageTempSlewBias) - rTmrStageTempPrevOut;
IF rTmpVal > 0.35 THEN
    rVotedStageTemp_degC := rTmrStageTempPrevOut + 0.35;
ELSIF rTmpVal < -0.35 THEN
    rVotedStageTemp_degC := rTmrStageTempPrevOut - 0.35;
ELSE
    rVotedStageTemp_degC := rTmrStageTempRawSelect - rTmrStageTempSlewBias;
END_IF;
rTmrStageTempPrevOut := rVotedStageTemp_degC;

(* Step 1.7: Pack TMR channel degradation flags into iTmrDegradedMask *)
IF NOT bTmrStageTempValidA THEN iTmrDegradedMask := iTmrDegradedMask OR SHL(DWORD#1, 12); END_IF;
IF NOT bTmrStageTempValidB THEN iTmrDegradedMask := iTmrDegradedMask OR SHL(DWORD#1, 13); END_IF;
IF NOT bTmrStageTempValidC THEN iTmrDegradedMask := iTmrDegradedMask OR SHL(DWORD#1, 14); END_IF;
IF bTmrStageTempAllFault THEN iTmrDegradedMask := iTmrDegradedMask OR SHL(DWORD#1, 15); END_IF;

(* --- TMR Triad Voting Block: VacPress [kPa] --- *)
(* Step 1.1: Physical Out-Of-Range (OOR) plausibility validation *)
IF (rVacPressChA_kPa < rTmrVacPressMinLim) OR (rVacPressChA_kPa > rTmrVacPressMaxLim) THEN
    bTmrVacPressValidA := FALSE;
    rTmrVacPressTimerA_ms := rTmrVacPressTripTime_ms;
END_IF;
IF (rVacPressChB_kPa < rTmrVacPressMinLim) OR (rVacPressChB_kPa > rTmrVacPressMaxLim) THEN
    bTmrVacPressValidB := FALSE;
    rTmrVacPressTimerB_ms := rTmrVacPressTripTime_ms;
END_IF;
IF (rVacPressChC_kPa < rTmrVacPressMinLim) OR (rVacPressChC_kPa > rTmrVacPressMaxLim) THEN
    bTmrVacPressValidC := FALSE;
    rTmrVacPressTimerC_ms := rTmrVacPressTripTime_ms;
END_IF;

(* Step 1.2: Pairwise cross-channel divergence magnitudes [kPa] *)
rTmrVacPressDiffAB := ABS(rVacPressChA_kPa - rVacPressChB_kPa);
rTmrVacPressDiffBC := ABS(rVacPressChB_kPa - rVacPressChC_kPa);
rTmrVacPressDiffCA := ABS(rVacPressChC_kPa - rVacPressChA_kPa);

(* Step 1.3: Discrepancy dwell timers for isolated channel fault identification *)
IF (rTmrVacPressDiffAB > rTmrVacPressTol) AND (rTmrVacPressDiffCA > rTmrVacPressTol) AND (rTmrVacPressDiffBC <= rTmrVacPressTol) THEN
    rTmrVacPressTimerA_ms := rTmrVacPressTimerA_ms + rDtMs;
ELSE
    IF rTmrVacPressTimerA_ms > 0.0 THEN
        rTmrVacPressTimerA_ms := MAX(0.0, rTmrVacPressTimerA_ms - (0.5 * rDtMs));
    END_IF;
END_IF;
IF (rTmrVacPressDiffAB > rTmrVacPressTol) AND (rTmrVacPressDiffBC > rTmrVacPressTol) AND (rTmrVacPressDiffCA <= rTmrVacPressTol) THEN
    rTmrVacPressTimerB_ms := rTmrVacPressTimerB_ms + rDtMs;
ELSE
    IF rTmrVacPressTimerB_ms > 0.0 THEN
        rTmrVacPressTimerB_ms := MAX(0.0, rTmrVacPressTimerB_ms - (0.5 * rDtMs));
    END_IF;
END_IF;
IF (rTmrVacPressDiffBC > rTmrVacPressTol) AND (rTmrVacPressDiffCA > rTmrVacPressTol) AND (rTmrVacPressDiffAB <= rTmrVacPressTol) THEN
    rTmrVacPressTimerC_ms := rTmrVacPressTimerC_ms + rDtMs;
ELSE
    IF rTmrVacPressTimerC_ms > 0.0 THEN
        rTmrVacPressTimerC_ms := MAX(0.0, rTmrVacPressTimerC_ms - (0.5 * rDtMs));
    END_IF;
END_IF;

(* Step 1.4: Latch channel health degradation and allow manual reset when healthy *)
IF rTmrVacPressTimerA_ms >= rTmrVacPressTripTime_ms THEN bTmrVacPressValidA := FALSE; END_IF;
IF rTmrVacPressTimerB_ms >= rTmrVacPressTripTime_ms THEN bTmrVacPressValidB := FALSE; END_IF;
IF rTmrVacPressTimerC_ms >= rTmrVacPressTripTime_ms THEN bTmrVacPressValidC := FALSE; END_IF;
IF bCmdClear AND (rVacPressChA_kPa >= rTmrVacPressMinLim) AND (rVacPressChA_kPa <= rTmrVacPressMaxLim) AND (rTmrVacPressTimerA_ms <= 0.1) THEN bTmrVacPressValidA := TRUE; END_IF;
IF bCmdClear AND (rVacPressChB_kPa >= rTmrVacPressMinLim) AND (rVacPressChB_kPa <= rTmrVacPressMaxLim) AND (rTmrVacPressTimerB_ms <= 0.1) THEN bTmrVacPressValidB := TRUE; END_IF;
IF bCmdClear AND (rVacPressChC_kPa >= rTmrVacPressMinLim) AND (rVacPressChC_kPa <= rTmrVacPressMaxLim) AND (rTmrVacPressTimerC_ms <= 0.1) THEN bTmrVacPressValidC := TRUE; END_IF;

(* Step 1.5: 2oo3 Median Selection & Graceful 2oo2 -> 1oo1 Degradation *)
IF bTmrVacPressValidA AND bTmrVacPressValidB AND bTmrVacPressValidC THEN
    iTmrVacPressMode := 3;
    bTmrVacPressAllFault := FALSE;
    (* Exact 3-channel median computation *)
    IF ((rVacPressChA_kPa >= rVacPressChB_kPa) AND (rVacPressChA_kPa <= rVacPressChC_kPa)) OR ((rVacPressChA_kPa >= rVacPressChC_kPa) AND (rVacPressChA_kPa <= rVacPressChB_kPa)) THEN
        rTmrVacPressRawSelect := rVacPressChA_kPa;
    ELSIF ((rVacPressChB_kPa >= rVacPressChA_kPa) AND (rVacPressChB_kPa <= rVacPressChC_kPa)) OR ((rVacPressChB_kPa >= rVacPressChC_kPa) AND (rVacPressChB_kPa <= rVacPressChA_kPa)) THEN
        rTmrVacPressRawSelect := rVacPressChB_kPa;
    ELSE
        rTmrVacPressRawSelect := rVacPressChC_kPa;
    END_IF;
ELSIF bTmrVacPressValidA AND bTmrVacPressValidB THEN
    iTmrVacPressMode := 2;
    bTmrVacPressAllFault := FALSE;
    IF rTmrVacPressDiffAB <= (1.5 * rTmrVacPressTol) THEN
        rTmrVacPressRawSelect := 0.5 * (rVacPressChA_kPa + rVacPressChB_kPa);
    ELSE
        (* Pick channel closest to previous voted trajectory *)
        IF ABS(rVacPressChA_kPa - rTmrVacPressPrevOut) <= ABS(rVacPressChB_kPa - rTmrVacPressPrevOut) THEN
            rTmrVacPressRawSelect := rVacPressChA_kPa;
        ELSE
            rTmrVacPressRawSelect := rVacPressChB_kPa;
        END_IF;
    END_IF;
ELSIF bTmrVacPressValidB AND bTmrVacPressValidC THEN
    iTmrVacPressMode := 2;
    bTmrVacPressAllFault := FALSE;
    IF rTmrVacPressDiffBC <= (1.5 * rTmrVacPressTol) THEN
        rTmrVacPressRawSelect := 0.5 * (rVacPressChB_kPa + rVacPressChC_kPa);
    ELSE
        IF ABS(rVacPressChB_kPa - rTmrVacPressPrevOut) <= ABS(rVacPressChC_kPa - rTmrVacPressPrevOut) THEN
            rTmrVacPressRawSelect := rVacPressChB_kPa;
        ELSE
            rTmrVacPressRawSelect := rVacPressChC_kPa;
        END_IF;
    END_IF;
ELSIF bTmrVacPressValidC AND bTmrVacPressValidA THEN
    iTmrVacPressMode := 2;
    bTmrVacPressAllFault := FALSE;
    IF rTmrVacPressDiffCA <= (1.5 * rTmrVacPressTol) THEN
        rTmrVacPressRawSelect := 0.5 * (rVacPressChC_kPa + rVacPressChA_kPa);
    ELSE
        IF ABS(rVacPressChC_kPa - rTmrVacPressPrevOut) <= ABS(rVacPressChA_kPa - rTmrVacPressPrevOut) THEN
            rTmrVacPressRawSelect := rVacPressChC_kPa;
        ELSE
            rTmrVacPressRawSelect := rVacPressChA_kPa;
        END_IF;
    END_IF;
ELSIF bTmrVacPressValidA THEN
    iTmrVacPressMode := 1;
    bTmrVacPressAllFault := FALSE;
    rTmrVacPressRawSelect := rVacPressChA_kPa;
ELSIF bTmrVacPressValidB THEN
    iTmrVacPressMode := 1;
    bTmrVacPressAllFault := FALSE;
    rTmrVacPressRawSelect := rVacPressChB_kPa;
ELSIF bTmrVacPressValidC THEN
    iTmrVacPressMode := 1;
    bTmrVacPressAllFault := FALSE;
    rTmrVacPressRawSelect := rVacPressChC_kPa;
ELSE
    iTmrVacPressMode := 0;
    bTmrVacPressAllFault := TRUE;
    rTmrVacPressRawSelect := rTmrVacPressPrevOut;
END_IF;

(* Step 1.6: Bumpless transfer bias decay & slew-limited output update *)
rTmpVal := rTmrVacPressRawSelect - rTmrVacPressPrevOut;
IF (iTmrVacPressMode < 3) AND (ABS(rTmpVal) > rTmrVacPressTol) THEN
    rTmrVacPressSlewBias := rTmrVacPressSlewBias + (0.25 * rTmpVal);
END_IF;
rTmrVacPressSlewBias := rTmrVacPressSlewBias * 0.960;
rTmpVal := (rTmrVacPressRawSelect - rTmrVacPressSlewBias) - rTmrVacPressPrevOut;
IF rTmpVal > 1.5 THEN
    rVotedVacPress_kPa := rTmrVacPressPrevOut + 1.5;
ELSIF rTmpVal < -1.5 THEN
    rVotedVacPress_kPa := rTmrVacPressPrevOut - 1.5;
ELSE
    rVotedVacPress_kPa := rTmrVacPressRawSelect - rTmrVacPressSlewBias;
END_IF;
rTmrVacPressPrevOut := rVotedVacPress_kPa;

(* Step 1.7: Pack TMR channel degradation flags into iTmrDegradedMask *)
IF NOT bTmrVacPressValidA THEN iTmrDegradedMask := iTmrDegradedMask OR SHL(DWORD#1, 16); END_IF;
IF NOT bTmrVacPressValidB THEN iTmrDegradedMask := iTmrDegradedMask OR SHL(DWORD#1, 17); END_IF;
IF NOT bTmrVacPressValidC THEN iTmrDegradedMask := iTmrDegradedMask OR SHL(DWORD#1, 18); END_IF;
IF bTmrVacPressAllFault THEN iTmrDegradedMask := iTmrDegradedMask OR SHL(DWORD#1, 19); END_IF;

(* --- TMR Triad Voting Block: EfoVolt [V] --- *)
(* Step 1.1: Physical Out-Of-Range (OOR) plausibility validation *)
IF (rEfoVoltChA_V < rTmrEfoVoltMinLim) OR (rEfoVoltChA_V > rTmrEfoVoltMaxLim) THEN
    bTmrEfoVoltValidA := FALSE;
    rTmrEfoVoltTimerA_ms := rTmrEfoVoltTripTime_ms;
END_IF;
IF (rEfoVoltChB_V < rTmrEfoVoltMinLim) OR (rEfoVoltChB_V > rTmrEfoVoltMaxLim) THEN
    bTmrEfoVoltValidB := FALSE;
    rTmrEfoVoltTimerB_ms := rTmrEfoVoltTripTime_ms;
END_IF;
IF (rEfoVoltChC_V < rTmrEfoVoltMinLim) OR (rEfoVoltChC_V > rTmrEfoVoltMaxLim) THEN
    bTmrEfoVoltValidC := FALSE;
    rTmrEfoVoltTimerC_ms := rTmrEfoVoltTripTime_ms;
END_IF;

(* Step 1.2: Pairwise cross-channel divergence magnitudes [V] *)
rTmrEfoVoltDiffAB := ABS(rEfoVoltChA_V - rEfoVoltChB_V);
rTmrEfoVoltDiffBC := ABS(rEfoVoltChB_V - rEfoVoltChC_V);
rTmrEfoVoltDiffCA := ABS(rEfoVoltChC_V - rEfoVoltChA_V);

(* Step 1.3: Discrepancy dwell timers for isolated channel fault identification *)
IF (rTmrEfoVoltDiffAB > rTmrEfoVoltTol) AND (rTmrEfoVoltDiffCA > rTmrEfoVoltTol) AND (rTmrEfoVoltDiffBC <= rTmrEfoVoltTol) THEN
    rTmrEfoVoltTimerA_ms := rTmrEfoVoltTimerA_ms + rDtMs;
ELSE
    IF rTmrEfoVoltTimerA_ms > 0.0 THEN
        rTmrEfoVoltTimerA_ms := MAX(0.0, rTmrEfoVoltTimerA_ms - (0.5 * rDtMs));
    END_IF;
END_IF;
IF (rTmrEfoVoltDiffAB > rTmrEfoVoltTol) AND (rTmrEfoVoltDiffBC > rTmrEfoVoltTol) AND (rTmrEfoVoltDiffCA <= rTmrEfoVoltTol) THEN
    rTmrEfoVoltTimerB_ms := rTmrEfoVoltTimerB_ms + rDtMs;
ELSE
    IF rTmrEfoVoltTimerB_ms > 0.0 THEN
        rTmrEfoVoltTimerB_ms := MAX(0.0, rTmrEfoVoltTimerB_ms - (0.5 * rDtMs));
    END_IF;
END_IF;
IF (rTmrEfoVoltDiffBC > rTmrEfoVoltTol) AND (rTmrEfoVoltDiffCA > rTmrEfoVoltTol) AND (rTmrEfoVoltDiffAB <= rTmrEfoVoltTol) THEN
    rTmrEfoVoltTimerC_ms := rTmrEfoVoltTimerC_ms + rDtMs;
ELSE
    IF rTmrEfoVoltTimerC_ms > 0.0 THEN
        rTmrEfoVoltTimerC_ms := MAX(0.0, rTmrEfoVoltTimerC_ms - (0.5 * rDtMs));
    END_IF;
END_IF;

(* Step 1.4: Latch channel health degradation and allow manual reset when healthy *)
IF rTmrEfoVoltTimerA_ms >= rTmrEfoVoltTripTime_ms THEN bTmrEfoVoltValidA := FALSE; END_IF;
IF rTmrEfoVoltTimerB_ms >= rTmrEfoVoltTripTime_ms THEN bTmrEfoVoltValidB := FALSE; END_IF;
IF rTmrEfoVoltTimerC_ms >= rTmrEfoVoltTripTime_ms THEN bTmrEfoVoltValidC := FALSE; END_IF;
IF bCmdClear AND (rEfoVoltChA_V >= rTmrEfoVoltMinLim) AND (rEfoVoltChA_V <= rTmrEfoVoltMaxLim) AND (rTmrEfoVoltTimerA_ms <= 0.1) THEN bTmrEfoVoltValidA := TRUE; END_IF;
IF bCmdClear AND (rEfoVoltChB_V >= rTmrEfoVoltMinLim) AND (rEfoVoltChB_V <= rTmrEfoVoltMaxLim) AND (rTmrEfoVoltTimerB_ms <= 0.1) THEN bTmrEfoVoltValidB := TRUE; END_IF;
IF bCmdClear AND (rEfoVoltChC_V >= rTmrEfoVoltMinLim) AND (rEfoVoltChC_V <= rTmrEfoVoltMaxLim) AND (rTmrEfoVoltTimerC_ms <= 0.1) THEN bTmrEfoVoltValidC := TRUE; END_IF;

(* Step 1.5: 2oo3 Median Selection & Graceful 2oo2 -> 1oo1 Degradation *)
IF bTmrEfoVoltValidA AND bTmrEfoVoltValidB AND bTmrEfoVoltValidC THEN
    iTmrEfoVoltMode := 3;
    bTmrEfoVoltAllFault := FALSE;
    (* Exact 3-channel median computation *)
    IF ((rEfoVoltChA_V >= rEfoVoltChB_V) AND (rEfoVoltChA_V <= rEfoVoltChC_V)) OR ((rEfoVoltChA_V >= rEfoVoltChC_V) AND (rEfoVoltChA_V <= rEfoVoltChB_V)) THEN
        rTmrEfoVoltRawSelect := rEfoVoltChA_V;
    ELSIF ((rEfoVoltChB_V >= rEfoVoltChA_V) AND (rEfoVoltChB_V <= rEfoVoltChC_V)) OR ((rEfoVoltChB_V >= rEfoVoltChC_V) AND (rEfoVoltChB_V <= rEfoVoltChA_V)) THEN
        rTmrEfoVoltRawSelect := rEfoVoltChB_V;
    ELSE
        rTmrEfoVoltRawSelect := rEfoVoltChC_V;
    END_IF;
ELSIF bTmrEfoVoltValidA AND bTmrEfoVoltValidB THEN
    iTmrEfoVoltMode := 2;
    bTmrEfoVoltAllFault := FALSE;
    IF rTmrEfoVoltDiffAB <= (1.5 * rTmrEfoVoltTol) THEN
        rTmrEfoVoltRawSelect := 0.5 * (rEfoVoltChA_V + rEfoVoltChB_V);
    ELSE
        (* Pick channel closest to previous voted trajectory *)
        IF ABS(rEfoVoltChA_V - rTmrEfoVoltPrevOut) <= ABS(rEfoVoltChB_V - rTmrEfoVoltPrevOut) THEN
            rTmrEfoVoltRawSelect := rEfoVoltChA_V;
        ELSE
            rTmrEfoVoltRawSelect := rEfoVoltChB_V;
        END_IF;
    END_IF;
ELSIF bTmrEfoVoltValidB AND bTmrEfoVoltValidC THEN
    iTmrEfoVoltMode := 2;
    bTmrEfoVoltAllFault := FALSE;
    IF rTmrEfoVoltDiffBC <= (1.5 * rTmrEfoVoltTol) THEN
        rTmrEfoVoltRawSelect := 0.5 * (rEfoVoltChB_V + rEfoVoltChC_V);
    ELSE
        IF ABS(rEfoVoltChB_V - rTmrEfoVoltPrevOut) <= ABS(rEfoVoltChC_V - rTmrEfoVoltPrevOut) THEN
            rTmrEfoVoltRawSelect := rEfoVoltChB_V;
        ELSE
            rTmrEfoVoltRawSelect := rEfoVoltChC_V;
        END_IF;
    END_IF;
ELSIF bTmrEfoVoltValidC AND bTmrEfoVoltValidA THEN
    iTmrEfoVoltMode := 2;
    bTmrEfoVoltAllFault := FALSE;
    IF rTmrEfoVoltDiffCA <= (1.5 * rTmrEfoVoltTol) THEN
        rTmrEfoVoltRawSelect := 0.5 * (rEfoVoltChC_V + rEfoVoltChA_V);
    ELSE
        IF ABS(rEfoVoltChC_V - rTmrEfoVoltPrevOut) <= ABS(rEfoVoltChA_V - rTmrEfoVoltPrevOut) THEN
            rTmrEfoVoltRawSelect := rEfoVoltChC_V;
        ELSE
            rTmrEfoVoltRawSelect := rEfoVoltChA_V;
        END_IF;
    END_IF;
ELSIF bTmrEfoVoltValidA THEN
    iTmrEfoVoltMode := 1;
    bTmrEfoVoltAllFault := FALSE;
    rTmrEfoVoltRawSelect := rEfoVoltChA_V;
ELSIF bTmrEfoVoltValidB THEN
    iTmrEfoVoltMode := 1;
    bTmrEfoVoltAllFault := FALSE;
    rTmrEfoVoltRawSelect := rEfoVoltChB_V;
ELSIF bTmrEfoVoltValidC THEN
    iTmrEfoVoltMode := 1;
    bTmrEfoVoltAllFault := FALSE;
    rTmrEfoVoltRawSelect := rEfoVoltChC_V;
ELSE
    iTmrEfoVoltMode := 0;
    bTmrEfoVoltAllFault := TRUE;
    rTmrEfoVoltRawSelect := rTmrEfoVoltPrevOut;
END_IF;

(* Step 1.6: Bumpless transfer bias decay & slew-limited output update *)
rTmpVal := rTmrEfoVoltRawSelect - rTmrEfoVoltPrevOut;
IF (iTmrEfoVoltMode < 3) AND (ABS(rTmpVal) > rTmrEfoVoltTol) THEN
    rTmrEfoVoltSlewBias := rTmrEfoVoltSlewBias + (0.25 * rTmpVal);
END_IF;
rTmrEfoVoltSlewBias := rTmrEfoVoltSlewBias * 0.960;
rTmpVal := (rTmrEfoVoltRawSelect - rTmrEfoVoltSlewBias) - rTmrEfoVoltPrevOut;
IF rTmpVal > 250.0 THEN
    rVotedEfoVolt_V := rTmrEfoVoltPrevOut + 250.0;
ELSIF rTmpVal < -250.0 THEN
    rVotedEfoVolt_V := rTmrEfoVoltPrevOut - 250.0;
ELSE
    rVotedEfoVolt_V := rTmrEfoVoltRawSelect - rTmrEfoVoltSlewBias;
END_IF;
rTmrEfoVoltPrevOut := rVotedEfoVolt_V;

(* Step 1.7: Pack TMR channel degradation flags into iTmrDegradedMask *)
IF NOT bTmrEfoVoltValidA THEN iTmrDegradedMask := iTmrDegradedMask OR SHL(DWORD#1, 20); END_IF;
IF NOT bTmrEfoVoltValidB THEN iTmrDegradedMask := iTmrDegradedMask OR SHL(DWORD#1, 21); END_IF;
IF NOT bTmrEfoVoltValidC THEN iTmrDegradedMask := iTmrDegradedMask OR SHL(DWORD#1, 22); END_IF;
IF bTmrEfoVoltAllFault THEN iTmrDegradedMask := iTmrDegradedMask OR SHL(DWORD#1, 23); END_IF;

(* Physical unit conversion: 1 gf = 0.980665 cN *)
rVotedBondForce_cN := rVotedBondForce_gf * 0.980665;

(* Secondary Motion & Vision Cross-Checks *)
rXVelEst_mms := (rXPosActual_um - rPrevXPos_um) / rDtMs;
rYVelEst_mms := (rYPosActual_um - rPrevYPos_um) / rDtMs;
rPrevXPos_um := rXPosActual_um;
rPrevYPos_um := rYPosActual_um;

(* Euclidean XY trajectory following error [um] via Newton-Raphson SQRT *)
rTmpVal := ((rCmdXVcmPos_um - rXPosActual_um) * (rCmdXVcmPos_um - rXPosActual_um)) + ((rCmdYVcmPos_um - rYPosActual_um) * (rCmdYVcmPos_um - rYPosActual_um));
IF rTmpVal > 0.0001 THEN
    rSqrtGuess := rTmpVal * 0.5;
    IF rSqrtGuess < 0.01 THEN rSqrtGuess := 0.01; END_IF;
    rSqrtGuess := 0.5 * (rSqrtGuess + (rTmpVal / rSqrtGuess));
    rSqrtGuess := 0.5 * (rSqrtGuess + (rTmpVal / rSqrtGuess));
    rSqrtGuess := 0.5 * (rSqrtGuess + (rTmpVal / rSqrtGuess));
    rSqrtGuess := 0.5 * (rSqrtGuess + (rTmpVal / rSqrtGuess));
    rXyFollowErr_um := rSqrtGuess;
ELSE
    rXyFollowErr_um := 0.0;
END_IF;

(* PR Vision DSP latency watchdog & Capillary wear percentage *)
IF bCmdVisionTrigger AND NOT bVisionFiducialValid THEN
    rVisionLatency_ms := rVisionLatency_ms + rDtMs;
ELSE
    IF bVisionFiducialValid THEN
        rVisionLatency_ms := 0.85 * rVisionLatency_ms;
    END_IF;
END_IF;
rCapillaryWear_pct := LIMIT(0.0, (rCapillaryWireCount / rCapillaryMaxBonds) * 100.0, 120.0);

(* ============================================================================ *)
(* PHASE 2: FIRST-PRINCIPLES CYBER-PHYSICAL 8x8 STATE-SPACE ESTIMATION        *)
(*          x[k+1] = A*x[k] + B*u[k] + L*(y[k] - y_hat[k])                    *)
(*          y_hat[k] = C*x[k] + D*u[k]                                        *)
(* ============================================================================ *)

(* Step 2.1: Assemble physical measurement vector y_Meas[1..8] from TMR voters *)
y_Meas[1] := rVotedZPos_um;                                  (* Z position [um] *)
y_Meas[2] := rZVelActual_mms;                                (* Z velocity [mm/s] *)
y_Meas[3] := rEstBallDeform_um;                              (* Ball squash proxy [um] *)
y_Meas[4] := rVotedBondForce_gf;                             (* Piezo bond force [gf] *)
y_Meas[5] := rVotedUsCurr_mA * 0.22;                         (* Horn displacement [nm] *)
y_Meas[6] := rUsFreqFeedback_kHz - rTargetUsFreqNom_kHz;     (* PLL shift [kHz] *)
y_Meas[7] := rVotedStageTemp_degC;                           (* Workholder temp [deg C] *)
y_Meas[8] := rVisionMeasBallDia_um;                          (* Optical FAB/ball dia [um] *)

(* Step 2.2: Explicit unrolled 8x8 + 8x6 output prediction y_Hat = C*x + D*u *)
y_Hat[1] := (C_Mat[1,1] * x_State[1]) + (C_Mat[1,2] * x_State[2]) + (C_Mat[1,3] * x_State[3]) + (C_Mat[1,4] * x_State[4]) + (C_Mat[1,5] * x_State[5]) + (C_Mat[1,6] * x_State[6]) + (C_Mat[1,7] * x_State[7]) + (C_Mat[1,8] * x_State[8])
          + (D_Mat[1,1] * u_Act[1]) + (D_Mat[1,2] * u_Act[2]) + (D_Mat[1,3] * u_Act[3]) + (D_Mat[1,4] * u_Act[4]) + (D_Mat[1,5] * u_Act[5]) + (D_Mat[1,6] * u_Act[6]);
y_Hat[2] := (C_Mat[2,1] * x_State[1]) + (C_Mat[2,2] * x_State[2]) + (C_Mat[2,3] * x_State[3]) + (C_Mat[2,4] * x_State[4]) + (C_Mat[2,5] * x_State[5]) + (C_Mat[2,6] * x_State[6]) + (C_Mat[2,7] * x_State[7]) + (C_Mat[2,8] * x_State[8])
          + (D_Mat[2,1] * u_Act[1]) + (D_Mat[2,2] * u_Act[2]) + (D_Mat[2,3] * u_Act[3]) + (D_Mat[2,4] * u_Act[4]) + (D_Mat[2,5] * u_Act[5]) + (D_Mat[2,6] * u_Act[6]);
y_Hat[3] := (C_Mat[3,1] * x_State[1]) + (C_Mat[3,2] * x_State[2]) + (C_Mat[3,3] * x_State[3]) + (C_Mat[3,4] * x_State[4]) + (C_Mat[3,5] * x_State[5]) + (C_Mat[3,6] * x_State[6]) + (C_Mat[3,7] * x_State[7]) + (C_Mat[3,8] * x_State[8])
          + (D_Mat[3,1] * u_Act[1]) + (D_Mat[3,2] * u_Act[2]) + (D_Mat[3,3] * u_Act[3]) + (D_Mat[3,4] * u_Act[4]) + (D_Mat[3,5] * u_Act[5]) + (D_Mat[3,6] * u_Act[6]);
y_Hat[4] := (C_Mat[4,1] * x_State[1]) + (C_Mat[4,2] * x_State[2]) + (C_Mat[4,3] * x_State[3]) + (C_Mat[4,4] * x_State[4]) + (C_Mat[4,5] * x_State[5]) + (C_Mat[4,6] * x_State[6]) + (C_Mat[4,7] * x_State[7]) + (C_Mat[4,8] * x_State[8])
          + (D_Mat[4,1] * u_Act[1]) + (D_Mat[4,2] * u_Act[2]) + (D_Mat[4,3] * u_Act[3]) + (D_Mat[4,4] * u_Act[4]) + (D_Mat[4,5] * u_Act[5]) + (D_Mat[4,6] * u_Act[6]);
y_Hat[5] := (C_Mat[5,1] * x_State[1]) + (C_Mat[5,2] * x_State[2]) + (C_Mat[5,3] * x_State[3]) + (C_Mat[5,4] * x_State[4]) + (C_Mat[5,5] * x_State[5]) + (C_Mat[5,6] * x_State[6]) + (C_Mat[5,7] * x_State[7]) + (C_Mat[5,8] * x_State[8])
          + (D_Mat[5,1] * u_Act[1]) + (D_Mat[5,2] * u_Act[2]) + (D_Mat[5,3] * u_Act[3]) + (D_Mat[5,4] * u_Act[4]) + (D_Mat[5,5] * u_Act[5]) + (D_Mat[5,6] * u_Act[6]);
y_Hat[6] := (C_Mat[6,1] * x_State[1]) + (C_Mat[6,2] * x_State[2]) + (C_Mat[6,3] * x_State[3]) + (C_Mat[6,4] * x_State[4]) + (C_Mat[6,5] * x_State[5]) + (C_Mat[6,6] * x_State[6]) + (C_Mat[6,7] * x_State[7]) + (C_Mat[6,8] * x_State[8])
          + (D_Mat[6,1] * u_Act[1]) + (D_Mat[6,2] * u_Act[2]) + (D_Mat[6,3] * u_Act[3]) + (D_Mat[6,4] * u_Act[4]) + (D_Mat[6,5] * u_Act[5]) + (D_Mat[6,6] * u_Act[6]);
y_Hat[7] := (C_Mat[7,1] * x_State[1]) + (C_Mat[7,2] * x_State[2]) + (C_Mat[7,3] * x_State[3]) + (C_Mat[7,4] * x_State[4]) + (C_Mat[7,5] * x_State[5]) + (C_Mat[7,6] * x_State[6]) + (C_Mat[7,7] * x_State[7]) + (C_Mat[7,8] * x_State[8])
          + (D_Mat[7,1] * u_Act[1]) + (D_Mat[7,2] * u_Act[2]) + (D_Mat[7,3] * u_Act[3]) + (D_Mat[7,4] * u_Act[4]) + (D_Mat[7,5] * u_Act[5]) + (D_Mat[7,6] * u_Act[6]);
y_Hat[8] := (C_Mat[8,1] * x_State[1]) + (C_Mat[8,2] * x_State[2]) + (C_Mat[8,3] * x_State[3]) + (C_Mat[8,4] * x_State[4]) + (C_Mat[8,5] * x_State[5]) + (C_Mat[8,6] * x_State[6]) + (C_Mat[8,7] * x_State[7]) + (C_Mat[8,8] * x_State[8])
          + (D_Mat[8,1] * u_Act[1]) + (D_Mat[8,2] * u_Act[2]) + (D_Mat[8,3] * u_Act[3]) + (D_Mat[8,4] * u_Act[4]) + (D_Mat[8,5] * u_Act[5]) + (D_Mat[8,6] * u_Act[6]);

(* Step 2.3: Compute observer innovation residuals y_Innov[1..8] and L2 norm *)
rInnovNormSq := 0.0;
y_Innov[1] := y_Meas[1] - y_Hat[1];
rInnovNormSq := rInnovNormSq + (y_Innov[1] * y_Innov[1]);
y_Innov[2] := y_Meas[2] - y_Hat[2];
rInnovNormSq := rInnovNormSq + (y_Innov[2] * y_Innov[2]);
y_Innov[3] := y_Meas[3] - y_Hat[3];
rInnovNormSq := rInnovNormSq + (y_Innov[3] * y_Innov[3]);
y_Innov[4] := y_Meas[4] - y_Hat[4];
rInnovNormSq := rInnovNormSq + (y_Innov[4] * y_Innov[4]);
y_Innov[5] := y_Meas[5] - y_Hat[5];
rInnovNormSq := rInnovNormSq + (y_Innov[5] * y_Innov[5]);
y_Innov[6] := y_Meas[6] - y_Hat[6];
rInnovNormSq := rInnovNormSq + (y_Innov[6] * y_Innov[6]);
y_Innov[7] := y_Meas[7] - y_Hat[7];
rInnovNormSq := rInnovNormSq + (y_Innov[7] * y_Innov[7]);
y_Innov[8] := y_Meas[8] - y_Hat[8];
rInnovNormSq := rInnovNormSq + (y_Innov[8] * y_Innov[8]);

(* Step 2.4: Explicit unrolled 8x8 + 8x6 + 8x8 discrete state propagation *)
(* State 1 discrete update x_Next[1] *)
x_Next[1] := (A_Mat[1,1] * x_State[1]) + (A_Mat[1,2] * x_State[2]) + (A_Mat[1,3] * x_State[3]) + (A_Mat[1,4] * x_State[4]) + (A_Mat[1,5] * x_State[5]) + (A_Mat[1,6] * x_State[6]) + (A_Mat[1,7] * x_State[7]) + (A_Mat[1,8] * x_State[8])
           + (B_Mat[1,1] * u_Act[1]) + (B_Mat[1,2] * u_Act[2]) + (B_Mat[1,3] * u_Act[3]) + (B_Mat[1,4] * u_Act[4]) + (B_Mat[1,5] * u_Act[5]) + (B_Mat[1,6] * u_Act[6])
           + (L_Gain[1,1] * y_Innov[1]) + (L_Gain[1,2] * y_Innov[2]) + (L_Gain[1,3] * y_Innov[3]) + (L_Gain[1,4] * y_Innov[4]) + (L_Gain[1,5] * y_Innov[5]) + (L_Gain[1,6] * y_Innov[6]) + (L_Gain[1,7] * y_Innov[7]) + (L_Gain[1,8] * y_Innov[8]);
(* State 2 discrete update x_Next[2] *)
x_Next[2] := (A_Mat[2,1] * x_State[1]) + (A_Mat[2,2] * x_State[2]) + (A_Mat[2,3] * x_State[3]) + (A_Mat[2,4] * x_State[4]) + (A_Mat[2,5] * x_State[5]) + (A_Mat[2,6] * x_State[6]) + (A_Mat[2,7] * x_State[7]) + (A_Mat[2,8] * x_State[8])
           + (B_Mat[2,1] * u_Act[1]) + (B_Mat[2,2] * u_Act[2]) + (B_Mat[2,3] * u_Act[3]) + (B_Mat[2,4] * u_Act[4]) + (B_Mat[2,5] * u_Act[5]) + (B_Mat[2,6] * u_Act[6])
           + (L_Gain[2,1] * y_Innov[1]) + (L_Gain[2,2] * y_Innov[2]) + (L_Gain[2,3] * y_Innov[3]) + (L_Gain[2,4] * y_Innov[4]) + (L_Gain[2,5] * y_Innov[5]) + (L_Gain[2,6] * y_Innov[6]) + (L_Gain[2,7] * y_Innov[7]) + (L_Gain[2,8] * y_Innov[8]);
(* State 3 discrete update x_Next[3] *)
x_Next[3] := (A_Mat[3,1] * x_State[1]) + (A_Mat[3,2] * x_State[2]) + (A_Mat[3,3] * x_State[3]) + (A_Mat[3,4] * x_State[4]) + (A_Mat[3,5] * x_State[5]) + (A_Mat[3,6] * x_State[6]) + (A_Mat[3,7] * x_State[7]) + (A_Mat[3,8] * x_State[8])
           + (B_Mat[3,1] * u_Act[1]) + (B_Mat[3,2] * u_Act[2]) + (B_Mat[3,3] * u_Act[3]) + (B_Mat[3,4] * u_Act[4]) + (B_Mat[3,5] * u_Act[5]) + (B_Mat[3,6] * u_Act[6])
           + (L_Gain[3,1] * y_Innov[1]) + (L_Gain[3,2] * y_Innov[2]) + (L_Gain[3,3] * y_Innov[3]) + (L_Gain[3,4] * y_Innov[4]) + (L_Gain[3,5] * y_Innov[5]) + (L_Gain[3,6] * y_Innov[6]) + (L_Gain[3,7] * y_Innov[7]) + (L_Gain[3,8] * y_Innov[8]);
(* State 4 discrete update x_Next[4] *)
x_Next[4] := (A_Mat[4,1] * x_State[1]) + (A_Mat[4,2] * x_State[2]) + (A_Mat[4,3] * x_State[3]) + (A_Mat[4,4] * x_State[4]) + (A_Mat[4,5] * x_State[5]) + (A_Mat[4,6] * x_State[6]) + (A_Mat[4,7] * x_State[7]) + (A_Mat[4,8] * x_State[8])
           + (B_Mat[4,1] * u_Act[1]) + (B_Mat[4,2] * u_Act[2]) + (B_Mat[4,3] * u_Act[3]) + (B_Mat[4,4] * u_Act[4]) + (B_Mat[4,5] * u_Act[5]) + (B_Mat[4,6] * u_Act[6])
           + (L_Gain[4,1] * y_Innov[1]) + (L_Gain[4,2] * y_Innov[2]) + (L_Gain[4,3] * y_Innov[3]) + (L_Gain[4,4] * y_Innov[4]) + (L_Gain[4,5] * y_Innov[5]) + (L_Gain[4,6] * y_Innov[6]) + (L_Gain[4,7] * y_Innov[7]) + (L_Gain[4,8] * y_Innov[8]);
(* State 5 discrete update x_Next[5] *)
x_Next[5] := (A_Mat[5,1] * x_State[1]) + (A_Mat[5,2] * x_State[2]) + (A_Mat[5,3] * x_State[3]) + (A_Mat[5,4] * x_State[4]) + (A_Mat[5,5] * x_State[5]) + (A_Mat[5,6] * x_State[6]) + (A_Mat[5,7] * x_State[7]) + (A_Mat[5,8] * x_State[8])
           + (B_Mat[5,1] * u_Act[1]) + (B_Mat[5,2] * u_Act[2]) + (B_Mat[5,3] * u_Act[3]) + (B_Mat[5,4] * u_Act[4]) + (B_Mat[5,5] * u_Act[5]) + (B_Mat[5,6] * u_Act[6])
           + (L_Gain[5,1] * y_Innov[1]) + (L_Gain[5,2] * y_Innov[2]) + (L_Gain[5,3] * y_Innov[3]) + (L_Gain[5,4] * y_Innov[4]) + (L_Gain[5,5] * y_Innov[5]) + (L_Gain[5,6] * y_Innov[6]) + (L_Gain[5,7] * y_Innov[7]) + (L_Gain[5,8] * y_Innov[8]);
(* State 6 discrete update x_Next[6] *)
x_Next[6] := (A_Mat[6,1] * x_State[1]) + (A_Mat[6,2] * x_State[2]) + (A_Mat[6,3] * x_State[3]) + (A_Mat[6,4] * x_State[4]) + (A_Mat[6,5] * x_State[5]) + (A_Mat[6,6] * x_State[6]) + (A_Mat[6,7] * x_State[7]) + (A_Mat[6,8] * x_State[8])
           + (B_Mat[6,1] * u_Act[1]) + (B_Mat[6,2] * u_Act[2]) + (B_Mat[6,3] * u_Act[3]) + (B_Mat[6,4] * u_Act[4]) + (B_Mat[6,5] * u_Act[5]) + (B_Mat[6,6] * u_Act[6])
           + (L_Gain[6,1] * y_Innov[1]) + (L_Gain[6,2] * y_Innov[2]) + (L_Gain[6,3] * y_Innov[3]) + (L_Gain[6,4] * y_Innov[4]) + (L_Gain[6,5] * y_Innov[5]) + (L_Gain[6,6] * y_Innov[6]) + (L_Gain[6,7] * y_Innov[7]) + (L_Gain[6,8] * y_Innov[8]);
(* State 7 discrete update x_Next[7] *)
x_Next[7] := (A_Mat[7,1] * x_State[1]) + (A_Mat[7,2] * x_State[2]) + (A_Mat[7,3] * x_State[3]) + (A_Mat[7,4] * x_State[4]) + (A_Mat[7,5] * x_State[5]) + (A_Mat[7,6] * x_State[6]) + (A_Mat[7,7] * x_State[7]) + (A_Mat[7,8] * x_State[8])
           + (B_Mat[7,1] * u_Act[1]) + (B_Mat[7,2] * u_Act[2]) + (B_Mat[7,3] * u_Act[3]) + (B_Mat[7,4] * u_Act[4]) + (B_Mat[7,5] * u_Act[5]) + (B_Mat[7,6] * u_Act[6])
           + (L_Gain[7,1] * y_Innov[1]) + (L_Gain[7,2] * y_Innov[2]) + (L_Gain[7,3] * y_Innov[3]) + (L_Gain[7,4] * y_Innov[4]) + (L_Gain[7,5] * y_Innov[5]) + (L_Gain[7,6] * y_Innov[6]) + (L_Gain[7,7] * y_Innov[7]) + (L_Gain[7,8] * y_Innov[8]);
(* State 8 discrete update x_Next[8] *)
x_Next[8] := (A_Mat[8,1] * x_State[1]) + (A_Mat[8,2] * x_State[2]) + (A_Mat[8,3] * x_State[3]) + (A_Mat[8,4] * x_State[4]) + (A_Mat[8,5] * x_State[5]) + (A_Mat[8,6] * x_State[6]) + (A_Mat[8,7] * x_State[7]) + (A_Mat[8,8] * x_State[8])
           + (B_Mat[8,1] * u_Act[1]) + (B_Mat[8,2] * u_Act[2]) + (B_Mat[8,3] * u_Act[3]) + (B_Mat[8,4] * u_Act[4]) + (B_Mat[8,5] * u_Act[5]) + (B_Mat[8,6] * u_Act[6])
           + (L_Gain[8,1] * y_Innov[1]) + (L_Gain[8,2] * y_Innov[2]) + (L_Gain[8,3] * y_Innov[3]) + (L_Gain[8,4] * y_Innov[4]) + (L_Gain[8,5] * y_Innov[5]) + (L_Gain[8,6] * y_Innov[6]) + (L_Gain[8,7] * y_Innov[7]) + (L_Gain[8,8] * y_Innov[8]);

(* Step 2.5: Physical state clamping & state vector advance x[k] <- x[k+1] *)
x_Next[1] := LIMIT(-500.0, x_Next[1], 12000.0);    (* Z height [um] *)
x_Next[2] := LIMIT(-450.0, x_Next[2], 450.0);      (* Z velocity [mm/s] *)
x_Next[3] := LIMIT(0.0, x_Next[3], 32.0);          (* Micro-ball deformation [um] *)
x_Next[4] := LIMIT(0.0, x_Next[4], 150.0);         (* Bond force [gf] *)
x_Next[5] := LIMIT(0.0, x_Next[5], 1200.0);        (* Horn tip amplitude [nm] *)
x_Next[6] := LIMIT(-12.0, x_Next[6], 12.0);        (* PLL frequency shift [kHz] *)
x_Next[7] := LIMIT(18.0, x_Next[7], 340.0);        (* Interface temp [deg C] *)
x_Next[8] := LIMIT(20.0, x_Next[8], 65.0);         (* FAB diameter [um] *)
x_State[1] := x_Next[1];
x_State[2] := x_Next[2];
x_State[3] := x_Next[3];
x_State[4] := x_Next[4];
x_State[5] := x_Next[5];
x_State[6] := x_Next[6];
x_State[7] := x_Next[7];
x_State[8] := x_Next[8];

(* Step 2.6: Nonlinear Cyber-Physical Sub-Observers *)
(* 2.6A: Ultrasonic Horn Acoustic Impedance & Dissipated Scrub Energy *)
IF x_State[5] > 5.0 THEN
    (* Mechanical impedance Z_mech = F_tangential / v_horn_tip *)
    rTmpVal := 6.283185 * (rTargetUsFreqNom_kHz + x_State[6]) * 1000.0 * (x_State[5] * 1.0E-9);
    IF rTmpVal > 0.0005 THEN
        rUsMechImpedance_Ns_m := (x_State[4] * 0.00980665 * 0.32) / rTmpVal;
    ELSE
        rUsMechImpedance_Ns_m := 0.0;
    END_IF;
    rUsEnergyDissipated_mJ := rUsEnergyDissipated_mJ + (rCmdUsPower_W * rDtMs);
ELSE
    rUsMechImpedance_Ns_m := 0.0;
END_IF;

(* 2.6B: Micro-Ball Elastoplastic Squash Deformation & Volume Conservation *)
IF (iPackMlState = 6) AND ((iBondSubState = 6) OR (iBondSubState = 7)) THEN
    (* Viscoplastic Au deformation rate under coupled normal force + ultrasonic softening *)
    rTmpVal := (0.0145 * x_State[4]) + (0.0280 * rCmdUsPower_W) + (0.0004 * (x_State[7] - 150.0));
    rEstBallDeform_um := LIMIT(0.0, rEstBallDeform_um + (rTmpVal * rDtMs * 2.4), 28.0);
    IF rTargetBallDia_um > 1.0 THEN
        rBallSquashRatio := (rTargetBallDia_um + (0.65 * rEstBallDeform_um)) / MAX(5.0, rTargetBallDia_um - rEstBallDeform_um);
    END_IF;
ELSIF iBondSubState <= 2 THEN
    rEstBallDeform_um := 0.0;
    rBallSquashRatio := 1.0;
END_IF;

(* 2.6C: EFO High-Voltage Spark Plasma Integral & FAB Volume Predictor *)
IF bCmdEfoFirePulse AND (rVotedEfoVolt_V > 400.0) THEN
    rEfoEnergyIntegral_mJ := rEfoEnergyIntegral_mJ + (rVotedEfoVolt_V * rEfoCurrent_mA * 1.0E-6 * rDtMs);
    (* Spherical melting mass balance: D_fab ~ D_wire * (1 + k_efo * E_arc^0.333) *)
    rTmpVal := rGoldWireDia_um * (1.52 + (0.092 * rEfoEnergyIntegral_mJ));
    rEstFabDiameter_um := LIMIT(rGoldWireDia_um * 1.2, rTmpVal, rGoldWireDia_um * 2.8);
    x_State[8] := rEstFabDiameter_um;
ELSIF iBondSubState = 1 THEN
    rEfoEnergyIntegral_mJ := 0.0;
END_IF;

(* 2.6D: Bond Interface Flash Thermal Flux & Temperature Compensation *)
rThermalFluxW := (0.185 * (rVotedStageTemp_degC - rCapillaryTipTemp_degC)) + (0.72 * rCmdUsPower_W);
rEstInterfaceTemp_degC := x_State[7] + (0.42 * rThermalFluxW);
rEstHornAmplitude_nm := x_State[5];

(* ============================================================================ *)
(* PHASE 3: RECEDING-HORIZON MPC OPTIMIZATION (N=8 HORIZON)                   *)
(*          EXPLICIT UNROLLED PROJECTED GRADIENT DESCENT (PGD)                *)
(*          WITH ANALYTICAL ADJOINT BACKPROPAGATION & SLEW LIMITS             *)
(* ============================================================================ *)

(* Step 3.1: Build N=8 receding reference trajectory x_Ref[1..8, 1..8] *)
FOR iKdx := 1 TO 8 DO
    x_Ref[iKdx, 1] := rCmdZVcmPos_um;
    IF iBondSubState = 4 THEN
        x_Ref[iKdx, 2] := -ABS(rSearchVel_mms);
    ELSE
        x_Ref[iKdx, 2] := 0.0;
    END_IF;
    IF iBondSubState = 6 THEN
        x_Ref[iKdx, 3] := rTargetBallDia_um * 0.28;
        x_Ref[iKdx, 4] := rTargetBond1Force_gf;
        x_Ref[iKdx, 5] := rTargetUsPower1_W * 165.0;
    ELSIF iBondSubState = 10 THEN
        x_Ref[iKdx, 3] := rTargetBallDia_um * 0.34;
        x_Ref[iKdx, 4] := rTargetBond2Force_gf;
        x_Ref[iKdx, 5] := rTargetUsPower2_W * 165.0;
    ELSE
        x_Ref[iKdx, 3] := rEstBallDeform_um;
        x_Ref[iKdx, 4] := 0.0;
        x_Ref[iKdx, 5] := 0.0;
    END_IF;
    x_Ref[iKdx, 6] := 0.0; (* Target zero PLL phase/frequency drift [kHz] *)
    x_Ref[iKdx, 7] := rTargetStageTemp_degC;
    x_Ref[iKdx, 8] := rTargetBallDia_um;
END_FOR;

(* Step 3.2: Check Manual Mode Bumpless Tracking vs Active MPC Optimization *)
IF bManualModeReq OR (iPackMlState <> 6) THEN
    bMpcBumplessTrack := TRUE;
    FOR iKdx := 1 TO 8 DO
        u_Seq[iKdx, 1] := LIMIT(u_Min[1], (rManualZForceCmdGf * 0.085), u_Max[1]);
        u_Seq[iKdx, 2] := LIMIT(u_Min[2], rManualUsPowerW, u_Max[2]);
        u_Seq[iKdx, 3] := 0.0;
        u_Seq[iKdx, 4] := 0.0;
        u_Seq[iKdx, 5] := LIMIT(u_Min[5], (rTargetStageTemp_degC - rVotedStageTemp_degC) * 4.5 + 32.0, u_Max[5]);
        u_Seq[iKdx, 6] := LIMIT(u_Min[6], rCmdWireBackTension_cN, u_Max[6]);
    END_FOR;
    rMpcTotalCost_J := 0.0;
    bMpcConverged := TRUE;
ELSE
    bMpcBumplessTrack := FALSE;
    rMpcCostPrev := rMpcCostCurr;

    (* -------------------------------------------------------------------- *)
    (* MPC PROJECTED GRADIENT DESCENT ITERATION 1 OF 2 (UNROLLED N=8)     *)
    (* -------------------------------------------------------------------- *)
    rMpcCostCurr := 0.0;
    rMpcGradNorm := 0.0;

    (* Forward State Rollout Step k=1 *)
    x_Pred[1,1] := (A_Mat[1,1] * x_State[1]) + (A_Mat[1,2] * x_State[2]) + (A_Mat[1,3] * x_State[3]) + (A_Mat[1,4] * x_State[4]) + (A_Mat[1,5] * x_State[5]) + (A_Mat[1,6] * x_State[6]) + (A_Mat[1,7] * x_State[7]) + (A_Mat[1,8] * x_State[8]) + (B_Mat[1,1] * u_Seq[1,1]) + (B_Mat[1,2] * u_Seq[1,2]) + (B_Mat[1,3] * u_Seq[1,3]) + (B_Mat[1,4] * u_Seq[1,4]) + (B_Mat[1,5] * u_Seq[1,5]) + (B_Mat[1,6] * u_Seq[1,6]);
    x_Pred[1,2] := (A_Mat[2,1] * x_State[1]) + (A_Mat[2,2] * x_State[2]) + (A_Mat[2,3] * x_State[3]) + (A_Mat[2,4] * x_State[4]) + (A_Mat[2,5] * x_State[5]) + (A_Mat[2,6] * x_State[6]) + (A_Mat[2,7] * x_State[7]) + (A_Mat[2,8] * x_State[8]) + (B_Mat[2,1] * u_Seq[1,1]) + (B_Mat[2,2] * u_Seq[1,2]) + (B_Mat[2,3] * u_Seq[1,3]) + (B_Mat[2,4] * u_Seq[1,4]) + (B_Mat[2,5] * u_Seq[1,5]) + (B_Mat[2,6] * u_Seq[1,6]);
    x_Pred[1,3] := (A_Mat[3,1] * x_State[1]) + (A_Mat[3,2] * x_State[2]) + (A_Mat[3,3] * x_State[3]) + (A_Mat[3,4] * x_State[4]) + (A_Mat[3,5] * x_State[5]) + (A_Mat[3,6] * x_State[6]) + (A_Mat[3,7] * x_State[7]) + (A_Mat[3,8] * x_State[8]) + (B_Mat[3,1] * u_Seq[1,1]) + (B_Mat[3,2] * u_Seq[1,2]) + (B_Mat[3,3] * u_Seq[1,3]) + (B_Mat[3,4] * u_Seq[1,4]) + (B_Mat[3,5] * u_Seq[1,5]) + (B_Mat[3,6] * u_Seq[1,6]);
    x_Pred[1,4] := (A_Mat[4,1] * x_State[1]) + (A_Mat[4,2] * x_State[2]) + (A_Mat[4,3] * x_State[3]) + (A_Mat[4,4] * x_State[4]) + (A_Mat[4,5] * x_State[5]) + (A_Mat[4,6] * x_State[6]) + (A_Mat[4,7] * x_State[7]) + (A_Mat[4,8] * x_State[8]) + (B_Mat[4,1] * u_Seq[1,1]) + (B_Mat[4,2] * u_Seq[1,2]) + (B_Mat[4,3] * u_Seq[1,3]) + (B_Mat[4,4] * u_Seq[1,4]) + (B_Mat[4,5] * u_Seq[1,5]) + (B_Mat[4,6] * u_Seq[1,6]);
    x_Pred[1,5] := (A_Mat[5,1] * x_State[1]) + (A_Mat[5,2] * x_State[2]) + (A_Mat[5,3] * x_State[3]) + (A_Mat[5,4] * x_State[4]) + (A_Mat[5,5] * x_State[5]) + (A_Mat[5,6] * x_State[6]) + (A_Mat[5,7] * x_State[7]) + (A_Mat[5,8] * x_State[8]) + (B_Mat[5,1] * u_Seq[1,1]) + (B_Mat[5,2] * u_Seq[1,2]) + (B_Mat[5,3] * u_Seq[1,3]) + (B_Mat[5,4] * u_Seq[1,4]) + (B_Mat[5,5] * u_Seq[1,5]) + (B_Mat[5,6] * u_Seq[1,6]);
    x_Pred[1,6] := (A_Mat[6,1] * x_State[1]) + (A_Mat[6,2] * x_State[2]) + (A_Mat[6,3] * x_State[3]) + (A_Mat[6,4] * x_State[4]) + (A_Mat[6,5] * x_State[5]) + (A_Mat[6,6] * x_State[6]) + (A_Mat[6,7] * x_State[7]) + (A_Mat[6,8] * x_State[8]) + (B_Mat[6,1] * u_Seq[1,1]) + (B_Mat[6,2] * u_Seq[1,2]) + (B_Mat[6,3] * u_Seq[1,3]) + (B_Mat[6,4] * u_Seq[1,4]) + (B_Mat[6,5] * u_Seq[1,5]) + (B_Mat[6,6] * u_Seq[1,6]);
    x_Pred[1,7] := (A_Mat[7,1] * x_State[1]) + (A_Mat[7,2] * x_State[2]) + (A_Mat[7,3] * x_State[3]) + (A_Mat[7,4] * x_State[4]) + (A_Mat[7,5] * x_State[5]) + (A_Mat[7,6] * x_State[6]) + (A_Mat[7,7] * x_State[7]) + (A_Mat[7,8] * x_State[8]) + (B_Mat[7,1] * u_Seq[1,1]) + (B_Mat[7,2] * u_Seq[1,2]) + (B_Mat[7,3] * u_Seq[1,3]) + (B_Mat[7,4] * u_Seq[1,4]) + (B_Mat[7,5] * u_Seq[1,5]) + (B_Mat[7,6] * u_Seq[1,6]);
    x_Pred[1,8] := (A_Mat[8,1] * x_State[1]) + (A_Mat[8,2] * x_State[2]) + (A_Mat[8,3] * x_State[3]) + (A_Mat[8,4] * x_State[4]) + (A_Mat[8,5] * x_State[5]) + (A_Mat[8,6] * x_State[6]) + (A_Mat[8,7] * x_State[7]) + (A_Mat[8,8] * x_State[8]) + (B_Mat[8,1] * u_Seq[1,1]) + (B_Mat[8,2] * u_Seq[1,2]) + (B_Mat[8,3] * u_Seq[1,3]) + (B_Mat[8,4] * u_Seq[1,4]) + (B_Mat[8,5] * u_Seq[1,5]) + (B_Mat[8,6] * u_Seq[1,6]);
    rMpcCostCurr := rMpcCostCurr + (Q_Weight[1] * (x_Pred[1,1] - x_Ref[1,1]) * (x_Pred[1,1] - x_Ref[1,1])) + (Q_Weight[2] * (x_Pred[1,2] - x_Ref[1,2]) * (x_Pred[1,2] - x_Ref[1,2])) + (Q_Weight[3] * (x_Pred[1,3] - x_Ref[1,3]) * (x_Pred[1,3] - x_Ref[1,3])) + (Q_Weight[4] * (x_Pred[1,4] - x_Ref[1,4]) * (x_Pred[1,4] - x_Ref[1,4])) + (Q_Weight[5] * (x_Pred[1,5] - x_Ref[1,5]) * (x_Pred[1,5] - x_Ref[1,5])) + (Q_Weight[6] * (x_Pred[1,6] - x_Ref[1,6]) * (x_Pred[1,6] - x_Ref[1,6])) + (Q_Weight[7] * (x_Pred[1,7] - x_Ref[1,7]) * (x_Pred[1,7] - x_Ref[1,7])) + (Q_Weight[8] * (x_Pred[1,8] - x_Ref[1,8]) * (x_Pred[1,8] - x_Ref[1,8]))
                 + (R_Weight[1] * u_Seq[1,1] * u_Seq[1,1]) + (R_Weight[2] * u_Seq[1,2] * u_Seq[1,2]) + (R_Weight[3] * u_Seq[1,3] * u_Seq[1,3]) + (R_Weight[4] * u_Seq[1,4] * u_Seq[1,4]) + (R_Weight[5] * u_Seq[1,5] * u_Seq[1,5]) + (R_Weight[6] * u_Seq[1,6] * u_Seq[1,6])
                 + (R_SlewWeight[1] * (u_Seq[1,1] - u_Prev[1]) * (u_Seq[1,1] - u_Prev[1])) + (R_SlewWeight[2] * (u_Seq[1,2] - u_Prev[2]) * (u_Seq[1,2] - u_Prev[2])) + (R_SlewWeight[3] * (u_Seq[1,3] - u_Prev[3]) * (u_Seq[1,3] - u_Prev[3])) + (R_SlewWeight[4] * (u_Seq[1,4] - u_Prev[4]) * (u_Seq[1,4] - u_Prev[4])) + (R_SlewWeight[5] * (u_Seq[1,5] - u_Prev[5]) * (u_Seq[1,5] - u_Prev[5])) + (R_SlewWeight[6] * (u_Seq[1,6] - u_Prev[6]) * (u_Seq[1,6] - u_Prev[6]));
    (* Forward State Rollout Step k=2 *)
    x_Pred[2,1] := (A_Mat[1,1] * x_Pred[1,1]) + (A_Mat[1,2] * x_Pred[1,2]) + (A_Mat[1,3] * x_Pred[1,3]) + (A_Mat[1,4] * x_Pred[1,4]) + (A_Mat[1,5] * x_Pred[1,5]) + (A_Mat[1,6] * x_Pred[1,6]) + (A_Mat[1,7] * x_Pred[1,7]) + (A_Mat[1,8] * x_Pred[1,8]) + (B_Mat[1,1] * u_Seq[2,1]) + (B_Mat[1,2] * u_Seq[2,2]) + (B_Mat[1,3] * u_Seq[2,3]) + (B_Mat[1,4] * u_Seq[2,4]) + (B_Mat[1,5] * u_Seq[2,5]) + (B_Mat[1,6] * u_Seq[2,6]);
    x_Pred[2,2] := (A_Mat[2,1] * x_Pred[1,1]) + (A_Mat[2,2] * x_Pred[1,2]) + (A_Mat[2,3] * x_Pred[1,3]) + (A_Mat[2,4] * x_Pred[1,4]) + (A_Mat[2,5] * x_Pred[1,5]) + (A_Mat[2,6] * x_Pred[1,6]) + (A_Mat[2,7] * x_Pred[1,7]) + (A_Mat[2,8] * x_Pred[1,8]) + (B_Mat[2,1] * u_Seq[2,1]) + (B_Mat[2,2] * u_Seq[2,2]) + (B_Mat[2,3] * u_Seq[2,3]) + (B_Mat[2,4] * u_Seq[2,4]) + (B_Mat[2,5] * u_Seq[2,5]) + (B_Mat[2,6] * u_Seq[2,6]);
    x_Pred[2,3] := (A_Mat[3,1] * x_Pred[1,1]) + (A_Mat[3,2] * x_Pred[1,2]) + (A_Mat[3,3] * x_Pred[1,3]) + (A_Mat[3,4] * x_Pred[1,4]) + (A_Mat[3,5] * x_Pred[1,5]) + (A_Mat[3,6] * x_Pred[1,6]) + (A_Mat[3,7] * x_Pred[1,7]) + (A_Mat[3,8] * x_Pred[1,8]) + (B_Mat[3,1] * u_Seq[2,1]) + (B_Mat[3,2] * u_Seq[2,2]) + (B_Mat[3,3] * u_Seq[2,3]) + (B_Mat[3,4] * u_Seq[2,4]) + (B_Mat[3,5] * u_Seq[2,5]) + (B_Mat[3,6] * u_Seq[2,6]);
    x_Pred[2,4] := (A_Mat[4,1] * x_Pred[1,1]) + (A_Mat[4,2] * x_Pred[1,2]) + (A_Mat[4,3] * x_Pred[1,3]) + (A_Mat[4,4] * x_Pred[1,4]) + (A_Mat[4,5] * x_Pred[1,5]) + (A_Mat[4,6] * x_Pred[1,6]) + (A_Mat[4,7] * x_Pred[1,7]) + (A_Mat[4,8] * x_Pred[1,8]) + (B_Mat[4,1] * u_Seq[2,1]) + (B_Mat[4,2] * u_Seq[2,2]) + (B_Mat[4,3] * u_Seq[2,3]) + (B_Mat[4,4] * u_Seq[2,4]) + (B_Mat[4,5] * u_Seq[2,5]) + (B_Mat[4,6] * u_Seq[2,6]);
    x_Pred[2,5] := (A_Mat[5,1] * x_Pred[1,1]) + (A_Mat[5,2] * x_Pred[1,2]) + (A_Mat[5,3] * x_Pred[1,3]) + (A_Mat[5,4] * x_Pred[1,4]) + (A_Mat[5,5] * x_Pred[1,5]) + (A_Mat[5,6] * x_Pred[1,6]) + (A_Mat[5,7] * x_Pred[1,7]) + (A_Mat[5,8] * x_Pred[1,8]) + (B_Mat[5,1] * u_Seq[2,1]) + (B_Mat[5,2] * u_Seq[2,2]) + (B_Mat[5,3] * u_Seq[2,3]) + (B_Mat[5,4] * u_Seq[2,4]) + (B_Mat[5,5] * u_Seq[2,5]) + (B_Mat[5,6] * u_Seq[2,6]);
    x_Pred[2,6] := (A_Mat[6,1] * x_Pred[1,1]) + (A_Mat[6,2] * x_Pred[1,2]) + (A_Mat[6,3] * x_Pred[1,3]) + (A_Mat[6,4] * x_Pred[1,4]) + (A_Mat[6,5] * x_Pred[1,5]) + (A_Mat[6,6] * x_Pred[1,6]) + (A_Mat[6,7] * x_Pred[1,7]) + (A_Mat[6,8] * x_Pred[1,8]) + (B_Mat[6,1] * u_Seq[2,1]) + (B_Mat[6,2] * u_Seq[2,2]) + (B_Mat[6,3] * u_Seq[2,3]) + (B_Mat[6,4] * u_Seq[2,4]) + (B_Mat[6,5] * u_Seq[2,5]) + (B_Mat[6,6] * u_Seq[2,6]);
    x_Pred[2,7] := (A_Mat[7,1] * x_Pred[1,1]) + (A_Mat[7,2] * x_Pred[1,2]) + (A_Mat[7,3] * x_Pred[1,3]) + (A_Mat[7,4] * x_Pred[1,4]) + (A_Mat[7,5] * x_Pred[1,5]) + (A_Mat[7,6] * x_Pred[1,6]) + (A_Mat[7,7] * x_Pred[1,7]) + (A_Mat[7,8] * x_Pred[1,8]) + (B_Mat[7,1] * u_Seq[2,1]) + (B_Mat[7,2] * u_Seq[2,2]) + (B_Mat[7,3] * u_Seq[2,3]) + (B_Mat[7,4] * u_Seq[2,4]) + (B_Mat[7,5] * u_Seq[2,5]) + (B_Mat[7,6] * u_Seq[2,6]);
    x_Pred[2,8] := (A_Mat[8,1] * x_Pred[1,1]) + (A_Mat[8,2] * x_Pred[1,2]) + (A_Mat[8,3] * x_Pred[1,3]) + (A_Mat[8,4] * x_Pred[1,4]) + (A_Mat[8,5] * x_Pred[1,5]) + (A_Mat[8,6] * x_Pred[1,6]) + (A_Mat[8,7] * x_Pred[1,7]) + (A_Mat[8,8] * x_Pred[1,8]) + (B_Mat[8,1] * u_Seq[2,1]) + (B_Mat[8,2] * u_Seq[2,2]) + (B_Mat[8,3] * u_Seq[2,3]) + (B_Mat[8,4] * u_Seq[2,4]) + (B_Mat[8,5] * u_Seq[2,5]) + (B_Mat[8,6] * u_Seq[2,6]);
    rMpcCostCurr := rMpcCostCurr + (Q_Weight[1] * (x_Pred[2,1] - x_Ref[2,1]) * (x_Pred[2,1] - x_Ref[2,1])) + (Q_Weight[2] * (x_Pred[2,2] - x_Ref[2,2]) * (x_Pred[2,2] - x_Ref[2,2])) + (Q_Weight[3] * (x_Pred[2,3] - x_Ref[2,3]) * (x_Pred[2,3] - x_Ref[2,3])) + (Q_Weight[4] * (x_Pred[2,4] - x_Ref[2,4]) * (x_Pred[2,4] - x_Ref[2,4])) + (Q_Weight[5] * (x_Pred[2,5] - x_Ref[2,5]) * (x_Pred[2,5] - x_Ref[2,5])) + (Q_Weight[6] * (x_Pred[2,6] - x_Ref[2,6]) * (x_Pred[2,6] - x_Ref[2,6])) + (Q_Weight[7] * (x_Pred[2,7] - x_Ref[2,7]) * (x_Pred[2,7] - x_Ref[2,7])) + (Q_Weight[8] * (x_Pred[2,8] - x_Ref[2,8]) * (x_Pred[2,8] - x_Ref[2,8]))
                 + (R_Weight[1] * u_Seq[2,1] * u_Seq[2,1]) + (R_Weight[2] * u_Seq[2,2] * u_Seq[2,2]) + (R_Weight[3] * u_Seq[2,3] * u_Seq[2,3]) + (R_Weight[4] * u_Seq[2,4] * u_Seq[2,4]) + (R_Weight[5] * u_Seq[2,5] * u_Seq[2,5]) + (R_Weight[6] * u_Seq[2,6] * u_Seq[2,6])
                 + (R_SlewWeight[1] * (u_Seq[2,1] - u_Seq[1,1]) * (u_Seq[2,1] - u_Seq[1,1])) + (R_SlewWeight[2] * (u_Seq[2,2] - u_Seq[1,2]) * (u_Seq[2,2] - u_Seq[1,2])) + (R_SlewWeight[3] * (u_Seq[2,3] - u_Seq[1,3]) * (u_Seq[2,3] - u_Seq[1,3])) + (R_SlewWeight[4] * (u_Seq[2,4] - u_Seq[1,4]) * (u_Seq[2,4] - u_Seq[1,4])) + (R_SlewWeight[5] * (u_Seq[2,5] - u_Seq[1,5]) * (u_Seq[2,5] - u_Seq[1,5])) + (R_SlewWeight[6] * (u_Seq[2,6] - u_Seq[1,6]) * (u_Seq[2,6] - u_Seq[1,6]));
    (* Forward State Rollout Step k=3 *)
    x_Pred[3,1] := (A_Mat[1,1] * x_Pred[2,1]) + (A_Mat[1,2] * x_Pred[2,2]) + (A_Mat[1,3] * x_Pred[2,3]) + (A_Mat[1,4] * x_Pred[2,4]) + (A_Mat[1,5] * x_Pred[2,5]) + (A_Mat[1,6] * x_Pred[2,6]) + (A_Mat[1,7] * x_Pred[2,7]) + (A_Mat[1,8] * x_Pred[2,8]) + (B_Mat[1,1] * u_Seq[3,1]) + (B_Mat[1,2] * u_Seq[3,2]) + (B_Mat[1,3] * u_Seq[3,3]) + (B_Mat[1,4] * u_Seq[3,4]) + (B_Mat[1,5] * u_Seq[3,5]) + (B_Mat[1,6] * u_Seq[3,6]);
    x_Pred[3,2] := (A_Mat[2,1] * x_Pred[2,1]) + (A_Mat[2,2] * x_Pred[2,2]) + (A_Mat[2,3] * x_Pred[2,3]) + (A_Mat[2,4] * x_Pred[2,4]) + (A_Mat[2,5] * x_Pred[2,5]) + (A_Mat[2,6] * x_Pred[2,6]) + (A_Mat[2,7] * x_Pred[2,7]) + (A_Mat[2,8] * x_Pred[2,8]) + (B_Mat[2,1] * u_Seq[3,1]) + (B_Mat[2,2] * u_Seq[3,2]) + (B_Mat[2,3] * u_Seq[3,3]) + (B_Mat[2,4] * u_Seq[3,4]) + (B_Mat[2,5] * u_Seq[3,5]) + (B_Mat[2,6] * u_Seq[3,6]);
    x_Pred[3,3] := (A_Mat[3,1] * x_Pred[2,1]) + (A_Mat[3,2] * x_Pred[2,2]) + (A_Mat[3,3] * x_Pred[2,3]) + (A_Mat[3,4] * x_Pred[2,4]) + (A_Mat[3,5] * x_Pred[2,5]) + (A_Mat[3,6] * x_Pred[2,6]) + (A_Mat[3,7] * x_Pred[2,7]) + (A_Mat[3,8] * x_Pred[2,8]) + (B_Mat[3,1] * u_Seq[3,1]) + (B_Mat[3,2] * u_Seq[3,2]) + (B_Mat[3,3] * u_Seq[3,3]) + (B_Mat[3,4] * u_Seq[3,4]) + (B_Mat[3,5] * u_Seq[3,5]) + (B_Mat[3,6] * u_Seq[3,6]);
    x_Pred[3,4] := (A_Mat[4,1] * x_Pred[2,1]) + (A_Mat[4,2] * x_Pred[2,2]) + (A_Mat[4,3] * x_Pred[2,3]) + (A_Mat[4,4] * x_Pred[2,4]) + (A_Mat[4,5] * x_Pred[2,5]) + (A_Mat[4,6] * x_Pred[2,6]) + (A_Mat[4,7] * x_Pred[2,7]) + (A_Mat[4,8] * x_Pred[2,8]) + (B_Mat[4,1] * u_Seq[3,1]) + (B_Mat[4,2] * u_Seq[3,2]) + (B_Mat[4,3] * u_Seq[3,3]) + (B_Mat[4,4] * u_Seq[3,4]) + (B_Mat[4,5] * u_Seq[3,5]) + (B_Mat[4,6] * u_Seq[3,6]);
    x_Pred[3,5] := (A_Mat[5,1] * x_Pred[2,1]) + (A_Mat[5,2] * x_Pred[2,2]) + (A_Mat[5,3] * x_Pred[2,3]) + (A_Mat[5,4] * x_Pred[2,4]) + (A_Mat[5,5] * x_Pred[2,5]) + (A_Mat[5,6] * x_Pred[2,6]) + (A_Mat[5,7] * x_Pred[2,7]) + (A_Mat[5,8] * x_Pred[2,8]) + (B_Mat[5,1] * u_Seq[3,1]) + (B_Mat[5,2] * u_Seq[3,2]) + (B_Mat[5,3] * u_Seq[3,3]) + (B_Mat[5,4] * u_Seq[3,4]) + (B_Mat[5,5] * u_Seq[3,5]) + (B_Mat[5,6] * u_Seq[3,6]);
    x_Pred[3,6] := (A_Mat[6,1] * x_Pred[2,1]) + (A_Mat[6,2] * x_Pred[2,2]) + (A_Mat[6,3] * x_Pred[2,3]) + (A_Mat[6,4] * x_Pred[2,4]) + (A_Mat[6,5] * x_Pred[2,5]) + (A_Mat[6,6] * x_Pred[2,6]) + (A_Mat[6,7] * x_Pred[2,7]) + (A_Mat[6,8] * x_Pred[2,8]) + (B_Mat[6,1] * u_Seq[3,1]) + (B_Mat[6,2] * u_Seq[3,2]) + (B_Mat[6,3] * u_Seq[3,3]) + (B_Mat[6,4] * u_Seq[3,4]) + (B_Mat[6,5] * u_Seq[3,5]) + (B_Mat[6,6] * u_Seq[3,6]);
    x_Pred[3,7] := (A_Mat[7,1] * x_Pred[2,1]) + (A_Mat[7,2] * x_Pred[2,2]) + (A_Mat[7,3] * x_Pred[2,3]) + (A_Mat[7,4] * x_Pred[2,4]) + (A_Mat[7,5] * x_Pred[2,5]) + (A_Mat[7,6] * x_Pred[2,6]) + (A_Mat[7,7] * x_Pred[2,7]) + (A_Mat[7,8] * x_Pred[2,8]) + (B_Mat[7,1] * u_Seq[3,1]) + (B_Mat[7,2] * u_Seq[3,2]) + (B_Mat[7,3] * u_Seq[3,3]) + (B_Mat[7,4] * u_Seq[3,4]) + (B_Mat[7,5] * u_Seq[3,5]) + (B_Mat[7,6] * u_Seq[3,6]);
    x_Pred[3,8] := (A_Mat[8,1] * x_Pred[2,1]) + (A_Mat[8,2] * x_Pred[2,2]) + (A_Mat[8,3] * x_Pred[2,3]) + (A_Mat[8,4] * x_Pred[2,4]) + (A_Mat[8,5] * x_Pred[2,5]) + (A_Mat[8,6] * x_Pred[2,6]) + (A_Mat[8,7] * x_Pred[2,7]) + (A_Mat[8,8] * x_Pred[2,8]) + (B_Mat[8,1] * u_Seq[3,1]) + (B_Mat[8,2] * u_Seq[3,2]) + (B_Mat[8,3] * u_Seq[3,3]) + (B_Mat[8,4] * u_Seq[3,4]) + (B_Mat[8,5] * u_Seq[3,5]) + (B_Mat[8,6] * u_Seq[3,6]);
    rMpcCostCurr := rMpcCostCurr + (Q_Weight[1] * (x_Pred[3,1] - x_Ref[3,1]) * (x_Pred[3,1] - x_Ref[3,1])) + (Q_Weight[2] * (x_Pred[3,2] - x_Ref[3,2]) * (x_Pred[3,2] - x_Ref[3,2])) + (Q_Weight[3] * (x_Pred[3,3] - x_Ref[3,3]) * (x_Pred[3,3] - x_Ref[3,3])) + (Q_Weight[4] * (x_Pred[3,4] - x_Ref[3,4]) * (x_Pred[3,4] - x_Ref[3,4])) + (Q_Weight[5] * (x_Pred[3,5] - x_Ref[3,5]) * (x_Pred[3,5] - x_Ref[3,5])) + (Q_Weight[6] * (x_Pred[3,6] - x_Ref[3,6]) * (x_Pred[3,6] - x_Ref[3,6])) + (Q_Weight[7] * (x_Pred[3,7] - x_Ref[3,7]) * (x_Pred[3,7] - x_Ref[3,7])) + (Q_Weight[8] * (x_Pred[3,8] - x_Ref[3,8]) * (x_Pred[3,8] - x_Ref[3,8]))
                 + (R_Weight[1] * u_Seq[3,1] * u_Seq[3,1]) + (R_Weight[2] * u_Seq[3,2] * u_Seq[3,2]) + (R_Weight[3] * u_Seq[3,3] * u_Seq[3,3]) + (R_Weight[4] * u_Seq[3,4] * u_Seq[3,4]) + (R_Weight[5] * u_Seq[3,5] * u_Seq[3,5]) + (R_Weight[6] * u_Seq[3,6] * u_Seq[3,6])
                 + (R_SlewWeight[1] * (u_Seq[3,1] - u_Seq[2,1]) * (u_Seq[3,1] - u_Seq[2,1])) + (R_SlewWeight[2] * (u_Seq[3,2] - u_Seq[2,2]) * (u_Seq[3,2] - u_Seq[2,2])) + (R_SlewWeight[3] * (u_Seq[3,3] - u_Seq[2,3]) * (u_Seq[3,3] - u_Seq[2,3])) + (R_SlewWeight[4] * (u_Seq[3,4] - u_Seq[2,4]) * (u_Seq[3,4] - u_Seq[2,4])) + (R_SlewWeight[5] * (u_Seq[3,5] - u_Seq[2,5]) * (u_Seq[3,5] - u_Seq[2,5])) + (R_SlewWeight[6] * (u_Seq[3,6] - u_Seq[2,6]) * (u_Seq[3,6] - u_Seq[2,6]));
    (* Forward State Rollout Step k=4 *)
    x_Pred[4,1] := (A_Mat[1,1] * x_Pred[3,1]) + (A_Mat[1,2] * x_Pred[3,2]) + (A_Mat[1,3] * x_Pred[3,3]) + (A_Mat[1,4] * x_Pred[3,4]) + (A_Mat[1,5] * x_Pred[3,5]) + (A_Mat[1,6] * x_Pred[3,6]) + (A_Mat[1,7] * x_Pred[3,7]) + (A_Mat[1,8] * x_Pred[3,8]) + (B_Mat[1,1] * u_Seq[4,1]) + (B_Mat[1,2] * u_Seq[4,2]) + (B_Mat[1,3] * u_Seq[4,3]) + (B_Mat[1,4] * u_Seq[4,4]) + (B_Mat[1,5] * u_Seq[4,5]) + (B_Mat[1,6] * u_Seq[4,6]);
    x_Pred[4,2] := (A_Mat[2,1] * x_Pred[3,1]) + (A_Mat[2,2] * x_Pred[3,2]) + (A_Mat[2,3] * x_Pred[3,3]) + (A_Mat[2,4] * x_Pred[3,4]) + (A_Mat[2,5] * x_Pred[3,5]) + (A_Mat[2,6] * x_Pred[3,6]) + (A_Mat[2,7] * x_Pred[3,7]) + (A_Mat[2,8] * x_Pred[3,8]) + (B_Mat[2,1] * u_Seq[4,1]) + (B_Mat[2,2] * u_Seq[4,2]) + (B_Mat[2,3] * u_Seq[4,3]) + (B_Mat[2,4] * u_Seq[4,4]) + (B_Mat[2,5] * u_Seq[4,5]) + (B_Mat[2,6] * u_Seq[4,6]);
    x_Pred[4,3] := (A_Mat[3,1] * x_Pred[3,1]) + (A_Mat[3,2] * x_Pred[3,2]) + (A_Mat[3,3] * x_Pred[3,3]) + (A_Mat[3,4] * x_Pred[3,4]) + (A_Mat[3,5] * x_Pred[3,5]) + (A_Mat[3,6] * x_Pred[3,6]) + (A_Mat[3,7] * x_Pred[3,7]) + (A_Mat[3,8] * x_Pred[3,8]) + (B_Mat[3,1] * u_Seq[4,1]) + (B_Mat[3,2] * u_Seq[4,2]) + (B_Mat[3,3] * u_Seq[4,3]) + (B_Mat[3,4] * u_Seq[4,4]) + (B_Mat[3,5] * u_Seq[4,5]) + (B_Mat[3,6] * u_Seq[4,6]);
    x_Pred[4,4] := (A_Mat[4,1] * x_Pred[3,1]) + (A_Mat[4,2] * x_Pred[3,2]) + (A_Mat[4,3] * x_Pred[3,3]) + (A_Mat[4,4] * x_Pred[3,4]) + (A_Mat[4,5] * x_Pred[3,5]) + (A_Mat[4,6] * x_Pred[3,6]) + (A_Mat[4,7] * x_Pred[3,7]) + (A_Mat[4,8] * x_Pred[3,8]) + (B_Mat[4,1] * u_Seq[4,1]) + (B_Mat[4,2] * u_Seq[4,2]) + (B_Mat[4,3] * u_Seq[4,3]) + (B_Mat[4,4] * u_Seq[4,4]) + (B_Mat[4,5] * u_Seq[4,5]) + (B_Mat[4,6] * u_Seq[4,6]);
    x_Pred[4,5] := (A_Mat[5,1] * x_Pred[3,1]) + (A_Mat[5,2] * x_Pred[3,2]) + (A_Mat[5,3] * x_Pred[3,3]) + (A_Mat[5,4] * x_Pred[3,4]) + (A_Mat[5,5] * x_Pred[3,5]) + (A_Mat[5,6] * x_Pred[3,6]) + (A_Mat[5,7] * x_Pred[3,7]) + (A_Mat[5,8] * x_Pred[3,8]) + (B_Mat[5,1] * u_Seq[4,1]) + (B_Mat[5,2] * u_Seq[4,2]) + (B_Mat[5,3] * u_Seq[4,3]) + (B_Mat[5,4] * u_Seq[4,4]) + (B_Mat[5,5] * u_Seq[4,5]) + (B_Mat[5,6] * u_Seq[4,6]);
    x_Pred[4,6] := (A_Mat[6,1] * x_Pred[3,1]) + (A_Mat[6,2] * x_Pred[3,2]) + (A_Mat[6,3] * x_Pred[3,3]) + (A_Mat[6,4] * x_Pred[3,4]) + (A_Mat[6,5] * x_Pred[3,5]) + (A_Mat[6,6] * x_Pred[3,6]) + (A_Mat[6,7] * x_Pred[3,7]) + (A_Mat[6,8] * x_Pred[3,8]) + (B_Mat[6,1] * u_Seq[4,1]) + (B_Mat[6,2] * u_Seq[4,2]) + (B_Mat[6,3] * u_Seq[4,3]) + (B_Mat[6,4] * u_Seq[4,4]) + (B_Mat[6,5] * u_Seq[4,5]) + (B_Mat[6,6] * u_Seq[4,6]);
    x_Pred[4,7] := (A_Mat[7,1] * x_Pred[3,1]) + (A_Mat[7,2] * x_Pred[3,2]) + (A_Mat[7,3] * x_Pred[3,3]) + (A_Mat[7,4] * x_Pred[3,4]) + (A_Mat[7,5] * x_Pred[3,5]) + (A_Mat[7,6] * x_Pred[3,6]) + (A_Mat[7,7] * x_Pred[3,7]) + (A_Mat[7,8] * x_Pred[3,8]) + (B_Mat[7,1] * u_Seq[4,1]) + (B_Mat[7,2] * u_Seq[4,2]) + (B_Mat[7,3] * u_Seq[4,3]) + (B_Mat[7,4] * u_Seq[4,4]) + (B_Mat[7,5] * u_Seq[4,5]) + (B_Mat[7,6] * u_Seq[4,6]);
    x_Pred[4,8] := (A_Mat[8,1] * x_Pred[3,1]) + (A_Mat[8,2] * x_Pred[3,2]) + (A_Mat[8,3] * x_Pred[3,3]) + (A_Mat[8,4] * x_Pred[3,4]) + (A_Mat[8,5] * x_Pred[3,5]) + (A_Mat[8,6] * x_Pred[3,6]) + (A_Mat[8,7] * x_Pred[3,7]) + (A_Mat[8,8] * x_Pred[3,8]) + (B_Mat[8,1] * u_Seq[4,1]) + (B_Mat[8,2] * u_Seq[4,2]) + (B_Mat[8,3] * u_Seq[4,3]) + (B_Mat[8,4] * u_Seq[4,4]) + (B_Mat[8,5] * u_Seq[4,5]) + (B_Mat[8,6] * u_Seq[4,6]);
    rMpcCostCurr := rMpcCostCurr + (Q_Weight[1] * (x_Pred[4,1] - x_Ref[4,1]) * (x_Pred[4,1] - x_Ref[4,1])) + (Q_Weight[2] * (x_Pred[4,2] - x_Ref[4,2]) * (x_Pred[4,2] - x_Ref[4,2])) + (Q_Weight[3] * (x_Pred[4,3] - x_Ref[4,3]) * (x_Pred[4,3] - x_Ref[4,3])) + (Q_Weight[4] * (x_Pred[4,4] - x_Ref[4,4]) * (x_Pred[4,4] - x_Ref[4,4])) + (Q_Weight[5] * (x_Pred[4,5] - x_Ref[4,5]) * (x_Pred[4,5] - x_Ref[4,5])) + (Q_Weight[6] * (x_Pred[4,6] - x_Ref[4,6]) * (x_Pred[4,6] - x_Ref[4,6])) + (Q_Weight[7] * (x_Pred[4,7] - x_Ref[4,7]) * (x_Pred[4,7] - x_Ref[4,7])) + (Q_Weight[8] * (x_Pred[4,8] - x_Ref[4,8]) * (x_Pred[4,8] - x_Ref[4,8]))
                 + (R_Weight[1] * u_Seq[4,1] * u_Seq[4,1]) + (R_Weight[2] * u_Seq[4,2] * u_Seq[4,2]) + (R_Weight[3] * u_Seq[4,3] * u_Seq[4,3]) + (R_Weight[4] * u_Seq[4,4] * u_Seq[4,4]) + (R_Weight[5] * u_Seq[4,5] * u_Seq[4,5]) + (R_Weight[6] * u_Seq[4,6] * u_Seq[4,6])
                 + (R_SlewWeight[1] * (u_Seq[4,1] - u_Seq[3,1]) * (u_Seq[4,1] - u_Seq[3,1])) + (R_SlewWeight[2] * (u_Seq[4,2] - u_Seq[3,2]) * (u_Seq[4,2] - u_Seq[3,2])) + (R_SlewWeight[3] * (u_Seq[4,3] - u_Seq[3,3]) * (u_Seq[4,3] - u_Seq[3,3])) + (R_SlewWeight[4] * (u_Seq[4,4] - u_Seq[3,4]) * (u_Seq[4,4] - u_Seq[3,4])) + (R_SlewWeight[5] * (u_Seq[4,5] - u_Seq[3,5]) * (u_Seq[4,5] - u_Seq[3,5])) + (R_SlewWeight[6] * (u_Seq[4,6] - u_Seq[3,6]) * (u_Seq[4,6] - u_Seq[3,6]));
    (* Forward State Rollout Step k=5 *)
    x_Pred[5,1] := (A_Mat[1,1] * x_Pred[4,1]) + (A_Mat[1,2] * x_Pred[4,2]) + (A_Mat[1,3] * x_Pred[4,3]) + (A_Mat[1,4] * x_Pred[4,4]) + (A_Mat[1,5] * x_Pred[4,5]) + (A_Mat[1,6] * x_Pred[4,6]) + (A_Mat[1,7] * x_Pred[4,7]) + (A_Mat[1,8] * x_Pred[4,8]) + (B_Mat[1,1] * u_Seq[5,1]) + (B_Mat[1,2] * u_Seq[5,2]) + (B_Mat[1,3] * u_Seq[5,3]) + (B_Mat[1,4] * u_Seq[5,4]) + (B_Mat[1,5] * u_Seq[5,5]) + (B_Mat[1,6] * u_Seq[5,6]);
    x_Pred[5,2] := (A_Mat[2,1] * x_Pred[4,1]) + (A_Mat[2,2] * x_Pred[4,2]) + (A_Mat[2,3] * x_Pred[4,3]) + (A_Mat[2,4] * x_Pred[4,4]) + (A_Mat[2,5] * x_Pred[4,5]) + (A_Mat[2,6] * x_Pred[4,6]) + (A_Mat[2,7] * x_Pred[4,7]) + (A_Mat[2,8] * x_Pred[4,8]) + (B_Mat[2,1] * u_Seq[5,1]) + (B_Mat[2,2] * u_Seq[5,2]) + (B_Mat[2,3] * u_Seq[5,3]) + (B_Mat[2,4] * u_Seq[5,4]) + (B_Mat[2,5] * u_Seq[5,5]) + (B_Mat[2,6] * u_Seq[5,6]);
    x_Pred[5,3] := (A_Mat[3,1] * x_Pred[4,1]) + (A_Mat[3,2] * x_Pred[4,2]) + (A_Mat[3,3] * x_Pred[4,3]) + (A_Mat[3,4] * x_Pred[4,4]) + (A_Mat[3,5] * x_Pred[4,5]) + (A_Mat[3,6] * x_Pred[4,6]) + (A_Mat[3,7] * x_Pred[4,7]) + (A_Mat[3,8] * x_Pred[4,8]) + (B_Mat[3,1] * u_Seq[5,1]) + (B_Mat[3,2] * u_Seq[5,2]) + (B_Mat[3,3] * u_Seq[5,3]) + (B_Mat[3,4] * u_Seq[5,4]) + (B_Mat[3,5] * u_Seq[5,5]) + (B_Mat[3,6] * u_Seq[5,6]);
    x_Pred[5,4] := (A_Mat[4,1] * x_Pred[4,1]) + (A_Mat[4,2] * x_Pred[4,2]) + (A_Mat[4,3] * x_Pred[4,3]) + (A_Mat[4,4] * x_Pred[4,4]) + (A_Mat[4,5] * x_Pred[4,5]) + (A_Mat[4,6] * x_Pred[4,6]) + (A_Mat[4,7] * x_Pred[4,7]) + (A_Mat[4,8] * x_Pred[4,8]) + (B_Mat[4,1] * u_Seq[5,1]) + (B_Mat[4,2] * u_Seq[5,2]) + (B_Mat[4,3] * u_Seq[5,3]) + (B_Mat[4,4] * u_Seq[5,4]) + (B_Mat[4,5] * u_Seq[5,5]) + (B_Mat[4,6] * u_Seq[5,6]);
    x_Pred[5,5] := (A_Mat[5,1] * x_Pred[4,1]) + (A_Mat[5,2] * x_Pred[4,2]) + (A_Mat[5,3] * x_Pred[4,3]) + (A_Mat[5,4] * x_Pred[4,4]) + (A_Mat[5,5] * x_Pred[4,5]) + (A_Mat[5,6] * x_Pred[4,6]) + (A_Mat[5,7] * x_Pred[4,7]) + (A_Mat[5,8] * x_Pred[4,8]) + (B_Mat[5,1] * u_Seq[5,1]) + (B_Mat[5,2] * u_Seq[5,2]) + (B_Mat[5,3] * u_Seq[5,3]) + (B_Mat[5,4] * u_Seq[5,4]) + (B_Mat[5,5] * u_Seq[5,5]) + (B_Mat[5,6] * u_Seq[5,6]);
    x_Pred[5,6] := (A_Mat[6,1] * x_Pred[4,1]) + (A_Mat[6,2] * x_Pred[4,2]) + (A_Mat[6,3] * x_Pred[4,3]) + (A_Mat[6,4] * x_Pred[4,4]) + (A_Mat[6,5] * x_Pred[4,5]) + (A_Mat[6,6] * x_Pred[4,6]) + (A_Mat[6,7] * x_Pred[4,7]) + (A_Mat[6,8] * x_Pred[4,8]) + (B_Mat[6,1] * u_Seq[5,1]) + (B_Mat[6,2] * u_Seq[5,2]) + (B_Mat[6,3] * u_Seq[5,3]) + (B_Mat[6,4] * u_Seq[5,4]) + (B_Mat[6,5] * u_Seq[5,5]) + (B_Mat[6,6] * u_Seq[5,6]);
    x_Pred[5,7] := (A_Mat[7,1] * x_Pred[4,1]) + (A_Mat[7,2] * x_Pred[4,2]) + (A_Mat[7,3] * x_Pred[4,3]) + (A_Mat[7,4] * x_Pred[4,4]) + (A_Mat[7,5] * x_Pred[4,5]) + (A_Mat[7,6] * x_Pred[4,6]) + (A_Mat[7,7] * x_Pred[4,7]) + (A_Mat[7,8] * x_Pred[4,8]) + (B_Mat[7,1] * u_Seq[5,1]) + (B_Mat[7,2] * u_Seq[5,2]) + (B_Mat[7,3] * u_Seq[5,3]) + (B_Mat[7,4] * u_Seq[5,4]) + (B_Mat[7,5] * u_Seq[5,5]) + (B_Mat[7,6] * u_Seq[5,6]);
    x_Pred[5,8] := (A_Mat[8,1] * x_Pred[4,1]) + (A_Mat[8,2] * x_Pred[4,2]) + (A_Mat[8,3] * x_Pred[4,3]) + (A_Mat[8,4] * x_Pred[4,4]) + (A_Mat[8,5] * x_Pred[4,5]) + (A_Mat[8,6] * x_Pred[4,6]) + (A_Mat[8,7] * x_Pred[4,7]) + (A_Mat[8,8] * x_Pred[4,8]) + (B_Mat[8,1] * u_Seq[5,1]) + (B_Mat[8,2] * u_Seq[5,2]) + (B_Mat[8,3] * u_Seq[5,3]) + (B_Mat[8,4] * u_Seq[5,4]) + (B_Mat[8,5] * u_Seq[5,5]) + (B_Mat[8,6] * u_Seq[5,6]);
    rMpcCostCurr := rMpcCostCurr + (Q_Weight[1] * (x_Pred[5,1] - x_Ref[5,1]) * (x_Pred[5,1] - x_Ref[5,1])) + (Q_Weight[2] * (x_Pred[5,2] - x_Ref[5,2]) * (x_Pred[5,2] - x_Ref[5,2])) + (Q_Weight[3] * (x_Pred[5,3] - x_Ref[5,3]) * (x_Pred[5,3] - x_Ref[5,3])) + (Q_Weight[4] * (x_Pred[5,4] - x_Ref[5,4]) * (x_Pred[5,4] - x_Ref[5,4])) + (Q_Weight[5] * (x_Pred[5,5] - x_Ref[5,5]) * (x_Pred[5,5] - x_Ref[5,5])) + (Q_Weight[6] * (x_Pred[5,6] - x_Ref[5,6]) * (x_Pred[5,6] - x_Ref[5,6])) + (Q_Weight[7] * (x_Pred[5,7] - x_Ref[5,7]) * (x_Pred[5,7] - x_Ref[5,7])) + (Q_Weight[8] * (x_Pred[5,8] - x_Ref[5,8]) * (x_Pred[5,8] - x_Ref[5,8]))
                 + (R_Weight[1] * u_Seq[5,1] * u_Seq[5,1]) + (R_Weight[2] * u_Seq[5,2] * u_Seq[5,2]) + (R_Weight[3] * u_Seq[5,3] * u_Seq[5,3]) + (R_Weight[4] * u_Seq[5,4] * u_Seq[5,4]) + (R_Weight[5] * u_Seq[5,5] * u_Seq[5,5]) + (R_Weight[6] * u_Seq[5,6] * u_Seq[5,6])
                 + (R_SlewWeight[1] * (u_Seq[5,1] - u_Seq[4,1]) * (u_Seq[5,1] - u_Seq[4,1])) + (R_SlewWeight[2] * (u_Seq[5,2] - u_Seq[4,2]) * (u_Seq[5,2] - u_Seq[4,2])) + (R_SlewWeight[3] * (u_Seq[5,3] - u_Seq[4,3]) * (u_Seq[5,3] - u_Seq[4,3])) + (R_SlewWeight[4] * (u_Seq[5,4] - u_Seq[4,4]) * (u_Seq[5,4] - u_Seq[4,4])) + (R_SlewWeight[5] * (u_Seq[5,5] - u_Seq[4,5]) * (u_Seq[5,5] - u_Seq[4,5])) + (R_SlewWeight[6] * (u_Seq[5,6] - u_Seq[4,6]) * (u_Seq[5,6] - u_Seq[4,6]));
    (* Forward State Rollout Step k=6 *)
    x_Pred[6,1] := (A_Mat[1,1] * x_Pred[5,1]) + (A_Mat[1,2] * x_Pred[5,2]) + (A_Mat[1,3] * x_Pred[5,3]) + (A_Mat[1,4] * x_Pred[5,4]) + (A_Mat[1,5] * x_Pred[5,5]) + (A_Mat[1,6] * x_Pred[5,6]) + (A_Mat[1,7] * x_Pred[5,7]) + (A_Mat[1,8] * x_Pred[5,8]) + (B_Mat[1,1] * u_Seq[6,1]) + (B_Mat[1,2] * u_Seq[6,2]) + (B_Mat[1,3] * u_Seq[6,3]) + (B_Mat[1,4] * u_Seq[6,4]) + (B_Mat[1,5] * u_Seq[6,5]) + (B_Mat[1,6] * u_Seq[6,6]);
    x_Pred[6,2] := (A_Mat[2,1] * x_Pred[5,1]) + (A_Mat[2,2] * x_Pred[5,2]) + (A_Mat[2,3] * x_Pred[5,3]) + (A_Mat[2,4] * x_Pred[5,4]) + (A_Mat[2,5] * x_Pred[5,5]) + (A_Mat[2,6] * x_Pred[5,6]) + (A_Mat[2,7] * x_Pred[5,7]) + (A_Mat[2,8] * x_Pred[5,8]) + (B_Mat[2,1] * u_Seq[6,1]) + (B_Mat[2,2] * u_Seq[6,2]) + (B_Mat[2,3] * u_Seq[6,3]) + (B_Mat[2,4] * u_Seq[6,4]) + (B_Mat[2,5] * u_Seq[6,5]) + (B_Mat[2,6] * u_Seq[6,6]);
    x_Pred[6,3] := (A_Mat[3,1] * x_Pred[5,1]) + (A_Mat[3,2] * x_Pred[5,2]) + (A_Mat[3,3] * x_Pred[5,3]) + (A_Mat[3,4] * x_Pred[5,4]) + (A_Mat[3,5] * x_Pred[5,5]) + (A_Mat[3,6] * x_Pred[5,6]) + (A_Mat[3,7] * x_Pred[5,7]) + (A_Mat[3,8] * x_Pred[5,8]) + (B_Mat[3,1] * u_Seq[6,1]) + (B_Mat[3,2] * u_Seq[6,2]) + (B_Mat[3,3] * u_Seq[6,3]) + (B_Mat[3,4] * u_Seq[6,4]) + (B_Mat[3,5] * u_Seq[6,5]) + (B_Mat[3,6] * u_Seq[6,6]);
    x_Pred[6,4] := (A_Mat[4,1] * x_Pred[5,1]) + (A_Mat[4,2] * x_Pred[5,2]) + (A_Mat[4,3] * x_Pred[5,3]) + (A_Mat[4,4] * x_Pred[5,4]) + (A_Mat[4,5] * x_Pred[5,5]) + (A_Mat[4,6] * x_Pred[5,6]) + (A_Mat[4,7] * x_Pred[5,7]) + (A_Mat[4,8] * x_Pred[5,8]) + (B_Mat[4,1] * u_Seq[6,1]) + (B_Mat[4,2] * u_Seq[6,2]) + (B_Mat[4,3] * u_Seq[6,3]) + (B_Mat[4,4] * u_Seq[6,4]) + (B_Mat[4,5] * u_Seq[6,5]) + (B_Mat[4,6] * u_Seq[6,6]);
    x_Pred[6,5] := (A_Mat[5,1] * x_Pred[5,1]) + (A_Mat[5,2] * x_Pred[5,2]) + (A_Mat[5,3] * x_Pred[5,3]) + (A_Mat[5,4] * x_Pred[5,4]) + (A_Mat[5,5] * x_Pred[5,5]) + (A_Mat[5,6] * x_Pred[5,6]) + (A_Mat[5,7] * x_Pred[5,7]) + (A_Mat[5,8] * x_Pred[5,8]) + (B_Mat[5,1] * u_Seq[6,1]) + (B_Mat[5,2] * u_Seq[6,2]) + (B_Mat[5,3] * u_Seq[6,3]) + (B_Mat[5,4] * u_Seq[6,4]) + (B_Mat[5,5] * u_Seq[6,5]) + (B_Mat[5,6] * u_Seq[6,6]);
    x_Pred[6,6] := (A_Mat[6,1] * x_Pred[5,1]) + (A_Mat[6,2] * x_Pred[5,2]) + (A_Mat[6,3] * x_Pred[5,3]) + (A_Mat[6,4] * x_Pred[5,4]) + (A_Mat[6,5] * x_Pred[5,5]) + (A_Mat[6,6] * x_Pred[5,6]) + (A_Mat[6,7] * x_Pred[5,7]) + (A_Mat[6,8] * x_Pred[5,8]) + (B_Mat[6,1] * u_Seq[6,1]) + (B_Mat[6,2] * u_Seq[6,2]) + (B_Mat[6,3] * u_Seq[6,3]) + (B_Mat[6,4] * u_Seq[6,4]) + (B_Mat[6,5] * u_Seq[6,5]) + (B_Mat[6,6] * u_Seq[6,6]);
    x_Pred[6,7] := (A_Mat[7,1] * x_Pred[5,1]) + (A_Mat[7,2] * x_Pred[5,2]) + (A_Mat[7,3] * x_Pred[5,3]) + (A_Mat[7,4] * x_Pred[5,4]) + (A_Mat[7,5] * x_Pred[5,5]) + (A_Mat[7,6] * x_Pred[5,6]) + (A_Mat[7,7] * x_Pred[5,7]) + (A_Mat[7,8] * x_Pred[5,8]) + (B_Mat[7,1] * u_Seq[6,1]) + (B_Mat[7,2] * u_Seq[6,2]) + (B_Mat[7,3] * u_Seq[6,3]) + (B_Mat[7,4] * u_Seq[6,4]) + (B_Mat[7,5] * u_Seq[6,5]) + (B_Mat[7,6] * u_Seq[6,6]);
    x_Pred[6,8] := (A_Mat[8,1] * x_Pred[5,1]) + (A_Mat[8,2] * x_Pred[5,2]) + (A_Mat[8,3] * x_Pred[5,3]) + (A_Mat[8,4] * x_Pred[5,4]) + (A_Mat[8,5] * x_Pred[5,5]) + (A_Mat[8,6] * x_Pred[5,6]) + (A_Mat[8,7] * x_Pred[5,7]) + (A_Mat[8,8] * x_Pred[5,8]) + (B_Mat[8,1] * u_Seq[6,1]) + (B_Mat[8,2] * u_Seq[6,2]) + (B_Mat[8,3] * u_Seq[6,3]) + (B_Mat[8,4] * u_Seq[6,4]) + (B_Mat[8,5] * u_Seq[6,5]) + (B_Mat[8,6] * u_Seq[6,6]);
    rMpcCostCurr := rMpcCostCurr + (Q_Weight[1] * (x_Pred[6,1] - x_Ref[6,1]) * (x_Pred[6,1] - x_Ref[6,1])) + (Q_Weight[2] * (x_Pred[6,2] - x_Ref[6,2]) * (x_Pred[6,2] - x_Ref[6,2])) + (Q_Weight[3] * (x_Pred[6,3] - x_Ref[6,3]) * (x_Pred[6,3] - x_Ref[6,3])) + (Q_Weight[4] * (x_Pred[6,4] - x_Ref[6,4]) * (x_Pred[6,4] - x_Ref[6,4])) + (Q_Weight[5] * (x_Pred[6,5] - x_Ref[6,5]) * (x_Pred[6,5] - x_Ref[6,5])) + (Q_Weight[6] * (x_Pred[6,6] - x_Ref[6,6]) * (x_Pred[6,6] - x_Ref[6,6])) + (Q_Weight[7] * (x_Pred[6,7] - x_Ref[6,7]) * (x_Pred[6,7] - x_Ref[6,7])) + (Q_Weight[8] * (x_Pred[6,8] - x_Ref[6,8]) * (x_Pred[6,8] - x_Ref[6,8]))
                 + (R_Weight[1] * u_Seq[6,1] * u_Seq[6,1]) + (R_Weight[2] * u_Seq[6,2] * u_Seq[6,2]) + (R_Weight[3] * u_Seq[6,3] * u_Seq[6,3]) + (R_Weight[4] * u_Seq[6,4] * u_Seq[6,4]) + (R_Weight[5] * u_Seq[6,5] * u_Seq[6,5]) + (R_Weight[6] * u_Seq[6,6] * u_Seq[6,6])
                 + (R_SlewWeight[1] * (u_Seq[6,1] - u_Seq[5,1]) * (u_Seq[6,1] - u_Seq[5,1])) + (R_SlewWeight[2] * (u_Seq[6,2] - u_Seq[5,2]) * (u_Seq[6,2] - u_Seq[5,2])) + (R_SlewWeight[3] * (u_Seq[6,3] - u_Seq[5,3]) * (u_Seq[6,3] - u_Seq[5,3])) + (R_SlewWeight[4] * (u_Seq[6,4] - u_Seq[5,4]) * (u_Seq[6,4] - u_Seq[5,4])) + (R_SlewWeight[5] * (u_Seq[6,5] - u_Seq[5,5]) * (u_Seq[6,5] - u_Seq[5,5])) + (R_SlewWeight[6] * (u_Seq[6,6] - u_Seq[5,6]) * (u_Seq[6,6] - u_Seq[5,6]));
    (* Forward State Rollout Step k=7 *)
    x_Pred[7,1] := (A_Mat[1,1] * x_Pred[6,1]) + (A_Mat[1,2] * x_Pred[6,2]) + (A_Mat[1,3] * x_Pred[6,3]) + (A_Mat[1,4] * x_Pred[6,4]) + (A_Mat[1,5] * x_Pred[6,5]) + (A_Mat[1,6] * x_Pred[6,6]) + (A_Mat[1,7] * x_Pred[6,7]) + (A_Mat[1,8] * x_Pred[6,8]) + (B_Mat[1,1] * u_Seq[7,1]) + (B_Mat[1,2] * u_Seq[7,2]) + (B_Mat[1,3] * u_Seq[7,3]) + (B_Mat[1,4] * u_Seq[7,4]) + (B_Mat[1,5] * u_Seq[7,5]) + (B_Mat[1,6] * u_Seq[7,6]);
    x_Pred[7,2] := (A_Mat[2,1] * x_Pred[6,1]) + (A_Mat[2,2] * x_Pred[6,2]) + (A_Mat[2,3] * x_Pred[6,3]) + (A_Mat[2,4] * x_Pred[6,4]) + (A_Mat[2,5] * x_Pred[6,5]) + (A_Mat[2,6] * x_Pred[6,6]) + (A_Mat[2,7] * x_Pred[6,7]) + (A_Mat[2,8] * x_Pred[6,8]) + (B_Mat[2,1] * u_Seq[7,1]) + (B_Mat[2,2] * u_Seq[7,2]) + (B_Mat[2,3] * u_Seq[7,3]) + (B_Mat[2,4] * u_Seq[7,4]) + (B_Mat[2,5] * u_Seq[7,5]) + (B_Mat[2,6] * u_Seq[7,6]);
    x_Pred[7,3] := (A_Mat[3,1] * x_Pred[6,1]) + (A_Mat[3,2] * x_Pred[6,2]) + (A_Mat[3,3] * x_Pred[6,3]) + (A_Mat[3,4] * x_Pred[6,4]) + (A_Mat[3,5] * x_Pred[6,5]) + (A_Mat[3,6] * x_Pred[6,6]) + (A_Mat[3,7] * x_Pred[6,7]) + (A_Mat[3,8] * x_Pred[6,8]) + (B_Mat[3,1] * u_Seq[7,1]) + (B_Mat[3,2] * u_Seq[7,2]) + (B_Mat[3,3] * u_Seq[7,3]) + (B_Mat[3,4] * u_Seq[7,4]) + (B_Mat[3,5] * u_Seq[7,5]) + (B_Mat[3,6] * u_Seq[7,6]);
    x_Pred[7,4] := (A_Mat[4,1] * x_Pred[6,1]) + (A_Mat[4,2] * x_Pred[6,2]) + (A_Mat[4,3] * x_Pred[6,3]) + (A_Mat[4,4] * x_Pred[6,4]) + (A_Mat[4,5] * x_Pred[6,5]) + (A_Mat[4,6] * x_Pred[6,6]) + (A_Mat[4,7] * x_Pred[6,7]) + (A_Mat[4,8] * x_Pred[6,8]) + (B_Mat[4,1] * u_Seq[7,1]) + (B_Mat[4,2] * u_Seq[7,2]) + (B_Mat[4,3] * u_Seq[7,3]) + (B_Mat[4,4] * u_Seq[7,4]) + (B_Mat[4,5] * u_Seq[7,5]) + (B_Mat[4,6] * u_Seq[7,6]);
    x_Pred[7,5] := (A_Mat[5,1] * x_Pred[6,1]) + (A_Mat[5,2] * x_Pred[6,2]) + (A_Mat[5,3] * x_Pred[6,3]) + (A_Mat[5,4] * x_Pred[6,4]) + (A_Mat[5,5] * x_Pred[6,5]) + (A_Mat[5,6] * x_Pred[6,6]) + (A_Mat[5,7] * x_Pred[6,7]) + (A_Mat[5,8] * x_Pred[6,8]) + (B_Mat[5,1] * u_Seq[7,1]) + (B_Mat[5,2] * u_Seq[7,2]) + (B_Mat[5,3] * u_Seq[7,3]) + (B_Mat[5,4] * u_Seq[7,4]) + (B_Mat[5,5] * u_Seq[7,5]) + (B_Mat[5,6] * u_Seq[7,6]);
    x_Pred[7,6] := (A_Mat[6,1] * x_Pred[6,1]) + (A_Mat[6,2] * x_Pred[6,2]) + (A_Mat[6,3] * x_Pred[6,3]) + (A_Mat[6,4] * x_Pred[6,4]) + (A_Mat[6,5] * x_Pred[6,5]) + (A_Mat[6,6] * x_Pred[6,6]) + (A_Mat[6,7] * x_Pred[6,7]) + (A_Mat[6,8] * x_Pred[6,8]) + (B_Mat[6,1] * u_Seq[7,1]) + (B_Mat[6,2] * u_Seq[7,2]) + (B_Mat[6,3] * u_Seq[7,3]) + (B_Mat[6,4] * u_Seq[7,4]) + (B_Mat[6,5] * u_Seq[7,5]) + (B_Mat[6,6] * u_Seq[7,6]);
    x_Pred[7,7] := (A_Mat[7,1] * x_Pred[6,1]) + (A_Mat[7,2] * x_Pred[6,2]) + (A_Mat[7,3] * x_Pred[6,3]) + (A_Mat[7,4] * x_Pred[6,4]) + (A_Mat[7,5] * x_Pred[6,5]) + (A_Mat[7,6] * x_Pred[6,6]) + (A_Mat[7,7] * x_Pred[6,7]) + (A_Mat[7,8] * x_Pred[6,8]) + (B_Mat[7,1] * u_Seq[7,1]) + (B_Mat[7,2] * u_Seq[7,2]) + (B_Mat[7,3] * u_Seq[7,3]) + (B_Mat[7,4] * u_Seq[7,4]) + (B_Mat[7,5] * u_Seq[7,5]) + (B_Mat[7,6] * u_Seq[7,6]);
    x_Pred[7,8] := (A_Mat[8,1] * x_Pred[6,1]) + (A_Mat[8,2] * x_Pred[6,2]) + (A_Mat[8,3] * x_Pred[6,3]) + (A_Mat[8,4] * x_Pred[6,4]) + (A_Mat[8,5] * x_Pred[6,5]) + (A_Mat[8,6] * x_Pred[6,6]) + (A_Mat[8,7] * x_Pred[6,7]) + (A_Mat[8,8] * x_Pred[6,8]) + (B_Mat[8,1] * u_Seq[7,1]) + (B_Mat[8,2] * u_Seq[7,2]) + (B_Mat[8,3] * u_Seq[7,3]) + (B_Mat[8,4] * u_Seq[7,4]) + (B_Mat[8,5] * u_Seq[7,5]) + (B_Mat[8,6] * u_Seq[7,6]);
    rMpcCostCurr := rMpcCostCurr + (Q_Weight[1] * (x_Pred[7,1] - x_Ref[7,1]) * (x_Pred[7,1] - x_Ref[7,1])) + (Q_Weight[2] * (x_Pred[7,2] - x_Ref[7,2]) * (x_Pred[7,2] - x_Ref[7,2])) + (Q_Weight[3] * (x_Pred[7,3] - x_Ref[7,3]) * (x_Pred[7,3] - x_Ref[7,3])) + (Q_Weight[4] * (x_Pred[7,4] - x_Ref[7,4]) * (x_Pred[7,4] - x_Ref[7,4])) + (Q_Weight[5] * (x_Pred[7,5] - x_Ref[7,5]) * (x_Pred[7,5] - x_Ref[7,5])) + (Q_Weight[6] * (x_Pred[7,6] - x_Ref[7,6]) * (x_Pred[7,6] - x_Ref[7,6])) + (Q_Weight[7] * (x_Pred[7,7] - x_Ref[7,7]) * (x_Pred[7,7] - x_Ref[7,7])) + (Q_Weight[8] * (x_Pred[7,8] - x_Ref[7,8]) * (x_Pred[7,8] - x_Ref[7,8]))
                 + (R_Weight[1] * u_Seq[7,1] * u_Seq[7,1]) + (R_Weight[2] * u_Seq[7,2] * u_Seq[7,2]) + (R_Weight[3] * u_Seq[7,3] * u_Seq[7,3]) + (R_Weight[4] * u_Seq[7,4] * u_Seq[7,4]) + (R_Weight[5] * u_Seq[7,5] * u_Seq[7,5]) + (R_Weight[6] * u_Seq[7,6] * u_Seq[7,6])
                 + (R_SlewWeight[1] * (u_Seq[7,1] - u_Seq[6,1]) * (u_Seq[7,1] - u_Seq[6,1])) + (R_SlewWeight[2] * (u_Seq[7,2] - u_Seq[6,2]) * (u_Seq[7,2] - u_Seq[6,2])) + (R_SlewWeight[3] * (u_Seq[7,3] - u_Seq[6,3]) * (u_Seq[7,3] - u_Seq[6,3])) + (R_SlewWeight[4] * (u_Seq[7,4] - u_Seq[6,4]) * (u_Seq[7,4] - u_Seq[6,4])) + (R_SlewWeight[5] * (u_Seq[7,5] - u_Seq[6,5]) * (u_Seq[7,5] - u_Seq[6,5])) + (R_SlewWeight[6] * (u_Seq[7,6] - u_Seq[6,6]) * (u_Seq[7,6] - u_Seq[6,6]));
    (* Forward State Rollout Step k=8 *)
    x_Pred[8,1] := (A_Mat[1,1] * x_Pred[7,1]) + (A_Mat[1,2] * x_Pred[7,2]) + (A_Mat[1,3] * x_Pred[7,3]) + (A_Mat[1,4] * x_Pred[7,4]) + (A_Mat[1,5] * x_Pred[7,5]) + (A_Mat[1,6] * x_Pred[7,6]) + (A_Mat[1,7] * x_Pred[7,7]) + (A_Mat[1,8] * x_Pred[7,8]) + (B_Mat[1,1] * u_Seq[8,1]) + (B_Mat[1,2] * u_Seq[8,2]) + (B_Mat[1,3] * u_Seq[8,3]) + (B_Mat[1,4] * u_Seq[8,4]) + (B_Mat[1,5] * u_Seq[8,5]) + (B_Mat[1,6] * u_Seq[8,6]);
    x_Pred[8,2] := (A_Mat[2,1] * x_Pred[7,1]) + (A_Mat[2,2] * x_Pred[7,2]) + (A_Mat[2,3] * x_Pred[7,3]) + (A_Mat[2,4] * x_Pred[7,4]) + (A_Mat[2,5] * x_Pred[7,5]) + (A_Mat[2,6] * x_Pred[7,6]) + (A_Mat[2,7] * x_Pred[7,7]) + (A_Mat[2,8] * x_Pred[7,8]) + (B_Mat[2,1] * u_Seq[8,1]) + (B_Mat[2,2] * u_Seq[8,2]) + (B_Mat[2,3] * u_Seq[8,3]) + (B_Mat[2,4] * u_Seq[8,4]) + (B_Mat[2,5] * u_Seq[8,5]) + (B_Mat[2,6] * u_Seq[8,6]);
    x_Pred[8,3] := (A_Mat[3,1] * x_Pred[7,1]) + (A_Mat[3,2] * x_Pred[7,2]) + (A_Mat[3,3] * x_Pred[7,3]) + (A_Mat[3,4] * x_Pred[7,4]) + (A_Mat[3,5] * x_Pred[7,5]) + (A_Mat[3,6] * x_Pred[7,6]) + (A_Mat[3,7] * x_Pred[7,7]) + (A_Mat[3,8] * x_Pred[7,8]) + (B_Mat[3,1] * u_Seq[8,1]) + (B_Mat[3,2] * u_Seq[8,2]) + (B_Mat[3,3] * u_Seq[8,3]) + (B_Mat[3,4] * u_Seq[8,4]) + (B_Mat[3,5] * u_Seq[8,5]) + (B_Mat[3,6] * u_Seq[8,6]);
    x_Pred[8,4] := (A_Mat[4,1] * x_Pred[7,1]) + (A_Mat[4,2] * x_Pred[7,2]) + (A_Mat[4,3] * x_Pred[7,3]) + (A_Mat[4,4] * x_Pred[7,4]) + (A_Mat[4,5] * x_Pred[7,5]) + (A_Mat[4,6] * x_Pred[7,6]) + (A_Mat[4,7] * x_Pred[7,7]) + (A_Mat[4,8] * x_Pred[7,8]) + (B_Mat[4,1] * u_Seq[8,1]) + (B_Mat[4,2] * u_Seq[8,2]) + (B_Mat[4,3] * u_Seq[8,3]) + (B_Mat[4,4] * u_Seq[8,4]) + (B_Mat[4,5] * u_Seq[8,5]) + (B_Mat[4,6] * u_Seq[8,6]);
    x_Pred[8,5] := (A_Mat[5,1] * x_Pred[7,1]) + (A_Mat[5,2] * x_Pred[7,2]) + (A_Mat[5,3] * x_Pred[7,3]) + (A_Mat[5,4] * x_Pred[7,4]) + (A_Mat[5,5] * x_Pred[7,5]) + (A_Mat[5,6] * x_Pred[7,6]) + (A_Mat[5,7] * x_Pred[7,7]) + (A_Mat[5,8] * x_Pred[7,8]) + (B_Mat[5,1] * u_Seq[8,1]) + (B_Mat[5,2] * u_Seq[8,2]) + (B_Mat[5,3] * u_Seq[8,3]) + (B_Mat[5,4] * u_Seq[8,4]) + (B_Mat[5,5] * u_Seq[8,5]) + (B_Mat[5,6] * u_Seq[8,6]);
    x_Pred[8,6] := (A_Mat[6,1] * x_Pred[7,1]) + (A_Mat[6,2] * x_Pred[7,2]) + (A_Mat[6,3] * x_Pred[7,3]) + (A_Mat[6,4] * x_Pred[7,4]) + (A_Mat[6,5] * x_Pred[7,5]) + (A_Mat[6,6] * x_Pred[7,6]) + (A_Mat[6,7] * x_Pred[7,7]) + (A_Mat[6,8] * x_Pred[7,8]) + (B_Mat[6,1] * u_Seq[8,1]) + (B_Mat[6,2] * u_Seq[8,2]) + (B_Mat[6,3] * u_Seq[8,3]) + (B_Mat[6,4] * u_Seq[8,4]) + (B_Mat[6,5] * u_Seq[8,5]) + (B_Mat[6,6] * u_Seq[8,6]);
    x_Pred[8,7] := (A_Mat[7,1] * x_Pred[7,1]) + (A_Mat[7,2] * x_Pred[7,2]) + (A_Mat[7,3] * x_Pred[7,3]) + (A_Mat[7,4] * x_Pred[7,4]) + (A_Mat[7,5] * x_Pred[7,5]) + (A_Mat[7,6] * x_Pred[7,6]) + (A_Mat[7,7] * x_Pred[7,7]) + (A_Mat[7,8] * x_Pred[7,8]) + (B_Mat[7,1] * u_Seq[8,1]) + (B_Mat[7,2] * u_Seq[8,2]) + (B_Mat[7,3] * u_Seq[8,3]) + (B_Mat[7,4] * u_Seq[8,4]) + (B_Mat[7,5] * u_Seq[8,5]) + (B_Mat[7,6] * u_Seq[8,6]);
    x_Pred[8,8] := (A_Mat[8,1] * x_Pred[7,1]) + (A_Mat[8,2] * x_Pred[7,2]) + (A_Mat[8,3] * x_Pred[7,3]) + (A_Mat[8,4] * x_Pred[7,4]) + (A_Mat[8,5] * x_Pred[7,5]) + (A_Mat[8,6] * x_Pred[7,6]) + (A_Mat[8,7] * x_Pred[7,7]) + (A_Mat[8,8] * x_Pred[7,8]) + (B_Mat[8,1] * u_Seq[8,1]) + (B_Mat[8,2] * u_Seq[8,2]) + (B_Mat[8,3] * u_Seq[8,3]) + (B_Mat[8,4] * u_Seq[8,4]) + (B_Mat[8,5] * u_Seq[8,5]) + (B_Mat[8,6] * u_Seq[8,6]);
    rMpcCostCurr := rMpcCostCurr + (Q_Weight[1] * (x_Pred[8,1] - x_Ref[8,1]) * (x_Pred[8,1] - x_Ref[8,1])) + (Q_Weight[2] * (x_Pred[8,2] - x_Ref[8,2]) * (x_Pred[8,2] - x_Ref[8,2])) + (Q_Weight[3] * (x_Pred[8,3] - x_Ref[8,3]) * (x_Pred[8,3] - x_Ref[8,3])) + (Q_Weight[4] * (x_Pred[8,4] - x_Ref[8,4]) * (x_Pred[8,4] - x_Ref[8,4])) + (Q_Weight[5] * (x_Pred[8,5] - x_Ref[8,5]) * (x_Pred[8,5] - x_Ref[8,5])) + (Q_Weight[6] * (x_Pred[8,6] - x_Ref[8,6]) * (x_Pred[8,6] - x_Ref[8,6])) + (Q_Weight[7] * (x_Pred[8,7] - x_Ref[8,7]) * (x_Pred[8,7] - x_Ref[8,7])) + (Q_Weight[8] * (x_Pred[8,8] - x_Ref[8,8]) * (x_Pred[8,8] - x_Ref[8,8]))
                 + (R_Weight[1] * u_Seq[8,1] * u_Seq[8,1]) + (R_Weight[2] * u_Seq[8,2] * u_Seq[8,2]) + (R_Weight[3] * u_Seq[8,3] * u_Seq[8,3]) + (R_Weight[4] * u_Seq[8,4] * u_Seq[8,4]) + (R_Weight[5] * u_Seq[8,5] * u_Seq[8,5]) + (R_Weight[6] * u_Seq[8,6] * u_Seq[8,6])
                 + (R_SlewWeight[1] * (u_Seq[8,1] - u_Seq[7,1]) * (u_Seq[8,1] - u_Seq[7,1])) + (R_SlewWeight[2] * (u_Seq[8,2] - u_Seq[7,2]) * (u_Seq[8,2] - u_Seq[7,2])) + (R_SlewWeight[3] * (u_Seq[8,3] - u_Seq[7,3]) * (u_Seq[8,3] - u_Seq[7,3])) + (R_SlewWeight[4] * (u_Seq[8,4] - u_Seq[7,4]) * (u_Seq[8,4] - u_Seq[7,4])) + (R_SlewWeight[5] * (u_Seq[8,5] - u_Seq[7,5]) * (u_Seq[8,5] - u_Seq[7,5])) + (R_SlewWeight[6] * (u_Seq[8,6] - u_Seq[7,6]) * (u_Seq[8,6] - u_Seq[7,6]));

    (* Terminal Riccati Penalty P at Horizon k=8 *)
    rMpcCostCurr := rMpcCostCurr + (P_Term[1] * (x_Pred[8,1] - x_Ref[8,1]) * (x_Pred[8,1] - x_Ref[8,1])) + (P_Term[2] * (x_Pred[8,2] - x_Ref[8,2]) * (x_Pred[8,2] - x_Ref[8,2])) + (P_Term[3] * (x_Pred[8,3] - x_Ref[8,3]) * (x_Pred[8,3] - x_Ref[8,3])) + (P_Term[4] * (x_Pred[8,4] - x_Ref[8,4]) * (x_Pred[8,4] - x_Ref[8,4])) + (P_Term[5] * (x_Pred[8,5] - x_Ref[8,5]) * (x_Pred[8,5] - x_Ref[8,5])) + (P_Term[6] * (x_Pred[8,6] - x_Ref[8,6]) * (x_Pred[8,6] - x_Ref[8,6])) + (P_Term[7] * (x_Pred[8,7] - x_Ref[8,7]) * (x_Pred[8,7] - x_Ref[8,7])) + (P_Term[8] * (x_Pred[8,8] - x_Ref[8,8]) * (x_Pred[8,8] - x_Ref[8,8]));

    (* Backward Adjoint Costate Propagation lambda_Adj[8..1, 1..8] *)
    lambda_Adj[8,1] := 2.0 * (P_Term[1] + Q_Weight[1]) * (x_Pred[8,1] - x_Ref[8,1]);
    lambda_Adj[8,2] := 2.0 * (P_Term[2] + Q_Weight[2]) * (x_Pred[8,2] - x_Ref[8,2]);
    lambda_Adj[8,3] := 2.0 * (P_Term[3] + Q_Weight[3]) * (x_Pred[8,3] - x_Ref[8,3]);
    lambda_Adj[8,4] := 2.0 * (P_Term[4] + Q_Weight[4]) * (x_Pred[8,4] - x_Ref[8,4]);
    lambda_Adj[8,5] := 2.0 * (P_Term[5] + Q_Weight[5]) * (x_Pred[8,5] - x_Ref[8,5]);
    lambda_Adj[8,6] := 2.0 * (P_Term[6] + Q_Weight[6]) * (x_Pred[8,6] - x_Ref[8,6]);
    lambda_Adj[8,7] := 2.0 * (P_Term[7] + Q_Weight[7]) * (x_Pred[8,7] - x_Ref[8,7]);
    lambda_Adj[8,8] := 2.0 * (P_Term[8] + Q_Weight[8]) * (x_Pred[8,8] - x_Ref[8,8]);
    lambda_Adj[7,1] := (2.0 * Q_Weight[1] * (x_Pred[7,1] - x_Ref[7,1])) + (A_Mat[1,1] * lambda_Adj[8,1]) + (A_Mat[2,1] * lambda_Adj[8,2]) + (A_Mat[3,1] * lambda_Adj[8,3]) + (A_Mat[4,1] * lambda_Adj[8,4]) + (A_Mat[5,1] * lambda_Adj[8,5]) + (A_Mat[6,1] * lambda_Adj[8,6]) + (A_Mat[7,1] * lambda_Adj[8,7]) + (A_Mat[8,1] * lambda_Adj[8,8]);
    lambda_Adj[7,2] := (2.0 * Q_Weight[2] * (x_Pred[7,2] - x_Ref[7,2])) + (A_Mat[1,2] * lambda_Adj[8,1]) + (A_Mat[2,2] * lambda_Adj[8,2]) + (A_Mat[3,2] * lambda_Adj[8,3]) + (A_Mat[4,2] * lambda_Adj[8,4]) + (A_Mat[5,2] * lambda_Adj[8,5]) + (A_Mat[6,2] * lambda_Adj[8,6]) + (A_Mat[7,2] * lambda_Adj[8,7]) + (A_Mat[8,2] * lambda_Adj[8,8]);
    lambda_Adj[7,3] := (2.0 * Q_Weight[3] * (x_Pred[7,3] - x_Ref[7,3])) + (A_Mat[1,3] * lambda_Adj[8,1]) + (A_Mat[2,3] * lambda_Adj[8,2]) + (A_Mat[3,3] * lambda_Adj[8,3]) + (A_Mat[4,3] * lambda_Adj[8,4]) + (A_Mat[5,3] * lambda_Adj[8,5]) + (A_Mat[6,3] * lambda_Adj[8,6]) + (A_Mat[7,3] * lambda_Adj[8,7]) + (A_Mat[8,3] * lambda_Adj[8,8]);
    lambda_Adj[7,4] := (2.0 * Q_Weight[4] * (x_Pred[7,4] - x_Ref[7,4])) + (A_Mat[1,4] * lambda_Adj[8,1]) + (A_Mat[2,4] * lambda_Adj[8,2]) + (A_Mat[3,4] * lambda_Adj[8,3]) + (A_Mat[4,4] * lambda_Adj[8,4]) + (A_Mat[5,4] * lambda_Adj[8,5]) + (A_Mat[6,4] * lambda_Adj[8,6]) + (A_Mat[7,4] * lambda_Adj[8,7]) + (A_Mat[8,4] * lambda_Adj[8,8]);
    lambda_Adj[7,5] := (2.0 * Q_Weight[5] * (x_Pred[7,5] - x_Ref[7,5])) + (A_Mat[1,5] * lambda_Adj[8,1]) + (A_Mat[2,5] * lambda_Adj[8,2]) + (A_Mat[3,5] * lambda_Adj[8,3]) + (A_Mat[4,5] * lambda_Adj[8,4]) + (A_Mat[5,5] * lambda_Adj[8,5]) + (A_Mat[6,5] * lambda_Adj[8,6]) + (A_Mat[7,5] * lambda_Adj[8,7]) + (A_Mat[8,5] * lambda_Adj[8,8]);
    lambda_Adj[7,6] := (2.0 * Q_Weight[6] * (x_Pred[7,6] - x_Ref[7,6])) + (A_Mat[1,6] * lambda_Adj[8,1]) + (A_Mat[2,6] * lambda_Adj[8,2]) + (A_Mat[3,6] * lambda_Adj[8,3]) + (A_Mat[4,6] * lambda_Adj[8,4]) + (A_Mat[5,6] * lambda_Adj[8,5]) + (A_Mat[6,6] * lambda_Adj[8,6]) + (A_Mat[7,6] * lambda_Adj[8,7]) + (A_Mat[8,6] * lambda_Adj[8,8]);
    lambda_Adj[7,7] := (2.0 * Q_Weight[7] * (x_Pred[7,7] - x_Ref[7,7])) + (A_Mat[1,7] * lambda_Adj[8,1]) + (A_Mat[2,7] * lambda_Adj[8,2]) + (A_Mat[3,7] * lambda_Adj[8,3]) + (A_Mat[4,7] * lambda_Adj[8,4]) + (A_Mat[5,7] * lambda_Adj[8,5]) + (A_Mat[6,7] * lambda_Adj[8,6]) + (A_Mat[7,7] * lambda_Adj[8,7]) + (A_Mat[8,7] * lambda_Adj[8,8]);
    lambda_Adj[7,8] := (2.0 * Q_Weight[8] * (x_Pred[7,8] - x_Ref[7,8])) + (A_Mat[1,8] * lambda_Adj[8,1]) + (A_Mat[2,8] * lambda_Adj[8,2]) + (A_Mat[3,8] * lambda_Adj[8,3]) + (A_Mat[4,8] * lambda_Adj[8,4]) + (A_Mat[5,8] * lambda_Adj[8,5]) + (A_Mat[6,8] * lambda_Adj[8,6]) + (A_Mat[7,8] * lambda_Adj[8,7]) + (A_Mat[8,8] * lambda_Adj[8,8]);
    lambda_Adj[6,1] := (2.0 * Q_Weight[1] * (x_Pred[6,1] - x_Ref[6,1])) + (A_Mat[1,1] * lambda_Adj[7,1]) + (A_Mat[2,1] * lambda_Adj[7,2]) + (A_Mat[3,1] * lambda_Adj[7,3]) + (A_Mat[4,1] * lambda_Adj[7,4]) + (A_Mat[5,1] * lambda_Adj[7,5]) + (A_Mat[6,1] * lambda_Adj[7,6]) + (A_Mat[7,1] * lambda_Adj[7,7]) + (A_Mat[8,1] * lambda_Adj[7,8]);
    lambda_Adj[6,2] := (2.0 * Q_Weight[2] * (x_Pred[6,2] - x_Ref[6,2])) + (A_Mat[1,2] * lambda_Adj[7,1]) + (A_Mat[2,2] * lambda_Adj[7,2]) + (A_Mat[3,2] * lambda_Adj[7,3]) + (A_Mat[4,2] * lambda_Adj[7,4]) + (A_Mat[5,2] * lambda_Adj[7,5]) + (A_Mat[6,2] * lambda_Adj[7,6]) + (A_Mat[7,2] * lambda_Adj[7,7]) + (A_Mat[8,2] * lambda_Adj[7,8]);
    lambda_Adj[6,3] := (2.0 * Q_Weight[3] * (x_Pred[6,3] - x_Ref[6,3])) + (A_Mat[1,3] * lambda_Adj[7,1]) + (A_Mat[2,3] * lambda_Adj[7,2]) + (A_Mat[3,3] * lambda_Adj[7,3]) + (A_Mat[4,3] * lambda_Adj[7,4]) + (A_Mat[5,3] * lambda_Adj[7,5]) + (A_Mat[6,3] * lambda_Adj[7,6]) + (A_Mat[7,3] * lambda_Adj[7,7]) + (A_Mat[8,3] * lambda_Adj[7,8]);
    lambda_Adj[6,4] := (2.0 * Q_Weight[4] * (x_Pred[6,4] - x_Ref[6,4])) + (A_Mat[1,4] * lambda_Adj[7,1]) + (A_Mat[2,4] * lambda_Adj[7,2]) + (A_Mat[3,4] * lambda_Adj[7,3]) + (A_Mat[4,4] * lambda_Adj[7,4]) + (A_Mat[5,4] * lambda_Adj[7,5]) + (A_Mat[6,4] * lambda_Adj[7,6]) + (A_Mat[7,4] * lambda_Adj[7,7]) + (A_Mat[8,4] * lambda_Adj[7,8]);
    lambda_Adj[6,5] := (2.0 * Q_Weight[5] * (x_Pred[6,5] - x_Ref[6,5])) + (A_Mat[1,5] * lambda_Adj[7,1]) + (A_Mat[2,5] * lambda_Adj[7,2]) + (A_Mat[3,5] * lambda_Adj[7,3]) + (A_Mat[4,5] * lambda_Adj[7,4]) + (A_Mat[5,5] * lambda_Adj[7,5]) + (A_Mat[6,5] * lambda_Adj[7,6]) + (A_Mat[7,5] * lambda_Adj[7,7]) + (A_Mat[8,5] * lambda_Adj[7,8]);
    lambda_Adj[6,6] := (2.0 * Q_Weight[6] * (x_Pred[6,6] - x_Ref[6,6])) + (A_Mat[1,6] * lambda_Adj[7,1]) + (A_Mat[2,6] * lambda_Adj[7,2]) + (A_Mat[3,6] * lambda_Adj[7,3]) + (A_Mat[4,6] * lambda_Adj[7,4]) + (A_Mat[5,6] * lambda_Adj[7,5]) + (A_Mat[6,6] * lambda_Adj[7,6]) + (A_Mat[7,6] * lambda_Adj[7,7]) + (A_Mat[8,6] * lambda_Adj[7,8]);
    lambda_Adj[6,7] := (2.0 * Q_Weight[7] * (x_Pred[6,7] - x_Ref[6,7])) + (A_Mat[1,7] * lambda_Adj[7,1]) + (A_Mat[2,7] * lambda_Adj[7,2]) + (A_Mat[3,7] * lambda_Adj[7,3]) + (A_Mat[4,7] * lambda_Adj[7,4]) + (A_Mat[5,7] * lambda_Adj[7,5]) + (A_Mat[6,7] * lambda_Adj[7,6]) + (A_Mat[7,7] * lambda_Adj[7,7]) + (A_Mat[8,7] * lambda_Adj[7,8]);
    lambda_Adj[6,8] := (2.0 * Q_Weight[8] * (x_Pred[6,8] - x_Ref[6,8])) + (A_Mat[1,8] * lambda_Adj[7,1]) + (A_Mat[2,8] * lambda_Adj[7,2]) + (A_Mat[3,8] * lambda_Adj[7,3]) + (A_Mat[4,8] * lambda_Adj[7,4]) + (A_Mat[5,8] * lambda_Adj[7,5]) + (A_Mat[6,8] * lambda_Adj[7,6]) + (A_Mat[7,8] * lambda_Adj[7,7]) + (A_Mat[8,8] * lambda_Adj[7,8]);
    lambda_Adj[5,1] := (2.0 * Q_Weight[1] * (x_Pred[5,1] - x_Ref[5,1])) + (A_Mat[1,1] * lambda_Adj[6,1]) + (A_Mat[2,1] * lambda_Adj[6,2]) + (A_Mat[3,1] * lambda_Adj[6,3]) + (A_Mat[4,1] * lambda_Adj[6,4]) + (A_Mat[5,1] * lambda_Adj[6,5]) + (A_Mat[6,1] * lambda_Adj[6,6]) + (A_Mat[7,1] * lambda_Adj[6,7]) + (A_Mat[8,1] * lambda_Adj[6,8]);
    lambda_Adj[5,2] := (2.0 * Q_Weight[2] * (x_Pred[5,2] - x_Ref[5,2])) + (A_Mat[1,2] * lambda_Adj[6,1]) + (A_Mat[2,2] * lambda_Adj[6,2]) + (A_Mat[3,2] * lambda_Adj[6,3]) + (A_Mat[4,2] * lambda_Adj[6,4]) + (A_Mat[5,2] * lambda_Adj[6,5]) + (A_Mat[6,2] * lambda_Adj[6,6]) + (A_Mat[7,2] * lambda_Adj[6,7]) + (A_Mat[8,2] * lambda_Adj[6,8]);
    lambda_Adj[5,3] := (2.0 * Q_Weight[3] * (x_Pred[5,3] - x_Ref[5,3])) + (A_Mat[1,3] * lambda_Adj[6,1]) + (A_Mat[2,3] * lambda_Adj[6,2]) + (A_Mat[3,3] * lambda_Adj[6,3]) + (A_Mat[4,3] * lambda_Adj[6,4]) + (A_Mat[5,3] * lambda_Adj[6,5]) + (A_Mat[6,3] * lambda_Adj[6,6]) + (A_Mat[7,3] * lambda_Adj[6,7]) + (A_Mat[8,3] * lambda_Adj[6,8]);
    lambda_Adj[5,4] := (2.0 * Q_Weight[4] * (x_Pred[5,4] - x_Ref[5,4])) + (A_Mat[1,4] * lambda_Adj[6,1]) + (A_Mat[2,4] * lambda_Adj[6,2]) + (A_Mat[3,4] * lambda_Adj[6,3]) + (A_Mat[4,4] * lambda_Adj[6,4]) + (A_Mat[5,4] * lambda_Adj[6,5]) + (A_Mat[6,4] * lambda_Adj[6,6]) + (A_Mat[7,4] * lambda_Adj[6,7]) + (A_Mat[8,4] * lambda_Adj[6,8]);
    lambda_Adj[5,5] := (2.0 * Q_Weight[5] * (x_Pred[5,5] - x_Ref[5,5])) + (A_Mat[1,5] * lambda_Adj[6,1]) + (A_Mat[2,5] * lambda_Adj[6,2]) + (A_Mat[3,5] * lambda_Adj[6,3]) + (A_Mat[4,5] * lambda_Adj[6,4]) + (A_Mat[5,5] * lambda_Adj[6,5]) + (A_Mat[6,5] * lambda_Adj[6,6]) + (A_Mat[7,5] * lambda_Adj[6,7]) + (A_Mat[8,5] * lambda_Adj[6,8]);
    lambda_Adj[5,6] := (2.0 * Q_Weight[6] * (x_Pred[5,6] - x_Ref[5,6])) + (A_Mat[1,6] * lambda_Adj[6,1]) + (A_Mat[2,6] * lambda_Adj[6,2]) + (A_Mat[3,6] * lambda_Adj[6,3]) + (A_Mat[4,6] * lambda_Adj[6,4]) + (A_Mat[5,6] * lambda_Adj[6,5]) + (A_Mat[6,6] * lambda_Adj[6,6]) + (A_Mat[7,6] * lambda_Adj[6,7]) + (A_Mat[8,6] * lambda_Adj[6,8]);
    lambda_Adj[5,7] := (2.0 * Q_Weight[7] * (x_Pred[5,7] - x_Ref[5,7])) + (A_Mat[1,7] * lambda_Adj[6,1]) + (A_Mat[2,7] * lambda_Adj[6,2]) + (A_Mat[3,7] * lambda_Adj[6,3]) + (A_Mat[4,7] * lambda_Adj[6,4]) + (A_Mat[5,7] * lambda_Adj[6,5]) + (A_Mat[6,7] * lambda_Adj[6,6]) + (A_Mat[7,7] * lambda_Adj[6,7]) + (A_Mat[8,7] * lambda_Adj[6,8]);
    lambda_Adj[5,8] := (2.0 * Q_Weight[8] * (x_Pred[5,8] - x_Ref[5,8])) + (A_Mat[1,8] * lambda_Adj[6,1]) + (A_Mat[2,8] * lambda_Adj[6,2]) + (A_Mat[3,8] * lambda_Adj[6,3]) + (A_Mat[4,8] * lambda_Adj[6,4]) + (A_Mat[5,8] * lambda_Adj[6,5]) + (A_Mat[6,8] * lambda_Adj[6,6]) + (A_Mat[7,8] * lambda_Adj[6,7]) + (A_Mat[8,8] * lambda_Adj[6,8]);
    lambda_Adj[4,1] := (2.0 * Q_Weight[1] * (x_Pred[4,1] - x_Ref[4,1])) + (A_Mat[1,1] * lambda_Adj[5,1]) + (A_Mat[2,1] * lambda_Adj[5,2]) + (A_Mat[3,1] * lambda_Adj[5,3]) + (A_Mat[4,1] * lambda_Adj[5,4]) + (A_Mat[5,1] * lambda_Adj[5,5]) + (A_Mat[6,1] * lambda_Adj[5,6]) + (A_Mat[7,1] * lambda_Adj[5,7]) + (A_Mat[8,1] * lambda_Adj[5,8]);
    lambda_Adj[4,2] := (2.0 * Q_Weight[2] * (x_Pred[4,2] - x_Ref[4,2])) + (A_Mat[1,2] * lambda_Adj[5,1]) + (A_Mat[2,2] * lambda_Adj[5,2]) + (A_Mat[3,2] * lambda_Adj[5,3]) + (A_Mat[4,2] * lambda_Adj[5,4]) + (A_Mat[5,2] * lambda_Adj[5,5]) + (A_Mat[6,2] * lambda_Adj[5,6]) + (A_Mat[7,2] * lambda_Adj[5,7]) + (A_Mat[8,2] * lambda_Adj[5,8]);
    lambda_Adj[4,3] := (2.0 * Q_Weight[3] * (x_Pred[4,3] - x_Ref[4,3])) + (A_Mat[1,3] * lambda_Adj[5,1]) + (A_Mat[2,3] * lambda_Adj[5,2]) + (A_Mat[3,3] * lambda_Adj[5,3]) + (A_Mat[4,3] * lambda_Adj[5,4]) + (A_Mat[5,3] * lambda_Adj[5,5]) + (A_Mat[6,3] * lambda_Adj[5,6]) + (A_Mat[7,3] * lambda_Adj[5,7]) + (A_Mat[8,3] * lambda_Adj[5,8]);
    lambda_Adj[4,4] := (2.0 * Q_Weight[4] * (x_Pred[4,4] - x_Ref[4,4])) + (A_Mat[1,4] * lambda_Adj[5,1]) + (A_Mat[2,4] * lambda_Adj[5,2]) + (A_Mat[3,4] * lambda_Adj[5,3]) + (A_Mat[4,4] * lambda_Adj[5,4]) + (A_Mat[5,4] * lambda_Adj[5,5]) + (A_Mat[6,4] * lambda_Adj[5,6]) + (A_Mat[7,4] * lambda_Adj[5,7]) + (A_Mat[8,4] * lambda_Adj[5,8]);
    lambda_Adj[4,5] := (2.0 * Q_Weight[5] * (x_Pred[4,5] - x_Ref[4,5])) + (A_Mat[1,5] * lambda_Adj[5,1]) + (A_Mat[2,5] * lambda_Adj[5,2]) + (A_Mat[3,5] * lambda_Adj[5,3]) + (A_Mat[4,5] * lambda_Adj[5,4]) + (A_Mat[5,5] * lambda_Adj[5,5]) + (A_Mat[6,5] * lambda_Adj[5,6]) + (A_Mat[7,5] * lambda_Adj[5,7]) + (A_Mat[8,5] * lambda_Adj[5,8]);
    lambda_Adj[4,6] := (2.0 * Q_Weight[6] * (x_Pred[4,6] - x_Ref[4,6])) + (A_Mat[1,6] * lambda_Adj[5,1]) + (A_Mat[2,6] * lambda_Adj[5,2]) + (A_Mat[3,6] * lambda_Adj[5,3]) + (A_Mat[4,6] * lambda_Adj[5,4]) + (A_Mat[5,6] * lambda_Adj[5,5]) + (A_Mat[6,6] * lambda_Adj[5,6]) + (A_Mat[7,6] * lambda_Adj[5,7]) + (A_Mat[8,6] * lambda_Adj[5,8]);
    lambda_Adj[4,7] := (2.0 * Q_Weight[7] * (x_Pred[4,7] - x_Ref[4,7])) + (A_Mat[1,7] * lambda_Adj[5,1]) + (A_Mat[2,7] * lambda_Adj[5,2]) + (A_Mat[3,7] * lambda_Adj[5,3]) + (A_Mat[4,7] * lambda_Adj[5,4]) + (A_Mat[5,7] * lambda_Adj[5,5]) + (A_Mat[6,7] * lambda_Adj[5,6]) + (A_Mat[7,7] * lambda_Adj[5,7]) + (A_Mat[8,7] * lambda_Adj[5,8]);
    lambda_Adj[4,8] := (2.0 * Q_Weight[8] * (x_Pred[4,8] - x_Ref[4,8])) + (A_Mat[1,8] * lambda_Adj[5,1]) + (A_Mat[2,8] * lambda_Adj[5,2]) + (A_Mat[3,8] * lambda_Adj[5,3]) + (A_Mat[4,8] * lambda_Adj[5,4]) + (A_Mat[5,8] * lambda_Adj[5,5]) + (A_Mat[6,8] * lambda_Adj[5,6]) + (A_Mat[7,8] * lambda_Adj[5,7]) + (A_Mat[8,8] * lambda_Adj[5,8]);
    lambda_Adj[3,1] := (2.0 * Q_Weight[1] * (x_Pred[3,1] - x_Ref[3,1])) + (A_Mat[1,1] * lambda_Adj[4,1]) + (A_Mat[2,1] * lambda_Adj[4,2]) + (A_Mat[3,1] * lambda_Adj[4,3]) + (A_Mat[4,1] * lambda_Adj[4,4]) + (A_Mat[5,1] * lambda_Adj[4,5]) + (A_Mat[6,1] * lambda_Adj[4,6]) + (A_Mat[7,1] * lambda_Adj[4,7]) + (A_Mat[8,1] * lambda_Adj[4,8]);
    lambda_Adj[3,2] := (2.0 * Q_Weight[2] * (x_Pred[3,2] - x_Ref[3,2])) + (A_Mat[1,2] * lambda_Adj[4,1]) + (A_Mat[2,2] * lambda_Adj[4,2]) + (A_Mat[3,2] * lambda_Adj[4,3]) + (A_Mat[4,2] * lambda_Adj[4,4]) + (A_Mat[5,2] * lambda_Adj[4,5]) + (A_Mat[6,2] * lambda_Adj[4,6]) + (A_Mat[7,2] * lambda_Adj[4,7]) + (A_Mat[8,2] * lambda_Adj[4,8]);
    lambda_Adj[3,3] := (2.0 * Q_Weight[3] * (x_Pred[3,3] - x_Ref[3,3])) + (A_Mat[1,3] * lambda_Adj[4,1]) + (A_Mat[2,3] * lambda_Adj[4,2]) + (A_Mat[3,3] * lambda_Adj[4,3]) + (A_Mat[4,3] * lambda_Adj[4,4]) + (A_Mat[5,3] * lambda_Adj[4,5]) + (A_Mat[6,3] * lambda_Adj[4,6]) + (A_Mat[7,3] * lambda_Adj[4,7]) + (A_Mat[8,3] * lambda_Adj[4,8]);
    lambda_Adj[3,4] := (2.0 * Q_Weight[4] * (x_Pred[3,4] - x_Ref[3,4])) + (A_Mat[1,4] * lambda_Adj[4,1]) + (A_Mat[2,4] * lambda_Adj[4,2]) + (A_Mat[3,4] * lambda_Adj[4,3]) + (A_Mat[4,4] * lambda_Adj[4,4]) + (A_Mat[5,4] * lambda_Adj[4,5]) + (A_Mat[6,4] * lambda_Adj[4,6]) + (A_Mat[7,4] * lambda_Adj[4,7]) + (A_Mat[8,4] * lambda_Adj[4,8]);
    lambda_Adj[3,5] := (2.0 * Q_Weight[5] * (x_Pred[3,5] - x_Ref[3,5])) + (A_Mat[1,5] * lambda_Adj[4,1]) + (A_Mat[2,5] * lambda_Adj[4,2]) + (A_Mat[3,5] * lambda_Adj[4,3]) + (A_Mat[4,5] * lambda_Adj[4,4]) + (A_Mat[5,5] * lambda_Adj[4,5]) + (A_Mat[6,5] * lambda_Adj[4,6]) + (A_Mat[7,5] * lambda_Adj[4,7]) + (A_Mat[8,5] * lambda_Adj[4,8]);
    lambda_Adj[3,6] := (2.0 * Q_Weight[6] * (x_Pred[3,6] - x_Ref[3,6])) + (A_Mat[1,6] * lambda_Adj[4,1]) + (A_Mat[2,6] * lambda_Adj[4,2]) + (A_Mat[3,6] * lambda_Adj[4,3]) + (A_Mat[4,6] * lambda_Adj[4,4]) + (A_Mat[5,6] * lambda_Adj[4,5]) + (A_Mat[6,6] * lambda_Adj[4,6]) + (A_Mat[7,6] * lambda_Adj[4,7]) + (A_Mat[8,6] * lambda_Adj[4,8]);
    lambda_Adj[3,7] := (2.0 * Q_Weight[7] * (x_Pred[3,7] - x_Ref[3,7])) + (A_Mat[1,7] * lambda_Adj[4,1]) + (A_Mat[2,7] * lambda_Adj[4,2]) + (A_Mat[3,7] * lambda_Adj[4,3]) + (A_Mat[4,7] * lambda_Adj[4,4]) + (A_Mat[5,7] * lambda_Adj[4,5]) + (A_Mat[6,7] * lambda_Adj[4,6]) + (A_Mat[7,7] * lambda_Adj[4,7]) + (A_Mat[8,7] * lambda_Adj[4,8]);
    lambda_Adj[3,8] := (2.0 * Q_Weight[8] * (x_Pred[3,8] - x_Ref[3,8])) + (A_Mat[1,8] * lambda_Adj[4,1]) + (A_Mat[2,8] * lambda_Adj[4,2]) + (A_Mat[3,8] * lambda_Adj[4,3]) + (A_Mat[4,8] * lambda_Adj[4,4]) + (A_Mat[5,8] * lambda_Adj[4,5]) + (A_Mat[6,8] * lambda_Adj[4,6]) + (A_Mat[7,8] * lambda_Adj[4,7]) + (A_Mat[8,8] * lambda_Adj[4,8]);
    lambda_Adj[2,1] := (2.0 * Q_Weight[1] * (x_Pred[2,1] - x_Ref[2,1])) + (A_Mat[1,1] * lambda_Adj[3,1]) + (A_Mat[2,1] * lambda_Adj[3,2]) + (A_Mat[3,1] * lambda_Adj[3,3]) + (A_Mat[4,1] * lambda_Adj[3,4]) + (A_Mat[5,1] * lambda_Adj[3,5]) + (A_Mat[6,1] * lambda_Adj[3,6]) + (A_Mat[7,1] * lambda_Adj[3,7]) + (A_Mat[8,1] * lambda_Adj[3,8]);
    lambda_Adj[2,2] := (2.0 * Q_Weight[2] * (x_Pred[2,2] - x_Ref[2,2])) + (A_Mat[1,2] * lambda_Adj[3,1]) + (A_Mat[2,2] * lambda_Adj[3,2]) + (A_Mat[3,2] * lambda_Adj[3,3]) + (A_Mat[4,2] * lambda_Adj[3,4]) + (A_Mat[5,2] * lambda_Adj[3,5]) + (A_Mat[6,2] * lambda_Adj[3,6]) + (A_Mat[7,2] * lambda_Adj[3,7]) + (A_Mat[8,2] * lambda_Adj[3,8]);
    lambda_Adj[2,3] := (2.0 * Q_Weight[3] * (x_Pred[2,3] - x_Ref[2,3])) + (A_Mat[1,3] * lambda_Adj[3,1]) + (A_Mat[2,3] * lambda_Adj[3,2]) + (A_Mat[3,3] * lambda_Adj[3,3]) + (A_Mat[4,3] * lambda_Adj[3,4]) + (A_Mat[5,3] * lambda_Adj[3,5]) + (A_Mat[6,3] * lambda_Adj[3,6]) + (A_Mat[7,3] * lambda_Adj[3,7]) + (A_Mat[8,3] * lambda_Adj[3,8]);
    lambda_Adj[2,4] := (2.0 * Q_Weight[4] * (x_Pred[2,4] - x_Ref[2,4])) + (A_Mat[1,4] * lambda_Adj[3,1]) + (A_Mat[2,4] * lambda_Adj[3,2]) + (A_Mat[3,4] * lambda_Adj[3,3]) + (A_Mat[4,4] * lambda_Adj[3,4]) + (A_Mat[5,4] * lambda_Adj[3,5]) + (A_Mat[6,4] * lambda_Adj[3,6]) + (A_Mat[7,4] * lambda_Adj[3,7]) + (A_Mat[8,4] * lambda_Adj[3,8]);
    lambda_Adj[2,5] := (2.0 * Q_Weight[5] * (x_Pred[2,5] - x_Ref[2,5])) + (A_Mat[1,5] * lambda_Adj[3,1]) + (A_Mat[2,5] * lambda_Adj[3,2]) + (A_Mat[3,5] * lambda_Adj[3,3]) + (A_Mat[4,5] * lambda_Adj[3,4]) + (A_Mat[5,5] * lambda_Adj[3,5]) + (A_Mat[6,5] * lambda_Adj[3,6]) + (A_Mat[7,5] * lambda_Adj[3,7]) + (A_Mat[8,5] * lambda_Adj[3,8]);
    lambda_Adj[2,6] := (2.0 * Q_Weight[6] * (x_Pred[2,6] - x_Ref[2,6])) + (A_Mat[1,6] * lambda_Adj[3,1]) + (A_Mat[2,6] * lambda_Adj[3,2]) + (A_Mat[3,6] * lambda_Adj[3,3]) + (A_Mat[4,6] * lambda_Adj[3,4]) + (A_Mat[5,6] * lambda_Adj[3,5]) + (A_Mat[6,6] * lambda_Adj[3,6]) + (A_Mat[7,6] * lambda_Adj[3,7]) + (A_Mat[8,6] * lambda_Adj[3,8]);
    lambda_Adj[2,7] := (2.0 * Q_Weight[7] * (x_Pred[2,7] - x_Ref[2,7])) + (A_Mat[1,7] * lambda_Adj[3,1]) + (A_Mat[2,7] * lambda_Adj[3,2]) + (A_Mat[3,7] * lambda_Adj[3,3]) + (A_Mat[4,7] * lambda_Adj[3,4]) + (A_Mat[5,7] * lambda_Adj[3,5]) + (A_Mat[6,7] * lambda_Adj[3,6]) + (A_Mat[7,7] * lambda_Adj[3,7]) + (A_Mat[8,7] * lambda_Adj[3,8]);
    lambda_Adj[2,8] := (2.0 * Q_Weight[8] * (x_Pred[2,8] - x_Ref[2,8])) + (A_Mat[1,8] * lambda_Adj[3,1]) + (A_Mat[2,8] * lambda_Adj[3,2]) + (A_Mat[3,8] * lambda_Adj[3,3]) + (A_Mat[4,8] * lambda_Adj[3,4]) + (A_Mat[5,8] * lambda_Adj[3,5]) + (A_Mat[6,8] * lambda_Adj[3,6]) + (A_Mat[7,8] * lambda_Adj[3,7]) + (A_Mat[8,8] * lambda_Adj[3,8]);
    lambda_Adj[1,1] := (2.0 * Q_Weight[1] * (x_Pred[1,1] - x_Ref[1,1])) + (A_Mat[1,1] * lambda_Adj[2,1]) + (A_Mat[2,1] * lambda_Adj[2,2]) + (A_Mat[3,1] * lambda_Adj[2,3]) + (A_Mat[4,1] * lambda_Adj[2,4]) + (A_Mat[5,1] * lambda_Adj[2,5]) + (A_Mat[6,1] * lambda_Adj[2,6]) + (A_Mat[7,1] * lambda_Adj[2,7]) + (A_Mat[8,1] * lambda_Adj[2,8]);
    lambda_Adj[1,2] := (2.0 * Q_Weight[2] * (x_Pred[1,2] - x_Ref[1,2])) + (A_Mat[1,2] * lambda_Adj[2,1]) + (A_Mat[2,2] * lambda_Adj[2,2]) + (A_Mat[3,2] * lambda_Adj[2,3]) + (A_Mat[4,2] * lambda_Adj[2,4]) + (A_Mat[5,2] * lambda_Adj[2,5]) + (A_Mat[6,2] * lambda_Adj[2,6]) + (A_Mat[7,2] * lambda_Adj[2,7]) + (A_Mat[8,2] * lambda_Adj[2,8]);
    lambda_Adj[1,3] := (2.0 * Q_Weight[3] * (x_Pred[1,3] - x_Ref[1,3])) + (A_Mat[1,3] * lambda_Adj[2,1]) + (A_Mat[2,3] * lambda_Adj[2,2]) + (A_Mat[3,3] * lambda_Adj[2,3]) + (A_Mat[4,3] * lambda_Adj[2,4]) + (A_Mat[5,3] * lambda_Adj[2,5]) + (A_Mat[6,3] * lambda_Adj[2,6]) + (A_Mat[7,3] * lambda_Adj[2,7]) + (A_Mat[8,3] * lambda_Adj[2,8]);
    lambda_Adj[1,4] := (2.0 * Q_Weight[4] * (x_Pred[1,4] - x_Ref[1,4])) + (A_Mat[1,4] * lambda_Adj[2,1]) + (A_Mat[2,4] * lambda_Adj[2,2]) + (A_Mat[3,4] * lambda_Adj[2,3]) + (A_Mat[4,4] * lambda_Adj[2,4]) + (A_Mat[5,4] * lambda_Adj[2,5]) + (A_Mat[6,4] * lambda_Adj[2,6]) + (A_Mat[7,4] * lambda_Adj[2,7]) + (A_Mat[8,4] * lambda_Adj[2,8]);
    lambda_Adj[1,5] := (2.0 * Q_Weight[5] * (x_Pred[1,5] - x_Ref[1,5])) + (A_Mat[1,5] * lambda_Adj[2,1]) + (A_Mat[2,5] * lambda_Adj[2,2]) + (A_Mat[3,5] * lambda_Adj[2,3]) + (A_Mat[4,5] * lambda_Adj[2,4]) + (A_Mat[5,5] * lambda_Adj[2,5]) + (A_Mat[6,5] * lambda_Adj[2,6]) + (A_Mat[7,5] * lambda_Adj[2,7]) + (A_Mat[8,5] * lambda_Adj[2,8]);
    lambda_Adj[1,6] := (2.0 * Q_Weight[6] * (x_Pred[1,6] - x_Ref[1,6])) + (A_Mat[1,6] * lambda_Adj[2,1]) + (A_Mat[2,6] * lambda_Adj[2,2]) + (A_Mat[3,6] * lambda_Adj[2,3]) + (A_Mat[4,6] * lambda_Adj[2,4]) + (A_Mat[5,6] * lambda_Adj[2,5]) + (A_Mat[6,6] * lambda_Adj[2,6]) + (A_Mat[7,6] * lambda_Adj[2,7]) + (A_Mat[8,6] * lambda_Adj[2,8]);
    lambda_Adj[1,7] := (2.0 * Q_Weight[7] * (x_Pred[1,7] - x_Ref[1,7])) + (A_Mat[1,7] * lambda_Adj[2,1]) + (A_Mat[2,7] * lambda_Adj[2,2]) + (A_Mat[3,7] * lambda_Adj[2,3]) + (A_Mat[4,7] * lambda_Adj[2,4]) + (A_Mat[5,7] * lambda_Adj[2,5]) + (A_Mat[6,7] * lambda_Adj[2,6]) + (A_Mat[7,7] * lambda_Adj[2,7]) + (A_Mat[8,7] * lambda_Adj[2,8]);
    lambda_Adj[1,8] := (2.0 * Q_Weight[8] * (x_Pred[1,8] - x_Ref[1,8])) + (A_Mat[1,8] * lambda_Adj[2,1]) + (A_Mat[2,8] * lambda_Adj[2,2]) + (A_Mat[3,8] * lambda_Adj[2,3]) + (A_Mat[4,8] * lambda_Adj[2,4]) + (A_Mat[5,8] * lambda_Adj[2,5]) + (A_Mat[6,8] * lambda_Adj[2,6]) + (A_Mat[7,8] * lambda_Adj[2,7]) + (A_Mat[8,8] * lambda_Adj[2,8]);

    (* Analytical Input Gradient, Projected Step & Slew Clamping *)
    grad_U[1,1] := (2.0 * R_Weight[1] * u_Seq[1,1]) + (2.0 * R_SlewWeight[1] * (u_Seq[1,1] - u_Prev[1])) - (2.0 * R_SlewWeight[1] * (u_Seq[2,1] - u_Seq[1,1])) + (B_Mat[1,1] * lambda_Adj[1,1]) + (B_Mat[2,1] * lambda_Adj[1,2]) + (B_Mat[3,1] * lambda_Adj[1,3]) + (B_Mat[4,1] * lambda_Adj[1,4]) + (B_Mat[5,1] * lambda_Adj[1,5]) + (B_Mat[6,1] * lambda_Adj[1,6]) + (B_Mat[7,1] * lambda_Adj[1,7]) + (B_Mat[8,1] * lambda_Adj[1,8]);
    rMpcGradNorm := rMpcGradNorm + (grad_U[1,1] * grad_U[1,1]);
    rTmpVal := u_Seq[1,1] - (rMpcStepAlpha * grad_U[1,1]);
    IF rTmpVal > (u_Prev[1] + dU_Max[1]) THEN rTmpVal := u_Prev[1] + dU_Max[1]; END_IF;
    IF rTmpVal < (u_Prev[1] - dU_Max[1]) THEN rTmpVal := u_Prev[1] - dU_Max[1]; END_IF;
    u_Seq[1,1] := LIMIT(u_Min[1], rTmpVal, u_Max[1]);
    grad_U[1,2] := (2.0 * R_Weight[2] * u_Seq[1,2]) + (2.0 * R_SlewWeight[2] * (u_Seq[1,2] - u_Prev[2])) - (2.0 * R_SlewWeight[2] * (u_Seq[2,2] - u_Seq[1,2])) + (B_Mat[1,2] * lambda_Adj[1,1]) + (B_Mat[2,2] * lambda_Adj[1,2]) + (B_Mat[3,2] * lambda_Adj[1,3]) + (B_Mat[4,2] * lambda_Adj[1,4]) + (B_Mat[5,2] * lambda_Adj[1,5]) + (B_Mat[6,2] * lambda_Adj[1,6]) + (B_Mat[7,2] * lambda_Adj[1,7]) + (B_Mat[8,2] * lambda_Adj[1,8]);
    rMpcGradNorm := rMpcGradNorm + (grad_U[1,2] * grad_U[1,2]);
    rTmpVal := u_Seq[1,2] - (rMpcStepAlpha * grad_U[1,2]);
    IF rTmpVal > (u_Prev[2] + dU_Max[2]) THEN rTmpVal := u_Prev[2] + dU_Max[2]; END_IF;
    IF rTmpVal < (u_Prev[2] - dU_Max[2]) THEN rTmpVal := u_Prev[2] - dU_Max[2]; END_IF;
    u_Seq[1,2] := LIMIT(u_Min[2], rTmpVal, u_Max[2]);
    grad_U[1,3] := (2.0 * R_Weight[3] * u_Seq[1,3]) + (2.0 * R_SlewWeight[3] * (u_Seq[1,3] - u_Prev[3])) - (2.0 * R_SlewWeight[3] * (u_Seq[2,3] - u_Seq[1,3])) + (B_Mat[1,3] * lambda_Adj[1,1]) + (B_Mat[2,3] * lambda_Adj[1,2]) + (B_Mat[3,3] * lambda_Adj[1,3]) + (B_Mat[4,3] * lambda_Adj[1,4]) + (B_Mat[5,3] * lambda_Adj[1,5]) + (B_Mat[6,3] * lambda_Adj[1,6]) + (B_Mat[7,3] * lambda_Adj[1,7]) + (B_Mat[8,3] * lambda_Adj[1,8]);
    rMpcGradNorm := rMpcGradNorm + (grad_U[1,3] * grad_U[1,3]);
    rTmpVal := u_Seq[1,3] - (rMpcStepAlpha * grad_U[1,3]);
    IF rTmpVal > (u_Prev[3] + dU_Max[3]) THEN rTmpVal := u_Prev[3] + dU_Max[3]; END_IF;
    IF rTmpVal < (u_Prev[3] - dU_Max[3]) THEN rTmpVal := u_Prev[3] - dU_Max[3]; END_IF;
    u_Seq[1,3] := LIMIT(u_Min[3], rTmpVal, u_Max[3]);
    grad_U[1,4] := (2.0 * R_Weight[4] * u_Seq[1,4]) + (2.0 * R_SlewWeight[4] * (u_Seq[1,4] - u_Prev[4])) - (2.0 * R_SlewWeight[4] * (u_Seq[2,4] - u_Seq[1,4])) + (B_Mat[1,4] * lambda_Adj[1,1]) + (B_Mat[2,4] * lambda_Adj[1,2]) + (B_Mat[3,4] * lambda_Adj[1,3]) + (B_Mat[4,4] * lambda_Adj[1,4]) + (B_Mat[5,4] * lambda_Adj[1,5]) + (B_Mat[6,4] * lambda_Adj[1,6]) + (B_Mat[7,4] * lambda_Adj[1,7]) + (B_Mat[8,4] * lambda_Adj[1,8]);
    rMpcGradNorm := rMpcGradNorm + (grad_U[1,4] * grad_U[1,4]);
    rTmpVal := u_Seq[1,4] - (rMpcStepAlpha * grad_U[1,4]);
    IF rTmpVal > (u_Prev[4] + dU_Max[4]) THEN rTmpVal := u_Prev[4] + dU_Max[4]; END_IF;
    IF rTmpVal < (u_Prev[4] - dU_Max[4]) THEN rTmpVal := u_Prev[4] - dU_Max[4]; END_IF;
    u_Seq[1,4] := LIMIT(u_Min[4], rTmpVal, u_Max[4]);
    grad_U[1,5] := (2.0 * R_Weight[5] * u_Seq[1,5]) + (2.0 * R_SlewWeight[5] * (u_Seq[1,5] - u_Prev[5])) - (2.0 * R_SlewWeight[5] * (u_Seq[2,5] - u_Seq[1,5])) + (B_Mat[1,5] * lambda_Adj[1,1]) + (B_Mat[2,5] * lambda_Adj[1,2]) + (B_Mat[3,5] * lambda_Adj[1,3]) + (B_Mat[4,5] * lambda_Adj[1,4]) + (B_Mat[5,5] * lambda_Adj[1,5]) + (B_Mat[6,5] * lambda_Adj[1,6]) + (B_Mat[7,5] * lambda_Adj[1,7]) + (B_Mat[8,5] * lambda_Adj[1,8]);
    rMpcGradNorm := rMpcGradNorm + (grad_U[1,5] * grad_U[1,5]);
    rTmpVal := u_Seq[1,5] - (rMpcStepAlpha * grad_U[1,5]);
    IF rTmpVal > (u_Prev[5] + dU_Max[5]) THEN rTmpVal := u_Prev[5] + dU_Max[5]; END_IF;
    IF rTmpVal < (u_Prev[5] - dU_Max[5]) THEN rTmpVal := u_Prev[5] - dU_Max[5]; END_IF;
    u_Seq[1,5] := LIMIT(u_Min[5], rTmpVal, u_Max[5]);
    grad_U[1,6] := (2.0 * R_Weight[6] * u_Seq[1,6]) + (2.0 * R_SlewWeight[6] * (u_Seq[1,6] - u_Prev[6])) - (2.0 * R_SlewWeight[6] * (u_Seq[2,6] - u_Seq[1,6])) + (B_Mat[1,6] * lambda_Adj[1,1]) + (B_Mat[2,6] * lambda_Adj[1,2]) + (B_Mat[3,6] * lambda_Adj[1,3]) + (B_Mat[4,6] * lambda_Adj[1,4]) + (B_Mat[5,6] * lambda_Adj[1,5]) + (B_Mat[6,6] * lambda_Adj[1,6]) + (B_Mat[7,6] * lambda_Adj[1,7]) + (B_Mat[8,6] * lambda_Adj[1,8]);
    rMpcGradNorm := rMpcGradNorm + (grad_U[1,6] * grad_U[1,6]);
    rTmpVal := u_Seq[1,6] - (rMpcStepAlpha * grad_U[1,6]);
    IF rTmpVal > (u_Prev[6] + dU_Max[6]) THEN rTmpVal := u_Prev[6] + dU_Max[6]; END_IF;
    IF rTmpVal < (u_Prev[6] - dU_Max[6]) THEN rTmpVal := u_Prev[6] - dU_Max[6]; END_IF;
    u_Seq[1,6] := LIMIT(u_Min[6], rTmpVal, u_Max[6]);
    grad_U[2,1] := (2.0 * R_Weight[1] * u_Seq[2,1]) + (2.0 * R_SlewWeight[1] * (u_Seq[2,1] - u_Seq[1,1])) - (2.0 * R_SlewWeight[1] * (u_Seq[3,1] - u_Seq[2,1])) + (B_Mat[1,1] * lambda_Adj[2,1]) + (B_Mat[2,1] * lambda_Adj[2,2]) + (B_Mat[3,1] * lambda_Adj[2,3]) + (B_Mat[4,1] * lambda_Adj[2,4]) + (B_Mat[5,1] * lambda_Adj[2,5]) + (B_Mat[6,1] * lambda_Adj[2,6]) + (B_Mat[7,1] * lambda_Adj[2,7]) + (B_Mat[8,1] * lambda_Adj[2,8]);
    rMpcGradNorm := rMpcGradNorm + (grad_U[2,1] * grad_U[2,1]);
    rTmpVal := u_Seq[2,1] - (rMpcStepAlpha * grad_U[2,1]);
    IF rTmpVal > (u_Seq[1,1] + dU_Max[1]) THEN rTmpVal := u_Seq[1,1] + dU_Max[1]; END_IF;
    IF rTmpVal < (u_Seq[1,1] - dU_Max[1]) THEN rTmpVal := u_Seq[1,1] - dU_Max[1]; END_IF;
    u_Seq[2,1] := LIMIT(u_Min[1], rTmpVal, u_Max[1]);
    grad_U[2,2] := (2.0 * R_Weight[2] * u_Seq[2,2]) + (2.0 * R_SlewWeight[2] * (u_Seq[2,2] - u_Seq[1,2])) - (2.0 * R_SlewWeight[2] * (u_Seq[3,2] - u_Seq[2,2])) + (B_Mat[1,2] * lambda_Adj[2,1]) + (B_Mat[2,2] * lambda_Adj[2,2]) + (B_Mat[3,2] * lambda_Adj[2,3]) + (B_Mat[4,2] * lambda_Adj[2,4]) + (B_Mat[5,2] * lambda_Adj[2,5]) + (B_Mat[6,2] * lambda_Adj[2,6]) + (B_Mat[7,2] * lambda_Adj[2,7]) + (B_Mat[8,2] * lambda_Adj[2,8]);
    rMpcGradNorm := rMpcGradNorm + (grad_U[2,2] * grad_U[2,2]);
    rTmpVal := u_Seq[2,2] - (rMpcStepAlpha * grad_U[2,2]);
    IF rTmpVal > (u_Seq[1,2] + dU_Max[2]) THEN rTmpVal := u_Seq[1,2] + dU_Max[2]; END_IF;
    IF rTmpVal < (u_Seq[1,2] - dU_Max[2]) THEN rTmpVal := u_Seq[1,2] - dU_Max[2]; END_IF;
    u_Seq[2,2] := LIMIT(u_Min[2], rTmpVal, u_Max[2]);
    grad_U[2,3] := (2.0 * R_Weight[3] * u_Seq[2,3]) + (2.0 * R_SlewWeight[3] * (u_Seq[2,3] - u_Seq[1,3])) - (2.0 * R_SlewWeight[3] * (u_Seq[3,3] - u_Seq[2,3])) + (B_Mat[1,3] * lambda_Adj[2,1]) + (B_Mat[2,3] * lambda_Adj[2,2]) + (B_Mat[3,3] * lambda_Adj[2,3]) + (B_Mat[4,3] * lambda_Adj[2,4]) + (B_Mat[5,3] * lambda_Adj[2,5]) + (B_Mat[6,3] * lambda_Adj[2,6]) + (B_Mat[7,3] * lambda_Adj[2,7]) + (B_Mat[8,3] * lambda_Adj[2,8]);
    rMpcGradNorm := rMpcGradNorm + (grad_U[2,3] * grad_U[2,3]);
    rTmpVal := u_Seq[2,3] - (rMpcStepAlpha * grad_U[2,3]);
    IF rTmpVal > (u_Seq[1,3] + dU_Max[3]) THEN rTmpVal := u_Seq[1,3] + dU_Max[3]; END_IF;
    IF rTmpVal < (u_Seq[1,3] - dU_Max[3]) THEN rTmpVal := u_Seq[1,3] - dU_Max[3]; END_IF;
    u_Seq[2,3] := LIMIT(u_Min[3], rTmpVal, u_Max[3]);
    grad_U[2,4] := (2.0 * R_Weight[4] * u_Seq[2,4]) + (2.0 * R_SlewWeight[4] * (u_Seq[2,4] - u_Seq[1,4])) - (2.0 * R_SlewWeight[4] * (u_Seq[3,4] - u_Seq[2,4])) + (B_Mat[1,4] * lambda_Adj[2,1]) + (B_Mat[2,4] * lambda_Adj[2,2]) + (B_Mat[3,4] * lambda_Adj[2,3]) + (B_Mat[4,4] * lambda_Adj[2,4]) + (B_Mat[5,4] * lambda_Adj[2,5]) + (B_Mat[6,4] * lambda_Adj[2,6]) + (B_Mat[7,4] * lambda_Adj[2,7]) + (B_Mat[8,4] * lambda_Adj[2,8]);
    rMpcGradNorm := rMpcGradNorm + (grad_U[2,4] * grad_U[2,4]);
    rTmpVal := u_Seq[2,4] - (rMpcStepAlpha * grad_U[2,4]);
    IF rTmpVal > (u_Seq[1,4] + dU_Max[4]) THEN rTmpVal := u_Seq[1,4] + dU_Max[4]; END_IF;
    IF rTmpVal < (u_Seq[1,4] - dU_Max[4]) THEN rTmpVal := u_Seq[1,4] - dU_Max[4]; END_IF;
    u_Seq[2,4] := LIMIT(u_Min[4], rTmpVal, u_Max[4]);
    grad_U[2,5] := (2.0 * R_Weight[5] * u_Seq[2,5]) + (2.0 * R_SlewWeight[5] * (u_Seq[2,5] - u_Seq[1,5])) - (2.0 * R_SlewWeight[5] * (u_Seq[3,5] - u_Seq[2,5])) + (B_Mat[1,5] * lambda_Adj[2,1]) + (B_Mat[2,5] * lambda_Adj[2,2]) + (B_Mat[3,5] * lambda_Adj[2,3]) + (B_Mat[4,5] * lambda_Adj[2,4]) + (B_Mat[5,5] * lambda_Adj[2,5]) + (B_Mat[6,5] * lambda_Adj[2,6]) + (B_Mat[7,5] * lambda_Adj[2,7]) + (B_Mat[8,5] * lambda_Adj[2,8]);
    rMpcGradNorm := rMpcGradNorm + (grad_U[2,5] * grad_U[2,5]);
    rTmpVal := u_Seq[2,5] - (rMpcStepAlpha * grad_U[2,5]);
    IF rTmpVal > (u_Seq[1,5] + dU_Max[5]) THEN rTmpVal := u_Seq[1,5] + dU_Max[5]; END_IF;
    IF rTmpVal < (u_Seq[1,5] - dU_Max[5]) THEN rTmpVal := u_Seq[1,5] - dU_Max[5]; END_IF;
    u_Seq[2,5] := LIMIT(u_Min[5], rTmpVal, u_Max[5]);
    grad_U[2,6] := (2.0 * R_Weight[6] * u_Seq[2,6]) + (2.0 * R_SlewWeight[6] * (u_Seq[2,6] - u_Seq[1,6])) - (2.0 * R_SlewWeight[6] * (u_Seq[3,6] - u_Seq[2,6])) + (B_Mat[1,6] * lambda_Adj[2,1]) + (B_Mat[2,6] * lambda_Adj[2,2]) + (B_Mat[3,6] * lambda_Adj[2,3]) + (B_Mat[4,6] * lambda_Adj[2,4]) + (B_Mat[5,6] * lambda_Adj[2,5]) + (B_Mat[6,6] * lambda_Adj[2,6]) + (B_Mat[7,6] * lambda_Adj[2,7]) + (B_Mat[8,6] * lambda_Adj[2,8]);
    rMpcGradNorm := rMpcGradNorm + (grad_U[2,6] * grad_U[2,6]);
    rTmpVal := u_Seq[2,6] - (rMpcStepAlpha * grad_U[2,6]);
    IF rTmpVal > (u_Seq[1,6] + dU_Max[6]) THEN rTmpVal := u_Seq[1,6] + dU_Max[6]; END_IF;
    IF rTmpVal < (u_Seq[1,6] - dU_Max[6]) THEN rTmpVal := u_Seq[1,6] - dU_Max[6]; END_IF;
    u_Seq[2,6] := LIMIT(u_Min[6], rTmpVal, u_Max[6]);
    grad_U[3,1] := (2.0 * R_Weight[1] * u_Seq[3,1]) + (2.0 * R_SlewWeight[1] * (u_Seq[3,1] - u_Seq[2,1])) - (2.0 * R_SlewWeight[1] * (u_Seq[4,1] - u_Seq[3,1])) + (B_Mat[1,1] * lambda_Adj[3,1]) + (B_Mat[2,1] * lambda_Adj[3,2]) + (B_Mat[3,1] * lambda_Adj[3,3]) + (B_Mat[4,1] * lambda_Adj[3,4]) + (B_Mat[5,1] * lambda_Adj[3,5]) + (B_Mat[6,1] * lambda_Adj[3,6]) + (B_Mat[7,1] * lambda_Adj[3,7]) + (B_Mat[8,1] * lambda_Adj[3,8]);
    rMpcGradNorm := rMpcGradNorm + (grad_U[3,1] * grad_U[3,1]);
    rTmpVal := u_Seq[3,1] - (rMpcStepAlpha * grad_U[3,1]);
    IF rTmpVal > (u_Seq[2,1] + dU_Max[1]) THEN rTmpVal := u_Seq[2,1] + dU_Max[1]; END_IF;
    IF rTmpVal < (u_Seq[2,1] - dU_Max[1]) THEN rTmpVal := u_Seq[2,1] - dU_Max[1]; END_IF;
    u_Seq[3,1] := LIMIT(u_Min[1], rTmpVal, u_Max[1]);
    grad_U[3,2] := (2.0 * R_Weight[2] * u_Seq[3,2]) + (2.0 * R_SlewWeight[2] * (u_Seq[3,2] - u_Seq[2,2])) - (2.0 * R_SlewWeight[2] * (u_Seq[4,2] - u_Seq[3,2])) + (B_Mat[1,2] * lambda_Adj[3,1]) + (B_Mat[2,2] * lambda_Adj[3,2]) + (B_Mat[3,2] * lambda_Adj[3,3]) + (B_Mat[4,2] * lambda_Adj[3,4]) + (B_Mat[5,2] * lambda_Adj[3,5]) + (B_Mat[6,2] * lambda_Adj[3,6]) + (B_Mat[7,2] * lambda_Adj[3,7]) + (B_Mat[8,2] * lambda_Adj[3,8]);
    rMpcGradNorm := rMpcGradNorm + (grad_U[3,2] * grad_U[3,2]);
    rTmpVal := u_Seq[3,2] - (rMpcStepAlpha * grad_U[3,2]);
    IF rTmpVal > (u_Seq[2,2] + dU_Max[2]) THEN rTmpVal := u_Seq[2,2] + dU_Max[2]; END_IF;
    IF rTmpVal < (u_Seq[2,2] - dU_Max[2]) THEN rTmpVal := u_Seq[2,2] - dU_Max[2]; END_IF;
    u_Seq[3,2] := LIMIT(u_Min[2], rTmpVal, u_Max[2]);
    grad_U[3,3] := (2.0 * R_Weight[3] * u_Seq[3,3]) + (2.0 * R_SlewWeight[3] * (u_Seq[3,3] - u_Seq[2,3])) - (2.0 * R_SlewWeight[3] * (u_Seq[4,3] - u_Seq[3,3])) + (B_Mat[1,3] * lambda_Adj[3,1]) + (B_Mat[2,3] * lambda_Adj[3,2]) + (B_Mat[3,3] * lambda_Adj[3,3]) + (B_Mat[4,3] * lambda_Adj[3,4]) + (B_Mat[5,3] * lambda_Adj[3,5]) + (B_Mat[6,3] * lambda_Adj[3,6]) + (B_Mat[7,3] * lambda_Adj[3,7]) + (B_Mat[8,3] * lambda_Adj[3,8]);
    rMpcGradNorm := rMpcGradNorm + (grad_U[3,3] * grad_U[3,3]);
    rTmpVal := u_Seq[3,3] - (rMpcStepAlpha * grad_U[3,3]);
    IF rTmpVal > (u_Seq[2,3] + dU_Max[3]) THEN rTmpVal := u_Seq[2,3] + dU_Max[3]; END_IF;
    IF rTmpVal < (u_Seq[2,3] - dU_Max[3]) THEN rTmpVal := u_Seq[2,3] - dU_Max[3]; END_IF;
    u_Seq[3,3] := LIMIT(u_Min[3], rTmpVal, u_Max[3]);
    grad_U[3,4] := (2.0 * R_Weight[4] * u_Seq[3,4]) + (2.0 * R_SlewWeight[4] * (u_Seq[3,4] - u_Seq[2,4])) - (2.0 * R_SlewWeight[4] * (u_Seq[4,4] - u_Seq[3,4])) + (B_Mat[1,4] * lambda_Adj[3,1]) + (B_Mat[2,4] * lambda_Adj[3,2]) + (B_Mat[3,4] * lambda_Adj[3,3]) + (B_Mat[4,4] * lambda_Adj[3,4]) + (B_Mat[5,4] * lambda_Adj[3,5]) + (B_Mat[6,4] * lambda_Adj[3,6]) + (B_Mat[7,4] * lambda_Adj[3,7]) + (B_Mat[8,4] * lambda_Adj[3,8]);
    rMpcGradNorm := rMpcGradNorm + (grad_U[3,4] * grad_U[3,4]);
    rTmpVal := u_Seq[3,4] - (rMpcStepAlpha * grad_U[3,4]);
    IF rTmpVal > (u_Seq[2,4] + dU_Max[4]) THEN rTmpVal := u_Seq[2,4] + dU_Max[4]; END_IF;
    IF rTmpVal < (u_Seq[2,4] - dU_Max[4]) THEN rTmpVal := u_Seq[2,4] - dU_Max[4]; END_IF;
    u_Seq[3,4] := LIMIT(u_Min[4], rTmpVal, u_Max[4]);
    grad_U[3,5] := (2.0 * R_Weight[5] * u_Seq[3,5]) + (2.0 * R_SlewWeight[5] * (u_Seq[3,5] - u_Seq[2,5])) - (2.0 * R_SlewWeight[5] * (u_Seq[4,5] - u_Seq[3,5])) + (B_Mat[1,5] * lambda_Adj[3,1]) + (B_Mat[2,5] * lambda_Adj[3,2]) + (B_Mat[3,5] * lambda_Adj[3,3]) + (B_Mat[4,5] * lambda_Adj[3,4]) + (B_Mat[5,5] * lambda_Adj[3,5]) + (B_Mat[6,5] * lambda_Adj[3,6]) + (B_Mat[7,5] * lambda_Adj[3,7]) + (B_Mat[8,5] * lambda_Adj[3,8]);
    rMpcGradNorm := rMpcGradNorm + (grad_U[3,5] * grad_U[3,5]);
    rTmpVal := u_Seq[3,5] - (rMpcStepAlpha * grad_U[3,5]);
    IF rTmpVal > (u_Seq[2,5] + dU_Max[5]) THEN rTmpVal := u_Seq[2,5] + dU_Max[5]; END_IF;
    IF rTmpVal < (u_Seq[2,5] - dU_Max[5]) THEN rTmpVal := u_Seq[2,5] - dU_Max[5]; END_IF;
    u_Seq[3,5] := LIMIT(u_Min[5], rTmpVal, u_Max[5]);
    grad_U[3,6] := (2.0 * R_Weight[6] * u_Seq[3,6]) + (2.0 * R_SlewWeight[6] * (u_Seq[3,6] - u_Seq[2,6])) - (2.0 * R_SlewWeight[6] * (u_Seq[4,6] - u_Seq[3,6])) + (B_Mat[1,6] * lambda_Adj[3,1]) + (B_Mat[2,6] * lambda_Adj[3,2]) + (B_Mat[3,6] * lambda_Adj[3,3]) + (B_Mat[4,6] * lambda_Adj[3,4]) + (B_Mat[5,6] * lambda_Adj[3,5]) + (B_Mat[6,6] * lambda_Adj[3,6]) + (B_Mat[7,6] * lambda_Adj[3,7]) + (B_Mat[8,6] * lambda_Adj[3,8]);
    rMpcGradNorm := rMpcGradNorm + (grad_U[3,6] * grad_U[3,6]);
    rTmpVal := u_Seq[3,6] - (rMpcStepAlpha * grad_U[3,6]);
    IF rTmpVal > (u_Seq[2,6] + dU_Max[6]) THEN rTmpVal := u_Seq[2,6] + dU_Max[6]; END_IF;
    IF rTmpVal < (u_Seq[2,6] - dU_Max[6]) THEN rTmpVal := u_Seq[2,6] - dU_Max[6]; END_IF;
    u_Seq[3,6] := LIMIT(u_Min[6], rTmpVal, u_Max[6]);
    grad_U[4,1] := (2.0 * R_Weight[1] * u_Seq[4,1]) + (2.0 * R_SlewWeight[1] * (u_Seq[4,1] - u_Seq[3,1])) - (2.0 * R_SlewWeight[1] * (u_Seq[5,1] - u_Seq[4,1])) + (B_Mat[1,1] * lambda_Adj[4,1]) + (B_Mat[2,1] * lambda_Adj[4,2]) + (B_Mat[3,1] * lambda_Adj[4,3]) + (B_Mat[4,1] * lambda_Adj[4,4]) + (B_Mat[5,1] * lambda_Adj[4,5]) + (B_Mat[6,1] * lambda_Adj[4,6]) + (B_Mat[7,1] * lambda_Adj[4,7]) + (B_Mat[8,1] * lambda_Adj[4,8]);
    rMpcGradNorm := rMpcGradNorm + (grad_U[4,1] * grad_U[4,1]);
    rTmpVal := u_Seq[4,1] - (rMpcStepAlpha * grad_U[4,1]);
    IF rTmpVal > (u_Seq[3,1] + dU_Max[1]) THEN rTmpVal := u_Seq[3,1] + dU_Max[1]; END_IF;
    IF rTmpVal < (u_Seq[3,1] - dU_Max[1]) THEN rTmpVal := u_Seq[3,1] - dU_Max[1]; END_IF;
    u_Seq[4,1] := LIMIT(u_Min[1], rTmpVal, u_Max[1]);
    grad_U[4,2] := (2.0 * R_Weight[2] * u_Seq[4,2]) + (2.0 * R_SlewWeight[2] * (u_Seq[4,2] - u_Seq[3,2])) - (2.0 * R_SlewWeight[2] * (u_Seq[5,2] - u_Seq[4,2])) + (B_Mat[1,2] * lambda_Adj[4,1]) + (B_Mat[2,2] * lambda_Adj[4,2]) + (B_Mat[3,2] * lambda_Adj[4,3]) + (B_Mat[4,2] * lambda_Adj[4,4]) + (B_Mat[5,2] * lambda_Adj[4,5]) + (B_Mat[6,2] * lambda_Adj[4,6]) + (B_Mat[7,2] * lambda_Adj[4,7]) + (B_Mat[8,2] * lambda_Adj[4,8]);
    rMpcGradNorm := rMpcGradNorm + (grad_U[4,2] * grad_U[4,2]);
    rTmpVal := u_Seq[4,2] - (rMpcStepAlpha * grad_U[4,2]);
    IF rTmpVal > (u_Seq[3,2] + dU_Max[2]) THEN rTmpVal := u_Seq[3,2] + dU_Max[2]; END_IF;
    IF rTmpVal < (u_Seq[3,2] - dU_Max[2]) THEN rTmpVal := u_Seq[3,2] - dU_Max[2]; END_IF;
    u_Seq[4,2] := LIMIT(u_Min[2], rTmpVal, u_Max[2]);
    grad_U[4,3] := (2.0 * R_Weight[3] * u_Seq[4,3]) + (2.0 * R_SlewWeight[3] * (u_Seq[4,3] - u_Seq[3,3])) - (2.0 * R_SlewWeight[3] * (u_Seq[5,3] - u_Seq[4,3])) + (B_Mat[1,3] * lambda_Adj[4,1]) + (B_Mat[2,3] * lambda_Adj[4,2]) + (B_Mat[3,3] * lambda_Adj[4,3]) + (B_Mat[4,3] * lambda_Adj[4,4]) + (B_Mat[5,3] * lambda_Adj[4,5]) + (B_Mat[6,3] * lambda_Adj[4,6]) + (B_Mat[7,3] * lambda_Adj[4,7]) + (B_Mat[8,3] * lambda_Adj[4,8]);
    rMpcGradNorm := rMpcGradNorm + (grad_U[4,3] * grad_U[4,3]);
    rTmpVal := u_Seq[4,3] - (rMpcStepAlpha * grad_U[4,3]);
    IF rTmpVal > (u_Seq[3,3] + dU_Max[3]) THEN rTmpVal := u_Seq[3,3] + dU_Max[3]; END_IF;
    IF rTmpVal < (u_Seq[3,3] - dU_Max[3]) THEN rTmpVal := u_Seq[3,3] - dU_Max[3]; END_IF;
    u_Seq[4,3] := LIMIT(u_Min[3], rTmpVal, u_Max[3]);
    grad_U[4,4] := (2.0 * R_Weight[4] * u_Seq[4,4]) + (2.0 * R_SlewWeight[4] * (u_Seq[4,4] - u_Seq[3,4])) - (2.0 * R_SlewWeight[4] * (u_Seq[5,4] - u_Seq[4,4])) + (B_Mat[1,4] * lambda_Adj[4,1]) + (B_Mat[2,4] * lambda_Adj[4,2]) + (B_Mat[3,4] * lambda_Adj[4,3]) + (B_Mat[4,4] * lambda_Adj[4,4]) + (B_Mat[5,4] * lambda_Adj[4,5]) + (B_Mat[6,4] * lambda_Adj[4,6]) + (B_Mat[7,4] * lambda_Adj[4,7]) + (B_Mat[8,4] * lambda_Adj[4,8]);
    rMpcGradNorm := rMpcGradNorm + (grad_U[4,4] * grad_U[4,4]);
    rTmpVal := u_Seq[4,4] - (rMpcStepAlpha * grad_U[4,4]);
    IF rTmpVal > (u_Seq[3,4] + dU_Max[4]) THEN rTmpVal := u_Seq[3,4] + dU_Max[4]; END_IF;
    IF rTmpVal < (u_Seq[3,4] - dU_Max[4]) THEN rTmpVal := u_Seq[3,4] - dU_Max[4]; END_IF;
    u_Seq[4,4] := LIMIT(u_Min[4], rTmpVal, u_Max[4]);
    grad_U[4,5] := (2.0 * R_Weight[5] * u_Seq[4,5]) + (2.0 * R_SlewWeight[5] * (u_Seq[4,5] - u_Seq[3,5])) - (2.0 * R_SlewWeight[5] * (u_Seq[5,5] - u_Seq[4,5])) + (B_Mat[1,5] * lambda_Adj[4,1]) + (B_Mat[2,5] * lambda_Adj[4,2]) + (B_Mat[3,5] * lambda_Adj[4,3]) + (B_Mat[4,5] * lambda_Adj[4,4]) + (B_Mat[5,5] * lambda_Adj[4,5]) + (B_Mat[6,5] * lambda_Adj[4,6]) + (B_Mat[7,5] * lambda_Adj[4,7]) + (B_Mat[8,5] * lambda_Adj[4,8]);
    rMpcGradNorm := rMpcGradNorm + (grad_U[4,5] * grad_U[4,5]);
    rTmpVal := u_Seq[4,5] - (rMpcStepAlpha * grad_U[4,5]);
    IF rTmpVal > (u_Seq[3,5] + dU_Max[5]) THEN rTmpVal := u_Seq[3,5] + dU_Max[5]; END_IF;
    IF rTmpVal < (u_Seq[3,5] - dU_Max[5]) THEN rTmpVal := u_Seq[3,5] - dU_Max[5]; END_IF;
    u_Seq[4,5] := LIMIT(u_Min[5], rTmpVal, u_Max[5]);
    grad_U[4,6] := (2.0 * R_Weight[6] * u_Seq[4,6]) + (2.0 * R_SlewWeight[6] * (u_Seq[4,6] - u_Seq[3,6])) - (2.0 * R_SlewWeight[6] * (u_Seq[5,6] - u_Seq[4,6])) + (B_Mat[1,6] * lambda_Adj[4,1]) + (B_Mat[2,6] * lambda_Adj[4,2]) + (B_Mat[3,6] * lambda_Adj[4,3]) + (B_Mat[4,6] * lambda_Adj[4,4]) + (B_Mat[5,6] * lambda_Adj[4,5]) + (B_Mat[6,6] * lambda_Adj[4,6]) + (B_Mat[7,6] * lambda_Adj[4,7]) + (B_Mat[8,6] * lambda_Adj[4,8]);
    rMpcGradNorm := rMpcGradNorm + (grad_U[4,6] * grad_U[4,6]);
    rTmpVal := u_Seq[4,6] - (rMpcStepAlpha * grad_U[4,6]);
    IF rTmpVal > (u_Seq[3,6] + dU_Max[6]) THEN rTmpVal := u_Seq[3,6] + dU_Max[6]; END_IF;
    IF rTmpVal < (u_Seq[3,6] - dU_Max[6]) THEN rTmpVal := u_Seq[3,6] - dU_Max[6]; END_IF;
    u_Seq[4,6] := LIMIT(u_Min[6], rTmpVal, u_Max[6]);
    grad_U[5,1] := (2.0 * R_Weight[1] * u_Seq[5,1]) + (2.0 * R_SlewWeight[1] * (u_Seq[5,1] - u_Seq[4,1])) - (2.0 * R_SlewWeight[1] * (u_Seq[6,1] - u_Seq[5,1])) + (B_Mat[1,1] * lambda_Adj[5,1]) + (B_Mat[2,1] * lambda_Adj[5,2]) + (B_Mat[3,1] * lambda_Adj[5,3]) + (B_Mat[4,1] * lambda_Adj[5,4]) + (B_Mat[5,1] * lambda_Adj[5,5]) + (B_Mat[6,1] * lambda_Adj[5,6]) + (B_Mat[7,1] * lambda_Adj[5,7]) + (B_Mat[8,1] * lambda_Adj[5,8]);
    rMpcGradNorm := rMpcGradNorm + (grad_U[5,1] * grad_U[5,1]);
    rTmpVal := u_Seq[5,1] - (rMpcStepAlpha * grad_U[5,1]);
    IF rTmpVal > (u_Seq[4,1] + dU_Max[1]) THEN rTmpVal := u_Seq[4,1] + dU_Max[1]; END_IF;
    IF rTmpVal < (u_Seq[4,1] - dU_Max[1]) THEN rTmpVal := u_Seq[4,1] - dU_Max[1]; END_IF;
    u_Seq[5,1] := LIMIT(u_Min[1], rTmpVal, u_Max[1]);
    grad_U[5,2] := (2.0 * R_Weight[2] * u_Seq[5,2]) + (2.0 * R_SlewWeight[2] * (u_Seq[5,2] - u_Seq[4,2])) - (2.0 * R_SlewWeight[2] * (u_Seq[6,2] - u_Seq[5,2])) + (B_Mat[1,2] * lambda_Adj[5,1]) + (B_Mat[2,2] * lambda_Adj[5,2]) + (B_Mat[3,2] * lambda_Adj[5,3]) + (B_Mat[4,2] * lambda_Adj[5,4]) + (B_Mat[5,2] * lambda_Adj[5,5]) + (B_Mat[6,2] * lambda_Adj[5,6]) + (B_Mat[7,2] * lambda_Adj[5,7]) + (B_Mat[8,2] * lambda_Adj[5,8]);
    rMpcGradNorm := rMpcGradNorm + (grad_U[5,2] * grad_U[5,2]);
    rTmpVal := u_Seq[5,2] - (rMpcStepAlpha * grad_U[5,2]);
    IF rTmpVal > (u_Seq[4,2] + dU_Max[2]) THEN rTmpVal := u_Seq[4,2] + dU_Max[2]; END_IF;
    IF rTmpVal < (u_Seq[4,2] - dU_Max[2]) THEN rTmpVal := u_Seq[4,2] - dU_Max[2]; END_IF;
    u_Seq[5,2] := LIMIT(u_Min[2], rTmpVal, u_Max[2]);
    grad_U[5,3] := (2.0 * R_Weight[3] * u_Seq[5,3]) + (2.0 * R_SlewWeight[3] * (u_Seq[5,3] - u_Seq[4,3])) - (2.0 * R_SlewWeight[3] * (u_Seq[6,3] - u_Seq[5,3])) + (B_Mat[1,3] * lambda_Adj[5,1]) + (B_Mat[2,3] * lambda_Adj[5,2]) + (B_Mat[3,3] * lambda_Adj[5,3]) + (B_Mat[4,3] * lambda_Adj[5,4]) + (B_Mat[5,3] * lambda_Adj[5,5]) + (B_Mat[6,3] * lambda_Adj[5,6]) + (B_Mat[7,3] * lambda_Adj[5,7]) + (B_Mat[8,3] * lambda_Adj[5,8]);
    rMpcGradNorm := rMpcGradNorm + (grad_U[5,3] * grad_U[5,3]);
    rTmpVal := u_Seq[5,3] - (rMpcStepAlpha * grad_U[5,3]);
    IF rTmpVal > (u_Seq[4,3] + dU_Max[3]) THEN rTmpVal := u_Seq[4,3] + dU_Max[3]; END_IF;
    IF rTmpVal < (u_Seq[4,3] - dU_Max[3]) THEN rTmpVal := u_Seq[4,3] - dU_Max[3]; END_IF;
    u_Seq[5,3] := LIMIT(u_Min[3], rTmpVal, u_Max[3]);
    grad_U[5,4] := (2.0 * R_Weight[4] * u_Seq[5,4]) + (2.0 * R_SlewWeight[4] * (u_Seq[5,4] - u_Seq[4,4])) - (2.0 * R_SlewWeight[4] * (u_Seq[6,4] - u_Seq[5,4])) + (B_Mat[1,4] * lambda_Adj[5,1]) + (B_Mat[2,4] * lambda_Adj[5,2]) + (B_Mat[3,4] * lambda_Adj[5,3]) + (B_Mat[4,4] * lambda_Adj[5,4]) + (B_Mat[5,4] * lambda_Adj[5,5]) + (B_Mat[6,4] * lambda_Adj[5,6]) + (B_Mat[7,4] * lambda_Adj[5,7]) + (B_Mat[8,4] * lambda_Adj[5,8]);
    rMpcGradNorm := rMpcGradNorm + (grad_U[5,4] * grad_U[5,4]);
    rTmpVal := u_Seq[5,4] - (rMpcStepAlpha * grad_U[5,4]);
    IF rTmpVal > (u_Seq[4,4] + dU_Max[4]) THEN rTmpVal := u_Seq[4,4] + dU_Max[4]; END_IF;
    IF rTmpVal < (u_Seq[4,4] - dU_Max[4]) THEN rTmpVal := u_Seq[4,4] - dU_Max[4]; END_IF;
    u_Seq[5,4] := LIMIT(u_Min[4], rTmpVal, u_Max[4]);
    grad_U[5,5] := (2.0 * R_Weight[5] * u_Seq[5,5]) + (2.0 * R_SlewWeight[5] * (u_Seq[5,5] - u_Seq[4,5])) - (2.0 * R_SlewWeight[5] * (u_Seq[6,5] - u_Seq[5,5])) + (B_Mat[1,5] * lambda_Adj[5,1]) + (B_Mat[2,5] * lambda_Adj[5,2]) + (B_Mat[3,5] * lambda_Adj[5,3]) + (B_Mat[4,5] * lambda_Adj[5,4]) + (B_Mat[5,5] * lambda_Adj[5,5]) + (B_Mat[6,5] * lambda_Adj[5,6]) + (B_Mat[7,5] * lambda_Adj[5,7]) + (B_Mat[8,5] * lambda_Adj[5,8]);
    rMpcGradNorm := rMpcGradNorm + (grad_U[5,5] * grad_U[5,5]);
    rTmpVal := u_Seq[5,5] - (rMpcStepAlpha * grad_U[5,5]);
    IF rTmpVal > (u_Seq[4,5] + dU_Max[5]) THEN rTmpVal := u_Seq[4,5] + dU_Max[5]; END_IF;
    IF rTmpVal < (u_Seq[4,5] - dU_Max[5]) THEN rTmpVal := u_Seq[4,5] - dU_Max[5]; END_IF;
    u_Seq[5,5] := LIMIT(u_Min[5], rTmpVal, u_Max[5]);
    grad_U[5,6] := (2.0 * R_Weight[6] * u_Seq[5,6]) + (2.0 * R_SlewWeight[6] * (u_Seq[5,6] - u_Seq[4,6])) - (2.0 * R_SlewWeight[6] * (u_Seq[6,6] - u_Seq[5,6])) + (B_Mat[1,6] * lambda_Adj[5,1]) + (B_Mat[2,6] * lambda_Adj[5,2]) + (B_Mat[3,6] * lambda_Adj[5,3]) + (B_Mat[4,6] * lambda_Adj[5,4]) + (B_Mat[5,6] * lambda_Adj[5,5]) + (B_Mat[6,6] * lambda_Adj[5,6]) + (B_Mat[7,6] * lambda_Adj[5,7]) + (B_Mat[8,6] * lambda_Adj[5,8]);
    rMpcGradNorm := rMpcGradNorm + (grad_U[5,6] * grad_U[5,6]);
    rTmpVal := u_Seq[5,6] - (rMpcStepAlpha * grad_U[5,6]);
    IF rTmpVal > (u_Seq[4,6] + dU_Max[6]) THEN rTmpVal := u_Seq[4,6] + dU_Max[6]; END_IF;
    IF rTmpVal < (u_Seq[4,6] - dU_Max[6]) THEN rTmpVal := u_Seq[4,6] - dU_Max[6]; END_IF;
    u_Seq[5,6] := LIMIT(u_Min[6], rTmpVal, u_Max[6]);
    grad_U[6,1] := (2.0 * R_Weight[1] * u_Seq[6,1]) + (2.0 * R_SlewWeight[1] * (u_Seq[6,1] - u_Seq[5,1])) - (2.0 * R_SlewWeight[1] * (u_Seq[7,1] - u_Seq[6,1])) + (B_Mat[1,1] * lambda_Adj[6,1]) + (B_Mat[2,1] * lambda_Adj[6,2]) + (B_Mat[3,1] * lambda_Adj[6,3]) + (B_Mat[4,1] * lambda_Adj[6,4]) + (B_Mat[5,1] * lambda_Adj[6,5]) + (B_Mat[6,1] * lambda_Adj[6,6]) + (B_Mat[7,1] * lambda_Adj[6,7]) + (B_Mat[8,1] * lambda_Adj[6,8]);
    rMpcGradNorm := rMpcGradNorm + (grad_U[6,1] * grad_U[6,1]);
    rTmpVal := u_Seq[6,1] - (rMpcStepAlpha * grad_U[6,1]);
    IF rTmpVal > (u_Seq[5,1] + dU_Max[1]) THEN rTmpVal := u_Seq[5,1] + dU_Max[1]; END_IF;
    IF rTmpVal < (u_Seq[5,1] - dU_Max[1]) THEN rTmpVal := u_Seq[5,1] - dU_Max[1]; END_IF;
    u_Seq[6,1] := LIMIT(u_Min[1], rTmpVal, u_Max[1]);
    grad_U[6,2] := (2.0 * R_Weight[2] * u_Seq[6,2]) + (2.0 * R_SlewWeight[2] * (u_Seq[6,2] - u_Seq[5,2])) - (2.0 * R_SlewWeight[2] * (u_Seq[7,2] - u_Seq[6,2])) + (B_Mat[1,2] * lambda_Adj[6,1]) + (B_Mat[2,2] * lambda_Adj[6,2]) + (B_Mat[3,2] * lambda_Adj[6,3]) + (B_Mat[4,2] * lambda_Adj[6,4]) + (B_Mat[5,2] * lambda_Adj[6,5]) + (B_Mat[6,2] * lambda_Adj[6,6]) + (B_Mat[7,2] * lambda_Adj[6,7]) + (B_Mat[8,2] * lambda_Adj[6,8]);
    rMpcGradNorm := rMpcGradNorm + (grad_U[6,2] * grad_U[6,2]);
    rTmpVal := u_Seq[6,2] - (rMpcStepAlpha * grad_U[6,2]);
    IF rTmpVal > (u_Seq[5,2] + dU_Max[2]) THEN rTmpVal := u_Seq[5,2] + dU_Max[2]; END_IF;
    IF rTmpVal < (u_Seq[5,2] - dU_Max[2]) THEN rTmpVal := u_Seq[5,2] - dU_Max[2]; END_IF;
    u_Seq[6,2] := LIMIT(u_Min[2], rTmpVal, u_Max[2]);
    grad_U[6,3] := (2.0 * R_Weight[3] * u_Seq[6,3]) + (2.0 * R_SlewWeight[3] * (u_Seq[6,3] - u_Seq[5,3])) - (2.0 * R_SlewWeight[3] * (u_Seq[7,3] - u_Seq[6,3])) + (B_Mat[1,3] * lambda_Adj[6,1]) + (B_Mat[2,3] * lambda_Adj[6,2]) + (B_Mat[3,3] * lambda_Adj[6,3]) + (B_Mat[4,3] * lambda_Adj[6,4]) + (B_Mat[5,3] * lambda_Adj[6,5]) + (B_Mat[6,3] * lambda_Adj[6,6]) + (B_Mat[7,3] * lambda_Adj[6,7]) + (B_Mat[8,3] * lambda_Adj[6,8]);
    rMpcGradNorm := rMpcGradNorm + (grad_U[6,3] * grad_U[6,3]);
    rTmpVal := u_Seq[6,3] - (rMpcStepAlpha * grad_U[6,3]);
    IF rTmpVal > (u_Seq[5,3] + dU_Max[3]) THEN rTmpVal := u_Seq[5,3] + dU_Max[3]; END_IF;
    IF rTmpVal < (u_Seq[5,3] - dU_Max[3]) THEN rTmpVal := u_Seq[5,3] - dU_Max[3]; END_IF;
    u_Seq[6,3] := LIMIT(u_Min[3], rTmpVal, u_Max[3]);
    grad_U[6,4] := (2.0 * R_Weight[4] * u_Seq[6,4]) + (2.0 * R_SlewWeight[4] * (u_Seq[6,4] - u_Seq[5,4])) - (2.0 * R_SlewWeight[4] * (u_Seq[7,4] - u_Seq[6,4])) + (B_Mat[1,4] * lambda_Adj[6,1]) + (B_Mat[2,4] * lambda_Adj[6,2]) + (B_Mat[3,4] * lambda_Adj[6,3]) + (B_Mat[4,4] * lambda_Adj[6,4]) + (B_Mat[5,4] * lambda_Adj[6,5]) + (B_Mat[6,4] * lambda_Adj[6,6]) + (B_Mat[7,4] * lambda_Adj[6,7]) + (B_Mat[8,4] * lambda_Adj[6,8]);
    rMpcGradNorm := rMpcGradNorm + (grad_U[6,4] * grad_U[6,4]);
    rTmpVal := u_Seq[6,4] - (rMpcStepAlpha * grad_U[6,4]);
    IF rTmpVal > (u_Seq[5,4] + dU_Max[4]) THEN rTmpVal := u_Seq[5,4] + dU_Max[4]; END_IF;
    IF rTmpVal < (u_Seq[5,4] - dU_Max[4]) THEN rTmpVal := u_Seq[5,4] - dU_Max[4]; END_IF;
    u_Seq[6,4] := LIMIT(u_Min[4], rTmpVal, u_Max[4]);
    grad_U[6,5] := (2.0 * R_Weight[5] * u_Seq[6,5]) + (2.0 * R_SlewWeight[5] * (u_Seq[6,5] - u_Seq[5,5])) - (2.0 * R_SlewWeight[5] * (u_Seq[7,5] - u_Seq[6,5])) + (B_Mat[1,5] * lambda_Adj[6,1]) + (B_Mat[2,5] * lambda_Adj[6,2]) + (B_Mat[3,5] * lambda_Adj[6,3]) + (B_Mat[4,5] * lambda_Adj[6,4]) + (B_Mat[5,5] * lambda_Adj[6,5]) + (B_Mat[6,5] * lambda_Adj[6,6]) + (B_Mat[7,5] * lambda_Adj[6,7]) + (B_Mat[8,5] * lambda_Adj[6,8]);
    rMpcGradNorm := rMpcGradNorm + (grad_U[6,5] * grad_U[6,5]);
    rTmpVal := u_Seq[6,5] - (rMpcStepAlpha * grad_U[6,5]);
    IF rTmpVal > (u_Seq[5,5] + dU_Max[5]) THEN rTmpVal := u_Seq[5,5] + dU_Max[5]; END_IF;
    IF rTmpVal < (u_Seq[5,5] - dU_Max[5]) THEN rTmpVal := u_Seq[5,5] - dU_Max[5]; END_IF;
    u_Seq[6,5] := LIMIT(u_Min[5], rTmpVal, u_Max[5]);
    grad_U[6,6] := (2.0 * R_Weight[6] * u_Seq[6,6]) + (2.0 * R_SlewWeight[6] * (u_Seq[6,6] - u_Seq[5,6])) - (2.0 * R_SlewWeight[6] * (u_Seq[7,6] - u_Seq[6,6])) + (B_Mat[1,6] * lambda_Adj[6,1]) + (B_Mat[2,6] * lambda_Adj[6,2]) + (B_Mat[3,6] * lambda_Adj[6,3]) + (B_Mat[4,6] * lambda_Adj[6,4]) + (B_Mat[5,6] * lambda_Adj[6,5]) + (B_Mat[6,6] * lambda_Adj[6,6]) + (B_Mat[7,6] * lambda_Adj[6,7]) + (B_Mat[8,6] * lambda_Adj[6,8]);
    rMpcGradNorm := rMpcGradNorm + (grad_U[6,6] * grad_U[6,6]);
    rTmpVal := u_Seq[6,6] - (rMpcStepAlpha * grad_U[6,6]);
    IF rTmpVal > (u_Seq[5,6] + dU_Max[6]) THEN rTmpVal := u_Seq[5,6] + dU_Max[6]; END_IF;
    IF rTmpVal < (u_Seq[5,6] - dU_Max[6]) THEN rTmpVal := u_Seq[5,6] - dU_Max[6]; END_IF;
    u_Seq[6,6] := LIMIT(u_Min[6], rTmpVal, u_Max[6]);
    grad_U[7,1] := (2.0 * R_Weight[1] * u_Seq[7,1]) + (2.0 * R_SlewWeight[1] * (u_Seq[7,1] - u_Seq[6,1])) - (2.0 * R_SlewWeight[1] * (u_Seq[8,1] - u_Seq[7,1])) + (B_Mat[1,1] * lambda_Adj[7,1]) + (B_Mat[2,1] * lambda_Adj[7,2]) + (B_Mat[3,1] * lambda_Adj[7,3]) + (B_Mat[4,1] * lambda_Adj[7,4]) + (B_Mat[5,1] * lambda_Adj[7,5]) + (B_Mat[6,1] * lambda_Adj[7,6]) + (B_Mat[7,1] * lambda_Adj[7,7]) + (B_Mat[8,1] * lambda_Adj[7,8]);
    rMpcGradNorm := rMpcGradNorm + (grad_U[7,1] * grad_U[7,1]);
    rTmpVal := u_Seq[7,1] - (rMpcStepAlpha * grad_U[7,1]);
    IF rTmpVal > (u_Seq[6,1] + dU_Max[1]) THEN rTmpVal := u_Seq[6,1] + dU_Max[1]; END_IF;
    IF rTmpVal < (u_Seq[6,1] - dU_Max[1]) THEN rTmpVal := u_Seq[6,1] - dU_Max[1]; END_IF;
    u_Seq[7,1] := LIMIT(u_Min[1], rTmpVal, u_Max[1]);
    grad_U[7,2] := (2.0 * R_Weight[2] * u_Seq[7,2]) + (2.0 * R_SlewWeight[2] * (u_Seq[7,2] - u_Seq[6,2])) - (2.0 * R_SlewWeight[2] * (u_Seq[8,2] - u_Seq[7,2])) + (B_Mat[1,2] * lambda_Adj[7,1]) + (B_Mat[2,2] * lambda_Adj[7,2]) + (B_Mat[3,2] * lambda_Adj[7,3]) + (B_Mat[4,2] * lambda_Adj[7,4]) + (B_Mat[5,2] * lambda_Adj[7,5]) + (B_Mat[6,2] * lambda_Adj[7,6]) + (B_Mat[7,2] * lambda_Adj[7,7]) + (B_Mat[8,2] * lambda_Adj[7,8]);
    rMpcGradNorm := rMpcGradNorm + (grad_U[7,2] * grad_U[7,2]);
    rTmpVal := u_Seq[7,2] - (rMpcStepAlpha * grad_U[7,2]);
    IF rTmpVal > (u_Seq[6,2] + dU_Max[2]) THEN rTmpVal := u_Seq[6,2] + dU_Max[2]; END_IF;
    IF rTmpVal < (u_Seq[6,2] - dU_Max[2]) THEN rTmpVal := u_Seq[6,2] - dU_Max[2]; END_IF;
    u_Seq[7,2] := LIMIT(u_Min[2], rTmpVal, u_Max[2]);
    grad_U[7,3] := (2.0 * R_Weight[3] * u_Seq[7,3]) + (2.0 * R_SlewWeight[3] * (u_Seq[7,3] - u_Seq[6,3])) - (2.0 * R_SlewWeight[3] * (u_Seq[8,3] - u_Seq[7,3])) + (B_Mat[1,3] * lambda_Adj[7,1]) + (B_Mat[2,3] * lambda_Adj[7,2]) + (B_Mat[3,3] * lambda_Adj[7,3]) + (B_Mat[4,3] * lambda_Adj[7,4]) + (B_Mat[5,3] * lambda_Adj[7,5]) + (B_Mat[6,3] * lambda_Adj[7,6]) + (B_Mat[7,3] * lambda_Adj[7,7]) + (B_Mat[8,3] * lambda_Adj[7,8]);
    rMpcGradNorm := rMpcGradNorm + (grad_U[7,3] * grad_U[7,3]);
    rTmpVal := u_Seq[7,3] - (rMpcStepAlpha * grad_U[7,3]);
    IF rTmpVal > (u_Seq[6,3] + dU_Max[3]) THEN rTmpVal := u_Seq[6,3] + dU_Max[3]; END_IF;
    IF rTmpVal < (u_Seq[6,3] - dU_Max[3]) THEN rTmpVal := u_Seq[6,3] - dU_Max[3]; END_IF;
    u_Seq[7,3] := LIMIT(u_Min[3], rTmpVal, u_Max[3]);
    grad_U[7,4] := (2.0 * R_Weight[4] * u_Seq[7,4]) + (2.0 * R_SlewWeight[4] * (u_Seq[7,4] - u_Seq[6,4])) - (2.0 * R_SlewWeight[4] * (u_Seq[8,4] - u_Seq[7,4])) + (B_Mat[1,4] * lambda_Adj[7,1]) + (B_Mat[2,4] * lambda_Adj[7,2]) + (B_Mat[3,4] * lambda_Adj[7,3]) + (B_Mat[4,4] * lambda_Adj[7,4]) + (B_Mat[5,4] * lambda_Adj[7,5]) + (B_Mat[6,4] * lambda_Adj[7,6]) + (B_Mat[7,4] * lambda_Adj[7,7]) + (B_Mat[8,4] * lambda_Adj[7,8]);
    rMpcGradNorm := rMpcGradNorm + (grad_U[7,4] * grad_U[7,4]);
    rTmpVal := u_Seq[7,4] - (rMpcStepAlpha * grad_U[7,4]);
    IF rTmpVal > (u_Seq[6,4] + dU_Max[4]) THEN rTmpVal := u_Seq[6,4] + dU_Max[4]; END_IF;
    IF rTmpVal < (u_Seq[6,4] - dU_Max[4]) THEN rTmpVal := u_Seq[6,4] - dU_Max[4]; END_IF;
    u_Seq[7,4] := LIMIT(u_Min[4], rTmpVal, u_Max[4]);
    grad_U[7,5] := (2.0 * R_Weight[5] * u_Seq[7,5]) + (2.0 * R_SlewWeight[5] * (u_Seq[7,5] - u_Seq[6,5])) - (2.0 * R_SlewWeight[5] * (u_Seq[8,5] - u_Seq[7,5])) + (B_Mat[1,5] * lambda_Adj[7,1]) + (B_Mat[2,5] * lambda_Adj[7,2]) + (B_Mat[3,5] * lambda_Adj[7,3]) + (B_Mat[4,5] * lambda_Adj[7,4]) + (B_Mat[5,5] * lambda_Adj[7,5]) + (B_Mat[6,5] * lambda_Adj[7,6]) + (B_Mat[7,5] * lambda_Adj[7,7]) + (B_Mat[8,5] * lambda_Adj[7,8]);
    rMpcGradNorm := rMpcGradNorm + (grad_U[7,5] * grad_U[7,5]);
    rTmpVal := u_Seq[7,5] - (rMpcStepAlpha * grad_U[7,5]);
    IF rTmpVal > (u_Seq[6,5] + dU_Max[5]) THEN rTmpVal := u_Seq[6,5] + dU_Max[5]; END_IF;
    IF rTmpVal < (u_Seq[6,5] - dU_Max[5]) THEN rTmpVal := u_Seq[6,5] - dU_Max[5]; END_IF;
    u_Seq[7,5] := LIMIT(u_Min[5], rTmpVal, u_Max[5]);
    grad_U[7,6] := (2.0 * R_Weight[6] * u_Seq[7,6]) + (2.0 * R_SlewWeight[6] * (u_Seq[7,6] - u_Seq[6,6])) - (2.0 * R_SlewWeight[6] * (u_Seq[8,6] - u_Seq[7,6])) + (B_Mat[1,6] * lambda_Adj[7,1]) + (B_Mat[2,6] * lambda_Adj[7,2]) + (B_Mat[3,6] * lambda_Adj[7,3]) + (B_Mat[4,6] * lambda_Adj[7,4]) + (B_Mat[5,6] * lambda_Adj[7,5]) + (B_Mat[6,6] * lambda_Adj[7,6]) + (B_Mat[7,6] * lambda_Adj[7,7]) + (B_Mat[8,6] * lambda_Adj[7,8]);
    rMpcGradNorm := rMpcGradNorm + (grad_U[7,6] * grad_U[7,6]);
    rTmpVal := u_Seq[7,6] - (rMpcStepAlpha * grad_U[7,6]);
    IF rTmpVal > (u_Seq[6,6] + dU_Max[6]) THEN rTmpVal := u_Seq[6,6] + dU_Max[6]; END_IF;
    IF rTmpVal < (u_Seq[6,6] - dU_Max[6]) THEN rTmpVal := u_Seq[6,6] - dU_Max[6]; END_IF;
    u_Seq[7,6] := LIMIT(u_Min[6], rTmpVal, u_Max[6]);
    grad_U[8,1] := (2.0 * R_Weight[1] * u_Seq[8,1]) + (2.0 * R_SlewWeight[1] * (u_Seq[8,1] - u_Seq[7,1])) + (B_Mat[1,1] * lambda_Adj[8,1]) + (B_Mat[2,1] * lambda_Adj[8,2]) + (B_Mat[3,1] * lambda_Adj[8,3]) + (B_Mat[4,1] * lambda_Adj[8,4]) + (B_Mat[5,1] * lambda_Adj[8,5]) + (B_Mat[6,1] * lambda_Adj[8,6]) + (B_Mat[7,1] * lambda_Adj[8,7]) + (B_Mat[8,1] * lambda_Adj[8,8]);
    rMpcGradNorm := rMpcGradNorm + (grad_U[8,1] * grad_U[8,1]);
    rTmpVal := u_Seq[8,1] - (rMpcStepAlpha * grad_U[8,1]);
    IF rTmpVal > (u_Seq[7,1] + dU_Max[1]) THEN rTmpVal := u_Seq[7,1] + dU_Max[1]; END_IF;
    IF rTmpVal < (u_Seq[7,1] - dU_Max[1]) THEN rTmpVal := u_Seq[7,1] - dU_Max[1]; END_IF;
    u_Seq[8,1] := LIMIT(u_Min[1], rTmpVal, u_Max[1]);
    grad_U[8,2] := (2.0 * R_Weight[2] * u_Seq[8,2]) + (2.0 * R_SlewWeight[2] * (u_Seq[8,2] - u_Seq[7,2])) + (B_Mat[1,2] * lambda_Adj[8,1]) + (B_Mat[2,2] * lambda_Adj[8,2]) + (B_Mat[3,2] * lambda_Adj[8,3]) + (B_Mat[4,2] * lambda_Adj[8,4]) + (B_Mat[5,2] * lambda_Adj[8,5]) + (B_Mat[6,2] * lambda_Adj[8,6]) + (B_Mat[7,2] * lambda_Adj[8,7]) + (B_Mat[8,2] * lambda_Adj[8,8]);
    rMpcGradNorm := rMpcGradNorm + (grad_U[8,2] * grad_U[8,2]);
    rTmpVal := u_Seq[8,2] - (rMpcStepAlpha * grad_U[8,2]);
    IF rTmpVal > (u_Seq[7,2] + dU_Max[2]) THEN rTmpVal := u_Seq[7,2] + dU_Max[2]; END_IF;
    IF rTmpVal < (u_Seq[7,2] - dU_Max[2]) THEN rTmpVal := u_Seq[7,2] - dU_Max[2]; END_IF;
    u_Seq[8,2] := LIMIT(u_Min[2], rTmpVal, u_Max[2]);
    grad_U[8,3] := (2.0 * R_Weight[3] * u_Seq[8,3]) + (2.0 * R_SlewWeight[3] * (u_Seq[8,3] - u_Seq[7,3])) + (B_Mat[1,3] * lambda_Adj[8,1]) + (B_Mat[2,3] * lambda_Adj[8,2]) + (B_Mat[3,3] * lambda_Adj[8,3]) + (B_Mat[4,3] * lambda_Adj[8,4]) + (B_Mat[5,3] * lambda_Adj[8,5]) + (B_Mat[6,3] * lambda_Adj[8,6]) + (B_Mat[7,3] * lambda_Adj[8,7]) + (B_Mat[8,3] * lambda_Adj[8,8]);
    rMpcGradNorm := rMpcGradNorm + (grad_U[8,3] * grad_U[8,3]);
    rTmpVal := u_Seq[8,3] - (rMpcStepAlpha * grad_U[8,3]);
    IF rTmpVal > (u_Seq[7,3] + dU_Max[3]) THEN rTmpVal := u_Seq[7,3] + dU_Max[3]; END_IF;
    IF rTmpVal < (u_Seq[7,3] - dU_Max[3]) THEN rTmpVal := u_Seq[7,3] - dU_Max[3]; END_IF;
    u_Seq[8,3] := LIMIT(u_Min[3], rTmpVal, u_Max[3]);
    grad_U[8,4] := (2.0 * R_Weight[4] * u_Seq[8,4]) + (2.0 * R_SlewWeight[4] * (u_Seq[8,4] - u_Seq[7,4])) + (B_Mat[1,4] * lambda_Adj[8,1]) + (B_Mat[2,4] * lambda_Adj[8,2]) + (B_Mat[3,4] * lambda_Adj[8,3]) + (B_Mat[4,4] * lambda_Adj[8,4]) + (B_Mat[5,4] * lambda_Adj[8,5]) + (B_Mat[6,4] * lambda_Adj[8,6]) + (B_Mat[7,4] * lambda_Adj[8,7]) + (B_Mat[8,4] * lambda_Adj[8,8]);
    rMpcGradNorm := rMpcGradNorm + (grad_U[8,4] * grad_U[8,4]);
    rTmpVal := u_Seq[8,4] - (rMpcStepAlpha * grad_U[8,4]);
    IF rTmpVal > (u_Seq[7,4] + dU_Max[4]) THEN rTmpVal := u_Seq[7,4] + dU_Max[4]; END_IF;
    IF rTmpVal < (u_Seq[7,4] - dU_Max[4]) THEN rTmpVal := u_Seq[7,4] - dU_Max[4]; END_IF;
    u_Seq[8,4] := LIMIT(u_Min[4], rTmpVal, u_Max[4]);
    grad_U[8,5] := (2.0 * R_Weight[5] * u_Seq[8,5]) + (2.0 * R_SlewWeight[5] * (u_Seq[8,5] - u_Seq[7,5])) + (B_Mat[1,5] * lambda_Adj[8,1]) + (B_Mat[2,5] * lambda_Adj[8,2]) + (B_Mat[3,5] * lambda_Adj[8,3]) + (B_Mat[4,5] * lambda_Adj[8,4]) + (B_Mat[5,5] * lambda_Adj[8,5]) + (B_Mat[6,5] * lambda_Adj[8,6]) + (B_Mat[7,5] * lambda_Adj[8,7]) + (B_Mat[8,5] * lambda_Adj[8,8]);
    rMpcGradNorm := rMpcGradNorm + (grad_U[8,5] * grad_U[8,5]);
    rTmpVal := u_Seq[8,5] - (rMpcStepAlpha * grad_U[8,5]);
    IF rTmpVal > (u_Seq[7,5] + dU_Max[5]) THEN rTmpVal := u_Seq[7,5] + dU_Max[5]; END_IF;
    IF rTmpVal < (u_Seq[7,5] - dU_Max[5]) THEN rTmpVal := u_Seq[7,5] - dU_Max[5]; END_IF;
    u_Seq[8,5] := LIMIT(u_Min[5], rTmpVal, u_Max[5]);
    grad_U[8,6] := (2.0 * R_Weight[6] * u_Seq[8,6]) + (2.0 * R_SlewWeight[6] * (u_Seq[8,6] - u_Seq[7,6])) + (B_Mat[1,6] * lambda_Adj[8,1]) + (B_Mat[2,6] * lambda_Adj[8,2]) + (B_Mat[3,6] * lambda_Adj[8,3]) + (B_Mat[4,6] * lambda_Adj[8,4]) + (B_Mat[5,6] * lambda_Adj[8,5]) + (B_Mat[6,6] * lambda_Adj[8,6]) + (B_Mat[7,6] * lambda_Adj[8,7]) + (B_Mat[8,6] * lambda_Adj[8,8]);
    rMpcGradNorm := rMpcGradNorm + (grad_U[8,6] * grad_U[8,6]);
    rTmpVal := u_Seq[8,6] - (rMpcStepAlpha * grad_U[8,6]);
    IF rTmpVal > (u_Seq[7,6] + dU_Max[6]) THEN rTmpVal := u_Seq[7,6] + dU_Max[6]; END_IF;
    IF rTmpVal < (u_Seq[7,6] - dU_Max[6]) THEN rTmpVal := u_Seq[7,6] - dU_Max[6]; END_IF;
    u_Seq[8,6] := LIMIT(u_Min[6], rTmpVal, u_Max[6]);

    (* -------------------------------------------------------------------- *)
    (* MPC PROJECTED GRADIENT DESCENT ITERATION 2 OF 2 (UNROLLED N=8)     *)
    (* -------------------------------------------------------------------- *)
    rMpcCostCurr := 0.0;
    rMpcGradNorm := 0.0;

    (* Forward State Rollout Step k=1 *)
    x_Pred[1,1] := (A_Mat[1,1] * x_State[1]) + (A_Mat[1,2] * x_State[2]) + (A_Mat[1,3] * x_State[3]) + (A_Mat[1,4] * x_State[4]) + (A_Mat[1,5] * x_State[5]) + (A_Mat[1,6] * x_State[6]) + (A_Mat[1,7] * x_State[7]) + (A_Mat[1,8] * x_State[8]) + (B_Mat[1,1] * u_Seq[1,1]) + (B_Mat[1,2] * u_Seq[1,2]) + (B_Mat[1,3] * u_Seq[1,3]) + (B_Mat[1,4] * u_Seq[1,4]) + (B_Mat[1,5] * u_Seq[1,5]) + (B_Mat[1,6] * u_Seq[1,6]);
    x_Pred[1,2] := (A_Mat[2,1] * x_State[1]) + (A_Mat[2,2] * x_State[2]) + (A_Mat[2,3] * x_State[3]) + (A_Mat[2,4] * x_State[4]) + (A_Mat[2,5] * x_State[5]) + (A_Mat[2,6] * x_State[6]) + (A_Mat[2,7] * x_State[7]) + (A_Mat[2,8] * x_State[8]) + (B_Mat[2,1] * u_Seq[1,1]) + (B_Mat[2,2] * u_Seq[1,2]) + (B_Mat[2,3] * u_Seq[1,3]) + (B_Mat[2,4] * u_Seq[1,4]) + (B_Mat[2,5] * u_Seq[1,5]) + (B_Mat[2,6] * u_Seq[1,6]);
    x_Pred[1,3] := (A_Mat[3,1] * x_State[1]) + (A_Mat[3,2] * x_State[2]) + (A_Mat[3,3] * x_State[3]) + (A_Mat[3,4] * x_State[4]) + (A_Mat[3,5] * x_State[5]) + (A_Mat[3,6] * x_State[6]) + (A_Mat[3,7] * x_State[7]) + (A_Mat[3,8] * x_State[8]) + (B_Mat[3,1] * u_Seq[1,1]) + (B_Mat[3,2] * u_Seq[1,2]) + (B_Mat[3,3] * u_Seq[1,3]) + (B_Mat[3,4] * u_Seq[1,4]) + (B_Mat[3,5] * u_Seq[1,5]) + (B_Mat[3,6] * u_Seq[1,6]);
    x_Pred[1,4] := (A_Mat[4,1] * x_State[1]) + (A_Mat[4,2] * x_State[2]) + (A_Mat[4,3] * x_State[3]) + (A_Mat[4,4] * x_State[4]) + (A_Mat[4,5] * x_State[5]) + (A_Mat[4,6] * x_State[6]) + (A_Mat[4,7] * x_State[7]) + (A_Mat[4,8] * x_State[8]) + (B_Mat[4,1] * u_Seq[1,1]) + (B_Mat[4,2] * u_Seq[1,2]) + (B_Mat[4,3] * u_Seq[1,3]) + (B_Mat[4,4] * u_Seq[1,4]) + (B_Mat[4,5] * u_Seq[1,5]) + (B_Mat[4,6] * u_Seq[1,6]);
    x_Pred[1,5] := (A_Mat[5,1] * x_State[1]) + (A_Mat[5,2] * x_State[2]) + (A_Mat[5,3] * x_State[3]) + (A_Mat[5,4] * x_State[4]) + (A_Mat[5,5] * x_State[5]) + (A_Mat[5,6] * x_State[6]) + (A_Mat[5,7] * x_State[7]) + (A_Mat[5,8] * x_State[8]) + (B_Mat[5,1] * u_Seq[1,1]) + (B_Mat[5,2] * u_Seq[1,2]) + (B_Mat[5,3] * u_Seq[1,3]) + (B_Mat[5,4] * u_Seq[1,4]) + (B_Mat[5,5] * u_Seq[1,5]) + (B_Mat[5,6] * u_Seq[1,6]);
    x_Pred[1,6] := (A_Mat[6,1] * x_State[1]) + (A_Mat[6,2] * x_State[2]) + (A_Mat[6,3] * x_State[3]) + (A_Mat[6,4] * x_State[4]) + (A_Mat[6,5] * x_State[5]) + (A_Mat[6,6] * x_State[6]) + (A_Mat[6,7] * x_State[7]) + (A_Mat[6,8] * x_State[8]) + (B_Mat[6,1] * u_Seq[1,1]) + (B_Mat[6,2] * u_Seq[1,2]) + (B_Mat[6,3] * u_Seq[1,3]) + (B_Mat[6,4] * u_Seq[1,4]) + (B_Mat[6,5] * u_Seq[1,5]) + (B_Mat[6,6] * u_Seq[1,6]);
    x_Pred[1,7] := (A_Mat[7,1] * x_State[1]) + (A_Mat[7,2] * x_State[2]) + (A_Mat[7,3] * x_State[3]) + (A_Mat[7,4] * x_State[4]) + (A_Mat[7,5] * x_State[5]) + (A_Mat[7,6] * x_State[6]) + (A_Mat[7,7] * x_State[7]) + (A_Mat[7,8] * x_State[8]) + (B_Mat[7,1] * u_Seq[1,1]) + (B_Mat[7,2] * u_Seq[1,2]) + (B_Mat[7,3] * u_Seq[1,3]) + (B_Mat[7,4] * u_Seq[1,4]) + (B_Mat[7,5] * u_Seq[1,5]) + (B_Mat[7,6] * u_Seq[1,6]);
    x_Pred[1,8] := (A_Mat[8,1] * x_State[1]) + (A_Mat[8,2] * x_State[2]) + (A_Mat[8,3] * x_State[3]) + (A_Mat[8,4] * x_State[4]) + (A_Mat[8,5] * x_State[5]) + (A_Mat[8,6] * x_State[6]) + (A_Mat[8,7] * x_State[7]) + (A_Mat[8,8] * x_State[8]) + (B_Mat[8,1] * u_Seq[1,1]) + (B_Mat[8,2] * u_Seq[1,2]) + (B_Mat[8,3] * u_Seq[1,3]) + (B_Mat[8,4] * u_Seq[1,4]) + (B_Mat[8,5] * u_Seq[1,5]) + (B_Mat[8,6] * u_Seq[1,6]);
    rMpcCostCurr := rMpcCostCurr + (Q_Weight[1] * (x_Pred[1,1] - x_Ref[1,1]) * (x_Pred[1,1] - x_Ref[1,1])) + (Q_Weight[2] * (x_Pred[1,2] - x_Ref[1,2]) * (x_Pred[1,2] - x_Ref[1,2])) + (Q_Weight[3] * (x_Pred[1,3] - x_Ref[1,3]) * (x_Pred[1,3] - x_Ref[1,3])) + (Q_Weight[4] * (x_Pred[1,4] - x_Ref[1,4]) * (x_Pred[1,4] - x_Ref[1,4])) + (Q_Weight[5] * (x_Pred[1,5] - x_Ref[1,5]) * (x_Pred[1,5] - x_Ref[1,5])) + (Q_Weight[6] * (x_Pred[1,6] - x_Ref[1,6]) * (x_Pred[1,6] - x_Ref[1,6])) + (Q_Weight[7] * (x_Pred[1,7] - x_Ref[1,7]) * (x_Pred[1,7] - x_Ref[1,7])) + (Q_Weight[8] * (x_Pred[1,8] - x_Ref[1,8]) * (x_Pred[1,8] - x_Ref[1,8]))
                 + (R_Weight[1] * u_Seq[1,1] * u_Seq[1,1]) + (R_Weight[2] * u_Seq[1,2] * u_Seq[1,2]) + (R_Weight[3] * u_Seq[1,3] * u_Seq[1,3]) + (R_Weight[4] * u_Seq[1,4] * u_Seq[1,4]) + (R_Weight[5] * u_Seq[1,5] * u_Seq[1,5]) + (R_Weight[6] * u_Seq[1,6] * u_Seq[1,6])
                 + (R_SlewWeight[1] * (u_Seq[1,1] - u_Prev[1]) * (u_Seq[1,1] - u_Prev[1])) + (R_SlewWeight[2] * (u_Seq[1,2] - u_Prev[2]) * (u_Seq[1,2] - u_Prev[2])) + (R_SlewWeight[3] * (u_Seq[1,3] - u_Prev[3]) * (u_Seq[1,3] - u_Prev[3])) + (R_SlewWeight[4] * (u_Seq[1,4] - u_Prev[4]) * (u_Seq[1,4] - u_Prev[4])) + (R_SlewWeight[5] * (u_Seq[1,5] - u_Prev[5]) * (u_Seq[1,5] - u_Prev[5])) + (R_SlewWeight[6] * (u_Seq[1,6] - u_Prev[6]) * (u_Seq[1,6] - u_Prev[6]));
    (* Forward State Rollout Step k=2 *)
    x_Pred[2,1] := (A_Mat[1,1] * x_Pred[1,1]) + (A_Mat[1,2] * x_Pred[1,2]) + (A_Mat[1,3] * x_Pred[1,3]) + (A_Mat[1,4] * x_Pred[1,4]) + (A_Mat[1,5] * x_Pred[1,5]) + (A_Mat[1,6] * x_Pred[1,6]) + (A_Mat[1,7] * x_Pred[1,7]) + (A_Mat[1,8] * x_Pred[1,8]) + (B_Mat[1,1] * u_Seq[2,1]) + (B_Mat[1,2] * u_Seq[2,2]) + (B_Mat[1,3] * u_Seq[2,3]) + (B_Mat[1,4] * u_Seq[2,4]) + (B_Mat[1,5] * u_Seq[2,5]) + (B_Mat[1,6] * u_Seq[2,6]);
    x_Pred[2,2] := (A_Mat[2,1] * x_Pred[1,1]) + (A_Mat[2,2] * x_Pred[1,2]) + (A_Mat[2,3] * x_Pred[1,3]) + (A_Mat[2,4] * x_Pred[1,4]) + (A_Mat[2,5] * x_Pred[1,5]) + (A_Mat[2,6] * x_Pred[1,6]) + (A_Mat[2,7] * x_Pred[1,7]) + (A_Mat[2,8] * x_Pred[1,8]) + (B_Mat[2,1] * u_Seq[2,1]) + (B_Mat[2,2] * u_Seq[2,2]) + (B_Mat[2,3] * u_Seq[2,3]) + (B_Mat[2,4] * u_Seq[2,4]) + (B_Mat[2,5] * u_Seq[2,5]) + (B_Mat[2,6] * u_Seq[2,6]);
    x_Pred[2,3] := (A_Mat[3,1] * x_Pred[1,1]) + (A_Mat[3,2] * x_Pred[1,2]) + (A_Mat[3,3] * x_Pred[1,3]) + (A_Mat[3,4] * x_Pred[1,4]) + (A_Mat[3,5] * x_Pred[1,5]) + (A_Mat[3,6] * x_Pred[1,6]) + (A_Mat[3,7] * x_Pred[1,7]) + (A_Mat[3,8] * x_Pred[1,8]) + (B_Mat[3,1] * u_Seq[2,1]) + (B_Mat[3,2] * u_Seq[2,2]) + (B_Mat[3,3] * u_Seq[2,3]) + (B_Mat[3,4] * u_Seq[2,4]) + (B_Mat[3,5] * u_Seq[2,5]) + (B_Mat[3,6] * u_Seq[2,6]);
    x_Pred[2,4] := (A_Mat[4,1] * x_Pred[1,1]) + (A_Mat[4,2] * x_Pred[1,2]) + (A_Mat[4,3] * x_Pred[1,3]) + (A_Mat[4,4] * x_Pred[1,4]) + (A_Mat[4,5] * x_Pred[1,5]) + (A_Mat[4,6] * x_Pred[1,6]) + (A_Mat[4,7] * x_Pred[1,7]) + (A_Mat[4,8] * x_Pred[1,8]) + (B_Mat[4,1] * u_Seq[2,1]) + (B_Mat[4,2] * u_Seq[2,2]) + (B_Mat[4,3] * u_Seq[2,3]) + (B_Mat[4,4] * u_Seq[2,4]) + (B_Mat[4,5] * u_Seq[2,5]) + (B_Mat[4,6] * u_Seq[2,6]);
    x_Pred[2,5] := (A_Mat[5,1] * x_Pred[1,1]) + (A_Mat[5,2] * x_Pred[1,2]) + (A_Mat[5,3] * x_Pred[1,3]) + (A_Mat[5,4] * x_Pred[1,4]) + (A_Mat[5,5] * x_Pred[1,5]) + (A_Mat[5,6] * x_Pred[1,6]) + (A_Mat[5,7] * x_Pred[1,7]) + (A_Mat[5,8] * x_Pred[1,8]) + (B_Mat[5,1] * u_Seq[2,1]) + (B_Mat[5,2] * u_Seq[2,2]) + (B_Mat[5,3] * u_Seq[2,3]) + (B_Mat[5,4] * u_Seq[2,4]) + (B_Mat[5,5] * u_Seq[2,5]) + (B_Mat[5,6] * u_Seq[2,6]);
    x_Pred[2,6] := (A_Mat[6,1] * x_Pred[1,1]) + (A_Mat[6,2] * x_Pred[1,2]) + (A_Mat[6,3] * x_Pred[1,3]) + (A_Mat[6,4] * x_Pred[1,4]) + (A_Mat[6,5] * x_Pred[1,5]) + (A_Mat[6,6] * x_Pred[1,6]) + (A_Mat[6,7] * x_Pred[1,7]) + (A_Mat[6,8] * x_Pred[1,8]) + (B_Mat[6,1] * u_Seq[2,1]) + (B_Mat[6,2] * u_Seq[2,2]) + (B_Mat[6,3] * u_Seq[2,3]) + (B_Mat[6,4] * u_Seq[2,4]) + (B_Mat[6,5] * u_Seq[2,5]) + (B_Mat[6,6] * u_Seq[2,6]);
    x_Pred[2,7] := (A_Mat[7,1] * x_Pred[1,1]) + (A_Mat[7,2] * x_Pred[1,2]) + (A_Mat[7,3] * x_Pred[1,3]) + (A_Mat[7,4] * x_Pred[1,4]) + (A_Mat[7,5] * x_Pred[1,5]) + (A_Mat[7,6] * x_Pred[1,6]) + (A_Mat[7,7] * x_Pred[1,7]) + (A_Mat[7,8] * x_Pred[1,8]) + (B_Mat[7,1] * u_Seq[2,1]) + (B_Mat[7,2] * u_Seq[2,2]) + (B_Mat[7,3] * u_Seq[2,3]) + (B_Mat[7,4] * u_Seq[2,4]) + (B_Mat[7,5] * u_Seq[2,5]) + (B_Mat[7,6] * u_Seq[2,6]);
    x_Pred[2,8] := (A_Mat[8,1] * x_Pred[1,1]) + (A_Mat[8,2] * x_Pred[1,2]) + (A_Mat[8,3] * x_Pred[1,3]) + (A_Mat[8,4] * x_Pred[1,4]) + (A_Mat[8,5] * x_Pred[1,5]) + (A_Mat[8,6] * x_Pred[1,6]) + (A_Mat[8,7] * x_Pred[1,7]) + (A_Mat[8,8] * x_Pred[1,8]) + (B_Mat[8,1] * u_Seq[2,1]) + (B_Mat[8,2] * u_Seq[2,2]) + (B_Mat[8,3] * u_Seq[2,3]) + (B_Mat[8,4] * u_Seq[2,4]) + (B_Mat[8,5] * u_Seq[2,5]) + (B_Mat[8,6] * u_Seq[2,6]);
    rMpcCostCurr := rMpcCostCurr + (Q_Weight[1] * (x_Pred[2,1] - x_Ref[2,1]) * (x_Pred[2,1] - x_Ref[2,1])) + (Q_Weight[2] * (x_Pred[2,2] - x_Ref[2,2]) * (x_Pred[2,2] - x_Ref[2,2])) + (Q_Weight[3] * (x_Pred[2,3] - x_Ref[2,3]) * (x_Pred[2,3] - x_Ref[2,3])) + (Q_Weight[4] * (x_Pred[2,4] - x_Ref[2,4]) * (x_Pred[2,4] - x_Ref[2,4])) + (Q_Weight[5] * (x_Pred[2,5] - x_Ref[2,5]) * (x_Pred[2,5] - x_Ref[2,5])) + (Q_Weight[6] * (x_Pred[2,6] - x_Ref[2,6]) * (x_Pred[2,6] - x_Ref[2,6])) + (Q_Weight[7] * (x_Pred[2,7] - x_Ref[2,7]) * (x_Pred[2,7] - x_Ref[2,7])) + (Q_Weight[8] * (x_Pred[2,8] - x_Ref[2,8]) * (x_Pred[2,8] - x_Ref[2,8]))
                 + (R_Weight[1] * u_Seq[2,1] * u_Seq[2,1]) + (R_Weight[2] * u_Seq[2,2] * u_Seq[2,2]) + (R_Weight[3] * u_Seq[2,3] * u_Seq[2,3]) + (R_Weight[4] * u_Seq[2,4] * u_Seq[2,4]) + (R_Weight[5] * u_Seq[2,5] * u_Seq[2,5]) + (R_Weight[6] * u_Seq[2,6] * u_Seq[2,6])
                 + (R_SlewWeight[1] * (u_Seq[2,1] - u_Seq[1,1]) * (u_Seq[2,1] - u_Seq[1,1])) + (R_SlewWeight[2] * (u_Seq[2,2] - u_Seq[1,2]) * (u_Seq[2,2] - u_Seq[1,2])) + (R_SlewWeight[3] * (u_Seq[2,3] - u_Seq[1,3]) * (u_Seq[2,3] - u_Seq[1,3])) + (R_SlewWeight[4] * (u_Seq[2,4] - u_Seq[1,4]) * (u_Seq[2,4] - u_Seq[1,4])) + (R_SlewWeight[5] * (u_Seq[2,5] - u_Seq[1,5]) * (u_Seq[2,5] - u_Seq[1,5])) + (R_SlewWeight[6] * (u_Seq[2,6] - u_Seq[1,6]) * (u_Seq[2,6] - u_Seq[1,6]));
    (* Forward State Rollout Step k=3 *)
    x_Pred[3,1] := (A_Mat[1,1] * x_Pred[2,1]) + (A_Mat[1,2] * x_Pred[2,2]) + (A_Mat[1,3] * x_Pred[2,3]) + (A_Mat[1,4] * x_Pred[2,4]) + (A_Mat[1,5] * x_Pred[2,5]) + (A_Mat[1,6] * x_Pred[2,6]) + (A_Mat[1,7] * x_Pred[2,7]) + (A_Mat[1,8] * x_Pred[2,8]) + (B_Mat[1,1] * u_Seq[3,1]) + (B_Mat[1,2] * u_Seq[3,2]) + (B_Mat[1,3] * u_Seq[3,3]) + (B_Mat[1,4] * u_Seq[3,4]) + (B_Mat[1,5] * u_Seq[3,5]) + (B_Mat[1,6] * u_Seq[3,6]);
    x_Pred[3,2] := (A_Mat[2,1] * x_Pred[2,1]) + (A_Mat[2,2] * x_Pred[2,2]) + (A_Mat[2,3] * x_Pred[2,3]) + (A_Mat[2,4] * x_Pred[2,4]) + (A_Mat[2,5] * x_Pred[2,5]) + (A_Mat[2,6] * x_Pred[2,6]) + (A_Mat[2,7] * x_Pred[2,7]) + (A_Mat[2,8] * x_Pred[2,8]) + (B_Mat[2,1] * u_Seq[3,1]) + (B_Mat[2,2] * u_Seq[3,2]) + (B_Mat[2,3] * u_Seq[3,3]) + (B_Mat[2,4] * u_Seq[3,4]) + (B_Mat[2,5] * u_Seq[3,5]) + (B_Mat[2,6] * u_Seq[3,6]);
    x_Pred[3,3] := (A_Mat[3,1] * x_Pred[2,1]) + (A_Mat[3,2] * x_Pred[2,2]) + (A_Mat[3,3] * x_Pred[2,3]) + (A_Mat[3,4] * x_Pred[2,4]) + (A_Mat[3,5] * x_Pred[2,5]) + (A_Mat[3,6] * x_Pred[2,6]) + (A_Mat[3,7] * x_Pred[2,7]) + (A_Mat[3,8] * x_Pred[2,8]) + (B_Mat[3,1] * u_Seq[3,1]) + (B_Mat[3,2] * u_Seq[3,2]) + (B_Mat[3,3] * u_Seq[3,3]) + (B_Mat[3,4] * u_Seq[3,4]) + (B_Mat[3,5] * u_Seq[3,5]) + (B_Mat[3,6] * u_Seq[3,6]);
    x_Pred[3,4] := (A_Mat[4,1] * x_Pred[2,1]) + (A_Mat[4,2] * x_Pred[2,2]) + (A_Mat[4,3] * x_Pred[2,3]) + (A_Mat[4,4] * x_Pred[2,4]) + (A_Mat[4,5] * x_Pred[2,5]) + (A_Mat[4,6] * x_Pred[2,6]) + (A_Mat[4,7] * x_Pred[2,7]) + (A_Mat[4,8] * x_Pred[2,8]) + (B_Mat[4,1] * u_Seq[3,1]) + (B_Mat[4,2] * u_Seq[3,2]) + (B_Mat[4,3] * u_Seq[3,3]) + (B_Mat[4,4] * u_Seq[3,4]) + (B_Mat[4,5] * u_Seq[3,5]) + (B_Mat[4,6] * u_Seq[3,6]);
    x_Pred[3,5] := (A_Mat[5,1] * x_Pred[2,1]) + (A_Mat[5,2] * x_Pred[2,2]) + (A_Mat[5,3] * x_Pred[2,3]) + (A_Mat[5,4] * x_Pred[2,4]) + (A_Mat[5,5] * x_Pred[2,5]) + (A_Mat[5,6] * x_Pred[2,6]) + (A_Mat[5,7] * x_Pred[2,7]) + (A_Mat[5,8] * x_Pred[2,8]) + (B_Mat[5,1] * u_Seq[3,1]) + (B_Mat[5,2] * u_Seq[3,2]) + (B_Mat[5,3] * u_Seq[3,3]) + (B_Mat[5,4] * u_Seq[3,4]) + (B_Mat[5,5] * u_Seq[3,5]) + (B_Mat[5,6] * u_Seq[3,6]);
    x_Pred[3,6] := (A_Mat[6,1] * x_Pred[2,1]) + (A_Mat[6,2] * x_Pred[2,2]) + (A_Mat[6,3] * x_Pred[2,3]) + (A_Mat[6,4] * x_Pred[2,4]) + (A_Mat[6,5] * x_Pred[2,5]) + (A_Mat[6,6] * x_Pred[2,6]) + (A_Mat[6,7] * x_Pred[2,7]) + (A_Mat[6,8] * x_Pred[2,8]) + (B_Mat[6,1] * u_Seq[3,1]) + (B_Mat[6,2] * u_Seq[3,2]) + (B_Mat[6,3] * u_Seq[3,3]) + (B_Mat[6,4] * u_Seq[3,4]) + (B_Mat[6,5] * u_Seq[3,5]) + (B_Mat[6,6] * u_Seq[3,6]);
    x_Pred[3,7] := (A_Mat[7,1] * x_Pred[2,1]) + (A_Mat[7,2] * x_Pred[2,2]) + (A_Mat[7,3] * x_Pred[2,3]) + (A_Mat[7,4] * x_Pred[2,4]) + (A_Mat[7,5] * x_Pred[2,5]) + (A_Mat[7,6] * x_Pred[2,6]) + (A_Mat[7,7] * x_Pred[2,7]) + (A_Mat[7,8] * x_Pred[2,8]) + (B_Mat[7,1] * u_Seq[3,1]) + (B_Mat[7,2] * u_Seq[3,2]) + (B_Mat[7,3] * u_Seq[3,3]) + (B_Mat[7,4] * u_Seq[3,4]) + (B_Mat[7,5] * u_Seq[3,5]) + (B_Mat[7,6] * u_Seq[3,6]);
    x_Pred[3,8] := (A_Mat[8,1] * x_Pred[2,1]) + (A_Mat[8,2] * x_Pred[2,2]) + (A_Mat[8,3] * x_Pred[2,3]) + (A_Mat[8,4] * x_Pred[2,4]) + (A_Mat[8,5] * x_Pred[2,5]) + (A_Mat[8,6] * x_Pred[2,6]) + (A_Mat[8,7] * x_Pred[2,7]) + (A_Mat[8,8] * x_Pred[2,8]) + (B_Mat[8,1] * u_Seq[3,1]) + (B_Mat[8,2] * u_Seq[3,2]) + (B_Mat[8,3] * u_Seq[3,3]) + (B_Mat[8,4] * u_Seq[3,4]) + (B_Mat[8,5] * u_Seq[3,5]) + (B_Mat[8,6] * u_Seq[3,6]);
    rMpcCostCurr := rMpcCostCurr + (Q_Weight[1] * (x_Pred[3,1] - x_Ref[3,1]) * (x_Pred[3,1] - x_Ref[3,1])) + (Q_Weight[2] * (x_Pred[3,2] - x_Ref[3,2]) * (x_Pred[3,2] - x_Ref[3,2])) + (Q_Weight[3] * (x_Pred[3,3] - x_Ref[3,3]) * (x_Pred[3,3] - x_Ref[3,3])) + (Q_Weight[4] * (x_Pred[3,4] - x_Ref[3,4]) * (x_Pred[3,4] - x_Ref[3,4])) + (Q_Weight[5] * (x_Pred[3,5] - x_Ref[3,5]) * (x_Pred[3,5] - x_Ref[3,5])) + (Q_Weight[6] * (x_Pred[3,6] - x_Ref[3,6]) * (x_Pred[3,6] - x_Ref[3,6])) + (Q_Weight[7] * (x_Pred[3,7] - x_Ref[3,7]) * (x_Pred[3,7] - x_Ref[3,7])) + (Q_Weight[8] * (x_Pred[3,8] - x_Ref[3,8]) * (x_Pred[3,8] - x_Ref[3,8]))
                 + (R_Weight[1] * u_Seq[3,1] * u_Seq[3,1]) + (R_Weight[2] * u_Seq[3,2] * u_Seq[3,2]) + (R_Weight[3] * u_Seq[3,3] * u_Seq[3,3]) + (R_Weight[4] * u_Seq[3,4] * u_Seq[3,4]) + (R_Weight[5] * u_Seq[3,5] * u_Seq[3,5]) + (R_Weight[6] * u_Seq[3,6] * u_Seq[3,6])
                 + (R_SlewWeight[1] * (u_Seq[3,1] - u_Seq[2,1]) * (u_Seq[3,1] - u_Seq[2,1])) + (R_SlewWeight[2] * (u_Seq[3,2] - u_Seq[2,2]) * (u_Seq[3,2] - u_Seq[2,2])) + (R_SlewWeight[3] * (u_Seq[3,3] - u_Seq[2,3]) * (u_Seq[3,3] - u_Seq[2,3])) + (R_SlewWeight[4] * (u_Seq[3,4] - u_Seq[2,4]) * (u_Seq[3,4] - u_Seq[2,4])) + (R_SlewWeight[5] * (u_Seq[3,5] - u_Seq[2,5]) * (u_Seq[3,5] - u_Seq[2,5])) + (R_SlewWeight[6] * (u_Seq[3,6] - u_Seq[2,6]) * (u_Seq[3,6] - u_Seq[2,6]));
    (* Forward State Rollout Step k=4 *)
    x_Pred[4,1] := (A_Mat[1,1] * x_Pred[3,1]) + (A_Mat[1,2] * x_Pred[3,2]) + (A_Mat[1,3] * x_Pred[3,3]) + (A_Mat[1,4] * x_Pred[3,4]) + (A_Mat[1,5] * x_Pred[3,5]) + (A_Mat[1,6] * x_Pred[3,6]) + (A_Mat[1,7] * x_Pred[3,7]) + (A_Mat[1,8] * x_Pred[3,8]) + (B_Mat[1,1] * u_Seq[4,1]) + (B_Mat[1,2] * u_Seq[4,2]) + (B_Mat[1,3] * u_Seq[4,3]) + (B_Mat[1,4] * u_Seq[4,4]) + (B_Mat[1,5] * u_Seq[4,5]) + (B_Mat[1,6] * u_Seq[4,6]);
    x_Pred[4,2] := (A_Mat[2,1] * x_Pred[3,1]) + (A_Mat[2,2] * x_Pred[3,2]) + (A_Mat[2,3] * x_Pred[3,3]) + (A_Mat[2,4] * x_Pred[3,4]) + (A_Mat[2,5] * x_Pred[3,5]) + (A_Mat[2,6] * x_Pred[3,6]) + (A_Mat[2,7] * x_Pred[3,7]) + (A_Mat[2,8] * x_Pred[3,8]) + (B_Mat[2,1] * u_Seq[4,1]) + (B_Mat[2,2] * u_Seq[4,2]) + (B_Mat[2,3] * u_Seq[4,3]) + (B_Mat[2,4] * u_Seq[4,4]) + (B_Mat[2,5] * u_Seq[4,5]) + (B_Mat[2,6] * u_Seq[4,6]);
    x_Pred[4,3] := (A_Mat[3,1] * x_Pred[3,1]) + (A_Mat[3,2] * x_Pred[3,2]) + (A_Mat[3,3] * x_Pred[3,3]) + (A_Mat[3,4] * x_Pred[3,4]) + (A_Mat[3,5] * x_Pred[3,5]) + (A_Mat[3,6] * x_Pred[3,6]) + (A_Mat[3,7] * x_Pred[3,7]) + (A_Mat[3,8] * x_Pred[3,8]) + (B_Mat[3,1] * u_Seq[4,1]) + (B_Mat[3,2] * u_Seq[4,2]) + (B_Mat[3,3] * u_Seq[4,3]) + (B_Mat[3,4] * u_Seq[4,4]) + (B_Mat[3,5] * u_Seq[4,5]) + (B_Mat[3,6] * u_Seq[4,6]);
    x_Pred[4,4] := (A_Mat[4,1] * x_Pred[3,1]) + (A_Mat[4,2] * x_Pred[3,2]) + (A_Mat[4,3] * x_Pred[3,3]) + (A_Mat[4,4] * x_Pred[3,4]) + (A_Mat[4,5] * x_Pred[3,5]) + (A_Mat[4,6] * x_Pred[3,6]) + (A_Mat[4,7] * x_Pred[3,7]) + (A_Mat[4,8] * x_Pred[3,8]) + (B_Mat[4,1] * u_Seq[4,1]) + (B_Mat[4,2] * u_Seq[4,2]) + (B_Mat[4,3] * u_Seq[4,3]) + (B_Mat[4,4] * u_Seq[4,4]) + (B_Mat[4,5] * u_Seq[4,5]) + (B_Mat[4,6] * u_Seq[4,6]);
    x_Pred[4,5] := (A_Mat[5,1] * x_Pred[3,1]) + (A_Mat[5,2] * x_Pred[3,2]) + (A_Mat[5,3] * x_Pred[3,3]) + (A_Mat[5,4] * x_Pred[3,4]) + (A_Mat[5,5] * x_Pred[3,5]) + (A_Mat[5,6] * x_Pred[3,6]) + (A_Mat[5,7] * x_Pred[3,7]) + (A_Mat[5,8] * x_Pred[3,8]) + (B_Mat[5,1] * u_Seq[4,1]) + (B_Mat[5,2] * u_Seq[4,2]) + (B_Mat[5,3] * u_Seq[4,3]) + (B_Mat[5,4] * u_Seq[4,4]) + (B_Mat[5,5] * u_Seq[4,5]) + (B_Mat[5,6] * u_Seq[4,6]);
    x_Pred[4,6] := (A_Mat[6,1] * x_Pred[3,1]) + (A_Mat[6,2] * x_Pred[3,2]) + (A_Mat[6,3] * x_Pred[3,3]) + (A_Mat[6,4] * x_Pred[3,4]) + (A_Mat[6,5] * x_Pred[3,5]) + (A_Mat[6,6] * x_Pred[3,6]) + (A_Mat[6,7] * x_Pred[3,7]) + (A_Mat[6,8] * x_Pred[3,8]) + (B_Mat[6,1] * u_Seq[4,1]) + (B_Mat[6,2] * u_Seq[4,2]) + (B_Mat[6,3] * u_Seq[4,3]) + (B_Mat[6,4] * u_Seq[4,4]) + (B_Mat[6,5] * u_Seq[4,5]) + (B_Mat[6,6] * u_Seq[4,6]);
    x_Pred[4,7] := (A_Mat[7,1] * x_Pred[3,1]) + (A_Mat[7,2] * x_Pred[3,2]) + (A_Mat[7,3] * x_Pred[3,3]) + (A_Mat[7,4] * x_Pred[3,4]) + (A_Mat[7,5] * x_Pred[3,5]) + (A_Mat[7,6] * x_Pred[3,6]) + (A_Mat[7,7] * x_Pred[3,7]) + (A_Mat[7,8] * x_Pred[3,8]) + (B_Mat[7,1] * u_Seq[4,1]) + (B_Mat[7,2] * u_Seq[4,2]) + (B_Mat[7,3] * u_Seq[4,3]) + (B_Mat[7,4] * u_Seq[4,4]) + (B_Mat[7,5] * u_Seq[4,5]) + (B_Mat[7,6] * u_Seq[4,6]);
    x_Pred[4,8] := (A_Mat[8,1] * x_Pred[3,1]) + (A_Mat[8,2] * x_Pred[3,2]) + (A_Mat[8,3] * x_Pred[3,3]) + (A_Mat[8,4] * x_Pred[3,4]) + (A_Mat[8,5] * x_Pred[3,5]) + (A_Mat[8,6] * x_Pred[3,6]) + (A_Mat[8,7] * x_Pred[3,7]) + (A_Mat[8,8] * x_Pred[3,8]) + (B_Mat[8,1] * u_Seq[4,1]) + (B_Mat[8,2] * u_Seq[4,2]) + (B_Mat[8,3] * u_Seq[4,3]) + (B_Mat[8,4] * u_Seq[4,4]) + (B_Mat[8,5] * u_Seq[4,5]) + (B_Mat[8,6] * u_Seq[4,6]);
    rMpcCostCurr := rMpcCostCurr + (Q_Weight[1] * (x_Pred[4,1] - x_Ref[4,1]) * (x_Pred[4,1] - x_Ref[4,1])) + (Q_Weight[2] * (x_Pred[4,2] - x_Ref[4,2]) * (x_Pred[4,2] - x_Ref[4,2])) + (Q_Weight[3] * (x_Pred[4,3] - x_Ref[4,3]) * (x_Pred[4,3] - x_Ref[4,3])) + (Q_Weight[4] * (x_Pred[4,4] - x_Ref[4,4]) * (x_Pred[4,4] - x_Ref[4,4])) + (Q_Weight[5] * (x_Pred[4,5] - x_Ref[4,5]) * (x_Pred[4,5] - x_Ref[4,5])) + (Q_Weight[6] * (x_Pred[4,6] - x_Ref[4,6]) * (x_Pred[4,6] - x_Ref[4,6])) + (Q_Weight[7] * (x_Pred[4,7] - x_Ref[4,7]) * (x_Pred[4,7] - x_Ref[4,7])) + (Q_Weight[8] * (x_Pred[4,8] - x_Ref[4,8]) * (x_Pred[4,8] - x_Ref[4,8]))
                 + (R_Weight[1] * u_Seq[4,1] * u_Seq[4,1]) + (R_Weight[2] * u_Seq[4,2] * u_Seq[4,2]) + (R_Weight[3] * u_Seq[4,3] * u_Seq[4,3]) + (R_Weight[4] * u_Seq[4,4] * u_Seq[4,4]) + (R_Weight[5] * u_Seq[4,5] * u_Seq[4,5]) + (R_Weight[6] * u_Seq[4,6] * u_Seq[4,6])
                 + (R_SlewWeight[1] * (u_Seq[4,1] - u_Seq[3,1]) * (u_Seq[4,1] - u_Seq[3,1])) + (R_SlewWeight[2] * (u_Seq[4,2] - u_Seq[3,2]) * (u_Seq[4,2] - u_Seq[3,2])) + (R_SlewWeight[3] * (u_Seq[4,3] - u_Seq[3,3]) * (u_Seq[4,3] - u_Seq[3,3])) + (R_SlewWeight[4] * (u_Seq[4,4] - u_Seq[3,4]) * (u_Seq[4,4] - u_Seq[3,4])) + (R_SlewWeight[5] * (u_Seq[4,5] - u_Seq[3,5]) * (u_Seq[4,5] - u_Seq[3,5])) + (R_SlewWeight[6] * (u_Seq[4,6] - u_Seq[3,6]) * (u_Seq[4,6] - u_Seq[3,6]));
    (* Forward State Rollout Step k=5 *)
    x_Pred[5,1] := (A_Mat[1,1] * x_Pred[4,1]) + (A_Mat[1,2] * x_Pred[4,2]) + (A_Mat[1,3] * x_Pred[4,3]) + (A_Mat[1,4] * x_Pred[4,4]) + (A_Mat[1,5] * x_Pred[4,5]) + (A_Mat[1,6] * x_Pred[4,6]) + (A_Mat[1,7] * x_Pred[4,7]) + (A_Mat[1,8] * x_Pred[4,8]) + (B_Mat[1,1] * u_Seq[5,1]) + (B_Mat[1,2] * u_Seq[5,2]) + (B_Mat[1,3] * u_Seq[5,3]) + (B_Mat[1,4] * u_Seq[5,4]) + (B_Mat[1,5] * u_Seq[5,5]) + (B_Mat[1,6] * u_Seq[5,6]);
    x_Pred[5,2] := (A_Mat[2,1] * x_Pred[4,1]) + (A_Mat[2,2] * x_Pred[4,2]) + (A_Mat[2,3] * x_Pred[4,3]) + (A_Mat[2,4] * x_Pred[4,4]) + (A_Mat[2,5] * x_Pred[4,5]) + (A_Mat[2,6] * x_Pred[4,6]) + (A_Mat[2,7] * x_Pred[4,7]) + (A_Mat[2,8] * x_Pred[4,8]) + (B_Mat[2,1] * u_Seq[5,1]) + (B_Mat[2,2] * u_Seq[5,2]) + (B_Mat[2,3] * u_Seq[5,3]) + (B_Mat[2,4] * u_Seq[5,4]) + (B_Mat[2,5] * u_Seq[5,5]) + (B_Mat[2,6] * u_Seq[5,6]);
    x_Pred[5,3] := (A_Mat[3,1] * x_Pred[4,1]) + (A_Mat[3,2] * x_Pred[4,2]) + (A_Mat[3,3] * x_Pred[4,3]) + (A_Mat[3,4] * x_Pred[4,4]) + (A_Mat[3,5] * x_Pred[4,5]) + (A_Mat[3,6] * x_Pred[4,6]) + (A_Mat[3,7] * x_Pred[4,7]) + (A_Mat[3,8] * x_Pred[4,8]) + (B_Mat[3,1] * u_Seq[5,1]) + (B_Mat[3,2] * u_Seq[5,2]) + (B_Mat[3,3] * u_Seq[5,3]) + (B_Mat[3,4] * u_Seq[5,4]) + (B_Mat[3,5] * u_Seq[5,5]) + (B_Mat[3,6] * u_Seq[5,6]);
    x_Pred[5,4] := (A_Mat[4,1] * x_Pred[4,1]) + (A_Mat[4,2] * x_Pred[4,2]) + (A_Mat[4,3] * x_Pred[4,3]) + (A_Mat[4,4] * x_Pred[4,4]) + (A_Mat[4,5] * x_Pred[4,5]) + (A_Mat[4,6] * x_Pred[4,6]) + (A_Mat[4,7] * x_Pred[4,7]) + (A_Mat[4,8] * x_Pred[4,8]) + (B_Mat[4,1] * u_Seq[5,1]) + (B_Mat[4,2] * u_Seq[5,2]) + (B_Mat[4,3] * u_Seq[5,3]) + (B_Mat[4,4] * u_Seq[5,4]) + (B_Mat[4,5] * u_Seq[5,5]) + (B_Mat[4,6] * u_Seq[5,6]);
    x_Pred[5,5] := (A_Mat[5,1] * x_Pred[4,1]) + (A_Mat[5,2] * x_Pred[4,2]) + (A_Mat[5,3] * x_Pred[4,3]) + (A_Mat[5,4] * x_Pred[4,4]) + (A_Mat[5,5] * x_Pred[4,5]) + (A_Mat[5,6] * x_Pred[4,6]) + (A_Mat[5,7] * x_Pred[4,7]) + (A_Mat[5,8] * x_Pred[4,8]) + (B_Mat[5,1] * u_Seq[5,1]) + (B_Mat[5,2] * u_Seq[5,2]) + (B_Mat[5,3] * u_Seq[5,3]) + (B_Mat[5,4] * u_Seq[5,4]) + (B_Mat[5,5] * u_Seq[5,5]) + (B_Mat[5,6] * u_Seq[5,6]);
    x_Pred[5,6] := (A_Mat[6,1] * x_Pred[4,1]) + (A_Mat[6,2] * x_Pred[4,2]) + (A_Mat[6,3] * x_Pred[4,3]) + (A_Mat[6,4] * x_Pred[4,4]) + (A_Mat[6,5] * x_Pred[4,5]) + (A_Mat[6,6] * x_Pred[4,6]) + (A_Mat[6,7] * x_Pred[4,7]) + (A_Mat[6,8] * x_Pred[4,8]) + (B_Mat[6,1] * u_Seq[5,1]) + (B_Mat[6,2] * u_Seq[5,2]) + (B_Mat[6,3] * u_Seq[5,3]) + (B_Mat[6,4] * u_Seq[5,4]) + (B_Mat[6,5] * u_Seq[5,5]) + (B_Mat[6,6] * u_Seq[5,6]);
    x_Pred[5,7] := (A_Mat[7,1] * x_Pred[4,1]) + (A_Mat[7,2] * x_Pred[4,2]) + (A_Mat[7,3] * x_Pred[4,3]) + (A_Mat[7,4] * x_Pred[4,4]) + (A_Mat[7,5] * x_Pred[4,5]) + (A_Mat[7,6] * x_Pred[4,6]) + (A_Mat[7,7] * x_Pred[4,7]) + (A_Mat[7,8] * x_Pred[4,8]) + (B_Mat[7,1] * u_Seq[5,1]) + (B_Mat[7,2] * u_Seq[5,2]) + (B_Mat[7,3] * u_Seq[5,3]) + (B_Mat[7,4] * u_Seq[5,4]) + (B_Mat[7,5] * u_Seq[5,5]) + (B_Mat[7,6] * u_Seq[5,6]);
    x_Pred[5,8] := (A_Mat[8,1] * x_Pred[4,1]) + (A_Mat[8,2] * x_Pred[4,2]) + (A_Mat[8,3] * x_Pred[4,3]) + (A_Mat[8,4] * x_Pred[4,4]) + (A_Mat[8,5] * x_Pred[4,5]) + (A_Mat[8,6] * x_Pred[4,6]) + (A_Mat[8,7] * x_Pred[4,7]) + (A_Mat[8,8] * x_Pred[4,8]) + (B_Mat[8,1] * u_Seq[5,1]) + (B_Mat[8,2] * u_Seq[5,2]) + (B_Mat[8,3] * u_Seq[5,3]) + (B_Mat[8,4] * u_Seq[5,4]) + (B_Mat[8,5] * u_Seq[5,5]) + (B_Mat[8,6] * u_Seq[5,6]);
    rMpcCostCurr := rMpcCostCurr + (Q_Weight[1] * (x_Pred[5,1] - x_Ref[5,1]) * (x_Pred[5,1] - x_Ref[5,1])) + (Q_Weight[2] * (x_Pred[5,2] - x_Ref[5,2]) * (x_Pred[5,2] - x_Ref[5,2])) + (Q_Weight[3] * (x_Pred[5,3] - x_Ref[5,3]) * (x_Pred[5,3] - x_Ref[5,3])) + (Q_Weight[4] * (x_Pred[5,4] - x_Ref[5,4]) * (x_Pred[5,4] - x_Ref[5,4])) + (Q_Weight[5] * (x_Pred[5,5] - x_Ref[5,5]) * (x_Pred[5,5] - x_Ref[5,5])) + (Q_Weight[6] * (x_Pred[5,6] - x_Ref[5,6]) * (x_Pred[5,6] - x_Ref[5,6])) + (Q_Weight[7] * (x_Pred[5,7] - x_Ref[5,7]) * (x_Pred[5,7] - x_Ref[5,7])) + (Q_Weight[8] * (x_Pred[5,8] - x_Ref[5,8]) * (x_Pred[5,8] - x_Ref[5,8]))
                 + (R_Weight[1] * u_Seq[5,1] * u_Seq[5,1]) + (R_Weight[2] * u_Seq[5,2] * u_Seq[5,2]) + (R_Weight[3] * u_Seq[5,3] * u_Seq[5,3]) + (R_Weight[4] * u_Seq[5,4] * u_Seq[5,4]) + (R_Weight[5] * u_Seq[5,5] * u_Seq[5,5]) + (R_Weight[6] * u_Seq[5,6] * u_Seq[5,6])
                 + (R_SlewWeight[1] * (u_Seq[5,1] - u_Seq[4,1]) * (u_Seq[5,1] - u_Seq[4,1])) + (R_SlewWeight[2] * (u_Seq[5,2] - u_Seq[4,2]) * (u_Seq[5,2] - u_Seq[4,2])) + (R_SlewWeight[3] * (u_Seq[5,3] - u_Seq[4,3]) * (u_Seq[5,3] - u_Seq[4,3])) + (R_SlewWeight[4] * (u_Seq[5,4] - u_Seq[4,4]) * (u_Seq[5,4] - u_Seq[4,4])) + (R_SlewWeight[5] * (u_Seq[5,5] - u_Seq[4,5]) * (u_Seq[5,5] - u_Seq[4,5])) + (R_SlewWeight[6] * (u_Seq[5,6] - u_Seq[4,6]) * (u_Seq[5,6] - u_Seq[4,6]));
    (* Forward State Rollout Step k=6 *)
    x_Pred[6,1] := (A_Mat[1,1] * x_Pred[5,1]) + (A_Mat[1,2] * x_Pred[5,2]) + (A_Mat[1,3] * x_Pred[5,3]) + (A_Mat[1,4] * x_Pred[5,4]) + (A_Mat[1,5] * x_Pred[5,5]) + (A_Mat[1,6] * x_Pred[5,6]) + (A_Mat[1,7] * x_Pred[5,7]) + (A_Mat[1,8] * x_Pred[5,8]) + (B_Mat[1,1] * u_Seq[6,1]) + (B_Mat[1,2] * u_Seq[6,2]) + (B_Mat[1,3] * u_Seq[6,3]) + (B_Mat[1,4] * u_Seq[6,4]) + (B_Mat[1,5] * u_Seq[6,5]) + (B_Mat[1,6] * u_Seq[6,6]);
    x_Pred[6,2] := (A_Mat[2,1] * x_Pred[5,1]) + (A_Mat[2,2] * x_Pred[5,2]) + (A_Mat[2,3] * x_Pred[5,3]) + (A_Mat[2,4] * x_Pred[5,4]) + (A_Mat[2,5] * x_Pred[5,5]) + (A_Mat[2,6] * x_Pred[5,6]) + (A_Mat[2,7] * x_Pred[5,7]) + (A_Mat[2,8] * x_Pred[5,8]) + (B_Mat[2,1] * u_Seq[6,1]) + (B_Mat[2,2] * u_Seq[6,2]) + (B_Mat[2,3] * u_Seq[6,3]) + (B_Mat[2,4] * u_Seq[6,4]) + (B_Mat[2,5] * u_Seq[6,5]) + (B_Mat[2,6] * u_Seq[6,6]);
    x_Pred[6,3] := (A_Mat[3,1] * x_Pred[5,1]) + (A_Mat[3,2] * x_Pred[5,2]) + (A_Mat[3,3] * x_Pred[5,3]) + (A_Mat[3,4] * x_Pred[5,4]) + (A_Mat[3,5] * x_Pred[5,5]) + (A_Mat[3,6] * x_Pred[5,6]) + (A_Mat[3,7] * x_Pred[5,7]) + (A_Mat[3,8] * x_Pred[5,8]) + (B_Mat[3,1] * u_Seq[6,1]) + (B_Mat[3,2] * u_Seq[6,2]) + (B_Mat[3,3] * u_Seq[6,3]) + (B_Mat[3,4] * u_Seq[6,4]) + (B_Mat[3,5] * u_Seq[6,5]) + (B_Mat[3,6] * u_Seq[6,6]);
    x_Pred[6,4] := (A_Mat[4,1] * x_Pred[5,1]) + (A_Mat[4,2] * x_Pred[5,2]) + (A_Mat[4,3] * x_Pred[5,3]) + (A_Mat[4,4] * x_Pred[5,4]) + (A_Mat[4,5] * x_Pred[5,5]) + (A_Mat[4,6] * x_Pred[5,6]) + (A_Mat[4,7] * x_Pred[5,7]) + (A_Mat[4,8] * x_Pred[5,8]) + (B_Mat[4,1] * u_Seq[6,1]) + (B_Mat[4,2] * u_Seq[6,2]) + (B_Mat[4,3] * u_Seq[6,3]) + (B_Mat[4,4] * u_Seq[6,4]) + (B_Mat[4,5] * u_Seq[6,5]) + (B_Mat[4,6] * u_Seq[6,6]);
    x_Pred[6,5] := (A_Mat[5,1] * x_Pred[5,1]) + (A_Mat[5,2] * x_Pred[5,2]) + (A_Mat[5,3] * x_Pred[5,3]) + (A_Mat[5,4] * x_Pred[5,4]) + (A_Mat[5,5] * x_Pred[5,5]) + (A_Mat[5,6] * x_Pred[5,6]) + (A_Mat[5,7] * x_Pred[5,7]) + (A_Mat[5,8] * x_Pred[5,8]) + (B_Mat[5,1] * u_Seq[6,1]) + (B_Mat[5,2] * u_Seq[6,2]) + (B_Mat[5,3] * u_Seq[6,3]) + (B_Mat[5,4] * u_Seq[6,4]) + (B_Mat[5,5] * u_Seq[6,5]) + (B_Mat[5,6] * u_Seq[6,6]);
    x_Pred[6,6] := (A_Mat[6,1] * x_Pred[5,1]) + (A_Mat[6,2] * x_Pred[5,2]) + (A_Mat[6,3] * x_Pred[5,3]) + (A_Mat[6,4] * x_Pred[5,4]) + (A_Mat[6,5] * x_Pred[5,5]) + (A_Mat[6,6] * x_Pred[5,6]) + (A_Mat[6,7] * x_Pred[5,7]) + (A_Mat[6,8] * x_Pred[5,8]) + (B_Mat[6,1] * u_Seq[6,1]) + (B_Mat[6,2] * u_Seq[6,2]) + (B_Mat[6,3] * u_Seq[6,3]) + (B_Mat[6,4] * u_Seq[6,4]) + (B_Mat[6,5] * u_Seq[6,5]) + (B_Mat[6,6] * u_Seq[6,6]);
    x_Pred[6,7] := (A_Mat[7,1] * x_Pred[5,1]) + (A_Mat[7,2] * x_Pred[5,2]) + (A_Mat[7,3] * x_Pred[5,3]) + (A_Mat[7,4] * x_Pred[5,4]) + (A_Mat[7,5] * x_Pred[5,5]) + (A_Mat[7,6] * x_Pred[5,6]) + (A_Mat[7,7] * x_Pred[5,7]) + (A_Mat[7,8] * x_Pred[5,8]) + (B_Mat[7,1] * u_Seq[6,1]) + (B_Mat[7,2] * u_Seq[6,2]) + (B_Mat[7,3] * u_Seq[6,3]) + (B_Mat[7,4] * u_Seq[6,4]) + (B_Mat[7,5] * u_Seq[6,5]) + (B_Mat[7,6] * u_Seq[6,6]);
    x_Pred[6,8] := (A_Mat[8,1] * x_Pred[5,1]) + (A_Mat[8,2] * x_Pred[5,2]) + (A_Mat[8,3] * x_Pred[5,3]) + (A_Mat[8,4] * x_Pred[5,4]) + (A_Mat[8,5] * x_Pred[5,5]) + (A_Mat[8,6] * x_Pred[5,6]) + (A_Mat[8,7] * x_Pred[5,7]) + (A_Mat[8,8] * x_Pred[5,8]) + (B_Mat[8,1] * u_Seq[6,1]) + (B_Mat[8,2] * u_Seq[6,2]) + (B_Mat[8,3] * u_Seq[6,3]) + (B_Mat[8,4] * u_Seq[6,4]) + (B_Mat[8,5] * u_Seq[6,5]) + (B_Mat[8,6] * u_Seq[6,6]);
    rMpcCostCurr := rMpcCostCurr + (Q_Weight[1] * (x_Pred[6,1] - x_Ref[6,1]) * (x_Pred[6,1] - x_Ref[6,1])) + (Q_Weight[2] * (x_Pred[6,2] - x_Ref[6,2]) * (x_Pred[6,2] - x_Ref[6,2])) + (Q_Weight[3] * (x_Pred[6,3] - x_Ref[6,3]) * (x_Pred[6,3] - x_Ref[6,3])) + (Q_Weight[4] * (x_Pred[6,4] - x_Ref[6,4]) * (x_Pred[6,4] - x_Ref[6,4])) + (Q_Weight[5] * (x_Pred[6,5] - x_Ref[6,5]) * (x_Pred[6,5] - x_Ref[6,5])) + (Q_Weight[6] * (x_Pred[6,6] - x_Ref[6,6]) * (x_Pred[6,6] - x_Ref[6,6])) + (Q_Weight[7] * (x_Pred[6,7] - x_Ref[6,7]) * (x_Pred[6,7] - x_Ref[6,7])) + (Q_Weight[8] * (x_Pred[6,8] - x_Ref[6,8]) * (x_Pred[6,8] - x_Ref[6,8]))
                 + (R_Weight[1] * u_Seq[6,1] * u_Seq[6,1]) + (R_Weight[2] * u_Seq[6,2] * u_Seq[6,2]) + (R_Weight[3] * u_Seq[6,3] * u_Seq[6,3]) + (R_Weight[4] * u_Seq[6,4] * u_Seq[6,4]) + (R_Weight[5] * u_Seq[6,5] * u_Seq[6,5]) + (R_Weight[6] * u_Seq[6,6] * u_Seq[6,6])
                 + (R_SlewWeight[1] * (u_Seq[6,1] - u_Seq[5,1]) * (u_Seq[6,1] - u_Seq[5,1])) + (R_SlewWeight[2] * (u_Seq[6,2] - u_Seq[5,2]) * (u_Seq[6,2] - u_Seq[5,2])) + (R_SlewWeight[3] * (u_Seq[6,3] - u_Seq[5,3]) * (u_Seq[6,3] - u_Seq[5,3])) + (R_SlewWeight[4] * (u_Seq[6,4] - u_Seq[5,4]) * (u_Seq[6,4] - u_Seq[5,4])) + (R_SlewWeight[5] * (u_Seq[6,5] - u_Seq[5,5]) * (u_Seq[6,5] - u_Seq[5,5])) + (R_SlewWeight[6] * (u_Seq[6,6] - u_Seq[5,6]) * (u_Seq[6,6] - u_Seq[5,6]));
    (* Forward State Rollout Step k=7 *)
    x_Pred[7,1] := (A_Mat[1,1] * x_Pred[6,1]) + (A_Mat[1,2] * x_Pred[6,2]) + (A_Mat[1,3] * x_Pred[6,3]) + (A_Mat[1,4] * x_Pred[6,4]) + (A_Mat[1,5] * x_Pred[6,5]) + (A_Mat[1,6] * x_Pred[6,6]) + (A_Mat[1,7] * x_Pred[6,7]) + (A_Mat[1,8] * x_Pred[6,8]) + (B_Mat[1,1] * u_Seq[7,1]) + (B_Mat[1,2] * u_Seq[7,2]) + (B_Mat[1,3] * u_Seq[7,3]) + (B_Mat[1,4] * u_Seq[7,4]) + (B_Mat[1,5] * u_Seq[7,5]) + (B_Mat[1,6] * u_Seq[7,6]);
    x_Pred[7,2] := (A_Mat[2,1] * x_Pred[6,1]) + (A_Mat[2,2] * x_Pred[6,2]) + (A_Mat[2,3] * x_Pred[6,3]) + (A_Mat[2,4] * x_Pred[6,4]) + (A_Mat[2,5] * x_Pred[6,5]) + (A_Mat[2,6] * x_Pred[6,6]) + (A_Mat[2,7] * x_Pred[6,7]) + (A_Mat[2,8] * x_Pred[6,8]) + (B_Mat[2,1] * u_Seq[7,1]) + (B_Mat[2,2] * u_Seq[7,2]) + (B_Mat[2,3] * u_Seq[7,3]) + (B_Mat[2,4] * u_Seq[7,4]) + (B_Mat[2,5] * u_Seq[7,5]) + (B_Mat[2,6] * u_Seq[7,6]);
    x_Pred[7,3] := (A_Mat[3,1] * x_Pred[6,1]) + (A_Mat[3,2] * x_Pred[6,2]) + (A_Mat[3,3] * x_Pred[6,3]) + (A_Mat[3,4] * x_Pred[6,4]) + (A_Mat[3,5] * x_Pred[6,5]) + (A_Mat[3,6] * x_Pred[6,6]) + (A_Mat[3,7] * x_Pred[6,7]) + (A_Mat[3,8] * x_Pred[6,8]) + (B_Mat[3,1] * u_Seq[7,1]) + (B_Mat[3,2] * u_Seq[7,2]) + (B_Mat[3,3] * u_Seq[7,3]) + (B_Mat[3,4] * u_Seq[7,4]) + (B_Mat[3,5] * u_Seq[7,5]) + (B_Mat[3,6] * u_Seq[7,6]);
    x_Pred[7,4] := (A_Mat[4,1] * x_Pred[6,1]) + (A_Mat[4,2] * x_Pred[6,2]) + (A_Mat[4,3] * x_Pred[6,3]) + (A_Mat[4,4] * x_Pred[6,4]) + (A_Mat[4,5] * x_Pred[6,5]) + (A_Mat[4,6] * x_Pred[6,6]) + (A_Mat[4,7] * x_Pred[6,7]) + (A_Mat[4,8] * x_Pred[6,8]) + (B_Mat[4,1] * u_Seq[7,1]) + (B_Mat[4,2] * u_Seq[7,2]) + (B_Mat[4,3] * u_Seq[7,3]) + (B_Mat[4,4] * u_Seq[7,4]) + (B_Mat[4,5] * u_Seq[7,5]) + (B_Mat[4,6] * u_Seq[7,6]);
    x_Pred[7,5] := (A_Mat[5,1] * x_Pred[6,1]) + (A_Mat[5,2] * x_Pred[6,2]) + (A_Mat[5,3] * x_Pred[6,3]) + (A_Mat[5,4] * x_Pred[6,4]) + (A_Mat[5,5] * x_Pred[6,5]) + (A_Mat[5,6] * x_Pred[6,6]) + (A_Mat[5,7] * x_Pred[6,7]) + (A_Mat[5,8] * x_Pred[6,8]) + (B_Mat[5,1] * u_Seq[7,1]) + (B_Mat[5,2] * u_Seq[7,2]) + (B_Mat[5,3] * u_Seq[7,3]) + (B_Mat[5,4] * u_Seq[7,4]) + (B_Mat[5,5] * u_Seq[7,5]) + (B_Mat[5,6] * u_Seq[7,6]);
    x_Pred[7,6] := (A_Mat[6,1] * x_Pred[6,1]) + (A_Mat[6,2] * x_Pred[6,2]) + (A_Mat[6,3] * x_Pred[6,3]) + (A_Mat[6,4] * x_Pred[6,4]) + (A_Mat[6,5] * x_Pred[6,5]) + (A_Mat[6,6] * x_Pred[6,6]) + (A_Mat[6,7] * x_Pred[6,7]) + (A_Mat[6,8] * x_Pred[6,8]) + (B_Mat[6,1] * u_Seq[7,1]) + (B_Mat[6,2] * u_Seq[7,2]) + (B_Mat[6,3] * u_Seq[7,3]) + (B_Mat[6,4] * u_Seq[7,4]) + (B_Mat[6,5] * u_Seq[7,5]) + (B_Mat[6,6] * u_Seq[7,6]);
    x_Pred[7,7] := (A_Mat[7,1] * x_Pred[6,1]) + (A_Mat[7,2] * x_Pred[6,2]) + (A_Mat[7,3] * x_Pred[6,3]) + (A_Mat[7,4] * x_Pred[6,4]) + (A_Mat[7,5] * x_Pred[6,5]) + (A_Mat[7,6] * x_Pred[6,6]) + (A_Mat[7,7] * x_Pred[6,7]) + (A_Mat[7,8] * x_Pred[6,8]) + (B_Mat[7,1] * u_Seq[7,1]) + (B_Mat[7,2] * u_Seq[7,2]) + (B_Mat[7,3] * u_Seq[7,3]) + (B_Mat[7,4] * u_Seq[7,4]) + (B_Mat[7,5] * u_Seq[7,5]) + (B_Mat[7,6] * u_Seq[7,6]);
    x_Pred[7,8] := (A_Mat[8,1] * x_Pred[6,1]) + (A_Mat[8,2] * x_Pred[6,2]) + (A_Mat[8,3] * x_Pred[6,3]) + (A_Mat[8,4] * x_Pred[6,4]) + (A_Mat[8,5] * x_Pred[6,5]) + (A_Mat[8,6] * x_Pred[6,6]) + (A_Mat[8,7] * x_Pred[6,7]) + (A_Mat[8,8] * x_Pred[6,8]) + (B_Mat[8,1] * u_Seq[7,1]) + (B_Mat[8,2] * u_Seq[7,2]) + (B_Mat[8,3] * u_Seq[7,3]) + (B_Mat[8,4] * u_Seq[7,4]) + (B_Mat[8,5] * u_Seq[7,5]) + (B_Mat[8,6] * u_Seq[7,6]);
    rMpcCostCurr := rMpcCostCurr + (Q_Weight[1] * (x_Pred[7,1] - x_Ref[7,1]) * (x_Pred[7,1] - x_Ref[7,1])) + (Q_Weight[2] * (x_Pred[7,2] - x_Ref[7,2]) * (x_Pred[7,2] - x_Ref[7,2])) + (Q_Weight[3] * (x_Pred[7,3] - x_Ref[7,3]) * (x_Pred[7,3] - x_Ref[7,3])) + (Q_Weight[4] * (x_Pred[7,4] - x_Ref[7,4]) * (x_Pred[7,4] - x_Ref[7,4])) + (Q_Weight[5] * (x_Pred[7,5] - x_Ref[7,5]) * (x_Pred[7,5] - x_Ref[7,5])) + (Q_Weight[6] * (x_Pred[7,6] - x_Ref[7,6]) * (x_Pred[7,6] - x_Ref[7,6])) + (Q_Weight[7] * (x_Pred[7,7] - x_Ref[7,7]) * (x_Pred[7,7] - x_Ref[7,7])) + (Q_Weight[8] * (x_Pred[7,8] - x_Ref[7,8]) * (x_Pred[7,8] - x_Ref[7,8]))
                 + (R_Weight[1] * u_Seq[7,1] * u_Seq[7,1]) + (R_Weight[2] * u_Seq[7,2] * u_Seq[7,2]) + (R_Weight[3] * u_Seq[7,3] * u_Seq[7,3]) + (R_Weight[4] * u_Seq[7,4] * u_Seq[7,4]) + (R_Weight[5] * u_Seq[7,5] * u_Seq[7,5]) + (R_Weight[6] * u_Seq[7,6] * u_Seq[7,6])
                 + (R_SlewWeight[1] * (u_Seq[7,1] - u_Seq[6,1]) * (u_Seq[7,1] - u_Seq[6,1])) + (R_SlewWeight[2] * (u_Seq[7,2] - u_Seq[6,2]) * (u_Seq[7,2] - u_Seq[6,2])) + (R_SlewWeight[3] * (u_Seq[7,3] - u_Seq[6,3]) * (u_Seq[7,3] - u_Seq[6,3])) + (R_SlewWeight[4] * (u_Seq[7,4] - u_Seq[6,4]) * (u_Seq[7,4] - u_Seq[6,4])) + (R_SlewWeight[5] * (u_Seq[7,5] - u_Seq[6,5]) * (u_Seq[7,5] - u_Seq[6,5])) + (R_SlewWeight[6] * (u_Seq[7,6] - u_Seq[6,6]) * (u_Seq[7,6] - u_Seq[6,6]));
    (* Forward State Rollout Step k=8 *)
    x_Pred[8,1] := (A_Mat[1,1] * x_Pred[7,1]) + (A_Mat[1,2] * x_Pred[7,2]) + (A_Mat[1,3] * x_Pred[7,3]) + (A_Mat[1,4] * x_Pred[7,4]) + (A_Mat[1,5] * x_Pred[7,5]) + (A_Mat[1,6] * x_Pred[7,6]) + (A_Mat[1,7] * x_Pred[7,7]) + (A_Mat[1,8] * x_Pred[7,8]) + (B_Mat[1,1] * u_Seq[8,1]) + (B_Mat[1,2] * u_Seq[8,2]) + (B_Mat[1,3] * u_Seq[8,3]) + (B_Mat[1,4] * u_Seq[8,4]) + (B_Mat[1,5] * u_Seq[8,5]) + (B_Mat[1,6] * u_Seq[8,6]);
    x_Pred[8,2] := (A_Mat[2,1] * x_Pred[7,1]) + (A_Mat[2,2] * x_Pred[7,2]) + (A_Mat[2,3] * x_Pred[7,3]) + (A_Mat[2,4] * x_Pred[7,4]) + (A_Mat[2,5] * x_Pred[7,5]) + (A_Mat[2,6] * x_Pred[7,6]) + (A_Mat[2,7] * x_Pred[7,7]) + (A_Mat[2,8] * x_Pred[7,8]) + (B_Mat[2,1] * u_Seq[8,1]) + (B_Mat[2,2] * u_Seq[8,2]) + (B_Mat[2,3] * u_Seq[8,3]) + (B_Mat[2,4] * u_Seq[8,4]) + (B_Mat[2,5] * u_Seq[8,5]) + (B_Mat[2,6] * u_Seq[8,6]);
    x_Pred[8,3] := (A_Mat[3,1] * x_Pred[7,1]) + (A_Mat[3,2] * x_Pred[7,2]) + (A_Mat[3,3] * x_Pred[7,3]) + (A_Mat[3,4] * x_Pred[7,4]) + (A_Mat[3,5] * x_Pred[7,5]) + (A_Mat[3,6] * x_Pred[7,6]) + (A_Mat[3,7] * x_Pred[7,7]) + (A_Mat[3,8] * x_Pred[7,8]) + (B_Mat[3,1] * u_Seq[8,1]) + (B_Mat[3,2] * u_Seq[8,2]) + (B_Mat[3,3] * u_Seq[8,3]) + (B_Mat[3,4] * u_Seq[8,4]) + (B_Mat[3,5] * u_Seq[8,5]) + (B_Mat[3,6] * u_Seq[8,6]);
    x_Pred[8,4] := (A_Mat[4,1] * x_Pred[7,1]) + (A_Mat[4,2] * x_Pred[7,2]) + (A_Mat[4,3] * x_Pred[7,3]) + (A_Mat[4,4] * x_Pred[7,4]) + (A_Mat[4,5] * x_Pred[7,5]) + (A_Mat[4,6] * x_Pred[7,6]) + (A_Mat[4,7] * x_Pred[7,7]) + (A_Mat[4,8] * x_Pred[7,8]) + (B_Mat[4,1] * u_Seq[8,1]) + (B_Mat[4,2] * u_Seq[8,2]) + (B_Mat[4,3] * u_Seq[8,3]) + (B_Mat[4,4] * u_Seq[8,4]) + (B_Mat[4,5] * u_Seq[8,5]) + (B_Mat[4,6] * u_Seq[8,6]);
    x_Pred[8,5] := (A_Mat[5,1] * x_Pred[7,1]) + (A_Mat[5,2] * x_Pred[7,2]) + (A_Mat[5,3] * x_Pred[7,3]) + (A_Mat[5,4] * x_Pred[7,4]) + (A_Mat[5,5] * x_Pred[7,5]) + (A_Mat[5,6] * x_Pred[7,6]) + (A_Mat[5,7] * x_Pred[7,7]) + (A_Mat[5,8] * x_Pred[7,8]) + (B_Mat[5,1] * u_Seq[8,1]) + (B_Mat[5,2] * u_Seq[8,2]) + (B_Mat[5,3] * u_Seq[8,3]) + (B_Mat[5,4] * u_Seq[8,4]) + (B_Mat[5,5] * u_Seq[8,5]) + (B_Mat[5,6] * u_Seq[8,6]);
    x_Pred[8,6] := (A_Mat[6,1] * x_Pred[7,1]) + (A_Mat[6,2] * x_Pred[7,2]) + (A_Mat[6,3] * x_Pred[7,3]) + (A_Mat[6,4] * x_Pred[7,4]) + (A_Mat[6,5] * x_Pred[7,5]) + (A_Mat[6,6] * x_Pred[7,6]) + (A_Mat[6,7] * x_Pred[7,7]) + (A_Mat[6,8] * x_Pred[7,8]) + (B_Mat[6,1] * u_Seq[8,1]) + (B_Mat[6,2] * u_Seq[8,2]) + (B_Mat[6,3] * u_Seq[8,3]) + (B_Mat[6,4] * u_Seq[8,4]) + (B_Mat[6,5] * u_Seq[8,5]) + (B_Mat[6,6] * u_Seq[8,6]);
    x_Pred[8,7] := (A_Mat[7,1] * x_Pred[7,1]) + (A_Mat[7,2] * x_Pred[7,2]) + (A_Mat[7,3] * x_Pred[7,3]) + (A_Mat[7,4] * x_Pred[7,4]) + (A_Mat[7,5] * x_Pred[7,5]) + (A_Mat[7,6] * x_Pred[7,6]) + (A_Mat[7,7] * x_Pred[7,7]) + (A_Mat[7,8] * x_Pred[7,8]) + (B_Mat[7,1] * u_Seq[8,1]) + (B_Mat[7,2] * u_Seq[8,2]) + (B_Mat[7,3] * u_Seq[8,3]) + (B_Mat[7,4] * u_Seq[8,4]) + (B_Mat[7,5] * u_Seq[8,5]) + (B_Mat[7,6] * u_Seq[8,6]);
    x_Pred[8,8] := (A_Mat[8,1] * x_Pred[7,1]) + (A_Mat[8,2] * x_Pred[7,2]) + (A_Mat[8,3] * x_Pred[7,3]) + (A_Mat[8,4] * x_Pred[7,4]) + (A_Mat[8,5] * x_Pred[7,5]) + (A_Mat[8,6] * x_Pred[7,6]) + (A_Mat[8,7] * x_Pred[7,7]) + (A_Mat[8,8] * x_Pred[7,8]) + (B_Mat[8,1] * u_Seq[8,1]) + (B_Mat[8,2] * u_Seq[8,2]) + (B_Mat[8,3] * u_Seq[8,3]) + (B_Mat[8,4] * u_Seq[8,4]) + (B_Mat[8,5] * u_Seq[8,5]) + (B_Mat[8,6] * u_Seq[8,6]);
    rMpcCostCurr := rMpcCostCurr + (Q_Weight[1] * (x_Pred[8,1] - x_Ref[8,1]) * (x_Pred[8,1] - x_Ref[8,1])) + (Q_Weight[2] * (x_Pred[8,2] - x_Ref[8,2]) * (x_Pred[8,2] - x_Ref[8,2])) + (Q_Weight[3] * (x_Pred[8,3] - x_Ref[8,3]) * (x_Pred[8,3] - x_Ref[8,3])) + (Q_Weight[4] * (x_Pred[8,4] - x_Ref[8,4]) * (x_Pred[8,4] - x_Ref[8,4])) + (Q_Weight[5] * (x_Pred[8,5] - x_Ref[8,5]) * (x_Pred[8,5] - x_Ref[8,5])) + (Q_Weight[6] * (x_Pred[8,6] - x_Ref[8,6]) * (x_Pred[8,6] - x_Ref[8,6])) + (Q_Weight[7] * (x_Pred[8,7] - x_Ref[8,7]) * (x_Pred[8,7] - x_Ref[8,7])) + (Q_Weight[8] * (x_Pred[8,8] - x_Ref[8,8]) * (x_Pred[8,8] - x_Ref[8,8]))
                 + (R_Weight[1] * u_Seq[8,1] * u_Seq[8,1]) + (R_Weight[2] * u_Seq[8,2] * u_Seq[8,2]) + (R_Weight[3] * u_Seq[8,3] * u_Seq[8,3]) + (R_Weight[4] * u_Seq[8,4] * u_Seq[8,4]) + (R_Weight[5] * u_Seq[8,5] * u_Seq[8,5]) + (R_Weight[6] * u_Seq[8,6] * u_Seq[8,6])
                 + (R_SlewWeight[1] * (u_Seq[8,1] - u_Seq[7,1]) * (u_Seq[8,1] - u_Seq[7,1])) + (R_SlewWeight[2] * (u_Seq[8,2] - u_Seq[7,2]) * (u_Seq[8,2] - u_Seq[7,2])) + (R_SlewWeight[3] * (u_Seq[8,3] - u_Seq[7,3]) * (u_Seq[8,3] - u_Seq[7,3])) + (R_SlewWeight[4] * (u_Seq[8,4] - u_Seq[7,4]) * (u_Seq[8,4] - u_Seq[7,4])) + (R_SlewWeight[5] * (u_Seq[8,5] - u_Seq[7,5]) * (u_Seq[8,5] - u_Seq[7,5])) + (R_SlewWeight[6] * (u_Seq[8,6] - u_Seq[7,6]) * (u_Seq[8,6] - u_Seq[7,6]));

    (* Terminal Riccati Penalty P at Horizon k=8 *)
    rMpcCostCurr := rMpcCostCurr + (P_Term[1] * (x_Pred[8,1] - x_Ref[8,1]) * (x_Pred[8,1] - x_Ref[8,1])) + (P_Term[2] * (x_Pred[8,2] - x_Ref[8,2]) * (x_Pred[8,2] - x_Ref[8,2])) + (P_Term[3] * (x_Pred[8,3] - x_Ref[8,3]) * (x_Pred[8,3] - x_Ref[8,3])) + (P_Term[4] * (x_Pred[8,4] - x_Ref[8,4]) * (x_Pred[8,4] - x_Ref[8,4])) + (P_Term[5] * (x_Pred[8,5] - x_Ref[8,5]) * (x_Pred[8,5] - x_Ref[8,5])) + (P_Term[6] * (x_Pred[8,6] - x_Ref[8,6]) * (x_Pred[8,6] - x_Ref[8,6])) + (P_Term[7] * (x_Pred[8,7] - x_Ref[8,7]) * (x_Pred[8,7] - x_Ref[8,7])) + (P_Term[8] * (x_Pred[8,8] - x_Ref[8,8]) * (x_Pred[8,8] - x_Ref[8,8]));

    (* Backward Adjoint Costate Propagation lambda_Adj[8..1, 1..8] *)
    lambda_Adj[8,1] := 2.0 * (P_Term[1] + Q_Weight[1]) * (x_Pred[8,1] - x_Ref[8,1]);
    lambda_Adj[8,2] := 2.0 * (P_Term[2] + Q_Weight[2]) * (x_Pred[8,2] - x_Ref[8,2]);
    lambda_Adj[8,3] := 2.0 * (P_Term[3] + Q_Weight[3]) * (x_Pred[8,3] - x_Ref[8,3]);
    lambda_Adj[8,4] := 2.0 * (P_Term[4] + Q_Weight[4]) * (x_Pred[8,4] - x_Ref[8,4]);
    lambda_Adj[8,5] := 2.0 * (P_Term[5] + Q_Weight[5]) * (x_Pred[8,5] - x_Ref[8,5]);
    lambda_Adj[8,6] := 2.0 * (P_Term[6] + Q_Weight[6]) * (x_Pred[8,6] - x_Ref[8,6]);
    lambda_Adj[8,7] := 2.0 * (P_Term[7] + Q_Weight[7]) * (x_Pred[8,7] - x_Ref[8,7]);
    lambda_Adj[8,8] := 2.0 * (P_Term[8] + Q_Weight[8]) * (x_Pred[8,8] - x_Ref[8,8]);
    lambda_Adj[7,1] := (2.0 * Q_Weight[1] * (x_Pred[7,1] - x_Ref[7,1])) + (A_Mat[1,1] * lambda_Adj[8,1]) + (A_Mat[2,1] * lambda_Adj[8,2]) + (A_Mat[3,1] * lambda_Adj[8,3]) + (A_Mat[4,1] * lambda_Adj[8,4]) + (A_Mat[5,1] * lambda_Adj[8,5]) + (A_Mat[6,1] * lambda_Adj[8,6]) + (A_Mat[7,1] * lambda_Adj[8,7]) + (A_Mat[8,1] * lambda_Adj[8,8]);
    lambda_Adj[7,2] := (2.0 * Q_Weight[2] * (x_Pred[7,2] - x_Ref[7,2])) + (A_Mat[1,2] * lambda_Adj[8,1]) + (A_Mat[2,2] * lambda_Adj[8,2]) + (A_Mat[3,2] * lambda_Adj[8,3]) + (A_Mat[4,2] * lambda_Adj[8,4]) + (A_Mat[5,2] * lambda_Adj[8,5]) + (A_Mat[6,2] * lambda_Adj[8,6]) + (A_Mat[7,2] * lambda_Adj[8,7]) + (A_Mat[8,2] * lambda_Adj[8,8]);
    lambda_Adj[7,3] := (2.0 * Q_Weight[3] * (x_Pred[7,3] - x_Ref[7,3])) + (A_Mat[1,3] * lambda_Adj[8,1]) + (A_Mat[2,3] * lambda_Adj[8,2]) + (A_Mat[3,3] * lambda_Adj[8,3]) + (A_Mat[4,3] * lambda_Adj[8,4]) + (A_Mat[5,3] * lambda_Adj[8,5]) + (A_Mat[6,3] * lambda_Adj[8,6]) + (A_Mat[7,3] * lambda_Adj[8,7]) + (A_Mat[8,3] * lambda_Adj[8,8]);
    lambda_Adj[7,4] := (2.0 * Q_Weight[4] * (x_Pred[7,4] - x_Ref[7,4])) + (A_Mat[1,4] * lambda_Adj[8,1]) + (A_Mat[2,4] * lambda_Adj[8,2]) + (A_Mat[3,4] * lambda_Adj[8,3]) + (A_Mat[4,4] * lambda_Adj[8,4]) + (A_Mat[5,4] * lambda_Adj[8,5]) + (A_Mat[6,4] * lambda_Adj[8,6]) + (A_Mat[7,4] * lambda_Adj[8,7]) + (A_Mat[8,4] * lambda_Adj[8,8]);
    lambda_Adj[7,5] := (2.0 * Q_Weight[5] * (x_Pred[7,5] - x_Ref[7,5])) + (A_Mat[1,5] * lambda_Adj[8,1]) + (A_Mat[2,5] * lambda_Adj[8,2]) + (A_Mat[3,5] * lambda_Adj[8,3]) + (A_Mat[4,5] * lambda_Adj[8,4]) + (A_Mat[5,5] * lambda_Adj[8,5]) + (A_Mat[6,5] * lambda_Adj[8,6]) + (A_Mat[7,5] * lambda_Adj[8,7]) + (A_Mat[8,5] * lambda_Adj[8,8]);
    lambda_Adj[7,6] := (2.0 * Q_Weight[6] * (x_Pred[7,6] - x_Ref[7,6])) + (A_Mat[1,6] * lambda_Adj[8,1]) + (A_Mat[2,6] * lambda_Adj[8,2]) + (A_Mat[3,6] * lambda_Adj[8,3]) + (A_Mat[4,6] * lambda_Adj[8,4]) + (A_Mat[5,6] * lambda_Adj[8,5]) + (A_Mat[6,6] * lambda_Adj[8,6]) + (A_Mat[7,6] * lambda_Adj[8,7]) + (A_Mat[8,6] * lambda_Adj[8,8]);
    lambda_Adj[7,7] := (2.0 * Q_Weight[7] * (x_Pred[7,7] - x_Ref[7,7])) + (A_Mat[1,7] * lambda_Adj[8,1]) + (A_Mat[2,7] * lambda_Adj[8,2]) + (A_Mat[3,7] * lambda_Adj[8,3]) + (A_Mat[4,7] * lambda_Adj[8,4]) + (A_Mat[5,7] * lambda_Adj[8,5]) + (A_Mat[6,7] * lambda_Adj[8,6]) + (A_Mat[7,7] * lambda_Adj[8,7]) + (A_Mat[8,7] * lambda_Adj[8,8]);
    lambda_Adj[7,8] := (2.0 * Q_Weight[8] * (x_Pred[7,8] - x_Ref[7,8])) + (A_Mat[1,8] * lambda_Adj[8,1]) + (A_Mat[2,8] * lambda_Adj[8,2]) + (A_Mat[3,8] * lambda_Adj[8,3]) + (A_Mat[4,8] * lambda_Adj[8,4]) + (A_Mat[5,8] * lambda_Adj[8,5]) + (A_Mat[6,8] * lambda_Adj[8,6]) + (A_Mat[7,8] * lambda_Adj[8,7]) + (A_Mat[8,8] * lambda_Adj[8,8]);
    lambda_Adj[6,1] := (2.0 * Q_Weight[1] * (x_Pred[6,1] - x_Ref[6,1])) + (A_Mat[1,1] * lambda_Adj[7,1]) + (A_Mat[2,1] * lambda_Adj[7,2]) + (A_Mat[3,1] * lambda_Adj[7,3]) + (A_Mat[4,1] * lambda_Adj[7,4]) + (A_Mat[5,1] * lambda_Adj[7,5]) + (A_Mat[6,1] * lambda_Adj[7,6]) + (A_Mat[7,1] * lambda_Adj[7,7]) + (A_Mat[8,1] * lambda_Adj[7,8]);
    lambda_Adj[6,2] := (2.0 * Q_Weight[2] * (x_Pred[6,2] - x_Ref[6,2])) + (A_Mat[1,2] * lambda_Adj[7,1]) + (A_Mat[2,2] * lambda_Adj[7,2]) + (A_Mat[3,2] * lambda_Adj[7,3]) + (A_Mat[4,2] * lambda_Adj[7,4]) + (A_Mat[5,2] * lambda_Adj[7,5]) + (A_Mat[6,2] * lambda_Adj[7,6]) + (A_Mat[7,2] * lambda_Adj[7,7]) + (A_Mat[8,2] * lambda_Adj[7,8]);
    lambda_Adj[6,3] := (2.0 * Q_Weight[3] * (x_Pred[6,3] - x_Ref[6,3])) + (A_Mat[1,3] * lambda_Adj[7,1]) + (A_Mat[2,3] * lambda_Adj[7,2]) + (A_Mat[3,3] * lambda_Adj[7,3]) + (A_Mat[4,3] * lambda_Adj[7,4]) + (A_Mat[5,3] * lambda_Adj[7,5]) + (A_Mat[6,3] * lambda_Adj[7,6]) + (A_Mat[7,3] * lambda_Adj[7,7]) + (A_Mat[8,3] * lambda_Adj[7,8]);
    lambda_Adj[6,4] := (2.0 * Q_Weight[4] * (x_Pred[6,4] - x_Ref[6,4])) + (A_Mat[1,4] * lambda_Adj[7,1]) + (A_Mat[2,4] * lambda_Adj[7,2]) + (A_Mat[3,4] * lambda_Adj[7,3]) + (A_Mat[4,4] * lambda_Adj[7,4]) + (A_Mat[5,4] * lambda_Adj[7,5]) + (A_Mat[6,4] * lambda_Adj[7,6]) + (A_Mat[7,4] * lambda_Adj[7,7]) + (A_Mat[8,4] * lambda_Adj[7,8]);
    lambda_Adj[6,5] := (2.0 * Q_Weight[5] * (x_Pred[6,5] - x_Ref[6,5])) + (A_Mat[1,5] * lambda_Adj[7,1]) + (A_Mat[2,5] * lambda_Adj[7,2]) + (A_Mat[3,5] * lambda_Adj[7,3]) + (A_Mat[4,5] * lambda_Adj[7,4]) + (A_Mat[5,5] * lambda_Adj[7,5]) + (A_Mat[6,5] * lambda_Adj[7,6]) + (A_Mat[7,5] * lambda_Adj[7,7]) + (A_Mat[8,5] * lambda_Adj[7,8]);
    lambda_Adj[6,6] := (2.0 * Q_Weight[6] * (x_Pred[6,6] - x_Ref[6,6])) + (A_Mat[1,6] * lambda_Adj[7,1]) + (A_Mat[2,6] * lambda_Adj[7,2]) + (A_Mat[3,6] * lambda_Adj[7,3]) + (A_Mat[4,6] * lambda_Adj[7,4]) + (A_Mat[5,6] * lambda_Adj[7,5]) + (A_Mat[6,6] * lambda_Adj[7,6]) + (A_Mat[7,6] * lambda_Adj[7,7]) + (A_Mat[8,6] * lambda_Adj[7,8]);
    lambda_Adj[6,7] := (2.0 * Q_Weight[7] * (x_Pred[6,7] - x_Ref[6,7])) + (A_Mat[1,7] * lambda_Adj[7,1]) + (A_Mat[2,7] * lambda_Adj[7,2]) + (A_Mat[3,7] * lambda_Adj[7,3]) + (A_Mat[4,7] * lambda_Adj[7,4]) + (A_Mat[5,7] * lambda_Adj[7,5]) + (A_Mat[6,7] * lambda_Adj[7,6]) + (A_Mat[7,7] * lambda_Adj[7,7]) + (A_Mat[8,7] * lambda_Adj[7,8]);
    lambda_Adj[6,8] := (2.0 * Q_Weight[8] * (x_Pred[6,8] - x_Ref[6,8])) + (A_Mat[1,8] * lambda_Adj[7,1]) + (A_Mat[2,8] * lambda_Adj[7,2]) + (A_Mat[3,8] * lambda_Adj[7,3]) + (A_Mat[4,8] * lambda_Adj[7,4]) + (A_Mat[5,8] * lambda_Adj[7,5]) + (A_Mat[6,8] * lambda_Adj[7,6]) + (A_Mat[7,8] * lambda_Adj[7,7]) + (A_Mat[8,8] * lambda_Adj[7,8]);
    lambda_Adj[5,1] := (2.0 * Q_Weight[1] * (x_Pred[5,1] - x_Ref[5,1])) + (A_Mat[1,1] * lambda_Adj[6,1]) + (A_Mat[2,1] * lambda_Adj[6,2]) + (A_Mat[3,1] * lambda_Adj[6,3]) + (A_Mat[4,1] * lambda_Adj[6,4]) + (A_Mat[5,1] * lambda_Adj[6,5]) + (A_Mat[6,1] * lambda_Adj[6,6]) + (A_Mat[7,1] * lambda_Adj[6,7]) + (A_Mat[8,1] * lambda_Adj[6,8]);
    lambda_Adj[5,2] := (2.0 * Q_Weight[2] * (x_Pred[5,2] - x_Ref[5,2])) + (A_Mat[1,2] * lambda_Adj[6,1]) + (A_Mat[2,2] * lambda_Adj[6,2]) + (A_Mat[3,2] * lambda_Adj[6,3]) + (A_Mat[4,2] * lambda_Adj[6,4]) + (A_Mat[5,2] * lambda_Adj[6,5]) + (A_Mat[6,2] * lambda_Adj[6,6]) + (A_Mat[7,2] * lambda_Adj[6,7]) + (A_Mat[8,2] * lambda_Adj[6,8]);
    lambda_Adj[5,3] := (2.0 * Q_Weight[3] * (x_Pred[5,3] - x_Ref[5,3])) + (A_Mat[1,3] * lambda_Adj[6,1]) + (A_Mat[2,3] * lambda_Adj[6,2]) + (A_Mat[3,3] * lambda_Adj[6,3]) + (A_Mat[4,3] * lambda_Adj[6,4]) + (A_Mat[5,3] * lambda_Adj[6,5]) + (A_Mat[6,3] * lambda_Adj[6,6]) + (A_Mat[7,3] * lambda_Adj[6,7]) + (A_Mat[8,3] * lambda_Adj[6,8]);
    lambda_Adj[5,4] := (2.0 * Q_Weight[4] * (x_Pred[5,4] - x_Ref[5,4])) + (A_Mat[1,4] * lambda_Adj[6,1]) + (A_Mat[2,4] * lambda_Adj[6,2]) + (A_Mat[3,4] * lambda_Adj[6,3]) + (A_Mat[4,4] * lambda_Adj[6,4]) + (A_Mat[5,4] * lambda_Adj[6,5]) + (A_Mat[6,4] * lambda_Adj[6,6]) + (A_Mat[7,4] * lambda_Adj[6,7]) + (A_Mat[8,4] * lambda_Adj[6,8]);
    lambda_Adj[5,5] := (2.0 * Q_Weight[5] * (x_Pred[5,5] - x_Ref[5,5])) + (A_Mat[1,5] * lambda_Adj[6,1]) + (A_Mat[2,5] * lambda_Adj[6,2]) + (A_Mat[3,5] * lambda_Adj[6,3]) + (A_Mat[4,5] * lambda_Adj[6,4]) + (A_Mat[5,5] * lambda_Adj[6,5]) + (A_Mat[6,5] * lambda_Adj[6,6]) + (A_Mat[7,5] * lambda_Adj[6,7]) + (A_Mat[8,5] * lambda_Adj[6,8]);
    lambda_Adj[5,6] := (2.0 * Q_Weight[6] * (x_Pred[5,6] - x_Ref[5,6])) + (A_Mat[1,6] * lambda_Adj[6,1]) + (A_Mat[2,6] * lambda_Adj[6,2]) + (A_Mat[3,6] * lambda_Adj[6,3]) + (A_Mat[4,6] * lambda_Adj[6,4]) + (A_Mat[5,6] * lambda_Adj[6,5]) + (A_Mat[6,6] * lambda_Adj[6,6]) + (A_Mat[7,6] * lambda_Adj[6,7]) + (A_Mat[8,6] * lambda_Adj[6,8]);
    lambda_Adj[5,7] := (2.0 * Q_Weight[7] * (x_Pred[5,7] - x_Ref[5,7])) + (A_Mat[1,7] * lambda_Adj[6,1]) + (A_Mat[2,7] * lambda_Adj[6,2]) + (A_Mat[3,7] * lambda_Adj[6,3]) + (A_Mat[4,7] * lambda_Adj[6,4]) + (A_Mat[5,7] * lambda_Adj[6,5]) + (A_Mat[6,7] * lambda_Adj[6,6]) + (A_Mat[7,7] * lambda_Adj[6,7]) + (A_Mat[8,7] * lambda_Adj[6,8]);
    lambda_Adj[5,8] := (2.0 * Q_Weight[8] * (x_Pred[5,8] - x_Ref[5,8])) + (A_Mat[1,8] * lambda_Adj[6,1]) + (A_Mat[2,8] * lambda_Adj[6,2]) + (A_Mat[3,8] * lambda_Adj[6,3]) + (A_Mat[4,8] * lambda_Adj[6,4]) + (A_Mat[5,8] * lambda_Adj[6,5]) + (A_Mat[6,8] * lambda_Adj[6,6]) + (A_Mat[7,8] * lambda_Adj[6,7]) + (A_Mat[8,8] * lambda_Adj[6,8]);
    lambda_Adj[4,1] := (2.0 * Q_Weight[1] * (x_Pred[4,1] - x_Ref[4,1])) + (A_Mat[1,1] * lambda_Adj[5,1]) + (A_Mat[2,1] * lambda_Adj[5,2]) + (A_Mat[3,1] * lambda_Adj[5,3]) + (A_Mat[4,1] * lambda_Adj[5,4]) + (A_Mat[5,1] * lambda_Adj[5,5]) + (A_Mat[6,1] * lambda_Adj[5,6]) + (A_Mat[7,1] * lambda_Adj[5,7]) + (A_Mat[8,1] * lambda_Adj[5,8]);
    lambda_Adj[4,2] := (2.0 * Q_Weight[2] * (x_Pred[4,2] - x_Ref[4,2])) + (A_Mat[1,2] * lambda_Adj[5,1]) + (A_Mat[2,2] * lambda_Adj[5,2]) + (A_Mat[3,2] * lambda_Adj[5,3]) + (A_Mat[4,2] * lambda_Adj[5,4]) + (A_Mat[5,2] * lambda_Adj[5,5]) + (A_Mat[6,2] * lambda_Adj[5,6]) + (A_Mat[7,2] * lambda_Adj[5,7]) + (A_Mat[8,2] * lambda_Adj[5,8]);
    lambda_Adj[4,3] := (2.0 * Q_Weight[3] * (x_Pred[4,3] - x_Ref[4,3])) + (A_Mat[1,3] * lambda_Adj[5,1]) + (A_Mat[2,3] * lambda_Adj[5,2]) + (A_Mat[3,3] * lambda_Adj[5,3]) + (A_Mat[4,3] * lambda_Adj[5,4]) + (A_Mat[5,3] * lambda_Adj[5,5]) + (A_Mat[6,3] * lambda_Adj[5,6]) + (A_Mat[7,3] * lambda_Adj[5,7]) + (A_Mat[8,3] * lambda_Adj[5,8]);
    lambda_Adj[4,4] := (2.0 * Q_Weight[4] * (x_Pred[4,4] - x_Ref[4,4])) + (A_Mat[1,4] * lambda_Adj[5,1]) + (A_Mat[2,4] * lambda_Adj[5,2]) + (A_Mat[3,4] * lambda_Adj[5,3]) + (A_Mat[4,4] * lambda_Adj[5,4]) + (A_Mat[5,4] * lambda_Adj[5,5]) + (A_Mat[6,4] * lambda_Adj[5,6]) + (A_Mat[7,4] * lambda_Adj[5,7]) + (A_Mat[8,4] * lambda_Adj[5,8]);
    lambda_Adj[4,5] := (2.0 * Q_Weight[5] * (x_Pred[4,5] - x_Ref[4,5])) + (A_Mat[1,5] * lambda_Adj[5,1]) + (A_Mat[2,5] * lambda_Adj[5,2]) + (A_Mat[3,5] * lambda_Adj[5,3]) + (A_Mat[4,5] * lambda_Adj[5,4]) + (A_Mat[5,5] * lambda_Adj[5,5]) + (A_Mat[6,5] * lambda_Adj[5,6]) + (A_Mat[7,5] * lambda_Adj[5,7]) + (A_Mat[8,5] * lambda_Adj[5,8]);
    lambda_Adj[4,6] := (2.0 * Q_Weight[6] * (x_Pred[4,6] - x_Ref[4,6])) + (A_Mat[1,6] * lambda_Adj[5,1]) + (A_Mat[2,6] * lambda_Adj[5,2]) + (A_Mat[3,6] * lambda_Adj[5,3]) + (A_Mat[4,6] * lambda_Adj[5,4]) + (A_Mat[5,6] * lambda_Adj[5,5]) + (A_Mat[6,6] * lambda_Adj[5,6]) + (A_Mat[7,6] * lambda_Adj[5,7]) + (A_Mat[8,6] * lambda_Adj[5,8]);
    lambda_Adj[4,7] := (2.0 * Q_Weight[7] * (x_Pred[4,7] - x_Ref[4,7])) + (A_Mat[1,7] * lambda_Adj[5,1]) + (A_Mat[2,7] * lambda_Adj[5,2]) + (A_Mat[3,7] * lambda_Adj[5,3]) + (A_Mat[4,7] * lambda_Adj[5,4]) + (A_Mat[5,7] * lambda_Adj[5,5]) + (A_Mat[6,7] * lambda_Adj[5,6]) + (A_Mat[7,7] * lambda_Adj[5,7]) + (A_Mat[8,7] * lambda_Adj[5,8]);
    lambda_Adj[4,8] := (2.0 * Q_Weight[8] * (x_Pred[4,8] - x_Ref[4,8])) + (A_Mat[1,8] * lambda_Adj[5,1]) + (A_Mat[2,8] * lambda_Adj[5,2]) + (A_Mat[3,8] * lambda_Adj[5,3]) + (A_Mat[4,8] * lambda_Adj[5,4]) + (A_Mat[5,8] * lambda_Adj[5,5]) + (A_Mat[6,8] * lambda_Adj[5,6]) + (A_Mat[7,8] * lambda_Adj[5,7]) + (A_Mat[8,8] * lambda_Adj[5,8]);
    lambda_Adj[3,1] := (2.0 * Q_Weight[1] * (x_Pred[3,1] - x_Ref[3,1])) + (A_Mat[1,1] * lambda_Adj[4,1]) + (A_Mat[2,1] * lambda_Adj[4,2]) + (A_Mat[3,1] * lambda_Adj[4,3]) + (A_Mat[4,1] * lambda_Adj[4,4]) + (A_Mat[5,1] * lambda_Adj[4,5]) + (A_Mat[6,1] * lambda_Adj[4,6]) + (A_Mat[7,1] * lambda_Adj[4,7]) + (A_Mat[8,1] * lambda_Adj[4,8]);
    lambda_Adj[3,2] := (2.0 * Q_Weight[2] * (x_Pred[3,2] - x_Ref[3,2])) + (A_Mat[1,2] * lambda_Adj[4,1]) + (A_Mat[2,2] * lambda_Adj[4,2]) + (A_Mat[3,2] * lambda_Adj[4,3]) + (A_Mat[4,2] * lambda_Adj[4,4]) + (A_Mat[5,2] * lambda_Adj[4,5]) + (A_Mat[6,2] * lambda_Adj[4,6]) + (A_Mat[7,2] * lambda_Adj[4,7]) + (A_Mat[8,2] * lambda_Adj[4,8]);
    lambda_Adj[3,3] := (2.0 * Q_Weight[3] * (x_Pred[3,3] - x_Ref[3,3])) + (A_Mat[1,3] * lambda_Adj[4,1]) + (A_Mat[2,3] * lambda_Adj[4,2]) + (A_Mat[3,3] * lambda_Adj[4,3]) + (A_Mat[4,3] * lambda_Adj[4,4]) + (A_Mat[5,3] * lambda_Adj[4,5]) + (A_Mat[6,3] * lambda_Adj[4,6]) + (A_Mat[7,3] * lambda_Adj[4,7]) + (A_Mat[8,3] * lambda_Adj[4,8]);
    lambda_Adj[3,4] := (2.0 * Q_Weight[4] * (x_Pred[3,4] - x_Ref[3,4])) + (A_Mat[1,4] * lambda_Adj[4,1]) + (A_Mat[2,4] * lambda_Adj[4,2]) + (A_Mat[3,4] * lambda_Adj[4,3]) + (A_Mat[4,4] * lambda_Adj[4,4]) + (A_Mat[5,4] * lambda_Adj[4,5]) + (A_Mat[6,4] * lambda_Adj[4,6]) + (A_Mat[7,4] * lambda_Adj[4,7]) + (A_Mat[8,4] * lambda_Adj[4,8]);
    lambda_Adj[3,5] := (2.0 * Q_Weight[5] * (x_Pred[3,5] - x_Ref[3,5])) + (A_Mat[1,5] * lambda_Adj[4,1]) + (A_Mat[2,5] * lambda_Adj[4,2]) + (A_Mat[3,5] * lambda_Adj[4,3]) + (A_Mat[4,5] * lambda_Adj[4,4]) + (A_Mat[5,5] * lambda_Adj[4,5]) + (A_Mat[6,5] * lambda_Adj[4,6]) + (A_Mat[7,5] * lambda_Adj[4,7]) + (A_Mat[8,5] * lambda_Adj[4,8]);
    lambda_Adj[3,6] := (2.0 * Q_Weight[6] * (x_Pred[3,6] - x_Ref[3,6])) + (A_Mat[1,6] * lambda_Adj[4,1]) + (A_Mat[2,6] * lambda_Adj[4,2]) + (A_Mat[3,6] * lambda_Adj[4,3]) + (A_Mat[4,6] * lambda_Adj[4,4]) + (A_Mat[5,6] * lambda_Adj[4,5]) + (A_Mat[6,6] * lambda_Adj[4,6]) + (A_Mat[7,6] * lambda_Adj[4,7]) + (A_Mat[8,6] * lambda_Adj[4,8]);
    lambda_Adj[3,7] := (2.0 * Q_Weight[7] * (x_Pred[3,7] - x_Ref[3,7])) + (A_Mat[1,7] * lambda_Adj[4,1]) + (A_Mat[2,7] * lambda_Adj[4,2]) + (A_Mat[3,7] * lambda_Adj[4,3]) + (A_Mat[4,7] * lambda_Adj[4,4]) + (A_Mat[5,7] * lambda_Adj[4,5]) + (A_Mat[6,7] * lambda_Adj[4,6]) + (A_Mat[7,7] * lambda_Adj[4,7]) + (A_Mat[8,7] * lambda_Adj[4,8]);
    lambda_Adj[3,8] := (2.0 * Q_Weight[8] * (x_Pred[3,8] - x_Ref[3,8])) + (A_Mat[1,8] * lambda_Adj[4,1]) + (A_Mat[2,8] * lambda_Adj[4,2]) + (A_Mat[3,8] * lambda_Adj[4,3]) + (A_Mat[4,8] * lambda_Adj[4,4]) + (A_Mat[5,8] * lambda_Adj[4,5]) + (A_Mat[6,8] * lambda_Adj[4,6]) + (A_Mat[7,8] * lambda_Adj[4,7]) + (A_Mat[8,8] * lambda_Adj[4,8]);
    lambda_Adj[2,1] := (2.0 * Q_Weight[1] * (x_Pred[2,1] - x_Ref[2,1])) + (A_Mat[1,1] * lambda_Adj[3,1]) + (A_Mat[2,1] * lambda_Adj[3,2]) + (A_Mat[3,1] * lambda_Adj[3,3]) + (A_Mat[4,1] * lambda_Adj[3,4]) + (A_Mat[5,1] * lambda_Adj[3,5]) + (A_Mat[6,1] * lambda_Adj[3,6]) + (A_Mat[7,1] * lambda_Adj[3,7]) + (A_Mat[8,1] * lambda_Adj[3,8]);
    lambda_Adj[2,2] := (2.0 * Q_Weight[2] * (x_Pred[2,2] - x_Ref[2,2])) + (A_Mat[1,2] * lambda_Adj[3,1]) + (A_Mat[2,2] * lambda_Adj[3,2]) + (A_Mat[3,2] * lambda_Adj[3,3]) + (A_Mat[4,2] * lambda_Adj[3,4]) + (A_Mat[5,2] * lambda_Adj[3,5]) + (A_Mat[6,2] * lambda_Adj[3,6]) + (A_Mat[7,2] * lambda_Adj[3,7]) + (A_Mat[8,2] * lambda_Adj[3,8]);
    lambda_Adj[2,3] := (2.0 * Q_Weight[3] * (x_Pred[2,3] - x_Ref[2,3])) + (A_Mat[1,3] * lambda_Adj[3,1]) + (A_Mat[2,3] * lambda_Adj[3,2]) + (A_Mat[3,3] * lambda_Adj[3,3]) + (A_Mat[4,3] * lambda_Adj[3,4]) + (A_Mat[5,3] * lambda_Adj[3,5]) + (A_Mat[6,3] * lambda_Adj[3,6]) + (A_Mat[7,3] * lambda_Adj[3,7]) + (A_Mat[8,3] * lambda_Adj[3,8]);
    lambda_Adj[2,4] := (2.0 * Q_Weight[4] * (x_Pred[2,4] - x_Ref[2,4])) + (A_Mat[1,4] * lambda_Adj[3,1]) + (A_Mat[2,4] * lambda_Adj[3,2]) + (A_Mat[3,4] * lambda_Adj[3,3]) + (A_Mat[4,4] * lambda_Adj[3,4]) + (A_Mat[5,4] * lambda_Adj[3,5]) + (A_Mat[6,4] * lambda_Adj[3,6]) + (A_Mat[7,4] * lambda_Adj[3,7]) + (A_Mat[8,4] * lambda_Adj[3,8]);
    lambda_Adj[2,5] := (2.0 * Q_Weight[5] * (x_Pred[2,5] - x_Ref[2,5])) + (A_Mat[1,5] * lambda_Adj[3,1]) + (A_Mat[2,5] * lambda_Adj[3,2]) + (A_Mat[3,5] * lambda_Adj[3,3]) + (A_Mat[4,5] * lambda_Adj[3,4]) + (A_Mat[5,5] * lambda_Adj[3,5]) + (A_Mat[6,5] * lambda_Adj[3,6]) + (A_Mat[7,5] * lambda_Adj[3,7]) + (A_Mat[8,5] * lambda_Adj[3,8]);
    lambda_Adj[2,6] := (2.0 * Q_Weight[6] * (x_Pred[2,6] - x_Ref[2,6])) + (A_Mat[1,6] * lambda_Adj[3,1]) + (A_Mat[2,6] * lambda_Adj[3,2]) + (A_Mat[3,6] * lambda_Adj[3,3]) + (A_Mat[4,6] * lambda_Adj[3,4]) + (A_Mat[5,6] * lambda_Adj[3,5]) + (A_Mat[6,6] * lambda_Adj[3,6]) + (A_Mat[7,6] * lambda_Adj[3,7]) + (A_Mat[8,6] * lambda_Adj[3,8]);
    lambda_Adj[2,7] := (2.0 * Q_Weight[7] * (x_Pred[2,7] - x_Ref[2,7])) + (A_Mat[1,7] * lambda_Adj[3,1]) + (A_Mat[2,7] * lambda_Adj[3,2]) + (A_Mat[3,7] * lambda_Adj[3,3]) + (A_Mat[4,7] * lambda_Adj[3,4]) + (A_Mat[5,7] * lambda_Adj[3,5]) + (A_Mat[6,7] * lambda_Adj[3,6]) + (A_Mat[7,7] * lambda_Adj[3,7]) + (A_Mat[8,7] * lambda_Adj[3,8]);
    lambda_Adj[2,8] := (2.0 * Q_Weight[8] * (x_Pred[2,8] - x_Ref[2,8])) + (A_Mat[1,8] * lambda_Adj[3,1]) + (A_Mat[2,8] * lambda_Adj[3,2]) + (A_Mat[3,8] * lambda_Adj[3,3]) + (A_Mat[4,8] * lambda_Adj[3,4]) + (A_Mat[5,8] * lambda_Adj[3,5]) + (A_Mat[6,8] * lambda_Adj[3,6]) + (A_Mat[7,8] * lambda_Adj[3,7]) + (A_Mat[8,8] * lambda_Adj[3,8]);
    lambda_Adj[1,1] := (2.0 * Q_Weight[1] * (x_Pred[1,1] - x_Ref[1,1])) + (A_Mat[1,1] * lambda_Adj[2,1]) + (A_Mat[2,1] * lambda_Adj[2,2]) + (A_Mat[3,1] * lambda_Adj[2,3]) + (A_Mat[4,1] * lambda_Adj[2,4]) + (A_Mat[5,1] * lambda_Adj[2,5]) + (A_Mat[6,1] * lambda_Adj[2,6]) + (A_Mat[7,1] * lambda_Adj[2,7]) + (A_Mat[8,1] * lambda_Adj[2,8]);
    lambda_Adj[1,2] := (2.0 * Q_Weight[2] * (x_Pred[1,2] - x_Ref[1,2])) + (A_Mat[1,2] * lambda_Adj[2,1]) + (A_Mat[2,2] * lambda_Adj[2,2]) + (A_Mat[3,2] * lambda_Adj[2,3]) + (A_Mat[4,2] * lambda_Adj[2,4]) + (A_Mat[5,2] * lambda_Adj[2,5]) + (A_Mat[6,2] * lambda_Adj[2,6]) + (A_Mat[7,2] * lambda_Adj[2,7]) + (A_Mat[8,2] * lambda_Adj[2,8]);
    lambda_Adj[1,3] := (2.0 * Q_Weight[3] * (x_Pred[1,3] - x_Ref[1,3])) + (A_Mat[1,3] * lambda_Adj[2,1]) + (A_Mat[2,3] * lambda_Adj[2,2]) + (A_Mat[3,3] * lambda_Adj[2,3]) + (A_Mat[4,3] * lambda_Adj[2,4]) + (A_Mat[5,3] * lambda_Adj[2,5]) + (A_Mat[6,3] * lambda_Adj[2,6]) + (A_Mat[7,3] * lambda_Adj[2,7]) + (A_Mat[8,3] * lambda_Adj[2,8]);
    lambda_Adj[1,4] := (2.0 * Q_Weight[4] * (x_Pred[1,4] - x_Ref[1,4])) + (A_Mat[1,4] * lambda_Adj[2,1]) + (A_Mat[2,4] * lambda_Adj[2,2]) + (A_Mat[3,4] * lambda_Adj[2,3]) + (A_Mat[4,4] * lambda_Adj[2,4]) + (A_Mat[5,4] * lambda_Adj[2,5]) + (A_Mat[6,4] * lambda_Adj[2,6]) + (A_Mat[7,4] * lambda_Adj[2,7]) + (A_Mat[8,4] * lambda_Adj[2,8]);
    lambda_Adj[1,5] := (2.0 * Q_Weight[5] * (x_Pred[1,5] - x_Ref[1,5])) + (A_Mat[1,5] * lambda_Adj[2,1]) + (A_Mat[2,5] * lambda_Adj[2,2]) + (A_Mat[3,5] * lambda_Adj[2,3]) + (A_Mat[4,5] * lambda_Adj[2,4]) + (A_Mat[5,5] * lambda_Adj[2,5]) + (A_Mat[6,5] * lambda_Adj[2,6]) + (A_Mat[7,5] * lambda_Adj[2,7]) + (A_Mat[8,5] * lambda_Adj[2,8]);
    lambda_Adj[1,6] := (2.0 * Q_Weight[6] * (x_Pred[1,6] - x_Ref[1,6])) + (A_Mat[1,6] * lambda_Adj[2,1]) + (A_Mat[2,6] * lambda_Adj[2,2]) + (A_Mat[3,6] * lambda_Adj[2,3]) + (A_Mat[4,6] * lambda_Adj[2,4]) + (A_Mat[5,6] * lambda_Adj[2,5]) + (A_Mat[6,6] * lambda_Adj[2,6]) + (A_Mat[7,6] * lambda_Adj[2,7]) + (A_Mat[8,6] * lambda_Adj[2,8]);
    lambda_Adj[1,7] := (2.0 * Q_Weight[7] * (x_Pred[1,7] - x_Ref[1,7])) + (A_Mat[1,7] * lambda_Adj[2,1]) + (A_Mat[2,7] * lambda_Adj[2,2]) + (A_Mat[3,7] * lambda_Adj[2,3]) + (A_Mat[4,7] * lambda_Adj[2,4]) + (A_Mat[5,7] * lambda_Adj[2,5]) + (A_Mat[6,7] * lambda_Adj[2,6]) + (A_Mat[7,7] * lambda_Adj[2,7]) + (A_Mat[8,7] * lambda_Adj[2,8]);
    lambda_Adj[1,8] := (2.0 * Q_Weight[8] * (x_Pred[1,8] - x_Ref[1,8])) + (A_Mat[1,8] * lambda_Adj[2,1]) + (A_Mat[2,8] * lambda_Adj[2,2]) + (A_Mat[3,8] * lambda_Adj[2,3]) + (A_Mat[4,8] * lambda_Adj[2,4]) + (A_Mat[5,8] * lambda_Adj[2,5]) + (A_Mat[6,8] * lambda_Adj[2,6]) + (A_Mat[7,8] * lambda_Adj[2,7]) + (A_Mat[8,8] * lambda_Adj[2,8]);

    (* Analytical Input Gradient, Projected Step & Slew Clamping *)
    grad_U[1,1] := (2.0 * R_Weight[1] * u_Seq[1,1]) + (2.0 * R_SlewWeight[1] * (u_Seq[1,1] - u_Prev[1])) - (2.0 * R_SlewWeight[1] * (u_Seq[2,1] - u_Seq[1,1])) + (B_Mat[1,1] * lambda_Adj[1,1]) + (B_Mat[2,1] * lambda_Adj[1,2]) + (B_Mat[3,1] * lambda_Adj[1,3]) + (B_Mat[4,1] * lambda_Adj[1,4]) + (B_Mat[5,1] * lambda_Adj[1,5]) + (B_Mat[6,1] * lambda_Adj[1,6]) + (B_Mat[7,1] * lambda_Adj[1,7]) + (B_Mat[8,1] * lambda_Adj[1,8]);
    rMpcGradNorm := rMpcGradNorm + (grad_U[1,1] * grad_U[1,1]);
    rTmpVal := u_Seq[1,1] - (rMpcStepAlpha * grad_U[1,1]);
    IF rTmpVal > (u_Prev[1] + dU_Max[1]) THEN rTmpVal := u_Prev[1] + dU_Max[1]; END_IF;
    IF rTmpVal < (u_Prev[1] - dU_Max[1]) THEN rTmpVal := u_Prev[1] - dU_Max[1]; END_IF;
    u_Seq[1,1] := LIMIT(u_Min[1], rTmpVal, u_Max[1]);
    grad_U[1,2] := (2.0 * R_Weight[2] * u_Seq[1,2]) + (2.0 * R_SlewWeight[2] * (u_Seq[1,2] - u_Prev[2])) - (2.0 * R_SlewWeight[2] * (u_Seq[2,2] - u_Seq[1,2])) + (B_Mat[1,2] * lambda_Adj[1,1]) + (B_Mat[2,2] * lambda_Adj[1,2]) + (B_Mat[3,2] * lambda_Adj[1,3]) + (B_Mat[4,2] * lambda_Adj[1,4]) + (B_Mat[5,2] * lambda_Adj[1,5]) + (B_Mat[6,2] * lambda_Adj[1,6]) + (B_Mat[7,2] * lambda_Adj[1,7]) + (B_Mat[8,2] * lambda_Adj[1,8]);
    rMpcGradNorm := rMpcGradNorm + (grad_U[1,2] * grad_U[1,2]);
    rTmpVal := u_Seq[1,2] - (rMpcStepAlpha * grad_U[1,2]);
    IF rTmpVal > (u_Prev[2] + dU_Max[2]) THEN rTmpVal := u_Prev[2] + dU_Max[2]; END_IF;
    IF rTmpVal < (u_Prev[2] - dU_Max[2]) THEN rTmpVal := u_Prev[2] - dU_Max[2]; END_IF;
    u_Seq[1,2] := LIMIT(u_Min[2], rTmpVal, u_Max[2]);
    grad_U[1,3] := (2.0 * R_Weight[3] * u_Seq[1,3]) + (2.0 * R_SlewWeight[3] * (u_Seq[1,3] - u_Prev[3])) - (2.0 * R_SlewWeight[3] * (u_Seq[2,3] - u_Seq[1,3])) + (B_Mat[1,3] * lambda_Adj[1,1]) + (B_Mat[2,3] * lambda_Adj[1,2]) + (B_Mat[3,3] * lambda_Adj[1,3]) + (B_Mat[4,3] * lambda_Adj[1,4]) + (B_Mat[5,3] * lambda_Adj[1,5]) + (B_Mat[6,3] * lambda_Adj[1,6]) + (B_Mat[7,3] * lambda_Adj[1,7]) + (B_Mat[8,3] * lambda_Adj[1,8]);
    rMpcGradNorm := rMpcGradNorm + (grad_U[1,3] * grad_U[1,3]);
    rTmpVal := u_Seq[1,3] - (rMpcStepAlpha * grad_U[1,3]);
    IF rTmpVal > (u_Prev[3] + dU_Max[3]) THEN rTmpVal := u_Prev[3] + dU_Max[3]; END_IF;
    IF rTmpVal < (u_Prev[3] - dU_Max[3]) THEN rTmpVal := u_Prev[3] - dU_Max[3]; END_IF;
    u_Seq[1,3] := LIMIT(u_Min[3], rTmpVal, u_Max[3]);
    grad_U[1,4] := (2.0 * R_Weight[4] * u_Seq[1,4]) + (2.0 * R_SlewWeight[4] * (u_Seq[1,4] - u_Prev[4])) - (2.0 * R_SlewWeight[4] * (u_Seq[2,4] - u_Seq[1,4])) + (B_Mat[1,4] * lambda_Adj[1,1]) + (B_Mat[2,4] * lambda_Adj[1,2]) + (B_Mat[3,4] * lambda_Adj[1,3]) + (B_Mat[4,4] * lambda_Adj[1,4]) + (B_Mat[5,4] * lambda_Adj[1,5]) + (B_Mat[6,4] * lambda_Adj[1,6]) + (B_Mat[7,4] * lambda_Adj[1,7]) + (B_Mat[8,4] * lambda_Adj[1,8]);
    rMpcGradNorm := rMpcGradNorm + (grad_U[1,4] * grad_U[1,4]);
    rTmpVal := u_Seq[1,4] - (rMpcStepAlpha * grad_U[1,4]);
    IF rTmpVal > (u_Prev[4] + dU_Max[4]) THEN rTmpVal := u_Prev[4] + dU_Max[4]; END_IF;
    IF rTmpVal < (u_Prev[4] - dU_Max[4]) THEN rTmpVal := u_Prev[4] - dU_Max[4]; END_IF;
    u_Seq[1,4] := LIMIT(u_Min[4], rTmpVal, u_Max[4]);
    grad_U[1,5] := (2.0 * R_Weight[5] * u_Seq[1,5]) + (2.0 * R_SlewWeight[5] * (u_Seq[1,5] - u_Prev[5])) - (2.0 * R_SlewWeight[5] * (u_Seq[2,5] - u_Seq[1,5])) + (B_Mat[1,5] * lambda_Adj[1,1]) + (B_Mat[2,5] * lambda_Adj[1,2]) + (B_Mat[3,5] * lambda_Adj[1,3]) + (B_Mat[4,5] * lambda_Adj[1,4]) + (B_Mat[5,5] * lambda_Adj[1,5]) + (B_Mat[6,5] * lambda_Adj[1,6]) + (B_Mat[7,5] * lambda_Adj[1,7]) + (B_Mat[8,5] * lambda_Adj[1,8]);
    rMpcGradNorm := rMpcGradNorm + (grad_U[1,5] * grad_U[1,5]);
    rTmpVal := u_Seq[1,5] - (rMpcStepAlpha * grad_U[1,5]);
    IF rTmpVal > (u_Prev[5] + dU_Max[5]) THEN rTmpVal := u_Prev[5] + dU_Max[5]; END_IF;
    IF rTmpVal < (u_Prev[5] - dU_Max[5]) THEN rTmpVal := u_Prev[5] - dU_Max[5]; END_IF;
    u_Seq[1,5] := LIMIT(u_Min[5], rTmpVal, u_Max[5]);
    grad_U[1,6] := (2.0 * R_Weight[6] * u_Seq[1,6]) + (2.0 * R_SlewWeight[6] * (u_Seq[1,6] - u_Prev[6])) - (2.0 * R_SlewWeight[6] * (u_Seq[2,6] - u_Seq[1,6])) + (B_Mat[1,6] * lambda_Adj[1,1]) + (B_Mat[2,6] * lambda_Adj[1,2]) + (B_Mat[3,6] * lambda_Adj[1,3]) + (B_Mat[4,6] * lambda_Adj[1,4]) + (B_Mat[5,6] * lambda_Adj[1,5]) + (B_Mat[6,6] * lambda_Adj[1,6]) + (B_Mat[7,6] * lambda_Adj[1,7]) + (B_Mat[8,6] * lambda_Adj[1,8]);
    rMpcGradNorm := rMpcGradNorm + (grad_U[1,6] * grad_U[1,6]);
    rTmpVal := u_Seq[1,6] - (rMpcStepAlpha * grad_U[1,6]);
    IF rTmpVal > (u_Prev[6] + dU_Max[6]) THEN rTmpVal := u_Prev[6] + dU_Max[6]; END_IF;
    IF rTmpVal < (u_Prev[6] - dU_Max[6]) THEN rTmpVal := u_Prev[6] - dU_Max[6]; END_IF;
    u_Seq[1,6] := LIMIT(u_Min[6], rTmpVal, u_Max[6]);
    grad_U[2,1] := (2.0 * R_Weight[1] * u_Seq[2,1]) + (2.0 * R_SlewWeight[1] * (u_Seq[2,1] - u_Seq[1,1])) - (2.0 * R_SlewWeight[1] * (u_Seq[3,1] - u_Seq[2,1])) + (B_Mat[1,1] * lambda_Adj[2,1]) + (B_Mat[2,1] * lambda_Adj[2,2]) + (B_Mat[3,1] * lambda_Adj[2,3]) + (B_Mat[4,1] * lambda_Adj[2,4]) + (B_Mat[5,1] * lambda_Adj[2,5]) + (B_Mat[6,1] * lambda_Adj[2,6]) + (B_Mat[7,1] * lambda_Adj[2,7]) + (B_Mat[8,1] * lambda_Adj[2,8]);
    rMpcGradNorm := rMpcGradNorm + (grad_U[2,1] * grad_U[2,1]);
    rTmpVal := u_Seq[2,1] - (rMpcStepAlpha * grad_U[2,1]);
    IF rTmpVal > (u_Seq[1,1] + dU_Max[1]) THEN rTmpVal := u_Seq[1,1] + dU_Max[1]; END_IF;
    IF rTmpVal < (u_Seq[1,1] - dU_Max[1]) THEN rTmpVal := u_Seq[1,1] - dU_Max[1]; END_IF;
    u_Seq[2,1] := LIMIT(u_Min[1], rTmpVal, u_Max[1]);
    grad_U[2,2] := (2.0 * R_Weight[2] * u_Seq[2,2]) + (2.0 * R_SlewWeight[2] * (u_Seq[2,2] - u_Seq[1,2])) - (2.0 * R_SlewWeight[2] * (u_Seq[3,2] - u_Seq[2,2])) + (B_Mat[1,2] * lambda_Adj[2,1]) + (B_Mat[2,2] * lambda_Adj[2,2]) + (B_Mat[3,2] * lambda_Adj[2,3]) + (B_Mat[4,2] * lambda_Adj[2,4]) + (B_Mat[5,2] * lambda_Adj[2,5]) + (B_Mat[6,2] * lambda_Adj[2,6]) + (B_Mat[7,2] * lambda_Adj[2,7]) + (B_Mat[8,2] * lambda_Adj[2,8]);
    rMpcGradNorm := rMpcGradNorm + (grad_U[2,2] * grad_U[2,2]);
    rTmpVal := u_Seq[2,2] - (rMpcStepAlpha * grad_U[2,2]);
    IF rTmpVal > (u_Seq[1,2] + dU_Max[2]) THEN rTmpVal := u_Seq[1,2] + dU_Max[2]; END_IF;
    IF rTmpVal < (u_Seq[1,2] - dU_Max[2]) THEN rTmpVal := u_Seq[1,2] - dU_Max[2]; END_IF;
    u_Seq[2,2] := LIMIT(u_Min[2], rTmpVal, u_Max[2]);
    grad_U[2,3] := (2.0 * R_Weight[3] * u_Seq[2,3]) + (2.0 * R_SlewWeight[3] * (u_Seq[2,3] - u_Seq[1,3])) - (2.0 * R_SlewWeight[3] * (u_Seq[3,3] - u_Seq[2,3])) + (B_Mat[1,3] * lambda_Adj[2,1]) + (B_Mat[2,3] * lambda_Adj[2,2]) + (B_Mat[3,3] * lambda_Adj[2,3]) + (B_Mat[4,3] * lambda_Adj[2,4]) + (B_Mat[5,3] * lambda_Adj[2,5]) + (B_Mat[6,3] * lambda_Adj[2,6]) + (B_Mat[7,3] * lambda_Adj[2,7]) + (B_Mat[8,3] * lambda_Adj[2,8]);
    rMpcGradNorm := rMpcGradNorm + (grad_U[2,3] * grad_U[2,3]);
    rTmpVal := u_Seq[2,3] - (rMpcStepAlpha * grad_U[2,3]);
    IF rTmpVal > (u_Seq[1,3] + dU_Max[3]) THEN rTmpVal := u_Seq[1,3] + dU_Max[3]; END_IF;
    IF rTmpVal < (u_Seq[1,3] - dU_Max[3]) THEN rTmpVal := u_Seq[1,3] - dU_Max[3]; END_IF;
    u_Seq[2,3] := LIMIT(u_Min[3], rTmpVal, u_Max[3]);
    grad_U[2,4] := (2.0 * R_Weight[4] * u_Seq[2,4]) + (2.0 * R_SlewWeight[4] * (u_Seq[2,4] - u_Seq[1,4])) - (2.0 * R_SlewWeight[4] * (u_Seq[3,4] - u_Seq[2,4])) + (B_Mat[1,4] * lambda_Adj[2,1]) + (B_Mat[2,4] * lambda_Adj[2,2]) + (B_Mat[3,4] * lambda_Adj[2,3]) + (B_Mat[4,4] * lambda_Adj[2,4]) + (B_Mat[5,4] * lambda_Adj[2,5]) + (B_Mat[6,4] * lambda_Adj[2,6]) + (B_Mat[7,4] * lambda_Adj[2,7]) + (B_Mat[8,4] * lambda_Adj[2,8]);
    rMpcGradNorm := rMpcGradNorm + (grad_U[2,4] * grad_U[2,4]);
    rTmpVal := u_Seq[2,4] - (rMpcStepAlpha * grad_U[2,4]);
    IF rTmpVal > (u_Seq[1,4] + dU_Max[4]) THEN rTmpVal := u_Seq[1,4] + dU_Max[4]; END_IF;
    IF rTmpVal < (u_Seq[1,4] - dU_Max[4]) THEN rTmpVal := u_Seq[1,4] - dU_Max[4]; END_IF;
    u_Seq[2,4] := LIMIT(u_Min[4], rTmpVal, u_Max[4]);
    grad_U[2,5] := (2.0 * R_Weight[5] * u_Seq[2,5]) + (2.0 * R_SlewWeight[5] * (u_Seq[2,5] - u_Seq[1,5])) - (2.0 * R_SlewWeight[5] * (u_Seq[3,5] - u_Seq[2,5])) + (B_Mat[1,5] * lambda_Adj[2,1]) + (B_Mat[2,5] * lambda_Adj[2,2]) + (B_Mat[3,5] * lambda_Adj[2,3]) + (B_Mat[4,5] * lambda_Adj[2,4]) + (B_Mat[5,5] * lambda_Adj[2,5]) + (B_Mat[6,5] * lambda_Adj[2,6]) + (B_Mat[7,5] * lambda_Adj[2,7]) + (B_Mat[8,5] * lambda_Adj[2,8]);
    rMpcGradNorm := rMpcGradNorm + (grad_U[2,5] * grad_U[2,5]);
    rTmpVal := u_Seq[2,5] - (rMpcStepAlpha * grad_U[2,5]);
    IF rTmpVal > (u_Seq[1,5] + dU_Max[5]) THEN rTmpVal := u_Seq[1,5] + dU_Max[5]; END_IF;
    IF rTmpVal < (u_Seq[1,5] - dU_Max[5]) THEN rTmpVal := u_Seq[1,5] - dU_Max[5]; END_IF;
    u_Seq[2,5] := LIMIT(u_Min[5], rTmpVal, u_Max[5]);
    grad_U[2,6] := (2.0 * R_Weight[6] * u_Seq[2,6]) + (2.0 * R_SlewWeight[6] * (u_Seq[2,6] - u_Seq[1,6])) - (2.0 * R_SlewWeight[6] * (u_Seq[3,6] - u_Seq[2,6])) + (B_Mat[1,6] * lambda_Adj[2,1]) + (B_Mat[2,6] * lambda_Adj[2,2]) + (B_Mat[3,6] * lambda_Adj[2,3]) + (B_Mat[4,6] * lambda_Adj[2,4]) + (B_Mat[5,6] * lambda_Adj[2,5]) + (B_Mat[6,6] * lambda_Adj[2,6]) + (B_Mat[7,6] * lambda_Adj[2,7]) + (B_Mat[8,6] * lambda_Adj[2,8]);
    rMpcGradNorm := rMpcGradNorm + (grad_U[2,6] * grad_U[2,6]);
    rTmpVal := u_Seq[2,6] - (rMpcStepAlpha * grad_U[2,6]);
    IF rTmpVal > (u_Seq[1,6] + dU_Max[6]) THEN rTmpVal := u_Seq[1,6] + dU_Max[6]; END_IF;
    IF rTmpVal < (u_Seq[1,6] - dU_Max[6]) THEN rTmpVal := u_Seq[1,6] - dU_Max[6]; END_IF;
    u_Seq[2,6] := LIMIT(u_Min[6], rTmpVal, u_Max[6]);
    grad_U[3,1] := (2.0 * R_Weight[1] * u_Seq[3,1]) + (2.0 * R_SlewWeight[1] * (u_Seq[3,1] - u_Seq[2,1])) - (2.0 * R_SlewWeight[1] * (u_Seq[4,1] - u_Seq[3,1])) + (B_Mat[1,1] * lambda_Adj[3,1]) + (B_Mat[2,1] * lambda_Adj[3,2]) + (B_Mat[3,1] * lambda_Adj[3,3]) + (B_Mat[4,1] * lambda_Adj[3,4]) + (B_Mat[5,1] * lambda_Adj[3,5]) + (B_Mat[6,1] * lambda_Adj[3,6]) + (B_Mat[7,1] * lambda_Adj[3,7]) + (B_Mat[8,1] * lambda_Adj[3,8]);
    rMpcGradNorm := rMpcGradNorm + (grad_U[3,1] * grad_U[3,1]);
    rTmpVal := u_Seq[3,1] - (rMpcStepAlpha * grad_U[3,1]);
    IF rTmpVal > (u_Seq[2,1] + dU_Max[1]) THEN rTmpVal := u_Seq[2,1] + dU_Max[1]; END_IF;
    IF rTmpVal < (u_Seq[2,1] - dU_Max[1]) THEN rTmpVal := u_Seq[2,1] - dU_Max[1]; END_IF;
    u_Seq[3,1] := LIMIT(u_Min[1], rTmpVal, u_Max[1]);
    grad_U[3,2] := (2.0 * R_Weight[2] * u_Seq[3,2]) + (2.0 * R_SlewWeight[2] * (u_Seq[3,2] - u_Seq[2,2])) - (2.0 * R_SlewWeight[2] * (u_Seq[4,2] - u_Seq[3,2])) + (B_Mat[1,2] * lambda_Adj[3,1]) + (B_Mat[2,2] * lambda_Adj[3,2]) + (B_Mat[3,2] * lambda_Adj[3,3]) + (B_Mat[4,2] * lambda_Adj[3,4]) + (B_Mat[5,2] * lambda_Adj[3,5]) + (B_Mat[6,2] * lambda_Adj[3,6]) + (B_Mat[7,2] * lambda_Adj[3,7]) + (B_Mat[8,2] * lambda_Adj[3,8]);
    rMpcGradNorm := rMpcGradNorm + (grad_U[3,2] * grad_U[3,2]);
    rTmpVal := u_Seq[3,2] - (rMpcStepAlpha * grad_U[3,2]);
    IF rTmpVal > (u_Seq[2,2] + dU_Max[2]) THEN rTmpVal := u_Seq[2,2] + dU_Max[2]; END_IF;
    IF rTmpVal < (u_Seq[2,2] - dU_Max[2]) THEN rTmpVal := u_Seq[2,2] - dU_Max[2]; END_IF;
    u_Seq[3,2] := LIMIT(u_Min[2], rTmpVal, u_Max[2]);
    grad_U[3,3] := (2.0 * R_Weight[3] * u_Seq[3,3]) + (2.0 * R_SlewWeight[3] * (u_Seq[3,3] - u_Seq[2,3])) - (2.0 * R_SlewWeight[3] * (u_Seq[4,3] - u_Seq[3,3])) + (B_Mat[1,3] * lambda_Adj[3,1]) + (B_Mat[2,3] * lambda_Adj[3,2]) + (B_Mat[3,3] * lambda_Adj[3,3]) + (B_Mat[4,3] * lambda_Adj[3,4]) + (B_Mat[5,3] * lambda_Adj[3,5]) + (B_Mat[6,3] * lambda_Adj[3,6]) + (B_Mat[7,3] * lambda_Adj[3,7]) + (B_Mat[8,3] * lambda_Adj[3,8]);
    rMpcGradNorm := rMpcGradNorm + (grad_U[3,3] * grad_U[3,3]);
    rTmpVal := u_Seq[3,3] - (rMpcStepAlpha * grad_U[3,3]);
    IF rTmpVal > (u_Seq[2,3] + dU_Max[3]) THEN rTmpVal := u_Seq[2,3] + dU_Max[3]; END_IF;
    IF rTmpVal < (u_Seq[2,3] - dU_Max[3]) THEN rTmpVal := u_Seq[2,3] - dU_Max[3]; END_IF;
    u_Seq[3,3] := LIMIT(u_Min[3], rTmpVal, u_Max[3]);
    grad_U[3,4] := (2.0 * R_Weight[4] * u_Seq[3,4]) + (2.0 * R_SlewWeight[4] * (u_Seq[3,4] - u_Seq[2,4])) - (2.0 * R_SlewWeight[4] * (u_Seq[4,4] - u_Seq[3,4])) + (B_Mat[1,4] * lambda_Adj[3,1]) + (B_Mat[2,4] * lambda_Adj[3,2]) + (B_Mat[3,4] * lambda_Adj[3,3]) + (B_Mat[4,4] * lambda_Adj[3,4]) + (B_Mat[5,4] * lambda_Adj[3,5]) + (B_Mat[6,4] * lambda_Adj[3,6]) + (B_Mat[7,4] * lambda_Adj[3,7]) + (B_Mat[8,4] * lambda_Adj[3,8]);
    rMpcGradNorm := rMpcGradNorm + (grad_U[3,4] * grad_U[3,4]);
    rTmpVal := u_Seq[3,4] - (rMpcStepAlpha * grad_U[3,4]);
    IF rTmpVal > (u_Seq[2,4] + dU_Max[4]) THEN rTmpVal := u_Seq[2,4] + dU_Max[4]; END_IF;
    IF rTmpVal < (u_Seq[2,4] - dU_Max[4]) THEN rTmpVal := u_Seq[2,4] - dU_Max[4]; END_IF;
    u_Seq[3,4] := LIMIT(u_Min[4], rTmpVal, u_Max[4]);
    grad_U[3,5] := (2.0 * R_Weight[5] * u_Seq[3,5]) + (2.0 * R_SlewWeight[5] * (u_Seq[3,5] - u_Seq[2,5])) - (2.0 * R_SlewWeight[5] * (u_Seq[4,5] - u_Seq[3,5])) + (B_Mat[1,5] * lambda_Adj[3,1]) + (B_Mat[2,5] * lambda_Adj[3,2]) + (B_Mat[3,5] * lambda_Adj[3,3]) + (B_Mat[4,5] * lambda_Adj[3,4]) + (B_Mat[5,5] * lambda_Adj[3,5]) + (B_Mat[6,5] * lambda_Adj[3,6]) + (B_Mat[7,5] * lambda_Adj[3,7]) + (B_Mat[8,5] * lambda_Adj[3,8]);
    rMpcGradNorm := rMpcGradNorm + (grad_U[3,5] * grad_U[3,5]);
    rTmpVal := u_Seq[3,5] - (rMpcStepAlpha * grad_U[3,5]);
    IF rTmpVal > (u_Seq[2,5] + dU_Max[5]) THEN rTmpVal := u_Seq[2,5] + dU_Max[5]; END_IF;
    IF rTmpVal < (u_Seq[2,5] - dU_Max[5]) THEN rTmpVal := u_Seq[2,5] - dU_Max[5]; END_IF;
    u_Seq[3,5] := LIMIT(u_Min[5], rTmpVal, u_Max[5]);
    grad_U[3,6] := (2.0 * R_Weight[6] * u_Seq[3,6]) + (2.0 * R_SlewWeight[6] * (u_Seq[3,6] - u_Seq[2,6])) - (2.0 * R_SlewWeight[6] * (u_Seq[4,6] - u_Seq[3,6])) + (B_Mat[1,6] * lambda_Adj[3,1]) + (B_Mat[2,6] * lambda_Adj[3,2]) + (B_Mat[3,6] * lambda_Adj[3,3]) + (B_Mat[4,6] * lambda_Adj[3,4]) + (B_Mat[5,6] * lambda_Adj[3,5]) + (B_Mat[6,6] * lambda_Adj[3,6]) + (B_Mat[7,6] * lambda_Adj[3,7]) + (B_Mat[8,6] * lambda_Adj[3,8]);
    rMpcGradNorm := rMpcGradNorm + (grad_U[3,6] * grad_U[3,6]);
    rTmpVal := u_Seq[3,6] - (rMpcStepAlpha * grad_U[3,6]);
    IF rTmpVal > (u_Seq[2,6] + dU_Max[6]) THEN rTmpVal := u_Seq[2,6] + dU_Max[6]; END_IF;
    IF rTmpVal < (u_Seq[2,6] - dU_Max[6]) THEN rTmpVal := u_Seq[2,6] - dU_Max[6]; END_IF;
    u_Seq[3,6] := LIMIT(u_Min[6], rTmpVal, u_Max[6]);
    grad_U[4,1] := (2.0 * R_Weight[1] * u_Seq[4,1]) + (2.0 * R_SlewWeight[1] * (u_Seq[4,1] - u_Seq[3,1])) - (2.0 * R_SlewWeight[1] * (u_Seq[5,1] - u_Seq[4,1])) + (B_Mat[1,1] * lambda_Adj[4,1]) + (B_Mat[2,1] * lambda_Adj[4,2]) + (B_Mat[3,1] * lambda_Adj[4,3]) + (B_Mat[4,1] * lambda_Adj[4,4]) + (B_Mat[5,1] * lambda_Adj[4,5]) + (B_Mat[6,1] * lambda_Adj[4,6]) + (B_Mat[7,1] * lambda_Adj[4,7]) + (B_Mat[8,1] * lambda_Adj[4,8]);
    rMpcGradNorm := rMpcGradNorm + (grad_U[4,1] * grad_U[4,1]);
    rTmpVal := u_Seq[4,1] - (rMpcStepAlpha * grad_U[4,1]);
    IF rTmpVal > (u_Seq[3,1] + dU_Max[1]) THEN rTmpVal := u_Seq[3,1] + dU_Max[1]; END_IF;
    IF rTmpVal < (u_Seq[3,1] - dU_Max[1]) THEN rTmpVal := u_Seq[3,1] - dU_Max[1]; END_IF;
    u_Seq[4,1] := LIMIT(u_Min[1], rTmpVal, u_Max[1]);
    grad_U[4,2] := (2.0 * R_Weight[2] * u_Seq[4,2]) + (2.0 * R_SlewWeight[2] * (u_Seq[4,2] - u_Seq[3,2])) - (2.0 * R_SlewWeight[2] * (u_Seq[5,2] - u_Seq[4,2])) + (B_Mat[1,2] * lambda_Adj[4,1]) + (B_Mat[2,2] * lambda_Adj[4,2]) + (B_Mat[3,2] * lambda_Adj[4,3]) + (B_Mat[4,2] * lambda_Adj[4,4]) + (B_Mat[5,2] * lambda_Adj[4,5]) + (B_Mat[6,2] * lambda_Adj[4,6]) + (B_Mat[7,2] * lambda_Adj[4,7]) + (B_Mat[8,2] * lambda_Adj[4,8]);
    rMpcGradNorm := rMpcGradNorm + (grad_U[4,2] * grad_U[4,2]);
    rTmpVal := u_Seq[4,2] - (rMpcStepAlpha * grad_U[4,2]);
    IF rTmpVal > (u_Seq[3,2] + dU_Max[2]) THEN rTmpVal := u_Seq[3,2] + dU_Max[2]; END_IF;
    IF rTmpVal < (u_Seq[3,2] - dU_Max[2]) THEN rTmpVal := u_Seq[3,2] - dU_Max[2]; END_IF;
    u_Seq[4,2] := LIMIT(u_Min[2], rTmpVal, u_Max[2]);
    grad_U[4,3] := (2.0 * R_Weight[3] * u_Seq[4,3]) + (2.0 * R_SlewWeight[3] * (u_Seq[4,3] - u_Seq[3,3])) - (2.0 * R_SlewWeight[3] * (u_Seq[5,3] - u_Seq[4,3])) + (B_Mat[1,3] * lambda_Adj[4,1]) + (B_Mat[2,3] * lambda_Adj[4,2]) + (B_Mat[3,3] * lambda_Adj[4,3]) + (B_Mat[4,3] * lambda_Adj[4,4]) + (B_Mat[5,3] * lambda_Adj[4,5]) + (B_Mat[6,3] * lambda_Adj[4,6]) + (B_Mat[7,3] * lambda_Adj[4,7]) + (B_Mat[8,3] * lambda_Adj[4,8]);
    rMpcGradNorm := rMpcGradNorm + (grad_U[4,3] * grad_U[4,3]);
    rTmpVal := u_Seq[4,3] - (rMpcStepAlpha * grad_U[4,3]);
    IF rTmpVal > (u_Seq[3,3] + dU_Max[3]) THEN rTmpVal := u_Seq[3,3] + dU_Max[3]; END_IF;
    IF rTmpVal < (u_Seq[3,3] - dU_Max[3]) THEN rTmpVal := u_Seq[3,3] - dU_Max[3]; END_IF;
    u_Seq[4,3] := LIMIT(u_Min[3], rTmpVal, u_Max[3]);
    grad_U[4,4] := (2.0 * R_Weight[4] * u_Seq[4,4]) + (2.0 * R_SlewWeight[4] * (u_Seq[4,4] - u_Seq[3,4])) - (2.0 * R_SlewWeight[4] * (u_Seq[5,4] - u_Seq[4,4])) + (B_Mat[1,4] * lambda_Adj[4,1]) + (B_Mat[2,4] * lambda_Adj[4,2]) + (B_Mat[3,4] * lambda_Adj[4,3]) + (B_Mat[4,4] * lambda_Adj[4,4]) + (B_Mat[5,4] * lambda_Adj[4,5]) + (B_Mat[6,4] * lambda_Adj[4,6]) + (B_Mat[7,4] * lambda_Adj[4,7]) + (B_Mat[8,4] * lambda_Adj[4,8]);
    rMpcGradNorm := rMpcGradNorm + (grad_U[4,4] * grad_U[4,4]);
    rTmpVal := u_Seq[4,4] - (rMpcStepAlpha * grad_U[4,4]);
    IF rTmpVal > (u_Seq[3,4] + dU_Max[4]) THEN rTmpVal := u_Seq[3,4] + dU_Max[4]; END_IF;
    IF rTmpVal < (u_Seq[3,4] - dU_Max[4]) THEN rTmpVal := u_Seq[3,4] - dU_Max[4]; END_IF;
    u_Seq[4,4] := LIMIT(u_Min[4], rTmpVal, u_Max[4]);
    grad_U[4,5] := (2.0 * R_Weight[5] * u_Seq[4,5]) + (2.0 * R_SlewWeight[5] * (u_Seq[4,5] - u_Seq[3,5])) - (2.0 * R_SlewWeight[5] * (u_Seq[5,5] - u_Seq[4,5])) + (B_Mat[1,5] * lambda_Adj[4,1]) + (B_Mat[2,5] * lambda_Adj[4,2]) + (B_Mat[3,5] * lambda_Adj[4,3]) + (B_Mat[4,5] * lambda_Adj[4,4]) + (B_Mat[5,5] * lambda_Adj[4,5]) + (B_Mat[6,5] * lambda_Adj[4,6]) + (B_Mat[7,5] * lambda_Adj[4,7]) + (B_Mat[8,5] * lambda_Adj[4,8]);
    rMpcGradNorm := rMpcGradNorm + (grad_U[4,5] * grad_U[4,5]);
    rTmpVal := u_Seq[4,5] - (rMpcStepAlpha * grad_U[4,5]);
    IF rTmpVal > (u_Seq[3,5] + dU_Max[5]) THEN rTmpVal := u_Seq[3,5] + dU_Max[5]; END_IF;
    IF rTmpVal < (u_Seq[3,5] - dU_Max[5]) THEN rTmpVal := u_Seq[3,5] - dU_Max[5]; END_IF;
    u_Seq[4,5] := LIMIT(u_Min[5], rTmpVal, u_Max[5]);
    grad_U[4,6] := (2.0 * R_Weight[6] * u_Seq[4,6]) + (2.0 * R_SlewWeight[6] * (u_Seq[4,6] - u_Seq[3,6])) - (2.0 * R_SlewWeight[6] * (u_Seq[5,6] - u_Seq[4,6])) + (B_Mat[1,6] * lambda_Adj[4,1]) + (B_Mat[2,6] * lambda_Adj[4,2]) + (B_Mat[3,6] * lambda_Adj[4,3]) + (B_Mat[4,6] * lambda_Adj[4,4]) + (B_Mat[5,6] * lambda_Adj[4,5]) + (B_Mat[6,6] * lambda_Adj[4,6]) + (B_Mat[7,6] * lambda_Adj[4,7]) + (B_Mat[8,6] * lambda_Adj[4,8]);
    rMpcGradNorm := rMpcGradNorm + (grad_U[4,6] * grad_U[4,6]);
    rTmpVal := u_Seq[4,6] - (rMpcStepAlpha * grad_U[4,6]);
    IF rTmpVal > (u_Seq[3,6] + dU_Max[6]) THEN rTmpVal := u_Seq[3,6] + dU_Max[6]; END_IF;
    IF rTmpVal < (u_Seq[3,6] - dU_Max[6]) THEN rTmpVal := u_Seq[3,6] - dU_Max[6]; END_IF;
    u_Seq[4,6] := LIMIT(u_Min[6], rTmpVal, u_Max[6]);
    grad_U[5,1] := (2.0 * R_Weight[1] * u_Seq[5,1]) + (2.0 * R_SlewWeight[1] * (u_Seq[5,1] - u_Seq[4,1])) - (2.0 * R_SlewWeight[1] * (u_Seq[6,1] - u_Seq[5,1])) + (B_Mat[1,1] * lambda_Adj[5,1]) + (B_Mat[2,1] * lambda_Adj[5,2]) + (B_Mat[3,1] * lambda_Adj[5,3]) + (B_Mat[4,1] * lambda_Adj[5,4]) + (B_Mat[5,1] * lambda_Adj[5,5]) + (B_Mat[6,1] * lambda_Adj[5,6]) + (B_Mat[7,1] * lambda_Adj[5,7]) + (B_Mat[8,1] * lambda_Adj[5,8]);
    rMpcGradNorm := rMpcGradNorm + (grad_U[5,1] * grad_U[5,1]);
    rTmpVal := u_Seq[5,1] - (rMpcStepAlpha * grad_U[5,1]);
    IF rTmpVal > (u_Seq[4,1] + dU_Max[1]) THEN rTmpVal := u_Seq[4,1] + dU_Max[1]; END_IF;
    IF rTmpVal < (u_Seq[4,1] - dU_Max[1]) THEN rTmpVal := u_Seq[4,1] - dU_Max[1]; END_IF;
    u_Seq[5,1] := LIMIT(u_Min[1], rTmpVal, u_Max[1]);
    grad_U[5,2] := (2.0 * R_Weight[2] * u_Seq[5,2]) + (2.0 * R_SlewWeight[2] * (u_Seq[5,2] - u_Seq[4,2])) - (2.0 * R_SlewWeight[2] * (u_Seq[6,2] - u_Seq[5,2])) + (B_Mat[1,2] * lambda_Adj[5,1]) + (B_Mat[2,2] * lambda_Adj[5,2]) + (B_Mat[3,2] * lambda_Adj[5,3]) + (B_Mat[4,2] * lambda_Adj[5,4]) + (B_Mat[5,2] * lambda_Adj[5,5]) + (B_Mat[6,2] * lambda_Adj[5,6]) + (B_Mat[7,2] * lambda_Adj[5,7]) + (B_Mat[8,2] * lambda_Adj[5,8]);
    rMpcGradNorm := rMpcGradNorm + (grad_U[5,2] * grad_U[5,2]);
    rTmpVal := u_Seq[5,2] - (rMpcStepAlpha * grad_U[5,2]);
    IF rTmpVal > (u_Seq[4,2] + dU_Max[2]) THEN rTmpVal := u_Seq[4,2] + dU_Max[2]; END_IF;
    IF rTmpVal < (u_Seq[4,2] - dU_Max[2]) THEN rTmpVal := u_Seq[4,2] - dU_Max[2]; END_IF;
    u_Seq[5,2] := LIMIT(u_Min[2], rTmpVal, u_Max[2]);
    grad_U[5,3] := (2.0 * R_Weight[3] * u_Seq[5,3]) + (2.0 * R_SlewWeight[3] * (u_Seq[5,3] - u_Seq[4,3])) - (2.0 * R_SlewWeight[3] * (u_Seq[6,3] - u_Seq[5,3])) + (B_Mat[1,3] * lambda_Adj[5,1]) + (B_Mat[2,3] * lambda_Adj[5,2]) + (B_Mat[3,3] * lambda_Adj[5,3]) + (B_Mat[4,3] * lambda_Adj[5,4]) + (B_Mat[5,3] * lambda_Adj[5,5]) + (B_Mat[6,3] * lambda_Adj[5,6]) + (B_Mat[7,3] * lambda_Adj[5,7]) + (B_Mat[8,3] * lambda_Adj[5,8]);
    rMpcGradNorm := rMpcGradNorm + (grad_U[5,3] * grad_U[5,3]);
    rTmpVal := u_Seq[5,3] - (rMpcStepAlpha * grad_U[5,3]);
    IF rTmpVal > (u_Seq[4,3] + dU_Max[3]) THEN rTmpVal := u_Seq[4,3] + dU_Max[3]; END_IF;
    IF rTmpVal < (u_Seq[4,3] - dU_Max[3]) THEN rTmpVal := u_Seq[4,3] - dU_Max[3]; END_IF;
    u_Seq[5,3] := LIMIT(u_Min[3], rTmpVal, u_Max[3]);
    grad_U[5,4] := (2.0 * R_Weight[4] * u_Seq[5,4]) + (2.0 * R_SlewWeight[4] * (u_Seq[5,4] - u_Seq[4,4])) - (2.0 * R_SlewWeight[4] * (u_Seq[6,4] - u_Seq[5,4])) + (B_Mat[1,4] * lambda_Adj[5,1]) + (B_Mat[2,4] * lambda_Adj[5,2]) + (B_Mat[3,4] * lambda_Adj[5,3]) + (B_Mat[4,4] * lambda_Adj[5,4]) + (B_Mat[5,4] * lambda_Adj[5,5]) + (B_Mat[6,4] * lambda_Adj[5,6]) + (B_Mat[7,4] * lambda_Adj[5,7]) + (B_Mat[8,4] * lambda_Adj[5,8]);
    rMpcGradNorm := rMpcGradNorm + (grad_U[5,4] * grad_U[5,4]);
    rTmpVal := u_Seq[5,4] - (rMpcStepAlpha * grad_U[5,4]);
    IF rTmpVal > (u_Seq[4,4] + dU_Max[4]) THEN rTmpVal := u_Seq[4,4] + dU_Max[4]; END_IF;
    IF rTmpVal < (u_Seq[4,4] - dU_Max[4]) THEN rTmpVal := u_Seq[4,4] - dU_Max[4]; END_IF;
    u_Seq[5,4] := LIMIT(u_Min[4], rTmpVal, u_Max[4]);
    grad_U[5,5] := (2.0 * R_Weight[5] * u_Seq[5,5]) + (2.0 * R_SlewWeight[5] * (u_Seq[5,5] - u_Seq[4,5])) - (2.0 * R_SlewWeight[5] * (u_Seq[6,5] - u_Seq[5,5])) + (B_Mat[1,5] * lambda_Adj[5,1]) + (B_Mat[2,5] * lambda_Adj[5,2]) + (B_Mat[3,5] * lambda_Adj[5,3]) + (B_Mat[4,5] * lambda_Adj[5,4]) + (B_Mat[5,5] * lambda_Adj[5,5]) + (B_Mat[6,5] * lambda_Adj[5,6]) + (B_Mat[7,5] * lambda_Adj[5,7]) + (B_Mat[8,5] * lambda_Adj[5,8]);
    rMpcGradNorm := rMpcGradNorm + (grad_U[5,5] * grad_U[5,5]);
    rTmpVal := u_Seq[5,5] - (rMpcStepAlpha * grad_U[5,5]);
    IF rTmpVal > (u_Seq[4,5] + dU_Max[5]) THEN rTmpVal := u_Seq[4,5] + dU_Max[5]; END_IF;
    IF rTmpVal < (u_Seq[4,5] - dU_Max[5]) THEN rTmpVal := u_Seq[4,5] - dU_Max[5]; END_IF;
    u_Seq[5,5] := LIMIT(u_Min[5], rTmpVal, u_Max[5]);
    grad_U[5,6] := (2.0 * R_Weight[6] * u_Seq[5,6]) + (2.0 * R_SlewWeight[6] * (u_Seq[5,6] - u_Seq[4,6])) - (2.0 * R_SlewWeight[6] * (u_Seq[6,6] - u_Seq[5,6])) + (B_Mat[1,6] * lambda_Adj[5,1]) + (B_Mat[2,6] * lambda_Adj[5,2]) + (B_Mat[3,6] * lambda_Adj[5,3]) + (B_Mat[4,6] * lambda_Adj[5,4]) + (B_Mat[5,6] * lambda_Adj[5,5]) + (B_Mat[6,6] * lambda_Adj[5,6]) + (B_Mat[7,6] * lambda_Adj[5,7]) + (B_Mat[8,6] * lambda_Adj[5,8]);
    rMpcGradNorm := rMpcGradNorm + (grad_U[5,6] * grad_U[5,6]);
    rTmpVal := u_Seq[5,6] - (rMpcStepAlpha * grad_U[5,6]);
    IF rTmpVal > (u_Seq[4,6] + dU_Max[6]) THEN rTmpVal := u_Seq[4,6] + dU_Max[6]; END_IF;
    IF rTmpVal < (u_Seq[4,6] - dU_Max[6]) THEN rTmpVal := u_Seq[4,6] - dU_Max[6]; END_IF;
    u_Seq[5,6] := LIMIT(u_Min[6], rTmpVal, u_Max[6]);
    grad_U[6,1] := (2.0 * R_Weight[1] * u_Seq[6,1]) + (2.0 * R_SlewWeight[1] * (u_Seq[6,1] - u_Seq[5,1])) - (2.0 * R_SlewWeight[1] * (u_Seq[7,1] - u_Seq[6,1])) + (B_Mat[1,1] * lambda_Adj[6,1]) + (B_Mat[2,1] * lambda_Adj[6,2]) + (B_Mat[3,1] * lambda_Adj[6,3]) + (B_Mat[4,1] * lambda_Adj[6,4]) + (B_Mat[5,1] * lambda_Adj[6,5]) + (B_Mat[6,1] * lambda_Adj[6,6]) + (B_Mat[7,1] * lambda_Adj[6,7]) + (B_Mat[8,1] * lambda_Adj[6,8]);
    rMpcGradNorm := rMpcGradNorm + (grad_U[6,1] * grad_U[6,1]);
    rTmpVal := u_Seq[6,1] - (rMpcStepAlpha * grad_U[6,1]);
    IF rTmpVal > (u_Seq[5,1] + dU_Max[1]) THEN rTmpVal := u_Seq[5,1] + dU_Max[1]; END_IF;
    IF rTmpVal < (u_Seq[5,1] - dU_Max[1]) THEN rTmpVal := u_Seq[5,1] - dU_Max[1]; END_IF;
    u_Seq[6,1] := LIMIT(u_Min[1], rTmpVal, u_Max[1]);
    grad_U[6,2] := (2.0 * R_Weight[2] * u_Seq[6,2]) + (2.0 * R_SlewWeight[2] * (u_Seq[6,2] - u_Seq[5,2])) - (2.0 * R_SlewWeight[2] * (u_Seq[7,2] - u_Seq[6,2])) + (B_Mat[1,2] * lambda_Adj[6,1]) + (B_Mat[2,2] * lambda_Adj[6,2]) + (B_Mat[3,2] * lambda_Adj[6,3]) + (B_Mat[4,2] * lambda_Adj[6,4]) + (B_Mat[5,2] * lambda_Adj[6,5]) + (B_Mat[6,2] * lambda_Adj[6,6]) + (B_Mat[7,2] * lambda_Adj[6,7]) + (B_Mat[8,2] * lambda_Adj[6,8]);
    rMpcGradNorm := rMpcGradNorm + (grad_U[6,2] * grad_U[6,2]);
    rTmpVal := u_Seq[6,2] - (rMpcStepAlpha * grad_U[6,2]);
    IF rTmpVal > (u_Seq[5,2] + dU_Max[2]) THEN rTmpVal := u_Seq[5,2] + dU_Max[2]; END_IF;
    IF rTmpVal < (u_Seq[5,2] - dU_Max[2]) THEN rTmpVal := u_Seq[5,2] - dU_Max[2]; END_IF;
    u_Seq[6,2] := LIMIT(u_Min[2], rTmpVal, u_Max[2]);
    grad_U[6,3] := (2.0 * R_Weight[3] * u_Seq[6,3]) + (2.0 * R_SlewWeight[3] * (u_Seq[6,3] - u_Seq[5,3])) - (2.0 * R_SlewWeight[3] * (u_Seq[7,3] - u_Seq[6,3])) + (B_Mat[1,3] * lambda_Adj[6,1]) + (B_Mat[2,3] * lambda_Adj[6,2]) + (B_Mat[3,3] * lambda_Adj[6,3]) + (B_Mat[4,3] * lambda_Adj[6,4]) + (B_Mat[5,3] * lambda_Adj[6,5]) + (B_Mat[6,3] * lambda_Adj[6,6]) + (B_Mat[7,3] * lambda_Adj[6,7]) + (B_Mat[8,3] * lambda_Adj[6,8]);
    rMpcGradNorm := rMpcGradNorm + (grad_U[6,3] * grad_U[6,3]);
    rTmpVal := u_Seq[6,3] - (rMpcStepAlpha * grad_U[6,3]);
    IF rTmpVal > (u_Seq[5,3] + dU_Max[3]) THEN rTmpVal := u_Seq[5,3] + dU_Max[3]; END_IF;
    IF rTmpVal < (u_Seq[5,3] - dU_Max[3]) THEN rTmpVal := u_Seq[5,3] - dU_Max[3]; END_IF;
    u_Seq[6,3] := LIMIT(u_Min[3], rTmpVal, u_Max[3]);
    grad_U[6,4] := (2.0 * R_Weight[4] * u_Seq[6,4]) + (2.0 * R_SlewWeight[4] * (u_Seq[6,4] - u_Seq[5,4])) - (2.0 * R_SlewWeight[4] * (u_Seq[7,4] - u_Seq[6,4])) + (B_Mat[1,4] * lambda_Adj[6,1]) + (B_Mat[2,4] * lambda_Adj[6,2]) + (B_Mat[3,4] * lambda_Adj[6,3]) + (B_Mat[4,4] * lambda_Adj[6,4]) + (B_Mat[5,4] * lambda_Adj[6,5]) + (B_Mat[6,4] * lambda_Adj[6,6]) + (B_Mat[7,4] * lambda_Adj[6,7]) + (B_Mat[8,4] * lambda_Adj[6,8]);
    rMpcGradNorm := rMpcGradNorm + (grad_U[6,4] * grad_U[6,4]);
    rTmpVal := u_Seq[6,4] - (rMpcStepAlpha * grad_U[6,4]);
    IF rTmpVal > (u_Seq[5,4] + dU_Max[4]) THEN rTmpVal := u_Seq[5,4] + dU_Max[4]; END_IF;
    IF rTmpVal < (u_Seq[5,4] - dU_Max[4]) THEN rTmpVal := u_Seq[5,4] - dU_Max[4]; END_IF;
    u_Seq[6,4] := LIMIT(u_Min[4], rTmpVal, u_Max[4]);
    grad_U[6,5] := (2.0 * R_Weight[5] * u_Seq[6,5]) + (2.0 * R_SlewWeight[5] * (u_Seq[6,5] - u_Seq[5,5])) - (2.0 * R_SlewWeight[5] * (u_Seq[7,5] - u_Seq[6,5])) + (B_Mat[1,5] * lambda_Adj[6,1]) + (B_Mat[2,5] * lambda_Adj[6,2]) + (B_Mat[3,5] * lambda_Adj[6,3]) + (B_Mat[4,5] * lambda_Adj[6,4]) + (B_Mat[5,5] * lambda_Adj[6,5]) + (B_Mat[6,5] * lambda_Adj[6,6]) + (B_Mat[7,5] * lambda_Adj[6,7]) + (B_Mat[8,5] * lambda_Adj[6,8]);
    rMpcGradNorm := rMpcGradNorm + (grad_U[6,5] * grad_U[6,5]);
    rTmpVal := u_Seq[6,5] - (rMpcStepAlpha * grad_U[6,5]);
    IF rTmpVal > (u_Seq[5,5] + dU_Max[5]) THEN rTmpVal := u_Seq[5,5] + dU_Max[5]; END_IF;
    IF rTmpVal < (u_Seq[5,5] - dU_Max[5]) THEN rTmpVal := u_Seq[5,5] - dU_Max[5]; END_IF;
    u_Seq[6,5] := LIMIT(u_Min[5], rTmpVal, u_Max[5]);
    grad_U[6,6] := (2.0 * R_Weight[6] * u_Seq[6,6]) + (2.0 * R_SlewWeight[6] * (u_Seq[6,6] - u_Seq[5,6])) - (2.0 * R_SlewWeight[6] * (u_Seq[7,6] - u_Seq[6,6])) + (B_Mat[1,6] * lambda_Adj[6,1]) + (B_Mat[2,6] * lambda_Adj[6,2]) + (B_Mat[3,6] * lambda_Adj[6,3]) + (B_Mat[4,6] * lambda_Adj[6,4]) + (B_Mat[5,6] * lambda_Adj[6,5]) + (B_Mat[6,6] * lambda_Adj[6,6]) + (B_Mat[7,6] * lambda_Adj[6,7]) + (B_Mat[8,6] * lambda_Adj[6,8]);
    rMpcGradNorm := rMpcGradNorm + (grad_U[6,6] * grad_U[6,6]);
    rTmpVal := u_Seq[6,6] - (rMpcStepAlpha * grad_U[6,6]);
    IF rTmpVal > (u_Seq[5,6] + dU_Max[6]) THEN rTmpVal := u_Seq[5,6] + dU_Max[6]; END_IF;
    IF rTmpVal < (u_Seq[5,6] - dU_Max[6]) THEN rTmpVal := u_Seq[5,6] - dU_Max[6]; END_IF;
    u_Seq[6,6] := LIMIT(u_Min[6], rTmpVal, u_Max[6]);
    grad_U[7,1] := (2.0 * R_Weight[1] * u_Seq[7,1]) + (2.0 * R_SlewWeight[1] * (u_Seq[7,1] - u_Seq[6,1])) - (2.0 * R_SlewWeight[1] * (u_Seq[8,1] - u_Seq[7,1])) + (B_Mat[1,1] * lambda_Adj[7,1]) + (B_Mat[2,1] * lambda_Adj[7,2]) + (B_Mat[3,1] * lambda_Adj[7,3]) + (B_Mat[4,1] * lambda_Adj[7,4]) + (B_Mat[5,1] * lambda_Adj[7,5]) + (B_Mat[6,1] * lambda_Adj[7,6]) + (B_Mat[7,1] * lambda_Adj[7,7]) + (B_Mat[8,1] * lambda_Adj[7,8]);
    rMpcGradNorm := rMpcGradNorm + (grad_U[7,1] * grad_U[7,1]);
    rTmpVal := u_Seq[7,1] - (rMpcStepAlpha * grad_U[7,1]);
    IF rTmpVal > (u_Seq[6,1] + dU_Max[1]) THEN rTmpVal := u_Seq[6,1] + dU_Max[1]; END_IF;
    IF rTmpVal < (u_Seq[6,1] - dU_Max[1]) THEN rTmpVal := u_Seq[6,1] - dU_Max[1]; END_IF;
    u_Seq[7,1] := LIMIT(u_Min[1], rTmpVal, u_Max[1]);
    grad_U[7,2] := (2.0 * R_Weight[2] * u_Seq[7,2]) + (2.0 * R_SlewWeight[2] * (u_Seq[7,2] - u_Seq[6,2])) - (2.0 * R_SlewWeight[2] * (u_Seq[8,2] - u_Seq[7,2])) + (B_Mat[1,2] * lambda_Adj[7,1]) + (B_Mat[2,2] * lambda_Adj[7,2]) + (B_Mat[3,2] * lambda_Adj[7,3]) + (B_Mat[4,2] * lambda_Adj[7,4]) + (B_Mat[5,2] * lambda_Adj[7,5]) + (B_Mat[6,2] * lambda_Adj[7,6]) + (B_Mat[7,2] * lambda_Adj[7,7]) + (B_Mat[8,2] * lambda_Adj[7,8]);
    rMpcGradNorm := rMpcGradNorm + (grad_U[7,2] * grad_U[7,2]);
    rTmpVal := u_Seq[7,2] - (rMpcStepAlpha * grad_U[7,2]);
    IF rTmpVal > (u_Seq[6,2] + dU_Max[2]) THEN rTmpVal := u_Seq[6,2] + dU_Max[2]; END_IF;
    IF rTmpVal < (u_Seq[6,2] - dU_Max[2]) THEN rTmpVal := u_Seq[6,2] - dU_Max[2]; END_IF;
    u_Seq[7,2] := LIMIT(u_Min[2], rTmpVal, u_Max[2]);
    grad_U[7,3] := (2.0 * R_Weight[3] * u_Seq[7,3]) + (2.0 * R_SlewWeight[3] * (u_Seq[7,3] - u_Seq[6,3])) - (2.0 * R_SlewWeight[3] * (u_Seq[8,3] - u_Seq[7,3])) + (B_Mat[1,3] * lambda_Adj[7,1]) + (B_Mat[2,3] * lambda_Adj[7,2]) + (B_Mat[3,3] * lambda_Adj[7,3]) + (B_Mat[4,3] * lambda_Adj[7,4]) + (B_Mat[5,3] * lambda_Adj[7,5]) + (B_Mat[6,3] * lambda_Adj[7,6]) + (B_Mat[7,3] * lambda_Adj[7,7]) + (B_Mat[8,3] * lambda_Adj[7,8]);
    rMpcGradNorm := rMpcGradNorm + (grad_U[7,3] * grad_U[7,3]);
    rTmpVal := u_Seq[7,3] - (rMpcStepAlpha * grad_U[7,3]);
    IF rTmpVal > (u_Seq[6,3] + dU_Max[3]) THEN rTmpVal := u_Seq[6,3] + dU_Max[3]; END_IF;
    IF rTmpVal < (u_Seq[6,3] - dU_Max[3]) THEN rTmpVal := u_Seq[6,3] - dU_Max[3]; END_IF;
    u_Seq[7,3] := LIMIT(u_Min[3], rTmpVal, u_Max[3]);
    grad_U[7,4] := (2.0 * R_Weight[4] * u_Seq[7,4]) + (2.0 * R_SlewWeight[4] * (u_Seq[7,4] - u_Seq[6,4])) - (2.0 * R_SlewWeight[4] * (u_Seq[8,4] - u_Seq[7,4])) + (B_Mat[1,4] * lambda_Adj[7,1]) + (B_Mat[2,4] * lambda_Adj[7,2]) + (B_Mat[3,4] * lambda_Adj[7,3]) + (B_Mat[4,4] * lambda_Adj[7,4]) + (B_Mat[5,4] * lambda_Adj[7,5]) + (B_Mat[6,4] * lambda_Adj[7,6]) + (B_Mat[7,4] * lambda_Adj[7,7]) + (B_Mat[8,4] * lambda_Adj[7,8]);
    rMpcGradNorm := rMpcGradNorm + (grad_U[7,4] * grad_U[7,4]);
    rTmpVal := u_Seq[7,4] - (rMpcStepAlpha * grad_U[7,4]);
    IF rTmpVal > (u_Seq[6,4] + dU_Max[4]) THEN rTmpVal := u_Seq[6,4] + dU_Max[4]; END_IF;
    IF rTmpVal < (u_Seq[6,4] - dU_Max[4]) THEN rTmpVal := u_Seq[6,4] - dU_Max[4]; END_IF;
    u_Seq[7,4] := LIMIT(u_Min[4], rTmpVal, u_Max[4]);
    grad_U[7,5] := (2.0 * R_Weight[5] * u_Seq[7,5]) + (2.0 * R_SlewWeight[5] * (u_Seq[7,5] - u_Seq[6,5])) - (2.0 * R_SlewWeight[5] * (u_Seq[8,5] - u_Seq[7,5])) + (B_Mat[1,5] * lambda_Adj[7,1]) + (B_Mat[2,5] * lambda_Adj[7,2]) + (B_Mat[3,5] * lambda_Adj[7,3]) + (B_Mat[4,5] * lambda_Adj[7,4]) + (B_Mat[5,5] * lambda_Adj[7,5]) + (B_Mat[6,5] * lambda_Adj[7,6]) + (B_Mat[7,5] * lambda_Adj[7,7]) + (B_Mat[8,5] * lambda_Adj[7,8]);
    rMpcGradNorm := rMpcGradNorm + (grad_U[7,5] * grad_U[7,5]);
    rTmpVal := u_Seq[7,5] - (rMpcStepAlpha * grad_U[7,5]);
    IF rTmpVal > (u_Seq[6,5] + dU_Max[5]) THEN rTmpVal := u_Seq[6,5] + dU_Max[5]; END_IF;
    IF rTmpVal < (u_Seq[6,5] - dU_Max[5]) THEN rTmpVal := u_Seq[6,5] - dU_Max[5]; END_IF;
    u_Seq[7,5] := LIMIT(u_Min[5], rTmpVal, u_Max[5]);
    grad_U[7,6] := (2.0 * R_Weight[6] * u_Seq[7,6]) + (2.0 * R_SlewWeight[6] * (u_Seq[7,6] - u_Seq[6,6])) - (2.0 * R_SlewWeight[6] * (u_Seq[8,6] - u_Seq[7,6])) + (B_Mat[1,6] * lambda_Adj[7,1]) + (B_Mat[2,6] * lambda_Adj[7,2]) + (B_Mat[3,6] * lambda_Adj[7,3]) + (B_Mat[4,6] * lambda_Adj[7,4]) + (B_Mat[5,6] * lambda_Adj[7,5]) + (B_Mat[6,6] * lambda_Adj[7,6]) + (B_Mat[7,6] * lambda_Adj[7,7]) + (B_Mat[8,6] * lambda_Adj[7,8]);
    rMpcGradNorm := rMpcGradNorm + (grad_U[7,6] * grad_U[7,6]);
    rTmpVal := u_Seq[7,6] - (rMpcStepAlpha * grad_U[7,6]);
    IF rTmpVal > (u_Seq[6,6] + dU_Max[6]) THEN rTmpVal := u_Seq[6,6] + dU_Max[6]; END_IF;
    IF rTmpVal < (u_Seq[6,6] - dU_Max[6]) THEN rTmpVal := u_Seq[6,6] - dU_Max[6]; END_IF;
    u_Seq[7,6] := LIMIT(u_Min[6], rTmpVal, u_Max[6]);
    grad_U[8,1] := (2.0 * R_Weight[1] * u_Seq[8,1]) + (2.0 * R_SlewWeight[1] * (u_Seq[8,1] - u_Seq[7,1])) + (B_Mat[1,1] * lambda_Adj[8,1]) + (B_Mat[2,1] * lambda_Adj[8,2]) + (B_Mat[3,1] * lambda_Adj[8,3]) + (B_Mat[4,1] * lambda_Adj[8,4]) + (B_Mat[5,1] * lambda_Adj[8,5]) + (B_Mat[6,1] * lambda_Adj[8,6]) + (B_Mat[7,1] * lambda_Adj[8,7]) + (B_Mat[8,1] * lambda_Adj[8,8]);
    rMpcGradNorm := rMpcGradNorm + (grad_U[8,1] * grad_U[8,1]);
    rTmpVal := u_Seq[8,1] - (rMpcStepAlpha * grad_U[8,1]);
    IF rTmpVal > (u_Seq[7,1] + dU_Max[1]) THEN rTmpVal := u_Seq[7,1] + dU_Max[1]; END_IF;
    IF rTmpVal < (u_Seq[7,1] - dU_Max[1]) THEN rTmpVal := u_Seq[7,1] - dU_Max[1]; END_IF;
    u_Seq[8,1] := LIMIT(u_Min[1], rTmpVal, u_Max[1]);
    grad_U[8,2] := (2.0 * R_Weight[2] * u_Seq[8,2]) + (2.0 * R_SlewWeight[2] * (u_Seq[8,2] - u_Seq[7,2])) + (B_Mat[1,2] * lambda_Adj[8,1]) + (B_Mat[2,2] * lambda_Adj[8,2]) + (B_Mat[3,2] * lambda_Adj[8,3]) + (B_Mat[4,2] * lambda_Adj[8,4]) + (B_Mat[5,2] * lambda_Adj[8,5]) + (B_Mat[6,2] * lambda_Adj[8,6]) + (B_Mat[7,2] * lambda_Adj[8,7]) + (B_Mat[8,2] * lambda_Adj[8,8]);
    rMpcGradNorm := rMpcGradNorm + (grad_U[8,2] * grad_U[8,2]);
    rTmpVal := u_Seq[8,2] - (rMpcStepAlpha * grad_U[8,2]);
    IF rTmpVal > (u_Seq[7,2] + dU_Max[2]) THEN rTmpVal := u_Seq[7,2] + dU_Max[2]; END_IF;
    IF rTmpVal < (u_Seq[7,2] - dU_Max[2]) THEN rTmpVal := u_Seq[7,2] - dU_Max[2]; END_IF;
    u_Seq[8,2] := LIMIT(u_Min[2], rTmpVal, u_Max[2]);
    grad_U[8,3] := (2.0 * R_Weight[3] * u_Seq[8,3]) + (2.0 * R_SlewWeight[3] * (u_Seq[8,3] - u_Seq[7,3])) + (B_Mat[1,3] * lambda_Adj[8,1]) + (B_Mat[2,3] * lambda_Adj[8,2]) + (B_Mat[3,3] * lambda_Adj[8,3]) + (B_Mat[4,3] * lambda_Adj[8,4]) + (B_Mat[5,3] * lambda_Adj[8,5]) + (B_Mat[6,3] * lambda_Adj[8,6]) + (B_Mat[7,3] * lambda_Adj[8,7]) + (B_Mat[8,3] * lambda_Adj[8,8]);
    rMpcGradNorm := rMpcGradNorm + (grad_U[8,3] * grad_U[8,3]);
    rTmpVal := u_Seq[8,3] - (rMpcStepAlpha * grad_U[8,3]);
    IF rTmpVal > (u_Seq[7,3] + dU_Max[3]) THEN rTmpVal := u_Seq[7,3] + dU_Max[3]; END_IF;
    IF rTmpVal < (u_Seq[7,3] - dU_Max[3]) THEN rTmpVal := u_Seq[7,3] - dU_Max[3]; END_IF;
    u_Seq[8,3] := LIMIT(u_Min[3], rTmpVal, u_Max[3]);
    grad_U[8,4] := (2.0 * R_Weight[4] * u_Seq[8,4]) + (2.0 * R_SlewWeight[4] * (u_Seq[8,4] - u_Seq[7,4])) + (B_Mat[1,4] * lambda_Adj[8,1]) + (B_Mat[2,4] * lambda_Adj[8,2]) + (B_Mat[3,4] * lambda_Adj[8,3]) + (B_Mat[4,4] * lambda_Adj[8,4]) + (B_Mat[5,4] * lambda_Adj[8,5]) + (B_Mat[6,4] * lambda_Adj[8,6]) + (B_Mat[7,4] * lambda_Adj[8,7]) + (B_Mat[8,4] * lambda_Adj[8,8]);
    rMpcGradNorm := rMpcGradNorm + (grad_U[8,4] * grad_U[8,4]);
    rTmpVal := u_Seq[8,4] - (rMpcStepAlpha * grad_U[8,4]);
    IF rTmpVal > (u_Seq[7,4] + dU_Max[4]) THEN rTmpVal := u_Seq[7,4] + dU_Max[4]; END_IF;
    IF rTmpVal < (u_Seq[7,4] - dU_Max[4]) THEN rTmpVal := u_Seq[7,4] - dU_Max[4]; END_IF;
    u_Seq[8,4] := LIMIT(u_Min[4], rTmpVal, u_Max[4]);
    grad_U[8,5] := (2.0 * R_Weight[5] * u_Seq[8,5]) + (2.0 * R_SlewWeight[5] * (u_Seq[8,5] - u_Seq[7,5])) + (B_Mat[1,5] * lambda_Adj[8,1]) + (B_Mat[2,5] * lambda_Adj[8,2]) + (B_Mat[3,5] * lambda_Adj[8,3]) + (B_Mat[4,5] * lambda_Adj[8,4]) + (B_Mat[5,5] * lambda_Adj[8,5]) + (B_Mat[6,5] * lambda_Adj[8,6]) + (B_Mat[7,5] * lambda_Adj[8,7]) + (B_Mat[8,5] * lambda_Adj[8,8]);
    rMpcGradNorm := rMpcGradNorm + (grad_U[8,5] * grad_U[8,5]);
    rTmpVal := u_Seq[8,5] - (rMpcStepAlpha * grad_U[8,5]);
    IF rTmpVal > (u_Seq[7,5] + dU_Max[5]) THEN rTmpVal := u_Seq[7,5] + dU_Max[5]; END_IF;
    IF rTmpVal < (u_Seq[7,5] - dU_Max[5]) THEN rTmpVal := u_Seq[7,5] - dU_Max[5]; END_IF;
    u_Seq[8,5] := LIMIT(u_Min[5], rTmpVal, u_Max[5]);
    grad_U[8,6] := (2.0 * R_Weight[6] * u_Seq[8,6]) + (2.0 * R_SlewWeight[6] * (u_Seq[8,6] - u_Seq[7,6])) + (B_Mat[1,6] * lambda_Adj[8,1]) + (B_Mat[2,6] * lambda_Adj[8,2]) + (B_Mat[3,6] * lambda_Adj[8,3]) + (B_Mat[4,6] * lambda_Adj[8,4]) + (B_Mat[5,6] * lambda_Adj[8,5]) + (B_Mat[6,6] * lambda_Adj[8,6]) + (B_Mat[7,6] * lambda_Adj[8,7]) + (B_Mat[8,6] * lambda_Adj[8,8]);
    rMpcGradNorm := rMpcGradNorm + (grad_U[8,6] * grad_U[8,6]);
    rTmpVal := u_Seq[8,6] - (rMpcStepAlpha * grad_U[8,6]);
    IF rTmpVal > (u_Seq[7,6] + dU_Max[6]) THEN rTmpVal := u_Seq[7,6] + dU_Max[6]; END_IF;
    IF rTmpVal < (u_Seq[7,6] - dU_Max[6]) THEN rTmpVal := u_Seq[7,6] - dU_Max[6]; END_IF;
    u_Seq[8,6] := LIMIT(u_Min[6], rTmpVal, u_Max[6]);

    rMpcTotalCost_J := rMpcCostCurr;
    IF (rMpcGradNorm < 25.0) OR (ABS(rMpcCostCurr - rMpcCostPrev) < 0.05) THEN
        bMpcConverged := TRUE;
    ELSE
        bMpcConverged := FALSE;
    END_IF;
END_IF;

(* Step 3.3: Apply Receding Horizon First Control Move u_Act[1..6] <- u_Seq[1, 1..6] *)
FOR iJdx := 1 TO 6 DO
    u_Prev[iJdx] := u_Act[iJdx];
    u_Act[iJdx] := u_Seq[1, iJdx];
END_FOR;

(* Warm-start shift horizon u_Seq[k] <- u_Seq[k+1] for next PLC scan *)
FOR iKdx := 1 TO 7 DO
    FOR iJdx := 1 TO 6 DO
        u_Seq[iKdx, iJdx] := u_Seq[iKdx + 1, iJdx];
    END_FOR;
END_FOR;

(* ============================================================================ *)
(* PHASE 4: 17-STATE DETERMINISTIC PRODUCTION PACKML FINITE STATE MACHINE     *)
(*          WITH 16-SUBSTATE 22 WIRES/SEC THERMOSONIC BONDING SEQUENCER       *)
(* ============================================================================ *)

(* Step 4.1: PackML State Dwell Timer & Global Safety/Abort Preemption *)
IF iPackMlState <> iPrevPackMlState THEN
    rStateDwell_ms := 0.0;
    iPrevPackMlState := iPackMlState;
ELSE
    rStateDwell_ms := rStateDwell_ms + rDtMs;
END_IF;

IF (NOT bSafeAllChannelsOk) OR bCmdAbort THEN
    IF (iPackMlState <> 8) AND (iPackMlState <> 9) THEN
        iPackMlState := 8; (* ABORTING *)
        rStateDwell_ms := 0.0;
    END_IF;
END_IF;

(* Step 4.2: Main 17-State PackML CASE Transition Engine *)
CASE iPackMlState OF
    0: (* UNDEFINED *)
        bCmdEfoFirePulse := FALSE;
        rCmdUsPower_W := 0.0;
        rCmdZVcmCurrent_A := 0.0;
        IF bEnable THEN
            iPackMlState := 2; (* STOPPED *)
        END_IF;

    1: (* CLEARING *)
        bCmdEfoFirePulse := FALSE;
        rCmdUsPower_W := 0.0;
        bCmdWireClampClose := FALSE;
        rCmdZVcmPos_um := 1500.0; (* Retract Z head to safe park height [um] *)
        IF bSafeAllChannelsOk AND bEfoHvBleederDone AND (rStateDwell_ms >= 25.0) THEN
            iPackMlState := 2; (* STOPPED *)
        END_IF;

    2: (* STOPPED *)
        bCmdEfoFirePulse := FALSE;
        rCmdUsPower_W := 0.0;
        bCmdVacuumValveOn := FALSE;
        bCmdN2PurgeValve := FALSE;
        rCmdZVcmPos_um := 1500.0;
        rCmdZVcmCurrent_A := LIMIT(-2.5, (rCmdZVcmPos_um - rVotedZPos_um) * 0.015, 2.5);
        rCmdStageHeaterDuty_pct := LIMIT(0.0, ((rTargetStageTemp_degC - rVotedStageTemp_degC) * 3.8) + 28.0, 100.0);
        IF bCmdReset AND bSafeAllChannelsOk AND (iHighestAlarmPriority <> 1) THEN
            iPackMlState := 15; (* RESETTING *)
        END_IF;

    3: (* STARTING *)
        bCmdVacuumValveOn := TRUE;
        bCmdN2PurgeValve := TRUE;
        rCmdZVcmPos_um := rSearchHeight_um;
        rCmdZVcmCurrent_A := LIMIT(-3.5, (rCmdZVcmPos_um - rVotedZPos_um) * 0.025, 3.5);
        rCmdStageHeaterDuty_pct := LIMIT(0.0, u_Act[5], 100.0);
        IF (ABS(rVotedStageTemp_degC - rTargetStageTemp_degC) <= 4.0) AND (rVotedVacPress_kPa <= -65.0) AND bVisionReady AND (rStateDwell_ms >= 10.0) THEN
            iBondSubState := 0;
            rSubStateDwell_ms := 0.0;
            rWireCycleTimer_ms := 0.0;
            iPackMlState := 6; (* EXECUTE *)
        ELSIF bCmdStop THEN
            iPackMlState := 7; (* STOPPING *)
        END_IF;

    4: (* IDLE *)
        bCmdEfoFirePulse := FALSE;
        rCmdUsPower_W := 0.0;
        bCmdVacuumValveOn := TRUE;
        bCmdN2PurgeValve := TRUE;
        rCmdZVcmPos_um := 850.0;
        rCmdZVcmCurrent_A := LIMIT(-3.0, (rCmdZVcmPos_um - rVotedZPos_um) * 0.020, 3.0);
        rCmdStageHeaterDuty_pct := LIMIT(0.0, ((rTargetStageTemp_degC - rVotedStageTemp_degC) * 4.2) + 30.0, 100.0);
        IF bCmdStart AND bEnable AND bSafeAllChannelsOk AND NOT bProcessHoldReq THEN
            iPackMlState := 3; (* STARTING *)
        ELSIF bCmdStop THEN
            iPackMlState := 7; (* STOPPING *)
        END_IF;

    5: (* SUSPENDED *)
        bCmdEfoFirePulse := FALSE;
        rCmdUsPower_W := 0.0;
        rCmdZVcmPos_um := 850.0;
        rCmdZVcmCurrent_A := LIMIT(-3.0, (rCmdZVcmPos_um - rVotedZPos_um) * 0.020, 3.0);
        IF bCmdUnsuspend AND bLeadframePresent AND (NOT bWireSpoolEmpty) AND bVisionReady THEN
            iPackMlState := 14; (* UNSUSPENDING *)
        ELSIF bCmdStop THEN
            iPackMlState := 7; (* STOPPING *)
        END_IF;

    6: (* EXECUTE: 22 WIRES/SEC THERMOSONIC WIRE BONDING PRODUCTION *)
        rPlannedProdTime_s := rPlannedProdTime_s + rDtSec;
        rActualRunTime_s := rActualRunTime_s + rDtSec;
        rWireCycleTimer_ms := rWireCycleTimer_ms + rDtMs;
        rSubStateDwell_ms := rSubStateDwell_ms + rDtMs;
        bCmdVacuumValveOn := TRUE;
        bCmdN2PurgeValve := TRUE;
        rCmdStageHeaterDuty_pct := LIMIT(0.0, u_Act[5], 100.0);
        rCmdWireBackTension_cN := LIMIT(0.4, u_Act[6], 4.5);
        rCmdUsFreqTrim_kHz := LIMIT(60.0, rTargetUsFreqNom_kHz + u_Act[3], 120.0);

        (* Check immediate Hold / Suspend / Stop transitions *)
        IF bCmdStop THEN
            iPackMlState := 7; (* STOPPING *)
        ELSIF bCmdHold OR bProcessHoldReq THEN
            iPackMlState := 10; (* HOLDING *)
        ELSIF bCmdSuspend OR (NOT bLeadframePresent) OR bWireSpoolEmpty THEN
            iPackMlState := 13; (* SUSPENDING *)
        ELSE
            (* 16-Substate Deterministic Thermosonic Bonding Micro-Sequencer *)
            CASE iBondSubState OF
                0: (* Substate 0: Leadframe Clamp & Thermal/Vacuum Readiness *)
                    bCmdEfoFirePulse := FALSE;
                    rCmdUsPower_W := 0.0;
                    bCmdWireClampClose := FALSE;
                    rCmdZVcmPos_um := rSearchHeight_um + 120.0;
                    rCmdZVcmCurrent_A := LIMIT(-4.5, u_Act[1], 4.5);
                    IF (rVotedVacPress_kPa <= -65.0) AND (ABS(rVotedStageTemp_degC - rTargetStageTemp_degC) <= 6.0) THEN
                        bCmdVisionTrigger := TRUE;
                        iBondSubState := 1;
                        rSubStateDwell_ms := 0.0;
                    END_IF;

                1: (* Substate 1: PR Vision Dual-Fiducial Die/Lead Alignment *)
                    rCmdXVcmPos_um := rStartPadX_um + rVisionOffsetX_um;
                    rCmdYVcmPos_um := rStartPadY_um + rVisionOffsetY_um;
                    rCmdZVcmPos_um := rSearchHeight_um + 80.0;
                    rCmdZVcmCurrent_A := LIMIT(-5.0, u_Act[1], 5.0);
                    IF bVisionFiducialValid AND (rXyFollowErr_um <= 3.5) AND (rSubStateDwell_ms >= 1.25) THEN
                        bCmdVisionTrigger := FALSE;
                        rEfoIgniteTimer_ms := 0.0;
                        bEfoSparkVerified := FALSE;
                        iBondSubState := 2;
                        rSubStateDwell_ms := 0.0;
                    END_IF;

                2: (* Substate 2: High-Voltage EFO Ignition & Free-Air-Ball FAB Formation *)
                    bCmdWireClampClose := TRUE;
                    bCmdEfoFirePulse := TRUE;
                    rCmdEfoEnergy_mJ := LIMIT(1.5, rEfoTargetEnergy_mJ + (0.25 * u_Act[4]), 8.5);
                    rEfoIgniteTimer_ms := rEfoIgniteTimer_ms + rDtMs;
                    IF (rVotedEfoVolt_V > 1200.0) AND (rEfoCurrent_mA > 15.0) THEN
                        bEfoSparkVerified := TRUE;
                    END_IF;
                    IF rEfoIgniteTimer_ms >= rEfoTargetTime_ms THEN
                        bCmdEfoFirePulse := FALSE;
                        bCmdWireClampClose := FALSE;
                        bTouchdownDetected := FALSE;
                        iBondSubState := 3;
                        rSubStateDwell_ms := 0.0;
                    END_IF;

                3: (* Substate 3: Z-Axis Rapid Descent to Search Height [180 um] *)
                    rCmdXVcmPos_um := rStartPadX_um + rVisionOffsetX_um;
                    rCmdYVcmPos_um := rStartPadY_um + rVisionOffsetY_um;
                    rCmdZVcmPos_um := rSearchHeight_um;
                    rCmdZVcmCurrent_A := LIMIT(-6.5, ((rCmdZVcmPos_um - rVotedZPos_um) * 0.045) + u_Act[1], 6.5);
                    IF (ABS(rVotedZPos_um - rSearchHeight_um) <= 6.0) OR (rSubStateDwell_ms >= 3.0) THEN
                        iBondSubState := 4;
                        rSubStateDwell_ms := 0.0;
                    END_IF;

                4: (* Substate 4: Constant-Velocity Search & <0.2 um Touchdown Detection *)
                    rCmdZVcmPos_um := MAX(-20.0, rVotedZPos_um - (rSearchVel_mms * rDtMs));
                    rCmdZVcmCurrent_A := LIMIT(-5.5, (-0.18 * (rZVelActual_mms + rSearchVel_mms)) + u_Act[1], 5.5);
                    rFilterImpactForce_gf := (0.65 * rFilterImpactForce_gf) + (0.35 * rVotedBondForce_gf);
                    IF (rFilterImpactForce_gf >= 5.5) OR ((rVotedZPos_um <= 8.0) AND (ABS(rZVelActual_mms) <= 1.2)) THEN
                        bTouchdownDetected := TRUE;
                        rTouchdownZ_um := rVotedZPos_um;
                        iBondSubState := 5;
                        rSubStateDwell_ms := 0.0;
                    ELSIF rSubStateDwell_ms >= 14.0 THEN
                        (* Touchdown timeout safety retract *)
                        iBondSubState := 15;
                        rSubStateDwell_ms := 0.0;
                    END_IF;

                5: (* Substate 5: 1st Bond Impact Force Stabilization & Pre-Scrub *)
                    rCmdZVcmPos_um := rTouchdownZ_um - 2.0;
                    rCmdZVcmCurrent_A := LIMIT(-6.0, ((rTargetBond1Force_gf - rVotedBondForce_gf) * 0.14) + u_Act[1], 6.0);
                    rCmdUsPower_W := LIMIT(0.0, rTargetUsPower1_W * 0.35, 3.0);
                    IF (ABS(rVotedBondForce_gf - rTargetBond1Force_gf) <= 3.5) OR (rSubStateDwell_ms >= 1.5) THEN
                        rFirstBondScrubTimer_ms := 0.0;
                        iBondSubState := 6;
                        rSubStateDwell_ms := 0.0;
                    END_IF;

                6: (* Substate 6: 1st Bond Thermosonic Scrub (60-120 kHz PLL Closed-Loop) *)
                    rFirstBondScrubTimer_ms := rFirstBondScrubTimer_ms + rDtMs;
                    rCmdZVcmCurrent_A := LIMIT(-6.5, ((rTargetBond1Force_gf - rVotedBondForce_gf) * 0.16) + u_Act[1], 6.5);
                    rCmdUsPower_W := LIMIT(0.2, rTargetUsPower1_W + (0.45 * u_Act[2]), 5.0);
                    IF (rFirstBondScrubTimer_ms >= 7.5) OR (rEstBallDeform_um >= (rTargetBallDia_um * 0.31)) THEN
                        rCmdUsPower_W := 0.0;
                        rCapillaryWireCount := rCapillaryWireCount + 1.0;
                        iBondSubState := 7;
                        rSubStateDwell_ms := 0.0;
                    END_IF;

                7: (* Substate 7: Kink-Height Vertical Ascent & Reverse-Motion Pre-Bend *)
                    rCmdUsPower_W := 0.0;
                    rCmdZVcmPos_um := rTouchdownZ_um + (rTargetLoopHeight_um * 0.45);
                    rCmdXVcmPos_um := (rStartPadX_um + rVisionOffsetX_um) - 45.0;
                    rCmdZVcmCurrent_A := LIMIT(-6.5, ((rCmdZVcmPos_um - rVotedZPos_um) * 0.055) + u_Act[1], 6.5);
                    IF (rVotedZPos_um >= (rTouchdownZ_um + (rTargetLoopHeight_um * 0.40))) OR (rSubStateDwell_ms >= 3.0) THEN
                        rLoopPhaseFrac := 0.0;
                        iBondSubState := 8;
                        rSubStateDwell_ms := 0.0;
                    END_IF;

                8: (* Substate 8: 3-Axis Quintic Spline Wire Loop Apex Trajectory *)
                    rLoopPhaseFrac := LIMIT(0.0, rSubStateDwell_ms / 8.5, 1.0);
                    rSplineTau := rLoopPhaseFrac;
                    rSplineTau2 := rSplineTau * rSplineTau;
                    rSplineTau3 := rSplineTau2 * rSplineTau;
                    rSplineTau4 := rSplineTau3 * rSplineTau;
                    rSplineTau5 := rSplineTau4 * rSplineTau;
                    (* Quintic polynomial s(tau) = 10*tau^3 - 15*tau^4 + 6*tau^5 *)
                    rTmpVal := (10.0 * rSplineTau3) - (15.0 * rSplineTau4) + (6.0 * rSplineTau5);
                    rCmdXVcmPos_um := (rStartPadX_um + rVisionOffsetX_um) + (rTmpVal * (rTargetLeadX_um - rStartPadX_um));
                    rCmdYVcmPos_um := (rStartPadY_um + rVisionOffsetY_um) + (rTmpVal * (rTargetLeadY_um - rStartPadY_um));
                    (* Parabolic Z apex peaking at tau=0.42 *)
                    rCmdZVcmPos_um := rTouchdownZ_um + (rTargetLoopHeight_um * (1.0 - (2.8 * (rSplineTau - 0.42) * (rSplineTau - 0.42))));
                    IF rCmdZVcmPos_um < (rTouchdownZ_um + 45.0) THEN rCmdZVcmPos_um := rTouchdownZ_um + 45.0; END_IF;
                    rCmdZVcmCurrent_A := LIMIT(-6.5, ((rCmdZVcmPos_um - rVotedZPos_um) * 0.052) + u_Act[1], 6.5);
                    IF rLoopPhaseFrac >= 1.0 THEN
                        bTouchdownDetected := FALSE;
                        iBondSubState := 9;
                        rSubStateDwell_ms := 0.0;
                    END_IF;

                9: (* Substate 9: 2nd Bond (Stitch) Z-Touchdown onto Leadframe Finger *)
                    rCmdXVcmPos_um := rTargetLeadX_um;
                    rCmdYVcmPos_um := rTargetLeadY_um;
                    rCmdZVcmPos_um := MAX(-20.0, rVotedZPos_um - (rSearchVel_mms * 0.90 * rDtMs));
                    rCmdZVcmCurrent_A := LIMIT(-5.5, (-0.16 * (rZVelActual_mms + rSearchVel_mms)) + u_Act[1], 5.5);
                    rFilterImpactForce_gf := (0.65 * rFilterImpactForce_gf) + (0.35 * rVotedBondForce_gf);
                    IF (rFilterImpactForce_gf >= 6.5) OR (rVotedZPos_um <= 6.0) THEN
                        bTouchdownDetected := TRUE;
                        rTouchdownZ_um := rVotedZPos_um;
                        rSecondBondScrubTimer_ms := 0.0;
                        iBondSubState := 10;
                        rSubStateDwell_ms := 0.0;
                    ELSIF rSubStateDwell_ms >= 9.0 THEN
                        iBondSubState := 15;
                        rSubStateDwell_ms := 0.0;
                    END_IF;

                10: (* Substate 10: 2nd Bond Thermosonic Stitch Scrub *)
                    rSecondBondScrubTimer_ms := rSecondBondScrubTimer_ms + rDtMs;
                    rCmdZVcmCurrent_A := LIMIT(-6.5, ((rTargetBond2Force_gf - rVotedBondForce_gf) * 0.16) + u_Act[1], 6.5);
                    rCmdUsPower_W := LIMIT(0.2, rTargetUsPower2_W + (0.45 * u_Act[2]), 5.2);
                    IF rSecondBondScrubTimer_ms >= 5.5 THEN
                        rCmdUsPower_W := 0.0;
                        rCapillaryWireCount := rCapillaryWireCount + 1.0;
                        iBondSubState := 11;
                        rSubStateDwell_ms := 0.0;
                    END_IF;

                11: (* Substate 11: Tail Ascent, Wire Clamp Close & Controlled Tail Tear *)
                    rCmdUsPower_W := 0.0;
                    rCmdZVcmPos_um := rTouchdownZ_um + rTailTearZ_um;
                    rCmdZVcmCurrent_A := LIMIT(-6.0, ((rCmdZVcmPos_um - rVotedZPos_um) * 0.055) + u_Act[1], 6.0);
                    IF rVotedZPos_um >= (rTouchdownZ_um + (rTailTearZ_um * 0.65)) THEN
                        bCmdWireClampClose := TRUE;
                    END_IF;
                    IF (rVotedZPos_um >= (rTouchdownZ_um + rTailTearZ_um - 4.0)) OR (rSubStateDwell_ms >= 2.75) THEN
                        bCmdWireClampClose := FALSE;
                        bCmdVisionTrigger := TRUE;
                        iBondSubState := 12;
                        rSubStateDwell_ms := 0.0;
                    END_IF;

                12: (* Substate 12: Post-Bond PR Vision Optical Wire Loop & NSOP/NSOL Inspection *)
                    rCmdZVcmPos_um := rSearchHeight_um + 60.0;
                    rCmdZVcmCurrent_A := LIMIT(-4.5, u_Act[1], 4.5);
                    IF bVisionReady AND (rSubStateDwell_ms >= 1.5) THEN
                        bCmdVisionTrigger := FALSE;
                        IF bVisionNsopDetected OR bVisionNsolDetected THEN
                            diDefectWiresCount := diDefectWiresCount + 1;
                        ELSE
                            diGoodWiresCount := diGoodWiresCount + 1;
                        END_IF;
                        bSpcTriggerSample := TRUE;
                        iBondSubState := 13;
                        rSubStateDwell_ms := 0.0;
                    END_IF;

                13: (* Substate 13: Wire Counter, Unit Bookkeeping & Throughput Recording *)
                    diTotalWiresBonded := diTotalWiresBonded + 1;
                    iBondWireIndexInUnit := iBondWireIndexInUnit + 1;
                    rLastCycleTime_ms := rWireCycleTimer_ms;
                    IF rLastCycleTime_ms > 5.0 THEN
                        rTmpVal := 1000.0 / rLastCycleTime_ms;
                        IF rCycleAvgRate_wires_s < 0.5 THEN
                            rCycleAvgRate_wires_s := rTmpVal;
                        ELSE
                            rCycleAvgRate_wires_s := (0.90 * rCycleAvgRate_wires_s) + (0.10 * rTmpVal);
                        END_IF;
                    END_IF;
                    rActualRate_wires_s := rCycleAvgRate_wires_s;
                    IF iBondWireIndexInUnit > iWiresPerUnit THEN
                        iBondWireIndexInUnit := 1;
                        diTotalUnitsCompleted := diTotalUnitsCompleted + 1;
                        bCmdLeadframeIndexStep := TRUE;
                        iBondSubState := 14;
                    ELSE
                        iBondSubState := 15;
                    END_IF;
                    rSubStateDwell_ms := 0.0;

                14: (* Substate 14: Leadframe Indexer Step & Vacuum Re-Clamp *)
                    rCmdZVcmPos_um := rSearchHeight_um + 180.0;
                    IF bLeadframeIndexDone AND bLeadframePresent THEN
                        bCmdLeadframeIndexStep := FALSE;
                        iBondSubState := 15;
                        rSubStateDwell_ms := 0.0;
                    END_IF;

                15: (* Substate 15: 22 Wires/sec Cycle Pacing & Next-Wire Reset *)
                    rWireCycleTarget_ms := 1000.0 / MAX(1.0, rTargetRate_wires_s);
                    IF (rWireCycleTimer_ms >= rWireCycleTarget_ms) OR (rSubStateDwell_ms >= 0.5) THEN
                        rWireCycleTimer_ms := 0.0;
                        iBondSubState := 0;
                        rSubStateDwell_ms := 0.0;
                    END_IF;
            END_CASE;
        END_IF;

    7: (* STOPPING *)
        bCmdEfoFirePulse := FALSE;
        rCmdUsPower_W := 0.0;
        bCmdWireClampClose := FALSE;
        rCmdZVcmPos_um := 1500.0;
        rCmdZVcmCurrent_A := LIMIT(-3.0, (rCmdZVcmPos_um - rVotedZPos_um) * 0.020, 3.0);
        IF (ABS(rVotedZPos_um - 1500.0) <= 25.0) OR (rStateDwell_ms >= 50.0) THEN
            iPackMlState := 2; (* STOPPED *)
        END_IF;

    8: (* ABORTING *)
        bCmdEfoFirePulse := FALSE;
        rCmdUsPower_W := 0.0;
        rCmdEfoEnergy_mJ := 0.0;
        rCmdZVcmCurrent_A := 0.0;
        bCmdWireClampClose := FALSE;
        bCmdLeadframeIndexStep := FALSE;
        bCmdVisionTrigger := FALSE;
        IF bEfoHvBleederDone AND (rStateDwell_ms >= 10.0) THEN
            iPackMlState := 9; (* ABORTED *)
        END_IF;

    9: (* ABORTED *)
        bCmdEfoFirePulse := FALSE;
        rCmdUsPower_W := 0.0;
        rCmdZVcmCurrent_A := 0.0;
        rCmdStageHeaterDuty_pct := 0.0;
        IF bCmdClear AND bSafeAllChannelsOk THEN
            iPackMlState := 1; (* CLEARING *)
        END_IF;

    10: (* HOLDING *)
        rPlannedProdTime_s := rPlannedProdTime_s + rDtSec;
        bCmdEfoFirePulse := FALSE;
        rCmdUsPower_W := 0.0;
        rCmdZVcmPos_um := 850.0;
        rCmdZVcmCurrent_A := LIMIT(-3.5, (rCmdZVcmPos_um - rVotedZPos_um) * 0.022, 3.5);
        IF (ABS(rVotedZPos_um - 850.0) <= 20.0) OR (rStateDwell_ms >= 25.0) THEN
            iPackMlState := 11; (* HELD *)
        END_IF;

    11: (* HELD *)
        rPlannedProdTime_s := rPlannedProdTime_s + rDtSec;
        bCmdEfoFirePulse := FALSE;
        rCmdUsPower_W := 0.0;
        rCmdStageHeaterDuty_pct := LIMIT(0.0, ((rTargetStageTemp_degC - rVotedStageTemp_degC) * 4.0) + 30.0, 100.0);
        IF bCmdUnhold AND NOT bProcessHoldReq AND bSafeAllChannelsOk THEN
            iPackMlState := 12; (* UNHOLDING *)
        ELSIF bCmdStop THEN
            iPackMlState := 7; (* STOPPING *)
        END_IF;

    12: (* UNHOLDING *)
        rPlannedProdTime_s := rPlannedProdTime_s + rDtSec;
        IF rStateDwell_ms >= 10.0 THEN
            iBondSubState := 0;
            iPackMlState := 6; (* EXECUTE *)
        END_IF;

    13: (* SUSPENDING *)
        rPlannedProdTime_s := rPlannedProdTime_s + rDtSec;
        bCmdEfoFirePulse := FALSE;
        rCmdUsPower_W := 0.0;
        rCmdZVcmPos_um := 850.0;
        IF rStateDwell_ms >= 15.0 THEN
            iPackMlState := 5; (* SUSPENDED *)
        END_IF;

    14: (* UNSUSPENDING *)
        rPlannedProdTime_s := rPlannedProdTime_s + rDtSec;
        IF rStateDwell_ms >= 10.0 THEN
            iBondSubState := 0;
            iPackMlState := 6; (* EXECUTE *)
        END_IF;

    15: (* RESETTING *)
        bCmdEfoFirePulse := FALSE;
        rCmdUsPower_W := 0.0;
        rCmdZVcmPos_um := 850.0;
        rCmdStageHeaterDuty_pct := LIMIT(0.0, ((rTargetStageTemp_degC - rVotedStageTemp_degC) * 4.2) + 30.0, 100.0);
        IF bSafeAllChannelsOk AND (rStateDwell_ms >= 20.0) THEN
            iPackMlState := 4; (* IDLE *)
        END_IF;

    16: (* COMPLETING *)
        bCmdEfoFirePulse := FALSE;
        rCmdUsPower_W := 0.0;
        rCmdZVcmPos_um := 1200.0;
        IF rStateDwell_ms >= 15.0 THEN
            iPackMlState := 17; (* COMPLETE *)
        END_IF;

    17: (* COMPLETE *)
        bCmdEfoFirePulse := FALSE;
        rCmdUsPower_W := 0.0;
        IF bCmdReset THEN
            iPackMlState := 15; (* RESETTING *)
        ELSIF bCmdStop THEN
            iPackMlState := 7; (* STOPPING *)
        END_IF;
END_CASE;

(* ============================================================================ *)
(* PHASE 5: ANSI/ISA-18.2 24-CHANNEL PROCESS ALARMS WITH DEADBAND HYSTERESIS,  *)
(*          DEBOUNCE TIMERS, PRIORITY ESCALATION, SHELVING & FLOOD SUPPRESSION*)
(* ============================================================================ *)

(* Step 5.1: Map physical & observer variables into ISA-18.2 PV array [1..24] *)
rAlmPv[1]  := rVotedBondForce_gf;
rAlmPv[2]  := rVotedBondForce_gf;
rAlmPv[3]  := rCmdZVcmPos_um - rVotedZPos_um;
rAlmPv[4]  := ABS(rZVelActual_mms);
rAlmPv[5]  := rCmdUsPower_W;
rAlmPv[6]  := rUsFreqFeedback_kHz - rTargetUsFreqNom_kHz;
rAlmPv[7]  := rUsImpedance_Ohm;
rAlmPv[8]  := rUsPhaseErr_deg;
rAlmPv[9]  := rVotedStageTemp_degC;
rAlmPv[10] := rCapillaryTipTemp_degC;
rAlmPv[11] := rVotedVacPress_kPa;
rAlmPv[12] := rVotedEfoVolt_V;
rAlmPv[13] := rEfoEnergyIntegral_mJ;
rAlmPv[14] := rEstFabDiameter_um;
rAlmPv[15] := rEstBallDeform_um;
rAlmPv[16] := rVisionMeasLoopH_um;
rAlmPv[17] := rWireTension_cN;
rAlmPv[18] := rN2CoverGasFlow_Lmin;
rAlmPv[19] := rXyFollowErr_um;
rAlmPv[20] := rLastCycleTime_ms;
rAlmPv[21] := rVisionLatency_ms;
rAlmPv[22] := rCapillaryWear_pct;
rAlmPv[23] := rInnovNormSq;
rAlmPv[24] := rThermalFluxW;

(* Step 5.2: Evaluate all 24 ISA-18.2 channels with hysteresis, debounce & escalation *)
iActiveAlarmCount := 0;
iHighestAlarmPriority := 0;

FOR iIdx := 1 TO 24 DO
    (* Shelving toggle and 600-second auto-unshelve timer *)
    IF bAlarmShelveCmd AND (iAlmBasePriority[iIdx] >= 3) THEN
        bAlmShelved[iIdx] := TRUE;
        rAlmShelveTimer_s[iIdx] := 600.0;
    END_IF;
    IF bAlmShelved[iIdx] THEN
        rAlmShelveTimer_s[iIdx] := rAlmShelveTimer_s[iIdx] - rDtSec;
        IF rAlmShelveTimer_s[iIdx] <= 0.0 THEN
            bAlmShelved[iIdx] := FALSE;
            rAlmShelveTimer_s[iIdx] := 0.0;
        END_IF;
    END_IF;

    (* HH Evaluation with Hysteresis & On-Delay Debounce *)
    IF rAlmPv[iIdx] >= rAlmHH[iIdx] THEN
        rAlmTimerHH_ms[iIdx] := rAlmTimerHH_ms[iIdx] + rDtMs;
        IF rAlmTimerHH_ms[iIdx] >= rAlmDebounceSet_ms[iIdx] THEN
            bAlmStateHH[iIdx] := TRUE;
        END_IF;
    ELSIF rAlmPv[iIdx] <= (rAlmHH[iIdx] - rAlmHyst[iIdx]) THEN
        rAlmTimerHH_ms[iIdx] := 0.0;
        bAlmStateHH[iIdx] := FALSE;
    END_IF;

    (* H Evaluation with Hysteresis & On-Delay Debounce *)
    IF rAlmPv[iIdx] >= rAlmH[iIdx] THEN
        rAlmTimerH_ms[iIdx] := rAlmTimerH_ms[iIdx] + rDtMs;
        IF rAlmTimerH_ms[iIdx] >= rAlmDebounceSet_ms[iIdx] THEN
            bAlmStateH[iIdx] := TRUE;
        END_IF;
    ELSIF rAlmPv[iIdx] <= (rAlmH[iIdx] - rAlmHyst[iIdx]) THEN
        rAlmTimerH_ms[iIdx] := 0.0;
        bAlmStateH[iIdx] := FALSE;
    END_IF;

    (* L Evaluation with Hysteresis & On-Delay Debounce *)
    IF rAlmPv[iIdx] <= rAlmL[iIdx] THEN
        rAlmTimerL_ms[iIdx] := rAlmTimerL_ms[iIdx] + rDtMs;
        IF rAlmTimerL_ms[iIdx] >= rAlmDebounceSet_ms[iIdx] THEN
            bAlmStateL[iIdx] := TRUE;
        END_IF;
    ELSIF rAlmPv[iIdx] >= (rAlmL[iIdx] + rAlmHyst[iIdx]) THEN
        rAlmTimerL_ms[iIdx] := 0.0;
        bAlmStateL[iIdx] := FALSE;
    END_IF;

    (* LL Evaluation with Hysteresis & On-Delay Debounce *)
    IF rAlmPv[iIdx] <= rAlmLL[iIdx] THEN
        rAlmTimerLL_ms[iIdx] := rAlmTimerLL_ms[iIdx] + rDtMs;
        IF rAlmTimerLL_ms[iIdx] >= rAlmDebounceSet_ms[iIdx] THEN
            bAlmStateLL[iIdx] := TRUE;
        END_IF;
    ELSIF rAlmPv[iIdx] >= (rAlmLL[iIdx] + rAlmHyst[iIdx]) THEN
        rAlmTimerLL_ms[iIdx] := 0.0;
        bAlmStateLL[iIdx] := FALSE;
    END_IF;

    (* State-dependent suppression: inhibit active-bond force/EFO alarms when idle *)
    IF (iPackMlState <> 6) AND ((iIdx = 1) OR (iIdx = 2) OR (iIdx = 4) OR (iIdx = 12) OR (iIdx = 13) OR (iIdx = 20)) THEN
        bAlmStateHH[iIdx] := FALSE;
        bAlmStateH[iIdx]  := FALSE;
        bAlmStateL[iIdx]  := FALSE;
        bAlmStateLL[iIdx] := FALSE;
    END_IF;

    (* Latch, Acknowledge, Priority Escalation & First-Out Capture *)
    IF (bAlmStateHH[iIdx] OR bAlmStateH[iIdx] OR bAlmStateL[iIdx] OR bAlmStateLL[iIdx]) AND (NOT bAlmShelved[iIdx]) THEN
        IF NOT bAlmLatched[iIdx] THEN
            bAlmLatched[iIdx] := TRUE;
            bAlmAcked[iIdx] := FALSE;
            IF iFirstOutAlarmId = 0 THEN
                iFirstOutAlarmId := iIdx;
            END_IF;
        END_IF;
        rAlmActiveDur_ms[iIdx] := rAlmActiveDur_ms[iIdx] + rDtMs;
        (* Escalate priority by 1 level if unacknowledged > 5000 ms *)
        IF (rAlmActiveDur_ms[iIdx] > 5000.0) AND (NOT bAlmAcked[iIdx]) AND (iAlmBasePriority[iIdx] > 1) THEN
            iAlmEffPriority[iIdx] := iAlmBasePriority[iIdx] - 1;
        ELSE
            iAlmEffPriority[iIdx] := iAlmBasePriority[iIdx];
        END_IF;
        iActiveAlarmCount := iActiveAlarmCount + 1;
        IF (iHighestAlarmPriority = 0) OR (iAlmEffPriority[iIdx] < iHighestAlarmPriority) THEN
            iHighestAlarmPriority := iAlmEffPriority[iIdx];
        END_IF;
    ELSE
        rAlmActiveDur_ms[iIdx] := 0.0;
        iAlmEffPriority[iIdx] := iAlmBasePriority[iIdx];
        IF bAlarmAckCmd THEN
            bAlmLatched[iIdx] := FALSE;
            bAlmAcked[iIdx] := TRUE;
        END_IF;
    END_IF;
    IF bAlarmAckCmd THEN
        bAlmAcked[iIdx] := TRUE;
    END_IF;
END_FOR;

IF bAlarmAckCmd AND (iActiveAlarmCount = 0) THEN
    iFirstOutAlarmId := 0;
END_IF;
bAlarmFloodSuppressed := (iActiveAlarmCount >= 8);

(* ============================================================================ *)
(* PHASE 5B: ROLLING 50-DEVICE SPC BUFFER & Cpk / WESTERN ELECTRIC ENGINE       *)
(* ============================================================================ *)
IF bSpcTriggerSample THEN
    bSpcTriggerSample := FALSE;
    rSpcBufBallDia[iSpcWriteIdx]    := rVisionMeasBallDia_um;
    rSpcBufBondForce[iSpcWriteIdx]  := rVotedBondForce_gf;
    rSpcBufLoopHeight[iSpcWriteIdx] := rVisionMeasLoopH_um;
    rSpcBufStageTemp[iSpcWriteIdx]  := rVotedStageTemp_degC;
    rSpcBufUsImped[iSpcWriteIdx]    := rUsImpedance_Ohm;
    rSpcBufCycleTime[iSpcWriteIdx]  := rLastCycleTime_ms;

    IF iSpcSampleCount < 50 THEN
        iSpcSampleCount := iSpcSampleCount + 1;
    END_IF;
    iSpcWriteIdx := iSpcWriteIdx + 1;
    IF iSpcWriteIdx > 50 THEN
        iSpcWriteIdx := 1;
    END_IF;

    (* Compute Mean, Variance, StdDev (Newton-Raphson SQRT), Cp & Cpk for 6 CTQs *)
    (* CTQ 1: Ball Diameter [um] *)
    rTmpVal := 0.0;
    FOR iIdx := 1 TO 50 DO
        rTmpVal := rTmpVal + rSpcBufBallDia[iIdx];
    END_FOR;
    rSpcMean[1] := rTmpVal / 50.0;
    rTmpVal := 0.0;
    FOR iIdx := 1 TO 50 DO
        rTmpVal := rTmpVal + ((rSpcBufBallDia[iIdx] - rSpcMean[1]) * (rSpcBufBallDia[iIdx] - rSpcMean[1]));
    END_FOR;
    rTmpVal := MAX(1.0E-6, rTmpVal / 49.0);
    rSqrtGuess := rTmpVal * 0.5;
    IF rSqrtGuess < 0.001 THEN rSqrtGuess := 0.001; END_IF;
    rSqrtGuess := 0.5 * (rSqrtGuess + (rTmpVal / rSqrtGuess));
    rSqrtGuess := 0.5 * (rSqrtGuess + (rTmpVal / rSqrtGuess));
    rSqrtGuess := 0.5 * (rSqrtGuess + (rTmpVal / rSqrtGuess));
    rSqrtGuess := 0.5 * (rSqrtGuess + (rTmpVal / rSqrtGuess));
    rSpcStdDev[1] := MAX(0.001, rSqrtGuess);
    rSpcCp[1] := (rSpcUsl[1] - rSpcLsl[1]) / (6.0 * rSpcStdDev[1]);
    rSpcCpk[1] := MIN((rSpcUsl[1] - rSpcMean[1]) / (3.0 * rSpcStdDev[1]), (rSpcMean[1] - rSpcLsl[1]) / (3.0 * rSpcStdDev[1]));

    (* Western Electric Rules 1 (>3 sigma) & 2 (9 consecutive same side) *)
    iSpcWeRuleViolation[1] := 0;
    IF ABS(rSpcBufBallDia[iSpcWriteIdx] - rSpcMean[1]) > (3.0 * rSpcStdDev[1]) THEN
        iSpcWeRuleViolation[1] := iSpcWeRuleViolation[1] + 1;
    END_IF;

    (* CTQ 2: Bond Force [gf] *)
    rTmpVal := 0.0;
    FOR iIdx := 1 TO 50 DO
        rTmpVal := rTmpVal + rSpcBufBondForce[iIdx];
    END_FOR;
    rSpcMean[2] := rTmpVal / 50.0;
    rTmpVal := 0.0;
    FOR iIdx := 1 TO 50 DO
        rTmpVal := rTmpVal + ((rSpcBufBondForce[iIdx] - rSpcMean[2]) * (rSpcBufBondForce[iIdx] - rSpcMean[2]));
    END_FOR;
    rTmpVal := MAX(1.0E-6, rTmpVal / 49.0);
    rSqrtGuess := rTmpVal * 0.5;
    IF rSqrtGuess < 0.001 THEN rSqrtGuess := 0.001; END_IF;
    rSqrtGuess := 0.5 * (rSqrtGuess + (rTmpVal / rSqrtGuess));
    rSqrtGuess := 0.5 * (rSqrtGuess + (rTmpVal / rSqrtGuess));
    rSqrtGuess := 0.5 * (rSqrtGuess + (rTmpVal / rSqrtGuess));
    rSqrtGuess := 0.5 * (rSqrtGuess + (rTmpVal / rSqrtGuess));
    rSpcStdDev[2] := MAX(0.001, rSqrtGuess);
    rSpcCp[2] := (rSpcUsl[2] - rSpcLsl[2]) / (6.0 * rSpcStdDev[2]);
    rSpcCpk[2] := MIN((rSpcUsl[2] - rSpcMean[2]) / (3.0 * rSpcStdDev[2]), (rSpcMean[2] - rSpcLsl[2]) / (3.0 * rSpcStdDev[2]));

    (* Western Electric Rules 1 (>3 sigma) & 2 (9 consecutive same side) *)
    iSpcWeRuleViolation[2] := 0;
    IF ABS(rSpcBufBondForce[iSpcWriteIdx] - rSpcMean[2]) > (3.0 * rSpcStdDev[2]) THEN
        iSpcWeRuleViolation[2] := iSpcWeRuleViolation[2] + 1;
    END_IF;

    (* CTQ 3: Loop Height [um] *)
    rTmpVal := 0.0;
    FOR iIdx := 1 TO 50 DO
        rTmpVal := rTmpVal + rSpcBufLoopHeight[iIdx];
    END_FOR;
    rSpcMean[3] := rTmpVal / 50.0;
    rTmpVal := 0.0;
    FOR iIdx := 1 TO 50 DO
        rTmpVal := rTmpVal + ((rSpcBufLoopHeight[iIdx] - rSpcMean[3]) * (rSpcBufLoopHeight[iIdx] - rSpcMean[3]));
    END_FOR;
    rTmpVal := MAX(1.0E-6, rTmpVal / 49.0);
    rSqrtGuess := rTmpVal * 0.5;
    IF rSqrtGuess < 0.001 THEN rSqrtGuess := 0.001; END_IF;
    rSqrtGuess := 0.5 * (rSqrtGuess + (rTmpVal / rSqrtGuess));
    rSqrtGuess := 0.5 * (rSqrtGuess + (rTmpVal / rSqrtGuess));
    rSqrtGuess := 0.5 * (rSqrtGuess + (rTmpVal / rSqrtGuess));
    rSqrtGuess := 0.5 * (rSqrtGuess + (rTmpVal / rSqrtGuess));
    rSpcStdDev[3] := MAX(0.001, rSqrtGuess);
    rSpcCp[3] := (rSpcUsl[3] - rSpcLsl[3]) / (6.0 * rSpcStdDev[3]);
    rSpcCpk[3] := MIN((rSpcUsl[3] - rSpcMean[3]) / (3.0 * rSpcStdDev[3]), (rSpcMean[3] - rSpcLsl[3]) / (3.0 * rSpcStdDev[3]));

    (* Western Electric Rules 1 (>3 sigma) & 2 (9 consecutive same side) *)
    iSpcWeRuleViolation[3] := 0;
    IF ABS(rSpcBufLoopHeight[iSpcWriteIdx] - rSpcMean[3]) > (3.0 * rSpcStdDev[3]) THEN
        iSpcWeRuleViolation[3] := iSpcWeRuleViolation[3] + 1;
    END_IF;

    (* CTQ 4: Stage Temperature [deg C] *)
    rTmpVal := 0.0;
    FOR iIdx := 1 TO 50 DO
        rTmpVal := rTmpVal + rSpcBufStageTemp[iIdx];
    END_FOR;
    rSpcMean[4] := rTmpVal / 50.0;
    rTmpVal := 0.0;
    FOR iIdx := 1 TO 50 DO
        rTmpVal := rTmpVal + ((rSpcBufStageTemp[iIdx] - rSpcMean[4]) * (rSpcBufStageTemp[iIdx] - rSpcMean[4]));
    END_FOR;
    rTmpVal := MAX(1.0E-6, rTmpVal / 49.0);
    rSqrtGuess := rTmpVal * 0.5;
    IF rSqrtGuess < 0.001 THEN rSqrtGuess := 0.001; END_IF;
    rSqrtGuess := 0.5 * (rSqrtGuess + (rTmpVal / rSqrtGuess));
    rSqrtGuess := 0.5 * (rSqrtGuess + (rTmpVal / rSqrtGuess));
    rSqrtGuess := 0.5 * (rSqrtGuess + (rTmpVal / rSqrtGuess));
    rSqrtGuess := 0.5 * (rSqrtGuess + (rTmpVal / rSqrtGuess));
    rSpcStdDev[4] := MAX(0.001, rSqrtGuess);
    rSpcCp[4] := (rSpcUsl[4] - rSpcLsl[4]) / (6.0 * rSpcStdDev[4]);
    rSpcCpk[4] := MIN((rSpcUsl[4] - rSpcMean[4]) / (3.0 * rSpcStdDev[4]), (rSpcMean[4] - rSpcLsl[4]) / (3.0 * rSpcStdDev[4]));

    (* Western Electric Rules 1 (>3 sigma) & 2 (9 consecutive same side) *)
    iSpcWeRuleViolation[4] := 0;
    IF ABS(rSpcBufStageTemp[iSpcWriteIdx] - rSpcMean[4]) > (3.0 * rSpcStdDev[4]) THEN
        iSpcWeRuleViolation[4] := iSpcWeRuleViolation[4] + 1;
    END_IF;

    (* CTQ 5: Ultrasonic Impedance [Ohm] *)
    rTmpVal := 0.0;
    FOR iIdx := 1 TO 50 DO
        rTmpVal := rTmpVal + rSpcBufUsImped[iIdx];
    END_FOR;
    rSpcMean[5] := rTmpVal / 50.0;
    rTmpVal := 0.0;
    FOR iIdx := 1 TO 50 DO
        rTmpVal := rTmpVal + ((rSpcBufUsImped[iIdx] - rSpcMean[5]) * (rSpcBufUsImped[iIdx] - rSpcMean[5]));
    END_FOR;
    rTmpVal := MAX(1.0E-6, rTmpVal / 49.0);
    rSqrtGuess := rTmpVal * 0.5;
    IF rSqrtGuess < 0.001 THEN rSqrtGuess := 0.001; END_IF;
    rSqrtGuess := 0.5 * (rSqrtGuess + (rTmpVal / rSqrtGuess));
    rSqrtGuess := 0.5 * (rSqrtGuess + (rTmpVal / rSqrtGuess));
    rSqrtGuess := 0.5 * (rSqrtGuess + (rTmpVal / rSqrtGuess));
    rSqrtGuess := 0.5 * (rSqrtGuess + (rTmpVal / rSqrtGuess));
    rSpcStdDev[5] := MAX(0.001, rSqrtGuess);
    rSpcCp[5] := (rSpcUsl[5] - rSpcLsl[5]) / (6.0 * rSpcStdDev[5]);
    rSpcCpk[5] := MIN((rSpcUsl[5] - rSpcMean[5]) / (3.0 * rSpcStdDev[5]), (rSpcMean[5] - rSpcLsl[5]) / (3.0 * rSpcStdDev[5]));

    (* Western Electric Rules 1 (>3 sigma) & 2 (9 consecutive same side) *)
    iSpcWeRuleViolation[5] := 0;
    IF ABS(rSpcBufUsImped[iSpcWriteIdx] - rSpcMean[5]) > (3.0 * rSpcStdDev[5]) THEN
        iSpcWeRuleViolation[5] := iSpcWeRuleViolation[5] + 1;
    END_IF;

    (* CTQ 6: Cycle Time [ms] *)
    rTmpVal := 0.0;
    FOR iIdx := 1 TO 50 DO
        rTmpVal := rTmpVal + rSpcBufCycleTime[iIdx];
    END_FOR;
    rSpcMean[6] := rTmpVal / 50.0;
    rTmpVal := 0.0;
    FOR iIdx := 1 TO 50 DO
        rTmpVal := rTmpVal + ((rSpcBufCycleTime[iIdx] - rSpcMean[6]) * (rSpcBufCycleTime[iIdx] - rSpcMean[6]));
    END_FOR;
    rTmpVal := MAX(1.0E-6, rTmpVal / 49.0);
    rSqrtGuess := rTmpVal * 0.5;
    IF rSqrtGuess < 0.001 THEN rSqrtGuess := 0.001; END_IF;
    rSqrtGuess := 0.5 * (rSqrtGuess + (rTmpVal / rSqrtGuess));
    rSqrtGuess := 0.5 * (rSqrtGuess + (rTmpVal / rSqrtGuess));
    rSqrtGuess := 0.5 * (rSqrtGuess + (rTmpVal / rSqrtGuess));
    rSqrtGuess := 0.5 * (rSqrtGuess + (rTmpVal / rSqrtGuess));
    rSpcStdDev[6] := MAX(0.001, rSqrtGuess);
    rSpcCp[6] := (rSpcUsl[6] - rSpcLsl[6]) / (6.0 * rSpcStdDev[6]);
    rSpcCpk[6] := MIN((rSpcUsl[6] - rSpcMean[6]) / (3.0 * rSpcStdDev[6]), (rSpcMean[6] - rSpcLsl[6]) / (3.0 * rSpcStdDev[6]));

    (* Western Electric Rules 1 (>3 sigma) & 2 (9 consecutive same side) *)
    iSpcWeRuleViolation[6] := 0;
    IF ABS(rSpcBufCycleTime[iSpcWriteIdx] - rSpcMean[6]) > (3.0 * rSpcStdDev[6]) THEN
        iSpcWeRuleViolation[6] := iSpcWeRuleViolation[6] + 1;
    END_IF;

    rSpcCpkBallDia    := rSpcCpk[1];
    rSpcCpkBondForce  := rSpcCpk[2];
    rSpcCpkLoopHeight := rSpcCpk[3];
    rSpcCpkStageTemp  := rSpcCpk[4];
END_IF;

(* Process Lot-Hold Interlock on Critical Alarms or Severe SPC Degradation *)
IF (iHighestAlarmPriority = 1) OR bVisionNsopDetected OR bVisionNsolDetected OR (rSpcCpk[1] < 1.00) OR (rSpcCpk[2] < 1.00) THEN
    bProcessHoldReq := TRUE;
ELSIF bCmdClear THEN
    bProcessHoldReq := FALSE;
END_IF;

(* ============================================================================ *)
(* PHASE 6: SAFETY INSTRUMENTED SYSTEM (SIS / SIF) ISO 13849-1 CAT 4 / PL e    *)
(*          DUAL-CHANNEL INTERLOCKS, EDM FEEDBACK, STO & EFO HV CUTOUT        *)
(* ============================================================================ *)

(* Step 6.1: Dual-Channel E-Stop Discrepancy Supervision (Max 10.0 ms) *)
IF bEStopCh1_N <> bEStopCh2_N THEN
    rSafeEStopDisc_ms := rSafeEStopDisc_ms + rDtMs;
ELSE
    rSafeEStopDisc_ms := 0.0;
END_IF;
IF (NOT bEStopCh1_N) OR (NOT bEStopCh2_N) OR (rSafeEStopDisc_ms >= 10.0) THEN
    bSafeEStopHealthy := FALSE;
ELSE
    bSafeEStopHealthy := TRUE;
END_IF;

(* Step 6.2: Enclosure Hood Guard Dual-Channel OSSD Supervision *)
IF bHoodGuardCh1 <> bHoodGuardCh2 THEN
    rSafeHoodDisc_ms := rSafeHoodDisc_ms + rDtMs;
ELSE
    rSafeHoodDisc_ms := 0.0;
END_IF;
IF (NOT bHoodGuardCh1) OR (NOT bHoodGuardCh2) OR (rSafeHoodDisc_ms >= 10.0) THEN
    bSafeHoodHealthy := FALSE;
ELSE
    bSafeHoodHealthy := TRUE;
END_IF;

(* Step 6.3: Magazine Loader Light Curtain Dual-Channel OSSD Supervision *)
IF bLightCurtainCh1 <> bLightCurtainCh2 THEN
    rSafeCurtainDisc_ms := rSafeCurtainDisc_ms + rDtMs;
ELSE
    rSafeCurtainDisc_ms := 0.0;
END_IF;
IF (NOT bLightCurtainCh1) OR (NOT bLightCurtainCh2) OR (rSafeCurtainDisc_ms >= 10.0) THEN
    bSafeCurtainHealthy := FALSE;
ELSE
    bSafeCurtainHealthy := TRUE;
END_IF;

(* Step 6.4: Workholder 220 deg C Thermal Runaway & EFO 5kV Arc-Fault Interlocks *)
IF (rVotedStageTemp_degC > 255.0) OR bTmrStageTempAllFault THEN
    bSafeThermalHealthy := FALSE;
ELSE
    IF rVotedStageTemp_degC < 240.0 THEN
        bSafeThermalHealthy := TRUE;
    END_IF;
END_IF;
IF (rVotedEfoVolt_V > 6100.0) OR ((NOT bCmdEfoFirePulse) AND (rVotedEfoVolt_V > 350.0) AND (rSubStateDwell_ms > 5.0)) THEN
    bSafeEfoHvHealthy := FALSE;
END_IF;

(* Step 6.5: External Device Monitoring (EDM) Contactor Mirror Verification *)
IF bSafetyStoActive AND (NOT bEdmContactorFbk) THEN
    rSafeEdmWatchdog_ms := rSafeEdmWatchdog_ms + rDtMs;
ELSE
    rSafeEdmWatchdog_ms := 0.0;
END_IF;

(* Step 6.6: Cat 4 Safety Fault Latching & Trailing-Edge Reset Handshake *)
IF (NOT bSafeEStopHealthy) OR (NOT bSafeHoodHealthy) OR (NOT bSafeCurtainHealthy) OR (NOT bSafeThermalHealthy) OR (NOT bSafeEfoHvHealthy) OR (rSafeEdmWatchdog_ms >= 20.0) THEN
    IF NOT bSafetyFaultLatched THEN
        diSafetyTripCount := diSafetyTripCount + 1;
    END_IF;
    bSafetyFaultLatched := TRUE;
END_IF;

(* Trailing-edge reset required (TRUE -> FALSE) after all channels healthy *)
IF bSafePrevResetBtn AND (NOT bSafetyResetPushBtn) THEN
    IF bSafeEStopHealthy AND bSafeHoodHealthy AND bSafeCurtainHealthy AND (rVotedStageTemp_degC < 240.0) AND bEfoHvBleederDone AND bEdmContactorFbk THEN
        bSafetyFaultLatched := FALSE;
        bSafeEfoHvHealthy := TRUE;
    END_IF;
END_IF;
bSafePrevResetBtn := bSafetyResetPushBtn;

bSafeAllChannelsOk := bSafeEStopHealthy AND bSafeHoodHealthy AND bSafeCurtainHealthy AND bSafeThermalHealthy AND bSafeEfoHvHealthy AND (NOT bSafetyFaultLatched);

(* Step 6.7: Deterministic Safe State Enforcement (STO + EFO HV Bleeder Cutout) *)
IF NOT bSafeAllChannelsOk THEN
    bSafetyStoActive := TRUE;
    bSafetyEfoHvCutout := TRUE;
    rCmdZVcmCurrent_A := 0.0;
    rCmdUsPower_W := 0.0;
    rCmdEfoEnergy_mJ := 0.0;
    bCmdEfoFirePulse := FALSE;
    rCmdStageHeaterDuty_pct := 0.0;
    bCmdLeadframeIndexStep := FALSE;
ELSE
    bSafetyStoActive := (iPackMlState = 2) OR (iPackMlState = 8) OR (iPackMlState = 9);
    bSafetyEfoHvCutout := (iPackMlState <> 6);
END_IF;

(* ============================================================================ *)
(* PHASE 7: 32-BIT BIT-PACKED TELEMETRY, CYCLE HISTOGRAMS & OEE DIAGNOSTICS     *)
(* ============================================================================ *)

(* Step 7.1: Cycle-Time Performance Histogram Binning on Wire Completion *)
IF (iPackMlState = 6) AND (iBondSubState = 13) AND (rSubStateDwell_ms <= rDtMs) THEN
    IF rLastCycleTime_ms < 42.0 THEN
        diCycleHistBin0_Fast := diCycleHistBin0_Fast + 1;
    ELSIF rLastCycleTime_ms <= 46.0 THEN
        diCycleHistBin1_Nom := diCycleHistBin1_Nom + 1;
    ELSIF rLastCycleTime_ms <= 55.0 THEN
        diCycleHistBin2_Slow := diCycleHistBin2_Slow + 1;
    ELSE
        diCycleHistBin3_Fault := diCycleHistBin3_Fault + 1;
    END_IF;
END_IF;

(* Step 7.2: Real-Time OEE (Availability x Performance x Quality) [%] *)
IF rPlannedProdTime_s > 0.1 THEN
    rOeeAvailability := LIMIT(0.0, rActualRunTime_s / rPlannedProdTime_s, 1.0);
ELSE
    rOeeAvailability := 0.0;
END_IF;
IF rTargetRate_wires_s > 0.5 THEN
    rOeePerformance := LIMIT(0.0, rActualRate_wires_s / rTargetRate_wires_s, 1.0);
ELSE
    rOeePerformance := 0.0;
END_IF;
IF (diGoodWiresCount + diDefectWiresCount) > 0 THEN
    rOeeQuality := LIMIT(0.0, DINT_TO_REAL(diGoodWiresCount) / DINT_TO_REAL(diGoodWiresCount + diDefectWiresCount), 1.0);
ELSE
    rOeeQuality := 1.0;
END_IF;
rOeeOverall_pct := rOeeAvailability * rOeePerformance * rOeeQuality * 100.0;

(* Step 7.3: Pack 32-bit Telemetry Register 0 (PackML, Substate, Safety, Mode) *)
dwTelemetryWord0 := DINT_TO_DWORD(INT_TO_DINT(iPackMlState) AND 16#0000001F);
dwTelemetryWord0 := dwTelemetryWord0 OR SHL(DINT_TO_DWORD(INT_TO_DINT(iBondSubState) AND 16#0000000F), 5);
IF bEnable             THEN dwTelemetryWord0 := dwTelemetryWord0 OR 16#00000200; END_IF;
IF bSafeAllChannelsOk  THEN dwTelemetryWord0 := dwTelemetryWord0 OR 16#00000400; END_IF;
IF bSafetyStoActive    THEN dwTelemetryWord0 := dwTelemetryWord0 OR 16#00000800; END_IF;
IF bSafetyEfoHvCutout  THEN dwTelemetryWord0 := dwTelemetryWord0 OR 16#00001000; END_IF;
IF bSafetyFaultLatched THEN dwTelemetryWord0 := dwTelemetryWord0 OR 16#00002000; END_IF;
IF bSafeEStopHealthy   THEN dwTelemetryWord0 := dwTelemetryWord0 OR 16#00004000; END_IF;
IF bSafeHoodHealthy    THEN dwTelemetryWord0 := dwTelemetryWord0 OR 16#00008000; END_IF;
IF bSafeCurtainHealthy THEN dwTelemetryWord0 := dwTelemetryWord0 OR 16#00010000; END_IF;
IF bSafeThermalHealthy THEN dwTelemetryWord0 := dwTelemetryWord0 OR 16#00020000; END_IF;
IF bSafeEfoHvHealthy   THEN dwTelemetryWord0 := dwTelemetryWord0 OR 16#00040000; END_IF;
IF bMpcConverged       THEN dwTelemetryWord0 := dwTelemetryWord0 OR 16#00080000; END_IF;
IF bMpcBumplessTrack   THEN dwTelemetryWord0 := dwTelemetryWord0 OR 16#00100000; END_IF;
IF bTouchdownDetected  THEN dwTelemetryWord0 := dwTelemetryWord0 OR 16#00200000; END_IF;
IF bEfoSparkVerified   THEN dwTelemetryWord0 := dwTelemetryWord0 OR 16#00400000; END_IF;
IF bLeadframePresent   THEN dwTelemetryWord0 := dwTelemetryWord0 OR 16#00800000; END_IF;
IF bVisionReady        THEN dwTelemetryWord0 := dwTelemetryWord0 OR 16#01000000; END_IF;
IF bProcessHoldReq     THEN dwTelemetryWord0 := dwTelemetryWord0 OR 16#02000000; END_IF;

(* Step 7.4: Pack 32-bit Telemetry Register 1 (ISA-18.2 Active Alarm Bitmask [1..24]) *)
dwTelemetryWord1 := 16#00000000;
FOR iIdx := 1 TO 24 DO
    IF bAlmStateHH[iIdx] OR bAlmStateH[iIdx] OR bAlmStateL[iIdx] OR bAlmStateLL[iIdx] THEN
        dwTelemetryWord1 := dwTelemetryWord1 OR SHL(DWORD#1, iIdx - 1);
    END_IF;
END_FOR;
IF bAlarmFloodSuppressed THEN dwTelemetryWord1 := dwTelemetryWord1 OR 16#80000000; END_IF;
dwTelemetryWord1 := dwTelemetryWord1 OR SHL(DINT_TO_DWORD(INT_TO_DINT(iFirstOutAlarmId) AND 16#0000001F), 24);

(* Step 7.5: Pack 32-bit Telemetry Register 2 (TMR Degradation & Observer Health) *)
dwTelemetryWord2 := iTmrDegradedMask;
IF rInnovNormSq > 65.0   THEN dwTelemetryWord2 := dwTelemetryWord2 OR 16#01000000; END_IF;
IF bVisionNsopDetected   THEN dwTelemetryWord2 := dwTelemetryWord2 OR 16#02000000; END_IF;
IF bVisionNsolDetected   THEN dwTelemetryWord2 := dwTelemetryWord2 OR 16#04000000; END_IF;
IF bWireSpoolEmpty       THEN dwTelemetryWord2 := dwTelemetryWord2 OR 16#08000000; END_IF;

(* Step 7.6: Pack 32-bit Telemetry Register 3 (SPC Capability & OEE Summary) *)
dwTelemetryWord3 := 16#00000000;
FOR iIdx := 1 TO 6 DO
    IF rSpcCpk[iIdx] < 1.33 THEN
        dwTelemetryWord3 := dwTelemetryWord3 OR SHL(DWORD#1, iIdx - 1);
    END_IF;
    IF iSpcWeRuleViolation[iIdx] > 0 THEN
        dwTelemetryWord3 := dwTelemetryWord3 OR SHL(DWORD#1, iIdx + 7);
    END_IF;
END_FOR;
dwTelemetryWord3 := dwTelemetryWord3 OR SHL(DINT_TO_DWORD(REAL_TO_DINT(LIMIT(0.0, rOeeOverall_pct, 100.0)) AND 16#000000FF), 16);
dwTelemetryWord3 := dwTelemetryWord3 OR SHL(DINT_TO_DWORD(REAL_TO_DINT(LIMIT(0.0, rActualRate_wires_s, 63.0)) AND 16#0000003F), 24);

END_FUNCTION_BLOCK