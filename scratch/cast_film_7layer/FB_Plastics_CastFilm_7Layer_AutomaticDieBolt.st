FUNCTION_BLOCK FB_Plastics_CastFilm_7Layer_AutomaticDieBolt
(*
 * ====================================================================================================================
 * CYBER-PHYSICAL SYSTEM SPECIFICATION: 7-LAYER HIGH-SPEED BARRIER CAST FILM EXTRUSION LINE
 * FUNCTION BLOCK: FB_Plastics_CastFilm_7Layer_AutomaticDieBolt
 * STANDARD COMPLIANCE: IEC 61131-3 (Ed. 3 Structured Text), OMAC PackML (ISA-TR88.00.02),
 *                      ANSI/ISA-18.2 Alarm Management, IEC 61508 SIL-3 / ISO 13849-1 Cat 4 PL e
 * ASSET ARCHITECTURE:
 *   - 7 Direct-Drive PMSM Co-Extruders (A: LLDPE Sealant, B: MAH-g-PE Tie, C: PA6 Structural,
 *     D: EVOH-32 Core Barrier, E: PA6 Structural, F: MAH-g-PE Tie, G: PP/LLDPE Outer Skin)
 *   - 7-Layer Combining Feedblock with Encapsulation Vanes & Gear-Pump Melt Metering
 *   - 2,800 [mm] Automatic Flat Die with 64 Thermal Expanding Die Bolts (B01..B64, 43.75 [mm] pitch)
 *   - 3-Chamber Negative-Pressure Vacuum Stabilization Box (< 20 [mbar] differential profile)
 *   - Water-Cooled Double-Shell Primary Chill Roll (18.0..35.0 [deg C]) + Non-Contact Electrostatic
 *     Edge Pinning (0.0..30.0 [kV] Dual-Side Electrodes)
 *   - Online Traversing X-Ray / Kr-85 Beta Radiometric Gauge + Multi-Layer IR EVOH Sensor (64 CD Lanes)
 *   - Discrete 8x8 LTI State-Space Luenberger Observer + Unrolled N=8 Receding-Horizon MPC + 5-Point CD Decoupler
 *   - Rolling 50-Roll Statistical Process Control (SPC Cp / Cpk) Quality Engine
 * ====================================================================================================================
 *)

VAR_INPUT
    (* === SYSTEM TIMING & GLOBAL OPERATOR COMMANDS === *)
    bEnableLine                   : BOOL := FALSE;          (* Master line control enable *)
    bSysTick10ms                  : BOOL := FALSE;          (* Deterministic 10 [ms] PLC scan clock pulse *)
    rScanTime_ms                  : REAL := 10.0;           (* Deterministic cyclic task period [ms] *)
    bCmd_Start                    : BOOL := FALSE;          (* PackML Start command pulse *)
    bCmd_Stop                     : BOOL := FALSE;          (* PackML Stop command pulse *)
    bCmd_Hold                     : BOOL := FALSE;          (* PackML Hold command pulse *)
    bCmd_Unhold                   : BOOL := FALSE;          (* PackML Unhold command pulse *)
    bCmd_Suspend                  : BOOL := FALSE;          (* PackML Suspend command pulse *)
    bCmd_Unsuspend                : BOOL := FALSE;          (* PackML Unsuspend command pulse *)
    bCmd_Reset                    : BOOL := FALSE;          (* PackML Reset command pulse *)
    bCmd_Abort                    : BOOL := FALSE;          (* PackML Abort command pulse *)
    bCmd_Clear                    : BOOL := FALSE;          (* PackML Clear command pulse *)
    bCmd_Complete                 : BOOL := FALSE;          (* PackML Complete roll batch command *)
    bCmd_AckAllAlarms             : BOOL := FALSE;          (* ISA-18.2 global operator alarm acknowledge *)
    bCmd_SafetyReset              : BOOL := FALSE;          (* Dual-edge validated safety relay reset pulse *)
    bAutoDieBoltEnable            : BOOL := TRUE;           (* Enable 64-zone automatic CD die bolt control *)
    bAutoMpcEnable                : BOOL := TRUE;           (* Enable N=8 receding-horizon MD/layer MPC *)
    bFlyingSpliceTrigger          : BOOL := FALSE;          (* Turret winder roll-end flying splice event *)
    rTargetThickness_um           : REAL := 120.0;          (* Target total 7-layer film gauge [um] *)
    rTargetEvohShare_pct          : REAL := 12.0;           (* Target core EVOH barrier layer percentage [%] *)
    rTargetLineSpeed_mpm          : REAL := 280.0;          (* Target primary chill roll line speed [m/min] *)
    rTargetThroughput_kgh         : REAL := 1650.0;         (* Target total 7-extruder mass rate [kg/h] *)
    rTargetDieWidth_mm            : REAL := 2800.0;         (* Effective melt curtain die slot width [mm] *)
    rTargetWebWidth_mm            : REAL := 2580.0;         (* Final trimmed web width after neck-in [mm] *)
    rSpecUpperLimit_um            : REAL := 124.5;          (* Film gauge Upper Specification Limit USL [um] *)
    rSpecLowerLimit_um            : REAL := 115.5;          (* Film gauge Lower Specification Limit LSL [um] *)

    (* === PHASE 1: 2oo3 TMR CRITICAL PROCESS SENSOR TRIADS === *)
    (* Triad 1: Feedblock Combined Core Melt Pressure [bar] *)
    rFbMeltPress_ChA_bar          : REAL := 145.0;          (* Feedblock melt pressure transducer Ch-A [bar] *)
    rFbMeltPress_ChB_bar          : REAL := 145.2;          (* Feedblock melt pressure transducer Ch-B [bar] *)
    rFbMeltPress_ChC_bar          : REAL := 144.9;          (* Feedblock melt pressure transducer Ch-C [bar] *)
    bFbMeltPress_ChA_Ok           : BOOL := TRUE;           (* Channel A HART/4-20mA health status *)
    bFbMeltPress_ChB_Ok           : BOOL := TRUE;           (* Channel B HART/4-20mA health status *)
    bFbMeltPress_ChC_Ok           : BOOL := TRUE;           (* Channel C HART/4-20mA health status *)

    (* Triad 2: Extruder D (EVOH Core) Die-Entry Melt Temperature [deg C] *)
    rEvohMeltTemp_ChA_C           : REAL := 218.0;          (* EVOH melt thermocouple Ch-A [deg C] *)
    rEvohMeltTemp_ChB_C           : REAL := 218.1;          (* EVOH melt thermocouple Ch-B [deg C] *)
    rEvohMeltTemp_ChC_C           : REAL := 217.9;          (* EVOH melt thermocouple Ch-C [deg C] *)
    bEvohMeltTemp_ChA_Ok          : BOOL := TRUE;           (* EVOH temp Ch-A sensor health *)
    bEvohMeltTemp_ChB_Ok          : BOOL := TRUE;           (* EVOH temp Ch-B sensor health *)
    bEvohMeltTemp_ChC_Ok          : BOOL := TRUE;           (* EVOH temp Ch-C sensor health *)

    (* Triad 3: Primary Vacuum Box Chamber-1 Negative Pressure [mbar] (< 20 [mbar] abs diff) *)
    rVacBoxCh1_ChA_mbar           : REAL := -12.5;          (* Vacuum box chamber-1 Pirani/capacitive Ch-A [mbar] *)
    rVacBoxCh1_ChB_mbar           : REAL := -12.4;          (* Vacuum box chamber-1 Pirani/capacitive Ch-B [mbar] *)
    rVacBoxCh1_ChC_mbar           : REAL := -12.6;          (* Vacuum box chamber-1 Pirani/capacitive Ch-C [mbar] *)
    bVacBoxCh1_ChA_Ok             : BOOL := TRUE;           (* Vacuum Ch-A transducer health *)
    bVacBoxCh1_ChB_Ok             : BOOL := TRUE;           (* Vacuum Ch-B transducer health *)
    bVacBoxCh1_ChC_Ok             : BOOL := TRUE;           (* Vacuum Ch-C transducer health *)

    (* Triad 4: Primary Chill Roll Web Line Speed Encoders [m/min] *)
    rChillSpeed_ChA_mpm           : REAL := 0.0;            (* Primary chill roll incremental encoder Ch-A [m/min] *)
    rChillSpeed_ChB_mpm           : REAL := 0.0;            (* Primary chill roll SinCos encoder Ch-B [m/min] *)
    rChillSpeed_ChC_mpm           : REAL := 0.0;            (* Secondary nip roll resolver Ch-C [m/min] *)
    bChillSpeed_ChA_Ok            : BOOL := TRUE;           (* Speed Ch-A encoder health *)
    bChillSpeed_ChB_Ok            : BOOL := TRUE;           (* Speed Ch-B encoder health *)
    bChillSpeed_ChC_Ok            : BOOL := TRUE;           (* Speed Ch-C encoder health *)

    (* Triad 5: Online X-Ray / Beta Gauge Mean Film Thickness [um] *)
    rGaugeThick_ChA_um            : REAL := 120.0;          (* X-Ray transmission gauge Ch-A mean [um] *)
    rGaugeThick_ChB_um            : REAL := 120.2;          (* Kr-85 Beta radiometric gauge Ch-B mean [um] *)
    rGaugeThick_ChC_um            : REAL := 119.9;          (* Optical interferometer backup Ch-C mean [um] *)
    bGaugeThick_ChA_Ok            : BOOL := TRUE;           (* Gauge Ch-A detector health *)
    bGaugeThick_ChB_Ok            : BOOL := TRUE;           (* Gauge Ch-B detector health *)
    bGaugeThick_ChC_Ok            : BOOL := TRUE;           (* Gauge Ch-C detector health *)

    (* Triad 6: Primary Chill Roll Cooling Water Supply Temperature [deg C] *)
    rChillWaterTemp_ChA_C         : REAL := 22.0;           (* Chill roll water Pt100 Ch-A [deg C] *)
    rChillWaterTemp_ChB_C         : REAL := 22.1;           (* Chill roll water Pt100 Ch-B [deg C] *)
    rChillWaterTemp_ChC_C         : REAL := 21.9;           (* Chill roll water Pt100 Ch-C [deg C] *)
    bChillWaterTemp_ChA_Ok        : BOOL := TRUE;           (* Water temp Ch-A Pt100 health *)
    bChillWaterTemp_ChB_Ok        : BOOL := TRUE;           (* Water temp Ch-B Pt100 health *)
    bChillWaterTemp_ChC_Ok        : BOOL := TRUE;           (* Water temp Ch-C Pt100 health *)

    (* === 7 DIRECT-DRIVE CO-EXTRUDER PROCESS INPUTS (A..G) === *)
    (* Extruder A: Inner Sealant mLLDPE (22.0 [%] nominal layer share) *)
    rExtA_ScrewSpeed_rpm        : REAL := 45.0;           (* Extruder A direct-drive PMSM speed [rpm] *)
    rExtA_Torque_pct            : REAL := 62.0;           (* Extruder A drive shaft torque [%] *)
    rExtA_MeltPress1_bar        : REAL := 210.0;          (* Extruder A screen-changer inlet pressure [bar] *)
    rExtA_MeltPress2_bar        : REAL := 192.0;          (* Extruder A gear-pump discharge pressure [bar] *)
    rExtA_MeltTemp_C            : REAL := 195.0;          (* Extruder A adapter melt temperature [deg C] *)
    rExtA_BarrelZone1_C         : REAL := 170.0;          (* Extruder A feed-throat barrel zone 1 [deg C] *)
    rExtA_BarrelZone2_C         : REAL := 185.0;          (* Extruder A compression barrel zone 2 [deg C] *)
    rExtA_BarrelZone3_C         : REAL := 195.0;          (* Extruder A metering barrel zone 3 [deg C] *)
    rExtA_GearPumpRpm           : REAL := 28.0;           (* Extruder A positive-displacement gear pump [rpm] *)
    rExtA_MassFlow_kgh          : REAL := 360.0;          (* Extruder A gravimetric loss-in-weight rate [kg/h] *)
    rExtA_TargetShare_pct       : REAL := 22.0;          (* Extruder A recipe layer share target [%] *)
    rExtA_HopperLevel_pct       : REAL := 78.0;           (* Extruder A gravimetric hopper fill level [%] *)
    rExtA_MotorPower_kW         : REAL := 42.0;           (* Extruder A PMSM electrical active power [kW] *)

    (* Extruder B: Inner Tie MAH-g-PE (6.0 [%] nominal layer share) *)
    rExtB_ScrewSpeed_rpm        : REAL := 45.0;           (* Extruder B direct-drive PMSM speed [rpm] *)
    rExtB_Torque_pct            : REAL := 62.0;           (* Extruder B drive shaft torque [%] *)
    rExtB_MeltPress1_bar        : REAL := 195.0;          (* Extruder B screen-changer inlet pressure [bar] *)
    rExtB_MeltPress2_bar        : REAL := 177.0;          (* Extruder B gear-pump discharge pressure [bar] *)
    rExtB_MeltTemp_C            : REAL := 205.0;          (* Extruder B adapter melt temperature [deg C] *)
    rExtB_BarrelZone1_C         : REAL := 180.0;          (* Extruder B feed-throat barrel zone 1 [deg C] *)
    rExtB_BarrelZone2_C         : REAL := 195.0;          (* Extruder B compression barrel zone 2 [deg C] *)
    rExtB_BarrelZone3_C         : REAL := 205.0;          (* Extruder B metering barrel zone 3 [deg C] *)
    rExtB_GearPumpRpm           : REAL := 28.0;           (* Extruder B positive-displacement gear pump [rpm] *)
    rExtB_MassFlow_kgh          : REAL := 99.0;          (* Extruder B gravimetric loss-in-weight rate [kg/h] *)
    rExtB_TargetShare_pct       : REAL := 6.0;          (* Extruder B recipe layer share target [%] *)
    rExtB_HopperLevel_pct       : REAL := 78.0;           (* Extruder B gravimetric hopper fill level [%] *)
    rExtB_MotorPower_kW         : REAL := 42.0;           (* Extruder B PMSM electrical active power [kW] *)

    (* Extruder C: Structural PA6 (17.0 [%] nominal layer share) *)
    rExtC_ScrewSpeed_rpm        : REAL := 45.0;           (* Extruder C direct-drive PMSM speed [rpm] *)
    rExtC_Torque_pct            : REAL := 62.0;           (* Extruder C drive shaft torque [%] *)
    rExtC_MeltPress1_bar        : REAL := 240.0;          (* Extruder C screen-changer inlet pressure [bar] *)
    rExtC_MeltPress2_bar        : REAL := 222.0;          (* Extruder C gear-pump discharge pressure [bar] *)
    rExtC_MeltTemp_C            : REAL := 248.0;          (* Extruder C adapter melt temperature [deg C] *)
    rExtC_BarrelZone1_C         : REAL := 223.0;          (* Extruder C feed-throat barrel zone 1 [deg C] *)
    rExtC_BarrelZone2_C         : REAL := 238.0;          (* Extruder C compression barrel zone 2 [deg C] *)
    rExtC_BarrelZone3_C         : REAL := 248.0;          (* Extruder C metering barrel zone 3 [deg C] *)
    rExtC_GearPumpRpm           : REAL := 28.0;           (* Extruder C positive-displacement gear pump [rpm] *)
    rExtC_MassFlow_kgh          : REAL := 280.5;          (* Extruder C gravimetric loss-in-weight rate [kg/h] *)
    rExtC_TargetShare_pct       : REAL := 17.0;          (* Extruder C recipe layer share target [%] *)
    rExtC_HopperLevel_pct       : REAL := 78.0;           (* Extruder C gravimetric hopper fill level [%] *)
    rExtC_MotorPower_kW         : REAL := 42.0;           (* Extruder C PMSM electrical active power [kW] *)

    (* Extruder D: Core Barrier EVOH-32 (12.0 [%] nominal layer share) *)
    rExtD_ScrewSpeed_rpm        : REAL := 45.0;           (* Extruder D direct-drive PMSM speed [rpm] *)
    rExtD_Torque_pct            : REAL := 62.0;           (* Extruder D drive shaft torque [%] *)
    rExtD_MeltPress1_bar        : REAL := 235.0;          (* Extruder D screen-changer inlet pressure [bar] *)
    rExtD_MeltPress2_bar        : REAL := 217.0;          (* Extruder D gear-pump discharge pressure [bar] *)
    rExtD_MeltTemp_C            : REAL := 218.0;          (* Extruder D adapter melt temperature [deg C] *)
    rExtD_BarrelZone1_C         : REAL := 193.0;          (* Extruder D feed-throat barrel zone 1 [deg C] *)
    rExtD_BarrelZone2_C         : REAL := 208.0;          (* Extruder D compression barrel zone 2 [deg C] *)
    rExtD_BarrelZone3_C         : REAL := 218.0;          (* Extruder D metering barrel zone 3 [deg C] *)
    rExtD_GearPumpRpm           : REAL := 28.0;           (* Extruder D positive-displacement gear pump [rpm] *)
    rExtD_MassFlow_kgh          : REAL := 198.0;          (* Extruder D gravimetric loss-in-weight rate [kg/h] *)
    rExtD_TargetShare_pct       : REAL := 12.0;          (* Extruder D recipe layer share target [%] *)
    rExtD_HopperLevel_pct       : REAL := 78.0;           (* Extruder D gravimetric hopper fill level [%] *)
    rExtD_MotorPower_kW         : REAL := 42.0;           (* Extruder D PMSM electrical active power [kW] *)

    (* Extruder E: Structural PA6 (17.0 [%] nominal layer share) *)
    rExtE_ScrewSpeed_rpm        : REAL := 45.0;           (* Extruder E direct-drive PMSM speed [rpm] *)
    rExtE_Torque_pct            : REAL := 62.0;           (* Extruder E drive shaft torque [%] *)
    rExtE_MeltPress1_bar        : REAL := 240.0;          (* Extruder E screen-changer inlet pressure [bar] *)
    rExtE_MeltPress2_bar        : REAL := 222.0;          (* Extruder E gear-pump discharge pressure [bar] *)
    rExtE_MeltTemp_C            : REAL := 248.0;          (* Extruder E adapter melt temperature [deg C] *)
    rExtE_BarrelZone1_C         : REAL := 223.0;          (* Extruder E feed-throat barrel zone 1 [deg C] *)
    rExtE_BarrelZone2_C         : REAL := 238.0;          (* Extruder E compression barrel zone 2 [deg C] *)
    rExtE_BarrelZone3_C         : REAL := 248.0;          (* Extruder E metering barrel zone 3 [deg C] *)
    rExtE_GearPumpRpm           : REAL := 28.0;           (* Extruder E positive-displacement gear pump [rpm] *)
    rExtE_MassFlow_kgh          : REAL := 280.5;          (* Extruder E gravimetric loss-in-weight rate [kg/h] *)
    rExtE_TargetShare_pct       : REAL := 17.0;          (* Extruder E recipe layer share target [%] *)
    rExtE_HopperLevel_pct       : REAL := 78.0;           (* Extruder E gravimetric hopper fill level [%] *)
    rExtE_MotorPower_kW         : REAL := 42.0;           (* Extruder E PMSM electrical active power [kW] *)

    (* Extruder F: Outer Tie MAH-g-PE (6.0 [%] nominal layer share) *)
    rExtF_ScrewSpeed_rpm        : REAL := 45.0;           (* Extruder F direct-drive PMSM speed [rpm] *)
    rExtF_Torque_pct            : REAL := 62.0;           (* Extruder F drive shaft torque [%] *)
    rExtF_MeltPress1_bar        : REAL := 195.0;          (* Extruder F screen-changer inlet pressure [bar] *)
    rExtF_MeltPress2_bar        : REAL := 177.0;          (* Extruder F gear-pump discharge pressure [bar] *)
    rExtF_MeltTemp_C            : REAL := 205.0;          (* Extruder F adapter melt temperature [deg C] *)
    rExtF_BarrelZone1_C         : REAL := 180.0;          (* Extruder F feed-throat barrel zone 1 [deg C] *)
    rExtF_BarrelZone2_C         : REAL := 195.0;          (* Extruder F compression barrel zone 2 [deg C] *)
    rExtF_BarrelZone3_C         : REAL := 205.0;          (* Extruder F metering barrel zone 3 [deg C] *)
    rExtF_GearPumpRpm           : REAL := 28.0;           (* Extruder F positive-displacement gear pump [rpm] *)
    rExtF_MassFlow_kgh          : REAL := 99.0;          (* Extruder F gravimetric loss-in-weight rate [kg/h] *)
    rExtF_TargetShare_pct       : REAL := 6.0;          (* Extruder F recipe layer share target [%] *)
    rExtF_HopperLevel_pct       : REAL := 78.0;           (* Extruder F gravimetric hopper fill level [%] *)
    rExtF_MotorPower_kW         : REAL := 42.0;           (* Extruder F PMSM electrical active power [kW] *)

    (* Extruder G: Outer Skin PP/LLDPE (20.0 [%] nominal layer share) *)
    rExtG_ScrewSpeed_rpm        : REAL := 45.0;           (* Extruder G direct-drive PMSM speed [rpm] *)
    rExtG_Torque_pct            : REAL := 62.0;           (* Extruder G drive shaft torque [%] *)
    rExtG_MeltPress1_bar        : REAL := 215.0;          (* Extruder G screen-changer inlet pressure [bar] *)
    rExtG_MeltPress2_bar        : REAL := 197.0;          (* Extruder G gear-pump discharge pressure [bar] *)
    rExtG_MeltTemp_C            : REAL := 212.0;          (* Extruder G adapter melt temperature [deg C] *)
    rExtG_BarrelZone1_C         : REAL := 187.0;          (* Extruder G feed-throat barrel zone 1 [deg C] *)
    rExtG_BarrelZone2_C         : REAL := 202.0;          (* Extruder G compression barrel zone 2 [deg C] *)
    rExtG_BarrelZone3_C         : REAL := 212.0;          (* Extruder G metering barrel zone 3 [deg C] *)
    rExtG_GearPumpRpm           : REAL := 28.0;           (* Extruder G positive-displacement gear pump [rpm] *)
    rExtG_MassFlow_kgh          : REAL := 333.0;          (* Extruder G gravimetric loss-in-weight rate [kg/h] *)
    rExtG_TargetShare_pct       : REAL := 20.0;          (* Extruder G recipe layer share target [%] *)
    rExtG_HopperLevel_pct       : REAL := 78.0;           (* Extruder G gravimetric hopper fill level [%] *)
    rExtG_MotorPower_kW         : REAL := 42.0;           (* Extruder G PMSM electrical active power [kW] *)

    (* === FEEDBLOCK, MULTI-CHAMBER VACUUM BOX, CHILL ROLL, ELECTROSTATIC PINNING & SCANNER === *)
    rFeedblockTemp_C              : REAL := 228.0;          (* 7-layer combining feedblock body temperature [deg C] *)
    rFeedblockDiffPress_bar       : REAL := 6.4;            (* Feedblock internal vane differential pressure [bar] *)
    rDieBodyMeanTemp_C            : REAL := 230.0;          (* 2,800 [mm] flat die manifold body mean temp [deg C] *)
    rVacBoxCh2_mbar               : REAL := -14.8;          (* Vacuum box chamber-2 stabilization pressure [mbar] *)
    rVacBoxCh3_mbar               : REAL := -9.6;           (* Vacuum box chamber-3 exit seal pressure [mbar] *)
    rVacBlowerSpeedFb_pct         : REAL := 64.0;           (* Vacuum centrifugal blower VFD speed feedback [%] *)
    rChillRollReturnTemp_C        : REAL := 24.8;           (* Primary chill roll water return temperature [deg C] *)
    rChillRollFlow_Lpm            : REAL := 980.0;          (* Primary chill roll cooling water flow rate [L/min] *)
    rSecondaryChillTemp_C         : REAL := 26.0;           (* Secondary polishing chill roll temperature [deg C] *)
    rElectroPinVoltLeft_kV        : REAL := 16.5;           (* Left edge non-contact electrostatic pinning [kV] *)
    rElectroPinCurrLeft_uA        : REAL := 420.0;          (* Left edge pinning corona discharge current [uA] *)
    rElectroPinVoltRight_kV       : REAL := 16.4;           (* Right edge non-contact electrostatic pinning [kV] *)
    rElectroPinCurrRight_uA       : REAL := 415.0;          (* Right edge pinning corona discharge current [uA] *)
    rWebTensionNip_N              : REAL := 410.0;          (* Chill-to-pull-roll web tension load cell [N] *)
    rMeasuredNeckIn_mm            : REAL := 110.0;          (* Measured total edge neck-in at chill roll [mm] *)
    rScannerPos_mm                : REAL := 1290.0;         (* Online X-Ray/Beta gauge C-frame head position [mm] *)
    bScannerScanComplete          : BOOL := FALSE;          (* Complete 64-lane CD scan frame ready pulse *)
    bScannerStdInProgress         : BOOL := FALSE;          (* Offline air-gap standardization calibration active *)
    rIrEvohLayerMeas_pct          : REAL := 12.0;           (* Multi-band IR sensor measured EVOH layer share [%] *)
    rFilmHaze_pct                 : REAL := 2.4;            (* Inline optical transmission haze measurement [%] *)
    arCdGaugeLane_um              : ARRAY[1..64] OF REAL;   (* 64-lane CD thickness profile from X-Ray/Beta gauge [um] *)
    arDieBoltCurrentFb_A          : ARRAY[1..64] OF REAL;   (* 64 thermal die bolt heater current feedback [A] *)
    arDieBoltTempFb_C             : ARRAY[1..64] OF REAL;   (* 64 die lip local zone temperature feedback [deg C] *)

    (* === ISO 13849-1 CAT 4 PL e DUAL-CHANNEL SAFETY INTERLOCK INPUTS === *)
    bSif01_EStop_ChA              : BOOL := TRUE;           (* SIF-01 E-Stop loop Ch-A NC contact (TRUE = healthy) *)
    bSif01_EStop_ChB              : BOOL := TRUE;           (* SIF-01 E-Stop loop Ch-B NC contact (TRUE = healthy) *)
    bSif02_OverPress_ChA          : BOOL := TRUE;           (* SIF-02 Melt pressure safety switch Ch-A (TRUE = safe) *)
    bSif02_OverPress_ChB          : BOOL := TRUE;           (* SIF-02 Melt pressure safety switch Ch-B (TRUE = safe) *)
    bSif03_RadShutter_ChA         : BOOL := TRUE;           (* SIF-03 X-Ray/Kr-85 shutter & interlock Ch-A *)
    bSif03_RadShutter_ChB         : BOOL := TRUE;           (* SIF-03 X-Ray/Kr-85 shutter & interlock Ch-B *)
    bSif04_HvPinSafe_ChA          : BOOL := TRUE;           (* SIF-04 30 [kV] HV enclosure & arc trip Ch-A *)
    bSif04_HvPinSafe_ChB          : BOOL := TRUE;           (* SIF-04 30 [kV] HV enclosure & arc trip Ch-B *)
    bSif05_NipGuard_ChA           : BOOL := TRUE;           (* SIF-05 Chill roll nip light curtain Ch-A *)
    bSif05_NipGuard_ChB           : BOOL := TRUE;           (* SIF-05 Chill roll nip light curtain Ch-B *)
    bSif06_EvohOverTemp_ChA       : BOOL := TRUE;           (* SIF-06 EVOH thermal decomposition cutout Ch-A *)
    bSif06_EvohOverTemp_ChB       : BOOL := TRUE;           (* SIF-06 EVOH thermal decomposition cutout Ch-B *)
    bSif_EdmContactorFb           : BOOL := TRUE;           (* External Device Monitoring (EDM) safety contactor NC *)
END_VAR

VAR_OUTPUT
    (* === PACKML FSM & LINE STATUS OUTPUTS === *)
    ePackML_State                 : INT := 2;               (* Current PackML 17-state machine enum [0..17] *)
    nPackML_SubStep               : INT := 0;               (* Deterministic sub-step index within active state *)
    bLineRunning                  : BOOL := FALSE;          (* Line in PackML EXECUTE (State 6) *)
    bLineReady                    : BOOL := FALSE;          (* Line thermal soak & interlocks satisfied *)
    bSafetyTripActive             : BOOL := FALSE;          (* Cat 4 PL e SIF trip latched *)
    bStoEnableOut                 : BOOL := FALSE;          (* Safe Torque Off (STO) hardware enable to 7 drives *)
    bSs1StopOut                   : BOOL := FALSE;          (* Safe Stop 1 (SS1) controlled ramp trigger *)
    bRadShutterPermit             : BOOL := FALSE;          (* X-Ray / Beta gauge source shutter open permit *)
    bHvPinEnableOut               : BOOL := FALSE;          (* Electrostatic pinning 30 [kV] PSU enable permit *)

    (* === 2oo3 TMR VOTED PROCESS VARIABLES & DEGRADATION FLAGS === *)
    rVotedFbMeltPress_bar         : REAL := 145.0;          (* 2oo3 voted feedblock melt pressure [bar] *)
    rVotedEvohMeltTemp_C          : REAL := 218.0;          (* 2oo3 voted EVOH core melt temperature [deg C] *)
    rVotedVacBoxCh1_mbar          : REAL := -12.5;          (* 2oo3 voted vacuum chamber-1 pressure [mbar] *)
    rVotedChillSpeed_mpm          : REAL := 0.0;            (* 2oo3 voted primary chill roll speed [m/min] *)
    rVotedGaugeThick_um           : REAL := 120.0;          (* 2oo3 voted mean film thickness [um] *)
    rVotedChillWaterTemp_C        : REAL := 22.0;           (* 2oo3 voted chill roll water supply temp [deg C] *)
    bTmrAnyDegraded               : BOOL := FALSE;          (* One or more TMR triads operating in 1oo2/1oo1 mode *)
    bTmrAnyFault                  : BOOL := FALSE;          (* Complete sensor triad failure detected *)

    (* === RECEDING-HORIZON MPC & 7-EXTRUDER ACTUATOR COMMANDS === *)
    rCmdExtA_GearPump_rpm         : REAL := 0.0;            (* Extruder A (Sealant) gear pump command [rpm] *)
    rCmdExtB_GearPump_rpm         : REAL := 0.0;            (* Extruder B (Inner Tie) gear pump command [rpm] *)
    rCmdExtC_GearPump_rpm         : REAL := 0.0;            (* Extruder C (PA6) gear pump command [rpm] *)
    rCmdExtD_GearPump_rpm         : REAL := 0.0;            (* Extruder D (EVOH Core) gear pump command [rpm] *)
    rCmdExtE_GearPump_rpm         : REAL := 0.0;            (* Extruder E (PA6) gear pump command [rpm] *)
    rCmdExtF_GearPump_rpm         : REAL := 0.0;            (* Extruder F (Outer Tie) gear pump command [rpm] *)
    rCmdExtG_GearPump_rpm         : REAL := 0.0;            (* Extruder G (Outer Skin) gear pump command [rpm] *)
    rCmdExtA_Screw_rpm            : REAL := 0.0;            (* Extruder A screw pressure-loop command [rpm] *)
    rCmdExtB_Screw_rpm            : REAL := 0.0;            (* Extruder B screw pressure-loop command [rpm] *)
    rCmdExtC_Screw_rpm            : REAL := 0.0;            (* Extruder C screw pressure-loop command [rpm] *)
    rCmdExtD_Screw_rpm            : REAL := 0.0;            (* Extruder D screw pressure-loop command [rpm] *)
    rCmdExtE_Screw_rpm            : REAL := 0.0;            (* Extruder E screw pressure-loop command [rpm] *)
    rCmdExtF_Screw_rpm            : REAL := 0.0;            (* Extruder F screw pressure-loop command [rpm] *)
    rCmdExtG_Screw_rpm            : REAL := 0.0;            (* Extruder G screw pressure-loop command [rpm] *)
    rCmdChillRollSpeed_mpm        : REAL := 0.0;            (* Primary chill roll haul-off speed command [m/min] *)
    rCmdVacBlowerSpeed_pct        : REAL := 0.0;            (* Vacuum box blower VFD speed command [%] *)
    rCmdVacBleedValve_pct         : REAL := 15.0;           (* Vacuum box precision bleed valve trim [%] *)
    rCmdChillWaterValve_pct       : REAL := 45.0;           (* Primary chill roll 3-way tempering valve [%] *)
    rCmdPinVoltLeft_kV            : REAL := 0.0;            (* Left edge electrostatic pinning voltage [kV] *)
    rCmdPinVoltRight_kV           : REAL := 0.0;            (* Right edge electrostatic pinning voltage [kV] *)
    rMpcObjectiveCost_J           : REAL := 0.0;            (* Current N=8 MPC receding-horizon quadratic cost [-] *)

    (* === 64 AUTOMATIC DIE BOLT THERMAL EXPANSION ACTUATOR COMMANDS === *)
    arCmdDieBoltDuty_pct          : ARRAY[1..64] OF REAL;   (* 64 die bolt SSR PWM heater duty commands [%] *)
    arEstDieBoltGap_um            : ARRAY[1..64] OF REAL;   (* Estimated die lip gap deflection per bolt [um] *)
    rCdProfileMean_um             : REAL := 120.0;          (* Computed 64-lane CD thickness mean [um] *)
    rCdProfile2Sigma_pct          : REAL := 0.0;            (* Cross-direction 2-sigma gauge tolerance [%] *)
    rCdProfileMaxErr_um           : REAL := 0.0;            (* Peak CD lane deviation from target [um] *)
    rDieBoltMeanDuty_pct          : REAL := 50.0;           (* Zero-mean balanced average bolt heater duty [%] *)

    (* === ISA-18.2 ALARMS, SPC QUALITY & 32-BIT BIT-PACKED TELEMETRY === *)
    bAlarmCritical                : BOOL := FALSE;          (* ISA-18.2 Priority 1 Critical alarm active *)
    bAlarmHigh                    : BOOL := FALSE;          (* ISA-18.2 Priority 2 High alarm active *)
    bAlarmMedium                  : BOOL := FALSE;          (* ISA-18.2 Priority 3 Medium alarm active *)
    nActiveAlarmCount             : INT := 0;               (* Count of unacknowledged/active ISA-18.2 alarms *)
    rSpcMeanThick_um              : REAL := 120.0;          (* Rolling 50-roll SPC grand average thickness [um] *)
    rSpcSigmaThick_um             : REAL := 0.5;            (* Rolling 50-roll SPC standard deviation [um] *)
    rSpcCp_Thick                  : REAL := 2.0;            (* Rolling 50-roll Process Capability Index Cp [-] *)
    rSpcCpk_Thick                 : REAL := 2.0;            (* Rolling 50-roll Process Capability Index Cpk [-] *)
    rSpecificEnergy_kWhkg         : REAL := 0.0;            (* Real-time line specific energy consumption [kWh/kg] *)
    rLineOee_pct                  : REAL := 0.0;            (* Computed Overall Equipment Effectiveness [%] *)
    dwDiagPackMLAndMode           : DWORD := 16#00000000;   (* 32-bit telemetry word 0: PackML & operating modes *)
    dwDiagTmrStatus               : DWORD := 16#00000000;   (* 32-bit telemetry word 1: 6 TMR triad health flags *)
    dwDiagExtrudersAB             : DWORD := 16#00000000;   (* 32-bit telemetry word 2: Extruders A-D health/alarms *)
    dwDiagExtrudersEFG            : DWORD := 16#00000000;   (* 32-bit telemetry word 3: Extruders E-G & Feedblock *)
    dwDiagDieBoltsLow             : DWORD := 16#00000000;   (* 32-bit telemetry word 4: Die Bolts 01..32 fault mask *)
    dwDiagDieBoltsHigh            : DWORD := 16#00000000;   (* 32-bit telemetry word 5: Die Bolts 33..64 fault mask *)
    dwDiagVacChillPin             : DWORD := 16#00000000;   (* 32-bit telemetry word 6: Vacuum, Chill Roll & Pinning *)
    dwDiagSafetySif               : DWORD := 16#00000000;   (* 32-bit telemetry word 7: Cat 4 PL e SIF & Scanner *)
END_VAR

VAR
    (* === EDGE DETECTION & TIMING === *)
    rDt_s                         : REAL := 0.010;          (* Cycle period in seconds [s] *)
    bPrevStartCmd                 : BOOL := FALSE;          (* Rising-edge latch for Start *)
    bPrevStopCmd                  : BOOL := FALSE;          (* Rising-edge latch for Stop *)
    bPrevResetCmd                 : BOOL := FALSE;          (* Rising-edge latch for Reset *)
    bPrevSpliceCmd                : BOOL := FALSE;          (* Rising-edge latch for flying splice *)
    bPrevScanDone                 : BOOL := FALSE;          (* Rising-edge latch for X-Ray/Beta scan frame *)
    bPrevSafetyReset              : BOOL := FALSE;          (* Rising-edge latch for safety reset *)
    rScanCycleCounter             : REAL := 0.0;            (* Monotonic runtime counter [s] *)
    nRollCounter                  : INT := 0;               (* Completed jumbo roll counter [-] *)

    (* === PHASE 1: 2oo3 TMR VOTING STRUCTURES (6 TRIADS) === *)
    (* Feedblock melt pressure [bar] TMR State *)
    Tmr1_FbPress_Mode            : INT := 0;               (* 0:2oo3, 1:1oo2_AB, 2:1oo2_BC, 3:1oo2_AC, 4:1oo1, 5:FAULT *)
    Tmr1_FbPress_Tol             : REAL := 2.5;            (* Discrepancy tolerance threshold *)
    Tmr1_FbPress_DiscTimerAB_ms  : REAL := 0.0;            (* A-B discrepancy dwell timer [ms] *)
    Tmr1_FbPress_DiscTimerBC_ms  : REAL := 0.0;            (* B-C discrepancy dwell timer [ms] *)
    Tmr1_FbPress_DiscTimerAC_ms  : REAL := 0.0;            (* A-C discrepancy dwell timer [ms] *)
    Tmr1_FbPress_FaultA          : BOOL := FALSE;          (* Discrepancy fault latched on Ch-A *)
    Tmr1_FbPress_FaultB          : BOOL := FALSE;          (* Discrepancy fault latched on Ch-B *)
    Tmr1_FbPress_FaultC          : BOOL := FALSE;          (* Discrepancy fault latched on Ch-C *)
    Tmr1_FbPress_LastValid       : REAL := 0.0;            (* Bumpless transfer hold value *)
    Tmr1_FbPress_PrevVoted       : REAL := 0.0;            (* Previous scan voted value for bumpless rate *)

    (* EVOH melt temperature [deg C] TMR State *)
    Tmr2_EvohTemp_Mode            : INT := 0;               (* 0:2oo3, 1:1oo2_AB, 2:1oo2_BC, 3:1oo2_AC, 4:1oo1, 5:FAULT *)
    Tmr2_EvohTemp_Tol             : REAL := 1.8;            (* Discrepancy tolerance threshold *)
    Tmr2_EvohTemp_DiscTimerAB_ms  : REAL := 0.0;            (* A-B discrepancy dwell timer [ms] *)
    Tmr2_EvohTemp_DiscTimerBC_ms  : REAL := 0.0;            (* B-C discrepancy dwell timer [ms] *)
    Tmr2_EvohTemp_DiscTimerAC_ms  : REAL := 0.0;            (* A-C discrepancy dwell timer [ms] *)
    Tmr2_EvohTemp_FaultA          : BOOL := FALSE;          (* Discrepancy fault latched on Ch-A *)
    Tmr2_EvohTemp_FaultB          : BOOL := FALSE;          (* Discrepancy fault latched on Ch-B *)
    Tmr2_EvohTemp_FaultC          : BOOL := FALSE;          (* Discrepancy fault latched on Ch-C *)
    Tmr2_EvohTemp_LastValid       : REAL := 0.0;            (* Bumpless transfer hold value *)
    Tmr2_EvohTemp_PrevVoted       : REAL := 0.0;            (* Previous scan voted value for bumpless rate *)

    (* Vacuum chamber-1 pressure [mbar] TMR State *)
    Tmr3_VacCh1_Mode            : INT := 0;               (* 0:2oo3, 1:1oo2_AB, 2:1oo2_BC, 3:1oo2_AC, 4:1oo1, 5:FAULT *)
    Tmr3_VacCh1_Tol             : REAL := 0.6;            (* Discrepancy tolerance threshold *)
    Tmr3_VacCh1_DiscTimerAB_ms  : REAL := 0.0;            (* A-B discrepancy dwell timer [ms] *)
    Tmr3_VacCh1_DiscTimerBC_ms  : REAL := 0.0;            (* B-C discrepancy dwell timer [ms] *)
    Tmr3_VacCh1_DiscTimerAC_ms  : REAL := 0.0;            (* A-C discrepancy dwell timer [ms] *)
    Tmr3_VacCh1_FaultA          : BOOL := FALSE;          (* Discrepancy fault latched on Ch-A *)
    Tmr3_VacCh1_FaultB          : BOOL := FALSE;          (* Discrepancy fault latched on Ch-B *)
    Tmr3_VacCh1_FaultC          : BOOL := FALSE;          (* Discrepancy fault latched on Ch-C *)
    Tmr3_VacCh1_LastValid       : REAL := 0.0;            (* Bumpless transfer hold value *)
    Tmr3_VacCh1_PrevVoted       : REAL := 0.0;            (* Previous scan voted value for bumpless rate *)

    (* Chill roll line speed [m/min] TMR State *)
    Tmr4_ChillSpd_Mode            : INT := 0;               (* 0:2oo3, 1:1oo2_AB, 2:1oo2_BC, 3:1oo2_AC, 4:1oo1, 5:FAULT *)
    Tmr4_ChillSpd_Tol             : REAL := 1.2;            (* Discrepancy tolerance threshold *)
    Tmr4_ChillSpd_DiscTimerAB_ms  : REAL := 0.0;            (* A-B discrepancy dwell timer [ms] *)
    Tmr4_ChillSpd_DiscTimerBC_ms  : REAL := 0.0;            (* B-C discrepancy dwell timer [ms] *)
    Tmr4_ChillSpd_DiscTimerAC_ms  : REAL := 0.0;            (* A-C discrepancy dwell timer [ms] *)
    Tmr4_ChillSpd_FaultA          : BOOL := FALSE;          (* Discrepancy fault latched on Ch-A *)
    Tmr4_ChillSpd_FaultB          : BOOL := FALSE;          (* Discrepancy fault latched on Ch-B *)
    Tmr4_ChillSpd_FaultC          : BOOL := FALSE;          (* Discrepancy fault latched on Ch-C *)
    Tmr4_ChillSpd_LastValid       : REAL := 0.0;            (* Bumpless transfer hold value *)
    Tmr4_ChillSpd_PrevVoted       : REAL := 0.0;            (* Previous scan voted value for bumpless rate *)

    (* X-Ray/Beta mean gauge [um] TMR State *)
    Tmr5_GaugeThk_Mode            : INT := 0;               (* 0:2oo3, 1:1oo2_AB, 2:1oo2_BC, 3:1oo2_AC, 4:1oo1, 5:FAULT *)
    Tmr5_GaugeThk_Tol             : REAL := 1.5;            (* Discrepancy tolerance threshold *)
    Tmr5_GaugeThk_DiscTimerAB_ms  : REAL := 0.0;            (* A-B discrepancy dwell timer [ms] *)
    Tmr5_GaugeThk_DiscTimerBC_ms  : REAL := 0.0;            (* B-C discrepancy dwell timer [ms] *)
    Tmr5_GaugeThk_DiscTimerAC_ms  : REAL := 0.0;            (* A-C discrepancy dwell timer [ms] *)
    Tmr5_GaugeThk_FaultA          : BOOL := FALSE;          (* Discrepancy fault latched on Ch-A *)
    Tmr5_GaugeThk_FaultB          : BOOL := FALSE;          (* Discrepancy fault latched on Ch-B *)
    Tmr5_GaugeThk_FaultC          : BOOL := FALSE;          (* Discrepancy fault latched on Ch-C *)
    Tmr5_GaugeThk_LastValid       : REAL := 0.0;            (* Bumpless transfer hold value *)
    Tmr5_GaugeThk_PrevVoted       : REAL := 0.0;            (* Previous scan voted value for bumpless rate *)

    (* Chill water supply temp [deg C] TMR State *)
    Tmr6_WaterTmp_Mode            : INT := 0;               (* 0:2oo3, 1:1oo2_AB, 2:1oo2_BC, 3:1oo2_AC, 4:1oo1, 5:FAULT *)
    Tmr6_WaterTmp_Tol             : REAL := 0.8;            (* Discrepancy tolerance threshold *)
    Tmr6_WaterTmp_DiscTimerAB_ms  : REAL := 0.0;            (* A-B discrepancy dwell timer [ms] *)
    Tmr6_WaterTmp_DiscTimerBC_ms  : REAL := 0.0;            (* B-C discrepancy dwell timer [ms] *)
    Tmr6_WaterTmp_DiscTimerAC_ms  : REAL := 0.0;            (* A-C discrepancy dwell timer [ms] *)
    Tmr6_WaterTmp_FaultA          : BOOL := FALSE;          (* Discrepancy fault latched on Ch-A *)
    Tmr6_WaterTmp_FaultB          : BOOL := FALSE;          (* Discrepancy fault latched on Ch-B *)
    Tmr6_WaterTmp_FaultC          : BOOL := FALSE;          (* Discrepancy fault latched on Ch-C *)
    Tmr6_WaterTmp_LastValid       : REAL := 0.0;            (* Bumpless transfer hold value *)
    Tmr6_WaterTmp_PrevVoted       : REAL := 0.0;            (* Previous scan voted value for bumpless rate *)

    (* === PHASE 2: 8x8 DISCRETE STATE-SPACE OBSERVER MATRICES (x[k+1] = A*x[k] + B*u[k] + L*(y - y_hat)) === *)
    (* States x1..x8: [dThick_um, dEvoh_pct, dFbPress_bar, dMeltTemp_C, dVac_mbar, dChillTemp_C, dWebTens_N, dPinVolt_kV] *)
    arX_State                     : ARRAY[1..8] OF REAL;    (* Estimated discrete state vector x[k] *)
    arX_Next                      : ARRAY[1..8] OF REAL;    (* Propagated state vector x[k+1] *)
    arU_Control                   : ARRAY[1..8] OF REAL;    (* Applied incremental control vector u[k] *)
    arY_Meas                      : ARRAY[1..8] OF REAL;    (* Normalized process measurement deviation vector y[k] *)
    arY_Hat                       : ARRAY[1..8] OF REAL;    (* Predicted output vector y_hat[k] *)
    arY_Innov                     : ARRAY[1..8] OF REAL;    (* Luenberger innovation residual e[k] = y[k] - y_hat[k] *)
    arX_Ref                       : ARRAY[1..8] OF REAL;    (* Target state deviation reference *)

    (* Discrete State Transition Matrix A (8x8) *)
    rA_1_1                    : REAL := +0.9420;        (* rA[1,1] element *)
    rA_1_2                    : REAL := +0.0150;        (* rA[1,2] element *)
    rA_1_3                    : REAL := +0.0280;        (* rA[1,3] element *)
    rA_1_4                    : REAL := -0.0120;        (* rA[1,4] element *)
    rA_1_5                    : REAL := +0.0090;        (* rA[1,5] element *)
    rA_1_6                    : REAL := +0.0040;        (* rA[1,6] element *)
    rA_1_7                    : REAL := -0.0220;        (* rA[1,7] element *)
    rA_1_8                    : REAL := +0.0050;        (* rA[1,8] element *)
    rA_2_1                    : REAL := +0.0080;        (* rA[2,1] element *)
    rA_2_2                    : REAL := +0.9250;        (* rA[2,2] element *)
    rA_2_3                    : REAL := +0.0190;        (* rA[2,3] element *)
    rA_2_4                    : REAL := -0.0140;        (* rA[2,4] element *)
    rA_2_5                    : REAL := +0.0000;        (* rA[2,5] element *)
    rA_2_6                    : REAL := +0.0000;        (* rA[2,6] element *)
    rA_2_7                    : REAL := -0.0060;        (* rA[2,7] element *)
    rA_2_8                    : REAL := +0.0000;        (* rA[2,8] element *)
    rA_3_1                    : REAL := +0.0120;        (* rA[3,1] element *)
    rA_3_2                    : REAL := +0.0110;        (* rA[3,2] element *)
    rA_3_3                    : REAL := +0.8950;        (* rA[3,3] element *)
    rA_3_4                    : REAL := -0.0450;        (* rA[3,4] element *)
    rA_3_5                    : REAL := +0.0020;        (* rA[3,5] element *)
    rA_3_6                    : REAL := +0.0000;        (* rA[3,6] element *)
    rA_3_7                    : REAL := +0.0040;        (* rA[3,7] element *)
    rA_3_8                    : REAL := +0.0000;        (* rA[3,8] element *)
    rA_4_1                    : REAL := +0.0000;        (* rA[4,1] element *)
    rA_4_2                    : REAL := +0.0020;        (* rA[4,2] element *)
    rA_4_3                    : REAL := +0.0180;        (* rA[4,3] element *)
    rA_4_4                    : REAL := +0.9680;        (* rA[4,4] element *)
    rA_4_5                    : REAL := +0.0000;        (* rA[4,5] element *)
    rA_4_6                    : REAL := -0.0030;        (* rA[4,6] element *)
    rA_4_7                    : REAL := +0.0000;        (* rA[4,7] element *)
    rA_4_8                    : REAL := +0.0000;        (* rA[4,8] element *)
    rA_5_1                    : REAL := +0.0030;        (* rA[5,1] element *)
    rA_5_2                    : REAL := +0.0000;        (* rA[5,2] element *)
    rA_5_3                    : REAL := +0.0000;        (* rA[5,3] element *)
    rA_5_4                    : REAL := +0.0040;        (* rA[5,4] element *)
    rA_5_5                    : REAL := +0.8800;        (* rA[5,5] element *)
    rA_5_6                    : REAL := +0.0020;        (* rA[5,6] element *)
    rA_5_7                    : REAL := +0.0070;        (* rA[5,7] element *)
    rA_5_8                    : REAL := +0.0080;        (* rA[5,8] element *)
    rA_6_1                    : REAL := +0.0040;        (* rA[6,1] element *)
    rA_6_2                    : REAL := +0.0000;        (* rA[6,2] element *)
    rA_6_3                    : REAL := +0.0000;        (* rA[6,3] element *)
    rA_6_4                    : REAL := +0.0240;        (* rA[6,4] element *)
    rA_6_5                    : REAL := -0.0050;        (* rA[6,5] element *)
    rA_6_6                    : REAL := +0.9550;        (* rA[6,6] element *)
    rA_6_7                    : REAL := +0.0000;        (* rA[6,7] element *)
    rA_6_8                    : REAL := +0.0000;        (* rA[6,8] element *)
    rA_7_1                    : REAL := -0.0180;        (* rA[7,1] element *)
    rA_7_2                    : REAL := +0.0000;        (* rA[7,2] element *)
    rA_7_3                    : REAL := +0.0060;        (* rA[7,3] element *)
    rA_7_4                    : REAL := -0.0190;        (* rA[7,4] element *)
    rA_7_5                    : REAL := +0.0140;        (* rA[7,5] element *)
    rA_7_6                    : REAL := -0.0080;        (* rA[7,6] element *)
    rA_7_7                    : REAL := +0.9100;        (* rA[7,7] element *)
    rA_7_8                    : REAL := +0.0120;        (* rA[7,8] element *)
    rA_8_1                    : REAL := +0.0020;        (* rA[8,1] element *)
    rA_8_2                    : REAL := +0.0000;        (* rA[8,2] element *)
    rA_8_3                    : REAL := +0.0000;        (* rA[8,3] element *)
    rA_8_4                    : REAL := -0.0050;        (* rA[8,4] element *)
    rA_8_5                    : REAL := +0.0110;        (* rA[8,5] element *)
    rA_8_6                    : REAL := +0.0000;        (* rA[8,6] element *)
    rA_8_7                    : REAL := +0.0090;        (* rA[8,7] element *)
    rA_8_8                    : REAL := +0.9300;        (* rA[8,8] element *)

    (* Discrete Input Coupling Matrix B (8x8) *)
    rB_1_1                    : REAL := +0.0720;        (* rB[1,1] element *)
    rB_1_2                    : REAL := +0.0140;        (* rB[1,2] element *)
    rB_1_3                    : REAL := -0.3850;        (* rB[1,3] element *)
    rB_1_4                    : REAL := -0.0450;        (* rB[1,4] element *)
    rB_1_5                    : REAL := +0.0080;        (* rB[1,5] element *)
    rB_1_6                    : REAL := +0.0020;        (* rB[1,6] element *)
    rB_1_7                    : REAL := -0.0050;        (* rB[1,7] element *)
    rB_1_8                    : REAL := +0.0030;        (* rB[1,8] element *)
    rB_2_1                    : REAL := -0.0110;        (* rB[2,1] element *)
    rB_2_2                    : REAL := +0.0880;        (* rB[2,2] element *)
    rB_2_3                    : REAL := -0.0040;        (* rB[2,3] element *)
    rB_2_4                    : REAL := +0.0000;        (* rB[2,4] element *)
    rB_2_5                    : REAL := +0.0000;        (* rB[2,5] element *)
    rB_2_6                    : REAL := +0.0000;        (* rB[2,6] element *)
    rB_2_7                    : REAL := -0.0030;        (* rB[2,7] element *)
    rB_2_8                    : REAL := +0.0000;        (* rB[2,8] element *)
    rB_3_1                    : REAL := +0.1150;        (* rB[3,1] element *)
    rB_3_2                    : REAL := +0.0320;        (* rB[3,2] element *)
    rB_3_3                    : REAL := +0.0080;        (* rB[3,3] element *)
    rB_3_4                    : REAL := -0.0220;        (* rB[3,4] element *)
    rB_3_5                    : REAL := +0.0000;        (* rB[3,5] element *)
    rB_3_6                    : REAL := +0.0000;        (* rB[3,6] element *)
    rB_3_7                    : REAL := -0.0180;        (* rB[3,7] element *)
    rB_3_8                    : REAL := +0.0000;        (* rB[3,8] element *)
    rB_4_1                    : REAL := +0.0140;        (* rB[4,1] element *)
    rB_4_2                    : REAL := +0.0040;        (* rB[4,2] element *)
    rB_4_3                    : REAL := +0.0000;        (* rB[4,3] element *)
    rB_4_4                    : REAL := +0.0190;        (* rB[4,4] element *)
    rB_4_5                    : REAL := +0.0000;        (* rB[4,5] element *)
    rB_4_6                    : REAL := -0.0040;        (* rB[4,6] element *)
    rB_4_7                    : REAL := +0.0650;        (* rB[4,7] element *)
    rB_4_8                    : REAL := +0.0000;        (* rB[4,8] element *)
    rB_5_1                    : REAL := +0.0000;        (* rB[5,1] element *)
    rB_5_2                    : REAL := +0.0000;        (* rB[5,2] element *)
    rB_5_3                    : REAL := -0.0180;        (* rB[5,3] element *)
    rB_5_4                    : REAL := +0.0000;        (* rB[5,4] element *)
    rB_5_5                    : REAL := -0.1450;        (* rB[5,5] element *)
    rB_5_6                    : REAL := +0.0000;        (* rB[5,6] element *)
    rB_5_7                    : REAL := +0.0000;        (* rB[5,7] element *)
    rB_5_8                    : REAL := +0.0090;        (* rB[5,8] element *)
    rB_6_1                    : REAL := +0.0050;        (* rB[6,1] element *)
    rB_6_2                    : REAL := +0.0000;        (* rB[6,2] element *)
    rB_6_3                    : REAL := +0.0120;        (* rB[6,3] element *)
    rB_6_4                    : REAL := +0.0030;        (* rB[6,4] element *)
    rB_6_5                    : REAL := +0.0000;        (* rB[6,5] element *)
    rB_6_6                    : REAL := -0.0920;        (* rB[6,6] element *)
    rB_6_7                    : REAL := +0.0040;        (* rB[6,7] element *)
    rB_6_8                    : REAL := +0.0000;        (* rB[6,8] element *)
    rB_7_1                    : REAL := -0.0160;        (* rB[7,1] element *)
    rB_7_2                    : REAL := +0.0000;        (* rB[7,2] element *)
    rB_7_3                    : REAL := +0.1250;        (* rB[7,3] element *)
    rB_7_4                    : REAL := +0.0000;        (* rB[7,4] element *)
    rB_7_5                    : REAL := +0.0150;        (* rB[7,5] element *)
    rB_7_6                    : REAL := -0.0060;        (* rB[7,6] element *)
    rB_7_7                    : REAL := +0.0000;        (* rB[7,7] element *)
    rB_7_8                    : REAL := +0.0180;        (* rB[7,8] element *)
    rB_8_1                    : REAL := +0.0000;        (* rB[8,1] element *)
    rB_8_2                    : REAL := +0.0000;        (* rB[8,2] element *)
    rB_8_3                    : REAL := -0.0090;        (* rB[8,3] element *)
    rB_8_4                    : REAL := +0.0000;        (* rB[8,4] element *)
    rB_8_5                    : REAL := +0.0080;        (* rB[8,5] element *)
    rB_8_6                    : REAL := +0.0000;        (* rB[8,6] element *)
    rB_8_7                    : REAL := +0.0000;        (* rB[8,7] element *)
    rB_8_8                    : REAL := +0.1100;        (* rB[8,8] element *)

    (* Output Observation Matrix C (8x8) *)
    rC_1_1                    : REAL := +1.0000;        (* rC[1,1] element *)
    rC_1_2                    : REAL := +0.0000;        (* rC[1,2] element *)
    rC_1_3                    : REAL := +0.0000;        (* rC[1,3] element *)
    rC_1_4                    : REAL := +0.0000;        (* rC[1,4] element *)
    rC_1_5                    : REAL := +0.0000;        (* rC[1,5] element *)
    rC_1_6                    : REAL := +0.0000;        (* rC[1,6] element *)
    rC_1_7                    : REAL := +0.0000;        (* rC[1,7] element *)
    rC_1_8                    : REAL := +0.0000;        (* rC[1,8] element *)
    rC_2_1                    : REAL := +0.0000;        (* rC[2,1] element *)
    rC_2_2                    : REAL := +1.0000;        (* rC[2,2] element *)
    rC_2_3                    : REAL := +0.0000;        (* rC[2,3] element *)
    rC_2_4                    : REAL := +0.0000;        (* rC[2,4] element *)
    rC_2_5                    : REAL := +0.0000;        (* rC[2,5] element *)
    rC_2_6                    : REAL := +0.0000;        (* rC[2,6] element *)
    rC_2_7                    : REAL := +0.0000;        (* rC[2,7] element *)
    rC_2_8                    : REAL := +0.0000;        (* rC[2,8] element *)
    rC_3_1                    : REAL := +0.0000;        (* rC[3,1] element *)
    rC_3_2                    : REAL := +0.0000;        (* rC[3,2] element *)
    rC_3_3                    : REAL := +1.0000;        (* rC[3,3] element *)
    rC_3_4                    : REAL := +0.0000;        (* rC[3,4] element *)
    rC_3_5                    : REAL := +0.0000;        (* rC[3,5] element *)
    rC_3_6                    : REAL := +0.0000;        (* rC[3,6] element *)
    rC_3_7                    : REAL := +0.0000;        (* rC[3,7] element *)
    rC_3_8                    : REAL := +0.0000;        (* rC[3,8] element *)
    rC_4_1                    : REAL := +0.0000;        (* rC[4,1] element *)
    rC_4_2                    : REAL := +0.0000;        (* rC[4,2] element *)
    rC_4_3                    : REAL := +0.0000;        (* rC[4,3] element *)
    rC_4_4                    : REAL := +1.0000;        (* rC[4,4] element *)
    rC_4_5                    : REAL := +0.0000;        (* rC[4,5] element *)
    rC_4_6                    : REAL := +0.0000;        (* rC[4,6] element *)
    rC_4_7                    : REAL := +0.0000;        (* rC[4,7] element *)
    rC_4_8                    : REAL := +0.0000;        (* rC[4,8] element *)
    rC_5_1                    : REAL := +0.0000;        (* rC[5,1] element *)
    rC_5_2                    : REAL := +0.0000;        (* rC[5,2] element *)
    rC_5_3                    : REAL := +0.0000;        (* rC[5,3] element *)
    rC_5_4                    : REAL := +0.0000;        (* rC[5,4] element *)
    rC_5_5                    : REAL := +1.0000;        (* rC[5,5] element *)
    rC_5_6                    : REAL := +0.0000;        (* rC[5,6] element *)
    rC_5_7                    : REAL := +0.0000;        (* rC[5,7] element *)
    rC_5_8                    : REAL := +0.0000;        (* rC[5,8] element *)
    rC_6_1                    : REAL := +0.0000;        (* rC[6,1] element *)
    rC_6_2                    : REAL := +0.0000;        (* rC[6,2] element *)
    rC_6_3                    : REAL := +0.0000;        (* rC[6,3] element *)
    rC_6_4                    : REAL := +0.0000;        (* rC[6,4] element *)
    rC_6_5                    : REAL := +0.0000;        (* rC[6,5] element *)
    rC_6_6                    : REAL := +1.0000;        (* rC[6,6] element *)
    rC_6_7                    : REAL := +0.0000;        (* rC[6,7] element *)
    rC_6_8                    : REAL := +0.0000;        (* rC[6,8] element *)
    rC_7_1                    : REAL := +0.0000;        (* rC[7,1] element *)
    rC_7_2                    : REAL := +0.0000;        (* rC[7,2] element *)
    rC_7_3                    : REAL := +0.0000;        (* rC[7,3] element *)
    rC_7_4                    : REAL := +0.0000;        (* rC[7,4] element *)
    rC_7_5                    : REAL := +0.0000;        (* rC[7,5] element *)
    rC_7_6                    : REAL := +0.0000;        (* rC[7,6] element *)
    rC_7_7                    : REAL := +1.0000;        (* rC[7,7] element *)
    rC_7_8                    : REAL := +0.0000;        (* rC[7,8] element *)
    rC_8_1                    : REAL := +0.0000;        (* rC[8,1] element *)
    rC_8_2                    : REAL := +0.0000;        (* rC[8,2] element *)
    rC_8_3                    : REAL := +0.0000;        (* rC[8,3] element *)
    rC_8_4                    : REAL := +0.0000;        (* rC[8,4] element *)
    rC_8_5                    : REAL := +0.0000;        (* rC[8,5] element *)
    rC_8_6                    : REAL := +0.0000;        (* rC[8,6] element *)
    rC_8_7                    : REAL := +0.0000;        (* rC[8,7] element *)
    rC_8_8                    : REAL := +1.0000;        (* rC[8,8] element *)

    (* Direct Feedthrough Matrix D (8x8) *)
    rD_1_1                    : REAL := +0.0050;        (* rD[1,1] element *)
    rD_1_2                    : REAL := +0.0000;        (* rD[1,2] element *)
    rD_1_3                    : REAL := -0.0120;        (* rD[1,3] element *)
    rD_1_4                    : REAL := +0.0000;        (* rD[1,4] element *)
    rD_1_5                    : REAL := +0.0000;        (* rD[1,5] element *)
    rD_1_6                    : REAL := +0.0000;        (* rD[1,6] element *)
    rD_1_7                    : REAL := +0.0000;        (* rD[1,7] element *)
    rD_1_8                    : REAL := +0.0000;        (* rD[1,8] element *)
    rD_2_1                    : REAL := +0.0000;        (* rD[2,1] element *)
    rD_2_2                    : REAL := +0.0040;        (* rD[2,2] element *)
    rD_2_3                    : REAL := +0.0000;        (* rD[2,3] element *)
    rD_2_4                    : REAL := +0.0000;        (* rD[2,4] element *)
    rD_2_5                    : REAL := +0.0000;        (* rD[2,5] element *)
    rD_2_6                    : REAL := +0.0000;        (* rD[2,6] element *)
    rD_2_7                    : REAL := +0.0000;        (* rD[2,7] element *)
    rD_2_8                    : REAL := +0.0000;        (* rD[2,8] element *)
    rD_3_1                    : REAL := +0.0180;        (* rD[3,1] element *)
    rD_3_2                    : REAL := +0.0050;        (* rD[3,2] element *)
    rD_3_3                    : REAL := +0.0000;        (* rD[3,3] element *)
    rD_3_4                    : REAL := +0.0000;        (* rD[3,4] element *)
    rD_3_5                    : REAL := +0.0000;        (* rD[3,5] element *)
    rD_3_6                    : REAL := +0.0000;        (* rD[3,6] element *)
    rD_3_7                    : REAL := +0.0000;        (* rD[3,7] element *)
    rD_3_8                    : REAL := +0.0000;        (* rD[3,8] element *)
    rD_4_1                    : REAL := +0.0000;        (* rD[4,1] element *)
    rD_4_2                    : REAL := +0.0000;        (* rD[4,2] element *)
    rD_4_3                    : REAL := +0.0000;        (* rD[4,3] element *)
    rD_4_4                    : REAL := +0.0020;        (* rD[4,4] element *)
    rD_4_5                    : REAL := +0.0000;        (* rD[4,5] element *)
    rD_4_6                    : REAL := +0.0000;        (* rD[4,6] element *)
    rD_4_7                    : REAL := +0.0080;        (* rD[4,7] element *)
    rD_4_8                    : REAL := +0.0000;        (* rD[4,8] element *)
    rD_5_1                    : REAL := +0.0000;        (* rD[5,1] element *)
    rD_5_2                    : REAL := +0.0000;        (* rD[5,2] element *)
    rD_5_3                    : REAL := +0.0000;        (* rD[5,3] element *)
    rD_5_4                    : REAL := +0.0000;        (* rD[5,4] element *)
    rD_5_5                    : REAL := -0.0150;        (* rD[5,5] element *)
    rD_5_6                    : REAL := +0.0000;        (* rD[5,6] element *)
    rD_5_7                    : REAL := +0.0000;        (* rD[5,7] element *)
    rD_5_8                    : REAL := +0.0000;        (* rD[5,8] element *)
    rD_6_1                    : REAL := +0.0000;        (* rD[6,1] element *)
    rD_6_2                    : REAL := +0.0000;        (* rD[6,2] element *)
    rD_6_3                    : REAL := +0.0000;        (* rD[6,3] element *)
    rD_6_4                    : REAL := +0.0000;        (* rD[6,4] element *)
    rD_6_5                    : REAL := +0.0000;        (* rD[6,5] element *)
    rD_6_6                    : REAL := -0.0100;        (* rD[6,6] element *)
    rD_6_7                    : REAL := +0.0000;        (* rD[6,7] element *)
    rD_6_8                    : REAL := +0.0000;        (* rD[6,8] element *)
    rD_7_1                    : REAL := +0.0000;        (* rD[7,1] element *)
    rD_7_2                    : REAL := +0.0000;        (* rD[7,2] element *)
    rD_7_3                    : REAL := +0.0200;        (* rD[7,3] element *)
    rD_7_4                    : REAL := +0.0000;        (* rD[7,4] element *)
    rD_7_5                    : REAL := +0.0000;        (* rD[7,5] element *)
    rD_7_6                    : REAL := +0.0000;        (* rD[7,6] element *)
    rD_7_7                    : REAL := +0.0000;        (* rD[7,7] element *)
    rD_7_8                    : REAL := +0.0000;        (* rD[7,8] element *)
    rD_8_1                    : REAL := +0.0000;        (* rD[8,1] element *)
    rD_8_2                    : REAL := +0.0000;        (* rD[8,2] element *)
    rD_8_3                    : REAL := +0.0000;        (* rD[8,3] element *)
    rD_8_4                    : REAL := +0.0000;        (* rD[8,4] element *)
    rD_8_5                    : REAL := +0.0000;        (* rD[8,5] element *)
    rD_8_6                    : REAL := +0.0000;        (* rD[8,6] element *)
    rD_8_7                    : REAL := +0.0000;        (* rD[8,7] element *)
    rD_8_8                    : REAL := +0.0250;        (* rD[8,8] element *)

    (* Luenberger Observer Gain Matrix L (8x8) *)
    rL_1_1                    : REAL := +0.4200;        (* rL[1,1] element *)
    rL_1_2                    : REAL := +0.0100;        (* rL[1,2] element *)
    rL_1_3                    : REAL := +0.0150;        (* rL[1,3] element *)
    rL_1_4                    : REAL := -0.0080;        (* rL[1,4] element *)
    rL_1_5                    : REAL := +0.0050;        (* rL[1,5] element *)
    rL_1_6                    : REAL := +0.0000;        (* rL[1,6] element *)
    rL_1_7                    : REAL := -0.0100;        (* rL[1,7] element *)
    rL_1_8                    : REAL := +0.0000;        (* rL[1,8] element *)
    rL_2_1                    : REAL := +0.0050;        (* rL[2,1] element *)
    rL_2_2                    : REAL := +0.3900;        (* rL[2,2] element *)
    rL_2_3                    : REAL := +0.0120;        (* rL[2,3] element *)
    rL_2_4                    : REAL := -0.0050;        (* rL[2,4] element *)
    rL_2_5                    : REAL := +0.0000;        (* rL[2,5] element *)
    rL_2_6                    : REAL := +0.0000;        (* rL[2,6] element *)
    rL_2_7                    : REAL := +0.0000;        (* rL[2,7] element *)
    rL_2_8                    : REAL := +0.0000;        (* rL[2,8] element *)
    rL_3_1                    : REAL := +0.0080;        (* rL[3,1] element *)
    rL_3_2                    : REAL := +0.0080;        (* rL[3,2] element *)
    rL_3_3                    : REAL := +0.4600;        (* rL[3,3] element *)
    rL_3_4                    : REAL := -0.0150;        (* rL[3,4] element *)
    rL_3_5                    : REAL := +0.0000;        (* rL[3,5] element *)
    rL_3_6                    : REAL := +0.0000;        (* rL[3,6] element *)
    rL_3_7                    : REAL := +0.0000;        (* rL[3,7] element *)
    rL_3_8                    : REAL := +0.0000;        (* rL[3,8] element *)
    rL_4_1                    : REAL := +0.0000;        (* rL[4,1] element *)
    rL_4_2                    : REAL := +0.0000;        (* rL[4,2] element *)
    rL_4_3                    : REAL := +0.0100;        (* rL[4,3] element *)
    rL_4_4                    : REAL := +0.3500;        (* rL[4,4] element *)
    rL_4_5                    : REAL := +0.0000;        (* rL[4,5] element *)
    rL_4_6                    : REAL := +0.0000;        (* rL[4,6] element *)
    rL_4_7                    : REAL := +0.0000;        (* rL[4,7] element *)
    rL_4_8                    : REAL := +0.0000;        (* rL[4,8] element *)
    rL_5_1                    : REAL := +0.0000;        (* rL[5,1] element *)
    rL_5_2                    : REAL := +0.0000;        (* rL[5,2] element *)
    rL_5_3                    : REAL := +0.0000;        (* rL[5,3] element *)
    rL_5_4                    : REAL := +0.0000;        (* rL[5,4] element *)
    rL_5_5                    : REAL := +0.4800;        (* rL[5,5] element *)
    rL_5_6                    : REAL := +0.0000;        (* rL[5,6] element *)
    rL_5_7                    : REAL := +0.0050;        (* rL[5,7] element *)
    rL_5_8                    : REAL := +0.0050;        (* rL[5,8] element *)
    rL_6_1                    : REAL := +0.0000;        (* rL[6,1] element *)
    rL_6_2                    : REAL := +0.0000;        (* rL[6,2] element *)
    rL_6_3                    : REAL := +0.0000;        (* rL[6,3] element *)
    rL_6_4                    : REAL := +0.0100;        (* rL[6,4] element *)
    rL_6_5                    : REAL := +0.0000;        (* rL[6,5] element *)
    rL_6_6                    : REAL := +0.3600;        (* rL[6,6] element *)
    rL_6_7                    : REAL := +0.0000;        (* rL[6,7] element *)
    rL_6_8                    : REAL := +0.0000;        (* rL[6,8] element *)
    rL_7_1                    : REAL := -0.0080;        (* rL[7,1] element *)
    rL_7_2                    : REAL := +0.0000;        (* rL[7,2] element *)
    rL_7_3                    : REAL := +0.0000;        (* rL[7,3] element *)
    rL_7_4                    : REAL := +0.0000;        (* rL[7,4] element *)
    rL_7_5                    : REAL := +0.0080;        (* rL[7,5] element *)
    rL_7_6                    : REAL := +0.0000;        (* rL[7,6] element *)
    rL_7_7                    : REAL := +0.4100;        (* rL[7,7] element *)
    rL_7_8                    : REAL := +0.0060;        (* rL[7,8] element *)
    rL_8_1                    : REAL := +0.0000;        (* rL[8,1] element *)
    rL_8_2                    : REAL := +0.0000;        (* rL[8,2] element *)
    rL_8_3                    : REAL := +0.0000;        (* rL[8,3] element *)
    rL_8_4                    : REAL := +0.0000;        (* rL[8,4] element *)
    rL_8_5                    : REAL := +0.0050;        (* rL[8,5] element *)
    rL_8_6                    : REAL := +0.0000;        (* rL[8,6] element *)
    rL_8_7                    : REAL := +0.0040;        (* rL[8,7] element *)
    rL_8_8                    : REAL := +0.4400;        (* rL[8,8] element *)

    (* === 7-EXTRUDER RHEOLOGY & FEEDBLOCK MELT VISCOSITY STATES === *)
    rExtA_ShearRate_1s         : REAL := 120.0;          (* Extruder A apparent wall shear rate [1/s] *)
    rExtA_AppVisc_Pas          : REAL := 650.0;          (* Extruder A Arrhenius-Cross viscosity [Pa*s] *)
    rExtA_ActualShare_pct      : REAL := 22.0;          (* Extruder A live gravimetric layer share [%] *)
    rExtA_PressErrInt          : REAL := 0.0;            (* Extruder A gear-pump inlet P integral [bar*s] *)
    rExtA_SpecEnergy_kWhkg     : REAL := 0.24;           (* Extruder A drive specific energy [kWh/kg] *)
    rExtB_ShearRate_1s         : REAL := 120.0;          (* Extruder B apparent wall shear rate [1/s] *)
    rExtB_AppVisc_Pas          : REAL := 650.0;          (* Extruder B Arrhenius-Cross viscosity [Pa*s] *)
    rExtB_ActualShare_pct      : REAL := 6.0;          (* Extruder B live gravimetric layer share [%] *)
    rExtB_PressErrInt          : REAL := 0.0;            (* Extruder B gear-pump inlet P integral [bar*s] *)
    rExtB_SpecEnergy_kWhkg     : REAL := 0.24;           (* Extruder B drive specific energy [kWh/kg] *)
    rExtC_ShearRate_1s         : REAL := 120.0;          (* Extruder C apparent wall shear rate [1/s] *)
    rExtC_AppVisc_Pas          : REAL := 650.0;          (* Extruder C Arrhenius-Cross viscosity [Pa*s] *)
    rExtC_ActualShare_pct      : REAL := 17.0;          (* Extruder C live gravimetric layer share [%] *)
    rExtC_PressErrInt          : REAL := 0.0;            (* Extruder C gear-pump inlet P integral [bar*s] *)
    rExtC_SpecEnergy_kWhkg     : REAL := 0.24;           (* Extruder C drive specific energy [kWh/kg] *)
    rExtD_ShearRate_1s         : REAL := 120.0;          (* Extruder D apparent wall shear rate [1/s] *)
    rExtD_AppVisc_Pas          : REAL := 650.0;          (* Extruder D Arrhenius-Cross viscosity [Pa*s] *)
    rExtD_ActualShare_pct      : REAL := 12.0;          (* Extruder D live gravimetric layer share [%] *)
    rExtD_PressErrInt          : REAL := 0.0;            (* Extruder D gear-pump inlet P integral [bar*s] *)
    rExtD_SpecEnergy_kWhkg     : REAL := 0.24;           (* Extruder D drive specific energy [kWh/kg] *)
    rExtE_ShearRate_1s         : REAL := 120.0;          (* Extruder E apparent wall shear rate [1/s] *)
    rExtE_AppVisc_Pas          : REAL := 650.0;          (* Extruder E Arrhenius-Cross viscosity [Pa*s] *)
    rExtE_ActualShare_pct      : REAL := 17.0;          (* Extruder E live gravimetric layer share [%] *)
    rExtE_PressErrInt          : REAL := 0.0;            (* Extruder E gear-pump inlet P integral [bar*s] *)
    rExtE_SpecEnergy_kWhkg     : REAL := 0.24;           (* Extruder E drive specific energy [kWh/kg] *)
    rExtF_ShearRate_1s         : REAL := 120.0;          (* Extruder F apparent wall shear rate [1/s] *)
    rExtF_AppVisc_Pas          : REAL := 650.0;          (* Extruder F Arrhenius-Cross viscosity [Pa*s] *)
    rExtF_ActualShare_pct      : REAL := 6.0;          (* Extruder F live gravimetric layer share [%] *)
    rExtF_PressErrInt          : REAL := 0.0;            (* Extruder F gear-pump inlet P integral [bar*s] *)
    rExtF_SpecEnergy_kWhkg     : REAL := 0.24;           (* Extruder F drive specific energy [kWh/kg] *)
    rExtG_ShearRate_1s         : REAL := 120.0;          (* Extruder G apparent wall shear rate [1/s] *)
    rExtG_AppVisc_Pas          : REAL := 650.0;          (* Extruder G Arrhenius-Cross viscosity [Pa*s] *)
    rExtG_ActualShare_pct      : REAL := 20.0;          (* Extruder G live gravimetric layer share [%] *)
    rExtG_PressErrInt          : REAL := 0.0;            (* Extruder G gear-pump inlet P integral [bar*s] *)
    rExtG_SpecEnergy_kWhkg     : REAL := 0.24;           (* Extruder G drive specific energy [kWh/kg] *)
    rTotalMassFlow_kgh            : REAL := 1650.0;         (* Summed 7-extruder actual mass throughput [kg/h] *)
    rEstDrawDownRatio             : REAL := 8.33;           (* Die-lip to final film draw-down ratio [-] *)
    rEstNeckInFactor              : REAL := 0.9214;         (* Web width shrinkage neck-in mapping ratio [-] *)

    (* === PHASE 3: RECEDING-HORIZON MPC (N=8) MATRICES Q, R, P & PGD VARIABLES === *)
    rQ_Diag_1                     : REAL := 18.00;          (* MPC state cost weight Q[1,1] *)
    rR_Diag_1                     : REAL := 1.80;          (* MPC control move weight R[1,1] *)
    rP_Term_1                     : REAL := 36.00;          (* MPC terminal Lyapunov cost P[1,1] *)
    rQ_Diag_2                     : REAL := 24.00;          (* MPC state cost weight Q[2,2] *)
    rR_Diag_2                     : REAL := 2.20;          (* MPC control move weight R[2,2] *)
    rP_Term_2                     : REAL := 48.00;          (* MPC terminal Lyapunov cost P[2,2] *)
    rQ_Diag_3                     : REAL := 6.50;          (* MPC state cost weight Q[3,3] *)
    rR_Diag_3                     : REAL := 3.50;          (* MPC control move weight R[3,3] *)
    rP_Term_3                     : REAL := 14.00;          (* MPC terminal Lyapunov cost P[3,3] *)
    rQ_Diag_4                     : REAL := 4.00;          (* MPC state cost weight Q[4,4] *)
    rR_Diag_4                     : REAL := 1.50;          (* MPC control move weight R[4,4] *)
    rP_Term_4                     : REAL := 9.00;          (* MPC terminal Lyapunov cost P[4,4] *)
    rQ_Diag_5                     : REAL := 10.00;          (* MPC state cost weight Q[5,5] *)
    rR_Diag_5                     : REAL := 1.40;          (* MPC control move weight R[5,5] *)
    rP_Term_5                     : REAL := 20.00;          (* MPC terminal Lyapunov cost P[5,5] *)
    rQ_Diag_6                     : REAL := 5.50;          (* MPC state cost weight Q[6,6] *)
    rR_Diag_6                     : REAL := 1.20;          (* MPC control move weight R[6,6] *)
    rP_Term_6                     : REAL := 12.00;          (* MPC terminal Lyapunov cost P[6,6] *)
    rQ_Diag_7                     : REAL := 4.50;          (* MPC state cost weight Q[7,7] *)
    rR_Diag_7                     : REAL := 2.00;          (* MPC control move weight R[7,7] *)
    rP_Term_7                     : REAL := 9.50;          (* MPC terminal Lyapunov cost P[7,7] *)
    rQ_Diag_8                     : REAL := 3.00;          (* MPC state cost weight Q[8,8] *)
    rR_Diag_8                     : REAL := 1.60;          (* MPC control move weight R[8,8] *)
    rP_Term_8                     : REAL := 6.50;          (* MPC terminal Lyapunov cost P[8,8] *)
    (* Unrolled N=8 MPC Trajectory Buffers (8 horizon steps x 8 states/inputs) *)
    rMpcX_H1_S1                  : REAL := 0.0;            (* MPC predicted state x1 at horizon step k=1 *)
    rMpcU_H1_I1                  : REAL := 0.0;            (* MPC control sequence u1 at horizon step k=1 *)
    rMpcGrad_H1_I1               : REAL := 0.0;            (* MPC cost gradient dJ/du1 at horizon step k=1 *)
    rMpcX_H1_S2                  : REAL := 0.0;            (* MPC predicted state x2 at horizon step k=1 *)
    rMpcU_H1_I2                  : REAL := 0.0;            (* MPC control sequence u2 at horizon step k=1 *)
    rMpcGrad_H1_I2               : REAL := 0.0;            (* MPC cost gradient dJ/du2 at horizon step k=1 *)
    rMpcX_H1_S3                  : REAL := 0.0;            (* MPC predicted state x3 at horizon step k=1 *)
    rMpcU_H1_I3                  : REAL := 0.0;            (* MPC control sequence u3 at horizon step k=1 *)
    rMpcGrad_H1_I3               : REAL := 0.0;            (* MPC cost gradient dJ/du3 at horizon step k=1 *)
    rMpcX_H1_S4                  : REAL := 0.0;            (* MPC predicted state x4 at horizon step k=1 *)
    rMpcU_H1_I4                  : REAL := 0.0;            (* MPC control sequence u4 at horizon step k=1 *)
    rMpcGrad_H1_I4               : REAL := 0.0;            (* MPC cost gradient dJ/du4 at horizon step k=1 *)
    rMpcX_H1_S5                  : REAL := 0.0;            (* MPC predicted state x5 at horizon step k=1 *)
    rMpcU_H1_I5                  : REAL := 0.0;            (* MPC control sequence u5 at horizon step k=1 *)
    rMpcGrad_H1_I5               : REAL := 0.0;            (* MPC cost gradient dJ/du5 at horizon step k=1 *)
    rMpcX_H1_S6                  : REAL := 0.0;            (* MPC predicted state x6 at horizon step k=1 *)
    rMpcU_H1_I6                  : REAL := 0.0;            (* MPC control sequence u6 at horizon step k=1 *)
    rMpcGrad_H1_I6               : REAL := 0.0;            (* MPC cost gradient dJ/du6 at horizon step k=1 *)
    rMpcX_H1_S7                  : REAL := 0.0;            (* MPC predicted state x7 at horizon step k=1 *)
    rMpcU_H1_I7                  : REAL := 0.0;            (* MPC control sequence u7 at horizon step k=1 *)
    rMpcGrad_H1_I7               : REAL := 0.0;            (* MPC cost gradient dJ/du7 at horizon step k=1 *)
    rMpcX_H1_S8                  : REAL := 0.0;            (* MPC predicted state x8 at horizon step k=1 *)
    rMpcU_H1_I8                  : REAL := 0.0;            (* MPC control sequence u8 at horizon step k=1 *)
    rMpcGrad_H1_I8               : REAL := 0.0;            (* MPC cost gradient dJ/du8 at horizon step k=1 *)
    rMpcX_H2_S1                  : REAL := 0.0;            (* MPC predicted state x1 at horizon step k=2 *)
    rMpcU_H2_I1                  : REAL := 0.0;            (* MPC control sequence u1 at horizon step k=2 *)
    rMpcGrad_H2_I1               : REAL := 0.0;            (* MPC cost gradient dJ/du1 at horizon step k=2 *)
    rMpcX_H2_S2                  : REAL := 0.0;            (* MPC predicted state x2 at horizon step k=2 *)
    rMpcU_H2_I2                  : REAL := 0.0;            (* MPC control sequence u2 at horizon step k=2 *)
    rMpcGrad_H2_I2               : REAL := 0.0;            (* MPC cost gradient dJ/du2 at horizon step k=2 *)
    rMpcX_H2_S3                  : REAL := 0.0;            (* MPC predicted state x3 at horizon step k=2 *)
    rMpcU_H2_I3                  : REAL := 0.0;            (* MPC control sequence u3 at horizon step k=2 *)
    rMpcGrad_H2_I3               : REAL := 0.0;            (* MPC cost gradient dJ/du3 at horizon step k=2 *)
    rMpcX_H2_S4                  : REAL := 0.0;            (* MPC predicted state x4 at horizon step k=2 *)
    rMpcU_H2_I4                  : REAL := 0.0;            (* MPC control sequence u4 at horizon step k=2 *)
    rMpcGrad_H2_I4               : REAL := 0.0;            (* MPC cost gradient dJ/du4 at horizon step k=2 *)
    rMpcX_H2_S5                  : REAL := 0.0;            (* MPC predicted state x5 at horizon step k=2 *)
    rMpcU_H2_I5                  : REAL := 0.0;            (* MPC control sequence u5 at horizon step k=2 *)
    rMpcGrad_H2_I5               : REAL := 0.0;            (* MPC cost gradient dJ/du5 at horizon step k=2 *)
    rMpcX_H2_S6                  : REAL := 0.0;            (* MPC predicted state x6 at horizon step k=2 *)
    rMpcU_H2_I6                  : REAL := 0.0;            (* MPC control sequence u6 at horizon step k=2 *)
    rMpcGrad_H2_I6               : REAL := 0.0;            (* MPC cost gradient dJ/du6 at horizon step k=2 *)
    rMpcX_H2_S7                  : REAL := 0.0;            (* MPC predicted state x7 at horizon step k=2 *)
    rMpcU_H2_I7                  : REAL := 0.0;            (* MPC control sequence u7 at horizon step k=2 *)
    rMpcGrad_H2_I7               : REAL := 0.0;            (* MPC cost gradient dJ/du7 at horizon step k=2 *)
    rMpcX_H2_S8                  : REAL := 0.0;            (* MPC predicted state x8 at horizon step k=2 *)
    rMpcU_H2_I8                  : REAL := 0.0;            (* MPC control sequence u8 at horizon step k=2 *)
    rMpcGrad_H2_I8               : REAL := 0.0;            (* MPC cost gradient dJ/du8 at horizon step k=2 *)
    rMpcX_H3_S1                  : REAL := 0.0;            (* MPC predicted state x1 at horizon step k=3 *)
    rMpcU_H3_I1                  : REAL := 0.0;            (* MPC control sequence u1 at horizon step k=3 *)
    rMpcGrad_H3_I1               : REAL := 0.0;            (* MPC cost gradient dJ/du1 at horizon step k=3 *)
    rMpcX_H3_S2                  : REAL := 0.0;            (* MPC predicted state x2 at horizon step k=3 *)
    rMpcU_H3_I2                  : REAL := 0.0;            (* MPC control sequence u2 at horizon step k=3 *)
    rMpcGrad_H3_I2               : REAL := 0.0;            (* MPC cost gradient dJ/du2 at horizon step k=3 *)
    rMpcX_H3_S3                  : REAL := 0.0;            (* MPC predicted state x3 at horizon step k=3 *)
    rMpcU_H3_I3                  : REAL := 0.0;            (* MPC control sequence u3 at horizon step k=3 *)
    rMpcGrad_H3_I3               : REAL := 0.0;            (* MPC cost gradient dJ/du3 at horizon step k=3 *)
    rMpcX_H3_S4                  : REAL := 0.0;            (* MPC predicted state x4 at horizon step k=3 *)
    rMpcU_H3_I4                  : REAL := 0.0;            (* MPC control sequence u4 at horizon step k=3 *)
    rMpcGrad_H3_I4               : REAL := 0.0;            (* MPC cost gradient dJ/du4 at horizon step k=3 *)
    rMpcX_H3_S5                  : REAL := 0.0;            (* MPC predicted state x5 at horizon step k=3 *)
    rMpcU_H3_I5                  : REAL := 0.0;            (* MPC control sequence u5 at horizon step k=3 *)
    rMpcGrad_H3_I5               : REAL := 0.0;            (* MPC cost gradient dJ/du5 at horizon step k=3 *)
    rMpcX_H3_S6                  : REAL := 0.0;            (* MPC predicted state x6 at horizon step k=3 *)
    rMpcU_H3_I6                  : REAL := 0.0;            (* MPC control sequence u6 at horizon step k=3 *)
    rMpcGrad_H3_I6               : REAL := 0.0;            (* MPC cost gradient dJ/du6 at horizon step k=3 *)
    rMpcX_H3_S7                  : REAL := 0.0;            (* MPC predicted state x7 at horizon step k=3 *)
    rMpcU_H3_I7                  : REAL := 0.0;            (* MPC control sequence u7 at horizon step k=3 *)
    rMpcGrad_H3_I7               : REAL := 0.0;            (* MPC cost gradient dJ/du7 at horizon step k=3 *)
    rMpcX_H3_S8                  : REAL := 0.0;            (* MPC predicted state x8 at horizon step k=3 *)
    rMpcU_H3_I8                  : REAL := 0.0;            (* MPC control sequence u8 at horizon step k=3 *)
    rMpcGrad_H3_I8               : REAL := 0.0;            (* MPC cost gradient dJ/du8 at horizon step k=3 *)
    rMpcX_H4_S1                  : REAL := 0.0;            (* MPC predicted state x1 at horizon step k=4 *)
    rMpcU_H4_I1                  : REAL := 0.0;            (* MPC control sequence u1 at horizon step k=4 *)
    rMpcGrad_H4_I1               : REAL := 0.0;            (* MPC cost gradient dJ/du1 at horizon step k=4 *)
    rMpcX_H4_S2                  : REAL := 0.0;            (* MPC predicted state x2 at horizon step k=4 *)
    rMpcU_H4_I2                  : REAL := 0.0;            (* MPC control sequence u2 at horizon step k=4 *)
    rMpcGrad_H4_I2               : REAL := 0.0;            (* MPC cost gradient dJ/du2 at horizon step k=4 *)
    rMpcX_H4_S3                  : REAL := 0.0;            (* MPC predicted state x3 at horizon step k=4 *)
    rMpcU_H4_I3                  : REAL := 0.0;            (* MPC control sequence u3 at horizon step k=4 *)
    rMpcGrad_H4_I3               : REAL := 0.0;            (* MPC cost gradient dJ/du3 at horizon step k=4 *)
    rMpcX_H4_S4                  : REAL := 0.0;            (* MPC predicted state x4 at horizon step k=4 *)
    rMpcU_H4_I4                  : REAL := 0.0;            (* MPC control sequence u4 at horizon step k=4 *)
    rMpcGrad_H4_I4               : REAL := 0.0;            (* MPC cost gradient dJ/du4 at horizon step k=4 *)
    rMpcX_H4_S5                  : REAL := 0.0;            (* MPC predicted state x5 at horizon step k=4 *)
    rMpcU_H4_I5                  : REAL := 0.0;            (* MPC control sequence u5 at horizon step k=4 *)
    rMpcGrad_H4_I5               : REAL := 0.0;            (* MPC cost gradient dJ/du5 at horizon step k=4 *)
    rMpcX_H4_S6                  : REAL := 0.0;            (* MPC predicted state x6 at horizon step k=4 *)
    rMpcU_H4_I6                  : REAL := 0.0;            (* MPC control sequence u6 at horizon step k=4 *)
    rMpcGrad_H4_I6               : REAL := 0.0;            (* MPC cost gradient dJ/du6 at horizon step k=4 *)
    rMpcX_H4_S7                  : REAL := 0.0;            (* MPC predicted state x7 at horizon step k=4 *)
    rMpcU_H4_I7                  : REAL := 0.0;            (* MPC control sequence u7 at horizon step k=4 *)
    rMpcGrad_H4_I7               : REAL := 0.0;            (* MPC cost gradient dJ/du7 at horizon step k=4 *)
    rMpcX_H4_S8                  : REAL := 0.0;            (* MPC predicted state x8 at horizon step k=4 *)
    rMpcU_H4_I8                  : REAL := 0.0;            (* MPC control sequence u8 at horizon step k=4 *)
    rMpcGrad_H4_I8               : REAL := 0.0;            (* MPC cost gradient dJ/du8 at horizon step k=4 *)
    rMpcX_H5_S1                  : REAL := 0.0;            (* MPC predicted state x1 at horizon step k=5 *)
    rMpcU_H5_I1                  : REAL := 0.0;            (* MPC control sequence u1 at horizon step k=5 *)
    rMpcGrad_H5_I1               : REAL := 0.0;            (* MPC cost gradient dJ/du1 at horizon step k=5 *)
    rMpcX_H5_S2                  : REAL := 0.0;            (* MPC predicted state x2 at horizon step k=5 *)
    rMpcU_H5_I2                  : REAL := 0.0;            (* MPC control sequence u2 at horizon step k=5 *)
    rMpcGrad_H5_I2               : REAL := 0.0;            (* MPC cost gradient dJ/du2 at horizon step k=5 *)
    rMpcX_H5_S3                  : REAL := 0.0;            (* MPC predicted state x3 at horizon step k=5 *)
    rMpcU_H5_I3                  : REAL := 0.0;            (* MPC control sequence u3 at horizon step k=5 *)
    rMpcGrad_H5_I3               : REAL := 0.0;            (* MPC cost gradient dJ/du3 at horizon step k=5 *)
    rMpcX_H5_S4                  : REAL := 0.0;            (* MPC predicted state x4 at horizon step k=5 *)
    rMpcU_H5_I4                  : REAL := 0.0;            (* MPC control sequence u4 at horizon step k=5 *)
    rMpcGrad_H5_I4               : REAL := 0.0;            (* MPC cost gradient dJ/du4 at horizon step k=5 *)
    rMpcX_H5_S5                  : REAL := 0.0;            (* MPC predicted state x5 at horizon step k=5 *)
    rMpcU_H5_I5                  : REAL := 0.0;            (* MPC control sequence u5 at horizon step k=5 *)
    rMpcGrad_H5_I5               : REAL := 0.0;            (* MPC cost gradient dJ/du5 at horizon step k=5 *)
    rMpcX_H5_S6                  : REAL := 0.0;            (* MPC predicted state x6 at horizon step k=5 *)
    rMpcU_H5_I6                  : REAL := 0.0;            (* MPC control sequence u6 at horizon step k=5 *)
    rMpcGrad_H5_I6               : REAL := 0.0;            (* MPC cost gradient dJ/du6 at horizon step k=5 *)
    rMpcX_H5_S7                  : REAL := 0.0;            (* MPC predicted state x7 at horizon step k=5 *)
    rMpcU_H5_I7                  : REAL := 0.0;            (* MPC control sequence u7 at horizon step k=5 *)
    rMpcGrad_H5_I7               : REAL := 0.0;            (* MPC cost gradient dJ/du7 at horizon step k=5 *)
    rMpcX_H5_S8                  : REAL := 0.0;            (* MPC predicted state x8 at horizon step k=5 *)
    rMpcU_H5_I8                  : REAL := 0.0;            (* MPC control sequence u8 at horizon step k=5 *)
    rMpcGrad_H5_I8               : REAL := 0.0;            (* MPC cost gradient dJ/du8 at horizon step k=5 *)
    rMpcX_H6_S1                  : REAL := 0.0;            (* MPC predicted state x1 at horizon step k=6 *)
    rMpcU_H6_I1                  : REAL := 0.0;            (* MPC control sequence u1 at horizon step k=6 *)
    rMpcGrad_H6_I1               : REAL := 0.0;            (* MPC cost gradient dJ/du1 at horizon step k=6 *)
    rMpcX_H6_S2                  : REAL := 0.0;            (* MPC predicted state x2 at horizon step k=6 *)
    rMpcU_H6_I2                  : REAL := 0.0;            (* MPC control sequence u2 at horizon step k=6 *)
    rMpcGrad_H6_I2               : REAL := 0.0;            (* MPC cost gradient dJ/du2 at horizon step k=6 *)
    rMpcX_H6_S3                  : REAL := 0.0;            (* MPC predicted state x3 at horizon step k=6 *)
    rMpcU_H6_I3                  : REAL := 0.0;            (* MPC control sequence u3 at horizon step k=6 *)
    rMpcGrad_H6_I3               : REAL := 0.0;            (* MPC cost gradient dJ/du3 at horizon step k=6 *)
    rMpcX_H6_S4                  : REAL := 0.0;            (* MPC predicted state x4 at horizon step k=6 *)
    rMpcU_H6_I4                  : REAL := 0.0;            (* MPC control sequence u4 at horizon step k=6 *)
    rMpcGrad_H6_I4               : REAL := 0.0;            (* MPC cost gradient dJ/du4 at horizon step k=6 *)
    rMpcX_H6_S5                  : REAL := 0.0;            (* MPC predicted state x5 at horizon step k=6 *)
    rMpcU_H6_I5                  : REAL := 0.0;            (* MPC control sequence u5 at horizon step k=6 *)
    rMpcGrad_H6_I5               : REAL := 0.0;            (* MPC cost gradient dJ/du5 at horizon step k=6 *)
    rMpcX_H6_S6                  : REAL := 0.0;            (* MPC predicted state x6 at horizon step k=6 *)
    rMpcU_H6_I6                  : REAL := 0.0;            (* MPC control sequence u6 at horizon step k=6 *)
    rMpcGrad_H6_I6               : REAL := 0.0;            (* MPC cost gradient dJ/du6 at horizon step k=6 *)
    rMpcX_H6_S7                  : REAL := 0.0;            (* MPC predicted state x7 at horizon step k=6 *)
    rMpcU_H6_I7                  : REAL := 0.0;            (* MPC control sequence u7 at horizon step k=6 *)
    rMpcGrad_H6_I7               : REAL := 0.0;            (* MPC cost gradient dJ/du7 at horizon step k=6 *)
    rMpcX_H6_S8                  : REAL := 0.0;            (* MPC predicted state x8 at horizon step k=6 *)
    rMpcU_H6_I8                  : REAL := 0.0;            (* MPC control sequence u8 at horizon step k=6 *)
    rMpcGrad_H6_I8               : REAL := 0.0;            (* MPC cost gradient dJ/du8 at horizon step k=6 *)
    rMpcX_H7_S1                  : REAL := 0.0;            (* MPC predicted state x1 at horizon step k=7 *)
    rMpcU_H7_I1                  : REAL := 0.0;            (* MPC control sequence u1 at horizon step k=7 *)
    rMpcGrad_H7_I1               : REAL := 0.0;            (* MPC cost gradient dJ/du1 at horizon step k=7 *)
    rMpcX_H7_S2                  : REAL := 0.0;            (* MPC predicted state x2 at horizon step k=7 *)
    rMpcU_H7_I2                  : REAL := 0.0;            (* MPC control sequence u2 at horizon step k=7 *)
    rMpcGrad_H7_I2               : REAL := 0.0;            (* MPC cost gradient dJ/du2 at horizon step k=7 *)
    rMpcX_H7_S3                  : REAL := 0.0;            (* MPC predicted state x3 at horizon step k=7 *)
    rMpcU_H7_I3                  : REAL := 0.0;            (* MPC control sequence u3 at horizon step k=7 *)
    rMpcGrad_H7_I3               : REAL := 0.0;            (* MPC cost gradient dJ/du3 at horizon step k=7 *)
    rMpcX_H7_S4                  : REAL := 0.0;            (* MPC predicted state x4 at horizon step k=7 *)
    rMpcU_H7_I4                  : REAL := 0.0;            (* MPC control sequence u4 at horizon step k=7 *)
    rMpcGrad_H7_I4               : REAL := 0.0;            (* MPC cost gradient dJ/du4 at horizon step k=7 *)
    rMpcX_H7_S5                  : REAL := 0.0;            (* MPC predicted state x5 at horizon step k=7 *)
    rMpcU_H7_I5                  : REAL := 0.0;            (* MPC control sequence u5 at horizon step k=7 *)
    rMpcGrad_H7_I5               : REAL := 0.0;            (* MPC cost gradient dJ/du5 at horizon step k=7 *)
    rMpcX_H7_S6                  : REAL := 0.0;            (* MPC predicted state x6 at horizon step k=7 *)
    rMpcU_H7_I6                  : REAL := 0.0;            (* MPC control sequence u6 at horizon step k=7 *)
    rMpcGrad_H7_I6               : REAL := 0.0;            (* MPC cost gradient dJ/du6 at horizon step k=7 *)
    rMpcX_H7_S7                  : REAL := 0.0;            (* MPC predicted state x7 at horizon step k=7 *)
    rMpcU_H7_I7                  : REAL := 0.0;            (* MPC control sequence u7 at horizon step k=7 *)
    rMpcGrad_H7_I7               : REAL := 0.0;            (* MPC cost gradient dJ/du7 at horizon step k=7 *)
    rMpcX_H7_S8                  : REAL := 0.0;            (* MPC predicted state x8 at horizon step k=7 *)
    rMpcU_H7_I8                  : REAL := 0.0;            (* MPC control sequence u8 at horizon step k=7 *)
    rMpcGrad_H7_I8               : REAL := 0.0;            (* MPC cost gradient dJ/du8 at horizon step k=7 *)
    rMpcX_H8_S1                  : REAL := 0.0;            (* MPC predicted state x1 at horizon step k=8 *)
    rMpcU_H8_I1                  : REAL := 0.0;            (* MPC control sequence u1 at horizon step k=8 *)
    rMpcGrad_H8_I1               : REAL := 0.0;            (* MPC cost gradient dJ/du1 at horizon step k=8 *)
    rMpcX_H8_S2                  : REAL := 0.0;            (* MPC predicted state x2 at horizon step k=8 *)
    rMpcU_H8_I2                  : REAL := 0.0;            (* MPC control sequence u2 at horizon step k=8 *)
    rMpcGrad_H8_I2               : REAL := 0.0;            (* MPC cost gradient dJ/du2 at horizon step k=8 *)
    rMpcX_H8_S3                  : REAL := 0.0;            (* MPC predicted state x3 at horizon step k=8 *)
    rMpcU_H8_I3                  : REAL := 0.0;            (* MPC control sequence u3 at horizon step k=8 *)
    rMpcGrad_H8_I3               : REAL := 0.0;            (* MPC cost gradient dJ/du3 at horizon step k=8 *)
    rMpcX_H8_S4                  : REAL := 0.0;            (* MPC predicted state x4 at horizon step k=8 *)
    rMpcU_H8_I4                  : REAL := 0.0;            (* MPC control sequence u4 at horizon step k=8 *)
    rMpcGrad_H8_I4               : REAL := 0.0;            (* MPC cost gradient dJ/du4 at horizon step k=8 *)
    rMpcX_H8_S5                  : REAL := 0.0;            (* MPC predicted state x5 at horizon step k=8 *)
    rMpcU_H8_I5                  : REAL := 0.0;            (* MPC control sequence u5 at horizon step k=8 *)
    rMpcGrad_H8_I5               : REAL := 0.0;            (* MPC cost gradient dJ/du5 at horizon step k=8 *)
    rMpcX_H8_S6                  : REAL := 0.0;            (* MPC predicted state x6 at horizon step k=8 *)
    rMpcU_H8_I6                  : REAL := 0.0;            (* MPC control sequence u6 at horizon step k=8 *)
    rMpcGrad_H8_I6               : REAL := 0.0;            (* MPC cost gradient dJ/du6 at horizon step k=8 *)
    rMpcX_H8_S7                  : REAL := 0.0;            (* MPC predicted state x7 at horizon step k=8 *)
    rMpcU_H8_I7                  : REAL := 0.0;            (* MPC control sequence u7 at horizon step k=8 *)
    rMpcGrad_H8_I7               : REAL := 0.0;            (* MPC cost gradient dJ/du7 at horizon step k=8 *)
    rMpcX_H8_S8                  : REAL := 0.0;            (* MPC predicted state x8 at horizon step k=8 *)
    rMpcU_H8_I8                  : REAL := 0.0;            (* MPC control sequence u8 at horizon step k=8 *)
    rMpcGrad_H8_I8               : REAL := 0.0;            (* MPC cost gradient dJ/du8 at horizon step k=8 *)
    arU_PrevApplied               : ARRAY[1..8] OF REAL;    (* Previous scan MPC control action for slew limits *)
    rMpcStepAlpha                 : REAL := 0.045;          (* Projected Gradient Descent step size alpha [-] *)

    (* === PHASE 3B: 64 AUTOMATIC DIE BOLT CONTROLLER & THERMAL DECOUPLING === *)
    rBoltKernel_Center            : REAL := 0.620;          (* Die bolt self-influence thermal kernel K[0] [-] *)
    rBoltKernel_Adj1              : REAL := 0.155;          (* Die bolt 1st neighbor thermal coupling K[+/-1] [-] *)
    rBoltKernel_Adj2              : REAL := 0.035;          (* Die bolt 2nd neighbor thermal coupling K[+/-2] [-] *)
    rBoltKp                       : REAL := 1.45;           (* Die bolt proportional gauge gain [%/um] *)
    rBoltKi                       : REAL := 0.035;          (* Die bolt integral anti-windup gain [%/um/s] *)
    rBoltKd                       : REAL := 0.25;           (* Die bolt derivative thermal lead gain [%/um*s] *)
    rBoltDeadband_um              : REAL := 0.35;           (* Gauge error deadband to suppress bolt chatter [um] *)
    rBoltBiasBase_pct             : REAL := 50.0;           (* Mid-range thermal expansion operating bias [%] *)
    rBoltThermalTimeConst_s       : REAL := 42.0;           (* Die bolt thermal expansion lag time constant [s] *)
    rBoltMaxLipTravel_um          : REAL := 320.0;          (* Maximum thermal bolt lip deflection stroke [um] *)
    arBoltErr_um                  : ARRAY[1..64] OF REAL;   (* 64 die bolt decoupled lane thickness errors [um] *)
    arBoltPrevErr_um              : ARRAY[1..64] OF REAL;   (* 64 die bolt previous scan errors [um] *)
    arBoltIntegral                : ARRAY[1..64] OF REAL;   (* 64 die bolt anti-windup integral states [%] *)
    arBoltRawDuty_pct             : ARRAY[1..64] OF REAL;   (* 64 die bolt pre-balanced SSR heater duties [%] *)
    arBoltThermalState_C          : ARRAY[1..64] OF REAL;   (* 64 die bolt estimated cartridge temperatures [deg C] *)
    abBoltFault                   : ARRAY[1..64] OF BOOL;   (* 64 die bolt open-circuit / over-current / OT faults *)
    nBoltFaultCount               : INT := 0;               (* Total count of faulted die bolt heater zones [-] *)
    rTmpSum                       : REAL := 0.0;            (* Scratch summation accumulator [-] *)
    rTmpVar                       : REAL := 0.0;            (* Scratch variance accumulator [-] *)
    rTmpStd                       : REAL := 0.0;            (* Scratch standard deviation [-] *)
    rTmpMeanShift                 : REAL := 0.0;            (* Zero-mean power balance offset [%] *)
    rTmpLaneErr                   : REAL := 0.0;            (* Scratch weighted lane gauge error [um] *)

    (* === PHASE 4: 17-STATE PACKML FSM TIMERS & TRANSITION LATCHES === *)
    rStateDwell_s                 : REAL := 0.0;            (* Time spent in current PackML state [s] *)
    rSubStepDwell_s               : REAL := 0.0;            (* Time spent in current PackML sub-step [s] *)
    bThermalSoakComplete          : BOOL := FALSE;          (* All 7 extruders, feedblock & die soaked within +/-2 [deg C] *)
    bVacuumPulldownOk             : BOOL := FALSE;          (* Multi-chamber vacuum box stabilized < 20 [mbar] *)
    bPinningEstablished           : BOOL := FALSE;          (* Dual-side electrostatic edge pinning corona active *)
    bScannerLocked                : BOOL := FALSE;          (* X-Ray/Beta gauge closed-loop profile tracking locked *)
    rRampFactor_pct               : REAL := 0.0;            (* Smooth S-curve startup/shutdown speed ramp [%] *)
    rSpliceTimer_s                : REAL := 0.0;            (* Flying splice tension stabilization timer [s] *)
    rScannerWatchdog_s            : REAL := 0.0;            (* X-Ray/Beta gauge scan-complete watchdog [s] *)

    (* === PHASE 5: ANSI/ISA-18.2 MULTI-TIER ALARM STRUCTURES === *)
    (* ISA-18.2 Alm01_FbOverPress: Feedblock Melt Pressure HH (Priority 1) *)
    Alm01_FbOverPress_Raw             : BOOL := FALSE;          (* Raw threshold violation *)
    Alm01_FbOverPress_OnTmr_ms        : REAL := 0.0;            (* On-delay debounce timer [ms] *)
    Alm01_FbOverPress_OffTmr_ms       : REAL := 0.0;            (* Off-delay clear debounce timer [ms] *)
    Alm01_FbOverPress_Active          : BOOL := FALSE;          (* Debounced active alarm state *)
    Alm01_FbOverPress_Acked           : BOOL := TRUE;           (* Operator acknowledged flag *)
    Alm01_FbOverPress_Shelved         : BOOL := FALSE;          (* Maintenance shelf flag *)
    Alm01_FbOverPress_Prio            : INT := 1;               (* ISA-18.2 priority 1:Crit, 2:High, 3:Med *)
    (* ISA-18.2 Alm02_FbLowPress: Feedblock Melt Pressure LL (Priority 2) *)
    Alm02_FbLowPress_Raw             : BOOL := FALSE;          (* Raw threshold violation *)
    Alm02_FbLowPress_OnTmr_ms        : REAL := 0.0;            (* On-delay debounce timer [ms] *)
    Alm02_FbLowPress_OffTmr_ms       : REAL := 0.0;            (* Off-delay clear debounce timer [ms] *)
    Alm02_FbLowPress_Active          : BOOL := FALSE;          (* Debounced active alarm state *)
    Alm02_FbLowPress_Acked           : BOOL := TRUE;           (* Operator acknowledged flag *)
    Alm02_FbLowPress_Shelved         : BOOL := FALSE;          (* Maintenance shelf flag *)
    Alm02_FbLowPress_Prio            : INT := 2;               (* ISA-18.2 priority 1:Crit, 2:High, 3:Med *)
    (* ISA-18.2 Alm03_EvohOverTemp: Extruder D EVOH Melt Temp HH (Priority 1) *)
    Alm03_EvohOverTemp_Raw             : BOOL := FALSE;          (* Raw threshold violation *)
    Alm03_EvohOverTemp_OnTmr_ms        : REAL := 0.0;            (* On-delay debounce timer [ms] *)
    Alm03_EvohOverTemp_OffTmr_ms       : REAL := 0.0;            (* Off-delay clear debounce timer [ms] *)
    Alm03_EvohOverTemp_Active          : BOOL := FALSE;          (* Debounced active alarm state *)
    Alm03_EvohOverTemp_Acked           : BOOL := TRUE;           (* Operator acknowledged flag *)
    Alm03_EvohOverTemp_Shelved         : BOOL := FALSE;          (* Maintenance shelf flag *)
    Alm03_EvohOverTemp_Prio            : INT := 1;               (* ISA-18.2 priority 1:Crit, 2:High, 3:Med *)
    (* ISA-18.2 Alm04_EvohUnderTemp: Extruder D EVOH Melt Temp LL (Priority 2) *)
    Alm04_EvohUnderTemp_Raw             : BOOL := FALSE;          (* Raw threshold violation *)
    Alm04_EvohUnderTemp_OnTmr_ms        : REAL := 0.0;            (* On-delay debounce timer [ms] *)
    Alm04_EvohUnderTemp_OffTmr_ms       : REAL := 0.0;            (* Off-delay clear debounce timer [ms] *)
    Alm04_EvohUnderTemp_Active          : BOOL := FALSE;          (* Debounced active alarm state *)
    Alm04_EvohUnderTemp_Acked           : BOOL := TRUE;           (* Operator acknowledged flag *)
    Alm04_EvohUnderTemp_Shelved         : BOOL := FALSE;          (* Maintenance shelf flag *)
    Alm04_EvohUnderTemp_Prio            : INT := 2;               (* ISA-18.2 priority 1:Crit, 2:High, 3:Med *)
    (* ISA-18.2 Alm05_VacBoxLoss: Vacuum Box Ch-1 Loss of Vacuum (Priority 2) *)
    Alm05_VacBoxLoss_Raw             : BOOL := FALSE;          (* Raw threshold violation *)
    Alm05_VacBoxLoss_OnTmr_ms        : REAL := 0.0;            (* On-delay debounce timer [ms] *)
    Alm05_VacBoxLoss_OffTmr_ms       : REAL := 0.0;            (* Off-delay clear debounce timer [ms] *)
    Alm05_VacBoxLoss_Active          : BOOL := FALSE;          (* Debounced active alarm state *)
    Alm05_VacBoxLoss_Acked           : BOOL := TRUE;           (* Operator acknowledged flag *)
    Alm05_VacBoxLoss_Shelved         : BOOL := FALSE;          (* Maintenance shelf flag *)
    Alm05_VacBoxLoss_Prio            : INT := 2;               (* ISA-18.2 priority 1:Crit, 2:High, 3:Med *)
    (* ISA-18.2 Alm06_VacBoxOverVac: Vacuum Box Ch-1 Over-Vacuum (Priority 3) *)
    Alm06_VacBoxOverVac_Raw             : BOOL := FALSE;          (* Raw threshold violation *)
    Alm06_VacBoxOverVac_OnTmr_ms        : REAL := 0.0;            (* On-delay debounce timer [ms] *)
    Alm06_VacBoxOverVac_OffTmr_ms       : REAL := 0.0;            (* Off-delay clear debounce timer [ms] *)
    Alm06_VacBoxOverVac_Active          : BOOL := FALSE;          (* Debounced active alarm state *)
    Alm06_VacBoxOverVac_Acked           : BOOL := TRUE;           (* Operator acknowledged flag *)
    Alm06_VacBoxOverVac_Shelved         : BOOL := FALSE;          (* Maintenance shelf flag *)
    Alm06_VacBoxOverVac_Prio            : INT := 3;               (* ISA-18.2 priority 1:Crit, 2:High, 3:Med *)
    (* ISA-18.2 Alm07_GaugeThickHH: Film Total Thickness HH (Priority 2) *)
    Alm07_GaugeThickHH_Raw             : BOOL := FALSE;          (* Raw threshold violation *)
    Alm07_GaugeThickHH_OnTmr_ms        : REAL := 0.0;            (* On-delay debounce timer [ms] *)
    Alm07_GaugeThickHH_OffTmr_ms       : REAL := 0.0;            (* Off-delay clear debounce timer [ms] *)
    Alm07_GaugeThickHH_Active          : BOOL := FALSE;          (* Debounced active alarm state *)
    Alm07_GaugeThickHH_Acked           : BOOL := TRUE;           (* Operator acknowledged flag *)
    Alm07_GaugeThickHH_Shelved         : BOOL := FALSE;          (* Maintenance shelf flag *)
    Alm07_GaugeThickHH_Prio            : INT := 2;               (* ISA-18.2 priority 1:Crit, 2:High, 3:Med *)
    (* ISA-18.2 Alm08_GaugeThickLL: Film Total Thickness LL (Priority 2) *)
    Alm08_GaugeThickLL_Raw             : BOOL := FALSE;          (* Raw threshold violation *)
    Alm08_GaugeThickLL_OnTmr_ms        : REAL := 0.0;            (* On-delay debounce timer [ms] *)
    Alm08_GaugeThickLL_OffTmr_ms       : REAL := 0.0;            (* Off-delay clear debounce timer [ms] *)
    Alm08_GaugeThickLL_Active          : BOOL := FALSE;          (* Debounced active alarm state *)
    Alm08_GaugeThickLL_Acked           : BOOL := TRUE;           (* Operator acknowledged flag *)
    Alm08_GaugeThickLL_Shelved         : BOOL := FALSE;          (* Maintenance shelf flag *)
    Alm08_GaugeThickLL_Prio            : INT := 2;               (* ISA-18.2 priority 1:Crit, 2:High, 3:Med *)
    (* ISA-18.2 Alm09_Cd2SigmaHigh: CD 2-Sigma Profile Uniformity High (Priority 2) *)
    Alm09_Cd2SigmaHigh_Raw             : BOOL := FALSE;          (* Raw threshold violation *)
    Alm09_Cd2SigmaHigh_OnTmr_ms        : REAL := 0.0;            (* On-delay debounce timer [ms] *)
    Alm09_Cd2SigmaHigh_OffTmr_ms       : REAL := 0.0;            (* Off-delay clear debounce timer [ms] *)
    Alm09_Cd2SigmaHigh_Active          : BOOL := FALSE;          (* Debounced active alarm state *)
    Alm09_Cd2SigmaHigh_Acked           : BOOL := TRUE;           (* Operator acknowledged flag *)
    Alm09_Cd2SigmaHigh_Shelved         : BOOL := FALSE;          (* Maintenance shelf flag *)
    Alm09_Cd2SigmaHigh_Prio            : INT := 2;               (* ISA-18.2 priority 1:Crit, 2:High, 3:Med *)
    (* ISA-18.2 Alm10_EvohShareDev: EVOH Core Barrier Layer Out-of-Spec (Priority 2) *)
    Alm10_EvohShareDev_Raw             : BOOL := FALSE;          (* Raw threshold violation *)
    Alm10_EvohShareDev_OnTmr_ms        : REAL := 0.0;            (* On-delay debounce timer [ms] *)
    Alm10_EvohShareDev_OffTmr_ms       : REAL := 0.0;            (* Off-delay clear debounce timer [ms] *)
    Alm10_EvohShareDev_Active          : BOOL := FALSE;          (* Debounced active alarm state *)
    Alm10_EvohShareDev_Acked           : BOOL := TRUE;           (* Operator acknowledged flag *)
    Alm10_EvohShareDev_Shelved         : BOOL := FALSE;          (* Maintenance shelf flag *)
    Alm10_EvohShareDev_Prio            : INT := 2;               (* ISA-18.2 priority 1:Crit, 2:High, 3:Med *)
    (* ISA-18.2 Alm11_ChillWaterHH: Primary Chill Roll Water Temp HH (Priority 2) *)
    Alm11_ChillWaterHH_Raw             : BOOL := FALSE;          (* Raw threshold violation *)
    Alm11_ChillWaterHH_OnTmr_ms        : REAL := 0.0;            (* On-delay debounce timer [ms] *)
    Alm11_ChillWaterHH_OffTmr_ms       : REAL := 0.0;            (* Off-delay clear debounce timer [ms] *)
    Alm11_ChillWaterHH_Active          : BOOL := FALSE;          (* Debounced active alarm state *)
    Alm11_ChillWaterHH_Acked           : BOOL := TRUE;           (* Operator acknowledged flag *)
    Alm11_ChillWaterHH_Shelved         : BOOL := FALSE;          (* Maintenance shelf flag *)
    Alm11_ChillWaterHH_Prio            : INT := 2;               (* ISA-18.2 priority 1:Crit, 2:High, 3:Med *)
    (* ISA-18.2 Alm12_ChillDeltaTHigh: Primary Chill Roll Delta-T High (Priority 3) *)
    Alm12_ChillDeltaTHigh_Raw             : BOOL := FALSE;          (* Raw threshold violation *)
    Alm12_ChillDeltaTHigh_OnTmr_ms        : REAL := 0.0;            (* On-delay debounce timer [ms] *)
    Alm12_ChillDeltaTHigh_OffTmr_ms       : REAL := 0.0;            (* Off-delay clear debounce timer [ms] *)
    Alm12_ChillDeltaTHigh_Active          : BOOL := FALSE;          (* Debounced active alarm state *)
    Alm12_ChillDeltaTHigh_Acked           : BOOL := TRUE;           (* Operator acknowledged flag *)
    Alm12_ChillDeltaTHigh_Shelved         : BOOL := FALSE;          (* Maintenance shelf flag *)
    Alm12_ChillDeltaTHigh_Prio            : INT := 3;               (* ISA-18.2 priority 1:Crit, 2:High, 3:Med *)
    (* ISA-18.2 Alm13_PinLeftArc: Left Electrostatic Pinning Corona Arc (Priority 1) *)
    Alm13_PinLeftArc_Raw             : BOOL := FALSE;          (* Raw threshold violation *)
    Alm13_PinLeftArc_OnTmr_ms        : REAL := 0.0;            (* On-delay debounce timer [ms] *)
    Alm13_PinLeftArc_OffTmr_ms       : REAL := 0.0;            (* Off-delay clear debounce timer [ms] *)
    Alm13_PinLeftArc_Active          : BOOL := FALSE;          (* Debounced active alarm state *)
    Alm13_PinLeftArc_Acked           : BOOL := TRUE;           (* Operator acknowledged flag *)
    Alm13_PinLeftArc_Shelved         : BOOL := FALSE;          (* Maintenance shelf flag *)
    Alm13_PinLeftArc_Prio            : INT := 1;               (* ISA-18.2 priority 1:Crit, 2:High, 3:Med *)
    (* ISA-18.2 Alm14_PinRightArc: Right Electrostatic Pinning Corona Arc (Priority 1) *)
    Alm14_PinRightArc_Raw             : BOOL := FALSE;          (* Raw threshold violation *)
    Alm14_PinRightArc_OnTmr_ms        : REAL := 0.0;            (* On-delay debounce timer [ms] *)
    Alm14_PinRightArc_OffTmr_ms       : REAL := 0.0;            (* Off-delay clear debounce timer [ms] *)
    Alm14_PinRightArc_Active          : BOOL := FALSE;          (* Debounced active alarm state *)
    Alm14_PinRightArc_Acked           : BOOL := TRUE;           (* Operator acknowledged flag *)
    Alm14_PinRightArc_Shelved         : BOOL := FALSE;          (* Maintenance shelf flag *)
    Alm14_PinRightArc_Prio            : INT := 1;               (* ISA-18.2 priority 1:Crit, 2:High, 3:Med *)
    (* ISA-18.2 Alm15_ExtTorqueHigh: Co-Extruder Motor Torque Overlimit (Priority 2) *)
    Alm15_ExtTorqueHigh_Raw             : BOOL := FALSE;          (* Raw threshold violation *)
    Alm15_ExtTorqueHigh_OnTmr_ms        : REAL := 0.0;            (* On-delay debounce timer [ms] *)
    Alm15_ExtTorqueHigh_OffTmr_ms       : REAL := 0.0;            (* Off-delay clear debounce timer [ms] *)
    Alm15_ExtTorqueHigh_Active          : BOOL := FALSE;          (* Debounced active alarm state *)
    Alm15_ExtTorqueHigh_Acked           : BOOL := TRUE;           (* Operator acknowledged flag *)
    Alm15_ExtTorqueHigh_Shelved         : BOOL := FALSE;          (* Maintenance shelf flag *)
    Alm15_ExtTorqueHigh_Prio            : INT := 2;               (* ISA-18.2 priority 1:Crit, 2:High, 3:Med *)
    (* ISA-18.2 Alm16_HopperStarve: Gravimetric Hopper Low Level (Priority 3) *)
    Alm16_HopperStarve_Raw             : BOOL := FALSE;          (* Raw threshold violation *)
    Alm16_HopperStarve_OnTmr_ms        : REAL := 0.0;            (* On-delay debounce timer [ms] *)
    Alm16_HopperStarve_OffTmr_ms       : REAL := 0.0;            (* Off-delay clear debounce timer [ms] *)
    Alm16_HopperStarve_Active          : BOOL := FALSE;          (* Debounced active alarm state *)
    Alm16_HopperStarve_Acked           : BOOL := TRUE;           (* Operator acknowledged flag *)
    Alm16_HopperStarve_Shelved         : BOOL := FALSE;          (* Maintenance shelf flag *)
    Alm16_HopperStarve_Prio            : INT := 3;               (* ISA-18.2 priority 1:Crit, 2:High, 3:Med *)
    (* ISA-18.2 Alm17_DieBoltFault: Automatic Die Bolt Heater Fault (Priority 3) *)
    Alm17_DieBoltFault_Raw             : BOOL := FALSE;          (* Raw threshold violation *)
    Alm17_DieBoltFault_OnTmr_ms        : REAL := 0.0;            (* On-delay debounce timer [ms] *)
    Alm17_DieBoltFault_OffTmr_ms       : REAL := 0.0;            (* Off-delay clear debounce timer [ms] *)
    Alm17_DieBoltFault_Active          : BOOL := FALSE;          (* Debounced active alarm state *)
    Alm17_DieBoltFault_Acked           : BOOL := TRUE;           (* Operator acknowledged flag *)
    Alm17_DieBoltFault_Shelved         : BOOL := FALSE;          (* Maintenance shelf flag *)
    Alm17_DieBoltFault_Prio            : INT := 3;               (* ISA-18.2 priority 1:Crit, 2:High, 3:Med *)
    (* ISA-18.2 Alm18_WebTensionHigh: Chill-to-Pull Web Tension HH (Priority 2) *)
    Alm18_WebTensionHigh_Raw             : BOOL := FALSE;          (* Raw threshold violation *)
    Alm18_WebTensionHigh_OnTmr_ms        : REAL := 0.0;            (* On-delay debounce timer [ms] *)
    Alm18_WebTensionHigh_OffTmr_ms       : REAL := 0.0;            (* Off-delay clear debounce timer [ms] *)
    Alm18_WebTensionHigh_Active          : BOOL := FALSE;          (* Debounced active alarm state *)
    Alm18_WebTensionHigh_Acked           : BOOL := TRUE;           (* Operator acknowledged flag *)
    Alm18_WebTensionHigh_Shelved         : BOOL := FALSE;          (* Maintenance shelf flag *)
    Alm18_WebTensionHigh_Prio            : INT := 2;               (* ISA-18.2 priority 1:Crit, 2:High, 3:Med *)
    (* ISA-18.2 Alm19_TmrDegraded: 2oo3 TMR Sensor Triad Degraded (Priority 3) *)
    Alm19_TmrDegraded_Raw             : BOOL := FALSE;          (* Raw threshold violation *)
    Alm19_TmrDegraded_OnTmr_ms        : REAL := 0.0;            (* On-delay debounce timer [ms] *)
    Alm19_TmrDegraded_OffTmr_ms       : REAL := 0.0;            (* Off-delay clear debounce timer [ms] *)
    Alm19_TmrDegraded_Active          : BOOL := FALSE;          (* Debounced active alarm state *)
    Alm19_TmrDegraded_Acked           : BOOL := TRUE;           (* Operator acknowledged flag *)
    Alm19_TmrDegraded_Shelved         : BOOL := FALSE;          (* Maintenance shelf flag *)
    Alm19_TmrDegraded_Prio            : INT := 3;               (* ISA-18.2 priority 1:Crit, 2:High, 3:Med *)
    (* ISA-18.2 Alm20_ScannerStale: X-Ray/Beta Gauge Scan Timeout (Priority 2) *)
    Alm20_ScannerStale_Raw             : BOOL := FALSE;          (* Raw threshold violation *)
    Alm20_ScannerStale_OnTmr_ms        : REAL := 0.0;            (* On-delay debounce timer [ms] *)
    Alm20_ScannerStale_OffTmr_ms       : REAL := 0.0;            (* Off-delay clear debounce timer [ms] *)
    Alm20_ScannerStale_Active          : BOOL := FALSE;          (* Debounced active alarm state *)
    Alm20_ScannerStale_Acked           : BOOL := TRUE;           (* Operator acknowledged flag *)
    Alm20_ScannerStale_Shelved         : BOOL := FALSE;          (* Maintenance shelf flag *)
    Alm20_ScannerStale_Prio            : INT := 2;               (* ISA-18.2 priority 1:Crit, 2:High, 3:Med *)

    (* === PHASE 6: ISO 13849-1 CAT 4 PL e SAFETY INSTRUMENTED FUNCTIONS (SIF-01..SIF-06) === *)
    rSif01_DiscTimer_ms           : REAL := 0.0;            (* SIF-01 dual-channel discrepancy timer [ms] *)
    bSif01_TripLatched            : BOOL := FALSE;          (* SIF-01 latched safety trip *)
    bSif01_DiscFault              : BOOL := FALSE;          (* SIF-01 Ch-A/Ch-B cross-monitoring fault *)
    rSif02_DiscTimer_ms           : REAL := 0.0;            (* SIF-02 dual-channel discrepancy timer [ms] *)
    bSif02_TripLatched            : BOOL := FALSE;          (* SIF-02 latched safety trip *)
    bSif02_DiscFault              : BOOL := FALSE;          (* SIF-02 Ch-A/Ch-B cross-monitoring fault *)
    rSif03_DiscTimer_ms           : REAL := 0.0;            (* SIF-03 dual-channel discrepancy timer [ms] *)
    bSif03_TripLatched            : BOOL := FALSE;          (* SIF-03 latched safety trip *)
    bSif03_DiscFault              : BOOL := FALSE;          (* SIF-03 Ch-A/Ch-B cross-monitoring fault *)
    rSif04_DiscTimer_ms           : REAL := 0.0;            (* SIF-04 dual-channel discrepancy timer [ms] *)
    bSif04_TripLatched            : BOOL := FALSE;          (* SIF-04 latched safety trip *)
    bSif04_DiscFault              : BOOL := FALSE;          (* SIF-04 Ch-A/Ch-B cross-monitoring fault *)
    rSif05_DiscTimer_ms           : REAL := 0.0;            (* SIF-05 dual-channel discrepancy timer [ms] *)
    bSif05_TripLatched            : BOOL := FALSE;          (* SIF-05 latched safety trip *)
    bSif05_DiscFault              : BOOL := FALSE;          (* SIF-05 Ch-A/Ch-B cross-monitoring fault *)
    rSif06_DiscTimer_ms           : REAL := 0.0;            (* SIF-06 dual-channel discrepancy timer [ms] *)
    bSif06_TripLatched            : BOOL := FALSE;          (* SIF-06 latched safety trip *)
    bSif06_DiscFault              : BOOL := FALSE;          (* SIF-06 Ch-A/Ch-B cross-monitoring fault *)
    rSif_EdmTimer_ms              : REAL := 0.0;            (* Safety contactor EDM discrepancy timer [ms] *)
    bSif_EdmFault                 : BOOL := FALSE;          (* Safety contactor welded-contact EDM fault *)
    rSif_Ss1RampTimer_ms          : REAL := 0.0;            (* SS1 controlled deceleration timer [ms] *)

    (* === PHASE 7: ROLLING 50-ROLL SPC BUFFERS & TELEMETRY COUNTERS === *)
    arSpcRollThick_um             : ARRAY[1..50] OF REAL;   (* Rolling 50-roll mean thickness history [um] *)
    arSpcRoll2Sigma_pct           : ARRAY[1..50] OF REAL;   (* Rolling 50-roll CD 2-sigma history [%] *)
    arSpcRollEvoh_pct             : ARRAY[1..50] OF REAL;   (* Rolling 50-roll EVOH layer share history [%] *)
    nSpcWriteIdx                  : INT := 1;               (* Ring buffer write pointer [1..50] *)
    nSpcSampleCount               : INT := 0;               (* Valid roll sample count [0..50] *)
    rTotalRunTime_s               : REAL := 0.0;            (* Total scheduled production time [s] *)
    rEffectiveRunTime_s           : REAL := 0.0;            (* Net Execute on-spec production time [s] *)
    rDowntime_s                   : REAL := 0.0;            (* Unplanned stop/abort downtime [s] *)
    rTotalPower_kW                : REAL := 0.0;            (* Summed 7-extruder + ancillary power [kW] *)
    dwTmpWord                     : DWORD := 16#00000000;   (* Scratch 32-bit packing register *)
    iIdx                          : INT := 0;               (* Loop index *)
    jIdx                          : INT := 0;               (* Secondary loop index *)
END_VAR
(* ============================================================================================================ *)
(* === PHASE 1: MULTI-CHANNEL 2oo3 TMR SENSOR VOTING WITH DISCREPANCY TIMERS & BUMPLESS DEGRADATION === *)
(* ============================================================================================================ *)
(* Convert deterministic scan time from [ms] to [s] and increment monotonic uptime counter *)
IF rScanTime_ms < 1.0 THEN
    rDt_s := 0.001;
ELSE
    rDt_s := rScanTime_ms / 1000.0;
END_IF;
rScanCycleCounter := rScanCycleCounter + rDt_s;

bTmrAnyDegraded := FALSE;
bTmrAnyFault := FALSE;

(* --- TMR Triad 1: Feedblock Core Melt Pressure [bar] --- *)
(* Step 1.1.1: Range sanity & hardware channel health validation *)
Tmr1_FbPress_FaultA := (NOT bFbMeltPress_ChA_Ok) OR (rFbMeltPress_ChA_bar < 0.0) OR (rFbMeltPress_ChA_bar > 420.0);
Tmr1_FbPress_FaultB := (NOT bFbMeltPress_ChB_Ok) OR (rFbMeltPress_ChB_bar < 0.0) OR (rFbMeltPress_ChB_bar > 420.0);
Tmr1_FbPress_FaultC := (NOT bFbMeltPress_ChC_Ok) OR (rFbMeltPress_ChC_bar < 0.0) OR (rFbMeltPress_ChC_bar > 420.0);

(* Step 1.1.2: Pairwise discrepancy evaluation with deterministic dwell timers [500.0 ms] *)
IF (NOT Tmr1_FbPress_FaultA) AND (NOT Tmr1_FbPress_FaultB) AND (ABS(rFbMeltPress_ChA_bar - rFbMeltPress_ChB_bar) > Tmr1_FbPress_Tol) THEN
    Tmr1_FbPress_DiscTimerAB_ms := Tmr1_FbPress_DiscTimerAB_ms + rScanTime_ms;
ELSE
    Tmr1_FbPress_DiscTimerAB_ms := 0.0;
END_IF;
IF (NOT Tmr1_FbPress_FaultB) AND (NOT Tmr1_FbPress_FaultC) AND (ABS(rFbMeltPress_ChB_bar - rFbMeltPress_ChC_bar) > Tmr1_FbPress_Tol) THEN
    Tmr1_FbPress_DiscTimerBC_ms := Tmr1_FbPress_DiscTimerBC_ms + rScanTime_ms;
ELSE
    Tmr1_FbPress_DiscTimerBC_ms := 0.0;
END_IF;
IF (NOT Tmr1_FbPress_FaultA) AND (NOT Tmr1_FbPress_FaultC) AND (ABS(rFbMeltPress_ChA_bar - rFbMeltPress_ChC_bar) > Tmr1_FbPress_Tol) THEN
    Tmr1_FbPress_DiscTimerAC_ms := Tmr1_FbPress_DiscTimerAC_ms + rScanTime_ms;
ELSE
    Tmr1_FbPress_DiscTimerAC_ms := 0.0;
END_IF;

(* Step 1.1.3: Isolate single-channel outlier when two channels agree *)
IF (Tmr1_FbPress_DiscTimerAB_ms >= 500.0) AND (Tmr1_FbPress_DiscTimerAC_ms >= 500.0) AND (Tmr1_FbPress_DiscTimerBC_ms < 500.0) THEN
    Tmr1_FbPress_FaultA := TRUE;
END_IF;
IF (Tmr1_FbPress_DiscTimerAB_ms >= 500.0) AND (Tmr1_FbPress_DiscTimerBC_ms >= 500.0) AND (Tmr1_FbPress_DiscTimerAC_ms < 500.0) THEN
    Tmr1_FbPress_FaultB := TRUE;
END_IF;
IF (Tmr1_FbPress_DiscTimerAC_ms >= 500.0) AND (Tmr1_FbPress_DiscTimerBC_ms >= 500.0) AND (Tmr1_FbPress_DiscTimerAB_ms < 500.0) THEN
    Tmr1_FbPress_FaultC := TRUE;
END_IF;

(* Step 1.1.4: Mode arbitration & bumpless median/average selection *)
Tmr1_FbPress_PrevVoted := rVotedFbMeltPress_bar;
IF (NOT Tmr1_FbPress_FaultA) AND (NOT Tmr1_FbPress_FaultB) AND (NOT Tmr1_FbPress_FaultC) THEN
    Tmr1_FbPress_Mode := 0; (* Full 2oo3 Median Voting *)
    IF ((rFbMeltPress_ChA_bar <= rFbMeltPress_ChB_bar) AND (rFbMeltPress_ChB_bar <= rFbMeltPress_ChC_bar)) OR ((rFbMeltPress_ChC_bar <= rFbMeltPress_ChB_bar) AND (rFbMeltPress_ChB_bar <= rFbMeltPress_ChA_bar)) THEN
        rVotedFbMeltPress_bar := rFbMeltPress_ChB_bar;
    ELSIF ((rFbMeltPress_ChB_bar <= rFbMeltPress_ChA_bar) AND (rFbMeltPress_ChA_bar <= rFbMeltPress_ChC_bar)) OR ((rFbMeltPress_ChC_bar <= rFbMeltPress_ChA_bar) AND (rFbMeltPress_ChA_bar <= rFbMeltPress_ChB_bar)) THEN
        rVotedFbMeltPress_bar := rFbMeltPress_ChA_bar;
    ELSE
        rVotedFbMeltPress_bar := rFbMeltPress_ChC_bar;
    END_IF;
    Tmr1_FbPress_LastValid := rVotedFbMeltPress_bar;
ELSIF (NOT Tmr1_FbPress_FaultA) AND (NOT Tmr1_FbPress_FaultB) AND Tmr1_FbPress_FaultC THEN
    Tmr1_FbPress_Mode := 1; (* Degraded 1oo2 A-B *)
    bTmrAnyDegraded := TRUE;
    rVotedFbMeltPress_bar := 0.85 * (0.5 * (rFbMeltPress_ChA_bar + rFbMeltPress_ChB_bar)) + 0.15 * Tmr1_FbPress_PrevVoted;
    Tmr1_FbPress_LastValid := rVotedFbMeltPress_bar;
ELSIF Tmr1_FbPress_FaultA AND (NOT Tmr1_FbPress_FaultB) AND (NOT Tmr1_FbPress_FaultC) THEN
    Tmr1_FbPress_Mode := 2; (* Degraded 1oo2 B-C *)
    bTmrAnyDegraded := TRUE;
    rVotedFbMeltPress_bar := 0.85 * (0.5 * (rFbMeltPress_ChB_bar + rFbMeltPress_ChC_bar)) + 0.15 * Tmr1_FbPress_PrevVoted;
    Tmr1_FbPress_LastValid := rVotedFbMeltPress_bar;
ELSIF (NOT Tmr1_FbPress_FaultA) AND Tmr1_FbPress_FaultB AND (NOT Tmr1_FbPress_FaultC) THEN
    Tmr1_FbPress_Mode := 3; (* Degraded 1oo2 A-C *)
    bTmrAnyDegraded := TRUE;
    rVotedFbMeltPress_bar := 0.85 * (0.5 * (rFbMeltPress_ChA_bar + rFbMeltPress_ChC_bar)) + 0.15 * Tmr1_FbPress_PrevVoted;
    Tmr1_FbPress_LastValid := rVotedFbMeltPress_bar;
ELSIF (NOT Tmr1_FbPress_FaultA) AND Tmr1_FbPress_FaultB AND Tmr1_FbPress_FaultC THEN
    Tmr1_FbPress_Mode := 4; (* Degraded 1oo1 Ch-A only *)
    bTmrAnyDegraded := TRUE;
    rVotedFbMeltPress_bar := 0.70 * rFbMeltPress_ChA_bar + 0.30 * Tmr1_FbPress_PrevVoted;
    Tmr1_FbPress_LastValid := rVotedFbMeltPress_bar;
ELSIF Tmr1_FbPress_FaultA AND (NOT Tmr1_FbPress_FaultB) AND Tmr1_FbPress_FaultC THEN
    Tmr1_FbPress_Mode := 4; (* Degraded 1oo1 Ch-B only *)
    bTmrAnyDegraded := TRUE;
    rVotedFbMeltPress_bar := 0.70 * rFbMeltPress_ChB_bar + 0.30 * Tmr1_FbPress_PrevVoted;
    Tmr1_FbPress_LastValid := rVotedFbMeltPress_bar;
ELSIF Tmr1_FbPress_FaultA AND Tmr1_FbPress_FaultB AND (NOT Tmr1_FbPress_FaultC) THEN
    Tmr1_FbPress_Mode := 4; (* Degraded 1oo1 Ch-C only *)
    bTmrAnyDegraded := TRUE;
    rVotedFbMeltPress_bar := 0.70 * rFbMeltPress_ChC_bar + 0.30 * Tmr1_FbPress_PrevVoted;
    Tmr1_FbPress_LastValid := rVotedFbMeltPress_bar;
ELSE
    Tmr1_FbPress_Mode := 5; (* Complete Triad Failure: Hold Last Valid *)
    bTmrAnyDegraded := TRUE;
    bTmrAnyFault := TRUE;
    rVotedFbMeltPress_bar := Tmr1_FbPress_LastValid;
END_IF;

(* --- TMR Triad 2: Extruder D EVOH Core Melt Temperature [deg C] --- *)
(* Step 1.2.1: Range sanity & hardware channel health validation *)
Tmr2_EvohTemp_FaultA := (NOT bEvohMeltTemp_ChA_Ok) OR (rEvohMeltTemp_ChA_C < 15.0) OR (rEvohMeltTemp_ChA_C > 320.0);
Tmr2_EvohTemp_FaultB := (NOT bEvohMeltTemp_ChB_Ok) OR (rEvohMeltTemp_ChB_C < 15.0) OR (rEvohMeltTemp_ChB_C > 320.0);
Tmr2_EvohTemp_FaultC := (NOT bEvohMeltTemp_ChC_Ok) OR (rEvohMeltTemp_ChC_C < 15.0) OR (rEvohMeltTemp_ChC_C > 320.0);

(* Step 1.2.2: Pairwise discrepancy evaluation with deterministic dwell timers [1000.0 ms] *)
IF (NOT Tmr2_EvohTemp_FaultA) AND (NOT Tmr2_EvohTemp_FaultB) AND (ABS(rEvohMeltTemp_ChA_C - rEvohMeltTemp_ChB_C) > Tmr2_EvohTemp_Tol) THEN
    Tmr2_EvohTemp_DiscTimerAB_ms := Tmr2_EvohTemp_DiscTimerAB_ms + rScanTime_ms;
ELSE
    Tmr2_EvohTemp_DiscTimerAB_ms := 0.0;
END_IF;
IF (NOT Tmr2_EvohTemp_FaultB) AND (NOT Tmr2_EvohTemp_FaultC) AND (ABS(rEvohMeltTemp_ChB_C - rEvohMeltTemp_ChC_C) > Tmr2_EvohTemp_Tol) THEN
    Tmr2_EvohTemp_DiscTimerBC_ms := Tmr2_EvohTemp_DiscTimerBC_ms + rScanTime_ms;
ELSE
    Tmr2_EvohTemp_DiscTimerBC_ms := 0.0;
END_IF;
IF (NOT Tmr2_EvohTemp_FaultA) AND (NOT Tmr2_EvohTemp_FaultC) AND (ABS(rEvohMeltTemp_ChA_C - rEvohMeltTemp_ChC_C) > Tmr2_EvohTemp_Tol) THEN
    Tmr2_EvohTemp_DiscTimerAC_ms := Tmr2_EvohTemp_DiscTimerAC_ms + rScanTime_ms;
ELSE
    Tmr2_EvohTemp_DiscTimerAC_ms := 0.0;
END_IF;

(* Step 1.2.3: Isolate single-channel outlier when two channels agree *)
IF (Tmr2_EvohTemp_DiscTimerAB_ms >= 1000.0) AND (Tmr2_EvohTemp_DiscTimerAC_ms >= 1000.0) AND (Tmr2_EvohTemp_DiscTimerBC_ms < 1000.0) THEN
    Tmr2_EvohTemp_FaultA := TRUE;
END_IF;
IF (Tmr2_EvohTemp_DiscTimerAB_ms >= 1000.0) AND (Tmr2_EvohTemp_DiscTimerBC_ms >= 1000.0) AND (Tmr2_EvohTemp_DiscTimerAC_ms < 1000.0) THEN
    Tmr2_EvohTemp_FaultB := TRUE;
END_IF;
IF (Tmr2_EvohTemp_DiscTimerAC_ms >= 1000.0) AND (Tmr2_EvohTemp_DiscTimerBC_ms >= 1000.0) AND (Tmr2_EvohTemp_DiscTimerAB_ms < 1000.0) THEN
    Tmr2_EvohTemp_FaultC := TRUE;
END_IF;

(* Step 1.2.4: Mode arbitration & bumpless median/average selection *)
Tmr2_EvohTemp_PrevVoted := rVotedEvohMeltTemp_C;
IF (NOT Tmr2_EvohTemp_FaultA) AND (NOT Tmr2_EvohTemp_FaultB) AND (NOT Tmr2_EvohTemp_FaultC) THEN
    Tmr2_EvohTemp_Mode := 0; (* Full 2oo3 Median Voting *)
    IF ((rEvohMeltTemp_ChA_C <= rEvohMeltTemp_ChB_C) AND (rEvohMeltTemp_ChB_C <= rEvohMeltTemp_ChC_C)) OR ((rEvohMeltTemp_ChC_C <= rEvohMeltTemp_ChB_C) AND (rEvohMeltTemp_ChB_C <= rEvohMeltTemp_ChA_C)) THEN
        rVotedEvohMeltTemp_C := rEvohMeltTemp_ChB_C;
    ELSIF ((rEvohMeltTemp_ChB_C <= rEvohMeltTemp_ChA_C) AND (rEvohMeltTemp_ChA_C <= rEvohMeltTemp_ChC_C)) OR ((rEvohMeltTemp_ChC_C <= rEvohMeltTemp_ChA_C) AND (rEvohMeltTemp_ChA_C <= rEvohMeltTemp_ChB_C)) THEN
        rVotedEvohMeltTemp_C := rEvohMeltTemp_ChA_C;
    ELSE
        rVotedEvohMeltTemp_C := rEvohMeltTemp_ChC_C;
    END_IF;
    Tmr2_EvohTemp_LastValid := rVotedEvohMeltTemp_C;
ELSIF (NOT Tmr2_EvohTemp_FaultA) AND (NOT Tmr2_EvohTemp_FaultB) AND Tmr2_EvohTemp_FaultC THEN
    Tmr2_EvohTemp_Mode := 1; (* Degraded 1oo2 A-B *)
    bTmrAnyDegraded := TRUE;
    rVotedEvohMeltTemp_C := 0.85 * (0.5 * (rEvohMeltTemp_ChA_C + rEvohMeltTemp_ChB_C)) + 0.15 * Tmr2_EvohTemp_PrevVoted;
    Tmr2_EvohTemp_LastValid := rVotedEvohMeltTemp_C;
ELSIF Tmr2_EvohTemp_FaultA AND (NOT Tmr2_EvohTemp_FaultB) AND (NOT Tmr2_EvohTemp_FaultC) THEN
    Tmr2_EvohTemp_Mode := 2; (* Degraded 1oo2 B-C *)
    bTmrAnyDegraded := TRUE;
    rVotedEvohMeltTemp_C := 0.85 * (0.5 * (rEvohMeltTemp_ChB_C + rEvohMeltTemp_ChC_C)) + 0.15 * Tmr2_EvohTemp_PrevVoted;
    Tmr2_EvohTemp_LastValid := rVotedEvohMeltTemp_C;
ELSIF (NOT Tmr2_EvohTemp_FaultA) AND Tmr2_EvohTemp_FaultB AND (NOT Tmr2_EvohTemp_FaultC) THEN
    Tmr2_EvohTemp_Mode := 3; (* Degraded 1oo2 A-C *)
    bTmrAnyDegraded := TRUE;
    rVotedEvohMeltTemp_C := 0.85 * (0.5 * (rEvohMeltTemp_ChA_C + rEvohMeltTemp_ChC_C)) + 0.15 * Tmr2_EvohTemp_PrevVoted;
    Tmr2_EvohTemp_LastValid := rVotedEvohMeltTemp_C;
ELSIF (NOT Tmr2_EvohTemp_FaultA) AND Tmr2_EvohTemp_FaultB AND Tmr2_EvohTemp_FaultC THEN
    Tmr2_EvohTemp_Mode := 4; (* Degraded 1oo1 Ch-A only *)
    bTmrAnyDegraded := TRUE;
    rVotedEvohMeltTemp_C := 0.70 * rEvohMeltTemp_ChA_C + 0.30 * Tmr2_EvohTemp_PrevVoted;
    Tmr2_EvohTemp_LastValid := rVotedEvohMeltTemp_C;
ELSIF Tmr2_EvohTemp_FaultA AND (NOT Tmr2_EvohTemp_FaultB) AND Tmr2_EvohTemp_FaultC THEN
    Tmr2_EvohTemp_Mode := 4; (* Degraded 1oo1 Ch-B only *)
    bTmrAnyDegraded := TRUE;
    rVotedEvohMeltTemp_C := 0.70 * rEvohMeltTemp_ChB_C + 0.30 * Tmr2_EvohTemp_PrevVoted;
    Tmr2_EvohTemp_LastValid := rVotedEvohMeltTemp_C;
ELSIF Tmr2_EvohTemp_FaultA AND Tmr2_EvohTemp_FaultB AND (NOT Tmr2_EvohTemp_FaultC) THEN
    Tmr2_EvohTemp_Mode := 4; (* Degraded 1oo1 Ch-C only *)
    bTmrAnyDegraded := TRUE;
    rVotedEvohMeltTemp_C := 0.70 * rEvohMeltTemp_ChC_C + 0.30 * Tmr2_EvohTemp_PrevVoted;
    Tmr2_EvohTemp_LastValid := rVotedEvohMeltTemp_C;
ELSE
    Tmr2_EvohTemp_Mode := 5; (* Complete Triad Failure: Hold Last Valid *)
    bTmrAnyDegraded := TRUE;
    bTmrAnyFault := TRUE;
    rVotedEvohMeltTemp_C := Tmr2_EvohTemp_LastValid;
END_IF;

(* --- TMR Triad 3: Primary Vacuum Box Chamber-1 Pressure [mbar] --- *)
(* Step 1.3.1: Range sanity & hardware channel health validation *)
Tmr3_VacCh1_FaultA := (NOT bVacBoxCh1_ChA_Ok) OR (rVacBoxCh1_ChA_mbar < -50.0) OR (rVacBoxCh1_ChA_mbar > 5.0);
Tmr3_VacCh1_FaultB := (NOT bVacBoxCh1_ChB_Ok) OR (rVacBoxCh1_ChB_mbar < -50.0) OR (rVacBoxCh1_ChB_mbar > 5.0);
Tmr3_VacCh1_FaultC := (NOT bVacBoxCh1_ChC_Ok) OR (rVacBoxCh1_ChC_mbar < -50.0) OR (rVacBoxCh1_ChC_mbar > 5.0);

(* Step 1.3.2: Pairwise discrepancy evaluation with deterministic dwell timers [400.0 ms] *)
IF (NOT Tmr3_VacCh1_FaultA) AND (NOT Tmr3_VacCh1_FaultB) AND (ABS(rVacBoxCh1_ChA_mbar - rVacBoxCh1_ChB_mbar) > Tmr3_VacCh1_Tol) THEN
    Tmr3_VacCh1_DiscTimerAB_ms := Tmr3_VacCh1_DiscTimerAB_ms + rScanTime_ms;
ELSE
    Tmr3_VacCh1_DiscTimerAB_ms := 0.0;
END_IF;
IF (NOT Tmr3_VacCh1_FaultB) AND (NOT Tmr3_VacCh1_FaultC) AND (ABS(rVacBoxCh1_ChB_mbar - rVacBoxCh1_ChC_mbar) > Tmr3_VacCh1_Tol) THEN
    Tmr3_VacCh1_DiscTimerBC_ms := Tmr3_VacCh1_DiscTimerBC_ms + rScanTime_ms;
ELSE
    Tmr3_VacCh1_DiscTimerBC_ms := 0.0;
END_IF;
IF (NOT Tmr3_VacCh1_FaultA) AND (NOT Tmr3_VacCh1_FaultC) AND (ABS(rVacBoxCh1_ChA_mbar - rVacBoxCh1_ChC_mbar) > Tmr3_VacCh1_Tol) THEN
    Tmr3_VacCh1_DiscTimerAC_ms := Tmr3_VacCh1_DiscTimerAC_ms + rScanTime_ms;
ELSE
    Tmr3_VacCh1_DiscTimerAC_ms := 0.0;
END_IF;

(* Step 1.3.3: Isolate single-channel outlier when two channels agree *)
IF (Tmr3_VacCh1_DiscTimerAB_ms >= 400.0) AND (Tmr3_VacCh1_DiscTimerAC_ms >= 400.0) AND (Tmr3_VacCh1_DiscTimerBC_ms < 400.0) THEN
    Tmr3_VacCh1_FaultA := TRUE;
END_IF;
IF (Tmr3_VacCh1_DiscTimerAB_ms >= 400.0) AND (Tmr3_VacCh1_DiscTimerBC_ms >= 400.0) AND (Tmr3_VacCh1_DiscTimerAC_ms < 400.0) THEN
    Tmr3_VacCh1_FaultB := TRUE;
END_IF;
IF (Tmr3_VacCh1_DiscTimerAC_ms >= 400.0) AND (Tmr3_VacCh1_DiscTimerBC_ms >= 400.0) AND (Tmr3_VacCh1_DiscTimerAB_ms < 400.0) THEN
    Tmr3_VacCh1_FaultC := TRUE;
END_IF;

(* Step 1.3.4: Mode arbitration & bumpless median/average selection *)
Tmr3_VacCh1_PrevVoted := rVotedVacBoxCh1_mbar;
IF (NOT Tmr3_VacCh1_FaultA) AND (NOT Tmr3_VacCh1_FaultB) AND (NOT Tmr3_VacCh1_FaultC) THEN
    Tmr3_VacCh1_Mode := 0; (* Full 2oo3 Median Voting *)
    IF ((rVacBoxCh1_ChA_mbar <= rVacBoxCh1_ChB_mbar) AND (rVacBoxCh1_ChB_mbar <= rVacBoxCh1_ChC_mbar)) OR ((rVacBoxCh1_ChC_mbar <= rVacBoxCh1_ChB_mbar) AND (rVacBoxCh1_ChB_mbar <= rVacBoxCh1_ChA_mbar)) THEN
        rVotedVacBoxCh1_mbar := rVacBoxCh1_ChB_mbar;
    ELSIF ((rVacBoxCh1_ChB_mbar <= rVacBoxCh1_ChA_mbar) AND (rVacBoxCh1_ChA_mbar <= rVacBoxCh1_ChC_mbar)) OR ((rVacBoxCh1_ChC_mbar <= rVacBoxCh1_ChA_mbar) AND (rVacBoxCh1_ChA_mbar <= rVacBoxCh1_ChB_mbar)) THEN
        rVotedVacBoxCh1_mbar := rVacBoxCh1_ChA_mbar;
    ELSE
        rVotedVacBoxCh1_mbar := rVacBoxCh1_ChC_mbar;
    END_IF;
    Tmr3_VacCh1_LastValid := rVotedVacBoxCh1_mbar;
ELSIF (NOT Tmr3_VacCh1_FaultA) AND (NOT Tmr3_VacCh1_FaultB) AND Tmr3_VacCh1_FaultC THEN
    Tmr3_VacCh1_Mode := 1; (* Degraded 1oo2 A-B *)
    bTmrAnyDegraded := TRUE;
    rVotedVacBoxCh1_mbar := 0.85 * (0.5 * (rVacBoxCh1_ChA_mbar + rVacBoxCh1_ChB_mbar)) + 0.15 * Tmr3_VacCh1_PrevVoted;
    Tmr3_VacCh1_LastValid := rVotedVacBoxCh1_mbar;
ELSIF Tmr3_VacCh1_FaultA AND (NOT Tmr3_VacCh1_FaultB) AND (NOT Tmr3_VacCh1_FaultC) THEN
    Tmr3_VacCh1_Mode := 2; (* Degraded 1oo2 B-C *)
    bTmrAnyDegraded := TRUE;
    rVotedVacBoxCh1_mbar := 0.85 * (0.5 * (rVacBoxCh1_ChB_mbar + rVacBoxCh1_ChC_mbar)) + 0.15 * Tmr3_VacCh1_PrevVoted;
    Tmr3_VacCh1_LastValid := rVotedVacBoxCh1_mbar;
ELSIF (NOT Tmr3_VacCh1_FaultA) AND Tmr3_VacCh1_FaultB AND (NOT Tmr3_VacCh1_FaultC) THEN
    Tmr3_VacCh1_Mode := 3; (* Degraded 1oo2 A-C *)
    bTmrAnyDegraded := TRUE;
    rVotedVacBoxCh1_mbar := 0.85 * (0.5 * (rVacBoxCh1_ChA_mbar + rVacBoxCh1_ChC_mbar)) + 0.15 * Tmr3_VacCh1_PrevVoted;
    Tmr3_VacCh1_LastValid := rVotedVacBoxCh1_mbar;
ELSIF (NOT Tmr3_VacCh1_FaultA) AND Tmr3_VacCh1_FaultB AND Tmr3_VacCh1_FaultC THEN
    Tmr3_VacCh1_Mode := 4; (* Degraded 1oo1 Ch-A only *)
    bTmrAnyDegraded := TRUE;
    rVotedVacBoxCh1_mbar := 0.70 * rVacBoxCh1_ChA_mbar + 0.30 * Tmr3_VacCh1_PrevVoted;
    Tmr3_VacCh1_LastValid := rVotedVacBoxCh1_mbar;
ELSIF Tmr3_VacCh1_FaultA AND (NOT Tmr3_VacCh1_FaultB) AND Tmr3_VacCh1_FaultC THEN
    Tmr3_VacCh1_Mode := 4; (* Degraded 1oo1 Ch-B only *)
    bTmrAnyDegraded := TRUE;
    rVotedVacBoxCh1_mbar := 0.70 * rVacBoxCh1_ChB_mbar + 0.30 * Tmr3_VacCh1_PrevVoted;
    Tmr3_VacCh1_LastValid := rVotedVacBoxCh1_mbar;
ELSIF Tmr3_VacCh1_FaultA AND Tmr3_VacCh1_FaultB AND (NOT Tmr3_VacCh1_FaultC) THEN
    Tmr3_VacCh1_Mode := 4; (* Degraded 1oo1 Ch-C only *)
    bTmrAnyDegraded := TRUE;
    rVotedVacBoxCh1_mbar := 0.70 * rVacBoxCh1_ChC_mbar + 0.30 * Tmr3_VacCh1_PrevVoted;
    Tmr3_VacCh1_LastValid := rVotedVacBoxCh1_mbar;
ELSE
    Tmr3_VacCh1_Mode := 5; (* Complete Triad Failure: Hold Last Valid *)
    bTmrAnyDegraded := TRUE;
    bTmrAnyFault := TRUE;
    rVotedVacBoxCh1_mbar := Tmr3_VacCh1_LastValid;
END_IF;

(* --- TMR Triad 4: Primary Chill Roll Line Web Speed [m/min] --- *)
(* Step 1.4.1: Range sanity & hardware channel health validation *)
Tmr4_ChillSpd_FaultA := (NOT bChillSpeed_ChA_Ok) OR (rChillSpeed_ChA_mpm < 0.0) OR (rChillSpeed_ChA_mpm > 600.0);
Tmr4_ChillSpd_FaultB := (NOT bChillSpeed_ChB_Ok) OR (rChillSpeed_ChB_mpm < 0.0) OR (rChillSpeed_ChB_mpm > 600.0);
Tmr4_ChillSpd_FaultC := (NOT bChillSpeed_ChC_Ok) OR (rChillSpeed_ChC_mpm < 0.0) OR (rChillSpeed_ChC_mpm > 600.0);

(* Step 1.4.2: Pairwise discrepancy evaluation with deterministic dwell timers [300.0 ms] *)
IF (NOT Tmr4_ChillSpd_FaultA) AND (NOT Tmr4_ChillSpd_FaultB) AND (ABS(rChillSpeed_ChA_mpm - rChillSpeed_ChB_mpm) > Tmr4_ChillSpd_Tol) THEN
    Tmr4_ChillSpd_DiscTimerAB_ms := Tmr4_ChillSpd_DiscTimerAB_ms + rScanTime_ms;
ELSE
    Tmr4_ChillSpd_DiscTimerAB_ms := 0.0;
END_IF;
IF (NOT Tmr4_ChillSpd_FaultB) AND (NOT Tmr4_ChillSpd_FaultC) AND (ABS(rChillSpeed_ChB_mpm - rChillSpeed_ChC_mpm) > Tmr4_ChillSpd_Tol) THEN
    Tmr4_ChillSpd_DiscTimerBC_ms := Tmr4_ChillSpd_DiscTimerBC_ms + rScanTime_ms;
ELSE
    Tmr4_ChillSpd_DiscTimerBC_ms := 0.0;
END_IF;
IF (NOT Tmr4_ChillSpd_FaultA) AND (NOT Tmr4_ChillSpd_FaultC) AND (ABS(rChillSpeed_ChA_mpm - rChillSpeed_ChC_mpm) > Tmr4_ChillSpd_Tol) THEN
    Tmr4_ChillSpd_DiscTimerAC_ms := Tmr4_ChillSpd_DiscTimerAC_ms + rScanTime_ms;
ELSE
    Tmr4_ChillSpd_DiscTimerAC_ms := 0.0;
END_IF;

(* Step 1.4.3: Isolate single-channel outlier when two channels agree *)
IF (Tmr4_ChillSpd_DiscTimerAB_ms >= 300.0) AND (Tmr4_ChillSpd_DiscTimerAC_ms >= 300.0) AND (Tmr4_ChillSpd_DiscTimerBC_ms < 300.0) THEN
    Tmr4_ChillSpd_FaultA := TRUE;
END_IF;
IF (Tmr4_ChillSpd_DiscTimerAB_ms >= 300.0) AND (Tmr4_ChillSpd_DiscTimerBC_ms >= 300.0) AND (Tmr4_ChillSpd_DiscTimerAC_ms < 300.0) THEN
    Tmr4_ChillSpd_FaultB := TRUE;
END_IF;
IF (Tmr4_ChillSpd_DiscTimerAC_ms >= 300.0) AND (Tmr4_ChillSpd_DiscTimerBC_ms >= 300.0) AND (Tmr4_ChillSpd_DiscTimerAB_ms < 300.0) THEN
    Tmr4_ChillSpd_FaultC := TRUE;
END_IF;

(* Step 1.4.4: Mode arbitration & bumpless median/average selection *)
Tmr4_ChillSpd_PrevVoted := rVotedChillSpeed_mpm;
IF (NOT Tmr4_ChillSpd_FaultA) AND (NOT Tmr4_ChillSpd_FaultB) AND (NOT Tmr4_ChillSpd_FaultC) THEN
    Tmr4_ChillSpd_Mode := 0; (* Full 2oo3 Median Voting *)
    IF ((rChillSpeed_ChA_mpm <= rChillSpeed_ChB_mpm) AND (rChillSpeed_ChB_mpm <= rChillSpeed_ChC_mpm)) OR ((rChillSpeed_ChC_mpm <= rChillSpeed_ChB_mpm) AND (rChillSpeed_ChB_mpm <= rChillSpeed_ChA_mpm)) THEN
        rVotedChillSpeed_mpm := rChillSpeed_ChB_mpm;
    ELSIF ((rChillSpeed_ChB_mpm <= rChillSpeed_ChA_mpm) AND (rChillSpeed_ChA_mpm <= rChillSpeed_ChC_mpm)) OR ((rChillSpeed_ChC_mpm <= rChillSpeed_ChA_mpm) AND (rChillSpeed_ChA_mpm <= rChillSpeed_ChB_mpm)) THEN
        rVotedChillSpeed_mpm := rChillSpeed_ChA_mpm;
    ELSE
        rVotedChillSpeed_mpm := rChillSpeed_ChC_mpm;
    END_IF;
    Tmr4_ChillSpd_LastValid := rVotedChillSpeed_mpm;
ELSIF (NOT Tmr4_ChillSpd_FaultA) AND (NOT Tmr4_ChillSpd_FaultB) AND Tmr4_ChillSpd_FaultC THEN
    Tmr4_ChillSpd_Mode := 1; (* Degraded 1oo2 A-B *)
    bTmrAnyDegraded := TRUE;
    rVotedChillSpeed_mpm := 0.85 * (0.5 * (rChillSpeed_ChA_mpm + rChillSpeed_ChB_mpm)) + 0.15 * Tmr4_ChillSpd_PrevVoted;
    Tmr4_ChillSpd_LastValid := rVotedChillSpeed_mpm;
ELSIF Tmr4_ChillSpd_FaultA AND (NOT Tmr4_ChillSpd_FaultB) AND (NOT Tmr4_ChillSpd_FaultC) THEN
    Tmr4_ChillSpd_Mode := 2; (* Degraded 1oo2 B-C *)
    bTmrAnyDegraded := TRUE;
    rVotedChillSpeed_mpm := 0.85 * (0.5 * (rChillSpeed_ChB_mpm + rChillSpeed_ChC_mpm)) + 0.15 * Tmr4_ChillSpd_PrevVoted;
    Tmr4_ChillSpd_LastValid := rVotedChillSpeed_mpm;
ELSIF (NOT Tmr4_ChillSpd_FaultA) AND Tmr4_ChillSpd_FaultB AND (NOT Tmr4_ChillSpd_FaultC) THEN
    Tmr4_ChillSpd_Mode := 3; (* Degraded 1oo2 A-C *)
    bTmrAnyDegraded := TRUE;
    rVotedChillSpeed_mpm := 0.85 * (0.5 * (rChillSpeed_ChA_mpm + rChillSpeed_ChC_mpm)) + 0.15 * Tmr4_ChillSpd_PrevVoted;
    Tmr4_ChillSpd_LastValid := rVotedChillSpeed_mpm;
ELSIF (NOT Tmr4_ChillSpd_FaultA) AND Tmr4_ChillSpd_FaultB AND Tmr4_ChillSpd_FaultC THEN
    Tmr4_ChillSpd_Mode := 4; (* Degraded 1oo1 Ch-A only *)
    bTmrAnyDegraded := TRUE;
    rVotedChillSpeed_mpm := 0.70 * rChillSpeed_ChA_mpm + 0.30 * Tmr4_ChillSpd_PrevVoted;
    Tmr4_ChillSpd_LastValid := rVotedChillSpeed_mpm;
ELSIF Tmr4_ChillSpd_FaultA AND (NOT Tmr4_ChillSpd_FaultB) AND Tmr4_ChillSpd_FaultC THEN
    Tmr4_ChillSpd_Mode := 4; (* Degraded 1oo1 Ch-B only *)
    bTmrAnyDegraded := TRUE;
    rVotedChillSpeed_mpm := 0.70 * rChillSpeed_ChB_mpm + 0.30 * Tmr4_ChillSpd_PrevVoted;
    Tmr4_ChillSpd_LastValid := rVotedChillSpeed_mpm;
ELSIF Tmr4_ChillSpd_FaultA AND Tmr4_ChillSpd_FaultB AND (NOT Tmr4_ChillSpd_FaultC) THEN
    Tmr4_ChillSpd_Mode := 4; (* Degraded 1oo1 Ch-C only *)
    bTmrAnyDegraded := TRUE;
    rVotedChillSpeed_mpm := 0.70 * rChillSpeed_ChC_mpm + 0.30 * Tmr4_ChillSpd_PrevVoted;
    Tmr4_ChillSpd_LastValid := rVotedChillSpeed_mpm;
ELSE
    Tmr4_ChillSpd_Mode := 5; (* Complete Triad Failure: Hold Last Valid *)
    bTmrAnyDegraded := TRUE;
    bTmrAnyFault := TRUE;
    rVotedChillSpeed_mpm := Tmr4_ChillSpd_LastValid;
END_IF;

(* --- TMR Triad 5: Online X-Ray/Beta Gauge Total Thickness [um] --- *)
(* Step 1.5.1: Range sanity & hardware channel health validation *)
Tmr5_GaugeThk_FaultA := (NOT bGaugeThick_ChA_Ok) OR (rGaugeThick_ChA_um < 5.0) OR (rGaugeThick_ChA_um > 500.0);
Tmr5_GaugeThk_FaultB := (NOT bGaugeThick_ChB_Ok) OR (rGaugeThick_ChB_um < 5.0) OR (rGaugeThick_ChB_um > 500.0);
Tmr5_GaugeThk_FaultC := (NOT bGaugeThick_ChC_Ok) OR (rGaugeThick_ChC_um < 5.0) OR (rGaugeThick_ChC_um > 500.0);

(* Step 1.5.2: Pairwise discrepancy evaluation with deterministic dwell timers [600.0 ms] *)
IF (NOT Tmr5_GaugeThk_FaultA) AND (NOT Tmr5_GaugeThk_FaultB) AND (ABS(rGaugeThick_ChA_um - rGaugeThick_ChB_um) > Tmr5_GaugeThk_Tol) THEN
    Tmr5_GaugeThk_DiscTimerAB_ms := Tmr5_GaugeThk_DiscTimerAB_ms + rScanTime_ms;
ELSE
    Tmr5_GaugeThk_DiscTimerAB_ms := 0.0;
END_IF;
IF (NOT Tmr5_GaugeThk_FaultB) AND (NOT Tmr5_GaugeThk_FaultC) AND (ABS(rGaugeThick_ChB_um - rGaugeThick_ChC_um) > Tmr5_GaugeThk_Tol) THEN
    Tmr5_GaugeThk_DiscTimerBC_ms := Tmr5_GaugeThk_DiscTimerBC_ms + rScanTime_ms;
ELSE
    Tmr5_GaugeThk_DiscTimerBC_ms := 0.0;
END_IF;
IF (NOT Tmr5_GaugeThk_FaultA) AND (NOT Tmr5_GaugeThk_FaultC) AND (ABS(rGaugeThick_ChA_um - rGaugeThick_ChC_um) > Tmr5_GaugeThk_Tol) THEN
    Tmr5_GaugeThk_DiscTimerAC_ms := Tmr5_GaugeThk_DiscTimerAC_ms + rScanTime_ms;
ELSE
    Tmr5_GaugeThk_DiscTimerAC_ms := 0.0;
END_IF;

(* Step 1.5.3: Isolate single-channel outlier when two channels agree *)
IF (Tmr5_GaugeThk_DiscTimerAB_ms >= 600.0) AND (Tmr5_GaugeThk_DiscTimerAC_ms >= 600.0) AND (Tmr5_GaugeThk_DiscTimerBC_ms < 600.0) THEN
    Tmr5_GaugeThk_FaultA := TRUE;
END_IF;
IF (Tmr5_GaugeThk_DiscTimerAB_ms >= 600.0) AND (Tmr5_GaugeThk_DiscTimerBC_ms >= 600.0) AND (Tmr5_GaugeThk_DiscTimerAC_ms < 600.0) THEN
    Tmr5_GaugeThk_FaultB := TRUE;
END_IF;
IF (Tmr5_GaugeThk_DiscTimerAC_ms >= 600.0) AND (Tmr5_GaugeThk_DiscTimerBC_ms >= 600.0) AND (Tmr5_GaugeThk_DiscTimerAB_ms < 600.0) THEN
    Tmr5_GaugeThk_FaultC := TRUE;
END_IF;

(* Step 1.5.4: Mode arbitration & bumpless median/average selection *)
Tmr5_GaugeThk_PrevVoted := rVotedGaugeThick_um;
IF (NOT Tmr5_GaugeThk_FaultA) AND (NOT Tmr5_GaugeThk_FaultB) AND (NOT Tmr5_GaugeThk_FaultC) THEN
    Tmr5_GaugeThk_Mode := 0; (* Full 2oo3 Median Voting *)
    IF ((rGaugeThick_ChA_um <= rGaugeThick_ChB_um) AND (rGaugeThick_ChB_um <= rGaugeThick_ChC_um)) OR ((rGaugeThick_ChC_um <= rGaugeThick_ChB_um) AND (rGaugeThick_ChB_um <= rGaugeThick_ChA_um)) THEN
        rVotedGaugeThick_um := rGaugeThick_ChB_um;
    ELSIF ((rGaugeThick_ChB_um <= rGaugeThick_ChA_um) AND (rGaugeThick_ChA_um <= rGaugeThick_ChC_um)) OR ((rGaugeThick_ChC_um <= rGaugeThick_ChA_um) AND (rGaugeThick_ChA_um <= rGaugeThick_ChB_um)) THEN
        rVotedGaugeThick_um := rGaugeThick_ChA_um;
    ELSE
        rVotedGaugeThick_um := rGaugeThick_ChC_um;
    END_IF;
    Tmr5_GaugeThk_LastValid := rVotedGaugeThick_um;
ELSIF (NOT Tmr5_GaugeThk_FaultA) AND (NOT Tmr5_GaugeThk_FaultB) AND Tmr5_GaugeThk_FaultC THEN
    Tmr5_GaugeThk_Mode := 1; (* Degraded 1oo2 A-B *)
    bTmrAnyDegraded := TRUE;
    rVotedGaugeThick_um := 0.85 * (0.5 * (rGaugeThick_ChA_um + rGaugeThick_ChB_um)) + 0.15 * Tmr5_GaugeThk_PrevVoted;
    Tmr5_GaugeThk_LastValid := rVotedGaugeThick_um;
ELSIF Tmr5_GaugeThk_FaultA AND (NOT Tmr5_GaugeThk_FaultB) AND (NOT Tmr5_GaugeThk_FaultC) THEN
    Tmr5_GaugeThk_Mode := 2; (* Degraded 1oo2 B-C *)
    bTmrAnyDegraded := TRUE;
    rVotedGaugeThick_um := 0.85 * (0.5 * (rGaugeThick_ChB_um + rGaugeThick_ChC_um)) + 0.15 * Tmr5_GaugeThk_PrevVoted;
    Tmr5_GaugeThk_LastValid := rVotedGaugeThick_um;
ELSIF (NOT Tmr5_GaugeThk_FaultA) AND Tmr5_GaugeThk_FaultB AND (NOT Tmr5_GaugeThk_FaultC) THEN
    Tmr5_GaugeThk_Mode := 3; (* Degraded 1oo2 A-C *)
    bTmrAnyDegraded := TRUE;
    rVotedGaugeThick_um := 0.85 * (0.5 * (rGaugeThick_ChA_um + rGaugeThick_ChC_um)) + 0.15 * Tmr5_GaugeThk_PrevVoted;
    Tmr5_GaugeThk_LastValid := rVotedGaugeThick_um;
ELSIF (NOT Tmr5_GaugeThk_FaultA) AND Tmr5_GaugeThk_FaultB AND Tmr5_GaugeThk_FaultC THEN
    Tmr5_GaugeThk_Mode := 4; (* Degraded 1oo1 Ch-A only *)
    bTmrAnyDegraded := TRUE;
    rVotedGaugeThick_um := 0.70 * rGaugeThick_ChA_um + 0.30 * Tmr5_GaugeThk_PrevVoted;
    Tmr5_GaugeThk_LastValid := rVotedGaugeThick_um;
ELSIF Tmr5_GaugeThk_FaultA AND (NOT Tmr5_GaugeThk_FaultB) AND Tmr5_GaugeThk_FaultC THEN
    Tmr5_GaugeThk_Mode := 4; (* Degraded 1oo1 Ch-B only *)
    bTmrAnyDegraded := TRUE;
    rVotedGaugeThick_um := 0.70 * rGaugeThick_ChB_um + 0.30 * Tmr5_GaugeThk_PrevVoted;
    Tmr5_GaugeThk_LastValid := rVotedGaugeThick_um;
ELSIF Tmr5_GaugeThk_FaultA AND Tmr5_GaugeThk_FaultB AND (NOT Tmr5_GaugeThk_FaultC) THEN
    Tmr5_GaugeThk_Mode := 4; (* Degraded 1oo1 Ch-C only *)
    bTmrAnyDegraded := TRUE;
    rVotedGaugeThick_um := 0.70 * rGaugeThick_ChC_um + 0.30 * Tmr5_GaugeThk_PrevVoted;
    Tmr5_GaugeThk_LastValid := rVotedGaugeThick_um;
ELSE
    Tmr5_GaugeThk_Mode := 5; (* Complete Triad Failure: Hold Last Valid *)
    bTmrAnyDegraded := TRUE;
    bTmrAnyFault := TRUE;
    rVotedGaugeThick_um := Tmr5_GaugeThk_LastValid;
END_IF;

(* --- TMR Triad 6: Primary Chill Roll Cooling Water Supply Temp [deg C] --- *)
(* Step 1.6.1: Range sanity & hardware channel health validation *)
Tmr6_WaterTmp_FaultA := (NOT bChillWaterTemp_ChA_Ok) OR (rChillWaterTemp_ChA_C < 2.0) OR (rChillWaterTemp_ChA_C > 95.0);
Tmr6_WaterTmp_FaultB := (NOT bChillWaterTemp_ChB_Ok) OR (rChillWaterTemp_ChB_C < 2.0) OR (rChillWaterTemp_ChB_C > 95.0);
Tmr6_WaterTmp_FaultC := (NOT bChillWaterTemp_ChC_Ok) OR (rChillWaterTemp_ChC_C < 2.0) OR (rChillWaterTemp_ChC_C > 95.0);

(* Step 1.6.2: Pairwise discrepancy evaluation with deterministic dwell timers [800.0 ms] *)
IF (NOT Tmr6_WaterTmp_FaultA) AND (NOT Tmr6_WaterTmp_FaultB) AND (ABS(rChillWaterTemp_ChA_C - rChillWaterTemp_ChB_C) > Tmr6_WaterTmp_Tol) THEN
    Tmr6_WaterTmp_DiscTimerAB_ms := Tmr6_WaterTmp_DiscTimerAB_ms + rScanTime_ms;
ELSE
    Tmr6_WaterTmp_DiscTimerAB_ms := 0.0;
END_IF;
IF (NOT Tmr6_WaterTmp_FaultB) AND (NOT Tmr6_WaterTmp_FaultC) AND (ABS(rChillWaterTemp_ChB_C - rChillWaterTemp_ChC_C) > Tmr6_WaterTmp_Tol) THEN
    Tmr6_WaterTmp_DiscTimerBC_ms := Tmr6_WaterTmp_DiscTimerBC_ms + rScanTime_ms;
ELSE
    Tmr6_WaterTmp_DiscTimerBC_ms := 0.0;
END_IF;
IF (NOT Tmr6_WaterTmp_FaultA) AND (NOT Tmr6_WaterTmp_FaultC) AND (ABS(rChillWaterTemp_ChA_C - rChillWaterTemp_ChC_C) > Tmr6_WaterTmp_Tol) THEN
    Tmr6_WaterTmp_DiscTimerAC_ms := Tmr6_WaterTmp_DiscTimerAC_ms + rScanTime_ms;
ELSE
    Tmr6_WaterTmp_DiscTimerAC_ms := 0.0;
END_IF;

(* Step 1.6.3: Isolate single-channel outlier when two channels agree *)
IF (Tmr6_WaterTmp_DiscTimerAB_ms >= 800.0) AND (Tmr6_WaterTmp_DiscTimerAC_ms >= 800.0) AND (Tmr6_WaterTmp_DiscTimerBC_ms < 800.0) THEN
    Tmr6_WaterTmp_FaultA := TRUE;
END_IF;
IF (Tmr6_WaterTmp_DiscTimerAB_ms >= 800.0) AND (Tmr6_WaterTmp_DiscTimerBC_ms >= 800.0) AND (Tmr6_WaterTmp_DiscTimerAC_ms < 800.0) THEN
    Tmr6_WaterTmp_FaultB := TRUE;
END_IF;
IF (Tmr6_WaterTmp_DiscTimerAC_ms >= 800.0) AND (Tmr6_WaterTmp_DiscTimerBC_ms >= 800.0) AND (Tmr6_WaterTmp_DiscTimerAB_ms < 800.0) THEN
    Tmr6_WaterTmp_FaultC := TRUE;
END_IF;

(* Step 1.6.4: Mode arbitration & bumpless median/average selection *)
Tmr6_WaterTmp_PrevVoted := rVotedChillWaterTemp_C;
IF (NOT Tmr6_WaterTmp_FaultA) AND (NOT Tmr6_WaterTmp_FaultB) AND (NOT Tmr6_WaterTmp_FaultC) THEN
    Tmr6_WaterTmp_Mode := 0; (* Full 2oo3 Median Voting *)
    IF ((rChillWaterTemp_ChA_C <= rChillWaterTemp_ChB_C) AND (rChillWaterTemp_ChB_C <= rChillWaterTemp_ChC_C)) OR ((rChillWaterTemp_ChC_C <= rChillWaterTemp_ChB_C) AND (rChillWaterTemp_ChB_C <= rChillWaterTemp_ChA_C)) THEN
        rVotedChillWaterTemp_C := rChillWaterTemp_ChB_C;
    ELSIF ((rChillWaterTemp_ChB_C <= rChillWaterTemp_ChA_C) AND (rChillWaterTemp_ChA_C <= rChillWaterTemp_ChC_C)) OR ((rChillWaterTemp_ChC_C <= rChillWaterTemp_ChA_C) AND (rChillWaterTemp_ChA_C <= rChillWaterTemp_ChB_C)) THEN
        rVotedChillWaterTemp_C := rChillWaterTemp_ChA_C;
    ELSE
        rVotedChillWaterTemp_C := rChillWaterTemp_ChC_C;
    END_IF;
    Tmr6_WaterTmp_LastValid := rVotedChillWaterTemp_C;
ELSIF (NOT Tmr6_WaterTmp_FaultA) AND (NOT Tmr6_WaterTmp_FaultB) AND Tmr6_WaterTmp_FaultC THEN
    Tmr6_WaterTmp_Mode := 1; (* Degraded 1oo2 A-B *)
    bTmrAnyDegraded := TRUE;
    rVotedChillWaterTemp_C := 0.85 * (0.5 * (rChillWaterTemp_ChA_C + rChillWaterTemp_ChB_C)) + 0.15 * Tmr6_WaterTmp_PrevVoted;
    Tmr6_WaterTmp_LastValid := rVotedChillWaterTemp_C;
ELSIF Tmr6_WaterTmp_FaultA AND (NOT Tmr6_WaterTmp_FaultB) AND (NOT Tmr6_WaterTmp_FaultC) THEN
    Tmr6_WaterTmp_Mode := 2; (* Degraded 1oo2 B-C *)
    bTmrAnyDegraded := TRUE;
    rVotedChillWaterTemp_C := 0.85 * (0.5 * (rChillWaterTemp_ChB_C + rChillWaterTemp_ChC_C)) + 0.15 * Tmr6_WaterTmp_PrevVoted;
    Tmr6_WaterTmp_LastValid := rVotedChillWaterTemp_C;
ELSIF (NOT Tmr6_WaterTmp_FaultA) AND Tmr6_WaterTmp_FaultB AND (NOT Tmr6_WaterTmp_FaultC) THEN
    Tmr6_WaterTmp_Mode := 3; (* Degraded 1oo2 A-C *)
    bTmrAnyDegraded := TRUE;
    rVotedChillWaterTemp_C := 0.85 * (0.5 * (rChillWaterTemp_ChA_C + rChillWaterTemp_ChC_C)) + 0.15 * Tmr6_WaterTmp_PrevVoted;
    Tmr6_WaterTmp_LastValid := rVotedChillWaterTemp_C;
ELSIF (NOT Tmr6_WaterTmp_FaultA) AND Tmr6_WaterTmp_FaultB AND Tmr6_WaterTmp_FaultC THEN
    Tmr6_WaterTmp_Mode := 4; (* Degraded 1oo1 Ch-A only *)
    bTmrAnyDegraded := TRUE;
    rVotedChillWaterTemp_C := 0.70 * rChillWaterTemp_ChA_C + 0.30 * Tmr6_WaterTmp_PrevVoted;
    Tmr6_WaterTmp_LastValid := rVotedChillWaterTemp_C;
ELSIF Tmr6_WaterTmp_FaultA AND (NOT Tmr6_WaterTmp_FaultB) AND Tmr6_WaterTmp_FaultC THEN
    Tmr6_WaterTmp_Mode := 4; (* Degraded 1oo1 Ch-B only *)
    bTmrAnyDegraded := TRUE;
    rVotedChillWaterTemp_C := 0.70 * rChillWaterTemp_ChB_C + 0.30 * Tmr6_WaterTmp_PrevVoted;
    Tmr6_WaterTmp_LastValid := rVotedChillWaterTemp_C;
ELSIF Tmr6_WaterTmp_FaultA AND Tmr6_WaterTmp_FaultB AND (NOT Tmr6_WaterTmp_FaultC) THEN
    Tmr6_WaterTmp_Mode := 4; (* Degraded 1oo1 Ch-C only *)
    bTmrAnyDegraded := TRUE;
    rVotedChillWaterTemp_C := 0.70 * rChillWaterTemp_ChC_C + 0.30 * Tmr6_WaterTmp_PrevVoted;
    Tmr6_WaterTmp_LastValid := rVotedChillWaterTemp_C;
ELSE
    Tmr6_WaterTmp_Mode := 5; (* Complete Triad Failure: Hold Last Valid *)
    bTmrAnyDegraded := TRUE;
    bTmrAnyFault := TRUE;
    rVotedChillWaterTemp_C := Tmr6_WaterTmp_LastValid;
END_IF;

(* --- 7-Extruder Melt Mass Throughput & Layer Distribution Aggregation --- *)
rTotalMassFlow_kgh := rExtA_MassFlow_kgh + rExtB_MassFlow_kgh + rExtC_MassFlow_kgh + rExtD_MassFlow_kgh + rExtE_MassFlow_kgh + rExtF_MassFlow_kgh + rExtG_MassFlow_kgh;
IF rTotalMassFlow_kgh > 5.0 THEN
    rExtA_ActualShare_pct := (rExtA_MassFlow_kgh / rTotalMassFlow_kgh) * 100.0;
    rExtB_ActualShare_pct := (rExtB_MassFlow_kgh / rTotalMassFlow_kgh) * 100.0;
    rExtC_ActualShare_pct := (rExtC_MassFlow_kgh / rTotalMassFlow_kgh) * 100.0;
    rExtD_ActualShare_pct := (rExtD_MassFlow_kgh / rTotalMassFlow_kgh) * 100.0;
    rExtE_ActualShare_pct := (rExtE_MassFlow_kgh / rTotalMassFlow_kgh) * 100.0;
    rExtF_ActualShare_pct := (rExtF_MassFlow_kgh / rTotalMassFlow_kgh) * 100.0;
    rExtG_ActualShare_pct := (rExtG_MassFlow_kgh / rTotalMassFlow_kgh) * 100.0;
ELSE
    rExtA_ActualShare_pct := rExtA_TargetShare_pct;
    rExtB_ActualShare_pct := rExtB_TargetShare_pct;
    rExtC_ActualShare_pct := rExtC_TargetShare_pct;
    rExtD_ActualShare_pct := rExtD_TargetShare_pct;
    rExtE_ActualShare_pct := rExtE_TargetShare_pct;
    rExtF_ActualShare_pct := rExtF_TargetShare_pct;
    rExtG_ActualShare_pct := rExtG_TargetShare_pct;
END_IF;

(* Compute live draw-down ratio and neck-in mapping factor *)
IF rTargetThickness_um > 1.0 THEN
    rEstDrawDownRatio := 1000.0 / rTargetThickness_um;
ELSE
    rEstDrawDownRatio := 8.33;
END_IF;
IF rTargetDieWidth_mm > 100.0 THEN
    rEstNeckInFactor := (rTargetDieWidth_mm - rMeasuredNeckIn_mm) / rTargetDieWidth_mm;
    IF rEstNeckInFactor < 0.70 THEN
        rEstNeckInFactor := 0.70;
    ELSIF rEstNeckInFactor > 0.99 THEN
        rEstNeckInFactor := 0.99;
    END_IF;
ELSE
    rEstNeckInFactor := 0.92;
END_IF;
(* ============================================================================================================ *)
(* === PHASE 2: FIRST-PRINCIPLES CYBER-PHYSICAL STATE-SPACE ESTIMATION (8x8 OBSERVER & MELT RHEOLOGY) === *)
(* ============================================================================================================ *)
(* 2.1: 7-Extruder Apparent Wall Shear Rate [1/s] and Arrhenius-Cross Melt Viscosity [Pa*s] *)
(* Extruder A (mLLDPE Sealant): T_ref=195.0 [deg C], eta0=420.0 [Pa*s], n=0.42 *)
rExtA_ShearRate_1s := (rExtA_GearPumpRpm * 3.85) + (rExtA_MassFlow_kgh * 0.145);
IF rExtA_ShearRate_1s < 5.0 THEN
    rExtA_ShearRate_1s := 5.0;
END_IF;
rExtA_AppVisc_Pas := 420.0 * EXP(-0.0220 * (rExtA_MeltTemp_C - 195.0)) / (1.0 + 0.018 * rExtA_ShearRate_1s);
IF rExtA_AppVisc_Pas < 40.0 THEN
    rExtA_AppVisc_Pas := 40.0;
ELSIF rExtA_AppVisc_Pas > 4500.0 THEN
    rExtA_AppVisc_Pas := 4500.0;
END_IF;
IF rExtA_MassFlow_kgh > 2.0 THEN
    rExtA_SpecEnergy_kWhkg := rExtA_MotorPower_kW / rExtA_MassFlow_kgh;
ELSE
    rExtA_SpecEnergy_kWhkg := 0.0;
END_IF;

(* Extruder B (MAH-g-PE Tie): T_ref=205.0 [deg C], eta0=380.0 [Pa*s], n=0.45 *)
rExtB_ShearRate_1s := (rExtB_GearPumpRpm * 3.85) + (rExtB_MassFlow_kgh * 0.145);
IF rExtB_ShearRate_1s < 5.0 THEN
    rExtB_ShearRate_1s := 5.0;
END_IF;
rExtB_AppVisc_Pas := 380.0 * EXP(-0.0200 * (rExtB_MeltTemp_C - 205.0)) / (1.0 + 0.018 * rExtB_ShearRate_1s);
IF rExtB_AppVisc_Pas < 40.0 THEN
    rExtB_AppVisc_Pas := 40.0;
ELSIF rExtB_AppVisc_Pas > 4500.0 THEN
    rExtB_AppVisc_Pas := 4500.0;
END_IF;
IF rExtB_MassFlow_kgh > 2.0 THEN
    rExtB_SpecEnergy_kWhkg := rExtB_MotorPower_kW / rExtB_MassFlow_kgh;
ELSE
    rExtB_SpecEnergy_kWhkg := 0.0;
END_IF;

(* Extruder C (PA6 Structural): T_ref=248.0 [deg C], eta0=510.0 [Pa*s], n=0.38 *)
rExtC_ShearRate_1s := (rExtC_GearPumpRpm * 3.85) + (rExtC_MassFlow_kgh * 0.145);
IF rExtC_ShearRate_1s < 5.0 THEN
    rExtC_ShearRate_1s := 5.0;
END_IF;
rExtC_AppVisc_Pas := 510.0 * EXP(-0.0310 * (rExtC_MeltTemp_C - 248.0)) / (1.0 + 0.018 * rExtC_ShearRate_1s);
IF rExtC_AppVisc_Pas < 40.0 THEN
    rExtC_AppVisc_Pas := 40.0;
ELSIF rExtC_AppVisc_Pas > 4500.0 THEN
    rExtC_AppVisc_Pas := 4500.0;
END_IF;
IF rExtC_MassFlow_kgh > 2.0 THEN
    rExtC_SpecEnergy_kWhkg := rExtC_MotorPower_kW / rExtC_MassFlow_kgh;
ELSE
    rExtC_SpecEnergy_kWhkg := 0.0;
END_IF;

(* Extruder D (EVOH-32 Core Barrier): T_ref=218.0 [deg C], eta0=740.0 [Pa*s], n=0.34 *)
rExtD_ShearRate_1s := (rExtD_GearPumpRpm * 3.85) + (rExtD_MassFlow_kgh * 0.145);
IF rExtD_ShearRate_1s < 5.0 THEN
    rExtD_ShearRate_1s := 5.0;
END_IF;
rExtD_AppVisc_Pas := 740.0 * EXP(-0.0360 * (rExtD_MeltTemp_C - 218.0)) / (1.0 + 0.018 * rExtD_ShearRate_1s);
IF rExtD_AppVisc_Pas < 40.0 THEN
    rExtD_AppVisc_Pas := 40.0;
ELSIF rExtD_AppVisc_Pas > 4500.0 THEN
    rExtD_AppVisc_Pas := 4500.0;
END_IF;
IF rExtD_MassFlow_kgh > 2.0 THEN
    rExtD_SpecEnergy_kWhkg := rExtD_MotorPower_kW / rExtD_MassFlow_kgh;
ELSE
    rExtD_SpecEnergy_kWhkg := 0.0;
END_IF;

(* Extruder E (PA6 Structural): T_ref=248.0 [deg C], eta0=510.0 [Pa*s], n=0.38 *)
rExtE_ShearRate_1s := (rExtE_GearPumpRpm * 3.85) + (rExtE_MassFlow_kgh * 0.145);
IF rExtE_ShearRate_1s < 5.0 THEN
    rExtE_ShearRate_1s := 5.0;
END_IF;
rExtE_AppVisc_Pas := 510.0 * EXP(-0.0310 * (rExtE_MeltTemp_C - 248.0)) / (1.0 + 0.018 * rExtE_ShearRate_1s);
IF rExtE_AppVisc_Pas < 40.0 THEN
    rExtE_AppVisc_Pas := 40.0;
ELSIF rExtE_AppVisc_Pas > 4500.0 THEN
    rExtE_AppVisc_Pas := 4500.0;
END_IF;
IF rExtE_MassFlow_kgh > 2.0 THEN
    rExtE_SpecEnergy_kWhkg := rExtE_MotorPower_kW / rExtE_MassFlow_kgh;
ELSE
    rExtE_SpecEnergy_kWhkg := 0.0;
END_IF;

(* Extruder F (MAH-g-PE Tie): T_ref=205.0 [deg C], eta0=380.0 [Pa*s], n=0.45 *)
rExtF_ShearRate_1s := (rExtF_GearPumpRpm * 3.85) + (rExtF_MassFlow_kgh * 0.145);
IF rExtF_ShearRate_1s < 5.0 THEN
    rExtF_ShearRate_1s := 5.0;
END_IF;
rExtF_AppVisc_Pas := 380.0 * EXP(-0.0200 * (rExtF_MeltTemp_C - 205.0)) / (1.0 + 0.018 * rExtF_ShearRate_1s);
IF rExtF_AppVisc_Pas < 40.0 THEN
    rExtF_AppVisc_Pas := 40.0;
ELSIF rExtF_AppVisc_Pas > 4500.0 THEN
    rExtF_AppVisc_Pas := 4500.0;
END_IF;
IF rExtF_MassFlow_kgh > 2.0 THEN
    rExtF_SpecEnergy_kWhkg := rExtF_MotorPower_kW / rExtF_MassFlow_kgh;
ELSE
    rExtF_SpecEnergy_kWhkg := 0.0;
END_IF;

(* Extruder G (PP/LLDPE Outer Skin): T_ref=212.0 [deg C], eta0=445.0 [Pa*s], n=0.41 *)
rExtG_ShearRate_1s := (rExtG_GearPumpRpm * 3.85) + (rExtG_MassFlow_kgh * 0.145);
IF rExtG_ShearRate_1s < 5.0 THEN
    rExtG_ShearRate_1s := 5.0;
END_IF;
rExtG_AppVisc_Pas := 445.0 * EXP(-0.0240 * (rExtG_MeltTemp_C - 212.0)) / (1.0 + 0.018 * rExtG_ShearRate_1s);
IF rExtG_AppVisc_Pas < 40.0 THEN
    rExtG_AppVisc_Pas := 40.0;
ELSIF rExtG_AppVisc_Pas > 4500.0 THEN
    rExtG_AppVisc_Pas := 4500.0;
END_IF;
IF rExtG_MassFlow_kgh > 2.0 THEN
    rExtG_SpecEnergy_kWhkg := rExtG_MotorPower_kW / rExtG_MassFlow_kgh;
ELSE
    rExtG_SpecEnergy_kWhkg := 0.0;
END_IF;

(* 2.2: Assemble Normalized Deviation Measurement Vector y[k] from TMR Voted Sensors *)
arY_Meas[1] := rVotedGaugeThick_um - rTargetThickness_um;             (* State 1: Total thickness error [um] *)
arY_Meas[2] := rIrEvohLayerMeas_pct - rTargetEvohShare_pct;          (* State 2: EVOH barrier share error [%] *)
arY_Meas[3] := rVotedFbMeltPress_bar - 145.0;                        (* State 3: Feedblock pressure dev [bar] *)
arY_Meas[4] := rVotedEvohMeltTemp_C - 218.0;                         (* State 4: Die melt temperature dev [deg C] *)
arY_Meas[5] := rVotedVacBoxCh1_mbar - (-12.5);                       (* State 5: Vacuum Ch-1 pressure dev [mbar] *)
arY_Meas[6] := rVotedChillWaterTemp_C - 22.0;                        (* State 6: Chill water supply dev [deg C] *)
arY_Meas[7] := (rWebTensionNip_N - 410.0) * 0.05;                    (* State 7: Web tension normalized [N/mm2] *)
arY_Meas[8] := (0.5 * (rElectroPinVoltLeft_kV + rElectroPinVoltRight_kV)) - 16.5; (* State 8: Pinning [kV] *)

(* 2.3: Explicit Unrolled Output Prediction: y_hat[k] = C*x[k] + D*u[k] *)
arY_Hat[1] := (rC_1_1 * arX_State[1]) + (rC_1_2 * arX_State[2]) + (rC_1_3 * arX_State[3]) + (rC_1_4 * arX_State[4]) + (rC_1_5 * arX_State[5]) + (rC_1_6 * arX_State[6]) + (rC_1_7 * arX_State[7]) + (rC_1_8 * arX_State[8])
             + (rD_1_1 * arU_Control[1]) + (rD_1_2 * arU_Control[2]) + (rD_1_3 * arU_Control[3]) + (rD_1_4 * arU_Control[4]) + (rD_1_5 * arU_Control[5]) + (rD_1_6 * arU_Control[6]) + (rD_1_7 * arU_Control[7]) + (rD_1_8 * arU_Control[8]);
arY_Hat[2] := (rC_2_1 * arX_State[1]) + (rC_2_2 * arX_State[2]) + (rC_2_3 * arX_State[3]) + (rC_2_4 * arX_State[4]) + (rC_2_5 * arX_State[5]) + (rC_2_6 * arX_State[6]) + (rC_2_7 * arX_State[7]) + (rC_2_8 * arX_State[8])
             + (rD_2_1 * arU_Control[1]) + (rD_2_2 * arU_Control[2]) + (rD_2_3 * arU_Control[3]) + (rD_2_4 * arU_Control[4]) + (rD_2_5 * arU_Control[5]) + (rD_2_6 * arU_Control[6]) + (rD_2_7 * arU_Control[7]) + (rD_2_8 * arU_Control[8]);
arY_Hat[3] := (rC_3_1 * arX_State[1]) + (rC_3_2 * arX_State[2]) + (rC_3_3 * arX_State[3]) + (rC_3_4 * arX_State[4]) + (rC_3_5 * arX_State[5]) + (rC_3_6 * arX_State[6]) + (rC_3_7 * arX_State[7]) + (rC_3_8 * arX_State[8])
             + (rD_3_1 * arU_Control[1]) + (rD_3_2 * arU_Control[2]) + (rD_3_3 * arU_Control[3]) + (rD_3_4 * arU_Control[4]) + (rD_3_5 * arU_Control[5]) + (rD_3_6 * arU_Control[6]) + (rD_3_7 * arU_Control[7]) + (rD_3_8 * arU_Control[8]);
arY_Hat[4] := (rC_4_1 * arX_State[1]) + (rC_4_2 * arX_State[2]) + (rC_4_3 * arX_State[3]) + (rC_4_4 * arX_State[4]) + (rC_4_5 * arX_State[5]) + (rC_4_6 * arX_State[6]) + (rC_4_7 * arX_State[7]) + (rC_4_8 * arX_State[8])
             + (rD_4_1 * arU_Control[1]) + (rD_4_2 * arU_Control[2]) + (rD_4_3 * arU_Control[3]) + (rD_4_4 * arU_Control[4]) + (rD_4_5 * arU_Control[5]) + (rD_4_6 * arU_Control[6]) + (rD_4_7 * arU_Control[7]) + (rD_4_8 * arU_Control[8]);
arY_Hat[5] := (rC_5_1 * arX_State[1]) + (rC_5_2 * arX_State[2]) + (rC_5_3 * arX_State[3]) + (rC_5_4 * arX_State[4]) + (rC_5_5 * arX_State[5]) + (rC_5_6 * arX_State[6]) + (rC_5_7 * arX_State[7]) + (rC_5_8 * arX_State[8])
             + (rD_5_1 * arU_Control[1]) + (rD_5_2 * arU_Control[2]) + (rD_5_3 * arU_Control[3]) + (rD_5_4 * arU_Control[4]) + (rD_5_5 * arU_Control[5]) + (rD_5_6 * arU_Control[6]) + (rD_5_7 * arU_Control[7]) + (rD_5_8 * arU_Control[8]);
arY_Hat[6] := (rC_6_1 * arX_State[1]) + (rC_6_2 * arX_State[2]) + (rC_6_3 * arX_State[3]) + (rC_6_4 * arX_State[4]) + (rC_6_5 * arX_State[5]) + (rC_6_6 * arX_State[6]) + (rC_6_7 * arX_State[7]) + (rC_6_8 * arX_State[8])
             + (rD_6_1 * arU_Control[1]) + (rD_6_2 * arU_Control[2]) + (rD_6_3 * arU_Control[3]) + (rD_6_4 * arU_Control[4]) + (rD_6_5 * arU_Control[5]) + (rD_6_6 * arU_Control[6]) + (rD_6_7 * arU_Control[7]) + (rD_6_8 * arU_Control[8]);
arY_Hat[7] := (rC_7_1 * arX_State[1]) + (rC_7_2 * arX_State[2]) + (rC_7_3 * arX_State[3]) + (rC_7_4 * arX_State[4]) + (rC_7_5 * arX_State[5]) + (rC_7_6 * arX_State[6]) + (rC_7_7 * arX_State[7]) + (rC_7_8 * arX_State[8])
             + (rD_7_1 * arU_Control[1]) + (rD_7_2 * arU_Control[2]) + (rD_7_3 * arU_Control[3]) + (rD_7_4 * arU_Control[4]) + (rD_7_5 * arU_Control[5]) + (rD_7_6 * arU_Control[6]) + (rD_7_7 * arU_Control[7]) + (rD_7_8 * arU_Control[8]);
arY_Hat[8] := (rC_8_1 * arX_State[1]) + (rC_8_2 * arX_State[2]) + (rC_8_3 * arX_State[3]) + (rC_8_4 * arX_State[4]) + (rC_8_5 * arX_State[5]) + (rC_8_6 * arX_State[6]) + (rC_8_7 * arX_State[7]) + (rC_8_8 * arX_State[8])
             + (rD_8_1 * arU_Control[1]) + (rD_8_2 * arU_Control[2]) + (rD_8_3 * arU_Control[3]) + (rD_8_4 * arU_Control[4]) + (rD_8_5 * arU_Control[5]) + (rD_8_6 * arU_Control[6]) + (rD_8_7 * arU_Control[7]) + (rD_8_8 * arU_Control[8]);

(* 2.4: Innovation Residual e[k] = y_meas[k] - y_hat[k] with Outlier Clamping *)
arY_Innov[1] := arY_Meas[1] - arY_Hat[1];
IF arY_Innov[1] > 50.0 THEN
    arY_Innov[1] := 50.0;
ELSIF arY_Innov[1] < -50.0 THEN
    arY_Innov[1] := -50.0;
END_IF;
arY_Innov[2] := arY_Meas[2] - arY_Hat[2];
IF arY_Innov[2] > 50.0 THEN
    arY_Innov[2] := 50.0;
ELSIF arY_Innov[2] < -50.0 THEN
    arY_Innov[2] := -50.0;
END_IF;
arY_Innov[3] := arY_Meas[3] - arY_Hat[3];
IF arY_Innov[3] > 50.0 THEN
    arY_Innov[3] := 50.0;
ELSIF arY_Innov[3] < -50.0 THEN
    arY_Innov[3] := -50.0;
END_IF;
arY_Innov[4] := arY_Meas[4] - arY_Hat[4];
IF arY_Innov[4] > 50.0 THEN
    arY_Innov[4] := 50.0;
ELSIF arY_Innov[4] < -50.0 THEN
    arY_Innov[4] := -50.0;
END_IF;
arY_Innov[5] := arY_Meas[5] - arY_Hat[5];
IF arY_Innov[5] > 50.0 THEN
    arY_Innov[5] := 50.0;
ELSIF arY_Innov[5] < -50.0 THEN
    arY_Innov[5] := -50.0;
END_IF;
arY_Innov[6] := arY_Meas[6] - arY_Hat[6];
IF arY_Innov[6] > 50.0 THEN
    arY_Innov[6] := 50.0;
ELSIF arY_Innov[6] < -50.0 THEN
    arY_Innov[6] := -50.0;
END_IF;
arY_Innov[7] := arY_Meas[7] - arY_Hat[7];
IF arY_Innov[7] > 50.0 THEN
    arY_Innov[7] := 50.0;
ELSIF arY_Innov[7] < -50.0 THEN
    arY_Innov[7] := -50.0;
END_IF;
arY_Innov[8] := arY_Meas[8] - arY_Hat[8];
IF arY_Innov[8] > 50.0 THEN
    arY_Innov[8] := 50.0;
ELSIF arY_Innov[8] < -50.0 THEN
    arY_Innov[8] := -50.0;
END_IF;

(* 2.5: Explicit Unrolled Luenberger State Propagation: x[k+1] = A*x[k] + B*u[k] + L*e[k] *)
arX_Next[1] := (rA_1_1 * arX_State[1]) + (rA_1_2 * arX_State[2]) + (rA_1_3 * arX_State[3]) + (rA_1_4 * arX_State[4]) + (rA_1_5 * arX_State[5]) + (rA_1_6 * arX_State[6]) + (rA_1_7 * arX_State[7]) + (rA_1_8 * arX_State[8])
              + (rB_1_1 * arU_Control[1]) + (rB_1_2 * arU_Control[2]) + (rB_1_3 * arU_Control[3]) + (rB_1_4 * arU_Control[4]) + (rB_1_5 * arU_Control[5]) + (rB_1_6 * arU_Control[6]) + (rB_1_7 * arU_Control[7]) + (rB_1_8 * arU_Control[8])
              + (rL_1_1 * arY_Innov[1]) + (rL_1_2 * arY_Innov[2]) + (rL_1_3 * arY_Innov[3]) + (rL_1_4 * arY_Innov[4]) + (rL_1_5 * arY_Innov[5]) + (rL_1_6 * arY_Innov[6]) + (rL_1_7 * arY_Innov[7]) + (rL_1_8 * arY_Innov[8]);
arX_Next[2] := (rA_2_1 * arX_State[1]) + (rA_2_2 * arX_State[2]) + (rA_2_3 * arX_State[3]) + (rA_2_4 * arX_State[4]) + (rA_2_5 * arX_State[5]) + (rA_2_6 * arX_State[6]) + (rA_2_7 * arX_State[7]) + (rA_2_8 * arX_State[8])
              + (rB_2_1 * arU_Control[1]) + (rB_2_2 * arU_Control[2]) + (rB_2_3 * arU_Control[3]) + (rB_2_4 * arU_Control[4]) + (rB_2_5 * arU_Control[5]) + (rB_2_6 * arU_Control[6]) + (rB_2_7 * arU_Control[7]) + (rB_2_8 * arU_Control[8])
              + (rL_2_1 * arY_Innov[1]) + (rL_2_2 * arY_Innov[2]) + (rL_2_3 * arY_Innov[3]) + (rL_2_4 * arY_Innov[4]) + (rL_2_5 * arY_Innov[5]) + (rL_2_6 * arY_Innov[6]) + (rL_2_7 * arY_Innov[7]) + (rL_2_8 * arY_Innov[8]);
arX_Next[3] := (rA_3_1 * arX_State[1]) + (rA_3_2 * arX_State[2]) + (rA_3_3 * arX_State[3]) + (rA_3_4 * arX_State[4]) + (rA_3_5 * arX_State[5]) + (rA_3_6 * arX_State[6]) + (rA_3_7 * arX_State[7]) + (rA_3_8 * arX_State[8])
              + (rB_3_1 * arU_Control[1]) + (rB_3_2 * arU_Control[2]) + (rB_3_3 * arU_Control[3]) + (rB_3_4 * arU_Control[4]) + (rB_3_5 * arU_Control[5]) + (rB_3_6 * arU_Control[6]) + (rB_3_7 * arU_Control[7]) + (rB_3_8 * arU_Control[8])
              + (rL_3_1 * arY_Innov[1]) + (rL_3_2 * arY_Innov[2]) + (rL_3_3 * arY_Innov[3]) + (rL_3_4 * arY_Innov[4]) + (rL_3_5 * arY_Innov[5]) + (rL_3_6 * arY_Innov[6]) + (rL_3_7 * arY_Innov[7]) + (rL_3_8 * arY_Innov[8]);
arX_Next[4] := (rA_4_1 * arX_State[1]) + (rA_4_2 * arX_State[2]) + (rA_4_3 * arX_State[3]) + (rA_4_4 * arX_State[4]) + (rA_4_5 * arX_State[5]) + (rA_4_6 * arX_State[6]) + (rA_4_7 * arX_State[7]) + (rA_4_8 * arX_State[8])
              + (rB_4_1 * arU_Control[1]) + (rB_4_2 * arU_Control[2]) + (rB_4_3 * arU_Control[3]) + (rB_4_4 * arU_Control[4]) + (rB_4_5 * arU_Control[5]) + (rB_4_6 * arU_Control[6]) + (rB_4_7 * arU_Control[7]) + (rB_4_8 * arU_Control[8])
              + (rL_4_1 * arY_Innov[1]) + (rL_4_2 * arY_Innov[2]) + (rL_4_3 * arY_Innov[3]) + (rL_4_4 * arY_Innov[4]) + (rL_4_5 * arY_Innov[5]) + (rL_4_6 * arY_Innov[6]) + (rL_4_7 * arY_Innov[7]) + (rL_4_8 * arY_Innov[8]);
arX_Next[5] := (rA_5_1 * arX_State[1]) + (rA_5_2 * arX_State[2]) + (rA_5_3 * arX_State[3]) + (rA_5_4 * arX_State[4]) + (rA_5_5 * arX_State[5]) + (rA_5_6 * arX_State[6]) + (rA_5_7 * arX_State[7]) + (rA_5_8 * arX_State[8])
              + (rB_5_1 * arU_Control[1]) + (rB_5_2 * arU_Control[2]) + (rB_5_3 * arU_Control[3]) + (rB_5_4 * arU_Control[4]) + (rB_5_5 * arU_Control[5]) + (rB_5_6 * arU_Control[6]) + (rB_5_7 * arU_Control[7]) + (rB_5_8 * arU_Control[8])
              + (rL_5_1 * arY_Innov[1]) + (rL_5_2 * arY_Innov[2]) + (rL_5_3 * arY_Innov[3]) + (rL_5_4 * arY_Innov[4]) + (rL_5_5 * arY_Innov[5]) + (rL_5_6 * arY_Innov[6]) + (rL_5_7 * arY_Innov[7]) + (rL_5_8 * arY_Innov[8]);
arX_Next[6] := (rA_6_1 * arX_State[1]) + (rA_6_2 * arX_State[2]) + (rA_6_3 * arX_State[3]) + (rA_6_4 * arX_State[4]) + (rA_6_5 * arX_State[5]) + (rA_6_6 * arX_State[6]) + (rA_6_7 * arX_State[7]) + (rA_6_8 * arX_State[8])
              + (rB_6_1 * arU_Control[1]) + (rB_6_2 * arU_Control[2]) + (rB_6_3 * arU_Control[3]) + (rB_6_4 * arU_Control[4]) + (rB_6_5 * arU_Control[5]) + (rB_6_6 * arU_Control[6]) + (rB_6_7 * arU_Control[7]) + (rB_6_8 * arU_Control[8])
              + (rL_6_1 * arY_Innov[1]) + (rL_6_2 * arY_Innov[2]) + (rL_6_3 * arY_Innov[3]) + (rL_6_4 * arY_Innov[4]) + (rL_6_5 * arY_Innov[5]) + (rL_6_6 * arY_Innov[6]) + (rL_6_7 * arY_Innov[7]) + (rL_6_8 * arY_Innov[8]);
arX_Next[7] := (rA_7_1 * arX_State[1]) + (rA_7_2 * arX_State[2]) + (rA_7_3 * arX_State[3]) + (rA_7_4 * arX_State[4]) + (rA_7_5 * arX_State[5]) + (rA_7_6 * arX_State[6]) + (rA_7_7 * arX_State[7]) + (rA_7_8 * arX_State[8])
              + (rB_7_1 * arU_Control[1]) + (rB_7_2 * arU_Control[2]) + (rB_7_3 * arU_Control[3]) + (rB_7_4 * arU_Control[4]) + (rB_7_5 * arU_Control[5]) + (rB_7_6 * arU_Control[6]) + (rB_7_7 * arU_Control[7]) + (rB_7_8 * arU_Control[8])
              + (rL_7_1 * arY_Innov[1]) + (rL_7_2 * arY_Innov[2]) + (rL_7_3 * arY_Innov[3]) + (rL_7_4 * arY_Innov[4]) + (rL_7_5 * arY_Innov[5]) + (rL_7_6 * arY_Innov[6]) + (rL_7_7 * arY_Innov[7]) + (rL_7_8 * arY_Innov[8]);
arX_Next[8] := (rA_8_1 * arX_State[1]) + (rA_8_2 * arX_State[2]) + (rA_8_3 * arX_State[3]) + (rA_8_4 * arX_State[4]) + (rA_8_5 * arX_State[5]) + (rA_8_6 * arX_State[6]) + (rA_8_7 * arX_State[7]) + (rA_8_8 * arX_State[8])
              + (rB_8_1 * arU_Control[1]) + (rB_8_2 * arU_Control[2]) + (rB_8_3 * arU_Control[3]) + (rB_8_4 * arU_Control[4]) + (rB_8_5 * arU_Control[5]) + (rB_8_6 * arU_Control[6]) + (rB_8_7 * arU_Control[7]) + (rB_8_8 * arU_Control[8])
              + (rL_8_1 * arY_Innov[1]) + (rL_8_2 * arY_Innov[2]) + (rL_8_3 * arY_Innov[3]) + (rL_8_4 * arY_Innov[4]) + (rL_8_5 * arY_Innov[5]) + (rL_8_6 * arY_Innov[6]) + (rL_8_7 * arY_Innov[7]) + (rL_8_8 * arY_Innov[8]);

(* 2.6: Commit State Vector Update x[k] <- x[k+1] with Physical State Bounds *)
IF arX_Next[1] > 60.0 THEN
    arX_State[1] := 60.0; (* Clamp Total film gauge deviation [um] *)
ELSIF arX_Next[1] < -60.0 THEN
    arX_State[1] := -60.0; (* Clamp Total film gauge deviation [um] *)
ELSE
    arX_State[1] := arX_Next[1];
END_IF;
IF arX_Next[2] > 10.0 THEN
    arX_State[2] := 10.0; (* Clamp EVOH layer share deviation [%] *)
ELSIF arX_Next[2] < -10.0 THEN
    arX_State[2] := -10.0; (* Clamp EVOH layer share deviation [%] *)
ELSE
    arX_State[2] := arX_Next[2];
END_IF;
IF arX_Next[3] > 120.0 THEN
    arX_State[3] := 120.0; (* Clamp Feedblock melt pressure deviation [bar] *)
ELSIF arX_Next[3] < -120.0 THEN
    arX_State[3] := -120.0; (* Clamp Feedblock melt pressure deviation [bar] *)
ELSE
    arX_State[3] := arX_Next[3];
END_IF;
IF arX_Next[4] > 40.0 THEN
    arX_State[4] := 40.0; (* Clamp EVOH melt temperature deviation [deg C] *)
ELSIF arX_Next[4] < -40.0 THEN
    arX_State[4] := -40.0; (* Clamp EVOH melt temperature deviation [deg C] *)
ELSE
    arX_State[4] := arX_Next[4];
END_IF;
IF arX_Next[5] > 25.0 THEN
    arX_State[5] := 25.0; (* Clamp Vacuum box pressure deviation [mbar] *)
ELSIF arX_Next[5] < -25.0 THEN
    arX_State[5] := -25.0; (* Clamp Vacuum box pressure deviation [mbar] *)
ELSE
    arX_State[5] := arX_Next[5];
END_IF;
IF arX_Next[6] > 25.0 THEN
    arX_State[6] := 25.0; (* Clamp Chill roll thermal deviation [deg C] *)
ELSIF arX_Next[6] < -15.0 THEN
    arX_State[6] := -15.0; (* Clamp Chill roll thermal deviation [deg C] *)
ELSE
    arX_State[6] := arX_Next[6];
END_IF;
IF arX_Next[7] > 30.0 THEN
    arX_State[7] := 30.0; (* Clamp Web draw-down tension deviation [N/mm2] *)
ELSIF arX_Next[7] < -30.0 THEN
    arX_State[7] := -30.0; (* Clamp Web draw-down tension deviation [N/mm2] *)
ELSE
    arX_State[7] := arX_Next[7];
END_IF;
IF arX_Next[8] > 16.5 THEN
    arX_State[8] := 16.5; (* Clamp Electrostatic pinning voltage deviation [kV] *)
ELSIF arX_Next[8] < -16.5 THEN
    arX_State[8] := -16.5; (* Clamp Electrostatic pinning voltage deviation [kV] *)
ELSE
    arX_State[8] := arX_Next[8];
END_IF;
(* ============================================================================================================ *)
(* === PHASE 3: RECEDING-HORIZON MPC OPTIMIZATION (N=8) & 64-BOLT AUTOMATIC DIE LIP CONTROL === *)
(* ============================================================================================================ *)
(* 3.1: Receding-Horizon MPC Optimization over N=8 Steps with Unrolled PGD *)
IF (ePackML_State = 6) AND bAutoMpcEnable AND (NOT bSafetyTripActive) THEN
    (* Warm-start horizon control moves from previous shifted sequence *)
    rMpcU_H1_I1 := rMpcU_H2_I1;
    rMpcU_H1_I2 := rMpcU_H2_I2;
    rMpcU_H1_I3 := rMpcU_H2_I3;
    rMpcU_H1_I4 := rMpcU_H2_I4;
    rMpcU_H1_I5 := rMpcU_H2_I5;
    rMpcU_H1_I6 := rMpcU_H2_I6;
    rMpcU_H1_I7 := rMpcU_H2_I7;
    rMpcU_H1_I8 := rMpcU_H2_I8;
    rMpcU_H2_I1 := rMpcU_H3_I1;
    rMpcU_H2_I2 := rMpcU_H3_I2;
    rMpcU_H2_I3 := rMpcU_H3_I3;
    rMpcU_H2_I4 := rMpcU_H3_I4;
    rMpcU_H2_I5 := rMpcU_H3_I5;
    rMpcU_H2_I6 := rMpcU_H3_I6;
    rMpcU_H2_I7 := rMpcU_H3_I7;
    rMpcU_H2_I8 := rMpcU_H3_I8;
    rMpcU_H3_I1 := rMpcU_H4_I1;
    rMpcU_H3_I2 := rMpcU_H4_I2;
    rMpcU_H3_I3 := rMpcU_H4_I3;
    rMpcU_H3_I4 := rMpcU_H4_I4;
    rMpcU_H3_I5 := rMpcU_H4_I5;
    rMpcU_H3_I6 := rMpcU_H4_I6;
    rMpcU_H3_I7 := rMpcU_H4_I7;
    rMpcU_H3_I8 := rMpcU_H4_I8;
    rMpcU_H4_I1 := rMpcU_H5_I1;
    rMpcU_H4_I2 := rMpcU_H5_I2;
    rMpcU_H4_I3 := rMpcU_H5_I3;
    rMpcU_H4_I4 := rMpcU_H5_I4;
    rMpcU_H4_I5 := rMpcU_H5_I5;
    rMpcU_H4_I6 := rMpcU_H5_I6;
    rMpcU_H4_I7 := rMpcU_H5_I7;
    rMpcU_H4_I8 := rMpcU_H5_I8;
    rMpcU_H5_I1 := rMpcU_H6_I1;
    rMpcU_H5_I2 := rMpcU_H6_I2;
    rMpcU_H5_I3 := rMpcU_H6_I3;
    rMpcU_H5_I4 := rMpcU_H6_I4;
    rMpcU_H5_I5 := rMpcU_H6_I5;
    rMpcU_H5_I6 := rMpcU_H6_I6;
    rMpcU_H5_I7 := rMpcU_H6_I7;
    rMpcU_H5_I8 := rMpcU_H6_I8;
    rMpcU_H6_I1 := rMpcU_H7_I1;
    rMpcU_H6_I2 := rMpcU_H7_I2;
    rMpcU_H6_I3 := rMpcU_H7_I3;
    rMpcU_H6_I4 := rMpcU_H7_I4;
    rMpcU_H6_I5 := rMpcU_H7_I5;
    rMpcU_H6_I6 := rMpcU_H7_I6;
    rMpcU_H6_I7 := rMpcU_H7_I7;
    rMpcU_H6_I8 := rMpcU_H7_I8;
    rMpcU_H7_I1 := rMpcU_H8_I1;
    rMpcU_H7_I2 := rMpcU_H8_I2;
    rMpcU_H7_I3 := rMpcU_H8_I3;
    rMpcU_H7_I4 := rMpcU_H8_I4;
    rMpcU_H7_I5 := rMpcU_H8_I5;
    rMpcU_H7_I6 := rMpcU_H8_I6;
    rMpcU_H7_I7 := rMpcU_H8_I7;
    rMpcU_H7_I8 := rMpcU_H8_I8;
    rMpcU_H8_I1 := 0.5 * rMpcU_H7_I1;
    rMpcU_H8_I2 := 0.5 * rMpcU_H7_I2;
    rMpcU_H8_I3 := 0.5 * rMpcU_H7_I3;
    rMpcU_H8_I4 := 0.5 * rMpcU_H7_I4;
    rMpcU_H8_I5 := 0.5 * rMpcU_H7_I5;
    rMpcU_H8_I6 := 0.5 * rMpcU_H7_I6;
    rMpcU_H8_I7 := 0.5 * rMpcU_H7_I7;
    rMpcU_H8_I8 := 0.5 * rMpcU_H7_I8;

    (* Unrolled PGD Optimization: Forward N=8 State Rollout, Adjoint Gradient & Box Projection *)
    (* Horizon Step k=1 propagation from current estimated state arX_State *)
    rMpcX_H1_S1 := (rA_1_1*arX_State[1])+(rA_1_2*arX_State[2])+(rA_1_3*arX_State[3])+(rA_1_4*arX_State[4])+(rA_1_5*arX_State[5])+(rA_1_6*arX_State[6])+(rA_1_7*arX_State[7])+(rA_1_8*arX_State[8])+(rB_1_1*rMpcU_H1_I1)+(rB_1_2*rMpcU_H1_I2)+(rB_1_3*rMpcU_H1_I3)+(rB_1_4*rMpcU_H1_I4)+(rB_1_5*rMpcU_H1_I5)+(rB_1_6*rMpcU_H1_I6)+(rB_1_7*rMpcU_H1_I7)+(rB_1_8*rMpcU_H1_I8);
    rMpcX_H1_S2 := (rA_2_1*arX_State[1])+(rA_2_2*arX_State[2])+(rA_2_3*arX_State[3])+(rA_2_4*arX_State[4])+(rA_2_5*arX_State[5])+(rA_2_6*arX_State[6])+(rA_2_7*arX_State[7])+(rA_2_8*arX_State[8])+(rB_2_1*rMpcU_H1_I1)+(rB_2_2*rMpcU_H1_I2)+(rB_2_3*rMpcU_H1_I3)+(rB_2_4*rMpcU_H1_I4)+(rB_2_5*rMpcU_H1_I5)+(rB_2_6*rMpcU_H1_I6)+(rB_2_7*rMpcU_H1_I7)+(rB_2_8*rMpcU_H1_I8);
    rMpcX_H1_S3 := (rA_3_1*arX_State[1])+(rA_3_2*arX_State[2])+(rA_3_3*arX_State[3])+(rA_3_4*arX_State[4])+(rA_3_5*arX_State[5])+(rA_3_6*arX_State[6])+(rA_3_7*arX_State[7])+(rA_3_8*arX_State[8])+(rB_3_1*rMpcU_H1_I1)+(rB_3_2*rMpcU_H1_I2)+(rB_3_3*rMpcU_H1_I3)+(rB_3_4*rMpcU_H1_I4)+(rB_3_5*rMpcU_H1_I5)+(rB_3_6*rMpcU_H1_I6)+(rB_3_7*rMpcU_H1_I7)+(rB_3_8*rMpcU_H1_I8);
    rMpcX_H1_S4 := (rA_4_1*arX_State[1])+(rA_4_2*arX_State[2])+(rA_4_3*arX_State[3])+(rA_4_4*arX_State[4])+(rA_4_5*arX_State[5])+(rA_4_6*arX_State[6])+(rA_4_7*arX_State[7])+(rA_4_8*arX_State[8])+(rB_4_1*rMpcU_H1_I1)+(rB_4_2*rMpcU_H1_I2)+(rB_4_3*rMpcU_H1_I3)+(rB_4_4*rMpcU_H1_I4)+(rB_4_5*rMpcU_H1_I5)+(rB_4_6*rMpcU_H1_I6)+(rB_4_7*rMpcU_H1_I7)+(rB_4_8*rMpcU_H1_I8);
    rMpcX_H1_S5 := (rA_5_1*arX_State[1])+(rA_5_2*arX_State[2])+(rA_5_3*arX_State[3])+(rA_5_4*arX_State[4])+(rA_5_5*arX_State[5])+(rA_5_6*arX_State[6])+(rA_5_7*arX_State[7])+(rA_5_8*arX_State[8])+(rB_5_1*rMpcU_H1_I1)+(rB_5_2*rMpcU_H1_I2)+(rB_5_3*rMpcU_H1_I3)+(rB_5_4*rMpcU_H1_I4)+(rB_5_5*rMpcU_H1_I5)+(rB_5_6*rMpcU_H1_I6)+(rB_5_7*rMpcU_H1_I7)+(rB_5_8*rMpcU_H1_I8);
    rMpcX_H1_S6 := (rA_6_1*arX_State[1])+(rA_6_2*arX_State[2])+(rA_6_3*arX_State[3])+(rA_6_4*arX_State[4])+(rA_6_5*arX_State[5])+(rA_6_6*arX_State[6])+(rA_6_7*arX_State[7])+(rA_6_8*arX_State[8])+(rB_6_1*rMpcU_H1_I1)+(rB_6_2*rMpcU_H1_I2)+(rB_6_3*rMpcU_H1_I3)+(rB_6_4*rMpcU_H1_I4)+(rB_6_5*rMpcU_H1_I5)+(rB_6_6*rMpcU_H1_I6)+(rB_6_7*rMpcU_H1_I7)+(rB_6_8*rMpcU_H1_I8);
    rMpcX_H1_S7 := (rA_7_1*arX_State[1])+(rA_7_2*arX_State[2])+(rA_7_3*arX_State[3])+(rA_7_4*arX_State[4])+(rA_7_5*arX_State[5])+(rA_7_6*arX_State[6])+(rA_7_7*arX_State[7])+(rA_7_8*arX_State[8])+(rB_7_1*rMpcU_H1_I1)+(rB_7_2*rMpcU_H1_I2)+(rB_7_3*rMpcU_H1_I3)+(rB_7_4*rMpcU_H1_I4)+(rB_7_5*rMpcU_H1_I5)+(rB_7_6*rMpcU_H1_I6)+(rB_7_7*rMpcU_H1_I7)+(rB_7_8*rMpcU_H1_I8);
    rMpcX_H1_S8 := (rA_8_1*arX_State[1])+(rA_8_2*arX_State[2])+(rA_8_3*arX_State[3])+(rA_8_4*arX_State[4])+(rA_8_5*arX_State[5])+(rA_8_6*arX_State[6])+(rA_8_7*arX_State[7])+(rA_8_8*arX_State[8])+(rB_8_1*rMpcU_H1_I1)+(rB_8_2*rMpcU_H1_I2)+(rB_8_3*rMpcU_H1_I3)+(rB_8_4*rMpcU_H1_I4)+(rB_8_5*rMpcU_H1_I5)+(rB_8_6*rMpcU_H1_I6)+(rB_8_7*rMpcU_H1_I7)+(rB_8_8*rMpcU_H1_I8);
    (* Horizon Step k=2 propagation *)
    rMpcX_H2_S1 := (rA_1_1*rMpcX_H1_S1)+(rA_1_2*rMpcX_H1_S2)+(rA_1_3*rMpcX_H1_S3)+(rA_1_4*rMpcX_H1_S4)+(rA_1_5*rMpcX_H1_S5)+(rA_1_6*rMpcX_H1_S6)+(rA_1_7*rMpcX_H1_S7)+(rA_1_8*rMpcX_H1_S8)+(rB_1_1*rMpcU_H2_I1)+(rB_1_2*rMpcU_H2_I2)+(rB_1_3*rMpcU_H2_I3)+(rB_1_4*rMpcU_H2_I4)+(rB_1_5*rMpcU_H2_I5)+(rB_1_6*rMpcU_H2_I6)+(rB_1_7*rMpcU_H2_I7)+(rB_1_8*rMpcU_H2_I8);
    rMpcX_H2_S2 := (rA_2_1*rMpcX_H1_S1)+(rA_2_2*rMpcX_H1_S2)+(rA_2_3*rMpcX_H1_S3)+(rA_2_4*rMpcX_H1_S4)+(rA_2_5*rMpcX_H1_S5)+(rA_2_6*rMpcX_H1_S6)+(rA_2_7*rMpcX_H1_S7)+(rA_2_8*rMpcX_H1_S8)+(rB_2_1*rMpcU_H2_I1)+(rB_2_2*rMpcU_H2_I2)+(rB_2_3*rMpcU_H2_I3)+(rB_2_4*rMpcU_H2_I4)+(rB_2_5*rMpcU_H2_I5)+(rB_2_6*rMpcU_H2_I6)+(rB_2_7*rMpcU_H2_I7)+(rB_2_8*rMpcU_H2_I8);
    rMpcX_H2_S3 := (rA_3_1*rMpcX_H1_S1)+(rA_3_2*rMpcX_H1_S2)+(rA_3_3*rMpcX_H1_S3)+(rA_3_4*rMpcX_H1_S4)+(rA_3_5*rMpcX_H1_S5)+(rA_3_6*rMpcX_H1_S6)+(rA_3_7*rMpcX_H1_S7)+(rA_3_8*rMpcX_H1_S8)+(rB_3_1*rMpcU_H2_I1)+(rB_3_2*rMpcU_H2_I2)+(rB_3_3*rMpcU_H2_I3)+(rB_3_4*rMpcU_H2_I4)+(rB_3_5*rMpcU_H2_I5)+(rB_3_6*rMpcU_H2_I6)+(rB_3_7*rMpcU_H2_I7)+(rB_3_8*rMpcU_H2_I8);
    rMpcX_H2_S4 := (rA_4_1*rMpcX_H1_S1)+(rA_4_2*rMpcX_H1_S2)+(rA_4_3*rMpcX_H1_S3)+(rA_4_4*rMpcX_H1_S4)+(rA_4_5*rMpcX_H1_S5)+(rA_4_6*rMpcX_H1_S6)+(rA_4_7*rMpcX_H1_S7)+(rA_4_8*rMpcX_H1_S8)+(rB_4_1*rMpcU_H2_I1)+(rB_4_2*rMpcU_H2_I2)+(rB_4_3*rMpcU_H2_I3)+(rB_4_4*rMpcU_H2_I4)+(rB_4_5*rMpcU_H2_I5)+(rB_4_6*rMpcU_H2_I6)+(rB_4_7*rMpcU_H2_I7)+(rB_4_8*rMpcU_H2_I8);
    rMpcX_H2_S5 := (rA_5_1*rMpcX_H1_S1)+(rA_5_2*rMpcX_H1_S2)+(rA_5_3*rMpcX_H1_S3)+(rA_5_4*rMpcX_H1_S4)+(rA_5_5*rMpcX_H1_S5)+(rA_5_6*rMpcX_H1_S6)+(rA_5_7*rMpcX_H1_S7)+(rA_5_8*rMpcX_H1_S8)+(rB_5_1*rMpcU_H2_I1)+(rB_5_2*rMpcU_H2_I2)+(rB_5_3*rMpcU_H2_I3)+(rB_5_4*rMpcU_H2_I4)+(rB_5_5*rMpcU_H2_I5)+(rB_5_6*rMpcU_H2_I6)+(rB_5_7*rMpcU_H2_I7)+(rB_5_8*rMpcU_H2_I8);
    rMpcX_H2_S6 := (rA_6_1*rMpcX_H1_S1)+(rA_6_2*rMpcX_H1_S2)+(rA_6_3*rMpcX_H1_S3)+(rA_6_4*rMpcX_H1_S4)+(rA_6_5*rMpcX_H1_S5)+(rA_6_6*rMpcX_H1_S6)+(rA_6_7*rMpcX_H1_S7)+(rA_6_8*rMpcX_H1_S8)+(rB_6_1*rMpcU_H2_I1)+(rB_6_2*rMpcU_H2_I2)+(rB_6_3*rMpcU_H2_I3)+(rB_6_4*rMpcU_H2_I4)+(rB_6_5*rMpcU_H2_I5)+(rB_6_6*rMpcU_H2_I6)+(rB_6_7*rMpcU_H2_I7)+(rB_6_8*rMpcU_H2_I8);
    rMpcX_H2_S7 := (rA_7_1*rMpcX_H1_S1)+(rA_7_2*rMpcX_H1_S2)+(rA_7_3*rMpcX_H1_S3)+(rA_7_4*rMpcX_H1_S4)+(rA_7_5*rMpcX_H1_S5)+(rA_7_6*rMpcX_H1_S6)+(rA_7_7*rMpcX_H1_S7)+(rA_7_8*rMpcX_H1_S8)+(rB_7_1*rMpcU_H2_I1)+(rB_7_2*rMpcU_H2_I2)+(rB_7_3*rMpcU_H2_I3)+(rB_7_4*rMpcU_H2_I4)+(rB_7_5*rMpcU_H2_I5)+(rB_7_6*rMpcU_H2_I6)+(rB_7_7*rMpcU_H2_I7)+(rB_7_8*rMpcU_H2_I8);
    rMpcX_H2_S8 := (rA_8_1*rMpcX_H1_S1)+(rA_8_2*rMpcX_H1_S2)+(rA_8_3*rMpcX_H1_S3)+(rA_8_4*rMpcX_H1_S4)+(rA_8_5*rMpcX_H1_S5)+(rA_8_6*rMpcX_H1_S6)+(rA_8_7*rMpcX_H1_S7)+(rA_8_8*rMpcX_H1_S8)+(rB_8_1*rMpcU_H2_I1)+(rB_8_2*rMpcU_H2_I2)+(rB_8_3*rMpcU_H2_I3)+(rB_8_4*rMpcU_H2_I4)+(rB_8_5*rMpcU_H2_I5)+(rB_8_6*rMpcU_H2_I6)+(rB_8_7*rMpcU_H2_I7)+(rB_8_8*rMpcU_H2_I8);
    (* Horizon Step k=3 propagation *)
    rMpcX_H3_S1 := (rA_1_1*rMpcX_H2_S1)+(rA_1_2*rMpcX_H2_S2)+(rA_1_3*rMpcX_H2_S3)+(rA_1_4*rMpcX_H2_S4)+(rA_1_5*rMpcX_H2_S5)+(rA_1_6*rMpcX_H2_S6)+(rA_1_7*rMpcX_H2_S7)+(rA_1_8*rMpcX_H2_S8)+(rB_1_1*rMpcU_H3_I1)+(rB_1_2*rMpcU_H3_I2)+(rB_1_3*rMpcU_H3_I3)+(rB_1_4*rMpcU_H3_I4)+(rB_1_5*rMpcU_H3_I5)+(rB_1_6*rMpcU_H3_I6)+(rB_1_7*rMpcU_H3_I7)+(rB_1_8*rMpcU_H3_I8);
    rMpcX_H3_S2 := (rA_2_1*rMpcX_H2_S1)+(rA_2_2*rMpcX_H2_S2)+(rA_2_3*rMpcX_H2_S3)+(rA_2_4*rMpcX_H2_S4)+(rA_2_5*rMpcX_H2_S5)+(rA_2_6*rMpcX_H2_S6)+(rA_2_7*rMpcX_H2_S7)+(rA_2_8*rMpcX_H2_S8)+(rB_2_1*rMpcU_H3_I1)+(rB_2_2*rMpcU_H3_I2)+(rB_2_3*rMpcU_H3_I3)+(rB_2_4*rMpcU_H3_I4)+(rB_2_5*rMpcU_H3_I5)+(rB_2_6*rMpcU_H3_I6)+(rB_2_7*rMpcU_H3_I7)+(rB_2_8*rMpcU_H3_I8);
    rMpcX_H3_S3 := (rA_3_1*rMpcX_H2_S1)+(rA_3_2*rMpcX_H2_S2)+(rA_3_3*rMpcX_H2_S3)+(rA_3_4*rMpcX_H2_S4)+(rA_3_5*rMpcX_H2_S5)+(rA_3_6*rMpcX_H2_S6)+(rA_3_7*rMpcX_H2_S7)+(rA_3_8*rMpcX_H2_S8)+(rB_3_1*rMpcU_H3_I1)+(rB_3_2*rMpcU_H3_I2)+(rB_3_3*rMpcU_H3_I3)+(rB_3_4*rMpcU_H3_I4)+(rB_3_5*rMpcU_H3_I5)+(rB_3_6*rMpcU_H3_I6)+(rB_3_7*rMpcU_H3_I7)+(rB_3_8*rMpcU_H3_I8);
    rMpcX_H3_S4 := (rA_4_1*rMpcX_H2_S1)+(rA_4_2*rMpcX_H2_S2)+(rA_4_3*rMpcX_H2_S3)+(rA_4_4*rMpcX_H2_S4)+(rA_4_5*rMpcX_H2_S5)+(rA_4_6*rMpcX_H2_S6)+(rA_4_7*rMpcX_H2_S7)+(rA_4_8*rMpcX_H2_S8)+(rB_4_1*rMpcU_H3_I1)+(rB_4_2*rMpcU_H3_I2)+(rB_4_3*rMpcU_H3_I3)+(rB_4_4*rMpcU_H3_I4)+(rB_4_5*rMpcU_H3_I5)+(rB_4_6*rMpcU_H3_I6)+(rB_4_7*rMpcU_H3_I7)+(rB_4_8*rMpcU_H3_I8);
    rMpcX_H3_S5 := (rA_5_1*rMpcX_H2_S1)+(rA_5_2*rMpcX_H2_S2)+(rA_5_3*rMpcX_H2_S3)+(rA_5_4*rMpcX_H2_S4)+(rA_5_5*rMpcX_H2_S5)+(rA_5_6*rMpcX_H2_S6)+(rA_5_7*rMpcX_H2_S7)+(rA_5_8*rMpcX_H2_S8)+(rB_5_1*rMpcU_H3_I1)+(rB_5_2*rMpcU_H3_I2)+(rB_5_3*rMpcU_H3_I3)+(rB_5_4*rMpcU_H3_I4)+(rB_5_5*rMpcU_H3_I5)+(rB_5_6*rMpcU_H3_I6)+(rB_5_7*rMpcU_H3_I7)+(rB_5_8*rMpcU_H3_I8);
    rMpcX_H3_S6 := (rA_6_1*rMpcX_H2_S1)+(rA_6_2*rMpcX_H2_S2)+(rA_6_3*rMpcX_H2_S3)+(rA_6_4*rMpcX_H2_S4)+(rA_6_5*rMpcX_H2_S5)+(rA_6_6*rMpcX_H2_S6)+(rA_6_7*rMpcX_H2_S7)+(rA_6_8*rMpcX_H2_S8)+(rB_6_1*rMpcU_H3_I1)+(rB_6_2*rMpcU_H3_I2)+(rB_6_3*rMpcU_H3_I3)+(rB_6_4*rMpcU_H3_I4)+(rB_6_5*rMpcU_H3_I5)+(rB_6_6*rMpcU_H3_I6)+(rB_6_7*rMpcU_H3_I7)+(rB_6_8*rMpcU_H3_I8);
    rMpcX_H3_S7 := (rA_7_1*rMpcX_H2_S1)+(rA_7_2*rMpcX_H2_S2)+(rA_7_3*rMpcX_H2_S3)+(rA_7_4*rMpcX_H2_S4)+(rA_7_5*rMpcX_H2_S5)+(rA_7_6*rMpcX_H2_S6)+(rA_7_7*rMpcX_H2_S7)+(rA_7_8*rMpcX_H2_S8)+(rB_7_1*rMpcU_H3_I1)+(rB_7_2*rMpcU_H3_I2)+(rB_7_3*rMpcU_H3_I3)+(rB_7_4*rMpcU_H3_I4)+(rB_7_5*rMpcU_H3_I5)+(rB_7_6*rMpcU_H3_I6)+(rB_7_7*rMpcU_H3_I7)+(rB_7_8*rMpcU_H3_I8);
    rMpcX_H3_S8 := (rA_8_1*rMpcX_H2_S1)+(rA_8_2*rMpcX_H2_S2)+(rA_8_3*rMpcX_H2_S3)+(rA_8_4*rMpcX_H2_S4)+(rA_8_5*rMpcX_H2_S5)+(rA_8_6*rMpcX_H2_S6)+(rA_8_7*rMpcX_H2_S7)+(rA_8_8*rMpcX_H2_S8)+(rB_8_1*rMpcU_H3_I1)+(rB_8_2*rMpcU_H3_I2)+(rB_8_3*rMpcU_H3_I3)+(rB_8_4*rMpcU_H3_I4)+(rB_8_5*rMpcU_H3_I5)+(rB_8_6*rMpcU_H3_I6)+(rB_8_7*rMpcU_H3_I7)+(rB_8_8*rMpcU_H3_I8);
    (* Horizon Step k=4 propagation *)
    rMpcX_H4_S1 := (rA_1_1*rMpcX_H3_S1)+(rA_1_2*rMpcX_H3_S2)+(rA_1_3*rMpcX_H3_S3)+(rA_1_4*rMpcX_H3_S4)+(rA_1_5*rMpcX_H3_S5)+(rA_1_6*rMpcX_H3_S6)+(rA_1_7*rMpcX_H3_S7)+(rA_1_8*rMpcX_H3_S8)+(rB_1_1*rMpcU_H4_I1)+(rB_1_2*rMpcU_H4_I2)+(rB_1_3*rMpcU_H4_I3)+(rB_1_4*rMpcU_H4_I4)+(rB_1_5*rMpcU_H4_I5)+(rB_1_6*rMpcU_H4_I6)+(rB_1_7*rMpcU_H4_I7)+(rB_1_8*rMpcU_H4_I8);
    rMpcX_H4_S2 := (rA_2_1*rMpcX_H3_S1)+(rA_2_2*rMpcX_H3_S2)+(rA_2_3*rMpcX_H3_S3)+(rA_2_4*rMpcX_H3_S4)+(rA_2_5*rMpcX_H3_S5)+(rA_2_6*rMpcX_H3_S6)+(rA_2_7*rMpcX_H3_S7)+(rA_2_8*rMpcX_H3_S8)+(rB_2_1*rMpcU_H4_I1)+(rB_2_2*rMpcU_H4_I2)+(rB_2_3*rMpcU_H4_I3)+(rB_2_4*rMpcU_H4_I4)+(rB_2_5*rMpcU_H4_I5)+(rB_2_6*rMpcU_H4_I6)+(rB_2_7*rMpcU_H4_I7)+(rB_2_8*rMpcU_H4_I8);
    rMpcX_H4_S3 := (rA_3_1*rMpcX_H3_S1)+(rA_3_2*rMpcX_H3_S2)+(rA_3_3*rMpcX_H3_S3)+(rA_3_4*rMpcX_H3_S4)+(rA_3_5*rMpcX_H3_S5)+(rA_3_6*rMpcX_H3_S6)+(rA_3_7*rMpcX_H3_S7)+(rA_3_8*rMpcX_H3_S8)+(rB_3_1*rMpcU_H4_I1)+(rB_3_2*rMpcU_H4_I2)+(rB_3_3*rMpcU_H4_I3)+(rB_3_4*rMpcU_H4_I4)+(rB_3_5*rMpcU_H4_I5)+(rB_3_6*rMpcU_H4_I6)+(rB_3_7*rMpcU_H4_I7)+(rB_3_8*rMpcU_H4_I8);
    rMpcX_H4_S4 := (rA_4_1*rMpcX_H3_S1)+(rA_4_2*rMpcX_H3_S2)+(rA_4_3*rMpcX_H3_S3)+(rA_4_4*rMpcX_H3_S4)+(rA_4_5*rMpcX_H3_S5)+(rA_4_6*rMpcX_H3_S6)+(rA_4_7*rMpcX_H3_S7)+(rA_4_8*rMpcX_H3_S8)+(rB_4_1*rMpcU_H4_I1)+(rB_4_2*rMpcU_H4_I2)+(rB_4_3*rMpcU_H4_I3)+(rB_4_4*rMpcU_H4_I4)+(rB_4_5*rMpcU_H4_I5)+(rB_4_6*rMpcU_H4_I6)+(rB_4_7*rMpcU_H4_I7)+(rB_4_8*rMpcU_H4_I8);
    rMpcX_H4_S5 := (rA_5_1*rMpcX_H3_S1)+(rA_5_2*rMpcX_H3_S2)+(rA_5_3*rMpcX_H3_S3)+(rA_5_4*rMpcX_H3_S4)+(rA_5_5*rMpcX_H3_S5)+(rA_5_6*rMpcX_H3_S6)+(rA_5_7*rMpcX_H3_S7)+(rA_5_8*rMpcX_H3_S8)+(rB_5_1*rMpcU_H4_I1)+(rB_5_2*rMpcU_H4_I2)+(rB_5_3*rMpcU_H4_I3)+(rB_5_4*rMpcU_H4_I4)+(rB_5_5*rMpcU_H4_I5)+(rB_5_6*rMpcU_H4_I6)+(rB_5_7*rMpcU_H4_I7)+(rB_5_8*rMpcU_H4_I8);
    rMpcX_H4_S6 := (rA_6_1*rMpcX_H3_S1)+(rA_6_2*rMpcX_H3_S2)+(rA_6_3*rMpcX_H3_S3)+(rA_6_4*rMpcX_H3_S4)+(rA_6_5*rMpcX_H3_S5)+(rA_6_6*rMpcX_H3_S6)+(rA_6_7*rMpcX_H3_S7)+(rA_6_8*rMpcX_H3_S8)+(rB_6_1*rMpcU_H4_I1)+(rB_6_2*rMpcU_H4_I2)+(rB_6_3*rMpcU_H4_I3)+(rB_6_4*rMpcU_H4_I4)+(rB_6_5*rMpcU_H4_I5)+(rB_6_6*rMpcU_H4_I6)+(rB_6_7*rMpcU_H4_I7)+(rB_6_8*rMpcU_H4_I8);
    rMpcX_H4_S7 := (rA_7_1*rMpcX_H3_S1)+(rA_7_2*rMpcX_H3_S2)+(rA_7_3*rMpcX_H3_S3)+(rA_7_4*rMpcX_H3_S4)+(rA_7_5*rMpcX_H3_S5)+(rA_7_6*rMpcX_H3_S6)+(rA_7_7*rMpcX_H3_S7)+(rA_7_8*rMpcX_H3_S8)+(rB_7_1*rMpcU_H4_I1)+(rB_7_2*rMpcU_H4_I2)+(rB_7_3*rMpcU_H4_I3)+(rB_7_4*rMpcU_H4_I4)+(rB_7_5*rMpcU_H4_I5)+(rB_7_6*rMpcU_H4_I6)+(rB_7_7*rMpcU_H4_I7)+(rB_7_8*rMpcU_H4_I8);
    rMpcX_H4_S8 := (rA_8_1*rMpcX_H3_S1)+(rA_8_2*rMpcX_H3_S2)+(rA_8_3*rMpcX_H3_S3)+(rA_8_4*rMpcX_H3_S4)+(rA_8_5*rMpcX_H3_S5)+(rA_8_6*rMpcX_H3_S6)+(rA_8_7*rMpcX_H3_S7)+(rA_8_8*rMpcX_H3_S8)+(rB_8_1*rMpcU_H4_I1)+(rB_8_2*rMpcU_H4_I2)+(rB_8_3*rMpcU_H4_I3)+(rB_8_4*rMpcU_H4_I4)+(rB_8_5*rMpcU_H4_I5)+(rB_8_6*rMpcU_H4_I6)+(rB_8_7*rMpcU_H4_I7)+(rB_8_8*rMpcU_H4_I8);
    (* Horizon Step k=5 propagation *)
    rMpcX_H5_S1 := (rA_1_1*rMpcX_H4_S1)+(rA_1_2*rMpcX_H4_S2)+(rA_1_3*rMpcX_H4_S3)+(rA_1_4*rMpcX_H4_S4)+(rA_1_5*rMpcX_H4_S5)+(rA_1_6*rMpcX_H4_S6)+(rA_1_7*rMpcX_H4_S7)+(rA_1_8*rMpcX_H4_S8)+(rB_1_1*rMpcU_H5_I1)+(rB_1_2*rMpcU_H5_I2)+(rB_1_3*rMpcU_H5_I3)+(rB_1_4*rMpcU_H5_I4)+(rB_1_5*rMpcU_H5_I5)+(rB_1_6*rMpcU_H5_I6)+(rB_1_7*rMpcU_H5_I7)+(rB_1_8*rMpcU_H5_I8);
    rMpcX_H5_S2 := (rA_2_1*rMpcX_H4_S1)+(rA_2_2*rMpcX_H4_S2)+(rA_2_3*rMpcX_H4_S3)+(rA_2_4*rMpcX_H4_S4)+(rA_2_5*rMpcX_H4_S5)+(rA_2_6*rMpcX_H4_S6)+(rA_2_7*rMpcX_H4_S7)+(rA_2_8*rMpcX_H4_S8)+(rB_2_1*rMpcU_H5_I1)+(rB_2_2*rMpcU_H5_I2)+(rB_2_3*rMpcU_H5_I3)+(rB_2_4*rMpcU_H5_I4)+(rB_2_5*rMpcU_H5_I5)+(rB_2_6*rMpcU_H5_I6)+(rB_2_7*rMpcU_H5_I7)+(rB_2_8*rMpcU_H5_I8);
    rMpcX_H5_S3 := (rA_3_1*rMpcX_H4_S1)+(rA_3_2*rMpcX_H4_S2)+(rA_3_3*rMpcX_H4_S3)+(rA_3_4*rMpcX_H4_S4)+(rA_3_5*rMpcX_H4_S5)+(rA_3_6*rMpcX_H4_S6)+(rA_3_7*rMpcX_H4_S7)+(rA_3_8*rMpcX_H4_S8)+(rB_3_1*rMpcU_H5_I1)+(rB_3_2*rMpcU_H5_I2)+(rB_3_3*rMpcU_H5_I3)+(rB_3_4*rMpcU_H5_I4)+(rB_3_5*rMpcU_H5_I5)+(rB_3_6*rMpcU_H5_I6)+(rB_3_7*rMpcU_H5_I7)+(rB_3_8*rMpcU_H5_I8);
    rMpcX_H5_S4 := (rA_4_1*rMpcX_H4_S1)+(rA_4_2*rMpcX_H4_S2)+(rA_4_3*rMpcX_H4_S3)+(rA_4_4*rMpcX_H4_S4)+(rA_4_5*rMpcX_H4_S5)+(rA_4_6*rMpcX_H4_S6)+(rA_4_7*rMpcX_H4_S7)+(rA_4_8*rMpcX_H4_S8)+(rB_4_1*rMpcU_H5_I1)+(rB_4_2*rMpcU_H5_I2)+(rB_4_3*rMpcU_H5_I3)+(rB_4_4*rMpcU_H5_I4)+(rB_4_5*rMpcU_H5_I5)+(rB_4_6*rMpcU_H5_I6)+(rB_4_7*rMpcU_H5_I7)+(rB_4_8*rMpcU_H5_I8);
    rMpcX_H5_S5 := (rA_5_1*rMpcX_H4_S1)+(rA_5_2*rMpcX_H4_S2)+(rA_5_3*rMpcX_H4_S3)+(rA_5_4*rMpcX_H4_S4)+(rA_5_5*rMpcX_H4_S5)+(rA_5_6*rMpcX_H4_S6)+(rA_5_7*rMpcX_H4_S7)+(rA_5_8*rMpcX_H4_S8)+(rB_5_1*rMpcU_H5_I1)+(rB_5_2*rMpcU_H5_I2)+(rB_5_3*rMpcU_H5_I3)+(rB_5_4*rMpcU_H5_I4)+(rB_5_5*rMpcU_H5_I5)+(rB_5_6*rMpcU_H5_I6)+(rB_5_7*rMpcU_H5_I7)+(rB_5_8*rMpcU_H5_I8);
    rMpcX_H5_S6 := (rA_6_1*rMpcX_H4_S1)+(rA_6_2*rMpcX_H4_S2)+(rA_6_3*rMpcX_H4_S3)+(rA_6_4*rMpcX_H4_S4)+(rA_6_5*rMpcX_H4_S5)+(rA_6_6*rMpcX_H4_S6)+(rA_6_7*rMpcX_H4_S7)+(rA_6_8*rMpcX_H4_S8)+(rB_6_1*rMpcU_H5_I1)+(rB_6_2*rMpcU_H5_I2)+(rB_6_3*rMpcU_H5_I3)+(rB_6_4*rMpcU_H5_I4)+(rB_6_5*rMpcU_H5_I5)+(rB_6_6*rMpcU_H5_I6)+(rB_6_7*rMpcU_H5_I7)+(rB_6_8*rMpcU_H5_I8);
    rMpcX_H5_S7 := (rA_7_1*rMpcX_H4_S1)+(rA_7_2*rMpcX_H4_S2)+(rA_7_3*rMpcX_H4_S3)+(rA_7_4*rMpcX_H4_S4)+(rA_7_5*rMpcX_H4_S5)+(rA_7_6*rMpcX_H4_S6)+(rA_7_7*rMpcX_H4_S7)+(rA_7_8*rMpcX_H4_S8)+(rB_7_1*rMpcU_H5_I1)+(rB_7_2*rMpcU_H5_I2)+(rB_7_3*rMpcU_H5_I3)+(rB_7_4*rMpcU_H5_I4)+(rB_7_5*rMpcU_H5_I5)+(rB_7_6*rMpcU_H5_I6)+(rB_7_7*rMpcU_H5_I7)+(rB_7_8*rMpcU_H5_I8);
    rMpcX_H5_S8 := (rA_8_1*rMpcX_H4_S1)+(rA_8_2*rMpcX_H4_S2)+(rA_8_3*rMpcX_H4_S3)+(rA_8_4*rMpcX_H4_S4)+(rA_8_5*rMpcX_H4_S5)+(rA_8_6*rMpcX_H4_S6)+(rA_8_7*rMpcX_H4_S7)+(rA_8_8*rMpcX_H4_S8)+(rB_8_1*rMpcU_H5_I1)+(rB_8_2*rMpcU_H5_I2)+(rB_8_3*rMpcU_H5_I3)+(rB_8_4*rMpcU_H5_I4)+(rB_8_5*rMpcU_H5_I5)+(rB_8_6*rMpcU_H5_I6)+(rB_8_7*rMpcU_H5_I7)+(rB_8_8*rMpcU_H5_I8);
    (* Horizon Step k=6 propagation *)
    rMpcX_H6_S1 := (rA_1_1*rMpcX_H5_S1)+(rA_1_2*rMpcX_H5_S2)+(rA_1_3*rMpcX_H5_S3)+(rA_1_4*rMpcX_H5_S4)+(rA_1_5*rMpcX_H5_S5)+(rA_1_6*rMpcX_H5_S6)+(rA_1_7*rMpcX_H5_S7)+(rA_1_8*rMpcX_H5_S8)+(rB_1_1*rMpcU_H6_I1)+(rB_1_2*rMpcU_H6_I2)+(rB_1_3*rMpcU_H6_I3)+(rB_1_4*rMpcU_H6_I4)+(rB_1_5*rMpcU_H6_I5)+(rB_1_6*rMpcU_H6_I6)+(rB_1_7*rMpcU_H6_I7)+(rB_1_8*rMpcU_H6_I8);
    rMpcX_H6_S2 := (rA_2_1*rMpcX_H5_S1)+(rA_2_2*rMpcX_H5_S2)+(rA_2_3*rMpcX_H5_S3)+(rA_2_4*rMpcX_H5_S4)+(rA_2_5*rMpcX_H5_S5)+(rA_2_6*rMpcX_H5_S6)+(rA_2_7*rMpcX_H5_S7)+(rA_2_8*rMpcX_H5_S8)+(rB_2_1*rMpcU_H6_I1)+(rB_2_2*rMpcU_H6_I2)+(rB_2_3*rMpcU_H6_I3)+(rB_2_4*rMpcU_H6_I4)+(rB_2_5*rMpcU_H6_I5)+(rB_2_6*rMpcU_H6_I6)+(rB_2_7*rMpcU_H6_I7)+(rB_2_8*rMpcU_H6_I8);
    rMpcX_H6_S3 := (rA_3_1*rMpcX_H5_S1)+(rA_3_2*rMpcX_H5_S2)+(rA_3_3*rMpcX_H5_S3)+(rA_3_4*rMpcX_H5_S4)+(rA_3_5*rMpcX_H5_S5)+(rA_3_6*rMpcX_H5_S6)+(rA_3_7*rMpcX_H5_S7)+(rA_3_8*rMpcX_H5_S8)+(rB_3_1*rMpcU_H6_I1)+(rB_3_2*rMpcU_H6_I2)+(rB_3_3*rMpcU_H6_I3)+(rB_3_4*rMpcU_H6_I4)+(rB_3_5*rMpcU_H6_I5)+(rB_3_6*rMpcU_H6_I6)+(rB_3_7*rMpcU_H6_I7)+(rB_3_8*rMpcU_H6_I8);
    rMpcX_H6_S4 := (rA_4_1*rMpcX_H5_S1)+(rA_4_2*rMpcX_H5_S2)+(rA_4_3*rMpcX_H5_S3)+(rA_4_4*rMpcX_H5_S4)+(rA_4_5*rMpcX_H5_S5)+(rA_4_6*rMpcX_H5_S6)+(rA_4_7*rMpcX_H5_S7)+(rA_4_8*rMpcX_H5_S8)+(rB_4_1*rMpcU_H6_I1)+(rB_4_2*rMpcU_H6_I2)+(rB_4_3*rMpcU_H6_I3)+(rB_4_4*rMpcU_H6_I4)+(rB_4_5*rMpcU_H6_I5)+(rB_4_6*rMpcU_H6_I6)+(rB_4_7*rMpcU_H6_I7)+(rB_4_8*rMpcU_H6_I8);
    rMpcX_H6_S5 := (rA_5_1*rMpcX_H5_S1)+(rA_5_2*rMpcX_H5_S2)+(rA_5_3*rMpcX_H5_S3)+(rA_5_4*rMpcX_H5_S4)+(rA_5_5*rMpcX_H5_S5)+(rA_5_6*rMpcX_H5_S6)+(rA_5_7*rMpcX_H5_S7)+(rA_5_8*rMpcX_H5_S8)+(rB_5_1*rMpcU_H6_I1)+(rB_5_2*rMpcU_H6_I2)+(rB_5_3*rMpcU_H6_I3)+(rB_5_4*rMpcU_H6_I4)+(rB_5_5*rMpcU_H6_I5)+(rB_5_6*rMpcU_H6_I6)+(rB_5_7*rMpcU_H6_I7)+(rB_5_8*rMpcU_H6_I8);
    rMpcX_H6_S6 := (rA_6_1*rMpcX_H5_S1)+(rA_6_2*rMpcX_H5_S2)+(rA_6_3*rMpcX_H5_S3)+(rA_6_4*rMpcX_H5_S4)+(rA_6_5*rMpcX_H5_S5)+(rA_6_6*rMpcX_H5_S6)+(rA_6_7*rMpcX_H5_S7)+(rA_6_8*rMpcX_H5_S8)+(rB_6_1*rMpcU_H6_I1)+(rB_6_2*rMpcU_H6_I2)+(rB_6_3*rMpcU_H6_I3)+(rB_6_4*rMpcU_H6_I4)+(rB_6_5*rMpcU_H6_I5)+(rB_6_6*rMpcU_H6_I6)+(rB_6_7*rMpcU_H6_I7)+(rB_6_8*rMpcU_H6_I8);
    rMpcX_H6_S7 := (rA_7_1*rMpcX_H5_S1)+(rA_7_2*rMpcX_H5_S2)+(rA_7_3*rMpcX_H5_S3)+(rA_7_4*rMpcX_H5_S4)+(rA_7_5*rMpcX_H5_S5)+(rA_7_6*rMpcX_H5_S6)+(rA_7_7*rMpcX_H5_S7)+(rA_7_8*rMpcX_H5_S8)+(rB_7_1*rMpcU_H6_I1)+(rB_7_2*rMpcU_H6_I2)+(rB_7_3*rMpcU_H6_I3)+(rB_7_4*rMpcU_H6_I4)+(rB_7_5*rMpcU_H6_I5)+(rB_7_6*rMpcU_H6_I6)+(rB_7_7*rMpcU_H6_I7)+(rB_7_8*rMpcU_H6_I8);
    rMpcX_H6_S8 := (rA_8_1*rMpcX_H5_S1)+(rA_8_2*rMpcX_H5_S2)+(rA_8_3*rMpcX_H5_S3)+(rA_8_4*rMpcX_H5_S4)+(rA_8_5*rMpcX_H5_S5)+(rA_8_6*rMpcX_H5_S6)+(rA_8_7*rMpcX_H5_S7)+(rA_8_8*rMpcX_H5_S8)+(rB_8_1*rMpcU_H6_I1)+(rB_8_2*rMpcU_H6_I2)+(rB_8_3*rMpcU_H6_I3)+(rB_8_4*rMpcU_H6_I4)+(rB_8_5*rMpcU_H6_I5)+(rB_8_6*rMpcU_H6_I6)+(rB_8_7*rMpcU_H6_I7)+(rB_8_8*rMpcU_H6_I8);
    (* Horizon Step k=7 propagation *)
    rMpcX_H7_S1 := (rA_1_1*rMpcX_H6_S1)+(rA_1_2*rMpcX_H6_S2)+(rA_1_3*rMpcX_H6_S3)+(rA_1_4*rMpcX_H6_S4)+(rA_1_5*rMpcX_H6_S5)+(rA_1_6*rMpcX_H6_S6)+(rA_1_7*rMpcX_H6_S7)+(rA_1_8*rMpcX_H6_S8)+(rB_1_1*rMpcU_H7_I1)+(rB_1_2*rMpcU_H7_I2)+(rB_1_3*rMpcU_H7_I3)+(rB_1_4*rMpcU_H7_I4)+(rB_1_5*rMpcU_H7_I5)+(rB_1_6*rMpcU_H7_I6)+(rB_1_7*rMpcU_H7_I7)+(rB_1_8*rMpcU_H7_I8);
    rMpcX_H7_S2 := (rA_2_1*rMpcX_H6_S1)+(rA_2_2*rMpcX_H6_S2)+(rA_2_3*rMpcX_H6_S3)+(rA_2_4*rMpcX_H6_S4)+(rA_2_5*rMpcX_H6_S5)+(rA_2_6*rMpcX_H6_S6)+(rA_2_7*rMpcX_H6_S7)+(rA_2_8*rMpcX_H6_S8)+(rB_2_1*rMpcU_H7_I1)+(rB_2_2*rMpcU_H7_I2)+(rB_2_3*rMpcU_H7_I3)+(rB_2_4*rMpcU_H7_I4)+(rB_2_5*rMpcU_H7_I5)+(rB_2_6*rMpcU_H7_I6)+(rB_2_7*rMpcU_H7_I7)+(rB_2_8*rMpcU_H7_I8);
    rMpcX_H7_S3 := (rA_3_1*rMpcX_H6_S1)+(rA_3_2*rMpcX_H6_S2)+(rA_3_3*rMpcX_H6_S3)+(rA_3_4*rMpcX_H6_S4)+(rA_3_5*rMpcX_H6_S5)+(rA_3_6*rMpcX_H6_S6)+(rA_3_7*rMpcX_H6_S7)+(rA_3_8*rMpcX_H6_S8)+(rB_3_1*rMpcU_H7_I1)+(rB_3_2*rMpcU_H7_I2)+(rB_3_3*rMpcU_H7_I3)+(rB_3_4*rMpcU_H7_I4)+(rB_3_5*rMpcU_H7_I5)+(rB_3_6*rMpcU_H7_I6)+(rB_3_7*rMpcU_H7_I7)+(rB_3_8*rMpcU_H7_I8);
    rMpcX_H7_S4 := (rA_4_1*rMpcX_H6_S1)+(rA_4_2*rMpcX_H6_S2)+(rA_4_3*rMpcX_H6_S3)+(rA_4_4*rMpcX_H6_S4)+(rA_4_5*rMpcX_H6_S5)+(rA_4_6*rMpcX_H6_S6)+(rA_4_7*rMpcX_H6_S7)+(rA_4_8*rMpcX_H6_S8)+(rB_4_1*rMpcU_H7_I1)+(rB_4_2*rMpcU_H7_I2)+(rB_4_3*rMpcU_H7_I3)+(rB_4_4*rMpcU_H7_I4)+(rB_4_5*rMpcU_H7_I5)+(rB_4_6*rMpcU_H7_I6)+(rB_4_7*rMpcU_H7_I7)+(rB_4_8*rMpcU_H7_I8);
    rMpcX_H7_S5 := (rA_5_1*rMpcX_H6_S1)+(rA_5_2*rMpcX_H6_S2)+(rA_5_3*rMpcX_H6_S3)+(rA_5_4*rMpcX_H6_S4)+(rA_5_5*rMpcX_H6_S5)+(rA_5_6*rMpcX_H6_S6)+(rA_5_7*rMpcX_H6_S7)+(rA_5_8*rMpcX_H6_S8)+(rB_5_1*rMpcU_H7_I1)+(rB_5_2*rMpcU_H7_I2)+(rB_5_3*rMpcU_H7_I3)+(rB_5_4*rMpcU_H7_I4)+(rB_5_5*rMpcU_H7_I5)+(rB_5_6*rMpcU_H7_I6)+(rB_5_7*rMpcU_H7_I7)+(rB_5_8*rMpcU_H7_I8);
    rMpcX_H7_S6 := (rA_6_1*rMpcX_H6_S1)+(rA_6_2*rMpcX_H6_S2)+(rA_6_3*rMpcX_H6_S3)+(rA_6_4*rMpcX_H6_S4)+(rA_6_5*rMpcX_H6_S5)+(rA_6_6*rMpcX_H6_S6)+(rA_6_7*rMpcX_H6_S7)+(rA_6_8*rMpcX_H6_S8)+(rB_6_1*rMpcU_H7_I1)+(rB_6_2*rMpcU_H7_I2)+(rB_6_3*rMpcU_H7_I3)+(rB_6_4*rMpcU_H7_I4)+(rB_6_5*rMpcU_H7_I5)+(rB_6_6*rMpcU_H7_I6)+(rB_6_7*rMpcU_H7_I7)+(rB_6_8*rMpcU_H7_I8);
    rMpcX_H7_S7 := (rA_7_1*rMpcX_H6_S1)+(rA_7_2*rMpcX_H6_S2)+(rA_7_3*rMpcX_H6_S3)+(rA_7_4*rMpcX_H6_S4)+(rA_7_5*rMpcX_H6_S5)+(rA_7_6*rMpcX_H6_S6)+(rA_7_7*rMpcX_H6_S7)+(rA_7_8*rMpcX_H6_S8)+(rB_7_1*rMpcU_H7_I1)+(rB_7_2*rMpcU_H7_I2)+(rB_7_3*rMpcU_H7_I3)+(rB_7_4*rMpcU_H7_I4)+(rB_7_5*rMpcU_H7_I5)+(rB_7_6*rMpcU_H7_I6)+(rB_7_7*rMpcU_H7_I7)+(rB_7_8*rMpcU_H7_I8);
    rMpcX_H7_S8 := (rA_8_1*rMpcX_H6_S1)+(rA_8_2*rMpcX_H6_S2)+(rA_8_3*rMpcX_H6_S3)+(rA_8_4*rMpcX_H6_S4)+(rA_8_5*rMpcX_H6_S5)+(rA_8_6*rMpcX_H6_S6)+(rA_8_7*rMpcX_H6_S7)+(rA_8_8*rMpcX_H6_S8)+(rB_8_1*rMpcU_H7_I1)+(rB_8_2*rMpcU_H7_I2)+(rB_8_3*rMpcU_H7_I3)+(rB_8_4*rMpcU_H7_I4)+(rB_8_5*rMpcU_H7_I5)+(rB_8_6*rMpcU_H7_I6)+(rB_8_7*rMpcU_H7_I7)+(rB_8_8*rMpcU_H7_I8);
    (* Horizon Step k=8 propagation *)
    rMpcX_H8_S1 := (rA_1_1*rMpcX_H7_S1)+(rA_1_2*rMpcX_H7_S2)+(rA_1_3*rMpcX_H7_S3)+(rA_1_4*rMpcX_H7_S4)+(rA_1_5*rMpcX_H7_S5)+(rA_1_6*rMpcX_H7_S6)+(rA_1_7*rMpcX_H7_S7)+(rA_1_8*rMpcX_H7_S8)+(rB_1_1*rMpcU_H8_I1)+(rB_1_2*rMpcU_H8_I2)+(rB_1_3*rMpcU_H8_I3)+(rB_1_4*rMpcU_H8_I4)+(rB_1_5*rMpcU_H8_I5)+(rB_1_6*rMpcU_H8_I6)+(rB_1_7*rMpcU_H8_I7)+(rB_1_8*rMpcU_H8_I8);
    rMpcX_H8_S2 := (rA_2_1*rMpcX_H7_S1)+(rA_2_2*rMpcX_H7_S2)+(rA_2_3*rMpcX_H7_S3)+(rA_2_4*rMpcX_H7_S4)+(rA_2_5*rMpcX_H7_S5)+(rA_2_6*rMpcX_H7_S6)+(rA_2_7*rMpcX_H7_S7)+(rA_2_8*rMpcX_H7_S8)+(rB_2_1*rMpcU_H8_I1)+(rB_2_2*rMpcU_H8_I2)+(rB_2_3*rMpcU_H8_I3)+(rB_2_4*rMpcU_H8_I4)+(rB_2_5*rMpcU_H8_I5)+(rB_2_6*rMpcU_H8_I6)+(rB_2_7*rMpcU_H8_I7)+(rB_2_8*rMpcU_H8_I8);
    rMpcX_H8_S3 := (rA_3_1*rMpcX_H7_S1)+(rA_3_2*rMpcX_H7_S2)+(rA_3_3*rMpcX_H7_S3)+(rA_3_4*rMpcX_H7_S4)+(rA_3_5*rMpcX_H7_S5)+(rA_3_6*rMpcX_H7_S6)+(rA_3_7*rMpcX_H7_S7)+(rA_3_8*rMpcX_H7_S8)+(rB_3_1*rMpcU_H8_I1)+(rB_3_2*rMpcU_H8_I2)+(rB_3_3*rMpcU_H8_I3)+(rB_3_4*rMpcU_H8_I4)+(rB_3_5*rMpcU_H8_I5)+(rB_3_6*rMpcU_H8_I6)+(rB_3_7*rMpcU_H8_I7)+(rB_3_8*rMpcU_H8_I8);
    rMpcX_H8_S4 := (rA_4_1*rMpcX_H7_S1)+(rA_4_2*rMpcX_H7_S2)+(rA_4_3*rMpcX_H7_S3)+(rA_4_4*rMpcX_H7_S4)+(rA_4_5*rMpcX_H7_S5)+(rA_4_6*rMpcX_H7_S6)+(rA_4_7*rMpcX_H7_S7)+(rA_4_8*rMpcX_H7_S8)+(rB_4_1*rMpcU_H8_I1)+(rB_4_2*rMpcU_H8_I2)+(rB_4_3*rMpcU_H8_I3)+(rB_4_4*rMpcU_H8_I4)+(rB_4_5*rMpcU_H8_I5)+(rB_4_6*rMpcU_H8_I6)+(rB_4_7*rMpcU_H8_I7)+(rB_4_8*rMpcU_H8_I8);
    rMpcX_H8_S5 := (rA_5_1*rMpcX_H7_S1)+(rA_5_2*rMpcX_H7_S2)+(rA_5_3*rMpcX_H7_S3)+(rA_5_4*rMpcX_H7_S4)+(rA_5_5*rMpcX_H7_S5)+(rA_5_6*rMpcX_H7_S6)+(rA_5_7*rMpcX_H7_S7)+(rA_5_8*rMpcX_H7_S8)+(rB_5_1*rMpcU_H8_I1)+(rB_5_2*rMpcU_H8_I2)+(rB_5_3*rMpcU_H8_I3)+(rB_5_4*rMpcU_H8_I4)+(rB_5_5*rMpcU_H8_I5)+(rB_5_6*rMpcU_H8_I6)+(rB_5_7*rMpcU_H8_I7)+(rB_5_8*rMpcU_H8_I8);
    rMpcX_H8_S6 := (rA_6_1*rMpcX_H7_S1)+(rA_6_2*rMpcX_H7_S2)+(rA_6_3*rMpcX_H7_S3)+(rA_6_4*rMpcX_H7_S4)+(rA_6_5*rMpcX_H7_S5)+(rA_6_6*rMpcX_H7_S6)+(rA_6_7*rMpcX_H7_S7)+(rA_6_8*rMpcX_H7_S8)+(rB_6_1*rMpcU_H8_I1)+(rB_6_2*rMpcU_H8_I2)+(rB_6_3*rMpcU_H8_I3)+(rB_6_4*rMpcU_H8_I4)+(rB_6_5*rMpcU_H8_I5)+(rB_6_6*rMpcU_H8_I6)+(rB_6_7*rMpcU_H8_I7)+(rB_6_8*rMpcU_H8_I8);
    rMpcX_H8_S7 := (rA_7_1*rMpcX_H7_S1)+(rA_7_2*rMpcX_H7_S2)+(rA_7_3*rMpcX_H7_S3)+(rA_7_4*rMpcX_H7_S4)+(rA_7_5*rMpcX_H7_S5)+(rA_7_6*rMpcX_H7_S6)+(rA_7_7*rMpcX_H7_S7)+(rA_7_8*rMpcX_H7_S8)+(rB_7_1*rMpcU_H8_I1)+(rB_7_2*rMpcU_H8_I2)+(rB_7_3*rMpcU_H8_I3)+(rB_7_4*rMpcU_H8_I4)+(rB_7_5*rMpcU_H8_I5)+(rB_7_6*rMpcU_H8_I6)+(rB_7_7*rMpcU_H8_I7)+(rB_7_8*rMpcU_H8_I8);
    rMpcX_H8_S8 := (rA_8_1*rMpcX_H7_S1)+(rA_8_2*rMpcX_H7_S2)+(rA_8_3*rMpcX_H7_S3)+(rA_8_4*rMpcX_H7_S4)+(rA_8_5*rMpcX_H7_S5)+(rA_8_6*rMpcX_H7_S6)+(rA_8_7*rMpcX_H7_S7)+(rA_8_8*rMpcX_H7_S8)+(rB_8_1*rMpcU_H8_I1)+(rB_8_2*rMpcU_H8_I2)+(rB_8_3*rMpcU_H8_I3)+(rB_8_4*rMpcU_H8_I4)+(rB_8_5*rMpcU_H8_I5)+(rB_8_6*rMpcU_H8_I6)+(rB_8_7*rMpcU_H8_I7)+(rB_8_8*rMpcU_H8_I8);
    (* Unrolled Sensitivity Gradient dJ/du and Projected Gradient Step for Horizon Steps k=1..8 *)
    rMpcGrad_H1_I1 := 2.0*((rR_Diag_1*rMpcU_H1_I1)+(rQ_Diag_1*rMpcX_H1_S1*rB_1_1)+(rQ_Diag_2*rMpcX_H1_S2*rB_2_1)+(rQ_Diag_3*rMpcX_H1_S3*rB_3_1)+(rQ_Diag_4*rMpcX_H1_S4*rB_4_1)+(rQ_Diag_5*rMpcX_H1_S5*rB_5_1)+(rQ_Diag_6*rMpcX_H1_S6*rB_6_1)+(rQ_Diag_7*rMpcX_H1_S7*rB_7_1)+(rQ_Diag_8*rMpcX_H1_S8*rB_8_1));
    rMpcU_H1_I1 := rMpcU_H1_I1-(rMpcStepAlpha*rMpcGrad_H1_I1);
    rMpcGrad_H1_I2 := 2.0*((rR_Diag_2*rMpcU_H1_I2)+(rQ_Diag_1*rMpcX_H1_S1*rB_1_2)+(rQ_Diag_2*rMpcX_H1_S2*rB_2_2)+(rQ_Diag_3*rMpcX_H1_S3*rB_3_2)+(rQ_Diag_4*rMpcX_H1_S4*rB_4_2)+(rQ_Diag_5*rMpcX_H1_S5*rB_5_2)+(rQ_Diag_6*rMpcX_H1_S6*rB_6_2)+(rQ_Diag_7*rMpcX_H1_S7*rB_7_2)+(rQ_Diag_8*rMpcX_H1_S8*rB_8_2));
    rMpcU_H1_I2 := rMpcU_H1_I2-(rMpcStepAlpha*rMpcGrad_H1_I2);
    rMpcGrad_H1_I3 := 2.0*((rR_Diag_3*rMpcU_H1_I3)+(rQ_Diag_1*rMpcX_H1_S1*rB_1_3)+(rQ_Diag_2*rMpcX_H1_S2*rB_2_3)+(rQ_Diag_3*rMpcX_H1_S3*rB_3_3)+(rQ_Diag_4*rMpcX_H1_S4*rB_4_3)+(rQ_Diag_5*rMpcX_H1_S5*rB_5_3)+(rQ_Diag_6*rMpcX_H1_S6*rB_6_3)+(rQ_Diag_7*rMpcX_H1_S7*rB_7_3)+(rQ_Diag_8*rMpcX_H1_S8*rB_8_3));
    rMpcU_H1_I3 := rMpcU_H1_I3-(rMpcStepAlpha*rMpcGrad_H1_I3);
    rMpcGrad_H1_I4 := 2.0*((rR_Diag_4*rMpcU_H1_I4)+(rQ_Diag_1*rMpcX_H1_S1*rB_1_4)+(rQ_Diag_2*rMpcX_H1_S2*rB_2_4)+(rQ_Diag_3*rMpcX_H1_S3*rB_3_4)+(rQ_Diag_4*rMpcX_H1_S4*rB_4_4)+(rQ_Diag_5*rMpcX_H1_S5*rB_5_4)+(rQ_Diag_6*rMpcX_H1_S6*rB_6_4)+(rQ_Diag_7*rMpcX_H1_S7*rB_7_4)+(rQ_Diag_8*rMpcX_H1_S8*rB_8_4));
    rMpcU_H1_I4 := rMpcU_H1_I4-(rMpcStepAlpha*rMpcGrad_H1_I4);
    rMpcGrad_H1_I5 := 2.0*((rR_Diag_5*rMpcU_H1_I5)+(rQ_Diag_1*rMpcX_H1_S1*rB_1_5)+(rQ_Diag_2*rMpcX_H1_S2*rB_2_5)+(rQ_Diag_3*rMpcX_H1_S3*rB_3_5)+(rQ_Diag_4*rMpcX_H1_S4*rB_4_5)+(rQ_Diag_5*rMpcX_H1_S5*rB_5_5)+(rQ_Diag_6*rMpcX_H1_S6*rB_6_5)+(rQ_Diag_7*rMpcX_H1_S7*rB_7_5)+(rQ_Diag_8*rMpcX_H1_S8*rB_8_5));
    rMpcU_H1_I5 := rMpcU_H1_I5-(rMpcStepAlpha*rMpcGrad_H1_I5);
    rMpcGrad_H1_I6 := 2.0*((rR_Diag_6*rMpcU_H1_I6)+(rQ_Diag_1*rMpcX_H1_S1*rB_1_6)+(rQ_Diag_2*rMpcX_H1_S2*rB_2_6)+(rQ_Diag_3*rMpcX_H1_S3*rB_3_6)+(rQ_Diag_4*rMpcX_H1_S4*rB_4_6)+(rQ_Diag_5*rMpcX_H1_S5*rB_5_6)+(rQ_Diag_6*rMpcX_H1_S6*rB_6_6)+(rQ_Diag_7*rMpcX_H1_S7*rB_7_6)+(rQ_Diag_8*rMpcX_H1_S8*rB_8_6));
    rMpcU_H1_I6 := rMpcU_H1_I6-(rMpcStepAlpha*rMpcGrad_H1_I6);
    rMpcGrad_H1_I7 := 2.0*((rR_Diag_7*rMpcU_H1_I7)+(rQ_Diag_1*rMpcX_H1_S1*rB_1_7)+(rQ_Diag_2*rMpcX_H1_S2*rB_2_7)+(rQ_Diag_3*rMpcX_H1_S3*rB_3_7)+(rQ_Diag_4*rMpcX_H1_S4*rB_4_7)+(rQ_Diag_5*rMpcX_H1_S5*rB_5_7)+(rQ_Diag_6*rMpcX_H1_S6*rB_6_7)+(rQ_Diag_7*rMpcX_H1_S7*rB_7_7)+(rQ_Diag_8*rMpcX_H1_S8*rB_8_7));
    rMpcU_H1_I7 := rMpcU_H1_I7-(rMpcStepAlpha*rMpcGrad_H1_I7);
    rMpcGrad_H1_I8 := 2.0*((rR_Diag_8*rMpcU_H1_I8)+(rQ_Diag_1*rMpcX_H1_S1*rB_1_8)+(rQ_Diag_2*rMpcX_H1_S2*rB_2_8)+(rQ_Diag_3*rMpcX_H1_S3*rB_3_8)+(rQ_Diag_4*rMpcX_H1_S4*rB_4_8)+(rQ_Diag_5*rMpcX_H1_S5*rB_5_8)+(rQ_Diag_6*rMpcX_H1_S6*rB_6_8)+(rQ_Diag_7*rMpcX_H1_S7*rB_7_8)+(rQ_Diag_8*rMpcX_H1_S8*rB_8_8));
    rMpcU_H1_I8 := rMpcU_H1_I8-(rMpcStepAlpha*rMpcGrad_H1_I8);
    rMpcGrad_H2_I1 := 2.0*((rR_Diag_1*rMpcU_H2_I1)+(rQ_Diag_1*rMpcX_H2_S1*rB_1_1)+(rQ_Diag_2*rMpcX_H2_S2*rB_2_1)+(rQ_Diag_3*rMpcX_H2_S3*rB_3_1)+(rQ_Diag_4*rMpcX_H2_S4*rB_4_1)+(rQ_Diag_5*rMpcX_H2_S5*rB_5_1)+(rQ_Diag_6*rMpcX_H2_S6*rB_6_1)+(rQ_Diag_7*rMpcX_H2_S7*rB_7_1)+(rQ_Diag_8*rMpcX_H2_S8*rB_8_1));
    rMpcU_H2_I1 := rMpcU_H2_I1-(rMpcStepAlpha*rMpcGrad_H2_I1);
    rMpcGrad_H2_I2 := 2.0*((rR_Diag_2*rMpcU_H2_I2)+(rQ_Diag_1*rMpcX_H2_S1*rB_1_2)+(rQ_Diag_2*rMpcX_H2_S2*rB_2_2)+(rQ_Diag_3*rMpcX_H2_S3*rB_3_2)+(rQ_Diag_4*rMpcX_H2_S4*rB_4_2)+(rQ_Diag_5*rMpcX_H2_S5*rB_5_2)+(rQ_Diag_6*rMpcX_H2_S6*rB_6_2)+(rQ_Diag_7*rMpcX_H2_S7*rB_7_2)+(rQ_Diag_8*rMpcX_H2_S8*rB_8_2));
    rMpcU_H2_I2 := rMpcU_H2_I2-(rMpcStepAlpha*rMpcGrad_H2_I2);
    rMpcGrad_H2_I3 := 2.0*((rR_Diag_3*rMpcU_H2_I3)+(rQ_Diag_1*rMpcX_H2_S1*rB_1_3)+(rQ_Diag_2*rMpcX_H2_S2*rB_2_3)+(rQ_Diag_3*rMpcX_H2_S3*rB_3_3)+(rQ_Diag_4*rMpcX_H2_S4*rB_4_3)+(rQ_Diag_5*rMpcX_H2_S5*rB_5_3)+(rQ_Diag_6*rMpcX_H2_S6*rB_6_3)+(rQ_Diag_7*rMpcX_H2_S7*rB_7_3)+(rQ_Diag_8*rMpcX_H2_S8*rB_8_3));
    rMpcU_H2_I3 := rMpcU_H2_I3-(rMpcStepAlpha*rMpcGrad_H2_I3);
    rMpcGrad_H2_I4 := 2.0*((rR_Diag_4*rMpcU_H2_I4)+(rQ_Diag_1*rMpcX_H2_S1*rB_1_4)+(rQ_Diag_2*rMpcX_H2_S2*rB_2_4)+(rQ_Diag_3*rMpcX_H2_S3*rB_3_4)+(rQ_Diag_4*rMpcX_H2_S4*rB_4_4)+(rQ_Diag_5*rMpcX_H2_S5*rB_5_4)+(rQ_Diag_6*rMpcX_H2_S6*rB_6_4)+(rQ_Diag_7*rMpcX_H2_S7*rB_7_4)+(rQ_Diag_8*rMpcX_H2_S8*rB_8_4));
    rMpcU_H2_I4 := rMpcU_H2_I4-(rMpcStepAlpha*rMpcGrad_H2_I4);
    rMpcGrad_H2_I5 := 2.0*((rR_Diag_5*rMpcU_H2_I5)+(rQ_Diag_1*rMpcX_H2_S1*rB_1_5)+(rQ_Diag_2*rMpcX_H2_S2*rB_2_5)+(rQ_Diag_3*rMpcX_H2_S3*rB_3_5)+(rQ_Diag_4*rMpcX_H2_S4*rB_4_5)+(rQ_Diag_5*rMpcX_H2_S5*rB_5_5)+(rQ_Diag_6*rMpcX_H2_S6*rB_6_5)+(rQ_Diag_7*rMpcX_H2_S7*rB_7_5)+(rQ_Diag_8*rMpcX_H2_S8*rB_8_5));
    rMpcU_H2_I5 := rMpcU_H2_I5-(rMpcStepAlpha*rMpcGrad_H2_I5);
    rMpcGrad_H2_I6 := 2.0*((rR_Diag_6*rMpcU_H2_I6)+(rQ_Diag_1*rMpcX_H2_S1*rB_1_6)+(rQ_Diag_2*rMpcX_H2_S2*rB_2_6)+(rQ_Diag_3*rMpcX_H2_S3*rB_3_6)+(rQ_Diag_4*rMpcX_H2_S4*rB_4_6)+(rQ_Diag_5*rMpcX_H2_S5*rB_5_6)+(rQ_Diag_6*rMpcX_H2_S6*rB_6_6)+(rQ_Diag_7*rMpcX_H2_S7*rB_7_6)+(rQ_Diag_8*rMpcX_H2_S8*rB_8_6));
    rMpcU_H2_I6 := rMpcU_H2_I6-(rMpcStepAlpha*rMpcGrad_H2_I6);
    rMpcGrad_H2_I7 := 2.0*((rR_Diag_7*rMpcU_H2_I7)+(rQ_Diag_1*rMpcX_H2_S1*rB_1_7)+(rQ_Diag_2*rMpcX_H2_S2*rB_2_7)+(rQ_Diag_3*rMpcX_H2_S3*rB_3_7)+(rQ_Diag_4*rMpcX_H2_S4*rB_4_7)+(rQ_Diag_5*rMpcX_H2_S5*rB_5_7)+(rQ_Diag_6*rMpcX_H2_S6*rB_6_7)+(rQ_Diag_7*rMpcX_H2_S7*rB_7_7)+(rQ_Diag_8*rMpcX_H2_S8*rB_8_7));
    rMpcU_H2_I7 := rMpcU_H2_I7-(rMpcStepAlpha*rMpcGrad_H2_I7);
    rMpcGrad_H2_I8 := 2.0*((rR_Diag_8*rMpcU_H2_I8)+(rQ_Diag_1*rMpcX_H2_S1*rB_1_8)+(rQ_Diag_2*rMpcX_H2_S2*rB_2_8)+(rQ_Diag_3*rMpcX_H2_S3*rB_3_8)+(rQ_Diag_4*rMpcX_H2_S4*rB_4_8)+(rQ_Diag_5*rMpcX_H2_S5*rB_5_8)+(rQ_Diag_6*rMpcX_H2_S6*rB_6_8)+(rQ_Diag_7*rMpcX_H2_S7*rB_7_8)+(rQ_Diag_8*rMpcX_H2_S8*rB_8_8));
    rMpcU_H2_I8 := rMpcU_H2_I8-(rMpcStepAlpha*rMpcGrad_H2_I8);
    rMpcGrad_H3_I1 := 2.0*((rR_Diag_1*rMpcU_H3_I1)+(rQ_Diag_1*rMpcX_H3_S1*rB_1_1)+(rQ_Diag_2*rMpcX_H3_S2*rB_2_1)+(rQ_Diag_3*rMpcX_H3_S3*rB_3_1)+(rQ_Diag_4*rMpcX_H3_S4*rB_4_1)+(rQ_Diag_5*rMpcX_H3_S5*rB_5_1)+(rQ_Diag_6*rMpcX_H3_S6*rB_6_1)+(rQ_Diag_7*rMpcX_H3_S7*rB_7_1)+(rQ_Diag_8*rMpcX_H3_S8*rB_8_1));
    rMpcU_H3_I1 := rMpcU_H3_I1-(rMpcStepAlpha*rMpcGrad_H3_I1);
    rMpcGrad_H3_I2 := 2.0*((rR_Diag_2*rMpcU_H3_I2)+(rQ_Diag_1*rMpcX_H3_S1*rB_1_2)+(rQ_Diag_2*rMpcX_H3_S2*rB_2_2)+(rQ_Diag_3*rMpcX_H3_S3*rB_3_2)+(rQ_Diag_4*rMpcX_H3_S4*rB_4_2)+(rQ_Diag_5*rMpcX_H3_S5*rB_5_2)+(rQ_Diag_6*rMpcX_H3_S6*rB_6_2)+(rQ_Diag_7*rMpcX_H3_S7*rB_7_2)+(rQ_Diag_8*rMpcX_H3_S8*rB_8_2));
    rMpcU_H3_I2 := rMpcU_H3_I2-(rMpcStepAlpha*rMpcGrad_H3_I2);
    rMpcGrad_H3_I3 := 2.0*((rR_Diag_3*rMpcU_H3_I3)+(rQ_Diag_1*rMpcX_H3_S1*rB_1_3)+(rQ_Diag_2*rMpcX_H3_S2*rB_2_3)+(rQ_Diag_3*rMpcX_H3_S3*rB_3_3)+(rQ_Diag_4*rMpcX_H3_S4*rB_4_3)+(rQ_Diag_5*rMpcX_H3_S5*rB_5_3)+(rQ_Diag_6*rMpcX_H3_S6*rB_6_3)+(rQ_Diag_7*rMpcX_H3_S7*rB_7_3)+(rQ_Diag_8*rMpcX_H3_S8*rB_8_3));
    rMpcU_H3_I3 := rMpcU_H3_I3-(rMpcStepAlpha*rMpcGrad_H3_I3);
    rMpcGrad_H3_I4 := 2.0*((rR_Diag_4*rMpcU_H3_I4)+(rQ_Diag_1*rMpcX_H3_S1*rB_1_4)+(rQ_Diag_2*rMpcX_H3_S2*rB_2_4)+(rQ_Diag_3*rMpcX_H3_S3*rB_3_4)+(rQ_Diag_4*rMpcX_H3_S4*rB_4_4)+(rQ_Diag_5*rMpcX_H3_S5*rB_5_4)+(rQ_Diag_6*rMpcX_H3_S6*rB_6_4)+(rQ_Diag_7*rMpcX_H3_S7*rB_7_4)+(rQ_Diag_8*rMpcX_H3_S8*rB_8_4));
    rMpcU_H3_I4 := rMpcU_H3_I4-(rMpcStepAlpha*rMpcGrad_H3_I4);
    rMpcGrad_H3_I5 := 2.0*((rR_Diag_5*rMpcU_H3_I5)+(rQ_Diag_1*rMpcX_H3_S1*rB_1_5)+(rQ_Diag_2*rMpcX_H3_S2*rB_2_5)+(rQ_Diag_3*rMpcX_H3_S3*rB_3_5)+(rQ_Diag_4*rMpcX_H3_S4*rB_4_5)+(rQ_Diag_5*rMpcX_H3_S5*rB_5_5)+(rQ_Diag_6*rMpcX_H3_S6*rB_6_5)+(rQ_Diag_7*rMpcX_H3_S7*rB_7_5)+(rQ_Diag_8*rMpcX_H3_S8*rB_8_5));
    rMpcU_H3_I5 := rMpcU_H3_I5-(rMpcStepAlpha*rMpcGrad_H3_I5);
    rMpcGrad_H3_I6 := 2.0*((rR_Diag_6*rMpcU_H3_I6)+(rQ_Diag_1*rMpcX_H3_S1*rB_1_6)+(rQ_Diag_2*rMpcX_H3_S2*rB_2_6)+(rQ_Diag_3*rMpcX_H3_S3*rB_3_6)+(rQ_Diag_4*rMpcX_H3_S4*rB_4_6)+(rQ_Diag_5*rMpcX_H3_S5*rB_5_6)+(rQ_Diag_6*rMpcX_H3_S6*rB_6_6)+(rQ_Diag_7*rMpcX_H3_S7*rB_7_6)+(rQ_Diag_8*rMpcX_H3_S8*rB_8_6));
    rMpcU_H3_I6 := rMpcU_H3_I6-(rMpcStepAlpha*rMpcGrad_H3_I6);
    rMpcGrad_H3_I7 := 2.0*((rR_Diag_7*rMpcU_H3_I7)+(rQ_Diag_1*rMpcX_H3_S1*rB_1_7)+(rQ_Diag_2*rMpcX_H3_S2*rB_2_7)+(rQ_Diag_3*rMpcX_H3_S3*rB_3_7)+(rQ_Diag_4*rMpcX_H3_S4*rB_4_7)+(rQ_Diag_5*rMpcX_H3_S5*rB_5_7)+(rQ_Diag_6*rMpcX_H3_S6*rB_6_7)+(rQ_Diag_7*rMpcX_H3_S7*rB_7_7)+(rQ_Diag_8*rMpcX_H3_S8*rB_8_7));
    rMpcU_H3_I7 := rMpcU_H3_I7-(rMpcStepAlpha*rMpcGrad_H3_I7);
    rMpcGrad_H3_I8 := 2.0*((rR_Diag_8*rMpcU_H3_I8)+(rQ_Diag_1*rMpcX_H3_S1*rB_1_8)+(rQ_Diag_2*rMpcX_H3_S2*rB_2_8)+(rQ_Diag_3*rMpcX_H3_S3*rB_3_8)+(rQ_Diag_4*rMpcX_H3_S4*rB_4_8)+(rQ_Diag_5*rMpcX_H3_S5*rB_5_8)+(rQ_Diag_6*rMpcX_H3_S6*rB_6_8)+(rQ_Diag_7*rMpcX_H3_S7*rB_7_8)+(rQ_Diag_8*rMpcX_H3_S8*rB_8_8));
    rMpcU_H3_I8 := rMpcU_H3_I8-(rMpcStepAlpha*rMpcGrad_H3_I8);
    rMpcGrad_H4_I1 := 2.0*((rR_Diag_1*rMpcU_H4_I1)+(rQ_Diag_1*rMpcX_H4_S1*rB_1_1)+(rQ_Diag_2*rMpcX_H4_S2*rB_2_1)+(rQ_Diag_3*rMpcX_H4_S3*rB_3_1)+(rQ_Diag_4*rMpcX_H4_S4*rB_4_1)+(rQ_Diag_5*rMpcX_H4_S5*rB_5_1)+(rQ_Diag_6*rMpcX_H4_S6*rB_6_1)+(rQ_Diag_7*rMpcX_H4_S7*rB_7_1)+(rQ_Diag_8*rMpcX_H4_S8*rB_8_1));
    rMpcU_H4_I1 := rMpcU_H4_I1-(rMpcStepAlpha*rMpcGrad_H4_I1);
    rMpcGrad_H4_I2 := 2.0*((rR_Diag_2*rMpcU_H4_I2)+(rQ_Diag_1*rMpcX_H4_S1*rB_1_2)+(rQ_Diag_2*rMpcX_H4_S2*rB_2_2)+(rQ_Diag_3*rMpcX_H4_S3*rB_3_2)+(rQ_Diag_4*rMpcX_H4_S4*rB_4_2)+(rQ_Diag_5*rMpcX_H4_S5*rB_5_2)+(rQ_Diag_6*rMpcX_H4_S6*rB_6_2)+(rQ_Diag_7*rMpcX_H4_S7*rB_7_2)+(rQ_Diag_8*rMpcX_H4_S8*rB_8_2));
    rMpcU_H4_I2 := rMpcU_H4_I2-(rMpcStepAlpha*rMpcGrad_H4_I2);
    rMpcGrad_H4_I3 := 2.0*((rR_Diag_3*rMpcU_H4_I3)+(rQ_Diag_1*rMpcX_H4_S1*rB_1_3)+(rQ_Diag_2*rMpcX_H4_S2*rB_2_3)+(rQ_Diag_3*rMpcX_H4_S3*rB_3_3)+(rQ_Diag_4*rMpcX_H4_S4*rB_4_3)+(rQ_Diag_5*rMpcX_H4_S5*rB_5_3)+(rQ_Diag_6*rMpcX_H4_S6*rB_6_3)+(rQ_Diag_7*rMpcX_H4_S7*rB_7_3)+(rQ_Diag_8*rMpcX_H4_S8*rB_8_3));
    rMpcU_H4_I3 := rMpcU_H4_I3-(rMpcStepAlpha*rMpcGrad_H4_I3);
    rMpcGrad_H4_I4 := 2.0*((rR_Diag_4*rMpcU_H4_I4)+(rQ_Diag_1*rMpcX_H4_S1*rB_1_4)+(rQ_Diag_2*rMpcX_H4_S2*rB_2_4)+(rQ_Diag_3*rMpcX_H4_S3*rB_3_4)+(rQ_Diag_4*rMpcX_H4_S4*rB_4_4)+(rQ_Diag_5*rMpcX_H4_S5*rB_5_4)+(rQ_Diag_6*rMpcX_H4_S6*rB_6_4)+(rQ_Diag_7*rMpcX_H4_S7*rB_7_4)+(rQ_Diag_8*rMpcX_H4_S8*rB_8_4));
    rMpcU_H4_I4 := rMpcU_H4_I4-(rMpcStepAlpha*rMpcGrad_H4_I4);
    rMpcGrad_H4_I5 := 2.0*((rR_Diag_5*rMpcU_H4_I5)+(rQ_Diag_1*rMpcX_H4_S1*rB_1_5)+(rQ_Diag_2*rMpcX_H4_S2*rB_2_5)+(rQ_Diag_3*rMpcX_H4_S3*rB_3_5)+(rQ_Diag_4*rMpcX_H4_S4*rB_4_5)+(rQ_Diag_5*rMpcX_H4_S5*rB_5_5)+(rQ_Diag_6*rMpcX_H4_S6*rB_6_5)+(rQ_Diag_7*rMpcX_H4_S7*rB_7_5)+(rQ_Diag_8*rMpcX_H4_S8*rB_8_5));
    rMpcU_H4_I5 := rMpcU_H4_I5-(rMpcStepAlpha*rMpcGrad_H4_I5);
    rMpcGrad_H4_I6 := 2.0*((rR_Diag_6*rMpcU_H4_I6)+(rQ_Diag_1*rMpcX_H4_S1*rB_1_6)+(rQ_Diag_2*rMpcX_H4_S2*rB_2_6)+(rQ_Diag_3*rMpcX_H4_S3*rB_3_6)+(rQ_Diag_4*rMpcX_H4_S4*rB_4_6)+(rQ_Diag_5*rMpcX_H4_S5*rB_5_6)+(rQ_Diag_6*rMpcX_H4_S6*rB_6_6)+(rQ_Diag_7*rMpcX_H4_S7*rB_7_6)+(rQ_Diag_8*rMpcX_H4_S8*rB_8_6));
    rMpcU_H4_I6 := rMpcU_H4_I6-(rMpcStepAlpha*rMpcGrad_H4_I6);
    rMpcGrad_H4_I7 := 2.0*((rR_Diag_7*rMpcU_H4_I7)+(rQ_Diag_1*rMpcX_H4_S1*rB_1_7)+(rQ_Diag_2*rMpcX_H4_S2*rB_2_7)+(rQ_Diag_3*rMpcX_H4_S3*rB_3_7)+(rQ_Diag_4*rMpcX_H4_S4*rB_4_7)+(rQ_Diag_5*rMpcX_H4_S5*rB_5_7)+(rQ_Diag_6*rMpcX_H4_S6*rB_6_7)+(rQ_Diag_7*rMpcX_H4_S7*rB_7_7)+(rQ_Diag_8*rMpcX_H4_S8*rB_8_7));
    rMpcU_H4_I7 := rMpcU_H4_I7-(rMpcStepAlpha*rMpcGrad_H4_I7);
    rMpcGrad_H4_I8 := 2.0*((rR_Diag_8*rMpcU_H4_I8)+(rQ_Diag_1*rMpcX_H4_S1*rB_1_8)+(rQ_Diag_2*rMpcX_H4_S2*rB_2_8)+(rQ_Diag_3*rMpcX_H4_S3*rB_3_8)+(rQ_Diag_4*rMpcX_H4_S4*rB_4_8)+(rQ_Diag_5*rMpcX_H4_S5*rB_5_8)+(rQ_Diag_6*rMpcX_H4_S6*rB_6_8)+(rQ_Diag_7*rMpcX_H4_S7*rB_7_8)+(rQ_Diag_8*rMpcX_H4_S8*rB_8_8));
    rMpcU_H4_I8 := rMpcU_H4_I8-(rMpcStepAlpha*rMpcGrad_H4_I8);
    rMpcGrad_H5_I1 := 2.0*((rR_Diag_1*rMpcU_H5_I1)+(rQ_Diag_1*rMpcX_H5_S1*rB_1_1)+(rQ_Diag_2*rMpcX_H5_S2*rB_2_1)+(rQ_Diag_3*rMpcX_H5_S3*rB_3_1)+(rQ_Diag_4*rMpcX_H5_S4*rB_4_1)+(rQ_Diag_5*rMpcX_H5_S5*rB_5_1)+(rQ_Diag_6*rMpcX_H5_S6*rB_6_1)+(rQ_Diag_7*rMpcX_H5_S7*rB_7_1)+(rQ_Diag_8*rMpcX_H5_S8*rB_8_1));
    rMpcU_H5_I1 := rMpcU_H5_I1-(rMpcStepAlpha*rMpcGrad_H5_I1);
    rMpcGrad_H5_I2 := 2.0*((rR_Diag_2*rMpcU_H5_I2)+(rQ_Diag_1*rMpcX_H5_S1*rB_1_2)+(rQ_Diag_2*rMpcX_H5_S2*rB_2_2)+(rQ_Diag_3*rMpcX_H5_S3*rB_3_2)+(rQ_Diag_4*rMpcX_H5_S4*rB_4_2)+(rQ_Diag_5*rMpcX_H5_S5*rB_5_2)+(rQ_Diag_6*rMpcX_H5_S6*rB_6_2)+(rQ_Diag_7*rMpcX_H5_S7*rB_7_2)+(rQ_Diag_8*rMpcX_H5_S8*rB_8_2));
    rMpcU_H5_I2 := rMpcU_H5_I2-(rMpcStepAlpha*rMpcGrad_H5_I2);
    rMpcGrad_H5_I3 := 2.0*((rR_Diag_3*rMpcU_H5_I3)+(rQ_Diag_1*rMpcX_H5_S1*rB_1_3)+(rQ_Diag_2*rMpcX_H5_S2*rB_2_3)+(rQ_Diag_3*rMpcX_H5_S3*rB_3_3)+(rQ_Diag_4*rMpcX_H5_S4*rB_4_3)+(rQ_Diag_5*rMpcX_H5_S5*rB_5_3)+(rQ_Diag_6*rMpcX_H5_S6*rB_6_3)+(rQ_Diag_7*rMpcX_H5_S7*rB_7_3)+(rQ_Diag_8*rMpcX_H5_S8*rB_8_3));
    rMpcU_H5_I3 := rMpcU_H5_I3-(rMpcStepAlpha*rMpcGrad_H5_I3);
    rMpcGrad_H5_I4 := 2.0*((rR_Diag_4*rMpcU_H5_I4)+(rQ_Diag_1*rMpcX_H5_S1*rB_1_4)+(rQ_Diag_2*rMpcX_H5_S2*rB_2_4)+(rQ_Diag_3*rMpcX_H5_S3*rB_3_4)+(rQ_Diag_4*rMpcX_H5_S4*rB_4_4)+(rQ_Diag_5*rMpcX_H5_S5*rB_5_4)+(rQ_Diag_6*rMpcX_H5_S6*rB_6_4)+(rQ_Diag_7*rMpcX_H5_S7*rB_7_4)+(rQ_Diag_8*rMpcX_H5_S8*rB_8_4));
    rMpcU_H5_I4 := rMpcU_H5_I4-(rMpcStepAlpha*rMpcGrad_H5_I4);
    rMpcGrad_H5_I5 := 2.0*((rR_Diag_5*rMpcU_H5_I5)+(rQ_Diag_1*rMpcX_H5_S1*rB_1_5)+(rQ_Diag_2*rMpcX_H5_S2*rB_2_5)+(rQ_Diag_3*rMpcX_H5_S3*rB_3_5)+(rQ_Diag_4*rMpcX_H5_S4*rB_4_5)+(rQ_Diag_5*rMpcX_H5_S5*rB_5_5)+(rQ_Diag_6*rMpcX_H5_S6*rB_6_5)+(rQ_Diag_7*rMpcX_H5_S7*rB_7_5)+(rQ_Diag_8*rMpcX_H5_S8*rB_8_5));
    rMpcU_H5_I5 := rMpcU_H5_I5-(rMpcStepAlpha*rMpcGrad_H5_I5);
    rMpcGrad_H5_I6 := 2.0*((rR_Diag_6*rMpcU_H5_I6)+(rQ_Diag_1*rMpcX_H5_S1*rB_1_6)+(rQ_Diag_2*rMpcX_H5_S2*rB_2_6)+(rQ_Diag_3*rMpcX_H5_S3*rB_3_6)+(rQ_Diag_4*rMpcX_H5_S4*rB_4_6)+(rQ_Diag_5*rMpcX_H5_S5*rB_5_6)+(rQ_Diag_6*rMpcX_H5_S6*rB_6_6)+(rQ_Diag_7*rMpcX_H5_S7*rB_7_6)+(rQ_Diag_8*rMpcX_H5_S8*rB_8_6));
    rMpcU_H5_I6 := rMpcU_H5_I6-(rMpcStepAlpha*rMpcGrad_H5_I6);
    rMpcGrad_H5_I7 := 2.0*((rR_Diag_7*rMpcU_H5_I7)+(rQ_Diag_1*rMpcX_H5_S1*rB_1_7)+(rQ_Diag_2*rMpcX_H5_S2*rB_2_7)+(rQ_Diag_3*rMpcX_H5_S3*rB_3_7)+(rQ_Diag_4*rMpcX_H5_S4*rB_4_7)+(rQ_Diag_5*rMpcX_H5_S5*rB_5_7)+(rQ_Diag_6*rMpcX_H5_S6*rB_6_7)+(rQ_Diag_7*rMpcX_H5_S7*rB_7_7)+(rQ_Diag_8*rMpcX_H5_S8*rB_8_7));
    rMpcU_H5_I7 := rMpcU_H5_I7-(rMpcStepAlpha*rMpcGrad_H5_I7);
    rMpcGrad_H5_I8 := 2.0*((rR_Diag_8*rMpcU_H5_I8)+(rQ_Diag_1*rMpcX_H5_S1*rB_1_8)+(rQ_Diag_2*rMpcX_H5_S2*rB_2_8)+(rQ_Diag_3*rMpcX_H5_S3*rB_3_8)+(rQ_Diag_4*rMpcX_H5_S4*rB_4_8)+(rQ_Diag_5*rMpcX_H5_S5*rB_5_8)+(rQ_Diag_6*rMpcX_H5_S6*rB_6_8)+(rQ_Diag_7*rMpcX_H5_S7*rB_7_8)+(rQ_Diag_8*rMpcX_H5_S8*rB_8_8));
    rMpcU_H5_I8 := rMpcU_H5_I8-(rMpcStepAlpha*rMpcGrad_H5_I8);
    rMpcGrad_H6_I1 := 2.0*((rR_Diag_1*rMpcU_H6_I1)+(rQ_Diag_1*rMpcX_H6_S1*rB_1_1)+(rQ_Diag_2*rMpcX_H6_S2*rB_2_1)+(rQ_Diag_3*rMpcX_H6_S3*rB_3_1)+(rQ_Diag_4*rMpcX_H6_S4*rB_4_1)+(rQ_Diag_5*rMpcX_H6_S5*rB_5_1)+(rQ_Diag_6*rMpcX_H6_S6*rB_6_1)+(rQ_Diag_7*rMpcX_H6_S7*rB_7_1)+(rQ_Diag_8*rMpcX_H6_S8*rB_8_1));
    rMpcU_H6_I1 := rMpcU_H6_I1-(rMpcStepAlpha*rMpcGrad_H6_I1);
    rMpcGrad_H6_I2 := 2.0*((rR_Diag_2*rMpcU_H6_I2)+(rQ_Diag_1*rMpcX_H6_S1*rB_1_2)+(rQ_Diag_2*rMpcX_H6_S2*rB_2_2)+(rQ_Diag_3*rMpcX_H6_S3*rB_3_2)+(rQ_Diag_4*rMpcX_H6_S4*rB_4_2)+(rQ_Diag_5*rMpcX_H6_S5*rB_5_2)+(rQ_Diag_6*rMpcX_H6_S6*rB_6_2)+(rQ_Diag_7*rMpcX_H6_S7*rB_7_2)+(rQ_Diag_8*rMpcX_H6_S8*rB_8_2));
    rMpcU_H6_I2 := rMpcU_H6_I2-(rMpcStepAlpha*rMpcGrad_H6_I2);
    rMpcGrad_H6_I3 := 2.0*((rR_Diag_3*rMpcU_H6_I3)+(rQ_Diag_1*rMpcX_H6_S1*rB_1_3)+(rQ_Diag_2*rMpcX_H6_S2*rB_2_3)+(rQ_Diag_3*rMpcX_H6_S3*rB_3_3)+(rQ_Diag_4*rMpcX_H6_S4*rB_4_3)+(rQ_Diag_5*rMpcX_H6_S5*rB_5_3)+(rQ_Diag_6*rMpcX_H6_S6*rB_6_3)+(rQ_Diag_7*rMpcX_H6_S7*rB_7_3)+(rQ_Diag_8*rMpcX_H6_S8*rB_8_3));
    rMpcU_H6_I3 := rMpcU_H6_I3-(rMpcStepAlpha*rMpcGrad_H6_I3);
    rMpcGrad_H6_I4 := 2.0*((rR_Diag_4*rMpcU_H6_I4)+(rQ_Diag_1*rMpcX_H6_S1*rB_1_4)+(rQ_Diag_2*rMpcX_H6_S2*rB_2_4)+(rQ_Diag_3*rMpcX_H6_S3*rB_3_4)+(rQ_Diag_4*rMpcX_H6_S4*rB_4_4)+(rQ_Diag_5*rMpcX_H6_S5*rB_5_4)+(rQ_Diag_6*rMpcX_H6_S6*rB_6_4)+(rQ_Diag_7*rMpcX_H6_S7*rB_7_4)+(rQ_Diag_8*rMpcX_H6_S8*rB_8_4));
    rMpcU_H6_I4 := rMpcU_H6_I4-(rMpcStepAlpha*rMpcGrad_H6_I4);
    rMpcGrad_H6_I5 := 2.0*((rR_Diag_5*rMpcU_H6_I5)+(rQ_Diag_1*rMpcX_H6_S1*rB_1_5)+(rQ_Diag_2*rMpcX_H6_S2*rB_2_5)+(rQ_Diag_3*rMpcX_H6_S3*rB_3_5)+(rQ_Diag_4*rMpcX_H6_S4*rB_4_5)+(rQ_Diag_5*rMpcX_H6_S5*rB_5_5)+(rQ_Diag_6*rMpcX_H6_S6*rB_6_5)+(rQ_Diag_7*rMpcX_H6_S7*rB_7_5)+(rQ_Diag_8*rMpcX_H6_S8*rB_8_5));
    rMpcU_H6_I5 := rMpcU_H6_I5-(rMpcStepAlpha*rMpcGrad_H6_I5);
    rMpcGrad_H6_I6 := 2.0*((rR_Diag_6*rMpcU_H6_I6)+(rQ_Diag_1*rMpcX_H6_S1*rB_1_6)+(rQ_Diag_2*rMpcX_H6_S2*rB_2_6)+(rQ_Diag_3*rMpcX_H6_S3*rB_3_6)+(rQ_Diag_4*rMpcX_H6_S4*rB_4_6)+(rQ_Diag_5*rMpcX_H6_S5*rB_5_6)+(rQ_Diag_6*rMpcX_H6_S6*rB_6_6)+(rQ_Diag_7*rMpcX_H6_S7*rB_7_6)+(rQ_Diag_8*rMpcX_H6_S8*rB_8_6));
    rMpcU_H6_I6 := rMpcU_H6_I6-(rMpcStepAlpha*rMpcGrad_H6_I6);
    rMpcGrad_H6_I7 := 2.0*((rR_Diag_7*rMpcU_H6_I7)+(rQ_Diag_1*rMpcX_H6_S1*rB_1_7)+(rQ_Diag_2*rMpcX_H6_S2*rB_2_7)+(rQ_Diag_3*rMpcX_H6_S3*rB_3_7)+(rQ_Diag_4*rMpcX_H6_S4*rB_4_7)+(rQ_Diag_5*rMpcX_H6_S5*rB_5_7)+(rQ_Diag_6*rMpcX_H6_S6*rB_6_7)+(rQ_Diag_7*rMpcX_H6_S7*rB_7_7)+(rQ_Diag_8*rMpcX_H6_S8*rB_8_7));
    rMpcU_H6_I7 := rMpcU_H6_I7-(rMpcStepAlpha*rMpcGrad_H6_I7);
    rMpcGrad_H6_I8 := 2.0*((rR_Diag_8*rMpcU_H6_I8)+(rQ_Diag_1*rMpcX_H6_S1*rB_1_8)+(rQ_Diag_2*rMpcX_H6_S2*rB_2_8)+(rQ_Diag_3*rMpcX_H6_S3*rB_3_8)+(rQ_Diag_4*rMpcX_H6_S4*rB_4_8)+(rQ_Diag_5*rMpcX_H6_S5*rB_5_8)+(rQ_Diag_6*rMpcX_H6_S6*rB_6_8)+(rQ_Diag_7*rMpcX_H6_S7*rB_7_8)+(rQ_Diag_8*rMpcX_H6_S8*rB_8_8));
    rMpcU_H6_I8 := rMpcU_H6_I8-(rMpcStepAlpha*rMpcGrad_H6_I8);
    rMpcGrad_H7_I1 := 2.0*((rR_Diag_1*rMpcU_H7_I1)+(rQ_Diag_1*rMpcX_H7_S1*rB_1_1)+(rQ_Diag_2*rMpcX_H7_S2*rB_2_1)+(rQ_Diag_3*rMpcX_H7_S3*rB_3_1)+(rQ_Diag_4*rMpcX_H7_S4*rB_4_1)+(rQ_Diag_5*rMpcX_H7_S5*rB_5_1)+(rQ_Diag_6*rMpcX_H7_S6*rB_6_1)+(rQ_Diag_7*rMpcX_H7_S7*rB_7_1)+(rQ_Diag_8*rMpcX_H7_S8*rB_8_1));
    rMpcU_H7_I1 := rMpcU_H7_I1-(rMpcStepAlpha*rMpcGrad_H7_I1);
    rMpcGrad_H7_I2 := 2.0*((rR_Diag_2*rMpcU_H7_I2)+(rQ_Diag_1*rMpcX_H7_S1*rB_1_2)+(rQ_Diag_2*rMpcX_H7_S2*rB_2_2)+(rQ_Diag_3*rMpcX_H7_S3*rB_3_2)+(rQ_Diag_4*rMpcX_H7_S4*rB_4_2)+(rQ_Diag_5*rMpcX_H7_S5*rB_5_2)+(rQ_Diag_6*rMpcX_H7_S6*rB_6_2)+(rQ_Diag_7*rMpcX_H7_S7*rB_7_2)+(rQ_Diag_8*rMpcX_H7_S8*rB_8_2));
    rMpcU_H7_I2 := rMpcU_H7_I2-(rMpcStepAlpha*rMpcGrad_H7_I2);
    rMpcGrad_H7_I3 := 2.0*((rR_Diag_3*rMpcU_H7_I3)+(rQ_Diag_1*rMpcX_H7_S1*rB_1_3)+(rQ_Diag_2*rMpcX_H7_S2*rB_2_3)+(rQ_Diag_3*rMpcX_H7_S3*rB_3_3)+(rQ_Diag_4*rMpcX_H7_S4*rB_4_3)+(rQ_Diag_5*rMpcX_H7_S5*rB_5_3)+(rQ_Diag_6*rMpcX_H7_S6*rB_6_3)+(rQ_Diag_7*rMpcX_H7_S7*rB_7_3)+(rQ_Diag_8*rMpcX_H7_S8*rB_8_3));
    rMpcU_H7_I3 := rMpcU_H7_I3-(rMpcStepAlpha*rMpcGrad_H7_I3);
    rMpcGrad_H7_I4 := 2.0*((rR_Diag_4*rMpcU_H7_I4)+(rQ_Diag_1*rMpcX_H7_S1*rB_1_4)+(rQ_Diag_2*rMpcX_H7_S2*rB_2_4)+(rQ_Diag_3*rMpcX_H7_S3*rB_3_4)+(rQ_Diag_4*rMpcX_H7_S4*rB_4_4)+(rQ_Diag_5*rMpcX_H7_S5*rB_5_4)+(rQ_Diag_6*rMpcX_H7_S6*rB_6_4)+(rQ_Diag_7*rMpcX_H7_S7*rB_7_4)+(rQ_Diag_8*rMpcX_H7_S8*rB_8_4));
    rMpcU_H7_I4 := rMpcU_H7_I4-(rMpcStepAlpha*rMpcGrad_H7_I4);
    rMpcGrad_H7_I5 := 2.0*((rR_Diag_5*rMpcU_H7_I5)+(rQ_Diag_1*rMpcX_H7_S1*rB_1_5)+(rQ_Diag_2*rMpcX_H7_S2*rB_2_5)+(rQ_Diag_3*rMpcX_H7_S3*rB_3_5)+(rQ_Diag_4*rMpcX_H7_S4*rB_4_5)+(rQ_Diag_5*rMpcX_H7_S5*rB_5_5)+(rQ_Diag_6*rMpcX_H7_S6*rB_6_5)+(rQ_Diag_7*rMpcX_H7_S7*rB_7_5)+(rQ_Diag_8*rMpcX_H7_S8*rB_8_5));
    rMpcU_H7_I5 := rMpcU_H7_I5-(rMpcStepAlpha*rMpcGrad_H7_I5);
    rMpcGrad_H7_I6 := 2.0*((rR_Diag_6*rMpcU_H7_I6)+(rQ_Diag_1*rMpcX_H7_S1*rB_1_6)+(rQ_Diag_2*rMpcX_H7_S2*rB_2_6)+(rQ_Diag_3*rMpcX_H7_S3*rB_3_6)+(rQ_Diag_4*rMpcX_H7_S4*rB_4_6)+(rQ_Diag_5*rMpcX_H7_S5*rB_5_6)+(rQ_Diag_6*rMpcX_H7_S6*rB_6_6)+(rQ_Diag_7*rMpcX_H7_S7*rB_7_6)+(rQ_Diag_8*rMpcX_H7_S8*rB_8_6));
    rMpcU_H7_I6 := rMpcU_H7_I6-(rMpcStepAlpha*rMpcGrad_H7_I6);
    rMpcGrad_H7_I7 := 2.0*((rR_Diag_7*rMpcU_H7_I7)+(rQ_Diag_1*rMpcX_H7_S1*rB_1_7)+(rQ_Diag_2*rMpcX_H7_S2*rB_2_7)+(rQ_Diag_3*rMpcX_H7_S3*rB_3_7)+(rQ_Diag_4*rMpcX_H7_S4*rB_4_7)+(rQ_Diag_5*rMpcX_H7_S5*rB_5_7)+(rQ_Diag_6*rMpcX_H7_S6*rB_6_7)+(rQ_Diag_7*rMpcX_H7_S7*rB_7_7)+(rQ_Diag_8*rMpcX_H7_S8*rB_8_7));
    rMpcU_H7_I7 := rMpcU_H7_I7-(rMpcStepAlpha*rMpcGrad_H7_I7);
    rMpcGrad_H7_I8 := 2.0*((rR_Diag_8*rMpcU_H7_I8)+(rQ_Diag_1*rMpcX_H7_S1*rB_1_8)+(rQ_Diag_2*rMpcX_H7_S2*rB_2_8)+(rQ_Diag_3*rMpcX_H7_S3*rB_3_8)+(rQ_Diag_4*rMpcX_H7_S4*rB_4_8)+(rQ_Diag_5*rMpcX_H7_S5*rB_5_8)+(rQ_Diag_6*rMpcX_H7_S6*rB_6_8)+(rQ_Diag_7*rMpcX_H7_S7*rB_7_8)+(rQ_Diag_8*rMpcX_H7_S8*rB_8_8));
    rMpcU_H7_I8 := rMpcU_H7_I8-(rMpcStepAlpha*rMpcGrad_H7_I8);
    rMpcGrad_H8_I1 := 2.0*((rR_Diag_1*rMpcU_H8_I1)+(rP_Term_1*rMpcX_H8_S1*rB_1_1)+(rP_Term_2*rMpcX_H8_S2*rB_2_1)+(rP_Term_3*rMpcX_H8_S3*rB_3_1)+(rP_Term_4*rMpcX_H8_S4*rB_4_1)+(rP_Term_5*rMpcX_H8_S5*rB_5_1)+(rP_Term_6*rMpcX_H8_S6*rB_6_1)+(rP_Term_7*rMpcX_H8_S7*rB_7_1)+(rP_Term_8*rMpcX_H8_S8*rB_8_1));
    rMpcU_H8_I1 := rMpcU_H8_I1-(rMpcStepAlpha*rMpcGrad_H8_I1);
    rMpcGrad_H8_I2 := 2.0*((rR_Diag_2*rMpcU_H8_I2)+(rP_Term_1*rMpcX_H8_S1*rB_1_2)+(rP_Term_2*rMpcX_H8_S2*rB_2_2)+(rP_Term_3*rMpcX_H8_S3*rB_3_2)+(rP_Term_4*rMpcX_H8_S4*rB_4_2)+(rP_Term_5*rMpcX_H8_S5*rB_5_2)+(rP_Term_6*rMpcX_H8_S6*rB_6_2)+(rP_Term_7*rMpcX_H8_S7*rB_7_2)+(rP_Term_8*rMpcX_H8_S8*rB_8_2));
    rMpcU_H8_I2 := rMpcU_H8_I2-(rMpcStepAlpha*rMpcGrad_H8_I2);
    rMpcGrad_H8_I3 := 2.0*((rR_Diag_3*rMpcU_H8_I3)+(rP_Term_1*rMpcX_H8_S1*rB_1_3)+(rP_Term_2*rMpcX_H8_S2*rB_2_3)+(rP_Term_3*rMpcX_H8_S3*rB_3_3)+(rP_Term_4*rMpcX_H8_S4*rB_4_3)+(rP_Term_5*rMpcX_H8_S5*rB_5_3)+(rP_Term_6*rMpcX_H8_S6*rB_6_3)+(rP_Term_7*rMpcX_H8_S7*rB_7_3)+(rP_Term_8*rMpcX_H8_S8*rB_8_3));
    rMpcU_H8_I3 := rMpcU_H8_I3-(rMpcStepAlpha*rMpcGrad_H8_I3);
    rMpcGrad_H8_I4 := 2.0*((rR_Diag_4*rMpcU_H8_I4)+(rP_Term_1*rMpcX_H8_S1*rB_1_4)+(rP_Term_2*rMpcX_H8_S2*rB_2_4)+(rP_Term_3*rMpcX_H8_S3*rB_3_4)+(rP_Term_4*rMpcX_H8_S4*rB_4_4)+(rP_Term_5*rMpcX_H8_S5*rB_5_4)+(rP_Term_6*rMpcX_H8_S6*rB_6_4)+(rP_Term_7*rMpcX_H8_S7*rB_7_4)+(rP_Term_8*rMpcX_H8_S8*rB_8_4));
    rMpcU_H8_I4 := rMpcU_H8_I4-(rMpcStepAlpha*rMpcGrad_H8_I4);
    rMpcGrad_H8_I5 := 2.0*((rR_Diag_5*rMpcU_H8_I5)+(rP_Term_1*rMpcX_H8_S1*rB_1_5)+(rP_Term_2*rMpcX_H8_S2*rB_2_5)+(rP_Term_3*rMpcX_H8_S3*rB_3_5)+(rP_Term_4*rMpcX_H8_S4*rB_4_5)+(rP_Term_5*rMpcX_H8_S5*rB_5_5)+(rP_Term_6*rMpcX_H8_S6*rB_6_5)+(rP_Term_7*rMpcX_H8_S7*rB_7_5)+(rP_Term_8*rMpcX_H8_S8*rB_8_5));
    rMpcU_H8_I5 := rMpcU_H8_I5-(rMpcStepAlpha*rMpcGrad_H8_I5);
    rMpcGrad_H8_I6 := 2.0*((rR_Diag_6*rMpcU_H8_I6)+(rP_Term_1*rMpcX_H8_S1*rB_1_6)+(rP_Term_2*rMpcX_H8_S2*rB_2_6)+(rP_Term_3*rMpcX_H8_S3*rB_3_6)+(rP_Term_4*rMpcX_H8_S4*rB_4_6)+(rP_Term_5*rMpcX_H8_S5*rB_5_6)+(rP_Term_6*rMpcX_H8_S6*rB_6_6)+(rP_Term_7*rMpcX_H8_S7*rB_7_6)+(rP_Term_8*rMpcX_H8_S8*rB_8_6));
    rMpcU_H8_I6 := rMpcU_H8_I6-(rMpcStepAlpha*rMpcGrad_H8_I6);
    rMpcGrad_H8_I7 := 2.0*((rR_Diag_7*rMpcU_H8_I7)+(rP_Term_1*rMpcX_H8_S1*rB_1_7)+(rP_Term_2*rMpcX_H8_S2*rB_2_7)+(rP_Term_3*rMpcX_H8_S3*rB_3_7)+(rP_Term_4*rMpcX_H8_S4*rB_4_7)+(rP_Term_5*rMpcX_H8_S5*rB_5_7)+(rP_Term_6*rMpcX_H8_S6*rB_6_7)+(rP_Term_7*rMpcX_H8_S7*rB_7_7)+(rP_Term_8*rMpcX_H8_S8*rB_8_7));
    rMpcU_H8_I7 := rMpcU_H8_I7-(rMpcStepAlpha*rMpcGrad_H8_I7);
    rMpcGrad_H8_I8 := 2.0*((rR_Diag_8*rMpcU_H8_I8)+(rP_Term_1*rMpcX_H8_S1*rB_1_8)+(rP_Term_2*rMpcX_H8_S2*rB_2_8)+(rP_Term_3*rMpcX_H8_S3*rB_3_8)+(rP_Term_4*rMpcX_H8_S4*rB_4_8)+(rP_Term_5*rMpcX_H8_S5*rB_5_8)+(rP_Term_6*rMpcX_H8_S6*rB_6_8)+(rP_Term_7*rMpcX_H8_S7*rB_7_8)+(rP_Term_8*rMpcX_H8_S8*rB_8_8));
    rMpcU_H8_I8 := rMpcU_H8_I8-(rMpcStepAlpha*rMpcGrad_H8_I8);
    (* Box Constraints on Horizon Control Moves *)
    IF rMpcU_H1_I1 > 120.0 THEN rMpcU_H1_I1 := 120.0; ELSIF rMpcU_H1_I1 < -120.0 THEN rMpcU_H1_I1 := -120.0; END_IF;
    IF rMpcU_H1_I2 > 18.0 THEN rMpcU_H1_I2 := 18.0; ELSIF rMpcU_H1_I2 < -18.0 THEN rMpcU_H1_I2 := -18.0; END_IF;
    IF rMpcU_H1_I3 > 35.0 THEN rMpcU_H1_I3 := 35.0; ELSIF rMpcU_H1_I3 < -35.0 THEN rMpcU_H1_I3 := -35.0; END_IF;
    IF rMpcU_H1_I4 > 15.0 THEN rMpcU_H1_I4 := 15.0; ELSIF rMpcU_H1_I4 < -15.0 THEN rMpcU_H1_I4 := -15.0; END_IF;
    IF rMpcU_H1_I5 > 20.0 THEN rMpcU_H1_I5 := 20.0; ELSIF rMpcU_H1_I5 < -20.0 THEN rMpcU_H1_I5 := -20.0; END_IF;
    IF rMpcU_H1_I6 > 25.0 THEN rMpcU_H1_I6 := 25.0; ELSIF rMpcU_H1_I6 < -25.0 THEN rMpcU_H1_I6 := -25.0; END_IF;
    IF rMpcU_H1_I7 > 12.0 THEN rMpcU_H1_I7 := 12.0; ELSIF rMpcU_H1_I7 < -12.0 THEN rMpcU_H1_I7 := -12.0; END_IF;
    IF rMpcU_H1_I8 > 6.0 THEN rMpcU_H1_I8 := 6.0; ELSIF rMpcU_H1_I8 < -6.0 THEN rMpcU_H1_I8 := -6.0; END_IF;
    IF rMpcU_H2_I1 > 120.0 THEN rMpcU_H2_I1 := 120.0; ELSIF rMpcU_H2_I1 < -120.0 THEN rMpcU_H2_I1 := -120.0; END_IF;
    IF rMpcU_H2_I2 > 18.0 THEN rMpcU_H2_I2 := 18.0; ELSIF rMpcU_H2_I2 < -18.0 THEN rMpcU_H2_I2 := -18.0; END_IF;
    IF rMpcU_H2_I3 > 35.0 THEN rMpcU_H2_I3 := 35.0; ELSIF rMpcU_H2_I3 < -35.0 THEN rMpcU_H2_I3 := -35.0; END_IF;
    IF rMpcU_H2_I4 > 15.0 THEN rMpcU_H2_I4 := 15.0; ELSIF rMpcU_H2_I4 < -15.0 THEN rMpcU_H2_I4 := -15.0; END_IF;
    IF rMpcU_H2_I5 > 20.0 THEN rMpcU_H2_I5 := 20.0; ELSIF rMpcU_H2_I5 < -20.0 THEN rMpcU_H2_I5 := -20.0; END_IF;
    IF rMpcU_H2_I6 > 25.0 THEN rMpcU_H2_I6 := 25.0; ELSIF rMpcU_H2_I6 < -25.0 THEN rMpcU_H2_I6 := -25.0; END_IF;
    IF rMpcU_H2_I7 > 12.0 THEN rMpcU_H2_I7 := 12.0; ELSIF rMpcU_H2_I7 < -12.0 THEN rMpcU_H2_I7 := -12.0; END_IF;
    IF rMpcU_H2_I8 > 6.0 THEN rMpcU_H2_I8 := 6.0; ELSIF rMpcU_H2_I8 < -6.0 THEN rMpcU_H2_I8 := -6.0; END_IF;
    IF rMpcU_H3_I1 > 120.0 THEN rMpcU_H3_I1 := 120.0; ELSIF rMpcU_H3_I1 < -120.0 THEN rMpcU_H3_I1 := -120.0; END_IF;
    IF rMpcU_H3_I2 > 18.0 THEN rMpcU_H3_I2 := 18.0; ELSIF rMpcU_H3_I2 < -18.0 THEN rMpcU_H3_I2 := -18.0; END_IF;
    IF rMpcU_H3_I3 > 35.0 THEN rMpcU_H3_I3 := 35.0; ELSIF rMpcU_H3_I3 < -35.0 THEN rMpcU_H3_I3 := -35.0; END_IF;
    IF rMpcU_H3_I4 > 15.0 THEN rMpcU_H3_I4 := 15.0; ELSIF rMpcU_H3_I4 < -15.0 THEN rMpcU_H3_I4 := -15.0; END_IF;
    IF rMpcU_H3_I5 > 20.0 THEN rMpcU_H3_I5 := 20.0; ELSIF rMpcU_H3_I5 < -20.0 THEN rMpcU_H3_I5 := -20.0; END_IF;
    IF rMpcU_H3_I6 > 25.0 THEN rMpcU_H3_I6 := 25.0; ELSIF rMpcU_H3_I6 < -25.0 THEN rMpcU_H3_I6 := -25.0; END_IF;
    IF rMpcU_H3_I7 > 12.0 THEN rMpcU_H3_I7 := 12.0; ELSIF rMpcU_H3_I7 < -12.0 THEN rMpcU_H3_I7 := -12.0; END_IF;
    IF rMpcU_H3_I8 > 6.0 THEN rMpcU_H3_I8 := 6.0; ELSIF rMpcU_H3_I8 < -6.0 THEN rMpcU_H3_I8 := -6.0; END_IF;
    IF rMpcU_H4_I1 > 120.0 THEN rMpcU_H4_I1 := 120.0; ELSIF rMpcU_H4_I1 < -120.0 THEN rMpcU_H4_I1 := -120.0; END_IF;
    IF rMpcU_H4_I2 > 18.0 THEN rMpcU_H4_I2 := 18.0; ELSIF rMpcU_H4_I2 < -18.0 THEN rMpcU_H4_I2 := -18.0; END_IF;
    IF rMpcU_H4_I3 > 35.0 THEN rMpcU_H4_I3 := 35.0; ELSIF rMpcU_H4_I3 < -35.0 THEN rMpcU_H4_I3 := -35.0; END_IF;
    IF rMpcU_H4_I4 > 15.0 THEN rMpcU_H4_I4 := 15.0; ELSIF rMpcU_H4_I4 < -15.0 THEN rMpcU_H4_I4 := -15.0; END_IF;
    IF rMpcU_H4_I5 > 20.0 THEN rMpcU_H4_I5 := 20.0; ELSIF rMpcU_H4_I5 < -20.0 THEN rMpcU_H4_I5 := -20.0; END_IF;
    IF rMpcU_H4_I6 > 25.0 THEN rMpcU_H4_I6 := 25.0; ELSIF rMpcU_H4_I6 < -25.0 THEN rMpcU_H4_I6 := -25.0; END_IF;
    IF rMpcU_H4_I7 > 12.0 THEN rMpcU_H4_I7 := 12.0; ELSIF rMpcU_H4_I7 < -12.0 THEN rMpcU_H4_I7 := -12.0; END_IF;
    IF rMpcU_H4_I8 > 6.0 THEN rMpcU_H4_I8 := 6.0; ELSIF rMpcU_H4_I8 < -6.0 THEN rMpcU_H4_I8 := -6.0; END_IF;
    IF rMpcU_H5_I1 > 120.0 THEN rMpcU_H5_I1 := 120.0; ELSIF rMpcU_H5_I1 < -120.0 THEN rMpcU_H5_I1 := -120.0; END_IF;
    IF rMpcU_H5_I2 > 18.0 THEN rMpcU_H5_I2 := 18.0; ELSIF rMpcU_H5_I2 < -18.0 THEN rMpcU_H5_I2 := -18.0; END_IF;
    IF rMpcU_H5_I3 > 35.0 THEN rMpcU_H5_I3 := 35.0; ELSIF rMpcU_H5_I3 < -35.0 THEN rMpcU_H5_I3 := -35.0; END_IF;
    IF rMpcU_H5_I4 > 15.0 THEN rMpcU_H5_I4 := 15.0; ELSIF rMpcU_H5_I4 < -15.0 THEN rMpcU_H5_I4 := -15.0; END_IF;
    IF rMpcU_H5_I5 > 20.0 THEN rMpcU_H5_I5 := 20.0; ELSIF rMpcU_H5_I5 < -20.0 THEN rMpcU_H5_I5 := -20.0; END_IF;
    IF rMpcU_H5_I6 > 25.0 THEN rMpcU_H5_I6 := 25.0; ELSIF rMpcU_H5_I6 < -25.0 THEN rMpcU_H5_I6 := -25.0; END_IF;
    IF rMpcU_H5_I7 > 12.0 THEN rMpcU_H5_I7 := 12.0; ELSIF rMpcU_H5_I7 < -12.0 THEN rMpcU_H5_I7 := -12.0; END_IF;
    IF rMpcU_H5_I8 > 6.0 THEN rMpcU_H5_I8 := 6.0; ELSIF rMpcU_H5_I8 < -6.0 THEN rMpcU_H5_I8 := -6.0; END_IF;
    IF rMpcU_H6_I1 > 120.0 THEN rMpcU_H6_I1 := 120.0; ELSIF rMpcU_H6_I1 < -120.0 THEN rMpcU_H6_I1 := -120.0; END_IF;
    IF rMpcU_H6_I2 > 18.0 THEN rMpcU_H6_I2 := 18.0; ELSIF rMpcU_H6_I2 < -18.0 THEN rMpcU_H6_I2 := -18.0; END_IF;
    IF rMpcU_H6_I3 > 35.0 THEN rMpcU_H6_I3 := 35.0; ELSIF rMpcU_H6_I3 < -35.0 THEN rMpcU_H6_I3 := -35.0; END_IF;
    IF rMpcU_H6_I4 > 15.0 THEN rMpcU_H6_I4 := 15.0; ELSIF rMpcU_H6_I4 < -15.0 THEN rMpcU_H6_I4 := -15.0; END_IF;
    IF rMpcU_H6_I5 > 20.0 THEN rMpcU_H6_I5 := 20.0; ELSIF rMpcU_H6_I5 < -20.0 THEN rMpcU_H6_I5 := -20.0; END_IF;
    IF rMpcU_H6_I6 > 25.0 THEN rMpcU_H6_I6 := 25.0; ELSIF rMpcU_H6_I6 < -25.0 THEN rMpcU_H6_I6 := -25.0; END_IF;
    IF rMpcU_H6_I7 > 12.0 THEN rMpcU_H6_I7 := 12.0; ELSIF rMpcU_H6_I7 < -12.0 THEN rMpcU_H6_I7 := -12.0; END_IF;
    IF rMpcU_H6_I8 > 6.0 THEN rMpcU_H6_I8 := 6.0; ELSIF rMpcU_H6_I8 < -6.0 THEN rMpcU_H6_I8 := -6.0; END_IF;
    IF rMpcU_H7_I1 > 120.0 THEN rMpcU_H7_I1 := 120.0; ELSIF rMpcU_H7_I1 < -120.0 THEN rMpcU_H7_I1 := -120.0; END_IF;
    IF rMpcU_H7_I2 > 18.0 THEN rMpcU_H7_I2 := 18.0; ELSIF rMpcU_H7_I2 < -18.0 THEN rMpcU_H7_I2 := -18.0; END_IF;
    IF rMpcU_H7_I3 > 35.0 THEN rMpcU_H7_I3 := 35.0; ELSIF rMpcU_H7_I3 < -35.0 THEN rMpcU_H7_I3 := -35.0; END_IF;
    IF rMpcU_H7_I4 > 15.0 THEN rMpcU_H7_I4 := 15.0; ELSIF rMpcU_H7_I4 < -15.0 THEN rMpcU_H7_I4 := -15.0; END_IF;
    IF rMpcU_H7_I5 > 20.0 THEN rMpcU_H7_I5 := 20.0; ELSIF rMpcU_H7_I5 < -20.0 THEN rMpcU_H7_I5 := -20.0; END_IF;
    IF rMpcU_H7_I6 > 25.0 THEN rMpcU_H7_I6 := 25.0; ELSIF rMpcU_H7_I6 < -25.0 THEN rMpcU_H7_I6 := -25.0; END_IF;
    IF rMpcU_H7_I7 > 12.0 THEN rMpcU_H7_I7 := 12.0; ELSIF rMpcU_H7_I7 < -12.0 THEN rMpcU_H7_I7 := -12.0; END_IF;
    IF rMpcU_H7_I8 > 6.0 THEN rMpcU_H7_I8 := 6.0; ELSIF rMpcU_H7_I8 < -6.0 THEN rMpcU_H7_I8 := -6.0; END_IF;
    IF rMpcU_H8_I1 > 120.0 THEN rMpcU_H8_I1 := 120.0; ELSIF rMpcU_H8_I1 < -120.0 THEN rMpcU_H8_I1 := -120.0; END_IF;
    IF rMpcU_H8_I2 > 18.0 THEN rMpcU_H8_I2 := 18.0; ELSIF rMpcU_H8_I2 < -18.0 THEN rMpcU_H8_I2 := -18.0; END_IF;
    IF rMpcU_H8_I3 > 35.0 THEN rMpcU_H8_I3 := 35.0; ELSIF rMpcU_H8_I3 < -35.0 THEN rMpcU_H8_I3 := -35.0; END_IF;
    IF rMpcU_H8_I4 > 15.0 THEN rMpcU_H8_I4 := 15.0; ELSIF rMpcU_H8_I4 < -15.0 THEN rMpcU_H8_I4 := -15.0; END_IF;
    IF rMpcU_H8_I5 > 20.0 THEN rMpcU_H8_I5 := 20.0; ELSIF rMpcU_H8_I5 < -20.0 THEN rMpcU_H8_I5 := -20.0; END_IF;
    IF rMpcU_H8_I6 > 25.0 THEN rMpcU_H8_I6 := 25.0; ELSIF rMpcU_H8_I6 < -25.0 THEN rMpcU_H8_I6 := -25.0; END_IF;
    IF rMpcU_H8_I7 > 12.0 THEN rMpcU_H8_I7 := 12.0; ELSIF rMpcU_H8_I7 < -12.0 THEN rMpcU_H8_I7 := -12.0; END_IF;
    IF rMpcU_H8_I8 > 6.0 THEN rMpcU_H8_I8 := 6.0; ELSIF rMpcU_H8_I8 < -6.0 THEN rMpcU_H8_I8 := -6.0; END_IF;

    (* Evaluate Quadratic Receding-Horizon Objective Cost J *)
    rMpcObjectiveCost_J := 0.0;
    rMpcObjectiveCost_J := rMpcObjectiveCost_J+(rQ_Diag_1*rMpcX_H1_S1*rMpcX_H1_S1)+(rQ_Diag_2*rMpcX_H1_S2*rMpcX_H1_S2)+(rQ_Diag_3*rMpcX_H1_S3*rMpcX_H1_S3)+(rQ_Diag_4*rMpcX_H1_S4*rMpcX_H1_S4)+(rQ_Diag_5*rMpcX_H1_S5*rMpcX_H1_S5)+(rQ_Diag_6*rMpcX_H1_S6*rMpcX_H1_S6)+(rQ_Diag_7*rMpcX_H1_S7*rMpcX_H1_S7)+(rQ_Diag_8*rMpcX_H1_S8*rMpcX_H1_S8)+(rR_Diag_1*rMpcU_H1_I1*rMpcU_H1_I1)+(rR_Diag_2*rMpcU_H1_I2*rMpcU_H1_I2)+(rR_Diag_3*rMpcU_H1_I3*rMpcU_H1_I3)+(rR_Diag_4*rMpcU_H1_I4*rMpcU_H1_I4)+(rR_Diag_5*rMpcU_H1_I5*rMpcU_H1_I5)+(rR_Diag_6*rMpcU_H1_I6*rMpcU_H1_I6)+(rR_Diag_7*rMpcU_H1_I7*rMpcU_H1_I7)+(rR_Diag_8*rMpcU_H1_I8*rMpcU_H1_I8);
    rMpcObjectiveCost_J := rMpcObjectiveCost_J+(rQ_Diag_1*rMpcX_H2_S1*rMpcX_H2_S1)+(rQ_Diag_2*rMpcX_H2_S2*rMpcX_H2_S2)+(rQ_Diag_3*rMpcX_H2_S3*rMpcX_H2_S3)+(rQ_Diag_4*rMpcX_H2_S4*rMpcX_H2_S4)+(rQ_Diag_5*rMpcX_H2_S5*rMpcX_H2_S5)+(rQ_Diag_6*rMpcX_H2_S6*rMpcX_H2_S6)+(rQ_Diag_7*rMpcX_H2_S7*rMpcX_H2_S7)+(rQ_Diag_8*rMpcX_H2_S8*rMpcX_H2_S8)+(rR_Diag_1*rMpcU_H2_I1*rMpcU_H2_I1)+(rR_Diag_2*rMpcU_H2_I2*rMpcU_H2_I2)+(rR_Diag_3*rMpcU_H2_I3*rMpcU_H2_I3)+(rR_Diag_4*rMpcU_H2_I4*rMpcU_H2_I4)+(rR_Diag_5*rMpcU_H2_I5*rMpcU_H2_I5)+(rR_Diag_6*rMpcU_H2_I6*rMpcU_H2_I6)+(rR_Diag_7*rMpcU_H2_I7*rMpcU_H2_I7)+(rR_Diag_8*rMpcU_H2_I8*rMpcU_H2_I8);
    rMpcObjectiveCost_J := rMpcObjectiveCost_J+(rQ_Diag_1*rMpcX_H3_S1*rMpcX_H3_S1)+(rQ_Diag_2*rMpcX_H3_S2*rMpcX_H3_S2)+(rQ_Diag_3*rMpcX_H3_S3*rMpcX_H3_S3)+(rQ_Diag_4*rMpcX_H3_S4*rMpcX_H3_S4)+(rQ_Diag_5*rMpcX_H3_S5*rMpcX_H3_S5)+(rQ_Diag_6*rMpcX_H3_S6*rMpcX_H3_S6)+(rQ_Diag_7*rMpcX_H3_S7*rMpcX_H3_S7)+(rQ_Diag_8*rMpcX_H3_S8*rMpcX_H3_S8)+(rR_Diag_1*rMpcU_H3_I1*rMpcU_H3_I1)+(rR_Diag_2*rMpcU_H3_I2*rMpcU_H3_I2)+(rR_Diag_3*rMpcU_H3_I3*rMpcU_H3_I3)+(rR_Diag_4*rMpcU_H3_I4*rMpcU_H3_I4)+(rR_Diag_5*rMpcU_H3_I5*rMpcU_H3_I5)+(rR_Diag_6*rMpcU_H3_I6*rMpcU_H3_I6)+(rR_Diag_7*rMpcU_H3_I7*rMpcU_H3_I7)+(rR_Diag_8*rMpcU_H3_I8*rMpcU_H3_I8);
    rMpcObjectiveCost_J := rMpcObjectiveCost_J+(rQ_Diag_1*rMpcX_H4_S1*rMpcX_H4_S1)+(rQ_Diag_2*rMpcX_H4_S2*rMpcX_H4_S2)+(rQ_Diag_3*rMpcX_H4_S3*rMpcX_H4_S3)+(rQ_Diag_4*rMpcX_H4_S4*rMpcX_H4_S4)+(rQ_Diag_5*rMpcX_H4_S5*rMpcX_H4_S5)+(rQ_Diag_6*rMpcX_H4_S6*rMpcX_H4_S6)+(rQ_Diag_7*rMpcX_H4_S7*rMpcX_H4_S7)+(rQ_Diag_8*rMpcX_H4_S8*rMpcX_H4_S8)+(rR_Diag_1*rMpcU_H4_I1*rMpcU_H4_I1)+(rR_Diag_2*rMpcU_H4_I2*rMpcU_H4_I2)+(rR_Diag_3*rMpcU_H4_I3*rMpcU_H4_I3)+(rR_Diag_4*rMpcU_H4_I4*rMpcU_H4_I4)+(rR_Diag_5*rMpcU_H4_I5*rMpcU_H4_I5)+(rR_Diag_6*rMpcU_H4_I6*rMpcU_H4_I6)+(rR_Diag_7*rMpcU_H4_I7*rMpcU_H4_I7)+(rR_Diag_8*rMpcU_H4_I8*rMpcU_H4_I8);
    rMpcObjectiveCost_J := rMpcObjectiveCost_J+(rQ_Diag_1*rMpcX_H5_S1*rMpcX_H5_S1)+(rQ_Diag_2*rMpcX_H5_S2*rMpcX_H5_S2)+(rQ_Diag_3*rMpcX_H5_S3*rMpcX_H5_S3)+(rQ_Diag_4*rMpcX_H5_S4*rMpcX_H5_S4)+(rQ_Diag_5*rMpcX_H5_S5*rMpcX_H5_S5)+(rQ_Diag_6*rMpcX_H5_S6*rMpcX_H5_S6)+(rQ_Diag_7*rMpcX_H5_S7*rMpcX_H5_S7)+(rQ_Diag_8*rMpcX_H5_S8*rMpcX_H5_S8)+(rR_Diag_1*rMpcU_H5_I1*rMpcU_H5_I1)+(rR_Diag_2*rMpcU_H5_I2*rMpcU_H5_I2)+(rR_Diag_3*rMpcU_H5_I3*rMpcU_H5_I3)+(rR_Diag_4*rMpcU_H5_I4*rMpcU_H5_I4)+(rR_Diag_5*rMpcU_H5_I5*rMpcU_H5_I5)+(rR_Diag_6*rMpcU_H5_I6*rMpcU_H5_I6)+(rR_Diag_7*rMpcU_H5_I7*rMpcU_H5_I7)+(rR_Diag_8*rMpcU_H5_I8*rMpcU_H5_I8);
    rMpcObjectiveCost_J := rMpcObjectiveCost_J+(rQ_Diag_1*rMpcX_H6_S1*rMpcX_H6_S1)+(rQ_Diag_2*rMpcX_H6_S2*rMpcX_H6_S2)+(rQ_Diag_3*rMpcX_H6_S3*rMpcX_H6_S3)+(rQ_Diag_4*rMpcX_H6_S4*rMpcX_H6_S4)+(rQ_Diag_5*rMpcX_H6_S5*rMpcX_H6_S5)+(rQ_Diag_6*rMpcX_H6_S6*rMpcX_H6_S6)+(rQ_Diag_7*rMpcX_H6_S7*rMpcX_H6_S7)+(rQ_Diag_8*rMpcX_H6_S8*rMpcX_H6_S8)+(rR_Diag_1*rMpcU_H6_I1*rMpcU_H6_I1)+(rR_Diag_2*rMpcU_H6_I2*rMpcU_H6_I2)+(rR_Diag_3*rMpcU_H6_I3*rMpcU_H6_I3)+(rR_Diag_4*rMpcU_H6_I4*rMpcU_H6_I4)+(rR_Diag_5*rMpcU_H6_I5*rMpcU_H6_I5)+(rR_Diag_6*rMpcU_H6_I6*rMpcU_H6_I6)+(rR_Diag_7*rMpcU_H6_I7*rMpcU_H6_I7)+(rR_Diag_8*rMpcU_H6_I8*rMpcU_H6_I8);
    rMpcObjectiveCost_J := rMpcObjectiveCost_J+(rQ_Diag_1*rMpcX_H7_S1*rMpcX_H7_S1)+(rQ_Diag_2*rMpcX_H7_S2*rMpcX_H7_S2)+(rQ_Diag_3*rMpcX_H7_S3*rMpcX_H7_S3)+(rQ_Diag_4*rMpcX_H7_S4*rMpcX_H7_S4)+(rQ_Diag_5*rMpcX_H7_S5*rMpcX_H7_S5)+(rQ_Diag_6*rMpcX_H7_S6*rMpcX_H7_S6)+(rQ_Diag_7*rMpcX_H7_S7*rMpcX_H7_S7)+(rQ_Diag_8*rMpcX_H7_S8*rMpcX_H7_S8)+(rR_Diag_1*rMpcU_H7_I1*rMpcU_H7_I1)+(rR_Diag_2*rMpcU_H7_I2*rMpcU_H7_I2)+(rR_Diag_3*rMpcU_H7_I3*rMpcU_H7_I3)+(rR_Diag_4*rMpcU_H7_I4*rMpcU_H7_I4)+(rR_Diag_5*rMpcU_H7_I5*rMpcU_H7_I5)+(rR_Diag_6*rMpcU_H7_I6*rMpcU_H7_I6)+(rR_Diag_7*rMpcU_H7_I7*rMpcU_H7_I7)+(rR_Diag_8*rMpcU_H7_I8*rMpcU_H7_I8);
    rMpcObjectiveCost_J := rMpcObjectiveCost_J+(rP_Term_1*rMpcX_H8_S1*rMpcX_H8_S1)+(rP_Term_2*rMpcX_H8_S2*rMpcX_H8_S2)+(rP_Term_3*rMpcX_H8_S3*rMpcX_H8_S3)+(rP_Term_4*rMpcX_H8_S4*rMpcX_H8_S4)+(rP_Term_5*rMpcX_H8_S5*rMpcX_H8_S5)+(rP_Term_6*rMpcX_H8_S6*rMpcX_H8_S6)+(rP_Term_7*rMpcX_H8_S7*rMpcX_H8_S7)+(rP_Term_8*rMpcX_H8_S8*rMpcX_H8_S8)+(rR_Diag_1*rMpcU_H8_I1*rMpcU_H8_I1)+(rR_Diag_2*rMpcU_H8_I2*rMpcU_H8_I2)+(rR_Diag_3*rMpcU_H8_I3*rMpcU_H8_I3)+(rR_Diag_4*rMpcU_H8_I4*rMpcU_H8_I4)+(rR_Diag_5*rMpcU_H8_I5*rMpcU_H8_I5)+(rR_Diag_6*rMpcU_H8_I6*rMpcU_H8_I6)+(rR_Diag_7*rMpcU_H8_I7*rMpcU_H8_I7)+(rR_Diag_8*rMpcU_H8_I8*rMpcU_H8_I8);

    (* Apply Slew-Rate Limiting to First-Step MPC Move u[0] *)
    IF (rMpcU_H1_I1 - arU_PrevApplied[1]) > 1.500 THEN
        arU_Control[1] := arU_PrevApplied[1] + 1.500; (* Slew+ Mass flow slew [kg/h/scan] *)
    ELSIF (rMpcU_H1_I1 - arU_PrevApplied[1]) < -1.500 THEN
        arU_Control[1] := arU_PrevApplied[1] - 1.500; (* Slew- Mass flow slew [kg/h/scan] *)
    ELSE
        arU_Control[1] := rMpcU_H1_I1;
    END_IF;
    arU_PrevApplied[1] := arU_Control[1];
    IF (rMpcU_H1_I2 - arU_PrevApplied[2]) > 0.250 THEN
        arU_Control[2] := arU_PrevApplied[2] + 0.250; (* Slew+ EVOH gear pump slew [rpm/scan] *)
    ELSIF (rMpcU_H1_I2 - arU_PrevApplied[2]) < -0.250 THEN
        arU_Control[2] := arU_PrevApplied[2] - 0.250; (* Slew- EVOH gear pump slew [rpm/scan] *)
    ELSE
        arU_Control[2] := rMpcU_H1_I2;
    END_IF;
    arU_PrevApplied[2] := arU_Control[2];
    IF (rMpcU_H1_I3 - arU_PrevApplied[3]) > 0.400 THEN
        arU_Control[3] := arU_PrevApplied[3] + 0.400; (* Slew+ Chill roll speed slew [m/min/scan] *)
    ELSIF (rMpcU_H1_I3 - arU_PrevApplied[3]) < -0.400 THEN
        arU_Control[3] := arU_PrevApplied[3] - 0.400; (* Slew- Chill roll speed slew [m/min/scan] *)
    ELSE
        arU_Control[3] := rMpcU_H1_I3;
    END_IF;
    arU_PrevApplied[3] := arU_Control[3];
    IF (rMpcU_H1_I4 - arU_PrevApplied[4]) > 0.200 THEN
        arU_Control[4] := arU_PrevApplied[4] + 0.200; (* Slew+ Die bolt bias slew [%/scan] *)
    ELSIF (rMpcU_H1_I4 - arU_PrevApplied[4]) < -0.200 THEN
        arU_Control[4] := arU_PrevApplied[4] - 0.200; (* Slew- Die bolt bias slew [%/scan] *)
    ELSE
        arU_Control[4] := rMpcU_H1_I4;
    END_IF;
    arU_PrevApplied[4] := arU_Control[4];
    IF (rMpcU_H1_I5 - arU_PrevApplied[5]) > 0.600 THEN
        arU_Control[5] := arU_PrevApplied[5] + 0.600; (* Slew+ Vacuum blower slew [%/scan] *)
    ELSIF (rMpcU_H1_I5 - arU_PrevApplied[5]) < -0.600 THEN
        arU_Control[5] := arU_PrevApplied[5] - 0.600; (* Slew- Vacuum blower slew [%/scan] *)
    ELSE
        arU_Control[5] := rMpcU_H1_I5;
    END_IF;
    arU_PrevApplied[5] := arU_Control[5];
    IF (rMpcU_H1_I6 - arU_PrevApplied[6]) > 0.500 THEN
        arU_Control[6] := arU_PrevApplied[6] + 0.500; (* Slew+ Chill water valve slew [%/scan] *)
    ELSIF (rMpcU_H1_I6 - arU_PrevApplied[6]) < -0.500 THEN
        arU_Control[6] := arU_PrevApplied[6] - 0.500; (* Slew- Chill water valve slew [%/scan] *)
    ELSE
        arU_Control[6] := rMpcU_H1_I6;
    END_IF;
    arU_PrevApplied[6] := arU_Control[6];
    IF (rMpcU_H1_I7 - arU_PrevApplied[7]) > 0.300 THEN
        arU_Control[7] := arU_PrevApplied[7] + 0.300; (* Slew+ Heater cascade slew [%/scan] *)
    ELSIF (rMpcU_H1_I7 - arU_PrevApplied[7]) < -0.300 THEN
        arU_Control[7] := arU_PrevApplied[7] - 0.300; (* Slew- Heater cascade slew [%/scan] *)
    ELSE
        arU_Control[7] := rMpcU_H1_I7;
    END_IF;
    arU_PrevApplied[7] := arU_Control[7];
    IF (rMpcU_H1_I8 - arU_PrevApplied[8]) > 0.150 THEN
        arU_Control[8] := arU_PrevApplied[8] + 0.150; (* Slew+ Pinning voltage slew [kV/scan] *)
    ELSIF (rMpcU_H1_I8 - arU_PrevApplied[8]) < -0.150 THEN
        arU_Control[8] := arU_PrevApplied[8] - 0.150; (* Slew- Pinning voltage slew [kV/scan] *)
    ELSE
        arU_Control[8] := rMpcU_H1_I8;
    END_IF;
    arU_PrevApplied[8] := arU_Control[8];
ELSE
    (* Smooth bumpless decay of MPC trims when outside automatic EXECUTE *)
    arU_Control[1] := 0.92 * arU_PrevApplied[1];
    arU_PrevApplied[1] := arU_Control[1];
    arU_Control[2] := 0.92 * arU_PrevApplied[2];
    arU_PrevApplied[2] := arU_Control[2];
    arU_Control[3] := 0.92 * arU_PrevApplied[3];
    arU_PrevApplied[3] := arU_Control[3];
    arU_Control[4] := 0.92 * arU_PrevApplied[4];
    arU_PrevApplied[4] := arU_Control[4];
    arU_Control[5] := 0.92 * arU_PrevApplied[5];
    arU_PrevApplied[5] := arU_Control[5];
    arU_Control[6] := 0.92 * arU_PrevApplied[6];
    arU_PrevApplied[6] := arU_Control[6];
    arU_Control[7] := 0.92 * arU_PrevApplied[7];
    arU_PrevApplied[7] := arU_Control[7];
    arU_Control[8] := 0.92 * arU_PrevApplied[8];
    arU_PrevApplied[8] := arU_Control[8];
    rMpcObjectiveCost_J := 0.0;
END_IF;

(* 3.2: 7-Extruder Gear-Pump Metering & Screw Inlet-Pressure Cascade Mapping *)
IF (ePackML_State = 6) OR (ePackML_State = 3) OR (ePackML_State = 10) OR (ePackML_State = 11) OR (ePackML_State = 12) THEN
    (* Extruder A Gear Pump & Screw Suction Pressure Cascade *)
    rCmdExtA_GearPump_rpm := ((rTargetThroughput_kgh + arU_Control[1]) * (rExtA_TargetShare_pct / 100.0) / 14.50) * (rRampFactor_pct / 100.0);
    IF rCmdExtA_GearPump_rpm < 0.0 THEN rCmdExtA_GearPump_rpm := 0.0; ELSIF rCmdExtA_GearPump_rpm > 95.0 THEN rCmdExtA_GearPump_rpm := 95.0; END_IF;
    rExtA_PressErrInt := rExtA_PressErrInt + ((210.0 - rExtA_MeltPress1_bar) * rDt_s);
    IF rExtA_PressErrInt > 120.0 THEN rExtA_PressErrInt := 120.0; ELSIF rExtA_PressErrInt < -120.0 THEN rExtA_PressErrInt := -120.0; END_IF;
    rCmdExtA_Screw_rpm := (rCmdExtA_GearPump_rpm * 1.48) + (0.120 * (210.0 - rExtA_MeltPress1_bar)) + (0.0080 * rExtA_PressErrInt);
    IF rCmdExtA_Screw_rpm < 0.0 THEN rCmdExtA_Screw_rpm := 0.0; ELSIF rCmdExtA_Screw_rpm > 140.0 THEN rCmdExtA_Screw_rpm := 140.0; END_IF;
    (* Extruder B Gear Pump & Screw Suction Pressure Cascade *)
    rCmdExtB_GearPump_rpm := ((rTargetThroughput_kgh + arU_Control[1]) * (rExtB_TargetShare_pct / 100.0) / 11.00) * (rRampFactor_pct / 100.0);
    IF rCmdExtB_GearPump_rpm < 0.0 THEN rCmdExtB_GearPump_rpm := 0.0; ELSIF rCmdExtB_GearPump_rpm > 95.0 THEN rCmdExtB_GearPump_rpm := 95.0; END_IF;
    rExtB_PressErrInt := rExtB_PressErrInt + ((195.0 - rExtB_MeltPress1_bar) * rDt_s);
    IF rExtB_PressErrInt > 120.0 THEN rExtB_PressErrInt := 120.0; ELSIF rExtB_PressErrInt < -120.0 THEN rExtB_PressErrInt := -120.0; END_IF;
    rCmdExtB_Screw_rpm := (rCmdExtB_GearPump_rpm * 1.48) + (0.140 * (195.0 - rExtB_MeltPress1_bar)) + (0.0100 * rExtB_PressErrInt);
    IF rCmdExtB_Screw_rpm < 0.0 THEN rCmdExtB_Screw_rpm := 0.0; ELSIF rCmdExtB_Screw_rpm > 140.0 THEN rCmdExtB_Screw_rpm := 140.0; END_IF;
    (* Extruder C Gear Pump & Screw Suction Pressure Cascade *)
    rCmdExtC_GearPump_rpm := ((rTargetThroughput_kgh + arU_Control[1]) * (rExtC_TargetShare_pct / 100.0) / 13.80) * (rRampFactor_pct / 100.0);
    IF rCmdExtC_GearPump_rpm < 0.0 THEN rCmdExtC_GearPump_rpm := 0.0; ELSIF rCmdExtC_GearPump_rpm > 95.0 THEN rCmdExtC_GearPump_rpm := 95.0; END_IF;
    rExtC_PressErrInt := rExtC_PressErrInt + ((240.0 - rExtC_MeltPress1_bar) * rDt_s);
    IF rExtC_PressErrInt > 120.0 THEN rExtC_PressErrInt := 120.0; ELSIF rExtC_PressErrInt < -120.0 THEN rExtC_PressErrInt := -120.0; END_IF;
    rCmdExtC_Screw_rpm := (rCmdExtC_GearPump_rpm * 1.48) + (0.110 * (240.0 - rExtC_MeltPress1_bar)) + (0.0070 * rExtC_PressErrInt);
    IF rCmdExtC_Screw_rpm < 0.0 THEN rCmdExtC_Screw_rpm := 0.0; ELSIF rCmdExtC_Screw_rpm > 140.0 THEN rCmdExtC_Screw_rpm := 140.0; END_IF;
    (* Extruder D Gear Pump & Screw Suction Pressure Cascade *)
    rCmdExtD_GearPump_rpm := ((rTargetThroughput_kgh + arU_Control[1]) * (rExtD_TargetShare_pct / 100.0) / 12.20 + arU_Control[2]) * (rRampFactor_pct / 100.0);
    IF rCmdExtD_GearPump_rpm < 0.0 THEN rCmdExtD_GearPump_rpm := 0.0; ELSIF rCmdExtD_GearPump_rpm > 95.0 THEN rCmdExtD_GearPump_rpm := 95.0; END_IF;
    rExtD_PressErrInt := rExtD_PressErrInt + ((235.0 - rExtD_MeltPress1_bar) * rDt_s);
    IF rExtD_PressErrInt > 120.0 THEN rExtD_PressErrInt := 120.0; ELSIF rExtD_PressErrInt < -120.0 THEN rExtD_PressErrInt := -120.0; END_IF;
    rCmdExtD_Screw_rpm := (rCmdExtD_GearPump_rpm * 1.48) + (0.150 * (235.0 - rExtD_MeltPress1_bar)) + (0.0110 * rExtD_PressErrInt);
    IF rCmdExtD_Screw_rpm < 0.0 THEN rCmdExtD_Screw_rpm := 0.0; ELSIF rCmdExtD_Screw_rpm > 140.0 THEN rCmdExtD_Screw_rpm := 140.0; END_IF;
    (* Extruder E Gear Pump & Screw Suction Pressure Cascade *)
    rCmdExtE_GearPump_rpm := ((rTargetThroughput_kgh + arU_Control[1]) * (rExtE_TargetShare_pct / 100.0) / 13.80) * (rRampFactor_pct / 100.0);
    IF rCmdExtE_GearPump_rpm < 0.0 THEN rCmdExtE_GearPump_rpm := 0.0; ELSIF rCmdExtE_GearPump_rpm > 95.0 THEN rCmdExtE_GearPump_rpm := 95.0; END_IF;
    rExtE_PressErrInt := rExtE_PressErrInt + ((240.0 - rExtE_MeltPress1_bar) * rDt_s);
    IF rExtE_PressErrInt > 120.0 THEN rExtE_PressErrInt := 120.0; ELSIF rExtE_PressErrInt < -120.0 THEN rExtE_PressErrInt := -120.0; END_IF;
    rCmdExtE_Screw_rpm := (rCmdExtE_GearPump_rpm * 1.48) + (0.110 * (240.0 - rExtE_MeltPress1_bar)) + (0.0070 * rExtE_PressErrInt);
    IF rCmdExtE_Screw_rpm < 0.0 THEN rCmdExtE_Screw_rpm := 0.0; ELSIF rCmdExtE_Screw_rpm > 140.0 THEN rCmdExtE_Screw_rpm := 140.0; END_IF;
    (* Extruder F Gear Pump & Screw Suction Pressure Cascade *)
    rCmdExtF_GearPump_rpm := ((rTargetThroughput_kgh + arU_Control[1]) * (rExtF_TargetShare_pct / 100.0) / 11.00) * (rRampFactor_pct / 100.0);
    IF rCmdExtF_GearPump_rpm < 0.0 THEN rCmdExtF_GearPump_rpm := 0.0; ELSIF rCmdExtF_GearPump_rpm > 95.0 THEN rCmdExtF_GearPump_rpm := 95.0; END_IF;
    rExtF_PressErrInt := rExtF_PressErrInt + ((195.0 - rExtF_MeltPress1_bar) * rDt_s);
    IF rExtF_PressErrInt > 120.0 THEN rExtF_PressErrInt := 120.0; ELSIF rExtF_PressErrInt < -120.0 THEN rExtF_PressErrInt := -120.0; END_IF;
    rCmdExtF_Screw_rpm := (rCmdExtF_GearPump_rpm * 1.48) + (0.140 * (195.0 - rExtF_MeltPress1_bar)) + (0.0100 * rExtF_PressErrInt);
    IF rCmdExtF_Screw_rpm < 0.0 THEN rCmdExtF_Screw_rpm := 0.0; ELSIF rCmdExtF_Screw_rpm > 140.0 THEN rCmdExtF_Screw_rpm := 140.0; END_IF;
    (* Extruder G Gear Pump & Screw Suction Pressure Cascade *)
    rCmdExtG_GearPump_rpm := ((rTargetThroughput_kgh + arU_Control[1]) * (rExtG_TargetShare_pct / 100.0) / 14.20) * (rRampFactor_pct / 100.0);
    IF rCmdExtG_GearPump_rpm < 0.0 THEN rCmdExtG_GearPump_rpm := 0.0; ELSIF rCmdExtG_GearPump_rpm > 95.0 THEN rCmdExtG_GearPump_rpm := 95.0; END_IF;
    rExtG_PressErrInt := rExtG_PressErrInt + ((215.0 - rExtG_MeltPress1_bar) * rDt_s);
    IF rExtG_PressErrInt > 120.0 THEN rExtG_PressErrInt := 120.0; ELSIF rExtG_PressErrInt < -120.0 THEN rExtG_PressErrInt := -120.0; END_IF;
    rCmdExtG_Screw_rpm := (rCmdExtG_GearPump_rpm * 1.48) + (0.120 * (215.0 - rExtG_MeltPress1_bar)) + (0.0080 * rExtG_PressErrInt);
    IF rCmdExtG_Screw_rpm < 0.0 THEN rCmdExtG_Screw_rpm := 0.0; ELSIF rCmdExtG_Screw_rpm > 140.0 THEN rCmdExtG_Screw_rpm := 140.0; END_IF;
    (* Primary Chill Roll, Multi-Chamber Vacuum Box & Electrostatic Edge Pinning Commands *)
    rCmdChillRollSpeed_mpm := (rTargetLineSpeed_mpm + arU_Control[3]) * (rRampFactor_pct / 100.0);
    IF rCmdChillRollSpeed_mpm < 0.0 THEN rCmdChillRollSpeed_mpm := 0.0; ELSIF rCmdChillRollSpeed_mpm > 450.0 THEN rCmdChillRollSpeed_mpm := 450.0; END_IF;
    rCmdVacBlowerSpeed_pct := (64.0 + arU_Control[5]) * (rRampFactor_pct / 100.0);
    IF rCmdVacBlowerSpeed_pct < 0.0 THEN rCmdVacBlowerSpeed_pct := 0.0; ELSIF rCmdVacBlowerSpeed_pct > 100.0 THEN rCmdVacBlowerSpeed_pct := 100.0; END_IF;
    rCmdVacBleedValve_pct := 15.0 - (0.4 * arU_Control[5]);
    IF rCmdVacBleedValve_pct < 0.0 THEN rCmdVacBleedValve_pct := 0.0; ELSIF rCmdVacBleedValve_pct > 100.0 THEN rCmdVacBleedValve_pct := 100.0; END_IF;
    rCmdChillWaterValve_pct := 45.0 + arU_Control[6];
    IF rCmdChillWaterValve_pct < 5.0 THEN rCmdChillWaterValve_pct := 5.0; ELSIF rCmdChillWaterValve_pct > 100.0 THEN rCmdChillWaterValve_pct := 100.0; END_IF;
    IF bHvPinEnableOut THEN
        rCmdPinVoltLeft_kV := 16.5 + arU_Control[8];
        rCmdPinVoltRight_kV := 16.5 + arU_Control[8];
        IF rCmdPinVoltLeft_kV < 0.0 THEN rCmdPinVoltLeft_kV := 0.0; ELSIF rCmdPinVoltLeft_kV > 28.5 THEN rCmdPinVoltLeft_kV := 28.5; END_IF;
        IF rCmdPinVoltRight_kV < 0.0 THEN rCmdPinVoltRight_kV := 0.0; ELSIF rCmdPinVoltRight_kV > 28.5 THEN rCmdPinVoltRight_kV := 28.5; END_IF;
    ELSE
        rCmdPinVoltLeft_kV := 0.0;
        rCmdPinVoltRight_kV := 0.0;
    END_IF;
ELSE
    rCmdExtA_GearPump_rpm := 0.0;
    rCmdExtA_Screw_rpm := 0.0;
    rExtA_PressErrInt := 0.0;
    rCmdExtB_GearPump_rpm := 0.0;
    rCmdExtB_Screw_rpm := 0.0;
    rExtB_PressErrInt := 0.0;
    rCmdExtC_GearPump_rpm := 0.0;
    rCmdExtC_Screw_rpm := 0.0;
    rExtC_PressErrInt := 0.0;
    rCmdExtD_GearPump_rpm := 0.0;
    rCmdExtD_Screw_rpm := 0.0;
    rExtD_PressErrInt := 0.0;
    rCmdExtE_GearPump_rpm := 0.0;
    rCmdExtE_Screw_rpm := 0.0;
    rExtE_PressErrInt := 0.0;
    rCmdExtF_GearPump_rpm := 0.0;
    rCmdExtF_Screw_rpm := 0.0;
    rExtF_PressErrInt := 0.0;
    rCmdExtG_GearPump_rpm := 0.0;
    rCmdExtG_Screw_rpm := 0.0;
    rExtG_PressErrInt := 0.0;
    rCmdChillRollSpeed_mpm := 0.0;
    rCmdVacBlowerSpeed_pct := 0.0;
    rCmdVacBleedValve_pct := 100.0;
    rCmdChillWaterValve_pct := 25.0;
    rCmdPinVoltLeft_kV := 0.0;
    rCmdPinVoltRight_kV := 0.0;
END_IF;

(* ============================================================================================================ *)
(* 3.3: 64-BOLT CROSS-DIRECTION (CD) AUTOMATIC DIE LIP THERMAL EXPANSION CONTROLLER (BOLTS 01..64) *)
(* ============================================================================================================ *)
rTmpSum := 0.0;
rCdProfileMaxErr_um := 0.0;
FOR iIdx := 1 TO 64 DO
    rTmpSum := rTmpSum + arCdGaugeLane_um[iIdx];
    IF ABS(arCdGaugeLane_um[iIdx] - rTargetThickness_um) > rCdProfileMaxErr_um THEN
        rCdProfileMaxErr_um := ABS(arCdGaugeLane_um[iIdx] - rTargetThickness_um);
    END_IF;
END_FOR;
rCdProfileMean_um := rTmpSum / 64.0;
rTmpVar := 0.0;
FOR iIdx := 1 TO 64 DO
    rTmpVar := rTmpVar + ((arCdGaugeLane_um[iIdx] - rCdProfileMean_um) * (arCdGaugeLane_um[iIdx] - rCdProfileMean_um));
END_FOR;
rTmpStd := SQRT(rTmpVar / 63.0);
IF rCdProfileMean_um > 1.0 THEN
    rCdProfile2Sigma_pct := (2.0 * rTmpStd / rCdProfileMean_um) * 100.0;
ELSE
    rCdProfile2Sigma_pct := 0.0;
END_IF;

(* Step 3.3.2: Explicit Unrolled 64-Bolt Spatial Decoupling, Anti-Windup PID & Thermal State Estimation *)
nBoltFaultCount := 0;
IF (ePackML_State = 6) AND bAutoDieBoltEnable AND (NOT bSafetyTripActive) THEN
    rTmpSum := 0.0;
    (* Bolt 01 (Pitch   0.00 [mm]): 5-Point Thermal Decoupling + PID + Lip Deflection [um] *)
    rTmpLaneErr := (arCdGaugeLane_um[1] - rCdProfileMean_um) * 0.72;
    arBoltErr_um[1] := (rBoltKernel_Center*rTmpLaneErr) - (rBoltKernel_Adj1*((arCdGaugeLane_um[1]-rCdProfileMean_um)+(arCdGaugeLane_um[2]-rCdProfileMean_um))) - (rBoltKernel_Adj2*((arCdGaugeLane_um[1]-rCdProfileMean_um)+(arCdGaugeLane_um[3]-rCdProfileMean_um)));
    IF ABS(arBoltErr_um[1]) < rBoltDeadband_um THEN arBoltErr_um[1] := 0.0; END_IF;
    abBoltFault[1] := ((arCmdDieBoltDuty_pct[1] > 25.0) AND (arDieBoltCurrentFb_A[1] < 0.15)) OR (arDieBoltCurrentFb_A[1] > 6.50) OR (arDieBoltTempFb_C[1] > 315.0);
    IF NOT abBoltFault[1] THEN
        arBoltIntegral[1] := arBoltIntegral[1] + (rBoltKi * arBoltErr_um[1] * rDt_s);
        IF arBoltIntegral[1] > 35.0 THEN arBoltIntegral[1] := 35.0; ELSIF arBoltIntegral[1] < -35.0 THEN arBoltIntegral[1] := -35.0; END_IF;
        arBoltRawDuty_pct[1] := rBoltBiasBase_pct + arU_Control[4] + (rBoltKp * arBoltErr_um[1]) + arBoltIntegral[1] + (rBoltKd * (arBoltErr_um[1] - arBoltPrevErr_um[1]) / rDt_s);
    ELSE
        arBoltRawDuty_pct[1] := 0.0;
        nBoltFaultCount := nBoltFaultCount + 1;
    END_IF;
    arBoltPrevErr_um[1] := arBoltErr_um[1];
    IF arBoltRawDuty_pct[1] > 100.0 THEN arBoltRawDuty_pct[1] := 100.0; ELSIF arBoltRawDuty_pct[1] < 0.0 THEN arBoltRawDuty_pct[1] := 0.0; END_IF;
    arBoltThermalState_C[1] := arBoltThermalState_C[1] + (rDt_s/rBoltThermalTimeConst_s)*((rDieBodyMeanTemp_C+(0.65*arBoltRawDuty_pct[1]))-arBoltThermalState_C[1]);
    arEstDieBoltGap_um[1] := rBoltMaxLipTravel_um - ((arBoltThermalState_C[1] - rDieBodyMeanTemp_C) * 2.45);
    IF arEstDieBoltGap_um[1] < 80.0 THEN arEstDieBoltGap_um[1] := 80.0; ELSIF arEstDieBoltGap_um[1] > 650.0 THEN arEstDieBoltGap_um[1] := 650.0; END_IF;
    rTmpSum := rTmpSum + arBoltRawDuty_pct[1];
    (* Bolt 02 (Pitch  43.75 [mm]): 5-Point Thermal Decoupling + PID + Lip Deflection [um] *)
    rTmpLaneErr := (arCdGaugeLane_um[2] - rCdProfileMean_um) * 0.72;
    arBoltErr_um[2] := (rBoltKernel_Center*rTmpLaneErr) - (rBoltKernel_Adj1*((arCdGaugeLane_um[1]-rCdProfileMean_um)+(arCdGaugeLane_um[3]-rCdProfileMean_um))) - (rBoltKernel_Adj2*((arCdGaugeLane_um[1]-rCdProfileMean_um)+(arCdGaugeLane_um[4]-rCdProfileMean_um)));
    IF ABS(arBoltErr_um[2]) < rBoltDeadband_um THEN arBoltErr_um[2] := 0.0; END_IF;
    abBoltFault[2] := ((arCmdDieBoltDuty_pct[2] > 25.0) AND (arDieBoltCurrentFb_A[2] < 0.15)) OR (arDieBoltCurrentFb_A[2] > 6.50) OR (arDieBoltTempFb_C[2] > 315.0);
    IF NOT abBoltFault[2] THEN
        arBoltIntegral[2] := arBoltIntegral[2] + (rBoltKi * arBoltErr_um[2] * rDt_s);
        IF arBoltIntegral[2] > 35.0 THEN arBoltIntegral[2] := 35.0; ELSIF arBoltIntegral[2] < -35.0 THEN arBoltIntegral[2] := -35.0; END_IF;
        arBoltRawDuty_pct[2] := rBoltBiasBase_pct + arU_Control[4] + (rBoltKp * arBoltErr_um[2]) + arBoltIntegral[2] + (rBoltKd * (arBoltErr_um[2] - arBoltPrevErr_um[2]) / rDt_s);
    ELSE
        arBoltRawDuty_pct[2] := 0.0;
        nBoltFaultCount := nBoltFaultCount + 1;
    END_IF;
    arBoltPrevErr_um[2] := arBoltErr_um[2];
    IF arBoltRawDuty_pct[2] > 100.0 THEN arBoltRawDuty_pct[2] := 100.0; ELSIF arBoltRawDuty_pct[2] < 0.0 THEN arBoltRawDuty_pct[2] := 0.0; END_IF;
    arBoltThermalState_C[2] := arBoltThermalState_C[2] + (rDt_s/rBoltThermalTimeConst_s)*((rDieBodyMeanTemp_C+(0.65*arBoltRawDuty_pct[2]))-arBoltThermalState_C[2]);
    arEstDieBoltGap_um[2] := rBoltMaxLipTravel_um - ((arBoltThermalState_C[2] - rDieBodyMeanTemp_C) * 2.45);
    IF arEstDieBoltGap_um[2] < 80.0 THEN arEstDieBoltGap_um[2] := 80.0; ELSIF arEstDieBoltGap_um[2] > 650.0 THEN arEstDieBoltGap_um[2] := 650.0; END_IF;
    rTmpSum := rTmpSum + arBoltRawDuty_pct[2];
    (* Bolt 03 (Pitch  87.50 [mm]): 5-Point Thermal Decoupling + PID + Lip Deflection [um] *)
    rTmpLaneErr := (arCdGaugeLane_um[3] - rCdProfileMean_um) * 0.72;
    arBoltErr_um[3] := (rBoltKernel_Center*rTmpLaneErr) - (rBoltKernel_Adj1*((arCdGaugeLane_um[2]-rCdProfileMean_um)+(arCdGaugeLane_um[4]-rCdProfileMean_um))) - (rBoltKernel_Adj2*((arCdGaugeLane_um[1]-rCdProfileMean_um)+(arCdGaugeLane_um[5]-rCdProfileMean_um)));
    IF ABS(arBoltErr_um[3]) < rBoltDeadband_um THEN arBoltErr_um[3] := 0.0; END_IF;
    abBoltFault[3] := ((arCmdDieBoltDuty_pct[3] > 25.0) AND (arDieBoltCurrentFb_A[3] < 0.15)) OR (arDieBoltCurrentFb_A[3] > 6.50) OR (arDieBoltTempFb_C[3] > 315.0);
    IF NOT abBoltFault[3] THEN
        arBoltIntegral[3] := arBoltIntegral[3] + (rBoltKi * arBoltErr_um[3] * rDt_s);
        IF arBoltIntegral[3] > 35.0 THEN arBoltIntegral[3] := 35.0; ELSIF arBoltIntegral[3] < -35.0 THEN arBoltIntegral[3] := -35.0; END_IF;
        arBoltRawDuty_pct[3] := rBoltBiasBase_pct + arU_Control[4] + (rBoltKp * arBoltErr_um[3]) + arBoltIntegral[3] + (rBoltKd * (arBoltErr_um[3] - arBoltPrevErr_um[3]) / rDt_s);
    ELSE
        arBoltRawDuty_pct[3] := 0.0;
        nBoltFaultCount := nBoltFaultCount + 1;
    END_IF;
    arBoltPrevErr_um[3] := arBoltErr_um[3];
    IF arBoltRawDuty_pct[3] > 100.0 THEN arBoltRawDuty_pct[3] := 100.0; ELSIF arBoltRawDuty_pct[3] < 0.0 THEN arBoltRawDuty_pct[3] := 0.0; END_IF;
    arBoltThermalState_C[3] := arBoltThermalState_C[3] + (rDt_s/rBoltThermalTimeConst_s)*((rDieBodyMeanTemp_C+(0.65*arBoltRawDuty_pct[3]))-arBoltThermalState_C[3]);
    arEstDieBoltGap_um[3] := rBoltMaxLipTravel_um - ((arBoltThermalState_C[3] - rDieBodyMeanTemp_C) * 2.45);
    IF arEstDieBoltGap_um[3] < 80.0 THEN arEstDieBoltGap_um[3] := 80.0; ELSIF arEstDieBoltGap_um[3] > 650.0 THEN arEstDieBoltGap_um[3] := 650.0; END_IF;
    rTmpSum := rTmpSum + arBoltRawDuty_pct[3];
    (* Bolt 04 (Pitch 131.25 [mm]): 5-Point Thermal Decoupling + PID + Lip Deflection [um] *)
    rTmpLaneErr := (arCdGaugeLane_um[4] - rCdProfileMean_um) * 0.72;
    arBoltErr_um[4] := (rBoltKernel_Center*rTmpLaneErr) - (rBoltKernel_Adj1*((arCdGaugeLane_um[3]-rCdProfileMean_um)+(arCdGaugeLane_um[5]-rCdProfileMean_um))) - (rBoltKernel_Adj2*((arCdGaugeLane_um[2]-rCdProfileMean_um)+(arCdGaugeLane_um[6]-rCdProfileMean_um)));
    IF ABS(arBoltErr_um[4]) < rBoltDeadband_um THEN arBoltErr_um[4] := 0.0; END_IF;
    abBoltFault[4] := ((arCmdDieBoltDuty_pct[4] > 25.0) AND (arDieBoltCurrentFb_A[4] < 0.15)) OR (arDieBoltCurrentFb_A[4] > 6.50) OR (arDieBoltTempFb_C[4] > 315.0);
    IF NOT abBoltFault[4] THEN
        arBoltIntegral[4] := arBoltIntegral[4] + (rBoltKi * arBoltErr_um[4] * rDt_s);
        IF arBoltIntegral[4] > 35.0 THEN arBoltIntegral[4] := 35.0; ELSIF arBoltIntegral[4] < -35.0 THEN arBoltIntegral[4] := -35.0; END_IF;
        arBoltRawDuty_pct[4] := rBoltBiasBase_pct + arU_Control[4] + (rBoltKp * arBoltErr_um[4]) + arBoltIntegral[4] + (rBoltKd * (arBoltErr_um[4] - arBoltPrevErr_um[4]) / rDt_s);
    ELSE
        arBoltRawDuty_pct[4] := 0.0;
        nBoltFaultCount := nBoltFaultCount + 1;
    END_IF;
    arBoltPrevErr_um[4] := arBoltErr_um[4];
    IF arBoltRawDuty_pct[4] > 100.0 THEN arBoltRawDuty_pct[4] := 100.0; ELSIF arBoltRawDuty_pct[4] < 0.0 THEN arBoltRawDuty_pct[4] := 0.0; END_IF;
    arBoltThermalState_C[4] := arBoltThermalState_C[4] + (rDt_s/rBoltThermalTimeConst_s)*((rDieBodyMeanTemp_C+(0.65*arBoltRawDuty_pct[4]))-arBoltThermalState_C[4]);
    arEstDieBoltGap_um[4] := rBoltMaxLipTravel_um - ((arBoltThermalState_C[4] - rDieBodyMeanTemp_C) * 2.45);
    IF arEstDieBoltGap_um[4] < 80.0 THEN arEstDieBoltGap_um[4] := 80.0; ELSIF arEstDieBoltGap_um[4] > 650.0 THEN arEstDieBoltGap_um[4] := 650.0; END_IF;
    rTmpSum := rTmpSum + arBoltRawDuty_pct[4];
    (* Bolt 05 (Pitch 175.00 [mm]): 5-Point Thermal Decoupling + PID + Lip Deflection [um] *)
    rTmpLaneErr := (arCdGaugeLane_um[5] - rCdProfileMean_um) * 1.00;
    arBoltErr_um[5] := (rBoltKernel_Center*rTmpLaneErr) - (rBoltKernel_Adj1*((arCdGaugeLane_um[4]-rCdProfileMean_um)+(arCdGaugeLane_um[6]-rCdProfileMean_um))) - (rBoltKernel_Adj2*((arCdGaugeLane_um[3]-rCdProfileMean_um)+(arCdGaugeLane_um[7]-rCdProfileMean_um)));
    IF ABS(arBoltErr_um[5]) < rBoltDeadband_um THEN arBoltErr_um[5] := 0.0; END_IF;
    abBoltFault[5] := ((arCmdDieBoltDuty_pct[5] > 25.0) AND (arDieBoltCurrentFb_A[5] < 0.15)) OR (arDieBoltCurrentFb_A[5] > 6.50) OR (arDieBoltTempFb_C[5] > 315.0);
    IF NOT abBoltFault[5] THEN
        arBoltIntegral[5] := arBoltIntegral[5] + (rBoltKi * arBoltErr_um[5] * rDt_s);
        IF arBoltIntegral[5] > 35.0 THEN arBoltIntegral[5] := 35.0; ELSIF arBoltIntegral[5] < -35.0 THEN arBoltIntegral[5] := -35.0; END_IF;
        arBoltRawDuty_pct[5] := rBoltBiasBase_pct + arU_Control[4] + (rBoltKp * arBoltErr_um[5]) + arBoltIntegral[5] + (rBoltKd * (arBoltErr_um[5] - arBoltPrevErr_um[5]) / rDt_s);
    ELSE
        arBoltRawDuty_pct[5] := 0.0;
        nBoltFaultCount := nBoltFaultCount + 1;
    END_IF;
    arBoltPrevErr_um[5] := arBoltErr_um[5];
    IF arBoltRawDuty_pct[5] > 100.0 THEN arBoltRawDuty_pct[5] := 100.0; ELSIF arBoltRawDuty_pct[5] < 0.0 THEN arBoltRawDuty_pct[5] := 0.0; END_IF;
    arBoltThermalState_C[5] := arBoltThermalState_C[5] + (rDt_s/rBoltThermalTimeConst_s)*((rDieBodyMeanTemp_C+(0.65*arBoltRawDuty_pct[5]))-arBoltThermalState_C[5]);
    arEstDieBoltGap_um[5] := rBoltMaxLipTravel_um - ((arBoltThermalState_C[5] - rDieBodyMeanTemp_C) * 2.45);
    IF arEstDieBoltGap_um[5] < 80.0 THEN arEstDieBoltGap_um[5] := 80.0; ELSIF arEstDieBoltGap_um[5] > 650.0 THEN arEstDieBoltGap_um[5] := 650.0; END_IF;
    rTmpSum := rTmpSum + arBoltRawDuty_pct[5];
    (* Bolt 06 (Pitch 218.75 [mm]): 5-Point Thermal Decoupling + PID + Lip Deflection [um] *)
    rTmpLaneErr := (arCdGaugeLane_um[6] - rCdProfileMean_um) * 1.00;
    arBoltErr_um[6] := (rBoltKernel_Center*rTmpLaneErr) - (rBoltKernel_Adj1*((arCdGaugeLane_um[5]-rCdProfileMean_um)+(arCdGaugeLane_um[7]-rCdProfileMean_um))) - (rBoltKernel_Adj2*((arCdGaugeLane_um[4]-rCdProfileMean_um)+(arCdGaugeLane_um[8]-rCdProfileMean_um)));
    IF ABS(arBoltErr_um[6]) < rBoltDeadband_um THEN arBoltErr_um[6] := 0.0; END_IF;
    abBoltFault[6] := ((arCmdDieBoltDuty_pct[6] > 25.0) AND (arDieBoltCurrentFb_A[6] < 0.15)) OR (arDieBoltCurrentFb_A[6] > 6.50) OR (arDieBoltTempFb_C[6] > 315.0);
    IF NOT abBoltFault[6] THEN
        arBoltIntegral[6] := arBoltIntegral[6] + (rBoltKi * arBoltErr_um[6] * rDt_s);
        IF arBoltIntegral[6] > 35.0 THEN arBoltIntegral[6] := 35.0; ELSIF arBoltIntegral[6] < -35.0 THEN arBoltIntegral[6] := -35.0; END_IF;
        arBoltRawDuty_pct[6] := rBoltBiasBase_pct + arU_Control[4] + (rBoltKp * arBoltErr_um[6]) + arBoltIntegral[6] + (rBoltKd * (arBoltErr_um[6] - arBoltPrevErr_um[6]) / rDt_s);
    ELSE
        arBoltRawDuty_pct[6] := 0.0;
        nBoltFaultCount := nBoltFaultCount + 1;
    END_IF;
    arBoltPrevErr_um[6] := arBoltErr_um[6];
    IF arBoltRawDuty_pct[6] > 100.0 THEN arBoltRawDuty_pct[6] := 100.0; ELSIF arBoltRawDuty_pct[6] < 0.0 THEN arBoltRawDuty_pct[6] := 0.0; END_IF;
    arBoltThermalState_C[6] := arBoltThermalState_C[6] + (rDt_s/rBoltThermalTimeConst_s)*((rDieBodyMeanTemp_C+(0.65*arBoltRawDuty_pct[6]))-arBoltThermalState_C[6]);
    arEstDieBoltGap_um[6] := rBoltMaxLipTravel_um - ((arBoltThermalState_C[6] - rDieBodyMeanTemp_C) * 2.45);
    IF arEstDieBoltGap_um[6] < 80.0 THEN arEstDieBoltGap_um[6] := 80.0; ELSIF arEstDieBoltGap_um[6] > 650.0 THEN arEstDieBoltGap_um[6] := 650.0; END_IF;
    rTmpSum := rTmpSum + arBoltRawDuty_pct[6];
    (* Bolt 07 (Pitch 262.50 [mm]): 5-Point Thermal Decoupling + PID + Lip Deflection [um] *)
    rTmpLaneErr := (arCdGaugeLane_um[7] - rCdProfileMean_um) * 1.00;
    arBoltErr_um[7] := (rBoltKernel_Center*rTmpLaneErr) - (rBoltKernel_Adj1*((arCdGaugeLane_um[6]-rCdProfileMean_um)+(arCdGaugeLane_um[8]-rCdProfileMean_um))) - (rBoltKernel_Adj2*((arCdGaugeLane_um[5]-rCdProfileMean_um)+(arCdGaugeLane_um[9]-rCdProfileMean_um)));
    IF ABS(arBoltErr_um[7]) < rBoltDeadband_um THEN arBoltErr_um[7] := 0.0; END_IF;
    abBoltFault[7] := ((arCmdDieBoltDuty_pct[7] > 25.0) AND (arDieBoltCurrentFb_A[7] < 0.15)) OR (arDieBoltCurrentFb_A[7] > 6.50) OR (arDieBoltTempFb_C[7] > 315.0);
    IF NOT abBoltFault[7] THEN
        arBoltIntegral[7] := arBoltIntegral[7] + (rBoltKi * arBoltErr_um[7] * rDt_s);
        IF arBoltIntegral[7] > 35.0 THEN arBoltIntegral[7] := 35.0; ELSIF arBoltIntegral[7] < -35.0 THEN arBoltIntegral[7] := -35.0; END_IF;
        arBoltRawDuty_pct[7] := rBoltBiasBase_pct + arU_Control[4] + (rBoltKp * arBoltErr_um[7]) + arBoltIntegral[7] + (rBoltKd * (arBoltErr_um[7] - arBoltPrevErr_um[7]) / rDt_s);
    ELSE
        arBoltRawDuty_pct[7] := 0.0;
        nBoltFaultCount := nBoltFaultCount + 1;
    END_IF;
    arBoltPrevErr_um[7] := arBoltErr_um[7];
    IF arBoltRawDuty_pct[7] > 100.0 THEN arBoltRawDuty_pct[7] := 100.0; ELSIF arBoltRawDuty_pct[7] < 0.0 THEN arBoltRawDuty_pct[7] := 0.0; END_IF;
    arBoltThermalState_C[7] := arBoltThermalState_C[7] + (rDt_s/rBoltThermalTimeConst_s)*((rDieBodyMeanTemp_C+(0.65*arBoltRawDuty_pct[7]))-arBoltThermalState_C[7]);
    arEstDieBoltGap_um[7] := rBoltMaxLipTravel_um - ((arBoltThermalState_C[7] - rDieBodyMeanTemp_C) * 2.45);
    IF arEstDieBoltGap_um[7] < 80.0 THEN arEstDieBoltGap_um[7] := 80.0; ELSIF arEstDieBoltGap_um[7] > 650.0 THEN arEstDieBoltGap_um[7] := 650.0; END_IF;
    rTmpSum := rTmpSum + arBoltRawDuty_pct[7];
    (* Bolt 08 (Pitch 306.25 [mm]): 5-Point Thermal Decoupling + PID + Lip Deflection [um] *)
    rTmpLaneErr := (arCdGaugeLane_um[8] - rCdProfileMean_um) * 1.00;
    arBoltErr_um[8] := (rBoltKernel_Center*rTmpLaneErr) - (rBoltKernel_Adj1*((arCdGaugeLane_um[7]-rCdProfileMean_um)+(arCdGaugeLane_um[9]-rCdProfileMean_um))) - (rBoltKernel_Adj2*((arCdGaugeLane_um[6]-rCdProfileMean_um)+(arCdGaugeLane_um[10]-rCdProfileMean_um)));
    IF ABS(arBoltErr_um[8]) < rBoltDeadband_um THEN arBoltErr_um[8] := 0.0; END_IF;
    abBoltFault[8] := ((arCmdDieBoltDuty_pct[8] > 25.0) AND (arDieBoltCurrentFb_A[8] < 0.15)) OR (arDieBoltCurrentFb_A[8] > 6.50) OR (arDieBoltTempFb_C[8] > 315.0);
    IF NOT abBoltFault[8] THEN
        arBoltIntegral[8] := arBoltIntegral[8] + (rBoltKi * arBoltErr_um[8] * rDt_s);
        IF arBoltIntegral[8] > 35.0 THEN arBoltIntegral[8] := 35.0; ELSIF arBoltIntegral[8] < -35.0 THEN arBoltIntegral[8] := -35.0; END_IF;
        arBoltRawDuty_pct[8] := rBoltBiasBase_pct + arU_Control[4] + (rBoltKp * arBoltErr_um[8]) + arBoltIntegral[8] + (rBoltKd * (arBoltErr_um[8] - arBoltPrevErr_um[8]) / rDt_s);
    ELSE
        arBoltRawDuty_pct[8] := 0.0;
        nBoltFaultCount := nBoltFaultCount + 1;
    END_IF;
    arBoltPrevErr_um[8] := arBoltErr_um[8];
    IF arBoltRawDuty_pct[8] > 100.0 THEN arBoltRawDuty_pct[8] := 100.0; ELSIF arBoltRawDuty_pct[8] < 0.0 THEN arBoltRawDuty_pct[8] := 0.0; END_IF;
    arBoltThermalState_C[8] := arBoltThermalState_C[8] + (rDt_s/rBoltThermalTimeConst_s)*((rDieBodyMeanTemp_C+(0.65*arBoltRawDuty_pct[8]))-arBoltThermalState_C[8]);
    arEstDieBoltGap_um[8] := rBoltMaxLipTravel_um - ((arBoltThermalState_C[8] - rDieBodyMeanTemp_C) * 2.45);
    IF arEstDieBoltGap_um[8] < 80.0 THEN arEstDieBoltGap_um[8] := 80.0; ELSIF arEstDieBoltGap_um[8] > 650.0 THEN arEstDieBoltGap_um[8] := 650.0; END_IF;
    rTmpSum := rTmpSum + arBoltRawDuty_pct[8];
    (* Bolt 09 (Pitch 350.00 [mm]): 5-Point Thermal Decoupling + PID + Lip Deflection [um] *)
    rTmpLaneErr := (arCdGaugeLane_um[9] - rCdProfileMean_um) * 1.00;
    arBoltErr_um[9] := (rBoltKernel_Center*rTmpLaneErr) - (rBoltKernel_Adj1*((arCdGaugeLane_um[8]-rCdProfileMean_um)+(arCdGaugeLane_um[10]-rCdProfileMean_um))) - (rBoltKernel_Adj2*((arCdGaugeLane_um[7]-rCdProfileMean_um)+(arCdGaugeLane_um[11]-rCdProfileMean_um)));
    IF ABS(arBoltErr_um[9]) < rBoltDeadband_um THEN arBoltErr_um[9] := 0.0; END_IF;
    abBoltFault[9] := ((arCmdDieBoltDuty_pct[9] > 25.0) AND (arDieBoltCurrentFb_A[9] < 0.15)) OR (arDieBoltCurrentFb_A[9] > 6.50) OR (arDieBoltTempFb_C[9] > 315.0);
    IF NOT abBoltFault[9] THEN
        arBoltIntegral[9] := arBoltIntegral[9] + (rBoltKi * arBoltErr_um[9] * rDt_s);
        IF arBoltIntegral[9] > 35.0 THEN arBoltIntegral[9] := 35.0; ELSIF arBoltIntegral[9] < -35.0 THEN arBoltIntegral[9] := -35.0; END_IF;
        arBoltRawDuty_pct[9] := rBoltBiasBase_pct + arU_Control[4] + (rBoltKp * arBoltErr_um[9]) + arBoltIntegral[9] + (rBoltKd * (arBoltErr_um[9] - arBoltPrevErr_um[9]) / rDt_s);
    ELSE
        arBoltRawDuty_pct[9] := 0.0;
        nBoltFaultCount := nBoltFaultCount + 1;
    END_IF;
    arBoltPrevErr_um[9] := arBoltErr_um[9];
    IF arBoltRawDuty_pct[9] > 100.0 THEN arBoltRawDuty_pct[9] := 100.0; ELSIF arBoltRawDuty_pct[9] < 0.0 THEN arBoltRawDuty_pct[9] := 0.0; END_IF;
    arBoltThermalState_C[9] := arBoltThermalState_C[9] + (rDt_s/rBoltThermalTimeConst_s)*((rDieBodyMeanTemp_C+(0.65*arBoltRawDuty_pct[9]))-arBoltThermalState_C[9]);
    arEstDieBoltGap_um[9] := rBoltMaxLipTravel_um - ((arBoltThermalState_C[9] - rDieBodyMeanTemp_C) * 2.45);
    IF arEstDieBoltGap_um[9] < 80.0 THEN arEstDieBoltGap_um[9] := 80.0; ELSIF arEstDieBoltGap_um[9] > 650.0 THEN arEstDieBoltGap_um[9] := 650.0; END_IF;
    rTmpSum := rTmpSum + arBoltRawDuty_pct[9];
    (* Bolt 10 (Pitch 393.75 [mm]): 5-Point Thermal Decoupling + PID + Lip Deflection [um] *)
    rTmpLaneErr := (arCdGaugeLane_um[10] - rCdProfileMean_um) * 1.00;
    arBoltErr_um[10] := (rBoltKernel_Center*rTmpLaneErr) - (rBoltKernel_Adj1*((arCdGaugeLane_um[9]-rCdProfileMean_um)+(arCdGaugeLane_um[11]-rCdProfileMean_um))) - (rBoltKernel_Adj2*((arCdGaugeLane_um[8]-rCdProfileMean_um)+(arCdGaugeLane_um[12]-rCdProfileMean_um)));
    IF ABS(arBoltErr_um[10]) < rBoltDeadband_um THEN arBoltErr_um[10] := 0.0; END_IF;
    abBoltFault[10] := ((arCmdDieBoltDuty_pct[10] > 25.0) AND (arDieBoltCurrentFb_A[10] < 0.15)) OR (arDieBoltCurrentFb_A[10] > 6.50) OR (arDieBoltTempFb_C[10] > 315.0);
    IF NOT abBoltFault[10] THEN
        arBoltIntegral[10] := arBoltIntegral[10] + (rBoltKi * arBoltErr_um[10] * rDt_s);
        IF arBoltIntegral[10] > 35.0 THEN arBoltIntegral[10] := 35.0; ELSIF arBoltIntegral[10] < -35.0 THEN arBoltIntegral[10] := -35.0; END_IF;
        arBoltRawDuty_pct[10] := rBoltBiasBase_pct + arU_Control[4] + (rBoltKp * arBoltErr_um[10]) + arBoltIntegral[10] + (rBoltKd * (arBoltErr_um[10] - arBoltPrevErr_um[10]) / rDt_s);
    ELSE
        arBoltRawDuty_pct[10] := 0.0;
        nBoltFaultCount := nBoltFaultCount + 1;
    END_IF;
    arBoltPrevErr_um[10] := arBoltErr_um[10];
    IF arBoltRawDuty_pct[10] > 100.0 THEN arBoltRawDuty_pct[10] := 100.0; ELSIF arBoltRawDuty_pct[10] < 0.0 THEN arBoltRawDuty_pct[10] := 0.0; END_IF;
    arBoltThermalState_C[10] := arBoltThermalState_C[10] + (rDt_s/rBoltThermalTimeConst_s)*((rDieBodyMeanTemp_C+(0.65*arBoltRawDuty_pct[10]))-arBoltThermalState_C[10]);
    arEstDieBoltGap_um[10] := rBoltMaxLipTravel_um - ((arBoltThermalState_C[10] - rDieBodyMeanTemp_C) * 2.45);
    IF arEstDieBoltGap_um[10] < 80.0 THEN arEstDieBoltGap_um[10] := 80.0; ELSIF arEstDieBoltGap_um[10] > 650.0 THEN arEstDieBoltGap_um[10] := 650.0; END_IF;
    rTmpSum := rTmpSum + arBoltRawDuty_pct[10];
    (* Bolt 11 (Pitch 437.50 [mm]): 5-Point Thermal Decoupling + PID + Lip Deflection [um] *)
    rTmpLaneErr := (arCdGaugeLane_um[11] - rCdProfileMean_um) * 1.00;
    arBoltErr_um[11] := (rBoltKernel_Center*rTmpLaneErr) - (rBoltKernel_Adj1*((arCdGaugeLane_um[10]-rCdProfileMean_um)+(arCdGaugeLane_um[12]-rCdProfileMean_um))) - (rBoltKernel_Adj2*((arCdGaugeLane_um[9]-rCdProfileMean_um)+(arCdGaugeLane_um[13]-rCdProfileMean_um)));
    IF ABS(arBoltErr_um[11]) < rBoltDeadband_um THEN arBoltErr_um[11] := 0.0; END_IF;
    abBoltFault[11] := ((arCmdDieBoltDuty_pct[11] > 25.0) AND (arDieBoltCurrentFb_A[11] < 0.15)) OR (arDieBoltCurrentFb_A[11] > 6.50) OR (arDieBoltTempFb_C[11] > 315.0);
    IF NOT abBoltFault[11] THEN
        arBoltIntegral[11] := arBoltIntegral[11] + (rBoltKi * arBoltErr_um[11] * rDt_s);
        IF arBoltIntegral[11] > 35.0 THEN arBoltIntegral[11] := 35.0; ELSIF arBoltIntegral[11] < -35.0 THEN arBoltIntegral[11] := -35.0; END_IF;
        arBoltRawDuty_pct[11] := rBoltBiasBase_pct + arU_Control[4] + (rBoltKp * arBoltErr_um[11]) + arBoltIntegral[11] + (rBoltKd * (arBoltErr_um[11] - arBoltPrevErr_um[11]) / rDt_s);
    ELSE
        arBoltRawDuty_pct[11] := 0.0;
        nBoltFaultCount := nBoltFaultCount + 1;
    END_IF;
    arBoltPrevErr_um[11] := arBoltErr_um[11];
    IF arBoltRawDuty_pct[11] > 100.0 THEN arBoltRawDuty_pct[11] := 100.0; ELSIF arBoltRawDuty_pct[11] < 0.0 THEN arBoltRawDuty_pct[11] := 0.0; END_IF;
    arBoltThermalState_C[11] := arBoltThermalState_C[11] + (rDt_s/rBoltThermalTimeConst_s)*((rDieBodyMeanTemp_C+(0.65*arBoltRawDuty_pct[11]))-arBoltThermalState_C[11]);
    arEstDieBoltGap_um[11] := rBoltMaxLipTravel_um - ((arBoltThermalState_C[11] - rDieBodyMeanTemp_C) * 2.45);
    IF arEstDieBoltGap_um[11] < 80.0 THEN arEstDieBoltGap_um[11] := 80.0; ELSIF arEstDieBoltGap_um[11] > 650.0 THEN arEstDieBoltGap_um[11] := 650.0; END_IF;
    rTmpSum := rTmpSum + arBoltRawDuty_pct[11];
    (* Bolt 12 (Pitch 481.25 [mm]): 5-Point Thermal Decoupling + PID + Lip Deflection [um] *)
    rTmpLaneErr := (arCdGaugeLane_um[12] - rCdProfileMean_um) * 1.00;
    arBoltErr_um[12] := (rBoltKernel_Center*rTmpLaneErr) - (rBoltKernel_Adj1*((arCdGaugeLane_um[11]-rCdProfileMean_um)+(arCdGaugeLane_um[13]-rCdProfileMean_um))) - (rBoltKernel_Adj2*((arCdGaugeLane_um[10]-rCdProfileMean_um)+(arCdGaugeLane_um[14]-rCdProfileMean_um)));
    IF ABS(arBoltErr_um[12]) < rBoltDeadband_um THEN arBoltErr_um[12] := 0.0; END_IF;
    abBoltFault[12] := ((arCmdDieBoltDuty_pct[12] > 25.0) AND (arDieBoltCurrentFb_A[12] < 0.15)) OR (arDieBoltCurrentFb_A[12] > 6.50) OR (arDieBoltTempFb_C[12] > 315.0);
    IF NOT abBoltFault[12] THEN
        arBoltIntegral[12] := arBoltIntegral[12] + (rBoltKi * arBoltErr_um[12] * rDt_s);
        IF arBoltIntegral[12] > 35.0 THEN arBoltIntegral[12] := 35.0; ELSIF arBoltIntegral[12] < -35.0 THEN arBoltIntegral[12] := -35.0; END_IF;
        arBoltRawDuty_pct[12] := rBoltBiasBase_pct + arU_Control[4] + (rBoltKp * arBoltErr_um[12]) + arBoltIntegral[12] + (rBoltKd * (arBoltErr_um[12] - arBoltPrevErr_um[12]) / rDt_s);
    ELSE
        arBoltRawDuty_pct[12] := 0.0;
        nBoltFaultCount := nBoltFaultCount + 1;
    END_IF;
    arBoltPrevErr_um[12] := arBoltErr_um[12];
    IF arBoltRawDuty_pct[12] > 100.0 THEN arBoltRawDuty_pct[12] := 100.0; ELSIF arBoltRawDuty_pct[12] < 0.0 THEN arBoltRawDuty_pct[12] := 0.0; END_IF;
    arBoltThermalState_C[12] := arBoltThermalState_C[12] + (rDt_s/rBoltThermalTimeConst_s)*((rDieBodyMeanTemp_C+(0.65*arBoltRawDuty_pct[12]))-arBoltThermalState_C[12]);
    arEstDieBoltGap_um[12] := rBoltMaxLipTravel_um - ((arBoltThermalState_C[12] - rDieBodyMeanTemp_C) * 2.45);
    IF arEstDieBoltGap_um[12] < 80.0 THEN arEstDieBoltGap_um[12] := 80.0; ELSIF arEstDieBoltGap_um[12] > 650.0 THEN arEstDieBoltGap_um[12] := 650.0; END_IF;
    rTmpSum := rTmpSum + arBoltRawDuty_pct[12];
    (* Bolt 13 (Pitch 525.00 [mm]): 5-Point Thermal Decoupling + PID + Lip Deflection [um] *)
    rTmpLaneErr := (arCdGaugeLane_um[13] - rCdProfileMean_um) * 1.00;
    arBoltErr_um[13] := (rBoltKernel_Center*rTmpLaneErr) - (rBoltKernel_Adj1*((arCdGaugeLane_um[12]-rCdProfileMean_um)+(arCdGaugeLane_um[14]-rCdProfileMean_um))) - (rBoltKernel_Adj2*((arCdGaugeLane_um[11]-rCdProfileMean_um)+(arCdGaugeLane_um[15]-rCdProfileMean_um)));
    IF ABS(arBoltErr_um[13]) < rBoltDeadband_um THEN arBoltErr_um[13] := 0.0; END_IF;
    abBoltFault[13] := ((arCmdDieBoltDuty_pct[13] > 25.0) AND (arDieBoltCurrentFb_A[13] < 0.15)) OR (arDieBoltCurrentFb_A[13] > 6.50) OR (arDieBoltTempFb_C[13] > 315.0);
    IF NOT abBoltFault[13] THEN
        arBoltIntegral[13] := arBoltIntegral[13] + (rBoltKi * arBoltErr_um[13] * rDt_s);
        IF arBoltIntegral[13] > 35.0 THEN arBoltIntegral[13] := 35.0; ELSIF arBoltIntegral[13] < -35.0 THEN arBoltIntegral[13] := -35.0; END_IF;
        arBoltRawDuty_pct[13] := rBoltBiasBase_pct + arU_Control[4] + (rBoltKp * arBoltErr_um[13]) + arBoltIntegral[13] + (rBoltKd * (arBoltErr_um[13] - arBoltPrevErr_um[13]) / rDt_s);
    ELSE
        arBoltRawDuty_pct[13] := 0.0;
        nBoltFaultCount := nBoltFaultCount + 1;
    END_IF;
    arBoltPrevErr_um[13] := arBoltErr_um[13];
    IF arBoltRawDuty_pct[13] > 100.0 THEN arBoltRawDuty_pct[13] := 100.0; ELSIF arBoltRawDuty_pct[13] < 0.0 THEN arBoltRawDuty_pct[13] := 0.0; END_IF;
    arBoltThermalState_C[13] := arBoltThermalState_C[13] + (rDt_s/rBoltThermalTimeConst_s)*((rDieBodyMeanTemp_C+(0.65*arBoltRawDuty_pct[13]))-arBoltThermalState_C[13]);
    arEstDieBoltGap_um[13] := rBoltMaxLipTravel_um - ((arBoltThermalState_C[13] - rDieBodyMeanTemp_C) * 2.45);
    IF arEstDieBoltGap_um[13] < 80.0 THEN arEstDieBoltGap_um[13] := 80.0; ELSIF arEstDieBoltGap_um[13] > 650.0 THEN arEstDieBoltGap_um[13] := 650.0; END_IF;
    rTmpSum := rTmpSum + arBoltRawDuty_pct[13];
    (* Bolt 14 (Pitch 568.75 [mm]): 5-Point Thermal Decoupling + PID + Lip Deflection [um] *)
    rTmpLaneErr := (arCdGaugeLane_um[14] - rCdProfileMean_um) * 1.00;
    arBoltErr_um[14] := (rBoltKernel_Center*rTmpLaneErr) - (rBoltKernel_Adj1*((arCdGaugeLane_um[13]-rCdProfileMean_um)+(arCdGaugeLane_um[15]-rCdProfileMean_um))) - (rBoltKernel_Adj2*((arCdGaugeLane_um[12]-rCdProfileMean_um)+(arCdGaugeLane_um[16]-rCdProfileMean_um)));
    IF ABS(arBoltErr_um[14]) < rBoltDeadband_um THEN arBoltErr_um[14] := 0.0; END_IF;
    abBoltFault[14] := ((arCmdDieBoltDuty_pct[14] > 25.0) AND (arDieBoltCurrentFb_A[14] < 0.15)) OR (arDieBoltCurrentFb_A[14] > 6.50) OR (arDieBoltTempFb_C[14] > 315.0);
    IF NOT abBoltFault[14] THEN
        arBoltIntegral[14] := arBoltIntegral[14] + (rBoltKi * arBoltErr_um[14] * rDt_s);
        IF arBoltIntegral[14] > 35.0 THEN arBoltIntegral[14] := 35.0; ELSIF arBoltIntegral[14] < -35.0 THEN arBoltIntegral[14] := -35.0; END_IF;
        arBoltRawDuty_pct[14] := rBoltBiasBase_pct + arU_Control[4] + (rBoltKp * arBoltErr_um[14]) + arBoltIntegral[14] + (rBoltKd * (arBoltErr_um[14] - arBoltPrevErr_um[14]) / rDt_s);
    ELSE
        arBoltRawDuty_pct[14] := 0.0;
        nBoltFaultCount := nBoltFaultCount + 1;
    END_IF;
    arBoltPrevErr_um[14] := arBoltErr_um[14];
    IF arBoltRawDuty_pct[14] > 100.0 THEN arBoltRawDuty_pct[14] := 100.0; ELSIF arBoltRawDuty_pct[14] < 0.0 THEN arBoltRawDuty_pct[14] := 0.0; END_IF;
    arBoltThermalState_C[14] := arBoltThermalState_C[14] + (rDt_s/rBoltThermalTimeConst_s)*((rDieBodyMeanTemp_C+(0.65*arBoltRawDuty_pct[14]))-arBoltThermalState_C[14]);
    arEstDieBoltGap_um[14] := rBoltMaxLipTravel_um - ((arBoltThermalState_C[14] - rDieBodyMeanTemp_C) * 2.45);
    IF arEstDieBoltGap_um[14] < 80.0 THEN arEstDieBoltGap_um[14] := 80.0; ELSIF arEstDieBoltGap_um[14] > 650.0 THEN arEstDieBoltGap_um[14] := 650.0; END_IF;
    rTmpSum := rTmpSum + arBoltRawDuty_pct[14];
    (* Bolt 15 (Pitch 612.50 [mm]): 5-Point Thermal Decoupling + PID + Lip Deflection [um] *)
    rTmpLaneErr := (arCdGaugeLane_um[15] - rCdProfileMean_um) * 1.00;
    arBoltErr_um[15] := (rBoltKernel_Center*rTmpLaneErr) - (rBoltKernel_Adj1*((arCdGaugeLane_um[14]-rCdProfileMean_um)+(arCdGaugeLane_um[16]-rCdProfileMean_um))) - (rBoltKernel_Adj2*((arCdGaugeLane_um[13]-rCdProfileMean_um)+(arCdGaugeLane_um[17]-rCdProfileMean_um)));
    IF ABS(arBoltErr_um[15]) < rBoltDeadband_um THEN arBoltErr_um[15] := 0.0; END_IF;
    abBoltFault[15] := ((arCmdDieBoltDuty_pct[15] > 25.0) AND (arDieBoltCurrentFb_A[15] < 0.15)) OR (arDieBoltCurrentFb_A[15] > 6.50) OR (arDieBoltTempFb_C[15] > 315.0);
    IF NOT abBoltFault[15] THEN
        arBoltIntegral[15] := arBoltIntegral[15] + (rBoltKi * arBoltErr_um[15] * rDt_s);
        IF arBoltIntegral[15] > 35.0 THEN arBoltIntegral[15] := 35.0; ELSIF arBoltIntegral[15] < -35.0 THEN arBoltIntegral[15] := -35.0; END_IF;
        arBoltRawDuty_pct[15] := rBoltBiasBase_pct + arU_Control[4] + (rBoltKp * arBoltErr_um[15]) + arBoltIntegral[15] + (rBoltKd * (arBoltErr_um[15] - arBoltPrevErr_um[15]) / rDt_s);
    ELSE
        arBoltRawDuty_pct[15] := 0.0;
        nBoltFaultCount := nBoltFaultCount + 1;
    END_IF;
    arBoltPrevErr_um[15] := arBoltErr_um[15];
    IF arBoltRawDuty_pct[15] > 100.0 THEN arBoltRawDuty_pct[15] := 100.0; ELSIF arBoltRawDuty_pct[15] < 0.0 THEN arBoltRawDuty_pct[15] := 0.0; END_IF;
    arBoltThermalState_C[15] := arBoltThermalState_C[15] + (rDt_s/rBoltThermalTimeConst_s)*((rDieBodyMeanTemp_C+(0.65*arBoltRawDuty_pct[15]))-arBoltThermalState_C[15]);
    arEstDieBoltGap_um[15] := rBoltMaxLipTravel_um - ((arBoltThermalState_C[15] - rDieBodyMeanTemp_C) * 2.45);
    IF arEstDieBoltGap_um[15] < 80.0 THEN arEstDieBoltGap_um[15] := 80.0; ELSIF arEstDieBoltGap_um[15] > 650.0 THEN arEstDieBoltGap_um[15] := 650.0; END_IF;
    rTmpSum := rTmpSum + arBoltRawDuty_pct[15];
    (* Bolt 16 (Pitch 656.25 [mm]): 5-Point Thermal Decoupling + PID + Lip Deflection [um] *)
    rTmpLaneErr := (arCdGaugeLane_um[16] - rCdProfileMean_um) * 1.00;
    arBoltErr_um[16] := (rBoltKernel_Center*rTmpLaneErr) - (rBoltKernel_Adj1*((arCdGaugeLane_um[15]-rCdProfileMean_um)+(arCdGaugeLane_um[17]-rCdProfileMean_um))) - (rBoltKernel_Adj2*((arCdGaugeLane_um[14]-rCdProfileMean_um)+(arCdGaugeLane_um[18]-rCdProfileMean_um)));
    IF ABS(arBoltErr_um[16]) < rBoltDeadband_um THEN arBoltErr_um[16] := 0.0; END_IF;
    abBoltFault[16] := ((arCmdDieBoltDuty_pct[16] > 25.0) AND (arDieBoltCurrentFb_A[16] < 0.15)) OR (arDieBoltCurrentFb_A[16] > 6.50) OR (arDieBoltTempFb_C[16] > 315.0);
    IF NOT abBoltFault[16] THEN
        arBoltIntegral[16] := arBoltIntegral[16] + (rBoltKi * arBoltErr_um[16] * rDt_s);
        IF arBoltIntegral[16] > 35.0 THEN arBoltIntegral[16] := 35.0; ELSIF arBoltIntegral[16] < -35.0 THEN arBoltIntegral[16] := -35.0; END_IF;
        arBoltRawDuty_pct[16] := rBoltBiasBase_pct + arU_Control[4] + (rBoltKp * arBoltErr_um[16]) + arBoltIntegral[16] + (rBoltKd * (arBoltErr_um[16] - arBoltPrevErr_um[16]) / rDt_s);
    ELSE
        arBoltRawDuty_pct[16] := 0.0;
        nBoltFaultCount := nBoltFaultCount + 1;
    END_IF;
    arBoltPrevErr_um[16] := arBoltErr_um[16];
    IF arBoltRawDuty_pct[16] > 100.0 THEN arBoltRawDuty_pct[16] := 100.0; ELSIF arBoltRawDuty_pct[16] < 0.0 THEN arBoltRawDuty_pct[16] := 0.0; END_IF;
    arBoltThermalState_C[16] := arBoltThermalState_C[16] + (rDt_s/rBoltThermalTimeConst_s)*((rDieBodyMeanTemp_C+(0.65*arBoltRawDuty_pct[16]))-arBoltThermalState_C[16]);
    arEstDieBoltGap_um[16] := rBoltMaxLipTravel_um - ((arBoltThermalState_C[16] - rDieBodyMeanTemp_C) * 2.45);
    IF arEstDieBoltGap_um[16] < 80.0 THEN arEstDieBoltGap_um[16] := 80.0; ELSIF arEstDieBoltGap_um[16] > 650.0 THEN arEstDieBoltGap_um[16] := 650.0; END_IF;
    rTmpSum := rTmpSum + arBoltRawDuty_pct[16];
    (* Bolt 17 (Pitch 700.00 [mm]): 5-Point Thermal Decoupling + PID + Lip Deflection [um] *)
    rTmpLaneErr := (arCdGaugeLane_um[17] - rCdProfileMean_um) * 1.00;
    arBoltErr_um[17] := (rBoltKernel_Center*rTmpLaneErr) - (rBoltKernel_Adj1*((arCdGaugeLane_um[16]-rCdProfileMean_um)+(arCdGaugeLane_um[18]-rCdProfileMean_um))) - (rBoltKernel_Adj2*((arCdGaugeLane_um[15]-rCdProfileMean_um)+(arCdGaugeLane_um[19]-rCdProfileMean_um)));
    IF ABS(arBoltErr_um[17]) < rBoltDeadband_um THEN arBoltErr_um[17] := 0.0; END_IF;
    abBoltFault[17] := ((arCmdDieBoltDuty_pct[17] > 25.0) AND (arDieBoltCurrentFb_A[17] < 0.15)) OR (arDieBoltCurrentFb_A[17] > 6.50) OR (arDieBoltTempFb_C[17] > 315.0);
    IF NOT abBoltFault[17] THEN
        arBoltIntegral[17] := arBoltIntegral[17] + (rBoltKi * arBoltErr_um[17] * rDt_s);
        IF arBoltIntegral[17] > 35.0 THEN arBoltIntegral[17] := 35.0; ELSIF arBoltIntegral[17] < -35.0 THEN arBoltIntegral[17] := -35.0; END_IF;
        arBoltRawDuty_pct[17] := rBoltBiasBase_pct + arU_Control[4] + (rBoltKp * arBoltErr_um[17]) + arBoltIntegral[17] + (rBoltKd * (arBoltErr_um[17] - arBoltPrevErr_um[17]) / rDt_s);
    ELSE
        arBoltRawDuty_pct[17] := 0.0;
        nBoltFaultCount := nBoltFaultCount + 1;
    END_IF;
    arBoltPrevErr_um[17] := arBoltErr_um[17];
    IF arBoltRawDuty_pct[17] > 100.0 THEN arBoltRawDuty_pct[17] := 100.0; ELSIF arBoltRawDuty_pct[17] < 0.0 THEN arBoltRawDuty_pct[17] := 0.0; END_IF;
    arBoltThermalState_C[17] := arBoltThermalState_C[17] + (rDt_s/rBoltThermalTimeConst_s)*((rDieBodyMeanTemp_C+(0.65*arBoltRawDuty_pct[17]))-arBoltThermalState_C[17]);
    arEstDieBoltGap_um[17] := rBoltMaxLipTravel_um - ((arBoltThermalState_C[17] - rDieBodyMeanTemp_C) * 2.45);
    IF arEstDieBoltGap_um[17] < 80.0 THEN arEstDieBoltGap_um[17] := 80.0; ELSIF arEstDieBoltGap_um[17] > 650.0 THEN arEstDieBoltGap_um[17] := 650.0; END_IF;
    rTmpSum := rTmpSum + arBoltRawDuty_pct[17];
    (* Bolt 18 (Pitch 743.75 [mm]): 5-Point Thermal Decoupling + PID + Lip Deflection [um] *)
    rTmpLaneErr := (arCdGaugeLane_um[18] - rCdProfileMean_um) * 1.00;
    arBoltErr_um[18] := (rBoltKernel_Center*rTmpLaneErr) - (rBoltKernel_Adj1*((arCdGaugeLane_um[17]-rCdProfileMean_um)+(arCdGaugeLane_um[19]-rCdProfileMean_um))) - (rBoltKernel_Adj2*((arCdGaugeLane_um[16]-rCdProfileMean_um)+(arCdGaugeLane_um[20]-rCdProfileMean_um)));
    IF ABS(arBoltErr_um[18]) < rBoltDeadband_um THEN arBoltErr_um[18] := 0.0; END_IF;
    abBoltFault[18] := ((arCmdDieBoltDuty_pct[18] > 25.0) AND (arDieBoltCurrentFb_A[18] < 0.15)) OR (arDieBoltCurrentFb_A[18] > 6.50) OR (arDieBoltTempFb_C[18] > 315.0);
    IF NOT abBoltFault[18] THEN
        arBoltIntegral[18] := arBoltIntegral[18] + (rBoltKi * arBoltErr_um[18] * rDt_s);
        IF arBoltIntegral[18] > 35.0 THEN arBoltIntegral[18] := 35.0; ELSIF arBoltIntegral[18] < -35.0 THEN arBoltIntegral[18] := -35.0; END_IF;
        arBoltRawDuty_pct[18] := rBoltBiasBase_pct + arU_Control[4] + (rBoltKp * arBoltErr_um[18]) + arBoltIntegral[18] + (rBoltKd * (arBoltErr_um[18] - arBoltPrevErr_um[18]) / rDt_s);
    ELSE
        arBoltRawDuty_pct[18] := 0.0;
        nBoltFaultCount := nBoltFaultCount + 1;
    END_IF;
    arBoltPrevErr_um[18] := arBoltErr_um[18];
    IF arBoltRawDuty_pct[18] > 100.0 THEN arBoltRawDuty_pct[18] := 100.0; ELSIF arBoltRawDuty_pct[18] < 0.0 THEN arBoltRawDuty_pct[18] := 0.0; END_IF;
    arBoltThermalState_C[18] := arBoltThermalState_C[18] + (rDt_s/rBoltThermalTimeConst_s)*((rDieBodyMeanTemp_C+(0.65*arBoltRawDuty_pct[18]))-arBoltThermalState_C[18]);
    arEstDieBoltGap_um[18] := rBoltMaxLipTravel_um - ((arBoltThermalState_C[18] - rDieBodyMeanTemp_C) * 2.45);
    IF arEstDieBoltGap_um[18] < 80.0 THEN arEstDieBoltGap_um[18] := 80.0; ELSIF arEstDieBoltGap_um[18] > 650.0 THEN arEstDieBoltGap_um[18] := 650.0; END_IF;
    rTmpSum := rTmpSum + arBoltRawDuty_pct[18];
    (* Bolt 19 (Pitch 787.50 [mm]): 5-Point Thermal Decoupling + PID + Lip Deflection [um] *)
    rTmpLaneErr := (arCdGaugeLane_um[19] - rCdProfileMean_um) * 1.00;
    arBoltErr_um[19] := (rBoltKernel_Center*rTmpLaneErr) - (rBoltKernel_Adj1*((arCdGaugeLane_um[18]-rCdProfileMean_um)+(arCdGaugeLane_um[20]-rCdProfileMean_um))) - (rBoltKernel_Adj2*((arCdGaugeLane_um[17]-rCdProfileMean_um)+(arCdGaugeLane_um[21]-rCdProfileMean_um)));
    IF ABS(arBoltErr_um[19]) < rBoltDeadband_um THEN arBoltErr_um[19] := 0.0; END_IF;
    abBoltFault[19] := ((arCmdDieBoltDuty_pct[19] > 25.0) AND (arDieBoltCurrentFb_A[19] < 0.15)) OR (arDieBoltCurrentFb_A[19] > 6.50) OR (arDieBoltTempFb_C[19] > 315.0);
    IF NOT abBoltFault[19] THEN
        arBoltIntegral[19] := arBoltIntegral[19] + (rBoltKi * arBoltErr_um[19] * rDt_s);
        IF arBoltIntegral[19] > 35.0 THEN arBoltIntegral[19] := 35.0; ELSIF arBoltIntegral[19] < -35.0 THEN arBoltIntegral[19] := -35.0; END_IF;
        arBoltRawDuty_pct[19] := rBoltBiasBase_pct + arU_Control[4] + (rBoltKp * arBoltErr_um[19]) + arBoltIntegral[19] + (rBoltKd * (arBoltErr_um[19] - arBoltPrevErr_um[19]) / rDt_s);
    ELSE
        arBoltRawDuty_pct[19] := 0.0;
        nBoltFaultCount := nBoltFaultCount + 1;
    END_IF;
    arBoltPrevErr_um[19] := arBoltErr_um[19];
    IF arBoltRawDuty_pct[19] > 100.0 THEN arBoltRawDuty_pct[19] := 100.0; ELSIF arBoltRawDuty_pct[19] < 0.0 THEN arBoltRawDuty_pct[19] := 0.0; END_IF;
    arBoltThermalState_C[19] := arBoltThermalState_C[19] + (rDt_s/rBoltThermalTimeConst_s)*((rDieBodyMeanTemp_C+(0.65*arBoltRawDuty_pct[19]))-arBoltThermalState_C[19]);
    arEstDieBoltGap_um[19] := rBoltMaxLipTravel_um - ((arBoltThermalState_C[19] - rDieBodyMeanTemp_C) * 2.45);
    IF arEstDieBoltGap_um[19] < 80.0 THEN arEstDieBoltGap_um[19] := 80.0; ELSIF arEstDieBoltGap_um[19] > 650.0 THEN arEstDieBoltGap_um[19] := 650.0; END_IF;
    rTmpSum := rTmpSum + arBoltRawDuty_pct[19];
    (* Bolt 20 (Pitch 831.25 [mm]): 5-Point Thermal Decoupling + PID + Lip Deflection [um] *)
    rTmpLaneErr := (arCdGaugeLane_um[20] - rCdProfileMean_um) * 1.00;
    arBoltErr_um[20] := (rBoltKernel_Center*rTmpLaneErr) - (rBoltKernel_Adj1*((arCdGaugeLane_um[19]-rCdProfileMean_um)+(arCdGaugeLane_um[21]-rCdProfileMean_um))) - (rBoltKernel_Adj2*((arCdGaugeLane_um[18]-rCdProfileMean_um)+(arCdGaugeLane_um[22]-rCdProfileMean_um)));
    IF ABS(arBoltErr_um[20]) < rBoltDeadband_um THEN arBoltErr_um[20] := 0.0; END_IF;
    abBoltFault[20] := ((arCmdDieBoltDuty_pct[20] > 25.0) AND (arDieBoltCurrentFb_A[20] < 0.15)) OR (arDieBoltCurrentFb_A[20] > 6.50) OR (arDieBoltTempFb_C[20] > 315.0);
    IF NOT abBoltFault[20] THEN
        arBoltIntegral[20] := arBoltIntegral[20] + (rBoltKi * arBoltErr_um[20] * rDt_s);
        IF arBoltIntegral[20] > 35.0 THEN arBoltIntegral[20] := 35.0; ELSIF arBoltIntegral[20] < -35.0 THEN arBoltIntegral[20] := -35.0; END_IF;
        arBoltRawDuty_pct[20] := rBoltBiasBase_pct + arU_Control[4] + (rBoltKp * arBoltErr_um[20]) + arBoltIntegral[20] + (rBoltKd * (arBoltErr_um[20] - arBoltPrevErr_um[20]) / rDt_s);
    ELSE
        arBoltRawDuty_pct[20] := 0.0;
        nBoltFaultCount := nBoltFaultCount + 1;
    END_IF;
    arBoltPrevErr_um[20] := arBoltErr_um[20];
    IF arBoltRawDuty_pct[20] > 100.0 THEN arBoltRawDuty_pct[20] := 100.0; ELSIF arBoltRawDuty_pct[20] < 0.0 THEN arBoltRawDuty_pct[20] := 0.0; END_IF;
    arBoltThermalState_C[20] := arBoltThermalState_C[20] + (rDt_s/rBoltThermalTimeConst_s)*((rDieBodyMeanTemp_C+(0.65*arBoltRawDuty_pct[20]))-arBoltThermalState_C[20]);
    arEstDieBoltGap_um[20] := rBoltMaxLipTravel_um - ((arBoltThermalState_C[20] - rDieBodyMeanTemp_C) * 2.45);
    IF arEstDieBoltGap_um[20] < 80.0 THEN arEstDieBoltGap_um[20] := 80.0; ELSIF arEstDieBoltGap_um[20] > 650.0 THEN arEstDieBoltGap_um[20] := 650.0; END_IF;
    rTmpSum := rTmpSum + arBoltRawDuty_pct[20];
    (* Bolt 21 (Pitch 875.00 [mm]): 5-Point Thermal Decoupling + PID + Lip Deflection [um] *)
    rTmpLaneErr := (arCdGaugeLane_um[21] - rCdProfileMean_um) * 1.00;
    arBoltErr_um[21] := (rBoltKernel_Center*rTmpLaneErr) - (rBoltKernel_Adj1*((arCdGaugeLane_um[20]-rCdProfileMean_um)+(arCdGaugeLane_um[22]-rCdProfileMean_um))) - (rBoltKernel_Adj2*((arCdGaugeLane_um[19]-rCdProfileMean_um)+(arCdGaugeLane_um[23]-rCdProfileMean_um)));
    IF ABS(arBoltErr_um[21]) < rBoltDeadband_um THEN arBoltErr_um[21] := 0.0; END_IF;
    abBoltFault[21] := ((arCmdDieBoltDuty_pct[21] > 25.0) AND (arDieBoltCurrentFb_A[21] < 0.15)) OR (arDieBoltCurrentFb_A[21] > 6.50) OR (arDieBoltTempFb_C[21] > 315.0);
    IF NOT abBoltFault[21] THEN
        arBoltIntegral[21] := arBoltIntegral[21] + (rBoltKi * arBoltErr_um[21] * rDt_s);
        IF arBoltIntegral[21] > 35.0 THEN arBoltIntegral[21] := 35.0; ELSIF arBoltIntegral[21] < -35.0 THEN arBoltIntegral[21] := -35.0; END_IF;
        arBoltRawDuty_pct[21] := rBoltBiasBase_pct + arU_Control[4] + (rBoltKp * arBoltErr_um[21]) + arBoltIntegral[21] + (rBoltKd * (arBoltErr_um[21] - arBoltPrevErr_um[21]) / rDt_s);
    ELSE
        arBoltRawDuty_pct[21] := 0.0;
        nBoltFaultCount := nBoltFaultCount + 1;
    END_IF;
    arBoltPrevErr_um[21] := arBoltErr_um[21];
    IF arBoltRawDuty_pct[21] > 100.0 THEN arBoltRawDuty_pct[21] := 100.0; ELSIF arBoltRawDuty_pct[21] < 0.0 THEN arBoltRawDuty_pct[21] := 0.0; END_IF;
    arBoltThermalState_C[21] := arBoltThermalState_C[21] + (rDt_s/rBoltThermalTimeConst_s)*((rDieBodyMeanTemp_C+(0.65*arBoltRawDuty_pct[21]))-arBoltThermalState_C[21]);
    arEstDieBoltGap_um[21] := rBoltMaxLipTravel_um - ((arBoltThermalState_C[21] - rDieBodyMeanTemp_C) * 2.45);
    IF arEstDieBoltGap_um[21] < 80.0 THEN arEstDieBoltGap_um[21] := 80.0; ELSIF arEstDieBoltGap_um[21] > 650.0 THEN arEstDieBoltGap_um[21] := 650.0; END_IF;
    rTmpSum := rTmpSum + arBoltRawDuty_pct[21];
    (* Bolt 22 (Pitch 918.75 [mm]): 5-Point Thermal Decoupling + PID + Lip Deflection [um] *)
    rTmpLaneErr := (arCdGaugeLane_um[22] - rCdProfileMean_um) * 1.00;
    arBoltErr_um[22] := (rBoltKernel_Center*rTmpLaneErr) - (rBoltKernel_Adj1*((arCdGaugeLane_um[21]-rCdProfileMean_um)+(arCdGaugeLane_um[23]-rCdProfileMean_um))) - (rBoltKernel_Adj2*((arCdGaugeLane_um[20]-rCdProfileMean_um)+(arCdGaugeLane_um[24]-rCdProfileMean_um)));
    IF ABS(arBoltErr_um[22]) < rBoltDeadband_um THEN arBoltErr_um[22] := 0.0; END_IF;
    abBoltFault[22] := ((arCmdDieBoltDuty_pct[22] > 25.0) AND (arDieBoltCurrentFb_A[22] < 0.15)) OR (arDieBoltCurrentFb_A[22] > 6.50) OR (arDieBoltTempFb_C[22] > 315.0);
    IF NOT abBoltFault[22] THEN
        arBoltIntegral[22] := arBoltIntegral[22] + (rBoltKi * arBoltErr_um[22] * rDt_s);
        IF arBoltIntegral[22] > 35.0 THEN arBoltIntegral[22] := 35.0; ELSIF arBoltIntegral[22] < -35.0 THEN arBoltIntegral[22] := -35.0; END_IF;
        arBoltRawDuty_pct[22] := rBoltBiasBase_pct + arU_Control[4] + (rBoltKp * arBoltErr_um[22]) + arBoltIntegral[22] + (rBoltKd * (arBoltErr_um[22] - arBoltPrevErr_um[22]) / rDt_s);
    ELSE
        arBoltRawDuty_pct[22] := 0.0;
        nBoltFaultCount := nBoltFaultCount + 1;
    END_IF;
    arBoltPrevErr_um[22] := arBoltErr_um[22];
    IF arBoltRawDuty_pct[22] > 100.0 THEN arBoltRawDuty_pct[22] := 100.0; ELSIF arBoltRawDuty_pct[22] < 0.0 THEN arBoltRawDuty_pct[22] := 0.0; END_IF;
    arBoltThermalState_C[22] := arBoltThermalState_C[22] + (rDt_s/rBoltThermalTimeConst_s)*((rDieBodyMeanTemp_C+(0.65*arBoltRawDuty_pct[22]))-arBoltThermalState_C[22]);
    arEstDieBoltGap_um[22] := rBoltMaxLipTravel_um - ((arBoltThermalState_C[22] - rDieBodyMeanTemp_C) * 2.45);
    IF arEstDieBoltGap_um[22] < 80.0 THEN arEstDieBoltGap_um[22] := 80.0; ELSIF arEstDieBoltGap_um[22] > 650.0 THEN arEstDieBoltGap_um[22] := 650.0; END_IF;
    rTmpSum := rTmpSum + arBoltRawDuty_pct[22];
    (* Bolt 23 (Pitch 962.50 [mm]): 5-Point Thermal Decoupling + PID + Lip Deflection [um] *)
    rTmpLaneErr := (arCdGaugeLane_um[23] - rCdProfileMean_um) * 1.00;
    arBoltErr_um[23] := (rBoltKernel_Center*rTmpLaneErr) - (rBoltKernel_Adj1*((arCdGaugeLane_um[22]-rCdProfileMean_um)+(arCdGaugeLane_um[24]-rCdProfileMean_um))) - (rBoltKernel_Adj2*((arCdGaugeLane_um[21]-rCdProfileMean_um)+(arCdGaugeLane_um[25]-rCdProfileMean_um)));
    IF ABS(arBoltErr_um[23]) < rBoltDeadband_um THEN arBoltErr_um[23] := 0.0; END_IF;
    abBoltFault[23] := ((arCmdDieBoltDuty_pct[23] > 25.0) AND (arDieBoltCurrentFb_A[23] < 0.15)) OR (arDieBoltCurrentFb_A[23] > 6.50) OR (arDieBoltTempFb_C[23] > 315.0);
    IF NOT abBoltFault[23] THEN
        arBoltIntegral[23] := arBoltIntegral[23] + (rBoltKi * arBoltErr_um[23] * rDt_s);
        IF arBoltIntegral[23] > 35.0 THEN arBoltIntegral[23] := 35.0; ELSIF arBoltIntegral[23] < -35.0 THEN arBoltIntegral[23] := -35.0; END_IF;
        arBoltRawDuty_pct[23] := rBoltBiasBase_pct + arU_Control[4] + (rBoltKp * arBoltErr_um[23]) + arBoltIntegral[23] + (rBoltKd * (arBoltErr_um[23] - arBoltPrevErr_um[23]) / rDt_s);
    ELSE
        arBoltRawDuty_pct[23] := 0.0;
        nBoltFaultCount := nBoltFaultCount + 1;
    END_IF;
    arBoltPrevErr_um[23] := arBoltErr_um[23];
    IF arBoltRawDuty_pct[23] > 100.0 THEN arBoltRawDuty_pct[23] := 100.0; ELSIF arBoltRawDuty_pct[23] < 0.0 THEN arBoltRawDuty_pct[23] := 0.0; END_IF;
    arBoltThermalState_C[23] := arBoltThermalState_C[23] + (rDt_s/rBoltThermalTimeConst_s)*((rDieBodyMeanTemp_C+(0.65*arBoltRawDuty_pct[23]))-arBoltThermalState_C[23]);
    arEstDieBoltGap_um[23] := rBoltMaxLipTravel_um - ((arBoltThermalState_C[23] - rDieBodyMeanTemp_C) * 2.45);
    IF arEstDieBoltGap_um[23] < 80.0 THEN arEstDieBoltGap_um[23] := 80.0; ELSIF arEstDieBoltGap_um[23] > 650.0 THEN arEstDieBoltGap_um[23] := 650.0; END_IF;
    rTmpSum := rTmpSum + arBoltRawDuty_pct[23];
    (* Bolt 24 (Pitch 1006.25 [mm]): 5-Point Thermal Decoupling + PID + Lip Deflection [um] *)
    rTmpLaneErr := (arCdGaugeLane_um[24] - rCdProfileMean_um) * 1.00;
    arBoltErr_um[24] := (rBoltKernel_Center*rTmpLaneErr) - (rBoltKernel_Adj1*((arCdGaugeLane_um[23]-rCdProfileMean_um)+(arCdGaugeLane_um[25]-rCdProfileMean_um))) - (rBoltKernel_Adj2*((arCdGaugeLane_um[22]-rCdProfileMean_um)+(arCdGaugeLane_um[26]-rCdProfileMean_um)));
    IF ABS(arBoltErr_um[24]) < rBoltDeadband_um THEN arBoltErr_um[24] := 0.0; END_IF;
    abBoltFault[24] := ((arCmdDieBoltDuty_pct[24] > 25.0) AND (arDieBoltCurrentFb_A[24] < 0.15)) OR (arDieBoltCurrentFb_A[24] > 6.50) OR (arDieBoltTempFb_C[24] > 315.0);
    IF NOT abBoltFault[24] THEN
        arBoltIntegral[24] := arBoltIntegral[24] + (rBoltKi * arBoltErr_um[24] * rDt_s);
        IF arBoltIntegral[24] > 35.0 THEN arBoltIntegral[24] := 35.0; ELSIF arBoltIntegral[24] < -35.0 THEN arBoltIntegral[24] := -35.0; END_IF;
        arBoltRawDuty_pct[24] := rBoltBiasBase_pct + arU_Control[4] + (rBoltKp * arBoltErr_um[24]) + arBoltIntegral[24] + (rBoltKd * (arBoltErr_um[24] - arBoltPrevErr_um[24]) / rDt_s);
    ELSE
        arBoltRawDuty_pct[24] := 0.0;
        nBoltFaultCount := nBoltFaultCount + 1;
    END_IF;
    arBoltPrevErr_um[24] := arBoltErr_um[24];
    IF arBoltRawDuty_pct[24] > 100.0 THEN arBoltRawDuty_pct[24] := 100.0; ELSIF arBoltRawDuty_pct[24] < 0.0 THEN arBoltRawDuty_pct[24] := 0.0; END_IF;
    arBoltThermalState_C[24] := arBoltThermalState_C[24] + (rDt_s/rBoltThermalTimeConst_s)*((rDieBodyMeanTemp_C+(0.65*arBoltRawDuty_pct[24]))-arBoltThermalState_C[24]);
    arEstDieBoltGap_um[24] := rBoltMaxLipTravel_um - ((arBoltThermalState_C[24] - rDieBodyMeanTemp_C) * 2.45);
    IF arEstDieBoltGap_um[24] < 80.0 THEN arEstDieBoltGap_um[24] := 80.0; ELSIF arEstDieBoltGap_um[24] > 650.0 THEN arEstDieBoltGap_um[24] := 650.0; END_IF;
    rTmpSum := rTmpSum + arBoltRawDuty_pct[24];
    (* Bolt 25 (Pitch 1050.00 [mm]): 5-Point Thermal Decoupling + PID + Lip Deflection [um] *)
    rTmpLaneErr := (arCdGaugeLane_um[25] - rCdProfileMean_um) * 1.00;
    arBoltErr_um[25] := (rBoltKernel_Center*rTmpLaneErr) - (rBoltKernel_Adj1*((arCdGaugeLane_um[24]-rCdProfileMean_um)+(arCdGaugeLane_um[26]-rCdProfileMean_um))) - (rBoltKernel_Adj2*((arCdGaugeLane_um[23]-rCdProfileMean_um)+(arCdGaugeLane_um[27]-rCdProfileMean_um)));
    IF ABS(arBoltErr_um[25]) < rBoltDeadband_um THEN arBoltErr_um[25] := 0.0; END_IF;
    abBoltFault[25] := ((arCmdDieBoltDuty_pct[25] > 25.0) AND (arDieBoltCurrentFb_A[25] < 0.15)) OR (arDieBoltCurrentFb_A[25] > 6.50) OR (arDieBoltTempFb_C[25] > 315.0);
    IF NOT abBoltFault[25] THEN
        arBoltIntegral[25] := arBoltIntegral[25] + (rBoltKi * arBoltErr_um[25] * rDt_s);
        IF arBoltIntegral[25] > 35.0 THEN arBoltIntegral[25] := 35.0; ELSIF arBoltIntegral[25] < -35.0 THEN arBoltIntegral[25] := -35.0; END_IF;
        arBoltRawDuty_pct[25] := rBoltBiasBase_pct + arU_Control[4] + (rBoltKp * arBoltErr_um[25]) + arBoltIntegral[25] + (rBoltKd * (arBoltErr_um[25] - arBoltPrevErr_um[25]) / rDt_s);
    ELSE
        arBoltRawDuty_pct[25] := 0.0;
        nBoltFaultCount := nBoltFaultCount + 1;
    END_IF;
    arBoltPrevErr_um[25] := arBoltErr_um[25];
    IF arBoltRawDuty_pct[25] > 100.0 THEN arBoltRawDuty_pct[25] := 100.0; ELSIF arBoltRawDuty_pct[25] < 0.0 THEN arBoltRawDuty_pct[25] := 0.0; END_IF;
    arBoltThermalState_C[25] := arBoltThermalState_C[25] + (rDt_s/rBoltThermalTimeConst_s)*((rDieBodyMeanTemp_C+(0.65*arBoltRawDuty_pct[25]))-arBoltThermalState_C[25]);
    arEstDieBoltGap_um[25] := rBoltMaxLipTravel_um - ((arBoltThermalState_C[25] - rDieBodyMeanTemp_C) * 2.45);
    IF arEstDieBoltGap_um[25] < 80.0 THEN arEstDieBoltGap_um[25] := 80.0; ELSIF arEstDieBoltGap_um[25] > 650.0 THEN arEstDieBoltGap_um[25] := 650.0; END_IF;
    rTmpSum := rTmpSum + arBoltRawDuty_pct[25];
    (* Bolt 26 (Pitch 1093.75 [mm]): 5-Point Thermal Decoupling + PID + Lip Deflection [um] *)
    rTmpLaneErr := (arCdGaugeLane_um[26] - rCdProfileMean_um) * 1.00;
    arBoltErr_um[26] := (rBoltKernel_Center*rTmpLaneErr) - (rBoltKernel_Adj1*((arCdGaugeLane_um[25]-rCdProfileMean_um)+(arCdGaugeLane_um[27]-rCdProfileMean_um))) - (rBoltKernel_Adj2*((arCdGaugeLane_um[24]-rCdProfileMean_um)+(arCdGaugeLane_um[28]-rCdProfileMean_um)));
    IF ABS(arBoltErr_um[26]) < rBoltDeadband_um THEN arBoltErr_um[26] := 0.0; END_IF;
    abBoltFault[26] := ((arCmdDieBoltDuty_pct[26] > 25.0) AND (arDieBoltCurrentFb_A[26] < 0.15)) OR (arDieBoltCurrentFb_A[26] > 6.50) OR (arDieBoltTempFb_C[26] > 315.0);
    IF NOT abBoltFault[26] THEN
        arBoltIntegral[26] := arBoltIntegral[26] + (rBoltKi * arBoltErr_um[26] * rDt_s);
        IF arBoltIntegral[26] > 35.0 THEN arBoltIntegral[26] := 35.0; ELSIF arBoltIntegral[26] < -35.0 THEN arBoltIntegral[26] := -35.0; END_IF;
        arBoltRawDuty_pct[26] := rBoltBiasBase_pct + arU_Control[4] + (rBoltKp * arBoltErr_um[26]) + arBoltIntegral[26] + (rBoltKd * (arBoltErr_um[26] - arBoltPrevErr_um[26]) / rDt_s);
    ELSE
        arBoltRawDuty_pct[26] := 0.0;
        nBoltFaultCount := nBoltFaultCount + 1;
    END_IF;
    arBoltPrevErr_um[26] := arBoltErr_um[26];
    IF arBoltRawDuty_pct[26] > 100.0 THEN arBoltRawDuty_pct[26] := 100.0; ELSIF arBoltRawDuty_pct[26] < 0.0 THEN arBoltRawDuty_pct[26] := 0.0; END_IF;
    arBoltThermalState_C[26] := arBoltThermalState_C[26] + (rDt_s/rBoltThermalTimeConst_s)*((rDieBodyMeanTemp_C+(0.65*arBoltRawDuty_pct[26]))-arBoltThermalState_C[26]);
    arEstDieBoltGap_um[26] := rBoltMaxLipTravel_um - ((arBoltThermalState_C[26] - rDieBodyMeanTemp_C) * 2.45);
    IF arEstDieBoltGap_um[26] < 80.0 THEN arEstDieBoltGap_um[26] := 80.0; ELSIF arEstDieBoltGap_um[26] > 650.0 THEN arEstDieBoltGap_um[26] := 650.0; END_IF;
    rTmpSum := rTmpSum + arBoltRawDuty_pct[26];
    (* Bolt 27 (Pitch 1137.50 [mm]): 5-Point Thermal Decoupling + PID + Lip Deflection [um] *)
    rTmpLaneErr := (arCdGaugeLane_um[27] - rCdProfileMean_um) * 1.00;
    arBoltErr_um[27] := (rBoltKernel_Center*rTmpLaneErr) - (rBoltKernel_Adj1*((arCdGaugeLane_um[26]-rCdProfileMean_um)+(arCdGaugeLane_um[28]-rCdProfileMean_um))) - (rBoltKernel_Adj2*((arCdGaugeLane_um[25]-rCdProfileMean_um)+(arCdGaugeLane_um[29]-rCdProfileMean_um)));
    IF ABS(arBoltErr_um[27]) < rBoltDeadband_um THEN arBoltErr_um[27] := 0.0; END_IF;
    abBoltFault[27] := ((arCmdDieBoltDuty_pct[27] > 25.0) AND (arDieBoltCurrentFb_A[27] < 0.15)) OR (arDieBoltCurrentFb_A[27] > 6.50) OR (arDieBoltTempFb_C[27] > 315.0);
    IF NOT abBoltFault[27] THEN
        arBoltIntegral[27] := arBoltIntegral[27] + (rBoltKi * arBoltErr_um[27] * rDt_s);
        IF arBoltIntegral[27] > 35.0 THEN arBoltIntegral[27] := 35.0; ELSIF arBoltIntegral[27] < -35.0 THEN arBoltIntegral[27] := -35.0; END_IF;
        arBoltRawDuty_pct[27] := rBoltBiasBase_pct + arU_Control[4] + (rBoltKp * arBoltErr_um[27]) + arBoltIntegral[27] + (rBoltKd * (arBoltErr_um[27] - arBoltPrevErr_um[27]) / rDt_s);
    ELSE
        arBoltRawDuty_pct[27] := 0.0;
        nBoltFaultCount := nBoltFaultCount + 1;
    END_IF;
    arBoltPrevErr_um[27] := arBoltErr_um[27];
    IF arBoltRawDuty_pct[27] > 100.0 THEN arBoltRawDuty_pct[27] := 100.0; ELSIF arBoltRawDuty_pct[27] < 0.0 THEN arBoltRawDuty_pct[27] := 0.0; END_IF;
    arBoltThermalState_C[27] := arBoltThermalState_C[27] + (rDt_s/rBoltThermalTimeConst_s)*((rDieBodyMeanTemp_C+(0.65*arBoltRawDuty_pct[27]))-arBoltThermalState_C[27]);
    arEstDieBoltGap_um[27] := rBoltMaxLipTravel_um - ((arBoltThermalState_C[27] - rDieBodyMeanTemp_C) * 2.45);
    IF arEstDieBoltGap_um[27] < 80.0 THEN arEstDieBoltGap_um[27] := 80.0; ELSIF arEstDieBoltGap_um[27] > 650.0 THEN arEstDieBoltGap_um[27] := 650.0; END_IF;
    rTmpSum := rTmpSum + arBoltRawDuty_pct[27];
    (* Bolt 28 (Pitch 1181.25 [mm]): 5-Point Thermal Decoupling + PID + Lip Deflection [um] *)
    rTmpLaneErr := (arCdGaugeLane_um[28] - rCdProfileMean_um) * 1.00;
    arBoltErr_um[28] := (rBoltKernel_Center*rTmpLaneErr) - (rBoltKernel_Adj1*((arCdGaugeLane_um[27]-rCdProfileMean_um)+(arCdGaugeLane_um[29]-rCdProfileMean_um))) - (rBoltKernel_Adj2*((arCdGaugeLane_um[26]-rCdProfileMean_um)+(arCdGaugeLane_um[30]-rCdProfileMean_um)));
    IF ABS(arBoltErr_um[28]) < rBoltDeadband_um THEN arBoltErr_um[28] := 0.0; END_IF;
    abBoltFault[28] := ((arCmdDieBoltDuty_pct[28] > 25.0) AND (arDieBoltCurrentFb_A[28] < 0.15)) OR (arDieBoltCurrentFb_A[28] > 6.50) OR (arDieBoltTempFb_C[28] > 315.0);
    IF NOT abBoltFault[28] THEN
        arBoltIntegral[28] := arBoltIntegral[28] + (rBoltKi * arBoltErr_um[28] * rDt_s);
        IF arBoltIntegral[28] > 35.0 THEN arBoltIntegral[28] := 35.0; ELSIF arBoltIntegral[28] < -35.0 THEN arBoltIntegral[28] := -35.0; END_IF;
        arBoltRawDuty_pct[28] := rBoltBiasBase_pct + arU_Control[4] + (rBoltKp * arBoltErr_um[28]) + arBoltIntegral[28] + (rBoltKd * (arBoltErr_um[28] - arBoltPrevErr_um[28]) / rDt_s);
    ELSE
        arBoltRawDuty_pct[28] := 0.0;
        nBoltFaultCount := nBoltFaultCount + 1;
    END_IF;
    arBoltPrevErr_um[28] := arBoltErr_um[28];
    IF arBoltRawDuty_pct[28] > 100.0 THEN arBoltRawDuty_pct[28] := 100.0; ELSIF arBoltRawDuty_pct[28] < 0.0 THEN arBoltRawDuty_pct[28] := 0.0; END_IF;
    arBoltThermalState_C[28] := arBoltThermalState_C[28] + (rDt_s/rBoltThermalTimeConst_s)*((rDieBodyMeanTemp_C+(0.65*arBoltRawDuty_pct[28]))-arBoltThermalState_C[28]);
    arEstDieBoltGap_um[28] := rBoltMaxLipTravel_um - ((arBoltThermalState_C[28] - rDieBodyMeanTemp_C) * 2.45);
    IF arEstDieBoltGap_um[28] < 80.0 THEN arEstDieBoltGap_um[28] := 80.0; ELSIF arEstDieBoltGap_um[28] > 650.0 THEN arEstDieBoltGap_um[28] := 650.0; END_IF;
    rTmpSum := rTmpSum + arBoltRawDuty_pct[28];
    (* Bolt 29 (Pitch 1225.00 [mm]): 5-Point Thermal Decoupling + PID + Lip Deflection [um] *)
    rTmpLaneErr := (arCdGaugeLane_um[29] - rCdProfileMean_um) * 1.00;
    arBoltErr_um[29] := (rBoltKernel_Center*rTmpLaneErr) - (rBoltKernel_Adj1*((arCdGaugeLane_um[28]-rCdProfileMean_um)+(arCdGaugeLane_um[30]-rCdProfileMean_um))) - (rBoltKernel_Adj2*((arCdGaugeLane_um[27]-rCdProfileMean_um)+(arCdGaugeLane_um[31]-rCdProfileMean_um)));
    IF ABS(arBoltErr_um[29]) < rBoltDeadband_um THEN arBoltErr_um[29] := 0.0; END_IF;
    abBoltFault[29] := ((arCmdDieBoltDuty_pct[29] > 25.0) AND (arDieBoltCurrentFb_A[29] < 0.15)) OR (arDieBoltCurrentFb_A[29] > 6.50) OR (arDieBoltTempFb_C[29] > 315.0);
    IF NOT abBoltFault[29] THEN
        arBoltIntegral[29] := arBoltIntegral[29] + (rBoltKi * arBoltErr_um[29] * rDt_s);
        IF arBoltIntegral[29] > 35.0 THEN arBoltIntegral[29] := 35.0; ELSIF arBoltIntegral[29] < -35.0 THEN arBoltIntegral[29] := -35.0; END_IF;
        arBoltRawDuty_pct[29] := rBoltBiasBase_pct + arU_Control[4] + (rBoltKp * arBoltErr_um[29]) + arBoltIntegral[29] + (rBoltKd * (arBoltErr_um[29] - arBoltPrevErr_um[29]) / rDt_s);
    ELSE
        arBoltRawDuty_pct[29] := 0.0;
        nBoltFaultCount := nBoltFaultCount + 1;
    END_IF;
    arBoltPrevErr_um[29] := arBoltErr_um[29];
    IF arBoltRawDuty_pct[29] > 100.0 THEN arBoltRawDuty_pct[29] := 100.0; ELSIF arBoltRawDuty_pct[29] < 0.0 THEN arBoltRawDuty_pct[29] := 0.0; END_IF;
    arBoltThermalState_C[29] := arBoltThermalState_C[29] + (rDt_s/rBoltThermalTimeConst_s)*((rDieBodyMeanTemp_C+(0.65*arBoltRawDuty_pct[29]))-arBoltThermalState_C[29]);
    arEstDieBoltGap_um[29] := rBoltMaxLipTravel_um - ((arBoltThermalState_C[29] - rDieBodyMeanTemp_C) * 2.45);
    IF arEstDieBoltGap_um[29] < 80.0 THEN arEstDieBoltGap_um[29] := 80.0; ELSIF arEstDieBoltGap_um[29] > 650.0 THEN arEstDieBoltGap_um[29] := 650.0; END_IF;
    rTmpSum := rTmpSum + arBoltRawDuty_pct[29];
    (* Bolt 30 (Pitch 1268.75 [mm]): 5-Point Thermal Decoupling + PID + Lip Deflection [um] *)
    rTmpLaneErr := (arCdGaugeLane_um[30] - rCdProfileMean_um) * 1.00;
    arBoltErr_um[30] := (rBoltKernel_Center*rTmpLaneErr) - (rBoltKernel_Adj1*((arCdGaugeLane_um[29]-rCdProfileMean_um)+(arCdGaugeLane_um[31]-rCdProfileMean_um))) - (rBoltKernel_Adj2*((arCdGaugeLane_um[28]-rCdProfileMean_um)+(arCdGaugeLane_um[32]-rCdProfileMean_um)));
    IF ABS(arBoltErr_um[30]) < rBoltDeadband_um THEN arBoltErr_um[30] := 0.0; END_IF;
    abBoltFault[30] := ((arCmdDieBoltDuty_pct[30] > 25.0) AND (arDieBoltCurrentFb_A[30] < 0.15)) OR (arDieBoltCurrentFb_A[30] > 6.50) OR (arDieBoltTempFb_C[30] > 315.0);
    IF NOT abBoltFault[30] THEN
        arBoltIntegral[30] := arBoltIntegral[30] + (rBoltKi * arBoltErr_um[30] * rDt_s);
        IF arBoltIntegral[30] > 35.0 THEN arBoltIntegral[30] := 35.0; ELSIF arBoltIntegral[30] < -35.0 THEN arBoltIntegral[30] := -35.0; END_IF;
        arBoltRawDuty_pct[30] := rBoltBiasBase_pct + arU_Control[4] + (rBoltKp * arBoltErr_um[30]) + arBoltIntegral[30] + (rBoltKd * (arBoltErr_um[30] - arBoltPrevErr_um[30]) / rDt_s);
    ELSE
        arBoltRawDuty_pct[30] := 0.0;
        nBoltFaultCount := nBoltFaultCount + 1;
    END_IF;
    arBoltPrevErr_um[30] := arBoltErr_um[30];
    IF arBoltRawDuty_pct[30] > 100.0 THEN arBoltRawDuty_pct[30] := 100.0; ELSIF arBoltRawDuty_pct[30] < 0.0 THEN arBoltRawDuty_pct[30] := 0.0; END_IF;
    arBoltThermalState_C[30] := arBoltThermalState_C[30] + (rDt_s/rBoltThermalTimeConst_s)*((rDieBodyMeanTemp_C+(0.65*arBoltRawDuty_pct[30]))-arBoltThermalState_C[30]);
    arEstDieBoltGap_um[30] := rBoltMaxLipTravel_um - ((arBoltThermalState_C[30] - rDieBodyMeanTemp_C) * 2.45);
    IF arEstDieBoltGap_um[30] < 80.0 THEN arEstDieBoltGap_um[30] := 80.0; ELSIF arEstDieBoltGap_um[30] > 650.0 THEN arEstDieBoltGap_um[30] := 650.0; END_IF;
    rTmpSum := rTmpSum + arBoltRawDuty_pct[30];
    (* Bolt 31 (Pitch 1312.50 [mm]): 5-Point Thermal Decoupling + PID + Lip Deflection [um] *)
    rTmpLaneErr := (arCdGaugeLane_um[31] - rCdProfileMean_um) * 1.00;
    arBoltErr_um[31] := (rBoltKernel_Center*rTmpLaneErr) - (rBoltKernel_Adj1*((arCdGaugeLane_um[30]-rCdProfileMean_um)+(arCdGaugeLane_um[32]-rCdProfileMean_um))) - (rBoltKernel_Adj2*((arCdGaugeLane_um[29]-rCdProfileMean_um)+(arCdGaugeLane_um[33]-rCdProfileMean_um)));
    IF ABS(arBoltErr_um[31]) < rBoltDeadband_um THEN arBoltErr_um[31] := 0.0; END_IF;
    abBoltFault[31] := ((arCmdDieBoltDuty_pct[31] > 25.0) AND (arDieBoltCurrentFb_A[31] < 0.15)) OR (arDieBoltCurrentFb_A[31] > 6.50) OR (arDieBoltTempFb_C[31] > 315.0);
    IF NOT abBoltFault[31] THEN
        arBoltIntegral[31] := arBoltIntegral[31] + (rBoltKi * arBoltErr_um[31] * rDt_s);
        IF arBoltIntegral[31] > 35.0 THEN arBoltIntegral[31] := 35.0; ELSIF arBoltIntegral[31] < -35.0 THEN arBoltIntegral[31] := -35.0; END_IF;
        arBoltRawDuty_pct[31] := rBoltBiasBase_pct + arU_Control[4] + (rBoltKp * arBoltErr_um[31]) + arBoltIntegral[31] + (rBoltKd * (arBoltErr_um[31] - arBoltPrevErr_um[31]) / rDt_s);
    ELSE
        arBoltRawDuty_pct[31] := 0.0;
        nBoltFaultCount := nBoltFaultCount + 1;
    END_IF;
    arBoltPrevErr_um[31] := arBoltErr_um[31];
    IF arBoltRawDuty_pct[31] > 100.0 THEN arBoltRawDuty_pct[31] := 100.0; ELSIF arBoltRawDuty_pct[31] < 0.0 THEN arBoltRawDuty_pct[31] := 0.0; END_IF;
    arBoltThermalState_C[31] := arBoltThermalState_C[31] + (rDt_s/rBoltThermalTimeConst_s)*((rDieBodyMeanTemp_C+(0.65*arBoltRawDuty_pct[31]))-arBoltThermalState_C[31]);
    arEstDieBoltGap_um[31] := rBoltMaxLipTravel_um - ((arBoltThermalState_C[31] - rDieBodyMeanTemp_C) * 2.45);
    IF arEstDieBoltGap_um[31] < 80.0 THEN arEstDieBoltGap_um[31] := 80.0; ELSIF arEstDieBoltGap_um[31] > 650.0 THEN arEstDieBoltGap_um[31] := 650.0; END_IF;
    rTmpSum := rTmpSum + arBoltRawDuty_pct[31];
    (* Bolt 32 (Pitch 1356.25 [mm]): 5-Point Thermal Decoupling + PID + Lip Deflection [um] *)
    rTmpLaneErr := (arCdGaugeLane_um[32] - rCdProfileMean_um) * 1.00;
    arBoltErr_um[32] := (rBoltKernel_Center*rTmpLaneErr) - (rBoltKernel_Adj1*((arCdGaugeLane_um[31]-rCdProfileMean_um)+(arCdGaugeLane_um[33]-rCdProfileMean_um))) - (rBoltKernel_Adj2*((arCdGaugeLane_um[30]-rCdProfileMean_um)+(arCdGaugeLane_um[34]-rCdProfileMean_um)));
    IF ABS(arBoltErr_um[32]) < rBoltDeadband_um THEN arBoltErr_um[32] := 0.0; END_IF;
    abBoltFault[32] := ((arCmdDieBoltDuty_pct[32] > 25.0) AND (arDieBoltCurrentFb_A[32] < 0.15)) OR (arDieBoltCurrentFb_A[32] > 6.50) OR (arDieBoltTempFb_C[32] > 315.0);
    IF NOT abBoltFault[32] THEN
        arBoltIntegral[32] := arBoltIntegral[32] + (rBoltKi * arBoltErr_um[32] * rDt_s);
        IF arBoltIntegral[32] > 35.0 THEN arBoltIntegral[32] := 35.0; ELSIF arBoltIntegral[32] < -35.0 THEN arBoltIntegral[32] := -35.0; END_IF;
        arBoltRawDuty_pct[32] := rBoltBiasBase_pct + arU_Control[4] + (rBoltKp * arBoltErr_um[32]) + arBoltIntegral[32] + (rBoltKd * (arBoltErr_um[32] - arBoltPrevErr_um[32]) / rDt_s);
    ELSE
        arBoltRawDuty_pct[32] := 0.0;
        nBoltFaultCount := nBoltFaultCount + 1;
    END_IF;
    arBoltPrevErr_um[32] := arBoltErr_um[32];
    IF arBoltRawDuty_pct[32] > 100.0 THEN arBoltRawDuty_pct[32] := 100.0; ELSIF arBoltRawDuty_pct[32] < 0.0 THEN arBoltRawDuty_pct[32] := 0.0; END_IF;
    arBoltThermalState_C[32] := arBoltThermalState_C[32] + (rDt_s/rBoltThermalTimeConst_s)*((rDieBodyMeanTemp_C+(0.65*arBoltRawDuty_pct[32]))-arBoltThermalState_C[32]);
    arEstDieBoltGap_um[32] := rBoltMaxLipTravel_um - ((arBoltThermalState_C[32] - rDieBodyMeanTemp_C) * 2.45);
    IF arEstDieBoltGap_um[32] < 80.0 THEN arEstDieBoltGap_um[32] := 80.0; ELSIF arEstDieBoltGap_um[32] > 650.0 THEN arEstDieBoltGap_um[32] := 650.0; END_IF;
    rTmpSum := rTmpSum + arBoltRawDuty_pct[32];
    (* Bolt 33 (Pitch 1400.00 [mm]): 5-Point Thermal Decoupling + PID + Lip Deflection [um] *)
    rTmpLaneErr := (arCdGaugeLane_um[33] - rCdProfileMean_um) * 1.00;
    arBoltErr_um[33] := (rBoltKernel_Center*rTmpLaneErr) - (rBoltKernel_Adj1*((arCdGaugeLane_um[32]-rCdProfileMean_um)+(arCdGaugeLane_um[34]-rCdProfileMean_um))) - (rBoltKernel_Adj2*((arCdGaugeLane_um[31]-rCdProfileMean_um)+(arCdGaugeLane_um[35]-rCdProfileMean_um)));
    IF ABS(arBoltErr_um[33]) < rBoltDeadband_um THEN arBoltErr_um[33] := 0.0; END_IF;
    abBoltFault[33] := ((arCmdDieBoltDuty_pct[33] > 25.0) AND (arDieBoltCurrentFb_A[33] < 0.15)) OR (arDieBoltCurrentFb_A[33] > 6.50) OR (arDieBoltTempFb_C[33] > 315.0);
    IF NOT abBoltFault[33] THEN
        arBoltIntegral[33] := arBoltIntegral[33] + (rBoltKi * arBoltErr_um[33] * rDt_s);
        IF arBoltIntegral[33] > 35.0 THEN arBoltIntegral[33] := 35.0; ELSIF arBoltIntegral[33] < -35.0 THEN arBoltIntegral[33] := -35.0; END_IF;
        arBoltRawDuty_pct[33] := rBoltBiasBase_pct + arU_Control[4] + (rBoltKp * arBoltErr_um[33]) + arBoltIntegral[33] + (rBoltKd * (arBoltErr_um[33] - arBoltPrevErr_um[33]) / rDt_s);
    ELSE
        arBoltRawDuty_pct[33] := 0.0;
        nBoltFaultCount := nBoltFaultCount + 1;
    END_IF;
    arBoltPrevErr_um[33] := arBoltErr_um[33];
    IF arBoltRawDuty_pct[33] > 100.0 THEN arBoltRawDuty_pct[33] := 100.0; ELSIF arBoltRawDuty_pct[33] < 0.0 THEN arBoltRawDuty_pct[33] := 0.0; END_IF;
    arBoltThermalState_C[33] := arBoltThermalState_C[33] + (rDt_s/rBoltThermalTimeConst_s)*((rDieBodyMeanTemp_C+(0.65*arBoltRawDuty_pct[33]))-arBoltThermalState_C[33]);
    arEstDieBoltGap_um[33] := rBoltMaxLipTravel_um - ((arBoltThermalState_C[33] - rDieBodyMeanTemp_C) * 2.45);
    IF arEstDieBoltGap_um[33] < 80.0 THEN arEstDieBoltGap_um[33] := 80.0; ELSIF arEstDieBoltGap_um[33] > 650.0 THEN arEstDieBoltGap_um[33] := 650.0; END_IF;
    rTmpSum := rTmpSum + arBoltRawDuty_pct[33];
    (* Bolt 34 (Pitch 1443.75 [mm]): 5-Point Thermal Decoupling + PID + Lip Deflection [um] *)
    rTmpLaneErr := (arCdGaugeLane_um[34] - rCdProfileMean_um) * 1.00;
    arBoltErr_um[34] := (rBoltKernel_Center*rTmpLaneErr) - (rBoltKernel_Adj1*((arCdGaugeLane_um[33]-rCdProfileMean_um)+(arCdGaugeLane_um[35]-rCdProfileMean_um))) - (rBoltKernel_Adj2*((arCdGaugeLane_um[32]-rCdProfileMean_um)+(arCdGaugeLane_um[36]-rCdProfileMean_um)));
    IF ABS(arBoltErr_um[34]) < rBoltDeadband_um THEN arBoltErr_um[34] := 0.0; END_IF;
    abBoltFault[34] := ((arCmdDieBoltDuty_pct[34] > 25.0) AND (arDieBoltCurrentFb_A[34] < 0.15)) OR (arDieBoltCurrentFb_A[34] > 6.50) OR (arDieBoltTempFb_C[34] > 315.0);
    IF NOT abBoltFault[34] THEN
        arBoltIntegral[34] := arBoltIntegral[34] + (rBoltKi * arBoltErr_um[34] * rDt_s);
        IF arBoltIntegral[34] > 35.0 THEN arBoltIntegral[34] := 35.0; ELSIF arBoltIntegral[34] < -35.0 THEN arBoltIntegral[34] := -35.0; END_IF;
        arBoltRawDuty_pct[34] := rBoltBiasBase_pct + arU_Control[4] + (rBoltKp * arBoltErr_um[34]) + arBoltIntegral[34] + (rBoltKd * (arBoltErr_um[34] - arBoltPrevErr_um[34]) / rDt_s);
    ELSE
        arBoltRawDuty_pct[34] := 0.0;
        nBoltFaultCount := nBoltFaultCount + 1;
    END_IF;
    arBoltPrevErr_um[34] := arBoltErr_um[34];
    IF arBoltRawDuty_pct[34] > 100.0 THEN arBoltRawDuty_pct[34] := 100.0; ELSIF arBoltRawDuty_pct[34] < 0.0 THEN arBoltRawDuty_pct[34] := 0.0; END_IF;
    arBoltThermalState_C[34] := arBoltThermalState_C[34] + (rDt_s/rBoltThermalTimeConst_s)*((rDieBodyMeanTemp_C+(0.65*arBoltRawDuty_pct[34]))-arBoltThermalState_C[34]);
    arEstDieBoltGap_um[34] := rBoltMaxLipTravel_um - ((arBoltThermalState_C[34] - rDieBodyMeanTemp_C) * 2.45);
    IF arEstDieBoltGap_um[34] < 80.0 THEN arEstDieBoltGap_um[34] := 80.0; ELSIF arEstDieBoltGap_um[34] > 650.0 THEN arEstDieBoltGap_um[34] := 650.0; END_IF;
    rTmpSum := rTmpSum + arBoltRawDuty_pct[34];
    (* Bolt 35 (Pitch 1487.50 [mm]): 5-Point Thermal Decoupling + PID + Lip Deflection [um] *)
    rTmpLaneErr := (arCdGaugeLane_um[35] - rCdProfileMean_um) * 1.00;
    arBoltErr_um[35] := (rBoltKernel_Center*rTmpLaneErr) - (rBoltKernel_Adj1*((arCdGaugeLane_um[34]-rCdProfileMean_um)+(arCdGaugeLane_um[36]-rCdProfileMean_um))) - (rBoltKernel_Adj2*((arCdGaugeLane_um[33]-rCdProfileMean_um)+(arCdGaugeLane_um[37]-rCdProfileMean_um)));
    IF ABS(arBoltErr_um[35]) < rBoltDeadband_um THEN arBoltErr_um[35] := 0.0; END_IF;
    abBoltFault[35] := ((arCmdDieBoltDuty_pct[35] > 25.0) AND (arDieBoltCurrentFb_A[35] < 0.15)) OR (arDieBoltCurrentFb_A[35] > 6.50) OR (arDieBoltTempFb_C[35] > 315.0);
    IF NOT abBoltFault[35] THEN
        arBoltIntegral[35] := arBoltIntegral[35] + (rBoltKi * arBoltErr_um[35] * rDt_s);
        IF arBoltIntegral[35] > 35.0 THEN arBoltIntegral[35] := 35.0; ELSIF arBoltIntegral[35] < -35.0 THEN arBoltIntegral[35] := -35.0; END_IF;
        arBoltRawDuty_pct[35] := rBoltBiasBase_pct + arU_Control[4] + (rBoltKp * arBoltErr_um[35]) + arBoltIntegral[35] + (rBoltKd * (arBoltErr_um[35] - arBoltPrevErr_um[35]) / rDt_s);
    ELSE
        arBoltRawDuty_pct[35] := 0.0;
        nBoltFaultCount := nBoltFaultCount + 1;
    END_IF;
    arBoltPrevErr_um[35] := arBoltErr_um[35];
    IF arBoltRawDuty_pct[35] > 100.0 THEN arBoltRawDuty_pct[35] := 100.0; ELSIF arBoltRawDuty_pct[35] < 0.0 THEN arBoltRawDuty_pct[35] := 0.0; END_IF;
    arBoltThermalState_C[35] := arBoltThermalState_C[35] + (rDt_s/rBoltThermalTimeConst_s)*((rDieBodyMeanTemp_C+(0.65*arBoltRawDuty_pct[35]))-arBoltThermalState_C[35]);
    arEstDieBoltGap_um[35] := rBoltMaxLipTravel_um - ((arBoltThermalState_C[35] - rDieBodyMeanTemp_C) * 2.45);
    IF arEstDieBoltGap_um[35] < 80.0 THEN arEstDieBoltGap_um[35] := 80.0; ELSIF arEstDieBoltGap_um[35] > 650.0 THEN arEstDieBoltGap_um[35] := 650.0; END_IF;
    rTmpSum := rTmpSum + arBoltRawDuty_pct[35];
    (* Bolt 36 (Pitch 1531.25 [mm]): 5-Point Thermal Decoupling + PID + Lip Deflection [um] *)
    rTmpLaneErr := (arCdGaugeLane_um[36] - rCdProfileMean_um) * 1.00;
    arBoltErr_um[36] := (rBoltKernel_Center*rTmpLaneErr) - (rBoltKernel_Adj1*((arCdGaugeLane_um[35]-rCdProfileMean_um)+(arCdGaugeLane_um[37]-rCdProfileMean_um))) - (rBoltKernel_Adj2*((arCdGaugeLane_um[34]-rCdProfileMean_um)+(arCdGaugeLane_um[38]-rCdProfileMean_um)));
    IF ABS(arBoltErr_um[36]) < rBoltDeadband_um THEN arBoltErr_um[36] := 0.0; END_IF;
    abBoltFault[36] := ((arCmdDieBoltDuty_pct[36] > 25.0) AND (arDieBoltCurrentFb_A[36] < 0.15)) OR (arDieBoltCurrentFb_A[36] > 6.50) OR (arDieBoltTempFb_C[36] > 315.0);
    IF NOT abBoltFault[36] THEN
        arBoltIntegral[36] := arBoltIntegral[36] + (rBoltKi * arBoltErr_um[36] * rDt_s);
        IF arBoltIntegral[36] > 35.0 THEN arBoltIntegral[36] := 35.0; ELSIF arBoltIntegral[36] < -35.0 THEN arBoltIntegral[36] := -35.0; END_IF;
        arBoltRawDuty_pct[36] := rBoltBiasBase_pct + arU_Control[4] + (rBoltKp * arBoltErr_um[36]) + arBoltIntegral[36] + (rBoltKd * (arBoltErr_um[36] - arBoltPrevErr_um[36]) / rDt_s);
    ELSE
        arBoltRawDuty_pct[36] := 0.0;
        nBoltFaultCount := nBoltFaultCount + 1;
    END_IF;
    arBoltPrevErr_um[36] := arBoltErr_um[36];
    IF arBoltRawDuty_pct[36] > 100.0 THEN arBoltRawDuty_pct[36] := 100.0; ELSIF arBoltRawDuty_pct[36] < 0.0 THEN arBoltRawDuty_pct[36] := 0.0; END_IF;
    arBoltThermalState_C[36] := arBoltThermalState_C[36] + (rDt_s/rBoltThermalTimeConst_s)*((rDieBodyMeanTemp_C+(0.65*arBoltRawDuty_pct[36]))-arBoltThermalState_C[36]);
    arEstDieBoltGap_um[36] := rBoltMaxLipTravel_um - ((arBoltThermalState_C[36] - rDieBodyMeanTemp_C) * 2.45);
    IF arEstDieBoltGap_um[36] < 80.0 THEN arEstDieBoltGap_um[36] := 80.0; ELSIF arEstDieBoltGap_um[36] > 650.0 THEN arEstDieBoltGap_um[36] := 650.0; END_IF;
    rTmpSum := rTmpSum + arBoltRawDuty_pct[36];
    (* Bolt 37 (Pitch 1575.00 [mm]): 5-Point Thermal Decoupling + PID + Lip Deflection [um] *)
    rTmpLaneErr := (arCdGaugeLane_um[37] - rCdProfileMean_um) * 1.00;
    arBoltErr_um[37] := (rBoltKernel_Center*rTmpLaneErr) - (rBoltKernel_Adj1*((arCdGaugeLane_um[36]-rCdProfileMean_um)+(arCdGaugeLane_um[38]-rCdProfileMean_um))) - (rBoltKernel_Adj2*((arCdGaugeLane_um[35]-rCdProfileMean_um)+(arCdGaugeLane_um[39]-rCdProfileMean_um)));
    IF ABS(arBoltErr_um[37]) < rBoltDeadband_um THEN arBoltErr_um[37] := 0.0; END_IF;
    abBoltFault[37] := ((arCmdDieBoltDuty_pct[37] > 25.0) AND (arDieBoltCurrentFb_A[37] < 0.15)) OR (arDieBoltCurrentFb_A[37] > 6.50) OR (arDieBoltTempFb_C[37] > 315.0);
    IF NOT abBoltFault[37] THEN
        arBoltIntegral[37] := arBoltIntegral[37] + (rBoltKi * arBoltErr_um[37] * rDt_s);
        IF arBoltIntegral[37] > 35.0 THEN arBoltIntegral[37] := 35.0; ELSIF arBoltIntegral[37] < -35.0 THEN arBoltIntegral[37] := -35.0; END_IF;
        arBoltRawDuty_pct[37] := rBoltBiasBase_pct + arU_Control[4] + (rBoltKp * arBoltErr_um[37]) + arBoltIntegral[37] + (rBoltKd * (arBoltErr_um[37] - arBoltPrevErr_um[37]) / rDt_s);
    ELSE
        arBoltRawDuty_pct[37] := 0.0;
        nBoltFaultCount := nBoltFaultCount + 1;
    END_IF;
    arBoltPrevErr_um[37] := arBoltErr_um[37];
    IF arBoltRawDuty_pct[37] > 100.0 THEN arBoltRawDuty_pct[37] := 100.0; ELSIF arBoltRawDuty_pct[37] < 0.0 THEN arBoltRawDuty_pct[37] := 0.0; END_IF;
    arBoltThermalState_C[37] := arBoltThermalState_C[37] + (rDt_s/rBoltThermalTimeConst_s)*((rDieBodyMeanTemp_C+(0.65*arBoltRawDuty_pct[37]))-arBoltThermalState_C[37]);
    arEstDieBoltGap_um[37] := rBoltMaxLipTravel_um - ((arBoltThermalState_C[37] - rDieBodyMeanTemp_C) * 2.45);
    IF arEstDieBoltGap_um[37] < 80.0 THEN arEstDieBoltGap_um[37] := 80.0; ELSIF arEstDieBoltGap_um[37] > 650.0 THEN arEstDieBoltGap_um[37] := 650.0; END_IF;
    rTmpSum := rTmpSum + arBoltRawDuty_pct[37];
    (* Bolt 38 (Pitch 1618.75 [mm]): 5-Point Thermal Decoupling + PID + Lip Deflection [um] *)
    rTmpLaneErr := (arCdGaugeLane_um[38] - rCdProfileMean_um) * 1.00;
    arBoltErr_um[38] := (rBoltKernel_Center*rTmpLaneErr) - (rBoltKernel_Adj1*((arCdGaugeLane_um[37]-rCdProfileMean_um)+(arCdGaugeLane_um[39]-rCdProfileMean_um))) - (rBoltKernel_Adj2*((arCdGaugeLane_um[36]-rCdProfileMean_um)+(arCdGaugeLane_um[40]-rCdProfileMean_um)));
    IF ABS(arBoltErr_um[38]) < rBoltDeadband_um THEN arBoltErr_um[38] := 0.0; END_IF;
    abBoltFault[38] := ((arCmdDieBoltDuty_pct[38] > 25.0) AND (arDieBoltCurrentFb_A[38] < 0.15)) OR (arDieBoltCurrentFb_A[38] > 6.50) OR (arDieBoltTempFb_C[38] > 315.0);
    IF NOT abBoltFault[38] THEN
        arBoltIntegral[38] := arBoltIntegral[38] + (rBoltKi * arBoltErr_um[38] * rDt_s);
        IF arBoltIntegral[38] > 35.0 THEN arBoltIntegral[38] := 35.0; ELSIF arBoltIntegral[38] < -35.0 THEN arBoltIntegral[38] := -35.0; END_IF;
        arBoltRawDuty_pct[38] := rBoltBiasBase_pct + arU_Control[4] + (rBoltKp * arBoltErr_um[38]) + arBoltIntegral[38] + (rBoltKd * (arBoltErr_um[38] - arBoltPrevErr_um[38]) / rDt_s);
    ELSE
        arBoltRawDuty_pct[38] := 0.0;
        nBoltFaultCount := nBoltFaultCount + 1;
    END_IF;
    arBoltPrevErr_um[38] := arBoltErr_um[38];
    IF arBoltRawDuty_pct[38] > 100.0 THEN arBoltRawDuty_pct[38] := 100.0; ELSIF arBoltRawDuty_pct[38] < 0.0 THEN arBoltRawDuty_pct[38] := 0.0; END_IF;
    arBoltThermalState_C[38] := arBoltThermalState_C[38] + (rDt_s/rBoltThermalTimeConst_s)*((rDieBodyMeanTemp_C+(0.65*arBoltRawDuty_pct[38]))-arBoltThermalState_C[38]);
    arEstDieBoltGap_um[38] := rBoltMaxLipTravel_um - ((arBoltThermalState_C[38] - rDieBodyMeanTemp_C) * 2.45);
    IF arEstDieBoltGap_um[38] < 80.0 THEN arEstDieBoltGap_um[38] := 80.0; ELSIF arEstDieBoltGap_um[38] > 650.0 THEN arEstDieBoltGap_um[38] := 650.0; END_IF;
    rTmpSum := rTmpSum + arBoltRawDuty_pct[38];
    (* Bolt 39 (Pitch 1662.50 [mm]): 5-Point Thermal Decoupling + PID + Lip Deflection [um] *)
    rTmpLaneErr := (arCdGaugeLane_um[39] - rCdProfileMean_um) * 1.00;
    arBoltErr_um[39] := (rBoltKernel_Center*rTmpLaneErr) - (rBoltKernel_Adj1*((arCdGaugeLane_um[38]-rCdProfileMean_um)+(arCdGaugeLane_um[40]-rCdProfileMean_um))) - (rBoltKernel_Adj2*((arCdGaugeLane_um[37]-rCdProfileMean_um)+(arCdGaugeLane_um[41]-rCdProfileMean_um)));
    IF ABS(arBoltErr_um[39]) < rBoltDeadband_um THEN arBoltErr_um[39] := 0.0; END_IF;
    abBoltFault[39] := ((arCmdDieBoltDuty_pct[39] > 25.0) AND (arDieBoltCurrentFb_A[39] < 0.15)) OR (arDieBoltCurrentFb_A[39] > 6.50) OR (arDieBoltTempFb_C[39] > 315.0);
    IF NOT abBoltFault[39] THEN
        arBoltIntegral[39] := arBoltIntegral[39] + (rBoltKi * arBoltErr_um[39] * rDt_s);
        IF arBoltIntegral[39] > 35.0 THEN arBoltIntegral[39] := 35.0; ELSIF arBoltIntegral[39] < -35.0 THEN arBoltIntegral[39] := -35.0; END_IF;
        arBoltRawDuty_pct[39] := rBoltBiasBase_pct + arU_Control[4] + (rBoltKp * arBoltErr_um[39]) + arBoltIntegral[39] + (rBoltKd * (arBoltErr_um[39] - arBoltPrevErr_um[39]) / rDt_s);
    ELSE
        arBoltRawDuty_pct[39] := 0.0;
        nBoltFaultCount := nBoltFaultCount + 1;
    END_IF;
    arBoltPrevErr_um[39] := arBoltErr_um[39];
    IF arBoltRawDuty_pct[39] > 100.0 THEN arBoltRawDuty_pct[39] := 100.0; ELSIF arBoltRawDuty_pct[39] < 0.0 THEN arBoltRawDuty_pct[39] := 0.0; END_IF;
    arBoltThermalState_C[39] := arBoltThermalState_C[39] + (rDt_s/rBoltThermalTimeConst_s)*((rDieBodyMeanTemp_C+(0.65*arBoltRawDuty_pct[39]))-arBoltThermalState_C[39]);
    arEstDieBoltGap_um[39] := rBoltMaxLipTravel_um - ((arBoltThermalState_C[39] - rDieBodyMeanTemp_C) * 2.45);
    IF arEstDieBoltGap_um[39] < 80.0 THEN arEstDieBoltGap_um[39] := 80.0; ELSIF arEstDieBoltGap_um[39] > 650.0 THEN arEstDieBoltGap_um[39] := 650.0; END_IF;
    rTmpSum := rTmpSum + arBoltRawDuty_pct[39];
    (* Bolt 40 (Pitch 1706.25 [mm]): 5-Point Thermal Decoupling + PID + Lip Deflection [um] *)
    rTmpLaneErr := (arCdGaugeLane_um[40] - rCdProfileMean_um) * 1.00;
    arBoltErr_um[40] := (rBoltKernel_Center*rTmpLaneErr) - (rBoltKernel_Adj1*((arCdGaugeLane_um[39]-rCdProfileMean_um)+(arCdGaugeLane_um[41]-rCdProfileMean_um))) - (rBoltKernel_Adj2*((arCdGaugeLane_um[38]-rCdProfileMean_um)+(arCdGaugeLane_um[42]-rCdProfileMean_um)));
    IF ABS(arBoltErr_um[40]) < rBoltDeadband_um THEN arBoltErr_um[40] := 0.0; END_IF;
    abBoltFault[40] := ((arCmdDieBoltDuty_pct[40] > 25.0) AND (arDieBoltCurrentFb_A[40] < 0.15)) OR (arDieBoltCurrentFb_A[40] > 6.50) OR (arDieBoltTempFb_C[40] > 315.0);
    IF NOT abBoltFault[40] THEN
        arBoltIntegral[40] := arBoltIntegral[40] + (rBoltKi * arBoltErr_um[40] * rDt_s);
        IF arBoltIntegral[40] > 35.0 THEN arBoltIntegral[40] := 35.0; ELSIF arBoltIntegral[40] < -35.0 THEN arBoltIntegral[40] := -35.0; END_IF;
        arBoltRawDuty_pct[40] := rBoltBiasBase_pct + arU_Control[4] + (rBoltKp * arBoltErr_um[40]) + arBoltIntegral[40] + (rBoltKd * (arBoltErr_um[40] - arBoltPrevErr_um[40]) / rDt_s);
    ELSE
        arBoltRawDuty_pct[40] := 0.0;
        nBoltFaultCount := nBoltFaultCount + 1;
    END_IF;
    arBoltPrevErr_um[40] := arBoltErr_um[40];
    IF arBoltRawDuty_pct[40] > 100.0 THEN arBoltRawDuty_pct[40] := 100.0; ELSIF arBoltRawDuty_pct[40] < 0.0 THEN arBoltRawDuty_pct[40] := 0.0; END_IF;
    arBoltThermalState_C[40] := arBoltThermalState_C[40] + (rDt_s/rBoltThermalTimeConst_s)*((rDieBodyMeanTemp_C+(0.65*arBoltRawDuty_pct[40]))-arBoltThermalState_C[40]);
    arEstDieBoltGap_um[40] := rBoltMaxLipTravel_um - ((arBoltThermalState_C[40] - rDieBodyMeanTemp_C) * 2.45);
    IF arEstDieBoltGap_um[40] < 80.0 THEN arEstDieBoltGap_um[40] := 80.0; ELSIF arEstDieBoltGap_um[40] > 650.0 THEN arEstDieBoltGap_um[40] := 650.0; END_IF;
    rTmpSum := rTmpSum + arBoltRawDuty_pct[40];
    (* Bolt 41 (Pitch 1750.00 [mm]): 5-Point Thermal Decoupling + PID + Lip Deflection [um] *)
    rTmpLaneErr := (arCdGaugeLane_um[41] - rCdProfileMean_um) * 1.00;
    arBoltErr_um[41] := (rBoltKernel_Center*rTmpLaneErr) - (rBoltKernel_Adj1*((arCdGaugeLane_um[40]-rCdProfileMean_um)+(arCdGaugeLane_um[42]-rCdProfileMean_um))) - (rBoltKernel_Adj2*((arCdGaugeLane_um[39]-rCdProfileMean_um)+(arCdGaugeLane_um[43]-rCdProfileMean_um)));
    IF ABS(arBoltErr_um[41]) < rBoltDeadband_um THEN arBoltErr_um[41] := 0.0; END_IF;
    abBoltFault[41] := ((arCmdDieBoltDuty_pct[41] > 25.0) AND (arDieBoltCurrentFb_A[41] < 0.15)) OR (arDieBoltCurrentFb_A[41] > 6.50) OR (arDieBoltTempFb_C[41] > 315.0);
    IF NOT abBoltFault[41] THEN
        arBoltIntegral[41] := arBoltIntegral[41] + (rBoltKi * arBoltErr_um[41] * rDt_s);
        IF arBoltIntegral[41] > 35.0 THEN arBoltIntegral[41] := 35.0; ELSIF arBoltIntegral[41] < -35.0 THEN arBoltIntegral[41] := -35.0; END_IF;
        arBoltRawDuty_pct[41] := rBoltBiasBase_pct + arU_Control[4] + (rBoltKp * arBoltErr_um[41]) + arBoltIntegral[41] + (rBoltKd * (arBoltErr_um[41] - arBoltPrevErr_um[41]) / rDt_s);
    ELSE
        arBoltRawDuty_pct[41] := 0.0;
        nBoltFaultCount := nBoltFaultCount + 1;
    END_IF;
    arBoltPrevErr_um[41] := arBoltErr_um[41];
    IF arBoltRawDuty_pct[41] > 100.0 THEN arBoltRawDuty_pct[41] := 100.0; ELSIF arBoltRawDuty_pct[41] < 0.0 THEN arBoltRawDuty_pct[41] := 0.0; END_IF;
    arBoltThermalState_C[41] := arBoltThermalState_C[41] + (rDt_s/rBoltThermalTimeConst_s)*((rDieBodyMeanTemp_C+(0.65*arBoltRawDuty_pct[41]))-arBoltThermalState_C[41]);
    arEstDieBoltGap_um[41] := rBoltMaxLipTravel_um - ((arBoltThermalState_C[41] - rDieBodyMeanTemp_C) * 2.45);
    IF arEstDieBoltGap_um[41] < 80.0 THEN arEstDieBoltGap_um[41] := 80.0; ELSIF arEstDieBoltGap_um[41] > 650.0 THEN arEstDieBoltGap_um[41] := 650.0; END_IF;
    rTmpSum := rTmpSum + arBoltRawDuty_pct[41];
    (* Bolt 42 (Pitch 1793.75 [mm]): 5-Point Thermal Decoupling + PID + Lip Deflection [um] *)
    rTmpLaneErr := (arCdGaugeLane_um[42] - rCdProfileMean_um) * 1.00;
    arBoltErr_um[42] := (rBoltKernel_Center*rTmpLaneErr) - (rBoltKernel_Adj1*((arCdGaugeLane_um[41]-rCdProfileMean_um)+(arCdGaugeLane_um[43]-rCdProfileMean_um))) - (rBoltKernel_Adj2*((arCdGaugeLane_um[40]-rCdProfileMean_um)+(arCdGaugeLane_um[44]-rCdProfileMean_um)));
    IF ABS(arBoltErr_um[42]) < rBoltDeadband_um THEN arBoltErr_um[42] := 0.0; END_IF;
    abBoltFault[42] := ((arCmdDieBoltDuty_pct[42] > 25.0) AND (arDieBoltCurrentFb_A[42] < 0.15)) OR (arDieBoltCurrentFb_A[42] > 6.50) OR (arDieBoltTempFb_C[42] > 315.0);
    IF NOT abBoltFault[42] THEN
        arBoltIntegral[42] := arBoltIntegral[42] + (rBoltKi * arBoltErr_um[42] * rDt_s);
        IF arBoltIntegral[42] > 35.0 THEN arBoltIntegral[42] := 35.0; ELSIF arBoltIntegral[42] < -35.0 THEN arBoltIntegral[42] := -35.0; END_IF;
        arBoltRawDuty_pct[42] := rBoltBiasBase_pct + arU_Control[4] + (rBoltKp * arBoltErr_um[42]) + arBoltIntegral[42] + (rBoltKd * (arBoltErr_um[42] - arBoltPrevErr_um[42]) / rDt_s);
    ELSE
        arBoltRawDuty_pct[42] := 0.0;
        nBoltFaultCount := nBoltFaultCount + 1;
    END_IF;
    arBoltPrevErr_um[42] := arBoltErr_um[42];
    IF arBoltRawDuty_pct[42] > 100.0 THEN arBoltRawDuty_pct[42] := 100.0; ELSIF arBoltRawDuty_pct[42] < 0.0 THEN arBoltRawDuty_pct[42] := 0.0; END_IF;
    arBoltThermalState_C[42] := arBoltThermalState_C[42] + (rDt_s/rBoltThermalTimeConst_s)*((rDieBodyMeanTemp_C+(0.65*arBoltRawDuty_pct[42]))-arBoltThermalState_C[42]);
    arEstDieBoltGap_um[42] := rBoltMaxLipTravel_um - ((arBoltThermalState_C[42] - rDieBodyMeanTemp_C) * 2.45);
    IF arEstDieBoltGap_um[42] < 80.0 THEN arEstDieBoltGap_um[42] := 80.0; ELSIF arEstDieBoltGap_um[42] > 650.0 THEN arEstDieBoltGap_um[42] := 650.0; END_IF;
    rTmpSum := rTmpSum + arBoltRawDuty_pct[42];
    (* Bolt 43 (Pitch 1837.50 [mm]): 5-Point Thermal Decoupling + PID + Lip Deflection [um] *)
    rTmpLaneErr := (arCdGaugeLane_um[43] - rCdProfileMean_um) * 1.00;
    arBoltErr_um[43] := (rBoltKernel_Center*rTmpLaneErr) - (rBoltKernel_Adj1*((arCdGaugeLane_um[42]-rCdProfileMean_um)+(arCdGaugeLane_um[44]-rCdProfileMean_um))) - (rBoltKernel_Adj2*((arCdGaugeLane_um[41]-rCdProfileMean_um)+(arCdGaugeLane_um[45]-rCdProfileMean_um)));
    IF ABS(arBoltErr_um[43]) < rBoltDeadband_um THEN arBoltErr_um[43] := 0.0; END_IF;
    abBoltFault[43] := ((arCmdDieBoltDuty_pct[43] > 25.0) AND (arDieBoltCurrentFb_A[43] < 0.15)) OR (arDieBoltCurrentFb_A[43] > 6.50) OR (arDieBoltTempFb_C[43] > 315.0);
    IF NOT abBoltFault[43] THEN
        arBoltIntegral[43] := arBoltIntegral[43] + (rBoltKi * arBoltErr_um[43] * rDt_s);
        IF arBoltIntegral[43] > 35.0 THEN arBoltIntegral[43] := 35.0; ELSIF arBoltIntegral[43] < -35.0 THEN arBoltIntegral[43] := -35.0; END_IF;
        arBoltRawDuty_pct[43] := rBoltBiasBase_pct + arU_Control[4] + (rBoltKp * arBoltErr_um[43]) + arBoltIntegral[43] + (rBoltKd * (arBoltErr_um[43] - arBoltPrevErr_um[43]) / rDt_s);
    ELSE
        arBoltRawDuty_pct[43] := 0.0;
        nBoltFaultCount := nBoltFaultCount + 1;
    END_IF;
    arBoltPrevErr_um[43] := arBoltErr_um[43];
    IF arBoltRawDuty_pct[43] > 100.0 THEN arBoltRawDuty_pct[43] := 100.0; ELSIF arBoltRawDuty_pct[43] < 0.0 THEN arBoltRawDuty_pct[43] := 0.0; END_IF;
    arBoltThermalState_C[43] := arBoltThermalState_C[43] + (rDt_s/rBoltThermalTimeConst_s)*((rDieBodyMeanTemp_C+(0.65*arBoltRawDuty_pct[43]))-arBoltThermalState_C[43]);
    arEstDieBoltGap_um[43] := rBoltMaxLipTravel_um - ((arBoltThermalState_C[43] - rDieBodyMeanTemp_C) * 2.45);
    IF arEstDieBoltGap_um[43] < 80.0 THEN arEstDieBoltGap_um[43] := 80.0; ELSIF arEstDieBoltGap_um[43] > 650.0 THEN arEstDieBoltGap_um[43] := 650.0; END_IF;
    rTmpSum := rTmpSum + arBoltRawDuty_pct[43];
    (* Bolt 44 (Pitch 1881.25 [mm]): 5-Point Thermal Decoupling + PID + Lip Deflection [um] *)
    rTmpLaneErr := (arCdGaugeLane_um[44] - rCdProfileMean_um) * 1.00;
    arBoltErr_um[44] := (rBoltKernel_Center*rTmpLaneErr) - (rBoltKernel_Adj1*((arCdGaugeLane_um[43]-rCdProfileMean_um)+(arCdGaugeLane_um[45]-rCdProfileMean_um))) - (rBoltKernel_Adj2*((arCdGaugeLane_um[42]-rCdProfileMean_um)+(arCdGaugeLane_um[46]-rCdProfileMean_um)));
    IF ABS(arBoltErr_um[44]) < rBoltDeadband_um THEN arBoltErr_um[44] := 0.0; END_IF;
    abBoltFault[44] := ((arCmdDieBoltDuty_pct[44] > 25.0) AND (arDieBoltCurrentFb_A[44] < 0.15)) OR (arDieBoltCurrentFb_A[44] > 6.50) OR (arDieBoltTempFb_C[44] > 315.0);
    IF NOT abBoltFault[44] THEN
        arBoltIntegral[44] := arBoltIntegral[44] + (rBoltKi * arBoltErr_um[44] * rDt_s);
        IF arBoltIntegral[44] > 35.0 THEN arBoltIntegral[44] := 35.0; ELSIF arBoltIntegral[44] < -35.0 THEN arBoltIntegral[44] := -35.0; END_IF;
        arBoltRawDuty_pct[44] := rBoltBiasBase_pct + arU_Control[4] + (rBoltKp * arBoltErr_um[44]) + arBoltIntegral[44] + (rBoltKd * (arBoltErr_um[44] - arBoltPrevErr_um[44]) / rDt_s);
    ELSE
        arBoltRawDuty_pct[44] := 0.0;
        nBoltFaultCount := nBoltFaultCount + 1;
    END_IF;
    arBoltPrevErr_um[44] := arBoltErr_um[44];
    IF arBoltRawDuty_pct[44] > 100.0 THEN arBoltRawDuty_pct[44] := 100.0; ELSIF arBoltRawDuty_pct[44] < 0.0 THEN arBoltRawDuty_pct[44] := 0.0; END_IF;
    arBoltThermalState_C[44] := arBoltThermalState_C[44] + (rDt_s/rBoltThermalTimeConst_s)*((rDieBodyMeanTemp_C+(0.65*arBoltRawDuty_pct[44]))-arBoltThermalState_C[44]);
    arEstDieBoltGap_um[44] := rBoltMaxLipTravel_um - ((arBoltThermalState_C[44] - rDieBodyMeanTemp_C) * 2.45);
    IF arEstDieBoltGap_um[44] < 80.0 THEN arEstDieBoltGap_um[44] := 80.0; ELSIF arEstDieBoltGap_um[44] > 650.0 THEN arEstDieBoltGap_um[44] := 650.0; END_IF;
    rTmpSum := rTmpSum + arBoltRawDuty_pct[44];
    (* Bolt 45 (Pitch 1925.00 [mm]): 5-Point Thermal Decoupling + PID + Lip Deflection [um] *)
    rTmpLaneErr := (arCdGaugeLane_um[45] - rCdProfileMean_um) * 1.00;
    arBoltErr_um[45] := (rBoltKernel_Center*rTmpLaneErr) - (rBoltKernel_Adj1*((arCdGaugeLane_um[44]-rCdProfileMean_um)+(arCdGaugeLane_um[46]-rCdProfileMean_um))) - (rBoltKernel_Adj2*((arCdGaugeLane_um[43]-rCdProfileMean_um)+(arCdGaugeLane_um[47]-rCdProfileMean_um)));
    IF ABS(arBoltErr_um[45]) < rBoltDeadband_um THEN arBoltErr_um[45] := 0.0; END_IF;
    abBoltFault[45] := ((arCmdDieBoltDuty_pct[45] > 25.0) AND (arDieBoltCurrentFb_A[45] < 0.15)) OR (arDieBoltCurrentFb_A[45] > 6.50) OR (arDieBoltTempFb_C[45] > 315.0);
    IF NOT abBoltFault[45] THEN
        arBoltIntegral[45] := arBoltIntegral[45] + (rBoltKi * arBoltErr_um[45] * rDt_s);
        IF arBoltIntegral[45] > 35.0 THEN arBoltIntegral[45] := 35.0; ELSIF arBoltIntegral[45] < -35.0 THEN arBoltIntegral[45] := -35.0; END_IF;
        arBoltRawDuty_pct[45] := rBoltBiasBase_pct + arU_Control[4] + (rBoltKp * arBoltErr_um[45]) + arBoltIntegral[45] + (rBoltKd * (arBoltErr_um[45] - arBoltPrevErr_um[45]) / rDt_s);
    ELSE
        arBoltRawDuty_pct[45] := 0.0;
        nBoltFaultCount := nBoltFaultCount + 1;
    END_IF;
    arBoltPrevErr_um[45] := arBoltErr_um[45];
    IF arBoltRawDuty_pct[45] > 100.0 THEN arBoltRawDuty_pct[45] := 100.0; ELSIF arBoltRawDuty_pct[45] < 0.0 THEN arBoltRawDuty_pct[45] := 0.0; END_IF;
    arBoltThermalState_C[45] := arBoltThermalState_C[45] + (rDt_s/rBoltThermalTimeConst_s)*((rDieBodyMeanTemp_C+(0.65*arBoltRawDuty_pct[45]))-arBoltThermalState_C[45]);
    arEstDieBoltGap_um[45] := rBoltMaxLipTravel_um - ((arBoltThermalState_C[45] - rDieBodyMeanTemp_C) * 2.45);
    IF arEstDieBoltGap_um[45] < 80.0 THEN arEstDieBoltGap_um[45] := 80.0; ELSIF arEstDieBoltGap_um[45] > 650.0 THEN arEstDieBoltGap_um[45] := 650.0; END_IF;
    rTmpSum := rTmpSum + arBoltRawDuty_pct[45];
    (* Bolt 46 (Pitch 1968.75 [mm]): 5-Point Thermal Decoupling + PID + Lip Deflection [um] *)
    rTmpLaneErr := (arCdGaugeLane_um[46] - rCdProfileMean_um) * 1.00;
    arBoltErr_um[46] := (rBoltKernel_Center*rTmpLaneErr) - (rBoltKernel_Adj1*((arCdGaugeLane_um[45]-rCdProfileMean_um)+(arCdGaugeLane_um[47]-rCdProfileMean_um))) - (rBoltKernel_Adj2*((arCdGaugeLane_um[44]-rCdProfileMean_um)+(arCdGaugeLane_um[48]-rCdProfileMean_um)));
    IF ABS(arBoltErr_um[46]) < rBoltDeadband_um THEN arBoltErr_um[46] := 0.0; END_IF;
    abBoltFault[46] := ((arCmdDieBoltDuty_pct[46] > 25.0) AND (arDieBoltCurrentFb_A[46] < 0.15)) OR (arDieBoltCurrentFb_A[46] > 6.50) OR (arDieBoltTempFb_C[46] > 315.0);
    IF NOT abBoltFault[46] THEN
        arBoltIntegral[46] := arBoltIntegral[46] + (rBoltKi * arBoltErr_um[46] * rDt_s);
        IF arBoltIntegral[46] > 35.0 THEN arBoltIntegral[46] := 35.0; ELSIF arBoltIntegral[46] < -35.0 THEN arBoltIntegral[46] := -35.0; END_IF;
        arBoltRawDuty_pct[46] := rBoltBiasBase_pct + arU_Control[4] + (rBoltKp * arBoltErr_um[46]) + arBoltIntegral[46] + (rBoltKd * (arBoltErr_um[46] - arBoltPrevErr_um[46]) / rDt_s);
    ELSE
        arBoltRawDuty_pct[46] := 0.0;
        nBoltFaultCount := nBoltFaultCount + 1;
    END_IF;
    arBoltPrevErr_um[46] := arBoltErr_um[46];
    IF arBoltRawDuty_pct[46] > 100.0 THEN arBoltRawDuty_pct[46] := 100.0; ELSIF arBoltRawDuty_pct[46] < 0.0 THEN arBoltRawDuty_pct[46] := 0.0; END_IF;
    arBoltThermalState_C[46] := arBoltThermalState_C[46] + (rDt_s/rBoltThermalTimeConst_s)*((rDieBodyMeanTemp_C+(0.65*arBoltRawDuty_pct[46]))-arBoltThermalState_C[46]);
    arEstDieBoltGap_um[46] := rBoltMaxLipTravel_um - ((arBoltThermalState_C[46] - rDieBodyMeanTemp_C) * 2.45);
    IF arEstDieBoltGap_um[46] < 80.0 THEN arEstDieBoltGap_um[46] := 80.0; ELSIF arEstDieBoltGap_um[46] > 650.0 THEN arEstDieBoltGap_um[46] := 650.0; END_IF;
    rTmpSum := rTmpSum + arBoltRawDuty_pct[46];
    (* Bolt 47 (Pitch 2012.50 [mm]): 5-Point Thermal Decoupling + PID + Lip Deflection [um] *)
    rTmpLaneErr := (arCdGaugeLane_um[47] - rCdProfileMean_um) * 1.00;
    arBoltErr_um[47] := (rBoltKernel_Center*rTmpLaneErr) - (rBoltKernel_Adj1*((arCdGaugeLane_um[46]-rCdProfileMean_um)+(arCdGaugeLane_um[48]-rCdProfileMean_um))) - (rBoltKernel_Adj2*((arCdGaugeLane_um[45]-rCdProfileMean_um)+(arCdGaugeLane_um[49]-rCdProfileMean_um)));
    IF ABS(arBoltErr_um[47]) < rBoltDeadband_um THEN arBoltErr_um[47] := 0.0; END_IF;
    abBoltFault[47] := ((arCmdDieBoltDuty_pct[47] > 25.0) AND (arDieBoltCurrentFb_A[47] < 0.15)) OR (arDieBoltCurrentFb_A[47] > 6.50) OR (arDieBoltTempFb_C[47] > 315.0);
    IF NOT abBoltFault[47] THEN
        arBoltIntegral[47] := arBoltIntegral[47] + (rBoltKi * arBoltErr_um[47] * rDt_s);
        IF arBoltIntegral[47] > 35.0 THEN arBoltIntegral[47] := 35.0; ELSIF arBoltIntegral[47] < -35.0 THEN arBoltIntegral[47] := -35.0; END_IF;
        arBoltRawDuty_pct[47] := rBoltBiasBase_pct + arU_Control[4] + (rBoltKp * arBoltErr_um[47]) + arBoltIntegral[47] + (rBoltKd * (arBoltErr_um[47] - arBoltPrevErr_um[47]) / rDt_s);
    ELSE
        arBoltRawDuty_pct[47] := 0.0;
        nBoltFaultCount := nBoltFaultCount + 1;
    END_IF;
    arBoltPrevErr_um[47] := arBoltErr_um[47];
    IF arBoltRawDuty_pct[47] > 100.0 THEN arBoltRawDuty_pct[47] := 100.0; ELSIF arBoltRawDuty_pct[47] < 0.0 THEN arBoltRawDuty_pct[47] := 0.0; END_IF;
    arBoltThermalState_C[47] := arBoltThermalState_C[47] + (rDt_s/rBoltThermalTimeConst_s)*((rDieBodyMeanTemp_C+(0.65*arBoltRawDuty_pct[47]))-arBoltThermalState_C[47]);
    arEstDieBoltGap_um[47] := rBoltMaxLipTravel_um - ((arBoltThermalState_C[47] - rDieBodyMeanTemp_C) * 2.45);
    IF arEstDieBoltGap_um[47] < 80.0 THEN arEstDieBoltGap_um[47] := 80.0; ELSIF arEstDieBoltGap_um[47] > 650.0 THEN arEstDieBoltGap_um[47] := 650.0; END_IF;
    rTmpSum := rTmpSum + arBoltRawDuty_pct[47];
    (* Bolt 48 (Pitch 2056.25 [mm]): 5-Point Thermal Decoupling + PID + Lip Deflection [um] *)
    rTmpLaneErr := (arCdGaugeLane_um[48] - rCdProfileMean_um) * 1.00;
    arBoltErr_um[48] := (rBoltKernel_Center*rTmpLaneErr) - (rBoltKernel_Adj1*((arCdGaugeLane_um[47]-rCdProfileMean_um)+(arCdGaugeLane_um[49]-rCdProfileMean_um))) - (rBoltKernel_Adj2*((arCdGaugeLane_um[46]-rCdProfileMean_um)+(arCdGaugeLane_um[50]-rCdProfileMean_um)));
    IF ABS(arBoltErr_um[48]) < rBoltDeadband_um THEN arBoltErr_um[48] := 0.0; END_IF;
    abBoltFault[48] := ((arCmdDieBoltDuty_pct[48] > 25.0) AND (arDieBoltCurrentFb_A[48] < 0.15)) OR (arDieBoltCurrentFb_A[48] > 6.50) OR (arDieBoltTempFb_C[48] > 315.0);
    IF NOT abBoltFault[48] THEN
        arBoltIntegral[48] := arBoltIntegral[48] + (rBoltKi * arBoltErr_um[48] * rDt_s);
        IF arBoltIntegral[48] > 35.0 THEN arBoltIntegral[48] := 35.0; ELSIF arBoltIntegral[48] < -35.0 THEN arBoltIntegral[48] := -35.0; END_IF;
        arBoltRawDuty_pct[48] := rBoltBiasBase_pct + arU_Control[4] + (rBoltKp * arBoltErr_um[48]) + arBoltIntegral[48] + (rBoltKd * (arBoltErr_um[48] - arBoltPrevErr_um[48]) / rDt_s);
    ELSE
        arBoltRawDuty_pct[48] := 0.0;
        nBoltFaultCount := nBoltFaultCount + 1;
    END_IF;
    arBoltPrevErr_um[48] := arBoltErr_um[48];
    IF arBoltRawDuty_pct[48] > 100.0 THEN arBoltRawDuty_pct[48] := 100.0; ELSIF arBoltRawDuty_pct[48] < 0.0 THEN arBoltRawDuty_pct[48] := 0.0; END_IF;
    arBoltThermalState_C[48] := arBoltThermalState_C[48] + (rDt_s/rBoltThermalTimeConst_s)*((rDieBodyMeanTemp_C+(0.65*arBoltRawDuty_pct[48]))-arBoltThermalState_C[48]);
    arEstDieBoltGap_um[48] := rBoltMaxLipTravel_um - ((arBoltThermalState_C[48] - rDieBodyMeanTemp_C) * 2.45);
    IF arEstDieBoltGap_um[48] < 80.0 THEN arEstDieBoltGap_um[48] := 80.0; ELSIF arEstDieBoltGap_um[48] > 650.0 THEN arEstDieBoltGap_um[48] := 650.0; END_IF;
    rTmpSum := rTmpSum + arBoltRawDuty_pct[48];
    (* Bolt 49 (Pitch 2100.00 [mm]): 5-Point Thermal Decoupling + PID + Lip Deflection [um] *)
    rTmpLaneErr := (arCdGaugeLane_um[49] - rCdProfileMean_um) * 1.00;
    arBoltErr_um[49] := (rBoltKernel_Center*rTmpLaneErr) - (rBoltKernel_Adj1*((arCdGaugeLane_um[48]-rCdProfileMean_um)+(arCdGaugeLane_um[50]-rCdProfileMean_um))) - (rBoltKernel_Adj2*((arCdGaugeLane_um[47]-rCdProfileMean_um)+(arCdGaugeLane_um[51]-rCdProfileMean_um)));
    IF ABS(arBoltErr_um[49]) < rBoltDeadband_um THEN arBoltErr_um[49] := 0.0; END_IF;
    abBoltFault[49] := ((arCmdDieBoltDuty_pct[49] > 25.0) AND (arDieBoltCurrentFb_A[49] < 0.15)) OR (arDieBoltCurrentFb_A[49] > 6.50) OR (arDieBoltTempFb_C[49] > 315.0);
    IF NOT abBoltFault[49] THEN
        arBoltIntegral[49] := arBoltIntegral[49] + (rBoltKi * arBoltErr_um[49] * rDt_s);
        IF arBoltIntegral[49] > 35.0 THEN arBoltIntegral[49] := 35.0; ELSIF arBoltIntegral[49] < -35.0 THEN arBoltIntegral[49] := -35.0; END_IF;
        arBoltRawDuty_pct[49] := rBoltBiasBase_pct + arU_Control[4] + (rBoltKp * arBoltErr_um[49]) + arBoltIntegral[49] + (rBoltKd * (arBoltErr_um[49] - arBoltPrevErr_um[49]) / rDt_s);
    ELSE
        arBoltRawDuty_pct[49] := 0.0;
        nBoltFaultCount := nBoltFaultCount + 1;
    END_IF;
    arBoltPrevErr_um[49] := arBoltErr_um[49];
    IF arBoltRawDuty_pct[49] > 100.0 THEN arBoltRawDuty_pct[49] := 100.0; ELSIF arBoltRawDuty_pct[49] < 0.0 THEN arBoltRawDuty_pct[49] := 0.0; END_IF;
    arBoltThermalState_C[49] := arBoltThermalState_C[49] + (rDt_s/rBoltThermalTimeConst_s)*((rDieBodyMeanTemp_C+(0.65*arBoltRawDuty_pct[49]))-arBoltThermalState_C[49]);
    arEstDieBoltGap_um[49] := rBoltMaxLipTravel_um - ((arBoltThermalState_C[49] - rDieBodyMeanTemp_C) * 2.45);
    IF arEstDieBoltGap_um[49] < 80.0 THEN arEstDieBoltGap_um[49] := 80.0; ELSIF arEstDieBoltGap_um[49] > 650.0 THEN arEstDieBoltGap_um[49] := 650.0; END_IF;
    rTmpSum := rTmpSum + arBoltRawDuty_pct[49];
    (* Bolt 50 (Pitch 2143.75 [mm]): 5-Point Thermal Decoupling + PID + Lip Deflection [um] *)
    rTmpLaneErr := (arCdGaugeLane_um[50] - rCdProfileMean_um) * 1.00;
    arBoltErr_um[50] := (rBoltKernel_Center*rTmpLaneErr) - (rBoltKernel_Adj1*((arCdGaugeLane_um[49]-rCdProfileMean_um)+(arCdGaugeLane_um[51]-rCdProfileMean_um))) - (rBoltKernel_Adj2*((arCdGaugeLane_um[48]-rCdProfileMean_um)+(arCdGaugeLane_um[52]-rCdProfileMean_um)));
    IF ABS(arBoltErr_um[50]) < rBoltDeadband_um THEN arBoltErr_um[50] := 0.0; END_IF;
    abBoltFault[50] := ((arCmdDieBoltDuty_pct[50] > 25.0) AND (arDieBoltCurrentFb_A[50] < 0.15)) OR (arDieBoltCurrentFb_A[50] > 6.50) OR (arDieBoltTempFb_C[50] > 315.0);
    IF NOT abBoltFault[50] THEN
        arBoltIntegral[50] := arBoltIntegral[50] + (rBoltKi * arBoltErr_um[50] * rDt_s);
        IF arBoltIntegral[50] > 35.0 THEN arBoltIntegral[50] := 35.0; ELSIF arBoltIntegral[50] < -35.0 THEN arBoltIntegral[50] := -35.0; END_IF;
        arBoltRawDuty_pct[50] := rBoltBiasBase_pct + arU_Control[4] + (rBoltKp * arBoltErr_um[50]) + arBoltIntegral[50] + (rBoltKd * (arBoltErr_um[50] - arBoltPrevErr_um[50]) / rDt_s);
    ELSE
        arBoltRawDuty_pct[50] := 0.0;
        nBoltFaultCount := nBoltFaultCount + 1;
    END_IF;
    arBoltPrevErr_um[50] := arBoltErr_um[50];
    IF arBoltRawDuty_pct[50] > 100.0 THEN arBoltRawDuty_pct[50] := 100.0; ELSIF arBoltRawDuty_pct[50] < 0.0 THEN arBoltRawDuty_pct[50] := 0.0; END_IF;
    arBoltThermalState_C[50] := arBoltThermalState_C[50] + (rDt_s/rBoltThermalTimeConst_s)*((rDieBodyMeanTemp_C+(0.65*arBoltRawDuty_pct[50]))-arBoltThermalState_C[50]);
    arEstDieBoltGap_um[50] := rBoltMaxLipTravel_um - ((arBoltThermalState_C[50] - rDieBodyMeanTemp_C) * 2.45);
    IF arEstDieBoltGap_um[50] < 80.0 THEN arEstDieBoltGap_um[50] := 80.0; ELSIF arEstDieBoltGap_um[50] > 650.0 THEN arEstDieBoltGap_um[50] := 650.0; END_IF;
    rTmpSum := rTmpSum + arBoltRawDuty_pct[50];
    (* Bolt 51 (Pitch 2187.50 [mm]): 5-Point Thermal Decoupling + PID + Lip Deflection [um] *)
    rTmpLaneErr := (arCdGaugeLane_um[51] - rCdProfileMean_um) * 1.00;
    arBoltErr_um[51] := (rBoltKernel_Center*rTmpLaneErr) - (rBoltKernel_Adj1*((arCdGaugeLane_um[50]-rCdProfileMean_um)+(arCdGaugeLane_um[52]-rCdProfileMean_um))) - (rBoltKernel_Adj2*((arCdGaugeLane_um[49]-rCdProfileMean_um)+(arCdGaugeLane_um[53]-rCdProfileMean_um)));
    IF ABS(arBoltErr_um[51]) < rBoltDeadband_um THEN arBoltErr_um[51] := 0.0; END_IF;
    abBoltFault[51] := ((arCmdDieBoltDuty_pct[51] > 25.0) AND (arDieBoltCurrentFb_A[51] < 0.15)) OR (arDieBoltCurrentFb_A[51] > 6.50) OR (arDieBoltTempFb_C[51] > 315.0);
    IF NOT abBoltFault[51] THEN
        arBoltIntegral[51] := arBoltIntegral[51] + (rBoltKi * arBoltErr_um[51] * rDt_s);
        IF arBoltIntegral[51] > 35.0 THEN arBoltIntegral[51] := 35.0; ELSIF arBoltIntegral[51] < -35.0 THEN arBoltIntegral[51] := -35.0; END_IF;
        arBoltRawDuty_pct[51] := rBoltBiasBase_pct + arU_Control[4] + (rBoltKp * arBoltErr_um[51]) + arBoltIntegral[51] + (rBoltKd * (arBoltErr_um[51] - arBoltPrevErr_um[51]) / rDt_s);
    ELSE
        arBoltRawDuty_pct[51] := 0.0;
        nBoltFaultCount := nBoltFaultCount + 1;
    END_IF;
    arBoltPrevErr_um[51] := arBoltErr_um[51];
    IF arBoltRawDuty_pct[51] > 100.0 THEN arBoltRawDuty_pct[51] := 100.0; ELSIF arBoltRawDuty_pct[51] < 0.0 THEN arBoltRawDuty_pct[51] := 0.0; END_IF;
    arBoltThermalState_C[51] := arBoltThermalState_C[51] + (rDt_s/rBoltThermalTimeConst_s)*((rDieBodyMeanTemp_C+(0.65*arBoltRawDuty_pct[51]))-arBoltThermalState_C[51]);
    arEstDieBoltGap_um[51] := rBoltMaxLipTravel_um - ((arBoltThermalState_C[51] - rDieBodyMeanTemp_C) * 2.45);
    IF arEstDieBoltGap_um[51] < 80.0 THEN arEstDieBoltGap_um[51] := 80.0; ELSIF arEstDieBoltGap_um[51] > 650.0 THEN arEstDieBoltGap_um[51] := 650.0; END_IF;
    rTmpSum := rTmpSum + arBoltRawDuty_pct[51];
    (* Bolt 52 (Pitch 2231.25 [mm]): 5-Point Thermal Decoupling + PID + Lip Deflection [um] *)
    rTmpLaneErr := (arCdGaugeLane_um[52] - rCdProfileMean_um) * 1.00;
    arBoltErr_um[52] := (rBoltKernel_Center*rTmpLaneErr) - (rBoltKernel_Adj1*((arCdGaugeLane_um[51]-rCdProfileMean_um)+(arCdGaugeLane_um[53]-rCdProfileMean_um))) - (rBoltKernel_Adj2*((arCdGaugeLane_um[50]-rCdProfileMean_um)+(arCdGaugeLane_um[54]-rCdProfileMean_um)));
    IF ABS(arBoltErr_um[52]) < rBoltDeadband_um THEN arBoltErr_um[52] := 0.0; END_IF;
    abBoltFault[52] := ((arCmdDieBoltDuty_pct[52] > 25.0) AND (arDieBoltCurrentFb_A[52] < 0.15)) OR (arDieBoltCurrentFb_A[52] > 6.50) OR (arDieBoltTempFb_C[52] > 315.0);
    IF NOT abBoltFault[52] THEN
        arBoltIntegral[52] := arBoltIntegral[52] + (rBoltKi * arBoltErr_um[52] * rDt_s);
        IF arBoltIntegral[52] > 35.0 THEN arBoltIntegral[52] := 35.0; ELSIF arBoltIntegral[52] < -35.0 THEN arBoltIntegral[52] := -35.0; END_IF;
        arBoltRawDuty_pct[52] := rBoltBiasBase_pct + arU_Control[4] + (rBoltKp * arBoltErr_um[52]) + arBoltIntegral[52] + (rBoltKd * (arBoltErr_um[52] - arBoltPrevErr_um[52]) / rDt_s);
    ELSE
        arBoltRawDuty_pct[52] := 0.0;
        nBoltFaultCount := nBoltFaultCount + 1;
    END_IF;
    arBoltPrevErr_um[52] := arBoltErr_um[52];
    IF arBoltRawDuty_pct[52] > 100.0 THEN arBoltRawDuty_pct[52] := 100.0; ELSIF arBoltRawDuty_pct[52] < 0.0 THEN arBoltRawDuty_pct[52] := 0.0; END_IF;
    arBoltThermalState_C[52] := arBoltThermalState_C[52] + (rDt_s/rBoltThermalTimeConst_s)*((rDieBodyMeanTemp_C+(0.65*arBoltRawDuty_pct[52]))-arBoltThermalState_C[52]);
    arEstDieBoltGap_um[52] := rBoltMaxLipTravel_um - ((arBoltThermalState_C[52] - rDieBodyMeanTemp_C) * 2.45);
    IF arEstDieBoltGap_um[52] < 80.0 THEN arEstDieBoltGap_um[52] := 80.0; ELSIF arEstDieBoltGap_um[52] > 650.0 THEN arEstDieBoltGap_um[52] := 650.0; END_IF;
    rTmpSum := rTmpSum + arBoltRawDuty_pct[52];
    (* Bolt 53 (Pitch 2275.00 [mm]): 5-Point Thermal Decoupling + PID + Lip Deflection [um] *)
    rTmpLaneErr := (arCdGaugeLane_um[53] - rCdProfileMean_um) * 1.00;
    arBoltErr_um[53] := (rBoltKernel_Center*rTmpLaneErr) - (rBoltKernel_Adj1*((arCdGaugeLane_um[52]-rCdProfileMean_um)+(arCdGaugeLane_um[54]-rCdProfileMean_um))) - (rBoltKernel_Adj2*((arCdGaugeLane_um[51]-rCdProfileMean_um)+(arCdGaugeLane_um[55]-rCdProfileMean_um)));
    IF ABS(arBoltErr_um[53]) < rBoltDeadband_um THEN arBoltErr_um[53] := 0.0; END_IF;
    abBoltFault[53] := ((arCmdDieBoltDuty_pct[53] > 25.0) AND (arDieBoltCurrentFb_A[53] < 0.15)) OR (arDieBoltCurrentFb_A[53] > 6.50) OR (arDieBoltTempFb_C[53] > 315.0);
    IF NOT abBoltFault[53] THEN
        arBoltIntegral[53] := arBoltIntegral[53] + (rBoltKi * arBoltErr_um[53] * rDt_s);
        IF arBoltIntegral[53] > 35.0 THEN arBoltIntegral[53] := 35.0; ELSIF arBoltIntegral[53] < -35.0 THEN arBoltIntegral[53] := -35.0; END_IF;
        arBoltRawDuty_pct[53] := rBoltBiasBase_pct + arU_Control[4] + (rBoltKp * arBoltErr_um[53]) + arBoltIntegral[53] + (rBoltKd * (arBoltErr_um[53] - arBoltPrevErr_um[53]) / rDt_s);
    ELSE
        arBoltRawDuty_pct[53] := 0.0;
        nBoltFaultCount := nBoltFaultCount + 1;
    END_IF;
    arBoltPrevErr_um[53] := arBoltErr_um[53];
    IF arBoltRawDuty_pct[53] > 100.0 THEN arBoltRawDuty_pct[53] := 100.0; ELSIF arBoltRawDuty_pct[53] < 0.0 THEN arBoltRawDuty_pct[53] := 0.0; END_IF;
    arBoltThermalState_C[53] := arBoltThermalState_C[53] + (rDt_s/rBoltThermalTimeConst_s)*((rDieBodyMeanTemp_C+(0.65*arBoltRawDuty_pct[53]))-arBoltThermalState_C[53]);
    arEstDieBoltGap_um[53] := rBoltMaxLipTravel_um - ((arBoltThermalState_C[53] - rDieBodyMeanTemp_C) * 2.45);
    IF arEstDieBoltGap_um[53] < 80.0 THEN arEstDieBoltGap_um[53] := 80.0; ELSIF arEstDieBoltGap_um[53] > 650.0 THEN arEstDieBoltGap_um[53] := 650.0; END_IF;
    rTmpSum := rTmpSum + arBoltRawDuty_pct[53];
    (* Bolt 54 (Pitch 2318.75 [mm]): 5-Point Thermal Decoupling + PID + Lip Deflection [um] *)
    rTmpLaneErr := (arCdGaugeLane_um[54] - rCdProfileMean_um) * 1.00;
    arBoltErr_um[54] := (rBoltKernel_Center*rTmpLaneErr) - (rBoltKernel_Adj1*((arCdGaugeLane_um[53]-rCdProfileMean_um)+(arCdGaugeLane_um[55]-rCdProfileMean_um))) - (rBoltKernel_Adj2*((arCdGaugeLane_um[52]-rCdProfileMean_um)+(arCdGaugeLane_um[56]-rCdProfileMean_um)));
    IF ABS(arBoltErr_um[54]) < rBoltDeadband_um THEN arBoltErr_um[54] := 0.0; END_IF;
    abBoltFault[54] := ((arCmdDieBoltDuty_pct[54] > 25.0) AND (arDieBoltCurrentFb_A[54] < 0.15)) OR (arDieBoltCurrentFb_A[54] > 6.50) OR (arDieBoltTempFb_C[54] > 315.0);
    IF NOT abBoltFault[54] THEN
        arBoltIntegral[54] := arBoltIntegral[54] + (rBoltKi * arBoltErr_um[54] * rDt_s);
        IF arBoltIntegral[54] > 35.0 THEN arBoltIntegral[54] := 35.0; ELSIF arBoltIntegral[54] < -35.0 THEN arBoltIntegral[54] := -35.0; END_IF;
        arBoltRawDuty_pct[54] := rBoltBiasBase_pct + arU_Control[4] + (rBoltKp * arBoltErr_um[54]) + arBoltIntegral[54] + (rBoltKd * (arBoltErr_um[54] - arBoltPrevErr_um[54]) / rDt_s);
    ELSE
        arBoltRawDuty_pct[54] := 0.0;
        nBoltFaultCount := nBoltFaultCount + 1;
    END_IF;
    arBoltPrevErr_um[54] := arBoltErr_um[54];
    IF arBoltRawDuty_pct[54] > 100.0 THEN arBoltRawDuty_pct[54] := 100.0; ELSIF arBoltRawDuty_pct[54] < 0.0 THEN arBoltRawDuty_pct[54] := 0.0; END_IF;
    arBoltThermalState_C[54] := arBoltThermalState_C[54] + (rDt_s/rBoltThermalTimeConst_s)*((rDieBodyMeanTemp_C+(0.65*arBoltRawDuty_pct[54]))-arBoltThermalState_C[54]);
    arEstDieBoltGap_um[54] := rBoltMaxLipTravel_um - ((arBoltThermalState_C[54] - rDieBodyMeanTemp_C) * 2.45);
    IF arEstDieBoltGap_um[54] < 80.0 THEN arEstDieBoltGap_um[54] := 80.0; ELSIF arEstDieBoltGap_um[54] > 650.0 THEN arEstDieBoltGap_um[54] := 650.0; END_IF;
    rTmpSum := rTmpSum + arBoltRawDuty_pct[54];
    (* Bolt 55 (Pitch 2362.50 [mm]): 5-Point Thermal Decoupling + PID + Lip Deflection [um] *)
    rTmpLaneErr := (arCdGaugeLane_um[55] - rCdProfileMean_um) * 1.00;
    arBoltErr_um[55] := (rBoltKernel_Center*rTmpLaneErr) - (rBoltKernel_Adj1*((arCdGaugeLane_um[54]-rCdProfileMean_um)+(arCdGaugeLane_um[56]-rCdProfileMean_um))) - (rBoltKernel_Adj2*((arCdGaugeLane_um[53]-rCdProfileMean_um)+(arCdGaugeLane_um[57]-rCdProfileMean_um)));
    IF ABS(arBoltErr_um[55]) < rBoltDeadband_um THEN arBoltErr_um[55] := 0.0; END_IF;
    abBoltFault[55] := ((arCmdDieBoltDuty_pct[55] > 25.0) AND (arDieBoltCurrentFb_A[55] < 0.15)) OR (arDieBoltCurrentFb_A[55] > 6.50) OR (arDieBoltTempFb_C[55] > 315.0);
    IF NOT abBoltFault[55] THEN
        arBoltIntegral[55] := arBoltIntegral[55] + (rBoltKi * arBoltErr_um[55] * rDt_s);
        IF arBoltIntegral[55] > 35.0 THEN arBoltIntegral[55] := 35.0; ELSIF arBoltIntegral[55] < -35.0 THEN arBoltIntegral[55] := -35.0; END_IF;
        arBoltRawDuty_pct[55] := rBoltBiasBase_pct + arU_Control[4] + (rBoltKp * arBoltErr_um[55]) + arBoltIntegral[55] + (rBoltKd * (arBoltErr_um[55] - arBoltPrevErr_um[55]) / rDt_s);
    ELSE
        arBoltRawDuty_pct[55] := 0.0;
        nBoltFaultCount := nBoltFaultCount + 1;
    END_IF;
    arBoltPrevErr_um[55] := arBoltErr_um[55];
    IF arBoltRawDuty_pct[55] > 100.0 THEN arBoltRawDuty_pct[55] := 100.0; ELSIF arBoltRawDuty_pct[55] < 0.0 THEN arBoltRawDuty_pct[55] := 0.0; END_IF;
    arBoltThermalState_C[55] := arBoltThermalState_C[55] + (rDt_s/rBoltThermalTimeConst_s)*((rDieBodyMeanTemp_C+(0.65*arBoltRawDuty_pct[55]))-arBoltThermalState_C[55]);
    arEstDieBoltGap_um[55] := rBoltMaxLipTravel_um - ((arBoltThermalState_C[55] - rDieBodyMeanTemp_C) * 2.45);
    IF arEstDieBoltGap_um[55] < 80.0 THEN arEstDieBoltGap_um[55] := 80.0; ELSIF arEstDieBoltGap_um[55] > 650.0 THEN arEstDieBoltGap_um[55] := 650.0; END_IF;
    rTmpSum := rTmpSum + arBoltRawDuty_pct[55];
    (* Bolt 56 (Pitch 2406.25 [mm]): 5-Point Thermal Decoupling + PID + Lip Deflection [um] *)
    rTmpLaneErr := (arCdGaugeLane_um[56] - rCdProfileMean_um) * 1.00;
    arBoltErr_um[56] := (rBoltKernel_Center*rTmpLaneErr) - (rBoltKernel_Adj1*((arCdGaugeLane_um[55]-rCdProfileMean_um)+(arCdGaugeLane_um[57]-rCdProfileMean_um))) - (rBoltKernel_Adj2*((arCdGaugeLane_um[54]-rCdProfileMean_um)+(arCdGaugeLane_um[58]-rCdProfileMean_um)));
    IF ABS(arBoltErr_um[56]) < rBoltDeadband_um THEN arBoltErr_um[56] := 0.0; END_IF;
    abBoltFault[56] := ((arCmdDieBoltDuty_pct[56] > 25.0) AND (arDieBoltCurrentFb_A[56] < 0.15)) OR (arDieBoltCurrentFb_A[56] > 6.50) OR (arDieBoltTempFb_C[56] > 315.0);
    IF NOT abBoltFault[56] THEN
        arBoltIntegral[56] := arBoltIntegral[56] + (rBoltKi * arBoltErr_um[56] * rDt_s);
        IF arBoltIntegral[56] > 35.0 THEN arBoltIntegral[56] := 35.0; ELSIF arBoltIntegral[56] < -35.0 THEN arBoltIntegral[56] := -35.0; END_IF;
        arBoltRawDuty_pct[56] := rBoltBiasBase_pct + arU_Control[4] + (rBoltKp * arBoltErr_um[56]) + arBoltIntegral[56] + (rBoltKd * (arBoltErr_um[56] - arBoltPrevErr_um[56]) / rDt_s);
    ELSE
        arBoltRawDuty_pct[56] := 0.0;
        nBoltFaultCount := nBoltFaultCount + 1;
    END_IF;
    arBoltPrevErr_um[56] := arBoltErr_um[56];
    IF arBoltRawDuty_pct[56] > 100.0 THEN arBoltRawDuty_pct[56] := 100.0; ELSIF arBoltRawDuty_pct[56] < 0.0 THEN arBoltRawDuty_pct[56] := 0.0; END_IF;
    arBoltThermalState_C[56] := arBoltThermalState_C[56] + (rDt_s/rBoltThermalTimeConst_s)*((rDieBodyMeanTemp_C+(0.65*arBoltRawDuty_pct[56]))-arBoltThermalState_C[56]);
    arEstDieBoltGap_um[56] := rBoltMaxLipTravel_um - ((arBoltThermalState_C[56] - rDieBodyMeanTemp_C) * 2.45);
    IF arEstDieBoltGap_um[56] < 80.0 THEN arEstDieBoltGap_um[56] := 80.0; ELSIF arEstDieBoltGap_um[56] > 650.0 THEN arEstDieBoltGap_um[56] := 650.0; END_IF;
    rTmpSum := rTmpSum + arBoltRawDuty_pct[56];
    (* Bolt 57 (Pitch 2450.00 [mm]): 5-Point Thermal Decoupling + PID + Lip Deflection [um] *)
    rTmpLaneErr := (arCdGaugeLane_um[57] - rCdProfileMean_um) * 1.00;
    arBoltErr_um[57] := (rBoltKernel_Center*rTmpLaneErr) - (rBoltKernel_Adj1*((arCdGaugeLane_um[56]-rCdProfileMean_um)+(arCdGaugeLane_um[58]-rCdProfileMean_um))) - (rBoltKernel_Adj2*((arCdGaugeLane_um[55]-rCdProfileMean_um)+(arCdGaugeLane_um[59]-rCdProfileMean_um)));
    IF ABS(arBoltErr_um[57]) < rBoltDeadband_um THEN arBoltErr_um[57] := 0.0; END_IF;
    abBoltFault[57] := ((arCmdDieBoltDuty_pct[57] > 25.0) AND (arDieBoltCurrentFb_A[57] < 0.15)) OR (arDieBoltCurrentFb_A[57] > 6.50) OR (arDieBoltTempFb_C[57] > 315.0);
    IF NOT abBoltFault[57] THEN
        arBoltIntegral[57] := arBoltIntegral[57] + (rBoltKi * arBoltErr_um[57] * rDt_s);
        IF arBoltIntegral[57] > 35.0 THEN arBoltIntegral[57] := 35.0; ELSIF arBoltIntegral[57] < -35.0 THEN arBoltIntegral[57] := -35.0; END_IF;
        arBoltRawDuty_pct[57] := rBoltBiasBase_pct + arU_Control[4] + (rBoltKp * arBoltErr_um[57]) + arBoltIntegral[57] + (rBoltKd * (arBoltErr_um[57] - arBoltPrevErr_um[57]) / rDt_s);
    ELSE
        arBoltRawDuty_pct[57] := 0.0;
        nBoltFaultCount := nBoltFaultCount + 1;
    END_IF;
    arBoltPrevErr_um[57] := arBoltErr_um[57];
    IF arBoltRawDuty_pct[57] > 100.0 THEN arBoltRawDuty_pct[57] := 100.0; ELSIF arBoltRawDuty_pct[57] < 0.0 THEN arBoltRawDuty_pct[57] := 0.0; END_IF;
    arBoltThermalState_C[57] := arBoltThermalState_C[57] + (rDt_s/rBoltThermalTimeConst_s)*((rDieBodyMeanTemp_C+(0.65*arBoltRawDuty_pct[57]))-arBoltThermalState_C[57]);
    arEstDieBoltGap_um[57] := rBoltMaxLipTravel_um - ((arBoltThermalState_C[57] - rDieBodyMeanTemp_C) * 2.45);
    IF arEstDieBoltGap_um[57] < 80.0 THEN arEstDieBoltGap_um[57] := 80.0; ELSIF arEstDieBoltGap_um[57] > 650.0 THEN arEstDieBoltGap_um[57] := 650.0; END_IF;
    rTmpSum := rTmpSum + arBoltRawDuty_pct[57];
    (* Bolt 58 (Pitch 2493.75 [mm]): 5-Point Thermal Decoupling + PID + Lip Deflection [um] *)
    rTmpLaneErr := (arCdGaugeLane_um[58] - rCdProfileMean_um) * 1.00;
    arBoltErr_um[58] := (rBoltKernel_Center*rTmpLaneErr) - (rBoltKernel_Adj1*((arCdGaugeLane_um[57]-rCdProfileMean_um)+(arCdGaugeLane_um[59]-rCdProfileMean_um))) - (rBoltKernel_Adj2*((arCdGaugeLane_um[56]-rCdProfileMean_um)+(arCdGaugeLane_um[60]-rCdProfileMean_um)));
    IF ABS(arBoltErr_um[58]) < rBoltDeadband_um THEN arBoltErr_um[58] := 0.0; END_IF;
    abBoltFault[58] := ((arCmdDieBoltDuty_pct[58] > 25.0) AND (arDieBoltCurrentFb_A[58] < 0.15)) OR (arDieBoltCurrentFb_A[58] > 6.50) OR (arDieBoltTempFb_C[58] > 315.0);
    IF NOT abBoltFault[58] THEN
        arBoltIntegral[58] := arBoltIntegral[58] + (rBoltKi * arBoltErr_um[58] * rDt_s);
        IF arBoltIntegral[58] > 35.0 THEN arBoltIntegral[58] := 35.0; ELSIF arBoltIntegral[58] < -35.0 THEN arBoltIntegral[58] := -35.0; END_IF;
        arBoltRawDuty_pct[58] := rBoltBiasBase_pct + arU_Control[4] + (rBoltKp * arBoltErr_um[58]) + arBoltIntegral[58] + (rBoltKd * (arBoltErr_um[58] - arBoltPrevErr_um[58]) / rDt_s);
    ELSE
        arBoltRawDuty_pct[58] := 0.0;
        nBoltFaultCount := nBoltFaultCount + 1;
    END_IF;
    arBoltPrevErr_um[58] := arBoltErr_um[58];
    IF arBoltRawDuty_pct[58] > 100.0 THEN arBoltRawDuty_pct[58] := 100.0; ELSIF arBoltRawDuty_pct[58] < 0.0 THEN arBoltRawDuty_pct[58] := 0.0; END_IF;
    arBoltThermalState_C[58] := arBoltThermalState_C[58] + (rDt_s/rBoltThermalTimeConst_s)*((rDieBodyMeanTemp_C+(0.65*arBoltRawDuty_pct[58]))-arBoltThermalState_C[58]);
    arEstDieBoltGap_um[58] := rBoltMaxLipTravel_um - ((arBoltThermalState_C[58] - rDieBodyMeanTemp_C) * 2.45);
    IF arEstDieBoltGap_um[58] < 80.0 THEN arEstDieBoltGap_um[58] := 80.0; ELSIF arEstDieBoltGap_um[58] > 650.0 THEN arEstDieBoltGap_um[58] := 650.0; END_IF;
    rTmpSum := rTmpSum + arBoltRawDuty_pct[58];
    (* Bolt 59 (Pitch 2537.50 [mm]): 5-Point Thermal Decoupling + PID + Lip Deflection [um] *)
    rTmpLaneErr := (arCdGaugeLane_um[59] - rCdProfileMean_um) * 1.00;
    arBoltErr_um[59] := (rBoltKernel_Center*rTmpLaneErr) - (rBoltKernel_Adj1*((arCdGaugeLane_um[58]-rCdProfileMean_um)+(arCdGaugeLane_um[60]-rCdProfileMean_um))) - (rBoltKernel_Adj2*((arCdGaugeLane_um[57]-rCdProfileMean_um)+(arCdGaugeLane_um[61]-rCdProfileMean_um)));
    IF ABS(arBoltErr_um[59]) < rBoltDeadband_um THEN arBoltErr_um[59] := 0.0; END_IF;
    abBoltFault[59] := ((arCmdDieBoltDuty_pct[59] > 25.0) AND (arDieBoltCurrentFb_A[59] < 0.15)) OR (arDieBoltCurrentFb_A[59] > 6.50) OR (arDieBoltTempFb_C[59] > 315.0);
    IF NOT abBoltFault[59] THEN
        arBoltIntegral[59] := arBoltIntegral[59] + (rBoltKi * arBoltErr_um[59] * rDt_s);
        IF arBoltIntegral[59] > 35.0 THEN arBoltIntegral[59] := 35.0; ELSIF arBoltIntegral[59] < -35.0 THEN arBoltIntegral[59] := -35.0; END_IF;
        arBoltRawDuty_pct[59] := rBoltBiasBase_pct + arU_Control[4] + (rBoltKp * arBoltErr_um[59]) + arBoltIntegral[59] + (rBoltKd * (arBoltErr_um[59] - arBoltPrevErr_um[59]) / rDt_s);
    ELSE
        arBoltRawDuty_pct[59] := 0.0;
        nBoltFaultCount := nBoltFaultCount + 1;
    END_IF;
    arBoltPrevErr_um[59] := arBoltErr_um[59];
    IF arBoltRawDuty_pct[59] > 100.0 THEN arBoltRawDuty_pct[59] := 100.0; ELSIF arBoltRawDuty_pct[59] < 0.0 THEN arBoltRawDuty_pct[59] := 0.0; END_IF;
    arBoltThermalState_C[59] := arBoltThermalState_C[59] + (rDt_s/rBoltThermalTimeConst_s)*((rDieBodyMeanTemp_C+(0.65*arBoltRawDuty_pct[59]))-arBoltThermalState_C[59]);
    arEstDieBoltGap_um[59] := rBoltMaxLipTravel_um - ((arBoltThermalState_C[59] - rDieBodyMeanTemp_C) * 2.45);
    IF arEstDieBoltGap_um[59] < 80.0 THEN arEstDieBoltGap_um[59] := 80.0; ELSIF arEstDieBoltGap_um[59] > 650.0 THEN arEstDieBoltGap_um[59] := 650.0; END_IF;
    rTmpSum := rTmpSum + arBoltRawDuty_pct[59];
    (* Bolt 60 (Pitch 2581.25 [mm]): 5-Point Thermal Decoupling + PID + Lip Deflection [um] *)
    rTmpLaneErr := (arCdGaugeLane_um[60] - rCdProfileMean_um) * 1.00;
    arBoltErr_um[60] := (rBoltKernel_Center*rTmpLaneErr) - (rBoltKernel_Adj1*((arCdGaugeLane_um[59]-rCdProfileMean_um)+(arCdGaugeLane_um[61]-rCdProfileMean_um))) - (rBoltKernel_Adj2*((arCdGaugeLane_um[58]-rCdProfileMean_um)+(arCdGaugeLane_um[62]-rCdProfileMean_um)));
    IF ABS(arBoltErr_um[60]) < rBoltDeadband_um THEN arBoltErr_um[60] := 0.0; END_IF;
    abBoltFault[60] := ((arCmdDieBoltDuty_pct[60] > 25.0) AND (arDieBoltCurrentFb_A[60] < 0.15)) OR (arDieBoltCurrentFb_A[60] > 6.50) OR (arDieBoltTempFb_C[60] > 315.0);
    IF NOT abBoltFault[60] THEN
        arBoltIntegral[60] := arBoltIntegral[60] + (rBoltKi * arBoltErr_um[60] * rDt_s);
        IF arBoltIntegral[60] > 35.0 THEN arBoltIntegral[60] := 35.0; ELSIF arBoltIntegral[60] < -35.0 THEN arBoltIntegral[60] := -35.0; END_IF;
        arBoltRawDuty_pct[60] := rBoltBiasBase_pct + arU_Control[4] + (rBoltKp * arBoltErr_um[60]) + arBoltIntegral[60] + (rBoltKd * (arBoltErr_um[60] - arBoltPrevErr_um[60]) / rDt_s);
    ELSE
        arBoltRawDuty_pct[60] := 0.0;
        nBoltFaultCount := nBoltFaultCount + 1;
    END_IF;
    arBoltPrevErr_um[60] := arBoltErr_um[60];
    IF arBoltRawDuty_pct[60] > 100.0 THEN arBoltRawDuty_pct[60] := 100.0; ELSIF arBoltRawDuty_pct[60] < 0.0 THEN arBoltRawDuty_pct[60] := 0.0; END_IF;
    arBoltThermalState_C[60] := arBoltThermalState_C[60] + (rDt_s/rBoltThermalTimeConst_s)*((rDieBodyMeanTemp_C+(0.65*arBoltRawDuty_pct[60]))-arBoltThermalState_C[60]);
    arEstDieBoltGap_um[60] := rBoltMaxLipTravel_um - ((arBoltThermalState_C[60] - rDieBodyMeanTemp_C) * 2.45);
    IF arEstDieBoltGap_um[60] < 80.0 THEN arEstDieBoltGap_um[60] := 80.0; ELSIF arEstDieBoltGap_um[60] > 650.0 THEN arEstDieBoltGap_um[60] := 650.0; END_IF;
    rTmpSum := rTmpSum + arBoltRawDuty_pct[60];
    (* Bolt 61 (Pitch 2625.00 [mm]): 5-Point Thermal Decoupling + PID + Lip Deflection [um] *)
    rTmpLaneErr := (arCdGaugeLane_um[61] - rCdProfileMean_um) * 0.72;
    arBoltErr_um[61] := (rBoltKernel_Center*rTmpLaneErr) - (rBoltKernel_Adj1*((arCdGaugeLane_um[60]-rCdProfileMean_um)+(arCdGaugeLane_um[62]-rCdProfileMean_um))) - (rBoltKernel_Adj2*((arCdGaugeLane_um[59]-rCdProfileMean_um)+(arCdGaugeLane_um[63]-rCdProfileMean_um)));
    IF ABS(arBoltErr_um[61]) < rBoltDeadband_um THEN arBoltErr_um[61] := 0.0; END_IF;
    abBoltFault[61] := ((arCmdDieBoltDuty_pct[61] > 25.0) AND (arDieBoltCurrentFb_A[61] < 0.15)) OR (arDieBoltCurrentFb_A[61] > 6.50) OR (arDieBoltTempFb_C[61] > 315.0);
    IF NOT abBoltFault[61] THEN
        arBoltIntegral[61] := arBoltIntegral[61] + (rBoltKi * arBoltErr_um[61] * rDt_s);
        IF arBoltIntegral[61] > 35.0 THEN arBoltIntegral[61] := 35.0; ELSIF arBoltIntegral[61] < -35.0 THEN arBoltIntegral[61] := -35.0; END_IF;
        arBoltRawDuty_pct[61] := rBoltBiasBase_pct + arU_Control[4] + (rBoltKp * arBoltErr_um[61]) + arBoltIntegral[61] + (rBoltKd * (arBoltErr_um[61] - arBoltPrevErr_um[61]) / rDt_s);
    ELSE
        arBoltRawDuty_pct[61] := 0.0;
        nBoltFaultCount := nBoltFaultCount + 1;
    END_IF;
    arBoltPrevErr_um[61] := arBoltErr_um[61];
    IF arBoltRawDuty_pct[61] > 100.0 THEN arBoltRawDuty_pct[61] := 100.0; ELSIF arBoltRawDuty_pct[61] < 0.0 THEN arBoltRawDuty_pct[61] := 0.0; END_IF;
    arBoltThermalState_C[61] := arBoltThermalState_C[61] + (rDt_s/rBoltThermalTimeConst_s)*((rDieBodyMeanTemp_C+(0.65*arBoltRawDuty_pct[61]))-arBoltThermalState_C[61]);
    arEstDieBoltGap_um[61] := rBoltMaxLipTravel_um - ((arBoltThermalState_C[61] - rDieBodyMeanTemp_C) * 2.45);
    IF arEstDieBoltGap_um[61] < 80.0 THEN arEstDieBoltGap_um[61] := 80.0; ELSIF arEstDieBoltGap_um[61] > 650.0 THEN arEstDieBoltGap_um[61] := 650.0; END_IF;
    rTmpSum := rTmpSum + arBoltRawDuty_pct[61];
    (* Bolt 62 (Pitch 2668.75 [mm]): 5-Point Thermal Decoupling + PID + Lip Deflection [um] *)
    rTmpLaneErr := (arCdGaugeLane_um[62] - rCdProfileMean_um) * 0.72;
    arBoltErr_um[62] := (rBoltKernel_Center*rTmpLaneErr) - (rBoltKernel_Adj1*((arCdGaugeLane_um[61]-rCdProfileMean_um)+(arCdGaugeLane_um[63]-rCdProfileMean_um))) - (rBoltKernel_Adj2*((arCdGaugeLane_um[60]-rCdProfileMean_um)+(arCdGaugeLane_um[64]-rCdProfileMean_um)));
    IF ABS(arBoltErr_um[62]) < rBoltDeadband_um THEN arBoltErr_um[62] := 0.0; END_IF;
    abBoltFault[62] := ((arCmdDieBoltDuty_pct[62] > 25.0) AND (arDieBoltCurrentFb_A[62] < 0.15)) OR (arDieBoltCurrentFb_A[62] > 6.50) OR (arDieBoltTempFb_C[62] > 315.0);
    IF NOT abBoltFault[62] THEN
        arBoltIntegral[62] := arBoltIntegral[62] + (rBoltKi * arBoltErr_um[62] * rDt_s);
        IF arBoltIntegral[62] > 35.0 THEN arBoltIntegral[62] := 35.0; ELSIF arBoltIntegral[62] < -35.0 THEN arBoltIntegral[62] := -35.0; END_IF;
        arBoltRawDuty_pct[62] := rBoltBiasBase_pct + arU_Control[4] + (rBoltKp * arBoltErr_um[62]) + arBoltIntegral[62] + (rBoltKd * (arBoltErr_um[62] - arBoltPrevErr_um[62]) / rDt_s);
    ELSE
        arBoltRawDuty_pct[62] := 0.0;
        nBoltFaultCount := nBoltFaultCount + 1;
    END_IF;
    arBoltPrevErr_um[62] := arBoltErr_um[62];
    IF arBoltRawDuty_pct[62] > 100.0 THEN arBoltRawDuty_pct[62] := 100.0; ELSIF arBoltRawDuty_pct[62] < 0.0 THEN arBoltRawDuty_pct[62] := 0.0; END_IF;
    arBoltThermalState_C[62] := arBoltThermalState_C[62] + (rDt_s/rBoltThermalTimeConst_s)*((rDieBodyMeanTemp_C+(0.65*arBoltRawDuty_pct[62]))-arBoltThermalState_C[62]);
    arEstDieBoltGap_um[62] := rBoltMaxLipTravel_um - ((arBoltThermalState_C[62] - rDieBodyMeanTemp_C) * 2.45);
    IF arEstDieBoltGap_um[62] < 80.0 THEN arEstDieBoltGap_um[62] := 80.0; ELSIF arEstDieBoltGap_um[62] > 650.0 THEN arEstDieBoltGap_um[62] := 650.0; END_IF;
    rTmpSum := rTmpSum + arBoltRawDuty_pct[62];
    (* Bolt 63 (Pitch 2712.50 [mm]): 5-Point Thermal Decoupling + PID + Lip Deflection [um] *)
    rTmpLaneErr := (arCdGaugeLane_um[63] - rCdProfileMean_um) * 0.72;
    arBoltErr_um[63] := (rBoltKernel_Center*rTmpLaneErr) - (rBoltKernel_Adj1*((arCdGaugeLane_um[62]-rCdProfileMean_um)+(arCdGaugeLane_um[64]-rCdProfileMean_um))) - (rBoltKernel_Adj2*((arCdGaugeLane_um[61]-rCdProfileMean_um)+(arCdGaugeLane_um[64]-rCdProfileMean_um)));
    IF ABS(arBoltErr_um[63]) < rBoltDeadband_um THEN arBoltErr_um[63] := 0.0; END_IF;
    abBoltFault[63] := ((arCmdDieBoltDuty_pct[63] > 25.0) AND (arDieBoltCurrentFb_A[63] < 0.15)) OR (arDieBoltCurrentFb_A[63] > 6.50) OR (arDieBoltTempFb_C[63] > 315.0);
    IF NOT abBoltFault[63] THEN
        arBoltIntegral[63] := arBoltIntegral[63] + (rBoltKi * arBoltErr_um[63] * rDt_s);
        IF arBoltIntegral[63] > 35.0 THEN arBoltIntegral[63] := 35.0; ELSIF arBoltIntegral[63] < -35.0 THEN arBoltIntegral[63] := -35.0; END_IF;
        arBoltRawDuty_pct[63] := rBoltBiasBase_pct + arU_Control[4] + (rBoltKp * arBoltErr_um[63]) + arBoltIntegral[63] + (rBoltKd * (arBoltErr_um[63] - arBoltPrevErr_um[63]) / rDt_s);
    ELSE
        arBoltRawDuty_pct[63] := 0.0;
        nBoltFaultCount := nBoltFaultCount + 1;
    END_IF;
    arBoltPrevErr_um[63] := arBoltErr_um[63];
    IF arBoltRawDuty_pct[63] > 100.0 THEN arBoltRawDuty_pct[63] := 100.0; ELSIF arBoltRawDuty_pct[63] < 0.0 THEN arBoltRawDuty_pct[63] := 0.0; END_IF;
    arBoltThermalState_C[63] := arBoltThermalState_C[63] + (rDt_s/rBoltThermalTimeConst_s)*((rDieBodyMeanTemp_C+(0.65*arBoltRawDuty_pct[63]))-arBoltThermalState_C[63]);
    arEstDieBoltGap_um[63] := rBoltMaxLipTravel_um - ((arBoltThermalState_C[63] - rDieBodyMeanTemp_C) * 2.45);
    IF arEstDieBoltGap_um[63] < 80.0 THEN arEstDieBoltGap_um[63] := 80.0; ELSIF arEstDieBoltGap_um[63] > 650.0 THEN arEstDieBoltGap_um[63] := 650.0; END_IF;
    rTmpSum := rTmpSum + arBoltRawDuty_pct[63];
    (* Bolt 64 (Pitch 2756.25 [mm]): 5-Point Thermal Decoupling + PID + Lip Deflection [um] *)
    rTmpLaneErr := (arCdGaugeLane_um[64] - rCdProfileMean_um) * 0.72;
    arBoltErr_um[64] := (rBoltKernel_Center*rTmpLaneErr) - (rBoltKernel_Adj1*((arCdGaugeLane_um[63]-rCdProfileMean_um)+(arCdGaugeLane_um[64]-rCdProfileMean_um))) - (rBoltKernel_Adj2*((arCdGaugeLane_um[62]-rCdProfileMean_um)+(arCdGaugeLane_um[64]-rCdProfileMean_um)));
    IF ABS(arBoltErr_um[64]) < rBoltDeadband_um THEN arBoltErr_um[64] := 0.0; END_IF;
    abBoltFault[64] := ((arCmdDieBoltDuty_pct[64] > 25.0) AND (arDieBoltCurrentFb_A[64] < 0.15)) OR (arDieBoltCurrentFb_A[64] > 6.50) OR (arDieBoltTempFb_C[64] > 315.0);
    IF NOT abBoltFault[64] THEN
        arBoltIntegral[64] := arBoltIntegral[64] + (rBoltKi * arBoltErr_um[64] * rDt_s);
        IF arBoltIntegral[64] > 35.0 THEN arBoltIntegral[64] := 35.0; ELSIF arBoltIntegral[64] < -35.0 THEN arBoltIntegral[64] := -35.0; END_IF;
        arBoltRawDuty_pct[64] := rBoltBiasBase_pct + arU_Control[4] + (rBoltKp * arBoltErr_um[64]) + arBoltIntegral[64] + (rBoltKd * (arBoltErr_um[64] - arBoltPrevErr_um[64]) / rDt_s);
    ELSE
        arBoltRawDuty_pct[64] := 0.0;
        nBoltFaultCount := nBoltFaultCount + 1;
    END_IF;
    arBoltPrevErr_um[64] := arBoltErr_um[64];
    IF arBoltRawDuty_pct[64] > 100.0 THEN arBoltRawDuty_pct[64] := 100.0; ELSIF arBoltRawDuty_pct[64] < 0.0 THEN arBoltRawDuty_pct[64] := 0.0; END_IF;
    arBoltThermalState_C[64] := arBoltThermalState_C[64] + (rDt_s/rBoltThermalTimeConst_s)*((rDieBodyMeanTemp_C+(0.65*arBoltRawDuty_pct[64]))-arBoltThermalState_C[64]);
    arEstDieBoltGap_um[64] := rBoltMaxLipTravel_um - ((arBoltThermalState_C[64] - rDieBodyMeanTemp_C) * 2.45);
    IF arEstDieBoltGap_um[64] < 80.0 THEN arEstDieBoltGap_um[64] := 80.0; ELSIF arEstDieBoltGap_um[64] > 650.0 THEN arEstDieBoltGap_um[64] := 650.0; END_IF;
    rTmpSum := rTmpSum + arBoltRawDuty_pct[64];

    (* Step 3.3.3: Zero-Mean Power Balancing to Prevent Net Die-Lip Thermal Drift *)
    rDieBoltMeanDuty_pct := rTmpSum / 64.0;
    rTmpMeanShift := rBoltBiasBase_pct - rDieBoltMeanDuty_pct;
    FOR iIdx := 1 TO 64 DO
        IF NOT abBoltFault[iIdx] THEN
            arCmdDieBoltDuty_pct[iIdx] := arBoltRawDuty_pct[iIdx] + rTmpMeanShift;
            IF arCmdDieBoltDuty_pct[iIdx] > 100.0 THEN arCmdDieBoltDuty_pct[iIdx] := 100.0; ELSIF arCmdDieBoltDuty_pct[iIdx] < 0.0 THEN arCmdDieBoltDuty_pct[iIdx] := 0.0; END_IF;
        ELSE
            arCmdDieBoltDuty_pct[iIdx] := 0.0;
        END_IF;
    END_FOR;
ELSE
    rDieBoltMeanDuty_pct := rBoltBiasBase_pct;
    FOR iIdx := 1 TO 64 DO
        abBoltFault[iIdx] := (arDieBoltCurrentFb_A[iIdx] > 6.50) OR (arDieBoltTempFb_C[iIdx] > 315.0);
        IF abBoltFault[iIdx] THEN
            arCmdDieBoltDuty_pct[iIdx] := 0.0;
            nBoltFaultCount := nBoltFaultCount + 1;
        ELSE
            arCmdDieBoltDuty_pct[iIdx] := 25.0;
        END_IF;
        arBoltIntegral[iIdx] := 0.0;
        arBoltPrevErr_um[iIdx] := 0.0;
    END_FOR;
END_IF;
(* ============================================================================================================ *)
(* === PHASE 4: 17-STATE DETERMINISTIC PRODUCTION PACKML FINITE STATE MACHINE (STATES 0..17) === *)
(* ============================================================================================================ *)
(* 4.1: Command Edge Detection & State Dwell Timers *)
rStateDwell_s := rStateDwell_s + rDt_s;
rSubStepDwell_s := rSubStepDwell_s + rDt_s;

(* Evaluate 7-Extruder, Feedblock & Die Body Thermal Soak Readiness *)
bThermalSoakComplete :=
    (rExtA_MeltTemp_C >= 185.0) AND (rExtA_MeltTemp_C <= 220.0) AND
    (rExtB_MeltTemp_C >= 195.0) AND (rExtB_MeltTemp_C <= 230.0) AND
    (rExtC_MeltTemp_C >= 238.0) AND (rExtC_MeltTemp_C <= 265.0) AND
    (rVotedEvohMeltTemp_C >= 208.0) AND (rVotedEvohMeltTemp_C <= 232.0) AND
    (rExtE_MeltTemp_C >= 238.0) AND (rExtE_MeltTemp_C <= 265.0) AND
    (rExtF_MeltTemp_C >= 195.0) AND (rExtF_MeltTemp_C <= 230.0) AND
    (rExtG_MeltTemp_C >= 200.0) AND (rExtG_MeltTemp_C <= 235.0) AND
    (rFeedblockTemp_C >= 218.0) AND (rDieBodyMeanTemp_C >= 220.0) AND
    (rChillRollFlow_Lpm >= 600.0);

bVacuumPulldownOk := (rVotedVacBoxCh1_mbar <= -6.0) AND (rVotedVacBoxCh1_mbar >= -19.5) AND (rVacBoxCh2_mbar <= -6.0) AND (rVacBoxCh2_mbar >= -19.5);
bPinningEstablished := (rElectroPinVoltLeft_kV >= 10.0) AND (rElectroPinVoltRight_kV >= 10.0) AND (rElectroPinCurrLeft_uA >= 80.0) AND (rElectroPinCurrRight_uA >= 80.0);

(* Global Safety / Operator Abort Override into PackML State 8: ABORTING *)
IF (bSafetyTripActive OR bCmd_Abort OR (NOT bEnableLine)) AND (ePackML_State <> 8) AND (ePackML_State <> 9) THEN
    ePackML_State := 8;
    nPackML_SubStep := 0;
    rStateDwell_s := 0.0;
    rSubStepDwell_s := 0.0;
END_IF;

bLineRunning := (ePackML_State = 6);
bLineReady := (ePackML_State = 4) AND bThermalSoakComplete AND (NOT bSafetyTripActive);

CASE ePackML_State OF
    0: (* UNDEFINED -> Deterministic initialization to STOPPED *)
        rRampFactor_pct := 0.0;
        bHvPinEnableOut := FALSE;
        bRadShutterPermit := FALSE;
        ePackML_State := 2;
        nPackML_SubStep := 0;
        rStateDwell_s := 0.0;

    1: (* CLEARING -> Clear safety latches & verify zero-speed before STOPPED *)
        rRampFactor_pct := 0.0;
        bHvPinEnableOut := FALSE;
        bRadShutterPermit := FALSE;
        IF (NOT bSafetyTripActive) AND (rVotedChillSpeed_mpm < 1.0) AND (rStateDwell_s >= 1.5) THEN
            ePackML_State := 2;
            nPackML_SubStep := 0;
            rStateDwell_s := 0.0;
        END_IF;

    2: (* STOPPED -> Line idle-off, waiting for Reset command *)
        rRampFactor_pct := 0.0;
        bHvPinEnableOut := FALSE;
        bRadShutterPermit := FALSE;
        IF bCmd_Reset AND (NOT bPrevResetCmd) AND bEnableLine AND (NOT bSafetyTripActive) THEN
            ePackML_State := 15;
            nPackML_SubStep := 0;
            rStateDwell_s := 0.0;
        END_IF;

    3: (* STARTING -> 5-Stage Synchronized Cast Film Extrusion Startup *)
        IF bCmd_Stop AND (NOT bPrevStopCmd) THEN
            ePackML_State := 7;
            nPackML_SubStep := 0;
            rStateDwell_s := 0.0;
        ELSE
            CASE nPackML_SubStep OF
                0: (* SubStep 0: Verify Thermal Soak & Chill Roll Water Flow *)
                    rRampFactor_pct := 0.0;
                    bHvPinEnableOut := FALSE;
                    bRadShutterPermit := FALSE;
                    IF bThermalSoakComplete AND (rSubStepDwell_s >= 2.0) THEN
                        nPackML_SubStep := 1;
                        rSubStepDwell_s := 0.0;
                    END_IF;
                1: (* SubStep 1: Ramp 7 Extruders & Chill Roll to 35% Threading Speed *)
                    rRampFactor_pct := rRampFactor_pct + (8.0 * rDt_s);
                    IF rRampFactor_pct >= 35.0 THEN
                        rRampFactor_pct := 35.0;
                        IF (rVotedFbMeltPress_bar <= 310.0) AND (rSubStepDwell_s >= 3.0) THEN
                            nPackML_SubStep := 2;
                            rSubStepDwell_s := 0.0;
                        END_IF;
                    END_IF;
                2: (* SubStep 2: Vacuum Box Multi-Chamber Pull-Down < 20 [mbar] *)
                    rRampFactor_pct := 45.0;
                    IF bVacuumPulldownOk OR (rSubStepDwell_s >= 8.0) THEN
                        nPackML_SubStep := 3;
                        rSubStepDwell_s := 0.0;
                    END_IF;
                3: (* SubStep 3: Non-Contact Electrostatic Edge Pinning Ramp & Web Lock *)
                    bHvPinEnableOut := TRUE;
                    rRampFactor_pct := rRampFactor_pct + (11.0 * rDt_s);
                    IF rRampFactor_pct >= 100.0 THEN
                        rRampFactor_pct := 100.0;
                        IF bPinningEstablished OR (rSubStepDwell_s >= 6.0) THEN
                            nPackML_SubStep := 4;
                            rSubStepDwell_s := 0.0;
                        END_IF;
                    END_IF;
                4: (* SubStep 4: Open X-Ray/Beta Gauge Shutter & Lock CD Scanner *)
                    bHvPinEnableOut := TRUE;
                    bRadShutterPermit := TRUE;
                    rRampFactor_pct := 100.0;
                    IF (NOT bScannerStdInProgress) AND (rSubStepDwell_s >= 2.0) THEN
                        bScannerLocked := TRUE;
                        ePackML_State := 6;
                        nPackML_SubStep := 0;
                        rStateDwell_s := 0.0;
                        rSubStepDwell_s := 0.0;
                    END_IF;
            END_CASE;
        END_IF;

    4: (* IDLE -> Thermally soaked & ready for Start command *)
        rRampFactor_pct := 0.0;
        bHvPinEnableOut := FALSE;
        bRadShutterPermit := FALSE;
        IF bCmd_Stop AND (NOT bPrevStopCmd) THEN
            ePackML_State := 7;
            rStateDwell_s := 0.0;
        ELSIF bCmd_Start AND (NOT bPrevStartCmd) AND bThermalSoakComplete THEN
            ePackML_State := 3;
            nPackML_SubStep := 0;
            rStateDwell_s := 0.0;
            rSubStepDwell_s := 0.0;
        END_IF;

    5: (* SUSPENDED -> Downstream winder wait / low-hopper pause at 15% purge creep *)
        rRampFactor_pct := 15.0;
        bHvPinEnableOut := FALSE;
        bRadShutterPermit := FALSE;
        IF bCmd_Stop AND (NOT bPrevStopCmd) THEN
            ePackML_State := 7;
            rStateDwell_s := 0.0;
        ELSIF bCmd_Unsuspend AND (rStateDwell_s >= 1.0) THEN
            ePackML_State := 14;
            rStateDwell_s := 0.0;
        END_IF;

    6: (* EXECUTE -> Full Production: N=8 MPC + 64-Bolt Die Lip Control + Flying Splice *)
        rRampFactor_pct := 100.0;
        bHvPinEnableOut := TRUE;
        bRadShutterPermit := TRUE;
        IF bFlyingSpliceTrigger AND (NOT bPrevSpliceCmd) THEN
            rSpliceTimer_s := 4.5;
        END_IF;
        IF rSpliceTimer_s > 0.0 THEN
            rSpliceTimer_s := rSpliceTimer_s - rDt_s;
            IF rSpliceTimer_s < 0.0 THEN rSpliceTimer_s := 0.0; END_IF;
        END_IF;
        IF bCmd_Stop AND (NOT bPrevStopCmd) THEN
            ePackML_State := 7;
            rStateDwell_s := 0.0;
        ELSIF bCmd_Hold THEN
            ePackML_State := 10;
            rStateDwell_s := 0.0;
        ELSIF bCmd_Suspend THEN
            ePackML_State := 13;
            rStateDwell_s := 0.0;
        ELSIF bCmd_Complete THEN
            ePackML_State := 16;
            rStateDwell_s := 0.0;
        END_IF;

    7: (* STOPPING -> Controlled Extruder & Chill Roll Deceleration *)
        bHvPinEnableOut := FALSE;
        bRadShutterPermit := FALSE;
        bScannerLocked := FALSE;
        rRampFactor_pct := rRampFactor_pct - (18.0 * rDt_s);
        IF rRampFactor_pct <= 0.0 THEN
            rRampFactor_pct := 0.0;
            IF rVotedChillSpeed_mpm < 1.5 THEN
                ePackML_State := 2;
                rStateDwell_s := 0.0;
            END_IF;
        END_IF;

    8: (* ABORTING -> Fast Emergency Shutdown *)
        bHvPinEnableOut := FALSE;
        bRadShutterPermit := FALSE;
        bScannerLocked := FALSE;
        rRampFactor_pct := 0.0;
        IF rStateDwell_s >= 0.5 THEN
            ePackML_State := 9;
            rStateDwell_s := 0.0;
        END_IF;

    9: (* ABORTED -> Safe Latched State *)
        bHvPinEnableOut := FALSE;
        bRadShutterPermit := FALSE;
        rRampFactor_pct := 0.0;
        IF bCmd_Clear AND (NOT bSafetyTripActive) AND bEnableLine THEN
            ePackML_State := 1;
            rStateDwell_s := 0.0;
        END_IF;

    10: (* HOLDING -> Ramp down to 20% EVOH Anti-Gelation Creep *)
        bHvPinEnableOut := FALSE;
        bRadShutterPermit := FALSE;
        rRampFactor_pct := rRampFactor_pct - (15.0 * rDt_s);
        IF rRampFactor_pct <= 20.0 THEN
            rRampFactor_pct := 20.0;
            ePackML_State := 11;
            rStateDwell_s := 0.0;
        END_IF;

    11: (* HELD -> 20% Polymer Thermal-Preservation Creep *)
        rRampFactor_pct := 20.0;
        bHvPinEnableOut := FALSE;
        bRadShutterPermit := FALSE;
        IF bCmd_Stop AND (NOT bPrevStopCmd) THEN
            ePackML_State := 7;
            rStateDwell_s := 0.0;
        ELSIF bCmd_Unhold THEN
            ePackML_State := 12;
            rStateDwell_s := 0.0;
        END_IF;

    12: (* UNHOLDING -> Ramp back from 20% Creep to 100% Production *)
        bHvPinEnableOut := TRUE;
        rRampFactor_pct := rRampFactor_pct + (14.0 * rDt_s);
        IF rRampFactor_pct >= 100.0 THEN
            rRampFactor_pct := 100.0;
            bRadShutterPermit := TRUE;
            ePackML_State := 6;
            rStateDwell_s := 0.0;
        END_IF;

    13: (* SUSPENDING -> Controlled Drop to 15% Standby *)
        bHvPinEnableOut := FALSE;
        bRadShutterPermit := FALSE;
        rRampFactor_pct := rRampFactor_pct - (20.0 * rDt_s);
        IF rRampFactor_pct <= 15.0 THEN
            rRampFactor_pct := 15.0;
            ePackML_State := 5;
            rStateDwell_s := 0.0;
        END_IF;

    14: (* UNSUSPENDING -> Smooth Recovery from Standby to Execute *)
        bHvPinEnableOut := TRUE;
        rRampFactor_pct := rRampFactor_pct + (16.0 * rDt_s);
        IF rRampFactor_pct >= 100.0 THEN
            rRampFactor_pct := 100.0;
            bRadShutterPermit := TRUE;
            ePackML_State := 6;
            rStateDwell_s := 0.0;
        END_IF;

    15: (* RESETTING -> Clear Transient States & Verify Thermal Soak *)
        rRampFactor_pct := 0.0;
        bHvPinEnableOut := FALSE;
        bRadShutterPermit := FALSE;
        IF (rStateDwell_s >= 1.0) THEN
            ePackML_State := 4;
            rStateDwell_s := 0.0;
        END_IF;

    16: (* COMPLETING -> Finish Jumbo Roll Batch & Finalize Roll Quality *)
        rRampFactor_pct := 100.0;
        bHvPinEnableOut := TRUE;
        bRadShutterPermit := TRUE;
        IF rStateDwell_s >= 2.0 THEN
            ePackML_State := 17;
            rStateDwell_s := 0.0;
        END_IF;

    17: (* COMPLETE -> Production Batch Complete, Awaiting Reset or Stop *)
        rRampFactor_pct := 0.0;
        bHvPinEnableOut := FALSE;
        bRadShutterPermit := FALSE;
        IF bCmd_Reset AND (NOT bPrevResetCmd) THEN
            ePackML_State := 15;
            rStateDwell_s := 0.0;
        ELSIF bCmd_Stop AND (NOT bPrevStopCmd) THEN
            ePackML_State := 7;
            rStateDwell_s := 0.0;
        END_IF;
END_CASE;

bPrevStartCmd := bCmd_Start;
bPrevStopCmd := bCmd_Stop;
bPrevResetCmd := bCmd_Reset;
bPrevSpliceCmd := bFlyingSpliceTrigger;
(* ============================================================================================================ *)
(* === PHASE 5: ANSI/ISA-18.2 MULTI-TIER PROCESS ALARMS WITH DEADBAND HYSTERESIS & DEBOUNCE === *)
(* ============================================================================================================ *)
(* Update X-Ray/Beta Gauge Scan Frame Watchdog [s] *)
IF bScannerScanComplete AND (NOT bPrevScanDone) THEN
    rScannerWatchdog_s := 0.0;
ELSIF ePackML_State = 6 THEN
    rScannerWatchdog_s := rScannerWatchdog_s + rDt_s;
ELSE
    rScannerWatchdog_s := 0.0;
END_IF;
bPrevScanDone := bScannerScanComplete;

bAlarmCritical := FALSE;
bAlarmHigh := FALSE;
bAlarmMedium := FALSE;
nActiveAlarmCount := 0;

(* ISA-18.2 Alm01_FbOverPress: Feedblock Melt Pressure HH > 345.0 [bar] *)
IF rVotedFbMeltPress_bar > 345.0 THEN
    Alm01_FbOverPress_Raw := TRUE;
ELSIF rVotedFbMeltPress_bar < 335.0 THEN
    Alm01_FbOverPress_Raw := FALSE;
END_IF;
IF Alm01_FbOverPress_Raw AND (NOT Alm01_FbOverPress_Shelved) THEN
    Alm01_FbOverPress_OffTmr_ms := 0.0;
    Alm01_FbOverPress_OnTmr_ms := Alm01_FbOverPress_OnTmr_ms + rScanTime_ms;
    IF Alm01_FbOverPress_OnTmr_ms >= 250.0 THEN
        IF NOT Alm01_FbOverPress_Active THEN Alm01_FbOverPress_Acked := FALSE; END_IF;
        Alm01_FbOverPress_Active := TRUE;
    END_IF;
ELSE
    Alm01_FbOverPress_OnTmr_ms := 0.0;
    Alm01_FbOverPress_OffTmr_ms := Alm01_FbOverPress_OffTmr_ms + rScanTime_ms;
    IF Alm01_FbOverPress_OffTmr_ms >= 1500.0 THEN
        Alm01_FbOverPress_Active := FALSE;
    END_IF;
END_IF;
IF bCmd_AckAllAlarms THEN Alm01_FbOverPress_Acked := TRUE; END_IF;
IF Alm01_FbOverPress_Active THEN
    nActiveAlarmCount := nActiveAlarmCount + 1;
    IF Alm01_FbOverPress_Prio = 1 THEN
        bAlarmCritical := TRUE;
    ELSIF Alm01_FbOverPress_Prio = 2 THEN
        bAlarmHigh := TRUE;
    ELSE
        bAlarmMedium := TRUE;
    END_IF;
END_IF;

(* ISA-18.2 Alm02_FbLowPress: Feedblock Melt Pressure LL < 65.0 [bar] *)
IF (ePackML_State = 6) AND (rVotedFbMeltPress_bar < 65.0) THEN
    Alm02_FbLowPress_Raw := TRUE;
ELSIF rVotedFbMeltPress_bar > 75.0 THEN
    Alm02_FbLowPress_Raw := FALSE;
END_IF;
IF Alm02_FbLowPress_Raw AND (NOT Alm02_FbLowPress_Shelved) THEN
    Alm02_FbLowPress_OffTmr_ms := 0.0;
    Alm02_FbLowPress_OnTmr_ms := Alm02_FbLowPress_OnTmr_ms + rScanTime_ms;
    IF Alm02_FbLowPress_OnTmr_ms >= 1000.0 THEN
        IF NOT Alm02_FbLowPress_Active THEN Alm02_FbLowPress_Acked := FALSE; END_IF;
        Alm02_FbLowPress_Active := TRUE;
    END_IF;
ELSE
    Alm02_FbLowPress_OnTmr_ms := 0.0;
    Alm02_FbLowPress_OffTmr_ms := Alm02_FbLowPress_OffTmr_ms + rScanTime_ms;
    IF Alm02_FbLowPress_OffTmr_ms >= 2000.0 THEN
        Alm02_FbLowPress_Active := FALSE;
    END_IF;
END_IF;
IF bCmd_AckAllAlarms THEN Alm02_FbLowPress_Acked := TRUE; END_IF;
IF Alm02_FbLowPress_Active THEN
    nActiveAlarmCount := nActiveAlarmCount + 1;
    IF Alm02_FbLowPress_Prio = 1 THEN
        bAlarmCritical := TRUE;
    ELSIF Alm02_FbLowPress_Prio = 2 THEN
        bAlarmHigh := TRUE;
    ELSE
        bAlarmMedium := TRUE;
    END_IF;
END_IF;

(* ISA-18.2 Alm03_EvohOverTemp: Extruder D EVOH Melt Temp HH > 242.0 [deg C] *)
IF rVotedEvohMeltTemp_C > 242.0 THEN
    Alm03_EvohOverTemp_Raw := TRUE;
ELSIF rVotedEvohMeltTemp_C < 236.0 THEN
    Alm03_EvohOverTemp_Raw := FALSE;
END_IF;
IF Alm03_EvohOverTemp_Raw AND (NOT Alm03_EvohOverTemp_Shelved) THEN
    Alm03_EvohOverTemp_OffTmr_ms := 0.0;
    Alm03_EvohOverTemp_OnTmr_ms := Alm03_EvohOverTemp_OnTmr_ms + rScanTime_ms;
    IF Alm03_EvohOverTemp_OnTmr_ms >= 500.0 THEN
        IF NOT Alm03_EvohOverTemp_Active THEN Alm03_EvohOverTemp_Acked := FALSE; END_IF;
        Alm03_EvohOverTemp_Active := TRUE;
    END_IF;
ELSE
    Alm03_EvohOverTemp_OnTmr_ms := 0.0;
    Alm03_EvohOverTemp_OffTmr_ms := Alm03_EvohOverTemp_OffTmr_ms + rScanTime_ms;
    IF Alm03_EvohOverTemp_OffTmr_ms >= 2000.0 THEN
        Alm03_EvohOverTemp_Active := FALSE;
    END_IF;
END_IF;
IF bCmd_AckAllAlarms THEN Alm03_EvohOverTemp_Acked := TRUE; END_IF;
IF Alm03_EvohOverTemp_Active THEN
    nActiveAlarmCount := nActiveAlarmCount + 1;
    IF Alm03_EvohOverTemp_Prio = 1 THEN
        bAlarmCritical := TRUE;
    ELSIF Alm03_EvohOverTemp_Prio = 2 THEN
        bAlarmHigh := TRUE;
    ELSE
        bAlarmMedium := TRUE;
    END_IF;
END_IF;

(* ISA-18.2 Alm04_EvohUnderTemp: Extruder D EVOH Melt Temp LL < 198.0 [deg C] *)
IF (ePackML_State = 6) AND (rVotedEvohMeltTemp_C < 198.0) THEN
    Alm04_EvohUnderTemp_Raw := TRUE;
ELSIF rVotedEvohMeltTemp_C > 204.0 THEN
    Alm04_EvohUnderTemp_Raw := FALSE;
END_IF;
IF Alm04_EvohUnderTemp_Raw AND (NOT Alm04_EvohUnderTemp_Shelved) THEN
    Alm04_EvohUnderTemp_OffTmr_ms := 0.0;
    Alm04_EvohUnderTemp_OnTmr_ms := Alm04_EvohUnderTemp_OnTmr_ms + rScanTime_ms;
    IF Alm04_EvohUnderTemp_OnTmr_ms >= 1500.0 THEN
        IF NOT Alm04_EvohUnderTemp_Active THEN Alm04_EvohUnderTemp_Acked := FALSE; END_IF;
        Alm04_EvohUnderTemp_Active := TRUE;
    END_IF;
ELSE
    Alm04_EvohUnderTemp_OnTmr_ms := 0.0;
    Alm04_EvohUnderTemp_OffTmr_ms := Alm04_EvohUnderTemp_OffTmr_ms + rScanTime_ms;
    IF Alm04_EvohUnderTemp_OffTmr_ms >= 2000.0 THEN
        Alm04_EvohUnderTemp_Active := FALSE;
    END_IF;
END_IF;
IF bCmd_AckAllAlarms THEN Alm04_EvohUnderTemp_Acked := TRUE; END_IF;
IF Alm04_EvohUnderTemp_Active THEN
    nActiveAlarmCount := nActiveAlarmCount + 1;
    IF Alm04_EvohUnderTemp_Prio = 1 THEN
        bAlarmCritical := TRUE;
    ELSIF Alm04_EvohUnderTemp_Prio = 2 THEN
        bAlarmHigh := TRUE;
    ELSE
        bAlarmMedium := TRUE;
    END_IF;
END_IF;

(* ISA-18.2 Alm05_VacBoxLoss: Vacuum Box Ch-1 Loss of Vacuum > -4.5 [mbar] *)
IF (ePackML_State = 6) AND (rVotedVacBoxCh1_mbar > -4.5) THEN
    Alm05_VacBoxLoss_Raw := TRUE;
ELSIF rVotedVacBoxCh1_mbar < -6.0 THEN
    Alm05_VacBoxLoss_Raw := FALSE;
END_IF;
IF Alm05_VacBoxLoss_Raw AND (NOT Alm05_VacBoxLoss_Shelved) THEN
    Alm05_VacBoxLoss_OffTmr_ms := 0.0;
    Alm05_VacBoxLoss_OnTmr_ms := Alm05_VacBoxLoss_OnTmr_ms + rScanTime_ms;
    IF Alm05_VacBoxLoss_OnTmr_ms >= 1200.0 THEN
        IF NOT Alm05_VacBoxLoss_Active THEN Alm05_VacBoxLoss_Acked := FALSE; END_IF;
        Alm05_VacBoxLoss_Active := TRUE;
    END_IF;
ELSE
    Alm05_VacBoxLoss_OnTmr_ms := 0.0;
    Alm05_VacBoxLoss_OffTmr_ms := Alm05_VacBoxLoss_OffTmr_ms + rScanTime_ms;
    IF Alm05_VacBoxLoss_OffTmr_ms >= 2000.0 THEN
        Alm05_VacBoxLoss_Active := FALSE;
    END_IF;
END_IF;
IF bCmd_AckAllAlarms THEN Alm05_VacBoxLoss_Acked := TRUE; END_IF;
IF Alm05_VacBoxLoss_Active THEN
    nActiveAlarmCount := nActiveAlarmCount + 1;
    IF Alm05_VacBoxLoss_Prio = 1 THEN
        bAlarmCritical := TRUE;
    ELSIF Alm05_VacBoxLoss_Prio = 2 THEN
        bAlarmHigh := TRUE;
    ELSE
        bAlarmMedium := TRUE;
    END_IF;
END_IF;

(* ISA-18.2 Alm06_VacBoxOverVac: Vacuum Box Ch-1 Over-Vacuum < -22.0 [mbar] *)
IF rVotedVacBoxCh1_mbar < -22.0 THEN
    Alm06_VacBoxOverVac_Raw := TRUE;
ELSIF rVotedVacBoxCh1_mbar > -19.5 THEN
    Alm06_VacBoxOverVac_Raw := FALSE;
END_IF;
IF Alm06_VacBoxOverVac_Raw AND (NOT Alm06_VacBoxOverVac_Shelved) THEN
    Alm06_VacBoxOverVac_OffTmr_ms := 0.0;
    Alm06_VacBoxOverVac_OnTmr_ms := Alm06_VacBoxOverVac_OnTmr_ms + rScanTime_ms;
    IF Alm06_VacBoxOverVac_OnTmr_ms >= 800.0 THEN
        IF NOT Alm06_VacBoxOverVac_Active THEN Alm06_VacBoxOverVac_Acked := FALSE; END_IF;
        Alm06_VacBoxOverVac_Active := TRUE;
    END_IF;
ELSE
    Alm06_VacBoxOverVac_OnTmr_ms := 0.0;
    Alm06_VacBoxOverVac_OffTmr_ms := Alm06_VacBoxOverVac_OffTmr_ms + rScanTime_ms;
    IF Alm06_VacBoxOverVac_OffTmr_ms >= 1500.0 THEN
        Alm06_VacBoxOverVac_Active := FALSE;
    END_IF;
END_IF;
IF bCmd_AckAllAlarms THEN Alm06_VacBoxOverVac_Acked := TRUE; END_IF;
IF Alm06_VacBoxOverVac_Active THEN
    nActiveAlarmCount := nActiveAlarmCount + 1;
    IF Alm06_VacBoxOverVac_Prio = 1 THEN
        bAlarmCritical := TRUE;
    ELSIF Alm06_VacBoxOverVac_Prio = 2 THEN
        bAlarmHigh := TRUE;
    ELSE
        bAlarmMedium := TRUE;
    END_IF;
END_IF;

(* ISA-18.2 Alm07_GaugeThickHH: Film Total Thickness HH > USL [um] *)
IF (ePackML_State = 6) AND (rVotedGaugeThick_um > rSpecUpperLimit_um) THEN
    Alm07_GaugeThickHH_Raw := TRUE;
ELSIF rVotedGaugeThick_um < (rSpecUpperLimit_um - 1.5) THEN
    Alm07_GaugeThickHH_Raw := FALSE;
END_IF;
IF Alm07_GaugeThickHH_Raw AND (NOT Alm07_GaugeThickHH_Shelved) THEN
    Alm07_GaugeThickHH_OffTmr_ms := 0.0;
    Alm07_GaugeThickHH_OnTmr_ms := Alm07_GaugeThickHH_OnTmr_ms + rScanTime_ms;
    IF Alm07_GaugeThickHH_OnTmr_ms >= 2000.0 THEN
        IF NOT Alm07_GaugeThickHH_Active THEN Alm07_GaugeThickHH_Acked := FALSE; END_IF;
        Alm07_GaugeThickHH_Active := TRUE;
    END_IF;
ELSE
    Alm07_GaugeThickHH_OnTmr_ms := 0.0;
    Alm07_GaugeThickHH_OffTmr_ms := Alm07_GaugeThickHH_OffTmr_ms + rScanTime_ms;
    IF Alm07_GaugeThickHH_OffTmr_ms >= 3000.0 THEN
        Alm07_GaugeThickHH_Active := FALSE;
    END_IF;
END_IF;
IF bCmd_AckAllAlarms THEN Alm07_GaugeThickHH_Acked := TRUE; END_IF;
IF Alm07_GaugeThickHH_Active THEN
    nActiveAlarmCount := nActiveAlarmCount + 1;
    IF Alm07_GaugeThickHH_Prio = 1 THEN
        bAlarmCritical := TRUE;
    ELSIF Alm07_GaugeThickHH_Prio = 2 THEN
        bAlarmHigh := TRUE;
    ELSE
        bAlarmMedium := TRUE;
    END_IF;
END_IF;

(* ISA-18.2 Alm08_GaugeThickLL: Film Total Thickness LL < LSL [um] *)
IF (ePackML_State = 6) AND (rVotedGaugeThick_um < rSpecLowerLimit_um) THEN
    Alm08_GaugeThickLL_Raw := TRUE;
ELSIF rVotedGaugeThick_um > (rSpecLowerLimit_um + 1.5) THEN
    Alm08_GaugeThickLL_Raw := FALSE;
END_IF;
IF Alm08_GaugeThickLL_Raw AND (NOT Alm08_GaugeThickLL_Shelved) THEN
    Alm08_GaugeThickLL_OffTmr_ms := 0.0;
    Alm08_GaugeThickLL_OnTmr_ms := Alm08_GaugeThickLL_OnTmr_ms + rScanTime_ms;
    IF Alm08_GaugeThickLL_OnTmr_ms >= 2000.0 THEN
        IF NOT Alm08_GaugeThickLL_Active THEN Alm08_GaugeThickLL_Acked := FALSE; END_IF;
        Alm08_GaugeThickLL_Active := TRUE;
    END_IF;
ELSE
    Alm08_GaugeThickLL_OnTmr_ms := 0.0;
    Alm08_GaugeThickLL_OffTmr_ms := Alm08_GaugeThickLL_OffTmr_ms + rScanTime_ms;
    IF Alm08_GaugeThickLL_OffTmr_ms >= 3000.0 THEN
        Alm08_GaugeThickLL_Active := FALSE;
    END_IF;
END_IF;
IF bCmd_AckAllAlarms THEN Alm08_GaugeThickLL_Acked := TRUE; END_IF;
IF Alm08_GaugeThickLL_Active THEN
    nActiveAlarmCount := nActiveAlarmCount + 1;
    IF Alm08_GaugeThickLL_Prio = 1 THEN
        bAlarmCritical := TRUE;
    ELSIF Alm08_GaugeThickLL_Prio = 2 THEN
        bAlarmHigh := TRUE;
    ELSE
        bAlarmMedium := TRUE;
    END_IF;
END_IF;

(* ISA-18.2 Alm09_Cd2SigmaHigh: CD 2-Sigma Profile Uniformity > 3.5 [%] *)
IF (ePackML_State = 6) AND (rCdProfile2Sigma_pct > 3.5) THEN
    Alm09_Cd2SigmaHigh_Raw := TRUE;
ELSIF rCdProfile2Sigma_pct < 2.8 THEN
    Alm09_Cd2SigmaHigh_Raw := FALSE;
END_IF;
IF Alm09_Cd2SigmaHigh_Raw AND (NOT Alm09_Cd2SigmaHigh_Shelved) THEN
    Alm09_Cd2SigmaHigh_OffTmr_ms := 0.0;
    Alm09_Cd2SigmaHigh_OnTmr_ms := Alm09_Cd2SigmaHigh_OnTmr_ms + rScanTime_ms;
    IF Alm09_Cd2SigmaHigh_OnTmr_ms >= 5000.0 THEN
        IF NOT Alm09_Cd2SigmaHigh_Active THEN Alm09_Cd2SigmaHigh_Acked := FALSE; END_IF;
        Alm09_Cd2SigmaHigh_Active := TRUE;
    END_IF;
ELSE
    Alm09_Cd2SigmaHigh_OnTmr_ms := 0.0;
    Alm09_Cd2SigmaHigh_OffTmr_ms := Alm09_Cd2SigmaHigh_OffTmr_ms + rScanTime_ms;
    IF Alm09_Cd2SigmaHigh_OffTmr_ms >= 5000.0 THEN
        Alm09_Cd2SigmaHigh_Active := FALSE;
    END_IF;
END_IF;
IF bCmd_AckAllAlarms THEN Alm09_Cd2SigmaHigh_Acked := TRUE; END_IF;
IF Alm09_Cd2SigmaHigh_Active THEN
    nActiveAlarmCount := nActiveAlarmCount + 1;
    IF Alm09_Cd2SigmaHigh_Prio = 1 THEN
        bAlarmCritical := TRUE;
    ELSIF Alm09_Cd2SigmaHigh_Prio = 2 THEN
        bAlarmHigh := TRUE;
    ELSE
        bAlarmMedium := TRUE;
    END_IF;
END_IF;

(* ISA-18.2 Alm10_EvohShareDev: EVOH Core Barrier Layer Deviation > 1.8 [%] *)
IF (ePackML_State = 6) AND (ABS(rIrEvohLayerMeas_pct - rTargetEvohShare_pct) > 1.8) THEN
    Alm10_EvohShareDev_Raw := TRUE;
ELSIF ABS(rIrEvohLayerMeas_pct - rTargetEvohShare_pct) < 1.2 THEN
    Alm10_EvohShareDev_Raw := FALSE;
END_IF;
IF Alm10_EvohShareDev_Raw AND (NOT Alm10_EvohShareDev_Shelved) THEN
    Alm10_EvohShareDev_OffTmr_ms := 0.0;
    Alm10_EvohShareDev_OnTmr_ms := Alm10_EvohShareDev_OnTmr_ms + rScanTime_ms;
    IF Alm10_EvohShareDev_OnTmr_ms >= 4000.0 THEN
        IF NOT Alm10_EvohShareDev_Active THEN Alm10_EvohShareDev_Acked := FALSE; END_IF;
        Alm10_EvohShareDev_Active := TRUE;
    END_IF;
ELSE
    Alm10_EvohShareDev_OnTmr_ms := 0.0;
    Alm10_EvohShareDev_OffTmr_ms := Alm10_EvohShareDev_OffTmr_ms + rScanTime_ms;
    IF Alm10_EvohShareDev_OffTmr_ms >= 4000.0 THEN
        Alm10_EvohShareDev_Active := FALSE;
    END_IF;
END_IF;
IF bCmd_AckAllAlarms THEN Alm10_EvohShareDev_Acked := TRUE; END_IF;
IF Alm10_EvohShareDev_Active THEN
    nActiveAlarmCount := nActiveAlarmCount + 1;
    IF Alm10_EvohShareDev_Prio = 1 THEN
        bAlarmCritical := TRUE;
    ELSIF Alm10_EvohShareDev_Prio = 2 THEN
        bAlarmHigh := TRUE;
    ELSE
        bAlarmMedium := TRUE;
    END_IF;
END_IF;

(* ISA-18.2 Alm11_ChillWaterHH: Primary Chill Roll Water Supply Temp > 42.0 [deg C] *)
IF rVotedChillWaterTemp_C > 42.0 THEN
    Alm11_ChillWaterHH_Raw := TRUE;
ELSIF rVotedChillWaterTemp_C < 39.0 THEN
    Alm11_ChillWaterHH_Raw := FALSE;
END_IF;
IF Alm11_ChillWaterHH_Raw AND (NOT Alm11_ChillWaterHH_Shelved) THEN
    Alm11_ChillWaterHH_OffTmr_ms := 0.0;
    Alm11_ChillWaterHH_OnTmr_ms := Alm11_ChillWaterHH_OnTmr_ms + rScanTime_ms;
    IF Alm11_ChillWaterHH_OnTmr_ms >= 1500.0 THEN
        IF NOT Alm11_ChillWaterHH_Active THEN Alm11_ChillWaterHH_Acked := FALSE; END_IF;
        Alm11_ChillWaterHH_Active := TRUE;
    END_IF;
ELSE
    Alm11_ChillWaterHH_OnTmr_ms := 0.0;
    Alm11_ChillWaterHH_OffTmr_ms := Alm11_ChillWaterHH_OffTmr_ms + rScanTime_ms;
    IF Alm11_ChillWaterHH_OffTmr_ms >= 3000.0 THEN
        Alm11_ChillWaterHH_Active := FALSE;
    END_IF;
END_IF;
IF bCmd_AckAllAlarms THEN Alm11_ChillWaterHH_Acked := TRUE; END_IF;
IF Alm11_ChillWaterHH_Active THEN
    nActiveAlarmCount := nActiveAlarmCount + 1;
    IF Alm11_ChillWaterHH_Prio = 1 THEN
        bAlarmCritical := TRUE;
    ELSIF Alm11_ChillWaterHH_Prio = 2 THEN
        bAlarmHigh := TRUE;
    ELSE
        bAlarmMedium := TRUE;
    END_IF;
END_IF;

(* ISA-18.2 Alm12_ChillDeltaTHigh: Primary Chill Roll Water Delta-T > 6.5 [deg C] *)
IF (rChillRollReturnTemp_C - rVotedChillWaterTemp_C) > 6.5 THEN
    Alm12_ChillDeltaTHigh_Raw := TRUE;
ELSIF (rChillRollReturnTemp_C - rVotedChillWaterTemp_C) < 5.0 THEN
    Alm12_ChillDeltaTHigh_Raw := FALSE;
END_IF;
IF Alm12_ChillDeltaTHigh_Raw AND (NOT Alm12_ChillDeltaTHigh_Shelved) THEN
    Alm12_ChillDeltaTHigh_OffTmr_ms := 0.0;
    Alm12_ChillDeltaTHigh_OnTmr_ms := Alm12_ChillDeltaTHigh_OnTmr_ms + rScanTime_ms;
    IF Alm12_ChillDeltaTHigh_OnTmr_ms >= 2500.0 THEN
        IF NOT Alm12_ChillDeltaTHigh_Active THEN Alm12_ChillDeltaTHigh_Acked := FALSE; END_IF;
        Alm12_ChillDeltaTHigh_Active := TRUE;
    END_IF;
ELSE
    Alm12_ChillDeltaTHigh_OnTmr_ms := 0.0;
    Alm12_ChillDeltaTHigh_OffTmr_ms := Alm12_ChillDeltaTHigh_OffTmr_ms + rScanTime_ms;
    IF Alm12_ChillDeltaTHigh_OffTmr_ms >= 3000.0 THEN
        Alm12_ChillDeltaTHigh_Active := FALSE;
    END_IF;
END_IF;
IF bCmd_AckAllAlarms THEN Alm12_ChillDeltaTHigh_Acked := TRUE; END_IF;
IF Alm12_ChillDeltaTHigh_Active THEN
    nActiveAlarmCount := nActiveAlarmCount + 1;
    IF Alm12_ChillDeltaTHigh_Prio = 1 THEN
        bAlarmCritical := TRUE;
    ELSIF Alm12_ChillDeltaTHigh_Prio = 2 THEN
        bAlarmHigh := TRUE;
    ELSE
        bAlarmMedium := TRUE;
    END_IF;
END_IF;

(* ISA-18.2 Alm13_PinLeftArc: Left Electrostatic Pinning Corona Arc > 1850 [uA] *)
IF rElectroPinCurrLeft_uA > 1850.0 THEN
    Alm13_PinLeftArc_Raw := TRUE;
ELSIF rElectroPinCurrLeft_uA < 1400.0 THEN
    Alm13_PinLeftArc_Raw := FALSE;
END_IF;
IF Alm13_PinLeftArc_Raw AND (NOT Alm13_PinLeftArc_Shelved) THEN
    Alm13_PinLeftArc_OffTmr_ms := 0.0;
    Alm13_PinLeftArc_OnTmr_ms := Alm13_PinLeftArc_OnTmr_ms + rScanTime_ms;
    IF Alm13_PinLeftArc_OnTmr_ms >= 120.0 THEN
        IF NOT Alm13_PinLeftArc_Active THEN Alm13_PinLeftArc_Acked := FALSE; END_IF;
        Alm13_PinLeftArc_Active := TRUE;
    END_IF;
ELSE
    Alm13_PinLeftArc_OnTmr_ms := 0.0;
    Alm13_PinLeftArc_OffTmr_ms := Alm13_PinLeftArc_OffTmr_ms + rScanTime_ms;
    IF Alm13_PinLeftArc_OffTmr_ms >= 2000.0 THEN
        Alm13_PinLeftArc_Active := FALSE;
    END_IF;
END_IF;
IF bCmd_AckAllAlarms THEN Alm13_PinLeftArc_Acked := TRUE; END_IF;
IF Alm13_PinLeftArc_Active THEN
    nActiveAlarmCount := nActiveAlarmCount + 1;
    IF Alm13_PinLeftArc_Prio = 1 THEN
        bAlarmCritical := TRUE;
    ELSIF Alm13_PinLeftArc_Prio = 2 THEN
        bAlarmHigh := TRUE;
    ELSE
        bAlarmMedium := TRUE;
    END_IF;
END_IF;

(* ISA-18.2 Alm14_PinRightArc: Right Electrostatic Pinning Corona Arc > 1850 [uA] *)
IF rElectroPinCurrRight_uA > 1850.0 THEN
    Alm14_PinRightArc_Raw := TRUE;
ELSIF rElectroPinCurrRight_uA < 1400.0 THEN
    Alm14_PinRightArc_Raw := FALSE;
END_IF;
IF Alm14_PinRightArc_Raw AND (NOT Alm14_PinRightArc_Shelved) THEN
    Alm14_PinRightArc_OffTmr_ms := 0.0;
    Alm14_PinRightArc_OnTmr_ms := Alm14_PinRightArc_OnTmr_ms + rScanTime_ms;
    IF Alm14_PinRightArc_OnTmr_ms >= 120.0 THEN
        IF NOT Alm14_PinRightArc_Active THEN Alm14_PinRightArc_Acked := FALSE; END_IF;
        Alm14_PinRightArc_Active := TRUE;
    END_IF;
ELSE
    Alm14_PinRightArc_OnTmr_ms := 0.0;
    Alm14_PinRightArc_OffTmr_ms := Alm14_PinRightArc_OffTmr_ms + rScanTime_ms;
    IF Alm14_PinRightArc_OffTmr_ms >= 2000.0 THEN
        Alm14_PinRightArc_Active := FALSE;
    END_IF;
END_IF;
IF bCmd_AckAllAlarms THEN Alm14_PinRightArc_Acked := TRUE; END_IF;
IF Alm14_PinRightArc_Active THEN
    nActiveAlarmCount := nActiveAlarmCount + 1;
    IF Alm14_PinRightArc_Prio = 1 THEN
        bAlarmCritical := TRUE;
    ELSIF Alm14_PinRightArc_Prio = 2 THEN
        bAlarmHigh := TRUE;
    ELSE
        bAlarmMedium := TRUE;
    END_IF;
END_IF;

(* ISA-18.2 Alm15_ExtTorqueHigh: Co-Extruder Drive Torque Overlimit > 92.0 [%] *)
IF (rExtA_Torque_pct > 92.0) OR (rExtB_Torque_pct > 92.0) OR (rExtC_Torque_pct > 92.0) OR (rExtD_Torque_pct > 92.0) OR (rExtE_Torque_pct > 92.0) OR (rExtF_Torque_pct > 92.0) OR (rExtG_Torque_pct > 92.0) THEN
    Alm15_ExtTorqueHigh_Raw := TRUE;
ELSIF (rExtA_Torque_pct < 86.0) AND (rExtB_Torque_pct < 86.0) AND (rExtC_Torque_pct < 86.0) AND (rExtD_Torque_pct < 86.0) AND (rExtE_Torque_pct < 86.0) AND (rExtF_Torque_pct < 86.0) AND (rExtG_Torque_pct < 86.0) THEN
    Alm15_ExtTorqueHigh_Raw := FALSE;
END_IF;
IF Alm15_ExtTorqueHigh_Raw AND (NOT Alm15_ExtTorqueHigh_Shelved) THEN
    Alm15_ExtTorqueHigh_OffTmr_ms := 0.0;
    Alm15_ExtTorqueHigh_OnTmr_ms := Alm15_ExtTorqueHigh_OnTmr_ms + rScanTime_ms;
    IF Alm15_ExtTorqueHigh_OnTmr_ms >= 600.0 THEN
        IF NOT Alm15_ExtTorqueHigh_Active THEN Alm15_ExtTorqueHigh_Acked := FALSE; END_IF;
        Alm15_ExtTorqueHigh_Active := TRUE;
    END_IF;
ELSE
    Alm15_ExtTorqueHigh_OnTmr_ms := 0.0;
    Alm15_ExtTorqueHigh_OffTmr_ms := Alm15_ExtTorqueHigh_OffTmr_ms + rScanTime_ms;
    IF Alm15_ExtTorqueHigh_OffTmr_ms >= 2000.0 THEN
        Alm15_ExtTorqueHigh_Active := FALSE;
    END_IF;
END_IF;
IF bCmd_AckAllAlarms THEN Alm15_ExtTorqueHigh_Acked := TRUE; END_IF;
IF Alm15_ExtTorqueHigh_Active THEN
    nActiveAlarmCount := nActiveAlarmCount + 1;
    IF Alm15_ExtTorqueHigh_Prio = 1 THEN
        bAlarmCritical := TRUE;
    ELSIF Alm15_ExtTorqueHigh_Prio = 2 THEN
        bAlarmHigh := TRUE;
    ELSE
        bAlarmMedium := TRUE;
    END_IF;
END_IF;

(* ISA-18.2 Alm16_HopperStarve: Gravimetric Feeder Hopper Low Level < 18.0 [%] *)
IF (rExtA_HopperLevel_pct < 18.0) OR (rExtB_HopperLevel_pct < 18.0) OR (rExtC_HopperLevel_pct < 18.0) OR (rExtD_HopperLevel_pct < 18.0) OR (rExtE_HopperLevel_pct < 18.0) OR (rExtF_HopperLevel_pct < 18.0) OR (rExtG_HopperLevel_pct < 18.0) THEN
    Alm16_HopperStarve_Raw := TRUE;
ELSIF (rExtA_HopperLevel_pct > 25.0) AND (rExtB_HopperLevel_pct > 25.0) AND (rExtC_HopperLevel_pct > 25.0) AND (rExtD_HopperLevel_pct > 25.0) AND (rExtE_HopperLevel_pct > 25.0) AND (rExtF_HopperLevel_pct > 25.0) AND (rExtG_HopperLevel_pct > 25.0) THEN
    Alm16_HopperStarve_Raw := FALSE;
END_IF;
IF Alm16_HopperStarve_Raw AND (NOT Alm16_HopperStarve_Shelved) THEN
    Alm16_HopperStarve_OffTmr_ms := 0.0;
    Alm16_HopperStarve_OnTmr_ms := Alm16_HopperStarve_OnTmr_ms + rScanTime_ms;
    IF Alm16_HopperStarve_OnTmr_ms >= 3000.0 THEN
        IF NOT Alm16_HopperStarve_Active THEN Alm16_HopperStarve_Acked := FALSE; END_IF;
        Alm16_HopperStarve_Active := TRUE;
    END_IF;
ELSE
    Alm16_HopperStarve_OnTmr_ms := 0.0;
    Alm16_HopperStarve_OffTmr_ms := Alm16_HopperStarve_OffTmr_ms + rScanTime_ms;
    IF Alm16_HopperStarve_OffTmr_ms >= 3000.0 THEN
        Alm16_HopperStarve_Active := FALSE;
    END_IF;
END_IF;
IF bCmd_AckAllAlarms THEN Alm16_HopperStarve_Acked := TRUE; END_IF;
IF Alm16_HopperStarve_Active THEN
    nActiveAlarmCount := nActiveAlarmCount + 1;
    IF Alm16_HopperStarve_Prio = 1 THEN
        bAlarmCritical := TRUE;
    ELSIF Alm16_HopperStarve_Prio = 2 THEN
        bAlarmHigh := TRUE;
    ELSE
        bAlarmMedium := TRUE;
    END_IF;
END_IF;

(* ISA-18.2 Alm17_DieBoltFault: Automatic Die Lip Bolt Heater Fault >= 2 Zones *)
IF nBoltFaultCount >= 2 THEN
    Alm17_DieBoltFault_Raw := TRUE;
ELSIF nBoltFaultCount = 0 THEN
    Alm17_DieBoltFault_Raw := FALSE;
END_IF;
IF Alm17_DieBoltFault_Raw AND (NOT Alm17_DieBoltFault_Shelved) THEN
    Alm17_DieBoltFault_OffTmr_ms := 0.0;
    Alm17_DieBoltFault_OnTmr_ms := Alm17_DieBoltFault_OnTmr_ms + rScanTime_ms;
    IF Alm17_DieBoltFault_OnTmr_ms >= 1000.0 THEN
        IF NOT Alm17_DieBoltFault_Active THEN Alm17_DieBoltFault_Acked := FALSE; END_IF;
        Alm17_DieBoltFault_Active := TRUE;
    END_IF;
ELSE
    Alm17_DieBoltFault_OnTmr_ms := 0.0;
    Alm17_DieBoltFault_OffTmr_ms := Alm17_DieBoltFault_OffTmr_ms + rScanTime_ms;
    IF Alm17_DieBoltFault_OffTmr_ms >= 3000.0 THEN
        Alm17_DieBoltFault_Active := FALSE;
    END_IF;
END_IF;
IF bCmd_AckAllAlarms THEN Alm17_DieBoltFault_Acked := TRUE; END_IF;
IF Alm17_DieBoltFault_Active THEN
    nActiveAlarmCount := nActiveAlarmCount + 1;
    IF Alm17_DieBoltFault_Prio = 1 THEN
        bAlarmCritical := TRUE;
    ELSIF Alm17_DieBoltFault_Prio = 2 THEN
        bAlarmHigh := TRUE;
    ELSE
        bAlarmMedium := TRUE;
    END_IF;
END_IF;

(* ISA-18.2 Alm18_WebTensionHigh: Chill-to-Pull Web Tension HH > 680.0 [N] *)
IF (ePackML_State = 6) AND (rWebTensionNip_N > 680.0) THEN
    Alm18_WebTensionHigh_Raw := TRUE;
ELSIF rWebTensionNip_N < 630.0 THEN
    Alm18_WebTensionHigh_Raw := FALSE;
END_IF;
IF Alm18_WebTensionHigh_Raw AND (NOT Alm18_WebTensionHigh_Shelved) THEN
    Alm18_WebTensionHigh_OffTmr_ms := 0.0;
    Alm18_WebTensionHigh_OnTmr_ms := Alm18_WebTensionHigh_OnTmr_ms + rScanTime_ms;
    IF Alm18_WebTensionHigh_OnTmr_ms >= 500.0 THEN
        IF NOT Alm18_WebTensionHigh_Active THEN Alm18_WebTensionHigh_Acked := FALSE; END_IF;
        Alm18_WebTensionHigh_Active := TRUE;
    END_IF;
ELSE
    Alm18_WebTensionHigh_OnTmr_ms := 0.0;
    Alm18_WebTensionHigh_OffTmr_ms := Alm18_WebTensionHigh_OffTmr_ms + rScanTime_ms;
    IF Alm18_WebTensionHigh_OffTmr_ms >= 2000.0 THEN
        Alm18_WebTensionHigh_Active := FALSE;
    END_IF;
END_IF;
IF bCmd_AckAllAlarms THEN Alm18_WebTensionHigh_Acked := TRUE; END_IF;
IF Alm18_WebTensionHigh_Active THEN
    nActiveAlarmCount := nActiveAlarmCount + 1;
    IF Alm18_WebTensionHigh_Prio = 1 THEN
        bAlarmCritical := TRUE;
    ELSIF Alm18_WebTensionHigh_Prio = 2 THEN
        bAlarmHigh := TRUE;
    ELSE
        bAlarmMedium := TRUE;
    END_IF;
END_IF;

(* ISA-18.2 Alm19_TmrDegraded: 2oo3 TMR Sensor Triad Degraded / Fault *)
IF bTmrAnyDegraded OR bTmrAnyFault THEN
    Alm19_TmrDegraded_Raw := TRUE;
ELSIF (NOT bTmrAnyDegraded) AND (NOT bTmrAnyFault) THEN
    Alm19_TmrDegraded_Raw := FALSE;
END_IF;
IF Alm19_TmrDegraded_Raw AND (NOT Alm19_TmrDegraded_Shelved) THEN
    Alm19_TmrDegraded_OffTmr_ms := 0.0;
    Alm19_TmrDegraded_OnTmr_ms := Alm19_TmrDegraded_OnTmr_ms + rScanTime_ms;
    IF Alm19_TmrDegraded_OnTmr_ms >= 1000.0 THEN
        IF NOT Alm19_TmrDegraded_Active THEN Alm19_TmrDegraded_Acked := FALSE; END_IF;
        Alm19_TmrDegraded_Active := TRUE;
    END_IF;
ELSE
    Alm19_TmrDegraded_OnTmr_ms := 0.0;
    Alm19_TmrDegraded_OffTmr_ms := Alm19_TmrDegraded_OffTmr_ms + rScanTime_ms;
    IF Alm19_TmrDegraded_OffTmr_ms >= 3000.0 THEN
        Alm19_TmrDegraded_Active := FALSE;
    END_IF;
END_IF;
IF bCmd_AckAllAlarms THEN Alm19_TmrDegraded_Acked := TRUE; END_IF;
IF Alm19_TmrDegraded_Active THEN
    nActiveAlarmCount := nActiveAlarmCount + 1;
    IF Alm19_TmrDegraded_Prio = 1 THEN
        bAlarmCritical := TRUE;
    ELSIF Alm19_TmrDegraded_Prio = 2 THEN
        bAlarmHigh := TRUE;
    ELSE
        bAlarmMedium := TRUE;
    END_IF;
END_IF;

(* ISA-18.2 Alm20_ScannerStale: X-Ray/Beta Gauge Scan Timeout > 18.0 [s] *)
IF (ePackML_State = 6) AND (rScannerWatchdog_s > 18.0) THEN
    Alm20_ScannerStale_Raw := TRUE;
ELSIF rScannerWatchdog_s < 2.0 THEN
    Alm20_ScannerStale_Raw := FALSE;
END_IF;
IF Alm20_ScannerStale_Raw AND (NOT Alm20_ScannerStale_Shelved) THEN
    Alm20_ScannerStale_OffTmr_ms := 0.0;
    Alm20_ScannerStale_OnTmr_ms := Alm20_ScannerStale_OnTmr_ms + rScanTime_ms;
    IF Alm20_ScannerStale_OnTmr_ms >= 500.0 THEN
        IF NOT Alm20_ScannerStale_Active THEN Alm20_ScannerStale_Acked := FALSE; END_IF;
        Alm20_ScannerStale_Active := TRUE;
    END_IF;
ELSE
    Alm20_ScannerStale_OnTmr_ms := 0.0;
    Alm20_ScannerStale_OffTmr_ms := Alm20_ScannerStale_OffTmr_ms + rScanTime_ms;
    IF Alm20_ScannerStale_OffTmr_ms >= 1000.0 THEN
        Alm20_ScannerStale_Active := FALSE;
    END_IF;
END_IF;
IF bCmd_AckAllAlarms THEN Alm20_ScannerStale_Acked := TRUE; END_IF;
IF Alm20_ScannerStale_Active THEN
    nActiveAlarmCount := nActiveAlarmCount + 1;
    IF Alm20_ScannerStale_Prio = 1 THEN
        bAlarmCritical := TRUE;
    ELSIF Alm20_ScannerStale_Prio = 2 THEN
        bAlarmHigh := TRUE;
    ELSE
        bAlarmMedium := TRUE;
    END_IF;
END_IF;
(* ============================================================================================================ *)
(* === PHASE 6: SAFETY INSTRUMENTED SYSTEM (SIS / SIF) ISO 13849-1 CATEGORY 4 PL e INTERLOCKS === *)
(* ============================================================================================================ *)
(* SIF-01 Dual-Channel Emergency Stop & Guard Door Loop *)
IF (bSif01_EStop_ChA <> bSif01_EStop_ChB) THEN
    rSif01_DiscTimer_ms := rSif01_DiscTimer_ms + rScanTime_ms;
    IF rSif01_DiscTimer_ms >= 50.0 THEN
        bSif01_DiscFault := TRUE;
    END_IF;
ELSE
    rSif01_DiscTimer_ms := 0.0;
END_IF;
IF (NOT bSif01_EStop_ChA) OR (NOT bSif01_EStop_ChB) OR bSif01_DiscFault OR (FALSE) THEN
    bSif01_TripLatched := TRUE;
END_IF;

(* SIF-02 Feedblock/Extruder Overpressure Rupture Pre-Trip > 380 [bar] *)
IF (bSif02_OverPress_ChA <> bSif02_OverPress_ChB) THEN
    rSif02_DiscTimer_ms := rSif02_DiscTimer_ms + rScanTime_ms;
    IF rSif02_DiscTimer_ms >= 50.0 THEN
        bSif02_DiscFault := TRUE;
    END_IF;
ELSE
    rSif02_DiscTimer_ms := 0.0;
END_IF;
IF (NOT bSif02_OverPress_ChA) OR (NOT bSif02_OverPress_ChB) OR bSif02_DiscFault OR ((rVotedFbMeltPress_bar > 380.0)) THEN
    bSif02_TripLatched := TRUE;
END_IF;

(* SIF-03 X-Ray / Kr-85 Beta Radiometric Gauge Shutter Interlock *)
IF (bSif03_RadShutter_ChA <> bSif03_RadShutter_ChB) THEN
    rSif03_DiscTimer_ms := rSif03_DiscTimer_ms + rScanTime_ms;
    IF rSif03_DiscTimer_ms >= 50.0 THEN
        bSif03_DiscFault := TRUE;
    END_IF;
ELSE
    rSif03_DiscTimer_ms := 0.0;
END_IF;
IF (NOT bSif03_RadShutter_ChA) OR (NOT bSif03_RadShutter_ChB) OR bSif03_DiscFault OR (FALSE) THEN
    bSif03_TripLatched := TRUE;
END_IF;

(* SIF-04 30 [kV] Electrostatic Pinning Enclosure & Arc Fault *)
IF (bSif04_HvPinSafe_ChA <> bSif04_HvPinSafe_ChB) THEN
    rSif04_DiscTimer_ms := rSif04_DiscTimer_ms + rScanTime_ms;
    IF rSif04_DiscTimer_ms >= 50.0 THEN
        bSif04_DiscFault := TRUE;
    END_IF;
ELSE
    rSif04_DiscTimer_ms := 0.0;
END_IF;
IF (NOT bSif04_HvPinSafe_ChA) OR (NOT bSif04_HvPinSafe_ChB) OR bSif04_DiscFault OR ((rElectroPinCurrLeft_uA > 2400.0) OR (rElectroPinCurrRight_uA > 2400.0)) THEN
    bSif04_TripLatched := TRUE;
END_IF;

(* SIF-05 Primary Chill Roll Nip Crush Light Curtain *)
IF (bSif05_NipGuard_ChA <> bSif05_NipGuard_ChB) THEN
    rSif05_DiscTimer_ms := rSif05_DiscTimer_ms + rScanTime_ms;
    IF rSif05_DiscTimer_ms >= 50.0 THEN
        bSif05_DiscFault := TRUE;
    END_IF;
ELSE
    rSif05_DiscTimer_ms := 0.0;
END_IF;
IF (NOT bSif05_NipGuard_ChA) OR (NOT bSif05_NipGuard_ChB) OR bSif05_DiscFault OR (FALSE) THEN
    bSif05_TripLatched := TRUE;
END_IF;

(* SIF-06 EVOH Core Thermal Decomposition Purge Trip > 265 [deg C] *)
IF (bSif06_EvohOverTemp_ChA <> bSif06_EvohOverTemp_ChB) THEN
    rSif06_DiscTimer_ms := rSif06_DiscTimer_ms + rScanTime_ms;
    IF rSif06_DiscTimer_ms >= 50.0 THEN
        bSif06_DiscFault := TRUE;
    END_IF;
ELSE
    rSif06_DiscTimer_ms := 0.0;
END_IF;
IF (NOT bSif06_EvohOverTemp_ChA) OR (NOT bSif06_EvohOverTemp_ChB) OR bSif06_DiscFault OR ((rVotedEvohMeltTemp_C > 265.0)) THEN
    bSif06_TripLatched := TRUE;
END_IF;

(* External Device Monitoring (EDM) Contactor Feedback Supervision *)
IF (bStoEnableOut AND bSif_EdmContactorFb) OR ((NOT bStoEnableOut) AND (NOT bSif_EdmContactorFb)) THEN
    rSif_EdmTimer_ms := rSif_EdmTimer_ms + rScanTime_ms;
    IF rSif_EdmTimer_ms >= 120.0 THEN
        bSif_EdmFault := TRUE;
    END_IF;
ELSE
    rSif_EdmTimer_ms := 0.0;
END_IF;

(* Dual-Edge Validated Safety Reset Sequence (Requires All Channels Healthy & Zero Speed) *)
IF bCmd_SafetyReset AND (NOT bPrevSafetyReset) AND (rVotedChillSpeed_mpm < 0.5) THEN
    IF bSif01_EStop_ChA AND bSif01_EStop_ChB AND (NOT (FALSE)) THEN
        bSif01_DiscFault := FALSE;
        bSif01_TripLatched := FALSE;
    END_IF;
    IF bSif02_OverPress_ChA AND bSif02_OverPress_ChB AND (NOT ((rVotedFbMeltPress_bar > 380.0))) THEN
        bSif02_DiscFault := FALSE;
        bSif02_TripLatched := FALSE;
    END_IF;
    IF bSif03_RadShutter_ChA AND bSif03_RadShutter_ChB AND (NOT (FALSE)) THEN
        bSif03_DiscFault := FALSE;
        bSif03_TripLatched := FALSE;
    END_IF;
    IF bSif04_HvPinSafe_ChA AND bSif04_HvPinSafe_ChB AND (NOT ((rElectroPinCurrLeft_uA > 2400.0) OR (rElectroPinCurrRight_uA > 2400.0))) THEN
        bSif04_DiscFault := FALSE;
        bSif04_TripLatched := FALSE;
    END_IF;
    IF bSif05_NipGuard_ChA AND bSif05_NipGuard_ChB AND (NOT (FALSE)) THEN
        bSif05_DiscFault := FALSE;
        bSif05_TripLatched := FALSE;
    END_IF;
    IF bSif06_EvohOverTemp_ChA AND bSif06_EvohOverTemp_ChB AND (NOT ((rVotedEvohMeltTemp_C > 265.0))) THEN
        bSif06_DiscFault := FALSE;
        bSif06_TripLatched := FALSE;
    END_IF;
    IF bSif_EdmContactorFb THEN
        bSif_EdmFault := FALSE;
    END_IF;
END_IF;
bPrevSafetyReset := bCmd_SafetyReset;

(* Aggregate Cat 4 PL e Trip & Drive SS1 / STO Output Gating *)
bSafetyTripActive := bSif01_TripLatched OR bSif02_TripLatched OR bSif03_TripLatched OR bSif04_TripLatched OR bSif05_TripLatched OR bSif06_TripLatched OR bSif_EdmFault;
IF bSafetyTripActive THEN
    bSs1StopOut := TRUE;
    rSif_Ss1RampTimer_ms := rSif_Ss1RampTimer_ms + rScanTime_ms;
    IF (rSif_Ss1RampTimer_ms >= 800.0) OR bSif01_TripLatched OR bSif05_TripLatched THEN
        bStoEnableOut := FALSE;
    ELSE
        bStoEnableOut := TRUE;
    END_IF;
    bHvPinEnableOut := FALSE;
    bRadShutterPermit := FALSE;
ELSE
    bSs1StopOut := FALSE;
    rSif_Ss1RampTimer_ms := 0.0;
    bStoEnableOut := bEnableLine AND (ePackML_State <> 9);
END_IF;
(* ============================================================================================================ *)
(* === PHASE 7: 32-BIT BIT-PACKED TELEMETRY, ROLLING 50-ROLL SPC Cp/Cpk & OEE DIAGNOSTICS === *)
(* ============================================================================================================ *)
(* 7.1: Real-Time Specific Energy Consumption [kWh/kg] & OEE Availability/Performance *)
rTotalPower_kW := rExtA_MotorPower_kW + rExtB_MotorPower_kW + rExtC_MotorPower_kW + rExtD_MotorPower_kW + rExtE_MotorPower_kW + rExtF_MotorPower_kW + rExtG_MotorPower_kW + 48.0;
IF (ePackML_State = 6) AND (rTotalMassFlow_kgh > 10.0) THEN
    rSpecificEnergy_kWhkg := rTotalPower_kW / rTotalMassFlow_kgh;
ELSE
    rSpecificEnergy_kWhkg := 0.0;
END_IF;

IF bEnableLine THEN
    rTotalRunTime_s := rTotalRunTime_s + rDt_s;
    IF ePackML_State = 6 THEN
        rEffectiveRunTime_s := rEffectiveRunTime_s + rDt_s;
    ELSIF (ePackML_State = 8) OR (ePackML_State = 9) OR (ePackML_State = 5) THEN
        rDowntime_s := rDowntime_s + rDt_s;
    END_IF;
END_IF;
IF rTotalRunTime_s > 1.0 THEN
    rLineOee_pct := (rEffectiveRunTime_s / rTotalRunTime_s) * 100.0;
ELSE
    rLineOee_pct := 0.0;
END_IF;

(* 7.2: Rolling 50-Roll Statistical Process Control (SPC Cp / Cpk) Ring Buffer *)
IF ((bFlyingSpliceTrigger AND (NOT bPrevSpliceCmd)) OR (ePackML_State = 16)) AND (rStateDwell_s < 0.05) THEN
    nRollCounter := nRollCounter + 1;
    arSpcRollThick_um[nSpcWriteIdx] := rCdProfileMean_um;
    arSpcRoll2Sigma_pct[nSpcWriteIdx] := rCdProfile2Sigma_pct;
    arSpcRollEvoh_pct[nSpcWriteIdx] := rIrEvohLayerMeas_pct;
    nSpcWriteIdx := nSpcWriteIdx + 1;
    IF nSpcWriteIdx > 50 THEN nSpcWriteIdx := 1; END_IF;
    IF nSpcSampleCount < 50 THEN nSpcSampleCount := nSpcSampleCount + 1; END_IF;
END_IF;

IF nSpcSampleCount >= 2 THEN
    rTmpSum := 0.0;
    FOR iIdx := 1 TO nSpcSampleCount DO
        rTmpSum := rTmpSum + arSpcRollThick_um[iIdx];
    END_FOR;
    rSpcMeanThick_um := rTmpSum / INT_TO_REAL(nSpcSampleCount);
    rTmpVar := 0.0;
    FOR iIdx := 1 TO nSpcSampleCount DO
        rTmpVar := rTmpVar + ((arSpcRollThick_um[iIdx] - rSpcMeanThick_um) * (arSpcRollThick_um[iIdx] - rSpcMeanThick_um));
    END_FOR;
    rSpcSigmaThick_um := SQRT(rTmpVar / INT_TO_REAL(nSpcSampleCount - 1));
    IF rSpcSigmaThick_um < 0.05 THEN rSpcSigmaThick_um := 0.05; END_IF;
    rSpcCp_Thick := (rSpecUpperLimit_um - rSpecLowerLimit_um) / (6.0 * rSpcSigmaThick_um);
    IF ((rSpecUpperLimit_um - rSpcMeanThick_um) / (3.0 * rSpcSigmaThick_um)) < ((rSpcMeanThick_um - rSpecLowerLimit_um) / (3.0 * rSpcSigmaThick_um)) THEN
        rSpcCpk_Thick := (rSpecUpperLimit_um - rSpcMeanThick_um) / (3.0 * rSpcSigmaThick_um);
    ELSE
        rSpcCpk_Thick := (rSpcMeanThick_um - rSpecLowerLimit_um) / (3.0 * rSpcSigmaThick_um);
    END_IF;
ELSE
    rSpcMeanThick_um := rCdProfileMean_um;
    rSpcSigmaThick_um := 0.50;
    rSpcCp_Thick := (rSpecUpperLimit_um - rSpecLowerLimit_um) / 3.0;
    rSpcCpk_Thick := rSpcCp_Thick;
END_IF;

(* 7.3: 32-Bit Bit-Packed Industrial Telemetry Registers (8 DWORD Diagnostics) *)
(* Word 0: PackML State, SubStep & Operating Modes *)
dwTmpWord := INT_TO_DWORD(ePackML_State) AND 16#0000001F;
dwTmpWord := dwTmpWord OR SHL(INT_TO_DWORD(nPackML_SubStep) AND 16#0000000F, 5);
IF bEnableLine THEN dwTmpWord := dwTmpWord OR SHL(DWORD#1, 9); END_IF;
IF bLineRunning THEN dwTmpWord := dwTmpWord OR SHL(DWORD#1, 10); END_IF;
IF bLineReady THEN dwTmpWord := dwTmpWord OR SHL(DWORD#1, 11); END_IF;
IF bAutoDieBoltEnable THEN dwTmpWord := dwTmpWord OR SHL(DWORD#1, 12); END_IF;
IF bAutoMpcEnable THEN dwTmpWord := dwTmpWord OR SHL(DWORD#1, 13); END_IF;
IF bThermalSoakComplete THEN dwTmpWord := dwTmpWord OR SHL(DWORD#1, 14); END_IF;
IF bVacuumPulldownOk THEN dwTmpWord := dwTmpWord OR SHL(DWORD#1, 15); END_IF;
IF bPinningEstablished THEN dwTmpWord := dwTmpWord OR SHL(DWORD#1, 16); END_IF;
IF bScannerLocked THEN dwTmpWord := dwTmpWord OR SHL(DWORD#1, 17); END_IF;
IF rSpliceTimer_s > 0.0 THEN dwTmpWord := dwTmpWord OR SHL(DWORD#1, 18); END_IF;
IF bAlarmCritical THEN dwTmpWord := dwTmpWord OR SHL(DWORD#1, 19); END_IF;
IF bAlarmHigh THEN dwTmpWord := dwTmpWord OR SHL(DWORD#1, 20); END_IF;
IF bAlarmMedium THEN dwTmpWord := dwTmpWord OR SHL(DWORD#1, 21); END_IF;
dwDiagPackMLAndMode := dwTmpWord;

(* Word 1: 6-Triad 2oo3 TMR Voting Modes & Channel Faults *)
dwTmpWord := 16#00000000;
dwTmpWord := dwTmpWord OR SHL(INT_TO_DWORD(Tmr1_FbPress_Mode) AND 16#00000007, 0);
IF Tmr1_FbPress_FaultA OR Tmr1_FbPress_FaultB OR Tmr1_FbPress_FaultC THEN dwTmpWord := dwTmpWord OR SHL(DWORD#1, 3); END_IF;
dwTmpWord := dwTmpWord OR SHL(INT_TO_DWORD(Tmr2_EvohTemp_Mode) AND 16#00000007, 5);
IF Tmr2_EvohTemp_FaultA OR Tmr2_EvohTemp_FaultB OR Tmr2_EvohTemp_FaultC THEN dwTmpWord := dwTmpWord OR SHL(DWORD#1, 8); END_IF;
dwTmpWord := dwTmpWord OR SHL(INT_TO_DWORD(Tmr3_VacCh1_Mode) AND 16#00000007, 10);
IF Tmr3_VacCh1_FaultA OR Tmr3_VacCh1_FaultB OR Tmr3_VacCh1_FaultC THEN dwTmpWord := dwTmpWord OR SHL(DWORD#1, 13); END_IF;
dwTmpWord := dwTmpWord OR SHL(INT_TO_DWORD(Tmr4_ChillSpd_Mode) AND 16#00000007, 15);
IF Tmr4_ChillSpd_FaultA OR Tmr4_ChillSpd_FaultB OR Tmr4_ChillSpd_FaultC THEN dwTmpWord := dwTmpWord OR SHL(DWORD#1, 18); END_IF;
dwTmpWord := dwTmpWord OR SHL(INT_TO_DWORD(Tmr5_GaugeThk_Mode) AND 16#00000007, 20);
IF Tmr5_GaugeThk_FaultA OR Tmr5_GaugeThk_FaultB OR Tmr5_GaugeThk_FaultC THEN dwTmpWord := dwTmpWord OR SHL(DWORD#1, 23); END_IF;
dwTmpWord := dwTmpWord OR SHL(INT_TO_DWORD(Tmr6_WaterTmp_Mode) AND 16#00000007, 25);
IF Tmr6_WaterTmp_FaultA OR Tmr6_WaterTmp_FaultB OR Tmr6_WaterTmp_FaultC THEN dwTmpWord := dwTmpWord OR SHL(DWORD#1, 28); END_IF;
IF bTmrAnyDegraded THEN dwTmpWord := dwTmpWord OR SHL(DWORD#1, 30); END_IF;
IF bTmrAnyFault THEN dwTmpWord := dwTmpWord OR SHL(DWORD#1, 31); END_IF;
dwDiagTmrStatus := dwTmpWord;

(* Word 2: Co-Extruders A, B, C, D Status Bits *)
dwTmpWord := 16#00000000;
IF rExtA_ScrewSpeed_rpm > 1.0 THEN dwTmpWord := dwTmpWord OR SHL(DWORD#1, 0); END_IF;
IF rExtA_Torque_pct > 90.0 THEN dwTmpWord := dwTmpWord OR SHL(DWORD#1, 1); END_IF;
IF rExtA_MeltPress1_bar > 320.0 THEN dwTmpWord := dwTmpWord OR SHL(DWORD#1, 2); END_IF;
IF rExtA_HopperLevel_pct < 20.0 THEN dwTmpWord := dwTmpWord OR SHL(DWORD#1, 3); END_IF;
IF rExtB_ScrewSpeed_rpm > 1.0 THEN dwTmpWord := dwTmpWord OR SHL(DWORD#1, 8); END_IF;
IF rExtB_Torque_pct > 90.0 THEN dwTmpWord := dwTmpWord OR SHL(DWORD#1, 9); END_IF;
IF rExtB_MeltPress1_bar > 320.0 THEN dwTmpWord := dwTmpWord OR SHL(DWORD#1, 10); END_IF;
IF rExtB_HopperLevel_pct < 20.0 THEN dwTmpWord := dwTmpWord OR SHL(DWORD#1, 11); END_IF;
IF rExtC_ScrewSpeed_rpm > 1.0 THEN dwTmpWord := dwTmpWord OR SHL(DWORD#1, 16); END_IF;
IF rExtC_Torque_pct > 90.0 THEN dwTmpWord := dwTmpWord OR SHL(DWORD#1, 17); END_IF;
IF rExtC_MeltPress1_bar > 320.0 THEN dwTmpWord := dwTmpWord OR SHL(DWORD#1, 18); END_IF;
IF rExtC_HopperLevel_pct < 20.0 THEN dwTmpWord := dwTmpWord OR SHL(DWORD#1, 19); END_IF;
IF rExtD_ScrewSpeed_rpm > 1.0 THEN dwTmpWord := dwTmpWord OR SHL(DWORD#1, 24); END_IF;
IF rExtD_Torque_pct > 90.0 THEN dwTmpWord := dwTmpWord OR SHL(DWORD#1, 25); END_IF;
IF rExtD_MeltPress1_bar > 320.0 THEN dwTmpWord := dwTmpWord OR SHL(DWORD#1, 26); END_IF;
IF rExtD_HopperLevel_pct < 20.0 THEN dwTmpWord := dwTmpWord OR SHL(DWORD#1, 27); END_IF;
dwDiagExtrudersAB := dwTmpWord;

(* Word 3: Co-Extruders E, F, G & Feedblock Diagnostics *)
dwTmpWord := 16#00000000;
IF rExtE_ScrewSpeed_rpm > 1.0 THEN dwTmpWord := dwTmpWord OR SHL(DWORD#1, 0); END_IF;
IF rExtE_Torque_pct > 90.0 THEN dwTmpWord := dwTmpWord OR SHL(DWORD#1, 1); END_IF;
IF rExtE_MeltPress1_bar > 320.0 THEN dwTmpWord := dwTmpWord OR SHL(DWORD#1, 2); END_IF;
IF rExtE_HopperLevel_pct < 20.0 THEN dwTmpWord := dwTmpWord OR SHL(DWORD#1, 3); END_IF;
IF rExtF_ScrewSpeed_rpm > 1.0 THEN dwTmpWord := dwTmpWord OR SHL(DWORD#1, 8); END_IF;
IF rExtF_Torque_pct > 90.0 THEN dwTmpWord := dwTmpWord OR SHL(DWORD#1, 9); END_IF;
IF rExtF_MeltPress1_bar > 320.0 THEN dwTmpWord := dwTmpWord OR SHL(DWORD#1, 10); END_IF;
IF rExtF_HopperLevel_pct < 20.0 THEN dwTmpWord := dwTmpWord OR SHL(DWORD#1, 11); END_IF;
IF rExtG_ScrewSpeed_rpm > 1.0 THEN dwTmpWord := dwTmpWord OR SHL(DWORD#1, 16); END_IF;
IF rExtG_Torque_pct > 90.0 THEN dwTmpWord := dwTmpWord OR SHL(DWORD#1, 17); END_IF;
IF rExtG_MeltPress1_bar > 320.0 THEN dwTmpWord := dwTmpWord OR SHL(DWORD#1, 18); END_IF;
IF rExtG_HopperLevel_pct < 20.0 THEN dwTmpWord := dwTmpWord OR SHL(DWORD#1, 19); END_IF;
IF rFeedblockDiffPress_bar > 12.0 THEN dwTmpWord := dwTmpWord OR SHL(DWORD#1, 24); END_IF;
IF Alm01_FbOverPress_Active THEN dwTmpWord := dwTmpWord OR SHL(DWORD#1, 25); END_IF;
IF Alm03_EvohOverTemp_Active THEN dwTmpWord := dwTmpWord OR SHL(DWORD#1, 26); END_IF;
IF Alm10_EvohShareDev_Active THEN dwTmpWord := dwTmpWord OR SHL(DWORD#1, 27); END_IF;
dwDiagExtrudersEFG := dwTmpWord;

(* Word 4 & Word 5: 64 Automatic Die Bolt Heater Fault Bitmasks (Bolts 01..32 and 33..64) *)
dwDiagDieBoltsLow := 16#00000000;
dwDiagDieBoltsHigh := 16#00000000;
FOR iIdx := 1 TO 32 DO
    IF abBoltFault[iIdx] THEN dwDiagDieBoltsLow := dwDiagDieBoltsLow OR SHL(DWORD#1, iIdx - 1); END_IF;
END_FOR;
FOR iIdx := 33 TO 64 DO
    IF abBoltFault[iIdx] THEN dwDiagDieBoltsHigh := dwDiagDieBoltsHigh OR SHL(DWORD#1, iIdx - 33); END_IF;
END_FOR;

(* Word 6: Vacuum Box, Primary Chill Roll, Electrostatic Pinning & Profile Alarms *)
dwTmpWord := 16#00000000;
IF Alm05_VacBoxLoss_Active THEN dwTmpWord := dwTmpWord OR SHL(DWORD#1, 0); END_IF;
IF Alm06_VacBoxOverVac_Active THEN dwTmpWord := dwTmpWord OR SHL(DWORD#1, 1); END_IF;
IF Alm07_GaugeThickHH_Active THEN dwTmpWord := dwTmpWord OR SHL(DWORD#1, 2); END_IF;
IF Alm08_GaugeThickLL_Active THEN dwTmpWord := dwTmpWord OR SHL(DWORD#1, 3); END_IF;
IF Alm09_Cd2SigmaHigh_Active THEN dwTmpWord := dwTmpWord OR SHL(DWORD#1, 4); END_IF;
IF Alm11_ChillWaterHH_Active THEN dwTmpWord := dwTmpWord OR SHL(DWORD#1, 5); END_IF;
IF Alm12_ChillDeltaTHigh_Active THEN dwTmpWord := dwTmpWord OR SHL(DWORD#1, 6); END_IF;
IF Alm13_PinLeftArc_Active THEN dwTmpWord := dwTmpWord OR SHL(DWORD#1, 7); END_IF;
IF Alm14_PinRightArc_Active THEN dwTmpWord := dwTmpWord OR SHL(DWORD#1, 8); END_IF;
IF Alm18_WebTensionHigh_Active THEN dwTmpWord := dwTmpWord OR SHL(DWORD#1, 9); END_IF;
IF Alm20_ScannerStale_Active THEN dwTmpWord := dwTmpWord OR SHL(DWORD#1, 10); END_IF;
dwDiagVacChillPin := dwTmpWord;

(* Word 7: ISO 13849-1 Cat 4 PL e SIF & Safety Actuator Status *)
dwTmpWord := 16#00000000;
IF bSif01_TripLatched THEN dwTmpWord := dwTmpWord OR SHL(DWORD#1, 0); END_IF;
IF bSif01_DiscFault THEN dwTmpWord := dwTmpWord OR SHL(DWORD#1, 6); END_IF;
IF bSif02_TripLatched THEN dwTmpWord := dwTmpWord OR SHL(DWORD#1, 1); END_IF;
IF bSif02_DiscFault THEN dwTmpWord := dwTmpWord OR SHL(DWORD#1, 7); END_IF;
IF bSif03_TripLatched THEN dwTmpWord := dwTmpWord OR SHL(DWORD#1, 2); END_IF;
IF bSif03_DiscFault THEN dwTmpWord := dwTmpWord OR SHL(DWORD#1, 8); END_IF;
IF bSif04_TripLatched THEN dwTmpWord := dwTmpWord OR SHL(DWORD#1, 3); END_IF;
IF bSif04_DiscFault THEN dwTmpWord := dwTmpWord OR SHL(DWORD#1, 9); END_IF;
IF bSif05_TripLatched THEN dwTmpWord := dwTmpWord OR SHL(DWORD#1, 4); END_IF;
IF bSif05_DiscFault THEN dwTmpWord := dwTmpWord OR SHL(DWORD#1, 10); END_IF;
IF bSif06_TripLatched THEN dwTmpWord := dwTmpWord OR SHL(DWORD#1, 5); END_IF;
IF bSif06_DiscFault THEN dwTmpWord := dwTmpWord OR SHL(DWORD#1, 11); END_IF;
IF bSif_EdmFault THEN dwTmpWord := dwTmpWord OR SHL(DWORD#1, 12); END_IF;
IF bSafetyTripActive THEN dwTmpWord := dwTmpWord OR SHL(DWORD#1, 13); END_IF;
IF bStoEnableOut THEN dwTmpWord := dwTmpWord OR SHL(DWORD#1, 14); END_IF;
IF bSs1StopOut THEN dwTmpWord := dwTmpWord OR SHL(DWORD#1, 15); END_IF;
IF bRadShutterPermit THEN dwTmpWord := dwTmpWord OR SHL(DWORD#1, 16); END_IF;
IF bHvPinEnableOut THEN dwTmpWord := dwTmpWord OR SHL(DWORD#1, 17); END_IF;
dwDiagSafetySif := dwTmpWord;

END_FUNCTION_BLOCK
