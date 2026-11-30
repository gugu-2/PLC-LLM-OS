"""
p1_vars.py
Generates FUNCTION_BLOCK header, VAR_INPUT, VAR_OUTPUT, and VAR declarations
for FB_Electronics_WireBonder_Thermosonic_22WiresPerSec.
"""

def generate_p1_vars() -> str:
    lines = []
    a = lines.append

    a("FUNCTION_BLOCK FB_Electronics_WireBonder_Thermosonic_22WiresPerSec")
    a("(* ============================================================================ *)")
    a("(* CYBER-PHYSICAL CONTROL ARCHITECTURE: ULTRA-HIGH-SPEED THERMOSONIC GOLD WIRE  *)")
    a("(* BALL BONDER - 22 WIRES/SEC (45.45 ms NOMINAL CYCLE TIME)                    *)")
    a("(* DOMAIN: Electronics & Semiconductor Backend Micro-Packaging Automation       *)")
    a("(* SUBSYSTEMS:                                                                *)")
    a("(*   1. 60-120 kHz Ultrasonic Transducer Piezo Driver & PLL Resonance Tracker  *)")
    a("(*   2. High-Voltage Electronic Flame-Off (EFO) Free-Air-Ball (FAB) Generator *)")
    a("(*   3. 3-Axis Voice-Coil Motor (VCM) Bond Head (< 0.2 um Z-Landing Res.)     *)")
    a("(*   4. Real-Time Piezo Bond Force & Micro-Ball Deformation Observer          *)")
    a("(*   5. Heated Vacuum Leadframe Indexer Workholder (220.0 deg C Nominal)      *)")
    a("(*   6. PR Vision Optical Wire Loop Trajectory & NSOP/NSOL Inspection         *)")
    a("(*   7. 2oo3 TMR Sensor Voting, 8x8 State-Space, N=8 MPC, 17-State PackML,    *)")
    a("(*      ANSI/ISA-18.2 Alarms, ISO 13849-1 Cat 4 PL e Safety, 50-Dev SPC Cpk   *)")
    a("(* ============================================================================ *)")
    a("")

    # -------------------------------------------------------------------------
    # VAR_INPUT
    # -------------------------------------------------------------------------
    a("VAR_INPUT")
    a("    (* --- System Clock, Scan Timing & Operator Commands --- *)")
    a("    bEnable                  : BOOL := FALSE;          (* Master PLC function block enable flag [-] *)")
    a("    rDtMs                    : REAL := 0.250;          (* Deterministic real-time task scan period [ms] *)")
    a("    bCmdStart                : BOOL := FALSE;          (* PackML operator cycle start command [-] *)")
    a("    bCmdStop                 : BOOL := FALSE;          (* PackML controlled cycle stop command [-] *)")
    a("    bCmdHold                 : BOOL := FALSE;          (* PackML operator hold command [-] *)")
    a("    bCmdUnhold               : BOOL := FALSE;          (* PackML operator unhold resume command [-] *)")
    a("    bCmdSuspend              : BOOL := FALSE;          (* PackML process suspend command [-] *)")
    a("    bCmdUnsuspend            : BOOL := FALSE;          (* PackML process unsuspend command [-] *)")
    a("    bCmdAbort                : BOOL := FALSE;          (* PackML immediate abort command [-] *)")
    a("    bCmdClear                : BOOL := FALSE;          (* PackML fault clear command [-] *)")
    a("    bCmdReset                : BOOL := FALSE;          (* PackML reset to IDLE command [-] *)")
    a("    bManualModeReq           : BOOL := FALSE;          (* Manual maintenance mode request for bumpless transfer [-] *)")
    a("    rManualZForceCmdGf       : REAL := 0.0;            (* Manual Z-axis bond force override setpoint [gf] *)")
    a("    rManualUsPowerW          : REAL := 0.0;            (* Manual ultrasonic transducer power setpoint [W] *)")
    a("")
    a("    (* --- TMR Triad 1: Piezo Bond Force Load Cell Channels [gf] & [cN] --- *)")
    a("    rBondForceChA_gf         : REAL := 0.0;            (* Piezo bond force sensor Channel A [gf] *)")
    a("    rBondForceChB_gf         : REAL := 0.0;            (* Piezo bond force sensor Channel B [gf] *)")
    a("    rBondForceChC_gf         : REAL := 0.0;            (* Piezo bond force sensor Channel C [gf] *)")
    a("")
    a("    (* --- TMR Triad 2: Z-Axis VCM Optical Linear Encoder Channels [um] (< 0.2 um res) --- *)")
    a("    rZPosChA_um              : REAL := 0.0;            (* Z-axis VCM optical encoder Channel A [um] *)")
    a("    rZPosChB_um              : REAL := 0.0;            (* Z-axis VCM optical encoder Channel B [um] *)")
    a("    rZPosChC_um              : REAL := 0.0;            (* Z-axis VCM optical encoder Channel C [um] *)")
    a("")
    a("    (* --- TMR Triad 3: Ultrasonic Transducer Piezo Current Channels [mA] --- *)")
    a("    rUsCurrChA_mA            : REAL := 0.0;            (* Ultrasonic piezo current sense Channel A [mA] *)")
    a("    rUsCurrChB_mA            : REAL := 0.0;            (* Ultrasonic piezo current sense Channel B [mA] *)")
    a("    rUsCurrChC_mA            : REAL := 0.0;            (* Ultrasonic piezo current sense Channel C [mA] *)")
    a("")
    a("    (* --- TMR Triad 4: Heated Leadframe Workholder Stage Temperature [deg C] --- *)")
    a("    rStageTempChA_degC       : REAL := 220.0;          (* Heated workholder thermocouple Channel A [deg C] *)")
    a("    rStageTempChB_degC       : REAL := 220.0;          (* Heated workholder thermocouple Channel B [deg C] *)")
    a("    rStageTempChC_degC       : REAL := 220.0;          (* Heated workholder thermocouple Channel C [deg C] *)")
    a("")
    a("    (* --- TMR Triad 5: Leadframe Vacuum Workholder Clamp Pressure [kPa] --- *)")
    a("    rVacPressChA_kPa         : REAL := -85.0;          (* Vacuum workholder manifold transducer Channel A [kPa] *)")
    a("    rVacPressChB_kPa         : REAL := -85.0;          (* Vacuum workholder manifold transducer Channel B [kPa] *)")
    a("    rVacPressChC_kPa         : REAL := -85.0;          (* Vacuum workholder manifold transducer Channel C [kPa] *)")
    a("")
    a("    (* --- TMR Triad 6: High-Voltage EFO Spark Gap Discharge Voltage [V] --- *)")
    a("    rEfoVoltChA_V            : REAL := 0.0;            (* EFO HV electrode voltage sense Channel A [V] *)")
    a("    rEfoVoltChB_V            : REAL := 0.0;            (* EFO HV electrode voltage sense Channel B [V] *)")
    a("    rEfoVoltChC_V            : REAL := 0.0;            (* EFO HV electrode voltage sense Channel C [V] *)")
    a("")
    a("    (* --- Secondary Physical Process & Motion Sensors --- *)")
    a("    rXPosActual_um           : REAL := 0.0;            (* X-axis linear VCM stage position feedback [um] *)")
    a("    rYPosActual_um           : REAL := 0.0;            (* Y-axis linear VCM stage position feedback [um] *)")
    a("    rZVelActual_mms          : REAL := 0.0;            (* Z-axis VCM differentiated velocity feedback [mm/s] *)")
    a("    rUsFreqFeedback_kHz      : REAL := 96.0;           (* Ultrasonic horn PLL resonance frequency [kHz] *)")
    a("    rUsPhaseErr_deg          : REAL := 0.0;            (* Ultrasonic voltage-to-current phase angle [deg] *)")
    a("    rUsImpedance_Ohm         : REAL := 24.5;           (* Ultrasonic transducer dynamic impedance [Ohm] *)")
    a("    rEfoCurrent_mA           : REAL := 0.0;            (* EFO spark discharge plasma current [mA] *)")
    a("    rWireTension_cN          : REAL := 1.8;            (* Gold wire air-bearing back-tension sensor [cN] *)")
    a("    rCapillaryTipTemp_degC   : REAL := 165.0;          (* Ceramic capillary tip proximity pyrometer [deg C] *)")
    a("    rN2CoverGasFlow_Lmin     : REAL := 0.65;           (* Forming/N2 cover gas mass flow at EFO wand [L/min] *)")
    a("")
    a("    (* --- Process Recipe & Setpoint Inputs --- *)")
    a("    rTargetRate_wires_s      : REAL := 22.0;           (* Target bonding throughput rate [wires/s] *)")
    a("    rTargetStageTemp_degC    : REAL := 220.0;          (* Workholder stage thermal setpoint [deg C] *)")
    a("    rTargetBallDia_um        : REAL := 38.0;           (* Target Free-Air-Ball (FAB) diameter [um] *)")
    a("    rTargetBond1Force_gf     : REAL := 28.0;           (* 1st Ball Bond target compressive force [gf] *)")
    a("    rTargetBond2Force_gf     : REAL := 34.0;           (* 2nd Stitch Bond target compressive force [gf] *)")
    a("    rTargetUsFreqNom_kHz     : REAL := 96.0;           (* Nominal ultrasonic transducer frequency [kHz] *)")
    a("    rTargetUsPower1_W        : REAL := 1.85;           (* 1st Bond ultrasonic scrub power target [W] *)")
    a("    rTargetUsPower2_W        : REAL := 2.25;           (* 2nd Bond ultrasonic scrub power target [W] *)")
    a("    rTargetLoopHeight_um     : REAL := 145.0;          (* Target wire loop apex height above die pad [um] *)")
    a("    rTargetWireSpan_um       : REAL := 1850.0;         (* Target pad-to-lead horizontal wire span [um] *)")
    a("    rSearchHeight_um         : REAL := 180.0;          (* Z-axis rapid-to-search transition height [um] *)")
    a("    rSearchVel_mms           : REAL := 12.5;           (* Controlled Z-axis touchdown search velocity [mm/s] *)")
    a("    rGoldWireDia_um          : REAL := 20.0;           (* Au 4N bonding wire diameter [um] *)")
    a("    rEfoTargetEnergy_mJ      : REAL := 4.20;           (* Target EFO discharge pulse energy [mJ] *)")
    a("    rEfoTargetTime_ms        : REAL := 0.85;           (* Target EFO HV spark duration [ms] *)")
    a("")
    a("    (* --- PR Vision Optical Inspection & Leadframe Indexer Feedback --- *)")
    a("    bVisionReady             : BOOL := TRUE;           (* PR Vision DSP processor ready status [-] *)")
    a("    bVisionFiducialValid     : BOOL := TRUE;           (* PR Vision die/lead dual-fiducial lock valid [-] *)")
    a("    rVisionOffsetX_um        : REAL := 0.0;            (* PR Vision die pad registration X offset [um] *)")
    a("    rVisionOffsetY_um        : REAL := 0.0;            (* PR Vision die pad registration Y offset [um] *)")
    a("    rVisionThetaErr_mdeg     : REAL := 0.0;            (* PR Vision rotational skew error [mdeg] *)")
    a("    rVisionMeasBallDia_um    : REAL := 38.0;           (* PR Vision post-bond squashed ball diameter [um] *)")
    a("    rVisionMeasLoopH_um      : REAL := 145.0;          (* PR Vision confocal optical loop apex height [um] *)")
    a("    bVisionNsopDetected      : BOOL := FALSE;          (* PR Vision Non-Stick On Pad defect flag [-] *)")
    a("    bVisionNsolDetected      : BOOL := FALSE;          (* PR Vision Non-Stick On Lead defect flag [-] *)")
    a("    bLeadframePresent        : BOOL := TRUE;           (* Optical strip presence sensor on workholder [-] *)")
    a("    bLeadframeIndexDone      : BOOL := TRUE;           (* Precision servo indexer step-complete flag [-] *)")
    a("    bWireSpoolEmpty          : BOOL := FALSE;          (* Optical wire spool depletion sensor [-] *)")
    a("    bWireClampOpenFbk        : BOOL := TRUE;           (* Piezo wire clamp open state feedback [-] *)")
    a("    iActiveUnitIndex         : DINT := 1;              (* Current leadframe die unit index [-] *)")
    a("    iWiresPerUnit            : DINT := 64;             (* Wire count per semiconductor package unit [-] *)")
    a("")
    a("    (* --- ISO 13849-1 Category 4 / PL e Dual-Channel Safety Hardware Inputs --- *)")
    a("    bEStopCh1_N              : BOOL := TRUE;           (* Dual-channel E-Stop contact 1 (TRUE = healthy) [-] *)")
    a("    bEStopCh2_N              : BOOL := TRUE;           (* Dual-channel E-Stop contact 2 (TRUE = healthy) [-] *)")
    a("    bHoodGuardCh1            : BOOL := TRUE;           (* Enclosure interlock OSSD channel 1 (TRUE = closed) [-] *)")
    a("    bHoodGuardCh2            : BOOL := TRUE;           (* Enclosure interlock OSSD channel 2 (TRUE = closed) [-] *)")
    a("    bLightCurtainCh1         : BOOL := TRUE;           (* Magazine loader light curtain OSSD1 (TRUE = clear) [-] *)")
    a("    bLightCurtainCh2         : BOOL := TRUE;           (* Magazine loader light curtain OSSD2 (TRUE = clear) [-] *)")
    a("    bEdmContactorFbk         : BOOL := TRUE;           (* External Device Monitoring mirror contact [-] *)")
    a("    bEfoHvBleederDone        : BOOL := TRUE;           (* EFO 5kV capacitor bank bleeder verification [-] *)")
    a("    bSafetyResetPushBtn      : BOOL := FALSE;          (* Hardware dual-edge safety reset pushbutton [-] *)")
    a("    bAlarmAckCmd             : BOOL := FALSE;          (* Operator ISA-18.2 alarm acknowledge pulse [-] *)")
    a("    bAlarmShelveCmd          : BOOL := FALSE;          (* Supervisor alarm shelving toggle request [-] *)")
    a("END_VAR")
    a("")

    # -------------------------------------------------------------------------
    # VAR_OUTPUT
    # -------------------------------------------------------------------------
    a("VAR_OUTPUT")
    a("    (* --- Real-Time Actuator Commands --- *)")
    a("    rCmdZVcmCurrent_A        : REAL := 0.0;            (* Z-axis VCM amplifier current command [A] *)")
    a("    rCmdZVcmPos_um           : REAL := 180.0;          (* Z-axis VCM target trajectory position [um] *)")
    a("    rCmdXVcmPos_um           : REAL := 0.0;            (* X-axis VCM target trajectory position [um] *)")
    a("    rCmdYVcmPos_um           : REAL := 0.0;            (* Y-axis VCM target trajectory position [um] *)")
    a("    rCmdUsPower_W            : REAL := 0.0;            (* Ultrasonic transducer piezo power command [W] *)")
    a("    rCmdUsFreqTrim_kHz       : REAL := 96.0;           (* Ultrasonic PLL synthesizer frequency command [kHz] *)")
    a("    rCmdEfoEnergy_mJ         : REAL := 0.0;            (* EFO HV discharge pulse energy command [mJ] *)")
    a("    bCmdEfoFirePulse         : BOOL := FALSE;          (* EFO high-voltage trigger gate output [-] *)")
    a("    rCmdStageHeaterDuty_pct  : REAL := 0.0;            (* Heated workholder SSR duty cycle command [%] *)")
    a("    rCmdWireBackTension_cN   : REAL := 1.8;            (* Air-bearing wire tensioner command [cN] *)")
    a("    bCmdWireClampClose       : BOOL := FALSE;          (* Piezo wire clamp actuation command [-] *)")
    a("    bCmdVacuumValveOn        : BOOL := FALSE;          (* Leadframe workholder vacuum solenoid valve [-] *)")
    a("    bCmdLeadframeIndexStep   : BOOL := FALSE;          (* Leadframe servo indexer step trigger [-] *)")
    a("    bCmdVisionTrigger        : BOOL := FALSE;          (* PR Vision optical inspection strobe trigger [-] *)")
    a("    bCmdN2PurgeValve         : BOOL := FALSE;          (* Forming/N2 cover gas purge solenoid [-] *)")
    a("")
    a("    (* --- 2oo3 TMR Voted Process Values & Health Diagnostics --- *)")
    a("    rVotedBondForce_gf       : REAL := 0.0;            (* 2oo3 voted piezo bond force [gf] *)")
    a("    rVotedBondForce_cN       : REAL := 0.0;            (* 2oo3 voted piezo bond force [cN] *)")
    a("    rVotedZPos_um            : REAL := 0.0;            (* 2oo3 voted Z-axis bond head position [um] *)")
    a("    rVotedUsCurr_mA          : REAL := 0.0;            (* 2oo3 voted ultrasonic transducer current [mA] *)")
    a("    rVotedStageTemp_degC     : REAL := 220.0;          (* 2oo3 voted workholder stage temperature [deg C] *)")
    a("    rVotedVacPress_kPa       : REAL := -85.0;          (* 2oo3 voted vacuum clamp pressure [kPa] *)")
    a("    rVotedEfoVolt_V          : REAL := 0.0;            (* 2oo3 voted EFO spark electrode voltage [V] *)")
    a("    iTmrDegradedMask         : DWORD := 16#00000000;   (* Bit-packed TMR degraded/faulted channel mask [-] *)")
    a("")
    a("    (* --- State-Space Observer & MPC Status --- *)")
    a("    rEstBallDeform_um        : REAL := 0.0;            (* Estimated micro-ball elastoplastic squash [um] *)")
    a("    rEstHornAmplitude_nm     : REAL := 0.0;            (* Estimated ultrasonic horn tip amplitude [nm] *)")
    a("    rEstFabDiameter_um       : REAL := 38.0;           (* Estimated Free-Air-Ball diameter [um] *)")
    a("    rEstInterfaceTemp_degC   : REAL := 220.0;          (* Estimated thermosonic pad interface temp [deg C] *)")
    a("    rMpcTotalCost_J          : REAL := 0.0;            (* Receding-horizon MPC quadratic cost function J [-] *)")
    a("    bMpcConverged            : BOOL := FALSE;          (* MPC projected gradient descent convergence [-] *)")
    a("    rActualRate_wires_s      : REAL := 0.0;            (* Measured rolling bonding throughput [wires/s] *)")
    a("    rLastCycleTime_ms        : REAL := 0.0;            (* Last completed wire bond cycle duration [ms] *)")
    a("")
    a("    (* --- PackML FSM, ISA-18.2 Alarms, Safety & SPC Outputs --- *)")
    a("    iPackMlState             : INT := 2;               (* Current 17-state PackML FSM code [-] *)")
    a("    iBondSubState            : INT := 0;               (* Current thermosonic bond micro-cycle step [-] *)")
    a("    bSafetyStoActive         : BOOL := TRUE;           (* Safe Torque Off (STO) active status [-] *)")
    a("    bSafetyEfoHvCutout       : BOOL := TRUE;           (* EFO 5kV HV safety contactor cutout active [-] *)")
    a("    bSafetyFaultLatched      : BOOL := FALSE;          (* Cat 4 / PL e dual-channel fault latched [-] *)")
    a("    iActiveAlarmCount        : INT := 0;               (* Total active ISA-18.2 process alarms [-] *)")
    a("    iHighestAlarmPriority    : INT := 0;               (* Highest active alarm priority (1=Crit..4=Diag) [-] *)")
    a("    bProcessHoldReq          : BOOL := FALSE;          (* Automated SPC or ISA-18.2 lot-hold trigger [-] *)")
    a("    rSpcCpkBallDia           : REAL := 1.67;           (* Rolling 50-device Cpk for Ball Diameter [-] *)")
    a("    rSpcCpkBondForce         : REAL := 1.67;           (* Rolling 50-device Cpk for Bond Force [-] *)")
    a("    rSpcCpkLoopHeight        : REAL := 1.67;           (* Rolling 50-device Cpk for Loop Height [-] *)")
    a("    rSpcCpkStageTemp         : REAL := 1.67;           (* Rolling 50-device Cpk for Workholder Temp [-] *)")
    a("    dwTelemetryWord0         : DWORD := 16#00000000;   (* 32-bit Status, PackML & Safety telemetry reg 0 [-] *)")
    a("    dwTelemetryWord1         : DWORD := 16#00000000;   (* 32-bit ISA-18.2 Process Alarm telemetry reg 1 [-] *)")
    a("    dwTelemetryWord2         : DWORD := 16#00000000;   (* 32-bit TMR & Observer Diagnostic reg 2 [-] *)")
    a("    dwTelemetryWord3         : DWORD := 16#00000000;   (* 32-bit SPC Cpk & OEE Quality reg 3 [-] *)")
    a("    diTotalWiresBonded       : DINT := 0;              (* Cumulative bonded gold wires counter [wires] *)")
    a("    diTotalUnitsCompleted    : DINT := 0;              (* Cumulative bonded semiconductor units [units] *)")
    a("    rOeeOverall_pct          : REAL := 0.0;            (* Overall Equipment Effectiveness (OEE) [%] *)")
    a("END_VAR")
    a("")

    # -------------------------------------------------------------------------
    # VAR (Internal State, Matrices, TMR, MPC, FSM, Alarms, SPC, Safety)
    # -------------------------------------------------------------------------
    a("VAR")
    a("    (* === INITIALIZATION & SCAN BOOKKEEPING === *)")
    a("    bInitialized             : BOOL := FALSE;          (* First-scan matrix initialization flag [-] *)")
    a("    rDtSec                   : REAL := 0.00025;        (* Scan period converted to seconds [s] *)")
    a("    diScanCounter            : DINT := 0;              (* Monotonic PLC execution scan counter [-] *)")
    a("    rUptimeSec               : REAL := 0.0;            (* Total powered runtime accumulator [s] *)")
    a("    rCapillaryWireCount      : REAL := 0.0;            (* Capillary life touchdown usage counter [bonds] *)")
    a("    rCapillaryMaxBonds       : REAL := 750000.0;       (* Ceramic capillary rated life [bonds] *)")
    a("    rCapillaryWear_pct       : REAL := 0.0;            (* Estimated capillary tip wear [%] *)")
    a("")

    a("    (* === PHASE 1: 2oo3 TMR VOTING STRUCTURES (6 SENSOR TRIADS) === *)")
    tmr_triads = [
        ("Force", "gf", 3.5, 15.0, 0.0, 150.0),
        ("ZPos", "um", 0.45, 10.0, -500.0, 12000.0),
        ("UsCurr", "mA", 18.0, 15.0, 0.0, 800.0),
        ("StageTemp", "deg C", 2.5, 100.0, 15.0, 350.0),
        ("VacPress", "kPa", 4.0, 50.0, -105.0, 20.0),
        ("EfoVolt", "V", 120.0, 5.0, -50.0, 6500.0),
    ]
    for name, unit, tol, tlim, lo, hi in tmr_triads:
        a(f"    (* TMR Triad: {name} [{unit}] *)")
        a(f"    rTmr{name}DiffAB         : REAL := 0.0;            (* Pairwise |ChA - ChB| discrepancy [{unit}] *)")
        a(f"    rTmr{name}DiffBC         : REAL := 0.0;            (* Pairwise |ChB - ChC| discrepancy [{unit}] *)")
        a(f"    rTmr{name}DiffCA         : REAL := 0.0;            (* Pairwise |ChC - ChA| discrepancy [{unit}] *)")
        a(f"    rTmr{name}Tol            : REAL := {tol:.3f};      (* Allowable 2oo3 divergence threshold [{unit}] *)")
        a(f"    rTmr{name}MinLim         : REAL := {lo:.2f};       (* Physical range lower OOR limit [{unit}] *)")
        a(f"    rTmr{name}MaxLim         : REAL := {hi:.2f};       (* Physical range upper OOR limit [{unit}] *)")
        a(f"    rTmr{name}TimerA_ms      : REAL := 0.0;            (* Channel A discrepancy dwell timer [ms] *)")
        a(f"    rTmr{name}TimerB_ms      : REAL := 0.0;            (* Channel B discrepancy dwell timer [ms] *)")
        a(f"    rTmr{name}TimerC_ms      : REAL := 0.0;            (* Channel C discrepancy dwell timer [ms] *)")
        a(f"    rTmr{name}TripTime_ms    : REAL := {tlim:.2f};     (* Discrepancy fault latch delay [ms] *)")
        a(f"    bTmr{name}ValidA         : BOOL := TRUE;           (* Channel A health status [-] *)")
        a(f"    bTmr{name}ValidB         : BOOL := TRUE;           (* Channel B health status [-] *)")
        a(f"    bTmr{name}ValidC         : BOOL := TRUE;           (* Channel C health status [-] *)")
        a(f"    iTmr{name}Mode           : INT := 3;               (* Active voting mode: 3=2oo3, 2=2oo2, 1=1oo1, 0=FAIL [-] *)")
        a(f"    rTmr{name}PrevOut        : REAL := 0.0;            (* Previous scan voted value for bumpless slew [{unit}] *)")
        a(f"    rTmr{name}SlewBias       : REAL := 0.0;            (* Bumpless transition offset compensator [{unit}] *)")
        a(f"    rTmr{name}RawSelect      : REAL := 0.0;            (* Pre-filter selected voter output [{unit}] *)")
        a(f"    bTmr{name}AllFault       : BOOL := FALSE;          (* Total triad loss alarm flag [-] *)")

    a("    (* XY Linear VCM Cross-Check & Vision Latency Watchdog *)")
    a("    rPrevXPos_um             : REAL := 0.0;            (* Previous scan X position [um] *)")
    a("    rPrevYPos_um             : REAL := 0.0;            (* Previous scan Y position [um] *)")
    a("    rXVelEst_mms             : REAL := 0.0;            (* Differentiated X stage velocity [mm/s] *)")
    a("    rYVelEst_mms             : REAL := 0.0;            (* Differentiated Y stage velocity [mm/s] *)")
    a("    rXyFollowErr_um          : REAL := 0.0;            (* XY trajectory following error magnitude [um] *)")
    a("    rVisionLatency_ms        : REAL := 0.0;            (* PR Vision trigger-to-result latency [ms] *)")
    a("")

    a("    (* === PHASE 2: 8x8 DISCRETE STATE-SPACE MATRICES & OBSERVER === *)")
    a("    (* States: x1=Z_pos[um], x2=Z_vel[mm/s], x3=Ball_def[um], x4=Bond_force[gf], *)")
    a("    (*         x5=Horn_amp[nm], x6=PLL_df[kHz], x7=Ifc_temp[deg C], x8=FAB_dia[um] *)")
    a("    (* Inputs: u1=Z_VCM_I[A], u2=US_pwr[W], u3=PLL_trim[kHz], u4=EFO_E[mJ],      *)")
    a("    (*         u5=Heater[%], u6=Wire_tension[cN]                                 *)")
    a("    A_Mat                    : ARRAY[1..8, 1..8] OF REAL;  (* Discrete 8x8 state transition matrix [-] *)")
    a("    B_Mat                    : ARRAY[1..8, 1..6] OF REAL;  (* Discrete 8x6 input coupling matrix [-] *)")
    a("    C_Mat                    : ARRAY[1..8, 1..8] OF REAL;  (* Discrete 8x8 observation matrix [-] *)")
    a("    D_Mat                    : ARRAY[1..8, 1..6] OF REAL;  (* Discrete 8x6 feedthrough matrix [-] *)")
    a("    L_Gain                   : ARRAY[1..8, 1..8] OF REAL;  (* Luenberger/Kalman 8x8 observer gain [-] *)")
    a("    x_State                  : ARRAY[1..8] OF REAL;        (* Current estimated state vector x[k] *)")
    a("    x_Next                   : ARRAY[1..8] OF REAL;        (* Propagated state vector x[k+1] *)")
    a("    u_Act                    : ARRAY[1..6] OF REAL;        (* Active control vector u[k] *)")
    a("    u_Prev                   : ARRAY[1..6] OF REAL;        (* Previous scan control vector u[k-1] *)")
    a("    y_Meas                   : ARRAY[1..8] OF REAL;        (* Physical measurement vector y[k] *)")
    a("    y_Hat                    : ARRAY[1..8] OF REAL;        (* Predicted output vector y_hat[k] *)")
    a("    y_Innov                  : ARRAY[1..8] OF REAL;        (* Observer innovation residual y - y_hat *)")
    a("    rInnovNormSq             : REAL := 0.0;                (* Squared L2 norm of observer innovation [-] *)")
    a("    rUsMechImpedance_Ns_m    : REAL := 0.0;                (* Estimated horn-pad acoustic impedance [N*s/m] *)")
    a("    rUsEnergyDissipated_mJ   : REAL := 0.0;                (* Integrated thermosonic scrub energy [mJ] *)")
    a("    rBallSquashRatio         : REAL := 0.0;                (* Estimated squashed ball aspect ratio [-] *)")
    a("    rEfoEnergyIntegral_mJ    : REAL := 0.0;                (* Real-time integrated EFO spark energy [mJ] *)")
    a("    rThermalFluxW            : REAL := 0.0;                (* Estimated bond pad conductive heat flux [W] *)")
    a("")

    a("    (* === PHASE 3: RECEDING-HORIZON MPC (N=8 HORIZON, 4 PGD ITERATIONS) === *)")
    a("    Q_Weight                 : ARRAY[1..8] OF REAL;        (* Stage state error penalty diagonal Q [-] *)")
    a("    R_Weight                 : ARRAY[1..6] OF REAL;        (* Stage control effort penalty diagonal R [-] *)")
    a("    R_SlewWeight             : ARRAY[1..6] OF REAL;        (* Control slew-rate penalty diagonal RdU [-] *)")
    a("    P_Term                   : ARRAY[1..8] OF REAL;        (* Terminal Riccati penalty diagonal P [-] *)")
    a("    x_Ref                    : ARRAY[1..8, 1..8] OF REAL;  (* Reference trajectory over N=8 steps *)")
    a("    x_Pred                   : ARRAY[1..8, 1..8] OF REAL;  (* Predicted state trajectory over N=8 steps *)")
    a("    u_Seq                    : ARRAY[1..8, 1..6] OF REAL;  (* Planned control sequence over N=8 steps *)")
    a("    u_Min                    : ARRAY[1..6] OF REAL;        (* Physical lower box constraints on u *)")
    a("    u_Max                    : ARRAY[1..6] OF REAL;        (* Physical upper box constraints on u *)")
    a("    dU_Max                   : ARRAY[1..6] OF REAL;        (* Maximum per-step slew rate limits on u *)")
    a("    lambda_Adj               : ARRAY[1..8, 1..8] OF REAL;  (* Backpropagated costate adjoint vectors *)")
    a("    grad_U                   : ARRAY[1..8, 1..6] OF REAL;  (* Analytical cost gradient w.r.t. u_Seq *)")
    a("    rMpcStepAlpha            : REAL := 0.018;              (* PGD learning rate step size [-] *)")
    a("    rMpcCostPrev             : REAL := 0.0;                (* Previous PGD iteration cost [-] *)")
    a("    rMpcCostCurr             : REAL := 0.0;                (* Current PGD iteration cost [-] *)")
    a("    rMpcGradNorm             : REAL := 0.0;                (* Projected gradient L2 norm [-] *)")
    a("    bMpcBumplessTrack        : BOOL := FALSE;              (* Manual mode bumpless tracking active [-] *)")
    a("")

    a("    (* === PHASE 4: 17-STATE PACKML FSM & 22 WIRES/SEC MICRO-CYCLE === *)")
    a("    iPrevPackMlState         : INT := 2;                   (* Previous scan PackML state [-] *)")
    a("    rStateDwell_ms           : REAL := 0.0;                (* Current PackML state dwell timer [ms] *)")
    a("    rSubStateDwell_ms        : REAL := 0.0;                (* Current micro-cycle substate dwell timer [ms] *)")
    a("    rWireCycleTimer_ms       : REAL := 0.0;                (* Elapsed timer for current wire bond [ms] *)")
    a("    rWireCycleTarget_ms      : REAL := 45.45;              (* 1000 / 22.0 wires/sec cycle budget [ms] *)")
    a("    iBondWireIndexInUnit     : DINT := 1;                  (* Active wire index within die unit (1..N) [-] *)")
    a("    rTouchdownZ_um           : REAL := 0.0;                (* Captured Z height at 1st/2nd bond contact [um] *)")
    a("    bTouchdownDetected       : BOOL := FALSE;              (* Impact force/velocity touchdown latch [-] *)")
    a("    rLoopPhaseFrac           : REAL := 0.0;                (* Normalized [0..1] loop spline phase [-] *)")
    a("    rStartPadX_um            : REAL := 0.0;                (* Active die pad X coordinate [um] *)")
    a("    rStartPadY_um            : REAL := 0.0;                (* Active die pad Y coordinate [um] *)")
    a("    rTargetLeadX_um          : REAL := 1850.0;             (* Active leadframe finger X coordinate [um] *)")
    a("    rTargetLeadY_um          : REAL := 120.0;              (* Active leadframe finger Y coordinate [um] *)")
    a("    rSplineTau               : REAL := 0.0;                (* Quintic spline normalized time tau [0..1] *)")
    a("    rSplineTau2              : REAL := 0.0;                (* tau^2 precomputed [-] *)")
    a("    rSplineTau3              : REAL := 0.0;                (* tau^3 precomputed [-] *)")
    a("    rSplineTau4              : REAL := 0.0;                (* tau^4 precomputed [-] *)")
    a("    rSplineTau5              : REAL := 0.0;                (* tau^5 precomputed [-] *)")
    a("    rFilterImpactForce_gf    : REAL := 0.0;                (* Low-pass filtered touchdown force [gf] *)")
    a("    rEfoIgniteTimer_ms       : REAL := 0.0;                (* EFO spark ignition pulse timer [ms] *)")
    a("    bEfoSparkVerified        : BOOL := FALSE;              (* Verified EFO plasma breakdown pulse [-] *)")
    a("    rFirstBondScrubTimer_ms  : REAL := 0.0;                (* 1st ball bond thermosonic duration [ms] *)")
    a("    rSecondBondScrubTimer_ms : REAL := 0.0;                (* 2nd stitch bond thermosonic duration [ms] *)")
    a("    rTailTearZ_um            : REAL := 95.0;               (* Controlled tail length pull height [um] *)")
    a("    rCycleAvgRate_wires_s    : REAL := 0.0;                (* EMA filtered bonding rate [wires/s] *)")
    a("")

    a("    (* === PHASE 5: ANSI/ISA-18.2 24-CHANNEL ALARM MATRIX === *)")
    # 24 ISA-18.2 alarm channels with full HH, H, L, LL, deadband, debounce, shelve, latch, priority
    alarm_channels = [
        (1,  "BondForce1",     "gf",    "1st Bond Force",              1, 52.0,  42.0,  14.0,  8.0,   1.5,  2.0),
        (2,  "BondForce2",     "gf",    "2nd Stitch Force",            1, 58.0,  48.0,  18.0,  10.0,  1.5,  2.0),
        (3,  "ZPosErr",        "um",    "Z-VCM Following Error",       1, 25.0,  12.0,  -12.0, -25.0, 1.0,  2.0),
        (4,  "ZLandingVel",    "mm/s",  "Z Touchdown Impact Velocity", 2, 24.0,  18.0,  5.0,   2.0,   0.8,  1.5),
        (5,  "UsPower",        "W",     "Ultrasonic Scrub Power",      2, 4.8,   3.8,   0.4,   0.1,   0.15, 2.5),
        (6,  "UsFreqShift",    "kHz",   "Ultrasonic PLL Freq Shift",   2, 4.5,   2.5,   -2.5,  -4.5,  0.25, 4.0),
        (7,  "UsImpedance",    "Ohm",   "Ultrasonic Horn Impedance",   2, 48.0,  36.0,  12.0,  6.0,   1.5,  5.0),
        (8,  "UsPhaseErr",     "deg",   "Ultrasonic V-I Phase Error",  3, 35.0,  20.0,  -20.0, -35.0, 2.0,  5.0),
        (9,  "StageTemp",      "deg C", "Workholder Stage Temp",       1, 238.0, 226.0, 214.0, 202.0, 1.0,  50.0),
        (10, "CapillaryTemp",  "deg C", "Capillary Tip Temperature",   3, 210.0, 188.0, 130.0, 100.0, 2.0,  25.0),
        (11, "VacPress",       "kPa",   "Leadframe Vacuum Clamp",      1, -45.0, -65.0, -98.0, -102.0,2.0,  8.0),
        (12, "EfoVoltage",     "V",     "EFO Spark Breakdown Voltage", 1, 5600.0,4800.0,1200.0,600.0, 50.0, 1.0),
        (13, "EfoEnergy",      "mJ",    "EFO Pulse Energy Integral",   2, 6.2,   5.1,   3.2,   2.4,   0.15, 2.0),
        (14, "FabDiameter",    "um",    "Estimated FAB Diameter",      2, 45.0,  41.5,  34.5,  31.0,  0.5,  2.0),
        (15, "BallDeform",     "um",    "Squashed Ball Deformation",   2, 22.0,  18.5,  9.5,   6.5,   0.4,  2.0),
        (16, "LoopHeight",     "um",    "Optical Loop Apex Height",    2, 175.0, 160.0, 130.0, 115.0, 2.0,  5.0),
        (17, "WireTension",    "cN",    "Gold Wire Back-Tension",      3, 4.5,   3.2,   0.8,   0.3,   0.15, 5.0),
        (18, "N2GasFlow",      "L/min", "Forming N2 Cover Gas Flow",   2, 1.40,  1.05,  0.35,  0.15,  0.04, 15.0),
        (19, "XyFollowErr",    "um",    "XY Gantry Tracking Error",    2, 8.0,   4.0,   -4.0,  -8.0,  0.3,  2.5),
        (20, "CycleTime",      "ms",    "Wire Bond Cycle Duration",    3, 62.0,  50.0,  32.0,  25.0,  1.0,  10.0),
        (21, "VisionLatency",  "ms",    "PR Vision DSP Latency",       3, 18.0,  10.0,  0.2,   0.05,  0.5,  10.0),
        (22, "CapillaryWear",  "%",     "Capillary Tip Wear Usage",    4, 100.0, 90.0,  -1.0,  -5.0,  1.0,  100.0),
        (23, "ObserverInnov",  "-",     "State Observer Residual",     3, 150.0, 65.0,  -1.0,  -5.0,  5.0,  15.0),
        (24, "StageThermalFlx","W",     "Bond Interface Thermal Flux", 4, 45.0,  32.0,  4.0,   1.0,   1.0,  25.0),
    ]
    a("    (* 24 ISA-18.2 Alarm Channels: HH, H, L, LL, Hysteresis, Debounce, Latch, Priority *)")
    a("    rAlmPv                   : ARRAY[1..24] OF REAL;       (* Monitored PV per ISA-18.2 channel *)")
    a("    rAlmHH                   : ARRAY[1..24] OF REAL;       (* High-High critical trip threshold *)")
    a("    rAlmH                    : ARRAY[1..24] OF REAL;       (* High warning trip threshold *)")
    a("    rAlmL                    : ARRAY[1..24] OF REAL;       (* Low warning trip threshold *)")
    a("    rAlmLL                   : ARRAY[1..24] OF REAL;       (* Low-Low critical trip threshold *)")
    a("    rAlmHyst                 : ARRAY[1..24] OF REAL;       (* Deadband hysteresis per channel *)")
    a("    rAlmDebounceSet_ms       : ARRAY[1..24] OF REAL;       (* On-delay debounce time [ms] *)")
    a("    rAlmTimerHH_ms           : ARRAY[1..24] OF REAL;       (* Active HH debounce accumulator [ms] *)")
    a("    rAlmTimerH_ms            : ARRAY[1..24] OF REAL;       (* Active H debounce accumulator [ms] *)")
    a("    rAlmTimerL_ms            : ARRAY[1..24] OF REAL;       (* Active L debounce accumulator [ms] *)")
    a("    rAlmTimerLL_ms           : ARRAY[1..24] OF REAL;       (* Active LL debounce accumulator [ms] *)")
    a("    iAlmBasePriority         : ARRAY[1..24] OF INT;        (* Base priority 1=Crit,2=High,3=Med,4=Low *)")
    a("    iAlmEffPriority          : ARRAY[1..24] OF INT;        (* Escalated effective priority *)")
    a("    bAlmStateHH              : ARRAY[1..24] OF BOOL;       (* Active HH alarm state *)")
    a("    bAlmStateH               : ARRAY[1..24] OF BOOL;       (* Active H alarm state *)")
    a("    bAlmStateL               : ARRAY[1..24] OF BOOL;       (* Active L alarm state *)")
    a("    bAlmStateLL              : ARRAY[1..24] OF BOOL;       (* Active LL alarm state *)")
    a("    bAlmLatched              : ARRAY[1..24] OF BOOL;       (* Unacknowledged latched alarm bit *)")
    a("    bAlmAcked                : ARRAY[1..24] OF BOOL;       (* Operator acknowledged status *)")
    a("    bAlmShelved              : ARRAY[1..24] OF BOOL;       (* Temporarily shelved status *)")
    a("    rAlmShelveTimer_s        : ARRAY[1..24] OF REAL;       (* Shelve auto-expiry timer [s] *)")
    a("    rAlmActiveDur_ms         : ARRAY[1..24] OF REAL;       (* Continuous active time for escalation [ms] *)")
    a("    iFirstOutAlarmId         : INT := 0;                   (* First-out root cause alarm index (1..24) *)")
    a("    bAlarmFloodSuppressed    : BOOL := FALSE;              (* ISA-18.2 alarm flood suppression active [-] *)")
    a("")

    a("    (* === PHASE 5B: ROLLING 50-DEVICE SPC BUFFER & Cpk ENGINE (6 CTQs) === *)")
    a("    (* CTQ1=BallDia[um], CTQ2=BondForce[gf], CTQ3=LoopHeight[um], *)")
    a("    (* CTQ4=StageTemp[deg C], CTQ5=UsImpedance[Ohm], CTQ6=CycleTime[ms] *)")
    a("    rSpcBufBallDia           : ARRAY[1..50] OF REAL;       (* 50-device circular buffer: Ball Dia [um] *)")
    a("    rSpcBufBondForce         : ARRAY[1..50] OF REAL;       (* 50-device circular buffer: Bond Force [gf] *)")
    a("    rSpcBufLoopHeight        : ARRAY[1..50] OF REAL;       (* 50-device circular buffer: Loop Height [um] *)")
    a("    rSpcBufStageTemp         : ARRAY[1..50] OF REAL;       (* 50-device circular buffer: Stage Temp [deg C] *)")
    a("    rSpcBufUsImped           : ARRAY[1..50] OF REAL;       (* 50-device circular buffer: US Imped [Ohm] *)")
    a("    rSpcBufCycleTime         : ARRAY[1..50] OF REAL;       (* 50-device circular buffer: Cycle Time [ms] *)")
    a("    iSpcWriteIdx             : INT := 1;                   (* Circular write pointer 1..50 [-] *)")
    a("    iSpcSampleCount          : INT := 0;                   (* Valid filled samples up to 50 [-] *)")
    a("    bSpcTriggerSample        : BOOL := FALSE;              (* One-shot pulse on bond completion [-] *)")
    a("    rSpcMean                 : ARRAY[1..6] OF REAL;        (* Rolling sample mean for 6 CTQs *)")
    a("    rSpcStdDev               : ARRAY[1..6] OF REAL;        (* Rolling sample std deviation for 6 CTQs *)")
    a("    rSpcUsl                  : ARRAY[1..6] OF REAL;        (* Upper Specification Limits (USL) *)")
    a("    rSpcLsl                  : ARRAY[1..6] OF REAL;        (* Lower Specification Limits (LSL) *)")
    a("    rSpcCp                   : ARRAY[1..6] OF REAL;        (* Process Capability Cp [-] *)")
    a("    rSpcCpk                  : ARRAY[1..6] OF REAL;        (* Process Capability Index Cpk [-] *)")
    a("    iSpcWeRuleViolation      : ARRAY[1..6] OF INT;         (* Western Electric rule violation mask [-] *)")
    a("")

    a("    (* === PHASE 6: ISO 13849-1 CATEGORY 4 / PL e SAFETY INTERLOCKS === *)")
    a("    bSafeEStopHealthy        : BOOL := FALSE;              (* Dual-channel E-Stop verified [-] *)")
    a("    bSafeHoodHealthy         : BOOL := FALSE;              (* Dual-channel hood OSSD verified [-] *)")
    a("    bSafeCurtainHealthy      : BOOL := FALSE;              (* Dual-channel light curtain OSSD verified [-] *)")
    a("    bSafeThermalHealthy      : BOOL := TRUE;               (* Workholder thermal runaway cutoff OK [-] *)")
    a("    bSafeEfoHvHealthy        : BOOL := TRUE;               (* EFO 5kV HV arc-fault & bleeder OK [-] *)")
    a("    rSafeEStopDisc_ms        : REAL := 0.0;                (* E-Stop channel discrepancy timer [ms] *)")
    a("    rSafeHoodDisc_ms         : REAL := 0.0;                (* Hood OSSD discrepancy timer [ms] *)")
    a("    rSafeCurtainDisc_ms      : REAL := 0.0;                (* Light curtain OSSD discrepancy timer [ms] *)")
    a("    rSafeEdmWatchdog_ms      : REAL := 0.0;                (* EDM contactor feedback delay timer [ms] *)")
    a("    bSafePrevResetBtn        : BOOL := FALSE;              (* Rising/falling edge detector for reset [-] *)")
    a("    bSafeAllChannelsOk       : BOOL := FALSE;              (* Composite Cat 4 PL e safety permissive [-] *)")
    a("    diSafetyTripCount        : DINT := 0;                  (* Cumulative safety trip event counter [-] *)")
    a("")

    a("    (* === PHASE 7: TELEMETRY, HISTOGRAM & OEE ACCUMULATORS === *)")
    a("    diCycleHistBin0_Fast     : DINT := 0;                  (* Cycle < 42.0 ms count [wires] *)")
    a("    diCycleHistBin1_Nom      : DINT := 0;                  (* Cycle 42.0..46.0 ms nominal count [wires] *)")
    a("    diCycleHistBin2_Slow     : DINT := 0;                  (* Cycle 46.0..55.0 ms slow count [wires] *)")
    a("    diCycleHistBin3_Fault    : DINT := 0;                  (* Cycle > 55.0 ms overrun count [wires] *)")
    a("    diGoodWiresCount         : DINT := 0;                  (* Passed PR vision & force bonds [wires] *)")
    a("    diDefectWiresCount       : DINT := 0;                  (* NSOP/NSOL or out-of-spec bonds [wires] *)")
    a("    rPlannedProdTime_s       : REAL := 0.0;                (* Scheduled production runtime [s] *)")
    a("    rActualRunTime_s         : REAL := 0.0;                (* Active EXECUTE bonding runtime [s] *)")
    a("    rOeeAvailability         : REAL := 0.0;                (* OEE Availability factor [0..1] *)")
    a("    rOeePerformance          : REAL := 0.0;                (* OEE Performance factor [0..1] *)")
    a("    rOeeQuality              : REAL := 0.0;                (* OEE Quality factor [0..1] *)")
    a("    iIdx                     : INT := 0;                   (* General loop index 1 [-] *)")
    a("    iJdx                     : INT := 0;                   (* General loop index 2 [-] *)")
    a("    iKdx                     : INT := 0;                   (* General loop index 3 [-] *)")
    a("    rTmpVal                  : REAL := 0.0;                (* General scratch scalar [-] *)")
    a("    rSqrtGuess               : REAL := 1.0;                (* Newton-Raphson SQRT scratch [-] *)")
    a("END_VAR")
    a("")

    # Also generate a helper string for initializing the 8x8 matrices and 24 ISA-18.2 trip points
    a("(* ============================================================================ *)")
    a("(* PHASE 0: FIRST-SCAN DETERMINISTIC MATRIX & PARAMETER INITIALIZATION        *)")
    a("(* ============================================================================ *)")
    a("IF NOT bInitialized THEN")
    a("    bInitialized := TRUE;")
    a("    diScanCounter := 0;")
    a("    iPackMlState := 2; (* STOPPED *)")
    a("    iBondSubState := 0;")
    a("    (* Initialize discrete 8x8 State Transition Matrix A (Ts = 0.25 ms) *)")
    # Realistic coupled 8x8 physical dynamics for thermosonic wire bonder
    A_vals = [
        [1.0000, 0.2500, -0.0040, 0.0002, 0.0000, 0.0000, 0.0000, 0.0000],
        [-0.0150, 0.9450, 0.0850, -0.0045, 0.0001, 0.0000, 0.0000, 0.0000],
        [0.0000, 0.0120, 0.9720, 0.0068, 0.0014, -0.0005, 0.0002, -0.0004],
        [0.0000, 0.0420, -0.1800, 0.9280, 0.0022, 0.0000, 0.0001, 0.0000],
        [0.0000, 0.0000, -0.0250, -0.0140, 0.9150, -0.0850, 0.0005, 0.0000],
        [0.0000, 0.0000, 0.0035, 0.0028, 0.0004, 0.9620, -0.0012, 0.0000],
        [0.0000, 0.0000, 0.0015, 0.0025, 0.0085, 0.0000, 0.9965, 0.0000],
        [0.0000, 0.0000, -0.0010, 0.0000, 0.0000, 0.0000, 0.0001, 0.9980],
    ]
    for i in range(8):
        for j in range(8):
            a(f"    A_Mat[{i+1}, {j+1}] := {A_vals[i][j]:.6f};")

    a("    (* Initialize discrete 8x6 Input Matrix B *)")
    B_vals = [
        [0.0012, 0.0000, 0.0000, 0.0000, 0.0000, 0.0000],
        [0.1850, 0.0000, 0.0000, 0.0000, 0.0000, -0.0025],
        [0.0080, 0.0320, -0.0015, 0.0000, 0.0001, -0.0012],
        [0.4200, -0.0150, 0.0000, 0.0000, 0.0000, 0.0140],
        [0.0000, 0.8600, -0.1450, 0.0000, 0.0000, 0.0000],
        [0.0000, 0.0120, 0.2400, 0.0000, -0.0004, 0.0000],
        [0.0000, 0.0950, 0.0000, 0.0450, 0.0185, 0.0000],
        [0.0000, 0.0000, 0.0000, 0.4250, 0.0000, -0.0180],
    ]
    for i in range(8):
        for j in range(6):
            a(f"    B_Mat[{i+1}, {j+1}] := {B_vals[i][j]:.6f};")

    a("    (* Initialize 8x8 Output Matrix C & 8x6 Feedthrough Matrix D *)")
    for i in range(8):
        for j in range(8):
            val = 1.0 if i == j else (0.012 if (i == 3 and j == 2) else 0.0)
            a(f"    C_Mat[{i+1}, {j+1}] := {val:.6f};")
    for i in range(8):
        for j in range(6):
            val = 0.025 if (i == 3 and j == 0) else (0.018 if (i == 4 and j == 1) else 0.0)
            a(f"    D_Mat[{i+1}, {j+1}] := {val:.6f};")

    a("    (* Initialize 8x8 Luenberger/Kalman Observer Gain L_Gain *)")
    L_diag = [0.42, 0.38, 0.28, 0.45, 0.35, 0.32, 0.18, 0.25]
    for i in range(8):
        for j in range(8):
            val = L_diag[i] if i == j else (0.035 if abs(i - j) == 1 else 0.0)
            a(f"    L_Gain[{i+1}, {j+1}] := {val:.6f};")

    a("    (* Initialize MPC Weights Q, R, R_Slew, P_Term & Box/Slew Constraints *)")
    Q_vals = [18.0, 8.5, 45.0, 24.0, 12.0, 16.0, 6.0, 32.0]
    P_vals = [36.0, 16.0, 95.0, 48.0, 24.0, 30.0, 14.0, 65.0]
    for i in range(8):
        a(f"    Q_Weight[{i+1}] := {Q_vals[i]:.4f};")
        a(f"    P_Term[{i+1}] := {P_vals[i]:.4f};")
    R_vals = [1.2, 1.5, 2.0, 2.5, 0.8, 1.8]
    Rs_vals = [0.6, 0.8, 1.2, 1.5, 0.4, 0.9]
    u_mins = [-6.5, 0.0, -5.0, 0.0, 0.0, 0.2]
    u_maxs = [6.5, 6.0, 5.0, 8.5, 100.0, 6.0]
    du_maxs = [1.2, 0.85, 0.75, 2.5, 8.0, 0.65]
    for j in range(6):
        a(f"    R_Weight[{j+1}] := {R_vals[j]:.4f};")
        a(f"    R_SlewWeight[{j+1}] := {Rs_vals[j]:.4f};")
        a(f"    u_Min[{j+1}] := {u_mins[j]:.4f};")
        a(f"    u_Max[{j+1}] := {u_maxs[j]:.4f};")
        a(f"    dU_Max[{j+1}] := {du_maxs[j]:.4f};")
        a(f"    u_Act[{j+1}] := 0.0;")
        a(f"    u_Prev[{j+1}] := 0.0;")

    a("    (* Initialize Nominal State & Horizon Sequences *)")
    x_init = [180.0, 0.0, 0.0, 0.0, 0.0, 0.0, 220.0, 38.0]
    for i in range(8):
        a(f"    x_State[{i+1}] := {x_init[i]:.4f};")
        a(f"    x_Next[{i+1}] := {x_init[i]:.4f};")
    for k in range(8):
        for i in range(8):
            a(f"    x_Ref[{k+1}, {i+1}] := {x_init[i]:.4f};")
            a(f"    x_Pred[{k+1}, {i+1}] := {x_init[i]:.4f};")
            a(f"    lambda_Adj[{k+1}, {i+1}] := 0.0;")
        for j in range(6):
            a(f"    u_Seq[{k+1}, {j+1}] := 0.0;")
            a(f"    grad_U[{k+1}, {j+1}] := 0.0;")

    a("    (* Initialize 24 ANSI/ISA-18.2 Alarm Thresholds & Priorities *)")
    for idx, tag, unit, desc, prio, hh, h, l, ll, hyst, deb in alarm_channels:
        a(f"    (* Ch {idx:02d}: {desc} [{unit}] *)")
        a(f"    rAlmHH[{idx}] := {hh:.3f}; rAlmH[{idx}] := {h:.3f}; rAlmL[{idx}] := {l:.3f}; rAlmLL[{idx}] := {ll:.3f};")
        a(f"    rAlmHyst[{idx}] := {hyst:.3f}; rAlmDebounceSet_ms[{idx}] := {deb:.2f}; iAlmBasePriority[{idx}] := {prio};")
        a(f"    iAlmEffPriority[{idx}] := {prio};")

    a("    (* Initialize 50-Device Rolling SPC Specification Limits (6 CTQs) *)")
    spc_specs = [
        (1, 41.5, 34.5, 38.0),   # Ball Dia [um]
        (2, 34.0, 22.0, 28.0),   # Bond Force [gf]
        (3, 165.0, 125.0, 145.0),# Loop Height [um]
        (4, 225.0, 215.0, 220.0),# Stage Temp [deg C]
        (5, 34.0, 16.0, 24.5),   # US Impedance [Ohm]
        (6, 48.0, 41.0, 45.45),  # Cycle Time [ms]
    ]
    for cid, usl, lsl, nom in spc_specs:
        a(f"    rSpcUsl[{cid}] := {usl:.3f}; rSpcLsl[{cid}] := {lsl:.3f}; rSpcMean[{cid}] := {nom:.3f}; rSpcStdDev[{cid}] := 0.500; rSpcCp[{cid}] := 1.67; rSpcCpk[{cid}] := 1.67;")
    a("    FOR iIdx := 1 TO 50 DO")
    a("        rSpcBufBallDia[iIdx] := 38.0;")
    a("        rSpcBufBondForce[iIdx] := 28.0;")
    a("        rSpcBufLoopHeight[iIdx] := 145.0;")
    a("        rSpcBufStageTemp[iIdx] := 220.0;")
    a("        rSpcBufUsImped[iIdx] := 24.5;")
    a("        rSpcBufCycleTime[iIdx] := 45.45;")
    a("    END_FOR;")
    a("END_IF;")
    a("")
    a("(* Update scan counter and timing bases *)")
    a("IF rDtMs < 0.05 THEN rDtMs := 0.05; END_IF;")
    a("IF rDtMs > 5.00 THEN rDtMs := 5.00; END_IF;")
    a("rDtSec := rDtMs * 0.001;")
    a("diScanCounter := diScanCounter + 1;")
    a("rUptimeSec := rUptimeSec + rDtSec;")
    a("")
    return "\n".join(lines)

if __name__ == "__main__":
    s = generate_p1_vars()
    print(f"p1_vars length: {len(s):,} chars")
