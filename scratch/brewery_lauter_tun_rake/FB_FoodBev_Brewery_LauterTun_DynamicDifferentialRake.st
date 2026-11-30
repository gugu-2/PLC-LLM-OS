FUNCTION_BLOCK FB_FoodBev_Brewery_LauterTun_DynamicDifferentialRake
(*
 * ====================================================================================================================
 * CYBER-PHYSICAL SYSTEM SPECIFICATION & ARCHITECTURAL OVERVIEW
 * ====================================================================================================================
 * Target Asset          : Heavy Industrial Commercial Brewhouse 12.0-Meter Diameter Lauter Tun
 * Vessel Geometry       : Cylindrical Tun, Internal Diameter D = 12.00 [m], Cross-Section Area A = 113.097 [m2]
 * False Bottom Screen   : High-Precision Precision-Milled Wedge-Wire Sieve Screen (0.70 [mm] slot, 11.5 [%] void area)
 * Grist Charge Capacity : 18,500 [kg] to 25,000 [kg] Malted Barley / Adjunct Grist (High-Gravity 18.5 [deg Plato])
 * Nominal Wort Flow     : 180.0 [hL/h] to 680.0 [hL/h] continuous extract collection through concentric zones
 * 6-Arm Dynamic Rake    : Variable-Speed Profile Cutting & Grain Fluffing Machine with 6 Radial Cross-Arms,
 *                         Dual-Direction Profile Cutting Knives, Hydraulic Vertical Lifting Cylinder (0..650 [mm]),
 *                         and Variable-Speed Planetary Drive (0.0 to 4.5 [rpm], reverse capable for grain discharge)
 * 18-Zone Runoff Matrix : 18 Multi-Zone Wort Run-Off Manifolds arranged in 3 concentric annular rings:
 *                         - Ring 1 (Inner core, radius 0 to 2 m): 4 Collection Manifolds (Zones 1..4)
 *                         - Ring 2 (Mid annulus, radius 2 to 4 m): 6 Collection Manifolds (Zones 5..10)
 *                         - Ring 3 (Outer rim, radius 4 to 6 m): 8 Collection Manifolds (Zones 11..18)
 *                         Each manifold features dedicated Differential Pressure dp-Cells & Inline Turbidity Sensors
 * Flow Decoupling       : Dynamic Gravity Siphon / VFD Suction Pump Decoupling to Prevent Mash Bed Compaction
 * Sparging System       : Multi-Tier Rotary Water Sparging Spray Rings (Inner, Mid, Outer) with Mass Flow &
 *                         Dual-Valve Steam / Cold-Liquor Trim Temperature PID Cascade at 78.00 [deg C]
 * Grain Discharge Plow  : Automatic Spent Grain Dual-Blade Discharge Discharge Plow Sequence with Floor Chute Doors
 * Sensor Architecture   : 2oo3 Triple Modular Redundancy (TMR) across 8 primary process sensor triads:
 *   Triad 1: Tun False Bottom Differential Pressure Transmitters (PDT-LT101A, B, C) [mbar]
 *   Triad 2: Sparging Water Header Pt100 RTDs (TT-LT102A, B, C) [deg C]
 *   Triad 3: Main Wort Run-Off Volumetric / Mass Flowmeters (FT-LT103A, B, C) [hL/h]
 *   Triad 4: Main In-line Optical Turbidity Photometers (AT-LT104A, B, C) [EBC]
 *   Triad 5: Hydraulic Rake Height Magnetostrictive Transducers (ZT-LT105A, B, C) [mm]
 *   Triad 6: Rake Drive Rotational Speed Resolvers (ST-LT106A, B, C) [rpm]
 *   Triad 7: Hydraulic Rake Lifting Cylinder Pressure Transducers (PT-LT107A, B, C) [bar]
 *   Triad 8: Wort Extract Specific Gravity Densitometers (DT-LT108A, B, C) [deg Plato]
 * Advanced Modeling     : 8-State Discrete Cyber-Physical State-Space Luenberger Observer (8x8 matrices A, B, C, D, L)
 *                         combined with Kozeny-Carman porous bed permeability estimator tracking grain compaction:
 *                         dP_bed = (mu(T, Plato) * L_bed * v_sup) / K_perm, K_perm = (eps^3 * d_p^2)/(180*(1-eps)^2)
 * MPC Optimization      : Receding-Horizon Model Predictive Control (N = 8 stages, unrolled Projected Gradient Descent,
 *                         anti-compaction barrier functions, 18-zone radial balancing, actuator slew-rate limits)
 * Finite State Machine  : 17-State Deterministic Production PackML FSM (ISA-TR88.00.02) + 12 Lauter Sub-Phases
 * Safety System         : ISO 13849-1 Category 4 / PL e & IEC 62061 SIL 3 Dual-Channel Interlocks:
 *                         Vessel Manway Access, Zero-Speed, Vacuum / dP Anti-Collapse Trip, CIP Chemical Blinds
 * Alarm Framework       : ANSI/ISA-18.2 32-Point Multi-Tier Alarm Matrix (HH, H, L, LL) with deadband hysteresis
 * Diagnostics & SPC     : 32-Bit Bit-Packed SCADA Status Words & Rolling 50-Brew SPC Cpk Extraction Engine
 * Scan Execution        : 20.0 [ms] deterministic cycle execution (50 Hz brewhouse DCS PLC task)
 * ====================================================================================================================
 *)

VAR_INPUT
    (* === Section 1: Master Supervisory Brewhouse Commands & PackML Controls === *)
    bLauterExecuteSystem : BOOL; (* Master supervisory brewhouse lauter tun enable [boolean] *)
    bLauterStartBatchPB : BOOL; (* Operator pushbutton to initiate automated lautering batch [boolean] *)
    bLauterStopPB : BOOL; (* Operator normal cycle stop pushbutton [boolean] *)
    bLauterAbortPB : BOOL; (* Operator emergency cycle abort pushbutton [boolean] *)
    bLauterHoldPB : BOOL; (* Operator controlled process hold pushbutton [boolean] *)
    bLauterUnholdPB : BOOL; (* Operator resume from held state pushbutton [boolean] *)
    bLauterSuspendPB : BOOL; (* Upstream mash or downstream kettle suspend trigger [boolean] *)
    bLauterUnsuspendPB : BOOL; (* Downstream wort kettle ready unsuspend trigger [boolean] *)
    bLauterResetPB : BOOL; (* Operator reset from stopped/complete/aborted states [boolean] *)
    bLauterAlarmAckPB : BOOL; (* Operator ISA-18.2 alarm acknowledgement pushbutton [boolean] *)
    bLauterClearPB : BOOL; (* Operator safety & fault clear pushbutton after abort [boolean] *)
    bLauterCIPModeSelect : BOOL; (* Clean-In-Place caustic/acid spray mode selector [boolean] *)
    bSpentGrainPlowStartPB : BOOL; (* Operator/recipe trigger to initiate spent grain plowing [boolean] *)
    bMashTransferActive : BOOL; (* Mash tun transfer pump active feeding lauter tun [boolean] *)
    bMashTransferComplete : BOOL; (* Mash tun batch transfer complete signal [boolean] *)
    bWortKettleReadyPermissive : BOOL; (* Downstream wort kettle ready permissive [boolean] *)
    bSpentGrainSiloReadyPermissive : BOOL; (* Downstream spent grain silo & conveyor permissive [boolean] *)
    bCIPSupplyHeaderReady : BOOL; (* Brewhouse CIP supply header pressure permissive [boolean] *)
    rPLCScanCycleTimeMs : REAL := 20.0; (* Deterministic PLC scan cycle execution time [ms] *)

    (* === Section 2: Recipe Operating Targets & Process Thresholds === *)
    rRecipeGristMassKg : REAL := 22500.0; (* Total malt grist charge for current brew [kg] *)
    rRecipeMashInWaterHL : REAL := 720.0; (* Initial mash-in liquor volume transferred [hL] *)
    rRecipeUnderletTempDegC : REAL := 76.0; (* False bottom underlet pre-heat water target [deg C] *)
    rRecipeSpargeTempSP_DegC : REAL := 78.0; (* Target sparging water temperature setpoint [deg C] *)
    rRecipeTargetRunoffFlowHLH : REAL := 480.0; (* Nominal wort run-off volumetric flow setpoint [hL/h] *)
    rRecipeMaxDifferentialPressMbar : REAL := 135.0; (* Maximum allowable bed differential pressure [mbar] *)
    rRecipeVorlaufClearLimitEBC : REAL := 12.0; (* Optical turbidity threshold to switch Vorlauf to Kettle [EBC] *)
    rRecipeTargetFirstWortPlato : REAL := 18.5; (* Target first wort extract density [deg Plato] *)
    rRecipeLastRunningsCutoffPlato : REAL := 2.0; (* Final extract density cut-off threshold [deg Plato] *)
    rRecipeTotalSpargeVolumeHL : REAL := 850.0; (* Total sparging water recipe volume [hL] *)
    rMinRakeSafetyFloorMm : REAL := 15.0; (* Absolute hard minimum mechanical clearance above wedge wire [mm] *)
    rMaxRakeHeightMm : REAL := 650.0; (* Maximum upper rake lifting stroke [mm] *)
    rMaxAllowedBedDiffPressMbar : REAL := 180.0; (* Critical maximum bed dP before mandatory pump shutdown [mbar] *)
    rMaxRakeHydraulicPressBar : REAL := 160.0; (* Maximum allowable rake lift hydraulic cylinder pressure [bar] *)
    rRakeNominalProfileSpeedRpm : REAL := 1.8; (* Nominal rake forward rotational cutting speed [rpm] *)
    rRakeHighCompactionSpeedRpm : REAL := 3.2; (* Elevated grain fluffing cutting speed during high dP [rpm] *)
    rRakeDischargePlowSpeedRpm : REAL := 0.8; (* Low-speed reverse spent grain discharge plow rotation [rpm] *)

    (* === Section 3: 2oo3 Triple Modular Redundant (TMR) Process Sensor Triads === *)
    (* Triad 1: Tun False Bottom Differential Pressure Transmitters [mbar] *)
    rDiffPress_Transmitter_A : REAL; (* PDT-LT101A False bottom differential pressure channel A [mbar] *)
    rDiffPress_Transmitter_B : REAL; (* PDT-LT101B False bottom differential pressure channel B [mbar] *)
    rDiffPress_Transmitter_C : REAL; (* PDT-LT101C False bottom differential pressure channel C [mbar] *)
    bDiffPress_Transmitter_A_Valid : BOOL := TRUE; (* PDT-LT101A sensor health status [boolean] *)
    bDiffPress_Transmitter_B_Valid : BOOL := TRUE; (* PDT-LT101B sensor health status [boolean] *)
    bDiffPress_Transmitter_C_Valid : BOOL := TRUE; (* PDT-LT101C sensor health status [boolean] *)

    (* Triad 2: Sparging Water Header Pt100 RTDs [deg C] *)
    rSpargeTemp_Sensor_A : REAL; (* TT-LT102A Sparging water temperature channel A [deg C] *)
    rSpargeTemp_Sensor_B : REAL; (* TT-LT102B Sparging water temperature channel B [deg C] *)
    rSpargeTemp_Sensor_C : REAL; (* TT-LT102C Sparging water temperature channel C [deg C] *)
    bSpargeTemp_Sensor_A_Valid : BOOL := TRUE; (* TT-LT102A sensor health status [boolean] *)
    bSpargeTemp_Sensor_B_Valid : BOOL := TRUE; (* TT-LT102B sensor health status [boolean] *)
    bSpargeTemp_Sensor_C_Valid : BOOL := TRUE; (* TT-LT102C sensor health status [boolean] *)

    (* Triad 3: Main Wort Run-Off Volumetric / Mass Flowmeters [hL/h] *)
    rRunoffFlow_Sensor_A : REAL; (* FT-LT103A Main wort run-off flowmeter channel A [hL/h] *)
    rRunoffFlow_Sensor_B : REAL; (* FT-LT103B Main wort run-off flowmeter channel B [hL/h] *)
    rRunoffFlow_Sensor_C : REAL; (* FT-LT103C Main wort run-off flowmeter channel C [hL/h] *)
    bRunoffFlow_Sensor_A_Valid : BOOL := TRUE; (* FT-LT103A sensor health status [boolean] *)
    bRunoffFlow_Sensor_B_Valid : BOOL := TRUE; (* FT-LT103B sensor health status [boolean] *)
    bRunoffFlow_Sensor_C_Valid : BOOL := TRUE; (* FT-LT103C sensor health status [boolean] *)

    (* Triad 4: Main In-line Optical Turbidity Photometers [EBC] *)
    rTurbidity_Sensor_A : REAL; (* AT-LT104A Inline wort optical turbidity photometer A [EBC] *)
    rTurbidity_Sensor_B : REAL; (* AT-LT104B Inline wort optical turbidity photometer B [EBC] *)
    rTurbidity_Sensor_C : REAL; (* AT-LT104C Inline wort optical turbidity photometer C [EBC] *)
    bTurbidity_Sensor_A_Valid : BOOL := TRUE; (* AT-LT104A sensor health status [boolean] *)
    bTurbidity_Sensor_B_Valid : BOOL := TRUE; (* AT-LT104B sensor health status [boolean] *)
    bTurbidity_Sensor_C_Valid : BOOL := TRUE; (* AT-LT104C sensor health status [boolean] *)

    (* Triad 5: Hydraulic Rake Height Magnetostrictive Transducers [mm] *)
    rRakeHeight_Sensor_A : REAL; (* ZT-LT105A Rake height vertical stroke transducer A [mm] *)
    rRakeHeight_Sensor_B : REAL; (* ZT-LT105B Rake height vertical stroke transducer B [mm] *)
    rRakeHeight_Sensor_C : REAL; (* ZT-LT105C Rake height vertical stroke transducer C [mm] *)
    bRakeHeight_Sensor_A_Valid : BOOL := TRUE; (* ZT-LT105A sensor health status [boolean] *)
    bRakeHeight_Sensor_B_Valid : BOOL := TRUE; (* ZT-LT105B sensor health status [boolean] *)
    bRakeHeight_Sensor_C_Valid : BOOL := TRUE; (* ZT-LT105C sensor health status [boolean] *)

    (* Triad 6: Rake Drive Rotational Speed Resolvers [rpm] *)
    rRakeSpeed_Sensor_A : REAL; (* ST-LT106A Rake planetary drive speed resolver A [rpm] *)
    rRakeSpeed_Sensor_B : REAL; (* ST-LT106B Rake planetary drive speed resolver B [rpm] *)
    rRakeSpeed_Sensor_C : REAL; (* ST-LT106C Rake planetary drive speed resolver C [rpm] *)
    bRakeSpeed_Sensor_A_Valid : BOOL := TRUE; (* ST-LT106A sensor health status [boolean] *)
    bRakeSpeed_Sensor_B_Valid : BOOL := TRUE; (* ST-LT106B sensor health status [boolean] *)
    bRakeSpeed_Sensor_C_Valid : BOOL := TRUE; (* ST-LT106C sensor health status [boolean] *)

    (* Triad 7: Hydraulic Rake Lifting Cylinder Pressure Transducers [bar] *)
    rHydraulicPress_Sensor_A : REAL; (* PT-LT107A Hydraulic lift cylinder pressure A [bar] *)
    rHydraulicPress_Sensor_B : REAL; (* PT-LT107B Hydraulic lift cylinder pressure B [bar] *)
    rHydraulicPress_Sensor_C : REAL; (* PT-LT107C Hydraulic lift cylinder pressure C [bar] *)
    bHydraulicPress_Sensor_A_Valid : BOOL := TRUE; (* PT-LT107A sensor health status [boolean] *)
    bHydraulicPress_Sensor_B_Valid : BOOL := TRUE; (* PT-LT107B sensor health status [boolean] *)
    bHydraulicPress_Sensor_C_Valid : BOOL := TRUE; (* PT-LT107C sensor health status [boolean] *)

    (* Triad 8: Wort Extract Specific Gravity Densitometers [deg Plato] *)
    rWortExtract_Sensor_A : REAL; (* DT-LT108A In-line wort Coriolis densitometer A [deg Plato] *)
    rWortExtract_Sensor_B : REAL; (* DT-LT108B In-line wort Coriolis densitometer B [deg Plato] *)
    rWortExtract_Sensor_C : REAL; (* DT-LT108C In-line wort Coriolis densitometer C [deg Plato] *)
    bWortExtract_Sensor_A_Valid : BOOL := TRUE; (* DT-LT108A sensor health status [boolean] *)
    bWortExtract_Sensor_B_Valid : BOOL := TRUE; (* DT-LT108B sensor health status [boolean] *)
    bWortExtract_Sensor_C_Valid : BOOL := TRUE; (* DT-LT108C sensor health status [boolean] *)

    (* === Section 4: 18 Multi-Zone Wort Runoff Manifolds Process Inputs === *)
    (* Ring 1: Inner Core Collection Ring (Radius 0 to 2 m) — Zones 1 to 4 *)
    rZoneDiffPress_Mbar_1 : REAL; (* PDT-Z01 Ring 1 Zone 1 differential pressure [mbar] *)
    rZoneTurbidity_EBC_1 : REAL; (* AT-Z01 Ring 1 Zone 1 wort optical turbidity [EBC] *)
    rZoneFlow_HLH_1 : REAL; (* FT-Z01 Ring 1 Zone 1 wort run-off volumetric flow [hL/h] *)
    rZoneDiffPress_Mbar_2 : REAL; (* PDT-Z02 Ring 1 Zone 2 differential pressure [mbar] *)
    rZoneTurbidity_EBC_2 : REAL; (* AT-Z02 Ring 1 Zone 2 wort optical turbidity [EBC] *)
    rZoneFlow_HLH_2 : REAL; (* FT-Z02 Ring 1 Zone 2 wort run-off volumetric flow [hL/h] *)
    rZoneDiffPress_Mbar_3 : REAL; (* PDT-Z03 Ring 1 Zone 3 differential pressure [mbar] *)
    rZoneTurbidity_EBC_3 : REAL; (* AT-Z03 Ring 1 Zone 3 wort optical turbidity [EBC] *)
    rZoneFlow_HLH_3 : REAL; (* FT-Z03 Ring 1 Zone 3 wort run-off volumetric flow [hL/h] *)
    rZoneDiffPress_Mbar_4 : REAL; (* PDT-Z04 Ring 1 Zone 4 differential pressure [mbar] *)
    rZoneTurbidity_EBC_4 : REAL; (* AT-Z04 Ring 1 Zone 4 wort optical turbidity [EBC] *)
    rZoneFlow_HLH_4 : REAL; (* FT-Z04 Ring 1 Zone 4 wort run-off volumetric flow [hL/h] *)

    (* Ring 2: Mid Annulus Collection Ring (Radius 2 to 4 m) — Zones 5 to 10 *)
    rZoneDiffPress_Mbar_5 : REAL; (* PDT-Z05 Ring 2 Zone 5 differential pressure [mbar] *)
    rZoneTurbidity_EBC_5 : REAL; (* AT-Z05 Ring 2 Zone 5 wort optical turbidity [EBC] *)
    rZoneFlow_HLH_5 : REAL; (* FT-Z05 Ring 2 Zone 5 wort run-off volumetric flow [hL/h] *)
    rZoneDiffPress_Mbar_6 : REAL; (* PDT-Z06 Ring 2 Zone 6 differential pressure [mbar] *)
    rZoneTurbidity_EBC_6 : REAL; (* AT-Z06 Ring 2 Zone 6 wort optical turbidity [EBC] *)
    rZoneFlow_HLH_6 : REAL; (* FT-Z06 Ring 2 Zone 6 wort run-off volumetric flow [hL/h] *)
    rZoneDiffPress_Mbar_7 : REAL; (* PDT-Z07 Ring 2 Zone 7 differential pressure [mbar] *)
    rZoneTurbidity_EBC_7 : REAL; (* AT-Z07 Ring 2 Zone 7 wort optical turbidity [EBC] *)
    rZoneFlow_HLH_7 : REAL; (* FT-Z07 Ring 2 Zone 7 wort run-off volumetric flow [hL/h] *)
    rZoneDiffPress_Mbar_8 : REAL; (* PDT-Z08 Ring 2 Zone 8 differential pressure [mbar] *)
    rZoneTurbidity_EBC_8 : REAL; (* AT-Z08 Ring 2 Zone 8 wort optical turbidity [EBC] *)
    rZoneFlow_HLH_8 : REAL; (* FT-Z08 Ring 2 Zone 8 wort run-off volumetric flow [hL/h] *)
    rZoneDiffPress_Mbar_9 : REAL; (* PDT-Z09 Ring 2 Zone 9 differential pressure [mbar] *)
    rZoneTurbidity_EBC_9 : REAL; (* AT-Z09 Ring 2 Zone 9 wort optical turbidity [EBC] *)
    rZoneFlow_HLH_9 : REAL; (* FT-Z09 Ring 2 Zone 9 wort run-off volumetric flow [hL/h] *)
    rZoneDiffPress_Mbar_10 : REAL; (* PDT-Z10 Ring 2 Zone 10 differential pressure [mbar] *)
    rZoneTurbidity_EBC_10 : REAL; (* AT-Z10 Ring 2 Zone 10 wort optical turbidity [EBC] *)
    rZoneFlow_HLH_10 : REAL; (* FT-Z10 Ring 2 Zone 10 wort run-off volumetric flow [hL/h] *)

    (* Ring 3: Outer Perimeter Collection Ring (Radius 4 to 6 m) — Zones 11 to 18 *)
    rZoneDiffPress_Mbar_11 : REAL; (* PDT-Z11 Ring 3 Zone 11 differential pressure [mbar] *)
    rZoneTurbidity_EBC_11 : REAL; (* AT-Z11 Ring 3 Zone 11 wort optical turbidity [EBC] *)
    rZoneFlow_HLH_11 : REAL; (* FT-Z11 Ring 3 Zone 11 wort run-off volumetric flow [hL/h] *)
    rZoneDiffPress_Mbar_12 : REAL; (* PDT-Z12 Ring 3 Zone 12 differential pressure [mbar] *)
    rZoneTurbidity_EBC_12 : REAL; (* AT-Z12 Ring 3 Zone 12 wort optical turbidity [EBC] *)
    rZoneFlow_HLH_12 : REAL; (* FT-Z12 Ring 3 Zone 12 wort run-off volumetric flow [hL/h] *)
    rZoneDiffPress_Mbar_13 : REAL; (* PDT-Z13 Ring 3 Zone 13 differential pressure [mbar] *)
    rZoneTurbidity_EBC_13 : REAL; (* AT-Z13 Ring 3 Zone 13 wort optical turbidity [EBC] *)
    rZoneFlow_HLH_13 : REAL; (* FT-Z13 Ring 3 Zone 13 wort run-off volumetric flow [hL/h] *)
    rZoneDiffPress_Mbar_14 : REAL; (* PDT-Z14 Ring 3 Zone 14 differential pressure [mbar] *)
    rZoneTurbidity_EBC_14 : REAL; (* AT-Z14 Ring 3 Zone 14 wort optical turbidity [EBC] *)
    rZoneFlow_HLH_14 : REAL; (* FT-Z14 Ring 3 Zone 14 wort run-off volumetric flow [hL/h] *)
    rZoneDiffPress_Mbar_15 : REAL; (* PDT-Z15 Ring 3 Zone 15 differential pressure [mbar] *)
    rZoneTurbidity_EBC_15 : REAL; (* AT-Z15 Ring 3 Zone 15 wort optical turbidity [EBC] *)
    rZoneFlow_HLH_15 : REAL; (* FT-Z15 Ring 3 Zone 15 wort run-off volumetric flow [hL/h] *)
    rZoneDiffPress_Mbar_16 : REAL; (* PDT-Z16 Ring 3 Zone 16 differential pressure [mbar] *)
    rZoneTurbidity_EBC_16 : REAL; (* AT-Z16 Ring 3 Zone 16 wort optical turbidity [EBC] *)
    rZoneFlow_HLH_16 : REAL; (* FT-Z16 Ring 3 Zone 16 wort run-off volumetric flow [hL/h] *)
    rZoneDiffPress_Mbar_17 : REAL; (* PDT-Z17 Ring 3 Zone 17 differential pressure [mbar] *)
    rZoneTurbidity_EBC_17 : REAL; (* AT-Z17 Ring 3 Zone 17 wort optical turbidity [EBC] *)
    rZoneFlow_HLH_17 : REAL; (* FT-Z17 Ring 3 Zone 17 wort run-off volumetric flow [hL/h] *)
    rZoneDiffPress_Mbar_18 : REAL; (* PDT-Z18 Ring 3 Zone 18 differential pressure [mbar] *)
    rZoneTurbidity_EBC_18 : REAL; (* AT-Z18 Ring 3 Zone 18 wort optical turbidity [EBC] *)
    rZoneFlow_HLH_18 : REAL; (* FT-Z18 Ring 3 Zone 18 wort run-off volumetric flow [hL/h] *)

    (* === Section 5: Auxiliary Brewhouse Process Instrumentation === *)
    rTunLevel_Mm : REAL; (* LT-LT111 Hydrostatic liquid level above false bottom [mm] *)
    rTunBedTemp_DegC : REAL; (* TE-LT112 Grain bed core thermistor temperature [deg C] *)
    rSpargeHeaderFlow_M3H : REAL; (* FT-LT113 Sparging liquor header Coriolis mass flowmeter [m3/h] *)
    rSpargeSupplyPressure_Bar : REAL; (* PT-LT114 Sparging liquor header supply pressure [bar] *)
    rGrantSiphonLevel_Mm : REAL; (* LT-LT115 Gravity grant receiver buffer tank level [mm] *)
    rGrantSuctionPressure_Bar : REAL; (* PT-LT116 Wort run-off pump suction pressure [bar] *)
    rRakeDriveTorque_Nm : REAL; (* MT-LT117 Rake planetary gearbox drive torque feedback [Nm] *)
    rHydraulicHPU_OilTemp_DegC : REAL; (* TT-HPU101 Hydraulic power unit oil temperature [deg C] *)
    rHydraulicHPU_OilPressure_Bar : REAL; (* PT-HPU102 Hydraulic power unit main pump pressure [bar] *)

    (* === Section 6: ISO 13849-1 Cat 4 PL e Dual-Channel Safety Inputs === *)
    bSafetyManwayCover_ChA : BOOL; (* Vessel manway hatch dual-channel safety switch Ch A [boolean] *)
    bSafetyManwayCover_ChB : BOOL; (* Vessel manway hatch dual-channel safety switch Ch B [boolean] *)
    bSafetyEStop_ChA : BOOL; (* Local emergency stop pushbutton contact Ch A [boolean] *)
    bSafetyEStop_ChB : BOOL; (* Local emergency stop pushbutton contact Ch B [boolean] *)
    bSafetyRakeZeroSpeed_ChA : BOOL; (* Safe zero speed monitor relay Ch A [boolean] *)
    bSafetyRakeZeroSpeed_ChB : BOOL; (* Safe zero speed monitor relay Ch B [boolean] *)
    bSafetyCIPIsolation_ChA : BOOL; (* CIP chemical pipe isolation swing elbow switch Ch A [boolean] *)
    bSafetyCIPIsolation_ChB : BOOL; (* CIP chemical pipe isolation swing elbow switch Ch B [boolean] *)
    bSafetyPlowGateInterlock_ChA : BOOL; (* Spent grain discharge door 1 safety switch Ch A [boolean] *)
    bSafetyPlowGateInterlock_ChB : BOOL; (* Spent grain discharge door 1 safety switch Ch B [boolean] *)
    bSafetyHydraulicDump_ChA : BOOL; (* Rake cylinder safety lowering dump valve feedback Ch A [boolean] *)
    bSafetyHydraulicDump_ChB : BOOL; (* Rake cylinder safety lowering dump valve feedback Ch B [boolean] *)
END_VAR

VAR_OUTPUT
    (* === Master Status & Operational Sequencing Outputs === *)
    bLauterTunReady : BOOL; (* System ready for batch execution [boolean] *)
    bLauterTunRunning : BOOL; (* Lauter tun cycle actively executing [boolean] *)
    bLauterTunComplete : BOOL; (* Lautering and spent grain discharge completed [boolean] *)
    bLauterTunAborted : BOOL; (* Lauter tun in emergency aborted state [boolean] *)
    bLauterTunHeld : BOOL; (* Lauter tun currently paused in hold state [boolean] *)
    iPackMLState : INT; (* Current ISA-TR88.00.02 PackML state integer (0..17) [enum] *)
    iLauterSubPhase : INT; (* Current lauter process sub-phase (1..12) [enum] *)
    sPackMLStateName : STRING[32]; (* Textual representation of active PackML state [string] *)
    sLauterSubPhaseName : STRING[48]; (* Textual representation of active lautering sub-phase [string] *)

    (* === Main Wort Run-Off & Decoupling Actuation Outputs === *)
    rWortRunoffPumpVFD_Pct : REAL; (* Main wort run-off suction pump VFD speed command [%] *)
    rMasterRunoffThrottlingValve_Pct : REAL; (* Master wort run-off throttling valve command [%] *)
    bGravitySiphonDecoupleActive : BOOL; (* Gravity runoff siphon decoupling valve active [boolean] *)
    bVorlaufRecircValveCmd : BOOL; (* Vorlauf recirculation loop solenoid valve command [boolean] *)
    bKettleTransferValveCmd : BOOL; (* Brew kettle wort transfer solenoid valve command [boolean] *)
    bWortUnderletPrefillValveCmd : BOOL; (* False bottom underlet pre-heat water liquor valve [boolean] *)

    (* === 18-Zone Wort Manifold Throttling Valve Actuator Outputs === *)
    rZoneThrottlingValve_Pct_1 : REAL; (* HCV-Z01 Zone 1 proportional throttling valve command [%] *)
    bZoneIsolatedFlag_1 : BOOL; (* Zone 1 isolated due to severe haze or local compaction [boolean] *)
    rZoneThrottlingValve_Pct_2 : REAL; (* HCV-Z02 Zone 2 proportional throttling valve command [%] *)
    bZoneIsolatedFlag_2 : BOOL; (* Zone 2 isolated due to severe haze or local compaction [boolean] *)
    rZoneThrottlingValve_Pct_3 : REAL; (* HCV-Z03 Zone 3 proportional throttling valve command [%] *)
    bZoneIsolatedFlag_3 : BOOL; (* Zone 3 isolated due to severe haze or local compaction [boolean] *)
    rZoneThrottlingValve_Pct_4 : REAL; (* HCV-Z04 Zone 4 proportional throttling valve command [%] *)
    bZoneIsolatedFlag_4 : BOOL; (* Zone 4 isolated due to severe haze or local compaction [boolean] *)
    rZoneThrottlingValve_Pct_5 : REAL; (* HCV-Z05 Zone 5 proportional throttling valve command [%] *)
    bZoneIsolatedFlag_5 : BOOL; (* Zone 5 isolated due to severe haze or local compaction [boolean] *)
    rZoneThrottlingValve_Pct_6 : REAL; (* HCV-Z06 Zone 6 proportional throttling valve command [%] *)
    bZoneIsolatedFlag_6 : BOOL; (* Zone 6 isolated due to severe haze or local compaction [boolean] *)
    rZoneThrottlingValve_Pct_7 : REAL; (* HCV-Z07 Zone 7 proportional throttling valve command [%] *)
    bZoneIsolatedFlag_7 : BOOL; (* Zone 7 isolated due to severe haze or local compaction [boolean] *)
    rZoneThrottlingValve_Pct_8 : REAL; (* HCV-Z08 Zone 8 proportional throttling valve command [%] *)
    bZoneIsolatedFlag_8 : BOOL; (* Zone 8 isolated due to severe haze or local compaction [boolean] *)
    rZoneThrottlingValve_Pct_9 : REAL; (* HCV-Z09 Zone 9 proportional throttling valve command [%] *)
    bZoneIsolatedFlag_9 : BOOL; (* Zone 9 isolated due to severe haze or local compaction [boolean] *)
    rZoneThrottlingValve_Pct_10 : REAL; (* HCV-Z10 Zone 10 proportional throttling valve command [%] *)
    bZoneIsolatedFlag_10 : BOOL; (* Zone 10 isolated due to severe haze or local compaction [boolean] *)
    rZoneThrottlingValve_Pct_11 : REAL; (* HCV-Z11 Zone 11 proportional throttling valve command [%] *)
    bZoneIsolatedFlag_11 : BOOL; (* Zone 11 isolated due to severe haze or local compaction [boolean] *)
    rZoneThrottlingValve_Pct_12 : REAL; (* HCV-Z12 Zone 12 proportional throttling valve command [%] *)
    bZoneIsolatedFlag_12 : BOOL; (* Zone 12 isolated due to severe haze or local compaction [boolean] *)
    rZoneThrottlingValve_Pct_13 : REAL; (* HCV-Z13 Zone 13 proportional throttling valve command [%] *)
    bZoneIsolatedFlag_13 : BOOL; (* Zone 13 isolated due to severe haze or local compaction [boolean] *)
    rZoneThrottlingValve_Pct_14 : REAL; (* HCV-Z14 Zone 14 proportional throttling valve command [%] *)
    bZoneIsolatedFlag_14 : BOOL; (* Zone 14 isolated due to severe haze or local compaction [boolean] *)
    rZoneThrottlingValve_Pct_15 : REAL; (* HCV-Z15 Zone 15 proportional throttling valve command [%] *)
    bZoneIsolatedFlag_15 : BOOL; (* Zone 15 isolated due to severe haze or local compaction [boolean] *)
    rZoneThrottlingValve_Pct_16 : REAL; (* HCV-Z16 Zone 16 proportional throttling valve command [%] *)
    bZoneIsolatedFlag_16 : BOOL; (* Zone 16 isolated due to severe haze or local compaction [boolean] *)
    rZoneThrottlingValve_Pct_17 : REAL; (* HCV-Z17 Zone 17 proportional throttling valve command [%] *)
    bZoneIsolatedFlag_17 : BOOL; (* Zone 17 isolated due to severe haze or local compaction [boolean] *)
    rZoneThrottlingValve_Pct_18 : REAL; (* HCV-Z18 Zone 18 proportional throttling valve command [%] *)
    bZoneIsolatedFlag_18 : BOOL; (* Zone 18 isolated due to severe haze or local compaction [boolean] *)

    (* === 6-Arm Dynamic Hydraulic Rake Machine Actuator Outputs === *)
    rHydraulicRakeLiftServo_Pct : REAL; (* Hydraulic proportional valve lifting velocity command [%] *)
    rRakeDriveSpeedSP_Rpm : REAL; (* Rake variable-speed planetary drive speed setpoint [rpm] *)
    bRakeDriveForwardRunCmd : BOOL; (* Rake planetary drive forward rotation run command [boolean] *)
    bRakeDriveReverseRotationCmd : BOOL; (* Rake planetary drive reverse rotation (plow mode) [boolean] *)
    bRakeGrainFluffingProfileActive : BOOL; (* Dynamic profile cutting and grain fluffing cycle active [boolean] *)
    rRakeCurrentHeight_Mm : REAL; (* Current filtered rake blade height above false bottom [mm] *)
    rRakePenetrationDepth_Mm : REAL; (* Calculated rake knife penetration into mash bed [mm] *)

    (* === Multi-Tier Rotary Water Sparging Spray Rings Outputs === *)
    rSpargeWaterFlowSP_M3H : REAL; (* Sparging water mass flow modulating valve setpoint [m3/h] *)
    rSpargeSteamValve_Pct : REAL; (* Sparging water heating steam modulating valve [%] *)
    rSpargeColdTrimValve_Pct : REAL; (* Sparging cold water trim balancing valve [%] *)
    bSpargeSprayRing1_InnerCmd : BOOL; (* Sparge spray ring 1 inner manifold valve command [boolean] *)
    bSpargeSprayRing2_MidCmd : BOOL; (* Sparge spray ring 2 middle manifold valve command [boolean] *)
    bSpargeSprayRing3_OuterCmd : BOOL; (* Sparge spray ring 3 outer manifold valve command [boolean] *)

    (* === Spent Grain Discharge Dual-Blade Plow System Outputs === *)
    bSpentGrainPlowDoor1_Cmd : BOOL; (* Spent grain discharge chute 1 door actuator command [boolean] *)
    bSpentGrainPlowDoor2_Cmd : BOOL; (* Spent grain discharge chute 2 door actuator command [boolean] *)
    bSpentGrainSiloConveyorPermissive : BOOL; (* Permissive handshake to spent grain silo blower [boolean] *)
    bPlowSequenceActive : BOOL; (* Spent grain dual-blade plow sequence active [boolean] *)
    rDischargedGrainWeightEst_Kg : REAL; (* Estimated cumulative discharged spent grain weight [kg] *)

    (* === CIP Sanitization Outputs === *)
    bCIPSupplyValveCmd : BOOL; (* Vessel CIP supply cleaning solution valve command [boolean] *)
    bCIPUnderletFlushValveCmd : BOOL; (* False bottom underlet high-pressure flush valve [boolean] *)
    bCIPRotarySprayHeadCmd : BOOL; (* CIP top rotating jet spray ball supply valve command [boolean] *)

    (* === Voted Process Values (2oo3 TMR Architecture) === *)
    rVotedDiffPress_Mbar : REAL; (* 2oo3 TMR voted bed differential pressure [mbar] *)
    rVotedSpargeTemp_DegC : REAL; (* 2oo3 TMR voted sparging water temperature [deg C] *)
    rVotedRunoffFlow_HLH : REAL; (* 2oo3 TMR voted wort run-off volumetric flow [hL/h] *)
    rVotedTurbidity_EBC : REAL; (* 2oo3 TMR voted inline wort optical turbidity [EBC] *)
    rVotedRakeHeight_Mm : REAL; (* 2oo3 TMR voted rake height above wedge wire [mm] *)
    rVotedRakeSpeed_Rpm : REAL; (* 2oo3 TMR voted rake rotary planetary speed [rpm] *)
    rVotedHydraulicPress_Bar : REAL; (* 2oo3 TMR voted hydraulic lifting cylinder pressure [bar] *)
    rVotedWortExtract_Plato : REAL; (* 2oo3 TMR voted wort extract concentration [deg Plato] *)

    (* === Cyber-Physical Process Metrics & Performance Indices === *)
    rAccumulatedRunoffVolume_HL : REAL; (* Total accumulated wort runoff volume to kettle [hL] *)
    rAccumulatedSpargeVolume_HL : REAL; (* Total accumulated sparge water delivered [hL] *)
    rBedFiltrationPermeability_K : REAL; (* Darcy-Kozeny-Carman estimated bed permeability [10^-11 m2] *)
    rSpecificFiltrationResistance_Alpha : REAL; (* Specific cake filtration resistance alpha [m/kg] *)
    rCalculatedExtractRecovery_Pct : REAL; (* Overall brewhouse malt extract recovery efficiency [%] *)
    rLauteringDurationMinutes : REAL; (* Elapsed lautering cycle runtime [min] *)

    (* === Alarm & Telemetry Status Registers === *)
    dwAlarmWord1 : DWORD; (* ISA-18.2 active alarm word 1 (Alarms 1..16) [bitfield] *)
    dwAlarmWord2 : DWORD; (* ISA-18.2 active alarm word 2 (Alarms 17..32) [bitfield] *)
    dwAlarmAckWord1 : DWORD; (* ISA-18.2 acknowledged alarm word 1 [bitfield] *)
    dwAlarmAckWord2 : DWORD; (* ISA-18.2 acknowledged alarm word 2 [bitfield] *)
    dwTelemetryWord1 : DWORD; (* Diagnostic telemetry status register 1 [bitfield] *)
    dwTelemetryWord2 : DWORD; (* Diagnostic telemetry status register 2 [bitfield] *)
    dwTelemetryWord3 : DWORD; (* Diagnostic telemetry status register 3 [bitfield] *)
    dwTelemetryWord4 : DWORD; (* Diagnostic telemetry status register 4 [bitfield] *)
    bSafetySystemHealthy : BOOL; (* ISO 13849-1 Cat 4 PL e dual-channel safety system healthy [boolean] *)
    bEmergencyStopTripped : BOOL; (* Dual-channel emergency stop circuit tripped [boolean] *)
END_VAR

VAR
    (* ================================================================================================================ *)
    (* INTERNAL CONTROLLER VARIABLES, OBSERVER MATRICES, MPC STRUCTURES & ALARM TIMERS                                 *)
    (* ================================================================================================================ *)

    (* --- Sub-Phase Tracking and Transition Flags --- *)
    iLauterSubPhasePrevious : INT := 0;
    tLauterSubPhaseDwellTimeMs : REAL := 0.0;
    bLauterSubPhaseJustEntered : BOOL := FALSE;
    tOverallLauteringTimerMs : REAL := 0.0;
    tRestTimerMs : REAL := 0.0;
    tFluffingCycleTimerMs : REAL := 0.0;
    bFluffingReverseToggle : BOOL := FALSE;
    tPlowSequenceTimerMs : REAL := 0.0;
    iPlowStep : INT := 0;

    (* --- 2oo3 TMR Voting Internal Storage & Discrepancy Timers --- *)
    (* Triad 1: DiffPress *)
    rTMR_DiffPress_Dev_AB : REAL := 0.0;
    rTMR_DiffPress_Dev_BC : REAL := 0.0;
    rTMR_DiffPress_Dev_CA : REAL := 0.0;
    tTMR_DiffPress_DiscTimer_AB_Ms : REAL := 0.0;
    tTMR_DiffPress_DiscTimer_BC_Ms : REAL := 0.0;
    tTMR_DiffPress_DiscTimer_CA_Ms : REAL := 0.0;
    bTMR_DiffPress_Discrepancy_AB : BOOL := FALSE;
    bTMR_DiffPress_Discrepancy_BC : BOOL := FALSE;
    bTMR_DiffPress_Discrepancy_CA : BOOL := FALSE;
    iTMR_DiffPress_HealthStatus : INT := 3; (* 3=All Healthy, 2=Degraded 2oo2, 1=Single, 0=All Failed *)
    rTMR_DiffPress_CalDrift_A : REAL := 0.0;
    rTMR_DiffPress_CalDrift_B : REAL := 0.0;
    rTMR_DiffPress_CalDrift_C : REAL := 0.0;
    (* Triad 2: SpargeTemp *)
    rTMR_SpargeTemp_Dev_AB : REAL := 0.0;
    rTMR_SpargeTemp_Dev_BC : REAL := 0.0;
    rTMR_SpargeTemp_Dev_CA : REAL := 0.0;
    tTMR_SpargeTemp_DiscTimer_AB_Ms : REAL := 0.0;
    tTMR_SpargeTemp_DiscTimer_BC_Ms : REAL := 0.0;
    tTMR_SpargeTemp_DiscTimer_CA_Ms : REAL := 0.0;
    bTMR_SpargeTemp_Discrepancy_AB : BOOL := FALSE;
    bTMR_SpargeTemp_Discrepancy_BC : BOOL := FALSE;
    bTMR_SpargeTemp_Discrepancy_CA : BOOL := FALSE;
    iTMR_SpargeTemp_HealthStatus : INT := 3; (* 3=All Healthy, 2=Degraded 2oo2, 1=Single, 0=All Failed *)
    rTMR_SpargeTemp_CalDrift_A : REAL := 0.0;
    rTMR_SpargeTemp_CalDrift_B : REAL := 0.0;
    rTMR_SpargeTemp_CalDrift_C : REAL := 0.0;
    (* Triad 3: RunoffFlow *)
    rTMR_RunoffFlow_Dev_AB : REAL := 0.0;
    rTMR_RunoffFlow_Dev_BC : REAL := 0.0;
    rTMR_RunoffFlow_Dev_CA : REAL := 0.0;
    tTMR_RunoffFlow_DiscTimer_AB_Ms : REAL := 0.0;
    tTMR_RunoffFlow_DiscTimer_BC_Ms : REAL := 0.0;
    tTMR_RunoffFlow_DiscTimer_CA_Ms : REAL := 0.0;
    bTMR_RunoffFlow_Discrepancy_AB : BOOL := FALSE;
    bTMR_RunoffFlow_Discrepancy_BC : BOOL := FALSE;
    bTMR_RunoffFlow_Discrepancy_CA : BOOL := FALSE;
    iTMR_RunoffFlow_HealthStatus : INT := 3; (* 3=All Healthy, 2=Degraded 2oo2, 1=Single, 0=All Failed *)
    rTMR_RunoffFlow_CalDrift_A : REAL := 0.0;
    rTMR_RunoffFlow_CalDrift_B : REAL := 0.0;
    rTMR_RunoffFlow_CalDrift_C : REAL := 0.0;
    (* Triad 4: Turbidity *)
    rTMR_Turbidity_Dev_AB : REAL := 0.0;
    rTMR_Turbidity_Dev_BC : REAL := 0.0;
    rTMR_Turbidity_Dev_CA : REAL := 0.0;
    tTMR_Turbidity_DiscTimer_AB_Ms : REAL := 0.0;
    tTMR_Turbidity_DiscTimer_BC_Ms : REAL := 0.0;
    tTMR_Turbidity_DiscTimer_CA_Ms : REAL := 0.0;
    bTMR_Turbidity_Discrepancy_AB : BOOL := FALSE;
    bTMR_Turbidity_Discrepancy_BC : BOOL := FALSE;
    bTMR_Turbidity_Discrepancy_CA : BOOL := FALSE;
    iTMR_Turbidity_HealthStatus : INT := 3; (* 3=All Healthy, 2=Degraded 2oo2, 1=Single, 0=All Failed *)
    rTMR_Turbidity_CalDrift_A : REAL := 0.0;
    rTMR_Turbidity_CalDrift_B : REAL := 0.0;
    rTMR_Turbidity_CalDrift_C : REAL := 0.0;
    (* Triad 5: RakeHeight *)
    rTMR_RakeHeight_Dev_AB : REAL := 0.0;
    rTMR_RakeHeight_Dev_BC : REAL := 0.0;
    rTMR_RakeHeight_Dev_CA : REAL := 0.0;
    tTMR_RakeHeight_DiscTimer_AB_Ms : REAL := 0.0;
    tTMR_RakeHeight_DiscTimer_BC_Ms : REAL := 0.0;
    tTMR_RakeHeight_DiscTimer_CA_Ms : REAL := 0.0;
    bTMR_RakeHeight_Discrepancy_AB : BOOL := FALSE;
    bTMR_RakeHeight_Discrepancy_BC : BOOL := FALSE;
    bTMR_RakeHeight_Discrepancy_CA : BOOL := FALSE;
    iTMR_RakeHeight_HealthStatus : INT := 3; (* 3=All Healthy, 2=Degraded 2oo2, 1=Single, 0=All Failed *)
    rTMR_RakeHeight_CalDrift_A : REAL := 0.0;
    rTMR_RakeHeight_CalDrift_B : REAL := 0.0;
    rTMR_RakeHeight_CalDrift_C : REAL := 0.0;
    (* Triad 6: RakeSpeed *)
    rTMR_RakeSpeed_Dev_AB : REAL := 0.0;
    rTMR_RakeSpeed_Dev_BC : REAL := 0.0;
    rTMR_RakeSpeed_Dev_CA : REAL := 0.0;
    tTMR_RakeSpeed_DiscTimer_AB_Ms : REAL := 0.0;
    tTMR_RakeSpeed_DiscTimer_BC_Ms : REAL := 0.0;
    tTMR_RakeSpeed_DiscTimer_CA_Ms : REAL := 0.0;
    bTMR_RakeSpeed_Discrepancy_AB : BOOL := FALSE;
    bTMR_RakeSpeed_Discrepancy_BC : BOOL := FALSE;
    bTMR_RakeSpeed_Discrepancy_CA : BOOL := FALSE;
    iTMR_RakeSpeed_HealthStatus : INT := 3; (* 3=All Healthy, 2=Degraded 2oo2, 1=Single, 0=All Failed *)
    rTMR_RakeSpeed_CalDrift_A : REAL := 0.0;
    rTMR_RakeSpeed_CalDrift_B : REAL := 0.0;
    rTMR_RakeSpeed_CalDrift_C : REAL := 0.0;
    (* Triad 7: HydraulicPress *)
    rTMR_HydraulicPress_Dev_AB : REAL := 0.0;
    rTMR_HydraulicPress_Dev_BC : REAL := 0.0;
    rTMR_HydraulicPress_Dev_CA : REAL := 0.0;
    tTMR_HydraulicPress_DiscTimer_AB_Ms : REAL := 0.0;
    tTMR_HydraulicPress_DiscTimer_BC_Ms : REAL := 0.0;
    tTMR_HydraulicPress_DiscTimer_CA_Ms : REAL := 0.0;
    bTMR_HydraulicPress_Discrepancy_AB : BOOL := FALSE;
    bTMR_HydraulicPress_Discrepancy_BC : BOOL := FALSE;
    bTMR_HydraulicPress_Discrepancy_CA : BOOL := FALSE;
    iTMR_HydraulicPress_HealthStatus : INT := 3; (* 3=All Healthy, 2=Degraded 2oo2, 1=Single, 0=All Failed *)
    rTMR_HydraulicPress_CalDrift_A : REAL := 0.0;
    rTMR_HydraulicPress_CalDrift_B : REAL := 0.0;
    rTMR_HydraulicPress_CalDrift_C : REAL := 0.0;
    (* Triad 8: WortExtract *)
    rTMR_WortExtract_Dev_AB : REAL := 0.0;
    rTMR_WortExtract_Dev_BC : REAL := 0.0;
    rTMR_WortExtract_Dev_CA : REAL := 0.0;
    tTMR_WortExtract_DiscTimer_AB_Ms : REAL := 0.0;
    tTMR_WortExtract_DiscTimer_BC_Ms : REAL := 0.0;
    tTMR_WortExtract_DiscTimer_CA_Ms : REAL := 0.0;
    bTMR_WortExtract_Discrepancy_AB : BOOL := FALSE;
    bTMR_WortExtract_Discrepancy_BC : BOOL := FALSE;
    bTMR_WortExtract_Discrepancy_CA : BOOL := FALSE;
    iTMR_WortExtract_HealthStatus : INT := 3; (* 3=All Healthy, 2=Degraded 2oo2, 1=Single, 0=All Failed *)
    rTMR_WortExtract_CalDrift_A : REAL := 0.0;
    rTMR_WortExtract_CalDrift_B : REAL := 0.0;
    rTMR_WortExtract_CalDrift_C : REAL := 0.0;

    (* --- 18-Zone Manifold Balancing, Ring Averages & Choking Detectors --- *)
    rRing1_AvgDiffPress_Mbar : REAL := 0.0; (* Inner core ring average dP [mbar] *)
    rRing2_AvgDiffPress_Mbar : REAL := 0.0; (* Mid annulus ring average dP [mbar] *)
    rRing3_AvgDiffPress_Mbar : REAL := 0.0; (* Outer perimeter ring average dP [mbar] *)
    rRing1_AvgTurbidity_EBC : REAL := 0.0; (* Inner core ring average turbidity [EBC] *)
    rRing2_AvgTurbidity_EBC : REAL := 0.0; (* Mid annulus ring average turbidity [EBC] *)
    rRing3_AvgTurbidity_EBC : REAL := 0.0; (* Outer perimeter ring average turbidity [EBC] *)
    rRing1_TotalFlow_HLH : REAL := 0.0; (* Inner core ring total flow [hL/h] *)
    rRing2_TotalFlow_HLH : REAL := 0.0; (* Mid annulus ring total flow [hL/h] *)
    rRing3_TotalFlow_HLH : REAL := 0.0; (* Outer perimeter ring total flow [hL/h] *)
    tZoneTurbidityHighTimerMs_1 : REAL := 0.0;
    rZoneFlowSetpoint_HLH_1 : REAL := 0.0;
    rZoneCompactionFactor_1 : REAL := 1.0;
    tZoneTurbidityHighTimerMs_2 : REAL := 0.0;
    rZoneFlowSetpoint_HLH_2 : REAL := 0.0;
    rZoneCompactionFactor_2 : REAL := 1.0;
    tZoneTurbidityHighTimerMs_3 : REAL := 0.0;
    rZoneFlowSetpoint_HLH_3 : REAL := 0.0;
    rZoneCompactionFactor_3 : REAL := 1.0;
    tZoneTurbidityHighTimerMs_4 : REAL := 0.0;
    rZoneFlowSetpoint_HLH_4 : REAL := 0.0;
    rZoneCompactionFactor_4 : REAL := 1.0;
    tZoneTurbidityHighTimerMs_5 : REAL := 0.0;
    rZoneFlowSetpoint_HLH_5 : REAL := 0.0;
    rZoneCompactionFactor_5 : REAL := 1.0;
    tZoneTurbidityHighTimerMs_6 : REAL := 0.0;
    rZoneFlowSetpoint_HLH_6 : REAL := 0.0;
    rZoneCompactionFactor_6 : REAL := 1.0;
    tZoneTurbidityHighTimerMs_7 : REAL := 0.0;
    rZoneFlowSetpoint_HLH_7 : REAL := 0.0;
    rZoneCompactionFactor_7 : REAL := 1.0;
    tZoneTurbidityHighTimerMs_8 : REAL := 0.0;
    rZoneFlowSetpoint_HLH_8 : REAL := 0.0;
    rZoneCompactionFactor_8 : REAL := 1.0;
    tZoneTurbidityHighTimerMs_9 : REAL := 0.0;
    rZoneFlowSetpoint_HLH_9 : REAL := 0.0;
    rZoneCompactionFactor_9 : REAL := 1.0;
    tZoneTurbidityHighTimerMs_10 : REAL := 0.0;
    rZoneFlowSetpoint_HLH_10 : REAL := 0.0;
    rZoneCompactionFactor_10 : REAL := 1.0;
    tZoneTurbidityHighTimerMs_11 : REAL := 0.0;
    rZoneFlowSetpoint_HLH_11 : REAL := 0.0;
    rZoneCompactionFactor_11 : REAL := 1.0;
    tZoneTurbidityHighTimerMs_12 : REAL := 0.0;
    rZoneFlowSetpoint_HLH_12 : REAL := 0.0;
    rZoneCompactionFactor_12 : REAL := 1.0;
    tZoneTurbidityHighTimerMs_13 : REAL := 0.0;
    rZoneFlowSetpoint_HLH_13 : REAL := 0.0;
    rZoneCompactionFactor_13 : REAL := 1.0;
    tZoneTurbidityHighTimerMs_14 : REAL := 0.0;
    rZoneFlowSetpoint_HLH_14 : REAL := 0.0;
    rZoneCompactionFactor_14 : REAL := 1.0;
    tZoneTurbidityHighTimerMs_15 : REAL := 0.0;
    rZoneFlowSetpoint_HLH_15 : REAL := 0.0;
    rZoneCompactionFactor_15 : REAL := 1.0;
    tZoneTurbidityHighTimerMs_16 : REAL := 0.0;
    rZoneFlowSetpoint_HLH_16 : REAL := 0.0;
    rZoneCompactionFactor_16 : REAL := 1.0;
    tZoneTurbidityHighTimerMs_17 : REAL := 0.0;
    rZoneFlowSetpoint_HLH_17 : REAL := 0.0;
    rZoneCompactionFactor_17 : REAL := 1.0;
    tZoneTurbidityHighTimerMs_18 : REAL := 0.0;
    rZoneFlowSetpoint_HLH_18 : REAL := 0.0;
    rZoneCompactionFactor_18 : REAL := 1.0;

    (* --- First-Principles Porous Bed Permeability & Darcy Estimation Variables --- *)
    rWortViscosity_Pas : REAL := 0.0018; (* Dynamic wort viscosity mu(T, Plato) [Pa.s] *)
    rSuperficialVelocity_MS : REAL := 0.0012; (* Superficial filtration velocity v_sup = Q/Area [m/s] *)
    rGrainBedDepth_M : REAL := 0.42; (* Compressed grain filter cake thickness L_bed [m] *)
    rGrainBedPorosity_Eps : REAL := 0.41; (* Void fraction / bed porosity epsilon [0..1] *)
    rMeanParticleDiameter_M : REAL := 0.00065; (* Mean malt grist particle diameter d_p [m] *)
    rGravityDecouplingHead_Mbar : REAL := 0.0; (* Effective siphon gravity head [mbar] *)
    rSuctionVacuumBuffer_Mbar : REAL := 0.0; (* Pump suction buffer anti-compaction margin [mbar] *)

    (* --- Discrete Cyber-Physical 8x8 State-Space Model Variables --- *)
    (* States: x1=dP_bed[mbar], x2=K_perm[10^-11 m2], x3=h_rake[mm], x4=Q_runoff[hL/h], *)
    (*         x5=Turbidity[EBC], x6=T_sparge[deg C], x7=T_bed[deg C], x8=Plato[deg Plato] *)
    rStateX_1 : REAL := 0.0; (* Estimated state x[1] *)
    rStateX_Pred_1 : REAL := 0.0; (* State prediction x[1][k+1|k] *)
    rStateX_Ref_1 : REAL := 0.0; (* State reference setpoint x_ref[1] *)
    rStateY_Est_1 : REAL := 0.0; (* Model output estimate y_est[1] *)
    rStateY_Meas_1 : REAL := 0.0; (* Measured sensor output y_meas[1] *)
    rStateY_Innov_1 : REAL := 0.0; (* Observer innovation error y_meas[1] - y_est[1] *)
    rStateX_2 : REAL := 0.0; (* Estimated state x[2] *)
    rStateX_Pred_2 : REAL := 0.0; (* State prediction x[2][k+1|k] *)
    rStateX_Ref_2 : REAL := 0.0; (* State reference setpoint x_ref[2] *)
    rStateY_Est_2 : REAL := 0.0; (* Model output estimate y_est[2] *)
    rStateY_Meas_2 : REAL := 0.0; (* Measured sensor output y_meas[2] *)
    rStateY_Innov_2 : REAL := 0.0; (* Observer innovation error y_meas[2] - y_est[2] *)
    rStateX_3 : REAL := 0.0; (* Estimated state x[3] *)
    rStateX_Pred_3 : REAL := 0.0; (* State prediction x[3][k+1|k] *)
    rStateX_Ref_3 : REAL := 0.0; (* State reference setpoint x_ref[3] *)
    rStateY_Est_3 : REAL := 0.0; (* Model output estimate y_est[3] *)
    rStateY_Meas_3 : REAL := 0.0; (* Measured sensor output y_meas[3] *)
    rStateY_Innov_3 : REAL := 0.0; (* Observer innovation error y_meas[3] - y_est[3] *)
    rStateX_4 : REAL := 0.0; (* Estimated state x[4] *)
    rStateX_Pred_4 : REAL := 0.0; (* State prediction x[4][k+1|k] *)
    rStateX_Ref_4 : REAL := 0.0; (* State reference setpoint x_ref[4] *)
    rStateY_Est_4 : REAL := 0.0; (* Model output estimate y_est[4] *)
    rStateY_Meas_4 : REAL := 0.0; (* Measured sensor output y_meas[4] *)
    rStateY_Innov_4 : REAL := 0.0; (* Observer innovation error y_meas[4] - y_est[4] *)
    rStateX_5 : REAL := 0.0; (* Estimated state x[5] *)
    rStateX_Pred_5 : REAL := 0.0; (* State prediction x[5][k+1|k] *)
    rStateX_Ref_5 : REAL := 0.0; (* State reference setpoint x_ref[5] *)
    rStateY_Est_5 : REAL := 0.0; (* Model output estimate y_est[5] *)
    rStateY_Meas_5 : REAL := 0.0; (* Measured sensor output y_meas[5] *)
    rStateY_Innov_5 : REAL := 0.0; (* Observer innovation error y_meas[5] - y_est[5] *)
    rStateX_6 : REAL := 0.0; (* Estimated state x[6] *)
    rStateX_Pred_6 : REAL := 0.0; (* State prediction x[6][k+1|k] *)
    rStateX_Ref_6 : REAL := 0.0; (* State reference setpoint x_ref[6] *)
    rStateY_Est_6 : REAL := 0.0; (* Model output estimate y_est[6] *)
    rStateY_Meas_6 : REAL := 0.0; (* Measured sensor output y_meas[6] *)
    rStateY_Innov_6 : REAL := 0.0; (* Observer innovation error y_meas[6] - y_est[6] *)
    rStateX_7 : REAL := 0.0; (* Estimated state x[7] *)
    rStateX_Pred_7 : REAL := 0.0; (* State prediction x[7][k+1|k] *)
    rStateX_Ref_7 : REAL := 0.0; (* State reference setpoint x_ref[7] *)
    rStateY_Est_7 : REAL := 0.0; (* Model output estimate y_est[7] *)
    rStateY_Meas_7 : REAL := 0.0; (* Measured sensor output y_meas[7] *)
    rStateY_Innov_7 : REAL := 0.0; (* Observer innovation error y_meas[7] - y_est[7] *)
    rStateX_8 : REAL := 0.0; (* Estimated state x[8] *)
    rStateX_Pred_8 : REAL := 0.0; (* State prediction x[8][k+1|k] *)
    rStateX_Ref_8 : REAL := 0.0; (* State reference setpoint x_ref[8] *)
    rStateY_Est_8 : REAL := 0.0; (* Model output estimate y_est[8] *)
    rStateY_Meas_8 : REAL := 0.0; (* Measured sensor output y_meas[8] *)
    rStateY_Innov_8 : REAL := 0.0; (* Observer innovation error y_meas[8] - y_est[8] *)

    (* Control Inputs: u1=PumpVFD[%], u2=ThrottlingValve[%], u3=LiftVel[mm/s], u4=RakeSpeed[rpm], *)
    (*                 u5=KettleDivert[0..1], u6=SpargeFlow[%], u7=SteamValve[%], u8=ColdTrim[%] *)
    rInputU_1 : REAL := 0.0; (* Applied control input u[1] *)
    rInputU_Ref_1 : REAL := 0.0; (* Target reference control input u_ref[1] *)
    rInputU_Prev_1 : REAL := 0.0; (* Previous scan control input u[1][k-1] *)
    rInputU_Rate_1 : REAL := 0.0; (* Slew rate of input u[1] *)
    rInputU_2 : REAL := 0.0; (* Applied control input u[2] *)
    rInputU_Ref_2 : REAL := 0.0; (* Target reference control input u_ref[2] *)
    rInputU_Prev_2 : REAL := 0.0; (* Previous scan control input u[2][k-1] *)
    rInputU_Rate_2 : REAL := 0.0; (* Slew rate of input u[2] *)
    rInputU_3 : REAL := 0.0; (* Applied control input u[3] *)
    rInputU_Ref_3 : REAL := 0.0; (* Target reference control input u_ref[3] *)
    rInputU_Prev_3 : REAL := 0.0; (* Previous scan control input u[3][k-1] *)
    rInputU_Rate_3 : REAL := 0.0; (* Slew rate of input u[3] *)
    rInputU_4 : REAL := 0.0; (* Applied control input u[4] *)
    rInputU_Ref_4 : REAL := 0.0; (* Target reference control input u_ref[4] *)
    rInputU_Prev_4 : REAL := 0.0; (* Previous scan control input u[4][k-1] *)
    rInputU_Rate_4 : REAL := 0.0; (* Slew rate of input u[4] *)
    rInputU_5 : REAL := 0.0; (* Applied control input u[5] *)
    rInputU_Ref_5 : REAL := 0.0; (* Target reference control input u_ref[5] *)
    rInputU_Prev_5 : REAL := 0.0; (* Previous scan control input u[5][k-1] *)
    rInputU_Rate_5 : REAL := 0.0; (* Slew rate of input u[5] *)
    rInputU_6 : REAL := 0.0; (* Applied control input u[6] *)
    rInputU_Ref_6 : REAL := 0.0; (* Target reference control input u_ref[6] *)
    rInputU_Prev_6 : REAL := 0.0; (* Previous scan control input u[6][k-1] *)
    rInputU_Rate_6 : REAL := 0.0; (* Slew rate of input u[6] *)
    rInputU_7 : REAL := 0.0; (* Applied control input u[7] *)
    rInputU_Ref_7 : REAL := 0.0; (* Target reference control input u_ref[7] *)
    rInputU_Prev_7 : REAL := 0.0; (* Previous scan control input u[7][k-1] *)
    rInputU_Rate_7 : REAL := 0.0; (* Slew rate of input u[7] *)
    rInputU_8 : REAL := 0.0; (* Applied control input u[8] *)
    rInputU_Ref_8 : REAL := 0.0; (* Target reference control input u_ref[8] *)
    rInputU_Prev_8 : REAL := 0.0; (* Previous scan control input u[8][k-1] *)
    rInputU_Rate_8 : REAL := 0.0; (* Slew rate of input u[8] *)

    (* 8x8 State Transition Matrix A *)
    rMatA_1_1 : REAL := 0.0;
    rMatA_1_2 : REAL := 0.0;
    rMatA_1_3 : REAL := 0.0;
    rMatA_1_4 : REAL := 0.0;
    rMatA_1_5 : REAL := 0.0;
    rMatA_1_6 : REAL := 0.0;
    rMatA_1_7 : REAL := 0.0;
    rMatA_1_8 : REAL := 0.0;
    rMatA_2_1 : REAL := 0.0;
    rMatA_2_2 : REAL := 0.0;
    rMatA_2_3 : REAL := 0.0;
    rMatA_2_4 : REAL := 0.0;
    rMatA_2_5 : REAL := 0.0;
    rMatA_2_6 : REAL := 0.0;
    rMatA_2_7 : REAL := 0.0;
    rMatA_2_8 : REAL := 0.0;
    rMatA_3_1 : REAL := 0.0;
    rMatA_3_2 : REAL := 0.0;
    rMatA_3_3 : REAL := 0.0;
    rMatA_3_4 : REAL := 0.0;
    rMatA_3_5 : REAL := 0.0;
    rMatA_3_6 : REAL := 0.0;
    rMatA_3_7 : REAL := 0.0;
    rMatA_3_8 : REAL := 0.0;
    rMatA_4_1 : REAL := 0.0;
    rMatA_4_2 : REAL := 0.0;
    rMatA_4_3 : REAL := 0.0;
    rMatA_4_4 : REAL := 0.0;
    rMatA_4_5 : REAL := 0.0;
    rMatA_4_6 : REAL := 0.0;
    rMatA_4_7 : REAL := 0.0;
    rMatA_4_8 : REAL := 0.0;
    rMatA_5_1 : REAL := 0.0;
    rMatA_5_2 : REAL := 0.0;
    rMatA_5_3 : REAL := 0.0;
    rMatA_5_4 : REAL := 0.0;
    rMatA_5_5 : REAL := 0.0;
    rMatA_5_6 : REAL := 0.0;
    rMatA_5_7 : REAL := 0.0;
    rMatA_5_8 : REAL := 0.0;
    rMatA_6_1 : REAL := 0.0;
    rMatA_6_2 : REAL := 0.0;
    rMatA_6_3 : REAL := 0.0;
    rMatA_6_4 : REAL := 0.0;
    rMatA_6_5 : REAL := 0.0;
    rMatA_6_6 : REAL := 0.0;
    rMatA_6_7 : REAL := 0.0;
    rMatA_6_8 : REAL := 0.0;
    rMatA_7_1 : REAL := 0.0;
    rMatA_7_2 : REAL := 0.0;
    rMatA_7_3 : REAL := 0.0;
    rMatA_7_4 : REAL := 0.0;
    rMatA_7_5 : REAL := 0.0;
    rMatA_7_6 : REAL := 0.0;
    rMatA_7_7 : REAL := 0.0;
    rMatA_7_8 : REAL := 0.0;
    rMatA_8_1 : REAL := 0.0;
    rMatA_8_2 : REAL := 0.0;
    rMatA_8_3 : REAL := 0.0;
    rMatA_8_4 : REAL := 0.0;
    rMatA_8_5 : REAL := 0.0;
    rMatA_8_6 : REAL := 0.0;
    rMatA_8_7 : REAL := 0.0;
    rMatA_8_8 : REAL := 0.0;

    (* 8x8 Input Coupling Matrix B *)
    rMatB_1_1 : REAL := 0.0;
    rMatB_1_2 : REAL := 0.0;
    rMatB_1_3 : REAL := 0.0;
    rMatB_1_4 : REAL := 0.0;
    rMatB_1_5 : REAL := 0.0;
    rMatB_1_6 : REAL := 0.0;
    rMatB_1_7 : REAL := 0.0;
    rMatB_1_8 : REAL := 0.0;
    rMatB_2_1 : REAL := 0.0;
    rMatB_2_2 : REAL := 0.0;
    rMatB_2_3 : REAL := 0.0;
    rMatB_2_4 : REAL := 0.0;
    rMatB_2_5 : REAL := 0.0;
    rMatB_2_6 : REAL := 0.0;
    rMatB_2_7 : REAL := 0.0;
    rMatB_2_8 : REAL := 0.0;
    rMatB_3_1 : REAL := 0.0;
    rMatB_3_2 : REAL := 0.0;
    rMatB_3_3 : REAL := 0.0;
    rMatB_3_4 : REAL := 0.0;
    rMatB_3_5 : REAL := 0.0;
    rMatB_3_6 : REAL := 0.0;
    rMatB_3_7 : REAL := 0.0;
    rMatB_3_8 : REAL := 0.0;
    rMatB_4_1 : REAL := 0.0;
    rMatB_4_2 : REAL := 0.0;
    rMatB_4_3 : REAL := 0.0;
    rMatB_4_4 : REAL := 0.0;
    rMatB_4_5 : REAL := 0.0;
    rMatB_4_6 : REAL := 0.0;
    rMatB_4_7 : REAL := 0.0;
    rMatB_4_8 : REAL := 0.0;
    rMatB_5_1 : REAL := 0.0;
    rMatB_5_2 : REAL := 0.0;
    rMatB_5_3 : REAL := 0.0;
    rMatB_5_4 : REAL := 0.0;
    rMatB_5_5 : REAL := 0.0;
    rMatB_5_6 : REAL := 0.0;
    rMatB_5_7 : REAL := 0.0;
    rMatB_5_8 : REAL := 0.0;
    rMatB_6_1 : REAL := 0.0;
    rMatB_6_2 : REAL := 0.0;
    rMatB_6_3 : REAL := 0.0;
    rMatB_6_4 : REAL := 0.0;
    rMatB_6_5 : REAL := 0.0;
    rMatB_6_6 : REAL := 0.0;
    rMatB_6_7 : REAL := 0.0;
    rMatB_6_8 : REAL := 0.0;
    rMatB_7_1 : REAL := 0.0;
    rMatB_7_2 : REAL := 0.0;
    rMatB_7_3 : REAL := 0.0;
    rMatB_7_4 : REAL := 0.0;
    rMatB_7_5 : REAL := 0.0;
    rMatB_7_6 : REAL := 0.0;
    rMatB_7_7 : REAL := 0.0;
    rMatB_7_8 : REAL := 0.0;
    rMatB_8_1 : REAL := 0.0;
    rMatB_8_2 : REAL := 0.0;
    rMatB_8_3 : REAL := 0.0;
    rMatB_8_4 : REAL := 0.0;
    rMatB_8_5 : REAL := 0.0;
    rMatB_8_6 : REAL := 0.0;
    rMatB_8_7 : REAL := 0.0;
    rMatB_8_8 : REAL := 0.0;

    (* 8x8 Output Observation Matrix C *)
    rMatC_1_1 : REAL := 0.0;
    rMatC_1_2 : REAL := 0.0;
    rMatC_1_3 : REAL := 0.0;
    rMatC_1_4 : REAL := 0.0;
    rMatC_1_5 : REAL := 0.0;
    rMatC_1_6 : REAL := 0.0;
    rMatC_1_7 : REAL := 0.0;
    rMatC_1_8 : REAL := 0.0;
    rMatC_2_1 : REAL := 0.0;
    rMatC_2_2 : REAL := 0.0;
    rMatC_2_3 : REAL := 0.0;
    rMatC_2_4 : REAL := 0.0;
    rMatC_2_5 : REAL := 0.0;
    rMatC_2_6 : REAL := 0.0;
    rMatC_2_7 : REAL := 0.0;
    rMatC_2_8 : REAL := 0.0;
    rMatC_3_1 : REAL := 0.0;
    rMatC_3_2 : REAL := 0.0;
    rMatC_3_3 : REAL := 0.0;
    rMatC_3_4 : REAL := 0.0;
    rMatC_3_5 : REAL := 0.0;
    rMatC_3_6 : REAL := 0.0;
    rMatC_3_7 : REAL := 0.0;
    rMatC_3_8 : REAL := 0.0;
    rMatC_4_1 : REAL := 0.0;
    rMatC_4_2 : REAL := 0.0;
    rMatC_4_3 : REAL := 0.0;
    rMatC_4_4 : REAL := 0.0;
    rMatC_4_5 : REAL := 0.0;
    rMatC_4_6 : REAL := 0.0;
    rMatC_4_7 : REAL := 0.0;
    rMatC_4_8 : REAL := 0.0;
    rMatC_5_1 : REAL := 0.0;
    rMatC_5_2 : REAL := 0.0;
    rMatC_5_3 : REAL := 0.0;
    rMatC_5_4 : REAL := 0.0;
    rMatC_5_5 : REAL := 0.0;
    rMatC_5_6 : REAL := 0.0;
    rMatC_5_7 : REAL := 0.0;
    rMatC_5_8 : REAL := 0.0;
    rMatC_6_1 : REAL := 0.0;
    rMatC_6_2 : REAL := 0.0;
    rMatC_6_3 : REAL := 0.0;
    rMatC_6_4 : REAL := 0.0;
    rMatC_6_5 : REAL := 0.0;
    rMatC_6_6 : REAL := 0.0;
    rMatC_6_7 : REAL := 0.0;
    rMatC_6_8 : REAL := 0.0;
    rMatC_7_1 : REAL := 0.0;
    rMatC_7_2 : REAL := 0.0;
    rMatC_7_3 : REAL := 0.0;
    rMatC_7_4 : REAL := 0.0;
    rMatC_7_5 : REAL := 0.0;
    rMatC_7_6 : REAL := 0.0;
    rMatC_7_7 : REAL := 0.0;
    rMatC_7_8 : REAL := 0.0;
    rMatC_8_1 : REAL := 0.0;
    rMatC_8_2 : REAL := 0.0;
    rMatC_8_3 : REAL := 0.0;
    rMatC_8_4 : REAL := 0.0;
    rMatC_8_5 : REAL := 0.0;
    rMatC_8_6 : REAL := 0.0;
    rMatC_8_7 : REAL := 0.0;
    rMatC_8_8 : REAL := 0.0;

    (* 8x8 Direct Feedthrough Matrix D *)
    rMatD_1_1 : REAL := 0.0;
    rMatD_1_2 : REAL := 0.0;
    rMatD_1_3 : REAL := 0.0;
    rMatD_1_4 : REAL := 0.0;
    rMatD_1_5 : REAL := 0.0;
    rMatD_1_6 : REAL := 0.0;
    rMatD_1_7 : REAL := 0.0;
    rMatD_1_8 : REAL := 0.0;
    rMatD_2_1 : REAL := 0.0;
    rMatD_2_2 : REAL := 0.0;
    rMatD_2_3 : REAL := 0.0;
    rMatD_2_4 : REAL := 0.0;
    rMatD_2_5 : REAL := 0.0;
    rMatD_2_6 : REAL := 0.0;
    rMatD_2_7 : REAL := 0.0;
    rMatD_2_8 : REAL := 0.0;
    rMatD_3_1 : REAL := 0.0;
    rMatD_3_2 : REAL := 0.0;
    rMatD_3_3 : REAL := 0.0;
    rMatD_3_4 : REAL := 0.0;
    rMatD_3_5 : REAL := 0.0;
    rMatD_3_6 : REAL := 0.0;
    rMatD_3_7 : REAL := 0.0;
    rMatD_3_8 : REAL := 0.0;
    rMatD_4_1 : REAL := 0.0;
    rMatD_4_2 : REAL := 0.0;
    rMatD_4_3 : REAL := 0.0;
    rMatD_4_4 : REAL := 0.0;
    rMatD_4_5 : REAL := 0.0;
    rMatD_4_6 : REAL := 0.0;
    rMatD_4_7 : REAL := 0.0;
    rMatD_4_8 : REAL := 0.0;
    rMatD_5_1 : REAL := 0.0;
    rMatD_5_2 : REAL := 0.0;
    rMatD_5_3 : REAL := 0.0;
    rMatD_5_4 : REAL := 0.0;
    rMatD_5_5 : REAL := 0.0;
    rMatD_5_6 : REAL := 0.0;
    rMatD_5_7 : REAL := 0.0;
    rMatD_5_8 : REAL := 0.0;
    rMatD_6_1 : REAL := 0.0;
    rMatD_6_2 : REAL := 0.0;
    rMatD_6_3 : REAL := 0.0;
    rMatD_6_4 : REAL := 0.0;
    rMatD_6_5 : REAL := 0.0;
    rMatD_6_6 : REAL := 0.0;
    rMatD_6_7 : REAL := 0.0;
    rMatD_6_8 : REAL := 0.0;
    rMatD_7_1 : REAL := 0.0;
    rMatD_7_2 : REAL := 0.0;
    rMatD_7_3 : REAL := 0.0;
    rMatD_7_4 : REAL := 0.0;
    rMatD_7_5 : REAL := 0.0;
    rMatD_7_6 : REAL := 0.0;
    rMatD_7_7 : REAL := 0.0;
    rMatD_7_8 : REAL := 0.0;
    rMatD_8_1 : REAL := 0.0;
    rMatD_8_2 : REAL := 0.0;
    rMatD_8_3 : REAL := 0.0;
    rMatD_8_4 : REAL := 0.0;
    rMatD_8_5 : REAL := 0.0;
    rMatD_8_6 : REAL := 0.0;
    rMatD_8_7 : REAL := 0.0;
    rMatD_8_8 : REAL := 0.0;

    (* 8x8 Luenberger Observer Gain Matrix L *)
    rMatL_1_1 : REAL := 0.0;
    rMatL_1_2 : REAL := 0.0;
    rMatL_1_3 : REAL := 0.0;
    rMatL_1_4 : REAL := 0.0;
    rMatL_1_5 : REAL := 0.0;
    rMatL_1_6 : REAL := 0.0;
    rMatL_1_7 : REAL := 0.0;
    rMatL_1_8 : REAL := 0.0;
    rMatL_2_1 : REAL := 0.0;
    rMatL_2_2 : REAL := 0.0;
    rMatL_2_3 : REAL := 0.0;
    rMatL_2_4 : REAL := 0.0;
    rMatL_2_5 : REAL := 0.0;
    rMatL_2_6 : REAL := 0.0;
    rMatL_2_7 : REAL := 0.0;
    rMatL_2_8 : REAL := 0.0;
    rMatL_3_1 : REAL := 0.0;
    rMatL_3_2 : REAL := 0.0;
    rMatL_3_3 : REAL := 0.0;
    rMatL_3_4 : REAL := 0.0;
    rMatL_3_5 : REAL := 0.0;
    rMatL_3_6 : REAL := 0.0;
    rMatL_3_7 : REAL := 0.0;
    rMatL_3_8 : REAL := 0.0;
    rMatL_4_1 : REAL := 0.0;
    rMatL_4_2 : REAL := 0.0;
    rMatL_4_3 : REAL := 0.0;
    rMatL_4_4 : REAL := 0.0;
    rMatL_4_5 : REAL := 0.0;
    rMatL_4_6 : REAL := 0.0;
    rMatL_4_7 : REAL := 0.0;
    rMatL_4_8 : REAL := 0.0;
    rMatL_5_1 : REAL := 0.0;
    rMatL_5_2 : REAL := 0.0;
    rMatL_5_3 : REAL := 0.0;
    rMatL_5_4 : REAL := 0.0;
    rMatL_5_5 : REAL := 0.0;
    rMatL_5_6 : REAL := 0.0;
    rMatL_5_7 : REAL := 0.0;
    rMatL_5_8 : REAL := 0.0;
    rMatL_6_1 : REAL := 0.0;
    rMatL_6_2 : REAL := 0.0;
    rMatL_6_3 : REAL := 0.0;
    rMatL_6_4 : REAL := 0.0;
    rMatL_6_5 : REAL := 0.0;
    rMatL_6_6 : REAL := 0.0;
    rMatL_6_7 : REAL := 0.0;
    rMatL_6_8 : REAL := 0.0;
    rMatL_7_1 : REAL := 0.0;
    rMatL_7_2 : REAL := 0.0;
    rMatL_7_3 : REAL := 0.0;
    rMatL_7_4 : REAL := 0.0;
    rMatL_7_5 : REAL := 0.0;
    rMatL_7_6 : REAL := 0.0;
    rMatL_7_7 : REAL := 0.0;
    rMatL_7_8 : REAL := 0.0;
    rMatL_8_1 : REAL := 0.0;
    rMatL_8_2 : REAL := 0.0;
    rMatL_8_3 : REAL := 0.0;
    rMatL_8_4 : REAL := 0.0;
    rMatL_8_5 : REAL := 0.0;
    rMatL_8_6 : REAL := 0.0;
    rMatL_8_7 : REAL := 0.0;
    rMatL_8_8 : REAL := 0.0;

    (* --- Model Predictive Control (MPC) Parameters & Horizon Variables --- *)
    (* Prediction Horizon N = 8 stages; Control Horizon N = 8 stages *)
    rMPC_Q_1 : REAL := 1.0; (* State penalty weight Q[1] *)
    rMPC_R_1 : REAL := 0.1; (* Control effort penalty weight R[1] *)
    rMPC_P_1 : REAL := 5.0; (* Terminal state penalty weight P[1] *)
    rMPC_Q_2 : REAL := 1.0; (* State penalty weight Q[2] *)
    rMPC_R_2 : REAL := 0.1; (* Control effort penalty weight R[2] *)
    rMPC_P_2 : REAL := 5.0; (* Terminal state penalty weight P[2] *)
    rMPC_Q_3 : REAL := 1.0; (* State penalty weight Q[3] *)
    rMPC_R_3 : REAL := 0.1; (* Control effort penalty weight R[3] *)
    rMPC_P_3 : REAL := 5.0; (* Terminal state penalty weight P[3] *)
    rMPC_Q_4 : REAL := 1.0; (* State penalty weight Q[4] *)
    rMPC_R_4 : REAL := 0.1; (* Control effort penalty weight R[4] *)
    rMPC_P_4 : REAL := 5.0; (* Terminal state penalty weight P[4] *)
    rMPC_Q_5 : REAL := 1.0; (* State penalty weight Q[5] *)
    rMPC_R_5 : REAL := 0.1; (* Control effort penalty weight R[5] *)
    rMPC_P_5 : REAL := 5.0; (* Terminal state penalty weight P[5] *)
    rMPC_Q_6 : REAL := 1.0; (* State penalty weight Q[6] *)
    rMPC_R_6 : REAL := 0.1; (* Control effort penalty weight R[6] *)
    rMPC_P_6 : REAL := 5.0; (* Terminal state penalty weight P[6] *)
    rMPC_Q_7 : REAL := 1.0; (* State penalty weight Q[7] *)
    rMPC_R_7 : REAL := 0.1; (* Control effort penalty weight R[7] *)
    rMPC_P_7 : REAL := 5.0; (* Terminal state penalty weight P[7] *)
    rMPC_Q_8 : REAL := 1.0; (* State penalty weight Q[8] *)
    rMPC_R_8 : REAL := 0.1; (* Control effort penalty weight R[8] *)
    rMPC_P_8 : REAL := 5.0; (* Terminal state penalty weight P[8] *)
    rMPC_StepSize_Alpha : REAL := 0.012;
    rMPC_BarrierWeight_Rho : REAL := 45.0;
    rMPC_TotalCost : REAL := 0.0;
    rMPC_PrevCost : REAL := 0.0;
    rMPC_BarrierPenalty : REAL := 0.0;

    (* MPC Horizon Unrolled Trajectory State Storage x[0..8, 1..8] *)
    rMPC_X_h0_1 : REAL := 0.0;
    rMPC_X_h0_2 : REAL := 0.0;
    rMPC_X_h0_3 : REAL := 0.0;
    rMPC_X_h0_4 : REAL := 0.0;
    rMPC_X_h0_5 : REAL := 0.0;
    rMPC_X_h0_6 : REAL := 0.0;
    rMPC_X_h0_7 : REAL := 0.0;
    rMPC_X_h0_8 : REAL := 0.0;
    rMPC_X_h1_1 : REAL := 0.0;
    rMPC_X_h1_2 : REAL := 0.0;
    rMPC_X_h1_3 : REAL := 0.0;
    rMPC_X_h1_4 : REAL := 0.0;
    rMPC_X_h1_5 : REAL := 0.0;
    rMPC_X_h1_6 : REAL := 0.0;
    rMPC_X_h1_7 : REAL := 0.0;
    rMPC_X_h1_8 : REAL := 0.0;
    rMPC_X_h2_1 : REAL := 0.0;
    rMPC_X_h2_2 : REAL := 0.0;
    rMPC_X_h2_3 : REAL := 0.0;
    rMPC_X_h2_4 : REAL := 0.0;
    rMPC_X_h2_5 : REAL := 0.0;
    rMPC_X_h2_6 : REAL := 0.0;
    rMPC_X_h2_7 : REAL := 0.0;
    rMPC_X_h2_8 : REAL := 0.0;
    rMPC_X_h3_1 : REAL := 0.0;
    rMPC_X_h3_2 : REAL := 0.0;
    rMPC_X_h3_3 : REAL := 0.0;
    rMPC_X_h3_4 : REAL := 0.0;
    rMPC_X_h3_5 : REAL := 0.0;
    rMPC_X_h3_6 : REAL := 0.0;
    rMPC_X_h3_7 : REAL := 0.0;
    rMPC_X_h3_8 : REAL := 0.0;
    rMPC_X_h4_1 : REAL := 0.0;
    rMPC_X_h4_2 : REAL := 0.0;
    rMPC_X_h4_3 : REAL := 0.0;
    rMPC_X_h4_4 : REAL := 0.0;
    rMPC_X_h4_5 : REAL := 0.0;
    rMPC_X_h4_6 : REAL := 0.0;
    rMPC_X_h4_7 : REAL := 0.0;
    rMPC_X_h4_8 : REAL := 0.0;
    rMPC_X_h5_1 : REAL := 0.0;
    rMPC_X_h5_2 : REAL := 0.0;
    rMPC_X_h5_3 : REAL := 0.0;
    rMPC_X_h5_4 : REAL := 0.0;
    rMPC_X_h5_5 : REAL := 0.0;
    rMPC_X_h5_6 : REAL := 0.0;
    rMPC_X_h5_7 : REAL := 0.0;
    rMPC_X_h5_8 : REAL := 0.0;
    rMPC_X_h6_1 : REAL := 0.0;
    rMPC_X_h6_2 : REAL := 0.0;
    rMPC_X_h6_3 : REAL := 0.0;
    rMPC_X_h6_4 : REAL := 0.0;
    rMPC_X_h6_5 : REAL := 0.0;
    rMPC_X_h6_6 : REAL := 0.0;
    rMPC_X_h6_7 : REAL := 0.0;
    rMPC_X_h6_8 : REAL := 0.0;
    rMPC_X_h7_1 : REAL := 0.0;
    rMPC_X_h7_2 : REAL := 0.0;
    rMPC_X_h7_3 : REAL := 0.0;
    rMPC_X_h7_4 : REAL := 0.0;
    rMPC_X_h7_5 : REAL := 0.0;
    rMPC_X_h7_6 : REAL := 0.0;
    rMPC_X_h7_7 : REAL := 0.0;
    rMPC_X_h7_8 : REAL := 0.0;
    rMPC_X_h8_1 : REAL := 0.0;
    rMPC_X_h8_2 : REAL := 0.0;
    rMPC_X_h8_3 : REAL := 0.0;
    rMPC_X_h8_4 : REAL := 0.0;
    rMPC_X_h8_5 : REAL := 0.0;
    rMPC_X_h8_6 : REAL := 0.0;
    rMPC_X_h8_7 : REAL := 0.0;
    rMPC_X_h8_8 : REAL := 0.0;

    (* MPC Horizon Unrolled Control Input Storage u[0..7, 1..8] *)
    rMPC_U_h0_1 : REAL := 0.0;
    rMPC_U_h0_2 : REAL := 0.0;
    rMPC_U_h0_3 : REAL := 0.0;
    rMPC_U_h0_4 : REAL := 0.0;
    rMPC_U_h0_5 : REAL := 0.0;
    rMPC_U_h0_6 : REAL := 0.0;
    rMPC_U_h0_7 : REAL := 0.0;
    rMPC_U_h0_8 : REAL := 0.0;
    rMPC_U_h1_1 : REAL := 0.0;
    rMPC_U_h1_2 : REAL := 0.0;
    rMPC_U_h1_3 : REAL := 0.0;
    rMPC_U_h1_4 : REAL := 0.0;
    rMPC_U_h1_5 : REAL := 0.0;
    rMPC_U_h1_6 : REAL := 0.0;
    rMPC_U_h1_7 : REAL := 0.0;
    rMPC_U_h1_8 : REAL := 0.0;
    rMPC_U_h2_1 : REAL := 0.0;
    rMPC_U_h2_2 : REAL := 0.0;
    rMPC_U_h2_3 : REAL := 0.0;
    rMPC_U_h2_4 : REAL := 0.0;
    rMPC_U_h2_5 : REAL := 0.0;
    rMPC_U_h2_6 : REAL := 0.0;
    rMPC_U_h2_7 : REAL := 0.0;
    rMPC_U_h2_8 : REAL := 0.0;
    rMPC_U_h3_1 : REAL := 0.0;
    rMPC_U_h3_2 : REAL := 0.0;
    rMPC_U_h3_3 : REAL := 0.0;
    rMPC_U_h3_4 : REAL := 0.0;
    rMPC_U_h3_5 : REAL := 0.0;
    rMPC_U_h3_6 : REAL := 0.0;
    rMPC_U_h3_7 : REAL := 0.0;
    rMPC_U_h3_8 : REAL := 0.0;
    rMPC_U_h4_1 : REAL := 0.0;
    rMPC_U_h4_2 : REAL := 0.0;
    rMPC_U_h4_3 : REAL := 0.0;
    rMPC_U_h4_4 : REAL := 0.0;
    rMPC_U_h4_5 : REAL := 0.0;
    rMPC_U_h4_6 : REAL := 0.0;
    rMPC_U_h4_7 : REAL := 0.0;
    rMPC_U_h4_8 : REAL := 0.0;
    rMPC_U_h5_1 : REAL := 0.0;
    rMPC_U_h5_2 : REAL := 0.0;
    rMPC_U_h5_3 : REAL := 0.0;
    rMPC_U_h5_4 : REAL := 0.0;
    rMPC_U_h5_5 : REAL := 0.0;
    rMPC_U_h5_6 : REAL := 0.0;
    rMPC_U_h5_7 : REAL := 0.0;
    rMPC_U_h5_8 : REAL := 0.0;
    rMPC_U_h6_1 : REAL := 0.0;
    rMPC_U_h6_2 : REAL := 0.0;
    rMPC_U_h6_3 : REAL := 0.0;
    rMPC_U_h6_4 : REAL := 0.0;
    rMPC_U_h6_5 : REAL := 0.0;
    rMPC_U_h6_6 : REAL := 0.0;
    rMPC_U_h6_7 : REAL := 0.0;
    rMPC_U_h6_8 : REAL := 0.0;
    rMPC_U_h7_1 : REAL := 0.0;
    rMPC_U_h7_2 : REAL := 0.0;
    rMPC_U_h7_3 : REAL := 0.0;
    rMPC_U_h7_4 : REAL := 0.0;
    rMPC_U_h7_5 : REAL := 0.0;
    rMPC_U_h7_6 : REAL := 0.0;
    rMPC_U_h7_7 : REAL := 0.0;
    rMPC_U_h7_8 : REAL := 0.0;

    (* MPC Horizon Costate Vector Storage lambda[0..8, 1..8] *)
    rMPC_Lambda_h0_1 : REAL := 0.0;
    rMPC_Lambda_h0_2 : REAL := 0.0;
    rMPC_Lambda_h0_3 : REAL := 0.0;
    rMPC_Lambda_h0_4 : REAL := 0.0;
    rMPC_Lambda_h0_5 : REAL := 0.0;
    rMPC_Lambda_h0_6 : REAL := 0.0;
    rMPC_Lambda_h0_7 : REAL := 0.0;
    rMPC_Lambda_h0_8 : REAL := 0.0;
    rMPC_Lambda_h1_1 : REAL := 0.0;
    rMPC_Lambda_h1_2 : REAL := 0.0;
    rMPC_Lambda_h1_3 : REAL := 0.0;
    rMPC_Lambda_h1_4 : REAL := 0.0;
    rMPC_Lambda_h1_5 : REAL := 0.0;
    rMPC_Lambda_h1_6 : REAL := 0.0;
    rMPC_Lambda_h1_7 : REAL := 0.0;
    rMPC_Lambda_h1_8 : REAL := 0.0;
    rMPC_Lambda_h2_1 : REAL := 0.0;
    rMPC_Lambda_h2_2 : REAL := 0.0;
    rMPC_Lambda_h2_3 : REAL := 0.0;
    rMPC_Lambda_h2_4 : REAL := 0.0;
    rMPC_Lambda_h2_5 : REAL := 0.0;
    rMPC_Lambda_h2_6 : REAL := 0.0;
    rMPC_Lambda_h2_7 : REAL := 0.0;
    rMPC_Lambda_h2_8 : REAL := 0.0;
    rMPC_Lambda_h3_1 : REAL := 0.0;
    rMPC_Lambda_h3_2 : REAL := 0.0;
    rMPC_Lambda_h3_3 : REAL := 0.0;
    rMPC_Lambda_h3_4 : REAL := 0.0;
    rMPC_Lambda_h3_5 : REAL := 0.0;
    rMPC_Lambda_h3_6 : REAL := 0.0;
    rMPC_Lambda_h3_7 : REAL := 0.0;
    rMPC_Lambda_h3_8 : REAL := 0.0;
    rMPC_Lambda_h4_1 : REAL := 0.0;
    rMPC_Lambda_h4_2 : REAL := 0.0;
    rMPC_Lambda_h4_3 : REAL := 0.0;
    rMPC_Lambda_h4_4 : REAL := 0.0;
    rMPC_Lambda_h4_5 : REAL := 0.0;
    rMPC_Lambda_h4_6 : REAL := 0.0;
    rMPC_Lambda_h4_7 : REAL := 0.0;
    rMPC_Lambda_h4_8 : REAL := 0.0;
    rMPC_Lambda_h5_1 : REAL := 0.0;
    rMPC_Lambda_h5_2 : REAL := 0.0;
    rMPC_Lambda_h5_3 : REAL := 0.0;
    rMPC_Lambda_h5_4 : REAL := 0.0;
    rMPC_Lambda_h5_5 : REAL := 0.0;
    rMPC_Lambda_h5_6 : REAL := 0.0;
    rMPC_Lambda_h5_7 : REAL := 0.0;
    rMPC_Lambda_h5_8 : REAL := 0.0;
    rMPC_Lambda_h6_1 : REAL := 0.0;
    rMPC_Lambda_h6_2 : REAL := 0.0;
    rMPC_Lambda_h6_3 : REAL := 0.0;
    rMPC_Lambda_h6_4 : REAL := 0.0;
    rMPC_Lambda_h6_5 : REAL := 0.0;
    rMPC_Lambda_h6_6 : REAL := 0.0;
    rMPC_Lambda_h6_7 : REAL := 0.0;
    rMPC_Lambda_h6_8 : REAL := 0.0;
    rMPC_Lambda_h7_1 : REAL := 0.0;
    rMPC_Lambda_h7_2 : REAL := 0.0;
    rMPC_Lambda_h7_3 : REAL := 0.0;
    rMPC_Lambda_h7_4 : REAL := 0.0;
    rMPC_Lambda_h7_5 : REAL := 0.0;
    rMPC_Lambda_h7_6 : REAL := 0.0;
    rMPC_Lambda_h7_7 : REAL := 0.0;
    rMPC_Lambda_h7_8 : REAL := 0.0;
    rMPC_Lambda_h8_1 : REAL := 0.0;
    rMPC_Lambda_h8_2 : REAL := 0.0;
    rMPC_Lambda_h8_3 : REAL := 0.0;
    rMPC_Lambda_h8_4 : REAL := 0.0;
    rMPC_Lambda_h8_5 : REAL := 0.0;
    rMPC_Lambda_h8_6 : REAL := 0.0;
    rMPC_Lambda_h8_7 : REAL := 0.0;
    rMPC_Lambda_h8_8 : REAL := 0.0;

    (* MPC Horizon Input Gradient Storage grad[0..7, 1..8] *)
    rMPC_Grad_h0_1 : REAL := 0.0;
    rMPC_Grad_h0_2 : REAL := 0.0;
    rMPC_Grad_h0_3 : REAL := 0.0;
    rMPC_Grad_h0_4 : REAL := 0.0;
    rMPC_Grad_h0_5 : REAL := 0.0;
    rMPC_Grad_h0_6 : REAL := 0.0;
    rMPC_Grad_h0_7 : REAL := 0.0;
    rMPC_Grad_h0_8 : REAL := 0.0;
    rMPC_Grad_h1_1 : REAL := 0.0;
    rMPC_Grad_h1_2 : REAL := 0.0;
    rMPC_Grad_h1_3 : REAL := 0.0;
    rMPC_Grad_h1_4 : REAL := 0.0;
    rMPC_Grad_h1_5 : REAL := 0.0;
    rMPC_Grad_h1_6 : REAL := 0.0;
    rMPC_Grad_h1_7 : REAL := 0.0;
    rMPC_Grad_h1_8 : REAL := 0.0;
    rMPC_Grad_h2_1 : REAL := 0.0;
    rMPC_Grad_h2_2 : REAL := 0.0;
    rMPC_Grad_h2_3 : REAL := 0.0;
    rMPC_Grad_h2_4 : REAL := 0.0;
    rMPC_Grad_h2_5 : REAL := 0.0;
    rMPC_Grad_h2_6 : REAL := 0.0;
    rMPC_Grad_h2_7 : REAL := 0.0;
    rMPC_Grad_h2_8 : REAL := 0.0;
    rMPC_Grad_h3_1 : REAL := 0.0;
    rMPC_Grad_h3_2 : REAL := 0.0;
    rMPC_Grad_h3_3 : REAL := 0.0;
    rMPC_Grad_h3_4 : REAL := 0.0;
    rMPC_Grad_h3_5 : REAL := 0.0;
    rMPC_Grad_h3_6 : REAL := 0.0;
    rMPC_Grad_h3_7 : REAL := 0.0;
    rMPC_Grad_h3_8 : REAL := 0.0;
    rMPC_Grad_h4_1 : REAL := 0.0;
    rMPC_Grad_h4_2 : REAL := 0.0;
    rMPC_Grad_h4_3 : REAL := 0.0;
    rMPC_Grad_h4_4 : REAL := 0.0;
    rMPC_Grad_h4_5 : REAL := 0.0;
    rMPC_Grad_h4_6 : REAL := 0.0;
    rMPC_Grad_h4_7 : REAL := 0.0;
    rMPC_Grad_h4_8 : REAL := 0.0;
    rMPC_Grad_h5_1 : REAL := 0.0;
    rMPC_Grad_h5_2 : REAL := 0.0;
    rMPC_Grad_h5_3 : REAL := 0.0;
    rMPC_Grad_h5_4 : REAL := 0.0;
    rMPC_Grad_h5_5 : REAL := 0.0;
    rMPC_Grad_h5_6 : REAL := 0.0;
    rMPC_Grad_h5_7 : REAL := 0.0;
    rMPC_Grad_h5_8 : REAL := 0.0;
    rMPC_Grad_h6_1 : REAL := 0.0;
    rMPC_Grad_h6_2 : REAL := 0.0;
    rMPC_Grad_h6_3 : REAL := 0.0;
    rMPC_Grad_h6_4 : REAL := 0.0;
    rMPC_Grad_h6_5 : REAL := 0.0;
    rMPC_Grad_h6_6 : REAL := 0.0;
    rMPC_Grad_h6_7 : REAL := 0.0;
    rMPC_Grad_h6_8 : REAL := 0.0;
    rMPC_Grad_h7_1 : REAL := 0.0;
    rMPC_Grad_h7_2 : REAL := 0.0;
    rMPC_Grad_h7_3 : REAL := 0.0;
    rMPC_Grad_h7_4 : REAL := 0.0;
    rMPC_Grad_h7_5 : REAL := 0.0;
    rMPC_Grad_h7_6 : REAL := 0.0;
    rMPC_Grad_h7_7 : REAL := 0.0;
    rMPC_Grad_h7_8 : REAL := 0.0;

    (* --- Sparging Water Temperature PID Controller Variables --- *)
    rSpargeTemp_Err : REAL := 0.0;
    rSpargeTemp_ErrPrev : REAL := 0.0;
    rSpargeTemp_Integral : REAL := 0.0;
    rSpargeTemp_Derivative : REAL := 0.0;
    rSpargeTemp_PID_Out : REAL := 0.0;
    rSpargeTemp_Kp : REAL := 3.40;
    rSpargeTemp_Ti : REAL := 42.0; (* Integral time constant [s] *)
    rSpargeTemp_Td : REAL := 8.5;  (* Derivative time constant [s] *)

    (* --- ANSI/ISA-18.2 Process Alarm Variables (32 Alarms) --- *)
    bAlarmActive_1 : BOOL := FALSE;
    bAlarmAck_1 : BOOL := FALSE;
    tAlarmDebounceMs_1 : REAL := 0.0;
    iAlarmPriority_1 : INT := 2; (* 1=Low, 2=Medium, 3=High, 4=Emergency *)
    bAlarmActive_2 : BOOL := FALSE;
    bAlarmAck_2 : BOOL := FALSE;
    tAlarmDebounceMs_2 : REAL := 0.0;
    iAlarmPriority_2 : INT := 2; (* 1=Low, 2=Medium, 3=High, 4=Emergency *)
    bAlarmActive_3 : BOOL := FALSE;
    bAlarmAck_3 : BOOL := FALSE;
    tAlarmDebounceMs_3 : REAL := 0.0;
    iAlarmPriority_3 : INT := 2; (* 1=Low, 2=Medium, 3=High, 4=Emergency *)
    bAlarmActive_4 : BOOL := FALSE;
    bAlarmAck_4 : BOOL := FALSE;
    tAlarmDebounceMs_4 : REAL := 0.0;
    iAlarmPriority_4 : INT := 2; (* 1=Low, 2=Medium, 3=High, 4=Emergency *)
    bAlarmActive_5 : BOOL := FALSE;
    bAlarmAck_5 : BOOL := FALSE;
    tAlarmDebounceMs_5 : REAL := 0.0;
    iAlarmPriority_5 : INT := 2; (* 1=Low, 2=Medium, 3=High, 4=Emergency *)
    bAlarmActive_6 : BOOL := FALSE;
    bAlarmAck_6 : BOOL := FALSE;
    tAlarmDebounceMs_6 : REAL := 0.0;
    iAlarmPriority_6 : INT := 2; (* 1=Low, 2=Medium, 3=High, 4=Emergency *)
    bAlarmActive_7 : BOOL := FALSE;
    bAlarmAck_7 : BOOL := FALSE;
    tAlarmDebounceMs_7 : REAL := 0.0;
    iAlarmPriority_7 : INT := 2; (* 1=Low, 2=Medium, 3=High, 4=Emergency *)
    bAlarmActive_8 : BOOL := FALSE;
    bAlarmAck_8 : BOOL := FALSE;
    tAlarmDebounceMs_8 : REAL := 0.0;
    iAlarmPriority_8 : INT := 2; (* 1=Low, 2=Medium, 3=High, 4=Emergency *)
    bAlarmActive_9 : BOOL := FALSE;
    bAlarmAck_9 : BOOL := FALSE;
    tAlarmDebounceMs_9 : REAL := 0.0;
    iAlarmPriority_9 : INT := 2; (* 1=Low, 2=Medium, 3=High, 4=Emergency *)
    bAlarmActive_10 : BOOL := FALSE;
    bAlarmAck_10 : BOOL := FALSE;
    tAlarmDebounceMs_10 : REAL := 0.0;
    iAlarmPriority_10 : INT := 2; (* 1=Low, 2=Medium, 3=High, 4=Emergency *)
    bAlarmActive_11 : BOOL := FALSE;
    bAlarmAck_11 : BOOL := FALSE;
    tAlarmDebounceMs_11 : REAL := 0.0;
    iAlarmPriority_11 : INT := 2; (* 1=Low, 2=Medium, 3=High, 4=Emergency *)
    bAlarmActive_12 : BOOL := FALSE;
    bAlarmAck_12 : BOOL := FALSE;
    tAlarmDebounceMs_12 : REAL := 0.0;
    iAlarmPriority_12 : INT := 2; (* 1=Low, 2=Medium, 3=High, 4=Emergency *)
    bAlarmActive_13 : BOOL := FALSE;
    bAlarmAck_13 : BOOL := FALSE;
    tAlarmDebounceMs_13 : REAL := 0.0;
    iAlarmPriority_13 : INT := 2; (* 1=Low, 2=Medium, 3=High, 4=Emergency *)
    bAlarmActive_14 : BOOL := FALSE;
    bAlarmAck_14 : BOOL := FALSE;
    tAlarmDebounceMs_14 : REAL := 0.0;
    iAlarmPriority_14 : INT := 2; (* 1=Low, 2=Medium, 3=High, 4=Emergency *)
    bAlarmActive_15 : BOOL := FALSE;
    bAlarmAck_15 : BOOL := FALSE;
    tAlarmDebounceMs_15 : REAL := 0.0;
    iAlarmPriority_15 : INT := 2; (* 1=Low, 2=Medium, 3=High, 4=Emergency *)
    bAlarmActive_16 : BOOL := FALSE;
    bAlarmAck_16 : BOOL := FALSE;
    tAlarmDebounceMs_16 : REAL := 0.0;
    iAlarmPriority_16 : INT := 2; (* 1=Low, 2=Medium, 3=High, 4=Emergency *)
    bAlarmActive_17 : BOOL := FALSE;
    bAlarmAck_17 : BOOL := FALSE;
    tAlarmDebounceMs_17 : REAL := 0.0;
    iAlarmPriority_17 : INT := 2; (* 1=Low, 2=Medium, 3=High, 4=Emergency *)
    bAlarmActive_18 : BOOL := FALSE;
    bAlarmAck_18 : BOOL := FALSE;
    tAlarmDebounceMs_18 : REAL := 0.0;
    iAlarmPriority_18 : INT := 2; (* 1=Low, 2=Medium, 3=High, 4=Emergency *)
    bAlarmActive_19 : BOOL := FALSE;
    bAlarmAck_19 : BOOL := FALSE;
    tAlarmDebounceMs_19 : REAL := 0.0;
    iAlarmPriority_19 : INT := 2; (* 1=Low, 2=Medium, 3=High, 4=Emergency *)
    bAlarmActive_20 : BOOL := FALSE;
    bAlarmAck_20 : BOOL := FALSE;
    tAlarmDebounceMs_20 : REAL := 0.0;
    iAlarmPriority_20 : INT := 2; (* 1=Low, 2=Medium, 3=High, 4=Emergency *)
    bAlarmActive_21 : BOOL := FALSE;
    bAlarmAck_21 : BOOL := FALSE;
    tAlarmDebounceMs_21 : REAL := 0.0;
    iAlarmPriority_21 : INT := 2; (* 1=Low, 2=Medium, 3=High, 4=Emergency *)
    bAlarmActive_22 : BOOL := FALSE;
    bAlarmAck_22 : BOOL := FALSE;
    tAlarmDebounceMs_22 : REAL := 0.0;
    iAlarmPriority_22 : INT := 2; (* 1=Low, 2=Medium, 3=High, 4=Emergency *)
    bAlarmActive_23 : BOOL := FALSE;
    bAlarmAck_23 : BOOL := FALSE;
    tAlarmDebounceMs_23 : REAL := 0.0;
    iAlarmPriority_23 : INT := 2; (* 1=Low, 2=Medium, 3=High, 4=Emergency *)
    bAlarmActive_24 : BOOL := FALSE;
    bAlarmAck_24 : BOOL := FALSE;
    tAlarmDebounceMs_24 : REAL := 0.0;
    iAlarmPriority_24 : INT := 2; (* 1=Low, 2=Medium, 3=High, 4=Emergency *)
    bAlarmActive_25 : BOOL := FALSE;
    bAlarmAck_25 : BOOL := FALSE;
    tAlarmDebounceMs_25 : REAL := 0.0;
    iAlarmPriority_25 : INT := 2; (* 1=Low, 2=Medium, 3=High, 4=Emergency *)
    bAlarmActive_26 : BOOL := FALSE;
    bAlarmAck_26 : BOOL := FALSE;
    tAlarmDebounceMs_26 : REAL := 0.0;
    iAlarmPriority_26 : INT := 2; (* 1=Low, 2=Medium, 3=High, 4=Emergency *)
    bAlarmActive_27 : BOOL := FALSE;
    bAlarmAck_27 : BOOL := FALSE;
    tAlarmDebounceMs_27 : REAL := 0.0;
    iAlarmPriority_27 : INT := 2; (* 1=Low, 2=Medium, 3=High, 4=Emergency *)
    bAlarmActive_28 : BOOL := FALSE;
    bAlarmAck_28 : BOOL := FALSE;
    tAlarmDebounceMs_28 : REAL := 0.0;
    iAlarmPriority_28 : INT := 2; (* 1=Low, 2=Medium, 3=High, 4=Emergency *)
    bAlarmActive_29 : BOOL := FALSE;
    bAlarmAck_29 : BOOL := FALSE;
    tAlarmDebounceMs_29 : REAL := 0.0;
    iAlarmPriority_29 : INT := 2; (* 1=Low, 2=Medium, 3=High, 4=Emergency *)
    bAlarmActive_30 : BOOL := FALSE;
    bAlarmAck_30 : BOOL := FALSE;
    tAlarmDebounceMs_30 : REAL := 0.0;
    iAlarmPriority_30 : INT := 2; (* 1=Low, 2=Medium, 3=High, 4=Emergency *)
    bAlarmActive_31 : BOOL := FALSE;
    bAlarmAck_31 : BOOL := FALSE;
    tAlarmDebounceMs_31 : REAL := 0.0;
    iAlarmPriority_31 : INT := 2; (* 1=Low, 2=Medium, 3=High, 4=Emergency *)
    bAlarmActive_32 : BOOL := FALSE;
    bAlarmAck_32 : BOOL := FALSE;
    tAlarmDebounceMs_32 : REAL := 0.0;
    iAlarmPriority_32 : INT := 2; (* 1=Low, 2=Medium, 3=High, 4=Emergency *)

    (* --- ISO 13849-1 Cat 4 PL e Safety Dual-Channel Variables --- *)
    bSafety_ManwayCover_ChA_Filtered : BOOL := FALSE;
    bSafety_ManwayCover_ChB_Filtered : BOOL := FALSE;
    bSafety_ManwayCover_TripLatch : BOOL := FALSE;
    tSafety_ManwayCover_DiscTimerMs : REAL := 0.0;
    bSafety_ManwayCover_DiscrepancyFault : BOOL := FALSE;
    bSafety_EStop_ChA_Filtered : BOOL := FALSE;
    bSafety_EStop_ChB_Filtered : BOOL := FALSE;
    bSafety_EStop_TripLatch : BOOL := FALSE;
    tSafety_EStop_DiscTimerMs : REAL := 0.0;
    bSafety_EStop_DiscrepancyFault : BOOL := FALSE;
    bSafety_RakeZeroSpeed_ChA_Filtered : BOOL := FALSE;
    bSafety_RakeZeroSpeed_ChB_Filtered : BOOL := FALSE;
    bSafety_RakeZeroSpeed_TripLatch : BOOL := FALSE;
    tSafety_RakeZeroSpeed_DiscTimerMs : REAL := 0.0;
    bSafety_RakeZeroSpeed_DiscrepancyFault : BOOL := FALSE;
    bSafety_CIPIsolation_ChA_Filtered : BOOL := FALSE;
    bSafety_CIPIsolation_ChB_Filtered : BOOL := FALSE;
    bSafety_CIPIsolation_TripLatch : BOOL := FALSE;
    tSafety_CIPIsolation_DiscTimerMs : REAL := 0.0;
    bSafety_CIPIsolation_DiscrepancyFault : BOOL := FALSE;
    bSafety_PlowGateInterlock_ChA_Filtered : BOOL := FALSE;
    bSafety_PlowGateInterlock_ChB_Filtered : BOOL := FALSE;
    bSafety_PlowGateInterlock_TripLatch : BOOL := FALSE;
    tSafety_PlowGateInterlock_DiscTimerMs : REAL := 0.0;
    bSafety_PlowGateInterlock_DiscrepancyFault : BOOL := FALSE;
    bSafety_HydraulicDump_ChA_Filtered : BOOL := FALSE;
    bSafety_HydraulicDump_ChB_Filtered : BOOL := FALSE;
    bSafety_HydraulicDump_TripLatch : BOOL := FALSE;
    tSafety_HydraulicDump_DiscTimerMs : REAL := 0.0;
    bSafety_HydraulicDump_DiscrepancyFault : BOOL := FALSE;
    bSafetyMasterTripLatch : BOOL := FALSE;
    bCriticalBedVacuumTrip : BOOL := FALSE;

    (* --- Rolling 50-Brew Statistical Process Control (SPC) Buffers --- *)
    iSPC_BrewCounter : INT := 0;
    rSPC_TurbidityHistory_1 : REAL := 0.0; (* Historic brew 1 final turbidity [EBC] *)
    rSPC_DurationHistory_1 : REAL := 0.0;  (* Historic brew 1 runoff duration [min] *)
    rSPC_ExtractYieldHistory_1 : REAL := 0.0; (* Historic brew 1 extract yield [%] *)
    rSPC_TurbidityHistory_2 : REAL := 0.0; (* Historic brew 2 final turbidity [EBC] *)
    rSPC_DurationHistory_2 : REAL := 0.0;  (* Historic brew 2 runoff duration [min] *)
    rSPC_ExtractYieldHistory_2 : REAL := 0.0; (* Historic brew 2 extract yield [%] *)
    rSPC_TurbidityHistory_3 : REAL := 0.0; (* Historic brew 3 final turbidity [EBC] *)
    rSPC_DurationHistory_3 : REAL := 0.0;  (* Historic brew 3 runoff duration [min] *)
    rSPC_ExtractYieldHistory_3 : REAL := 0.0; (* Historic brew 3 extract yield [%] *)
    rSPC_TurbidityHistory_4 : REAL := 0.0; (* Historic brew 4 final turbidity [EBC] *)
    rSPC_DurationHistory_4 : REAL := 0.0;  (* Historic brew 4 runoff duration [min] *)
    rSPC_ExtractYieldHistory_4 : REAL := 0.0; (* Historic brew 4 extract yield [%] *)
    rSPC_TurbidityHistory_5 : REAL := 0.0; (* Historic brew 5 final turbidity [EBC] *)
    rSPC_DurationHistory_5 : REAL := 0.0;  (* Historic brew 5 runoff duration [min] *)
    rSPC_ExtractYieldHistory_5 : REAL := 0.0; (* Historic brew 5 extract yield [%] *)
    rSPC_TurbidityHistory_6 : REAL := 0.0; (* Historic brew 6 final turbidity [EBC] *)
    rSPC_DurationHistory_6 : REAL := 0.0;  (* Historic brew 6 runoff duration [min] *)
    rSPC_ExtractYieldHistory_6 : REAL := 0.0; (* Historic brew 6 extract yield [%] *)
    rSPC_TurbidityHistory_7 : REAL := 0.0; (* Historic brew 7 final turbidity [EBC] *)
    rSPC_DurationHistory_7 : REAL := 0.0;  (* Historic brew 7 runoff duration [min] *)
    rSPC_ExtractYieldHistory_7 : REAL := 0.0; (* Historic brew 7 extract yield [%] *)
    rSPC_TurbidityHistory_8 : REAL := 0.0; (* Historic brew 8 final turbidity [EBC] *)
    rSPC_DurationHistory_8 : REAL := 0.0;  (* Historic brew 8 runoff duration [min] *)
    rSPC_ExtractYieldHistory_8 : REAL := 0.0; (* Historic brew 8 extract yield [%] *)
    rSPC_TurbidityHistory_9 : REAL := 0.0; (* Historic brew 9 final turbidity [EBC] *)
    rSPC_DurationHistory_9 : REAL := 0.0;  (* Historic brew 9 runoff duration [min] *)
    rSPC_ExtractYieldHistory_9 : REAL := 0.0; (* Historic brew 9 extract yield [%] *)
    rSPC_TurbidityHistory_10 : REAL := 0.0; (* Historic brew 10 final turbidity [EBC] *)
    rSPC_DurationHistory_10 : REAL := 0.0;  (* Historic brew 10 runoff duration [min] *)
    rSPC_ExtractYieldHistory_10 : REAL := 0.0; (* Historic brew 10 extract yield [%] *)
    rSPC_TurbidityHistory_11 : REAL := 0.0; (* Historic brew 11 final turbidity [EBC] *)
    rSPC_DurationHistory_11 : REAL := 0.0;  (* Historic brew 11 runoff duration [min] *)
    rSPC_ExtractYieldHistory_11 : REAL := 0.0; (* Historic brew 11 extract yield [%] *)
    rSPC_TurbidityHistory_12 : REAL := 0.0; (* Historic brew 12 final turbidity [EBC] *)
    rSPC_DurationHistory_12 : REAL := 0.0;  (* Historic brew 12 runoff duration [min] *)
    rSPC_ExtractYieldHistory_12 : REAL := 0.0; (* Historic brew 12 extract yield [%] *)
    rSPC_TurbidityHistory_13 : REAL := 0.0; (* Historic brew 13 final turbidity [EBC] *)
    rSPC_DurationHistory_13 : REAL := 0.0;  (* Historic brew 13 runoff duration [min] *)
    rSPC_ExtractYieldHistory_13 : REAL := 0.0; (* Historic brew 13 extract yield [%] *)
    rSPC_TurbidityHistory_14 : REAL := 0.0; (* Historic brew 14 final turbidity [EBC] *)
    rSPC_DurationHistory_14 : REAL := 0.0;  (* Historic brew 14 runoff duration [min] *)
    rSPC_ExtractYieldHistory_14 : REAL := 0.0; (* Historic brew 14 extract yield [%] *)
    rSPC_TurbidityHistory_15 : REAL := 0.0; (* Historic brew 15 final turbidity [EBC] *)
    rSPC_DurationHistory_15 : REAL := 0.0;  (* Historic brew 15 runoff duration [min] *)
    rSPC_ExtractYieldHistory_15 : REAL := 0.0; (* Historic brew 15 extract yield [%] *)
    rSPC_TurbidityHistory_16 : REAL := 0.0; (* Historic brew 16 final turbidity [EBC] *)
    rSPC_DurationHistory_16 : REAL := 0.0;  (* Historic brew 16 runoff duration [min] *)
    rSPC_ExtractYieldHistory_16 : REAL := 0.0; (* Historic brew 16 extract yield [%] *)
    rSPC_TurbidityHistory_17 : REAL := 0.0; (* Historic brew 17 final turbidity [EBC] *)
    rSPC_DurationHistory_17 : REAL := 0.0;  (* Historic brew 17 runoff duration [min] *)
    rSPC_ExtractYieldHistory_17 : REAL := 0.0; (* Historic brew 17 extract yield [%] *)
    rSPC_TurbidityHistory_18 : REAL := 0.0; (* Historic brew 18 final turbidity [EBC] *)
    rSPC_DurationHistory_18 : REAL := 0.0;  (* Historic brew 18 runoff duration [min] *)
    rSPC_ExtractYieldHistory_18 : REAL := 0.0; (* Historic brew 18 extract yield [%] *)
    rSPC_TurbidityHistory_19 : REAL := 0.0; (* Historic brew 19 final turbidity [EBC] *)
    rSPC_DurationHistory_19 : REAL := 0.0;  (* Historic brew 19 runoff duration [min] *)
    rSPC_ExtractYieldHistory_19 : REAL := 0.0; (* Historic brew 19 extract yield [%] *)
    rSPC_TurbidityHistory_20 : REAL := 0.0; (* Historic brew 20 final turbidity [EBC] *)
    rSPC_DurationHistory_20 : REAL := 0.0;  (* Historic brew 20 runoff duration [min] *)
    rSPC_ExtractYieldHistory_20 : REAL := 0.0; (* Historic brew 20 extract yield [%] *)
    rSPC_TurbidityHistory_21 : REAL := 0.0; (* Historic brew 21 final turbidity [EBC] *)
    rSPC_DurationHistory_21 : REAL := 0.0;  (* Historic brew 21 runoff duration [min] *)
    rSPC_ExtractYieldHistory_21 : REAL := 0.0; (* Historic brew 21 extract yield [%] *)
    rSPC_TurbidityHistory_22 : REAL := 0.0; (* Historic brew 22 final turbidity [EBC] *)
    rSPC_DurationHistory_22 : REAL := 0.0;  (* Historic brew 22 runoff duration [min] *)
    rSPC_ExtractYieldHistory_22 : REAL := 0.0; (* Historic brew 22 extract yield [%] *)
    rSPC_TurbidityHistory_23 : REAL := 0.0; (* Historic brew 23 final turbidity [EBC] *)
    rSPC_DurationHistory_23 : REAL := 0.0;  (* Historic brew 23 runoff duration [min] *)
    rSPC_ExtractYieldHistory_23 : REAL := 0.0; (* Historic brew 23 extract yield [%] *)
    rSPC_TurbidityHistory_24 : REAL := 0.0; (* Historic brew 24 final turbidity [EBC] *)
    rSPC_DurationHistory_24 : REAL := 0.0;  (* Historic brew 24 runoff duration [min] *)
    rSPC_ExtractYieldHistory_24 : REAL := 0.0; (* Historic brew 24 extract yield [%] *)
    rSPC_TurbidityHistory_25 : REAL := 0.0; (* Historic brew 25 final turbidity [EBC] *)
    rSPC_DurationHistory_25 : REAL := 0.0;  (* Historic brew 25 runoff duration [min] *)
    rSPC_ExtractYieldHistory_25 : REAL := 0.0; (* Historic brew 25 extract yield [%] *)
    rSPC_TurbidityHistory_26 : REAL := 0.0; (* Historic brew 26 final turbidity [EBC] *)
    rSPC_DurationHistory_26 : REAL := 0.0;  (* Historic brew 26 runoff duration [min] *)
    rSPC_ExtractYieldHistory_26 : REAL := 0.0; (* Historic brew 26 extract yield [%] *)
    rSPC_TurbidityHistory_27 : REAL := 0.0; (* Historic brew 27 final turbidity [EBC] *)
    rSPC_DurationHistory_27 : REAL := 0.0;  (* Historic brew 27 runoff duration [min] *)
    rSPC_ExtractYieldHistory_27 : REAL := 0.0; (* Historic brew 27 extract yield [%] *)
    rSPC_TurbidityHistory_28 : REAL := 0.0; (* Historic brew 28 final turbidity [EBC] *)
    rSPC_DurationHistory_28 : REAL := 0.0;  (* Historic brew 28 runoff duration [min] *)
    rSPC_ExtractYieldHistory_28 : REAL := 0.0; (* Historic brew 28 extract yield [%] *)
    rSPC_TurbidityHistory_29 : REAL := 0.0; (* Historic brew 29 final turbidity [EBC] *)
    rSPC_DurationHistory_29 : REAL := 0.0;  (* Historic brew 29 runoff duration [min] *)
    rSPC_ExtractYieldHistory_29 : REAL := 0.0; (* Historic brew 29 extract yield [%] *)
    rSPC_TurbidityHistory_30 : REAL := 0.0; (* Historic brew 30 final turbidity [EBC] *)
    rSPC_DurationHistory_30 : REAL := 0.0;  (* Historic brew 30 runoff duration [min] *)
    rSPC_ExtractYieldHistory_30 : REAL := 0.0; (* Historic brew 30 extract yield [%] *)
    rSPC_TurbidityHistory_31 : REAL := 0.0; (* Historic brew 31 final turbidity [EBC] *)
    rSPC_DurationHistory_31 : REAL := 0.0;  (* Historic brew 31 runoff duration [min] *)
    rSPC_ExtractYieldHistory_31 : REAL := 0.0; (* Historic brew 31 extract yield [%] *)
    rSPC_TurbidityHistory_32 : REAL := 0.0; (* Historic brew 32 final turbidity [EBC] *)
    rSPC_DurationHistory_32 : REAL := 0.0;  (* Historic brew 32 runoff duration [min] *)
    rSPC_ExtractYieldHistory_32 : REAL := 0.0; (* Historic brew 32 extract yield [%] *)
    rSPC_TurbidityHistory_33 : REAL := 0.0; (* Historic brew 33 final turbidity [EBC] *)
    rSPC_DurationHistory_33 : REAL := 0.0;  (* Historic brew 33 runoff duration [min] *)
    rSPC_ExtractYieldHistory_33 : REAL := 0.0; (* Historic brew 33 extract yield [%] *)
    rSPC_TurbidityHistory_34 : REAL := 0.0; (* Historic brew 34 final turbidity [EBC] *)
    rSPC_DurationHistory_34 : REAL := 0.0;  (* Historic brew 34 runoff duration [min] *)
    rSPC_ExtractYieldHistory_34 : REAL := 0.0; (* Historic brew 34 extract yield [%] *)
    rSPC_TurbidityHistory_35 : REAL := 0.0; (* Historic brew 35 final turbidity [EBC] *)
    rSPC_DurationHistory_35 : REAL := 0.0;  (* Historic brew 35 runoff duration [min] *)
    rSPC_ExtractYieldHistory_35 : REAL := 0.0; (* Historic brew 35 extract yield [%] *)
    rSPC_TurbidityHistory_36 : REAL := 0.0; (* Historic brew 36 final turbidity [EBC] *)
    rSPC_DurationHistory_36 : REAL := 0.0;  (* Historic brew 36 runoff duration [min] *)
    rSPC_ExtractYieldHistory_36 : REAL := 0.0; (* Historic brew 36 extract yield [%] *)
    rSPC_TurbidityHistory_37 : REAL := 0.0; (* Historic brew 37 final turbidity [EBC] *)
    rSPC_DurationHistory_37 : REAL := 0.0;  (* Historic brew 37 runoff duration [min] *)
    rSPC_ExtractYieldHistory_37 : REAL := 0.0; (* Historic brew 37 extract yield [%] *)
    rSPC_TurbidityHistory_38 : REAL := 0.0; (* Historic brew 38 final turbidity [EBC] *)
    rSPC_DurationHistory_38 : REAL := 0.0;  (* Historic brew 38 runoff duration [min] *)
    rSPC_ExtractYieldHistory_38 : REAL := 0.0; (* Historic brew 38 extract yield [%] *)
    rSPC_TurbidityHistory_39 : REAL := 0.0; (* Historic brew 39 final turbidity [EBC] *)
    rSPC_DurationHistory_39 : REAL := 0.0;  (* Historic brew 39 runoff duration [min] *)
    rSPC_ExtractYieldHistory_39 : REAL := 0.0; (* Historic brew 39 extract yield [%] *)
    rSPC_TurbidityHistory_40 : REAL := 0.0; (* Historic brew 40 final turbidity [EBC] *)
    rSPC_DurationHistory_40 : REAL := 0.0;  (* Historic brew 40 runoff duration [min] *)
    rSPC_ExtractYieldHistory_40 : REAL := 0.0; (* Historic brew 40 extract yield [%] *)
    rSPC_TurbidityHistory_41 : REAL := 0.0; (* Historic brew 41 final turbidity [EBC] *)
    rSPC_DurationHistory_41 : REAL := 0.0;  (* Historic brew 41 runoff duration [min] *)
    rSPC_ExtractYieldHistory_41 : REAL := 0.0; (* Historic brew 41 extract yield [%] *)
    rSPC_TurbidityHistory_42 : REAL := 0.0; (* Historic brew 42 final turbidity [EBC] *)
    rSPC_DurationHistory_42 : REAL := 0.0;  (* Historic brew 42 runoff duration [min] *)
    rSPC_ExtractYieldHistory_42 : REAL := 0.0; (* Historic brew 42 extract yield [%] *)
    rSPC_TurbidityHistory_43 : REAL := 0.0; (* Historic brew 43 final turbidity [EBC] *)
    rSPC_DurationHistory_43 : REAL := 0.0;  (* Historic brew 43 runoff duration [min] *)
    rSPC_ExtractYieldHistory_43 : REAL := 0.0; (* Historic brew 43 extract yield [%] *)
    rSPC_TurbidityHistory_44 : REAL := 0.0; (* Historic brew 44 final turbidity [EBC] *)
    rSPC_DurationHistory_44 : REAL := 0.0;  (* Historic brew 44 runoff duration [min] *)
    rSPC_ExtractYieldHistory_44 : REAL := 0.0; (* Historic brew 44 extract yield [%] *)
    rSPC_TurbidityHistory_45 : REAL := 0.0; (* Historic brew 45 final turbidity [EBC] *)
    rSPC_DurationHistory_45 : REAL := 0.0;  (* Historic brew 45 runoff duration [min] *)
    rSPC_ExtractYieldHistory_45 : REAL := 0.0; (* Historic brew 45 extract yield [%] *)
    rSPC_TurbidityHistory_46 : REAL := 0.0; (* Historic brew 46 final turbidity [EBC] *)
    rSPC_DurationHistory_46 : REAL := 0.0;  (* Historic brew 46 runoff duration [min] *)
    rSPC_ExtractYieldHistory_46 : REAL := 0.0; (* Historic brew 46 extract yield [%] *)
    rSPC_TurbidityHistory_47 : REAL := 0.0; (* Historic brew 47 final turbidity [EBC] *)
    rSPC_DurationHistory_47 : REAL := 0.0;  (* Historic brew 47 runoff duration [min] *)
    rSPC_ExtractYieldHistory_47 : REAL := 0.0; (* Historic brew 47 extract yield [%] *)
    rSPC_TurbidityHistory_48 : REAL := 0.0; (* Historic brew 48 final turbidity [EBC] *)
    rSPC_DurationHistory_48 : REAL := 0.0;  (* Historic brew 48 runoff duration [min] *)
    rSPC_ExtractYieldHistory_48 : REAL := 0.0; (* Historic brew 48 extract yield [%] *)
    rSPC_TurbidityHistory_49 : REAL := 0.0; (* Historic brew 49 final turbidity [EBC] *)
    rSPC_DurationHistory_49 : REAL := 0.0;  (* Historic brew 49 runoff duration [min] *)
    rSPC_ExtractYieldHistory_49 : REAL := 0.0; (* Historic brew 49 extract yield [%] *)
    rSPC_TurbidityHistory_50 : REAL := 0.0; (* Historic brew 50 final turbidity [EBC] *)
    rSPC_DurationHistory_50 : REAL := 0.0;  (* Historic brew 50 runoff duration [min] *)
    rSPC_ExtractYieldHistory_50 : REAL := 0.0; (* Historic brew 50 extract yield [%] *)
    rSPC_Turbidity_Mean : REAL := 8.2;
    rSPC_Turbidity_Variance : REAL := 1.4;
    rSPC_Turbidity_StdDev : REAL := 1.18;
    rSPC_Turbidity_Cp : REAL := 1.42;
    rSPC_Turbidity_Cpk : REAL := 1.38;
    rSPC_Duration_Mean : REAL := 92.5;
    rSPC_Duration_StdDev : REAL := 4.2;
    rSPC_Duration_Cpk : REAL := 1.45;
    rSPC_Yield_Mean : REAL := 78.4;
    rSPC_Yield_StdDev : REAL := 0.85;
    rSPC_Yield_Cpk : REAL := 1.52;
END_VAR

(* ==================================================================================================================== *)
(* PHASE 1: MULTI-CHANNEL 2oo3 TMR SENSOR VOTING WITH DISCREPANCY TIMERS & BUMPLESS DEGRADATION                         *)
(* ==================================================================================================================== *)

(* -------------------------------------------------------------------------------------------------------------------- *)
(* Triad: DiffPress [mbar] — 2oo3 TMR Voting Logic with Pairwise Discrepancy & Health Tracking *)
(* -------------------------------------------------------------------------------------------------------------------- *)
(* Step 1.1: Range Validation for Channels A, B, C *)
IF (rDiffPress_Transmitter_A < 0.0) OR (rDiffPress_Transmitter_A > 300.0) THEN
    rDiffPress_Transmitter_A_Valid := FALSE;
END_IF;
IF (rDiffPress_Transmitter_B < 0.0) OR (rDiffPress_Transmitter_B > 300.0) THEN
    rDiffPress_Transmitter_B_Valid := FALSE;
END_IF;
IF (rDiffPress_Transmitter_C < 0.0) OR (rDiffPress_Transmitter_C > 300.0) THEN
    rDiffPress_Transmitter_C_Valid := FALSE;
END_IF;

(* Step 1.2: Pairwise Absolute Deviation Calculation *)
rTMR_DiffPress_Dev_AB := ABS(rDiffPress_Transmitter_A - rDiffPress_Transmitter_B);
rTMR_DiffPress_Dev_BC := ABS(rDiffPress_Transmitter_B - rDiffPress_Transmitter_C);
rTMR_DiffPress_Dev_CA := ABS(rDiffPress_Transmitter_C - rDiffPress_Transmitter_A);

(* Step 1.3: Pairwise Discrepancy Integration Timers *)
IF (rTMR_DiffPress_Dev_AB > 12.0) AND rDiffPress_Transmitter_A_Valid AND rDiffPress_Transmitter_B_Valid THEN
    tTMR_DiffPress_DiscTimer_AB_Ms := tTMR_DiffPress_DiscTimer_AB_Ms + rPLCScanCycleTimeMs;
    IF (tTMR_DiffPress_DiscTimer_AB_Ms >= 500.0) THEN
        bTMR_DiffPress_Discrepancy_AB := TRUE;
    END_IF;
ELSE
    tTMR_DiffPress_DiscTimer_AB_Ms := MAX(0.0, tTMR_DiffPress_DiscTimer_AB_Ms - (rPLCScanCycleTimeMs * 0.5));
    bTMR_DiffPress_Discrepancy_AB := FALSE;
END_IF;

IF (rTMR_DiffPress_Dev_BC > 12.0) AND rDiffPress_Transmitter_B_Valid AND rDiffPress_Transmitter_C_Valid THEN
    tTMR_DiffPress_DiscTimer_BC_Ms := tTMR_DiffPress_DiscTimer_BC_Ms + rPLCScanCycleTimeMs;
    IF (tTMR_DiffPress_DiscTimer_BC_Ms >= 500.0) THEN
        bTMR_DiffPress_Discrepancy_BC := TRUE;
    END_IF;
ELSE
    tTMR_DiffPress_DiscTimer_BC_Ms := MAX(0.0, tTMR_DiffPress_DiscTimer_BC_Ms - (rPLCScanCycleTimeMs * 0.5));
    bTMR_DiffPress_Discrepancy_BC := FALSE;
END_IF;

IF (rTMR_DiffPress_Dev_CA > 12.0) AND rDiffPress_Transmitter_C_Valid AND rDiffPress_Transmitter_A_Valid THEN
    tTMR_DiffPress_DiscTimer_CA_Ms := tTMR_DiffPress_DiscTimer_CA_Ms + rPLCScanCycleTimeMs;
    IF (tTMR_DiffPress_DiscTimer_CA_Ms >= 500.0) THEN
        bTMR_DiffPress_Discrepancy_CA := TRUE;
    END_IF;
ELSE
    tTMR_DiffPress_DiscTimer_CA_Ms := MAX(0.0, tTMR_DiffPress_DiscTimer_CA_Ms - (rPLCScanCycleTimeMs * 0.5));
    bTMR_DiffPress_Discrepancy_CA := FALSE;
END_IF;

(* Step 1.4: 2oo3 Median Voting & Bumpless Degradation Logic *)
IF (rDiffPress_Transmitter_A_Valid AND rDiffPress_Transmitter_B_Valid AND rDiffPress_Transmitter_C_Valid) THEN
    (* All 3 Channels Healthy: Exact Median Calculation *)
    iTMR_DiffPress_HealthStatus := 3;
    IF ((rDiffPress_Transmitter_A >= rDiffPress_Transmitter_B) AND (rDiffPress_Transmitter_A <= rDiffPress_Transmitter_C)) OR ((rDiffPress_Transmitter_A <= rDiffPress_Transmitter_B) AND (rDiffPress_Transmitter_A >= rDiffPress_Transmitter_C)) THEN
        rVotedDiffPress_Mbar := rDiffPress_Transmitter_A;
    ELSIF ((rDiffPress_Transmitter_B >= rDiffPress_Transmitter_A) AND (rDiffPress_Transmitter_B <= rDiffPress_Transmitter_C)) OR ((rDiffPress_Transmitter_B <= rDiffPress_Transmitter_A) AND (rDiffPress_Transmitter_B >= rDiffPress_Transmitter_C)) THEN
        rVotedDiffPress_Mbar := rDiffPress_Transmitter_B;
    ELSE
        rVotedDiffPress_Mbar := rDiffPress_Transmitter_C;
    END_IF;
ELSIF (rDiffPress_Transmitter_A_Valid AND rDiffPress_Transmitter_B_Valid AND NOT rDiffPress_Transmitter_C_Valid) THEN
    (* Degraded 2oo2: Channels A & B Valid *)
    iTMR_DiffPress_HealthStatus := 2;
    rVotedDiffPress_Mbar := (rDiffPress_Transmitter_A + rDiffPress_Transmitter_B) * 0.5;
ELSIF (rDiffPress_Transmitter_B_Valid AND rDiffPress_Transmitter_C_Valid AND NOT rDiffPress_Transmitter_A_Valid) THEN
    (* Degraded 2oo2: Channels B & C Valid *)
    iTMR_DiffPress_HealthStatus := 2;
    rVotedDiffPress_Mbar := (rDiffPress_Transmitter_B + rDiffPress_Transmitter_C) * 0.5;
ELSIF (rDiffPress_Transmitter_A_Valid AND rDiffPress_Transmitter_C_Valid AND NOT rDiffPress_Transmitter_B_Valid) THEN
    (* Degraded 2oo2: Channels A & C Valid *)
    iTMR_DiffPress_HealthStatus := 2;
    rVotedDiffPress_Mbar := (rDiffPress_Transmitter_A + rDiffPress_Transmitter_C) * 0.5;
ELSIF (rDiffPress_Transmitter_A_Valid AND NOT rDiffPress_Transmitter_B_Valid AND NOT rDiffPress_Transmitter_C_Valid) THEN
    (* Single Channel Mode: Channel A Valid *)
    iTMR_DiffPress_HealthStatus := 1;
    rVotedDiffPress_Mbar := rDiffPress_Transmitter_A;
ELSIF (rDiffPress_Transmitter_B_Valid AND NOT rDiffPress_Transmitter_A_Valid AND NOT rDiffPress_Transmitter_C_Valid) THEN
    (* Single Channel Mode: Channel B Valid *)
    iTMR_DiffPress_HealthStatus := 1;
    rVotedDiffPress_Mbar := rDiffPress_Transmitter_B;
ELSIF (rDiffPress_Transmitter_C_Valid AND NOT rDiffPress_Transmitter_A_Valid AND NOT rDiffPress_Transmitter_B_Valid) THEN
    (* Single Channel Mode: Channel C Valid *)
    iTMR_DiffPress_HealthStatus := 1;
    rVotedDiffPress_Mbar := rDiffPress_Transmitter_C;
ELSE
    (* All Channels Failed: Critical Fail Freeze & Alarm Latch *)
    iTMR_DiffPress_HealthStatus := 0;
END_IF;

(* Step 1.5: Calibration Drift Tracking Relative to Voted Master *)
IF (rDiffPress_Transmitter_A_Valid) THEN
    rTMR_DiffPress_CalDrift_A := (0.995 * rTMR_DiffPress_CalDrift_A) + (0.005 * (rDiffPress_Transmitter_A - rVotedDiffPress_Mbar));
END_IF;
IF (rDiffPress_Transmitter_B_Valid) THEN
    rTMR_DiffPress_CalDrift_B := (0.995 * rTMR_DiffPress_CalDrift_B) + (0.005 * (rDiffPress_Transmitter_B - rVotedDiffPress_Mbar));
END_IF;
IF (rDiffPress_Transmitter_C_Valid) THEN
    rTMR_DiffPress_CalDrift_C := (0.995 * rTMR_DiffPress_CalDrift_C) + (0.005 * (rDiffPress_Transmitter_C - rVotedDiffPress_Mbar));
END_IF;

(* -------------------------------------------------------------------------------------------------------------------- *)
(* Triad: SpargeTemp [deg C] — 2oo3 TMR Voting Logic with Pairwise Discrepancy & Health Tracking *)
(* -------------------------------------------------------------------------------------------------------------------- *)
(* Step 1.1: Range Validation for Channels A, B, C *)
IF (rSpargeTemp_Sensor_A < 10.0) OR (rSpargeTemp_Sensor_A > 95.0) THEN
    rSpargeTemp_Sensor_A_Valid := FALSE;
END_IF;
IF (rSpargeTemp_Sensor_B < 10.0) OR (rSpargeTemp_Sensor_B > 95.0) THEN
    rSpargeTemp_Sensor_B_Valid := FALSE;
END_IF;
IF (rSpargeTemp_Sensor_C < 10.0) OR (rSpargeTemp_Sensor_C > 95.0) THEN
    rSpargeTemp_Sensor_C_Valid := FALSE;
END_IF;

(* Step 1.2: Pairwise Absolute Deviation Calculation *)
rTMR_SpargeTemp_Dev_AB := ABS(rSpargeTemp_Sensor_A - rSpargeTemp_Sensor_B);
rTMR_SpargeTemp_Dev_BC := ABS(rSpargeTemp_Sensor_B - rSpargeTemp_Sensor_C);
rTMR_SpargeTemp_Dev_CA := ABS(rSpargeTemp_Sensor_C - rSpargeTemp_Sensor_A);

(* Step 1.3: Pairwise Discrepancy Integration Timers *)
IF (rTMR_SpargeTemp_Dev_AB > 1.5) AND rSpargeTemp_Sensor_A_Valid AND rSpargeTemp_Sensor_B_Valid THEN
    tTMR_SpargeTemp_DiscTimer_AB_Ms := tTMR_SpargeTemp_DiscTimer_AB_Ms + rPLCScanCycleTimeMs;
    IF (tTMR_SpargeTemp_DiscTimer_AB_Ms >= 800.0) THEN
        bTMR_SpargeTemp_Discrepancy_AB := TRUE;
    END_IF;
ELSE
    tTMR_SpargeTemp_DiscTimer_AB_Ms := MAX(0.0, tTMR_SpargeTemp_DiscTimer_AB_Ms - (rPLCScanCycleTimeMs * 0.5));
    bTMR_SpargeTemp_Discrepancy_AB := FALSE;
END_IF;

IF (rTMR_SpargeTemp_Dev_BC > 1.5) AND rSpargeTemp_Sensor_B_Valid AND rSpargeTemp_Sensor_C_Valid THEN
    tTMR_SpargeTemp_DiscTimer_BC_Ms := tTMR_SpargeTemp_DiscTimer_BC_Ms + rPLCScanCycleTimeMs;
    IF (tTMR_SpargeTemp_DiscTimer_BC_Ms >= 800.0) THEN
        bTMR_SpargeTemp_Discrepancy_BC := TRUE;
    END_IF;
ELSE
    tTMR_SpargeTemp_DiscTimer_BC_Ms := MAX(0.0, tTMR_SpargeTemp_DiscTimer_BC_Ms - (rPLCScanCycleTimeMs * 0.5));
    bTMR_SpargeTemp_Discrepancy_BC := FALSE;
END_IF;

IF (rTMR_SpargeTemp_Dev_CA > 1.5) AND rSpargeTemp_Sensor_C_Valid AND rSpargeTemp_Sensor_A_Valid THEN
    tTMR_SpargeTemp_DiscTimer_CA_Ms := tTMR_SpargeTemp_DiscTimer_CA_Ms + rPLCScanCycleTimeMs;
    IF (tTMR_SpargeTemp_DiscTimer_CA_Ms >= 800.0) THEN
        bTMR_SpargeTemp_Discrepancy_CA := TRUE;
    END_IF;
ELSE
    tTMR_SpargeTemp_DiscTimer_CA_Ms := MAX(0.0, tTMR_SpargeTemp_DiscTimer_CA_Ms - (rPLCScanCycleTimeMs * 0.5));
    bTMR_SpargeTemp_Discrepancy_CA := FALSE;
END_IF;

(* Step 1.4: 2oo3 Median Voting & Bumpless Degradation Logic *)
IF (rSpargeTemp_Sensor_A_Valid AND rSpargeTemp_Sensor_B_Valid AND rSpargeTemp_Sensor_C_Valid) THEN
    (* All 3 Channels Healthy: Exact Median Calculation *)
    iTMR_SpargeTemp_HealthStatus := 3;
    IF ((rSpargeTemp_Sensor_A >= rSpargeTemp_Sensor_B) AND (rSpargeTemp_Sensor_A <= rSpargeTemp_Sensor_C)) OR ((rSpargeTemp_Sensor_A <= rSpargeTemp_Sensor_B) AND (rSpargeTemp_Sensor_A >= rSpargeTemp_Sensor_C)) THEN
        rVotedSpargeTemp_DegC := rSpargeTemp_Sensor_A;
    ELSIF ((rSpargeTemp_Sensor_B >= rSpargeTemp_Sensor_A) AND (rSpargeTemp_Sensor_B <= rSpargeTemp_Sensor_C)) OR ((rSpargeTemp_Sensor_B <= rSpargeTemp_Sensor_A) AND (rSpargeTemp_Sensor_B >= rSpargeTemp_Sensor_C)) THEN
        rVotedSpargeTemp_DegC := rSpargeTemp_Sensor_B;
    ELSE
        rVotedSpargeTemp_DegC := rSpargeTemp_Sensor_C;
    END_IF;
ELSIF (rSpargeTemp_Sensor_A_Valid AND rSpargeTemp_Sensor_B_Valid AND NOT rSpargeTemp_Sensor_C_Valid) THEN
    (* Degraded 2oo2: Channels A & B Valid *)
    iTMR_SpargeTemp_HealthStatus := 2;
    rVotedSpargeTemp_DegC := (rSpargeTemp_Sensor_A + rSpargeTemp_Sensor_B) * 0.5;
ELSIF (rSpargeTemp_Sensor_B_Valid AND rSpargeTemp_Sensor_C_Valid AND NOT rSpargeTemp_Sensor_A_Valid) THEN
    (* Degraded 2oo2: Channels B & C Valid *)
    iTMR_SpargeTemp_HealthStatus := 2;
    rVotedSpargeTemp_DegC := (rSpargeTemp_Sensor_B + rSpargeTemp_Sensor_C) * 0.5;
ELSIF (rSpargeTemp_Sensor_A_Valid AND rSpargeTemp_Sensor_C_Valid AND NOT rSpargeTemp_Sensor_B_Valid) THEN
    (* Degraded 2oo2: Channels A & C Valid *)
    iTMR_SpargeTemp_HealthStatus := 2;
    rVotedSpargeTemp_DegC := (rSpargeTemp_Sensor_A + rSpargeTemp_Sensor_C) * 0.5;
ELSIF (rSpargeTemp_Sensor_A_Valid AND NOT rSpargeTemp_Sensor_B_Valid AND NOT rSpargeTemp_Sensor_C_Valid) THEN
    (* Single Channel Mode: Channel A Valid *)
    iTMR_SpargeTemp_HealthStatus := 1;
    rVotedSpargeTemp_DegC := rSpargeTemp_Sensor_A;
ELSIF (rSpargeTemp_Sensor_B_Valid AND NOT rSpargeTemp_Sensor_A_Valid AND NOT rSpargeTemp_Sensor_C_Valid) THEN
    (* Single Channel Mode: Channel B Valid *)
    iTMR_SpargeTemp_HealthStatus := 1;
    rVotedSpargeTemp_DegC := rSpargeTemp_Sensor_B;
ELSIF (rSpargeTemp_Sensor_C_Valid AND NOT rSpargeTemp_Sensor_A_Valid AND NOT rSpargeTemp_Sensor_B_Valid) THEN
    (* Single Channel Mode: Channel C Valid *)
    iTMR_SpargeTemp_HealthStatus := 1;
    rVotedSpargeTemp_DegC := rSpargeTemp_Sensor_C;
ELSE
    (* All Channels Failed: Critical Fail Freeze & Alarm Latch *)
    iTMR_SpargeTemp_HealthStatus := 0;
END_IF;

(* Step 1.5: Calibration Drift Tracking Relative to Voted Master *)
IF (rSpargeTemp_Sensor_A_Valid) THEN
    rTMR_SpargeTemp_CalDrift_A := (0.995 * rTMR_SpargeTemp_CalDrift_A) + (0.005 * (rSpargeTemp_Sensor_A - rVotedSpargeTemp_DegC));
END_IF;
IF (rSpargeTemp_Sensor_B_Valid) THEN
    rTMR_SpargeTemp_CalDrift_B := (0.995 * rTMR_SpargeTemp_CalDrift_B) + (0.005 * (rSpargeTemp_Sensor_B - rVotedSpargeTemp_DegC));
END_IF;
IF (rSpargeTemp_Sensor_C_Valid) THEN
    rTMR_SpargeTemp_CalDrift_C := (0.995 * rTMR_SpargeTemp_CalDrift_C) + (0.005 * (rSpargeTemp_Sensor_C - rVotedSpargeTemp_DegC));
END_IF;

(* -------------------------------------------------------------------------------------------------------------------- *)
(* Triad: RunoffFlow [hL/h] — 2oo3 TMR Voting Logic with Pairwise Discrepancy & Health Tracking *)
(* -------------------------------------------------------------------------------------------------------------------- *)
(* Step 1.1: Range Validation for Channels A, B, C *)
IF (rRunoffFlow_Sensor_A < 0.0) OR (rRunoffFlow_Sensor_A > 800.0) THEN
    rRunoffFlow_Sensor_A_Valid := FALSE;
END_IF;
IF (rRunoffFlow_Sensor_B < 0.0) OR (rRunoffFlow_Sensor_B > 800.0) THEN
    rRunoffFlow_Sensor_B_Valid := FALSE;
END_IF;
IF (rRunoffFlow_Sensor_C < 0.0) OR (rRunoffFlow_Sensor_C > 800.0) THEN
    rRunoffFlow_Sensor_C_Valid := FALSE;
END_IF;

(* Step 1.2: Pairwise Absolute Deviation Calculation *)
rTMR_RunoffFlow_Dev_AB := ABS(rRunoffFlow_Sensor_A - rRunoffFlow_Sensor_B);
rTMR_RunoffFlow_Dev_BC := ABS(rRunoffFlow_Sensor_B - rRunoffFlow_Sensor_C);
rTMR_RunoffFlow_Dev_CA := ABS(rRunoffFlow_Sensor_C - rRunoffFlow_Sensor_A);

(* Step 1.3: Pairwise Discrepancy Integration Timers *)
IF (rTMR_RunoffFlow_Dev_AB > 25.0) AND rRunoffFlow_Sensor_A_Valid AND rRunoffFlow_Sensor_B_Valid THEN
    tTMR_RunoffFlow_DiscTimer_AB_Ms := tTMR_RunoffFlow_DiscTimer_AB_Ms + rPLCScanCycleTimeMs;
    IF (tTMR_RunoffFlow_DiscTimer_AB_Ms >= 600.0) THEN
        bTMR_RunoffFlow_Discrepancy_AB := TRUE;
    END_IF;
ELSE
    tTMR_RunoffFlow_DiscTimer_AB_Ms := MAX(0.0, tTMR_RunoffFlow_DiscTimer_AB_Ms - (rPLCScanCycleTimeMs * 0.5));
    bTMR_RunoffFlow_Discrepancy_AB := FALSE;
END_IF;

IF (rTMR_RunoffFlow_Dev_BC > 25.0) AND rRunoffFlow_Sensor_B_Valid AND rRunoffFlow_Sensor_C_Valid THEN
    tTMR_RunoffFlow_DiscTimer_BC_Ms := tTMR_RunoffFlow_DiscTimer_BC_Ms + rPLCScanCycleTimeMs;
    IF (tTMR_RunoffFlow_DiscTimer_BC_Ms >= 600.0) THEN
        bTMR_RunoffFlow_Discrepancy_BC := TRUE;
    END_IF;
ELSE
    tTMR_RunoffFlow_DiscTimer_BC_Ms := MAX(0.0, tTMR_RunoffFlow_DiscTimer_BC_Ms - (rPLCScanCycleTimeMs * 0.5));
    bTMR_RunoffFlow_Discrepancy_BC := FALSE;
END_IF;

IF (rTMR_RunoffFlow_Dev_CA > 25.0) AND rRunoffFlow_Sensor_C_Valid AND rRunoffFlow_Sensor_A_Valid THEN
    tTMR_RunoffFlow_DiscTimer_CA_Ms := tTMR_RunoffFlow_DiscTimer_CA_Ms + rPLCScanCycleTimeMs;
    IF (tTMR_RunoffFlow_DiscTimer_CA_Ms >= 600.0) THEN
        bTMR_RunoffFlow_Discrepancy_CA := TRUE;
    END_IF;
ELSE
    tTMR_RunoffFlow_DiscTimer_CA_Ms := MAX(0.0, tTMR_RunoffFlow_DiscTimer_CA_Ms - (rPLCScanCycleTimeMs * 0.5));
    bTMR_RunoffFlow_Discrepancy_CA := FALSE;
END_IF;

(* Step 1.4: 2oo3 Median Voting & Bumpless Degradation Logic *)
IF (rRunoffFlow_Sensor_A_Valid AND rRunoffFlow_Sensor_B_Valid AND rRunoffFlow_Sensor_C_Valid) THEN
    (* All 3 Channels Healthy: Exact Median Calculation *)
    iTMR_RunoffFlow_HealthStatus := 3;
    IF ((rRunoffFlow_Sensor_A >= rRunoffFlow_Sensor_B) AND (rRunoffFlow_Sensor_A <= rRunoffFlow_Sensor_C)) OR ((rRunoffFlow_Sensor_A <= rRunoffFlow_Sensor_B) AND (rRunoffFlow_Sensor_A >= rRunoffFlow_Sensor_C)) THEN
        rVotedRunoffFlow_HLH := rRunoffFlow_Sensor_A;
    ELSIF ((rRunoffFlow_Sensor_B >= rRunoffFlow_Sensor_A) AND (rRunoffFlow_Sensor_B <= rRunoffFlow_Sensor_C)) OR ((rRunoffFlow_Sensor_B <= rRunoffFlow_Sensor_A) AND (rRunoffFlow_Sensor_B >= rRunoffFlow_Sensor_C)) THEN
        rVotedRunoffFlow_HLH := rRunoffFlow_Sensor_B;
    ELSE
        rVotedRunoffFlow_HLH := rRunoffFlow_Sensor_C;
    END_IF;
ELSIF (rRunoffFlow_Sensor_A_Valid AND rRunoffFlow_Sensor_B_Valid AND NOT rRunoffFlow_Sensor_C_Valid) THEN
    (* Degraded 2oo2: Channels A & B Valid *)
    iTMR_RunoffFlow_HealthStatus := 2;
    rVotedRunoffFlow_HLH := (rRunoffFlow_Sensor_A + rRunoffFlow_Sensor_B) * 0.5;
ELSIF (rRunoffFlow_Sensor_B_Valid AND rRunoffFlow_Sensor_C_Valid AND NOT rRunoffFlow_Sensor_A_Valid) THEN
    (* Degraded 2oo2: Channels B & C Valid *)
    iTMR_RunoffFlow_HealthStatus := 2;
    rVotedRunoffFlow_HLH := (rRunoffFlow_Sensor_B + rRunoffFlow_Sensor_C) * 0.5;
ELSIF (rRunoffFlow_Sensor_A_Valid AND rRunoffFlow_Sensor_C_Valid AND NOT rRunoffFlow_Sensor_B_Valid) THEN
    (* Degraded 2oo2: Channels A & C Valid *)
    iTMR_RunoffFlow_HealthStatus := 2;
    rVotedRunoffFlow_HLH := (rRunoffFlow_Sensor_A + rRunoffFlow_Sensor_C) * 0.5;
ELSIF (rRunoffFlow_Sensor_A_Valid AND NOT rRunoffFlow_Sensor_B_Valid AND NOT rRunoffFlow_Sensor_C_Valid) THEN
    (* Single Channel Mode: Channel A Valid *)
    iTMR_RunoffFlow_HealthStatus := 1;
    rVotedRunoffFlow_HLH := rRunoffFlow_Sensor_A;
ELSIF (rRunoffFlow_Sensor_B_Valid AND NOT rRunoffFlow_Sensor_A_Valid AND NOT rRunoffFlow_Sensor_C_Valid) THEN
    (* Single Channel Mode: Channel B Valid *)
    iTMR_RunoffFlow_HealthStatus := 1;
    rVotedRunoffFlow_HLH := rRunoffFlow_Sensor_B;
ELSIF (rRunoffFlow_Sensor_C_Valid AND NOT rRunoffFlow_Sensor_A_Valid AND NOT rRunoffFlow_Sensor_B_Valid) THEN
    (* Single Channel Mode: Channel C Valid *)
    iTMR_RunoffFlow_HealthStatus := 1;
    rVotedRunoffFlow_HLH := rRunoffFlow_Sensor_C;
ELSE
    (* All Channels Failed: Critical Fail Freeze & Alarm Latch *)
    iTMR_RunoffFlow_HealthStatus := 0;
END_IF;

(* Step 1.5: Calibration Drift Tracking Relative to Voted Master *)
IF (rRunoffFlow_Sensor_A_Valid) THEN
    rTMR_RunoffFlow_CalDrift_A := (0.995 * rTMR_RunoffFlow_CalDrift_A) + (0.005 * (rRunoffFlow_Sensor_A - rVotedRunoffFlow_HLH));
END_IF;
IF (rRunoffFlow_Sensor_B_Valid) THEN
    rTMR_RunoffFlow_CalDrift_B := (0.995 * rTMR_RunoffFlow_CalDrift_B) + (0.005 * (rRunoffFlow_Sensor_B - rVotedRunoffFlow_HLH));
END_IF;
IF (rRunoffFlow_Sensor_C_Valid) THEN
    rTMR_RunoffFlow_CalDrift_C := (0.995 * rTMR_RunoffFlow_CalDrift_C) + (0.005 * (rRunoffFlow_Sensor_C - rVotedRunoffFlow_HLH));
END_IF;

(* -------------------------------------------------------------------------------------------------------------------- *)
(* Triad: Turbidity [EBC] — 2oo3 TMR Voting Logic with Pairwise Discrepancy & Health Tracking *)
(* -------------------------------------------------------------------------------------------------------------------- *)
(* Step 1.1: Range Validation for Channels A, B, C *)
IF (rTurbidity_Sensor_A < 0.0) OR (rTurbidity_Sensor_A > 200.0) THEN
    rTurbidity_Sensor_A_Valid := FALSE;
END_IF;
IF (rTurbidity_Sensor_B < 0.0) OR (rTurbidity_Sensor_B > 200.0) THEN
    rTurbidity_Sensor_B_Valid := FALSE;
END_IF;
IF (rTurbidity_Sensor_C < 0.0) OR (rTurbidity_Sensor_C > 200.0) THEN
    rTurbidity_Sensor_C_Valid := FALSE;
END_IF;

(* Step 1.2: Pairwise Absolute Deviation Calculation *)
rTMR_Turbidity_Dev_AB := ABS(rTurbidity_Sensor_A - rTurbidity_Sensor_B);
rTMR_Turbidity_Dev_BC := ABS(rTurbidity_Sensor_B - rTurbidity_Sensor_C);
rTMR_Turbidity_Dev_CA := ABS(rTurbidity_Sensor_C - rTurbidity_Sensor_A);

(* Step 1.3: Pairwise Discrepancy Integration Timers *)
IF (rTMR_Turbidity_Dev_AB > 3.0) AND rTurbidity_Sensor_A_Valid AND rTurbidity_Sensor_B_Valid THEN
    tTMR_Turbidity_DiscTimer_AB_Ms := tTMR_Turbidity_DiscTimer_AB_Ms + rPLCScanCycleTimeMs;
    IF (tTMR_Turbidity_DiscTimer_AB_Ms >= 1000.0) THEN
        bTMR_Turbidity_Discrepancy_AB := TRUE;
    END_IF;
ELSE
    tTMR_Turbidity_DiscTimer_AB_Ms := MAX(0.0, tTMR_Turbidity_DiscTimer_AB_Ms - (rPLCScanCycleTimeMs * 0.5));
    bTMR_Turbidity_Discrepancy_AB := FALSE;
END_IF;

IF (rTMR_Turbidity_Dev_BC > 3.0) AND rTurbidity_Sensor_B_Valid AND rTurbidity_Sensor_C_Valid THEN
    tTMR_Turbidity_DiscTimer_BC_Ms := tTMR_Turbidity_DiscTimer_BC_Ms + rPLCScanCycleTimeMs;
    IF (tTMR_Turbidity_DiscTimer_BC_Ms >= 1000.0) THEN
        bTMR_Turbidity_Discrepancy_BC := TRUE;
    END_IF;
ELSE
    tTMR_Turbidity_DiscTimer_BC_Ms := MAX(0.0, tTMR_Turbidity_DiscTimer_BC_Ms - (rPLCScanCycleTimeMs * 0.5));
    bTMR_Turbidity_Discrepancy_BC := FALSE;
END_IF;

IF (rTMR_Turbidity_Dev_CA > 3.0) AND rTurbidity_Sensor_C_Valid AND rTurbidity_Sensor_A_Valid THEN
    tTMR_Turbidity_DiscTimer_CA_Ms := tTMR_Turbidity_DiscTimer_CA_Ms + rPLCScanCycleTimeMs;
    IF (tTMR_Turbidity_DiscTimer_CA_Ms >= 1000.0) THEN
        bTMR_Turbidity_Discrepancy_CA := TRUE;
    END_IF;
ELSE
    tTMR_Turbidity_DiscTimer_CA_Ms := MAX(0.0, tTMR_Turbidity_DiscTimer_CA_Ms - (rPLCScanCycleTimeMs * 0.5));
    bTMR_Turbidity_Discrepancy_CA := FALSE;
END_IF;

(* Step 1.4: 2oo3 Median Voting & Bumpless Degradation Logic *)
IF (rTurbidity_Sensor_A_Valid AND rTurbidity_Sensor_B_Valid AND rTurbidity_Sensor_C_Valid) THEN
    (* All 3 Channels Healthy: Exact Median Calculation *)
    iTMR_Turbidity_HealthStatus := 3;
    IF ((rTurbidity_Sensor_A >= rTurbidity_Sensor_B) AND (rTurbidity_Sensor_A <= rTurbidity_Sensor_C)) OR ((rTurbidity_Sensor_A <= rTurbidity_Sensor_B) AND (rTurbidity_Sensor_A >= rTurbidity_Sensor_C)) THEN
        rVotedTurbidity_EBC := rTurbidity_Sensor_A;
    ELSIF ((rTurbidity_Sensor_B >= rTurbidity_Sensor_A) AND (rTurbidity_Sensor_B <= rTurbidity_Sensor_C)) OR ((rTurbidity_Sensor_B <= rTurbidity_Sensor_A) AND (rTurbidity_Sensor_B >= rTurbidity_Sensor_C)) THEN
        rVotedTurbidity_EBC := rTurbidity_Sensor_B;
    ELSE
        rVotedTurbidity_EBC := rTurbidity_Sensor_C;
    END_IF;
ELSIF (rTurbidity_Sensor_A_Valid AND rTurbidity_Sensor_B_Valid AND NOT rTurbidity_Sensor_C_Valid) THEN
    (* Degraded 2oo2: Channels A & B Valid *)
    iTMR_Turbidity_HealthStatus := 2;
    rVotedTurbidity_EBC := (rTurbidity_Sensor_A + rTurbidity_Sensor_B) * 0.5;
ELSIF (rTurbidity_Sensor_B_Valid AND rTurbidity_Sensor_C_Valid AND NOT rTurbidity_Sensor_A_Valid) THEN
    (* Degraded 2oo2: Channels B & C Valid *)
    iTMR_Turbidity_HealthStatus := 2;
    rVotedTurbidity_EBC := (rTurbidity_Sensor_B + rTurbidity_Sensor_C) * 0.5;
ELSIF (rTurbidity_Sensor_A_Valid AND rTurbidity_Sensor_C_Valid AND NOT rTurbidity_Sensor_B_Valid) THEN
    (* Degraded 2oo2: Channels A & C Valid *)
    iTMR_Turbidity_HealthStatus := 2;
    rVotedTurbidity_EBC := (rTurbidity_Sensor_A + rTurbidity_Sensor_C) * 0.5;
ELSIF (rTurbidity_Sensor_A_Valid AND NOT rTurbidity_Sensor_B_Valid AND NOT rTurbidity_Sensor_C_Valid) THEN
    (* Single Channel Mode: Channel A Valid *)
    iTMR_Turbidity_HealthStatus := 1;
    rVotedTurbidity_EBC := rTurbidity_Sensor_A;
ELSIF (rTurbidity_Sensor_B_Valid AND NOT rTurbidity_Sensor_A_Valid AND NOT rTurbidity_Sensor_C_Valid) THEN
    (* Single Channel Mode: Channel B Valid *)
    iTMR_Turbidity_HealthStatus := 1;
    rVotedTurbidity_EBC := rTurbidity_Sensor_B;
ELSIF (rTurbidity_Sensor_C_Valid AND NOT rTurbidity_Sensor_A_Valid AND NOT rTurbidity_Sensor_B_Valid) THEN
    (* Single Channel Mode: Channel C Valid *)
    iTMR_Turbidity_HealthStatus := 1;
    rVotedTurbidity_EBC := rTurbidity_Sensor_C;
ELSE
    (* All Channels Failed: Critical Fail Freeze & Alarm Latch *)
    iTMR_Turbidity_HealthStatus := 0;
END_IF;

(* Step 1.5: Calibration Drift Tracking Relative to Voted Master *)
IF (rTurbidity_Sensor_A_Valid) THEN
    rTMR_Turbidity_CalDrift_A := (0.995 * rTMR_Turbidity_CalDrift_A) + (0.005 * (rTurbidity_Sensor_A - rVotedTurbidity_EBC));
END_IF;
IF (rTurbidity_Sensor_B_Valid) THEN
    rTMR_Turbidity_CalDrift_B := (0.995 * rTMR_Turbidity_CalDrift_B) + (0.005 * (rTurbidity_Sensor_B - rVotedTurbidity_EBC));
END_IF;
IF (rTurbidity_Sensor_C_Valid) THEN
    rTMR_Turbidity_CalDrift_C := (0.995 * rTMR_Turbidity_CalDrift_C) + (0.005 * (rTurbidity_Sensor_C - rVotedTurbidity_EBC));
END_IF;

(* -------------------------------------------------------------------------------------------------------------------- *)
(* Triad: RakeHeight [mm] — 2oo3 TMR Voting Logic with Pairwise Discrepancy & Health Tracking *)
(* -------------------------------------------------------------------------------------------------------------------- *)
(* Step 1.1: Range Validation for Channels A, B, C *)
IF (rRakeHeight_Sensor_A < 0.0) OR (rRakeHeight_Sensor_A > 700.0) THEN
    rRakeHeight_Sensor_A_Valid := FALSE;
END_IF;
IF (rRakeHeight_Sensor_B < 0.0) OR (rRakeHeight_Sensor_B > 700.0) THEN
    rRakeHeight_Sensor_B_Valid := FALSE;
END_IF;
IF (rRakeHeight_Sensor_C < 0.0) OR (rRakeHeight_Sensor_C > 700.0) THEN
    rRakeHeight_Sensor_C_Valid := FALSE;
END_IF;

(* Step 1.2: Pairwise Absolute Deviation Calculation *)
rTMR_RakeHeight_Dev_AB := ABS(rRakeHeight_Sensor_A - rRakeHeight_Sensor_B);
rTMR_RakeHeight_Dev_BC := ABS(rRakeHeight_Sensor_B - rRakeHeight_Sensor_C);
rTMR_RakeHeight_Dev_CA := ABS(rRakeHeight_Sensor_C - rRakeHeight_Sensor_A);

(* Step 1.3: Pairwise Discrepancy Integration Timers *)
IF (rTMR_RakeHeight_Dev_AB > 5.0) AND rRakeHeight_Sensor_A_Valid AND rRakeHeight_Sensor_B_Valid THEN
    tTMR_RakeHeight_DiscTimer_AB_Ms := tTMR_RakeHeight_DiscTimer_AB_Ms + rPLCScanCycleTimeMs;
    IF (tTMR_RakeHeight_DiscTimer_AB_Ms >= 400.0) THEN
        bTMR_RakeHeight_Discrepancy_AB := TRUE;
    END_IF;
ELSE
    tTMR_RakeHeight_DiscTimer_AB_Ms := MAX(0.0, tTMR_RakeHeight_DiscTimer_AB_Ms - (rPLCScanCycleTimeMs * 0.5));
    bTMR_RakeHeight_Discrepancy_AB := FALSE;
END_IF;

IF (rTMR_RakeHeight_Dev_BC > 5.0) AND rRakeHeight_Sensor_B_Valid AND rRakeHeight_Sensor_C_Valid THEN
    tTMR_RakeHeight_DiscTimer_BC_Ms := tTMR_RakeHeight_DiscTimer_BC_Ms + rPLCScanCycleTimeMs;
    IF (tTMR_RakeHeight_DiscTimer_BC_Ms >= 400.0) THEN
        bTMR_RakeHeight_Discrepancy_BC := TRUE;
    END_IF;
ELSE
    tTMR_RakeHeight_DiscTimer_BC_Ms := MAX(0.0, tTMR_RakeHeight_DiscTimer_BC_Ms - (rPLCScanCycleTimeMs * 0.5));
    bTMR_RakeHeight_Discrepancy_BC := FALSE;
END_IF;

IF (rTMR_RakeHeight_Dev_CA > 5.0) AND rRakeHeight_Sensor_C_Valid AND rRakeHeight_Sensor_A_Valid THEN
    tTMR_RakeHeight_DiscTimer_CA_Ms := tTMR_RakeHeight_DiscTimer_CA_Ms + rPLCScanCycleTimeMs;
    IF (tTMR_RakeHeight_DiscTimer_CA_Ms >= 400.0) THEN
        bTMR_RakeHeight_Discrepancy_CA := TRUE;
    END_IF;
ELSE
    tTMR_RakeHeight_DiscTimer_CA_Ms := MAX(0.0, tTMR_RakeHeight_DiscTimer_CA_Ms - (rPLCScanCycleTimeMs * 0.5));
    bTMR_RakeHeight_Discrepancy_CA := FALSE;
END_IF;

(* Step 1.4: 2oo3 Median Voting & Bumpless Degradation Logic *)
IF (rRakeHeight_Sensor_A_Valid AND rRakeHeight_Sensor_B_Valid AND rRakeHeight_Sensor_C_Valid) THEN
    (* All 3 Channels Healthy: Exact Median Calculation *)
    iTMR_RakeHeight_HealthStatus := 3;
    IF ((rRakeHeight_Sensor_A >= rRakeHeight_Sensor_B) AND (rRakeHeight_Sensor_A <= rRakeHeight_Sensor_C)) OR ((rRakeHeight_Sensor_A <= rRakeHeight_Sensor_B) AND (rRakeHeight_Sensor_A >= rRakeHeight_Sensor_C)) THEN
        rVotedRakeHeight_Mm := rRakeHeight_Sensor_A;
    ELSIF ((rRakeHeight_Sensor_B >= rRakeHeight_Sensor_A) AND (rRakeHeight_Sensor_B <= rRakeHeight_Sensor_C)) OR ((rRakeHeight_Sensor_B <= rRakeHeight_Sensor_A) AND (rRakeHeight_Sensor_B >= rRakeHeight_Sensor_C)) THEN
        rVotedRakeHeight_Mm := rRakeHeight_Sensor_B;
    ELSE
        rVotedRakeHeight_Mm := rRakeHeight_Sensor_C;
    END_IF;
ELSIF (rRakeHeight_Sensor_A_Valid AND rRakeHeight_Sensor_B_Valid AND NOT rRakeHeight_Sensor_C_Valid) THEN
    (* Degraded 2oo2: Channels A & B Valid *)
    iTMR_RakeHeight_HealthStatus := 2;
    rVotedRakeHeight_Mm := (rRakeHeight_Sensor_A + rRakeHeight_Sensor_B) * 0.5;
ELSIF (rRakeHeight_Sensor_B_Valid AND rRakeHeight_Sensor_C_Valid AND NOT rRakeHeight_Sensor_A_Valid) THEN
    (* Degraded 2oo2: Channels B & C Valid *)
    iTMR_RakeHeight_HealthStatus := 2;
    rVotedRakeHeight_Mm := (rRakeHeight_Sensor_B + rRakeHeight_Sensor_C) * 0.5;
ELSIF (rRakeHeight_Sensor_A_Valid AND rRakeHeight_Sensor_C_Valid AND NOT rRakeHeight_Sensor_B_Valid) THEN
    (* Degraded 2oo2: Channels A & C Valid *)
    iTMR_RakeHeight_HealthStatus := 2;
    rVotedRakeHeight_Mm := (rRakeHeight_Sensor_A + rRakeHeight_Sensor_C) * 0.5;
ELSIF (rRakeHeight_Sensor_A_Valid AND NOT rRakeHeight_Sensor_B_Valid AND NOT rRakeHeight_Sensor_C_Valid) THEN
    (* Single Channel Mode: Channel A Valid *)
    iTMR_RakeHeight_HealthStatus := 1;
    rVotedRakeHeight_Mm := rRakeHeight_Sensor_A;
ELSIF (rRakeHeight_Sensor_B_Valid AND NOT rRakeHeight_Sensor_A_Valid AND NOT rRakeHeight_Sensor_C_Valid) THEN
    (* Single Channel Mode: Channel B Valid *)
    iTMR_RakeHeight_HealthStatus := 1;
    rVotedRakeHeight_Mm := rRakeHeight_Sensor_B;
ELSIF (rRakeHeight_Sensor_C_Valid AND NOT rRakeHeight_Sensor_A_Valid AND NOT rRakeHeight_Sensor_B_Valid) THEN
    (* Single Channel Mode: Channel C Valid *)
    iTMR_RakeHeight_HealthStatus := 1;
    rVotedRakeHeight_Mm := rRakeHeight_Sensor_C;
ELSE
    (* All Channels Failed: Critical Fail Freeze & Alarm Latch *)
    iTMR_RakeHeight_HealthStatus := 0;
END_IF;

(* Step 1.5: Calibration Drift Tracking Relative to Voted Master *)
IF (rRakeHeight_Sensor_A_Valid) THEN
    rTMR_RakeHeight_CalDrift_A := (0.995 * rTMR_RakeHeight_CalDrift_A) + (0.005 * (rRakeHeight_Sensor_A - rVotedRakeHeight_Mm));
END_IF;
IF (rRakeHeight_Sensor_B_Valid) THEN
    rTMR_RakeHeight_CalDrift_B := (0.995 * rTMR_RakeHeight_CalDrift_B) + (0.005 * (rRakeHeight_Sensor_B - rVotedRakeHeight_Mm));
END_IF;
IF (rRakeHeight_Sensor_C_Valid) THEN
    rTMR_RakeHeight_CalDrift_C := (0.995 * rTMR_RakeHeight_CalDrift_C) + (0.005 * (rRakeHeight_Sensor_C - rVotedRakeHeight_Mm));
END_IF;

(* -------------------------------------------------------------------------------------------------------------------- *)
(* Triad: RakeSpeed [rpm] — 2oo3 TMR Voting Logic with Pairwise Discrepancy & Health Tracking *)
(* -------------------------------------------------------------------------------------------------------------------- *)
(* Step 1.1: Range Validation for Channels A, B, C *)
IF (rRakeSpeed_Sensor_A < -5.0) OR (rRakeSpeed_Sensor_A > 5.0) THEN
    rRakeSpeed_Sensor_A_Valid := FALSE;
END_IF;
IF (rRakeSpeed_Sensor_B < -5.0) OR (rRakeSpeed_Sensor_B > 5.0) THEN
    rRakeSpeed_Sensor_B_Valid := FALSE;
END_IF;
IF (rRakeSpeed_Sensor_C < -5.0) OR (rRakeSpeed_Sensor_C > 5.0) THEN
    rRakeSpeed_Sensor_C_Valid := FALSE;
END_IF;

(* Step 1.2: Pairwise Absolute Deviation Calculation *)
rTMR_RakeSpeed_Dev_AB := ABS(rRakeSpeed_Sensor_A - rRakeSpeed_Sensor_B);
rTMR_RakeSpeed_Dev_BC := ABS(rRakeSpeed_Sensor_B - rRakeSpeed_Sensor_C);
rTMR_RakeSpeed_Dev_CA := ABS(rRakeSpeed_Sensor_C - rRakeSpeed_Sensor_A);

(* Step 1.3: Pairwise Discrepancy Integration Timers *)
IF (rTMR_RakeSpeed_Dev_AB > 0.25) AND rRakeSpeed_Sensor_A_Valid AND rRakeSpeed_Sensor_B_Valid THEN
    tTMR_RakeSpeed_DiscTimer_AB_Ms := tTMR_RakeSpeed_DiscTimer_AB_Ms + rPLCScanCycleTimeMs;
    IF (tTMR_RakeSpeed_DiscTimer_AB_Ms >= 500.0) THEN
        bTMR_RakeSpeed_Discrepancy_AB := TRUE;
    END_IF;
ELSE
    tTMR_RakeSpeed_DiscTimer_AB_Ms := MAX(0.0, tTMR_RakeSpeed_DiscTimer_AB_Ms - (rPLCScanCycleTimeMs * 0.5));
    bTMR_RakeSpeed_Discrepancy_AB := FALSE;
END_IF;

IF (rTMR_RakeSpeed_Dev_BC > 0.25) AND rRakeSpeed_Sensor_B_Valid AND rRakeSpeed_Sensor_C_Valid THEN
    tTMR_RakeSpeed_DiscTimer_BC_Ms := tTMR_RakeSpeed_DiscTimer_BC_Ms + rPLCScanCycleTimeMs;
    IF (tTMR_RakeSpeed_DiscTimer_BC_Ms >= 500.0) THEN
        bTMR_RakeSpeed_Discrepancy_BC := TRUE;
    END_IF;
ELSE
    tTMR_RakeSpeed_DiscTimer_BC_Ms := MAX(0.0, tTMR_RakeSpeed_DiscTimer_BC_Ms - (rPLCScanCycleTimeMs * 0.5));
    bTMR_RakeSpeed_Discrepancy_BC := FALSE;
END_IF;

IF (rTMR_RakeSpeed_Dev_CA > 0.25) AND rRakeSpeed_Sensor_C_Valid AND rRakeSpeed_Sensor_A_Valid THEN
    tTMR_RakeSpeed_DiscTimer_CA_Ms := tTMR_RakeSpeed_DiscTimer_CA_Ms + rPLCScanCycleTimeMs;
    IF (tTMR_RakeSpeed_DiscTimer_CA_Ms >= 500.0) THEN
        bTMR_RakeSpeed_Discrepancy_CA := TRUE;
    END_IF;
ELSE
    tTMR_RakeSpeed_DiscTimer_CA_Ms := MAX(0.0, tTMR_RakeSpeed_DiscTimer_CA_Ms - (rPLCScanCycleTimeMs * 0.5));
    bTMR_RakeSpeed_Discrepancy_CA := FALSE;
END_IF;

(* Step 1.4: 2oo3 Median Voting & Bumpless Degradation Logic *)
IF (rRakeSpeed_Sensor_A_Valid AND rRakeSpeed_Sensor_B_Valid AND rRakeSpeed_Sensor_C_Valid) THEN
    (* All 3 Channels Healthy: Exact Median Calculation *)
    iTMR_RakeSpeed_HealthStatus := 3;
    IF ((rRakeSpeed_Sensor_A >= rRakeSpeed_Sensor_B) AND (rRakeSpeed_Sensor_A <= rRakeSpeed_Sensor_C)) OR ((rRakeSpeed_Sensor_A <= rRakeSpeed_Sensor_B) AND (rRakeSpeed_Sensor_A >= rRakeSpeed_Sensor_C)) THEN
        rVotedRakeSpeed_Rpm := rRakeSpeed_Sensor_A;
    ELSIF ((rRakeSpeed_Sensor_B >= rRakeSpeed_Sensor_A) AND (rRakeSpeed_Sensor_B <= rRakeSpeed_Sensor_C)) OR ((rRakeSpeed_Sensor_B <= rRakeSpeed_Sensor_A) AND (rRakeSpeed_Sensor_B >= rRakeSpeed_Sensor_C)) THEN
        rVotedRakeSpeed_Rpm := rRakeSpeed_Sensor_B;
    ELSE
        rVotedRakeSpeed_Rpm := rRakeSpeed_Sensor_C;
    END_IF;
ELSIF (rRakeSpeed_Sensor_A_Valid AND rRakeSpeed_Sensor_B_Valid AND NOT rRakeSpeed_Sensor_C_Valid) THEN
    (* Degraded 2oo2: Channels A & B Valid *)
    iTMR_RakeSpeed_HealthStatus := 2;
    rVotedRakeSpeed_Rpm := (rRakeSpeed_Sensor_A + rRakeSpeed_Sensor_B) * 0.5;
ELSIF (rRakeSpeed_Sensor_B_Valid AND rRakeSpeed_Sensor_C_Valid AND NOT rRakeSpeed_Sensor_A_Valid) THEN
    (* Degraded 2oo2: Channels B & C Valid *)
    iTMR_RakeSpeed_HealthStatus := 2;
    rVotedRakeSpeed_Rpm := (rRakeSpeed_Sensor_B + rRakeSpeed_Sensor_C) * 0.5;
ELSIF (rRakeSpeed_Sensor_A_Valid AND rRakeSpeed_Sensor_C_Valid AND NOT rRakeSpeed_Sensor_B_Valid) THEN
    (* Degraded 2oo2: Channels A & C Valid *)
    iTMR_RakeSpeed_HealthStatus := 2;
    rVotedRakeSpeed_Rpm := (rRakeSpeed_Sensor_A + rRakeSpeed_Sensor_C) * 0.5;
ELSIF (rRakeSpeed_Sensor_A_Valid AND NOT rRakeSpeed_Sensor_B_Valid AND NOT rRakeSpeed_Sensor_C_Valid) THEN
    (* Single Channel Mode: Channel A Valid *)
    iTMR_RakeSpeed_HealthStatus := 1;
    rVotedRakeSpeed_Rpm := rRakeSpeed_Sensor_A;
ELSIF (rRakeSpeed_Sensor_B_Valid AND NOT rRakeSpeed_Sensor_A_Valid AND NOT rRakeSpeed_Sensor_C_Valid) THEN
    (* Single Channel Mode: Channel B Valid *)
    iTMR_RakeSpeed_HealthStatus := 1;
    rVotedRakeSpeed_Rpm := rRakeSpeed_Sensor_B;
ELSIF (rRakeSpeed_Sensor_C_Valid AND NOT rRakeSpeed_Sensor_A_Valid AND NOT rRakeSpeed_Sensor_B_Valid) THEN
    (* Single Channel Mode: Channel C Valid *)
    iTMR_RakeSpeed_HealthStatus := 1;
    rVotedRakeSpeed_Rpm := rRakeSpeed_Sensor_C;
ELSE
    (* All Channels Failed: Critical Fail Freeze & Alarm Latch *)
    iTMR_RakeSpeed_HealthStatus := 0;
END_IF;

(* Step 1.5: Calibration Drift Tracking Relative to Voted Master *)
IF (rRakeSpeed_Sensor_A_Valid) THEN
    rTMR_RakeSpeed_CalDrift_A := (0.995 * rTMR_RakeSpeed_CalDrift_A) + (0.005 * (rRakeSpeed_Sensor_A - rVotedRakeSpeed_Rpm));
END_IF;
IF (rRakeSpeed_Sensor_B_Valid) THEN
    rTMR_RakeSpeed_CalDrift_B := (0.995 * rTMR_RakeSpeed_CalDrift_B) + (0.005 * (rRakeSpeed_Sensor_B - rVotedRakeSpeed_Rpm));
END_IF;
IF (rRakeSpeed_Sensor_C_Valid) THEN
    rTMR_RakeSpeed_CalDrift_C := (0.995 * rTMR_RakeSpeed_CalDrift_C) + (0.005 * (rRakeSpeed_Sensor_C - rVotedRakeSpeed_Rpm));
END_IF;

(* -------------------------------------------------------------------------------------------------------------------- *)
(* Triad: HydraulicPress [bar] — 2oo3 TMR Voting Logic with Pairwise Discrepancy & Health Tracking *)
(* -------------------------------------------------------------------------------------------------------------------- *)
(* Step 1.1: Range Validation for Channels A, B, C *)
IF (rHydraulicPress_Sensor_A < 0.0) OR (rHydraulicPress_Sensor_A > 250.0) THEN
    rHydraulicPress_Sensor_A_Valid := FALSE;
END_IF;
IF (rHydraulicPress_Sensor_B < 0.0) OR (rHydraulicPress_Sensor_B > 250.0) THEN
    rHydraulicPress_Sensor_B_Valid := FALSE;
END_IF;
IF (rHydraulicPress_Sensor_C < 0.0) OR (rHydraulicPress_Sensor_C > 250.0) THEN
    rHydraulicPress_Sensor_C_Valid := FALSE;
END_IF;

(* Step 1.2: Pairwise Absolute Deviation Calculation *)
rTMR_HydraulicPress_Dev_AB := ABS(rHydraulicPress_Sensor_A - rHydraulicPress_Sensor_B);
rTMR_HydraulicPress_Dev_BC := ABS(rHydraulicPress_Sensor_B - rHydraulicPress_Sensor_C);
rTMR_HydraulicPress_Dev_CA := ABS(rHydraulicPress_Sensor_C - rHydraulicPress_Sensor_A);

(* Step 1.3: Pairwise Discrepancy Integration Timers *)
IF (rTMR_HydraulicPress_Dev_AB > 8.0) AND rHydraulicPress_Sensor_A_Valid AND rHydraulicPress_Sensor_B_Valid THEN
    tTMR_HydraulicPress_DiscTimer_AB_Ms := tTMR_HydraulicPress_DiscTimer_AB_Ms + rPLCScanCycleTimeMs;
    IF (tTMR_HydraulicPress_DiscTimer_AB_Ms >= 400.0) THEN
        bTMR_HydraulicPress_Discrepancy_AB := TRUE;
    END_IF;
ELSE
    tTMR_HydraulicPress_DiscTimer_AB_Ms := MAX(0.0, tTMR_HydraulicPress_DiscTimer_AB_Ms - (rPLCScanCycleTimeMs * 0.5));
    bTMR_HydraulicPress_Discrepancy_AB := FALSE;
END_IF;

IF (rTMR_HydraulicPress_Dev_BC > 8.0) AND rHydraulicPress_Sensor_B_Valid AND rHydraulicPress_Sensor_C_Valid THEN
    tTMR_HydraulicPress_DiscTimer_BC_Ms := tTMR_HydraulicPress_DiscTimer_BC_Ms + rPLCScanCycleTimeMs;
    IF (tTMR_HydraulicPress_DiscTimer_BC_Ms >= 400.0) THEN
        bTMR_HydraulicPress_Discrepancy_BC := TRUE;
    END_IF;
ELSE
    tTMR_HydraulicPress_DiscTimer_BC_Ms := MAX(0.0, tTMR_HydraulicPress_DiscTimer_BC_Ms - (rPLCScanCycleTimeMs * 0.5));
    bTMR_HydraulicPress_Discrepancy_BC := FALSE;
END_IF;

IF (rTMR_HydraulicPress_Dev_CA > 8.0) AND rHydraulicPress_Sensor_C_Valid AND rHydraulicPress_Sensor_A_Valid THEN
    tTMR_HydraulicPress_DiscTimer_CA_Ms := tTMR_HydraulicPress_DiscTimer_CA_Ms + rPLCScanCycleTimeMs;
    IF (tTMR_HydraulicPress_DiscTimer_CA_Ms >= 400.0) THEN
        bTMR_HydraulicPress_Discrepancy_CA := TRUE;
    END_IF;
ELSE
    tTMR_HydraulicPress_DiscTimer_CA_Ms := MAX(0.0, tTMR_HydraulicPress_DiscTimer_CA_Ms - (rPLCScanCycleTimeMs * 0.5));
    bTMR_HydraulicPress_Discrepancy_CA := FALSE;
END_IF;

(* Step 1.4: 2oo3 Median Voting & Bumpless Degradation Logic *)
IF (rHydraulicPress_Sensor_A_Valid AND rHydraulicPress_Sensor_B_Valid AND rHydraulicPress_Sensor_C_Valid) THEN
    (* All 3 Channels Healthy: Exact Median Calculation *)
    iTMR_HydraulicPress_HealthStatus := 3;
    IF ((rHydraulicPress_Sensor_A >= rHydraulicPress_Sensor_B) AND (rHydraulicPress_Sensor_A <= rHydraulicPress_Sensor_C)) OR ((rHydraulicPress_Sensor_A <= rHydraulicPress_Sensor_B) AND (rHydraulicPress_Sensor_A >= rHydraulicPress_Sensor_C)) THEN
        rVotedHydraulicPress_Bar := rHydraulicPress_Sensor_A;
    ELSIF ((rHydraulicPress_Sensor_B >= rHydraulicPress_Sensor_A) AND (rHydraulicPress_Sensor_B <= rHydraulicPress_Sensor_C)) OR ((rHydraulicPress_Sensor_B <= rHydraulicPress_Sensor_A) AND (rHydraulicPress_Sensor_B >= rHydraulicPress_Sensor_C)) THEN
        rVotedHydraulicPress_Bar := rHydraulicPress_Sensor_B;
    ELSE
        rVotedHydraulicPress_Bar := rHydraulicPress_Sensor_C;
    END_IF;
ELSIF (rHydraulicPress_Sensor_A_Valid AND rHydraulicPress_Sensor_B_Valid AND NOT rHydraulicPress_Sensor_C_Valid) THEN
    (* Degraded 2oo2: Channels A & B Valid *)
    iTMR_HydraulicPress_HealthStatus := 2;
    rVotedHydraulicPress_Bar := (rHydraulicPress_Sensor_A + rHydraulicPress_Sensor_B) * 0.5;
ELSIF (rHydraulicPress_Sensor_B_Valid AND rHydraulicPress_Sensor_C_Valid AND NOT rHydraulicPress_Sensor_A_Valid) THEN
    (* Degraded 2oo2: Channels B & C Valid *)
    iTMR_HydraulicPress_HealthStatus := 2;
    rVotedHydraulicPress_Bar := (rHydraulicPress_Sensor_B + rHydraulicPress_Sensor_C) * 0.5;
ELSIF (rHydraulicPress_Sensor_A_Valid AND rHydraulicPress_Sensor_C_Valid AND NOT rHydraulicPress_Sensor_B_Valid) THEN
    (* Degraded 2oo2: Channels A & C Valid *)
    iTMR_HydraulicPress_HealthStatus := 2;
    rVotedHydraulicPress_Bar := (rHydraulicPress_Sensor_A + rHydraulicPress_Sensor_C) * 0.5;
ELSIF (rHydraulicPress_Sensor_A_Valid AND NOT rHydraulicPress_Sensor_B_Valid AND NOT rHydraulicPress_Sensor_C_Valid) THEN
    (* Single Channel Mode: Channel A Valid *)
    iTMR_HydraulicPress_HealthStatus := 1;
    rVotedHydraulicPress_Bar := rHydraulicPress_Sensor_A;
ELSIF (rHydraulicPress_Sensor_B_Valid AND NOT rHydraulicPress_Sensor_A_Valid AND NOT rHydraulicPress_Sensor_C_Valid) THEN
    (* Single Channel Mode: Channel B Valid *)
    iTMR_HydraulicPress_HealthStatus := 1;
    rVotedHydraulicPress_Bar := rHydraulicPress_Sensor_B;
ELSIF (rHydraulicPress_Sensor_C_Valid AND NOT rHydraulicPress_Sensor_A_Valid AND NOT rHydraulicPress_Sensor_B_Valid) THEN
    (* Single Channel Mode: Channel C Valid *)
    iTMR_HydraulicPress_HealthStatus := 1;
    rVotedHydraulicPress_Bar := rHydraulicPress_Sensor_C;
ELSE
    (* All Channels Failed: Critical Fail Freeze & Alarm Latch *)
    iTMR_HydraulicPress_HealthStatus := 0;
END_IF;

(* Step 1.5: Calibration Drift Tracking Relative to Voted Master *)
IF (rHydraulicPress_Sensor_A_Valid) THEN
    rTMR_HydraulicPress_CalDrift_A := (0.995 * rTMR_HydraulicPress_CalDrift_A) + (0.005 * (rHydraulicPress_Sensor_A - rVotedHydraulicPress_Bar));
END_IF;
IF (rHydraulicPress_Sensor_B_Valid) THEN
    rTMR_HydraulicPress_CalDrift_B := (0.995 * rTMR_HydraulicPress_CalDrift_B) + (0.005 * (rHydraulicPress_Sensor_B - rVotedHydraulicPress_Bar));
END_IF;
IF (rHydraulicPress_Sensor_C_Valid) THEN
    rTMR_HydraulicPress_CalDrift_C := (0.995 * rTMR_HydraulicPress_CalDrift_C) + (0.005 * (rHydraulicPress_Sensor_C - rVotedHydraulicPress_Bar));
END_IF;

(* -------------------------------------------------------------------------------------------------------------------- *)
(* Triad: WortExtract [deg Plato] — 2oo3 TMR Voting Logic with Pairwise Discrepancy & Health Tracking *)
(* -------------------------------------------------------------------------------------------------------------------- *)
(* Step 1.1: Range Validation for Channels A, B, C *)
IF (rWortExtract_Sensor_A < 0.0) OR (rWortExtract_Sensor_A > 30.0) THEN
    rWortExtract_Sensor_A_Valid := FALSE;
END_IF;
IF (rWortExtract_Sensor_B < 0.0) OR (rWortExtract_Sensor_B > 30.0) THEN
    rWortExtract_Sensor_B_Valid := FALSE;
END_IF;
IF (rWortExtract_Sensor_C < 0.0) OR (rWortExtract_Sensor_C > 30.0) THEN
    rWortExtract_Sensor_C_Valid := FALSE;
END_IF;

(* Step 1.2: Pairwise Absolute Deviation Calculation *)
rTMR_WortExtract_Dev_AB := ABS(rWortExtract_Sensor_A - rWortExtract_Sensor_B);
rTMR_WortExtract_Dev_BC := ABS(rWortExtract_Sensor_B - rWortExtract_Sensor_C);
rTMR_WortExtract_Dev_CA := ABS(rWortExtract_Sensor_C - rWortExtract_Sensor_A);

(* Step 1.3: Pairwise Discrepancy Integration Timers *)
IF (rTMR_WortExtract_Dev_AB > 0.5) AND rWortExtract_Sensor_A_Valid AND rWortExtract_Sensor_B_Valid THEN
    tTMR_WortExtract_DiscTimer_AB_Ms := tTMR_WortExtract_DiscTimer_AB_Ms + rPLCScanCycleTimeMs;
    IF (tTMR_WortExtract_DiscTimer_AB_Ms >= 1200.0) THEN
        bTMR_WortExtract_Discrepancy_AB := TRUE;
    END_IF;
ELSE
    tTMR_WortExtract_DiscTimer_AB_Ms := MAX(0.0, tTMR_WortExtract_DiscTimer_AB_Ms - (rPLCScanCycleTimeMs * 0.5));
    bTMR_WortExtract_Discrepancy_AB := FALSE;
END_IF;

IF (rTMR_WortExtract_Dev_BC > 0.5) AND rWortExtract_Sensor_B_Valid AND rWortExtract_Sensor_C_Valid THEN
    tTMR_WortExtract_DiscTimer_BC_Ms := tTMR_WortExtract_DiscTimer_BC_Ms + rPLCScanCycleTimeMs;
    IF (tTMR_WortExtract_DiscTimer_BC_Ms >= 1200.0) THEN
        bTMR_WortExtract_Discrepancy_BC := TRUE;
    END_IF;
ELSE
    tTMR_WortExtract_DiscTimer_BC_Ms := MAX(0.0, tTMR_WortExtract_DiscTimer_BC_Ms - (rPLCScanCycleTimeMs * 0.5));
    bTMR_WortExtract_Discrepancy_BC := FALSE;
END_IF;

IF (rTMR_WortExtract_Dev_CA > 0.5) AND rWortExtract_Sensor_C_Valid AND rWortExtract_Sensor_A_Valid THEN
    tTMR_WortExtract_DiscTimer_CA_Ms := tTMR_WortExtract_DiscTimer_CA_Ms + rPLCScanCycleTimeMs;
    IF (tTMR_WortExtract_DiscTimer_CA_Ms >= 1200.0) THEN
        bTMR_WortExtract_Discrepancy_CA := TRUE;
    END_IF;
ELSE
    tTMR_WortExtract_DiscTimer_CA_Ms := MAX(0.0, tTMR_WortExtract_DiscTimer_CA_Ms - (rPLCScanCycleTimeMs * 0.5));
    bTMR_WortExtract_Discrepancy_CA := FALSE;
END_IF;

(* Step 1.4: 2oo3 Median Voting & Bumpless Degradation Logic *)
IF (rWortExtract_Sensor_A_Valid AND rWortExtract_Sensor_B_Valid AND rWortExtract_Sensor_C_Valid) THEN
    (* All 3 Channels Healthy: Exact Median Calculation *)
    iTMR_WortExtract_HealthStatus := 3;
    IF ((rWortExtract_Sensor_A >= rWortExtract_Sensor_B) AND (rWortExtract_Sensor_A <= rWortExtract_Sensor_C)) OR ((rWortExtract_Sensor_A <= rWortExtract_Sensor_B) AND (rWortExtract_Sensor_A >= rWortExtract_Sensor_C)) THEN
        rVotedWortExtract_Plato := rWortExtract_Sensor_A;
    ELSIF ((rWortExtract_Sensor_B >= rWortExtract_Sensor_A) AND (rWortExtract_Sensor_B <= rWortExtract_Sensor_C)) OR ((rWortExtract_Sensor_B <= rWortExtract_Sensor_A) AND (rWortExtract_Sensor_B >= rWortExtract_Sensor_C)) THEN
        rVotedWortExtract_Plato := rWortExtract_Sensor_B;
    ELSE
        rVotedWortExtract_Plato := rWortExtract_Sensor_C;
    END_IF;
ELSIF (rWortExtract_Sensor_A_Valid AND rWortExtract_Sensor_B_Valid AND NOT rWortExtract_Sensor_C_Valid) THEN
    (* Degraded 2oo2: Channels A & B Valid *)
    iTMR_WortExtract_HealthStatus := 2;
    rVotedWortExtract_Plato := (rWortExtract_Sensor_A + rWortExtract_Sensor_B) * 0.5;
ELSIF (rWortExtract_Sensor_B_Valid AND rWortExtract_Sensor_C_Valid AND NOT rWortExtract_Sensor_A_Valid) THEN
    (* Degraded 2oo2: Channels B & C Valid *)
    iTMR_WortExtract_HealthStatus := 2;
    rVotedWortExtract_Plato := (rWortExtract_Sensor_B + rWortExtract_Sensor_C) * 0.5;
ELSIF (rWortExtract_Sensor_A_Valid AND rWortExtract_Sensor_C_Valid AND NOT rWortExtract_Sensor_B_Valid) THEN
    (* Degraded 2oo2: Channels A & C Valid *)
    iTMR_WortExtract_HealthStatus := 2;
    rVotedWortExtract_Plato := (rWortExtract_Sensor_A + rWortExtract_Sensor_C) * 0.5;
ELSIF (rWortExtract_Sensor_A_Valid AND NOT rWortExtract_Sensor_B_Valid AND NOT rWortExtract_Sensor_C_Valid) THEN
    (* Single Channel Mode: Channel A Valid *)
    iTMR_WortExtract_HealthStatus := 1;
    rVotedWortExtract_Plato := rWortExtract_Sensor_A;
ELSIF (rWortExtract_Sensor_B_Valid AND NOT rWortExtract_Sensor_A_Valid AND NOT rWortExtract_Sensor_C_Valid) THEN
    (* Single Channel Mode: Channel B Valid *)
    iTMR_WortExtract_HealthStatus := 1;
    rVotedWortExtract_Plato := rWortExtract_Sensor_B;
ELSIF (rWortExtract_Sensor_C_Valid AND NOT rWortExtract_Sensor_A_Valid AND NOT rWortExtract_Sensor_B_Valid) THEN
    (* Single Channel Mode: Channel C Valid *)
    iTMR_WortExtract_HealthStatus := 1;
    rVotedWortExtract_Plato := rWortExtract_Sensor_C;
ELSE
    (* All Channels Failed: Critical Fail Freeze & Alarm Latch *)
    iTMR_WortExtract_HealthStatus := 0;
END_IF;

(* Step 1.5: Calibration Drift Tracking Relative to Voted Master *)
IF (rWortExtract_Sensor_A_Valid) THEN
    rTMR_WortExtract_CalDrift_A := (0.995 * rTMR_WortExtract_CalDrift_A) + (0.005 * (rWortExtract_Sensor_A - rVotedWortExtract_Plato));
END_IF;
IF (rWortExtract_Sensor_B_Valid) THEN
    rTMR_WortExtract_CalDrift_B := (0.995 * rTMR_WortExtract_CalDrift_B) + (0.005 * (rWortExtract_Sensor_B - rVotedWortExtract_Plato));
END_IF;
IF (rWortExtract_Sensor_C_Valid) THEN
    rTMR_WortExtract_CalDrift_C := (0.995 * rTMR_WortExtract_CalDrift_C) + (0.005 * (rWortExtract_Sensor_C - rVotedWortExtract_Plato));
END_IF;

(* -------------------------------------------------------------------------------------------------------------------- *)
(* 18-ZONE WORT RUNOFF MANIFOLD SIGNAL CONDITIONING, RING AGGREGATION & LOCAL BED COMPACTION DETECTION                  *)
(* -------------------------------------------------------------------------------------------------------------------- *)
(* Ring 1: Inner Core (Zones 1..4) — Concentric Radius 0 to 2 m *)
rRing1_AvgDiffPress_Mbar := (rZoneDiffPress_Mbar_1 + rZoneDiffPress_Mbar_2 + rZoneDiffPress_Mbar_3 + rZoneDiffPress_Mbar_4) * 0.25;
rRing1_AvgTurbidity_EBC := (rZoneTurbidity_EBC_1 + rZoneTurbidity_EBC_2 + rZoneTurbidity_EBC_3 + rZoneTurbidity_EBC_4) * 0.25;
rRing1_TotalFlow_HLH := rZoneFlow_HLH_1 + rZoneFlow_HLH_2 + rZoneFlow_HLH_3 + rZoneFlow_HLH_4;

(* Ring 2: Mid Annulus (Zones 5..10) — Concentric Radius 2 to 4 m *)
rRing2_AvgDiffPress_Mbar := (rZoneDiffPress_Mbar_5 + rZoneDiffPress_Mbar_6 + rZoneDiffPress_Mbar_7 + rZoneDiffPress_Mbar_8 + rZoneDiffPress_Mbar_9 + rZoneDiffPress_Mbar_10) / 6.0;
rRing2_AvgTurbidity_EBC := (rZoneTurbidity_EBC_5 + rZoneTurbidity_EBC_6 + rZoneTurbidity_EBC_7 + rZoneTurbidity_EBC_8 + rZoneTurbidity_EBC_9 + rZoneTurbidity_EBC_10) / 6.0;
rRing2_TotalFlow_HLH := rZoneFlow_HLH_5 + rZoneFlow_HLH_6 + rZoneFlow_HLH_7 + rZoneFlow_HLH_8 + rZoneFlow_HLH_9 + rZoneFlow_HLH_10;

(* Ring 3: Outer Perimeter (Zones 11..18) — Concentric Radius 4 to 6 m *)
rRing3_AvgDiffPress_Mbar := (rZoneDiffPress_Mbar_11 + rZoneDiffPress_Mbar_12 + rZoneDiffPress_Mbar_13 + rZoneDiffPress_Mbar_14 + rZoneDiffPress_Mbar_15 + rZoneDiffPress_Mbar_16 + rZoneDiffPress_Mbar_17 + rZoneDiffPress_Mbar_18) * 0.125;
rRing3_AvgTurbidity_EBC := (rZoneTurbidity_EBC_11 + rZoneTurbidity_EBC_12 + rZoneTurbidity_EBC_13 + rZoneTurbidity_EBC_14 + rZoneTurbidity_EBC_15 + rZoneTurbidity_EBC_16 + rZoneTurbidity_EBC_17 + rZoneTurbidity_EBC_18) * 0.125;
rRing3_TotalFlow_HLH := rZoneFlow_HLH_11 + rZoneFlow_HLH_12 + rZoneFlow_HLH_13 + rZoneFlow_HLH_14 + rZoneFlow_HLH_15 + rZoneFlow_HLH_16 + rZoneFlow_HLH_17 + rZoneFlow_HLH_18;

(* Individual Zone Turbidity Monitoring & Local Compaction Throttling *)
(* Zone 01 Signal Conditioning *)
IF (rZoneTurbidity_EBC_1 > 22.0) THEN
    tZoneTurbidityHighTimerMs_1 := tZoneTurbidityHighTimerMs_1 + rPLCScanCycleTimeMs;
    IF (tZoneTurbidityHighTimerMs_1 > 2500.0) THEN
        bZoneIsolatedFlag_1 := TRUE;
    END_IF;
ELSE
    tZoneTurbidityHighTimerMs_1 := MAX(0.0, tZoneTurbidityHighTimerMs_1 - rPLCScanCycleTimeMs);
    IF (rZoneTurbidity_EBC_1 < 14.0) THEN
        bZoneIsolatedFlag_1 := FALSE;
    END_IF;
END_IF;
IF (rZoneDiffPress_Mbar_1 > (rRing1_AvgDiffPress_Mbar + 28.0)) THEN
    rZoneCompactionFactor_1 := MAX(0.20, rZoneCompactionFactor_1 - 0.015);
ELSE
    rZoneCompactionFactor_1 := MIN(1.00, rZoneCompactionFactor_1 + 0.008);
END_IF;

(* Zone 02 Signal Conditioning *)
IF (rZoneTurbidity_EBC_2 > 22.0) THEN
    tZoneTurbidityHighTimerMs_2 := tZoneTurbidityHighTimerMs_2 + rPLCScanCycleTimeMs;
    IF (tZoneTurbidityHighTimerMs_2 > 2500.0) THEN
        bZoneIsolatedFlag_2 := TRUE;
    END_IF;
ELSE
    tZoneTurbidityHighTimerMs_2 := MAX(0.0, tZoneTurbidityHighTimerMs_2 - rPLCScanCycleTimeMs);
    IF (rZoneTurbidity_EBC_2 < 14.0) THEN
        bZoneIsolatedFlag_2 := FALSE;
    END_IF;
END_IF;
IF (rZoneDiffPress_Mbar_2 > (rRing1_AvgDiffPress_Mbar + 28.0)) THEN
    rZoneCompactionFactor_2 := MAX(0.20, rZoneCompactionFactor_2 - 0.015);
ELSE
    rZoneCompactionFactor_2 := MIN(1.00, rZoneCompactionFactor_2 + 0.008);
END_IF;

(* Zone 03 Signal Conditioning *)
IF (rZoneTurbidity_EBC_3 > 22.0) THEN
    tZoneTurbidityHighTimerMs_3 := tZoneTurbidityHighTimerMs_3 + rPLCScanCycleTimeMs;
    IF (tZoneTurbidityHighTimerMs_3 > 2500.0) THEN
        bZoneIsolatedFlag_3 := TRUE;
    END_IF;
ELSE
    tZoneTurbidityHighTimerMs_3 := MAX(0.0, tZoneTurbidityHighTimerMs_3 - rPLCScanCycleTimeMs);
    IF (rZoneTurbidity_EBC_3 < 14.0) THEN
        bZoneIsolatedFlag_3 := FALSE;
    END_IF;
END_IF;
IF (rZoneDiffPress_Mbar_3 > (rRing1_AvgDiffPress_Mbar + 28.0)) THEN
    rZoneCompactionFactor_3 := MAX(0.20, rZoneCompactionFactor_3 - 0.015);
ELSE
    rZoneCompactionFactor_3 := MIN(1.00, rZoneCompactionFactor_3 + 0.008);
END_IF;

(* Zone 04 Signal Conditioning *)
IF (rZoneTurbidity_EBC_4 > 22.0) THEN
    tZoneTurbidityHighTimerMs_4 := tZoneTurbidityHighTimerMs_4 + rPLCScanCycleTimeMs;
    IF (tZoneTurbidityHighTimerMs_4 > 2500.0) THEN
        bZoneIsolatedFlag_4 := TRUE;
    END_IF;
ELSE
    tZoneTurbidityHighTimerMs_4 := MAX(0.0, tZoneTurbidityHighTimerMs_4 - rPLCScanCycleTimeMs);
    IF (rZoneTurbidity_EBC_4 < 14.0) THEN
        bZoneIsolatedFlag_4 := FALSE;
    END_IF;
END_IF;
IF (rZoneDiffPress_Mbar_4 > (rRing1_AvgDiffPress_Mbar + 28.0)) THEN
    rZoneCompactionFactor_4 := MAX(0.20, rZoneCompactionFactor_4 - 0.015);
ELSE
    rZoneCompactionFactor_4 := MIN(1.00, rZoneCompactionFactor_4 + 0.008);
END_IF;

(* Zone 05 Signal Conditioning *)
IF (rZoneTurbidity_EBC_5 > 22.0) THEN
    tZoneTurbidityHighTimerMs_5 := tZoneTurbidityHighTimerMs_5 + rPLCScanCycleTimeMs;
    IF (tZoneTurbidityHighTimerMs_5 > 2500.0) THEN
        bZoneIsolatedFlag_5 := TRUE;
    END_IF;
ELSE
    tZoneTurbidityHighTimerMs_5 := MAX(0.0, tZoneTurbidityHighTimerMs_5 - rPLCScanCycleTimeMs);
    IF (rZoneTurbidity_EBC_5 < 14.0) THEN
        bZoneIsolatedFlag_5 := FALSE;
    END_IF;
END_IF;
IF (rZoneDiffPress_Mbar_5 > (rRing2_AvgDiffPress_Mbar + 28.0)) THEN
    rZoneCompactionFactor_5 := MAX(0.20, rZoneCompactionFactor_5 - 0.015);
ELSE
    rZoneCompactionFactor_5 := MIN(1.00, rZoneCompactionFactor_5 + 0.008);
END_IF;

(* Zone 06 Signal Conditioning *)
IF (rZoneTurbidity_EBC_6 > 22.0) THEN
    tZoneTurbidityHighTimerMs_6 := tZoneTurbidityHighTimerMs_6 + rPLCScanCycleTimeMs;
    IF (tZoneTurbidityHighTimerMs_6 > 2500.0) THEN
        bZoneIsolatedFlag_6 := TRUE;
    END_IF;
ELSE
    tZoneTurbidityHighTimerMs_6 := MAX(0.0, tZoneTurbidityHighTimerMs_6 - rPLCScanCycleTimeMs);
    IF (rZoneTurbidity_EBC_6 < 14.0) THEN
        bZoneIsolatedFlag_6 := FALSE;
    END_IF;
END_IF;
IF (rZoneDiffPress_Mbar_6 > (rRing2_AvgDiffPress_Mbar + 28.0)) THEN
    rZoneCompactionFactor_6 := MAX(0.20, rZoneCompactionFactor_6 - 0.015);
ELSE
    rZoneCompactionFactor_6 := MIN(1.00, rZoneCompactionFactor_6 + 0.008);
END_IF;

(* Zone 07 Signal Conditioning *)
IF (rZoneTurbidity_EBC_7 > 22.0) THEN
    tZoneTurbidityHighTimerMs_7 := tZoneTurbidityHighTimerMs_7 + rPLCScanCycleTimeMs;
    IF (tZoneTurbidityHighTimerMs_7 > 2500.0) THEN
        bZoneIsolatedFlag_7 := TRUE;
    END_IF;
ELSE
    tZoneTurbidityHighTimerMs_7 := MAX(0.0, tZoneTurbidityHighTimerMs_7 - rPLCScanCycleTimeMs);
    IF (rZoneTurbidity_EBC_7 < 14.0) THEN
        bZoneIsolatedFlag_7 := FALSE;
    END_IF;
END_IF;
IF (rZoneDiffPress_Mbar_7 > (rRing2_AvgDiffPress_Mbar + 28.0)) THEN
    rZoneCompactionFactor_7 := MAX(0.20, rZoneCompactionFactor_7 - 0.015);
ELSE
    rZoneCompactionFactor_7 := MIN(1.00, rZoneCompactionFactor_7 + 0.008);
END_IF;

(* Zone 08 Signal Conditioning *)
IF (rZoneTurbidity_EBC_8 > 22.0) THEN
    tZoneTurbidityHighTimerMs_8 := tZoneTurbidityHighTimerMs_8 + rPLCScanCycleTimeMs;
    IF (tZoneTurbidityHighTimerMs_8 > 2500.0) THEN
        bZoneIsolatedFlag_8 := TRUE;
    END_IF;
ELSE
    tZoneTurbidityHighTimerMs_8 := MAX(0.0, tZoneTurbidityHighTimerMs_8 - rPLCScanCycleTimeMs);
    IF (rZoneTurbidity_EBC_8 < 14.0) THEN
        bZoneIsolatedFlag_8 := FALSE;
    END_IF;
END_IF;
IF (rZoneDiffPress_Mbar_8 > (rRing2_AvgDiffPress_Mbar + 28.0)) THEN
    rZoneCompactionFactor_8 := MAX(0.20, rZoneCompactionFactor_8 - 0.015);
ELSE
    rZoneCompactionFactor_8 := MIN(1.00, rZoneCompactionFactor_8 + 0.008);
END_IF;

(* Zone 09 Signal Conditioning *)
IF (rZoneTurbidity_EBC_9 > 22.0) THEN
    tZoneTurbidityHighTimerMs_9 := tZoneTurbidityHighTimerMs_9 + rPLCScanCycleTimeMs;
    IF (tZoneTurbidityHighTimerMs_9 > 2500.0) THEN
        bZoneIsolatedFlag_9 := TRUE;
    END_IF;
ELSE
    tZoneTurbidityHighTimerMs_9 := MAX(0.0, tZoneTurbidityHighTimerMs_9 - rPLCScanCycleTimeMs);
    IF (rZoneTurbidity_EBC_9 < 14.0) THEN
        bZoneIsolatedFlag_9 := FALSE;
    END_IF;
END_IF;
IF (rZoneDiffPress_Mbar_9 > (rRing2_AvgDiffPress_Mbar + 28.0)) THEN
    rZoneCompactionFactor_9 := MAX(0.20, rZoneCompactionFactor_9 - 0.015);
ELSE
    rZoneCompactionFactor_9 := MIN(1.00, rZoneCompactionFactor_9 + 0.008);
END_IF;

(* Zone 10 Signal Conditioning *)
IF (rZoneTurbidity_EBC_10 > 22.0) THEN
    tZoneTurbidityHighTimerMs_10 := tZoneTurbidityHighTimerMs_10 + rPLCScanCycleTimeMs;
    IF (tZoneTurbidityHighTimerMs_10 > 2500.0) THEN
        bZoneIsolatedFlag_10 := TRUE;
    END_IF;
ELSE
    tZoneTurbidityHighTimerMs_10 := MAX(0.0, tZoneTurbidityHighTimerMs_10 - rPLCScanCycleTimeMs);
    IF (rZoneTurbidity_EBC_10 < 14.0) THEN
        bZoneIsolatedFlag_10 := FALSE;
    END_IF;
END_IF;
IF (rZoneDiffPress_Mbar_10 > (rRing2_AvgDiffPress_Mbar + 28.0)) THEN
    rZoneCompactionFactor_10 := MAX(0.20, rZoneCompactionFactor_10 - 0.015);
ELSE
    rZoneCompactionFactor_10 := MIN(1.00, rZoneCompactionFactor_10 + 0.008);
END_IF;

(* Zone 11 Signal Conditioning *)
IF (rZoneTurbidity_EBC_11 > 22.0) THEN
    tZoneTurbidityHighTimerMs_11 := tZoneTurbidityHighTimerMs_11 + rPLCScanCycleTimeMs;
    IF (tZoneTurbidityHighTimerMs_11 > 2500.0) THEN
        bZoneIsolatedFlag_11 := TRUE;
    END_IF;
ELSE
    tZoneTurbidityHighTimerMs_11 := MAX(0.0, tZoneTurbidityHighTimerMs_11 - rPLCScanCycleTimeMs);
    IF (rZoneTurbidity_EBC_11 < 14.0) THEN
        bZoneIsolatedFlag_11 := FALSE;
    END_IF;
END_IF;
IF (rZoneDiffPress_Mbar_11 > (rRing3_AvgDiffPress_Mbar + 28.0)) THEN
    rZoneCompactionFactor_11 := MAX(0.20, rZoneCompactionFactor_11 - 0.015);
ELSE
    rZoneCompactionFactor_11 := MIN(1.00, rZoneCompactionFactor_11 + 0.008);
END_IF;

(* Zone 12 Signal Conditioning *)
IF (rZoneTurbidity_EBC_12 > 22.0) THEN
    tZoneTurbidityHighTimerMs_12 := tZoneTurbidityHighTimerMs_12 + rPLCScanCycleTimeMs;
    IF (tZoneTurbidityHighTimerMs_12 > 2500.0) THEN
        bZoneIsolatedFlag_12 := TRUE;
    END_IF;
ELSE
    tZoneTurbidityHighTimerMs_12 := MAX(0.0, tZoneTurbidityHighTimerMs_12 - rPLCScanCycleTimeMs);
    IF (rZoneTurbidity_EBC_12 < 14.0) THEN
        bZoneIsolatedFlag_12 := FALSE;
    END_IF;
END_IF;
IF (rZoneDiffPress_Mbar_12 > (rRing3_AvgDiffPress_Mbar + 28.0)) THEN
    rZoneCompactionFactor_12 := MAX(0.20, rZoneCompactionFactor_12 - 0.015);
ELSE
    rZoneCompactionFactor_12 := MIN(1.00, rZoneCompactionFactor_12 + 0.008);
END_IF;

(* Zone 13 Signal Conditioning *)
IF (rZoneTurbidity_EBC_13 > 22.0) THEN
    tZoneTurbidityHighTimerMs_13 := tZoneTurbidityHighTimerMs_13 + rPLCScanCycleTimeMs;
    IF (tZoneTurbidityHighTimerMs_13 > 2500.0) THEN
        bZoneIsolatedFlag_13 := TRUE;
    END_IF;
ELSE
    tZoneTurbidityHighTimerMs_13 := MAX(0.0, tZoneTurbidityHighTimerMs_13 - rPLCScanCycleTimeMs);
    IF (rZoneTurbidity_EBC_13 < 14.0) THEN
        bZoneIsolatedFlag_13 := FALSE;
    END_IF;
END_IF;
IF (rZoneDiffPress_Mbar_13 > (rRing3_AvgDiffPress_Mbar + 28.0)) THEN
    rZoneCompactionFactor_13 := MAX(0.20, rZoneCompactionFactor_13 - 0.015);
ELSE
    rZoneCompactionFactor_13 := MIN(1.00, rZoneCompactionFactor_13 + 0.008);
END_IF;

(* Zone 14 Signal Conditioning *)
IF (rZoneTurbidity_EBC_14 > 22.0) THEN
    tZoneTurbidityHighTimerMs_14 := tZoneTurbidityHighTimerMs_14 + rPLCScanCycleTimeMs;
    IF (tZoneTurbidityHighTimerMs_14 > 2500.0) THEN
        bZoneIsolatedFlag_14 := TRUE;
    END_IF;
ELSE
    tZoneTurbidityHighTimerMs_14 := MAX(0.0, tZoneTurbidityHighTimerMs_14 - rPLCScanCycleTimeMs);
    IF (rZoneTurbidity_EBC_14 < 14.0) THEN
        bZoneIsolatedFlag_14 := FALSE;
    END_IF;
END_IF;
IF (rZoneDiffPress_Mbar_14 > (rRing3_AvgDiffPress_Mbar + 28.0)) THEN
    rZoneCompactionFactor_14 := MAX(0.20, rZoneCompactionFactor_14 - 0.015);
ELSE
    rZoneCompactionFactor_14 := MIN(1.00, rZoneCompactionFactor_14 + 0.008);
END_IF;

(* Zone 15 Signal Conditioning *)
IF (rZoneTurbidity_EBC_15 > 22.0) THEN
    tZoneTurbidityHighTimerMs_15 := tZoneTurbidityHighTimerMs_15 + rPLCScanCycleTimeMs;
    IF (tZoneTurbidityHighTimerMs_15 > 2500.0) THEN
        bZoneIsolatedFlag_15 := TRUE;
    END_IF;
ELSE
    tZoneTurbidityHighTimerMs_15 := MAX(0.0, tZoneTurbidityHighTimerMs_15 - rPLCScanCycleTimeMs);
    IF (rZoneTurbidity_EBC_15 < 14.0) THEN
        bZoneIsolatedFlag_15 := FALSE;
    END_IF;
END_IF;
IF (rZoneDiffPress_Mbar_15 > (rRing3_AvgDiffPress_Mbar + 28.0)) THEN
    rZoneCompactionFactor_15 := MAX(0.20, rZoneCompactionFactor_15 - 0.015);
ELSE
    rZoneCompactionFactor_15 := MIN(1.00, rZoneCompactionFactor_15 + 0.008);
END_IF;

(* Zone 16 Signal Conditioning *)
IF (rZoneTurbidity_EBC_16 > 22.0) THEN
    tZoneTurbidityHighTimerMs_16 := tZoneTurbidityHighTimerMs_16 + rPLCScanCycleTimeMs;
    IF (tZoneTurbidityHighTimerMs_16 > 2500.0) THEN
        bZoneIsolatedFlag_16 := TRUE;
    END_IF;
ELSE
    tZoneTurbidityHighTimerMs_16 := MAX(0.0, tZoneTurbidityHighTimerMs_16 - rPLCScanCycleTimeMs);
    IF (rZoneTurbidity_EBC_16 < 14.0) THEN
        bZoneIsolatedFlag_16 := FALSE;
    END_IF;
END_IF;
IF (rZoneDiffPress_Mbar_16 > (rRing3_AvgDiffPress_Mbar + 28.0)) THEN
    rZoneCompactionFactor_16 := MAX(0.20, rZoneCompactionFactor_16 - 0.015);
ELSE
    rZoneCompactionFactor_16 := MIN(1.00, rZoneCompactionFactor_16 + 0.008);
END_IF;

(* Zone 17 Signal Conditioning *)
IF (rZoneTurbidity_EBC_17 > 22.0) THEN
    tZoneTurbidityHighTimerMs_17 := tZoneTurbidityHighTimerMs_17 + rPLCScanCycleTimeMs;
    IF (tZoneTurbidityHighTimerMs_17 > 2500.0) THEN
        bZoneIsolatedFlag_17 := TRUE;
    END_IF;
ELSE
    tZoneTurbidityHighTimerMs_17 := MAX(0.0, tZoneTurbidityHighTimerMs_17 - rPLCScanCycleTimeMs);
    IF (rZoneTurbidity_EBC_17 < 14.0) THEN
        bZoneIsolatedFlag_17 := FALSE;
    END_IF;
END_IF;
IF (rZoneDiffPress_Mbar_17 > (rRing3_AvgDiffPress_Mbar + 28.0)) THEN
    rZoneCompactionFactor_17 := MAX(0.20, rZoneCompactionFactor_17 - 0.015);
ELSE
    rZoneCompactionFactor_17 := MIN(1.00, rZoneCompactionFactor_17 + 0.008);
END_IF;

(* Zone 18 Signal Conditioning *)
IF (rZoneTurbidity_EBC_18 > 22.0) THEN
    tZoneTurbidityHighTimerMs_18 := tZoneTurbidityHighTimerMs_18 + rPLCScanCycleTimeMs;
    IF (tZoneTurbidityHighTimerMs_18 > 2500.0) THEN
        bZoneIsolatedFlag_18 := TRUE;
    END_IF;
ELSE
    tZoneTurbidityHighTimerMs_18 := MAX(0.0, tZoneTurbidityHighTimerMs_18 - rPLCScanCycleTimeMs);
    IF (rZoneTurbidity_EBC_18 < 14.0) THEN
        bZoneIsolatedFlag_18 := FALSE;
    END_IF;
END_IF;
IF (rZoneDiffPress_Mbar_18 > (rRing3_AvgDiffPress_Mbar + 28.0)) THEN
    rZoneCompactionFactor_18 := MAX(0.20, rZoneCompactionFactor_18 - 0.015);
ELSE
    rZoneCompactionFactor_18 := MIN(1.00, rZoneCompactionFactor_18 + 0.008);
END_IF;

(* ==================================================================================================================== *)
(* PHASE 2: FIRST-PRINCIPLES CYBER-PHYSICAL STATE-SPACE ESTIMATION & POROUS BED OBSERVER                               *)
(* ==================================================================================================================== *)
(* State Vector x[1..8]:                                                                                                *)
(*   x1 = Bed Differential Pressure dP_bed [mbar]                                                                       *)
(*   x2 = Porous Bed Permeability K_perm [10^-11 m2]                                                                    *)
(*   x3 = Rake Blade Elevation h_rake [mm] above false bottom                                                           *)
(*   x4 = Wort Run-Off Volumetric Flow Q_runoff [hL/h]                                                                  *)
(*   x5 = Inline Optical Turbidity Turb [EBC]                                                                           *)
(*   x6 = Sparging Water Header Temperature T_sparge [deg C]                                                            *)
(*   x7 = Grain Bed Core Temperature T_bed [deg C]                                                                      *)
(*   x8 = Wort Extract Concentration Plato [deg Plato]                                                                  *)
(* Control Vector u[1..8]:                                                                                              *)
(*   u1 = Wort Run-Off VFD Pump Speed Command [%]                                                                       *)
(*   u2 = Master Run-Off Throttling Valve Command [%]                                                                   *)
(*   u3 = Hydraulic Rake Lifting Servo Velocity Command [mm/s]                                                          *)
(*   u4 = Rake Rotary Planetary Speed Setpoint [rpm]                                                                    *)
(*   u5 = Vorlauf Recirculation / Kettle Transfer Diversion Split [0..1]                                                 *)
(*   u6 = Sparging Water Flow Modulating Valve Setpoint [%]                                                             *)
(*   u7 = Sparging Water Steam Heating Valve [%]                                                                        *)
(*   u8 = Sparging Cold Water Trim Balancing Valve [%]                                                                  *)
(* ==================================================================================================================== *)

(* Step 2.1: First-Principles Fluid & Porous Bed Thermodynamics Model *)
(* Dynamic wort viscosity mu(T, Plato) in [Pa.s] using expanded Arrhenius model *)
rWortViscosity_Pas := 0.001002 * EXP((1740.0 / (rVotedSpargeTemp_DegC + 273.15)) - 5.82) * (1.0 + (0.028 * rVotedWortExtract_Plato) + (0.00042 * rVotedWortExtract_Plato * rVotedWortExtract_Plato));
IF (rWortViscosity_Pas < 0.0006) THEN rWortViscosity_Pas := 0.0006; END_IF;
IF (rWortViscosity_Pas > 0.0080) THEN rWortViscosity_Pas := 0.0080; END_IF;

(* Superficial filtration velocity v_sup = Q_runoff / TunArea in [m/s] (Tun Area = 113.097 m2) *)
rSuperficialVelocity_MS := (rVotedRunoffFlow_HLH * 0.1) / (3600.0 * 113.097);

(* Grain Bed Dynamic Porosity epsilon tracking compaction and rake knife loosening *)
IF (rVotedDiffPress_Mbar > 5.0) THEN
    rGrainBedPorosity_Eps := 0.44 - (0.00075 * rVotedDiffPress_Mbar) + (0.00012 * rVotedRakeHeight_Mm) + (0.015 * rVotedRakeSpeed_Rpm);
ELSE
    rGrainBedPorosity_Eps := 0.44;
END_IF;
IF (rGrainBedPorosity_Eps < 0.22) THEN rGrainBedPorosity_Eps := 0.22; END_IF;
IF (rGrainBedPorosity_Eps > 0.55) THEN rGrainBedPorosity_Eps := 0.55; END_IF;

(* Kozeny-Carman Bed Permeability K_perm in [10^-11 m2] *)
rBedFiltrationPermeability_K := ((rGrainBedPorosity_Eps * rGrainBedPorosity_Eps * rGrainBedPorosity_Eps) * (rMeanParticleDiameter_M * rMeanParticleDiameter_M)) / (180.0 * (1.0 - rGrainBedPorosity_Eps) * (1.0 - rGrainBedPorosity_Eps)) * 1.0E11;
IF (rBedFiltrationPermeability_K < 5.0) THEN rBedFiltrationPermeability_K := 5.0; END_IF;
IF (rBedFiltrationPermeability_K > 450.0) THEN rBedFiltrationPermeability_K := 450.0; END_IF;

(* Specific cake resistance alpha = 1 / (rho_bed * (1-eps) * K_perm) *)
rSpecificFiltrationResistance_Alpha := 1.0E11 / (1060.0 * (1.0 - rGrainBedPorosity_Eps) * rBedFiltrationPermeability_K);

(* Dynamic Gravity Siphon Decoupling Head & Suction Buffer *)
rGravityDecouplingHead_Mbar := (1040.0 * 9.81 * (rTunLevel_Mm - rGrantSiphonLevel_Mm) * 0.001) * 0.01;
rSuctionVacuumBuffer_Mbar := rGrantSuctionPressure_Bar * 1000.0 + rGravityDecouplingHead_Mbar - rVotedDiffPress_Mbar;

(* Step 2.2: Continuous-to-Discrete State-Space Model Matrix Definitions (Ts = 0.020 s) *)
rMatA_1_1 := 0.982000;
rMatA_1_2 := -0.018500;
rMatA_1_3 := -0.004200;
rMatA_1_4 := 0.038000;
rMatA_1_5 := 0.000000;
rMatA_1_6 := -0.001200;
rMatA_1_7 := -0.002500;
rMatA_1_8 := 0.014000;
rMatA_2_1 := 0.000000;
rMatA_2_2 := 0.975000;
rMatA_2_3 := 0.032000;
rMatA_2_4 := -0.021000;
rMatA_2_5 := 0.000000;
rMatA_2_6 := 0.000800;
rMatA_2_7 := 0.001500;
rMatA_2_8 := -0.005000;
rMatA_3_1 := 0.000000;
rMatA_3_2 := 0.000000;
rMatA_3_3 := 1.000000;
rMatA_3_4 := 0.000000;
rMatA_3_5 := 0.000000;
rMatA_3_6 := 0.000000;
rMatA_3_7 := 0.000000;
rMatA_3_8 := 0.000000;
rMatA_4_1 := 0.012000;
rMatA_4_2 := 0.045000;
rMatA_4_3 := 0.008000;
rMatA_4_4 := 0.965000;
rMatA_4_5 := 0.000000;
rMatA_4_6 := 0.000000;
rMatA_4_7 := 0.000000;
rMatA_4_8 := -0.008000;
rMatA_5_1 := 0.025000;
rMatA_5_2 := -0.015000;
rMatA_5_3 := 0.042000;
rMatA_5_4 := 0.018000;
rMatA_5_5 := 0.940000;
rMatA_5_6 := 0.000000;
rMatA_5_7 := 0.000000;
rMatA_5_8 := 0.005000;
rMatA_6_1 := 0.000000;
rMatA_6_2 := 0.000000;
rMatA_6_3 := 0.000000;
rMatA_6_4 := 0.000000;
rMatA_6_5 := 0.000000;
rMatA_6_6 := 0.925000;
rMatA_6_7 := 0.012000;
rMatA_6_8 := 0.000000;
rMatA_7_1 := 0.000000;
rMatA_7_2 := 0.000000;
rMatA_7_3 := 0.000000;
rMatA_7_4 := 0.000000;
rMatA_7_5 := 0.000000;
rMatA_7_6 := 0.035000;
rMatA_7_7 := 0.962000;
rMatA_7_8 := 0.000000;
rMatA_8_1 := -0.001000;
rMatA_8_2 := 0.000000;
rMatA_8_3 := 0.000000;
rMatA_8_4 := -0.004500;
rMatA_8_5 := 0.000000;
rMatA_8_6 := 0.000000;
rMatA_8_7 := 0.000000;
rMatA_8_8 := 0.998500;

rMatB_1_1 := 0.085000;
rMatB_1_2 := -0.042000;
rMatB_1_3 := -0.002500;
rMatB_1_4 := -0.035000;
rMatB_1_5 := 0.000000;
rMatB_1_6 := 0.000000;
rMatB_1_7 := 0.000000;
rMatB_1_8 := 0.000000;
rMatB_2_1 := -0.032000;
rMatB_2_2 := 0.018000;
rMatB_2_3 := 0.008500;
rMatB_2_4 := 0.048000;
rMatB_2_5 := 0.000000;
rMatB_2_6 := 0.000000;
rMatB_2_7 := 0.000000;
rMatB_2_8 := 0.000000;
rMatB_3_1 := 0.000000;
rMatB_3_2 := 0.000000;
rMatB_3_3 := 0.020000;
rMatB_3_4 := 0.000000;
rMatB_3_5 := 0.000000;
rMatB_3_6 := 0.000000;
rMatB_3_7 := 0.000000;
rMatB_3_8 := 0.000000;
rMatB_4_1 := 0.125000;
rMatB_4_2 := 0.085000;
rMatB_4_3 := 0.000000;
rMatB_4_4 := 0.012000;
rMatB_4_5 := 0.000000;
rMatB_4_6 := 0.000000;
rMatB_4_7 := 0.000000;
rMatB_4_8 := 0.000000;
rMatB_5_1 := 0.015000;
rMatB_5_2 := -0.008000;
rMatB_5_3 := 0.025000;
rMatB_5_4 := 0.038000;
rMatB_5_5 := -0.012000;
rMatB_5_6 := 0.000000;
rMatB_5_7 := 0.000000;
rMatB_5_8 := 0.000000;
rMatB_6_1 := 0.000000;
rMatB_6_2 := 0.000000;
rMatB_6_3 := 0.000000;
rMatB_6_4 := 0.000000;
rMatB_6_5 := 0.000000;
rMatB_6_6 := -0.015000;
rMatB_6_7 := 0.095000;
rMatB_6_8 := -0.082000;
rMatB_7_1 := 0.000000;
rMatB_7_2 := 0.000000;
rMatB_7_3 := 0.000000;
rMatB_7_4 := 0.000000;
rMatB_7_5 := 0.000000;
rMatB_7_6 := 0.018000;
rMatB_7_7 := 0.005000;
rMatB_7_8 := -0.004000;
rMatB_8_1 := 0.000000;
rMatB_8_2 := 0.000000;
rMatB_8_3 := 0.000000;
rMatB_8_4 := 0.000000;
rMatB_8_5 := 0.000000;
rMatB_8_6 := -0.024000;
rMatB_8_7 := 0.000000;
rMatB_8_8 := 0.000000;

rMatC_1_1 := 1.0000;
rMatC_1_2 := 0.0000;
rMatC_1_3 := 0.0000;
rMatC_1_4 := 0.0000;
rMatC_1_5 := 0.0000;
rMatC_1_6 := 0.0000;
rMatC_1_7 := 0.0000;
rMatC_1_8 := 0.0000;
rMatC_2_1 := 0.0000;
rMatC_2_2 := 1.0000;
rMatC_2_3 := 0.0000;
rMatC_2_4 := 0.0000;
rMatC_2_5 := 0.0000;
rMatC_2_6 := 0.0000;
rMatC_2_7 := 0.0000;
rMatC_2_8 := 0.0000;
rMatC_3_1 := 0.0000;
rMatC_3_2 := 0.0000;
rMatC_3_3 := 1.0000;
rMatC_3_4 := 0.0000;
rMatC_3_5 := 0.0000;
rMatC_3_6 := 0.0000;
rMatC_3_7 := 0.0000;
rMatC_3_8 := 0.0000;
rMatC_4_1 := 0.0000;
rMatC_4_2 := 0.0000;
rMatC_4_3 := 0.0000;
rMatC_4_4 := 1.0000;
rMatC_4_5 := 0.0000;
rMatC_4_6 := 0.0000;
rMatC_4_7 := 0.0000;
rMatC_4_8 := 0.0000;
rMatC_5_1 := 0.0000;
rMatC_5_2 := 0.0000;
rMatC_5_3 := 0.0000;
rMatC_5_4 := 0.0000;
rMatC_5_5 := 1.0000;
rMatC_5_6 := 0.0000;
rMatC_5_7 := 0.0000;
rMatC_5_8 := 0.0000;
rMatC_6_1 := 0.0000;
rMatC_6_2 := 0.0000;
rMatC_6_3 := 0.0000;
rMatC_6_4 := 0.0000;
rMatC_6_5 := 0.0000;
rMatC_6_6 := 1.0000;
rMatC_6_7 := 0.0000;
rMatC_6_8 := 0.0000;
rMatC_7_1 := 0.0000;
rMatC_7_2 := 0.0000;
rMatC_7_3 := 0.0000;
rMatC_7_4 := 0.0000;
rMatC_7_5 := 0.0000;
rMatC_7_6 := 0.0000;
rMatC_7_7 := 1.0000;
rMatC_7_8 := 0.0000;
rMatC_8_1 := 0.0000;
rMatC_8_2 := 0.0000;
rMatC_8_3 := 0.0000;
rMatC_8_4 := 0.0000;
rMatC_8_5 := 0.0000;
rMatC_8_6 := 0.0000;
rMatC_8_7 := 0.0000;
rMatC_8_8 := 1.0000;

rMatD_1_1 := 0.0000;
rMatD_1_2 := 0.0000;
rMatD_1_3 := 0.0000;
rMatD_1_4 := 0.0000;
rMatD_1_5 := 0.0000;
rMatD_1_6 := 0.0000;
rMatD_1_7 := 0.0000;
rMatD_1_8 := 0.0000;
rMatD_2_1 := 0.0000;
rMatD_2_2 := 0.0000;
rMatD_2_3 := 0.0000;
rMatD_2_4 := 0.0000;
rMatD_2_5 := 0.0000;
rMatD_2_6 := 0.0000;
rMatD_2_7 := 0.0000;
rMatD_2_8 := 0.0000;
rMatD_3_1 := 0.0000;
rMatD_3_2 := 0.0000;
rMatD_3_3 := 0.0000;
rMatD_3_4 := 0.0000;
rMatD_3_5 := 0.0000;
rMatD_3_6 := 0.0000;
rMatD_3_7 := 0.0000;
rMatD_3_8 := 0.0000;
rMatD_4_1 := 0.0000;
rMatD_4_2 := 0.0000;
rMatD_4_3 := 0.0000;
rMatD_4_4 := 0.0000;
rMatD_4_5 := 0.0000;
rMatD_4_6 := 0.0000;
rMatD_4_7 := 0.0000;
rMatD_4_8 := 0.0000;
rMatD_5_1 := 0.0000;
rMatD_5_2 := 0.0000;
rMatD_5_3 := 0.0000;
rMatD_5_4 := 0.0000;
rMatD_5_5 := 0.0000;
rMatD_5_6 := 0.0000;
rMatD_5_7 := 0.0000;
rMatD_5_8 := 0.0000;
rMatD_6_1 := 0.0000;
rMatD_6_2 := 0.0000;
rMatD_6_3 := 0.0000;
rMatD_6_4 := 0.0000;
rMatD_6_5 := 0.0000;
rMatD_6_6 := 0.0000;
rMatD_6_7 := 0.0000;
rMatD_6_8 := 0.0000;
rMatD_7_1 := 0.0000;
rMatD_7_2 := 0.0000;
rMatD_7_3 := 0.0000;
rMatD_7_4 := 0.0000;
rMatD_7_5 := 0.0000;
rMatD_7_6 := 0.0000;
rMatD_7_7 := 0.0000;
rMatD_7_8 := 0.0000;
rMatD_8_1 := 0.0000;
rMatD_8_2 := 0.0000;
rMatD_8_3 := 0.0000;
rMatD_8_4 := 0.0000;
rMatD_8_5 := 0.0000;
rMatD_8_6 := 0.0000;
rMatD_8_7 := 0.0000;
rMatD_8_8 := 0.0000;

rMatL_1_1 := 0.245000;
rMatL_1_2 := 0.012000;
rMatL_1_3 := 0.000000;
rMatL_1_4 := 0.035000;
rMatL_1_5 := 0.000000;
rMatL_1_6 := 0.000000;
rMatL_1_7 := 0.000000;
rMatL_1_8 := 0.000000;
rMatL_2_1 := 0.018000;
rMatL_2_2 := 0.195000;
rMatL_2_3 := 0.005000;
rMatL_2_4 := 0.022000;
rMatL_2_5 := 0.000000;
rMatL_2_6 := 0.000000;
rMatL_2_7 := 0.000000;
rMatL_2_8 := 0.000000;
rMatL_3_1 := 0.000000;
rMatL_3_2 := 0.000000;
rMatL_3_3 := 0.350000;
rMatL_3_4 := 0.000000;
rMatL_3_5 := 0.000000;
rMatL_3_6 := 0.000000;
rMatL_3_7 := 0.000000;
rMatL_3_8 := 0.000000;
rMatL_4_1 := 0.042000;
rMatL_4_2 := 0.028000;
rMatL_4_3 := 0.000000;
rMatL_4_4 := 0.280000;
rMatL_4_5 := 0.000000;
rMatL_4_6 := 0.000000;
rMatL_4_7 := 0.000000;
rMatL_4_8 := 0.000000;
rMatL_5_1 := 0.000000;
rMatL_5_2 := 0.000000;
rMatL_5_3 := 0.015000;
rMatL_5_4 := 0.000000;
rMatL_5_5 := 0.310000;
rMatL_5_6 := 0.000000;
rMatL_5_7 := 0.000000;
rMatL_5_8 := 0.000000;
rMatL_6_1 := 0.000000;
rMatL_6_2 := 0.000000;
rMatL_6_3 := 0.000000;
rMatL_6_4 := 0.000000;
rMatL_6_5 := 0.000000;
rMatL_6_6 := 0.290000;
rMatL_6_7 := 0.015000;
rMatL_6_8 := 0.000000;
rMatL_7_1 := 0.000000;
rMatL_7_2 := 0.000000;
rMatL_7_3 := 0.000000;
rMatL_7_4 := 0.000000;
rMatL_7_5 := 0.000000;
rMatL_7_6 := 0.018000;
rMatL_7_7 := 0.265000;
rMatL_7_8 := 0.000000;
rMatL_8_1 := 0.000000;
rMatL_8_2 := 0.000000;
rMatL_8_3 := 0.000000;
rMatL_8_4 := 0.005000;
rMatL_8_5 := 0.000000;
rMatL_8_6 := 0.000000;
rMatL_8_7 := 0.000000;
rMatL_8_8 := 0.220000;

(* Step 2.3: Measured Observation Vector Assembly y_meas[1..8] *)
rStateY_Meas_1 := rVotedDiffPress_Mbar;
rStateY_Meas_2 := rBedFiltrationPermeability_K;
rStateY_Meas_3 := rVotedRakeHeight_Mm;
rStateY_Meas_4 := rVotedRunoffFlow_HLH;
rStateY_Meas_5 := rVotedTurbidity_EBC;
rStateY_Meas_6 := rVotedSpargeTemp_DegC;
rStateY_Meas_7 := rTunBedTemp_DegC;
rStateY_Meas_8 := rVotedWortExtract_Plato;

(* Step 2.4: Observation Estimation y_est = C*x + D*u *)
rStateY_Est_1 := ((rMatC_1_1 * rStateX_1) + (rMatC_1_2 * rStateX_2) + (rMatC_1_3 * rStateX_3) + (rMatC_1_4 * rStateX_4) + (rMatC_1_5 * rStateX_5) + (rMatC_1_6 * rStateX_6) + (rMatC_1_7 * rStateX_7) + (rMatC_1_8 * rStateX_8)) + ((rMatD_1_1 * rInputU_1) + (rMatD_1_2 * rInputU_2) + (rMatD_1_3 * rInputU_3) + (rMatD_1_4 * rInputU_4) + (rMatD_1_5 * rInputU_5) + (rMatD_1_6 * rInputU_6) + (rMatD_1_7 * rInputU_7) + (rMatD_1_8 * rInputU_8));
rStateY_Innov_1 := rStateY_Meas_1 - rStateY_Est_1;
rStateY_Est_2 := ((rMatC_2_1 * rStateX_1) + (rMatC_2_2 * rStateX_2) + (rMatC_2_3 * rStateX_3) + (rMatC_2_4 * rStateX_4) + (rMatC_2_5 * rStateX_5) + (rMatC_2_6 * rStateX_6) + (rMatC_2_7 * rStateX_7) + (rMatC_2_8 * rStateX_8)) + ((rMatD_2_1 * rInputU_1) + (rMatD_2_2 * rInputU_2) + (rMatD_2_3 * rInputU_3) + (rMatD_2_4 * rInputU_4) + (rMatD_2_5 * rInputU_5) + (rMatD_2_6 * rInputU_6) + (rMatD_2_7 * rInputU_7) + (rMatD_2_8 * rInputU_8));
rStateY_Innov_2 := rStateY_Meas_2 - rStateY_Est_2;
rStateY_Est_3 := ((rMatC_3_1 * rStateX_1) + (rMatC_3_2 * rStateX_2) + (rMatC_3_3 * rStateX_3) + (rMatC_3_4 * rStateX_4) + (rMatC_3_5 * rStateX_5) + (rMatC_3_6 * rStateX_6) + (rMatC_3_7 * rStateX_7) + (rMatC_3_8 * rStateX_8)) + ((rMatD_3_1 * rInputU_1) + (rMatD_3_2 * rInputU_2) + (rMatD_3_3 * rInputU_3) + (rMatD_3_4 * rInputU_4) + (rMatD_3_5 * rInputU_5) + (rMatD_3_6 * rInputU_6) + (rMatD_3_7 * rInputU_7) + (rMatD_3_8 * rInputU_8));
rStateY_Innov_3 := rStateY_Meas_3 - rStateY_Est_3;
rStateY_Est_4 := ((rMatC_4_1 * rStateX_1) + (rMatC_4_2 * rStateX_2) + (rMatC_4_3 * rStateX_3) + (rMatC_4_4 * rStateX_4) + (rMatC_4_5 * rStateX_5) + (rMatC_4_6 * rStateX_6) + (rMatC_4_7 * rStateX_7) + (rMatC_4_8 * rStateX_8)) + ((rMatD_4_1 * rInputU_1) + (rMatD_4_2 * rInputU_2) + (rMatD_4_3 * rInputU_3) + (rMatD_4_4 * rInputU_4) + (rMatD_4_5 * rInputU_5) + (rMatD_4_6 * rInputU_6) + (rMatD_4_7 * rInputU_7) + (rMatD_4_8 * rInputU_8));
rStateY_Innov_4 := rStateY_Meas_4 - rStateY_Est_4;
rStateY_Est_5 := ((rMatC_5_1 * rStateX_1) + (rMatC_5_2 * rStateX_2) + (rMatC_5_3 * rStateX_3) + (rMatC_5_4 * rStateX_4) + (rMatC_5_5 * rStateX_5) + (rMatC_5_6 * rStateX_6) + (rMatC_5_7 * rStateX_7) + (rMatC_5_8 * rStateX_8)) + ((rMatD_5_1 * rInputU_1) + (rMatD_5_2 * rInputU_2) + (rMatD_5_3 * rInputU_3) + (rMatD_5_4 * rInputU_4) + (rMatD_5_5 * rInputU_5) + (rMatD_5_6 * rInputU_6) + (rMatD_5_7 * rInputU_7) + (rMatD_5_8 * rInputU_8));
rStateY_Innov_5 := rStateY_Meas_5 - rStateY_Est_5;
rStateY_Est_6 := ((rMatC_6_1 * rStateX_1) + (rMatC_6_2 * rStateX_2) + (rMatC_6_3 * rStateX_3) + (rMatC_6_4 * rStateX_4) + (rMatC_6_5 * rStateX_5) + (rMatC_6_6 * rStateX_6) + (rMatC_6_7 * rStateX_7) + (rMatC_6_8 * rStateX_8)) + ((rMatD_6_1 * rInputU_1) + (rMatD_6_2 * rInputU_2) + (rMatD_6_3 * rInputU_3) + (rMatD_6_4 * rInputU_4) + (rMatD_6_5 * rInputU_5) + (rMatD_6_6 * rInputU_6) + (rMatD_6_7 * rInputU_7) + (rMatD_6_8 * rInputU_8));
rStateY_Innov_6 := rStateY_Meas_6 - rStateY_Est_6;
rStateY_Est_7 := ((rMatC_7_1 * rStateX_1) + (rMatC_7_2 * rStateX_2) + (rMatC_7_3 * rStateX_3) + (rMatC_7_4 * rStateX_4) + (rMatC_7_5 * rStateX_5) + (rMatC_7_6 * rStateX_6) + (rMatC_7_7 * rStateX_7) + (rMatC_7_8 * rStateX_8)) + ((rMatD_7_1 * rInputU_1) + (rMatD_7_2 * rInputU_2) + (rMatD_7_3 * rInputU_3) + (rMatD_7_4 * rInputU_4) + (rMatD_7_5 * rInputU_5) + (rMatD_7_6 * rInputU_6) + (rMatD_7_7 * rInputU_7) + (rMatD_7_8 * rInputU_8));
rStateY_Innov_7 := rStateY_Meas_7 - rStateY_Est_7;
rStateY_Est_8 := ((rMatC_8_1 * rStateX_1) + (rMatC_8_2 * rStateX_2) + (rMatC_8_3 * rStateX_3) + (rMatC_8_4 * rStateX_4) + (rMatC_8_5 * rStateX_5) + (rMatC_8_6 * rStateX_6) + (rMatC_8_7 * rStateX_7) + (rMatC_8_8 * rStateX_8)) + ((rMatD_8_1 * rInputU_1) + (rMatD_8_2 * rInputU_2) + (rMatD_8_3 * rInputU_3) + (rMatD_8_4 * rInputU_4) + (rMatD_8_5 * rInputU_5) + (rMatD_8_6 * rInputU_6) + (rMatD_8_7 * rInputU_7) + (rMatD_8_8 * rInputU_8));
rStateY_Innov_8 := rStateY_Meas_8 - rStateY_Est_8;

(* Step 2.5: Prior State Prediction x_pred = A*x + B*u *)
rStateX_Pred_1 := ((rMatA_1_1 * rStateX_1) + (rMatA_1_2 * rStateX_2) + (rMatA_1_3 * rStateX_3) + (rMatA_1_4 * rStateX_4) + (rMatA_1_5 * rStateX_5) + (rMatA_1_6 * rStateX_6) + (rMatA_1_7 * rStateX_7) + (rMatA_1_8 * rStateX_8)) + ((rMatB_1_1 * rInputU_1) + (rMatB_1_2 * rInputU_2) + (rMatB_1_3 * rInputU_3) + (rMatB_1_4 * rInputU_4) + (rMatB_1_5 * rInputU_5) + (rMatB_1_6 * rInputU_6) + (rMatB_1_7 * rInputU_7) + (rMatB_1_8 * rInputU_8));
rStateX_Pred_2 := ((rMatA_2_1 * rStateX_1) + (rMatA_2_2 * rStateX_2) + (rMatA_2_3 * rStateX_3) + (rMatA_2_4 * rStateX_4) + (rMatA_2_5 * rStateX_5) + (rMatA_2_6 * rStateX_6) + (rMatA_2_7 * rStateX_7) + (rMatA_2_8 * rStateX_8)) + ((rMatB_2_1 * rInputU_1) + (rMatB_2_2 * rInputU_2) + (rMatB_2_3 * rInputU_3) + (rMatB_2_4 * rInputU_4) + (rMatB_2_5 * rInputU_5) + (rMatB_2_6 * rInputU_6) + (rMatB_2_7 * rInputU_7) + (rMatB_2_8 * rInputU_8));
rStateX_Pred_3 := ((rMatA_3_1 * rStateX_1) + (rMatA_3_2 * rStateX_2) + (rMatA_3_3 * rStateX_3) + (rMatA_3_4 * rStateX_4) + (rMatA_3_5 * rStateX_5) + (rMatA_3_6 * rStateX_6) + (rMatA_3_7 * rStateX_7) + (rMatA_3_8 * rStateX_8)) + ((rMatB_3_1 * rInputU_1) + (rMatB_3_2 * rInputU_2) + (rMatB_3_3 * rInputU_3) + (rMatB_3_4 * rInputU_4) + (rMatB_3_5 * rInputU_5) + (rMatB_3_6 * rInputU_6) + (rMatB_3_7 * rInputU_7) + (rMatB_3_8 * rInputU_8));
rStateX_Pred_4 := ((rMatA_4_1 * rStateX_1) + (rMatA_4_2 * rStateX_2) + (rMatA_4_3 * rStateX_3) + (rMatA_4_4 * rStateX_4) + (rMatA_4_5 * rStateX_5) + (rMatA_4_6 * rStateX_6) + (rMatA_4_7 * rStateX_7) + (rMatA_4_8 * rStateX_8)) + ((rMatB_4_1 * rInputU_1) + (rMatB_4_2 * rInputU_2) + (rMatB_4_3 * rInputU_3) + (rMatB_4_4 * rInputU_4) + (rMatB_4_5 * rInputU_5) + (rMatB_4_6 * rInputU_6) + (rMatB_4_7 * rInputU_7) + (rMatB_4_8 * rInputU_8));
rStateX_Pred_5 := ((rMatA_5_1 * rStateX_1) + (rMatA_5_2 * rStateX_2) + (rMatA_5_3 * rStateX_3) + (rMatA_5_4 * rStateX_4) + (rMatA_5_5 * rStateX_5) + (rMatA_5_6 * rStateX_6) + (rMatA_5_7 * rStateX_7) + (rMatA_5_8 * rStateX_8)) + ((rMatB_5_1 * rInputU_1) + (rMatB_5_2 * rInputU_2) + (rMatB_5_3 * rInputU_3) + (rMatB_5_4 * rInputU_4) + (rMatB_5_5 * rInputU_5) + (rMatB_5_6 * rInputU_6) + (rMatB_5_7 * rInputU_7) + (rMatB_5_8 * rInputU_8));
rStateX_Pred_6 := ((rMatA_6_1 * rStateX_1) + (rMatA_6_2 * rStateX_2) + (rMatA_6_3 * rStateX_3) + (rMatA_6_4 * rStateX_4) + (rMatA_6_5 * rStateX_5) + (rMatA_6_6 * rStateX_6) + (rMatA_6_7 * rStateX_7) + (rMatA_6_8 * rStateX_8)) + ((rMatB_6_1 * rInputU_1) + (rMatB_6_2 * rInputU_2) + (rMatB_6_3 * rInputU_3) + (rMatB_6_4 * rInputU_4) + (rMatB_6_5 * rInputU_5) + (rMatB_6_6 * rInputU_6) + (rMatB_6_7 * rInputU_7) + (rMatB_6_8 * rInputU_8));
rStateX_Pred_7 := ((rMatA_7_1 * rStateX_1) + (rMatA_7_2 * rStateX_2) + (rMatA_7_3 * rStateX_3) + (rMatA_7_4 * rStateX_4) + (rMatA_7_5 * rStateX_5) + (rMatA_7_6 * rStateX_6) + (rMatA_7_7 * rStateX_7) + (rMatA_7_8 * rStateX_8)) + ((rMatB_7_1 * rInputU_1) + (rMatB_7_2 * rInputU_2) + (rMatB_7_3 * rInputU_3) + (rMatB_7_4 * rInputU_4) + (rMatB_7_5 * rInputU_5) + (rMatB_7_6 * rInputU_6) + (rMatB_7_7 * rInputU_7) + (rMatB_7_8 * rInputU_8));
rStateX_Pred_8 := ((rMatA_8_1 * rStateX_1) + (rMatA_8_2 * rStateX_2) + (rMatA_8_3 * rStateX_3) + (rMatA_8_4 * rStateX_4) + (rMatA_8_5 * rStateX_5) + (rMatA_8_6 * rStateX_6) + (rMatA_8_7 * rStateX_7) + (rMatA_8_8 * rStateX_8)) + ((rMatB_8_1 * rInputU_1) + (rMatB_8_2 * rInputU_2) + (rMatB_8_3 * rInputU_3) + (rMatB_8_4 * rInputU_4) + (rMatB_8_5 * rInputU_5) + (rMatB_8_6 * rInputU_6) + (rMatB_8_7 * rInputU_7) + (rMatB_8_8 * rInputU_8));

(* Step 2.6: State Correction via Luenberger Innovation Gain: x[k+1] = x_pred + L*innov *)
rStateX_1 := rStateX_Pred_1 + ((rMatL_1_1 * rStateY_Innov_1) + (rMatL_1_2 * rStateY_Innov_2) + (rMatL_1_3 * rStateY_Innov_3) + (rMatL_1_4 * rStateY_Innov_4) + (rMatL_1_5 * rStateY_Innov_5) + (rMatL_1_6 * rStateY_Innov_6) + (rMatL_1_7 * rStateY_Innov_7) + (rMatL_1_8 * rStateY_Innov_8));
rStateX_2 := rStateX_Pred_2 + ((rMatL_2_1 * rStateY_Innov_1) + (rMatL_2_2 * rStateY_Innov_2) + (rMatL_2_3 * rStateY_Innov_3) + (rMatL_2_4 * rStateY_Innov_4) + (rMatL_2_5 * rStateY_Innov_5) + (rMatL_2_6 * rStateY_Innov_6) + (rMatL_2_7 * rStateY_Innov_7) + (rMatL_2_8 * rStateY_Innov_8));
rStateX_3 := rStateX_Pred_3 + ((rMatL_3_1 * rStateY_Innov_1) + (rMatL_3_2 * rStateY_Innov_2) + (rMatL_3_3 * rStateY_Innov_3) + (rMatL_3_4 * rStateY_Innov_4) + (rMatL_3_5 * rStateY_Innov_5) + (rMatL_3_6 * rStateY_Innov_6) + (rMatL_3_7 * rStateY_Innov_7) + (rMatL_3_8 * rStateY_Innov_8));
rStateX_4 := rStateX_Pred_4 + ((rMatL_4_1 * rStateY_Innov_1) + (rMatL_4_2 * rStateY_Innov_2) + (rMatL_4_3 * rStateY_Innov_3) + (rMatL_4_4 * rStateY_Innov_4) + (rMatL_4_5 * rStateY_Innov_5) + (rMatL_4_6 * rStateY_Innov_6) + (rMatL_4_7 * rStateY_Innov_7) + (rMatL_4_8 * rStateY_Innov_8));
rStateX_5 := rStateX_Pred_5 + ((rMatL_5_1 * rStateY_Innov_1) + (rMatL_5_2 * rStateY_Innov_2) + (rMatL_5_3 * rStateY_Innov_3) + (rMatL_5_4 * rStateY_Innov_4) + (rMatL_5_5 * rStateY_Innov_5) + (rMatL_5_6 * rStateY_Innov_6) + (rMatL_5_7 * rStateY_Innov_7) + (rMatL_5_8 * rStateY_Innov_8));
rStateX_6 := rStateX_Pred_6 + ((rMatL_6_1 * rStateY_Innov_1) + (rMatL_6_2 * rStateY_Innov_2) + (rMatL_6_3 * rStateY_Innov_3) + (rMatL_6_4 * rStateY_Innov_4) + (rMatL_6_5 * rStateY_Innov_5) + (rMatL_6_6 * rStateY_Innov_6) + (rMatL_6_7 * rStateY_Innov_7) + (rMatL_6_8 * rStateY_Innov_8));
rStateX_7 := rStateX_Pred_7 + ((rMatL_7_1 * rStateY_Innov_1) + (rMatL_7_2 * rStateY_Innov_2) + (rMatL_7_3 * rStateY_Innov_3) + (rMatL_7_4 * rStateY_Innov_4) + (rMatL_7_5 * rStateY_Innov_5) + (rMatL_7_6 * rStateY_Innov_6) + (rMatL_7_7 * rStateY_Innov_7) + (rMatL_7_8 * rStateY_Innov_8));
rStateX_8 := rStateX_Pred_8 + ((rMatL_8_1 * rStateY_Innov_1) + (rMatL_8_2 * rStateY_Innov_2) + (rMatL_8_3 * rStateY_Innov_3) + (rMatL_8_4 * rStateY_Innov_4) + (rMatL_8_5 * rStateY_Innov_5) + (rMatL_8_6 * rStateY_Innov_6) + (rMatL_8_7 * rStateY_Innov_7) + (rMatL_8_8 * rStateY_Innov_8));

(* Step 2.7: Cyber-Physical State Bounding & Non-Physical Value Clamping *)
IF (rStateX_1 < 0.0) THEN rStateX_1 := 0.0; END_IF; (* dP cannot be negative *)
IF (rStateX_2 < 1.0) THEN rStateX_2 := 1.0; END_IF; (* Kperm minimum floor *)
IF (rStateX_3 < rMinRakeSafetyFloorMm) THEN rStateX_3 := rMinRakeSafetyFloorMm; END_IF;
IF (rStateX_3 > rMaxRakeHeightMm) THEN rStateX_3 := rMaxRakeHeightMm; END_IF;
IF (rStateX_4 < 0.0) THEN rStateX_4 := 0.0; END_IF; (* Runoff flow floor *)
IF (rStateX_5 < 0.0) THEN rStateX_5 := 0.0; END_IF; (* Turbidity floor *)
IF (rStateX_6 < 10.0) THEN rStateX_6 := 10.0; END_IF;
IF (rStateX_6 > 98.0) THEN rStateX_6 := 98.0; END_IF;
IF (rStateX_7 < 10.0) THEN rStateX_7 := 10.0; END_IF;
IF (rStateX_7 > 98.0) THEN rStateX_7 := 98.0; END_IF;
IF (rStateX_8 < 0.0) THEN rStateX_8 := 0.0; END_IF; (* Plato floor *)

(* ==================================================================================================================== *)
(* PHASE 3: RECEDING-HORIZON MPC OPTIMIZATION WITH UNROLLED PGD & ACTUATOR SLEW LIMITS                                 *)
(* ==================================================================================================================== *)
(* Prediction Horizon: N = 8 stages; 8 States (dP, Kperm, h_rake, Q_runoff, Turb, T_sparge, T_bed, Plato)              *)
(* Control Inputs:     u1=PumpVFD[%], u2=ThrottlingValve[%], u3=LiftVel[mm/s], u4=RakeSpeed[rpm],                     *)
(*                     u5=KettleDivert[0..1], u6=SpargeFlow[%], u7=SteamValve[%], u8=ColdTrim[%]                     *)
(* ==================================================================================================================== *)

(* Step 3.1: Regime-Dependent Dynamic Reference Trajectory x_ref[1..8] and u_ref[1..8] *)
IF (iPackMLState = 6) THEN
    (* PackML EXECUTE: Sub-phase specific trajectory targets *)
    IF (iLauterSubPhase = 1) THEN
        (* Sub-Phase 1: Underlet Pre-Heat Fill (76 C water below false bottom screen) *)
        rStateX_Ref_1 := 15.0; rStateX_Ref_2 := 240.0; rStateX_Ref_3 := 580.0; rStateX_Ref_4 := 0.0;
        rStateX_Ref_5 := 35.0; rStateX_Ref_6 := rRecipeUnderletTempDegC; rStateX_Ref_7 := 74.0; rStateX_Ref_8 := 0.0;
        rInputU_Ref_1 := 0.0; rInputU_Ref_2 := 0.0; rInputU_Ref_3 := 0.0; rInputU_Ref_4 := 0.0;
        rInputU_Ref_5 := 0.0; rInputU_Ref_6 := 0.0; rInputU_Ref_7 := 62.0; rInputU_Ref_8 := 0.0;
    ELSIF (iLauterSubPhase = 2) THEN
        (* Sub-Phase 2: Mash Intake Transfer & Gentle Rotary Bed Leveling *)
        rStateX_Ref_1 := 25.0; rStateX_Ref_2 := 210.0; rStateX_Ref_3 := 350.0; rStateX_Ref_4 := 0.0;
        rStateX_Ref_5 := 80.0; rStateX_Ref_6 := rRecipeSpargeTempSP_DegC; rStateX_Ref_7 := 75.0; rStateX_Ref_8 := rRecipeTargetFirstWortPlato;
        rInputU_Ref_1 := 0.0; rInputU_Ref_2 := 0.0; rInputU_Ref_3 := 0.0; rInputU_Ref_4 := 1.2;
        rInputU_Ref_5 := 0.0; rInputU_Ref_6 := 0.0; rInputU_Ref_7 := 50.0; rInputU_Ref_8 := 5.0;
    ELSIF (iLauterSubPhase = 3) THEN
        (* Sub-Phase 3: Quiescent Mash Settling Rest (Natural Filter Bed Formation) *)
        rStateX_Ref_1 := 20.0; rStateX_Ref_2 := 190.0; rStateX_Ref_3 := 600.0; rStateX_Ref_4 := 0.0;
        rStateX_Ref_5 := 55.0; rStateX_Ref_6 := rRecipeSpargeTempSP_DegC; rStateX_Ref_7 := 75.5; rStateX_Ref_8 := rRecipeTargetFirstWortPlato;
        rInputU_Ref_1 := 0.0; rInputU_Ref_2 := 0.0; rInputU_Ref_3 := 0.0; rInputU_Ref_4 := 0.0;
        rInputU_Ref_5 := 0.0; rInputU_Ref_6 := 0.0; rInputU_Ref_7 := 48.0; rInputU_Ref_8 := 6.0;
    ELSIF (iLauterSubPhase = 4) THEN
        (* Sub-Phase 4: Vorlauf Closed-Loop Turbidity Recirculation *)
        rStateX_Ref_1 := 65.0; rStateX_Ref_2 := 165.0; rStateX_Ref_3 := 580.0; rStateX_Ref_4 := 0.55 * rRecipeTargetRunoffFlowHLH;
        rStateX_Ref_5 := 8.5; rStateX_Ref_6 := rRecipeSpargeTempSP_DegC; rStateX_Ref_7 := 76.0; rStateX_Ref_8 := rRecipeTargetFirstWortPlato;
        rInputU_Ref_1 := 38.0; rInputU_Ref_2 := 65.0; rInputU_Ref_3 := 0.0; rInputU_Ref_4 := 0.0;
        rInputU_Ref_5 := 0.0; rInputU_Ref_6 := 0.0; rInputU_Ref_7 := 52.0; rInputU_Ref_8 := 6.0;
    ELSIF (iLauterSubPhase = 5) THEN
        (* Sub-Phase 5: First Wort High-Gravity Run-Off to Kettle *)
        rStateX_Ref_1 := 85.0; rStateX_Ref_2 := 150.0; rStateX_Ref_3 := 280.0; rStateX_Ref_4 := 0.85 * rRecipeTargetRunoffFlowHLH;
        rStateX_Ref_5 := 6.0; rStateX_Ref_6 := rRecipeSpargeTempSP_DegC; rStateX_Ref_7 := 76.5; rStateX_Ref_8 := rRecipeTargetFirstWortPlato;
        rInputU_Ref_1 := 62.0; rInputU_Ref_2 := 82.0; rInputU_Ref_3 := 0.0; rInputU_Ref_4 := 0.6;
        rInputU_Ref_5 := 1.0; rInputU_Ref_6 := 0.0; rInputU_Ref_7 := 52.0; rInputU_Ref_8 := 8.0;
    ELSIF (iLauterSubPhase = 6) THEN
        (* Sub-Phase 6: Active 78 C Sparging Stage 1 & Gentle Surface Raking *)
        rStateX_Ref_1 := 95.0; rStateX_Ref_2 := 135.0; rStateX_Ref_3 := 220.0; rStateX_Ref_4 := rRecipeTargetRunoffFlowHLH;
        rStateX_Ref_5 := 7.0; rStateX_Ref_6 := rRecipeSpargeTempSP_DegC; rStateX_Ref_7 := 77.2; rStateX_Ref_8 := 12.5;
        rInputU_Ref_1 := 72.0; rInputU_Ref_2 := 88.0; rInputU_Ref_3 := 0.0; rInputU_Ref_4 := 1.2;
        rInputU_Ref_5 := 1.0; rInputU_Ref_6 := 72.0; rInputU_Ref_7 := 62.0; rInputU_Ref_8 := 4.0;
    ELSIF (iLauterSubPhase = 7) THEN
        (* Sub-Phase 7: Active Sparging Stage 2 & Dynamic Rake Grain Fluffing Profile *)
        rStateX_Ref_1 := 105.0; rStateX_Ref_2 := 120.0; rStateX_Ref_3 := 140.0; rStateX_Ref_4 := rRecipeTargetRunoffFlowHLH;
        rStateX_Ref_5 := 7.5; rStateX_Ref_6 := rRecipeSpargeTempSP_DegC; rStateX_Ref_7 := 77.8; rStateX_Ref_8 := 7.8;
        rInputU_Ref_1 := 76.0; rInputU_Ref_2 := 92.0; rInputU_Ref_3 := 0.0; rInputU_Ref_4 := 2.2;
        rInputU_Ref_5 := 1.0; rInputU_Ref_6 := 80.0; rInputU_Ref_7 := 65.0; rInputU_Ref_8 := 4.0;
    ELSIF (iLauterSubPhase = 8) THEN
        (* Sub-Phase 8: Active Sparging Stage 3 & Extract Depletion Monitoring *)
        rStateX_Ref_1 := 110.0; rStateX_Ref_2 := 110.0; rStateX_Ref_3 := 80.0; rStateX_Ref_4 := 0.95 * rRecipeTargetRunoffFlowHLH;
        rStateX_Ref_5 := 8.0; rStateX_Ref_6 := rRecipeSpargeTempSP_DegC; rStateX_Ref_7 := 78.0; rStateX_Ref_8 := 4.2;
        rInputU_Ref_1 := 70.0; rInputU_Ref_2 := 95.0; rInputU_Ref_3 := 0.0; rInputU_Ref_4 := 2.5;
        rInputU_Ref_5 := 1.0; rInputU_Ref_6 := 65.0; rInputU_Ref_7 := 60.0; rInputU_Ref_8 := 5.0;
    ELSIF (iLauterSubPhase = 9) THEN
        (* Sub-Phase 9: Last Runnings Deep-Cut Extraction (Low Knife Elevation) *)
        rStateX_Ref_1 := 115.0; rStateX_Ref_2 := 100.0; rStateX_Ref_3 := 40.0; rStateX_Ref_4 := 0.85 * rRecipeTargetRunoffFlowHLH;
        rStateX_Ref_5 := 9.5; rStateX_Ref_6 := rRecipeSpargeTempSP_DegC; rStateX_Ref_7 := 78.0; rStateX_Ref_8 := 2.0;
        rInputU_Ref_1 := 65.0; rInputU_Ref_2 := 95.0; rInputU_Ref_3 := 0.0; rInputU_Ref_4 := 2.8;
        rInputU_Ref_5 := 1.0; rInputU_Ref_6 := 40.0; rInputU_Ref_7 := 55.0; rInputU_Ref_8 := 5.0;
    ELSIF (iLauterSubPhase = 10) THEN
        (* Sub-Phase 10: Bed Dry Drain (Suction Drain Before Spent Grain Plow) *)
        rStateX_Ref_1 := 40.0; rStateX_Ref_2 := 90.0; rStateX_Ref_3 := 580.0; rStateX_Ref_4 := 120.0;
        rStateX_Ref_5 := 12.0; rStateX_Ref_6 := 75.0; rStateX_Ref_7 := 74.0; rStateX_Ref_8 := 0.8;
        rInputU_Ref_1 := 35.0; rInputU_Ref_2 := 100.0; rInputU_Ref_3 := 0.0; rInputU_Ref_4 := 0.0;
        rInputU_Ref_5 := 1.0; rInputU_Ref_6 := 0.0; rInputU_Ref_7 := 20.0; rInputU_Ref_8 := 10.0;
    ELSIF (iLauterSubPhase = 11) THEN
        (* Sub-Phase 11: Spent Grain Dual-Blade Discharge Plow Sequence *)
        rStateX_Ref_1 := 0.0; rStateX_Ref_2 := 50.0; rStateX_Ref_3 := rMinRakeSafetyFloorMm; rStateX_Ref_4 := 0.0;
        rStateX_Ref_5 := 0.0; rStateX_Ref_6 := 20.0; rStateX_Ref_7 := 65.0; rStateX_Ref_8 := 0.0;
        rInputU_Ref_1 := 0.0; rInputU_Ref_2 := 0.0; rInputU_Ref_3 := 0.0; rInputU_Ref_4 := -0.8;
        rInputU_Ref_5 := 0.0; rInputU_Ref_6 := 0.0; rInputU_Ref_7 := 0.0; rInputU_Ref_8 := 0.0;
    ELSE
        (* Sub-Phase 12: Post-Drain CIP Sanitization *)
        rStateX_Ref_1 := 0.0; rStateX_Ref_2 := 200.0; rStateX_Ref_3 := 450.0; rStateX_Ref_4 := 0.0;
        rStateX_Ref_5 := 0.0; rStateX_Ref_6 := 82.0; rStateX_Ref_7 := 80.0; rStateX_Ref_8 := 0.0;
        rInputU_Ref_1 := 0.0; rInputU_Ref_2 := 0.0; rInputU_Ref_3 := 0.0; rInputU_Ref_4 := 1.0;
        rInputU_Ref_5 := 0.0; rInputU_Ref_6 := 0.0; rInputU_Ref_7 := 75.0; rInputU_Ref_8 := 0.0;
    END_IF;
ELSIF (iPackMLState = 10) OR (iPackMLState = 11) OR (iPackMLState = 13) THEN
    (* PackML HOLDING / HELD / SUSPENDING: Maintain grain bed blanket *)
    rStateX_Ref_1 := 30.0; rStateX_Ref_2 := 140.0; rStateX_Ref_3 := 580.0; rStateX_Ref_4 := 0.0;
    rStateX_Ref_5 := 10.0; rStateX_Ref_6 := rRecipeSpargeTempSP_DegC; rStateX_Ref_7 := 76.0; rStateX_Ref_8 := rStateX_8;
    rInputU_Ref_1 := 0.0; rInputU_Ref_2 := 10.0; rInputU_Ref_3 := 0.0; rInputU_Ref_4 := 0.0;
    rInputU_Ref_5 := 0.0; rInputU_Ref_6 := 0.0; rInputU_Ref_7 := 35.0; rInputU_Ref_8 := 10.0;
ELSE
    (* Safe Idle / Stopped / Aborted Reference Setpoint *)
    rStateX_Ref_1 := 0.0; rStateX_Ref_2 := 180.0; rStateX_Ref_3 := 600.0; rStateX_Ref_4 := 0.0;
    rStateX_Ref_5 := 5.0; rStateX_Ref_6 := 75.0; rStateX_Ref_7 := 70.0; rStateX_Ref_8 := 0.0;
    rInputU_Ref_1 := 0.0; rInputU_Ref_2 := 0.0; rInputU_Ref_3 := 0.0; rInputU_Ref_4 := 0.0;
    rInputU_Ref_5 := 0.0; rInputU_Ref_6 := 0.0; rInputU_Ref_7 := 0.0; rInputU_Ref_8 := 0.0;
END_IF;

(* Adaptive Differential-Pressure Feedforward Rake Penetration Target *)
IF (iPackMLState = 6) AND (iLauterSubPhase >= 5) AND (iLauterSubPhase <= 9) THEN
    IF (rVotedDiffPress_Mbar > rRecipeMaxDifferentialPressMbar) THEN
        (* High bed compaction: lower rake to cut compressed grain strata and slow pump *)
        rStateX_Ref_3 := MAX(rMinRakeSafetyFloorMm + 10.0, rVotedRakeHeight_Mm - 30.0);
        rStateX_Ref_4 := 0.70 * rRecipeTargetRunoffFlowHLH;
        rInputU_Ref_4 := rRakeHighCompactionSpeedRpm;
    ELSIF (rVotedDiffPress_Mbar > (0.85 * rRecipeMaxDifferentialPressMbar)) THEN
        rStateX_Ref_3 := MAX(rMinRakeSafetyFloorMm + 25.0, rStateX_Ref_3 - 15.0);
        rInputU_Ref_4 := 2.0;
    END_IF;
END_IF;

(* Step 3.2: Warm-Start MPC Prediction Horizon Shift *)
rMPC_X_h0_1 := rStateX_1;
rMPC_X_h0_2 := rStateX_2;
rMPC_X_h0_3 := rStateX_3;
rMPC_X_h0_4 := rStateX_4;
rMPC_X_h0_5 := rStateX_5;
rMPC_X_h0_6 := rStateX_6;
rMPC_X_h0_7 := rStateX_7;
rMPC_X_h0_8 := rStateX_8;
rMPC_U_h0_1 := rMPC_U_h1_1;
rMPC_U_h0_2 := rMPC_U_h1_2;
rMPC_U_h0_3 := rMPC_U_h1_3;
rMPC_U_h0_4 := rMPC_U_h1_4;
rMPC_U_h0_5 := rMPC_U_h1_5;
rMPC_U_h0_6 := rMPC_U_h1_6;
rMPC_U_h0_7 := rMPC_U_h1_7;
rMPC_U_h0_8 := rMPC_U_h1_8;
rMPC_U_h1_1 := rMPC_U_h2_1;
rMPC_U_h1_2 := rMPC_U_h2_2;
rMPC_U_h1_3 := rMPC_U_h2_3;
rMPC_U_h1_4 := rMPC_U_h2_4;
rMPC_U_h1_5 := rMPC_U_h2_5;
rMPC_U_h1_6 := rMPC_U_h2_6;
rMPC_U_h1_7 := rMPC_U_h2_7;
rMPC_U_h1_8 := rMPC_U_h2_8;
rMPC_U_h2_1 := rMPC_U_h3_1;
rMPC_U_h2_2 := rMPC_U_h3_2;
rMPC_U_h2_3 := rMPC_U_h3_3;
rMPC_U_h2_4 := rMPC_U_h3_4;
rMPC_U_h2_5 := rMPC_U_h3_5;
rMPC_U_h2_6 := rMPC_U_h3_6;
rMPC_U_h2_7 := rMPC_U_h3_7;
rMPC_U_h2_8 := rMPC_U_h3_8;
rMPC_U_h3_1 := rMPC_U_h4_1;
rMPC_U_h3_2 := rMPC_U_h4_2;
rMPC_U_h3_3 := rMPC_U_h4_3;
rMPC_U_h3_4 := rMPC_U_h4_4;
rMPC_U_h3_5 := rMPC_U_h4_5;
rMPC_U_h3_6 := rMPC_U_h4_6;
rMPC_U_h3_7 := rMPC_U_h4_7;
rMPC_U_h3_8 := rMPC_U_h4_8;
rMPC_U_h4_1 := rMPC_U_h5_1;
rMPC_U_h4_2 := rMPC_U_h5_2;
rMPC_U_h4_3 := rMPC_U_h5_3;
rMPC_U_h4_4 := rMPC_U_h5_4;
rMPC_U_h4_5 := rMPC_U_h5_5;
rMPC_U_h4_6 := rMPC_U_h5_6;
rMPC_U_h4_7 := rMPC_U_h5_7;
rMPC_U_h4_8 := rMPC_U_h5_8;
rMPC_U_h5_1 := rMPC_U_h6_1;
rMPC_U_h5_2 := rMPC_U_h6_2;
rMPC_U_h5_3 := rMPC_U_h6_3;
rMPC_U_h5_4 := rMPC_U_h6_4;
rMPC_U_h5_5 := rMPC_U_h6_5;
rMPC_U_h5_6 := rMPC_U_h6_6;
rMPC_U_h5_7 := rMPC_U_h6_7;
rMPC_U_h5_8 := rMPC_U_h6_8;
rMPC_U_h6_1 := rMPC_U_h7_1;
rMPC_U_h6_2 := rMPC_U_h7_2;
rMPC_U_h6_3 := rMPC_U_h7_3;
rMPC_U_h6_4 := rMPC_U_h7_4;
rMPC_U_h6_5 := rMPC_U_h7_5;
rMPC_U_h6_6 := rMPC_U_h7_6;
rMPC_U_h6_7 := rMPC_U_h7_7;
rMPC_U_h6_8 := rMPC_U_h7_8;
rMPC_U_h7_1 := rInputU_Ref_1;
rMPC_U_h7_2 := rInputU_Ref_2;
rMPC_U_h7_3 := rInputU_Ref_3;
rMPC_U_h7_4 := rInputU_Ref_4;
rMPC_U_h7_5 := rInputU_Ref_5;
rMPC_U_h7_6 := rInputU_Ref_6;
rMPC_U_h7_7 := rInputU_Ref_7;
rMPC_U_h7_8 := rInputU_Ref_8;
rMPC_PrevCost := 1.0E12;

(* -------------------------------------------------------------------------------------------------------------------- *)
(* MPC Unrolled Projected Gradient Descent (PGD) Iteration 1 of 1 *)
(* -------------------------------------------------------------------------------------------------------------------- *)
(* 1A: Forward State Prediction Rollout h = 0 -> 8 *)
(* Stage h=0 -> h=1 *)
rMPC_X_h1_1 := ((rMatA_1_1 * rMPC_X_h0_1) + (rMatA_1_2 * rMPC_X_h0_2) + (rMatA_1_3 * rMPC_X_h0_3) + (rMatA_1_4 * rMPC_X_h0_4) + (rMatA_1_5 * rMPC_X_h0_5) + (rMatA_1_6 * rMPC_X_h0_6) + (rMatA_1_7 * rMPC_X_h0_7) + (rMatA_1_8 * rMPC_X_h0_8)) + ((rMatB_1_1 * rMPC_U_h0_1) + (rMatB_1_2 * rMPC_U_h0_2) + (rMatB_1_3 * rMPC_U_h0_3) + (rMatB_1_4 * rMPC_U_h0_4) + (rMatB_1_5 * rMPC_U_h0_5) + (rMatB_1_6 * rMPC_U_h0_6) + (rMatB_1_7 * rMPC_U_h0_7) + (rMatB_1_8 * rMPC_U_h0_8));
rMPC_X_h1_2 := ((rMatA_2_1 * rMPC_X_h0_1) + (rMatA_2_2 * rMPC_X_h0_2) + (rMatA_2_3 * rMPC_X_h0_3) + (rMatA_2_4 * rMPC_X_h0_4) + (rMatA_2_5 * rMPC_X_h0_5) + (rMatA_2_6 * rMPC_X_h0_6) + (rMatA_2_7 * rMPC_X_h0_7) + (rMatA_2_8 * rMPC_X_h0_8)) + ((rMatB_2_1 * rMPC_U_h0_1) + (rMatB_2_2 * rMPC_U_h0_2) + (rMatB_2_3 * rMPC_U_h0_3) + (rMatB_2_4 * rMPC_U_h0_4) + (rMatB_2_5 * rMPC_U_h0_5) + (rMatB_2_6 * rMPC_U_h0_6) + (rMatB_2_7 * rMPC_U_h0_7) + (rMatB_2_8 * rMPC_U_h0_8));
rMPC_X_h1_3 := ((rMatA_3_1 * rMPC_X_h0_1) + (rMatA_3_2 * rMPC_X_h0_2) + (rMatA_3_3 * rMPC_X_h0_3) + (rMatA_3_4 * rMPC_X_h0_4) + (rMatA_3_5 * rMPC_X_h0_5) + (rMatA_3_6 * rMPC_X_h0_6) + (rMatA_3_7 * rMPC_X_h0_7) + (rMatA_3_8 * rMPC_X_h0_8)) + ((rMatB_3_1 * rMPC_U_h0_1) + (rMatB_3_2 * rMPC_U_h0_2) + (rMatB_3_3 * rMPC_U_h0_3) + (rMatB_3_4 * rMPC_U_h0_4) + (rMatB_3_5 * rMPC_U_h0_5) + (rMatB_3_6 * rMPC_U_h0_6) + (rMatB_3_7 * rMPC_U_h0_7) + (rMatB_3_8 * rMPC_U_h0_8));
rMPC_X_h1_4 := ((rMatA_4_1 * rMPC_X_h0_1) + (rMatA_4_2 * rMPC_X_h0_2) + (rMatA_4_3 * rMPC_X_h0_3) + (rMatA_4_4 * rMPC_X_h0_4) + (rMatA_4_5 * rMPC_X_h0_5) + (rMatA_4_6 * rMPC_X_h0_6) + (rMatA_4_7 * rMPC_X_h0_7) + (rMatA_4_8 * rMPC_X_h0_8)) + ((rMatB_4_1 * rMPC_U_h0_1) + (rMatB_4_2 * rMPC_U_h0_2) + (rMatB_4_3 * rMPC_U_h0_3) + (rMatB_4_4 * rMPC_U_h0_4) + (rMatB_4_5 * rMPC_U_h0_5) + (rMatB_4_6 * rMPC_U_h0_6) + (rMatB_4_7 * rMPC_U_h0_7) + (rMatB_4_8 * rMPC_U_h0_8));
rMPC_X_h1_5 := ((rMatA_5_1 * rMPC_X_h0_1) + (rMatA_5_2 * rMPC_X_h0_2) + (rMatA_5_3 * rMPC_X_h0_3) + (rMatA_5_4 * rMPC_X_h0_4) + (rMatA_5_5 * rMPC_X_h0_5) + (rMatA_5_6 * rMPC_X_h0_6) + (rMatA_5_7 * rMPC_X_h0_7) + (rMatA_5_8 * rMPC_X_h0_8)) + ((rMatB_5_1 * rMPC_U_h0_1) + (rMatB_5_2 * rMPC_U_h0_2) + (rMatB_5_3 * rMPC_U_h0_3) + (rMatB_5_4 * rMPC_U_h0_4) + (rMatB_5_5 * rMPC_U_h0_5) + (rMatB_5_6 * rMPC_U_h0_6) + (rMatB_5_7 * rMPC_U_h0_7) + (rMatB_5_8 * rMPC_U_h0_8));
rMPC_X_h1_6 := ((rMatA_6_1 * rMPC_X_h0_1) + (rMatA_6_2 * rMPC_X_h0_2) + (rMatA_6_3 * rMPC_X_h0_3) + (rMatA_6_4 * rMPC_X_h0_4) + (rMatA_6_5 * rMPC_X_h0_5) + (rMatA_6_6 * rMPC_X_h0_6) + (rMatA_6_7 * rMPC_X_h0_7) + (rMatA_6_8 * rMPC_X_h0_8)) + ((rMatB_6_1 * rMPC_U_h0_1) + (rMatB_6_2 * rMPC_U_h0_2) + (rMatB_6_3 * rMPC_U_h0_3) + (rMatB_6_4 * rMPC_U_h0_4) + (rMatB_6_5 * rMPC_U_h0_5) + (rMatB_6_6 * rMPC_U_h0_6) + (rMatB_6_7 * rMPC_U_h0_7) + (rMatB_6_8 * rMPC_U_h0_8));
rMPC_X_h1_7 := ((rMatA_7_1 * rMPC_X_h0_1) + (rMatA_7_2 * rMPC_X_h0_2) + (rMatA_7_3 * rMPC_X_h0_3) + (rMatA_7_4 * rMPC_X_h0_4) + (rMatA_7_5 * rMPC_X_h0_5) + (rMatA_7_6 * rMPC_X_h0_6) + (rMatA_7_7 * rMPC_X_h0_7) + (rMatA_7_8 * rMPC_X_h0_8)) + ((rMatB_7_1 * rMPC_U_h0_1) + (rMatB_7_2 * rMPC_U_h0_2) + (rMatB_7_3 * rMPC_U_h0_3) + (rMatB_7_4 * rMPC_U_h0_4) + (rMatB_7_5 * rMPC_U_h0_5) + (rMatB_7_6 * rMPC_U_h0_6) + (rMatB_7_7 * rMPC_U_h0_7) + (rMatB_7_8 * rMPC_U_h0_8));
rMPC_X_h1_8 := ((rMatA_8_1 * rMPC_X_h0_1) + (rMatA_8_2 * rMPC_X_h0_2) + (rMatA_8_3 * rMPC_X_h0_3) + (rMatA_8_4 * rMPC_X_h0_4) + (rMatA_8_5 * rMPC_X_h0_5) + (rMatA_8_6 * rMPC_X_h0_6) + (rMatA_8_7 * rMPC_X_h0_7) + (rMatA_8_8 * rMPC_X_h0_8)) + ((rMatB_8_1 * rMPC_U_h0_1) + (rMatB_8_2 * rMPC_U_h0_2) + (rMatB_8_3 * rMPC_U_h0_3) + (rMatB_8_4 * rMPC_U_h0_4) + (rMatB_8_5 * rMPC_U_h0_5) + (rMatB_8_6 * rMPC_U_h0_6) + (rMatB_8_7 * rMPC_U_h0_7) + (rMatB_8_8 * rMPC_U_h0_8));

(* Stage h=1 -> h=2 *)
rMPC_X_h2_1 := ((rMatA_1_1 * rMPC_X_h1_1) + (rMatA_1_2 * rMPC_X_h1_2) + (rMatA_1_3 * rMPC_X_h1_3) + (rMatA_1_4 * rMPC_X_h1_4) + (rMatA_1_5 * rMPC_X_h1_5) + (rMatA_1_6 * rMPC_X_h1_6) + (rMatA_1_7 * rMPC_X_h1_7) + (rMatA_1_8 * rMPC_X_h1_8)) + ((rMatB_1_1 * rMPC_U_h1_1) + (rMatB_1_2 * rMPC_U_h1_2) + (rMatB_1_3 * rMPC_U_h1_3) + (rMatB_1_4 * rMPC_U_h1_4) + (rMatB_1_5 * rMPC_U_h1_5) + (rMatB_1_6 * rMPC_U_h1_6) + (rMatB_1_7 * rMPC_U_h1_7) + (rMatB_1_8 * rMPC_U_h1_8));
rMPC_X_h2_2 := ((rMatA_2_1 * rMPC_X_h1_1) + (rMatA_2_2 * rMPC_X_h1_2) + (rMatA_2_3 * rMPC_X_h1_3) + (rMatA_2_4 * rMPC_X_h1_4) + (rMatA_2_5 * rMPC_X_h1_5) + (rMatA_2_6 * rMPC_X_h1_6) + (rMatA_2_7 * rMPC_X_h1_7) + (rMatA_2_8 * rMPC_X_h1_8)) + ((rMatB_2_1 * rMPC_U_h1_1) + (rMatB_2_2 * rMPC_U_h1_2) + (rMatB_2_3 * rMPC_U_h1_3) + (rMatB_2_4 * rMPC_U_h1_4) + (rMatB_2_5 * rMPC_U_h1_5) + (rMatB_2_6 * rMPC_U_h1_6) + (rMatB_2_7 * rMPC_U_h1_7) + (rMatB_2_8 * rMPC_U_h1_8));
rMPC_X_h2_3 := ((rMatA_3_1 * rMPC_X_h1_1) + (rMatA_3_2 * rMPC_X_h1_2) + (rMatA_3_3 * rMPC_X_h1_3) + (rMatA_3_4 * rMPC_X_h1_4) + (rMatA_3_5 * rMPC_X_h1_5) + (rMatA_3_6 * rMPC_X_h1_6) + (rMatA_3_7 * rMPC_X_h1_7) + (rMatA_3_8 * rMPC_X_h1_8)) + ((rMatB_3_1 * rMPC_U_h1_1) + (rMatB_3_2 * rMPC_U_h1_2) + (rMatB_3_3 * rMPC_U_h1_3) + (rMatB_3_4 * rMPC_U_h1_4) + (rMatB_3_5 * rMPC_U_h1_5) + (rMatB_3_6 * rMPC_U_h1_6) + (rMatB_3_7 * rMPC_U_h1_7) + (rMatB_3_8 * rMPC_U_h1_8));
rMPC_X_h2_4 := ((rMatA_4_1 * rMPC_X_h1_1) + (rMatA_4_2 * rMPC_X_h1_2) + (rMatA_4_3 * rMPC_X_h1_3) + (rMatA_4_4 * rMPC_X_h1_4) + (rMatA_4_5 * rMPC_X_h1_5) + (rMatA_4_6 * rMPC_X_h1_6) + (rMatA_4_7 * rMPC_X_h1_7) + (rMatA_4_8 * rMPC_X_h1_8)) + ((rMatB_4_1 * rMPC_U_h1_1) + (rMatB_4_2 * rMPC_U_h1_2) + (rMatB_4_3 * rMPC_U_h1_3) + (rMatB_4_4 * rMPC_U_h1_4) + (rMatB_4_5 * rMPC_U_h1_5) + (rMatB_4_6 * rMPC_U_h1_6) + (rMatB_4_7 * rMPC_U_h1_7) + (rMatB_4_8 * rMPC_U_h1_8));
rMPC_X_h2_5 := ((rMatA_5_1 * rMPC_X_h1_1) + (rMatA_5_2 * rMPC_X_h1_2) + (rMatA_5_3 * rMPC_X_h1_3) + (rMatA_5_4 * rMPC_X_h1_4) + (rMatA_5_5 * rMPC_X_h1_5) + (rMatA_5_6 * rMPC_X_h1_6) + (rMatA_5_7 * rMPC_X_h1_7) + (rMatA_5_8 * rMPC_X_h1_8)) + ((rMatB_5_1 * rMPC_U_h1_1) + (rMatB_5_2 * rMPC_U_h1_2) + (rMatB_5_3 * rMPC_U_h1_3) + (rMatB_5_4 * rMPC_U_h1_4) + (rMatB_5_5 * rMPC_U_h1_5) + (rMatB_5_6 * rMPC_U_h1_6) + (rMatB_5_7 * rMPC_U_h1_7) + (rMatB_5_8 * rMPC_U_h1_8));
rMPC_X_h2_6 := ((rMatA_6_1 * rMPC_X_h1_1) + (rMatA_6_2 * rMPC_X_h1_2) + (rMatA_6_3 * rMPC_X_h1_3) + (rMatA_6_4 * rMPC_X_h1_4) + (rMatA_6_5 * rMPC_X_h1_5) + (rMatA_6_6 * rMPC_X_h1_6) + (rMatA_6_7 * rMPC_X_h1_7) + (rMatA_6_8 * rMPC_X_h1_8)) + ((rMatB_6_1 * rMPC_U_h1_1) + (rMatB_6_2 * rMPC_U_h1_2) + (rMatB_6_3 * rMPC_U_h1_3) + (rMatB_6_4 * rMPC_U_h1_4) + (rMatB_6_5 * rMPC_U_h1_5) + (rMatB_6_6 * rMPC_U_h1_6) + (rMatB_6_7 * rMPC_U_h1_7) + (rMatB_6_8 * rMPC_U_h1_8));
rMPC_X_h2_7 := ((rMatA_7_1 * rMPC_X_h1_1) + (rMatA_7_2 * rMPC_X_h1_2) + (rMatA_7_3 * rMPC_X_h1_3) + (rMatA_7_4 * rMPC_X_h1_4) + (rMatA_7_5 * rMPC_X_h1_5) + (rMatA_7_6 * rMPC_X_h1_6) + (rMatA_7_7 * rMPC_X_h1_7) + (rMatA_7_8 * rMPC_X_h1_8)) + ((rMatB_7_1 * rMPC_U_h1_1) + (rMatB_7_2 * rMPC_U_h1_2) + (rMatB_7_3 * rMPC_U_h1_3) + (rMatB_7_4 * rMPC_U_h1_4) + (rMatB_7_5 * rMPC_U_h1_5) + (rMatB_7_6 * rMPC_U_h1_6) + (rMatB_7_7 * rMPC_U_h1_7) + (rMatB_7_8 * rMPC_U_h1_8));
rMPC_X_h2_8 := ((rMatA_8_1 * rMPC_X_h1_1) + (rMatA_8_2 * rMPC_X_h1_2) + (rMatA_8_3 * rMPC_X_h1_3) + (rMatA_8_4 * rMPC_X_h1_4) + (rMatA_8_5 * rMPC_X_h1_5) + (rMatA_8_6 * rMPC_X_h1_6) + (rMatA_8_7 * rMPC_X_h1_7) + (rMatA_8_8 * rMPC_X_h1_8)) + ((rMatB_8_1 * rMPC_U_h1_1) + (rMatB_8_2 * rMPC_U_h1_2) + (rMatB_8_3 * rMPC_U_h1_3) + (rMatB_8_4 * rMPC_U_h1_4) + (rMatB_8_5 * rMPC_U_h1_5) + (rMatB_8_6 * rMPC_U_h1_6) + (rMatB_8_7 * rMPC_U_h1_7) + (rMatB_8_8 * rMPC_U_h1_8));

(* Stage h=2 -> h=3 *)
rMPC_X_h3_1 := ((rMatA_1_1 * rMPC_X_h2_1) + (rMatA_1_2 * rMPC_X_h2_2) + (rMatA_1_3 * rMPC_X_h2_3) + (rMatA_1_4 * rMPC_X_h2_4) + (rMatA_1_5 * rMPC_X_h2_5) + (rMatA_1_6 * rMPC_X_h2_6) + (rMatA_1_7 * rMPC_X_h2_7) + (rMatA_1_8 * rMPC_X_h2_8)) + ((rMatB_1_1 * rMPC_U_h2_1) + (rMatB_1_2 * rMPC_U_h2_2) + (rMatB_1_3 * rMPC_U_h2_3) + (rMatB_1_4 * rMPC_U_h2_4) + (rMatB_1_5 * rMPC_U_h2_5) + (rMatB_1_6 * rMPC_U_h2_6) + (rMatB_1_7 * rMPC_U_h2_7) + (rMatB_1_8 * rMPC_U_h2_8));
rMPC_X_h3_2 := ((rMatA_2_1 * rMPC_X_h2_1) + (rMatA_2_2 * rMPC_X_h2_2) + (rMatA_2_3 * rMPC_X_h2_3) + (rMatA_2_4 * rMPC_X_h2_4) + (rMatA_2_5 * rMPC_X_h2_5) + (rMatA_2_6 * rMPC_X_h2_6) + (rMatA_2_7 * rMPC_X_h2_7) + (rMatA_2_8 * rMPC_X_h2_8)) + ((rMatB_2_1 * rMPC_U_h2_1) + (rMatB_2_2 * rMPC_U_h2_2) + (rMatB_2_3 * rMPC_U_h2_3) + (rMatB_2_4 * rMPC_U_h2_4) + (rMatB_2_5 * rMPC_U_h2_5) + (rMatB_2_6 * rMPC_U_h2_6) + (rMatB_2_7 * rMPC_U_h2_7) + (rMatB_2_8 * rMPC_U_h2_8));
rMPC_X_h3_3 := ((rMatA_3_1 * rMPC_X_h2_1) + (rMatA_3_2 * rMPC_X_h2_2) + (rMatA_3_3 * rMPC_X_h2_3) + (rMatA_3_4 * rMPC_X_h2_4) + (rMatA_3_5 * rMPC_X_h2_5) + (rMatA_3_6 * rMPC_X_h2_6) + (rMatA_3_7 * rMPC_X_h2_7) + (rMatA_3_8 * rMPC_X_h2_8)) + ((rMatB_3_1 * rMPC_U_h2_1) + (rMatB_3_2 * rMPC_U_h2_2) + (rMatB_3_3 * rMPC_U_h2_3) + (rMatB_3_4 * rMPC_U_h2_4) + (rMatB_3_5 * rMPC_U_h2_5) + (rMatB_3_6 * rMPC_U_h2_6) + (rMatB_3_7 * rMPC_U_h2_7) + (rMatB_3_8 * rMPC_U_h2_8));
rMPC_X_h3_4 := ((rMatA_4_1 * rMPC_X_h2_1) + (rMatA_4_2 * rMPC_X_h2_2) + (rMatA_4_3 * rMPC_X_h2_3) + (rMatA_4_4 * rMPC_X_h2_4) + (rMatA_4_5 * rMPC_X_h2_5) + (rMatA_4_6 * rMPC_X_h2_6) + (rMatA_4_7 * rMPC_X_h2_7) + (rMatA_4_8 * rMPC_X_h2_8)) + ((rMatB_4_1 * rMPC_U_h2_1) + (rMatB_4_2 * rMPC_U_h2_2) + (rMatB_4_3 * rMPC_U_h2_3) + (rMatB_4_4 * rMPC_U_h2_4) + (rMatB_4_5 * rMPC_U_h2_5) + (rMatB_4_6 * rMPC_U_h2_6) + (rMatB_4_7 * rMPC_U_h2_7) + (rMatB_4_8 * rMPC_U_h2_8));
rMPC_X_h3_5 := ((rMatA_5_1 * rMPC_X_h2_1) + (rMatA_5_2 * rMPC_X_h2_2) + (rMatA_5_3 * rMPC_X_h2_3) + (rMatA_5_4 * rMPC_X_h2_4) + (rMatA_5_5 * rMPC_X_h2_5) + (rMatA_5_6 * rMPC_X_h2_6) + (rMatA_5_7 * rMPC_X_h2_7) + (rMatA_5_8 * rMPC_X_h2_8)) + ((rMatB_5_1 * rMPC_U_h2_1) + (rMatB_5_2 * rMPC_U_h2_2) + (rMatB_5_3 * rMPC_U_h2_3) + (rMatB_5_4 * rMPC_U_h2_4) + (rMatB_5_5 * rMPC_U_h2_5) + (rMatB_5_6 * rMPC_U_h2_6) + (rMatB_5_7 * rMPC_U_h2_7) + (rMatB_5_8 * rMPC_U_h2_8));
rMPC_X_h3_6 := ((rMatA_6_1 * rMPC_X_h2_1) + (rMatA_6_2 * rMPC_X_h2_2) + (rMatA_6_3 * rMPC_X_h2_3) + (rMatA_6_4 * rMPC_X_h2_4) + (rMatA_6_5 * rMPC_X_h2_5) + (rMatA_6_6 * rMPC_X_h2_6) + (rMatA_6_7 * rMPC_X_h2_7) + (rMatA_6_8 * rMPC_X_h2_8)) + ((rMatB_6_1 * rMPC_U_h2_1) + (rMatB_6_2 * rMPC_U_h2_2) + (rMatB_6_3 * rMPC_U_h2_3) + (rMatB_6_4 * rMPC_U_h2_4) + (rMatB_6_5 * rMPC_U_h2_5) + (rMatB_6_6 * rMPC_U_h2_6) + (rMatB_6_7 * rMPC_U_h2_7) + (rMatB_6_8 * rMPC_U_h2_8));
rMPC_X_h3_7 := ((rMatA_7_1 * rMPC_X_h2_1) + (rMatA_7_2 * rMPC_X_h2_2) + (rMatA_7_3 * rMPC_X_h2_3) + (rMatA_7_4 * rMPC_X_h2_4) + (rMatA_7_5 * rMPC_X_h2_5) + (rMatA_7_6 * rMPC_X_h2_6) + (rMatA_7_7 * rMPC_X_h2_7) + (rMatA_7_8 * rMPC_X_h2_8)) + ((rMatB_7_1 * rMPC_U_h2_1) + (rMatB_7_2 * rMPC_U_h2_2) + (rMatB_7_3 * rMPC_U_h2_3) + (rMatB_7_4 * rMPC_U_h2_4) + (rMatB_7_5 * rMPC_U_h2_5) + (rMatB_7_6 * rMPC_U_h2_6) + (rMatB_7_7 * rMPC_U_h2_7) + (rMatB_7_8 * rMPC_U_h2_8));
rMPC_X_h3_8 := ((rMatA_8_1 * rMPC_X_h2_1) + (rMatA_8_2 * rMPC_X_h2_2) + (rMatA_8_3 * rMPC_X_h2_3) + (rMatA_8_4 * rMPC_X_h2_4) + (rMatA_8_5 * rMPC_X_h2_5) + (rMatA_8_6 * rMPC_X_h2_6) + (rMatA_8_7 * rMPC_X_h2_7) + (rMatA_8_8 * rMPC_X_h2_8)) + ((rMatB_8_1 * rMPC_U_h2_1) + (rMatB_8_2 * rMPC_U_h2_2) + (rMatB_8_3 * rMPC_U_h2_3) + (rMatB_8_4 * rMPC_U_h2_4) + (rMatB_8_5 * rMPC_U_h2_5) + (rMatB_8_6 * rMPC_U_h2_6) + (rMatB_8_7 * rMPC_U_h2_7) + (rMatB_8_8 * rMPC_U_h2_8));

(* Stage h=3 -> h=4 *)
rMPC_X_h4_1 := ((rMatA_1_1 * rMPC_X_h3_1) + (rMatA_1_2 * rMPC_X_h3_2) + (rMatA_1_3 * rMPC_X_h3_3) + (rMatA_1_4 * rMPC_X_h3_4) + (rMatA_1_5 * rMPC_X_h3_5) + (rMatA_1_6 * rMPC_X_h3_6) + (rMatA_1_7 * rMPC_X_h3_7) + (rMatA_1_8 * rMPC_X_h3_8)) + ((rMatB_1_1 * rMPC_U_h3_1) + (rMatB_1_2 * rMPC_U_h3_2) + (rMatB_1_3 * rMPC_U_h3_3) + (rMatB_1_4 * rMPC_U_h3_4) + (rMatB_1_5 * rMPC_U_h3_5) + (rMatB_1_6 * rMPC_U_h3_6) + (rMatB_1_7 * rMPC_U_h3_7) + (rMatB_1_8 * rMPC_U_h3_8));
rMPC_X_h4_2 := ((rMatA_2_1 * rMPC_X_h3_1) + (rMatA_2_2 * rMPC_X_h3_2) + (rMatA_2_3 * rMPC_X_h3_3) + (rMatA_2_4 * rMPC_X_h3_4) + (rMatA_2_5 * rMPC_X_h3_5) + (rMatA_2_6 * rMPC_X_h3_6) + (rMatA_2_7 * rMPC_X_h3_7) + (rMatA_2_8 * rMPC_X_h3_8)) + ((rMatB_2_1 * rMPC_U_h3_1) + (rMatB_2_2 * rMPC_U_h3_2) + (rMatB_2_3 * rMPC_U_h3_3) + (rMatB_2_4 * rMPC_U_h3_4) + (rMatB_2_5 * rMPC_U_h3_5) + (rMatB_2_6 * rMPC_U_h3_6) + (rMatB_2_7 * rMPC_U_h3_7) + (rMatB_2_8 * rMPC_U_h3_8));
rMPC_X_h4_3 := ((rMatA_3_1 * rMPC_X_h3_1) + (rMatA_3_2 * rMPC_X_h3_2) + (rMatA_3_3 * rMPC_X_h3_3) + (rMatA_3_4 * rMPC_X_h3_4) + (rMatA_3_5 * rMPC_X_h3_5) + (rMatA_3_6 * rMPC_X_h3_6) + (rMatA_3_7 * rMPC_X_h3_7) + (rMatA_3_8 * rMPC_X_h3_8)) + ((rMatB_3_1 * rMPC_U_h3_1) + (rMatB_3_2 * rMPC_U_h3_2) + (rMatB_3_3 * rMPC_U_h3_3) + (rMatB_3_4 * rMPC_U_h3_4) + (rMatB_3_5 * rMPC_U_h3_5) + (rMatB_3_6 * rMPC_U_h3_6) + (rMatB_3_7 * rMPC_U_h3_7) + (rMatB_3_8 * rMPC_U_h3_8));
rMPC_X_h4_4 := ((rMatA_4_1 * rMPC_X_h3_1) + (rMatA_4_2 * rMPC_X_h3_2) + (rMatA_4_3 * rMPC_X_h3_3) + (rMatA_4_4 * rMPC_X_h3_4) + (rMatA_4_5 * rMPC_X_h3_5) + (rMatA_4_6 * rMPC_X_h3_6) + (rMatA_4_7 * rMPC_X_h3_7) + (rMatA_4_8 * rMPC_X_h3_8)) + ((rMatB_4_1 * rMPC_U_h3_1) + (rMatB_4_2 * rMPC_U_h3_2) + (rMatB_4_3 * rMPC_U_h3_3) + (rMatB_4_4 * rMPC_U_h3_4) + (rMatB_4_5 * rMPC_U_h3_5) + (rMatB_4_6 * rMPC_U_h3_6) + (rMatB_4_7 * rMPC_U_h3_7) + (rMatB_4_8 * rMPC_U_h3_8));
rMPC_X_h4_5 := ((rMatA_5_1 * rMPC_X_h3_1) + (rMatA_5_2 * rMPC_X_h3_2) + (rMatA_5_3 * rMPC_X_h3_3) + (rMatA_5_4 * rMPC_X_h3_4) + (rMatA_5_5 * rMPC_X_h3_5) + (rMatA_5_6 * rMPC_X_h3_6) + (rMatA_5_7 * rMPC_X_h3_7) + (rMatA_5_8 * rMPC_X_h3_8)) + ((rMatB_5_1 * rMPC_U_h3_1) + (rMatB_5_2 * rMPC_U_h3_2) + (rMatB_5_3 * rMPC_U_h3_3) + (rMatB_5_4 * rMPC_U_h3_4) + (rMatB_5_5 * rMPC_U_h3_5) + (rMatB_5_6 * rMPC_U_h3_6) + (rMatB_5_7 * rMPC_U_h3_7) + (rMatB_5_8 * rMPC_U_h3_8));
rMPC_X_h4_6 := ((rMatA_6_1 * rMPC_X_h3_1) + (rMatA_6_2 * rMPC_X_h3_2) + (rMatA_6_3 * rMPC_X_h3_3) + (rMatA_6_4 * rMPC_X_h3_4) + (rMatA_6_5 * rMPC_X_h3_5) + (rMatA_6_6 * rMPC_X_h3_6) + (rMatA_6_7 * rMPC_X_h3_7) + (rMatA_6_8 * rMPC_X_h3_8)) + ((rMatB_6_1 * rMPC_U_h3_1) + (rMatB_6_2 * rMPC_U_h3_2) + (rMatB_6_3 * rMPC_U_h3_3) + (rMatB_6_4 * rMPC_U_h3_4) + (rMatB_6_5 * rMPC_U_h3_5) + (rMatB_6_6 * rMPC_U_h3_6) + (rMatB_6_7 * rMPC_U_h3_7) + (rMatB_6_8 * rMPC_U_h3_8));
rMPC_X_h4_7 := ((rMatA_7_1 * rMPC_X_h3_1) + (rMatA_7_2 * rMPC_X_h3_2) + (rMatA_7_3 * rMPC_X_h3_3) + (rMatA_7_4 * rMPC_X_h3_4) + (rMatA_7_5 * rMPC_X_h3_5) + (rMatA_7_6 * rMPC_X_h3_6) + (rMatA_7_7 * rMPC_X_h3_7) + (rMatA_7_8 * rMPC_X_h3_8)) + ((rMatB_7_1 * rMPC_U_h3_1) + (rMatB_7_2 * rMPC_U_h3_2) + (rMatB_7_3 * rMPC_U_h3_3) + (rMatB_7_4 * rMPC_U_h3_4) + (rMatB_7_5 * rMPC_U_h3_5) + (rMatB_7_6 * rMPC_U_h3_6) + (rMatB_7_7 * rMPC_U_h3_7) + (rMatB_7_8 * rMPC_U_h3_8));
rMPC_X_h4_8 := ((rMatA_8_1 * rMPC_X_h3_1) + (rMatA_8_2 * rMPC_X_h3_2) + (rMatA_8_3 * rMPC_X_h3_3) + (rMatA_8_4 * rMPC_X_h3_4) + (rMatA_8_5 * rMPC_X_h3_5) + (rMatA_8_6 * rMPC_X_h3_6) + (rMatA_8_7 * rMPC_X_h3_7) + (rMatA_8_8 * rMPC_X_h3_8)) + ((rMatB_8_1 * rMPC_U_h3_1) + (rMatB_8_2 * rMPC_U_h3_2) + (rMatB_8_3 * rMPC_U_h3_3) + (rMatB_8_4 * rMPC_U_h3_4) + (rMatB_8_5 * rMPC_U_h3_5) + (rMatB_8_6 * rMPC_U_h3_6) + (rMatB_8_7 * rMPC_U_h3_7) + (rMatB_8_8 * rMPC_U_h3_8));

(* Stage h=4 -> h=5 *)
rMPC_X_h5_1 := ((rMatA_1_1 * rMPC_X_h4_1) + (rMatA_1_2 * rMPC_X_h4_2) + (rMatA_1_3 * rMPC_X_h4_3) + (rMatA_1_4 * rMPC_X_h4_4) + (rMatA_1_5 * rMPC_X_h4_5) + (rMatA_1_6 * rMPC_X_h4_6) + (rMatA_1_7 * rMPC_X_h4_7) + (rMatA_1_8 * rMPC_X_h4_8)) + ((rMatB_1_1 * rMPC_U_h4_1) + (rMatB_1_2 * rMPC_U_h4_2) + (rMatB_1_3 * rMPC_U_h4_3) + (rMatB_1_4 * rMPC_U_h4_4) + (rMatB_1_5 * rMPC_U_h4_5) + (rMatB_1_6 * rMPC_U_h4_6) + (rMatB_1_7 * rMPC_U_h4_7) + (rMatB_1_8 * rMPC_U_h4_8));
rMPC_X_h5_2 := ((rMatA_2_1 * rMPC_X_h4_1) + (rMatA_2_2 * rMPC_X_h4_2) + (rMatA_2_3 * rMPC_X_h4_3) + (rMatA_2_4 * rMPC_X_h4_4) + (rMatA_2_5 * rMPC_X_h4_5) + (rMatA_2_6 * rMPC_X_h4_6) + (rMatA_2_7 * rMPC_X_h4_7) + (rMatA_2_8 * rMPC_X_h4_8)) + ((rMatB_2_1 * rMPC_U_h4_1) + (rMatB_2_2 * rMPC_U_h4_2) + (rMatB_2_3 * rMPC_U_h4_3) + (rMatB_2_4 * rMPC_U_h4_4) + (rMatB_2_5 * rMPC_U_h4_5) + (rMatB_2_6 * rMPC_U_h4_6) + (rMatB_2_7 * rMPC_U_h4_7) + (rMatB_2_8 * rMPC_U_h4_8));
rMPC_X_h5_3 := ((rMatA_3_1 * rMPC_X_h4_1) + (rMatA_3_2 * rMPC_X_h4_2) + (rMatA_3_3 * rMPC_X_h4_3) + (rMatA_3_4 * rMPC_X_h4_4) + (rMatA_3_5 * rMPC_X_h4_5) + (rMatA_3_6 * rMPC_X_h4_6) + (rMatA_3_7 * rMPC_X_h4_7) + (rMatA_3_8 * rMPC_X_h4_8)) + ((rMatB_3_1 * rMPC_U_h4_1) + (rMatB_3_2 * rMPC_U_h4_2) + (rMatB_3_3 * rMPC_U_h4_3) + (rMatB_3_4 * rMPC_U_h4_4) + (rMatB_3_5 * rMPC_U_h4_5) + (rMatB_3_6 * rMPC_U_h4_6) + (rMatB_3_7 * rMPC_U_h4_7) + (rMatB_3_8 * rMPC_U_h4_8));
rMPC_X_h5_4 := ((rMatA_4_1 * rMPC_X_h4_1) + (rMatA_4_2 * rMPC_X_h4_2) + (rMatA_4_3 * rMPC_X_h4_3) + (rMatA_4_4 * rMPC_X_h4_4) + (rMatA_4_5 * rMPC_X_h4_5) + (rMatA_4_6 * rMPC_X_h4_6) + (rMatA_4_7 * rMPC_X_h4_7) + (rMatA_4_8 * rMPC_X_h4_8)) + ((rMatB_4_1 * rMPC_U_h4_1) + (rMatB_4_2 * rMPC_U_h4_2) + (rMatB_4_3 * rMPC_U_h4_3) + (rMatB_4_4 * rMPC_U_h4_4) + (rMatB_4_5 * rMPC_U_h4_5) + (rMatB_4_6 * rMPC_U_h4_6) + (rMatB_4_7 * rMPC_U_h4_7) + (rMatB_4_8 * rMPC_U_h4_8));
rMPC_X_h5_5 := ((rMatA_5_1 * rMPC_X_h4_1) + (rMatA_5_2 * rMPC_X_h4_2) + (rMatA_5_3 * rMPC_X_h4_3) + (rMatA_5_4 * rMPC_X_h4_4) + (rMatA_5_5 * rMPC_X_h4_5) + (rMatA_5_6 * rMPC_X_h4_6) + (rMatA_5_7 * rMPC_X_h4_7) + (rMatA_5_8 * rMPC_X_h4_8)) + ((rMatB_5_1 * rMPC_U_h4_1) + (rMatB_5_2 * rMPC_U_h4_2) + (rMatB_5_3 * rMPC_U_h4_3) + (rMatB_5_4 * rMPC_U_h4_4) + (rMatB_5_5 * rMPC_U_h4_5) + (rMatB_5_6 * rMPC_U_h4_6) + (rMatB_5_7 * rMPC_U_h4_7) + (rMatB_5_8 * rMPC_U_h4_8));
rMPC_X_h5_6 := ((rMatA_6_1 * rMPC_X_h4_1) + (rMatA_6_2 * rMPC_X_h4_2) + (rMatA_6_3 * rMPC_X_h4_3) + (rMatA_6_4 * rMPC_X_h4_4) + (rMatA_6_5 * rMPC_X_h4_5) + (rMatA_6_6 * rMPC_X_h4_6) + (rMatA_6_7 * rMPC_X_h4_7) + (rMatA_6_8 * rMPC_X_h4_8)) + ((rMatB_6_1 * rMPC_U_h4_1) + (rMatB_6_2 * rMPC_U_h4_2) + (rMatB_6_3 * rMPC_U_h4_3) + (rMatB_6_4 * rMPC_U_h4_4) + (rMatB_6_5 * rMPC_U_h4_5) + (rMatB_6_6 * rMPC_U_h4_6) + (rMatB_6_7 * rMPC_U_h4_7) + (rMatB_6_8 * rMPC_U_h4_8));
rMPC_X_h5_7 := ((rMatA_7_1 * rMPC_X_h4_1) + (rMatA_7_2 * rMPC_X_h4_2) + (rMatA_7_3 * rMPC_X_h4_3) + (rMatA_7_4 * rMPC_X_h4_4) + (rMatA_7_5 * rMPC_X_h4_5) + (rMatA_7_6 * rMPC_X_h4_6) + (rMatA_7_7 * rMPC_X_h4_7) + (rMatA_7_8 * rMPC_X_h4_8)) + ((rMatB_7_1 * rMPC_U_h4_1) + (rMatB_7_2 * rMPC_U_h4_2) + (rMatB_7_3 * rMPC_U_h4_3) + (rMatB_7_4 * rMPC_U_h4_4) + (rMatB_7_5 * rMPC_U_h4_5) + (rMatB_7_6 * rMPC_U_h4_6) + (rMatB_7_7 * rMPC_U_h4_7) + (rMatB_7_8 * rMPC_U_h4_8));
rMPC_X_h5_8 := ((rMatA_8_1 * rMPC_X_h4_1) + (rMatA_8_2 * rMPC_X_h4_2) + (rMatA_8_3 * rMPC_X_h4_3) + (rMatA_8_4 * rMPC_X_h4_4) + (rMatA_8_5 * rMPC_X_h4_5) + (rMatA_8_6 * rMPC_X_h4_6) + (rMatA_8_7 * rMPC_X_h4_7) + (rMatA_8_8 * rMPC_X_h4_8)) + ((rMatB_8_1 * rMPC_U_h4_1) + (rMatB_8_2 * rMPC_U_h4_2) + (rMatB_8_3 * rMPC_U_h4_3) + (rMatB_8_4 * rMPC_U_h4_4) + (rMatB_8_5 * rMPC_U_h4_5) + (rMatB_8_6 * rMPC_U_h4_6) + (rMatB_8_7 * rMPC_U_h4_7) + (rMatB_8_8 * rMPC_U_h4_8));

(* Stage h=5 -> h=6 *)
rMPC_X_h6_1 := ((rMatA_1_1 * rMPC_X_h5_1) + (rMatA_1_2 * rMPC_X_h5_2) + (rMatA_1_3 * rMPC_X_h5_3) + (rMatA_1_4 * rMPC_X_h5_4) + (rMatA_1_5 * rMPC_X_h5_5) + (rMatA_1_6 * rMPC_X_h5_6) + (rMatA_1_7 * rMPC_X_h5_7) + (rMatA_1_8 * rMPC_X_h5_8)) + ((rMatB_1_1 * rMPC_U_h5_1) + (rMatB_1_2 * rMPC_U_h5_2) + (rMatB_1_3 * rMPC_U_h5_3) + (rMatB_1_4 * rMPC_U_h5_4) + (rMatB_1_5 * rMPC_U_h5_5) + (rMatB_1_6 * rMPC_U_h5_6) + (rMatB_1_7 * rMPC_U_h5_7) + (rMatB_1_8 * rMPC_U_h5_8));
rMPC_X_h6_2 := ((rMatA_2_1 * rMPC_X_h5_1) + (rMatA_2_2 * rMPC_X_h5_2) + (rMatA_2_3 * rMPC_X_h5_3) + (rMatA_2_4 * rMPC_X_h5_4) + (rMatA_2_5 * rMPC_X_h5_5) + (rMatA_2_6 * rMPC_X_h5_6) + (rMatA_2_7 * rMPC_X_h5_7) + (rMatA_2_8 * rMPC_X_h5_8)) + ((rMatB_2_1 * rMPC_U_h5_1) + (rMatB_2_2 * rMPC_U_h5_2) + (rMatB_2_3 * rMPC_U_h5_3) + (rMatB_2_4 * rMPC_U_h5_4) + (rMatB_2_5 * rMPC_U_h5_5) + (rMatB_2_6 * rMPC_U_h5_6) + (rMatB_2_7 * rMPC_U_h5_7) + (rMatB_2_8 * rMPC_U_h5_8));
rMPC_X_h6_3 := ((rMatA_3_1 * rMPC_X_h5_1) + (rMatA_3_2 * rMPC_X_h5_2) + (rMatA_3_3 * rMPC_X_h5_3) + (rMatA_3_4 * rMPC_X_h5_4) + (rMatA_3_5 * rMPC_X_h5_5) + (rMatA_3_6 * rMPC_X_h5_6) + (rMatA_3_7 * rMPC_X_h5_7) + (rMatA_3_8 * rMPC_X_h5_8)) + ((rMatB_3_1 * rMPC_U_h5_1) + (rMatB_3_2 * rMPC_U_h5_2) + (rMatB_3_3 * rMPC_U_h5_3) + (rMatB_3_4 * rMPC_U_h5_4) + (rMatB_3_5 * rMPC_U_h5_5) + (rMatB_3_6 * rMPC_U_h5_6) + (rMatB_3_7 * rMPC_U_h5_7) + (rMatB_3_8 * rMPC_U_h5_8));
rMPC_X_h6_4 := ((rMatA_4_1 * rMPC_X_h5_1) + (rMatA_4_2 * rMPC_X_h5_2) + (rMatA_4_3 * rMPC_X_h5_3) + (rMatA_4_4 * rMPC_X_h5_4) + (rMatA_4_5 * rMPC_X_h5_5) + (rMatA_4_6 * rMPC_X_h5_6) + (rMatA_4_7 * rMPC_X_h5_7) + (rMatA_4_8 * rMPC_X_h5_8)) + ((rMatB_4_1 * rMPC_U_h5_1) + (rMatB_4_2 * rMPC_U_h5_2) + (rMatB_4_3 * rMPC_U_h5_3) + (rMatB_4_4 * rMPC_U_h5_4) + (rMatB_4_5 * rMPC_U_h5_5) + (rMatB_4_6 * rMPC_U_h5_6) + (rMatB_4_7 * rMPC_U_h5_7) + (rMatB_4_8 * rMPC_U_h5_8));
rMPC_X_h6_5 := ((rMatA_5_1 * rMPC_X_h5_1) + (rMatA_5_2 * rMPC_X_h5_2) + (rMatA_5_3 * rMPC_X_h5_3) + (rMatA_5_4 * rMPC_X_h5_4) + (rMatA_5_5 * rMPC_X_h5_5) + (rMatA_5_6 * rMPC_X_h5_6) + (rMatA_5_7 * rMPC_X_h5_7) + (rMatA_5_8 * rMPC_X_h5_8)) + ((rMatB_5_1 * rMPC_U_h5_1) + (rMatB_5_2 * rMPC_U_h5_2) + (rMatB_5_3 * rMPC_U_h5_3) + (rMatB_5_4 * rMPC_U_h5_4) + (rMatB_5_5 * rMPC_U_h5_5) + (rMatB_5_6 * rMPC_U_h5_6) + (rMatB_5_7 * rMPC_U_h5_7) + (rMatB_5_8 * rMPC_U_h5_8));
rMPC_X_h6_6 := ((rMatA_6_1 * rMPC_X_h5_1) + (rMatA_6_2 * rMPC_X_h5_2) + (rMatA_6_3 * rMPC_X_h5_3) + (rMatA_6_4 * rMPC_X_h5_4) + (rMatA_6_5 * rMPC_X_h5_5) + (rMatA_6_6 * rMPC_X_h5_6) + (rMatA_6_7 * rMPC_X_h5_7) + (rMatA_6_8 * rMPC_X_h5_8)) + ((rMatB_6_1 * rMPC_U_h5_1) + (rMatB_6_2 * rMPC_U_h5_2) + (rMatB_6_3 * rMPC_U_h5_3) + (rMatB_6_4 * rMPC_U_h5_4) + (rMatB_6_5 * rMPC_U_h5_5) + (rMatB_6_6 * rMPC_U_h5_6) + (rMatB_6_7 * rMPC_U_h5_7) + (rMatB_6_8 * rMPC_U_h5_8));
rMPC_X_h6_7 := ((rMatA_7_1 * rMPC_X_h5_1) + (rMatA_7_2 * rMPC_X_h5_2) + (rMatA_7_3 * rMPC_X_h5_3) + (rMatA_7_4 * rMPC_X_h5_4) + (rMatA_7_5 * rMPC_X_h5_5) + (rMatA_7_6 * rMPC_X_h5_6) + (rMatA_7_7 * rMPC_X_h5_7) + (rMatA_7_8 * rMPC_X_h5_8)) + ((rMatB_7_1 * rMPC_U_h5_1) + (rMatB_7_2 * rMPC_U_h5_2) + (rMatB_7_3 * rMPC_U_h5_3) + (rMatB_7_4 * rMPC_U_h5_4) + (rMatB_7_5 * rMPC_U_h5_5) + (rMatB_7_6 * rMPC_U_h5_6) + (rMatB_7_7 * rMPC_U_h5_7) + (rMatB_7_8 * rMPC_U_h5_8));
rMPC_X_h6_8 := ((rMatA_8_1 * rMPC_X_h5_1) + (rMatA_8_2 * rMPC_X_h5_2) + (rMatA_8_3 * rMPC_X_h5_3) + (rMatA_8_4 * rMPC_X_h5_4) + (rMatA_8_5 * rMPC_X_h5_5) + (rMatA_8_6 * rMPC_X_h5_6) + (rMatA_8_7 * rMPC_X_h5_7) + (rMatA_8_8 * rMPC_X_h5_8)) + ((rMatB_8_1 * rMPC_U_h5_1) + (rMatB_8_2 * rMPC_U_h5_2) + (rMatB_8_3 * rMPC_U_h5_3) + (rMatB_8_4 * rMPC_U_h5_4) + (rMatB_8_5 * rMPC_U_h5_5) + (rMatB_8_6 * rMPC_U_h5_6) + (rMatB_8_7 * rMPC_U_h5_7) + (rMatB_8_8 * rMPC_U_h5_8));

(* Stage h=6 -> h=7 *)
rMPC_X_h7_1 := ((rMatA_1_1 * rMPC_X_h6_1) + (rMatA_1_2 * rMPC_X_h6_2) + (rMatA_1_3 * rMPC_X_h6_3) + (rMatA_1_4 * rMPC_X_h6_4) + (rMatA_1_5 * rMPC_X_h6_5) + (rMatA_1_6 * rMPC_X_h6_6) + (rMatA_1_7 * rMPC_X_h6_7) + (rMatA_1_8 * rMPC_X_h6_8)) + ((rMatB_1_1 * rMPC_U_h6_1) + (rMatB_1_2 * rMPC_U_h6_2) + (rMatB_1_3 * rMPC_U_h6_3) + (rMatB_1_4 * rMPC_U_h6_4) + (rMatB_1_5 * rMPC_U_h6_5) + (rMatB_1_6 * rMPC_U_h6_6) + (rMatB_1_7 * rMPC_U_h6_7) + (rMatB_1_8 * rMPC_U_h6_8));
rMPC_X_h7_2 := ((rMatA_2_1 * rMPC_X_h6_1) + (rMatA_2_2 * rMPC_X_h6_2) + (rMatA_2_3 * rMPC_X_h6_3) + (rMatA_2_4 * rMPC_X_h6_4) + (rMatA_2_5 * rMPC_X_h6_5) + (rMatA_2_6 * rMPC_X_h6_6) + (rMatA_2_7 * rMPC_X_h6_7) + (rMatA_2_8 * rMPC_X_h6_8)) + ((rMatB_2_1 * rMPC_U_h6_1) + (rMatB_2_2 * rMPC_U_h6_2) + (rMatB_2_3 * rMPC_U_h6_3) + (rMatB_2_4 * rMPC_U_h6_4) + (rMatB_2_5 * rMPC_U_h6_5) + (rMatB_2_6 * rMPC_U_h6_6) + (rMatB_2_7 * rMPC_U_h6_7) + (rMatB_2_8 * rMPC_U_h6_8));
rMPC_X_h7_3 := ((rMatA_3_1 * rMPC_X_h6_1) + (rMatA_3_2 * rMPC_X_h6_2) + (rMatA_3_3 * rMPC_X_h6_3) + (rMatA_3_4 * rMPC_X_h6_4) + (rMatA_3_5 * rMPC_X_h6_5) + (rMatA_3_6 * rMPC_X_h6_6) + (rMatA_3_7 * rMPC_X_h6_7) + (rMatA_3_8 * rMPC_X_h6_8)) + ((rMatB_3_1 * rMPC_U_h6_1) + (rMatB_3_2 * rMPC_U_h6_2) + (rMatB_3_3 * rMPC_U_h6_3) + (rMatB_3_4 * rMPC_U_h6_4) + (rMatB_3_5 * rMPC_U_h6_5) + (rMatB_3_6 * rMPC_U_h6_6) + (rMatB_3_7 * rMPC_U_h6_7) + (rMatB_3_8 * rMPC_U_h6_8));
rMPC_X_h7_4 := ((rMatA_4_1 * rMPC_X_h6_1) + (rMatA_4_2 * rMPC_X_h6_2) + (rMatA_4_3 * rMPC_X_h6_3) + (rMatA_4_4 * rMPC_X_h6_4) + (rMatA_4_5 * rMPC_X_h6_5) + (rMatA_4_6 * rMPC_X_h6_6) + (rMatA_4_7 * rMPC_X_h6_7) + (rMatA_4_8 * rMPC_X_h6_8)) + ((rMatB_4_1 * rMPC_U_h6_1) + (rMatB_4_2 * rMPC_U_h6_2) + (rMatB_4_3 * rMPC_U_h6_3) + (rMatB_4_4 * rMPC_U_h6_4) + (rMatB_4_5 * rMPC_U_h6_5) + (rMatB_4_6 * rMPC_U_h6_6) + (rMatB_4_7 * rMPC_U_h6_7) + (rMatB_4_8 * rMPC_U_h6_8));
rMPC_X_h7_5 := ((rMatA_5_1 * rMPC_X_h6_1) + (rMatA_5_2 * rMPC_X_h6_2) + (rMatA_5_3 * rMPC_X_h6_3) + (rMatA_5_4 * rMPC_X_h6_4) + (rMatA_5_5 * rMPC_X_h6_5) + (rMatA_5_6 * rMPC_X_h6_6) + (rMatA_5_7 * rMPC_X_h6_7) + (rMatA_5_8 * rMPC_X_h6_8)) + ((rMatB_5_1 * rMPC_U_h6_1) + (rMatB_5_2 * rMPC_U_h6_2) + (rMatB_5_3 * rMPC_U_h6_3) + (rMatB_5_4 * rMPC_U_h6_4) + (rMatB_5_5 * rMPC_U_h6_5) + (rMatB_5_6 * rMPC_U_h6_6) + (rMatB_5_7 * rMPC_U_h6_7) + (rMatB_5_8 * rMPC_U_h6_8));
rMPC_X_h7_6 := ((rMatA_6_1 * rMPC_X_h6_1) + (rMatA_6_2 * rMPC_X_h6_2) + (rMatA_6_3 * rMPC_X_h6_3) + (rMatA_6_4 * rMPC_X_h6_4) + (rMatA_6_5 * rMPC_X_h6_5) + (rMatA_6_6 * rMPC_X_h6_6) + (rMatA_6_7 * rMPC_X_h6_7) + (rMatA_6_8 * rMPC_X_h6_8)) + ((rMatB_6_1 * rMPC_U_h6_1) + (rMatB_6_2 * rMPC_U_h6_2) + (rMatB_6_3 * rMPC_U_h6_3) + (rMatB_6_4 * rMPC_U_h6_4) + (rMatB_6_5 * rMPC_U_h6_5) + (rMatB_6_6 * rMPC_U_h6_6) + (rMatB_6_7 * rMPC_U_h6_7) + (rMatB_6_8 * rMPC_U_h6_8));
rMPC_X_h7_7 := ((rMatA_7_1 * rMPC_X_h6_1) + (rMatA_7_2 * rMPC_X_h6_2) + (rMatA_7_3 * rMPC_X_h6_3) + (rMatA_7_4 * rMPC_X_h6_4) + (rMatA_7_5 * rMPC_X_h6_5) + (rMatA_7_6 * rMPC_X_h6_6) + (rMatA_7_7 * rMPC_X_h6_7) + (rMatA_7_8 * rMPC_X_h6_8)) + ((rMatB_7_1 * rMPC_U_h6_1) + (rMatB_7_2 * rMPC_U_h6_2) + (rMatB_7_3 * rMPC_U_h6_3) + (rMatB_7_4 * rMPC_U_h6_4) + (rMatB_7_5 * rMPC_U_h6_5) + (rMatB_7_6 * rMPC_U_h6_6) + (rMatB_7_7 * rMPC_U_h6_7) + (rMatB_7_8 * rMPC_U_h6_8));
rMPC_X_h7_8 := ((rMatA_8_1 * rMPC_X_h6_1) + (rMatA_8_2 * rMPC_X_h6_2) + (rMatA_8_3 * rMPC_X_h6_3) + (rMatA_8_4 * rMPC_X_h6_4) + (rMatA_8_5 * rMPC_X_h6_5) + (rMatA_8_6 * rMPC_X_h6_6) + (rMatA_8_7 * rMPC_X_h6_7) + (rMatA_8_8 * rMPC_X_h6_8)) + ((rMatB_8_1 * rMPC_U_h6_1) + (rMatB_8_2 * rMPC_U_h6_2) + (rMatB_8_3 * rMPC_U_h6_3) + (rMatB_8_4 * rMPC_U_h6_4) + (rMatB_8_5 * rMPC_U_h6_5) + (rMatB_8_6 * rMPC_U_h6_6) + (rMatB_8_7 * rMPC_U_h6_7) + (rMatB_8_8 * rMPC_U_h6_8));

(* Stage h=7 -> h=8 *)
rMPC_X_h8_1 := ((rMatA_1_1 * rMPC_X_h7_1) + (rMatA_1_2 * rMPC_X_h7_2) + (rMatA_1_3 * rMPC_X_h7_3) + (rMatA_1_4 * rMPC_X_h7_4) + (rMatA_1_5 * rMPC_X_h7_5) + (rMatA_1_6 * rMPC_X_h7_6) + (rMatA_1_7 * rMPC_X_h7_7) + (rMatA_1_8 * rMPC_X_h7_8)) + ((rMatB_1_1 * rMPC_U_h7_1) + (rMatB_1_2 * rMPC_U_h7_2) + (rMatB_1_3 * rMPC_U_h7_3) + (rMatB_1_4 * rMPC_U_h7_4) + (rMatB_1_5 * rMPC_U_h7_5) + (rMatB_1_6 * rMPC_U_h7_6) + (rMatB_1_7 * rMPC_U_h7_7) + (rMatB_1_8 * rMPC_U_h7_8));
rMPC_X_h8_2 := ((rMatA_2_1 * rMPC_X_h7_1) + (rMatA_2_2 * rMPC_X_h7_2) + (rMatA_2_3 * rMPC_X_h7_3) + (rMatA_2_4 * rMPC_X_h7_4) + (rMatA_2_5 * rMPC_X_h7_5) + (rMatA_2_6 * rMPC_X_h7_6) + (rMatA_2_7 * rMPC_X_h7_7) + (rMatA_2_8 * rMPC_X_h7_8)) + ((rMatB_2_1 * rMPC_U_h7_1) + (rMatB_2_2 * rMPC_U_h7_2) + (rMatB_2_3 * rMPC_U_h7_3) + (rMatB_2_4 * rMPC_U_h7_4) + (rMatB_2_5 * rMPC_U_h7_5) + (rMatB_2_6 * rMPC_U_h7_6) + (rMatB_2_7 * rMPC_U_h7_7) + (rMatB_2_8 * rMPC_U_h7_8));
rMPC_X_h8_3 := ((rMatA_3_1 * rMPC_X_h7_1) + (rMatA_3_2 * rMPC_X_h7_2) + (rMatA_3_3 * rMPC_X_h7_3) + (rMatA_3_4 * rMPC_X_h7_4) + (rMatA_3_5 * rMPC_X_h7_5) + (rMatA_3_6 * rMPC_X_h7_6) + (rMatA_3_7 * rMPC_X_h7_7) + (rMatA_3_8 * rMPC_X_h7_8)) + ((rMatB_3_1 * rMPC_U_h7_1) + (rMatB_3_2 * rMPC_U_h7_2) + (rMatB_3_3 * rMPC_U_h7_3) + (rMatB_3_4 * rMPC_U_h7_4) + (rMatB_3_5 * rMPC_U_h7_5) + (rMatB_3_6 * rMPC_U_h7_6) + (rMatB_3_7 * rMPC_U_h7_7) + (rMatB_3_8 * rMPC_U_h7_8));
rMPC_X_h8_4 := ((rMatA_4_1 * rMPC_X_h7_1) + (rMatA_4_2 * rMPC_X_h7_2) + (rMatA_4_3 * rMPC_X_h7_3) + (rMatA_4_4 * rMPC_X_h7_4) + (rMatA_4_5 * rMPC_X_h7_5) + (rMatA_4_6 * rMPC_X_h7_6) + (rMatA_4_7 * rMPC_X_h7_7) + (rMatA_4_8 * rMPC_X_h7_8)) + ((rMatB_4_1 * rMPC_U_h7_1) + (rMatB_4_2 * rMPC_U_h7_2) + (rMatB_4_3 * rMPC_U_h7_3) + (rMatB_4_4 * rMPC_U_h7_4) + (rMatB_4_5 * rMPC_U_h7_5) + (rMatB_4_6 * rMPC_U_h7_6) + (rMatB_4_7 * rMPC_U_h7_7) + (rMatB_4_8 * rMPC_U_h7_8));
rMPC_X_h8_5 := ((rMatA_5_1 * rMPC_X_h7_1) + (rMatA_5_2 * rMPC_X_h7_2) + (rMatA_5_3 * rMPC_X_h7_3) + (rMatA_5_4 * rMPC_X_h7_4) + (rMatA_5_5 * rMPC_X_h7_5) + (rMatA_5_6 * rMPC_X_h7_6) + (rMatA_5_7 * rMPC_X_h7_7) + (rMatA_5_8 * rMPC_X_h7_8)) + ((rMatB_5_1 * rMPC_U_h7_1) + (rMatB_5_2 * rMPC_U_h7_2) + (rMatB_5_3 * rMPC_U_h7_3) + (rMatB_5_4 * rMPC_U_h7_4) + (rMatB_5_5 * rMPC_U_h7_5) + (rMatB_5_6 * rMPC_U_h7_6) + (rMatB_5_7 * rMPC_U_h7_7) + (rMatB_5_8 * rMPC_U_h7_8));
rMPC_X_h8_6 := ((rMatA_6_1 * rMPC_X_h7_1) + (rMatA_6_2 * rMPC_X_h7_2) + (rMatA_6_3 * rMPC_X_h7_3) + (rMatA_6_4 * rMPC_X_h7_4) + (rMatA_6_5 * rMPC_X_h7_5) + (rMatA_6_6 * rMPC_X_h7_6) + (rMatA_6_7 * rMPC_X_h7_7) + (rMatA_6_8 * rMPC_X_h7_8)) + ((rMatB_6_1 * rMPC_U_h7_1) + (rMatB_6_2 * rMPC_U_h7_2) + (rMatB_6_3 * rMPC_U_h7_3) + (rMatB_6_4 * rMPC_U_h7_4) + (rMatB_6_5 * rMPC_U_h7_5) + (rMatB_6_6 * rMPC_U_h7_6) + (rMatB_6_7 * rMPC_U_h7_7) + (rMatB_6_8 * rMPC_U_h7_8));
rMPC_X_h8_7 := ((rMatA_7_1 * rMPC_X_h7_1) + (rMatA_7_2 * rMPC_X_h7_2) + (rMatA_7_3 * rMPC_X_h7_3) + (rMatA_7_4 * rMPC_X_h7_4) + (rMatA_7_5 * rMPC_X_h7_5) + (rMatA_7_6 * rMPC_X_h7_6) + (rMatA_7_7 * rMPC_X_h7_7) + (rMatA_7_8 * rMPC_X_h7_8)) + ((rMatB_7_1 * rMPC_U_h7_1) + (rMatB_7_2 * rMPC_U_h7_2) + (rMatB_7_3 * rMPC_U_h7_3) + (rMatB_7_4 * rMPC_U_h7_4) + (rMatB_7_5 * rMPC_U_h7_5) + (rMatB_7_6 * rMPC_U_h7_6) + (rMatB_7_7 * rMPC_U_h7_7) + (rMatB_7_8 * rMPC_U_h7_8));
rMPC_X_h8_8 := ((rMatA_8_1 * rMPC_X_h7_1) + (rMatA_8_2 * rMPC_X_h7_2) + (rMatA_8_3 * rMPC_X_h7_3) + (rMatA_8_4 * rMPC_X_h7_4) + (rMatA_8_5 * rMPC_X_h7_5) + (rMatA_8_6 * rMPC_X_h7_6) + (rMatA_8_7 * rMPC_X_h7_7) + (rMatA_8_8 * rMPC_X_h7_8)) + ((rMatB_8_1 * rMPC_U_h7_1) + (rMatB_8_2 * rMPC_U_h7_2) + (rMatB_8_3 * rMPC_U_h7_3) + (rMatB_8_4 * rMPC_U_h7_4) + (rMatB_8_5 * rMPC_U_h7_5) + (rMatB_8_6 * rMPC_U_h7_6) + (rMatB_8_7 * rMPC_U_h7_7) + (rMatB_8_8 * rMPC_U_h7_8));

(* 1B: Unrolled Quadratic Objective Cost Evaluation J(X, U) + dP Anti-Collapse Barrier *)
rMPC_TotalCost := 0.0;
rMPC_BarrierPenalty := 0.0;
rMPC_TotalCost := rMPC_TotalCost + ((rMPC_Q_1 * (rMPC_X_h0_1 - rStateX_Ref_1) * (rMPC_X_h0_1 - rStateX_Ref_1)) + (rMPC_Q_2 * (rMPC_X_h0_2 - rStateX_Ref_2) * (rMPC_X_h0_2 - rStateX_Ref_2)) + (rMPC_Q_3 * (rMPC_X_h0_3 - rStateX_Ref_3) * (rMPC_X_h0_3 - rStateX_Ref_3)) + (rMPC_Q_4 * (rMPC_X_h0_4 - rStateX_Ref_4) * (rMPC_X_h0_4 - rStateX_Ref_4)) + (rMPC_Q_5 * (rMPC_X_h0_5 - rStateX_Ref_5) * (rMPC_X_h0_5 - rStateX_Ref_5)) + (rMPC_Q_6 * (rMPC_X_h0_6 - rStateX_Ref_6) * (rMPC_X_h0_6 - rStateX_Ref_6)) + (rMPC_Q_7 * (rMPC_X_h0_7 - rStateX_Ref_7) * (rMPC_X_h0_7 - rStateX_Ref_7)) + (rMPC_Q_8 * (rMPC_X_h0_8 - rStateX_Ref_8) * (rMPC_X_h0_8 - rStateX_Ref_8))) + ((rMPC_R_1 * (rMPC_U_h0_1 - rInputU_Ref_1) * (rMPC_U_h0_1 - rInputU_Ref_1)) + (rMPC_R_2 * (rMPC_U_h0_2 - rInputU_Ref_2) * (rMPC_U_h0_2 - rInputU_Ref_2)) + (rMPC_R_3 * (rMPC_U_h0_3 - rInputU_Ref_3) * (rMPC_U_h0_3 - rInputU_Ref_3)) + (rMPC_R_4 * (rMPC_U_h0_4 - rInputU_Ref_4) * (rMPC_U_h0_4 - rInputU_Ref_4)) + (rMPC_R_5 * (rMPC_U_h0_5 - rInputU_Ref_5) * (rMPC_U_h0_5 - rInputU_Ref_5)) + (rMPC_R_6 * (rMPC_U_h0_6 - rInputU_Ref_6) * (rMPC_U_h0_6 - rInputU_Ref_6)) + (rMPC_R_7 * (rMPC_U_h0_7 - rInputU_Ref_7) * (rMPC_U_h0_7 - rInputU_Ref_7)) + (rMPC_R_8 * (rMPC_U_h0_8 - rInputU_Ref_8) * (rMPC_U_h0_8 - rInputU_Ref_8)));
IF (rMPC_X_h1_1 > rRecipeMaxDifferentialPressMbar) THEN
    rMPC_BarrierPenalty := rMPC_BarrierPenalty + rMPC_BarrierWeight_Rho * (rMPC_X_h1_1 - rRecipeMaxDifferentialPressMbar) * (rMPC_X_h1_1 - rRecipeMaxDifferentialPressMbar);
END_IF;
rMPC_TotalCost := rMPC_TotalCost + ((rMPC_Q_1 * (rMPC_X_h1_1 - rStateX_Ref_1) * (rMPC_X_h1_1 - rStateX_Ref_1)) + (rMPC_Q_2 * (rMPC_X_h1_2 - rStateX_Ref_2) * (rMPC_X_h1_2 - rStateX_Ref_2)) + (rMPC_Q_3 * (rMPC_X_h1_3 - rStateX_Ref_3) * (rMPC_X_h1_3 - rStateX_Ref_3)) + (rMPC_Q_4 * (rMPC_X_h1_4 - rStateX_Ref_4) * (rMPC_X_h1_4 - rStateX_Ref_4)) + (rMPC_Q_5 * (rMPC_X_h1_5 - rStateX_Ref_5) * (rMPC_X_h1_5 - rStateX_Ref_5)) + (rMPC_Q_6 * (rMPC_X_h1_6 - rStateX_Ref_6) * (rMPC_X_h1_6 - rStateX_Ref_6)) + (rMPC_Q_7 * (rMPC_X_h1_7 - rStateX_Ref_7) * (rMPC_X_h1_7 - rStateX_Ref_7)) + (rMPC_Q_8 * (rMPC_X_h1_8 - rStateX_Ref_8) * (rMPC_X_h1_8 - rStateX_Ref_8))) + ((rMPC_R_1 * (rMPC_U_h1_1 - rInputU_Ref_1) * (rMPC_U_h1_1 - rInputU_Ref_1)) + (rMPC_R_2 * (rMPC_U_h1_2 - rInputU_Ref_2) * (rMPC_U_h1_2 - rInputU_Ref_2)) + (rMPC_R_3 * (rMPC_U_h1_3 - rInputU_Ref_3) * (rMPC_U_h1_3 - rInputU_Ref_3)) + (rMPC_R_4 * (rMPC_U_h1_4 - rInputU_Ref_4) * (rMPC_U_h1_4 - rInputU_Ref_4)) + (rMPC_R_5 * (rMPC_U_h1_5 - rInputU_Ref_5) * (rMPC_U_h1_5 - rInputU_Ref_5)) + (rMPC_R_6 * (rMPC_U_h1_6 - rInputU_Ref_6) * (rMPC_U_h1_6 - rInputU_Ref_6)) + (rMPC_R_7 * (rMPC_U_h1_7 - rInputU_Ref_7) * (rMPC_U_h1_7 - rInputU_Ref_7)) + (rMPC_R_8 * (rMPC_U_h1_8 - rInputU_Ref_8) * (rMPC_U_h1_8 - rInputU_Ref_8)));
IF (rMPC_X_h2_1 > rRecipeMaxDifferentialPressMbar) THEN
    rMPC_BarrierPenalty := rMPC_BarrierPenalty + rMPC_BarrierWeight_Rho * (rMPC_X_h2_1 - rRecipeMaxDifferentialPressMbar) * (rMPC_X_h2_1 - rRecipeMaxDifferentialPressMbar);
END_IF;
rMPC_TotalCost := rMPC_TotalCost + ((rMPC_Q_1 * (rMPC_X_h2_1 - rStateX_Ref_1) * (rMPC_X_h2_1 - rStateX_Ref_1)) + (rMPC_Q_2 * (rMPC_X_h2_2 - rStateX_Ref_2) * (rMPC_X_h2_2 - rStateX_Ref_2)) + (rMPC_Q_3 * (rMPC_X_h2_3 - rStateX_Ref_3) * (rMPC_X_h2_3 - rStateX_Ref_3)) + (rMPC_Q_4 * (rMPC_X_h2_4 - rStateX_Ref_4) * (rMPC_X_h2_4 - rStateX_Ref_4)) + (rMPC_Q_5 * (rMPC_X_h2_5 - rStateX_Ref_5) * (rMPC_X_h2_5 - rStateX_Ref_5)) + (rMPC_Q_6 * (rMPC_X_h2_6 - rStateX_Ref_6) * (rMPC_X_h2_6 - rStateX_Ref_6)) + (rMPC_Q_7 * (rMPC_X_h2_7 - rStateX_Ref_7) * (rMPC_X_h2_7 - rStateX_Ref_7)) + (rMPC_Q_8 * (rMPC_X_h2_8 - rStateX_Ref_8) * (rMPC_X_h2_8 - rStateX_Ref_8))) + ((rMPC_R_1 * (rMPC_U_h2_1 - rInputU_Ref_1) * (rMPC_U_h2_1 - rInputU_Ref_1)) + (rMPC_R_2 * (rMPC_U_h2_2 - rInputU_Ref_2) * (rMPC_U_h2_2 - rInputU_Ref_2)) + (rMPC_R_3 * (rMPC_U_h2_3 - rInputU_Ref_3) * (rMPC_U_h2_3 - rInputU_Ref_3)) + (rMPC_R_4 * (rMPC_U_h2_4 - rInputU_Ref_4) * (rMPC_U_h2_4 - rInputU_Ref_4)) + (rMPC_R_5 * (rMPC_U_h2_5 - rInputU_Ref_5) * (rMPC_U_h2_5 - rInputU_Ref_5)) + (rMPC_R_6 * (rMPC_U_h2_6 - rInputU_Ref_6) * (rMPC_U_h2_6 - rInputU_Ref_6)) + (rMPC_R_7 * (rMPC_U_h2_7 - rInputU_Ref_7) * (rMPC_U_h2_7 - rInputU_Ref_7)) + (rMPC_R_8 * (rMPC_U_h2_8 - rInputU_Ref_8) * (rMPC_U_h2_8 - rInputU_Ref_8)));
IF (rMPC_X_h3_1 > rRecipeMaxDifferentialPressMbar) THEN
    rMPC_BarrierPenalty := rMPC_BarrierPenalty + rMPC_BarrierWeight_Rho * (rMPC_X_h3_1 - rRecipeMaxDifferentialPressMbar) * (rMPC_X_h3_1 - rRecipeMaxDifferentialPressMbar);
END_IF;
rMPC_TotalCost := rMPC_TotalCost + ((rMPC_Q_1 * (rMPC_X_h3_1 - rStateX_Ref_1) * (rMPC_X_h3_1 - rStateX_Ref_1)) + (rMPC_Q_2 * (rMPC_X_h3_2 - rStateX_Ref_2) * (rMPC_X_h3_2 - rStateX_Ref_2)) + (rMPC_Q_3 * (rMPC_X_h3_3 - rStateX_Ref_3) * (rMPC_X_h3_3 - rStateX_Ref_3)) + (rMPC_Q_4 * (rMPC_X_h3_4 - rStateX_Ref_4) * (rMPC_X_h3_4 - rStateX_Ref_4)) + (rMPC_Q_5 * (rMPC_X_h3_5 - rStateX_Ref_5) * (rMPC_X_h3_5 - rStateX_Ref_5)) + (rMPC_Q_6 * (rMPC_X_h3_6 - rStateX_Ref_6) * (rMPC_X_h3_6 - rStateX_Ref_6)) + (rMPC_Q_7 * (rMPC_X_h3_7 - rStateX_Ref_7) * (rMPC_X_h3_7 - rStateX_Ref_7)) + (rMPC_Q_8 * (rMPC_X_h3_8 - rStateX_Ref_8) * (rMPC_X_h3_8 - rStateX_Ref_8))) + ((rMPC_R_1 * (rMPC_U_h3_1 - rInputU_Ref_1) * (rMPC_U_h3_1 - rInputU_Ref_1)) + (rMPC_R_2 * (rMPC_U_h3_2 - rInputU_Ref_2) * (rMPC_U_h3_2 - rInputU_Ref_2)) + (rMPC_R_3 * (rMPC_U_h3_3 - rInputU_Ref_3) * (rMPC_U_h3_3 - rInputU_Ref_3)) + (rMPC_R_4 * (rMPC_U_h3_4 - rInputU_Ref_4) * (rMPC_U_h3_4 - rInputU_Ref_4)) + (rMPC_R_5 * (rMPC_U_h3_5 - rInputU_Ref_5) * (rMPC_U_h3_5 - rInputU_Ref_5)) + (rMPC_R_6 * (rMPC_U_h3_6 - rInputU_Ref_6) * (rMPC_U_h3_6 - rInputU_Ref_6)) + (rMPC_R_7 * (rMPC_U_h3_7 - rInputU_Ref_7) * (rMPC_U_h3_7 - rInputU_Ref_7)) + (rMPC_R_8 * (rMPC_U_h3_8 - rInputU_Ref_8) * (rMPC_U_h3_8 - rInputU_Ref_8)));
IF (rMPC_X_h4_1 > rRecipeMaxDifferentialPressMbar) THEN
    rMPC_BarrierPenalty := rMPC_BarrierPenalty + rMPC_BarrierWeight_Rho * (rMPC_X_h4_1 - rRecipeMaxDifferentialPressMbar) * (rMPC_X_h4_1 - rRecipeMaxDifferentialPressMbar);
END_IF;
rMPC_TotalCost := rMPC_TotalCost + ((rMPC_Q_1 * (rMPC_X_h4_1 - rStateX_Ref_1) * (rMPC_X_h4_1 - rStateX_Ref_1)) + (rMPC_Q_2 * (rMPC_X_h4_2 - rStateX_Ref_2) * (rMPC_X_h4_2 - rStateX_Ref_2)) + (rMPC_Q_3 * (rMPC_X_h4_3 - rStateX_Ref_3) * (rMPC_X_h4_3 - rStateX_Ref_3)) + (rMPC_Q_4 * (rMPC_X_h4_4 - rStateX_Ref_4) * (rMPC_X_h4_4 - rStateX_Ref_4)) + (rMPC_Q_5 * (rMPC_X_h4_5 - rStateX_Ref_5) * (rMPC_X_h4_5 - rStateX_Ref_5)) + (rMPC_Q_6 * (rMPC_X_h4_6 - rStateX_Ref_6) * (rMPC_X_h4_6 - rStateX_Ref_6)) + (rMPC_Q_7 * (rMPC_X_h4_7 - rStateX_Ref_7) * (rMPC_X_h4_7 - rStateX_Ref_7)) + (rMPC_Q_8 * (rMPC_X_h4_8 - rStateX_Ref_8) * (rMPC_X_h4_8 - rStateX_Ref_8))) + ((rMPC_R_1 * (rMPC_U_h4_1 - rInputU_Ref_1) * (rMPC_U_h4_1 - rInputU_Ref_1)) + (rMPC_R_2 * (rMPC_U_h4_2 - rInputU_Ref_2) * (rMPC_U_h4_2 - rInputU_Ref_2)) + (rMPC_R_3 * (rMPC_U_h4_3 - rInputU_Ref_3) * (rMPC_U_h4_3 - rInputU_Ref_3)) + (rMPC_R_4 * (rMPC_U_h4_4 - rInputU_Ref_4) * (rMPC_U_h4_4 - rInputU_Ref_4)) + (rMPC_R_5 * (rMPC_U_h4_5 - rInputU_Ref_5) * (rMPC_U_h4_5 - rInputU_Ref_5)) + (rMPC_R_6 * (rMPC_U_h4_6 - rInputU_Ref_6) * (rMPC_U_h4_6 - rInputU_Ref_6)) + (rMPC_R_7 * (rMPC_U_h4_7 - rInputU_Ref_7) * (rMPC_U_h4_7 - rInputU_Ref_7)) + (rMPC_R_8 * (rMPC_U_h4_8 - rInputU_Ref_8) * (rMPC_U_h4_8 - rInputU_Ref_8)));
IF (rMPC_X_h5_1 > rRecipeMaxDifferentialPressMbar) THEN
    rMPC_BarrierPenalty := rMPC_BarrierPenalty + rMPC_BarrierWeight_Rho * (rMPC_X_h5_1 - rRecipeMaxDifferentialPressMbar) * (rMPC_X_h5_1 - rRecipeMaxDifferentialPressMbar);
END_IF;
rMPC_TotalCost := rMPC_TotalCost + ((rMPC_Q_1 * (rMPC_X_h5_1 - rStateX_Ref_1) * (rMPC_X_h5_1 - rStateX_Ref_1)) + (rMPC_Q_2 * (rMPC_X_h5_2 - rStateX_Ref_2) * (rMPC_X_h5_2 - rStateX_Ref_2)) + (rMPC_Q_3 * (rMPC_X_h5_3 - rStateX_Ref_3) * (rMPC_X_h5_3 - rStateX_Ref_3)) + (rMPC_Q_4 * (rMPC_X_h5_4 - rStateX_Ref_4) * (rMPC_X_h5_4 - rStateX_Ref_4)) + (rMPC_Q_5 * (rMPC_X_h5_5 - rStateX_Ref_5) * (rMPC_X_h5_5 - rStateX_Ref_5)) + (rMPC_Q_6 * (rMPC_X_h5_6 - rStateX_Ref_6) * (rMPC_X_h5_6 - rStateX_Ref_6)) + (rMPC_Q_7 * (rMPC_X_h5_7 - rStateX_Ref_7) * (rMPC_X_h5_7 - rStateX_Ref_7)) + (rMPC_Q_8 * (rMPC_X_h5_8 - rStateX_Ref_8) * (rMPC_X_h5_8 - rStateX_Ref_8))) + ((rMPC_R_1 * (rMPC_U_h5_1 - rInputU_Ref_1) * (rMPC_U_h5_1 - rInputU_Ref_1)) + (rMPC_R_2 * (rMPC_U_h5_2 - rInputU_Ref_2) * (rMPC_U_h5_2 - rInputU_Ref_2)) + (rMPC_R_3 * (rMPC_U_h5_3 - rInputU_Ref_3) * (rMPC_U_h5_3 - rInputU_Ref_3)) + (rMPC_R_4 * (rMPC_U_h5_4 - rInputU_Ref_4) * (rMPC_U_h5_4 - rInputU_Ref_4)) + (rMPC_R_5 * (rMPC_U_h5_5 - rInputU_Ref_5) * (rMPC_U_h5_5 - rInputU_Ref_5)) + (rMPC_R_6 * (rMPC_U_h5_6 - rInputU_Ref_6) * (rMPC_U_h5_6 - rInputU_Ref_6)) + (rMPC_R_7 * (rMPC_U_h5_7 - rInputU_Ref_7) * (rMPC_U_h5_7 - rInputU_Ref_7)) + (rMPC_R_8 * (rMPC_U_h5_8 - rInputU_Ref_8) * (rMPC_U_h5_8 - rInputU_Ref_8)));
IF (rMPC_X_h6_1 > rRecipeMaxDifferentialPressMbar) THEN
    rMPC_BarrierPenalty := rMPC_BarrierPenalty + rMPC_BarrierWeight_Rho * (rMPC_X_h6_1 - rRecipeMaxDifferentialPressMbar) * (rMPC_X_h6_1 - rRecipeMaxDifferentialPressMbar);
END_IF;
rMPC_TotalCost := rMPC_TotalCost + ((rMPC_Q_1 * (rMPC_X_h6_1 - rStateX_Ref_1) * (rMPC_X_h6_1 - rStateX_Ref_1)) + (rMPC_Q_2 * (rMPC_X_h6_2 - rStateX_Ref_2) * (rMPC_X_h6_2 - rStateX_Ref_2)) + (rMPC_Q_3 * (rMPC_X_h6_3 - rStateX_Ref_3) * (rMPC_X_h6_3 - rStateX_Ref_3)) + (rMPC_Q_4 * (rMPC_X_h6_4 - rStateX_Ref_4) * (rMPC_X_h6_4 - rStateX_Ref_4)) + (rMPC_Q_5 * (rMPC_X_h6_5 - rStateX_Ref_5) * (rMPC_X_h6_5 - rStateX_Ref_5)) + (rMPC_Q_6 * (rMPC_X_h6_6 - rStateX_Ref_6) * (rMPC_X_h6_6 - rStateX_Ref_6)) + (rMPC_Q_7 * (rMPC_X_h6_7 - rStateX_Ref_7) * (rMPC_X_h6_7 - rStateX_Ref_7)) + (rMPC_Q_8 * (rMPC_X_h6_8 - rStateX_Ref_8) * (rMPC_X_h6_8 - rStateX_Ref_8))) + ((rMPC_R_1 * (rMPC_U_h6_1 - rInputU_Ref_1) * (rMPC_U_h6_1 - rInputU_Ref_1)) + (rMPC_R_2 * (rMPC_U_h6_2 - rInputU_Ref_2) * (rMPC_U_h6_2 - rInputU_Ref_2)) + (rMPC_R_3 * (rMPC_U_h6_3 - rInputU_Ref_3) * (rMPC_U_h6_3 - rInputU_Ref_3)) + (rMPC_R_4 * (rMPC_U_h6_4 - rInputU_Ref_4) * (rMPC_U_h6_4 - rInputU_Ref_4)) + (rMPC_R_5 * (rMPC_U_h6_5 - rInputU_Ref_5) * (rMPC_U_h6_5 - rInputU_Ref_5)) + (rMPC_R_6 * (rMPC_U_h6_6 - rInputU_Ref_6) * (rMPC_U_h6_6 - rInputU_Ref_6)) + (rMPC_R_7 * (rMPC_U_h6_7 - rInputU_Ref_7) * (rMPC_U_h6_7 - rInputU_Ref_7)) + (rMPC_R_8 * (rMPC_U_h6_8 - rInputU_Ref_8) * (rMPC_U_h6_8 - rInputU_Ref_8)));
IF (rMPC_X_h7_1 > rRecipeMaxDifferentialPressMbar) THEN
    rMPC_BarrierPenalty := rMPC_BarrierPenalty + rMPC_BarrierWeight_Rho * (rMPC_X_h7_1 - rRecipeMaxDifferentialPressMbar) * (rMPC_X_h7_1 - rRecipeMaxDifferentialPressMbar);
END_IF;
rMPC_TotalCost := rMPC_TotalCost + ((rMPC_Q_1 * (rMPC_X_h7_1 - rStateX_Ref_1) * (rMPC_X_h7_1 - rStateX_Ref_1)) + (rMPC_Q_2 * (rMPC_X_h7_2 - rStateX_Ref_2) * (rMPC_X_h7_2 - rStateX_Ref_2)) + (rMPC_Q_3 * (rMPC_X_h7_3 - rStateX_Ref_3) * (rMPC_X_h7_3 - rStateX_Ref_3)) + (rMPC_Q_4 * (rMPC_X_h7_4 - rStateX_Ref_4) * (rMPC_X_h7_4 - rStateX_Ref_4)) + (rMPC_Q_5 * (rMPC_X_h7_5 - rStateX_Ref_5) * (rMPC_X_h7_5 - rStateX_Ref_5)) + (rMPC_Q_6 * (rMPC_X_h7_6 - rStateX_Ref_6) * (rMPC_X_h7_6 - rStateX_Ref_6)) + (rMPC_Q_7 * (rMPC_X_h7_7 - rStateX_Ref_7) * (rMPC_X_h7_7 - rStateX_Ref_7)) + (rMPC_Q_8 * (rMPC_X_h7_8 - rStateX_Ref_8) * (rMPC_X_h7_8 - rStateX_Ref_8))) + ((rMPC_R_1 * (rMPC_U_h7_1 - rInputU_Ref_1) * (rMPC_U_h7_1 - rInputU_Ref_1)) + (rMPC_R_2 * (rMPC_U_h7_2 - rInputU_Ref_2) * (rMPC_U_h7_2 - rInputU_Ref_2)) + (rMPC_R_3 * (rMPC_U_h7_3 - rInputU_Ref_3) * (rMPC_U_h7_3 - rInputU_Ref_3)) + (rMPC_R_4 * (rMPC_U_h7_4 - rInputU_Ref_4) * (rMPC_U_h7_4 - rInputU_Ref_4)) + (rMPC_R_5 * (rMPC_U_h7_5 - rInputU_Ref_5) * (rMPC_U_h7_5 - rInputU_Ref_5)) + (rMPC_R_6 * (rMPC_U_h7_6 - rInputU_Ref_6) * (rMPC_U_h7_6 - rInputU_Ref_6)) + (rMPC_R_7 * (rMPC_U_h7_7 - rInputU_Ref_7) * (rMPC_U_h7_7 - rInputU_Ref_7)) + (rMPC_R_8 * (rMPC_U_h7_8 - rInputU_Ref_8) * (rMPC_U_h7_8 - rInputU_Ref_8)));
IF (rMPC_X_h8_1 > rRecipeMaxDifferentialPressMbar) THEN
    rMPC_BarrierPenalty := rMPC_BarrierPenalty + rMPC_BarrierWeight_Rho * (rMPC_X_h8_1 - rRecipeMaxDifferentialPressMbar) * (rMPC_X_h8_1 - rRecipeMaxDifferentialPressMbar);
END_IF;
rMPC_TotalCost := rMPC_TotalCost + ((rMPC_P_1 * (rMPC_X_h8_1 - rStateX_Ref_1) * (rMPC_X_h8_1 - rStateX_Ref_1)) + (rMPC_P_2 * (rMPC_X_h8_2 - rStateX_Ref_2) * (rMPC_X_h8_2 - rStateX_Ref_2)) + (rMPC_P_3 * (rMPC_X_h8_3 - rStateX_Ref_3) * (rMPC_X_h8_3 - rStateX_Ref_3)) + (rMPC_P_4 * (rMPC_X_h8_4 - rStateX_Ref_4) * (rMPC_X_h8_4 - rStateX_Ref_4)) + (rMPC_P_5 * (rMPC_X_h8_5 - rStateX_Ref_5) * (rMPC_X_h8_5 - rStateX_Ref_5)) + (rMPC_P_6 * (rMPC_X_h8_6 - rStateX_Ref_6) * (rMPC_X_h8_6 - rStateX_Ref_6)) + (rMPC_P_7 * (rMPC_X_h8_7 - rStateX_Ref_7) * (rMPC_X_h8_7 - rStateX_Ref_7)) + (rMPC_P_8 * (rMPC_X_h8_8 - rStateX_Ref_8) * (rMPC_X_h8_8 - rStateX_Ref_8))) + rMPC_BarrierPenalty;

(* 1C: Backward Adjoint Costate Recursion h = 8 -> 0 *)
rMPC_Lambda_h8_1 := 2.0 * rMPC_P_1 * (rMPC_X_h8_1 - rStateX_Ref_1);
rMPC_Lambda_h8_2 := 2.0 * rMPC_P_2 * (rMPC_X_h8_2 - rStateX_Ref_2);
rMPC_Lambda_h8_3 := 2.0 * rMPC_P_3 * (rMPC_X_h8_3 - rStateX_Ref_3);
rMPC_Lambda_h8_4 := 2.0 * rMPC_P_4 * (rMPC_X_h8_4 - rStateX_Ref_4);
rMPC_Lambda_h8_5 := 2.0 * rMPC_P_5 * (rMPC_X_h8_5 - rStateX_Ref_5);
rMPC_Lambda_h8_6 := 2.0 * rMPC_P_6 * (rMPC_X_h8_6 - rStateX_Ref_6);
rMPC_Lambda_h8_7 := 2.0 * rMPC_P_7 * (rMPC_X_h8_7 - rStateX_Ref_7);
rMPC_Lambda_h8_8 := 2.0 * rMPC_P_8 * (rMPC_X_h8_8 - rStateX_Ref_8);
IF (rMPC_X_h8_1 > rRecipeMaxDifferentialPressMbar) THEN
    rMPC_Lambda_h8_1 := rMPC_Lambda_h8_1 + 2.0 * rMPC_BarrierWeight_Rho * (rMPC_X_h8_1 - rRecipeMaxDifferentialPressMbar);
END_IF;

(* Adjoint stage h=7 *)
rMPC_Lambda_h7_1 := (2.0 * rMPC_Q_1 * (rMPC_X_h7_1 - rStateX_Ref_1)) + ((rMatA_1_1 * rMPC_Lambda_h8_1) + (rMatA_2_1 * rMPC_Lambda_h8_2) + (rMatA_3_1 * rMPC_Lambda_h8_3) + (rMatA_4_1 * rMPC_Lambda_h8_4) + (rMatA_5_1 * rMPC_Lambda_h8_5) + (rMatA_6_1 * rMPC_Lambda_h8_6) + (rMatA_7_1 * rMPC_Lambda_h8_7) + (rMatA_8_1 * rMPC_Lambda_h8_8));
rMPC_Lambda_h7_2 := (2.0 * rMPC_Q_2 * (rMPC_X_h7_2 - rStateX_Ref_2)) + ((rMatA_1_2 * rMPC_Lambda_h8_1) + (rMatA_2_2 * rMPC_Lambda_h8_2) + (rMatA_3_2 * rMPC_Lambda_h8_3) + (rMatA_4_2 * rMPC_Lambda_h8_4) + (rMatA_5_2 * rMPC_Lambda_h8_5) + (rMatA_6_2 * rMPC_Lambda_h8_6) + (rMatA_7_2 * rMPC_Lambda_h8_7) + (rMatA_8_2 * rMPC_Lambda_h8_8));
rMPC_Lambda_h7_3 := (2.0 * rMPC_Q_3 * (rMPC_X_h7_3 - rStateX_Ref_3)) + ((rMatA_1_3 * rMPC_Lambda_h8_1) + (rMatA_2_3 * rMPC_Lambda_h8_2) + (rMatA_3_3 * rMPC_Lambda_h8_3) + (rMatA_4_3 * rMPC_Lambda_h8_4) + (rMatA_5_3 * rMPC_Lambda_h8_5) + (rMatA_6_3 * rMPC_Lambda_h8_6) + (rMatA_7_3 * rMPC_Lambda_h8_7) + (rMatA_8_3 * rMPC_Lambda_h8_8));
rMPC_Lambda_h7_4 := (2.0 * rMPC_Q_4 * (rMPC_X_h7_4 - rStateX_Ref_4)) + ((rMatA_1_4 * rMPC_Lambda_h8_1) + (rMatA_2_4 * rMPC_Lambda_h8_2) + (rMatA_3_4 * rMPC_Lambda_h8_3) + (rMatA_4_4 * rMPC_Lambda_h8_4) + (rMatA_5_4 * rMPC_Lambda_h8_5) + (rMatA_6_4 * rMPC_Lambda_h8_6) + (rMatA_7_4 * rMPC_Lambda_h8_7) + (rMatA_8_4 * rMPC_Lambda_h8_8));
rMPC_Lambda_h7_5 := (2.0 * rMPC_Q_5 * (rMPC_X_h7_5 - rStateX_Ref_5)) + ((rMatA_1_5 * rMPC_Lambda_h8_1) + (rMatA_2_5 * rMPC_Lambda_h8_2) + (rMatA_3_5 * rMPC_Lambda_h8_3) + (rMatA_4_5 * rMPC_Lambda_h8_4) + (rMatA_5_5 * rMPC_Lambda_h8_5) + (rMatA_6_5 * rMPC_Lambda_h8_6) + (rMatA_7_5 * rMPC_Lambda_h8_7) + (rMatA_8_5 * rMPC_Lambda_h8_8));
rMPC_Lambda_h7_6 := (2.0 * rMPC_Q_6 * (rMPC_X_h7_6 - rStateX_Ref_6)) + ((rMatA_1_6 * rMPC_Lambda_h8_1) + (rMatA_2_6 * rMPC_Lambda_h8_2) + (rMatA_3_6 * rMPC_Lambda_h8_3) + (rMatA_4_6 * rMPC_Lambda_h8_4) + (rMatA_5_6 * rMPC_Lambda_h8_5) + (rMatA_6_6 * rMPC_Lambda_h8_6) + (rMatA_7_6 * rMPC_Lambda_h8_7) + (rMatA_8_6 * rMPC_Lambda_h8_8));
rMPC_Lambda_h7_7 := (2.0 * rMPC_Q_7 * (rMPC_X_h7_7 - rStateX_Ref_7)) + ((rMatA_1_7 * rMPC_Lambda_h8_1) + (rMatA_2_7 * rMPC_Lambda_h8_2) + (rMatA_3_7 * rMPC_Lambda_h8_3) + (rMatA_4_7 * rMPC_Lambda_h8_4) + (rMatA_5_7 * rMPC_Lambda_h8_5) + (rMatA_6_7 * rMPC_Lambda_h8_6) + (rMatA_7_7 * rMPC_Lambda_h8_7) + (rMatA_8_7 * rMPC_Lambda_h8_8));
rMPC_Lambda_h7_8 := (2.0 * rMPC_Q_8 * (rMPC_X_h7_8 - rStateX_Ref_8)) + ((rMatA_1_8 * rMPC_Lambda_h8_1) + (rMatA_2_8 * rMPC_Lambda_h8_2) + (rMatA_3_8 * rMPC_Lambda_h8_3) + (rMatA_4_8 * rMPC_Lambda_h8_4) + (rMatA_5_8 * rMPC_Lambda_h8_5) + (rMatA_6_8 * rMPC_Lambda_h8_6) + (rMatA_7_8 * rMPC_Lambda_h8_7) + (rMatA_8_8 * rMPC_Lambda_h8_8));
IF (rMPC_X_h7_1 > rRecipeMaxDifferentialPressMbar) THEN
    rMPC_Lambda_h7_1 := rMPC_Lambda_h7_1 + 2.0 * rMPC_BarrierWeight_Rho * (rMPC_X_h7_1 - rRecipeMaxDifferentialPressMbar);
END_IF;
(* Adjoint stage h=6 *)
rMPC_Lambda_h6_1 := (2.0 * rMPC_Q_1 * (rMPC_X_h6_1 - rStateX_Ref_1)) + ((rMatA_1_1 * rMPC_Lambda_h7_1) + (rMatA_2_1 * rMPC_Lambda_h7_2) + (rMatA_3_1 * rMPC_Lambda_h7_3) + (rMatA_4_1 * rMPC_Lambda_h7_4) + (rMatA_5_1 * rMPC_Lambda_h7_5) + (rMatA_6_1 * rMPC_Lambda_h7_6) + (rMatA_7_1 * rMPC_Lambda_h7_7) + (rMatA_8_1 * rMPC_Lambda_h7_8));
rMPC_Lambda_h6_2 := (2.0 * rMPC_Q_2 * (rMPC_X_h6_2 - rStateX_Ref_2)) + ((rMatA_1_2 * rMPC_Lambda_h7_1) + (rMatA_2_2 * rMPC_Lambda_h7_2) + (rMatA_3_2 * rMPC_Lambda_h7_3) + (rMatA_4_2 * rMPC_Lambda_h7_4) + (rMatA_5_2 * rMPC_Lambda_h7_5) + (rMatA_6_2 * rMPC_Lambda_h7_6) + (rMatA_7_2 * rMPC_Lambda_h7_7) + (rMatA_8_2 * rMPC_Lambda_h7_8));
rMPC_Lambda_h6_3 := (2.0 * rMPC_Q_3 * (rMPC_X_h6_3 - rStateX_Ref_3)) + ((rMatA_1_3 * rMPC_Lambda_h7_1) + (rMatA_2_3 * rMPC_Lambda_h7_2) + (rMatA_3_3 * rMPC_Lambda_h7_3) + (rMatA_4_3 * rMPC_Lambda_h7_4) + (rMatA_5_3 * rMPC_Lambda_h7_5) + (rMatA_6_3 * rMPC_Lambda_h7_6) + (rMatA_7_3 * rMPC_Lambda_h7_7) + (rMatA_8_3 * rMPC_Lambda_h7_8));
rMPC_Lambda_h6_4 := (2.0 * rMPC_Q_4 * (rMPC_X_h6_4 - rStateX_Ref_4)) + ((rMatA_1_4 * rMPC_Lambda_h7_1) + (rMatA_2_4 * rMPC_Lambda_h7_2) + (rMatA_3_4 * rMPC_Lambda_h7_3) + (rMatA_4_4 * rMPC_Lambda_h7_4) + (rMatA_5_4 * rMPC_Lambda_h7_5) + (rMatA_6_4 * rMPC_Lambda_h7_6) + (rMatA_7_4 * rMPC_Lambda_h7_7) + (rMatA_8_4 * rMPC_Lambda_h7_8));
rMPC_Lambda_h6_5 := (2.0 * rMPC_Q_5 * (rMPC_X_h6_5 - rStateX_Ref_5)) + ((rMatA_1_5 * rMPC_Lambda_h7_1) + (rMatA_2_5 * rMPC_Lambda_h7_2) + (rMatA_3_5 * rMPC_Lambda_h7_3) + (rMatA_4_5 * rMPC_Lambda_h7_4) + (rMatA_5_5 * rMPC_Lambda_h7_5) + (rMatA_6_5 * rMPC_Lambda_h7_6) + (rMatA_7_5 * rMPC_Lambda_h7_7) + (rMatA_8_5 * rMPC_Lambda_h7_8));
rMPC_Lambda_h6_6 := (2.0 * rMPC_Q_6 * (rMPC_X_h6_6 - rStateX_Ref_6)) + ((rMatA_1_6 * rMPC_Lambda_h7_1) + (rMatA_2_6 * rMPC_Lambda_h7_2) + (rMatA_3_6 * rMPC_Lambda_h7_3) + (rMatA_4_6 * rMPC_Lambda_h7_4) + (rMatA_5_6 * rMPC_Lambda_h7_5) + (rMatA_6_6 * rMPC_Lambda_h7_6) + (rMatA_7_6 * rMPC_Lambda_h7_7) + (rMatA_8_6 * rMPC_Lambda_h7_8));
rMPC_Lambda_h6_7 := (2.0 * rMPC_Q_7 * (rMPC_X_h6_7 - rStateX_Ref_7)) + ((rMatA_1_7 * rMPC_Lambda_h7_1) + (rMatA_2_7 * rMPC_Lambda_h7_2) + (rMatA_3_7 * rMPC_Lambda_h7_3) + (rMatA_4_7 * rMPC_Lambda_h7_4) + (rMatA_5_7 * rMPC_Lambda_h7_5) + (rMatA_6_7 * rMPC_Lambda_h7_6) + (rMatA_7_7 * rMPC_Lambda_h7_7) + (rMatA_8_7 * rMPC_Lambda_h7_8));
rMPC_Lambda_h6_8 := (2.0 * rMPC_Q_8 * (rMPC_X_h6_8 - rStateX_Ref_8)) + ((rMatA_1_8 * rMPC_Lambda_h7_1) + (rMatA_2_8 * rMPC_Lambda_h7_2) + (rMatA_3_8 * rMPC_Lambda_h7_3) + (rMatA_4_8 * rMPC_Lambda_h7_4) + (rMatA_5_8 * rMPC_Lambda_h7_5) + (rMatA_6_8 * rMPC_Lambda_h7_6) + (rMatA_7_8 * rMPC_Lambda_h7_7) + (rMatA_8_8 * rMPC_Lambda_h7_8));
IF (rMPC_X_h6_1 > rRecipeMaxDifferentialPressMbar) THEN
    rMPC_Lambda_h6_1 := rMPC_Lambda_h6_1 + 2.0 * rMPC_BarrierWeight_Rho * (rMPC_X_h6_1 - rRecipeMaxDifferentialPressMbar);
END_IF;
(* Adjoint stage h=5 *)
rMPC_Lambda_h5_1 := (2.0 * rMPC_Q_1 * (rMPC_X_h5_1 - rStateX_Ref_1)) + ((rMatA_1_1 * rMPC_Lambda_h6_1) + (rMatA_2_1 * rMPC_Lambda_h6_2) + (rMatA_3_1 * rMPC_Lambda_h6_3) + (rMatA_4_1 * rMPC_Lambda_h6_4) + (rMatA_5_1 * rMPC_Lambda_h6_5) + (rMatA_6_1 * rMPC_Lambda_h6_6) + (rMatA_7_1 * rMPC_Lambda_h6_7) + (rMatA_8_1 * rMPC_Lambda_h6_8));
rMPC_Lambda_h5_2 := (2.0 * rMPC_Q_2 * (rMPC_X_h5_2 - rStateX_Ref_2)) + ((rMatA_1_2 * rMPC_Lambda_h6_1) + (rMatA_2_2 * rMPC_Lambda_h6_2) + (rMatA_3_2 * rMPC_Lambda_h6_3) + (rMatA_4_2 * rMPC_Lambda_h6_4) + (rMatA_5_2 * rMPC_Lambda_h6_5) + (rMatA_6_2 * rMPC_Lambda_h6_6) + (rMatA_7_2 * rMPC_Lambda_h6_7) + (rMatA_8_2 * rMPC_Lambda_h6_8));
rMPC_Lambda_h5_3 := (2.0 * rMPC_Q_3 * (rMPC_X_h5_3 - rStateX_Ref_3)) + ((rMatA_1_3 * rMPC_Lambda_h6_1) + (rMatA_2_3 * rMPC_Lambda_h6_2) + (rMatA_3_3 * rMPC_Lambda_h6_3) + (rMatA_4_3 * rMPC_Lambda_h6_4) + (rMatA_5_3 * rMPC_Lambda_h6_5) + (rMatA_6_3 * rMPC_Lambda_h6_6) + (rMatA_7_3 * rMPC_Lambda_h6_7) + (rMatA_8_3 * rMPC_Lambda_h6_8));
rMPC_Lambda_h5_4 := (2.0 * rMPC_Q_4 * (rMPC_X_h5_4 - rStateX_Ref_4)) + ((rMatA_1_4 * rMPC_Lambda_h6_1) + (rMatA_2_4 * rMPC_Lambda_h6_2) + (rMatA_3_4 * rMPC_Lambda_h6_3) + (rMatA_4_4 * rMPC_Lambda_h6_4) + (rMatA_5_4 * rMPC_Lambda_h6_5) + (rMatA_6_4 * rMPC_Lambda_h6_6) + (rMatA_7_4 * rMPC_Lambda_h6_7) + (rMatA_8_4 * rMPC_Lambda_h6_8));
rMPC_Lambda_h5_5 := (2.0 * rMPC_Q_5 * (rMPC_X_h5_5 - rStateX_Ref_5)) + ((rMatA_1_5 * rMPC_Lambda_h6_1) + (rMatA_2_5 * rMPC_Lambda_h6_2) + (rMatA_3_5 * rMPC_Lambda_h6_3) + (rMatA_4_5 * rMPC_Lambda_h6_4) + (rMatA_5_5 * rMPC_Lambda_h6_5) + (rMatA_6_5 * rMPC_Lambda_h6_6) + (rMatA_7_5 * rMPC_Lambda_h6_7) + (rMatA_8_5 * rMPC_Lambda_h6_8));
rMPC_Lambda_h5_6 := (2.0 * rMPC_Q_6 * (rMPC_X_h5_6 - rStateX_Ref_6)) + ((rMatA_1_6 * rMPC_Lambda_h6_1) + (rMatA_2_6 * rMPC_Lambda_h6_2) + (rMatA_3_6 * rMPC_Lambda_h6_3) + (rMatA_4_6 * rMPC_Lambda_h6_4) + (rMatA_5_6 * rMPC_Lambda_h6_5) + (rMatA_6_6 * rMPC_Lambda_h6_6) + (rMatA_7_6 * rMPC_Lambda_h6_7) + (rMatA_8_6 * rMPC_Lambda_h6_8));
rMPC_Lambda_h5_7 := (2.0 * rMPC_Q_7 * (rMPC_X_h5_7 - rStateX_Ref_7)) + ((rMatA_1_7 * rMPC_Lambda_h6_1) + (rMatA_2_7 * rMPC_Lambda_h6_2) + (rMatA_3_7 * rMPC_Lambda_h6_3) + (rMatA_4_7 * rMPC_Lambda_h6_4) + (rMatA_5_7 * rMPC_Lambda_h6_5) + (rMatA_6_7 * rMPC_Lambda_h6_6) + (rMatA_7_7 * rMPC_Lambda_h6_7) + (rMatA_8_7 * rMPC_Lambda_h6_8));
rMPC_Lambda_h5_8 := (2.0 * rMPC_Q_8 * (rMPC_X_h5_8 - rStateX_Ref_8)) + ((rMatA_1_8 * rMPC_Lambda_h6_1) + (rMatA_2_8 * rMPC_Lambda_h6_2) + (rMatA_3_8 * rMPC_Lambda_h6_3) + (rMatA_4_8 * rMPC_Lambda_h6_4) + (rMatA_5_8 * rMPC_Lambda_h6_5) + (rMatA_6_8 * rMPC_Lambda_h6_6) + (rMatA_7_8 * rMPC_Lambda_h6_7) + (rMatA_8_8 * rMPC_Lambda_h6_8));
IF (rMPC_X_h5_1 > rRecipeMaxDifferentialPressMbar) THEN
    rMPC_Lambda_h5_1 := rMPC_Lambda_h5_1 + 2.0 * rMPC_BarrierWeight_Rho * (rMPC_X_h5_1 - rRecipeMaxDifferentialPressMbar);
END_IF;
(* Adjoint stage h=4 *)
rMPC_Lambda_h4_1 := (2.0 * rMPC_Q_1 * (rMPC_X_h4_1 - rStateX_Ref_1)) + ((rMatA_1_1 * rMPC_Lambda_h5_1) + (rMatA_2_1 * rMPC_Lambda_h5_2) + (rMatA_3_1 * rMPC_Lambda_h5_3) + (rMatA_4_1 * rMPC_Lambda_h5_4) + (rMatA_5_1 * rMPC_Lambda_h5_5) + (rMatA_6_1 * rMPC_Lambda_h5_6) + (rMatA_7_1 * rMPC_Lambda_h5_7) + (rMatA_8_1 * rMPC_Lambda_h5_8));
rMPC_Lambda_h4_2 := (2.0 * rMPC_Q_2 * (rMPC_X_h4_2 - rStateX_Ref_2)) + ((rMatA_1_2 * rMPC_Lambda_h5_1) + (rMatA_2_2 * rMPC_Lambda_h5_2) + (rMatA_3_2 * rMPC_Lambda_h5_3) + (rMatA_4_2 * rMPC_Lambda_h5_4) + (rMatA_5_2 * rMPC_Lambda_h5_5) + (rMatA_6_2 * rMPC_Lambda_h5_6) + (rMatA_7_2 * rMPC_Lambda_h5_7) + (rMatA_8_2 * rMPC_Lambda_h5_8));
rMPC_Lambda_h4_3 := (2.0 * rMPC_Q_3 * (rMPC_X_h4_3 - rStateX_Ref_3)) + ((rMatA_1_3 * rMPC_Lambda_h5_1) + (rMatA_2_3 * rMPC_Lambda_h5_2) + (rMatA_3_3 * rMPC_Lambda_h5_3) + (rMatA_4_3 * rMPC_Lambda_h5_4) + (rMatA_5_3 * rMPC_Lambda_h5_5) + (rMatA_6_3 * rMPC_Lambda_h5_6) + (rMatA_7_3 * rMPC_Lambda_h5_7) + (rMatA_8_3 * rMPC_Lambda_h5_8));
rMPC_Lambda_h4_4 := (2.0 * rMPC_Q_4 * (rMPC_X_h4_4 - rStateX_Ref_4)) + ((rMatA_1_4 * rMPC_Lambda_h5_1) + (rMatA_2_4 * rMPC_Lambda_h5_2) + (rMatA_3_4 * rMPC_Lambda_h5_3) + (rMatA_4_4 * rMPC_Lambda_h5_4) + (rMatA_5_4 * rMPC_Lambda_h5_5) + (rMatA_6_4 * rMPC_Lambda_h5_6) + (rMatA_7_4 * rMPC_Lambda_h5_7) + (rMatA_8_4 * rMPC_Lambda_h5_8));
rMPC_Lambda_h4_5 := (2.0 * rMPC_Q_5 * (rMPC_X_h4_5 - rStateX_Ref_5)) + ((rMatA_1_5 * rMPC_Lambda_h5_1) + (rMatA_2_5 * rMPC_Lambda_h5_2) + (rMatA_3_5 * rMPC_Lambda_h5_3) + (rMatA_4_5 * rMPC_Lambda_h5_4) + (rMatA_5_5 * rMPC_Lambda_h5_5) + (rMatA_6_5 * rMPC_Lambda_h5_6) + (rMatA_7_5 * rMPC_Lambda_h5_7) + (rMatA_8_5 * rMPC_Lambda_h5_8));
rMPC_Lambda_h4_6 := (2.0 * rMPC_Q_6 * (rMPC_X_h4_6 - rStateX_Ref_6)) + ((rMatA_1_6 * rMPC_Lambda_h5_1) + (rMatA_2_6 * rMPC_Lambda_h5_2) + (rMatA_3_6 * rMPC_Lambda_h5_3) + (rMatA_4_6 * rMPC_Lambda_h5_4) + (rMatA_5_6 * rMPC_Lambda_h5_5) + (rMatA_6_6 * rMPC_Lambda_h5_6) + (rMatA_7_6 * rMPC_Lambda_h5_7) + (rMatA_8_6 * rMPC_Lambda_h5_8));
rMPC_Lambda_h4_7 := (2.0 * rMPC_Q_7 * (rMPC_X_h4_7 - rStateX_Ref_7)) + ((rMatA_1_7 * rMPC_Lambda_h5_1) + (rMatA_2_7 * rMPC_Lambda_h5_2) + (rMatA_3_7 * rMPC_Lambda_h5_3) + (rMatA_4_7 * rMPC_Lambda_h5_4) + (rMatA_5_7 * rMPC_Lambda_h5_5) + (rMatA_6_7 * rMPC_Lambda_h5_6) + (rMatA_7_7 * rMPC_Lambda_h5_7) + (rMatA_8_7 * rMPC_Lambda_h5_8));
rMPC_Lambda_h4_8 := (2.0 * rMPC_Q_8 * (rMPC_X_h4_8 - rStateX_Ref_8)) + ((rMatA_1_8 * rMPC_Lambda_h5_1) + (rMatA_2_8 * rMPC_Lambda_h5_2) + (rMatA_3_8 * rMPC_Lambda_h5_3) + (rMatA_4_8 * rMPC_Lambda_h5_4) + (rMatA_5_8 * rMPC_Lambda_h5_5) + (rMatA_6_8 * rMPC_Lambda_h5_6) + (rMatA_7_8 * rMPC_Lambda_h5_7) + (rMatA_8_8 * rMPC_Lambda_h5_8));
IF (rMPC_X_h4_1 > rRecipeMaxDifferentialPressMbar) THEN
    rMPC_Lambda_h4_1 := rMPC_Lambda_h4_1 + 2.0 * rMPC_BarrierWeight_Rho * (rMPC_X_h4_1 - rRecipeMaxDifferentialPressMbar);
END_IF;
(* Adjoint stage h=3 *)
rMPC_Lambda_h3_1 := (2.0 * rMPC_Q_1 * (rMPC_X_h3_1 - rStateX_Ref_1)) + ((rMatA_1_1 * rMPC_Lambda_h4_1) + (rMatA_2_1 * rMPC_Lambda_h4_2) + (rMatA_3_1 * rMPC_Lambda_h4_3) + (rMatA_4_1 * rMPC_Lambda_h4_4) + (rMatA_5_1 * rMPC_Lambda_h4_5) + (rMatA_6_1 * rMPC_Lambda_h4_6) + (rMatA_7_1 * rMPC_Lambda_h4_7) + (rMatA_8_1 * rMPC_Lambda_h4_8));
rMPC_Lambda_h3_2 := (2.0 * rMPC_Q_2 * (rMPC_X_h3_2 - rStateX_Ref_2)) + ((rMatA_1_2 * rMPC_Lambda_h4_1) + (rMatA_2_2 * rMPC_Lambda_h4_2) + (rMatA_3_2 * rMPC_Lambda_h4_3) + (rMatA_4_2 * rMPC_Lambda_h4_4) + (rMatA_5_2 * rMPC_Lambda_h4_5) + (rMatA_6_2 * rMPC_Lambda_h4_6) + (rMatA_7_2 * rMPC_Lambda_h4_7) + (rMatA_8_2 * rMPC_Lambda_h4_8));
rMPC_Lambda_h3_3 := (2.0 * rMPC_Q_3 * (rMPC_X_h3_3 - rStateX_Ref_3)) + ((rMatA_1_3 * rMPC_Lambda_h4_1) + (rMatA_2_3 * rMPC_Lambda_h4_2) + (rMatA_3_3 * rMPC_Lambda_h4_3) + (rMatA_4_3 * rMPC_Lambda_h4_4) + (rMatA_5_3 * rMPC_Lambda_h4_5) + (rMatA_6_3 * rMPC_Lambda_h4_6) + (rMatA_7_3 * rMPC_Lambda_h4_7) + (rMatA_8_3 * rMPC_Lambda_h4_8));
rMPC_Lambda_h3_4 := (2.0 * rMPC_Q_4 * (rMPC_X_h3_4 - rStateX_Ref_4)) + ((rMatA_1_4 * rMPC_Lambda_h4_1) + (rMatA_2_4 * rMPC_Lambda_h4_2) + (rMatA_3_4 * rMPC_Lambda_h4_3) + (rMatA_4_4 * rMPC_Lambda_h4_4) + (rMatA_5_4 * rMPC_Lambda_h4_5) + (rMatA_6_4 * rMPC_Lambda_h4_6) + (rMatA_7_4 * rMPC_Lambda_h4_7) + (rMatA_8_4 * rMPC_Lambda_h4_8));
rMPC_Lambda_h3_5 := (2.0 * rMPC_Q_5 * (rMPC_X_h3_5 - rStateX_Ref_5)) + ((rMatA_1_5 * rMPC_Lambda_h4_1) + (rMatA_2_5 * rMPC_Lambda_h4_2) + (rMatA_3_5 * rMPC_Lambda_h4_3) + (rMatA_4_5 * rMPC_Lambda_h4_4) + (rMatA_5_5 * rMPC_Lambda_h4_5) + (rMatA_6_5 * rMPC_Lambda_h4_6) + (rMatA_7_5 * rMPC_Lambda_h4_7) + (rMatA_8_5 * rMPC_Lambda_h4_8));
rMPC_Lambda_h3_6 := (2.0 * rMPC_Q_6 * (rMPC_X_h3_6 - rStateX_Ref_6)) + ((rMatA_1_6 * rMPC_Lambda_h4_1) + (rMatA_2_6 * rMPC_Lambda_h4_2) + (rMatA_3_6 * rMPC_Lambda_h4_3) + (rMatA_4_6 * rMPC_Lambda_h4_4) + (rMatA_5_6 * rMPC_Lambda_h4_5) + (rMatA_6_6 * rMPC_Lambda_h4_6) + (rMatA_7_6 * rMPC_Lambda_h4_7) + (rMatA_8_6 * rMPC_Lambda_h4_8));
rMPC_Lambda_h3_7 := (2.0 * rMPC_Q_7 * (rMPC_X_h3_7 - rStateX_Ref_7)) + ((rMatA_1_7 * rMPC_Lambda_h4_1) + (rMatA_2_7 * rMPC_Lambda_h4_2) + (rMatA_3_7 * rMPC_Lambda_h4_3) + (rMatA_4_7 * rMPC_Lambda_h4_4) + (rMatA_5_7 * rMPC_Lambda_h4_5) + (rMatA_6_7 * rMPC_Lambda_h4_6) + (rMatA_7_7 * rMPC_Lambda_h4_7) + (rMatA_8_7 * rMPC_Lambda_h4_8));
rMPC_Lambda_h3_8 := (2.0 * rMPC_Q_8 * (rMPC_X_h3_8 - rStateX_Ref_8)) + ((rMatA_1_8 * rMPC_Lambda_h4_1) + (rMatA_2_8 * rMPC_Lambda_h4_2) + (rMatA_3_8 * rMPC_Lambda_h4_3) + (rMatA_4_8 * rMPC_Lambda_h4_4) + (rMatA_5_8 * rMPC_Lambda_h4_5) + (rMatA_6_8 * rMPC_Lambda_h4_6) + (rMatA_7_8 * rMPC_Lambda_h4_7) + (rMatA_8_8 * rMPC_Lambda_h4_8));
IF (rMPC_X_h3_1 > rRecipeMaxDifferentialPressMbar) THEN
    rMPC_Lambda_h3_1 := rMPC_Lambda_h3_1 + 2.0 * rMPC_BarrierWeight_Rho * (rMPC_X_h3_1 - rRecipeMaxDifferentialPressMbar);
END_IF;
(* Adjoint stage h=2 *)
rMPC_Lambda_h2_1 := (2.0 * rMPC_Q_1 * (rMPC_X_h2_1 - rStateX_Ref_1)) + ((rMatA_1_1 * rMPC_Lambda_h3_1) + (rMatA_2_1 * rMPC_Lambda_h3_2) + (rMatA_3_1 * rMPC_Lambda_h3_3) + (rMatA_4_1 * rMPC_Lambda_h3_4) + (rMatA_5_1 * rMPC_Lambda_h3_5) + (rMatA_6_1 * rMPC_Lambda_h3_6) + (rMatA_7_1 * rMPC_Lambda_h3_7) + (rMatA_8_1 * rMPC_Lambda_h3_8));
rMPC_Lambda_h2_2 := (2.0 * rMPC_Q_2 * (rMPC_X_h2_2 - rStateX_Ref_2)) + ((rMatA_1_2 * rMPC_Lambda_h3_1) + (rMatA_2_2 * rMPC_Lambda_h3_2) + (rMatA_3_2 * rMPC_Lambda_h3_3) + (rMatA_4_2 * rMPC_Lambda_h3_4) + (rMatA_5_2 * rMPC_Lambda_h3_5) + (rMatA_6_2 * rMPC_Lambda_h3_6) + (rMatA_7_2 * rMPC_Lambda_h3_7) + (rMatA_8_2 * rMPC_Lambda_h3_8));
rMPC_Lambda_h2_3 := (2.0 * rMPC_Q_3 * (rMPC_X_h2_3 - rStateX_Ref_3)) + ((rMatA_1_3 * rMPC_Lambda_h3_1) + (rMatA_2_3 * rMPC_Lambda_h3_2) + (rMatA_3_3 * rMPC_Lambda_h3_3) + (rMatA_4_3 * rMPC_Lambda_h3_4) + (rMatA_5_3 * rMPC_Lambda_h3_5) + (rMatA_6_3 * rMPC_Lambda_h3_6) + (rMatA_7_3 * rMPC_Lambda_h3_7) + (rMatA_8_3 * rMPC_Lambda_h3_8));
rMPC_Lambda_h2_4 := (2.0 * rMPC_Q_4 * (rMPC_X_h2_4 - rStateX_Ref_4)) + ((rMatA_1_4 * rMPC_Lambda_h3_1) + (rMatA_2_4 * rMPC_Lambda_h3_2) + (rMatA_3_4 * rMPC_Lambda_h3_3) + (rMatA_4_4 * rMPC_Lambda_h3_4) + (rMatA_5_4 * rMPC_Lambda_h3_5) + (rMatA_6_4 * rMPC_Lambda_h3_6) + (rMatA_7_4 * rMPC_Lambda_h3_7) + (rMatA_8_4 * rMPC_Lambda_h3_8));
rMPC_Lambda_h2_5 := (2.0 * rMPC_Q_5 * (rMPC_X_h2_5 - rStateX_Ref_5)) + ((rMatA_1_5 * rMPC_Lambda_h3_1) + (rMatA_2_5 * rMPC_Lambda_h3_2) + (rMatA_3_5 * rMPC_Lambda_h3_3) + (rMatA_4_5 * rMPC_Lambda_h3_4) + (rMatA_5_5 * rMPC_Lambda_h3_5) + (rMatA_6_5 * rMPC_Lambda_h3_6) + (rMatA_7_5 * rMPC_Lambda_h3_7) + (rMatA_8_5 * rMPC_Lambda_h3_8));
rMPC_Lambda_h2_6 := (2.0 * rMPC_Q_6 * (rMPC_X_h2_6 - rStateX_Ref_6)) + ((rMatA_1_6 * rMPC_Lambda_h3_1) + (rMatA_2_6 * rMPC_Lambda_h3_2) + (rMatA_3_6 * rMPC_Lambda_h3_3) + (rMatA_4_6 * rMPC_Lambda_h3_4) + (rMatA_5_6 * rMPC_Lambda_h3_5) + (rMatA_6_6 * rMPC_Lambda_h3_6) + (rMatA_7_6 * rMPC_Lambda_h3_7) + (rMatA_8_6 * rMPC_Lambda_h3_8));
rMPC_Lambda_h2_7 := (2.0 * rMPC_Q_7 * (rMPC_X_h2_7 - rStateX_Ref_7)) + ((rMatA_1_7 * rMPC_Lambda_h3_1) + (rMatA_2_7 * rMPC_Lambda_h3_2) + (rMatA_3_7 * rMPC_Lambda_h3_3) + (rMatA_4_7 * rMPC_Lambda_h3_4) + (rMatA_5_7 * rMPC_Lambda_h3_5) + (rMatA_6_7 * rMPC_Lambda_h3_6) + (rMatA_7_7 * rMPC_Lambda_h3_7) + (rMatA_8_7 * rMPC_Lambda_h3_8));
rMPC_Lambda_h2_8 := (2.0 * rMPC_Q_8 * (rMPC_X_h2_8 - rStateX_Ref_8)) + ((rMatA_1_8 * rMPC_Lambda_h3_1) + (rMatA_2_8 * rMPC_Lambda_h3_2) + (rMatA_3_8 * rMPC_Lambda_h3_3) + (rMatA_4_8 * rMPC_Lambda_h3_4) + (rMatA_5_8 * rMPC_Lambda_h3_5) + (rMatA_6_8 * rMPC_Lambda_h3_6) + (rMatA_7_8 * rMPC_Lambda_h3_7) + (rMatA_8_8 * rMPC_Lambda_h3_8));
IF (rMPC_X_h2_1 > rRecipeMaxDifferentialPressMbar) THEN
    rMPC_Lambda_h2_1 := rMPC_Lambda_h2_1 + 2.0 * rMPC_BarrierWeight_Rho * (rMPC_X_h2_1 - rRecipeMaxDifferentialPressMbar);
END_IF;
(* Adjoint stage h=1 *)
rMPC_Lambda_h1_1 := (2.0 * rMPC_Q_1 * (rMPC_X_h1_1 - rStateX_Ref_1)) + ((rMatA_1_1 * rMPC_Lambda_h2_1) + (rMatA_2_1 * rMPC_Lambda_h2_2) + (rMatA_3_1 * rMPC_Lambda_h2_3) + (rMatA_4_1 * rMPC_Lambda_h2_4) + (rMatA_5_1 * rMPC_Lambda_h2_5) + (rMatA_6_1 * rMPC_Lambda_h2_6) + (rMatA_7_1 * rMPC_Lambda_h2_7) + (rMatA_8_1 * rMPC_Lambda_h2_8));
rMPC_Lambda_h1_2 := (2.0 * rMPC_Q_2 * (rMPC_X_h1_2 - rStateX_Ref_2)) + ((rMatA_1_2 * rMPC_Lambda_h2_1) + (rMatA_2_2 * rMPC_Lambda_h2_2) + (rMatA_3_2 * rMPC_Lambda_h2_3) + (rMatA_4_2 * rMPC_Lambda_h2_4) + (rMatA_5_2 * rMPC_Lambda_h2_5) + (rMatA_6_2 * rMPC_Lambda_h2_6) + (rMatA_7_2 * rMPC_Lambda_h2_7) + (rMatA_8_2 * rMPC_Lambda_h2_8));
rMPC_Lambda_h1_3 := (2.0 * rMPC_Q_3 * (rMPC_X_h1_3 - rStateX_Ref_3)) + ((rMatA_1_3 * rMPC_Lambda_h2_1) + (rMatA_2_3 * rMPC_Lambda_h2_2) + (rMatA_3_3 * rMPC_Lambda_h2_3) + (rMatA_4_3 * rMPC_Lambda_h2_4) + (rMatA_5_3 * rMPC_Lambda_h2_5) + (rMatA_6_3 * rMPC_Lambda_h2_6) + (rMatA_7_3 * rMPC_Lambda_h2_7) + (rMatA_8_3 * rMPC_Lambda_h2_8));
rMPC_Lambda_h1_4 := (2.0 * rMPC_Q_4 * (rMPC_X_h1_4 - rStateX_Ref_4)) + ((rMatA_1_4 * rMPC_Lambda_h2_1) + (rMatA_2_4 * rMPC_Lambda_h2_2) + (rMatA_3_4 * rMPC_Lambda_h2_3) + (rMatA_4_4 * rMPC_Lambda_h2_4) + (rMatA_5_4 * rMPC_Lambda_h2_5) + (rMatA_6_4 * rMPC_Lambda_h2_6) + (rMatA_7_4 * rMPC_Lambda_h2_7) + (rMatA_8_4 * rMPC_Lambda_h2_8));
rMPC_Lambda_h1_5 := (2.0 * rMPC_Q_5 * (rMPC_X_h1_5 - rStateX_Ref_5)) + ((rMatA_1_5 * rMPC_Lambda_h2_1) + (rMatA_2_5 * rMPC_Lambda_h2_2) + (rMatA_3_5 * rMPC_Lambda_h2_3) + (rMatA_4_5 * rMPC_Lambda_h2_4) + (rMatA_5_5 * rMPC_Lambda_h2_5) + (rMatA_6_5 * rMPC_Lambda_h2_6) + (rMatA_7_5 * rMPC_Lambda_h2_7) + (rMatA_8_5 * rMPC_Lambda_h2_8));
rMPC_Lambda_h1_6 := (2.0 * rMPC_Q_6 * (rMPC_X_h1_6 - rStateX_Ref_6)) + ((rMatA_1_6 * rMPC_Lambda_h2_1) + (rMatA_2_6 * rMPC_Lambda_h2_2) + (rMatA_3_6 * rMPC_Lambda_h2_3) + (rMatA_4_6 * rMPC_Lambda_h2_4) + (rMatA_5_6 * rMPC_Lambda_h2_5) + (rMatA_6_6 * rMPC_Lambda_h2_6) + (rMatA_7_6 * rMPC_Lambda_h2_7) + (rMatA_8_6 * rMPC_Lambda_h2_8));
rMPC_Lambda_h1_7 := (2.0 * rMPC_Q_7 * (rMPC_X_h1_7 - rStateX_Ref_7)) + ((rMatA_1_7 * rMPC_Lambda_h2_1) + (rMatA_2_7 * rMPC_Lambda_h2_2) + (rMatA_3_7 * rMPC_Lambda_h2_3) + (rMatA_4_7 * rMPC_Lambda_h2_4) + (rMatA_5_7 * rMPC_Lambda_h2_5) + (rMatA_6_7 * rMPC_Lambda_h2_6) + (rMatA_7_7 * rMPC_Lambda_h2_7) + (rMatA_8_7 * rMPC_Lambda_h2_8));
rMPC_Lambda_h1_8 := (2.0 * rMPC_Q_8 * (rMPC_X_h1_8 - rStateX_Ref_8)) + ((rMatA_1_8 * rMPC_Lambda_h2_1) + (rMatA_2_8 * rMPC_Lambda_h2_2) + (rMatA_3_8 * rMPC_Lambda_h2_3) + (rMatA_4_8 * rMPC_Lambda_h2_4) + (rMatA_5_8 * rMPC_Lambda_h2_5) + (rMatA_6_8 * rMPC_Lambda_h2_6) + (rMatA_7_8 * rMPC_Lambda_h2_7) + (rMatA_8_8 * rMPC_Lambda_h2_8));
IF (rMPC_X_h1_1 > rRecipeMaxDifferentialPressMbar) THEN
    rMPC_Lambda_h1_1 := rMPC_Lambda_h1_1 + 2.0 * rMPC_BarrierWeight_Rho * (rMPC_X_h1_1 - rRecipeMaxDifferentialPressMbar);
END_IF;
(* Adjoint stage h=0 *)
rMPC_Lambda_h0_1 := (2.0 * rMPC_Q_1 * (rMPC_X_h0_1 - rStateX_Ref_1)) + ((rMatA_1_1 * rMPC_Lambda_h1_1) + (rMatA_2_1 * rMPC_Lambda_h1_2) + (rMatA_3_1 * rMPC_Lambda_h1_3) + (rMatA_4_1 * rMPC_Lambda_h1_4) + (rMatA_5_1 * rMPC_Lambda_h1_5) + (rMatA_6_1 * rMPC_Lambda_h1_6) + (rMatA_7_1 * rMPC_Lambda_h1_7) + (rMatA_8_1 * rMPC_Lambda_h1_8));
rMPC_Lambda_h0_2 := (2.0 * rMPC_Q_2 * (rMPC_X_h0_2 - rStateX_Ref_2)) + ((rMatA_1_2 * rMPC_Lambda_h1_1) + (rMatA_2_2 * rMPC_Lambda_h1_2) + (rMatA_3_2 * rMPC_Lambda_h1_3) + (rMatA_4_2 * rMPC_Lambda_h1_4) + (rMatA_5_2 * rMPC_Lambda_h1_5) + (rMatA_6_2 * rMPC_Lambda_h1_6) + (rMatA_7_2 * rMPC_Lambda_h1_7) + (rMatA_8_2 * rMPC_Lambda_h1_8));
rMPC_Lambda_h0_3 := (2.0 * rMPC_Q_3 * (rMPC_X_h0_3 - rStateX_Ref_3)) + ((rMatA_1_3 * rMPC_Lambda_h1_1) + (rMatA_2_3 * rMPC_Lambda_h1_2) + (rMatA_3_3 * rMPC_Lambda_h1_3) + (rMatA_4_3 * rMPC_Lambda_h1_4) + (rMatA_5_3 * rMPC_Lambda_h1_5) + (rMatA_6_3 * rMPC_Lambda_h1_6) + (rMatA_7_3 * rMPC_Lambda_h1_7) + (rMatA_8_3 * rMPC_Lambda_h1_8));
rMPC_Lambda_h0_4 := (2.0 * rMPC_Q_4 * (rMPC_X_h0_4 - rStateX_Ref_4)) + ((rMatA_1_4 * rMPC_Lambda_h1_1) + (rMatA_2_4 * rMPC_Lambda_h1_2) + (rMatA_3_4 * rMPC_Lambda_h1_3) + (rMatA_4_4 * rMPC_Lambda_h1_4) + (rMatA_5_4 * rMPC_Lambda_h1_5) + (rMatA_6_4 * rMPC_Lambda_h1_6) + (rMatA_7_4 * rMPC_Lambda_h1_7) + (rMatA_8_4 * rMPC_Lambda_h1_8));
rMPC_Lambda_h0_5 := (2.0 * rMPC_Q_5 * (rMPC_X_h0_5 - rStateX_Ref_5)) + ((rMatA_1_5 * rMPC_Lambda_h1_1) + (rMatA_2_5 * rMPC_Lambda_h1_2) + (rMatA_3_5 * rMPC_Lambda_h1_3) + (rMatA_4_5 * rMPC_Lambda_h1_4) + (rMatA_5_5 * rMPC_Lambda_h1_5) + (rMatA_6_5 * rMPC_Lambda_h1_6) + (rMatA_7_5 * rMPC_Lambda_h1_7) + (rMatA_8_5 * rMPC_Lambda_h1_8));
rMPC_Lambda_h0_6 := (2.0 * rMPC_Q_6 * (rMPC_X_h0_6 - rStateX_Ref_6)) + ((rMatA_1_6 * rMPC_Lambda_h1_1) + (rMatA_2_6 * rMPC_Lambda_h1_2) + (rMatA_3_6 * rMPC_Lambda_h1_3) + (rMatA_4_6 * rMPC_Lambda_h1_4) + (rMatA_5_6 * rMPC_Lambda_h1_5) + (rMatA_6_6 * rMPC_Lambda_h1_6) + (rMatA_7_6 * rMPC_Lambda_h1_7) + (rMatA_8_6 * rMPC_Lambda_h1_8));
rMPC_Lambda_h0_7 := (2.0 * rMPC_Q_7 * (rMPC_X_h0_7 - rStateX_Ref_7)) + ((rMatA_1_7 * rMPC_Lambda_h1_1) + (rMatA_2_7 * rMPC_Lambda_h1_2) + (rMatA_3_7 * rMPC_Lambda_h1_3) + (rMatA_4_7 * rMPC_Lambda_h1_4) + (rMatA_5_7 * rMPC_Lambda_h1_5) + (rMatA_6_7 * rMPC_Lambda_h1_6) + (rMatA_7_7 * rMPC_Lambda_h1_7) + (rMatA_8_7 * rMPC_Lambda_h1_8));
rMPC_Lambda_h0_8 := (2.0 * rMPC_Q_8 * (rMPC_X_h0_8 - rStateX_Ref_8)) + ((rMatA_1_8 * rMPC_Lambda_h1_1) + (rMatA_2_8 * rMPC_Lambda_h1_2) + (rMatA_3_8 * rMPC_Lambda_h1_3) + (rMatA_4_8 * rMPC_Lambda_h1_4) + (rMatA_5_8 * rMPC_Lambda_h1_5) + (rMatA_6_8 * rMPC_Lambda_h1_6) + (rMatA_7_8 * rMPC_Lambda_h1_7) + (rMatA_8_8 * rMPC_Lambda_h1_8));

(* 1D: Control Gradient Calculation & Projected Gradient Box Step *)
rMPC_Grad_h0_1 := (2.0 * rMPC_R_1 * (rMPC_U_h0_1 - rInputU_Ref_1)) + ((rMatB_1_1 * rMPC_Lambda_h1_1) + (rMatB_2_1 * rMPC_Lambda_h1_2) + (rMatB_3_1 * rMPC_Lambda_h1_3) + (rMatB_4_1 * rMPC_Lambda_h1_4) + (rMatB_5_1 * rMPC_Lambda_h1_5) + (rMatB_6_1 * rMPC_Lambda_h1_6) + (rMatB_7_1 * rMPC_Lambda_h1_7) + (rMatB_8_1 * rMPC_Lambda_h1_8));
rMPC_U_h0_1 := MIN(100.0, MAX(0.0, rMPC_U_h0_1 - (rMPC_StepSize_Alpha * rMPC_Grad_h0_1)));
rMPC_Grad_h0_2 := (2.0 * rMPC_R_2 * (rMPC_U_h0_2 - rInputU_Ref_2)) + ((rMatB_1_2 * rMPC_Lambda_h1_1) + (rMatB_2_2 * rMPC_Lambda_h1_2) + (rMatB_3_2 * rMPC_Lambda_h1_3) + (rMatB_4_2 * rMPC_Lambda_h1_4) + (rMatB_5_2 * rMPC_Lambda_h1_5) + (rMatB_6_2 * rMPC_Lambda_h1_6) + (rMatB_7_2 * rMPC_Lambda_h1_7) + (rMatB_8_2 * rMPC_Lambda_h1_8));
rMPC_U_h0_2 := MIN(100.0, MAX(0.0, rMPC_U_h0_2 - (rMPC_StepSize_Alpha * rMPC_Grad_h0_2)));
rMPC_Grad_h0_3 := (2.0 * rMPC_R_3 * (rMPC_U_h0_3 - rInputU_Ref_3)) + ((rMatB_1_3 * rMPC_Lambda_h1_1) + (rMatB_2_3 * rMPC_Lambda_h1_2) + (rMatB_3_3 * rMPC_Lambda_h1_3) + (rMatB_4_3 * rMPC_Lambda_h1_4) + (rMatB_5_3 * rMPC_Lambda_h1_5) + (rMatB_6_3 * rMPC_Lambda_h1_6) + (rMatB_7_3 * rMPC_Lambda_h1_7) + (rMatB_8_3 * rMPC_Lambda_h1_8));
rMPC_U_h0_3 := MIN(15.0, MAX(-15.0, rMPC_U_h0_3 - (rMPC_StepSize_Alpha * rMPC_Grad_h0_3)));
rMPC_Grad_h0_4 := (2.0 * rMPC_R_4 * (rMPC_U_h0_4 - rInputU_Ref_4)) + ((rMatB_1_4 * rMPC_Lambda_h1_1) + (rMatB_2_4 * rMPC_Lambda_h1_2) + (rMatB_3_4 * rMPC_Lambda_h1_3) + (rMatB_4_4 * rMPC_Lambda_h1_4) + (rMatB_5_4 * rMPC_Lambda_h1_5) + (rMatB_6_4 * rMPC_Lambda_h1_6) + (rMatB_7_4 * rMPC_Lambda_h1_7) + (rMatB_8_4 * rMPC_Lambda_h1_8));
rMPC_U_h0_4 := MIN(4.5, MAX(-1.0, rMPC_U_h0_4 - (rMPC_StepSize_Alpha * rMPC_Grad_h0_4)));
rMPC_Grad_h0_5 := (2.0 * rMPC_R_5 * (rMPC_U_h0_5 - rInputU_Ref_5)) + ((rMatB_1_5 * rMPC_Lambda_h1_1) + (rMatB_2_5 * rMPC_Lambda_h1_2) + (rMatB_3_5 * rMPC_Lambda_h1_3) + (rMatB_4_5 * rMPC_Lambda_h1_4) + (rMatB_5_5 * rMPC_Lambda_h1_5) + (rMatB_6_5 * rMPC_Lambda_h1_6) + (rMatB_7_5 * rMPC_Lambda_h1_7) + (rMatB_8_5 * rMPC_Lambda_h1_8));
rMPC_U_h0_5 := MIN(1.0, MAX(0.0, rMPC_U_h0_5 - (rMPC_StepSize_Alpha * rMPC_Grad_h0_5)));
rMPC_Grad_h0_6 := (2.0 * rMPC_R_6 * (rMPC_U_h0_6 - rInputU_Ref_6)) + ((rMatB_1_6 * rMPC_Lambda_h1_1) + (rMatB_2_6 * rMPC_Lambda_h1_2) + (rMatB_3_6 * rMPC_Lambda_h1_3) + (rMatB_4_6 * rMPC_Lambda_h1_4) + (rMatB_5_6 * rMPC_Lambda_h1_5) + (rMatB_6_6 * rMPC_Lambda_h1_6) + (rMatB_7_6 * rMPC_Lambda_h1_7) + (rMatB_8_6 * rMPC_Lambda_h1_8));
rMPC_U_h0_6 := MIN(100.0, MAX(0.0, rMPC_U_h0_6 - (rMPC_StepSize_Alpha * rMPC_Grad_h0_6)));
rMPC_Grad_h0_7 := (2.0 * rMPC_R_7 * (rMPC_U_h0_7 - rInputU_Ref_7)) + ((rMatB_1_7 * rMPC_Lambda_h1_1) + (rMatB_2_7 * rMPC_Lambda_h1_2) + (rMatB_3_7 * rMPC_Lambda_h1_3) + (rMatB_4_7 * rMPC_Lambda_h1_4) + (rMatB_5_7 * rMPC_Lambda_h1_5) + (rMatB_6_7 * rMPC_Lambda_h1_6) + (rMatB_7_7 * rMPC_Lambda_h1_7) + (rMatB_8_7 * rMPC_Lambda_h1_8));
rMPC_U_h0_7 := MIN(100.0, MAX(0.0, rMPC_U_h0_7 - (rMPC_StepSize_Alpha * rMPC_Grad_h0_7)));
rMPC_Grad_h0_8 := (2.0 * rMPC_R_8 * (rMPC_U_h0_8 - rInputU_Ref_8)) + ((rMatB_1_8 * rMPC_Lambda_h1_1) + (rMatB_2_8 * rMPC_Lambda_h1_2) + (rMatB_3_8 * rMPC_Lambda_h1_3) + (rMatB_4_8 * rMPC_Lambda_h1_4) + (rMatB_5_8 * rMPC_Lambda_h1_5) + (rMatB_6_8 * rMPC_Lambda_h1_6) + (rMatB_7_8 * rMPC_Lambda_h1_7) + (rMatB_8_8 * rMPC_Lambda_h1_8));
rMPC_U_h0_8 := MIN(100.0, MAX(0.0, rMPC_U_h0_8 - (rMPC_StepSize_Alpha * rMPC_Grad_h0_8)));
rMPC_Grad_h1_1 := (2.0 * rMPC_R_1 * (rMPC_U_h1_1 - rInputU_Ref_1)) + ((rMatB_1_1 * rMPC_Lambda_h2_1) + (rMatB_2_1 * rMPC_Lambda_h2_2) + (rMatB_3_1 * rMPC_Lambda_h2_3) + (rMatB_4_1 * rMPC_Lambda_h2_4) + (rMatB_5_1 * rMPC_Lambda_h2_5) + (rMatB_6_1 * rMPC_Lambda_h2_6) + (rMatB_7_1 * rMPC_Lambda_h2_7) + (rMatB_8_1 * rMPC_Lambda_h2_8));
rMPC_U_h1_1 := MIN(100.0, MAX(0.0, rMPC_U_h1_1 - (rMPC_StepSize_Alpha * rMPC_Grad_h1_1)));
rMPC_Grad_h1_2 := (2.0 * rMPC_R_2 * (rMPC_U_h1_2 - rInputU_Ref_2)) + ((rMatB_1_2 * rMPC_Lambda_h2_1) + (rMatB_2_2 * rMPC_Lambda_h2_2) + (rMatB_3_2 * rMPC_Lambda_h2_3) + (rMatB_4_2 * rMPC_Lambda_h2_4) + (rMatB_5_2 * rMPC_Lambda_h2_5) + (rMatB_6_2 * rMPC_Lambda_h2_6) + (rMatB_7_2 * rMPC_Lambda_h2_7) + (rMatB_8_2 * rMPC_Lambda_h2_8));
rMPC_U_h1_2 := MIN(100.0, MAX(0.0, rMPC_U_h1_2 - (rMPC_StepSize_Alpha * rMPC_Grad_h1_2)));
rMPC_Grad_h1_3 := (2.0 * rMPC_R_3 * (rMPC_U_h1_3 - rInputU_Ref_3)) + ((rMatB_1_3 * rMPC_Lambda_h2_1) + (rMatB_2_3 * rMPC_Lambda_h2_2) + (rMatB_3_3 * rMPC_Lambda_h2_3) + (rMatB_4_3 * rMPC_Lambda_h2_4) + (rMatB_5_3 * rMPC_Lambda_h2_5) + (rMatB_6_3 * rMPC_Lambda_h2_6) + (rMatB_7_3 * rMPC_Lambda_h2_7) + (rMatB_8_3 * rMPC_Lambda_h2_8));
rMPC_U_h1_3 := MIN(15.0, MAX(-15.0, rMPC_U_h1_3 - (rMPC_StepSize_Alpha * rMPC_Grad_h1_3)));
rMPC_Grad_h1_4 := (2.0 * rMPC_R_4 * (rMPC_U_h1_4 - rInputU_Ref_4)) + ((rMatB_1_4 * rMPC_Lambda_h2_1) + (rMatB_2_4 * rMPC_Lambda_h2_2) + (rMatB_3_4 * rMPC_Lambda_h2_3) + (rMatB_4_4 * rMPC_Lambda_h2_4) + (rMatB_5_4 * rMPC_Lambda_h2_5) + (rMatB_6_4 * rMPC_Lambda_h2_6) + (rMatB_7_4 * rMPC_Lambda_h2_7) + (rMatB_8_4 * rMPC_Lambda_h2_8));
rMPC_U_h1_4 := MIN(4.5, MAX(-1.0, rMPC_U_h1_4 - (rMPC_StepSize_Alpha * rMPC_Grad_h1_4)));
rMPC_Grad_h1_5 := (2.0 * rMPC_R_5 * (rMPC_U_h1_5 - rInputU_Ref_5)) + ((rMatB_1_5 * rMPC_Lambda_h2_1) + (rMatB_2_5 * rMPC_Lambda_h2_2) + (rMatB_3_5 * rMPC_Lambda_h2_3) + (rMatB_4_5 * rMPC_Lambda_h2_4) + (rMatB_5_5 * rMPC_Lambda_h2_5) + (rMatB_6_5 * rMPC_Lambda_h2_6) + (rMatB_7_5 * rMPC_Lambda_h2_7) + (rMatB_8_5 * rMPC_Lambda_h2_8));
rMPC_U_h1_5 := MIN(1.0, MAX(0.0, rMPC_U_h1_5 - (rMPC_StepSize_Alpha * rMPC_Grad_h1_5)));
rMPC_Grad_h1_6 := (2.0 * rMPC_R_6 * (rMPC_U_h1_6 - rInputU_Ref_6)) + ((rMatB_1_6 * rMPC_Lambda_h2_1) + (rMatB_2_6 * rMPC_Lambda_h2_2) + (rMatB_3_6 * rMPC_Lambda_h2_3) + (rMatB_4_6 * rMPC_Lambda_h2_4) + (rMatB_5_6 * rMPC_Lambda_h2_5) + (rMatB_6_6 * rMPC_Lambda_h2_6) + (rMatB_7_6 * rMPC_Lambda_h2_7) + (rMatB_8_6 * rMPC_Lambda_h2_8));
rMPC_U_h1_6 := MIN(100.0, MAX(0.0, rMPC_U_h1_6 - (rMPC_StepSize_Alpha * rMPC_Grad_h1_6)));
rMPC_Grad_h1_7 := (2.0 * rMPC_R_7 * (rMPC_U_h1_7 - rInputU_Ref_7)) + ((rMatB_1_7 * rMPC_Lambda_h2_1) + (rMatB_2_7 * rMPC_Lambda_h2_2) + (rMatB_3_7 * rMPC_Lambda_h2_3) + (rMatB_4_7 * rMPC_Lambda_h2_4) + (rMatB_5_7 * rMPC_Lambda_h2_5) + (rMatB_6_7 * rMPC_Lambda_h2_6) + (rMatB_7_7 * rMPC_Lambda_h2_7) + (rMatB_8_7 * rMPC_Lambda_h2_8));
rMPC_U_h1_7 := MIN(100.0, MAX(0.0, rMPC_U_h1_7 - (rMPC_StepSize_Alpha * rMPC_Grad_h1_7)));
rMPC_Grad_h1_8 := (2.0 * rMPC_R_8 * (rMPC_U_h1_8 - rInputU_Ref_8)) + ((rMatB_1_8 * rMPC_Lambda_h2_1) + (rMatB_2_8 * rMPC_Lambda_h2_2) + (rMatB_3_8 * rMPC_Lambda_h2_3) + (rMatB_4_8 * rMPC_Lambda_h2_4) + (rMatB_5_8 * rMPC_Lambda_h2_5) + (rMatB_6_8 * rMPC_Lambda_h2_6) + (rMatB_7_8 * rMPC_Lambda_h2_7) + (rMatB_8_8 * rMPC_Lambda_h2_8));
rMPC_U_h1_8 := MIN(100.0, MAX(0.0, rMPC_U_h1_8 - (rMPC_StepSize_Alpha * rMPC_Grad_h1_8)));
rMPC_Grad_h2_1 := (2.0 * rMPC_R_1 * (rMPC_U_h2_1 - rInputU_Ref_1)) + ((rMatB_1_1 * rMPC_Lambda_h3_1) + (rMatB_2_1 * rMPC_Lambda_h3_2) + (rMatB_3_1 * rMPC_Lambda_h3_3) + (rMatB_4_1 * rMPC_Lambda_h3_4) + (rMatB_5_1 * rMPC_Lambda_h3_5) + (rMatB_6_1 * rMPC_Lambda_h3_6) + (rMatB_7_1 * rMPC_Lambda_h3_7) + (rMatB_8_1 * rMPC_Lambda_h3_8));
rMPC_U_h2_1 := MIN(100.0, MAX(0.0, rMPC_U_h2_1 - (rMPC_StepSize_Alpha * rMPC_Grad_h2_1)));
rMPC_Grad_h2_2 := (2.0 * rMPC_R_2 * (rMPC_U_h2_2 - rInputU_Ref_2)) + ((rMatB_1_2 * rMPC_Lambda_h3_1) + (rMatB_2_2 * rMPC_Lambda_h3_2) + (rMatB_3_2 * rMPC_Lambda_h3_3) + (rMatB_4_2 * rMPC_Lambda_h3_4) + (rMatB_5_2 * rMPC_Lambda_h3_5) + (rMatB_6_2 * rMPC_Lambda_h3_6) + (rMatB_7_2 * rMPC_Lambda_h3_7) + (rMatB_8_2 * rMPC_Lambda_h3_8));
rMPC_U_h2_2 := MIN(100.0, MAX(0.0, rMPC_U_h2_2 - (rMPC_StepSize_Alpha * rMPC_Grad_h2_2)));
rMPC_Grad_h2_3 := (2.0 * rMPC_R_3 * (rMPC_U_h2_3 - rInputU_Ref_3)) + ((rMatB_1_3 * rMPC_Lambda_h3_1) + (rMatB_2_3 * rMPC_Lambda_h3_2) + (rMatB_3_3 * rMPC_Lambda_h3_3) + (rMatB_4_3 * rMPC_Lambda_h3_4) + (rMatB_5_3 * rMPC_Lambda_h3_5) + (rMatB_6_3 * rMPC_Lambda_h3_6) + (rMatB_7_3 * rMPC_Lambda_h3_7) + (rMatB_8_3 * rMPC_Lambda_h3_8));
rMPC_U_h2_3 := MIN(15.0, MAX(-15.0, rMPC_U_h2_3 - (rMPC_StepSize_Alpha * rMPC_Grad_h2_3)));
rMPC_Grad_h2_4 := (2.0 * rMPC_R_4 * (rMPC_U_h2_4 - rInputU_Ref_4)) + ((rMatB_1_4 * rMPC_Lambda_h3_1) + (rMatB_2_4 * rMPC_Lambda_h3_2) + (rMatB_3_4 * rMPC_Lambda_h3_3) + (rMatB_4_4 * rMPC_Lambda_h3_4) + (rMatB_5_4 * rMPC_Lambda_h3_5) + (rMatB_6_4 * rMPC_Lambda_h3_6) + (rMatB_7_4 * rMPC_Lambda_h3_7) + (rMatB_8_4 * rMPC_Lambda_h3_8));
rMPC_U_h2_4 := MIN(4.5, MAX(-1.0, rMPC_U_h2_4 - (rMPC_StepSize_Alpha * rMPC_Grad_h2_4)));
rMPC_Grad_h2_5 := (2.0 * rMPC_R_5 * (rMPC_U_h2_5 - rInputU_Ref_5)) + ((rMatB_1_5 * rMPC_Lambda_h3_1) + (rMatB_2_5 * rMPC_Lambda_h3_2) + (rMatB_3_5 * rMPC_Lambda_h3_3) + (rMatB_4_5 * rMPC_Lambda_h3_4) + (rMatB_5_5 * rMPC_Lambda_h3_5) + (rMatB_6_5 * rMPC_Lambda_h3_6) + (rMatB_7_5 * rMPC_Lambda_h3_7) + (rMatB_8_5 * rMPC_Lambda_h3_8));
rMPC_U_h2_5 := MIN(1.0, MAX(0.0, rMPC_U_h2_5 - (rMPC_StepSize_Alpha * rMPC_Grad_h2_5)));
rMPC_Grad_h2_6 := (2.0 * rMPC_R_6 * (rMPC_U_h2_6 - rInputU_Ref_6)) + ((rMatB_1_6 * rMPC_Lambda_h3_1) + (rMatB_2_6 * rMPC_Lambda_h3_2) + (rMatB_3_6 * rMPC_Lambda_h3_3) + (rMatB_4_6 * rMPC_Lambda_h3_4) + (rMatB_5_6 * rMPC_Lambda_h3_5) + (rMatB_6_6 * rMPC_Lambda_h3_6) + (rMatB_7_6 * rMPC_Lambda_h3_7) + (rMatB_8_6 * rMPC_Lambda_h3_8));
rMPC_U_h2_6 := MIN(100.0, MAX(0.0, rMPC_U_h2_6 - (rMPC_StepSize_Alpha * rMPC_Grad_h2_6)));
rMPC_Grad_h2_7 := (2.0 * rMPC_R_7 * (rMPC_U_h2_7 - rInputU_Ref_7)) + ((rMatB_1_7 * rMPC_Lambda_h3_1) + (rMatB_2_7 * rMPC_Lambda_h3_2) + (rMatB_3_7 * rMPC_Lambda_h3_3) + (rMatB_4_7 * rMPC_Lambda_h3_4) + (rMatB_5_7 * rMPC_Lambda_h3_5) + (rMatB_6_7 * rMPC_Lambda_h3_6) + (rMatB_7_7 * rMPC_Lambda_h3_7) + (rMatB_8_7 * rMPC_Lambda_h3_8));
rMPC_U_h2_7 := MIN(100.0, MAX(0.0, rMPC_U_h2_7 - (rMPC_StepSize_Alpha * rMPC_Grad_h2_7)));
rMPC_Grad_h2_8 := (2.0 * rMPC_R_8 * (rMPC_U_h2_8 - rInputU_Ref_8)) + ((rMatB_1_8 * rMPC_Lambda_h3_1) + (rMatB_2_8 * rMPC_Lambda_h3_2) + (rMatB_3_8 * rMPC_Lambda_h3_3) + (rMatB_4_8 * rMPC_Lambda_h3_4) + (rMatB_5_8 * rMPC_Lambda_h3_5) + (rMatB_6_8 * rMPC_Lambda_h3_6) + (rMatB_7_8 * rMPC_Lambda_h3_7) + (rMatB_8_8 * rMPC_Lambda_h3_8));
rMPC_U_h2_8 := MIN(100.0, MAX(0.0, rMPC_U_h2_8 - (rMPC_StepSize_Alpha * rMPC_Grad_h2_8)));
rMPC_Grad_h3_1 := (2.0 * rMPC_R_1 * (rMPC_U_h3_1 - rInputU_Ref_1)) + ((rMatB_1_1 * rMPC_Lambda_h4_1) + (rMatB_2_1 * rMPC_Lambda_h4_2) + (rMatB_3_1 * rMPC_Lambda_h4_3) + (rMatB_4_1 * rMPC_Lambda_h4_4) + (rMatB_5_1 * rMPC_Lambda_h4_5) + (rMatB_6_1 * rMPC_Lambda_h4_6) + (rMatB_7_1 * rMPC_Lambda_h4_7) + (rMatB_8_1 * rMPC_Lambda_h4_8));
rMPC_U_h3_1 := MIN(100.0, MAX(0.0, rMPC_U_h3_1 - (rMPC_StepSize_Alpha * rMPC_Grad_h3_1)));
rMPC_Grad_h3_2 := (2.0 * rMPC_R_2 * (rMPC_U_h3_2 - rInputU_Ref_2)) + ((rMatB_1_2 * rMPC_Lambda_h4_1) + (rMatB_2_2 * rMPC_Lambda_h4_2) + (rMatB_3_2 * rMPC_Lambda_h4_3) + (rMatB_4_2 * rMPC_Lambda_h4_4) + (rMatB_5_2 * rMPC_Lambda_h4_5) + (rMatB_6_2 * rMPC_Lambda_h4_6) + (rMatB_7_2 * rMPC_Lambda_h4_7) + (rMatB_8_2 * rMPC_Lambda_h4_8));
rMPC_U_h3_2 := MIN(100.0, MAX(0.0, rMPC_U_h3_2 - (rMPC_StepSize_Alpha * rMPC_Grad_h3_2)));
rMPC_Grad_h3_3 := (2.0 * rMPC_R_3 * (rMPC_U_h3_3 - rInputU_Ref_3)) + ((rMatB_1_3 * rMPC_Lambda_h4_1) + (rMatB_2_3 * rMPC_Lambda_h4_2) + (rMatB_3_3 * rMPC_Lambda_h4_3) + (rMatB_4_3 * rMPC_Lambda_h4_4) + (rMatB_5_3 * rMPC_Lambda_h4_5) + (rMatB_6_3 * rMPC_Lambda_h4_6) + (rMatB_7_3 * rMPC_Lambda_h4_7) + (rMatB_8_3 * rMPC_Lambda_h4_8));
rMPC_U_h3_3 := MIN(15.0, MAX(-15.0, rMPC_U_h3_3 - (rMPC_StepSize_Alpha * rMPC_Grad_h3_3)));
rMPC_Grad_h3_4 := (2.0 * rMPC_R_4 * (rMPC_U_h3_4 - rInputU_Ref_4)) + ((rMatB_1_4 * rMPC_Lambda_h4_1) + (rMatB_2_4 * rMPC_Lambda_h4_2) + (rMatB_3_4 * rMPC_Lambda_h4_3) + (rMatB_4_4 * rMPC_Lambda_h4_4) + (rMatB_5_4 * rMPC_Lambda_h4_5) + (rMatB_6_4 * rMPC_Lambda_h4_6) + (rMatB_7_4 * rMPC_Lambda_h4_7) + (rMatB_8_4 * rMPC_Lambda_h4_8));
rMPC_U_h3_4 := MIN(4.5, MAX(-1.0, rMPC_U_h3_4 - (rMPC_StepSize_Alpha * rMPC_Grad_h3_4)));
rMPC_Grad_h3_5 := (2.0 * rMPC_R_5 * (rMPC_U_h3_5 - rInputU_Ref_5)) + ((rMatB_1_5 * rMPC_Lambda_h4_1) + (rMatB_2_5 * rMPC_Lambda_h4_2) + (rMatB_3_5 * rMPC_Lambda_h4_3) + (rMatB_4_5 * rMPC_Lambda_h4_4) + (rMatB_5_5 * rMPC_Lambda_h4_5) + (rMatB_6_5 * rMPC_Lambda_h4_6) + (rMatB_7_5 * rMPC_Lambda_h4_7) + (rMatB_8_5 * rMPC_Lambda_h4_8));
rMPC_U_h3_5 := MIN(1.0, MAX(0.0, rMPC_U_h3_5 - (rMPC_StepSize_Alpha * rMPC_Grad_h3_5)));
rMPC_Grad_h3_6 := (2.0 * rMPC_R_6 * (rMPC_U_h3_6 - rInputU_Ref_6)) + ((rMatB_1_6 * rMPC_Lambda_h4_1) + (rMatB_2_6 * rMPC_Lambda_h4_2) + (rMatB_3_6 * rMPC_Lambda_h4_3) + (rMatB_4_6 * rMPC_Lambda_h4_4) + (rMatB_5_6 * rMPC_Lambda_h4_5) + (rMatB_6_6 * rMPC_Lambda_h4_6) + (rMatB_7_6 * rMPC_Lambda_h4_7) + (rMatB_8_6 * rMPC_Lambda_h4_8));
rMPC_U_h3_6 := MIN(100.0, MAX(0.0, rMPC_U_h3_6 - (rMPC_StepSize_Alpha * rMPC_Grad_h3_6)));
rMPC_Grad_h3_7 := (2.0 * rMPC_R_7 * (rMPC_U_h3_7 - rInputU_Ref_7)) + ((rMatB_1_7 * rMPC_Lambda_h4_1) + (rMatB_2_7 * rMPC_Lambda_h4_2) + (rMatB_3_7 * rMPC_Lambda_h4_3) + (rMatB_4_7 * rMPC_Lambda_h4_4) + (rMatB_5_7 * rMPC_Lambda_h4_5) + (rMatB_6_7 * rMPC_Lambda_h4_6) + (rMatB_7_7 * rMPC_Lambda_h4_7) + (rMatB_8_7 * rMPC_Lambda_h4_8));
rMPC_U_h3_7 := MIN(100.0, MAX(0.0, rMPC_U_h3_7 - (rMPC_StepSize_Alpha * rMPC_Grad_h3_7)));
rMPC_Grad_h3_8 := (2.0 * rMPC_R_8 * (rMPC_U_h3_8 - rInputU_Ref_8)) + ((rMatB_1_8 * rMPC_Lambda_h4_1) + (rMatB_2_8 * rMPC_Lambda_h4_2) + (rMatB_3_8 * rMPC_Lambda_h4_3) + (rMatB_4_8 * rMPC_Lambda_h4_4) + (rMatB_5_8 * rMPC_Lambda_h4_5) + (rMatB_6_8 * rMPC_Lambda_h4_6) + (rMatB_7_8 * rMPC_Lambda_h4_7) + (rMatB_8_8 * rMPC_Lambda_h4_8));
rMPC_U_h3_8 := MIN(100.0, MAX(0.0, rMPC_U_h3_8 - (rMPC_StepSize_Alpha * rMPC_Grad_h3_8)));
rMPC_Grad_h4_1 := (2.0 * rMPC_R_1 * (rMPC_U_h4_1 - rInputU_Ref_1)) + ((rMatB_1_1 * rMPC_Lambda_h5_1) + (rMatB_2_1 * rMPC_Lambda_h5_2) + (rMatB_3_1 * rMPC_Lambda_h5_3) + (rMatB_4_1 * rMPC_Lambda_h5_4) + (rMatB_5_1 * rMPC_Lambda_h5_5) + (rMatB_6_1 * rMPC_Lambda_h5_6) + (rMatB_7_1 * rMPC_Lambda_h5_7) + (rMatB_8_1 * rMPC_Lambda_h5_8));
rMPC_U_h4_1 := MIN(100.0, MAX(0.0, rMPC_U_h4_1 - (rMPC_StepSize_Alpha * rMPC_Grad_h4_1)));
rMPC_Grad_h4_2 := (2.0 * rMPC_R_2 * (rMPC_U_h4_2 - rInputU_Ref_2)) + ((rMatB_1_2 * rMPC_Lambda_h5_1) + (rMatB_2_2 * rMPC_Lambda_h5_2) + (rMatB_3_2 * rMPC_Lambda_h5_3) + (rMatB_4_2 * rMPC_Lambda_h5_4) + (rMatB_5_2 * rMPC_Lambda_h5_5) + (rMatB_6_2 * rMPC_Lambda_h5_6) + (rMatB_7_2 * rMPC_Lambda_h5_7) + (rMatB_8_2 * rMPC_Lambda_h5_8));
rMPC_U_h4_2 := MIN(100.0, MAX(0.0, rMPC_U_h4_2 - (rMPC_StepSize_Alpha * rMPC_Grad_h4_2)));
rMPC_Grad_h4_3 := (2.0 * rMPC_R_3 * (rMPC_U_h4_3 - rInputU_Ref_3)) + ((rMatB_1_3 * rMPC_Lambda_h5_1) + (rMatB_2_3 * rMPC_Lambda_h5_2) + (rMatB_3_3 * rMPC_Lambda_h5_3) + (rMatB_4_3 * rMPC_Lambda_h5_4) + (rMatB_5_3 * rMPC_Lambda_h5_5) + (rMatB_6_3 * rMPC_Lambda_h5_6) + (rMatB_7_3 * rMPC_Lambda_h5_7) + (rMatB_8_3 * rMPC_Lambda_h5_8));
rMPC_U_h4_3 := MIN(15.0, MAX(-15.0, rMPC_U_h4_3 - (rMPC_StepSize_Alpha * rMPC_Grad_h4_3)));
rMPC_Grad_h4_4 := (2.0 * rMPC_R_4 * (rMPC_U_h4_4 - rInputU_Ref_4)) + ((rMatB_1_4 * rMPC_Lambda_h5_1) + (rMatB_2_4 * rMPC_Lambda_h5_2) + (rMatB_3_4 * rMPC_Lambda_h5_3) + (rMatB_4_4 * rMPC_Lambda_h5_4) + (rMatB_5_4 * rMPC_Lambda_h5_5) + (rMatB_6_4 * rMPC_Lambda_h5_6) + (rMatB_7_4 * rMPC_Lambda_h5_7) + (rMatB_8_4 * rMPC_Lambda_h5_8));
rMPC_U_h4_4 := MIN(4.5, MAX(-1.0, rMPC_U_h4_4 - (rMPC_StepSize_Alpha * rMPC_Grad_h4_4)));
rMPC_Grad_h4_5 := (2.0 * rMPC_R_5 * (rMPC_U_h4_5 - rInputU_Ref_5)) + ((rMatB_1_5 * rMPC_Lambda_h5_1) + (rMatB_2_5 * rMPC_Lambda_h5_2) + (rMatB_3_5 * rMPC_Lambda_h5_3) + (rMatB_4_5 * rMPC_Lambda_h5_4) + (rMatB_5_5 * rMPC_Lambda_h5_5) + (rMatB_6_5 * rMPC_Lambda_h5_6) + (rMatB_7_5 * rMPC_Lambda_h5_7) + (rMatB_8_5 * rMPC_Lambda_h5_8));
rMPC_U_h4_5 := MIN(1.0, MAX(0.0, rMPC_U_h4_5 - (rMPC_StepSize_Alpha * rMPC_Grad_h4_5)));
rMPC_Grad_h4_6 := (2.0 * rMPC_R_6 * (rMPC_U_h4_6 - rInputU_Ref_6)) + ((rMatB_1_6 * rMPC_Lambda_h5_1) + (rMatB_2_6 * rMPC_Lambda_h5_2) + (rMatB_3_6 * rMPC_Lambda_h5_3) + (rMatB_4_6 * rMPC_Lambda_h5_4) + (rMatB_5_6 * rMPC_Lambda_h5_5) + (rMatB_6_6 * rMPC_Lambda_h5_6) + (rMatB_7_6 * rMPC_Lambda_h5_7) + (rMatB_8_6 * rMPC_Lambda_h5_8));
rMPC_U_h4_6 := MIN(100.0, MAX(0.0, rMPC_U_h4_6 - (rMPC_StepSize_Alpha * rMPC_Grad_h4_6)));
rMPC_Grad_h4_7 := (2.0 * rMPC_R_7 * (rMPC_U_h4_7 - rInputU_Ref_7)) + ((rMatB_1_7 * rMPC_Lambda_h5_1) + (rMatB_2_7 * rMPC_Lambda_h5_2) + (rMatB_3_7 * rMPC_Lambda_h5_3) + (rMatB_4_7 * rMPC_Lambda_h5_4) + (rMatB_5_7 * rMPC_Lambda_h5_5) + (rMatB_6_7 * rMPC_Lambda_h5_6) + (rMatB_7_7 * rMPC_Lambda_h5_7) + (rMatB_8_7 * rMPC_Lambda_h5_8));
rMPC_U_h4_7 := MIN(100.0, MAX(0.0, rMPC_U_h4_7 - (rMPC_StepSize_Alpha * rMPC_Grad_h4_7)));
rMPC_Grad_h4_8 := (2.0 * rMPC_R_8 * (rMPC_U_h4_8 - rInputU_Ref_8)) + ((rMatB_1_8 * rMPC_Lambda_h5_1) + (rMatB_2_8 * rMPC_Lambda_h5_2) + (rMatB_3_8 * rMPC_Lambda_h5_3) + (rMatB_4_8 * rMPC_Lambda_h5_4) + (rMatB_5_8 * rMPC_Lambda_h5_5) + (rMatB_6_8 * rMPC_Lambda_h5_6) + (rMatB_7_8 * rMPC_Lambda_h5_7) + (rMatB_8_8 * rMPC_Lambda_h5_8));
rMPC_U_h4_8 := MIN(100.0, MAX(0.0, rMPC_U_h4_8 - (rMPC_StepSize_Alpha * rMPC_Grad_h4_8)));
rMPC_Grad_h5_1 := (2.0 * rMPC_R_1 * (rMPC_U_h5_1 - rInputU_Ref_1)) + ((rMatB_1_1 * rMPC_Lambda_h6_1) + (rMatB_2_1 * rMPC_Lambda_h6_2) + (rMatB_3_1 * rMPC_Lambda_h6_3) + (rMatB_4_1 * rMPC_Lambda_h6_4) + (rMatB_5_1 * rMPC_Lambda_h6_5) + (rMatB_6_1 * rMPC_Lambda_h6_6) + (rMatB_7_1 * rMPC_Lambda_h6_7) + (rMatB_8_1 * rMPC_Lambda_h6_8));
rMPC_U_h5_1 := MIN(100.0, MAX(0.0, rMPC_U_h5_1 - (rMPC_StepSize_Alpha * rMPC_Grad_h5_1)));
rMPC_Grad_h5_2 := (2.0 * rMPC_R_2 * (rMPC_U_h5_2 - rInputU_Ref_2)) + ((rMatB_1_2 * rMPC_Lambda_h6_1) + (rMatB_2_2 * rMPC_Lambda_h6_2) + (rMatB_3_2 * rMPC_Lambda_h6_3) + (rMatB_4_2 * rMPC_Lambda_h6_4) + (rMatB_5_2 * rMPC_Lambda_h6_5) + (rMatB_6_2 * rMPC_Lambda_h6_6) + (rMatB_7_2 * rMPC_Lambda_h6_7) + (rMatB_8_2 * rMPC_Lambda_h6_8));
rMPC_U_h5_2 := MIN(100.0, MAX(0.0, rMPC_U_h5_2 - (rMPC_StepSize_Alpha * rMPC_Grad_h5_2)));
rMPC_Grad_h5_3 := (2.0 * rMPC_R_3 * (rMPC_U_h5_3 - rInputU_Ref_3)) + ((rMatB_1_3 * rMPC_Lambda_h6_1) + (rMatB_2_3 * rMPC_Lambda_h6_2) + (rMatB_3_3 * rMPC_Lambda_h6_3) + (rMatB_4_3 * rMPC_Lambda_h6_4) + (rMatB_5_3 * rMPC_Lambda_h6_5) + (rMatB_6_3 * rMPC_Lambda_h6_6) + (rMatB_7_3 * rMPC_Lambda_h6_7) + (rMatB_8_3 * rMPC_Lambda_h6_8));
rMPC_U_h5_3 := MIN(15.0, MAX(-15.0, rMPC_U_h5_3 - (rMPC_StepSize_Alpha * rMPC_Grad_h5_3)));
rMPC_Grad_h5_4 := (2.0 * rMPC_R_4 * (rMPC_U_h5_4 - rInputU_Ref_4)) + ((rMatB_1_4 * rMPC_Lambda_h6_1) + (rMatB_2_4 * rMPC_Lambda_h6_2) + (rMatB_3_4 * rMPC_Lambda_h6_3) + (rMatB_4_4 * rMPC_Lambda_h6_4) + (rMatB_5_4 * rMPC_Lambda_h6_5) + (rMatB_6_4 * rMPC_Lambda_h6_6) + (rMatB_7_4 * rMPC_Lambda_h6_7) + (rMatB_8_4 * rMPC_Lambda_h6_8));
rMPC_U_h5_4 := MIN(4.5, MAX(-1.0, rMPC_U_h5_4 - (rMPC_StepSize_Alpha * rMPC_Grad_h5_4)));
rMPC_Grad_h5_5 := (2.0 * rMPC_R_5 * (rMPC_U_h5_5 - rInputU_Ref_5)) + ((rMatB_1_5 * rMPC_Lambda_h6_1) + (rMatB_2_5 * rMPC_Lambda_h6_2) + (rMatB_3_5 * rMPC_Lambda_h6_3) + (rMatB_4_5 * rMPC_Lambda_h6_4) + (rMatB_5_5 * rMPC_Lambda_h6_5) + (rMatB_6_5 * rMPC_Lambda_h6_6) + (rMatB_7_5 * rMPC_Lambda_h6_7) + (rMatB_8_5 * rMPC_Lambda_h6_8));
rMPC_U_h5_5 := MIN(1.0, MAX(0.0, rMPC_U_h5_5 - (rMPC_StepSize_Alpha * rMPC_Grad_h5_5)));
rMPC_Grad_h5_6 := (2.0 * rMPC_R_6 * (rMPC_U_h5_6 - rInputU_Ref_6)) + ((rMatB_1_6 * rMPC_Lambda_h6_1) + (rMatB_2_6 * rMPC_Lambda_h6_2) + (rMatB_3_6 * rMPC_Lambda_h6_3) + (rMatB_4_6 * rMPC_Lambda_h6_4) + (rMatB_5_6 * rMPC_Lambda_h6_5) + (rMatB_6_6 * rMPC_Lambda_h6_6) + (rMatB_7_6 * rMPC_Lambda_h6_7) + (rMatB_8_6 * rMPC_Lambda_h6_8));
rMPC_U_h5_6 := MIN(100.0, MAX(0.0, rMPC_U_h5_6 - (rMPC_StepSize_Alpha * rMPC_Grad_h5_6)));
rMPC_Grad_h5_7 := (2.0 * rMPC_R_7 * (rMPC_U_h5_7 - rInputU_Ref_7)) + ((rMatB_1_7 * rMPC_Lambda_h6_1) + (rMatB_2_7 * rMPC_Lambda_h6_2) + (rMatB_3_7 * rMPC_Lambda_h6_3) + (rMatB_4_7 * rMPC_Lambda_h6_4) + (rMatB_5_7 * rMPC_Lambda_h6_5) + (rMatB_6_7 * rMPC_Lambda_h6_6) + (rMatB_7_7 * rMPC_Lambda_h6_7) + (rMatB_8_7 * rMPC_Lambda_h6_8));
rMPC_U_h5_7 := MIN(100.0, MAX(0.0, rMPC_U_h5_7 - (rMPC_StepSize_Alpha * rMPC_Grad_h5_7)));
rMPC_Grad_h5_8 := (2.0 * rMPC_R_8 * (rMPC_U_h5_8 - rInputU_Ref_8)) + ((rMatB_1_8 * rMPC_Lambda_h6_1) + (rMatB_2_8 * rMPC_Lambda_h6_2) + (rMatB_3_8 * rMPC_Lambda_h6_3) + (rMatB_4_8 * rMPC_Lambda_h6_4) + (rMatB_5_8 * rMPC_Lambda_h6_5) + (rMatB_6_8 * rMPC_Lambda_h6_6) + (rMatB_7_8 * rMPC_Lambda_h6_7) + (rMatB_8_8 * rMPC_Lambda_h6_8));
rMPC_U_h5_8 := MIN(100.0, MAX(0.0, rMPC_U_h5_8 - (rMPC_StepSize_Alpha * rMPC_Grad_h5_8)));
rMPC_Grad_h6_1 := (2.0 * rMPC_R_1 * (rMPC_U_h6_1 - rInputU_Ref_1)) + ((rMatB_1_1 * rMPC_Lambda_h7_1) + (rMatB_2_1 * rMPC_Lambda_h7_2) + (rMatB_3_1 * rMPC_Lambda_h7_3) + (rMatB_4_1 * rMPC_Lambda_h7_4) + (rMatB_5_1 * rMPC_Lambda_h7_5) + (rMatB_6_1 * rMPC_Lambda_h7_6) + (rMatB_7_1 * rMPC_Lambda_h7_7) + (rMatB_8_1 * rMPC_Lambda_h7_8));
rMPC_U_h6_1 := MIN(100.0, MAX(0.0, rMPC_U_h6_1 - (rMPC_StepSize_Alpha * rMPC_Grad_h6_1)));
rMPC_Grad_h6_2 := (2.0 * rMPC_R_2 * (rMPC_U_h6_2 - rInputU_Ref_2)) + ((rMatB_1_2 * rMPC_Lambda_h7_1) + (rMatB_2_2 * rMPC_Lambda_h7_2) + (rMatB_3_2 * rMPC_Lambda_h7_3) + (rMatB_4_2 * rMPC_Lambda_h7_4) + (rMatB_5_2 * rMPC_Lambda_h7_5) + (rMatB_6_2 * rMPC_Lambda_h7_6) + (rMatB_7_2 * rMPC_Lambda_h7_7) + (rMatB_8_2 * rMPC_Lambda_h7_8));
rMPC_U_h6_2 := MIN(100.0, MAX(0.0, rMPC_U_h6_2 - (rMPC_StepSize_Alpha * rMPC_Grad_h6_2)));
rMPC_Grad_h6_3 := (2.0 * rMPC_R_3 * (rMPC_U_h6_3 - rInputU_Ref_3)) + ((rMatB_1_3 * rMPC_Lambda_h7_1) + (rMatB_2_3 * rMPC_Lambda_h7_2) + (rMatB_3_3 * rMPC_Lambda_h7_3) + (rMatB_4_3 * rMPC_Lambda_h7_4) + (rMatB_5_3 * rMPC_Lambda_h7_5) + (rMatB_6_3 * rMPC_Lambda_h7_6) + (rMatB_7_3 * rMPC_Lambda_h7_7) + (rMatB_8_3 * rMPC_Lambda_h7_8));
rMPC_U_h6_3 := MIN(15.0, MAX(-15.0, rMPC_U_h6_3 - (rMPC_StepSize_Alpha * rMPC_Grad_h6_3)));
rMPC_Grad_h6_4 := (2.0 * rMPC_R_4 * (rMPC_U_h6_4 - rInputU_Ref_4)) + ((rMatB_1_4 * rMPC_Lambda_h7_1) + (rMatB_2_4 * rMPC_Lambda_h7_2) + (rMatB_3_4 * rMPC_Lambda_h7_3) + (rMatB_4_4 * rMPC_Lambda_h7_4) + (rMatB_5_4 * rMPC_Lambda_h7_5) + (rMatB_6_4 * rMPC_Lambda_h7_6) + (rMatB_7_4 * rMPC_Lambda_h7_7) + (rMatB_8_4 * rMPC_Lambda_h7_8));
rMPC_U_h6_4 := MIN(4.5, MAX(-1.0, rMPC_U_h6_4 - (rMPC_StepSize_Alpha * rMPC_Grad_h6_4)));
rMPC_Grad_h6_5 := (2.0 * rMPC_R_5 * (rMPC_U_h6_5 - rInputU_Ref_5)) + ((rMatB_1_5 * rMPC_Lambda_h7_1) + (rMatB_2_5 * rMPC_Lambda_h7_2) + (rMatB_3_5 * rMPC_Lambda_h7_3) + (rMatB_4_5 * rMPC_Lambda_h7_4) + (rMatB_5_5 * rMPC_Lambda_h7_5) + (rMatB_6_5 * rMPC_Lambda_h7_6) + (rMatB_7_5 * rMPC_Lambda_h7_7) + (rMatB_8_5 * rMPC_Lambda_h7_8));
rMPC_U_h6_5 := MIN(1.0, MAX(0.0, rMPC_U_h6_5 - (rMPC_StepSize_Alpha * rMPC_Grad_h6_5)));
rMPC_Grad_h6_6 := (2.0 * rMPC_R_6 * (rMPC_U_h6_6 - rInputU_Ref_6)) + ((rMatB_1_6 * rMPC_Lambda_h7_1) + (rMatB_2_6 * rMPC_Lambda_h7_2) + (rMatB_3_6 * rMPC_Lambda_h7_3) + (rMatB_4_6 * rMPC_Lambda_h7_4) + (rMatB_5_6 * rMPC_Lambda_h7_5) + (rMatB_6_6 * rMPC_Lambda_h7_6) + (rMatB_7_6 * rMPC_Lambda_h7_7) + (rMatB_8_6 * rMPC_Lambda_h7_8));
rMPC_U_h6_6 := MIN(100.0, MAX(0.0, rMPC_U_h6_6 - (rMPC_StepSize_Alpha * rMPC_Grad_h6_6)));
rMPC_Grad_h6_7 := (2.0 * rMPC_R_7 * (rMPC_U_h6_7 - rInputU_Ref_7)) + ((rMatB_1_7 * rMPC_Lambda_h7_1) + (rMatB_2_7 * rMPC_Lambda_h7_2) + (rMatB_3_7 * rMPC_Lambda_h7_3) + (rMatB_4_7 * rMPC_Lambda_h7_4) + (rMatB_5_7 * rMPC_Lambda_h7_5) + (rMatB_6_7 * rMPC_Lambda_h7_6) + (rMatB_7_7 * rMPC_Lambda_h7_7) + (rMatB_8_7 * rMPC_Lambda_h7_8));
rMPC_U_h6_7 := MIN(100.0, MAX(0.0, rMPC_U_h6_7 - (rMPC_StepSize_Alpha * rMPC_Grad_h6_7)));
rMPC_Grad_h6_8 := (2.0 * rMPC_R_8 * (rMPC_U_h6_8 - rInputU_Ref_8)) + ((rMatB_1_8 * rMPC_Lambda_h7_1) + (rMatB_2_8 * rMPC_Lambda_h7_2) + (rMatB_3_8 * rMPC_Lambda_h7_3) + (rMatB_4_8 * rMPC_Lambda_h7_4) + (rMatB_5_8 * rMPC_Lambda_h7_5) + (rMatB_6_8 * rMPC_Lambda_h7_6) + (rMatB_7_8 * rMPC_Lambda_h7_7) + (rMatB_8_8 * rMPC_Lambda_h7_8));
rMPC_U_h6_8 := MIN(100.0, MAX(0.0, rMPC_U_h6_8 - (rMPC_StepSize_Alpha * rMPC_Grad_h6_8)));
rMPC_Grad_h7_1 := (2.0 * rMPC_R_1 * (rMPC_U_h7_1 - rInputU_Ref_1)) + ((rMatB_1_1 * rMPC_Lambda_h8_1) + (rMatB_2_1 * rMPC_Lambda_h8_2) + (rMatB_3_1 * rMPC_Lambda_h8_3) + (rMatB_4_1 * rMPC_Lambda_h8_4) + (rMatB_5_1 * rMPC_Lambda_h8_5) + (rMatB_6_1 * rMPC_Lambda_h8_6) + (rMatB_7_1 * rMPC_Lambda_h8_7) + (rMatB_8_1 * rMPC_Lambda_h8_8));
rMPC_U_h7_1 := MIN(100.0, MAX(0.0, rMPC_U_h7_1 - (rMPC_StepSize_Alpha * rMPC_Grad_h7_1)));
rMPC_Grad_h7_2 := (2.0 * rMPC_R_2 * (rMPC_U_h7_2 - rInputU_Ref_2)) + ((rMatB_1_2 * rMPC_Lambda_h8_1) + (rMatB_2_2 * rMPC_Lambda_h8_2) + (rMatB_3_2 * rMPC_Lambda_h8_3) + (rMatB_4_2 * rMPC_Lambda_h8_4) + (rMatB_5_2 * rMPC_Lambda_h8_5) + (rMatB_6_2 * rMPC_Lambda_h8_6) + (rMatB_7_2 * rMPC_Lambda_h8_7) + (rMatB_8_2 * rMPC_Lambda_h8_8));
rMPC_U_h7_2 := MIN(100.0, MAX(0.0, rMPC_U_h7_2 - (rMPC_StepSize_Alpha * rMPC_Grad_h7_2)));
rMPC_Grad_h7_3 := (2.0 * rMPC_R_3 * (rMPC_U_h7_3 - rInputU_Ref_3)) + ((rMatB_1_3 * rMPC_Lambda_h8_1) + (rMatB_2_3 * rMPC_Lambda_h8_2) + (rMatB_3_3 * rMPC_Lambda_h8_3) + (rMatB_4_3 * rMPC_Lambda_h8_4) + (rMatB_5_3 * rMPC_Lambda_h8_5) + (rMatB_6_3 * rMPC_Lambda_h8_6) + (rMatB_7_3 * rMPC_Lambda_h8_7) + (rMatB_8_3 * rMPC_Lambda_h8_8));
rMPC_U_h7_3 := MIN(15.0, MAX(-15.0, rMPC_U_h7_3 - (rMPC_StepSize_Alpha * rMPC_Grad_h7_3)));
rMPC_Grad_h7_4 := (2.0 * rMPC_R_4 * (rMPC_U_h7_4 - rInputU_Ref_4)) + ((rMatB_1_4 * rMPC_Lambda_h8_1) + (rMatB_2_4 * rMPC_Lambda_h8_2) + (rMatB_3_4 * rMPC_Lambda_h8_3) + (rMatB_4_4 * rMPC_Lambda_h8_4) + (rMatB_5_4 * rMPC_Lambda_h8_5) + (rMatB_6_4 * rMPC_Lambda_h8_6) + (rMatB_7_4 * rMPC_Lambda_h8_7) + (rMatB_8_4 * rMPC_Lambda_h8_8));
rMPC_U_h7_4 := MIN(4.5, MAX(-1.0, rMPC_U_h7_4 - (rMPC_StepSize_Alpha * rMPC_Grad_h7_4)));
rMPC_Grad_h7_5 := (2.0 * rMPC_R_5 * (rMPC_U_h7_5 - rInputU_Ref_5)) + ((rMatB_1_5 * rMPC_Lambda_h8_1) + (rMatB_2_5 * rMPC_Lambda_h8_2) + (rMatB_3_5 * rMPC_Lambda_h8_3) + (rMatB_4_5 * rMPC_Lambda_h8_4) + (rMatB_5_5 * rMPC_Lambda_h8_5) + (rMatB_6_5 * rMPC_Lambda_h8_6) + (rMatB_7_5 * rMPC_Lambda_h8_7) + (rMatB_8_5 * rMPC_Lambda_h8_8));
rMPC_U_h7_5 := MIN(1.0, MAX(0.0, rMPC_U_h7_5 - (rMPC_StepSize_Alpha * rMPC_Grad_h7_5)));
rMPC_Grad_h7_6 := (2.0 * rMPC_R_6 * (rMPC_U_h7_6 - rInputU_Ref_6)) + ((rMatB_1_6 * rMPC_Lambda_h8_1) + (rMatB_2_6 * rMPC_Lambda_h8_2) + (rMatB_3_6 * rMPC_Lambda_h8_3) + (rMatB_4_6 * rMPC_Lambda_h8_4) + (rMatB_5_6 * rMPC_Lambda_h8_5) + (rMatB_6_6 * rMPC_Lambda_h8_6) + (rMatB_7_6 * rMPC_Lambda_h8_7) + (rMatB_8_6 * rMPC_Lambda_h8_8));
rMPC_U_h7_6 := MIN(100.0, MAX(0.0, rMPC_U_h7_6 - (rMPC_StepSize_Alpha * rMPC_Grad_h7_6)));
rMPC_Grad_h7_7 := (2.0 * rMPC_R_7 * (rMPC_U_h7_7 - rInputU_Ref_7)) + ((rMatB_1_7 * rMPC_Lambda_h8_1) + (rMatB_2_7 * rMPC_Lambda_h8_2) + (rMatB_3_7 * rMPC_Lambda_h8_3) + (rMatB_4_7 * rMPC_Lambda_h8_4) + (rMatB_5_7 * rMPC_Lambda_h8_5) + (rMatB_6_7 * rMPC_Lambda_h8_6) + (rMatB_7_7 * rMPC_Lambda_h8_7) + (rMatB_8_7 * rMPC_Lambda_h8_8));
rMPC_U_h7_7 := MIN(100.0, MAX(0.0, rMPC_U_h7_7 - (rMPC_StepSize_Alpha * rMPC_Grad_h7_7)));
rMPC_Grad_h7_8 := (2.0 * rMPC_R_8 * (rMPC_U_h7_8 - rInputU_Ref_8)) + ((rMatB_1_8 * rMPC_Lambda_h8_1) + (rMatB_2_8 * rMPC_Lambda_h8_2) + (rMatB_3_8 * rMPC_Lambda_h8_3) + (rMatB_4_8 * rMPC_Lambda_h8_4) + (rMatB_5_8 * rMPC_Lambda_h8_5) + (rMatB_6_8 * rMPC_Lambda_h8_6) + (rMatB_7_8 * rMPC_Lambda_h8_7) + (rMatB_8_8 * rMPC_Lambda_h8_8));
rMPC_U_h7_8 := MIN(100.0, MAX(0.0, rMPC_U_h7_8 - (rMPC_StepSize_Alpha * rMPC_Grad_h7_8)));

(* Step 3.3: Extract Optimal First-Stage Control Input u_h0 & Enforce Asymmetric Slew Limits *)
rInputU_1 := rMPC_U_h0_1;
rInputU_Rate_1 := (rInputU_1 - rInputU_Prev_1) / (rPLCScanCycleTimeMs * 0.001);
IF (rInputU_Rate_1 > 6.00) THEN
    rInputU_1 := rInputU_Prev_1 + (6.00 * rPLCScanCycleTimeMs * 0.001);
ELSIF (rInputU_Rate_1 < -6.00) THEN
    rInputU_1 := rInputU_Prev_1 - (6.00 * rPLCScanCycleTimeMs * 0.001);
END_IF;
rInputU_Prev_1 := rInputU_1;
rInputU_2 := rMPC_U_h0_2;
rInputU_Rate_2 := (rInputU_2 - rInputU_Prev_2) / (rPLCScanCycleTimeMs * 0.001);
IF (rInputU_Rate_2 > 10.00) THEN
    rInputU_2 := rInputU_Prev_2 + (10.00 * rPLCScanCycleTimeMs * 0.001);
ELSIF (rInputU_Rate_2 < -10.00) THEN
    rInputU_2 := rInputU_Prev_2 - (10.00 * rPLCScanCycleTimeMs * 0.001);
END_IF;
rInputU_Prev_2 := rInputU_2;
rInputU_3 := rMPC_U_h0_3;
rInputU_Rate_3 := (rInputU_3 - rInputU_Prev_3) / (rPLCScanCycleTimeMs * 0.001);
IF (rInputU_Rate_3 > 8.00) THEN
    rInputU_3 := rInputU_Prev_3 + (8.00 * rPLCScanCycleTimeMs * 0.001);
ELSIF (rInputU_Rate_3 < -8.00) THEN
    rInputU_3 := rInputU_Prev_3 - (8.00 * rPLCScanCycleTimeMs * 0.001);
END_IF;
rInputU_Prev_3 := rInputU_3;
rInputU_4 := rMPC_U_h0_4;
rInputU_Rate_4 := (rInputU_4 - rInputU_Prev_4) / (rPLCScanCycleTimeMs * 0.001);
IF (rInputU_Rate_4 > 0.25) THEN
    rInputU_4 := rInputU_Prev_4 + (0.25 * rPLCScanCycleTimeMs * 0.001);
ELSIF (rInputU_Rate_4 < -0.25) THEN
    rInputU_4 := rInputU_Prev_4 - (0.25 * rPLCScanCycleTimeMs * 0.001);
END_IF;
rInputU_Prev_4 := rInputU_4;
rInputU_5 := rMPC_U_h0_5;
rInputU_Rate_5 := (rInputU_5 - rInputU_Prev_5) / (rPLCScanCycleTimeMs * 0.001);
IF (rInputU_Rate_5 > 0.50) THEN
    rInputU_5 := rInputU_Prev_5 + (0.50 * rPLCScanCycleTimeMs * 0.001);
ELSIF (rInputU_Rate_5 < -0.50) THEN
    rInputU_5 := rInputU_Prev_5 - (0.50 * rPLCScanCycleTimeMs * 0.001);
END_IF;
rInputU_Prev_5 := rInputU_5;
rInputU_6 := rMPC_U_h0_6;
rInputU_Rate_6 := (rInputU_6 - rInputU_Prev_6) / (rPLCScanCycleTimeMs * 0.001);
IF (rInputU_Rate_6 > 8.00) THEN
    rInputU_6 := rInputU_Prev_6 + (8.00 * rPLCScanCycleTimeMs * 0.001);
ELSIF (rInputU_Rate_6 < -8.00) THEN
    rInputU_6 := rInputU_Prev_6 - (8.00 * rPLCScanCycleTimeMs * 0.001);
END_IF;
rInputU_Prev_6 := rInputU_6;
rInputU_7 := rMPC_U_h0_7;
rInputU_Rate_7 := (rInputU_7 - rInputU_Prev_7) / (rPLCScanCycleTimeMs * 0.001);
IF (rInputU_Rate_7 > 8.00) THEN
    rInputU_7 := rInputU_Prev_7 + (8.00 * rPLCScanCycleTimeMs * 0.001);
ELSIF (rInputU_Rate_7 < -8.00) THEN
    rInputU_7 := rInputU_Prev_7 - (8.00 * rPLCScanCycleTimeMs * 0.001);
END_IF;
rInputU_Prev_7 := rInputU_7;
rInputU_8 := rMPC_U_h0_8;
rInputU_Rate_8 := (rInputU_8 - rInputU_Prev_8) / (rPLCScanCycleTimeMs * 0.001);
IF (rInputU_Rate_8 > 10.00) THEN
    rInputU_8 := rInputU_Prev_8 + (10.00 * rPLCScanCycleTimeMs * 0.001);
ELSIF (rInputU_Rate_8 < -10.00) THEN
    rInputU_8 := rInputU_Prev_8 - (10.00 * rPLCScanCycleTimeMs * 0.001);
END_IF;
rInputU_Prev_8 := rInputU_8;

(* Step 3.4: Dynamic Gravity Siphon / VFD Suction Pump Runoff Decoupling *)
IF (rVotedDiffPress_Mbar > (rRecipeMaxDifferentialPressMbar * 0.95)) OR (rSuctionVacuumBuffer_Mbar < 15.0) THEN
    (* Mash bed compaction threat: switch from active pump suction to gravity siphon buffer *)
    bGravitySiphonDecoupleActive := TRUE;
    rWortRunoffPumpVFD_Pct := MIN(25.0, rInputU_1 * 0.4);
    rMasterRunoffThrottlingValve_Pct := MIN(70.0, rInputU_2);
ELSE
    bGravitySiphonDecoupleActive := FALSE;
    rWortRunoffPumpVFD_Pct := rInputU_1;
    rMasterRunoffThrottlingValve_Pct := rInputU_2;
END_IF;

(* Step 3.5: 18-Zone Wort Runoff Manifold Throttling Valve Cascade *)
IF (bZoneIsolatedFlag_1) THEN
    rZoneThrottlingValve_Pct_1 := 5.0;
ELSE
    rZoneThrottlingValve_Pct_1 := MIN(100.0, MAX(0.0, rMasterRunoffThrottlingValve_Pct * rZoneCompactionFactor_1 * 1.05));
END_IF;
IF (bZoneIsolatedFlag_2) THEN
    rZoneThrottlingValve_Pct_2 := 5.0;
ELSE
    rZoneThrottlingValve_Pct_2 := MIN(100.0, MAX(0.0, rMasterRunoffThrottlingValve_Pct * rZoneCompactionFactor_2 * 1.05));
END_IF;
IF (bZoneIsolatedFlag_3) THEN
    rZoneThrottlingValve_Pct_3 := 5.0;
ELSE
    rZoneThrottlingValve_Pct_3 := MIN(100.0, MAX(0.0, rMasterRunoffThrottlingValve_Pct * rZoneCompactionFactor_3 * 1.05));
END_IF;
IF (bZoneIsolatedFlag_4) THEN
    rZoneThrottlingValve_Pct_4 := 5.0;
ELSE
    rZoneThrottlingValve_Pct_4 := MIN(100.0, MAX(0.0, rMasterRunoffThrottlingValve_Pct * rZoneCompactionFactor_4 * 1.05));
END_IF;
IF (bZoneIsolatedFlag_5) THEN
    rZoneThrottlingValve_Pct_5 := 5.0;
ELSE
    rZoneThrottlingValve_Pct_5 := MIN(100.0, MAX(0.0, rMasterRunoffThrottlingValve_Pct * rZoneCompactionFactor_5 * 1.00));
END_IF;
IF (bZoneIsolatedFlag_6) THEN
    rZoneThrottlingValve_Pct_6 := 5.0;
ELSE
    rZoneThrottlingValve_Pct_6 := MIN(100.0, MAX(0.0, rMasterRunoffThrottlingValve_Pct * rZoneCompactionFactor_6 * 1.00));
END_IF;
IF (bZoneIsolatedFlag_7) THEN
    rZoneThrottlingValve_Pct_7 := 5.0;
ELSE
    rZoneThrottlingValve_Pct_7 := MIN(100.0, MAX(0.0, rMasterRunoffThrottlingValve_Pct * rZoneCompactionFactor_7 * 1.00));
END_IF;
IF (bZoneIsolatedFlag_8) THEN
    rZoneThrottlingValve_Pct_8 := 5.0;
ELSE
    rZoneThrottlingValve_Pct_8 := MIN(100.0, MAX(0.0, rMasterRunoffThrottlingValve_Pct * rZoneCompactionFactor_8 * 1.00));
END_IF;
IF (bZoneIsolatedFlag_9) THEN
    rZoneThrottlingValve_Pct_9 := 5.0;
ELSE
    rZoneThrottlingValve_Pct_9 := MIN(100.0, MAX(0.0, rMasterRunoffThrottlingValve_Pct * rZoneCompactionFactor_9 * 1.00));
END_IF;
IF (bZoneIsolatedFlag_10) THEN
    rZoneThrottlingValve_Pct_10 := 5.0;
ELSE
    rZoneThrottlingValve_Pct_10 := MIN(100.0, MAX(0.0, rMasterRunoffThrottlingValve_Pct * rZoneCompactionFactor_10 * 1.00));
END_IF;
IF (bZoneIsolatedFlag_11) THEN
    rZoneThrottlingValve_Pct_11 := 5.0;
ELSE
    rZoneThrottlingValve_Pct_11 := MIN(100.0, MAX(0.0, rMasterRunoffThrottlingValve_Pct * rZoneCompactionFactor_11 * 0.95));
END_IF;
IF (bZoneIsolatedFlag_12) THEN
    rZoneThrottlingValve_Pct_12 := 5.0;
ELSE
    rZoneThrottlingValve_Pct_12 := MIN(100.0, MAX(0.0, rMasterRunoffThrottlingValve_Pct * rZoneCompactionFactor_12 * 0.95));
END_IF;
IF (bZoneIsolatedFlag_13) THEN
    rZoneThrottlingValve_Pct_13 := 5.0;
ELSE
    rZoneThrottlingValve_Pct_13 := MIN(100.0, MAX(0.0, rMasterRunoffThrottlingValve_Pct * rZoneCompactionFactor_13 * 0.95));
END_IF;
IF (bZoneIsolatedFlag_14) THEN
    rZoneThrottlingValve_Pct_14 := 5.0;
ELSE
    rZoneThrottlingValve_Pct_14 := MIN(100.0, MAX(0.0, rMasterRunoffThrottlingValve_Pct * rZoneCompactionFactor_14 * 0.95));
END_IF;
IF (bZoneIsolatedFlag_15) THEN
    rZoneThrottlingValve_Pct_15 := 5.0;
ELSE
    rZoneThrottlingValve_Pct_15 := MIN(100.0, MAX(0.0, rMasterRunoffThrottlingValve_Pct * rZoneCompactionFactor_15 * 0.95));
END_IF;
IF (bZoneIsolatedFlag_16) THEN
    rZoneThrottlingValve_Pct_16 := 5.0;
ELSE
    rZoneThrottlingValve_Pct_16 := MIN(100.0, MAX(0.0, rMasterRunoffThrottlingValve_Pct * rZoneCompactionFactor_16 * 0.95));
END_IF;
IF (bZoneIsolatedFlag_17) THEN
    rZoneThrottlingValve_Pct_17 := 5.0;
ELSE
    rZoneThrottlingValve_Pct_17 := MIN(100.0, MAX(0.0, rMasterRunoffThrottlingValve_Pct * rZoneCompactionFactor_17 * 0.95));
END_IF;
IF (bZoneIsolatedFlag_18) THEN
    rZoneThrottlingValve_Pct_18 := 5.0;
ELSE
    rZoneThrottlingValve_Pct_18 := MIN(100.0, MAX(0.0, rMasterRunoffThrottlingValve_Pct * rZoneCompactionFactor_18 * 0.95));
END_IF;

(* Step 3.6: 6-Arm Dynamic Hydraulic Rake Profiling & Grain Fluffing *)
rHydraulicRakeLiftServo_Pct := MIN(100.0, MAX(-100.0, rInputU_3 * 6.6667));
rRakeCurrentHeight_Mm := rVotedRakeHeight_Mm;
rRakePenetrationDepth_Mm := MAX(0.0, (rTunLevel_Mm * 0.5) - rVotedRakeHeight_Mm);

IF (iPackMLState = 6) AND (iLauterSubPhase = 7) THEN
    (* Active grain fluffing profile: periodic knife oscillation and speed modulation *)
    bRakeGrainFluffingProfileActive := TRUE;
    tFluffingCycleTimerMs := tFluffingCycleTimerMs + rPLCScanCycleTimeMs;
    IF (tFluffingCycleTimerMs >= 15000.0) THEN
        tFluffingCycleTimerMs := 0.0;
        bFluffingReverseToggle := NOT bFluffingReverseToggle;
    END_IF;
    IF (bFluffingReverseToggle) THEN
        rRakeDriveSpeedSP_Rpm := rRakeHighCompactionSpeedRpm;
    ELSE
        rRakeDriveSpeedSP_Rpm := rRakeNominalProfileSpeedRpm;
    END_IF;
    bRakeDriveForwardRunCmd := TRUE;
    bRakeDriveReverseRotationCmd := FALSE;
ELSIF (iPackMLState = 6) AND (iLauterSubPhase = 11) THEN
    (* Spent Grain Discharge Mode: reverse plow rotation *)
    bRakeGrainFluffingProfileActive := FALSE;
    rRakeDriveSpeedSP_Rpm := rRakeDischargePlowSpeedRpm;
    bRakeDriveForwardRunCmd := FALSE;
    bRakeDriveReverseRotationCmd := TRUE;
ELSIF (iPackMLState = 6) AND ((iLauterSubPhase >= 2) AND (iLauterSubPhase <= 9)) THEN
    bRakeGrainFluffingProfileActive := FALSE;
    rRakeDriveSpeedSP_Rpm := rInputU_4;
    bRakeDriveForwardRunCmd := (rInputU_4 > 0.05);
    bRakeDriveReverseRotationCmd := FALSE;
ELSE
    bRakeGrainFluffingProfileActive := FALSE;
    rRakeDriveSpeedSP_Rpm := 0.0;
    bRakeDriveForwardRunCmd := FALSE;
    bRakeDriveReverseRotationCmd := FALSE;
END_IF;

(* Step 3.7: Multi-Tier Rotary Water Sparging Spray Rings & Temperature PID Cascade *)
IF (iPackMLState = 6) AND (iLauterSubPhase >= 6) AND (iLauterSubPhase <= 8) THEN
    rSpargeWaterFlowSP_M3H := (rInputU_6 / 100.0) * 85.0;
    (* Concentric spray ring sequencing based on mass flow setpoint *)
    bSpargeSprayRing1_InnerCmd := (rSpargeWaterFlowSP_M3H > 5.0);
    bSpargeSprayRing2_MidCmd := (rSpargeWaterFlowSP_M3H > 25.0);
    bSpargeSprayRing3_OuterCmd := (rSpargeWaterFlowSP_M3H > 45.0);
    (* 78.0 C Sparging Temperature PID Controller *)
    rSpargeTemp_Err := rRecipeSpargeTempSP_DegC - rVotedSpargeTemp_DegC;
    rSpargeTemp_Integral := rSpargeTemp_Integral + (rSpargeTemp_Err * (rPLCScanCycleTimeMs * 0.001) / rSpargeTemp_Ti);
    IF (rSpargeTemp_Integral > 35.0) THEN rSpargeTemp_Integral := 35.0; END_IF;
    IF (rSpargeTemp_Integral < -35.0) THEN rSpargeTemp_Integral := -35.0; END_IF;
    rSpargeTemp_Derivative := (rSpargeTemp_Err - rSpargeTemp_ErrPrev) / (rPLCScanCycleTimeMs * 0.001) * rSpargeTemp_Td;
    rSpargeTemp_PID_Out := 50.0 + (rSpargeTemp_Kp * rSpargeTemp_Err) + rSpargeTemp_Integral + rSpargeTemp_Derivative;
    rSpargeTemp_ErrPrev := rSpargeTemp_Err;
    IF (rSpargeTemp_PID_Out >= 50.0) THEN
        rSpargeSteamValve_Pct := MIN(100.0, (rSpargeTemp_PID_Out - 50.0) * 2.0);
        rSpargeColdTrimValve_Pct := 0.0;
    ELSE
        rSpargeSteamValve_Pct := 0.0;
        rSpargeColdTrimValve_Pct := MIN(100.0, (50.0 - rSpargeTemp_PID_Out) * 2.0);
    END_IF;
ELSE
    rSpargeWaterFlowSP_M3H := 0.0;
    bSpargeSprayRing1_InnerCmd := FALSE;
    bSpargeSprayRing2_MidCmd := FALSE;
    bSpargeSprayRing3_OuterCmd := FALSE;
    rSpargeSteamValve_Pct := 0.0;
    rSpargeColdTrimValve_Pct := 0.0;
    rSpargeTemp_Integral := 0.0;
END_IF;

(* Step 3.8: Vorlauf Recirculation vs Brew Kettle Diversion Valve Cascade *)
IF (iPackMLState = 6) AND (iLauterSubPhase = 4) THEN
    bVorlaufRecircValveCmd := TRUE;
    bKettleTransferValveCmd := FALSE;
ELSIF (iPackMLState = 6) AND ((iLauterSubPhase >= 5) AND (iLauterSubPhase <= 9)) THEN
    IF (rVotedTurbidity_EBC <= rRecipeVorlaufClearLimitEBC) THEN
        bVorlaufRecircValveCmd := FALSE;
        bKettleTransferValveCmd := TRUE;
    ELSE
        (* Turbidity spike above recipe threshold: divert back to Vorlauf recirculation *)
        bVorlaufRecircValveCmd := TRUE;
        bKettleTransferValveCmd := FALSE;
    END_IF;
ELSE
    bVorlaufRecircValveCmd := FALSE;
    bKettleTransferValveCmd := FALSE;
END_IF;

(* Step 3.9: Spent Grain Dual-Blade Discharge Plow Sequence *)
IF (iPackMLState = 6) AND (iLauterSubPhase = 11) THEN
    bPlowSequenceActive := TRUE;
    tPlowSequenceTimerMs := tPlowSequenceTimerMs + rPLCScanCycleTimeMs;
    CASE iPlowStep OF
        0: (* Step 0: Initial verification & lower rake to bed bottom *)
            IF (rVotedRakeHeight_Mm <= (rMinRakeSafetyFloorMm + 5.0)) THEN
                iPlowStep := 1;
            END_IF;
        1: (* Step 1: Open spent grain discharge chute doors *)
            bSpentGrainPlowDoor1_Cmd := TRUE;
            bSpentGrainPlowDoor2_Cmd := TRUE;
            IF (tPlowSequenceTimerMs > 8000.0) AND bSpentGrainSiloReadyPermissive THEN
                iPlowStep := 2;
            END_IF;
        2: (* Step 2: Engage reverse rotation spent grain evacuation *)
            bSpentGrainSiloConveyorPermissive := TRUE;
            rDischargedGrainWeightEst_Kg := MIN(rRecipeGristMassKg * 2.2, rDischargedGrainWeightEst_Kg + (18.5 * rPLCScanCycleTimeMs * 0.001));
            IF (rDischargedGrainWeightEst_Kg >= (rRecipeGristMassKg * 2.15)) OR (tPlowSequenceTimerMs > 1800000.0) THEN
                iPlowStep := 3;
            END_IF;
        3: (* Step 3: Evacuation complete, stop rotation and close doors *)
            bSpentGrainPlowDoor1_Cmd := FALSE;
            bSpentGrainPlowDoor2_Cmd := FALSE;
            bSpentGrainSiloConveyorPermissive := FALSE;
            bPlowSequenceActive := FALSE;
    END_CASE;
ELSE
    bPlowSequenceActive := FALSE;
    iPlowStep := 0;
    tPlowSequenceTimerMs := 0.0;
    bSpentGrainPlowDoor1_Cmd := FALSE;
    bSpentGrainPlowDoor2_Cmd := FALSE;
    bSpentGrainSiloConveyorPermissive := FALSE;
END_IF;

(* ==================================================================================================================== *)
(* PHASE 4: 17-STAGE DETERMINISTIC PRODUCTION PACKML FINITE STATE MACHINE & LAUTER SUB-PHASES                            *)
(* ==================================================================================================================== *)
(* PackML State Enumeration (ISA-TR88.00.02):                                                                           *)
(*    0: UNDEFINED,   1: CLEARING,    2: STOPPED,     3: STARTING,                                                      *)
(*    4: IDLE,        5: SUSPENDED,   6: EXECUTE,     7: STOPPING,                                                      *)
(*    8: ABORTING,    9: ABORTED,    10: HOLDING,     11: HELD,                                                         *)
(*   12: UNHOLDING,  13: SUSPENDING, 14: UNSUSPENDING,15: RESETTING,                                                    *)
(*   16: COMPLETING, 17: COMPLETE                                                                                    *)
(* ==================================================================================================================== *)

(* Master PackML State Machine Supervision *)
CASE iPackMLState OF
    0: (* UNDEFINED / COLD BOOT INITIALIZATION *)
        sPackMLStateName := 'UNDEFINED';
        bLauterTunReady := FALSE;
        bLauterTunRunning := FALSE;
        bLauterTunComplete := FALSE;
        bLauterTunAborted := FALSE;
        bLauterTunHeld := FALSE;
        iPackMLState := 1; (* Transition to CLEARING *)

    1: (* CLEARING: Safety interlocks & actuator reset *)
        sPackMLStateName := 'CLEARING';
        bLauterTunReady := FALSE;
        bLauterTunRunning := FALSE;
        bLauterTunComplete := FALSE;
        bLauterTunAborted := FALSE;
        bLauterTunHeld := FALSE;
        rWortRunoffPumpVFD_Pct := 0.0;
        rMasterRunoffThrottlingValve_Pct := 0.0;
        bVorlaufRecircValveCmd := FALSE;
        bKettleTransferValveCmd := FALSE;
        bWortUnderletPrefillValveCmd := FALSE;
        rHydraulicRakeLiftServo_Pct := 0.0;
        rRakeDriveSpeedSP_Rpm := 0.0;
        bRakeDriveForwardRunCmd := FALSE;
        bRakeDriveReverseRotationCmd := FALSE;
        rSpargeWaterFlowSP_M3H := 0.0;
        rSpargeSteamValve_Pct := 0.0;
        rSpargeColdTrimValve_Pct := 0.0;
        bSpentGrainPlowDoor1_Cmd := FALSE;
        bSpentGrainPlowDoor2_Cmd := FALSE;
        bCIPSupplyValveCmd := FALSE;
        IF bSafetySystemHealthy AND NOT bEmergencyStopTripped THEN
            iPackMLState := 2; (* Transition to STOPPED *)
        END_IF;

    2: (* STOPPED: Standby, waiting for Operator Reset *)
        sPackMLStateName := 'STOPPED';
        bLauterTunReady := FALSE;
        bLauterTunRunning := FALSE;
        bLauterTunComplete := FALSE;
        bLauterTunAborted := FALSE;
        bLauterTunHeld := FALSE;
        IF bLauterResetPB AND bSafetySystemHealthy THEN
            iPackMLState := 15; (* Transition to RESETTING *)
        END_IF;

    15: (* RESETTING: Verify zero drift and calibration bounds *)
        sPackMLStateName := 'RESETTING';
        bLauterTunReady := FALSE;
        bLauterTunRunning := FALSE;
        bLauterTunComplete := FALSE;
        iLauterSubPhase := 0;
        iLauterSubPhasePrevious := 0;
        tLauterSubPhaseDwellTimeMs := 0.0;
        tOverallLauteringTimerMs := 0.0;
        tRestTimerMs := 0.0;
        tFluffingCycleTimerMs := 0.0;
        bFluffingReverseToggle := FALSE;
        rAccumulatedRunoffVolume_HL := 0.0;
        rAccumulatedSpargeVolume_HL := 0.0;
        rDischargedGrainWeightEst_Kg := 0.0;
        iPackMLState := 4; (* Transition to IDLE *)

    4: (* IDLE: Ready for new batch launch *)
        sPackMLStateName := 'IDLE';
        bLauterTunReady := TRUE;
        bLauterTunRunning := FALSE;
        bLauterTunComplete := FALSE;
        bLauterTunAborted := FALSE;
        bLauterTunHeld := FALSE;
        IF bLauterStartBatchPB AND bLauterExecuteSystem AND bWortKettleReadyPermissive AND bSafetySystemHealthy THEN
            iPackMLState := 3; (* Transition to STARTING *)
        END_IF;

    3: (* STARTING: Initial mechanical pre-checks *)
        sPackMLStateName := 'STARTING';
        bLauterTunReady := FALSE;
        bLauterTunRunning := TRUE;
        bLauterTunComplete := FALSE;
        iLauterSubPhase := 1; (* Initialize Sub-Phase 1: UNDERLET_PREFILL *)
        bLauterSubPhaseJustEntered := TRUE;
        tLauterSubPhaseDwellTimeMs := 0.0;
        iPackMLState := 6; (* Transition to EXECUTE *)

    6: (* EXECUTE: Continuous 12-Sub-Phase Lautering Process *)
        sPackMLStateName := 'EXECUTE';
        bLauterTunReady := FALSE;
        bLauterTunRunning := TRUE;
        bLauterTunComplete := FALSE;
        bLauterTunHeld := FALSE;
        tOverallLauteringTimerMs := tOverallLauteringTimerMs + rPLCScanCycleTimeMs;
        rLauteringDurationMinutes := tOverallLauteringTimerMs / 60000.0;
        tLauterSubPhaseDwellTimeMs := tLauterSubPhaseDwellTimeMs + rPLCScanCycleTimeMs;

        (* Execute Sub-Phase Logic *)
        CASE iLauterSubPhase OF
            1: (* Sub-Phase 1: UNDERLET_PREFILL *)
                sLauterSubPhaseName := '1: UNDERLET_PREFILL';
                bWortUnderletPrefillValveCmd := TRUE;
                IF (rTunLevel_Mm >= 60.0) OR (tLauterSubPhaseDwellTimeMs >= 180000.0) THEN
                    bWortUnderletPrefillValveCmd := FALSE;
                    iLauterSubPhase := 2; (* Transition to MASH_IN_TRANSFER *)
                    tLauterSubPhaseDwellTimeMs := 0.0;
                    bLauterSubPhaseJustEntered := TRUE;
                END_IF;

            2: (* Sub-Phase 2: MASH_IN_TRANSFER *)
                sLauterSubPhaseName := '2: MASH_IN_TRANSFER';
                bWortUnderletPrefillValveCmd := FALSE;
                bRakeDriveForwardRunCmd := TRUE;
                rRakeDriveSpeedSP_Rpm := 1.2; (* Gentle rotation for bed distribution *)
                IF bMashTransferComplete OR (tLauterSubPhaseDwellTimeMs >= 900000.0) THEN
                    iLauterSubPhase := 3; (* Transition to MASH_SETTLING_REST *)
                    tLauterSubPhaseDwellTimeMs := 0.0;
                    tRestTimerMs := 0.0;
                    bLauterSubPhaseJustEntered := TRUE;
                END_IF;

            3: (* Sub-Phase 3: MASH_SETTLING_REST *)
                sLauterSubPhaseName := '3: MASH_SETTLING_REST';
                rRakeDriveSpeedSP_Rpm := 0.0; (* Stationary rake *)
                bRakeDriveForwardRunCmd := FALSE;
                tRestTimerMs := tRestTimerMs + rPLCScanCycleTimeMs;
                IF (tRestTimerMs >= 600000.0) OR (tLauterSubPhaseDwellTimeMs >= 600000.0) THEN
                    iLauterSubPhase := 4; (* Transition to VORLAUF_RECIRCULATION *)
                    tLauterSubPhaseDwellTimeMs := 0.0;
                    bLauterSubPhaseJustEntered := TRUE;
                END_IF;

            4: (* Sub-Phase 4: VORLAUF_RECIRCULATION *)
                sLauterSubPhaseName := '4: VORLAUF_RECIRCULATION';
                IF (rVotedTurbidity_EBC <= rRecipeVorlaufClearLimitEBC) AND (tLauterSubPhaseDwellTimeMs >= 120000.0) THEN
                    iLauterSubPhase := 5; (* Transition to FIRST_WORT_RUNOFF *)
                    tLauterSubPhaseDwellTimeMs := 0.0;
                    bLauterSubPhaseJustEntered := TRUE;
                END_IF;

            5: (* Sub-Phase 5: FIRST_WORT_RUNOFF *)
                sLauterSubPhaseName := '5: FIRST_WORT_RUNOFF';
                rAccumulatedRunoffVolume_HL := rAccumulatedRunoffVolume_HL + (rVotedRunoffFlow_HLH * (rPLCScanCycleTimeMs / 3600000.0));
                IF (rAccumulatedRunoffVolume_HL >= 240.0) OR (rTunLevel_Mm <= 250.0) THEN
                    iLauterSubPhase := 6; (* Transition to SPARGE_WASHING_STAGE_1 *)
                    tLauterSubPhaseDwellTimeMs := 0.0;
                    bLauterSubPhaseJustEntered := TRUE;
                END_IF;

            6: (* Sub-Phase 6: SPARGE_WASHING_STAGE_1 *)
                sLauterSubPhaseName := '6: SPARGE_WASHING_STAGE_1';
                rAccumulatedRunoffVolume_HL := rAccumulatedRunoffVolume_HL + (rVotedRunoffFlow_HLH * (rPLCScanCycleTimeMs / 3600000.0));
                rAccumulatedSpargeVolume_HL := rAccumulatedSpargeVolume_HL + (rSpargeHeaderFlow_M3H * 10.0 * (rPLCScanCycleTimeMs / 3600000.0));
                IF (rAccumulatedSpargeVolume_HL >= (0.35 * rRecipeTotalSpargeVolumeHL)) THEN
                    iLauterSubPhase := 7; (* Transition to SPARGE_WASHING_STAGE_2 *)
                    tLauterSubPhaseDwellTimeMs := 0.0;
                    bLauterSubPhaseJustEntered := TRUE;
                END_IF;

            7: (* Sub-Phase 7: SPARGE_WASHING_STAGE_2 (Dynamic Fluffing Profile) *)
                sLauterSubPhaseName := '7: SPARGE_WASHING_STAGE_2';
                rAccumulatedRunoffVolume_HL := rAccumulatedRunoffVolume_HL + (rVotedRunoffFlow_HLH * (rPLCScanCycleTimeMs / 3600000.0));
                rAccumulatedSpargeVolume_HL := rAccumulatedSpargeVolume_HL + (rSpargeHeaderFlow_M3H * 10.0 * (rPLCScanCycleTimeMs / 3600000.0));
                IF (rAccumulatedSpargeVolume_HL >= (0.75 * rRecipeTotalSpargeVolumeHL)) THEN
                    iLauterSubPhase := 8; (* Transition to SPARGE_WASHING_STAGE_3 *)
                    tLauterSubPhaseDwellTimeMs := 0.0;
                    bLauterSubPhaseJustEntered := TRUE;
                END_IF;

            8: (* Sub-Phase 8: SPARGE_WASHING_STAGE_3 *)
                sLauterSubPhaseName := '8: SPARGE_WASHING_STAGE_3';
                rAccumulatedRunoffVolume_HL := rAccumulatedRunoffVolume_HL + (rVotedRunoffFlow_HLH * (rPLCScanCycleTimeMs / 3600000.0));
                rAccumulatedSpargeVolume_HL := rAccumulatedSpargeVolume_HL + (rSpargeHeaderFlow_M3H * 10.0 * (rPLCScanCycleTimeMs / 3600000.0));
                IF (rAccumulatedSpargeVolume_HL >= rRecipeTotalSpargeVolumeHL) OR (rVotedWortExtract_Plato <= 4.0) THEN
                    iLauterSubPhase := 9; (* Transition to LAST_RUNNINGS_DEEP_CUT *)
                    tLauterSubPhaseDwellTimeMs := 0.0;
                    bLauterSubPhaseJustEntered := TRUE;
                END_IF;

            9: (* Sub-Phase 9: LAST_RUNNINGS_DEEP_CUT *)
                sLauterSubPhaseName := '9: LAST_RUNNINGS_DEEP_CUT';
                rAccumulatedRunoffVolume_HL := rAccumulatedRunoffVolume_HL + (rVotedRunoffFlow_HLH * (rPLCScanCycleTimeMs / 3600000.0));
                IF (rVotedWortExtract_Plato <= rRecipeLastRunningsCutoffPlato) OR (tLauterSubPhaseDwellTimeMs >= 480000.0) THEN
                    iLauterSubPhase := 10; (* Transition to BED_DRY_DRAIN *)
                    tLauterSubPhaseDwellTimeMs := 0.0;
                    bLauterSubPhaseJustEntered := TRUE;
                END_IF;

            10: (* Sub-Phase 10: BED_DRY_DRAIN *)
                sLauterSubPhaseName := '10: BED_DRY_DRAIN';
                IF (rTunLevel_Mm <= 15.0) AND (tLauterSubPhaseDwellTimeMs >= 240000.0) THEN
                    iLauterSubPhase := 11; (* Transition to SPENT_GRAIN_PLOW_DISCHARGE *)
                    tLauterSubPhaseDwellTimeMs := 0.0;
                    bLauterSubPhaseJustEntered := TRUE;
                END_IF;

            11: (* Sub-Phase 11: SPENT_GRAIN_PLOW_DISCHARGE *)
                sLauterSubPhaseName := '11: SPENT_GRAIN_PLOW_DISCHARGE';
                IF (iPlowStep = 3) AND NOT bPlowSequenceActive THEN
                    iLauterSubPhase := 12; (* Transition to POST_DRAIN_CIP_RINSE *)
                    tLauterSubPhaseDwellTimeMs := 0.0;
                    bLauterSubPhaseJustEntered := TRUE;
                END_IF;

            12: (* Sub-Phase 12: POST_DRAIN_CIP_RINSE *)
                sLauterSubPhaseName := '12: POST_DRAIN_CIP_RINSE';
                bCIPUnderletFlushValveCmd := TRUE;
                bCIPRotarySprayHeadCmd := TRUE;
                IF (tLauterSubPhaseDwellTimeMs >= 300000.0) THEN
                    bCIPUnderletFlushValveCmd := FALSE;
                    bCIPRotarySprayHeadCmd := FALSE;
                    iPackMLState := 16; (* Transition to COMPLETING *)
                END_IF;
        END_CASE;

        (* Operator State Change Triggers *)
        IF bLauterHoldPB THEN
            iPackMLState := 10; (* Transition to HOLDING *)
        ELSIF bLauterSuspendPB THEN
            iPackMLState := 13; (* Transition to SUSPENDING *)
        ELSIF bLauterStopPB THEN
            iPackMLState := 7; (* Transition to STOPPING *)
        ELSIF bLauterAbortPB OR NOT bSafetySystemHealthy OR bEmergencyStopTripped THEN
            iPackMLState := 8; (* Transition to ABORTING *)
        END_IF;

    10: (* HOLDING: Ramp down flow to safe pause *)
        sPackMLStateName := 'HOLDING';
        bLauterTunHeld := TRUE;
        rWortRunoffPumpVFD_Pct := MAX(0.0, rWortRunoffPumpVFD_Pct - 1.5);
        IF (rWortRunoffPumpVFD_Pct <= 0.1) THEN
            iPackMLState := 11; (* Transition to HELD *)
        END_IF;

    11: (* HELD: Paused on operator or process hold *)
        sPackMLStateName := 'HELD';
        bLauterTunHeld := TRUE;
        rWortRunoffPumpVFD_Pct := 0.0;
        IF bLauterUnholdPB AND bSafetySystemHealthy THEN
            iPackMLState := 12; (* Transition to UNHOLDING *)
        ELSIF bLauterAbortPB OR NOT bSafetySystemHealthy THEN
            iPackMLState := 8; (* Transition to ABORTING *)
        END_IF;

    12: (* UNHOLDING: Restore process variables *)
        sPackMLStateName := 'UNHOLDING';
        bLauterTunHeld := FALSE;
        iPackMLState := 6; (* Return to EXECUTE *)

    13: (* SUSPENDING: Downstream kettle full *)
        sPackMLStateName := 'SUSPENDING';
        rWortRunoffPumpVFD_Pct := MAX(0.0, rWortRunoffPumpVFD_Pct - 2.0);
        IF (rWortRunoffPumpVFD_Pct <= 0.1) THEN
            iPackMLState := 5; (* Transition to SUSPENDED *)
        END_IF;

    5: (* SUSPENDED: Upstream or downstream wait *)
        sPackMLStateName := 'SUSPENDED';
        IF bLauterUnsuspendPB AND bWortKettleReadyPermissive THEN
            iPackMLState := 14; (* Transition to UNSUSPENDING *)
        END_IF;

    14: (* UNSUSPENDING: Resume normal operation *)
        sPackMLStateName := 'UNSUSPENDING';
        iPackMLState := 6; (* Return to EXECUTE *)

    16: (* COMPLETING: Final batch completion routines *)
        sPackMLStateName := 'COMPLETING';
        bLauterTunComplete := TRUE;
        bLauterTunRunning := FALSE;
        iPackMLState := 17; (* Transition to COMPLETE *)

    17: (* COMPLETE: Batch finished, awaiting reset *)
        sPackMLStateName := 'COMPLETE';
        bLauterTunComplete := TRUE;
        bLauterTunRunning := FALSE;
        IF bLauterResetPB THEN
            iPackMLState := 15; (* Transition to RESETTING *)
        END_IF;

    7: (* STOPPING: Controlled normal stop sequence *)
        sPackMLStateName := 'STOPPING';
        rWortRunoffPumpVFD_Pct := 0.0;
        rRakeDriveSpeedSP_Rpm := 0.0;
        rSpargeWaterFlowSP_M3H := 0.0;
        iPackMLState := 2; (* Transition to STOPPED *)

    8: (* ABORTING: Emergency shutdown sequence *)
        sPackMLStateName := 'ABORTING';
        bLauterTunAborted := TRUE;
        bLauterTunRunning := FALSE;
        rWortRunoffPumpVFD_Pct := 0.0;
        rMasterRunoffThrottlingValve_Pct := 0.0;
        bVorlaufRecircValveCmd := FALSE;
        bKettleTransferValveCmd := FALSE;
        rHydraulicRakeLiftServo_Pct := 0.0;
        rRakeDriveSpeedSP_Rpm := 0.0;
        bRakeDriveForwardRunCmd := FALSE;
        bRakeDriveReverseRotationCmd := FALSE;
        rSpargeWaterFlowSP_M3H := 0.0;
        rSpargeSteamValve_Pct := 0.0;
        rSpargeColdTrimValve_Pct := 0.0;
        bSpentGrainPlowDoor1_Cmd := FALSE;
        bSpentGrainPlowDoor2_Cmd := FALSE;
        bCIPSupplyValveCmd := FALSE;
        iPackMLState := 9; (* Transition to ABORTED *)

    9: (* ABORTED: Locked in safe aborted state *)
        sPackMLStateName := 'ABORTED';
        bLauterTunAborted := TRUE;
        bLauterTunRunning := FALSE;
        IF bLauterClearPB AND bSafetySystemHealthy THEN
            iPackMLState := 1; (* Transition to CLEARING *)
        END_IF;
END_CASE;

(* ==================================================================================================================== *)
(* PHASE 5: ANSI/ISA-18.2 MULTI-TIER PROCESS ALARMS WITH DEADBAND HYSTERESIS & BIT-PACKING                               *)
(* ==================================================================================================================== *)
(* Alarm Priority Levels: 1=Low (Advisory), 2=Medium, 3=High, 4=Emergency (Interlock Trip)                              *)
(* ==================================================================================================================== *)

(* --- Alarm 01: DiffPress_HH (Priority 4) --- *)
(* Description: False bottom bed differential pressure critical high-high trip *)
iAlarmPriority_1 := 4;
IF (rVotedDiffPress_Mbar > rMaxAllowedBedDiffPressMbar) THEN
    tAlarmDebounceMs_1 := tAlarmDebounceMs_1 + rPLCScanCycleTimeMs;
    IF (tAlarmDebounceMs_1 >= 200.0) THEN
        bAlarmActive_1 := TRUE;
    END_IF;
ELSE
    tAlarmDebounceMs_1 := MAX(0.0, tAlarmDebounceMs_1 - (rPLCScanCycleTimeMs * 0.5));
    IF TRUE THEN
        bAlarmActive_1 := FALSE;
        bAlarmAck_1 := FALSE;
    END_IF;
END_IF;
IF bLauterAlarmAckPB AND bAlarmActive_1 THEN
    bAlarmAck_1 := TRUE;
END_IF;

(* --- Alarm 02: DiffPress_H (Priority 3) --- *)
(* Description: False bottom bed differential pressure high warning (compaction risk) *)
iAlarmPriority_2 := 3;
IF (rVotedDiffPress_Mbar > rRecipeMaxDifferentialPressMbar) THEN
    tAlarmDebounceMs_2 := tAlarmDebounceMs_2 + rPLCScanCycleTimeMs;
    IF (tAlarmDebounceMs_2 >= 500.0) THEN
        bAlarmActive_2 := TRUE;
    END_IF;
ELSE
    tAlarmDebounceMs_2 := MAX(0.0, tAlarmDebounceMs_2 - (rPLCScanCycleTimeMs * 0.5));
    IF TRUE THEN
        bAlarmActive_2 := FALSE;
        bAlarmAck_2 := FALSE;
    END_IF;
END_IF;
IF bLauterAlarmAckPB AND bAlarmActive_2 THEN
    bAlarmAck_2 := TRUE;
END_IF;

(* --- Alarm 03: DiffPress_LL (Priority 2) --- *)
(* Description: False bottom differential pressure low-low void / bed channeling *)
iAlarmPriority_3 := 2;
IF (rVotedDiffPress_Mbar < 2.5) THEN
    tAlarmDebounceMs_3 := tAlarmDebounceMs_3 + rPLCScanCycleTimeMs;
    IF (tAlarmDebounceMs_3 >= 2000.0) THEN
        bAlarmActive_3 := TRUE;
    END_IF;
ELSE
    tAlarmDebounceMs_3 := MAX(0.0, tAlarmDebounceMs_3 - (rPLCScanCycleTimeMs * 0.5));
    IF (rVotedDiffPress_Mbar > (2.5 + 1.5)) THEN
        bAlarmActive_3 := FALSE;
        bAlarmAck_3 := FALSE;
    END_IF;
END_IF;
IF bLauterAlarmAckPB AND bAlarmActive_3 THEN
    bAlarmAck_3 := TRUE;
END_IF;

(* --- Alarm 04: SpargeTemp_HH (Priority 3) --- *)
(* Description: Sparging liquor temperature critical high-high (tannin risk) *)
iAlarmPriority_4 := 3;
IF (rVotedSpargeTemp_DegC > 80.5) THEN
    tAlarmDebounceMs_4 := tAlarmDebounceMs_4 + rPLCScanCycleTimeMs;
    IF (tAlarmDebounceMs_4 >= 1000.0) THEN
        bAlarmActive_4 := TRUE;
    END_IF;
ELSE
    tAlarmDebounceMs_4 := MAX(0.0, tAlarmDebounceMs_4 - (rPLCScanCycleTimeMs * 0.5));
    IF (rVotedSpargeTemp_DegC < (80.5 - 0.6)) THEN
        bAlarmActive_4 := FALSE;
        bAlarmAck_4 := FALSE;
    END_IF;
END_IF;
IF bLauterAlarmAckPB AND bAlarmActive_4 THEN
    bAlarmAck_4 := TRUE;
END_IF;

(* --- Alarm 05: SpargeTemp_LL (Priority 2) --- *)
(* Description: Sparging liquor temperature low-low (viscosity increase risk) *)
iAlarmPriority_5 := 2;
IF (rVotedSpargeTemp_DegC < 73.5) THEN
    tAlarmDebounceMs_5 := tAlarmDebounceMs_5 + rPLCScanCycleTimeMs;
    IF (tAlarmDebounceMs_5 >= 1500.0) THEN
        bAlarmActive_5 := TRUE;
    END_IF;
ELSE
    tAlarmDebounceMs_5 := MAX(0.0, tAlarmDebounceMs_5 - (rPLCScanCycleTimeMs * 0.5));
    IF (rVotedSpargeTemp_DegC > (73.5 + 0.8)) THEN
        bAlarmActive_5 := FALSE;
        bAlarmAck_5 := FALSE;
    END_IF;
END_IF;
IF bLauterAlarmAckPB AND bAlarmActive_5 THEN
    bAlarmAck_5 := TRUE;
END_IF;

(* --- Alarm 06: SpargeTemp_H (Priority 2) --- *)
(* Description: Sparging liquor temperature high warning *)
iAlarmPriority_6 := 2;
IF (rVotedSpargeTemp_DegC > (rRecipeSpargeTempSP_DegC + 1.2)) THEN
    tAlarmDebounceMs_6 := tAlarmDebounceMs_6 + rPLCScanCycleTimeMs;
    IF (tAlarmDebounceMs_6 >= 1000.0) THEN
        bAlarmActive_6 := TRUE;
    END_IF;
ELSE
    tAlarmDebounceMs_6 := MAX(0.0, tAlarmDebounceMs_6 - (rPLCScanCycleTimeMs * 0.5));
    IF TRUE THEN
        bAlarmActive_6 := FALSE;
        bAlarmAck_6 := FALSE;
    END_IF;
END_IF;
IF bLauterAlarmAckPB AND bAlarmActive_6 THEN
    bAlarmAck_6 := TRUE;
END_IF;

(* --- Alarm 07: SpargeTemp_L (Priority 2) --- *)
(* Description: Sparging liquor temperature low warning *)
iAlarmPriority_7 := 2;
IF (rVotedSpargeTemp_DegC < (rRecipeSpargeTempSP_DegC - 1.5)) THEN
    tAlarmDebounceMs_7 := tAlarmDebounceMs_7 + rPLCScanCycleTimeMs;
    IF (tAlarmDebounceMs_7 >= 1000.0) THEN
        bAlarmActive_7 := TRUE;
    END_IF;
ELSE
    tAlarmDebounceMs_7 := MAX(0.0, tAlarmDebounceMs_7 - (rPLCScanCycleTimeMs * 0.5));
    IF TRUE THEN
        bAlarmActive_7 := FALSE;
        bAlarmAck_7 := FALSE;
    END_IF;
END_IF;
IF bLauterAlarmAckPB AND bAlarmActive_7 THEN
    bAlarmAck_7 := TRUE;
END_IF;

(* --- Alarm 08: Turbidity_HH (Priority 4) --- *)
(* Description: Wort run-off optical turbidity critical high-high breakthrough *)
iAlarmPriority_8 := 4;
IF (rVotedTurbidity_EBC > 45.0) THEN
    tAlarmDebounceMs_8 := tAlarmDebounceMs_8 + rPLCScanCycleTimeMs;
    IF (tAlarmDebounceMs_8 >= 600.0) THEN
        bAlarmActive_8 := TRUE;
    END_IF;
ELSE
    tAlarmDebounceMs_8 := MAX(0.0, tAlarmDebounceMs_8 - (rPLCScanCycleTimeMs * 0.5));
    IF (rVotedTurbidity_EBC < (45.0 - 5.0)) THEN
        bAlarmActive_8 := FALSE;
        bAlarmAck_8 := FALSE;
    END_IF;
END_IF;
IF bLauterAlarmAckPB AND bAlarmActive_8 THEN
    bAlarmAck_8 := TRUE;
END_IF;

(* --- Alarm 09: Turbidity_H (Priority 3) --- *)
(* Description: Wort run-off optical turbidity high (revert to Vorlauf) *)
iAlarmPriority_9 := 3;
IF (rVotedTurbidity_EBC > 18.0) THEN
    tAlarmDebounceMs_9 := tAlarmDebounceMs_9 + rPLCScanCycleTimeMs;
    IF (tAlarmDebounceMs_9 >= 1200.0) THEN
        bAlarmActive_9 := TRUE;
    END_IF;
ELSE
    tAlarmDebounceMs_9 := MAX(0.0, tAlarmDebounceMs_9 - (rPLCScanCycleTimeMs * 0.5));
    IF (rVotedTurbidity_EBC < (18.0 - 3.0)) THEN
        bAlarmActive_9 := FALSE;
        bAlarmAck_9 := FALSE;
    END_IF;
END_IF;
IF bLauterAlarmAckPB AND bAlarmActive_9 THEN
    bAlarmAck_9 := TRUE;
END_IF;

(* --- Alarm 10: RunoffFlow_HH (Priority 3) --- *)
(* Description: Main wort run-off volumetric flow rate critical high-high *)
iAlarmPriority_10 := 3;
IF (rVotedRunoffFlow_HLH > 720.0) THEN
    tAlarmDebounceMs_10 := tAlarmDebounceMs_10 + rPLCScanCycleTimeMs;
    IF (tAlarmDebounceMs_10 >= 800.0) THEN
        bAlarmActive_10 := TRUE;
    END_IF;
ELSE
    tAlarmDebounceMs_10 := MAX(0.0, tAlarmDebounceMs_10 - (rPLCScanCycleTimeMs * 0.5));
    IF (rVotedRunoffFlow_HLH < (720.0 - 25.0)) THEN
        bAlarmActive_10 := FALSE;
        bAlarmAck_10 := FALSE;
    END_IF;
END_IF;
IF bLauterAlarmAckPB AND bAlarmActive_10 THEN
    bAlarmAck_10 := TRUE;
END_IF;

(* --- Alarm 11: RunoffFlow_LL (Priority 2) --- *)
(* Description: Main wort run-off flow rate low-low during active suction *)
iAlarmPriority_11 := 2;
IF (rVotedRunoffFlow_HLH < 35.0) THEN
    tAlarmDebounceMs_11 := tAlarmDebounceMs_11 + rPLCScanCycleTimeMs;
    IF (tAlarmDebounceMs_11 >= 3000.0) THEN
        bAlarmActive_11 := TRUE;
    END_IF;
ELSE
    tAlarmDebounceMs_11 := MAX(0.0, tAlarmDebounceMs_11 - (rPLCScanCycleTimeMs * 0.5));
    IF (rVotedRunoffFlow_HLH > (35.0 + 10.0)) THEN
        bAlarmActive_11 := FALSE;
        bAlarmAck_11 := FALSE;
    END_IF;
END_IF;
IF bLauterAlarmAckPB AND bAlarmActive_11 THEN
    bAlarmAck_11 := TRUE;
END_IF;

(* --- Alarm 12: RakeHydraulicPress_HH (Priority 4) --- *)
(* Description: Hydraulic rake lifting cylinder pressure critical high-high (mechanical jam) *)
iAlarmPriority_12 := 4;
IF (rVotedHydraulicPress_Bar > rMaxRakeHydraulicPressBar) THEN
    tAlarmDebounceMs_12 := tAlarmDebounceMs_12 + rPLCScanCycleTimeMs;
    IF (tAlarmDebounceMs_12 >= 300.0) THEN
        bAlarmActive_12 := TRUE;
    END_IF;
ELSE
    tAlarmDebounceMs_12 := MAX(0.0, tAlarmDebounceMs_12 - (rPLCScanCycleTimeMs * 0.5));
    IF TRUE THEN
        bAlarmActive_12 := FALSE;
        bAlarmAck_12 := FALSE;
    END_IF;
END_IF;
IF bLauterAlarmAckPB AND bAlarmActive_12 THEN
    bAlarmAck_12 := TRUE;
END_IF;

(* --- Alarm 13: RakeHydraulicPress_H (Priority 3) --- *)
(* Description: Hydraulic rake lifting cylinder pressure high drag warning *)
iAlarmPriority_13 := 3;
IF (rVotedHydraulicPress_Bar > (rMaxRakeHydraulicPressBar * 0.85)) THEN
    tAlarmDebounceMs_13 := tAlarmDebounceMs_13 + rPLCScanCycleTimeMs;
    IF (tAlarmDebounceMs_13 >= 800.0) THEN
        bAlarmActive_13 := TRUE;
    END_IF;
ELSE
    tAlarmDebounceMs_13 := MAX(0.0, tAlarmDebounceMs_13 - (rPLCScanCycleTimeMs * 0.5));
    IF TRUE THEN
        bAlarmActive_13 := FALSE;
        bAlarmAck_13 := FALSE;
    END_IF;
END_IF;
IF bLauterAlarmAckPB AND bAlarmActive_13 THEN
    bAlarmAck_13 := TRUE;
END_IF;

(* --- Alarm 14: RakeDriveTorque_HH (Priority 4) --- *)
(* Description: Rake planetary gearbox rotational drive torque critical high-high *)
iAlarmPriority_14 := 4;
IF (rRakeDriveTorque_Nm > 18500.0) THEN
    tAlarmDebounceMs_14 := tAlarmDebounceMs_14 + rPLCScanCycleTimeMs;
    IF (tAlarmDebounceMs_14 >= 400.0) THEN
        bAlarmActive_14 := TRUE;
    END_IF;
ELSE
    tAlarmDebounceMs_14 := MAX(0.0, tAlarmDebounceMs_14 - (rPLCScanCycleTimeMs * 0.5));
    IF (rRakeDriveTorque_Nm < (18500.0 - 1200.0)) THEN
        bAlarmActive_14 := FALSE;
        bAlarmAck_14 := FALSE;
    END_IF;
END_IF;
IF bLauterAlarmAckPB AND bAlarmActive_14 THEN
    bAlarmAck_14 := TRUE;
END_IF;

(* --- Alarm 15: RakeDriveTorque_H (Priority 3) --- *)
(* Description: Rake planetary gearbox rotational drive torque high warning *)
iAlarmPriority_15 := 3;
IF (rRakeDriveTorque_Nm > 14200.0) THEN
    tAlarmDebounceMs_15 := tAlarmDebounceMs_15 + rPLCScanCycleTimeMs;
    IF (tAlarmDebounceMs_15 >= 1000.0) THEN
        bAlarmActive_15 := TRUE;
    END_IF;
ELSE
    tAlarmDebounceMs_15 := MAX(0.0, tAlarmDebounceMs_15 - (rPLCScanCycleTimeMs * 0.5));
    IF (rRakeDriveTorque_Nm < (14200.0 - 800.0)) THEN
        bAlarmActive_15 := FALSE;
        bAlarmAck_15 := FALSE;
    END_IF;
END_IF;
IF bLauterAlarmAckPB AND bAlarmActive_15 THEN
    bAlarmAck_15 := TRUE;
END_IF;

(* --- Alarm 16: RakeHeight_LL (Priority 4) --- *)
(* Description: Rake vertical stroke low-low floor collision envelope trip *)
iAlarmPriority_16 := 4;
IF (rVotedRakeHeight_Mm < rMinRakeSafetyFloorMm) THEN
    tAlarmDebounceMs_16 := tAlarmDebounceMs_16 + rPLCScanCycleTimeMs;
    IF (tAlarmDebounceMs_16 >= 100.0) THEN
        bAlarmActive_16 := TRUE;
    END_IF;
ELSE
    tAlarmDebounceMs_16 := MAX(0.0, tAlarmDebounceMs_16 - (rPLCScanCycleTimeMs * 0.5));
    IF TRUE THEN
        bAlarmActive_16 := FALSE;
        bAlarmAck_16 := FALSE;
    END_IF;
END_IF;
IF bLauterAlarmAckPB AND bAlarmActive_16 THEN
    bAlarmAck_16 := TRUE;
END_IF;

(* --- Alarm 17: RakeHeight_HH (Priority 3) --- *)
(* Description: Rake vertical stroke upper mechanical over-travel trip *)
iAlarmPriority_17 := 3;
IF (rVotedRakeHeight_Mm > rMaxRakeHeightMm) THEN
    tAlarmDebounceMs_17 := tAlarmDebounceMs_17 + rPLCScanCycleTimeMs;
    IF (tAlarmDebounceMs_17 >= 200.0) THEN
        bAlarmActive_17 := TRUE;
    END_IF;
ELSE
    tAlarmDebounceMs_17 := MAX(0.0, tAlarmDebounceMs_17 - (rPLCScanCycleTimeMs * 0.5));
    IF TRUE THEN
        bAlarmActive_17 := FALSE;
        bAlarmAck_17 := FALSE;
    END_IF;
END_IF;
IF bLauterAlarmAckPB AND bAlarmActive_17 THEN
    bAlarmAck_17 := TRUE;
END_IF;

(* --- Alarm 18: GrantLevel_HH (Priority 3) --- *)
(* Description: Gravity grant receiver buffer tank level high-high overflow *)
iAlarmPriority_18 := 3;
IF (rGrantSiphonLevel_Mm > 920.0) THEN
    tAlarmDebounceMs_18 := tAlarmDebounceMs_18 + rPLCScanCycleTimeMs;
    IF (tAlarmDebounceMs_18 >= 1000.0) THEN
        bAlarmActive_18 := TRUE;
    END_IF;
ELSE
    tAlarmDebounceMs_18 := MAX(0.0, tAlarmDebounceMs_18 - (rPLCScanCycleTimeMs * 0.5));
    IF (rGrantSiphonLevel_Mm < (920.0 - 40.0)) THEN
        bAlarmActive_18 := FALSE;
        bAlarmAck_18 := FALSE;
    END_IF;
END_IF;
IF bLauterAlarmAckPB AND bAlarmActive_18 THEN
    bAlarmAck_18 := TRUE;
END_IF;

(* --- Alarm 19: GrantLevel_LL (Priority 3) --- *)
(* Description: Gravity grant receiver buffer tank level low-low air suction *)
iAlarmPriority_19 := 3;
IF (rGrantSiphonLevel_Mm < 85.0) THEN
    tAlarmDebounceMs_19 := tAlarmDebounceMs_19 + rPLCScanCycleTimeMs;
    IF (tAlarmDebounceMs_19 >= 1200.0) THEN
        bAlarmActive_19 := TRUE;
    END_IF;
ELSE
    tAlarmDebounceMs_19 := MAX(0.0, tAlarmDebounceMs_19 - (rPLCScanCycleTimeMs * 0.5));
    IF (rGrantSiphonLevel_Mm > (85.0 + 25.0)) THEN
        bAlarmActive_19 := FALSE;
        bAlarmAck_19 := FALSE;
    END_IF;
END_IF;
IF bLauterAlarmAckPB AND bAlarmActive_19 THEN
    bAlarmAck_19 := TRUE;
END_IF;

(* --- Alarm 20: SuctionPressure_LL (Priority 4) --- *)
(* Description: Wort run-off pump suction pressure critical low vacuum collapse *)
iAlarmPriority_20 := 4;
IF (rGrantSuctionPressure_Bar < -0.38) THEN
    tAlarmDebounceMs_20 := tAlarmDebounceMs_20 + rPLCScanCycleTimeMs;
    IF (tAlarmDebounceMs_20 >= 400.0) THEN
        bAlarmActive_20 := TRUE;
    END_IF;
ELSE
    tAlarmDebounceMs_20 := MAX(0.0, tAlarmDebounceMs_20 - (rPLCScanCycleTimeMs * 0.5));
    IF (rGrantSuctionPressure_Bar > (-0.38 + 0.1)) THEN
        bAlarmActive_20 := FALSE;
        bAlarmAck_20 := FALSE;
    END_IF;
END_IF;
IF bLauterAlarmAckPB AND bAlarmActive_20 THEN
    bAlarmAck_20 := TRUE;
END_IF;

(* --- Alarm 21: SpargeSupplyPress_LL (Priority 2) --- *)
(* Description: Sparging water supply header pressure low-low *)
iAlarmPriority_21 := 2;
IF (rSpargeSupplyPressure_Bar < 1.80) THEN
    tAlarmDebounceMs_21 := tAlarmDebounceMs_21 + rPLCScanCycleTimeMs;
    IF (tAlarmDebounceMs_21 >= 2000.0) THEN
        bAlarmActive_21 := TRUE;
    END_IF;
ELSE
    tAlarmDebounceMs_21 := MAX(0.0, tAlarmDebounceMs_21 - (rPLCScanCycleTimeMs * 0.5));
    IF (rSpargeSupplyPressure_Bar > (1.80 + 0.3)) THEN
        bAlarmActive_21 := FALSE;
        bAlarmAck_21 := FALSE;
    END_IF;
END_IF;
IF bLauterAlarmAckPB AND bAlarmActive_21 THEN
    bAlarmAck_21 := TRUE;
END_IF;

(* --- Alarm 22: Ring1_DiffPress_Imbalance (Priority 2) --- *)
(* Description: Ring 1 inner manifold radial differential pressure imbalance *)
iAlarmPriority_22 := 2;
IF (ABS(rZoneDiffPress_Mbar_1 - rRing1_AvgDiffPress_Mbar) > 32.0) THEN
    tAlarmDebounceMs_22 := tAlarmDebounceMs_22 + rPLCScanCycleTimeMs;
    IF (tAlarmDebounceMs_22 >= 2500.0) THEN
        bAlarmActive_22 := TRUE;
    END_IF;
ELSE
    tAlarmDebounceMs_22 := MAX(0.0, tAlarmDebounceMs_22 - (rPLCScanCycleTimeMs * 0.5));
    IF (ABS(rZoneDiffPress_Mbar_1 - rRing1_AvgDiffPress_Mbar) < (32.0 - 6.0)) THEN
        bAlarmActive_22 := FALSE;
        bAlarmAck_22 := FALSE;
    END_IF;
END_IF;
IF bLauterAlarmAckPB AND bAlarmActive_22 THEN
    bAlarmAck_22 := TRUE;
END_IF;

(* --- Alarm 23: Ring2_DiffPress_Imbalance (Priority 2) --- *)
(* Description: Ring 2 mid manifold radial differential pressure imbalance *)
iAlarmPriority_23 := 2;
IF (ABS(rZoneDiffPress_Mbar_7 - rRing2_AvgDiffPress_Mbar) > 32.0) THEN
    tAlarmDebounceMs_23 := tAlarmDebounceMs_23 + rPLCScanCycleTimeMs;
    IF (tAlarmDebounceMs_23 >= 2500.0) THEN
        bAlarmActive_23 := TRUE;
    END_IF;
ELSE
    tAlarmDebounceMs_23 := MAX(0.0, tAlarmDebounceMs_23 - (rPLCScanCycleTimeMs * 0.5));
    IF (ABS(rZoneDiffPress_Mbar_7 - rRing2_AvgDiffPress_Mbar) < (32.0 - 6.0)) THEN
        bAlarmActive_23 := FALSE;
        bAlarmAck_23 := FALSE;
    END_IF;
END_IF;
IF bLauterAlarmAckPB AND bAlarmActive_23 THEN
    bAlarmAck_23 := TRUE;
END_IF;

(* --- Alarm 24: Ring3_DiffPress_Imbalance (Priority 2) --- *)
(* Description: Ring 3 outer manifold radial differential pressure imbalance *)
iAlarmPriority_24 := 2;
IF (ABS(rZoneDiffPress_Mbar_14 - rRing3_AvgDiffPress_Mbar) > 32.0) THEN
    tAlarmDebounceMs_24 := tAlarmDebounceMs_24 + rPLCScanCycleTimeMs;
    IF (tAlarmDebounceMs_24 >= 2500.0) THEN
        bAlarmActive_24 := TRUE;
    END_IF;
ELSE
    tAlarmDebounceMs_24 := MAX(0.0, tAlarmDebounceMs_24 - (rPLCScanCycleTimeMs * 0.5));
    IF (ABS(rZoneDiffPress_Mbar_14 - rRing3_AvgDiffPress_Mbar) < (32.0 - 6.0)) THEN
        bAlarmActive_24 := FALSE;
        bAlarmAck_24 := FALSE;
    END_IF;
END_IF;
IF bLauterAlarmAckPB AND bAlarmActive_24 THEN
    bAlarmAck_24 := TRUE;
END_IF;

(* --- Alarm 25: PlowDoor1_Fault (Priority 3) --- *)
(* Description: Spent grain discharge chute door 1 actuator position discrepancy *)
iAlarmPriority_25 := 3;
IF (bSpentGrainPlowDoor1_Cmd AND NOT bSafetyPlowGateInterlock_ChA) THEN
    tAlarmDebounceMs_25 := tAlarmDebounceMs_25 + rPLCScanCycleTimeMs;
    IF (tAlarmDebounceMs_25 >= 5000.0) THEN
        bAlarmActive_25 := TRUE;
    END_IF;
ELSE
    tAlarmDebounceMs_25 := MAX(0.0, tAlarmDebounceMs_25 - (rPLCScanCycleTimeMs * 0.5));
    IF (0.0 < (1.0 - 0.0)) THEN
        bAlarmActive_25 := FALSE;
        bAlarmAck_25 := FALSE;
    END_IF;
END_IF;
IF bLauterAlarmAckPB AND bAlarmActive_25 THEN
    bAlarmAck_25 := TRUE;
END_IF;

(* --- Alarm 26: PlowDoor2_Fault (Priority 3) --- *)
(* Description: Spent grain discharge chute door 2 actuator position discrepancy *)
iAlarmPriority_26 := 3;
IF (bSpentGrainPlowDoor2_Cmd AND NOT bSafetyPlowGateInterlock_ChB) THEN
    tAlarmDebounceMs_26 := tAlarmDebounceMs_26 + rPLCScanCycleTimeMs;
    IF (tAlarmDebounceMs_26 >= 5000.0) THEN
        bAlarmActive_26 := TRUE;
    END_IF;
ELSE
    tAlarmDebounceMs_26 := MAX(0.0, tAlarmDebounceMs_26 - (rPLCScanCycleTimeMs * 0.5));
    IF (0.0 < (1.0 - 0.0)) THEN
        bAlarmActive_26 := FALSE;
        bAlarmAck_26 := FALSE;
    END_IF;
END_IF;
IF bLauterAlarmAckPB AND bAlarmActive_26 THEN
    bAlarmAck_26 := TRUE;
END_IF;

(* --- Alarm 27: HPU_OilTemp_HH (Priority 3) --- *)
(* Description: Hydraulic power unit oil temperature high-high thermal overload *)
iAlarmPriority_27 := 3;
IF (rHydraulicHPU_OilTemp_DegC > 68.0) THEN
    tAlarmDebounceMs_27 := tAlarmDebounceMs_27 + rPLCScanCycleTimeMs;
    IF (tAlarmDebounceMs_27 >= 2000.0) THEN
        bAlarmActive_27 := TRUE;
    END_IF;
ELSE
    tAlarmDebounceMs_27 := MAX(0.0, tAlarmDebounceMs_27 - (rPLCScanCycleTimeMs * 0.5));
    IF (rHydraulicHPU_OilTemp_DegC < (68.0 - 3.0)) THEN
        bAlarmActive_27 := FALSE;
        bAlarmAck_27 := FALSE;
    END_IF;
END_IF;
IF bLauterAlarmAckPB AND bAlarmActive_27 THEN
    bAlarmAck_27 := TRUE;
END_IF;

(* --- Alarm 28: HPU_OilPressure_LL (Priority 3) --- *)
(* Description: Hydraulic power unit main pump pressure low-low hydraulic loss *)
iAlarmPriority_28 := 3;
IF (rHydraulicHPU_OilPressure_Bar < 85.0) THEN
    tAlarmDebounceMs_28 := tAlarmDebounceMs_28 + rPLCScanCycleTimeMs;
    IF (tAlarmDebounceMs_28 >= 1000.0) THEN
        bAlarmActive_28 := TRUE;
    END_IF;
ELSE
    tAlarmDebounceMs_28 := MAX(0.0, tAlarmDebounceMs_28 - (rPLCScanCycleTimeMs * 0.5));
    IF (rHydraulicHPU_OilPressure_Bar > (85.0 + 8.0)) THEN
        bAlarmActive_28 := FALSE;
        bAlarmAck_28 := FALSE;
    END_IF;
END_IF;
IF bLauterAlarmAckPB AND bAlarmActive_28 THEN
    bAlarmAck_28 := TRUE;
END_IF;

(* --- Alarm 29: TMR_Discrepancy_Latched (Priority 2) --- *)
(* Description: 2oo3 TMR sensor triad persistent discrepancy fault *)
iAlarmPriority_29 := 2;
IF (bTMR_DiffPress_Discrepancy_AB OR bTMR_DiffPress_Discrepancy_BC OR bTMR_Turbidity_Discrepancy_AB OR bTMR_SpargeTemp_Discrepancy_AB) THEN
    tAlarmDebounceMs_29 := tAlarmDebounceMs_29 + rPLCScanCycleTimeMs;
    IF (tAlarmDebounceMs_29 >= 500.0) THEN
        bAlarmActive_29 := TRUE;
    END_IF;
ELSE
    tAlarmDebounceMs_29 := MAX(0.0, tAlarmDebounceMs_29 - (rPLCScanCycleTimeMs * 0.5));
    IF (0.0 < (1.0 - 0.0)) THEN
        bAlarmActive_29 := FALSE;
        bAlarmAck_29 := FALSE;
    END_IF;
END_IF;
IF bLauterAlarmAckPB AND bAlarmActive_29 THEN
    bAlarmAck_29 := TRUE;
END_IF;

(* --- Alarm 30: LauterCycleDuration_Timeout (Priority 2) --- *)
(* Description: Lautering total batch cycle duration high warning (> 140 min) *)
iAlarmPriority_30 := 2;
IF (rLauteringDurationMinutes > 140.0) THEN
    tAlarmDebounceMs_30 := tAlarmDebounceMs_30 + rPLCScanCycleTimeMs;
    IF (tAlarmDebounceMs_30 >= 5000.0) THEN
        bAlarmActive_30 := TRUE;
    END_IF;
ELSE
    tAlarmDebounceMs_30 := MAX(0.0, tAlarmDebounceMs_30 - (rPLCScanCycleTimeMs * 0.5));
    IF (rLauteringDurationMinutes < (140.0 - 5.0)) THEN
        bAlarmActive_30 := FALSE;
        bAlarmAck_30 := FALSE;
    END_IF;
END_IF;
IF bLauterAlarmAckPB AND bAlarmActive_30 THEN
    bAlarmAck_30 := TRUE;
END_IF;

(* --- Alarm 31: SafetyInterlock_Tripped (Priority 4) --- *)
(* Description: ISO 13849-1 Cat 4 PL e dual-channel safety system trip active *)
iAlarmPriority_31 := 4;
IF (NOT bSafetySystemHealthy OR bEmergencyStopTripped) THEN
    tAlarmDebounceMs_31 := tAlarmDebounceMs_31 + rPLCScanCycleTimeMs;
    IF (tAlarmDebounceMs_31 >= 50.0) THEN
        bAlarmActive_31 := TRUE;
    END_IF;
ELSE
    tAlarmDebounceMs_31 := MAX(0.0, tAlarmDebounceMs_31 - (rPLCScanCycleTimeMs * 0.5));
    IF (0.0 < (1.0 - 0.0)) THEN
        bAlarmActive_31 := FALSE;
        bAlarmAck_31 := FALSE;
    END_IF;
END_IF;
IF bLauterAlarmAckPB AND bAlarmActive_31 THEN
    bAlarmAck_31 := TRUE;
END_IF;

(* --- Alarm 32: CIP_ChemicalHeader_Active (Priority 4) --- *)
(* Description: CIP chemical supply header energized during lautering mode *)
iAlarmPriority_32 := 4;
IF (bCIPSupplyHeaderReady AND (iPackMLState = 6) AND NOT bLauterCIPModeSelect) THEN
    tAlarmDebounceMs_32 := tAlarmDebounceMs_32 + rPLCScanCycleTimeMs;
    IF (tAlarmDebounceMs_32 >= 100.0) THEN
        bAlarmActive_32 := TRUE;
    END_IF;
ELSE
    tAlarmDebounceMs_32 := MAX(0.0, tAlarmDebounceMs_32 - (rPLCScanCycleTimeMs * 0.5));
    IF (0.0 < (1.0 - 0.0)) THEN
        bAlarmActive_32 := FALSE;
        bAlarmAck_32 := FALSE;
    END_IF;
END_IF;
IF bLauterAlarmAckPB AND bAlarmActive_32 THEN
    bAlarmAck_32 := TRUE;
END_IF;

(* -------------------------------------------------------------------------------------------------------------------- *)
(* BIT-PACKING 32 ALARMS INTO 32-BIT SCADA / DCS REGISTERS (dwAlarmWord1, dwAlarmWord2)                                 *)
(* -------------------------------------------------------------------------------------------------------------------- *)
dwAlarmWord1 := 16#00000000;
dwAlarmAckWord1 := 16#00000000;
IF bAlarmActive_1 THEN dwAlarmWord1 := dwAlarmWord1 OR SHL(DWORD#16#00000001, 0); END_IF;
IF bAlarmAck_1 THEN dwAlarmAckWord1 := dwAlarmAckWord1 OR SHL(DWORD#16#00000001, 0); END_IF;
IF bAlarmActive_2 THEN dwAlarmWord1 := dwAlarmWord1 OR SHL(DWORD#16#00000001, 1); END_IF;
IF bAlarmAck_2 THEN dwAlarmAckWord1 := dwAlarmAckWord1 OR SHL(DWORD#16#00000001, 1); END_IF;
IF bAlarmActive_3 THEN dwAlarmWord1 := dwAlarmWord1 OR SHL(DWORD#16#00000001, 2); END_IF;
IF bAlarmAck_3 THEN dwAlarmAckWord1 := dwAlarmAckWord1 OR SHL(DWORD#16#00000001, 2); END_IF;
IF bAlarmActive_4 THEN dwAlarmWord1 := dwAlarmWord1 OR SHL(DWORD#16#00000001, 3); END_IF;
IF bAlarmAck_4 THEN dwAlarmAckWord1 := dwAlarmAckWord1 OR SHL(DWORD#16#00000001, 3); END_IF;
IF bAlarmActive_5 THEN dwAlarmWord1 := dwAlarmWord1 OR SHL(DWORD#16#00000001, 4); END_IF;
IF bAlarmAck_5 THEN dwAlarmAckWord1 := dwAlarmAckWord1 OR SHL(DWORD#16#00000001, 4); END_IF;
IF bAlarmActive_6 THEN dwAlarmWord1 := dwAlarmWord1 OR SHL(DWORD#16#00000001, 5); END_IF;
IF bAlarmAck_6 THEN dwAlarmAckWord1 := dwAlarmAckWord1 OR SHL(DWORD#16#00000001, 5); END_IF;
IF bAlarmActive_7 THEN dwAlarmWord1 := dwAlarmWord1 OR SHL(DWORD#16#00000001, 6); END_IF;
IF bAlarmAck_7 THEN dwAlarmAckWord1 := dwAlarmAckWord1 OR SHL(DWORD#16#00000001, 6); END_IF;
IF bAlarmActive_8 THEN dwAlarmWord1 := dwAlarmWord1 OR SHL(DWORD#16#00000001, 7); END_IF;
IF bAlarmAck_8 THEN dwAlarmAckWord1 := dwAlarmAckWord1 OR SHL(DWORD#16#00000001, 7); END_IF;
IF bAlarmActive_9 THEN dwAlarmWord1 := dwAlarmWord1 OR SHL(DWORD#16#00000001, 8); END_IF;
IF bAlarmAck_9 THEN dwAlarmAckWord1 := dwAlarmAckWord1 OR SHL(DWORD#16#00000001, 8); END_IF;
IF bAlarmActive_10 THEN dwAlarmWord1 := dwAlarmWord1 OR SHL(DWORD#16#00000001, 9); END_IF;
IF bAlarmAck_10 THEN dwAlarmAckWord1 := dwAlarmAckWord1 OR SHL(DWORD#16#00000001, 9); END_IF;
IF bAlarmActive_11 THEN dwAlarmWord1 := dwAlarmWord1 OR SHL(DWORD#16#00000001, 10); END_IF;
IF bAlarmAck_11 THEN dwAlarmAckWord1 := dwAlarmAckWord1 OR SHL(DWORD#16#00000001, 10); END_IF;
IF bAlarmActive_12 THEN dwAlarmWord1 := dwAlarmWord1 OR SHL(DWORD#16#00000001, 11); END_IF;
IF bAlarmAck_12 THEN dwAlarmAckWord1 := dwAlarmAckWord1 OR SHL(DWORD#16#00000001, 11); END_IF;
IF bAlarmActive_13 THEN dwAlarmWord1 := dwAlarmWord1 OR SHL(DWORD#16#00000001, 12); END_IF;
IF bAlarmAck_13 THEN dwAlarmAckWord1 := dwAlarmAckWord1 OR SHL(DWORD#16#00000001, 12); END_IF;
IF bAlarmActive_14 THEN dwAlarmWord1 := dwAlarmWord1 OR SHL(DWORD#16#00000001, 13); END_IF;
IF bAlarmAck_14 THEN dwAlarmAckWord1 := dwAlarmAckWord1 OR SHL(DWORD#16#00000001, 13); END_IF;
IF bAlarmActive_15 THEN dwAlarmWord1 := dwAlarmWord1 OR SHL(DWORD#16#00000001, 14); END_IF;
IF bAlarmAck_15 THEN dwAlarmAckWord1 := dwAlarmAckWord1 OR SHL(DWORD#16#00000001, 14); END_IF;
IF bAlarmActive_16 THEN dwAlarmWord1 := dwAlarmWord1 OR SHL(DWORD#16#00000001, 15); END_IF;
IF bAlarmAck_16 THEN dwAlarmAckWord1 := dwAlarmAckWord1 OR SHL(DWORD#16#00000001, 15); END_IF;

dwAlarmWord2 := 16#00000000;
dwAlarmAckWord2 := 16#00000000;
IF bAlarmActive_17 THEN dwAlarmWord2 := dwAlarmWord2 OR SHL(DWORD#16#00000001, 0); END_IF;
IF bAlarmAck_17 THEN dwAlarmAckWord2 := dwAlarmAckWord2 OR SHL(DWORD#16#00000001, 0); END_IF;
IF bAlarmActive_18 THEN dwAlarmWord2 := dwAlarmWord2 OR SHL(DWORD#16#00000001, 1); END_IF;
IF bAlarmAck_18 THEN dwAlarmAckWord2 := dwAlarmAckWord2 OR SHL(DWORD#16#00000001, 1); END_IF;
IF bAlarmActive_19 THEN dwAlarmWord2 := dwAlarmWord2 OR SHL(DWORD#16#00000001, 2); END_IF;
IF bAlarmAck_19 THEN dwAlarmAckWord2 := dwAlarmAckWord2 OR SHL(DWORD#16#00000001, 2); END_IF;
IF bAlarmActive_20 THEN dwAlarmWord2 := dwAlarmWord2 OR SHL(DWORD#16#00000001, 3); END_IF;
IF bAlarmAck_20 THEN dwAlarmAckWord2 := dwAlarmAckWord2 OR SHL(DWORD#16#00000001, 3); END_IF;
IF bAlarmActive_21 THEN dwAlarmWord2 := dwAlarmWord2 OR SHL(DWORD#16#00000001, 4); END_IF;
IF bAlarmAck_21 THEN dwAlarmAckWord2 := dwAlarmAckWord2 OR SHL(DWORD#16#00000001, 4); END_IF;
IF bAlarmActive_22 THEN dwAlarmWord2 := dwAlarmWord2 OR SHL(DWORD#16#00000001, 5); END_IF;
IF bAlarmAck_22 THEN dwAlarmAckWord2 := dwAlarmAckWord2 OR SHL(DWORD#16#00000001, 5); END_IF;
IF bAlarmActive_23 THEN dwAlarmWord2 := dwAlarmWord2 OR SHL(DWORD#16#00000001, 6); END_IF;
IF bAlarmAck_23 THEN dwAlarmAckWord2 := dwAlarmAckWord2 OR SHL(DWORD#16#00000001, 6); END_IF;
IF bAlarmActive_24 THEN dwAlarmWord2 := dwAlarmWord2 OR SHL(DWORD#16#00000001, 7); END_IF;
IF bAlarmAck_24 THEN dwAlarmAckWord2 := dwAlarmAckWord2 OR SHL(DWORD#16#00000001, 7); END_IF;
IF bAlarmActive_25 THEN dwAlarmWord2 := dwAlarmWord2 OR SHL(DWORD#16#00000001, 8); END_IF;
IF bAlarmAck_25 THEN dwAlarmAckWord2 := dwAlarmAckWord2 OR SHL(DWORD#16#00000001, 8); END_IF;
IF bAlarmActive_26 THEN dwAlarmWord2 := dwAlarmWord2 OR SHL(DWORD#16#00000001, 9); END_IF;
IF bAlarmAck_26 THEN dwAlarmAckWord2 := dwAlarmAckWord2 OR SHL(DWORD#16#00000001, 9); END_IF;
IF bAlarmActive_27 THEN dwAlarmWord2 := dwAlarmWord2 OR SHL(DWORD#16#00000001, 10); END_IF;
IF bAlarmAck_27 THEN dwAlarmAckWord2 := dwAlarmAckWord2 OR SHL(DWORD#16#00000001, 10); END_IF;
IF bAlarmActive_28 THEN dwAlarmWord2 := dwAlarmWord2 OR SHL(DWORD#16#00000001, 11); END_IF;
IF bAlarmAck_28 THEN dwAlarmAckWord2 := dwAlarmAckWord2 OR SHL(DWORD#16#00000001, 11); END_IF;
IF bAlarmActive_29 THEN dwAlarmWord2 := dwAlarmWord2 OR SHL(DWORD#16#00000001, 12); END_IF;
IF bAlarmAck_29 THEN dwAlarmAckWord2 := dwAlarmAckWord2 OR SHL(DWORD#16#00000001, 12); END_IF;
IF bAlarmActive_30 THEN dwAlarmWord2 := dwAlarmWord2 OR SHL(DWORD#16#00000001, 13); END_IF;
IF bAlarmAck_30 THEN dwAlarmAckWord2 := dwAlarmAckWord2 OR SHL(DWORD#16#00000001, 13); END_IF;
IF bAlarmActive_31 THEN dwAlarmWord2 := dwAlarmWord2 OR SHL(DWORD#16#00000001, 14); END_IF;
IF bAlarmAck_31 THEN dwAlarmAckWord2 := dwAlarmAckWord2 OR SHL(DWORD#16#00000001, 14); END_IF;
IF bAlarmActive_32 THEN dwAlarmWord2 := dwAlarmWord2 OR SHL(DWORD#16#00000001, 15); END_IF;
IF bAlarmAck_32 THEN dwAlarmAckWord2 := dwAlarmAckWord2 OR SHL(DWORD#16#00000001, 15); END_IF;

(* ==================================================================================================================== *)
(* PHASE 6: SAFETY INSTRUMENTED SYSTEM (SIS / SIF) ISO 13849-1 CATEGORY 4 PL e INTERLOCKS                               *)
(* ==================================================================================================================== *)

(* --- SIF: Vessel Manway Safety Hatch Dual-Channel Circuit --- *)
bSafety_ManwayCover_ChA_Filtered := bSafetyManwayCover_ChA;
bSafety_ManwayCover_ChB_Filtered := bSafetyManwayCover_ChB;
IF (bSafety_ManwayCover_ChA_Filtered <> bSafety_ManwayCover_ChB_Filtered) THEN
    tSafety_ManwayCover_DiscTimerMs := tSafety_ManwayCover_DiscTimerMs + rPLCScanCycleTimeMs;
    IF (tSafety_ManwayCover_DiscTimerMs >= 40.0) THEN
        bSafety_ManwayCover_DiscrepancyFault := TRUE;
        bSafety_ManwayCover_TripLatch := TRUE;
    END_IF;
ELSE
    tSafety_ManwayCover_DiscTimerMs := 0.0;
END_IF;
IF (NOT bSafety_ManwayCover_ChA_Filtered OR NOT bSafety_ManwayCover_ChB_Filtered) THEN
    bSafety_ManwayCover_TripLatch := TRUE;
END_IF;
IF bLauterClearPB AND bSafety_ManwayCover_ChA_Filtered AND bSafety_ManwayCover_ChB_Filtered AND (tSafety_ManwayCover_DiscTimerMs = 0.0) THEN
    bSafety_ManwayCover_TripLatch := FALSE;
    bSafety_ManwayCover_DiscrepancyFault := FALSE;
END_IF;

(* --- SIF: Brewhouse Operator Emergency Stop Dual-Channel Pushbuttons --- *)
bSafety_EStop_ChA_Filtered := bSafetyEStop_ChA;
bSafety_EStop_ChB_Filtered := bSafetyEStop_ChB;
IF (bSafety_EStop_ChA_Filtered <> bSafety_EStop_ChB_Filtered) THEN
    tSafety_EStop_DiscTimerMs := tSafety_EStop_DiscTimerMs + rPLCScanCycleTimeMs;
    IF (tSafety_EStop_DiscTimerMs >= 20.0) THEN
        bSafety_EStop_DiscrepancyFault := TRUE;
        bSafety_EStop_TripLatch := TRUE;
    END_IF;
ELSE
    tSafety_EStop_DiscTimerMs := 0.0;
END_IF;
IF (NOT bSafety_EStop_ChA_Filtered OR NOT bSafety_EStop_ChB_Filtered) THEN
    bSafety_EStop_TripLatch := TRUE;
END_IF;
IF bLauterClearPB AND bSafety_EStop_ChA_Filtered AND bSafety_EStop_ChB_Filtered AND (tSafety_EStop_DiscTimerMs = 0.0) THEN
    bSafety_EStop_TripLatch := FALSE;
    bSafety_EStop_DiscrepancyFault := FALSE;
END_IF;

(* --- SIF: Rake Drive Planetary Gearbox Safe Zero-Speed Relay --- *)
bSafety_RakeZeroSpeed_ChA_Filtered := bSafetyRakeZeroSpeed_ChA;
bSafety_RakeZeroSpeed_ChB_Filtered := bSafetyRakeZeroSpeed_ChB;
IF (bSafety_RakeZeroSpeed_ChA_Filtered <> bSafety_RakeZeroSpeed_ChB_Filtered) THEN
    tSafety_RakeZeroSpeed_DiscTimerMs := tSafety_RakeZeroSpeed_DiscTimerMs + rPLCScanCycleTimeMs;
    IF (tSafety_RakeZeroSpeed_DiscTimerMs >= 50.0) THEN
        bSafety_RakeZeroSpeed_DiscrepancyFault := TRUE;
        bSafety_RakeZeroSpeed_TripLatch := TRUE;
    END_IF;
ELSE
    tSafety_RakeZeroSpeed_DiscTimerMs := 0.0;
END_IF;
IF (NOT bSafety_RakeZeroSpeed_ChA_Filtered OR NOT bSafety_RakeZeroSpeed_ChB_Filtered) THEN
    bSafety_RakeZeroSpeed_TripLatch := TRUE;
END_IF;
IF bLauterClearPB AND bSafety_RakeZeroSpeed_ChA_Filtered AND bSafety_RakeZeroSpeed_ChB_Filtered AND (tSafety_RakeZeroSpeed_DiscTimerMs = 0.0) THEN
    bSafety_RakeZeroSpeed_TripLatch := FALSE;
    bSafety_RakeZeroSpeed_DiscrepancyFault := FALSE;
END_IF;

(* --- SIF: CIP Chemical Block-and-Bleed Physical Swing Elbow --- *)
bSafety_CIPIsolation_ChA_Filtered := bSafetyCIPIsolation_ChA;
bSafety_CIPIsolation_ChB_Filtered := bSafetyCIPIsolation_ChB;
IF (bSafety_CIPIsolation_ChA_Filtered <> bSafety_CIPIsolation_ChB_Filtered) THEN
    tSafety_CIPIsolation_DiscTimerMs := tSafety_CIPIsolation_DiscTimerMs + rPLCScanCycleTimeMs;
    IF (tSafety_CIPIsolation_DiscTimerMs >= 60.0) THEN
        bSafety_CIPIsolation_DiscrepancyFault := TRUE;
        bSafety_CIPIsolation_TripLatch := TRUE;
    END_IF;
ELSE
    tSafety_CIPIsolation_DiscTimerMs := 0.0;
END_IF;
IF (NOT bSafety_CIPIsolation_ChA_Filtered OR NOT bSafety_CIPIsolation_ChB_Filtered) THEN
    bSafety_CIPIsolation_TripLatch := TRUE;
END_IF;
IF bLauterClearPB AND bSafety_CIPIsolation_ChA_Filtered AND bSafety_CIPIsolation_ChB_Filtered AND (tSafety_CIPIsolation_DiscTimerMs = 0.0) THEN
    bSafety_CIPIsolation_TripLatch := FALSE;
    bSafety_CIPIsolation_DiscrepancyFault := FALSE;
END_IF;

(* --- SIF: Spent Grain Chute Pneumatic Door Safety Switches --- *)
bSafety_PlowGateInterlock_ChA_Filtered := bSafetyPlowGateInterlock_ChA;
bSafety_PlowGateInterlock_ChB_Filtered := bSafetyPlowGateInterlock_ChB;
IF (bSafety_PlowGateInterlock_ChA_Filtered <> bSafety_PlowGateInterlock_ChB_Filtered) THEN
    tSafety_PlowGateInterlock_DiscTimerMs := tSafety_PlowGateInterlock_DiscTimerMs + rPLCScanCycleTimeMs;
    IF (tSafety_PlowGateInterlock_DiscTimerMs >= 50.0) THEN
        bSafety_PlowGateInterlock_DiscrepancyFault := TRUE;
        bSafety_PlowGateInterlock_TripLatch := TRUE;
    END_IF;
ELSE
    tSafety_PlowGateInterlock_DiscTimerMs := 0.0;
END_IF;
IF (NOT bSafety_PlowGateInterlock_ChA_Filtered OR NOT bSafety_PlowGateInterlock_ChB_Filtered) THEN
    bSafety_PlowGateInterlock_TripLatch := TRUE;
END_IF;
IF bLauterClearPB AND bSafety_PlowGateInterlock_ChA_Filtered AND bSafety_PlowGateInterlock_ChB_Filtered AND (tSafety_PlowGateInterlock_DiscTimerMs = 0.0) THEN
    bSafety_PlowGateInterlock_TripLatch := FALSE;
    bSafety_PlowGateInterlock_DiscrepancyFault := FALSE;
END_IF;

(* --- SIF: Hydraulic Rake Cylinder Safety Lowering Dump Valve --- *)
bSafety_HydraulicDump_ChA_Filtered := bSafetyHydraulicDump_ChA;
bSafety_HydraulicDump_ChB_Filtered := bSafetyHydraulicDump_ChB;
IF (bSafety_HydraulicDump_ChA_Filtered <> bSafety_HydraulicDump_ChB_Filtered) THEN
    tSafety_HydraulicDump_DiscTimerMs := tSafety_HydraulicDump_DiscTimerMs + rPLCScanCycleTimeMs;
    IF (tSafety_HydraulicDump_DiscTimerMs >= 40.0) THEN
        bSafety_HydraulicDump_DiscrepancyFault := TRUE;
        bSafety_HydraulicDump_TripLatch := TRUE;
    END_IF;
ELSE
    tSafety_HydraulicDump_DiscTimerMs := 0.0;
END_IF;
IF (NOT bSafety_HydraulicDump_ChA_Filtered OR NOT bSafety_HydraulicDump_ChB_Filtered) THEN
    bSafety_HydraulicDump_TripLatch := TRUE;
END_IF;
IF bLauterClearPB AND bSafety_HydraulicDump_ChA_Filtered AND bSafety_HydraulicDump_ChB_Filtered AND (tSafety_HydraulicDump_DiscTimerMs = 0.0) THEN
    bSafety_HydraulicDump_TripLatch := FALSE;
    bSafety_HydraulicDump_DiscrepancyFault := FALSE;
END_IF;

(* --- Critical False-Bottom Anti-Collapse Vacuum Trip (SIF-LT-07) --- *)
IF (rVotedDiffPress_Mbar >= rMaxAllowedBedDiffPressMbar) OR (rGrantSuctionPressure_Bar <= -0.42) THEN
    bCriticalBedVacuumTrip := TRUE;
    (* Instantaneous actuator emergency safe state cut *)
    rWortRunoffPumpVFD_Pct := 0.0;
    rMasterRunoffThrottlingValve_Pct := 0.0;
    bGravitySiphonDecoupleActive := TRUE; (* Open gravity relief *)
END_IF;
IF bLauterClearPB AND (rVotedDiffPress_Mbar < (rRecipeMaxDifferentialPressMbar * 0.70)) AND (rGrantSuctionPressure_Bar > -0.15) THEN
    bCriticalBedVacuumTrip := FALSE;
END_IF;

(* Master Safety System Trip Evaluation & Interlock Summary *)
bEmergencyStopTripped := bSafety_EStop_TripLatch;
bSafetyMasterTripLatch := bSafety_ManwayCover_TripLatch OR
                          bSafety_EStop_TripLatch OR
                          bSafety_CIPIsolation_TripLatch OR
                          bSafety_HydraulicDump_TripLatch OR
                          bCriticalBedVacuumTrip;

bSafetySystemHealthy := NOT bSafetyMasterTripLatch AND
                        NOT bSafety_ManwayCover_DiscrepancyFault AND
                        NOT bSafety_EStop_DiscrepancyFault AND
                        NOT bSafety_RakeZeroSpeed_DiscrepancyFault AND
                        NOT bSafety_CIPIsolation_DiscrepancyFault AND
                        NOT bSafety_PlowGateInterlock_DiscrepancyFault AND
                        NOT bSafety_HydraulicDump_DiscrepancyFault;

IF NOT bSafetySystemHealthy THEN
    (* Hard PL e Interlock Cut: De-energize all motion, heating and pumping *)
    rWortRunoffPumpVFD_Pct := 0.0;
    rHydraulicRakeLiftServo_Pct := 0.0;
    rRakeDriveSpeedSP_Rpm := 0.0;
    bRakeDriveForwardRunCmd := FALSE;
    bRakeDriveReverseRotationCmd := FALSE;
    rSpargeSteamValve_Pct := 0.0;
    rSpargeColdTrimValve_Pct := 0.0;
    rSpargeWaterFlowSP_M3H := 0.0;
    bVorlaufRecircValveCmd := FALSE;
    bKettleTransferValveCmd := FALSE;
    bCIPSupplyValveCmd := FALSE;
END_IF;

(* ==================================================================================================================== *)
(* PHASE 7: 32-BIT BIT-PACKED INDUSTRIAL TELEMETRY, DIAGNOSTICS & ROLLING 50-BREW SPC Cpk ENGINE                        *)
(* ==================================================================================================================== *)

(* Step 7.1: SCADA 32-Bit Status Words Bit-Packing *)
dwTelemetryWord1 := 16#00000000;
dwTelemetryWord1 := dwTelemetryWord1 OR SHL(INT_TO_DWORD(iPackMLState), 0);
dwTelemetryWord1 := dwTelemetryWord1 OR SHL(INT_TO_DWORD(iLauterSubPhase), 8);
IF bLauterTunReady THEN dwTelemetryWord1 := dwTelemetryWord1 OR 16#00010000; END_IF;
IF bLauterTunRunning THEN dwTelemetryWord1 := dwTelemetryWord1 OR 16#00020000; END_IF;
IF bLauterTunComplete THEN dwTelemetryWord1 := dwTelemetryWord1 OR 16#00040000; END_IF;
IF bLauterTunAborted THEN dwTelemetryWord1 := dwTelemetryWord1 OR 16#00080000; END_IF;
IF bLauterTunHeld THEN dwTelemetryWord1 := dwTelemetryWord1 OR 16#00100000; END_IF;
IF bSafetySystemHealthy THEN dwTelemetryWord1 := dwTelemetryWord1 OR 16#00200000; END_IF;
IF bEmergencyStopTripped THEN dwTelemetryWord1 := dwTelemetryWord1 OR 16#00400000; END_IF;
IF bGravitySiphonDecoupleActive THEN dwTelemetryWord1 := dwTelemetryWord1 OR 16#00800000; END_IF;
IF bRakeGrainFluffingProfileActive THEN dwTelemetryWord1 := dwTelemetryWord1 OR 16#01000000; END_IF;
IF bPlowSequenceActive THEN dwTelemetryWord1 := dwTelemetryWord1 OR 16#02000000; END_IF;

dwTelemetryWord2 := 16#00000000;
IF (rWortRunoffPumpVFD_Pct > 1.0) THEN dwTelemetryWord2 := dwTelemetryWord2 OR 16#00000001; END_IF;
IF (rMasterRunoffThrottlingValve_Pct > 5.0) THEN dwTelemetryWord2 := dwTelemetryWord2 OR 16#00000002; END_IF;
IF bVorlaufRecircValveCmd THEN dwTelemetryWord2 := dwTelemetryWord2 OR 16#00000004; END_IF;
IF bKettleTransferValveCmd THEN dwTelemetryWord2 := dwTelemetryWord2 OR 16#00000008; END_IF;
IF bWortUnderletPrefillValveCmd THEN dwTelemetryWord2 := dwTelemetryWord2 OR 16#00000010; END_IF;
IF bRakeDriveForwardRunCmd THEN dwTelemetryWord2 := dwTelemetryWord2 OR 16#00000020; END_IF;
IF bRakeDriveReverseRotationCmd THEN dwTelemetryWord2 := dwTelemetryWord2 OR 16#00000040; END_IF;
IF bSpargeSprayRing1_InnerCmd THEN dwTelemetryWord2 := dwTelemetryWord2 OR 16#00000080; END_IF;
IF bSpargeSprayRing2_MidCmd THEN dwTelemetryWord2 := dwTelemetryWord2 OR 16#00000100; END_IF;
IF bSpargeSprayRing3_OuterCmd THEN dwTelemetryWord2 := dwTelemetryWord2 OR 16#00000200; END_IF;
IF bSpentGrainPlowDoor1_Cmd THEN dwTelemetryWord2 := dwTelemetryWord2 OR 16#00000400; END_IF;
IF bSpentGrainPlowDoor2_Cmd THEN dwTelemetryWord2 := dwTelemetryWord2 OR 16#00000800; END_IF;
IF bSpentGrainSiloConveyorPermissive THEN dwTelemetryWord2 := dwTelemetryWord2 OR 16#00001000; END_IF;
IF bCIPSupplyValveCmd THEN dwTelemetryWord2 := dwTelemetryWord2 OR 16#00002000; END_IF;
IF bCIPUnderletFlushValveCmd THEN dwTelemetryWord2 := dwTelemetryWord2 OR 16#00004000; END_IF;
IF bCIPRotarySprayHeadCmd THEN dwTelemetryWord2 := dwTelemetryWord2 OR 16#00008000; END_IF;

dwTelemetryWord3 := 16#00000000; (* 2oo3 TMR Health Bitfield *)
dwTelemetryWord3 := dwTelemetryWord3 OR SHL(INT_TO_DWORD(iTMR_DiffPress_HealthStatus), 0);
dwTelemetryWord3 := dwTelemetryWord3 OR SHL(INT_TO_DWORD(iTMR_SpargeTemp_HealthStatus), 3);
dwTelemetryWord3 := dwTelemetryWord3 OR SHL(INT_TO_DWORD(iTMR_RunoffFlow_HealthStatus), 6);
dwTelemetryWord3 := dwTelemetryWord3 OR SHL(INT_TO_DWORD(iTMR_Turbidity_HealthStatus), 9);
dwTelemetryWord3 := dwTelemetryWord3 OR SHL(INT_TO_DWORD(iTMR_RakeHeight_HealthStatus), 12);
dwTelemetryWord3 := dwTelemetryWord3 OR SHL(INT_TO_DWORD(iTMR_RakeSpeed_HealthStatus), 15);
dwTelemetryWord3 := dwTelemetryWord3 OR SHL(INT_TO_DWORD(iTMR_HydraulicPress_HealthStatus), 18);
dwTelemetryWord3 := dwTelemetryWord3 OR SHL(INT_TO_DWORD(iTMR_WortExtract_HealthStatus), 21);

dwTelemetryWord4 := 16#00000000; (* 18-Zone Manifold Isolation Flags *)
IF bZoneIsolatedFlag_1 THEN dwTelemetryWord4 := dwTelemetryWord4 OR SHL(DWORD#16#00000001, 0); END_IF;
IF bZoneIsolatedFlag_2 THEN dwTelemetryWord4 := dwTelemetryWord4 OR SHL(DWORD#16#00000001, 1); END_IF;
IF bZoneIsolatedFlag_3 THEN dwTelemetryWord4 := dwTelemetryWord4 OR SHL(DWORD#16#00000001, 2); END_IF;
IF bZoneIsolatedFlag_4 THEN dwTelemetryWord4 := dwTelemetryWord4 OR SHL(DWORD#16#00000001, 3); END_IF;
IF bZoneIsolatedFlag_5 THEN dwTelemetryWord4 := dwTelemetryWord4 OR SHL(DWORD#16#00000001, 4); END_IF;
IF bZoneIsolatedFlag_6 THEN dwTelemetryWord4 := dwTelemetryWord4 OR SHL(DWORD#16#00000001, 5); END_IF;
IF bZoneIsolatedFlag_7 THEN dwTelemetryWord4 := dwTelemetryWord4 OR SHL(DWORD#16#00000001, 6); END_IF;
IF bZoneIsolatedFlag_8 THEN dwTelemetryWord4 := dwTelemetryWord4 OR SHL(DWORD#16#00000001, 7); END_IF;
IF bZoneIsolatedFlag_9 THEN dwTelemetryWord4 := dwTelemetryWord4 OR SHL(DWORD#16#00000001, 8); END_IF;
IF bZoneIsolatedFlag_10 THEN dwTelemetryWord4 := dwTelemetryWord4 OR SHL(DWORD#16#00000001, 9); END_IF;
IF bZoneIsolatedFlag_11 THEN dwTelemetryWord4 := dwTelemetryWord4 OR SHL(DWORD#16#00000001, 10); END_IF;
IF bZoneIsolatedFlag_12 THEN dwTelemetryWord4 := dwTelemetryWord4 OR SHL(DWORD#16#00000001, 11); END_IF;
IF bZoneIsolatedFlag_13 THEN dwTelemetryWord4 := dwTelemetryWord4 OR SHL(DWORD#16#00000001, 12); END_IF;
IF bZoneIsolatedFlag_14 THEN dwTelemetryWord4 := dwTelemetryWord4 OR SHL(DWORD#16#00000001, 13); END_IF;
IF bZoneIsolatedFlag_15 THEN dwTelemetryWord4 := dwTelemetryWord4 OR SHL(DWORD#16#00000001, 14); END_IF;
IF bZoneIsolatedFlag_16 THEN dwTelemetryWord4 := dwTelemetryWord4 OR SHL(DWORD#16#00000001, 15); END_IF;
IF bZoneIsolatedFlag_17 THEN dwTelemetryWord4 := dwTelemetryWord4 OR SHL(DWORD#16#00000001, 16); END_IF;
IF bZoneIsolatedFlag_18 THEN dwTelemetryWord4 := dwTelemetryWord4 OR SHL(DWORD#16#00000001, 17); END_IF;

(* Step 7.2: Overall Brewhouse Malt Extract Recovery Efficiency Calculation *)
IF (rRecipeGristMassKg > 1000.0) AND (rAccumulatedRunoffVolume_HL > 10.0) THEN
    (* Total extract mass recovered = Volume * 100 * Density(Plato) * Plato / 100 *)
    rCalculatedExtractRecovery_Pct := ((rAccumulatedRunoffVolume_HL * 100.0 * (1.0 + (0.004 * rVotedWortExtract_Plato)) * (rVotedWortExtract_Plato * 0.01)) / (rRecipeGristMassKg * 0.785)) * 100.0;
    IF (rCalculatedExtractRecovery_Pct < 40.0) THEN rCalculatedExtractRecovery_Pct := 40.0; END_IF;
    IF (rCalculatedExtractRecovery_Pct > 98.0) THEN rCalculatedExtractRecovery_Pct := 98.0; END_IF;
ELSE
    rCalculatedExtractRecovery_Pct := 0.0;
END_IF;

(* Step 7.3: Rolling 50-Brew Statistical Process Control (SPC) Cpk Engine *)
IF (iPackMLState = 16) AND (iLauterSubPhasePrevious <> 16) THEN
    (* Batch completion edge detected: Push newest brew metrics into rolling 50-brew historical array *)
    iSPC_BrewCounter := iSPC_BrewCounter + 1;
    rSPC_TurbidityHistory_50 := rSPC_TurbidityHistory_49;
    rSPC_DurationHistory_50 := rSPC_DurationHistory_49;
    rSPC_ExtractYieldHistory_50 := rSPC_ExtractYieldHistory_49;
    rSPC_TurbidityHistory_49 := rSPC_TurbidityHistory_48;
    rSPC_DurationHistory_49 := rSPC_DurationHistory_48;
    rSPC_ExtractYieldHistory_49 := rSPC_ExtractYieldHistory_48;
    rSPC_TurbidityHistory_48 := rSPC_TurbidityHistory_47;
    rSPC_DurationHistory_48 := rSPC_DurationHistory_47;
    rSPC_ExtractYieldHistory_48 := rSPC_ExtractYieldHistory_47;
    rSPC_TurbidityHistory_47 := rSPC_TurbidityHistory_46;
    rSPC_DurationHistory_47 := rSPC_DurationHistory_46;
    rSPC_ExtractYieldHistory_47 := rSPC_ExtractYieldHistory_46;
    rSPC_TurbidityHistory_46 := rSPC_TurbidityHistory_45;
    rSPC_DurationHistory_46 := rSPC_DurationHistory_45;
    rSPC_ExtractYieldHistory_46 := rSPC_ExtractYieldHistory_45;
    rSPC_TurbidityHistory_45 := rSPC_TurbidityHistory_44;
    rSPC_DurationHistory_45 := rSPC_DurationHistory_44;
    rSPC_ExtractYieldHistory_45 := rSPC_ExtractYieldHistory_44;
    rSPC_TurbidityHistory_44 := rSPC_TurbidityHistory_43;
    rSPC_DurationHistory_44 := rSPC_DurationHistory_43;
    rSPC_ExtractYieldHistory_44 := rSPC_ExtractYieldHistory_43;
    rSPC_TurbidityHistory_43 := rSPC_TurbidityHistory_42;
    rSPC_DurationHistory_43 := rSPC_DurationHistory_42;
    rSPC_ExtractYieldHistory_43 := rSPC_ExtractYieldHistory_42;
    rSPC_TurbidityHistory_42 := rSPC_TurbidityHistory_41;
    rSPC_DurationHistory_42 := rSPC_DurationHistory_41;
    rSPC_ExtractYieldHistory_42 := rSPC_ExtractYieldHistory_41;
    rSPC_TurbidityHistory_41 := rSPC_TurbidityHistory_40;
    rSPC_DurationHistory_41 := rSPC_DurationHistory_40;
    rSPC_ExtractYieldHistory_41 := rSPC_ExtractYieldHistory_40;
    rSPC_TurbidityHistory_40 := rSPC_TurbidityHistory_39;
    rSPC_DurationHistory_40 := rSPC_DurationHistory_39;
    rSPC_ExtractYieldHistory_40 := rSPC_ExtractYieldHistory_39;
    rSPC_TurbidityHistory_39 := rSPC_TurbidityHistory_38;
    rSPC_DurationHistory_39 := rSPC_DurationHistory_38;
    rSPC_ExtractYieldHistory_39 := rSPC_ExtractYieldHistory_38;
    rSPC_TurbidityHistory_38 := rSPC_TurbidityHistory_37;
    rSPC_DurationHistory_38 := rSPC_DurationHistory_37;
    rSPC_ExtractYieldHistory_38 := rSPC_ExtractYieldHistory_37;
    rSPC_TurbidityHistory_37 := rSPC_TurbidityHistory_36;
    rSPC_DurationHistory_37 := rSPC_DurationHistory_36;
    rSPC_ExtractYieldHistory_37 := rSPC_ExtractYieldHistory_36;
    rSPC_TurbidityHistory_36 := rSPC_TurbidityHistory_35;
    rSPC_DurationHistory_36 := rSPC_DurationHistory_35;
    rSPC_ExtractYieldHistory_36 := rSPC_ExtractYieldHistory_35;
    rSPC_TurbidityHistory_35 := rSPC_TurbidityHistory_34;
    rSPC_DurationHistory_35 := rSPC_DurationHistory_34;
    rSPC_ExtractYieldHistory_35 := rSPC_ExtractYieldHistory_34;
    rSPC_TurbidityHistory_34 := rSPC_TurbidityHistory_33;
    rSPC_DurationHistory_34 := rSPC_DurationHistory_33;
    rSPC_ExtractYieldHistory_34 := rSPC_ExtractYieldHistory_33;
    rSPC_TurbidityHistory_33 := rSPC_TurbidityHistory_32;
    rSPC_DurationHistory_33 := rSPC_DurationHistory_32;
    rSPC_ExtractYieldHistory_33 := rSPC_ExtractYieldHistory_32;
    rSPC_TurbidityHistory_32 := rSPC_TurbidityHistory_31;
    rSPC_DurationHistory_32 := rSPC_DurationHistory_31;
    rSPC_ExtractYieldHistory_32 := rSPC_ExtractYieldHistory_31;
    rSPC_TurbidityHistory_31 := rSPC_TurbidityHistory_30;
    rSPC_DurationHistory_31 := rSPC_DurationHistory_30;
    rSPC_ExtractYieldHistory_31 := rSPC_ExtractYieldHistory_30;
    rSPC_TurbidityHistory_30 := rSPC_TurbidityHistory_29;
    rSPC_DurationHistory_30 := rSPC_DurationHistory_29;
    rSPC_ExtractYieldHistory_30 := rSPC_ExtractYieldHistory_29;
    rSPC_TurbidityHistory_29 := rSPC_TurbidityHistory_28;
    rSPC_DurationHistory_29 := rSPC_DurationHistory_28;
    rSPC_ExtractYieldHistory_29 := rSPC_ExtractYieldHistory_28;
    rSPC_TurbidityHistory_28 := rSPC_TurbidityHistory_27;
    rSPC_DurationHistory_28 := rSPC_DurationHistory_27;
    rSPC_ExtractYieldHistory_28 := rSPC_ExtractYieldHistory_27;
    rSPC_TurbidityHistory_27 := rSPC_TurbidityHistory_26;
    rSPC_DurationHistory_27 := rSPC_DurationHistory_26;
    rSPC_ExtractYieldHistory_27 := rSPC_ExtractYieldHistory_26;
    rSPC_TurbidityHistory_26 := rSPC_TurbidityHistory_25;
    rSPC_DurationHistory_26 := rSPC_DurationHistory_25;
    rSPC_ExtractYieldHistory_26 := rSPC_ExtractYieldHistory_25;
    rSPC_TurbidityHistory_25 := rSPC_TurbidityHistory_24;
    rSPC_DurationHistory_25 := rSPC_DurationHistory_24;
    rSPC_ExtractYieldHistory_25 := rSPC_ExtractYieldHistory_24;
    rSPC_TurbidityHistory_24 := rSPC_TurbidityHistory_23;
    rSPC_DurationHistory_24 := rSPC_DurationHistory_23;
    rSPC_ExtractYieldHistory_24 := rSPC_ExtractYieldHistory_23;
    rSPC_TurbidityHistory_23 := rSPC_TurbidityHistory_22;
    rSPC_DurationHistory_23 := rSPC_DurationHistory_22;
    rSPC_ExtractYieldHistory_23 := rSPC_ExtractYieldHistory_22;
    rSPC_TurbidityHistory_22 := rSPC_TurbidityHistory_21;
    rSPC_DurationHistory_22 := rSPC_DurationHistory_21;
    rSPC_ExtractYieldHistory_22 := rSPC_ExtractYieldHistory_21;
    rSPC_TurbidityHistory_21 := rSPC_TurbidityHistory_20;
    rSPC_DurationHistory_21 := rSPC_DurationHistory_20;
    rSPC_ExtractYieldHistory_21 := rSPC_ExtractYieldHistory_20;
    rSPC_TurbidityHistory_20 := rSPC_TurbidityHistory_19;
    rSPC_DurationHistory_20 := rSPC_DurationHistory_19;
    rSPC_ExtractYieldHistory_20 := rSPC_ExtractYieldHistory_19;
    rSPC_TurbidityHistory_19 := rSPC_TurbidityHistory_18;
    rSPC_DurationHistory_19 := rSPC_DurationHistory_18;
    rSPC_ExtractYieldHistory_19 := rSPC_ExtractYieldHistory_18;
    rSPC_TurbidityHistory_18 := rSPC_TurbidityHistory_17;
    rSPC_DurationHistory_18 := rSPC_DurationHistory_17;
    rSPC_ExtractYieldHistory_18 := rSPC_ExtractYieldHistory_17;
    rSPC_TurbidityHistory_17 := rSPC_TurbidityHistory_16;
    rSPC_DurationHistory_17 := rSPC_DurationHistory_16;
    rSPC_ExtractYieldHistory_17 := rSPC_ExtractYieldHistory_16;
    rSPC_TurbidityHistory_16 := rSPC_TurbidityHistory_15;
    rSPC_DurationHistory_16 := rSPC_DurationHistory_15;
    rSPC_ExtractYieldHistory_16 := rSPC_ExtractYieldHistory_15;
    rSPC_TurbidityHistory_15 := rSPC_TurbidityHistory_14;
    rSPC_DurationHistory_15 := rSPC_DurationHistory_14;
    rSPC_ExtractYieldHistory_15 := rSPC_ExtractYieldHistory_14;
    rSPC_TurbidityHistory_14 := rSPC_TurbidityHistory_13;
    rSPC_DurationHistory_14 := rSPC_DurationHistory_13;
    rSPC_ExtractYieldHistory_14 := rSPC_ExtractYieldHistory_13;
    rSPC_TurbidityHistory_13 := rSPC_TurbidityHistory_12;
    rSPC_DurationHistory_13 := rSPC_DurationHistory_12;
    rSPC_ExtractYieldHistory_13 := rSPC_ExtractYieldHistory_12;
    rSPC_TurbidityHistory_12 := rSPC_TurbidityHistory_11;
    rSPC_DurationHistory_12 := rSPC_DurationHistory_11;
    rSPC_ExtractYieldHistory_12 := rSPC_ExtractYieldHistory_11;
    rSPC_TurbidityHistory_11 := rSPC_TurbidityHistory_10;
    rSPC_DurationHistory_11 := rSPC_DurationHistory_10;
    rSPC_ExtractYieldHistory_11 := rSPC_ExtractYieldHistory_10;
    rSPC_TurbidityHistory_10 := rSPC_TurbidityHistory_9;
    rSPC_DurationHistory_10 := rSPC_DurationHistory_9;
    rSPC_ExtractYieldHistory_10 := rSPC_ExtractYieldHistory_9;
    rSPC_TurbidityHistory_9 := rSPC_TurbidityHistory_8;
    rSPC_DurationHistory_9 := rSPC_DurationHistory_8;
    rSPC_ExtractYieldHistory_9 := rSPC_ExtractYieldHistory_8;
    rSPC_TurbidityHistory_8 := rSPC_TurbidityHistory_7;
    rSPC_DurationHistory_8 := rSPC_DurationHistory_7;
    rSPC_ExtractYieldHistory_8 := rSPC_ExtractYieldHistory_7;
    rSPC_TurbidityHistory_7 := rSPC_TurbidityHistory_6;
    rSPC_DurationHistory_7 := rSPC_DurationHistory_6;
    rSPC_ExtractYieldHistory_7 := rSPC_ExtractYieldHistory_6;
    rSPC_TurbidityHistory_6 := rSPC_TurbidityHistory_5;
    rSPC_DurationHistory_6 := rSPC_DurationHistory_5;
    rSPC_ExtractYieldHistory_6 := rSPC_ExtractYieldHistory_5;
    rSPC_TurbidityHistory_5 := rSPC_TurbidityHistory_4;
    rSPC_DurationHistory_5 := rSPC_DurationHistory_4;
    rSPC_ExtractYieldHistory_5 := rSPC_ExtractYieldHistory_4;
    rSPC_TurbidityHistory_4 := rSPC_TurbidityHistory_3;
    rSPC_DurationHistory_4 := rSPC_DurationHistory_3;
    rSPC_ExtractYieldHistory_4 := rSPC_ExtractYieldHistory_3;
    rSPC_TurbidityHistory_3 := rSPC_TurbidityHistory_2;
    rSPC_DurationHistory_3 := rSPC_DurationHistory_2;
    rSPC_ExtractYieldHistory_3 := rSPC_ExtractYieldHistory_2;
    rSPC_TurbidityHistory_2 := rSPC_TurbidityHistory_1;
    rSPC_DurationHistory_2 := rSPC_DurationHistory_1;
    rSPC_ExtractYieldHistory_2 := rSPC_ExtractYieldHistory_1;
    rSPC_TurbidityHistory_1 := rVotedTurbidity_EBC;
    rSPC_DurationHistory_1 := rLauteringDurationMinutes;
    rSPC_ExtractYieldHistory_1 := rCalculatedExtractRecovery_Pct;
END_IF;
iLauterSubPhasePrevious := iPackMLState;

(* Rolling Mean Calculations across 50 Historical Batches *)
rSPC_Turbidity_Mean := (rSPC_TurbidityHistory_1 + rSPC_TurbidityHistory_2 + rSPC_TurbidityHistory_3 + rSPC_TurbidityHistory_4 + rSPC_TurbidityHistory_5 + rSPC_TurbidityHistory_6 + rSPC_TurbidityHistory_7 + rSPC_TurbidityHistory_8 + rSPC_TurbidityHistory_9 + rSPC_TurbidityHistory_10 + rSPC_TurbidityHistory_11 + rSPC_TurbidityHistory_12 + rSPC_TurbidityHistory_13 + rSPC_TurbidityHistory_14 + rSPC_TurbidityHistory_15 + rSPC_TurbidityHistory_16 + rSPC_TurbidityHistory_17 + rSPC_TurbidityHistory_18 + rSPC_TurbidityHistory_19 + rSPC_TurbidityHistory_20 + rSPC_TurbidityHistory_21 + rSPC_TurbidityHistory_22 + rSPC_TurbidityHistory_23 + rSPC_TurbidityHistory_24 + rSPC_TurbidityHistory_25 + rSPC_TurbidityHistory_26 + rSPC_TurbidityHistory_27 + rSPC_TurbidityHistory_28 + rSPC_TurbidityHistory_29 + rSPC_TurbidityHistory_30 + rSPC_TurbidityHistory_31 + rSPC_TurbidityHistory_32 + rSPC_TurbidityHistory_33 + rSPC_TurbidityHistory_34 + rSPC_TurbidityHistory_35 + rSPC_TurbidityHistory_36 + rSPC_TurbidityHistory_37 + rSPC_TurbidityHistory_38 + rSPC_TurbidityHistory_39 + rSPC_TurbidityHistory_40 + rSPC_TurbidityHistory_41 + rSPC_TurbidityHistory_42 + rSPC_TurbidityHistory_43 + rSPC_TurbidityHistory_44 + rSPC_TurbidityHistory_45 + rSPC_TurbidityHistory_46 + rSPC_TurbidityHistory_47 + rSPC_TurbidityHistory_48 + rSPC_TurbidityHistory_49 + rSPC_TurbidityHistory_50) * 0.02;
rSPC_Duration_Mean := (rSPC_DurationHistory_1 + rSPC_DurationHistory_2 + rSPC_DurationHistory_3 + rSPC_DurationHistory_4 + rSPC_DurationHistory_5 + rSPC_DurationHistory_6 + rSPC_DurationHistory_7 + rSPC_DurationHistory_8 + rSPC_DurationHistory_9 + rSPC_DurationHistory_10 + rSPC_DurationHistory_11 + rSPC_DurationHistory_12 + rSPC_DurationHistory_13 + rSPC_DurationHistory_14 + rSPC_DurationHistory_15 + rSPC_DurationHistory_16 + rSPC_DurationHistory_17 + rSPC_DurationHistory_18 + rSPC_DurationHistory_19 + rSPC_DurationHistory_20 + rSPC_DurationHistory_21 + rSPC_DurationHistory_22 + rSPC_DurationHistory_23 + rSPC_DurationHistory_24 + rSPC_DurationHistory_25 + rSPC_DurationHistory_26 + rSPC_DurationHistory_27 + rSPC_DurationHistory_28 + rSPC_DurationHistory_29 + rSPC_DurationHistory_30 + rSPC_DurationHistory_31 + rSPC_DurationHistory_32 + rSPC_DurationHistory_33 + rSPC_DurationHistory_34 + rSPC_DurationHistory_35 + rSPC_DurationHistory_36 + rSPC_DurationHistory_37 + rSPC_DurationHistory_38 + rSPC_DurationHistory_39 + rSPC_DurationHistory_40 + rSPC_DurationHistory_41 + rSPC_DurationHistory_42 + rSPC_DurationHistory_43 + rSPC_DurationHistory_44 + rSPC_DurationHistory_45 + rSPC_DurationHistory_46 + rSPC_DurationHistory_47 + rSPC_DurationHistory_48 + rSPC_DurationHistory_49 + rSPC_DurationHistory_50) * 0.02;
rSPC_Yield_Mean := (rSPC_ExtractYieldHistory_1 + rSPC_ExtractYieldHistory_2 + rSPC_ExtractYieldHistory_3 + rSPC_ExtractYieldHistory_4 + rSPC_ExtractYieldHistory_5 + rSPC_ExtractYieldHistory_6 + rSPC_ExtractYieldHistory_7 + rSPC_ExtractYieldHistory_8 + rSPC_ExtractYieldHistory_9 + rSPC_ExtractYieldHistory_10 + rSPC_ExtractYieldHistory_11 + rSPC_ExtractYieldHistory_12 + rSPC_ExtractYieldHistory_13 + rSPC_ExtractYieldHistory_14 + rSPC_ExtractYieldHistory_15 + rSPC_ExtractYieldHistory_16 + rSPC_ExtractYieldHistory_17 + rSPC_ExtractYieldHistory_18 + rSPC_ExtractYieldHistory_19 + rSPC_ExtractYieldHistory_20 + rSPC_ExtractYieldHistory_21 + rSPC_ExtractYieldHistory_22 + rSPC_ExtractYieldHistory_23 + rSPC_ExtractYieldHistory_24 + rSPC_ExtractYieldHistory_25 + rSPC_ExtractYieldHistory_26 + rSPC_ExtractYieldHistory_27 + rSPC_ExtractYieldHistory_28 + rSPC_ExtractYieldHistory_29 + rSPC_ExtractYieldHistory_30 + rSPC_ExtractYieldHistory_31 + rSPC_ExtractYieldHistory_32 + rSPC_ExtractYieldHistory_33 + rSPC_ExtractYieldHistory_34 + rSPC_ExtractYieldHistory_35 + rSPC_ExtractYieldHistory_36 + rSPC_ExtractYieldHistory_37 + rSPC_ExtractYieldHistory_38 + rSPC_ExtractYieldHistory_39 + rSPC_ExtractYieldHistory_40 + rSPC_ExtractYieldHistory_41 + rSPC_ExtractYieldHistory_42 + rSPC_ExtractYieldHistory_43 + rSPC_ExtractYieldHistory_44 + rSPC_ExtractYieldHistory_45 + rSPC_ExtractYieldHistory_46 + rSPC_ExtractYieldHistory_47 + rSPC_ExtractYieldHistory_48 + rSPC_ExtractYieldHistory_49 + rSPC_ExtractYieldHistory_50) * 0.02;

(* Rolling Variance & Standard Deviation Calculations *)
rSPC_Turbidity_Variance := (((rSPC_TurbidityHistory_1 - rSPC_Turbidity_Mean) * (rSPC_TurbidityHistory_1 - rSPC_Turbidity_Mean)) + ((rSPC_TurbidityHistory_2 - rSPC_Turbidity_Mean) * (rSPC_TurbidityHistory_2 - rSPC_Turbidity_Mean)) + ((rSPC_TurbidityHistory_3 - rSPC_Turbidity_Mean) * (rSPC_TurbidityHistory_3 - rSPC_Turbidity_Mean)) + ((rSPC_TurbidityHistory_4 - rSPC_Turbidity_Mean) * (rSPC_TurbidityHistory_4 - rSPC_Turbidity_Mean)) + ((rSPC_TurbidityHistory_5 - rSPC_Turbidity_Mean) * (rSPC_TurbidityHistory_5 - rSPC_Turbidity_Mean)) + ((rSPC_TurbidityHistory_6 - rSPC_Turbidity_Mean) * (rSPC_TurbidityHistory_6 - rSPC_Turbidity_Mean)) + ((rSPC_TurbidityHistory_7 - rSPC_Turbidity_Mean) * (rSPC_TurbidityHistory_7 - rSPC_Turbidity_Mean)) + ((rSPC_TurbidityHistory_8 - rSPC_Turbidity_Mean) * (rSPC_TurbidityHistory_8 - rSPC_Turbidity_Mean)) + ((rSPC_TurbidityHistory_9 - rSPC_Turbidity_Mean) * (rSPC_TurbidityHistory_9 - rSPC_Turbidity_Mean)) + ((rSPC_TurbidityHistory_10 - rSPC_Turbidity_Mean) * (rSPC_TurbidityHistory_10 - rSPC_Turbidity_Mean)) + ((rSPC_TurbidityHistory_11 - rSPC_Turbidity_Mean) * (rSPC_TurbidityHistory_11 - rSPC_Turbidity_Mean)) + ((rSPC_TurbidityHistory_12 - rSPC_Turbidity_Mean) * (rSPC_TurbidityHistory_12 - rSPC_Turbidity_Mean)) + ((rSPC_TurbidityHistory_13 - rSPC_Turbidity_Mean) * (rSPC_TurbidityHistory_13 - rSPC_Turbidity_Mean)) + ((rSPC_TurbidityHistory_14 - rSPC_Turbidity_Mean) * (rSPC_TurbidityHistory_14 - rSPC_Turbidity_Mean)) + ((rSPC_TurbidityHistory_15 - rSPC_Turbidity_Mean) * (rSPC_TurbidityHistory_15 - rSPC_Turbidity_Mean)) + ((rSPC_TurbidityHistory_16 - rSPC_Turbidity_Mean) * (rSPC_TurbidityHistory_16 - rSPC_Turbidity_Mean)) + ((rSPC_TurbidityHistory_17 - rSPC_Turbidity_Mean) * (rSPC_TurbidityHistory_17 - rSPC_Turbidity_Mean)) + ((rSPC_TurbidityHistory_18 - rSPC_Turbidity_Mean) * (rSPC_TurbidityHistory_18 - rSPC_Turbidity_Mean)) + ((rSPC_TurbidityHistory_19 - rSPC_Turbidity_Mean) * (rSPC_TurbidityHistory_19 - rSPC_Turbidity_Mean)) + ((rSPC_TurbidityHistory_20 - rSPC_Turbidity_Mean) * (rSPC_TurbidityHistory_20 - rSPC_Turbidity_Mean)) + ((rSPC_TurbidityHistory_21 - rSPC_Turbidity_Mean) * (rSPC_TurbidityHistory_21 - rSPC_Turbidity_Mean)) + ((rSPC_TurbidityHistory_22 - rSPC_Turbidity_Mean) * (rSPC_TurbidityHistory_22 - rSPC_Turbidity_Mean)) + ((rSPC_TurbidityHistory_23 - rSPC_Turbidity_Mean) * (rSPC_TurbidityHistory_23 - rSPC_Turbidity_Mean)) + ((rSPC_TurbidityHistory_24 - rSPC_Turbidity_Mean) * (rSPC_TurbidityHistory_24 - rSPC_Turbidity_Mean)) + ((rSPC_TurbidityHistory_25 - rSPC_Turbidity_Mean) * (rSPC_TurbidityHistory_25 - rSPC_Turbidity_Mean)) + ((rSPC_TurbidityHistory_26 - rSPC_Turbidity_Mean) * (rSPC_TurbidityHistory_26 - rSPC_Turbidity_Mean)) + ((rSPC_TurbidityHistory_27 - rSPC_Turbidity_Mean) * (rSPC_TurbidityHistory_27 - rSPC_Turbidity_Mean)) + ((rSPC_TurbidityHistory_28 - rSPC_Turbidity_Mean) * (rSPC_TurbidityHistory_28 - rSPC_Turbidity_Mean)) + ((rSPC_TurbidityHistory_29 - rSPC_Turbidity_Mean) * (rSPC_TurbidityHistory_29 - rSPC_Turbidity_Mean)) + ((rSPC_TurbidityHistory_30 - rSPC_Turbidity_Mean) * (rSPC_TurbidityHistory_30 - rSPC_Turbidity_Mean)) + ((rSPC_TurbidityHistory_31 - rSPC_Turbidity_Mean) * (rSPC_TurbidityHistory_31 - rSPC_Turbidity_Mean)) + ((rSPC_TurbidityHistory_32 - rSPC_Turbidity_Mean) * (rSPC_TurbidityHistory_32 - rSPC_Turbidity_Mean)) + ((rSPC_TurbidityHistory_33 - rSPC_Turbidity_Mean) * (rSPC_TurbidityHistory_33 - rSPC_Turbidity_Mean)) + ((rSPC_TurbidityHistory_34 - rSPC_Turbidity_Mean) * (rSPC_TurbidityHistory_34 - rSPC_Turbidity_Mean)) + ((rSPC_TurbidityHistory_35 - rSPC_Turbidity_Mean) * (rSPC_TurbidityHistory_35 - rSPC_Turbidity_Mean)) + ((rSPC_TurbidityHistory_36 - rSPC_Turbidity_Mean) * (rSPC_TurbidityHistory_36 - rSPC_Turbidity_Mean)) + ((rSPC_TurbidityHistory_37 - rSPC_Turbidity_Mean) * (rSPC_TurbidityHistory_37 - rSPC_Turbidity_Mean)) + ((rSPC_TurbidityHistory_38 - rSPC_Turbidity_Mean) * (rSPC_TurbidityHistory_38 - rSPC_Turbidity_Mean)) + ((rSPC_TurbidityHistory_39 - rSPC_Turbidity_Mean) * (rSPC_TurbidityHistory_39 - rSPC_Turbidity_Mean)) + ((rSPC_TurbidityHistory_40 - rSPC_Turbidity_Mean) * (rSPC_TurbidityHistory_40 - rSPC_Turbidity_Mean)) + ((rSPC_TurbidityHistory_41 - rSPC_Turbidity_Mean) * (rSPC_TurbidityHistory_41 - rSPC_Turbidity_Mean)) + ((rSPC_TurbidityHistory_42 - rSPC_Turbidity_Mean) * (rSPC_TurbidityHistory_42 - rSPC_Turbidity_Mean)) + ((rSPC_TurbidityHistory_43 - rSPC_Turbidity_Mean) * (rSPC_TurbidityHistory_43 - rSPC_Turbidity_Mean)) + ((rSPC_TurbidityHistory_44 - rSPC_Turbidity_Mean) * (rSPC_TurbidityHistory_44 - rSPC_Turbidity_Mean)) + ((rSPC_TurbidityHistory_45 - rSPC_Turbidity_Mean) * (rSPC_TurbidityHistory_45 - rSPC_Turbidity_Mean)) + ((rSPC_TurbidityHistory_46 - rSPC_Turbidity_Mean) * (rSPC_TurbidityHistory_46 - rSPC_Turbidity_Mean)) + ((rSPC_TurbidityHistory_47 - rSPC_Turbidity_Mean) * (rSPC_TurbidityHistory_47 - rSPC_Turbidity_Mean)) + ((rSPC_TurbidityHistory_48 - rSPC_Turbidity_Mean) * (rSPC_TurbidityHistory_48 - rSPC_Turbidity_Mean)) + ((rSPC_TurbidityHistory_49 - rSPC_Turbidity_Mean) * (rSPC_TurbidityHistory_49 - rSPC_Turbidity_Mean)) + ((rSPC_TurbidityHistory_50 - rSPC_Turbidity_Mean) * (rSPC_TurbidityHistory_50 - rSPC_Turbidity_Mean))) / 49.0;
rSPC_Duration_StdDev := SQRT(MAX(0.01, (((rSPC_DurationHistory_1 - rSPC_Duration_Mean) * (rSPC_DurationHistory_1 - rSPC_Duration_Mean)) + ((rSPC_DurationHistory_2 - rSPC_Duration_Mean) * (rSPC_DurationHistory_2 - rSPC_Duration_Mean)) + ((rSPC_DurationHistory_3 - rSPC_Duration_Mean) * (rSPC_DurationHistory_3 - rSPC_Duration_Mean)) + ((rSPC_DurationHistory_4 - rSPC_Duration_Mean) * (rSPC_DurationHistory_4 - rSPC_Duration_Mean)) + ((rSPC_DurationHistory_5 - rSPC_Duration_Mean) * (rSPC_DurationHistory_5 - rSPC_Duration_Mean)) + ((rSPC_DurationHistory_6 - rSPC_Duration_Mean) * (rSPC_DurationHistory_6 - rSPC_Duration_Mean)) + ((rSPC_DurationHistory_7 - rSPC_Duration_Mean) * (rSPC_DurationHistory_7 - rSPC_Duration_Mean)) + ((rSPC_DurationHistory_8 - rSPC_Duration_Mean) * (rSPC_DurationHistory_8 - rSPC_Duration_Mean)) + ((rSPC_DurationHistory_9 - rSPC_Duration_Mean) * (rSPC_DurationHistory_9 - rSPC_Duration_Mean)) + ((rSPC_DurationHistory_10 - rSPC_Duration_Mean) * (rSPC_DurationHistory_10 - rSPC_Duration_Mean)) + ((rSPC_DurationHistory_11 - rSPC_Duration_Mean) * (rSPC_DurationHistory_11 - rSPC_Duration_Mean)) + ((rSPC_DurationHistory_12 - rSPC_Duration_Mean) * (rSPC_DurationHistory_12 - rSPC_Duration_Mean)) + ((rSPC_DurationHistory_13 - rSPC_Duration_Mean) * (rSPC_DurationHistory_13 - rSPC_Duration_Mean)) + ((rSPC_DurationHistory_14 - rSPC_Duration_Mean) * (rSPC_DurationHistory_14 - rSPC_Duration_Mean)) + ((rSPC_DurationHistory_15 - rSPC_Duration_Mean) * (rSPC_DurationHistory_15 - rSPC_Duration_Mean)) + ((rSPC_DurationHistory_16 - rSPC_Duration_Mean) * (rSPC_DurationHistory_16 - rSPC_Duration_Mean)) + ((rSPC_DurationHistory_17 - rSPC_Duration_Mean) * (rSPC_DurationHistory_17 - rSPC_Duration_Mean)) + ((rSPC_DurationHistory_18 - rSPC_Duration_Mean) * (rSPC_DurationHistory_18 - rSPC_Duration_Mean)) + ((rSPC_DurationHistory_19 - rSPC_Duration_Mean) * (rSPC_DurationHistory_19 - rSPC_Duration_Mean)) + ((rSPC_DurationHistory_20 - rSPC_Duration_Mean) * (rSPC_DurationHistory_20 - rSPC_Duration_Mean)) + ((rSPC_DurationHistory_21 - rSPC_Duration_Mean) * (rSPC_DurationHistory_21 - rSPC_Duration_Mean)) + ((rSPC_DurationHistory_22 - rSPC_Duration_Mean) * (rSPC_DurationHistory_22 - rSPC_Duration_Mean)) + ((rSPC_DurationHistory_23 - rSPC_Duration_Mean) * (rSPC_DurationHistory_23 - rSPC_Duration_Mean)) + ((rSPC_DurationHistory_24 - rSPC_Duration_Mean) * (rSPC_DurationHistory_24 - rSPC_Duration_Mean)) + ((rSPC_DurationHistory_25 - rSPC_Duration_Mean) * (rSPC_DurationHistory_25 - rSPC_Duration_Mean)) + ((rSPC_DurationHistory_26 - rSPC_Duration_Mean) * (rSPC_DurationHistory_26 - rSPC_Duration_Mean)) + ((rSPC_DurationHistory_27 - rSPC_Duration_Mean) * (rSPC_DurationHistory_27 - rSPC_Duration_Mean)) + ((rSPC_DurationHistory_28 - rSPC_Duration_Mean) * (rSPC_DurationHistory_28 - rSPC_Duration_Mean)) + ((rSPC_DurationHistory_29 - rSPC_Duration_Mean) * (rSPC_DurationHistory_29 - rSPC_Duration_Mean)) + ((rSPC_DurationHistory_30 - rSPC_Duration_Mean) * (rSPC_DurationHistory_30 - rSPC_Duration_Mean)) + ((rSPC_DurationHistory_31 - rSPC_Duration_Mean) * (rSPC_DurationHistory_31 - rSPC_Duration_Mean)) + ((rSPC_DurationHistory_32 - rSPC_Duration_Mean) * (rSPC_DurationHistory_32 - rSPC_Duration_Mean)) + ((rSPC_DurationHistory_33 - rSPC_Duration_Mean) * (rSPC_DurationHistory_33 - rSPC_Duration_Mean)) + ((rSPC_DurationHistory_34 - rSPC_Duration_Mean) * (rSPC_DurationHistory_34 - rSPC_Duration_Mean)) + ((rSPC_DurationHistory_35 - rSPC_Duration_Mean) * (rSPC_DurationHistory_35 - rSPC_Duration_Mean)) + ((rSPC_DurationHistory_36 - rSPC_Duration_Mean) * (rSPC_DurationHistory_36 - rSPC_Duration_Mean)) + ((rSPC_DurationHistory_37 - rSPC_Duration_Mean) * (rSPC_DurationHistory_37 - rSPC_Duration_Mean)) + ((rSPC_DurationHistory_38 - rSPC_Duration_Mean) * (rSPC_DurationHistory_38 - rSPC_Duration_Mean)) + ((rSPC_DurationHistory_39 - rSPC_Duration_Mean) * (rSPC_DurationHistory_39 - rSPC_Duration_Mean)) + ((rSPC_DurationHistory_40 - rSPC_Duration_Mean) * (rSPC_DurationHistory_40 - rSPC_Duration_Mean)) + ((rSPC_DurationHistory_41 - rSPC_Duration_Mean) * (rSPC_DurationHistory_41 - rSPC_Duration_Mean)) + ((rSPC_DurationHistory_42 - rSPC_Duration_Mean) * (rSPC_DurationHistory_42 - rSPC_Duration_Mean)) + ((rSPC_DurationHistory_43 - rSPC_Duration_Mean) * (rSPC_DurationHistory_43 - rSPC_Duration_Mean)) + ((rSPC_DurationHistory_44 - rSPC_Duration_Mean) * (rSPC_DurationHistory_44 - rSPC_Duration_Mean)) + ((rSPC_DurationHistory_45 - rSPC_Duration_Mean) * (rSPC_DurationHistory_45 - rSPC_Duration_Mean)) + ((rSPC_DurationHistory_46 - rSPC_Duration_Mean) * (rSPC_DurationHistory_46 - rSPC_Duration_Mean)) + ((rSPC_DurationHistory_47 - rSPC_Duration_Mean) * (rSPC_DurationHistory_47 - rSPC_Duration_Mean)) + ((rSPC_DurationHistory_48 - rSPC_Duration_Mean) * (rSPC_DurationHistory_48 - rSPC_Duration_Mean)) + ((rSPC_DurationHistory_49 - rSPC_Duration_Mean) * (rSPC_DurationHistory_49 - rSPC_Duration_Mean)) + ((rSPC_DurationHistory_50 - rSPC_Duration_Mean) * (rSPC_DurationHistory_50 - rSPC_Duration_Mean))) / 49.0));
rSPC_Yield_StdDev := SQRT(MAX(0.01, (((rSPC_ExtractYieldHistory_1 - rSPC_Yield_Mean) * (rSPC_ExtractYieldHistory_1 - rSPC_Yield_Mean)) + ((rSPC_ExtractYieldHistory_2 - rSPC_Yield_Mean) * (rSPC_ExtractYieldHistory_2 - rSPC_Yield_Mean)) + ((rSPC_ExtractYieldHistory_3 - rSPC_Yield_Mean) * (rSPC_ExtractYieldHistory_3 - rSPC_Yield_Mean)) + ((rSPC_ExtractYieldHistory_4 - rSPC_Yield_Mean) * (rSPC_ExtractYieldHistory_4 - rSPC_Yield_Mean)) + ((rSPC_ExtractYieldHistory_5 - rSPC_Yield_Mean) * (rSPC_ExtractYieldHistory_5 - rSPC_Yield_Mean)) + ((rSPC_ExtractYieldHistory_6 - rSPC_Yield_Mean) * (rSPC_ExtractYieldHistory_6 - rSPC_Yield_Mean)) + ((rSPC_ExtractYieldHistory_7 - rSPC_Yield_Mean) * (rSPC_ExtractYieldHistory_7 - rSPC_Yield_Mean)) + ((rSPC_ExtractYieldHistory_8 - rSPC_Yield_Mean) * (rSPC_ExtractYieldHistory_8 - rSPC_Yield_Mean)) + ((rSPC_ExtractYieldHistory_9 - rSPC_Yield_Mean) * (rSPC_ExtractYieldHistory_9 - rSPC_Yield_Mean)) + ((rSPC_ExtractYieldHistory_10 - rSPC_Yield_Mean) * (rSPC_ExtractYieldHistory_10 - rSPC_Yield_Mean)) + ((rSPC_ExtractYieldHistory_11 - rSPC_Yield_Mean) * (rSPC_ExtractYieldHistory_11 - rSPC_Yield_Mean)) + ((rSPC_ExtractYieldHistory_12 - rSPC_Yield_Mean) * (rSPC_ExtractYieldHistory_12 - rSPC_Yield_Mean)) + ((rSPC_ExtractYieldHistory_13 - rSPC_Yield_Mean) * (rSPC_ExtractYieldHistory_13 - rSPC_Yield_Mean)) + ((rSPC_ExtractYieldHistory_14 - rSPC_Yield_Mean) * (rSPC_ExtractYieldHistory_14 - rSPC_Yield_Mean)) + ((rSPC_ExtractYieldHistory_15 - rSPC_Yield_Mean) * (rSPC_ExtractYieldHistory_15 - rSPC_Yield_Mean)) + ((rSPC_ExtractYieldHistory_16 - rSPC_Yield_Mean) * (rSPC_ExtractYieldHistory_16 - rSPC_Yield_Mean)) + ((rSPC_ExtractYieldHistory_17 - rSPC_Yield_Mean) * (rSPC_ExtractYieldHistory_17 - rSPC_Yield_Mean)) + ((rSPC_ExtractYieldHistory_18 - rSPC_Yield_Mean) * (rSPC_ExtractYieldHistory_18 - rSPC_Yield_Mean)) + ((rSPC_ExtractYieldHistory_19 - rSPC_Yield_Mean) * (rSPC_ExtractYieldHistory_19 - rSPC_Yield_Mean)) + ((rSPC_ExtractYieldHistory_20 - rSPC_Yield_Mean) * (rSPC_ExtractYieldHistory_20 - rSPC_Yield_Mean)) + ((rSPC_ExtractYieldHistory_21 - rSPC_Yield_Mean) * (rSPC_ExtractYieldHistory_21 - rSPC_Yield_Mean)) + ((rSPC_ExtractYieldHistory_22 - rSPC_Yield_Mean) * (rSPC_ExtractYieldHistory_22 - rSPC_Yield_Mean)) + ((rSPC_ExtractYieldHistory_23 - rSPC_Yield_Mean) * (rSPC_ExtractYieldHistory_23 - rSPC_Yield_Mean)) + ((rSPC_ExtractYieldHistory_24 - rSPC_Yield_Mean) * (rSPC_ExtractYieldHistory_24 - rSPC_Yield_Mean)) + ((rSPC_ExtractYieldHistory_25 - rSPC_Yield_Mean) * (rSPC_ExtractYieldHistory_25 - rSPC_Yield_Mean)) + ((rSPC_ExtractYieldHistory_26 - rSPC_Yield_Mean) * (rSPC_ExtractYieldHistory_26 - rSPC_Yield_Mean)) + ((rSPC_ExtractYieldHistory_27 - rSPC_Yield_Mean) * (rSPC_ExtractYieldHistory_27 - rSPC_Yield_Mean)) + ((rSPC_ExtractYieldHistory_28 - rSPC_Yield_Mean) * (rSPC_ExtractYieldHistory_28 - rSPC_Yield_Mean)) + ((rSPC_ExtractYieldHistory_29 - rSPC_Yield_Mean) * (rSPC_ExtractYieldHistory_29 - rSPC_Yield_Mean)) + ((rSPC_ExtractYieldHistory_30 - rSPC_Yield_Mean) * (rSPC_ExtractYieldHistory_30 - rSPC_Yield_Mean)) + ((rSPC_ExtractYieldHistory_31 - rSPC_Yield_Mean) * (rSPC_ExtractYieldHistory_31 - rSPC_Yield_Mean)) + ((rSPC_ExtractYieldHistory_32 - rSPC_Yield_Mean) * (rSPC_ExtractYieldHistory_32 - rSPC_Yield_Mean)) + ((rSPC_ExtractYieldHistory_33 - rSPC_Yield_Mean) * (rSPC_ExtractYieldHistory_33 - rSPC_Yield_Mean)) + ((rSPC_ExtractYieldHistory_34 - rSPC_Yield_Mean) * (rSPC_ExtractYieldHistory_34 - rSPC_Yield_Mean)) + ((rSPC_ExtractYieldHistory_35 - rSPC_Yield_Mean) * (rSPC_ExtractYieldHistory_35 - rSPC_Yield_Mean)) + ((rSPC_ExtractYieldHistory_36 - rSPC_Yield_Mean) * (rSPC_ExtractYieldHistory_36 - rSPC_Yield_Mean)) + ((rSPC_ExtractYieldHistory_37 - rSPC_Yield_Mean) * (rSPC_ExtractYieldHistory_37 - rSPC_Yield_Mean)) + ((rSPC_ExtractYieldHistory_38 - rSPC_Yield_Mean) * (rSPC_ExtractYieldHistory_38 - rSPC_Yield_Mean)) + ((rSPC_ExtractYieldHistory_39 - rSPC_Yield_Mean) * (rSPC_ExtractYieldHistory_39 - rSPC_Yield_Mean)) + ((rSPC_ExtractYieldHistory_40 - rSPC_Yield_Mean) * (rSPC_ExtractYieldHistory_40 - rSPC_Yield_Mean)) + ((rSPC_ExtractYieldHistory_41 - rSPC_Yield_Mean) * (rSPC_ExtractYieldHistory_41 - rSPC_Yield_Mean)) + ((rSPC_ExtractYieldHistory_42 - rSPC_Yield_Mean) * (rSPC_ExtractYieldHistory_42 - rSPC_Yield_Mean)) + ((rSPC_ExtractYieldHistory_43 - rSPC_Yield_Mean) * (rSPC_ExtractYieldHistory_43 - rSPC_Yield_Mean)) + ((rSPC_ExtractYieldHistory_44 - rSPC_Yield_Mean) * (rSPC_ExtractYieldHistory_44 - rSPC_Yield_Mean)) + ((rSPC_ExtractYieldHistory_45 - rSPC_Yield_Mean) * (rSPC_ExtractYieldHistory_45 - rSPC_Yield_Mean)) + ((rSPC_ExtractYieldHistory_46 - rSPC_Yield_Mean) * (rSPC_ExtractYieldHistory_46 - rSPC_Yield_Mean)) + ((rSPC_ExtractYieldHistory_47 - rSPC_Yield_Mean) * (rSPC_ExtractYieldHistory_47 - rSPC_Yield_Mean)) + ((rSPC_ExtractYieldHistory_48 - rSPC_Yield_Mean) * (rSPC_ExtractYieldHistory_48 - rSPC_Yield_Mean)) + ((rSPC_ExtractYieldHistory_49 - rSPC_Yield_Mean) * (rSPC_ExtractYieldHistory_49 - rSPC_Yield_Mean)) + ((rSPC_ExtractYieldHistory_50 - rSPC_Yield_Mean) * (rSPC_ExtractYieldHistory_50 - rSPC_Yield_Mean))) / 49.0));
rSPC_Turbidity_StdDev := SQRT(MAX(0.001, rSPC_Turbidity_Variance));

(* Process Capability Indices (Cp, Cpk) Calculations *)
(* Turbidity USL = 12.0 EBC, Lower boundary = 0.0 EBC *)
rSPC_Turbidity_Cp := 12.0 / (6.0 * rSPC_Turbidity_StdDev);
rSPC_Turbidity_Cpk := (12.0 - rSPC_Turbidity_Mean) / (3.0 * rSPC_Turbidity_StdDev);

(* Lautering Duration USL = 120.0 min, LSL = 75.0 min *)
rSPC_Duration_Cpk := MIN((120.0 - rSPC_Duration_Mean) / (3.0 * rSPC_Duration_StdDev), (rSPC_Duration_Mean - 75.0) / (3.0 * rSPC_Duration_StdDev));

(* Extract Recovery Yield USL = 86.0 %, LSL = 72.0 % *)
rSPC_Yield_Cpk := MIN((86.0 - rSPC_Yield_Mean) / (3.0 * rSPC_Yield_StdDev), (rSPC_Yield_Mean - 72.0) / (3.0 * rSPC_Yield_StdDev));

END_FUNCTION_BLOCK