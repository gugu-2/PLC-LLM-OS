# -*- coding: utf-8 -*-
"""
p1_vars.py — Header, VAR_INPUT, VAR_OUTPUT, VAR for FB_Plastics_CastFilm_7Layer_AutomaticDieBolt
Generates strongly typed IEC 61131-3 declarations for a 7-Layer High-Speed Barrier Cast Film Extrusion Line.
"""

def generate_p1_vars() -> str:
    lines = []
    a = lines.append

    a("FUNCTION_BLOCK FB_Plastics_CastFilm_7Layer_AutomaticDieBolt")
    a("(*")
    a(" * ====================================================================================================================")
    a(" * CYBER-PHYSICAL SYSTEM SPECIFICATION: 7-LAYER HIGH-SPEED BARRIER CAST FILM EXTRUSION LINE")
    a(" * FUNCTION BLOCK: FB_Plastics_CastFilm_7Layer_AutomaticDieBolt")
    a(" * STANDARD COMPLIANCE: IEC 61131-3 (Ed. 3 Structured Text), OMAC PackML (ISA-TR88.00.02),")
    a(" *                      ANSI/ISA-18.2 Alarm Management, IEC 61508 SIL-3 / ISO 13849-1 Cat 4 PL e")
    a(" * ASSET ARCHITECTURE:")
    a(" *   - 7 Direct-Drive PMSM Co-Extruders (A: LLDPE Sealant, B: MAH-g-PE Tie, C: PA6 Structural,")
    a(" *     D: EVOH-32 Core Barrier, E: PA6 Structural, F: MAH-g-PE Tie, G: PP/LLDPE Outer Skin)")
    a(" *   - 7-Layer Combining Feedblock with Encapsulation Vanes & Gear-Pump Melt Metering")
    a(" *   - 2,800 [mm] Automatic Flat Die with 64 Thermal Expanding Die Bolts (B01..B64, 43.75 [mm] pitch)")
    a(" *   - 3-Chamber Negative-Pressure Vacuum Stabilization Box (< 20 [mbar] differential profile)")
    a(" *   - Water-Cooled Double-Shell Primary Chill Roll (18.0..35.0 [deg C]) + Non-Contact Electrostatic")
    a(" *     Edge Pinning (0.0..30.0 [kV] Dual-Side Electrodes)")
    a(" *   - Online Traversing X-Ray / Kr-85 Beta Radiometric Gauge + Multi-Layer IR EVOH Sensor (64 CD Lanes)")
    a(" *   - Discrete 8x8 LTI State-Space Luenberger Observer + Unrolled N=8 Receding-Horizon MPC + 5-Point CD Decoupler")
    a(" *   - Rolling 50-Roll Statistical Process Control (SPC Cp / Cpk) Quality Engine")
    a(" * ====================================================================================================================")
    a(" *)")
    a("")
    a("VAR_INPUT")
    a("    (* === SYSTEM TIMING & GLOBAL OPERATOR COMMANDS === *)")
    a("    bEnableLine                   : BOOL := FALSE;          (* Master line control enable *)")
    a("    bSysTick10ms                  : BOOL := FALSE;          (* Deterministic 10 [ms] PLC scan clock pulse *)")
    a("    rScanTime_ms                  : REAL := 10.0;           (* Deterministic cyclic task period [ms] *)")
    a("    bCmd_Start                    : BOOL := FALSE;          (* PackML Start command pulse *)")
    a("    bCmd_Stop                     : BOOL := FALSE;          (* PackML Stop command pulse *)")
    a("    bCmd_Hold                     : BOOL := FALSE;          (* PackML Hold command pulse *)")
    a("    bCmd_Unhold                   : BOOL := FALSE;          (* PackML Unhold command pulse *)")
    a("    bCmd_Suspend                  : BOOL := FALSE;          (* PackML Suspend command pulse *)")
    a("    bCmd_Unsuspend                : BOOL := FALSE;          (* PackML Unsuspend command pulse *)")
    a("    bCmd_Reset                    : BOOL := FALSE;          (* PackML Reset command pulse *)")
    a("    bCmd_Abort                    : BOOL := FALSE;          (* PackML Abort command pulse *)")
    a("    bCmd_Clear                    : BOOL := FALSE;          (* PackML Clear command pulse *)")
    a("    bCmd_Complete                 : BOOL := FALSE;          (* PackML Complete roll batch command *)")
    a("    bCmd_AckAllAlarms             : BOOL := FALSE;          (* ISA-18.2 global operator alarm acknowledge *)")
    a("    bCmd_SafetyReset              : BOOL := FALSE;          (* Dual-edge validated safety relay reset pulse *)")
    a("    bAutoDieBoltEnable            : BOOL := TRUE;           (* Enable 64-zone automatic CD die bolt control *)")
    a("    bAutoMpcEnable                : BOOL := TRUE;           (* Enable N=8 receding-horizon MD/layer MPC *)")
    a("    bFlyingSpliceTrigger          : BOOL := FALSE;          (* Turret winder roll-end flying splice event *)")
    a("    rTargetThickness_um           : REAL := 120.0;          (* Target total 7-layer film gauge [um] *)")
    a("    rTargetEvohShare_pct          : REAL := 12.0;           (* Target core EVOH barrier layer percentage [%] *)")
    a("    rTargetLineSpeed_mpm          : REAL := 280.0;          (* Target primary chill roll line speed [m/min] *)")
    a("    rTargetThroughput_kgh         : REAL := 1650.0;         (* Target total 7-extruder mass rate [kg/h] *)")
    a("    rTargetDieWidth_mm            : REAL := 2800.0;         (* Effective melt curtain die slot width [mm] *)")
    a("    rTargetWebWidth_mm            : REAL := 2580.0;         (* Final trimmed web width after neck-in [mm] *)")
    a("    rSpecUpperLimit_um            : REAL := 124.5;          (* Film gauge Upper Specification Limit USL [um] *)")
    a("    rSpecLowerLimit_um            : REAL := 115.5;          (* Film gauge Lower Specification Limit LSL [um] *)")
    a("")

    a("    (* === PHASE 1: 2oo3 TMR CRITICAL PROCESS SENSOR TRIADS === *)")
    a("    (* Triad 1: Feedblock Combined Core Melt Pressure [bar] *)")
    a("    rFbMeltPress_ChA_bar          : REAL := 145.0;          (* Feedblock melt pressure transducer Ch-A [bar] *)")
    a("    rFbMeltPress_ChB_bar          : REAL := 145.2;          (* Feedblock melt pressure transducer Ch-B [bar] *)")
    a("    rFbMeltPress_ChC_bar          : REAL := 144.9;          (* Feedblock melt pressure transducer Ch-C [bar] *)")
    a("    bFbMeltPress_ChA_Ok           : BOOL := TRUE;           (* Channel A HART/4-20mA health status *)")
    a("    bFbMeltPress_ChB_Ok           : BOOL := TRUE;           (* Channel B HART/4-20mA health status *)")
    a("    bFbMeltPress_ChC_Ok           : BOOL := TRUE;           (* Channel C HART/4-20mA health status *)")
    a("")
    a("    (* Triad 2: Extruder D (EVOH Core) Die-Entry Melt Temperature [deg C] *)")
    a("    rEvohMeltTemp_ChA_C           : REAL := 218.0;          (* EVOH melt thermocouple Ch-A [deg C] *)")
    a("    rEvohMeltTemp_ChB_C           : REAL := 218.1;          (* EVOH melt thermocouple Ch-B [deg C] *)")
    a("    rEvohMeltTemp_ChC_C           : REAL := 217.9;          (* EVOH melt thermocouple Ch-C [deg C] *)")
    a("    bEvohMeltTemp_ChA_Ok          : BOOL := TRUE;           (* EVOH temp Ch-A sensor health *)")
    a("    bEvohMeltTemp_ChB_Ok          : BOOL := TRUE;           (* EVOH temp Ch-B sensor health *)")
    a("    bEvohMeltTemp_ChC_Ok          : BOOL := TRUE;           (* EVOH temp Ch-C sensor health *)")
    a("")
    a("    (* Triad 3: Primary Vacuum Box Chamber-1 Negative Pressure [mbar] (< 20 [mbar] abs diff) *)")
    a("    rVacBoxCh1_ChA_mbar           : REAL := -12.5;          (* Vacuum box chamber-1 Pirani/capacitive Ch-A [mbar] *)")
    a("    rVacBoxCh1_ChB_mbar           : REAL := -12.4;          (* Vacuum box chamber-1 Pirani/capacitive Ch-B [mbar] *)")
    a("    rVacBoxCh1_ChC_mbar           : REAL := -12.6;          (* Vacuum box chamber-1 Pirani/capacitive Ch-C [mbar] *)")
    a("    bVacBoxCh1_ChA_Ok             : BOOL := TRUE;           (* Vacuum Ch-A transducer health *)")
    a("    bVacBoxCh1_ChB_Ok             : BOOL := TRUE;           (* Vacuum Ch-B transducer health *)")
    a("    bVacBoxCh1_ChC_Ok             : BOOL := TRUE;           (* Vacuum Ch-C transducer health *)")
    a("")
    a("    (* Triad 4: Primary Chill Roll Web Line Speed Encoders [m/min] *)")
    a("    rChillSpeed_ChA_mpm           : REAL := 0.0;            (* Primary chill roll incremental encoder Ch-A [m/min] *)")
    a("    rChillSpeed_ChB_mpm           : REAL := 0.0;            (* Primary chill roll SinCos encoder Ch-B [m/min] *)")
    a("    rChillSpeed_ChC_mpm           : REAL := 0.0;            (* Secondary nip roll resolver Ch-C [m/min] *)")
    a("    bChillSpeed_ChA_Ok            : BOOL := TRUE;           (* Speed Ch-A encoder health *)")
    a("    bChillSpeed_ChB_Ok            : BOOL := TRUE;           (* Speed Ch-B encoder health *)")
    a("    bChillSpeed_ChC_Ok            : BOOL := TRUE;           (* Speed Ch-C encoder health *)")
    a("")
    a("    (* Triad 5: Online X-Ray / Beta Gauge Mean Film Thickness [um] *)")
    a("    rGaugeThick_ChA_um            : REAL := 120.0;          (* X-Ray transmission gauge Ch-A mean [um] *)")
    a("    rGaugeThick_ChB_um            : REAL := 120.2;          (* Kr-85 Beta radiometric gauge Ch-B mean [um] *)")
    a("    rGaugeThick_ChC_um            : REAL := 119.9;          (* Optical interferometer backup Ch-C mean [um] *)")
    a("    bGaugeThick_ChA_Ok            : BOOL := TRUE;           (* Gauge Ch-A detector health *)")
    a("    bGaugeThick_ChB_Ok            : BOOL := TRUE;           (* Gauge Ch-B detector health *)")
    a("    bGaugeThick_ChC_Ok            : BOOL := TRUE;           (* Gauge Ch-C detector health *)")
    a("")
    a("    (* Triad 6: Primary Chill Roll Cooling Water Supply Temperature [deg C] *)")
    a("    rChillWaterTemp_ChA_C         : REAL := 22.0;           (* Chill roll water Pt100 Ch-A [deg C] *)")
    a("    rChillWaterTemp_ChB_C         : REAL := 22.1;           (* Chill roll water Pt100 Ch-B [deg C] *)")
    a("    rChillWaterTemp_ChC_C         : REAL := 21.9;           (* Chill roll water Pt100 Ch-C [deg C] *)")
    a("    bChillWaterTemp_ChA_Ok        : BOOL := TRUE;           (* Water temp Ch-A Pt100 health *)")
    a("    bChillWaterTemp_ChB_Ok        : BOOL := TRUE;           (* Water temp Ch-B Pt100 health *)")
    a("    bChillWaterTemp_ChC_Ok        : BOOL := TRUE;           (* Water temp Ch-C Pt100 health *)")
    a("")

    a("    (* === 7 DIRECT-DRIVE CO-EXTRUDER PROCESS INPUTS (A..G) === *)")
    ext_specs = [
        ("A", "Inner Sealant mLLDPE", 195.0, 22.0, 210.0, 360.0),
        ("B", "Inner Tie MAH-g-PE", 205.0, 6.0, 195.0, 99.0),
        ("C", "Structural PA6", 248.0, 17.0, 240.0, 280.5),
        ("D", "Core Barrier EVOH-32", 218.0, 12.0, 235.0, 198.0),
        ("E", "Structural PA6", 248.0, 17.0, 240.0, 280.5),
        ("F", "Outer Tie MAH-g-PE", 205.0, 6.0, 195.0, 99.0),
        ("G", "Outer Skin PP/LLDPE", 212.0, 20.0, 215.0, 333.0),
    ]
    for code, desc, t_nom, share, p_nom, flow_nom in ext_specs:
        a(f"    (* Extruder {code}: {desc} ({share:.1f} [%] nominal layer share) *)")
        a(f"    rExt{code}_ScrewSpeed_rpm        : REAL := 45.0;           (* Extruder {code} direct-drive PMSM speed [rpm] *)")
        a(f"    rExt{code}_Torque_pct            : REAL := 62.0;           (* Extruder {code} drive shaft torque [%] *)")
        a(f"    rExt{code}_MeltPress1_bar        : REAL := {p_nom:.1f};          (* Extruder {code} screen-changer inlet pressure [bar] *)")
        a(f"    rExt{code}_MeltPress2_bar        : REAL := {p_nom-18.0:.1f};          (* Extruder {code} gear-pump discharge pressure [bar] *)")
        a(f"    rExt{code}_MeltTemp_C            : REAL := {t_nom:.1f};          (* Extruder {code} adapter melt temperature [deg C] *)")
        a(f"    rExt{code}_BarrelZone1_C         : REAL := {t_nom-25.0:.1f};          (* Extruder {code} feed-throat barrel zone 1 [deg C] *)")
        a(f"    rExt{code}_BarrelZone2_C         : REAL := {t_nom-10.0:.1f};          (* Extruder {code} compression barrel zone 2 [deg C] *)")
        a(f"    rExt{code}_BarrelZone3_C         : REAL := {t_nom:.1f};          (* Extruder {code} metering barrel zone 3 [deg C] *)")
        a(f"    rExt{code}_GearPumpRpm           : REAL := 28.0;           (* Extruder {code} positive-displacement gear pump [rpm] *)")
        a(f"    rExt{code}_MassFlow_kgh          : REAL := {flow_nom:.1f};          (* Extruder {code} gravimetric loss-in-weight rate [kg/h] *)")
        a(f"    rExt{code}_TargetShare_pct       : REAL := {share:.1f};          (* Extruder {code} recipe layer share target [%] *)")
        a(f"    rExt{code}_HopperLevel_pct       : REAL := 78.0;           (* Extruder {code} gravimetric hopper fill level [%] *)")
        a(f"    rExt{code}_MotorPower_kW         : REAL := 42.0;           (* Extruder {code} PMSM electrical active power [kW] *)")
        a("")

    a("    (* === FEEDBLOCK, MULTI-CHAMBER VACUUM BOX, CHILL ROLL, ELECTROSTATIC PINNING & SCANNER === *)")
    a("    rFeedblockTemp_C              : REAL := 228.0;          (* 7-layer combining feedblock body temperature [deg C] *)")
    a("    rFeedblockDiffPress_bar       : REAL := 6.4;            (* Feedblock internal vane differential pressure [bar] *)")
    a("    rDieBodyMeanTemp_C            : REAL := 230.0;          (* 2,800 [mm] flat die manifold body mean temp [deg C] *)")
    a("    rVacBoxCh2_mbar               : REAL := -14.8;          (* Vacuum box chamber-2 stabilization pressure [mbar] *)")
    a("    rVacBoxCh3_mbar               : REAL := -9.6;           (* Vacuum box chamber-3 exit seal pressure [mbar] *)")
    a("    rVacBlowerSpeedFb_pct         : REAL := 64.0;           (* Vacuum centrifugal blower VFD speed feedback [%] *)")
    a("    rChillRollReturnTemp_C        : REAL := 24.8;           (* Primary chill roll water return temperature [deg C] *)")
    a("    rChillRollFlow_Lpm            : REAL := 980.0;          (* Primary chill roll cooling water flow rate [L/min] *)")
    a("    rSecondaryChillTemp_C         : REAL := 26.0;           (* Secondary polishing chill roll temperature [deg C] *)")
    a("    rElectroPinVoltLeft_kV        : REAL := 16.5;           (* Left edge non-contact electrostatic pinning [kV] *)")
    a("    rElectroPinCurrLeft_uA        : REAL := 420.0;          (* Left edge pinning corona discharge current [uA] *)")
    a("    rElectroPinVoltRight_kV       : REAL := 16.4;           (* Right edge non-contact electrostatic pinning [kV] *)")
    a("    rElectroPinCurrRight_uA       : REAL := 415.0;          (* Right edge pinning corona discharge current [uA] *)")
    a("    rWebTensionNip_N              : REAL := 410.0;          (* Chill-to-pull-roll web tension load cell [N] *)")
    a("    rMeasuredNeckIn_mm            : REAL := 110.0;          (* Measured total edge neck-in at chill roll [mm] *)")
    a("    rScannerPos_mm                : REAL := 1290.0;         (* Online X-Ray/Beta gauge C-frame head position [mm] *)")
    a("    bScannerScanComplete          : BOOL := FALSE;          (* Complete 64-lane CD scan frame ready pulse *)")
    a("    bScannerStdInProgress         : BOOL := FALSE;          (* Offline air-gap standardization calibration active *)")
    a("    rIrEvohLayerMeas_pct          : REAL := 12.0;           (* Multi-band IR sensor measured EVOH layer share [%] *)")
    a("    rFilmHaze_pct                 : REAL := 2.4;            (* Inline optical transmission haze measurement [%] *)")
    a("    arCdGaugeLane_um              : ARRAY[1..64] OF REAL;   (* 64-lane CD thickness profile from X-Ray/Beta gauge [um] *)")
    a("    arDieBoltCurrentFb_A          : ARRAY[1..64] OF REAL;   (* 64 thermal die bolt heater current feedback [A] *)")
    a("    arDieBoltTempFb_C             : ARRAY[1..64] OF REAL;   (* 64 die lip local zone temperature feedback [deg C] *)")
    a("")

    a("    (* === ISO 13849-1 CAT 4 PL e DUAL-CHANNEL SAFETY INTERLOCK INPUTS === *)")
    a("    bSif01_EStop_ChA              : BOOL := TRUE;           (* SIF-01 E-Stop loop Ch-A NC contact (TRUE = healthy) *)")
    a("    bSif01_EStop_ChB              : BOOL := TRUE;           (* SIF-01 E-Stop loop Ch-B NC contact (TRUE = healthy) *)")
    a("    bSif02_OverPress_ChA          : BOOL := TRUE;           (* SIF-02 Melt pressure safety switch Ch-A (TRUE = safe) *)")
    a("    bSif02_OverPress_ChB          : BOOL := TRUE;           (* SIF-02 Melt pressure safety switch Ch-B (TRUE = safe) *)")
    a("    bSif03_RadShutter_ChA         : BOOL := TRUE;           (* SIF-03 X-Ray/Kr-85 shutter & interlock Ch-A *)")
    a("    bSif03_RadShutter_ChB         : BOOL := TRUE;           (* SIF-03 X-Ray/Kr-85 shutter & interlock Ch-B *)")
    a("    bSif04_HvPinSafe_ChA          : BOOL := TRUE;           (* SIF-04 30 [kV] HV enclosure & arc trip Ch-A *)")
    a("    bSif04_HvPinSafe_ChB          : BOOL := TRUE;           (* SIF-04 30 [kV] HV enclosure & arc trip Ch-B *)")
    a("    bSif05_NipGuard_ChA           : BOOL := TRUE;           (* SIF-05 Chill roll nip light curtain Ch-A *)")
    a("    bSif05_NipGuard_ChB           : BOOL := TRUE;           (* SIF-05 Chill roll nip light curtain Ch-B *)")
    a("    bSif06_EvohOverTemp_ChA       : BOOL := TRUE;           (* SIF-06 EVOH thermal decomposition cutout Ch-A *)")
    a("    bSif06_EvohOverTemp_ChB       : BOOL := TRUE;           (* SIF-06 EVOH thermal decomposition cutout Ch-B *)")
    a("    bSif_EdmContactorFb           : BOOL := TRUE;           (* External Device Monitoring (EDM) safety contactor NC *)")
    a("END_VAR")
    a("")

    a("VAR_OUTPUT")
    a("    (* === PACKML FSM & LINE STATUS OUTPUTS === *)")
    a("    ePackML_State                 : INT := 2;               (* Current PackML 17-state machine enum [0..17] *)")
    a("    nPackML_SubStep               : INT := 0;               (* Deterministic sub-step index within active state *)")
    a("    bLineRunning                  : BOOL := FALSE;          (* Line in PackML EXECUTE (State 6) *)")
    a("    bLineReady                    : BOOL := FALSE;          (* Line thermal soak & interlocks satisfied *)")
    a("    bSafetyTripActive             : BOOL := FALSE;          (* Cat 4 PL e SIF trip latched *)")
    a("    bStoEnableOut                 : BOOL := FALSE;          (* Safe Torque Off (STO) hardware enable to 7 drives *)")
    a("    bSs1StopOut                   : BOOL := FALSE;          (* Safe Stop 1 (SS1) controlled ramp trigger *)")
    a("    bRadShutterPermit             : BOOL := FALSE;          (* X-Ray / Beta gauge source shutter open permit *)")
    a("    bHvPinEnableOut               : BOOL := FALSE;          (* Electrostatic pinning 30 [kV] PSU enable permit *)")
    a("")
    a("    (* === 2oo3 TMR VOTED PROCESS VARIABLES & DEGRADATION FLAGS === *)")
    a("    rVotedFbMeltPress_bar         : REAL := 145.0;          (* 2oo3 voted feedblock melt pressure [bar] *)")
    a("    rVotedEvohMeltTemp_C          : REAL := 218.0;          (* 2oo3 voted EVOH core melt temperature [deg C] *)")
    a("    rVotedVacBoxCh1_mbar          : REAL := -12.5;          (* 2oo3 voted vacuum chamber-1 pressure [mbar] *)")
    a("    rVotedChillSpeed_mpm          : REAL := 0.0;            (* 2oo3 voted primary chill roll speed [m/min] *)")
    a("    rVotedGaugeThick_um           : REAL := 120.0;          (* 2oo3 voted mean film thickness [um] *)")
    a("    rVotedChillWaterTemp_C        : REAL := 22.0;           (* 2oo3 voted chill roll water supply temp [deg C] *)")
    a("    bTmrAnyDegraded               : BOOL := FALSE;          (* One or more TMR triads operating in 1oo2/1oo1 mode *)")
    a("    bTmrAnyFault                  : BOOL := FALSE;          (* Complete sensor triad failure detected *)")
    a("")
    a("    (* === RECEDING-HORIZON MPC & 7-EXTRUDER ACTUATOR COMMANDS === *)")
    a("    rCmdExtA_GearPump_rpm         : REAL := 0.0;            (* Extruder A (Sealant) gear pump command [rpm] *)")
    a("    rCmdExtB_GearPump_rpm         : REAL := 0.0;            (* Extruder B (Inner Tie) gear pump command [rpm] *)")
    a("    rCmdExtC_GearPump_rpm         : REAL := 0.0;            (* Extruder C (PA6) gear pump command [rpm] *)")
    a("    rCmdExtD_GearPump_rpm         : REAL := 0.0;            (* Extruder D (EVOH Core) gear pump command [rpm] *)")
    a("    rCmdExtE_GearPump_rpm         : REAL := 0.0;            (* Extruder E (PA6) gear pump command [rpm] *)")
    a("    rCmdExtF_GearPump_rpm         : REAL := 0.0;            (* Extruder F (Outer Tie) gear pump command [rpm] *)")
    a("    rCmdExtG_GearPump_rpm         : REAL := 0.0;            (* Extruder G (Outer Skin) gear pump command [rpm] *)")
    a("    rCmdExtA_Screw_rpm            : REAL := 0.0;            (* Extruder A screw pressure-loop command [rpm] *)")
    a("    rCmdExtB_Screw_rpm            : REAL := 0.0;            (* Extruder B screw pressure-loop command [rpm] *)")
    a("    rCmdExtC_Screw_rpm            : REAL := 0.0;            (* Extruder C screw pressure-loop command [rpm] *)")
    a("    rCmdExtD_Screw_rpm            : REAL := 0.0;            (* Extruder D screw pressure-loop command [rpm] *)")
    a("    rCmdExtE_Screw_rpm            : REAL := 0.0;            (* Extruder E screw pressure-loop command [rpm] *)")
    a("    rCmdExtF_Screw_rpm            : REAL := 0.0;            (* Extruder F screw pressure-loop command [rpm] *)")
    a("    rCmdExtG_Screw_rpm            : REAL := 0.0;            (* Extruder G screw pressure-loop command [rpm] *)")
    a("    rCmdChillRollSpeed_mpm        : REAL := 0.0;            (* Primary chill roll haul-off speed command [m/min] *)")
    a("    rCmdVacBlowerSpeed_pct        : REAL := 0.0;            (* Vacuum box blower VFD speed command [%] *)")
    a("    rCmdVacBleedValve_pct         : REAL := 15.0;           (* Vacuum box precision bleed valve trim [%] *)")
    a("    rCmdChillWaterValve_pct       : REAL := 45.0;           (* Primary chill roll 3-way tempering valve [%] *)")
    a("    rCmdPinVoltLeft_kV            : REAL := 0.0;            (* Left edge electrostatic pinning voltage [kV] *)")
    a("    rCmdPinVoltRight_kV           : REAL := 0.0;            (* Right edge electrostatic pinning voltage [kV] *)")
    a("    rMpcObjectiveCost_J           : REAL := 0.0;            (* Current N=8 MPC receding-horizon quadratic cost [-] *)")
    a("")
    a("    (* === 64 AUTOMATIC DIE BOLT THERMAL EXPANSION ACTUATOR COMMANDS === *)")
    a("    arCmdDieBoltDuty_pct          : ARRAY[1..64] OF REAL;   (* 64 die bolt SSR PWM heater duty commands [%] *)")
    a("    arEstDieBoltGap_um            : ARRAY[1..64] OF REAL;   (* Estimated die lip gap deflection per bolt [um] *)")
    a("    rCdProfileMean_um             : REAL := 120.0;          (* Computed 64-lane CD thickness mean [um] *)")
    a("    rCdProfile2Sigma_pct          : REAL := 0.0;            (* Cross-direction 2-sigma gauge tolerance [%] *)")
    a("    rCdProfileMaxErr_um           : REAL := 0.0;            (* Peak CD lane deviation from target [um] *)")
    a("    rDieBoltMeanDuty_pct          : REAL := 50.0;           (* Zero-mean balanced average bolt heater duty [%] *)")
    a("")
    a("    (* === ISA-18.2 ALARMS, SPC QUALITY & 32-BIT BIT-PACKED TELEMETRY === *)")
    a("    bAlarmCritical                : BOOL := FALSE;          (* ISA-18.2 Priority 1 Critical alarm active *)")
    a("    bAlarmHigh                    : BOOL := FALSE;          (* ISA-18.2 Priority 2 High alarm active *)")
    a("    bAlarmMedium                  : BOOL := FALSE;          (* ISA-18.2 Priority 3 Medium alarm active *)")
    a("    nActiveAlarmCount             : INT := 0;               (* Count of unacknowledged/active ISA-18.2 alarms *)")
    a("    rSpcMeanThick_um              : REAL := 120.0;          (* Rolling 50-roll SPC grand average thickness [um] *)")
    a("    rSpcSigmaThick_um             : REAL := 0.5;            (* Rolling 50-roll SPC standard deviation [um] *)")
    a("    rSpcCp_Thick                  : REAL := 2.0;            (* Rolling 50-roll Process Capability Index Cp [-] *)")
    a("    rSpcCpk_Thick                 : REAL := 2.0;            (* Rolling 50-roll Process Capability Index Cpk [-] *)")
    a("    rSpecificEnergy_kWhkg         : REAL := 0.0;            (* Real-time line specific energy consumption [kWh/kg] *)")
    a("    rLineOee_pct                  : REAL := 0.0;            (* Computed Overall Equipment Effectiveness [%] *)")
    a("    dwDiagPackMLAndMode           : DWORD := 16#00000000;   (* 32-bit telemetry word 0: PackML & operating modes *)")
    a("    dwDiagTmrStatus               : DWORD := 16#00000000;   (* 32-bit telemetry word 1: 6 TMR triad health flags *)")
    a("    dwDiagExtrudersAB             : DWORD := 16#00000000;   (* 32-bit telemetry word 2: Extruders A-D health/alarms *)")
    a("    dwDiagExtrudersEFG            : DWORD := 16#00000000;   (* 32-bit telemetry word 3: Extruders E-G & Feedblock *)")
    a("    dwDiagDieBoltsLow             : DWORD := 16#00000000;   (* 32-bit telemetry word 4: Die Bolts 01..32 fault mask *)")
    a("    dwDiagDieBoltsHigh            : DWORD := 16#00000000;   (* 32-bit telemetry word 5: Die Bolts 33..64 fault mask *)")
    a("    dwDiagVacChillPin             : DWORD := 16#00000000;   (* 32-bit telemetry word 6: Vacuum, Chill Roll & Pinning *)")
    a("    dwDiagSafetySif               : DWORD := 16#00000000;   (* 32-bit telemetry word 7: Cat 4 PL e SIF & Scanner *)")
    a("END_VAR")
    a("")

    a("VAR")
    a("    (* === EDGE DETECTION & TIMING === *)")
    a("    rDt_s                         : REAL := 0.010;          (* Cycle period in seconds [s] *)")
    a("    bPrevStartCmd                 : BOOL := FALSE;          (* Rising-edge latch for Start *)")
    a("    bPrevStopCmd                  : BOOL := FALSE;          (* Rising-edge latch for Stop *)")
    a("    bPrevResetCmd                 : BOOL := FALSE;          (* Rising-edge latch for Reset *)")
    a("    bPrevSpliceCmd                : BOOL := FALSE;          (* Rising-edge latch for flying splice *)")
    a("    bPrevScanDone                 : BOOL := FALSE;          (* Rising-edge latch for X-Ray/Beta scan frame *)")
    a("    bPrevSafetyReset              : BOOL := FALSE;          (* Rising-edge latch for safety reset *)")
    a("    rScanCycleCounter             : REAL := 0.0;            (* Monotonic runtime counter [s] *)")
    a("    nRollCounter                  : INT := 0;               (* Completed jumbo roll counter [-] *)")
    a("")

    a("    (* === PHASE 1: 2oo3 TMR VOTING STRUCTURES (6 TRIADS) === *)")
    tmr_names = [
        ("Tmr1_FbPress", "Feedblock melt pressure [bar]", "2.5"),
        ("Tmr2_EvohTemp", "EVOH melt temperature [deg C]", "1.8"),
        ("Tmr3_VacCh1", "Vacuum chamber-1 pressure [mbar]", "0.6"),
        ("Tmr4_ChillSpd", "Chill roll line speed [m/min]", "1.2"),
        ("Tmr5_GaugeThk", "X-Ray/Beta mean gauge [um]", "1.5"),
        ("Tmr6_WaterTmp", "Chill water supply temp [deg C]", "0.8"),
    ]
    for tname, tdesc, tol in tmr_names:
        a(f"    (* {tdesc} TMR State *)")
        a(f"    {tname}_Mode            : INT := 0;               (* 0:2oo3, 1:1oo2_AB, 2:1oo2_BC, 3:1oo2_AC, 4:1oo1, 5:FAULT *)")
        a(f"    {tname}_Tol             : REAL := {tol};            (* Discrepancy tolerance threshold *)")
        a(f"    {tname}_DiscTimerAB_ms  : REAL := 0.0;            (* A-B discrepancy dwell timer [ms] *)")
        a(f"    {tname}_DiscTimerBC_ms  : REAL := 0.0;            (* B-C discrepancy dwell timer [ms] *)")
        a(f"    {tname}_DiscTimerAC_ms  : REAL := 0.0;            (* A-C discrepancy dwell timer [ms] *)")
        a(f"    {tname}_FaultA          : BOOL := FALSE;          (* Discrepancy fault latched on Ch-A *)")
        a(f"    {tname}_FaultB          : BOOL := FALSE;          (* Discrepancy fault latched on Ch-B *)")
        a(f"    {tname}_FaultC          : BOOL := FALSE;          (* Discrepancy fault latched on Ch-C *)")
        a(f"    {tname}_LastValid       : REAL := 0.0;            (* Bumpless transfer hold value *)")
        a(f"    {tname}_PrevVoted       : REAL := 0.0;            (* Previous scan voted value for bumpless rate *)")
        a("")

    a("    (* === PHASE 2: 8x8 DISCRETE STATE-SPACE OBSERVER MATRICES (x[k+1] = A*x[k] + B*u[k] + L*(y - y_hat)) === *)")
    a("    (* States x1..x8: [dThick_um, dEvoh_pct, dFbPress_bar, dMeltTemp_C, dVac_mbar, dChillTemp_C, dWebTens_N, dPinVolt_kV] *)")
    a("    arX_State                     : ARRAY[1..8] OF REAL;    (* Estimated discrete state vector x[k] *)")
    a("    arX_Next                      : ARRAY[1..8] OF REAL;    (* Propagated state vector x[k+1] *)")
    a("    arU_Control                   : ARRAY[1..8] OF REAL;    (* Applied incremental control vector u[k] *)")
    a("    arY_Meas                      : ARRAY[1..8] OF REAL;    (* Normalized process measurement deviation vector y[k] *)")
    a("    arY_Hat                       : ARRAY[1..8] OF REAL;    (* Predicted output vector y_hat[k] *)")
    a("    arY_Innov                     : ARRAY[1..8] OF REAL;    (* Luenberger innovation residual e[k] = y[k] - y_hat[k] *)")
    a("    arX_Ref                       : ARRAY[1..8] OF REAL;    (* Target state deviation reference *)")
    a("")

    # Explicit 8x8 matrices A, B, C, D, L
    A_mat = [
        [0.942, 0.015, 0.028, -0.012, 0.009, 0.004, -0.022, 0.005],
        [0.008, 0.925, 0.019, -0.014, 0.000, 0.000, -0.006, 0.000],
        [0.012, 0.011, 0.895, -0.045, 0.002, 0.000,  0.004, 0.000],
        [0.000, 0.002, 0.018,  0.968, 0.000, -0.003, 0.000, 0.000],
        [0.003, 0.000, 0.000,  0.004, 0.880,  0.002, 0.007, 0.008],
        [0.004, 0.000, 0.000,  0.024, -0.005, 0.955, 0.000, 0.000],
        [-0.018, 0.000, 0.006, -0.019, 0.014, -0.008, 0.910, 0.012],
        [0.002, 0.000, 0.000, -0.005, 0.011,  0.000, 0.009, 0.930],
    ]
    B_mat = [
        [0.072, 0.014, -0.385, -0.045, 0.008, 0.002, -0.005, 0.003],
        [-0.011, 0.088, -0.004, 0.000, 0.000, 0.000, -0.003, 0.000],
        [0.115, 0.032,  0.008, -0.022, 0.000, 0.000, -0.018, 0.000],
        [0.014, 0.004,  0.000,  0.019, 0.000, -0.004, 0.065, 0.000],
        [0.000, 0.000, -0.018,  0.000, -0.145, 0.000, 0.000, 0.009],
        [0.005, 0.000,  0.012,  0.003, 0.000, -0.092, 0.004, 0.000],
        [-0.016, 0.000, 0.125,  0.000, 0.015, -0.006, 0.000, 0.018],
        [0.000, 0.000, -0.009,  0.000, 0.008,  0.000, 0.000, 0.110],
    ]
    C_mat = [
        [1.000, 0.000, 0.000, 0.000, 0.000, 0.000, 0.000, 0.000],
        [0.000, 1.000, 0.000, 0.000, 0.000, 0.000, 0.000, 0.000],
        [0.000, 0.000, 1.000, 0.000, 0.000, 0.000, 0.000, 0.000],
        [0.000, 0.000, 0.000, 1.000, 0.000, 0.000, 0.000, 0.000],
        [0.000, 0.000, 0.000, 0.000, 1.000, 0.000, 0.000, 0.000],
        [0.000, 0.000, 0.000, 0.000, 0.000, 1.000, 0.000, 0.000],
        [0.000, 0.000, 0.000, 0.000, 0.000, 0.000, 1.000, 0.000],
        [0.000, 0.000, 0.000, 0.000, 0.000, 0.000, 0.000, 1.000],
    ]
    D_mat = [
        [0.005, 0.000, -0.012, 0.000, 0.000, 0.000, 0.000, 0.000],
        [0.000, 0.004,  0.000, 0.000, 0.000, 0.000, 0.000, 0.000],
        [0.018, 0.005,  0.000, 0.000, 0.000, 0.000, 0.000, 0.000],
        [0.000, 0.000,  0.000, 0.002, 0.000, 0.000, 0.008, 0.000],
        [0.000, 0.000,  0.000, 0.000, -0.015, 0.000, 0.000, 0.000],
        [0.000, 0.000,  0.000, 0.000, 0.000, -0.010, 0.000, 0.000],
        [0.000, 0.000,  0.020, 0.000, 0.000, 0.000, 0.000, 0.000],
        [0.000, 0.000,  0.000, 0.000, 0.000, 0.000, 0.000, 0.025],
    ]
    L_mat = [
        [0.420, 0.010, 0.015, -0.008, 0.005, 0.000, -0.010, 0.000],
        [0.005, 0.390, 0.012, -0.005, 0.000, 0.000,  0.000, 0.000],
        [0.008, 0.008, 0.460, -0.015, 0.000, 0.000,  0.000, 0.000],
        [0.000, 0.000, 0.010,  0.350, 0.000, 0.000,  0.000, 0.000],
        [0.000, 0.000, 0.000,  0.000, 0.480, 0.000,  0.005, 0.005],
        [0.000, 0.000, 0.000,  0.010, 0.000, 0.360,  0.000, 0.000],
        [-0.008, 0.000, 0.000, 0.000, 0.008, 0.000,  0.410, 0.006],
        [0.000, 0.000, 0.000,  0.000, 0.005, 0.000,  0.004, 0.440],
    ]

    for mname, mat, comment in [
        ("rA", A_mat, "Discrete State Transition Matrix A (8x8)"),
        ("rB", B_mat, "Discrete Input Coupling Matrix B (8x8)"),
        ("rC", C_mat, "Output Observation Matrix C (8x8)"),
        ("rD", D_mat, "Direct Feedthrough Matrix D (8x8)"),
        ("rL", L_mat, "Luenberger Observer Gain Matrix L (8x8)"),
    ]:
        a(f"    (* {comment} *)")
        for i in range(8):
            row_str = []
            for j in range(8):
                a(f"    {mname}_{i+1}_{j+1:<20} : REAL := {mat[i][j]:+.4f};        (* {mname}[{i+1},{j+1}] element *)")
        a("")

    a("    (* === 7-EXTRUDER RHEOLOGY & FEEDBLOCK MELT VISCOSITY STATES === *)")
    for code, desc, t_nom, share, p_nom, flow_nom in ext_specs:
        a(f"    rExt{code}_ShearRate_1s         : REAL := 120.0;          (* Extruder {code} apparent wall shear rate [1/s] *)")
        a(f"    rExt{code}_AppVisc_Pas          : REAL := 650.0;          (* Extruder {code} Arrhenius-Cross viscosity [Pa*s] *)")
        a(f"    rExt{code}_ActualShare_pct      : REAL := {share:.1f};          (* Extruder {code} live gravimetric layer share [%] *)")
        a(f"    rExt{code}_PressErrInt          : REAL := 0.0;            (* Extruder {code} gear-pump inlet P integral [bar*s] *)")
        a(f"    rExt{code}_SpecEnergy_kWhkg     : REAL := 0.24;           (* Extruder {code} drive specific energy [kWh/kg] *)")
    a("    rTotalMassFlow_kgh            : REAL := 1650.0;         (* Summed 7-extruder actual mass throughput [kg/h] *)")
    a("    rEstDrawDownRatio             : REAL := 8.33;           (* Die-lip to final film draw-down ratio [-] *)")
    a("    rEstNeckInFactor              : REAL := 0.9214;         (* Web width shrinkage neck-in mapping ratio [-] *)")
    a("")

    a("    (* === PHASE 3: RECEDING-HORIZON MPC (N=8) MATRICES Q, R, P & PGD VARIABLES === *)")
    q_diag = [18.0, 24.0, 6.5, 4.0, 10.0, 5.5, 4.5, 3.0]
    r_diag = [1.8, 2.2, 3.5, 1.5, 1.4, 1.2, 2.0, 1.6]
    p_diag = [36.0, 48.0, 14.0, 9.0, 20.0, 12.0, 9.5, 6.5]
    for i in range(8):
        a(f"    rQ_Diag_{i+1}                     : REAL := {q_diag[i]:.2f};          (* MPC state cost weight Q[{i+1},{i+1}] *)")
        a(f"    rR_Diag_{i+1}                     : REAL := {r_diag[i]:.2f};          (* MPC control move weight R[{i+1},{i+1}] *)")
        a(f"    rP_Term_{i+1}                     : REAL := {p_diag[i]:.2f};          (* MPC terminal Lyapunov cost P[{i+1},{i+1}] *)")

    a("    (* Unrolled N=8 MPC Trajectory Buffers (8 horizon steps x 8 states/inputs) *)")
    for k in range(1, 9):
        for i in range(1, 9):
            a(f"    rMpcX_H{k}_S{i}                  : REAL := 0.0;            (* MPC predicted state x{i} at horizon step k={k} *)")
            a(f"    rMpcU_H{k}_I{i}                  : REAL := 0.0;            (* MPC control sequence u{i} at horizon step k={k} *)")
            a(f"    rMpcGrad_H{k}_I{i}               : REAL := 0.0;            (* MPC cost gradient dJ/du{i} at horizon step k={k} *)")
    a("    arU_PrevApplied               : ARRAY[1..8] OF REAL;    (* Previous scan MPC control action for slew limits *)")
    a("    rMpcStepAlpha                 : REAL := 0.045;          (* Projected Gradient Descent step size alpha [-] *)")
    a("")

    a("    (* === PHASE 3B: 64 AUTOMATIC DIE BOLT CONTROLLER & THERMAL DECOUPLING === *)")
    a("    rBoltKernel_Center            : REAL := 0.620;          (* Die bolt self-influence thermal kernel K[0] [-] *)")
    a("    rBoltKernel_Adj1              : REAL := 0.155;          (* Die bolt 1st neighbor thermal coupling K[+/-1] [-] *)")
    a("    rBoltKernel_Adj2              : REAL := 0.035;          (* Die bolt 2nd neighbor thermal coupling K[+/-2] [-] *)")
    a("    rBoltKp                       : REAL := 1.45;           (* Die bolt proportional gauge gain [%/um] *)")
    a("    rBoltKi                       : REAL := 0.035;          (* Die bolt integral anti-windup gain [%/um/s] *)")
    a("    rBoltKd                       : REAL := 0.25;           (* Die bolt derivative thermal lead gain [%/um*s] *)")
    a("    rBoltDeadband_um              : REAL := 0.35;           (* Gauge error deadband to suppress bolt chatter [um] *)")
    a("    rBoltBiasBase_pct             : REAL := 50.0;           (* Mid-range thermal expansion operating bias [%] *)")
    a("    rBoltThermalTimeConst_s       : REAL := 42.0;           (* Die bolt thermal expansion lag time constant [s] *)")
    a("    rBoltMaxLipTravel_um          : REAL := 320.0;          (* Maximum thermal bolt lip deflection stroke [um] *)")
    for b in range(1, 65):
        pass
    a("    arBoltErr_um                  : ARRAY[1..64] OF REAL;   (* 64 die bolt decoupled lane thickness errors [um] *)")
    a("    arBoltPrevErr_um              : ARRAY[1..64] OF REAL;   (* 64 die bolt previous scan errors [um] *)")
    a("    arBoltIntegral                : ARRAY[1..64] OF REAL;   (* 64 die bolt anti-windup integral states [%] *)")
    a("    arBoltRawDuty_pct             : ARRAY[1..64] OF REAL;   (* 64 die bolt pre-balanced SSR heater duties [%] *)")
    a("    arBoltThermalState_C          : ARRAY[1..64] OF REAL;   (* 64 die bolt estimated cartridge temperatures [deg C] *)")
    a("    abBoltFault                   : ARRAY[1..64] OF BOOL;   (* 64 die bolt open-circuit / over-current / OT faults *)")
    a("    nBoltFaultCount               : INT := 0;               (* Total count of faulted die bolt heater zones [-] *)")
    a("    rTmpSum                       : REAL := 0.0;            (* Scratch summation accumulator [-] *)")
    a("    rTmpVar                       : REAL := 0.0;            (* Scratch variance accumulator [-] *)")
    a("    rTmpStd                       : REAL := 0.0;            (* Scratch standard deviation [-] *)")
    a("    rTmpMeanShift                 : REAL := 0.0;            (* Zero-mean power balance offset [%] *)")
    a("    rTmpLaneErr                   : REAL := 0.0;            (* Scratch weighted lane gauge error [um] *)")
    a("")

    a("    (* === PHASE 4: 17-STATE PACKML FSM TIMERS & TRANSITION LATCHES === *)")
    a("    rStateDwell_s                 : REAL := 0.0;            (* Time spent in current PackML state [s] *)")
    a("    rSubStepDwell_s               : REAL := 0.0;            (* Time spent in current PackML sub-step [s] *)")
    a("    bThermalSoakComplete          : BOOL := FALSE;          (* All 7 extruders, feedblock & die soaked within +/-2 [deg C] *)")
    a("    bVacuumPulldownOk             : BOOL := FALSE;          (* Multi-chamber vacuum box stabilized < 20 [mbar] *)")
    a("    bPinningEstablished           : BOOL := FALSE;          (* Dual-side electrostatic edge pinning corona active *)")
    a("    bScannerLocked                : BOOL := FALSE;          (* X-Ray/Beta gauge closed-loop profile tracking locked *)")
    a("    rRampFactor_pct               : REAL := 0.0;            (* Smooth S-curve startup/shutdown speed ramp [%] *)")
    a("    rSpliceTimer_s                : REAL := 0.0;            (* Flying splice tension stabilization timer [s] *)")
    a("    rScannerWatchdog_s            : REAL := 0.0;            (* X-Ray/Beta gauge scan-complete watchdog [s] *)")
    a("")

    a("    (* === PHASE 5: ANSI/ISA-18.2 MULTI-TIER ALARM STRUCTURES === *)")
    # 20 structured ISA-18.2 alarm points (plus 64 bolt fault aggregation)
    alarms = [
        ("Alm01_FbOverPress", "Feedblock Melt Pressure HH", "1"),
        ("Alm02_FbLowPress", "Feedblock Melt Pressure LL", "2"),
        ("Alm03_EvohOverTemp", "Extruder D EVOH Melt Temp HH", "1"),
        ("Alm04_EvohUnderTemp", "Extruder D EVOH Melt Temp LL", "2"),
        ("Alm05_VacBoxLoss", "Vacuum Box Ch-1 Loss of Vacuum", "2"),
        ("Alm06_VacBoxOverVac", "Vacuum Box Ch-1 Over-Vacuum", "3"),
        ("Alm07_GaugeThickHH", "Film Total Thickness HH", "2"),
        ("Alm08_GaugeThickLL", "Film Total Thickness LL", "2"),
        ("Alm09_Cd2SigmaHigh", "CD 2-Sigma Profile Uniformity High", "2"),
        ("Alm10_EvohShareDev", "EVOH Core Barrier Layer Out-of-Spec", "2"),
        ("Alm11_ChillWaterHH", "Primary Chill Roll Water Temp HH", "2"),
        ("Alm12_ChillDeltaTHigh", "Primary Chill Roll Delta-T High", "3"),
        ("Alm13_PinLeftArc", "Left Electrostatic Pinning Corona Arc", "1"),
        ("Alm14_PinRightArc", "Right Electrostatic Pinning Corona Arc", "1"),
        ("Alm15_ExtTorqueHigh", "Co-Extruder Motor Torque Overlimit", "2"),
        ("Alm16_HopperStarve", "Gravimetric Hopper Low Level", "3"),
        ("Alm17_DieBoltFault", "Automatic Die Bolt Heater Fault", "3"),
        ("Alm18_WebTensionHigh", "Chill-to-Pull Web Tension HH", "2"),
        ("Alm19_TmrDegraded", "2oo3 TMR Sensor Triad Degraded", "3"),
        ("Alm20_ScannerStale", "X-Ray/Beta Gauge Scan Timeout", "2"),
    ]
    for aname, adesc, aprio in alarms:
        a(f"    (* ISA-18.2 {aname}: {adesc} (Priority {aprio}) *)")
        a(f"    {aname}_Raw             : BOOL := FALSE;          (* Raw threshold violation *)")
        a(f"    {aname}_OnTmr_ms        : REAL := 0.0;            (* On-delay debounce timer [ms] *)")
        a(f"    {aname}_OffTmr_ms       : REAL := 0.0;            (* Off-delay clear debounce timer [ms] *)")
        a(f"    {aname}_Active          : BOOL := FALSE;          (* Debounced active alarm state *)")
        a(f"    {aname}_Acked           : BOOL := TRUE;           (* Operator acknowledged flag *)")
        a(f"    {aname}_Shelved         : BOOL := FALSE;          (* Maintenance shelf flag *)")
        a(f"    {aname}_Prio            : INT := {aprio};               (* ISA-18.2 priority 1:Crit, 2:High, 3:Med *)")
    a("")

    a("    (* === PHASE 6: ISO 13849-1 CAT 4 PL e SAFETY INSTRUMENTED FUNCTIONS (SIF-01..SIF-06) === *)")
    for s in range(1, 7):
        a(f"    rSif0{s}_DiscTimer_ms           : REAL := 0.0;            (* SIF-0{s} dual-channel discrepancy timer [ms] *)")
        a(f"    bSif0{s}_TripLatched            : BOOL := FALSE;          (* SIF-0{s} latched safety trip *)")
        a(f"    bSif0{s}_DiscFault              : BOOL := FALSE;          (* SIF-0{s} Ch-A/Ch-B cross-monitoring fault *)")
    a("    rSif_EdmTimer_ms              : REAL := 0.0;            (* Safety contactor EDM discrepancy timer [ms] *)")
    a("    bSif_EdmFault                 : BOOL := FALSE;          (* Safety contactor welded-contact EDM fault *)")
    a("    rSif_Ss1RampTimer_ms          : REAL := 0.0;            (* SS1 controlled deceleration timer [ms] *)")
    a("")

    a("    (* === PHASE 7: ROLLING 50-ROLL SPC BUFFERS & TELEMETRY COUNTERS === *)")
    a("    arSpcRollThick_um             : ARRAY[1..50] OF REAL;   (* Rolling 50-roll mean thickness history [um] *)")
    a("    arSpcRoll2Sigma_pct           : ARRAY[1..50] OF REAL;   (* Rolling 50-roll CD 2-sigma history [%] *)")
    a("    arSpcRollEvoh_pct             : ARRAY[1..50] OF REAL;   (* Rolling 50-roll EVOH layer share history [%] *)")
    a("    nSpcWriteIdx                  : INT := 1;               (* Ring buffer write pointer [1..50] *)")
    a("    nSpcSampleCount               : INT := 0;               (* Valid roll sample count [0..50] *)")
    a("    rTotalRunTime_s               : REAL := 0.0;            (* Total scheduled production time [s] *)")
    a("    rEffectiveRunTime_s           : REAL := 0.0;            (* Net Execute on-spec production time [s] *)")
    a("    rDowntime_s                   : REAL := 0.0;            (* Unplanned stop/abort downtime [s] *)")
    a("    rTotalPower_kW                : REAL := 0.0;            (* Summed 7-extruder + ancillary power [kW] *)")
    a("    dwTmpWord                     : DWORD := 16#00000000;   (* Scratch 32-bit packing register *)")
    a("    iIdx                          : INT := 0;               (* Loop index *)")
    a("    jIdx                          : INT := 0;               (* Secondary loop index *)")
    a("END_VAR")
    a("")

    return "\n".join(lines) + "\n"

if __name__ == "__main__":
    txt = generate_p1_vars()
    print(f"p1_vars length: {len(txt):,} chars")
