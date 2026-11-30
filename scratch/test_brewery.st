FUNCTION_BLOCK FB_FoodBev_Brewery_MashLauterTun_WortClarification
(* ================================================================================================= *)
(* LUMINA ADVANCED INDUSTRIAL CYBER-PHYSICAL AUTOMATION ENGINE â€” IEC 61131-3 SYNTHESIS              *)
(* DOMAIN: FOOD & BEVERAGE PROCESSING â€” INDUSTRIAL BREWING & BEVERAGE RECOVERY                       *)
(* ASSET: AUTOMATED BREWHOUSE MULTI-VESSEL MASH CONVERSION & LAUTER TUN WORT CLARIFICATION CELL     *)
(* CAPACITY: 500 HECTOLITERS / BREW (50,000 L), 12 BREWS / DAY HIGH-THROUGHPUT CYCLE                *)
(*                                                                                                   *)
(* CORE SUBSYSTEMS & UNIT OPERATIONS:                                                               *)
(*  1. DYNAMIC LAUTER TUN DIFFERENTIAL PRESSURE (dP_bed) FALSE BOTTOM RAKE KNIFE REGULATION         *)
(*  2. DYNAMIC TURBIDITY OPTICAL ABSORPTION WORT RUN-OFF SPECTROPHOTOMETER (0..200 EBC)             *)
(*  3. 4-STAGE LAUTER WORT GRAVITY SPARGING TEMPERATURE CLOSED-LOOP REGULATION (+/- 0.2 deg C)     *)
(*  4. MASH PUMP SOFT-START TORQUE INVERTER CONTROL (LOW-SHEAR HUSK PRESERVATION)                  *)
(*  5. RAPID SPENT GRAIN DISCHARGE HYDRAULIC SCRAPER CYCLE & UNDERLET WATER JET SCREEN BACKWASH     *)
(*                                                                                                   *)
(* MATHEMATICAL & CYBER-PHYSICAL ARCHITECTURE:                                                       *)
(*  - PHASE 1: 5-CHANNEL 2oo3 TRIPLE MODULAR REDUNDANCY (TMR) SENSOR VOTING WITH BUMPLESS TRANSFER   *)
(*  - PHASE 2: 8x8 DISCRETE STATE-SPACE DARCY POROUS MEDIA & COMPACTION RESISTANCE CYBER OBSERVER   *)
(*  - PHASE 3: UNROLLED RECEDING-HORIZON MPC (N=8) WITH PROJECTED GRADIENT DESCENT & SLEW LIMITS    *)
(*  - PHASE 4: 16-STAGE DETERMINISTIC PACKML FINITE STATE MACHINE (MASH, VORLAUF, RUNOFF, CIP)    *)
(*  - PHASE 5: ANSI/ISA-18.2 MULTI-TIER PROCESS ALARM HIERARCHY WITH DEADBAND HYSTERESIS & FIRST-OUT *)
(*  - PHASE 6: ISO 13849-1 CAT 4 / PL e & IEC 62061 SIL 3 DUAL-CHANNEL SAFETY INTERLOCKS            *)
(*  - PHASE 7: 32-BIT BIT-PACKED INDUSTRIAL TELEMETRY, DIAGNOSTICS & REAL-TIME CPK SPC ENGINE       *)
(* ================================================================================================= *)

VAR_INPUT
    (* --- Supervisory Commands & Heartbeats --- *)
    bClock_1ms_Pulse                : BOOL;         (* Deterministic real-time 1ms task heartbeat [-] *)
    bMasterEnable                   : BOOL;         (* Master system enable supervisory interlock [-] *)
    bEmergencyStopCircuit_OK        : BOOL;         (* Hardware dual-channel emergency stop circuit healthy (active HIGH) [-] *)
    bResetSystem                    : BOOL;         (* Manual operator fault reset push button pulse [-] *)
    bAckAlarms                      : BOOL;         (* Operator alarm acknowledge push button command [-] *)
    bStartBrewCycle                 : BOOL;         (* SCADA command to initiate 500 hl mash conversion brew cycle [-] *)
    bAbortBrewCycle                 : BOOL;         (* Emergency recipe abort and safe slurry divert command [-] *)
    bManualModeRequest              : BOOL;         (* Operator manual override permissive request [-] *)
    bCIP_SIP_ModeRequest            : BOOL;         (* Clean-In-Place / Steam-In-Place 5-step cycle request [-] *)
    bUnderletFlush_ManualTrigger    : BOOL;         (* Manual operator pulse for underlet false bottom backwash [-] *)

    (* --- Target Recipe Process Setpoints --- *)
    rTargetBatchVolume_hl           : REAL := 500.0;(* Target recipe total cast wort batch volume [hl] *)
    rTargetRunoffFlow_hlh           : REAL := 150.0;(* Target wort runoff volumetric flow rate to kettle [hl/h] *)
    rMaxDeltaP_Limit_mbar           : REAL := 38.0; (* Upper allowable spent grain bed differential pressure limit [mbar] *)
    rTargetTurbidity_EBC            : REAL := 10.0; (* Target optical clarity threshold for kettle transfer [EBC] *)
    rSpargeWaterTemp_SP_degC        : REAL := 78.0; (* Sparge water temperature closed-loop setpoint [deg C] *)
    rSpargeWaterTemp_Deadband_degC  : REAL := 0.20; (* Closed-loop sparge water temperature deadband tolerance [deg C] *)
    rExtractCutoff_Plato            : REAL := 2.00; (* Spent grain sparging sweet water cutoff extract gravity [Plato] *)
    rRakeMaxSpeed_rpm               : REAL := 3.50; (* Maximum allowable lauter rake knife rotational speed [rpm] *)
    rRakeMaxHeight_mm               : REAL := 450.0;(* Maximum allowable lauter rake knife vertical lift height [mm] *)
    rTargetSpargeRatio              : REAL := 1.25; (* Recipe volumetric sparge-to-grist liquor ratio [hl/ton] *)
    rMashTransferFlow_hlh           : REAL := 350.0;(* Gentle mash transfer pump volumetric delivery flow rate [hl/h] *)
    rMashPump_MaxTorque_Nm          : REAL := 120.0;(* Mash pump VFD anti-shear torque limit setpoint [Nm] *)

    (* --- Sensor Triad 1: Lauter Tun Bed Differential Pressure (2oo3 TMR) --- *)
    rPT_Bed_DiffPress_ChA_mbar      : REAL;         (* Channel A false bottom bed differential pressure sensor [mbar] *)
    rPT_Bed_DiffPress_ChB_mbar      : REAL;         (* Channel B false bottom bed differential pressure sensor [mbar] *)
    rPT_Bed_DiffPress_ChC_mbar      : REAL;         (* Channel C false bottom bed differential pressure sensor [mbar] *)

    (* --- Sensor Triad 2: Wort Flow Turbidity Optical Absorption (2oo3 TMR) --- *)
    rAT_Turbidity_Wort_ChA_EBC      : REAL;         (* Channel A dynamic optical absorption dual-wavelength photometer [EBC] *)
    rAT_Turbidity_Wort_ChB_EBC      : REAL;         (* Channel B dynamic optical absorption dual-wavelength photometer [EBC] *)
    rAT_Turbidity_Wort_ChC_EBC      : REAL;         (* Channel C dynamic optical absorption dual-wavelength photometer [EBC] *)

    (* --- Sensor Triad 3: Sparging Hot Liquor Water Temperature (2oo3 TMR) --- *)
    rTT_SpargeWater_ChA_degC        : REAL;         (* Channel A 4-wire Pt100 sparging water distribution RTD [deg C] *)
    rTT_SpargeWater_ChB_degC        : REAL;         (* Channel B 4-wire Pt100 sparging water distribution RTD [deg C] *)
    rTT_SpargeWater_ChC_degC        : REAL;         (* Channel C 4-wire Pt100 sparging water distribution RTD [deg C] *)

    (* --- Sensor Triad 4: Mash Transfer Magnetic Inductive Flowmeter (2oo3 TMR) --- *)
    rFT_MashTransfer_ChA_hlh        : REAL;         (* Channel A mash infeed electromagnetic inductive flow transmitter [hl/h] *)
    rFT_MashTransfer_ChB_hlh        : REAL;         (* Channel B mash infeed electromagnetic inductive flow transmitter [hl/h] *)
    rFT_MashTransfer_ChC_hlh        : REAL;         (* Channel C mash infeed electromagnetic inductive flow transmitter [hl/h] *)

    (* --- Sensor Triad 5: Rake Knife Vertical Height Position LVDT (2oo3 TMR) --- *)
    rZT_RakeHeight_ChA_mm           : REAL;         (* Channel A linear variable differential transformer rake height [mm] *)
    rZT_RakeHeight_ChB_mm           : REAL;         (* Channel B linear variable differential transformer rake height [mm] *)
    rZT_RakeHeight_ChC_mm           : REAL;         (* Channel C linear variable differential transformer rake height [mm] *)

    (* --- Additional Brewhouse Process Transmitters --- *)
    rPT_Underlet_Pressure_bar       : REAL;         (* False bottom underlet chamber hydrostatic pressure [bar] *)
    rPT_WortPump_Suction_bar        : REAL;         (* Wort run-off suction manifold static pressure [bar] *)
    rPT_WortPump_Discharge_bar      : REAL;         (* Wort run-off booster discharge delivery pressure [bar] *)
    rFT_WortRunoff_hlh              : REAL;         (* Clarified wort run-off electromagnetic flow transmitter [hl/h] *)
    rFT_SpargeWater_hlh             : REAL;         (* Hot liquor sparging ring volumetric flow transmitter [hl/h] *)
    rDT_WortDensity_Plato           : REAL;         (* Dynamic vibrating fork extract gravity densitometer [Plato] *)
    rTT_MashTemperature_degC        : REAL;         (* Mash conversion vessel slurry core temperature [deg C] *)
    rTT_LauterTunInternal_degC      : REAL;         (* Lauter tun upper vapor space RTD temperature [deg C] *)
    rLT_LauterTunLevel_mm           : REAL;         (* Lauter tun guided wave radar liquid / bed surface level [mm] *)
    rLT_SpentGrainSiloLevel_pct     : REAL;         (* Wet spent grain external storage silo level transmitter [%] *)
    rST_RakeRotationalSpeed_rpm     : REAL;         (* Rake machine planetary gearbox output tachometer [rpm] *)
    rMT_RakeDriveTorque_Nm          : REAL;         (* Rake machine primary motor shaft reaction torque transducer [Nm] *)
    rMT_MashPumpTorque_Nm           : REAL;         (* Mash transfer pump inverter measured shaft shaft torque [Nm] *)

    (* --- Brewhouse Plant Permissives & Safety Feedback --- *)
    bUnderlet_Flush_Permissive      : BOOL;         (* High-pressure deaerated water supply available for underlet [-] *)
    bSpentGrain_DoorClosed_LS1      : BOOL;         (* Spent grain bottom sluicing door closed limit switch 1 [-] *)
    bSpentGrain_DoorClosed_LS2      : BOOL;         (* Spent grain bottom sluicing door closed limit switch 2 [-] *)
    bManway_Interlock_ChA           : BOOL;         (* Lauter tun vessel manway cover dual safety switch channel A [-] *)
    bManway_Interlock_ChB           : BOOL;         (* Lauter tun vessel manway cover dual safety switch channel B [-] *)
    bShearPin_Intact_ChA            : BOOL;         (* Mechanical anti-torque shear pin monitor switch channel A [-] *)
    bShearPin_Intact_ChB            : BOOL;         (* Mechanical anti-torque shear pin monitor switch channel B [-] *)
    bLightCurtain_GrainGate_ChA     : BOOL;         (* Spent grain discharge chute optical safety curtain channel A [-] *)
    bLightCurtain_GrainGate_ChB     : BOOL;         (* Spent grain discharge chute optical safety curtain channel B [-] *)
    bKettle_Ready_Receive           : BOOL;         (* Wort boil kettle inlet valve ready and volume permissive valid [-] *)
    bSpentGrainSilo_Permissive      : BOOL;         (* Spent grain downstream screw conveyor and silo ready [-] *)
    bHotLiquor_SpargeAvailable      : BOOL;         (* Hot liquor tank at target temperature 78C and pressurized [-] *)
    rSampling_Period_sec            : REAL := 0.001;(* Execution scan delta time for discrete math updates [s] *)
END_VAR

VAR_OUTPUT
    (* --- System State & Supervisory Status --- *)
    bSystemReady                    : BOOL;         (* Lauter tun clarification cell ready for automatic sequence [-] *)
    bSystemRunning                  : BOOL;         (* Automatic wort clarification brew cycle active [-] *)
    bSystemFaulted                  : BOOL;         (* Critical fault trip active requiring operator reset [-] *)
    bEmergencyStopActive            : BOOL;         (* Hardware emergency stop active (safe torque off engaged) [-] *)
    bSafetyLoopTripped              : BOOL;         (* ISO 13849-1 Cat 4 PL e dual-channel interlock tripped [-] *)
    bAlarmActive                    : BOOL;         (* At least one ISA-18.2 unacknowledged process alarm active [-] *)
    bWarningActive                  : BOOL;         (* At least one process warning condition active [-] *)

    (* --- PackML State Machine Output --- *)
    iCurrentPackML_State            : INT;          (* Active 16-stage PackML production state index (0..16) [-] *)
    sPackML_StateName               : STRING(32);   (* Descriptive name of currently executing PackML state [-] *)
    udiStateDwellTime_ms            : UDINT;        (* Elapsed dwell time in active PackML state [ms] *)
    rPackML_PhaseProgress_pct       : REAL;         (* Normalized batch phase progress completion [0.0..100.0 %] *)

    (* --- Actuator Analog Position & Speed Commands --- *)
    rCmd_MashInfeedPump_Speed_pct   : REAL;         (* Mash transfer pump VFD speed command [0.0..100.0 %] *)
    rCmd_MashInfeedPump_TorqueLimit_Nm : REAL;      (* Mash pump dynamic inverter torque clamp [Nm] *)
    rCmd_WortRunoffPump_Speed_pct   : REAL;         (* Wort run-off impeller pump VFD speed command [0.0..100.0 %] *)
    rCmd_WortRunoff_ThrottleValve_pct : REAL;       (* Proportional pneumatic diaphragm runoff throttling valve [0.0..100.0 %] *)
    rCmd_SpargeWater_ControlValve_pct : REAL;       (* Sparging hot liquor proportional control valve [0.0..100.0 %] *)
    rCmd_SpargeWater_SteamValve_pct : REAL;         (* Direct steam heat exchanger injection trim valve [0.0..100.0 %] *)
    rCmd_Rake_ServoHeight_mm        : REAL;         (* Lauter rake vertical ballscrew servo target height [0.0..500.0 mm] *)
    rCmd_Rake_RotationalSpeed_rpm   : REAL;         (* Lauter rake planetary drive speed setpoint [0.0..4.0 rpm] *)

    (* --- Actuator Discrete Valve & Drive Interlocks --- *)
    bCmd_Vorlauf_DivertValve_Open   : BOOL;         (* 3-way divert valve to vorlauf mash bed recirculation [-] *)
    bCmd_Kettle_InfeedValve_Open    : BOOL;         (* 3-way divert valve to boil kettle collection grant [-] *)
    bCmd_WeakWort_DrainValve_Open   : BOOL;         (* Weak wort post-cutoff drain / recovery diversion valve [-] *)
    bCmd_FoundationWater_FillValve_Open : BOOL;     (* Underlet foundation water fill supply solenoid valve [-] *)
    bCmd_Rake_DriveEnable           : BOOL;         (* Primary rake drive servo inverter run enable [-] *)
    bCmd_Rake_DirectionReverse      : BOOL;         (* Rake direction invert command (TRUE = spent grain discharge) [-] *)
    bCmd_SpentGrain_HydraulicGate_Open : BOOL;      (* Hydraulic spent grain discharge sluicing door open cylinder [-] *)
    bCmd_SpentGrain_HydraulicGate_Close : BOOL;     (* Hydraulic spent grain discharge sluicing door close cylinder [-] *)
    bCmd_SpentGrain_Scraper_Deploy  : BOOL;         (* Pneumatic spent grain scraper shoe descent actuator [-] *)
    bCmd_Underlet_BackwashPump_Start : BOOL;        (* High-pressure false bottom backwash pump start [-] *)
    bCmd_Underlet_WaterJetValves_Open : BOOL;       (* Underlet chamber high-velocity cleaning nozzle valve [-] *)
    bCmd_CIP_SupplyValve_Open       : BOOL;         (* 5-step Clean-In-Place rotary spray ball header supply valve [-] *)
    bCmd_CIP_ScavengePump_Start     : BOOL;         (* CIP return scavenge diaphragm pump start contactor [-] *)

    (* --- Voted TMR Process Values & Clarification Metrics --- *)
    rVoted_Bed_DiffPress_mbar       : REAL;         (* Validated 2oo3 TMR grain bed differential pressure [mbar] *)
    rVoted_WortTurbidity_EBC        : REAL;         (* Validated 2oo3 TMR optical wort run-off clarity [EBC] *)
    rVoted_SpargeWaterTemp_degC     : REAL;         (* Validated 2oo3 TMR sparge water distribution temperature [deg C] *)
    rVoted_MashTransferFlow_hlh     : REAL;         (* Validated 2oo3 TMR mash infeed volumetric transfer flow [hl/h] *)
    rVoted_RakeHeight_mm            : REAL;         (* Validated 2oo3 TMR rake knife vertical clearance [mm] *)
    rCurrent_Extract_Plato          : REAL;         (* Real-time calibrated wort soluble sugar concentration [Plato] *)
    rTotalWortCollected_hl          : REAL;         (* Cumulative clarified first + second wort delivered to kettle [hl] *)
    rTotalSpargeVolume_hl           : REAL;         (* Cumulative hot liquor sparging volume dispensed onto bed [hl] *)
    rGrainBed_Permeability_Darcy    : REAL;         (* Real-time porous filter bed Darcy permeability [Darcy] *)
    rBedCompaction_Index            : REAL;         (* Normalized filter cake resistance & compaction index [0.0..100.0 %] *)
    rEnzymeDeactivation_Pct         : REAL;         (* Integrated mash-out amylase thermal denaturation fraction [%] *)

    (* --- Model Predictive Control Diagnostics --- *)
    rMPC_CostValue                  : REAL;         (* Current quadratic cost function value at optimum [-] *)
    rMPC_OptResidual                : REAL;         (* Projected gradient descent infinity-norm residual [-] *)
    iMPC_IterationsUsed             : INT;          (* Number of PGD unrolled iterations executed per scan [-] *)
    rObs_EstimatedDeltaP_mbar       : REAL;         (* Cyber-physical state-space estimated differential pressure [mbar] *)
    rObs_BedPorosity                : REAL;         (* State-space estimated grain bed void volume fraction [-] *)
    rObs_SpecificCakeResistance     : REAL;         (* Specific spent grain cake resistance alpha [m/kg] *)
    rObs_DynamicViscosity_mPas      : REAL;         (* Estimated dynamic wort viscosity mu(T, Plato) [mPa*s] *)

    (* --- 32-Bit Industrial Telemetry & Telemetry Status Words --- *)
    dwStatusWord1                   : DWORD;        (* System operational state, modes, PackML status word [-] *)
    dwStatusWord2                   : DWORD;        (* Sensor TMR health and degraded channel bitmask [-] *)
    dwStatusWord3                   : DWORD;        (* Actuator energized feedback and discrete valve state [-] *)
    dwStatusWord4                   : DWORD;        (* Brewhouse interlocks, permissives, and phase progress [-] *)
    dwAlarmWord1                    : DWORD;        (* Critical safety and bed collapse emergency trips [-] *)
    dwAlarmWord2                    : DWORD;        (* High-High process alarms (dP, turbidity, overtemp) [-] *)
    dwAlarmWord3                    : DWORD;        (* High process alarms (dP warning, turbidity rise, torque) [-] *)
    dwAlarmWord4                    : DWORD;        (* Low & Low-Low process alarms (sparge temp, low flow) [-] *)
    dwAlarmWord5                    : DWORD;        (* Sensor TMR deviation and discrepancy warning bitmask [-] *)
    dwAlarmWord6                    : DWORD;        (* Mechanical drive, torque inverter, shear pin fault words [-] *)
    dwAlarmWord7                    : DWORD;        (* Hydraulic, pneumatic, and auxiliary service alarm words [-] *)
    dwAlarmWord8                    : DWORD;        (* CIP / SIP sanitization and cleaning integrity alarms [-] *)
    rSPC_Cpk_Turbidity              : REAL;         (* Real-time statistical process capability index for wort turbidity [-] *)
    rSPC_Cpk_ExtractYield           : REAL;         (* Real-time statistical process capability index for extract recovery [-] *)
END_VAR

VAR
    (* --- First-Scan Cold Start Initialization Flags --- *)
    bColdStartInitialized           : BOOL := FALSE;(* Initialization latch for matrices, weights, and constants [-] *)
    udiScanCounter                  : UDINT := 0;   (* Total executed controller scans since boot [-] *)
    rDeltaTime_sec                  : REAL := 0.001;(* Clamped discrete time step [s] *)

    (* --- TMR Triad 1: Bed Differential Pressure Data Structures --- *)
    rTMR1_ChA_Val                   : REAL;         (* Latched channel A bed differential pressure [mbar] *)
    rTMR1_ChB_Val                   : REAL;         (* Latched channel B bed differential pressure [mbar] *)
    rTMR1_ChC_Val                   : REAL;         (* Latched channel C bed differential pressure [mbar] *)
    rTMR1_Diff_AB                   : REAL;         (* Absolute deviation |ChA - ChB| [mbar] *)
    rTMR1_Diff_BC                   : REAL;         (* Absolute deviation |ChB - ChC| [mbar] *)
    rTMR1_Diff_CA                   : REAL;         (* Absolute deviation |ChC - ChA| [mbar] *)
    udiTMR1_DiscrepTimer_AB_ms      : UDINT;        (* Cumulative discrepancy timer between ChA and ChB [ms] *)
    udiTMR1_DiscrepTimer_BC_ms      : UDINT;        (* Cumulative discrepancy timer between ChB and ChC [ms] *)
    udiTMR1_DiscrepTimer_CA_ms      : UDINT;        (* Cumulative discrepancy timer between ChC and ChA [ms] *)
    bTMR1_ChA_Healthy               : BOOL := TRUE; (* Health status flag of pressure channel A [-] *)
    bTMR1_ChB_Healthy               : BOOL := TRUE; (* Health status flag of pressure channel B [-] *)
    bTMR1_ChC_Healthy               : BOOL := TRUE; (* Health status flag of pressure channel C [-] *)
    bTMR1_Degraded_2oo2             : BOOL := FALSE;(* TMR1 degraded to dual-channel operation [-] *)
    bTMR1_Degraded_1oo1             : BOOL := FALSE;(* TMR1 degraded to single-channel fail-safe operation [-] *)
    bTMR1_TotalFailure              : BOOL := FALSE;(* All 3 pressure channels failed latch [-] *)
    rTMR1_Voted_Raw                 : REAL;         (* Pre-slew filtered voted differential pressure [mbar] *)
    rTMR1_Voted_Last                : REAL;         (* Slew filter memory for bumpless transfer [mbar] *)
    rTMR1_MaxDiscrepancy_mbar       : REAL := 2.50; (* Maximum allowable channel-to-channel discrepancy [mbar] *)
    udiTMR1_MaxDiscrepTime_ms       : UDINT := 500; (* Discrepancy trip timeout threshold [ms] *)

    (* --- TMR Triad 2: Wort Flow Turbidity Optical Photometer Data Structures --- *)
    rTMR2_ChA_Val                   : REAL;         (* Latched channel A turbidity [EBC] *)
    rTMR2_ChB_Val                   : REAL;         (* Latched channel B turbidity [EBC] *)
    rTMR2_ChC_Val                   : REAL;         (* Latched channel C turbidity [EBC] *)
    rTMR2_Diff_AB                   : REAL;         (* Absolute deviation |ChA - ChB| [EBC] *)
    rTMR2_Diff_BC                   : REAL;         (* Absolute deviation |ChB - ChC| [EBC] *)
    rTMR2_Diff_CA                   : REAL;         (* Absolute deviation |ChC - ChA| [EBC] *)
    udiTMR2_DiscrepTimer_AB_ms      : UDINT;        (* Cumulative discrepancy timer between ChA and ChB [ms] *)
    udiTMR2_DiscrepTimer_BC_ms      : UDINT;        (* Cumulative discrepancy timer between ChB and ChC [ms] *)
    udiTMR2_DiscrepTimer_CA_ms      : UDINT;        (* Cumulative discrepancy timer between ChC and ChA [ms] *)
    bTMR2_ChA_Healthy               : BOOL := TRUE; (* Health status flag of turbidity channel A [-] *)
    bTMR2_ChB_Healthy               : BOOL := TRUE; (* Health status flag of turbidity channel B [-] *)
    bTMR2_ChC_Healthy               : BOOL := TRUE; (* Health status flag of turbidity channel C [-] *)
    bTMR2_Degraded_2oo2             : BOOL := FALSE;(* TMR2 degraded to dual-channel operation [-] *)
    bTMR2_Degraded_1oo1             : BOOL := FALSE;(* TMR2 degraded to single-channel fail-safe operation [-] *)
    bTMR2_TotalFailure              : BOOL := FALSE;(* All 3 turbidity photometers failed [-] *)
    rTMR2_Voted_Raw                 : REAL;         (* Pre-slew voted turbidity value [EBC] *)
    rTMR2_Voted_Last                : REAL;         (* Slew filter memory for bumpless transfer [EBC] *)
    rTMR2_MaxDiscrepancy_EBC        : REAL := 3.00; (* Maximum allowable channel-to-channel discrepancy [EBC] *)
    udiTMR2_MaxDiscrepTime_ms       : UDINT := 800; (* Discrepancy trip timeout threshold [ms] *)

    (* --- TMR Triad 3: Sparging Hot Liquor Temperature Data Structures --- *)
    rTMR3_ChA_Val                   : REAL;         (* Latched channel A sparge water temperature [deg C] *)
    rTMR3_ChB_Val                   : REAL;         (* Latched channel B sparge water temperature [deg C] *)
    rTMR3_ChC_Val                   : REAL;         (* Latched channel C sparge water temperature [deg C] *)
    rTMR3_Diff_AB                   : REAL;         (* Absolute deviation |ChA - ChB| [deg C] *)
    rTMR3_Diff_BC                   : REAL;         (* Absolute deviation |ChB - ChC| [deg C] *)
    rTMR3_Diff_CA                   : REAL;         (* Absolute deviation |ChC - ChA| [deg C] *)
    udiTMR3_DiscrepTimer_AB_ms      : UDINT;        (* Cumulative discrepancy timer between ChA and ChB [ms] *)
    udiTMR3_DiscrepTimer_BC_ms      : UDINT;        (* Cumulative discrepancy timer between ChB and ChC [ms] *)
    udiTMR3_DiscrepTimer_CA_ms      : UDINT;        (* Cumulative discrepancy timer between ChC and ChA [ms] *)
    bTMR3_ChA_Healthy               : BOOL := TRUE; (* Health status flag of temperature channel A [-] *)
    bTMR3_ChB_Healthy               : BOOL := TRUE; (* Health status flag of temperature channel B [-] *)
    bTMR3_ChC_Healthy               : BOOL := TRUE; (* Health status flag of temperature channel C [-] *)
    bTMR3_Degraded_2oo2             : BOOL := FALSE;(* TMR3 degraded to dual-channel operation [-] *)
    bTMR3_Degraded_1oo1             : BOOL := FALSE;(* TMR3 degraded to single-channel fail-safe operation [-] *)
    bTMR3_TotalFailure              : BOOL := FALSE;(* All 3 temperature RTDs failed [-] *)
    rTMR3_Voted_Raw                 : REAL;         (* Pre-slew voted sparge temperature [deg C] *)
    rTMR3_Voted_Last                : REAL;         (* Slew filter memory for bumpless transfer [deg C] *)
    rTMR3_MaxDiscrepancy_degC       : REAL := 0.80; (* Maximum allowable channel-to-channel discrepancy [deg C] *)
    udiTMR3_MaxDiscrepTime_ms       : UDINT := 1000;(* Discrepancy trip timeout threshold [ms] *)

    (* --- TMR Triad 4: Mash Infeed Transfer Magnetic Flowmeter Data Structures --- *)
    rTMR4_ChA_Val                   : REAL;         (* Latched channel A mash infeed flow [hl/h] *)
    rTMR4_ChB_Val                   : REAL;         (* Latched channel B mash infeed flow [hl/h] *)
    rTMR4_ChC_Val                   : REAL;         (* Latched channel C mash infeed flow [hl/h] *)
    rTMR4_Diff_AB                   : REAL;         (* Absolute deviation |ChA - ChB| [hl/h] *)
    rTMR4_Diff_BC                   : REAL;         (* Absolute deviation |ChB - ChC| [hl/h] *)
    rTMR4_Diff_CA                   : REAL;         (* Absolute deviation |ChC - ChA| [hl/h] *)
    udiTMR4_DiscrepTimer_AB_ms      : UDINT;        (* Cumulative discrepancy timer between ChA and ChB [ms] *)
    udiTMR4_DiscrepTimer_BC_ms      : UDINT;        (* Cumulative discrepancy timer between ChB and ChC [ms] *)
    udiTMR4_DiscrepTimer_CA_ms      : UDINT;        (* Cumulative discrepancy timer between ChC and ChA [ms] *)
    bTMR4_ChA_Healthy               : BOOL := TRUE; (* Health status flag of flow channel A [-] *)
    bTMR4_ChB_Healthy               : BOOL := TRUE; (* Health status flag of flow channel B [-] *)
    bTMR4_ChC_Healthy               : BOOL := TRUE; (* Health status flag of flow channel C [-] *)
    bTMR4_Degraded_2oo2             : BOOL := FALSE;(* TMR4 degraded to dual-channel operation [-] *)
    bTMR4_Degraded_1oo1             : BOOL := FALSE;(* TMR4 degraded to single-channel fail-safe operation [-] *)
    bTMR4_TotalFailure              : BOOL := FALSE;(* All 3 mash flowmeters failed [-] *)
    rTMR4_Voted_Raw                 : REAL;         (* Pre-slew voted mash transfer flow [hl/h] *)
    rTMR4_Voted_Last                : REAL;         (* Slew filter memory for bumpless transfer [hl/h] *)
    rTMR4_MaxDiscrepancy_hlh        : REAL := 12.0; (* Maximum allowable channel-to-channel discrepancy [hl/h] *)
    udiTMR4_MaxDiscrepTime_ms       : UDINT := 600; (* Discrepancy trip timeout threshold [ms] *)

    (* --- TMR Triad 5: Rake Knife Vertical Height LVDT Position Data Structures --- *)
    rTMR5_ChA_Val                   : REAL;         (* Latched channel A rake knife height [mm] *)
    rTMR5_ChB_Val                   : REAL;         (* Latched channel B rake knife height [mm] *)
    rTMR5_ChC_Val                   : REAL;         (* Latched channel C rake knife height [mm] *)
    rTMR5_Diff_AB                   : REAL;         (* Absolute deviation |ChA - ChB| [mm] *)
    rTMR5_Diff_BC                   : REAL;         (* Absolute deviation |ChB - ChC| [mm] *)
    rTMR5_Diff_CA                   : REAL;         (* Absolute deviation |ChC - ChA| [mm] *)
    udiTMR5_DiscrepTimer_AB_ms      : UDINT;        (* Cumulative discrepancy timer between ChA and ChB [ms] *)
    udiTMR5_DiscrepTimer_BC_ms      : UDINT;        (* Cumulative discrepancy timer between ChB and ChC [ms] *)
    udiTMR5_DiscrepTimer_CA_ms      : UDINT;        (* Cumulative discrepancy timer between ChC and ChA [ms] *)
    bTMR5_ChA_Healthy               : BOOL := TRUE; (* Health status flag of rake height channel A [-] *)
    bTMR5_ChB_Healthy               : BOOL := TRUE; (* Health status flag of rake height channel B [-] *)
    bTMR5_ChC_Healthy               : BOOL := TRUE; (* Health status flag of rake height channel C [-] *)
    bTMR5_Degraded_2oo2             : BOOL := FALSE;(* TMR5 degraded to dual-channel operation [-] *)
    bTMR5_Degraded_1oo1             : BOOL := FALSE;(* TMR5 degraded to single-channel fail-safe operation [-] *)
    bTMR5_TotalFailure              : BOOL := FALSE;(* All 3 rake position encoders failed [-] *)
    rTMR5_Voted_Raw                 : REAL;         (* Pre-slew voted rake knife height [mm] *)
    rTMR5_Voted_Last                : REAL;         (* Slew filter memory for bumpless transfer [mm] *)
    rTMR5_MaxDiscrepancy_mm         : REAL := 5.00; (* Maximum allowable channel-to-channel discrepancy [mm] *)
    udiTMR5_MaxDiscrepTime_ms       : UDINT := 400; (* Discrepancy trip timeout threshold [ms] *)

    (* --- First-Principles Cyber-Physical Observer: State-Space 8x8 Matrices --- *)
    matA                            : ARRAY[0..7, 0..7] OF REAL; (* Discrete state transition matrix A (8x8) [-] *)
    matB                            : ARRAY[0..7, 0..2] OF REAL; (* Discrete input coupling matrix B (8x3) [-] *)
    matC                            : ARRAY[0..3, 0..7] OF REAL; (* Discrete measurement output matrix C (4x8) [-] *)
    matD                            : ARRAY[0..3, 0..2] OF REAL; (* Discrete feedthrough matrix D (4x3) [-] *)
    matL                            : ARRAY[0..7, 0..3] OF REAL; (* Observer Kalman estimator gain matrix L (8x4) [-] *)
    vecX                            : ARRAY[0..7] OF REAL;       (* State vector: [dP, eps, Qwort, Turb, Plato, Tbed, Rrake, Eact] *)
    vecX_Next                       : ARRAY[0..7] OF REAL;       (* State propagation vector x[k+1] *)
    vecU                            : ARRAY[0..2] OF REAL;       (* Input vector: [Zrake_cmd, Wrake_cmd, Vrunoff_cmd] *)
    vecY_Pred                       : ARRAY[0..3] OF REAL;       (* Predicted measurement vector: [dP, Qwort, Turb, Plato] *)
    vecY_Meas                       : ARRAY[0..3] OF REAL;       (* Voted measured output vector *)
    vecY_Innov                      : ARRAY[0..3] OF REAL;       (* Innovation error (y_meas - y_pred) *)

    (* --- First-Principles Darcy Law & Porous Bed Physical Constants --- *)
    rPhys_FalseBottomArea_m2        : REAL := 45.36;(* Lauter tun nominal slotted false bottom area (7.6m dia) [m2] *)
    rPhys_NominalBedHeight_m        : REAL := 0.420;(* Settled spent grain bed nominal cake thickness [m] *)
    rPhys_GrainDensity_kgm3         : REAL := 1065.0;(* Wet spent grain slurry nominal density [kg/m3] *)
    rPhys_Gravity_ms2               : REAL := 9.80665;(* Standard gravitational acceleration constant [m/s2] *)
    rPhys_Permeability_K0_m2        : REAL := 1.85E-11;(* Baseline uncompacted grain bed Darcy permeability [m2] *)
    rPhys_CakeCompress_Alpha0       : REAL := 2.45E+9; (* Baseline specific cake resistance alpha_0 [m/kg] *)
    rPhys_CompressibilityFactor_n   : REAL := 0.620;(* Empirical cake compressibility index n (0.4..0.8) [-] *)
    rPhys_BedPorosity_Eps0          : REAL := 0.440;(* Natural uncompacted settled bed initial void fraction [-] *)
    rPhys_CompressCoeff_mbar        : REAL := 0.0165;(* Cake volume compaction coefficient per mbar [1/mbar] *)
    rPhys_RakeShearEfficiency       : REAL := 0.0480;(* Porosity restoration gain per rpm of cutting knives [-] *)

    (* --- Enzyme Thermal Deactivation Kinetics (Arrhenius Parameters) --- *)
    rEnz_AlphaAmylase_A             : REAL := 1.85E+14;(* Frequency factor for alpha-amylase denaturation [1/s] *)
    rEnz_AlphaAmylase_Ea            : REAL := 95200.0; (* Activation energy for alpha-amylase thermal kill [J/mol] *)
    rEnz_BetaAmylase_A              : REAL := 4.20E+16;(* Frequency factor for beta-amylase denaturation [1/s] *)
    rEnz_BetaAmylase_Ea             : REAL := 108500.0;(* Activation energy for beta-amylase thermal kill [J/mol] *)
    rPhys_GasConstant_R             : REAL := 8.31446; (* Ideal universal gas constant [J/(mol*K)] *)
    rEnz_AlphaAmylase_Activity_pct  : REAL := 100.0;   (* Residual active alpha-amylase fraction [0.0..100.0 %] *)
    rEnz_BetaAmylase_Activity_pct   : REAL := 100.0;   (* Residual active beta-amylase fraction [0.0..100.0 %] *)

    (* --- Extract Gravity Mass Balance & Dilution Constants --- *)
    rExtract_FirstWortTarget_Plato  : REAL := 18.5; (* High-gravity first wort nominal concentration [Plato] *)
    rExtract_Current_Plato_Model    : REAL := 18.5; (* Observer estimated current extract gravity [Plato] *)
    rExtract_TotalSolubleMalt_kg    : REAL := 9250.0;(* Total malt soluble extract mass in 500 hl brew [kg] *)
    rExtract_ExtractedMalt_kg       : REAL := 0.0;  (* Cumulative sugar mass extracted to kettle [kg] *)
    rExtract_ResidualMalt_kg        : REAL := 9250.0;(* Remaining unextracted sugar mass in bed [kg] *)

    (* --- Receding-Horizon MPC: Horizon N=8 Matrices & Trajectories --- *)
    rMPC_Weight_Q                   : ARRAY[0..7] OF REAL; (* Diagonal state penalty matrix Q (8) [-] *)
    rMPC_Weight_R                   : ARRAY[0..2] OF REAL; (* Diagonal actuator penalty matrix R (3) [-] *)
    rMPC_Weight_P                   : ARRAY[0..7] OF REAL; (* Diagonal terminal state penalty matrix P (8) [-] *)
    rMPC_StateRef                   : ARRAY[0..7] OF REAL; (* State reference trajectory setpoints *)
    rMPC_InputRef                   : ARRAY[0..2] OF REAL; (* Actuator nominal operating point references *)
    rMPC_StatePred                  : ARRAY[0..8, 0..7] OF REAL; (* Forward predicted state trajectory [0..N, 0..nx-1] *)
    rMPC_ControlPred                : ARRAY[0..7, 0..2] OF REAL; (* Predicted control sequence [0..N-1, 0..nu-1] *)
    rMPC_CostateLambda              : ARRAY[0..8, 0..7] OF REAL; (* Adjoint backward costate recursion [0..N, 0..nx-1] *)
    rMPC_GradU                      : ARRAY[0..7, 0..2] OF REAL; (* Unrolled control gradient matrix [0..N-1, 0..nu-1] *)
    rMPC_StepSize                   : REAL := 0.0035;(* Projected gradient descent learning rate alpha [-] *)
    rMPC_RakeHeight_Min_mm          : REAL := 15.0;  (* Hard minimum rake clearance above wedge wire [mm] *)
    rMPC_RakeHeight_Max_mm          : REAL := 450.0; (* Hard maximum rake vertical lift limit [mm] *)
    rMPC_RakeSpeed_Min_rpm          : REAL := 0.10;  (* Minimum non-stall rake rotation speed [rpm] *)
    rMPC_RakeSpeed_Max_rpm          : REAL := 3.80;  (* Maximum non-turbulent cutting knife speed [rpm] *)
    rMPC_ValvePos_Min_pct           : REAL := 0.0;   (* Runoff valve minimum closure [0.0 %] *)
    rMPC_ValvePos_Max_pct           : REAL := 100.0; (* Runoff valve 100% open [100.0 %] *)
    rMPC_MaxSlew_RakeHeight_mms     : REAL := 5.0;   (* Rake vertical lift maximum slew rate [mm/s] *)
    rMPC_MaxSlew_RakeSpeed_rpms     : REAL := 0.25;  (* Rake rotation maximum slew rate [rpm/s] *)
    rMPC_MaxSlew_ValvePos_pcts      : REAL := 10.0;  (* Runoff valve maximum slew rate [%/s] *)
    rMPC_LastCmd_RakeHeight_mm      : REAL := 30.0;  (* Rake height memory for slew clamping [mm] *)
    rMPC_LastCmd_RakeSpeed_rpm      : REAL := 0.50;  (* Rake speed memory for slew clamping [rpm] *)
    rMPC_LastCmd_ValvePos_pct       : REAL := 25.0;  (* Runoff valve memory for slew clamping [%] *)

    (* --- PackML 16-Stage Deterministic Production FSM Variables --- *)
    iPackML_PrevState               : INT := 0;      (* Previous scan PackML state index [-] *)
    bPackML_StateEntryPulse         : BOOL := FALSE; (* Single-scan pulse upon transition into state [-] *)
    udiPackML_StateTimer_ms         : UDINT := 0;    (* State active dwell chronometer [ms] *)
    iPackML_SubState                : INT := 0;      (* Internal state operation step sequencer [-] *)
    bPackML_TransitionTrigger       : BOOL := FALSE; (* Handshake flag to trigger next sequential state [-] *)
    rPackML_MashTransferred_hl      : REAL := 0.0;   (* Total mash volume pumped in state 3 [hl] *)
    rPackML_FoundationWater_hl      : REAL := 0.0;   (* Total deaerated foundation water filled [hl] *)
    udiPackML_SettlingElapsed_ms    : UDINT := 0;    (* Grain bed natural settling timer in state 4 [ms] *)
    rPackML_VorlaufVolume_hl        : REAL := 0.0;   (* Total volume recirculated in state 5 [hl] *)
    iPackML_CuttingPassNumber       : INT := 1;      (* Active rake knife spiral cutting pass (1..4) [-] *)
    rPackML_SpentGrainEjected_pct   : REAL := 0.0;   (* Estimated percentage of discharged spent grain [%] *)
    udiPackML_CIP_Timer_ms          : UDINT := 0;    (* Active CIP cleaning phase timer [ms] *)
    iPackML_CIP_StepIndex           : INT := 0;      (* 5-step CIP phase index (Pre, Caustic, Inter, Acid, Final) [-] *)

    (* --- ANSI/ISA-18.2 Multi-Tier Process Alarm Internal Variables --- *)
    (* Trip Points & Deadbands *)
    rAlmSP_Bed_DiffPress_HH_mbar    : REAL := 45.0;  (* Bed dP High-High emergency trip setpoint [mbar] *)
    rAlmSP_Bed_DiffPress_H_mbar     : REAL := 35.0;  (* Bed dP High warning setpoint [mbar] *)
    rAlmDB_Bed_DiffPress_mbar       : REAL := 2.00;  (* Bed dP hysteresis deadband [mbar] *)
    rAlmSP_Turbidity_HH_EBC         : REAL := 50.0;  (* Wort turbidity High-High divert setpoint [EBC] *)
    rAlmSP_Turbidity_H_EBC          : REAL := 25.0;  (* Wort turbidity High warning setpoint [EBC] *)
    rAlmDB_Turbidity_EBC            : REAL := 2.50;  (* Wort turbidity hysteresis deadband [EBC] *)
    rAlmSP_SpargeTemp_HH_degC       : REAL := 80.5;  (* Sparge water High-High tannin extraction trip [deg C] *)
    rAlmSP_SpargeTemp_LL_degC       : REAL := 74.0;  (* Sparge water Low-Low viscosity penalty alarm [deg C] *)
    rAlmDB_SpargeTemp_degC          : REAL := 0.30;  (* Sparge temperature hysteresis deadband [deg C] *)
    rAlmSP_RakeTorque_HH_Nm         : REAL := 450.0; (* Rake knife High-High anti-torque trip limit [Nm] *)
    rAlmSP_RakeTorque_H_Nm          : REAL := 380.0; (* Rake knife High torque warning limit [Nm] *)
    rAlmDB_RakeTorque_Nm            : REAL := 15.0;  (* Rake torque hysteresis deadband [Nm] *)
    rAlmSP_MashPumpTorque_HH_Nm     : REAL := 125.0; (* Mash infeed pump High-High cavitation/jam trip [Nm] *)
    rAlmSP_RunoffLowFlow_LL_hlh     : REAL := 15.0;  (* Wort runoff Low-Low pump dry run limit [hl/h] *)
    rAlmDB_RunoffFlow_hlh           : REAL := 5.0;   (* Wort runoff flow hysteresis deadband [hl/h] *)

    (* Debounce Timers [ms] *)
    udiAlmDebounce_Bed_DP_HH_ms     : UDINT := 0;    (* dP HH debounce chronometer [ms] *)
    udiAlmDebounce_Bed_DP_H_ms      : UDINT := 0;    (* dP H debounce chronometer [ms] *)
    udiAlmDebounce_Turb_HH_ms       : UDINT := 0;    (* Turbidity HH debounce chronometer [ms] *)
    udiAlmDebounce_Turb_H_ms        : UDINT := 0;    (* Turbidity H debounce chronometer [ms] *)
    udiAlmDebounce_Temp_HH_ms       : UDINT := 0;    (* Sparge Temp HH debounce chronometer [ms] *)
    udiAlmDebounce_Temp_LL_ms       : UDINT := 0;    (* Sparge Temp LL debounce chronometer [ms] *)
    udiAlmDebounce_RakeTorq_HH_ms   : UDINT := 0;    (* Rake torque HH debounce chronometer [ms] *)
    udiAlmDebounce_RakeTorq_H_ms    : UDINT := 0;    (* Rake torque H debounce chronometer [ms] *)
    udiAlmDebounce_MashTorq_HH_ms   : UDINT := 0;    (* Mash pump torque HH debounce chronometer [ms] *)
    udiAlmDebounce_Runoff_LL_ms     : UDINT := 0;    (* Low runoff flow LL debounce chronometer [ms] *)
    udiAlmDebounce_DoorLeak_ms      : UDINT := 0;    (* Spent grain door seal leak debounce [ms] *)
    udiAlmDebounce_ScreenBlind_ms   : UDINT := 0;    (* False bottom blinding index debounce [ms] *)
    udiAlmDebounce_KettleOver_ms    : UDINT := 0;    (* Kettle overfill permissive debounce [ms] *)
    udiAlmDebounce_SiloFull_ms      : UDINT := 0;    (* Spent grain silo high level debounce [ms] *)
    udiAlmDebounce_TMR_Discrep_ms   : UDINT := 0;    (* Sensor discrepancy debounce chronometer [ms] *)
    udiAlmDebounce_SafetyPL_e_ms    : UDINT := 0;    (* Safety circuit trip debounce chronometer [ms] *)

    (* Active, Latched & Acknowledged Flags *)
    bAlmActive_Bed_DP_HH            : BOOL := FALSE; (* Bed differential pressure HH alarm active [-] *)
    bAlmLatched_Bed_DP_HH           : BOOL := FALSE; (* Bed differential pressure HH alarm latched [-] *)
    bAlmActive_Bed_DP_H             : BOOL := FALSE; (* Bed differential pressure H warning active [-] *)
    bAlmLatched_Bed_DP_H            : BOOL := FALSE; (* Bed differential pressure H warning latched [-] *)
    bAlmActive_Turb_HH              : BOOL := FALSE; (* Wort turbidity HH alarm active [-] *)
    bAlmLatched_Turb_HH             : BOOL := FALSE; (* Wort turbidity HH alarm latched [-] *)
    bAlmActive_Turb_H               : BOOL := FALSE; (* Wort turbidity H warning active [-] *)
    bAlmLatched_Turb_H              : BOOL := FALSE; (* Wort turbidity H warning latched [-] *)
    bAlmActive_Temp_HH              : BOOL := FALSE; (* Sparge water temperature HH alarm active [-] *)
    bAlmLatched_Temp_HH             : BOOL := FALSE; (* Sparge water temperature HH alarm latched [-] *)
    bAlmActive_Temp_LL              : BOOL := FALSE; (* Sparge water temperature LL alarm active [-] *)
    bAlmLatched_Temp_LL             : BOOL := FALSE; (* Sparge water temperature LL alarm latched [-] *)
    bAlmActive_RakeTorq_HH          : BOOL := FALSE; (* Rake torque HH anti-torque trip active [-] *)
    bAlmLatched_RakeTorq_HH         : BOOL := FALSE; (* Rake torque HH anti-torque trip latched [-] *)
    bAlmActive_RakeTorq_H           : BOOL := FALSE; (* Rake torque H warning active [-] *)
    bAlmLatched_RakeTorq_H          : BOOL := FALSE; (* Rake torque H warning latched [-] *)
    bAlmActive_MashTorq_HH          : BOOL := FALSE; (* Mash pump torque HH trip active [-] *)
    bAlmLatched_MashTorq_HH         : BOOL := FALSE; (* Mash pump torque HH trip latched [-] *)
    bAlmActive_Runoff_LL            : BOOL := FALSE; (* Wort runoff flow LL alarm active [-] *)
    bAlmLatched_Runoff_LL           : BOOL := FALSE; (* Wort runoff flow LL alarm latched [-] *)
    bAlmActive_DoorLeak             : BOOL := FALSE; (* Spent grain door seal pressure loss alarm [-] *)
    bAlmLatched_DoorLeak            : BOOL := FALSE; (* Spent grain door seal pressure loss latched [-] *)
    bAlmActive_ScreenBlind          : BOOL := FALSE; (* False bottom screen severe blinding alarm [-] *)
    bAlmLatched_ScreenBlind         : BOOL := FALSE; (* False bottom screen severe blinding latched [-] *)
    bAlmActive_KettleOver           : BOOL := FALSE; (* Boil kettle overfill permissive lost alarm [-] *)
    bAlmLatched_KettleOver          : BOOL := FALSE; (* Boil kettle overfill permissive lost latched [-] *)
    bAlmActive_SiloFull             : BOOL := FALSE; (* Spent grain external silo high level alarm [-] *)
    bAlmLatched_SiloFull            : BOOL := FALSE; (* Spent grain external silo high level latched [-] *)
    bAlmActive_TMR_Discrep          : BOOL := FALSE; (* Sensor triad discrepancy warning active [-] *)
    bAlmLatched_TMR_Discrep         : BOOL := FALSE; (* Sensor triad discrepancy warning latched [-] *)
    bAlmActive_SafetyPL_e           : BOOL := FALSE; (* ISO 13849-1 Cat 4 PL e safety circuit trip [-] *)
    bAlmLatched_SafetyPL_e          : BOOL := FALSE; (* ISO 13849-1 Cat 4 PL e safety circuit latched [-] *)
    dwFirstOutCaptureID             : DWORD := 16#00000000; (* Timestamped first-out alarm identification code [-] *)

    (* --- ISO 13849-1 Category 4 PL e Safety System Variables --- *)
    udiSafetyDiscrepTimer_Manway_ms : UDINT := 0;    (* Dual manway switch cross-monitoring timer [ms] *)
    udiSafetyDiscrepTimer_Shear_ms  : UDINT := 0;    (* Shear pin dual channel cross-monitoring timer [ms] *)
    udiSafetyDiscrepTimer_Curtain_ms: UDINT := 0;    (* Light curtain dual channel cross-monitoring timer [ms] *)
    bSafetyManwayTripped            : BOOL := FALSE; (* Vessel manway open interlock tripped [-] *)
    bSafetyShearPinBroken           : BOOL := FALSE; (* Mechanical anti-torque shear pin sheared [-] *)
    bSafetyLightCurtainBroken       : BOOL := FALSE; (* Spent grain chute optical barrier interrupted [-] *)
    bSafetyEStopTripped             : BOOL := FALSE; (* Emergency stop dual-channel circuit open [-] *)
    bSafetySTO_RakeInverter_Engaged : BOOL := FALSE; (* Safe Torque Off active on rake planetary servo [-] *)
    bSafetyMasterLockoutLatch       : BOOL := FALSE; (* Hard latch preventing restarts until hardware reset [-] *)

    (* --- Statistical Process Control (SPC) Rolling History Buffers --- *)
    arrTurbidityHistory             : ARRAY[0..31] OF REAL; (* FIFO buffer of 32 recent wort turbidity samples [EBC] *)
    arrExtractYieldHistory          : ARRAY[0..31] OF REAL; (* FIFO buffer of 32 recent extract recovery samples [%] *)
    iSPCSampleIndex                 : INT := 0;      (* Circular ring buffer write pointer (0..31) [-] *)
    udiSPCSampleInterval_ms         : UDINT := 0;    (* Sub-sampling decimation chronometer [ms] *)
    rSPCSum_Turb                    : REAL := 0.0;   (* Running sum of turbidity samples [EBC] *)
    rSPCSumSq_Turb                  : REAL := 0.0;   (* Running sum of squared turbidity samples [EBC2] *)
    rSPCMean_Turb                   : REAL := 0.0;   (* Sample arithmetic mean of wort turbidity [EBC] *)
    rSPCVar_Turb                    : REAL := 0.0;   (* Sample variance of wort turbidity [EBC2] *)
    rSPCStdDev_Turb                 : REAL := 0.0;   (* Sample standard deviation sigma of turbidity [EBC] *)
    rSPC_USL_Turb                   : REAL := 20.0;  (* Upper specification limit for wort clarity [EBC] *)
    rSPC_Target_Turb                : REAL := 8.0;   (* Target nominal process mean for wort clarity [EBC] *)
    rSPCSum_Yield                   : REAL := 0.0;   (* Running sum of extract recovery samples [%] *)
    rSPCSumSq_Yield                 : REAL := 0.0;   (* Running sum of squared extract yield [%2] *)
    rSPCMean_Yield                  : REAL := 0.0;   (* Sample arithmetic mean of extract recovery [%] *)
    rSPCVar_Yield                   : REAL := 0.0;   (* Sample variance of extract recovery [%2] *)
    rSPCStdDev_Yield                : REAL := 0.0;   (* Sample standard deviation sigma of extract yield [%] *)
    rSPC_LSL_Yield                  : REAL := 94.0;  (* Lower specification limit for brewhouse yield [%] *)
    rSPC_Target_Yield               : REAL := 97.5;  (* Target nominal process extract recovery yield [%] *)
END_VAR


(* ================================================================================================= *)
(* PHASE 0: FIRST-SCAN COLD START INITIALIZATION & PARAMETER REHYDRATION                            *)
(* ================================================================================================= *)
IF NOT bColdStartInitialized THEN
    (* --- Controller Scan Delta Time Initialization --- *)
    IF rSampling_Period_sec > 0.0001 AND rSampling_Period_sec < 0.100 THEN
        rDeltaTime_sec := rSampling_Period_sec;
    ELSE
        rDeltaTime_sec := 0.001; (* Default 1 millisecond task scan [s] *)
    END_IF;

    (* --- Discrete State-Space Matrix A (8x8) Initialization --- *)
    (* States: x0=dP [mbar], x1=Porosity eps [-], x2=Qwort [hl/h], x3=Turbidity [EBC], *)
    (*         x4=Plato [degP], x5=Tbed [degC], x6=Rrake [Nm], x7=EnzymeAct [%]       *)
    matA[0, 0] := 0.9850;
    matA[0, 1] := -12.4500;
    matA[0, 2] := 0.0152;
    matA[0, 3] := 0.0000;
    matA[0, 4] := 0.0085;
    matA[0, 5] := 0.0021;
    matA[0, 6] := 0.0015;
    matA[0, 7] := 0.0000;
    matA[1, 0] := -0.0018;
    matA[1, 1] := 0.9620;
    matA[1, 2] := -0.0008;
    matA[1, 3] := 0.0000;
    matA[1, 4] := -0.0005;
    matA[1, 5] := 0.0001;
    matA[1, 6] := 0.0024;
    matA[1, 7] := 0.0000;
    matA[2, 0] := 0.1420;
    matA[2, 1] := 24.8000;
    matA[2, 2] := 0.9450;
    matA[2, 3] := -0.0120;
    matA[2, 4] := -0.0250;
    matA[2, 5] := 0.0350;
    matA[2, 6] := -0.0080;
    matA[2, 7] := 0.0000;
    matA[3, 0] := 0.0850;
    matA[3, 1] := -8.2000;
    matA[3, 2] := 0.0450;
    matA[3, 3] := 0.9250;
    matA[3, 4] := 0.0180;
    matA[3, 5] := 0.0000;
    matA[3, 6] := 0.0550;
    matA[3, 7] := 0.0000;
    matA[4, 0] := -0.0020;
    matA[4, 1] := 0.0000;
    matA[4, 2] := -0.0185;
    matA[4, 3] := 0.0000;
    matA[4, 4] := 0.9920;
    matA[4, 5] := -0.0010;
    matA[4, 6] := 0.0000;
    matA[4, 7] := 0.0005;
    matA[5, 0] := 0.0000;
    matA[5, 1] := 0.0000;
    matA[5, 2] := 0.0012;
    matA[5, 3] := 0.0000;
    matA[5, 4] := 0.0000;
    matA[5, 5] := 0.9880;
    matA[5, 6] := 0.0000;
    matA[5, 7] := 0.0000;
    matA[6, 0] := 0.1250;
    matA[6, 1] := -4.5000;
    matA[6, 2] := 0.0000;
    matA[6, 3] := 0.0000;
    matA[6, 4] := 0.0120;
    matA[6, 5] := -0.0150;
    matA[6, 6] := 0.9500;
    matA[6, 7] := 0.0000;
    matA[7, 0] := 0.0000;
    matA[7, 1] := 0.0000;
    matA[7, 2] := 0.0000;
    matA[7, 3] := 0.0000;
    matA[7, 4] := 0.0000;
    matA[7, 5] := -0.0285;
    matA[7, 6] := 0.0000;
    matA[7, 7] := 0.9985;

    (* --- Discrete Input Coupling Matrix B (8x3) Initialization --- *)
    matB[0, 0] := -0.0450;
    matB[0, 1] := -1.8500;
    matB[0, 2] := 0.1850;
    matB[1, 0] := 0.0012;
    matB[1, 1] := 0.0480;
    matB[1, 2] := -0.0035;
    matB[2, 0] := 0.0850;
    matB[2, 1] := 3.2500;
    matB[2, 2] := 1.4500;
    matB[3, 0] := 0.0150;
    matB[3, 1] := 1.1200;
    matB[3, 2] := 0.3500;
    matB[4, 0] := 0.0000;
    matB[4, 1] := 0.0000;
    matB[4, 2] := -0.0850;
    matB[5, 0] := 0.0000;
    matB[5, 1] := 0.0000;
    matB[5, 2] := 0.0000;
    matB[6, 0] := 0.3500;
    matB[6, 1] := 8.5000;
    matB[6, 2] := 0.0000;
    matB[7, 0] := 0.0000;
    matB[7, 1] := 0.0000;
    matB[7, 2] := 0.0000;

    (* --- Discrete Output Measurement Matrix C (4x8) Initialization --- *)
    matC[0, 0] := 1.0000;
    matC[0, 1] := 0.0000;
    matC[0, 2] := 0.0000;
    matC[0, 3] := 0.0000;
    matC[0, 4] := 0.0000;
    matC[0, 5] := 0.0000;
    matC[0, 6] := 0.0000;
    matC[0, 7] := 0.0000;
    matC[1, 0] := 0.0000;
    matC[1, 1] := 0.0000;
    matC[1, 2] := 1.0000;
    matC[1, 3] := 0.0000;
    matC[1, 4] := 0.0000;
    matC[1, 5] := 0.0000;
    matC[1, 6] := 0.0000;
    matC[1, 7] := 0.0000;
    matC[2, 0] := 0.0000;
    matC[2, 1] := 0.0000;
    matC[2, 2] := 0.0000;
    matC[2, 3] := 1.0000;
    matC[2, 4] := 0.0000;
    matC[2, 5] := 0.0000;
    matC[2, 6] := 0.0000;
    matC[2, 7] := 0.0000;
    matC[3, 0] := 0.0000;
    matC[3, 1] := 0.0000;
    matC[3, 2] := 0.0000;
    matC[3, 3] := 0.0000;
    matC[3, 4] := 1.0000;
    matC[3, 5] := 0.0000;
    matC[3, 6] := 0.0000;
    matC[3, 7] := 0.0000;

    (* --- Discrete Feedthrough Matrix D (4x3) Initialization --- *)
    matD[0, 0] := 0.0000;
    matD[0, 1] := 0.0000;
    matD[0, 2] := 0.0000;
    matD[1, 0] := 0.0000;
    matD[1, 1] := 0.0000;
    matD[1, 2] := 0.0000;
    matD[2, 0] := 0.0000;
    matD[2, 1] := 0.0000;
    matD[2, 2] := 0.0000;
    matD[3, 0] := 0.0000;
    matD[3, 1] := 0.0000;
    matD[3, 2] := 0.0000;

    (* --- Observer Kalman Estimator Gain Matrix L (8x4) Initialization --- *)
    matL[0, 0] := 0.2450;
    matL[0, 1] := 0.0120;
    matL[0, 2] := 0.0050;
    matL[0, 3] := 0.0010;
    matL[1, 0] := -0.0180;
    matL[1, 1] := 0.0350;
    matL[1, 2] := -0.0020;
    matL[1, 3] := 0.0000;
    matL[2, 0] := 0.0250;
    matL[2, 1] := 0.3850;
    matL[2, 2] := 0.0150;
    matL[2, 3] := -0.0080;
    matL[3, 0] := 0.0120;
    matL[3, 1] := 0.0250;
    matL[3, 2] := 0.3120;
    matL[3, 3] := 0.0000;
    matL[4, 0] := -0.0010;
    matL[4, 1] := -0.0150;
    matL[4, 2] := 0.0000;
    matL[4, 3] := 0.2850;
    matL[5, 0] := 0.0000;
    matL[5, 1] := 0.0050;
    matL[5, 2] := 0.0000;
    matL[5, 3] := 0.0020;
    matL[6, 0] := 0.0450;
    matL[6, 1] := 0.0180;
    matL[6, 2] := 0.0120;
    matL[6, 3] := 0.0000;
    matL[7, 0] := 0.0000;
    matL[7, 1] := 0.0000;
    matL[7, 2] := 0.0000;
    matL[7, 3] := 0.0050;

    (* --- Initial Cyber-Physical State Vector vecX --- *)
    vecX[0] := 5.0000;
    vecX_Next[0] := 5.0000;
    vecX[1] := 0.4400;
    vecX_Next[1] := 0.4400;
    vecX[2] := 0.0000;
    vecX_Next[2] := 0.0000;
    vecX[3] := 25.0000;
    vecX_Next[3] := 25.0000;
    vecX[4] := 18.5000;
    vecX_Next[4] := 18.5000;
    vecX[5] := 76.5000;
    vecX_Next[5] := 76.5000;
    vecX[6] := 50.0000;
    vecX_Next[6] := 50.0000;
    vecX[7] := 100.0000;
    vecX_Next[7] := 100.0000;

    (* --- Model Predictive Control Quadratic Cost Weights Q, R, P --- *)
    rMPC_Weight_Q[0] := 3.50;
    rMPC_Weight_Q[1] := 15.00;
    rMPC_Weight_Q[2] := 2.80;
    rMPC_Weight_Q[3] := 4.20;
    rMPC_Weight_Q[4] := 1.50;
    rMPC_Weight_Q[5] := 0.10;
    rMPC_Weight_Q[6] := 0.80;
    rMPC_Weight_Q[7] := 0.05;

    rMPC_Weight_R[0] := 0.45;
    rMPC_Weight_R[1] := 1.80;
    rMPC_Weight_R[2] := 0.15;

    rMPC_Weight_P[0] := 7.00;
    rMPC_Weight_P[1] := 30.00;
    rMPC_Weight_P[2] := 5.60;
    rMPC_Weight_P[3] := 8.40;
    rMPC_Weight_P[4] := 3.00;
    rMPC_Weight_P[5] := 0.20;
    rMPC_Weight_P[6] := 1.60;
    rMPC_Weight_P[7] := 0.10;

    (* --- MPC State and Input Reference Setpoints --- *)
    rMPC_StateRef[0] := 22.00;
    rMPC_StateRef[1] := 0.38;
    rMPC_StateRef[2] := 150.00;
    rMPC_StateRef[3] := 8.00;
    rMPC_StateRef[4] := 16.50;
    rMPC_StateRef[5] := 78.00;
    rMPC_StateRef[6] := 120.00;
    rMPC_StateRef[7] := 92.00;

    rMPC_InputRef[0] := 50.00;
    rMPC_InputRef[1] := 1.20;
    rMPC_InputRef[2] := 65.00;

    (* --- MPC Predicted State and Control Trajectory Initialization --- *)
    rMPC_StatePred[0, 0] := 22.00;
    rMPC_CostateLambda[0, 0] := 0.0;
    rMPC_StatePred[0, 1] := 0.38;
    rMPC_CostateLambda[0, 1] := 0.0;
    rMPC_StatePred[0, 2] := 150.00;
    rMPC_CostateLambda[0, 2] := 0.0;
    rMPC_StatePred[0, 3] := 8.00;
    rMPC_CostateLambda[0, 3] := 0.0;
    rMPC_StatePred[0, 4] := 16.50;
    rMPC_CostateLambda[0, 4] := 0.0;
    rMPC_StatePred[0, 5] := 78.00;
    rMPC_CostateLambda[0, 5] := 0.0;
    rMPC_StatePred[0, 6] := 120.00;
    rMPC_CostateLambda[0, 6] := 0.0;
    rMPC_StatePred[0, 7] := 92.00;
    rMPC_CostateLambda[0, 7] := 0.0;
    rMPC_StatePred[1, 0] := 22.00;
    rMPC_CostateLambda[1, 0] := 0.0;
    rMPC_StatePred[1, 1] := 0.38;
    rMPC_CostateLambda[1, 1] := 0.0;
    rMPC_StatePred[1, 2] := 150.00;
    rMPC_CostateLambda[1, 2] := 0.0;
    rMPC_StatePred[1, 3] := 8.00;
    rMPC_CostateLambda[1, 3] := 0.0;
    rMPC_StatePred[1, 4] := 16.50;
    rMPC_CostateLambda[1, 4] := 0.0;
    rMPC_StatePred[1, 5] := 78.00;
    rMPC_CostateLambda[1, 5] := 0.0;
    rMPC_StatePred[1, 6] := 120.00;
    rMPC_CostateLambda[1, 6] := 0.0;
    rMPC_StatePred[1, 7] := 92.00;
    rMPC_CostateLambda[1, 7] := 0.0;
    rMPC_StatePred[2, 0] := 22.00;
    rMPC_CostateLambda[2, 0] := 0.0;
    rMPC_StatePred[2, 1] := 0.38;
    rMPC_CostateLambda[2, 1] := 0.0;
    rMPC_StatePred[2, 2] := 150.00;
    rMPC_CostateLambda[2, 2] := 0.0;
    rMPC_StatePred[2, 3] := 8.00;
    rMPC_CostateLambda[2, 3] := 0.0;
    rMPC_StatePred[2, 4] := 16.50;
    rMPC_CostateLambda[2, 4] := 0.0;
    rMPC_StatePred[2, 5] := 78.00;
    rMPC_CostateLambda[2, 5] := 0.0;
    rMPC_StatePred[2, 6] := 120.00;
    rMPC_CostateLambda[2, 6] := 0.0;
    rMPC_StatePred[2, 7] := 92.00;
    rMPC_CostateLambda[2, 7] := 0.0;
    rMPC_StatePred[3, 0] := 22.00;
    rMPC_CostateLambda[3, 0] := 0.0;
    rMPC_StatePred[3, 1] := 0.38;
    rMPC_CostateLambda[3, 1] := 0.0;
    rMPC_StatePred[3, 2] := 150.00;
    rMPC_CostateLambda[3, 2] := 0.0;
    rMPC_StatePred[3, 3] := 8.00;
    rMPC_CostateLambda[3, 3] := 0.0;
    rMPC_StatePred[3, 4] := 16.50;
    rMPC_CostateLambda[3, 4] := 0.0;
    rMPC_StatePred[3, 5] := 78.00;
    rMPC_CostateLambda[3, 5] := 0.0;
    rMPC_StatePred[3, 6] := 120.00;
    rMPC_CostateLambda[3, 6] := 0.0;
    rMPC_StatePred[3, 7] := 92.00;
    rMPC_CostateLambda[3, 7] := 0.0;
    rMPC_StatePred[4, 0] := 22.00;
    rMPC_CostateLambda[4, 0] := 0.0;
    rMPC_StatePred[4, 1] := 0.38;
    rMPC_CostateLambda[4, 1] := 0.0;
    rMPC_StatePred[4, 2] := 150.00;
    rMPC_CostateLambda[4, 2] := 0.0;
    rMPC_StatePred[4, 3] := 8.00;
    rMPC_CostateLambda[4, 3] := 0.0;
    rMPC_StatePred[4, 4] := 16.50;
    rMPC_CostateLambda[4, 4] := 0.0;
    rMPC_StatePred[4, 5] := 78.00;
    rMPC_CostateLambda[4, 5] := 0.0;
    rMPC_StatePred[4, 6] := 120.00;
    rMPC_CostateLambda[4, 6] := 0.0;
    rMPC_StatePred[4, 7] := 92.00;
    rMPC_CostateLambda[4, 7] := 0.0;
    rMPC_StatePred[5, 0] := 22.00;
    rMPC_CostateLambda[5, 0] := 0.0;
    rMPC_StatePred[5, 1] := 0.38;
    rMPC_CostateLambda[5, 1] := 0.0;
    rMPC_StatePred[5, 2] := 150.00;
    rMPC_CostateLambda[5, 2] := 0.0;
    rMPC_StatePred[5, 3] := 8.00;
    rMPC_CostateLambda[5, 3] := 0.0;
    rMPC_StatePred[5, 4] := 16.50;
    rMPC_CostateLambda[5, 4] := 0.0;
    rMPC_StatePred[5, 5] := 78.00;
    rMPC_CostateLambda[5, 5] := 0.0;
    rMPC_StatePred[5, 6] := 120.00;
    rMPC_CostateLambda[5, 6] := 0.0;
    rMPC_StatePred[5, 7] := 92.00;
    rMPC_CostateLambda[5, 7] := 0.0;
    rMPC_StatePred[6, 0] := 22.00;
    rMPC_CostateLambda[6, 0] := 0.0;
    rMPC_StatePred[6, 1] := 0.38;
    rMPC_CostateLambda[6, 1] := 0.0;
    rMPC_StatePred[6, 2] := 150.00;
    rMPC_CostateLambda[6, 2] := 0.0;
    rMPC_StatePred[6, 3] := 8.00;
    rMPC_CostateLambda[6, 3] := 0.0;
    rMPC_StatePred[6, 4] := 16.50;
    rMPC_CostateLambda[6, 4] := 0.0;
    rMPC_StatePred[6, 5] := 78.00;
    rMPC_CostateLambda[6, 5] := 0.0;
    rMPC_StatePred[6, 6] := 120.00;
    rMPC_CostateLambda[6, 6] := 0.0;
    rMPC_StatePred[6, 7] := 92.00;
    rMPC_CostateLambda[6, 7] := 0.0;
    rMPC_StatePred[7, 0] := 22.00;
    rMPC_CostateLambda[7, 0] := 0.0;
    rMPC_StatePred[7, 1] := 0.38;
    rMPC_CostateLambda[7, 1] := 0.0;
    rMPC_StatePred[7, 2] := 150.00;
    rMPC_CostateLambda[7, 2] := 0.0;
    rMPC_StatePred[7, 3] := 8.00;
    rMPC_CostateLambda[7, 3] := 0.0;
    rMPC_StatePred[7, 4] := 16.50;
    rMPC_CostateLambda[7, 4] := 0.0;
    rMPC_StatePred[7, 5] := 78.00;
    rMPC_CostateLambda[7, 5] := 0.0;
    rMPC_StatePred[7, 6] := 120.00;
    rMPC_CostateLambda[7, 6] := 0.0;
    rMPC_StatePred[7, 7] := 92.00;
    rMPC_CostateLambda[7, 7] := 0.0;
    rMPC_StatePred[8, 0] := 22.00;
    rMPC_CostateLambda[8, 0] := 0.0;
    rMPC_StatePred[8, 1] := 0.38;
    rMPC_CostateLambda[8, 1] := 0.0;
    rMPC_StatePred[8, 2] := 150.00;
    rMPC_CostateLambda[8, 2] := 0.0;
    rMPC_StatePred[8, 3] := 8.00;
    rMPC_CostateLambda[8, 3] := 0.0;
    rMPC_StatePred[8, 4] := 16.50;
    rMPC_CostateLambda[8, 4] := 0.0;
    rMPC_StatePred[8, 5] := 78.00;
    rMPC_CostateLambda[8, 5] := 0.0;
    rMPC_StatePred[8, 6] := 120.00;
    rMPC_CostateLambda[8, 6] := 0.0;
    rMPC_StatePred[8, 7] := 92.00;
    rMPC_CostateLambda[8, 7] := 0.0;

    rMPC_ControlPred[0, 0] := 50.00;
    rMPC_GradU[0, 0] := 0.0;
    rMPC_ControlPred[0, 1] := 1.20;
    rMPC_GradU[0, 1] := 0.0;
    rMPC_ControlPred[0, 2] := 65.00;
    rMPC_GradU[0, 2] := 0.0;
    rMPC_ControlPred[1, 0] := 50.00;
    rMPC_GradU[1, 0] := 0.0;
    rMPC_ControlPred[1, 1] := 1.20;
    rMPC_GradU[1, 1] := 0.0;
    rMPC_ControlPred[1, 2] := 65.00;
    rMPC_GradU[1, 2] := 0.0;
    rMPC_ControlPred[2, 0] := 50.00;
    rMPC_GradU[2, 0] := 0.0;
    rMPC_ControlPred[2, 1] := 1.20;
    rMPC_GradU[2, 1] := 0.0;
    rMPC_ControlPred[2, 2] := 65.00;
    rMPC_GradU[2, 2] := 0.0;
    rMPC_ControlPred[3, 0] := 50.00;
    rMPC_GradU[3, 0] := 0.0;
    rMPC_ControlPred[3, 1] := 1.20;
    rMPC_GradU[3, 1] := 0.0;
    rMPC_ControlPred[3, 2] := 65.00;
    rMPC_GradU[3, 2] := 0.0;
    rMPC_ControlPred[4, 0] := 50.00;
    rMPC_GradU[4, 0] := 0.0;
    rMPC_ControlPred[4, 1] := 1.20;
    rMPC_GradU[4, 1] := 0.0;
    rMPC_ControlPred[4, 2] := 65.00;
    rMPC_GradU[4, 2] := 0.0;
    rMPC_ControlPred[5, 0] := 50.00;
    rMPC_GradU[5, 0] := 0.0;
    rMPC_ControlPred[5, 1] := 1.20;
    rMPC_GradU[5, 1] := 0.0;
    rMPC_ControlPred[5, 2] := 65.00;
    rMPC_GradU[5, 2] := 0.0;
    rMPC_ControlPred[6, 0] := 50.00;
    rMPC_GradU[6, 0] := 0.0;
    rMPC_ControlPred[6, 1] := 1.20;
    rMPC_GradU[6, 1] := 0.0;
    rMPC_ControlPred[6, 2] := 65.00;
    rMPC_GradU[6, 2] := 0.0;
    rMPC_ControlPred[7, 0] := 50.00;
    rMPC_GradU[7, 0] := 0.0;
    rMPC_ControlPred[7, 1] := 1.20;
    rMPC_GradU[7, 1] := 0.0;
    rMPC_ControlPred[7, 2] := 65.00;
    rMPC_GradU[7, 2] := 0.0;

    (* --- Statistical Process Control (SPC) Ring Buffer Initialization --- *)
    arrTurbidityHistory[0] := 8.00;
    arrExtractYieldHistory[0] := 97.50;
    arrTurbidityHistory[1] := 8.00;
    arrExtractYieldHistory[1] := 97.50;
    arrTurbidityHistory[2] := 8.00;
    arrExtractYieldHistory[2] := 97.50;
    arrTurbidityHistory[3] := 8.00;
    arrExtractYieldHistory[3] := 97.50;
    arrTurbidityHistory[4] := 8.00;
    arrExtractYieldHistory[4] := 97.50;
    arrTurbidityHistory[5] := 8.00;
    arrExtractYieldHistory[5] := 97.50;
    arrTurbidityHistory[6] := 8.00;
    arrExtractYieldHistory[6] := 97.50;
    arrTurbidityHistory[7] := 8.00;
    arrExtractYieldHistory[7] := 97.50;
    arrTurbidityHistory[8] := 8.00;
    arrExtractYieldHistory[8] := 97.50;
    arrTurbidityHistory[9] := 8.00;
    arrExtractYieldHistory[9] := 97.50;
    arrTurbidityHistory[10] := 8.00;
    arrExtractYieldHistory[10] := 97.50;
    arrTurbidityHistory[11] := 8.00;
    arrExtractYieldHistory[11] := 97.50;
    arrTurbidityHistory[12] := 8.00;
    arrExtractYieldHistory[12] := 97.50;
    arrTurbidityHistory[13] := 8.00;
    arrExtractYieldHistory[13] := 97.50;
    arrTurbidityHistory[14] := 8.00;
    arrExtractYieldHistory[14] := 97.50;
    arrTurbidityHistory[15] := 8.00;
    arrExtractYieldHistory[15] := 97.50;
    arrTurbidityHistory[16] := 8.00;
    arrExtractYieldHistory[16] := 97.50;
    arrTurbidityHistory[17] := 8.00;
    arrExtractYieldHistory[17] := 97.50;
    arrTurbidityHistory[18] := 8.00;
    arrExtractYieldHistory[18] := 97.50;
    arrTurbidityHistory[19] := 8.00;
    arrExtractYieldHistory[19] := 97.50;
    arrTurbidityHistory[20] := 8.00;
    arrExtractYieldHistory[20] := 97.50;
    arrTurbidityHistory[21] := 8.00;
    arrExtractYieldHistory[21] := 97.50;
    arrTurbidityHistory[22] := 8.00;
    arrExtractYieldHistory[22] := 97.50;
    arrTurbidityHistory[23] := 8.00;
    arrExtractYieldHistory[23] := 97.50;
    arrTurbidityHistory[24] := 8.00;
    arrExtractYieldHistory[24] := 97.50;
    arrTurbidityHistory[25] := 8.00;
    arrExtractYieldHistory[25] := 97.50;
    arrTurbidityHistory[26] := 8.00;
    arrExtractYieldHistory[26] := 97.50;
    arrTurbidityHistory[27] := 8.00;
    arrExtractYieldHistory[27] := 97.50;
    arrTurbidityHistory[28] := 8.00;
    arrExtractYieldHistory[28] := 97.50;
    arrTurbidityHistory[29] := 8.00;
    arrExtractYieldHistory[29] := 97.50;
    arrTurbidityHistory[30] := 8.00;
    arrExtractYieldHistory[30] := 97.50;
    arrTurbidityHistory[31] := 8.00;
    arrExtractYieldHistory[31] := 97.50;
    iSPCSampleIndex := 0;
    udiSPCSampleInterval_ms := 0;
    rSPCSum_Turb := 256.00;    (* 32 * 8.00 *)
    rSPCSumSq_Turb := 2048.00; (* 32 * 64.00 *)
    rSPCMean_Turb := 8.00;
    rSPCVar_Turb := 0.04;
    rSPCStdDev_Turb := 0.20;
    rSPC_Cpk_Turbidity := 1.67;
    rSPCSum_Yield := 3120.00;  (* 32 * 97.50 *)
    rSPCSumSq_Yield := 304200.0; (* 32 * 9506.25 *)
    rSPCMean_Yield := 97.50;
    rSPCVar_Yield := 0.09;
    rSPCStdDev_Yield := 0.30;
    rSPC_Cpk_ExtractYield := 1.55;

    (* --- Latch Cold-Start Completed Flag --- *)
    bColdStartInitialized := TRUE;
    iCurrentPackML_State := 1; (* Transition to STATE_01_STOPPED_READY *)
    sPackML_StateName := 'STOPPED_READY';
END_IF;


(* ================================================================================================= *)
(* PHASE 1: MULTI-CHANNEL 2oo3 TMR SENSOR VOTING WITH DISCREPANCY TIMERS & BUMPLESS DEGRADATION     *)
(* ================================================================================================= *)
(* Evaluates 5 redundant sensor triads with pairwise deviation monitoring and bumpless transfer:     *)
(*  Triad 1: Lauter Tun False Bottom Differential Pressure Transducers (PT_Bed_DiffPress) [mbar]     *)
(*  Triad 2: Dynamic Wort Runoff Optical Absorption Spectrophotometers (AT_Turbidity_Wort) [EBC]     *)
(*  Triad 3: Sparging Hot Liquor Distribution Water Temperature RTDs (TT_SpargeWater) [deg C]       *)
(*  Triad 4: Mash Infeed Transfer Magnetic Inductive Flowmeters (FT_MashTransfer) [hl/h]            *)
(*  Triad 5: Rake Machine Knife Vertical Height Position Encoders (ZT_RakeHeight) [mm]             *)
(* ================================================================================================= *)

    (* ----------------------------------------------------------------------------------------- *)
    (* SENSOR TRIAD 1: LAUTER TUN BED DIFFERENTIAL PRESSURE TRANSDUCERS [mbar] *)
    (* ----------------------------------------------------------------------------------------- *)
    rTMR1_ChA_Val := rPT_Bed_DiffPress_ChA_mbar;
    rTMR1_ChB_Val := rPT_Bed_DiffPress_ChB_mbar;
    rTMR1_ChC_Val := rPT_Bed_DiffPress_ChC_mbar;
    rTMR1_MaxDiscrepancy_mbar := 2.50;
    udiTMR1_MaxDiscrepTime_ms := 500;

    (* Pairwise Absolute Discrepancy Computation *)
    rTMR1_Diff_AB := ABS(rTMR1_ChA_Val - rTMR1_ChB_Val);
    rTMR1_Diff_BC := ABS(rTMR1_ChB_Val - rTMR1_ChC_Val);
    rTMR1_Diff_CA := ABS(rTMR1_ChC_Val - rTMR1_ChA_Val);

    (* Pair A-B Discrepancy Timer Accumulator & Debounce *)
    IF rTMR1_Diff_AB > rTMR1_MaxDiscrepancy_mbar THEN
        IF udiTMR1_DiscrepTimer_AB_ms < 60000 THEN
            udiTMR1_DiscrepTimer_AB_ms := udiTMR1_DiscrepTimer_AB_ms + 1;
        END_IF;
    ELSE
        IF udiTMR1_DiscrepTimer_AB_ms > 0 THEN
            udiTMR1_DiscrepTimer_AB_ms := udiTMR1_DiscrepTimer_AB_ms - 1;
        END_IF;
    END_IF;

    (* Pair B-C Discrepancy Timer Accumulator & Debounce *)
    IF rTMR1_Diff_BC > rTMR1_MaxDiscrepancy_mbar THEN
        IF udiTMR1_DiscrepTimer_BC_ms < 60000 THEN
            udiTMR1_DiscrepTimer_BC_ms := udiTMR1_DiscrepTimer_BC_ms + 1;
        END_IF;
    ELSE
        IF udiTMR1_DiscrepTimer_BC_ms > 0 THEN
            udiTMR1_DiscrepTimer_BC_ms := udiTMR1_DiscrepTimer_BC_ms - 1;
        END_IF;
    END_IF;

    (* Pair C-A Discrepancy Timer Accumulator & Debounce *)
    IF rTMR1_Diff_CA > rTMR1_MaxDiscrepancy_mbar THEN
        IF udiTMR1_DiscrepTimer_CA_ms < 60000 THEN
            udiTMR1_DiscrepTimer_CA_ms := udiTMR1_DiscrepTimer_CA_ms + 1;
        END_IF;
    ELSE
        IF udiTMR1_DiscrepTimer_CA_ms > 0 THEN
            udiTMR1_DiscrepTimer_CA_ms := udiTMR1_DiscrepTimer_CA_ms - 1;
        END_IF;
    END_IF;

    (* Channel Individual Fault Isolation & Health Bit Assignment *)
    IF (udiTMR1_DiscrepTimer_AB_ms >= udiTMR1_MaxDiscrepTime_ms) AND (udiTMR1_DiscrepTimer_CA_ms >= udiTMR1_MaxDiscrepTime_ms) THEN
        bTMR1_ChA_Healthy := FALSE; (* Channel A isolated as divergent *)
    ELSIF bResetSystem THEN
        bTMR1_ChA_Healthy := TRUE;
    END_IF;

    IF (udiTMR1_DiscrepTimer_AB_ms >= udiTMR1_MaxDiscrepTime_ms) AND (udiTMR1_DiscrepTimer_BC_ms >= udiTMR1_MaxDiscrepTime_ms) THEN
        bTMR1_ChB_Healthy := FALSE; (* Channel B isolated as divergent *)
    ELSIF bResetSystem THEN
        bTMR1_ChB_Healthy := TRUE;
    END_IF;

    IF (udiTMR1_DiscrepTimer_BC_ms >= udiTMR1_MaxDiscrepTime_ms) AND (udiTMR1_DiscrepTimer_CA_ms >= udiTMR1_MaxDiscrepTime_ms) THEN
        bTMR1_ChC_Healthy := FALSE; (* Channel C isolated as divergent *)
    ELSIF bResetSystem THEN
        bTMR1_ChC_Healthy := TRUE;
    END_IF;

    (* Multi-Tier Voting Logic & Bumpless Degradation State Selection *)
    IF bTMR1_ChA_Healthy AND bTMR1_ChB_Healthy AND bTMR1_ChC_Healthy THEN
        (* Nominal 2oo3 Median Voting *)
        bTMR1_Degraded_2oo2 := FALSE;
        bTMR1_Degraded_1oo1 := FALSE;
        bTMR1_TotalFailure  := FALSE;
        IF ((rTMR1_ChA_Val >= rTMR1_ChB_Val) AND (rTMR1_ChA_Val <= rTMR1_ChC_Val)) OR ((rTMR1_ChA_Val <= rTMR1_ChB_Val) AND (rTMR1_ChA_Val >= rTMR1_ChC_Val)) THEN
            rTMR1_Voted_Raw := rTMR1_ChA_Val;
        ELSIF ((rTMR1_ChB_Val >= rTMR1_ChA_Val) AND (rTMR1_ChB_Val <= rTMR1_ChC_Val)) OR ((rTMR1_ChB_Val <= rTMR1_ChA_Val) AND (rTMR1_ChB_Val >= rTMR1_ChC_Val)) THEN
            rTMR1_Voted_Raw := rTMR1_ChB_Val;
        ELSE
            rTMR1_Voted_Raw := rTMR1_ChC_Val;
        END_IF;
    ELSIF (NOT bTMR1_ChA_Healthy) AND bTMR1_ChB_Healthy AND bTMR1_ChC_Healthy THEN
        (* Degraded 2oo2 Averaging Mode (B + C) *)
        bTMR1_Degraded_2oo2 := TRUE;
        bTMR1_Degraded_1oo1 := FALSE;
        bTMR1_TotalFailure  := FALSE;
        rTMR1_Voted_Raw := (rTMR1_ChB_Val + rTMR1_ChC_Val) * 0.50;
    ELSIF bTMR1_ChA_Healthy AND (NOT bTMR1_ChB_Healthy) AND bTMR1_ChC_Healthy THEN
        (* Degraded 2oo2 Averaging Mode (A + C) *)
        bTMR1_Degraded_2oo2 := TRUE;
        bTMR1_Degraded_1oo1 := FALSE;
        bTMR1_TotalFailure  := FALSE;
        rTMR1_Voted_Raw := (rTMR1_ChA_Val + rTMR1_ChC_Val) * 0.50;
    ELSIF bTMR1_ChA_Healthy AND bTMR1_ChB_Healthy AND (NOT bTMR1_ChC_Healthy) THEN
        (* Degraded 2oo2 Averaging Mode (A + B) *)
        bTMR1_Degraded_2oo2 := TRUE;
        bTMR1_Degraded_1oo1 := FALSE;
        bTMR1_TotalFailure  := FALSE;
        rTMR1_Voted_Raw := (rTMR1_ChA_Val + rTMR1_ChB_Val) * 0.50;
    ELSIF bTMR1_ChA_Healthy AND (NOT bTMR1_ChB_Healthy) AND (NOT bTMR1_ChC_Healthy) THEN
        (* Degraded 1oo1 Single-Channel Mode (A Only) *)
        bTMR1_Degraded_2oo2 := FALSE;
        bTMR1_Degraded_1oo1 := TRUE;
        bTMR1_TotalFailure  := FALSE;
        rTMR1_Voted_Raw := rTMR1_ChA_Val;
    ELSIF (NOT bTMR1_ChA_Healthy) AND bTMR1_ChB_Healthy AND (NOT bTMR1_ChC_Healthy) THEN
        (* Degraded 1oo1 Single-Channel Mode (B Only) *)
        bTMR1_Degraded_2oo2 := FALSE;
        bTMR1_Degraded_1oo1 := TRUE;
        bTMR1_TotalFailure  := FALSE;
        rTMR1_Voted_Raw := rTMR1_ChB_Val;
    ELSIF (NOT bTMR1_ChA_Healthy) AND (NOT bTMR1_ChB_Healthy) AND bTMR1_ChC_Healthy THEN
        (* Degraded 1oo1 Single-Channel Mode (C Only) *)
        bTMR1_Degraded_2oo2 := FALSE;
        bTMR1_Degraded_1oo1 := TRUE;
        bTMR1_TotalFailure  := FALSE;
        rTMR1_Voted_Raw := rTMR1_ChC_Val;
    ELSE
        (* Critical Total Triad Failure: Latch Last Valid Value & Alarm *)
        bTMR1_Degraded_2oo2 := FALSE;
        bTMR1_Degraded_1oo1 := FALSE;
        bTMR1_TotalFailure  := TRUE;
        rTMR1_Voted_Raw     := rTMR1_Voted_Last;
    END_IF;

    (* First-Scan Bumpless Seeding *)
    IF udiScanCounter <= 1 THEN
        rTMR1_Voted_Last := rTMR1_Voted_Raw;
    END_IF;

    (* Bumpless Slew Rate Limiting Filter *)
    IF (rTMR1_Voted_Raw - rTMR1_Voted_Last) > (20.000 * rDeltaTime_sec) THEN
        rTMR1_Voted_Last := rTMR1_Voted_Last + (20.000 * rDeltaTime_sec);
    ELSIF (rTMR1_Voted_Raw - rTMR1_Voted_Last) < (-20.000 * rDeltaTime_sec) THEN
        rTMR1_Voted_Last := rTMR1_Voted_Last - (20.000 * rDeltaTime_sec);
    ELSE
        rTMR1_Voted_Last := rTMR1_Voted_Raw;
    END_IF;

    (* Assign Final Calibrated Output *)
    rVoted_Bed_DiffPress_mbar := rTMR1_Voted_Last;

    (* ----------------------------------------------------------------------------------------- *)
    (* SENSOR TRIAD 2: WORT FLOW TURBIDITY OPTICAL ABSORPTION PHOTOMETERS [EBC] *)
    (* ----------------------------------------------------------------------------------------- *)
    rTMR2_ChA_Val := rAT_Turbidity_Wort_ChA_EBC;
    rTMR2_ChB_Val := rAT_Turbidity_Wort_ChB_EBC;
    rTMR2_ChC_Val := rAT_Turbidity_Wort_ChC_EBC;
    rTMR2_MaxDiscrepancy_EBC := 3.00;
    udiTMR2_MaxDiscrepTime_ms := 800;

    (* Pairwise Absolute Discrepancy Computation *)
    rTMR2_Diff_AB := ABS(rTMR2_ChA_Val - rTMR2_ChB_Val);
    rTMR2_Diff_BC := ABS(rTMR2_ChB_Val - rTMR2_ChC_Val);
    rTMR2_Diff_CA := ABS(rTMR2_ChC_Val - rTMR2_ChA_Val);

    (* Pair A-B Discrepancy Timer Accumulator & Debounce *)
    IF rTMR2_Diff_AB > rTMR2_MaxDiscrepancy_EBC THEN
        IF udiTMR2_DiscrepTimer_AB_ms < 60000 THEN
            udiTMR2_DiscrepTimer_AB_ms := udiTMR2_DiscrepTimer_AB_ms + 1;
        END_IF;
    ELSE
        IF udiTMR2_DiscrepTimer_AB_ms > 0 THEN
            udiTMR2_DiscrepTimer_AB_ms := udiTMR2_DiscrepTimer_AB_ms - 1;
        END_IF;
    END_IF;

    (* Pair B-C Discrepancy Timer Accumulator & Debounce *)
    IF rTMR2_Diff_BC > rTMR2_MaxDiscrepancy_EBC THEN
        IF udiTMR2_DiscrepTimer_BC_ms < 60000 THEN
            udiTMR2_DiscrepTimer_BC_ms := udiTMR2_DiscrepTimer_BC_ms + 1;
        END_IF;
    ELSE
        IF udiTMR2_DiscrepTimer_BC_ms > 0 THEN
            udiTMR2_DiscrepTimer_BC_ms := udiTMR2_DiscrepTimer_BC_ms - 1;
        END_IF;
    END_IF;

    (* Pair C-A Discrepancy Timer Accumulator & Debounce *)
    IF rTMR2_Diff_CA > rTMR2_MaxDiscrepancy_EBC THEN
        IF udiTMR2_DiscrepTimer_CA_ms < 60000 THEN
            udiTMR2_DiscrepTimer_CA_ms := udiTMR2_DiscrepTimer_CA_ms + 1;
        END_IF;
    ELSE
        IF udiTMR2_DiscrepTimer_CA_ms > 0 THEN
            udiTMR2_DiscrepTimer_CA_ms := udiTMR2_DiscrepTimer_CA_ms - 1;
        END_IF;
    END_IF;

    (* Channel Individual Fault Isolation & Health Bit Assignment *)
    IF (udiTMR2_DiscrepTimer_AB_ms >= udiTMR2_MaxDiscrepTime_ms) AND (udiTMR2_DiscrepTimer_CA_ms >= udiTMR2_MaxDiscrepTime_ms) THEN
        bTMR2_ChA_Healthy := FALSE; (* Channel A isolated as divergent *)
    ELSIF bResetSystem THEN
        bTMR2_ChA_Healthy := TRUE;
    END_IF;

    IF (udiTMR2_DiscrepTimer_AB_ms >= udiTMR2_MaxDiscrepTime_ms) AND (udiTMR2_DiscrepTimer_BC_ms >= udiTMR2_MaxDiscrepTime_ms) THEN
        bTMR2_ChB_Healthy := FALSE; (* Channel B isolated as divergent *)
    ELSIF bResetSystem THEN
        bTMR2_ChB_Healthy := TRUE;
    END_IF;

    IF (udiTMR2_DiscrepTimer_BC_ms >= udiTMR2_MaxDiscrepTime_ms) AND (udiTMR2_DiscrepTimer_CA_ms >= udiTMR2_MaxDiscrepTime_ms) THEN
        bTMR2_ChC_Healthy := FALSE; (* Channel C isolated as divergent *)
    ELSIF bResetSystem THEN
        bTMR2_ChC_Healthy := TRUE;
    END_IF;

    (* Multi-Tier Voting Logic & Bumpless Degradation State Selection *)
    IF bTMR2_ChA_Healthy AND bTMR2_ChB_Healthy AND bTMR2_ChC_Healthy THEN
        (* Nominal 2oo3 Median Voting *)
        bTMR2_Degraded_2oo2 := FALSE;
        bTMR2_Degraded_1oo1 := FALSE;
        bTMR2_TotalFailure  := FALSE;
        IF ((rTMR2_ChA_Val >= rTMR2_ChB_Val) AND (rTMR2_ChA_Val <= rTMR2_ChC_Val)) OR ((rTMR2_ChA_Val <= rTMR2_ChB_Val) AND (rTMR2_ChA_Val >= rTMR2_ChC_Val)) THEN
            rTMR2_Voted_Raw := rTMR2_ChA_Val;
        ELSIF ((rTMR2_ChB_Val >= rTMR2_ChA_Val) AND (rTMR2_ChB_Val <= rTMR2_ChC_Val)) OR ((rTMR2_ChB_Val <= rTMR2_ChA_Val) AND (rTMR2_ChB_Val >= rTMR2_ChC_Val)) THEN
            rTMR2_Voted_Raw := rTMR2_ChB_Val;
        ELSE
            rTMR2_Voted_Raw := rTMR2_ChC_Val;
        END_IF;
    ELSIF (NOT bTMR2_ChA_Healthy) AND bTMR2_ChB_Healthy AND bTMR2_ChC_Healthy THEN
        (* Degraded 2oo2 Averaging Mode (B + C) *)
        bTMR2_Degraded_2oo2 := TRUE;
        bTMR2_Degraded_1oo1 := FALSE;
        bTMR2_TotalFailure  := FALSE;
        rTMR2_Voted_Raw := (rTMR2_ChB_Val + rTMR2_ChC_Val) * 0.50;
    ELSIF bTMR2_ChA_Healthy AND (NOT bTMR2_ChB_Healthy) AND bTMR2_ChC_Healthy THEN
        (* Degraded 2oo2 Averaging Mode (A + C) *)
        bTMR2_Degraded_2oo2 := TRUE;
        bTMR2_Degraded_1oo1 := FALSE;
        bTMR2_TotalFailure  := FALSE;
        rTMR2_Voted_Raw := (rTMR2_ChA_Val + rTMR2_ChC_Val) * 0.50;
    ELSIF bTMR2_ChA_Healthy AND bTMR2_ChB_Healthy AND (NOT bTMR2_ChC_Healthy) THEN
        (* Degraded 2oo2 Averaging Mode (A + B) *)
        bTMR2_Degraded_2oo2 := TRUE;
        bTMR2_Degraded_1oo1 := FALSE;
        bTMR2_TotalFailure  := FALSE;
        rTMR2_Voted_Raw := (rTMR2_ChA_Val + rTMR2_ChB_Val) * 0.50;
    ELSIF bTMR2_ChA_Healthy AND (NOT bTMR2_ChB_Healthy) AND (NOT bTMR2_ChC_Healthy) THEN
        (* Degraded 1oo1 Single-Channel Mode (A Only) *)
        bTMR2_Degraded_2oo2 := FALSE;
        bTMR2_Degraded_1oo1 := TRUE;
        bTMR2_TotalFailure  := FALSE;
        rTMR2_Voted_Raw := rTMR2_ChA_Val;
    ELSIF (NOT bTMR2_ChA_Healthy) AND bTMR2_ChB_Healthy AND (NOT bTMR2_ChC_Healthy) THEN
        (* Degraded 1oo1 Single-Channel Mode (B Only) *)
        bTMR2_Degraded_2oo2 := FALSE;
        bTMR2_Degraded_1oo1 := TRUE;
        bTMR2_TotalFailure  := FALSE;
        rTMR2_Voted_Raw := rTMR2_ChB_Val;
    ELSIF (NOT bTMR2_ChA_Healthy) AND (NOT bTMR2_ChB_Healthy) AND bTMR2_ChC_Healthy THEN
        (* Degraded 1oo1 Single-Channel Mode (C Only) *)
        bTMR2_Degraded_2oo2 := FALSE;
        bTMR2_Degraded_1oo1 := TRUE;
        bTMR2_TotalFailure  := FALSE;
        rTMR2_Voted_Raw := rTMR2_ChC_Val;
    ELSE
        (* Critical Total Triad Failure: Latch Last Valid Value & Alarm *)
        bTMR2_Degraded_2oo2 := FALSE;
        bTMR2_Degraded_1oo1 := FALSE;
        bTMR2_TotalFailure  := TRUE;
        rTMR2_Voted_Raw     := rTMR2_Voted_Last;
    END_IF;

    (* First-Scan Bumpless Seeding *)
    IF udiScanCounter <= 1 THEN
        rTMR2_Voted_Last := rTMR2_Voted_Raw;
    END_IF;

    (* Bumpless Slew Rate Limiting Filter *)
    IF (rTMR2_Voted_Raw - rTMR2_Voted_Last) > (15.000 * rDeltaTime_sec) THEN
        rTMR2_Voted_Last := rTMR2_Voted_Last + (15.000 * rDeltaTime_sec);
    ELSIF (rTMR2_Voted_Raw - rTMR2_Voted_Last) < (-15.000 * rDeltaTime_sec) THEN
        rTMR2_Voted_Last := rTMR2_Voted_Last - (15.000 * rDeltaTime_sec);
    ELSE
        rTMR2_Voted_Last := rTMR2_Voted_Raw;
    END_IF;

    (* Assign Final Calibrated Output *)
    rVoted_WortTurbidity_EBC := rTMR2_Voted_Last;

    (* ----------------------------------------------------------------------------------------- *)
    (* SENSOR TRIAD 3: SPARGING WATER TEMPERATURE PT100 RTDS [degC] *)
    (* ----------------------------------------------------------------------------------------- *)
    rTMR3_ChA_Val := rTT_SpargeWater_ChA_degC;
    rTMR3_ChB_Val := rTT_SpargeWater_ChB_degC;
    rTMR3_ChC_Val := rTT_SpargeWater_ChC_degC;
    rTMR3_MaxDiscrepancy_degC := 0.80;
    udiTMR3_MaxDiscrepTime_ms := 1000;

    (* Pairwise Absolute Discrepancy Computation *)
    rTMR3_Diff_AB := ABS(rTMR3_ChA_Val - rTMR3_ChB_Val);
    rTMR3_Diff_BC := ABS(rTMR3_ChB_Val - rTMR3_ChC_Val);
    rTMR3_Diff_CA := ABS(rTMR3_ChC_Val - rTMR3_ChA_Val);

    (* Pair A-B Discrepancy Timer Accumulator & Debounce *)
    IF rTMR3_Diff_AB > rTMR3_MaxDiscrepancy_degC THEN
        IF udiTMR3_DiscrepTimer_AB_ms < 60000 THEN
            udiTMR3_DiscrepTimer_AB_ms := udiTMR3_DiscrepTimer_AB_ms + 1;
        END_IF;
    ELSE
        IF udiTMR3_DiscrepTimer_AB_ms > 0 THEN
            udiTMR3_DiscrepTimer_AB_ms := udiTMR3_DiscrepTimer_AB_ms - 1;
        END_IF;
    END_IF;

    (* Pair B-C Discrepancy Timer Accumulator & Debounce *)
    IF rTMR3_Diff_BC > rTMR3_MaxDiscrepancy_degC THEN
        IF udiTMR3_DiscrepTimer_BC_ms < 60000 THEN
            udiTMR3_DiscrepTimer_BC_ms := udiTMR3_DiscrepTimer_BC_ms + 1;
        END_IF;
    ELSE
        IF udiTMR3_DiscrepTimer_BC_ms > 0 THEN
            udiTMR3_DiscrepTimer_BC_ms := udiTMR3_DiscrepTimer_BC_ms - 1;
        END_IF;
    END_IF;

    (* Pair C-A Discrepancy Timer Accumulator & Debounce *)
    IF rTMR3_Diff_CA > rTMR3_MaxDiscrepancy_degC THEN
        IF udiTMR3_DiscrepTimer_CA_ms < 60000 THEN
            udiTMR3_DiscrepTimer_CA_ms := udiTMR3_DiscrepTimer_CA_ms + 1;
        END_IF;
    ELSE
        IF udiTMR3_DiscrepTimer_CA_ms > 0 THEN
            udiTMR3_DiscrepTimer_CA_ms := udiTMR3_DiscrepTimer_CA_ms - 1;
        END_IF;
    END_IF;

    (* Channel Individual Fault Isolation & Health Bit Assignment *)
    IF (udiTMR3_DiscrepTimer_AB_ms >= udiTMR3_MaxDiscrepTime_ms) AND (udiTMR3_DiscrepTimer_CA_ms >= udiTMR3_MaxDiscrepTime_ms) THEN
        bTMR3_ChA_Healthy := FALSE; (* Channel A isolated as divergent *)
    ELSIF bResetSystem THEN
        bTMR3_ChA_Healthy := TRUE;
    END_IF;

    IF (udiTMR3_DiscrepTimer_AB_ms >= udiTMR3_MaxDiscrepTime_ms) AND (udiTMR3_DiscrepTimer_BC_ms >= udiTMR3_MaxDiscrepTime_ms) THEN
        bTMR3_ChB_Healthy := FALSE; (* Channel B isolated as divergent *)
    ELSIF bResetSystem THEN
        bTMR3_ChB_Healthy := TRUE;
    END_IF;

    IF (udiTMR3_DiscrepTimer_BC_ms >= udiTMR3_MaxDiscrepTime_ms) AND (udiTMR3_DiscrepTimer_CA_ms >= udiTMR3_MaxDiscrepTime_ms) THEN
        bTMR3_ChC_Healthy := FALSE; (* Channel C isolated as divergent *)
    ELSIF bResetSystem THEN
        bTMR3_ChC_Healthy := TRUE;
    END_IF;

    (* Multi-Tier Voting Logic & Bumpless Degradation State Selection *)
    IF bTMR3_ChA_Healthy AND bTMR3_ChB_Healthy AND bTMR3_ChC_Healthy THEN
        (* Nominal 2oo3 Median Voting *)
        bTMR3_Degraded_2oo2 := FALSE;
        bTMR3_Degraded_1oo1 := FALSE;
        bTMR3_TotalFailure  := FALSE;
        IF ((rTMR3_ChA_Val >= rTMR3_ChB_Val) AND (rTMR3_ChA_Val <= rTMR3_ChC_Val)) OR ((rTMR3_ChA_Val <= rTMR3_ChB_Val) AND (rTMR3_ChA_Val >= rTMR3_ChC_Val)) THEN
            rTMR3_Voted_Raw := rTMR3_ChA_Val;
        ELSIF ((rTMR3_ChB_Val >= rTMR3_ChA_Val) AND (rTMR3_ChB_Val <= rTMR3_ChC_Val)) OR ((rTMR3_ChB_Val <= rTMR3_ChA_Val) AND (rTMR3_ChB_Val >= rTMR3_ChC_Val)) THEN
            rTMR3_Voted_Raw := rTMR3_ChB_Val;
        ELSE
            rTMR3_Voted_Raw := rTMR3_ChC_Val;
        END_IF;
    ELSIF (NOT bTMR3_ChA_Healthy) AND bTMR3_ChB_Healthy AND bTMR3_ChC_Healthy THEN
        (* Degraded 2oo2 Averaging Mode (B + C) *)
        bTMR3_Degraded_2oo2 := TRUE;
        bTMR3_Degraded_1oo1 := FALSE;
        bTMR3_TotalFailure  := FALSE;
        rTMR3_Voted_Raw := (rTMR3_ChB_Val + rTMR3_ChC_Val) * 0.50;
    ELSIF bTMR3_ChA_Healthy AND (NOT bTMR3_ChB_Healthy) AND bTMR3_ChC_Healthy THEN
        (* Degraded 2oo2 Averaging Mode (A + C) *)
        bTMR3_Degraded_2oo2 := TRUE;
        bTMR3_Degraded_1oo1 := FALSE;
        bTMR3_TotalFailure  := FALSE;
        rTMR3_Voted_Raw := (rTMR3_ChA_Val + rTMR3_ChC_Val) * 0.50;
    ELSIF bTMR3_ChA_Healthy AND bTMR3_ChB_Healthy AND (NOT bTMR3_ChC_Healthy) THEN
        (* Degraded 2oo2 Averaging Mode (A + B) *)
        bTMR3_Degraded_2oo2 := TRUE;
        bTMR3_Degraded_1oo1 := FALSE;
        bTMR3_TotalFailure  := FALSE;
        rTMR3_Voted_Raw := (rTMR3_ChA_Val + rTMR3_ChB_Val) * 0.50;
    ELSIF bTMR3_ChA_Healthy AND (NOT bTMR3_ChB_Healthy) AND (NOT bTMR3_ChC_Healthy) THEN
        (* Degraded 1oo1 Single-Channel Mode (A Only) *)
        bTMR3_Degraded_2oo2 := FALSE;
        bTMR3_Degraded_1oo1 := TRUE;
        bTMR3_TotalFailure  := FALSE;
        rTMR3_Voted_Raw := rTMR3_ChA_Val;
    ELSIF (NOT bTMR3_ChA_Healthy) AND bTMR3_ChB_Healthy AND (NOT bTMR3_ChC_Healthy) THEN
        (* Degraded 1oo1 Single-Channel Mode (B Only) *)
        bTMR3_Degraded_2oo2 := FALSE;
        bTMR3_Degraded_1oo1 := TRUE;
        bTMR3_TotalFailure  := FALSE;
        rTMR3_Voted_Raw := rTMR3_ChB_Val;
    ELSIF (NOT bTMR3_ChA_Healthy) AND (NOT bTMR3_ChB_Healthy) AND bTMR3_ChC_Healthy THEN
        (* Degraded 1oo1 Single-Channel Mode (C Only) *)
        bTMR3_Degraded_2oo2 := FALSE;
        bTMR3_Degraded_1oo1 := TRUE;
        bTMR3_TotalFailure  := FALSE;
        rTMR3_Voted_Raw := rTMR3_ChC_Val;
    ELSE
        (* Critical Total Triad Failure: Latch Last Valid Value & Alarm *)
        bTMR3_Degraded_2oo2 := FALSE;
        bTMR3_Degraded_1oo1 := FALSE;
        bTMR3_TotalFailure  := TRUE;
        rTMR3_Voted_Raw     := rTMR3_Voted_Last;
    END_IF;

    (* First-Scan Bumpless Seeding *)
    IF udiScanCounter <= 1 THEN
        rTMR3_Voted_Last := rTMR3_Voted_Raw;
    END_IF;

    (* Bumpless Slew Rate Limiting Filter *)
    IF (rTMR3_Voted_Raw - rTMR3_Voted_Last) > (2.500 * rDeltaTime_sec) THEN
        rTMR3_Voted_Last := rTMR3_Voted_Last + (2.500 * rDeltaTime_sec);
    ELSIF (rTMR3_Voted_Raw - rTMR3_Voted_Last) < (-2.500 * rDeltaTime_sec) THEN
        rTMR3_Voted_Last := rTMR3_Voted_Last - (2.500 * rDeltaTime_sec);
    ELSE
        rTMR3_Voted_Last := rTMR3_Voted_Raw;
    END_IF;

    (* Assign Final Calibrated Output *)
    rVoted_SpargeWaterTemp_degC := rTMR3_Voted_Last;

    (* ----------------------------------------------------------------------------------------- *)
    (* SENSOR TRIAD 4: MASH INFEED ELECTROMAGNETIC FLOWMETERS [hlh] *)
    (* ----------------------------------------------------------------------------------------- *)
    rTMR4_ChA_Val := rFT_MashTransfer_ChA_hlh;
    rTMR4_ChB_Val := rFT_MashTransfer_ChB_hlh;
    rTMR4_ChC_Val := rFT_MashTransfer_ChC_hlh;
    rTMR4_MaxDiscrepancy_hlh := 12.00;
    udiTMR4_MaxDiscrepTime_ms := 600;

    (* Pairwise Absolute Discrepancy Computation *)
    rTMR4_Diff_AB := ABS(rTMR4_ChA_Val - rTMR4_ChB_Val);
    rTMR4_Diff_BC := ABS(rTMR4_ChB_Val - rTMR4_ChC_Val);
    rTMR4_Diff_CA := ABS(rTMR4_ChC_Val - rTMR4_ChA_Val);

    (* Pair A-B Discrepancy Timer Accumulator & Debounce *)
    IF rTMR4_Diff_AB > rTMR4_MaxDiscrepancy_hlh THEN
        IF udiTMR4_DiscrepTimer_AB_ms < 60000 THEN
            udiTMR4_DiscrepTimer_AB_ms := udiTMR4_DiscrepTimer_AB_ms + 1;
        END_IF;
    ELSE
        IF udiTMR4_DiscrepTimer_AB_ms > 0 THEN
            udiTMR4_DiscrepTimer_AB_ms := udiTMR4_DiscrepTimer_AB_ms - 1;
        END_IF;
    END_IF;

    (* Pair B-C Discrepancy Timer Accumulator & Debounce *)
    IF rTMR4_Diff_BC > rTMR4_MaxDiscrepancy_hlh THEN
        IF udiTMR4_DiscrepTimer_BC_ms < 60000 THEN
            udiTMR4_DiscrepTimer_BC_ms := udiTMR4_DiscrepTimer_BC_ms + 1;
        END_IF;
    ELSE
        IF udiTMR4_DiscrepTimer_BC_ms > 0 THEN
            udiTMR4_DiscrepTimer_BC_ms := udiTMR4_DiscrepTimer_BC_ms - 1;
        END_IF;
    END_IF;

    (* Pair C-A Discrepancy Timer Accumulator & Debounce *)
    IF rTMR4_Diff_CA > rTMR4_MaxDiscrepancy_hlh THEN
        IF udiTMR4_DiscrepTimer_CA_ms < 60000 THEN
            udiTMR4_DiscrepTimer_CA_ms := udiTMR4_DiscrepTimer_CA_ms + 1;
        END_IF;
    ELSE
        IF udiTMR4_DiscrepTimer_CA_ms > 0 THEN
            udiTMR4_DiscrepTimer_CA_ms := udiTMR4_DiscrepTimer_CA_ms - 1;
        END_IF;
    END_IF;

    (* Channel Individual Fault Isolation & Health Bit Assignment *)
    IF (udiTMR4_DiscrepTimer_AB_ms >= udiTMR4_MaxDiscrepTime_ms) AND (udiTMR4_DiscrepTimer_CA_ms >= udiTMR4_MaxDiscrepTime_ms) THEN
        bTMR4_ChA_Healthy := FALSE; (* Channel A isolated as divergent *)
    ELSIF bResetSystem THEN
        bTMR4_ChA_Healthy := TRUE;
    END_IF;

    IF (udiTMR4_DiscrepTimer_AB_ms >= udiTMR4_MaxDiscrepTime_ms) AND (udiTMR4_DiscrepTimer_BC_ms >= udiTMR4_MaxDiscrepTime_ms) THEN
        bTMR4_ChB_Healthy := FALSE; (* Channel B isolated as divergent *)
    ELSIF bResetSystem THEN
        bTMR4_ChB_Healthy := TRUE;
    END_IF;

    IF (udiTMR4_DiscrepTimer_BC_ms >= udiTMR4_MaxDiscrepTime_ms) AND (udiTMR4_DiscrepTimer_CA_ms >= udiTMR4_MaxDiscrepTime_ms) THEN
        bTMR4_ChC_Healthy := FALSE; (* Channel C isolated as divergent *)
    ELSIF bResetSystem THEN
        bTMR4_ChC_Healthy := TRUE;
    END_IF;

    (* Multi-Tier Voting Logic & Bumpless Degradation State Selection *)
    IF bTMR4_ChA_Healthy AND bTMR4_ChB_Healthy AND bTMR4_ChC_Healthy THEN
        (* Nominal 2oo3 Median Voting *)
        bTMR4_Degraded_2oo2 := FALSE;
        bTMR4_Degraded_1oo1 := FALSE;
        bTMR4_TotalFailure  := FALSE;
        IF ((rTMR4_ChA_Val >= rTMR4_ChB_Val) AND (rTMR4_ChA_Val <= rTMR4_ChC_Val)) OR ((rTMR4_ChA_Val <= rTMR4_ChB_Val) AND (rTMR4_ChA_Val >= rTMR4_ChC_Val)) THEN
            rTMR4_Voted_Raw := rTMR4_ChA_Val;
        ELSIF ((rTMR4_ChB_Val >= rTMR4_ChA_Val) AND (rTMR4_ChB_Val <= rTMR4_ChC_Val)) OR ((rTMR4_ChB_Val <= rTMR4_ChA_Val) AND (rTMR4_ChB_Val >= rTMR4_ChC_Val)) THEN
            rTMR4_Voted_Raw := rTMR4_ChB_Val;
        ELSE
            rTMR4_Voted_Raw := rTMR4_ChC_Val;
        END_IF;
    ELSIF (NOT bTMR4_ChA_Healthy) AND bTMR4_ChB_Healthy AND bTMR4_ChC_Healthy THEN
        (* Degraded 2oo2 Averaging Mode (B + C) *)
        bTMR4_Degraded_2oo2 := TRUE;
        bTMR4_Degraded_1oo1 := FALSE;
        bTMR4_TotalFailure  := FALSE;
        rTMR4_Voted_Raw := (rTMR4_ChB_Val + rTMR4_ChC_Val) * 0.50;
    ELSIF bTMR4_ChA_Healthy AND (NOT bTMR4_ChB_Healthy) AND bTMR4_ChC_Healthy THEN
        (* Degraded 2oo2 Averaging Mode (A + C) *)
        bTMR4_Degraded_2oo2 := TRUE;
        bTMR4_Degraded_1oo1 := FALSE;
        bTMR4_TotalFailure  := FALSE;
        rTMR4_Voted_Raw := (rTMR4_ChA_Val + rTMR4_ChC_Val) * 0.50;
    ELSIF bTMR4_ChA_Healthy AND bTMR4_ChB_Healthy AND (NOT bTMR4_ChC_Healthy) THEN
        (* Degraded 2oo2 Averaging Mode (A + B) *)
        bTMR4_Degraded_2oo2 := TRUE;
        bTMR4_Degraded_1oo1 := FALSE;
        bTMR4_TotalFailure  := FALSE;
        rTMR4_Voted_Raw := (rTMR4_ChA_Val + rTMR4_ChB_Val) * 0.50;
    ELSIF bTMR4_ChA_Healthy AND (NOT bTMR4_ChB_Healthy) AND (NOT bTMR4_ChC_Healthy) THEN
        (* Degraded 1oo1 Single-Channel Mode (A Only) *)
        bTMR4_Degraded_2oo2 := FALSE;
        bTMR4_Degraded_1oo1 := TRUE;
        bTMR4_TotalFailure  := FALSE;
        rTMR4_Voted_Raw := rTMR4_ChA_Val;
    ELSIF (NOT bTMR4_ChA_Healthy) AND bTMR4_ChB_Healthy AND (NOT bTMR4_ChC_Healthy) THEN
        (* Degraded 1oo1 Single-Channel Mode (B Only) *)
        bTMR4_Degraded_2oo2 := FALSE;
        bTMR4_Degraded_1oo1 := TRUE;
        bTMR4_TotalFailure  := FALSE;
        rTMR4_Voted_Raw := rTMR4_ChB_Val;
    ELSIF (NOT bTMR4_ChA_Healthy) AND (NOT bTMR4_ChB_Healthy) AND bTMR4_ChC_Healthy THEN
        (* Degraded 1oo1 Single-Channel Mode (C Only) *)
        bTMR4_Degraded_2oo2 := FALSE;
        bTMR4_Degraded_1oo1 := TRUE;
        bTMR4_TotalFailure  := FALSE;
        rTMR4_Voted_Raw := rTMR4_ChC_Val;
    ELSE
        (* Critical Total Triad Failure: Latch Last Valid Value & Alarm *)
        bTMR4_Degraded_2oo2 := FALSE;
        bTMR4_Degraded_1oo1 := FALSE;
        bTMR4_TotalFailure  := TRUE;
        rTMR4_Voted_Raw     := rTMR4_Voted_Last;
    END_IF;

    (* First-Scan Bumpless Seeding *)
    IF udiScanCounter <= 1 THEN
        rTMR4_Voted_Last := rTMR4_Voted_Raw;
    END_IF;

    (* Bumpless Slew Rate Limiting Filter *)
    IF (rTMR4_Voted_Raw - rTMR4_Voted_Last) > (80.000 * rDeltaTime_sec) THEN
        rTMR4_Voted_Last := rTMR4_Voted_Last + (80.000 * rDeltaTime_sec);
    ELSIF (rTMR4_Voted_Raw - rTMR4_Voted_Last) < (-80.000 * rDeltaTime_sec) THEN
        rTMR4_Voted_Last := rTMR4_Voted_Last - (80.000 * rDeltaTime_sec);
    ELSE
        rTMR4_Voted_Last := rTMR4_Voted_Raw;
    END_IF;

    (* Assign Final Calibrated Output *)
    rVoted_MashTransferFlow_hlh := rTMR4_Voted_Last;

    (* ----------------------------------------------------------------------------------------- *)
    (* SENSOR TRIAD 5: RAKE MACHINE KNIFE VERTICAL HEIGHT POSITION LVDTS [mm] *)
    (* ----------------------------------------------------------------------------------------- *)
    rTMR5_ChA_Val := rZT_RakeHeight_ChA_mm;
    rTMR5_ChB_Val := rZT_RakeHeight_ChB_mm;
    rTMR5_ChC_Val := rZT_RakeHeight_ChC_mm;
    rTMR5_MaxDiscrepancy_mm := 5.00;
    udiTMR5_MaxDiscrepTime_ms := 400;

    (* Pairwise Absolute Discrepancy Computation *)
    rTMR5_Diff_AB := ABS(rTMR5_ChA_Val - rTMR5_ChB_Val);
    rTMR5_Diff_BC := ABS(rTMR5_ChB_Val - rTMR5_ChC_Val);
    rTMR5_Diff_CA := ABS(rTMR5_ChC_Val - rTMR5_ChA_Val);

    (* Pair A-B Discrepancy Timer Accumulator & Debounce *)
    IF rTMR5_Diff_AB > rTMR5_MaxDiscrepancy_mm THEN
        IF udiTMR5_DiscrepTimer_AB_ms < 60000 THEN
            udiTMR5_DiscrepTimer_AB_ms := udiTMR5_DiscrepTimer_AB_ms + 1;
        END_IF;
    ELSE
        IF udiTMR5_DiscrepTimer_AB_ms > 0 THEN
            udiTMR5_DiscrepTimer_AB_ms := udiTMR5_DiscrepTimer_AB_ms - 1;
        END_IF;
    END_IF;

    (* Pair B-C Discrepancy Timer Accumulator & Debounce *)
    IF rTMR5_Diff_BC > rTMR5_MaxDiscrepancy_mm THEN
        IF udiTMR5_DiscrepTimer_BC_ms < 60000 THEN
            udiTMR5_DiscrepTimer_BC_ms := udiTMR5_DiscrepTimer_BC_ms + 1;
        END_IF;
    ELSE
        IF udiTMR5_DiscrepTimer_BC_ms > 0 THEN
            udiTMR5_DiscrepTimer_BC_ms := udiTMR5_DiscrepTimer_BC_ms - 1;
        END_IF;
    END_IF;

    (* Pair C-A Discrepancy Timer Accumulator & Debounce *)
    IF rTMR5_Diff_CA > rTMR5_MaxDiscrepancy_mm THEN
        IF udiTMR5_DiscrepTimer_CA_ms < 60000 THEN
            udiTMR5_DiscrepTimer_CA_ms := udiTMR5_DiscrepTimer_CA_ms + 1;
        END_IF;
    ELSE
        IF udiTMR5_DiscrepTimer_CA_ms > 0 THEN
            udiTMR5_DiscrepTimer_CA_ms := udiTMR5_DiscrepTimer_CA_ms - 1;
        END_IF;
    END_IF;

    (* Channel Individual Fault Isolation & Health Bit Assignment *)
    IF (udiTMR5_DiscrepTimer_AB_ms >= udiTMR5_MaxDiscrepTime_ms) AND (udiTMR5_DiscrepTimer_CA_ms >= udiTMR5_MaxDiscrepTime_ms) THEN
        bTMR5_ChA_Healthy := FALSE; (* Channel A isolated as divergent *)
    ELSIF bResetSystem THEN
        bTMR5_ChA_Healthy := TRUE;
    END_IF;

    IF (udiTMR5_DiscrepTimer_AB_ms >= udiTMR5_MaxDiscrepTime_ms) AND (udiTMR5_DiscrepTimer_BC_ms >= udiTMR5_MaxDiscrepTime_ms) THEN
        bTMR5_ChB_Healthy := FALSE; (* Channel B isolated as divergent *)
    ELSIF bResetSystem THEN
        bTMR5_ChB_Healthy := TRUE;
    END_IF;

    IF (udiTMR5_DiscrepTimer_BC_ms >= udiTMR5_MaxDiscrepTime_ms) AND (udiTMR5_DiscrepTimer_CA_ms >= udiTMR5_MaxDiscrepTime_ms) THEN
        bTMR5_ChC_Healthy := FALSE; (* Channel C isolated as divergent *)
    ELSIF bResetSystem THEN
        bTMR5_ChC_Healthy := TRUE;
    END_IF;

    (* Multi-Tier Voting Logic & Bumpless Degradation State Selection *)
    IF bTMR5_ChA_Healthy AND bTMR5_ChB_Healthy AND bTMR5_ChC_Healthy THEN
        (* Nominal 2oo3 Median Voting *)
        bTMR5_Degraded_2oo2 := FALSE;
        bTMR5_Degraded_1oo1 := FALSE;
        bTMR5_TotalFailure  := FALSE;
        IF ((rTMR5_ChA_Val >= rTMR5_ChB_Val) AND (rTMR5_ChA_Val <= rTMR5_ChC_Val)) OR ((rTMR5_ChA_Val <= rTMR5_ChB_Val) AND (rTMR5_ChA_Val >= rTMR5_ChC_Val)) THEN
            rTMR5_Voted_Raw := rTMR5_ChA_Val;
        ELSIF ((rTMR5_ChB_Val >= rTMR5_ChA_Val) AND (rTMR5_ChB_Val <= rTMR5_ChC_Val)) OR ((rTMR5_ChB_Val <= rTMR5_ChA_Val) AND (rTMR5_ChB_Val >= rTMR5_ChC_Val)) THEN
            rTMR5_Voted_Raw := rTMR5_ChB_Val;
        ELSE
            rTMR5_Voted_Raw := rTMR5_ChC_Val;
        END_IF;
    ELSIF (NOT bTMR5_ChA_Healthy) AND bTMR5_ChB_Healthy AND bTMR5_ChC_Healthy THEN
        (* Degraded 2oo2 Averaging Mode (B + C) *)
        bTMR5_Degraded_2oo2 := TRUE;
        bTMR5_Degraded_1oo1 := FALSE;
        bTMR5_TotalFailure  := FALSE;
        rTMR5_Voted_Raw := (rTMR5_ChB_Val + rTMR5_ChC_Val) * 0.50;
    ELSIF bTMR5_ChA_Healthy AND (NOT bTMR5_ChB_Healthy) AND bTMR5_ChC_Healthy THEN
        (* Degraded 2oo2 Averaging Mode (A + C) *)
        bTMR5_Degraded_2oo2 := TRUE;
        bTMR5_Degraded_1oo1 := FALSE;
        bTMR5_TotalFailure  := FALSE;
        rTMR5_Voted_Raw := (rTMR5_ChA_Val + rTMR5_ChC_Val) * 0.50;
    ELSIF bTMR5_ChA_Healthy AND bTMR5_ChB_Healthy AND (NOT bTMR5_ChC_Healthy) THEN
        (* Degraded 2oo2 Averaging Mode (A + B) *)
        bTMR5_Degraded_2oo2 := TRUE;
        bTMR5_Degraded_1oo1 := FALSE;
        bTMR5_TotalFailure  := FALSE;
        rTMR5_Voted_Raw := (rTMR5_ChA_Val + rTMR5_ChB_Val) * 0.50;
    ELSIF bTMR5_ChA_Healthy AND (NOT bTMR5_ChB_Healthy) AND (NOT bTMR5_ChC_Healthy) THEN
        (* Degraded 1oo1 Single-Channel Mode (A Only) *)
        bTMR5_Degraded_2oo2 := FALSE;
        bTMR5_Degraded_1oo1 := TRUE;
        bTMR5_TotalFailure  := FALSE;
        rTMR5_Voted_Raw := rTMR5_ChA_Val;
    ELSIF (NOT bTMR5_ChA_Healthy) AND bTMR5_ChB_Healthy AND (NOT bTMR5_ChC_Healthy) THEN
        (* Degraded 1oo1 Single-Channel Mode (B Only) *)
        bTMR5_Degraded_2oo2 := FALSE;
        bTMR5_Degraded_1oo1 := TRUE;
        bTMR5_TotalFailure  := FALSE;
        rTMR5_Voted_Raw := rTMR5_ChB_Val;
    ELSIF (NOT bTMR5_ChA_Healthy) AND (NOT bTMR5_ChB_Healthy) AND bTMR5_ChC_Healthy THEN
        (* Degraded 1oo1 Single-Channel Mode (C Only) *)
        bTMR5_Degraded_2oo2 := FALSE;
        bTMR5_Degraded_1oo1 := TRUE;
        bTMR5_TotalFailure  := FALSE;
        rTMR5_Voted_Raw := rTMR5_ChC_Val;
    ELSE
        (* Critical Total Triad Failure: Latch Last Valid Value & Alarm *)
        bTMR5_Degraded_2oo2 := FALSE;
        bTMR5_Degraded_1oo1 := FALSE;
        bTMR5_TotalFailure  := TRUE;
        rTMR5_Voted_Raw     := rTMR5_Voted_Last;
    END_IF;

    (* First-Scan Bumpless Seeding *)
    IF udiScanCounter <= 1 THEN
        rTMR5_Voted_Last := rTMR5_Voted_Raw;
    END_IF;

    (* Bumpless Slew Rate Limiting Filter *)
    IF (rTMR5_Voted_Raw - rTMR5_Voted_Last) > (30.000 * rDeltaTime_sec) THEN
        rTMR5_Voted_Last := rTMR5_Voted_Last + (30.000 * rDeltaTime_sec);
    ELSIF (rTMR5_Voted_Raw - rTMR5_Voted_Last) < (-30.000 * rDeltaTime_sec) THEN
        rTMR5_Voted_Last := rTMR5_Voted_Last - (30.000 * rDeltaTime_sec);
    ELSE
        rTMR5_Voted_Last := rTMR5_Voted_Raw;
    END_IF;

    (* Assign Final Calibrated Output *)
    rVoted_RakeHeight_mm := rTMR5_Voted_Last;


(* ================================================================================================= *)
(* PHASE 2: FIRST-PRINCIPLES CYBER-PHYSICAL OBSERVER & MULTI-PHYSICS POROUS BED DYNAMICS           *)
(* ================================================================================================= *)
(* Incorporates:                                                                                     *)
(*  1. Dynamic wort viscosity calculation mu(T, Plato) in [Pa*s]                                    *)
(*  2. Spent grain cake compressibility & specific cake resistance alpha_c [m/kg]                    *)
(*  3. Kozeny-Carman grain bed void fraction & porous media Darcy permeability K [m2] & [Darcy]     *)
(*  4. Darcy superficial filtration velocity and volumetric runoff model Q_darcy [hl/h]              *)
(*  5. Plato extract sugar dilution mass balance in 500 hl vessel [kg] & [Plato]                     *)
(*  6. Amylase enzyme Arrhenius thermal deactivation kinetics during 78 C mash-out                  *)
(*  7. 8x8 Discrete State-Space Luenberger/Kalman Innovation Observer (x[k+1] = Ax + Bu + L*(y - Cx)) *)
(* ================================================================================================= *)

    (* ----------------------------------------------------------------------------------------- *)
    (* 1. DYNAMIC WORT VISCOSITY POLYNOMIAL mu(T, Plato)                                         *)
    (* ----------------------------------------------------------------------------------------- *)
    (* Water base viscosity at temperature T [Pa*s] via Andrade-type exponential *)
    VAR_TEMP
        rT_Cels             : REAL;
        rT_Kelv             : REAL;
        rMu_Water           : REAL;
        rPlato_Curr         : REAL;
        rMu_Wort            : REAL;
        rDeltaP_Eff_mbar    : REAL;
        rDeltaP_Pa          : REAL;
        rAlpha_Cake         : REAL;
        rBed_Porosity       : REAL;
        rPermeability_m2    : REAL;
        rDarcy_Velocity_ms  : REAL;
        rQ_Darcy_Model_hlh  : REAL;
        rRake_CutEfficiency : REAL;
        rKd_Alpha           : REAL;
        rKd_Beta            : REAL;
        rExtract_Rate_kgs   : REAL;
        rExtract_Extracted_kg : REAL;
        rState_Temp         : REAL;
        rInnov_0            : REAL;
        rInnov_1            : REAL;
        rInnov_2            : REAL;
        rInnov_3            : REAL;
    END_VAR

    (* Temperature boundary clamping for viscosity model [deg C] *)
    rT_Cels := rVoted_SpargeWaterTemp_degC;
    IF rT_Cels < 20.0 THEN
        rT_Cels := 20.0;
    ELSIF rT_Cels > 95.0 THEN
        rT_Cels := 95.0;
    END_IF;
    rT_Kelv := rT_Cels + 273.15;

    (* Water viscosity Andrade correlation *)
    rMu_Water := 0.001792 * EXP(-0.0245 * (rT_Cels - 20.0));

    (* Wort extract gravity Plato clamping *)
    rPlato_Curr := rDT_WortDensity_Plato;
    IF rPlato_Curr < 0.50 THEN
        rPlato_Curr := 0.50;
    ELSIF rPlato_Curr > 26.0 THEN
        rPlato_Curr := 26.0;
    END_IF;

    (* Dynamic wort viscosity with extract sugar concentration scaling [Pa*s] *)
    rMu_Wort := rMu_Water * (1.0000 + (0.0242 * rPlato_Curr) + (0.000350 * rPlato_Curr * rPlato_Curr));
    rObs_DynamicViscosity_mPas := rMu_Wort * 1000.0; (* Convert to [mPa*s] = [cP] *)

    (* ----------------------------------------------------------------------------------------- *)
    (* 2. SPENT GRAIN CAKE COMPRESSIBILITY & SPECIFIC RESISTANCE OBSERVER                         *)
    (* ----------------------------------------------------------------------------------------- *)
    rDeltaP_Eff_mbar := rVoted_Bed_DiffPress_mbar;
    IF rDeltaP_Eff_mbar < 0.10 THEN
        rDeltaP_Eff_mbar := 0.10;
    ELSIF rDeltaP_Eff_mbar > 80.0 THEN
        rDeltaP_Eff_mbar := 80.0;
    END_IF;
    rDeltaP_Pa := rDeltaP_Eff_mbar * 100.0; (* 1 mbar = 100 Pa *)

    (* Specific cake filtration resistance alpha_c = alpha_0 * (1 + beta * dP^n) [m/kg] *)
    rAlpha_Cake := rPhys_CakeCompress_Alpha0 * (1.0000 + (0.0450 * EXPT(rDeltaP_Eff_mbar, rPhys_CompressibilityFactor_n)));
    rObs_SpecificCakeResistance := rAlpha_Cake;

    (* Rake knife agitation restoration factor *)
    (* Deep cutting knives break compressed horizontal layers, restoring porosity *)
    rRake_CutEfficiency := (rVoted_RakeHeight_mm / rPhys_NominalBedHeight_m) * (rST_RakeRotationalSpeed_rpm / 3.50);
    IF rRake_CutEfficiency < 0.0 THEN
        rRake_CutEfficiency := 0.0;
    ELSIF rRake_CutEfficiency > 1.20 THEN
        rRake_CutEfficiency := 1.20;
    END_IF;

    (* Void fraction / porosity: eps = eps_0 - c_comp * ln(1 + dP) + rake_gain *)
    rBed_Porosity := rPhys_BedPorosity_Eps0 - (rPhys_CompressCoeff_mbar * LN(1.0000 + (rDeltaP_Eff_mbar * 0.125))) + (rPhys_RakeShearEfficiency * rRake_CutEfficiency);
    IF rBed_Porosity < 0.180 THEN
        rBed_Porosity := 0.180; (* Grain bed severely compacted / blinded limit *)
    ELSIF rBed_Porosity > 0.520 THEN
        rBed_Porosity := 0.520; (* Loose floating grain limit *)
    END_IF;
    rObs_BedPorosity := rBed_Porosity;
    rBedCompaction_Index := (1.0000 - (rBed_Porosity / rPhys_BedPorosity_Eps0)) * 100.0;

    (* ----------------------------------------------------------------------------------------- *)
    (* 3. KOZENY-CARMAN POROUS PERMEABILITY & DARCY VOLUMETRIC RUNOFF                             *)
    (* ----------------------------------------------------------------------------------------- *)
    (* Darcy Permeability K(eps) = K_0 * (eps^3 / (1 - eps)^2) / (eps_0^3 / (1 - eps_0)^2) *)
    rPermeability_m2 := rPhys_Permeability_K0_m2 * ((rBed_Porosity * rBed_Porosity * rBed_Porosity) / ((1.0000 - rBed_Porosity) * (1.0000 - rBed_Porosity))) / ((rPhys_BedPorosity_Eps0 * rPhys_BedPorosity_Eps0 * rPhys_BedPorosity_Eps0) / ((1.0000 - rPhys_BedPorosity_Eps0) * (1.0000 - rPhys_BedPorosity_Eps0)));
    IF rPermeability_m2 < 1.0E-14 THEN
        rPermeability_m2 := 1.0E-14;
    END_IF;
    rGrainBed_Permeability_Darcy := rPermeability_m2 * 1.01325E+12; (* Convert m2 to Darcy *)

    (* Darcy superficial velocity v = K * DeltaP / (mu * L_bed) [m/s] *)
    rDarcy_Velocity_ms := (rPermeability_m2 * rDeltaP_Pa) / (rMu_Wort * rPhys_NominalBedHeight_m);
    (* Volumetric flow Q = v * A_tun * 36.0 [hl/h] (since 1 m3/s = 36,000 hl/h) *)
    rQ_Darcy_Model_hlh := rDarcy_Velocity_ms * rPhys_FalseBottomArea_m2 * 36.0;
    IF rQ_Darcy_Model_hlh < 0.0 THEN
        rQ_Darcy_Model_hlh := 0.0;
    ELSIF rQ_Darcy_Model_hlh > 350.0 THEN
        rQ_Darcy_Model_hlh := 350.0;
    END_IF;

    (* ----------------------------------------------------------------------------------------- *)
    (* 4. EXTRACT GRAVITY DILUTION MASS BALANCE & SUGAR RECOVERY                                  *)
    (* ----------------------------------------------------------------------------------------- *)
    (* Extract recovery rate: dM/dt = Q_wort * rho * (Plato / 100) [kg/s] *)
    rExtract_Rate_kgs := (rFT_WortRunoff_hlh * (100.0 / 3600.0)) * (rPhys_GrainDensity_kgm3 * 0.001) * (rPlato_Curr * 0.010);
    rExtract_Extracted_kg := rExtract_Extracted_kg + (rExtract_Rate_kgs * rDeltaTime_sec);
    IF rExtract_Extracted_kg > rExtract_TotalSolubleMalt_kg THEN
        rExtract_Extracted_kg := rExtract_TotalSolubleMalt_kg;
    END_IF;
    rExtract_ResidualMalt_kg := rExtract_TotalSolubleMalt_kg - rExtract_Extracted_kg;

    (* Sparging dynamic dilution model: extract gravity drops as hot liquor is sprayed *)
    IF (iCurrentPackML_State = 8 OR iCurrentPackML_State = 9) AND (rFT_SpargeWater_hlh > 5.0) THEN
        rExtract_Current_Plato_Model := rExtract_Current_Plato_Model - ((rFT_SpargeWater_hlh / 500.0) * rExtract_Current_Plato_Model * 0.00025 * rDeltaTime_sec);
        IF rExtract_Current_Plato_Model < 0.80 THEN
            rExtract_Current_Plato_Model := 0.80;
        END_IF;
    ELSE
        rExtract_Current_Plato_Model := rPlato_Curr;
    END_IF;
    rCurrent_Extract_Plato := rExtract_Current_Plato_Model;

    (* ----------------------------------------------------------------------------------------- *)
    (* 5. AMYLASE ENZYME ARRHENIUS THERMAL DEACTIVATION KINETICS (78 deg C MASH-OUT)              *)
    (* ----------------------------------------------------------------------------------------- *)
    (* Rate constant kd = A * exp(-Ea / (R * T_Kelvin)) [1/s] *)
    rKd_Alpha := rEnz_AlphaAmylase_A * EXP(-rEnz_AlphaAmylase_Ea / (rPhys_GasConstant_R * rT_Kelv));
    rKd_Beta  := rEnz_BetaAmylase_A  * EXP(-rEnz_BetaAmylase_Ea  / (rPhys_GasConstant_R * rT_Kelv));

    (* Discrete integration of surviving enzyme activity fraction *)
    rEnz_AlphaAmylase_Activity_pct := rEnz_AlphaAmylase_Activity_pct * EXP(-rKd_Alpha * rDeltaTime_sec);
    IF rEnz_AlphaAmylase_Activity_pct < 0.010 THEN
        rEnz_AlphaAmylase_Activity_pct := 0.010;
    END_IF;

    rEnz_BetaAmylase_Activity_pct := rEnz_BetaAmylase_Activity_pct * EXP(-rKd_Beta * rDeltaTime_sec);
    IF rEnz_BetaAmylase_Activity_pct < 0.001 THEN
        rEnz_BetaAmylase_Activity_pct := 0.001;
    END_IF;

    (* Combined enzyme denaturation percentage *)
    rEnzymeDeactivation_Pct := 100.00 - ((0.60 * rEnz_AlphaAmylase_Activity_pct) + (0.40 * rEnz_BetaAmylase_Activity_pct));
    IF rEnzymeDeactivation_Pct > 100.0 THEN
        rEnzymeDeactivation_Pct := 100.0;
    END_IF;

    (* ----------------------------------------------------------------------------------------- *)
    (* 6. 8x8 DISCRETE STATE-SPACE MATRIX PROPAGATION & INNOVATION OBSERVER                     *)
    (* ----------------------------------------------------------------------------------------- *)
    (* Prepare physical input vector u[k] *)
    vecU[0] := rVoted_RakeHeight_mm;         (* Actuator feedback: Rake knife height [mm] *)
    vecU[1] := rST_RakeRotationalSpeed_rpm;   (* Actuator feedback: Rake speed [rpm] *)
    vecU[2] := rCmd_WortRunoff_ThrottleValve_pct; (* Actuator command: Runoff valve [%] *)

    (* Prepare measured output vector y_meas[k] *)
    vecY_Meas[0] := rVoted_Bed_DiffPress_mbar;   (* y0: Bed differential pressure [mbar] *)
    vecY_Meas[1] := rFT_WortRunoff_hlh;          (* y1: Clarified wort runoff flow [hl/h] *)
    vecY_Meas[2] := rVoted_WortTurbidity_EBC;    (* y2: Wort optical turbidity [EBC] *)
    vecY_Meas[3] := rDT_WortDensity_Plato;       (* y3: Wort extract gravity [Plato] *)

    (* Predicted Measurement Output: y_pred = C * x + D * u *)
    vecY_Pred[0] := (matC[0, 0] * vecX[0]) + (matC[0, 1] * vecX[1]) + (matC[0, 2] * vecX[2]) + (matC[0, 3] * vecX[3]) + (matC[0, 4] * vecX[4]) + (matC[0, 5] * vecX[5]) + (matC[0, 6] * vecX[6]) + (matC[0, 7] * vecX[7]) + (matD[0, 0] * vecU[0]) + (matD[0, 1] * vecU[1]) + (matD[0, 2] * vecU[2]);
    vecY_Pred[1] := (matC[1, 0] * vecX[0]) + (matC[1, 1] * vecX[1]) + (matC[1, 2] * vecX[2]) + (matC[1, 3] * vecX[3]) + (matC[1, 4] * vecX[4]) + (matC[1, 5] * vecX[5]) + (matC[1, 6] * vecX[6]) + (matC[1, 7] * vecX[7]) + (matD[1, 0] * vecU[0]) + (matD[1, 1] * vecU[1]) + (matD[1, 2] * vecU[2]);
    vecY_Pred[2] := (matC[2, 0] * vecX[0]) + (matC[2, 1] * vecX[1]) + (matC[2, 2] * vecX[2]) + (matC[2, 3] * vecX[3]) + (matC[2, 4] * vecX[4]) + (matC[2, 5] * vecX[5]) + (matC[2, 6] * vecX[6]) + (matC[2, 7] * vecX[7]) + (matD[2, 0] * vecU[0]) + (matD[2, 1] * vecU[1]) + (matD[2, 2] * vecU[2]);
    vecY_Pred[3] := (matC[3, 0] * vecX[0]) + (matC[3, 1] * vecX[1]) + (matC[3, 2] * vecX[2]) + (matC[3, 3] * vecX[3]) + (matC[3, 4] * vecX[4]) + (matC[3, 5] * vecX[5]) + (matC[3, 6] * vecX[6]) + (matC[3, 7] * vecX[7]) + (matD[3, 0] * vecU[0]) + (matD[3, 1] * vecU[1]) + (matD[3, 2] * vecU[2]);

    (* Innovation Error: y_innov = y_meas - y_pred *)
    rInnov_0 := vecY_Meas[0] - vecY_Pred[0];
    rInnov_1 := vecY_Meas[1] - vecY_Pred[1];
    rInnov_2 := vecY_Meas[2] - vecY_Pred[2];
    rInnov_3 := vecY_Meas[3] - vecY_Pred[3];
    vecY_Innov[0] := rInnov_0;
    vecY_Innov[1] := rInnov_1;
    vecY_Innov[2] := rInnov_2;
    vecY_Innov[3] := rInnov_3;

    (* State Vector Propagation: x[k+1] = A * x[k] + B * u[k] + L * y_innov *)
    (* State x[0] update *)
    rState_Temp := ((matA[0, 0] * vecX[0]) + (matA[0, 1] * vecX[1]) + (matA[0, 2] * vecX[2]) + (matA[0, 3] * vecX[3]) + (matA[0, 4] * vecX[4]) + (matA[0, 5] * vecX[5]) + (matA[0, 6] * vecX[6]) + (matA[0, 7] * vecX[7])) + ((matB[0, 0] * vecU[0]) + (matB[0, 1] * vecU[1]) + (matB[0, 2] * vecU[2])) + ((matL[0, 0] * vecY_Innov[0]) + (matL[0, 1] * vecY_Innov[1]) + (matL[0, 2] * vecY_Innov[2]) + (matL[0, 3] * vecY_Innov[3]));
    IF rState_Temp < 0.0 THEN rState_Temp := 0.0; ELSIF rState_Temp > 85.0 THEN rState_Temp := 85.0; END_IF;
    vecX_Next[0] := rState_Temp;
    (* State x[1] update *)
    rState_Temp := ((matA[1, 0] * vecX[0]) + (matA[1, 1] * vecX[1]) + (matA[1, 2] * vecX[2]) + (matA[1, 3] * vecX[3]) + (matA[1, 4] * vecX[4]) + (matA[1, 5] * vecX[5]) + (matA[1, 6] * vecX[6]) + (matA[1, 7] * vecX[7])) + ((matB[1, 0] * vecU[0]) + (matB[1, 1] * vecU[1]) + (matB[1, 2] * vecU[2])) + ((matL[1, 0] * vecY_Innov[0]) + (matL[1, 1] * vecY_Innov[1]) + (matL[1, 2] * vecY_Innov[2]) + (matL[1, 3] * vecY_Innov[3]));
    IF rState_Temp < 0.15 THEN rState_Temp := 0.15; ELSIF rState_Temp > 0.55 THEN rState_Temp := 0.55; END_IF;
    vecX_Next[1] := rState_Temp;
    (* State x[2] update *)
    rState_Temp := ((matA[2, 0] * vecX[0]) + (matA[2, 1] * vecX[1]) + (matA[2, 2] * vecX[2]) + (matA[2, 3] * vecX[3]) + (matA[2, 4] * vecX[4]) + (matA[2, 5] * vecX[5]) + (matA[2, 6] * vecX[6]) + (matA[2, 7] * vecX[7])) + ((matB[2, 0] * vecU[0]) + (matB[2, 1] * vecU[1]) + (matB[2, 2] * vecU[2])) + ((matL[2, 0] * vecY_Innov[0]) + (matL[2, 1] * vecY_Innov[1]) + (matL[2, 2] * vecY_Innov[2]) + (matL[2, 3] * vecY_Innov[3]));
    IF rState_Temp < 0.0 THEN rState_Temp := 0.0; ELSIF rState_Temp > 380.0 THEN rState_Temp := 380.0; END_IF;
    vecX_Next[2] := rState_Temp;
    (* State x[3] update *)
    rState_Temp := ((matA[3, 0] * vecX[0]) + (matA[3, 1] * vecX[1]) + (matA[3, 2] * vecX[2]) + (matA[3, 3] * vecX[3]) + (matA[3, 4] * vecX[4]) + (matA[3, 5] * vecX[5]) + (matA[3, 6] * vecX[6]) + (matA[3, 7] * vecX[7])) + ((matB[3, 0] * vecU[0]) + (matB[3, 1] * vecU[1]) + (matB[3, 2] * vecU[2])) + ((matL[3, 0] * vecY_Innov[0]) + (matL[3, 1] * vecY_Innov[1]) + (matL[3, 2] * vecY_Innov[2]) + (matL[3, 3] * vecY_Innov[3]));
    IF rState_Temp < 0.1 THEN rState_Temp := 0.1; ELSIF rState_Temp > 250.0 THEN rState_Temp := 250.0; END_IF;
    vecX_Next[3] := rState_Temp;
    (* State x[4] update *)
    rState_Temp := ((matA[4, 0] * vecX[0]) + (matA[4, 1] * vecX[1]) + (matA[4, 2] * vecX[2]) + (matA[4, 3] * vecX[3]) + (matA[4, 4] * vecX[4]) + (matA[4, 5] * vecX[5]) + (matA[4, 6] * vecX[6]) + (matA[4, 7] * vecX[7])) + ((matB[4, 0] * vecU[0]) + (matB[4, 1] * vecU[1]) + (matB[4, 2] * vecU[2])) + ((matL[4, 0] * vecY_Innov[0]) + (matL[4, 1] * vecY_Innov[1]) + (matL[4, 2] * vecY_Innov[2]) + (matL[4, 3] * vecY_Innov[3]));
    IF rState_Temp < 0.2 THEN rState_Temp := 0.2; ELSIF rState_Temp > 28.0 THEN rState_Temp := 28.0; END_IF;
    vecX_Next[4] := rState_Temp;
    (* State x[5] update *)
    rState_Temp := ((matA[5, 0] * vecX[0]) + (matA[5, 1] * vecX[1]) + (matA[5, 2] * vecX[2]) + (matA[5, 3] * vecX[3]) + (matA[5, 4] * vecX[4]) + (matA[5, 5] * vecX[5]) + (matA[5, 6] * vecX[6]) + (matA[5, 7] * vecX[7])) + ((matB[5, 0] * vecU[0]) + (matB[5, 1] * vecU[1]) + (matB[5, 2] * vecU[2])) + ((matL[5, 0] * vecY_Innov[0]) + (matL[5, 1] * vecY_Innov[1]) + (matL[5, 2] * vecY_Innov[2]) + (matL[5, 3] * vecY_Innov[3]));
    IF rState_Temp < 15.0 THEN rState_Temp := 15.0; ELSIF rState_Temp > 98.0 THEN rState_Temp := 98.0; END_IF;
    vecX_Next[5] := rState_Temp;
    (* State x[6] update *)
    rState_Temp := ((matA[6, 0] * vecX[0]) + (matA[6, 1] * vecX[1]) + (matA[6, 2] * vecX[2]) + (matA[6, 3] * vecX[3]) + (matA[6, 4] * vecX[4]) + (matA[6, 5] * vecX[5]) + (matA[6, 6] * vecX[6]) + (matA[6, 7] * vecX[7])) + ((matB[6, 0] * vecU[0]) + (matB[6, 1] * vecU[1]) + (matB[6, 2] * vecU[2])) + ((matL[6, 0] * vecY_Innov[0]) + (matL[6, 1] * vecY_Innov[1]) + (matL[6, 2] * vecY_Innov[2]) + (matL[6, 3] * vecY_Innov[3]));
    IF rState_Temp < 0.0 THEN rState_Temp := 0.0; ELSIF rState_Temp > 600.0 THEN rState_Temp := 600.0; END_IF;
    vecX_Next[6] := rState_Temp;
    (* State x[7] update *)
    rState_Temp := ((matA[7, 0] * vecX[0]) + (matA[7, 1] * vecX[1]) + (matA[7, 2] * vecX[2]) + (matA[7, 3] * vecX[3]) + (matA[7, 4] * vecX[4]) + (matA[7, 5] * vecX[5]) + (matA[7, 6] * vecX[6]) + (matA[7, 7] * vecX[7])) + ((matB[7, 0] * vecU[0]) + (matB[7, 1] * vecU[1]) + (matB[7, 2] * vecU[2])) + ((matL[7, 0] * vecY_Innov[0]) + (matL[7, 1] * vecY_Innov[1]) + (matL[7, 2] * vecY_Innov[2]) + (matL[7, 3] * vecY_Innov[3]));
    IF rState_Temp < 0.0 THEN rState_Temp := 0.0; ELSIF rState_Temp > 100.0 THEN rState_Temp := 100.0; END_IF;
    vecX_Next[7] := rState_Temp;

    (* Commit Updated State Vector *)
    vecX[0] := vecX_Next[0];
    vecX[1] := vecX_Next[1];
    vecX[2] := vecX_Next[2];
    vecX[3] := vecX_Next[3];
    vecX[4] := vecX_Next[4];
    vecX[5] := vecX_Next[5];
    vecX[6] := vecX_Next[6];
    vecX[7] := vecX_Next[7];

    (* Export Observer Telemetry to Outputs *)
    rObs_EstimatedDeltaP_mbar := vecX[0];


(* ================================================================================================= *)
(* PHASE 3: RECEDING-HORIZON MODEL PREDICTIVE CONTROL (MPC) WITH UNROLLED PGD & SLEW LIMITS        *)
(* ================================================================================================= *)
(* Horizon N = 8 unrolled optimization across 8 states and 3 control actuators:                     *)
(*  Actuators:                                                                                       *)
(*   u[0] = Rake knife height position servo (Zrake) [15.0..450.0 mm]                               *)
(*   u[1] = Rake machine rotation speed inverter (Wrake) [0.10..3.50 rpm]                           *)
(*   u[2] = Clarified wort runoff pneumatic throttle valve (Vrunoff) [0.0..100.0 %]                 *)
(*  Controlled Objectives:                                                                           *)
(*   - Maintain grain bed differential pressure below critical threshold (SP = 22.0 mbar)           *)
(*   - Regulate wort runoff flow rate to target recipe value (SP = 150.0 hl/h)                      *)
(*   - Suppress optical turbidity breakthrough (SP <= 8.0 EBC)                                      *)
(*   - Minimize mechanical shear stress on grain bed and drive torque                              *)
(* ================================================================================================= *)

    VAR_TEMP
        rStepCost_X         : REAL;
        rStepCost_U         : REAL;
        rTotal_J            : REAL;
        rGradNormSq         : REAL;
        rTempStatePred      : REAL;
        rTempLambda         : REAL;
        rTempGradU          : REAL;
        rDeltaU0            : REAL;
        rDeltaU1            : REAL;
        rDeltaU2            : REAL;
    END_VAR

    (* Dynamic Recipe Setpoint Updating *)
    rMPC_StateRef[0] := rMaxDeltaP_Limit_mbar * 0.65; (* Target dP around 24.7 mbar *)
    rMPC_StateRef[1] := 0.380;                        (* Target bed porosity void fraction *)
    rMPC_StateRef[2] := rTargetRunoffFlow_hlh;        (* Target volumetric runoff [hl/h] *)
    rMPC_StateRef[3] := rTargetTurbidity_EBC;         (* Target optical turbidity [EBC] *)
    rMPC_StateRef[4] := rCurrent_Extract_Plato;       (* Target extract gravity tracking *)
    rMPC_StateRef[5] := rSpargeWaterTemp_SP_degC;     (* Bed core temperature target [deg C] *)
    rMPC_StateRef[6] := 140.0;                        (* Nominal rake mechanical resistance [Nm] *)
    rMPC_StateRef[7] := 85.0;                         (* Residual enzyme activity target [%] *)

    (* Seed State Horizon k=0 from Observer State Vector *)
    rMPC_StatePred[0, 0] := vecX[0];
    rMPC_StatePred[0, 1] := vecX[1];
    rMPC_StatePred[0, 2] := vecX[2];
    rMPC_StatePred[0, 3] := vecX[3];
    rMPC_StatePred[0, 4] := vecX[4];
    rMPC_StatePred[0, 5] := vecX[5];
    rMPC_StatePred[0, 6] := vecX[6];
    rMPC_StatePred[0, 7] := vecX[7];

    (* ----------------------------------------------------------------------------------------- *)
    (* 1. UNROLLED FORWARD STATE TRAJECTORY SIMULATION (k = 0 to 7)                              *)
    (* ----------------------------------------------------------------------------------------- *)
    (* Step k = 0 -> 1 State Propagation *)
    rMPC_StatePred[1, 0] := (matA[0, 0] * rMPC_StatePred[0, 0]) + (matA[0, 1] * rMPC_StatePred[0, 1]) + (matA[0, 2] * rMPC_StatePred[0, 2]) + (matA[0, 3] * rMPC_StatePred[0, 3]) + (matA[0, 4] * rMPC_StatePred[0, 4]) + (matA[0, 5] * rMPC_StatePred[0, 5]) + (matA[0, 6] * rMPC_StatePred[0, 6]) + (matA[0, 7] * rMPC_StatePred[0, 7]) + (matB[0, 0] * rMPC_ControlPred[0, 0]) + (matB[0, 1] * rMPC_ControlPred[0, 1]) + (matB[0, 2] * rMPC_ControlPred[0, 2]);
    rMPC_StatePred[1, 1] := (matA[1, 0] * rMPC_StatePred[0, 0]) + (matA[1, 1] * rMPC_StatePred[0, 1]) + (matA[1, 2] * rMPC_StatePred[0, 2]) + (matA[1, 3] * rMPC_StatePred[0, 3]) + (matA[1, 4] * rMPC_StatePred[0, 4]) + (matA[1, 5] * rMPC_StatePred[0, 5]) + (matA[1, 6] * rMPC_StatePred[0, 6]) + (matA[1, 7] * rMPC_StatePred[0, 7]) + (matB[1, 0] * rMPC_ControlPred[0, 0]) + (matB[1, 1] * rMPC_ControlPred[0, 1]) + (matB[1, 2] * rMPC_ControlPred[0, 2]);
    rMPC_StatePred[1, 2] := (matA[2, 0] * rMPC_StatePred[0, 0]) + (matA[2, 1] * rMPC_StatePred[0, 1]) + (matA[2, 2] * rMPC_StatePred[0, 2]) + (matA[2, 3] * rMPC_StatePred[0, 3]) + (matA[2, 4] * rMPC_StatePred[0, 4]) + (matA[2, 5] * rMPC_StatePred[0, 5]) + (matA[2, 6] * rMPC_StatePred[0, 6]) + (matA[2, 7] * rMPC_StatePred[0, 7]) + (matB[2, 0] * rMPC_ControlPred[0, 0]) + (matB[2, 1] * rMPC_ControlPred[0, 1]) + (matB[2, 2] * rMPC_ControlPred[0, 2]);
    rMPC_StatePred[1, 3] := (matA[3, 0] * rMPC_StatePred[0, 0]) + (matA[3, 1] * rMPC_StatePred[0, 1]) + (matA[3, 2] * rMPC_StatePred[0, 2]) + (matA[3, 3] * rMPC_StatePred[0, 3]) + (matA[3, 4] * rMPC_StatePred[0, 4]) + (matA[3, 5] * rMPC_StatePred[0, 5]) + (matA[3, 6] * rMPC_StatePred[0, 6]) + (matA[3, 7] * rMPC_StatePred[0, 7]) + (matB[3, 0] * rMPC_ControlPred[0, 0]) + (matB[3, 1] * rMPC_ControlPred[0, 1]) + (matB[3, 2] * rMPC_ControlPred[0, 2]);
    rMPC_StatePred[1, 4] := (matA[4, 0] * rMPC_StatePred[0, 0]) + (matA[4, 1] * rMPC_StatePred[0, 1]) + (matA[4, 2] * rMPC_StatePred[0, 2]) + (matA[4, 3] * rMPC_StatePred[0, 3]) + (matA[4, 4] * rMPC_StatePred[0, 4]) + (matA[4, 5] * rMPC_StatePred[0, 5]) + (matA[4, 6] * rMPC_StatePred[0, 6]) + (matA[4, 7] * rMPC_StatePred[0, 7]) + (matB[4, 0] * rMPC_ControlPred[0, 0]) + (matB[4, 1] * rMPC_ControlPred[0, 1]) + (matB[4, 2] * rMPC_ControlPred[0, 2]);
    rMPC_StatePred[1, 5] := (matA[5, 0] * rMPC_StatePred[0, 0]) + (matA[5, 1] * rMPC_StatePred[0, 1]) + (matA[5, 2] * rMPC_StatePred[0, 2]) + (matA[5, 3] * rMPC_StatePred[0, 3]) + (matA[5, 4] * rMPC_StatePred[0, 4]) + (matA[5, 5] * rMPC_StatePred[0, 5]) + (matA[5, 6] * rMPC_StatePred[0, 6]) + (matA[5, 7] * rMPC_StatePred[0, 7]) + (matB[5, 0] * rMPC_ControlPred[0, 0]) + (matB[5, 1] * rMPC_ControlPred[0, 1]) + (matB[5, 2] * rMPC_ControlPred[0, 2]);
    rMPC_StatePred[1, 6] := (matA[6, 0] * rMPC_StatePred[0, 0]) + (matA[6, 1] * rMPC_StatePred[0, 1]) + (matA[6, 2] * rMPC_StatePred[0, 2]) + (matA[6, 3] * rMPC_StatePred[0, 3]) + (matA[6, 4] * rMPC_StatePred[0, 4]) + (matA[6, 5] * rMPC_StatePred[0, 5]) + (matA[6, 6] * rMPC_StatePred[0, 6]) + (matA[6, 7] * rMPC_StatePred[0, 7]) + (matB[6, 0] * rMPC_ControlPred[0, 0]) + (matB[6, 1] * rMPC_ControlPred[0, 1]) + (matB[6, 2] * rMPC_ControlPred[0, 2]);
    rMPC_StatePred[1, 7] := (matA[7, 0] * rMPC_StatePred[0, 0]) + (matA[7, 1] * rMPC_StatePred[0, 1]) + (matA[7, 2] * rMPC_StatePred[0, 2]) + (matA[7, 3] * rMPC_StatePred[0, 3]) + (matA[7, 4] * rMPC_StatePred[0, 4]) + (matA[7, 5] * rMPC_StatePred[0, 5]) + (matA[7, 6] * rMPC_StatePred[0, 6]) + (matA[7, 7] * rMPC_StatePred[0, 7]) + (matB[7, 0] * rMPC_ControlPred[0, 0]) + (matB[7, 1] * rMPC_ControlPred[0, 1]) + (matB[7, 2] * rMPC_ControlPred[0, 2]);

    (* Step k = 1 -> 2 State Propagation *)
    rMPC_StatePred[2, 0] := (matA[0, 0] * rMPC_StatePred[1, 0]) + (matA[0, 1] * rMPC_StatePred[1, 1]) + (matA[0, 2] * rMPC_StatePred[1, 2]) + (matA[0, 3] * rMPC_StatePred[1, 3]) + (matA[0, 4] * rMPC_StatePred[1, 4]) + (matA[0, 5] * rMPC_StatePred[1, 5]) + (matA[0, 6] * rMPC_StatePred[1, 6]) + (matA[0, 7] * rMPC_StatePred[1, 7]) + (matB[0, 0] * rMPC_ControlPred[1, 0]) + (matB[0, 1] * rMPC_ControlPred[1, 1]) + (matB[0, 2] * rMPC_ControlPred[1, 2]);
    rMPC_StatePred[2, 1] := (matA[1, 0] * rMPC_StatePred[1, 0]) + (matA[1, 1] * rMPC_StatePred[1, 1]) + (matA[1, 2] * rMPC_StatePred[1, 2]) + (matA[1, 3] * rMPC_StatePred[1, 3]) + (matA[1, 4] * rMPC_StatePred[1, 4]) + (matA[1, 5] * rMPC_StatePred[1, 5]) + (matA[1, 6] * rMPC_StatePred[1, 6]) + (matA[1, 7] * rMPC_StatePred[1, 7]) + (matB[1, 0] * rMPC_ControlPred[1, 0]) + (matB[1, 1] * rMPC_ControlPred[1, 1]) + (matB[1, 2] * rMPC_ControlPred[1, 2]);
    rMPC_StatePred[2, 2] := (matA[2, 0] * rMPC_StatePred[1, 0]) + (matA[2, 1] * rMPC_StatePred[1, 1]) + (matA[2, 2] * rMPC_StatePred[1, 2]) + (matA[2, 3] * rMPC_StatePred[1, 3]) + (matA[2, 4] * rMPC_StatePred[1, 4]) + (matA[2, 5] * rMPC_StatePred[1, 5]) + (matA[2, 6] * rMPC_StatePred[1, 6]) + (matA[2, 7] * rMPC_StatePred[1, 7]) + (matB[2, 0] * rMPC_ControlPred[1, 0]) + (matB[2, 1] * rMPC_ControlPred[1, 1]) + (matB[2, 2] * rMPC_ControlPred[1, 2]);
    rMPC_StatePred[2, 3] := (matA[3, 0] * rMPC_StatePred[1, 0]) + (matA[3, 1] * rMPC_StatePred[1, 1]) + (matA[3, 2] * rMPC_StatePred[1, 2]) + (matA[3, 3] * rMPC_StatePred[1, 3]) + (matA[3, 4] * rMPC_StatePred[1, 4]) + (matA[3, 5] * rMPC_StatePred[1, 5]) + (matA[3, 6] * rMPC_StatePred[1, 6]) + (matA[3, 7] * rMPC_StatePred[1, 7]) + (matB[3, 0] * rMPC_ControlPred[1, 0]) + (matB[3, 1] * rMPC_ControlPred[1, 1]) + (matB[3, 2] * rMPC_ControlPred[1, 2]);
    rMPC_StatePred[2, 4] := (matA[4, 0] * rMPC_StatePred[1, 0]) + (matA[4, 1] * rMPC_StatePred[1, 1]) + (matA[4, 2] * rMPC_StatePred[1, 2]) + (matA[4, 3] * rMPC_StatePred[1, 3]) + (matA[4, 4] * rMPC_StatePred[1, 4]) + (matA[4, 5] * rMPC_StatePred[1, 5]) + (matA[4, 6] * rMPC_StatePred[1, 6]) + (matA[4, 7] * rMPC_StatePred[1, 7]) + (matB[4, 0] * rMPC_ControlPred[1, 0]) + (matB[4, 1] * rMPC_ControlPred[1, 1]) + (matB[4, 2] * rMPC_ControlPred[1, 2]);
    rMPC_StatePred[2, 5] := (matA[5, 0] * rMPC_StatePred[1, 0]) + (matA[5, 1] * rMPC_StatePred[1, 1]) + (matA[5, 2] * rMPC_StatePred[1, 2]) + (matA[5, 3] * rMPC_StatePred[1, 3]) + (matA[5, 4] * rMPC_StatePred[1, 4]) + (matA[5, 5] * rMPC_StatePred[1, 5]) + (matA[5, 6] * rMPC_StatePred[1, 6]) + (matA[5, 7] * rMPC_StatePred[1, 7]) + (matB[5, 0] * rMPC_ControlPred[1, 0]) + (matB[5, 1] * rMPC_ControlPred[1, 1]) + (matB[5, 2] * rMPC_ControlPred[1, 2]);
    rMPC_StatePred[2, 6] := (matA[6, 0] * rMPC_StatePred[1, 0]) + (matA[6, 1] * rMPC_StatePred[1, 1]) + (matA[6, 2] * rMPC_StatePred[1, 2]) + (matA[6, 3] * rMPC_StatePred[1, 3]) + (matA[6, 4] * rMPC_StatePred[1, 4]) + (matA[6, 5] * rMPC_StatePred[1, 5]) + (matA[6, 6] * rMPC_StatePred[1, 6]) + (matA[6, 7] * rMPC_StatePred[1, 7]) + (matB[6, 0] * rMPC_ControlPred[1, 0]) + (matB[6, 1] * rMPC_ControlPred[1, 1]) + (matB[6, 2] * rMPC_ControlPred[1, 2]);
    rMPC_StatePred[2, 7] := (matA[7, 0] * rMPC_StatePred[1, 0]) + (matA[7, 1] * rMPC_StatePred[1, 1]) + (matA[7, 2] * rMPC_StatePred[1, 2]) + (matA[7, 3] * rMPC_StatePred[1, 3]) + (matA[7, 4] * rMPC_StatePred[1, 4]) + (matA[7, 5] * rMPC_StatePred[1, 5]) + (matA[7, 6] * rMPC_StatePred[1, 6]) + (matA[7, 7] * rMPC_StatePred[1, 7]) + (matB[7, 0] * rMPC_ControlPred[1, 0]) + (matB[7, 1] * rMPC_ControlPred[1, 1]) + (matB[7, 2] * rMPC_ControlPred[1, 2]);

    (* Step k = 2 -> 3 State Propagation *)
    rMPC_StatePred[3, 0] := (matA[0, 0] * rMPC_StatePred[2, 0]) + (matA[0, 1] * rMPC_StatePred[2, 1]) + (matA[0, 2] * rMPC_StatePred[2, 2]) + (matA[0, 3] * rMPC_StatePred[2, 3]) + (matA[0, 4] * rMPC_StatePred[2, 4]) + (matA[0, 5] * rMPC_StatePred[2, 5]) + (matA[0, 6] * rMPC_StatePred[2, 6]) + (matA[0, 7] * rMPC_StatePred[2, 7]) + (matB[0, 0] * rMPC_ControlPred[2, 0]) + (matB[0, 1] * rMPC_ControlPred[2, 1]) + (matB[0, 2] * rMPC_ControlPred[2, 2]);
    rMPC_StatePred[3, 1] := (matA[1, 0] * rMPC_StatePred[2, 0]) + (matA[1, 1] * rMPC_StatePred[2, 1]) + (matA[1, 2] * rMPC_StatePred[2, 2]) + (matA[1, 3] * rMPC_StatePred[2, 3]) + (matA[1, 4] * rMPC_StatePred[2, 4]) + (matA[1, 5] * rMPC_StatePred[2, 5]) + (matA[1, 6] * rMPC_StatePred[2, 6]) + (matA[1, 7] * rMPC_StatePred[2, 7]) + (matB[1, 0] * rMPC_ControlPred[2, 0]) + (matB[1, 1] * rMPC_ControlPred[2, 1]) + (matB[1, 2] * rMPC_ControlPred[2, 2]);
    rMPC_StatePred[3, 2] := (matA[2, 0] * rMPC_StatePred[2, 0]) + (matA[2, 1] * rMPC_StatePred[2, 1]) + (matA[2, 2] * rMPC_StatePred[2, 2]) + (matA[2, 3] * rMPC_StatePred[2, 3]) + (matA[2, 4] * rMPC_StatePred[2, 4]) + (matA[2, 5] * rMPC_StatePred[2, 5]) + (matA[2, 6] * rMPC_StatePred[2, 6]) + (matA[2, 7] * rMPC_StatePred[2, 7]) + (matB[2, 0] * rMPC_ControlPred[2, 0]) + (matB[2, 1] * rMPC_ControlPred[2, 1]) + (matB[2, 2] * rMPC_ControlPred[2, 2]);
    rMPC_StatePred[3, 3] := (matA[3, 0] * rMPC_StatePred[2, 0]) + (matA[3, 1] * rMPC_StatePred[2, 1]) + (matA[3, 2] * rMPC_StatePred[2, 2]) + (matA[3, 3] * rMPC_StatePred[2, 3]) + (matA[3, 4] * rMPC_StatePred[2, 4]) + (matA[3, 5] * rMPC_StatePred[2, 5]) + (matA[3, 6] * rMPC_StatePred[2, 6]) + (matA[3, 7] * rMPC_StatePred[2, 7]) + (matB[3, 0] * rMPC_ControlPred[2, 0]) + (matB[3, 1] * rMPC_ControlPred[2, 1]) + (matB[3, 2] * rMPC_ControlPred[2, 2]);
    rMPC_StatePred[3, 4] := (matA[4, 0] * rMPC_StatePred[2, 0]) + (matA[4, 1] * rMPC_StatePred[2, 1]) + (matA[4, 2] * rMPC_StatePred[2, 2]) + (matA[4, 3] * rMPC_StatePred[2, 3]) + (matA[4, 4] * rMPC_StatePred[2, 4]) + (matA[4, 5] * rMPC_StatePred[2, 5]) + (matA[4, 6] * rMPC_StatePred[2, 6]) + (matA[4, 7] * rMPC_StatePred[2, 7]) + (matB[4, 0] * rMPC_ControlPred[2, 0]) + (matB[4, 1] * rMPC_ControlPred[2, 1]) + (matB[4, 2] * rMPC_ControlPred[2, 2]);
    rMPC_StatePred[3, 5] := (matA[5, 0] * rMPC_StatePred[2, 0]) + (matA[5, 1] * rMPC_StatePred[2, 1]) + (matA[5, 2] * rMPC_StatePred[2, 2]) + (matA[5, 3] * rMPC_StatePred[2, 3]) + (matA[5, 4] * rMPC_StatePred[2, 4]) + (matA[5, 5] * rMPC_StatePred[2, 5]) + (matA[5, 6] * rMPC_StatePred[2, 6]) + (matA[5, 7] * rMPC_StatePred[2, 7]) + (matB[5, 0] * rMPC_ControlPred[2, 0]) + (matB[5, 1] * rMPC_ControlPred[2, 1]) + (matB[5, 2] * rMPC_ControlPred[2, 2]);
    rMPC_StatePred[3, 6] := (matA[6, 0] * rMPC_StatePred[2, 0]) + (matA[6, 1] * rMPC_StatePred[2, 1]) + (matA[6, 2] * rMPC_StatePred[2, 2]) + (matA[6, 3] * rMPC_StatePred[2, 3]) + (matA[6, 4] * rMPC_StatePred[2, 4]) + (matA[6, 5] * rMPC_StatePred[2, 5]) + (matA[6, 6] * rMPC_StatePred[2, 6]) + (matA[6, 7] * rMPC_StatePred[2, 7]) + (matB[6, 0] * rMPC_ControlPred[2, 0]) + (matB[6, 1] * rMPC_ControlPred[2, 1]) + (matB[6, 2] * rMPC_ControlPred[2, 2]);
    rMPC_StatePred[3, 7] := (matA[7, 0] * rMPC_StatePred[2, 0]) + (matA[7, 1] * rMPC_StatePred[2, 1]) + (matA[7, 2] * rMPC_StatePred[2, 2]) + (matA[7, 3] * rMPC_StatePred[2, 3]) + (matA[7, 4] * rMPC_StatePred[2, 4]) + (matA[7, 5] * rMPC_StatePred[2, 5]) + (matA[7, 6] * rMPC_StatePred[2, 6]) + (matA[7, 7] * rMPC_StatePred[2, 7]) + (matB[7, 0] * rMPC_ControlPred[2, 0]) + (matB[7, 1] * rMPC_ControlPred[2, 1]) + (matB[7, 2] * rMPC_ControlPred[2, 2]);

    (* Step k = 3 -> 4 State Propagation *)
    rMPC_StatePred[4, 0] := (matA[0, 0] * rMPC_StatePred[3, 0]) + (matA[0, 1] * rMPC_StatePred[3, 1]) + (matA[0, 2] * rMPC_StatePred[3, 2]) + (matA[0, 3] * rMPC_StatePred[3, 3]) + (matA[0, 4] * rMPC_StatePred[3, 4]) + (matA[0, 5] * rMPC_StatePred[3, 5]) + (matA[0, 6] * rMPC_StatePred[3, 6]) + (matA[0, 7] * rMPC_StatePred[3, 7]) + (matB[0, 0] * rMPC_ControlPred[3, 0]) + (matB[0, 1] * rMPC_ControlPred[3, 1]) + (matB[0, 2] * rMPC_ControlPred[3, 2]);
    rMPC_StatePred[4, 1] := (matA[1, 0] * rMPC_StatePred[3, 0]) + (matA[1, 1] * rMPC_StatePred[3, 1]) + (matA[1, 2] * rMPC_StatePred[3, 2]) + (matA[1, 3] * rMPC_StatePred[3, 3]) + (matA[1, 4] * rMPC_StatePred[3, 4]) + (matA[1, 5] * rMPC_StatePred[3, 5]) + (matA[1, 6] * rMPC_StatePred[3, 6]) + (matA[1, 7] * rMPC_StatePred[3, 7]) + (matB[1, 0] * rMPC_ControlPred[3, 0]) + (matB[1, 1] * rMPC_ControlPred[3, 1]) + (matB[1, 2] * rMPC_ControlPred[3, 2]);
    rMPC_StatePred[4, 2] := (matA[2, 0] * rMPC_StatePred[3, 0]) + (matA[2, 1] * rMPC_StatePred[3, 1]) + (matA[2, 2] * rMPC_StatePred[3, 2]) + (matA[2, 3] * rMPC_StatePred[3, 3]) + (matA[2, 4] * rMPC_StatePred[3, 4]) + (matA[2, 5] * rMPC_StatePred[3, 5]) + (matA[2, 6] * rMPC_StatePred[3, 6]) + (matA[2, 7] * rMPC_StatePred[3, 7]) + (matB[2, 0] * rMPC_ControlPred[3, 0]) + (matB[2, 1] * rMPC_ControlPred[3, 1]) + (matB[2, 2] * rMPC_ControlPred[3, 2]);
    rMPC_StatePred[4, 3] := (matA[3, 0] * rMPC_StatePred[3, 0]) + (matA[3, 1] * rMPC_StatePred[3, 1]) + (matA[3, 2] * rMPC_StatePred[3, 2]) + (matA[3, 3] * rMPC_StatePred[3, 3]) + (matA[3, 4] * rMPC_StatePred[3, 4]) + (matA[3, 5] * rMPC_StatePred[3, 5]) + (matA[3, 6] * rMPC_StatePred[3, 6]) + (matA[3, 7] * rMPC_StatePred[3, 7]) + (matB[3, 0] * rMPC_ControlPred[3, 0]) + (matB[3, 1] * rMPC_ControlPred[3, 1]) + (matB[3, 2] * rMPC_ControlPred[3, 2]);
    rMPC_StatePred[4, 4] := (matA[4, 0] * rMPC_StatePred[3, 0]) + (matA[4, 1] * rMPC_StatePred[3, 1]) + (matA[4, 2] * rMPC_StatePred[3, 2]) + (matA[4, 3] * rMPC_StatePred[3, 3]) + (matA[4, 4] * rMPC_StatePred[3, 4]) + (matA[4, 5] * rMPC_StatePred[3, 5]) + (matA[4, 6] * rMPC_StatePred[3, 6]) + (matA[4, 7] * rMPC_StatePred[3, 7]) + (matB[4, 0] * rMPC_ControlPred[3, 0]) + (matB[4, 1] * rMPC_ControlPred[3, 1]) + (matB[4, 2] * rMPC_ControlPred[3, 2]);
    rMPC_StatePred[4, 5] := (matA[5, 0] * rMPC_StatePred[3, 0]) + (matA[5, 1] * rMPC_StatePred[3, 1]) + (matA[5, 2] * rMPC_StatePred[3, 2]) + (matA[5, 3] * rMPC_StatePred[3, 3]) + (matA[5, 4] * rMPC_StatePred[3, 4]) + (matA[5, 5] * rMPC_StatePred[3, 5]) + (matA[5, 6] * rMPC_StatePred[3, 6]) + (matA[5, 7] * rMPC_StatePred[3, 7]) + (matB[5, 0] * rMPC_ControlPred[3, 0]) + (matB[5, 1] * rMPC_ControlPred[3, 1]) + (matB[5, 2] * rMPC_ControlPred[3, 2]);
    rMPC_StatePred[4, 6] := (matA[6, 0] * rMPC_StatePred[3, 0]) + (matA[6, 1] * rMPC_StatePred[3, 1]) + (matA[6, 2] * rMPC_StatePred[3, 2]) + (matA[6, 3] * rMPC_StatePred[3, 3]) + (matA[6, 4] * rMPC_StatePred[3, 4]) + (matA[6, 5] * rMPC_StatePred[3, 5]) + (matA[6, 6] * rMPC_StatePred[3, 6]) + (matA[6, 7] * rMPC_StatePred[3, 7]) + (matB[6, 0] * rMPC_ControlPred[3, 0]) + (matB[6, 1] * rMPC_ControlPred[3, 1]) + (matB[6, 2] * rMPC_ControlPred[3, 2]);
    rMPC_StatePred[4, 7] := (matA[7, 0] * rMPC_StatePred[3, 0]) + (matA[7, 1] * rMPC_StatePred[3, 1]) + (matA[7, 2] * rMPC_StatePred[3, 2]) + (matA[7, 3] * rMPC_StatePred[3, 3]) + (matA[7, 4] * rMPC_StatePred[3, 4]) + (matA[7, 5] * rMPC_StatePred[3, 5]) + (matA[7, 6] * rMPC_StatePred[3, 6]) + (matA[7, 7] * rMPC_StatePred[3, 7]) + (matB[7, 0] * rMPC_ControlPred[3, 0]) + (matB[7, 1] * rMPC_ControlPred[3, 1]) + (matB[7, 2] * rMPC_ControlPred[3, 2]);

    (* Step k = 4 -> 5 State Propagation *)
    rMPC_StatePred[5, 0] := (matA[0, 0] * rMPC_StatePred[4, 0]) + (matA[0, 1] * rMPC_StatePred[4, 1]) + (matA[0, 2] * rMPC_StatePred[4, 2]) + (matA[0, 3] * rMPC_StatePred[4, 3]) + (matA[0, 4] * rMPC_StatePred[4, 4]) + (matA[0, 5] * rMPC_StatePred[4, 5]) + (matA[0, 6] * rMPC_StatePred[4, 6]) + (matA[0, 7] * rMPC_StatePred[4, 7]) + (matB[0, 0] * rMPC_ControlPred[4, 0]) + (matB[0, 1] * rMPC_ControlPred[4, 1]) + (matB[0, 2] * rMPC_ControlPred[4, 2]);
    rMPC_StatePred[5, 1] := (matA[1, 0] * rMPC_StatePred[4, 0]) + (matA[1, 1] * rMPC_StatePred[4, 1]) + (matA[1, 2] * rMPC_StatePred[4, 2]) + (matA[1, 3] * rMPC_StatePred[4, 3]) + (matA[1, 4] * rMPC_StatePred[4, 4]) + (matA[1, 5] * rMPC_StatePred[4, 5]) + (matA[1, 6] * rMPC_StatePred[4, 6]) + (matA[1, 7] * rMPC_StatePred[4, 7]) + (matB[1, 0] * rMPC_ControlPred[4, 0]) + (matB[1, 1] * rMPC_ControlPred[4, 1]) + (matB[1, 2] * rMPC_ControlPred[4, 2]);
    rMPC_StatePred[5, 2] := (matA[2, 0] * rMPC_StatePred[4, 0]) + (matA[2, 1] * rMPC_StatePred[4, 1]) + (matA[2, 2] * rMPC_StatePred[4, 2]) + (matA[2, 3] * rMPC_StatePred[4, 3]) + (matA[2, 4] * rMPC_StatePred[4, 4]) + (matA[2, 5] * rMPC_StatePred[4, 5]) + (matA[2, 6] * rMPC_StatePred[4, 6]) + (matA[2, 7] * rMPC_StatePred[4, 7]) + (matB[2, 0] * rMPC_ControlPred[4, 0]) + (matB[2, 1] * rMPC_ControlPred[4, 1]) + (matB[2, 2] * rMPC_ControlPred[4, 2]);
    rMPC_StatePred[5, 3] := (matA[3, 0] * rMPC_StatePred[4, 0]) + (matA[3, 1] * rMPC_StatePred[4, 1]) + (matA[3, 2] * rMPC_StatePred[4, 2]) + (matA[3, 3] * rMPC_StatePred[4, 3]) + (matA[3, 4] * rMPC_StatePred[4, 4]) + (matA[3, 5] * rMPC_StatePred[4, 5]) + (matA[3, 6] * rMPC_StatePred[4, 6]) + (matA[3, 7] * rMPC_StatePred[4, 7]) + (matB[3, 0] * rMPC_ControlPred[4, 0]) + (matB[3, 1] * rMPC_ControlPred[4, 1]) + (matB[3, 2] * rMPC_ControlPred[4, 2]);
    rMPC_StatePred[5, 4] := (matA[4, 0] * rMPC_StatePred[4, 0]) + (matA[4, 1] * rMPC_StatePred[4, 1]) + (matA[4, 2] * rMPC_StatePred[4, 2]) + (matA[4, 3] * rMPC_StatePred[4, 3]) + (matA[4, 4] * rMPC_StatePred[4, 4]) + (matA[4, 5] * rMPC_StatePred[4, 5]) + (matA[4, 6] * rMPC_StatePred[4, 6]) + (matA[4, 7] * rMPC_StatePred[4, 7]) + (matB[4, 0] * rMPC_ControlPred[4, 0]) + (matB[4, 1] * rMPC_ControlPred[4, 1]) + (matB[4, 2] * rMPC_ControlPred[4, 2]);
    rMPC_StatePred[5, 5] := (matA[5, 0] * rMPC_StatePred[4, 0]) + (matA[5, 1] * rMPC_StatePred[4, 1]) + (matA[5, 2] * rMPC_StatePred[4, 2]) + (matA[5, 3] * rMPC_StatePred[4, 3]) + (matA[5, 4] * rMPC_StatePred[4, 4]) + (matA[5, 5] * rMPC_StatePred[4, 5]) + (matA[5, 6] * rMPC_StatePred[4, 6]) + (matA[5, 7] * rMPC_StatePred[4, 7]) + (matB[5, 0] * rMPC_ControlPred[4, 0]) + (matB[5, 1] * rMPC_ControlPred[4, 1]) + (matB[5, 2] * rMPC_ControlPred[4, 2]);
    rMPC_StatePred[5, 6] := (matA[6, 0] * rMPC_StatePred[4, 0]) + (matA[6, 1] * rMPC_StatePred[4, 1]) + (matA[6, 2] * rMPC_StatePred[4, 2]) + (matA[6, 3] * rMPC_StatePred[4, 3]) + (matA[6, 4] * rMPC_StatePred[4, 4]) + (matA[6, 5] * rMPC_StatePred[4, 5]) + (matA[6, 6] * rMPC_StatePred[4, 6]) + (matA[6, 7] * rMPC_StatePred[4, 7]) + (matB[6, 0] * rMPC_ControlPred[4, 0]) + (matB[6, 1] * rMPC_ControlPred[4, 1]) + (matB[6, 2] * rMPC_ControlPred[4, 2]);
    rMPC_StatePred[5, 7] := (matA[7, 0] * rMPC_StatePred[4, 0]) + (matA[7, 1] * rMPC_StatePred[4, 1]) + (matA[7, 2] * rMPC_StatePred[4, 2]) + (matA[7, 3] * rMPC_StatePred[4, 3]) + (matA[7, 4] * rMPC_StatePred[4, 4]) + (matA[7, 5] * rMPC_StatePred[4, 5]) + (matA[7, 6] * rMPC_StatePred[4, 6]) + (matA[7, 7] * rMPC_StatePred[4, 7]) + (matB[7, 0] * rMPC_ControlPred[4, 0]) + (matB[7, 1] * rMPC_ControlPred[4, 1]) + (matB[7, 2] * rMPC_ControlPred[4, 2]);

    (* Step k = 5 -> 6 State Propagation *)
    rMPC_StatePred[6, 0] := (matA[0, 0] * rMPC_StatePred[5, 0]) + (matA[0, 1] * rMPC_StatePred[5, 1]) + (matA[0, 2] * rMPC_StatePred[5, 2]) + (matA[0, 3] * rMPC_StatePred[5, 3]) + (matA[0, 4] * rMPC_StatePred[5, 4]) + (matA[0, 5] * rMPC_StatePred[5, 5]) + (matA[0, 6] * rMPC_StatePred[5, 6]) + (matA[0, 7] * rMPC_StatePred[5, 7]) + (matB[0, 0] * rMPC_ControlPred[5, 0]) + (matB[0, 1] * rMPC_ControlPred[5, 1]) + (matB[0, 2] * rMPC_ControlPred[5, 2]);
    rMPC_StatePred[6, 1] := (matA[1, 0] * rMPC_StatePred[5, 0]) + (matA[1, 1] * rMPC_StatePred[5, 1]) + (matA[1, 2] * rMPC_StatePred[5, 2]) + (matA[1, 3] * rMPC_StatePred[5, 3]) + (matA[1, 4] * rMPC_StatePred[5, 4]) + (matA[1, 5] * rMPC_StatePred[5, 5]) + (matA[1, 6] * rMPC_StatePred[5, 6]) + (matA[1, 7] * rMPC_StatePred[5, 7]) + (matB[1, 0] * rMPC_ControlPred[5, 0]) + (matB[1, 1] * rMPC_ControlPred[5, 1]) + (matB[1, 2] * rMPC_ControlPred[5, 2]);
    rMPC_StatePred[6, 2] := (matA[2, 0] * rMPC_StatePred[5, 0]) + (matA[2, 1] * rMPC_StatePred[5, 1]) + (matA[2, 2] * rMPC_StatePred[5, 2]) + (matA[2, 3] * rMPC_StatePred[5, 3]) + (matA[2, 4] * rMPC_StatePred[5, 4]) + (matA[2, 5] * rMPC_StatePred[5, 5]) + (matA[2, 6] * rMPC_StatePred[5, 6]) + (matA[2, 7] * rMPC_StatePred[5, 7]) + (matB[2, 0] * rMPC_ControlPred[5, 0]) + (matB[2, 1] * rMPC_ControlPred[5, 1]) + (matB[2, 2] * rMPC_ControlPred[5, 2]);
    rMPC_StatePred[6, 3] := (matA[3, 0] * rMPC_StatePred[5, 0]) + (matA[3, 1] * rMPC_StatePred[5, 1]) + (matA[3, 2] * rMPC_StatePred[5, 2]) + (matA[3, 3] * rMPC_StatePred[5, 3]) + (matA[3, 4] * rMPC_StatePred[5, 4]) + (matA[3, 5] * rMPC_StatePred[5, 5]) + (matA[3, 6] * rMPC_StatePred[5, 6]) + (matA[3, 7] * rMPC_StatePred[5, 7]) + (matB[3, 0] * rMPC_ControlPred[5, 0]) + (matB[3, 1] * rMPC_ControlPred[5, 1]) + (matB[3, 2] * rMPC_ControlPred[5, 2]);
    rMPC_StatePred[6, 4] := (matA[4, 0] * rMPC_StatePred[5, 0]) + (matA[4, 1] * rMPC_StatePred[5, 1]) + (matA[4, 2] * rMPC_StatePred[5, 2]) + (matA[4, 3] * rMPC_StatePred[5, 3]) + (matA[4, 4] * rMPC_StatePred[5, 4]) + (matA[4, 5] * rMPC_StatePred[5, 5]) + (matA[4, 6] * rMPC_StatePred[5, 6]) + (matA[4, 7] * rMPC_StatePred[5, 7]) + (matB[4, 0] * rMPC_ControlPred[5, 0]) + (matB[4, 1] * rMPC_ControlPred[5, 1]) + (matB[4, 2] * rMPC_ControlPred[5, 2]);
    rMPC_StatePred[6, 5] := (matA[5, 0] * rMPC_StatePred[5, 0]) + (matA[5, 1] * rMPC_StatePred[5, 1]) + (matA[5, 2] * rMPC_StatePred[5, 2]) + (matA[5, 3] * rMPC_StatePred[5, 3]) + (matA[5, 4] * rMPC_StatePred[5, 4]) + (matA[5, 5] * rMPC_StatePred[5, 5]) + (matA[5, 6] * rMPC_StatePred[5, 6]) + (matA[5, 7] * rMPC_StatePred[5, 7]) + (matB[5, 0] * rMPC_ControlPred[5, 0]) + (matB[5, 1] * rMPC_ControlPred[5, 1]) + (matB[5, 2] * rMPC_ControlPred[5, 2]);
    rMPC_StatePred[6, 6] := (matA[6, 0] * rMPC_StatePred[5, 0]) + (matA[6, 1] * rMPC_StatePred[5, 1]) + (matA[6, 2] * rMPC_StatePred[5, 2]) + (matA[6, 3] * rMPC_StatePred[5, 3]) + (matA[6, 4] * rMPC_StatePred[5, 4]) + (matA[6, 5] * rMPC_StatePred[5, 5]) + (matA[6, 6] * rMPC_StatePred[5, 6]) + (matA[6, 7] * rMPC_StatePred[5, 7]) + (matB[6, 0] * rMPC_ControlPred[5, 0]) + (matB[6, 1] * rMPC_ControlPred[5, 1]) + (matB[6, 2] * rMPC_ControlPred[5, 2]);
    rMPC_StatePred[6, 7] := (matA[7, 0] * rMPC_StatePred[5, 0]) + (matA[7, 1] * rMPC_StatePred[5, 1]) + (matA[7, 2] * rMPC_StatePred[5, 2]) + (matA[7, 3] * rMPC_StatePred[5, 3]) + (matA[7, 4] * rMPC_StatePred[5, 4]) + (matA[7, 5] * rMPC_StatePred[5, 5]) + (matA[7, 6] * rMPC_StatePred[5, 6]) + (matA[7, 7] * rMPC_StatePred[5, 7]) + (matB[7, 0] * rMPC_ControlPred[5, 0]) + (matB[7, 1] * rMPC_ControlPred[5, 1]) + (matB[7, 2] * rMPC_ControlPred[5, 2]);

    (* Step k = 6 -> 7 State Propagation *)
    rMPC_StatePred[7, 0] := (matA[0, 0] * rMPC_StatePred[6, 0]) + (matA[0, 1] * rMPC_StatePred[6, 1]) + (matA[0, 2] * rMPC_StatePred[6, 2]) + (matA[0, 3] * rMPC_StatePred[6, 3]) + (matA[0, 4] * rMPC_StatePred[6, 4]) + (matA[0, 5] * rMPC_StatePred[6, 5]) + (matA[0, 6] * rMPC_StatePred[6, 6]) + (matA[0, 7] * rMPC_StatePred[6, 7]) + (matB[0, 0] * rMPC_ControlPred[6, 0]) + (matB[0, 1] * rMPC_ControlPred[6, 1]) + (matB[0, 2] * rMPC_ControlPred[6, 2]);
    rMPC_StatePred[7, 1] := (matA[1, 0] * rMPC_StatePred[6, 0]) + (matA[1, 1] * rMPC_StatePred[6, 1]) + (matA[1, 2] * rMPC_StatePred[6, 2]) + (matA[1, 3] * rMPC_StatePred[6, 3]) + (matA[1, 4] * rMPC_StatePred[6, 4]) + (matA[1, 5] * rMPC_StatePred[6, 5]) + (matA[1, 6] * rMPC_StatePred[6, 6]) + (matA[1, 7] * rMPC_StatePred[6, 7]) + (matB[1, 0] * rMPC_ControlPred[6, 0]) + (matB[1, 1] * rMPC_ControlPred[6, 1]) + (matB[1, 2] * rMPC_ControlPred[6, 2]);
    rMPC_StatePred[7, 2] := (matA[2, 0] * rMPC_StatePred[6, 0]) + (matA[2, 1] * rMPC_StatePred[6, 1]) + (matA[2, 2] * rMPC_StatePred[6, 2]) + (matA[2, 3] * rMPC_StatePred[6, 3]) + (matA[2, 4] * rMPC_StatePred[6, 4]) + (matA[2, 5] * rMPC_StatePred[6, 5]) + (matA[2, 6] * rMPC_StatePred[6, 6]) + (matA[2, 7] * rMPC_StatePred[6, 7]) + (matB[2, 0] * rMPC_ControlPred[6, 0]) + (matB[2, 1] * rMPC_ControlPred[6, 1]) + (matB[2, 2] * rMPC_ControlPred[6, 2]);
    rMPC_StatePred[7, 3] := (matA[3, 0] * rMPC_StatePred[6, 0]) + (matA[3, 1] * rMPC_StatePred[6, 1]) + (matA[3, 2] * rMPC_StatePred[6, 2]) + (matA[3, 3] * rMPC_StatePred[6, 3]) + (matA[3, 4] * rMPC_StatePred[6, 4]) + (matA[3, 5] * rMPC_StatePred[6, 5]) + (matA[3, 6] * rMPC_StatePred[6, 6]) + (matA[3, 7] * rMPC_StatePred[6, 7]) + (matB[3, 0] * rMPC_ControlPred[6, 0]) + (matB[3, 1] * rMPC_ControlPred[6, 1]) + (matB[3, 2] * rMPC_ControlPred[6, 2]);
    rMPC_StatePred[7, 4] := (matA[4, 0] * rMPC_StatePred[6, 0]) + (matA[4, 1] * rMPC_StatePred[6, 1]) + (matA[4, 2] * rMPC_StatePred[6, 2]) + (matA[4, 3] * rMPC_StatePred[6, 3]) + (matA[4, 4] * rMPC_StatePred[6, 4]) + (matA[4, 5] * rMPC_StatePred[6, 5]) + (matA[4, 6] * rMPC_StatePred[6, 6]) + (matA[4, 7] * rMPC_StatePred[6, 7]) + (matB[4, 0] * rMPC_ControlPred[6, 0]) + (matB[4, 1] * rMPC_ControlPred[6, 1]) + (matB[4, 2] * rMPC_ControlPred[6, 2]);
    rMPC_StatePred[7, 5] := (matA[5, 0] * rMPC_StatePred[6, 0]) + (matA[5, 1] * rMPC_StatePred[6, 1]) + (matA[5, 2] * rMPC_StatePred[6, 2]) + (matA[5, 3] * rMPC_StatePred[6, 3]) + (matA[5, 4] * rMPC_StatePred[6, 4]) + (matA[5, 5] * rMPC_StatePred[6, 5]) + (matA[5, 6] * rMPC_StatePred[6, 6]) + (matA[5, 7] * rMPC_StatePred[6, 7]) + (matB[5, 0] * rMPC_ControlPred[6, 0]) + (matB[5, 1] * rMPC_ControlPred[6, 1]) + (matB[5, 2] * rMPC_ControlPred[6, 2]);
    rMPC_StatePred[7, 6] := (matA[6, 0] * rMPC_StatePred[6, 0]) + (matA[6, 1] * rMPC_StatePred[6, 1]) + (matA[6, 2] * rMPC_StatePred[6, 2]) + (matA[6, 3] * rMPC_StatePred[6, 3]) + (matA[6, 4] * rMPC_StatePred[6, 4]) + (matA[6, 5] * rMPC_StatePred[6, 5]) + (matA[6, 6] * rMPC_StatePred[6, 6]) + (matA[6, 7] * rMPC_StatePred[6, 7]) + (matB[6, 0] * rMPC_ControlPred[6, 0]) + (matB[6, 1] * rMPC_ControlPred[6, 1]) + (matB[6, 2] * rMPC_ControlPred[6, 2]);
    rMPC_StatePred[7, 7] := (matA[7, 0] * rMPC_StatePred[6, 0]) + (matA[7, 1] * rMPC_StatePred[6, 1]) + (matA[7, 2] * rMPC_StatePred[6, 2]) + (matA[7, 3] * rMPC_StatePred[6, 3]) + (matA[7, 4] * rMPC_StatePred[6, 4]) + (matA[7, 5] * rMPC_StatePred[6, 5]) + (matA[7, 6] * rMPC_StatePred[6, 6]) + (matA[7, 7] * rMPC_StatePred[6, 7]) + (matB[7, 0] * rMPC_ControlPred[6, 0]) + (matB[7, 1] * rMPC_ControlPred[6, 1]) + (matB[7, 2] * rMPC_ControlPred[6, 2]);

    (* Step k = 7 -> 8 State Propagation *)
    rMPC_StatePred[8, 0] := (matA[0, 0] * rMPC_StatePred[7, 0]) + (matA[0, 1] * rMPC_StatePred[7, 1]) + (matA[0, 2] * rMPC_StatePred[7, 2]) + (matA[0, 3] * rMPC_StatePred[7, 3]) + (matA[0, 4] * rMPC_StatePred[7, 4]) + (matA[0, 5] * rMPC_StatePred[7, 5]) + (matA[0, 6] * rMPC_StatePred[7, 6]) + (matA[0, 7] * rMPC_StatePred[7, 7]) + (matB[0, 0] * rMPC_ControlPred[7, 0]) + (matB[0, 1] * rMPC_ControlPred[7, 1]) + (matB[0, 2] * rMPC_ControlPred[7, 2]);
    rMPC_StatePred[8, 1] := (matA[1, 0] * rMPC_StatePred[7, 0]) + (matA[1, 1] * rMPC_StatePred[7, 1]) + (matA[1, 2] * rMPC_StatePred[7, 2]) + (matA[1, 3] * rMPC_StatePred[7, 3]) + (matA[1, 4] * rMPC_StatePred[7, 4]) + (matA[1, 5] * rMPC_StatePred[7, 5]) + (matA[1, 6] * rMPC_StatePred[7, 6]) + (matA[1, 7] * rMPC_StatePred[7, 7]) + (matB[1, 0] * rMPC_ControlPred[7, 0]) + (matB[1, 1] * rMPC_ControlPred[7, 1]) + (matB[1, 2] * rMPC_ControlPred[7, 2]);
    rMPC_StatePred[8, 2] := (matA[2, 0] * rMPC_StatePred[7, 0]) + (matA[2, 1] * rMPC_StatePred[7, 1]) + (matA[2, 2] * rMPC_StatePred[7, 2]) + (matA[2, 3] * rMPC_StatePred[7, 3]) + (matA[2, 4] * rMPC_StatePred[7, 4]) + (matA[2, 5] * rMPC_StatePred[7, 5]) + (matA[2, 6] * rMPC_StatePred[7, 6]) + (matA[2, 7] * rMPC_StatePred[7, 7]) + (matB[2, 0] * rMPC_ControlPred[7, 0]) + (matB[2, 1] * rMPC_ControlPred[7, 1]) + (matB[2, 2] * rMPC_ControlPred[7, 2]);
    rMPC_StatePred[8, 3] := (matA[3, 0] * rMPC_StatePred[7, 0]) + (matA[3, 1] * rMPC_StatePred[7, 1]) + (matA[3, 2] * rMPC_StatePred[7, 2]) + (matA[3, 3] * rMPC_StatePred[7, 3]) + (matA[3, 4] * rMPC_StatePred[7, 4]) + (matA[3, 5] * rMPC_StatePred[7, 5]) + (matA[3, 6] * rMPC_StatePred[7, 6]) + (matA[3, 7] * rMPC_StatePred[7, 7]) + (matB[3, 0] * rMPC_ControlPred[7, 0]) + (matB[3, 1] * rMPC_ControlPred[7, 1]) + (matB[3, 2] * rMPC_ControlPred[7, 2]);
    rMPC_StatePred[8, 4] := (matA[4, 0] * rMPC_StatePred[7, 0]) + (matA[4, 1] * rMPC_StatePred[7, 1]) + (matA[4, 2] * rMPC_StatePred[7, 2]) + (matA[4, 3] * rMPC_StatePred[7, 3]) + (matA[4, 4] * rMPC_StatePred[7, 4]) + (matA[4, 5] * rMPC_StatePred[7, 5]) + (matA[4, 6] * rMPC_StatePred[7, 6]) + (matA[4, 7] * rMPC_StatePred[7, 7]) + (matB[4, 0] * rMPC_ControlPred[7, 0]) + (matB[4, 1] * rMPC_ControlPred[7, 1]) + (matB[4, 2] * rMPC_ControlPred[7, 2]);
    rMPC_StatePred[8, 5] := (matA[5, 0] * rMPC_StatePred[7, 0]) + (matA[5, 1] * rMPC_StatePred[7, 1]) + (matA[5, 2] * rMPC_StatePred[7, 2]) + (matA[5, 3] * rMPC_StatePred[7, 3]) + (matA[5, 4] * rMPC_StatePred[7, 4]) + (matA[5, 5] * rMPC_StatePred[7, 5]) + (matA[5, 6] * rMPC_StatePred[7, 6]) + (matA[5, 7] * rMPC_StatePred[7, 7]) + (matB[5, 0] * rMPC_ControlPred[7, 0]) + (matB[5, 1] * rMPC_ControlPred[7, 1]) + (matB[5, 2] * rMPC_ControlPred[7, 2]);
    rMPC_StatePred[8, 6] := (matA[6, 0] * rMPC_StatePred[7, 0]) + (matA[6, 1] * rMPC_StatePred[7, 1]) + (matA[6, 2] * rMPC_StatePred[7, 2]) + (matA[6, 3] * rMPC_StatePred[7, 3]) + (matA[6, 4] * rMPC_StatePred[7, 4]) + (matA[6, 5] * rMPC_StatePred[7, 5]) + (matA[6, 6] * rMPC_StatePred[7, 6]) + (matA[6, 7] * rMPC_StatePred[7, 7]) + (matB[6, 0] * rMPC_ControlPred[7, 0]) + (matB[6, 1] * rMPC_ControlPred[7, 1]) + (matB[6, 2] * rMPC_ControlPred[7, 2]);
    rMPC_StatePred[8, 7] := (matA[7, 0] * rMPC_StatePred[7, 0]) + (matA[7, 1] * rMPC_StatePred[7, 1]) + (matA[7, 2] * rMPC_StatePred[7, 2]) + (matA[7, 3] * rMPC_StatePred[7, 3]) + (matA[7, 4] * rMPC_StatePred[7, 4]) + (matA[7, 5] * rMPC_StatePred[7, 5]) + (matA[7, 6] * rMPC_StatePred[7, 6]) + (matA[7, 7] * rMPC_StatePred[7, 7]) + (matB[7, 0] * rMPC_ControlPred[7, 0]) + (matB[7, 1] * rMPC_ControlPred[7, 1]) + (matB[7, 2] * rMPC_ControlPred[7, 2]);

    (* ----------------------------------------------------------------------------------------- *)
    (* 2. QUADRATIC OBJECTIVE COST EVALUATION J(x, u)                                            *)
    (* ----------------------------------------------------------------------------------------- *)
    rTotal_J := 0.0;
    (* Stage k = 0 Penalty *)
    rTotal_J := rTotal_J + ((rMPC_Weight_Q[0] * (rMPC_StatePred[0, 0] - rMPC_StateRef[0]) * (rMPC_StatePred[0, 0] - rMPC_StateRef[0])) + (rMPC_Weight_Q[1] * (rMPC_StatePred[0, 1] - rMPC_StateRef[1]) * (rMPC_StatePred[0, 1] - rMPC_StateRef[1])) + (rMPC_Weight_Q[2] * (rMPC_StatePred[0, 2] - rMPC_StateRef[2]) * (rMPC_StatePred[0, 2] - rMPC_StateRef[2])) + (rMPC_Weight_Q[3] * (rMPC_StatePred[0, 3] - rMPC_StateRef[3]) * (rMPC_StatePred[0, 3] - rMPC_StateRef[3])) + (rMPC_Weight_Q[4] * (rMPC_StatePred[0, 4] - rMPC_StateRef[4]) * (rMPC_StatePred[0, 4] - rMPC_StateRef[4])) + (rMPC_Weight_Q[5] * (rMPC_StatePred[0, 5] - rMPC_StateRef[5]) * (rMPC_StatePred[0, 5] - rMPC_StateRef[5])) + (rMPC_Weight_Q[6] * (rMPC_StatePred[0, 6] - rMPC_StateRef[6]) * (rMPC_StatePred[0, 6] - rMPC_StateRef[6])) + (rMPC_Weight_Q[7] * (rMPC_StatePred[0, 7] - rMPC_StateRef[7]) * (rMPC_StatePred[0, 7] - rMPC_StateRef[7])) + (rMPC_Weight_R[0] * (rMPC_ControlPred[0, 0] - rMPC_InputRef[0]) * (rMPC_ControlPred[0, 0] - rMPC_InputRef[0])) + (rMPC_Weight_R[1] * (rMPC_ControlPred[0, 1] - rMPC_InputRef[1]) * (rMPC_ControlPred[0, 1] - rMPC_InputRef[1])) + (rMPC_Weight_R[2] * (rMPC_ControlPred[0, 2] - rMPC_InputRef[2]) * (rMPC_ControlPred[0, 2] - rMPC_InputRef[2])));
    (* Stage k = 1 Penalty *)
    rTotal_J := rTotal_J + ((rMPC_Weight_Q[0] * (rMPC_StatePred[1, 0] - rMPC_StateRef[0]) * (rMPC_StatePred[1, 0] - rMPC_StateRef[0])) + (rMPC_Weight_Q[1] * (rMPC_StatePred[1, 1] - rMPC_StateRef[1]) * (rMPC_StatePred[1, 1] - rMPC_StateRef[1])) + (rMPC_Weight_Q[2] * (rMPC_StatePred[1, 2] - rMPC_StateRef[2]) * (rMPC_StatePred[1, 2] - rMPC_StateRef[2])) + (rMPC_Weight_Q[3] * (rMPC_StatePred[1, 3] - rMPC_StateRef[3]) * (rMPC_StatePred[1, 3] - rMPC_StateRef[3])) + (rMPC_Weight_Q[4] * (rMPC_StatePred[1, 4] - rMPC_StateRef[4]) * (rMPC_StatePred[1, 4] - rMPC_StateRef[4])) + (rMPC_Weight_Q[5] * (rMPC_StatePred[1, 5] - rMPC_StateRef[5]) * (rMPC_StatePred[1, 5] - rMPC_StateRef[5])) + (rMPC_Weight_Q[6] * (rMPC_StatePred[1, 6] - rMPC_StateRef[6]) * (rMPC_StatePred[1, 6] - rMPC_StateRef[6])) + (rMPC_Weight_Q[7] * (rMPC_StatePred[1, 7] - rMPC_StateRef[7]) * (rMPC_StatePred[1, 7] - rMPC_StateRef[7])) + (rMPC_Weight_R[0] * (rMPC_ControlPred[1, 0] - rMPC_InputRef[0]) * (rMPC_ControlPred[1, 0] - rMPC_InputRef[0])) + (rMPC_Weight_R[1] * (rMPC_ControlPred[1, 1] - rMPC_InputRef[1]) * (rMPC_ControlPred[1, 1] - rMPC_InputRef[1])) + (rMPC_Weight_R[2] * (rMPC_ControlPred[1, 2] - rMPC_InputRef[2]) * (rMPC_ControlPred[1, 2] - rMPC_InputRef[2])));
    (* Stage k = 2 Penalty *)
    rTotal_J := rTotal_J + ((rMPC_Weight_Q[0] * (rMPC_StatePred[2, 0] - rMPC_StateRef[0]) * (rMPC_StatePred[2, 0] - rMPC_StateRef[0])) + (rMPC_Weight_Q[1] * (rMPC_StatePred[2, 1] - rMPC_StateRef[1]) * (rMPC_StatePred[2, 1] - rMPC_StateRef[1])) + (rMPC_Weight_Q[2] * (rMPC_StatePred[2, 2] - rMPC_StateRef[2]) * (rMPC_StatePred[2, 2] - rMPC_StateRef[2])) + (rMPC_Weight_Q[3] * (rMPC_StatePred[2, 3] - rMPC_StateRef[3]) * (rMPC_StatePred[2, 3] - rMPC_StateRef[3])) + (rMPC_Weight_Q[4] * (rMPC_StatePred[2, 4] - rMPC_StateRef[4]) * (rMPC_StatePred[2, 4] - rMPC_StateRef[4])) + (rMPC_Weight_Q[5] * (rMPC_StatePred[2, 5] - rMPC_StateRef[5]) * (rMPC_StatePred[2, 5] - rMPC_StateRef[5])) + (rMPC_Weight_Q[6] * (rMPC_StatePred[2, 6] - rMPC_StateRef[6]) * (rMPC_StatePred[2, 6] - rMPC_StateRef[6])) + (rMPC_Weight_Q[7] * (rMPC_StatePred[2, 7] - rMPC_StateRef[7]) * (rMPC_StatePred[2, 7] - rMPC_StateRef[7])) + (rMPC_Weight_R[0] * (rMPC_ControlPred[2, 0] - rMPC_InputRef[0]) * (rMPC_ControlPred[2, 0] - rMPC_InputRef[0])) + (rMPC_Weight_R[1] * (rMPC_ControlPred[2, 1] - rMPC_InputRef[1]) * (rMPC_ControlPred[2, 1] - rMPC_InputRef[1])) + (rMPC_Weight_R[2] * (rMPC_ControlPred[2, 2] - rMPC_InputRef[2]) * (rMPC_ControlPred[2, 2] - rMPC_InputRef[2])));
    (* Stage k = 3 Penalty *)
    rTotal_J := rTotal_J + ((rMPC_Weight_Q[0] * (rMPC_StatePred[3, 0] - rMPC_StateRef[0]) * (rMPC_StatePred[3, 0] - rMPC_StateRef[0])) + (rMPC_Weight_Q[1] * (rMPC_StatePred[3, 1] - rMPC_StateRef[1]) * (rMPC_StatePred[3, 1] - rMPC_StateRef[1])) + (rMPC_Weight_Q[2] * (rMPC_StatePred[3, 2] - rMPC_StateRef[2]) * (rMPC_StatePred[3, 2] - rMPC_StateRef[2])) + (rMPC_Weight_Q[3] * (rMPC_StatePred[3, 3] - rMPC_StateRef[3]) * (rMPC_StatePred[3, 3] - rMPC_StateRef[3])) + (rMPC_Weight_Q[4] * (rMPC_StatePred[3, 4] - rMPC_StateRef[4]) * (rMPC_StatePred[3, 4] - rMPC_StateRef[4])) + (rMPC_Weight_Q[5] * (rMPC_StatePred[3, 5] - rMPC_StateRef[5]) * (rMPC_StatePred[3, 5] - rMPC_StateRef[5])) + (rMPC_Weight_Q[6] * (rMPC_StatePred[3, 6] - rMPC_StateRef[6]) * (rMPC_StatePred[3, 6] - rMPC_StateRef[6])) + (rMPC_Weight_Q[7] * (rMPC_StatePred[3, 7] - rMPC_StateRef[7]) * (rMPC_StatePred[3, 7] - rMPC_StateRef[7])) + (rMPC_Weight_R[0] * (rMPC_ControlPred[3, 0] - rMPC_InputRef[0]) * (rMPC_ControlPred[3, 0] - rMPC_InputRef[0])) + (rMPC_Weight_R[1] * (rMPC_ControlPred[3, 1] - rMPC_InputRef[1]) * (rMPC_ControlPred[3, 1] - rMPC_InputRef[1])) + (rMPC_Weight_R[2] * (rMPC_ControlPred[3, 2] - rMPC_InputRef[2]) * (rMPC_ControlPred[3, 2] - rMPC_InputRef[2])));
    (* Stage k = 4 Penalty *)
    rTotal_J := rTotal_J + ((rMPC_Weight_Q[0] * (rMPC_StatePred[4, 0] - rMPC_StateRef[0]) * (rMPC_StatePred[4, 0] - rMPC_StateRef[0])) + (rMPC_Weight_Q[1] * (rMPC_StatePred[4, 1] - rMPC_StateRef[1]) * (rMPC_StatePred[4, 1] - rMPC_StateRef[1])) + (rMPC_Weight_Q[2] * (rMPC_StatePred[4, 2] - rMPC_StateRef[2]) * (rMPC_StatePred[4, 2] - rMPC_StateRef[2])) + (rMPC_Weight_Q[3] * (rMPC_StatePred[4, 3] - rMPC_StateRef[3]) * (rMPC_StatePred[4, 3] - rMPC_StateRef[3])) + (rMPC_Weight_Q[4] * (rMPC_StatePred[4, 4] - rMPC_StateRef[4]) * (rMPC_StatePred[4, 4] - rMPC_StateRef[4])) + (rMPC_Weight_Q[5] * (rMPC_StatePred[4, 5] - rMPC_StateRef[5]) * (rMPC_StatePred[4, 5] - rMPC_StateRef[5])) + (rMPC_Weight_Q[6] * (rMPC_StatePred[4, 6] - rMPC_StateRef[6]) * (rMPC_StatePred[4, 6] - rMPC_StateRef[6])) + (rMPC_Weight_Q[7] * (rMPC_StatePred[4, 7] - rMPC_StateRef[7]) * (rMPC_StatePred[4, 7] - rMPC_StateRef[7])) + (rMPC_Weight_R[0] * (rMPC_ControlPred[4, 0] - rMPC_InputRef[0]) * (rMPC_ControlPred[4, 0] - rMPC_InputRef[0])) + (rMPC_Weight_R[1] * (rMPC_ControlPred[4, 1] - rMPC_InputRef[1]) * (rMPC_ControlPred[4, 1] - rMPC_InputRef[1])) + (rMPC_Weight_R[2] * (rMPC_ControlPred[4, 2] - rMPC_InputRef[2]) * (rMPC_ControlPred[4, 2] - rMPC_InputRef[2])));
    (* Stage k = 5 Penalty *)
    rTotal_J := rTotal_J + ((rMPC_Weight_Q[0] * (rMPC_StatePred[5, 0] - rMPC_StateRef[0]) * (rMPC_StatePred[5, 0] - rMPC_StateRef[0])) + (rMPC_Weight_Q[1] * (rMPC_StatePred[5, 1] - rMPC_StateRef[1]) * (rMPC_StatePred[5, 1] - rMPC_StateRef[1])) + (rMPC_Weight_Q[2] * (rMPC_StatePred[5, 2] - rMPC_StateRef[2]) * (rMPC_StatePred[5, 2] - rMPC_StateRef[2])) + (rMPC_Weight_Q[3] * (rMPC_StatePred[5, 3] - rMPC_StateRef[3]) * (rMPC_StatePred[5, 3] - rMPC_StateRef[3])) + (rMPC_Weight_Q[4] * (rMPC_StatePred[5, 4] - rMPC_StateRef[4]) * (rMPC_StatePred[5, 4] - rMPC_StateRef[4])) + (rMPC_Weight_Q[5] * (rMPC_StatePred[5, 5] - rMPC_StateRef[5]) * (rMPC_StatePred[5, 5] - rMPC_StateRef[5])) + (rMPC_Weight_Q[6] * (rMPC_StatePred[5, 6] - rMPC_StateRef[6]) * (rMPC_StatePred[5, 6] - rMPC_StateRef[6])) + (rMPC_Weight_Q[7] * (rMPC_StatePred[5, 7] - rMPC_StateRef[7]) * (rMPC_StatePred[5, 7] - rMPC_StateRef[7])) + (rMPC_Weight_R[0] * (rMPC_ControlPred[5, 0] - rMPC_InputRef[0]) * (rMPC_ControlPred[5, 0] - rMPC_InputRef[0])) + (rMPC_Weight_R[1] * (rMPC_ControlPred[5, 1] - rMPC_InputRef[1]) * (rMPC_ControlPred[5, 1] - rMPC_InputRef[1])) + (rMPC_Weight_R[2] * (rMPC_ControlPred[5, 2] - rMPC_InputRef[2]) * (rMPC_ControlPred[5, 2] - rMPC_InputRef[2])));
    (* Stage k = 6 Penalty *)
    rTotal_J := rTotal_J + ((rMPC_Weight_Q[0] * (rMPC_StatePred[6, 0] - rMPC_StateRef[0]) * (rMPC_StatePred[6, 0] - rMPC_StateRef[0])) + (rMPC_Weight_Q[1] * (rMPC_StatePred[6, 1] - rMPC_StateRef[1]) * (rMPC_StatePred[6, 1] - rMPC_StateRef[1])) + (rMPC_Weight_Q[2] * (rMPC_StatePred[6, 2] - rMPC_StateRef[2]) * (rMPC_StatePred[6, 2] - rMPC_StateRef[2])) + (rMPC_Weight_Q[3] * (rMPC_StatePred[6, 3] - rMPC_StateRef[3]) * (rMPC_StatePred[6, 3] - rMPC_StateRef[3])) + (rMPC_Weight_Q[4] * (rMPC_StatePred[6, 4] - rMPC_StateRef[4]) * (rMPC_StatePred[6, 4] - rMPC_StateRef[4])) + (rMPC_Weight_Q[5] * (rMPC_StatePred[6, 5] - rMPC_StateRef[5]) * (rMPC_StatePred[6, 5] - rMPC_StateRef[5])) + (rMPC_Weight_Q[6] * (rMPC_StatePred[6, 6] - rMPC_StateRef[6]) * (rMPC_StatePred[6, 6] - rMPC_StateRef[6])) + (rMPC_Weight_Q[7] * (rMPC_StatePred[6, 7] - rMPC_StateRef[7]) * (rMPC_StatePred[6, 7] - rMPC_StateRef[7])) + (rMPC_Weight_R[0] * (rMPC_ControlPred[6, 0] - rMPC_InputRef[0]) * (rMPC_ControlPred[6, 0] - rMPC_InputRef[0])) + (rMPC_Weight_R[1] * (rMPC_ControlPred[6, 1] - rMPC_InputRef[1]) * (rMPC_ControlPred[6, 1] - rMPC_InputRef[1])) + (rMPC_Weight_R[2] * (rMPC_ControlPred[6, 2] - rMPC_InputRef[2]) * (rMPC_ControlPred[6, 2] - rMPC_InputRef[2])));
    (* Stage k = 7 Penalty *)
    rTotal_J := rTotal_J + ((rMPC_Weight_Q[0] * (rMPC_StatePred[7, 0] - rMPC_StateRef[0]) * (rMPC_StatePred[7, 0] - rMPC_StateRef[0])) + (rMPC_Weight_Q[1] * (rMPC_StatePred[7, 1] - rMPC_StateRef[1]) * (rMPC_StatePred[7, 1] - rMPC_StateRef[1])) + (rMPC_Weight_Q[2] * (rMPC_StatePred[7, 2] - rMPC_StateRef[2]) * (rMPC_StatePred[7, 2] - rMPC_StateRef[2])) + (rMPC_Weight_Q[3] * (rMPC_StatePred[7, 3] - rMPC_StateRef[3]) * (rMPC_StatePred[7, 3] - rMPC_StateRef[3])) + (rMPC_Weight_Q[4] * (rMPC_StatePred[7, 4] - rMPC_StateRef[4]) * (rMPC_StatePred[7, 4] - rMPC_StateRef[4])) + (rMPC_Weight_Q[5] * (rMPC_StatePred[7, 5] - rMPC_StateRef[5]) * (rMPC_StatePred[7, 5] - rMPC_StateRef[5])) + (rMPC_Weight_Q[6] * (rMPC_StatePred[7, 6] - rMPC_StateRef[6]) * (rMPC_StatePred[7, 6] - rMPC_StateRef[6])) + (rMPC_Weight_Q[7] * (rMPC_StatePred[7, 7] - rMPC_StateRef[7]) * (rMPC_StatePred[7, 7] - rMPC_StateRef[7])) + (rMPC_Weight_R[0] * (rMPC_ControlPred[7, 0] - rMPC_InputRef[0]) * (rMPC_ControlPred[7, 0] - rMPC_InputRef[0])) + (rMPC_Weight_R[1] * (rMPC_ControlPred[7, 1] - rMPC_InputRef[1]) * (rMPC_ControlPred[7, 1] - rMPC_InputRef[1])) + (rMPC_Weight_R[2] * (rMPC_ControlPred[7, 2] - rMPC_InputRef[2]) * (rMPC_ControlPred[7, 2] - rMPC_InputRef[2])));

    (* Terminal State Penalty at k = 8 *)
    rTotal_J := rTotal_J + ((rMPC_Weight_P[0] * (rMPC_StatePred[8, 0] - rMPC_StateRef[0]) * (rMPC_StatePred[8, 0] - rMPC_StateRef[0])) + (rMPC_Weight_P[1] * (rMPC_StatePred[8, 1] - rMPC_StateRef[1]) * (rMPC_StatePred[8, 1] - rMPC_StateRef[1])) + (rMPC_Weight_P[2] * (rMPC_StatePred[8, 2] - rMPC_StateRef[2]) * (rMPC_StatePred[8, 2] - rMPC_StateRef[2])) + (rMPC_Weight_P[3] * (rMPC_StatePred[8, 3] - rMPC_StateRef[3]) * (rMPC_StatePred[8, 3] - rMPC_StateRef[3])) + (rMPC_Weight_P[4] * (rMPC_StatePred[8, 4] - rMPC_StateRef[4]) * (rMPC_StatePred[8, 4] - rMPC_StateRef[4])) + (rMPC_Weight_P[5] * (rMPC_StatePred[8, 5] - rMPC_StateRef[5]) * (rMPC_StatePred[8, 5] - rMPC_StateRef[5])) + (rMPC_Weight_P[6] * (rMPC_StatePred[8, 6] - rMPC_StateRef[6]) * (rMPC_StatePred[8, 6] - rMPC_StateRef[6])) + (rMPC_Weight_P[7] * (rMPC_StatePred[8, 7] - rMPC_StateRef[7]) * (rMPC_StatePred[8, 7] - rMPC_StateRef[7])));
    rMPC_CostValue := rTotal_J;

    (* ----------------------------------------------------------------------------------------- *)
    (* 3. BACKWARD ADJOINT COSTATE RECURSION (lambda_k) & CONTROL GRADIENTS                      *)
    (* ----------------------------------------------------------------------------------------- *)
    (* Terminal Costate at k = 8: lambda[8, i] = 2 * P[i] * (x[8, i] - xref[i]) *)
    rMPC_CostateLambda[8, 0] := 2.0 * rMPC_Weight_P[0] * (rMPC_StatePred[8, 0] - rMPC_StateRef[0]);
    rMPC_CostateLambda[8, 1] := 2.0 * rMPC_Weight_P[1] * (rMPC_StatePred[8, 1] - rMPC_StateRef[1]);
    rMPC_CostateLambda[8, 2] := 2.0 * rMPC_Weight_P[2] * (rMPC_StatePred[8, 2] - rMPC_StateRef[2]);
    rMPC_CostateLambda[8, 3] := 2.0 * rMPC_Weight_P[3] * (rMPC_StatePred[8, 3] - rMPC_StateRef[3]);
    rMPC_CostateLambda[8, 4] := 2.0 * rMPC_Weight_P[4] * (rMPC_StatePred[8, 4] - rMPC_StateRef[4]);
    rMPC_CostateLambda[8, 5] := 2.0 * rMPC_Weight_P[5] * (rMPC_StatePred[8, 5] - rMPC_StateRef[5]);
    rMPC_CostateLambda[8, 6] := 2.0 * rMPC_Weight_P[6] * (rMPC_StatePred[8, 6] - rMPC_StateRef[6]);
    rMPC_CostateLambda[8, 7] := 2.0 * rMPC_Weight_P[7] * (rMPC_StatePred[8, 7] - rMPC_StateRef[7]);

    (* Step k = 7 Costate & Gradient Computation *)
    rMPC_CostateLambda[7, 0] := (2.0 * rMPC_Weight_Q[0] * (rMPC_StatePred[7, 0] - rMPC_StateRef[0])) + ((matA[0, 0] * rMPC_CostateLambda[8, 0]) + (matA[1, 0] * rMPC_CostateLambda[8, 1]) + (matA[2, 0] * rMPC_CostateLambda[8, 2]) + (matA[3, 0] * rMPC_CostateLambda[8, 3]) + (matA[4, 0] * rMPC_CostateLambda[8, 4]) + (matA[5, 0] * rMPC_CostateLambda[8, 5]) + (matA[6, 0] * rMPC_CostateLambda[8, 6]) + (matA[7, 0] * rMPC_CostateLambda[8, 7]));
    rMPC_CostateLambda[7, 1] := (2.0 * rMPC_Weight_Q[1] * (rMPC_StatePred[7, 1] - rMPC_StateRef[1])) + ((matA[0, 1] * rMPC_CostateLambda[8, 0]) + (matA[1, 1] * rMPC_CostateLambda[8, 1]) + (matA[2, 1] * rMPC_CostateLambda[8, 2]) + (matA[3, 1] * rMPC_CostateLambda[8, 3]) + (matA[4, 1] * rMPC_CostateLambda[8, 4]) + (matA[5, 1] * rMPC_CostateLambda[8, 5]) + (matA[6, 1] * rMPC_CostateLambda[8, 6]) + (matA[7, 1] * rMPC_CostateLambda[8, 7]));
    rMPC_CostateLambda[7, 2] := (2.0 * rMPC_Weight_Q[2] * (rMPC_StatePred[7, 2] - rMPC_StateRef[2])) + ((matA[0, 2] * rMPC_CostateLambda[8, 0]) + (matA[1, 2] * rMPC_CostateLambda[8, 1]) + (matA[2, 2] * rMPC_CostateLambda[8, 2]) + (matA[3, 2] * rMPC_CostateLambda[8, 3]) + (matA[4, 2] * rMPC_CostateLambda[8, 4]) + (matA[5, 2] * rMPC_CostateLambda[8, 5]) + (matA[6, 2] * rMPC_CostateLambda[8, 6]) + (matA[7, 2] * rMPC_CostateLambda[8, 7]));
    rMPC_CostateLambda[7, 3] := (2.0 * rMPC_Weight_Q[3] * (rMPC_StatePred[7, 3] - rMPC_StateRef[3])) + ((matA[0, 3] * rMPC_CostateLambda[8, 0]) + (matA[1, 3] * rMPC_CostateLambda[8, 1]) + (matA[2, 3] * rMPC_CostateLambda[8, 2]) + (matA[3, 3] * rMPC_CostateLambda[8, 3]) + (matA[4, 3] * rMPC_CostateLambda[8, 4]) + (matA[5, 3] * rMPC_CostateLambda[8, 5]) + (matA[6, 3] * rMPC_CostateLambda[8, 6]) + (matA[7, 3] * rMPC_CostateLambda[8, 7]));
    rMPC_CostateLambda[7, 4] := (2.0 * rMPC_Weight_Q[4] * (rMPC_StatePred[7, 4] - rMPC_StateRef[4])) + ((matA[0, 4] * rMPC_CostateLambda[8, 0]) + (matA[1, 4] * rMPC_CostateLambda[8, 1]) + (matA[2, 4] * rMPC_CostateLambda[8, 2]) + (matA[3, 4] * rMPC_CostateLambda[8, 3]) + (matA[4, 4] * rMPC_CostateLambda[8, 4]) + (matA[5, 4] * rMPC_CostateLambda[8, 5]) + (matA[6, 4] * rMPC_CostateLambda[8, 6]) + (matA[7, 4] * rMPC_CostateLambda[8, 7]));
    rMPC_CostateLambda[7, 5] := (2.0 * rMPC_Weight_Q[5] * (rMPC_StatePred[7, 5] - rMPC_StateRef[5])) + ((matA[0, 5] * rMPC_CostateLambda[8, 0]) + (matA[1, 5] * rMPC_CostateLambda[8, 1]) + (matA[2, 5] * rMPC_CostateLambda[8, 2]) + (matA[3, 5] * rMPC_CostateLambda[8, 3]) + (matA[4, 5] * rMPC_CostateLambda[8, 4]) + (matA[5, 5] * rMPC_CostateLambda[8, 5]) + (matA[6, 5] * rMPC_CostateLambda[8, 6]) + (matA[7, 5] * rMPC_CostateLambda[8, 7]));
    rMPC_CostateLambda[7, 6] := (2.0 * rMPC_Weight_Q[6] * (rMPC_StatePred[7, 6] - rMPC_StateRef[6])) + ((matA[0, 6] * rMPC_CostateLambda[8, 0]) + (matA[1, 6] * rMPC_CostateLambda[8, 1]) + (matA[2, 6] * rMPC_CostateLambda[8, 2]) + (matA[3, 6] * rMPC_CostateLambda[8, 3]) + (matA[4, 6] * rMPC_CostateLambda[8, 4]) + (matA[5, 6] * rMPC_CostateLambda[8, 5]) + (matA[6, 6] * rMPC_CostateLambda[8, 6]) + (matA[7, 6] * rMPC_CostateLambda[8, 7]));
    rMPC_CostateLambda[7, 7] := (2.0 * rMPC_Weight_Q[7] * (rMPC_StatePred[7, 7] - rMPC_StateRef[7])) + ((matA[0, 7] * rMPC_CostateLambda[8, 0]) + (matA[1, 7] * rMPC_CostateLambda[8, 1]) + (matA[2, 7] * rMPC_CostateLambda[8, 2]) + (matA[3, 7] * rMPC_CostateLambda[8, 3]) + (matA[4, 7] * rMPC_CostateLambda[8, 4]) + (matA[5, 7] * rMPC_CostateLambda[8, 5]) + (matA[6, 7] * rMPC_CostateLambda[8, 6]) + (matA[7, 7] * rMPC_CostateLambda[8, 7]));
    rMPC_GradU[7, 0] := (2.0 * rMPC_Weight_R[0] * (rMPC_ControlPred[7, 0] - rMPC_InputRef[0])) + ((matB[0, 0] * rMPC_CostateLambda[8, 0]) + (matB[1, 0] * rMPC_CostateLambda[8, 1]) + (matB[2, 0] * rMPC_CostateLambda[8, 2]) + (matB[3, 0] * rMPC_CostateLambda[8, 3]) + (matB[4, 0] * rMPC_CostateLambda[8, 4]) + (matB[5, 0] * rMPC_CostateLambda[8, 5]) + (matB[6, 0] * rMPC_CostateLambda[8, 6]) + (matB[7, 0] * rMPC_CostateLambda[8, 7]));
    rMPC_GradU[7, 1] := (2.0 * rMPC_Weight_R[1] * (rMPC_ControlPred[7, 1] - rMPC_InputRef[1])) + ((matB[0, 1] * rMPC_CostateLambda[8, 0]) + (matB[1, 1] * rMPC_CostateLambda[8, 1]) + (matB[2, 1] * rMPC_CostateLambda[8, 2]) + (matB[3, 1] * rMPC_CostateLambda[8, 3]) + (matB[4, 1] * rMPC_CostateLambda[8, 4]) + (matB[5, 1] * rMPC_CostateLambda[8, 5]) + (matB[6, 1] * rMPC_CostateLambda[8, 6]) + (matB[7, 1] * rMPC_CostateLambda[8, 7]));
    rMPC_GradU[7, 2] := (2.0 * rMPC_Weight_R[2] * (rMPC_ControlPred[7, 2] - rMPC_InputRef[2])) + ((matB[0, 2] * rMPC_CostateLambda[8, 0]) + (matB[1, 2] * rMPC_CostateLambda[8, 1]) + (matB[2, 2] * rMPC_CostateLambda[8, 2]) + (matB[3, 2] * rMPC_CostateLambda[8, 3]) + (matB[4, 2] * rMPC_CostateLambda[8, 4]) + (matB[5, 2] * rMPC_CostateLambda[8, 5]) + (matB[6, 2] * rMPC_CostateLambda[8, 6]) + (matB[7, 2] * rMPC_CostateLambda[8, 7]));

    (* Step k = 6 Costate & Gradient Computation *)
    rMPC_CostateLambda[6, 0] := (2.0 * rMPC_Weight_Q[0] * (rMPC_StatePred[6, 0] - rMPC_StateRef[0])) + ((matA[0, 0] * rMPC_CostateLambda[7, 0]) + (matA[1, 0] * rMPC_CostateLambda[7, 1]) + (matA[2, 0] * rMPC_CostateLambda[7, 2]) + (matA[3, 0] * rMPC_CostateLambda[7, 3]) + (matA[4, 0] * rMPC_CostateLambda[7, 4]) + (matA[5, 0] * rMPC_CostateLambda[7, 5]) + (matA[6, 0] * rMPC_CostateLambda[7, 6]) + (matA[7, 0] * rMPC_CostateLambda[7, 7]));
    rMPC_CostateLambda[6, 1] := (2.0 * rMPC_Weight_Q[1] * (rMPC_StatePred[6, 1] - rMPC_StateRef[1])) + ((matA[0, 1] * rMPC_CostateLambda[7, 0]) + (matA[1, 1] * rMPC_CostateLambda[7, 1]) + (matA[2, 1] * rMPC_CostateLambda[7, 2]) + (matA[3, 1] * rMPC_CostateLambda[7, 3]) + (matA[4, 1] * rMPC_CostateLambda[7, 4]) + (matA[5, 1] * rMPC_CostateLambda[7, 5]) + (matA[6, 1] * rMPC_CostateLambda[7, 6]) + (matA[7, 1] * rMPC_CostateLambda[7, 7]));
    rMPC_CostateLambda[6, 2] := (2.0 * rMPC_Weight_Q[2] * (rMPC_StatePred[6, 2] - rMPC_StateRef[2])) + ((matA[0, 2] * rMPC_CostateLambda[7, 0]) + (matA[1, 2] * rMPC_CostateLambda[7, 1]) + (matA[2, 2] * rMPC_CostateLambda[7, 2]) + (matA[3, 2] * rMPC_CostateLambda[7, 3]) + (matA[4, 2] * rMPC_CostateLambda[7, 4]) + (matA[5, 2] * rMPC_CostateLambda[7, 5]) + (matA[6, 2] * rMPC_CostateLambda[7, 6]) + (matA[7, 2] * rMPC_CostateLambda[7, 7]));
    rMPC_CostateLambda[6, 3] := (2.0 * rMPC_Weight_Q[3] * (rMPC_StatePred[6, 3] - rMPC_StateRef[3])) + ((matA[0, 3] * rMPC_CostateLambda[7, 0]) + (matA[1, 3] * rMPC_CostateLambda[7, 1]) + (matA[2, 3] * rMPC_CostateLambda[7, 2]) + (matA[3, 3] * rMPC_CostateLambda[7, 3]) + (matA[4, 3] * rMPC_CostateLambda[7, 4]) + (matA[5, 3] * rMPC_CostateLambda[7, 5]) + (matA[6, 3] * rMPC_CostateLambda[7, 6]) + (matA[7, 3] * rMPC_CostateLambda[7, 7]));
    rMPC_CostateLambda[6, 4] := (2.0 * rMPC_Weight_Q[4] * (rMPC_StatePred[6, 4] - rMPC_StateRef[4])) + ((matA[0, 4] * rMPC_CostateLambda[7, 0]) + (matA[1, 4] * rMPC_CostateLambda[7, 1]) + (matA[2, 4] * rMPC_CostateLambda[7, 2]) + (matA[3, 4] * rMPC_CostateLambda[7, 3]) + (matA[4, 4] * rMPC_CostateLambda[7, 4]) + (matA[5, 4] * rMPC_CostateLambda[7, 5]) + (matA[6, 4] * rMPC_CostateLambda[7, 6]) + (matA[7, 4] * rMPC_CostateLambda[7, 7]));
    rMPC_CostateLambda[6, 5] := (2.0 * rMPC_Weight_Q[5] * (rMPC_StatePred[6, 5] - rMPC_StateRef[5])) + ((matA[0, 5] * rMPC_CostateLambda[7, 0]) + (matA[1, 5] * rMPC_CostateLambda[7, 1]) + (matA[2, 5] * rMPC_CostateLambda[7, 2]) + (matA[3, 5] * rMPC_CostateLambda[7, 3]) + (matA[4, 5] * rMPC_CostateLambda[7, 4]) + (matA[5, 5] * rMPC_CostateLambda[7, 5]) + (matA[6, 5] * rMPC_CostateLambda[7, 6]) + (matA[7, 5] * rMPC_CostateLambda[7, 7]));
    rMPC_CostateLambda[6, 6] := (2.0 * rMPC_Weight_Q[6] * (rMPC_StatePred[6, 6] - rMPC_StateRef[6])) + ((matA[0, 6] * rMPC_CostateLambda[7, 0]) + (matA[1, 6] * rMPC_CostateLambda[7, 1]) + (matA[2, 6] * rMPC_CostateLambda[7, 2]) + (matA[3, 6] * rMPC_CostateLambda[7, 3]) + (matA[4, 6] * rMPC_CostateLambda[7, 4]) + (matA[5, 6] * rMPC_CostateLambda[7, 5]) + (matA[6, 6] * rMPC_CostateLambda[7, 6]) + (matA[7, 6] * rMPC_CostateLambda[7, 7]));
    rMPC_CostateLambda[6, 7] := (2.0 * rMPC_Weight_Q[7] * (rMPC_StatePred[6, 7] - rMPC_StateRef[7])) + ((matA[0, 7] * rMPC_CostateLambda[7, 0]) + (matA[1, 7] * rMPC_CostateLambda[7, 1]) + (matA[2, 7] * rMPC_CostateLambda[7, 2]) + (matA[3, 7] * rMPC_CostateLambda[7, 3]) + (matA[4, 7] * rMPC_CostateLambda[7, 4]) + (matA[5, 7] * rMPC_CostateLambda[7, 5]) + (matA[6, 7] * rMPC_CostateLambda[7, 6]) + (matA[7, 7] * rMPC_CostateLambda[7, 7]));
    rMPC_GradU[6, 0] := (2.0 * rMPC_Weight_R[0] * (rMPC_ControlPred[6, 0] - rMPC_InputRef[0])) + ((matB[0, 0] * rMPC_CostateLambda[7, 0]) + (matB[1, 0] * rMPC_CostateLambda[7, 1]) + (matB[2, 0] * rMPC_CostateLambda[7, 2]) + (matB[3, 0] * rMPC_CostateLambda[7, 3]) + (matB[4, 0] * rMPC_CostateLambda[7, 4]) + (matB[5, 0] * rMPC_CostateLambda[7, 5]) + (matB[6, 0] * rMPC_CostateLambda[7, 6]) + (matB[7, 0] * rMPC_CostateLambda[7, 7]));
    rMPC_GradU[6, 1] := (2.0 * rMPC_Weight_R[1] * (rMPC_ControlPred[6, 1] - rMPC_InputRef[1])) + ((matB[0, 1] * rMPC_CostateLambda[7, 0]) + (matB[1, 1] * rMPC_CostateLambda[7, 1]) + (matB[2, 1] * rMPC_CostateLambda[7, 2]) + (matB[3, 1] * rMPC_CostateLambda[7, 3]) + (matB[4, 1] * rMPC_CostateLambda[7, 4]) + (matB[5, 1] * rMPC_CostateLambda[7, 5]) + (matB[6, 1] * rMPC_CostateLambda[7, 6]) + (matB[7, 1] * rMPC_CostateLambda[7, 7]));
    rMPC_GradU[6, 2] := (2.0 * rMPC_Weight_R[2] * (rMPC_ControlPred[6, 2] - rMPC_InputRef[2])) + ((matB[0, 2] * rMPC_CostateLambda[7, 0]) + (matB[1, 2] * rMPC_CostateLambda[7, 1]) + (matB[2, 2] * rMPC_CostateLambda[7, 2]) + (matB[3, 2] * rMPC_CostateLambda[7, 3]) + (matB[4, 2] * rMPC_CostateLambda[7, 4]) + (matB[5, 2] * rMPC_CostateLambda[7, 5]) + (matB[6, 2] * rMPC_CostateLambda[7, 6]) + (matB[7, 2] * rMPC_CostateLambda[7, 7]));

    (* Step k = 5 Costate & Gradient Computation *)
    rMPC_CostateLambda[5, 0] := (2.0 * rMPC_Weight_Q[0] * (rMPC_StatePred[5, 0] - rMPC_StateRef[0])) + ((matA[0, 0] * rMPC_CostateLambda[6, 0]) + (matA[1, 0] * rMPC_CostateLambda[6, 1]) + (matA[2, 0] * rMPC_CostateLambda[6, 2]) + (matA[3, 0] * rMPC_CostateLambda[6, 3]) + (matA[4, 0] * rMPC_CostateLambda[6, 4]) + (matA[5, 0] * rMPC_CostateLambda[6, 5]) + (matA[6, 0] * rMPC_CostateLambda[6, 6]) + (matA[7, 0] * rMPC_CostateLambda[6, 7]));
    rMPC_CostateLambda[5, 1] := (2.0 * rMPC_Weight_Q[1] * (rMPC_StatePred[5, 1] - rMPC_StateRef[1])) + ((matA[0, 1] * rMPC_CostateLambda[6, 0]) + (matA[1, 1] * rMPC_CostateLambda[6, 1]) + (matA[2, 1] * rMPC_CostateLambda[6, 2]) + (matA[3, 1] * rMPC_CostateLambda[6, 3]) + (matA[4, 1] * rMPC_CostateLambda[6, 4]) + (matA[5, 1] * rMPC_CostateLambda[6, 5]) + (matA[6, 1] * rMPC_CostateLambda[6, 6]) + (matA[7, 1] * rMPC_CostateLambda[6, 7]));
    rMPC_CostateLambda[5, 2] := (2.0 * rMPC_Weight_Q[2] * (rMPC_StatePred[5, 2] - rMPC_StateRef[2])) + ((matA[0, 2] * rMPC_CostateLambda[6, 0]) + (matA[1, 2] * rMPC_CostateLambda[6, 1]) + (matA[2, 2] * rMPC_CostateLambda[6, 2]) + (matA[3, 2] * rMPC_CostateLambda[6, 3]) + (matA[4, 2] * rMPC_CostateLambda[6, 4]) + (matA[5, 2] * rMPC_CostateLambda[6, 5]) + (matA[6, 2] * rMPC_CostateLambda[6, 6]) + (matA[7, 2] * rMPC_CostateLambda[6, 7]));
    rMPC_CostateLambda[5, 3] := (2.0 * rMPC_Weight_Q[3] * (rMPC_StatePred[5, 3] - rMPC_StateRef[3])) + ((matA[0, 3] * rMPC_CostateLambda[6, 0]) + (matA[1, 3] * rMPC_CostateLambda[6, 1]) + (matA[2, 3] * rMPC_CostateLambda[6, 2]) + (matA[3, 3] * rMPC_CostateLambda[6, 3]) + (matA[4, 3] * rMPC_CostateLambda[6, 4]) + (matA[5, 3] * rMPC_CostateLambda[6, 5]) + (matA[6, 3] * rMPC_CostateLambda[6, 6]) + (matA[7, 3] * rMPC_CostateLambda[6, 7]));
    rMPC_CostateLambda[5, 4] := (2.0 * rMPC_Weight_Q[4] * (rMPC_StatePred[5, 4] - rMPC_StateRef[4])) + ((matA[0, 4] * rMPC_CostateLambda[6, 0]) + (matA[1, 4] * rMPC_CostateLambda[6, 1]) + (matA[2, 4] * rMPC_CostateLambda[6, 2]) + (matA[3, 4] * rMPC_CostateLambda[6, 3]) + (matA[4, 4] * rMPC_CostateLambda[6, 4]) + (matA[5, 4] * rMPC_CostateLambda[6, 5]) + (matA[6, 4] * rMPC_CostateLambda[6, 6]) + (matA[7, 4] * rMPC_CostateLambda[6, 7]));
    rMPC_CostateLambda[5, 5] := (2.0 * rMPC_Weight_Q[5] * (rMPC_StatePred[5, 5] - rMPC_StateRef[5])) + ((matA[0, 5] * rMPC_CostateLambda[6, 0]) + (matA[1, 5] * rMPC_CostateLambda[6, 1]) + (matA[2, 5] * rMPC_CostateLambda[6, 2]) + (matA[3, 5] * rMPC_CostateLambda[6, 3]) + (matA[4, 5] * rMPC_CostateLambda[6, 4]) + (matA[5, 5] * rMPC_CostateLambda[6, 5]) + (matA[6, 5] * rMPC_CostateLambda[6, 6]) + (matA[7, 5] * rMPC_CostateLambda[6, 7]));
    rMPC_CostateLambda[5, 6] := (2.0 * rMPC_Weight_Q[6] * (rMPC_StatePred[5, 6] - rMPC_StateRef[6])) + ((matA[0, 6] * rMPC_CostateLambda[6, 0]) + (matA[1, 6] * rMPC_CostateLambda[6, 1]) + (matA[2, 6] * rMPC_CostateLambda[6, 2]) + (matA[3, 6] * rMPC_CostateLambda[6, 3]) + (matA[4, 6] * rMPC_CostateLambda[6, 4]) + (matA[5, 6] * rMPC_CostateLambda[6, 5]) + (matA[6, 6] * rMPC_CostateLambda[6, 6]) + (matA[7, 6] * rMPC_CostateLambda[6, 7]));
    rMPC_CostateLambda[5, 7] := (2.0 * rMPC_Weight_Q[7] * (rMPC_StatePred[5, 7] - rMPC_StateRef[7])) + ((matA[0, 7] * rMPC_CostateLambda[6, 0]) + (matA[1, 7] * rMPC_CostateLambda[6, 1]) + (matA[2, 7] * rMPC_CostateLambda[6, 2]) + (matA[3, 7] * rMPC_CostateLambda[6, 3]) + (matA[4, 7] * rMPC_CostateLambda[6, 4]) + (matA[5, 7] * rMPC_CostateLambda[6, 5]) + (matA[6, 7] * rMPC_CostateLambda[6, 6]) + (matA[7, 7] * rMPC_CostateLambda[6, 7]));
    rMPC_GradU[5, 0] := (2.0 * rMPC_Weight_R[0] * (rMPC_ControlPred[5, 0] - rMPC_InputRef[0])) + ((matB[0, 0] * rMPC_CostateLambda[6, 0]) + (matB[1, 0] * rMPC_CostateLambda[6, 1]) + (matB[2, 0] * rMPC_CostateLambda[6, 2]) + (matB[3, 0] * rMPC_CostateLambda[6, 3]) + (matB[4, 0] * rMPC_CostateLambda[6, 4]) + (matB[5, 0] * rMPC_CostateLambda[6, 5]) + (matB[6, 0] * rMPC_CostateLambda[6, 6]) + (matB[7, 0] * rMPC_CostateLambda[6, 7]));
    rMPC_GradU[5, 1] := (2.0 * rMPC_Weight_R[1] * (rMPC_ControlPred[5, 1] - rMPC_InputRef[1])) + ((matB[0, 1] * rMPC_CostateLambda[6, 0]) + (matB[1, 1] * rMPC_CostateLambda[6, 1]) + (matB[2, 1] * rMPC_CostateLambda[6, 2]) + (matB[3, 1] * rMPC_CostateLambda[6, 3]) + (matB[4, 1] * rMPC_CostateLambda[6, 4]) + (matB[5, 1] * rMPC_CostateLambda[6, 5]) + (matB[6, 1] * rMPC_CostateLambda[6, 6]) + (matB[7, 1] * rMPC_CostateLambda[6, 7]));
    rMPC_GradU[5, 2] := (2.0 * rMPC_Weight_R[2] * (rMPC_ControlPred[5, 2] - rMPC_InputRef[2])) + ((matB[0, 2] * rMPC_CostateLambda[6, 0]) + (matB[1, 2] * rMPC_CostateLambda[6, 1]) + (matB[2, 2] * rMPC_CostateLambda[6, 2]) + (matB[3, 2] * rMPC_CostateLambda[6, 3]) + (matB[4, 2] * rMPC_CostateLambda[6, 4]) + (matB[5, 2] * rMPC_CostateLambda[6, 5]) + (matB[6, 2] * rMPC_CostateLambda[6, 6]) + (matB[7, 2] * rMPC_CostateLambda[6, 7]));

    (* Step k = 4 Costate & Gradient Computation *)
    rMPC_CostateLambda[4, 0] := (2.0 * rMPC_Weight_Q[0] * (rMPC_StatePred[4, 0] - rMPC_StateRef[0])) + ((matA[0, 0] * rMPC_CostateLambda[5, 0]) + (matA[1, 0] * rMPC_CostateLambda[5, 1]) + (matA[2, 0] * rMPC_CostateLambda[5, 2]) + (matA[3, 0] * rMPC_CostateLambda[5, 3]) + (matA[4, 0] * rMPC_CostateLambda[5, 4]) + (matA[5, 0] * rMPC_CostateLambda[5, 5]) + (matA[6, 0] * rMPC_CostateLambda[5, 6]) + (matA[7, 0] * rMPC_CostateLambda[5, 7]));
    rMPC_CostateLambda[4, 1] := (2.0 * rMPC_Weight_Q[1] * (rMPC_StatePred[4, 1] - rMPC_StateRef[1])) + ((matA[0, 1] * rMPC_CostateLambda[5, 0]) + (matA[1, 1] * rMPC_CostateLambda[5, 1]) + (matA[2, 1] * rMPC_CostateLambda[5, 2]) + (matA[3, 1] * rMPC_CostateLambda[5, 3]) + (matA[4, 1] * rMPC_CostateLambda[5, 4]) + (matA[5, 1] * rMPC_CostateLambda[5, 5]) + (matA[6, 1] * rMPC_CostateLambda[5, 6]) + (matA[7, 1] * rMPC_CostateLambda[5, 7]));
    rMPC_CostateLambda[4, 2] := (2.0 * rMPC_Weight_Q[2] * (rMPC_StatePred[4, 2] - rMPC_StateRef[2])) + ((matA[0, 2] * rMPC_CostateLambda[5, 0]) + (matA[1, 2] * rMPC_CostateLambda[5, 1]) + (matA[2, 2] * rMPC_CostateLambda[5, 2]) + (matA[3, 2] * rMPC_CostateLambda[5, 3]) + (matA[4, 2] * rMPC_CostateLambda[5, 4]) + (matA[5, 2] * rMPC_CostateLambda[5, 5]) + (matA[6, 2] * rMPC_CostateLambda[5, 6]) + (matA[7, 2] * rMPC_CostateLambda[5, 7]));
    rMPC_CostateLambda[4, 3] := (2.0 * rMPC_Weight_Q[3] * (rMPC_StatePred[4, 3] - rMPC_StateRef[3])) + ((matA[0, 3] * rMPC_CostateLambda[5, 0]) + (matA[1, 3] * rMPC_CostateLambda[5, 1]) + (matA[2, 3] * rMPC_CostateLambda[5, 2]) + (matA[3, 3] * rMPC_CostateLambda[5, 3]) + (matA[4, 3] * rMPC_CostateLambda[5, 4]) + (matA[5, 3] * rMPC_CostateLambda[5, 5]) + (matA[6, 3] * rMPC_CostateLambda[5, 6]) + (matA[7, 3] * rMPC_CostateLambda[5, 7]));
    rMPC_CostateLambda[4, 4] := (2.0 * rMPC_Weight_Q[4] * (rMPC_StatePred[4, 4] - rMPC_StateRef[4])) + ((matA[0, 4] * rMPC_CostateLambda[5, 0]) + (matA[1, 4] * rMPC_CostateLambda[5, 1]) + (matA[2, 4] * rMPC_CostateLambda[5, 2]) + (matA[3, 4] * rMPC_CostateLambda[5, 3]) + (matA[4, 4] * rMPC_CostateLambda[5, 4]) + (matA[5, 4] * rMPC_CostateLambda[5, 5]) + (matA[6, 4] * rMPC_CostateLambda[5, 6]) + (matA[7, 4] * rMPC_CostateLambda[5, 7]));
    rMPC_CostateLambda[4, 5] := (2.0 * rMPC_Weight_Q[5] * (rMPC_StatePred[4, 5] - rMPC_StateRef[5])) + ((matA[0, 5] * rMPC_CostateLambda[5, 0]) + (matA[1, 5] * rMPC_CostateLambda[5, 1]) + (matA[2, 5] * rMPC_CostateLambda[5, 2]) + (matA[3, 5] * rMPC_CostateLambda[5, 3]) + (matA[4, 5] * rMPC_CostateLambda[5, 4]) + (matA[5, 5] * rMPC_CostateLambda[5, 5]) + (matA[6, 5] * rMPC_CostateLambda[5, 6]) + (matA[7, 5] * rMPC_CostateLambda[5, 7]));
    rMPC_CostateLambda[4, 6] := (2.0 * rMPC_Weight_Q[6] * (rMPC_StatePred[4, 6] - rMPC_StateRef[6])) + ((matA[0, 6] * rMPC_CostateLambda[5, 0]) + (matA[1, 6] * rMPC_CostateLambda[5, 1]) + (matA[2, 6] * rMPC_CostateLambda[5, 2]) + (matA[3, 6] * rMPC_CostateLambda[5, 3]) + (matA[4, 6] * rMPC_CostateLambda[5, 4]) + (matA[5, 6] * rMPC_CostateLambda[5, 5]) + (matA[6, 6] * rMPC_CostateLambda[5, 6]) + (matA[7, 6] * rMPC_CostateLambda[5, 7]));
    rMPC_CostateLambda[4, 7] := (2.0 * rMPC_Weight_Q[7] * (rMPC_StatePred[4, 7] - rMPC_StateRef[7])) + ((matA[0, 7] * rMPC_CostateLambda[5, 0]) + (matA[1, 7] * rMPC_CostateLambda[5, 1]) + (matA[2, 7] * rMPC_CostateLambda[5, 2]) + (matA[3, 7] * rMPC_CostateLambda[5, 3]) + (matA[4, 7] * rMPC_CostateLambda[5, 4]) + (matA[5, 7] * rMPC_CostateLambda[5, 5]) + (matA[6, 7] * rMPC_CostateLambda[5, 6]) + (matA[7, 7] * rMPC_CostateLambda[5, 7]));
    rMPC_GradU[4, 0] := (2.0 * rMPC_Weight_R[0] * (rMPC_ControlPred[4, 0] - rMPC_InputRef[0])) + ((matB[0, 0] * rMPC_CostateLambda[5, 0]) + (matB[1, 0] * rMPC_CostateLambda[5, 1]) + (matB[2, 0] * rMPC_CostateLambda[5, 2]) + (matB[3, 0] * rMPC_CostateLambda[5, 3]) + (matB[4, 0] * rMPC_CostateLambda[5, 4]) + (matB[5, 0] * rMPC_CostateLambda[5, 5]) + (matB[6, 0] * rMPC_CostateLambda[5, 6]) + (matB[7, 0] * rMPC_CostateLambda[5, 7]));
    rMPC_GradU[4, 1] := (2.0 * rMPC_Weight_R[1] * (rMPC_ControlPred[4, 1] - rMPC_InputRef[1])) + ((matB[0, 1] * rMPC_CostateLambda[5, 0]) + (matB[1, 1] * rMPC_CostateLambda[5, 1]) + (matB[2, 1] * rMPC_CostateLambda[5, 2]) + (matB[3, 1] * rMPC_CostateLambda[5, 3]) + (matB[4, 1] * rMPC_CostateLambda[5, 4]) + (matB[5, 1] * rMPC_CostateLambda[5, 5]) + (matB[6, 1] * rMPC_CostateLambda[5, 6]) + (matB[7, 1] * rMPC_CostateLambda[5, 7]));
    rMPC_GradU[4, 2] := (2.0 * rMPC_Weight_R[2] * (rMPC_ControlPred[4, 2] - rMPC_InputRef[2])) + ((matB[0, 2] * rMPC_CostateLambda[5, 0]) + (matB[1, 2] * rMPC_CostateLambda[5, 1]) + (matB[2, 2] * rMPC_CostateLambda[5, 2]) + (matB[3, 2] * rMPC_CostateLambda[5, 3]) + (matB[4, 2] * rMPC_CostateLambda[5, 4]) + (matB[5, 2] * rMPC_CostateLambda[5, 5]) + (matB[6, 2] * rMPC_CostateLambda[5, 6]) + (matB[7, 2] * rMPC_CostateLambda[5, 7]));

    (* Step k = 3 Costate & Gradient Computation *)
    rMPC_CostateLambda[3, 0] := (2.0 * rMPC_Weight_Q[0] * (rMPC_StatePred[3, 0] - rMPC_StateRef[0])) + ((matA[0, 0] * rMPC_CostateLambda[4, 0]) + (matA[1, 0] * rMPC_CostateLambda[4, 1]) + (matA[2, 0] * rMPC_CostateLambda[4, 2]) + (matA[3, 0] * rMPC_CostateLambda[4, 3]) + (matA[4, 0] * rMPC_CostateLambda[4, 4]) + (matA[5, 0] * rMPC_CostateLambda[4, 5]) + (matA[6, 0] * rMPC_CostateLambda[4, 6]) + (matA[7, 0] * rMPC_CostateLambda[4, 7]));
    rMPC_CostateLambda[3, 1] := (2.0 * rMPC_Weight_Q[1] * (rMPC_StatePred[3, 1] - rMPC_StateRef[1])) + ((matA[0, 1] * rMPC_CostateLambda[4, 0]) + (matA[1, 1] * rMPC_CostateLambda[4, 1]) + (matA[2, 1] * rMPC_CostateLambda[4, 2]) + (matA[3, 1] * rMPC_CostateLambda[4, 3]) + (matA[4, 1] * rMPC_CostateLambda[4, 4]) + (matA[5, 1] * rMPC_CostateLambda[4, 5]) + (matA[6, 1] * rMPC_CostateLambda[4, 6]) + (matA[7, 1] * rMPC_CostateLambda[4, 7]));
    rMPC_CostateLambda[3, 2] := (2.0 * rMPC_Weight_Q[2] * (rMPC_StatePred[3, 2] - rMPC_StateRef[2])) + ((matA[0, 2] * rMPC_CostateLambda[4, 0]) + (matA[1, 2] * rMPC_CostateLambda[4, 1]) + (matA[2, 2] * rMPC_CostateLambda[4, 2]) + (matA[3, 2] * rMPC_CostateLambda[4, 3]) + (matA[4, 2] * rMPC_CostateLambda[4, 4]) + (matA[5, 2] * rMPC_CostateLambda[4, 5]) + (matA[6, 2] * rMPC_CostateLambda[4, 6]) + (matA[7, 2] * rMPC_CostateLambda[4, 7]));
    rMPC_CostateLambda[3, 3] := (2.0 * rMPC_Weight_Q[3] * (rMPC_StatePred[3, 3] - rMPC_StateRef[3])) + ((matA[0, 3] * rMPC_CostateLambda[4, 0]) + (matA[1, 3] * rMPC_CostateLambda[4, 1]) + (matA[2, 3] * rMPC_CostateLambda[4, 2]) + (matA[3, 3] * rMPC_CostateLambda[4, 3]) + (matA[4, 3] * rMPC_CostateLambda[4, 4]) + (matA[5, 3] * rMPC_CostateLambda[4, 5]) + (matA[6, 3] * rMPC_CostateLambda[4, 6]) + (matA[7, 3] * rMPC_CostateLambda[4, 7]));
    rMPC_CostateLambda[3, 4] := (2.0 * rMPC_Weight_Q[4] * (rMPC_StatePred[3, 4] - rMPC_StateRef[4])) + ((matA[0, 4] * rMPC_CostateLambda[4, 0]) + (matA[1, 4] * rMPC_CostateLambda[4, 1]) + (matA[2, 4] * rMPC_CostateLambda[4, 2]) + (matA[3, 4] * rMPC_CostateLambda[4, 3]) + (matA[4, 4] * rMPC_CostateLambda[4, 4]) + (matA[5, 4] * rMPC_CostateLambda[4, 5]) + (matA[6, 4] * rMPC_CostateLambda[4, 6]) + (matA[7, 4] * rMPC_CostateLambda[4, 7]));
    rMPC_CostateLambda[3, 5] := (2.0 * rMPC_Weight_Q[5] * (rMPC_StatePred[3, 5] - rMPC_StateRef[5])) + ((matA[0, 5] * rMPC_CostateLambda[4, 0]) + (matA[1, 5] * rMPC_CostateLambda[4, 1]) + (matA[2, 5] * rMPC_CostateLambda[4, 2]) + (matA[3, 5] * rMPC_CostateLambda[4, 3]) + (matA[4, 5] * rMPC_CostateLambda[4, 4]) + (matA[5, 5] * rMPC_CostateLambda[4, 5]) + (matA[6, 5] * rMPC_CostateLambda[4, 6]) + (matA[7, 5] * rMPC_CostateLambda[4, 7]));
    rMPC_CostateLambda[3, 6] := (2.0 * rMPC_Weight_Q[6] * (rMPC_StatePred[3, 6] - rMPC_StateRef[6])) + ((matA[0, 6] * rMPC_CostateLambda[4, 0]) + (matA[1, 6] * rMPC_CostateLambda[4, 1]) + (matA[2, 6] * rMPC_CostateLambda[4, 2]) + (matA[3, 6] * rMPC_CostateLambda[4, 3]) + (matA[4, 6] * rMPC_CostateLambda[4, 4]) + (matA[5, 6] * rMPC_CostateLambda[4, 5]) + (matA[6, 6] * rMPC_CostateLambda[4, 6]) + (matA[7, 6] * rMPC_CostateLambda[4, 7]));
    rMPC_CostateLambda[3, 7] := (2.0 * rMPC_Weight_Q[7] * (rMPC_StatePred[3, 7] - rMPC_StateRef[7])) + ((matA[0, 7] * rMPC_CostateLambda[4, 0]) + (matA[1, 7] * rMPC_CostateLambda[4, 1]) + (matA[2, 7] * rMPC_CostateLambda[4, 2]) + (matA[3, 7] * rMPC_CostateLambda[4, 3]) + (matA[4, 7] * rMPC_CostateLambda[4, 4]) + (matA[5, 7] * rMPC_CostateLambda[4, 5]) + (matA[6, 7] * rMPC_CostateLambda[4, 6]) + (matA[7, 7] * rMPC_CostateLambda[4, 7]));
    rMPC_GradU[3, 0] := (2.0 * rMPC_Weight_R[0] * (rMPC_ControlPred[3, 0] - rMPC_InputRef[0])) + ((matB[0, 0] * rMPC_CostateLambda[4, 0]) + (matB[1, 0] * rMPC_CostateLambda[4, 1]) + (matB[2, 0] * rMPC_CostateLambda[4, 2]) + (matB[3, 0] * rMPC_CostateLambda[4, 3]) + (matB[4, 0] * rMPC_CostateLambda[4, 4]) + (matB[5, 0] * rMPC_CostateLambda[4, 5]) + (matB[6, 0] * rMPC_CostateLambda[4, 6]) + (matB[7, 0] * rMPC_CostateLambda[4, 7]));
    rMPC_GradU[3, 1] := (2.0 * rMPC_Weight_R[1] * (rMPC_ControlPred[3, 1] - rMPC_InputRef[1])) + ((matB[0, 1] * rMPC_CostateLambda[4, 0]) + (matB[1, 1] * rMPC_CostateLambda[4, 1]) + (matB[2, 1] * rMPC_CostateLambda[4, 2]) + (matB[3, 1] * rMPC_CostateLambda[4, 3]) + (matB[4, 1] * rMPC_CostateLambda[4, 4]) + (matB[5, 1] * rMPC_CostateLambda[4, 5]) + (matB[6, 1] * rMPC_CostateLambda[4, 6]) + (matB[7, 1] * rMPC_CostateLambda[4, 7]));
    rMPC_GradU[3, 2] := (2.0 * rMPC_Weight_R[2] * (rMPC_ControlPred[3, 2] - rMPC_InputRef[2])) + ((matB[0, 2] * rMPC_CostateLambda[4, 0]) + (matB[1, 2] * rMPC_CostateLambda[4, 1]) + (matB[2, 2] * rMPC_CostateLambda[4, 2]) + (matB[3, 2] * rMPC_CostateLambda[4, 3]) + (matB[4, 2] * rMPC_CostateLambda[4, 4]) + (matB[5, 2] * rMPC_CostateLambda[4, 5]) + (matB[6, 2] * rMPC_CostateLambda[4, 6]) + (matB[7, 2] * rMPC_CostateLambda[4, 7]));

    (* Step k = 2 Costate & Gradient Computation *)
    rMPC_CostateLambda[2, 0] := (2.0 * rMPC_Weight_Q[0] * (rMPC_StatePred[2, 0] - rMPC_StateRef[0])) + ((matA[0, 0] * rMPC_CostateLambda[3, 0]) + (matA[1, 0] * rMPC_CostateLambda[3, 1]) + (matA[2, 0] * rMPC_CostateLambda[3, 2]) + (matA[3, 0] * rMPC_CostateLambda[3, 3]) + (matA[4, 0] * rMPC_CostateLambda[3, 4]) + (matA[5, 0] * rMPC_CostateLambda[3, 5]) + (matA[6, 0] * rMPC_CostateLambda[3, 6]) + (matA[7, 0] * rMPC_CostateLambda[3, 7]));
    rMPC_CostateLambda[2, 1] := (2.0 * rMPC_Weight_Q[1] * (rMPC_StatePred[2, 1] - rMPC_StateRef[1])) + ((matA[0, 1] * rMPC_CostateLambda[3, 0]) + (matA[1, 1] * rMPC_CostateLambda[3, 1]) + (matA[2, 1] * rMPC_CostateLambda[3, 2]) + (matA[3, 1] * rMPC_CostateLambda[3, 3]) + (matA[4, 1] * rMPC_CostateLambda[3, 4]) + (matA[5, 1] * rMPC_CostateLambda[3, 5]) + (matA[6, 1] * rMPC_CostateLambda[3, 6]) + (matA[7, 1] * rMPC_CostateLambda[3, 7]));
    rMPC_CostateLambda[2, 2] := (2.0 * rMPC_Weight_Q[2] * (rMPC_StatePred[2, 2] - rMPC_StateRef[2])) + ((matA[0, 2] * rMPC_CostateLambda[3, 0]) + (matA[1, 2] * rMPC_CostateLambda[3, 1]) + (matA[2, 2] * rMPC_CostateLambda[3, 2]) + (matA[3, 2] * rMPC_CostateLambda[3, 3]) + (matA[4, 2] * rMPC_CostateLambda[3, 4]) + (matA[5, 2] * rMPC_CostateLambda[3, 5]) + (matA[6, 2] * rMPC_CostateLambda[3, 6]) + (matA[7, 2] * rMPC_CostateLambda[3, 7]));
    rMPC_CostateLambda[2, 3] := (2.0 * rMPC_Weight_Q[3] * (rMPC_StatePred[2, 3] - rMPC_StateRef[3])) + ((matA[0, 3] * rMPC_CostateLambda[3, 0]) + (matA[1, 3] * rMPC_CostateLambda[3, 1]) + (matA[2, 3] * rMPC_CostateLambda[3, 2]) + (matA[3, 3] * rMPC_CostateLambda[3, 3]) + (matA[4, 3] * rMPC_CostateLambda[3, 4]) + (matA[5, 3] * rMPC_CostateLambda[3, 5]) + (matA[6, 3] * rMPC_CostateLambda[3, 6]) + (matA[7, 3] * rMPC_CostateLambda[3, 7]));
    rMPC_CostateLambda[2, 4] := (2.0 * rMPC_Weight_Q[4] * (rMPC_StatePred[2, 4] - rMPC_StateRef[4])) + ((matA[0, 4] * rMPC_CostateLambda[3, 0]) + (matA[1, 4] * rMPC_CostateLambda[3, 1]) + (matA[2, 4] * rMPC_CostateLambda[3, 2]) + (matA[3, 4] * rMPC_CostateLambda[3, 3]) + (matA[4, 4] * rMPC_CostateLambda[3, 4]) + (matA[5, 4] * rMPC_CostateLambda[3, 5]) + (matA[6, 4] * rMPC_CostateLambda[3, 6]) + (matA[7, 4] * rMPC_CostateLambda[3, 7]));
    rMPC_CostateLambda[2, 5] := (2.0 * rMPC_Weight_Q[5] * (rMPC_StatePred[2, 5] - rMPC_StateRef[5])) + ((matA[0, 5] * rMPC_CostateLambda[3, 0]) + (matA[1, 5] * rMPC_CostateLambda[3, 1]) + (matA[2, 5] * rMPC_CostateLambda[3, 2]) + (matA[3, 5] * rMPC_CostateLambda[3, 3]) + (matA[4, 5] * rMPC_CostateLambda[3, 4]) + (matA[5, 5] * rMPC_CostateLambda[3, 5]) + (matA[6, 5] * rMPC_CostateLambda[3, 6]) + (matA[7, 5] * rMPC_CostateLambda[3, 7]));
    rMPC_CostateLambda[2, 6] := (2.0 * rMPC_Weight_Q[6] * (rMPC_StatePred[2, 6] - rMPC_StateRef[6])) + ((matA[0, 6] * rMPC_CostateLambda[3, 0]) + (matA[1, 6] * rMPC_CostateLambda[3, 1]) + (matA[2, 6] * rMPC_CostateLambda[3, 2]) + (matA[3, 6] * rMPC_CostateLambda[3, 3]) + (matA[4, 6] * rMPC_CostateLambda[3, 4]) + (matA[5, 6] * rMPC_CostateLambda[3, 5]) + (matA[6, 6] * rMPC_CostateLambda[3, 6]) + (matA[7, 6] * rMPC_CostateLambda[3, 7]));
    rMPC_CostateLambda[2, 7] := (2.0 * rMPC_Weight_Q[7] * (rMPC_StatePred[2, 7] - rMPC_StateRef[7])) + ((matA[0, 7] * rMPC_CostateLambda[3, 0]) + (matA[1, 7] * rMPC_CostateLambda[3, 1]) + (matA[2, 7] * rMPC_CostateLambda[3, 2]) + (matA[3, 7] * rMPC_CostateLambda[3, 3]) + (matA[4, 7] * rMPC_CostateLambda[3, 4]) + (matA[5, 7] * rMPC_CostateLambda[3, 5]) + (matA[6, 7] * rMPC_CostateLambda[3, 6]) + (matA[7, 7] * rMPC_CostateLambda[3, 7]));
    rMPC_GradU[2, 0] := (2.0 * rMPC_Weight_R[0] * (rMPC_ControlPred[2, 0] - rMPC_InputRef[0])) + ((matB[0, 0] * rMPC_CostateLambda[3, 0]) + (matB[1, 0] * rMPC_CostateLambda[3, 1]) + (matB[2, 0] * rMPC_CostateLambda[3, 2]) + (matB[3, 0] * rMPC_CostateLambda[3, 3]) + (matB[4, 0] * rMPC_CostateLambda[3, 4]) + (matB[5, 0] * rMPC_CostateLambda[3, 5]) + (matB[6, 0] * rMPC_CostateLambda[3, 6]) + (matB[7, 0] * rMPC_CostateLambda[3, 7]));
    rMPC_GradU[2, 1] := (2.0 * rMPC_Weight_R[1] * (rMPC_ControlPred[2, 1] - rMPC_InputRef[1])) + ((matB[0, 1] * rMPC_CostateLambda[3, 0]) + (matB[1, 1] * rMPC_CostateLambda[3, 1]) + (matB[2, 1] * rMPC_CostateLambda[3, 2]) + (matB[3, 1] * rMPC_CostateLambda[3, 3]) + (matB[4, 1] * rMPC_CostateLambda[3, 4]) + (matB[5, 1] * rMPC_CostateLambda[3, 5]) + (matB[6, 1] * rMPC_CostateLambda[3, 6]) + (matB[7, 1] * rMPC_CostateLambda[3, 7]));
    rMPC_GradU[2, 2] := (2.0 * rMPC_Weight_R[2] * (rMPC_ControlPred[2, 2] - rMPC_InputRef[2])) + ((matB[0, 2] * rMPC_CostateLambda[3, 0]) + (matB[1, 2] * rMPC_CostateLambda[3, 1]) + (matB[2, 2] * rMPC_CostateLambda[3, 2]) + (matB[3, 2] * rMPC_CostateLambda[3, 3]) + (matB[4, 2] * rMPC_CostateLambda[3, 4]) + (matB[5, 2] * rMPC_CostateLambda[3, 5]) + (matB[6, 2] * rMPC_CostateLambda[3, 6]) + (matB[7, 2] * rMPC_CostateLambda[3, 7]));

    (* Step k = 1 Costate & Gradient Computation *)
    rMPC_CostateLambda[1, 0] := (2.0 * rMPC_Weight_Q[0] * (rMPC_StatePred[1, 0] - rMPC_StateRef[0])) + ((matA[0, 0] * rMPC_CostateLambda[2, 0]) + (matA[1, 0] * rMPC_CostateLambda[2, 1]) + (matA[2, 0] * rMPC_CostateLambda[2, 2]) + (matA[3, 0] * rMPC_CostateLambda[2, 3]) + (matA[4, 0] * rMPC_CostateLambda[2, 4]) + (matA[5, 0] * rMPC_CostateLambda[2, 5]) + (matA[6, 0] * rMPC_CostateLambda[2, 6]) + (matA[7, 0] * rMPC_CostateLambda[2, 7]));
    rMPC_CostateLambda[1, 1] := (2.0 * rMPC_Weight_Q[1] * (rMPC_StatePred[1, 1] - rMPC_StateRef[1])) + ((matA[0, 1] * rMPC_CostateLambda[2, 0]) + (matA[1, 1] * rMPC_CostateLambda[2, 1]) + (matA[2, 1] * rMPC_CostateLambda[2, 2]) + (matA[3, 1] * rMPC_CostateLambda[2, 3]) + (matA[4, 1] * rMPC_CostateLambda[2, 4]) + (matA[5, 1] * rMPC_CostateLambda[2, 5]) + (matA[6, 1] * rMPC_CostateLambda[2, 6]) + (matA[7, 1] * rMPC_CostateLambda[2, 7]));
    rMPC_CostateLambda[1, 2] := (2.0 * rMPC_Weight_Q[2] * (rMPC_StatePred[1, 2] - rMPC_StateRef[2])) + ((matA[0, 2] * rMPC_CostateLambda[2, 0]) + (matA[1, 2] * rMPC_CostateLambda[2, 1]) + (matA[2, 2] * rMPC_CostateLambda[2, 2]) + (matA[3, 2] * rMPC_CostateLambda[2, 3]) + (matA[4, 2] * rMPC_CostateLambda[2, 4]) + (matA[5, 2] * rMPC_CostateLambda[2, 5]) + (matA[6, 2] * rMPC_CostateLambda[2, 6]) + (matA[7, 2] * rMPC_CostateLambda[2, 7]));
    rMPC_CostateLambda[1, 3] := (2.0 * rMPC_Weight_Q[3] * (rMPC_StatePred[1, 3] - rMPC_StateRef[3])) + ((matA[0, 3] * rMPC_CostateLambda[2, 0]) + (matA[1, 3] * rMPC_CostateLambda[2, 1]) + (matA[2, 3] * rMPC_CostateLambda[2, 2]) + (matA[3, 3] * rMPC_CostateLambda[2, 3]) + (matA[4, 3] * rMPC_CostateLambda[2, 4]) + (matA[5, 3] * rMPC_CostateLambda[2, 5]) + (matA[6, 3] * rMPC_CostateLambda[2, 6]) + (matA[7, 3] * rMPC_CostateLambda[2, 7]));
    rMPC_CostateLambda[1, 4] := (2.0 * rMPC_Weight_Q[4] * (rMPC_StatePred[1, 4] - rMPC_StateRef[4])) + ((matA[0, 4] * rMPC_CostateLambda[2, 0]) + (matA[1, 4] * rMPC_CostateLambda[2, 1]) + (matA[2, 4] * rMPC_CostateLambda[2, 2]) + (matA[3, 4] * rMPC_CostateLambda[2, 3]) + (matA[4, 4] * rMPC_CostateLambda[2, 4]) + (matA[5, 4] * rMPC_CostateLambda[2, 5]) + (matA[6, 4] * rMPC_CostateLambda[2, 6]) + (matA[7, 4] * rMPC_CostateLambda[2, 7]));
    rMPC_CostateLambda[1, 5] := (2.0 * rMPC_Weight_Q[5] * (rMPC_StatePred[1, 5] - rMPC_StateRef[5])) + ((matA[0, 5] * rMPC_CostateLambda[2, 0]) + (matA[1, 5] * rMPC_CostateLambda[2, 1]) + (matA[2, 5] * rMPC_CostateLambda[2, 2]) + (matA[3, 5] * rMPC_CostateLambda[2, 3]) + (matA[4, 5] * rMPC_CostateLambda[2, 4]) + (matA[5, 5] * rMPC_CostateLambda[2, 5]) + (matA[6, 5] * rMPC_CostateLambda[2, 6]) + (matA[7, 5] * rMPC_CostateLambda[2, 7]));
    rMPC_CostateLambda[1, 6] := (2.0 * rMPC_Weight_Q[6] * (rMPC_StatePred[1, 6] - rMPC_StateRef[6])) + ((matA[0, 6] * rMPC_CostateLambda[2, 0]) + (matA[1, 6] * rMPC_CostateLambda[2, 1]) + (matA[2, 6] * rMPC_CostateLambda[2, 2]) + (matA[3, 6] * rMPC_CostateLambda[2, 3]) + (matA[4, 6] * rMPC_CostateLambda[2, 4]) + (matA[5, 6] * rMPC_CostateLambda[2, 5]) + (matA[6, 6] * rMPC_CostateLambda[2, 6]) + (matA[7, 6] * rMPC_CostateLambda[2, 7]));
    rMPC_CostateLambda[1, 7] := (2.0 * rMPC_Weight_Q[7] * (rMPC_StatePred[1, 7] - rMPC_StateRef[7])) + ((matA[0, 7] * rMPC_CostateLambda[2, 0]) + (matA[1, 7] * rMPC_CostateLambda[2, 1]) + (matA[2, 7] * rMPC_CostateLambda[2, 2]) + (matA[3, 7] * rMPC_CostateLambda[2, 3]) + (matA[4, 7] * rMPC_CostateLambda[2, 4]) + (matA[5, 7] * rMPC_CostateLambda[2, 5]) + (matA[6, 7] * rMPC_CostateLambda[2, 6]) + (matA[7, 7] * rMPC_CostateLambda[2, 7]));
    rMPC_GradU[1, 0] := (2.0 * rMPC_Weight_R[0] * (rMPC_ControlPred[1, 0] - rMPC_InputRef[0])) + ((matB[0, 0] * rMPC_CostateLambda[2, 0]) + (matB[1, 0] * rMPC_CostateLambda[2, 1]) + (matB[2, 0] * rMPC_CostateLambda[2, 2]) + (matB[3, 0] * rMPC_CostateLambda[2, 3]) + (matB[4, 0] * rMPC_CostateLambda[2, 4]) + (matB[5, 0] * rMPC_CostateLambda[2, 5]) + (matB[6, 0] * rMPC_CostateLambda[2, 6]) + (matB[7, 0] * rMPC_CostateLambda[2, 7]));
    rMPC_GradU[1, 1] := (2.0 * rMPC_Weight_R[1] * (rMPC_ControlPred[1, 1] - rMPC_InputRef[1])) + ((matB[0, 1] * rMPC_CostateLambda[2, 0]) + (matB[1, 1] * rMPC_CostateLambda[2, 1]) + (matB[2, 1] * rMPC_CostateLambda[2, 2]) + (matB[3, 1] * rMPC_CostateLambda[2, 3]) + (matB[4, 1] * rMPC_CostateLambda[2, 4]) + (matB[5, 1] * rMPC_CostateLambda[2, 5]) + (matB[6, 1] * rMPC_CostateLambda[2, 6]) + (matB[7, 1] * rMPC_CostateLambda[2, 7]));
    rMPC_GradU[1, 2] := (2.0 * rMPC_Weight_R[2] * (rMPC_ControlPred[1, 2] - rMPC_InputRef[2])) + ((matB[0, 2] * rMPC_CostateLambda[2, 0]) + (matB[1, 2] * rMPC_CostateLambda[2, 1]) + (matB[2, 2] * rMPC_CostateLambda[2, 2]) + (matB[3, 2] * rMPC_CostateLambda[2, 3]) + (matB[4, 2] * rMPC_CostateLambda[2, 4]) + (matB[5, 2] * rMPC_CostateLambda[2, 5]) + (matB[6, 2] * rMPC_CostateLambda[2, 6]) + (matB[7, 2] * rMPC_CostateLambda[2, 7]));

    (* Step k = 0 Costate & Gradient Computation *)
    rMPC_CostateLambda[0, 0] := (2.0 * rMPC_Weight_Q[0] * (rMPC_StatePred[0, 0] - rMPC_StateRef[0])) + ((matA[0, 0] * rMPC_CostateLambda[1, 0]) + (matA[1, 0] * rMPC_CostateLambda[1, 1]) + (matA[2, 0] * rMPC_CostateLambda[1, 2]) + (matA[3, 0] * rMPC_CostateLambda[1, 3]) + (matA[4, 0] * rMPC_CostateLambda[1, 4]) + (matA[5, 0] * rMPC_CostateLambda[1, 5]) + (matA[6, 0] * rMPC_CostateLambda[1, 6]) + (matA[7, 0] * rMPC_CostateLambda[1, 7]));
    rMPC_CostateLambda[0, 1] := (2.0 * rMPC_Weight_Q[1] * (rMPC_StatePred[0, 1] - rMPC_StateRef[1])) + ((matA[0, 1] * rMPC_CostateLambda[1, 0]) + (matA[1, 1] * rMPC_CostateLambda[1, 1]) + (matA[2, 1] * rMPC_CostateLambda[1, 2]) + (matA[3, 1] * rMPC_CostateLambda[1, 3]) + (matA[4, 1] * rMPC_CostateLambda[1, 4]) + (matA[5, 1] * rMPC_CostateLambda[1, 5]) + (matA[6, 1] * rMPC_CostateLambda[1, 6]) + (matA[7, 1] * rMPC_CostateLambda[1, 7]));
    rMPC_CostateLambda[0, 2] := (2.0 * rMPC_Weight_Q[2] * (rMPC_StatePred[0, 2] - rMPC_StateRef[2])) + ((matA[0, 2] * rMPC_CostateLambda[1, 0]) + (matA[1, 2] * rMPC_CostateLambda[1, 1]) + (matA[2, 2] * rMPC_CostateLambda[1, 2]) + (matA[3, 2] * rMPC_CostateLambda[1, 3]) + (matA[4, 2] * rMPC_CostateLambda[1, 4]) + (matA[5, 2] * rMPC_CostateLambda[1, 5]) + (matA[6, 2] * rMPC_CostateLambda[1, 6]) + (matA[7, 2] * rMPC_CostateLambda[1, 7]));
    rMPC_CostateLambda[0, 3] := (2.0 * rMPC_Weight_Q[3] * (rMPC_StatePred[0, 3] - rMPC_StateRef[3])) + ((matA[0, 3] * rMPC_CostateLambda[1, 0]) + (matA[1, 3] * rMPC_CostateLambda[1, 1]) + (matA[2, 3] * rMPC_CostateLambda[1, 2]) + (matA[3, 3] * rMPC_CostateLambda[1, 3]) + (matA[4, 3] * rMPC_CostateLambda[1, 4]) + (matA[5, 3] * rMPC_CostateLambda[1, 5]) + (matA[6, 3] * rMPC_CostateLambda[1, 6]) + (matA[7, 3] * rMPC_CostateLambda[1, 7]));
    rMPC_CostateLambda[0, 4] := (2.0 * rMPC_Weight_Q[4] * (rMPC_StatePred[0, 4] - rMPC_StateRef[4])) + ((matA[0, 4] * rMPC_CostateLambda[1, 0]) + (matA[1, 4] * rMPC_CostateLambda[1, 1]) + (matA[2, 4] * rMPC_CostateLambda[1, 2]) + (matA[3, 4] * rMPC_CostateLambda[1, 3]) + (matA[4, 4] * rMPC_CostateLambda[1, 4]) + (matA[5, 4] * rMPC_CostateLambda[1, 5]) + (matA[6, 4] * rMPC_CostateLambda[1, 6]) + (matA[7, 4] * rMPC_CostateLambda[1, 7]));
    rMPC_CostateLambda[0, 5] := (2.0 * rMPC_Weight_Q[5] * (rMPC_StatePred[0, 5] - rMPC_StateRef[5])) + ((matA[0, 5] * rMPC_CostateLambda[1, 0]) + (matA[1, 5] * rMPC_CostateLambda[1, 1]) + (matA[2, 5] * rMPC_CostateLambda[1, 2]) + (matA[3, 5] * rMPC_CostateLambda[1, 3]) + (matA[4, 5] * rMPC_CostateLambda[1, 4]) + (matA[5, 5] * rMPC_CostateLambda[1, 5]) + (matA[6, 5] * rMPC_CostateLambda[1, 6]) + (matA[7, 5] * rMPC_CostateLambda[1, 7]));
    rMPC_CostateLambda[0, 6] := (2.0 * rMPC_Weight_Q[6] * (rMPC_StatePred[0, 6] - rMPC_StateRef[6])) + ((matA[0, 6] * rMPC_CostateLambda[1, 0]) + (matA[1, 6] * rMPC_CostateLambda[1, 1]) + (matA[2, 6] * rMPC_CostateLambda[1, 2]) + (matA[3, 6] * rMPC_CostateLambda[1, 3]) + (matA[4, 6] * rMPC_CostateLambda[1, 4]) + (matA[5, 6] * rMPC_CostateLambda[1, 5]) + (matA[6, 6] * rMPC_CostateLambda[1, 6]) + (matA[7, 6] * rMPC_CostateLambda[1, 7]));
    rMPC_CostateLambda[0, 7] := (2.0 * rMPC_Weight_Q[7] * (rMPC_StatePred[0, 7] - rMPC_StateRef[7])) + ((matA[0, 7] * rMPC_CostateLambda[1, 0]) + (matA[1, 7] * rMPC_CostateLambda[1, 1]) + (matA[2, 7] * rMPC_CostateLambda[1, 2]) + (matA[3, 7] * rMPC_CostateLambda[1, 3]) + (matA[4, 7] * rMPC_CostateLambda[1, 4]) + (matA[5, 7] * rMPC_CostateLambda[1, 5]) + (matA[6, 7] * rMPC_CostateLambda[1, 6]) + (matA[7, 7] * rMPC_CostateLambda[1, 7]));
    rMPC_GradU[0, 0] := (2.0 * rMPC_Weight_R[0] * (rMPC_ControlPred[0, 0] - rMPC_InputRef[0])) + ((matB[0, 0] * rMPC_CostateLambda[1, 0]) + (matB[1, 0] * rMPC_CostateLambda[1, 1]) + (matB[2, 0] * rMPC_CostateLambda[1, 2]) + (matB[3, 0] * rMPC_CostateLambda[1, 3]) + (matB[4, 0] * rMPC_CostateLambda[1, 4]) + (matB[5, 0] * rMPC_CostateLambda[1, 5]) + (matB[6, 0] * rMPC_CostateLambda[1, 6]) + (matB[7, 0] * rMPC_CostateLambda[1, 7]));
    rMPC_GradU[0, 1] := (2.0 * rMPC_Weight_R[1] * (rMPC_ControlPred[0, 1] - rMPC_InputRef[1])) + ((matB[0, 1] * rMPC_CostateLambda[1, 0]) + (matB[1, 1] * rMPC_CostateLambda[1, 1]) + (matB[2, 1] * rMPC_CostateLambda[1, 2]) + (matB[3, 1] * rMPC_CostateLambda[1, 3]) + (matB[4, 1] * rMPC_CostateLambda[1, 4]) + (matB[5, 1] * rMPC_CostateLambda[1, 5]) + (matB[6, 1] * rMPC_CostateLambda[1, 6]) + (matB[7, 1] * rMPC_CostateLambda[1, 7]));
    rMPC_GradU[0, 2] := (2.0 * rMPC_Weight_R[2] * (rMPC_ControlPred[0, 2] - rMPC_InputRef[2])) + ((matB[0, 2] * rMPC_CostateLambda[1, 0]) + (matB[1, 2] * rMPC_CostateLambda[1, 1]) + (matB[2, 2] * rMPC_CostateLambda[1, 2]) + (matB[3, 2] * rMPC_CostateLambda[1, 3]) + (matB[4, 2] * rMPC_CostateLambda[1, 4]) + (matB[5, 2] * rMPC_CostateLambda[1, 5]) + (matB[6, 2] * rMPC_CostateLambda[1, 6]) + (matB[7, 2] * rMPC_CostateLambda[1, 7]));

    (* ----------------------------------------------------------------------------------------- *)
    (* 4. PROJECTED GRADIENT DESCENT (PGD) STEP WITH PHYSICAL ACTUATOR CLAMPING                 *)
    (* ----------------------------------------------------------------------------------------- *)
    rGradNormSq := 0.0;
    (* Step k = 0 Actuator Update *)
    rMPC_ControlPred[0, 0] := rMPC_ControlPred[0, 0] - (rMPC_StepSize * rMPC_GradU[0, 0]);
    IF rMPC_ControlPred[0, 0] < rMPC_RakeHeight_Min_mm THEN
        rMPC_ControlPred[0, 0] := rMPC_RakeHeight_Min_mm;
    ELSIF rMPC_ControlPred[0, 0] > rMPC_RakeHeight_Max_mm THEN
        rMPC_ControlPred[0, 0] := rMPC_RakeHeight_Max_mm;
    END_IF;
    rGradNormSq := rGradNormSq + (rMPC_GradU[0, 0] * rMPC_GradU[0, 0]);
    rMPC_ControlPred[0, 1] := rMPC_ControlPred[0, 1] - (rMPC_StepSize * 0.150 * rMPC_GradU[0, 1]);
    IF rMPC_ControlPred[0, 1] < rMPC_RakeSpeed_Min_rpm THEN
        rMPC_ControlPred[0, 1] := rMPC_RakeSpeed_Min_rpm;
    ELSIF rMPC_ControlPred[0, 1] > rMPC_RakeSpeed_Max_rpm THEN
        rMPC_ControlPred[0, 1] := rMPC_RakeSpeed_Max_rpm;
    END_IF;
    rGradNormSq := rGradNormSq + (rMPC_GradU[0, 1] * rMPC_GradU[0, 1]);
    rMPC_ControlPred[0, 2] := rMPC_ControlPred[0, 2] - (rMPC_StepSize * 0.500 * rMPC_GradU[0, 2]);
    IF rMPC_ControlPred[0, 2] < rMPC_ValvePos_Min_pct THEN
        rMPC_ControlPred[0, 2] := rMPC_ValvePos_Min_pct;
    ELSIF rMPC_ControlPred[0, 2] > rMPC_ValvePos_Max_pct THEN
        rMPC_ControlPred[0, 2] := rMPC_ValvePos_Max_pct;
    END_IF;
    rGradNormSq := rGradNormSq + (rMPC_GradU[0, 2] * rMPC_GradU[0, 2]);

    (* Step k = 1 Actuator Update *)
    rMPC_ControlPred[1, 0] := rMPC_ControlPred[1, 0] - (rMPC_StepSize * rMPC_GradU[1, 0]);
    IF rMPC_ControlPred[1, 0] < rMPC_RakeHeight_Min_mm THEN
        rMPC_ControlPred[1, 0] := rMPC_RakeHeight_Min_mm;
    ELSIF rMPC_ControlPred[1, 0] > rMPC_RakeHeight_Max_mm THEN
        rMPC_ControlPred[1, 0] := rMPC_RakeHeight_Max_mm;
    END_IF;
    rGradNormSq := rGradNormSq + (rMPC_GradU[1, 0] * rMPC_GradU[1, 0]);
    rMPC_ControlPred[1, 1] := rMPC_ControlPred[1, 1] - (rMPC_StepSize * 0.150 * rMPC_GradU[1, 1]);
    IF rMPC_ControlPred[1, 1] < rMPC_RakeSpeed_Min_rpm THEN
        rMPC_ControlPred[1, 1] := rMPC_RakeSpeed_Min_rpm;
    ELSIF rMPC_ControlPred[1, 1] > rMPC_RakeSpeed_Max_rpm THEN
        rMPC_ControlPred[1, 1] := rMPC_RakeSpeed_Max_rpm;
    END_IF;
    rGradNormSq := rGradNormSq + (rMPC_GradU[1, 1] * rMPC_GradU[1, 1]);
    rMPC_ControlPred[1, 2] := rMPC_ControlPred[1, 2] - (rMPC_StepSize * 0.500 * rMPC_GradU[1, 2]);
    IF rMPC_ControlPred[1, 2] < rMPC_ValvePos_Min_pct THEN
        rMPC_ControlPred[1, 2] := rMPC_ValvePos_Min_pct;
    ELSIF rMPC_ControlPred[1, 2] > rMPC_ValvePos_Max_pct THEN
        rMPC_ControlPred[1, 2] := rMPC_ValvePos_Max_pct;
    END_IF;
    rGradNormSq := rGradNormSq + (rMPC_GradU[1, 2] * rMPC_GradU[1, 2]);

    (* Step k = 2 Actuator Update *)
    rMPC_ControlPred[2, 0] := rMPC_ControlPred[2, 0] - (rMPC_StepSize * rMPC_GradU[2, 0]);
    IF rMPC_ControlPred[2, 0] < rMPC_RakeHeight_Min_mm THEN
        rMPC_ControlPred[2, 0] := rMPC_RakeHeight_Min_mm;
    ELSIF rMPC_ControlPred[2, 0] > rMPC_RakeHeight_Max_mm THEN
        rMPC_ControlPred[2, 0] := rMPC_RakeHeight_Max_mm;
    END_IF;
    rGradNormSq := rGradNormSq + (rMPC_GradU[2, 0] * rMPC_GradU[2, 0]);
    rMPC_ControlPred[2, 1] := rMPC_ControlPred[2, 1] - (rMPC_StepSize * 0.150 * rMPC_GradU[2, 1]);
    IF rMPC_ControlPred[2, 1] < rMPC_RakeSpeed_Min_rpm THEN
        rMPC_ControlPred[2, 1] := rMPC_RakeSpeed_Min_rpm;
    ELSIF rMPC_ControlPred[2, 1] > rMPC_RakeSpeed_Max_rpm THEN
        rMPC_ControlPred[2, 1] := rMPC_RakeSpeed_Max_rpm;
    END_IF;
    rGradNormSq := rGradNormSq + (rMPC_GradU[2, 1] * rMPC_GradU[2, 1]);
    rMPC_ControlPred[2, 2] := rMPC_ControlPred[2, 2] - (rMPC_StepSize * 0.500 * rMPC_GradU[2, 2]);
    IF rMPC_ControlPred[2, 2] < rMPC_ValvePos_Min_pct THEN
        rMPC_ControlPred[2, 2] := rMPC_ValvePos_Min_pct;
    ELSIF rMPC_ControlPred[2, 2] > rMPC_ValvePos_Max_pct THEN
        rMPC_ControlPred[2, 2] := rMPC_ValvePos_Max_pct;
    END_IF;
    rGradNormSq := rGradNormSq + (rMPC_GradU[2, 2] * rMPC_GradU[2, 2]);

    (* Step k = 3 Actuator Update *)
    rMPC_ControlPred[3, 0] := rMPC_ControlPred[3, 0] - (rMPC_StepSize * rMPC_GradU[3, 0]);
    IF rMPC_ControlPred[3, 0] < rMPC_RakeHeight_Min_mm THEN
        rMPC_ControlPred[3, 0] := rMPC_RakeHeight_Min_mm;
    ELSIF rMPC_ControlPred[3, 0] > rMPC_RakeHeight_Max_mm THEN
        rMPC_ControlPred[3, 0] := rMPC_RakeHeight_Max_mm;
    END_IF;
    rGradNormSq := rGradNormSq + (rMPC_GradU[3, 0] * rMPC_GradU[3, 0]);
    rMPC_ControlPred[3, 1] := rMPC_ControlPred[3, 1] - (rMPC_StepSize * 0.150 * rMPC_GradU[3, 1]);
    IF rMPC_ControlPred[3, 1] < rMPC_RakeSpeed_Min_rpm THEN
        rMPC_ControlPred[3, 1] := rMPC_RakeSpeed_Min_rpm;
    ELSIF rMPC_ControlPred[3, 1] > rMPC_RakeSpeed_Max_rpm THEN
        rMPC_ControlPred[3, 1] := rMPC_RakeSpeed_Max_rpm;
    END_IF;
    rGradNormSq := rGradNormSq + (rMPC_GradU[3, 1] * rMPC_GradU[3, 1]);
    rMPC_ControlPred[3, 2] := rMPC_ControlPred[3, 2] - (rMPC_StepSize * 0.500 * rMPC_GradU[3, 2]);
    IF rMPC_ControlPred[3, 2] < rMPC_ValvePos_Min_pct THEN
        rMPC_ControlPred[3, 2] := rMPC_ValvePos_Min_pct;
    ELSIF rMPC_ControlPred[3, 2] > rMPC_ValvePos_Max_pct THEN
        rMPC_ControlPred[3, 2] := rMPC_ValvePos_Max_pct;
    END_IF;
    rGradNormSq := rGradNormSq + (rMPC_GradU[3, 2] * rMPC_GradU[3, 2]);

    (* Step k = 4 Actuator Update *)
    rMPC_ControlPred[4, 0] := rMPC_ControlPred[4, 0] - (rMPC_StepSize * rMPC_GradU[4, 0]);
    IF rMPC_ControlPred[4, 0] < rMPC_RakeHeight_Min_mm THEN
        rMPC_ControlPred[4, 0] := rMPC_RakeHeight_Min_mm;
    ELSIF rMPC_ControlPred[4, 0] > rMPC_RakeHeight_Max_mm THEN
        rMPC_ControlPred[4, 0] := rMPC_RakeHeight_Max_mm;
    END_IF;
    rGradNormSq := rGradNormSq + (rMPC_GradU[4, 0] * rMPC_GradU[4, 0]);
    rMPC_ControlPred[4, 1] := rMPC_ControlPred[4, 1] - (rMPC_StepSize * 0.150 * rMPC_GradU[4, 1]);
    IF rMPC_ControlPred[4, 1] < rMPC_RakeSpeed_Min_rpm THEN
        rMPC_ControlPred[4, 1] := rMPC_RakeSpeed_Min_rpm;
    ELSIF rMPC_ControlPred[4, 1] > rMPC_RakeSpeed_Max_rpm THEN
        rMPC_ControlPred[4, 1] := rMPC_RakeSpeed_Max_rpm;
    END_IF;
    rGradNormSq := rGradNormSq + (rMPC_GradU[4, 1] * rMPC_GradU[4, 1]);
    rMPC_ControlPred[4, 2] := rMPC_ControlPred[4, 2] - (rMPC_StepSize * 0.500 * rMPC_GradU[4, 2]);
    IF rMPC_ControlPred[4, 2] < rMPC_ValvePos_Min_pct THEN
        rMPC_ControlPred[4, 2] := rMPC_ValvePos_Min_pct;
    ELSIF rMPC_ControlPred[4, 2] > rMPC_ValvePos_Max_pct THEN
        rMPC_ControlPred[4, 2] := rMPC_ValvePos_Max_pct;
    END_IF;
    rGradNormSq := rGradNormSq + (rMPC_GradU[4, 2] * rMPC_GradU[4, 2]);

    (* Step k = 5 Actuator Update *)
    rMPC_ControlPred[5, 0] := rMPC_ControlPred[5, 0] - (rMPC_StepSize * rMPC_GradU[5, 0]);
    IF rMPC_ControlPred[5, 0] < rMPC_RakeHeight_Min_mm THEN
        rMPC_ControlPred[5, 0] := rMPC_RakeHeight_Min_mm;
    ELSIF rMPC_ControlPred[5, 0] > rMPC_RakeHeight_Max_mm THEN
        rMPC_ControlPred[5, 0] := rMPC_RakeHeight_Max_mm;
    END_IF;
    rGradNormSq := rGradNormSq + (rMPC_GradU[5, 0] * rMPC_GradU[5, 0]);
    rMPC_ControlPred[5, 1] := rMPC_ControlPred[5, 1] - (rMPC_StepSize * 0.150 * rMPC_GradU[5, 1]);
    IF rMPC_ControlPred[5, 1] < rMPC_RakeSpeed_Min_rpm THEN
        rMPC_ControlPred[5, 1] := rMPC_RakeSpeed_Min_rpm;
    ELSIF rMPC_ControlPred[5, 1] > rMPC_RakeSpeed_Max_rpm THEN
        rMPC_ControlPred[5, 1] := rMPC_RakeSpeed_Max_rpm;
    END_IF;
    rGradNormSq := rGradNormSq + (rMPC_GradU[5, 1] * rMPC_GradU[5, 1]);
    rMPC_ControlPred[5, 2] := rMPC_ControlPred[5, 2] - (rMPC_StepSize * 0.500 * rMPC_GradU[5, 2]);
    IF rMPC_ControlPred[5, 2] < rMPC_ValvePos_Min_pct THEN
        rMPC_ControlPred[5, 2] := rMPC_ValvePos_Min_pct;
    ELSIF rMPC_ControlPred[5, 2] > rMPC_ValvePos_Max_pct THEN
        rMPC_ControlPred[5, 2] := rMPC_ValvePos_Max_pct;
    END_IF;
    rGradNormSq := rGradNormSq + (rMPC_GradU[5, 2] * rMPC_GradU[5, 2]);

    (* Step k = 6 Actuator Update *)
    rMPC_ControlPred[6, 0] := rMPC_ControlPred[6, 0] - (rMPC_StepSize * rMPC_GradU[6, 0]);
    IF rMPC_ControlPred[6, 0] < rMPC_RakeHeight_Min_mm THEN
        rMPC_ControlPred[6, 0] := rMPC_RakeHeight_Min_mm;
    ELSIF rMPC_ControlPred[6, 0] > rMPC_RakeHeight_Max_mm THEN
        rMPC_ControlPred[6, 0] := rMPC_RakeHeight_Max_mm;
    END_IF;
    rGradNormSq := rGradNormSq + (rMPC_GradU[6, 0] * rMPC_GradU[6, 0]);
    rMPC_ControlPred[6, 1] := rMPC_ControlPred[6, 1] - (rMPC_StepSize * 0.150 * rMPC_GradU[6, 1]);
    IF rMPC_ControlPred[6, 1] < rMPC_RakeSpeed_Min_rpm THEN
        rMPC_ControlPred[6, 1] := rMPC_RakeSpeed_Min_rpm;
    ELSIF rMPC_ControlPred[6, 1] > rMPC_RakeSpeed_Max_rpm THEN
        rMPC_ControlPred[6, 1] := rMPC_RakeSpeed_Max_rpm;
    END_IF;
    rGradNormSq := rGradNormSq + (rMPC_GradU[6, 1] * rMPC_GradU[6, 1]);
    rMPC_ControlPred[6, 2] := rMPC_ControlPred[6, 2] - (rMPC_StepSize * 0.500 * rMPC_GradU[6, 2]);
    IF rMPC_ControlPred[6, 2] < rMPC_ValvePos_Min_pct THEN
        rMPC_ControlPred[6, 2] := rMPC_ValvePos_Min_pct;
    ELSIF rMPC_ControlPred[6, 2] > rMPC_ValvePos_Max_pct THEN
        rMPC_ControlPred[6, 2] := rMPC_ValvePos_Max_pct;
    END_IF;
    rGradNormSq := rGradNormSq + (rMPC_GradU[6, 2] * rMPC_GradU[6, 2]);

    (* Step k = 7 Actuator Update *)
    rMPC_ControlPred[7, 0] := rMPC_ControlPred[7, 0] - (rMPC_StepSize * rMPC_GradU[7, 0]);
    IF rMPC_ControlPred[7, 0] < rMPC_RakeHeight_Min_mm THEN
        rMPC_ControlPred[7, 0] := rMPC_RakeHeight_Min_mm;
    ELSIF rMPC_ControlPred[7, 0] > rMPC_RakeHeight_Max_mm THEN
        rMPC_ControlPred[7, 0] := rMPC_RakeHeight_Max_mm;
    END_IF;
    rGradNormSq := rGradNormSq + (rMPC_GradU[7, 0] * rMPC_GradU[7, 0]);
    rMPC_ControlPred[7, 1] := rMPC_ControlPred[7, 1] - (rMPC_StepSize * 0.150 * rMPC_GradU[7, 1]);
    IF rMPC_ControlPred[7, 1] < rMPC_RakeSpeed_Min_rpm THEN
        rMPC_ControlPred[7, 1] := rMPC_RakeSpeed_Min_rpm;
    ELSIF rMPC_ControlPred[7, 1] > rMPC_RakeSpeed_Max_rpm THEN
        rMPC_ControlPred[7, 1] := rMPC_RakeSpeed_Max_rpm;
    END_IF;
    rGradNormSq := rGradNormSq + (rMPC_GradU[7, 1] * rMPC_GradU[7, 1]);
    rMPC_ControlPred[7, 2] := rMPC_ControlPred[7, 2] - (rMPC_StepSize * 0.500 * rMPC_GradU[7, 2]);
    IF rMPC_ControlPred[7, 2] < rMPC_ValvePos_Min_pct THEN
        rMPC_ControlPred[7, 2] := rMPC_ValvePos_Min_pct;
    ELSIF rMPC_ControlPred[7, 2] > rMPC_ValvePos_Max_pct THEN
        rMPC_ControlPred[7, 2] := rMPC_ValvePos_Max_pct;
    END_IF;
    rGradNormSq := rGradNormSq + (rMPC_GradU[7, 2] * rMPC_GradU[7, 2]);

    rMPC_OptResidual := SQRT(rGradNormSq);
    iMPC_IterationsUsed := 1;

    (* ----------------------------------------------------------------------------------------- *)
    (* 5. RECEDING FIRST-STEP ACTUATOR SLEW-RATE LIMITING & PHYSICAL ASSIGNMENT                  *)
    (* ----------------------------------------------------------------------------------------- *)
    (* Rake Knife Vertical Height Slew Rate Clamping *)
    rDeltaU0 := rMPC_ControlPred[0, 0] - rMPC_LastCmd_RakeHeight_mm;
    IF rDeltaU0 > (rMPC_MaxSlew_RakeHeight_mms * rDeltaTime_sec) THEN
        rMPC_LastCmd_RakeHeight_mm := rMPC_LastCmd_RakeHeight_mm + (rMPC_MaxSlew_RakeHeight_mms * rDeltaTime_sec);
    ELSIF rDeltaU0 < (-rMPC_MaxSlew_RakeHeight_mms * rDeltaTime_sec) THEN
        rMPC_LastCmd_RakeHeight_mm := rMPC_LastCmd_RakeHeight_mm - (rMPC_MaxSlew_RakeHeight_mms * rDeltaTime_sec);
    ELSE
        rMPC_LastCmd_RakeHeight_mm := rMPC_ControlPred[0, 0];
    END_IF;

    (* Rake Rotational Speed Slew Rate Clamping *)
    rDeltaU1 := rMPC_ControlPred[0, 1] - rMPC_LastCmd_RakeSpeed_rpm;
    IF rDeltaU1 > (rMPC_MaxSlew_RakeSpeed_rpms * rDeltaTime_sec) THEN
        rMPC_LastCmd_RakeSpeed_rpm := rMPC_LastCmd_RakeSpeed_rpm + (rMPC_MaxSlew_RakeSpeed_rpms * rDeltaTime_sec);
    ELSIF rDeltaU1 < (-rMPC_MaxSlew_RakeSpeed_rpms * rDeltaTime_sec) THEN
        rMPC_LastCmd_RakeSpeed_rpm := rMPC_LastCmd_RakeSpeed_rpm - (rMPC_MaxSlew_RakeSpeed_rpms * rDeltaTime_sec);
    ELSE
        rMPC_LastCmd_RakeSpeed_rpm := rMPC_ControlPred[0, 1];
    END_IF;

    (* Wort Runoff Throttle Valve Position Slew Rate Clamping *)
    rDeltaU2 := rMPC_ControlPred[0, 2] - rMPC_LastCmd_ValvePos_pct;
    IF rDeltaU2 > (rMPC_MaxSlew_ValvePos_pcts * rDeltaTime_sec) THEN
        rMPC_LastCmd_ValvePos_pct := rMPC_LastCmd_ValvePos_pct + (rMPC_MaxSlew_ValvePos_pcts * rDeltaTime_sec);
    ELSIF rDeltaU2 < (-rMPC_MaxSlew_ValvePos_pcts * rDeltaTime_sec) THEN
        rMPC_LastCmd_ValvePos_pct := rMPC_LastCmd_ValvePos_pct - (rMPC_MaxSlew_ValvePos_pcts * rDeltaTime_sec);
    ELSE
        rMPC_LastCmd_ValvePos_pct := rMPC_ControlPred[0, 2];
    END_IF;

    (* Production FSM Interlock on Actuator Commands *)
    IF (iCurrentPackML_State >= 5) AND (iCurrentPackML_State <= 9) AND (NOT bSafetyLoopTripped) THEN
        rCmd_Rake_ServoHeight_mm          := rMPC_LastCmd_RakeHeight_mm;
        rCmd_Rake_RotationalSpeed_rpm      := rMPC_LastCmd_RakeSpeed_rpm;
        rCmd_WortRunoff_ThrottleValve_pct := rMPC_LastCmd_ValvePos_pct;
        bCmd_Rake_DriveEnable             := TRUE;
        bCmd_Rake_DirectionReverse        := FALSE;
    ELSIF (iCurrentPackML_State = 13) AND (NOT bSafetyLoopTripped) THEN
        (* Spent Grain Discharge Scraper State Override *)
        rCmd_Rake_ServoHeight_mm          := 15.0;  (* Lowered to scraper shoe contact *)
        rCmd_Rake_RotationalSpeed_rpm      := 2.80;  (* High-torque discharge scraper speed *)
        rCmd_WortRunoff_ThrottleValve_pct := 0.0;   (* Closed *)
        bCmd_Rake_DriveEnable             := TRUE;
        bCmd_Rake_DirectionReverse        := TRUE;  (* Reverse direction pushes spent grain *)
    ELSE
        IF (iCurrentPackML_State < 5) OR (bSafetyLoopTripped) THEN
            rCmd_Rake_ServoHeight_mm          := 450.0; (* Parked top position *)
            rCmd_Rake_RotationalSpeed_rpm      := 0.0;
            rCmd_WortRunoff_ThrottleValve_pct := 0.0;
            bCmd_Rake_DriveEnable             := FALSE;
            bCmd_Rake_DirectionReverse        := FALSE;
        END_IF;
    END_IF;


(* ================================================================================================= *)
(* PHASE 4: 16-STAGE DETERMINISTIC PRODUCTION PACKML FINITE STATE MACHINE (FSM)                     *)
(* ================================================================================================= *)
(* Coordinates multi-vessel mash conversion transfer, lautering, vorlauf, sparging, and discharge.  *)
(* ================================================================================================= *)

    (* Detect State Entry Edge *)
    IF iCurrentPackML_State <> iPackML_PrevState THEN
        bPackML_StateEntryPulse := TRUE;
        udiPackML_StateTimer_ms := 0;
        iPackML_PrevState := iCurrentPackML_State;
    ELSE
        bPackML_StateEntryPulse := FALSE;
        IF udiPackML_StateTimer_ms < 16#FFFFFFFF THEN
            udiPackML_StateTimer_ms := udiPackML_StateTimer_ms + 1;
        END_IF;
    END_IF;
    udiStateDwellTime_ms := udiPackML_StateTimer_ms;

    (* Safety Trip Override to Emergency Trip State *)
    IF (bSafetyLoopTripped OR (NOT bEmergencyStopCircuit_OK)) AND (iCurrentPackML_State <> 16) AND (iCurrentPackML_State <> 0) THEN
        iCurrentPackML_State := 16; (* Transition immediately to STATE_16_BED_COLLAPSE_EMERGENCY_TRIP *)
    END_IF;

    (* PackML Master Finite State Machine Execution *)
    CASE iCurrentPackML_State OF

        0: (* STATE_00_UNDEFINED_COLD_INIT *)
            sPackML_StateName := 'UNDEFINED_COLD_INIT';
            bSystemReady   := FALSE;
            bSystemRunning := FALSE;
            bSystemFaulted := FALSE;
            rPackML_PhaseProgress_pct := 0.0;
            (* All discrete actuators commanded safe OFF *)
            bCmd_Vorlauf_DivertValve_Open       := FALSE;
            bCmd_Kettle_InfeedValve_Open        := FALSE;
            bCmd_WeakWort_DrainValve_Open       := FALSE;
            bCmd_FoundationWater_FillValve_Open := FALSE;
            bCmd_Rake_DriveEnable               := FALSE;
            bCmd_SpentGrain_HydraulicGate_Open  := FALSE;
            bCmd_SpentGrain_HydraulicGate_Close := TRUE;
            bCmd_SpentGrain_Scraper_Deploy      := FALSE;
            bCmd_Underlet_BackwashPump_Start    := FALSE;
            bCmd_Underlet_WaterJetValves_Open   := FALSE;
            bCmd_CIP_SupplyValve_Open           := FALSE;
            bCmd_CIP_ScavengePump_Start         := FALSE;
            rCmd_MashInfeedPump_Speed_pct       := 0.0;
            rCmd_WortRunoffPump_Speed_pct       := 0.0;
            rCmd_SpargeWater_ControlValve_pct   := 0.0;
            rCmd_SpargeWater_SteamValve_pct     := 0.0;
            IF bColdStartInitialized THEN
                iCurrentPackML_State := 1; (* Advance to Ready *)
            END_IF;

        1: (* STATE_01_STOPPED_READY *)
            sPackML_StateName := 'STOPPED_READY';
            bSystemReady   := bEmergencyStopCircuit_OK AND (NOT bSafetyLoopTripped) AND (NOT bTMR1_TotalFailure);
            bSystemRunning := FALSE;
            bSystemFaulted := FALSE;
            rPackML_PhaseProgress_pct := 0.0;
            (* Confirm vessel valves sealed and rake parked *)
            bCmd_FoundationWater_FillValve_Open := FALSE;
            bCmd_Vorlauf_DivertValve_Open       := FALSE;
            bCmd_Kettle_InfeedValve_Open        := FALSE;
            bCmd_WeakWort_DrainValve_Open       := FALSE;
            bCmd_SpentGrain_HydraulicGate_Close := TRUE;
            bCmd_SpentGrain_HydraulicGate_Open  := FALSE;
            bCmd_Rake_DriveEnable               := FALSE;
            rCmd_MashInfeedPump_Speed_pct       := 0.0;
            rCmd_WortRunoffPump_Speed_pct       := 0.0;
            rCmd_WortRunoff_ThrottleValve_pct   := 0.0;
            rCmd_Rake_ServoHeight_mm            := 450.0; (* Parked high clearance *)
            rCmd_Rake_RotationalSpeed_rpm       := 0.0;
            (* Operator Recipe Start Transition *)
            IF bStartBrewCycle AND bSystemReady AND bMasterEnable THEN
                rPackML_FoundationWater_hl := 0.0;
                rTotalWortCollected_hl     := 0.0;
                rTotalSpargeVolume_hl      := 0.0;
                iCurrentPackML_State       := 2; (* Advance to Foundation Water Fill *)
            ELSIF bCIP_SIP_ModeRequest AND bSystemReady THEN
                iCurrentPackML_State       := 15; (* Advance to CIP Cycle *)
            END_IF;

        2: (* STATE_02_FALSE_BOTTOM_FOUNDATION_WATER_FILL *)
            sPackML_StateName := 'FOUNDATION_WATER_FILL';
            bSystemReady   := FALSE;
            bSystemRunning := TRUE;
            (* Open underlet hot foundation water valve to submerge false bottom and purge air *)
            bCmd_FoundationWater_FillValve_Open := TRUE;
            rCmd_SpargeWater_ControlValve_pct   := 65.0;
            rCmd_MashInfeedPump_Speed_pct       := 0.0;
            rCmd_WortRunoffPump_Speed_pct       := 0.0;
            rCmd_Rake_ServoHeight_mm            := 100.0; (* Pre-position rake knives *)
            rCmd_Rake_RotationalSpeed_rpm       := 0.0;
            (* Integrate foundation water volume: Target ~15.0 hl *)
            rPackML_FoundationWater_hl := rPackML_FoundationWater_hl + ((rFT_SpargeWater_hlh / 3600.0) * (rDeltaTime_sec * 1000.0));
            rPackML_PhaseProgress_pct := (rPackML_FoundationWater_hl / 15.0) * 100.0;
            IF (rPackML_FoundationWater_hl >= 15.0) OR (udiPackML_StateTimer_ms >= 180000) THEN
                bCmd_FoundationWater_FillValve_Open := FALSE;
                rPackML_MashTransferred_hl := 0.0;
                iCurrentPackML_State := 3; (* Advance to Mash Infeed Transfer *)
            END_IF;

        3: (* STATE_03_MASH_INFEED_PUMP_TRANSFER *)
            sPackML_StateName := 'MASH_INFEED_TRANSFER';
            bSystemRunning := TRUE;
            (* Gentle low-shear pumping: Soft start to 65% with torque limiting *)
            rCmd_MashInfeedPump_Speed_pct      := 65.0;
            rCmd_MashInfeedPump_TorqueLimit_Nm := rMashPump_MaxTorque_Nm;
            rCmd_WortRunoffPump_Speed_pct      := 0.0;
            rCmd_Rake_ServoHeight_mm           := 250.0; (* Lift above rising mash *)
            rCmd_Rake_RotationalSpeed_rpm      := 0.20;  (* Ultra-slow distribution *)
            bCmd_Rake_DriveEnable              := TRUE;
            (* Integrate mash volume delivered: Target 500.0 hl *)
            rPackML_MashTransferred_hl := rPackML_MashTransferred_hl + ((rVoted_MashTransferFlow_hlh / 3600.0) * (rDeltaTime_sec * 1000.0));
            rPackML_PhaseProgress_pct  := (rPackML_MashTransferred_hl / rTargetBatchVolume_hl) * 100.0;
            IF (rPackML_MashTransferred_hl >= rTargetBatchVolume_hl) OR (rLT_LauterTunLevel_mm >= 1650.0) THEN
                rCmd_MashInfeedPump_Speed_pct := 0.0;
                bCmd_Rake_DriveEnable         := FALSE;
                udiPackML_SettlingElapsed_ms  := 0;
                iCurrentPackML_State          := 4; (* Advance to Bed Settling Dwell *)
            END_IF;

        4: (* STATE_04_GRAIN_BED_SETTLING_DWELL *)
            sPackML_StateName := 'GRAIN_BED_SETTLING_DWELL';
            bSystemRunning := TRUE;
            (* Quiescent dwell: Pumps OFF, Rake parked at 400 mm, natural stratification *)
            rCmd_MashInfeedPump_Speed_pct := 0.0;
            rCmd_WortRunoffPump_Speed_pct := 0.0;
            rCmd_WortRunoff_ThrottleValve_pct := 0.0;
            rCmd_Rake_ServoHeight_mm      := 400.0;
            rCmd_Rake_RotationalSpeed_rpm := 0.0;
            bCmd_Rake_DriveEnable         := FALSE;
            (* Dwell time 10 minutes (600,000 ms) *)
            udiPackML_SettlingElapsed_ms := udiPackML_StateTimer_ms;
            rPackML_PhaseProgress_pct    := (UDINT_TO_REAL(udiPackML_SettlingElapsed_ms) / 600000.0) * 100.0;
            IF udiPackML_SettlingElapsed_ms >= 600000 THEN
                rPackML_VorlaufVolume_hl := 0.0;
                iCurrentPackML_State     := 5; (* Advance to Vorlauf Recirculation *)
            END_IF;

        5: (* STATE_05_VORLAUF_TURBIDITY_CLARIFICATION_RECIRC *)
            sPackML_StateName := 'VORLAUF_RECIRCULATION';
            bSystemRunning := TRUE;
            (* 3-Way Divert Valve TO VORLAUF, Kettle valve CLOSED *)
            bCmd_Vorlauf_DivertValve_Open := TRUE;
            bCmd_Kettle_InfeedValve_Open  := FALSE;
            rCmd_WortRunoffPump_Speed_pct := 35.0; (* Gentle suction flow *)
            rCmd_WortRunoff_ThrottleValve_pct := 40.0;
            (* Rake maintained stationary or slow skim *)
            rCmd_Rake_ServoHeight_mm      := 350.0;
            rCmd_Rake_RotationalSpeed_rpm := 0.30;
            bCmd_Rake_DriveEnable         := TRUE;
            rPackML_VorlaufVolume_hl      := rPackML_VorlaufVolume_hl + ((rFT_WortRunoff_hlh / 3600.0) * (rDeltaTime_sec * 1000.0));
            rPackML_PhaseProgress_pct     := ((25.0 - rVoted_WortTurbidity_EBC) / (25.0 - rTargetTurbidity_EBC)) * 100.0;
            IF rPackML_PhaseProgress_pct < 0.0 THEN rPackML_PhaseProgress_pct := 0.0; ELSIF rPackML_PhaseProgress_pct > 100.0 THEN rPackML_PhaseProgress_pct := 100.0; END_IF;
            (* Clarity check: Turbidity < Target (10 EBC) and minimum 20 hl recirculated *)
            IF (rVoted_WortTurbidity_EBC <= rTargetTurbidity_EBC) AND (rPackML_VorlaufVolume_hl >= 20.0) AND bKettle_Ready_Receive THEN
                bCmd_Vorlauf_DivertValve_Open := FALSE;
                bCmd_Kettle_InfeedValve_Open  := TRUE;
                iCurrentPackML_State          := 6; (* Advance to First Wort Runoff *)
            END_IF;

        6: (* STATE_06_FIRST_WORT_RUNOFF_TO_KETTLE *)
            sPackML_StateName := 'FIRST_WORT_RUNOFF';
            bSystemRunning := TRUE;
            bCmd_Kettle_InfeedValve_Open  := TRUE;
            bCmd_Vorlauf_DivertValve_Open := FALSE;
            rCmd_WortRunoffPump_Speed_pct := 65.0;
            (* MPC is actively driving rake knife height, speed, and valve position *)
            rTotalWortCollected_hl := rTotalWortCollected_hl + ((rFT_WortRunoff_hlh / 3600.0) * (rDeltaTime_sec * 1000.0));
            rPackML_PhaseProgress_pct := (rTotalWortCollected_hl / 220.0) * 100.0; (* Nominal 220 hl first wort *)
            (* If bed differential pressure rises > 32 mbar, trigger cutting pass *)
            IF rVoted_Bed_DiffPress_mbar > 32.0 THEN
                iPackML_CuttingPassNumber := 1;
                iCurrentPackML_State      := 7; (* Divert to Rake Cutting Pass *)
            ELSIF (rTotalWortCollected_hl >= 220.0) OR (rLT_LauterTunLevel_mm <= 350.0) THEN
                (* First wort drained down to top of grain bed; start Sparging *)
                iCurrentPackML_State      := 8; (* Advance to Sparging Spray *)
            END_IF;

        7: (* STATE_07_BED_COMPACTION_RAKE_CUTTING_PASS *)
            sPackML_StateName := 'RAKE_CUTTING_PASS';
            bSystemRunning := TRUE;
            (* Temporarily throttle runoff to prevent further bed suction compaction *)
            rCmd_WortRunoff_ThrottleValve_pct := 25.0;
            rCmd_WortRunoffPump_Speed_pct     := 30.0;
            (* Deep knife cutting pass: lower knives into bed, rotate at 2.2 rpm *)
            rCmd_Rake_ServoHeight_mm          := 45.0 + (INT_TO_REAL(iPackML_CuttingPassNumber) * 30.0);
            rCmd_Rake_RotationalSpeed_rpm     := 2.20;
            bCmd_Rake_DriveEnable             := TRUE;
            bCmd_Rake_DirectionReverse        := FALSE;
            rPackML_PhaseProgress_pct         := (UDINT_TO_REAL(udiPackML_StateTimer_ms) / 120000.0) * 100.0;
            (* After 2 minutes or once dP drops below 22 mbar, resume *)
            IF (rVoted_Bed_DiffPress_mbar <= 22.0) OR (udiPackML_StateTimer_ms >= 120000) THEN
                IF rTotalWortCollected_hl < 220.0 THEN
                    iCurrentPackML_State := 6; (* Return to First Wort Runoff *)
                ELSE
                    iCurrentPackML_State := 9; (* Return to Second Wort Sweet Runoff *)
                END_IF;
            END_IF;

        8: (* STATE_08_SPARGING_WATER_SPRAY_DISTRIBUTION *)
            sPackML_StateName := 'SPARGING_SPRAY_DISTRIB';
            bSystemRunning := TRUE;
            (* Maintain sparge water temperature strictly at 78.0C +/- 0.2C *)
            IF rVoted_SpargeWaterTemp_degC < (rSpargeWaterTemp_SP_degC - rSpargeWaterTemp_Deadband_degC) THEN
                rCmd_SpargeWater_SteamValve_pct := 55.0;
            ELSIF rVoted_SpargeWaterTemp_degC > (rSpargeWaterTemp_SP_degC + rSpargeWaterTemp_Deadband_degC) THEN
                rCmd_SpargeWater_SteamValve_pct := 0.0;
            END_IF;
            (* Spray sparge water proportional to runoff to maintain 30-50 mm supernatant head *)
            rCmd_SpargeWater_ControlValve_pct := 50.0 + ((rTargetRunoffFlow_hlh - rFT_WortRunoff_hlh) * 0.25);
            rTotalSpargeVolume_hl := rTotalSpargeVolume_hl + ((rFT_SpargeWater_hlh / 3600.0) * (rDeltaTime_sec * 1000.0));
            rPackML_PhaseProgress_pct := (rTotalSpargeVolume_hl / 320.0) * 100.0;
            (* Once sparge liquid head is established, advance to Second Wort Runoff *)
            IF (udiPackML_StateTimer_ms >= 30000) OR (rLT_LauterTunLevel_mm >= 450.0) THEN
                iCurrentPackML_State := 9; (* Advance to Second Wort Sweet Runoff *)
            END_IF;

        9: (* STATE_09_SECOND_WORT_SWEET_RUNOFF *)
            sPackML_StateName := 'SECOND_WORT_RUNOFF';
            bSystemRunning := TRUE;
            bCmd_Kettle_InfeedValve_Open := TRUE;
            rTotalWortCollected_hl := rTotalWortCollected_hl + ((rFT_WortRunoff_hlh / 3600.0) * (rDeltaTime_sec * 1000.0));
            rTotalSpargeVolume_hl  := rTotalSpargeVolume_hl  + ((rFT_SpargeWater_hlh / 3600.0) * (rDeltaTime_sec * 1000.0));
            rPackML_PhaseProgress_pct := (rTotalWortCollected_hl / rTargetBatchVolume_hl) * 100.0;
            (* Check for bed compaction during second wort *)
            IF rVoted_Bed_DiffPress_mbar > 35.0 THEN
                iPackML_CuttingPassNumber := 2;
                iCurrentPackML_State := 7; (* Cutting pass *)
            (* Check extract gravity cutoff trigger (2.0 Plato) or full batch 500 hl *)
            ELSIF (rCurrent_Extract_Plato <= rExtractCutoff_Plato) OR (rTotalWortCollected_hl >= rTargetBatchVolume_hl) THEN
                iCurrentPackML_State := 10; (* Advance to Plato Cutoff Trigger *)
            END_IF;

        10: (* STATE_10_GRAVITY_PLATO_CUTOFF_TRIGGER *)
            sPackML_StateName := 'PLATO_CUTOFF_TRIGGER';
            bSystemRunning := TRUE;
            (* Divert sweet water away from kettle to weak wort tank or drain *)
            bCmd_Kettle_InfeedValve_Open  := FALSE;
            bCmd_WeakWort_DrainValve_Open := TRUE;
            rCmd_SpargeWater_ControlValve_pct := 0.0;
            rCmd_SpargeWater_SteamValve_pct   := 0.0;
            rPackML_PhaseProgress_pct := 100.0;
            IF udiPackML_StateTimer_ms >= 15000 THEN
                iCurrentPackML_State := 11; (* Advance to Bed Dewatering *)
            END_IF;

        11: (* STATE_11_GRAIN_BED_DEWATERING_DRY_DRAW *)
            sPackML_StateName := 'BED_DEWATERING_DRY_DRAW';
            bSystemRunning := TRUE;
            (* Low pump speed to suck dry interstitial water from spent grain bed *)
            rCmd_WortRunoffPump_Speed_pct := 40.0;
            rCmd_WortRunoff_ThrottleValve_pct := 100.0;
            rCmd_Rake_ServoHeight_mm := 150.0;
            rCmd_Rake_RotationalSpeed_rpm := 0.50;
            rPackML_PhaseProgress_pct := (UDINT_TO_REAL(udiPackML_StateTimer_ms) / 180000.0) * 100.0;
            (* Dewatering completes after 3 minutes or when pump cavitates / suction drops *)
            IF (udiPackML_StateTimer_ms >= 180000) OR (rFT_WortRunoff_hlh <= 5.0) THEN
                rCmd_WortRunoffPump_Speed_pct     := 0.0;
                rCmd_WortRunoff_ThrottleValve_pct := 0.0;
                bCmd_WeakWort_DrainValve_Open     := FALSE;
                iCurrentPackML_State := 12; (* Advance to Grain Sluicing Door Open *)
            END_IF;

        12: (* STATE_12_SPENT_GRAIN_SLUICING_DOOR_OPEN *)
            sPackML_StateName := 'GRAIN_SLUICE_DOOR_OPEN';
            bSystemRunning := TRUE;
            (* Depressurize hydraulic cylinder locks and actuate door slide *)
            bCmd_SpentGrain_HydraulicGate_Close := FALSE;
            bCmd_SpentGrain_HydraulicGate_Open  := TRUE;
            rCmd_Rake_RotationalSpeed_rpm       := 0.0;
            rCmd_Rake_ServoHeight_mm            := 20.0; (* Prepare scraper blade *)
            rPackML_PhaseProgress_pct           := (UDINT_TO_REAL(udiPackML_StateTimer_ms) / 20000.0) * 100.0;
            (* Confirm door fully open via permissives and limit switches *)
            IF (NOT bSpentGrain_DoorClosed_LS1) AND (NOT bSpentGrain_DoorClosed_LS2) AND bSpentGrainSilo_Permissive THEN
                rPackML_SpentGrainEjected_pct := 0.0;
                iCurrentPackML_State := 13; (* Advance to Scraper Blade Ejection *)
            ELSIF udiPackML_StateTimer_ms >= 45000 THEN
                (* Door failure timeout *)
                iCurrentPackML_State := 16; (* Emergency trip *)
            END_IF;

        13: (* STATE_13_SCRAPER_BLADE_EJECTION_CYCLE *)
            sPackML_StateName := 'SCRAPER_BLADE_EJECTION';
            bSystemRunning := TRUE;
            (* Lower scraper shoes onto false bottom floor, reverse rake direction *)
            bCmd_SpentGrain_Scraper_Deploy := TRUE;
            bCmd_Rake_DriveEnable          := TRUE;
            bCmd_Rake_DirectionReverse     := TRUE;  (* Reverse pushes wet grain outward to chute *)
            rCmd_Rake_ServoHeight_mm       := 15.0;  (* 15 mm floor clearance *)
            rCmd_Rake_RotationalSpeed_rpm  := 2.80;  (* High-torque discharge scraper speed *)
            (* Integrate spent grain discharge: Target ~12 tons in 12 minutes (720,000 ms) *)
            rPackML_SpentGrainEjected_pct  := (UDINT_TO_REAL(udiPackML_StateTimer_ms) / 720000.0) * 100.0;
            rPackML_PhaseProgress_pct      := rPackML_SpentGrainEjected_pct;
            IF (udiPackML_StateTimer_ms >= 720000) OR (rPackML_SpentGrainEjected_pct >= 100.0) THEN
                bCmd_SpentGrain_Scraper_Deploy      := FALSE;
                bCmd_Rake_DriveEnable               := FALSE;
                bCmd_Rake_DirectionReverse          := FALSE;
                bCmd_SpentGrain_HydraulicGate_Open  := FALSE;
                bCmd_SpentGrain_HydraulicGate_Close := TRUE;
                iCurrentPackML_State := 14; (* Advance to Underlet Screen Clean *)
            END_IF;

        14: (* STATE_14_UNDERLET_WATER_JET_FALSE_BOTTOM_CLEAN *)
            sPackML_StateName := 'UNDERLET_WATER_JET_CLEAN';
            bSystemRunning := TRUE;
            (* Start high-pressure backwash pump to dislodge trapped particles from wedge wire slots *)
            bCmd_Underlet_BackwashPump_Start  := TRUE;
            bCmd_Underlet_WaterJetValves_Open := TRUE;
            rCmd_Rake_ServoHeight_mm          := 150.0;
            rCmd_Rake_RotationalSpeed_rpm      := 1.50; (* Moderate wash agitation *)
            bCmd_Rake_DriveEnable             := TRUE;
            rPackML_PhaseProgress_pct         := (UDINT_TO_REAL(udiPackML_StateTimer_ms) / 180000.0) * 100.0;
            (* Backwash lasts 3 minutes *)
            IF udiPackML_StateTimer_ms >= 180000 THEN
                bCmd_Underlet_BackwashPump_Start  := FALSE;
                bCmd_Underlet_WaterJetValves_Open := FALSE;
                bCmd_Rake_DriveEnable             := FALSE;
                iCurrentPackML_State := 1; (* Return to Stopped / Ready *)
            END_IF;

        15: (* STATE_15_CIP_CAUSTIC_WASH_SANITIZATION *)
            sPackML_StateName := 'CIP_CAUSTIC_SANITIZATION';
            bSystemRunning := TRUE;
            bCmd_CIP_SupplyValve_Open   := TRUE;
            bCmd_CIP_ScavengePump_Start := TRUE;
            rCmd_Rake_ServoHeight_mm    := 200.0;
            rCmd_Rake_RotationalSpeed_rpm := 0.80;
            bCmd_Rake_DriveEnable       := TRUE;
            (* 5-Step CIP Phase Management *)
            udiPackML_CIP_Timer_ms := udiPackML_CIP_Timer_ms + 1;
            IF udiPackML_CIP_Timer_ms < 180000 THEN
                iPackML_CIP_StepIndex := 1; (* Step 1: Warm Water Pre-Rinse *)
            ELSIF udiPackML_CIP_Timer_ms < 720000 THEN
                iPackML_CIP_StepIndex := 2; (* Step 2: Hot Caustic Wash 80C 2.5% NaOH *)
            ELSIF udiPackML_CIP_Timer_ms < 900000 THEN
                iPackML_CIP_StepIndex := 3; (* Step 3: Intermediate Water Rinse *)
            ELSIF udiPackML_CIP_Timer_ms < 1260000 THEN
                iPackML_CIP_StepIndex := 4; (* Step 4: Acid Wash (Peracetic / Phosphoric) *)
            ELSIF udiPackML_CIP_Timer_ms < 1440000 THEN
                iPackML_CIP_StepIndex := 5; (* Step 5: Final Deaerated Sanitizing Rinse *)
            ELSE
                bCmd_CIP_SupplyValve_Open   := FALSE;
                bCmd_CIP_ScavengePump_Start := FALSE;
                bCmd_Rake_DriveEnable       := FALSE;
                udiPackML_CIP_Timer_ms      := 0;
                iPackML_CIP_StepIndex       := 0;
                iCurrentPackML_State        := 1; (* Return to Stopped / Ready *)
            END_IF;
            rPackML_PhaseProgress_pct := (UDINT_TO_REAL(udiPackML_CIP_Timer_ms) / 1440000.0) * 100.0;

        16: (* STATE_16_BED_COLLAPSE_EMERGENCY_TRIP *)
            sPackML_StateName := 'BED_COLLAPSE_EMERGENCY_TRIP';
            bSystemReady   := FALSE;
            bSystemRunning := FALSE;
            bSystemFaulted := TRUE;
            rPackML_PhaseProgress_pct := 0.0;
            (* Immediate Fail-Safe Lockout *)
            rCmd_MashInfeedPump_Speed_pct       := 0.0;
            rCmd_WortRunoffPump_Speed_pct       := 0.0;
            rCmd_WortRunoff_ThrottleValve_pct   := 0.0; (* Hard close *)
            bCmd_Kettle_InfeedValve_Open        := FALSE;
            bCmd_Vorlauf_DivertValve_Open       := FALSE;
            rCmd_SpargeWater_ControlValve_pct   := 0.0;
            rCmd_SpargeWater_SteamValve_pct     := 0.0;
            bCmd_Rake_DriveEnable               := FALSE;
            rCmd_Rake_RotationalSpeed_rpm       := 0.0;
            rCmd_Rake_ServoHeight_mm            := 450.0; (* Retract to ceiling *)
            bCmd_SpentGrain_HydraulicGate_Open  := FALSE;
            bCmd_SpentGrain_HydraulicGate_Close := TRUE;
            (* Operator Reset Sequence *)
            IF bResetSystem AND bEmergencyStopCircuit_OK AND (NOT bSafetyLoopTripped) THEN
                bSystemFaulted       := FALSE;
                iCurrentPackML_State := 1; (* Return to Stopped / Ready *)
            END_IF;

    ELSE
        (* Default Fallback *)
        iCurrentPackML_State := 0;
    END_CASE;


(* ================================================================================================= *)
(* PHASE 5: ANSI/ISA-18.2 MULTI-TIER PROCESS ALARMS WITH DEADBAND HYSTERESIS & FIRST-OUT            *)
(* ================================================================================================= *)
(* Evaluates 16 independent process conditions with configurable deadbands and debounce timers:      *)
(*  1. Bed Differential Pressure High-High Trip (dP > 45.0 mbar)                                    *)
(*  2. Bed Differential Pressure High Warning (dP > 35.0 mbar)                                      *)
(*  3. Clarified Wort Turbidity High-High Divert (Turb > 50.0 EBC)                                  *)
(*  4. Clarified Wort Turbidity High Warning (Turb > 25.0 EBC)                                      *)
(*  5. Sparging Water Temperature High-High Tannin Trip (T > 80.5 deg C)                            *)
(*  6. Sparging Water Temperature Low-Low Viscosity Alarm (T < 74.0 deg C)                          *)
(*  7. Lauter Rake Machine Drive Torque High-High Anti-Torque Trip (Torque > 450.0 Nm)              *)
(*  8. Lauter Rake Machine Drive Torque High Warning (Torque > 380.0 Nm)                             *)
(*  9. Mash Infeed Transfer Pump High-High Cavitation Trip (Torque > 125.0 Nm)                      *)
(* 10. Clarified Wort Runoff Pump Low-Low Dry-Run Flow (Flow < 15.0 hl/h)                           *)
(* 11. Spent Grain Bottom Sluicing Door Seal Pressure Loss / Leak                                   *)
(* 12. False Bottom Wedge Wire Screen Severe Blindage (Permeability < 0.25 Darcy)                    *)
(* 13. Wort Boil Kettle Overfill Permissive Lost Risk                                               *)
(* 14. Spent Grain Downstream Storage Silo High Level (Level > 95.0 %)                              *)
(* 15. Multi-Channel TMR Sensor Triad Discrepancy Fault                                              *)
(* 16. ISO 13849-1 Category 4 PL e Safety Loop Trip                                                 *)
(* ================================================================================================= *)

    (* ----------------------------------------------------------------------------------------- *)
    (* ALARM TAG: Bed_DP_HH â€” Grain Bed Differential Pressure High-High Emergency Trip *)
    (* ----------------------------------------------------------------------------------------- *)
    IF rVoted_Bed_DiffPress_mbar >= rAlmSP_Bed_DiffPress_HH_mbar THEN
        IF udiAlmDebounce_Bed_DP_HH_ms < 60000 THEN
            udiAlmDebounce_Bed_DP_HH_ms := udiAlmDebounce_Bed_DP_HH_ms + 1;
        END_IF;
    ELSIF rVoted_Bed_DiffPress_mbar < (rAlmSP_Bed_DiffPress_HH_mbar - rAlmDB_Bed_DiffPress_mbar) THEN
        IF udiAlmDebounce_Bed_DP_HH_ms > 0 THEN
            udiAlmDebounce_Bed_DP_HH_ms := udiAlmDebounce_Bed_DP_HH_ms - 1;
        END_IF;
    END_IF;

    IF udiAlmDebounce_Bed_DP_HH_ms >= 500 THEN
        bAlmActive_Bed_DP_HH := TRUE;
        bAlmLatched_Bed_DP_HH := TRUE;
        IF dwFirstOutCaptureID = 16#00000000 THEN
            dwFirstOutCaptureID := 16#00010001; (* First-out timestamped ID *)
        END_IF;
        (* Critical trip action *)
        IF iCurrentPackML_State <> 16 AND iCurrentPackML_State <> 0 THEN
            iCurrentPackML_State := 16; (* Transition to Emergency Trip *)
        END_IF;
    ELSIF rVoted_Bed_DiffPress_mbar < (rAlmSP_Bed_DiffPress_HH_mbar - rAlmDB_Bed_DiffPress_mbar) THEN
        bAlmActive_Bed_DP_HH := FALSE;
    END_IF;

    (* Operator Alarm Acknowledgment & Reset Logic *)
    IF bAckAlarms AND (NOT bAlmActive_Bed_DP_HH) THEN
        bAlmLatched_Bed_DP_HH := FALSE;
        IF dwFirstOutCaptureID = 16#00010001 THEN
            dwFirstOutCaptureID := 16#00000000;
        END_IF;
    END_IF;

    (* ----------------------------------------------------------------------------------------- *)
    (* ALARM TAG: Bed_DP_H â€” Grain Bed Differential Pressure High Warning *)
    (* ----------------------------------------------------------------------------------------- *)
    IF rVoted_Bed_DiffPress_mbar >= rAlmSP_Bed_DiffPress_H_mbar THEN
        IF udiAlmDebounce_Bed_DP_H_ms < 60000 THEN
            udiAlmDebounce_Bed_DP_H_ms := udiAlmDebounce_Bed_DP_H_ms + 1;
        END_IF;
    ELSIF rVoted_Bed_DiffPress_mbar < (rAlmSP_Bed_DiffPress_H_mbar - rAlmDB_Bed_DiffPress_mbar) THEN
        IF udiAlmDebounce_Bed_DP_H_ms > 0 THEN
            udiAlmDebounce_Bed_DP_H_ms := udiAlmDebounce_Bed_DP_H_ms - 1;
        END_IF;
    END_IF;

    IF udiAlmDebounce_Bed_DP_H_ms >= 1500 THEN
        bAlmActive_Bed_DP_H := TRUE;
        bAlmLatched_Bed_DP_H := TRUE;
        IF dwFirstOutCaptureID = 16#00000000 THEN
            dwFirstOutCaptureID := 16#00020002; (* First-out timestamped ID *)
        END_IF;
    ELSIF rVoted_Bed_DiffPress_mbar < (rAlmSP_Bed_DiffPress_H_mbar - rAlmDB_Bed_DiffPress_mbar) THEN
        bAlmActive_Bed_DP_H := FALSE;
    END_IF;

    (* Operator Alarm Acknowledgment & Reset Logic *)
    IF bAckAlarms AND (NOT bAlmActive_Bed_DP_H) THEN
        bAlmLatched_Bed_DP_H := FALSE;
        IF dwFirstOutCaptureID = 16#00020002 THEN
            dwFirstOutCaptureID := 16#00000000;
        END_IF;
    END_IF;

    (* ----------------------------------------------------------------------------------------- *)
    (* ALARM TAG: Turb_HH â€” Wort Optical Turbidity High-High Divert *)
    (* ----------------------------------------------------------------------------------------- *)
    IF rVoted_WortTurbidity_EBC >= rAlmSP_Turbidity_HH_EBC THEN
        IF udiAlmDebounce_Turb_HH_ms < 60000 THEN
            udiAlmDebounce_Turb_HH_ms := udiAlmDebounce_Turb_HH_ms + 1;
        END_IF;
    ELSIF rVoted_WortTurbidity_EBC < (rAlmSP_Turbidity_HH_EBC - rAlmDB_Turbidity_EBC) THEN
        IF udiAlmDebounce_Turb_HH_ms > 0 THEN
            udiAlmDebounce_Turb_HH_ms := udiAlmDebounce_Turb_HH_ms - 1;
        END_IF;
    END_IF;

    IF udiAlmDebounce_Turb_HH_ms >= 1000 THEN
        bAlmActive_Turb_HH := TRUE;
        bAlmLatched_Turb_HH := TRUE;
        IF dwFirstOutCaptureID = 16#00000000 THEN
            dwFirstOutCaptureID := 16#00010003; (* First-out timestamped ID *)
        END_IF;
    ELSIF rVoted_WortTurbidity_EBC < (rAlmSP_Turbidity_HH_EBC - rAlmDB_Turbidity_EBC) THEN
        bAlmActive_Turb_HH := FALSE;
    END_IF;

    (* Operator Alarm Acknowledgment & Reset Logic *)
    IF bAckAlarms AND (NOT bAlmActive_Turb_HH) THEN
        bAlmLatched_Turb_HH := FALSE;
        IF dwFirstOutCaptureID = 16#00010003 THEN
            dwFirstOutCaptureID := 16#00000000;
        END_IF;
    END_IF;

    (* ----------------------------------------------------------------------------------------- *)
    (* ALARM TAG: Turb_H â€” Wort Optical Turbidity High Warning *)
    (* ----------------------------------------------------------------------------------------- *)
    IF rVoted_WortTurbidity_EBC >= rAlmSP_Turbidity_H_EBC THEN
        IF udiAlmDebounce_Turb_H_ms < 60000 THEN
            udiAlmDebounce_Turb_H_ms := udiAlmDebounce_Turb_H_ms + 1;
        END_IF;
    ELSIF rVoted_WortTurbidity_EBC < (rAlmSP_Turbidity_H_EBC - rAlmDB_Turbidity_EBC) THEN
        IF udiAlmDebounce_Turb_H_ms > 0 THEN
            udiAlmDebounce_Turb_H_ms := udiAlmDebounce_Turb_H_ms - 1;
        END_IF;
    END_IF;

    IF udiAlmDebounce_Turb_H_ms >= 2000 THEN
        bAlmActive_Turb_H := TRUE;
        bAlmLatched_Turb_H := TRUE;
        IF dwFirstOutCaptureID = 16#00000000 THEN
            dwFirstOutCaptureID := 16#00020004; (* First-out timestamped ID *)
        END_IF;
    ELSIF rVoted_WortTurbidity_EBC < (rAlmSP_Turbidity_H_EBC - rAlmDB_Turbidity_EBC) THEN
        bAlmActive_Turb_H := FALSE;
    END_IF;

    (* Operator Alarm Acknowledgment & Reset Logic *)
    IF bAckAlarms AND (NOT bAlmActive_Turb_H) THEN
        bAlmLatched_Turb_H := FALSE;
        IF dwFirstOutCaptureID = 16#00020004 THEN
            dwFirstOutCaptureID := 16#00000000;
        END_IF;
    END_IF;

    (* ----------------------------------------------------------------------------------------- *)
    (* ALARM TAG: Temp_HH â€” Sparging Water Temperature High-High Tannin Risk Trip *)
    (* ----------------------------------------------------------------------------------------- *)
    IF rVoted_SpargeWaterTemp_degC >= rAlmSP_SpargeTemp_HH_degC THEN
        IF udiAlmDebounce_Temp_HH_ms < 60000 THEN
            udiAlmDebounce_Temp_HH_ms := udiAlmDebounce_Temp_HH_ms + 1;
        END_IF;
    ELSIF rVoted_SpargeWaterTemp_degC < (rAlmSP_SpargeTemp_HH_degC - rAlmDB_SpargeTemp_degC) THEN
        IF udiAlmDebounce_Temp_HH_ms > 0 THEN
            udiAlmDebounce_Temp_HH_ms := udiAlmDebounce_Temp_HH_ms - 1;
        END_IF;
    END_IF;

    IF udiAlmDebounce_Temp_HH_ms >= 500 THEN
        bAlmActive_Temp_HH := TRUE;
        bAlmLatched_Temp_HH := TRUE;
        IF dwFirstOutCaptureID = 16#00000000 THEN
            dwFirstOutCaptureID := 16#00010005; (* First-out timestamped ID *)
        END_IF;
    ELSIF rVoted_SpargeWaterTemp_degC < (rAlmSP_SpargeTemp_HH_degC - rAlmDB_SpargeTemp_degC) THEN
        bAlmActive_Temp_HH := FALSE;
    END_IF;

    (* Operator Alarm Acknowledgment & Reset Logic *)
    IF bAckAlarms AND (NOT bAlmActive_Temp_HH) THEN
        bAlmLatched_Temp_HH := FALSE;
        IF dwFirstOutCaptureID = 16#00010005 THEN
            dwFirstOutCaptureID := 16#00000000;
        END_IF;
    END_IF;

    (* ----------------------------------------------------------------------------------------- *)
    (* ALARM TAG: Temp_LL â€” Sparging Water Temperature Low-Low Viscosity Alarm *)
    (* ----------------------------------------------------------------------------------------- *)
    IF rVoted_SpargeWaterTemp_degC <= rAlmSP_SpargeTemp_LL_degC THEN
        IF udiAlmDebounce_Temp_LL_ms < 60000 THEN
            udiAlmDebounce_Temp_LL_ms := udiAlmDebounce_Temp_LL_ms + 1;
        END_IF;
    ELSIF rVoted_SpargeWaterTemp_degC > (rAlmSP_SpargeTemp_LL_degC + rAlmDB_SpargeTemp_degC) THEN
        IF udiAlmDebounce_Temp_LL_ms > 0 THEN
            udiAlmDebounce_Temp_LL_ms := udiAlmDebounce_Temp_LL_ms - 1;
        END_IF;
    END_IF;

    IF udiAlmDebounce_Temp_LL_ms >= 2000 THEN
        bAlmActive_Temp_LL := TRUE;
        bAlmLatched_Temp_LL := TRUE;
        IF dwFirstOutCaptureID = 16#00000000 THEN
            dwFirstOutCaptureID := 16#00030006; (* First-out timestamped ID *)
        END_IF;
    ELSIF rVoted_SpargeWaterTemp_degC > (rAlmSP_SpargeTemp_LL_degC + rAlmDB_SpargeTemp_degC) THEN
        bAlmActive_Temp_LL := FALSE;
    END_IF;

    (* Operator Alarm Acknowledgment & Reset Logic *)
    IF bAckAlarms AND (NOT bAlmActive_Temp_LL) THEN
        bAlmLatched_Temp_LL := FALSE;
        IF dwFirstOutCaptureID = 16#00030006 THEN
            dwFirstOutCaptureID := 16#00000000;
        END_IF;
    END_IF;

    (* ----------------------------------------------------------------------------------------- *)
    (* ALARM TAG: RakeTorq_HH â€” Lauter Rake Planetary Drive Torque High-High Anti-Torque Trip *)
    (* ----------------------------------------------------------------------------------------- *)
    IF rMT_RakeDriveTorque_Nm >= rAlmSP_RakeTorque_HH_Nm THEN
        IF udiAlmDebounce_RakeTorq_HH_ms < 60000 THEN
            udiAlmDebounce_RakeTorq_HH_ms := udiAlmDebounce_RakeTorq_HH_ms + 1;
        END_IF;
    ELSIF rMT_RakeDriveTorque_Nm < (rAlmSP_RakeTorque_HH_Nm - rAlmDB_RakeTorque_Nm) THEN
        IF udiAlmDebounce_RakeTorq_HH_ms > 0 THEN
            udiAlmDebounce_RakeTorq_HH_ms := udiAlmDebounce_RakeTorq_HH_ms - 1;
        END_IF;
    END_IF;

    IF udiAlmDebounce_RakeTorq_HH_ms >= 200 THEN
        bAlmActive_RakeTorq_HH := TRUE;
        bAlmLatched_RakeTorq_HH := TRUE;
        IF dwFirstOutCaptureID = 16#00000000 THEN
            dwFirstOutCaptureID := 16#00010007; (* First-out timestamped ID *)
        END_IF;
        (* Critical trip action *)
        IF iCurrentPackML_State <> 16 AND iCurrentPackML_State <> 0 THEN
            iCurrentPackML_State := 16; (* Transition to Emergency Trip *)
        END_IF;
    ELSIF rMT_RakeDriveTorque_Nm < (rAlmSP_RakeTorque_HH_Nm - rAlmDB_RakeTorque_Nm) THEN
        bAlmActive_RakeTorq_HH := FALSE;
    END_IF;

    (* Operator Alarm Acknowledgment & Reset Logic *)
    IF bAckAlarms AND (NOT bAlmActive_RakeTorq_HH) THEN
        bAlmLatched_RakeTorq_HH := FALSE;
        IF dwFirstOutCaptureID = 16#00010007 THEN
            dwFirstOutCaptureID := 16#00000000;
        END_IF;
    END_IF;

    (* ----------------------------------------------------------------------------------------- *)
    (* ALARM TAG: RakeTorq_H â€” Lauter Rake Planetary Drive Torque High Warning *)
    (* ----------------------------------------------------------------------------------------- *)
    IF rMT_RakeDriveTorque_Nm >= rAlmSP_RakeTorque_H_Nm THEN
        IF udiAlmDebounce_RakeTorq_H_ms < 60000 THEN
            udiAlmDebounce_RakeTorq_H_ms := udiAlmDebounce_RakeTorq_H_ms + 1;
        END_IF;
    ELSIF rMT_RakeDriveTorque_Nm < (rAlmSP_RakeTorque_H_Nm - rAlmDB_RakeTorque_Nm) THEN
        IF udiAlmDebounce_RakeTorq_H_ms > 0 THEN
            udiAlmDebounce_RakeTorq_H_ms := udiAlmDebounce_RakeTorq_H_ms - 1;
        END_IF;
    END_IF;

    IF udiAlmDebounce_RakeTorq_H_ms >= 1000 THEN
        bAlmActive_RakeTorq_H := TRUE;
        bAlmLatched_RakeTorq_H := TRUE;
        IF dwFirstOutCaptureID = 16#00000000 THEN
            dwFirstOutCaptureID := 16#00020008; (* First-out timestamped ID *)
        END_IF;
    ELSIF rMT_RakeDriveTorque_Nm < (rAlmSP_RakeTorque_H_Nm - rAlmDB_RakeTorque_Nm) THEN
        bAlmActive_RakeTorq_H := FALSE;
    END_IF;

    (* Operator Alarm Acknowledgment & Reset Logic *)
    IF bAckAlarms AND (NOT bAlmActive_RakeTorq_H) THEN
        bAlmLatched_RakeTorq_H := FALSE;
        IF dwFirstOutCaptureID = 16#00020008 THEN
            dwFirstOutCaptureID := 16#00000000;
        END_IF;
    END_IF;

    (* ----------------------------------------------------------------------------------------- *)
    (* ALARM TAG: MashTorq_HH â€” Mash Infeed Pump Torque High-High Cavitation or Jam Trip *)
    (* ----------------------------------------------------------------------------------------- *)
    IF rMT_MashPumpTorque_Nm >= rAlmSP_MashPumpTorque_HH_Nm THEN
        IF udiAlmDebounce_MashTorq_HH_ms < 60000 THEN
            udiAlmDebounce_MashTorq_HH_ms := udiAlmDebounce_MashTorq_HH_ms + 1;
        END_IF;
    ELSIF rMT_MashPumpTorque_Nm < (rAlmSP_MashPumpTorque_HH_Nm - 10.0) THEN
        IF udiAlmDebounce_MashTorq_HH_ms > 0 THEN
            udiAlmDebounce_MashTorq_HH_ms := udiAlmDebounce_MashTorq_HH_ms - 1;
        END_IF;
    END_IF;

    IF udiAlmDebounce_MashTorq_HH_ms >= 300 THEN
        bAlmActive_MashTorq_HH := TRUE;
        bAlmLatched_MashTorq_HH := TRUE;
        IF dwFirstOutCaptureID = 16#00000000 THEN
            dwFirstOutCaptureID := 16#00010009; (* First-out timestamped ID *)
        END_IF;
        (* Critical trip action *)
        IF iCurrentPackML_State <> 16 AND iCurrentPackML_State <> 0 THEN
            iCurrentPackML_State := 16; (* Transition to Emergency Trip *)
        END_IF;
    ELSIF rMT_MashPumpTorque_Nm < (rAlmSP_MashPumpTorque_HH_Nm - 10.0) THEN
        bAlmActive_MashTorq_HH := FALSE;
    END_IF;

    (* Operator Alarm Acknowledgment & Reset Logic *)
    IF bAckAlarms AND (NOT bAlmActive_MashTorq_HH) THEN
        bAlmLatched_MashTorq_HH := FALSE;
        IF dwFirstOutCaptureID = 16#00010009 THEN
            dwFirstOutCaptureID := 16#00000000;
        END_IF;
    END_IF;

    (* ----------------------------------------------------------------------------------------- *)
    (* ALARM TAG: Runoff_LL â€” Wort Runoff Pump Low-Low Dry-Run Alarm *)
    (* ----------------------------------------------------------------------------------------- *)
    IF (rCmd_WortRunoffPump_Speed_pct > 30.0) AND (rFT_WortRunoff_hlh <= rAlmSP_RunoffLowFlow_LL_hlh) THEN
        IF udiAlmDebounce_Runoff_LL_ms < 60000 THEN
            udiAlmDebounce_Runoff_LL_ms := udiAlmDebounce_Runoff_LL_ms + 1;
        END_IF;
    ELSIF (rFT_WortRunoff_hlh > (rAlmSP_RunoffLowFlow_LL_hlh + rAlmDB_RunoffFlow_hlh)) OR (rCmd_WortRunoffPump_Speed_pct <= 10.0) THEN
        IF udiAlmDebounce_Runoff_LL_ms > 0 THEN
            udiAlmDebounce_Runoff_LL_ms := udiAlmDebounce_Runoff_LL_ms - 1;
        END_IF;
    END_IF;

    IF udiAlmDebounce_Runoff_LL_ms >= 3000 THEN
        bAlmActive_Runoff_LL := TRUE;
        bAlmLatched_Runoff_LL := TRUE;
        IF dwFirstOutCaptureID = 16#00000000 THEN
            dwFirstOutCaptureID := 16#0003000A; (* First-out timestamped ID *)
        END_IF;
    ELSIF (rFT_WortRunoff_hlh > (rAlmSP_RunoffLowFlow_LL_hlh + rAlmDB_RunoffFlow_hlh)) OR (rCmd_WortRunoffPump_Speed_pct <= 10.0) THEN
        bAlmActive_Runoff_LL := FALSE;
    END_IF;

    (* Operator Alarm Acknowledgment & Reset Logic *)
    IF bAckAlarms AND (NOT bAlmActive_Runoff_LL) THEN
        bAlmLatched_Runoff_LL := FALSE;
        IF dwFirstOutCaptureID = 16#0003000A THEN
            dwFirstOutCaptureID := 16#00000000;
        END_IF;
    END_IF;

    (* ----------------------------------------------------------------------------------------- *)
    (* ALARM TAG: DoorLeak â€” Spent Grain Hydraulic Gate Seal Pressure Loss / Leak *)
    (* ----------------------------------------------------------------------------------------- *)
    IF (NOT bCmd_SpentGrain_HydraulicGate_Open) AND ((NOT bSpentGrain_DoorClosed_LS1) OR (NOT bSpentGrain_DoorClosed_LS2)) THEN
        IF udiAlmDebounce_DoorLeak_ms < 60000 THEN
            udiAlmDebounce_DoorLeak_ms := udiAlmDebounce_DoorLeak_ms + 1;
        END_IF;
    ELSIF bSpentGrain_DoorClosed_LS1 AND bSpentGrain_DoorClosed_LS2 THEN
        IF udiAlmDebounce_DoorLeak_ms > 0 THEN
            udiAlmDebounce_DoorLeak_ms := udiAlmDebounce_DoorLeak_ms - 1;
        END_IF;
    END_IF;

    IF udiAlmDebounce_DoorLeak_ms >= 1000 THEN
        bAlmActive_DoorLeak := TRUE;
        bAlmLatched_DoorLeak := TRUE;
        IF dwFirstOutCaptureID = 16#00000000 THEN
            dwFirstOutCaptureID := 16#0001000B; (* First-out timestamped ID *)
        END_IF;
        (* Critical trip action *)
        IF iCurrentPackML_State <> 16 AND iCurrentPackML_State <> 0 THEN
            iCurrentPackML_State := 16; (* Transition to Emergency Trip *)
        END_IF;
    ELSIF bSpentGrain_DoorClosed_LS1 AND bSpentGrain_DoorClosed_LS2 THEN
        bAlmActive_DoorLeak := FALSE;
    END_IF;

    (* Operator Alarm Acknowledgment & Reset Logic *)
    IF bAckAlarms AND (NOT bAlmActive_DoorLeak) THEN
        bAlmLatched_DoorLeak := FALSE;
        IF dwFirstOutCaptureID = 16#0001000B THEN
            dwFirstOutCaptureID := 16#00000000;
        END_IF;
    END_IF;

    (* ----------------------------------------------------------------------------------------- *)
    (* ALARM TAG: ScreenBlind â€” False Bottom Slotted Screen Severe Blinding Index HH *)
    (* ----------------------------------------------------------------------------------------- *)
    IF (rGrainBed_Permeability_Darcy <= 0.250) AND (iCurrentPackML_State >= 6) AND (iCurrentPackML_State <= 9) THEN
        IF udiAlmDebounce_ScreenBlind_ms < 60000 THEN
            udiAlmDebounce_ScreenBlind_ms := udiAlmDebounce_ScreenBlind_ms + 1;
        END_IF;
    ELSIF rGrainBed_Permeability_Darcy > 0.400 THEN
        IF udiAlmDebounce_ScreenBlind_ms > 0 THEN
            udiAlmDebounce_ScreenBlind_ms := udiAlmDebounce_ScreenBlind_ms - 1;
        END_IF;
    END_IF;

    IF udiAlmDebounce_ScreenBlind_ms >= 2000 THEN
        bAlmActive_ScreenBlind := TRUE;
        bAlmLatched_ScreenBlind := TRUE;
        IF dwFirstOutCaptureID = 16#00000000 THEN
            dwFirstOutCaptureID := 16#0001000C; (* First-out timestamped ID *)
        END_IF;
        (* Critical trip action *)
        IF iCurrentPackML_State <> 16 AND iCurrentPackML_State <> 0 THEN
            iCurrentPackML_State := 16; (* Transition to Emergency Trip *)
        END_IF;
    ELSIF rGrainBed_Permeability_Darcy > 0.400 THEN
        bAlmActive_ScreenBlind := FALSE;
    END_IF;

    (* Operator Alarm Acknowledgment & Reset Logic *)
    IF bAckAlarms AND (NOT bAlmActive_ScreenBlind) THEN
        bAlmLatched_ScreenBlind := FALSE;
        IF dwFirstOutCaptureID = 16#0001000C THEN
            dwFirstOutCaptureID := 16#00000000;
        END_IF;
    END_IF;

    (* ----------------------------------------------------------------------------------------- *)
    (* ALARM TAG: KettleOver â€” Wort Boil Kettle Overfill Permissive Lost Alarm *)
    (* ----------------------------------------------------------------------------------------- *)
    IF (NOT bKettle_Ready_Receive) AND (iCurrentPackML_State = 6 OR iCurrentPackML_State = 9) THEN
        IF udiAlmDebounce_KettleOver_ms < 60000 THEN
            udiAlmDebounce_KettleOver_ms := udiAlmDebounce_KettleOver_ms + 1;
        END_IF;
    ELSIF bKettle_Ready_Receive THEN
        IF udiAlmDebounce_KettleOver_ms > 0 THEN
            udiAlmDebounce_KettleOver_ms := udiAlmDebounce_KettleOver_ms - 1;
        END_IF;
    END_IF;

    IF udiAlmDebounce_KettleOver_ms >= 500 THEN
        bAlmActive_KettleOver := TRUE;
        bAlmLatched_KettleOver := TRUE;
        IF dwFirstOutCaptureID = 16#00000000 THEN
            dwFirstOutCaptureID := 16#0001000D; (* First-out timestamped ID *)
        END_IF;
        (* Critical trip action *)
        IF iCurrentPackML_State <> 16 AND iCurrentPackML_State <> 0 THEN
            iCurrentPackML_State := 16; (* Transition to Emergency Trip *)
        END_IF;
    ELSIF bKettle_Ready_Receive THEN
        bAlmActive_KettleOver := FALSE;
    END_IF;

    (* Operator Alarm Acknowledgment & Reset Logic *)
    IF bAckAlarms AND (NOT bAlmActive_KettleOver) THEN
        bAlmLatched_KettleOver := FALSE;
        IF dwFirstOutCaptureID = 16#0001000D THEN
            dwFirstOutCaptureID := 16#00000000;
        END_IF;
    END_IF;

    (* ----------------------------------------------------------------------------------------- *)
    (* ALARM TAG: SiloFull â€” External Spent Grain Storage Silo High Level Alarm *)
    (* ----------------------------------------------------------------------------------------- *)
    IF rLT_SpentGrainSiloLevel_pct >= 95.0 THEN
        IF udiAlmDebounce_SiloFull_ms < 60000 THEN
            udiAlmDebounce_SiloFull_ms := udiAlmDebounce_SiloFull_ms + 1;
        END_IF;
    ELSIF rLT_SpentGrainSiloLevel_pct < 90.0 THEN
        IF udiAlmDebounce_SiloFull_ms > 0 THEN
            udiAlmDebounce_SiloFull_ms := udiAlmDebounce_SiloFull_ms - 1;
        END_IF;
    END_IF;

    IF udiAlmDebounce_SiloFull_ms >= 2000 THEN
        bAlmActive_SiloFull := TRUE;
        bAlmLatched_SiloFull := TRUE;
        IF dwFirstOutCaptureID = 16#00000000 THEN
            dwFirstOutCaptureID := 16#0002000E; (* First-out timestamped ID *)
        END_IF;
    ELSIF rLT_SpentGrainSiloLevel_pct < 90.0 THEN
        bAlmActive_SiloFull := FALSE;
    END_IF;

    (* Operator Alarm Acknowledgment & Reset Logic *)
    IF bAckAlarms AND (NOT bAlmActive_SiloFull) THEN
        bAlmLatched_SiloFull := FALSE;
        IF dwFirstOutCaptureID = 16#0002000E THEN
            dwFirstOutCaptureID := 16#00000000;
        END_IF;
    END_IF;

    (* ----------------------------------------------------------------------------------------- *)
    (* ALARM TAG: TMR_Discrep â€” Redundant Sensor Triad Discrepancy Warning *)
    (* ----------------------------------------------------------------------------------------- *)
    IF bTMR1_Degraded_2oo2 OR bTMR2_Degraded_2oo2 OR bTMR3_Degraded_2oo2 OR bTMR4_Degraded_2oo2 OR bTMR5_Degraded_2oo2 THEN
        IF udiAlmDebounce_TMR_Discrep_ms < 60000 THEN
            udiAlmDebounce_TMR_Discrep_ms := udiAlmDebounce_TMR_Discrep_ms + 1;
        END_IF;
    ELSIF (NOT bTMR1_Degraded_2oo2) AND (NOT bTMR2_Degraded_2oo2) AND (NOT bTMR3_Degraded_2oo2) AND (NOT bTMR4_Degraded_2oo2) AND (NOT bTMR5_Degraded_2oo2) THEN
        IF udiAlmDebounce_TMR_Discrep_ms > 0 THEN
            udiAlmDebounce_TMR_Discrep_ms := udiAlmDebounce_TMR_Discrep_ms - 1;
        END_IF;
    END_IF;

    IF udiAlmDebounce_TMR_Discrep_ms >= 500 THEN
        bAlmActive_TMR_Discrep := TRUE;
        bAlmLatched_TMR_Discrep := TRUE;
        IF dwFirstOutCaptureID = 16#00000000 THEN
            dwFirstOutCaptureID := 16#0002000F; (* First-out timestamped ID *)
        END_IF;
    ELSIF (NOT bTMR1_Degraded_2oo2) AND (NOT bTMR2_Degraded_2oo2) AND (NOT bTMR3_Degraded_2oo2) AND (NOT bTMR4_Degraded_2oo2) AND (NOT bTMR5_Degraded_2oo2) THEN
        bAlmActive_TMR_Discrep := FALSE;
    END_IF;

    (* Operator Alarm Acknowledgment & Reset Logic *)
    IF bAckAlarms AND (NOT bAlmActive_TMR_Discrep) THEN
        bAlmLatched_TMR_Discrep := FALSE;
        IF dwFirstOutCaptureID = 16#0002000F THEN
            dwFirstOutCaptureID := 16#00000000;
        END_IF;
    END_IF;

    (* ----------------------------------------------------------------------------------------- *)
    (* ALARM TAG: SafetyPL_e â€” ISO 13849-1 Category 4 PL e Safety Interlock Interrupted *)
    (* ----------------------------------------------------------------------------------------- *)
    IF bSafetyLoopTripped OR (NOT bEmergencyStopCircuit_OK) THEN
        IF udiAlmDebounce_SafetyPL_e_ms < 60000 THEN
            udiAlmDebounce_SafetyPL_e_ms := udiAlmDebounce_SafetyPL_e_ms + 1;
        END_IF;
    ELSIF (NOT bSafetyLoopTripped) AND bEmergencyStopCircuit_OK THEN
        IF udiAlmDebounce_SafetyPL_e_ms > 0 THEN
            udiAlmDebounce_SafetyPL_e_ms := udiAlmDebounce_SafetyPL_e_ms - 1;
        END_IF;
    END_IF;

    IF udiAlmDebounce_SafetyPL_e_ms >= 10 THEN
        bAlmActive_SafetyPL_e := TRUE;
        bAlmLatched_SafetyPL_e := TRUE;
        IF dwFirstOutCaptureID = 16#00000000 THEN
            dwFirstOutCaptureID := 16#00010010; (* First-out timestamped ID *)
        END_IF;
        (* Critical trip action *)
        IF iCurrentPackML_State <> 16 AND iCurrentPackML_State <> 0 THEN
            iCurrentPackML_State := 16; (* Transition to Emergency Trip *)
        END_IF;
    ELSIF (NOT bSafetyLoopTripped) AND bEmergencyStopCircuit_OK THEN
        bAlmActive_SafetyPL_e := FALSE;
    END_IF;

    (* Operator Alarm Acknowledgment & Reset Logic *)
    IF bAckAlarms AND (NOT bAlmActive_SafetyPL_e) THEN
        bAlmLatched_SafetyPL_e := FALSE;
        IF dwFirstOutCaptureID = 16#00010010 THEN
            dwFirstOutCaptureID := 16#00000000;
        END_IF;
    END_IF;

    (* Master Alarm & Warning Rollup Status *)
    bAlarmActive := bAlmLatched_Bed_DP_HH OR bAlmLatched_Turb_HH OR bAlmLatched_Temp_HH OR
                    bAlmLatched_RakeTorq_HH OR bAlmLatched_MashTorq_HH OR bAlmLatched_DoorLeak OR
                    bAlmLatched_ScreenBlind OR bAlmLatched_KettleOver OR bAlmLatched_SafetyPL_e;

    bWarningActive := bAlmActive_Bed_DP_H OR bAlmActive_Turb_H OR bAlmActive_Temp_LL OR
                      bAlmActive_RakeTorq_H OR bAlmActive_Runoff_LL OR bAlmActive_SiloFull OR
                      bAlmActive_TMR_Discrep;


(* ================================================================================================= *)
(* PHASE 6: ISO 13849-1 CATEGORY 4 PL e / IEC 62061 SIL 3 SAFETY INSTRUMENTED SYSTEM (SIS)          *)
(* ================================================================================================= *)
(* Executes hardware cross-monitoring, discrepancy timing, Safe Torque Off (STO), and fail-safe lock *)
(* ================================================================================================= *)

    (* ----------------------------------------------------------------------------------------- *)
    (* 1. LAUTER TUN ACCESS MANWAY COVER DUAL SAFETY MAGNETIC SWITCHES (< 20 ms)                 *)
    (* ----------------------------------------------------------------------------------------- *)
    IF bManway_Interlock_ChA <> bManway_Interlock_ChB THEN
        IF udiSafetyDiscrepTimer_Manway_ms < 1000 THEN
            udiSafetyDiscrepTimer_Manway_ms := udiSafetyDiscrepTimer_Manway_ms + 1;
        END_IF;
    ELSE
        udiSafetyDiscrepTimer_Manway_ms := 0;
    END_IF;

    IF (NOT bManway_Interlock_ChA) OR (NOT bManway_Interlock_ChB) OR (udiSafetyDiscrepTimer_Manway_ms >= 20) THEN
        bSafetyManwayTripped := TRUE;
    ELSE
        bSafetyManwayTripped := FALSE;
    END_IF;

    (* ----------------------------------------------------------------------------------------- *)
    (* 2. RAKE DRIVE MECHANICAL ANTI-TORQUE SHEAR PIN DUAL CONTACT MONITOR                       *)
    (* ----------------------------------------------------------------------------------------- *)
    IF bShearPin_Intact_ChA <> bShearPin_Intact_ChB THEN
        IF udiSafetyDiscrepTimer_Shear_ms < 1000 THEN
            udiSafetyDiscrepTimer_Shear_ms := udiSafetyDiscrepTimer_Shear_ms + 1;
        END_IF;
    ELSE
        udiSafetyDiscrepTimer_Shear_ms := 0;
    END_IF;

    IF (NOT bShearPin_Intact_ChA) OR (NOT bShearPin_Intact_ChB) OR (udiSafetyDiscrepTimer_Shear_ms >= 20) THEN
        bSafetyShearPinBroken := TRUE;
    ELSE
        bSafetyShearPinBroken := FALSE;
    END_IF;

    (* ----------------------------------------------------------------------------------------- *)
    (* 3. SPENT GRAIN GATE PINCH POINT SAFETY LIGHT CURTAINS (< 20 ms)                           *)
    (* ----------------------------------------------------------------------------------------- *)
    IF bLightCurtain_GrainGate_ChA <> bLightCurtain_GrainGate_ChB THEN
        IF udiSafetyDiscrepTimer_Curtain_ms < 1000 THEN
            udiSafetyDiscrepTimer_Curtain_ms := udiSafetyDiscrepTimer_Curtain_ms + 1;
        END_IF;
    ELSE
        udiSafetyDiscrepTimer_Curtain_ms := 0;
    END_IF;

    IF (NOT bLightCurtain_GrainGate_ChA) OR (NOT bLightCurtain_GrainGate_ChB) OR (udiSafetyDiscrepTimer_Curtain_ms >= 20) THEN
        bSafetyLightCurtainBroken := TRUE;
    ELSE
        bSafetyLightCurtainBroken := FALSE;
    END_IF;

    (* ----------------------------------------------------------------------------------------- *)
    (* 4. DUAL-CHANNEL HARDWARE EMERGENCY STOP MONITORING                                        *)
    (* ----------------------------------------------------------------------------------------- *)
    IF NOT bEmergencyStopCircuit_OK THEN
        bSafetyEStopTripped  := TRUE;
        bEmergencyStopActive := TRUE;
    ELSE
        bSafetyEStopTripped  := FALSE;
        bEmergencyStopActive := FALSE;
    END_IF;

    (* ----------------------------------------------------------------------------------------- *)
    (* 5. MASTER SAFETY LATCH & SAFE TORQUE OFF (STO) LOCKOUT ENFORCEMENT                        *)
    (* ----------------------------------------------------------------------------------------- *)
    IF bSafetyManwayTripped OR bSafetyShearPinBroken OR bSafetyLightCurtainBroken OR bSafetyEStopTripped THEN
        bSafetyLoopTripped              := TRUE;
        bSafetySTO_RakeInverter_Engaged := TRUE;
        bSafetyMasterLockoutLatch       := TRUE;
    END_IF;

    (* Fail-Safe De-energization of All Moving Machinery & Pressurized Sources *)
    IF bSafetyMasterLockoutLatch THEN
        bCmd_Rake_DriveEnable               := FALSE; (* STO Hardware Kill *)
        rCmd_Rake_RotationalSpeed_rpm       := 0.0;
        rCmd_MashInfeedPump_Speed_pct       := 0.0; (* Kill infeed pump *)
        rCmd_WortRunoffPump_Speed_pct       := 0.0; (* Kill runoff pump *)
        rCmd_WortRunoff_ThrottleValve_pct   := 0.0; (* Spring-return close *)
        bCmd_Kettle_InfeedValve_Open        := FALSE;
        bCmd_Vorlauf_DivertValve_Open       := FALSE;
        bCmd_SpentGrain_HydraulicGate_Open  := FALSE;
        bCmd_SpentGrain_HydraulicGate_Close := TRUE;
        bCmd_SpentGrain_Scraper_Deploy      := FALSE;
        rCmd_SpargeWater_ControlValve_pct   := 0.0;
        rCmd_SpargeWater_SteamValve_pct     := 0.0;
        bCmd_Underlet_BackwashPump_Start    := FALSE;
        bCmd_Underlet_WaterJetValves_Open   := FALSE;
        bCmd_CIP_SupplyValve_Open           := FALSE;
        bCmd_CIP_ScavengePump_Start         := FALSE;
    END_IF;

    (* Manual Safety System Reset Handshake *)
    IF bResetSystem AND bEmergencyStopCircuit_OK AND (NOT bSafetyManwayTripped) AND (NOT bSafetyShearPinBroken) AND (NOT bSafetyLightCurtainBroken) THEN
        bSafetyMasterLockoutLatch       := FALSE;
        bSafetyLoopTripped              := FALSE;
        bSafetySTO_RakeInverter_Engaged := FALSE;
    END_IF;


(* ================================================================================================= *)
(* PHASE 7: 32-BIT BIT-PACKED INDUSTRIAL TELEMETRY, DIAGNOSTICS & REAL-TIME CPK SPC ENGINE           *)
(* ================================================================================================= *)
(* Bit-packs operational states into industrial DWORD registers and computes real-time Cpk capability *)
(* ================================================================================================= *)

    VAR_TEMP
        dwTempStatus1       : DWORD;
        dwTempStatus2       : DWORD;
        dwTempStatus3       : DWORD;
        dwTempStatus4       : DWORD;
        dwTempAlarm1        : DWORD;
        dwTempAlarm2        : DWORD;
        dwTempAlarm3        : DWORD;
        dwTempAlarm4        : DWORD;
        dwTempAlarm5        : DWORD;
        dwTempAlarm6        : DWORD;
        dwTempAlarm7        : DWORD;
        dwTempAlarm8        : DWORD;
        rOldVal_Turb        : REAL;
        rOldVal_Yield       : REAL;
        rNewVal_Turb        : REAL;
        rNewVal_Yield       : REAL;
        rCurrentYieldCalc   : REAL;
    END_VAR

    (* ----------------------------------------------------------------------------------------- *)
    (* TELEMETRY REGISTER 1: dwStatusWord1 â€” OPERATIONAL STATE & PACKML BITFIELD                *)
    (* ----------------------------------------------------------------------------------------- *)
    dwTempStatus1 := 16#00000000;
    IF bSystemReady THEN dwTempStatus1 := dwTempStatus1 OR 16#00000001; END_IF;
    IF bSystemRunning THEN dwTempStatus1 := dwTempStatus1 OR 16#00000002; END_IF;
    IF bSystemFaulted THEN dwTempStatus1 := dwTempStatus1 OR 16#00000004; END_IF;
    IF bEmergencyStopActive THEN dwTempStatus1 := dwTempStatus1 OR 16#00000008; END_IF;
    IF bSafetyLoopTripped THEN dwTempStatus1 := dwTempStatus1 OR 16#00000010; END_IF;
    IF bAlarmActive THEN dwTempStatus1 := dwTempStatus1 OR 16#00000020; END_IF;
    IF bWarningActive THEN dwTempStatus1 := dwTempStatus1 OR 16#00000040; END_IF;
    IF bColdStartInitialized THEN dwTempStatus1 := dwTempStatus1 OR 16#00000080; END_IF;
    (* PackML State Bits (Bits 8..23) *)
    IF iCurrentPackML_State = 0 THEN dwTempStatus1 := dwTempStatus1 OR 0x100; END_IF;
    IF iCurrentPackML_State = 1 THEN dwTempStatus1 := dwTempStatus1 OR 0x200; END_IF;
    IF iCurrentPackML_State = 2 THEN dwTempStatus1 := dwTempStatus1 OR 0x400; END_IF;
    IF iCurrentPackML_State = 3 THEN dwTempStatus1 := dwTempStatus1 OR 0x800; END_IF;
    IF iCurrentPackML_State = 4 THEN dwTempStatus1 := dwTempStatus1 OR 0x1000; END_IF;
    IF iCurrentPackML_State = 5 THEN dwTempStatus1 := dwTempStatus1 OR 0x2000; END_IF;
    IF iCurrentPackML_State = 6 THEN dwTempStatus1 := dwTempStatus1 OR 0x4000; END_IF;
    IF iCurrentPackML_State = 7 THEN dwTempStatus1 := dwTempStatus1 OR 0x8000; END_IF;
    IF iCurrentPackML_State = 8 THEN dwTempStatus1 := dwTempStatus1 OR 0x10000; END_IF;
    IF iCurrentPackML_State = 9 THEN dwTempStatus1 := dwTempStatus1 OR 0x20000; END_IF;
    IF iCurrentPackML_State = 10 THEN dwTempStatus1 := dwTempStatus1 OR 0x40000; END_IF;
    IF iCurrentPackML_State = 11 THEN dwTempStatus1 := dwTempStatus1 OR 0x80000; END_IF;
    IF iCurrentPackML_State = 12 THEN dwTempStatus1 := dwTempStatus1 OR 0x100000; END_IF;
    IF iCurrentPackML_State = 13 THEN dwTempStatus1 := dwTempStatus1 OR 0x200000; END_IF;
    IF iCurrentPackML_State = 14 THEN dwTempStatus1 := dwTempStatus1 OR 0x400000; END_IF;
    IF iCurrentPackML_State = 15 THEN dwTempStatus1 := dwTempStatus1 OR 0x800000; END_IF;
    IF iCurrentPackML_State = 16 THEN dwTempStatus1 := dwTempStatus1 OR 0x1000000; END_IF;
    dwStatusWord1 := dwTempStatus1;

    (* ----------------------------------------------------------------------------------------- *)
    (* TELEMETRY REGISTER 2: dwStatusWord2 â€” SENSOR TMR HEALTH & DEGRADATION BITMASK            *)
    (* ----------------------------------------------------------------------------------------- *)
    dwTempStatus2 := 16#00000000;
    (* Triad 1: Bed Differential Pressure *)
    IF bTMR1_ChA_Healthy THEN dwTempStatus2 := dwTempStatus2 OR 16#00000001; END_IF;
    IF bTMR1_ChB_Healthy THEN dwTempStatus2 := dwTempStatus2 OR 16#00000002; END_IF;
    IF bTMR1_ChC_Healthy THEN dwTempStatus2 := dwTempStatus2 OR 16#00000004; END_IF;
    IF bTMR1_Degraded_2oo2 THEN dwTempStatus2 := dwTempStatus2 OR 16#00000008; END_IF;
    IF bTMR1_Degraded_1oo1 THEN dwTempStatus2 := dwTempStatus2 OR 16#00000010; END_IF;
    IF bTMR1_TotalFailure THEN dwTempStatus2 := dwTempStatus2 OR 16#00000020; END_IF;
    (* Triad 2: Wort Turbidity *)
    IF bTMR2_ChA_Healthy THEN dwTempStatus2 := dwTempStatus2 OR 16#00000040; END_IF;
    IF bTMR2_ChB_Healthy THEN dwTempStatus2 := dwTempStatus2 OR 16#00000080; END_IF;
    IF bTMR2_ChC_Healthy THEN dwTempStatus2 := dwTempStatus2 OR 16#00000100; END_IF;
    IF bTMR2_Degraded_2oo2 THEN dwTempStatus2 := dwTempStatus2 OR 16#00000200; END_IF;
    IF bTMR2_Degraded_1oo1 THEN dwTempStatus2 := dwTempStatus2 OR 16#00000400; END_IF;
    IF bTMR2_TotalFailure THEN dwTempStatus2 := dwTempStatus2 OR 16#00000800; END_IF;
    (* Triad 3: Sparge Water Temp *)
    IF bTMR3_ChA_Healthy THEN dwTempStatus2 := dwTempStatus2 OR 16#00001000; END_IF;
    IF bTMR3_ChB_Healthy THEN dwTempStatus2 := dwTempStatus2 OR 16#00002000; END_IF;
    IF bTMR3_ChC_Healthy THEN dwTempStatus2 := dwTempStatus2 OR 16#00004000; END_IF;
    IF bTMR3_Degraded_2oo2 THEN dwTempStatus2 := dwTempStatus2 OR 16#00008000; END_IF;
    IF bTMR3_Degraded_1oo1 THEN dwTempStatus2 := dwTempStatus2 OR 16#00010000; END_IF;
    IF bTMR3_TotalFailure THEN dwTempStatus2 := dwTempStatus2 OR 16#00020000; END_IF;
    (* Triad 4: Mash Flow *)
    IF bTMR4_ChA_Healthy THEN dwTempStatus2 := dwTempStatus2 OR 16#00040000; END_IF;
    IF bTMR4_ChB_Healthy THEN dwTempStatus2 := dwTempStatus2 OR 16#00080000; END_IF;
    IF bTMR4_ChC_Healthy THEN dwTempStatus2 := dwTempStatus2 OR 16#00100000; END_IF;
    IF bTMR4_Degraded_2oo2 THEN dwTempStatus2 := dwTempStatus2 OR 16#00200000; END_IF;
    (* Triad 5: Rake Height *)
    IF bTMR5_ChA_Healthy THEN dwTempStatus2 := dwTempStatus2 OR 16#00400000; END_IF;
    IF bTMR5_ChB_Healthy THEN dwTempStatus2 := dwTempStatus2 OR 16#00800000; END_IF;
    IF bTMR5_ChC_Healthy THEN dwTempStatus2 := dwTempStatus2 OR 16#01000000; END_IF;
    IF bTMR5_Degraded_2oo2 THEN dwTempStatus2 := dwTempStatus2 OR 16#02000000; END_IF;
    dwStatusWord2 := dwTempStatus2;

    (* ----------------------------------------------------------------------------------------- *)
    (* TELEMETRY REGISTER 3: dwStatusWord3 â€” ACTUATOR ENERGIZED & VALVE FEEDBACK                *)
    (* ----------------------------------------------------------------------------------------- *)
    dwTempStatus3 := 16#00000000;
    IF bCmd_Vorlauf_DivertValve_Open THEN dwTempStatus3 := dwTempStatus3 OR 16#00000001; END_IF;
    IF bCmd_Kettle_InfeedValve_Open THEN dwTempStatus3 := dwTempStatus3 OR 16#00000002; END_IF;
    IF bCmd_WeakWort_DrainValve_Open THEN dwTempStatus3 := dwTempStatus3 OR 16#00000004; END_IF;
    IF bCmd_FoundationWater_FillValve_Open THEN dwTempStatus3 := dwTempStatus3 OR 16#00000008; END_IF;
    IF bCmd_Rake_DriveEnable THEN dwTempStatus3 := dwTempStatus3 OR 16#00000010; END_IF;
    IF bCmd_Rake_DirectionReverse THEN dwTempStatus3 := dwTempStatus3 OR 16#00000020; END_IF;
    IF bCmd_SpentGrain_HydraulicGate_Open THEN dwTempStatus3 := dwTempStatus3 OR 16#00000040; END_IF;
    IF bCmd_SpentGrain_HydraulicGate_Close THEN dwTempStatus3 := dwTempStatus3 OR 16#00000080; END_IF;
    IF bCmd_SpentGrain_Scraper_Deploy THEN dwTempStatus3 := dwTempStatus3 OR 16#00000100; END_IF;
    IF bCmd_Underlet_BackwashPump_Start THEN dwTempStatus3 := dwTempStatus3 OR 16#00000200; END_IF;
    IF bCmd_Underlet_WaterJetValves_Open THEN dwTempStatus3 := dwTempStatus3 OR 16#00000400; END_IF;
    IF bCmd_CIP_SupplyValve_Open THEN dwTempStatus3 := dwTempStatus3 OR 16#00000800; END_IF;
    IF bCmd_CIP_ScavengePump_Start THEN dwTempStatus3 := dwTempStatus3 OR 16#00001000; END_IF;
    IF rCmd_MashInfeedPump_Speed_pct > 1.0 THEN dwTempStatus3 := dwTempStatus3 OR 16#00002000; END_IF;
    IF rCmd_WortRunoffPump_Speed_pct > 1.0 THEN dwTempStatus3 := dwTempStatus3 OR 16#00004000; END_IF;
    IF rCmd_WortRunoff_ThrottleValve_pct > 1.0 THEN dwTempStatus3 := dwTempStatus3 OR 16#00008000; END_IF;
    dwStatusWord3 := dwTempStatus3;

    (* ----------------------------------------------------------------------------------------- *)
    (* TELEMETRY REGISTER 4: dwStatusWord4 â€” BREWHOUSE PERMISSIVES & PROCESS FLAGS              *)
    (* ----------------------------------------------------------------------------------------- *)
    dwTempStatus4 := 16#00000000;
    IF bUnderlet_Flush_Permissive THEN dwTempStatus4 := dwTempStatus4 OR 16#00000001; END_IF;
    IF bSpentGrain_DoorClosed_LS1 THEN dwTempStatus4 := dwTempStatus4 OR 16#00000002; END_IF;
    IF bSpentGrain_DoorClosed_LS2 THEN dwTempStatus4 := dwTempStatus4 OR 16#00000004; END_IF;
    IF bManway_Interlock_ChA THEN dwTempStatus4 := dwTempStatus4 OR 16#00000008; END_IF;
    IF bManway_Interlock_ChB THEN dwTempStatus4 := dwTempStatus4 OR 16#00000010; END_IF;
    IF bShearPin_Intact_ChA THEN dwTempStatus4 := dwTempStatus4 OR 16#00000020; END_IF;
    IF bShearPin_Intact_ChB THEN dwTempStatus4 := dwTempStatus4 OR 16#00000040; END_IF;
    IF bLightCurtain_GrainGate_ChA THEN dwTempStatus4 := dwTempStatus4 OR 16#00000080; END_IF;
    IF bLightCurtain_GrainGate_ChB THEN dwTempStatus4 := dwTempStatus4 OR 16#00000100; END_IF;
    IF bKettle_Ready_Receive THEN dwTempStatus4 := dwTempStatus4 OR 16#00000200; END_IF;
    IF bSpentGrainSilo_Permissive THEN dwTempStatus4 := dwTempStatus4 OR 16#00000400; END_IF;
    IF bHotLiquor_SpargeAvailable THEN dwTempStatus4 := dwTempStatus4 OR 16#00000800; END_IF;
    dwStatusWord4 := dwTempStatus4;

    (* ----------------------------------------------------------------------------------------- *)
    (* TELEMETRY REGISTERS: dwAlarmWord1..8 â€” ISA-18.2 MULTI-TIER BIT-PACKED ALARMS             *)
    (* ----------------------------------------------------------------------------------------- *)
    (* dwAlarmWord1: Emergency Trips & Safety Circuits *)
    dwTempAlarm1 := 16#00000000;
    IF bAlmLatched_SafetyPL_e THEN dwTempAlarm1 := dwTempAlarm1 OR 16#00000001; END_IF;
    IF bSafetyManwayTripped THEN dwTempAlarm1 := dwTempAlarm1 OR 16#00000002; END_IF;
    IF bSafetyShearPinBroken THEN dwTempAlarm1 := dwTempAlarm1 OR 16#00000004; END_IF;
    IF bSafetyLightCurtainBroken THEN dwTempAlarm1 := dwTempAlarm1 OR 16#00000008; END_IF;
    IF bSafetyEStopTripped THEN dwTempAlarm1 := dwTempAlarm1 OR 16#00000010; END_IF;
    IF bAlmLatched_Bed_DP_HH THEN dwTempAlarm1 := dwTempAlarm1 OR 16#00000020; END_IF;
    IF bAlmLatched_RakeTorq_HH THEN dwTempAlarm1 := dwTempAlarm1 OR 16#00000040; END_IF;
    IF bAlmLatched_MashTorq_HH THEN dwTempAlarm1 := dwTempAlarm1 OR 16#00000080; END_IF;
    dwAlarmWord1 := dwTempAlarm1;

    (* dwAlarmWord2: High-High Process Trips *)
    dwTempAlarm2 := 16#00000000;
    IF bAlmLatched_Turb_HH THEN dwTempAlarm2 := dwTempAlarm2 OR 16#00000001; END_IF;
    IF bAlmLatched_Temp_HH THEN dwTempAlarm2 := dwTempAlarm2 OR 16#00000002; END_IF;
    IF bAlmLatched_DoorLeak THEN dwTempAlarm2 := dwTempAlarm2 OR 16#00000004; END_IF;
    IF bAlmLatched_ScreenBlind THEN dwTempAlarm2 := dwTempAlarm2 OR 16#00000008; END_IF;
    IF bAlmLatched_KettleOver THEN dwTempAlarm2 := dwTempAlarm2 OR 16#00000010; END_IF;
    dwAlarmWord2 := dwTempAlarm2;

    (* dwAlarmWord3: High Process Warnings *)
    dwTempAlarm3 := 16#00000000;
    IF bAlmActive_Bed_DP_H THEN dwTempAlarm3 := dwTempAlarm3 OR 16#00000001; END_IF;
    IF bAlmActive_Turb_H THEN dwTempAlarm3 := dwTempAlarm3 OR 16#00000002; END_IF;
    IF bAlmActive_RakeTorq_H THEN dwTempAlarm3 := dwTempAlarm3 OR 16#00000004; END_IF;
    IF bAlmActive_SiloFull THEN dwTempAlarm3 := dwTempAlarm3 OR 16#00000008; END_IF;
    dwAlarmWord3 := dwTempAlarm3;

    (* dwAlarmWord4: Low & Low-Low Process Alarms *)
    dwTempAlarm4 := 16#00000000;
    IF bAlmActive_Temp_LL THEN dwTempAlarm4 := dwTempAlarm4 OR 16#00000001; END_IF;
    IF bAlmActive_Runoff_LL THEN dwTempAlarm4 := dwTempAlarm4 OR 16#00000002; END_IF;
    dwAlarmWord4 := dwTempAlarm4;

    (* dwAlarmWord5: Sensor Triad Mismatch Warnings *)
    dwTempAlarm5 := 16#00000000;
    IF bAlmActive_TMR_Discrep THEN dwTempAlarm5 := dwTempAlarm5 OR 16#00000001; END_IF;
    IF bTMR1_TotalFailure THEN dwTempAlarm5 := dwTempAlarm5 OR 16#00000002; END_IF;
    IF bTMR2_TotalFailure THEN dwTempAlarm5 := dwTempAlarm5 OR 16#00000004; END_IF;
    IF bTMR3_TotalFailure THEN dwTempAlarm5 := dwTempAlarm5 OR 16#00000008; END_IF;
    IF bTMR4_TotalFailure THEN dwTempAlarm5 := dwTempAlarm5 OR 16#00000010; END_IF;
    IF bTMR5_TotalFailure THEN dwTempAlarm5 := dwTempAlarm5 OR 16#00000020; END_IF;
    dwAlarmWord5 := dwTempAlarm5;

    (* dwAlarmWord6: Mechanical Drive & Torque Inverter Alarms *)
    dwTempAlarm6 := 16#00000000;
    IF rMT_RakeDriveTorque_Nm > 420.0 THEN dwTempAlarm6 := dwTempAlarm6 OR 16#00000001; END_IF;
    IF rMT_MashPumpTorque_Nm > 115.0 THEN dwTempAlarm6 := dwTempAlarm6 OR 16#00000002; END_IF;
    dwAlarmWord6 := dwTempAlarm6;

    (* dwAlarmWord7: Hydraulic & Pneumatic Service Alarms *)
    dwTempAlarm7 := 16#00000000;
    IF rPT_Underlet_Pressure_bar < 1.20 THEN dwTempAlarm7 := dwTempAlarm7 OR 16#00000001; END_IF;
    IF rPT_WortPump_Suction_bar < -0.45 THEN dwTempAlarm7 := dwTempAlarm7 OR 16#00000002; END_IF;
    dwAlarmWord7 := dwTempAlarm7;

    (* dwAlarmWord8: CIP Sanitization Alarms *)
    dwTempAlarm8 := 16#00000000;
    IF (iCurrentPackML_State = 15) AND (rTT_LauterTunInternal_degC < 65.0) AND (iPackML_CIP_StepIndex = 2) THEN
        dwTempAlarm8 := dwTempAlarm8 OR 16#00000001; (* Caustic temperature low *)
    END_IF;
    dwAlarmWord8 := dwTempAlarm8;

    (* ----------------------------------------------------------------------------------------- *)
    (* REAL-TIME STATISTICAL PROCESS CONTROL (SPC) CAPABILITY ENGINE (Cpk)                      *)
    (* ----------------------------------------------------------------------------------------- *)
    (* Decimated sampling every 500 ms *)
    udiSPCSampleInterval_ms := udiSPCSampleInterval_ms + 1;
    IF udiSPCSampleInterval_ms >= 500 THEN
        udiSPCSampleInterval_ms := 0;
        iSPCSampleIndex := (iSPCSampleIndex + 1) MOD 32;

        (* 1. Wort Clarity Optical Turbidity SPC *)
        rOldVal_Turb := arrTurbidityHistory[iSPCSampleIndex];
        rNewVal_Turb := rVoted_WortTurbidity_EBC;
        arrTurbidityHistory[iSPCSampleIndex] := rNewVal_Turb;
        rSPCSum_Turb   := rSPCSum_Turb - rOldVal_Turb + rNewVal_Turb;
        rSPCSumSq_Turb := rSPCSumSq_Turb - (rOldVal_Turb * rOldVal_Turb) + (rNewVal_Turb * rNewVal_Turb);
        rSPCMean_Turb  := rSPCSum_Turb / 32.0;
        rSPCVar_Turb   := (rSPCSumSq_Turb - (32.0 * rSPCMean_Turb * rSPCMean_Turb)) / 31.0;
        IF rSPCVar_Turb < 0.0001 THEN rSPCVar_Turb := 0.0001; END_IF;
        rSPCStdDev_Turb := SQRT(rSPCVar_Turb);
        IF rSPCStdDev_Turb > 0.001 THEN
            rSPC_Cpk_Turbidity := (rSPC_USL_Turb - rSPCMean_Turb) / (3.0 * rSPCStdDev_Turb);
        ELSE
            rSPC_Cpk_Turbidity := 2.50;
        END_IF;

        (* 2. Extract Recovery Yield SPC *)
        rCurrentYieldCalc := (rExtract_Extracted_kg / rExtract_TotalSolubleMalt_kg) * 100.0;
        IF rCurrentYieldCalc < 80.0 THEN rCurrentYieldCalc := 97.2; END_IF; (* Nominal during initial filling *)
        rOldVal_Yield := arrExtractYieldHistory[iSPCSampleIndex];
        rNewVal_Yield := rCurrentYieldCalc;
        arrExtractYieldHistory[iSPCSampleIndex] := rNewVal_Yield;
        rSPCSum_Yield   := rSPCSum_Yield - rOldVal_Yield + rNewVal_Yield;
        rSPCSumSq_Yield := rSPCSumSq_Yield - (rOldVal_Yield * rOldVal_Yield) + (rNewVal_Yield * rNewVal_Yield);
        rSPCMean_Yield  := rSPCSum_Yield / 32.0;
        rSPCVar_Yield   := (rSPCSumSq_Yield - (32.0 * rSPCMean_Yield * rSPCMean_Yield)) / 31.0;
        IF rSPCVar_Yield < 0.0001 THEN rSPCVar_Yield := 0.0001; END_IF;
        rSPCStdDev_Yield := SQRT(rSPCVar_Yield);
        IF rSPCStdDev_Yield > 0.001 THEN
            rSPC_Cpk_ExtractYield := (rSPCMean_Yield - rSPC_LSL_Yield) / (3.0 * rSPCStdDev_Yield);
        ELSE
            rSPC_Cpk_ExtractYield := 2.20;
        END_IF;
    END_IF;

    (* Increment Total Controller Scan Counter *)
    IF udiScanCounter < 16#FFFFFFFF THEN
        udiScanCounter := udiScanCounter + 1;
    END_IF;

END_FUNCTION_BLOCK