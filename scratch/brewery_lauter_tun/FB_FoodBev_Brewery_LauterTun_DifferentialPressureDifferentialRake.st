FUNCTION_BLOCK FB_FoodBev_Brewery_LauterTun_DifferentialPressureDifferentialRake
(*
 * ====================================================================================================================
 * CYBER-PHYSICAL SYSTEM SPECIFICATION & ARCHITECTURAL OVERVIEW
 * ====================================================================================================================
 * Target Asset          : Commercial 12.0-Meter Diameter Automated High-Gravity Brewery Lauter Tun
 * Vessel Geometry       : Circular Cylindrical Tun, Radius R = 6.00 [m], Cross-Section Area A = 113.097 [m2]
 * False Bottom Screen   : Precision Milled Wedge-Wire Sieve Plates (0.70 [mm] slot width, 11.5 [%] open area)
 * Batch Grist Charge    : 18,500 [kg] to 24,000 [kg] Malted Barley / Adjunct Grist (High-Gravity 18.5 [deg Plato])
 * Wort Throughput       : 180.0 [hL/h] to 650.0 [hL/h] variable-frequency wort draw-off via 4 radial collection rings
 * Thermal Regulation    : Sparging Water Header PID/MPC Cascade at 78.00 [deg C] (+/- 0.25 [deg C] alpha-amylase safe)
 * Bed Filtration Model  : Darcy-Kozeny-Carman porous media permeability observer tracking grain bed compaction:
 *                         dP_bed = (mu(T, Plato) * L_bed * v_sup) / K_perm, where K_perm = (eps^3 * d_p^2)/(180*(1-eps)^2)
 * Rotary Knife & Rake   : Variable-Height 6-Arm Rotary Cutting & Loosening Machine with Proportional Servo-Hydraulic
 *                         Lifting Cylinder (0.0 to 600.0 [mm] above false bottom) and VFD Planetary Drive (0..4.5 [rpm])
 * Optical Turbidity     : Inline Dual-Wavelength 90-deg Scatter Photometer Closed-Loop Vorlauf / Kettle Cascade [EBC]
 *                         Vorlauf Recirculation Loop (< 12.0 [EBC] kettle-bound permissive, > 25.0 [EBC] auto-revert)
 * Spent Grain Plow      : Automated Dual-Hydraulic Discharge Plow & Chute Handshake for spent grain silo evacuation
 * Sensor Architecture   : Multi-Channel 2oo3 Triple Modular Redundancy (TMR) across 6 primary process sensor triads:
 *   1. False Bottom Differential Pressure Transmitters (PDT-LT101A, PDT-LT101B, PDT-LT101C) [mbar]
 *   2. Sparging Water Header 4-Wire Pt100 RTDs (TT-LT102A, TT-LT102B, TT-LT102C) [deg C]
 *   3. Main Wort Run-Off Magnetic/Coriolis Flowmeters (FT-LT103A, FT-LT103B, FT-LT103C) [hL/h]
 *   4. Optical Wort Turbidity Photometers (AT-LT104A, AT-LT104B, AT-LT104C) [EBC]
 *   5. Hydraulic Rake Lifting Cylinder Magnetostrictive Transducers (ZT-LT105A, ZT-LT105B, ZT-LT105C) [mm]
 *   6. Rotary Rake Drive Absolute Resolvers & Speed Pickups (ST-LT106A, ST-LT106B, ST-LT106C) [rpm]
 * Advanced Control      : 8-State Discrete Cyber-Physical State-Space Luenberger Observer (8x8 matrices A, B, C, D, L)
 *                         coupled with Receding-Horizon Model Predictive Control (N = 8 prediction stages,
 *                         3 unrolled Projected Gradient Descent iterations, actuator slew & dP barrier bounds)
 * Finite State Machine  : 17-State Deterministic Production PackML FSM (ISA-TR88.00.02 States 0..16) + 11 Sub-Phases
 * Safety System         : ISO 13849-1 Category 4 / PL e & IEC 62061 SIL 3 Dual-Channel Vessel Access, Zero-Speed,
 *                         CIP Chemical Lockout, and False-Bottom Anti-Collapse Interlocks
 * Alarm Framework       : ANSI/ISA-18.2 24-Point Multi-Tier Alarm Matrix (HH, H, L, LL) with deadbands & escalation
 * Diagnostics & SPC     : 32-Bit Bit-Packed SCADA/OPC-UA Words & Rolling 50-Brew SPC Cpk Capability Engine
 * Deterministic Cycle   : 20.0 [ms] PLC execution scan period (50 Hz deterministic brewhouse loop)
 * ====================================================================================================================
 *)

VAR_INPUT
    (* === Master Brewhouse Supervisory & PackML Operator Commands === *)
    bLauterExecuteSystem : BOOL; (* Master supervisory brewhouse lauter tun enable [boolean] *)
    bLauterStartBatchPB : BOOL; (* Operator pushbutton to initiate automated lautering batch [boolean] *)
    bLauterStopPB : BOOL; (* Operator controlled normal cycle stop pushbutton [boolean] *)
    bLauterAbortPB : BOOL; (* Operator emergency cycle abort pushbutton [boolean] *)
    bLauterHoldPB : BOOL; (* Operator controlled process hold pushbutton [boolean] *)
    bLauterUnholdPB : BOOL; (* Operator resume from held state pushbutton [boolean] *)
    bLauterSuspendPB : BOOL; (* Upstream/downstream kettle full suspend trigger [boolean] *)
    bLauterUnsuspendPB : BOOL; (* Downstream wort kettle ready unsuspend trigger [boolean] *)
    bLauterResetPB : BOOL; (* Operator reset from stopped/complete/aborted states [boolean] *)
    bLauterAlarmAckPB : BOOL; (* Operator ISA-18.2 alarm acknowledgement pushbutton [boolean] *)
    bLauterClearPB : BOOL; (* Operator safety & fault clear pushbutton after abort [boolean] *)
    bLauterCIPModeSelect : BOOL; (* Clean-In-Place caustic/acid spray mode selector [boolean] *)
    bLauterSpentGrainPlowStartPB : BOOL; (* Operator/recipe trigger to initiate spent grain plowing [boolean] *)
    bMashTransferActive : BOOL; (* Mash tun transfer pump active feeding lauter tun [boolean] *)
    bMashTransferComplete : BOOL; (* Mash tun batch transfer complete signal [boolean] *)
    bWortKettleReadyPermissive : BOOL; (* Downstream wort kettle / pre-run vessel ready permissive [boolean] *)
    bSpentGrainSiloReadyPermissive : BOOL; (* Downstream spent grain silo & blower conveyor permissive [boolean] *)
    bCIPSupplyHeaderReady : BOOL; (* Brewhouse CIP caustic/acid/rinse header pressure permissive [boolean] *)
    rPLCScanCycleTimeMs : REAL := 20.0; (* Deterministic PLC scan cycle execution time [ms] *)

    (* === Brew Recipe & Target Operating Setpoints === *)
    rRecipeGristMassKg : REAL := 21500.0; (* Total malt grist charge for current brew [kg] *)
    rRecipeMashInWaterHL : REAL := 680.0; (* Initial mash-in liquor volume transferred [hL] *)
    rRecipeUnderletTempDegC : REAL := 76.0; (* False bottom underlet pre-heat water target [deg C] *)
    rRecipeSpargeTempSP_DegC : REAL := 78.0; (* Target sparging water temperature setpoint [deg C] *)
    rRecipeTargetRunoffFlowHLH : REAL := 460.0; (* Nominal wort run-off volumetric flow setpoint [hL/h] *)
    rRecipeMaxDifferentialPressMbar : REAL := 135.0; (* Maximum allowable bed differential pressure [mbar] *)
    rRecipeVorlaufClearLimitEBC : REAL := 12.0; (* Optical turbidity threshold to switch Vorlauf to Kettle [EBC] *)
    rRecipeVorlaufRevertLimitEBC : REAL := 25.0; (* Optical turbidity threshold to revert Kettle back to Vorlauf [EBC] *)
    rRecipeTargetFirstWortPlato : REAL := 18.50; (* Target first-wort extract concentration [deg Plato] *)
    rRecipeLastRunningsCutoffPlato : REAL := 0.85; (* End-of-sparge extract cut-off threshold [deg Plato] *)
    rRecipeTotalSpargeVolumeHL : REAL := 540.0; (* Total recipe sparge water volume target [hL] *)
    rRecipeNominalBedHeightMm : REAL := 420.0; (* Expected settled spent grain bed depth [mm] *)

    (* === 2oo3 TMR Triad 1: False Bottom Differential Pressure (dP = P_above - P_sub) [mbar] === *)
    rDiffPressFalseBottom_PDT101A : REAL; (* False bottom differential pressure transmitter Ch A [mbar] *)
    rDiffPressFalseBottom_PDT101B : REAL; (* False bottom differential pressure transmitter Ch B [mbar] *)
    rDiffPressFalseBottom_PDT101C : REAL; (* False bottom differential pressure transmitter Ch C [mbar] *)
    bDiffPress_Fault_ChA : BOOL; (* dP transmitter Channel A 4-20mA / HART wire fault [boolean] *)
    bDiffPress_Fault_ChB : BOOL; (* dP transmitter Channel B 4-20mA / HART wire fault [boolean] *)
    bDiffPress_Fault_ChC : BOOL; (* dP transmitter Channel C 4-20mA / HART wire fault [boolean] *)

    (* === 2oo3 TMR Triad 2: Sparging Water Header Temperature [deg C] === *)
    rTempSpargeWater_TT102A : REAL; (* Sparging water 4-wire Pt100 Class AA RTD Ch A [deg C] *)
    rTempSpargeWater_TT102B : REAL; (* Sparging water 4-wire Pt100 Class AA RTD Ch B [deg C] *)
    rTempSpargeWater_TT102C : REAL; (* Sparging water 4-wire Pt100 Class AA RTD Ch C [deg C] *)
    bTempSparge_Fault_ChA : BOOL; (* Sparging temperature RTD Channel A open/short circuit [boolean] *)
    bTempSparge_Fault_ChB : BOOL; (* Sparging temperature RTD Channel B open/short circuit [boolean] *)
    bTempSparge_Fault_ChC : BOOL; (* Sparging temperature RTD Channel C open/short circuit [boolean] *)

    (* === 2oo3 TMR Triad 3: Main Wort Run-Off Volumetric Flowrate [hL/h] === *)
    rFlowWortRunoff_FT103A : REAL; (* Wort run-off sanitary magflow meter Ch A [hL/h] *)
    rFlowWortRunoff_FT103B : REAL; (* Wort run-off sanitary magflow meter Ch B [hL/h] *)
    rFlowWortRunoff_FT103C : REAL; (* Wort run-off Coriolis mass-flow meter Ch C [hL/h] *)
    bFlowRunoff_Fault_ChA : BOOL; (* Wort run-off flowmeter Channel A fault [boolean] *)
    bFlowRunoff_Fault_ChB : BOOL; (* Wort run-off flowmeter Channel B fault [boolean] *)
    bFlowRunoff_Fault_ChC : BOOL; (* Wort run-off flowmeter Channel C fault [boolean] *)

    (* === 2oo3 TMR Triad 4: Inline Optical Wort Turbidity Photometers [EBC] === *)
    rTurbidityWort_AT104A : REAL; (* Inline 90-deg scattered light turbidity sensor Ch A [EBC] *)
    rTurbidityWort_AT104B : REAL; (* Inline 90-deg scattered light turbidity sensor Ch B [EBC] *)
    rTurbidityWort_AT104C : REAL; (* Inline 90-deg scattered light turbidity sensor Ch C [EBC] *)
    bTurbidity_Fault_ChA : BOOL; (* Optical turbidity photometer Channel A fouling/fault [boolean] *)
    bTurbidity_Fault_ChB : BOOL; (* Optical turbidity photometer Channel B fouling/fault [boolean] *)
    bTurbidity_Fault_ChC : BOOL; (* Optical turbidity photometer Channel C fouling/fault [boolean] *)

    (* === 2oo3 TMR Triad 5: Hydraulic Rake Lifting Cylinder Position [mm] === *)
    rRakeLiftPos_ZT105A : REAL; (* Hydraulic cylinder magnetostrictive position Ch A [mm] *)
    rRakeLiftPos_ZT105B : REAL; (* Hydraulic cylinder magnetostrictive position Ch B [mm] *)
    rRakeLiftPos_ZT105C : REAL; (* Hydraulic cylinder rotary LVDT secondary Ch C [mm] *)
    bRakeLiftPos_Fault_ChA : BOOL; (* Rake lift position transducer Channel A fault [boolean] *)
    bRakeLiftPos_Fault_ChB : BOOL; (* Rake lift position transducer Channel B fault [boolean] *)
    bRakeLiftPos_Fault_ChC : BOOL; (* Rake lift position transducer Channel C fault [boolean] *)

    (* === 2oo3 TMR Triad 6: Rotary Cutting Knife & Rake Drive Speed [rpm] === *)
    rRakeRotSpeed_ST106A : REAL; (* Rotary rake drive encoder speed feedback Ch A [rpm] *)
    rRakeRotSpeed_ST106B : REAL; (* Rotary rake drive proximity pulse pickup Ch B [rpm] *)
    rRakeRotSpeed_ST106C : REAL; (* Rotary rake drive VFD resolver speed Ch C [rpm] *)
    bRakeRotSpeed_Fault_ChA : BOOL; (* Rotary rake speed sensor Channel A fault [boolean] *)
    bRakeRotSpeed_Fault_ChB : BOOL; (* Rotary rake speed sensor Channel B fault [boolean] *)
    bRakeRotSpeed_Fault_ChC : BOOL; (* Rotary rake speed sensor Channel C fault [boolean] *)

    (* === Radial Drawdown Zone, Coriolis Extract, Thermal & Hydraulic Auxiliary Sensors === *)
    rDiffPressZone1_Mbar : REAL; (* Inner ring radial false-bottom zone 1 dP [mbar] *)
    rDiffPressZone2_Mbar : REAL; (* Mid-inner ring radial false-bottom zone 2 dP [mbar] *)
    rDiffPressZone3_Mbar : REAL; (* Mid-outer ring radial false-bottom zone 3 dP [mbar] *)
    rDiffPressZone4_Mbar : REAL; (* Outer perimeter ring false-bottom zone 4 dP [mbar] *)
    rWortExtractOnlinePlato : REAL; (* Inline Coriolis density-derived wort extract [deg Plato] *)
    rTempMashBed_DegC : REAL; (* Lauter tun grain bed core Pt100 temperature [deg C] *)
    rTempHotWaterSupply_DegC : REAL; (* Hot brewing liquor tank supply header temp [deg C] *)
    rTempColdWaterSupply_DegC : REAL; (* Cold brewing liquor trim header temp [deg C] *)
    rFlowSpargeWaterActual_HLH : REAL; (* Measured sparging spray header volumetric flow [hL/h] *)
    rPressSpargeHeader_Bar : REAL; (* Sparging spray ring header pressure [bar] *)
    rLevelGrantVessel_Pct : REAL; (* Wort collection grant / balancing vessel level [%] *)
    rLevelLauterLiquid_Mm : REAL; (* Ultrasonic supernatant liquid height above false bottom [mm] *)
    rRakeDriveTorque_Nm : REAL; (* Planetary rake VFD shaft output torque [Nm] *)
    rHydHPU_Pressure_Bar : REAL; (* Rake lifting hydraulic power unit system pressure [bar] *)
    rHydHPU_OilTemp_DegC : REAL; (* Hydraulic power unit reservoir oil temperature [deg C] *)
    rSpentGrainPlowPos_Mm : REAL; (* Spent grain discharge plow actuator position [mm] *)
    rSpentGrainAugerCurrent_A : REAL; (* Spent grain screw discharge auger motor current [A] *)
    bSpentGrainChuteOpenFB : BOOL; (* Spent grain discharge chute pneumatic gate open limit [boolean] *)
    bSpentGrainChuteClosedFB : BOOL; (* Spent grain discharge chute pneumatic gate closed limit [boolean] *)

    (* === Cat 4 / PL e Dual-Channel Vessel Access & Safety Instrumented Inputs === *)
    bSIF_EStopLoop_ChA : BOOL; (* Emergency Stop safety relay Channel A (1=Healthy) [boolean] *)
    bSIF_EStopLoop_ChB : BOOL; (* Emergency Stop safety relay Channel B (1=Healthy) [boolean] *)
    bSIF_TopManwayClosed_ChA : BOOL; (* Tun dome manway RFID safety interlock Ch A (1=Closed) [boolean] *)
    bSIF_TopManwayClosed_ChB : BOOL; (* Tun dome manway RFID safety interlock Ch B (1=Closed) [boolean] *)
    bSIF_SideManwayClosed_ChA : BOOL; (* Sub-screen / sidewall manway safety switch Ch A (1=Closed) [boolean] *)
    bSIF_SideManwayClosed_ChB : BOOL; (* Sub-screen / sidewall manway safety switch Ch B (1=Closed) [boolean] *)
    bSIF_ZeroSpeedRelay_ChA : BOOL; (* Safety zero-speed monitor relay Ch A (1=Stopped) [boolean] *)
    bSIF_ZeroSpeedRelay_ChB : BOOL; (* Safety zero-speed monitor relay Ch B (1=Stopped) [boolean] *)
    bSIF_AtmosphereSafe_ChA : BOOL; (* Tun headspace O2/CO2/LEL purge safe switch Ch A [boolean] *)
    bSIF_AtmosphereSafe_ChB : BOOL; (* Tun headspace O2/CO2/LEL purge safe switch Ch B [boolean] *)
    bSIF_RakeContactorEDM_ChA : BOOL; (* Rake VFD STO / main contactor mirror contact Ch A [boolean] *)
    bSIF_RakeContactorEDM_ChB : BOOL; (* Rake VFD STO / main contactor mirror contact Ch B [boolean] *)
    bSIF_HydValveEDM_ChA : BOOL; (* Hydraulic safety dump valve spool monitor Ch A [boolean] *)
    bSIF_HydValveEDM_ChB : BOOL; (* Hydraulic safety dump valve spool monitor Ch B [boolean] *)
END_VAR

VAR_OUTPUT
    (* === Primary Modulating Actuators & Control Commands === *)
    rCmdRunoffPumpVFD_Pct : REAL; (* Wort run-off centrifugal pump VFD speed command [%] *)
    rCmdZone1DrawValve_Pct : REAL; (* Zone 1 inner ring proportional drawdown valve command [%] *)
    rCmdZone2DrawValve_Pct : REAL; (* Zone 2 mid-inner proportional drawdown valve command [%] *)
    rCmdZone3DrawValve_Pct : REAL; (* Zone 3 mid-outer proportional drawdown valve command [%] *)
    rCmdZone4DrawValve_Pct : REAL; (* Zone 4 outer ring proportional drawdown valve command [%] *)
    rCmdVorlaufRecircValve_Pct : REAL; (* Vorlauf recirculation 3-way modulating divert valve [%] *)
    bCmdKettleWortRouteActive : BOOL; (* Wort route switch: FALSE=Vorlauf Recirc, TRUE=Kettle [boolean] *)
    rCmdSpargeFlowValve_Pct : REAL; (* Total sparge water flow control valve command [%] *)
    rCmdSpargeHotSteamValve_Pct : REAL; (* Sparge heat exchanger steam / hot liquor mixing valve [%] *)
    rCmdSpargeColdTrimValve_Pct : REAL; (* Sparge cold brewing liquor trim mixing valve [%] *)
    rCmdRakeLiftServo_Pct : REAL; (* Hydraulic rake lifting cylinder proportional servo (-100..+100) [%] *)
    rCmdRakeLiftTargetPos_Mm : REAL; (* Commanded target rake height above false bottom [mm] *)
    rCmdRakeRotSpeed_Rpm : REAL; (* Rotary cutting knife & rake VFD speed setpoint [rpm] *)
    bCmdRakeDriveEnable : BOOL; (* Rotary rake VFD run permissive enable [boolean] *)
    bCmdHydHPU_PumpEnable : BOOL; (* Hydraulic power unit motor start command [boolean] *)
    bCmdUnderletValveOpen : BOOL; (* False-bottom underlet hot water fill valve command [boolean] *)
    bCmdSpentGrainPlowLower : BOOL; (* Spent grain discharge plow lower solenoid command [boolean] *)
    bCmdSpentGrainPlowRaise : BOOL; (* Spent grain discharge plow retract solenoid command [boolean] *)
    bCmdSpentGrainChuteOpen : BOOL; (* Spent grain discharge chute gate open handshake [boolean] *)
    bCmdSpentGrainAugerRun : BOOL; (* Downstream spent grain screw conveyor run command [boolean] *)
    bCmdCIP_SprayBallEnable : BOOL; (* Overhead CIP spray ball supply valve enable [boolean] *)
    bCmdCIP_SubScreenFlush : BOOL; (* Sub-false-bottom ring flush jet valve enable [boolean] *)

    (* === Voted Process Values, Observer Estimates & Batch KPIs === *)
    rVotedDiffPress_Mbar : REAL; (* 2oo3 voted false bottom differential pressure [mbar] *)
    rVotedSpargeTemp_DegC : REAL; (* 2oo3 voted sparging water temperature [deg C] *)
    rVotedRunoffFlow_HLH : REAL; (* 2oo3 voted wort run-off volumetric flow [hL/h] *)
    rVotedTurbidity_EBC : REAL; (* 2oo3 voted inline wort turbidity [EBC] *)
    rVotedRakeHeight_Mm : REAL; (* 2oo3 voted rotary rake blade elevation [mm] *)
    rVotedRakeSpeed_Rpm : REAL; (* 2oo3 voted rotary rake angular velocity [rpm] *)
    rEstBedPermeability_mD : REAL; (* Observer-estimated Darcy-Kozeny-Carman bed permeability [mD] *)
    rEstBedCompactionIndex : REAL; (* Normalized grain bed hydraulic compaction factor [0..1] *)
    rTotalWortCollected_HL : REAL; (* Integrated cumulative wort sent to kettle [hL] *)
    rTotalSpargeWaterUsed_HL : REAL; (* Integrated cumulative sparge water applied [hL] *)
    rBatchExtractRecovery_Pct : REAL; (* Real-time brewhouse extract recovery efficiency [%] *)

    (* === PackML FSM, Safety Status, Alarm & Telemetry Outputs === *)
    iPackMLState : INT; (* Active ISA-TR88.00.02 PackML FSM state (0..16) [index] *)
    iLauterSubPhase : INT; (* Active lautering sub-sequence phase (0..10) [index] *)
    bSafetyCircuitHealthy_PL_e : BOOL; (* Cat 4 / PL e safety instrumented permissive healthy [boolean] *)
    bEmergencyTripActive : BOOL; (* Latched Cat 4 / PL e safety trip active [boolean] *)
    bSIF_ManwayUnlockPermissive : BOOL; (* Zero-speed + depressurized manway guard unlock permissive [boolean] *)
    bSIF_STO_Output_ChA : BOOL; (* Safety Torque Off output Channel A (1=Energize allowed) [boolean] *)
    bSIF_STO_Output_ChB : BOOL; (* Safety Torque Off output Channel B (1=Energize allowed) [boolean] *)
    bProcessAlarmActive : BOOL; (* Summary ISA-18.2 process deviation alarm flag [boolean] *)
    bCriticalTripAlarmActive : BOOL; (* Summary ISA-18.2 Priority-1 critical alarm flag [boolean] *)
    dwStatusWord1_FSM : DWORD; (* 32-bit packed PackML state & primary actuator telemetry [bits] *)
    dwStatusWord2_Subsystems : DWORD; (* 32-bit packed TMR health & permissive telemetry [bits] *)
    dwStatusWord3_WortVolume : DWORD; (* 32-bit packed cumulative kettle wort volume in 0.1 hL [0.1 hL] *)
    dwStatusWord4_BatchHash : DWORD; (* 32-bit rolling electronic batch record CRC hash [hex] *)
    dwAlarmWord1_DiffPress : DWORD; (* 32-bit packed dP & radial channeling ISA-18.2 alarms [bits] *)
    dwAlarmWord2_Thermal : DWORD; (* 32-bit packed sparge & bed thermal ISA-18.2 alarms [bits] *)
    dwAlarmWord3_TurbidityFlow : DWORD; (* 32-bit packed turbidity & flow ISA-18.2 alarms [bits] *)
    dwAlarmWord4_MechHyd : DWORD; (* 32-bit packed rake mechanical & hydraulic alarms [bits] *)
    dwAlarmWord5_TMR_Discrep : DWORD; (* 32-bit packed 2oo3 TMR channel discrepancy alarms [bits] *)
    dwAlarmWord6_SIF_Interlocks : DWORD; (* 32-bit packed Cat 4 PL e safety interlock fault bits [bits] *)
    dwAlarmWord7_SpentGrain : DWORD; (* 32-bit packed spent grain plow & auger alarms [bits] *)
    dwAlarmWord8_Diagnostics : DWORD; (* 32-bit packed MPC convergence & PLC scan diagnostic bits [bits] *)
    rSPC_Cpk_DiffPress : REAL; (* Rolling 50-brew process capability index for peak dP [Cpk] *)
    rSPC_Cpk_SpargeTemp : REAL; (* Rolling 50-brew process capability index for 78 C sparge [Cpk] *)
    rSPC_Cpk_Turbidity : REAL; (* Rolling 50-brew process capability index for clarity EBC [Cpk] *)
    rSPC_Cpk_ExtractYield : REAL; (* Rolling 50-brew process capability index for extract yield [Cpk] *)
END_VAR

VAR
    (* === Initialization, Cycle Timing & Tun Geometry Constants === *)
    bFirstScanInitDone : BOOL := FALSE; (* Cold-start initialization completion flag [boolean] *)
    rDtSec : REAL := 0.020; (* Discrete sample interval in seconds [s] *)
    rTunRadiusM : REAL := 6.00; (* Lauter tun internal shell radius [m] *)
    rTunAreaM2 : REAL := 113.097335; (* Lauter tun false bottom gross area [m2] *)
    rFalseBottomOpenFrac : REAL := 0.115; (* Milled wedge-wire open slot fraction [ratio] *)
    rMaxRakeElevationMm : REAL := 600.0; (* Upper mechanical park height above false bottom [mm] *)
    rMinRakeSafetyFloorMm : REAL := 12.0; (* Minimum knife tip clearance above wedge-wire screen [mm] *)
    rAtmosphericPressBar : REAL := 1.01325; (* Standard atmospheric reference pressure [bar] *)
    rScanExecCounter : DINT := 0; (* Monotonic PLC scan counter [scans] *)
    rBatchElapsedTimeSec : REAL := 0.0; (* Active batch cumulative elapsed clock [s] *)
    rSubPhaseElapsedSec : REAL := 0.0; (* Active sub-phase dwell elapsed timer [s] *)
    rStateDwellTimerSec : REAL := 0.0; (* Active PackML state dwell timer [s] *)

    (* === Phase 1: 2oo3 Triple Modular Redundancy (TMR) Voting Structures === *)
    (* TMR Triad: DiffPress [mbar] *)
    byTMR_DiffPress_HealthMask : BYTE := 16#07; (* Channel A/B/C healthy bitmask [bits] *)
    rTMR_DiffPress_DiffAB : REAL := 0.0; (* Pairwise |ChA - ChB| [mbar] *)
    rTMR_DiffPress_DiffBC : REAL := 0.0; (* Pairwise |ChB - ChC| [mbar] *)
    rTMR_DiffPress_DiffCA : REAL := 0.0; (* Pairwise |ChC - ChA| [mbar] *)
    rTMR_DiffPress_Tolerance : REAL := 5.0; (* Discrepancy deadband tolerance [mbar] *)
    rTMR_DiffPress_TimerChA : REAL := 0.0; (* Channel A discrepancy persistence timer [s] *)
    rTMR_DiffPress_TimerChB : REAL := 0.0; (* Channel B discrepancy persistence timer [s] *)
    rTMR_DiffPress_TimerChC : REAL := 0.0; (* Channel C discrepancy persistence timer [s] *)
    rTMR_DiffPress_TripDelaySec : REAL := 1.50; (* Channel discrepancy trip delay [s] *)
    bTMR_DiffPress_LatchedFaultA : BOOL := FALSE; (* Channel A latched discrepancy fault [boolean] *)
    bTMR_DiffPress_LatchedFaultB : BOOL := FALSE; (* Channel B latched discrepancy fault [boolean] *)
    bTMR_DiffPress_LatchedFaultC : BOOL := FALSE; (* Channel C latched discrepancy fault [boolean] *)
    bTMR_DiffPress_Degraded2oo2 : BOOL := FALSE; (* Operating in 2oo2 degraded voting mode [boolean] *)
    bTMR_DiffPress_Degraded1oo1 : BOOL := FALSE; (* Operating in 1oo1 single-channel mode [boolean] *)
    bTMR_DiffPress_TripleFail : BOOL := FALSE; (* Total 0oo3 triad sensor loss flag [boolean] *)
    rTMR_DiffPress_PrevVoted : REAL := 0.0; (* Previous scan voted value for bumpless hold [mbar] *)
    rTMR_DiffPress_HoldValue : REAL := 0.0; (* Last known good hold value on 0oo3 fault [mbar] *)
    rTMR_DiffPress_MaxSlewRate : REAL := 25.0; (* Bumpless transfer slew rate limit [mbar/s] *)

    (* TMR Triad: TempSparge [deg C] *)
    byTMR_TempSparge_HealthMask : BYTE := 16#07; (* Channel A/B/C healthy bitmask [bits] *)
    rTMR_TempSparge_DiffAB : REAL := 0.0; (* Pairwise |ChA - ChB| [deg C] *)
    rTMR_TempSparge_DiffBC : REAL := 0.0; (* Pairwise |ChB - ChC| [deg C] *)
    rTMR_TempSparge_DiffCA : REAL := 0.0; (* Pairwise |ChC - ChA| [deg C] *)
    rTMR_TempSparge_Tolerance : REAL := 0.8; (* Discrepancy deadband tolerance [deg C] *)
    rTMR_TempSparge_TimerChA : REAL := 0.0; (* Channel A discrepancy persistence timer [s] *)
    rTMR_TempSparge_TimerChB : REAL := 0.0; (* Channel B discrepancy persistence timer [s] *)
    rTMR_TempSparge_TimerChC : REAL := 0.0; (* Channel C discrepancy persistence timer [s] *)
    rTMR_TempSparge_TripDelaySec : REAL := 1.50; (* Channel discrepancy trip delay [s] *)
    bTMR_TempSparge_LatchedFaultA : BOOL := FALSE; (* Channel A latched discrepancy fault [boolean] *)
    bTMR_TempSparge_LatchedFaultB : BOOL := FALSE; (* Channel B latched discrepancy fault [boolean] *)
    bTMR_TempSparge_LatchedFaultC : BOOL := FALSE; (* Channel C latched discrepancy fault [boolean] *)
    bTMR_TempSparge_Degraded2oo2 : BOOL := FALSE; (* Operating in 2oo2 degraded voting mode [boolean] *)
    bTMR_TempSparge_Degraded1oo1 : BOOL := FALSE; (* Operating in 1oo1 single-channel mode [boolean] *)
    bTMR_TempSparge_TripleFail : BOOL := FALSE; (* Total 0oo3 triad sensor loss flag [boolean] *)
    rTMR_TempSparge_PrevVoted : REAL := 0.0; (* Previous scan voted value for bumpless hold [deg C] *)
    rTMR_TempSparge_HoldValue : REAL := 0.0; (* Last known good hold value on 0oo3 fault [deg C] *)
    rTMR_TempSparge_MaxSlewRate : REAL := 25.0; (* Bumpless transfer slew rate limit [deg C/s] *)

    (* TMR Triad: FlowRunoff [hL/h] *)
    byTMR_FlowRunoff_HealthMask : BYTE := 16#07; (* Channel A/B/C healthy bitmask [bits] *)
    rTMR_FlowRunoff_DiffAB : REAL := 0.0; (* Pairwise |ChA - ChB| [hL/h] *)
    rTMR_FlowRunoff_DiffBC : REAL := 0.0; (* Pairwise |ChB - ChC| [hL/h] *)
    rTMR_FlowRunoff_DiffCA : REAL := 0.0; (* Pairwise |ChC - ChA| [hL/h] *)
    rTMR_FlowRunoff_Tolerance : REAL := 15.0; (* Discrepancy deadband tolerance [hL/h] *)
    rTMR_FlowRunoff_TimerChA : REAL := 0.0; (* Channel A discrepancy persistence timer [s] *)
    rTMR_FlowRunoff_TimerChB : REAL := 0.0; (* Channel B discrepancy persistence timer [s] *)
    rTMR_FlowRunoff_TimerChC : REAL := 0.0; (* Channel C discrepancy persistence timer [s] *)
    rTMR_FlowRunoff_TripDelaySec : REAL := 1.50; (* Channel discrepancy trip delay [s] *)
    bTMR_FlowRunoff_LatchedFaultA : BOOL := FALSE; (* Channel A latched discrepancy fault [boolean] *)
    bTMR_FlowRunoff_LatchedFaultB : BOOL := FALSE; (* Channel B latched discrepancy fault [boolean] *)
    bTMR_FlowRunoff_LatchedFaultC : BOOL := FALSE; (* Channel C latched discrepancy fault [boolean] *)
    bTMR_FlowRunoff_Degraded2oo2 : BOOL := FALSE; (* Operating in 2oo2 degraded voting mode [boolean] *)
    bTMR_FlowRunoff_Degraded1oo1 : BOOL := FALSE; (* Operating in 1oo1 single-channel mode [boolean] *)
    bTMR_FlowRunoff_TripleFail : BOOL := FALSE; (* Total 0oo3 triad sensor loss flag [boolean] *)
    rTMR_FlowRunoff_PrevVoted : REAL := 0.0; (* Previous scan voted value for bumpless hold [hL/h] *)
    rTMR_FlowRunoff_HoldValue : REAL := 0.0; (* Last known good hold value on 0oo3 fault [hL/h] *)
    rTMR_FlowRunoff_MaxSlewRate : REAL := 25.0; (* Bumpless transfer slew rate limit [hL/h/s] *)

    (* TMR Triad: Turbidity [EBC] *)
    byTMR_Turbidity_HealthMask : BYTE := 16#07; (* Channel A/B/C healthy bitmask [bits] *)
    rTMR_Turbidity_DiffAB : REAL := 0.0; (* Pairwise |ChA - ChB| [EBC] *)
    rTMR_Turbidity_DiffBC : REAL := 0.0; (* Pairwise |ChB - ChC| [EBC] *)
    rTMR_Turbidity_DiffCA : REAL := 0.0; (* Pairwise |ChC - ChA| [EBC] *)
    rTMR_Turbidity_Tolerance : REAL := 3.0; (* Discrepancy deadband tolerance [EBC] *)
    rTMR_Turbidity_TimerChA : REAL := 0.0; (* Channel A discrepancy persistence timer [s] *)
    rTMR_Turbidity_TimerChB : REAL := 0.0; (* Channel B discrepancy persistence timer [s] *)
    rTMR_Turbidity_TimerChC : REAL := 0.0; (* Channel C discrepancy persistence timer [s] *)
    rTMR_Turbidity_TripDelaySec : REAL := 2.00; (* Channel discrepancy trip delay [s] *)
    bTMR_Turbidity_LatchedFaultA : BOOL := FALSE; (* Channel A latched discrepancy fault [boolean] *)
    bTMR_Turbidity_LatchedFaultB : BOOL := FALSE; (* Channel B latched discrepancy fault [boolean] *)
    bTMR_Turbidity_LatchedFaultC : BOOL := FALSE; (* Channel C latched discrepancy fault [boolean] *)
    bTMR_Turbidity_Degraded2oo2 : BOOL := FALSE; (* Operating in 2oo2 degraded voting mode [boolean] *)
    bTMR_Turbidity_Degraded1oo1 : BOOL := FALSE; (* Operating in 1oo1 single-channel mode [boolean] *)
    bTMR_Turbidity_TripleFail : BOOL := FALSE; (* Total 0oo3 triad sensor loss flag [boolean] *)
    rTMR_Turbidity_PrevVoted : REAL := 0.0; (* Previous scan voted value for bumpless hold [EBC] *)
    rTMR_Turbidity_HoldValue : REAL := 0.0; (* Last known good hold value on 0oo3 fault [EBC] *)
    rTMR_Turbidity_MaxSlewRate : REAL := 25.0; (* Bumpless transfer slew rate limit [EBC/s] *)

    (* TMR Triad: RakePos [mm] *)
    byTMR_RakePos_HealthMask : BYTE := 16#07; (* Channel A/B/C healthy bitmask [bits] *)
    rTMR_RakePos_DiffAB : REAL := 0.0; (* Pairwise |ChA - ChB| [mm] *)
    rTMR_RakePos_DiffBC : REAL := 0.0; (* Pairwise |ChB - ChC| [mm] *)
    rTMR_RakePos_DiffCA : REAL := 0.0; (* Pairwise |ChC - ChA| [mm] *)
    rTMR_RakePos_Tolerance : REAL := 4.0; (* Discrepancy deadband tolerance [mm] *)
    rTMR_RakePos_TimerChA : REAL := 0.0; (* Channel A discrepancy persistence timer [s] *)
    rTMR_RakePos_TimerChB : REAL := 0.0; (* Channel B discrepancy persistence timer [s] *)
    rTMR_RakePos_TimerChC : REAL := 0.0; (* Channel C discrepancy persistence timer [s] *)
    rTMR_RakePos_TripDelaySec : REAL := 1.00; (* Channel discrepancy trip delay [s] *)
    bTMR_RakePos_LatchedFaultA : BOOL := FALSE; (* Channel A latched discrepancy fault [boolean] *)
    bTMR_RakePos_LatchedFaultB : BOOL := FALSE; (* Channel B latched discrepancy fault [boolean] *)
    bTMR_RakePos_LatchedFaultC : BOOL := FALSE; (* Channel C latched discrepancy fault [boolean] *)
    bTMR_RakePos_Degraded2oo2 : BOOL := FALSE; (* Operating in 2oo2 degraded voting mode [boolean] *)
    bTMR_RakePos_Degraded1oo1 : BOOL := FALSE; (* Operating in 1oo1 single-channel mode [boolean] *)
    bTMR_RakePos_TripleFail : BOOL := FALSE; (* Total 0oo3 triad sensor loss flag [boolean] *)
    rTMR_RakePos_PrevVoted : REAL := 0.0; (* Previous scan voted value for bumpless hold [mm] *)
    rTMR_RakePos_HoldValue : REAL := 0.0; (* Last known good hold value on 0oo3 fault [mm] *)
    rTMR_RakePos_MaxSlewRate : REAL := 25.0; (* Bumpless transfer slew rate limit [mm/s] *)

    (* TMR Triad: RakeSpeed [rpm] *)
    byTMR_RakeSpeed_HealthMask : BYTE := 16#07; (* Channel A/B/C healthy bitmask [bits] *)
    rTMR_RakeSpeed_DiffAB : REAL := 0.0; (* Pairwise |ChA - ChB| [rpm] *)
    rTMR_RakeSpeed_DiffBC : REAL := 0.0; (* Pairwise |ChB - ChC| [rpm] *)
    rTMR_RakeSpeed_DiffCA : REAL := 0.0; (* Pairwise |ChC - ChA| [rpm] *)
    rTMR_RakeSpeed_Tolerance : REAL := 0.25; (* Discrepancy deadband tolerance [rpm] *)
    rTMR_RakeSpeed_TimerChA : REAL := 0.0; (* Channel A discrepancy persistence timer [s] *)
    rTMR_RakeSpeed_TimerChB : REAL := 0.0; (* Channel B discrepancy persistence timer [s] *)
    rTMR_RakeSpeed_TimerChC : REAL := 0.0; (* Channel C discrepancy persistence timer [s] *)
    rTMR_RakeSpeed_TripDelaySec : REAL := 1.20; (* Channel discrepancy trip delay [s] *)
    bTMR_RakeSpeed_LatchedFaultA : BOOL := FALSE; (* Channel A latched discrepancy fault [boolean] *)
    bTMR_RakeSpeed_LatchedFaultB : BOOL := FALSE; (* Channel B latched discrepancy fault [boolean] *)
    bTMR_RakeSpeed_LatchedFaultC : BOOL := FALSE; (* Channel C latched discrepancy fault [boolean] *)
    bTMR_RakeSpeed_Degraded2oo2 : BOOL := FALSE; (* Operating in 2oo2 degraded voting mode [boolean] *)
    bTMR_RakeSpeed_Degraded1oo1 : BOOL := FALSE; (* Operating in 1oo1 single-channel mode [boolean] *)
    bTMR_RakeSpeed_TripleFail : BOOL := FALSE; (* Total 0oo3 triad sensor loss flag [boolean] *)
    rTMR_RakeSpeed_PrevVoted : REAL := 0.0; (* Previous scan voted value for bumpless hold [rpm] *)
    rTMR_RakeSpeed_HoldValue : REAL := 0.0; (* Last known good hold value on 0oo3 fault [rpm] *)
    rTMR_RakeSpeed_MaxSlewRate : REAL := 25.0; (* Bumpless transfer slew rate limit [rpm/s] *)

    (* === Phase 2: 8x8 Discrete State-Space Model & Cyber-Physical Observer Variables === *)
    (* States: x1=dP_bed[mbar], x2=K_perm[mD], x3=h_rake[mm], x4=Q_runoff[hL/h], *)
    (*         x5=Turb_EBC[EBC], x6=T_sparge[deg C], x7=T_bed[deg C], x8=Extract[deg Plato] *)
    rMatA_1_1, rMatA_1_2, rMatA_1_3, rMatA_1_4, rMatA_1_5, rMatA_1_6, rMatA_1_7, rMatA_1_8 : REAL := 0.0; (* Discrete State Matrix A Row 1 [8x8] *)
    rMatA_2_1, rMatA_2_2, rMatA_2_3, rMatA_2_4, rMatA_2_5, rMatA_2_6, rMatA_2_7, rMatA_2_8 : REAL := 0.0; (* Discrete State Matrix A Row 2 [8x8] *)
    rMatA_3_1, rMatA_3_2, rMatA_3_3, rMatA_3_4, rMatA_3_5, rMatA_3_6, rMatA_3_7, rMatA_3_8 : REAL := 0.0; (* Discrete State Matrix A Row 3 [8x8] *)
    rMatA_4_1, rMatA_4_2, rMatA_4_3, rMatA_4_4, rMatA_4_5, rMatA_4_6, rMatA_4_7, rMatA_4_8 : REAL := 0.0; (* Discrete State Matrix A Row 4 [8x8] *)
    rMatA_5_1, rMatA_5_2, rMatA_5_3, rMatA_5_4, rMatA_5_5, rMatA_5_6, rMatA_5_7, rMatA_5_8 : REAL := 0.0; (* Discrete State Matrix A Row 5 [8x8] *)
    rMatA_6_1, rMatA_6_2, rMatA_6_3, rMatA_6_4, rMatA_6_5, rMatA_6_6, rMatA_6_7, rMatA_6_8 : REAL := 0.0; (* Discrete State Matrix A Row 6 [8x8] *)
    rMatA_7_1, rMatA_7_2, rMatA_7_3, rMatA_7_4, rMatA_7_5, rMatA_7_6, rMatA_7_7, rMatA_7_8 : REAL := 0.0; (* Discrete State Matrix A Row 7 [8x8] *)
    rMatA_8_1, rMatA_8_2, rMatA_8_3, rMatA_8_4, rMatA_8_5, rMatA_8_6, rMatA_8_7, rMatA_8_8 : REAL := 0.0; (* Discrete State Matrix A Row 8 [8x8] *)
    rMatB_1_1, rMatB_1_2, rMatB_1_3, rMatB_1_4, rMatB_1_5, rMatB_1_6, rMatB_1_7, rMatB_1_8 : REAL := 0.0; (* Discrete Input Matrix B Row 1 [8x8] *)
    rMatB_2_1, rMatB_2_2, rMatB_2_3, rMatB_2_4, rMatB_2_5, rMatB_2_6, rMatB_2_7, rMatB_2_8 : REAL := 0.0; (* Discrete Input Matrix B Row 2 [8x8] *)
    rMatB_3_1, rMatB_3_2, rMatB_3_3, rMatB_3_4, rMatB_3_5, rMatB_3_6, rMatB_3_7, rMatB_3_8 : REAL := 0.0; (* Discrete Input Matrix B Row 3 [8x8] *)
    rMatB_4_1, rMatB_4_2, rMatB_4_3, rMatB_4_4, rMatB_4_5, rMatB_4_6, rMatB_4_7, rMatB_4_8 : REAL := 0.0; (* Discrete Input Matrix B Row 4 [8x8] *)
    rMatB_5_1, rMatB_5_2, rMatB_5_3, rMatB_5_4, rMatB_5_5, rMatB_5_6, rMatB_5_7, rMatB_5_8 : REAL := 0.0; (* Discrete Input Matrix B Row 5 [8x8] *)
    rMatB_6_1, rMatB_6_2, rMatB_6_3, rMatB_6_4, rMatB_6_5, rMatB_6_6, rMatB_6_7, rMatB_6_8 : REAL := 0.0; (* Discrete Input Matrix B Row 6 [8x8] *)
    rMatB_7_1, rMatB_7_2, rMatB_7_3, rMatB_7_4, rMatB_7_5, rMatB_7_6, rMatB_7_7, rMatB_7_8 : REAL := 0.0; (* Discrete Input Matrix B Row 7 [8x8] *)
    rMatB_8_1, rMatB_8_2, rMatB_8_3, rMatB_8_4, rMatB_8_5, rMatB_8_6, rMatB_8_7, rMatB_8_8 : REAL := 0.0; (* Discrete Input Matrix B Row 8 [8x8] *)
    rMatC_1_1, rMatC_1_2, rMatC_1_3, rMatC_1_4, rMatC_1_5, rMatC_1_6, rMatC_1_7, rMatC_1_8 : REAL := 0.0; (* Output Observation Matrix C Row 1 [8x8] *)
    rMatC_2_1, rMatC_2_2, rMatC_2_3, rMatC_2_4, rMatC_2_5, rMatC_2_6, rMatC_2_7, rMatC_2_8 : REAL := 0.0; (* Output Observation Matrix C Row 2 [8x8] *)
    rMatC_3_1, rMatC_3_2, rMatC_3_3, rMatC_3_4, rMatC_3_5, rMatC_3_6, rMatC_3_7, rMatC_3_8 : REAL := 0.0; (* Output Observation Matrix C Row 3 [8x8] *)
    rMatC_4_1, rMatC_4_2, rMatC_4_3, rMatC_4_4, rMatC_4_5, rMatC_4_6, rMatC_4_7, rMatC_4_8 : REAL := 0.0; (* Output Observation Matrix C Row 4 [8x8] *)
    rMatC_5_1, rMatC_5_2, rMatC_5_3, rMatC_5_4, rMatC_5_5, rMatC_5_6, rMatC_5_7, rMatC_5_8 : REAL := 0.0; (* Output Observation Matrix C Row 5 [8x8] *)
    rMatC_6_1, rMatC_6_2, rMatC_6_3, rMatC_6_4, rMatC_6_5, rMatC_6_6, rMatC_6_7, rMatC_6_8 : REAL := 0.0; (* Output Observation Matrix C Row 6 [8x8] *)
    rMatC_7_1, rMatC_7_2, rMatC_7_3, rMatC_7_4, rMatC_7_5, rMatC_7_6, rMatC_7_7, rMatC_7_8 : REAL := 0.0; (* Output Observation Matrix C Row 7 [8x8] *)
    rMatC_8_1, rMatC_8_2, rMatC_8_3, rMatC_8_4, rMatC_8_5, rMatC_8_6, rMatC_8_7, rMatC_8_8 : REAL := 0.0; (* Output Observation Matrix C Row 8 [8x8] *)
    rMatD_1_1, rMatD_1_2, rMatD_1_3, rMatD_1_4, rMatD_1_5, rMatD_1_6, rMatD_1_7, rMatD_1_8 : REAL := 0.0; (* Direct Feedthrough Matrix D Row 1 [8x8] *)
    rMatD_2_1, rMatD_2_2, rMatD_2_3, rMatD_2_4, rMatD_2_5, rMatD_2_6, rMatD_2_7, rMatD_2_8 : REAL := 0.0; (* Direct Feedthrough Matrix D Row 2 [8x8] *)
    rMatD_3_1, rMatD_3_2, rMatD_3_3, rMatD_3_4, rMatD_3_5, rMatD_3_6, rMatD_3_7, rMatD_3_8 : REAL := 0.0; (* Direct Feedthrough Matrix D Row 3 [8x8] *)
    rMatD_4_1, rMatD_4_2, rMatD_4_3, rMatD_4_4, rMatD_4_5, rMatD_4_6, rMatD_4_7, rMatD_4_8 : REAL := 0.0; (* Direct Feedthrough Matrix D Row 4 [8x8] *)
    rMatD_5_1, rMatD_5_2, rMatD_5_3, rMatD_5_4, rMatD_5_5, rMatD_5_6, rMatD_5_7, rMatD_5_8 : REAL := 0.0; (* Direct Feedthrough Matrix D Row 5 [8x8] *)
    rMatD_6_1, rMatD_6_2, rMatD_6_3, rMatD_6_4, rMatD_6_5, rMatD_6_6, rMatD_6_7, rMatD_6_8 : REAL := 0.0; (* Direct Feedthrough Matrix D Row 6 [8x8] *)
    rMatD_7_1, rMatD_7_2, rMatD_7_3, rMatD_7_4, rMatD_7_5, rMatD_7_6, rMatD_7_7, rMatD_7_8 : REAL := 0.0; (* Direct Feedthrough Matrix D Row 7 [8x8] *)
    rMatD_8_1, rMatD_8_2, rMatD_8_3, rMatD_8_4, rMatD_8_5, rMatD_8_6, rMatD_8_7, rMatD_8_8 : REAL := 0.0; (* Direct Feedthrough Matrix D Row 8 [8x8] *)
    rMatL_1_1, rMatL_1_2, rMatL_1_3, rMatL_1_4, rMatL_1_5, rMatL_1_6, rMatL_1_7, rMatL_1_8 : REAL := 0.0; (* Luenberger Observer Gain L Row 1 [8x8] *)
    rMatL_2_1, rMatL_2_2, rMatL_2_3, rMatL_2_4, rMatL_2_5, rMatL_2_6, rMatL_2_7, rMatL_2_8 : REAL := 0.0; (* Luenberger Observer Gain L Row 2 [8x8] *)
    rMatL_3_1, rMatL_3_2, rMatL_3_3, rMatL_3_4, rMatL_3_5, rMatL_3_6, rMatL_3_7, rMatL_3_8 : REAL := 0.0; (* Luenberger Observer Gain L Row 3 [8x8] *)
    rMatL_4_1, rMatL_4_2, rMatL_4_3, rMatL_4_4, rMatL_4_5, rMatL_4_6, rMatL_4_7, rMatL_4_8 : REAL := 0.0; (* Luenberger Observer Gain L Row 4 [8x8] *)
    rMatL_5_1, rMatL_5_2, rMatL_5_3, rMatL_5_4, rMatL_5_5, rMatL_5_6, rMatL_5_7, rMatL_5_8 : REAL := 0.0; (* Luenberger Observer Gain L Row 5 [8x8] *)
    rMatL_6_1, rMatL_6_2, rMatL_6_3, rMatL_6_4, rMatL_6_5, rMatL_6_6, rMatL_6_7, rMatL_6_8 : REAL := 0.0; (* Luenberger Observer Gain L Row 6 [8x8] *)
    rMatL_7_1, rMatL_7_2, rMatL_7_3, rMatL_7_4, rMatL_7_5, rMatL_7_6, rMatL_7_7, rMatL_7_8 : REAL := 0.0; (* Luenberger Observer Gain L Row 7 [8x8] *)
    rMatL_8_1, rMatL_8_2, rMatL_8_3, rMatL_8_4, rMatL_8_5, rMatL_8_6, rMatL_8_7, rMatL_8_8 : REAL := 0.0; (* Luenberger Observer Gain L Row 8 [8x8] *)

    rStateX_1, rStateX_2, rStateX_3, rStateX_4, rStateX_5, rStateX_6, rStateX_7, rStateX_8 : REAL := 0.0; (* Estimated state vector x_hat [1..8] *)
    rStateX_Next_1, rStateX_Next_2, rStateX_Next_3, rStateX_Next_4, rStateX_Next_5, rStateX_Next_6, rStateX_Next_7, rStateX_Next_8 : REAL := 0.0; (* Propagated state vector x_hat_next [1..8] *)
    rStateX_Ref_1, rStateX_Ref_2, rStateX_Ref_3, rStateX_Ref_4, rStateX_Ref_5, rStateX_Ref_6, rStateX_Ref_7, rStateX_Ref_8 : REAL := 0.0; (* MPC reference trajectory x_ref [1..8] *)
    rInputU_1, rInputU_2, rInputU_3, rInputU_4, rInputU_5, rInputU_6, rInputU_7, rInputU_8 : REAL := 0.0; (* Applied control input vector u [1..8] *)
    rInputU_Prev_1, rInputU_Prev_2, rInputU_Prev_3, rInputU_Prev_4, rInputU_Prev_5, rInputU_Prev_6, rInputU_Prev_7, rInputU_Prev_8 : REAL := 0.0; (* Previous scan applied input u_prev [1..8] *)
    rInputU_Ref_1, rInputU_Ref_2, rInputU_Ref_3, rInputU_Ref_4, rInputU_Ref_5, rInputU_Ref_6, rInputU_Ref_7, rInputU_Ref_8 : REAL := 0.0; (* Steady-state nominal input u_ref [1..8] *)
    rMeasY_1, rMeasY_2, rMeasY_3, rMeasY_4, rMeasY_5, rMeasY_6, rMeasY_7, rMeasY_8 : REAL := 0.0; (* Plant measurement vector y_meas [1..8] *)
    rPredY_1, rPredY_2, rPredY_3, rPredY_4, rPredY_5, rPredY_6, rPredY_7, rPredY_8 : REAL := 0.0; (* Observer predicted output y_hat [1..8] *)
    rInnovE_1, rInnovE_2, rInnovE_3, rInnovE_4, rInnovE_5, rInnovE_6, rInnovE_7, rInnovE_8 : REAL := 0.0; (* Observer innovation residual e [1..8] *)

    (* First-Principles Darcy-Kozeny-Carman & Brewing Rheology Internals *)
    rWortDynViscosity_mPas : REAL := 0.65; (* Wort dynamic viscosity mu(T, Plato) [mPa*s] *)
    rBedVoidFraction_Eps : REAL := 0.42; (* Spent grain bed porosity epsilon [0..1] *)
    rBedParticleDiam_Mm : REAL := 1.85; (* Effective crushed malt hull particle diameter [mm] *)
    rBedHydraulicRes : REAL := 0.25; (* Apparent Darcy filtration resistance [mbar/(hL/h)] *)
    rChannelingIndex : REAL := 0.0; (* Radial zone dP dispersion unevenness [mbar] *)
    rZoneMeanDiffPress : REAL := 0.0; (* Arithmetic mean across 4 radial dP zones [mbar] *)
    rVorlaufClaritySlope : REAL := 0.0; (* Filtered turbidity time derivative d(EBC)/dt [EBC/s] *)
    rPrevTurbidityFiltered : REAL := 0.0; (* Previous scan filtered turbidity [EBC] *)
    rExtractMassCollected_Kg : REAL := 0.0; (* Integrated sucrose/maltose extract mass [kg] *)
    rTheoreticalExtract_Kg : REAL := 16500.0; (* Theoretical laboratory fine-grind extract [kg] *)

    (* === Phase 3: Receding-Horizon MPC Unrolled Trajectory Variables (N = 8, 8 States, 8 Inputs) === *)
    rMPC_Q_1 : REAL := 1.0; (* Stage state penalty weight Q(1,1) *)
    rMPC_R_1 : REAL := 0.1; (* Stage actuator penalty weight R(1,1) *)
    rMPC_P_1 : REAL := 2.0; (* Terminal state penalty weight P(1,1) *)
    rMPC_Q_2 : REAL := 1.0; (* Stage state penalty weight Q(2,2) *)
    rMPC_R_2 : REAL := 0.1; (* Stage actuator penalty weight R(2,2) *)
    rMPC_P_2 : REAL := 2.0; (* Terminal state penalty weight P(2,2) *)
    rMPC_Q_3 : REAL := 1.0; (* Stage state penalty weight Q(3,3) *)
    rMPC_R_3 : REAL := 0.1; (* Stage actuator penalty weight R(3,3) *)
    rMPC_P_3 : REAL := 2.0; (* Terminal state penalty weight P(3,3) *)
    rMPC_Q_4 : REAL := 1.0; (* Stage state penalty weight Q(4,4) *)
    rMPC_R_4 : REAL := 0.1; (* Stage actuator penalty weight R(4,4) *)
    rMPC_P_4 : REAL := 2.0; (* Terminal state penalty weight P(4,4) *)
    rMPC_Q_5 : REAL := 1.0; (* Stage state penalty weight Q(5,5) *)
    rMPC_R_5 : REAL := 0.1; (* Stage actuator penalty weight R(5,5) *)
    rMPC_P_5 : REAL := 2.0; (* Terminal state penalty weight P(5,5) *)
    rMPC_Q_6 : REAL := 1.0; (* Stage state penalty weight Q(6,6) *)
    rMPC_R_6 : REAL := 0.1; (* Stage actuator penalty weight R(6,6) *)
    rMPC_P_6 : REAL := 2.0; (* Terminal state penalty weight P(6,6) *)
    rMPC_Q_7 : REAL := 1.0; (* Stage state penalty weight Q(7,7) *)
    rMPC_R_7 : REAL := 0.1; (* Stage actuator penalty weight R(7,7) *)
    rMPC_P_7 : REAL := 2.0; (* Terminal state penalty weight P(7,7) *)
    rMPC_Q_8 : REAL := 1.0; (* Stage state penalty weight Q(8,8) *)
    rMPC_R_8 : REAL := 0.1; (* Stage actuator penalty weight R(8,8) *)
    rMPC_P_8 : REAL := 2.0; (* Terminal state penalty weight P(8,8) *)
    rMPC_StepAlpha : REAL := 0.0045; (* Projected gradient descent learning rate [scalar] *)
    rMPC_TotalCost : REAL := 0.0; (* Unrolled quadratic objective J(X,U) [cost] *)
    rMPC_PrevCost : REAL := 0.0; (* Previous iteration objective for convergence check [cost] *)
    rMPC_BarrierPenalty : REAL := 0.0; (* Soft-barrier dP bed collapse penalty [cost] *)
    bMPC_Converged : BOOL := FALSE; (* PGD convergence diagnostic indicator [boolean] *)

    rMPC_X_h0_1, rMPC_X_h0_2, rMPC_X_h0_3, rMPC_X_h0_4, rMPC_X_h0_5, rMPC_X_h0_6, rMPC_X_h0_7, rMPC_X_h0_8 : REAL := 0.0; (* MPC predicted state horizon h=0 [1..8] *)
    rMPC_Lam_h0_1, rMPC_Lam_h0_2, rMPC_Lam_h0_3, rMPC_Lam_h0_4, rMPC_Lam_h0_5, rMPC_Lam_h0_6, rMPC_Lam_h0_7, rMPC_Lam_h0_8 : REAL := 0.0; (* MPC adjoint costate horizon h=0 [1..8] *)
    rMPC_X_h1_1, rMPC_X_h1_2, rMPC_X_h1_3, rMPC_X_h1_4, rMPC_X_h1_5, rMPC_X_h1_6, rMPC_X_h1_7, rMPC_X_h1_8 : REAL := 0.0; (* MPC predicted state horizon h=1 [1..8] *)
    rMPC_Lam_h1_1, rMPC_Lam_h1_2, rMPC_Lam_h1_3, rMPC_Lam_h1_4, rMPC_Lam_h1_5, rMPC_Lam_h1_6, rMPC_Lam_h1_7, rMPC_Lam_h1_8 : REAL := 0.0; (* MPC adjoint costate horizon h=1 [1..8] *)
    rMPC_X_h2_1, rMPC_X_h2_2, rMPC_X_h2_3, rMPC_X_h2_4, rMPC_X_h2_5, rMPC_X_h2_6, rMPC_X_h2_7, rMPC_X_h2_8 : REAL := 0.0; (* MPC predicted state horizon h=2 [1..8] *)
    rMPC_Lam_h2_1, rMPC_Lam_h2_2, rMPC_Lam_h2_3, rMPC_Lam_h2_4, rMPC_Lam_h2_5, rMPC_Lam_h2_6, rMPC_Lam_h2_7, rMPC_Lam_h2_8 : REAL := 0.0; (* MPC adjoint costate horizon h=2 [1..8] *)
    rMPC_X_h3_1, rMPC_X_h3_2, rMPC_X_h3_3, rMPC_X_h3_4, rMPC_X_h3_5, rMPC_X_h3_6, rMPC_X_h3_7, rMPC_X_h3_8 : REAL := 0.0; (* MPC predicted state horizon h=3 [1..8] *)
    rMPC_Lam_h3_1, rMPC_Lam_h3_2, rMPC_Lam_h3_3, rMPC_Lam_h3_4, rMPC_Lam_h3_5, rMPC_Lam_h3_6, rMPC_Lam_h3_7, rMPC_Lam_h3_8 : REAL := 0.0; (* MPC adjoint costate horizon h=3 [1..8] *)
    rMPC_X_h4_1, rMPC_X_h4_2, rMPC_X_h4_3, rMPC_X_h4_4, rMPC_X_h4_5, rMPC_X_h4_6, rMPC_X_h4_7, rMPC_X_h4_8 : REAL := 0.0; (* MPC predicted state horizon h=4 [1..8] *)
    rMPC_Lam_h4_1, rMPC_Lam_h4_2, rMPC_Lam_h4_3, rMPC_Lam_h4_4, rMPC_Lam_h4_5, rMPC_Lam_h4_6, rMPC_Lam_h4_7, rMPC_Lam_h4_8 : REAL := 0.0; (* MPC adjoint costate horizon h=4 [1..8] *)
    rMPC_X_h5_1, rMPC_X_h5_2, rMPC_X_h5_3, rMPC_X_h5_4, rMPC_X_h5_5, rMPC_X_h5_6, rMPC_X_h5_7, rMPC_X_h5_8 : REAL := 0.0; (* MPC predicted state horizon h=5 [1..8] *)
    rMPC_Lam_h5_1, rMPC_Lam_h5_2, rMPC_Lam_h5_3, rMPC_Lam_h5_4, rMPC_Lam_h5_5, rMPC_Lam_h5_6, rMPC_Lam_h5_7, rMPC_Lam_h5_8 : REAL := 0.0; (* MPC adjoint costate horizon h=5 [1..8] *)
    rMPC_X_h6_1, rMPC_X_h6_2, rMPC_X_h6_3, rMPC_X_h6_4, rMPC_X_h6_5, rMPC_X_h6_6, rMPC_X_h6_7, rMPC_X_h6_8 : REAL := 0.0; (* MPC predicted state horizon h=6 [1..8] *)
    rMPC_Lam_h6_1, rMPC_Lam_h6_2, rMPC_Lam_h6_3, rMPC_Lam_h6_4, rMPC_Lam_h6_5, rMPC_Lam_h6_6, rMPC_Lam_h6_7, rMPC_Lam_h6_8 : REAL := 0.0; (* MPC adjoint costate horizon h=6 [1..8] *)
    rMPC_X_h7_1, rMPC_X_h7_2, rMPC_X_h7_3, rMPC_X_h7_4, rMPC_X_h7_5, rMPC_X_h7_6, rMPC_X_h7_7, rMPC_X_h7_8 : REAL := 0.0; (* MPC predicted state horizon h=7 [1..8] *)
    rMPC_Lam_h7_1, rMPC_Lam_h7_2, rMPC_Lam_h7_3, rMPC_Lam_h7_4, rMPC_Lam_h7_5, rMPC_Lam_h7_6, rMPC_Lam_h7_7, rMPC_Lam_h7_8 : REAL := 0.0; (* MPC adjoint costate horizon h=7 [1..8] *)
    rMPC_X_h8_1, rMPC_X_h8_2, rMPC_X_h8_3, rMPC_X_h8_4, rMPC_X_h8_5, rMPC_X_h8_6, rMPC_X_h8_7, rMPC_X_h8_8 : REAL := 0.0; (* MPC predicted state horizon h=8 [1..8] *)
    rMPC_Lam_h8_1, rMPC_Lam_h8_2, rMPC_Lam_h8_3, rMPC_Lam_h8_4, rMPC_Lam_h8_5, rMPC_Lam_h8_6, rMPC_Lam_h8_7, rMPC_Lam_h8_8 : REAL := 0.0; (* MPC adjoint costate horizon h=8 [1..8] *)
    rMPC_U_h0_1, rMPC_U_h0_2, rMPC_U_h0_3, rMPC_U_h0_4, rMPC_U_h0_5, rMPC_U_h0_6, rMPC_U_h0_7, rMPC_U_h0_8 : REAL := 0.0; (* MPC candidate input horizon h=0 [1..8] *)
    rMPC_Grad_h0_1, rMPC_Grad_h0_2, rMPC_Grad_h0_3, rMPC_Grad_h0_4, rMPC_Grad_h0_5, rMPC_Grad_h0_6, rMPC_Grad_h0_7, rMPC_Grad_h0_8 : REAL := 0.0; (* MPC objective gradient dJ/du h=0 [1..8] *)
    rMPC_U_h1_1, rMPC_U_h1_2, rMPC_U_h1_3, rMPC_U_h1_4, rMPC_U_h1_5, rMPC_U_h1_6, rMPC_U_h1_7, rMPC_U_h1_8 : REAL := 0.0; (* MPC candidate input horizon h=1 [1..8] *)
    rMPC_Grad_h1_1, rMPC_Grad_h1_2, rMPC_Grad_h1_3, rMPC_Grad_h1_4, rMPC_Grad_h1_5, rMPC_Grad_h1_6, rMPC_Grad_h1_7, rMPC_Grad_h1_8 : REAL := 0.0; (* MPC objective gradient dJ/du h=1 [1..8] *)
    rMPC_U_h2_1, rMPC_U_h2_2, rMPC_U_h2_3, rMPC_U_h2_4, rMPC_U_h2_5, rMPC_U_h2_6, rMPC_U_h2_7, rMPC_U_h2_8 : REAL := 0.0; (* MPC candidate input horizon h=2 [1..8] *)
    rMPC_Grad_h2_1, rMPC_Grad_h2_2, rMPC_Grad_h2_3, rMPC_Grad_h2_4, rMPC_Grad_h2_5, rMPC_Grad_h2_6, rMPC_Grad_h2_7, rMPC_Grad_h2_8 : REAL := 0.0; (* MPC objective gradient dJ/du h=2 [1..8] *)
    rMPC_U_h3_1, rMPC_U_h3_2, rMPC_U_h3_3, rMPC_U_h3_4, rMPC_U_h3_5, rMPC_U_h3_6, rMPC_U_h3_7, rMPC_U_h3_8 : REAL := 0.0; (* MPC candidate input horizon h=3 [1..8] *)
    rMPC_Grad_h3_1, rMPC_Grad_h3_2, rMPC_Grad_h3_3, rMPC_Grad_h3_4, rMPC_Grad_h3_5, rMPC_Grad_h3_6, rMPC_Grad_h3_7, rMPC_Grad_h3_8 : REAL := 0.0; (* MPC objective gradient dJ/du h=3 [1..8] *)
    rMPC_U_h4_1, rMPC_U_h4_2, rMPC_U_h4_3, rMPC_U_h4_4, rMPC_U_h4_5, rMPC_U_h4_6, rMPC_U_h4_7, rMPC_U_h4_8 : REAL := 0.0; (* MPC candidate input horizon h=4 [1..8] *)
    rMPC_Grad_h4_1, rMPC_Grad_h4_2, rMPC_Grad_h4_3, rMPC_Grad_h4_4, rMPC_Grad_h4_5, rMPC_Grad_h4_6, rMPC_Grad_h4_7, rMPC_Grad_h4_8 : REAL := 0.0; (* MPC objective gradient dJ/du h=4 [1..8] *)
    rMPC_U_h5_1, rMPC_U_h5_2, rMPC_U_h5_3, rMPC_U_h5_4, rMPC_U_h5_5, rMPC_U_h5_6, rMPC_U_h5_7, rMPC_U_h5_8 : REAL := 0.0; (* MPC candidate input horizon h=5 [1..8] *)
    rMPC_Grad_h5_1, rMPC_Grad_h5_2, rMPC_Grad_h5_3, rMPC_Grad_h5_4, rMPC_Grad_h5_5, rMPC_Grad_h5_6, rMPC_Grad_h5_7, rMPC_Grad_h5_8 : REAL := 0.0; (* MPC objective gradient dJ/du h=5 [1..8] *)
    rMPC_U_h6_1, rMPC_U_h6_2, rMPC_U_h6_3, rMPC_U_h6_4, rMPC_U_h6_5, rMPC_U_h6_6, rMPC_U_h6_7, rMPC_U_h6_8 : REAL := 0.0; (* MPC candidate input horizon h=6 [1..8] *)
    rMPC_Grad_h6_1, rMPC_Grad_h6_2, rMPC_Grad_h6_3, rMPC_Grad_h6_4, rMPC_Grad_h6_5, rMPC_Grad_h6_6, rMPC_Grad_h6_7, rMPC_Grad_h6_8 : REAL := 0.0; (* MPC objective gradient dJ/du h=6 [1..8] *)
    rMPC_U_h7_1, rMPC_U_h7_2, rMPC_U_h7_3, rMPC_U_h7_4, rMPC_U_h7_5, rMPC_U_h7_6, rMPC_U_h7_7, rMPC_U_h7_8 : REAL := 0.0; (* MPC candidate input horizon h=7 [1..8] *)
    rMPC_Grad_h7_1, rMPC_Grad_h7_2, rMPC_Grad_h7_3, rMPC_Grad_h7_4, rMPC_Grad_h7_5, rMPC_Grad_h7_6, rMPC_Grad_h7_7, rMPC_Grad_h7_8 : REAL := 0.0; (* MPC objective gradient dJ/du h=7 [1..8] *)

    (* Cascade PID & Actuator Conditioning Internal Memory *)
    rPID_SpargeTemp_Integ : REAL := 0.0; (* Sparge 78 C PID integral accumulator [%] *)
    rPID_SpargeTemp_PrevErr : REAL := 0.0; (* Sparge 78 C PID previous error [deg C] *)
    rPID_SpargeTemp_Out : REAL := 50.0; (* Sparge split-range thermal valve demand [0..100%] *)
    rPID_GrantLevel_Integ : REAL := 0.0; (* Grant vessel level balancing integral [hL/h] *)
    rPID_RunoffFlow_Integ : REAL := 0.0; (* Runoff flow trim integral [%] *)
    rZone1Bias : REAL := 0.0; (* Radial Zone 1 dP balancing valve bias [%] *)
    rZone2Bias : REAL := 0.0; (* Radial Zone 2 dP balancing valve bias [%] *)
    rZone3Bias : REAL := 0.0; (* Radial Zone 3 dP balancing valve bias [%] *)
    rZone4Bias : REAL := 0.0; (* Radial Zone 4 dP balancing valve bias [%] *)
    rVorlaufClearTimerSec : REAL := 0.0; (* Stable clarity dwell timer before Kettle switch [s] *)
    rVorlaufDirtyTimerSec : REAL := 0.0; (* Turbidity spike dwell timer before Vorlauf revert [s] *)
    bVorlaufAutoKettleLatched : BOOL := FALSE; (* Bumpless Vorlauf-to-Kettle hysteresis latch [boolean] *)
    rRakeDeepCutCycleTimerSec : REAL := 0.0; (* Periodic deep-cut anti-channeling schedule clock [s] *)

    (* === Phase 4: 17-State PackML FSM & Sub-Phase Control Flags === *)
    iPackMLPrevState : INT := 0; (* Previous scan PackML state for entry actions [index] *)
    bUnderletComplete : BOOL := FALSE; (* False bottom underlet fill satisfied [boolean] *)
    bMashSettledComplete : BOOL := FALSE; (* Mash bed settling rest satisfied [boolean] *)
    bVorlaufPassed : BOOL := FALSE; (* Initial Vorlauf clarity specification achieved [boolean] *)
    bFirstWortComplete : BOOL := FALSE; (* First wort draw-down threshold achieved [boolean] *)
    bSpargeComplete : BOOL := FALSE; (* Total sparge volume or last-runnings Plato reached [boolean] *)
    bFinalDrainComplete : BOOL := FALSE; (* Spent grain bed liquid drainage complete [boolean] *)
    bSpentGrainPlowComplete : BOOL := FALSE; (* Spent grain discharge plowing complete [boolean] *)
    bCIPSequenceComplete : BOOL := FALSE; (* Automated CIP caustic/acid/rinse cycle complete [boolean] *)
    rPlowCyclePassCount : INT := 0; (* Current spent grain plowing spiral pass counter [passes] *)

    (* === Phase 5: ANSI/ISA-18.2 24-Alarm Matrix State Variables === *)
    (* ISA-18.2 Alm01_DiffPress_H *)
    rSP_Alm01_DiffPress_H : REAL := 125.0; (* Trip setpoint *)
    rDB_Alm01_DiffPress_H : REAL := 5.0; (* Hysteresis deadband *)
    rTmrOn_Alm01_DiffPress_H : REAL := 0.0; (* ON debounce timer [s] *)
    rTmrOff_Alm01_DiffPress_H : REAL := 0.0; (* OFF debounce timer [s] *)
    rDly_Alm01_DiffPress_H : REAL := 2.0; (* Debounce delay [s] *)
    iPrio_Alm01_DiffPress_H : INT := 3; (* ISA-18.2 priority 1..4 [prio] *)
    bAct_Alm01_DiffPress_H : BOOL := FALSE; (* Active alarm state [boolean] *)
    bLatch_Alm01_DiffPress_H : BOOL := FALSE; (* Latched unacknowledged flag [boolean] *)
    bAck_Alm01_DiffPress_H : BOOL := TRUE; (* Operator acknowledged flag [boolean] *)
    bEsc_Alm01_DiffPress_H : BOOL := FALSE; (* Priority escalated flag [boolean] *)

    (* ISA-18.2 Alm02_DiffPress_HH *)
    rSP_Alm02_DiffPress_HH : REAL := 160.0; (* Trip setpoint *)
    rDB_Alm02_DiffPress_HH : REAL := 8.0; (* Hysteresis deadband *)
    rTmrOn_Alm02_DiffPress_HH : REAL := 0.0; (* ON debounce timer [s] *)
    rTmrOff_Alm02_DiffPress_HH : REAL := 0.0; (* OFF debounce timer [s] *)
    rDly_Alm02_DiffPress_HH : REAL := 1.0; (* Debounce delay [s] *)
    iPrio_Alm02_DiffPress_HH : INT := 1; (* ISA-18.2 priority 1..4 [prio] *)
    bAct_Alm02_DiffPress_HH : BOOL := FALSE; (* Active alarm state [boolean] *)
    bLatch_Alm02_DiffPress_HH : BOOL := FALSE; (* Latched unacknowledged flag [boolean] *)
    bAck_Alm02_DiffPress_HH : BOOL := TRUE; (* Operator acknowledged flag [boolean] *)
    bEsc_Alm02_DiffPress_HH : BOOL := FALSE; (* Priority escalated flag [boolean] *)

    (* ISA-18.2 Alm03_DiffPress_Collapse *)
    rSP_Alm03_DiffPress_Collapse : REAL := 205.0; (* Trip setpoint *)
    rDB_Alm03_DiffPress_Collapse : REAL := 10.0; (* Hysteresis deadband *)
    rTmrOn_Alm03_DiffPress_Collapse : REAL := 0.0; (* ON debounce timer [s] *)
    rTmrOff_Alm03_DiffPress_Collapse : REAL := 0.0; (* OFF debounce timer [s] *)
    rDly_Alm03_DiffPress_Collapse : REAL := 0.5; (* Debounce delay [s] *)
    iPrio_Alm03_DiffPress_Collapse : INT := 1; (* ISA-18.2 priority 1..4 [prio] *)
    bAct_Alm03_DiffPress_Collapse : BOOL := FALSE; (* Active alarm state [boolean] *)
    bLatch_Alm03_DiffPress_Collapse : BOOL := FALSE; (* Latched unacknowledged flag [boolean] *)
    bAck_Alm03_DiffPress_Collapse : BOOL := TRUE; (* Operator acknowledged flag [boolean] *)
    bEsc_Alm03_DiffPress_Collapse : BOOL := FALSE; (* Priority escalated flag [boolean] *)

    (* ISA-18.2 Alm04_DiffPress_RadialImbal *)
    rSP_Alm04_DiffPress_RadialImbal : REAL := 30.0; (* Trip setpoint *)
    rDB_Alm04_DiffPress_RadialImbal : REAL := 4.0; (* Hysteresis deadband *)
    rTmrOn_Alm04_DiffPress_RadialImbal : REAL := 0.0; (* ON debounce timer [s] *)
    rTmrOff_Alm04_DiffPress_RadialImbal : REAL := 0.0; (* OFF debounce timer [s] *)
    rDly_Alm04_DiffPress_RadialImbal : REAL := 3.0; (* Debounce delay [s] *)
    iPrio_Alm04_DiffPress_RadialImbal : INT := 3; (* ISA-18.2 priority 1..4 [prio] *)
    bAct_Alm04_DiffPress_RadialImbal : BOOL := FALSE; (* Active alarm state [boolean] *)
    bLatch_Alm04_DiffPress_RadialImbal : BOOL := FALSE; (* Latched unacknowledged flag [boolean] *)
    bAck_Alm04_DiffPress_RadialImbal : BOOL := TRUE; (* Operator acknowledged flag [boolean] *)
    bEsc_Alm04_DiffPress_RadialImbal : BOOL := FALSE; (* Priority escalated flag [boolean] *)

    (* ISA-18.2 Alm05_SpargeTemp_H *)
    rSP_Alm05_SpargeTemp_H : REAL := 79.5; (* Trip setpoint *)
    rDB_Alm05_SpargeTemp_H : REAL := 0.5; (* Hysteresis deadband *)
    rTmrOn_Alm05_SpargeTemp_H : REAL := 0.0; (* ON debounce timer [s] *)
    rTmrOff_Alm05_SpargeTemp_H : REAL := 0.0; (* OFF debounce timer [s] *)
    rDly_Alm05_SpargeTemp_H : REAL := 3.0; (* Debounce delay [s] *)
    iPrio_Alm05_SpargeTemp_H : INT := 3; (* ISA-18.2 priority 1..4 [prio] *)
    bAct_Alm05_SpargeTemp_H : BOOL := FALSE; (* Active alarm state [boolean] *)
    bLatch_Alm05_SpargeTemp_H : BOOL := FALSE; (* Latched unacknowledged flag [boolean] *)
    bAck_Alm05_SpargeTemp_H : BOOL := TRUE; (* Operator acknowledged flag [boolean] *)
    bEsc_Alm05_SpargeTemp_H : BOOL := FALSE; (* Priority escalated flag [boolean] *)

    (* ISA-18.2 Alm06_SpargeTemp_HH *)
    rSP_Alm06_SpargeTemp_HH : REAL := 82.0; (* Trip setpoint *)
    rDB_Alm06_SpargeTemp_HH : REAL := 1.0; (* Hysteresis deadband *)
    rTmrOn_Alm06_SpargeTemp_HH : REAL := 0.0; (* ON debounce timer [s] *)
    rTmrOff_Alm06_SpargeTemp_HH : REAL := 0.0; (* OFF debounce timer [s] *)
    rDly_Alm06_SpargeTemp_HH : REAL := 1.5; (* Debounce delay [s] *)
    iPrio_Alm06_SpargeTemp_HH : INT := 2; (* ISA-18.2 priority 1..4 [prio] *)
    bAct_Alm06_SpargeTemp_HH : BOOL := FALSE; (* Active alarm state [boolean] *)
    bLatch_Alm06_SpargeTemp_HH : BOOL := FALSE; (* Latched unacknowledged flag [boolean] *)
    bAck_Alm06_SpargeTemp_HH : BOOL := TRUE; (* Operator acknowledged flag [boolean] *)
    bEsc_Alm06_SpargeTemp_HH : BOOL := FALSE; (* Priority escalated flag [boolean] *)

    (* ISA-18.2 Alm07_SpargeTemp_L *)
    rSP_Alm07_SpargeTemp_L : REAL := 76.0; (* Trip setpoint *)
    rDB_Alm07_SpargeTemp_L : REAL := 0.5; (* Hysteresis deadband *)
    rTmrOn_Alm07_SpargeTemp_L : REAL := 0.0; (* ON debounce timer [s] *)
    rTmrOff_Alm07_SpargeTemp_L : REAL := 0.0; (* OFF debounce timer [s] *)
    rDly_Alm07_SpargeTemp_L : REAL := 3.0; (* Debounce delay [s] *)
    iPrio_Alm07_SpargeTemp_L : INT := 3; (* ISA-18.2 priority 1..4 [prio] *)
    bAct_Alm07_SpargeTemp_L : BOOL := FALSE; (* Active alarm state [boolean] *)
    bLatch_Alm07_SpargeTemp_L : BOOL := FALSE; (* Latched unacknowledged flag [boolean] *)
    bAck_Alm07_SpargeTemp_L : BOOL := TRUE; (* Operator acknowledged flag [boolean] *)
    bEsc_Alm07_SpargeTemp_L : BOOL := FALSE; (* Priority escalated flag [boolean] *)

    (* ISA-18.2 Alm08_SpargeTemp_LL *)
    rSP_Alm08_SpargeTemp_LL : REAL := 72.0; (* Trip setpoint *)
    rDB_Alm08_SpargeTemp_LL : REAL := 1.0; (* Hysteresis deadband *)
    rTmrOn_Alm08_SpargeTemp_LL : REAL := 0.0; (* ON debounce timer [s] *)
    rTmrOff_Alm08_SpargeTemp_LL : REAL := 0.0; (* OFF debounce timer [s] *)
    rDly_Alm08_SpargeTemp_LL : REAL := 2.0; (* Debounce delay [s] *)
    iPrio_Alm08_SpargeTemp_LL : INT := 2; (* ISA-18.2 priority 1..4 [prio] *)
    bAct_Alm08_SpargeTemp_LL : BOOL := FALSE; (* Active alarm state [boolean] *)
    bLatch_Alm08_SpargeTemp_LL : BOOL := FALSE; (* Latched unacknowledged flag [boolean] *)
    bAck_Alm08_SpargeTemp_LL : BOOL := TRUE; (* Operator acknowledged flag [boolean] *)
    bEsc_Alm08_SpargeTemp_LL : BOOL := FALSE; (* Priority escalated flag [boolean] *)

    (* ISA-18.2 Alm09_Turbidity_H *)
    rSP_Alm09_Turbidity_H : REAL := 20.0; (* Trip setpoint *)
    rDB_Alm09_Turbidity_H : REAL := 3.0; (* Hysteresis deadband *)
    rTmrOn_Alm09_Turbidity_H : REAL := 0.0; (* ON debounce timer [s] *)
    rTmrOff_Alm09_Turbidity_H : REAL := 0.0; (* OFF debounce timer [s] *)
    rDly_Alm09_Turbidity_H : REAL := 2.5; (* Debounce delay [s] *)
    iPrio_Alm09_Turbidity_H : INT := 3; (* ISA-18.2 priority 1..4 [prio] *)
    bAct_Alm09_Turbidity_H : BOOL := FALSE; (* Active alarm state [boolean] *)
    bLatch_Alm09_Turbidity_H : BOOL := FALSE; (* Latched unacknowledged flag [boolean] *)
    bAck_Alm09_Turbidity_H : BOOL := TRUE; (* Operator acknowledged flag [boolean] *)
    bEsc_Alm09_Turbidity_H : BOOL := FALSE; (* Priority escalated flag [boolean] *)

    (* ISA-18.2 Alm10_Turbidity_HH *)
    rSP_Alm10_Turbidity_HH : REAL := 40.0; (* Trip setpoint *)
    rDB_Alm10_Turbidity_HH : REAL := 5.0; (* Hysteresis deadband *)
    rTmrOn_Alm10_Turbidity_HH : REAL := 0.0; (* ON debounce timer [s] *)
    rTmrOff_Alm10_Turbidity_HH : REAL := 0.0; (* OFF debounce timer [s] *)
    rDly_Alm10_Turbidity_HH : REAL := 1.5; (* Debounce delay [s] *)
    iPrio_Alm10_Turbidity_HH : INT := 2; (* ISA-18.2 priority 1..4 [prio] *)
    bAct_Alm10_Turbidity_HH : BOOL := FALSE; (* Active alarm state [boolean] *)
    bLatch_Alm10_Turbidity_HH : BOOL := FALSE; (* Latched unacknowledged flag [boolean] *)
    bAck_Alm10_Turbidity_HH : BOOL := TRUE; (* Operator acknowledged flag [boolean] *)
    bEsc_Alm10_Turbidity_HH : BOOL := FALSE; (* Priority escalated flag [boolean] *)

    (* ISA-18.2 Alm11_RunoffFlow_L *)
    rSP_Alm11_RunoffFlow_L : REAL := 120.0; (* Trip setpoint *)
    rDB_Alm11_RunoffFlow_L : REAL := 15.0; (* Hysteresis deadband *)
    rTmrOn_Alm11_RunoffFlow_L : REAL := 0.0; (* ON debounce timer [s] *)
    rTmrOff_Alm11_RunoffFlow_L : REAL := 0.0; (* OFF debounce timer [s] *)
    rDly_Alm11_RunoffFlow_L : REAL := 4.0; (* Debounce delay [s] *)
    iPrio_Alm11_RunoffFlow_L : INT := 3; (* ISA-18.2 priority 1..4 [prio] *)
    bAct_Alm11_RunoffFlow_L : BOOL := FALSE; (* Active alarm state [boolean] *)
    bLatch_Alm11_RunoffFlow_L : BOOL := FALSE; (* Latched unacknowledged flag [boolean] *)
    bAck_Alm11_RunoffFlow_L : BOOL := TRUE; (* Operator acknowledged flag [boolean] *)
    bEsc_Alm11_RunoffFlow_L : BOOL := FALSE; (* Priority escalated flag [boolean] *)

    (* ISA-18.2 Alm12_RunoffFlow_HH *)
    rSP_Alm12_RunoffFlow_HH : REAL := 700.0; (* Trip setpoint *)
    rDB_Alm12_RunoffFlow_HH : REAL := 20.0; (* Hysteresis deadband *)
    rTmrOn_Alm12_RunoffFlow_HH : REAL := 0.0; (* ON debounce timer [s] *)
    rTmrOff_Alm12_RunoffFlow_HH : REAL := 0.0; (* OFF debounce timer [s] *)
    rDly_Alm12_RunoffFlow_HH : REAL := 1.5; (* Debounce delay [s] *)
    iPrio_Alm12_RunoffFlow_HH : INT := 2; (* ISA-18.2 priority 1..4 [prio] *)
    bAct_Alm12_RunoffFlow_HH : BOOL := FALSE; (* Active alarm state [boolean] *)
    bLatch_Alm12_RunoffFlow_HH : BOOL := FALSE; (* Latched unacknowledged flag [boolean] *)
    bAck_Alm12_RunoffFlow_HH : BOOL := TRUE; (* Operator acknowledged flag [boolean] *)
    bEsc_Alm12_RunoffFlow_HH : BOOL := FALSE; (* Priority escalated flag [boolean] *)

    (* ISA-18.2 Alm13_GrantLevel_L *)
    rSP_Alm13_GrantLevel_L : REAL := 15.0; (* Trip setpoint *)
    rDB_Alm13_GrantLevel_L : REAL := 3.0; (* Hysteresis deadband *)
    rTmrOn_Alm13_GrantLevel_L : REAL := 0.0; (* ON debounce timer [s] *)
    rTmrOff_Alm13_GrantLevel_L : REAL := 0.0; (* OFF debounce timer [s] *)
    rDly_Alm13_GrantLevel_L : REAL := 2.0; (* Debounce delay [s] *)
    iPrio_Alm13_GrantLevel_L : INT := 2; (* ISA-18.2 priority 1..4 [prio] *)
    bAct_Alm13_GrantLevel_L : BOOL := FALSE; (* Active alarm state [boolean] *)
    bLatch_Alm13_GrantLevel_L : BOOL := FALSE; (* Latched unacknowledged flag [boolean] *)
    bAck_Alm13_GrantLevel_L : BOOL := TRUE; (* Operator acknowledged flag [boolean] *)
    bEsc_Alm13_GrantLevel_L : BOOL := FALSE; (* Priority escalated flag [boolean] *)

    (* ISA-18.2 Alm14_GrantLevel_HH *)
    rSP_Alm14_GrantLevel_HH : REAL := 90.0; (* Trip setpoint *)
    rDB_Alm14_GrantLevel_HH : REAL := 4.0; (* Hysteresis deadband *)
    rTmrOn_Alm14_GrantLevel_HH : REAL := 0.0; (* ON debounce timer [s] *)
    rTmrOff_Alm14_GrantLevel_HH : REAL := 0.0; (* OFF debounce timer [s] *)
    rDly_Alm14_GrantLevel_HH : REAL := 1.0; (* Debounce delay [s] *)
    iPrio_Alm14_GrantLevel_HH : INT := 1; (* ISA-18.2 priority 1..4 [prio] *)
    bAct_Alm14_GrantLevel_HH : BOOL := FALSE; (* Active alarm state [boolean] *)
    bLatch_Alm14_GrantLevel_HH : BOOL := FALSE; (* Latched unacknowledged flag [boolean] *)
    bAck_Alm14_GrantLevel_HH : BOOL := TRUE; (* Operator acknowledged flag [boolean] *)
    bEsc_Alm14_GrantLevel_HH : BOOL := FALSE; (* Priority escalated flag [boolean] *)

    (* ISA-18.2 Alm15_RakeTorque_H *)
    rSP_Alm15_RakeTorque_H : REAL := 14500.0; (* Trip setpoint *)
    rDB_Alm15_RakeTorque_H : REAL := 600.0; (* Hysteresis deadband *)
    rTmrOn_Alm15_RakeTorque_H : REAL := 0.0; (* ON debounce timer [s] *)
    rTmrOff_Alm15_RakeTorque_H : REAL := 0.0; (* OFF debounce timer [s] *)
    rDly_Alm15_RakeTorque_H : REAL := 2.0; (* Debounce delay [s] *)
    iPrio_Alm15_RakeTorque_H : INT := 2; (* ISA-18.2 priority 1..4 [prio] *)
    bAct_Alm15_RakeTorque_H : BOOL := FALSE; (* Active alarm state [boolean] *)
    bLatch_Alm15_RakeTorque_H : BOOL := FALSE; (* Latched unacknowledged flag [boolean] *)
    bAck_Alm15_RakeTorque_H : BOOL := TRUE; (* Operator acknowledged flag [boolean] *)
    bEsc_Alm15_RakeTorque_H : BOOL := FALSE; (* Priority escalated flag [boolean] *)

    (* ISA-18.2 Alm16_RakeTorque_HH *)
    rSP_Alm16_RakeTorque_HH : REAL := 18500.0; (* Trip setpoint *)
    rDB_Alm16_RakeTorque_HH : REAL := 800.0; (* Hysteresis deadband *)
    rTmrOn_Alm16_RakeTorque_HH : REAL := 0.0; (* ON debounce timer [s] *)
    rTmrOff_Alm16_RakeTorque_HH : REAL := 0.0; (* OFF debounce timer [s] *)
    rDly_Alm16_RakeTorque_HH : REAL := 0.5; (* Debounce delay [s] *)
    iPrio_Alm16_RakeTorque_HH : INT := 1; (* ISA-18.2 priority 1..4 [prio] *)
    bAct_Alm16_RakeTorque_HH : BOOL := FALSE; (* Active alarm state [boolean] *)
    bLatch_Alm16_RakeTorque_HH : BOOL := FALSE; (* Latched unacknowledged flag [boolean] *)
    bAck_Alm16_RakeTorque_HH : BOOL := TRUE; (* Operator acknowledged flag [boolean] *)
    bEsc_Alm16_RakeTorque_HH : BOOL := FALSE; (* Priority escalated flag [boolean] *)

    (* ISA-18.2 Alm17_HydPressure_L *)
    rSP_Alm17_HydPressure_L : REAL := 110.0; (* Trip setpoint *)
    rDB_Alm17_HydPressure_L : REAL := 8.0; (* Hysteresis deadband *)
    rTmrOn_Alm17_HydPressure_L : REAL := 0.0; (* ON debounce timer [s] *)
    rTmrOff_Alm17_HydPressure_L : REAL := 0.0; (* OFF debounce timer [s] *)
    rDly_Alm17_HydPressure_L : REAL := 2.0; (* Debounce delay [s] *)
    iPrio_Alm17_HydPressure_L : INT := 2; (* ISA-18.2 priority 1..4 [prio] *)
    bAct_Alm17_HydPressure_L : BOOL := FALSE; (* Active alarm state [boolean] *)
    bLatch_Alm17_HydPressure_L : BOOL := FALSE; (* Latched unacknowledged flag [boolean] *)
    bAck_Alm17_HydPressure_L : BOOL := TRUE; (* Operator acknowledged flag [boolean] *)
    bEsc_Alm17_HydPressure_L : BOOL := FALSE; (* Priority escalated flag [boolean] *)

    (* ISA-18.2 Alm18_HydOilTemp_H *)
    rSP_Alm18_HydOilTemp_H : REAL := 62.0; (* Trip setpoint *)
    rDB_Alm18_HydOilTemp_H : REAL := 3.0; (* Hysteresis deadband *)
    rTmrOn_Alm18_HydOilTemp_H : REAL := 0.0; (* ON debounce timer [s] *)
    rTmrOff_Alm18_HydOilTemp_H : REAL := 0.0; (* OFF debounce timer [s] *)
    rDly_Alm18_HydOilTemp_H : REAL := 5.0; (* Debounce delay [s] *)
    iPrio_Alm18_HydOilTemp_H : INT := 3; (* ISA-18.2 priority 1..4 [prio] *)
    bAct_Alm18_HydOilTemp_H : BOOL := FALSE; (* Active alarm state [boolean] *)
    bLatch_Alm18_HydOilTemp_H : BOOL := FALSE; (* Latched unacknowledged flag [boolean] *)
    bAck_Alm18_HydOilTemp_H : BOOL := TRUE; (* Operator acknowledged flag [boolean] *)
    bEsc_Alm18_HydOilTemp_H : BOOL := FALSE; (* Priority escalated flag [boolean] *)

    (* ISA-18.2 Alm19_RakeClearance_LL *)
    rSP_Alm19_RakeClearance_LL : REAL := 10.0; (* Trip setpoint *)
    rDB_Alm19_RakeClearance_LL : REAL := 2.0; (* Hysteresis deadband *)
    rTmrOn_Alm19_RakeClearance_LL : REAL := 0.0; (* ON debounce timer [s] *)
    rTmrOff_Alm19_RakeClearance_LL : REAL := 0.0; (* OFF debounce timer [s] *)
    rDly_Alm19_RakeClearance_LL : REAL := 0.2; (* Debounce delay [s] *)
    iPrio_Alm19_RakeClearance_LL : INT := 1; (* ISA-18.2 priority 1..4 [prio] *)
    bAct_Alm19_RakeClearance_LL : BOOL := FALSE; (* Active alarm state [boolean] *)
    bLatch_Alm19_RakeClearance_LL : BOOL := FALSE; (* Latched unacknowledged flag [boolean] *)
    bAck_Alm19_RakeClearance_LL : BOOL := TRUE; (* Operator acknowledged flag [boolean] *)
    bEsc_Alm19_RakeClearance_LL : BOOL := FALSE; (* Priority escalated flag [boolean] *)

    (* ISA-18.2 Alm20_SpargePress_L *)
    rSP_Alm20_SpargePress_L : REAL := 1.2; (* Trip setpoint *)
    rDB_Alm20_SpargePress_L : REAL := 0.15; (* Hysteresis deadband *)
    rTmrOn_Alm20_SpargePress_L : REAL := 0.0; (* ON debounce timer [s] *)
    rTmrOff_Alm20_SpargePress_L : REAL := 0.0; (* OFF debounce timer [s] *)
    rDly_Alm20_SpargePress_L : REAL := 3.0; (* Debounce delay [s] *)
    iPrio_Alm20_SpargePress_L : INT := 3; (* ISA-18.2 priority 1..4 [prio] *)
    bAct_Alm20_SpargePress_L : BOOL := FALSE; (* Active alarm state [boolean] *)
    bLatch_Alm20_SpargePress_L : BOOL := FALSE; (* Latched unacknowledged flag [boolean] *)
    bAck_Alm20_SpargePress_L : BOOL := TRUE; (* Operator acknowledged flag [boolean] *)
    bEsc_Alm20_SpargePress_L : BOOL := FALSE; (* Priority escalated flag [boolean] *)

    (* ISA-18.2 Alm21_BedTemp_L *)
    rSP_Alm21_BedTemp_L : REAL := 68.0; (* Trip setpoint *)
    rDB_Alm21_BedTemp_L : REAL := 1.5; (* Hysteresis deadband *)
    rTmrOn_Alm21_BedTemp_L : REAL := 0.0; (* ON debounce timer [s] *)
    rTmrOff_Alm21_BedTemp_L : REAL := 0.0; (* OFF debounce timer [s] *)
    rDly_Alm21_BedTemp_L : REAL := 5.0; (* Debounce delay [s] *)
    iPrio_Alm21_BedTemp_L : INT := 3; (* ISA-18.2 priority 1..4 [prio] *)
    bAct_Alm21_BedTemp_L : BOOL := FALSE; (* Active alarm state [boolean] *)
    bLatch_Alm21_BedTemp_L : BOOL := FALSE; (* Latched unacknowledged flag [boolean] *)
    bAck_Alm21_BedTemp_L : BOOL := TRUE; (* Operator acknowledged flag [boolean] *)
    bEsc_Alm21_BedTemp_L : BOOL := FALSE; (* Priority escalated flag [boolean] *)

    (* ISA-18.2 Alm22_ExtractYield_L *)
    rSP_Alm22_ExtractYield_L : REAL := 72.0; (* Trip setpoint *)
    rDB_Alm22_ExtractYield_L : REAL := 2.0; (* Hysteresis deadband *)
    rTmrOn_Alm22_ExtractYield_L : REAL := 0.0; (* ON debounce timer [s] *)
    rTmrOff_Alm22_ExtractYield_L : REAL := 0.0; (* OFF debounce timer [s] *)
    rDly_Alm22_ExtractYield_L : REAL := 10.0; (* Debounce delay [s] *)
    iPrio_Alm22_ExtractYield_L : INT := 4; (* ISA-18.2 priority 1..4 [prio] *)
    bAct_Alm22_ExtractYield_L : BOOL := FALSE; (* Active alarm state [boolean] *)
    bLatch_Alm22_ExtractYield_L : BOOL := FALSE; (* Latched unacknowledged flag [boolean] *)
    bAck_Alm22_ExtractYield_L : BOOL := TRUE; (* Operator acknowledged flag [boolean] *)
    bEsc_Alm22_ExtractYield_L : BOOL := FALSE; (* Priority escalated flag [boolean] *)

    (* ISA-18.2 Alm23_AugerCurrent_HH *)
    rSP_Alm23_AugerCurrent_HH : REAL := 48.0; (* Trip setpoint *)
    rDB_Alm23_AugerCurrent_HH : REAL := 3.0; (* Hysteresis deadband *)
    rTmrOn_Alm23_AugerCurrent_HH : REAL := 0.0; (* ON debounce timer [s] *)
    rTmrOff_Alm23_AugerCurrent_HH : REAL := 0.0; (* OFF debounce timer [s] *)
    rDly_Alm23_AugerCurrent_HH : REAL := 0.8; (* Debounce delay [s] *)
    iPrio_Alm23_AugerCurrent_HH : INT := 1; (* ISA-18.2 priority 1..4 [prio] *)
    bAct_Alm23_AugerCurrent_HH : BOOL := FALSE; (* Active alarm state [boolean] *)
    bLatch_Alm23_AugerCurrent_HH : BOOL := FALSE; (* Latched unacknowledged flag [boolean] *)
    bAck_Alm23_AugerCurrent_HH : BOOL := TRUE; (* Operator acknowledged flag [boolean] *)
    bEsc_Alm23_AugerCurrent_HH : BOOL := FALSE; (* Priority escalated flag [boolean] *)

    (* ISA-18.2 Alm24_TMR_SystemDegraded *)
    rSP_Alm24_TMR_SystemDegraded : REAL := 1.0; (* Trip setpoint *)
    rDB_Alm24_TMR_SystemDegraded : REAL := 0.0; (* Hysteresis deadband *)
    rTmrOn_Alm24_TMR_SystemDegraded : REAL := 0.0; (* ON debounce timer [s] *)
    rTmrOff_Alm24_TMR_SystemDegraded : REAL := 0.0; (* OFF debounce timer [s] *)
    rDly_Alm24_TMR_SystemDegraded : REAL := 1.0; (* Debounce delay [s] *)
    iPrio_Alm24_TMR_SystemDegraded : INT := 2; (* ISA-18.2 priority 1..4 [prio] *)
    bAct_Alm24_TMR_SystemDegraded : BOOL := FALSE; (* Active alarm state [boolean] *)
    bLatch_Alm24_TMR_SystemDegraded : BOOL := FALSE; (* Latched unacknowledged flag [boolean] *)
    bAck_Alm24_TMR_SystemDegraded : BOOL := TRUE; (* Operator acknowledged flag [boolean] *)
    bEsc_Alm24_TMR_SystemDegraded : BOOL := FALSE; (* Priority escalated flag [boolean] *)

    (* === Phase 6: Cat 4 / PL e Safety Instrumented Functions (SIF) Memory === *)
    rSIF_EStop_DiscrepTimer : REAL := 0.0; (* Dual-channel E-Stop discrepancy timer [s] *)
    rSIF_TopManway_DiscrepTimer : REAL := 0.0; (* Dual-channel top manway discrepancy timer [s] *)
    rSIF_SideManway_DiscrepTimer : REAL := 0.0; (* Dual-channel side manway discrepancy timer [s] *)
    rSIF_ZeroSpeed_DiscrepTimer : REAL := 0.0; (* Dual-channel zero-speed discrepancy timer [s] *)
    rSIF_Atmosphere_DiscrepTimer : REAL := 0.0; (* Dual-channel O2/CO2 purge discrepancy timer [s] *)
    rSIF_EDM_DiscrepTimer : REAL := 0.0; (* Contactor/Hyd valve EDM discrepancy timer [s] *)
    bSIF_EStopFault : BOOL := FALSE; (* Latched E-Stop trip or discrepancy fault [boolean] *)
    bSIF_ManwayFault : BOOL := FALSE; (* Latched manway open or channel discrepancy fault [boolean] *)
    bSIF_ZeroSpeedFault : BOOL := FALSE; (* Latched zero-speed hardware fault [boolean] *)
    bSIF_AtmosphereFault : BOOL := FALSE; (* Latched confined-space atmosphere fault [boolean] *)
    bSIF_EDM_Fault : BOOL := FALSE; (* Latched external device monitoring fault [boolean] *)
    bSIF_ScreenCollapseTrip : BOOL := FALSE; (* Latched false-bottom structural overpressure trip [boolean] *)

    (* === Phase 7: 50-Brew Rolling SPC Buffers & Batch Record Hash === *)
    iSPC_WriteIdx : INT := 1; (* Circular buffer write pointer 1..50 [index] *)
    iSPC_SampleCount : INT := 0; (* Valid sample count 0..50 [count] *)
    bSPC_BatchSampleRecorded : BOOL := FALSE; (* Edge latch for per-brew SPC logging [boolean] *)
    rSPC_Buf_dP_1 : REAL := 95.0; (* Brew 1 peak dP [mbar] *)
    rSPC_Buf_Temp_1 : REAL := 78.0; (* Brew 1 mean sparge temp [deg C] *)
    rSPC_Buf_Turb_1 : REAL := 7.5; (* Brew 1 mean wort turbidity [EBC] *)
    rSPC_Buf_Yield_1 : REAL := 79.2; (* Brew 1 extract recovery yield [%] *)
    rSPC_Buf_dP_2 : REAL := 95.0; (* Brew 2 peak dP [mbar] *)
    rSPC_Buf_Temp_2 : REAL := 78.0; (* Brew 2 mean sparge temp [deg C] *)
    rSPC_Buf_Turb_2 : REAL := 7.5; (* Brew 2 mean wort turbidity [EBC] *)
    rSPC_Buf_Yield_2 : REAL := 79.2; (* Brew 2 extract recovery yield [%] *)
    rSPC_Buf_dP_3 : REAL := 95.0; (* Brew 3 peak dP [mbar] *)
    rSPC_Buf_Temp_3 : REAL := 78.0; (* Brew 3 mean sparge temp [deg C] *)
    rSPC_Buf_Turb_3 : REAL := 7.5; (* Brew 3 mean wort turbidity [EBC] *)
    rSPC_Buf_Yield_3 : REAL := 79.2; (* Brew 3 extract recovery yield [%] *)
    rSPC_Buf_dP_4 : REAL := 95.0; (* Brew 4 peak dP [mbar] *)
    rSPC_Buf_Temp_4 : REAL := 78.0; (* Brew 4 mean sparge temp [deg C] *)
    rSPC_Buf_Turb_4 : REAL := 7.5; (* Brew 4 mean wort turbidity [EBC] *)
    rSPC_Buf_Yield_4 : REAL := 79.2; (* Brew 4 extract recovery yield [%] *)
    rSPC_Buf_dP_5 : REAL := 95.0; (* Brew 5 peak dP [mbar] *)
    rSPC_Buf_Temp_5 : REAL := 78.0; (* Brew 5 mean sparge temp [deg C] *)
    rSPC_Buf_Turb_5 : REAL := 7.5; (* Brew 5 mean wort turbidity [EBC] *)
    rSPC_Buf_Yield_5 : REAL := 79.2; (* Brew 5 extract recovery yield [%] *)
    rSPC_Buf_dP_6 : REAL := 95.0; (* Brew 6 peak dP [mbar] *)
    rSPC_Buf_Temp_6 : REAL := 78.0; (* Brew 6 mean sparge temp [deg C] *)
    rSPC_Buf_Turb_6 : REAL := 7.5; (* Brew 6 mean wort turbidity [EBC] *)
    rSPC_Buf_Yield_6 : REAL := 79.2; (* Brew 6 extract recovery yield [%] *)
    rSPC_Buf_dP_7 : REAL := 95.0; (* Brew 7 peak dP [mbar] *)
    rSPC_Buf_Temp_7 : REAL := 78.0; (* Brew 7 mean sparge temp [deg C] *)
    rSPC_Buf_Turb_7 : REAL := 7.5; (* Brew 7 mean wort turbidity [EBC] *)
    rSPC_Buf_Yield_7 : REAL := 79.2; (* Brew 7 extract recovery yield [%] *)
    rSPC_Buf_dP_8 : REAL := 95.0; (* Brew 8 peak dP [mbar] *)
    rSPC_Buf_Temp_8 : REAL := 78.0; (* Brew 8 mean sparge temp [deg C] *)
    rSPC_Buf_Turb_8 : REAL := 7.5; (* Brew 8 mean wort turbidity [EBC] *)
    rSPC_Buf_Yield_8 : REAL := 79.2; (* Brew 8 extract recovery yield [%] *)
    rSPC_Buf_dP_9 : REAL := 95.0; (* Brew 9 peak dP [mbar] *)
    rSPC_Buf_Temp_9 : REAL := 78.0; (* Brew 9 mean sparge temp [deg C] *)
    rSPC_Buf_Turb_9 : REAL := 7.5; (* Brew 9 mean wort turbidity [EBC] *)
    rSPC_Buf_Yield_9 : REAL := 79.2; (* Brew 9 extract recovery yield [%] *)
    rSPC_Buf_dP_10 : REAL := 95.0; (* Brew 10 peak dP [mbar] *)
    rSPC_Buf_Temp_10 : REAL := 78.0; (* Brew 10 mean sparge temp [deg C] *)
    rSPC_Buf_Turb_10 : REAL := 7.5; (* Brew 10 mean wort turbidity [EBC] *)
    rSPC_Buf_Yield_10 : REAL := 79.2; (* Brew 10 extract recovery yield [%] *)
    rSPC_Buf_dP_11 : REAL := 95.0; (* Brew 11 peak dP [mbar] *)
    rSPC_Buf_Temp_11 : REAL := 78.0; (* Brew 11 mean sparge temp [deg C] *)
    rSPC_Buf_Turb_11 : REAL := 7.5; (* Brew 11 mean wort turbidity [EBC] *)
    rSPC_Buf_Yield_11 : REAL := 79.2; (* Brew 11 extract recovery yield [%] *)
    rSPC_Buf_dP_12 : REAL := 95.0; (* Brew 12 peak dP [mbar] *)
    rSPC_Buf_Temp_12 : REAL := 78.0; (* Brew 12 mean sparge temp [deg C] *)
    rSPC_Buf_Turb_12 : REAL := 7.5; (* Brew 12 mean wort turbidity [EBC] *)
    rSPC_Buf_Yield_12 : REAL := 79.2; (* Brew 12 extract recovery yield [%] *)
    rSPC_Buf_dP_13 : REAL := 95.0; (* Brew 13 peak dP [mbar] *)
    rSPC_Buf_Temp_13 : REAL := 78.0; (* Brew 13 mean sparge temp [deg C] *)
    rSPC_Buf_Turb_13 : REAL := 7.5; (* Brew 13 mean wort turbidity [EBC] *)
    rSPC_Buf_Yield_13 : REAL := 79.2; (* Brew 13 extract recovery yield [%] *)
    rSPC_Buf_dP_14 : REAL := 95.0; (* Brew 14 peak dP [mbar] *)
    rSPC_Buf_Temp_14 : REAL := 78.0; (* Brew 14 mean sparge temp [deg C] *)
    rSPC_Buf_Turb_14 : REAL := 7.5; (* Brew 14 mean wort turbidity [EBC] *)
    rSPC_Buf_Yield_14 : REAL := 79.2; (* Brew 14 extract recovery yield [%] *)
    rSPC_Buf_dP_15 : REAL := 95.0; (* Brew 15 peak dP [mbar] *)
    rSPC_Buf_Temp_15 : REAL := 78.0; (* Brew 15 mean sparge temp [deg C] *)
    rSPC_Buf_Turb_15 : REAL := 7.5; (* Brew 15 mean wort turbidity [EBC] *)
    rSPC_Buf_Yield_15 : REAL := 79.2; (* Brew 15 extract recovery yield [%] *)
    rSPC_Buf_dP_16 : REAL := 95.0; (* Brew 16 peak dP [mbar] *)
    rSPC_Buf_Temp_16 : REAL := 78.0; (* Brew 16 mean sparge temp [deg C] *)
    rSPC_Buf_Turb_16 : REAL := 7.5; (* Brew 16 mean wort turbidity [EBC] *)
    rSPC_Buf_Yield_16 : REAL := 79.2; (* Brew 16 extract recovery yield [%] *)
    rSPC_Buf_dP_17 : REAL := 95.0; (* Brew 17 peak dP [mbar] *)
    rSPC_Buf_Temp_17 : REAL := 78.0; (* Brew 17 mean sparge temp [deg C] *)
    rSPC_Buf_Turb_17 : REAL := 7.5; (* Brew 17 mean wort turbidity [EBC] *)
    rSPC_Buf_Yield_17 : REAL := 79.2; (* Brew 17 extract recovery yield [%] *)
    rSPC_Buf_dP_18 : REAL := 95.0; (* Brew 18 peak dP [mbar] *)
    rSPC_Buf_Temp_18 : REAL := 78.0; (* Brew 18 mean sparge temp [deg C] *)
    rSPC_Buf_Turb_18 : REAL := 7.5; (* Brew 18 mean wort turbidity [EBC] *)
    rSPC_Buf_Yield_18 : REAL := 79.2; (* Brew 18 extract recovery yield [%] *)
    rSPC_Buf_dP_19 : REAL := 95.0; (* Brew 19 peak dP [mbar] *)
    rSPC_Buf_Temp_19 : REAL := 78.0; (* Brew 19 mean sparge temp [deg C] *)
    rSPC_Buf_Turb_19 : REAL := 7.5; (* Brew 19 mean wort turbidity [EBC] *)
    rSPC_Buf_Yield_19 : REAL := 79.2; (* Brew 19 extract recovery yield [%] *)
    rSPC_Buf_dP_20 : REAL := 95.0; (* Brew 20 peak dP [mbar] *)
    rSPC_Buf_Temp_20 : REAL := 78.0; (* Brew 20 mean sparge temp [deg C] *)
    rSPC_Buf_Turb_20 : REAL := 7.5; (* Brew 20 mean wort turbidity [EBC] *)
    rSPC_Buf_Yield_20 : REAL := 79.2; (* Brew 20 extract recovery yield [%] *)
    rSPC_Buf_dP_21 : REAL := 95.0; (* Brew 21 peak dP [mbar] *)
    rSPC_Buf_Temp_21 : REAL := 78.0; (* Brew 21 mean sparge temp [deg C] *)
    rSPC_Buf_Turb_21 : REAL := 7.5; (* Brew 21 mean wort turbidity [EBC] *)
    rSPC_Buf_Yield_21 : REAL := 79.2; (* Brew 21 extract recovery yield [%] *)
    rSPC_Buf_dP_22 : REAL := 95.0; (* Brew 22 peak dP [mbar] *)
    rSPC_Buf_Temp_22 : REAL := 78.0; (* Brew 22 mean sparge temp [deg C] *)
    rSPC_Buf_Turb_22 : REAL := 7.5; (* Brew 22 mean wort turbidity [EBC] *)
    rSPC_Buf_Yield_22 : REAL := 79.2; (* Brew 22 extract recovery yield [%] *)
    rSPC_Buf_dP_23 : REAL := 95.0; (* Brew 23 peak dP [mbar] *)
    rSPC_Buf_Temp_23 : REAL := 78.0; (* Brew 23 mean sparge temp [deg C] *)
    rSPC_Buf_Turb_23 : REAL := 7.5; (* Brew 23 mean wort turbidity [EBC] *)
    rSPC_Buf_Yield_23 : REAL := 79.2; (* Brew 23 extract recovery yield [%] *)
    rSPC_Buf_dP_24 : REAL := 95.0; (* Brew 24 peak dP [mbar] *)
    rSPC_Buf_Temp_24 : REAL := 78.0; (* Brew 24 mean sparge temp [deg C] *)
    rSPC_Buf_Turb_24 : REAL := 7.5; (* Brew 24 mean wort turbidity [EBC] *)
    rSPC_Buf_Yield_24 : REAL := 79.2; (* Brew 24 extract recovery yield [%] *)
    rSPC_Buf_dP_25 : REAL := 95.0; (* Brew 25 peak dP [mbar] *)
    rSPC_Buf_Temp_25 : REAL := 78.0; (* Brew 25 mean sparge temp [deg C] *)
    rSPC_Buf_Turb_25 : REAL := 7.5; (* Brew 25 mean wort turbidity [EBC] *)
    rSPC_Buf_Yield_25 : REAL := 79.2; (* Brew 25 extract recovery yield [%] *)
    rSPC_Buf_dP_26 : REAL := 95.0; (* Brew 26 peak dP [mbar] *)
    rSPC_Buf_Temp_26 : REAL := 78.0; (* Brew 26 mean sparge temp [deg C] *)
    rSPC_Buf_Turb_26 : REAL := 7.5; (* Brew 26 mean wort turbidity [EBC] *)
    rSPC_Buf_Yield_26 : REAL := 79.2; (* Brew 26 extract recovery yield [%] *)
    rSPC_Buf_dP_27 : REAL := 95.0; (* Brew 27 peak dP [mbar] *)
    rSPC_Buf_Temp_27 : REAL := 78.0; (* Brew 27 mean sparge temp [deg C] *)
    rSPC_Buf_Turb_27 : REAL := 7.5; (* Brew 27 mean wort turbidity [EBC] *)
    rSPC_Buf_Yield_27 : REAL := 79.2; (* Brew 27 extract recovery yield [%] *)
    rSPC_Buf_dP_28 : REAL := 95.0; (* Brew 28 peak dP [mbar] *)
    rSPC_Buf_Temp_28 : REAL := 78.0; (* Brew 28 mean sparge temp [deg C] *)
    rSPC_Buf_Turb_28 : REAL := 7.5; (* Brew 28 mean wort turbidity [EBC] *)
    rSPC_Buf_Yield_28 : REAL := 79.2; (* Brew 28 extract recovery yield [%] *)
    rSPC_Buf_dP_29 : REAL := 95.0; (* Brew 29 peak dP [mbar] *)
    rSPC_Buf_Temp_29 : REAL := 78.0; (* Brew 29 mean sparge temp [deg C] *)
    rSPC_Buf_Turb_29 : REAL := 7.5; (* Brew 29 mean wort turbidity [EBC] *)
    rSPC_Buf_Yield_29 : REAL := 79.2; (* Brew 29 extract recovery yield [%] *)
    rSPC_Buf_dP_30 : REAL := 95.0; (* Brew 30 peak dP [mbar] *)
    rSPC_Buf_Temp_30 : REAL := 78.0; (* Brew 30 mean sparge temp [deg C] *)
    rSPC_Buf_Turb_30 : REAL := 7.5; (* Brew 30 mean wort turbidity [EBC] *)
    rSPC_Buf_Yield_30 : REAL := 79.2; (* Brew 30 extract recovery yield [%] *)
    rSPC_Buf_dP_31 : REAL := 95.0; (* Brew 31 peak dP [mbar] *)
    rSPC_Buf_Temp_31 : REAL := 78.0; (* Brew 31 mean sparge temp [deg C] *)
    rSPC_Buf_Turb_31 : REAL := 7.5; (* Brew 31 mean wort turbidity [EBC] *)
    rSPC_Buf_Yield_31 : REAL := 79.2; (* Brew 31 extract recovery yield [%] *)
    rSPC_Buf_dP_32 : REAL := 95.0; (* Brew 32 peak dP [mbar] *)
    rSPC_Buf_Temp_32 : REAL := 78.0; (* Brew 32 mean sparge temp [deg C] *)
    rSPC_Buf_Turb_32 : REAL := 7.5; (* Brew 32 mean wort turbidity [EBC] *)
    rSPC_Buf_Yield_32 : REAL := 79.2; (* Brew 32 extract recovery yield [%] *)
    rSPC_Buf_dP_33 : REAL := 95.0; (* Brew 33 peak dP [mbar] *)
    rSPC_Buf_Temp_33 : REAL := 78.0; (* Brew 33 mean sparge temp [deg C] *)
    rSPC_Buf_Turb_33 : REAL := 7.5; (* Brew 33 mean wort turbidity [EBC] *)
    rSPC_Buf_Yield_33 : REAL := 79.2; (* Brew 33 extract recovery yield [%] *)
    rSPC_Buf_dP_34 : REAL := 95.0; (* Brew 34 peak dP [mbar] *)
    rSPC_Buf_Temp_34 : REAL := 78.0; (* Brew 34 mean sparge temp [deg C] *)
    rSPC_Buf_Turb_34 : REAL := 7.5; (* Brew 34 mean wort turbidity [EBC] *)
    rSPC_Buf_Yield_34 : REAL := 79.2; (* Brew 34 extract recovery yield [%] *)
    rSPC_Buf_dP_35 : REAL := 95.0; (* Brew 35 peak dP [mbar] *)
    rSPC_Buf_Temp_35 : REAL := 78.0; (* Brew 35 mean sparge temp [deg C] *)
    rSPC_Buf_Turb_35 : REAL := 7.5; (* Brew 35 mean wort turbidity [EBC] *)
    rSPC_Buf_Yield_35 : REAL := 79.2; (* Brew 35 extract recovery yield [%] *)
    rSPC_Buf_dP_36 : REAL := 95.0; (* Brew 36 peak dP [mbar] *)
    rSPC_Buf_Temp_36 : REAL := 78.0; (* Brew 36 mean sparge temp [deg C] *)
    rSPC_Buf_Turb_36 : REAL := 7.5; (* Brew 36 mean wort turbidity [EBC] *)
    rSPC_Buf_Yield_36 : REAL := 79.2; (* Brew 36 extract recovery yield [%] *)
    rSPC_Buf_dP_37 : REAL := 95.0; (* Brew 37 peak dP [mbar] *)
    rSPC_Buf_Temp_37 : REAL := 78.0; (* Brew 37 mean sparge temp [deg C] *)
    rSPC_Buf_Turb_37 : REAL := 7.5; (* Brew 37 mean wort turbidity [EBC] *)
    rSPC_Buf_Yield_37 : REAL := 79.2; (* Brew 37 extract recovery yield [%] *)
    rSPC_Buf_dP_38 : REAL := 95.0; (* Brew 38 peak dP [mbar] *)
    rSPC_Buf_Temp_38 : REAL := 78.0; (* Brew 38 mean sparge temp [deg C] *)
    rSPC_Buf_Turb_38 : REAL := 7.5; (* Brew 38 mean wort turbidity [EBC] *)
    rSPC_Buf_Yield_38 : REAL := 79.2; (* Brew 38 extract recovery yield [%] *)
    rSPC_Buf_dP_39 : REAL := 95.0; (* Brew 39 peak dP [mbar] *)
    rSPC_Buf_Temp_39 : REAL := 78.0; (* Brew 39 mean sparge temp [deg C] *)
    rSPC_Buf_Turb_39 : REAL := 7.5; (* Brew 39 mean wort turbidity [EBC] *)
    rSPC_Buf_Yield_39 : REAL := 79.2; (* Brew 39 extract recovery yield [%] *)
    rSPC_Buf_dP_40 : REAL := 95.0; (* Brew 40 peak dP [mbar] *)
    rSPC_Buf_Temp_40 : REAL := 78.0; (* Brew 40 mean sparge temp [deg C] *)
    rSPC_Buf_Turb_40 : REAL := 7.5; (* Brew 40 mean wort turbidity [EBC] *)
    rSPC_Buf_Yield_40 : REAL := 79.2; (* Brew 40 extract recovery yield [%] *)
    rSPC_Buf_dP_41 : REAL := 95.0; (* Brew 41 peak dP [mbar] *)
    rSPC_Buf_Temp_41 : REAL := 78.0; (* Brew 41 mean sparge temp [deg C] *)
    rSPC_Buf_Turb_41 : REAL := 7.5; (* Brew 41 mean wort turbidity [EBC] *)
    rSPC_Buf_Yield_41 : REAL := 79.2; (* Brew 41 extract recovery yield [%] *)
    rSPC_Buf_dP_42 : REAL := 95.0; (* Brew 42 peak dP [mbar] *)
    rSPC_Buf_Temp_42 : REAL := 78.0; (* Brew 42 mean sparge temp [deg C] *)
    rSPC_Buf_Turb_42 : REAL := 7.5; (* Brew 42 mean wort turbidity [EBC] *)
    rSPC_Buf_Yield_42 : REAL := 79.2; (* Brew 42 extract recovery yield [%] *)
    rSPC_Buf_dP_43 : REAL := 95.0; (* Brew 43 peak dP [mbar] *)
    rSPC_Buf_Temp_43 : REAL := 78.0; (* Brew 43 mean sparge temp [deg C] *)
    rSPC_Buf_Turb_43 : REAL := 7.5; (* Brew 43 mean wort turbidity [EBC] *)
    rSPC_Buf_Yield_43 : REAL := 79.2; (* Brew 43 extract recovery yield [%] *)
    rSPC_Buf_dP_44 : REAL := 95.0; (* Brew 44 peak dP [mbar] *)
    rSPC_Buf_Temp_44 : REAL := 78.0; (* Brew 44 mean sparge temp [deg C] *)
    rSPC_Buf_Turb_44 : REAL := 7.5; (* Brew 44 mean wort turbidity [EBC] *)
    rSPC_Buf_Yield_44 : REAL := 79.2; (* Brew 44 extract recovery yield [%] *)
    rSPC_Buf_dP_45 : REAL := 95.0; (* Brew 45 peak dP [mbar] *)
    rSPC_Buf_Temp_45 : REAL := 78.0; (* Brew 45 mean sparge temp [deg C] *)
    rSPC_Buf_Turb_45 : REAL := 7.5; (* Brew 45 mean wort turbidity [EBC] *)
    rSPC_Buf_Yield_45 : REAL := 79.2; (* Brew 45 extract recovery yield [%] *)
    rSPC_Buf_dP_46 : REAL := 95.0; (* Brew 46 peak dP [mbar] *)
    rSPC_Buf_Temp_46 : REAL := 78.0; (* Brew 46 mean sparge temp [deg C] *)
    rSPC_Buf_Turb_46 : REAL := 7.5; (* Brew 46 mean wort turbidity [EBC] *)
    rSPC_Buf_Yield_46 : REAL := 79.2; (* Brew 46 extract recovery yield [%] *)
    rSPC_Buf_dP_47 : REAL := 95.0; (* Brew 47 peak dP [mbar] *)
    rSPC_Buf_Temp_47 : REAL := 78.0; (* Brew 47 mean sparge temp [deg C] *)
    rSPC_Buf_Turb_47 : REAL := 7.5; (* Brew 47 mean wort turbidity [EBC] *)
    rSPC_Buf_Yield_47 : REAL := 79.2; (* Brew 47 extract recovery yield [%] *)
    rSPC_Buf_dP_48 : REAL := 95.0; (* Brew 48 peak dP [mbar] *)
    rSPC_Buf_Temp_48 : REAL := 78.0; (* Brew 48 mean sparge temp [deg C] *)
    rSPC_Buf_Turb_48 : REAL := 7.5; (* Brew 48 mean wort turbidity [EBC] *)
    rSPC_Buf_Yield_48 : REAL := 79.2; (* Brew 48 extract recovery yield [%] *)
    rSPC_Buf_dP_49 : REAL := 95.0; (* Brew 49 peak dP [mbar] *)
    rSPC_Buf_Temp_49 : REAL := 78.0; (* Brew 49 mean sparge temp [deg C] *)
    rSPC_Buf_Turb_49 : REAL := 7.5; (* Brew 49 mean wort turbidity [EBC] *)
    rSPC_Buf_Yield_49 : REAL := 79.2; (* Brew 49 extract recovery yield [%] *)
    rSPC_Buf_dP_50 : REAL := 95.0; (* Brew 50 peak dP [mbar] *)
    rSPC_Buf_Temp_50 : REAL := 78.0; (* Brew 50 mean sparge temp [deg C] *)
    rSPC_Buf_Turb_50 : REAL := 7.5; (* Brew 50 mean wort turbidity [EBC] *)
    rSPC_Buf_Yield_50 : REAL := 79.2; (* Brew 50 extract recovery yield [%] *)
    rSPC_Mean_dP : REAL := 95.0; (* Rolling 50-brew mean peak dP [mbar] *)
    rSPC_Std_dP : REAL := 5.0; (* Rolling 50-brew std dev dP [mbar] *)
    rSPC_Mean_Temp : REAL := 78.0; (* Rolling 50-brew mean sparge temp [deg C] *)
    rSPC_Std_Temp : REAL := 0.25; (* Rolling 50-brew std dev sparge temp [deg C] *)
    rSPC_Mean_Turb : REAL := 7.5; (* Rolling 50-brew mean wort turbidity [EBC] *)
    rSPC_Std_Turb : REAL := 1.2; (* Rolling 50-brew std dev turbidity [EBC] *)
    rSPC_Mean_Yield : REAL := 79.2; (* Rolling 50-brew mean extract yield [%] *)
    rSPC_Std_Yield : REAL := 0.8; (* Rolling 50-brew std dev extract yield [%] *)
    dwRollingEBR_CRC : DWORD := 16#5A9C3E17; (* Electronic Batch Record CRC-32 seed [hex] *)
END_VAR

(* ==================================================================================================================== *)
(* PHASE 1: MULTI-CHANNEL 2oo3 TMR SENSOR VOTING WITH DISCREPANCY TIMERS & BUMPLESS DEGRADATION                       *)
(* ==================================================================================================================== *)
(* Scan time conditioning & deterministic execution counter *)
IF (rPLCScanCycleTimeMs >= 1.0) AND (rPLCScanCycleTimeMs <= 200.0) THEN
    rDtSec := rPLCScanCycleTimeMs / 1000.0;
ELSE
    rDtSec := 0.020; (* Fallback nominal 20.0 ms scan interval [s] *)
END_IF;
rScanExecCounter := rScanExecCounter + 1;

(* -------------------------------------------------------------------------------------------------------------------- *)
(* TMR Triad 1: False Bottom Differential Pressure [mbar] *)
(* -------------------------------------------------------------------------------------------------------------------- *)
IF bLauterResetPB AND NOT bDiffPress_Fault_ChA AND (rDiffPressFalseBottom_PDT101A >= -20.0) AND (rDiffPressFalseBottom_PDT101A <= 350.0) THEN
    bTMR_DiffPress_LatchedFaultA := FALSE;
    rTMR_DiffPress_TimerChA := 0.0;
END_IF;
IF bLauterResetPB AND NOT bDiffPress_Fault_ChB AND (rDiffPressFalseBottom_PDT101B >= -20.0) AND (rDiffPressFalseBottom_PDT101B <= 350.0) THEN
    bTMR_DiffPress_LatchedFaultB := FALSE;
    rTMR_DiffPress_TimerChB := 0.0;
END_IF;
IF bLauterResetPB AND NOT bDiffPress_Fault_ChC AND (rDiffPressFalseBottom_PDT101C >= -20.0) AND (rDiffPressFalseBottom_PDT101C <= 350.0) THEN
    bTMR_DiffPress_LatchedFaultC := FALSE;
    rTMR_DiffPress_TimerChC := 0.0;
END_IF;

(* Out-of-range hardware diagnostic check *)
IF bDiffPress_Fault_ChA OR (rDiffPressFalseBottom_PDT101A < -20.0) OR (rDiffPressFalseBottom_PDT101A > 350.0) THEN
    bTMR_DiffPress_LatchedFaultA := TRUE;
END_IF;
IF bDiffPress_Fault_ChB OR (rDiffPressFalseBottom_PDT101B < -20.0) OR (rDiffPressFalseBottom_PDT101B > 350.0) THEN
    bTMR_DiffPress_LatchedFaultB := TRUE;
END_IF;
IF bDiffPress_Fault_ChC OR (rDiffPressFalseBottom_PDT101C < -20.0) OR (rDiffPressFalseBottom_PDT101C > 350.0) THEN
    bTMR_DiffPress_LatchedFaultC := TRUE;
END_IF;

(* Pairwise absolute deviation computation [mbar] *)
rTMR_DiffPress_DiffAB := ABS(rDiffPressFalseBottom_PDT101A - rDiffPressFalseBottom_PDT101B);
rTMR_DiffPress_DiffBC := ABS(rDiffPressFalseBottom_PDT101B - rDiffPressFalseBottom_PDT101C);
rTMR_DiffPress_DiffCA := ABS(rDiffPressFalseBottom_PDT101C - rDiffPressFalseBottom_PDT101A);

(* Discrepancy isolation when all 3 channels are nominally online *)
IF (NOT bTMR_DiffPress_LatchedFaultA) AND (NOT bTMR_DiffPress_LatchedFaultB) AND (NOT bTMR_DiffPress_LatchedFaultC) THEN
    IF (rTMR_DiffPress_DiffAB > rTMR_DiffPress_Tolerance) AND (rTMR_DiffPress_DiffCA > rTMR_DiffPress_Tolerance) AND (rTMR_DiffPress_DiffBC <= rTMR_DiffPress_Tolerance) THEN
        rTMR_DiffPress_TimerChA := rTMR_DiffPress_TimerChA + rDtSec;
    ELSE
        rTMR_DiffPress_TimerChA := MAX(0.0, rTMR_DiffPress_TimerChA - 0.5 * rDtSec);
    END_IF;
    IF (rTMR_DiffPress_DiffAB > rTMR_DiffPress_Tolerance) AND (rTMR_DiffPress_DiffBC > rTMR_DiffPress_Tolerance) AND (rTMR_DiffPress_DiffCA <= rTMR_DiffPress_Tolerance) THEN
        rTMR_DiffPress_TimerChB := rTMR_DiffPress_TimerChB + rDtSec;
    ELSE
        rTMR_DiffPress_TimerChB := MAX(0.0, rTMR_DiffPress_TimerChB - 0.5 * rDtSec);
    END_IF;
    IF (rTMR_DiffPress_DiffBC > rTMR_DiffPress_Tolerance) AND (rTMR_DiffPress_DiffCA > rTMR_DiffPress_Tolerance) AND (rTMR_DiffPress_DiffAB <= rTMR_DiffPress_Tolerance) THEN
        rTMR_DiffPress_TimerChC := rTMR_DiffPress_TimerChC + rDtSec;
    ELSE
        rTMR_DiffPress_TimerChC := MAX(0.0, rTMR_DiffPress_TimerChC - 0.5 * rDtSec);
    END_IF;
    IF (rTMR_DiffPress_TimerChA >= rTMR_DiffPress_TripDelaySec) THEN bTMR_DiffPress_LatchedFaultA := TRUE; END_IF;
    IF (rTMR_DiffPress_TimerChB >= rTMR_DiffPress_TripDelaySec) THEN bTMR_DiffPress_LatchedFaultB := TRUE; END_IF;
    IF (rTMR_DiffPress_TimerChC >= rTMR_DiffPress_TripDelaySec) THEN bTMR_DiffPress_LatchedFaultC := TRUE; END_IF;
END_IF;

(* Build 3-bit channel health mask *)
byTMR_DiffPress_HealthMask := 16#00;
IF NOT bTMR_DiffPress_LatchedFaultA THEN byTMR_DiffPress_HealthMask := byTMR_DiffPress_HealthMask OR 16#01; END_IF;
IF NOT bTMR_DiffPress_LatchedFaultB THEN byTMR_DiffPress_HealthMask := byTMR_DiffPress_HealthMask OR 16#02; END_IF;
IF NOT bTMR_DiffPress_LatchedFaultC THEN byTMR_DiffPress_HealthMask := byTMR_DiffPress_HealthMask OR 16#04; END_IF;

(* 2oo3 Median Voting / 2oo2 / 1oo1 / 0oo3 Bumpless Degradation *)
bTMR_DiffPress_Degraded2oo2 := FALSE;
bTMR_DiffPress_Degraded1oo1 := FALSE;
bTMR_DiffPress_TripleFail := FALSE;
IF (byTMR_DiffPress_HealthMask = 16#07) THEN
    (* Full 2oo3 Healthy: Exact 3-input Median Selection *)
    IF ((rDiffPressFalseBottom_PDT101A >= rDiffPressFalseBottom_PDT101B) AND (rDiffPressFalseBottom_PDT101A <= rDiffPressFalseBottom_PDT101C)) OR ((rDiffPressFalseBottom_PDT101A <= rDiffPressFalseBottom_PDT101B) AND (rDiffPressFalseBottom_PDT101A >= rDiffPressFalseBottom_PDT101C)) THEN
        rVotedDiffPress_Mbar := rDiffPressFalseBottom_PDT101A;
    ELSIF ((rDiffPressFalseBottom_PDT101B >= rDiffPressFalseBottom_PDT101A) AND (rDiffPressFalseBottom_PDT101B <= rDiffPressFalseBottom_PDT101C)) OR ((rDiffPressFalseBottom_PDT101B <= rDiffPressFalseBottom_PDT101A) AND (rDiffPressFalseBottom_PDT101B >= rDiffPressFalseBottom_PDT101C)) THEN
        rVotedDiffPress_Mbar := rDiffPressFalseBottom_PDT101B;
    ELSE
        rVotedDiffPress_Mbar := rDiffPressFalseBottom_PDT101C;
    END_IF;
    rTMR_DiffPress_HoldValue := rVotedDiffPress_Mbar;
ELSIF (byTMR_DiffPress_HealthMask = 16#03) THEN
    (* Degraded 2oo2: Channels A & B *)
    bTMR_DiffPress_Degraded2oo2 := TRUE;
    rVotedDiffPress_Mbar := 0.5 * (rDiffPressFalseBottom_PDT101A + rDiffPressFalseBottom_PDT101B);
    IF (rTMR_DiffPress_DiffAB > 2.5 * rTMR_DiffPress_Tolerance) THEN
        rVotedDiffPress_Mbar := rTMR_DiffPress_PrevVoted;
    END_IF;
    rTMR_DiffPress_HoldValue := rVotedDiffPress_Mbar;
ELSIF (byTMR_DiffPress_HealthMask = 16#05) THEN
    (* Degraded 2oo2: Channels A & C *)
    bTMR_DiffPress_Degraded2oo2 := TRUE;
    rVotedDiffPress_Mbar := 0.5 * (rDiffPressFalseBottom_PDT101A + rDiffPressFalseBottom_PDT101C);
    IF (rTMR_DiffPress_DiffCA > 2.5 * rTMR_DiffPress_Tolerance) THEN
        rVotedDiffPress_Mbar := rTMR_DiffPress_PrevVoted;
    END_IF;
    rTMR_DiffPress_HoldValue := rVotedDiffPress_Mbar;
ELSIF (byTMR_DiffPress_HealthMask = 16#06) THEN
    (* Degraded 2oo2: Channels B & C *)
    bTMR_DiffPress_Degraded2oo2 := TRUE;
    rVotedDiffPress_Mbar := 0.5 * (rDiffPressFalseBottom_PDT101B + rDiffPressFalseBottom_PDT101C);
    IF (rTMR_DiffPress_DiffBC > 2.5 * rTMR_DiffPress_Tolerance) THEN
        rVotedDiffPress_Mbar := rTMR_DiffPress_PrevVoted;
    END_IF;
    rTMR_DiffPress_HoldValue := rVotedDiffPress_Mbar;
ELSIF (byTMR_DiffPress_HealthMask = 16#01) THEN
    (* Degraded 1oo1: Channel A only *)
    bTMR_DiffPress_Degraded1oo1 := TRUE;
    rVotedDiffPress_Mbar := rDiffPressFalseBottom_PDT101A;
    rTMR_DiffPress_HoldValue := rVotedDiffPress_Mbar;
ELSIF (byTMR_DiffPress_HealthMask = 16#02) THEN
    (* Degraded 1oo1: Channel B only *)
    bTMR_DiffPress_Degraded1oo1 := TRUE;
    rVotedDiffPress_Mbar := rDiffPressFalseBottom_PDT101B;
    rTMR_DiffPress_HoldValue := rVotedDiffPress_Mbar;
ELSIF (byTMR_DiffPress_HealthMask = 16#04) THEN
    (* Degraded 1oo1: Channel C only *)
    bTMR_DiffPress_Degraded1oo1 := TRUE;
    rVotedDiffPress_Mbar := rDiffPressFalseBottom_PDT101C;
    rTMR_DiffPress_HoldValue := rVotedDiffPress_Mbar;
ELSE
    (* Triple Channel Loss 0oo3: Fail-Safe Last-Good or Nominal Default *)
    bTMR_DiffPress_TripleFail := TRUE;
    IF bFirstScanInitDone THEN
        rVotedDiffPress_Mbar := rTMR_DiffPress_HoldValue;
    ELSE
        rVotedDiffPress_Mbar := 95.0;
    END_IF;
END_IF;

(* Bumpless rate-of-change conditioning across degradation transitions *)
IF bFirstScanInitDone THEN
    IF (rVotedDiffPress_Mbar - rTMR_DiffPress_PrevVoted) > (rTMR_DiffPress_MaxSlewRate * rDtSec) THEN
        rVotedDiffPress_Mbar := rTMR_DiffPress_PrevVoted + (rTMR_DiffPress_MaxSlewRate * rDtSec);
    ELSIF (rTMR_DiffPress_PrevVoted - rVotedDiffPress_Mbar) > (rTMR_DiffPress_MaxSlewRate * rDtSec) THEN
        rVotedDiffPress_Mbar := rTMR_DiffPress_PrevVoted - (rTMR_DiffPress_MaxSlewRate * rDtSec);
    END_IF;
END_IF;
rTMR_DiffPress_PrevVoted := rVotedDiffPress_Mbar;

(* -------------------------------------------------------------------------------------------------------------------- *)
(* TMR Triad 2: Sparging Water Header Temperature [deg C] *)
(* -------------------------------------------------------------------------------------------------------------------- *)
IF bLauterResetPB AND NOT bTempSparge_Fault_ChA AND (rTempSpargeWater_TT102A >= 0.0) AND (rTempSpargeWater_TT102A <= 110.0) THEN
    bTMR_TempSparge_LatchedFaultA := FALSE;
    rTMR_TempSparge_TimerChA := 0.0;
END_IF;
IF bLauterResetPB AND NOT bTempSparge_Fault_ChB AND (rTempSpargeWater_TT102B >= 0.0) AND (rTempSpargeWater_TT102B <= 110.0) THEN
    bTMR_TempSparge_LatchedFaultB := FALSE;
    rTMR_TempSparge_TimerChB := 0.0;
END_IF;
IF bLauterResetPB AND NOT bTempSparge_Fault_ChC AND (rTempSpargeWater_TT102C >= 0.0) AND (rTempSpargeWater_TT102C <= 110.0) THEN
    bTMR_TempSparge_LatchedFaultC := FALSE;
    rTMR_TempSparge_TimerChC := 0.0;
END_IF;

(* Out-of-range hardware diagnostic check *)
IF bTempSparge_Fault_ChA OR (rTempSpargeWater_TT102A < 0.0) OR (rTempSpargeWater_TT102A > 110.0) THEN
    bTMR_TempSparge_LatchedFaultA := TRUE;
END_IF;
IF bTempSparge_Fault_ChB OR (rTempSpargeWater_TT102B < 0.0) OR (rTempSpargeWater_TT102B > 110.0) THEN
    bTMR_TempSparge_LatchedFaultB := TRUE;
END_IF;
IF bTempSparge_Fault_ChC OR (rTempSpargeWater_TT102C < 0.0) OR (rTempSpargeWater_TT102C > 110.0) THEN
    bTMR_TempSparge_LatchedFaultC := TRUE;
END_IF;

(* Pairwise absolute deviation computation [deg C] *)
rTMR_TempSparge_DiffAB := ABS(rTempSpargeWater_TT102A - rTempSpargeWater_TT102B);
rTMR_TempSparge_DiffBC := ABS(rTempSpargeWater_TT102B - rTempSpargeWater_TT102C);
rTMR_TempSparge_DiffCA := ABS(rTempSpargeWater_TT102C - rTempSpargeWater_TT102A);

(* Discrepancy isolation when all 3 channels are nominally online *)
IF (NOT bTMR_TempSparge_LatchedFaultA) AND (NOT bTMR_TempSparge_LatchedFaultB) AND (NOT bTMR_TempSparge_LatchedFaultC) THEN
    IF (rTMR_TempSparge_DiffAB > rTMR_TempSparge_Tolerance) AND (rTMR_TempSparge_DiffCA > rTMR_TempSparge_Tolerance) AND (rTMR_TempSparge_DiffBC <= rTMR_TempSparge_Tolerance) THEN
        rTMR_TempSparge_TimerChA := rTMR_TempSparge_TimerChA + rDtSec;
    ELSE
        rTMR_TempSparge_TimerChA := MAX(0.0, rTMR_TempSparge_TimerChA - 0.5 * rDtSec);
    END_IF;
    IF (rTMR_TempSparge_DiffAB > rTMR_TempSparge_Tolerance) AND (rTMR_TempSparge_DiffBC > rTMR_TempSparge_Tolerance) AND (rTMR_TempSparge_DiffCA <= rTMR_TempSparge_Tolerance) THEN
        rTMR_TempSparge_TimerChB := rTMR_TempSparge_TimerChB + rDtSec;
    ELSE
        rTMR_TempSparge_TimerChB := MAX(0.0, rTMR_TempSparge_TimerChB - 0.5 * rDtSec);
    END_IF;
    IF (rTMR_TempSparge_DiffBC > rTMR_TempSparge_Tolerance) AND (rTMR_TempSparge_DiffCA > rTMR_TempSparge_Tolerance) AND (rTMR_TempSparge_DiffAB <= rTMR_TempSparge_Tolerance) THEN
        rTMR_TempSparge_TimerChC := rTMR_TempSparge_TimerChC + rDtSec;
    ELSE
        rTMR_TempSparge_TimerChC := MAX(0.0, rTMR_TempSparge_TimerChC - 0.5 * rDtSec);
    END_IF;
    IF (rTMR_TempSparge_TimerChA >= rTMR_TempSparge_TripDelaySec) THEN bTMR_TempSparge_LatchedFaultA := TRUE; END_IF;
    IF (rTMR_TempSparge_TimerChB >= rTMR_TempSparge_TripDelaySec) THEN bTMR_TempSparge_LatchedFaultB := TRUE; END_IF;
    IF (rTMR_TempSparge_TimerChC >= rTMR_TempSparge_TripDelaySec) THEN bTMR_TempSparge_LatchedFaultC := TRUE; END_IF;
END_IF;

(* Build 3-bit channel health mask *)
byTMR_TempSparge_HealthMask := 16#00;
IF NOT bTMR_TempSparge_LatchedFaultA THEN byTMR_TempSparge_HealthMask := byTMR_TempSparge_HealthMask OR 16#01; END_IF;
IF NOT bTMR_TempSparge_LatchedFaultB THEN byTMR_TempSparge_HealthMask := byTMR_TempSparge_HealthMask OR 16#02; END_IF;
IF NOT bTMR_TempSparge_LatchedFaultC THEN byTMR_TempSparge_HealthMask := byTMR_TempSparge_HealthMask OR 16#04; END_IF;

(* 2oo3 Median Voting / 2oo2 / 1oo1 / 0oo3 Bumpless Degradation *)
bTMR_TempSparge_Degraded2oo2 := FALSE;
bTMR_TempSparge_Degraded1oo1 := FALSE;
bTMR_TempSparge_TripleFail := FALSE;
IF (byTMR_TempSparge_HealthMask = 16#07) THEN
    (* Full 2oo3 Healthy: Exact 3-input Median Selection *)
    IF ((rTempSpargeWater_TT102A >= rTempSpargeWater_TT102B) AND (rTempSpargeWater_TT102A <= rTempSpargeWater_TT102C)) OR ((rTempSpargeWater_TT102A <= rTempSpargeWater_TT102B) AND (rTempSpargeWater_TT102A >= rTempSpargeWater_TT102C)) THEN
        rVotedSpargeTemp_DegC := rTempSpargeWater_TT102A;
    ELSIF ((rTempSpargeWater_TT102B >= rTempSpargeWater_TT102A) AND (rTempSpargeWater_TT102B <= rTempSpargeWater_TT102C)) OR ((rTempSpargeWater_TT102B <= rTempSpargeWater_TT102A) AND (rTempSpargeWater_TT102B >= rTempSpargeWater_TT102C)) THEN
        rVotedSpargeTemp_DegC := rTempSpargeWater_TT102B;
    ELSE
        rVotedSpargeTemp_DegC := rTempSpargeWater_TT102C;
    END_IF;
    rTMR_TempSparge_HoldValue := rVotedSpargeTemp_DegC;
ELSIF (byTMR_TempSparge_HealthMask = 16#03) THEN
    (* Degraded 2oo2: Channels A & B *)
    bTMR_TempSparge_Degraded2oo2 := TRUE;
    rVotedSpargeTemp_DegC := 0.5 * (rTempSpargeWater_TT102A + rTempSpargeWater_TT102B);
    IF (rTMR_TempSparge_DiffAB > 2.5 * rTMR_TempSparge_Tolerance) THEN
        rVotedSpargeTemp_DegC := rTMR_TempSparge_PrevVoted;
    END_IF;
    rTMR_TempSparge_HoldValue := rVotedSpargeTemp_DegC;
ELSIF (byTMR_TempSparge_HealthMask = 16#05) THEN
    (* Degraded 2oo2: Channels A & C *)
    bTMR_TempSparge_Degraded2oo2 := TRUE;
    rVotedSpargeTemp_DegC := 0.5 * (rTempSpargeWater_TT102A + rTempSpargeWater_TT102C);
    IF (rTMR_TempSparge_DiffCA > 2.5 * rTMR_TempSparge_Tolerance) THEN
        rVotedSpargeTemp_DegC := rTMR_TempSparge_PrevVoted;
    END_IF;
    rTMR_TempSparge_HoldValue := rVotedSpargeTemp_DegC;
ELSIF (byTMR_TempSparge_HealthMask = 16#06) THEN
    (* Degraded 2oo2: Channels B & C *)
    bTMR_TempSparge_Degraded2oo2 := TRUE;
    rVotedSpargeTemp_DegC := 0.5 * (rTempSpargeWater_TT102B + rTempSpargeWater_TT102C);
    IF (rTMR_TempSparge_DiffBC > 2.5 * rTMR_TempSparge_Tolerance) THEN
        rVotedSpargeTemp_DegC := rTMR_TempSparge_PrevVoted;
    END_IF;
    rTMR_TempSparge_HoldValue := rVotedSpargeTemp_DegC;
ELSIF (byTMR_TempSparge_HealthMask = 16#01) THEN
    (* Degraded 1oo1: Channel A only *)
    bTMR_TempSparge_Degraded1oo1 := TRUE;
    rVotedSpargeTemp_DegC := rTempSpargeWater_TT102A;
    rTMR_TempSparge_HoldValue := rVotedSpargeTemp_DegC;
ELSIF (byTMR_TempSparge_HealthMask = 16#02) THEN
    (* Degraded 1oo1: Channel B only *)
    bTMR_TempSparge_Degraded1oo1 := TRUE;
    rVotedSpargeTemp_DegC := rTempSpargeWater_TT102B;
    rTMR_TempSparge_HoldValue := rVotedSpargeTemp_DegC;
ELSIF (byTMR_TempSparge_HealthMask = 16#04) THEN
    (* Degraded 1oo1: Channel C only *)
    bTMR_TempSparge_Degraded1oo1 := TRUE;
    rVotedSpargeTemp_DegC := rTempSpargeWater_TT102C;
    rTMR_TempSparge_HoldValue := rVotedSpargeTemp_DegC;
ELSE
    (* Triple Channel Loss 0oo3: Fail-Safe Last-Good or Nominal Default *)
    bTMR_TempSparge_TripleFail := TRUE;
    IF bFirstScanInitDone THEN
        rVotedSpargeTemp_DegC := rTMR_TempSparge_HoldValue;
    ELSE
        rVotedSpargeTemp_DegC := 78.0;
    END_IF;
END_IF;

(* Bumpless rate-of-change conditioning across degradation transitions *)
IF bFirstScanInitDone THEN
    IF (rVotedSpargeTemp_DegC - rTMR_TempSparge_PrevVoted) > (rTMR_TempSparge_MaxSlewRate * rDtSec) THEN
        rVotedSpargeTemp_DegC := rTMR_TempSparge_PrevVoted + (rTMR_TempSparge_MaxSlewRate * rDtSec);
    ELSIF (rTMR_TempSparge_PrevVoted - rVotedSpargeTemp_DegC) > (rTMR_TempSparge_MaxSlewRate * rDtSec) THEN
        rVotedSpargeTemp_DegC := rTMR_TempSparge_PrevVoted - (rTMR_TempSparge_MaxSlewRate * rDtSec);
    END_IF;
END_IF;
rTMR_TempSparge_PrevVoted := rVotedSpargeTemp_DegC;

(* -------------------------------------------------------------------------------------------------------------------- *)
(* TMR Triad 3: Main Wort Run-Off Volumetric Flow [hL/h] *)
(* -------------------------------------------------------------------------------------------------------------------- *)
IF bLauterResetPB AND NOT bFlowRunoff_Fault_ChA AND (rFlowWortRunoff_FT103A >= 0.0) AND (rFlowWortRunoff_FT103A <= 900.0) THEN
    bTMR_FlowRunoff_LatchedFaultA := FALSE;
    rTMR_FlowRunoff_TimerChA := 0.0;
END_IF;
IF bLauterResetPB AND NOT bFlowRunoff_Fault_ChB AND (rFlowWortRunoff_FT103B >= 0.0) AND (rFlowWortRunoff_FT103B <= 900.0) THEN
    bTMR_FlowRunoff_LatchedFaultB := FALSE;
    rTMR_FlowRunoff_TimerChB := 0.0;
END_IF;
IF bLauterResetPB AND NOT bFlowRunoff_Fault_ChC AND (rFlowWortRunoff_FT103C >= 0.0) AND (rFlowWortRunoff_FT103C <= 900.0) THEN
    bTMR_FlowRunoff_LatchedFaultC := FALSE;
    rTMR_FlowRunoff_TimerChC := 0.0;
END_IF;

(* Out-of-range hardware diagnostic check *)
IF bFlowRunoff_Fault_ChA OR (rFlowWortRunoff_FT103A < 0.0) OR (rFlowWortRunoff_FT103A > 900.0) THEN
    bTMR_FlowRunoff_LatchedFaultA := TRUE;
END_IF;
IF bFlowRunoff_Fault_ChB OR (rFlowWortRunoff_FT103B < 0.0) OR (rFlowWortRunoff_FT103B > 900.0) THEN
    bTMR_FlowRunoff_LatchedFaultB := TRUE;
END_IF;
IF bFlowRunoff_Fault_ChC OR (rFlowWortRunoff_FT103C < 0.0) OR (rFlowWortRunoff_FT103C > 900.0) THEN
    bTMR_FlowRunoff_LatchedFaultC := TRUE;
END_IF;

(* Pairwise absolute deviation computation [hL/h] *)
rTMR_FlowRunoff_DiffAB := ABS(rFlowWortRunoff_FT103A - rFlowWortRunoff_FT103B);
rTMR_FlowRunoff_DiffBC := ABS(rFlowWortRunoff_FT103B - rFlowWortRunoff_FT103C);
rTMR_FlowRunoff_DiffCA := ABS(rFlowWortRunoff_FT103C - rFlowWortRunoff_FT103A);

(* Discrepancy isolation when all 3 channels are nominally online *)
IF (NOT bTMR_FlowRunoff_LatchedFaultA) AND (NOT bTMR_FlowRunoff_LatchedFaultB) AND (NOT bTMR_FlowRunoff_LatchedFaultC) THEN
    IF (rTMR_FlowRunoff_DiffAB > rTMR_FlowRunoff_Tolerance) AND (rTMR_FlowRunoff_DiffCA > rTMR_FlowRunoff_Tolerance) AND (rTMR_FlowRunoff_DiffBC <= rTMR_FlowRunoff_Tolerance) THEN
        rTMR_FlowRunoff_TimerChA := rTMR_FlowRunoff_TimerChA + rDtSec;
    ELSE
        rTMR_FlowRunoff_TimerChA := MAX(0.0, rTMR_FlowRunoff_TimerChA - 0.5 * rDtSec);
    END_IF;
    IF (rTMR_FlowRunoff_DiffAB > rTMR_FlowRunoff_Tolerance) AND (rTMR_FlowRunoff_DiffBC > rTMR_FlowRunoff_Tolerance) AND (rTMR_FlowRunoff_DiffCA <= rTMR_FlowRunoff_Tolerance) THEN
        rTMR_FlowRunoff_TimerChB := rTMR_FlowRunoff_TimerChB + rDtSec;
    ELSE
        rTMR_FlowRunoff_TimerChB := MAX(0.0, rTMR_FlowRunoff_TimerChB - 0.5 * rDtSec);
    END_IF;
    IF (rTMR_FlowRunoff_DiffBC > rTMR_FlowRunoff_Tolerance) AND (rTMR_FlowRunoff_DiffCA > rTMR_FlowRunoff_Tolerance) AND (rTMR_FlowRunoff_DiffAB <= rTMR_FlowRunoff_Tolerance) THEN
        rTMR_FlowRunoff_TimerChC := rTMR_FlowRunoff_TimerChC + rDtSec;
    ELSE
        rTMR_FlowRunoff_TimerChC := MAX(0.0, rTMR_FlowRunoff_TimerChC - 0.5 * rDtSec);
    END_IF;
    IF (rTMR_FlowRunoff_TimerChA >= rTMR_FlowRunoff_TripDelaySec) THEN bTMR_FlowRunoff_LatchedFaultA := TRUE; END_IF;
    IF (rTMR_FlowRunoff_TimerChB >= rTMR_FlowRunoff_TripDelaySec) THEN bTMR_FlowRunoff_LatchedFaultB := TRUE; END_IF;
    IF (rTMR_FlowRunoff_TimerChC >= rTMR_FlowRunoff_TripDelaySec) THEN bTMR_FlowRunoff_LatchedFaultC := TRUE; END_IF;
END_IF;

(* Build 3-bit channel health mask *)
byTMR_FlowRunoff_HealthMask := 16#00;
IF NOT bTMR_FlowRunoff_LatchedFaultA THEN byTMR_FlowRunoff_HealthMask := byTMR_FlowRunoff_HealthMask OR 16#01; END_IF;
IF NOT bTMR_FlowRunoff_LatchedFaultB THEN byTMR_FlowRunoff_HealthMask := byTMR_FlowRunoff_HealthMask OR 16#02; END_IF;
IF NOT bTMR_FlowRunoff_LatchedFaultC THEN byTMR_FlowRunoff_HealthMask := byTMR_FlowRunoff_HealthMask OR 16#04; END_IF;

(* 2oo3 Median Voting / 2oo2 / 1oo1 / 0oo3 Bumpless Degradation *)
bTMR_FlowRunoff_Degraded2oo2 := FALSE;
bTMR_FlowRunoff_Degraded1oo1 := FALSE;
bTMR_FlowRunoff_TripleFail := FALSE;
IF (byTMR_FlowRunoff_HealthMask = 16#07) THEN
    (* Full 2oo3 Healthy: Exact 3-input Median Selection *)
    IF ((rFlowWortRunoff_FT103A >= rFlowWortRunoff_FT103B) AND (rFlowWortRunoff_FT103A <= rFlowWortRunoff_FT103C)) OR ((rFlowWortRunoff_FT103A <= rFlowWortRunoff_FT103B) AND (rFlowWortRunoff_FT103A >= rFlowWortRunoff_FT103C)) THEN
        rVotedRunoffFlow_HLH := rFlowWortRunoff_FT103A;
    ELSIF ((rFlowWortRunoff_FT103B >= rFlowWortRunoff_FT103A) AND (rFlowWortRunoff_FT103B <= rFlowWortRunoff_FT103C)) OR ((rFlowWortRunoff_FT103B <= rFlowWortRunoff_FT103A) AND (rFlowWortRunoff_FT103B >= rFlowWortRunoff_FT103C)) THEN
        rVotedRunoffFlow_HLH := rFlowWortRunoff_FT103B;
    ELSE
        rVotedRunoffFlow_HLH := rFlowWortRunoff_FT103C;
    END_IF;
    rTMR_FlowRunoff_HoldValue := rVotedRunoffFlow_HLH;
ELSIF (byTMR_FlowRunoff_HealthMask = 16#03) THEN
    (* Degraded 2oo2: Channels A & B *)
    bTMR_FlowRunoff_Degraded2oo2 := TRUE;
    rVotedRunoffFlow_HLH := 0.5 * (rFlowWortRunoff_FT103A + rFlowWortRunoff_FT103B);
    IF (rTMR_FlowRunoff_DiffAB > 2.5 * rTMR_FlowRunoff_Tolerance) THEN
        rVotedRunoffFlow_HLH := rTMR_FlowRunoff_PrevVoted;
    END_IF;
    rTMR_FlowRunoff_HoldValue := rVotedRunoffFlow_HLH;
ELSIF (byTMR_FlowRunoff_HealthMask = 16#05) THEN
    (* Degraded 2oo2: Channels A & C *)
    bTMR_FlowRunoff_Degraded2oo2 := TRUE;
    rVotedRunoffFlow_HLH := 0.5 * (rFlowWortRunoff_FT103A + rFlowWortRunoff_FT103C);
    IF (rTMR_FlowRunoff_DiffCA > 2.5 * rTMR_FlowRunoff_Tolerance) THEN
        rVotedRunoffFlow_HLH := rTMR_FlowRunoff_PrevVoted;
    END_IF;
    rTMR_FlowRunoff_HoldValue := rVotedRunoffFlow_HLH;
ELSIF (byTMR_FlowRunoff_HealthMask = 16#06) THEN
    (* Degraded 2oo2: Channels B & C *)
    bTMR_FlowRunoff_Degraded2oo2 := TRUE;
    rVotedRunoffFlow_HLH := 0.5 * (rFlowWortRunoff_FT103B + rFlowWortRunoff_FT103C);
    IF (rTMR_FlowRunoff_DiffBC > 2.5 * rTMR_FlowRunoff_Tolerance) THEN
        rVotedRunoffFlow_HLH := rTMR_FlowRunoff_PrevVoted;
    END_IF;
    rTMR_FlowRunoff_HoldValue := rVotedRunoffFlow_HLH;
ELSIF (byTMR_FlowRunoff_HealthMask = 16#01) THEN
    (* Degraded 1oo1: Channel A only *)
    bTMR_FlowRunoff_Degraded1oo1 := TRUE;
    rVotedRunoffFlow_HLH := rFlowWortRunoff_FT103A;
    rTMR_FlowRunoff_HoldValue := rVotedRunoffFlow_HLH;
ELSIF (byTMR_FlowRunoff_HealthMask = 16#02) THEN
    (* Degraded 1oo1: Channel B only *)
    bTMR_FlowRunoff_Degraded1oo1 := TRUE;
    rVotedRunoffFlow_HLH := rFlowWortRunoff_FT103B;
    rTMR_FlowRunoff_HoldValue := rVotedRunoffFlow_HLH;
ELSIF (byTMR_FlowRunoff_HealthMask = 16#04) THEN
    (* Degraded 1oo1: Channel C only *)
    bTMR_FlowRunoff_Degraded1oo1 := TRUE;
    rVotedRunoffFlow_HLH := rFlowWortRunoff_FT103C;
    rTMR_FlowRunoff_HoldValue := rVotedRunoffFlow_HLH;
ELSE
    (* Triple Channel Loss 0oo3: Fail-Safe Last-Good or Nominal Default *)
    bTMR_FlowRunoff_TripleFail := TRUE;
    IF bFirstScanInitDone THEN
        rVotedRunoffFlow_HLH := rTMR_FlowRunoff_HoldValue;
    ELSE
        rVotedRunoffFlow_HLH := 0.0;
    END_IF;
END_IF;

(* Bumpless rate-of-change conditioning across degradation transitions *)
IF bFirstScanInitDone THEN
    IF (rVotedRunoffFlow_HLH - rTMR_FlowRunoff_PrevVoted) > (rTMR_FlowRunoff_MaxSlewRate * rDtSec) THEN
        rVotedRunoffFlow_HLH := rTMR_FlowRunoff_PrevVoted + (rTMR_FlowRunoff_MaxSlewRate * rDtSec);
    ELSIF (rTMR_FlowRunoff_PrevVoted - rVotedRunoffFlow_HLH) > (rTMR_FlowRunoff_MaxSlewRate * rDtSec) THEN
        rVotedRunoffFlow_HLH := rTMR_FlowRunoff_PrevVoted - (rTMR_FlowRunoff_MaxSlewRate * rDtSec);
    END_IF;
END_IF;
rTMR_FlowRunoff_PrevVoted := rVotedRunoffFlow_HLH;

(* -------------------------------------------------------------------------------------------------------------------- *)
(* TMR Triad 4: Inline Optical Wort Turbidity Photometer [EBC] *)
(* -------------------------------------------------------------------------------------------------------------------- *)
IF bLauterResetPB AND NOT bTurbidity_Fault_ChA AND (rTurbidityWort_AT104A >= 0.0) AND (rTurbidityWort_AT104A <= 250.0) THEN
    bTMR_Turbidity_LatchedFaultA := FALSE;
    rTMR_Turbidity_TimerChA := 0.0;
END_IF;
IF bLauterResetPB AND NOT bTurbidity_Fault_ChB AND (rTurbidityWort_AT104B >= 0.0) AND (rTurbidityWort_AT104B <= 250.0) THEN
    bTMR_Turbidity_LatchedFaultB := FALSE;
    rTMR_Turbidity_TimerChB := 0.0;
END_IF;
IF bLauterResetPB AND NOT bTurbidity_Fault_ChC AND (rTurbidityWort_AT104C >= 0.0) AND (rTurbidityWort_AT104C <= 250.0) THEN
    bTMR_Turbidity_LatchedFaultC := FALSE;
    rTMR_Turbidity_TimerChC := 0.0;
END_IF;

(* Out-of-range hardware diagnostic check *)
IF bTurbidity_Fault_ChA OR (rTurbidityWort_AT104A < 0.0) OR (rTurbidityWort_AT104A > 250.0) THEN
    bTMR_Turbidity_LatchedFaultA := TRUE;
END_IF;
IF bTurbidity_Fault_ChB OR (rTurbidityWort_AT104B < 0.0) OR (rTurbidityWort_AT104B > 250.0) THEN
    bTMR_Turbidity_LatchedFaultB := TRUE;
END_IF;
IF bTurbidity_Fault_ChC OR (rTurbidityWort_AT104C < 0.0) OR (rTurbidityWort_AT104C > 250.0) THEN
    bTMR_Turbidity_LatchedFaultC := TRUE;
END_IF;

(* Pairwise absolute deviation computation [EBC] *)
rTMR_Turbidity_DiffAB := ABS(rTurbidityWort_AT104A - rTurbidityWort_AT104B);
rTMR_Turbidity_DiffBC := ABS(rTurbidityWort_AT104B - rTurbidityWort_AT104C);
rTMR_Turbidity_DiffCA := ABS(rTurbidityWort_AT104C - rTurbidityWort_AT104A);

(* Discrepancy isolation when all 3 channels are nominally online *)
IF (NOT bTMR_Turbidity_LatchedFaultA) AND (NOT bTMR_Turbidity_LatchedFaultB) AND (NOT bTMR_Turbidity_LatchedFaultC) THEN
    IF (rTMR_Turbidity_DiffAB > rTMR_Turbidity_Tolerance) AND (rTMR_Turbidity_DiffCA > rTMR_Turbidity_Tolerance) AND (rTMR_Turbidity_DiffBC <= rTMR_Turbidity_Tolerance) THEN
        rTMR_Turbidity_TimerChA := rTMR_Turbidity_TimerChA + rDtSec;
    ELSE
        rTMR_Turbidity_TimerChA := MAX(0.0, rTMR_Turbidity_TimerChA - 0.5 * rDtSec);
    END_IF;
    IF (rTMR_Turbidity_DiffAB > rTMR_Turbidity_Tolerance) AND (rTMR_Turbidity_DiffBC > rTMR_Turbidity_Tolerance) AND (rTMR_Turbidity_DiffCA <= rTMR_Turbidity_Tolerance) THEN
        rTMR_Turbidity_TimerChB := rTMR_Turbidity_TimerChB + rDtSec;
    ELSE
        rTMR_Turbidity_TimerChB := MAX(0.0, rTMR_Turbidity_TimerChB - 0.5 * rDtSec);
    END_IF;
    IF (rTMR_Turbidity_DiffBC > rTMR_Turbidity_Tolerance) AND (rTMR_Turbidity_DiffCA > rTMR_Turbidity_Tolerance) AND (rTMR_Turbidity_DiffAB <= rTMR_Turbidity_Tolerance) THEN
        rTMR_Turbidity_TimerChC := rTMR_Turbidity_TimerChC + rDtSec;
    ELSE
        rTMR_Turbidity_TimerChC := MAX(0.0, rTMR_Turbidity_TimerChC - 0.5 * rDtSec);
    END_IF;
    IF (rTMR_Turbidity_TimerChA >= rTMR_Turbidity_TripDelaySec) THEN bTMR_Turbidity_LatchedFaultA := TRUE; END_IF;
    IF (rTMR_Turbidity_TimerChB >= rTMR_Turbidity_TripDelaySec) THEN bTMR_Turbidity_LatchedFaultB := TRUE; END_IF;
    IF (rTMR_Turbidity_TimerChC >= rTMR_Turbidity_TripDelaySec) THEN bTMR_Turbidity_LatchedFaultC := TRUE; END_IF;
END_IF;

(* Build 3-bit channel health mask *)
byTMR_Turbidity_HealthMask := 16#00;
IF NOT bTMR_Turbidity_LatchedFaultA THEN byTMR_Turbidity_HealthMask := byTMR_Turbidity_HealthMask OR 16#01; END_IF;
IF NOT bTMR_Turbidity_LatchedFaultB THEN byTMR_Turbidity_HealthMask := byTMR_Turbidity_HealthMask OR 16#02; END_IF;
IF NOT bTMR_Turbidity_LatchedFaultC THEN byTMR_Turbidity_HealthMask := byTMR_Turbidity_HealthMask OR 16#04; END_IF;

(* 2oo3 Median Voting / 2oo2 / 1oo1 / 0oo3 Bumpless Degradation *)
bTMR_Turbidity_Degraded2oo2 := FALSE;
bTMR_Turbidity_Degraded1oo1 := FALSE;
bTMR_Turbidity_TripleFail := FALSE;
IF (byTMR_Turbidity_HealthMask = 16#07) THEN
    (* Full 2oo3 Healthy: Exact 3-input Median Selection *)
    IF ((rTurbidityWort_AT104A >= rTurbidityWort_AT104B) AND (rTurbidityWort_AT104A <= rTurbidityWort_AT104C)) OR ((rTurbidityWort_AT104A <= rTurbidityWort_AT104B) AND (rTurbidityWort_AT104A >= rTurbidityWort_AT104C)) THEN
        rVotedTurbidity_EBC := rTurbidityWort_AT104A;
    ELSIF ((rTurbidityWort_AT104B >= rTurbidityWort_AT104A) AND (rTurbidityWort_AT104B <= rTurbidityWort_AT104C)) OR ((rTurbidityWort_AT104B <= rTurbidityWort_AT104A) AND (rTurbidityWort_AT104B >= rTurbidityWort_AT104C)) THEN
        rVotedTurbidity_EBC := rTurbidityWort_AT104B;
    ELSE
        rVotedTurbidity_EBC := rTurbidityWort_AT104C;
    END_IF;
    rTMR_Turbidity_HoldValue := rVotedTurbidity_EBC;
ELSIF (byTMR_Turbidity_HealthMask = 16#03) THEN
    (* Degraded 2oo2: Channels A & B *)
    bTMR_Turbidity_Degraded2oo2 := TRUE;
    rVotedTurbidity_EBC := 0.5 * (rTurbidityWort_AT104A + rTurbidityWort_AT104B);
    IF (rTMR_Turbidity_DiffAB > 2.5 * rTMR_Turbidity_Tolerance) THEN
        rVotedTurbidity_EBC := rTMR_Turbidity_PrevVoted;
    END_IF;
    rTMR_Turbidity_HoldValue := rVotedTurbidity_EBC;
ELSIF (byTMR_Turbidity_HealthMask = 16#05) THEN
    (* Degraded 2oo2: Channels A & C *)
    bTMR_Turbidity_Degraded2oo2 := TRUE;
    rVotedTurbidity_EBC := 0.5 * (rTurbidityWort_AT104A + rTurbidityWort_AT104C);
    IF (rTMR_Turbidity_DiffCA > 2.5 * rTMR_Turbidity_Tolerance) THEN
        rVotedTurbidity_EBC := rTMR_Turbidity_PrevVoted;
    END_IF;
    rTMR_Turbidity_HoldValue := rVotedTurbidity_EBC;
ELSIF (byTMR_Turbidity_HealthMask = 16#06) THEN
    (* Degraded 2oo2: Channels B & C *)
    bTMR_Turbidity_Degraded2oo2 := TRUE;
    rVotedTurbidity_EBC := 0.5 * (rTurbidityWort_AT104B + rTurbidityWort_AT104C);
    IF (rTMR_Turbidity_DiffBC > 2.5 * rTMR_Turbidity_Tolerance) THEN
        rVotedTurbidity_EBC := rTMR_Turbidity_PrevVoted;
    END_IF;
    rTMR_Turbidity_HoldValue := rVotedTurbidity_EBC;
ELSIF (byTMR_Turbidity_HealthMask = 16#01) THEN
    (* Degraded 1oo1: Channel A only *)
    bTMR_Turbidity_Degraded1oo1 := TRUE;
    rVotedTurbidity_EBC := rTurbidityWort_AT104A;
    rTMR_Turbidity_HoldValue := rVotedTurbidity_EBC;
ELSIF (byTMR_Turbidity_HealthMask = 16#02) THEN
    (* Degraded 1oo1: Channel B only *)
    bTMR_Turbidity_Degraded1oo1 := TRUE;
    rVotedTurbidity_EBC := rTurbidityWort_AT104B;
    rTMR_Turbidity_HoldValue := rVotedTurbidity_EBC;
ELSIF (byTMR_Turbidity_HealthMask = 16#04) THEN
    (* Degraded 1oo1: Channel C only *)
    bTMR_Turbidity_Degraded1oo1 := TRUE;
    rVotedTurbidity_EBC := rTurbidityWort_AT104C;
    rTMR_Turbidity_HoldValue := rVotedTurbidity_EBC;
ELSE
    (* Triple Channel Loss 0oo3: Fail-Safe Last-Good or Nominal Default *)
    bTMR_Turbidity_TripleFail := TRUE;
    IF bFirstScanInitDone THEN
        rVotedTurbidity_EBC := rTMR_Turbidity_HoldValue;
    ELSE
        rVotedTurbidity_EBC := 35.0;
    END_IF;
END_IF;

(* Bumpless rate-of-change conditioning across degradation transitions *)
IF bFirstScanInitDone THEN
    IF (rVotedTurbidity_EBC - rTMR_Turbidity_PrevVoted) > (rTMR_Turbidity_MaxSlewRate * rDtSec) THEN
        rVotedTurbidity_EBC := rTMR_Turbidity_PrevVoted + (rTMR_Turbidity_MaxSlewRate * rDtSec);
    ELSIF (rTMR_Turbidity_PrevVoted - rVotedTurbidity_EBC) > (rTMR_Turbidity_MaxSlewRate * rDtSec) THEN
        rVotedTurbidity_EBC := rTMR_Turbidity_PrevVoted - (rTMR_Turbidity_MaxSlewRate * rDtSec);
    END_IF;
END_IF;
rTMR_Turbidity_PrevVoted := rVotedTurbidity_EBC;

(* -------------------------------------------------------------------------------------------------------------------- *)
(* TMR Triad 5: Hydraulic Rake Lifting Cylinder Elevation [mm] *)
(* -------------------------------------------------------------------------------------------------------------------- *)
IF bLauterResetPB AND NOT bRakeLiftPos_Fault_ChA AND (rRakeLiftPos_ZT105A >= 0.0) AND (rRakeLiftPos_ZT105A <= 650.0) THEN
    bTMR_RakePos_LatchedFaultA := FALSE;
    rTMR_RakePos_TimerChA := 0.0;
END_IF;
IF bLauterResetPB AND NOT bRakeLiftPos_Fault_ChB AND (rRakeLiftPos_ZT105B >= 0.0) AND (rRakeLiftPos_ZT105B <= 650.0) THEN
    bTMR_RakePos_LatchedFaultB := FALSE;
    rTMR_RakePos_TimerChB := 0.0;
END_IF;
IF bLauterResetPB AND NOT bRakeLiftPos_Fault_ChC AND (rRakeLiftPos_ZT105C >= 0.0) AND (rRakeLiftPos_ZT105C <= 650.0) THEN
    bTMR_RakePos_LatchedFaultC := FALSE;
    rTMR_RakePos_TimerChC := 0.0;
END_IF;

(* Out-of-range hardware diagnostic check *)
IF bRakeLiftPos_Fault_ChA OR (rRakeLiftPos_ZT105A < 0.0) OR (rRakeLiftPos_ZT105A > 650.0) THEN
    bTMR_RakePos_LatchedFaultA := TRUE;
END_IF;
IF bRakeLiftPos_Fault_ChB OR (rRakeLiftPos_ZT105B < 0.0) OR (rRakeLiftPos_ZT105B > 650.0) THEN
    bTMR_RakePos_LatchedFaultB := TRUE;
END_IF;
IF bRakeLiftPos_Fault_ChC OR (rRakeLiftPos_ZT105C < 0.0) OR (rRakeLiftPos_ZT105C > 650.0) THEN
    bTMR_RakePos_LatchedFaultC := TRUE;
END_IF;

(* Pairwise absolute deviation computation [mm] *)
rTMR_RakePos_DiffAB := ABS(rRakeLiftPos_ZT105A - rRakeLiftPos_ZT105B);
rTMR_RakePos_DiffBC := ABS(rRakeLiftPos_ZT105B - rRakeLiftPos_ZT105C);
rTMR_RakePos_DiffCA := ABS(rRakeLiftPos_ZT105C - rRakeLiftPos_ZT105A);

(* Discrepancy isolation when all 3 channels are nominally online *)
IF (NOT bTMR_RakePos_LatchedFaultA) AND (NOT bTMR_RakePos_LatchedFaultB) AND (NOT bTMR_RakePos_LatchedFaultC) THEN
    IF (rTMR_RakePos_DiffAB > rTMR_RakePos_Tolerance) AND (rTMR_RakePos_DiffCA > rTMR_RakePos_Tolerance) AND (rTMR_RakePos_DiffBC <= rTMR_RakePos_Tolerance) THEN
        rTMR_RakePos_TimerChA := rTMR_RakePos_TimerChA + rDtSec;
    ELSE
        rTMR_RakePos_TimerChA := MAX(0.0, rTMR_RakePos_TimerChA - 0.5 * rDtSec);
    END_IF;
    IF (rTMR_RakePos_DiffAB > rTMR_RakePos_Tolerance) AND (rTMR_RakePos_DiffBC > rTMR_RakePos_Tolerance) AND (rTMR_RakePos_DiffCA <= rTMR_RakePos_Tolerance) THEN
        rTMR_RakePos_TimerChB := rTMR_RakePos_TimerChB + rDtSec;
    ELSE
        rTMR_RakePos_TimerChB := MAX(0.0, rTMR_RakePos_TimerChB - 0.5 * rDtSec);
    END_IF;
    IF (rTMR_RakePos_DiffBC > rTMR_RakePos_Tolerance) AND (rTMR_RakePos_DiffCA > rTMR_RakePos_Tolerance) AND (rTMR_RakePos_DiffAB <= rTMR_RakePos_Tolerance) THEN
        rTMR_RakePos_TimerChC := rTMR_RakePos_TimerChC + rDtSec;
    ELSE
        rTMR_RakePos_TimerChC := MAX(0.0, rTMR_RakePos_TimerChC - 0.5 * rDtSec);
    END_IF;
    IF (rTMR_RakePos_TimerChA >= rTMR_RakePos_TripDelaySec) THEN bTMR_RakePos_LatchedFaultA := TRUE; END_IF;
    IF (rTMR_RakePos_TimerChB >= rTMR_RakePos_TripDelaySec) THEN bTMR_RakePos_LatchedFaultB := TRUE; END_IF;
    IF (rTMR_RakePos_TimerChC >= rTMR_RakePos_TripDelaySec) THEN bTMR_RakePos_LatchedFaultC := TRUE; END_IF;
END_IF;

(* Build 3-bit channel health mask *)
byTMR_RakePos_HealthMask := 16#00;
IF NOT bTMR_RakePos_LatchedFaultA THEN byTMR_RakePos_HealthMask := byTMR_RakePos_HealthMask OR 16#01; END_IF;
IF NOT bTMR_RakePos_LatchedFaultB THEN byTMR_RakePos_HealthMask := byTMR_RakePos_HealthMask OR 16#02; END_IF;
IF NOT bTMR_RakePos_LatchedFaultC THEN byTMR_RakePos_HealthMask := byTMR_RakePos_HealthMask OR 16#04; END_IF;

(* 2oo3 Median Voting / 2oo2 / 1oo1 / 0oo3 Bumpless Degradation *)
bTMR_RakePos_Degraded2oo2 := FALSE;
bTMR_RakePos_Degraded1oo1 := FALSE;
bTMR_RakePos_TripleFail := FALSE;
IF (byTMR_RakePos_HealthMask = 16#07) THEN
    (* Full 2oo3 Healthy: Exact 3-input Median Selection *)
    IF ((rRakeLiftPos_ZT105A >= rRakeLiftPos_ZT105B) AND (rRakeLiftPos_ZT105A <= rRakeLiftPos_ZT105C)) OR ((rRakeLiftPos_ZT105A <= rRakeLiftPos_ZT105B) AND (rRakeLiftPos_ZT105A >= rRakeLiftPos_ZT105C)) THEN
        rVotedRakeHeight_Mm := rRakeLiftPos_ZT105A;
    ELSIF ((rRakeLiftPos_ZT105B >= rRakeLiftPos_ZT105A) AND (rRakeLiftPos_ZT105B <= rRakeLiftPos_ZT105C)) OR ((rRakeLiftPos_ZT105B <= rRakeLiftPos_ZT105A) AND (rRakeLiftPos_ZT105B >= rRakeLiftPos_ZT105C)) THEN
        rVotedRakeHeight_Mm := rRakeLiftPos_ZT105B;
    ELSE
        rVotedRakeHeight_Mm := rRakeLiftPos_ZT105C;
    END_IF;
    rTMR_RakePos_HoldValue := rVotedRakeHeight_Mm;
ELSIF (byTMR_RakePos_HealthMask = 16#03) THEN
    (* Degraded 2oo2: Channels A & B *)
    bTMR_RakePos_Degraded2oo2 := TRUE;
    rVotedRakeHeight_Mm := 0.5 * (rRakeLiftPos_ZT105A + rRakeLiftPos_ZT105B);
    IF (rTMR_RakePos_DiffAB > 2.5 * rTMR_RakePos_Tolerance) THEN
        rVotedRakeHeight_Mm := rTMR_RakePos_PrevVoted;
    END_IF;
    rTMR_RakePos_HoldValue := rVotedRakeHeight_Mm;
ELSIF (byTMR_RakePos_HealthMask = 16#05) THEN
    (* Degraded 2oo2: Channels A & C *)
    bTMR_RakePos_Degraded2oo2 := TRUE;
    rVotedRakeHeight_Mm := 0.5 * (rRakeLiftPos_ZT105A + rRakeLiftPos_ZT105C);
    IF (rTMR_RakePos_DiffCA > 2.5 * rTMR_RakePos_Tolerance) THEN
        rVotedRakeHeight_Mm := rTMR_RakePos_PrevVoted;
    END_IF;
    rTMR_RakePos_HoldValue := rVotedRakeHeight_Mm;
ELSIF (byTMR_RakePos_HealthMask = 16#06) THEN
    (* Degraded 2oo2: Channels B & C *)
    bTMR_RakePos_Degraded2oo2 := TRUE;
    rVotedRakeHeight_Mm := 0.5 * (rRakeLiftPos_ZT105B + rRakeLiftPos_ZT105C);
    IF (rTMR_RakePos_DiffBC > 2.5 * rTMR_RakePos_Tolerance) THEN
        rVotedRakeHeight_Mm := rTMR_RakePos_PrevVoted;
    END_IF;
    rTMR_RakePos_HoldValue := rVotedRakeHeight_Mm;
ELSIF (byTMR_RakePos_HealthMask = 16#01) THEN
    (* Degraded 1oo1: Channel A only *)
    bTMR_RakePos_Degraded1oo1 := TRUE;
    rVotedRakeHeight_Mm := rRakeLiftPos_ZT105A;
    rTMR_RakePos_HoldValue := rVotedRakeHeight_Mm;
ELSIF (byTMR_RakePos_HealthMask = 16#02) THEN
    (* Degraded 1oo1: Channel B only *)
    bTMR_RakePos_Degraded1oo1 := TRUE;
    rVotedRakeHeight_Mm := rRakeLiftPos_ZT105B;
    rTMR_RakePos_HoldValue := rVotedRakeHeight_Mm;
ELSIF (byTMR_RakePos_HealthMask = 16#04) THEN
    (* Degraded 1oo1: Channel C only *)
    bTMR_RakePos_Degraded1oo1 := TRUE;
    rVotedRakeHeight_Mm := rRakeLiftPos_ZT105C;
    rTMR_RakePos_HoldValue := rVotedRakeHeight_Mm;
ELSE
    (* Triple Channel Loss 0oo3: Fail-Safe Last-Good or Nominal Default *)
    bTMR_RakePos_TripleFail := TRUE;
    IF bFirstScanInitDone THEN
        rVotedRakeHeight_Mm := rTMR_RakePos_HoldValue;
    ELSE
        rVotedRakeHeight_Mm := 600.0;
    END_IF;
END_IF;

(* Bumpless rate-of-change conditioning across degradation transitions *)
IF bFirstScanInitDone THEN
    IF (rVotedRakeHeight_Mm - rTMR_RakePos_PrevVoted) > (rTMR_RakePos_MaxSlewRate * rDtSec) THEN
        rVotedRakeHeight_Mm := rTMR_RakePos_PrevVoted + (rTMR_RakePos_MaxSlewRate * rDtSec);
    ELSIF (rTMR_RakePos_PrevVoted - rVotedRakeHeight_Mm) > (rTMR_RakePos_MaxSlewRate * rDtSec) THEN
        rVotedRakeHeight_Mm := rTMR_RakePos_PrevVoted - (rTMR_RakePos_MaxSlewRate * rDtSec);
    END_IF;
END_IF;
rTMR_RakePos_PrevVoted := rVotedRakeHeight_Mm;

(* -------------------------------------------------------------------------------------------------------------------- *)
(* TMR Triad 6: Rotary Cutting Knife & Rake Drive Speed [rpm] *)
(* -------------------------------------------------------------------------------------------------------------------- *)
IF bLauterResetPB AND NOT bRakeRotSpeed_Fault_ChA AND (rRakeRotSpeed_ST106A >= -0.5) AND (rRakeRotSpeed_ST106A <= 6.0) THEN
    bTMR_RakeSpeed_LatchedFaultA := FALSE;
    rTMR_RakeSpeed_TimerChA := 0.0;
END_IF;
IF bLauterResetPB AND NOT bRakeRotSpeed_Fault_ChB AND (rRakeRotSpeed_ST106B >= -0.5) AND (rRakeRotSpeed_ST106B <= 6.0) THEN
    bTMR_RakeSpeed_LatchedFaultB := FALSE;
    rTMR_RakeSpeed_TimerChB := 0.0;
END_IF;
IF bLauterResetPB AND NOT bRakeRotSpeed_Fault_ChC AND (rRakeRotSpeed_ST106C >= -0.5) AND (rRakeRotSpeed_ST106C <= 6.0) THEN
    bTMR_RakeSpeed_LatchedFaultC := FALSE;
    rTMR_RakeSpeed_TimerChC := 0.0;
END_IF;

(* Out-of-range hardware diagnostic check *)
IF bRakeRotSpeed_Fault_ChA OR (rRakeRotSpeed_ST106A < -0.5) OR (rRakeRotSpeed_ST106A > 6.0) THEN
    bTMR_RakeSpeed_LatchedFaultA := TRUE;
END_IF;
IF bRakeRotSpeed_Fault_ChB OR (rRakeRotSpeed_ST106B < -0.5) OR (rRakeRotSpeed_ST106B > 6.0) THEN
    bTMR_RakeSpeed_LatchedFaultB := TRUE;
END_IF;
IF bRakeRotSpeed_Fault_ChC OR (rRakeRotSpeed_ST106C < -0.5) OR (rRakeRotSpeed_ST106C > 6.0) THEN
    bTMR_RakeSpeed_LatchedFaultC := TRUE;
END_IF;

(* Pairwise absolute deviation computation [rpm] *)
rTMR_RakeSpeed_DiffAB := ABS(rRakeRotSpeed_ST106A - rRakeRotSpeed_ST106B);
rTMR_RakeSpeed_DiffBC := ABS(rRakeRotSpeed_ST106B - rRakeRotSpeed_ST106C);
rTMR_RakeSpeed_DiffCA := ABS(rRakeRotSpeed_ST106C - rRakeRotSpeed_ST106A);

(* Discrepancy isolation when all 3 channels are nominally online *)
IF (NOT bTMR_RakeSpeed_LatchedFaultA) AND (NOT bTMR_RakeSpeed_LatchedFaultB) AND (NOT bTMR_RakeSpeed_LatchedFaultC) THEN
    IF (rTMR_RakeSpeed_DiffAB > rTMR_RakeSpeed_Tolerance) AND (rTMR_RakeSpeed_DiffCA > rTMR_RakeSpeed_Tolerance) AND (rTMR_RakeSpeed_DiffBC <= rTMR_RakeSpeed_Tolerance) THEN
        rTMR_RakeSpeed_TimerChA := rTMR_RakeSpeed_TimerChA + rDtSec;
    ELSE
        rTMR_RakeSpeed_TimerChA := MAX(0.0, rTMR_RakeSpeed_TimerChA - 0.5 * rDtSec);
    END_IF;
    IF (rTMR_RakeSpeed_DiffAB > rTMR_RakeSpeed_Tolerance) AND (rTMR_RakeSpeed_DiffBC > rTMR_RakeSpeed_Tolerance) AND (rTMR_RakeSpeed_DiffCA <= rTMR_RakeSpeed_Tolerance) THEN
        rTMR_RakeSpeed_TimerChB := rTMR_RakeSpeed_TimerChB + rDtSec;
    ELSE
        rTMR_RakeSpeed_TimerChB := MAX(0.0, rTMR_RakeSpeed_TimerChB - 0.5 * rDtSec);
    END_IF;
    IF (rTMR_RakeSpeed_DiffBC > rTMR_RakeSpeed_Tolerance) AND (rTMR_RakeSpeed_DiffCA > rTMR_RakeSpeed_Tolerance) AND (rTMR_RakeSpeed_DiffAB <= rTMR_RakeSpeed_Tolerance) THEN
        rTMR_RakeSpeed_TimerChC := rTMR_RakeSpeed_TimerChC + rDtSec;
    ELSE
        rTMR_RakeSpeed_TimerChC := MAX(0.0, rTMR_RakeSpeed_TimerChC - 0.5 * rDtSec);
    END_IF;
    IF (rTMR_RakeSpeed_TimerChA >= rTMR_RakeSpeed_TripDelaySec) THEN bTMR_RakeSpeed_LatchedFaultA := TRUE; END_IF;
    IF (rTMR_RakeSpeed_TimerChB >= rTMR_RakeSpeed_TripDelaySec) THEN bTMR_RakeSpeed_LatchedFaultB := TRUE; END_IF;
    IF (rTMR_RakeSpeed_TimerChC >= rTMR_RakeSpeed_TripDelaySec) THEN bTMR_RakeSpeed_LatchedFaultC := TRUE; END_IF;
END_IF;

(* Build 3-bit channel health mask *)
byTMR_RakeSpeed_HealthMask := 16#00;
IF NOT bTMR_RakeSpeed_LatchedFaultA THEN byTMR_RakeSpeed_HealthMask := byTMR_RakeSpeed_HealthMask OR 16#01; END_IF;
IF NOT bTMR_RakeSpeed_LatchedFaultB THEN byTMR_RakeSpeed_HealthMask := byTMR_RakeSpeed_HealthMask OR 16#02; END_IF;
IF NOT bTMR_RakeSpeed_LatchedFaultC THEN byTMR_RakeSpeed_HealthMask := byTMR_RakeSpeed_HealthMask OR 16#04; END_IF;

(* 2oo3 Median Voting / 2oo2 / 1oo1 / 0oo3 Bumpless Degradation *)
bTMR_RakeSpeed_Degraded2oo2 := FALSE;
bTMR_RakeSpeed_Degraded1oo1 := FALSE;
bTMR_RakeSpeed_TripleFail := FALSE;
IF (byTMR_RakeSpeed_HealthMask = 16#07) THEN
    (* Full 2oo3 Healthy: Exact 3-input Median Selection *)
    IF ((rRakeRotSpeed_ST106A >= rRakeRotSpeed_ST106B) AND (rRakeRotSpeed_ST106A <= rRakeRotSpeed_ST106C)) OR ((rRakeRotSpeed_ST106A <= rRakeRotSpeed_ST106B) AND (rRakeRotSpeed_ST106A >= rRakeRotSpeed_ST106C)) THEN
        rVotedRakeSpeed_Rpm := rRakeRotSpeed_ST106A;
    ELSIF ((rRakeRotSpeed_ST106B >= rRakeRotSpeed_ST106A) AND (rRakeRotSpeed_ST106B <= rRakeRotSpeed_ST106C)) OR ((rRakeRotSpeed_ST106B <= rRakeRotSpeed_ST106A) AND (rRakeRotSpeed_ST106B >= rRakeRotSpeed_ST106C)) THEN
        rVotedRakeSpeed_Rpm := rRakeRotSpeed_ST106B;
    ELSE
        rVotedRakeSpeed_Rpm := rRakeRotSpeed_ST106C;
    END_IF;
    rTMR_RakeSpeed_HoldValue := rVotedRakeSpeed_Rpm;
ELSIF (byTMR_RakeSpeed_HealthMask = 16#03) THEN
    (* Degraded 2oo2: Channels A & B *)
    bTMR_RakeSpeed_Degraded2oo2 := TRUE;
    rVotedRakeSpeed_Rpm := 0.5 * (rRakeRotSpeed_ST106A + rRakeRotSpeed_ST106B);
    IF (rTMR_RakeSpeed_DiffAB > 2.5 * rTMR_RakeSpeed_Tolerance) THEN
        rVotedRakeSpeed_Rpm := rTMR_RakeSpeed_PrevVoted;
    END_IF;
    rTMR_RakeSpeed_HoldValue := rVotedRakeSpeed_Rpm;
ELSIF (byTMR_RakeSpeed_HealthMask = 16#05) THEN
    (* Degraded 2oo2: Channels A & C *)
    bTMR_RakeSpeed_Degraded2oo2 := TRUE;
    rVotedRakeSpeed_Rpm := 0.5 * (rRakeRotSpeed_ST106A + rRakeRotSpeed_ST106C);
    IF (rTMR_RakeSpeed_DiffCA > 2.5 * rTMR_RakeSpeed_Tolerance) THEN
        rVotedRakeSpeed_Rpm := rTMR_RakeSpeed_PrevVoted;
    END_IF;
    rTMR_RakeSpeed_HoldValue := rVotedRakeSpeed_Rpm;
ELSIF (byTMR_RakeSpeed_HealthMask = 16#06) THEN
    (* Degraded 2oo2: Channels B & C *)
    bTMR_RakeSpeed_Degraded2oo2 := TRUE;
    rVotedRakeSpeed_Rpm := 0.5 * (rRakeRotSpeed_ST106B + rRakeRotSpeed_ST106C);
    IF (rTMR_RakeSpeed_DiffBC > 2.5 * rTMR_RakeSpeed_Tolerance) THEN
        rVotedRakeSpeed_Rpm := rTMR_RakeSpeed_PrevVoted;
    END_IF;
    rTMR_RakeSpeed_HoldValue := rVotedRakeSpeed_Rpm;
ELSIF (byTMR_RakeSpeed_HealthMask = 16#01) THEN
    (* Degraded 1oo1: Channel A only *)
    bTMR_RakeSpeed_Degraded1oo1 := TRUE;
    rVotedRakeSpeed_Rpm := rRakeRotSpeed_ST106A;
    rTMR_RakeSpeed_HoldValue := rVotedRakeSpeed_Rpm;
ELSIF (byTMR_RakeSpeed_HealthMask = 16#02) THEN
    (* Degraded 1oo1: Channel B only *)
    bTMR_RakeSpeed_Degraded1oo1 := TRUE;
    rVotedRakeSpeed_Rpm := rRakeRotSpeed_ST106B;
    rTMR_RakeSpeed_HoldValue := rVotedRakeSpeed_Rpm;
ELSIF (byTMR_RakeSpeed_HealthMask = 16#04) THEN
    (* Degraded 1oo1: Channel C only *)
    bTMR_RakeSpeed_Degraded1oo1 := TRUE;
    rVotedRakeSpeed_Rpm := rRakeRotSpeed_ST106C;
    rTMR_RakeSpeed_HoldValue := rVotedRakeSpeed_Rpm;
ELSE
    (* Triple Channel Loss 0oo3: Fail-Safe Last-Good or Nominal Default *)
    bTMR_RakeSpeed_TripleFail := TRUE;
    IF bFirstScanInitDone THEN
        rVotedRakeSpeed_Rpm := rTMR_RakeSpeed_HoldValue;
    ELSE
        rVotedRakeSpeed_Rpm := 0.0;
    END_IF;
END_IF;

(* Bumpless rate-of-change conditioning across degradation transitions *)
IF bFirstScanInitDone THEN
    IF (rVotedRakeSpeed_Rpm - rTMR_RakeSpeed_PrevVoted) > (rTMR_RakeSpeed_MaxSlewRate * rDtSec) THEN
        rVotedRakeSpeed_Rpm := rTMR_RakeSpeed_PrevVoted + (rTMR_RakeSpeed_MaxSlewRate * rDtSec);
    ELSIF (rTMR_RakeSpeed_PrevVoted - rVotedRakeSpeed_Rpm) > (rTMR_RakeSpeed_MaxSlewRate * rDtSec) THEN
        rVotedRakeSpeed_Rpm := rTMR_RakeSpeed_PrevVoted - (rTMR_RakeSpeed_MaxSlewRate * rDtSec);
    END_IF;
END_IF;
rTMR_RakeSpeed_PrevVoted := rVotedRakeSpeed_Rpm;

(* Radial False-Bottom Zone dP Cross-Validation & Channeling Dispersion Index *)
rZoneMeanDiffPress := 0.25 * (rDiffPressZone1_Mbar + rDiffPressZone2_Mbar + rDiffPressZone3_Mbar + rDiffPressZone4_Mbar);
rChannelingIndex := MAX(ABS(rDiffPressZone1_Mbar - rZoneMeanDiffPress), ABS(rDiffPressZone2_Mbar - rZoneMeanDiffPress));
rChannelingIndex := MAX(rChannelingIndex, ABS(rDiffPressZone3_Mbar - rZoneMeanDiffPress));
rChannelingIndex := MAX(rChannelingIndex, ABS(rDiffPressZone4_Mbar - rZoneMeanDiffPress));
IF bTMR_DiffPress_TripleFail THEN
    (* Fallback to radial zone manifold mean if all 3 primary PDT-LT101 sensors fail *)
    rVotedDiffPress_Mbar := MAX(0.0, rZoneMeanDiffPress);
END_IF;

(* ==================================================================================================================== *)
(* PHASE 2: FIRST-PRINCIPLES CYBER-PHYSICAL STATE-SPACE ESTIMATION (8x8 DISCRETE LUENBERGER & KOZENY-CARMAN OBSERVER) *)
(* ==================================================================================================================== *)
(* Cold-Start Initialization of 8x8 Discrete State-Space Matrices A, B, C, D, Luenberger Gain L, & MPC Weights Q, R, P *)
IF NOT bFirstScanInitDone THEN
    (* Discrete State Matrix A [8x8] *)
    rMatA_1_1 := 0.982000;
    rMatA_1_2 := -0.014500;
    rMatA_1_3 := -0.003200;
    rMatA_1_4 := 0.042000;
    rMatA_1_5 := 0.000000;
    rMatA_1_6 := 0.000000;
    rMatA_1_7 := -0.004000;
    rMatA_1_8 := 0.008500;
    rMatA_2_1 := -0.008500;
    rMatA_2_2 := 0.996000;
    rMatA_2_3 := -0.006500;
    rMatA_2_4 := -0.002500;
    rMatA_2_5 := 0.000000;
    rMatA_2_6 := 0.000000;
    rMatA_2_7 := 0.001500;
    rMatA_2_8 := -0.001000;
    rMatA_3_1 := 0.000000;
    rMatA_3_2 := 0.000000;
    rMatA_3_3 := 1.000000;
    rMatA_3_4 := 0.000000;
    rMatA_3_5 := 0.000000;
    rMatA_3_6 := 0.000000;
    rMatA_3_7 := 0.000000;
    rMatA_3_8 := 0.000000;
    rMatA_4_1 := -0.031000;
    rMatA_4_2 := 0.028000;
    rMatA_4_3 := 0.000000;
    rMatA_4_4 := 0.945000;
    rMatA_4_5 := 0.000000;
    rMatA_4_6 := 0.000000;
    rMatA_4_7 := 0.005000;
    rMatA_4_8 := -0.006000;
    rMatA_5_1 := 0.004500;
    rMatA_5_2 := -0.003000;
    rMatA_5_3 := -0.012000;
    rMatA_5_4 := 0.008000;
    rMatA_5_5 := 0.968000;
    rMatA_5_6 := 0.000000;
    rMatA_5_7 := 0.000000;
    rMatA_5_8 := 0.002000;
    rMatA_6_1 := 0.000000;
    rMatA_6_2 := 0.000000;
    rMatA_6_3 := 0.000000;
    rMatA_6_4 := 0.000000;
    rMatA_6_5 := 0.000000;
    rMatA_6_6 := 0.975000;
    rMatA_6_7 := 0.001000;
    rMatA_6_8 := 0.000000;
    rMatA_7_1 := 0.000000;
    rMatA_7_2 := 0.000000;
    rMatA_7_3 := 0.000000;
    rMatA_7_4 := -0.001200;
    rMatA_7_5 := 0.000000;
    rMatA_7_6 := 0.018500;
    rMatA_7_7 := 0.981000;
    rMatA_7_8 := 0.000000;
    rMatA_8_1 := 0.000000;
    rMatA_8_2 := 0.001000;
    rMatA_8_3 := 0.000500;
    rMatA_8_4 := -0.004500;
    rMatA_8_5 := 0.000000;
    rMatA_8_6 := 0.000800;
    rMatA_8_7 := 0.000400;
    rMatA_8_8 := 0.994000;
    (* Discrete Input Matrix B [8x8] *)
    rMatB_1_1 := 0.085000;
    rMatB_1_2 := -0.062000;
    rMatB_1_3 := 0.012000;
    rMatB_1_4 := -0.180000;
    rMatB_1_5 := 0.000000;
    rMatB_1_6 := -0.015000;
    rMatB_1_7 := 0.000000;
    rMatB_1_8 := 0.000000;
    rMatB_2_1 := 0.000000;
    rMatB_2_2 := 0.000000;
    rMatB_2_3 := -0.045000;
    rMatB_2_4 := 0.320000;
    rMatB_2_5 := 0.000000;
    rMatB_2_6 := 0.004000;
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
    rMatB_4_1 := 0.340000;
    rMatB_4_2 := 0.210000;
    rMatB_4_3 := 0.000000;
    rMatB_4_4 := 0.015000;
    rMatB_4_5 := -0.020000;
    rMatB_4_6 := 0.045000;
    rMatB_4_7 := 0.000000;
    rMatB_4_8 := 0.000000;
    rMatB_5_1 := 0.018000;
    rMatB_5_2 := 0.012000;
    rMatB_5_3 := -0.085000;
    rMatB_5_4 := 0.420000;
    rMatB_5_5 := -0.110000;
    rMatB_5_6 := 0.008000;
    rMatB_5_7 := 0.000000;
    rMatB_5_8 := 0.000000;
    rMatB_6_1 := 0.000000;
    rMatB_6_2 := 0.000000;
    rMatB_6_3 := 0.000000;
    rMatB_6_4 := 0.000000;
    rMatB_6_5 := 0.000000;
    rMatB_6_6 := -0.006000;
    rMatB_6_7 := 0.145000;
    rMatB_6_8 := -0.115000;
    rMatB_7_1 := 0.000000;
    rMatB_7_2 := 0.000000;
    rMatB_7_3 := 0.000000;
    rMatB_7_4 := 0.002000;
    rMatB_7_5 := 0.000000;
    rMatB_7_6 := 0.011000;
    rMatB_7_7 := 0.004000;
    rMatB_7_8 := -0.002000;
    rMatB_8_1 := -0.008000;
    rMatB_8_2 := -0.004000;
    rMatB_8_3 := 0.002000;
    rMatB_8_4 := 0.035000;
    rMatB_8_5 := 0.000000;
    rMatB_8_6 := -0.018000;
    rMatB_8_7 := 0.001000;
    rMatB_8_8 := 0.000000;
    (* Output Observation Matrix C [8x8] *)
    rMatC_1_1 := 1.000000;
    rMatC_1_2 := 0.000000;
    rMatC_1_3 := 0.000000;
    rMatC_1_4 := 0.012000;
    rMatC_1_5 := 0.000000;
    rMatC_1_6 := 0.000000;
    rMatC_1_7 := 0.000000;
    rMatC_1_8 := 0.000000;
    rMatC_2_1 := 0.000000;
    rMatC_2_2 := 1.000000;
    rMatC_2_3 := 0.000000;
    rMatC_2_4 := 0.000000;
    rMatC_2_5 := 0.000000;
    rMatC_2_6 := 0.000000;
    rMatC_2_7 := 0.000000;
    rMatC_2_8 := 0.000000;
    rMatC_3_1 := 0.000000;
    rMatC_3_2 := 0.000000;
    rMatC_3_3 := 1.000000;
    rMatC_3_4 := 0.000000;
    rMatC_3_5 := 0.000000;
    rMatC_3_6 := 0.000000;
    rMatC_3_7 := 0.000000;
    rMatC_3_8 := 0.000000;
    rMatC_4_1 := -0.008000;
    rMatC_4_2 := 0.000000;
    rMatC_4_3 := 0.000000;
    rMatC_4_4 := 1.000000;
    rMatC_4_5 := 0.000000;
    rMatC_4_6 := 0.000000;
    rMatC_4_7 := 0.000000;
    rMatC_4_8 := 0.000000;
    rMatC_5_1 := 0.000000;
    rMatC_5_2 := 0.000000;
    rMatC_5_3 := -0.002500;
    rMatC_5_4 := 0.000000;
    rMatC_5_5 := 1.000000;
    rMatC_5_6 := 0.000000;
    rMatC_5_7 := 0.000000;
    rMatC_5_8 := 0.000000;
    rMatC_6_1 := 0.000000;
    rMatC_6_2 := 0.000000;
    rMatC_6_3 := 0.000000;
    rMatC_6_4 := 0.000000;
    rMatC_6_5 := 0.000000;
    rMatC_6_6 := 1.000000;
    rMatC_6_7 := 0.000000;
    rMatC_6_8 := 0.000000;
    rMatC_7_1 := 0.000000;
    rMatC_7_2 := 0.000000;
    rMatC_7_3 := 0.000000;
    rMatC_7_4 := 0.000000;
    rMatC_7_5 := 0.000000;
    rMatC_7_6 := 0.000000;
    rMatC_7_7 := 1.000000;
    rMatC_7_8 := 0.000000;
    rMatC_8_1 := 0.000000;
    rMatC_8_2 := 0.000000;
    rMatC_8_3 := 0.000000;
    rMatC_8_4 := 0.000000;
    rMatC_8_5 := 0.000000;
    rMatC_8_6 := 0.000000;
    rMatC_8_7 := 0.000000;
    rMatC_8_8 := 1.000000;
    (* Direct Feedthrough Matrix D [8x8] *)
    rMatD_1_1 := 0.000000;
    rMatD_1_2 := 0.000000;
    rMatD_1_3 := 0.000000;
    rMatD_1_4 := 0.000000;
    rMatD_1_5 := 0.000000;
    rMatD_1_6 := 0.000000;
    rMatD_1_7 := 0.000000;
    rMatD_1_8 := 0.000000;
    rMatD_2_1 := 0.000000;
    rMatD_2_2 := 0.000000;
    rMatD_2_3 := 0.000000;
    rMatD_2_4 := 0.000000;
    rMatD_2_5 := 0.000000;
    rMatD_2_6 := 0.000000;
    rMatD_2_7 := 0.000000;
    rMatD_2_8 := 0.000000;
    rMatD_3_1 := 0.000000;
    rMatD_3_2 := 0.000000;
    rMatD_3_3 := 0.000000;
    rMatD_3_4 := 0.000000;
    rMatD_3_5 := 0.000000;
    rMatD_3_6 := 0.000000;
    rMatD_3_7 := 0.000000;
    rMatD_3_8 := 0.000000;
    rMatD_4_1 := 0.050000;
    rMatD_4_2 := 0.035000;
    rMatD_4_3 := 0.000000;
    rMatD_4_4 := 0.000000;
    rMatD_4_5 := 0.000000;
    rMatD_4_6 := 0.000000;
    rMatD_4_7 := 0.000000;
    rMatD_4_8 := 0.000000;
    rMatD_5_1 := 0.000000;
    rMatD_5_2 := 0.000000;
    rMatD_5_3 := 0.000000;
    rMatD_5_4 := 0.000000;
    rMatD_5_5 := 0.000000;
    rMatD_5_6 := 0.000000;
    rMatD_5_7 := 0.000000;
    rMatD_5_8 := 0.000000;
    rMatD_6_1 := 0.000000;
    rMatD_6_2 := 0.000000;
    rMatD_6_3 := 0.000000;
    rMatD_6_4 := 0.000000;
    rMatD_6_5 := 0.000000;
    rMatD_6_6 := 0.000000;
    rMatD_6_7 := 0.012000;
    rMatD_6_8 := -0.010000;
    rMatD_7_1 := 0.000000;
    rMatD_7_2 := 0.000000;
    rMatD_7_3 := 0.000000;
    rMatD_7_4 := 0.000000;
    rMatD_7_5 := 0.000000;
    rMatD_7_6 := 0.000000;
    rMatD_7_7 := 0.000000;
    rMatD_7_8 := 0.000000;
    rMatD_8_1 := 0.000000;
    rMatD_8_2 := 0.000000;
    rMatD_8_3 := 0.000000;
    rMatD_8_4 := 0.000000;
    rMatD_8_5 := 0.000000;
    rMatD_8_6 := 0.000000;
    rMatD_8_7 := 0.000000;
    rMatD_8_8 := 0.000000;
    (* Luenberger Observer Gain Matrix L [8x8] *)
    rMatL_1_1 := 0.280000;
    rMatL_1_2 := 0.000000;
    rMatL_1_3 := 0.000000;
    rMatL_1_4 := 0.000000;
    rMatL_1_5 := 0.000000;
    rMatL_1_6 := 0.000000;
    rMatL_1_7 := 0.000000;
    rMatL_1_8 := 0.000000;
    rMatL_2_1 := -0.045000;
    rMatL_2_2 := 0.120000;
    rMatL_2_3 := 0.000000;
    rMatL_2_4 := 0.025000;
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
    rMatL_4_1 := 0.000000;
    rMatL_4_2 := 0.000000;
    rMatL_4_3 := 0.000000;
    rMatL_4_4 := 0.320000;
    rMatL_4_5 := 0.000000;
    rMatL_4_6 := 0.000000;
    rMatL_4_7 := 0.000000;
    rMatL_4_8 := 0.000000;
    rMatL_5_1 := 0.000000;
    rMatL_5_2 := 0.000000;
    rMatL_5_3 := 0.000000;
    rMatL_5_4 := 0.000000;
    rMatL_5_5 := 0.260000;
    rMatL_5_6 := 0.000000;
    rMatL_5_7 := 0.000000;
    rMatL_5_8 := 0.000000;
    rMatL_6_1 := 0.000000;
    rMatL_6_2 := 0.000000;
    rMatL_6_3 := 0.000000;
    rMatL_6_4 := 0.000000;
    rMatL_6_5 := 0.000000;
    rMatL_6_6 := 0.300000;
    rMatL_6_7 := 0.000000;
    rMatL_6_8 := 0.000000;
    rMatL_7_1 := 0.000000;
    rMatL_7_2 := 0.000000;
    rMatL_7_3 := 0.000000;
    rMatL_7_4 := 0.000000;
    rMatL_7_5 := 0.000000;
    rMatL_7_6 := 0.035000;
    rMatL_7_7 := 0.180000;
    rMatL_7_8 := 0.000000;
    rMatL_8_1 := 0.000000;
    rMatL_8_2 := 0.000000;
    rMatL_8_3 := 0.000000;
    rMatL_8_4 := 0.000000;
    rMatL_8_5 := 0.000000;
    rMatL_8_6 := 0.000000;
    rMatL_8_7 := 0.000000;
    rMatL_8_8 := 0.220000;

    (* MPC Quadratic Cost Diagonal Weights Q, R, P *)
    rMPC_Q_1 := 3.5000;
    rMPC_R_1 := 0.1500;
    rMPC_P_1 := 7.0000;
    rMPC_Q_2 := 1.8000;
    rMPC_R_2 := 0.1200;
    rMPC_P_2 := 3.6000;
    rMPC_Q_3 := 0.8500;
    rMPC_R_3 := 0.4500;
    rMPC_P_3 := 1.7000;
    rMPC_Q_4 := 2.4000;
    rMPC_R_4 := 0.6500;
    rMPC_P_4 := 4.8000;
    rMPC_Q_5 := 4.2000;
    rMPC_R_5 := 0.3000;
    rMPC_P_5 := 8.4000;
    rMPC_Q_6 := 8.5000;
    rMPC_R_6 := 0.1800;
    rMPC_P_6 := 17.0000;
    rMPC_Q_7 := 0.6000;
    rMPC_R_7 := 0.2500;
    rMPC_P_7 := 1.2000;
    rMPC_Q_8 := 1.2000;
    rMPC_R_8 := 0.2500;
    rMPC_P_8 := 2.4000;

    (* Initial State Vector Seeding from Sensors *)
    rStateX_1 := rVotedDiffPress_Mbar;
    rStateX_2 := 185.0; (* Initial uncompacted malt bed permeability [mD] *)
    rStateX_3 := rVotedRakeHeight_Mm;
    rStateX_4 := rVotedRunoffFlow_HLH;
    rStateX_5 := rVotedTurbidity_EBC;
    rStateX_6 := rVotedSpargeTemp_DegC;
    rStateX_7 := rTempMashBed_DegC;
    rStateX_8 := rWortExtractOnlinePlato;
    rTheoreticalExtract_Kg := rRecipeGristMassKg * 0.785; (* Laboratory fine-grind extract ~78.5% *)
    iPackMLState := 1; (* Start cleanly in PackML STOPPED *)
    iLauterSubPhase := 0;
END_IF;

(* Step 1: First-Principles Wort Rheology & Darcy-Kozeny-Carman Bed Resistance Calculation *)
(* Wort dynamic viscosity mu(T_bed, Plato) in [mPa*s] using exponential Arrhenius-Plato fit *)
rWortDynViscosity_mPas := 0.245 * EXP(185.0 / MAX(20.0, rStateX_7 + 65.0)) * (1.0 + 0.0285 * MAX(0.0, rStateX_8));
(* Kozeny-Carman grain bed permeability estimate based on instantaneous dP and runoff velocity *)
IF (rVotedRunoffFlow_HLH > 20.0) AND (rVotedDiffPress_Mbar > 3.0) THEN
    rBedHydraulicRes := rVotedDiffPress_Mbar / rVotedRunoffFlow_HLH;
    (* K_perm [mD] inversely proportional to apparent Darcy resistance scaled by viscosity and bed depth *)
    rEstBedPermeability_mD := (rWortDynViscosity_mPas * MAX(120.0, rRecipeNominalBedHeightMm) * 0.85) / MAX(0.015, rBedHydraulicRes);
ELSE
    rEstBedPermeability_mD := MAX(25.0, rStateX_2);
END_IF;
rEstBedPermeability_mD := MIN(450.0, MAX(15.0, rEstBedPermeability_mD));
(* Normalized compaction index [0..1]: 0=fluffy newly transferred bed, 1=severely compacted pancake *)
rEstBedCompactionIndex := 1.0 - ((rEstBedPermeability_mD - 15.0) / 435.0);
rEstBedCompactionIndex := MIN(1.0, MAX(0.0, rEstBedCompactionIndex));

(* Step 2: Assemble Plant Measurement Vector y_meas[1..8] *)
rMeasY_1 := rVotedDiffPress_Mbar; (* False bottom differential pressure [mbar] *)
rMeasY_2 := rEstBedPermeability_mD; (* Darcy-derived permeability pseudo-measurement [mD] *)
rMeasY_3 := rVotedRakeHeight_Mm; (* Hydraulic rake lifting cylinder position [mm] *)
rMeasY_4 := rVotedRunoffFlow_HLH; (* Wort run-off volumetric flow [hL/h] *)
rMeasY_5 := rVotedTurbidity_EBC; (* Inline optical turbidity [EBC] *)
rMeasY_6 := rVotedSpargeTemp_DegC; (* Sparging water temperature [deg C] *)
rMeasY_7 := rTempMashBed_DegC; (* Grain bed core temperature [deg C] *)
rMeasY_8 := rWortExtractOnlinePlato; (* Inline Coriolis extract [deg Plato] *)

(* Step 3: Explicit Unrolled 8x8 Output Observation y_hat = C * x_hat + D * u *)
rPredY_1 := (rMatC_1_1 * rStateX_1) + (rMatC_1_2 * rStateX_2) + (rMatC_1_3 * rStateX_3) + (rMatC_1_4 * rStateX_4) + (rMatC_1_5 * rStateX_5) + (rMatC_1_6 * rStateX_6) + (rMatC_1_7 * rStateX_7) + (rMatC_1_8 * rStateX_8) + (rMatD_1_1 * rInputU_1) + (rMatD_1_2 * rInputU_2) + (rMatD_1_3 * rInputU_3) + (rMatD_1_4 * rInputU_4) + (rMatD_1_5 * rInputU_5) + (rMatD_1_6 * rInputU_6) + (rMatD_1_7 * rInputU_7) + (rMatD_1_8 * rInputU_8);
rPredY_2 := (rMatC_2_1 * rStateX_1) + (rMatC_2_2 * rStateX_2) + (rMatC_2_3 * rStateX_3) + (rMatC_2_4 * rStateX_4) + (rMatC_2_5 * rStateX_5) + (rMatC_2_6 * rStateX_6) + (rMatC_2_7 * rStateX_7) + (rMatC_2_8 * rStateX_8) + (rMatD_2_1 * rInputU_1) + (rMatD_2_2 * rInputU_2) + (rMatD_2_3 * rInputU_3) + (rMatD_2_4 * rInputU_4) + (rMatD_2_5 * rInputU_5) + (rMatD_2_6 * rInputU_6) + (rMatD_2_7 * rInputU_7) + (rMatD_2_8 * rInputU_8);
rPredY_3 := (rMatC_3_1 * rStateX_1) + (rMatC_3_2 * rStateX_2) + (rMatC_3_3 * rStateX_3) + (rMatC_3_4 * rStateX_4) + (rMatC_3_5 * rStateX_5) + (rMatC_3_6 * rStateX_6) + (rMatC_3_7 * rStateX_7) + (rMatC_3_8 * rStateX_8) + (rMatD_3_1 * rInputU_1) + (rMatD_3_2 * rInputU_2) + (rMatD_3_3 * rInputU_3) + (rMatD_3_4 * rInputU_4) + (rMatD_3_5 * rInputU_5) + (rMatD_3_6 * rInputU_6) + (rMatD_3_7 * rInputU_7) + (rMatD_3_8 * rInputU_8);
rPredY_4 := (rMatC_4_1 * rStateX_1) + (rMatC_4_2 * rStateX_2) + (rMatC_4_3 * rStateX_3) + (rMatC_4_4 * rStateX_4) + (rMatC_4_5 * rStateX_5) + (rMatC_4_6 * rStateX_6) + (rMatC_4_7 * rStateX_7) + (rMatC_4_8 * rStateX_8) + (rMatD_4_1 * rInputU_1) + (rMatD_4_2 * rInputU_2) + (rMatD_4_3 * rInputU_3) + (rMatD_4_4 * rInputU_4) + (rMatD_4_5 * rInputU_5) + (rMatD_4_6 * rInputU_6) + (rMatD_4_7 * rInputU_7) + (rMatD_4_8 * rInputU_8);
rPredY_5 := (rMatC_5_1 * rStateX_1) + (rMatC_5_2 * rStateX_2) + (rMatC_5_3 * rStateX_3) + (rMatC_5_4 * rStateX_4) + (rMatC_5_5 * rStateX_5) + (rMatC_5_6 * rStateX_6) + (rMatC_5_7 * rStateX_7) + (rMatC_5_8 * rStateX_8) + (rMatD_5_1 * rInputU_1) + (rMatD_5_2 * rInputU_2) + (rMatD_5_3 * rInputU_3) + (rMatD_5_4 * rInputU_4) + (rMatD_5_5 * rInputU_5) + (rMatD_5_6 * rInputU_6) + (rMatD_5_7 * rInputU_7) + (rMatD_5_8 * rInputU_8);
rPredY_6 := (rMatC_6_1 * rStateX_1) + (rMatC_6_2 * rStateX_2) + (rMatC_6_3 * rStateX_3) + (rMatC_6_4 * rStateX_4) + (rMatC_6_5 * rStateX_5) + (rMatC_6_6 * rStateX_6) + (rMatC_6_7 * rStateX_7) + (rMatC_6_8 * rStateX_8) + (rMatD_6_1 * rInputU_1) + (rMatD_6_2 * rInputU_2) + (rMatD_6_3 * rInputU_3) + (rMatD_6_4 * rInputU_4) + (rMatD_6_5 * rInputU_5) + (rMatD_6_6 * rInputU_6) + (rMatD_6_7 * rInputU_7) + (rMatD_6_8 * rInputU_8);
rPredY_7 := (rMatC_7_1 * rStateX_1) + (rMatC_7_2 * rStateX_2) + (rMatC_7_3 * rStateX_3) + (rMatC_7_4 * rStateX_4) + (rMatC_7_5 * rStateX_5) + (rMatC_7_6 * rStateX_6) + (rMatC_7_7 * rStateX_7) + (rMatC_7_8 * rStateX_8) + (rMatD_7_1 * rInputU_1) + (rMatD_7_2 * rInputU_2) + (rMatD_7_3 * rInputU_3) + (rMatD_7_4 * rInputU_4) + (rMatD_7_5 * rInputU_5) + (rMatD_7_6 * rInputU_6) + (rMatD_7_7 * rInputU_7) + (rMatD_7_8 * rInputU_8);
rPredY_8 := (rMatC_8_1 * rStateX_1) + (rMatC_8_2 * rStateX_2) + (rMatC_8_3 * rStateX_3) + (rMatC_8_4 * rStateX_4) + (rMatC_8_5 * rStateX_5) + (rMatC_8_6 * rStateX_6) + (rMatC_8_7 * rStateX_7) + (rMatC_8_8 * rStateX_8) + (rMatD_8_1 * rInputU_1) + (rMatD_8_2 * rInputU_2) + (rMatD_8_3 * rInputU_3) + (rMatD_8_4 * rInputU_4) + (rMatD_8_5 * rInputU_5) + (rMatD_8_6 * rInputU_6) + (rMatD_8_7 * rInputU_7) + (rMatD_8_8 * rInputU_8);

(* Step 4: Observer Innovation Vector e[1..8] = y_meas - y_hat *)
rInnovE_1 := rMeasY_1 - rPredY_1;
rInnovE_2 := rMeasY_2 - rPredY_2;
rInnovE_3 := rMeasY_3 - rPredY_3;
rInnovE_4 := rMeasY_4 - rPredY_4;
rInnovE_5 := rMeasY_5 - rPredY_5;
rInnovE_6 := rMeasY_6 - rPredY_6;
rInnovE_7 := rMeasY_7 - rPredY_7;
rInnovE_8 := rMeasY_8 - rPredY_8;

(* Step 5: Explicit Unrolled 8x8 Discrete State Propagation x_next = A * x + B * u + L * e *)
rStateX_Next_1 := ((rMatA_1_1 * rStateX_1) + (rMatA_1_2 * rStateX_2) + (rMatA_1_3 * rStateX_3) + (rMatA_1_4 * rStateX_4) + (rMatA_1_5 * rStateX_5) + (rMatA_1_6 * rStateX_6) + (rMatA_1_7 * rStateX_7) + (rMatA_1_8 * rStateX_8)) + ((rMatB_1_1 * rInputU_1) + (rMatB_1_2 * rInputU_2) + (rMatB_1_3 * rInputU_3) + (rMatB_1_4 * rInputU_4) + (rMatB_1_5 * rInputU_5) + (rMatB_1_6 * rInputU_6) + (rMatB_1_7 * rInputU_7) + (rMatB_1_8 * rInputU_8)) + ((rMatL_1_1 * rInnovE_1) + (rMatL_1_2 * rInnovE_2) + (rMatL_1_3 * rInnovE_3) + (rMatL_1_4 * rInnovE_4) + (rMatL_1_5 * rInnovE_5) + (rMatL_1_6 * rInnovE_6) + (rMatL_1_7 * rInnovE_7) + (rMatL_1_8 * rInnovE_8));
rStateX_Next_2 := ((rMatA_2_1 * rStateX_1) + (rMatA_2_2 * rStateX_2) + (rMatA_2_3 * rStateX_3) + (rMatA_2_4 * rStateX_4) + (rMatA_2_5 * rStateX_5) + (rMatA_2_6 * rStateX_6) + (rMatA_2_7 * rStateX_7) + (rMatA_2_8 * rStateX_8)) + ((rMatB_2_1 * rInputU_1) + (rMatB_2_2 * rInputU_2) + (rMatB_2_3 * rInputU_3) + (rMatB_2_4 * rInputU_4) + (rMatB_2_5 * rInputU_5) + (rMatB_2_6 * rInputU_6) + (rMatB_2_7 * rInputU_7) + (rMatB_2_8 * rInputU_8)) + ((rMatL_2_1 * rInnovE_1) + (rMatL_2_2 * rInnovE_2) + (rMatL_2_3 * rInnovE_3) + (rMatL_2_4 * rInnovE_4) + (rMatL_2_5 * rInnovE_5) + (rMatL_2_6 * rInnovE_6) + (rMatL_2_7 * rInnovE_7) + (rMatL_2_8 * rInnovE_8));
rStateX_Next_3 := ((rMatA_3_1 * rStateX_1) + (rMatA_3_2 * rStateX_2) + (rMatA_3_3 * rStateX_3) + (rMatA_3_4 * rStateX_4) + (rMatA_3_5 * rStateX_5) + (rMatA_3_6 * rStateX_6) + (rMatA_3_7 * rStateX_7) + (rMatA_3_8 * rStateX_8)) + ((rMatB_3_1 * rInputU_1) + (rMatB_3_2 * rInputU_2) + (rMatB_3_3 * rInputU_3) + (rMatB_3_4 * rInputU_4) + (rMatB_3_5 * rInputU_5) + (rMatB_3_6 * rInputU_6) + (rMatB_3_7 * rInputU_7) + (rMatB_3_8 * rInputU_8)) + ((rMatL_3_1 * rInnovE_1) + (rMatL_3_2 * rInnovE_2) + (rMatL_3_3 * rInnovE_3) + (rMatL_3_4 * rInnovE_4) + (rMatL_3_5 * rInnovE_5) + (rMatL_3_6 * rInnovE_6) + (rMatL_3_7 * rInnovE_7) + (rMatL_3_8 * rInnovE_8));
rStateX_Next_4 := ((rMatA_4_1 * rStateX_1) + (rMatA_4_2 * rStateX_2) + (rMatA_4_3 * rStateX_3) + (rMatA_4_4 * rStateX_4) + (rMatA_4_5 * rStateX_5) + (rMatA_4_6 * rStateX_6) + (rMatA_4_7 * rStateX_7) + (rMatA_4_8 * rStateX_8)) + ((rMatB_4_1 * rInputU_1) + (rMatB_4_2 * rInputU_2) + (rMatB_4_3 * rInputU_3) + (rMatB_4_4 * rInputU_4) + (rMatB_4_5 * rInputU_5) + (rMatB_4_6 * rInputU_6) + (rMatB_4_7 * rInputU_7) + (rMatB_4_8 * rInputU_8)) + ((rMatL_4_1 * rInnovE_1) + (rMatL_4_2 * rInnovE_2) + (rMatL_4_3 * rInnovE_3) + (rMatL_4_4 * rInnovE_4) + (rMatL_4_5 * rInnovE_5) + (rMatL_4_6 * rInnovE_6) + (rMatL_4_7 * rInnovE_7) + (rMatL_4_8 * rInnovE_8));
rStateX_Next_5 := ((rMatA_5_1 * rStateX_1) + (rMatA_5_2 * rStateX_2) + (rMatA_5_3 * rStateX_3) + (rMatA_5_4 * rStateX_4) + (rMatA_5_5 * rStateX_5) + (rMatA_5_6 * rStateX_6) + (rMatA_5_7 * rStateX_7) + (rMatA_5_8 * rStateX_8)) + ((rMatB_5_1 * rInputU_1) + (rMatB_5_2 * rInputU_2) + (rMatB_5_3 * rInputU_3) + (rMatB_5_4 * rInputU_4) + (rMatB_5_5 * rInputU_5) + (rMatB_5_6 * rInputU_6) + (rMatB_5_7 * rInputU_7) + (rMatB_5_8 * rInputU_8)) + ((rMatL_5_1 * rInnovE_1) + (rMatL_5_2 * rInnovE_2) + (rMatL_5_3 * rInnovE_3) + (rMatL_5_4 * rInnovE_4) + (rMatL_5_5 * rInnovE_5) + (rMatL_5_6 * rInnovE_6) + (rMatL_5_7 * rInnovE_7) + (rMatL_5_8 * rInnovE_8));
rStateX_Next_6 := ((rMatA_6_1 * rStateX_1) + (rMatA_6_2 * rStateX_2) + (rMatA_6_3 * rStateX_3) + (rMatA_6_4 * rStateX_4) + (rMatA_6_5 * rStateX_5) + (rMatA_6_6 * rStateX_6) + (rMatA_6_7 * rStateX_7) + (rMatA_6_8 * rStateX_8)) + ((rMatB_6_1 * rInputU_1) + (rMatB_6_2 * rInputU_2) + (rMatB_6_3 * rInputU_3) + (rMatB_6_4 * rInputU_4) + (rMatB_6_5 * rInputU_5) + (rMatB_6_6 * rInputU_6) + (rMatB_6_7 * rInputU_7) + (rMatB_6_8 * rInputU_8)) + ((rMatL_6_1 * rInnovE_1) + (rMatL_6_2 * rInnovE_2) + (rMatL_6_3 * rInnovE_3) + (rMatL_6_4 * rInnovE_4) + (rMatL_6_5 * rInnovE_5) + (rMatL_6_6 * rInnovE_6) + (rMatL_6_7 * rInnovE_7) + (rMatL_6_8 * rInnovE_8));
rStateX_Next_7 := ((rMatA_7_1 * rStateX_1) + (rMatA_7_2 * rStateX_2) + (rMatA_7_3 * rStateX_3) + (rMatA_7_4 * rStateX_4) + (rMatA_7_5 * rStateX_5) + (rMatA_7_6 * rStateX_6) + (rMatA_7_7 * rStateX_7) + (rMatA_7_8 * rStateX_8)) + ((rMatB_7_1 * rInputU_1) + (rMatB_7_2 * rInputU_2) + (rMatB_7_3 * rInputU_3) + (rMatB_7_4 * rInputU_4) + (rMatB_7_5 * rInputU_5) + (rMatB_7_6 * rInputU_6) + (rMatB_7_7 * rInputU_7) + (rMatB_7_8 * rInputU_8)) + ((rMatL_7_1 * rInnovE_1) + (rMatL_7_2 * rInnovE_2) + (rMatL_7_3 * rInnovE_3) + (rMatL_7_4 * rInnovE_4) + (rMatL_7_5 * rInnovE_5) + (rMatL_7_6 * rInnovE_6) + (rMatL_7_7 * rInnovE_7) + (rMatL_7_8 * rInnovE_8));
rStateX_Next_8 := ((rMatA_8_1 * rStateX_1) + (rMatA_8_2 * rStateX_2) + (rMatA_8_3 * rStateX_3) + (rMatA_8_4 * rStateX_4) + (rMatA_8_5 * rStateX_5) + (rMatA_8_6 * rStateX_6) + (rMatA_8_7 * rStateX_7) + (rMatA_8_8 * rStateX_8)) + ((rMatB_8_1 * rInputU_1) + (rMatB_8_2 * rInputU_2) + (rMatB_8_3 * rInputU_3) + (rMatB_8_4 * rInputU_4) + (rMatB_8_5 * rInputU_5) + (rMatB_8_6 * rInputU_6) + (rMatB_8_7 * rInputU_7) + (rMatB_8_8 * rInputU_8)) + ((rMatL_8_1 * rInnovE_1) + (rMatL_8_2 * rInnovE_2) + (rMatL_8_3 * rInnovE_3) + (rMatL_8_4 * rInnovE_4) + (rMatL_8_5 * rInnovE_5) + (rMatL_8_6 * rInnovE_6) + (rMatL_8_7 * rInnovE_7) + (rMatL_8_8 * rInnovE_8));

(* Step 6: Nonlinear Physical State Bounds & Turbidity Slope Estimation *)
rStateX_1 := MIN(350.0, MAX(-10.0, rStateX_Next_1));
rStateX_2 := MIN(450.0, MAX(15.0, rStateX_Next_2));
rStateX_3 := MIN(620.0, MAX(0.0, rStateX_Next_3));
rStateX_4 := MIN(850.0, MAX(0.0, rStateX_Next_4));
rStateX_5 := MIN(250.0, MAX(0.0, rStateX_Next_5));
rStateX_6 := MIN(105.0, MAX(10.0, rStateX_Next_6));
rStateX_7 := MIN(100.0, MAX(10.0, rStateX_Next_7));
rStateX_8 := MIN(30.0, MAX(0.0, rStateX_Next_8));

(* Low-pass filtered optical turbidity derivative d(EBC)/dt for Vorlauf trend prediction *)
rVorlaufClaritySlope := (0.85 * rVorlaufClaritySlope) + (0.15 * ((rVotedTurbidity_EBC - rPrevTurbidityFiltered) / rDtSec));
rPrevTurbidityFiltered := rVotedTurbidity_EBC;

(* ==================================================================================================================== *)
(* PHASE 3: RECEDING-HORIZON MPC OPTIMIZATION WITH UNROLLED PGD & ACTUATOR SLEW LIMITS                                 *)
(* ==================================================================================================================== *)
(* Prediction Horizon: N = 8 stages; 8 States (dP, Kperm, h_rake, Q_runoff, EBC, T_sparge, T_bed, Plato)              *)
(* Control Inputs:     u1=PumpVFD[%], u2=ZoneValves[%], u3=LiftVel[mm/s], u4=RakeRpm[rpm],                            *)
(*                     u5=KettleDivert[0..1], u6=SpargeFlow[%], u7=SpargeSteam[%], u8=SpargeColdTrim[%]               *)
(* ==================================================================================================================== *)

(* Step 1: Regime-Dependent Dynamic Reference Trajectory x_ref[1..8] and u_ref[1..8] *)
IF (iPackMLState = 5) THEN
    (* PackML EXECUTE: Sub-phase specific trajectory targets *)
    IF (iLauterSubPhase = 1) THEN
        (* Sub-Phase 1: Underlet Pre-Heat Fill (76 C water below false bottom) *)
        rStateX_Ref_1 := 15.0; rStateX_Ref_2 := 240.0; rStateX_Ref_3 := 550.0; rStateX_Ref_4 := 0.0;
        rStateX_Ref_5 := 40.0; rStateX_Ref_6 := rRecipeUnderletTempDegC; rStateX_Ref_7 := 74.0; rStateX_Ref_8 := 0.0;
        rInputU_Ref_1 := 0.0; rInputU_Ref_2 := 0.0; rInputU_Ref_3 := 0.0; rInputU_Ref_4 := 0.0;
        rInputU_Ref_5 := 0.0; rInputU_Ref_6 := 0.0; rInputU_Ref_7 := 60.0; rInputU_Ref_8 := 0.0;
    ELSIF (iLauterSubPhase = 2) THEN
        (* Sub-Phase 2: Mash Transfer & Gentle Rotary Bed Leveling *)
        rStateX_Ref_1 := 25.0; rStateX_Ref_2 := 210.0; rStateX_Ref_3 := 320.0; rStateX_Ref_4 := 0.0;
        rStateX_Ref_5 := 85.0; rStateX_Ref_6 := rRecipeSpargeTempSP_DegC; rStateX_Ref_7 := 75.5; rStateX_Ref_8 := rRecipeTargetFirstWortPlato;
        rInputU_Ref_1 := 0.0; rInputU_Ref_2 := 0.0; rInputU_Ref_3 := 0.0; rInputU_Ref_4 := 1.2;
        rInputU_Ref_5 := 0.0; rInputU_Ref_6 := 0.0; rInputU_Ref_7 := 52.0; rInputU_Ref_8 := 5.0;
    ELSIF (iLauterSubPhase = 3) THEN
        (* Sub-Phase 3: Quiescent Mash Settling Rest (Natural Filter Cake Formation) *)
        rStateX_Ref_1 := 20.0; rStateX_Ref_2 := 190.0; rStateX_Ref_3 := 580.0; rStateX_Ref_4 := 0.0;
        rStateX_Ref_5 := 60.0; rStateX_Ref_6 := rRecipeSpargeTempSP_DegC; rStateX_Ref_7 := 75.5; rStateX_Ref_8 := rRecipeTargetFirstWortPlato;
        rInputU_Ref_1 := 0.0; rInputU_Ref_2 := 0.0; rInputU_Ref_3 := 0.0; rInputU_Ref_4 := 0.0;
        rInputU_Ref_5 := 0.0; rInputU_Ref_6 := 0.0; rInputU_Ref_7 := 48.0; rInputU_Ref_8 := 6.0;
    ELSIF (iLauterSubPhase = 4) THEN
        (* Sub-Phase 4: Vorlauf Closed-Loop Turbidity Recirculation *)
        rStateX_Ref_1 := 65.0; rStateX_Ref_2 := 170.0; rStateX_Ref_3 := 560.0; rStateX_Ref_4 := 0.55 * rRecipeTargetRunoffFlowHLH;
        rStateX_Ref_5 := 8.0; rStateX_Ref_6 := rRecipeSpargeTempSP_DegC; rStateX_Ref_7 := 76.0; rStateX_Ref_8 := rRecipeTargetFirstWortPlato;
        rInputU_Ref_1 := 38.0; rInputU_Ref_2 := 65.0; rInputU_Ref_3 := 0.0; rInputU_Ref_4 := 0.0;
        rInputU_Ref_5 := 0.0; rInputU_Ref_6 := 0.0; rInputU_Ref_7 := 50.0; rInputU_Ref_8 := 8.0;
    ELSIF (iLauterSubPhase = 5) THEN
        (* Sub-Phase 5: First Wort High-Gravity Run-Off to Kettle *)
        rStateX_Ref_1 := 88.0; rStateX_Ref_2 := 155.0; rStateX_Ref_3 := 260.0; rStateX_Ref_4 := 0.85 * rRecipeTargetRunoffFlowHLH;
        rStateX_Ref_5 := 6.0; rStateX_Ref_6 := rRecipeSpargeTempSP_DegC; rStateX_Ref_7 := 76.5; rStateX_Ref_8 := rRecipeTargetFirstWortPlato;
        rInputU_Ref_1 := 62.0; rInputU_Ref_2 := 82.0; rInputU_Ref_3 := 0.0; rInputU_Ref_4 := 0.6;
        rInputU_Ref_5 := 1.0; rInputU_Ref_6 := 0.0; rInputU_Ref_7 := 52.0; rInputU_Ref_8 := 8.0;
    ELSIF (iLauterSubPhase = 6) OR (iLauterSubPhase = 7) THEN
        (* Sub-Phases 6 & 7: Active 78 C Sparging & Differential-Pressure Adaptive Raking *)
        rStateX_Ref_1 := 95.0; rStateX_Ref_2 := 135.0; rStateX_Ref_3 := 180.0; rStateX_Ref_4 := rRecipeTargetRunoffFlowHLH;
        rStateX_Ref_5 := 7.0; rStateX_Ref_6 := rRecipeSpargeTempSP_DegC; rStateX_Ref_7 := 77.5; rStateX_Ref_8 := 8.5;
        rInputU_Ref_1 := 74.0; rInputU_Ref_2 := 90.0; rInputU_Ref_3 := 0.0; rInputU_Ref_4 := 1.4;
        rInputU_Ref_5 := 1.0; rInputU_Ref_6 := 75.0; rInputU_Ref_7 := 64.0; rInputU_Ref_8 := 4.0;
    ELSIF (iLauterSubPhase = 8) THEN
        (* Sub-Phase 8: Last Runnings Deep-Cut Extraction (Low Knife Elevation) *)
        rStateX_Ref_1 := 105.0; rStateX_Ref_2 := 115.0; rStateX_Ref_3 := 45.0; rStateX_Ref_4 := 0.90 * rRecipeTargetRunoffFlowHLH;
        rStateX_Ref_5 := 9.0; rStateX_Ref_6 := rRecipeSpargeTempSP_DegC; rStateX_Ref_7 := 78.0; rStateX_Ref_8 := 2.2;
        rInputU_Ref_1 := 68.0; rInputU_Ref_2 := 95.0; rInputU_Ref_3 := 0.0; rInputU_Ref_4 := 2.2;
        rInputU_Ref_5 := 1.0; rInputU_Ref_6 := 55.0; rInputU_Ref_7 := 58.0; rInputU_Ref_8 := 5.0;
    ELSE
        (* Sub-Phase 9/10: Final Bed Drain / Plow Preparation *)
        rStateX_Ref_1 := 45.0; rStateX_Ref_2 := 100.0; rStateX_Ref_3 := 580.0; rStateX_Ref_4 := 150.0;
        rStateX_Ref_5 := 10.0; rStateX_Ref_6 := rRecipeSpargeTempSP_DegC; rStateX_Ref_7 := 76.0; rStateX_Ref_8 := 1.0;
        rInputU_Ref_1 := 28.0; rInputU_Ref_2 := 100.0; rInputU_Ref_3 := 0.0; rInputU_Ref_4 := 0.0;
        rInputU_Ref_5 := 1.0; rInputU_Ref_6 := 0.0; rInputU_Ref_7 := 25.0; rInputU_Ref_8 := 10.0;
    END_IF;
ELSIF (iPackMLState = 9) OR (iPackMLState = 10) OR (iPackMLState = 12) THEN
    (* PackML HOLDING / HELD / SUSPENDING: Maintain warm blanket, protect grain cake *)
    rStateX_Ref_1 := 30.0; rStateX_Ref_2 := 140.0; rStateX_Ref_3 := 550.0; rStateX_Ref_4 := 0.0;
    rStateX_Ref_5 := 10.0; rStateX_Ref_6 := rRecipeSpargeTempSP_DegC; rStateX_Ref_7 := 76.0; rStateX_Ref_8 := rStateX_8;
    rInputU_Ref_1 := 0.0; rInputU_Ref_2 := 10.0; rInputU_Ref_3 := 0.0; rInputU_Ref_4 := 0.0;
    rInputU_Ref_5 := 0.0; rInputU_Ref_6 := 0.0; rInputU_Ref_7 := 35.0; rInputU_Ref_8 := 10.0;
ELSE
    (* Safe Idle / Stopped / Aborted Reference *)
    rStateX_Ref_1 := 0.0; rStateX_Ref_2 := 180.0; rStateX_Ref_3 := 600.0; rStateX_Ref_4 := 0.0;
    rStateX_Ref_5 := 5.0; rStateX_Ref_6 := 75.0; rStateX_Ref_7 := 70.0; rStateX_Ref_8 := 0.0;
    rInputU_Ref_1 := 0.0; rInputU_Ref_2 := 0.0; rInputU_Ref_3 := 0.0; rInputU_Ref_4 := 0.0;
    rInputU_Ref_5 := 0.0; rInputU_Ref_6 := 0.0; rInputU_Ref_7 := 0.0; rInputU_Ref_8 := 0.0;
END_IF;

(* Adaptive Differential-Pressure Feedforward Rake Penetration Target *)
IF (iPackMLState = 5) AND (iLauterSubPhase >= 5) AND (iLauterSubPhase <= 8) THEN
    IF (rVotedDiffPress_Mbar > rRecipeMaxDifferentialPressMbar) THEN
        (* Bed compaction detected: command deep anti-compaction cut and slow pump *)
        rStateX_Ref_3 := MAX(rMinRakeSafetyFloorMm + 8.0, rVotedRakeHeight_Mm - 35.0);
        rStateX_Ref_4 := 0.72 * rRecipeTargetRunoffFlowHLH;
        rInputU_Ref_4 := 2.8; (* Elevated loosening rpm *)
    ELSIF (rVotedDiffPress_Mbar > (0.85 * rRecipeMaxDifferentialPressMbar)) THEN
        rStateX_Ref_3 := MAX(rMinRakeSafetyFloorMm + 25.0, rStateX_Ref_3 - 20.0);
        rInputU_Ref_4 := 1.9;
    END_IF;
END_IF;

(* Step 2: Warm-Start MPC Prediction Horizon Shift *)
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
(* MPC Unrolled Projected Gradient Descent (PGD) Iteration 1 of 2 *)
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
    rMPC_BarrierPenalty := rMPC_BarrierPenalty + 25.0 * (rMPC_X_h1_1 - rRecipeMaxDifferentialPressMbar) * (rMPC_X_h1_1 - rRecipeMaxDifferentialPressMbar);
END_IF;
rMPC_TotalCost := rMPC_TotalCost + ((rMPC_Q_1 * (rMPC_X_h1_1 - rStateX_Ref_1) * (rMPC_X_h1_1 - rStateX_Ref_1)) + (rMPC_Q_2 * (rMPC_X_h1_2 - rStateX_Ref_2) * (rMPC_X_h1_2 - rStateX_Ref_2)) + (rMPC_Q_3 * (rMPC_X_h1_3 - rStateX_Ref_3) * (rMPC_X_h1_3 - rStateX_Ref_3)) + (rMPC_Q_4 * (rMPC_X_h1_4 - rStateX_Ref_4) * (rMPC_X_h1_4 - rStateX_Ref_4)) + (rMPC_Q_5 * (rMPC_X_h1_5 - rStateX_Ref_5) * (rMPC_X_h1_5 - rStateX_Ref_5)) + (rMPC_Q_6 * (rMPC_X_h1_6 - rStateX_Ref_6) * (rMPC_X_h1_6 - rStateX_Ref_6)) + (rMPC_Q_7 * (rMPC_X_h1_7 - rStateX_Ref_7) * (rMPC_X_h1_7 - rStateX_Ref_7)) + (rMPC_Q_8 * (rMPC_X_h1_8 - rStateX_Ref_8) * (rMPC_X_h1_8 - rStateX_Ref_8))) + ((rMPC_R_1 * (rMPC_U_h1_1 - rInputU_Ref_1) * (rMPC_U_h1_1 - rInputU_Ref_1)) + (rMPC_R_2 * (rMPC_U_h1_2 - rInputU_Ref_2) * (rMPC_U_h1_2 - rInputU_Ref_2)) + (rMPC_R_3 * (rMPC_U_h1_3 - rInputU_Ref_3) * (rMPC_U_h1_3 - rInputU_Ref_3)) + (rMPC_R_4 * (rMPC_U_h1_4 - rInputU_Ref_4) * (rMPC_U_h1_4 - rInputU_Ref_4)) + (rMPC_R_5 * (rMPC_U_h1_5 - rInputU_Ref_5) * (rMPC_U_h1_5 - rInputU_Ref_5)) + (rMPC_R_6 * (rMPC_U_h1_6 - rInputU_Ref_6) * (rMPC_U_h1_6 - rInputU_Ref_6)) + (rMPC_R_7 * (rMPC_U_h1_7 - rInputU_Ref_7) * (rMPC_U_h1_7 - rInputU_Ref_7)) + (rMPC_R_8 * (rMPC_U_h1_8 - rInputU_Ref_8) * (rMPC_U_h1_8 - rInputU_Ref_8)));
IF (rMPC_X_h2_1 > rRecipeMaxDifferentialPressMbar) THEN
    rMPC_BarrierPenalty := rMPC_BarrierPenalty + 25.0 * (rMPC_X_h2_1 - rRecipeMaxDifferentialPressMbar) * (rMPC_X_h2_1 - rRecipeMaxDifferentialPressMbar);
END_IF;
rMPC_TotalCost := rMPC_TotalCost + ((rMPC_Q_1 * (rMPC_X_h2_1 - rStateX_Ref_1) * (rMPC_X_h2_1 - rStateX_Ref_1)) + (rMPC_Q_2 * (rMPC_X_h2_2 - rStateX_Ref_2) * (rMPC_X_h2_2 - rStateX_Ref_2)) + (rMPC_Q_3 * (rMPC_X_h2_3 - rStateX_Ref_3) * (rMPC_X_h2_3 - rStateX_Ref_3)) + (rMPC_Q_4 * (rMPC_X_h2_4 - rStateX_Ref_4) * (rMPC_X_h2_4 - rStateX_Ref_4)) + (rMPC_Q_5 * (rMPC_X_h2_5 - rStateX_Ref_5) * (rMPC_X_h2_5 - rStateX_Ref_5)) + (rMPC_Q_6 * (rMPC_X_h2_6 - rStateX_Ref_6) * (rMPC_X_h2_6 - rStateX_Ref_6)) + (rMPC_Q_7 * (rMPC_X_h2_7 - rStateX_Ref_7) * (rMPC_X_h2_7 - rStateX_Ref_7)) + (rMPC_Q_8 * (rMPC_X_h2_8 - rStateX_Ref_8) * (rMPC_X_h2_8 - rStateX_Ref_8))) + ((rMPC_R_1 * (rMPC_U_h2_1 - rInputU_Ref_1) * (rMPC_U_h2_1 - rInputU_Ref_1)) + (rMPC_R_2 * (rMPC_U_h2_2 - rInputU_Ref_2) * (rMPC_U_h2_2 - rInputU_Ref_2)) + (rMPC_R_3 * (rMPC_U_h2_3 - rInputU_Ref_3) * (rMPC_U_h2_3 - rInputU_Ref_3)) + (rMPC_R_4 * (rMPC_U_h2_4 - rInputU_Ref_4) * (rMPC_U_h2_4 - rInputU_Ref_4)) + (rMPC_R_5 * (rMPC_U_h2_5 - rInputU_Ref_5) * (rMPC_U_h2_5 - rInputU_Ref_5)) + (rMPC_R_6 * (rMPC_U_h2_6 - rInputU_Ref_6) * (rMPC_U_h2_6 - rInputU_Ref_6)) + (rMPC_R_7 * (rMPC_U_h2_7 - rInputU_Ref_7) * (rMPC_U_h2_7 - rInputU_Ref_7)) + (rMPC_R_8 * (rMPC_U_h2_8 - rInputU_Ref_8) * (rMPC_U_h2_8 - rInputU_Ref_8)));
IF (rMPC_X_h3_1 > rRecipeMaxDifferentialPressMbar) THEN
    rMPC_BarrierPenalty := rMPC_BarrierPenalty + 25.0 * (rMPC_X_h3_1 - rRecipeMaxDifferentialPressMbar) * (rMPC_X_h3_1 - rRecipeMaxDifferentialPressMbar);
END_IF;
rMPC_TotalCost := rMPC_TotalCost + ((rMPC_Q_1 * (rMPC_X_h3_1 - rStateX_Ref_1) * (rMPC_X_h3_1 - rStateX_Ref_1)) + (rMPC_Q_2 * (rMPC_X_h3_2 - rStateX_Ref_2) * (rMPC_X_h3_2 - rStateX_Ref_2)) + (rMPC_Q_3 * (rMPC_X_h3_3 - rStateX_Ref_3) * (rMPC_X_h3_3 - rStateX_Ref_3)) + (rMPC_Q_4 * (rMPC_X_h3_4 - rStateX_Ref_4) * (rMPC_X_h3_4 - rStateX_Ref_4)) + (rMPC_Q_5 * (rMPC_X_h3_5 - rStateX_Ref_5) * (rMPC_X_h3_5 - rStateX_Ref_5)) + (rMPC_Q_6 * (rMPC_X_h3_6 - rStateX_Ref_6) * (rMPC_X_h3_6 - rStateX_Ref_6)) + (rMPC_Q_7 * (rMPC_X_h3_7 - rStateX_Ref_7) * (rMPC_X_h3_7 - rStateX_Ref_7)) + (rMPC_Q_8 * (rMPC_X_h3_8 - rStateX_Ref_8) * (rMPC_X_h3_8 - rStateX_Ref_8))) + ((rMPC_R_1 * (rMPC_U_h3_1 - rInputU_Ref_1) * (rMPC_U_h3_1 - rInputU_Ref_1)) + (rMPC_R_2 * (rMPC_U_h3_2 - rInputU_Ref_2) * (rMPC_U_h3_2 - rInputU_Ref_2)) + (rMPC_R_3 * (rMPC_U_h3_3 - rInputU_Ref_3) * (rMPC_U_h3_3 - rInputU_Ref_3)) + (rMPC_R_4 * (rMPC_U_h3_4 - rInputU_Ref_4) * (rMPC_U_h3_4 - rInputU_Ref_4)) + (rMPC_R_5 * (rMPC_U_h3_5 - rInputU_Ref_5) * (rMPC_U_h3_5 - rInputU_Ref_5)) + (rMPC_R_6 * (rMPC_U_h3_6 - rInputU_Ref_6) * (rMPC_U_h3_6 - rInputU_Ref_6)) + (rMPC_R_7 * (rMPC_U_h3_7 - rInputU_Ref_7) * (rMPC_U_h3_7 - rInputU_Ref_7)) + (rMPC_R_8 * (rMPC_U_h3_8 - rInputU_Ref_8) * (rMPC_U_h3_8 - rInputU_Ref_8)));
IF (rMPC_X_h4_1 > rRecipeMaxDifferentialPressMbar) THEN
    rMPC_BarrierPenalty := rMPC_BarrierPenalty + 25.0 * (rMPC_X_h4_1 - rRecipeMaxDifferentialPressMbar) * (rMPC_X_h4_1 - rRecipeMaxDifferentialPressMbar);
END_IF;
rMPC_TotalCost := rMPC_TotalCost + ((rMPC_Q_1 * (rMPC_X_h4_1 - rStateX_Ref_1) * (rMPC_X_h4_1 - rStateX_Ref_1)) + (rMPC_Q_2 * (rMPC_X_h4_2 - rStateX_Ref_2) * (rMPC_X_h4_2 - rStateX_Ref_2)) + (rMPC_Q_3 * (rMPC_X_h4_3 - rStateX_Ref_3) * (rMPC_X_h4_3 - rStateX_Ref_3)) + (rMPC_Q_4 * (rMPC_X_h4_4 - rStateX_Ref_4) * (rMPC_X_h4_4 - rStateX_Ref_4)) + (rMPC_Q_5 * (rMPC_X_h4_5 - rStateX_Ref_5) * (rMPC_X_h4_5 - rStateX_Ref_5)) + (rMPC_Q_6 * (rMPC_X_h4_6 - rStateX_Ref_6) * (rMPC_X_h4_6 - rStateX_Ref_6)) + (rMPC_Q_7 * (rMPC_X_h4_7 - rStateX_Ref_7) * (rMPC_X_h4_7 - rStateX_Ref_7)) + (rMPC_Q_8 * (rMPC_X_h4_8 - rStateX_Ref_8) * (rMPC_X_h4_8 - rStateX_Ref_8))) + ((rMPC_R_1 * (rMPC_U_h4_1 - rInputU_Ref_1) * (rMPC_U_h4_1 - rInputU_Ref_1)) + (rMPC_R_2 * (rMPC_U_h4_2 - rInputU_Ref_2) * (rMPC_U_h4_2 - rInputU_Ref_2)) + (rMPC_R_3 * (rMPC_U_h4_3 - rInputU_Ref_3) * (rMPC_U_h4_3 - rInputU_Ref_3)) + (rMPC_R_4 * (rMPC_U_h4_4 - rInputU_Ref_4) * (rMPC_U_h4_4 - rInputU_Ref_4)) + (rMPC_R_5 * (rMPC_U_h4_5 - rInputU_Ref_5) * (rMPC_U_h4_5 - rInputU_Ref_5)) + (rMPC_R_6 * (rMPC_U_h4_6 - rInputU_Ref_6) * (rMPC_U_h4_6 - rInputU_Ref_6)) + (rMPC_R_7 * (rMPC_U_h4_7 - rInputU_Ref_7) * (rMPC_U_h4_7 - rInputU_Ref_7)) + (rMPC_R_8 * (rMPC_U_h4_8 - rInputU_Ref_8) * (rMPC_U_h4_8 - rInputU_Ref_8)));
IF (rMPC_X_h5_1 > rRecipeMaxDifferentialPressMbar) THEN
    rMPC_BarrierPenalty := rMPC_BarrierPenalty + 25.0 * (rMPC_X_h5_1 - rRecipeMaxDifferentialPressMbar) * (rMPC_X_h5_1 - rRecipeMaxDifferentialPressMbar);
END_IF;
rMPC_TotalCost := rMPC_TotalCost + ((rMPC_Q_1 * (rMPC_X_h5_1 - rStateX_Ref_1) * (rMPC_X_h5_1 - rStateX_Ref_1)) + (rMPC_Q_2 * (rMPC_X_h5_2 - rStateX_Ref_2) * (rMPC_X_h5_2 - rStateX_Ref_2)) + (rMPC_Q_3 * (rMPC_X_h5_3 - rStateX_Ref_3) * (rMPC_X_h5_3 - rStateX_Ref_3)) + (rMPC_Q_4 * (rMPC_X_h5_4 - rStateX_Ref_4) * (rMPC_X_h5_4 - rStateX_Ref_4)) + (rMPC_Q_5 * (rMPC_X_h5_5 - rStateX_Ref_5) * (rMPC_X_h5_5 - rStateX_Ref_5)) + (rMPC_Q_6 * (rMPC_X_h5_6 - rStateX_Ref_6) * (rMPC_X_h5_6 - rStateX_Ref_6)) + (rMPC_Q_7 * (rMPC_X_h5_7 - rStateX_Ref_7) * (rMPC_X_h5_7 - rStateX_Ref_7)) + (rMPC_Q_8 * (rMPC_X_h5_8 - rStateX_Ref_8) * (rMPC_X_h5_8 - rStateX_Ref_8))) + ((rMPC_R_1 * (rMPC_U_h5_1 - rInputU_Ref_1) * (rMPC_U_h5_1 - rInputU_Ref_1)) + (rMPC_R_2 * (rMPC_U_h5_2 - rInputU_Ref_2) * (rMPC_U_h5_2 - rInputU_Ref_2)) + (rMPC_R_3 * (rMPC_U_h5_3 - rInputU_Ref_3) * (rMPC_U_h5_3 - rInputU_Ref_3)) + (rMPC_R_4 * (rMPC_U_h5_4 - rInputU_Ref_4) * (rMPC_U_h5_4 - rInputU_Ref_4)) + (rMPC_R_5 * (rMPC_U_h5_5 - rInputU_Ref_5) * (rMPC_U_h5_5 - rInputU_Ref_5)) + (rMPC_R_6 * (rMPC_U_h5_6 - rInputU_Ref_6) * (rMPC_U_h5_6 - rInputU_Ref_6)) + (rMPC_R_7 * (rMPC_U_h5_7 - rInputU_Ref_7) * (rMPC_U_h5_7 - rInputU_Ref_7)) + (rMPC_R_8 * (rMPC_U_h5_8 - rInputU_Ref_8) * (rMPC_U_h5_8 - rInputU_Ref_8)));
IF (rMPC_X_h6_1 > rRecipeMaxDifferentialPressMbar) THEN
    rMPC_BarrierPenalty := rMPC_BarrierPenalty + 25.0 * (rMPC_X_h6_1 - rRecipeMaxDifferentialPressMbar) * (rMPC_X_h6_1 - rRecipeMaxDifferentialPressMbar);
END_IF;
rMPC_TotalCost := rMPC_TotalCost + ((rMPC_Q_1 * (rMPC_X_h6_1 - rStateX_Ref_1) * (rMPC_X_h6_1 - rStateX_Ref_1)) + (rMPC_Q_2 * (rMPC_X_h6_2 - rStateX_Ref_2) * (rMPC_X_h6_2 - rStateX_Ref_2)) + (rMPC_Q_3 * (rMPC_X_h6_3 - rStateX_Ref_3) * (rMPC_X_h6_3 - rStateX_Ref_3)) + (rMPC_Q_4 * (rMPC_X_h6_4 - rStateX_Ref_4) * (rMPC_X_h6_4 - rStateX_Ref_4)) + (rMPC_Q_5 * (rMPC_X_h6_5 - rStateX_Ref_5) * (rMPC_X_h6_5 - rStateX_Ref_5)) + (rMPC_Q_6 * (rMPC_X_h6_6 - rStateX_Ref_6) * (rMPC_X_h6_6 - rStateX_Ref_6)) + (rMPC_Q_7 * (rMPC_X_h6_7 - rStateX_Ref_7) * (rMPC_X_h6_7 - rStateX_Ref_7)) + (rMPC_Q_8 * (rMPC_X_h6_8 - rStateX_Ref_8) * (rMPC_X_h6_8 - rStateX_Ref_8))) + ((rMPC_R_1 * (rMPC_U_h6_1 - rInputU_Ref_1) * (rMPC_U_h6_1 - rInputU_Ref_1)) + (rMPC_R_2 * (rMPC_U_h6_2 - rInputU_Ref_2) * (rMPC_U_h6_2 - rInputU_Ref_2)) + (rMPC_R_3 * (rMPC_U_h6_3 - rInputU_Ref_3) * (rMPC_U_h6_3 - rInputU_Ref_3)) + (rMPC_R_4 * (rMPC_U_h6_4 - rInputU_Ref_4) * (rMPC_U_h6_4 - rInputU_Ref_4)) + (rMPC_R_5 * (rMPC_U_h6_5 - rInputU_Ref_5) * (rMPC_U_h6_5 - rInputU_Ref_5)) + (rMPC_R_6 * (rMPC_U_h6_6 - rInputU_Ref_6) * (rMPC_U_h6_6 - rInputU_Ref_6)) + (rMPC_R_7 * (rMPC_U_h6_7 - rInputU_Ref_7) * (rMPC_U_h6_7 - rInputU_Ref_7)) + (rMPC_R_8 * (rMPC_U_h6_8 - rInputU_Ref_8) * (rMPC_U_h6_8 - rInputU_Ref_8)));
IF (rMPC_X_h7_1 > rRecipeMaxDifferentialPressMbar) THEN
    rMPC_BarrierPenalty := rMPC_BarrierPenalty + 25.0 * (rMPC_X_h7_1 - rRecipeMaxDifferentialPressMbar) * (rMPC_X_h7_1 - rRecipeMaxDifferentialPressMbar);
END_IF;
rMPC_TotalCost := rMPC_TotalCost + ((rMPC_Q_1 * (rMPC_X_h7_1 - rStateX_Ref_1) * (rMPC_X_h7_1 - rStateX_Ref_1)) + (rMPC_Q_2 * (rMPC_X_h7_2 - rStateX_Ref_2) * (rMPC_X_h7_2 - rStateX_Ref_2)) + (rMPC_Q_3 * (rMPC_X_h7_3 - rStateX_Ref_3) * (rMPC_X_h7_3 - rStateX_Ref_3)) + (rMPC_Q_4 * (rMPC_X_h7_4 - rStateX_Ref_4) * (rMPC_X_h7_4 - rStateX_Ref_4)) + (rMPC_Q_5 * (rMPC_X_h7_5 - rStateX_Ref_5) * (rMPC_X_h7_5 - rStateX_Ref_5)) + (rMPC_Q_6 * (rMPC_X_h7_6 - rStateX_Ref_6) * (rMPC_X_h7_6 - rStateX_Ref_6)) + (rMPC_Q_7 * (rMPC_X_h7_7 - rStateX_Ref_7) * (rMPC_X_h7_7 - rStateX_Ref_7)) + (rMPC_Q_8 * (rMPC_X_h7_8 - rStateX_Ref_8) * (rMPC_X_h7_8 - rStateX_Ref_8))) + ((rMPC_R_1 * (rMPC_U_h7_1 - rInputU_Ref_1) * (rMPC_U_h7_1 - rInputU_Ref_1)) + (rMPC_R_2 * (rMPC_U_h7_2 - rInputU_Ref_2) * (rMPC_U_h7_2 - rInputU_Ref_2)) + (rMPC_R_3 * (rMPC_U_h7_3 - rInputU_Ref_3) * (rMPC_U_h7_3 - rInputU_Ref_3)) + (rMPC_R_4 * (rMPC_U_h7_4 - rInputU_Ref_4) * (rMPC_U_h7_4 - rInputU_Ref_4)) + (rMPC_R_5 * (rMPC_U_h7_5 - rInputU_Ref_5) * (rMPC_U_h7_5 - rInputU_Ref_5)) + (rMPC_R_6 * (rMPC_U_h7_6 - rInputU_Ref_6) * (rMPC_U_h7_6 - rInputU_Ref_6)) + (rMPC_R_7 * (rMPC_U_h7_7 - rInputU_Ref_7) * (rMPC_U_h7_7 - rInputU_Ref_7)) + (rMPC_R_8 * (rMPC_U_h7_8 - rInputU_Ref_8) * (rMPC_U_h7_8 - rInputU_Ref_8)));
IF (rMPC_X_h8_1 > rRecipeMaxDifferentialPressMbar) THEN
    rMPC_BarrierPenalty := rMPC_BarrierPenalty + 25.0 * (rMPC_X_h8_1 - rRecipeMaxDifferentialPressMbar) * (rMPC_X_h8_1 - rRecipeMaxDifferentialPressMbar);
END_IF;
rMPC_TotalCost := rMPC_TotalCost + ((rMPC_P_1 * (rMPC_X_h8_1 - rStateX_Ref_1) * (rMPC_X_h8_1 - rStateX_Ref_1)) + (rMPC_P_2 * (rMPC_X_h8_2 - rStateX_Ref_2) * (rMPC_X_h8_2 - rStateX_Ref_2)) + (rMPC_P_3 * (rMPC_X_h8_3 - rStateX_Ref_3) * (rMPC_X_h8_3 - rStateX_Ref_3)) + (rMPC_P_4 * (rMPC_X_h8_4 - rStateX_Ref_4) * (rMPC_X_h8_4 - rStateX_Ref_4)) + (rMPC_P_5 * (rMPC_X_h8_5 - rStateX_Ref_5) * (rMPC_X_h8_5 - rStateX_Ref_5)) + (rMPC_P_6 * (rMPC_X_h8_6 - rStateX_Ref_6) * (rMPC_X_h8_6 - rStateX_Ref_6)) + (rMPC_P_7 * (rMPC_X_h8_7 - rStateX_Ref_7) * (rMPC_X_h8_7 - rStateX_Ref_7)) + (rMPC_P_8 * (rMPC_X_h8_8 - rStateX_Ref_8) * (rMPC_X_h8_8 - rStateX_Ref_8))) + rMPC_BarrierPenalty;

(* 1C: Backward Adjoint Costate Recursion h = 8 -> 0 *)
rMPC_Lam_h8_1 := 2.0 * rMPC_P_1 * (rMPC_X_h8_1 - rStateX_Ref_1);
rMPC_Lam_h8_2 := 2.0 * rMPC_P_2 * (rMPC_X_h8_2 - rStateX_Ref_2);
rMPC_Lam_h8_3 := 2.0 * rMPC_P_3 * (rMPC_X_h8_3 - rStateX_Ref_3);
rMPC_Lam_h8_4 := 2.0 * rMPC_P_4 * (rMPC_X_h8_4 - rStateX_Ref_4);
rMPC_Lam_h8_5 := 2.0 * rMPC_P_5 * (rMPC_X_h8_5 - rStateX_Ref_5);
rMPC_Lam_h8_6 := 2.0 * rMPC_P_6 * (rMPC_X_h8_6 - rStateX_Ref_6);
rMPC_Lam_h8_7 := 2.0 * rMPC_P_7 * (rMPC_X_h8_7 - rStateX_Ref_7);
rMPC_Lam_h8_8 := 2.0 * rMPC_P_8 * (rMPC_X_h8_8 - rStateX_Ref_8);
IF (rMPC_X_h8_1 > rRecipeMaxDifferentialPressMbar) THEN
    rMPC_Lam_h8_1 := rMPC_Lam_h8_1 + 50.0 * (rMPC_X_h8_1 - rRecipeMaxDifferentialPressMbar);
END_IF;

(* Adjoint stage h=7 *)
rMPC_Lam_h7_1 := (2.0 * rMPC_Q_1 * (rMPC_X_h7_1 - rStateX_Ref_1)) + ((rMatA_1_1 * rMPC_Lam_h8_1) + (rMatA_2_1 * rMPC_Lam_h8_2) + (rMatA_3_1 * rMPC_Lam_h8_3) + (rMatA_4_1 * rMPC_Lam_h8_4) + (rMatA_5_1 * rMPC_Lam_h8_5) + (rMatA_6_1 * rMPC_Lam_h8_6) + (rMatA_7_1 * rMPC_Lam_h8_7) + (rMatA_8_1 * rMPC_Lam_h8_8));
rMPC_Lam_h7_2 := (2.0 * rMPC_Q_2 * (rMPC_X_h7_2 - rStateX_Ref_2)) + ((rMatA_1_2 * rMPC_Lam_h8_1) + (rMatA_2_2 * rMPC_Lam_h8_2) + (rMatA_3_2 * rMPC_Lam_h8_3) + (rMatA_4_2 * rMPC_Lam_h8_4) + (rMatA_5_2 * rMPC_Lam_h8_5) + (rMatA_6_2 * rMPC_Lam_h8_6) + (rMatA_7_2 * rMPC_Lam_h8_7) + (rMatA_8_2 * rMPC_Lam_h8_8));
rMPC_Lam_h7_3 := (2.0 * rMPC_Q_3 * (rMPC_X_h7_3 - rStateX_Ref_3)) + ((rMatA_1_3 * rMPC_Lam_h8_1) + (rMatA_2_3 * rMPC_Lam_h8_2) + (rMatA_3_3 * rMPC_Lam_h8_3) + (rMatA_4_3 * rMPC_Lam_h8_4) + (rMatA_5_3 * rMPC_Lam_h8_5) + (rMatA_6_3 * rMPC_Lam_h8_6) + (rMatA_7_3 * rMPC_Lam_h8_7) + (rMatA_8_3 * rMPC_Lam_h8_8));
rMPC_Lam_h7_4 := (2.0 * rMPC_Q_4 * (rMPC_X_h7_4 - rStateX_Ref_4)) + ((rMatA_1_4 * rMPC_Lam_h8_1) + (rMatA_2_4 * rMPC_Lam_h8_2) + (rMatA_3_4 * rMPC_Lam_h8_3) + (rMatA_4_4 * rMPC_Lam_h8_4) + (rMatA_5_4 * rMPC_Lam_h8_5) + (rMatA_6_4 * rMPC_Lam_h8_6) + (rMatA_7_4 * rMPC_Lam_h8_7) + (rMatA_8_4 * rMPC_Lam_h8_8));
rMPC_Lam_h7_5 := (2.0 * rMPC_Q_5 * (rMPC_X_h7_5 - rStateX_Ref_5)) + ((rMatA_1_5 * rMPC_Lam_h8_1) + (rMatA_2_5 * rMPC_Lam_h8_2) + (rMatA_3_5 * rMPC_Lam_h8_3) + (rMatA_4_5 * rMPC_Lam_h8_4) + (rMatA_5_5 * rMPC_Lam_h8_5) + (rMatA_6_5 * rMPC_Lam_h8_6) + (rMatA_7_5 * rMPC_Lam_h8_7) + (rMatA_8_5 * rMPC_Lam_h8_8));
rMPC_Lam_h7_6 := (2.0 * rMPC_Q_6 * (rMPC_X_h7_6 - rStateX_Ref_6)) + ((rMatA_1_6 * rMPC_Lam_h8_1) + (rMatA_2_6 * rMPC_Lam_h8_2) + (rMatA_3_6 * rMPC_Lam_h8_3) + (rMatA_4_6 * rMPC_Lam_h8_4) + (rMatA_5_6 * rMPC_Lam_h8_5) + (rMatA_6_6 * rMPC_Lam_h8_6) + (rMatA_7_6 * rMPC_Lam_h8_7) + (rMatA_8_6 * rMPC_Lam_h8_8));
rMPC_Lam_h7_7 := (2.0 * rMPC_Q_7 * (rMPC_X_h7_7 - rStateX_Ref_7)) + ((rMatA_1_7 * rMPC_Lam_h8_1) + (rMatA_2_7 * rMPC_Lam_h8_2) + (rMatA_3_7 * rMPC_Lam_h8_3) + (rMatA_4_7 * rMPC_Lam_h8_4) + (rMatA_5_7 * rMPC_Lam_h8_5) + (rMatA_6_7 * rMPC_Lam_h8_6) + (rMatA_7_7 * rMPC_Lam_h8_7) + (rMatA_8_7 * rMPC_Lam_h8_8));
rMPC_Lam_h7_8 := (2.0 * rMPC_Q_8 * (rMPC_X_h7_8 - rStateX_Ref_8)) + ((rMatA_1_8 * rMPC_Lam_h8_1) + (rMatA_2_8 * rMPC_Lam_h8_2) + (rMatA_3_8 * rMPC_Lam_h8_3) + (rMatA_4_8 * rMPC_Lam_h8_4) + (rMatA_5_8 * rMPC_Lam_h8_5) + (rMatA_6_8 * rMPC_Lam_h8_6) + (rMatA_7_8 * rMPC_Lam_h8_7) + (rMatA_8_8 * rMPC_Lam_h8_8));
IF (rMPC_X_h7_1 > rRecipeMaxDifferentialPressMbar) THEN
    rMPC_Lam_h7_1 := rMPC_Lam_h7_1 + 50.0 * (rMPC_X_h7_1 - rRecipeMaxDifferentialPressMbar);
END_IF;
(* Adjoint stage h=6 *)
rMPC_Lam_h6_1 := (2.0 * rMPC_Q_1 * (rMPC_X_h6_1 - rStateX_Ref_1)) + ((rMatA_1_1 * rMPC_Lam_h7_1) + (rMatA_2_1 * rMPC_Lam_h7_2) + (rMatA_3_1 * rMPC_Lam_h7_3) + (rMatA_4_1 * rMPC_Lam_h7_4) + (rMatA_5_1 * rMPC_Lam_h7_5) + (rMatA_6_1 * rMPC_Lam_h7_6) + (rMatA_7_1 * rMPC_Lam_h7_7) + (rMatA_8_1 * rMPC_Lam_h7_8));
rMPC_Lam_h6_2 := (2.0 * rMPC_Q_2 * (rMPC_X_h6_2 - rStateX_Ref_2)) + ((rMatA_1_2 * rMPC_Lam_h7_1) + (rMatA_2_2 * rMPC_Lam_h7_2) + (rMatA_3_2 * rMPC_Lam_h7_3) + (rMatA_4_2 * rMPC_Lam_h7_4) + (rMatA_5_2 * rMPC_Lam_h7_5) + (rMatA_6_2 * rMPC_Lam_h7_6) + (rMatA_7_2 * rMPC_Lam_h7_7) + (rMatA_8_2 * rMPC_Lam_h7_8));
rMPC_Lam_h6_3 := (2.0 * rMPC_Q_3 * (rMPC_X_h6_3 - rStateX_Ref_3)) + ((rMatA_1_3 * rMPC_Lam_h7_1) + (rMatA_2_3 * rMPC_Lam_h7_2) + (rMatA_3_3 * rMPC_Lam_h7_3) + (rMatA_4_3 * rMPC_Lam_h7_4) + (rMatA_5_3 * rMPC_Lam_h7_5) + (rMatA_6_3 * rMPC_Lam_h7_6) + (rMatA_7_3 * rMPC_Lam_h7_7) + (rMatA_8_3 * rMPC_Lam_h7_8));
rMPC_Lam_h6_4 := (2.0 * rMPC_Q_4 * (rMPC_X_h6_4 - rStateX_Ref_4)) + ((rMatA_1_4 * rMPC_Lam_h7_1) + (rMatA_2_4 * rMPC_Lam_h7_2) + (rMatA_3_4 * rMPC_Lam_h7_3) + (rMatA_4_4 * rMPC_Lam_h7_4) + (rMatA_5_4 * rMPC_Lam_h7_5) + (rMatA_6_4 * rMPC_Lam_h7_6) + (rMatA_7_4 * rMPC_Lam_h7_7) + (rMatA_8_4 * rMPC_Lam_h7_8));
rMPC_Lam_h6_5 := (2.0 * rMPC_Q_5 * (rMPC_X_h6_5 - rStateX_Ref_5)) + ((rMatA_1_5 * rMPC_Lam_h7_1) + (rMatA_2_5 * rMPC_Lam_h7_2) + (rMatA_3_5 * rMPC_Lam_h7_3) + (rMatA_4_5 * rMPC_Lam_h7_4) + (rMatA_5_5 * rMPC_Lam_h7_5) + (rMatA_6_5 * rMPC_Lam_h7_6) + (rMatA_7_5 * rMPC_Lam_h7_7) + (rMatA_8_5 * rMPC_Lam_h7_8));
rMPC_Lam_h6_6 := (2.0 * rMPC_Q_6 * (rMPC_X_h6_6 - rStateX_Ref_6)) + ((rMatA_1_6 * rMPC_Lam_h7_1) + (rMatA_2_6 * rMPC_Lam_h7_2) + (rMatA_3_6 * rMPC_Lam_h7_3) + (rMatA_4_6 * rMPC_Lam_h7_4) + (rMatA_5_6 * rMPC_Lam_h7_5) + (rMatA_6_6 * rMPC_Lam_h7_6) + (rMatA_7_6 * rMPC_Lam_h7_7) + (rMatA_8_6 * rMPC_Lam_h7_8));
rMPC_Lam_h6_7 := (2.0 * rMPC_Q_7 * (rMPC_X_h6_7 - rStateX_Ref_7)) + ((rMatA_1_7 * rMPC_Lam_h7_1) + (rMatA_2_7 * rMPC_Lam_h7_2) + (rMatA_3_7 * rMPC_Lam_h7_3) + (rMatA_4_7 * rMPC_Lam_h7_4) + (rMatA_5_7 * rMPC_Lam_h7_5) + (rMatA_6_7 * rMPC_Lam_h7_6) + (rMatA_7_7 * rMPC_Lam_h7_7) + (rMatA_8_7 * rMPC_Lam_h7_8));
rMPC_Lam_h6_8 := (2.0 * rMPC_Q_8 * (rMPC_X_h6_8 - rStateX_Ref_8)) + ((rMatA_1_8 * rMPC_Lam_h7_1) + (rMatA_2_8 * rMPC_Lam_h7_2) + (rMatA_3_8 * rMPC_Lam_h7_3) + (rMatA_4_8 * rMPC_Lam_h7_4) + (rMatA_5_8 * rMPC_Lam_h7_5) + (rMatA_6_8 * rMPC_Lam_h7_6) + (rMatA_7_8 * rMPC_Lam_h7_7) + (rMatA_8_8 * rMPC_Lam_h7_8));
IF (rMPC_X_h6_1 > rRecipeMaxDifferentialPressMbar) THEN
    rMPC_Lam_h6_1 := rMPC_Lam_h6_1 + 50.0 * (rMPC_X_h6_1 - rRecipeMaxDifferentialPressMbar);
END_IF;
(* Adjoint stage h=5 *)
rMPC_Lam_h5_1 := (2.0 * rMPC_Q_1 * (rMPC_X_h5_1 - rStateX_Ref_1)) + ((rMatA_1_1 * rMPC_Lam_h6_1) + (rMatA_2_1 * rMPC_Lam_h6_2) + (rMatA_3_1 * rMPC_Lam_h6_3) + (rMatA_4_1 * rMPC_Lam_h6_4) + (rMatA_5_1 * rMPC_Lam_h6_5) + (rMatA_6_1 * rMPC_Lam_h6_6) + (rMatA_7_1 * rMPC_Lam_h6_7) + (rMatA_8_1 * rMPC_Lam_h6_8));
rMPC_Lam_h5_2 := (2.0 * rMPC_Q_2 * (rMPC_X_h5_2 - rStateX_Ref_2)) + ((rMatA_1_2 * rMPC_Lam_h6_1) + (rMatA_2_2 * rMPC_Lam_h6_2) + (rMatA_3_2 * rMPC_Lam_h6_3) + (rMatA_4_2 * rMPC_Lam_h6_4) + (rMatA_5_2 * rMPC_Lam_h6_5) + (rMatA_6_2 * rMPC_Lam_h6_6) + (rMatA_7_2 * rMPC_Lam_h6_7) + (rMatA_8_2 * rMPC_Lam_h6_8));
rMPC_Lam_h5_3 := (2.0 * rMPC_Q_3 * (rMPC_X_h5_3 - rStateX_Ref_3)) + ((rMatA_1_3 * rMPC_Lam_h6_1) + (rMatA_2_3 * rMPC_Lam_h6_2) + (rMatA_3_3 * rMPC_Lam_h6_3) + (rMatA_4_3 * rMPC_Lam_h6_4) + (rMatA_5_3 * rMPC_Lam_h6_5) + (rMatA_6_3 * rMPC_Lam_h6_6) + (rMatA_7_3 * rMPC_Lam_h6_7) + (rMatA_8_3 * rMPC_Lam_h6_8));
rMPC_Lam_h5_4 := (2.0 * rMPC_Q_4 * (rMPC_X_h5_4 - rStateX_Ref_4)) + ((rMatA_1_4 * rMPC_Lam_h6_1) + (rMatA_2_4 * rMPC_Lam_h6_2) + (rMatA_3_4 * rMPC_Lam_h6_3) + (rMatA_4_4 * rMPC_Lam_h6_4) + (rMatA_5_4 * rMPC_Lam_h6_5) + (rMatA_6_4 * rMPC_Lam_h6_6) + (rMatA_7_4 * rMPC_Lam_h6_7) + (rMatA_8_4 * rMPC_Lam_h6_8));
rMPC_Lam_h5_5 := (2.0 * rMPC_Q_5 * (rMPC_X_h5_5 - rStateX_Ref_5)) + ((rMatA_1_5 * rMPC_Lam_h6_1) + (rMatA_2_5 * rMPC_Lam_h6_2) + (rMatA_3_5 * rMPC_Lam_h6_3) + (rMatA_4_5 * rMPC_Lam_h6_4) + (rMatA_5_5 * rMPC_Lam_h6_5) + (rMatA_6_5 * rMPC_Lam_h6_6) + (rMatA_7_5 * rMPC_Lam_h6_7) + (rMatA_8_5 * rMPC_Lam_h6_8));
rMPC_Lam_h5_6 := (2.0 * rMPC_Q_6 * (rMPC_X_h5_6 - rStateX_Ref_6)) + ((rMatA_1_6 * rMPC_Lam_h6_1) + (rMatA_2_6 * rMPC_Lam_h6_2) + (rMatA_3_6 * rMPC_Lam_h6_3) + (rMatA_4_6 * rMPC_Lam_h6_4) + (rMatA_5_6 * rMPC_Lam_h6_5) + (rMatA_6_6 * rMPC_Lam_h6_6) + (rMatA_7_6 * rMPC_Lam_h6_7) + (rMatA_8_6 * rMPC_Lam_h6_8));
rMPC_Lam_h5_7 := (2.0 * rMPC_Q_7 * (rMPC_X_h5_7 - rStateX_Ref_7)) + ((rMatA_1_7 * rMPC_Lam_h6_1) + (rMatA_2_7 * rMPC_Lam_h6_2) + (rMatA_3_7 * rMPC_Lam_h6_3) + (rMatA_4_7 * rMPC_Lam_h6_4) + (rMatA_5_7 * rMPC_Lam_h6_5) + (rMatA_6_7 * rMPC_Lam_h6_6) + (rMatA_7_7 * rMPC_Lam_h6_7) + (rMatA_8_7 * rMPC_Lam_h6_8));
rMPC_Lam_h5_8 := (2.0 * rMPC_Q_8 * (rMPC_X_h5_8 - rStateX_Ref_8)) + ((rMatA_1_8 * rMPC_Lam_h6_1) + (rMatA_2_8 * rMPC_Lam_h6_2) + (rMatA_3_8 * rMPC_Lam_h6_3) + (rMatA_4_8 * rMPC_Lam_h6_4) + (rMatA_5_8 * rMPC_Lam_h6_5) + (rMatA_6_8 * rMPC_Lam_h6_6) + (rMatA_7_8 * rMPC_Lam_h6_7) + (rMatA_8_8 * rMPC_Lam_h6_8));
IF (rMPC_X_h5_1 > rRecipeMaxDifferentialPressMbar) THEN
    rMPC_Lam_h5_1 := rMPC_Lam_h5_1 + 50.0 * (rMPC_X_h5_1 - rRecipeMaxDifferentialPressMbar);
END_IF;
(* Adjoint stage h=4 *)
rMPC_Lam_h4_1 := (2.0 * rMPC_Q_1 * (rMPC_X_h4_1 - rStateX_Ref_1)) + ((rMatA_1_1 * rMPC_Lam_h5_1) + (rMatA_2_1 * rMPC_Lam_h5_2) + (rMatA_3_1 * rMPC_Lam_h5_3) + (rMatA_4_1 * rMPC_Lam_h5_4) + (rMatA_5_1 * rMPC_Lam_h5_5) + (rMatA_6_1 * rMPC_Lam_h5_6) + (rMatA_7_1 * rMPC_Lam_h5_7) + (rMatA_8_1 * rMPC_Lam_h5_8));
rMPC_Lam_h4_2 := (2.0 * rMPC_Q_2 * (rMPC_X_h4_2 - rStateX_Ref_2)) + ((rMatA_1_2 * rMPC_Lam_h5_1) + (rMatA_2_2 * rMPC_Lam_h5_2) + (rMatA_3_2 * rMPC_Lam_h5_3) + (rMatA_4_2 * rMPC_Lam_h5_4) + (rMatA_5_2 * rMPC_Lam_h5_5) + (rMatA_6_2 * rMPC_Lam_h5_6) + (rMatA_7_2 * rMPC_Lam_h5_7) + (rMatA_8_2 * rMPC_Lam_h5_8));
rMPC_Lam_h4_3 := (2.0 * rMPC_Q_3 * (rMPC_X_h4_3 - rStateX_Ref_3)) + ((rMatA_1_3 * rMPC_Lam_h5_1) + (rMatA_2_3 * rMPC_Lam_h5_2) + (rMatA_3_3 * rMPC_Lam_h5_3) + (rMatA_4_3 * rMPC_Lam_h5_4) + (rMatA_5_3 * rMPC_Lam_h5_5) + (rMatA_6_3 * rMPC_Lam_h5_6) + (rMatA_7_3 * rMPC_Lam_h5_7) + (rMatA_8_3 * rMPC_Lam_h5_8));
rMPC_Lam_h4_4 := (2.0 * rMPC_Q_4 * (rMPC_X_h4_4 - rStateX_Ref_4)) + ((rMatA_1_4 * rMPC_Lam_h5_1) + (rMatA_2_4 * rMPC_Lam_h5_2) + (rMatA_3_4 * rMPC_Lam_h5_3) + (rMatA_4_4 * rMPC_Lam_h5_4) + (rMatA_5_4 * rMPC_Lam_h5_5) + (rMatA_6_4 * rMPC_Lam_h5_6) + (rMatA_7_4 * rMPC_Lam_h5_7) + (rMatA_8_4 * rMPC_Lam_h5_8));
rMPC_Lam_h4_5 := (2.0 * rMPC_Q_5 * (rMPC_X_h4_5 - rStateX_Ref_5)) + ((rMatA_1_5 * rMPC_Lam_h5_1) + (rMatA_2_5 * rMPC_Lam_h5_2) + (rMatA_3_5 * rMPC_Lam_h5_3) + (rMatA_4_5 * rMPC_Lam_h5_4) + (rMatA_5_5 * rMPC_Lam_h5_5) + (rMatA_6_5 * rMPC_Lam_h5_6) + (rMatA_7_5 * rMPC_Lam_h5_7) + (rMatA_8_5 * rMPC_Lam_h5_8));
rMPC_Lam_h4_6 := (2.0 * rMPC_Q_6 * (rMPC_X_h4_6 - rStateX_Ref_6)) + ((rMatA_1_6 * rMPC_Lam_h5_1) + (rMatA_2_6 * rMPC_Lam_h5_2) + (rMatA_3_6 * rMPC_Lam_h5_3) + (rMatA_4_6 * rMPC_Lam_h5_4) + (rMatA_5_6 * rMPC_Lam_h5_5) + (rMatA_6_6 * rMPC_Lam_h5_6) + (rMatA_7_6 * rMPC_Lam_h5_7) + (rMatA_8_6 * rMPC_Lam_h5_8));
rMPC_Lam_h4_7 := (2.0 * rMPC_Q_7 * (rMPC_X_h4_7 - rStateX_Ref_7)) + ((rMatA_1_7 * rMPC_Lam_h5_1) + (rMatA_2_7 * rMPC_Lam_h5_2) + (rMatA_3_7 * rMPC_Lam_h5_3) + (rMatA_4_7 * rMPC_Lam_h5_4) + (rMatA_5_7 * rMPC_Lam_h5_5) + (rMatA_6_7 * rMPC_Lam_h5_6) + (rMatA_7_7 * rMPC_Lam_h5_7) + (rMatA_8_7 * rMPC_Lam_h5_8));
rMPC_Lam_h4_8 := (2.0 * rMPC_Q_8 * (rMPC_X_h4_8 - rStateX_Ref_8)) + ((rMatA_1_8 * rMPC_Lam_h5_1) + (rMatA_2_8 * rMPC_Lam_h5_2) + (rMatA_3_8 * rMPC_Lam_h5_3) + (rMatA_4_8 * rMPC_Lam_h5_4) + (rMatA_5_8 * rMPC_Lam_h5_5) + (rMatA_6_8 * rMPC_Lam_h5_6) + (rMatA_7_8 * rMPC_Lam_h5_7) + (rMatA_8_8 * rMPC_Lam_h5_8));
IF (rMPC_X_h4_1 > rRecipeMaxDifferentialPressMbar) THEN
    rMPC_Lam_h4_1 := rMPC_Lam_h4_1 + 50.0 * (rMPC_X_h4_1 - rRecipeMaxDifferentialPressMbar);
END_IF;
(* Adjoint stage h=3 *)
rMPC_Lam_h3_1 := (2.0 * rMPC_Q_1 * (rMPC_X_h3_1 - rStateX_Ref_1)) + ((rMatA_1_1 * rMPC_Lam_h4_1) + (rMatA_2_1 * rMPC_Lam_h4_2) + (rMatA_3_1 * rMPC_Lam_h4_3) + (rMatA_4_1 * rMPC_Lam_h4_4) + (rMatA_5_1 * rMPC_Lam_h4_5) + (rMatA_6_1 * rMPC_Lam_h4_6) + (rMatA_7_1 * rMPC_Lam_h4_7) + (rMatA_8_1 * rMPC_Lam_h4_8));
rMPC_Lam_h3_2 := (2.0 * rMPC_Q_2 * (rMPC_X_h3_2 - rStateX_Ref_2)) + ((rMatA_1_2 * rMPC_Lam_h4_1) + (rMatA_2_2 * rMPC_Lam_h4_2) + (rMatA_3_2 * rMPC_Lam_h4_3) + (rMatA_4_2 * rMPC_Lam_h4_4) + (rMatA_5_2 * rMPC_Lam_h4_5) + (rMatA_6_2 * rMPC_Lam_h4_6) + (rMatA_7_2 * rMPC_Lam_h4_7) + (rMatA_8_2 * rMPC_Lam_h4_8));
rMPC_Lam_h3_3 := (2.0 * rMPC_Q_3 * (rMPC_X_h3_3 - rStateX_Ref_3)) + ((rMatA_1_3 * rMPC_Lam_h4_1) + (rMatA_2_3 * rMPC_Lam_h4_2) + (rMatA_3_3 * rMPC_Lam_h4_3) + (rMatA_4_3 * rMPC_Lam_h4_4) + (rMatA_5_3 * rMPC_Lam_h4_5) + (rMatA_6_3 * rMPC_Lam_h4_6) + (rMatA_7_3 * rMPC_Lam_h4_7) + (rMatA_8_3 * rMPC_Lam_h4_8));
rMPC_Lam_h3_4 := (2.0 * rMPC_Q_4 * (rMPC_X_h3_4 - rStateX_Ref_4)) + ((rMatA_1_4 * rMPC_Lam_h4_1) + (rMatA_2_4 * rMPC_Lam_h4_2) + (rMatA_3_4 * rMPC_Lam_h4_3) + (rMatA_4_4 * rMPC_Lam_h4_4) + (rMatA_5_4 * rMPC_Lam_h4_5) + (rMatA_6_4 * rMPC_Lam_h4_6) + (rMatA_7_4 * rMPC_Lam_h4_7) + (rMatA_8_4 * rMPC_Lam_h4_8));
rMPC_Lam_h3_5 := (2.0 * rMPC_Q_5 * (rMPC_X_h3_5 - rStateX_Ref_5)) + ((rMatA_1_5 * rMPC_Lam_h4_1) + (rMatA_2_5 * rMPC_Lam_h4_2) + (rMatA_3_5 * rMPC_Lam_h4_3) + (rMatA_4_5 * rMPC_Lam_h4_4) + (rMatA_5_5 * rMPC_Lam_h4_5) + (rMatA_6_5 * rMPC_Lam_h4_6) + (rMatA_7_5 * rMPC_Lam_h4_7) + (rMatA_8_5 * rMPC_Lam_h4_8));
rMPC_Lam_h3_6 := (2.0 * rMPC_Q_6 * (rMPC_X_h3_6 - rStateX_Ref_6)) + ((rMatA_1_6 * rMPC_Lam_h4_1) + (rMatA_2_6 * rMPC_Lam_h4_2) + (rMatA_3_6 * rMPC_Lam_h4_3) + (rMatA_4_6 * rMPC_Lam_h4_4) + (rMatA_5_6 * rMPC_Lam_h4_5) + (rMatA_6_6 * rMPC_Lam_h4_6) + (rMatA_7_6 * rMPC_Lam_h4_7) + (rMatA_8_6 * rMPC_Lam_h4_8));
rMPC_Lam_h3_7 := (2.0 * rMPC_Q_7 * (rMPC_X_h3_7 - rStateX_Ref_7)) + ((rMatA_1_7 * rMPC_Lam_h4_1) + (rMatA_2_7 * rMPC_Lam_h4_2) + (rMatA_3_7 * rMPC_Lam_h4_3) + (rMatA_4_7 * rMPC_Lam_h4_4) + (rMatA_5_7 * rMPC_Lam_h4_5) + (rMatA_6_7 * rMPC_Lam_h4_6) + (rMatA_7_7 * rMPC_Lam_h4_7) + (rMatA_8_7 * rMPC_Lam_h4_8));
rMPC_Lam_h3_8 := (2.0 * rMPC_Q_8 * (rMPC_X_h3_8 - rStateX_Ref_8)) + ((rMatA_1_8 * rMPC_Lam_h4_1) + (rMatA_2_8 * rMPC_Lam_h4_2) + (rMatA_3_8 * rMPC_Lam_h4_3) + (rMatA_4_8 * rMPC_Lam_h4_4) + (rMatA_5_8 * rMPC_Lam_h4_5) + (rMatA_6_8 * rMPC_Lam_h4_6) + (rMatA_7_8 * rMPC_Lam_h4_7) + (rMatA_8_8 * rMPC_Lam_h4_8));
IF (rMPC_X_h3_1 > rRecipeMaxDifferentialPressMbar) THEN
    rMPC_Lam_h3_1 := rMPC_Lam_h3_1 + 50.0 * (rMPC_X_h3_1 - rRecipeMaxDifferentialPressMbar);
END_IF;
(* Adjoint stage h=2 *)
rMPC_Lam_h2_1 := (2.0 * rMPC_Q_1 * (rMPC_X_h2_1 - rStateX_Ref_1)) + ((rMatA_1_1 * rMPC_Lam_h3_1) + (rMatA_2_1 * rMPC_Lam_h3_2) + (rMatA_3_1 * rMPC_Lam_h3_3) + (rMatA_4_1 * rMPC_Lam_h3_4) + (rMatA_5_1 * rMPC_Lam_h3_5) + (rMatA_6_1 * rMPC_Lam_h3_6) + (rMatA_7_1 * rMPC_Lam_h3_7) + (rMatA_8_1 * rMPC_Lam_h3_8));
rMPC_Lam_h2_2 := (2.0 * rMPC_Q_2 * (rMPC_X_h2_2 - rStateX_Ref_2)) + ((rMatA_1_2 * rMPC_Lam_h3_1) + (rMatA_2_2 * rMPC_Lam_h3_2) + (rMatA_3_2 * rMPC_Lam_h3_3) + (rMatA_4_2 * rMPC_Lam_h3_4) + (rMatA_5_2 * rMPC_Lam_h3_5) + (rMatA_6_2 * rMPC_Lam_h3_6) + (rMatA_7_2 * rMPC_Lam_h3_7) + (rMatA_8_2 * rMPC_Lam_h3_8));
rMPC_Lam_h2_3 := (2.0 * rMPC_Q_3 * (rMPC_X_h2_3 - rStateX_Ref_3)) + ((rMatA_1_3 * rMPC_Lam_h3_1) + (rMatA_2_3 * rMPC_Lam_h3_2) + (rMatA_3_3 * rMPC_Lam_h3_3) + (rMatA_4_3 * rMPC_Lam_h3_4) + (rMatA_5_3 * rMPC_Lam_h3_5) + (rMatA_6_3 * rMPC_Lam_h3_6) + (rMatA_7_3 * rMPC_Lam_h3_7) + (rMatA_8_3 * rMPC_Lam_h3_8));
rMPC_Lam_h2_4 := (2.0 * rMPC_Q_4 * (rMPC_X_h2_4 - rStateX_Ref_4)) + ((rMatA_1_4 * rMPC_Lam_h3_1) + (rMatA_2_4 * rMPC_Lam_h3_2) + (rMatA_3_4 * rMPC_Lam_h3_3) + (rMatA_4_4 * rMPC_Lam_h3_4) + (rMatA_5_4 * rMPC_Lam_h3_5) + (rMatA_6_4 * rMPC_Lam_h3_6) + (rMatA_7_4 * rMPC_Lam_h3_7) + (rMatA_8_4 * rMPC_Lam_h3_8));
rMPC_Lam_h2_5 := (2.0 * rMPC_Q_5 * (rMPC_X_h2_5 - rStateX_Ref_5)) + ((rMatA_1_5 * rMPC_Lam_h3_1) + (rMatA_2_5 * rMPC_Lam_h3_2) + (rMatA_3_5 * rMPC_Lam_h3_3) + (rMatA_4_5 * rMPC_Lam_h3_4) + (rMatA_5_5 * rMPC_Lam_h3_5) + (rMatA_6_5 * rMPC_Lam_h3_6) + (rMatA_7_5 * rMPC_Lam_h3_7) + (rMatA_8_5 * rMPC_Lam_h3_8));
rMPC_Lam_h2_6 := (2.0 * rMPC_Q_6 * (rMPC_X_h2_6 - rStateX_Ref_6)) + ((rMatA_1_6 * rMPC_Lam_h3_1) + (rMatA_2_6 * rMPC_Lam_h3_2) + (rMatA_3_6 * rMPC_Lam_h3_3) + (rMatA_4_6 * rMPC_Lam_h3_4) + (rMatA_5_6 * rMPC_Lam_h3_5) + (rMatA_6_6 * rMPC_Lam_h3_6) + (rMatA_7_6 * rMPC_Lam_h3_7) + (rMatA_8_6 * rMPC_Lam_h3_8));
rMPC_Lam_h2_7 := (2.0 * rMPC_Q_7 * (rMPC_X_h2_7 - rStateX_Ref_7)) + ((rMatA_1_7 * rMPC_Lam_h3_1) + (rMatA_2_7 * rMPC_Lam_h3_2) + (rMatA_3_7 * rMPC_Lam_h3_3) + (rMatA_4_7 * rMPC_Lam_h3_4) + (rMatA_5_7 * rMPC_Lam_h3_5) + (rMatA_6_7 * rMPC_Lam_h3_6) + (rMatA_7_7 * rMPC_Lam_h3_7) + (rMatA_8_7 * rMPC_Lam_h3_8));
rMPC_Lam_h2_8 := (2.0 * rMPC_Q_8 * (rMPC_X_h2_8 - rStateX_Ref_8)) + ((rMatA_1_8 * rMPC_Lam_h3_1) + (rMatA_2_8 * rMPC_Lam_h3_2) + (rMatA_3_8 * rMPC_Lam_h3_3) + (rMatA_4_8 * rMPC_Lam_h3_4) + (rMatA_5_8 * rMPC_Lam_h3_5) + (rMatA_6_8 * rMPC_Lam_h3_6) + (rMatA_7_8 * rMPC_Lam_h3_7) + (rMatA_8_8 * rMPC_Lam_h3_8));
IF (rMPC_X_h2_1 > rRecipeMaxDifferentialPressMbar) THEN
    rMPC_Lam_h2_1 := rMPC_Lam_h2_1 + 50.0 * (rMPC_X_h2_1 - rRecipeMaxDifferentialPressMbar);
END_IF;
(* Adjoint stage h=1 *)
rMPC_Lam_h1_1 := (2.0 * rMPC_Q_1 * (rMPC_X_h1_1 - rStateX_Ref_1)) + ((rMatA_1_1 * rMPC_Lam_h2_1) + (rMatA_2_1 * rMPC_Lam_h2_2) + (rMatA_3_1 * rMPC_Lam_h2_3) + (rMatA_4_1 * rMPC_Lam_h2_4) + (rMatA_5_1 * rMPC_Lam_h2_5) + (rMatA_6_1 * rMPC_Lam_h2_6) + (rMatA_7_1 * rMPC_Lam_h2_7) + (rMatA_8_1 * rMPC_Lam_h2_8));
rMPC_Lam_h1_2 := (2.0 * rMPC_Q_2 * (rMPC_X_h1_2 - rStateX_Ref_2)) + ((rMatA_1_2 * rMPC_Lam_h2_1) + (rMatA_2_2 * rMPC_Lam_h2_2) + (rMatA_3_2 * rMPC_Lam_h2_3) + (rMatA_4_2 * rMPC_Lam_h2_4) + (rMatA_5_2 * rMPC_Lam_h2_5) + (rMatA_6_2 * rMPC_Lam_h2_6) + (rMatA_7_2 * rMPC_Lam_h2_7) + (rMatA_8_2 * rMPC_Lam_h2_8));
rMPC_Lam_h1_3 := (2.0 * rMPC_Q_3 * (rMPC_X_h1_3 - rStateX_Ref_3)) + ((rMatA_1_3 * rMPC_Lam_h2_1) + (rMatA_2_3 * rMPC_Lam_h2_2) + (rMatA_3_3 * rMPC_Lam_h2_3) + (rMatA_4_3 * rMPC_Lam_h2_4) + (rMatA_5_3 * rMPC_Lam_h2_5) + (rMatA_6_3 * rMPC_Lam_h2_6) + (rMatA_7_3 * rMPC_Lam_h2_7) + (rMatA_8_3 * rMPC_Lam_h2_8));
rMPC_Lam_h1_4 := (2.0 * rMPC_Q_4 * (rMPC_X_h1_4 - rStateX_Ref_4)) + ((rMatA_1_4 * rMPC_Lam_h2_1) + (rMatA_2_4 * rMPC_Lam_h2_2) + (rMatA_3_4 * rMPC_Lam_h2_3) + (rMatA_4_4 * rMPC_Lam_h2_4) + (rMatA_5_4 * rMPC_Lam_h2_5) + (rMatA_6_4 * rMPC_Lam_h2_6) + (rMatA_7_4 * rMPC_Lam_h2_7) + (rMatA_8_4 * rMPC_Lam_h2_8));
rMPC_Lam_h1_5 := (2.0 * rMPC_Q_5 * (rMPC_X_h1_5 - rStateX_Ref_5)) + ((rMatA_1_5 * rMPC_Lam_h2_1) + (rMatA_2_5 * rMPC_Lam_h2_2) + (rMatA_3_5 * rMPC_Lam_h2_3) + (rMatA_4_5 * rMPC_Lam_h2_4) + (rMatA_5_5 * rMPC_Lam_h2_5) + (rMatA_6_5 * rMPC_Lam_h2_6) + (rMatA_7_5 * rMPC_Lam_h2_7) + (rMatA_8_5 * rMPC_Lam_h2_8));
rMPC_Lam_h1_6 := (2.0 * rMPC_Q_6 * (rMPC_X_h1_6 - rStateX_Ref_6)) + ((rMatA_1_6 * rMPC_Lam_h2_1) + (rMatA_2_6 * rMPC_Lam_h2_2) + (rMatA_3_6 * rMPC_Lam_h2_3) + (rMatA_4_6 * rMPC_Lam_h2_4) + (rMatA_5_6 * rMPC_Lam_h2_5) + (rMatA_6_6 * rMPC_Lam_h2_6) + (rMatA_7_6 * rMPC_Lam_h2_7) + (rMatA_8_6 * rMPC_Lam_h2_8));
rMPC_Lam_h1_7 := (2.0 * rMPC_Q_7 * (rMPC_X_h1_7 - rStateX_Ref_7)) + ((rMatA_1_7 * rMPC_Lam_h2_1) + (rMatA_2_7 * rMPC_Lam_h2_2) + (rMatA_3_7 * rMPC_Lam_h2_3) + (rMatA_4_7 * rMPC_Lam_h2_4) + (rMatA_5_7 * rMPC_Lam_h2_5) + (rMatA_6_7 * rMPC_Lam_h2_6) + (rMatA_7_7 * rMPC_Lam_h2_7) + (rMatA_8_7 * rMPC_Lam_h2_8));
rMPC_Lam_h1_8 := (2.0 * rMPC_Q_8 * (rMPC_X_h1_8 - rStateX_Ref_8)) + ((rMatA_1_8 * rMPC_Lam_h2_1) + (rMatA_2_8 * rMPC_Lam_h2_2) + (rMatA_3_8 * rMPC_Lam_h2_3) + (rMatA_4_8 * rMPC_Lam_h2_4) + (rMatA_5_8 * rMPC_Lam_h2_5) + (rMatA_6_8 * rMPC_Lam_h2_6) + (rMatA_7_8 * rMPC_Lam_h2_7) + (rMatA_8_8 * rMPC_Lam_h2_8));
IF (rMPC_X_h1_1 > rRecipeMaxDifferentialPressMbar) THEN
    rMPC_Lam_h1_1 := rMPC_Lam_h1_1 + 50.0 * (rMPC_X_h1_1 - rRecipeMaxDifferentialPressMbar);
END_IF;
(* Adjoint stage h=0 *)
rMPC_Lam_h0_1 := (2.0 * rMPC_Q_1 * (rMPC_X_h0_1 - rStateX_Ref_1)) + ((rMatA_1_1 * rMPC_Lam_h1_1) + (rMatA_2_1 * rMPC_Lam_h1_2) + (rMatA_3_1 * rMPC_Lam_h1_3) + (rMatA_4_1 * rMPC_Lam_h1_4) + (rMatA_5_1 * rMPC_Lam_h1_5) + (rMatA_6_1 * rMPC_Lam_h1_6) + (rMatA_7_1 * rMPC_Lam_h1_7) + (rMatA_8_1 * rMPC_Lam_h1_8));
rMPC_Lam_h0_2 := (2.0 * rMPC_Q_2 * (rMPC_X_h0_2 - rStateX_Ref_2)) + ((rMatA_1_2 * rMPC_Lam_h1_1) + (rMatA_2_2 * rMPC_Lam_h1_2) + (rMatA_3_2 * rMPC_Lam_h1_3) + (rMatA_4_2 * rMPC_Lam_h1_4) + (rMatA_5_2 * rMPC_Lam_h1_5) + (rMatA_6_2 * rMPC_Lam_h1_6) + (rMatA_7_2 * rMPC_Lam_h1_7) + (rMatA_8_2 * rMPC_Lam_h1_8));
rMPC_Lam_h0_3 := (2.0 * rMPC_Q_3 * (rMPC_X_h0_3 - rStateX_Ref_3)) + ((rMatA_1_3 * rMPC_Lam_h1_1) + (rMatA_2_3 * rMPC_Lam_h1_2) + (rMatA_3_3 * rMPC_Lam_h1_3) + (rMatA_4_3 * rMPC_Lam_h1_4) + (rMatA_5_3 * rMPC_Lam_h1_5) + (rMatA_6_3 * rMPC_Lam_h1_6) + (rMatA_7_3 * rMPC_Lam_h1_7) + (rMatA_8_3 * rMPC_Lam_h1_8));
rMPC_Lam_h0_4 := (2.0 * rMPC_Q_4 * (rMPC_X_h0_4 - rStateX_Ref_4)) + ((rMatA_1_4 * rMPC_Lam_h1_1) + (rMatA_2_4 * rMPC_Lam_h1_2) + (rMatA_3_4 * rMPC_Lam_h1_3) + (rMatA_4_4 * rMPC_Lam_h1_4) + (rMatA_5_4 * rMPC_Lam_h1_5) + (rMatA_6_4 * rMPC_Lam_h1_6) + (rMatA_7_4 * rMPC_Lam_h1_7) + (rMatA_8_4 * rMPC_Lam_h1_8));
rMPC_Lam_h0_5 := (2.0 * rMPC_Q_5 * (rMPC_X_h0_5 - rStateX_Ref_5)) + ((rMatA_1_5 * rMPC_Lam_h1_1) + (rMatA_2_5 * rMPC_Lam_h1_2) + (rMatA_3_5 * rMPC_Lam_h1_3) + (rMatA_4_5 * rMPC_Lam_h1_4) + (rMatA_5_5 * rMPC_Lam_h1_5) + (rMatA_6_5 * rMPC_Lam_h1_6) + (rMatA_7_5 * rMPC_Lam_h1_7) + (rMatA_8_5 * rMPC_Lam_h1_8));
rMPC_Lam_h0_6 := (2.0 * rMPC_Q_6 * (rMPC_X_h0_6 - rStateX_Ref_6)) + ((rMatA_1_6 * rMPC_Lam_h1_1) + (rMatA_2_6 * rMPC_Lam_h1_2) + (rMatA_3_6 * rMPC_Lam_h1_3) + (rMatA_4_6 * rMPC_Lam_h1_4) + (rMatA_5_6 * rMPC_Lam_h1_5) + (rMatA_6_6 * rMPC_Lam_h1_6) + (rMatA_7_6 * rMPC_Lam_h1_7) + (rMatA_8_6 * rMPC_Lam_h1_8));
rMPC_Lam_h0_7 := (2.0 * rMPC_Q_7 * (rMPC_X_h0_7 - rStateX_Ref_7)) + ((rMatA_1_7 * rMPC_Lam_h1_1) + (rMatA_2_7 * rMPC_Lam_h1_2) + (rMatA_3_7 * rMPC_Lam_h1_3) + (rMatA_4_7 * rMPC_Lam_h1_4) + (rMatA_5_7 * rMPC_Lam_h1_5) + (rMatA_6_7 * rMPC_Lam_h1_6) + (rMatA_7_7 * rMPC_Lam_h1_7) + (rMatA_8_7 * rMPC_Lam_h1_8));
rMPC_Lam_h0_8 := (2.0 * rMPC_Q_8 * (rMPC_X_h0_8 - rStateX_Ref_8)) + ((rMatA_1_8 * rMPC_Lam_h1_1) + (rMatA_2_8 * rMPC_Lam_h1_2) + (rMatA_3_8 * rMPC_Lam_h1_3) + (rMatA_4_8 * rMPC_Lam_h1_4) + (rMatA_5_8 * rMPC_Lam_h1_5) + (rMatA_6_8 * rMPC_Lam_h1_6) + (rMatA_7_8 * rMPC_Lam_h1_7) + (rMatA_8_8 * rMPC_Lam_h1_8));

(* 1D: Control Gradient Calculation & Projected Gradient Step *)
rMPC_Grad_h0_1 := (2.0 * rMPC_R_1 * (rMPC_U_h0_1 - rInputU_Ref_1)) + ((rMatB_1_1 * rMPC_Lam_h1_1) + (rMatB_2_1 * rMPC_Lam_h1_2) + (rMatB_3_1 * rMPC_Lam_h1_3) + (rMatB_4_1 * rMPC_Lam_h1_4) + (rMatB_5_1 * rMPC_Lam_h1_5) + (rMatB_6_1 * rMPC_Lam_h1_6) + (rMatB_7_1 * rMPC_Lam_h1_7) + (rMatB_8_1 * rMPC_Lam_h1_8));
rMPC_U_h0_1 := MIN(100.0, MAX(0.0, rMPC_U_h0_1 - (rMPC_StepAlpha * rMPC_Grad_h0_1)));
rMPC_Grad_h0_2 := (2.0 * rMPC_R_2 * (rMPC_U_h0_2 - rInputU_Ref_2)) + ((rMatB_1_2 * rMPC_Lam_h1_1) + (rMatB_2_2 * rMPC_Lam_h1_2) + (rMatB_3_2 * rMPC_Lam_h1_3) + (rMatB_4_2 * rMPC_Lam_h1_4) + (rMatB_5_2 * rMPC_Lam_h1_5) + (rMatB_6_2 * rMPC_Lam_h1_6) + (rMatB_7_2 * rMPC_Lam_h1_7) + (rMatB_8_2 * rMPC_Lam_h1_8));
rMPC_U_h0_2 := MIN(100.0, MAX(0.0, rMPC_U_h0_2 - (rMPC_StepAlpha * rMPC_Grad_h0_2)));
rMPC_Grad_h0_3 := (2.0 * rMPC_R_3 * (rMPC_U_h0_3 - rInputU_Ref_3)) + ((rMatB_1_3 * rMPC_Lam_h1_1) + (rMatB_2_3 * rMPC_Lam_h1_2) + (rMatB_3_3 * rMPC_Lam_h1_3) + (rMatB_4_3 * rMPC_Lam_h1_4) + (rMatB_5_3 * rMPC_Lam_h1_5) + (rMatB_6_3 * rMPC_Lam_h1_6) + (rMatB_7_3 * rMPC_Lam_h1_7) + (rMatB_8_3 * rMPC_Lam_h1_8));
rMPC_U_h0_3 := MIN(15.0, MAX(-15.0, rMPC_U_h0_3 - (rMPC_StepAlpha * rMPC_Grad_h0_3)));
rMPC_Grad_h0_4 := (2.0 * rMPC_R_4 * (rMPC_U_h0_4 - rInputU_Ref_4)) + ((rMatB_1_4 * rMPC_Lam_h1_1) + (rMatB_2_4 * rMPC_Lam_h1_2) + (rMatB_3_4 * rMPC_Lam_h1_3) + (rMatB_4_4 * rMPC_Lam_h1_4) + (rMatB_5_4 * rMPC_Lam_h1_5) + (rMatB_6_4 * rMPC_Lam_h1_6) + (rMatB_7_4 * rMPC_Lam_h1_7) + (rMatB_8_4 * rMPC_Lam_h1_8));
rMPC_U_h0_4 := MIN(4.5, MAX(0.0, rMPC_U_h0_4 - (rMPC_StepAlpha * rMPC_Grad_h0_4)));
rMPC_Grad_h0_5 := (2.0 * rMPC_R_5 * (rMPC_U_h0_5 - rInputU_Ref_5)) + ((rMatB_1_5 * rMPC_Lam_h1_1) + (rMatB_2_5 * rMPC_Lam_h1_2) + (rMatB_3_5 * rMPC_Lam_h1_3) + (rMatB_4_5 * rMPC_Lam_h1_4) + (rMatB_5_5 * rMPC_Lam_h1_5) + (rMatB_6_5 * rMPC_Lam_h1_6) + (rMatB_7_5 * rMPC_Lam_h1_7) + (rMatB_8_5 * rMPC_Lam_h1_8));
rMPC_U_h0_5 := MIN(1.0, MAX(0.0, rMPC_U_h0_5 - (rMPC_StepAlpha * rMPC_Grad_h0_5)));
rMPC_Grad_h0_6 := (2.0 * rMPC_R_6 * (rMPC_U_h0_6 - rInputU_Ref_6)) + ((rMatB_1_6 * rMPC_Lam_h1_1) + (rMatB_2_6 * rMPC_Lam_h1_2) + (rMatB_3_6 * rMPC_Lam_h1_3) + (rMatB_4_6 * rMPC_Lam_h1_4) + (rMatB_5_6 * rMPC_Lam_h1_5) + (rMatB_6_6 * rMPC_Lam_h1_6) + (rMatB_7_6 * rMPC_Lam_h1_7) + (rMatB_8_6 * rMPC_Lam_h1_8));
rMPC_U_h0_6 := MIN(100.0, MAX(0.0, rMPC_U_h0_6 - (rMPC_StepAlpha * rMPC_Grad_h0_6)));
rMPC_Grad_h0_7 := (2.0 * rMPC_R_7 * (rMPC_U_h0_7 - rInputU_Ref_7)) + ((rMatB_1_7 * rMPC_Lam_h1_1) + (rMatB_2_7 * rMPC_Lam_h1_2) + (rMatB_3_7 * rMPC_Lam_h1_3) + (rMatB_4_7 * rMPC_Lam_h1_4) + (rMatB_5_7 * rMPC_Lam_h1_5) + (rMatB_6_7 * rMPC_Lam_h1_6) + (rMatB_7_7 * rMPC_Lam_h1_7) + (rMatB_8_7 * rMPC_Lam_h1_8));
rMPC_U_h0_7 := MIN(100.0, MAX(0.0, rMPC_U_h0_7 - (rMPC_StepAlpha * rMPC_Grad_h0_7)));
rMPC_Grad_h0_8 := (2.0 * rMPC_R_8 * (rMPC_U_h0_8 - rInputU_Ref_8)) + ((rMatB_1_8 * rMPC_Lam_h1_1) + (rMatB_2_8 * rMPC_Lam_h1_2) + (rMatB_3_8 * rMPC_Lam_h1_3) + (rMatB_4_8 * rMPC_Lam_h1_4) + (rMatB_5_8 * rMPC_Lam_h1_5) + (rMatB_6_8 * rMPC_Lam_h1_6) + (rMatB_7_8 * rMPC_Lam_h1_7) + (rMatB_8_8 * rMPC_Lam_h1_8));
rMPC_U_h0_8 := MIN(100.0, MAX(0.0, rMPC_U_h0_8 - (rMPC_StepAlpha * rMPC_Grad_h0_8)));
rMPC_Grad_h1_1 := (2.0 * rMPC_R_1 * (rMPC_U_h1_1 - rInputU_Ref_1)) + ((rMatB_1_1 * rMPC_Lam_h2_1) + (rMatB_2_1 * rMPC_Lam_h2_2) + (rMatB_3_1 * rMPC_Lam_h2_3) + (rMatB_4_1 * rMPC_Lam_h2_4) + (rMatB_5_1 * rMPC_Lam_h2_5) + (rMatB_6_1 * rMPC_Lam_h2_6) + (rMatB_7_1 * rMPC_Lam_h2_7) + (rMatB_8_1 * rMPC_Lam_h2_8));
rMPC_U_h1_1 := MIN(100.0, MAX(0.0, rMPC_U_h1_1 - (rMPC_StepAlpha * rMPC_Grad_h1_1)));
rMPC_Grad_h1_2 := (2.0 * rMPC_R_2 * (rMPC_U_h1_2 - rInputU_Ref_2)) + ((rMatB_1_2 * rMPC_Lam_h2_1) + (rMatB_2_2 * rMPC_Lam_h2_2) + (rMatB_3_2 * rMPC_Lam_h2_3) + (rMatB_4_2 * rMPC_Lam_h2_4) + (rMatB_5_2 * rMPC_Lam_h2_5) + (rMatB_6_2 * rMPC_Lam_h2_6) + (rMatB_7_2 * rMPC_Lam_h2_7) + (rMatB_8_2 * rMPC_Lam_h2_8));
rMPC_U_h1_2 := MIN(100.0, MAX(0.0, rMPC_U_h1_2 - (rMPC_StepAlpha * rMPC_Grad_h1_2)));
rMPC_Grad_h1_3 := (2.0 * rMPC_R_3 * (rMPC_U_h1_3 - rInputU_Ref_3)) + ((rMatB_1_3 * rMPC_Lam_h2_1) + (rMatB_2_3 * rMPC_Lam_h2_2) + (rMatB_3_3 * rMPC_Lam_h2_3) + (rMatB_4_3 * rMPC_Lam_h2_4) + (rMatB_5_3 * rMPC_Lam_h2_5) + (rMatB_6_3 * rMPC_Lam_h2_6) + (rMatB_7_3 * rMPC_Lam_h2_7) + (rMatB_8_3 * rMPC_Lam_h2_8));
rMPC_U_h1_3 := MIN(15.0, MAX(-15.0, rMPC_U_h1_3 - (rMPC_StepAlpha * rMPC_Grad_h1_3)));
rMPC_Grad_h1_4 := (2.0 * rMPC_R_4 * (rMPC_U_h1_4 - rInputU_Ref_4)) + ((rMatB_1_4 * rMPC_Lam_h2_1) + (rMatB_2_4 * rMPC_Lam_h2_2) + (rMatB_3_4 * rMPC_Lam_h2_3) + (rMatB_4_4 * rMPC_Lam_h2_4) + (rMatB_5_4 * rMPC_Lam_h2_5) + (rMatB_6_4 * rMPC_Lam_h2_6) + (rMatB_7_4 * rMPC_Lam_h2_7) + (rMatB_8_4 * rMPC_Lam_h2_8));
rMPC_U_h1_4 := MIN(4.5, MAX(0.0, rMPC_U_h1_4 - (rMPC_StepAlpha * rMPC_Grad_h1_4)));
rMPC_Grad_h1_5 := (2.0 * rMPC_R_5 * (rMPC_U_h1_5 - rInputU_Ref_5)) + ((rMatB_1_5 * rMPC_Lam_h2_1) + (rMatB_2_5 * rMPC_Lam_h2_2) + (rMatB_3_5 * rMPC_Lam_h2_3) + (rMatB_4_5 * rMPC_Lam_h2_4) + (rMatB_5_5 * rMPC_Lam_h2_5) + (rMatB_6_5 * rMPC_Lam_h2_6) + (rMatB_7_5 * rMPC_Lam_h2_7) + (rMatB_8_5 * rMPC_Lam_h2_8));
rMPC_U_h1_5 := MIN(1.0, MAX(0.0, rMPC_U_h1_5 - (rMPC_StepAlpha * rMPC_Grad_h1_5)));
rMPC_Grad_h1_6 := (2.0 * rMPC_R_6 * (rMPC_U_h1_6 - rInputU_Ref_6)) + ((rMatB_1_6 * rMPC_Lam_h2_1) + (rMatB_2_6 * rMPC_Lam_h2_2) + (rMatB_3_6 * rMPC_Lam_h2_3) + (rMatB_4_6 * rMPC_Lam_h2_4) + (rMatB_5_6 * rMPC_Lam_h2_5) + (rMatB_6_6 * rMPC_Lam_h2_6) + (rMatB_7_6 * rMPC_Lam_h2_7) + (rMatB_8_6 * rMPC_Lam_h2_8));
rMPC_U_h1_6 := MIN(100.0, MAX(0.0, rMPC_U_h1_6 - (rMPC_StepAlpha * rMPC_Grad_h1_6)));
rMPC_Grad_h1_7 := (2.0 * rMPC_R_7 * (rMPC_U_h1_7 - rInputU_Ref_7)) + ((rMatB_1_7 * rMPC_Lam_h2_1) + (rMatB_2_7 * rMPC_Lam_h2_2) + (rMatB_3_7 * rMPC_Lam_h2_3) + (rMatB_4_7 * rMPC_Lam_h2_4) + (rMatB_5_7 * rMPC_Lam_h2_5) + (rMatB_6_7 * rMPC_Lam_h2_6) + (rMatB_7_7 * rMPC_Lam_h2_7) + (rMatB_8_7 * rMPC_Lam_h2_8));
rMPC_U_h1_7 := MIN(100.0, MAX(0.0, rMPC_U_h1_7 - (rMPC_StepAlpha * rMPC_Grad_h1_7)));
rMPC_Grad_h1_8 := (2.0 * rMPC_R_8 * (rMPC_U_h1_8 - rInputU_Ref_8)) + ((rMatB_1_8 * rMPC_Lam_h2_1) + (rMatB_2_8 * rMPC_Lam_h2_2) + (rMatB_3_8 * rMPC_Lam_h2_3) + (rMatB_4_8 * rMPC_Lam_h2_4) + (rMatB_5_8 * rMPC_Lam_h2_5) + (rMatB_6_8 * rMPC_Lam_h2_6) + (rMatB_7_8 * rMPC_Lam_h2_7) + (rMatB_8_8 * rMPC_Lam_h2_8));
rMPC_U_h1_8 := MIN(100.0, MAX(0.0, rMPC_U_h1_8 - (rMPC_StepAlpha * rMPC_Grad_h1_8)));
rMPC_Grad_h2_1 := (2.0 * rMPC_R_1 * (rMPC_U_h2_1 - rInputU_Ref_1)) + ((rMatB_1_1 * rMPC_Lam_h3_1) + (rMatB_2_1 * rMPC_Lam_h3_2) + (rMatB_3_1 * rMPC_Lam_h3_3) + (rMatB_4_1 * rMPC_Lam_h3_4) + (rMatB_5_1 * rMPC_Lam_h3_5) + (rMatB_6_1 * rMPC_Lam_h3_6) + (rMatB_7_1 * rMPC_Lam_h3_7) + (rMatB_8_1 * rMPC_Lam_h3_8));
rMPC_U_h2_1 := MIN(100.0, MAX(0.0, rMPC_U_h2_1 - (rMPC_StepAlpha * rMPC_Grad_h2_1)));
rMPC_Grad_h2_2 := (2.0 * rMPC_R_2 * (rMPC_U_h2_2 - rInputU_Ref_2)) + ((rMatB_1_2 * rMPC_Lam_h3_1) + (rMatB_2_2 * rMPC_Lam_h3_2) + (rMatB_3_2 * rMPC_Lam_h3_3) + (rMatB_4_2 * rMPC_Lam_h3_4) + (rMatB_5_2 * rMPC_Lam_h3_5) + (rMatB_6_2 * rMPC_Lam_h3_6) + (rMatB_7_2 * rMPC_Lam_h3_7) + (rMatB_8_2 * rMPC_Lam_h3_8));
rMPC_U_h2_2 := MIN(100.0, MAX(0.0, rMPC_U_h2_2 - (rMPC_StepAlpha * rMPC_Grad_h2_2)));
rMPC_Grad_h2_3 := (2.0 * rMPC_R_3 * (rMPC_U_h2_3 - rInputU_Ref_3)) + ((rMatB_1_3 * rMPC_Lam_h3_1) + (rMatB_2_3 * rMPC_Lam_h3_2) + (rMatB_3_3 * rMPC_Lam_h3_3) + (rMatB_4_3 * rMPC_Lam_h3_4) + (rMatB_5_3 * rMPC_Lam_h3_5) + (rMatB_6_3 * rMPC_Lam_h3_6) + (rMatB_7_3 * rMPC_Lam_h3_7) + (rMatB_8_3 * rMPC_Lam_h3_8));
rMPC_U_h2_3 := MIN(15.0, MAX(-15.0, rMPC_U_h2_3 - (rMPC_StepAlpha * rMPC_Grad_h2_3)));
rMPC_Grad_h2_4 := (2.0 * rMPC_R_4 * (rMPC_U_h2_4 - rInputU_Ref_4)) + ((rMatB_1_4 * rMPC_Lam_h3_1) + (rMatB_2_4 * rMPC_Lam_h3_2) + (rMatB_3_4 * rMPC_Lam_h3_3) + (rMatB_4_4 * rMPC_Lam_h3_4) + (rMatB_5_4 * rMPC_Lam_h3_5) + (rMatB_6_4 * rMPC_Lam_h3_6) + (rMatB_7_4 * rMPC_Lam_h3_7) + (rMatB_8_4 * rMPC_Lam_h3_8));
rMPC_U_h2_4 := MIN(4.5, MAX(0.0, rMPC_U_h2_4 - (rMPC_StepAlpha * rMPC_Grad_h2_4)));
rMPC_Grad_h2_5 := (2.0 * rMPC_R_5 * (rMPC_U_h2_5 - rInputU_Ref_5)) + ((rMatB_1_5 * rMPC_Lam_h3_1) + (rMatB_2_5 * rMPC_Lam_h3_2) + (rMatB_3_5 * rMPC_Lam_h3_3) + (rMatB_4_5 * rMPC_Lam_h3_4) + (rMatB_5_5 * rMPC_Lam_h3_5) + (rMatB_6_5 * rMPC_Lam_h3_6) + (rMatB_7_5 * rMPC_Lam_h3_7) + (rMatB_8_5 * rMPC_Lam_h3_8));
rMPC_U_h2_5 := MIN(1.0, MAX(0.0, rMPC_U_h2_5 - (rMPC_StepAlpha * rMPC_Grad_h2_5)));
rMPC_Grad_h2_6 := (2.0 * rMPC_R_6 * (rMPC_U_h2_6 - rInputU_Ref_6)) + ((rMatB_1_6 * rMPC_Lam_h3_1) + (rMatB_2_6 * rMPC_Lam_h3_2) + (rMatB_3_6 * rMPC_Lam_h3_3) + (rMatB_4_6 * rMPC_Lam_h3_4) + (rMatB_5_6 * rMPC_Lam_h3_5) + (rMatB_6_6 * rMPC_Lam_h3_6) + (rMatB_7_6 * rMPC_Lam_h3_7) + (rMatB_8_6 * rMPC_Lam_h3_8));
rMPC_U_h2_6 := MIN(100.0, MAX(0.0, rMPC_U_h2_6 - (rMPC_StepAlpha * rMPC_Grad_h2_6)));
rMPC_Grad_h2_7 := (2.0 * rMPC_R_7 * (rMPC_U_h2_7 - rInputU_Ref_7)) + ((rMatB_1_7 * rMPC_Lam_h3_1) + (rMatB_2_7 * rMPC_Lam_h3_2) + (rMatB_3_7 * rMPC_Lam_h3_3) + (rMatB_4_7 * rMPC_Lam_h3_4) + (rMatB_5_7 * rMPC_Lam_h3_5) + (rMatB_6_7 * rMPC_Lam_h3_6) + (rMatB_7_7 * rMPC_Lam_h3_7) + (rMatB_8_7 * rMPC_Lam_h3_8));
rMPC_U_h2_7 := MIN(100.0, MAX(0.0, rMPC_U_h2_7 - (rMPC_StepAlpha * rMPC_Grad_h2_7)));
rMPC_Grad_h2_8 := (2.0 * rMPC_R_8 * (rMPC_U_h2_8 - rInputU_Ref_8)) + ((rMatB_1_8 * rMPC_Lam_h3_1) + (rMatB_2_8 * rMPC_Lam_h3_2) + (rMatB_3_8 * rMPC_Lam_h3_3) + (rMatB_4_8 * rMPC_Lam_h3_4) + (rMatB_5_8 * rMPC_Lam_h3_5) + (rMatB_6_8 * rMPC_Lam_h3_6) + (rMatB_7_8 * rMPC_Lam_h3_7) + (rMatB_8_8 * rMPC_Lam_h3_8));
rMPC_U_h2_8 := MIN(100.0, MAX(0.0, rMPC_U_h2_8 - (rMPC_StepAlpha * rMPC_Grad_h2_8)));
rMPC_Grad_h3_1 := (2.0 * rMPC_R_1 * (rMPC_U_h3_1 - rInputU_Ref_1)) + ((rMatB_1_1 * rMPC_Lam_h4_1) + (rMatB_2_1 * rMPC_Lam_h4_2) + (rMatB_3_1 * rMPC_Lam_h4_3) + (rMatB_4_1 * rMPC_Lam_h4_4) + (rMatB_5_1 * rMPC_Lam_h4_5) + (rMatB_6_1 * rMPC_Lam_h4_6) + (rMatB_7_1 * rMPC_Lam_h4_7) + (rMatB_8_1 * rMPC_Lam_h4_8));
rMPC_U_h3_1 := MIN(100.0, MAX(0.0, rMPC_U_h3_1 - (rMPC_StepAlpha * rMPC_Grad_h3_1)));
rMPC_Grad_h3_2 := (2.0 * rMPC_R_2 * (rMPC_U_h3_2 - rInputU_Ref_2)) + ((rMatB_1_2 * rMPC_Lam_h4_1) + (rMatB_2_2 * rMPC_Lam_h4_2) + (rMatB_3_2 * rMPC_Lam_h4_3) + (rMatB_4_2 * rMPC_Lam_h4_4) + (rMatB_5_2 * rMPC_Lam_h4_5) + (rMatB_6_2 * rMPC_Lam_h4_6) + (rMatB_7_2 * rMPC_Lam_h4_7) + (rMatB_8_2 * rMPC_Lam_h4_8));
rMPC_U_h3_2 := MIN(100.0, MAX(0.0, rMPC_U_h3_2 - (rMPC_StepAlpha * rMPC_Grad_h3_2)));
rMPC_Grad_h3_3 := (2.0 * rMPC_R_3 * (rMPC_U_h3_3 - rInputU_Ref_3)) + ((rMatB_1_3 * rMPC_Lam_h4_1) + (rMatB_2_3 * rMPC_Lam_h4_2) + (rMatB_3_3 * rMPC_Lam_h4_3) + (rMatB_4_3 * rMPC_Lam_h4_4) + (rMatB_5_3 * rMPC_Lam_h4_5) + (rMatB_6_3 * rMPC_Lam_h4_6) + (rMatB_7_3 * rMPC_Lam_h4_7) + (rMatB_8_3 * rMPC_Lam_h4_8));
rMPC_U_h3_3 := MIN(15.0, MAX(-15.0, rMPC_U_h3_3 - (rMPC_StepAlpha * rMPC_Grad_h3_3)));
rMPC_Grad_h3_4 := (2.0 * rMPC_R_4 * (rMPC_U_h3_4 - rInputU_Ref_4)) + ((rMatB_1_4 * rMPC_Lam_h4_1) + (rMatB_2_4 * rMPC_Lam_h4_2) + (rMatB_3_4 * rMPC_Lam_h4_3) + (rMatB_4_4 * rMPC_Lam_h4_4) + (rMatB_5_4 * rMPC_Lam_h4_5) + (rMatB_6_4 * rMPC_Lam_h4_6) + (rMatB_7_4 * rMPC_Lam_h4_7) + (rMatB_8_4 * rMPC_Lam_h4_8));
rMPC_U_h3_4 := MIN(4.5, MAX(0.0, rMPC_U_h3_4 - (rMPC_StepAlpha * rMPC_Grad_h3_4)));
rMPC_Grad_h3_5 := (2.0 * rMPC_R_5 * (rMPC_U_h3_5 - rInputU_Ref_5)) + ((rMatB_1_5 * rMPC_Lam_h4_1) + (rMatB_2_5 * rMPC_Lam_h4_2) + (rMatB_3_5 * rMPC_Lam_h4_3) + (rMatB_4_5 * rMPC_Lam_h4_4) + (rMatB_5_5 * rMPC_Lam_h4_5) + (rMatB_6_5 * rMPC_Lam_h4_6) + (rMatB_7_5 * rMPC_Lam_h4_7) + (rMatB_8_5 * rMPC_Lam_h4_8));
rMPC_U_h3_5 := MIN(1.0, MAX(0.0, rMPC_U_h3_5 - (rMPC_StepAlpha * rMPC_Grad_h3_5)));
rMPC_Grad_h3_6 := (2.0 * rMPC_R_6 * (rMPC_U_h3_6 - rInputU_Ref_6)) + ((rMatB_1_6 * rMPC_Lam_h4_1) + (rMatB_2_6 * rMPC_Lam_h4_2) + (rMatB_3_6 * rMPC_Lam_h4_3) + (rMatB_4_6 * rMPC_Lam_h4_4) + (rMatB_5_6 * rMPC_Lam_h4_5) + (rMatB_6_6 * rMPC_Lam_h4_6) + (rMatB_7_6 * rMPC_Lam_h4_7) + (rMatB_8_6 * rMPC_Lam_h4_8));
rMPC_U_h3_6 := MIN(100.0, MAX(0.0, rMPC_U_h3_6 - (rMPC_StepAlpha * rMPC_Grad_h3_6)));
rMPC_Grad_h3_7 := (2.0 * rMPC_R_7 * (rMPC_U_h3_7 - rInputU_Ref_7)) + ((rMatB_1_7 * rMPC_Lam_h4_1) + (rMatB_2_7 * rMPC_Lam_h4_2) + (rMatB_3_7 * rMPC_Lam_h4_3) + (rMatB_4_7 * rMPC_Lam_h4_4) + (rMatB_5_7 * rMPC_Lam_h4_5) + (rMatB_6_7 * rMPC_Lam_h4_6) + (rMatB_7_7 * rMPC_Lam_h4_7) + (rMatB_8_7 * rMPC_Lam_h4_8));
rMPC_U_h3_7 := MIN(100.0, MAX(0.0, rMPC_U_h3_7 - (rMPC_StepAlpha * rMPC_Grad_h3_7)));
rMPC_Grad_h3_8 := (2.0 * rMPC_R_8 * (rMPC_U_h3_8 - rInputU_Ref_8)) + ((rMatB_1_8 * rMPC_Lam_h4_1) + (rMatB_2_8 * rMPC_Lam_h4_2) + (rMatB_3_8 * rMPC_Lam_h4_3) + (rMatB_4_8 * rMPC_Lam_h4_4) + (rMatB_5_8 * rMPC_Lam_h4_5) + (rMatB_6_8 * rMPC_Lam_h4_6) + (rMatB_7_8 * rMPC_Lam_h4_7) + (rMatB_8_8 * rMPC_Lam_h4_8));
rMPC_U_h3_8 := MIN(100.0, MAX(0.0, rMPC_U_h3_8 - (rMPC_StepAlpha * rMPC_Grad_h3_8)));
rMPC_Grad_h4_1 := (2.0 * rMPC_R_1 * (rMPC_U_h4_1 - rInputU_Ref_1)) + ((rMatB_1_1 * rMPC_Lam_h5_1) + (rMatB_2_1 * rMPC_Lam_h5_2) + (rMatB_3_1 * rMPC_Lam_h5_3) + (rMatB_4_1 * rMPC_Lam_h5_4) + (rMatB_5_1 * rMPC_Lam_h5_5) + (rMatB_6_1 * rMPC_Lam_h5_6) + (rMatB_7_1 * rMPC_Lam_h5_7) + (rMatB_8_1 * rMPC_Lam_h5_8));
rMPC_U_h4_1 := MIN(100.0, MAX(0.0, rMPC_U_h4_1 - (rMPC_StepAlpha * rMPC_Grad_h4_1)));
rMPC_Grad_h4_2 := (2.0 * rMPC_R_2 * (rMPC_U_h4_2 - rInputU_Ref_2)) + ((rMatB_1_2 * rMPC_Lam_h5_1) + (rMatB_2_2 * rMPC_Lam_h5_2) + (rMatB_3_2 * rMPC_Lam_h5_3) + (rMatB_4_2 * rMPC_Lam_h5_4) + (rMatB_5_2 * rMPC_Lam_h5_5) + (rMatB_6_2 * rMPC_Lam_h5_6) + (rMatB_7_2 * rMPC_Lam_h5_7) + (rMatB_8_2 * rMPC_Lam_h5_8));
rMPC_U_h4_2 := MIN(100.0, MAX(0.0, rMPC_U_h4_2 - (rMPC_StepAlpha * rMPC_Grad_h4_2)));
rMPC_Grad_h4_3 := (2.0 * rMPC_R_3 * (rMPC_U_h4_3 - rInputU_Ref_3)) + ((rMatB_1_3 * rMPC_Lam_h5_1) + (rMatB_2_3 * rMPC_Lam_h5_2) + (rMatB_3_3 * rMPC_Lam_h5_3) + (rMatB_4_3 * rMPC_Lam_h5_4) + (rMatB_5_3 * rMPC_Lam_h5_5) + (rMatB_6_3 * rMPC_Lam_h5_6) + (rMatB_7_3 * rMPC_Lam_h5_7) + (rMatB_8_3 * rMPC_Lam_h5_8));
rMPC_U_h4_3 := MIN(15.0, MAX(-15.0, rMPC_U_h4_3 - (rMPC_StepAlpha * rMPC_Grad_h4_3)));
rMPC_Grad_h4_4 := (2.0 * rMPC_R_4 * (rMPC_U_h4_4 - rInputU_Ref_4)) + ((rMatB_1_4 * rMPC_Lam_h5_1) + (rMatB_2_4 * rMPC_Lam_h5_2) + (rMatB_3_4 * rMPC_Lam_h5_3) + (rMatB_4_4 * rMPC_Lam_h5_4) + (rMatB_5_4 * rMPC_Lam_h5_5) + (rMatB_6_4 * rMPC_Lam_h5_6) + (rMatB_7_4 * rMPC_Lam_h5_7) + (rMatB_8_4 * rMPC_Lam_h5_8));
rMPC_U_h4_4 := MIN(4.5, MAX(0.0, rMPC_U_h4_4 - (rMPC_StepAlpha * rMPC_Grad_h4_4)));
rMPC_Grad_h4_5 := (2.0 * rMPC_R_5 * (rMPC_U_h4_5 - rInputU_Ref_5)) + ((rMatB_1_5 * rMPC_Lam_h5_1) + (rMatB_2_5 * rMPC_Lam_h5_2) + (rMatB_3_5 * rMPC_Lam_h5_3) + (rMatB_4_5 * rMPC_Lam_h5_4) + (rMatB_5_5 * rMPC_Lam_h5_5) + (rMatB_6_5 * rMPC_Lam_h5_6) + (rMatB_7_5 * rMPC_Lam_h5_7) + (rMatB_8_5 * rMPC_Lam_h5_8));
rMPC_U_h4_5 := MIN(1.0, MAX(0.0, rMPC_U_h4_5 - (rMPC_StepAlpha * rMPC_Grad_h4_5)));
rMPC_Grad_h4_6 := (2.0 * rMPC_R_6 * (rMPC_U_h4_6 - rInputU_Ref_6)) + ((rMatB_1_6 * rMPC_Lam_h5_1) + (rMatB_2_6 * rMPC_Lam_h5_2) + (rMatB_3_6 * rMPC_Lam_h5_3) + (rMatB_4_6 * rMPC_Lam_h5_4) + (rMatB_5_6 * rMPC_Lam_h5_5) + (rMatB_6_6 * rMPC_Lam_h5_6) + (rMatB_7_6 * rMPC_Lam_h5_7) + (rMatB_8_6 * rMPC_Lam_h5_8));
rMPC_U_h4_6 := MIN(100.0, MAX(0.0, rMPC_U_h4_6 - (rMPC_StepAlpha * rMPC_Grad_h4_6)));
rMPC_Grad_h4_7 := (2.0 * rMPC_R_7 * (rMPC_U_h4_7 - rInputU_Ref_7)) + ((rMatB_1_7 * rMPC_Lam_h5_1) + (rMatB_2_7 * rMPC_Lam_h5_2) + (rMatB_3_7 * rMPC_Lam_h5_3) + (rMatB_4_7 * rMPC_Lam_h5_4) + (rMatB_5_7 * rMPC_Lam_h5_5) + (rMatB_6_7 * rMPC_Lam_h5_6) + (rMatB_7_7 * rMPC_Lam_h5_7) + (rMatB_8_7 * rMPC_Lam_h5_8));
rMPC_U_h4_7 := MIN(100.0, MAX(0.0, rMPC_U_h4_7 - (rMPC_StepAlpha * rMPC_Grad_h4_7)));
rMPC_Grad_h4_8 := (2.0 * rMPC_R_8 * (rMPC_U_h4_8 - rInputU_Ref_8)) + ((rMatB_1_8 * rMPC_Lam_h5_1) + (rMatB_2_8 * rMPC_Lam_h5_2) + (rMatB_3_8 * rMPC_Lam_h5_3) + (rMatB_4_8 * rMPC_Lam_h5_4) + (rMatB_5_8 * rMPC_Lam_h5_5) + (rMatB_6_8 * rMPC_Lam_h5_6) + (rMatB_7_8 * rMPC_Lam_h5_7) + (rMatB_8_8 * rMPC_Lam_h5_8));
rMPC_U_h4_8 := MIN(100.0, MAX(0.0, rMPC_U_h4_8 - (rMPC_StepAlpha * rMPC_Grad_h4_8)));
rMPC_Grad_h5_1 := (2.0 * rMPC_R_1 * (rMPC_U_h5_1 - rInputU_Ref_1)) + ((rMatB_1_1 * rMPC_Lam_h6_1) + (rMatB_2_1 * rMPC_Lam_h6_2) + (rMatB_3_1 * rMPC_Lam_h6_3) + (rMatB_4_1 * rMPC_Lam_h6_4) + (rMatB_5_1 * rMPC_Lam_h6_5) + (rMatB_6_1 * rMPC_Lam_h6_6) + (rMatB_7_1 * rMPC_Lam_h6_7) + (rMatB_8_1 * rMPC_Lam_h6_8));
rMPC_U_h5_1 := MIN(100.0, MAX(0.0, rMPC_U_h5_1 - (rMPC_StepAlpha * rMPC_Grad_h5_1)));
rMPC_Grad_h5_2 := (2.0 * rMPC_R_2 * (rMPC_U_h5_2 - rInputU_Ref_2)) + ((rMatB_1_2 * rMPC_Lam_h6_1) + (rMatB_2_2 * rMPC_Lam_h6_2) + (rMatB_3_2 * rMPC_Lam_h6_3) + (rMatB_4_2 * rMPC_Lam_h6_4) + (rMatB_5_2 * rMPC_Lam_h6_5) + (rMatB_6_2 * rMPC_Lam_h6_6) + (rMatB_7_2 * rMPC_Lam_h6_7) + (rMatB_8_2 * rMPC_Lam_h6_8));
rMPC_U_h5_2 := MIN(100.0, MAX(0.0, rMPC_U_h5_2 - (rMPC_StepAlpha * rMPC_Grad_h5_2)));
rMPC_Grad_h5_3 := (2.0 * rMPC_R_3 * (rMPC_U_h5_3 - rInputU_Ref_3)) + ((rMatB_1_3 * rMPC_Lam_h6_1) + (rMatB_2_3 * rMPC_Lam_h6_2) + (rMatB_3_3 * rMPC_Lam_h6_3) + (rMatB_4_3 * rMPC_Lam_h6_4) + (rMatB_5_3 * rMPC_Lam_h6_5) + (rMatB_6_3 * rMPC_Lam_h6_6) + (rMatB_7_3 * rMPC_Lam_h6_7) + (rMatB_8_3 * rMPC_Lam_h6_8));
rMPC_U_h5_3 := MIN(15.0, MAX(-15.0, rMPC_U_h5_3 - (rMPC_StepAlpha * rMPC_Grad_h5_3)));
rMPC_Grad_h5_4 := (2.0 * rMPC_R_4 * (rMPC_U_h5_4 - rInputU_Ref_4)) + ((rMatB_1_4 * rMPC_Lam_h6_1) + (rMatB_2_4 * rMPC_Lam_h6_2) + (rMatB_3_4 * rMPC_Lam_h6_3) + (rMatB_4_4 * rMPC_Lam_h6_4) + (rMatB_5_4 * rMPC_Lam_h6_5) + (rMatB_6_4 * rMPC_Lam_h6_6) + (rMatB_7_4 * rMPC_Lam_h6_7) + (rMatB_8_4 * rMPC_Lam_h6_8));
rMPC_U_h5_4 := MIN(4.5, MAX(0.0, rMPC_U_h5_4 - (rMPC_StepAlpha * rMPC_Grad_h5_4)));
rMPC_Grad_h5_5 := (2.0 * rMPC_R_5 * (rMPC_U_h5_5 - rInputU_Ref_5)) + ((rMatB_1_5 * rMPC_Lam_h6_1) + (rMatB_2_5 * rMPC_Lam_h6_2) + (rMatB_3_5 * rMPC_Lam_h6_3) + (rMatB_4_5 * rMPC_Lam_h6_4) + (rMatB_5_5 * rMPC_Lam_h6_5) + (rMatB_6_5 * rMPC_Lam_h6_6) + (rMatB_7_5 * rMPC_Lam_h6_7) + (rMatB_8_5 * rMPC_Lam_h6_8));
rMPC_U_h5_5 := MIN(1.0, MAX(0.0, rMPC_U_h5_5 - (rMPC_StepAlpha * rMPC_Grad_h5_5)));
rMPC_Grad_h5_6 := (2.0 * rMPC_R_6 * (rMPC_U_h5_6 - rInputU_Ref_6)) + ((rMatB_1_6 * rMPC_Lam_h6_1) + (rMatB_2_6 * rMPC_Lam_h6_2) + (rMatB_3_6 * rMPC_Lam_h6_3) + (rMatB_4_6 * rMPC_Lam_h6_4) + (rMatB_5_6 * rMPC_Lam_h6_5) + (rMatB_6_6 * rMPC_Lam_h6_6) + (rMatB_7_6 * rMPC_Lam_h6_7) + (rMatB_8_6 * rMPC_Lam_h6_8));
rMPC_U_h5_6 := MIN(100.0, MAX(0.0, rMPC_U_h5_6 - (rMPC_StepAlpha * rMPC_Grad_h5_6)));
rMPC_Grad_h5_7 := (2.0 * rMPC_R_7 * (rMPC_U_h5_7 - rInputU_Ref_7)) + ((rMatB_1_7 * rMPC_Lam_h6_1) + (rMatB_2_7 * rMPC_Lam_h6_2) + (rMatB_3_7 * rMPC_Lam_h6_3) + (rMatB_4_7 * rMPC_Lam_h6_4) + (rMatB_5_7 * rMPC_Lam_h6_5) + (rMatB_6_7 * rMPC_Lam_h6_6) + (rMatB_7_7 * rMPC_Lam_h6_7) + (rMatB_8_7 * rMPC_Lam_h6_8));
rMPC_U_h5_7 := MIN(100.0, MAX(0.0, rMPC_U_h5_7 - (rMPC_StepAlpha * rMPC_Grad_h5_7)));
rMPC_Grad_h5_8 := (2.0 * rMPC_R_8 * (rMPC_U_h5_8 - rInputU_Ref_8)) + ((rMatB_1_8 * rMPC_Lam_h6_1) + (rMatB_2_8 * rMPC_Lam_h6_2) + (rMatB_3_8 * rMPC_Lam_h6_3) + (rMatB_4_8 * rMPC_Lam_h6_4) + (rMatB_5_8 * rMPC_Lam_h6_5) + (rMatB_6_8 * rMPC_Lam_h6_6) + (rMatB_7_8 * rMPC_Lam_h6_7) + (rMatB_8_8 * rMPC_Lam_h6_8));
rMPC_U_h5_8 := MIN(100.0, MAX(0.0, rMPC_U_h5_8 - (rMPC_StepAlpha * rMPC_Grad_h5_8)));
rMPC_Grad_h6_1 := (2.0 * rMPC_R_1 * (rMPC_U_h6_1 - rInputU_Ref_1)) + ((rMatB_1_1 * rMPC_Lam_h7_1) + (rMatB_2_1 * rMPC_Lam_h7_2) + (rMatB_3_1 * rMPC_Lam_h7_3) + (rMatB_4_1 * rMPC_Lam_h7_4) + (rMatB_5_1 * rMPC_Lam_h7_5) + (rMatB_6_1 * rMPC_Lam_h7_6) + (rMatB_7_1 * rMPC_Lam_h7_7) + (rMatB_8_1 * rMPC_Lam_h7_8));
rMPC_U_h6_1 := MIN(100.0, MAX(0.0, rMPC_U_h6_1 - (rMPC_StepAlpha * rMPC_Grad_h6_1)));
rMPC_Grad_h6_2 := (2.0 * rMPC_R_2 * (rMPC_U_h6_2 - rInputU_Ref_2)) + ((rMatB_1_2 * rMPC_Lam_h7_1) + (rMatB_2_2 * rMPC_Lam_h7_2) + (rMatB_3_2 * rMPC_Lam_h7_3) + (rMatB_4_2 * rMPC_Lam_h7_4) + (rMatB_5_2 * rMPC_Lam_h7_5) + (rMatB_6_2 * rMPC_Lam_h7_6) + (rMatB_7_2 * rMPC_Lam_h7_7) + (rMatB_8_2 * rMPC_Lam_h7_8));
rMPC_U_h6_2 := MIN(100.0, MAX(0.0, rMPC_U_h6_2 - (rMPC_StepAlpha * rMPC_Grad_h6_2)));
rMPC_Grad_h6_3 := (2.0 * rMPC_R_3 * (rMPC_U_h6_3 - rInputU_Ref_3)) + ((rMatB_1_3 * rMPC_Lam_h7_1) + (rMatB_2_3 * rMPC_Lam_h7_2) + (rMatB_3_3 * rMPC_Lam_h7_3) + (rMatB_4_3 * rMPC_Lam_h7_4) + (rMatB_5_3 * rMPC_Lam_h7_5) + (rMatB_6_3 * rMPC_Lam_h7_6) + (rMatB_7_3 * rMPC_Lam_h7_7) + (rMatB_8_3 * rMPC_Lam_h7_8));
rMPC_U_h6_3 := MIN(15.0, MAX(-15.0, rMPC_U_h6_3 - (rMPC_StepAlpha * rMPC_Grad_h6_3)));
rMPC_Grad_h6_4 := (2.0 * rMPC_R_4 * (rMPC_U_h6_4 - rInputU_Ref_4)) + ((rMatB_1_4 * rMPC_Lam_h7_1) + (rMatB_2_4 * rMPC_Lam_h7_2) + (rMatB_3_4 * rMPC_Lam_h7_3) + (rMatB_4_4 * rMPC_Lam_h7_4) + (rMatB_5_4 * rMPC_Lam_h7_5) + (rMatB_6_4 * rMPC_Lam_h7_6) + (rMatB_7_4 * rMPC_Lam_h7_7) + (rMatB_8_4 * rMPC_Lam_h7_8));
rMPC_U_h6_4 := MIN(4.5, MAX(0.0, rMPC_U_h6_4 - (rMPC_StepAlpha * rMPC_Grad_h6_4)));
rMPC_Grad_h6_5 := (2.0 * rMPC_R_5 * (rMPC_U_h6_5 - rInputU_Ref_5)) + ((rMatB_1_5 * rMPC_Lam_h7_1) + (rMatB_2_5 * rMPC_Lam_h7_2) + (rMatB_3_5 * rMPC_Lam_h7_3) + (rMatB_4_5 * rMPC_Lam_h7_4) + (rMatB_5_5 * rMPC_Lam_h7_5) + (rMatB_6_5 * rMPC_Lam_h7_6) + (rMatB_7_5 * rMPC_Lam_h7_7) + (rMatB_8_5 * rMPC_Lam_h7_8));
rMPC_U_h6_5 := MIN(1.0, MAX(0.0, rMPC_U_h6_5 - (rMPC_StepAlpha * rMPC_Grad_h6_5)));
rMPC_Grad_h6_6 := (2.0 * rMPC_R_6 * (rMPC_U_h6_6 - rInputU_Ref_6)) + ((rMatB_1_6 * rMPC_Lam_h7_1) + (rMatB_2_6 * rMPC_Lam_h7_2) + (rMatB_3_6 * rMPC_Lam_h7_3) + (rMatB_4_6 * rMPC_Lam_h7_4) + (rMatB_5_6 * rMPC_Lam_h7_5) + (rMatB_6_6 * rMPC_Lam_h7_6) + (rMatB_7_6 * rMPC_Lam_h7_7) + (rMatB_8_6 * rMPC_Lam_h7_8));
rMPC_U_h6_6 := MIN(100.0, MAX(0.0, rMPC_U_h6_6 - (rMPC_StepAlpha * rMPC_Grad_h6_6)));
rMPC_Grad_h6_7 := (2.0 * rMPC_R_7 * (rMPC_U_h6_7 - rInputU_Ref_7)) + ((rMatB_1_7 * rMPC_Lam_h7_1) + (rMatB_2_7 * rMPC_Lam_h7_2) + (rMatB_3_7 * rMPC_Lam_h7_3) + (rMatB_4_7 * rMPC_Lam_h7_4) + (rMatB_5_7 * rMPC_Lam_h7_5) + (rMatB_6_7 * rMPC_Lam_h7_6) + (rMatB_7_7 * rMPC_Lam_h7_7) + (rMatB_8_7 * rMPC_Lam_h7_8));
rMPC_U_h6_7 := MIN(100.0, MAX(0.0, rMPC_U_h6_7 - (rMPC_StepAlpha * rMPC_Grad_h6_7)));
rMPC_Grad_h6_8 := (2.0 * rMPC_R_8 * (rMPC_U_h6_8 - rInputU_Ref_8)) + ((rMatB_1_8 * rMPC_Lam_h7_1) + (rMatB_2_8 * rMPC_Lam_h7_2) + (rMatB_3_8 * rMPC_Lam_h7_3) + (rMatB_4_8 * rMPC_Lam_h7_4) + (rMatB_5_8 * rMPC_Lam_h7_5) + (rMatB_6_8 * rMPC_Lam_h7_6) + (rMatB_7_8 * rMPC_Lam_h7_7) + (rMatB_8_8 * rMPC_Lam_h7_8));
rMPC_U_h6_8 := MIN(100.0, MAX(0.0, rMPC_U_h6_8 - (rMPC_StepAlpha * rMPC_Grad_h6_8)));
rMPC_Grad_h7_1 := (2.0 * rMPC_R_1 * (rMPC_U_h7_1 - rInputU_Ref_1)) + ((rMatB_1_1 * rMPC_Lam_h8_1) + (rMatB_2_1 * rMPC_Lam_h8_2) + (rMatB_3_1 * rMPC_Lam_h8_3) + (rMatB_4_1 * rMPC_Lam_h8_4) + (rMatB_5_1 * rMPC_Lam_h8_5) + (rMatB_6_1 * rMPC_Lam_h8_6) + (rMatB_7_1 * rMPC_Lam_h8_7) + (rMatB_8_1 * rMPC_Lam_h8_8));
rMPC_U_h7_1 := MIN(100.0, MAX(0.0, rMPC_U_h7_1 - (rMPC_StepAlpha * rMPC_Grad_h7_1)));
rMPC_Grad_h7_2 := (2.0 * rMPC_R_2 * (rMPC_U_h7_2 - rInputU_Ref_2)) + ((rMatB_1_2 * rMPC_Lam_h8_1) + (rMatB_2_2 * rMPC_Lam_h8_2) + (rMatB_3_2 * rMPC_Lam_h8_3) + (rMatB_4_2 * rMPC_Lam_h8_4) + (rMatB_5_2 * rMPC_Lam_h8_5) + (rMatB_6_2 * rMPC_Lam_h8_6) + (rMatB_7_2 * rMPC_Lam_h8_7) + (rMatB_8_2 * rMPC_Lam_h8_8));
rMPC_U_h7_2 := MIN(100.0, MAX(0.0, rMPC_U_h7_2 - (rMPC_StepAlpha * rMPC_Grad_h7_2)));
rMPC_Grad_h7_3 := (2.0 * rMPC_R_3 * (rMPC_U_h7_3 - rInputU_Ref_3)) + ((rMatB_1_3 * rMPC_Lam_h8_1) + (rMatB_2_3 * rMPC_Lam_h8_2) + (rMatB_3_3 * rMPC_Lam_h8_3) + (rMatB_4_3 * rMPC_Lam_h8_4) + (rMatB_5_3 * rMPC_Lam_h8_5) + (rMatB_6_3 * rMPC_Lam_h8_6) + (rMatB_7_3 * rMPC_Lam_h8_7) + (rMatB_8_3 * rMPC_Lam_h8_8));
rMPC_U_h7_3 := MIN(15.0, MAX(-15.0, rMPC_U_h7_3 - (rMPC_StepAlpha * rMPC_Grad_h7_3)));
rMPC_Grad_h7_4 := (2.0 * rMPC_R_4 * (rMPC_U_h7_4 - rInputU_Ref_4)) + ((rMatB_1_4 * rMPC_Lam_h8_1) + (rMatB_2_4 * rMPC_Lam_h8_2) + (rMatB_3_4 * rMPC_Lam_h8_3) + (rMatB_4_4 * rMPC_Lam_h8_4) + (rMatB_5_4 * rMPC_Lam_h8_5) + (rMatB_6_4 * rMPC_Lam_h8_6) + (rMatB_7_4 * rMPC_Lam_h8_7) + (rMatB_8_4 * rMPC_Lam_h8_8));
rMPC_U_h7_4 := MIN(4.5, MAX(0.0, rMPC_U_h7_4 - (rMPC_StepAlpha * rMPC_Grad_h7_4)));
rMPC_Grad_h7_5 := (2.0 * rMPC_R_5 * (rMPC_U_h7_5 - rInputU_Ref_5)) + ((rMatB_1_5 * rMPC_Lam_h8_1) + (rMatB_2_5 * rMPC_Lam_h8_2) + (rMatB_3_5 * rMPC_Lam_h8_3) + (rMatB_4_5 * rMPC_Lam_h8_4) + (rMatB_5_5 * rMPC_Lam_h8_5) + (rMatB_6_5 * rMPC_Lam_h8_6) + (rMatB_7_5 * rMPC_Lam_h8_7) + (rMatB_8_5 * rMPC_Lam_h8_8));
rMPC_U_h7_5 := MIN(1.0, MAX(0.0, rMPC_U_h7_5 - (rMPC_StepAlpha * rMPC_Grad_h7_5)));
rMPC_Grad_h7_6 := (2.0 * rMPC_R_6 * (rMPC_U_h7_6 - rInputU_Ref_6)) + ((rMatB_1_6 * rMPC_Lam_h8_1) + (rMatB_2_6 * rMPC_Lam_h8_2) + (rMatB_3_6 * rMPC_Lam_h8_3) + (rMatB_4_6 * rMPC_Lam_h8_4) + (rMatB_5_6 * rMPC_Lam_h8_5) + (rMatB_6_6 * rMPC_Lam_h8_6) + (rMatB_7_6 * rMPC_Lam_h8_7) + (rMatB_8_6 * rMPC_Lam_h8_8));
rMPC_U_h7_6 := MIN(100.0, MAX(0.0, rMPC_U_h7_6 - (rMPC_StepAlpha * rMPC_Grad_h7_6)));
rMPC_Grad_h7_7 := (2.0 * rMPC_R_7 * (rMPC_U_h7_7 - rInputU_Ref_7)) + ((rMatB_1_7 * rMPC_Lam_h8_1) + (rMatB_2_7 * rMPC_Lam_h8_2) + (rMatB_3_7 * rMPC_Lam_h8_3) + (rMatB_4_7 * rMPC_Lam_h8_4) + (rMatB_5_7 * rMPC_Lam_h8_5) + (rMatB_6_7 * rMPC_Lam_h8_6) + (rMatB_7_7 * rMPC_Lam_h8_7) + (rMatB_8_7 * rMPC_Lam_h8_8));
rMPC_U_h7_7 := MIN(100.0, MAX(0.0, rMPC_U_h7_7 - (rMPC_StepAlpha * rMPC_Grad_h7_7)));
rMPC_Grad_h7_8 := (2.0 * rMPC_R_8 * (rMPC_U_h7_8 - rInputU_Ref_8)) + ((rMatB_1_8 * rMPC_Lam_h8_1) + (rMatB_2_8 * rMPC_Lam_h8_2) + (rMatB_3_8 * rMPC_Lam_h8_3) + (rMatB_4_8 * rMPC_Lam_h8_4) + (rMatB_5_8 * rMPC_Lam_h8_5) + (rMatB_6_8 * rMPC_Lam_h8_6) + (rMatB_7_8 * rMPC_Lam_h8_7) + (rMatB_8_8 * rMPC_Lam_h8_8));
rMPC_U_h7_8 := MIN(100.0, MAX(0.0, rMPC_U_h7_8 - (rMPC_StepAlpha * rMPC_Grad_h7_8)));

(* -------------------------------------------------------------------------------------------------------------------- *)
(* MPC Unrolled Projected Gradient Descent (PGD) Iteration 2 of 2 *)
(* -------------------------------------------------------------------------------------------------------------------- *)
(* 2A: Forward State Prediction Rollout h = 0 -> 8 *)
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

(* 2B: Unrolled Quadratic Objective Cost Evaluation J(X, U) + dP Anti-Collapse Barrier *)
rMPC_TotalCost := 0.0;
rMPC_BarrierPenalty := 0.0;
rMPC_TotalCost := rMPC_TotalCost + ((rMPC_Q_1 * (rMPC_X_h0_1 - rStateX_Ref_1) * (rMPC_X_h0_1 - rStateX_Ref_1)) + (rMPC_Q_2 * (rMPC_X_h0_2 - rStateX_Ref_2) * (rMPC_X_h0_2 - rStateX_Ref_2)) + (rMPC_Q_3 * (rMPC_X_h0_3 - rStateX_Ref_3) * (rMPC_X_h0_3 - rStateX_Ref_3)) + (rMPC_Q_4 * (rMPC_X_h0_4 - rStateX_Ref_4) * (rMPC_X_h0_4 - rStateX_Ref_4)) + (rMPC_Q_5 * (rMPC_X_h0_5 - rStateX_Ref_5) * (rMPC_X_h0_5 - rStateX_Ref_5)) + (rMPC_Q_6 * (rMPC_X_h0_6 - rStateX_Ref_6) * (rMPC_X_h0_6 - rStateX_Ref_6)) + (rMPC_Q_7 * (rMPC_X_h0_7 - rStateX_Ref_7) * (rMPC_X_h0_7 - rStateX_Ref_7)) + (rMPC_Q_8 * (rMPC_X_h0_8 - rStateX_Ref_8) * (rMPC_X_h0_8 - rStateX_Ref_8))) + ((rMPC_R_1 * (rMPC_U_h0_1 - rInputU_Ref_1) * (rMPC_U_h0_1 - rInputU_Ref_1)) + (rMPC_R_2 * (rMPC_U_h0_2 - rInputU_Ref_2) * (rMPC_U_h0_2 - rInputU_Ref_2)) + (rMPC_R_3 * (rMPC_U_h0_3 - rInputU_Ref_3) * (rMPC_U_h0_3 - rInputU_Ref_3)) + (rMPC_R_4 * (rMPC_U_h0_4 - rInputU_Ref_4) * (rMPC_U_h0_4 - rInputU_Ref_4)) + (rMPC_R_5 * (rMPC_U_h0_5 - rInputU_Ref_5) * (rMPC_U_h0_5 - rInputU_Ref_5)) + (rMPC_R_6 * (rMPC_U_h0_6 - rInputU_Ref_6) * (rMPC_U_h0_6 - rInputU_Ref_6)) + (rMPC_R_7 * (rMPC_U_h0_7 - rInputU_Ref_7) * (rMPC_U_h0_7 - rInputU_Ref_7)) + (rMPC_R_8 * (rMPC_U_h0_8 - rInputU_Ref_8) * (rMPC_U_h0_8 - rInputU_Ref_8)));
IF (rMPC_X_h1_1 > rRecipeMaxDifferentialPressMbar) THEN
    rMPC_BarrierPenalty := rMPC_BarrierPenalty + 25.0 * (rMPC_X_h1_1 - rRecipeMaxDifferentialPressMbar) * (rMPC_X_h1_1 - rRecipeMaxDifferentialPressMbar);
END_IF;
rMPC_TotalCost := rMPC_TotalCost + ((rMPC_Q_1 * (rMPC_X_h1_1 - rStateX_Ref_1) * (rMPC_X_h1_1 - rStateX_Ref_1)) + (rMPC_Q_2 * (rMPC_X_h1_2 - rStateX_Ref_2) * (rMPC_X_h1_2 - rStateX_Ref_2)) + (rMPC_Q_3 * (rMPC_X_h1_3 - rStateX_Ref_3) * (rMPC_X_h1_3 - rStateX_Ref_3)) + (rMPC_Q_4 * (rMPC_X_h1_4 - rStateX_Ref_4) * (rMPC_X_h1_4 - rStateX_Ref_4)) + (rMPC_Q_5 * (rMPC_X_h1_5 - rStateX_Ref_5) * (rMPC_X_h1_5 - rStateX_Ref_5)) + (rMPC_Q_6 * (rMPC_X_h1_6 - rStateX_Ref_6) * (rMPC_X_h1_6 - rStateX_Ref_6)) + (rMPC_Q_7 * (rMPC_X_h1_7 - rStateX_Ref_7) * (rMPC_X_h1_7 - rStateX_Ref_7)) + (rMPC_Q_8 * (rMPC_X_h1_8 - rStateX_Ref_8) * (rMPC_X_h1_8 - rStateX_Ref_8))) + ((rMPC_R_1 * (rMPC_U_h1_1 - rInputU_Ref_1) * (rMPC_U_h1_1 - rInputU_Ref_1)) + (rMPC_R_2 * (rMPC_U_h1_2 - rInputU_Ref_2) * (rMPC_U_h1_2 - rInputU_Ref_2)) + (rMPC_R_3 * (rMPC_U_h1_3 - rInputU_Ref_3) * (rMPC_U_h1_3 - rInputU_Ref_3)) + (rMPC_R_4 * (rMPC_U_h1_4 - rInputU_Ref_4) * (rMPC_U_h1_4 - rInputU_Ref_4)) + (rMPC_R_5 * (rMPC_U_h1_5 - rInputU_Ref_5) * (rMPC_U_h1_5 - rInputU_Ref_5)) + (rMPC_R_6 * (rMPC_U_h1_6 - rInputU_Ref_6) * (rMPC_U_h1_6 - rInputU_Ref_6)) + (rMPC_R_7 * (rMPC_U_h1_7 - rInputU_Ref_7) * (rMPC_U_h1_7 - rInputU_Ref_7)) + (rMPC_R_8 * (rMPC_U_h1_8 - rInputU_Ref_8) * (rMPC_U_h1_8 - rInputU_Ref_8)));
IF (rMPC_X_h2_1 > rRecipeMaxDifferentialPressMbar) THEN
    rMPC_BarrierPenalty := rMPC_BarrierPenalty + 25.0 * (rMPC_X_h2_1 - rRecipeMaxDifferentialPressMbar) * (rMPC_X_h2_1 - rRecipeMaxDifferentialPressMbar);
END_IF;
rMPC_TotalCost := rMPC_TotalCost + ((rMPC_Q_1 * (rMPC_X_h2_1 - rStateX_Ref_1) * (rMPC_X_h2_1 - rStateX_Ref_1)) + (rMPC_Q_2 * (rMPC_X_h2_2 - rStateX_Ref_2) * (rMPC_X_h2_2 - rStateX_Ref_2)) + (rMPC_Q_3 * (rMPC_X_h2_3 - rStateX_Ref_3) * (rMPC_X_h2_3 - rStateX_Ref_3)) + (rMPC_Q_4 * (rMPC_X_h2_4 - rStateX_Ref_4) * (rMPC_X_h2_4 - rStateX_Ref_4)) + (rMPC_Q_5 * (rMPC_X_h2_5 - rStateX_Ref_5) * (rMPC_X_h2_5 - rStateX_Ref_5)) + (rMPC_Q_6 * (rMPC_X_h2_6 - rStateX_Ref_6) * (rMPC_X_h2_6 - rStateX_Ref_6)) + (rMPC_Q_7 * (rMPC_X_h2_7 - rStateX_Ref_7) * (rMPC_X_h2_7 - rStateX_Ref_7)) + (rMPC_Q_8 * (rMPC_X_h2_8 - rStateX_Ref_8) * (rMPC_X_h2_8 - rStateX_Ref_8))) + ((rMPC_R_1 * (rMPC_U_h2_1 - rInputU_Ref_1) * (rMPC_U_h2_1 - rInputU_Ref_1)) + (rMPC_R_2 * (rMPC_U_h2_2 - rInputU_Ref_2) * (rMPC_U_h2_2 - rInputU_Ref_2)) + (rMPC_R_3 * (rMPC_U_h2_3 - rInputU_Ref_3) * (rMPC_U_h2_3 - rInputU_Ref_3)) + (rMPC_R_4 * (rMPC_U_h2_4 - rInputU_Ref_4) * (rMPC_U_h2_4 - rInputU_Ref_4)) + (rMPC_R_5 * (rMPC_U_h2_5 - rInputU_Ref_5) * (rMPC_U_h2_5 - rInputU_Ref_5)) + (rMPC_R_6 * (rMPC_U_h2_6 - rInputU_Ref_6) * (rMPC_U_h2_6 - rInputU_Ref_6)) + (rMPC_R_7 * (rMPC_U_h2_7 - rInputU_Ref_7) * (rMPC_U_h2_7 - rInputU_Ref_7)) + (rMPC_R_8 * (rMPC_U_h2_8 - rInputU_Ref_8) * (rMPC_U_h2_8 - rInputU_Ref_8)));
IF (rMPC_X_h3_1 > rRecipeMaxDifferentialPressMbar) THEN
    rMPC_BarrierPenalty := rMPC_BarrierPenalty + 25.0 * (rMPC_X_h3_1 - rRecipeMaxDifferentialPressMbar) * (rMPC_X_h3_1 - rRecipeMaxDifferentialPressMbar);
END_IF;
rMPC_TotalCost := rMPC_TotalCost + ((rMPC_Q_1 * (rMPC_X_h3_1 - rStateX_Ref_1) * (rMPC_X_h3_1 - rStateX_Ref_1)) + (rMPC_Q_2 * (rMPC_X_h3_2 - rStateX_Ref_2) * (rMPC_X_h3_2 - rStateX_Ref_2)) + (rMPC_Q_3 * (rMPC_X_h3_3 - rStateX_Ref_3) * (rMPC_X_h3_3 - rStateX_Ref_3)) + (rMPC_Q_4 * (rMPC_X_h3_4 - rStateX_Ref_4) * (rMPC_X_h3_4 - rStateX_Ref_4)) + (rMPC_Q_5 * (rMPC_X_h3_5 - rStateX_Ref_5) * (rMPC_X_h3_5 - rStateX_Ref_5)) + (rMPC_Q_6 * (rMPC_X_h3_6 - rStateX_Ref_6) * (rMPC_X_h3_6 - rStateX_Ref_6)) + (rMPC_Q_7 * (rMPC_X_h3_7 - rStateX_Ref_7) * (rMPC_X_h3_7 - rStateX_Ref_7)) + (rMPC_Q_8 * (rMPC_X_h3_8 - rStateX_Ref_8) * (rMPC_X_h3_8 - rStateX_Ref_8))) + ((rMPC_R_1 * (rMPC_U_h3_1 - rInputU_Ref_1) * (rMPC_U_h3_1 - rInputU_Ref_1)) + (rMPC_R_2 * (rMPC_U_h3_2 - rInputU_Ref_2) * (rMPC_U_h3_2 - rInputU_Ref_2)) + (rMPC_R_3 * (rMPC_U_h3_3 - rInputU_Ref_3) * (rMPC_U_h3_3 - rInputU_Ref_3)) + (rMPC_R_4 * (rMPC_U_h3_4 - rInputU_Ref_4) * (rMPC_U_h3_4 - rInputU_Ref_4)) + (rMPC_R_5 * (rMPC_U_h3_5 - rInputU_Ref_5) * (rMPC_U_h3_5 - rInputU_Ref_5)) + (rMPC_R_6 * (rMPC_U_h3_6 - rInputU_Ref_6) * (rMPC_U_h3_6 - rInputU_Ref_6)) + (rMPC_R_7 * (rMPC_U_h3_7 - rInputU_Ref_7) * (rMPC_U_h3_7 - rInputU_Ref_7)) + (rMPC_R_8 * (rMPC_U_h3_8 - rInputU_Ref_8) * (rMPC_U_h3_8 - rInputU_Ref_8)));
IF (rMPC_X_h4_1 > rRecipeMaxDifferentialPressMbar) THEN
    rMPC_BarrierPenalty := rMPC_BarrierPenalty + 25.0 * (rMPC_X_h4_1 - rRecipeMaxDifferentialPressMbar) * (rMPC_X_h4_1 - rRecipeMaxDifferentialPressMbar);
END_IF;
rMPC_TotalCost := rMPC_TotalCost + ((rMPC_Q_1 * (rMPC_X_h4_1 - rStateX_Ref_1) * (rMPC_X_h4_1 - rStateX_Ref_1)) + (rMPC_Q_2 * (rMPC_X_h4_2 - rStateX_Ref_2) * (rMPC_X_h4_2 - rStateX_Ref_2)) + (rMPC_Q_3 * (rMPC_X_h4_3 - rStateX_Ref_3) * (rMPC_X_h4_3 - rStateX_Ref_3)) + (rMPC_Q_4 * (rMPC_X_h4_4 - rStateX_Ref_4) * (rMPC_X_h4_4 - rStateX_Ref_4)) + (rMPC_Q_5 * (rMPC_X_h4_5 - rStateX_Ref_5) * (rMPC_X_h4_5 - rStateX_Ref_5)) + (rMPC_Q_6 * (rMPC_X_h4_6 - rStateX_Ref_6) * (rMPC_X_h4_6 - rStateX_Ref_6)) + (rMPC_Q_7 * (rMPC_X_h4_7 - rStateX_Ref_7) * (rMPC_X_h4_7 - rStateX_Ref_7)) + (rMPC_Q_8 * (rMPC_X_h4_8 - rStateX_Ref_8) * (rMPC_X_h4_8 - rStateX_Ref_8))) + ((rMPC_R_1 * (rMPC_U_h4_1 - rInputU_Ref_1) * (rMPC_U_h4_1 - rInputU_Ref_1)) + (rMPC_R_2 * (rMPC_U_h4_2 - rInputU_Ref_2) * (rMPC_U_h4_2 - rInputU_Ref_2)) + (rMPC_R_3 * (rMPC_U_h4_3 - rInputU_Ref_3) * (rMPC_U_h4_3 - rInputU_Ref_3)) + (rMPC_R_4 * (rMPC_U_h4_4 - rInputU_Ref_4) * (rMPC_U_h4_4 - rInputU_Ref_4)) + (rMPC_R_5 * (rMPC_U_h4_5 - rInputU_Ref_5) * (rMPC_U_h4_5 - rInputU_Ref_5)) + (rMPC_R_6 * (rMPC_U_h4_6 - rInputU_Ref_6) * (rMPC_U_h4_6 - rInputU_Ref_6)) + (rMPC_R_7 * (rMPC_U_h4_7 - rInputU_Ref_7) * (rMPC_U_h4_7 - rInputU_Ref_7)) + (rMPC_R_8 * (rMPC_U_h4_8 - rInputU_Ref_8) * (rMPC_U_h4_8 - rInputU_Ref_8)));
IF (rMPC_X_h5_1 > rRecipeMaxDifferentialPressMbar) THEN
    rMPC_BarrierPenalty := rMPC_BarrierPenalty + 25.0 * (rMPC_X_h5_1 - rRecipeMaxDifferentialPressMbar) * (rMPC_X_h5_1 - rRecipeMaxDifferentialPressMbar);
END_IF;
rMPC_TotalCost := rMPC_TotalCost + ((rMPC_Q_1 * (rMPC_X_h5_1 - rStateX_Ref_1) * (rMPC_X_h5_1 - rStateX_Ref_1)) + (rMPC_Q_2 * (rMPC_X_h5_2 - rStateX_Ref_2) * (rMPC_X_h5_2 - rStateX_Ref_2)) + (rMPC_Q_3 * (rMPC_X_h5_3 - rStateX_Ref_3) * (rMPC_X_h5_3 - rStateX_Ref_3)) + (rMPC_Q_4 * (rMPC_X_h5_4 - rStateX_Ref_4) * (rMPC_X_h5_4 - rStateX_Ref_4)) + (rMPC_Q_5 * (rMPC_X_h5_5 - rStateX_Ref_5) * (rMPC_X_h5_5 - rStateX_Ref_5)) + (rMPC_Q_6 * (rMPC_X_h5_6 - rStateX_Ref_6) * (rMPC_X_h5_6 - rStateX_Ref_6)) + (rMPC_Q_7 * (rMPC_X_h5_7 - rStateX_Ref_7) * (rMPC_X_h5_7 - rStateX_Ref_7)) + (rMPC_Q_8 * (rMPC_X_h5_8 - rStateX_Ref_8) * (rMPC_X_h5_8 - rStateX_Ref_8))) + ((rMPC_R_1 * (rMPC_U_h5_1 - rInputU_Ref_1) * (rMPC_U_h5_1 - rInputU_Ref_1)) + (rMPC_R_2 * (rMPC_U_h5_2 - rInputU_Ref_2) * (rMPC_U_h5_2 - rInputU_Ref_2)) + (rMPC_R_3 * (rMPC_U_h5_3 - rInputU_Ref_3) * (rMPC_U_h5_3 - rInputU_Ref_3)) + (rMPC_R_4 * (rMPC_U_h5_4 - rInputU_Ref_4) * (rMPC_U_h5_4 - rInputU_Ref_4)) + (rMPC_R_5 * (rMPC_U_h5_5 - rInputU_Ref_5) * (rMPC_U_h5_5 - rInputU_Ref_5)) + (rMPC_R_6 * (rMPC_U_h5_6 - rInputU_Ref_6) * (rMPC_U_h5_6 - rInputU_Ref_6)) + (rMPC_R_7 * (rMPC_U_h5_7 - rInputU_Ref_7) * (rMPC_U_h5_7 - rInputU_Ref_7)) + (rMPC_R_8 * (rMPC_U_h5_8 - rInputU_Ref_8) * (rMPC_U_h5_8 - rInputU_Ref_8)));
IF (rMPC_X_h6_1 > rRecipeMaxDifferentialPressMbar) THEN
    rMPC_BarrierPenalty := rMPC_BarrierPenalty + 25.0 * (rMPC_X_h6_1 - rRecipeMaxDifferentialPressMbar) * (rMPC_X_h6_1 - rRecipeMaxDifferentialPressMbar);
END_IF;
rMPC_TotalCost := rMPC_TotalCost + ((rMPC_Q_1 * (rMPC_X_h6_1 - rStateX_Ref_1) * (rMPC_X_h6_1 - rStateX_Ref_1)) + (rMPC_Q_2 * (rMPC_X_h6_2 - rStateX_Ref_2) * (rMPC_X_h6_2 - rStateX_Ref_2)) + (rMPC_Q_3 * (rMPC_X_h6_3 - rStateX_Ref_3) * (rMPC_X_h6_3 - rStateX_Ref_3)) + (rMPC_Q_4 * (rMPC_X_h6_4 - rStateX_Ref_4) * (rMPC_X_h6_4 - rStateX_Ref_4)) + (rMPC_Q_5 * (rMPC_X_h6_5 - rStateX_Ref_5) * (rMPC_X_h6_5 - rStateX_Ref_5)) + (rMPC_Q_6 * (rMPC_X_h6_6 - rStateX_Ref_6) * (rMPC_X_h6_6 - rStateX_Ref_6)) + (rMPC_Q_7 * (rMPC_X_h6_7 - rStateX_Ref_7) * (rMPC_X_h6_7 - rStateX_Ref_7)) + (rMPC_Q_8 * (rMPC_X_h6_8 - rStateX_Ref_8) * (rMPC_X_h6_8 - rStateX_Ref_8))) + ((rMPC_R_1 * (rMPC_U_h6_1 - rInputU_Ref_1) * (rMPC_U_h6_1 - rInputU_Ref_1)) + (rMPC_R_2 * (rMPC_U_h6_2 - rInputU_Ref_2) * (rMPC_U_h6_2 - rInputU_Ref_2)) + (rMPC_R_3 * (rMPC_U_h6_3 - rInputU_Ref_3) * (rMPC_U_h6_3 - rInputU_Ref_3)) + (rMPC_R_4 * (rMPC_U_h6_4 - rInputU_Ref_4) * (rMPC_U_h6_4 - rInputU_Ref_4)) + (rMPC_R_5 * (rMPC_U_h6_5 - rInputU_Ref_5) * (rMPC_U_h6_5 - rInputU_Ref_5)) + (rMPC_R_6 * (rMPC_U_h6_6 - rInputU_Ref_6) * (rMPC_U_h6_6 - rInputU_Ref_6)) + (rMPC_R_7 * (rMPC_U_h6_7 - rInputU_Ref_7) * (rMPC_U_h6_7 - rInputU_Ref_7)) + (rMPC_R_8 * (rMPC_U_h6_8 - rInputU_Ref_8) * (rMPC_U_h6_8 - rInputU_Ref_8)));
IF (rMPC_X_h7_1 > rRecipeMaxDifferentialPressMbar) THEN
    rMPC_BarrierPenalty := rMPC_BarrierPenalty + 25.0 * (rMPC_X_h7_1 - rRecipeMaxDifferentialPressMbar) * (rMPC_X_h7_1 - rRecipeMaxDifferentialPressMbar);
END_IF;
rMPC_TotalCost := rMPC_TotalCost + ((rMPC_Q_1 * (rMPC_X_h7_1 - rStateX_Ref_1) * (rMPC_X_h7_1 - rStateX_Ref_1)) + (rMPC_Q_2 * (rMPC_X_h7_2 - rStateX_Ref_2) * (rMPC_X_h7_2 - rStateX_Ref_2)) + (rMPC_Q_3 * (rMPC_X_h7_3 - rStateX_Ref_3) * (rMPC_X_h7_3 - rStateX_Ref_3)) + (rMPC_Q_4 * (rMPC_X_h7_4 - rStateX_Ref_4) * (rMPC_X_h7_4 - rStateX_Ref_4)) + (rMPC_Q_5 * (rMPC_X_h7_5 - rStateX_Ref_5) * (rMPC_X_h7_5 - rStateX_Ref_5)) + (rMPC_Q_6 * (rMPC_X_h7_6 - rStateX_Ref_6) * (rMPC_X_h7_6 - rStateX_Ref_6)) + (rMPC_Q_7 * (rMPC_X_h7_7 - rStateX_Ref_7) * (rMPC_X_h7_7 - rStateX_Ref_7)) + (rMPC_Q_8 * (rMPC_X_h7_8 - rStateX_Ref_8) * (rMPC_X_h7_8 - rStateX_Ref_8))) + ((rMPC_R_1 * (rMPC_U_h7_1 - rInputU_Ref_1) * (rMPC_U_h7_1 - rInputU_Ref_1)) + (rMPC_R_2 * (rMPC_U_h7_2 - rInputU_Ref_2) * (rMPC_U_h7_2 - rInputU_Ref_2)) + (rMPC_R_3 * (rMPC_U_h7_3 - rInputU_Ref_3) * (rMPC_U_h7_3 - rInputU_Ref_3)) + (rMPC_R_4 * (rMPC_U_h7_4 - rInputU_Ref_4) * (rMPC_U_h7_4 - rInputU_Ref_4)) + (rMPC_R_5 * (rMPC_U_h7_5 - rInputU_Ref_5) * (rMPC_U_h7_5 - rInputU_Ref_5)) + (rMPC_R_6 * (rMPC_U_h7_6 - rInputU_Ref_6) * (rMPC_U_h7_6 - rInputU_Ref_6)) + (rMPC_R_7 * (rMPC_U_h7_7 - rInputU_Ref_7) * (rMPC_U_h7_7 - rInputU_Ref_7)) + (rMPC_R_8 * (rMPC_U_h7_8 - rInputU_Ref_8) * (rMPC_U_h7_8 - rInputU_Ref_8)));
IF (rMPC_X_h8_1 > rRecipeMaxDifferentialPressMbar) THEN
    rMPC_BarrierPenalty := rMPC_BarrierPenalty + 25.0 * (rMPC_X_h8_1 - rRecipeMaxDifferentialPressMbar) * (rMPC_X_h8_1 - rRecipeMaxDifferentialPressMbar);
END_IF;
rMPC_TotalCost := rMPC_TotalCost + ((rMPC_P_1 * (rMPC_X_h8_1 - rStateX_Ref_1) * (rMPC_X_h8_1 - rStateX_Ref_1)) + (rMPC_P_2 * (rMPC_X_h8_2 - rStateX_Ref_2) * (rMPC_X_h8_2 - rStateX_Ref_2)) + (rMPC_P_3 * (rMPC_X_h8_3 - rStateX_Ref_3) * (rMPC_X_h8_3 - rStateX_Ref_3)) + (rMPC_P_4 * (rMPC_X_h8_4 - rStateX_Ref_4) * (rMPC_X_h8_4 - rStateX_Ref_4)) + (rMPC_P_5 * (rMPC_X_h8_5 - rStateX_Ref_5) * (rMPC_X_h8_5 - rStateX_Ref_5)) + (rMPC_P_6 * (rMPC_X_h8_6 - rStateX_Ref_6) * (rMPC_X_h8_6 - rStateX_Ref_6)) + (rMPC_P_7 * (rMPC_X_h8_7 - rStateX_Ref_7) * (rMPC_X_h8_7 - rStateX_Ref_7)) + (rMPC_P_8 * (rMPC_X_h8_8 - rStateX_Ref_8) * (rMPC_X_h8_8 - rStateX_Ref_8))) + rMPC_BarrierPenalty;

(* 2C: Backward Adjoint Costate Recursion h = 8 -> 0 *)
rMPC_Lam_h8_1 := 2.0 * rMPC_P_1 * (rMPC_X_h8_1 - rStateX_Ref_1);
rMPC_Lam_h8_2 := 2.0 * rMPC_P_2 * (rMPC_X_h8_2 - rStateX_Ref_2);
rMPC_Lam_h8_3 := 2.0 * rMPC_P_3 * (rMPC_X_h8_3 - rStateX_Ref_3);
rMPC_Lam_h8_4 := 2.0 * rMPC_P_4 * (rMPC_X_h8_4 - rStateX_Ref_4);
rMPC_Lam_h8_5 := 2.0 * rMPC_P_5 * (rMPC_X_h8_5 - rStateX_Ref_5);
rMPC_Lam_h8_6 := 2.0 * rMPC_P_6 * (rMPC_X_h8_6 - rStateX_Ref_6);
rMPC_Lam_h8_7 := 2.0 * rMPC_P_7 * (rMPC_X_h8_7 - rStateX_Ref_7);
rMPC_Lam_h8_8 := 2.0 * rMPC_P_8 * (rMPC_X_h8_8 - rStateX_Ref_8);
IF (rMPC_X_h8_1 > rRecipeMaxDifferentialPressMbar) THEN
    rMPC_Lam_h8_1 := rMPC_Lam_h8_1 + 50.0 * (rMPC_X_h8_1 - rRecipeMaxDifferentialPressMbar);
END_IF;

(* Adjoint stage h=7 *)
rMPC_Lam_h7_1 := (2.0 * rMPC_Q_1 * (rMPC_X_h7_1 - rStateX_Ref_1)) + ((rMatA_1_1 * rMPC_Lam_h8_1) + (rMatA_2_1 * rMPC_Lam_h8_2) + (rMatA_3_1 * rMPC_Lam_h8_3) + (rMatA_4_1 * rMPC_Lam_h8_4) + (rMatA_5_1 * rMPC_Lam_h8_5) + (rMatA_6_1 * rMPC_Lam_h8_6) + (rMatA_7_1 * rMPC_Lam_h8_7) + (rMatA_8_1 * rMPC_Lam_h8_8));
rMPC_Lam_h7_2 := (2.0 * rMPC_Q_2 * (rMPC_X_h7_2 - rStateX_Ref_2)) + ((rMatA_1_2 * rMPC_Lam_h8_1) + (rMatA_2_2 * rMPC_Lam_h8_2) + (rMatA_3_2 * rMPC_Lam_h8_3) + (rMatA_4_2 * rMPC_Lam_h8_4) + (rMatA_5_2 * rMPC_Lam_h8_5) + (rMatA_6_2 * rMPC_Lam_h8_6) + (rMatA_7_2 * rMPC_Lam_h8_7) + (rMatA_8_2 * rMPC_Lam_h8_8));
rMPC_Lam_h7_3 := (2.0 * rMPC_Q_3 * (rMPC_X_h7_3 - rStateX_Ref_3)) + ((rMatA_1_3 * rMPC_Lam_h8_1) + (rMatA_2_3 * rMPC_Lam_h8_2) + (rMatA_3_3 * rMPC_Lam_h8_3) + (rMatA_4_3 * rMPC_Lam_h8_4) + (rMatA_5_3 * rMPC_Lam_h8_5) + (rMatA_6_3 * rMPC_Lam_h8_6) + (rMatA_7_3 * rMPC_Lam_h8_7) + (rMatA_8_3 * rMPC_Lam_h8_8));
rMPC_Lam_h7_4 := (2.0 * rMPC_Q_4 * (rMPC_X_h7_4 - rStateX_Ref_4)) + ((rMatA_1_4 * rMPC_Lam_h8_1) + (rMatA_2_4 * rMPC_Lam_h8_2) + (rMatA_3_4 * rMPC_Lam_h8_3) + (rMatA_4_4 * rMPC_Lam_h8_4) + (rMatA_5_4 * rMPC_Lam_h8_5) + (rMatA_6_4 * rMPC_Lam_h8_6) + (rMatA_7_4 * rMPC_Lam_h8_7) + (rMatA_8_4 * rMPC_Lam_h8_8));
rMPC_Lam_h7_5 := (2.0 * rMPC_Q_5 * (rMPC_X_h7_5 - rStateX_Ref_5)) + ((rMatA_1_5 * rMPC_Lam_h8_1) + (rMatA_2_5 * rMPC_Lam_h8_2) + (rMatA_3_5 * rMPC_Lam_h8_3) + (rMatA_4_5 * rMPC_Lam_h8_4) + (rMatA_5_5 * rMPC_Lam_h8_5) + (rMatA_6_5 * rMPC_Lam_h8_6) + (rMatA_7_5 * rMPC_Lam_h8_7) + (rMatA_8_5 * rMPC_Lam_h8_8));
rMPC_Lam_h7_6 := (2.0 * rMPC_Q_6 * (rMPC_X_h7_6 - rStateX_Ref_6)) + ((rMatA_1_6 * rMPC_Lam_h8_1) + (rMatA_2_6 * rMPC_Lam_h8_2) + (rMatA_3_6 * rMPC_Lam_h8_3) + (rMatA_4_6 * rMPC_Lam_h8_4) + (rMatA_5_6 * rMPC_Lam_h8_5) + (rMatA_6_6 * rMPC_Lam_h8_6) + (rMatA_7_6 * rMPC_Lam_h8_7) + (rMatA_8_6 * rMPC_Lam_h8_8));
rMPC_Lam_h7_7 := (2.0 * rMPC_Q_7 * (rMPC_X_h7_7 - rStateX_Ref_7)) + ((rMatA_1_7 * rMPC_Lam_h8_1) + (rMatA_2_7 * rMPC_Lam_h8_2) + (rMatA_3_7 * rMPC_Lam_h8_3) + (rMatA_4_7 * rMPC_Lam_h8_4) + (rMatA_5_7 * rMPC_Lam_h8_5) + (rMatA_6_7 * rMPC_Lam_h8_6) + (rMatA_7_7 * rMPC_Lam_h8_7) + (rMatA_8_7 * rMPC_Lam_h8_8));
rMPC_Lam_h7_8 := (2.0 * rMPC_Q_8 * (rMPC_X_h7_8 - rStateX_Ref_8)) + ((rMatA_1_8 * rMPC_Lam_h8_1) + (rMatA_2_8 * rMPC_Lam_h8_2) + (rMatA_3_8 * rMPC_Lam_h8_3) + (rMatA_4_8 * rMPC_Lam_h8_4) + (rMatA_5_8 * rMPC_Lam_h8_5) + (rMatA_6_8 * rMPC_Lam_h8_6) + (rMatA_7_8 * rMPC_Lam_h8_7) + (rMatA_8_8 * rMPC_Lam_h8_8));
IF (rMPC_X_h7_1 > rRecipeMaxDifferentialPressMbar) THEN
    rMPC_Lam_h7_1 := rMPC_Lam_h7_1 + 50.0 * (rMPC_X_h7_1 - rRecipeMaxDifferentialPressMbar);
END_IF;
(* Adjoint stage h=6 *)
rMPC_Lam_h6_1 := (2.0 * rMPC_Q_1 * (rMPC_X_h6_1 - rStateX_Ref_1)) + ((rMatA_1_1 * rMPC_Lam_h7_1) + (rMatA_2_1 * rMPC_Lam_h7_2) + (rMatA_3_1 * rMPC_Lam_h7_3) + (rMatA_4_1 * rMPC_Lam_h7_4) + (rMatA_5_1 * rMPC_Lam_h7_5) + (rMatA_6_1 * rMPC_Lam_h7_6) + (rMatA_7_1 * rMPC_Lam_h7_7) + (rMatA_8_1 * rMPC_Lam_h7_8));
rMPC_Lam_h6_2 := (2.0 * rMPC_Q_2 * (rMPC_X_h6_2 - rStateX_Ref_2)) + ((rMatA_1_2 * rMPC_Lam_h7_1) + (rMatA_2_2 * rMPC_Lam_h7_2) + (rMatA_3_2 * rMPC_Lam_h7_3) + (rMatA_4_2 * rMPC_Lam_h7_4) + (rMatA_5_2 * rMPC_Lam_h7_5) + (rMatA_6_2 * rMPC_Lam_h7_6) + (rMatA_7_2 * rMPC_Lam_h7_7) + (rMatA_8_2 * rMPC_Lam_h7_8));
rMPC_Lam_h6_3 := (2.0 * rMPC_Q_3 * (rMPC_X_h6_3 - rStateX_Ref_3)) + ((rMatA_1_3 * rMPC_Lam_h7_1) + (rMatA_2_3 * rMPC_Lam_h7_2) + (rMatA_3_3 * rMPC_Lam_h7_3) + (rMatA_4_3 * rMPC_Lam_h7_4) + (rMatA_5_3 * rMPC_Lam_h7_5) + (rMatA_6_3 * rMPC_Lam_h7_6) + (rMatA_7_3 * rMPC_Lam_h7_7) + (rMatA_8_3 * rMPC_Lam_h7_8));
rMPC_Lam_h6_4 := (2.0 * rMPC_Q_4 * (rMPC_X_h6_4 - rStateX_Ref_4)) + ((rMatA_1_4 * rMPC_Lam_h7_1) + (rMatA_2_4 * rMPC_Lam_h7_2) + (rMatA_3_4 * rMPC_Lam_h7_3) + (rMatA_4_4 * rMPC_Lam_h7_4) + (rMatA_5_4 * rMPC_Lam_h7_5) + (rMatA_6_4 * rMPC_Lam_h7_6) + (rMatA_7_4 * rMPC_Lam_h7_7) + (rMatA_8_4 * rMPC_Lam_h7_8));
rMPC_Lam_h6_5 := (2.0 * rMPC_Q_5 * (rMPC_X_h6_5 - rStateX_Ref_5)) + ((rMatA_1_5 * rMPC_Lam_h7_1) + (rMatA_2_5 * rMPC_Lam_h7_2) + (rMatA_3_5 * rMPC_Lam_h7_3) + (rMatA_4_5 * rMPC_Lam_h7_4) + (rMatA_5_5 * rMPC_Lam_h7_5) + (rMatA_6_5 * rMPC_Lam_h7_6) + (rMatA_7_5 * rMPC_Lam_h7_7) + (rMatA_8_5 * rMPC_Lam_h7_8));
rMPC_Lam_h6_6 := (2.0 * rMPC_Q_6 * (rMPC_X_h6_6 - rStateX_Ref_6)) + ((rMatA_1_6 * rMPC_Lam_h7_1) + (rMatA_2_6 * rMPC_Lam_h7_2) + (rMatA_3_6 * rMPC_Lam_h7_3) + (rMatA_4_6 * rMPC_Lam_h7_4) + (rMatA_5_6 * rMPC_Lam_h7_5) + (rMatA_6_6 * rMPC_Lam_h7_6) + (rMatA_7_6 * rMPC_Lam_h7_7) + (rMatA_8_6 * rMPC_Lam_h7_8));
rMPC_Lam_h6_7 := (2.0 * rMPC_Q_7 * (rMPC_X_h6_7 - rStateX_Ref_7)) + ((rMatA_1_7 * rMPC_Lam_h7_1) + (rMatA_2_7 * rMPC_Lam_h7_2) + (rMatA_3_7 * rMPC_Lam_h7_3) + (rMatA_4_7 * rMPC_Lam_h7_4) + (rMatA_5_7 * rMPC_Lam_h7_5) + (rMatA_6_7 * rMPC_Lam_h7_6) + (rMatA_7_7 * rMPC_Lam_h7_7) + (rMatA_8_7 * rMPC_Lam_h7_8));
rMPC_Lam_h6_8 := (2.0 * rMPC_Q_8 * (rMPC_X_h6_8 - rStateX_Ref_8)) + ((rMatA_1_8 * rMPC_Lam_h7_1) + (rMatA_2_8 * rMPC_Lam_h7_2) + (rMatA_3_8 * rMPC_Lam_h7_3) + (rMatA_4_8 * rMPC_Lam_h7_4) + (rMatA_5_8 * rMPC_Lam_h7_5) + (rMatA_6_8 * rMPC_Lam_h7_6) + (rMatA_7_8 * rMPC_Lam_h7_7) + (rMatA_8_8 * rMPC_Lam_h7_8));
IF (rMPC_X_h6_1 > rRecipeMaxDifferentialPressMbar) THEN
    rMPC_Lam_h6_1 := rMPC_Lam_h6_1 + 50.0 * (rMPC_X_h6_1 - rRecipeMaxDifferentialPressMbar);
END_IF;
(* Adjoint stage h=5 *)
rMPC_Lam_h5_1 := (2.0 * rMPC_Q_1 * (rMPC_X_h5_1 - rStateX_Ref_1)) + ((rMatA_1_1 * rMPC_Lam_h6_1) + (rMatA_2_1 * rMPC_Lam_h6_2) + (rMatA_3_1 * rMPC_Lam_h6_3) + (rMatA_4_1 * rMPC_Lam_h6_4) + (rMatA_5_1 * rMPC_Lam_h6_5) + (rMatA_6_1 * rMPC_Lam_h6_6) + (rMatA_7_1 * rMPC_Lam_h6_7) + (rMatA_8_1 * rMPC_Lam_h6_8));
rMPC_Lam_h5_2 := (2.0 * rMPC_Q_2 * (rMPC_X_h5_2 - rStateX_Ref_2)) + ((rMatA_1_2 * rMPC_Lam_h6_1) + (rMatA_2_2 * rMPC_Lam_h6_2) + (rMatA_3_2 * rMPC_Lam_h6_3) + (rMatA_4_2 * rMPC_Lam_h6_4) + (rMatA_5_2 * rMPC_Lam_h6_5) + (rMatA_6_2 * rMPC_Lam_h6_6) + (rMatA_7_2 * rMPC_Lam_h6_7) + (rMatA_8_2 * rMPC_Lam_h6_8));
rMPC_Lam_h5_3 := (2.0 * rMPC_Q_3 * (rMPC_X_h5_3 - rStateX_Ref_3)) + ((rMatA_1_3 * rMPC_Lam_h6_1) + (rMatA_2_3 * rMPC_Lam_h6_2) + (rMatA_3_3 * rMPC_Lam_h6_3) + (rMatA_4_3 * rMPC_Lam_h6_4) + (rMatA_5_3 * rMPC_Lam_h6_5) + (rMatA_6_3 * rMPC_Lam_h6_6) + (rMatA_7_3 * rMPC_Lam_h6_7) + (rMatA_8_3 * rMPC_Lam_h6_8));
rMPC_Lam_h5_4 := (2.0 * rMPC_Q_4 * (rMPC_X_h5_4 - rStateX_Ref_4)) + ((rMatA_1_4 * rMPC_Lam_h6_1) + (rMatA_2_4 * rMPC_Lam_h6_2) + (rMatA_3_4 * rMPC_Lam_h6_3) + (rMatA_4_4 * rMPC_Lam_h6_4) + (rMatA_5_4 * rMPC_Lam_h6_5) + (rMatA_6_4 * rMPC_Lam_h6_6) + (rMatA_7_4 * rMPC_Lam_h6_7) + (rMatA_8_4 * rMPC_Lam_h6_8));
rMPC_Lam_h5_5 := (2.0 * rMPC_Q_5 * (rMPC_X_h5_5 - rStateX_Ref_5)) + ((rMatA_1_5 * rMPC_Lam_h6_1) + (rMatA_2_5 * rMPC_Lam_h6_2) + (rMatA_3_5 * rMPC_Lam_h6_3) + (rMatA_4_5 * rMPC_Lam_h6_4) + (rMatA_5_5 * rMPC_Lam_h6_5) + (rMatA_6_5 * rMPC_Lam_h6_6) + (rMatA_7_5 * rMPC_Lam_h6_7) + (rMatA_8_5 * rMPC_Lam_h6_8));
rMPC_Lam_h5_6 := (2.0 * rMPC_Q_6 * (rMPC_X_h5_6 - rStateX_Ref_6)) + ((rMatA_1_6 * rMPC_Lam_h6_1) + (rMatA_2_6 * rMPC_Lam_h6_2) + (rMatA_3_6 * rMPC_Lam_h6_3) + (rMatA_4_6 * rMPC_Lam_h6_4) + (rMatA_5_6 * rMPC_Lam_h6_5) + (rMatA_6_6 * rMPC_Lam_h6_6) + (rMatA_7_6 * rMPC_Lam_h6_7) + (rMatA_8_6 * rMPC_Lam_h6_8));
rMPC_Lam_h5_7 := (2.0 * rMPC_Q_7 * (rMPC_X_h5_7 - rStateX_Ref_7)) + ((rMatA_1_7 * rMPC_Lam_h6_1) + (rMatA_2_7 * rMPC_Lam_h6_2) + (rMatA_3_7 * rMPC_Lam_h6_3) + (rMatA_4_7 * rMPC_Lam_h6_4) + (rMatA_5_7 * rMPC_Lam_h6_5) + (rMatA_6_7 * rMPC_Lam_h6_6) + (rMatA_7_7 * rMPC_Lam_h6_7) + (rMatA_8_7 * rMPC_Lam_h6_8));
rMPC_Lam_h5_8 := (2.0 * rMPC_Q_8 * (rMPC_X_h5_8 - rStateX_Ref_8)) + ((rMatA_1_8 * rMPC_Lam_h6_1) + (rMatA_2_8 * rMPC_Lam_h6_2) + (rMatA_3_8 * rMPC_Lam_h6_3) + (rMatA_4_8 * rMPC_Lam_h6_4) + (rMatA_5_8 * rMPC_Lam_h6_5) + (rMatA_6_8 * rMPC_Lam_h6_6) + (rMatA_7_8 * rMPC_Lam_h6_7) + (rMatA_8_8 * rMPC_Lam_h6_8));
IF (rMPC_X_h5_1 > rRecipeMaxDifferentialPressMbar) THEN
    rMPC_Lam_h5_1 := rMPC_Lam_h5_1 + 50.0 * (rMPC_X_h5_1 - rRecipeMaxDifferentialPressMbar);
END_IF;
(* Adjoint stage h=4 *)
rMPC_Lam_h4_1 := (2.0 * rMPC_Q_1 * (rMPC_X_h4_1 - rStateX_Ref_1)) + ((rMatA_1_1 * rMPC_Lam_h5_1) + (rMatA_2_1 * rMPC_Lam_h5_2) + (rMatA_3_1 * rMPC_Lam_h5_3) + (rMatA_4_1 * rMPC_Lam_h5_4) + (rMatA_5_1 * rMPC_Lam_h5_5) + (rMatA_6_1 * rMPC_Lam_h5_6) + (rMatA_7_1 * rMPC_Lam_h5_7) + (rMatA_8_1 * rMPC_Lam_h5_8));
rMPC_Lam_h4_2 := (2.0 * rMPC_Q_2 * (rMPC_X_h4_2 - rStateX_Ref_2)) + ((rMatA_1_2 * rMPC_Lam_h5_1) + (rMatA_2_2 * rMPC_Lam_h5_2) + (rMatA_3_2 * rMPC_Lam_h5_3) + (rMatA_4_2 * rMPC_Lam_h5_4) + (rMatA_5_2 * rMPC_Lam_h5_5) + (rMatA_6_2 * rMPC_Lam_h5_6) + (rMatA_7_2 * rMPC_Lam_h5_7) + (rMatA_8_2 * rMPC_Lam_h5_8));
rMPC_Lam_h4_3 := (2.0 * rMPC_Q_3 * (rMPC_X_h4_3 - rStateX_Ref_3)) + ((rMatA_1_3 * rMPC_Lam_h5_1) + (rMatA_2_3 * rMPC_Lam_h5_2) + (rMatA_3_3 * rMPC_Lam_h5_3) + (rMatA_4_3 * rMPC_Lam_h5_4) + (rMatA_5_3 * rMPC_Lam_h5_5) + (rMatA_6_3 * rMPC_Lam_h5_6) + (rMatA_7_3 * rMPC_Lam_h5_7) + (rMatA_8_3 * rMPC_Lam_h5_8));
rMPC_Lam_h4_4 := (2.0 * rMPC_Q_4 * (rMPC_X_h4_4 - rStateX_Ref_4)) + ((rMatA_1_4 * rMPC_Lam_h5_1) + (rMatA_2_4 * rMPC_Lam_h5_2) + (rMatA_3_4 * rMPC_Lam_h5_3) + (rMatA_4_4 * rMPC_Lam_h5_4) + (rMatA_5_4 * rMPC_Lam_h5_5) + (rMatA_6_4 * rMPC_Lam_h5_6) + (rMatA_7_4 * rMPC_Lam_h5_7) + (rMatA_8_4 * rMPC_Lam_h5_8));
rMPC_Lam_h4_5 := (2.0 * rMPC_Q_5 * (rMPC_X_h4_5 - rStateX_Ref_5)) + ((rMatA_1_5 * rMPC_Lam_h5_1) + (rMatA_2_5 * rMPC_Lam_h5_2) + (rMatA_3_5 * rMPC_Lam_h5_3) + (rMatA_4_5 * rMPC_Lam_h5_4) + (rMatA_5_5 * rMPC_Lam_h5_5) + (rMatA_6_5 * rMPC_Lam_h5_6) + (rMatA_7_5 * rMPC_Lam_h5_7) + (rMatA_8_5 * rMPC_Lam_h5_8));
rMPC_Lam_h4_6 := (2.0 * rMPC_Q_6 * (rMPC_X_h4_6 - rStateX_Ref_6)) + ((rMatA_1_6 * rMPC_Lam_h5_1) + (rMatA_2_6 * rMPC_Lam_h5_2) + (rMatA_3_6 * rMPC_Lam_h5_3) + (rMatA_4_6 * rMPC_Lam_h5_4) + (rMatA_5_6 * rMPC_Lam_h5_5) + (rMatA_6_6 * rMPC_Lam_h5_6) + (rMatA_7_6 * rMPC_Lam_h5_7) + (rMatA_8_6 * rMPC_Lam_h5_8));
rMPC_Lam_h4_7 := (2.0 * rMPC_Q_7 * (rMPC_X_h4_7 - rStateX_Ref_7)) + ((rMatA_1_7 * rMPC_Lam_h5_1) + (rMatA_2_7 * rMPC_Lam_h5_2) + (rMatA_3_7 * rMPC_Lam_h5_3) + (rMatA_4_7 * rMPC_Lam_h5_4) + (rMatA_5_7 * rMPC_Lam_h5_5) + (rMatA_6_7 * rMPC_Lam_h5_6) + (rMatA_7_7 * rMPC_Lam_h5_7) + (rMatA_8_7 * rMPC_Lam_h5_8));
rMPC_Lam_h4_8 := (2.0 * rMPC_Q_8 * (rMPC_X_h4_8 - rStateX_Ref_8)) + ((rMatA_1_8 * rMPC_Lam_h5_1) + (rMatA_2_8 * rMPC_Lam_h5_2) + (rMatA_3_8 * rMPC_Lam_h5_3) + (rMatA_4_8 * rMPC_Lam_h5_4) + (rMatA_5_8 * rMPC_Lam_h5_5) + (rMatA_6_8 * rMPC_Lam_h5_6) + (rMatA_7_8 * rMPC_Lam_h5_7) + (rMatA_8_8 * rMPC_Lam_h5_8));
IF (rMPC_X_h4_1 > rRecipeMaxDifferentialPressMbar) THEN
    rMPC_Lam_h4_1 := rMPC_Lam_h4_1 + 50.0 * (rMPC_X_h4_1 - rRecipeMaxDifferentialPressMbar);
END_IF;
(* Adjoint stage h=3 *)
rMPC_Lam_h3_1 := (2.0 * rMPC_Q_1 * (rMPC_X_h3_1 - rStateX_Ref_1)) + ((rMatA_1_1 * rMPC_Lam_h4_1) + (rMatA_2_1 * rMPC_Lam_h4_2) + (rMatA_3_1 * rMPC_Lam_h4_3) + (rMatA_4_1 * rMPC_Lam_h4_4) + (rMatA_5_1 * rMPC_Lam_h4_5) + (rMatA_6_1 * rMPC_Lam_h4_6) + (rMatA_7_1 * rMPC_Lam_h4_7) + (rMatA_8_1 * rMPC_Lam_h4_8));
rMPC_Lam_h3_2 := (2.0 * rMPC_Q_2 * (rMPC_X_h3_2 - rStateX_Ref_2)) + ((rMatA_1_2 * rMPC_Lam_h4_1) + (rMatA_2_2 * rMPC_Lam_h4_2) + (rMatA_3_2 * rMPC_Lam_h4_3) + (rMatA_4_2 * rMPC_Lam_h4_4) + (rMatA_5_2 * rMPC_Lam_h4_5) + (rMatA_6_2 * rMPC_Lam_h4_6) + (rMatA_7_2 * rMPC_Lam_h4_7) + (rMatA_8_2 * rMPC_Lam_h4_8));
rMPC_Lam_h3_3 := (2.0 * rMPC_Q_3 * (rMPC_X_h3_3 - rStateX_Ref_3)) + ((rMatA_1_3 * rMPC_Lam_h4_1) + (rMatA_2_3 * rMPC_Lam_h4_2) + (rMatA_3_3 * rMPC_Lam_h4_3) + (rMatA_4_3 * rMPC_Lam_h4_4) + (rMatA_5_3 * rMPC_Lam_h4_5) + (rMatA_6_3 * rMPC_Lam_h4_6) + (rMatA_7_3 * rMPC_Lam_h4_7) + (rMatA_8_3 * rMPC_Lam_h4_8));
rMPC_Lam_h3_4 := (2.0 * rMPC_Q_4 * (rMPC_X_h3_4 - rStateX_Ref_4)) + ((rMatA_1_4 * rMPC_Lam_h4_1) + (rMatA_2_4 * rMPC_Lam_h4_2) + (rMatA_3_4 * rMPC_Lam_h4_3) + (rMatA_4_4 * rMPC_Lam_h4_4) + (rMatA_5_4 * rMPC_Lam_h4_5) + (rMatA_6_4 * rMPC_Lam_h4_6) + (rMatA_7_4 * rMPC_Lam_h4_7) + (rMatA_8_4 * rMPC_Lam_h4_8));
rMPC_Lam_h3_5 := (2.0 * rMPC_Q_5 * (rMPC_X_h3_5 - rStateX_Ref_5)) + ((rMatA_1_5 * rMPC_Lam_h4_1) + (rMatA_2_5 * rMPC_Lam_h4_2) + (rMatA_3_5 * rMPC_Lam_h4_3) + (rMatA_4_5 * rMPC_Lam_h4_4) + (rMatA_5_5 * rMPC_Lam_h4_5) + (rMatA_6_5 * rMPC_Lam_h4_6) + (rMatA_7_5 * rMPC_Lam_h4_7) + (rMatA_8_5 * rMPC_Lam_h4_8));
rMPC_Lam_h3_6 := (2.0 * rMPC_Q_6 * (rMPC_X_h3_6 - rStateX_Ref_6)) + ((rMatA_1_6 * rMPC_Lam_h4_1) + (rMatA_2_6 * rMPC_Lam_h4_2) + (rMatA_3_6 * rMPC_Lam_h4_3) + (rMatA_4_6 * rMPC_Lam_h4_4) + (rMatA_5_6 * rMPC_Lam_h4_5) + (rMatA_6_6 * rMPC_Lam_h4_6) + (rMatA_7_6 * rMPC_Lam_h4_7) + (rMatA_8_6 * rMPC_Lam_h4_8));
rMPC_Lam_h3_7 := (2.0 * rMPC_Q_7 * (rMPC_X_h3_7 - rStateX_Ref_7)) + ((rMatA_1_7 * rMPC_Lam_h4_1) + (rMatA_2_7 * rMPC_Lam_h4_2) + (rMatA_3_7 * rMPC_Lam_h4_3) + (rMatA_4_7 * rMPC_Lam_h4_4) + (rMatA_5_7 * rMPC_Lam_h4_5) + (rMatA_6_7 * rMPC_Lam_h4_6) + (rMatA_7_7 * rMPC_Lam_h4_7) + (rMatA_8_7 * rMPC_Lam_h4_8));
rMPC_Lam_h3_8 := (2.0 * rMPC_Q_8 * (rMPC_X_h3_8 - rStateX_Ref_8)) + ((rMatA_1_8 * rMPC_Lam_h4_1) + (rMatA_2_8 * rMPC_Lam_h4_2) + (rMatA_3_8 * rMPC_Lam_h4_3) + (rMatA_4_8 * rMPC_Lam_h4_4) + (rMatA_5_8 * rMPC_Lam_h4_5) + (rMatA_6_8 * rMPC_Lam_h4_6) + (rMatA_7_8 * rMPC_Lam_h4_7) + (rMatA_8_8 * rMPC_Lam_h4_8));
IF (rMPC_X_h3_1 > rRecipeMaxDifferentialPressMbar) THEN
    rMPC_Lam_h3_1 := rMPC_Lam_h3_1 + 50.0 * (rMPC_X_h3_1 - rRecipeMaxDifferentialPressMbar);
END_IF;
(* Adjoint stage h=2 *)
rMPC_Lam_h2_1 := (2.0 * rMPC_Q_1 * (rMPC_X_h2_1 - rStateX_Ref_1)) + ((rMatA_1_1 * rMPC_Lam_h3_1) + (rMatA_2_1 * rMPC_Lam_h3_2) + (rMatA_3_1 * rMPC_Lam_h3_3) + (rMatA_4_1 * rMPC_Lam_h3_4) + (rMatA_5_1 * rMPC_Lam_h3_5) + (rMatA_6_1 * rMPC_Lam_h3_6) + (rMatA_7_1 * rMPC_Lam_h3_7) + (rMatA_8_1 * rMPC_Lam_h3_8));
rMPC_Lam_h2_2 := (2.0 * rMPC_Q_2 * (rMPC_X_h2_2 - rStateX_Ref_2)) + ((rMatA_1_2 * rMPC_Lam_h3_1) + (rMatA_2_2 * rMPC_Lam_h3_2) + (rMatA_3_2 * rMPC_Lam_h3_3) + (rMatA_4_2 * rMPC_Lam_h3_4) + (rMatA_5_2 * rMPC_Lam_h3_5) + (rMatA_6_2 * rMPC_Lam_h3_6) + (rMatA_7_2 * rMPC_Lam_h3_7) + (rMatA_8_2 * rMPC_Lam_h3_8));
rMPC_Lam_h2_3 := (2.0 * rMPC_Q_3 * (rMPC_X_h2_3 - rStateX_Ref_3)) + ((rMatA_1_3 * rMPC_Lam_h3_1) + (rMatA_2_3 * rMPC_Lam_h3_2) + (rMatA_3_3 * rMPC_Lam_h3_3) + (rMatA_4_3 * rMPC_Lam_h3_4) + (rMatA_5_3 * rMPC_Lam_h3_5) + (rMatA_6_3 * rMPC_Lam_h3_6) + (rMatA_7_3 * rMPC_Lam_h3_7) + (rMatA_8_3 * rMPC_Lam_h3_8));
rMPC_Lam_h2_4 := (2.0 * rMPC_Q_4 * (rMPC_X_h2_4 - rStateX_Ref_4)) + ((rMatA_1_4 * rMPC_Lam_h3_1) + (rMatA_2_4 * rMPC_Lam_h3_2) + (rMatA_3_4 * rMPC_Lam_h3_3) + (rMatA_4_4 * rMPC_Lam_h3_4) + (rMatA_5_4 * rMPC_Lam_h3_5) + (rMatA_6_4 * rMPC_Lam_h3_6) + (rMatA_7_4 * rMPC_Lam_h3_7) + (rMatA_8_4 * rMPC_Lam_h3_8));
rMPC_Lam_h2_5 := (2.0 * rMPC_Q_5 * (rMPC_X_h2_5 - rStateX_Ref_5)) + ((rMatA_1_5 * rMPC_Lam_h3_1) + (rMatA_2_5 * rMPC_Lam_h3_2) + (rMatA_3_5 * rMPC_Lam_h3_3) + (rMatA_4_5 * rMPC_Lam_h3_4) + (rMatA_5_5 * rMPC_Lam_h3_5) + (rMatA_6_5 * rMPC_Lam_h3_6) + (rMatA_7_5 * rMPC_Lam_h3_7) + (rMatA_8_5 * rMPC_Lam_h3_8));
rMPC_Lam_h2_6 := (2.0 * rMPC_Q_6 * (rMPC_X_h2_6 - rStateX_Ref_6)) + ((rMatA_1_6 * rMPC_Lam_h3_1) + (rMatA_2_6 * rMPC_Lam_h3_2) + (rMatA_3_6 * rMPC_Lam_h3_3) + (rMatA_4_6 * rMPC_Lam_h3_4) + (rMatA_5_6 * rMPC_Lam_h3_5) + (rMatA_6_6 * rMPC_Lam_h3_6) + (rMatA_7_6 * rMPC_Lam_h3_7) + (rMatA_8_6 * rMPC_Lam_h3_8));
rMPC_Lam_h2_7 := (2.0 * rMPC_Q_7 * (rMPC_X_h2_7 - rStateX_Ref_7)) + ((rMatA_1_7 * rMPC_Lam_h3_1) + (rMatA_2_7 * rMPC_Lam_h3_2) + (rMatA_3_7 * rMPC_Lam_h3_3) + (rMatA_4_7 * rMPC_Lam_h3_4) + (rMatA_5_7 * rMPC_Lam_h3_5) + (rMatA_6_7 * rMPC_Lam_h3_6) + (rMatA_7_7 * rMPC_Lam_h3_7) + (rMatA_8_7 * rMPC_Lam_h3_8));
rMPC_Lam_h2_8 := (2.0 * rMPC_Q_8 * (rMPC_X_h2_8 - rStateX_Ref_8)) + ((rMatA_1_8 * rMPC_Lam_h3_1) + (rMatA_2_8 * rMPC_Lam_h3_2) + (rMatA_3_8 * rMPC_Lam_h3_3) + (rMatA_4_8 * rMPC_Lam_h3_4) + (rMatA_5_8 * rMPC_Lam_h3_5) + (rMatA_6_8 * rMPC_Lam_h3_6) + (rMatA_7_8 * rMPC_Lam_h3_7) + (rMatA_8_8 * rMPC_Lam_h3_8));
IF (rMPC_X_h2_1 > rRecipeMaxDifferentialPressMbar) THEN
    rMPC_Lam_h2_1 := rMPC_Lam_h2_1 + 50.0 * (rMPC_X_h2_1 - rRecipeMaxDifferentialPressMbar);
END_IF;
(* Adjoint stage h=1 *)
rMPC_Lam_h1_1 := (2.0 * rMPC_Q_1 * (rMPC_X_h1_1 - rStateX_Ref_1)) + ((rMatA_1_1 * rMPC_Lam_h2_1) + (rMatA_2_1 * rMPC_Lam_h2_2) + (rMatA_3_1 * rMPC_Lam_h2_3) + (rMatA_4_1 * rMPC_Lam_h2_4) + (rMatA_5_1 * rMPC_Lam_h2_5) + (rMatA_6_1 * rMPC_Lam_h2_6) + (rMatA_7_1 * rMPC_Lam_h2_7) + (rMatA_8_1 * rMPC_Lam_h2_8));
rMPC_Lam_h1_2 := (2.0 * rMPC_Q_2 * (rMPC_X_h1_2 - rStateX_Ref_2)) + ((rMatA_1_2 * rMPC_Lam_h2_1) + (rMatA_2_2 * rMPC_Lam_h2_2) + (rMatA_3_2 * rMPC_Lam_h2_3) + (rMatA_4_2 * rMPC_Lam_h2_4) + (rMatA_5_2 * rMPC_Lam_h2_5) + (rMatA_6_2 * rMPC_Lam_h2_6) + (rMatA_7_2 * rMPC_Lam_h2_7) + (rMatA_8_2 * rMPC_Lam_h2_8));
rMPC_Lam_h1_3 := (2.0 * rMPC_Q_3 * (rMPC_X_h1_3 - rStateX_Ref_3)) + ((rMatA_1_3 * rMPC_Lam_h2_1) + (rMatA_2_3 * rMPC_Lam_h2_2) + (rMatA_3_3 * rMPC_Lam_h2_3) + (rMatA_4_3 * rMPC_Lam_h2_4) + (rMatA_5_3 * rMPC_Lam_h2_5) + (rMatA_6_3 * rMPC_Lam_h2_6) + (rMatA_7_3 * rMPC_Lam_h2_7) + (rMatA_8_3 * rMPC_Lam_h2_8));
rMPC_Lam_h1_4 := (2.0 * rMPC_Q_4 * (rMPC_X_h1_4 - rStateX_Ref_4)) + ((rMatA_1_4 * rMPC_Lam_h2_1) + (rMatA_2_4 * rMPC_Lam_h2_2) + (rMatA_3_4 * rMPC_Lam_h2_3) + (rMatA_4_4 * rMPC_Lam_h2_4) + (rMatA_5_4 * rMPC_Lam_h2_5) + (rMatA_6_4 * rMPC_Lam_h2_6) + (rMatA_7_4 * rMPC_Lam_h2_7) + (rMatA_8_4 * rMPC_Lam_h2_8));
rMPC_Lam_h1_5 := (2.0 * rMPC_Q_5 * (rMPC_X_h1_5 - rStateX_Ref_5)) + ((rMatA_1_5 * rMPC_Lam_h2_1) + (rMatA_2_5 * rMPC_Lam_h2_2) + (rMatA_3_5 * rMPC_Lam_h2_3) + (rMatA_4_5 * rMPC_Lam_h2_4) + (rMatA_5_5 * rMPC_Lam_h2_5) + (rMatA_6_5 * rMPC_Lam_h2_6) + (rMatA_7_5 * rMPC_Lam_h2_7) + (rMatA_8_5 * rMPC_Lam_h2_8));
rMPC_Lam_h1_6 := (2.0 * rMPC_Q_6 * (rMPC_X_h1_6 - rStateX_Ref_6)) + ((rMatA_1_6 * rMPC_Lam_h2_1) + (rMatA_2_6 * rMPC_Lam_h2_2) + (rMatA_3_6 * rMPC_Lam_h2_3) + (rMatA_4_6 * rMPC_Lam_h2_4) + (rMatA_5_6 * rMPC_Lam_h2_5) + (rMatA_6_6 * rMPC_Lam_h2_6) + (rMatA_7_6 * rMPC_Lam_h2_7) + (rMatA_8_6 * rMPC_Lam_h2_8));
rMPC_Lam_h1_7 := (2.0 * rMPC_Q_7 * (rMPC_X_h1_7 - rStateX_Ref_7)) + ((rMatA_1_7 * rMPC_Lam_h2_1) + (rMatA_2_7 * rMPC_Lam_h2_2) + (rMatA_3_7 * rMPC_Lam_h2_3) + (rMatA_4_7 * rMPC_Lam_h2_4) + (rMatA_5_7 * rMPC_Lam_h2_5) + (rMatA_6_7 * rMPC_Lam_h2_6) + (rMatA_7_7 * rMPC_Lam_h2_7) + (rMatA_8_7 * rMPC_Lam_h2_8));
rMPC_Lam_h1_8 := (2.0 * rMPC_Q_8 * (rMPC_X_h1_8 - rStateX_Ref_8)) + ((rMatA_1_8 * rMPC_Lam_h2_1) + (rMatA_2_8 * rMPC_Lam_h2_2) + (rMatA_3_8 * rMPC_Lam_h2_3) + (rMatA_4_8 * rMPC_Lam_h2_4) + (rMatA_5_8 * rMPC_Lam_h2_5) + (rMatA_6_8 * rMPC_Lam_h2_6) + (rMatA_7_8 * rMPC_Lam_h2_7) + (rMatA_8_8 * rMPC_Lam_h2_8));
IF (rMPC_X_h1_1 > rRecipeMaxDifferentialPressMbar) THEN
    rMPC_Lam_h1_1 := rMPC_Lam_h1_1 + 50.0 * (rMPC_X_h1_1 - rRecipeMaxDifferentialPressMbar);
END_IF;
(* Adjoint stage h=0 *)
rMPC_Lam_h0_1 := (2.0 * rMPC_Q_1 * (rMPC_X_h0_1 - rStateX_Ref_1)) + ((rMatA_1_1 * rMPC_Lam_h1_1) + (rMatA_2_1 * rMPC_Lam_h1_2) + (rMatA_3_1 * rMPC_Lam_h1_3) + (rMatA_4_1 * rMPC_Lam_h1_4) + (rMatA_5_1 * rMPC_Lam_h1_5) + (rMatA_6_1 * rMPC_Lam_h1_6) + (rMatA_7_1 * rMPC_Lam_h1_7) + (rMatA_8_1 * rMPC_Lam_h1_8));
rMPC_Lam_h0_2 := (2.0 * rMPC_Q_2 * (rMPC_X_h0_2 - rStateX_Ref_2)) + ((rMatA_1_2 * rMPC_Lam_h1_1) + (rMatA_2_2 * rMPC_Lam_h1_2) + (rMatA_3_2 * rMPC_Lam_h1_3) + (rMatA_4_2 * rMPC_Lam_h1_4) + (rMatA_5_2 * rMPC_Lam_h1_5) + (rMatA_6_2 * rMPC_Lam_h1_6) + (rMatA_7_2 * rMPC_Lam_h1_7) + (rMatA_8_2 * rMPC_Lam_h1_8));
rMPC_Lam_h0_3 := (2.0 * rMPC_Q_3 * (rMPC_X_h0_3 - rStateX_Ref_3)) + ((rMatA_1_3 * rMPC_Lam_h1_1) + (rMatA_2_3 * rMPC_Lam_h1_2) + (rMatA_3_3 * rMPC_Lam_h1_3) + (rMatA_4_3 * rMPC_Lam_h1_4) + (rMatA_5_3 * rMPC_Lam_h1_5) + (rMatA_6_3 * rMPC_Lam_h1_6) + (rMatA_7_3 * rMPC_Lam_h1_7) + (rMatA_8_3 * rMPC_Lam_h1_8));
rMPC_Lam_h0_4 := (2.0 * rMPC_Q_4 * (rMPC_X_h0_4 - rStateX_Ref_4)) + ((rMatA_1_4 * rMPC_Lam_h1_1) + (rMatA_2_4 * rMPC_Lam_h1_2) + (rMatA_3_4 * rMPC_Lam_h1_3) + (rMatA_4_4 * rMPC_Lam_h1_4) + (rMatA_5_4 * rMPC_Lam_h1_5) + (rMatA_6_4 * rMPC_Lam_h1_6) + (rMatA_7_4 * rMPC_Lam_h1_7) + (rMatA_8_4 * rMPC_Lam_h1_8));
rMPC_Lam_h0_5 := (2.0 * rMPC_Q_5 * (rMPC_X_h0_5 - rStateX_Ref_5)) + ((rMatA_1_5 * rMPC_Lam_h1_1) + (rMatA_2_5 * rMPC_Lam_h1_2) + (rMatA_3_5 * rMPC_Lam_h1_3) + (rMatA_4_5 * rMPC_Lam_h1_4) + (rMatA_5_5 * rMPC_Lam_h1_5) + (rMatA_6_5 * rMPC_Lam_h1_6) + (rMatA_7_5 * rMPC_Lam_h1_7) + (rMatA_8_5 * rMPC_Lam_h1_8));
rMPC_Lam_h0_6 := (2.0 * rMPC_Q_6 * (rMPC_X_h0_6 - rStateX_Ref_6)) + ((rMatA_1_6 * rMPC_Lam_h1_1) + (rMatA_2_6 * rMPC_Lam_h1_2) + (rMatA_3_6 * rMPC_Lam_h1_3) + (rMatA_4_6 * rMPC_Lam_h1_4) + (rMatA_5_6 * rMPC_Lam_h1_5) + (rMatA_6_6 * rMPC_Lam_h1_6) + (rMatA_7_6 * rMPC_Lam_h1_7) + (rMatA_8_6 * rMPC_Lam_h1_8));
rMPC_Lam_h0_7 := (2.0 * rMPC_Q_7 * (rMPC_X_h0_7 - rStateX_Ref_7)) + ((rMatA_1_7 * rMPC_Lam_h1_1) + (rMatA_2_7 * rMPC_Lam_h1_2) + (rMatA_3_7 * rMPC_Lam_h1_3) + (rMatA_4_7 * rMPC_Lam_h1_4) + (rMatA_5_7 * rMPC_Lam_h1_5) + (rMatA_6_7 * rMPC_Lam_h1_6) + (rMatA_7_7 * rMPC_Lam_h1_7) + (rMatA_8_7 * rMPC_Lam_h1_8));
rMPC_Lam_h0_8 := (2.0 * rMPC_Q_8 * (rMPC_X_h0_8 - rStateX_Ref_8)) + ((rMatA_1_8 * rMPC_Lam_h1_1) + (rMatA_2_8 * rMPC_Lam_h1_2) + (rMatA_3_8 * rMPC_Lam_h1_3) + (rMatA_4_8 * rMPC_Lam_h1_4) + (rMatA_5_8 * rMPC_Lam_h1_5) + (rMatA_6_8 * rMPC_Lam_h1_6) + (rMatA_7_8 * rMPC_Lam_h1_7) + (rMatA_8_8 * rMPC_Lam_h1_8));

(* 2D: Control Gradient Calculation & Projected Gradient Step *)
rMPC_Grad_h0_1 := (2.0 * rMPC_R_1 * (rMPC_U_h0_1 - rInputU_Ref_1)) + ((rMatB_1_1 * rMPC_Lam_h1_1) + (rMatB_2_1 * rMPC_Lam_h1_2) + (rMatB_3_1 * rMPC_Lam_h1_3) + (rMatB_4_1 * rMPC_Lam_h1_4) + (rMatB_5_1 * rMPC_Lam_h1_5) + (rMatB_6_1 * rMPC_Lam_h1_6) + (rMatB_7_1 * rMPC_Lam_h1_7) + (rMatB_8_1 * rMPC_Lam_h1_8));
rMPC_U_h0_1 := MIN(100.0, MAX(0.0, rMPC_U_h0_1 - (rMPC_StepAlpha * rMPC_Grad_h0_1)));
rMPC_Grad_h0_2 := (2.0 * rMPC_R_2 * (rMPC_U_h0_2 - rInputU_Ref_2)) + ((rMatB_1_2 * rMPC_Lam_h1_1) + (rMatB_2_2 * rMPC_Lam_h1_2) + (rMatB_3_2 * rMPC_Lam_h1_3) + (rMatB_4_2 * rMPC_Lam_h1_4) + (rMatB_5_2 * rMPC_Lam_h1_5) + (rMatB_6_2 * rMPC_Lam_h1_6) + (rMatB_7_2 * rMPC_Lam_h1_7) + (rMatB_8_2 * rMPC_Lam_h1_8));
rMPC_U_h0_2 := MIN(100.0, MAX(0.0, rMPC_U_h0_2 - (rMPC_StepAlpha * rMPC_Grad_h0_2)));
rMPC_Grad_h0_3 := (2.0 * rMPC_R_3 * (rMPC_U_h0_3 - rInputU_Ref_3)) + ((rMatB_1_3 * rMPC_Lam_h1_1) + (rMatB_2_3 * rMPC_Lam_h1_2) + (rMatB_3_3 * rMPC_Lam_h1_3) + (rMatB_4_3 * rMPC_Lam_h1_4) + (rMatB_5_3 * rMPC_Lam_h1_5) + (rMatB_6_3 * rMPC_Lam_h1_6) + (rMatB_7_3 * rMPC_Lam_h1_7) + (rMatB_8_3 * rMPC_Lam_h1_8));
rMPC_U_h0_3 := MIN(15.0, MAX(-15.0, rMPC_U_h0_3 - (rMPC_StepAlpha * rMPC_Grad_h0_3)));
rMPC_Grad_h0_4 := (2.0 * rMPC_R_4 * (rMPC_U_h0_4 - rInputU_Ref_4)) + ((rMatB_1_4 * rMPC_Lam_h1_1) + (rMatB_2_4 * rMPC_Lam_h1_2) + (rMatB_3_4 * rMPC_Lam_h1_3) + (rMatB_4_4 * rMPC_Lam_h1_4) + (rMatB_5_4 * rMPC_Lam_h1_5) + (rMatB_6_4 * rMPC_Lam_h1_6) + (rMatB_7_4 * rMPC_Lam_h1_7) + (rMatB_8_4 * rMPC_Lam_h1_8));
rMPC_U_h0_4 := MIN(4.5, MAX(0.0, rMPC_U_h0_4 - (rMPC_StepAlpha * rMPC_Grad_h0_4)));
rMPC_Grad_h0_5 := (2.0 * rMPC_R_5 * (rMPC_U_h0_5 - rInputU_Ref_5)) + ((rMatB_1_5 * rMPC_Lam_h1_1) + (rMatB_2_5 * rMPC_Lam_h1_2) + (rMatB_3_5 * rMPC_Lam_h1_3) + (rMatB_4_5 * rMPC_Lam_h1_4) + (rMatB_5_5 * rMPC_Lam_h1_5) + (rMatB_6_5 * rMPC_Lam_h1_6) + (rMatB_7_5 * rMPC_Lam_h1_7) + (rMatB_8_5 * rMPC_Lam_h1_8));
rMPC_U_h0_5 := MIN(1.0, MAX(0.0, rMPC_U_h0_5 - (rMPC_StepAlpha * rMPC_Grad_h0_5)));
rMPC_Grad_h0_6 := (2.0 * rMPC_R_6 * (rMPC_U_h0_6 - rInputU_Ref_6)) + ((rMatB_1_6 * rMPC_Lam_h1_1) + (rMatB_2_6 * rMPC_Lam_h1_2) + (rMatB_3_6 * rMPC_Lam_h1_3) + (rMatB_4_6 * rMPC_Lam_h1_4) + (rMatB_5_6 * rMPC_Lam_h1_5) + (rMatB_6_6 * rMPC_Lam_h1_6) + (rMatB_7_6 * rMPC_Lam_h1_7) + (rMatB_8_6 * rMPC_Lam_h1_8));
rMPC_U_h0_6 := MIN(100.0, MAX(0.0, rMPC_U_h0_6 - (rMPC_StepAlpha * rMPC_Grad_h0_6)));
rMPC_Grad_h0_7 := (2.0 * rMPC_R_7 * (rMPC_U_h0_7 - rInputU_Ref_7)) + ((rMatB_1_7 * rMPC_Lam_h1_1) + (rMatB_2_7 * rMPC_Lam_h1_2) + (rMatB_3_7 * rMPC_Lam_h1_3) + (rMatB_4_7 * rMPC_Lam_h1_4) + (rMatB_5_7 * rMPC_Lam_h1_5) + (rMatB_6_7 * rMPC_Lam_h1_6) + (rMatB_7_7 * rMPC_Lam_h1_7) + (rMatB_8_7 * rMPC_Lam_h1_8));
rMPC_U_h0_7 := MIN(100.0, MAX(0.0, rMPC_U_h0_7 - (rMPC_StepAlpha * rMPC_Grad_h0_7)));
rMPC_Grad_h0_8 := (2.0 * rMPC_R_8 * (rMPC_U_h0_8 - rInputU_Ref_8)) + ((rMatB_1_8 * rMPC_Lam_h1_1) + (rMatB_2_8 * rMPC_Lam_h1_2) + (rMatB_3_8 * rMPC_Lam_h1_3) + (rMatB_4_8 * rMPC_Lam_h1_4) + (rMatB_5_8 * rMPC_Lam_h1_5) + (rMatB_6_8 * rMPC_Lam_h1_6) + (rMatB_7_8 * rMPC_Lam_h1_7) + (rMatB_8_8 * rMPC_Lam_h1_8));
rMPC_U_h0_8 := MIN(100.0, MAX(0.0, rMPC_U_h0_8 - (rMPC_StepAlpha * rMPC_Grad_h0_8)));
rMPC_Grad_h1_1 := (2.0 * rMPC_R_1 * (rMPC_U_h1_1 - rInputU_Ref_1)) + ((rMatB_1_1 * rMPC_Lam_h2_1) + (rMatB_2_1 * rMPC_Lam_h2_2) + (rMatB_3_1 * rMPC_Lam_h2_3) + (rMatB_4_1 * rMPC_Lam_h2_4) + (rMatB_5_1 * rMPC_Lam_h2_5) + (rMatB_6_1 * rMPC_Lam_h2_6) + (rMatB_7_1 * rMPC_Lam_h2_7) + (rMatB_8_1 * rMPC_Lam_h2_8));
rMPC_U_h1_1 := MIN(100.0, MAX(0.0, rMPC_U_h1_1 - (rMPC_StepAlpha * rMPC_Grad_h1_1)));
rMPC_Grad_h1_2 := (2.0 * rMPC_R_2 * (rMPC_U_h1_2 - rInputU_Ref_2)) + ((rMatB_1_2 * rMPC_Lam_h2_1) + (rMatB_2_2 * rMPC_Lam_h2_2) + (rMatB_3_2 * rMPC_Lam_h2_3) + (rMatB_4_2 * rMPC_Lam_h2_4) + (rMatB_5_2 * rMPC_Lam_h2_5) + (rMatB_6_2 * rMPC_Lam_h2_6) + (rMatB_7_2 * rMPC_Lam_h2_7) + (rMatB_8_2 * rMPC_Lam_h2_8));
rMPC_U_h1_2 := MIN(100.0, MAX(0.0, rMPC_U_h1_2 - (rMPC_StepAlpha * rMPC_Grad_h1_2)));
rMPC_Grad_h1_3 := (2.0 * rMPC_R_3 * (rMPC_U_h1_3 - rInputU_Ref_3)) + ((rMatB_1_3 * rMPC_Lam_h2_1) + (rMatB_2_3 * rMPC_Lam_h2_2) + (rMatB_3_3 * rMPC_Lam_h2_3) + (rMatB_4_3 * rMPC_Lam_h2_4) + (rMatB_5_3 * rMPC_Lam_h2_5) + (rMatB_6_3 * rMPC_Lam_h2_6) + (rMatB_7_3 * rMPC_Lam_h2_7) + (rMatB_8_3 * rMPC_Lam_h2_8));
rMPC_U_h1_3 := MIN(15.0, MAX(-15.0, rMPC_U_h1_3 - (rMPC_StepAlpha * rMPC_Grad_h1_3)));
rMPC_Grad_h1_4 := (2.0 * rMPC_R_4 * (rMPC_U_h1_4 - rInputU_Ref_4)) + ((rMatB_1_4 * rMPC_Lam_h2_1) + (rMatB_2_4 * rMPC_Lam_h2_2) + (rMatB_3_4 * rMPC_Lam_h2_3) + (rMatB_4_4 * rMPC_Lam_h2_4) + (rMatB_5_4 * rMPC_Lam_h2_5) + (rMatB_6_4 * rMPC_Lam_h2_6) + (rMatB_7_4 * rMPC_Lam_h2_7) + (rMatB_8_4 * rMPC_Lam_h2_8));
rMPC_U_h1_4 := MIN(4.5, MAX(0.0, rMPC_U_h1_4 - (rMPC_StepAlpha * rMPC_Grad_h1_4)));
rMPC_Grad_h1_5 := (2.0 * rMPC_R_5 * (rMPC_U_h1_5 - rInputU_Ref_5)) + ((rMatB_1_5 * rMPC_Lam_h2_1) + (rMatB_2_5 * rMPC_Lam_h2_2) + (rMatB_3_5 * rMPC_Lam_h2_3) + (rMatB_4_5 * rMPC_Lam_h2_4) + (rMatB_5_5 * rMPC_Lam_h2_5) + (rMatB_6_5 * rMPC_Lam_h2_6) + (rMatB_7_5 * rMPC_Lam_h2_7) + (rMatB_8_5 * rMPC_Lam_h2_8));
rMPC_U_h1_5 := MIN(1.0, MAX(0.0, rMPC_U_h1_5 - (rMPC_StepAlpha * rMPC_Grad_h1_5)));
rMPC_Grad_h1_6 := (2.0 * rMPC_R_6 * (rMPC_U_h1_6 - rInputU_Ref_6)) + ((rMatB_1_6 * rMPC_Lam_h2_1) + (rMatB_2_6 * rMPC_Lam_h2_2) + (rMatB_3_6 * rMPC_Lam_h2_3) + (rMatB_4_6 * rMPC_Lam_h2_4) + (rMatB_5_6 * rMPC_Lam_h2_5) + (rMatB_6_6 * rMPC_Lam_h2_6) + (rMatB_7_6 * rMPC_Lam_h2_7) + (rMatB_8_6 * rMPC_Lam_h2_8));
rMPC_U_h1_6 := MIN(100.0, MAX(0.0, rMPC_U_h1_6 - (rMPC_StepAlpha * rMPC_Grad_h1_6)));
rMPC_Grad_h1_7 := (2.0 * rMPC_R_7 * (rMPC_U_h1_7 - rInputU_Ref_7)) + ((rMatB_1_7 * rMPC_Lam_h2_1) + (rMatB_2_7 * rMPC_Lam_h2_2) + (rMatB_3_7 * rMPC_Lam_h2_3) + (rMatB_4_7 * rMPC_Lam_h2_4) + (rMatB_5_7 * rMPC_Lam_h2_5) + (rMatB_6_7 * rMPC_Lam_h2_6) + (rMatB_7_7 * rMPC_Lam_h2_7) + (rMatB_8_7 * rMPC_Lam_h2_8));
rMPC_U_h1_7 := MIN(100.0, MAX(0.0, rMPC_U_h1_7 - (rMPC_StepAlpha * rMPC_Grad_h1_7)));
rMPC_Grad_h1_8 := (2.0 * rMPC_R_8 * (rMPC_U_h1_8 - rInputU_Ref_8)) + ((rMatB_1_8 * rMPC_Lam_h2_1) + (rMatB_2_8 * rMPC_Lam_h2_2) + (rMatB_3_8 * rMPC_Lam_h2_3) + (rMatB_4_8 * rMPC_Lam_h2_4) + (rMatB_5_8 * rMPC_Lam_h2_5) + (rMatB_6_8 * rMPC_Lam_h2_6) + (rMatB_7_8 * rMPC_Lam_h2_7) + (rMatB_8_8 * rMPC_Lam_h2_8));
rMPC_U_h1_8 := MIN(100.0, MAX(0.0, rMPC_U_h1_8 - (rMPC_StepAlpha * rMPC_Grad_h1_8)));
rMPC_Grad_h2_1 := (2.0 * rMPC_R_1 * (rMPC_U_h2_1 - rInputU_Ref_1)) + ((rMatB_1_1 * rMPC_Lam_h3_1) + (rMatB_2_1 * rMPC_Lam_h3_2) + (rMatB_3_1 * rMPC_Lam_h3_3) + (rMatB_4_1 * rMPC_Lam_h3_4) + (rMatB_5_1 * rMPC_Lam_h3_5) + (rMatB_6_1 * rMPC_Lam_h3_6) + (rMatB_7_1 * rMPC_Lam_h3_7) + (rMatB_8_1 * rMPC_Lam_h3_8));
rMPC_U_h2_1 := MIN(100.0, MAX(0.0, rMPC_U_h2_1 - (rMPC_StepAlpha * rMPC_Grad_h2_1)));
rMPC_Grad_h2_2 := (2.0 * rMPC_R_2 * (rMPC_U_h2_2 - rInputU_Ref_2)) + ((rMatB_1_2 * rMPC_Lam_h3_1) + (rMatB_2_2 * rMPC_Lam_h3_2) + (rMatB_3_2 * rMPC_Lam_h3_3) + (rMatB_4_2 * rMPC_Lam_h3_4) + (rMatB_5_2 * rMPC_Lam_h3_5) + (rMatB_6_2 * rMPC_Lam_h3_6) + (rMatB_7_2 * rMPC_Lam_h3_7) + (rMatB_8_2 * rMPC_Lam_h3_8));
rMPC_U_h2_2 := MIN(100.0, MAX(0.0, rMPC_U_h2_2 - (rMPC_StepAlpha * rMPC_Grad_h2_2)));
rMPC_Grad_h2_3 := (2.0 * rMPC_R_3 * (rMPC_U_h2_3 - rInputU_Ref_3)) + ((rMatB_1_3 * rMPC_Lam_h3_1) + (rMatB_2_3 * rMPC_Lam_h3_2) + (rMatB_3_3 * rMPC_Lam_h3_3) + (rMatB_4_3 * rMPC_Lam_h3_4) + (rMatB_5_3 * rMPC_Lam_h3_5) + (rMatB_6_3 * rMPC_Lam_h3_6) + (rMatB_7_3 * rMPC_Lam_h3_7) + (rMatB_8_3 * rMPC_Lam_h3_8));
rMPC_U_h2_3 := MIN(15.0, MAX(-15.0, rMPC_U_h2_3 - (rMPC_StepAlpha * rMPC_Grad_h2_3)));
rMPC_Grad_h2_4 := (2.0 * rMPC_R_4 * (rMPC_U_h2_4 - rInputU_Ref_4)) + ((rMatB_1_4 * rMPC_Lam_h3_1) + (rMatB_2_4 * rMPC_Lam_h3_2) + (rMatB_3_4 * rMPC_Lam_h3_3) + (rMatB_4_4 * rMPC_Lam_h3_4) + (rMatB_5_4 * rMPC_Lam_h3_5) + (rMatB_6_4 * rMPC_Lam_h3_6) + (rMatB_7_4 * rMPC_Lam_h3_7) + (rMatB_8_4 * rMPC_Lam_h3_8));
rMPC_U_h2_4 := MIN(4.5, MAX(0.0, rMPC_U_h2_4 - (rMPC_StepAlpha * rMPC_Grad_h2_4)));
rMPC_Grad_h2_5 := (2.0 * rMPC_R_5 * (rMPC_U_h2_5 - rInputU_Ref_5)) + ((rMatB_1_5 * rMPC_Lam_h3_1) + (rMatB_2_5 * rMPC_Lam_h3_2) + (rMatB_3_5 * rMPC_Lam_h3_3) + (rMatB_4_5 * rMPC_Lam_h3_4) + (rMatB_5_5 * rMPC_Lam_h3_5) + (rMatB_6_5 * rMPC_Lam_h3_6) + (rMatB_7_5 * rMPC_Lam_h3_7) + (rMatB_8_5 * rMPC_Lam_h3_8));
rMPC_U_h2_5 := MIN(1.0, MAX(0.0, rMPC_U_h2_5 - (rMPC_StepAlpha * rMPC_Grad_h2_5)));
rMPC_Grad_h2_6 := (2.0 * rMPC_R_6 * (rMPC_U_h2_6 - rInputU_Ref_6)) + ((rMatB_1_6 * rMPC_Lam_h3_1) + (rMatB_2_6 * rMPC_Lam_h3_2) + (rMatB_3_6 * rMPC_Lam_h3_3) + (rMatB_4_6 * rMPC_Lam_h3_4) + (rMatB_5_6 * rMPC_Lam_h3_5) + (rMatB_6_6 * rMPC_Lam_h3_6) + (rMatB_7_6 * rMPC_Lam_h3_7) + (rMatB_8_6 * rMPC_Lam_h3_8));
rMPC_U_h2_6 := MIN(100.0, MAX(0.0, rMPC_U_h2_6 - (rMPC_StepAlpha * rMPC_Grad_h2_6)));
rMPC_Grad_h2_7 := (2.0 * rMPC_R_7 * (rMPC_U_h2_7 - rInputU_Ref_7)) + ((rMatB_1_7 * rMPC_Lam_h3_1) + (rMatB_2_7 * rMPC_Lam_h3_2) + (rMatB_3_7 * rMPC_Lam_h3_3) + (rMatB_4_7 * rMPC_Lam_h3_4) + (rMatB_5_7 * rMPC_Lam_h3_5) + (rMatB_6_7 * rMPC_Lam_h3_6) + (rMatB_7_7 * rMPC_Lam_h3_7) + (rMatB_8_7 * rMPC_Lam_h3_8));
rMPC_U_h2_7 := MIN(100.0, MAX(0.0, rMPC_U_h2_7 - (rMPC_StepAlpha * rMPC_Grad_h2_7)));
rMPC_Grad_h2_8 := (2.0 * rMPC_R_8 * (rMPC_U_h2_8 - rInputU_Ref_8)) + ((rMatB_1_8 * rMPC_Lam_h3_1) + (rMatB_2_8 * rMPC_Lam_h3_2) + (rMatB_3_8 * rMPC_Lam_h3_3) + (rMatB_4_8 * rMPC_Lam_h3_4) + (rMatB_5_8 * rMPC_Lam_h3_5) + (rMatB_6_8 * rMPC_Lam_h3_6) + (rMatB_7_8 * rMPC_Lam_h3_7) + (rMatB_8_8 * rMPC_Lam_h3_8));
rMPC_U_h2_8 := MIN(100.0, MAX(0.0, rMPC_U_h2_8 - (rMPC_StepAlpha * rMPC_Grad_h2_8)));
rMPC_Grad_h3_1 := (2.0 * rMPC_R_1 * (rMPC_U_h3_1 - rInputU_Ref_1)) + ((rMatB_1_1 * rMPC_Lam_h4_1) + (rMatB_2_1 * rMPC_Lam_h4_2) + (rMatB_3_1 * rMPC_Lam_h4_3) + (rMatB_4_1 * rMPC_Lam_h4_4) + (rMatB_5_1 * rMPC_Lam_h4_5) + (rMatB_6_1 * rMPC_Lam_h4_6) + (rMatB_7_1 * rMPC_Lam_h4_7) + (rMatB_8_1 * rMPC_Lam_h4_8));
rMPC_U_h3_1 := MIN(100.0, MAX(0.0, rMPC_U_h3_1 - (rMPC_StepAlpha * rMPC_Grad_h3_1)));
rMPC_Grad_h3_2 := (2.0 * rMPC_R_2 * (rMPC_U_h3_2 - rInputU_Ref_2)) + ((rMatB_1_2 * rMPC_Lam_h4_1) + (rMatB_2_2 * rMPC_Lam_h4_2) + (rMatB_3_2 * rMPC_Lam_h4_3) + (rMatB_4_2 * rMPC_Lam_h4_4) + (rMatB_5_2 * rMPC_Lam_h4_5) + (rMatB_6_2 * rMPC_Lam_h4_6) + (rMatB_7_2 * rMPC_Lam_h4_7) + (rMatB_8_2 * rMPC_Lam_h4_8));
rMPC_U_h3_2 := MIN(100.0, MAX(0.0, rMPC_U_h3_2 - (rMPC_StepAlpha * rMPC_Grad_h3_2)));
rMPC_Grad_h3_3 := (2.0 * rMPC_R_3 * (rMPC_U_h3_3 - rInputU_Ref_3)) + ((rMatB_1_3 * rMPC_Lam_h4_1) + (rMatB_2_3 * rMPC_Lam_h4_2) + (rMatB_3_3 * rMPC_Lam_h4_3) + (rMatB_4_3 * rMPC_Lam_h4_4) + (rMatB_5_3 * rMPC_Lam_h4_5) + (rMatB_6_3 * rMPC_Lam_h4_6) + (rMatB_7_3 * rMPC_Lam_h4_7) + (rMatB_8_3 * rMPC_Lam_h4_8));
rMPC_U_h3_3 := MIN(15.0, MAX(-15.0, rMPC_U_h3_3 - (rMPC_StepAlpha * rMPC_Grad_h3_3)));
rMPC_Grad_h3_4 := (2.0 * rMPC_R_4 * (rMPC_U_h3_4 - rInputU_Ref_4)) + ((rMatB_1_4 * rMPC_Lam_h4_1) + (rMatB_2_4 * rMPC_Lam_h4_2) + (rMatB_3_4 * rMPC_Lam_h4_3) + (rMatB_4_4 * rMPC_Lam_h4_4) + (rMatB_5_4 * rMPC_Lam_h4_5) + (rMatB_6_4 * rMPC_Lam_h4_6) + (rMatB_7_4 * rMPC_Lam_h4_7) + (rMatB_8_4 * rMPC_Lam_h4_8));
rMPC_U_h3_4 := MIN(4.5, MAX(0.0, rMPC_U_h3_4 - (rMPC_StepAlpha * rMPC_Grad_h3_4)));
rMPC_Grad_h3_5 := (2.0 * rMPC_R_5 * (rMPC_U_h3_5 - rInputU_Ref_5)) + ((rMatB_1_5 * rMPC_Lam_h4_1) + (rMatB_2_5 * rMPC_Lam_h4_2) + (rMatB_3_5 * rMPC_Lam_h4_3) + (rMatB_4_5 * rMPC_Lam_h4_4) + (rMatB_5_5 * rMPC_Lam_h4_5) + (rMatB_6_5 * rMPC_Lam_h4_6) + (rMatB_7_5 * rMPC_Lam_h4_7) + (rMatB_8_5 * rMPC_Lam_h4_8));
rMPC_U_h3_5 := MIN(1.0, MAX(0.0, rMPC_U_h3_5 - (rMPC_StepAlpha * rMPC_Grad_h3_5)));
rMPC_Grad_h3_6 := (2.0 * rMPC_R_6 * (rMPC_U_h3_6 - rInputU_Ref_6)) + ((rMatB_1_6 * rMPC_Lam_h4_1) + (rMatB_2_6 * rMPC_Lam_h4_2) + (rMatB_3_6 * rMPC_Lam_h4_3) + (rMatB_4_6 * rMPC_Lam_h4_4) + (rMatB_5_6 * rMPC_Lam_h4_5) + (rMatB_6_6 * rMPC_Lam_h4_6) + (rMatB_7_6 * rMPC_Lam_h4_7) + (rMatB_8_6 * rMPC_Lam_h4_8));
rMPC_U_h3_6 := MIN(100.0, MAX(0.0, rMPC_U_h3_6 - (rMPC_StepAlpha * rMPC_Grad_h3_6)));
rMPC_Grad_h3_7 := (2.0 * rMPC_R_7 * (rMPC_U_h3_7 - rInputU_Ref_7)) + ((rMatB_1_7 * rMPC_Lam_h4_1) + (rMatB_2_7 * rMPC_Lam_h4_2) + (rMatB_3_7 * rMPC_Lam_h4_3) + (rMatB_4_7 * rMPC_Lam_h4_4) + (rMatB_5_7 * rMPC_Lam_h4_5) + (rMatB_6_7 * rMPC_Lam_h4_6) + (rMatB_7_7 * rMPC_Lam_h4_7) + (rMatB_8_7 * rMPC_Lam_h4_8));
rMPC_U_h3_7 := MIN(100.0, MAX(0.0, rMPC_U_h3_7 - (rMPC_StepAlpha * rMPC_Grad_h3_7)));
rMPC_Grad_h3_8 := (2.0 * rMPC_R_8 * (rMPC_U_h3_8 - rInputU_Ref_8)) + ((rMatB_1_8 * rMPC_Lam_h4_1) + (rMatB_2_8 * rMPC_Lam_h4_2) + (rMatB_3_8 * rMPC_Lam_h4_3) + (rMatB_4_8 * rMPC_Lam_h4_4) + (rMatB_5_8 * rMPC_Lam_h4_5) + (rMatB_6_8 * rMPC_Lam_h4_6) + (rMatB_7_8 * rMPC_Lam_h4_7) + (rMatB_8_8 * rMPC_Lam_h4_8));
rMPC_U_h3_8 := MIN(100.0, MAX(0.0, rMPC_U_h3_8 - (rMPC_StepAlpha * rMPC_Grad_h3_8)));
rMPC_Grad_h4_1 := (2.0 * rMPC_R_1 * (rMPC_U_h4_1 - rInputU_Ref_1)) + ((rMatB_1_1 * rMPC_Lam_h5_1) + (rMatB_2_1 * rMPC_Lam_h5_2) + (rMatB_3_1 * rMPC_Lam_h5_3) + (rMatB_4_1 * rMPC_Lam_h5_4) + (rMatB_5_1 * rMPC_Lam_h5_5) + (rMatB_6_1 * rMPC_Lam_h5_6) + (rMatB_7_1 * rMPC_Lam_h5_7) + (rMatB_8_1 * rMPC_Lam_h5_8));
rMPC_U_h4_1 := MIN(100.0, MAX(0.0, rMPC_U_h4_1 - (rMPC_StepAlpha * rMPC_Grad_h4_1)));
rMPC_Grad_h4_2 := (2.0 * rMPC_R_2 * (rMPC_U_h4_2 - rInputU_Ref_2)) + ((rMatB_1_2 * rMPC_Lam_h5_1) + (rMatB_2_2 * rMPC_Lam_h5_2) + (rMatB_3_2 * rMPC_Lam_h5_3) + (rMatB_4_2 * rMPC_Lam_h5_4) + (rMatB_5_2 * rMPC_Lam_h5_5) + (rMatB_6_2 * rMPC_Lam_h5_6) + (rMatB_7_2 * rMPC_Lam_h5_7) + (rMatB_8_2 * rMPC_Lam_h5_8));
rMPC_U_h4_2 := MIN(100.0, MAX(0.0, rMPC_U_h4_2 - (rMPC_StepAlpha * rMPC_Grad_h4_2)));
rMPC_Grad_h4_3 := (2.0 * rMPC_R_3 * (rMPC_U_h4_3 - rInputU_Ref_3)) + ((rMatB_1_3 * rMPC_Lam_h5_1) + (rMatB_2_3 * rMPC_Lam_h5_2) + (rMatB_3_3 * rMPC_Lam_h5_3) + (rMatB_4_3 * rMPC_Lam_h5_4) + (rMatB_5_3 * rMPC_Lam_h5_5) + (rMatB_6_3 * rMPC_Lam_h5_6) + (rMatB_7_3 * rMPC_Lam_h5_7) + (rMatB_8_3 * rMPC_Lam_h5_8));
rMPC_U_h4_3 := MIN(15.0, MAX(-15.0, rMPC_U_h4_3 - (rMPC_StepAlpha * rMPC_Grad_h4_3)));
rMPC_Grad_h4_4 := (2.0 * rMPC_R_4 * (rMPC_U_h4_4 - rInputU_Ref_4)) + ((rMatB_1_4 * rMPC_Lam_h5_1) + (rMatB_2_4 * rMPC_Lam_h5_2) + (rMatB_3_4 * rMPC_Lam_h5_3) + (rMatB_4_4 * rMPC_Lam_h5_4) + (rMatB_5_4 * rMPC_Lam_h5_5) + (rMatB_6_4 * rMPC_Lam_h5_6) + (rMatB_7_4 * rMPC_Lam_h5_7) + (rMatB_8_4 * rMPC_Lam_h5_8));
rMPC_U_h4_4 := MIN(4.5, MAX(0.0, rMPC_U_h4_4 - (rMPC_StepAlpha * rMPC_Grad_h4_4)));
rMPC_Grad_h4_5 := (2.0 * rMPC_R_5 * (rMPC_U_h4_5 - rInputU_Ref_5)) + ((rMatB_1_5 * rMPC_Lam_h5_1) + (rMatB_2_5 * rMPC_Lam_h5_2) + (rMatB_3_5 * rMPC_Lam_h5_3) + (rMatB_4_5 * rMPC_Lam_h5_4) + (rMatB_5_5 * rMPC_Lam_h5_5) + (rMatB_6_5 * rMPC_Lam_h5_6) + (rMatB_7_5 * rMPC_Lam_h5_7) + (rMatB_8_5 * rMPC_Lam_h5_8));
rMPC_U_h4_5 := MIN(1.0, MAX(0.0, rMPC_U_h4_5 - (rMPC_StepAlpha * rMPC_Grad_h4_5)));
rMPC_Grad_h4_6 := (2.0 * rMPC_R_6 * (rMPC_U_h4_6 - rInputU_Ref_6)) + ((rMatB_1_6 * rMPC_Lam_h5_1) + (rMatB_2_6 * rMPC_Lam_h5_2) + (rMatB_3_6 * rMPC_Lam_h5_3) + (rMatB_4_6 * rMPC_Lam_h5_4) + (rMatB_5_6 * rMPC_Lam_h5_5) + (rMatB_6_6 * rMPC_Lam_h5_6) + (rMatB_7_6 * rMPC_Lam_h5_7) + (rMatB_8_6 * rMPC_Lam_h5_8));
rMPC_U_h4_6 := MIN(100.0, MAX(0.0, rMPC_U_h4_6 - (rMPC_StepAlpha * rMPC_Grad_h4_6)));
rMPC_Grad_h4_7 := (2.0 * rMPC_R_7 * (rMPC_U_h4_7 - rInputU_Ref_7)) + ((rMatB_1_7 * rMPC_Lam_h5_1) + (rMatB_2_7 * rMPC_Lam_h5_2) + (rMatB_3_7 * rMPC_Lam_h5_3) + (rMatB_4_7 * rMPC_Lam_h5_4) + (rMatB_5_7 * rMPC_Lam_h5_5) + (rMatB_6_7 * rMPC_Lam_h5_6) + (rMatB_7_7 * rMPC_Lam_h5_7) + (rMatB_8_7 * rMPC_Lam_h5_8));
rMPC_U_h4_7 := MIN(100.0, MAX(0.0, rMPC_U_h4_7 - (rMPC_StepAlpha * rMPC_Grad_h4_7)));
rMPC_Grad_h4_8 := (2.0 * rMPC_R_8 * (rMPC_U_h4_8 - rInputU_Ref_8)) + ((rMatB_1_8 * rMPC_Lam_h5_1) + (rMatB_2_8 * rMPC_Lam_h5_2) + (rMatB_3_8 * rMPC_Lam_h5_3) + (rMatB_4_8 * rMPC_Lam_h5_4) + (rMatB_5_8 * rMPC_Lam_h5_5) + (rMatB_6_8 * rMPC_Lam_h5_6) + (rMatB_7_8 * rMPC_Lam_h5_7) + (rMatB_8_8 * rMPC_Lam_h5_8));
rMPC_U_h4_8 := MIN(100.0, MAX(0.0, rMPC_U_h4_8 - (rMPC_StepAlpha * rMPC_Grad_h4_8)));
rMPC_Grad_h5_1 := (2.0 * rMPC_R_1 * (rMPC_U_h5_1 - rInputU_Ref_1)) + ((rMatB_1_1 * rMPC_Lam_h6_1) + (rMatB_2_1 * rMPC_Lam_h6_2) + (rMatB_3_1 * rMPC_Lam_h6_3) + (rMatB_4_1 * rMPC_Lam_h6_4) + (rMatB_5_1 * rMPC_Lam_h6_5) + (rMatB_6_1 * rMPC_Lam_h6_6) + (rMatB_7_1 * rMPC_Lam_h6_7) + (rMatB_8_1 * rMPC_Lam_h6_8));
rMPC_U_h5_1 := MIN(100.0, MAX(0.0, rMPC_U_h5_1 - (rMPC_StepAlpha * rMPC_Grad_h5_1)));
rMPC_Grad_h5_2 := (2.0 * rMPC_R_2 * (rMPC_U_h5_2 - rInputU_Ref_2)) + ((rMatB_1_2 * rMPC_Lam_h6_1) + (rMatB_2_2 * rMPC_Lam_h6_2) + (rMatB_3_2 * rMPC_Lam_h6_3) + (rMatB_4_2 * rMPC_Lam_h6_4) + (rMatB_5_2 * rMPC_Lam_h6_5) + (rMatB_6_2 * rMPC_Lam_h6_6) + (rMatB_7_2 * rMPC_Lam_h6_7) + (rMatB_8_2 * rMPC_Lam_h6_8));
rMPC_U_h5_2 := MIN(100.0, MAX(0.0, rMPC_U_h5_2 - (rMPC_StepAlpha * rMPC_Grad_h5_2)));
rMPC_Grad_h5_3 := (2.0 * rMPC_R_3 * (rMPC_U_h5_3 - rInputU_Ref_3)) + ((rMatB_1_3 * rMPC_Lam_h6_1) + (rMatB_2_3 * rMPC_Lam_h6_2) + (rMatB_3_3 * rMPC_Lam_h6_3) + (rMatB_4_3 * rMPC_Lam_h6_4) + (rMatB_5_3 * rMPC_Lam_h6_5) + (rMatB_6_3 * rMPC_Lam_h6_6) + (rMatB_7_3 * rMPC_Lam_h6_7) + (rMatB_8_3 * rMPC_Lam_h6_8));
rMPC_U_h5_3 := MIN(15.0, MAX(-15.0, rMPC_U_h5_3 - (rMPC_StepAlpha * rMPC_Grad_h5_3)));
rMPC_Grad_h5_4 := (2.0 * rMPC_R_4 * (rMPC_U_h5_4 - rInputU_Ref_4)) + ((rMatB_1_4 * rMPC_Lam_h6_1) + (rMatB_2_4 * rMPC_Lam_h6_2) + (rMatB_3_4 * rMPC_Lam_h6_3) + (rMatB_4_4 * rMPC_Lam_h6_4) + (rMatB_5_4 * rMPC_Lam_h6_5) + (rMatB_6_4 * rMPC_Lam_h6_6) + (rMatB_7_4 * rMPC_Lam_h6_7) + (rMatB_8_4 * rMPC_Lam_h6_8));
rMPC_U_h5_4 := MIN(4.5, MAX(0.0, rMPC_U_h5_4 - (rMPC_StepAlpha * rMPC_Grad_h5_4)));
rMPC_Grad_h5_5 := (2.0 * rMPC_R_5 * (rMPC_U_h5_5 - rInputU_Ref_5)) + ((rMatB_1_5 * rMPC_Lam_h6_1) + (rMatB_2_5 * rMPC_Lam_h6_2) + (rMatB_3_5 * rMPC_Lam_h6_3) + (rMatB_4_5 * rMPC_Lam_h6_4) + (rMatB_5_5 * rMPC_Lam_h6_5) + (rMatB_6_5 * rMPC_Lam_h6_6) + (rMatB_7_5 * rMPC_Lam_h6_7) + (rMatB_8_5 * rMPC_Lam_h6_8));
rMPC_U_h5_5 := MIN(1.0, MAX(0.0, rMPC_U_h5_5 - (rMPC_StepAlpha * rMPC_Grad_h5_5)));
rMPC_Grad_h5_6 := (2.0 * rMPC_R_6 * (rMPC_U_h5_6 - rInputU_Ref_6)) + ((rMatB_1_6 * rMPC_Lam_h6_1) + (rMatB_2_6 * rMPC_Lam_h6_2) + (rMatB_3_6 * rMPC_Lam_h6_3) + (rMatB_4_6 * rMPC_Lam_h6_4) + (rMatB_5_6 * rMPC_Lam_h6_5) + (rMatB_6_6 * rMPC_Lam_h6_6) + (rMatB_7_6 * rMPC_Lam_h6_7) + (rMatB_8_6 * rMPC_Lam_h6_8));
rMPC_U_h5_6 := MIN(100.0, MAX(0.0, rMPC_U_h5_6 - (rMPC_StepAlpha * rMPC_Grad_h5_6)));
rMPC_Grad_h5_7 := (2.0 * rMPC_R_7 * (rMPC_U_h5_7 - rInputU_Ref_7)) + ((rMatB_1_7 * rMPC_Lam_h6_1) + (rMatB_2_7 * rMPC_Lam_h6_2) + (rMatB_3_7 * rMPC_Lam_h6_3) + (rMatB_4_7 * rMPC_Lam_h6_4) + (rMatB_5_7 * rMPC_Lam_h6_5) + (rMatB_6_7 * rMPC_Lam_h6_6) + (rMatB_7_7 * rMPC_Lam_h6_7) + (rMatB_8_7 * rMPC_Lam_h6_8));
rMPC_U_h5_7 := MIN(100.0, MAX(0.0, rMPC_U_h5_7 - (rMPC_StepAlpha * rMPC_Grad_h5_7)));
rMPC_Grad_h5_8 := (2.0 * rMPC_R_8 * (rMPC_U_h5_8 - rInputU_Ref_8)) + ((rMatB_1_8 * rMPC_Lam_h6_1) + (rMatB_2_8 * rMPC_Lam_h6_2) + (rMatB_3_8 * rMPC_Lam_h6_3) + (rMatB_4_8 * rMPC_Lam_h6_4) + (rMatB_5_8 * rMPC_Lam_h6_5) + (rMatB_6_8 * rMPC_Lam_h6_6) + (rMatB_7_8 * rMPC_Lam_h6_7) + (rMatB_8_8 * rMPC_Lam_h6_8));
rMPC_U_h5_8 := MIN(100.0, MAX(0.0, rMPC_U_h5_8 - (rMPC_StepAlpha * rMPC_Grad_h5_8)));
rMPC_Grad_h6_1 := (2.0 * rMPC_R_1 * (rMPC_U_h6_1 - rInputU_Ref_1)) + ((rMatB_1_1 * rMPC_Lam_h7_1) + (rMatB_2_1 * rMPC_Lam_h7_2) + (rMatB_3_1 * rMPC_Lam_h7_3) + (rMatB_4_1 * rMPC_Lam_h7_4) + (rMatB_5_1 * rMPC_Lam_h7_5) + (rMatB_6_1 * rMPC_Lam_h7_6) + (rMatB_7_1 * rMPC_Lam_h7_7) + (rMatB_8_1 * rMPC_Lam_h7_8));
rMPC_U_h6_1 := MIN(100.0, MAX(0.0, rMPC_U_h6_1 - (rMPC_StepAlpha * rMPC_Grad_h6_1)));
rMPC_Grad_h6_2 := (2.0 * rMPC_R_2 * (rMPC_U_h6_2 - rInputU_Ref_2)) + ((rMatB_1_2 * rMPC_Lam_h7_1) + (rMatB_2_2 * rMPC_Lam_h7_2) + (rMatB_3_2 * rMPC_Lam_h7_3) + (rMatB_4_2 * rMPC_Lam_h7_4) + (rMatB_5_2 * rMPC_Lam_h7_5) + (rMatB_6_2 * rMPC_Lam_h7_6) + (rMatB_7_2 * rMPC_Lam_h7_7) + (rMatB_8_2 * rMPC_Lam_h7_8));
rMPC_U_h6_2 := MIN(100.0, MAX(0.0, rMPC_U_h6_2 - (rMPC_StepAlpha * rMPC_Grad_h6_2)));
rMPC_Grad_h6_3 := (2.0 * rMPC_R_3 * (rMPC_U_h6_3 - rInputU_Ref_3)) + ((rMatB_1_3 * rMPC_Lam_h7_1) + (rMatB_2_3 * rMPC_Lam_h7_2) + (rMatB_3_3 * rMPC_Lam_h7_3) + (rMatB_4_3 * rMPC_Lam_h7_4) + (rMatB_5_3 * rMPC_Lam_h7_5) + (rMatB_6_3 * rMPC_Lam_h7_6) + (rMatB_7_3 * rMPC_Lam_h7_7) + (rMatB_8_3 * rMPC_Lam_h7_8));
rMPC_U_h6_3 := MIN(15.0, MAX(-15.0, rMPC_U_h6_3 - (rMPC_StepAlpha * rMPC_Grad_h6_3)));
rMPC_Grad_h6_4 := (2.0 * rMPC_R_4 * (rMPC_U_h6_4 - rInputU_Ref_4)) + ((rMatB_1_4 * rMPC_Lam_h7_1) + (rMatB_2_4 * rMPC_Lam_h7_2) + (rMatB_3_4 * rMPC_Lam_h7_3) + (rMatB_4_4 * rMPC_Lam_h7_4) + (rMatB_5_4 * rMPC_Lam_h7_5) + (rMatB_6_4 * rMPC_Lam_h7_6) + (rMatB_7_4 * rMPC_Lam_h7_7) + (rMatB_8_4 * rMPC_Lam_h7_8));
rMPC_U_h6_4 := MIN(4.5, MAX(0.0, rMPC_U_h6_4 - (rMPC_StepAlpha * rMPC_Grad_h6_4)));
rMPC_Grad_h6_5 := (2.0 * rMPC_R_5 * (rMPC_U_h6_5 - rInputU_Ref_5)) + ((rMatB_1_5 * rMPC_Lam_h7_1) + (rMatB_2_5 * rMPC_Lam_h7_2) + (rMatB_3_5 * rMPC_Lam_h7_3) + (rMatB_4_5 * rMPC_Lam_h7_4) + (rMatB_5_5 * rMPC_Lam_h7_5) + (rMatB_6_5 * rMPC_Lam_h7_6) + (rMatB_7_5 * rMPC_Lam_h7_7) + (rMatB_8_5 * rMPC_Lam_h7_8));
rMPC_U_h6_5 := MIN(1.0, MAX(0.0, rMPC_U_h6_5 - (rMPC_StepAlpha * rMPC_Grad_h6_5)));
rMPC_Grad_h6_6 := (2.0 * rMPC_R_6 * (rMPC_U_h6_6 - rInputU_Ref_6)) + ((rMatB_1_6 * rMPC_Lam_h7_1) + (rMatB_2_6 * rMPC_Lam_h7_2) + (rMatB_3_6 * rMPC_Lam_h7_3) + (rMatB_4_6 * rMPC_Lam_h7_4) + (rMatB_5_6 * rMPC_Lam_h7_5) + (rMatB_6_6 * rMPC_Lam_h7_6) + (rMatB_7_6 * rMPC_Lam_h7_7) + (rMatB_8_6 * rMPC_Lam_h7_8));
rMPC_U_h6_6 := MIN(100.0, MAX(0.0, rMPC_U_h6_6 - (rMPC_StepAlpha * rMPC_Grad_h6_6)));
rMPC_Grad_h6_7 := (2.0 * rMPC_R_7 * (rMPC_U_h6_7 - rInputU_Ref_7)) + ((rMatB_1_7 * rMPC_Lam_h7_1) + (rMatB_2_7 * rMPC_Lam_h7_2) + (rMatB_3_7 * rMPC_Lam_h7_3) + (rMatB_4_7 * rMPC_Lam_h7_4) + (rMatB_5_7 * rMPC_Lam_h7_5) + (rMatB_6_7 * rMPC_Lam_h7_6) + (rMatB_7_7 * rMPC_Lam_h7_7) + (rMatB_8_7 * rMPC_Lam_h7_8));
rMPC_U_h6_7 := MIN(100.0, MAX(0.0, rMPC_U_h6_7 - (rMPC_StepAlpha * rMPC_Grad_h6_7)));
rMPC_Grad_h6_8 := (2.0 * rMPC_R_8 * (rMPC_U_h6_8 - rInputU_Ref_8)) + ((rMatB_1_8 * rMPC_Lam_h7_1) + (rMatB_2_8 * rMPC_Lam_h7_2) + (rMatB_3_8 * rMPC_Lam_h7_3) + (rMatB_4_8 * rMPC_Lam_h7_4) + (rMatB_5_8 * rMPC_Lam_h7_5) + (rMatB_6_8 * rMPC_Lam_h7_6) + (rMatB_7_8 * rMPC_Lam_h7_7) + (rMatB_8_8 * rMPC_Lam_h7_8));
rMPC_U_h6_8 := MIN(100.0, MAX(0.0, rMPC_U_h6_8 - (rMPC_StepAlpha * rMPC_Grad_h6_8)));
rMPC_Grad_h7_1 := (2.0 * rMPC_R_1 * (rMPC_U_h7_1 - rInputU_Ref_1)) + ((rMatB_1_1 * rMPC_Lam_h8_1) + (rMatB_2_1 * rMPC_Lam_h8_2) + (rMatB_3_1 * rMPC_Lam_h8_3) + (rMatB_4_1 * rMPC_Lam_h8_4) + (rMatB_5_1 * rMPC_Lam_h8_5) + (rMatB_6_1 * rMPC_Lam_h8_6) + (rMatB_7_1 * rMPC_Lam_h8_7) + (rMatB_8_1 * rMPC_Lam_h8_8));
rMPC_U_h7_1 := MIN(100.0, MAX(0.0, rMPC_U_h7_1 - (rMPC_StepAlpha * rMPC_Grad_h7_1)));
rMPC_Grad_h7_2 := (2.0 * rMPC_R_2 * (rMPC_U_h7_2 - rInputU_Ref_2)) + ((rMatB_1_2 * rMPC_Lam_h8_1) + (rMatB_2_2 * rMPC_Lam_h8_2) + (rMatB_3_2 * rMPC_Lam_h8_3) + (rMatB_4_2 * rMPC_Lam_h8_4) + (rMatB_5_2 * rMPC_Lam_h8_5) + (rMatB_6_2 * rMPC_Lam_h8_6) + (rMatB_7_2 * rMPC_Lam_h8_7) + (rMatB_8_2 * rMPC_Lam_h8_8));
rMPC_U_h7_2 := MIN(100.0, MAX(0.0, rMPC_U_h7_2 - (rMPC_StepAlpha * rMPC_Grad_h7_2)));
rMPC_Grad_h7_3 := (2.0 * rMPC_R_3 * (rMPC_U_h7_3 - rInputU_Ref_3)) + ((rMatB_1_3 * rMPC_Lam_h8_1) + (rMatB_2_3 * rMPC_Lam_h8_2) + (rMatB_3_3 * rMPC_Lam_h8_3) + (rMatB_4_3 * rMPC_Lam_h8_4) + (rMatB_5_3 * rMPC_Lam_h8_5) + (rMatB_6_3 * rMPC_Lam_h8_6) + (rMatB_7_3 * rMPC_Lam_h8_7) + (rMatB_8_3 * rMPC_Lam_h8_8));
rMPC_U_h7_3 := MIN(15.0, MAX(-15.0, rMPC_U_h7_3 - (rMPC_StepAlpha * rMPC_Grad_h7_3)));
rMPC_Grad_h7_4 := (2.0 * rMPC_R_4 * (rMPC_U_h7_4 - rInputU_Ref_4)) + ((rMatB_1_4 * rMPC_Lam_h8_1) + (rMatB_2_4 * rMPC_Lam_h8_2) + (rMatB_3_4 * rMPC_Lam_h8_3) + (rMatB_4_4 * rMPC_Lam_h8_4) + (rMatB_5_4 * rMPC_Lam_h8_5) + (rMatB_6_4 * rMPC_Lam_h8_6) + (rMatB_7_4 * rMPC_Lam_h8_7) + (rMatB_8_4 * rMPC_Lam_h8_8));
rMPC_U_h7_4 := MIN(4.5, MAX(0.0, rMPC_U_h7_4 - (rMPC_StepAlpha * rMPC_Grad_h7_4)));
rMPC_Grad_h7_5 := (2.0 * rMPC_R_5 * (rMPC_U_h7_5 - rInputU_Ref_5)) + ((rMatB_1_5 * rMPC_Lam_h8_1) + (rMatB_2_5 * rMPC_Lam_h8_2) + (rMatB_3_5 * rMPC_Lam_h8_3) + (rMatB_4_5 * rMPC_Lam_h8_4) + (rMatB_5_5 * rMPC_Lam_h8_5) + (rMatB_6_5 * rMPC_Lam_h8_6) + (rMatB_7_5 * rMPC_Lam_h8_7) + (rMatB_8_5 * rMPC_Lam_h8_8));
rMPC_U_h7_5 := MIN(1.0, MAX(0.0, rMPC_U_h7_5 - (rMPC_StepAlpha * rMPC_Grad_h7_5)));
rMPC_Grad_h7_6 := (2.0 * rMPC_R_6 * (rMPC_U_h7_6 - rInputU_Ref_6)) + ((rMatB_1_6 * rMPC_Lam_h8_1) + (rMatB_2_6 * rMPC_Lam_h8_2) + (rMatB_3_6 * rMPC_Lam_h8_3) + (rMatB_4_6 * rMPC_Lam_h8_4) + (rMatB_5_6 * rMPC_Lam_h8_5) + (rMatB_6_6 * rMPC_Lam_h8_6) + (rMatB_7_6 * rMPC_Lam_h8_7) + (rMatB_8_6 * rMPC_Lam_h8_8));
rMPC_U_h7_6 := MIN(100.0, MAX(0.0, rMPC_U_h7_6 - (rMPC_StepAlpha * rMPC_Grad_h7_6)));
rMPC_Grad_h7_7 := (2.0 * rMPC_R_7 * (rMPC_U_h7_7 - rInputU_Ref_7)) + ((rMatB_1_7 * rMPC_Lam_h8_1) + (rMatB_2_7 * rMPC_Lam_h8_2) + (rMatB_3_7 * rMPC_Lam_h8_3) + (rMatB_4_7 * rMPC_Lam_h8_4) + (rMatB_5_7 * rMPC_Lam_h8_5) + (rMatB_6_7 * rMPC_Lam_h8_6) + (rMatB_7_7 * rMPC_Lam_h8_7) + (rMatB_8_7 * rMPC_Lam_h8_8));
rMPC_U_h7_7 := MIN(100.0, MAX(0.0, rMPC_U_h7_7 - (rMPC_StepAlpha * rMPC_Grad_h7_7)));
rMPC_Grad_h7_8 := (2.0 * rMPC_R_8 * (rMPC_U_h7_8 - rInputU_Ref_8)) + ((rMatB_1_8 * rMPC_Lam_h8_1) + (rMatB_2_8 * rMPC_Lam_h8_2) + (rMatB_3_8 * rMPC_Lam_h8_3) + (rMatB_4_8 * rMPC_Lam_h8_4) + (rMatB_5_8 * rMPC_Lam_h8_5) + (rMatB_6_8 * rMPC_Lam_h8_6) + (rMatB_7_8 * rMPC_Lam_h8_7) + (rMatB_8_8 * rMPC_Lam_h8_8));
rMPC_U_h7_8 := MIN(100.0, MAX(0.0, rMPC_U_h7_8 - (rMPC_StepAlpha * rMPC_Grad_h7_8)));

(* Convergence Diagnostic Check *)
IF (ABS(rMPC_PrevCost - rMPC_TotalCost) <= 1.0) OR (rMPC_TotalCost < 50.0) THEN
    bMPC_Converged := TRUE;
ELSE
    bMPC_Converged := FALSE;
END_IF;
rMPC_PrevCost := rMPC_TotalCost;

(* Step 3: Extract Optimal First-Stage Control u_h0[1..8] & Enforce Asymmetric Actuator Slew-Rate Limits *)
rInputU_1 := rMPC_U_h0_1;
IF (rInputU_1 - rInputU_Prev_1) > (8.00 * rDtSec) THEN
    rInputU_1 := rInputU_Prev_1 + (8.00 * rDtSec);
ELSIF (rInputU_Prev_1 - rInputU_1) > (8.00 * rDtSec) THEN
    rInputU_1 := rInputU_Prev_1 - (8.00 * rDtSec);
END_IF;
rInputU_Prev_1 := rInputU_1;
rInputU_2 := rMPC_U_h0_2;
IF (rInputU_2 - rInputU_Prev_2) > (12.00 * rDtSec) THEN
    rInputU_2 := rInputU_Prev_2 + (12.00 * rDtSec);
ELSIF (rInputU_Prev_2 - rInputU_2) > (12.00 * rDtSec) THEN
    rInputU_2 := rInputU_Prev_2 - (12.00 * rDtSec);
END_IF;
rInputU_Prev_2 := rInputU_2;
rInputU_3 := rMPC_U_h0_3;
IF (rInputU_3 - rInputU_Prev_3) > (10.00 * rDtSec) THEN
    rInputU_3 := rInputU_Prev_3 + (10.00 * rDtSec);
ELSIF (rInputU_Prev_3 - rInputU_3) > (10.00 * rDtSec) THEN
    rInputU_3 := rInputU_Prev_3 - (10.00 * rDtSec);
END_IF;
rInputU_Prev_3 := rInputU_3;
rInputU_4 := rMPC_U_h0_4;
IF (rInputU_4 - rInputU_Prev_4) > (0.35 * rDtSec) THEN
    rInputU_4 := rInputU_Prev_4 + (0.35 * rDtSec);
ELSIF (rInputU_Prev_4 - rInputU_4) > (0.35 * rDtSec) THEN
    rInputU_4 := rInputU_Prev_4 - (0.35 * rDtSec);
END_IF;
rInputU_Prev_4 := rInputU_4;
rInputU_5 := rMPC_U_h0_5;
IF (rInputU_5 - rInputU_Prev_5) > (0.50 * rDtSec) THEN
    rInputU_5 := rInputU_Prev_5 + (0.50 * rDtSec);
ELSIF (rInputU_Prev_5 - rInputU_5) > (0.50 * rDtSec) THEN
    rInputU_5 := rInputU_Prev_5 - (0.50 * rDtSec);
END_IF;
rInputU_Prev_5 := rInputU_5;
rInputU_6 := rMPC_U_h0_6;
IF (rInputU_6 - rInputU_Prev_6) > (10.00 * rDtSec) THEN
    rInputU_6 := rInputU_Prev_6 + (10.00 * rDtSec);
ELSIF (rInputU_Prev_6 - rInputU_6) > (10.00 * rDtSec) THEN
    rInputU_6 := rInputU_Prev_6 - (10.00 * rDtSec);
END_IF;
rInputU_Prev_6 := rInputU_6;
rInputU_7 := rMPC_U_h0_7;
IF (rInputU_7 - rInputU_Prev_7) > (10.00 * rDtSec) THEN
    rInputU_7 := rInputU_Prev_7 + (10.00 * rDtSec);
ELSIF (rInputU_Prev_7 - rInputU_7) > (10.00 * rDtSec) THEN
    rInputU_7 := rInputU_Prev_7 - (10.00 * rDtSec);
END_IF;
rInputU_Prev_7 := rInputU_7;
rInputU_8 := rMPC_U_h0_8;
IF (rInputU_8 - rInputU_Prev_8) > (12.00 * rDtSec) THEN
    rInputU_8 := rInputU_Prev_8 + (12.00 * rDtSec);
ELSIF (rInputU_Prev_8 - rInputU_8) > (12.00 * rDtSec) THEN
    rInputU_8 := rInputU_Prev_8 - (12.00 * rDtSec);
END_IF;
rInputU_Prev_8 := rInputU_8;

(* Step 4: Sparging Water 78.0 [deg C] Precision Cascade PID + Split-Range Steam/Cold-Trim Mixing *)
IF (iPackMLState = 5) AND ((iLauterSubPhase = 1) OR (iLauterSubPhase >= 4)) THEN
    (* Closed-loop sparge header temperature trim around 78.0 deg C *)
    rPID_SpargeTemp_Integ := rPID_SpargeTemp_Integ + (0.45 * (rRecipeSpargeTempSP_DegC - rVotedSpargeTemp_DegC) * rDtSec);
    rPID_SpargeTemp_Integ := MIN(45.0, MAX(-45.0, rPID_SpargeTemp_Integ));
    rPID_SpargeTemp_Out := 50.0 + (6.5 * (rRecipeSpargeTempSP_DegC - rVotedSpargeTemp_DegC)) + rPID_SpargeTemp_Integ + (1.2 * ((rRecipeSpargeTempSP_DegC - rVotedSpargeTemp_DegC) - rPID_SpargeTemp_PrevErr) / rDtSec);
    rPID_SpargeTemp_PrevErr := rRecipeSpargeTempSP_DegC - rVotedSpargeTemp_DegC;
    rPID_SpargeTemp_Out := MIN(100.0, MAX(0.0, rPID_SpargeTemp_Out));
    (* Split-range actuation: 50..100% opens Steam Heating Valve; 0..50% opens Cold Trim Valve *)
    IF (rPID_SpargeTemp_Out >= 50.0) THEN
        rCmdSpargeHotSteamValve_Pct := MIN(100.0, MAX(0.0, (0.7 * ((rPID_SpargeTemp_Out - 50.0) * 2.0)) + (0.3 * rInputU_7)));
        rCmdSpargeColdTrimValve_Pct := 0.0;
    ELSE
        rCmdSpargeHotSteamValve_Pct := 0.0;
        rCmdSpargeColdTrimValve_Pct := MIN(100.0, MAX(0.0, (0.7 * ((50.0 - rPID_SpargeTemp_Out) * 2.0)) + (0.3 * rInputU_8)));
    END_IF;
ELSE
    rPID_SpargeTemp_Integ := 0.0;
    rCmdSpargeHotSteamValve_Pct := 0.0;
    rCmdSpargeColdTrimValve_Pct := 0.0;
END_IF;

(* Step 5: Optical Turbidity Photometer Closed-Loop Vorlauf / Kettle 3-Way Valve Cascade *)
IF (iPackMLState = 5) AND (iLauterSubPhase >= 4) AND (iLauterSubPhase <= 8) THEN
    IF (rVotedTurbidity_EBC <= rRecipeVorlaufClearLimitEBC) THEN
        rVorlaufClearTimerSec := rVorlaufClearTimerSec + rDtSec;
        rVorlaufDirtyTimerSec := 0.0;
    ELSIF (rVotedTurbidity_EBC >= rRecipeVorlaufRevertLimitEBC) THEN
        rVorlaufDirtyTimerSec := rVorlaufDirtyTimerSec + rDtSec;
        rVorlaufClearTimerSec := 0.0;
    ELSE
        (* Inside hysteresis deadband 12..25 EBC: decay timers gently *)
        rVorlaufClearTimerSec := MAX(0.0, rVorlaufClearTimerSec - 0.5 * rDtSec);
        rVorlaufDirtyTimerSec := MAX(0.0, rVorlaufDirtyTimerSec - 0.5 * rDtSec);
    END_IF;
    IF (rVorlaufClearTimerSec >= 12.0) THEN
        bVorlaufAutoKettleLatched := TRUE;
        bVorlaufPassed := TRUE;
    ELSIF (rVorlaufDirtyTimerSec >= 4.0) THEN
        bVorlaufAutoKettleLatched := FALSE;
    END_IF;
ELSE
    rVorlaufClearTimerSec := 0.0;
    rVorlaufDirtyTimerSec := 0.0;
    bVorlaufAutoKettleLatched := FALSE;
END_IF;

IF (iPackMLState = 5) AND bVorlaufAutoKettleLatched AND (iLauterSubPhase >= 5) AND (iLauterSubPhase <= 8) AND bWortKettleReadyPermissive THEN
    bCmdKettleWortRouteActive := TRUE;
    rCmdVorlaufRecircValve_Pct := 0.0; (* 0% Recirc = 100% Forward to Wort Kettle *)
ELSE
    bCmdKettleWortRouteActive := FALSE;
    rCmdVorlaufRecircValve_Pct := 100.0; (* Closed-loop Vorlauf recirculation over grant *)
END_IF;

(* Step 6: Radial 4-Zone Differential Pressure Channeling Equalizer *)
rZone1Bias := MIN(15.0, MAX(-15.0, 0.85 * (rDiffPressZone1_Mbar - rZoneMeanDiffPress)));
rZone2Bias := MIN(15.0, MAX(-15.0, 0.85 * (rDiffPressZone2_Mbar - rZoneMeanDiffPress)));
rZone3Bias := MIN(15.0, MAX(-15.0, 0.85 * (rDiffPressZone3_Mbar - rZoneMeanDiffPress)));
rZone4Bias := MIN(15.0, MAX(-15.0, 0.85 * (rDiffPressZone4_Mbar - rZoneMeanDiffPress)));

(* ==================================================================================================================== *)
(* PHASE 4: 17-STATE DETERMINISTIC PRODUCTION PACKML FINITE STATE MACHINE (ISA-TR88.00.02 STATES 0..16)                *)
(* ==================================================================================================================== *)

(* State Entry Dwell Timer Maintenance *)
IF (iPackMLState <> iPackMLPrevState) THEN
    rStateDwellTimerSec := 0.0;
    iPackMLPrevState := iPackMLState;
ELSE
    rStateDwellTimerSec := rStateDwellTimerSec + rDtSec;
END_IF;

(* Global Safety & Operator Abort / Stop Pre-Emption Rules *)
IF bEmergencyTripActive OR bLauterAbortPB THEN
    IF (iPackMLState <> 14) AND (iPackMLState <> 15) THEN
        iPackMLState := 14; (* Transition immediately to ABORTING *)
    END_IF;
ELSIF bLauterStopPB AND (iPackMLState <> 1) AND (iPackMLState <> 14) AND (iPackMLState <> 15) AND (iPackMLState <> 16) THEN
    iPackMLState := 1; (* Controlled normal stop *)
END_IF;

CASE iPackMLState OF
    0: (* === STATE 0: UNDEFINED / POWER-ON INITIALIZATION === *)
        rCmdRunoffPumpVFD_Pct := 0.0;
        rCmdZone1DrawValve_Pct := 0.0; rCmdZone2DrawValve_Pct := 0.0;
        rCmdZone3DrawValve_Pct := 0.0; rCmdZone4DrawValve_Pct := 0.0;
        rCmdSpargeFlowValve_Pct := 0.0;
        rCmdRakeLiftTargetPos_Mm := 600.0;
        rCmdRakeLiftServo_Pct := 0.0;
        rCmdRakeRotSpeed_Rpm := 0.0;
        bCmdRakeDriveEnable := FALSE;
        bCmdHydHPU_PumpEnable := FALSE;
        bCmdUnderletValveOpen := FALSE;
        bCmdSpentGrainPlowLower := FALSE; bCmdSpentGrainPlowRaise := FALSE;
        bCmdSpentGrainChuteOpen := FALSE; bCmdSpentGrainAugerRun := FALSE;
        bCmdCIP_SprayBallEnable := FALSE; bCmdCIP_SubScreenFlush := FALSE;
        IF bFirstScanInitDone THEN
            iPackMLState := 1; (* Transition to STOPPED *)
        END_IF;

    1: (* === STATE 1: STOPPED === *)
        rCmdRunoffPumpVFD_Pct := 0.0;
        rCmdZone1DrawValve_Pct := 0.0; rCmdZone2DrawValve_Pct := 0.0;
        rCmdZone3DrawValve_Pct := 0.0; rCmdZone4DrawValve_Pct := 0.0;
        rCmdSpargeFlowValve_Pct := 0.0;
        rCmdRakeRotSpeed_Rpm := 0.0;
        bCmdRakeDriveEnable := FALSE;
        bCmdHydHPU_PumpEnable := FALSE;
        bCmdUnderletValveOpen := FALSE;
        bCmdSpentGrainPlowLower := FALSE; bCmdSpentGrainPlowRaise := TRUE;
        bCmdSpentGrainChuteOpen := FALSE; bCmdSpentGrainAugerRun := FALSE;
        bCmdCIP_SprayBallEnable := FALSE; bCmdCIP_SubScreenFlush := FALSE;
        iLauterSubPhase := 0;
        IF bLauterResetPB AND bSafetyCircuitHealthy_PL_e AND bLauterExecuteSystem THEN
            iPackMLState := 8; (* Transition to RESETTING *)
        END_IF;

    2: (* === STATE 2: STARTING (Hydraulic HPU Prime, Rake Park Verification, Seal Checks) === *)
        bCmdHydHPU_PumpEnable := TRUE;
        rCmdRakeLiftTargetPos_Mm := 580.0;
        rCmdRakeLiftServo_Pct := MIN(60.0, MAX(-60.0, 0.8 * (rCmdRakeLiftTargetPos_Mm - rVotedRakeHeight_Mm)));
        rCmdRakeRotSpeed_Rpm := 0.0;
        bCmdRakeDriveEnable := FALSE;
        rCmdRunoffPumpVFD_Pct := 0.0;
        IF (rHydHPU_Pressure_Bar >= 125.0) AND (rVotedRakeHeight_Mm >= 550.0) AND (rStateDwellTimerSec >= 3.0) THEN
            IF bLauterCIPModeSelect THEN
                iLauterSubPhase := 10; (* Enter CIP Sanitation *)
            ELSE
                iLauterSubPhase := 1; (* Enter Sub-Phase 1: Underlet Pre-Heat *)
            END_IF;
            rSubPhaseElapsedSec := 0.0;
            rBatchElapsedTimeSec := 0.0;
            rTotalWortCollected_HL := 0.0;
            rTotalSpargeWaterUsed_HL := 0.0;
            rExtractMassCollected_Kg := 0.0;
            bUnderletComplete := FALSE; bMashSettledComplete := FALSE;
            bVorlaufPassed := FALSE; bFirstWortComplete := FALSE;
            bSpargeComplete := FALSE; bFinalDrainComplete := FALSE;
            bSpentGrainPlowComplete := FALSE; bCIPSequenceComplete := FALSE;
            bSPC_BatchSampleRecorded := FALSE;
            iPackMLState := 5; (* Transition to EXECUTE *)
        END_IF;

    3: (* === STATE 3: IDLE (Lauter Tun Ready & Armed for Batch Start) === *)
        bCmdHydHPU_PumpEnable := TRUE;
        rCmdRakeLiftTargetPos_Mm := 580.0;
        rCmdRakeLiftServo_Pct := MIN(35.0, MAX(-35.0, 0.5 * (rCmdRakeLiftTargetPos_Mm - rVotedRakeHeight_Mm)));
        rCmdRunoffPumpVFD_Pct := 0.0;
        rCmdSpargeFlowValve_Pct := 0.0;
        bCmdRakeDriveEnable := FALSE;
        IF bLauterStartBatchPB AND bSafetyCircuitHealthy_PL_e AND bLauterExecuteSystem THEN
            iPackMLState := 2; (* Transition to STARTING *)
        END_IF;

    4: (* === STATE 4: SUSPENDED (Downstream Wort Kettle Full / Upstream Hold) === *)
        rCmdRunoffPumpVFD_Pct := 0.0;
        rCmdZone1DrawValve_Pct := 5.0; rCmdZone2DrawValve_Pct := 5.0;
        rCmdZone3DrawValve_Pct := 5.0; rCmdZone4DrawValve_Pct := 5.0;
        rCmdSpargeFlowValve_Pct := 0.0;
        rCmdRakeRotSpeed_Rpm := 0.2; (* Very slow keep-alive anti-seize rotation *)
        bCmdRakeDriveEnable := TRUE;
        rCmdRakeLiftTargetPos_Mm := 520.0;
        rCmdRakeLiftServo_Pct := MIN(40.0, MAX(-40.0, 0.6 * (rCmdRakeLiftTargetPos_Mm - rVotedRakeHeight_Mm)));
        IF bLauterUnsuspendPB OR bWortKettleReadyPermissive THEN
            IF (rStateDwellTimerSec >= 2.0) THEN
                iPackMLState := 13; (* Transition to UNSUSPENDING *)
            END_IF;
        END_IF;

    5: (* === STATE 5: EXECUTE (Active 11-Sub-Phase Automated Lautering & Clarification) === *)
        rBatchElapsedTimeSec := rBatchElapsedTimeSec + rDtSec;
        rSubPhaseElapsedSec := rSubPhaseElapsedSec + rDtSec;
        bCmdHydHPU_PumpEnable := TRUE;

        (* Check operator Hold or downstream Kettle Suspend *)
        IF bLauterHoldPB THEN
            iPackMLState := 9; (* Transition to HOLDING *)
        ELSIF bLauterSuspendPB OR (NOT bWortKettleReadyPermissive AND (iLauterSubPhase >= 5) AND (iLauterSubPhase <= 8)) THEN
            iPackMLState := 12; (* Transition to SUSPENDING *)
        END_IF;

        (* Integrate collected kettle wort volume, sparge volume, and extract mass *)
        IF bCmdKettleWortRouteActive AND (rVotedRunoffFlow_HLH > 5.0) THEN
            rTotalWortCollected_HL := rTotalWortCollected_HL + (rVotedRunoffFlow_HLH * (rDtSec / 3600.0));
            rExtractMassCollected_Kg := rExtractMassCollected_Kg + (rVotedRunoffFlow_HLH * (rDtSec / 3600.0) * rWortExtractOnlinePlato * 1.04);
            rBatchExtractRecovery_Pct := MIN(100.0, (rExtractMassCollected_Kg / MAX(1000.0, rTheoreticalExtract_Kg)) * 100.0);
        END_IF;
        IF (rFlowSpargeWaterActual_HLH > 2.0) THEN
            rTotalSpargeWaterUsed_HL := rTotalSpargeWaterUsed_HL + (rFlowSpargeWaterActual_HLH * (rDtSec / 3600.0));
        END_IF;

        CASE iLauterSubPhase OF
            0: (* Sub-Phase 0: Safe Standby inside Execute *)
                iLauterSubPhase := 1;
                rSubPhaseElapsedSec := 0.0;

            1: (* Sub-Phase 1: Underlet Pre-Heat Water Cushion below False Bottom *)
                bCmdUnderletValveOpen := TRUE;
                rCmdRunoffPumpVFD_Pct := 0.0;
                rCmdZone1DrawValve_Pct := 25.0; rCmdZone2DrawValve_Pct := 25.0;
                rCmdZone3DrawValve_Pct := 25.0; rCmdZone4DrawValve_Pct := 25.0;
                rCmdSpargeFlowValve_Pct := 0.0;
                rCmdRakeLiftTargetPos_Mm := 550.0;
                rCmdRakeLiftServo_Pct := MIN(50.0, MAX(-50.0, 0.7 * (rCmdRakeLiftTargetPos_Mm - rVotedRakeHeight_Mm)));
                bCmdRakeDriveEnable := FALSE;
                IF (rLevelLauterLiquid_Mm >= 35.0) AND (rSubPhaseElapsedSec >= 45.0) THEN
                    bUnderletComplete := TRUE;
                    bCmdUnderletValveOpen := FALSE;
                    iLauterSubPhase := 2;
                    rSubPhaseElapsedSec := 0.0;
                END_IF;

            2: (* Sub-Phase 2: Mash Transfer & Rotary Bed Leveling Distribution *)
                bCmdUnderletValveOpen := FALSE;
                rCmdRunoffPumpVFD_Pct := 0.0;
                rCmdZone1DrawValve_Pct := 0.0; rCmdZone2DrawValve_Pct := 0.0;
                rCmdZone3DrawValve_Pct := 0.0; rCmdZone4DrawValve_Pct := 0.0;
                bCmdRakeDriveEnable := TRUE;
                rCmdRakeRotSpeed_Rpm := 1.2; (* Gentle leveling pass *)
                rCmdRakeLiftTargetPos_Mm := 320.0;
                rCmdRakeLiftServo_Pct := MIN(50.0, MAX(-50.0, 0.8 * (rCmdRakeLiftTargetPos_Mm - rVotedRakeHeight_Mm)));
                IF bMashTransferComplete AND (rSubPhaseElapsedSec >= 30.0) THEN
                    iLauterSubPhase := 3;
                    rSubPhaseElapsedSec := 0.0;
                END_IF;

            3: (* Sub-Phase 3: Quiescent Mash Bed Settling Rest (Natural Filter Bed Formation) *)
                rCmdRunoffPumpVFD_Pct := 0.0;
                rCmdRakeRotSpeed_Rpm := 0.0;
                bCmdRakeDriveEnable := FALSE;
                rCmdRakeLiftTargetPos_Mm := 580.0; (* Lift knives clear out of settling bed *)
                rCmdRakeLiftServo_Pct := MIN(60.0, MAX(-60.0, 0.8 * (rCmdRakeLiftTargetPos_Mm - rVotedRakeHeight_Mm)));
                IF (rSubPhaseElapsedSec >= 600.0) THEN
                    bMashSettledComplete := TRUE;
                    iLauterSubPhase := 4;
                    rSubPhaseElapsedSec := 0.0;
                END_IF;

            4: (* Sub-Phase 4: Vorlauf Closed-Loop Optical Turbidity Recirculation *)
                rCmdRunoffPumpVFD_Pct := MIN(55.0, MAX(15.0, rInputU_1));
                rCmdZone1DrawValve_Pct := MIN(100.0, MAX(20.0, rInputU_2 + rZone1Bias));
                rCmdZone2DrawValve_Pct := MIN(100.0, MAX(20.0, rInputU_2 + rZone2Bias));
                rCmdZone3DrawValve_Pct := MIN(100.0, MAX(20.0, rInputU_2 + rZone3Bias));
                rCmdZone4DrawValve_Pct := MIN(100.0, MAX(20.0, rInputU_2 + rZone4Bias));
                rCmdSpargeFlowValve_Pct := 0.0;
                bCmdRakeDriveEnable := FALSE;
                rCmdRakeRotSpeed_Rpm := 0.0;
                rCmdRakeLiftTargetPos_Mm := 560.0;
                rCmdRakeLiftServo_Pct := MIN(40.0, MAX(-40.0, 0.6 * (rCmdRakeLiftTargetPos_Mm - rVotedRakeHeight_Mm)));
                IF bVorlaufPassed AND (rSubPhaseElapsedSec >= 180.0) THEN
                    iLauterSubPhase := 5;
                    rSubPhaseElapsedSec := 0.0;
                END_IF;

            5: (* Sub-Phase 5: First Wort High-Gravity Run-Off to Kettle *)
                rCmdRunoffPumpVFD_Pct := MIN(95.0, MAX(10.0, rInputU_1));
                rCmdZone1DrawValve_Pct := MIN(100.0, MAX(15.0, rInputU_2 + rZone1Bias));
                rCmdZone2DrawValve_Pct := MIN(100.0, MAX(15.0, rInputU_2 + rZone2Bias));
                rCmdZone3DrawValve_Pct := MIN(100.0, MAX(15.0, rInputU_2 + rZone3Bias));
                rCmdZone4DrawValve_Pct := MIN(100.0, MAX(15.0, rInputU_2 + rZone4Bias));
                rCmdSpargeFlowValve_Pct := 0.0;
                bCmdRakeDriveEnable := (rInputU_4 > 0.15) OR (rVotedDiffPress_Mbar > 110.0);
                rCmdRakeRotSpeed_Rpm := rInputU_4;
                rCmdRakeLiftTargetPos_Mm := MIN(580.0, MAX(rMinRakeSafetyFloorMm + 40.0, rStateX_Ref_3));
                rCmdRakeLiftServo_Pct := MIN(70.0, MAX(-70.0, 1.1 * (rCmdRakeLiftTargetPos_Mm - rVotedRakeHeight_Mm) + rInputU_3));
                IF (rLevelLauterLiquid_Mm <= (rRecipeNominalBedHeightMm + 35.0)) OR (rSubPhaseElapsedSec >= 1200.0) THEN
                    bFirstWortComplete := TRUE;
                    iLauterSubPhase := 6;
                    rSubPhaseElapsedSec := 0.0;
                END_IF;

            6: (* Sub-Phase 6: Sparge Stage 1 - High-Extract 78 C Wash & Adaptive dP Raking *)
                rCmdRunoffPumpVFD_Pct := MIN(98.0, MAX(15.0, rInputU_1));
                rCmdZone1DrawValve_Pct := MIN(100.0, MAX(20.0, rInputU_2 + rZone1Bias));
                rCmdZone2DrawValve_Pct := MIN(100.0, MAX(20.0, rInputU_2 + rZone2Bias));
                rCmdZone3DrawValve_Pct := MIN(100.0, MAX(20.0, rInputU_2 + rZone3Bias));
                rCmdZone4DrawValve_Pct := MIN(100.0, MAX(20.0, rInputU_2 + rZone4Bias));
                rCmdSpargeFlowValve_Pct := MIN(100.0, MAX(10.0, rInputU_6));
                bCmdRakeDriveEnable := TRUE;
                rCmdRakeRotSpeed_Rpm := MAX(0.8, rInputU_4);
                rCmdRakeLiftTargetPos_Mm := MIN(450.0, MAX(rMinRakeSafetyFloorMm + 30.0, rStateX_Ref_3));
                rCmdRakeLiftServo_Pct := MIN(75.0, MAX(-75.0, 1.2 * (rCmdRakeLiftTargetPos_Mm - rVotedRakeHeight_Mm) + rInputU_3));
                IF (rTotalSpargeWaterUsed_HL >= (0.45 * rRecipeTotalSpargeVolumeHL)) THEN
                    iLauterSubPhase := 7;
                    rSubPhaseElapsedSec := 0.0;
                END_IF;

            7: (* Sub-Phase 7: Sparge Stage 2 - Mid-Gravity 78 C Diffusion Wash *)
                rCmdRunoffPumpVFD_Pct := MIN(98.0, MAX(15.0, rInputU_1));
                rCmdZone1DrawValve_Pct := MIN(100.0, MAX(25.0, rInputU_2 + rZone1Bias));
                rCmdZone2DrawValve_Pct := MIN(100.0, MAX(25.0, rInputU_2 + rZone2Bias));
                rCmdZone3DrawValve_Pct := MIN(100.0, MAX(25.0, rInputU_2 + rZone3Bias));
                rCmdZone4DrawValve_Pct := MIN(100.0, MAX(25.0, rInputU_2 + rZone4Bias));
                rCmdSpargeFlowValve_Pct := MIN(100.0, MAX(10.0, rInputU_6));
                bCmdRakeDriveEnable := TRUE;
                rCmdRakeRotSpeed_Rpm := MAX(1.0, rInputU_4);
                rCmdRakeLiftTargetPos_Mm := MIN(320.0, MAX(rMinRakeSafetyFloorMm + 18.0, rStateX_Ref_3));
                rCmdRakeLiftServo_Pct := MIN(75.0, MAX(-75.0, 1.2 * (rCmdRakeLiftTargetPos_Mm - rVotedRakeHeight_Mm) + rInputU_3));
                IF (rTotalSpargeWaterUsed_HL >= (0.85 * rRecipeTotalSpargeVolumeHL)) THEN
                    iLauterSubPhase := 8;
                    rSubPhaseElapsedSec := 0.0;
                END_IF;

            8: (* Sub-Phase 8: Sparge Stage 3 & Deep-Cut Last Runnings Extraction *)
                rCmdRunoffPumpVFD_Pct := MIN(92.0, MAX(15.0, rInputU_1));
                rCmdZone1DrawValve_Pct := MIN(100.0, MAX(30.0, rInputU_2 + rZone1Bias));
                rCmdZone2DrawValve_Pct := MIN(100.0, MAX(30.0, rInputU_2 + rZone2Bias));
                rCmdZone3DrawValve_Pct := MIN(100.0, MAX(30.0, rInputU_2 + rZone3Bias));
                rCmdZone4DrawValve_Pct := MIN(100.0, MAX(30.0, rInputU_2 + rZone4Bias));
                IF (rTotalSpargeWaterUsed_HL < rRecipeTotalSpargeVolumeHL) THEN
                    rCmdSpargeFlowValve_Pct := MIN(80.0, MAX(0.0, rInputU_6));
                ELSE
                    rCmdSpargeFlowValve_Pct := 0.0;
                END_IF;
                bCmdRakeDriveEnable := TRUE;
                rCmdRakeRotSpeed_Rpm := MAX(1.5, rInputU_4);
                rRakeDeepCutCycleTimerSec := rRakeDeepCutCycleTimerSec + rDtSec;
                rCmdRakeLiftTargetPos_Mm := MAX(rMinRakeSafetyFloorMm + 6.0, 42.0 + 18.0 * SIN(0.15 * rRakeDeepCutCycleTimerSec));
                rCmdRakeLiftServo_Pct := MIN(80.0, MAX(-80.0, 1.4 * (rCmdRakeLiftTargetPos_Mm - rVotedRakeHeight_Mm)));
                IF (rWortExtractOnlinePlato <= rRecipeLastRunningsCutoffPlato) OR (rTotalSpargeWaterUsed_HL >= (1.05 * rRecipeTotalSpargeVolumeHL)) THEN
                    bSpargeComplete := TRUE;
                    iLauterSubPhase := 9;
                    rSubPhaseElapsedSec := 0.0;
                END_IF;

            9: (* Sub-Phase 9: Final Spent Grain Bed Drain & Grant Evacuation *)
                rCmdSpargeFlowValve_Pct := 0.0;
                rCmdRunoffPumpVFD_Pct := MIN(45.0, MAX(0.0, rInputU_1));
                rCmdZone1DrawValve_Pct := 100.0; rCmdZone2DrawValve_Pct := 100.0;
                rCmdZone3DrawValve_Pct := 100.0; rCmdZone4DrawValve_Pct := 100.0;
                bCmdRakeDriveEnable := FALSE;
                rCmdRakeRotSpeed_Rpm := 0.0;
                rCmdRakeLiftTargetPos_Mm := 580.0;
                rCmdRakeLiftServo_Pct := MIN(60.0, MAX(-60.0, 0.9 * (rCmdRakeLiftTargetPos_Mm - rVotedRakeHeight_Mm)));
                IF ((rLevelGrantVessel_Pct <= 12.0) AND (rVotedRunoffFlow_HLH <= 25.0)) OR (rSubPhaseElapsedSec >= 300.0) THEN
                    bFinalDrainComplete := TRUE;
                    rCmdRunoffPumpVFD_Pct := 0.0;
                    iPackMLState := 6; (* Transition to COMPLETING *)
                END_IF;

            10: (* Sub-Phase 10: Automated Caustic / Acid / Rinse CIP Cycle *)
                rCmdRunoffPumpVFD_Pct := 45.0;
                rCmdZone1DrawValve_Pct := 100.0; rCmdZone2DrawValve_Pct := 100.0;
                rCmdZone3DrawValve_Pct := 100.0; rCmdZone4DrawValve_Pct := 100.0;
                bCmdCIP_SprayBallEnable := bCIPSupplyHeaderReady;
                bCmdCIP_SubScreenFlush := bCIPSupplyHeaderReady;
                bCmdRakeDriveEnable := TRUE;
                rCmdRakeRotSpeed_Rpm := 2.0;
                rCmdRakeLiftTargetPos_Mm := 300.0;
                rCmdRakeLiftServo_Pct := MIN(50.0, MAX(-50.0, 0.7 * (rCmdRakeLiftTargetPos_Mm - rVotedRakeHeight_Mm)));
                IF (rSubPhaseElapsedSec >= 900.0) THEN
                    bCIPSequenceComplete := TRUE;
                    bCmdCIP_SprayBallEnable := FALSE;
                    bCmdCIP_SubScreenFlush := FALSE;
                    iPackMLState := 6; (* Transition to COMPLETING *)
                END_IF;
        END_CASE;

    6: (* === STATE 6: COMPLETING === *)
        rCmdRunoffPumpVFD_Pct := 0.0;
        rCmdSpargeFlowValve_Pct := 0.0;
        bCmdRakeDriveEnable := FALSE;
        rCmdRakeRotSpeed_Rpm := 0.0;
        rCmdRakeLiftTargetPos_Mm := 590.0;
        rCmdRakeLiftServo_Pct := MIN(60.0, MAX(-60.0, 0.9 * (rCmdRakeLiftTargetPos_Mm - rVotedRakeHeight_Mm)));
        IF (rVotedRakeHeight_Mm >= 560.0) AND (rVotedRakeSpeed_Rpm <= 0.05) AND (rStateDwellTimerSec >= 3.0) THEN
            iPackMLState := 7; (* Transition to COMPLETE *)
        END_IF;

    7: (* === STATE 7: COMPLETE (Ready for Spent Grain Plow Discharge & Reset) === *)
        rCmdRunoffPumpVFD_Pct := 0.0;
        rCmdSpargeFlowValve_Pct := 0.0;
        bCmdRakeDriveEnable := FALSE;
        IF (bLauterSpentGrainPlowStartPB OR bLauterResetPB) AND bSpentGrainSiloReadyPermissive AND bSafetyCircuitHealthy_PL_e THEN
            rPlowCyclePassCount := 0;
            iPackMLState := 8; (* Transition to RESETTING for Plow & Clean *)
        END_IF;

    8: (* === STATE 8: RESETTING (Automated Spent Grain Discharge Plow Handshake & Sub-Screen Flush) === *)
        bCmdHydHPU_PumpEnable := TRUE;
        IF NOT bSpentGrainPlowComplete AND bSpentGrainSiloReadyPermissive AND NOT bLauterCIPModeSelect THEN
            (* Execute Spent Grain Discharge Plow Handshake *)
            bCmdSpentGrainChuteOpen := TRUE;
            bCmdSpentGrainAugerRun := bSpentGrainChuteOpenFB;
            IF bSpentGrainChuteOpenFB AND (rSpentGrainAugerCurrent_A < 45.0) THEN
                bCmdSpentGrainPlowLower := TRUE;
                bCmdSpentGrainPlowRaise := FALSE;
                bCmdRakeDriveEnable := TRUE;
                rCmdRakeRotSpeed_Rpm := 3.5; (* Fast plowing spiral sweep *)
                rCmdRakeLiftTargetPos_Mm := MAX(rMinRakeSafetyFloorMm + 4.0, 35.0 - (2.0 * INT_TO_REAL(rPlowCyclePassCount)));
                rCmdRakeLiftServo_Pct := MIN(65.0, MAX(-65.0, 1.0 * (rCmdRakeLiftTargetPos_Mm - rVotedRakeHeight_Mm)));
                IF (rStateDwellTimerSec >= 180.0) THEN
                    bSpentGrainPlowComplete := TRUE;
                END_IF;
            END_IF;
        ELSE
            (* Retract plow, close chute, park rake at 580 mm, transition to IDLE *)
            bCmdSpentGrainPlowLower := FALSE;
            bCmdSpentGrainPlowRaise := TRUE;
            bCmdSpentGrainChuteOpen := FALSE;
            bCmdSpentGrainAugerRun := FALSE;
            bCmdRakeDriveEnable := FALSE;
            rCmdRakeRotSpeed_Rpm := 0.0;
            rCmdRakeLiftTargetPos_Mm := 580.0;
            rCmdRakeLiftServo_Pct := MIN(60.0, MAX(-60.0, 0.9 * (rCmdRakeLiftTargetPos_Mm - rVotedRakeHeight_Mm)));
            IF bSpentGrainChuteClosedFB AND (rVotedRakeHeight_Mm >= 550.0) AND (rStateDwellTimerSec >= 4.0) THEN
                iPackMLState := 3; (* Transition to IDLE *)
            END_IF;
        END_IF;

    9: (* === STATE 9: HOLDING (Controlled Ramp-Down Protecting Grain Bed Cake) === *)
        rCmdRunoffPumpVFD_Pct := MAX(0.0, rCmdRunoffPumpVFD_Pct - (15.0 * rDtSec));
        rCmdSpargeFlowValve_Pct := MAX(0.0, rCmdSpargeFlowValve_Pct - (20.0 * rDtSec));
        rCmdRakeRotSpeed_Rpm := 0.0;
        bCmdRakeDriveEnable := FALSE;
        IF (rCmdRunoffPumpVFD_Pct <= 0.5) AND (rVotedRunoffFlow_HLH <= 10.0) THEN
            iPackMLState := 10; (* Transition to HELD *)
        END_IF;

    10: (* === STATE 10: HELD === *)
        rCmdRunoffPumpVFD_Pct := 0.0;
        rCmdSpargeFlowValve_Pct := 0.0;
        bCmdRakeDriveEnable := FALSE;
        IF bLauterUnholdPB AND bSafetyCircuitHealthy_PL_e THEN
            iPackMLState := 11; (* Transition to UNHOLDING *)
        END_IF;

    11: (* === STATE 11: UNHOLDING (Bumpless Resume to Vorlauf/Execute) === *)
        bCmdHydHPU_PumpEnable := TRUE;
        rCmdRunoffPumpVFD_Pct := MIN(35.0, rCmdRunoffPumpVFD_Pct + (10.0 * rDtSec));
        IF (rStateDwellTimerSec >= 3.0) THEN
            iPackMLState := 5; (* Transition back to EXECUTE *)
        END_IF;

    12: (* === STATE 12: SUSPENDING (Kettle Full Pause Ramp) === *)
        rCmdRunoffPumpVFD_Pct := MAX(0.0, rCmdRunoffPumpVFD_Pct - (18.0 * rDtSec));
        rCmdSpargeFlowValve_Pct := MAX(0.0, rCmdSpargeFlowValve_Pct - (25.0 * rDtSec));
        IF (rCmdRunoffPumpVFD_Pct <= 0.5) THEN
            iPackMLState := 4; (* Transition to SUSPENDED *)
        END_IF;

    13: (* === STATE 13: UNSUSPENDING (Kettle Ready Resume) === *)
        rCmdRunoffPumpVFD_Pct := MIN(40.0, rCmdRunoffPumpVFD_Pct + (12.0 * rDtSec));
        IF (rStateDwellTimerSec >= 2.5) THEN
            iPackMLState := 5; (* Transition back to EXECUTE *)
        END_IF;

    14: (* === STATE 14: ABORTING (Immediate Cat 4 PL e Fail-Safe De-Energization) === *)
        rCmdRunoffPumpVFD_Pct := 0.0;
        rCmdZone1DrawValve_Pct := 0.0; rCmdZone2DrawValve_Pct := 0.0;
        rCmdZone3DrawValve_Pct := 0.0; rCmdZone4DrawValve_Pct := 0.0;
        rCmdSpargeFlowValve_Pct := 0.0;
        rCmdSpargeHotSteamValve_Pct := 0.0;
        rCmdSpargeColdTrimValve_Pct := 0.0;
        rCmdVorlaufRecircValve_Pct := 100.0;
        bCmdKettleWortRouteActive := FALSE;
        rCmdRakeRotSpeed_Rpm := 0.0;
        bCmdRakeDriveEnable := FALSE;
        rCmdRakeLiftServo_Pct := 0.0;
        bCmdHydHPU_PumpEnable := FALSE;
        bCmdUnderletValveOpen := FALSE;
        bCmdSpentGrainPlowLower := FALSE; bCmdSpentGrainPlowRaise := FALSE;
        bCmdSpentGrainChuteOpen := FALSE; bCmdSpentGrainAugerRun := FALSE;
        bCmdCIP_SprayBallEnable := FALSE; bCmdCIP_SubScreenFlush := FALSE;
        IF (rVotedRakeSpeed_Rpm <= 0.05) AND (rVotedRunoffFlow_HLH <= 5.0) THEN
            iPackMLState := 15; (* Transition to ABORTED *)
        END_IF;

    15: (* === STATE 15: ABORTED === *)
        rCmdRunoffPumpVFD_Pct := 0.0;
        bCmdRakeDriveEnable := FALSE;
        bCmdHydHPU_PumpEnable := FALSE;
        IF bLauterClearPB AND NOT bEmergencyTripActive AND NOT bLauterAbortPB THEN
            iPackMLState := 16; (* Transition to CLEARING *)
        END_IF;

    16: (* === STATE 16: CLEARING === *)
        IF bSafetyCircuitHealthy_PL_e AND (rStateDwellTimerSec >= 2.0) THEN
            iPackMLState := 1; (* Transition to STOPPED *)
        END_IF;
END_CASE;

(* ==================================================================================================================== *)
(* PHASE 5: ANSI/ISA-18.2 MULTI-TIER PROCESS ALARMS WITH DEADBAND HYSTERESIS, DEBOUNCE & PRIORITY ESCALATION           *)
(* ==================================================================================================================== *)

bProcessAlarmActive := FALSE;
bCriticalTripAlarmActive := FALSE;

(* ISA-18.2 Alm01_DiffPress_H: False Bottom dP High [mbar] *)
IF (rVotedDiffPress_Mbar >= rSP_Alm01_DiffPress_H) THEN
    rTmrOn_Alm01_DiffPress_H := rTmrOn_Alm01_DiffPress_H + rDtSec;
    rTmrOff_Alm01_DiffPress_H := 0.0;
    IF (rTmrOn_Alm01_DiffPress_H >= rDly_Alm01_DiffPress_H) THEN
        IF NOT bAct_Alm01_DiffPress_H THEN
            bAck_Alm01_DiffPress_H := FALSE;
        END_IF;
        bAct_Alm01_DiffPress_H := TRUE;
        bLatch_Alm01_DiffPress_H := TRUE;
    END_IF;
ELSIF (rVotedDiffPress_Mbar <= (rSP_Alm01_DiffPress_H - rDB_Alm01_DiffPress_H)) THEN
    rTmrOff_Alm01_DiffPress_H := rTmrOff_Alm01_DiffPress_H + rDtSec;
    rTmrOn_Alm01_DiffPress_H := 0.0;
    IF (rTmrOff_Alm01_DiffPress_H >= rDly_Alm01_DiffPress_H) THEN
        bAct_Alm01_DiffPress_H := FALSE;
    END_IF;
END_IF;
IF bLauterAlarmAckPB THEN
    bAck_Alm01_DiffPress_H := TRUE;
END_IF;
IF bLauterResetPB AND NOT bAct_Alm01_DiffPress_H THEN
    bLatch_Alm01_DiffPress_H := FALSE;
    bEsc_Alm01_DiffPress_H := FALSE;
END_IF;
IF bAct_Alm01_DiffPress_H AND NOT bAck_Alm01_DiffPress_H AND (rTmrOn_Alm01_DiffPress_H >= (rDly_Alm01_DiffPress_H + 15.0)) THEN
    bEsc_Alm01_DiffPress_H := TRUE; (* Unacknowledged persistence escalates priority *)
END_IF;
IF bAct_Alm01_DiffPress_H THEN
    bProcessAlarmActive := TRUE;
    IF (iPrio_Alm01_DiffPress_H = 1) OR bEsc_Alm01_DiffPress_H THEN
        bCriticalTripAlarmActive := TRUE;
    END_IF;
END_IF;

(* ISA-18.2 Alm02_DiffPress_HH: False Bottom dP High-High [mbar] *)
IF (rVotedDiffPress_Mbar >= rSP_Alm02_DiffPress_HH) THEN
    rTmrOn_Alm02_DiffPress_HH := rTmrOn_Alm02_DiffPress_HH + rDtSec;
    rTmrOff_Alm02_DiffPress_HH := 0.0;
    IF (rTmrOn_Alm02_DiffPress_HH >= rDly_Alm02_DiffPress_HH) THEN
        IF NOT bAct_Alm02_DiffPress_HH THEN
            bAck_Alm02_DiffPress_HH := FALSE;
        END_IF;
        bAct_Alm02_DiffPress_HH := TRUE;
        bLatch_Alm02_DiffPress_HH := TRUE;
    END_IF;
ELSIF (rVotedDiffPress_Mbar <= (rSP_Alm02_DiffPress_HH - rDB_Alm02_DiffPress_HH)) THEN
    rTmrOff_Alm02_DiffPress_HH := rTmrOff_Alm02_DiffPress_HH + rDtSec;
    rTmrOn_Alm02_DiffPress_HH := 0.0;
    IF (rTmrOff_Alm02_DiffPress_HH >= rDly_Alm02_DiffPress_HH) THEN
        bAct_Alm02_DiffPress_HH := FALSE;
    END_IF;
END_IF;
IF bLauterAlarmAckPB THEN
    bAck_Alm02_DiffPress_HH := TRUE;
END_IF;
IF bLauterResetPB AND NOT bAct_Alm02_DiffPress_HH THEN
    bLatch_Alm02_DiffPress_HH := FALSE;
    bEsc_Alm02_DiffPress_HH := FALSE;
END_IF;
IF bAct_Alm02_DiffPress_HH AND NOT bAck_Alm02_DiffPress_HH AND (rTmrOn_Alm02_DiffPress_HH >= (rDly_Alm02_DiffPress_HH + 15.0)) THEN
    bEsc_Alm02_DiffPress_HH := TRUE; (* Unacknowledged persistence escalates priority *)
END_IF;
IF bAct_Alm02_DiffPress_HH THEN
    bProcessAlarmActive := TRUE;
    IF (iPrio_Alm02_DiffPress_HH = 1) OR bEsc_Alm02_DiffPress_HH THEN
        bCriticalTripAlarmActive := TRUE;
    END_IF;
END_IF;

(* ISA-18.2 Alm03_DiffPress_Collapse: False Bottom Screen Collapse Imminent [mbar] *)
IF (rVotedDiffPress_Mbar >= rSP_Alm03_DiffPress_Collapse) THEN
    rTmrOn_Alm03_DiffPress_Collapse := rTmrOn_Alm03_DiffPress_Collapse + rDtSec;
    rTmrOff_Alm03_DiffPress_Collapse := 0.0;
    IF (rTmrOn_Alm03_DiffPress_Collapse >= rDly_Alm03_DiffPress_Collapse) THEN
        IF NOT bAct_Alm03_DiffPress_Collapse THEN
            bAck_Alm03_DiffPress_Collapse := FALSE;
        END_IF;
        bAct_Alm03_DiffPress_Collapse := TRUE;
        bLatch_Alm03_DiffPress_Collapse := TRUE;
    END_IF;
ELSIF (rVotedDiffPress_Mbar <= (rSP_Alm03_DiffPress_Collapse - rDB_Alm03_DiffPress_Collapse)) THEN
    rTmrOff_Alm03_DiffPress_Collapse := rTmrOff_Alm03_DiffPress_Collapse + rDtSec;
    rTmrOn_Alm03_DiffPress_Collapse := 0.0;
    IF (rTmrOff_Alm03_DiffPress_Collapse >= rDly_Alm03_DiffPress_Collapse) THEN
        bAct_Alm03_DiffPress_Collapse := FALSE;
    END_IF;
END_IF;
IF bLauterAlarmAckPB THEN
    bAck_Alm03_DiffPress_Collapse := TRUE;
END_IF;
IF bLauterResetPB AND NOT bAct_Alm03_DiffPress_Collapse THEN
    bLatch_Alm03_DiffPress_Collapse := FALSE;
    bEsc_Alm03_DiffPress_Collapse := FALSE;
END_IF;
IF bAct_Alm03_DiffPress_Collapse AND NOT bAck_Alm03_DiffPress_Collapse AND (rTmrOn_Alm03_DiffPress_Collapse >= (rDly_Alm03_DiffPress_Collapse + 15.0)) THEN
    bEsc_Alm03_DiffPress_Collapse := TRUE; (* Unacknowledged persistence escalates priority *)
END_IF;
IF bAct_Alm03_DiffPress_Collapse THEN
    bProcessAlarmActive := TRUE;
    IF (iPrio_Alm03_DiffPress_Collapse = 1) OR bEsc_Alm03_DiffPress_Collapse THEN
        bCriticalTripAlarmActive := TRUE;
    END_IF;
END_IF;

(* ISA-18.2 Alm04_DiffPress_RadialImbal: Radial Zone dP Channeling Imbalance [mbar] *)
IF (rChannelingIndex >= rSP_Alm04_DiffPress_RadialImbal) THEN
    rTmrOn_Alm04_DiffPress_RadialImbal := rTmrOn_Alm04_DiffPress_RadialImbal + rDtSec;
    rTmrOff_Alm04_DiffPress_RadialImbal := 0.0;
    IF (rTmrOn_Alm04_DiffPress_RadialImbal >= rDly_Alm04_DiffPress_RadialImbal) THEN
        IF NOT bAct_Alm04_DiffPress_RadialImbal THEN
            bAck_Alm04_DiffPress_RadialImbal := FALSE;
        END_IF;
        bAct_Alm04_DiffPress_RadialImbal := TRUE;
        bLatch_Alm04_DiffPress_RadialImbal := TRUE;
    END_IF;
ELSIF (rChannelingIndex <= (rSP_Alm04_DiffPress_RadialImbal - rDB_Alm04_DiffPress_RadialImbal)) THEN
    rTmrOff_Alm04_DiffPress_RadialImbal := rTmrOff_Alm04_DiffPress_RadialImbal + rDtSec;
    rTmrOn_Alm04_DiffPress_RadialImbal := 0.0;
    IF (rTmrOff_Alm04_DiffPress_RadialImbal >= rDly_Alm04_DiffPress_RadialImbal) THEN
        bAct_Alm04_DiffPress_RadialImbal := FALSE;
    END_IF;
END_IF;
IF bLauterAlarmAckPB THEN
    bAck_Alm04_DiffPress_RadialImbal := TRUE;
END_IF;
IF bLauterResetPB AND NOT bAct_Alm04_DiffPress_RadialImbal THEN
    bLatch_Alm04_DiffPress_RadialImbal := FALSE;
    bEsc_Alm04_DiffPress_RadialImbal := FALSE;
END_IF;
IF bAct_Alm04_DiffPress_RadialImbal AND NOT bAck_Alm04_DiffPress_RadialImbal AND (rTmrOn_Alm04_DiffPress_RadialImbal >= (rDly_Alm04_DiffPress_RadialImbal + 15.0)) THEN
    bEsc_Alm04_DiffPress_RadialImbal := TRUE; (* Unacknowledged persistence escalates priority *)
END_IF;
IF bAct_Alm04_DiffPress_RadialImbal THEN
    bProcessAlarmActive := TRUE;
    IF (iPrio_Alm04_DiffPress_RadialImbal = 1) OR bEsc_Alm04_DiffPress_RadialImbal THEN
        bCriticalTripAlarmActive := TRUE;
    END_IF;
END_IF;

(* ISA-18.2 Alm05_SpargeTemp_H: Sparge Water Temp High (>79.5 C Tannin Risk) [deg C] *)
IF ((iPackMLState = 5) AND (rVotedSpargeTemp_DegC >= rSP_Alm05_SpargeTemp_H)) THEN
    rTmrOn_Alm05_SpargeTemp_H := rTmrOn_Alm05_SpargeTemp_H + rDtSec;
    rTmrOff_Alm05_SpargeTemp_H := 0.0;
    IF (rTmrOn_Alm05_SpargeTemp_H >= rDly_Alm05_SpargeTemp_H) THEN
        IF NOT bAct_Alm05_SpargeTemp_H THEN
            bAck_Alm05_SpargeTemp_H := FALSE;
        END_IF;
        bAct_Alm05_SpargeTemp_H := TRUE;
        bLatch_Alm05_SpargeTemp_H := TRUE;
    END_IF;
ELSIF (rVotedSpargeTemp_DegC <= (rSP_Alm05_SpargeTemp_H - rDB_Alm05_SpargeTemp_H)) THEN
    rTmrOff_Alm05_SpargeTemp_H := rTmrOff_Alm05_SpargeTemp_H + rDtSec;
    rTmrOn_Alm05_SpargeTemp_H := 0.0;
    IF (rTmrOff_Alm05_SpargeTemp_H >= rDly_Alm05_SpargeTemp_H) THEN
        bAct_Alm05_SpargeTemp_H := FALSE;
    END_IF;
END_IF;
IF bLauterAlarmAckPB THEN
    bAck_Alm05_SpargeTemp_H := TRUE;
END_IF;
IF bLauterResetPB AND NOT bAct_Alm05_SpargeTemp_H THEN
    bLatch_Alm05_SpargeTemp_H := FALSE;
    bEsc_Alm05_SpargeTemp_H := FALSE;
END_IF;
IF bAct_Alm05_SpargeTemp_H AND NOT bAck_Alm05_SpargeTemp_H AND (rTmrOn_Alm05_SpargeTemp_H >= (rDly_Alm05_SpargeTemp_H + 15.0)) THEN
    bEsc_Alm05_SpargeTemp_H := TRUE; (* Unacknowledged persistence escalates priority *)
END_IF;
IF bAct_Alm05_SpargeTemp_H THEN
    bProcessAlarmActive := TRUE;
    IF (iPrio_Alm05_SpargeTemp_H = 1) OR bEsc_Alm05_SpargeTemp_H THEN
        bCriticalTripAlarmActive := TRUE;
    END_IF;
END_IF;

(* ISA-18.2 Alm06_SpargeTemp_HH: Sparge Water Temp High-High (>82.0 C Alpha-Amylase Denature) [deg C] *)
IF ((iPackMLState = 5) AND (rVotedSpargeTemp_DegC >= rSP_Alm06_SpargeTemp_HH)) THEN
    rTmrOn_Alm06_SpargeTemp_HH := rTmrOn_Alm06_SpargeTemp_HH + rDtSec;
    rTmrOff_Alm06_SpargeTemp_HH := 0.0;
    IF (rTmrOn_Alm06_SpargeTemp_HH >= rDly_Alm06_SpargeTemp_HH) THEN
        IF NOT bAct_Alm06_SpargeTemp_HH THEN
            bAck_Alm06_SpargeTemp_HH := FALSE;
        END_IF;
        bAct_Alm06_SpargeTemp_HH := TRUE;
        bLatch_Alm06_SpargeTemp_HH := TRUE;
    END_IF;
ELSIF (rVotedSpargeTemp_DegC <= (rSP_Alm06_SpargeTemp_HH - rDB_Alm06_SpargeTemp_HH)) THEN
    rTmrOff_Alm06_SpargeTemp_HH := rTmrOff_Alm06_SpargeTemp_HH + rDtSec;
    rTmrOn_Alm06_SpargeTemp_HH := 0.0;
    IF (rTmrOff_Alm06_SpargeTemp_HH >= rDly_Alm06_SpargeTemp_HH) THEN
        bAct_Alm06_SpargeTemp_HH := FALSE;
    END_IF;
END_IF;
IF bLauterAlarmAckPB THEN
    bAck_Alm06_SpargeTemp_HH := TRUE;
END_IF;
IF bLauterResetPB AND NOT bAct_Alm06_SpargeTemp_HH THEN
    bLatch_Alm06_SpargeTemp_HH := FALSE;
    bEsc_Alm06_SpargeTemp_HH := FALSE;
END_IF;
IF bAct_Alm06_SpargeTemp_HH AND NOT bAck_Alm06_SpargeTemp_HH AND (rTmrOn_Alm06_SpargeTemp_HH >= (rDly_Alm06_SpargeTemp_HH + 15.0)) THEN
    bEsc_Alm06_SpargeTemp_HH := TRUE; (* Unacknowledged persistence escalates priority *)
END_IF;
IF bAct_Alm06_SpargeTemp_HH THEN
    bProcessAlarmActive := TRUE;
    IF (iPrio_Alm06_SpargeTemp_HH = 1) OR bEsc_Alm06_SpargeTemp_HH THEN
        bCriticalTripAlarmActive := TRUE;
    END_IF;
END_IF;

(* ISA-18.2 Alm07_SpargeTemp_L: Sparge Water Temp Low (<76.0 C Viscosity Penalty) [deg C] *)
IF ((iPackMLState = 5) AND (iLauterSubPhase >= 6) AND (rVotedSpargeTemp_DegC <= rSP_Alm07_SpargeTemp_L)) THEN
    rTmrOn_Alm07_SpargeTemp_L := rTmrOn_Alm07_SpargeTemp_L + rDtSec;
    rTmrOff_Alm07_SpargeTemp_L := 0.0;
    IF (rTmrOn_Alm07_SpargeTemp_L >= rDly_Alm07_SpargeTemp_L) THEN
        IF NOT bAct_Alm07_SpargeTemp_L THEN
            bAck_Alm07_SpargeTemp_L := FALSE;
        END_IF;
        bAct_Alm07_SpargeTemp_L := TRUE;
        bLatch_Alm07_SpargeTemp_L := TRUE;
    END_IF;
ELSIF (rVotedSpargeTemp_DegC >= (rSP_Alm07_SpargeTemp_L + rDB_Alm07_SpargeTemp_L)) THEN
    rTmrOff_Alm07_SpargeTemp_L := rTmrOff_Alm07_SpargeTemp_L + rDtSec;
    rTmrOn_Alm07_SpargeTemp_L := 0.0;
    IF (rTmrOff_Alm07_SpargeTemp_L >= rDly_Alm07_SpargeTemp_L) THEN
        bAct_Alm07_SpargeTemp_L := FALSE;
    END_IF;
END_IF;
IF bLauterAlarmAckPB THEN
    bAck_Alm07_SpargeTemp_L := TRUE;
END_IF;
IF bLauterResetPB AND NOT bAct_Alm07_SpargeTemp_L THEN
    bLatch_Alm07_SpargeTemp_L := FALSE;
    bEsc_Alm07_SpargeTemp_L := FALSE;
END_IF;
IF bAct_Alm07_SpargeTemp_L AND NOT bAck_Alm07_SpargeTemp_L AND (rTmrOn_Alm07_SpargeTemp_L >= (rDly_Alm07_SpargeTemp_L + 15.0)) THEN
    bEsc_Alm07_SpargeTemp_L := TRUE; (* Unacknowledged persistence escalates priority *)
END_IF;
IF bAct_Alm07_SpargeTemp_L THEN
    bProcessAlarmActive := TRUE;
    IF (iPrio_Alm07_SpargeTemp_L = 1) OR bEsc_Alm07_SpargeTemp_L THEN
        bCriticalTripAlarmActive := TRUE;
    END_IF;
END_IF;

(* ISA-18.2 Alm08_SpargeTemp_LL: Sparge Water Temp Low-Low (<72.0 C) [deg C] *)
IF ((iPackMLState = 5) AND (iLauterSubPhase >= 6) AND (rVotedSpargeTemp_DegC <= rSP_Alm08_SpargeTemp_LL)) THEN
    rTmrOn_Alm08_SpargeTemp_LL := rTmrOn_Alm08_SpargeTemp_LL + rDtSec;
    rTmrOff_Alm08_SpargeTemp_LL := 0.0;
    IF (rTmrOn_Alm08_SpargeTemp_LL >= rDly_Alm08_SpargeTemp_LL) THEN
        IF NOT bAct_Alm08_SpargeTemp_LL THEN
            bAck_Alm08_SpargeTemp_LL := FALSE;
        END_IF;
        bAct_Alm08_SpargeTemp_LL := TRUE;
        bLatch_Alm08_SpargeTemp_LL := TRUE;
    END_IF;
ELSIF (rVotedSpargeTemp_DegC >= (rSP_Alm08_SpargeTemp_LL + rDB_Alm08_SpargeTemp_LL)) THEN
    rTmrOff_Alm08_SpargeTemp_LL := rTmrOff_Alm08_SpargeTemp_LL + rDtSec;
    rTmrOn_Alm08_SpargeTemp_LL := 0.0;
    IF (rTmrOff_Alm08_SpargeTemp_LL >= rDly_Alm08_SpargeTemp_LL) THEN
        bAct_Alm08_SpargeTemp_LL := FALSE;
    END_IF;
END_IF;
IF bLauterAlarmAckPB THEN
    bAck_Alm08_SpargeTemp_LL := TRUE;
END_IF;
IF bLauterResetPB AND NOT bAct_Alm08_SpargeTemp_LL THEN
    bLatch_Alm08_SpargeTemp_LL := FALSE;
    bEsc_Alm08_SpargeTemp_LL := FALSE;
END_IF;
IF bAct_Alm08_SpargeTemp_LL AND NOT bAck_Alm08_SpargeTemp_LL AND (rTmrOn_Alm08_SpargeTemp_LL >= (rDly_Alm08_SpargeTemp_LL + 15.0)) THEN
    bEsc_Alm08_SpargeTemp_LL := TRUE; (* Unacknowledged persistence escalates priority *)
END_IF;
IF bAct_Alm08_SpargeTemp_LL THEN
    bProcessAlarmActive := TRUE;
    IF (iPrio_Alm08_SpargeTemp_LL = 1) OR bEsc_Alm08_SpargeTemp_LL THEN
        bCriticalTripAlarmActive := TRUE;
    END_IF;
END_IF;

(* ISA-18.2 Alm09_Turbidity_H: Kettle-Bound Wort Turbidity High [EBC] *)
IF ((iPackMLState = 5) AND bCmdKettleWortRouteActive AND (rVotedTurbidity_EBC >= rSP_Alm09_Turbidity_H)) THEN
    rTmrOn_Alm09_Turbidity_H := rTmrOn_Alm09_Turbidity_H + rDtSec;
    rTmrOff_Alm09_Turbidity_H := 0.0;
    IF (rTmrOn_Alm09_Turbidity_H >= rDly_Alm09_Turbidity_H) THEN
        IF NOT bAct_Alm09_Turbidity_H THEN
            bAck_Alm09_Turbidity_H := FALSE;
        END_IF;
        bAct_Alm09_Turbidity_H := TRUE;
        bLatch_Alm09_Turbidity_H := TRUE;
    END_IF;
ELSIF (rVotedTurbidity_EBC <= (rSP_Alm09_Turbidity_H - rDB_Alm09_Turbidity_H)) THEN
    rTmrOff_Alm09_Turbidity_H := rTmrOff_Alm09_Turbidity_H + rDtSec;
    rTmrOn_Alm09_Turbidity_H := 0.0;
    IF (rTmrOff_Alm09_Turbidity_H >= rDly_Alm09_Turbidity_H) THEN
        bAct_Alm09_Turbidity_H := FALSE;
    END_IF;
END_IF;
IF bLauterAlarmAckPB THEN
    bAck_Alm09_Turbidity_H := TRUE;
END_IF;
IF bLauterResetPB AND NOT bAct_Alm09_Turbidity_H THEN
    bLatch_Alm09_Turbidity_H := FALSE;
    bEsc_Alm09_Turbidity_H := FALSE;
END_IF;
IF bAct_Alm09_Turbidity_H AND NOT bAck_Alm09_Turbidity_H AND (rTmrOn_Alm09_Turbidity_H >= (rDly_Alm09_Turbidity_H + 15.0)) THEN
    bEsc_Alm09_Turbidity_H := TRUE; (* Unacknowledged persistence escalates priority *)
END_IF;
IF bAct_Alm09_Turbidity_H THEN
    bProcessAlarmActive := TRUE;
    IF (iPrio_Alm09_Turbidity_H = 1) OR bEsc_Alm09_Turbidity_H THEN
        bCriticalTripAlarmActive := TRUE;
    END_IF;
END_IF;

(* ISA-18.2 Alm10_Turbidity_HH: Kettle-Bound Wort Turbidity High-High [EBC] *)
IF ((iPackMLState = 5) AND bCmdKettleWortRouteActive AND (rVotedTurbidity_EBC >= rSP_Alm10_Turbidity_HH)) THEN
    rTmrOn_Alm10_Turbidity_HH := rTmrOn_Alm10_Turbidity_HH + rDtSec;
    rTmrOff_Alm10_Turbidity_HH := 0.0;
    IF (rTmrOn_Alm10_Turbidity_HH >= rDly_Alm10_Turbidity_HH) THEN
        IF NOT bAct_Alm10_Turbidity_HH THEN
            bAck_Alm10_Turbidity_HH := FALSE;
        END_IF;
        bAct_Alm10_Turbidity_HH := TRUE;
        bLatch_Alm10_Turbidity_HH := TRUE;
    END_IF;
ELSIF (rVotedTurbidity_EBC <= (rSP_Alm10_Turbidity_HH - rDB_Alm10_Turbidity_HH)) THEN
    rTmrOff_Alm10_Turbidity_HH := rTmrOff_Alm10_Turbidity_HH + rDtSec;
    rTmrOn_Alm10_Turbidity_HH := 0.0;
    IF (rTmrOff_Alm10_Turbidity_HH >= rDly_Alm10_Turbidity_HH) THEN
        bAct_Alm10_Turbidity_HH := FALSE;
    END_IF;
END_IF;
IF bLauterAlarmAckPB THEN
    bAck_Alm10_Turbidity_HH := TRUE;
END_IF;
IF bLauterResetPB AND NOT bAct_Alm10_Turbidity_HH THEN
    bLatch_Alm10_Turbidity_HH := FALSE;
    bEsc_Alm10_Turbidity_HH := FALSE;
END_IF;
IF bAct_Alm10_Turbidity_HH AND NOT bAck_Alm10_Turbidity_HH AND (rTmrOn_Alm10_Turbidity_HH >= (rDly_Alm10_Turbidity_HH + 15.0)) THEN
    bEsc_Alm10_Turbidity_HH := TRUE; (* Unacknowledged persistence escalates priority *)
END_IF;
IF bAct_Alm10_Turbidity_HH THEN
    bProcessAlarmActive := TRUE;
    IF (iPrio_Alm10_Turbidity_HH = 1) OR bEsc_Alm10_Turbidity_HH THEN
        bCriticalTripAlarmActive := TRUE;
    END_IF;
END_IF;

(* ISA-18.2 Alm11_RunoffFlow_L: Wort Run-Off Flow Stuck-Mash Low [hL/h] *)
IF ((iPackMLState = 5) AND (iLauterSubPhase >= 5) AND (iLauterSubPhase <= 8) AND (rVotedRunoffFlow_HLH <= rSP_Alm11_RunoffFlow_L)) THEN
    rTmrOn_Alm11_RunoffFlow_L := rTmrOn_Alm11_RunoffFlow_L + rDtSec;
    rTmrOff_Alm11_RunoffFlow_L := 0.0;
    IF (rTmrOn_Alm11_RunoffFlow_L >= rDly_Alm11_RunoffFlow_L) THEN
        IF NOT bAct_Alm11_RunoffFlow_L THEN
            bAck_Alm11_RunoffFlow_L := FALSE;
        END_IF;
        bAct_Alm11_RunoffFlow_L := TRUE;
        bLatch_Alm11_RunoffFlow_L := TRUE;
    END_IF;
ELSIF (rVotedRunoffFlow_HLH >= (rSP_Alm11_RunoffFlow_L + rDB_Alm11_RunoffFlow_L)) THEN
    rTmrOff_Alm11_RunoffFlow_L := rTmrOff_Alm11_RunoffFlow_L + rDtSec;
    rTmrOn_Alm11_RunoffFlow_L := 0.0;
    IF (rTmrOff_Alm11_RunoffFlow_L >= rDly_Alm11_RunoffFlow_L) THEN
        bAct_Alm11_RunoffFlow_L := FALSE;
    END_IF;
END_IF;
IF bLauterAlarmAckPB THEN
    bAck_Alm11_RunoffFlow_L := TRUE;
END_IF;
IF bLauterResetPB AND NOT bAct_Alm11_RunoffFlow_L THEN
    bLatch_Alm11_RunoffFlow_L := FALSE;
    bEsc_Alm11_RunoffFlow_L := FALSE;
END_IF;
IF bAct_Alm11_RunoffFlow_L AND NOT bAck_Alm11_RunoffFlow_L AND (rTmrOn_Alm11_RunoffFlow_L >= (rDly_Alm11_RunoffFlow_L + 15.0)) THEN
    bEsc_Alm11_RunoffFlow_L := TRUE; (* Unacknowledged persistence escalates priority *)
END_IF;
IF bAct_Alm11_RunoffFlow_L THEN
    bProcessAlarmActive := TRUE;
    IF (iPrio_Alm11_RunoffFlow_L = 1) OR bEsc_Alm11_RunoffFlow_L THEN
        bCriticalTripAlarmActive := TRUE;
    END_IF;
END_IF;

(* ISA-18.2 Alm12_RunoffFlow_HH: Wort Run-Off Flow High-High Cavitation [hL/h] *)
IF (rVotedRunoffFlow_HLH >= rSP_Alm12_RunoffFlow_HH) THEN
    rTmrOn_Alm12_RunoffFlow_HH := rTmrOn_Alm12_RunoffFlow_HH + rDtSec;
    rTmrOff_Alm12_RunoffFlow_HH := 0.0;
    IF (rTmrOn_Alm12_RunoffFlow_HH >= rDly_Alm12_RunoffFlow_HH) THEN
        IF NOT bAct_Alm12_RunoffFlow_HH THEN
            bAck_Alm12_RunoffFlow_HH := FALSE;
        END_IF;
        bAct_Alm12_RunoffFlow_HH := TRUE;
        bLatch_Alm12_RunoffFlow_HH := TRUE;
    END_IF;
ELSIF (rVotedRunoffFlow_HLH <= (rSP_Alm12_RunoffFlow_HH - rDB_Alm12_RunoffFlow_HH)) THEN
    rTmrOff_Alm12_RunoffFlow_HH := rTmrOff_Alm12_RunoffFlow_HH + rDtSec;
    rTmrOn_Alm12_RunoffFlow_HH := 0.0;
    IF (rTmrOff_Alm12_RunoffFlow_HH >= rDly_Alm12_RunoffFlow_HH) THEN
        bAct_Alm12_RunoffFlow_HH := FALSE;
    END_IF;
END_IF;
IF bLauterAlarmAckPB THEN
    bAck_Alm12_RunoffFlow_HH := TRUE;
END_IF;
IF bLauterResetPB AND NOT bAct_Alm12_RunoffFlow_HH THEN
    bLatch_Alm12_RunoffFlow_HH := FALSE;
    bEsc_Alm12_RunoffFlow_HH := FALSE;
END_IF;
IF bAct_Alm12_RunoffFlow_HH AND NOT bAck_Alm12_RunoffFlow_HH AND (rTmrOn_Alm12_RunoffFlow_HH >= (rDly_Alm12_RunoffFlow_HH + 15.0)) THEN
    bEsc_Alm12_RunoffFlow_HH := TRUE; (* Unacknowledged persistence escalates priority *)
END_IF;
IF bAct_Alm12_RunoffFlow_HH THEN
    bProcessAlarmActive := TRUE;
    IF (iPrio_Alm12_RunoffFlow_HH = 1) OR bEsc_Alm12_RunoffFlow_HH THEN
        bCriticalTripAlarmActive := TRUE;
    END_IF;
END_IF;

(* ISA-18.2 Alm13_GrantLevel_L: Wort Grant Vessel Level Low [%] *)
IF ((iPackMLState = 5) AND (iLauterSubPhase >= 4) AND (iLauterSubPhase <= 8) AND (rLevelGrantVessel_Pct <= rSP_Alm13_GrantLevel_L)) THEN
    rTmrOn_Alm13_GrantLevel_L := rTmrOn_Alm13_GrantLevel_L + rDtSec;
    rTmrOff_Alm13_GrantLevel_L := 0.0;
    IF (rTmrOn_Alm13_GrantLevel_L >= rDly_Alm13_GrantLevel_L) THEN
        IF NOT bAct_Alm13_GrantLevel_L THEN
            bAck_Alm13_GrantLevel_L := FALSE;
        END_IF;
        bAct_Alm13_GrantLevel_L := TRUE;
        bLatch_Alm13_GrantLevel_L := TRUE;
    END_IF;
ELSIF (rLevelGrantVessel_Pct >= (rSP_Alm13_GrantLevel_L + rDB_Alm13_GrantLevel_L)) THEN
    rTmrOff_Alm13_GrantLevel_L := rTmrOff_Alm13_GrantLevel_L + rDtSec;
    rTmrOn_Alm13_GrantLevel_L := 0.0;
    IF (rTmrOff_Alm13_GrantLevel_L >= rDly_Alm13_GrantLevel_L) THEN
        bAct_Alm13_GrantLevel_L := FALSE;
    END_IF;
END_IF;
IF bLauterAlarmAckPB THEN
    bAck_Alm13_GrantLevel_L := TRUE;
END_IF;
IF bLauterResetPB AND NOT bAct_Alm13_GrantLevel_L THEN
    bLatch_Alm13_GrantLevel_L := FALSE;
    bEsc_Alm13_GrantLevel_L := FALSE;
END_IF;
IF bAct_Alm13_GrantLevel_L AND NOT bAck_Alm13_GrantLevel_L AND (rTmrOn_Alm13_GrantLevel_L >= (rDly_Alm13_GrantLevel_L + 15.0)) THEN
    bEsc_Alm13_GrantLevel_L := TRUE; (* Unacknowledged persistence escalates priority *)
END_IF;
IF bAct_Alm13_GrantLevel_L THEN
    bProcessAlarmActive := TRUE;
    IF (iPrio_Alm13_GrantLevel_L = 1) OR bEsc_Alm13_GrantLevel_L THEN
        bCriticalTripAlarmActive := TRUE;
    END_IF;
END_IF;

(* ISA-18.2 Alm14_GrantLevel_HH: Wort Grant Vessel Overflow High-High [%] *)
IF (rLevelGrantVessel_Pct >= rSP_Alm14_GrantLevel_HH) THEN
    rTmrOn_Alm14_GrantLevel_HH := rTmrOn_Alm14_GrantLevel_HH + rDtSec;
    rTmrOff_Alm14_GrantLevel_HH := 0.0;
    IF (rTmrOn_Alm14_GrantLevel_HH >= rDly_Alm14_GrantLevel_HH) THEN
        IF NOT bAct_Alm14_GrantLevel_HH THEN
            bAck_Alm14_GrantLevel_HH := FALSE;
        END_IF;
        bAct_Alm14_GrantLevel_HH := TRUE;
        bLatch_Alm14_GrantLevel_HH := TRUE;
    END_IF;
ELSIF (rLevelGrantVessel_Pct <= (rSP_Alm14_GrantLevel_HH - rDB_Alm14_GrantLevel_HH)) THEN
    rTmrOff_Alm14_GrantLevel_HH := rTmrOff_Alm14_GrantLevel_HH + rDtSec;
    rTmrOn_Alm14_GrantLevel_HH := 0.0;
    IF (rTmrOff_Alm14_GrantLevel_HH >= rDly_Alm14_GrantLevel_HH) THEN
        bAct_Alm14_GrantLevel_HH := FALSE;
    END_IF;
END_IF;
IF bLauterAlarmAckPB THEN
    bAck_Alm14_GrantLevel_HH := TRUE;
END_IF;
IF bLauterResetPB AND NOT bAct_Alm14_GrantLevel_HH THEN
    bLatch_Alm14_GrantLevel_HH := FALSE;
    bEsc_Alm14_GrantLevel_HH := FALSE;
END_IF;
IF bAct_Alm14_GrantLevel_HH AND NOT bAck_Alm14_GrantLevel_HH AND (rTmrOn_Alm14_GrantLevel_HH >= (rDly_Alm14_GrantLevel_HH + 15.0)) THEN
    bEsc_Alm14_GrantLevel_HH := TRUE; (* Unacknowledged persistence escalates priority *)
END_IF;
IF bAct_Alm14_GrantLevel_HH THEN
    bProcessAlarmActive := TRUE;
    IF (iPrio_Alm14_GrantLevel_HH = 1) OR bEsc_Alm14_GrantLevel_HH THEN
        bCriticalTripAlarmActive := TRUE;
    END_IF;
END_IF;

(* ISA-18.2 Alm15_RakeTorque_H: Rotary Rake Drive Torque High [Nm] *)
IF (rRakeDriveTorque_Nm >= rSP_Alm15_RakeTorque_H) THEN
    rTmrOn_Alm15_RakeTorque_H := rTmrOn_Alm15_RakeTorque_H + rDtSec;
    rTmrOff_Alm15_RakeTorque_H := 0.0;
    IF (rTmrOn_Alm15_RakeTorque_H >= rDly_Alm15_RakeTorque_H) THEN
        IF NOT bAct_Alm15_RakeTorque_H THEN
            bAck_Alm15_RakeTorque_H := FALSE;
        END_IF;
        bAct_Alm15_RakeTorque_H := TRUE;
        bLatch_Alm15_RakeTorque_H := TRUE;
    END_IF;
ELSIF (rRakeDriveTorque_Nm <= (rSP_Alm15_RakeTorque_H - rDB_Alm15_RakeTorque_H)) THEN
    rTmrOff_Alm15_RakeTorque_H := rTmrOff_Alm15_RakeTorque_H + rDtSec;
    rTmrOn_Alm15_RakeTorque_H := 0.0;
    IF (rTmrOff_Alm15_RakeTorque_H >= rDly_Alm15_RakeTorque_H) THEN
        bAct_Alm15_RakeTorque_H := FALSE;
    END_IF;
END_IF;
IF bLauterAlarmAckPB THEN
    bAck_Alm15_RakeTorque_H := TRUE;
END_IF;
IF bLauterResetPB AND NOT bAct_Alm15_RakeTorque_H THEN
    bLatch_Alm15_RakeTorque_H := FALSE;
    bEsc_Alm15_RakeTorque_H := FALSE;
END_IF;
IF bAct_Alm15_RakeTorque_H AND NOT bAck_Alm15_RakeTorque_H AND (rTmrOn_Alm15_RakeTorque_H >= (rDly_Alm15_RakeTorque_H + 15.0)) THEN
    bEsc_Alm15_RakeTorque_H := TRUE; (* Unacknowledged persistence escalates priority *)
END_IF;
IF bAct_Alm15_RakeTorque_H THEN
    bProcessAlarmActive := TRUE;
    IF (iPrio_Alm15_RakeTorque_H = 1) OR bEsc_Alm15_RakeTorque_H THEN
        bCriticalTripAlarmActive := TRUE;
    END_IF;
END_IF;

(* ISA-18.2 Alm16_RakeTorque_HH: Rotary Rake Drive Torque High-High Shear Pin Protection [Nm] *)
IF (rRakeDriveTorque_Nm >= rSP_Alm16_RakeTorque_HH) THEN
    rTmrOn_Alm16_RakeTorque_HH := rTmrOn_Alm16_RakeTorque_HH + rDtSec;
    rTmrOff_Alm16_RakeTorque_HH := 0.0;
    IF (rTmrOn_Alm16_RakeTorque_HH >= rDly_Alm16_RakeTorque_HH) THEN
        IF NOT bAct_Alm16_RakeTorque_HH THEN
            bAck_Alm16_RakeTorque_HH := FALSE;
        END_IF;
        bAct_Alm16_RakeTorque_HH := TRUE;
        bLatch_Alm16_RakeTorque_HH := TRUE;
    END_IF;
ELSIF (rRakeDriveTorque_Nm <= (rSP_Alm16_RakeTorque_HH - rDB_Alm16_RakeTorque_HH)) THEN
    rTmrOff_Alm16_RakeTorque_HH := rTmrOff_Alm16_RakeTorque_HH + rDtSec;
    rTmrOn_Alm16_RakeTorque_HH := 0.0;
    IF (rTmrOff_Alm16_RakeTorque_HH >= rDly_Alm16_RakeTorque_HH) THEN
        bAct_Alm16_RakeTorque_HH := FALSE;
    END_IF;
END_IF;
IF bLauterAlarmAckPB THEN
    bAck_Alm16_RakeTorque_HH := TRUE;
END_IF;
IF bLauterResetPB AND NOT bAct_Alm16_RakeTorque_HH THEN
    bLatch_Alm16_RakeTorque_HH := FALSE;
    bEsc_Alm16_RakeTorque_HH := FALSE;
END_IF;
IF bAct_Alm16_RakeTorque_HH AND NOT bAck_Alm16_RakeTorque_HH AND (rTmrOn_Alm16_RakeTorque_HH >= (rDly_Alm16_RakeTorque_HH + 15.0)) THEN
    bEsc_Alm16_RakeTorque_HH := TRUE; (* Unacknowledged persistence escalates priority *)
END_IF;
IF bAct_Alm16_RakeTorque_HH THEN
    bProcessAlarmActive := TRUE;
    IF (iPrio_Alm16_RakeTorque_HH = 1) OR bEsc_Alm16_RakeTorque_HH THEN
        bCriticalTripAlarmActive := TRUE;
    END_IF;
END_IF;

(* ISA-18.2 Alm17_HydPressure_L: Hydraulic Rake Lifting HPU Pressure Low [bar] *)
IF (bCmdHydHPU_PumpEnable AND (rHydHPU_Pressure_Bar <= rSP_Alm17_HydPressure_L)) THEN
    rTmrOn_Alm17_HydPressure_L := rTmrOn_Alm17_HydPressure_L + rDtSec;
    rTmrOff_Alm17_HydPressure_L := 0.0;
    IF (rTmrOn_Alm17_HydPressure_L >= rDly_Alm17_HydPressure_L) THEN
        IF NOT bAct_Alm17_HydPressure_L THEN
            bAck_Alm17_HydPressure_L := FALSE;
        END_IF;
        bAct_Alm17_HydPressure_L := TRUE;
        bLatch_Alm17_HydPressure_L := TRUE;
    END_IF;
ELSIF (rHydHPU_Pressure_Bar >= (rSP_Alm17_HydPressure_L + rDB_Alm17_HydPressure_L)) THEN
    rTmrOff_Alm17_HydPressure_L := rTmrOff_Alm17_HydPressure_L + rDtSec;
    rTmrOn_Alm17_HydPressure_L := 0.0;
    IF (rTmrOff_Alm17_HydPressure_L >= rDly_Alm17_HydPressure_L) THEN
        bAct_Alm17_HydPressure_L := FALSE;
    END_IF;
END_IF;
IF bLauterAlarmAckPB THEN
    bAck_Alm17_HydPressure_L := TRUE;
END_IF;
IF bLauterResetPB AND NOT bAct_Alm17_HydPressure_L THEN
    bLatch_Alm17_HydPressure_L := FALSE;
    bEsc_Alm17_HydPressure_L := FALSE;
END_IF;
IF bAct_Alm17_HydPressure_L AND NOT bAck_Alm17_HydPressure_L AND (rTmrOn_Alm17_HydPressure_L >= (rDly_Alm17_HydPressure_L + 15.0)) THEN
    bEsc_Alm17_HydPressure_L := TRUE; (* Unacknowledged persistence escalates priority *)
END_IF;
IF bAct_Alm17_HydPressure_L THEN
    bProcessAlarmActive := TRUE;
    IF (iPrio_Alm17_HydPressure_L = 1) OR bEsc_Alm17_HydPressure_L THEN
        bCriticalTripAlarmActive := TRUE;
    END_IF;
END_IF;

(* ISA-18.2 Alm18_HydOilTemp_H: Hydraulic Power Unit Oil Temperature High [deg C] *)
IF (rHydHPU_OilTemp_DegC >= rSP_Alm18_HydOilTemp_H) THEN
    rTmrOn_Alm18_HydOilTemp_H := rTmrOn_Alm18_HydOilTemp_H + rDtSec;
    rTmrOff_Alm18_HydOilTemp_H := 0.0;
    IF (rTmrOn_Alm18_HydOilTemp_H >= rDly_Alm18_HydOilTemp_H) THEN
        IF NOT bAct_Alm18_HydOilTemp_H THEN
            bAck_Alm18_HydOilTemp_H := FALSE;
        END_IF;
        bAct_Alm18_HydOilTemp_H := TRUE;
        bLatch_Alm18_HydOilTemp_H := TRUE;
    END_IF;
ELSIF (rHydHPU_OilTemp_DegC <= (rSP_Alm18_HydOilTemp_H - rDB_Alm18_HydOilTemp_H)) THEN
    rTmrOff_Alm18_HydOilTemp_H := rTmrOff_Alm18_HydOilTemp_H + rDtSec;
    rTmrOn_Alm18_HydOilTemp_H := 0.0;
    IF (rTmrOff_Alm18_HydOilTemp_H >= rDly_Alm18_HydOilTemp_H) THEN
        bAct_Alm18_HydOilTemp_H := FALSE;
    END_IF;
END_IF;
IF bLauterAlarmAckPB THEN
    bAck_Alm18_HydOilTemp_H := TRUE;
END_IF;
IF bLauterResetPB AND NOT bAct_Alm18_HydOilTemp_H THEN
    bLatch_Alm18_HydOilTemp_H := FALSE;
    bEsc_Alm18_HydOilTemp_H := FALSE;
END_IF;
IF bAct_Alm18_HydOilTemp_H AND NOT bAck_Alm18_HydOilTemp_H AND (rTmrOn_Alm18_HydOilTemp_H >= (rDly_Alm18_HydOilTemp_H + 15.0)) THEN
    bEsc_Alm18_HydOilTemp_H := TRUE; (* Unacknowledged persistence escalates priority *)
END_IF;
IF bAct_Alm18_HydOilTemp_H THEN
    bProcessAlarmActive := TRUE;
    IF (iPrio_Alm18_HydOilTemp_H = 1) OR bEsc_Alm18_HydOilTemp_H THEN
        bCriticalTripAlarmActive := TRUE;
    END_IF;
END_IF;

(* ISA-18.2 Alm19_RakeClearance_LL: Rake Blade Sieve Clearance Low-Low Screen Strike Risk [mm] *)
IF (rVotedRakeHeight_Mm <= rSP_Alm19_RakeClearance_LL) THEN
    rTmrOn_Alm19_RakeClearance_LL := rTmrOn_Alm19_RakeClearance_LL + rDtSec;
    rTmrOff_Alm19_RakeClearance_LL := 0.0;
    IF (rTmrOn_Alm19_RakeClearance_LL >= rDly_Alm19_RakeClearance_LL) THEN
        IF NOT bAct_Alm19_RakeClearance_LL THEN
            bAck_Alm19_RakeClearance_LL := FALSE;
        END_IF;
        bAct_Alm19_RakeClearance_LL := TRUE;
        bLatch_Alm19_RakeClearance_LL := TRUE;
    END_IF;
ELSIF (rVotedRakeHeight_Mm >= (rSP_Alm19_RakeClearance_LL + rDB_Alm19_RakeClearance_LL)) THEN
    rTmrOff_Alm19_RakeClearance_LL := rTmrOff_Alm19_RakeClearance_LL + rDtSec;
    rTmrOn_Alm19_RakeClearance_LL := 0.0;
    IF (rTmrOff_Alm19_RakeClearance_LL >= rDly_Alm19_RakeClearance_LL) THEN
        bAct_Alm19_RakeClearance_LL := FALSE;
    END_IF;
END_IF;
IF bLauterAlarmAckPB THEN
    bAck_Alm19_RakeClearance_LL := TRUE;
END_IF;
IF bLauterResetPB AND NOT bAct_Alm19_RakeClearance_LL THEN
    bLatch_Alm19_RakeClearance_LL := FALSE;
    bEsc_Alm19_RakeClearance_LL := FALSE;
END_IF;
IF bAct_Alm19_RakeClearance_LL AND NOT bAck_Alm19_RakeClearance_LL AND (rTmrOn_Alm19_RakeClearance_LL >= (rDly_Alm19_RakeClearance_LL + 15.0)) THEN
    bEsc_Alm19_RakeClearance_LL := TRUE; (* Unacknowledged persistence escalates priority *)
END_IF;
IF bAct_Alm19_RakeClearance_LL THEN
    bProcessAlarmActive := TRUE;
    IF (iPrio_Alm19_RakeClearance_LL = 1) OR bEsc_Alm19_RakeClearance_LL THEN
        bCriticalTripAlarmActive := TRUE;
    END_IF;
END_IF;

(* ISA-18.2 Alm20_SpargePress_L: Sparging Header Pressure Low [bar] *)
IF ((iPackMLState = 5) AND (iLauterSubPhase >= 6) AND (iLauterSubPhase <= 8) AND (rPressSpargeHeader_Bar <= rSP_Alm20_SpargePress_L)) THEN
    rTmrOn_Alm20_SpargePress_L := rTmrOn_Alm20_SpargePress_L + rDtSec;
    rTmrOff_Alm20_SpargePress_L := 0.0;
    IF (rTmrOn_Alm20_SpargePress_L >= rDly_Alm20_SpargePress_L) THEN
        IF NOT bAct_Alm20_SpargePress_L THEN
            bAck_Alm20_SpargePress_L := FALSE;
        END_IF;
        bAct_Alm20_SpargePress_L := TRUE;
        bLatch_Alm20_SpargePress_L := TRUE;
    END_IF;
ELSIF (rPressSpargeHeader_Bar >= (rSP_Alm20_SpargePress_L + rDB_Alm20_SpargePress_L)) THEN
    rTmrOff_Alm20_SpargePress_L := rTmrOff_Alm20_SpargePress_L + rDtSec;
    rTmrOn_Alm20_SpargePress_L := 0.0;
    IF (rTmrOff_Alm20_SpargePress_L >= rDly_Alm20_SpargePress_L) THEN
        bAct_Alm20_SpargePress_L := FALSE;
    END_IF;
END_IF;
IF bLauterAlarmAckPB THEN
    bAck_Alm20_SpargePress_L := TRUE;
END_IF;
IF bLauterResetPB AND NOT bAct_Alm20_SpargePress_L THEN
    bLatch_Alm20_SpargePress_L := FALSE;
    bEsc_Alm20_SpargePress_L := FALSE;
END_IF;
IF bAct_Alm20_SpargePress_L AND NOT bAck_Alm20_SpargePress_L AND (rTmrOn_Alm20_SpargePress_L >= (rDly_Alm20_SpargePress_L + 15.0)) THEN
    bEsc_Alm20_SpargePress_L := TRUE; (* Unacknowledged persistence escalates priority *)
END_IF;
IF bAct_Alm20_SpargePress_L THEN
    bProcessAlarmActive := TRUE;
    IF (iPrio_Alm20_SpargePress_L = 1) OR bEsc_Alm20_SpargePress_L THEN
        bCriticalTripAlarmActive := TRUE;
    END_IF;
END_IF;

(* ISA-18.2 Alm21_BedTemp_L: Grain Bed Temperature Low [deg C] *)
IF ((iPackMLState = 5) AND (rTempMashBed_DegC <= rSP_Alm21_BedTemp_L)) THEN
    rTmrOn_Alm21_BedTemp_L := rTmrOn_Alm21_BedTemp_L + rDtSec;
    rTmrOff_Alm21_BedTemp_L := 0.0;
    IF (rTmrOn_Alm21_BedTemp_L >= rDly_Alm21_BedTemp_L) THEN
        IF NOT bAct_Alm21_BedTemp_L THEN
            bAck_Alm21_BedTemp_L := FALSE;
        END_IF;
        bAct_Alm21_BedTemp_L := TRUE;
        bLatch_Alm21_BedTemp_L := TRUE;
    END_IF;
ELSIF (rTempMashBed_DegC >= (rSP_Alm21_BedTemp_L + rDB_Alm21_BedTemp_L)) THEN
    rTmrOff_Alm21_BedTemp_L := rTmrOff_Alm21_BedTemp_L + rDtSec;
    rTmrOn_Alm21_BedTemp_L := 0.0;
    IF (rTmrOff_Alm21_BedTemp_L >= rDly_Alm21_BedTemp_L) THEN
        bAct_Alm21_BedTemp_L := FALSE;
    END_IF;
END_IF;
IF bLauterAlarmAckPB THEN
    bAck_Alm21_BedTemp_L := TRUE;
END_IF;
IF bLauterResetPB AND NOT bAct_Alm21_BedTemp_L THEN
    bLatch_Alm21_BedTemp_L := FALSE;
    bEsc_Alm21_BedTemp_L := FALSE;
END_IF;
IF bAct_Alm21_BedTemp_L AND NOT bAck_Alm21_BedTemp_L AND (rTmrOn_Alm21_BedTemp_L >= (rDly_Alm21_BedTemp_L + 15.0)) THEN
    bEsc_Alm21_BedTemp_L := TRUE; (* Unacknowledged persistence escalates priority *)
END_IF;
IF bAct_Alm21_BedTemp_L THEN
    bProcessAlarmActive := TRUE;
    IF (iPrio_Alm21_BedTemp_L = 1) OR bEsc_Alm21_BedTemp_L THEN
        bCriticalTripAlarmActive := TRUE;
    END_IF;
END_IF;

(* ISA-18.2 Alm22_ExtractYield_L: Brewhouse Extract Recovery Yield Low [%] *)
IF ((iPackMLState = 5) AND (iLauterSubPhase = 9) AND (rBatchExtractRecovery_Pct <= rSP_Alm22_ExtractYield_L)) THEN
    rTmrOn_Alm22_ExtractYield_L := rTmrOn_Alm22_ExtractYield_L + rDtSec;
    rTmrOff_Alm22_ExtractYield_L := 0.0;
    IF (rTmrOn_Alm22_ExtractYield_L >= rDly_Alm22_ExtractYield_L) THEN
        IF NOT bAct_Alm22_ExtractYield_L THEN
            bAck_Alm22_ExtractYield_L := FALSE;
        END_IF;
        bAct_Alm22_ExtractYield_L := TRUE;
        bLatch_Alm22_ExtractYield_L := TRUE;
    END_IF;
ELSIF (rBatchExtractRecovery_Pct >= (rSP_Alm22_ExtractYield_L + rDB_Alm22_ExtractYield_L)) THEN
    rTmrOff_Alm22_ExtractYield_L := rTmrOff_Alm22_ExtractYield_L + rDtSec;
    rTmrOn_Alm22_ExtractYield_L := 0.0;
    IF (rTmrOff_Alm22_ExtractYield_L >= rDly_Alm22_ExtractYield_L) THEN
        bAct_Alm22_ExtractYield_L := FALSE;
    END_IF;
END_IF;
IF bLauterAlarmAckPB THEN
    bAck_Alm22_ExtractYield_L := TRUE;
END_IF;
IF bLauterResetPB AND NOT bAct_Alm22_ExtractYield_L THEN
    bLatch_Alm22_ExtractYield_L := FALSE;
    bEsc_Alm22_ExtractYield_L := FALSE;
END_IF;
IF bAct_Alm22_ExtractYield_L AND NOT bAck_Alm22_ExtractYield_L AND (rTmrOn_Alm22_ExtractYield_L >= (rDly_Alm22_ExtractYield_L + 15.0)) THEN
    bEsc_Alm22_ExtractYield_L := TRUE; (* Unacknowledged persistence escalates priority *)
END_IF;
IF bAct_Alm22_ExtractYield_L THEN
    bProcessAlarmActive := TRUE;
    IF (iPrio_Alm22_ExtractYield_L = 1) OR bEsc_Alm22_ExtractYield_L THEN
        bCriticalTripAlarmActive := TRUE;
    END_IF;
END_IF;

(* ISA-18.2 Alm23_AugerCurrent_HH: Spent Grain Screw Auger Overcurrent Jam [A] *)
IF (bCmdSpentGrainAugerRun AND (rSpentGrainAugerCurrent_A >= rSP_Alm23_AugerCurrent_HH)) THEN
    rTmrOn_Alm23_AugerCurrent_HH := rTmrOn_Alm23_AugerCurrent_HH + rDtSec;
    rTmrOff_Alm23_AugerCurrent_HH := 0.0;
    IF (rTmrOn_Alm23_AugerCurrent_HH >= rDly_Alm23_AugerCurrent_HH) THEN
        IF NOT bAct_Alm23_AugerCurrent_HH THEN
            bAck_Alm23_AugerCurrent_HH := FALSE;
        END_IF;
        bAct_Alm23_AugerCurrent_HH := TRUE;
        bLatch_Alm23_AugerCurrent_HH := TRUE;
    END_IF;
ELSIF (rSpentGrainAugerCurrent_A <= (rSP_Alm23_AugerCurrent_HH - rDB_Alm23_AugerCurrent_HH)) THEN
    rTmrOff_Alm23_AugerCurrent_HH := rTmrOff_Alm23_AugerCurrent_HH + rDtSec;
    rTmrOn_Alm23_AugerCurrent_HH := 0.0;
    IF (rTmrOff_Alm23_AugerCurrent_HH >= rDly_Alm23_AugerCurrent_HH) THEN
        bAct_Alm23_AugerCurrent_HH := FALSE;
    END_IF;
END_IF;
IF bLauterAlarmAckPB THEN
    bAck_Alm23_AugerCurrent_HH := TRUE;
END_IF;
IF bLauterResetPB AND NOT bAct_Alm23_AugerCurrent_HH THEN
    bLatch_Alm23_AugerCurrent_HH := FALSE;
    bEsc_Alm23_AugerCurrent_HH := FALSE;
END_IF;
IF bAct_Alm23_AugerCurrent_HH AND NOT bAck_Alm23_AugerCurrent_HH AND (rTmrOn_Alm23_AugerCurrent_HH >= (rDly_Alm23_AugerCurrent_HH + 15.0)) THEN
    bEsc_Alm23_AugerCurrent_HH := TRUE; (* Unacknowledged persistence escalates priority *)
END_IF;
IF bAct_Alm23_AugerCurrent_HH THEN
    bProcessAlarmActive := TRUE;
    IF (iPrio_Alm23_AugerCurrent_HH = 1) OR bEsc_Alm23_AugerCurrent_HH THEN
        bCriticalTripAlarmActive := TRUE;
    END_IF;
END_IF;

(* ISA-18.2 Alm24_TMR_SystemDegraded: 2oo3 TMR Redundancy Degraded [boolean] *)
IF (bTMR_DiffPress_Degraded2oo2 OR bTMR_DiffPress_Degraded1oo1 OR bTMR_TempSparge_Degraded2oo2 OR bTMR_TempSparge_Degraded1oo1 OR bTMR_FlowRunoff_Degraded2oo2 OR bTMR_FlowRunoff_Degraded1oo1 OR bTMR_Turbidity_Degraded2oo2 OR bTMR_Turbidity_Degraded1oo1 OR bTMR_RakePos_Degraded2oo2 OR bTMR_RakePos_Degraded1oo1 OR bTMR_RakeSpeed_Degraded2oo2 OR bTMR_RakeSpeed_Degraded1oo1) THEN
    rTmrOn_Alm24_TMR_SystemDegraded := rTmrOn_Alm24_TMR_SystemDegraded + rDtSec;
    rTmrOff_Alm24_TMR_SystemDegraded := 0.0;
    IF (rTmrOn_Alm24_TMR_SystemDegraded >= rDly_Alm24_TMR_SystemDegraded) THEN
        IF NOT bAct_Alm24_TMR_SystemDegraded THEN
            bAck_Alm24_TMR_SystemDegraded := FALSE;
        END_IF;
        bAct_Alm24_TMR_SystemDegraded := TRUE;
        bLatch_Alm24_TMR_SystemDegraded := TRUE;
    END_IF;
ELSIF (NOT (bTMR_DiffPress_Degraded2oo2 OR bTMR_DiffPress_Degraded1oo1 OR bTMR_TempSparge_Degraded2oo2 OR bTMR_TempSparge_Degraded1oo1 OR bTMR_FlowRunoff_Degraded2oo2 OR bTMR_FlowRunoff_Degraded1oo1 OR bTMR_Turbidity_Degraded2oo2 OR bTMR_Turbidity_Degraded1oo1 OR bTMR_RakePos_Degraded2oo2 OR bTMR_RakePos_Degraded1oo1 OR bTMR_RakeSpeed_Degraded2oo2 OR bTMR_RakeSpeed_Degraded1oo1)) THEN
    rTmrOff_Alm24_TMR_SystemDegraded := rTmrOff_Alm24_TMR_SystemDegraded + rDtSec;
    rTmrOn_Alm24_TMR_SystemDegraded := 0.0;
    IF (rTmrOff_Alm24_TMR_SystemDegraded >= rDly_Alm24_TMR_SystemDegraded) THEN
        bAct_Alm24_TMR_SystemDegraded := FALSE;
    END_IF;
END_IF;
IF bLauterAlarmAckPB THEN
    bAck_Alm24_TMR_SystemDegraded := TRUE;
END_IF;
IF bLauterResetPB AND NOT bAct_Alm24_TMR_SystemDegraded THEN
    bLatch_Alm24_TMR_SystemDegraded := FALSE;
    bEsc_Alm24_TMR_SystemDegraded := FALSE;
END_IF;
IF bAct_Alm24_TMR_SystemDegraded AND NOT bAck_Alm24_TMR_SystemDegraded AND (rTmrOn_Alm24_TMR_SystemDegraded >= (rDly_Alm24_TMR_SystemDegraded + 15.0)) THEN
    bEsc_Alm24_TMR_SystemDegraded := TRUE; (* Unacknowledged persistence escalates priority *)
END_IF;
IF bAct_Alm24_TMR_SystemDegraded THEN
    bProcessAlarmActive := TRUE;
    IF (iPrio_Alm24_TMR_SystemDegraded = 1) OR bEsc_Alm24_TMR_SystemDegraded THEN
        bCriticalTripAlarmActive := TRUE;
    END_IF;
END_IF;

(* ==================================================================================================================== *)
(* PHASE 6: SAFETY INSTRUMENTED SYSTEM (SIS / SIF) ISO 13849-1 CATEGORY 4 PL e INTERLOCKS                             *)
(* ==================================================================================================================== *)

(* SIF-1: Dual-Channel Emergency Stop Safety Relay Verification (50 ms discrepancy limit) *)
IF (bSIF_EStopLoop_ChA <> bSIF_EStopLoop_ChB) THEN
    rSIF_EStop_DiscrepTimer := rSIF_EStop_DiscrepTimer + rDtSec;
ELSE
    rSIF_EStop_DiscrepTimer := 0.0;
END_IF;
IF (NOT bSIF_EStopLoop_ChA) OR (NOT bSIF_EStopLoop_ChB) OR (rSIF_EStop_DiscrepTimer >= 0.050) THEN
    bSIF_EStopFault := TRUE;
ELSIF bLauterClearPB AND bSIF_EStopLoop_ChA AND bSIF_EStopLoop_ChB THEN
    bSIF_EStopFault := FALSE;
END_IF;

(* SIF-2: Dual-Channel Top & Side Vessel Access Manway Interlock Verification *)
IF (bSIF_TopManwayClosed_ChA <> bSIF_TopManwayClosed_ChB) THEN
    rSIF_TopManway_DiscrepTimer := rSIF_TopManway_DiscrepTimer + rDtSec;
ELSE
    rSIF_TopManway_DiscrepTimer := 0.0;
END_IF;
IF (bSIF_SideManwayClosed_ChA <> bSIF_SideManwayClosed_ChB) THEN
    rSIF_SideManway_DiscrepTimer := rSIF_SideManway_DiscrepTimer + rDtSec;
ELSE
    rSIF_SideManway_DiscrepTimer := 0.0;
END_IF;
IF (NOT bSIF_TopManwayClosed_ChA) OR (NOT bSIF_TopManwayClosed_ChB) OR (rSIF_TopManway_DiscrepTimer >= 0.050) OR (NOT bSIF_SideManwayClosed_ChA) OR (NOT bSIF_SideManwayClosed_ChB) OR (rSIF_SideManway_DiscrepTimer >= 0.050) THEN
    bSIF_ManwayFault := TRUE;
ELSIF bLauterClearPB AND bSIF_TopManwayClosed_ChA AND bSIF_TopManwayClosed_ChB AND bSIF_SideManwayClosed_ChA AND bSIF_SideManwayClosed_ChB THEN
    bSIF_ManwayFault := FALSE;
END_IF;

(* SIF-3: Dual-Channel Zero-Speed Safety Relay & Manway Guard Unlock Permissive *)
IF (bSIF_ZeroSpeedRelay_ChA <> bSIF_ZeroSpeedRelay_ChB) THEN
    rSIF_ZeroSpeed_DiscrepTimer := rSIF_ZeroSpeed_DiscrepTimer + rDtSec;
ELSE
    rSIF_ZeroSpeed_DiscrepTimer := 0.0;
END_IF;
IF (rSIF_ZeroSpeed_DiscrepTimer >= 0.050) THEN
    bSIF_ZeroSpeedFault := TRUE;
ELSIF bLauterClearPB AND (bSIF_ZeroSpeedRelay_ChA = bSIF_ZeroSpeedRelay_ChB) THEN
    bSIF_ZeroSpeedFault := FALSE;
END_IF;
(* Unlock vessel manways ONLY when zero-speed confirmed, pump off, CIP off, and bed depressurized *)
bSIF_ManwayUnlockPermissive := bSIF_ZeroSpeedRelay_ChA AND bSIF_ZeroSpeedRelay_ChB AND (NOT bSIF_ZeroSpeedFault) AND (rVotedRakeSpeed_Rpm <= 0.05) AND (rVotedRunoffFlow_HLH <= 1.0) AND (NOT bCmdCIP_SprayBallEnable) AND (rTempMashBed_DegC <= 50.0);

(* SIF-4: Tun Headspace Confined-Space O2 / CO2 / LEL Purge Verification *)
IF (bSIF_AtmosphereSafe_ChA <> bSIF_AtmosphereSafe_ChB) THEN
    rSIF_Atmosphere_DiscrepTimer := rSIF_Atmosphere_DiscrepTimer + rDtSec;
ELSE
    rSIF_Atmosphere_DiscrepTimer := 0.0;
END_IF;
IF (rSIF_Atmosphere_DiscrepTimer >= 0.080) OR ((NOT bSIF_TopManwayClosed_ChA) AND ((NOT bSIF_AtmosphereSafe_ChA) OR (NOT bSIF_AtmosphereSafe_ChB))) THEN
    bSIF_AtmosphereFault := TRUE;
ELSIF bLauterClearPB AND bSIF_AtmosphereSafe_ChA AND bSIF_AtmosphereSafe_ChB THEN
    bSIF_AtmosphereFault := FALSE;
END_IF;

(* SIF-5: External Device Monitoring (EDM) Contactor & Hydraulic Dump Valve Spool Verification *)
IF (bSIF_RakeContactorEDM_ChA <> bSIF_RakeContactorEDM_ChB) OR (bSIF_HydValveEDM_ChA <> bSIF_HydValveEDM_ChB) THEN
    rSIF_EDM_DiscrepTimer := rSIF_EDM_DiscrepTimer + rDtSec;
ELSE
    rSIF_EDM_DiscrepTimer := 0.0;
END_IF;
IF (rSIF_EDM_DiscrepTimer >= 0.080) THEN
    bSIF_EDM_Fault := TRUE;
ELSIF bLauterClearPB AND (bSIF_RakeContactorEDM_ChA = bSIF_RakeContactorEDM_ChB) AND (bSIF_HydValveEDM_ChA = bSIF_HydValveEDM_ChB) THEN
    bSIF_EDM_Fault := FALSE;
END_IF;

(* SIF-6: False-Bottom Wedge-Wire Screen Structural Collapse Prevention & Rake Clearance SIF *)
IF bAct_Alm03_DiffPress_Collapse OR bAct_Alm16_RakeTorque_HH OR bAct_Alm19_RakeClearance_LL OR bAct_Alm23_AugerCurrent_HH THEN
    bSIF_ScreenCollapseTrip := TRUE;
ELSIF bLauterClearPB AND NOT bAct_Alm03_DiffPress_Collapse AND NOT bAct_Alm16_RakeTorque_HH AND NOT bAct_Alm19_RakeClearance_LL AND NOT bAct_Alm23_AugerCurrent_HH THEN
    bSIF_ScreenCollapseTrip := FALSE;
END_IF;

(* Master Cat 4 / PL e Safety Permissive Synthesis & Dual-Channel STO Output Enforcement *)
bEmergencyTripActive := bSIF_EStopFault OR bSIF_ManwayFault OR bSIF_ZeroSpeedFault OR bSIF_AtmosphereFault OR bSIF_EDM_Fault OR bSIF_ScreenCollapseTrip;
bSafetyCircuitHealthy_PL_e := NOT bEmergencyTripActive;
IF bSafetyCircuitHealthy_PL_e AND (iPackMLState <> 14) AND (iPackMLState <> 15) THEN
    bSIF_STO_Output_ChA := TRUE;
    bSIF_STO_Output_ChB := TRUE;
ELSE
    (* Immediate hardware-level Safe Torque Off and actuator isolation *)
    bSIF_STO_Output_ChA := FALSE;
    bSIF_STO_Output_ChB := FALSE;
    bCmdRakeDriveEnable := FALSE;
    bCmdHydHPU_PumpEnable := FALSE;
    rCmdRunoffPumpVFD_Pct := 0.0;
    rCmdRakeRotSpeed_Rpm := 0.0;
    rCmdRakeLiftServo_Pct := 0.0;
    rCmdSpargeHotSteamValve_Pct := 0.0;
    bCmdCIP_SprayBallEnable := FALSE;
    bCmdSpentGrainAugerRun := FALSE;
END_IF;

(* ==================================================================================================================== *)
(* PHASE 7: 32-BIT BIT-PACKED INDUSTRIAL TELEMETRY, DIAGNOSTICS & ROLLING 50-BREW SPC Cpk ENGINE                     *)
(* ==================================================================================================================== *)

(* Step 1: Pack 32-Bit Status Word 1 (PackML State, Sub-Phase & Primary Actuators) *)
dwStatusWord1_FSM := 16#00000000;
dwStatusWord1_FSM := dwStatusWord1_FSM OR INT_TO_DWORD(iPackMLState AND 16#001F); (* Bits 0..4: PackML State 0..16 *)
dwStatusWord1_FSM := dwStatusWord1_FSM OR SHL(INT_TO_DWORD(iLauterSubPhase AND 16#000F), 5); (* Bits 5..8: Sub-Phase *)
IF bSafetyCircuitHealthy_PL_e THEN dwStatusWord1_FSM := dwStatusWord1_FSM OR 16#00000200; END_IF; (* Bit 9 *)
IF bCmdKettleWortRouteActive THEN dwStatusWord1_FSM := dwStatusWord1_FSM OR 16#00000400; END_IF; (* Bit 10 *)
IF bCmdRakeDriveEnable THEN dwStatusWord1_FSM := dwStatusWord1_FSM OR 16#00000800; END_IF; (* Bit 11 *)
IF bCmdHydHPU_PumpEnable THEN dwStatusWord1_FSM := dwStatusWord1_FSM OR 16#00001000; END_IF; (* Bit 12 *)
IF bCmdUnderletValveOpen THEN dwStatusWord1_FSM := dwStatusWord1_FSM OR 16#00002000; END_IF; (* Bit 13 *)
IF bCmdSpentGrainPlowLower THEN dwStatusWord1_FSM := dwStatusWord1_FSM OR 16#00004000; END_IF; (* Bit 14 *)
IF bCmdSpentGrainChuteOpen THEN dwStatusWord1_FSM := dwStatusWord1_FSM OR 16#00008000; END_IF; (* Bit 15 *)
IF bCmdSpentGrainAugerRun THEN dwStatusWord1_FSM := dwStatusWord1_FSM OR 16#00010000; END_IF; (* Bit 16 *)
IF bCmdCIP_SprayBallEnable THEN dwStatusWord1_FSM := dwStatusWord1_FSM OR 16#00020000; END_IF; (* Bit 17 *)
IF bVorlaufPassed THEN dwStatusWord1_FSM := dwStatusWord1_FSM OR 16#00040000; END_IF; (* Bit 18 *)
IF bSpargeComplete THEN dwStatusWord1_FSM := dwStatusWord1_FSM OR 16#00080000; END_IF; (* Bit 19 *)
IF bEmergencyTripActive THEN dwStatusWord1_FSM := dwStatusWord1_FSM OR 16#00100000; END_IF; (* Bit 20 *)
IF bProcessAlarmActive THEN dwStatusWord1_FSM := dwStatusWord1_FSM OR 16#00200000; END_IF; (* Bit 21 *)
IF bCriticalTripAlarmActive THEN dwStatusWord1_FSM := dwStatusWord1_FSM OR 16#00400000; END_IF; (* Bit 22 *)
IF bSIF_ManwayUnlockPermissive THEN dwStatusWord1_FSM := dwStatusWord1_FSM OR 16#00800000; END_IF; (* Bit 23 *)

(* Step 2: Pack 32-Bit Status Word 2 (TMR Channel Health Masks & Batch Milestones) *)
dwStatusWord2_Subsystems := 16#00000000;
dwStatusWord2_Subsystems := dwStatusWord2_Subsystems OR BYTE_TO_DWORD(byTMR_DiffPress_HealthMask AND 16#07);
dwStatusWord2_Subsystems := dwStatusWord2_Subsystems OR SHL(BYTE_TO_DWORD(byTMR_TempSparge_HealthMask AND 16#07), 3);
dwStatusWord2_Subsystems := dwStatusWord2_Subsystems OR SHL(BYTE_TO_DWORD(byTMR_FlowRunoff_HealthMask AND 16#07), 6);
dwStatusWord2_Subsystems := dwStatusWord2_Subsystems OR SHL(BYTE_TO_DWORD(byTMR_Turbidity_HealthMask AND 16#07), 9);
dwStatusWord2_Subsystems := dwStatusWord2_Subsystems OR SHL(BYTE_TO_DWORD(byTMR_RakePos_HealthMask AND 16#07), 12);
dwStatusWord2_Subsystems := dwStatusWord2_Subsystems OR SHL(BYTE_TO_DWORD(byTMR_RakeSpeed_HealthMask AND 16#07), 15);
IF bUnderletComplete THEN dwStatusWord2_Subsystems := dwStatusWord2_Subsystems OR 16#00040000; END_IF;
IF bMashSettledComplete THEN dwStatusWord2_Subsystems := dwStatusWord2_Subsystems OR 16#00080000; END_IF;
IF bFirstWortComplete THEN dwStatusWord2_Subsystems := dwStatusWord2_Subsystems OR 16#00100000; END_IF;
IF bFinalDrainComplete THEN dwStatusWord2_Subsystems := dwStatusWord2_Subsystems OR 16#00200000; END_IF;
IF bSpentGrainPlowComplete THEN dwStatusWord2_Subsystems := dwStatusWord2_Subsystems OR 16#00400000; END_IF;
IF bMPC_Converged THEN dwStatusWord2_Subsystems := dwStatusWord2_Subsystems OR 16#00800000; END_IF;

(* Step 3: Pack Cumulative Kettle Wort Volume [0.1 hL] & Electronic Batch Record CRC-32 Hash *)
dwStatusWord3_WortVolume := REAL_TO_DWORD(MAX(0.0, rTotalWortCollected_HL * 10.0));
IF (iPackMLState = 5) THEN
    dwRollingEBR_CRC := (dwRollingEBR_CRC XOR REAL_TO_DWORD(rVotedDiffPress_Mbar * 100.0)) + REAL_TO_DWORD(rVotedSpargeTemp_DegC * 100.0);
    dwRollingEBR_CRC := ROL(dwRollingEBR_CRC, 5) XOR REAL_TO_DWORD(rVotedTurbidity_EBC * 100.0);
END_IF;
dwStatusWord4_BatchHash := dwRollingEBR_CRC;

(* Step 4: Pack ISA-18.2 Alarm Telemetry Words 1..8 *)
dwAlarmWord1_DiffPress := 16#00000000;
IF bAct_Alm01_DiffPress_H THEN dwAlarmWord1_DiffPress := dwAlarmWord1_DiffPress OR 16#00000001; END_IF;
IF bAct_Alm02_DiffPress_HH THEN dwAlarmWord1_DiffPress := dwAlarmWord1_DiffPress OR 16#00000002; END_IF;
IF bAct_Alm03_DiffPress_Collapse THEN dwAlarmWord1_DiffPress := dwAlarmWord1_DiffPress OR 16#00000004; END_IF;
IF bAct_Alm04_DiffPress_RadialImbal THEN dwAlarmWord1_DiffPress := dwAlarmWord1_DiffPress OR 16#00000008; END_IF;

dwAlarmWord2_Thermal := 16#00000000;
IF bAct_Alm05_SpargeTemp_H THEN dwAlarmWord2_Thermal := dwAlarmWord2_Thermal OR 16#00000001; END_IF;
IF bAct_Alm06_SpargeTemp_HH THEN dwAlarmWord2_Thermal := dwAlarmWord2_Thermal OR 16#00000002; END_IF;
IF bAct_Alm07_SpargeTemp_L THEN dwAlarmWord2_Thermal := dwAlarmWord2_Thermal OR 16#00000004; END_IF;
IF bAct_Alm08_SpargeTemp_LL THEN dwAlarmWord2_Thermal := dwAlarmWord2_Thermal OR 16#00000008; END_IF;
IF bAct_Alm21_BedTemp_L THEN dwAlarmWord2_Thermal := dwAlarmWord2_Thermal OR 16#00000010; END_IF;

dwAlarmWord3_TurbidityFlow := 16#00000000;
IF bAct_Alm09_Turbidity_H THEN dwAlarmWord3_TurbidityFlow := dwAlarmWord3_TurbidityFlow OR 16#00000001; END_IF;
IF bAct_Alm10_Turbidity_HH THEN dwAlarmWord3_TurbidityFlow := dwAlarmWord3_TurbidityFlow OR 16#00000002; END_IF;
IF bAct_Alm11_RunoffFlow_L THEN dwAlarmWord3_TurbidityFlow := dwAlarmWord3_TurbidityFlow OR 16#00000004; END_IF;
IF bAct_Alm12_RunoffFlow_HH THEN dwAlarmWord3_TurbidityFlow := dwAlarmWord3_TurbidityFlow OR 16#00000008; END_IF;
IF bAct_Alm13_GrantLevel_L THEN dwAlarmWord3_TurbidityFlow := dwAlarmWord3_TurbidityFlow OR 16#00000010; END_IF;
IF bAct_Alm14_GrantLevel_HH THEN dwAlarmWord3_TurbidityFlow := dwAlarmWord3_TurbidityFlow OR 16#00000020; END_IF;
IF bAct_Alm20_SpargePress_L THEN dwAlarmWord3_TurbidityFlow := dwAlarmWord3_TurbidityFlow OR 16#00000040; END_IF;

dwAlarmWord4_MechHyd := 16#00000000;
IF bAct_Alm15_RakeTorque_H THEN dwAlarmWord4_MechHyd := dwAlarmWord4_MechHyd OR 16#00000001; END_IF;
IF bAct_Alm16_RakeTorque_HH THEN dwAlarmWord4_MechHyd := dwAlarmWord4_MechHyd OR 16#00000002; END_IF;
IF bAct_Alm17_HydPressure_L THEN dwAlarmWord4_MechHyd := dwAlarmWord4_MechHyd OR 16#00000004; END_IF;
IF bAct_Alm18_HydOilTemp_H THEN dwAlarmWord4_MechHyd := dwAlarmWord4_MechHyd OR 16#00000008; END_IF;
IF bAct_Alm19_RakeClearance_LL THEN dwAlarmWord4_MechHyd := dwAlarmWord4_MechHyd OR 16#00000010; END_IF;

dwAlarmWord5_TMR_Discrep := 16#00000000;
IF bTMR_DiffPress_LatchedFaultA THEN dwAlarmWord5_TMR_Discrep := dwAlarmWord5_TMR_Discrep OR 16#00000001; END_IF;
IF bTMR_DiffPress_LatchedFaultB THEN dwAlarmWord5_TMR_Discrep := dwAlarmWord5_TMR_Discrep OR 16#00000002; END_IF;
IF bTMR_DiffPress_LatchedFaultC THEN dwAlarmWord5_TMR_Discrep := dwAlarmWord5_TMR_Discrep OR 16#00000004; END_IF;
IF bTMR_TempSparge_LatchedFaultA THEN dwAlarmWord5_TMR_Discrep := dwAlarmWord5_TMR_Discrep OR 16#00000008; END_IF;
IF bTMR_TempSparge_LatchedFaultB THEN dwAlarmWord5_TMR_Discrep := dwAlarmWord5_TMR_Discrep OR 16#00000010; END_IF;
IF bTMR_TempSparge_LatchedFaultC THEN dwAlarmWord5_TMR_Discrep := dwAlarmWord5_TMR_Discrep OR 16#00000020; END_IF;
IF bTMR_FlowRunoff_LatchedFaultA THEN dwAlarmWord5_TMR_Discrep := dwAlarmWord5_TMR_Discrep OR 16#00000040; END_IF;
IF bTMR_FlowRunoff_LatchedFaultB THEN dwAlarmWord5_TMR_Discrep := dwAlarmWord5_TMR_Discrep OR 16#00000080; END_IF;
IF bTMR_FlowRunoff_LatchedFaultC THEN dwAlarmWord5_TMR_Discrep := dwAlarmWord5_TMR_Discrep OR 16#00000100; END_IF;
IF bTMR_Turbidity_LatchedFaultA THEN dwAlarmWord5_TMR_Discrep := dwAlarmWord5_TMR_Discrep OR 16#00000200; END_IF;
IF bTMR_Turbidity_LatchedFaultB THEN dwAlarmWord5_TMR_Discrep := dwAlarmWord5_TMR_Discrep OR 16#00000400; END_IF;
IF bTMR_Turbidity_LatchedFaultC THEN dwAlarmWord5_TMR_Discrep := dwAlarmWord5_TMR_Discrep OR 16#00000800; END_IF;
IF bTMR_RakePos_LatchedFaultA THEN dwAlarmWord5_TMR_Discrep := dwAlarmWord5_TMR_Discrep OR 16#00001000; END_IF;
IF bTMR_RakePos_LatchedFaultB THEN dwAlarmWord5_TMR_Discrep := dwAlarmWord5_TMR_Discrep OR 16#00002000; END_IF;
IF bTMR_RakePos_LatchedFaultC THEN dwAlarmWord5_TMR_Discrep := dwAlarmWord5_TMR_Discrep OR 16#00004000; END_IF;
IF bTMR_RakeSpeed_LatchedFaultA THEN dwAlarmWord5_TMR_Discrep := dwAlarmWord5_TMR_Discrep OR 16#00008000; END_IF;
IF bTMR_RakeSpeed_LatchedFaultB THEN dwAlarmWord5_TMR_Discrep := dwAlarmWord5_TMR_Discrep OR 16#00010000; END_IF;
IF bTMR_RakeSpeed_LatchedFaultC THEN dwAlarmWord5_TMR_Discrep := dwAlarmWord5_TMR_Discrep OR 16#00020000; END_IF;

dwAlarmWord6_SIF_Interlocks := 16#00000000;
IF bSIF_EStopFault THEN dwAlarmWord6_SIF_Interlocks := dwAlarmWord6_SIF_Interlocks OR 16#00000001; END_IF;
IF bSIF_ManwayFault THEN dwAlarmWord6_SIF_Interlocks := dwAlarmWord6_SIF_Interlocks OR 16#00000002; END_IF;
IF bSIF_ZeroSpeedFault THEN dwAlarmWord6_SIF_Interlocks := dwAlarmWord6_SIF_Interlocks OR 16#00000004; END_IF;
IF bSIF_AtmosphereFault THEN dwAlarmWord6_SIF_Interlocks := dwAlarmWord6_SIF_Interlocks OR 16#00000008; END_IF;
IF bSIF_EDM_Fault THEN dwAlarmWord6_SIF_Interlocks := dwAlarmWord6_SIF_Interlocks OR 16#00000010; END_IF;
IF bSIF_ScreenCollapseTrip THEN dwAlarmWord6_SIF_Interlocks := dwAlarmWord6_SIF_Interlocks OR 16#00000020; END_IF;

dwAlarmWord7_SpentGrain := 16#00000000;
IF bAct_Alm22_ExtractYield_L THEN dwAlarmWord7_SpentGrain := dwAlarmWord7_SpentGrain OR 16#00000001; END_IF;
IF bAct_Alm23_AugerCurrent_HH THEN dwAlarmWord7_SpentGrain := dwAlarmWord7_SpentGrain OR 16#00000002; END_IF;

dwAlarmWord8_Diagnostics := 16#00000000;
IF NOT bMPC_Converged THEN dwAlarmWord8_Diagnostics := dwAlarmWord8_Diagnostics OR 16#00000001; END_IF;
IF bAct_Alm24_TMR_SystemDegraded THEN dwAlarmWord8_Diagnostics := dwAlarmWord8_Diagnostics OR 16#00000002; END_IF;

(* Step 5: Rolling 50-Brew Circular Buffer Capture upon Batch Completion (PackML State 7) *)
IF (iPackMLState = 7) AND NOT bSPC_BatchSampleRecorded THEN
    CASE iSPC_WriteIdx OF
        1: rSPC_Buf_dP_1 := rVotedDiffPress_Mbar; rSPC_Buf_Temp_1 := rVotedSpargeTemp_DegC; rSPC_Buf_Turb_1 := rVotedTurbidity_EBC; rSPC_Buf_Yield_1 := rBatchExtractRecovery_Pct;
        2: rSPC_Buf_dP_2 := rVotedDiffPress_Mbar; rSPC_Buf_Temp_2 := rVotedSpargeTemp_DegC; rSPC_Buf_Turb_2 := rVotedTurbidity_EBC; rSPC_Buf_Yield_2 := rBatchExtractRecovery_Pct;
        3: rSPC_Buf_dP_3 := rVotedDiffPress_Mbar; rSPC_Buf_Temp_3 := rVotedSpargeTemp_DegC; rSPC_Buf_Turb_3 := rVotedTurbidity_EBC; rSPC_Buf_Yield_3 := rBatchExtractRecovery_Pct;
        4: rSPC_Buf_dP_4 := rVotedDiffPress_Mbar; rSPC_Buf_Temp_4 := rVotedSpargeTemp_DegC; rSPC_Buf_Turb_4 := rVotedTurbidity_EBC; rSPC_Buf_Yield_4 := rBatchExtractRecovery_Pct;
        5: rSPC_Buf_dP_5 := rVotedDiffPress_Mbar; rSPC_Buf_Temp_5 := rVotedSpargeTemp_DegC; rSPC_Buf_Turb_5 := rVotedTurbidity_EBC; rSPC_Buf_Yield_5 := rBatchExtractRecovery_Pct;
        6: rSPC_Buf_dP_6 := rVotedDiffPress_Mbar; rSPC_Buf_Temp_6 := rVotedSpargeTemp_DegC; rSPC_Buf_Turb_6 := rVotedTurbidity_EBC; rSPC_Buf_Yield_6 := rBatchExtractRecovery_Pct;
        7: rSPC_Buf_dP_7 := rVotedDiffPress_Mbar; rSPC_Buf_Temp_7 := rVotedSpargeTemp_DegC; rSPC_Buf_Turb_7 := rVotedTurbidity_EBC; rSPC_Buf_Yield_7 := rBatchExtractRecovery_Pct;
        8: rSPC_Buf_dP_8 := rVotedDiffPress_Mbar; rSPC_Buf_Temp_8 := rVotedSpargeTemp_DegC; rSPC_Buf_Turb_8 := rVotedTurbidity_EBC; rSPC_Buf_Yield_8 := rBatchExtractRecovery_Pct;
        9: rSPC_Buf_dP_9 := rVotedDiffPress_Mbar; rSPC_Buf_Temp_9 := rVotedSpargeTemp_DegC; rSPC_Buf_Turb_9 := rVotedTurbidity_EBC; rSPC_Buf_Yield_9 := rBatchExtractRecovery_Pct;
        10: rSPC_Buf_dP_10 := rVotedDiffPress_Mbar; rSPC_Buf_Temp_10 := rVotedSpargeTemp_DegC; rSPC_Buf_Turb_10 := rVotedTurbidity_EBC; rSPC_Buf_Yield_10 := rBatchExtractRecovery_Pct;
        11: rSPC_Buf_dP_11 := rVotedDiffPress_Mbar; rSPC_Buf_Temp_11 := rVotedSpargeTemp_DegC; rSPC_Buf_Turb_11 := rVotedTurbidity_EBC; rSPC_Buf_Yield_11 := rBatchExtractRecovery_Pct;
        12: rSPC_Buf_dP_12 := rVotedDiffPress_Mbar; rSPC_Buf_Temp_12 := rVotedSpargeTemp_DegC; rSPC_Buf_Turb_12 := rVotedTurbidity_EBC; rSPC_Buf_Yield_12 := rBatchExtractRecovery_Pct;
        13: rSPC_Buf_dP_13 := rVotedDiffPress_Mbar; rSPC_Buf_Temp_13 := rVotedSpargeTemp_DegC; rSPC_Buf_Turb_13 := rVotedTurbidity_EBC; rSPC_Buf_Yield_13 := rBatchExtractRecovery_Pct;
        14: rSPC_Buf_dP_14 := rVotedDiffPress_Mbar; rSPC_Buf_Temp_14 := rVotedSpargeTemp_DegC; rSPC_Buf_Turb_14 := rVotedTurbidity_EBC; rSPC_Buf_Yield_14 := rBatchExtractRecovery_Pct;
        15: rSPC_Buf_dP_15 := rVotedDiffPress_Mbar; rSPC_Buf_Temp_15 := rVotedSpargeTemp_DegC; rSPC_Buf_Turb_15 := rVotedTurbidity_EBC; rSPC_Buf_Yield_15 := rBatchExtractRecovery_Pct;
        16: rSPC_Buf_dP_16 := rVotedDiffPress_Mbar; rSPC_Buf_Temp_16 := rVotedSpargeTemp_DegC; rSPC_Buf_Turb_16 := rVotedTurbidity_EBC; rSPC_Buf_Yield_16 := rBatchExtractRecovery_Pct;
        17: rSPC_Buf_dP_17 := rVotedDiffPress_Mbar; rSPC_Buf_Temp_17 := rVotedSpargeTemp_DegC; rSPC_Buf_Turb_17 := rVotedTurbidity_EBC; rSPC_Buf_Yield_17 := rBatchExtractRecovery_Pct;
        18: rSPC_Buf_dP_18 := rVotedDiffPress_Mbar; rSPC_Buf_Temp_18 := rVotedSpargeTemp_DegC; rSPC_Buf_Turb_18 := rVotedTurbidity_EBC; rSPC_Buf_Yield_18 := rBatchExtractRecovery_Pct;
        19: rSPC_Buf_dP_19 := rVotedDiffPress_Mbar; rSPC_Buf_Temp_19 := rVotedSpargeTemp_DegC; rSPC_Buf_Turb_19 := rVotedTurbidity_EBC; rSPC_Buf_Yield_19 := rBatchExtractRecovery_Pct;
        20: rSPC_Buf_dP_20 := rVotedDiffPress_Mbar; rSPC_Buf_Temp_20 := rVotedSpargeTemp_DegC; rSPC_Buf_Turb_20 := rVotedTurbidity_EBC; rSPC_Buf_Yield_20 := rBatchExtractRecovery_Pct;
        21: rSPC_Buf_dP_21 := rVotedDiffPress_Mbar; rSPC_Buf_Temp_21 := rVotedSpargeTemp_DegC; rSPC_Buf_Turb_21 := rVotedTurbidity_EBC; rSPC_Buf_Yield_21 := rBatchExtractRecovery_Pct;
        22: rSPC_Buf_dP_22 := rVotedDiffPress_Mbar; rSPC_Buf_Temp_22 := rVotedSpargeTemp_DegC; rSPC_Buf_Turb_22 := rVotedTurbidity_EBC; rSPC_Buf_Yield_22 := rBatchExtractRecovery_Pct;
        23: rSPC_Buf_dP_23 := rVotedDiffPress_Mbar; rSPC_Buf_Temp_23 := rVotedSpargeTemp_DegC; rSPC_Buf_Turb_23 := rVotedTurbidity_EBC; rSPC_Buf_Yield_23 := rBatchExtractRecovery_Pct;
        24: rSPC_Buf_dP_24 := rVotedDiffPress_Mbar; rSPC_Buf_Temp_24 := rVotedSpargeTemp_DegC; rSPC_Buf_Turb_24 := rVotedTurbidity_EBC; rSPC_Buf_Yield_24 := rBatchExtractRecovery_Pct;
        25: rSPC_Buf_dP_25 := rVotedDiffPress_Mbar; rSPC_Buf_Temp_25 := rVotedSpargeTemp_DegC; rSPC_Buf_Turb_25 := rVotedTurbidity_EBC; rSPC_Buf_Yield_25 := rBatchExtractRecovery_Pct;
        26: rSPC_Buf_dP_26 := rVotedDiffPress_Mbar; rSPC_Buf_Temp_26 := rVotedSpargeTemp_DegC; rSPC_Buf_Turb_26 := rVotedTurbidity_EBC; rSPC_Buf_Yield_26 := rBatchExtractRecovery_Pct;
        27: rSPC_Buf_dP_27 := rVotedDiffPress_Mbar; rSPC_Buf_Temp_27 := rVotedSpargeTemp_DegC; rSPC_Buf_Turb_27 := rVotedTurbidity_EBC; rSPC_Buf_Yield_27 := rBatchExtractRecovery_Pct;
        28: rSPC_Buf_dP_28 := rVotedDiffPress_Mbar; rSPC_Buf_Temp_28 := rVotedSpargeTemp_DegC; rSPC_Buf_Turb_28 := rVotedTurbidity_EBC; rSPC_Buf_Yield_28 := rBatchExtractRecovery_Pct;
        29: rSPC_Buf_dP_29 := rVotedDiffPress_Mbar; rSPC_Buf_Temp_29 := rVotedSpargeTemp_DegC; rSPC_Buf_Turb_29 := rVotedTurbidity_EBC; rSPC_Buf_Yield_29 := rBatchExtractRecovery_Pct;
        30: rSPC_Buf_dP_30 := rVotedDiffPress_Mbar; rSPC_Buf_Temp_30 := rVotedSpargeTemp_DegC; rSPC_Buf_Turb_30 := rVotedTurbidity_EBC; rSPC_Buf_Yield_30 := rBatchExtractRecovery_Pct;
        31: rSPC_Buf_dP_31 := rVotedDiffPress_Mbar; rSPC_Buf_Temp_31 := rVotedSpargeTemp_DegC; rSPC_Buf_Turb_31 := rVotedTurbidity_EBC; rSPC_Buf_Yield_31 := rBatchExtractRecovery_Pct;
        32: rSPC_Buf_dP_32 := rVotedDiffPress_Mbar; rSPC_Buf_Temp_32 := rVotedSpargeTemp_DegC; rSPC_Buf_Turb_32 := rVotedTurbidity_EBC; rSPC_Buf_Yield_32 := rBatchExtractRecovery_Pct;
        33: rSPC_Buf_dP_33 := rVotedDiffPress_Mbar; rSPC_Buf_Temp_33 := rVotedSpargeTemp_DegC; rSPC_Buf_Turb_33 := rVotedTurbidity_EBC; rSPC_Buf_Yield_33 := rBatchExtractRecovery_Pct;
        34: rSPC_Buf_dP_34 := rVotedDiffPress_Mbar; rSPC_Buf_Temp_34 := rVotedSpargeTemp_DegC; rSPC_Buf_Turb_34 := rVotedTurbidity_EBC; rSPC_Buf_Yield_34 := rBatchExtractRecovery_Pct;
        35: rSPC_Buf_dP_35 := rVotedDiffPress_Mbar; rSPC_Buf_Temp_35 := rVotedSpargeTemp_DegC; rSPC_Buf_Turb_35 := rVotedTurbidity_EBC; rSPC_Buf_Yield_35 := rBatchExtractRecovery_Pct;
        36: rSPC_Buf_dP_36 := rVotedDiffPress_Mbar; rSPC_Buf_Temp_36 := rVotedSpargeTemp_DegC; rSPC_Buf_Turb_36 := rVotedTurbidity_EBC; rSPC_Buf_Yield_36 := rBatchExtractRecovery_Pct;
        37: rSPC_Buf_dP_37 := rVotedDiffPress_Mbar; rSPC_Buf_Temp_37 := rVotedSpargeTemp_DegC; rSPC_Buf_Turb_37 := rVotedTurbidity_EBC; rSPC_Buf_Yield_37 := rBatchExtractRecovery_Pct;
        38: rSPC_Buf_dP_38 := rVotedDiffPress_Mbar; rSPC_Buf_Temp_38 := rVotedSpargeTemp_DegC; rSPC_Buf_Turb_38 := rVotedTurbidity_EBC; rSPC_Buf_Yield_38 := rBatchExtractRecovery_Pct;
        39: rSPC_Buf_dP_39 := rVotedDiffPress_Mbar; rSPC_Buf_Temp_39 := rVotedSpargeTemp_DegC; rSPC_Buf_Turb_39 := rVotedTurbidity_EBC; rSPC_Buf_Yield_39 := rBatchExtractRecovery_Pct;
        40: rSPC_Buf_dP_40 := rVotedDiffPress_Mbar; rSPC_Buf_Temp_40 := rVotedSpargeTemp_DegC; rSPC_Buf_Turb_40 := rVotedTurbidity_EBC; rSPC_Buf_Yield_40 := rBatchExtractRecovery_Pct;
        41: rSPC_Buf_dP_41 := rVotedDiffPress_Mbar; rSPC_Buf_Temp_41 := rVotedSpargeTemp_DegC; rSPC_Buf_Turb_41 := rVotedTurbidity_EBC; rSPC_Buf_Yield_41 := rBatchExtractRecovery_Pct;
        42: rSPC_Buf_dP_42 := rVotedDiffPress_Mbar; rSPC_Buf_Temp_42 := rVotedSpargeTemp_DegC; rSPC_Buf_Turb_42 := rVotedTurbidity_EBC; rSPC_Buf_Yield_42 := rBatchExtractRecovery_Pct;
        43: rSPC_Buf_dP_43 := rVotedDiffPress_Mbar; rSPC_Buf_Temp_43 := rVotedSpargeTemp_DegC; rSPC_Buf_Turb_43 := rVotedTurbidity_EBC; rSPC_Buf_Yield_43 := rBatchExtractRecovery_Pct;
        44: rSPC_Buf_dP_44 := rVotedDiffPress_Mbar; rSPC_Buf_Temp_44 := rVotedSpargeTemp_DegC; rSPC_Buf_Turb_44 := rVotedTurbidity_EBC; rSPC_Buf_Yield_44 := rBatchExtractRecovery_Pct;
        45: rSPC_Buf_dP_45 := rVotedDiffPress_Mbar; rSPC_Buf_Temp_45 := rVotedSpargeTemp_DegC; rSPC_Buf_Turb_45 := rVotedTurbidity_EBC; rSPC_Buf_Yield_45 := rBatchExtractRecovery_Pct;
        46: rSPC_Buf_dP_46 := rVotedDiffPress_Mbar; rSPC_Buf_Temp_46 := rVotedSpargeTemp_DegC; rSPC_Buf_Turb_46 := rVotedTurbidity_EBC; rSPC_Buf_Yield_46 := rBatchExtractRecovery_Pct;
        47: rSPC_Buf_dP_47 := rVotedDiffPress_Mbar; rSPC_Buf_Temp_47 := rVotedSpargeTemp_DegC; rSPC_Buf_Turb_47 := rVotedTurbidity_EBC; rSPC_Buf_Yield_47 := rBatchExtractRecovery_Pct;
        48: rSPC_Buf_dP_48 := rVotedDiffPress_Mbar; rSPC_Buf_Temp_48 := rVotedSpargeTemp_DegC; rSPC_Buf_Turb_48 := rVotedTurbidity_EBC; rSPC_Buf_Yield_48 := rBatchExtractRecovery_Pct;
        49: rSPC_Buf_dP_49 := rVotedDiffPress_Mbar; rSPC_Buf_Temp_49 := rVotedSpargeTemp_DegC; rSPC_Buf_Turb_49 := rVotedTurbidity_EBC; rSPC_Buf_Yield_49 := rBatchExtractRecovery_Pct;
        50: rSPC_Buf_dP_50 := rVotedDiffPress_Mbar; rSPC_Buf_Temp_50 := rVotedSpargeTemp_DegC; rSPC_Buf_Turb_50 := rVotedTurbidity_EBC; rSPC_Buf_Yield_50 := rBatchExtractRecovery_Pct;
    END_CASE;
    IF (iSPC_WriteIdx >= 50) THEN
        iSPC_WriteIdx := 1;
    ELSE
        iSPC_WriteIdx := iSPC_WriteIdx + 1;
    END_IF;
    IF (iSPC_SampleCount < 50) THEN
        iSPC_SampleCount := iSPC_SampleCount + 1;
    END_IF;
    bSPC_BatchSampleRecorded := TRUE;
END_IF;

(* Step 6: Unrolled 50-Brew SPC Arithmetic Mean, Sample StdDev & Cpk Capability Calculation *)
rSPC_Mean_dP := (rSPC_Buf_dP_1 + rSPC_Buf_dP_2 + rSPC_Buf_dP_3 + rSPC_Buf_dP_4 + rSPC_Buf_dP_5 + rSPC_Buf_dP_6 + rSPC_Buf_dP_7 + rSPC_Buf_dP_8 + rSPC_Buf_dP_9 + rSPC_Buf_dP_10 + rSPC_Buf_dP_11 + rSPC_Buf_dP_12 + rSPC_Buf_dP_13 + rSPC_Buf_dP_14 + rSPC_Buf_dP_15 + rSPC_Buf_dP_16 + rSPC_Buf_dP_17 + rSPC_Buf_dP_18 + rSPC_Buf_dP_19 + rSPC_Buf_dP_20 + rSPC_Buf_dP_21 + rSPC_Buf_dP_22 + rSPC_Buf_dP_23 + rSPC_Buf_dP_24 + rSPC_Buf_dP_25 + rSPC_Buf_dP_26 + rSPC_Buf_dP_27 + rSPC_Buf_dP_28 + rSPC_Buf_dP_29 + rSPC_Buf_dP_30 + rSPC_Buf_dP_31 + rSPC_Buf_dP_32 + rSPC_Buf_dP_33 + rSPC_Buf_dP_34 + rSPC_Buf_dP_35 + rSPC_Buf_dP_36 + rSPC_Buf_dP_37 + rSPC_Buf_dP_38 + rSPC_Buf_dP_39 + rSPC_Buf_dP_40 + rSPC_Buf_dP_41 + rSPC_Buf_dP_42 + rSPC_Buf_dP_43 + rSPC_Buf_dP_44 + rSPC_Buf_dP_45 + rSPC_Buf_dP_46 + rSPC_Buf_dP_47 + rSPC_Buf_dP_48 + rSPC_Buf_dP_49 + rSPC_Buf_dP_50) / 50.0;
rSPC_Std_dP := SQRT(MAX(0.0001, (((rSPC_Buf_dP_1 - rSPC_Mean_dP) * (rSPC_Buf_dP_1 - rSPC_Mean_dP)) + ((rSPC_Buf_dP_2 - rSPC_Mean_dP) * (rSPC_Buf_dP_2 - rSPC_Mean_dP)) + ((rSPC_Buf_dP_3 - rSPC_Mean_dP) * (rSPC_Buf_dP_3 - rSPC_Mean_dP)) + ((rSPC_Buf_dP_4 - rSPC_Mean_dP) * (rSPC_Buf_dP_4 - rSPC_Mean_dP)) + ((rSPC_Buf_dP_5 - rSPC_Mean_dP) * (rSPC_Buf_dP_5 - rSPC_Mean_dP)) + ((rSPC_Buf_dP_6 - rSPC_Mean_dP) * (rSPC_Buf_dP_6 - rSPC_Mean_dP)) + ((rSPC_Buf_dP_7 - rSPC_Mean_dP) * (rSPC_Buf_dP_7 - rSPC_Mean_dP)) + ((rSPC_Buf_dP_8 - rSPC_Mean_dP) * (rSPC_Buf_dP_8 - rSPC_Mean_dP)) + ((rSPC_Buf_dP_9 - rSPC_Mean_dP) * (rSPC_Buf_dP_9 - rSPC_Mean_dP)) + ((rSPC_Buf_dP_10 - rSPC_Mean_dP) * (rSPC_Buf_dP_10 - rSPC_Mean_dP)) + ((rSPC_Buf_dP_11 - rSPC_Mean_dP) * (rSPC_Buf_dP_11 - rSPC_Mean_dP)) + ((rSPC_Buf_dP_12 - rSPC_Mean_dP) * (rSPC_Buf_dP_12 - rSPC_Mean_dP)) + ((rSPC_Buf_dP_13 - rSPC_Mean_dP) * (rSPC_Buf_dP_13 - rSPC_Mean_dP)) + ((rSPC_Buf_dP_14 - rSPC_Mean_dP) * (rSPC_Buf_dP_14 - rSPC_Mean_dP)) + ((rSPC_Buf_dP_15 - rSPC_Mean_dP) * (rSPC_Buf_dP_15 - rSPC_Mean_dP)) + ((rSPC_Buf_dP_16 - rSPC_Mean_dP) * (rSPC_Buf_dP_16 - rSPC_Mean_dP)) + ((rSPC_Buf_dP_17 - rSPC_Mean_dP) * (rSPC_Buf_dP_17 - rSPC_Mean_dP)) + ((rSPC_Buf_dP_18 - rSPC_Mean_dP) * (rSPC_Buf_dP_18 - rSPC_Mean_dP)) + ((rSPC_Buf_dP_19 - rSPC_Mean_dP) * (rSPC_Buf_dP_19 - rSPC_Mean_dP)) + ((rSPC_Buf_dP_20 - rSPC_Mean_dP) * (rSPC_Buf_dP_20 - rSPC_Mean_dP)) + ((rSPC_Buf_dP_21 - rSPC_Mean_dP) * (rSPC_Buf_dP_21 - rSPC_Mean_dP)) + ((rSPC_Buf_dP_22 - rSPC_Mean_dP) * (rSPC_Buf_dP_22 - rSPC_Mean_dP)) + ((rSPC_Buf_dP_23 - rSPC_Mean_dP) * (rSPC_Buf_dP_23 - rSPC_Mean_dP)) + ((rSPC_Buf_dP_24 - rSPC_Mean_dP) * (rSPC_Buf_dP_24 - rSPC_Mean_dP)) + ((rSPC_Buf_dP_25 - rSPC_Mean_dP) * (rSPC_Buf_dP_25 - rSPC_Mean_dP)) + ((rSPC_Buf_dP_26 - rSPC_Mean_dP) * (rSPC_Buf_dP_26 - rSPC_Mean_dP)) + ((rSPC_Buf_dP_27 - rSPC_Mean_dP) * (rSPC_Buf_dP_27 - rSPC_Mean_dP)) + ((rSPC_Buf_dP_28 - rSPC_Mean_dP) * (rSPC_Buf_dP_28 - rSPC_Mean_dP)) + ((rSPC_Buf_dP_29 - rSPC_Mean_dP) * (rSPC_Buf_dP_29 - rSPC_Mean_dP)) + ((rSPC_Buf_dP_30 - rSPC_Mean_dP) * (rSPC_Buf_dP_30 - rSPC_Mean_dP)) + ((rSPC_Buf_dP_31 - rSPC_Mean_dP) * (rSPC_Buf_dP_31 - rSPC_Mean_dP)) + ((rSPC_Buf_dP_32 - rSPC_Mean_dP) * (rSPC_Buf_dP_32 - rSPC_Mean_dP)) + ((rSPC_Buf_dP_33 - rSPC_Mean_dP) * (rSPC_Buf_dP_33 - rSPC_Mean_dP)) + ((rSPC_Buf_dP_34 - rSPC_Mean_dP) * (rSPC_Buf_dP_34 - rSPC_Mean_dP)) + ((rSPC_Buf_dP_35 - rSPC_Mean_dP) * (rSPC_Buf_dP_35 - rSPC_Mean_dP)) + ((rSPC_Buf_dP_36 - rSPC_Mean_dP) * (rSPC_Buf_dP_36 - rSPC_Mean_dP)) + ((rSPC_Buf_dP_37 - rSPC_Mean_dP) * (rSPC_Buf_dP_37 - rSPC_Mean_dP)) + ((rSPC_Buf_dP_38 - rSPC_Mean_dP) * (rSPC_Buf_dP_38 - rSPC_Mean_dP)) + ((rSPC_Buf_dP_39 - rSPC_Mean_dP) * (rSPC_Buf_dP_39 - rSPC_Mean_dP)) + ((rSPC_Buf_dP_40 - rSPC_Mean_dP) * (rSPC_Buf_dP_40 - rSPC_Mean_dP)) + ((rSPC_Buf_dP_41 - rSPC_Mean_dP) * (rSPC_Buf_dP_41 - rSPC_Mean_dP)) + ((rSPC_Buf_dP_42 - rSPC_Mean_dP) * (rSPC_Buf_dP_42 - rSPC_Mean_dP)) + ((rSPC_Buf_dP_43 - rSPC_Mean_dP) * (rSPC_Buf_dP_43 - rSPC_Mean_dP)) + ((rSPC_Buf_dP_44 - rSPC_Mean_dP) * (rSPC_Buf_dP_44 - rSPC_Mean_dP)) + ((rSPC_Buf_dP_45 - rSPC_Mean_dP) * (rSPC_Buf_dP_45 - rSPC_Mean_dP)) + ((rSPC_Buf_dP_46 - rSPC_Mean_dP) * (rSPC_Buf_dP_46 - rSPC_Mean_dP)) + ((rSPC_Buf_dP_47 - rSPC_Mean_dP) * (rSPC_Buf_dP_47 - rSPC_Mean_dP)) + ((rSPC_Buf_dP_48 - rSPC_Mean_dP) * (rSPC_Buf_dP_48 - rSPC_Mean_dP)) + ((rSPC_Buf_dP_49 - rSPC_Mean_dP) * (rSPC_Buf_dP_49 - rSPC_Mean_dP)) + ((rSPC_Buf_dP_50 - rSPC_Mean_dP) * (rSPC_Buf_dP_50 - rSPC_Mean_dP))) / 49.0));
rSPC_Cpk_DiffPress := MIN((135.0 - rSPC_Mean_dP) / (3.0 * rSPC_Std_dP), (rSPC_Mean_dP - 25.0) / (3.0 * rSPC_Std_dP));

rSPC_Mean_Temp := (rSPC_Buf_Temp_1 + rSPC_Buf_Temp_2 + rSPC_Buf_Temp_3 + rSPC_Buf_Temp_4 + rSPC_Buf_Temp_5 + rSPC_Buf_Temp_6 + rSPC_Buf_Temp_7 + rSPC_Buf_Temp_8 + rSPC_Buf_Temp_9 + rSPC_Buf_Temp_10 + rSPC_Buf_Temp_11 + rSPC_Buf_Temp_12 + rSPC_Buf_Temp_13 + rSPC_Buf_Temp_14 + rSPC_Buf_Temp_15 + rSPC_Buf_Temp_16 + rSPC_Buf_Temp_17 + rSPC_Buf_Temp_18 + rSPC_Buf_Temp_19 + rSPC_Buf_Temp_20 + rSPC_Buf_Temp_21 + rSPC_Buf_Temp_22 + rSPC_Buf_Temp_23 + rSPC_Buf_Temp_24 + rSPC_Buf_Temp_25 + rSPC_Buf_Temp_26 + rSPC_Buf_Temp_27 + rSPC_Buf_Temp_28 + rSPC_Buf_Temp_29 + rSPC_Buf_Temp_30 + rSPC_Buf_Temp_31 + rSPC_Buf_Temp_32 + rSPC_Buf_Temp_33 + rSPC_Buf_Temp_34 + rSPC_Buf_Temp_35 + rSPC_Buf_Temp_36 + rSPC_Buf_Temp_37 + rSPC_Buf_Temp_38 + rSPC_Buf_Temp_39 + rSPC_Buf_Temp_40 + rSPC_Buf_Temp_41 + rSPC_Buf_Temp_42 + rSPC_Buf_Temp_43 + rSPC_Buf_Temp_44 + rSPC_Buf_Temp_45 + rSPC_Buf_Temp_46 + rSPC_Buf_Temp_47 + rSPC_Buf_Temp_48 + rSPC_Buf_Temp_49 + rSPC_Buf_Temp_50) / 50.0;
rSPC_Std_Temp := SQRT(MAX(0.0001, (((rSPC_Buf_Temp_1 - rSPC_Mean_Temp) * (rSPC_Buf_Temp_1 - rSPC_Mean_Temp)) + ((rSPC_Buf_Temp_2 - rSPC_Mean_Temp) * (rSPC_Buf_Temp_2 - rSPC_Mean_Temp)) + ((rSPC_Buf_Temp_3 - rSPC_Mean_Temp) * (rSPC_Buf_Temp_3 - rSPC_Mean_Temp)) + ((rSPC_Buf_Temp_4 - rSPC_Mean_Temp) * (rSPC_Buf_Temp_4 - rSPC_Mean_Temp)) + ((rSPC_Buf_Temp_5 - rSPC_Mean_Temp) * (rSPC_Buf_Temp_5 - rSPC_Mean_Temp)) + ((rSPC_Buf_Temp_6 - rSPC_Mean_Temp) * (rSPC_Buf_Temp_6 - rSPC_Mean_Temp)) + ((rSPC_Buf_Temp_7 - rSPC_Mean_Temp) * (rSPC_Buf_Temp_7 - rSPC_Mean_Temp)) + ((rSPC_Buf_Temp_8 - rSPC_Mean_Temp) * (rSPC_Buf_Temp_8 - rSPC_Mean_Temp)) + ((rSPC_Buf_Temp_9 - rSPC_Mean_Temp) * (rSPC_Buf_Temp_9 - rSPC_Mean_Temp)) + ((rSPC_Buf_Temp_10 - rSPC_Mean_Temp) * (rSPC_Buf_Temp_10 - rSPC_Mean_Temp)) + ((rSPC_Buf_Temp_11 - rSPC_Mean_Temp) * (rSPC_Buf_Temp_11 - rSPC_Mean_Temp)) + ((rSPC_Buf_Temp_12 - rSPC_Mean_Temp) * (rSPC_Buf_Temp_12 - rSPC_Mean_Temp)) + ((rSPC_Buf_Temp_13 - rSPC_Mean_Temp) * (rSPC_Buf_Temp_13 - rSPC_Mean_Temp)) + ((rSPC_Buf_Temp_14 - rSPC_Mean_Temp) * (rSPC_Buf_Temp_14 - rSPC_Mean_Temp)) + ((rSPC_Buf_Temp_15 - rSPC_Mean_Temp) * (rSPC_Buf_Temp_15 - rSPC_Mean_Temp)) + ((rSPC_Buf_Temp_16 - rSPC_Mean_Temp) * (rSPC_Buf_Temp_16 - rSPC_Mean_Temp)) + ((rSPC_Buf_Temp_17 - rSPC_Mean_Temp) * (rSPC_Buf_Temp_17 - rSPC_Mean_Temp)) + ((rSPC_Buf_Temp_18 - rSPC_Mean_Temp) * (rSPC_Buf_Temp_18 - rSPC_Mean_Temp)) + ((rSPC_Buf_Temp_19 - rSPC_Mean_Temp) * (rSPC_Buf_Temp_19 - rSPC_Mean_Temp)) + ((rSPC_Buf_Temp_20 - rSPC_Mean_Temp) * (rSPC_Buf_Temp_20 - rSPC_Mean_Temp)) + ((rSPC_Buf_Temp_21 - rSPC_Mean_Temp) * (rSPC_Buf_Temp_21 - rSPC_Mean_Temp)) + ((rSPC_Buf_Temp_22 - rSPC_Mean_Temp) * (rSPC_Buf_Temp_22 - rSPC_Mean_Temp)) + ((rSPC_Buf_Temp_23 - rSPC_Mean_Temp) * (rSPC_Buf_Temp_23 - rSPC_Mean_Temp)) + ((rSPC_Buf_Temp_24 - rSPC_Mean_Temp) * (rSPC_Buf_Temp_24 - rSPC_Mean_Temp)) + ((rSPC_Buf_Temp_25 - rSPC_Mean_Temp) * (rSPC_Buf_Temp_25 - rSPC_Mean_Temp)) + ((rSPC_Buf_Temp_26 - rSPC_Mean_Temp) * (rSPC_Buf_Temp_26 - rSPC_Mean_Temp)) + ((rSPC_Buf_Temp_27 - rSPC_Mean_Temp) * (rSPC_Buf_Temp_27 - rSPC_Mean_Temp)) + ((rSPC_Buf_Temp_28 - rSPC_Mean_Temp) * (rSPC_Buf_Temp_28 - rSPC_Mean_Temp)) + ((rSPC_Buf_Temp_29 - rSPC_Mean_Temp) * (rSPC_Buf_Temp_29 - rSPC_Mean_Temp)) + ((rSPC_Buf_Temp_30 - rSPC_Mean_Temp) * (rSPC_Buf_Temp_30 - rSPC_Mean_Temp)) + ((rSPC_Buf_Temp_31 - rSPC_Mean_Temp) * (rSPC_Buf_Temp_31 - rSPC_Mean_Temp)) + ((rSPC_Buf_Temp_32 - rSPC_Mean_Temp) * (rSPC_Buf_Temp_32 - rSPC_Mean_Temp)) + ((rSPC_Buf_Temp_33 - rSPC_Mean_Temp) * (rSPC_Buf_Temp_33 - rSPC_Mean_Temp)) + ((rSPC_Buf_Temp_34 - rSPC_Mean_Temp) * (rSPC_Buf_Temp_34 - rSPC_Mean_Temp)) + ((rSPC_Buf_Temp_35 - rSPC_Mean_Temp) * (rSPC_Buf_Temp_35 - rSPC_Mean_Temp)) + ((rSPC_Buf_Temp_36 - rSPC_Mean_Temp) * (rSPC_Buf_Temp_36 - rSPC_Mean_Temp)) + ((rSPC_Buf_Temp_37 - rSPC_Mean_Temp) * (rSPC_Buf_Temp_37 - rSPC_Mean_Temp)) + ((rSPC_Buf_Temp_38 - rSPC_Mean_Temp) * (rSPC_Buf_Temp_38 - rSPC_Mean_Temp)) + ((rSPC_Buf_Temp_39 - rSPC_Mean_Temp) * (rSPC_Buf_Temp_39 - rSPC_Mean_Temp)) + ((rSPC_Buf_Temp_40 - rSPC_Mean_Temp) * (rSPC_Buf_Temp_40 - rSPC_Mean_Temp)) + ((rSPC_Buf_Temp_41 - rSPC_Mean_Temp) * (rSPC_Buf_Temp_41 - rSPC_Mean_Temp)) + ((rSPC_Buf_Temp_42 - rSPC_Mean_Temp) * (rSPC_Buf_Temp_42 - rSPC_Mean_Temp)) + ((rSPC_Buf_Temp_43 - rSPC_Mean_Temp) * (rSPC_Buf_Temp_43 - rSPC_Mean_Temp)) + ((rSPC_Buf_Temp_44 - rSPC_Mean_Temp) * (rSPC_Buf_Temp_44 - rSPC_Mean_Temp)) + ((rSPC_Buf_Temp_45 - rSPC_Mean_Temp) * (rSPC_Buf_Temp_45 - rSPC_Mean_Temp)) + ((rSPC_Buf_Temp_46 - rSPC_Mean_Temp) * (rSPC_Buf_Temp_46 - rSPC_Mean_Temp)) + ((rSPC_Buf_Temp_47 - rSPC_Mean_Temp) * (rSPC_Buf_Temp_47 - rSPC_Mean_Temp)) + ((rSPC_Buf_Temp_48 - rSPC_Mean_Temp) * (rSPC_Buf_Temp_48 - rSPC_Mean_Temp)) + ((rSPC_Buf_Temp_49 - rSPC_Mean_Temp) * (rSPC_Buf_Temp_49 - rSPC_Mean_Temp)) + ((rSPC_Buf_Temp_50 - rSPC_Mean_Temp) * (rSPC_Buf_Temp_50 - rSPC_Mean_Temp))) / 49.0));
rSPC_Cpk_SpargeTemp := MIN((79.0 - rSPC_Mean_Temp) / (3.0 * rSPC_Std_Temp), (rSPC_Mean_Temp - 77.0) / (3.0 * rSPC_Std_Temp));

rSPC_Mean_Turb := (rSPC_Buf_Turb_1 + rSPC_Buf_Turb_2 + rSPC_Buf_Turb_3 + rSPC_Buf_Turb_4 + rSPC_Buf_Turb_5 + rSPC_Buf_Turb_6 + rSPC_Buf_Turb_7 + rSPC_Buf_Turb_8 + rSPC_Buf_Turb_9 + rSPC_Buf_Turb_10 + rSPC_Buf_Turb_11 + rSPC_Buf_Turb_12 + rSPC_Buf_Turb_13 + rSPC_Buf_Turb_14 + rSPC_Buf_Turb_15 + rSPC_Buf_Turb_16 + rSPC_Buf_Turb_17 + rSPC_Buf_Turb_18 + rSPC_Buf_Turb_19 + rSPC_Buf_Turb_20 + rSPC_Buf_Turb_21 + rSPC_Buf_Turb_22 + rSPC_Buf_Turb_23 + rSPC_Buf_Turb_24 + rSPC_Buf_Turb_25 + rSPC_Buf_Turb_26 + rSPC_Buf_Turb_27 + rSPC_Buf_Turb_28 + rSPC_Buf_Turb_29 + rSPC_Buf_Turb_30 + rSPC_Buf_Turb_31 + rSPC_Buf_Turb_32 + rSPC_Buf_Turb_33 + rSPC_Buf_Turb_34 + rSPC_Buf_Turb_35 + rSPC_Buf_Turb_36 + rSPC_Buf_Turb_37 + rSPC_Buf_Turb_38 + rSPC_Buf_Turb_39 + rSPC_Buf_Turb_40 + rSPC_Buf_Turb_41 + rSPC_Buf_Turb_42 + rSPC_Buf_Turb_43 + rSPC_Buf_Turb_44 + rSPC_Buf_Turb_45 + rSPC_Buf_Turb_46 + rSPC_Buf_Turb_47 + rSPC_Buf_Turb_48 + rSPC_Buf_Turb_49 + rSPC_Buf_Turb_50) / 50.0;
rSPC_Std_Turb := SQRT(MAX(0.0001, (((rSPC_Buf_Turb_1 - rSPC_Mean_Turb) * (rSPC_Buf_Turb_1 - rSPC_Mean_Turb)) + ((rSPC_Buf_Turb_2 - rSPC_Mean_Turb) * (rSPC_Buf_Turb_2 - rSPC_Mean_Turb)) + ((rSPC_Buf_Turb_3 - rSPC_Mean_Turb) * (rSPC_Buf_Turb_3 - rSPC_Mean_Turb)) + ((rSPC_Buf_Turb_4 - rSPC_Mean_Turb) * (rSPC_Buf_Turb_4 - rSPC_Mean_Turb)) + ((rSPC_Buf_Turb_5 - rSPC_Mean_Turb) * (rSPC_Buf_Turb_5 - rSPC_Mean_Turb)) + ((rSPC_Buf_Turb_6 - rSPC_Mean_Turb) * (rSPC_Buf_Turb_6 - rSPC_Mean_Turb)) + ((rSPC_Buf_Turb_7 - rSPC_Mean_Turb) * (rSPC_Buf_Turb_7 - rSPC_Mean_Turb)) + ((rSPC_Buf_Turb_8 - rSPC_Mean_Turb) * (rSPC_Buf_Turb_8 - rSPC_Mean_Turb)) + ((rSPC_Buf_Turb_9 - rSPC_Mean_Turb) * (rSPC_Buf_Turb_9 - rSPC_Mean_Turb)) + ((rSPC_Buf_Turb_10 - rSPC_Mean_Turb) * (rSPC_Buf_Turb_10 - rSPC_Mean_Turb)) + ((rSPC_Buf_Turb_11 - rSPC_Mean_Turb) * (rSPC_Buf_Turb_11 - rSPC_Mean_Turb)) + ((rSPC_Buf_Turb_12 - rSPC_Mean_Turb) * (rSPC_Buf_Turb_12 - rSPC_Mean_Turb)) + ((rSPC_Buf_Turb_13 - rSPC_Mean_Turb) * (rSPC_Buf_Turb_13 - rSPC_Mean_Turb)) + ((rSPC_Buf_Turb_14 - rSPC_Mean_Turb) * (rSPC_Buf_Turb_14 - rSPC_Mean_Turb)) + ((rSPC_Buf_Turb_15 - rSPC_Mean_Turb) * (rSPC_Buf_Turb_15 - rSPC_Mean_Turb)) + ((rSPC_Buf_Turb_16 - rSPC_Mean_Turb) * (rSPC_Buf_Turb_16 - rSPC_Mean_Turb)) + ((rSPC_Buf_Turb_17 - rSPC_Mean_Turb) * (rSPC_Buf_Turb_17 - rSPC_Mean_Turb)) + ((rSPC_Buf_Turb_18 - rSPC_Mean_Turb) * (rSPC_Buf_Turb_18 - rSPC_Mean_Turb)) + ((rSPC_Buf_Turb_19 - rSPC_Mean_Turb) * (rSPC_Buf_Turb_19 - rSPC_Mean_Turb)) + ((rSPC_Buf_Turb_20 - rSPC_Mean_Turb) * (rSPC_Buf_Turb_20 - rSPC_Mean_Turb)) + ((rSPC_Buf_Turb_21 - rSPC_Mean_Turb) * (rSPC_Buf_Turb_21 - rSPC_Mean_Turb)) + ((rSPC_Buf_Turb_22 - rSPC_Mean_Turb) * (rSPC_Buf_Turb_22 - rSPC_Mean_Turb)) + ((rSPC_Buf_Turb_23 - rSPC_Mean_Turb) * (rSPC_Buf_Turb_23 - rSPC_Mean_Turb)) + ((rSPC_Buf_Turb_24 - rSPC_Mean_Turb) * (rSPC_Buf_Turb_24 - rSPC_Mean_Turb)) + ((rSPC_Buf_Turb_25 - rSPC_Mean_Turb) * (rSPC_Buf_Turb_25 - rSPC_Mean_Turb)) + ((rSPC_Buf_Turb_26 - rSPC_Mean_Turb) * (rSPC_Buf_Turb_26 - rSPC_Mean_Turb)) + ((rSPC_Buf_Turb_27 - rSPC_Mean_Turb) * (rSPC_Buf_Turb_27 - rSPC_Mean_Turb)) + ((rSPC_Buf_Turb_28 - rSPC_Mean_Turb) * (rSPC_Buf_Turb_28 - rSPC_Mean_Turb)) + ((rSPC_Buf_Turb_29 - rSPC_Mean_Turb) * (rSPC_Buf_Turb_29 - rSPC_Mean_Turb)) + ((rSPC_Buf_Turb_30 - rSPC_Mean_Turb) * (rSPC_Buf_Turb_30 - rSPC_Mean_Turb)) + ((rSPC_Buf_Turb_31 - rSPC_Mean_Turb) * (rSPC_Buf_Turb_31 - rSPC_Mean_Turb)) + ((rSPC_Buf_Turb_32 - rSPC_Mean_Turb) * (rSPC_Buf_Turb_32 - rSPC_Mean_Turb)) + ((rSPC_Buf_Turb_33 - rSPC_Mean_Turb) * (rSPC_Buf_Turb_33 - rSPC_Mean_Turb)) + ((rSPC_Buf_Turb_34 - rSPC_Mean_Turb) * (rSPC_Buf_Turb_34 - rSPC_Mean_Turb)) + ((rSPC_Buf_Turb_35 - rSPC_Mean_Turb) * (rSPC_Buf_Turb_35 - rSPC_Mean_Turb)) + ((rSPC_Buf_Turb_36 - rSPC_Mean_Turb) * (rSPC_Buf_Turb_36 - rSPC_Mean_Turb)) + ((rSPC_Buf_Turb_37 - rSPC_Mean_Turb) * (rSPC_Buf_Turb_37 - rSPC_Mean_Turb)) + ((rSPC_Buf_Turb_38 - rSPC_Mean_Turb) * (rSPC_Buf_Turb_38 - rSPC_Mean_Turb)) + ((rSPC_Buf_Turb_39 - rSPC_Mean_Turb) * (rSPC_Buf_Turb_39 - rSPC_Mean_Turb)) + ((rSPC_Buf_Turb_40 - rSPC_Mean_Turb) * (rSPC_Buf_Turb_40 - rSPC_Mean_Turb)) + ((rSPC_Buf_Turb_41 - rSPC_Mean_Turb) * (rSPC_Buf_Turb_41 - rSPC_Mean_Turb)) + ((rSPC_Buf_Turb_42 - rSPC_Mean_Turb) * (rSPC_Buf_Turb_42 - rSPC_Mean_Turb)) + ((rSPC_Buf_Turb_43 - rSPC_Mean_Turb) * (rSPC_Buf_Turb_43 - rSPC_Mean_Turb)) + ((rSPC_Buf_Turb_44 - rSPC_Mean_Turb) * (rSPC_Buf_Turb_44 - rSPC_Mean_Turb)) + ((rSPC_Buf_Turb_45 - rSPC_Mean_Turb) * (rSPC_Buf_Turb_45 - rSPC_Mean_Turb)) + ((rSPC_Buf_Turb_46 - rSPC_Mean_Turb) * (rSPC_Buf_Turb_46 - rSPC_Mean_Turb)) + ((rSPC_Buf_Turb_47 - rSPC_Mean_Turb) * (rSPC_Buf_Turb_47 - rSPC_Mean_Turb)) + ((rSPC_Buf_Turb_48 - rSPC_Mean_Turb) * (rSPC_Buf_Turb_48 - rSPC_Mean_Turb)) + ((rSPC_Buf_Turb_49 - rSPC_Mean_Turb) * (rSPC_Buf_Turb_49 - rSPC_Mean_Turb)) + ((rSPC_Buf_Turb_50 - rSPC_Mean_Turb) * (rSPC_Buf_Turb_50 - rSPC_Mean_Turb))) / 49.0));
rSPC_Cpk_Turbidity := MIN((12.0 - rSPC_Mean_Turb) / (3.0 * rSPC_Std_Turb), (rSPC_Mean_Turb - 0.0) / (3.0 * rSPC_Std_Turb));

rSPC_Mean_Yield := (rSPC_Buf_Yield_1 + rSPC_Buf_Yield_2 + rSPC_Buf_Yield_3 + rSPC_Buf_Yield_4 + rSPC_Buf_Yield_5 + rSPC_Buf_Yield_6 + rSPC_Buf_Yield_7 + rSPC_Buf_Yield_8 + rSPC_Buf_Yield_9 + rSPC_Buf_Yield_10 + rSPC_Buf_Yield_11 + rSPC_Buf_Yield_12 + rSPC_Buf_Yield_13 + rSPC_Buf_Yield_14 + rSPC_Buf_Yield_15 + rSPC_Buf_Yield_16 + rSPC_Buf_Yield_17 + rSPC_Buf_Yield_18 + rSPC_Buf_Yield_19 + rSPC_Buf_Yield_20 + rSPC_Buf_Yield_21 + rSPC_Buf_Yield_22 + rSPC_Buf_Yield_23 + rSPC_Buf_Yield_24 + rSPC_Buf_Yield_25 + rSPC_Buf_Yield_26 + rSPC_Buf_Yield_27 + rSPC_Buf_Yield_28 + rSPC_Buf_Yield_29 + rSPC_Buf_Yield_30 + rSPC_Buf_Yield_31 + rSPC_Buf_Yield_32 + rSPC_Buf_Yield_33 + rSPC_Buf_Yield_34 + rSPC_Buf_Yield_35 + rSPC_Buf_Yield_36 + rSPC_Buf_Yield_37 + rSPC_Buf_Yield_38 + rSPC_Buf_Yield_39 + rSPC_Buf_Yield_40 + rSPC_Buf_Yield_41 + rSPC_Buf_Yield_42 + rSPC_Buf_Yield_43 + rSPC_Buf_Yield_44 + rSPC_Buf_Yield_45 + rSPC_Buf_Yield_46 + rSPC_Buf_Yield_47 + rSPC_Buf_Yield_48 + rSPC_Buf_Yield_49 + rSPC_Buf_Yield_50) / 50.0;
rSPC_Std_Yield := SQRT(MAX(0.0001, (((rSPC_Buf_Yield_1 - rSPC_Mean_Yield) * (rSPC_Buf_Yield_1 - rSPC_Mean_Yield)) + ((rSPC_Buf_Yield_2 - rSPC_Mean_Yield) * (rSPC_Buf_Yield_2 - rSPC_Mean_Yield)) + ((rSPC_Buf_Yield_3 - rSPC_Mean_Yield) * (rSPC_Buf_Yield_3 - rSPC_Mean_Yield)) + ((rSPC_Buf_Yield_4 - rSPC_Mean_Yield) * (rSPC_Buf_Yield_4 - rSPC_Mean_Yield)) + ((rSPC_Buf_Yield_5 - rSPC_Mean_Yield) * (rSPC_Buf_Yield_5 - rSPC_Mean_Yield)) + ((rSPC_Buf_Yield_6 - rSPC_Mean_Yield) * (rSPC_Buf_Yield_6 - rSPC_Mean_Yield)) + ((rSPC_Buf_Yield_7 - rSPC_Mean_Yield) * (rSPC_Buf_Yield_7 - rSPC_Mean_Yield)) + ((rSPC_Buf_Yield_8 - rSPC_Mean_Yield) * (rSPC_Buf_Yield_8 - rSPC_Mean_Yield)) + ((rSPC_Buf_Yield_9 - rSPC_Mean_Yield) * (rSPC_Buf_Yield_9 - rSPC_Mean_Yield)) + ((rSPC_Buf_Yield_10 - rSPC_Mean_Yield) * (rSPC_Buf_Yield_10 - rSPC_Mean_Yield)) + ((rSPC_Buf_Yield_11 - rSPC_Mean_Yield) * (rSPC_Buf_Yield_11 - rSPC_Mean_Yield)) + ((rSPC_Buf_Yield_12 - rSPC_Mean_Yield) * (rSPC_Buf_Yield_12 - rSPC_Mean_Yield)) + ((rSPC_Buf_Yield_13 - rSPC_Mean_Yield) * (rSPC_Buf_Yield_13 - rSPC_Mean_Yield)) + ((rSPC_Buf_Yield_14 - rSPC_Mean_Yield) * (rSPC_Buf_Yield_14 - rSPC_Mean_Yield)) + ((rSPC_Buf_Yield_15 - rSPC_Mean_Yield) * (rSPC_Buf_Yield_15 - rSPC_Mean_Yield)) + ((rSPC_Buf_Yield_16 - rSPC_Mean_Yield) * (rSPC_Buf_Yield_16 - rSPC_Mean_Yield)) + ((rSPC_Buf_Yield_17 - rSPC_Mean_Yield) * (rSPC_Buf_Yield_17 - rSPC_Mean_Yield)) + ((rSPC_Buf_Yield_18 - rSPC_Mean_Yield) * (rSPC_Buf_Yield_18 - rSPC_Mean_Yield)) + ((rSPC_Buf_Yield_19 - rSPC_Mean_Yield) * (rSPC_Buf_Yield_19 - rSPC_Mean_Yield)) + ((rSPC_Buf_Yield_20 - rSPC_Mean_Yield) * (rSPC_Buf_Yield_20 - rSPC_Mean_Yield)) + ((rSPC_Buf_Yield_21 - rSPC_Mean_Yield) * (rSPC_Buf_Yield_21 - rSPC_Mean_Yield)) + ((rSPC_Buf_Yield_22 - rSPC_Mean_Yield) * (rSPC_Buf_Yield_22 - rSPC_Mean_Yield)) + ((rSPC_Buf_Yield_23 - rSPC_Mean_Yield) * (rSPC_Buf_Yield_23 - rSPC_Mean_Yield)) + ((rSPC_Buf_Yield_24 - rSPC_Mean_Yield) * (rSPC_Buf_Yield_24 - rSPC_Mean_Yield)) + ((rSPC_Buf_Yield_25 - rSPC_Mean_Yield) * (rSPC_Buf_Yield_25 - rSPC_Mean_Yield)) + ((rSPC_Buf_Yield_26 - rSPC_Mean_Yield) * (rSPC_Buf_Yield_26 - rSPC_Mean_Yield)) + ((rSPC_Buf_Yield_27 - rSPC_Mean_Yield) * (rSPC_Buf_Yield_27 - rSPC_Mean_Yield)) + ((rSPC_Buf_Yield_28 - rSPC_Mean_Yield) * (rSPC_Buf_Yield_28 - rSPC_Mean_Yield)) + ((rSPC_Buf_Yield_29 - rSPC_Mean_Yield) * (rSPC_Buf_Yield_29 - rSPC_Mean_Yield)) + ((rSPC_Buf_Yield_30 - rSPC_Mean_Yield) * (rSPC_Buf_Yield_30 - rSPC_Mean_Yield)) + ((rSPC_Buf_Yield_31 - rSPC_Mean_Yield) * (rSPC_Buf_Yield_31 - rSPC_Mean_Yield)) + ((rSPC_Buf_Yield_32 - rSPC_Mean_Yield) * (rSPC_Buf_Yield_32 - rSPC_Mean_Yield)) + ((rSPC_Buf_Yield_33 - rSPC_Mean_Yield) * (rSPC_Buf_Yield_33 - rSPC_Mean_Yield)) + ((rSPC_Buf_Yield_34 - rSPC_Mean_Yield) * (rSPC_Buf_Yield_34 - rSPC_Mean_Yield)) + ((rSPC_Buf_Yield_35 - rSPC_Mean_Yield) * (rSPC_Buf_Yield_35 - rSPC_Mean_Yield)) + ((rSPC_Buf_Yield_36 - rSPC_Mean_Yield) * (rSPC_Buf_Yield_36 - rSPC_Mean_Yield)) + ((rSPC_Buf_Yield_37 - rSPC_Mean_Yield) * (rSPC_Buf_Yield_37 - rSPC_Mean_Yield)) + ((rSPC_Buf_Yield_38 - rSPC_Mean_Yield) * (rSPC_Buf_Yield_38 - rSPC_Mean_Yield)) + ((rSPC_Buf_Yield_39 - rSPC_Mean_Yield) * (rSPC_Buf_Yield_39 - rSPC_Mean_Yield)) + ((rSPC_Buf_Yield_40 - rSPC_Mean_Yield) * (rSPC_Buf_Yield_40 - rSPC_Mean_Yield)) + ((rSPC_Buf_Yield_41 - rSPC_Mean_Yield) * (rSPC_Buf_Yield_41 - rSPC_Mean_Yield)) + ((rSPC_Buf_Yield_42 - rSPC_Mean_Yield) * (rSPC_Buf_Yield_42 - rSPC_Mean_Yield)) + ((rSPC_Buf_Yield_43 - rSPC_Mean_Yield) * (rSPC_Buf_Yield_43 - rSPC_Mean_Yield)) + ((rSPC_Buf_Yield_44 - rSPC_Mean_Yield) * (rSPC_Buf_Yield_44 - rSPC_Mean_Yield)) + ((rSPC_Buf_Yield_45 - rSPC_Mean_Yield) * (rSPC_Buf_Yield_45 - rSPC_Mean_Yield)) + ((rSPC_Buf_Yield_46 - rSPC_Mean_Yield) * (rSPC_Buf_Yield_46 - rSPC_Mean_Yield)) + ((rSPC_Buf_Yield_47 - rSPC_Mean_Yield) * (rSPC_Buf_Yield_47 - rSPC_Mean_Yield)) + ((rSPC_Buf_Yield_48 - rSPC_Mean_Yield) * (rSPC_Buf_Yield_48 - rSPC_Mean_Yield)) + ((rSPC_Buf_Yield_49 - rSPC_Mean_Yield) * (rSPC_Buf_Yield_49 - rSPC_Mean_Yield)) + ((rSPC_Buf_Yield_50 - rSPC_Mean_Yield) * (rSPC_Buf_Yield_50 - rSPC_Mean_Yield))) / 49.0));
rSPC_Cpk_ExtractYield := MIN((85.0 - rSPC_Mean_Yield) / (3.0 * rSPC_Std_Yield), (rSPC_Mean_Yield - 74.0) / (3.0 * rSPC_Std_Yield));

(* Latch Cold-Start Complete Flag *)
bFirstScanInitDone := TRUE;
END_FUNCTION_BLOCK