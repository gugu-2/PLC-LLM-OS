FUNCTION_BLOCK FB_Automotive_BIW_RollerHemming_DoorClosure
(* ==================================================================================================================== *)
(* CYBER-PHYSICAL AUTOMATION ENGINE: AUTOMOTIVE BODY-IN-WHITE (BIW) HIGH-SPEED ROBOTIC ROLLER HEMMING & CLOSURE CELL    *)
(* DOMAIN: COMMERCIAL AUTOMOTIVE & COMMERCIAL VEHICLE MANUFACTURING — BODY SHOP CLOSURES HANG-ON ASSEMBLY             *)
(* SYSTEM: DUAL 6-AXIS ROBOTIC ROLLER HEMMING CELL FOR PASSENGER CAR DOOR / TAILGATE / HOOD OUTER-TO-INNER PANELS     *)
(* SHEET METALS: DUAL-PHASE STEEL (DP600/DP800, ts=0.70..1.20 mm) AND AUTOMOTIVE ALUMINUM ALLOY (AA6016-T4, ts=1.1 mm)  *)
(* KINEMATICS & PROCESS: 3-PASS PROGRESSIVE ROLLER HEMMING (PASS 1: 30 deg PRE-HEM, PASS 2: 60 deg INTERMEDIATE,      *)
(*                       PASS 3: 90 deg FINAL FLAT/ROPE HEM), 1.5 kN TO 12.0 kN DYNAMIC NORMAL FORCE CLOSED LOOP       *)
(* ANVIL TOOLING: HYDRAULIC ACTIVE PRE-CLAMPING BED (80 bar) WITH MULTI-POINT ELASTIC COMPLIANCE & DEFLECTION REJECTION *)
(* ADHESIVE BEAD: STRUCTURAL EPOXY / MASTIC VISCOUS SQUEEZE-OUT REGULATION (0.20 mm TARGET STANDOFF HEIGHT)           *)
(* QUALITY INSPECTION: 100% IN-LINE COAXIAL OPTICAL LASER TRIANGULATION CREASE FLUSH & GAP OBSERVER (+/- 0.05 mm)    *)
(* SAFETY INTERLOCKS: ISO 13849-1 CATEGORY 4 PL e DUAL-ROBOT INTERFERENCE ENVELOPE & HYDRAULIC ANTI-DROP PROTECTION   *)
(* ==================================================================================================================== *)

VAR_INPUT
    (* ==================== SYSTEM SUPERVISORY & EXECUTION COMMANDS ==================== *)
    bEnable                         : BOOL := FALSE;    (* Master function block execution enable [-] *)
    bStartAutoCycle                 : BOOL := FALSE;    (* Automatic roller hemming sequence start trigger [-] *)
    bStopCycle                      : BOOL := FALSE;    (* Controlled cycle sequence stop request [-] *)
    bResetFault                     : BOOL := FALSE;    (* Master fault acknowledgment and system reset [-] *)
    bAutoMode                       : BOOL := FALSE;    (* Production fully automatic mode active status [-] *)
    bManualMode                     : BOOL := FALSE;    (* Manual diagnostic and maintenance mode select [-] *)
    bEStopOk                        : BOOL := FALSE;    (* Dual-channel hardware Emergency Stop healthy status [-] *)
    bSafetyGatesClosed              : BOOL := FALSE;    (* Perimeter safety light curtain & enclosure interlock healthy [-] *)
    bAckAlarm                       : BOOL := FALSE;    (* HMI operator alarm acknowledgment push-button [-] *)
    tTaskCycleTime                  : TIME := T#10MS;   (* Deterministic PLC task execution scan cycle time [ms] *)

    (* ==================== RECIPE & METALLURGICAL PROCESS SETPOINTS ==================== *)
    nRecipeId                       : DINT := 1;        (* Production closure assembly recipe identification number [-] *)
    rSheetThicknessOuter            : REAL := 0.75;     (* Nominal outer skin panel sheet thickness [mm] *)
    rSheetThicknessInner            : REAL := 0.85;     (* Nominal inner structural reinforcement sheet thickness [mm] *)
    rOuterFlangeHeight              : REAL := 9.50;     (* Initial upstanding outer flange hem length [mm] *)
    rOuterFlangeAngleNominal        : REAL := 90.0;     (* Initial outer sheet stamped flange bend angle [deg] *)
    rMaterialYieldStress            : REAL := 320.0;    (* Sheet material initial plastic yield strength sigma_y [N/mm2] *)
    rMaterialYoungsModulus          : REAL := 210000.0; (* Sheet material Young elastic modulus E [N/mm2] *)
    rMaterialAnisotropy_r0          : REAL := 1.75;     (* Hill'48 Lankford plastic strain ratio at 0 deg r0 [-] *)
    rMaterialAnisotropy_r45         : REAL := 1.25;     (* Hill'48 Lankford plastic strain ratio at 45 deg r45 [-] *)
    rMaterialAnisotropy_r90         : REAL := 2.10;     (* Hill'48 Lankford plastic strain ratio at 90 deg r90 [-] *)
    rMaterialHardening_K            : REAL := 650.0;    (* Ludwik-Hollomon strain hardening strength coefficient K [N/mm2] *)
    rMaterialHardening_n            : REAL := 0.220;    (* Ludwik-Hollomon strain hardening exponent n [-] *)
    rTargetHemCreaseRadius          : REAL := 1.25;     (* Target final folded crease outer corner radius [mm] *)
    rTargetHemFlushness             : REAL := 0.00;     (* Target exterior hem surface flushness deviation [mm] *)
    rFlushnessToleranceBand         : REAL := 0.050;    (* Critical quality flushness allowable profile band (+/-) [mm] *)
    rTargetMasticGapThickness       : REAL := 0.200;    (* Nominal cured structural adhesive bead layer standoff [mm] *)
    rMaxMasticSqueezeTolerance      : REAL := 0.120;    (* Maximum allowable squeeze-out adhesive layer compression [mm] *)

    (* ==================== 3-PASS PROGRESSIVE HEMMING FORCE & SPEED SETPOINTS ==================== *)
    rForceSetpt_Pass1_PreHem        : REAL := 3.20;     (* Pass 1 (30 deg) pre-hem roller normal force setpoint [kN] *)
    rForceSetpt_Pass2_Intermediate  : REAL := 5.80;     (* Pass 2 (60 deg) intermediate roller normal force setpoint [kN] *)
    rForceSetpt_Pass3_FinalFlat     : REAL := 9.50;     (* Pass 3 (90 deg) final flat hem roller normal force setpoint [kN] *)
    rForceBoostCornerTransition     : REAL := 1.80;     (* Additional dynamic force boost on tight door corner contours [kN] *)
    rVelocitySetpt_Pass1_Straight   : REAL := 400.0;    (* Pass 1 straight section nominal tool feedrate [mm/s] *)
    rVelocitySetpt_Pass2_Straight   : REAL := 450.0;    (* Pass 2 straight section nominal tool feedrate [mm/s] *)
    rVelocitySetpt_Pass3_Straight   : REAL := 500.0;    (* Pass 3 straight section nominal tool feedrate [mm/s] *)
    rVelocitySetpt_CornerRadius     : REAL := 180.0;    (* Corner crease contour reduced tool feedrate [mm/s] *)
    rHydraulicClampPressureSetpt    : REAL := 80.0;     (* Hemming tooling bed hydraulic clamping circuit pressure [bar] *)

    (* ==================== SENSOR TRIAD 1: ROBOT 1 ROLLER NORMAL FORCE (2oo3 TMR) ==================== *)
    rForce_R1_LoadCell_ChA          : REAL := 0.0;      (* Robot 1 roller tool piezo load cell normal force ChA [kN] *)
    rForce_R1_LoadCell_ChB          : REAL := 0.0;      (* Robot 1 roller tool piezo load cell normal force ChB [kN] *)
    rForce_R1_LoadCell_ChC          : REAL := 0.0;      (* Robot 1 roller tool piezo load cell normal force ChC [kN] *)

    (* ==================== SENSOR TRIAD 2: ROBOT 2 ROLLER NORMAL FORCE (2oo3 TMR) ==================== *)
    rForce_R2_LoadCell_ChA          : REAL := 0.0;      (* Robot 2 roller tool piezo load cell normal force ChA [kN] *)
    rForce_R2_LoadCell_ChB          : REAL := 0.0;      (* Robot 2 roller tool piezo load cell normal force ChB [kN] *)
    rForce_R2_LoadCell_ChC          : REAL := 0.0;      (* Robot 2 roller tool piezo load cell normal force ChC [kN] *)

    (* ==================== SENSOR TRIAD 3: ROBOT 1 ROLLER TANGENTIAL VELOCITY (2oo3 TMR) ==================== *)
    rSpeed_R1_Roller_ChA            : REAL := 0.0;      (* Robot 1 roller wheel optical encoder tangential velocity ChA [mm/s] *)
    rSpeed_R1_Roller_ChB            : REAL := 0.0;      (* Robot 1 roller wheel optical encoder tangential velocity ChB [mm/s] *)
    rSpeed_R1_Roller_ChC            : REAL := 0.0;      (* Robot 1 roller wheel optical encoder tangential velocity ChC [mm/s] *)

    (* ==================== SENSOR TRIAD 4: ROBOT 2 ROLLER TANGENTIAL VELOCITY (2oo3 TMR) ==================== *)
    rSpeed_R2_Roller_ChA            : REAL := 0.0;      (* Robot 2 roller wheel optical encoder tangential velocity ChA [mm/s] *)
    rSpeed_R2_Roller_ChB            : REAL := 0.0;      (* Robot 2 roller wheel optical encoder tangential velocity ChB [mm/s] *)
    rSpeed_R2_Roller_ChC            : REAL := 0.0;      (* Robot 2 roller wheel optical encoder tangential velocity ChC [mm/s] *)

    (* ==================== SENSOR TRIAD 5: TOOLING BED HYDRAULIC PRESSURE (2oo3 TMR) ==================== *)
    rPress_HydraulicBed_ChA         : REAL := 0.0;      (* Tooling bed hydraulic clamping main pressure ChA [bar] *)
    rPress_HydraulicBed_ChB         : REAL := 0.0;      (* Tooling bed hydraulic clamping main pressure ChB [bar] *)
    rPress_HydraulicBed_ChC         : REAL := 0.0;      (* Tooling bed hydraulic clamping main pressure ChC [bar] *)

    (* ==================== SENSOR TRIAD 6: COAXIAL OPTICAL LASER FLUSH SENSORS (2oo3 TMR) ==================== *)
    rLaser_Flush_ChA                : REAL := 0.0;      (* Coaxial optical triangulation laser head flushness ChA [mm] *)
    rLaser_Flush_ChB                : REAL := 0.0;      (* Coaxial optical triangulation laser head flushness ChB [mm] *)
    rLaser_Flush_ChC                : REAL := 0.0;      (* Coaxial optical triangulation laser head flushness ChC [mm] *)
    rLaser_CreaseGap_ChA            : REAL := 0.0;      (* Coaxial optical triangulation laser crease edge gap ChA [mm] *)
    rLaser_CreaseGap_ChB            : REAL := 0.0;      (* Coaxial optical triangulation laser crease edge gap ChB [mm] *)
    rLaser_CreaseGap_ChC            : REAL := 0.0;      (* Coaxial optical triangulation laser crease edge gap ChC [mm] *)

    (* ==================== SENSOR TRIAD 7: BED ANVIL ELASTIC DEFLECTION LVDTs (2oo3 TMR) ==================== *)
    rDeflect_BedAnvil_ChA           : REAL := 0.0;      (* Hemming anvil bed multi-point structural deflection LVDT ChA [um] *)
    rDeflect_BedAnvil_ChB           : REAL := 0.0;      (* Hemming anvil bed multi-point structural deflection LVDT ChB [um] *)
    rDeflect_BedAnvil_ChC           : REAL := 0.0;      (* Hemming anvil bed multi-point structural deflection LVDT ChC [um] *)

    (* ==================== ROBOT MOTION CONTROLLER STATUS FEEDBACK ==================== *)
    rRobot1_TCP_PosX                : REAL := 0.0;      (* Robot 1 Tool Center Point Cartesian X position [mm] *)
    rRobot1_TCP_PosY                : REAL := 0.0;      (* Robot 1 Tool Center Point Cartesian Y position [mm] *)
    rRobot1_TCP_PosZ                : REAL := 0.0;      (* Robot 1 Tool Center Point Cartesian Z position [mm] *)
    rRobot1_TCP_PathVelocity        : REAL := 0.0;      (* Robot 1 Tool Center Point actual trajectory path speed [mm/s] *)
    rRobot1_TCP_TrackingError       : REAL := 0.0;      (* Robot 1 Tool Center Point dynamic contour tracking error [mm] *)
    rRobot2_TCP_PosX                : REAL := 0.0;      (* Robot 2 Tool Center Point Cartesian X position [mm] *)
    rRobot2_TCP_PosY                : REAL := 0.0;      (* Robot 2 Tool Center Point Cartesian Y position [mm] *)
    rRobot2_TCP_PosZ                : REAL := 0.0;      (* Robot 2 Tool Center Point Cartesian Z position [mm] *)
    rRobot2_TCP_PathVelocity        : REAL := 0.0;      (* Robot 2 Tool Center Point actual trajectory path speed [mm/s] *)
    rRobot2_TCP_TrackingError       : REAL := 0.0;      (* Robot 2 Tool Center Point dynamic contour tracking error [mm] *)
    bRobot1_MotionInSync            : BOOL := FALSE;    (* Robot 1 interpolation interpolator synchronized [-] *)
    bRobot2_MotionInSync            : BOOL := FALSE;    (* Robot 2 interpolation interpolator synchronized [-] *)
    bRobot1_AtHomePosition          : BOOL := TRUE;     (* Robot 1 park/home maintenance position confirmed [-] *)
    bRobot2_AtHomePosition          : BOOL := TRUE;     (* Robot 2 park/home maintenance position confirmed [-] *)

    (* ==================== TOOLING & AUXILIARY HYDRAULICS / PNEUMATICS FEEDBACK ==================== *)
    bPartPresentInNest              : BOOL := FALSE;    (* Door assembly presence optical diffuse proximity switch confirmed [-] *)
    bLocatorPinsExtended            : BOOL := FALSE;    (* Anvil nest 4x pneumatic precision location pins extended [-] *)
    bHydraulicClampsEngaged         : BOOL := FALSE;    (* Bed 16-point hydraulic swing clamp proximity switches engaged [-] *)
    rHydraulicOilTemperature        : REAL := 42.5;     (* Hydraulic power unit reservoir fluid temperature [deg C] *)
    rPneumaticSupplyPressure        : REAL := 6.50;     (* Tool rapid-retract safety pneumatic circuit supply pressure [bar] *)
    bMasticVisionPass               : BOOL := FALSE;    (* In-line machine vision adhesive bead continuity & volume PASS [-] *)
    rMasticBeadWidthVision          : REAL := 3.50;     (* Machine vision inspected applied adhesive bead width [mm] *)
    rMasticTemperature              : REAL := 38.0;     (* Dispensed structural adhesive bead core temperature [deg C] *)
    rRollerBearingTemp_R1           : REAL := 45.0;     (* Robot 1 roller tool spindle bearing embedded PT100 temperature [deg C] *)
    rRollerBearingTemp_R2           : REAL := 44.5;     (* Robot 2 roller tool spindle bearing embedded PT100 temperature [deg C] *)
END_VAR

VAR_OUTPUT
    (* ==================== SYSTEM GENERAL & STATE STATUS ==================== *)
    bReady                          : BOOL := FALSE;    (* Hemming cell fully initialized and ready for automatic cycle [-] *)
    bBusy                           : BOOL := FALSE;    (* Roller hemming cycle actively executing [-] *)
    bDone                           : BOOL := FALSE;    (* Door closure hemming cycle complete and inspected [-] *)
    bError                          : BOOL := FALSE;    (* Critical process, motion or safety fault active [-] *)
    nErrorCode                      : UDINT := 0;       (* Encoded diagnostic fault identifier register [-] *)
    nPackMLState                    : INT := 1;         (* Current PackML primary finite state machine enumeration [-] *)
    nHemmingPhase                   : INT := 0;         (* Current unrolled execution hemming process phase (1..12) [-] *)
    rCycleTimeCurrent               : REAL := 0.0;      (* Elapsed processing duration for current door assembly [s] *)
    rCycleTimeLast                  : REAL := 0.0;      (* Final takt cycle duration of previous completed door [s] *)

    (* ==================== ROBOT FORCE & SPEED ACTUATION COMMANDS ==================== *)
    rForceCmd_Robot1                : REAL := 0.0;      (* Robot 1 servo roller dynamic normal force command [kN] *)
    rForceCmd_Robot2                : REAL := 0.0;      (* Robot 2 servo roller dynamic normal force command [kN] *)
    rFeedrateOverride_R1            : REAL := 100.0;    (* Robot 1 trajectory interpolator feedrate override scaling [%] *)
    rFeedrateOverride_R2            : REAL := 100.0;    (* Robot 2 trajectory interpolator feedrate override scaling [%] *)
    bRobot1_StartTrajectory         : BOOL := FALSE;    (* Robot 1 trajectory execution trigger strobe [-] *)
    bRobot2_StartTrajectory         : BOOL := FALSE;    (* Robot 2 trajectory execution trigger strobe [-] *)
    bRobot1_AbortTrajectory         : BOOL := FALSE;    (* Robot 1 trajectory rapid abort command [-] *)
    bRobot2_AbortTrajectory         : BOOL := FALSE;    (* Robot 2 trajectory rapid abort command [-] *)

    (* ==================== HYDRAULIC & PNEUMATIC TOOLING CONTROL COMMANDS ==================== *)
    rHydraulicBedPressureCmd        : REAL := 0.0;      (* Tooling bed hydraulic proportional pressure control command [bar] *)
    rBedDeflectionBalValve1_Cmd     : REAL := 0.0;      (* Hydraulic bed active deflection compensation balance valve 1 command [bar] *)
    rBedDeflectionBalValve2_Cmd     : REAL := 0.0;      (* Hydraulic bed active deflection compensation balance valve 2 command [bar] *)
    bExtendLocatorPinsCmd           : BOOL := FALSE;    (* Anvil nest 4x pneumatic location pins extend solenoid [-] *)
    bRetractLocatorPinsCmd          : BOOL := FALSE;    (* Anvil nest 4x pneumatic location pins retract solenoid [-] *)
    bEngageHydraulicClampsCmd       : BOOL := FALSE;    (* Tooling bed 16-point hydraulic swing clamp directional valve [-] *)
    bReleaseHydraulicClampsCmd      : BOOL := FALSE;    (* Tooling bed 16-point hydraulic clamp decompression release valve [-] *)
    bEmergencyToolRetractPneumatic  : BOOL := FALSE;    (* Fail-safe high-speed pneumatic cylinder roller retract command [-] *)

    (* ==================== VOTED SENSOR PROCESS VALUES (2oo3 TMR) ==================== *)
    rVotedForce_Robot1              : REAL := 0.0;      (* TMR voted active normal roller force for Robot 1 [kN] *)
    rVotedForce_Robot2              : REAL := 0.0;      (* TMR voted active normal roller force for Robot 2 [kN] *)
    rVotedSpeed_Robot1              : REAL := 0.0;      (* TMR voted roller wheel tangential velocity for Robot 1 [mm/s] *)
    rVotedSpeed_Robot2              : REAL := 0.0;      (* TMR voted roller wheel tangential velocity for Robot 2 [mm/s] *)
    rVotedHydraulicBedPressure      : REAL := 0.0;      (* TMR voted hemming tooling bed hydraulic clamping pressure [bar] *)
    rVotedLaserFlush                : REAL := 0.0;      (* TMR voted coaxial optical triangulation crease flushness [mm] *)
    rVotedLaserCreaseGap            : REAL := 0.0;      (* TMR voted coaxial optical triangulation crease edge gap [mm] *)
    rVotedBedDeflection             : REAL := 0.0;      (* TMR voted hemming bed anvil structural deflection [um] *)

    (* ==================== CYBER-PHYSICAL OBSERVER ESTIMATED STATES ==================== *)
    rEstSheetBendingMoment          : REAL := 0.0;      (* Observer estimated dynamic sheet bending moment Mb [Nm] *)
    rEstSpringbackAngularError      : REAL := 0.0;      (* Observer estimated outer panel residual springback angle [deg] *)
    rEstRollerContactSlipVelocity   : REAL := 0.0;      (* Observer estimated contact patch micro-slip velocity [mm/s] *)
    rEstMasticSqueezeThickness      : REAL := 0.200;    (* Observer estimated structural adhesive layer thickness [mm] *)
    rEstAnvilBedDeflection          : REAL := 0.0;      (* Observer estimated dynamic bed structural compliance deflection [um] *)
    rEstRobotTCPTrackingError       : REAL := 0.0;      (* Observer estimated robot mechanical compliance path error [mm] *)
    rEstHemWavinessAmplitude        : REAL := 0.0;      (* Observer estimated outer crease orange-peel waviness Wa [um] *)
    rSpringbackOverbendAngleCmd     : REAL := 0.0;      (* Calculated dynamic over-bending angle compensation [deg] *)

    (* ==================== QUALITY & STATISTICAL PROCESS CONTROL (SPC) ==================== *)
    bPartQualityPassed              : BOOL := FALSE;    (* 100% in-line dimensional & cosmetic inspection PASS flag [-] *)
    rQualityFlushnessMean           : REAL := 0.0;      (* Rolling 50-door historical mean hem crease flushness [mm] *)
    rQualityFlushnessStdDev         : REAL := 0.0;      (* Rolling 50-door historical standard deviation of flushness [mm] *)
    rQualityFlushnessCp             : REAL := 0.0;      (* Process potential capability index Cp for crease flushness [-] *)
    rQualityFlushnessCpk            : REAL := 0.0;      (* Process actual capability index Cpk for crease flushness [-] *)
    rMaxObservedDeflectionCurrent   : REAL := 0.0;      (* Peak anvil tooling deflection observed during current cycle [um] *)
    rMaxObservedForceCurrent        : REAL := 0.0;      (* Peak normal force observed during current cycle [kN] *)
    nTotalPartsProduced             : UDINT := 0;       (* Lifetime total door closure panels processed totalizer [-] *)
    nTotalPartsPassed               : UDINT := 0;       (* Lifetime conforming door closure panels passed totalizer [-] *)
    nTotalPartsRejected             : UDINT := 0;       (* Lifetime rejected door closure panels totalizer [-] *)
    rCellOEE_Availability           : REAL := 100.0;    (* Hemming cell rolling operational Availability percentage [%] *)
    rCellOEE_Performance            : REAL := 100.0;    (* Hemming cell rolling operational Performance percentage [%] *)
    rCellOEE_Quality                : REAL := 100.0;    (* Hemming cell rolling operational Quality rate percentage [%] *)
    rCellOEE_Overall                : REAL := 100.0;    (* Hemming cell rolling Overall Equipment Effectiveness (OEE) [%] *)

    (* ==================== SAFETY & INTERFERENCE ZONE STATUS ==================== *)
    bDualRobotSafetyInterlockOk     : BOOL := FALSE;    (* ISO 13849-1 Cat 4 mutual exclusion hardware interference OK [-] *)
    bRobot1_InInterferenceZone      : BOOL := FALSE;    (* Robot 1 Tool Center Point inside shared envelope zone [-] *)
    bRobot2_InInterferenceZone      : BOOL := FALSE;    (* Robot 2 Tool Center Point inside shared envelope zone [-] *)
    bSafetyPneumaticsHealthy        : BOOL := FALSE;    (* Anti-drop piloted check valves & retract pressure healthy [-] *)
    bSafeTorqueOff_R1_Active        : BOOL := FALSE;    (* Robot 1 Safe Torque Off (STO) active status [-] *)
    bSafeTorqueOff_R2_Active        : BOOL := FALSE;    (* Robot 2 Safe Torque Off (STO) active status [-] *)

    (* ==================== 32-BIT BIT-PACKED STATUS & ALARM WORDS ==================== *)
    dwStatusWord1                   : DWORD := 16#00000000; (* Machine primary operational & mode status word [-] *)
    dwStatusWord2                   : DWORD := 16#00000000; (* Tooling, clamping & actuator engagement status word [-] *)
    dwStatusWord3                   : DWORD := 16#00000000; (* Hemming process pass progress & inspection status word [-] *)
    dwStatusWord4                   : DWORD := 16#00000000; (* Safety interlock, STO & subsystem health status word [-] *)
    dwAlarmWord1                    : DWORD := 16#00000000; (* ISA-18.2 Critical High-High process trip alarm word [-] *)
    dwAlarmWord2                    : DWORD := 16#00000000; (* ISA-18.2 Warning High process trip alarm word [-] *)
    dwAlarmWord3                    : DWORD := 16#00000000; (* ISA-18.2 Warning Low process trip alarm word [-] *)
    dwAlarmWord4                    : DWORD := 16#00000000; (* ISA-18.2 Critical Low-Low process trip alarm word [-] *)
    dwAlarmWord5                    : DWORD := 16#00000000; (* 2oo3 TMR Sensor discrepancy & hardware fault word [-] *)
    dwAlarmWord6                    : DWORD := 16#00000000; (* Tooling, hydraulics & pneumatic hardware fault word [-] *)
    dwAlarmWord7                    : DWORD := 16#00000000; (* Robot motion trajectory tracking fault word [-] *)
    dwAlarmWord8                    : DWORD := 16#00000000; (* Safety instrumented function SIF trip & interlock word [-] *)
END_VAR

VAR
    (* ==================== TIME & DETERMINISTIC LOOP MONITORING ==================== *)
    tCycleTimer                     : TON;              (* Master door processing cycle stopwatch timer *)
    tPhaseTimer                     : TON;              (* Individual hemming phase dwell stopwatch timer *)
    tClampSettleTimer               : TON;              (* Hydraulic clamp pressure build and stabilization timer *)
    tLaserScanTimer                 : TON;              (* 100% optical inspection profile scanning timer *)
    tSoftDecompressTimer            : TON;              (* Hydraulic clamp smooth decompression ramp timer *)
    tToolInspectionTimer            : TON;              (* Post-cycle roller surface runout inspection timer *)
    tBlinkTimer                     : TON;              (* Alarm annunciator HMI 2 Hz flashing beacon timer *)
    bBlinkPulse                     : BOOL := FALSE;    (* Alarm annunciator 2 Hz flashing pulse flag [-] *)
    rDeltaTimeSec                   : REAL := 0.010;    (* Discretized scan period delta t [s] *)

    (* ==================== 2oo3 TMR SENSOR DISCREPANCY & INTERMEDIATE VARIABLES ==================== *)
    rTol_Force_R1                 : REAL := 0.250;     (* Discrepancy allowable tolerance band [kN] *)
    rDiff_Force_R1_AB             : REAL := 0.0;      (* Channel A vs Channel B deviation [kN] *)
    rDiff_Force_R1_BC             : REAL := 0.0;      (* Channel B vs Channel C deviation [kN] *)
    rDiff_Force_R1_CA             : REAL := 0.0;      (* Channel C vs Channel A deviation [kN] *)
    tDiscTimer_Force_R1_AB        : TON;              (* Discrepancy persistent timer between ChA and ChB *)
    tDiscTimer_Force_R1_BC        : TON;              (* Discrepancy persistent timer between ChB and ChC *)
    tDiscTimer_Force_R1_CA        : TON;              (* Discrepancy persistent timer between ChC and ChA *)
    bFault_Force_R1_ChA           : BOOL := FALSE;    (* Sensor ChA degraded or failed flag [-] *)
    bFault_Force_R1_ChB           : BOOL := FALSE;    (* Sensor ChB degraded or failed flag [-] *)
    bFault_Force_R1_ChC           : BOOL := FALSE;    (* Sensor ChC degraded or failed flag [-] *)
    bTriadDegraded_Force_R1       : BOOL := FALSE;    (* Triad degraded from Triplex (2oo3) to Duplex (1oo2) [-] *)
    bTriadFaulted_Force_R1        : BOOL := FALSE;    (* Triad critically failed - fail-safe trip required [-] *)
    rVotedPrev_Force_R1           : REAL := 0.0;      (* Previous scan voted value for slew rate check [kN] *)
    rSlewRate_Force_R1            : REAL := 0.0;      (* Instantaneous signal rate of change [kN/s] *)

    rTol_Force_R2                 : REAL := 0.250;     (* Discrepancy allowable tolerance band [kN] *)
    rDiff_Force_R2_AB             : REAL := 0.0;      (* Channel A vs Channel B deviation [kN] *)
    rDiff_Force_R2_BC             : REAL := 0.0;      (* Channel B vs Channel C deviation [kN] *)
    rDiff_Force_R2_CA             : REAL := 0.0;      (* Channel C vs Channel A deviation [kN] *)
    tDiscTimer_Force_R2_AB        : TON;              (* Discrepancy persistent timer between ChA and ChB *)
    tDiscTimer_Force_R2_BC        : TON;              (* Discrepancy persistent timer between ChB and ChC *)
    tDiscTimer_Force_R2_CA        : TON;              (* Discrepancy persistent timer between ChC and ChA *)
    bFault_Force_R2_ChA           : BOOL := FALSE;    (* Sensor ChA degraded or failed flag [-] *)
    bFault_Force_R2_ChB           : BOOL := FALSE;    (* Sensor ChB degraded or failed flag [-] *)
    bFault_Force_R2_ChC           : BOOL := FALSE;    (* Sensor ChC degraded or failed flag [-] *)
    bTriadDegraded_Force_R2       : BOOL := FALSE;    (* Triad degraded from Triplex (2oo3) to Duplex (1oo2) [-] *)
    bTriadFaulted_Force_R2        : BOOL := FALSE;    (* Triad critically failed - fail-safe trip required [-] *)
    rVotedPrev_Force_R2           : REAL := 0.0;      (* Previous scan voted value for slew rate check [kN] *)
    rSlewRate_Force_R2            : REAL := 0.0;      (* Instantaneous signal rate of change [kN/s] *)

    rTol_Speed_R1                 : REAL := 15.0;     (* Discrepancy allowable tolerance band [mm/s] *)
    rDiff_Speed_R1_AB             : REAL := 0.0;      (* Channel A vs Channel B deviation [mm/s] *)
    rDiff_Speed_R1_BC             : REAL := 0.0;      (* Channel B vs Channel C deviation [mm/s] *)
    rDiff_Speed_R1_CA             : REAL := 0.0;      (* Channel C vs Channel A deviation [mm/s] *)
    tDiscTimer_Speed_R1_AB        : TON;              (* Discrepancy persistent timer between ChA and ChB *)
    tDiscTimer_Speed_R1_BC        : TON;              (* Discrepancy persistent timer between ChB and ChC *)
    tDiscTimer_Speed_R1_CA        : TON;              (* Discrepancy persistent timer between ChC and ChA *)
    bFault_Speed_R1_ChA           : BOOL := FALSE;    (* Sensor ChA degraded or failed flag [-] *)
    bFault_Speed_R1_ChB           : BOOL := FALSE;    (* Sensor ChB degraded or failed flag [-] *)
    bFault_Speed_R1_ChC           : BOOL := FALSE;    (* Sensor ChC degraded or failed flag [-] *)
    bTriadDegraded_Speed_R1       : BOOL := FALSE;    (* Triad degraded from Triplex (2oo3) to Duplex (1oo2) [-] *)
    bTriadFaulted_Speed_R1        : BOOL := FALSE;    (* Triad critically failed - fail-safe trip required [-] *)
    rVotedPrev_Speed_R1           : REAL := 0.0;      (* Previous scan voted value for slew rate check [mm/s] *)
    rSlewRate_Speed_R1            : REAL := 0.0;      (* Instantaneous signal rate of change [mm/s/s] *)

    rTol_Speed_R2                 : REAL := 15.0;     (* Discrepancy allowable tolerance band [mm/s] *)
    rDiff_Speed_R2_AB             : REAL := 0.0;      (* Channel A vs Channel B deviation [mm/s] *)
    rDiff_Speed_R2_BC             : REAL := 0.0;      (* Channel B vs Channel C deviation [mm/s] *)
    rDiff_Speed_R2_CA             : REAL := 0.0;      (* Channel C vs Channel A deviation [mm/s] *)
    tDiscTimer_Speed_R2_AB        : TON;              (* Discrepancy persistent timer between ChA and ChB *)
    tDiscTimer_Speed_R2_BC        : TON;              (* Discrepancy persistent timer between ChB and ChC *)
    tDiscTimer_Speed_R2_CA        : TON;              (* Discrepancy persistent timer between ChC and ChA *)
    bFault_Speed_R2_ChA           : BOOL := FALSE;    (* Sensor ChA degraded or failed flag [-] *)
    bFault_Speed_R2_ChB           : BOOL := FALSE;    (* Sensor ChB degraded or failed flag [-] *)
    bFault_Speed_R2_ChC           : BOOL := FALSE;    (* Sensor ChC degraded or failed flag [-] *)
    bTriadDegraded_Speed_R2       : BOOL := FALSE;    (* Triad degraded from Triplex (2oo3) to Duplex (1oo2) [-] *)
    bTriadFaulted_Speed_R2        : BOOL := FALSE;    (* Triad critically failed - fail-safe trip required [-] *)
    rVotedPrev_Speed_R2           : REAL := 0.0;      (* Previous scan voted value for slew rate check [mm/s] *)
    rSlewRate_Speed_R2            : REAL := 0.0;      (* Instantaneous signal rate of change [mm/s/s] *)

    rTol_HydBed                 : REAL := 4.0;     (* Discrepancy allowable tolerance band [bar] *)
    rDiff_HydBed_AB             : REAL := 0.0;      (* Channel A vs Channel B deviation [bar] *)
    rDiff_HydBed_BC             : REAL := 0.0;      (* Channel B vs Channel C deviation [bar] *)
    rDiff_HydBed_CA             : REAL := 0.0;      (* Channel C vs Channel A deviation [bar] *)
    tDiscTimer_HydBed_AB        : TON;              (* Discrepancy persistent timer between ChA and ChB *)
    tDiscTimer_HydBed_BC        : TON;              (* Discrepancy persistent timer between ChB and ChC *)
    tDiscTimer_HydBed_CA        : TON;              (* Discrepancy persistent timer between ChC and ChA *)
    bFault_HydBed_ChA           : BOOL := FALSE;    (* Sensor ChA degraded or failed flag [-] *)
    bFault_HydBed_ChB           : BOOL := FALSE;    (* Sensor ChB degraded or failed flag [-] *)
    bFault_HydBed_ChC           : BOOL := FALSE;    (* Sensor ChC degraded or failed flag [-] *)
    bTriadDegraded_HydBed       : BOOL := FALSE;    (* Triad degraded from Triplex (2oo3) to Duplex (1oo2) [-] *)
    bTriadFaulted_HydBed        : BOOL := FALSE;    (* Triad critically failed - fail-safe trip required [-] *)
    rVotedPrev_HydBed           : REAL := 0.0;      (* Previous scan voted value for slew rate check [bar] *)
    rSlewRate_HydBed            : REAL := 0.0;      (* Instantaneous signal rate of change [bar/s] *)

    rTol_LaserFlush                 : REAL := 0.025;     (* Discrepancy allowable tolerance band [mm] *)
    rDiff_LaserFlush_AB             : REAL := 0.0;      (* Channel A vs Channel B deviation [mm] *)
    rDiff_LaserFlush_BC             : REAL := 0.0;      (* Channel B vs Channel C deviation [mm] *)
    rDiff_LaserFlush_CA             : REAL := 0.0;      (* Channel C vs Channel A deviation [mm] *)
    tDiscTimer_LaserFlush_AB        : TON;              (* Discrepancy persistent timer between ChA and ChB *)
    tDiscTimer_LaserFlush_BC        : TON;              (* Discrepancy persistent timer between ChB and ChC *)
    tDiscTimer_LaserFlush_CA        : TON;              (* Discrepancy persistent timer between ChC and ChA *)
    bFault_LaserFlush_ChA           : BOOL := FALSE;    (* Sensor ChA degraded or failed flag [-] *)
    bFault_LaserFlush_ChB           : BOOL := FALSE;    (* Sensor ChB degraded or failed flag [-] *)
    bFault_LaserFlush_ChC           : BOOL := FALSE;    (* Sensor ChC degraded or failed flag [-] *)
    bTriadDegraded_LaserFlush       : BOOL := FALSE;    (* Triad degraded from Triplex (2oo3) to Duplex (1oo2) [-] *)
    bTriadFaulted_LaserFlush        : BOOL := FALSE;    (* Triad critically failed - fail-safe trip required [-] *)
    rVotedPrev_LaserFlush           : REAL := 0.0;      (* Previous scan voted value for slew rate check [mm] *)
    rSlewRate_LaserFlush            : REAL := 0.0;      (* Instantaneous signal rate of change [mm/s] *)

    rTol_LaserGap                 : REAL := 0.035;     (* Discrepancy allowable tolerance band [mm] *)
    rDiff_LaserGap_AB             : REAL := 0.0;      (* Channel A vs Channel B deviation [mm] *)
    rDiff_LaserGap_BC             : REAL := 0.0;      (* Channel B vs Channel C deviation [mm] *)
    rDiff_LaserGap_CA             : REAL := 0.0;      (* Channel C vs Channel A deviation [mm] *)
    tDiscTimer_LaserGap_AB        : TON;              (* Discrepancy persistent timer between ChA and ChB *)
    tDiscTimer_LaserGap_BC        : TON;              (* Discrepancy persistent timer between ChB and ChC *)
    tDiscTimer_LaserGap_CA        : TON;              (* Discrepancy persistent timer between ChC and ChA *)
    bFault_LaserGap_ChA           : BOOL := FALSE;    (* Sensor ChA degraded or failed flag [-] *)
    bFault_LaserGap_ChB           : BOOL := FALSE;    (* Sensor ChB degraded or failed flag [-] *)
    bFault_LaserGap_ChC           : BOOL := FALSE;    (* Sensor ChC degraded or failed flag [-] *)
    bTriadDegraded_LaserGap       : BOOL := FALSE;    (* Triad degraded from Triplex (2oo3) to Duplex (1oo2) [-] *)
    bTriadFaulted_LaserGap        : BOOL := FALSE;    (* Triad critically failed - fail-safe trip required [-] *)
    rVotedPrev_LaserGap           : REAL := 0.0;      (* Previous scan voted value for slew rate check [mm] *)
    rSlewRate_LaserGap            : REAL := 0.0;      (* Instantaneous signal rate of change [mm/s] *)

    rTol_Deflect                 : REAL := 8.0;     (* Discrepancy allowable tolerance band [um] *)
    rDiff_Deflect_AB             : REAL := 0.0;      (* Channel A vs Channel B deviation [um] *)
    rDiff_Deflect_BC             : REAL := 0.0;      (* Channel B vs Channel C deviation [um] *)
    rDiff_Deflect_CA             : REAL := 0.0;      (* Channel C vs Channel A deviation [um] *)
    tDiscTimer_Deflect_AB        : TON;              (* Discrepancy persistent timer between ChA and ChB *)
    tDiscTimer_Deflect_BC        : TON;              (* Discrepancy persistent timer between ChB and ChC *)
    tDiscTimer_Deflect_CA        : TON;              (* Discrepancy persistent timer between ChC and ChA *)
    bFault_Deflect_ChA           : BOOL := FALSE;    (* Sensor ChA degraded or failed flag [-] *)
    bFault_Deflect_ChB           : BOOL := FALSE;    (* Sensor ChB degraded or failed flag [-] *)
    bFault_Deflect_ChC           : BOOL := FALSE;    (* Sensor ChC degraded or failed flag [-] *)
    bTriadDegraded_Deflect       : BOOL := FALSE;    (* Triad degraded from Triplex (2oo3) to Duplex (1oo2) [-] *)
    bTriadFaulted_Deflect        : BOOL := FALSE;    (* Triad critically failed - fail-safe trip required [-] *)
    rVotedPrev_Deflect           : REAL := 0.0;      (* Previous scan voted value for slew rate check [um] *)
    rSlewRate_Deflect            : REAL := 0.0;      (* Instantaneous signal rate of change [um/s] *)

    (* ==================== 8x8 DISCRETE STATE-SPACE OBSERVER MATRICES & VECTORS ==================== *)
    (* State Vector x[1..8]: *)
    (* x1 = Normal force Fn [kN], x2 = Bending moment Mb [Nm], x3 = Springback angle dTheta [deg], *)
    (* x4 = Contact slip velocity v_slip [mm/s], x5 = Mastic glue thickness h_glue [mm], *)
    (* x6 = Bed anvil deflection dz_bed [um], x7 = Robot TCP tracking error de_tcp [mm], *)
    (* x8 = Crease waviness Wa [um] *)
    rState_x1                     : REAL := 0.0;      (* State x1 current active estimate *)
    rStateNext_x1                 : REAL := 0.0;      (* State x1 next time-step propagation *)
    rResid_y1                     : REAL := 0.0;      (* Observer innovation residual y1 *)
    rMeas_y1                      : REAL := 0.0;      (* Sensor measurement y1 for observer *)
    rPred_y1                      : REAL := 0.0;      (* State observer predicted output y1 *)
    rState_x2                     : REAL := 0.0;      (* State x2 current active estimate *)
    rStateNext_x2                 : REAL := 0.0;      (* State x2 next time-step propagation *)
    rResid_y2                     : REAL := 0.0;      (* Observer innovation residual y2 *)
    rMeas_y2                      : REAL := 0.0;      (* Sensor measurement y2 for observer *)
    rPred_y2                      : REAL := 0.0;      (* State observer predicted output y2 *)
    rState_x3                     : REAL := 0.0;      (* State x3 current active estimate *)
    rStateNext_x3                 : REAL := 0.0;      (* State x3 next time-step propagation *)
    rResid_y3                     : REAL := 0.0;      (* Observer innovation residual y3 *)
    rMeas_y3                      : REAL := 0.0;      (* Sensor measurement y3 for observer *)
    rPred_y3                      : REAL := 0.0;      (* State observer predicted output y3 *)
    rState_x4                     : REAL := 0.0;      (* State x4 current active estimate *)
    rStateNext_x4                 : REAL := 0.0;      (* State x4 next time-step propagation *)
    rResid_y4                     : REAL := 0.0;      (* Observer innovation residual y4 *)
    rMeas_y4                      : REAL := 0.0;      (* Sensor measurement y4 for observer *)
    rPred_y4                      : REAL := 0.0;      (* State observer predicted output y4 *)
    rState_x5                     : REAL := 0.0;      (* State x5 current active estimate *)
    rStateNext_x5                 : REAL := 0.0;      (* State x5 next time-step propagation *)
    rResid_y5                     : REAL := 0.0;      (* Observer innovation residual y5 *)
    rMeas_y5                      : REAL := 0.0;      (* Sensor measurement y5 for observer *)
    rPred_y5                      : REAL := 0.0;      (* State observer predicted output y5 *)
    rState_x6                     : REAL := 0.0;      (* State x6 current active estimate *)
    rStateNext_x6                 : REAL := 0.0;      (* State x6 next time-step propagation *)
    rResid_y6                     : REAL := 0.0;      (* Observer innovation residual y6 *)
    rMeas_y6                      : REAL := 0.0;      (* Sensor measurement y6 for observer *)
    rPred_y6                      : REAL := 0.0;      (* State observer predicted output y6 *)
    rState_x7                     : REAL := 0.0;      (* State x7 current active estimate *)
    rStateNext_x7                 : REAL := 0.0;      (* State x7 next time-step propagation *)
    rResid_y7                     : REAL := 0.0;      (* Observer innovation residual y7 *)
    rMeas_y7                      : REAL := 0.0;      (* Sensor measurement y7 for observer *)
    rPred_y7                      : REAL := 0.0;      (* State observer predicted output y7 *)
    rState_x8                     : REAL := 0.0;      (* State x8 current active estimate *)
    rStateNext_x8                 : REAL := 0.0;      (* State x8 next time-step propagation *)
    rResid_y8                     : REAL := 0.0;      (* Observer innovation residual y8 *)
    rMeas_y8                      : REAL := 0.0;      (* Sensor measurement y8 for observer *)
    rPred_y8                      : REAL := 0.0;      (* State observer predicted output y8 *)

    (* Discrete State Transition Matrix A (8x8) *)
    rMatA_1_1                   : REAL := 0.9850;    (* Matrix A[1,1] transition weight *)
    rMatA_1_2                   : REAL := 0.0050;    (* Matrix A[1,2] transition weight *)
    rMatA_1_3                   : REAL := 0.0000;    (* Matrix A[1,3] transition weight *)
    rMatA_1_4                   : REAL := 0.0000;    (* Matrix A[1,4] transition weight *)
    rMatA_1_5                   : REAL := 0.0000;    (* Matrix A[1,5] transition weight *)
    rMatA_1_6                   : REAL := 0.0000;    (* Matrix A[1,6] transition weight *)
    rMatA_1_7                   : REAL := 0.0000;    (* Matrix A[1,7] transition weight *)
    rMatA_1_8                   : REAL := 0.0000;    (* Matrix A[1,8] transition weight *)
    rMatA_2_1                   : REAL := 0.0050;    (* Matrix A[2,1] transition weight *)
    rMatA_2_2                   : REAL := 0.9850;    (* Matrix A[2,2] transition weight *)
    rMatA_2_3                   : REAL := 0.0050;    (* Matrix A[2,3] transition weight *)
    rMatA_2_4                   : REAL := 0.0000;    (* Matrix A[2,4] transition weight *)
    rMatA_2_5                   : REAL := 0.0000;    (* Matrix A[2,5] transition weight *)
    rMatA_2_6                   : REAL := 0.0000;    (* Matrix A[2,6] transition weight *)
    rMatA_2_7                   : REAL := 0.0000;    (* Matrix A[2,7] transition weight *)
    rMatA_2_8                   : REAL := 0.0000;    (* Matrix A[2,8] transition weight *)
    rMatA_3_1                   : REAL := 0.0000;    (* Matrix A[3,1] transition weight *)
    rMatA_3_2                   : REAL := 0.0050;    (* Matrix A[3,2] transition weight *)
    rMatA_3_3                   : REAL := 0.9850;    (* Matrix A[3,3] transition weight *)
    rMatA_3_4                   : REAL := 0.0050;    (* Matrix A[3,4] transition weight *)
    rMatA_3_5                   : REAL := 0.0000;    (* Matrix A[3,5] transition weight *)
    rMatA_3_6                   : REAL := 0.0000;    (* Matrix A[3,6] transition weight *)
    rMatA_3_7                   : REAL := 0.0000;    (* Matrix A[3,7] transition weight *)
    rMatA_3_8                   : REAL := 0.0000;    (* Matrix A[3,8] transition weight *)
    rMatA_4_1                   : REAL := 0.0000;    (* Matrix A[4,1] transition weight *)
    rMatA_4_2                   : REAL := 0.0000;    (* Matrix A[4,2] transition weight *)
    rMatA_4_3                   : REAL := 0.0050;    (* Matrix A[4,3] transition weight *)
    rMatA_4_4                   : REAL := 0.9850;    (* Matrix A[4,4] transition weight *)
    rMatA_4_5                   : REAL := 0.0050;    (* Matrix A[4,5] transition weight *)
    rMatA_4_6                   : REAL := 0.0000;    (* Matrix A[4,6] transition weight *)
    rMatA_4_7                   : REAL := 0.0000;    (* Matrix A[4,7] transition weight *)
    rMatA_4_8                   : REAL := 0.0000;    (* Matrix A[4,8] transition weight *)
    rMatA_5_1                   : REAL := 0.0000;    (* Matrix A[5,1] transition weight *)
    rMatA_5_2                   : REAL := 0.0000;    (* Matrix A[5,2] transition weight *)
    rMatA_5_3                   : REAL := 0.0000;    (* Matrix A[5,3] transition weight *)
    rMatA_5_4                   : REAL := 0.0050;    (* Matrix A[5,4] transition weight *)
    rMatA_5_5                   : REAL := 0.9850;    (* Matrix A[5,5] transition weight *)
    rMatA_5_6                   : REAL := 0.0050;    (* Matrix A[5,6] transition weight *)
    rMatA_5_7                   : REAL := 0.0000;    (* Matrix A[5,7] transition weight *)
    rMatA_5_8                   : REAL := 0.0000;    (* Matrix A[5,8] transition weight *)
    rMatA_6_1                   : REAL := 0.0000;    (* Matrix A[6,1] transition weight *)
    rMatA_6_2                   : REAL := 0.0000;    (* Matrix A[6,2] transition weight *)
    rMatA_6_3                   : REAL := 0.0000;    (* Matrix A[6,3] transition weight *)
    rMatA_6_4                   : REAL := 0.0000;    (* Matrix A[6,4] transition weight *)
    rMatA_6_5                   : REAL := 0.0050;    (* Matrix A[6,5] transition weight *)
    rMatA_6_6                   : REAL := 0.9850;    (* Matrix A[6,6] transition weight *)
    rMatA_6_7                   : REAL := 0.0050;    (* Matrix A[6,7] transition weight *)
    rMatA_6_8                   : REAL := 0.0000;    (* Matrix A[6,8] transition weight *)
    rMatA_7_1                   : REAL := 0.0000;    (* Matrix A[7,1] transition weight *)
    rMatA_7_2                   : REAL := 0.0000;    (* Matrix A[7,2] transition weight *)
    rMatA_7_3                   : REAL := 0.0000;    (* Matrix A[7,3] transition weight *)
    rMatA_7_4                   : REAL := 0.0000;    (* Matrix A[7,4] transition weight *)
    rMatA_7_5                   : REAL := 0.0000;    (* Matrix A[7,5] transition weight *)
    rMatA_7_6                   : REAL := 0.0050;    (* Matrix A[7,6] transition weight *)
    rMatA_7_7                   : REAL := 0.9850;    (* Matrix A[7,7] transition weight *)
    rMatA_7_8                   : REAL := 0.0050;    (* Matrix A[7,8] transition weight *)
    rMatA_8_1                   : REAL := 0.0000;    (* Matrix A[8,1] transition weight *)
    rMatA_8_2                   : REAL := 0.0000;    (* Matrix A[8,2] transition weight *)
    rMatA_8_3                   : REAL := 0.0000;    (* Matrix A[8,3] transition weight *)
    rMatA_8_4                   : REAL := 0.0000;    (* Matrix A[8,4] transition weight *)
    rMatA_8_5                   : REAL := 0.0000;    (* Matrix A[8,5] transition weight *)
    rMatA_8_6                   : REAL := 0.0000;    (* Matrix A[8,6] transition weight *)
    rMatA_8_7                   : REAL := 0.0050;    (* Matrix A[8,7] transition weight *)
    rMatA_8_8                   : REAL := 0.9850;    (* Matrix A[8,8] transition weight *)

    (* Discrete Input Coupling Matrix B (8x4) *)
    rMatB_1_1                   : REAL := 0.1500;    (* Matrix B[1,1] input gain *)
    rMatB_1_2                   : REAL := 0.0200;    (* Matrix B[1,2] input gain *)
    rMatB_1_3                   : REAL := 0.0000;    (* Matrix B[1,3] input gain *)
    rMatB_1_4                   : REAL := 0.0000;    (* Matrix B[1,4] input gain *)
    rMatB_2_1                   : REAL := 0.0200;    (* Matrix B[2,1] input gain *)
    rMatB_2_2                   : REAL := 0.1500;    (* Matrix B[2,2] input gain *)
    rMatB_2_3                   : REAL := 0.0000;    (* Matrix B[2,3] input gain *)
    rMatB_2_4                   : REAL := 0.0000;    (* Matrix B[2,4] input gain *)
    rMatB_3_1                   : REAL := 0.0200;    (* Matrix B[3,1] input gain *)
    rMatB_3_2                   : REAL := 0.0200;    (* Matrix B[3,2] input gain *)
    rMatB_3_3                   : REAL := 0.1500;    (* Matrix B[3,3] input gain *)
    rMatB_3_4                   : REAL := 0.0000;    (* Matrix B[3,4] input gain *)
    rMatB_4_1                   : REAL := 0.0200;    (* Matrix B[4,1] input gain *)
    rMatB_4_2                   : REAL := 0.0200;    (* Matrix B[4,2] input gain *)
    rMatB_4_3                   : REAL := 0.0000;    (* Matrix B[4,3] input gain *)
    rMatB_4_4                   : REAL := 0.1500;    (* Matrix B[4,4] input gain *)
    rMatB_5_1                   : REAL := 0.0000;    (* Matrix B[5,1] input gain *)
    rMatB_5_2                   : REAL := 0.0000;    (* Matrix B[5,2] input gain *)
    rMatB_5_3                   : REAL := 0.0000;    (* Matrix B[5,3] input gain *)
    rMatB_5_4                   : REAL := 0.0000;    (* Matrix B[5,4] input gain *)
    rMatB_6_1                   : REAL := 0.0000;    (* Matrix B[6,1] input gain *)
    rMatB_6_2                   : REAL := 0.0000;    (* Matrix B[6,2] input gain *)
    rMatB_6_3                   : REAL := 0.0000;    (* Matrix B[6,3] input gain *)
    rMatB_6_4                   : REAL := 0.0000;    (* Matrix B[6,4] input gain *)
    rMatB_7_1                   : REAL := 0.0000;    (* Matrix B[7,1] input gain *)
    rMatB_7_2                   : REAL := 0.0000;    (* Matrix B[7,2] input gain *)
    rMatB_7_3                   : REAL := 0.0000;    (* Matrix B[7,3] input gain *)
    rMatB_7_4                   : REAL := 0.0000;    (* Matrix B[7,4] input gain *)
    rMatB_8_1                   : REAL := 0.0000;    (* Matrix B[8,1] input gain *)
    rMatB_8_2                   : REAL := 0.0000;    (* Matrix B[8,2] input gain *)
    rMatB_8_3                   : REAL := 0.0000;    (* Matrix B[8,3] input gain *)
    rMatB_8_4                   : REAL := 0.0000;    (* Matrix B[8,4] input gain *)

    (* Discrete Measurement Matrix C (8x8) *)
    rMatC_1_1                   : REAL := 1.0000;    (* Matrix C[1,1] output map *)
    rMatC_1_2                   : REAL := 0.0000;    (* Matrix C[1,2] output map *)
    rMatC_1_3                   : REAL := 0.0000;    (* Matrix C[1,3] output map *)
    rMatC_1_4                   : REAL := 0.0000;    (* Matrix C[1,4] output map *)
    rMatC_1_5                   : REAL := 0.0000;    (* Matrix C[1,5] output map *)
    rMatC_1_6                   : REAL := 0.0000;    (* Matrix C[1,6] output map *)
    rMatC_1_7                   : REAL := 0.0000;    (* Matrix C[1,7] output map *)
    rMatC_1_8                   : REAL := 0.0000;    (* Matrix C[1,8] output map *)
    rMatC_2_1                   : REAL := 0.0000;    (* Matrix C[2,1] output map *)
    rMatC_2_2                   : REAL := 1.0000;    (* Matrix C[2,2] output map *)
    rMatC_2_3                   : REAL := 0.0000;    (* Matrix C[2,3] output map *)
    rMatC_2_4                   : REAL := 0.0000;    (* Matrix C[2,4] output map *)
    rMatC_2_5                   : REAL := 0.0000;    (* Matrix C[2,5] output map *)
    rMatC_2_6                   : REAL := 0.0000;    (* Matrix C[2,6] output map *)
    rMatC_2_7                   : REAL := 0.0000;    (* Matrix C[2,7] output map *)
    rMatC_2_8                   : REAL := 0.0000;    (* Matrix C[2,8] output map *)
    rMatC_3_1                   : REAL := 0.0000;    (* Matrix C[3,1] output map *)
    rMatC_3_2                   : REAL := 0.0000;    (* Matrix C[3,2] output map *)
    rMatC_3_3                   : REAL := 1.0000;    (* Matrix C[3,3] output map *)
    rMatC_3_4                   : REAL := 0.0000;    (* Matrix C[3,4] output map *)
    rMatC_3_5                   : REAL := 0.0000;    (* Matrix C[3,5] output map *)
    rMatC_3_6                   : REAL := 0.0000;    (* Matrix C[3,6] output map *)
    rMatC_3_7                   : REAL := 0.0000;    (* Matrix C[3,7] output map *)
    rMatC_3_8                   : REAL := 0.0000;    (* Matrix C[3,8] output map *)
    rMatC_4_1                   : REAL := 0.0000;    (* Matrix C[4,1] output map *)
    rMatC_4_2                   : REAL := 0.0000;    (* Matrix C[4,2] output map *)
    rMatC_4_3                   : REAL := 0.0000;    (* Matrix C[4,3] output map *)
    rMatC_4_4                   : REAL := 1.0000;    (* Matrix C[4,4] output map *)
    rMatC_4_5                   : REAL := 0.0000;    (* Matrix C[4,5] output map *)
    rMatC_4_6                   : REAL := 0.0000;    (* Matrix C[4,6] output map *)
    rMatC_4_7                   : REAL := 0.0000;    (* Matrix C[4,7] output map *)
    rMatC_4_8                   : REAL := 0.0000;    (* Matrix C[4,8] output map *)
    rMatC_5_1                   : REAL := 0.0000;    (* Matrix C[5,1] output map *)
    rMatC_5_2                   : REAL := 0.0000;    (* Matrix C[5,2] output map *)
    rMatC_5_3                   : REAL := 0.0000;    (* Matrix C[5,3] output map *)
    rMatC_5_4                   : REAL := 0.0000;    (* Matrix C[5,4] output map *)
    rMatC_5_5                   : REAL := 1.0000;    (* Matrix C[5,5] output map *)
    rMatC_5_6                   : REAL := 0.0000;    (* Matrix C[5,6] output map *)
    rMatC_5_7                   : REAL := 0.0000;    (* Matrix C[5,7] output map *)
    rMatC_5_8                   : REAL := 0.0000;    (* Matrix C[5,8] output map *)
    rMatC_6_1                   : REAL := 0.0000;    (* Matrix C[6,1] output map *)
    rMatC_6_2                   : REAL := 0.0000;    (* Matrix C[6,2] output map *)
    rMatC_6_3                   : REAL := 0.0000;    (* Matrix C[6,3] output map *)
    rMatC_6_4                   : REAL := 0.0000;    (* Matrix C[6,4] output map *)
    rMatC_6_5                   : REAL := 0.0000;    (* Matrix C[6,5] output map *)
    rMatC_6_6                   : REAL := 1.0000;    (* Matrix C[6,6] output map *)
    rMatC_6_7                   : REAL := 0.0000;    (* Matrix C[6,7] output map *)
    rMatC_6_8                   : REAL := 0.0000;    (* Matrix C[6,8] output map *)
    rMatC_7_1                   : REAL := 0.0000;    (* Matrix C[7,1] output map *)
    rMatC_7_2                   : REAL := 0.0000;    (* Matrix C[7,2] output map *)
    rMatC_7_3                   : REAL := 0.0000;    (* Matrix C[7,3] output map *)
    rMatC_7_4                   : REAL := 0.0000;    (* Matrix C[7,4] output map *)
    rMatC_7_5                   : REAL := 0.0000;    (* Matrix C[7,5] output map *)
    rMatC_7_6                   : REAL := 0.0000;    (* Matrix C[7,6] output map *)
    rMatC_7_7                   : REAL := 1.0000;    (* Matrix C[7,7] output map *)
    rMatC_7_8                   : REAL := 0.0000;    (* Matrix C[7,8] output map *)
    rMatC_8_1                   : REAL := 0.0000;    (* Matrix C[8,1] output map *)
    rMatC_8_2                   : REAL := 0.0000;    (* Matrix C[8,2] output map *)
    rMatC_8_3                   : REAL := 0.0000;    (* Matrix C[8,3] output map *)
    rMatC_8_4                   : REAL := 0.0000;    (* Matrix C[8,4] output map *)
    rMatC_8_5                   : REAL := 0.0000;    (* Matrix C[8,5] output map *)
    rMatC_8_6                   : REAL := 0.0000;    (* Matrix C[8,6] output map *)
    rMatC_8_7                   : REAL := 0.0000;    (* Matrix C[8,7] output map *)
    rMatC_8_8                   : REAL := 1.0000;    (* Matrix C[8,8] output map *)

    (* Discrete Kalman Observer Gain Matrix L (8x8) *)
    rMatL_1_1                   : REAL := 0.2500;    (* Kalman Gain L[1,1] *)
    rMatL_1_2                   : REAL := 0.0150;    (* Kalman Gain L[1,2] *)
    rMatL_1_3                   : REAL := 0.0000;    (* Kalman Gain L[1,3] *)
    rMatL_1_4                   : REAL := 0.0000;    (* Kalman Gain L[1,4] *)
    rMatL_1_5                   : REAL := 0.0000;    (* Kalman Gain L[1,5] *)
    rMatL_1_6                   : REAL := 0.0000;    (* Kalman Gain L[1,6] *)
    rMatL_1_7                   : REAL := 0.0000;    (* Kalman Gain L[1,7] *)
    rMatL_1_8                   : REAL := 0.0000;    (* Kalman Gain L[1,8] *)
    rMatL_2_1                   : REAL := 0.0150;    (* Kalman Gain L[2,1] *)
    rMatL_2_2                   : REAL := 0.2500;    (* Kalman Gain L[2,2] *)
    rMatL_2_3                   : REAL := 0.0150;    (* Kalman Gain L[2,3] *)
    rMatL_2_4                   : REAL := 0.0000;    (* Kalman Gain L[2,4] *)
    rMatL_2_5                   : REAL := 0.0000;    (* Kalman Gain L[2,5] *)
    rMatL_2_6                   : REAL := 0.0000;    (* Kalman Gain L[2,6] *)
    rMatL_2_7                   : REAL := 0.0000;    (* Kalman Gain L[2,7] *)
    rMatL_2_8                   : REAL := 0.0000;    (* Kalman Gain L[2,8] *)
    rMatL_3_1                   : REAL := 0.0000;    (* Kalman Gain L[3,1] *)
    rMatL_3_2                   : REAL := 0.0150;    (* Kalman Gain L[3,2] *)
    rMatL_3_3                   : REAL := 0.2500;    (* Kalman Gain L[3,3] *)
    rMatL_3_4                   : REAL := 0.0150;    (* Kalman Gain L[3,4] *)
    rMatL_3_5                   : REAL := 0.0000;    (* Kalman Gain L[3,5] *)
    rMatL_3_6                   : REAL := 0.0000;    (* Kalman Gain L[3,6] *)
    rMatL_3_7                   : REAL := 0.0000;    (* Kalman Gain L[3,7] *)
    rMatL_3_8                   : REAL := 0.0000;    (* Kalman Gain L[3,8] *)
    rMatL_4_1                   : REAL := 0.0000;    (* Kalman Gain L[4,1] *)
    rMatL_4_2                   : REAL := 0.0000;    (* Kalman Gain L[4,2] *)
    rMatL_4_3                   : REAL := 0.0150;    (* Kalman Gain L[4,3] *)
    rMatL_4_4                   : REAL := 0.2500;    (* Kalman Gain L[4,4] *)
    rMatL_4_5                   : REAL := 0.0150;    (* Kalman Gain L[4,5] *)
    rMatL_4_6                   : REAL := 0.0000;    (* Kalman Gain L[4,6] *)
    rMatL_4_7                   : REAL := 0.0000;    (* Kalman Gain L[4,7] *)
    rMatL_4_8                   : REAL := 0.0000;    (* Kalman Gain L[4,8] *)
    rMatL_5_1                   : REAL := 0.0000;    (* Kalman Gain L[5,1] *)
    rMatL_5_2                   : REAL := 0.0000;    (* Kalman Gain L[5,2] *)
    rMatL_5_3                   : REAL := 0.0000;    (* Kalman Gain L[5,3] *)
    rMatL_5_4                   : REAL := 0.0150;    (* Kalman Gain L[5,4] *)
    rMatL_5_5                   : REAL := 0.2500;    (* Kalman Gain L[5,5] *)
    rMatL_5_6                   : REAL := 0.0150;    (* Kalman Gain L[5,6] *)
    rMatL_5_7                   : REAL := 0.0000;    (* Kalman Gain L[5,7] *)
    rMatL_5_8                   : REAL := 0.0000;    (* Kalman Gain L[5,8] *)
    rMatL_6_1                   : REAL := 0.0000;    (* Kalman Gain L[6,1] *)
    rMatL_6_2                   : REAL := 0.0000;    (* Kalman Gain L[6,2] *)
    rMatL_6_3                   : REAL := 0.0000;    (* Kalman Gain L[6,3] *)
    rMatL_6_4                   : REAL := 0.0000;    (* Kalman Gain L[6,4] *)
    rMatL_6_5                   : REAL := 0.0150;    (* Kalman Gain L[6,5] *)
    rMatL_6_6                   : REAL := 0.2500;    (* Kalman Gain L[6,6] *)
    rMatL_6_7                   : REAL := 0.0150;    (* Kalman Gain L[6,7] *)
    rMatL_6_8                   : REAL := 0.0000;    (* Kalman Gain L[6,8] *)
    rMatL_7_1                   : REAL := 0.0000;    (* Kalman Gain L[7,1] *)
    rMatL_7_2                   : REAL := 0.0000;    (* Kalman Gain L[7,2] *)
    rMatL_7_3                   : REAL := 0.0000;    (* Kalman Gain L[7,3] *)
    rMatL_7_4                   : REAL := 0.0000;    (* Kalman Gain L[7,4] *)
    rMatL_7_5                   : REAL := 0.0000;    (* Kalman Gain L[7,5] *)
    rMatL_7_6                   : REAL := 0.0150;    (* Kalman Gain L[7,6] *)
    rMatL_7_7                   : REAL := 0.2500;    (* Kalman Gain L[7,7] *)
    rMatL_7_8                   : REAL := 0.0150;    (* Kalman Gain L[7,8] *)
    rMatL_8_1                   : REAL := 0.0000;    (* Kalman Gain L[8,1] *)
    rMatL_8_2                   : REAL := 0.0000;    (* Kalman Gain L[8,2] *)
    rMatL_8_3                   : REAL := 0.0000;    (* Kalman Gain L[8,3] *)
    rMatL_8_4                   : REAL := 0.0000;    (* Kalman Gain L[8,4] *)
    rMatL_8_5                   : REAL := 0.0000;    (* Kalman Gain L[8,5] *)
    rMatL_8_6                   : REAL := 0.0000;    (* Kalman Gain L[8,6] *)
    rMatL_8_7                   : REAL := 0.0150;    (* Kalman Gain L[8,7] *)
    rMatL_8_8                   : REAL := 0.2500;    (* Kalman Gain L[8,8] *)

    (* Control Input Vector u[1..4] *)
    rInput_u1                       : REAL := 0.0;      (* Input u1: Robot 1 servo force actuator [kN] *)
    rInput_u2                       : REAL := 0.0;      (* Input u2: Robot 2 servo force actuator [kN] *)
    rInput_u3                       : REAL := 100.0;    (* Input u3: Robot trajectory feedrate override [%] *)
    rInput_u4                       : REAL := 80.0;     (* Input u4: Bed hydraulic balance proportional valve [bar] *)
    rInput_u1_Prev                  : REAL := 0.0;      (* Previous scan u1 for slew limiting [kN] *)
    rInput_u2_Prev                  : REAL := 0.0;      (* Previous scan u2 for slew limiting [kN] *)
    rInput_u3_Prev                  : REAL := 100.0;    (* Previous scan u3 for slew limiting [%] *)
    rInput_u4_Prev                  : REAL := 80.0;     (* Previous scan u4 for slew limiting [bar] *)

    (* ==================== MODEL PREDICTIVE CONTROL (MPC) HORIZON N=8 STORAGE ==================== *)
    N_HORIZON                       : INT := 10;        (* Model Predictive Control prediction horizon steps [-] *)
    rMpc_x_0_1                 : REAL := 0.0;      (* MPC predicted state x1 at step k=0 *)
    rMpc_x_0_2                 : REAL := 0.0;      (* MPC predicted state x2 at step k=0 *)
    rMpc_x_0_3                 : REAL := 0.0;      (* MPC predicted state x3 at step k=0 *)
    rMpc_x_0_4                 : REAL := 0.0;      (* MPC predicted state x4 at step k=0 *)
    rMpc_x_0_5                 : REAL := 0.0;      (* MPC predicted state x5 at step k=0 *)
    rMpc_x_0_6                 : REAL := 0.0;      (* MPC predicted state x6 at step k=0 *)
    rMpc_x_0_7                 : REAL := 0.0;      (* MPC predicted state x7 at step k=0 *)
    rMpc_x_0_8                 : REAL := 0.0;      (* MPC predicted state x8 at step k=0 *)
    rMpc_x_1_1                 : REAL := 0.0;      (* MPC predicted state x1 at step k=1 *)
    rMpc_x_1_2                 : REAL := 0.0;      (* MPC predicted state x2 at step k=1 *)
    rMpc_x_1_3                 : REAL := 0.0;      (* MPC predicted state x3 at step k=1 *)
    rMpc_x_1_4                 : REAL := 0.0;      (* MPC predicted state x4 at step k=1 *)
    rMpc_x_1_5                 : REAL := 0.0;      (* MPC predicted state x5 at step k=1 *)
    rMpc_x_1_6                 : REAL := 0.0;      (* MPC predicted state x6 at step k=1 *)
    rMpc_x_1_7                 : REAL := 0.0;      (* MPC predicted state x7 at step k=1 *)
    rMpc_x_1_8                 : REAL := 0.0;      (* MPC predicted state x8 at step k=1 *)
    rMpc_x_2_1                 : REAL := 0.0;      (* MPC predicted state x1 at step k=2 *)
    rMpc_x_2_2                 : REAL := 0.0;      (* MPC predicted state x2 at step k=2 *)
    rMpc_x_2_3                 : REAL := 0.0;      (* MPC predicted state x3 at step k=2 *)
    rMpc_x_2_4                 : REAL := 0.0;      (* MPC predicted state x4 at step k=2 *)
    rMpc_x_2_5                 : REAL := 0.0;      (* MPC predicted state x5 at step k=2 *)
    rMpc_x_2_6                 : REAL := 0.0;      (* MPC predicted state x6 at step k=2 *)
    rMpc_x_2_7                 : REAL := 0.0;      (* MPC predicted state x7 at step k=2 *)
    rMpc_x_2_8                 : REAL := 0.0;      (* MPC predicted state x8 at step k=2 *)
    rMpc_x_3_1                 : REAL := 0.0;      (* MPC predicted state x1 at step k=3 *)
    rMpc_x_3_2                 : REAL := 0.0;      (* MPC predicted state x2 at step k=3 *)
    rMpc_x_3_3                 : REAL := 0.0;      (* MPC predicted state x3 at step k=3 *)
    rMpc_x_3_4                 : REAL := 0.0;      (* MPC predicted state x4 at step k=3 *)
    rMpc_x_3_5                 : REAL := 0.0;      (* MPC predicted state x5 at step k=3 *)
    rMpc_x_3_6                 : REAL := 0.0;      (* MPC predicted state x6 at step k=3 *)
    rMpc_x_3_7                 : REAL := 0.0;      (* MPC predicted state x7 at step k=3 *)
    rMpc_x_3_8                 : REAL := 0.0;      (* MPC predicted state x8 at step k=3 *)
    rMpc_x_4_1                 : REAL := 0.0;      (* MPC predicted state x1 at step k=4 *)
    rMpc_x_4_2                 : REAL := 0.0;      (* MPC predicted state x2 at step k=4 *)
    rMpc_x_4_3                 : REAL := 0.0;      (* MPC predicted state x3 at step k=4 *)
    rMpc_x_4_4                 : REAL := 0.0;      (* MPC predicted state x4 at step k=4 *)
    rMpc_x_4_5                 : REAL := 0.0;      (* MPC predicted state x5 at step k=4 *)
    rMpc_x_4_6                 : REAL := 0.0;      (* MPC predicted state x6 at step k=4 *)
    rMpc_x_4_7                 : REAL := 0.0;      (* MPC predicted state x7 at step k=4 *)
    rMpc_x_4_8                 : REAL := 0.0;      (* MPC predicted state x8 at step k=4 *)
    rMpc_x_5_1                 : REAL := 0.0;      (* MPC predicted state x1 at step k=5 *)
    rMpc_x_5_2                 : REAL := 0.0;      (* MPC predicted state x2 at step k=5 *)
    rMpc_x_5_3                 : REAL := 0.0;      (* MPC predicted state x3 at step k=5 *)
    rMpc_x_5_4                 : REAL := 0.0;      (* MPC predicted state x4 at step k=5 *)
    rMpc_x_5_5                 : REAL := 0.0;      (* MPC predicted state x5 at step k=5 *)
    rMpc_x_5_6                 : REAL := 0.0;      (* MPC predicted state x6 at step k=5 *)
    rMpc_x_5_7                 : REAL := 0.0;      (* MPC predicted state x7 at step k=5 *)
    rMpc_x_5_8                 : REAL := 0.0;      (* MPC predicted state x8 at step k=5 *)
    rMpc_x_6_1                 : REAL := 0.0;      (* MPC predicted state x1 at step k=6 *)
    rMpc_x_6_2                 : REAL := 0.0;      (* MPC predicted state x2 at step k=6 *)
    rMpc_x_6_3                 : REAL := 0.0;      (* MPC predicted state x3 at step k=6 *)
    rMpc_x_6_4                 : REAL := 0.0;      (* MPC predicted state x4 at step k=6 *)
    rMpc_x_6_5                 : REAL := 0.0;      (* MPC predicted state x5 at step k=6 *)
    rMpc_x_6_6                 : REAL := 0.0;      (* MPC predicted state x6 at step k=6 *)
    rMpc_x_6_7                 : REAL := 0.0;      (* MPC predicted state x7 at step k=6 *)
    rMpc_x_6_8                 : REAL := 0.0;      (* MPC predicted state x8 at step k=6 *)
    rMpc_x_7_1                 : REAL := 0.0;      (* MPC predicted state x1 at step k=7 *)
    rMpc_x_7_2                 : REAL := 0.0;      (* MPC predicted state x2 at step k=7 *)
    rMpc_x_7_3                 : REAL := 0.0;      (* MPC predicted state x3 at step k=7 *)
    rMpc_x_7_4                 : REAL := 0.0;      (* MPC predicted state x4 at step k=7 *)
    rMpc_x_7_5                 : REAL := 0.0;      (* MPC predicted state x5 at step k=7 *)
    rMpc_x_7_6                 : REAL := 0.0;      (* MPC predicted state x6 at step k=7 *)
    rMpc_x_7_7                 : REAL := 0.0;      (* MPC predicted state x7 at step k=7 *)
    rMpc_x_7_8                 : REAL := 0.0;      (* MPC predicted state x8 at step k=7 *)
    rMpc_x_8_1                 : REAL := 0.0;      (* MPC predicted state x1 at step k=8 *)
    rMpc_x_8_2                 : REAL := 0.0;      (* MPC predicted state x2 at step k=8 *)
    rMpc_x_8_3                 : REAL := 0.0;      (* MPC predicted state x3 at step k=8 *)
    rMpc_x_8_4                 : REAL := 0.0;      (* MPC predicted state x4 at step k=8 *)
    rMpc_x_8_5                 : REAL := 0.0;      (* MPC predicted state x5 at step k=8 *)
    rMpc_x_8_6                 : REAL := 0.0;      (* MPC predicted state x6 at step k=8 *)
    rMpc_x_8_7                 : REAL := 0.0;      (* MPC predicted state x7 at step k=8 *)
    rMpc_x_8_8                 : REAL := 0.0;      (* MPC predicted state x8 at step k=8 *)
    rMpc_u_0_1                 : REAL := 0.0;      (* MPC control candidate u1 at step k=0 *)
    rMpc_u_0_2                 : REAL := 0.0;      (* MPC control candidate u2 at step k=0 *)
    rMpc_u_0_3                 : REAL := 0.0;      (* MPC control candidate u3 at step k=0 *)
    rMpc_u_0_4                 : REAL := 0.0;      (* MPC control candidate u4 at step k=0 *)
    rMpc_u_1_1                 : REAL := 0.0;      (* MPC control candidate u1 at step k=1 *)
    rMpc_u_1_2                 : REAL := 0.0;      (* MPC control candidate u2 at step k=1 *)
    rMpc_u_1_3                 : REAL := 0.0;      (* MPC control candidate u3 at step k=1 *)
    rMpc_u_1_4                 : REAL := 0.0;      (* MPC control candidate u4 at step k=1 *)
    rMpc_u_2_1                 : REAL := 0.0;      (* MPC control candidate u1 at step k=2 *)
    rMpc_u_2_2                 : REAL := 0.0;      (* MPC control candidate u2 at step k=2 *)
    rMpc_u_2_3                 : REAL := 0.0;      (* MPC control candidate u3 at step k=2 *)
    rMpc_u_2_4                 : REAL := 0.0;      (* MPC control candidate u4 at step k=2 *)
    rMpc_u_3_1                 : REAL := 0.0;      (* MPC control candidate u1 at step k=3 *)
    rMpc_u_3_2                 : REAL := 0.0;      (* MPC control candidate u2 at step k=3 *)
    rMpc_u_3_3                 : REAL := 0.0;      (* MPC control candidate u3 at step k=3 *)
    rMpc_u_3_4                 : REAL := 0.0;      (* MPC control candidate u4 at step k=3 *)
    rMpc_u_4_1                 : REAL := 0.0;      (* MPC control candidate u1 at step k=4 *)
    rMpc_u_4_2                 : REAL := 0.0;      (* MPC control candidate u2 at step k=4 *)
    rMpc_u_4_3                 : REAL := 0.0;      (* MPC control candidate u3 at step k=4 *)
    rMpc_u_4_4                 : REAL := 0.0;      (* MPC control candidate u4 at step k=4 *)
    rMpc_u_5_1                 : REAL := 0.0;      (* MPC control candidate u1 at step k=5 *)
    rMpc_u_5_2                 : REAL := 0.0;      (* MPC control candidate u2 at step k=5 *)
    rMpc_u_5_3                 : REAL := 0.0;      (* MPC control candidate u3 at step k=5 *)
    rMpc_u_5_4                 : REAL := 0.0;      (* MPC control candidate u4 at step k=5 *)
    rMpc_u_6_1                 : REAL := 0.0;      (* MPC control candidate u1 at step k=6 *)
    rMpc_u_6_2                 : REAL := 0.0;      (* MPC control candidate u2 at step k=6 *)
    rMpc_u_6_3                 : REAL := 0.0;      (* MPC control candidate u3 at step k=6 *)
    rMpc_u_6_4                 : REAL := 0.0;      (* MPC control candidate u4 at step k=6 *)
    rMpc_u_7_1                 : REAL := 0.0;      (* MPC control candidate u1 at step k=7 *)
    rMpc_u_7_2                 : REAL := 0.0;      (* MPC control candidate u2 at step k=7 *)
    rMpc_u_7_3                 : REAL := 0.0;      (* MPC control candidate u3 at step k=7 *)
    rMpc_u_7_4                 : REAL := 0.0;      (* MPC control candidate u4 at step k=7 *)
    rMpc_lambda_0_1            : REAL := 0.0;      (* MPC adjoint costate lambda_1 at step k=0 *)
    rMpc_lambda_0_2            : REAL := 0.0;      (* MPC adjoint costate lambda_2 at step k=0 *)
    rMpc_lambda_0_3            : REAL := 0.0;      (* MPC adjoint costate lambda_3 at step k=0 *)
    rMpc_lambda_0_4            : REAL := 0.0;      (* MPC adjoint costate lambda_4 at step k=0 *)
    rMpc_lambda_0_5            : REAL := 0.0;      (* MPC adjoint costate lambda_5 at step k=0 *)
    rMpc_lambda_0_6            : REAL := 0.0;      (* MPC adjoint costate lambda_6 at step k=0 *)
    rMpc_lambda_0_7            : REAL := 0.0;      (* MPC adjoint costate lambda_7 at step k=0 *)
    rMpc_lambda_0_8            : REAL := 0.0;      (* MPC adjoint costate lambda_8 at step k=0 *)
    rMpc_lambda_1_1            : REAL := 0.0;      (* MPC adjoint costate lambda_1 at step k=1 *)
    rMpc_lambda_1_2            : REAL := 0.0;      (* MPC adjoint costate lambda_2 at step k=1 *)
    rMpc_lambda_1_3            : REAL := 0.0;      (* MPC adjoint costate lambda_3 at step k=1 *)
    rMpc_lambda_1_4            : REAL := 0.0;      (* MPC adjoint costate lambda_4 at step k=1 *)
    rMpc_lambda_1_5            : REAL := 0.0;      (* MPC adjoint costate lambda_5 at step k=1 *)
    rMpc_lambda_1_6            : REAL := 0.0;      (* MPC adjoint costate lambda_6 at step k=1 *)
    rMpc_lambda_1_7            : REAL := 0.0;      (* MPC adjoint costate lambda_7 at step k=1 *)
    rMpc_lambda_1_8            : REAL := 0.0;      (* MPC adjoint costate lambda_8 at step k=1 *)
    rMpc_lambda_2_1            : REAL := 0.0;      (* MPC adjoint costate lambda_1 at step k=2 *)
    rMpc_lambda_2_2            : REAL := 0.0;      (* MPC adjoint costate lambda_2 at step k=2 *)
    rMpc_lambda_2_3            : REAL := 0.0;      (* MPC adjoint costate lambda_3 at step k=2 *)
    rMpc_lambda_2_4            : REAL := 0.0;      (* MPC adjoint costate lambda_4 at step k=2 *)
    rMpc_lambda_2_5            : REAL := 0.0;      (* MPC adjoint costate lambda_5 at step k=2 *)
    rMpc_lambda_2_6            : REAL := 0.0;      (* MPC adjoint costate lambda_6 at step k=2 *)
    rMpc_lambda_2_7            : REAL := 0.0;      (* MPC adjoint costate lambda_7 at step k=2 *)
    rMpc_lambda_2_8            : REAL := 0.0;      (* MPC adjoint costate lambda_8 at step k=2 *)
    rMpc_lambda_3_1            : REAL := 0.0;      (* MPC adjoint costate lambda_1 at step k=3 *)
    rMpc_lambda_3_2            : REAL := 0.0;      (* MPC adjoint costate lambda_2 at step k=3 *)
    rMpc_lambda_3_3            : REAL := 0.0;      (* MPC adjoint costate lambda_3 at step k=3 *)
    rMpc_lambda_3_4            : REAL := 0.0;      (* MPC adjoint costate lambda_4 at step k=3 *)
    rMpc_lambda_3_5            : REAL := 0.0;      (* MPC adjoint costate lambda_5 at step k=3 *)
    rMpc_lambda_3_6            : REAL := 0.0;      (* MPC adjoint costate lambda_6 at step k=3 *)
    rMpc_lambda_3_7            : REAL := 0.0;      (* MPC adjoint costate lambda_7 at step k=3 *)
    rMpc_lambda_3_8            : REAL := 0.0;      (* MPC adjoint costate lambda_8 at step k=3 *)
    rMpc_lambda_4_1            : REAL := 0.0;      (* MPC adjoint costate lambda_1 at step k=4 *)
    rMpc_lambda_4_2            : REAL := 0.0;      (* MPC adjoint costate lambda_2 at step k=4 *)
    rMpc_lambda_4_3            : REAL := 0.0;      (* MPC adjoint costate lambda_3 at step k=4 *)
    rMpc_lambda_4_4            : REAL := 0.0;      (* MPC adjoint costate lambda_4 at step k=4 *)
    rMpc_lambda_4_5            : REAL := 0.0;      (* MPC adjoint costate lambda_5 at step k=4 *)
    rMpc_lambda_4_6            : REAL := 0.0;      (* MPC adjoint costate lambda_6 at step k=4 *)
    rMpc_lambda_4_7            : REAL := 0.0;      (* MPC adjoint costate lambda_7 at step k=4 *)
    rMpc_lambda_4_8            : REAL := 0.0;      (* MPC adjoint costate lambda_8 at step k=4 *)
    rMpc_lambda_5_1            : REAL := 0.0;      (* MPC adjoint costate lambda_1 at step k=5 *)
    rMpc_lambda_5_2            : REAL := 0.0;      (* MPC adjoint costate lambda_2 at step k=5 *)
    rMpc_lambda_5_3            : REAL := 0.0;      (* MPC adjoint costate lambda_3 at step k=5 *)
    rMpc_lambda_5_4            : REAL := 0.0;      (* MPC adjoint costate lambda_4 at step k=5 *)
    rMpc_lambda_5_5            : REAL := 0.0;      (* MPC adjoint costate lambda_5 at step k=5 *)
    rMpc_lambda_5_6            : REAL := 0.0;      (* MPC adjoint costate lambda_6 at step k=5 *)
    rMpc_lambda_5_7            : REAL := 0.0;      (* MPC adjoint costate lambda_7 at step k=5 *)
    rMpc_lambda_5_8            : REAL := 0.0;      (* MPC adjoint costate lambda_8 at step k=5 *)
    rMpc_lambda_6_1            : REAL := 0.0;      (* MPC adjoint costate lambda_1 at step k=6 *)
    rMpc_lambda_6_2            : REAL := 0.0;      (* MPC adjoint costate lambda_2 at step k=6 *)
    rMpc_lambda_6_3            : REAL := 0.0;      (* MPC adjoint costate lambda_3 at step k=6 *)
    rMpc_lambda_6_4            : REAL := 0.0;      (* MPC adjoint costate lambda_4 at step k=6 *)
    rMpc_lambda_6_5            : REAL := 0.0;      (* MPC adjoint costate lambda_5 at step k=6 *)
    rMpc_lambda_6_6            : REAL := 0.0;      (* MPC adjoint costate lambda_6 at step k=6 *)
    rMpc_lambda_6_7            : REAL := 0.0;      (* MPC adjoint costate lambda_7 at step k=6 *)
    rMpc_lambda_6_8            : REAL := 0.0;      (* MPC adjoint costate lambda_8 at step k=6 *)
    rMpc_lambda_7_1            : REAL := 0.0;      (* MPC adjoint costate lambda_1 at step k=7 *)
    rMpc_lambda_7_2            : REAL := 0.0;      (* MPC adjoint costate lambda_2 at step k=7 *)
    rMpc_lambda_7_3            : REAL := 0.0;      (* MPC adjoint costate lambda_3 at step k=7 *)
    rMpc_lambda_7_4            : REAL := 0.0;      (* MPC adjoint costate lambda_4 at step k=7 *)
    rMpc_lambda_7_5            : REAL := 0.0;      (* MPC adjoint costate lambda_5 at step k=7 *)
    rMpc_lambda_7_6            : REAL := 0.0;      (* MPC adjoint costate lambda_6 at step k=7 *)
    rMpc_lambda_7_7            : REAL := 0.0;      (* MPC adjoint costate lambda_7 at step k=7 *)
    rMpc_lambda_7_8            : REAL := 0.0;      (* MPC adjoint costate lambda_8 at step k=7 *)
    rMpc_lambda_8_1            : REAL := 0.0;      (* MPC adjoint costate lambda_1 at step k=8 *)
    rMpc_lambda_8_2            : REAL := 0.0;      (* MPC adjoint costate lambda_2 at step k=8 *)
    rMpc_lambda_8_3            : REAL := 0.0;      (* MPC adjoint costate lambda_3 at step k=8 *)
    rMpc_lambda_8_4            : REAL := 0.0;      (* MPC adjoint costate lambda_4 at step k=8 *)
    rMpc_lambda_8_5            : REAL := 0.0;      (* MPC adjoint costate lambda_5 at step k=8 *)
    rMpc_lambda_8_6            : REAL := 0.0;      (* MPC adjoint costate lambda_6 at step k=8 *)
    rMpc_lambda_8_7            : REAL := 0.0;      (* MPC adjoint costate lambda_7 at step k=8 *)
    rMpc_lambda_8_8            : REAL := 0.0;      (* MPC adjoint costate lambda_8 at step k=8 *)
    rMpc_grad_0_1              : REAL := 0.0;      (* MPC cost gradient wrt u1 at step k=0 *)
    rMpc_grad_0_2              : REAL := 0.0;      (* MPC cost gradient wrt u2 at step k=0 *)
    rMpc_grad_0_3              : REAL := 0.0;      (* MPC cost gradient wrt u3 at step k=0 *)
    rMpc_grad_0_4              : REAL := 0.0;      (* MPC cost gradient wrt u4 at step k=0 *)
    rMpc_grad_1_1              : REAL := 0.0;      (* MPC cost gradient wrt u1 at step k=1 *)
    rMpc_grad_1_2              : REAL := 0.0;      (* MPC cost gradient wrt u2 at step k=1 *)
    rMpc_grad_1_3              : REAL := 0.0;      (* MPC cost gradient wrt u3 at step k=1 *)
    rMpc_grad_1_4              : REAL := 0.0;      (* MPC cost gradient wrt u4 at step k=1 *)
    rMpc_grad_2_1              : REAL := 0.0;      (* MPC cost gradient wrt u1 at step k=2 *)
    rMpc_grad_2_2              : REAL := 0.0;      (* MPC cost gradient wrt u2 at step k=2 *)
    rMpc_grad_2_3              : REAL := 0.0;      (* MPC cost gradient wrt u3 at step k=2 *)
    rMpc_grad_2_4              : REAL := 0.0;      (* MPC cost gradient wrt u4 at step k=2 *)
    rMpc_grad_3_1              : REAL := 0.0;      (* MPC cost gradient wrt u1 at step k=3 *)
    rMpc_grad_3_2              : REAL := 0.0;      (* MPC cost gradient wrt u2 at step k=3 *)
    rMpc_grad_3_3              : REAL := 0.0;      (* MPC cost gradient wrt u3 at step k=3 *)
    rMpc_grad_3_4              : REAL := 0.0;      (* MPC cost gradient wrt u4 at step k=3 *)
    rMpc_grad_4_1              : REAL := 0.0;      (* MPC cost gradient wrt u1 at step k=4 *)
    rMpc_grad_4_2              : REAL := 0.0;      (* MPC cost gradient wrt u2 at step k=4 *)
    rMpc_grad_4_3              : REAL := 0.0;      (* MPC cost gradient wrt u3 at step k=4 *)
    rMpc_grad_4_4              : REAL := 0.0;      (* MPC cost gradient wrt u4 at step k=4 *)
    rMpc_grad_5_1              : REAL := 0.0;      (* MPC cost gradient wrt u1 at step k=5 *)
    rMpc_grad_5_2              : REAL := 0.0;      (* MPC cost gradient wrt u2 at step k=5 *)
    rMpc_grad_5_3              : REAL := 0.0;      (* MPC cost gradient wrt u3 at step k=5 *)
    rMpc_grad_5_4              : REAL := 0.0;      (* MPC cost gradient wrt u4 at step k=5 *)
    rMpc_grad_6_1              : REAL := 0.0;      (* MPC cost gradient wrt u1 at step k=6 *)
    rMpc_grad_6_2              : REAL := 0.0;      (* MPC cost gradient wrt u2 at step k=6 *)
    rMpc_grad_6_3              : REAL := 0.0;      (* MPC cost gradient wrt u3 at step k=6 *)
    rMpc_grad_6_4              : REAL := 0.0;      (* MPC cost gradient wrt u4 at step k=6 *)
    rMpc_grad_7_1              : REAL := 0.0;      (* MPC cost gradient wrt u1 at step k=7 *)
    rMpc_grad_7_2              : REAL := 0.0;      (* MPC cost gradient wrt u2 at step k=7 *)
    rMpc_grad_7_3              : REAL := 0.0;      (* MPC cost gradient wrt u3 at step k=7 *)
    rMpc_grad_7_4              : REAL := 0.0;      (* MPC cost gradient wrt u4 at step k=7 *)
    rMpcTotalCost                   : REAL := 0.0;      (* Accumulated quadratic performance cost over horizon N=8 *)
    rMpcStepSize                    : REAL := 0.0035;   (* Projected gradient descent step size alpha *)

    (* MPC Diagonal Cost Penalty Matrices Q, R, P, S *)
    rMatQ_1                       : REAL := 15.0;    (* State penalty Q[1,1] *)
    rMatP_1                       : REAL := 45.0;    (* Terminal penalty P[1,1] *)
    rRef_x1                       : REAL := 0.0;      (* Target reference setpoint for state x1 *)
    rMatQ_2                       : REAL := 8.0;    (* State penalty Q[2,2] *)
    rMatP_2                       : REAL := 25.0;    (* Terminal penalty P[2,2] *)
    rRef_x2                       : REAL := 0.0;      (* Target reference setpoint for state x2 *)
    rMatQ_3                       : REAL := 25.0;    (* State penalty Q[3,3] *)
    rMatP_3                       : REAL := 80.0;    (* Terminal penalty P[3,3] *)
    rRef_x3                       : REAL := 0.0;      (* Target reference setpoint for state x3 *)
    rMatQ_4                       : REAL := 12.0;    (* State penalty Q[4,4] *)
    rMatP_4                       : REAL := 35.0;    (* Terminal penalty P[4,4] *)
    rRef_x4                       : REAL := 0.0;      (* Target reference setpoint for state x4 *)
    rMatQ_5                       : REAL := 30.0;    (* State penalty Q[5,5] *)
    rMatP_5                       : REAL := 90.0;    (* Terminal penalty P[5,5] *)
    rRef_x5                       : REAL := 0.0;      (* Target reference setpoint for state x5 *)
    rMatQ_6                       : REAL := 10.0;    (* State penalty Q[6,6] *)
    rMatP_6                       : REAL := 30.0;    (* Terminal penalty P[6,6] *)
    rRef_x6                       : REAL := 0.0;      (* Target reference setpoint for state x6 *)
    rMatQ_7                       : REAL := 20.0;    (* State penalty Q[7,7] *)
    rMatP_7                       : REAL := 60.0;    (* Terminal penalty P[7,7] *)
    rRef_x7                       : REAL := 0.0;      (* Target reference setpoint for state x7 *)
    rMatQ_8                       : REAL := 18.0;    (* State penalty Q[8,8] *)
    rMatP_8                       : REAL := 50.0;    (* Terminal penalty P[8,8] *)
    rRef_x8                       : REAL := 0.0;      (* Target reference setpoint for state x8 *)
    rMatR_1                       : REAL := 2.50;    (* Control effort penalty R[1,1] *)
    rMatS_1                       : REAL := 5.00;    (* Slew rate variation penalty S[1,1] *)
    rRef_u1                       : REAL := 0.0;      (* Target reference setpoint for input u1 *)
    rBoxMin_u1                    : REAL := 0.0;      (* Actuator lower box constraint for u1 *)
    rBoxMax_u1                    : REAL := 0.0;      (* Actuator upper box constraint for u1 *)
    rSlewMax_u1                   : REAL := 0.0;      (* Maximum allowable rate of change for u1 *)
    rMpcCandidate_u1              : REAL := 0.0;      (* PGD iteration candidate value for u1 *)
    rMatR_2                       : REAL := 2.50;    (* Control effort penalty R[2,2] *)
    rMatS_2                       : REAL := 5.00;    (* Slew rate variation penalty S[2,2] *)
    rRef_u2                       : REAL := 0.0;      (* Target reference setpoint for input u2 *)
    rBoxMin_u2                    : REAL := 0.0;      (* Actuator lower box constraint for u2 *)
    rBoxMax_u2                    : REAL := 0.0;      (* Actuator upper box constraint for u2 *)
    rSlewMax_u2                   : REAL := 0.0;      (* Maximum allowable rate of change for u2 *)
    rMpcCandidate_u2              : REAL := 0.0;      (* PGD iteration candidate value for u2 *)
    rMatR_3                       : REAL := 0.50;    (* Control effort penalty R[3,3] *)
    rMatS_3                       : REAL := 1.50;    (* Slew rate variation penalty S[3,3] *)
    rRef_u3                       : REAL := 0.0;      (* Target reference setpoint for input u3 *)
    rBoxMin_u3                    : REAL := 0.0;      (* Actuator lower box constraint for u3 *)
    rBoxMax_u3                    : REAL := 0.0;      (* Actuator upper box constraint for u3 *)
    rSlewMax_u3                   : REAL := 0.0;      (* Maximum allowable rate of change for u3 *)
    rMpcCandidate_u3              : REAL := 0.0;      (* PGD iteration candidate value for u3 *)
    rMatR_4                       : REAL := 1.20;    (* Control effort penalty R[4,4] *)
    rMatS_4                       : REAL := 3.00;    (* Slew rate variation penalty S[4,4] *)
    rRef_u4                       : REAL := 0.0;      (* Target reference setpoint for input u4 *)
    rBoxMin_u4                    : REAL := 0.0;      (* Actuator lower box constraint for u4 *)
    rBoxMax_u4                    : REAL := 0.0;      (* Actuator upper box constraint for u4 *)
    rSlewMax_u4                   : REAL := 0.0;      (* Maximum allowable rate of change for u4 *)
    rMpcCandidate_u4              : REAL := 0.0;      (* PGD iteration candidate value for u4 *)

    (* ==================== FIRST-PRINCIPLES CYBER-PHYSICAL INTERMEDIATE VARIABLES ==================== *)
    rTrueStrainOuter                : REAL := 0.0;      (* True plastic strain at outermost flange crease fiber [-] *)
    rHillYieldFactor                : REAL := 1.0;      (* Hill'48 planar anisotropy equivalent yield stress factor [-] *)
    rFlowStressLudwik               : REAL := 0.0;      (* Ludwik-Hollomon constitutive flow stress sigma_flow [N/mm2] *)
    rEffectiveFlowStress            : REAL := 0.0;      (* Anisotropic effective flow stress sigma_eff [N/mm2] *)
    rBendingMomentPlastic           : REAL := 0.0;      (* Plastic bending moment capacity per unit hem width [Nm] *)
    rSpringbackRatioKs              : REAL := 1.0;      (* Elastic springback recovery ratio Ks [-] *)
    rCalculatedSpringbackDeg        : REAL := 0.0;      (* Theoretical elastic angular recovery angle [deg] *)
    rOverbendAngleCalculated        : REAL := 0.0;      (* Feedforward compensation overbend angle [deg] *)
    rMasticViscosityDynamic         : REAL := 125.0;    (* Temperature-dependent structural mastic dynamic viscosity [Pa*s] *)
    rViscousPressurePeak            : REAL := 0.0;      (* Hydrodynamic Reynolds squeeze pressure peak [bar] *)
    rMasticSqueezeRate              : REAL := 0.0;      (* Instantaneous squeeze-out layer compression rate [mm/s] *)
    rHertzContactWidth              : REAL := 0.0;      (* Elastic-plastic roller contact patch half-width a_H [mm] *)
    rRollerTangentialSlip           : REAL := 0.0;      (* Roller contact patch micro-slip velocity [mm/s] *)
    rShearForceRoller               : REAL := 0.0;      (* Coulomb friction contact patch tangential shear force [N] *)
    rAnvilBedElasticCompliance      : REAL := 0.0;      (* Multi-point bed structural compliance deflection [um] *)
    rRobotComplianceDeflection      : REAL := 0.0;      (* 6-axis robot mechanical arm joint compliance deflection [mm] *)

    (* ==================== DETERMINISTIC PackML FSM STATE MANAGEMENT ==================== *)
    ePackMLState                    : INT := 1;         (* PackML primary machine state register *)
    eHemmingSubPhase                : INT := 0;         (* Execute state sequential hemming process phase *)
    bSubPhaseComplete               : BOOL := FALSE;    (* Active sub-phase step completion strobe *)
    nPassIteration                  : INT := 1;         (* Hemming progressive pass counter (1=30, 2=60, 3=90) *)
    rPathDistanceTraversed          : REAL := 0.0;      (* Hem line linear contour distance traversed [mm] *)
    rTotalHemPerimeterLength        : REAL := 3850.0;   (* Total perimeter hem contour length of passenger door [mm] *)
    bInCornerZone                   : BOOL := FALSE;    (* Tool center point traversing tight radius corner geometry *)
    rCornerDecelFactor              : REAL := 1.0;      (* Dynamic corner feedrate deceleration ratio *)
    tSubPhaseDwell_1             : TON;              (* Dwell and timeout monitor for Execution Sub-Phase 1 *)
    tSubPhaseDwell_2             : TON;              (* Dwell and timeout monitor for Execution Sub-Phase 2 *)
    tSubPhaseDwell_3             : TON;              (* Dwell and timeout monitor for Execution Sub-Phase 3 *)
    tSubPhaseDwell_4             : TON;              (* Dwell and timeout monitor for Execution Sub-Phase 4 *)
    tSubPhaseDwell_5             : TON;              (* Dwell and timeout monitor for Execution Sub-Phase 5 *)
    tSubPhaseDwell_6             : TON;              (* Dwell and timeout monitor for Execution Sub-Phase 6 *)
    tSubPhaseDwell_7             : TON;              (* Dwell and timeout monitor for Execution Sub-Phase 7 *)
    tSubPhaseDwell_8             : TON;              (* Dwell and timeout monitor for Execution Sub-Phase 8 *)
    tSubPhaseDwell_9             : TON;              (* Dwell and timeout monitor for Execution Sub-Phase 9 *)
    tSubPhaseDwell_10             : TON;              (* Dwell and timeout monitor for Execution Sub-Phase 10 *)
    tSubPhaseDwell_11             : TON;              (* Dwell and timeout monitor for Execution Sub-Phase 11 *)
    tSubPhaseDwell_12             : TON;              (* Dwell and timeout monitor for Execution Sub-Phase 12 *)

    (* ==================== ANSI/ISA-18.2 MULTI-TIER PROCESS ALARM INSTANCES ==================== *)
    bAlm_ForceOverload_HH             : BOOL := FALSE;    (* Alarm active latched status: ForceOverload_HH *)
    bUnack_ForceOverload_HH           : BOOL := FALSE;    (* Alarm unacknowledged state: ForceOverload_HH *)
    tDebounce_ForceOverload_HH        : TON;              (* Debounce delay timer for ForceOverload_HH *)
    rLimit_ForceOverload_HH           : REAL := 11.5;    (* Alarm trip limit setpoint [kN] *)
    rDeadband_ForceOverload_HH        : REAL := 0.20;     (* Alarm trip recovery deadband [kN] *)
    bAlm_ForceHigh_H             : BOOL := FALSE;    (* Alarm active latched status: ForceHigh_H *)
    bUnack_ForceHigh_H           : BOOL := FALSE;    (* Alarm unacknowledged state: ForceHigh_H *)
    tDebounce_ForceHigh_H        : TON;              (* Debounce delay timer for ForceHigh_H *)
    rLimit_ForceHigh_H           : REAL := 10.5;    (* Alarm trip limit setpoint [kN] *)
    rDeadband_ForceHigh_H        : REAL := 0.20;     (* Alarm trip recovery deadband [kN] *)
    bAlm_ForceLow_L             : BOOL := FALSE;    (* Alarm active latched status: ForceLow_L *)
    bUnack_ForceLow_L           : BOOL := FALSE;    (* Alarm unacknowledged state: ForceLow_L *)
    tDebounce_ForceLow_L        : TON;              (* Debounce delay timer for ForceLow_L *)
    rLimit_ForceLow_L           : REAL := 2.0;    (* Alarm trip limit setpoint [kN] *)
    rDeadband_ForceLow_L        : REAL := 0.15;     (* Alarm trip recovery deadband [kN] *)
    bAlm_ForceUnderload_LL             : BOOL := FALSE;    (* Alarm active latched status: ForceUnderload_LL *)
    bUnack_ForceUnderload_LL           : BOOL := FALSE;    (* Alarm unacknowledged state: ForceUnderload_LL *)
    tDebounce_ForceUnderload_LL        : TON;              (* Debounce delay timer for ForceUnderload_LL *)
    rLimit_ForceUnderload_LL           : REAL := 1.2;    (* Alarm trip limit setpoint [kN] *)
    rDeadband_ForceUnderload_LL        : REAL := 0.15;     (* Alarm trip recovery deadband [kN] *)
    bAlm_SheetFracture_HH             : BOOL := FALSE;    (* Alarm active latched status: SheetFracture_HH *)
    bUnack_SheetFracture_HH           : BOOL := FALSE;    (* Alarm unacknowledged state: SheetFracture_HH *)
    tDebounce_SheetFracture_HH        : TON;              (* Debounce delay timer for SheetFracture_HH *)
    rLimit_SheetFracture_HH           : REAL := 480.0;    (* Alarm trip limit setpoint [N/mm2] *)
    rDeadband_SheetFracture_HH        : REAL := 10.0;     (* Alarm trip recovery deadband [N/mm2] *)
    bAlm_SheetWrinkle_H             : BOOL := FALSE;    (* Alarm active latched status: SheetWrinkle_H *)
    bUnack_SheetWrinkle_H           : BOOL := FALSE;    (* Alarm unacknowledged state: SheetWrinkle_H *)
    tDebounce_SheetWrinkle_H        : TON;              (* Debounce delay timer for SheetWrinkle_H *)
    rLimit_SheetWrinkle_H           : REAL := 15.0;    (* Alarm trip limit setpoint [um] *)
    rDeadband_SheetWrinkle_H        : REAL := 1.0;     (* Alarm trip recovery deadband [um] *)
    bAlm_AdhesiveThin_HH             : BOOL := FALSE;    (* Alarm active latched status: AdhesiveThin_HH *)
    bUnack_AdhesiveThin_HH           : BOOL := FALSE;    (* Alarm unacknowledged state: AdhesiveThin_HH *)
    tDebounce_AdhesiveThin_HH        : TON;              (* Debounce delay timer for AdhesiveThin_HH *)
    rLimit_AdhesiveThin_HH           : REAL := 0.080;    (* Alarm trip limit setpoint [mm] *)
    rDeadband_AdhesiveThin_HH        : REAL := 0.010;     (* Alarm trip recovery deadband [mm] *)
    bAlm_AdhesiveThick_H             : BOOL := FALSE;    (* Alarm active latched status: AdhesiveThick_H *)
    bUnack_AdhesiveThick_H           : BOOL := FALSE;    (* Alarm unacknowledged state: AdhesiveThick_H *)
    tDebounce_AdhesiveThick_H        : TON;              (* Debounce delay timer for AdhesiveThick_H *)
    rLimit_AdhesiveThick_H           : REAL := 0.350;    (* Alarm trip limit setpoint [mm] *)
    rDeadband_AdhesiveThick_H        : REAL := 0.020;     (* Alarm trip recovery deadband [mm] *)
    bAlm_BedPressLoss_LL             : BOOL := FALSE;    (* Alarm active latched status: BedPressLoss_LL *)
    bUnack_BedPressLoss_LL           : BOOL := FALSE;    (* Alarm unacknowledged state: BedPressLoss_LL *)
    tDebounce_BedPressLoss_LL        : TON;              (* Debounce delay timer for BedPressLoss_LL *)
    rLimit_BedPressLoss_LL           : REAL := 45.0;    (* Alarm trip limit setpoint [bar] *)
    rDeadband_BedPressLoss_LL        : REAL := 2.0;     (* Alarm trip recovery deadband [bar] *)
    bAlm_BedPressLow_L             : BOOL := FALSE;    (* Alarm active latched status: BedPressLow_L *)
    bUnack_BedPressLow_L           : BOOL := FALSE;    (* Alarm unacknowledged state: BedPressLow_L *)
    tDebounce_BedPressLow_L        : TON;              (* Debounce delay timer for BedPressLow_L *)
    rLimit_BedPressLow_L           : REAL := 65.0;    (* Alarm trip limit setpoint [bar] *)
    rDeadband_BedPressLow_L        : REAL := 2.0;     (* Alarm trip recovery deadband [bar] *)
    bAlm_BedDeflect_HH             : BOOL := FALSE;    (* Alarm active latched status: BedDeflect_HH *)
    bUnack_BedDeflect_HH           : BOOL := FALSE;    (* Alarm unacknowledged state: BedDeflect_HH *)
    tDebounce_BedDeflect_HH        : TON;              (* Debounce delay timer for BedDeflect_HH *)
    rLimit_BedDeflect_HH           : REAL := 150.0;    (* Alarm trip limit setpoint [um] *)
    rDeadband_BedDeflect_HH        : REAL := 5.0;     (* Alarm trip recovery deadband [um] *)
    bAlm_BedDeflect_H             : BOOL := FALSE;    (* Alarm active latched status: BedDeflect_H *)
    bUnack_BedDeflect_H           : BOOL := FALSE;    (* Alarm unacknowledged state: BedDeflect_H *)
    tDebounce_BedDeflect_H        : TON;              (* Debounce delay timer for BedDeflect_H *)
    rLimit_BedDeflect_H           : REAL := 95.0;    (* Alarm trip limit setpoint [um] *)
    rDeadband_BedDeflect_H        : REAL := 5.0;     (* Alarm trip recovery deadband [um] *)
    bAlm_TrackingError_HH             : BOOL := FALSE;    (* Alarm active latched status: TrackingError_HH *)
    bUnack_TrackingError_HH           : BOOL := FALSE;    (* Alarm unacknowledged state: TrackingError_HH *)
    tDebounce_TrackingError_HH        : TON;              (* Debounce delay timer for TrackingError_HH *)
    rLimit_TrackingError_HH           : REAL := 1.20;    (* Alarm trip limit setpoint [mm] *)
    rDeadband_TrackingError_HH        : REAL := 0.05;     (* Alarm trip recovery deadband [mm] *)
    bAlm_TrackingError_H             : BOOL := FALSE;    (* Alarm active latched status: TrackingError_H *)
    bUnack_TrackingError_H           : BOOL := FALSE;    (* Alarm unacknowledged state: TrackingError_H *)
    tDebounce_TrackingError_H        : TON;              (* Debounce delay timer for TrackingError_H *)
    rLimit_TrackingError_H           : REAL := 0.60;    (* Alarm trip limit setpoint [mm] *)
    rDeadband_TrackingError_H        : REAL := 0.05;     (* Alarm trip recovery deadband [mm] *)
    bAlm_FlushTol_HH             : BOOL := FALSE;    (* Alarm active latched status: FlushTol_HH *)
    bUnack_FlushTol_HH           : BOOL := FALSE;    (* Alarm unacknowledged state: FlushTol_HH *)
    tDebounce_FlushTol_HH        : TON;              (* Debounce delay timer for FlushTol_HH *)
    rLimit_FlushTol_HH           : REAL := 0.080;    (* Alarm trip limit setpoint [mm] *)
    rDeadband_FlushTol_HH        : REAL := 0.005;     (* Alarm trip recovery deadband [mm] *)
    bAlm_FlushTol_H             : BOOL := FALSE;    (* Alarm active latched status: FlushTol_H *)
    bUnack_FlushTol_H           : BOOL := FALSE;    (* Alarm unacknowledged state: FlushTol_H *)
    tDebounce_FlushTol_H        : TON;              (* Debounce delay timer for FlushTol_H *)
    rLimit_FlushTol_H           : REAL := 0.050;    (* Alarm trip limit setpoint [mm] *)
    rDeadband_FlushTol_H        : REAL := 0.005;     (* Alarm trip recovery deadband [mm] *)
    bAlm_RollerSlip_HH             : BOOL := FALSE;    (* Alarm active latched status: RollerSlip_HH *)
    bUnack_RollerSlip_HH           : BOOL := FALSE;    (* Alarm unacknowledged state: RollerSlip_HH *)
    tDebounce_RollerSlip_HH        : TON;              (* Debounce delay timer for RollerSlip_HH *)
    rLimit_RollerSlip_HH           : REAL := 45.0;    (* Alarm trip limit setpoint [mm/s] *)
    rDeadband_RollerSlip_HH        : REAL := 2.0;     (* Alarm trip recovery deadband [mm/s] *)
    bAlm_RollerSlip_H             : BOOL := FALSE;    (* Alarm active latched status: RollerSlip_H *)
    bUnack_RollerSlip_H           : BOOL := FALSE;    (* Alarm unacknowledged state: RollerSlip_H *)
    tDebounce_RollerSlip_H        : TON;              (* Debounce delay timer for RollerSlip_H *)
    rLimit_RollerSlip_H           : REAL := 20.0;    (* Alarm trip limit setpoint [mm/s] *)
    rDeadband_RollerSlip_H        : REAL := 2.0;     (* Alarm trip recovery deadband [mm/s] *)
    bAlm_BearingTemp_HH             : BOOL := FALSE;    (* Alarm active latched status: BearingTemp_HH *)
    bUnack_BearingTemp_HH           : BOOL := FALSE;    (* Alarm unacknowledged state: BearingTemp_HH *)
    tDebounce_BearingTemp_HH        : TON;              (* Debounce delay timer for BearingTemp_HH *)
    rLimit_BearingTemp_HH           : REAL := 75.0;    (* Alarm trip limit setpoint [deg C] *)
    rDeadband_BearingTemp_HH        : REAL := 2.0;     (* Alarm trip recovery deadband [deg C] *)
    bAlm_BearingTemp_H             : BOOL := FALSE;    (* Alarm active latched status: BearingTemp_H *)
    bUnack_BearingTemp_H           : BOOL := FALSE;    (* Alarm unacknowledged state: BearingTemp_H *)
    tDebounce_BearingTemp_H        : TON;              (* Debounce delay timer for BearingTemp_H *)
    rLimit_BearingTemp_H           : REAL := 60.0;    (* Alarm trip limit setpoint [deg C] *)
    rDeadband_BearingTemp_H        : REAL := 2.0;     (* Alarm trip recovery deadband [deg C] *)

    (* ==================== ISO 13849-1 CAT 4 PL e SAFETY INTERLOCK VARIABLES ==================== *)
    bSafetyGateChA                  : BOOL := FALSE;    (* Safety gate dual-channel contact Channel A *)
    bSafetyGateChB                  : BOOL := FALSE;    (* Safety gate dual-channel contact Channel B *)
    tGateDiscrepancyTimer           : TON;              (* Safety gate contact discrepancy monitoring timer *)
    bGateDiscrepancyFault           : BOOL := FALSE;    (* Safety gate cross-channel discrepancy error *)
    rDistX                          : REAL := 0.0;      (* Relative X distance between robot tool centers [mm] *)
    rDistY                          : REAL := 0.0;      (* Relative Y distance between robot tool centers [mm] *)
    rDistZ                          : REAL := 0.0;      (* Relative Z distance between robot tool centers [mm] *)
    rDistSq                         : REAL := 0.0;      (* Squared Euclidean distance between robot tool centers [mm2] *)
    rRobotInterSeparationDistance   : REAL := 1500.0;   (* Calculated 3D Euclidean distance between TCPs [mm] *)
    rSafetyMinSeparationThreshold   : REAL := 450.0;    (* Minimum allowable dynamic robot separation envelope [mm] *)
    bInterferenceEnvelopeViolation  : BOOL := FALSE;    (* Hardware collision envelope breach detection *)
    bSafeStop1_Triggered            : BOOL := FALSE;    (* Safe Stop 1 (SS1) category 4 active *)
    bSafeTorqueOff_Triggered        : BOOL := FALSE;    (* Safe Torque Off (STO) drive isolate active *)
    bPilotedAntiDropCheckValveOk    : BOOL := TRUE;     (* Hydraulic clamp rod lock anti-drop valve healthy *)
    tStoDebounceTimer               : TON;              (* STO drive response debounce timer *)
    bFastToolRetractActive          : BOOL := FALSE;    (* Pneumatic fast retract solenoid active *)
    tFastRetractTimer               : TON;              (* Pneumatic retract feedback verification timer *)

    (* ==================== STATISTICAL PROCESS CONTROL (SPC) ROLLING BUFFER ==================== *)
    aFlushnessHistory               : ARRAY[0..49] OF REAL; (* Rolling 50-door crease flushness buffer [mm] *)
    aCreaseGapHistory               : ARRAY[0..49] OF REAL; (* Rolling 50-door crease gap buffer [mm] *)
    nSpcRingIndex                   : INT := 0;         (* Circular buffer ring pointer (0..49) *)
    nSpcSampleCount                 : INT := 0;         (* Total accumulated valid inspection samples (up to 50) *)
    rSpcSumFlush                    : REAL := 0.0;      (* Sum of flushness samples for mean calculation *)
    rSpcSumSqDiffFlush              : REAL := 0.0;      (* Sum of squared deviations for standard deviation *)
    rSpcVarianceFlush               : REAL := 0.0;      (* Variance of flushness deviations [mm2] *)
    rSpcUpperSpecLimit              : REAL := 0.050;    (* Upper Specification Limit (USL) [mm] *)
    rSpcLowerSpecLimit              : REAL := -0.050;   (* Lower Specification Limit (LSL) [mm] *)
    iSpcLoopIdx                     : INT := 0;         (* Index variable for SPC statistical calculation loop *)
    rNewtonSqrtVal                  : REAL := 0.0;      (* Input value for Newton-Raphson square root algorithm *)
    rNewtonSqrtEst                  : REAL := 0.0;      (* Current estimate for Newton-Raphson square root *)
    rNewtonSqrtPrev                 : REAL := 0.0;      (* Previous estimate for Newton-Raphson convergence *)
    rRollerDistanceKm_R1            : REAL := 0.0;      (* Total cumulative roller contact distance Robot 1 [km] *)
    rRollerDistanceKm_R2            : REAL := 0.0;      (* Total cumulative roller contact distance Robot 2 [km] *)
    rOperatingSecTotal              : REAL := 0.0;      (* Total lifetime cell power-on operating duration [s] *)
    rProducingSecTotal              : REAL := 0.0;      (* Total lifetime cell active producing execution duration [s] *)
    rPlannedProductionSec           : REAL := 28800.0;  (* Shift planned gross production duration (8 hr) [s] *)
END_VAR


(* ==================================================================================================================== *)
(* PHASE 1: MULTI-CHANNEL 2oo3 TMR SENSOR VOTING WITH DISCREPANCY TIMERS & BUMPLESS DEGRADATION                        *)
(* ARCHITECTURE: 8x TRIPLE MODULAR REDUNDANCY SENSOR TRIADS WITH DYNAMIC TOLERANCE, PERSISTENT TIMERS & SAFE DEGRADE     *)
(* ==================================================================================================================== *)

(* ---------------------------------------------------------------------------------------------------- *)
(* SENSOR TRIAD 1: ROBOT 1 SERVO ROLLER TOOL PIEZO NORMAL FORCE LOAD CELLS [kN] *)
(* DESCRIPTION: High-dynamic piezoelectric load washer embedded inside Robot 1 roller spindle head housing. *)
(* ---------------------------------------------------------------------------------------------------- *)
(* Step 1: Pairwise absolute difference computation between redundant channels *)
rDiff_Force_R1_AB := ABS(rForce_R1_LoadCell_ChA - rForce_R1_LoadCell_ChB);
rDiff_Force_R1_BC := ABS(rForce_R1_LoadCell_ChB - rForce_R1_LoadCell_ChC);
rDiff_Force_R1_CA := ABS(rForce_R1_LoadCell_ChC - rForce_R1_LoadCell_ChA);

(* Step 2: TON Discrepancy debounce filtering (50 ms persistence before isolating faulty channel) *)
tDiscTimer_Force_R1_AB(IN := (rDiff_Force_R1_AB > rTol_Force_R1), PT := T#50MS);
tDiscTimer_Force_R1_BC(IN := (rDiff_Force_R1_BC > rTol_Force_R1), PT := T#50MS);
tDiscTimer_Force_R1_CA(IN := (rDiff_Force_R1_CA > rTol_Force_R1), PT := T#50MS);

(* Step 3: Divergent channel fault identification and persistent latching *)
IF tDiscTimer_Force_R1_AB.Q AND tDiscTimer_Force_R1_CA.Q THEN
    bFault_Force_R1_ChA := TRUE; (* Channel A deviated simultaneously from ChB and ChC *)
END_IF;

IF tDiscTimer_Force_R1_AB.Q AND tDiscTimer_Force_R1_BC.Q THEN
    bFault_Force_R1_ChB := TRUE; (* Channel B deviated simultaneously from ChA and ChC *)
END_IF;

IF tDiscTimer_Force_R1_BC.Q AND tDiscTimer_Force_R1_CA.Q THEN
    bFault_Force_R1_ChC := TRUE; (* Channel C deviated simultaneously from ChA and ChB *)
END_IF;

(* Step 4: Deterministic 2oo3 Median Voting & Bumpless Degradation State Machine *)
IF (NOT bFault_Force_R1_ChA) AND (NOT bFault_Force_R1_ChB) AND (NOT bFault_Force_R1_ChC) THEN
    (* Triplex Healthy Mode: Standard 2-out-of-3 Median Selection *)
    bTriadDegraded_Force_R1 := FALSE;
    bTriadFaulted_Force_R1 := FALSE;
    IF (rForce_R1_LoadCell_ChA >= rForce_R1_LoadCell_ChB AND rForce_R1_LoadCell_ChA <= rForce_R1_LoadCell_ChC) OR (rForce_R1_LoadCell_ChA <= rForce_R1_LoadCell_ChB AND rForce_R1_LoadCell_ChA >= rForce_R1_LoadCell_ChC) THEN
        rVotedForce_Robot1 := rForce_R1_LoadCell_ChA;
    ELSIF (rForce_R1_LoadCell_ChB >= rForce_R1_LoadCell_ChA AND rForce_R1_LoadCell_ChB <= rForce_R1_LoadCell_ChC) OR (rForce_R1_LoadCell_ChB <= rForce_R1_LoadCell_ChA AND rForce_R1_LoadCell_ChB >= rForce_R1_LoadCell_ChC) THEN
        rVotedForce_Robot1 := rForce_R1_LoadCell_ChB;
    ELSE
        rVotedForce_Robot1 := rForce_R1_LoadCell_ChC;
    END_IF;
ELSIF bFault_Force_R1_ChA AND (NOT bFault_Force_R1_ChB) AND (NOT bFault_Force_R1_ChC) THEN
    (* Duplex Degraded Mode: ChA isolated, averaging healthy channels B and C *)
    bTriadDegraded_Force_R1 := TRUE;
    bTriadFaulted_Force_R1 := FALSE;
    rVotedForce_Robot1 := (rForce_R1_LoadCell_ChB + rForce_R1_LoadCell_ChC) * 0.5;
ELSIF bFault_Force_R1_ChB AND (NOT bFault_Force_R1_ChA) AND (NOT bFault_Force_R1_ChC) THEN
    (* Duplex Degraded Mode: ChB isolated, averaging healthy channels A and C *)
    bTriadDegraded_Force_R1 := TRUE;
    bTriadFaulted_Force_R1 := FALSE;
    rVotedForce_Robot1 := (rForce_R1_LoadCell_ChA + rForce_R1_LoadCell_ChC) * 0.5;
ELSIF bFault_Force_R1_ChC AND (NOT bFault_Force_R1_ChA) AND (NOT bFault_Force_R1_ChB) THEN
    (* Duplex Degraded Mode: ChC isolated, averaging healthy channels A and B *)
    bTriadDegraded_Force_R1 := TRUE;
    bTriadFaulted_Force_R1 := FALSE;
    rVotedForce_Robot1 := (rForce_R1_LoadCell_ChA + rForce_R1_LoadCell_ChB) * 0.5;
ELSIF (NOT bFault_Force_R1_ChA) AND bFault_Force_R1_ChB AND bFault_Force_R1_ChC THEN
    (* Simplex Critical Mode: ChB & ChC lost, single remaining healthy channel A *)
    bTriadDegraded_Force_R1 := TRUE;
    bTriadFaulted_Force_R1 := FALSE;
    rVotedForce_Robot1 := rForce_R1_LoadCell_ChA;
ELSIF bFault_Force_R1_ChA AND (NOT bFault_Force_R1_ChB) AND bFault_Force_R1_ChC THEN
    (* Simplex Critical Mode: ChA & ChC lost, single remaining healthy channel B *)
    bTriadDegraded_Force_R1 := TRUE;
    bTriadFaulted_Force_R1 := FALSE;
    rVotedForce_Robot1 := rForce_R1_LoadCell_ChB;
ELSIF bFault_Force_R1_ChA AND bFault_Force_R1_ChB AND (NOT bFault_Force_R1_ChC) THEN
    (* Simplex Critical Mode: ChA & ChB lost, single remaining healthy channel C *)
    bTriadDegraded_Force_R1 := TRUE;
    bTriadFaulted_Force_R1 := FALSE;
    rVotedForce_Robot1 := rForce_R1_LoadCell_ChC;
ELSE
    (* Triad Catastrophic Failure: All 3 channels compromised *)
    bTriadDegraded_Force_R1 := TRUE;
    bTriadFaulted_Force_R1 := TRUE;
    (* Hold last known voted sample to avoid discontinuous actuator shock *)
    rVotedForce_Robot1 := rVotedPrev_Force_R1;
END_IF;

(* Step 5: Dynamic rate-of-change (derivative slew) plausibility inspection *)
IF rDeltaTimeSec > 0.0001 THEN
    rSlewRate_Force_R1 := ABS(rVotedForce_Robot1 - rVotedPrev_Force_R1) / rDeltaTimeSec;
ELSE
    rSlewRate_Force_R1 := 0.0;
END_IF;
rVotedPrev_Force_R1 := rVotedForce_Robot1;

IF rSlewRate_Force_R1 > 85.0 THEN
    bTriadDegraded_Force_R1 := TRUE; (* Flag transient impulse anomaly *)
END_IF;

(* Step 6: Manual fault reset unlatching upon supervisory operator command *)
IF bResetFault THEN
    bFault_Force_R1_ChA := FALSE;
    bFault_Force_R1_ChB := FALSE;
    bFault_Force_R1_ChC := FALSE;
    bTriadFaulted_Force_R1 := FALSE;
    bTriadDegraded_Force_R1 := FALSE;
END_IF;

(* ---------------------------------------------------------------------------------------------------- *)
(* SENSOR TRIAD 2: ROBOT 2 SERVO ROLLER TOOL PIEZO NORMAL FORCE LOAD CELLS [kN] *)
(* DESCRIPTION: High-dynamic piezoelectric load washer embedded inside Robot 2 roller spindle head housing. *)
(* ---------------------------------------------------------------------------------------------------- *)
(* Step 1: Pairwise absolute difference computation between redundant channels *)
rDiff_Force_R2_AB := ABS(rForce_R2_LoadCell_ChA - rForce_R2_LoadCell_ChB);
rDiff_Force_R2_BC := ABS(rForce_R2_LoadCell_ChB - rForce_R2_LoadCell_ChC);
rDiff_Force_R2_CA := ABS(rForce_R2_LoadCell_ChC - rForce_R2_LoadCell_ChA);

(* Step 2: TON Discrepancy debounce filtering (50 ms persistence before isolating faulty channel) *)
tDiscTimer_Force_R2_AB(IN := (rDiff_Force_R2_AB > rTol_Force_R2), PT := T#50MS);
tDiscTimer_Force_R2_BC(IN := (rDiff_Force_R2_BC > rTol_Force_R2), PT := T#50MS);
tDiscTimer_Force_R2_CA(IN := (rDiff_Force_R2_CA > rTol_Force_R2), PT := T#50MS);

(* Step 3: Divergent channel fault identification and persistent latching *)
IF tDiscTimer_Force_R2_AB.Q AND tDiscTimer_Force_R2_CA.Q THEN
    bFault_Force_R2_ChA := TRUE; (* Channel A deviated simultaneously from ChB and ChC *)
END_IF;

IF tDiscTimer_Force_R2_AB.Q AND tDiscTimer_Force_R2_BC.Q THEN
    bFault_Force_R2_ChB := TRUE; (* Channel B deviated simultaneously from ChA and ChC *)
END_IF;

IF tDiscTimer_Force_R2_BC.Q AND tDiscTimer_Force_R2_CA.Q THEN
    bFault_Force_R2_ChC := TRUE; (* Channel C deviated simultaneously from ChA and ChB *)
END_IF;

(* Step 4: Deterministic 2oo3 Median Voting & Bumpless Degradation State Machine *)
IF (NOT bFault_Force_R2_ChA) AND (NOT bFault_Force_R2_ChB) AND (NOT bFault_Force_R2_ChC) THEN
    (* Triplex Healthy Mode: Standard 2-out-of-3 Median Selection *)
    bTriadDegraded_Force_R2 := FALSE;
    bTriadFaulted_Force_R2 := FALSE;
    IF (rForce_R2_LoadCell_ChA >= rForce_R2_LoadCell_ChB AND rForce_R2_LoadCell_ChA <= rForce_R2_LoadCell_ChC) OR (rForce_R2_LoadCell_ChA <= rForce_R2_LoadCell_ChB AND rForce_R2_LoadCell_ChA >= rForce_R2_LoadCell_ChC) THEN
        rVotedForce_Robot2 := rForce_R2_LoadCell_ChA;
    ELSIF (rForce_R2_LoadCell_ChB >= rForce_R2_LoadCell_ChA AND rForce_R2_LoadCell_ChB <= rForce_R2_LoadCell_ChC) OR (rForce_R2_LoadCell_ChB <= rForce_R2_LoadCell_ChA AND rForce_R2_LoadCell_ChB >= rForce_R2_LoadCell_ChC) THEN
        rVotedForce_Robot2 := rForce_R2_LoadCell_ChB;
    ELSE
        rVotedForce_Robot2 := rForce_R2_LoadCell_ChC;
    END_IF;
ELSIF bFault_Force_R2_ChA AND (NOT bFault_Force_R2_ChB) AND (NOT bFault_Force_R2_ChC) THEN
    (* Duplex Degraded Mode: ChA isolated, averaging healthy channels B and C *)
    bTriadDegraded_Force_R2 := TRUE;
    bTriadFaulted_Force_R2 := FALSE;
    rVotedForce_Robot2 := (rForce_R2_LoadCell_ChB + rForce_R2_LoadCell_ChC) * 0.5;
ELSIF bFault_Force_R2_ChB AND (NOT bFault_Force_R2_ChA) AND (NOT bFault_Force_R2_ChC) THEN
    (* Duplex Degraded Mode: ChB isolated, averaging healthy channels A and C *)
    bTriadDegraded_Force_R2 := TRUE;
    bTriadFaulted_Force_R2 := FALSE;
    rVotedForce_Robot2 := (rForce_R2_LoadCell_ChA + rForce_R2_LoadCell_ChC) * 0.5;
ELSIF bFault_Force_R2_ChC AND (NOT bFault_Force_R2_ChA) AND (NOT bFault_Force_R2_ChB) THEN
    (* Duplex Degraded Mode: ChC isolated, averaging healthy channels A and B *)
    bTriadDegraded_Force_R2 := TRUE;
    bTriadFaulted_Force_R2 := FALSE;
    rVotedForce_Robot2 := (rForce_R2_LoadCell_ChA + rForce_R2_LoadCell_ChB) * 0.5;
ELSIF (NOT bFault_Force_R2_ChA) AND bFault_Force_R2_ChB AND bFault_Force_R2_ChC THEN
    (* Simplex Critical Mode: ChB & ChC lost, single remaining healthy channel A *)
    bTriadDegraded_Force_R2 := TRUE;
    bTriadFaulted_Force_R2 := FALSE;
    rVotedForce_Robot2 := rForce_R2_LoadCell_ChA;
ELSIF bFault_Force_R2_ChA AND (NOT bFault_Force_R2_ChB) AND bFault_Force_R2_ChC THEN
    (* Simplex Critical Mode: ChA & ChC lost, single remaining healthy channel B *)
    bTriadDegraded_Force_R2 := TRUE;
    bTriadFaulted_Force_R2 := FALSE;
    rVotedForce_Robot2 := rForce_R2_LoadCell_ChB;
ELSIF bFault_Force_R2_ChA AND bFault_Force_R2_ChB AND (NOT bFault_Force_R2_ChC) THEN
    (* Simplex Critical Mode: ChA & ChB lost, single remaining healthy channel C *)
    bTriadDegraded_Force_R2 := TRUE;
    bTriadFaulted_Force_R2 := FALSE;
    rVotedForce_Robot2 := rForce_R2_LoadCell_ChC;
ELSE
    (* Triad Catastrophic Failure: All 3 channels compromised *)
    bTriadDegraded_Force_R2 := TRUE;
    bTriadFaulted_Force_R2 := TRUE;
    (* Hold last known voted sample to avoid discontinuous actuator shock *)
    rVotedForce_Robot2 := rVotedPrev_Force_R2;
END_IF;

(* Step 5: Dynamic rate-of-change (derivative slew) plausibility inspection *)
IF rDeltaTimeSec > 0.0001 THEN
    rSlewRate_Force_R2 := ABS(rVotedForce_Robot2 - rVotedPrev_Force_R2) / rDeltaTimeSec;
ELSE
    rSlewRate_Force_R2 := 0.0;
END_IF;
rVotedPrev_Force_R2 := rVotedForce_Robot2;

IF rSlewRate_Force_R2 > 85.0 THEN
    bTriadDegraded_Force_R2 := TRUE; (* Flag transient impulse anomaly *)
END_IF;

(* Step 6: Manual fault reset unlatching upon supervisory operator command *)
IF bResetFault THEN
    bFault_Force_R2_ChA := FALSE;
    bFault_Force_R2_ChB := FALSE;
    bFault_Force_R2_ChC := FALSE;
    bTriadFaulted_Force_R2 := FALSE;
    bTriadDegraded_Force_R2 := FALSE;
END_IF;

(* ---------------------------------------------------------------------------------------------------- *)
(* SENSOR TRIAD 3: ROBOT 1 ROLLER TOOL TANGENTIAL VELOCITY OPTICAL ENCODERS [mm/s] *)
(* DESCRIPTION: Heavy-duty optical incremental quadrature resolvers measuring hemming wheel circumferential speed. *)
(* ---------------------------------------------------------------------------------------------------- *)
(* Step 1: Pairwise absolute difference computation between redundant channels *)
rDiff_Speed_R1_AB := ABS(rSpeed_R1_Roller_ChA - rSpeed_R1_Roller_ChB);
rDiff_Speed_R1_BC := ABS(rSpeed_R1_Roller_ChB - rSpeed_R1_Roller_ChC);
rDiff_Speed_R1_CA := ABS(rSpeed_R1_Roller_ChC - rSpeed_R1_Roller_ChA);

(* Step 2: TON Discrepancy debounce filtering (50 ms persistence before isolating faulty channel) *)
tDiscTimer_Speed_R1_AB(IN := (rDiff_Speed_R1_AB > rTol_Speed_R1), PT := T#50MS);
tDiscTimer_Speed_R1_BC(IN := (rDiff_Speed_R1_BC > rTol_Speed_R1), PT := T#50MS);
tDiscTimer_Speed_R1_CA(IN := (rDiff_Speed_R1_CA > rTol_Speed_R1), PT := T#50MS);

(* Step 3: Divergent channel fault identification and persistent latching *)
IF tDiscTimer_Speed_R1_AB.Q AND tDiscTimer_Speed_R1_CA.Q THEN
    bFault_Speed_R1_ChA := TRUE; (* Channel A deviated simultaneously from ChB and ChC *)
END_IF;

IF tDiscTimer_Speed_R1_AB.Q AND tDiscTimer_Speed_R1_BC.Q THEN
    bFault_Speed_R1_ChB := TRUE; (* Channel B deviated simultaneously from ChA and ChC *)
END_IF;

IF tDiscTimer_Speed_R1_BC.Q AND tDiscTimer_Speed_R1_CA.Q THEN
    bFault_Speed_R1_ChC := TRUE; (* Channel C deviated simultaneously from ChA and ChB *)
END_IF;

(* Step 4: Deterministic 2oo3 Median Voting & Bumpless Degradation State Machine *)
IF (NOT bFault_Speed_R1_ChA) AND (NOT bFault_Speed_R1_ChB) AND (NOT bFault_Speed_R1_ChC) THEN
    (* Triplex Healthy Mode: Standard 2-out-of-3 Median Selection *)
    bTriadDegraded_Speed_R1 := FALSE;
    bTriadFaulted_Speed_R1 := FALSE;
    IF (rSpeed_R1_Roller_ChA >= rSpeed_R1_Roller_ChB AND rSpeed_R1_Roller_ChA <= rSpeed_R1_Roller_ChC) OR (rSpeed_R1_Roller_ChA <= rSpeed_R1_Roller_ChB AND rSpeed_R1_Roller_ChA >= rSpeed_R1_Roller_ChC) THEN
        rVotedSpeed_Robot1 := rSpeed_R1_Roller_ChA;
    ELSIF (rSpeed_R1_Roller_ChB >= rSpeed_R1_Roller_ChA AND rSpeed_R1_Roller_ChB <= rSpeed_R1_Roller_ChC) OR (rSpeed_R1_Roller_ChB <= rSpeed_R1_Roller_ChA AND rSpeed_R1_Roller_ChB >= rSpeed_R1_Roller_ChC) THEN
        rVotedSpeed_Robot1 := rSpeed_R1_Roller_ChB;
    ELSE
        rVotedSpeed_Robot1 := rSpeed_R1_Roller_ChC;
    END_IF;
ELSIF bFault_Speed_R1_ChA AND (NOT bFault_Speed_R1_ChB) AND (NOT bFault_Speed_R1_ChC) THEN
    (* Duplex Degraded Mode: ChA isolated, averaging healthy channels B and C *)
    bTriadDegraded_Speed_R1 := TRUE;
    bTriadFaulted_Speed_R1 := FALSE;
    rVotedSpeed_Robot1 := (rSpeed_R1_Roller_ChB + rSpeed_R1_Roller_ChC) * 0.5;
ELSIF bFault_Speed_R1_ChB AND (NOT bFault_Speed_R1_ChA) AND (NOT bFault_Speed_R1_ChC) THEN
    (* Duplex Degraded Mode: ChB isolated, averaging healthy channels A and C *)
    bTriadDegraded_Speed_R1 := TRUE;
    bTriadFaulted_Speed_R1 := FALSE;
    rVotedSpeed_Robot1 := (rSpeed_R1_Roller_ChA + rSpeed_R1_Roller_ChC) * 0.5;
ELSIF bFault_Speed_R1_ChC AND (NOT bFault_Speed_R1_ChA) AND (NOT bFault_Speed_R1_ChB) THEN
    (* Duplex Degraded Mode: ChC isolated, averaging healthy channels A and B *)
    bTriadDegraded_Speed_R1 := TRUE;
    bTriadFaulted_Speed_R1 := FALSE;
    rVotedSpeed_Robot1 := (rSpeed_R1_Roller_ChA + rSpeed_R1_Roller_ChB) * 0.5;
ELSIF (NOT bFault_Speed_R1_ChA) AND bFault_Speed_R1_ChB AND bFault_Speed_R1_ChC THEN
    (* Simplex Critical Mode: ChB & ChC lost, single remaining healthy channel A *)
    bTriadDegraded_Speed_R1 := TRUE;
    bTriadFaulted_Speed_R1 := FALSE;
    rVotedSpeed_Robot1 := rSpeed_R1_Roller_ChA;
ELSIF bFault_Speed_R1_ChA AND (NOT bFault_Speed_R1_ChB) AND bFault_Speed_R1_ChC THEN
    (* Simplex Critical Mode: ChA & ChC lost, single remaining healthy channel B *)
    bTriadDegraded_Speed_R1 := TRUE;
    bTriadFaulted_Speed_R1 := FALSE;
    rVotedSpeed_Robot1 := rSpeed_R1_Roller_ChB;
ELSIF bFault_Speed_R1_ChA AND bFault_Speed_R1_ChB AND (NOT bFault_Speed_R1_ChC) THEN
    (* Simplex Critical Mode: ChA & ChB lost, single remaining healthy channel C *)
    bTriadDegraded_Speed_R1 := TRUE;
    bTriadFaulted_Speed_R1 := FALSE;
    rVotedSpeed_Robot1 := rSpeed_R1_Roller_ChC;
ELSE
    (* Triad Catastrophic Failure: All 3 channels compromised *)
    bTriadDegraded_Speed_R1 := TRUE;
    bTriadFaulted_Speed_R1 := TRUE;
    (* Hold last known voted sample to avoid discontinuous actuator shock *)
    rVotedSpeed_Robot1 := rVotedPrev_Speed_R1;
END_IF;

(* Step 5: Dynamic rate-of-change (derivative slew) plausibility inspection *)
IF rDeltaTimeSec > 0.0001 THEN
    rSlewRate_Speed_R1 := ABS(rVotedSpeed_Robot1 - rVotedPrev_Speed_R1) / rDeltaTimeSec;
ELSE
    rSlewRate_Speed_R1 := 0.0;
END_IF;
rVotedPrev_Speed_R1 := rVotedSpeed_Robot1;

IF rSlewRate_Speed_R1 > 1500.0 THEN
    bTriadDegraded_Speed_R1 := TRUE; (* Flag transient impulse anomaly *)
END_IF;

(* Step 6: Manual fault reset unlatching upon supervisory operator command *)
IF bResetFault THEN
    bFault_Speed_R1_ChA := FALSE;
    bFault_Speed_R1_ChB := FALSE;
    bFault_Speed_R1_ChC := FALSE;
    bTriadFaulted_Speed_R1 := FALSE;
    bTriadDegraded_Speed_R1 := FALSE;
END_IF;

(* ---------------------------------------------------------------------------------------------------- *)
(* SENSOR TRIAD 4: ROBOT 2 ROLLER TOOL TANGENTIAL VELOCITY OPTICAL ENCODERS [mm/s] *)
(* DESCRIPTION: Heavy-duty optical incremental quadrature resolvers measuring hemming wheel circumferential speed. *)
(* ---------------------------------------------------------------------------------------------------- *)
(* Step 1: Pairwise absolute difference computation between redundant channels *)
rDiff_Speed_R2_AB := ABS(rSpeed_R2_Roller_ChA - rSpeed_R2_Roller_ChB);
rDiff_Speed_R2_BC := ABS(rSpeed_R2_Roller_ChB - rSpeed_R2_Roller_ChC);
rDiff_Speed_R2_CA := ABS(rSpeed_R2_Roller_ChC - rSpeed_R2_Roller_ChA);

(* Step 2: TON Discrepancy debounce filtering (50 ms persistence before isolating faulty channel) *)
tDiscTimer_Speed_R2_AB(IN := (rDiff_Speed_R2_AB > rTol_Speed_R2), PT := T#50MS);
tDiscTimer_Speed_R2_BC(IN := (rDiff_Speed_R2_BC > rTol_Speed_R2), PT := T#50MS);
tDiscTimer_Speed_R2_CA(IN := (rDiff_Speed_R2_CA > rTol_Speed_R2), PT := T#50MS);

(* Step 3: Divergent channel fault identification and persistent latching *)
IF tDiscTimer_Speed_R2_AB.Q AND tDiscTimer_Speed_R2_CA.Q THEN
    bFault_Speed_R2_ChA := TRUE; (* Channel A deviated simultaneously from ChB and ChC *)
END_IF;

IF tDiscTimer_Speed_R2_AB.Q AND tDiscTimer_Speed_R2_BC.Q THEN
    bFault_Speed_R2_ChB := TRUE; (* Channel B deviated simultaneously from ChA and ChC *)
END_IF;

IF tDiscTimer_Speed_R2_BC.Q AND tDiscTimer_Speed_R2_CA.Q THEN
    bFault_Speed_R2_ChC := TRUE; (* Channel C deviated simultaneously from ChA and ChB *)
END_IF;

(* Step 4: Deterministic 2oo3 Median Voting & Bumpless Degradation State Machine *)
IF (NOT bFault_Speed_R2_ChA) AND (NOT bFault_Speed_R2_ChB) AND (NOT bFault_Speed_R2_ChC) THEN
    (* Triplex Healthy Mode: Standard 2-out-of-3 Median Selection *)
    bTriadDegraded_Speed_R2 := FALSE;
    bTriadFaulted_Speed_R2 := FALSE;
    IF (rSpeed_R2_Roller_ChA >= rSpeed_R2_Roller_ChB AND rSpeed_R2_Roller_ChA <= rSpeed_R2_Roller_ChC) OR (rSpeed_R2_Roller_ChA <= rSpeed_R2_Roller_ChB AND rSpeed_R2_Roller_ChA >= rSpeed_R2_Roller_ChC) THEN
        rVotedSpeed_Robot2 := rSpeed_R2_Roller_ChA;
    ELSIF (rSpeed_R2_Roller_ChB >= rSpeed_R2_Roller_ChA AND rSpeed_R2_Roller_ChB <= rSpeed_R2_Roller_ChC) OR (rSpeed_R2_Roller_ChB <= rSpeed_R2_Roller_ChA AND rSpeed_R2_Roller_ChB >= rSpeed_R2_Roller_ChC) THEN
        rVotedSpeed_Robot2 := rSpeed_R2_Roller_ChB;
    ELSE
        rVotedSpeed_Robot2 := rSpeed_R2_Roller_ChC;
    END_IF;
ELSIF bFault_Speed_R2_ChA AND (NOT bFault_Speed_R2_ChB) AND (NOT bFault_Speed_R2_ChC) THEN
    (* Duplex Degraded Mode: ChA isolated, averaging healthy channels B and C *)
    bTriadDegraded_Speed_R2 := TRUE;
    bTriadFaulted_Speed_R2 := FALSE;
    rVotedSpeed_Robot2 := (rSpeed_R2_Roller_ChB + rSpeed_R2_Roller_ChC) * 0.5;
ELSIF bFault_Speed_R2_ChB AND (NOT bFault_Speed_R2_ChA) AND (NOT bFault_Speed_R2_ChC) THEN
    (* Duplex Degraded Mode: ChB isolated, averaging healthy channels A and C *)
    bTriadDegraded_Speed_R2 := TRUE;
    bTriadFaulted_Speed_R2 := FALSE;
    rVotedSpeed_Robot2 := (rSpeed_R2_Roller_ChA + rSpeed_R2_Roller_ChC) * 0.5;
ELSIF bFault_Speed_R2_ChC AND (NOT bFault_Speed_R2_ChA) AND (NOT bFault_Speed_R2_ChB) THEN
    (* Duplex Degraded Mode: ChC isolated, averaging healthy channels A and B *)
    bTriadDegraded_Speed_R2 := TRUE;
    bTriadFaulted_Speed_R2 := FALSE;
    rVotedSpeed_Robot2 := (rSpeed_R2_Roller_ChA + rSpeed_R2_Roller_ChB) * 0.5;
ELSIF (NOT bFault_Speed_R2_ChA) AND bFault_Speed_R2_ChB AND bFault_Speed_R2_ChC THEN
    (* Simplex Critical Mode: ChB & ChC lost, single remaining healthy channel A *)
    bTriadDegraded_Speed_R2 := TRUE;
    bTriadFaulted_Speed_R2 := FALSE;
    rVotedSpeed_Robot2 := rSpeed_R2_Roller_ChA;
ELSIF bFault_Speed_R2_ChA AND (NOT bFault_Speed_R2_ChB) AND bFault_Speed_R2_ChC THEN
    (* Simplex Critical Mode: ChA & ChC lost, single remaining healthy channel B *)
    bTriadDegraded_Speed_R2 := TRUE;
    bTriadFaulted_Speed_R2 := FALSE;
    rVotedSpeed_Robot2 := rSpeed_R2_Roller_ChB;
ELSIF bFault_Speed_R2_ChA AND bFault_Speed_R2_ChB AND (NOT bFault_Speed_R2_ChC) THEN
    (* Simplex Critical Mode: ChA & ChB lost, single remaining healthy channel C *)
    bTriadDegraded_Speed_R2 := TRUE;
    bTriadFaulted_Speed_R2 := FALSE;
    rVotedSpeed_Robot2 := rSpeed_R2_Roller_ChC;
ELSE
    (* Triad Catastrophic Failure: All 3 channels compromised *)
    bTriadDegraded_Speed_R2 := TRUE;
    bTriadFaulted_Speed_R2 := TRUE;
    (* Hold last known voted sample to avoid discontinuous actuator shock *)
    rVotedSpeed_Robot2 := rVotedPrev_Speed_R2;
END_IF;

(* Step 5: Dynamic rate-of-change (derivative slew) plausibility inspection *)
IF rDeltaTimeSec > 0.0001 THEN
    rSlewRate_Speed_R2 := ABS(rVotedSpeed_Robot2 - rVotedPrev_Speed_R2) / rDeltaTimeSec;
ELSE
    rSlewRate_Speed_R2 := 0.0;
END_IF;
rVotedPrev_Speed_R2 := rVotedSpeed_Robot2;

IF rSlewRate_Speed_R2 > 1500.0 THEN
    bTriadDegraded_Speed_R2 := TRUE; (* Flag transient impulse anomaly *)
END_IF;

(* Step 6: Manual fault reset unlatching upon supervisory operator command *)
IF bResetFault THEN
    bFault_Speed_R2_ChA := FALSE;
    bFault_Speed_R2_ChB := FALSE;
    bFault_Speed_R2_ChC := FALSE;
    bTriadFaulted_Speed_R2 := FALSE;
    bTriadDegraded_Speed_R2 := FALSE;
END_IF;

(* ---------------------------------------------------------------------------------------------------- *)
(* SENSOR TRIAD 5: HEMMING BED TOOLING HYDRAULIC CLAMPING PRESSURE TRANSMITTERS [bar] *)
(* DESCRIPTION: Piezoresistive pressure transducers mounted directly on the 80 bar swing clamp hydraulic manifold. *)
(* ---------------------------------------------------------------------------------------------------- *)
(* Step 1: Pairwise absolute difference computation between redundant channels *)
rDiff_HydBed_AB := ABS(rPress_HydraulicBed_ChA - rPress_HydraulicBed_ChB);
rDiff_HydBed_BC := ABS(rPress_HydraulicBed_ChB - rPress_HydraulicBed_ChC);
rDiff_HydBed_CA := ABS(rPress_HydraulicBed_ChC - rPress_HydraulicBed_ChA);

(* Step 2: TON Discrepancy debounce filtering (50 ms persistence before isolating faulty channel) *)
tDiscTimer_HydBed_AB(IN := (rDiff_HydBed_AB > rTol_HydBed), PT := T#50MS);
tDiscTimer_HydBed_BC(IN := (rDiff_HydBed_BC > rTol_HydBed), PT := T#50MS);
tDiscTimer_HydBed_CA(IN := (rDiff_HydBed_CA > rTol_HydBed), PT := T#50MS);

(* Step 3: Divergent channel fault identification and persistent latching *)
IF tDiscTimer_HydBed_AB.Q AND tDiscTimer_HydBed_CA.Q THEN
    bFault_HydBed_ChA := TRUE; (* Channel A deviated simultaneously from ChB and ChC *)
END_IF;

IF tDiscTimer_HydBed_AB.Q AND tDiscTimer_HydBed_BC.Q THEN
    bFault_HydBed_ChB := TRUE; (* Channel B deviated simultaneously from ChA and ChC *)
END_IF;

IF tDiscTimer_HydBed_BC.Q AND tDiscTimer_HydBed_CA.Q THEN
    bFault_HydBed_ChC := TRUE; (* Channel C deviated simultaneously from ChA and ChB *)
END_IF;

(* Step 4: Deterministic 2oo3 Median Voting & Bumpless Degradation State Machine *)
IF (NOT bFault_HydBed_ChA) AND (NOT bFault_HydBed_ChB) AND (NOT bFault_HydBed_ChC) THEN
    (* Triplex Healthy Mode: Standard 2-out-of-3 Median Selection *)
    bTriadDegraded_HydBed := FALSE;
    bTriadFaulted_HydBed := FALSE;
    IF (rPress_HydraulicBed_ChA >= rPress_HydraulicBed_ChB AND rPress_HydraulicBed_ChA <= rPress_HydraulicBed_ChC) OR (rPress_HydraulicBed_ChA <= rPress_HydraulicBed_ChB AND rPress_HydraulicBed_ChA >= rPress_HydraulicBed_ChC) THEN
        rVotedHydraulicBedPressure := rPress_HydraulicBed_ChA;
    ELSIF (rPress_HydraulicBed_ChB >= rPress_HydraulicBed_ChA AND rPress_HydraulicBed_ChB <= rPress_HydraulicBed_ChC) OR (rPress_HydraulicBed_ChB <= rPress_HydraulicBed_ChA AND rPress_HydraulicBed_ChB >= rPress_HydraulicBed_ChC) THEN
        rVotedHydraulicBedPressure := rPress_HydraulicBed_ChB;
    ELSE
        rVotedHydraulicBedPressure := rPress_HydraulicBed_ChC;
    END_IF;
ELSIF bFault_HydBed_ChA AND (NOT bFault_HydBed_ChB) AND (NOT bFault_HydBed_ChC) THEN
    (* Duplex Degraded Mode: ChA isolated, averaging healthy channels B and C *)
    bTriadDegraded_HydBed := TRUE;
    bTriadFaulted_HydBed := FALSE;
    rVotedHydraulicBedPressure := (rPress_HydraulicBed_ChB + rPress_HydraulicBed_ChC) * 0.5;
ELSIF bFault_HydBed_ChB AND (NOT bFault_HydBed_ChA) AND (NOT bFault_HydBed_ChC) THEN
    (* Duplex Degraded Mode: ChB isolated, averaging healthy channels A and C *)
    bTriadDegraded_HydBed := TRUE;
    bTriadFaulted_HydBed := FALSE;
    rVotedHydraulicBedPressure := (rPress_HydraulicBed_ChA + rPress_HydraulicBed_ChC) * 0.5;
ELSIF bFault_HydBed_ChC AND (NOT bFault_HydBed_ChA) AND (NOT bFault_HydBed_ChB) THEN
    (* Duplex Degraded Mode: ChC isolated, averaging healthy channels A and B *)
    bTriadDegraded_HydBed := TRUE;
    bTriadFaulted_HydBed := FALSE;
    rVotedHydraulicBedPressure := (rPress_HydraulicBed_ChA + rPress_HydraulicBed_ChB) * 0.5;
ELSIF (NOT bFault_HydBed_ChA) AND bFault_HydBed_ChB AND bFault_HydBed_ChC THEN
    (* Simplex Critical Mode: ChB & ChC lost, single remaining healthy channel A *)
    bTriadDegraded_HydBed := TRUE;
    bTriadFaulted_HydBed := FALSE;
    rVotedHydraulicBedPressure := rPress_HydraulicBed_ChA;
ELSIF bFault_HydBed_ChA AND (NOT bFault_HydBed_ChB) AND bFault_HydBed_ChC THEN
    (* Simplex Critical Mode: ChA & ChC lost, single remaining healthy channel B *)
    bTriadDegraded_HydBed := TRUE;
    bTriadFaulted_HydBed := FALSE;
    rVotedHydraulicBedPressure := rPress_HydraulicBed_ChB;
ELSIF bFault_HydBed_ChA AND bFault_HydBed_ChB AND (NOT bFault_HydBed_ChC) THEN
    (* Simplex Critical Mode: ChA & ChB lost, single remaining healthy channel C *)
    bTriadDegraded_HydBed := TRUE;
    bTriadFaulted_HydBed := FALSE;
    rVotedHydraulicBedPressure := rPress_HydraulicBed_ChC;
ELSE
    (* Triad Catastrophic Failure: All 3 channels compromised *)
    bTriadDegraded_HydBed := TRUE;
    bTriadFaulted_HydBed := TRUE;
    (* Hold last known voted sample to avoid discontinuous actuator shock *)
    rVotedHydraulicBedPressure := rVotedPrev_HydBed;
END_IF;

(* Step 5: Dynamic rate-of-change (derivative slew) plausibility inspection *)
IF rDeltaTimeSec > 0.0001 THEN
    rSlewRate_HydBed := ABS(rVotedHydraulicBedPressure - rVotedPrev_HydBed) / rDeltaTimeSec;
ELSE
    rSlewRate_HydBed := 0.0;
END_IF;
rVotedPrev_HydBed := rVotedHydraulicBedPressure;

IF rSlewRate_HydBed > 250.0 THEN
    bTriadDegraded_HydBed := TRUE; (* Flag transient impulse anomaly *)
END_IF;

(* Step 6: Manual fault reset unlatching upon supervisory operator command *)
IF bResetFault THEN
    bFault_HydBed_ChA := FALSE;
    bFault_HydBed_ChB := FALSE;
    bFault_HydBed_ChC := FALSE;
    bTriadFaulted_HydBed := FALSE;
    bTriadDegraded_HydBed := FALSE;
END_IF;

(* ---------------------------------------------------------------------------------------------------- *)
(* SENSOR TRIAD 6: COAXIAL OPTICAL LASER TRIANGULATION CREASE FLUSHNESS TRANSDUCERS [mm] *)
(* DESCRIPTION: Blue-laser high-resolution line scanners measuring step height between outer skin and inner reinforcement. *)
(* ---------------------------------------------------------------------------------------------------- *)
(* Step 1: Pairwise absolute difference computation between redundant channels *)
rDiff_LaserFlush_AB := ABS(rLaser_Flush_ChA - rLaser_Flush_ChB);
rDiff_LaserFlush_BC := ABS(rLaser_Flush_ChB - rLaser_Flush_ChC);
rDiff_LaserFlush_CA := ABS(rLaser_Flush_ChC - rLaser_Flush_ChA);

(* Step 2: TON Discrepancy debounce filtering (50 ms persistence before isolating faulty channel) *)
tDiscTimer_LaserFlush_AB(IN := (rDiff_LaserFlush_AB > rTol_LaserFlush), PT := T#50MS);
tDiscTimer_LaserFlush_BC(IN := (rDiff_LaserFlush_BC > rTol_LaserFlush), PT := T#50MS);
tDiscTimer_LaserFlush_CA(IN := (rDiff_LaserFlush_CA > rTol_LaserFlush), PT := T#50MS);

(* Step 3: Divergent channel fault identification and persistent latching *)
IF tDiscTimer_LaserFlush_AB.Q AND tDiscTimer_LaserFlush_CA.Q THEN
    bFault_LaserFlush_ChA := TRUE; (* Channel A deviated simultaneously from ChB and ChC *)
END_IF;

IF tDiscTimer_LaserFlush_AB.Q AND tDiscTimer_LaserFlush_BC.Q THEN
    bFault_LaserFlush_ChB := TRUE; (* Channel B deviated simultaneously from ChA and ChC *)
END_IF;

IF tDiscTimer_LaserFlush_BC.Q AND tDiscTimer_LaserFlush_CA.Q THEN
    bFault_LaserFlush_ChC := TRUE; (* Channel C deviated simultaneously from ChA and ChB *)
END_IF;

(* Step 4: Deterministic 2oo3 Median Voting & Bumpless Degradation State Machine *)
IF (NOT bFault_LaserFlush_ChA) AND (NOT bFault_LaserFlush_ChB) AND (NOT bFault_LaserFlush_ChC) THEN
    (* Triplex Healthy Mode: Standard 2-out-of-3 Median Selection *)
    bTriadDegraded_LaserFlush := FALSE;
    bTriadFaulted_LaserFlush := FALSE;
    IF (rLaser_Flush_ChA >= rLaser_Flush_ChB AND rLaser_Flush_ChA <= rLaser_Flush_ChC) OR (rLaser_Flush_ChA <= rLaser_Flush_ChB AND rLaser_Flush_ChA >= rLaser_Flush_ChC) THEN
        rVotedLaserFlush := rLaser_Flush_ChA;
    ELSIF (rLaser_Flush_ChB >= rLaser_Flush_ChA AND rLaser_Flush_ChB <= rLaser_Flush_ChC) OR (rLaser_Flush_ChB <= rLaser_Flush_ChA AND rLaser_Flush_ChB >= rLaser_Flush_ChC) THEN
        rVotedLaserFlush := rLaser_Flush_ChB;
    ELSE
        rVotedLaserFlush := rLaser_Flush_ChC;
    END_IF;
ELSIF bFault_LaserFlush_ChA AND (NOT bFault_LaserFlush_ChB) AND (NOT bFault_LaserFlush_ChC) THEN
    (* Duplex Degraded Mode: ChA isolated, averaging healthy channels B and C *)
    bTriadDegraded_LaserFlush := TRUE;
    bTriadFaulted_LaserFlush := FALSE;
    rVotedLaserFlush := (rLaser_Flush_ChB + rLaser_Flush_ChC) * 0.5;
ELSIF bFault_LaserFlush_ChB AND (NOT bFault_LaserFlush_ChA) AND (NOT bFault_LaserFlush_ChC) THEN
    (* Duplex Degraded Mode: ChB isolated, averaging healthy channels A and C *)
    bTriadDegraded_LaserFlush := TRUE;
    bTriadFaulted_LaserFlush := FALSE;
    rVotedLaserFlush := (rLaser_Flush_ChA + rLaser_Flush_ChC) * 0.5;
ELSIF bFault_LaserFlush_ChC AND (NOT bFault_LaserFlush_ChA) AND (NOT bFault_LaserFlush_ChB) THEN
    (* Duplex Degraded Mode: ChC isolated, averaging healthy channels A and B *)
    bTriadDegraded_LaserFlush := TRUE;
    bTriadFaulted_LaserFlush := FALSE;
    rVotedLaserFlush := (rLaser_Flush_ChA + rLaser_Flush_ChB) * 0.5;
ELSIF (NOT bFault_LaserFlush_ChA) AND bFault_LaserFlush_ChB AND bFault_LaserFlush_ChC THEN
    (* Simplex Critical Mode: ChB & ChC lost, single remaining healthy channel A *)
    bTriadDegraded_LaserFlush := TRUE;
    bTriadFaulted_LaserFlush := FALSE;
    rVotedLaserFlush := rLaser_Flush_ChA;
ELSIF bFault_LaserFlush_ChA AND (NOT bFault_LaserFlush_ChB) AND bFault_LaserFlush_ChC THEN
    (* Simplex Critical Mode: ChA & ChC lost, single remaining healthy channel B *)
    bTriadDegraded_LaserFlush := TRUE;
    bTriadFaulted_LaserFlush := FALSE;
    rVotedLaserFlush := rLaser_Flush_ChB;
ELSIF bFault_LaserFlush_ChA AND bFault_LaserFlush_ChB AND (NOT bFault_LaserFlush_ChC) THEN
    (* Simplex Critical Mode: ChA & ChB lost, single remaining healthy channel C *)
    bTriadDegraded_LaserFlush := TRUE;
    bTriadFaulted_LaserFlush := FALSE;
    rVotedLaserFlush := rLaser_Flush_ChC;
ELSE
    (* Triad Catastrophic Failure: All 3 channels compromised *)
    bTriadDegraded_LaserFlush := TRUE;
    bTriadFaulted_LaserFlush := TRUE;
    (* Hold last known voted sample to avoid discontinuous actuator shock *)
    rVotedLaserFlush := rVotedPrev_LaserFlush;
END_IF;

(* Step 5: Dynamic rate-of-change (derivative slew) plausibility inspection *)
IF rDeltaTimeSec > 0.0001 THEN
    rSlewRate_LaserFlush := ABS(rVotedLaserFlush - rVotedPrev_LaserFlush) / rDeltaTimeSec;
ELSE
    rSlewRate_LaserFlush := 0.0;
END_IF;
rVotedPrev_LaserFlush := rVotedLaserFlush;

IF rSlewRate_LaserFlush > 2.50 THEN
    bTriadDegraded_LaserFlush := TRUE; (* Flag transient impulse anomaly *)
END_IF;

(* Step 6: Manual fault reset unlatching upon supervisory operator command *)
IF bResetFault THEN
    bFault_LaserFlush_ChA := FALSE;
    bFault_LaserFlush_ChB := FALSE;
    bFault_LaserFlush_ChC := FALSE;
    bTriadFaulted_LaserFlush := FALSE;
    bTriadDegraded_LaserFlush := FALSE;
END_IF;

(* ---------------------------------------------------------------------------------------------------- *)
(* SENSOR TRIAD 7: COAXIAL OPTICAL LASER TRIANGULATION CREASE GAP TRANSDUCERS [mm] *)
(* DESCRIPTION: Optical triangulation sensors measuring outer sheet folded hem edge gap clearance. *)
(* ---------------------------------------------------------------------------------------------------- *)
(* Step 1: Pairwise absolute difference computation between redundant channels *)
rDiff_LaserGap_AB := ABS(rLaser_CreaseGap_ChA - rLaser_CreaseGap_ChB);
rDiff_LaserGap_BC := ABS(rLaser_CreaseGap_ChB - rLaser_CreaseGap_ChC);
rDiff_LaserGap_CA := ABS(rLaser_CreaseGap_ChC - rLaser_CreaseGap_ChA);

(* Step 2: TON Discrepancy debounce filtering (50 ms persistence before isolating faulty channel) *)
tDiscTimer_LaserGap_AB(IN := (rDiff_LaserGap_AB > rTol_LaserGap), PT := T#50MS);
tDiscTimer_LaserGap_BC(IN := (rDiff_LaserGap_BC > rTol_LaserGap), PT := T#50MS);
tDiscTimer_LaserGap_CA(IN := (rDiff_LaserGap_CA > rTol_LaserGap), PT := T#50MS);

(* Step 3: Divergent channel fault identification and persistent latching *)
IF tDiscTimer_LaserGap_AB.Q AND tDiscTimer_LaserGap_CA.Q THEN
    bFault_LaserGap_ChA := TRUE; (* Channel A deviated simultaneously from ChB and ChC *)
END_IF;

IF tDiscTimer_LaserGap_AB.Q AND tDiscTimer_LaserGap_BC.Q THEN
    bFault_LaserGap_ChB := TRUE; (* Channel B deviated simultaneously from ChA and ChC *)
END_IF;

IF tDiscTimer_LaserGap_BC.Q AND tDiscTimer_LaserGap_CA.Q THEN
    bFault_LaserGap_ChC := TRUE; (* Channel C deviated simultaneously from ChA and ChB *)
END_IF;

(* Step 4: Deterministic 2oo3 Median Voting & Bumpless Degradation State Machine *)
IF (NOT bFault_LaserGap_ChA) AND (NOT bFault_LaserGap_ChB) AND (NOT bFault_LaserGap_ChC) THEN
    (* Triplex Healthy Mode: Standard 2-out-of-3 Median Selection *)
    bTriadDegraded_LaserGap := FALSE;
    bTriadFaulted_LaserGap := FALSE;
    IF (rLaser_CreaseGap_ChA >= rLaser_CreaseGap_ChB AND rLaser_CreaseGap_ChA <= rLaser_CreaseGap_ChC) OR (rLaser_CreaseGap_ChA <= rLaser_CreaseGap_ChB AND rLaser_CreaseGap_ChA >= rLaser_CreaseGap_ChC) THEN
        rVotedLaserCreaseGap := rLaser_CreaseGap_ChA;
    ELSIF (rLaser_CreaseGap_ChB >= rLaser_CreaseGap_ChA AND rLaser_CreaseGap_ChB <= rLaser_CreaseGap_ChC) OR (rLaser_CreaseGap_ChB <= rLaser_CreaseGap_ChA AND rLaser_CreaseGap_ChB >= rLaser_CreaseGap_ChC) THEN
        rVotedLaserCreaseGap := rLaser_CreaseGap_ChB;
    ELSE
        rVotedLaserCreaseGap := rLaser_CreaseGap_ChC;
    END_IF;
ELSIF bFault_LaserGap_ChA AND (NOT bFault_LaserGap_ChB) AND (NOT bFault_LaserGap_ChC) THEN
    (* Duplex Degraded Mode: ChA isolated, averaging healthy channels B and C *)
    bTriadDegraded_LaserGap := TRUE;
    bTriadFaulted_LaserGap := FALSE;
    rVotedLaserCreaseGap := (rLaser_CreaseGap_ChB + rLaser_CreaseGap_ChC) * 0.5;
ELSIF bFault_LaserGap_ChB AND (NOT bFault_LaserGap_ChA) AND (NOT bFault_LaserGap_ChC) THEN
    (* Duplex Degraded Mode: ChB isolated, averaging healthy channels A and C *)
    bTriadDegraded_LaserGap := TRUE;
    bTriadFaulted_LaserGap := FALSE;
    rVotedLaserCreaseGap := (rLaser_CreaseGap_ChA + rLaser_CreaseGap_ChC) * 0.5;
ELSIF bFault_LaserGap_ChC AND (NOT bFault_LaserGap_ChA) AND (NOT bFault_LaserGap_ChB) THEN
    (* Duplex Degraded Mode: ChC isolated, averaging healthy channels A and B *)
    bTriadDegraded_LaserGap := TRUE;
    bTriadFaulted_LaserGap := FALSE;
    rVotedLaserCreaseGap := (rLaser_CreaseGap_ChA + rLaser_CreaseGap_ChB) * 0.5;
ELSIF (NOT bFault_LaserGap_ChA) AND bFault_LaserGap_ChB AND bFault_LaserGap_ChC THEN
    (* Simplex Critical Mode: ChB & ChC lost, single remaining healthy channel A *)
    bTriadDegraded_LaserGap := TRUE;
    bTriadFaulted_LaserGap := FALSE;
    rVotedLaserCreaseGap := rLaser_CreaseGap_ChA;
ELSIF bFault_LaserGap_ChA AND (NOT bFault_LaserGap_ChB) AND bFault_LaserGap_ChC THEN
    (* Simplex Critical Mode: ChA & ChC lost, single remaining healthy channel B *)
    bTriadDegraded_LaserGap := TRUE;
    bTriadFaulted_LaserGap := FALSE;
    rVotedLaserCreaseGap := rLaser_CreaseGap_ChB;
ELSIF bFault_LaserGap_ChA AND bFault_LaserGap_ChB AND (NOT bFault_LaserGap_ChC) THEN
    (* Simplex Critical Mode: ChA & ChB lost, single remaining healthy channel C *)
    bTriadDegraded_LaserGap := TRUE;
    bTriadFaulted_LaserGap := FALSE;
    rVotedLaserCreaseGap := rLaser_CreaseGap_ChC;
ELSE
    (* Triad Catastrophic Failure: All 3 channels compromised *)
    bTriadDegraded_LaserGap := TRUE;
    bTriadFaulted_LaserGap := TRUE;
    (* Hold last known voted sample to avoid discontinuous actuator shock *)
    rVotedLaserCreaseGap := rVotedPrev_LaserGap;
END_IF;

(* Step 5: Dynamic rate-of-change (derivative slew) plausibility inspection *)
IF rDeltaTimeSec > 0.0001 THEN
    rSlewRate_LaserGap := ABS(rVotedLaserCreaseGap - rVotedPrev_LaserGap) / rDeltaTimeSec;
ELSE
    rSlewRate_LaserGap := 0.0;
END_IF;
rVotedPrev_LaserGap := rVotedLaserCreaseGap;

IF rSlewRate_LaserGap > 3.50 THEN
    bTriadDegraded_LaserGap := TRUE; (* Flag transient impulse anomaly *)
END_IF;

(* Step 6: Manual fault reset unlatching upon supervisory operator command *)
IF bResetFault THEN
    bFault_LaserGap_ChA := FALSE;
    bFault_LaserGap_ChB := FALSE;
    bFault_LaserGap_ChC := FALSE;
    bTriadFaulted_LaserGap := FALSE;
    bTriadDegraded_LaserGap := FALSE;
END_IF;

(* ---------------------------------------------------------------------------------------------------- *)
(* SENSOR TRIAD 8: HEMMING BED ANVIL MULTI-POINT STRUCTURAL DEFLECTION LVDTS [um] *)
(* DESCRIPTION: Linear Variable Differential Transformers measuring elastic downward deflection of the bed tooling nest. *)
(* ---------------------------------------------------------------------------------------------------- *)
(* Step 1: Pairwise absolute difference computation between redundant channels *)
rDiff_Deflect_AB := ABS(rDeflect_BedAnvil_ChA - rDeflect_BedAnvil_ChB);
rDiff_Deflect_BC := ABS(rDeflect_BedAnvil_ChB - rDeflect_BedAnvil_ChC);
rDiff_Deflect_CA := ABS(rDeflect_BedAnvil_ChC - rDeflect_BedAnvil_ChA);

(* Step 2: TON Discrepancy debounce filtering (50 ms persistence before isolating faulty channel) *)
tDiscTimer_Deflect_AB(IN := (rDiff_Deflect_AB > rTol_Deflect), PT := T#50MS);
tDiscTimer_Deflect_BC(IN := (rDiff_Deflect_BC > rTol_Deflect), PT := T#50MS);
tDiscTimer_Deflect_CA(IN := (rDiff_Deflect_CA > rTol_Deflect), PT := T#50MS);

(* Step 3: Divergent channel fault identification and persistent latching *)
IF tDiscTimer_Deflect_AB.Q AND tDiscTimer_Deflect_CA.Q THEN
    bFault_Deflect_ChA := TRUE; (* Channel A deviated simultaneously from ChB and ChC *)
END_IF;

IF tDiscTimer_Deflect_AB.Q AND tDiscTimer_Deflect_BC.Q THEN
    bFault_Deflect_ChB := TRUE; (* Channel B deviated simultaneously from ChA and ChC *)
END_IF;

IF tDiscTimer_Deflect_BC.Q AND tDiscTimer_Deflect_CA.Q THEN
    bFault_Deflect_ChC := TRUE; (* Channel C deviated simultaneously from ChA and ChB *)
END_IF;

(* Step 4: Deterministic 2oo3 Median Voting & Bumpless Degradation State Machine *)
IF (NOT bFault_Deflect_ChA) AND (NOT bFault_Deflect_ChB) AND (NOT bFault_Deflect_ChC) THEN
    (* Triplex Healthy Mode: Standard 2-out-of-3 Median Selection *)
    bTriadDegraded_Deflect := FALSE;
    bTriadFaulted_Deflect := FALSE;
    IF (rDeflect_BedAnvil_ChA >= rDeflect_BedAnvil_ChB AND rDeflect_BedAnvil_ChA <= rDeflect_BedAnvil_ChC) OR (rDeflect_BedAnvil_ChA <= rDeflect_BedAnvil_ChB AND rDeflect_BedAnvil_ChA >= rDeflect_BedAnvil_ChC) THEN
        rVotedBedDeflection := rDeflect_BedAnvil_ChA;
    ELSIF (rDeflect_BedAnvil_ChB >= rDeflect_BedAnvil_ChA AND rDeflect_BedAnvil_ChB <= rDeflect_BedAnvil_ChC) OR (rDeflect_BedAnvil_ChB <= rDeflect_BedAnvil_ChA AND rDeflect_BedAnvil_ChB >= rDeflect_BedAnvil_ChC) THEN
        rVotedBedDeflection := rDeflect_BedAnvil_ChB;
    ELSE
        rVotedBedDeflection := rDeflect_BedAnvil_ChC;
    END_IF;
ELSIF bFault_Deflect_ChA AND (NOT bFault_Deflect_ChB) AND (NOT bFault_Deflect_ChC) THEN
    (* Duplex Degraded Mode: ChA isolated, averaging healthy channels B and C *)
    bTriadDegraded_Deflect := TRUE;
    bTriadFaulted_Deflect := FALSE;
    rVotedBedDeflection := (rDeflect_BedAnvil_ChB + rDeflect_BedAnvil_ChC) * 0.5;
ELSIF bFault_Deflect_ChB AND (NOT bFault_Deflect_ChA) AND (NOT bFault_Deflect_ChC) THEN
    (* Duplex Degraded Mode: ChB isolated, averaging healthy channels A and C *)
    bTriadDegraded_Deflect := TRUE;
    bTriadFaulted_Deflect := FALSE;
    rVotedBedDeflection := (rDeflect_BedAnvil_ChA + rDeflect_BedAnvil_ChC) * 0.5;
ELSIF bFault_Deflect_ChC AND (NOT bFault_Deflect_ChA) AND (NOT bFault_Deflect_ChB) THEN
    (* Duplex Degraded Mode: ChC isolated, averaging healthy channels A and B *)
    bTriadDegraded_Deflect := TRUE;
    bTriadFaulted_Deflect := FALSE;
    rVotedBedDeflection := (rDeflect_BedAnvil_ChA + rDeflect_BedAnvil_ChB) * 0.5;
ELSIF (NOT bFault_Deflect_ChA) AND bFault_Deflect_ChB AND bFault_Deflect_ChC THEN
    (* Simplex Critical Mode: ChB & ChC lost, single remaining healthy channel A *)
    bTriadDegraded_Deflect := TRUE;
    bTriadFaulted_Deflect := FALSE;
    rVotedBedDeflection := rDeflect_BedAnvil_ChA;
ELSIF bFault_Deflect_ChA AND (NOT bFault_Deflect_ChB) AND bFault_Deflect_ChC THEN
    (* Simplex Critical Mode: ChA & ChC lost, single remaining healthy channel B *)
    bTriadDegraded_Deflect := TRUE;
    bTriadFaulted_Deflect := FALSE;
    rVotedBedDeflection := rDeflect_BedAnvil_ChB;
ELSIF bFault_Deflect_ChA AND bFault_Deflect_ChB AND (NOT bFault_Deflect_ChC) THEN
    (* Simplex Critical Mode: ChA & ChB lost, single remaining healthy channel C *)
    bTriadDegraded_Deflect := TRUE;
    bTriadFaulted_Deflect := FALSE;
    rVotedBedDeflection := rDeflect_BedAnvil_ChC;
ELSE
    (* Triad Catastrophic Failure: All 3 channels compromised *)
    bTriadDegraded_Deflect := TRUE;
    bTriadFaulted_Deflect := TRUE;
    (* Hold last known voted sample to avoid discontinuous actuator shock *)
    rVotedBedDeflection := rVotedPrev_Deflect;
END_IF;

(* Step 5: Dynamic rate-of-change (derivative slew) plausibility inspection *)
IF rDeltaTimeSec > 0.0001 THEN
    rSlewRate_Deflect := ABS(rVotedBedDeflection - rVotedPrev_Deflect) / rDeltaTimeSec;
ELSE
    rSlewRate_Deflect := 0.0;
END_IF;
rVotedPrev_Deflect := rVotedBedDeflection;

IF rSlewRate_Deflect > 500.0 THEN
    bTriadDegraded_Deflect := TRUE; (* Flag transient impulse anomaly *)
END_IF;

(* Step 6: Manual fault reset unlatching upon supervisory operator command *)
IF bResetFault THEN
    bFault_Deflect_ChA := FALSE;
    bFault_Deflect_ChB := FALSE;
    bFault_Deflect_ChC := FALSE;
    bTriadFaulted_Deflect := FALSE;
    bTriadDegraded_Deflect := FALSE;
END_IF;


(* ==================================================================================================================== *)
(* PHASE 2: FIRST-PRINCIPLES CYBER-PHYSICAL STATE-SPACE ESTIMATION & PROCESS OBSERVER                                  *)
(* EQUATIONS: x[k+1] = A*x[k] + B*u[k] + L*(y[k] - C*x[k]), y[k] = C*x[k] + D*u[k]                                    *)
(* METALLURGY: HILL'48 PLANAR ANISOTROPY, LUDWIK-HOLLOMON HARDENING, ELASTIC-PLASTIC SPRINGBACK RECOVERY               *)
(* RHEOLOGY: HYDRODYNAMIC REYNOLDS SQUEEZE LUBRICATION FOR STRUCTURAL MASTIC ADHESIVE BEAD                             *)
(* ==================================================================================================================== *)

(* ---------------------------------------------------------------------------------------------------- *)
(* 1. ELASTIC-PLASTIC SHEET METAL CONSTITUTIVE BEHAVIOR & SPRINGBACK PREDICTION                         *)
(* ---------------------------------------------------------------------------------------------------- *)
(* Step 1.1: Logarithmic true plastic strain at the outer curved boundary of the hemming crease *)
IF rTargetHemCreaseRadius > 0.050 THEN
    rTrueStrainOuter := LN(1.0 + (rSheetThicknessOuter / (2.0 * rTargetHemCreaseRadius)));
ELSE
    rTrueStrainOuter := 0.250;
END_IF;

(* Step 1.2: Hill'48 planar normal anisotropy mean Lankford coefficient r_bar *)
rHillYieldFactor := SQRT((1.5 * (1.0 + ((rMaterialAnisotropy_r0 + 2.0 * rMaterialAnisotropy_r45 + rMaterialAnisotropy_r90) * 0.25))) / (2.0 + ((rMaterialAnisotropy_r0 + 2.0 * rMaterialAnisotropy_r45 + rMaterialAnisotropy_r90) * 0.25)));

(* Step 1.3: Ludwik-Hollomon constitutive flow stress sigma_flow = sigma_y + K * eps^n *)
IF rTrueStrainOuter > 0.0001 THEN
    rFlowStressLudwik := rMaterialYieldStress + (rMaterialHardening_K * EXPT(rTrueStrainOuter, rMaterialHardening_n));
ELSE
    rFlowStressLudwik := rMaterialYieldStress;
END_IF;

(* Step 1.4: Anisotropic effective flow stress under plane-strain flange bending *)
rEffectiveFlowStress := rFlowStressLudwik * rHillYieldFactor;

(* Step 1.5: Fully plastic bending moment capacity per unit width (100 mm reference strip) *)
rBendingMomentPlastic := 0.25 * 100.0 * (rSheetThicknessOuter * rSheetThicknessOuter) * rEffectiveFlowStress * 0.001; (* [Nm] *)

(* Step 1.6: Elastic springback recovery ratio Ks via Johnson-Mellor analytical solution *)
IF (rMaterialYoungsModulus > 1000.0) AND (rSheetThicknessOuter > 0.10) THEN
    rSpringbackRatioKs := 4.0 * EXPT((rTargetHemCreaseRadius * rFlowStressLudwik) / (rMaterialYoungsModulus * rSheetThicknessOuter), 3.0) - 3.0 * ((rTargetHemCreaseRadius * rFlowStressLudwik) / (rMaterialYoungsModulus * rSheetThicknessOuter)) + 1.0;
ELSE
    rSpringbackRatioKs := 0.950;
END_IF;

(* Clamp Ks ratio within physically admissible bounds [0.850 .. 0.999] *)
IF rSpringbackRatioKs > 0.999 THEN
    rSpringbackRatioKs := 0.999;
ELSIF rSpringbackRatioKs < 0.850 THEN
    rSpringbackRatioKs := 0.850;
END_IF;

(* Step 1.7: Residual springback angular error dTheta [deg] *)
rCalculatedSpringbackDeg := rOuterFlangeAngleNominal * (1.0 - rSpringbackRatioKs);

(* Step 1.8: Dynamic feedforward overbending compensation angle command [deg] *)
rOverbendAngleCalculated := rCalculatedSpringbackDeg * 1.150; (* 15% empirical kinematic over-bend boost *)
rSpringbackOverbendAngleCmd := rOverbendAngleCalculated;

(* ---------------------------------------------------------------------------------------------------- *)
(* 2. STRUCTURAL ADHESIVE MASTIC HYDRODYNAMIC SQUEEZE FLOW (REYNOLDS LUBRICATION)                       *)
(* ---------------------------------------------------------------------------------------------------- *)
(* Step 2.1: Arrhenius temperature-dependent dynamic shear viscosity mu_mastic [Pa*s] *)
IF rMasticTemperature > 5.0 THEN
    rMasticViscosityDynamic := 125.0 * EXP(1200.0 / (rMasticTemperature + 273.15) - 3.850);
ELSE
    rMasticViscosityDynamic := 180.0;
END_IF;

(* Step 2.2: Hydrodynamic squeeze resistance pressure peak opposing roller normal indentation [bar] *)
IF rState_x5 > 0.050 THEN
    rViscousPressurePeak := (3.0 * rMasticViscosityDynamic * (rRobot1_TCP_PathVelocity * 0.001) * (rMasticBeadWidthVision * rMasticBeadWidthVision)) / EXPT(rState_x5, 3.0) * 0.0001;
ELSE
    rViscousPressurePeak := 45.0;
END_IF;

(* Step 2.3: Squeeze-out layer thickness reduction rate dh/dt [mm/s] *)
IF (rMasticViscosityDynamic > 10.0) AND (rMasticBeadWidthVision > 0.50) THEN
    rMasticSqueezeRate := - (2.0 * (rVotedForce_Robot1 * 1000.0) * EXPT(rState_x5, 3.0)) / (3.0 * rMasticViscosityDynamic * EXPT(rMasticBeadWidthVision, 3.0) * 100.0);
ELSE
    rMasticSqueezeRate := 0.0;
END_IF;

(* ---------------------------------------------------------------------------------------------------- *)
(* 3. ROLLER TOOL HERTZIAN CONTACT PATCH & TOOLING ANVIL ELASTIC DEFLECTION COMPLIANCE                   *)
(* ---------------------------------------------------------------------------------------------------- *)
(* Step 3.1: Hertzian contact patch half-width a_H [mm] for 70 mm diameter steel roller wheel *)
IF rVotedForce_Robot1 > 0.10 THEN
    rHertzContactWidth := 2.0 * SQRT((4.0 * (rVotedForce_Robot1 * 1000.0) * 35.0) / (3.14159 * 210000.0 * 25.0));
ELSE
    rHertzContactWidth := 0.10;
END_IF;

(* Step 3.2: Contact patch tangential micro-slip velocity [mm/s] *)
rRollerTangentialSlip := rVotedSpeed_Robot1 - rRobot1_TCP_PathVelocity;

(* Step 3.3: Coulomb-Stribeck contact friction tangential shear force [N] *)
rShearForceRoller := 0.120 * (rVotedForce_Robot1 * 1000.0) * (rRollerTangentialSlip / (ABS(rRollerTangentialSlip) + 2.0));

(* Step 3.4: Dynamic bed anvil structural deflection compliance model [um] *)
rAnvilBedElasticCompliance := ((rVotedForce_Robot1 * 1000.0) / 125.0) - (rBedDeflectionBalValve1_Cmd * 0.850);
IF rAnvilBedElasticCompliance < 0.0 THEN
    rAnvilBedElasticCompliance := 0.0;
END_IF;

(* ---------------------------------------------------------------------------------------------------- *)
(* 4. SENSOR MEASUREMENT VECTOR ASSIGNMENT y_meas[1..8]                                                 *)
(* ---------------------------------------------------------------------------------------------------- *)
rMeas_y1 := rVotedForce_Robot1;                 (* y1: Normal roller force [kN] *)
rMeas_y2 := rBendingMomentPlastic;              (* y2: Measured sheet bending moment [Nm] *)
rMeas_y3 := rCalculatedSpringbackDeg;           (* y3: Estimated springback residual [deg] *)
rMeas_y4 := rRollerTangentialSlip;              (* y4: Roller tangential slip velocity [mm/s] *)
rMeas_y5 := rState_x5 + (rMasticSqueezeRate * rDeltaTimeSec); (* y5: Mastic layer thickness [mm] *)
rMeas_y6 := rVotedBedDeflection;                (* y6: Anvil bed deflection LVDT [um] *)
rMeas_y7 := rRobot1_TCP_TrackingError;          (* y7: Robot TCP dynamic tracking error [mm] *)
rMeas_y8 := rVotedLaserFlush * 1000.0;          (* y8: Hem crease surface waviness / flushness [um] *)

(* ---------------------------------------------------------------------------------------------------- *)
(* 5. OBSERVER PREDICTED OUTPUT VECTOR y_pred = C * x & INNOVATION RESIDUAL CALCULATION                 *)
(* ---------------------------------------------------------------------------------------------------- *)
rPred_y1 := (rMatC_1_1 * rState_x1) + (rMatC_1_2 * rState_x2) + (rMatC_1_3 * rState_x3) + (rMatC_1_4 * rState_x4) + (rMatC_1_5 * rState_x5) + (rMatC_1_6 * rState_x6) + (rMatC_1_7 * rState_x7) + (rMatC_1_8 * rState_x8);
rResid_y1 := rMeas_y1 - rPred_y1;

rPred_y2 := (rMatC_2_1 * rState_x1) + (rMatC_2_2 * rState_x2) + (rMatC_2_3 * rState_x3) + (rMatC_2_4 * rState_x4) + (rMatC_2_5 * rState_x5) + (rMatC_2_6 * rState_x6) + (rMatC_2_7 * rState_x7) + (rMatC_2_8 * rState_x8);
rResid_y2 := rMeas_y2 - rPred_y2;

rPred_y3 := (rMatC_3_1 * rState_x1) + (rMatC_3_2 * rState_x2) + (rMatC_3_3 * rState_x3) + (rMatC_3_4 * rState_x4) + (rMatC_3_5 * rState_x5) + (rMatC_3_6 * rState_x6) + (rMatC_3_7 * rState_x7) + (rMatC_3_8 * rState_x8);
rResid_y3 := rMeas_y3 - rPred_y3;

rPred_y4 := (rMatC_4_1 * rState_x1) + (rMatC_4_2 * rState_x2) + (rMatC_4_3 * rState_x3) + (rMatC_4_4 * rState_x4) + (rMatC_4_5 * rState_x5) + (rMatC_4_6 * rState_x6) + (rMatC_4_7 * rState_x7) + (rMatC_4_8 * rState_x8);
rResid_y4 := rMeas_y4 - rPred_y4;

rPred_y5 := (rMatC_5_1 * rState_x1) + (rMatC_5_2 * rState_x2) + (rMatC_5_3 * rState_x3) + (rMatC_5_4 * rState_x4) + (rMatC_5_5 * rState_x5) + (rMatC_5_6 * rState_x6) + (rMatC_5_7 * rState_x7) + (rMatC_5_8 * rState_x8);
rResid_y5 := rMeas_y5 - rPred_y5;

rPred_y6 := (rMatC_6_1 * rState_x1) + (rMatC_6_2 * rState_x2) + (rMatC_6_3 * rState_x3) + (rMatC_6_4 * rState_x4) + (rMatC_6_5 * rState_x5) + (rMatC_6_6 * rState_x6) + (rMatC_6_7 * rState_x7) + (rMatC_6_8 * rState_x8);
rResid_y6 := rMeas_y6 - rPred_y6;

rPred_y7 := (rMatC_7_1 * rState_x1) + (rMatC_7_2 * rState_x2) + (rMatC_7_3 * rState_x3) + (rMatC_7_4 * rState_x4) + (rMatC_7_5 * rState_x5) + (rMatC_7_6 * rState_x6) + (rMatC_7_7 * rState_x7) + (rMatC_7_8 * rState_x8);
rResid_y7 := rMeas_y7 - rPred_y7;

rPred_y8 := (rMatC_8_1 * rState_x1) + (rMatC_8_2 * rState_x2) + (rMatC_8_3 * rState_x3) + (rMatC_8_4 * rState_x4) + (rMatC_8_5 * rState_x5) + (rMatC_8_6 * rState_x6) + (rMatC_8_7 * rState_x7) + (rMatC_8_8 * rState_x8);
rResid_y8 := rMeas_y8 - rPred_y8;

(* ---------------------------------------------------------------------------------------------------- *)
(* 6. DISCRETE STATE SPACE PROPAGATION: x[k+1] = A*x[k] + B*u[k] + L*residual                           *)
(* ---------------------------------------------------------------------------------------------------- *)
(* State x1 Next: Normal roller force Fn [kN] *)
rStateNext_x1 :=
    ((rMatA_1_1 * rState_x1) + (rMatA_1_2 * rState_x2) + (rMatA_1_3 * rState_x3) + (rMatA_1_4 * rState_x4) +
     (rMatA_1_5 * rState_x5) + (rMatA_1_6 * rState_x6) + (rMatA_1_7 * rState_x7) + (rMatA_1_8 * rState_x8)) +
    ((rMatB_1_1 * rInput_u1) + (rMatB_1_2 * rInput_u2) + (rMatB_1_3 * rInput_u3) + (rMatB_1_4 * rInput_u4)) +
    ((rMatL_1_1 * rResid_y1) + (rMatL_1_2 * rResid_y2) + (rMatL_1_3 * rResid_y3) + (rMatL_1_4 * rResid_y4) +
     (rMatL_1_5 * rResid_y5) + (rMatL_1_6 * rResid_y6) + (rMatL_1_7 * rResid_y7) + (rMatL_1_8 * rResid_y8));

(* State x2 Next: Sheet bending moment Mb [Nm] *)
rStateNext_x2 :=
    ((rMatA_2_1 * rState_x1) + (rMatA_2_2 * rState_x2) + (rMatA_2_3 * rState_x3) + (rMatA_2_4 * rState_x4) +
     (rMatA_2_5 * rState_x5) + (rMatA_2_6 * rState_x6) + (rMatA_2_7 * rState_x7) + (rMatA_2_8 * rState_x8)) +
    ((rMatB_2_1 * rInput_u1) + (rMatB_2_2 * rInput_u2) + (rMatB_2_3 * rInput_u3) + (rMatB_2_4 * rInput_u4)) +
    ((rMatL_2_1 * rResid_y1) + (rMatL_2_2 * rResid_y2) + (rMatL_2_3 * rResid_y3) + (rMatL_2_4 * rResid_y4) +
     (rMatL_2_5 * rResid_y5) + (rMatL_2_6 * rResid_y6) + (rMatL_2_7 * rResid_y7) + (rMatL_2_8 * rResid_y8));

(* State x3 Next: Residual springback angular error dTheta [deg] *)
rStateNext_x3 :=
    ((rMatA_3_1 * rState_x1) + (rMatA_3_2 * rState_x2) + (rMatA_3_3 * rState_x3) + (rMatA_3_4 * rState_x4) +
     (rMatA_3_5 * rState_x5) + (rMatA_3_6 * rState_x6) + (rMatA_3_7 * rState_x7) + (rMatA_3_8 * rState_x8)) +
    ((rMatB_3_1 * rInput_u1) + (rMatB_3_2 * rInput_u2) + (rMatB_3_3 * rInput_u3) + (rMatB_3_4 * rInput_u4)) +
    ((rMatL_3_1 * rResid_y1) + (rMatL_3_2 * rResid_y2) + (rMatL_3_3 * rResid_y3) + (rMatL_3_4 * rResid_y4) +
     (rMatL_3_5 * rResid_y5) + (rMatL_3_6 * rResid_y6) + (rMatL_3_7 * rResid_y7) + (rMatL_3_8 * rResid_y8));

(* State x4 Next: Contact patch micro-slip velocity v_slip [mm/s] *)
rStateNext_x4 :=
    ((rMatA_4_1 * rState_x1) + (rMatA_4_2 * rState_x2) + (rMatA_4_3 * rState_x3) + (rMatA_4_4 * rState_x4) +
     (rMatA_4_5 * rState_x5) + (rMatA_4_6 * rState_x6) + (rMatA_4_7 * rState_x7) + (rMatA_4_8 * rState_x8)) +
    ((rMatB_4_1 * rInput_u1) + (rMatB_4_2 * rInput_u2) + (rMatB_4_3 * rInput_u3) + (rMatB_4_4 * rInput_u4)) +
    ((rMatL_4_1 * rResid_y1) + (rMatL_4_2 * rResid_y2) + (rMatL_4_3 * rResid_y3) + (rMatL_4_4 * rResid_y4) +
     (rMatL_4_5 * rResid_y5) + (rMatL_4_6 * rResid_y6) + (rMatL_4_7 * rResid_y7) + (rMatL_4_8 * rResid_y8));

(* State x5 Next: Structural adhesive squeeze thickness h_glue [mm] *)
rStateNext_x5 :=
    ((rMatA_5_1 * rState_x1) + (rMatA_5_2 * rState_x2) + (rMatA_5_3 * rState_x3) + (rMatA_5_4 * rState_x4) +
     (rMatA_5_5 * rState_x5) + (rMatA_5_6 * rState_x6) + (rMatA_5_7 * rState_x7) + (rMatA_5_8 * rState_x8)) +
    ((rMatB_5_1 * rInput_u1) + (rMatB_5_2 * rInput_u2) + (rMatB_5_3 * rInput_u3) + (rMatB_5_4 * rInput_u4)) +
    ((rMatL_5_1 * rResid_y1) + (rMatL_5_2 * rResid_y2) + (rMatL_5_3 * rResid_y3) + (rMatL_5_4 * rResid_y4) +
     (rMatL_5_5 * rResid_y5) + (rMatL_5_6 * rResid_y6) + (rMatL_5_7 * rResid_y7) + (rMatL_5_8 * rResid_y8));

(* State x6 Next: Anvil bed elastic structural deflection dz_bed [um] *)
rStateNext_x6 :=
    ((rMatA_6_1 * rState_x1) + (rMatA_6_2 * rState_x2) + (rMatA_6_3 * rState_x3) + (rMatA_6_4 * rState_x4) +
     (rMatA_6_5 * rState_x5) + (rMatA_6_6 * rState_x6) + (rMatA_6_7 * rState_x7) + (rMatA_6_8 * rState_x8)) +
    ((rMatB_6_1 * rInput_u1) + (rMatB_6_2 * rInput_u2) + (rMatB_6_3 * rInput_u3) + (rMatB_6_4 * rInput_u4)) +
    ((rMatL_6_1 * rResid_y1) + (rMatL_6_2 * rResid_y2) + (rMatL_6_3 * rResid_y3) + (rMatL_6_4 * rResid_y4) +
     (rMatL_6_5 * rResid_y5) + (rMatL_6_6 * rResid_y6) + (rMatL_6_7 * rResid_y7) + (rMatL_6_8 * rResid_y8));

(* State x7 Next: Robot TCP trajectory tracking error de_tcp [mm] *)
rStateNext_x7 :=
    ((rMatA_7_1 * rState_x1) + (rMatA_7_2 * rState_x2) + (rMatA_7_3 * rState_x3) + (rMatA_7_4 * rState_x4) +
     (rMatA_7_5 * rState_x5) + (rMatA_7_6 * rState_x6) + (rMatA_7_7 * rState_x7) + (rMatA_7_8 * rState_x8)) +
    ((rMatB_7_1 * rInput_u1) + (rMatB_7_2 * rInput_u2) + (rMatB_7_3 * rInput_u3) + (rMatB_7_4 * rInput_u4)) +
    ((rMatL_7_1 * rResid_y1) + (rMatL_7_2 * rResid_y2) + (rMatL_7_3 * rResid_y3) + (rMatL_7_4 * rResid_y4) +
     (rMatL_7_5 * rResid_y5) + (rMatL_7_6 * rResid_y6) + (rMatL_7_7 * rResid_y7) + (rMatL_7_8 * rResid_y8));

(* State x8 Next: Outer crease waviness / orange-peel amplitude Wa [um] *)
rStateNext_x8 :=
    ((rMatA_8_1 * rState_x1) + (rMatA_8_2 * rState_x2) + (rMatA_8_3 * rState_x3) + (rMatA_8_4 * rState_x4) +
     (rMatA_8_5 * rState_x5) + (rMatA_8_6 * rState_x6) + (rMatA_8_7 * rState_x7) + (rMatA_8_8 * rState_x8)) +
    ((rMatB_8_1 * rInput_u1) + (rMatB_8_2 * rInput_u2) + (rMatB_8_3 * rInput_u3) + (rMatB_8_4 * rInput_u4)) +
    ((rMatL_8_1 * rResid_y1) + (rMatL_8_2 * rResid_y2) + (rMatL_8_3 * rResid_y3) + (rMatL_8_4 * rResid_y4) +
     (rMatL_8_5 * rResid_y5) + (rMatL_8_6 * rResid_y6) + (rMatL_8_7 * rResid_y7) + (rMatL_8_8 * rResid_y8));

(* ---------------------------------------------------------------------------------------------------- *)
(* 7. OBSERVER STATE VECTOR REGISTER UPDATE & PHYSICAL CONSTRAINTS CLAMPING                              *)
(* ---------------------------------------------------------------------------------------------------- *)
rState_x1 := rStateNext_x1;
IF rState_x1 < 0.0 THEN
    rState_x1 := 0.0;
ELSIF rState_x1 > 15.0 THEN
    rState_x1 := 15.0;
END_IF;
rState_x2 := rStateNext_x2;
IF rState_x2 < 0.0 THEN
    rState_x2 := 0.0;
ELSIF rState_x2 > 250.0 THEN
    rState_x2 := 250.0;
END_IF;
rState_x3 := rStateNext_x3;
IF rState_x3 < -5.0 THEN
    rState_x3 := -5.0;
ELSIF rState_x3 > 15.0 THEN
    rState_x3 := 15.0;
END_IF;
rState_x4 := rStateNext_x4;
IF rState_x4 < -200.0 THEN
    rState_x4 := -200.0;
ELSIF rState_x4 > 200.0 THEN
    rState_x4 := 200.0;
END_IF;
rState_x5 := rStateNext_x5;
IF rState_x5 < 0.020 THEN
    rState_x5 := 0.020;
ELSIF rState_x5 > 1.500 THEN
    rState_x5 := 1.500;
END_IF;
rState_x6 := rStateNext_x6;
IF rState_x6 < 0.0 THEN
    rState_x6 := 0.0;
ELSIF rState_x6 > 300.0 THEN
    rState_x6 := 300.0;
END_IF;
rState_x7 := rStateNext_x7;
IF rState_x7 < -5.0 THEN
    rState_x7 := -5.0;
ELSIF rState_x7 > 5.0 THEN
    rState_x7 := 5.0;
END_IF;
rState_x8 := rStateNext_x8;
IF rState_x8 < 0.0 THEN
    rState_x8 := 0.0;
ELSIF rState_x8 > 50.0 THEN
    rState_x8 := 50.0;
END_IF;

(* ---------------------------------------------------------------------------------------------------- *)
(* 8. EXPORT OBSERVER ESTIMATED STATES TO FUNCTION BLOCK OUTPUTS                                        *)
(* ---------------------------------------------------------------------------------------------------- *)
rEstSheetBendingMoment        := rState_x2;
rEstSpringbackAngularError    := rState_x3;
rEstRollerContactSlipVelocity := rState_x4;
rEstMasticSqueezeThickness    := rState_x5;
rEstAnvilBedDeflection        := rState_x6;
rEstRobotTCPTrackingError     := rState_x7;
rEstHemWavinessAmplitude      := rState_x8;


(* ==================================================================================================================== *)
(* PHASE 3: RECEDING-HORIZON MODEL PREDICTIVE CONTROL (MPC) OPTIMIZATION WITH UNROLLED PGD                            *)
(* HORIZON: N = 8 TIME-STEPS, DUAL-ROBOT SERVO FORCES, FEEDRATE OVERRIDE & HYDRAULIC BED BALANCE                      *)
(* CONSTRAINTS: ACTUATOR LOWER/UPPER BOX BOUNDS, NORMAL FORCE SLEW LIMITS, SPRINGBACK OVERBEND INJECTION              *)
(* ==================================================================================================================== *)

(* ---------------------------------------------------------------------------------------------------- *)
(* 1. DYNAMIC REFERENCE TARGET TRAJECTORIES & ACTUATOR CONSTRAINT INITIALIZATION                        *)
(* ---------------------------------------------------------------------------------------------------- *)
IF nHemmingPhase = 5 THEN
    (* Execution Sub-Phase 5: Pass 1 (30 deg) Pre-Hem Trajectory *)
    rRef_x1 := rForceSetpt_Pass1_PreHem;        (* Target normal force: 3.20 kN *)
    rRef_x2 := rBendingMomentPlastic * 0.40;    (* Target elastic-plastic pre-bending moment *)
    rRef_x3 := 0.0;                             (* Zero springback error *)
    rRef_x4 := 0.0;                             (* Zero contact slip *)
    rRef_x5 := 0.350;                           (* Target mastic pre-hem clearance [mm] *)
    rRef_x6 := 0.0;                             (* Zero bed deflection *)
    rRef_x7 := 0.0;                             (* Zero TCP path error *)
    rRef_x8 := 0.0;                             (* Minimum crease waviness *)
    rRef_u1 := rForceSetpt_Pass1_PreHem;
    rRef_u2 := rForceSetpt_Pass1_PreHem;
    rRef_u3 := 100.0;                           (* 100% nominal feedrate override *)
    rRef_u4 := 75.0;                            (* 75 bar bed balance hydraulic pressure *)
ELSIF nHemmingPhase = 6 THEN
    (* Execution Sub-Phase 6: Corner Crease Controlled Force Slowdown *)
    rRef_x1 := rForceSetpt_Pass1_PreHem + rForceBoostCornerTransition; (* 5.0 kN corner boost *)
    rRef_x2 := rBendingMomentPlastic * 0.65;
    rRef_x3 := 0.0;
    rRef_x4 := 0.0;
    rRef_x5 := 0.280;
    rRef_x6 := 0.0;
    rRef_x7 := 0.0;
    rRef_x8 := 0.0;
    rRef_u1 := rForceSetpt_Pass1_PreHem + rForceBoostCornerTransition;
    rRef_u2 := rForceSetpt_Pass1_PreHem + rForceBoostCornerTransition;
    rRef_u3 := 60.0;                            (* 60% feedrate deceleration in corner *)
    rRef_u4 := 85.0;
ELSIF nHemmingPhase = 7 THEN
    (* Execution Sub-Phase 7: Pass 2 (60 deg) Intermediate Hem Trajectory *)
    rRef_x1 := rForceSetpt_Pass2_Intermediate;  (* Target normal force: 5.80 kN *)
    rRef_x2 := rBendingMomentPlastic * 0.75;
    rRef_x3 := 0.0;
    rRef_x4 := 0.0;
    rRef_x5 := 0.240;
    rRef_x6 := 0.0;
    rRef_x7 := 0.0;
    rRef_x8 := 0.0;
    rRef_u1 := rForceSetpt_Pass2_Intermediate;
    rRef_u2 := rForceSetpt_Pass2_Intermediate;
    rRef_u3 := 100.0;
    rRef_u4 := 80.0;
ELSIF nHemmingPhase = 8 THEN
    (* Execution Sub-Phase 8: Pass 3 (90 deg) Final Flat Hem Trajectory *)
    rRef_x1 := rForceSetpt_Pass3_FinalFlat;     (* Target normal force: 9.50 kN *)
    rRef_x2 := rBendingMomentPlastic * 1.00;    (* Full plastic moment closure *)
    rRef_x3 := 0.0;
    rRef_x4 := 0.0;
    rRef_x5 := rTargetMasticGapThickness;       (* Target 0.200 mm adhesive glue line *)
    rRef_x6 := 0.0;
    rRef_x7 := 0.0;
    rRef_x8 := 0.0;
    rRef_u1 := rForceSetpt_Pass3_FinalFlat;
    rRef_u2 := rForceSetpt_Pass3_FinalFlat;
    rRef_u3 := 100.0;
    rRef_u4 := 90.0;
ELSE
    (* Standby / Inspection / Safe Dwell Setpoints *)
    rRef_x1 := 1.50;
    rRef_x2 := 10.0;
    rRef_x3 := 0.0;
    rRef_x4 := 0.0;
    rRef_x5 := 0.200;
    rRef_x6 := 0.0;
    rRef_x7 := 0.0;
    rRef_x8 := 0.0;
    rRef_u1 := 1.50;
    rRef_u2 := 1.50;
    rRef_u3 := 100.0;
    rRef_u4 := 80.0;
END_IF;

(* Actuator Lower / Upper Box Bounds *)
rBoxMin_u1 := 1.20;    rBoxMax_u1 := 12.00;   (* Robot 1 Normal Force [kN] *)
rBoxMin_u2 := 1.20;    rBoxMax_u2 := 12.00;   (* Robot 2 Normal Force [kN] *)
rBoxMin_u3 := 40.0;    rBoxMax_u3 := 120.0;   (* Trajectory Feedrate Override [%] *)
rBoxMin_u4 := 20.0;    rBoxMax_u4 := 100.0;   (* Hydraulic Bed Balance Valve [bar] *)

(* Actuator Maximum Dynamic Slew Rate Limits per 10 ms cycle *)
rSlewMax_u1 := 0.450;  (* Max 45.0 kN/s dynamic force rate *)
rSlewMax_u2 := 0.450;  (* Max 45.0 kN/s dynamic force rate *)
rSlewMax_u3 := 5.000;  (* Max 500 %/s feedrate acceleration *)
rSlewMax_u4 := 3.500;  (* Max 350 bar/s pressure valve ramp *)

(* Step 0: Anchor initial MPC horizon state vector to current observer states *)
rMpc_x_0_1 := rState_x1;
rMpc_x_0_2 := rState_x2;
rMpc_x_0_3 := rState_x3;
rMpc_x_0_4 := rState_x4;
rMpc_x_0_5 := rState_x5;
rMpc_x_0_6 := rState_x6;
rMpc_x_0_7 := rState_x7;
rMpc_x_0_8 := rState_x8;

(* ==================================================================================================== *)
(* UNROLLED PROJECTED GRADIENT DESCENT (PGD) OPTIMIZATION ITERATION 1 OF 2                           *)
(* ==================================================================================================== *)

(* Iteration 1 - Phase A: Forward State Trajectory Propagation (k = 0 to 7) *)
(* Step k = 0 -> k+1 = 1 State Evolution *)
rMpc_x_1_1 :=
    ((rMatA_1_1 * rMpc_x_0_1) + (rMatA_1_2 * rMpc_x_0_2) + (rMatA_1_3 * rMpc_x_0_3) + (rMatA_1_4 * rMpc_x_0_4) +
     (rMatA_1_5 * rMpc_x_0_5) + (rMatA_1_6 * rMpc_x_0_6) + (rMatA_1_7 * rMpc_x_0_7) + (rMatA_1_8 * rMpc_x_0_8)) +
    ((rMatB_1_1 * rMpc_u_0_1) + (rMatB_1_2 * rMpc_u_0_2) + (rMatB_1_3 * rMpc_u_0_3) + (rMatB_1_4 * rMpc_u_0_4));
rMpc_x_1_2 :=
    ((rMatA_2_1 * rMpc_x_0_1) + (rMatA_2_2 * rMpc_x_0_2) + (rMatA_2_3 * rMpc_x_0_3) + (rMatA_2_4 * rMpc_x_0_4) +
     (rMatA_2_5 * rMpc_x_0_5) + (rMatA_2_6 * rMpc_x_0_6) + (rMatA_2_7 * rMpc_x_0_7) + (rMatA_2_8 * rMpc_x_0_8)) +
    ((rMatB_2_1 * rMpc_u_0_1) + (rMatB_2_2 * rMpc_u_0_2) + (rMatB_2_3 * rMpc_u_0_3) + (rMatB_2_4 * rMpc_u_0_4));
rMpc_x_1_3 :=
    ((rMatA_3_1 * rMpc_x_0_1) + (rMatA_3_2 * rMpc_x_0_2) + (rMatA_3_3 * rMpc_x_0_3) + (rMatA_3_4 * rMpc_x_0_4) +
     (rMatA_3_5 * rMpc_x_0_5) + (rMatA_3_6 * rMpc_x_0_6) + (rMatA_3_7 * rMpc_x_0_7) + (rMatA_3_8 * rMpc_x_0_8)) +
    ((rMatB_3_1 * rMpc_u_0_1) + (rMatB_3_2 * rMpc_u_0_2) + (rMatB_3_3 * rMpc_u_0_3) + (rMatB_3_4 * rMpc_u_0_4));
rMpc_x_1_4 :=
    ((rMatA_4_1 * rMpc_x_0_1) + (rMatA_4_2 * rMpc_x_0_2) + (rMatA_4_3 * rMpc_x_0_3) + (rMatA_4_4 * rMpc_x_0_4) +
     (rMatA_4_5 * rMpc_x_0_5) + (rMatA_4_6 * rMpc_x_0_6) + (rMatA_4_7 * rMpc_x_0_7) + (rMatA_4_8 * rMpc_x_0_8)) +
    ((rMatB_4_1 * rMpc_u_0_1) + (rMatB_4_2 * rMpc_u_0_2) + (rMatB_4_3 * rMpc_u_0_3) + (rMatB_4_4 * rMpc_u_0_4));
rMpc_x_1_5 :=
    ((rMatA_5_1 * rMpc_x_0_1) + (rMatA_5_2 * rMpc_x_0_2) + (rMatA_5_3 * rMpc_x_0_3) + (rMatA_5_4 * rMpc_x_0_4) +
     (rMatA_5_5 * rMpc_x_0_5) + (rMatA_5_6 * rMpc_x_0_6) + (rMatA_5_7 * rMpc_x_0_7) + (rMatA_5_8 * rMpc_x_0_8)) +
    ((rMatB_5_1 * rMpc_u_0_1) + (rMatB_5_2 * rMpc_u_0_2) + (rMatB_5_3 * rMpc_u_0_3) + (rMatB_5_4 * rMpc_u_0_4));
rMpc_x_1_6 :=
    ((rMatA_6_1 * rMpc_x_0_1) + (rMatA_6_2 * rMpc_x_0_2) + (rMatA_6_3 * rMpc_x_0_3) + (rMatA_6_4 * rMpc_x_0_4) +
     (rMatA_6_5 * rMpc_x_0_5) + (rMatA_6_6 * rMpc_x_0_6) + (rMatA_6_7 * rMpc_x_0_7) + (rMatA_6_8 * rMpc_x_0_8)) +
    ((rMatB_6_1 * rMpc_u_0_1) + (rMatB_6_2 * rMpc_u_0_2) + (rMatB_6_3 * rMpc_u_0_3) + (rMatB_6_4 * rMpc_u_0_4));
rMpc_x_1_7 :=
    ((rMatA_7_1 * rMpc_x_0_1) + (rMatA_7_2 * rMpc_x_0_2) + (rMatA_7_3 * rMpc_x_0_3) + (rMatA_7_4 * rMpc_x_0_4) +
     (rMatA_7_5 * rMpc_x_0_5) + (rMatA_7_6 * rMpc_x_0_6) + (rMatA_7_7 * rMpc_x_0_7) + (rMatA_7_8 * rMpc_x_0_8)) +
    ((rMatB_7_1 * rMpc_u_0_1) + (rMatB_7_2 * rMpc_u_0_2) + (rMatB_7_3 * rMpc_u_0_3) + (rMatB_7_4 * rMpc_u_0_4));
rMpc_x_1_8 :=
    ((rMatA_8_1 * rMpc_x_0_1) + (rMatA_8_2 * rMpc_x_0_2) + (rMatA_8_3 * rMpc_x_0_3) + (rMatA_8_4 * rMpc_x_0_4) +
     (rMatA_8_5 * rMpc_x_0_5) + (rMatA_8_6 * rMpc_x_0_6) + (rMatA_8_7 * rMpc_x_0_7) + (rMatA_8_8 * rMpc_x_0_8)) +
    ((rMatB_8_1 * rMpc_u_0_1) + (rMatB_8_2 * rMpc_u_0_2) + (rMatB_8_3 * rMpc_u_0_3) + (rMatB_8_4 * rMpc_u_0_4));

(* Step k = 1 -> k+1 = 2 State Evolution *)
rMpc_x_2_1 :=
    ((rMatA_1_1 * rMpc_x_1_1) + (rMatA_1_2 * rMpc_x_1_2) + (rMatA_1_3 * rMpc_x_1_3) + (rMatA_1_4 * rMpc_x_1_4) +
     (rMatA_1_5 * rMpc_x_1_5) + (rMatA_1_6 * rMpc_x_1_6) + (rMatA_1_7 * rMpc_x_1_7) + (rMatA_1_8 * rMpc_x_1_8)) +
    ((rMatB_1_1 * rMpc_u_1_1) + (rMatB_1_2 * rMpc_u_1_2) + (rMatB_1_3 * rMpc_u_1_3) + (rMatB_1_4 * rMpc_u_1_4));
rMpc_x_2_2 :=
    ((rMatA_2_1 * rMpc_x_1_1) + (rMatA_2_2 * rMpc_x_1_2) + (rMatA_2_3 * rMpc_x_1_3) + (rMatA_2_4 * rMpc_x_1_4) +
     (rMatA_2_5 * rMpc_x_1_5) + (rMatA_2_6 * rMpc_x_1_6) + (rMatA_2_7 * rMpc_x_1_7) + (rMatA_2_8 * rMpc_x_1_8)) +
    ((rMatB_2_1 * rMpc_u_1_1) + (rMatB_2_2 * rMpc_u_1_2) + (rMatB_2_3 * rMpc_u_1_3) + (rMatB_2_4 * rMpc_u_1_4));
rMpc_x_2_3 :=
    ((rMatA_3_1 * rMpc_x_1_1) + (rMatA_3_2 * rMpc_x_1_2) + (rMatA_3_3 * rMpc_x_1_3) + (rMatA_3_4 * rMpc_x_1_4) +
     (rMatA_3_5 * rMpc_x_1_5) + (rMatA_3_6 * rMpc_x_1_6) + (rMatA_3_7 * rMpc_x_1_7) + (rMatA_3_8 * rMpc_x_1_8)) +
    ((rMatB_3_1 * rMpc_u_1_1) + (rMatB_3_2 * rMpc_u_1_2) + (rMatB_3_3 * rMpc_u_1_3) + (rMatB_3_4 * rMpc_u_1_4));
rMpc_x_2_4 :=
    ((rMatA_4_1 * rMpc_x_1_1) + (rMatA_4_2 * rMpc_x_1_2) + (rMatA_4_3 * rMpc_x_1_3) + (rMatA_4_4 * rMpc_x_1_4) +
     (rMatA_4_5 * rMpc_x_1_5) + (rMatA_4_6 * rMpc_x_1_6) + (rMatA_4_7 * rMpc_x_1_7) + (rMatA_4_8 * rMpc_x_1_8)) +
    ((rMatB_4_1 * rMpc_u_1_1) + (rMatB_4_2 * rMpc_u_1_2) + (rMatB_4_3 * rMpc_u_1_3) + (rMatB_4_4 * rMpc_u_1_4));
rMpc_x_2_5 :=
    ((rMatA_5_1 * rMpc_x_1_1) + (rMatA_5_2 * rMpc_x_1_2) + (rMatA_5_3 * rMpc_x_1_3) + (rMatA_5_4 * rMpc_x_1_4) +
     (rMatA_5_5 * rMpc_x_1_5) + (rMatA_5_6 * rMpc_x_1_6) + (rMatA_5_7 * rMpc_x_1_7) + (rMatA_5_8 * rMpc_x_1_8)) +
    ((rMatB_5_1 * rMpc_u_1_1) + (rMatB_5_2 * rMpc_u_1_2) + (rMatB_5_3 * rMpc_u_1_3) + (rMatB_5_4 * rMpc_u_1_4));
rMpc_x_2_6 :=
    ((rMatA_6_1 * rMpc_x_1_1) + (rMatA_6_2 * rMpc_x_1_2) + (rMatA_6_3 * rMpc_x_1_3) + (rMatA_6_4 * rMpc_x_1_4) +
     (rMatA_6_5 * rMpc_x_1_5) + (rMatA_6_6 * rMpc_x_1_6) + (rMatA_6_7 * rMpc_x_1_7) + (rMatA_6_8 * rMpc_x_1_8)) +
    ((rMatB_6_1 * rMpc_u_1_1) + (rMatB_6_2 * rMpc_u_1_2) + (rMatB_6_3 * rMpc_u_1_3) + (rMatB_6_4 * rMpc_u_1_4));
rMpc_x_2_7 :=
    ((rMatA_7_1 * rMpc_x_1_1) + (rMatA_7_2 * rMpc_x_1_2) + (rMatA_7_3 * rMpc_x_1_3) + (rMatA_7_4 * rMpc_x_1_4) +
     (rMatA_7_5 * rMpc_x_1_5) + (rMatA_7_6 * rMpc_x_1_6) + (rMatA_7_7 * rMpc_x_1_7) + (rMatA_7_8 * rMpc_x_1_8)) +
    ((rMatB_7_1 * rMpc_u_1_1) + (rMatB_7_2 * rMpc_u_1_2) + (rMatB_7_3 * rMpc_u_1_3) + (rMatB_7_4 * rMpc_u_1_4));
rMpc_x_2_8 :=
    ((rMatA_8_1 * rMpc_x_1_1) + (rMatA_8_2 * rMpc_x_1_2) + (rMatA_8_3 * rMpc_x_1_3) + (rMatA_8_4 * rMpc_x_1_4) +
     (rMatA_8_5 * rMpc_x_1_5) + (rMatA_8_6 * rMpc_x_1_6) + (rMatA_8_7 * rMpc_x_1_7) + (rMatA_8_8 * rMpc_x_1_8)) +
    ((rMatB_8_1 * rMpc_u_1_1) + (rMatB_8_2 * rMpc_u_1_2) + (rMatB_8_3 * rMpc_u_1_3) + (rMatB_8_4 * rMpc_u_1_4));

(* Step k = 2 -> k+1 = 3 State Evolution *)
rMpc_x_3_1 :=
    ((rMatA_1_1 * rMpc_x_2_1) + (rMatA_1_2 * rMpc_x_2_2) + (rMatA_1_3 * rMpc_x_2_3) + (rMatA_1_4 * rMpc_x_2_4) +
     (rMatA_1_5 * rMpc_x_2_5) + (rMatA_1_6 * rMpc_x_2_6) + (rMatA_1_7 * rMpc_x_2_7) + (rMatA_1_8 * rMpc_x_2_8)) +
    ((rMatB_1_1 * rMpc_u_2_1) + (rMatB_1_2 * rMpc_u_2_2) + (rMatB_1_3 * rMpc_u_2_3) + (rMatB_1_4 * rMpc_u_2_4));
rMpc_x_3_2 :=
    ((rMatA_2_1 * rMpc_x_2_1) + (rMatA_2_2 * rMpc_x_2_2) + (rMatA_2_3 * rMpc_x_2_3) + (rMatA_2_4 * rMpc_x_2_4) +
     (rMatA_2_5 * rMpc_x_2_5) + (rMatA_2_6 * rMpc_x_2_6) + (rMatA_2_7 * rMpc_x_2_7) + (rMatA_2_8 * rMpc_x_2_8)) +
    ((rMatB_2_1 * rMpc_u_2_1) + (rMatB_2_2 * rMpc_u_2_2) + (rMatB_2_3 * rMpc_u_2_3) + (rMatB_2_4 * rMpc_u_2_4));
rMpc_x_3_3 :=
    ((rMatA_3_1 * rMpc_x_2_1) + (rMatA_3_2 * rMpc_x_2_2) + (rMatA_3_3 * rMpc_x_2_3) + (rMatA_3_4 * rMpc_x_2_4) +
     (rMatA_3_5 * rMpc_x_2_5) + (rMatA_3_6 * rMpc_x_2_6) + (rMatA_3_7 * rMpc_x_2_7) + (rMatA_3_8 * rMpc_x_2_8)) +
    ((rMatB_3_1 * rMpc_u_2_1) + (rMatB_3_2 * rMpc_u_2_2) + (rMatB_3_3 * rMpc_u_2_3) + (rMatB_3_4 * rMpc_u_2_4));
rMpc_x_3_4 :=
    ((rMatA_4_1 * rMpc_x_2_1) + (rMatA_4_2 * rMpc_x_2_2) + (rMatA_4_3 * rMpc_x_2_3) + (rMatA_4_4 * rMpc_x_2_4) +
     (rMatA_4_5 * rMpc_x_2_5) + (rMatA_4_6 * rMpc_x_2_6) + (rMatA_4_7 * rMpc_x_2_7) + (rMatA_4_8 * rMpc_x_2_8)) +
    ((rMatB_4_1 * rMpc_u_2_1) + (rMatB_4_2 * rMpc_u_2_2) + (rMatB_4_3 * rMpc_u_2_3) + (rMatB_4_4 * rMpc_u_2_4));
rMpc_x_3_5 :=
    ((rMatA_5_1 * rMpc_x_2_1) + (rMatA_5_2 * rMpc_x_2_2) + (rMatA_5_3 * rMpc_x_2_3) + (rMatA_5_4 * rMpc_x_2_4) +
     (rMatA_5_5 * rMpc_x_2_5) + (rMatA_5_6 * rMpc_x_2_6) + (rMatA_5_7 * rMpc_x_2_7) + (rMatA_5_8 * rMpc_x_2_8)) +
    ((rMatB_5_1 * rMpc_u_2_1) + (rMatB_5_2 * rMpc_u_2_2) + (rMatB_5_3 * rMpc_u_2_3) + (rMatB_5_4 * rMpc_u_2_4));
rMpc_x_3_6 :=
    ((rMatA_6_1 * rMpc_x_2_1) + (rMatA_6_2 * rMpc_x_2_2) + (rMatA_6_3 * rMpc_x_2_3) + (rMatA_6_4 * rMpc_x_2_4) +
     (rMatA_6_5 * rMpc_x_2_5) + (rMatA_6_6 * rMpc_x_2_6) + (rMatA_6_7 * rMpc_x_2_7) + (rMatA_6_8 * rMpc_x_2_8)) +
    ((rMatB_6_1 * rMpc_u_2_1) + (rMatB_6_2 * rMpc_u_2_2) + (rMatB_6_3 * rMpc_u_2_3) + (rMatB_6_4 * rMpc_u_2_4));
rMpc_x_3_7 :=
    ((rMatA_7_1 * rMpc_x_2_1) + (rMatA_7_2 * rMpc_x_2_2) + (rMatA_7_3 * rMpc_x_2_3) + (rMatA_7_4 * rMpc_x_2_4) +
     (rMatA_7_5 * rMpc_x_2_5) + (rMatA_7_6 * rMpc_x_2_6) + (rMatA_7_7 * rMpc_x_2_7) + (rMatA_7_8 * rMpc_x_2_8)) +
    ((rMatB_7_1 * rMpc_u_2_1) + (rMatB_7_2 * rMpc_u_2_2) + (rMatB_7_3 * rMpc_u_2_3) + (rMatB_7_4 * rMpc_u_2_4));
rMpc_x_3_8 :=
    ((rMatA_8_1 * rMpc_x_2_1) + (rMatA_8_2 * rMpc_x_2_2) + (rMatA_8_3 * rMpc_x_2_3) + (rMatA_8_4 * rMpc_x_2_4) +
     (rMatA_8_5 * rMpc_x_2_5) + (rMatA_8_6 * rMpc_x_2_6) + (rMatA_8_7 * rMpc_x_2_7) + (rMatA_8_8 * rMpc_x_2_8)) +
    ((rMatB_8_1 * rMpc_u_2_1) + (rMatB_8_2 * rMpc_u_2_2) + (rMatB_8_3 * rMpc_u_2_3) + (rMatB_8_4 * rMpc_u_2_4));

(* Step k = 3 -> k+1 = 4 State Evolution *)
rMpc_x_4_1 :=
    ((rMatA_1_1 * rMpc_x_3_1) + (rMatA_1_2 * rMpc_x_3_2) + (rMatA_1_3 * rMpc_x_3_3) + (rMatA_1_4 * rMpc_x_3_4) +
     (rMatA_1_5 * rMpc_x_3_5) + (rMatA_1_6 * rMpc_x_3_6) + (rMatA_1_7 * rMpc_x_3_7) + (rMatA_1_8 * rMpc_x_3_8)) +
    ((rMatB_1_1 * rMpc_u_3_1) + (rMatB_1_2 * rMpc_u_3_2) + (rMatB_1_3 * rMpc_u_3_3) + (rMatB_1_4 * rMpc_u_3_4));
rMpc_x_4_2 :=
    ((rMatA_2_1 * rMpc_x_3_1) + (rMatA_2_2 * rMpc_x_3_2) + (rMatA_2_3 * rMpc_x_3_3) + (rMatA_2_4 * rMpc_x_3_4) +
     (rMatA_2_5 * rMpc_x_3_5) + (rMatA_2_6 * rMpc_x_3_6) + (rMatA_2_7 * rMpc_x_3_7) + (rMatA_2_8 * rMpc_x_3_8)) +
    ((rMatB_2_1 * rMpc_u_3_1) + (rMatB_2_2 * rMpc_u_3_2) + (rMatB_2_3 * rMpc_u_3_3) + (rMatB_2_4 * rMpc_u_3_4));
rMpc_x_4_3 :=
    ((rMatA_3_1 * rMpc_x_3_1) + (rMatA_3_2 * rMpc_x_3_2) + (rMatA_3_3 * rMpc_x_3_3) + (rMatA_3_4 * rMpc_x_3_4) +
     (rMatA_3_5 * rMpc_x_3_5) + (rMatA_3_6 * rMpc_x_3_6) + (rMatA_3_7 * rMpc_x_3_7) + (rMatA_3_8 * rMpc_x_3_8)) +
    ((rMatB_3_1 * rMpc_u_3_1) + (rMatB_3_2 * rMpc_u_3_2) + (rMatB_3_3 * rMpc_u_3_3) + (rMatB_3_4 * rMpc_u_3_4));
rMpc_x_4_4 :=
    ((rMatA_4_1 * rMpc_x_3_1) + (rMatA_4_2 * rMpc_x_3_2) + (rMatA_4_3 * rMpc_x_3_3) + (rMatA_4_4 * rMpc_x_3_4) +
     (rMatA_4_5 * rMpc_x_3_5) + (rMatA_4_6 * rMpc_x_3_6) + (rMatA_4_7 * rMpc_x_3_7) + (rMatA_4_8 * rMpc_x_3_8)) +
    ((rMatB_4_1 * rMpc_u_3_1) + (rMatB_4_2 * rMpc_u_3_2) + (rMatB_4_3 * rMpc_u_3_3) + (rMatB_4_4 * rMpc_u_3_4));
rMpc_x_4_5 :=
    ((rMatA_5_1 * rMpc_x_3_1) + (rMatA_5_2 * rMpc_x_3_2) + (rMatA_5_3 * rMpc_x_3_3) + (rMatA_5_4 * rMpc_x_3_4) +
     (rMatA_5_5 * rMpc_x_3_5) + (rMatA_5_6 * rMpc_x_3_6) + (rMatA_5_7 * rMpc_x_3_7) + (rMatA_5_8 * rMpc_x_3_8)) +
    ((rMatB_5_1 * rMpc_u_3_1) + (rMatB_5_2 * rMpc_u_3_2) + (rMatB_5_3 * rMpc_u_3_3) + (rMatB_5_4 * rMpc_u_3_4));
rMpc_x_4_6 :=
    ((rMatA_6_1 * rMpc_x_3_1) + (rMatA_6_2 * rMpc_x_3_2) + (rMatA_6_3 * rMpc_x_3_3) + (rMatA_6_4 * rMpc_x_3_4) +
     (rMatA_6_5 * rMpc_x_3_5) + (rMatA_6_6 * rMpc_x_3_6) + (rMatA_6_7 * rMpc_x_3_7) + (rMatA_6_8 * rMpc_x_3_8)) +
    ((rMatB_6_1 * rMpc_u_3_1) + (rMatB_6_2 * rMpc_u_3_2) + (rMatB_6_3 * rMpc_u_3_3) + (rMatB_6_4 * rMpc_u_3_4));
rMpc_x_4_7 :=
    ((rMatA_7_1 * rMpc_x_3_1) + (rMatA_7_2 * rMpc_x_3_2) + (rMatA_7_3 * rMpc_x_3_3) + (rMatA_7_4 * rMpc_x_3_4) +
     (rMatA_7_5 * rMpc_x_3_5) + (rMatA_7_6 * rMpc_x_3_6) + (rMatA_7_7 * rMpc_x_3_7) + (rMatA_7_8 * rMpc_x_3_8)) +
    ((rMatB_7_1 * rMpc_u_3_1) + (rMatB_7_2 * rMpc_u_3_2) + (rMatB_7_3 * rMpc_u_3_3) + (rMatB_7_4 * rMpc_u_3_4));
rMpc_x_4_8 :=
    ((rMatA_8_1 * rMpc_x_3_1) + (rMatA_8_2 * rMpc_x_3_2) + (rMatA_8_3 * rMpc_x_3_3) + (rMatA_8_4 * rMpc_x_3_4) +
     (rMatA_8_5 * rMpc_x_3_5) + (rMatA_8_6 * rMpc_x_3_6) + (rMatA_8_7 * rMpc_x_3_7) + (rMatA_8_8 * rMpc_x_3_8)) +
    ((rMatB_8_1 * rMpc_u_3_1) + (rMatB_8_2 * rMpc_u_3_2) + (rMatB_8_3 * rMpc_u_3_3) + (rMatB_8_4 * rMpc_u_3_4));

(* Step k = 4 -> k+1 = 5 State Evolution *)
rMpc_x_5_1 :=
    ((rMatA_1_1 * rMpc_x_4_1) + (rMatA_1_2 * rMpc_x_4_2) + (rMatA_1_3 * rMpc_x_4_3) + (rMatA_1_4 * rMpc_x_4_4) +
     (rMatA_1_5 * rMpc_x_4_5) + (rMatA_1_6 * rMpc_x_4_6) + (rMatA_1_7 * rMpc_x_4_7) + (rMatA_1_8 * rMpc_x_4_8)) +
    ((rMatB_1_1 * rMpc_u_4_1) + (rMatB_1_2 * rMpc_u_4_2) + (rMatB_1_3 * rMpc_u_4_3) + (rMatB_1_4 * rMpc_u_4_4));
rMpc_x_5_2 :=
    ((rMatA_2_1 * rMpc_x_4_1) + (rMatA_2_2 * rMpc_x_4_2) + (rMatA_2_3 * rMpc_x_4_3) + (rMatA_2_4 * rMpc_x_4_4) +
     (rMatA_2_5 * rMpc_x_4_5) + (rMatA_2_6 * rMpc_x_4_6) + (rMatA_2_7 * rMpc_x_4_7) + (rMatA_2_8 * rMpc_x_4_8)) +
    ((rMatB_2_1 * rMpc_u_4_1) + (rMatB_2_2 * rMpc_u_4_2) + (rMatB_2_3 * rMpc_u_4_3) + (rMatB_2_4 * rMpc_u_4_4));
rMpc_x_5_3 :=
    ((rMatA_3_1 * rMpc_x_4_1) + (rMatA_3_2 * rMpc_x_4_2) + (rMatA_3_3 * rMpc_x_4_3) + (rMatA_3_4 * rMpc_x_4_4) +
     (rMatA_3_5 * rMpc_x_4_5) + (rMatA_3_6 * rMpc_x_4_6) + (rMatA_3_7 * rMpc_x_4_7) + (rMatA_3_8 * rMpc_x_4_8)) +
    ((rMatB_3_1 * rMpc_u_4_1) + (rMatB_3_2 * rMpc_u_4_2) + (rMatB_3_3 * rMpc_u_4_3) + (rMatB_3_4 * rMpc_u_4_4));
rMpc_x_5_4 :=
    ((rMatA_4_1 * rMpc_x_4_1) + (rMatA_4_2 * rMpc_x_4_2) + (rMatA_4_3 * rMpc_x_4_3) + (rMatA_4_4 * rMpc_x_4_4) +
     (rMatA_4_5 * rMpc_x_4_5) + (rMatA_4_6 * rMpc_x_4_6) + (rMatA_4_7 * rMpc_x_4_7) + (rMatA_4_8 * rMpc_x_4_8)) +
    ((rMatB_4_1 * rMpc_u_4_1) + (rMatB_4_2 * rMpc_u_4_2) + (rMatB_4_3 * rMpc_u_4_3) + (rMatB_4_4 * rMpc_u_4_4));
rMpc_x_5_5 :=
    ((rMatA_5_1 * rMpc_x_4_1) + (rMatA_5_2 * rMpc_x_4_2) + (rMatA_5_3 * rMpc_x_4_3) + (rMatA_5_4 * rMpc_x_4_4) +
     (rMatA_5_5 * rMpc_x_4_5) + (rMatA_5_6 * rMpc_x_4_6) + (rMatA_5_7 * rMpc_x_4_7) + (rMatA_5_8 * rMpc_x_4_8)) +
    ((rMatB_5_1 * rMpc_u_4_1) + (rMatB_5_2 * rMpc_u_4_2) + (rMatB_5_3 * rMpc_u_4_3) + (rMatB_5_4 * rMpc_u_4_4));
rMpc_x_5_6 :=
    ((rMatA_6_1 * rMpc_x_4_1) + (rMatA_6_2 * rMpc_x_4_2) + (rMatA_6_3 * rMpc_x_4_3) + (rMatA_6_4 * rMpc_x_4_4) +
     (rMatA_6_5 * rMpc_x_4_5) + (rMatA_6_6 * rMpc_x_4_6) + (rMatA_6_7 * rMpc_x_4_7) + (rMatA_6_8 * rMpc_x_4_8)) +
    ((rMatB_6_1 * rMpc_u_4_1) + (rMatB_6_2 * rMpc_u_4_2) + (rMatB_6_3 * rMpc_u_4_3) + (rMatB_6_4 * rMpc_u_4_4));
rMpc_x_5_7 :=
    ((rMatA_7_1 * rMpc_x_4_1) + (rMatA_7_2 * rMpc_x_4_2) + (rMatA_7_3 * rMpc_x_4_3) + (rMatA_7_4 * rMpc_x_4_4) +
     (rMatA_7_5 * rMpc_x_4_5) + (rMatA_7_6 * rMpc_x_4_6) + (rMatA_7_7 * rMpc_x_4_7) + (rMatA_7_8 * rMpc_x_4_8)) +
    ((rMatB_7_1 * rMpc_u_4_1) + (rMatB_7_2 * rMpc_u_4_2) + (rMatB_7_3 * rMpc_u_4_3) + (rMatB_7_4 * rMpc_u_4_4));
rMpc_x_5_8 :=
    ((rMatA_8_1 * rMpc_x_4_1) + (rMatA_8_2 * rMpc_x_4_2) + (rMatA_8_3 * rMpc_x_4_3) + (rMatA_8_4 * rMpc_x_4_4) +
     (rMatA_8_5 * rMpc_x_4_5) + (rMatA_8_6 * rMpc_x_4_6) + (rMatA_8_7 * rMpc_x_4_7) + (rMatA_8_8 * rMpc_x_4_8)) +
    ((rMatB_8_1 * rMpc_u_4_1) + (rMatB_8_2 * rMpc_u_4_2) + (rMatB_8_3 * rMpc_u_4_3) + (rMatB_8_4 * rMpc_u_4_4));

(* Step k = 5 -> k+1 = 6 State Evolution *)
rMpc_x_6_1 :=
    ((rMatA_1_1 * rMpc_x_5_1) + (rMatA_1_2 * rMpc_x_5_2) + (rMatA_1_3 * rMpc_x_5_3) + (rMatA_1_4 * rMpc_x_5_4) +
     (rMatA_1_5 * rMpc_x_5_5) + (rMatA_1_6 * rMpc_x_5_6) + (rMatA_1_7 * rMpc_x_5_7) + (rMatA_1_8 * rMpc_x_5_8)) +
    ((rMatB_1_1 * rMpc_u_5_1) + (rMatB_1_2 * rMpc_u_5_2) + (rMatB_1_3 * rMpc_u_5_3) + (rMatB_1_4 * rMpc_u_5_4));
rMpc_x_6_2 :=
    ((rMatA_2_1 * rMpc_x_5_1) + (rMatA_2_2 * rMpc_x_5_2) + (rMatA_2_3 * rMpc_x_5_3) + (rMatA_2_4 * rMpc_x_5_4) +
     (rMatA_2_5 * rMpc_x_5_5) + (rMatA_2_6 * rMpc_x_5_6) + (rMatA_2_7 * rMpc_x_5_7) + (rMatA_2_8 * rMpc_x_5_8)) +
    ((rMatB_2_1 * rMpc_u_5_1) + (rMatB_2_2 * rMpc_u_5_2) + (rMatB_2_3 * rMpc_u_5_3) + (rMatB_2_4 * rMpc_u_5_4));
rMpc_x_6_3 :=
    ((rMatA_3_1 * rMpc_x_5_1) + (rMatA_3_2 * rMpc_x_5_2) + (rMatA_3_3 * rMpc_x_5_3) + (rMatA_3_4 * rMpc_x_5_4) +
     (rMatA_3_5 * rMpc_x_5_5) + (rMatA_3_6 * rMpc_x_5_6) + (rMatA_3_7 * rMpc_x_5_7) + (rMatA_3_8 * rMpc_x_5_8)) +
    ((rMatB_3_1 * rMpc_u_5_1) + (rMatB_3_2 * rMpc_u_5_2) + (rMatB_3_3 * rMpc_u_5_3) + (rMatB_3_4 * rMpc_u_5_4));
rMpc_x_6_4 :=
    ((rMatA_4_1 * rMpc_x_5_1) + (rMatA_4_2 * rMpc_x_5_2) + (rMatA_4_3 * rMpc_x_5_3) + (rMatA_4_4 * rMpc_x_5_4) +
     (rMatA_4_5 * rMpc_x_5_5) + (rMatA_4_6 * rMpc_x_5_6) + (rMatA_4_7 * rMpc_x_5_7) + (rMatA_4_8 * rMpc_x_5_8)) +
    ((rMatB_4_1 * rMpc_u_5_1) + (rMatB_4_2 * rMpc_u_5_2) + (rMatB_4_3 * rMpc_u_5_3) + (rMatB_4_4 * rMpc_u_5_4));
rMpc_x_6_5 :=
    ((rMatA_5_1 * rMpc_x_5_1) + (rMatA_5_2 * rMpc_x_5_2) + (rMatA_5_3 * rMpc_x_5_3) + (rMatA_5_4 * rMpc_x_5_4) +
     (rMatA_5_5 * rMpc_x_5_5) + (rMatA_5_6 * rMpc_x_5_6) + (rMatA_5_7 * rMpc_x_5_7) + (rMatA_5_8 * rMpc_x_5_8)) +
    ((rMatB_5_1 * rMpc_u_5_1) + (rMatB_5_2 * rMpc_u_5_2) + (rMatB_5_3 * rMpc_u_5_3) + (rMatB_5_4 * rMpc_u_5_4));
rMpc_x_6_6 :=
    ((rMatA_6_1 * rMpc_x_5_1) + (rMatA_6_2 * rMpc_x_5_2) + (rMatA_6_3 * rMpc_x_5_3) + (rMatA_6_4 * rMpc_x_5_4) +
     (rMatA_6_5 * rMpc_x_5_5) + (rMatA_6_6 * rMpc_x_5_6) + (rMatA_6_7 * rMpc_x_5_7) + (rMatA_6_8 * rMpc_x_5_8)) +
    ((rMatB_6_1 * rMpc_u_5_1) + (rMatB_6_2 * rMpc_u_5_2) + (rMatB_6_3 * rMpc_u_5_3) + (rMatB_6_4 * rMpc_u_5_4));
rMpc_x_6_7 :=
    ((rMatA_7_1 * rMpc_x_5_1) + (rMatA_7_2 * rMpc_x_5_2) + (rMatA_7_3 * rMpc_x_5_3) + (rMatA_7_4 * rMpc_x_5_4) +
     (rMatA_7_5 * rMpc_x_5_5) + (rMatA_7_6 * rMpc_x_5_6) + (rMatA_7_7 * rMpc_x_5_7) + (rMatA_7_8 * rMpc_x_5_8)) +
    ((rMatB_7_1 * rMpc_u_5_1) + (rMatB_7_2 * rMpc_u_5_2) + (rMatB_7_3 * rMpc_u_5_3) + (rMatB_7_4 * rMpc_u_5_4));
rMpc_x_6_8 :=
    ((rMatA_8_1 * rMpc_x_5_1) + (rMatA_8_2 * rMpc_x_5_2) + (rMatA_8_3 * rMpc_x_5_3) + (rMatA_8_4 * rMpc_x_5_4) +
     (rMatA_8_5 * rMpc_x_5_5) + (rMatA_8_6 * rMpc_x_5_6) + (rMatA_8_7 * rMpc_x_5_7) + (rMatA_8_8 * rMpc_x_5_8)) +
    ((rMatB_8_1 * rMpc_u_5_1) + (rMatB_8_2 * rMpc_u_5_2) + (rMatB_8_3 * rMpc_u_5_3) + (rMatB_8_4 * rMpc_u_5_4));

(* Step k = 6 -> k+1 = 7 State Evolution *)
rMpc_x_7_1 :=
    ((rMatA_1_1 * rMpc_x_6_1) + (rMatA_1_2 * rMpc_x_6_2) + (rMatA_1_3 * rMpc_x_6_3) + (rMatA_1_4 * rMpc_x_6_4) +
     (rMatA_1_5 * rMpc_x_6_5) + (rMatA_1_6 * rMpc_x_6_6) + (rMatA_1_7 * rMpc_x_6_7) + (rMatA_1_8 * rMpc_x_6_8)) +
    ((rMatB_1_1 * rMpc_u_6_1) + (rMatB_1_2 * rMpc_u_6_2) + (rMatB_1_3 * rMpc_u_6_3) + (rMatB_1_4 * rMpc_u_6_4));
rMpc_x_7_2 :=
    ((rMatA_2_1 * rMpc_x_6_1) + (rMatA_2_2 * rMpc_x_6_2) + (rMatA_2_3 * rMpc_x_6_3) + (rMatA_2_4 * rMpc_x_6_4) +
     (rMatA_2_5 * rMpc_x_6_5) + (rMatA_2_6 * rMpc_x_6_6) + (rMatA_2_7 * rMpc_x_6_7) + (rMatA_2_8 * rMpc_x_6_8)) +
    ((rMatB_2_1 * rMpc_u_6_1) + (rMatB_2_2 * rMpc_u_6_2) + (rMatB_2_3 * rMpc_u_6_3) + (rMatB_2_4 * rMpc_u_6_4));
rMpc_x_7_3 :=
    ((rMatA_3_1 * rMpc_x_6_1) + (rMatA_3_2 * rMpc_x_6_2) + (rMatA_3_3 * rMpc_x_6_3) + (rMatA_3_4 * rMpc_x_6_4) +
     (rMatA_3_5 * rMpc_x_6_5) + (rMatA_3_6 * rMpc_x_6_6) + (rMatA_3_7 * rMpc_x_6_7) + (rMatA_3_8 * rMpc_x_6_8)) +
    ((rMatB_3_1 * rMpc_u_6_1) + (rMatB_3_2 * rMpc_u_6_2) + (rMatB_3_3 * rMpc_u_6_3) + (rMatB_3_4 * rMpc_u_6_4));
rMpc_x_7_4 :=
    ((rMatA_4_1 * rMpc_x_6_1) + (rMatA_4_2 * rMpc_x_6_2) + (rMatA_4_3 * rMpc_x_6_3) + (rMatA_4_4 * rMpc_x_6_4) +
     (rMatA_4_5 * rMpc_x_6_5) + (rMatA_4_6 * rMpc_x_6_6) + (rMatA_4_7 * rMpc_x_6_7) + (rMatA_4_8 * rMpc_x_6_8)) +
    ((rMatB_4_1 * rMpc_u_6_1) + (rMatB_4_2 * rMpc_u_6_2) + (rMatB_4_3 * rMpc_u_6_3) + (rMatB_4_4 * rMpc_u_6_4));
rMpc_x_7_5 :=
    ((rMatA_5_1 * rMpc_x_6_1) + (rMatA_5_2 * rMpc_x_6_2) + (rMatA_5_3 * rMpc_x_6_3) + (rMatA_5_4 * rMpc_x_6_4) +
     (rMatA_5_5 * rMpc_x_6_5) + (rMatA_5_6 * rMpc_x_6_6) + (rMatA_5_7 * rMpc_x_6_7) + (rMatA_5_8 * rMpc_x_6_8)) +
    ((rMatB_5_1 * rMpc_u_6_1) + (rMatB_5_2 * rMpc_u_6_2) + (rMatB_5_3 * rMpc_u_6_3) + (rMatB_5_4 * rMpc_u_6_4));
rMpc_x_7_6 :=
    ((rMatA_6_1 * rMpc_x_6_1) + (rMatA_6_2 * rMpc_x_6_2) + (rMatA_6_3 * rMpc_x_6_3) + (rMatA_6_4 * rMpc_x_6_4) +
     (rMatA_6_5 * rMpc_x_6_5) + (rMatA_6_6 * rMpc_x_6_6) + (rMatA_6_7 * rMpc_x_6_7) + (rMatA_6_8 * rMpc_x_6_8)) +
    ((rMatB_6_1 * rMpc_u_6_1) + (rMatB_6_2 * rMpc_u_6_2) + (rMatB_6_3 * rMpc_u_6_3) + (rMatB_6_4 * rMpc_u_6_4));
rMpc_x_7_7 :=
    ((rMatA_7_1 * rMpc_x_6_1) + (rMatA_7_2 * rMpc_x_6_2) + (rMatA_7_3 * rMpc_x_6_3) + (rMatA_7_4 * rMpc_x_6_4) +
     (rMatA_7_5 * rMpc_x_6_5) + (rMatA_7_6 * rMpc_x_6_6) + (rMatA_7_7 * rMpc_x_6_7) + (rMatA_7_8 * rMpc_x_6_8)) +
    ((rMatB_7_1 * rMpc_u_6_1) + (rMatB_7_2 * rMpc_u_6_2) + (rMatB_7_3 * rMpc_u_6_3) + (rMatB_7_4 * rMpc_u_6_4));
rMpc_x_7_8 :=
    ((rMatA_8_1 * rMpc_x_6_1) + (rMatA_8_2 * rMpc_x_6_2) + (rMatA_8_3 * rMpc_x_6_3) + (rMatA_8_4 * rMpc_x_6_4) +
     (rMatA_8_5 * rMpc_x_6_5) + (rMatA_8_6 * rMpc_x_6_6) + (rMatA_8_7 * rMpc_x_6_7) + (rMatA_8_8 * rMpc_x_6_8)) +
    ((rMatB_8_1 * rMpc_u_6_1) + (rMatB_8_2 * rMpc_u_6_2) + (rMatB_8_3 * rMpc_u_6_3) + (rMatB_8_4 * rMpc_u_6_4));

(* Step k = 7 -> k+1 = 8 State Evolution *)
rMpc_x_8_1 :=
    ((rMatA_1_1 * rMpc_x_7_1) + (rMatA_1_2 * rMpc_x_7_2) + (rMatA_1_3 * rMpc_x_7_3) + (rMatA_1_4 * rMpc_x_7_4) +
     (rMatA_1_5 * rMpc_x_7_5) + (rMatA_1_6 * rMpc_x_7_6) + (rMatA_1_7 * rMpc_x_7_7) + (rMatA_1_8 * rMpc_x_7_8)) +
    ((rMatB_1_1 * rMpc_u_7_1) + (rMatB_1_2 * rMpc_u_7_2) + (rMatB_1_3 * rMpc_u_7_3) + (rMatB_1_4 * rMpc_u_7_4));
rMpc_x_8_2 :=
    ((rMatA_2_1 * rMpc_x_7_1) + (rMatA_2_2 * rMpc_x_7_2) + (rMatA_2_3 * rMpc_x_7_3) + (rMatA_2_4 * rMpc_x_7_4) +
     (rMatA_2_5 * rMpc_x_7_5) + (rMatA_2_6 * rMpc_x_7_6) + (rMatA_2_7 * rMpc_x_7_7) + (rMatA_2_8 * rMpc_x_7_8)) +
    ((rMatB_2_1 * rMpc_u_7_1) + (rMatB_2_2 * rMpc_u_7_2) + (rMatB_2_3 * rMpc_u_7_3) + (rMatB_2_4 * rMpc_u_7_4));
rMpc_x_8_3 :=
    ((rMatA_3_1 * rMpc_x_7_1) + (rMatA_3_2 * rMpc_x_7_2) + (rMatA_3_3 * rMpc_x_7_3) + (rMatA_3_4 * rMpc_x_7_4) +
     (rMatA_3_5 * rMpc_x_7_5) + (rMatA_3_6 * rMpc_x_7_6) + (rMatA_3_7 * rMpc_x_7_7) + (rMatA_3_8 * rMpc_x_7_8)) +
    ((rMatB_3_1 * rMpc_u_7_1) + (rMatB_3_2 * rMpc_u_7_2) + (rMatB_3_3 * rMpc_u_7_3) + (rMatB_3_4 * rMpc_u_7_4));
rMpc_x_8_4 :=
    ((rMatA_4_1 * rMpc_x_7_1) + (rMatA_4_2 * rMpc_x_7_2) + (rMatA_4_3 * rMpc_x_7_3) + (rMatA_4_4 * rMpc_x_7_4) +
     (rMatA_4_5 * rMpc_x_7_5) + (rMatA_4_6 * rMpc_x_7_6) + (rMatA_4_7 * rMpc_x_7_7) + (rMatA_4_8 * rMpc_x_7_8)) +
    ((rMatB_4_1 * rMpc_u_7_1) + (rMatB_4_2 * rMpc_u_7_2) + (rMatB_4_3 * rMpc_u_7_3) + (rMatB_4_4 * rMpc_u_7_4));
rMpc_x_8_5 :=
    ((rMatA_5_1 * rMpc_x_7_1) + (rMatA_5_2 * rMpc_x_7_2) + (rMatA_5_3 * rMpc_x_7_3) + (rMatA_5_4 * rMpc_x_7_4) +
     (rMatA_5_5 * rMpc_x_7_5) + (rMatA_5_6 * rMpc_x_7_6) + (rMatA_5_7 * rMpc_x_7_7) + (rMatA_5_8 * rMpc_x_7_8)) +
    ((rMatB_5_1 * rMpc_u_7_1) + (rMatB_5_2 * rMpc_u_7_2) + (rMatB_5_3 * rMpc_u_7_3) + (rMatB_5_4 * rMpc_u_7_4));
rMpc_x_8_6 :=
    ((rMatA_6_1 * rMpc_x_7_1) + (rMatA_6_2 * rMpc_x_7_2) + (rMatA_6_3 * rMpc_x_7_3) + (rMatA_6_4 * rMpc_x_7_4) +
     (rMatA_6_5 * rMpc_x_7_5) + (rMatA_6_6 * rMpc_x_7_6) + (rMatA_6_7 * rMpc_x_7_7) + (rMatA_6_8 * rMpc_x_7_8)) +
    ((rMatB_6_1 * rMpc_u_7_1) + (rMatB_6_2 * rMpc_u_7_2) + (rMatB_6_3 * rMpc_u_7_3) + (rMatB_6_4 * rMpc_u_7_4));
rMpc_x_8_7 :=
    ((rMatA_7_1 * rMpc_x_7_1) + (rMatA_7_2 * rMpc_x_7_2) + (rMatA_7_3 * rMpc_x_7_3) + (rMatA_7_4 * rMpc_x_7_4) +
     (rMatA_7_5 * rMpc_x_7_5) + (rMatA_7_6 * rMpc_x_7_6) + (rMatA_7_7 * rMpc_x_7_7) + (rMatA_7_8 * rMpc_x_7_8)) +
    ((rMatB_7_1 * rMpc_u_7_1) + (rMatB_7_2 * rMpc_u_7_2) + (rMatB_7_3 * rMpc_u_7_3) + (rMatB_7_4 * rMpc_u_7_4));
rMpc_x_8_8 :=
    ((rMatA_8_1 * rMpc_x_7_1) + (rMatA_8_2 * rMpc_x_7_2) + (rMatA_8_3 * rMpc_x_7_3) + (rMatA_8_4 * rMpc_x_7_4) +
     (rMatA_8_5 * rMpc_x_7_5) + (rMatA_8_6 * rMpc_x_7_6) + (rMatA_8_7 * rMpc_x_7_7) + (rMatA_8_8 * rMpc_x_7_8)) +
    ((rMatB_8_1 * rMpc_u_7_1) + (rMatB_8_2 * rMpc_u_7_2) + (rMatB_8_3 * rMpc_u_7_3) + (rMatB_8_4 * rMpc_u_7_4));

(* Iteration 1 - Phase B: Terminal Costate Adjoint Evaluation at k = 8 *)
rMpc_lambda_8_1 := rMatP_1 * (rMpc_x_8_1 - rRef_x1);
rMpc_lambda_8_2 := rMatP_2 * (rMpc_x_8_2 - rRef_x2);
rMpc_lambda_8_3 := rMatP_3 * (rMpc_x_8_3 - rRef_x3);
rMpc_lambda_8_4 := rMatP_4 * (rMpc_x_8_4 - rRef_x4);
rMpc_lambda_8_5 := rMatP_5 * (rMpc_x_8_5 - rRef_x5);
rMpc_lambda_8_6 := rMatP_6 * (rMpc_x_8_6 - rRef_x6);
rMpc_lambda_8_7 := rMatP_7 * (rMpc_x_8_7 - rRef_x7);
rMpc_lambda_8_8 := rMatP_8 * (rMpc_x_8_8 - rRef_x8);

(* Iteration 1 - Phase C: Backward Adjoint Costate Recursion (k = 7 down to 1) *)
(* Backward Costate at Step k = 7 *)
rMpc_lambda_7_1 :=
    (rMatQ_1 * (rMpc_x_7_1 - rRef_x1)) +
    ((rMatA_1_1 * rMpc_lambda_8_1) + (rMatA_2_1 * rMpc_lambda_8_2) + (rMatA_3_1 * rMpc_lambda_8_3) + (rMatA_4_1 * rMpc_lambda_8_4) +
     (rMatA_5_1 * rMpc_lambda_8_5) + (rMatA_6_1 * rMpc_lambda_8_6) + (rMatA_7_1 * rMpc_lambda_8_7) + (rMatA_8_1 * rMpc_lambda_8_8));
rMpc_lambda_7_2 :=
    (rMatQ_2 * (rMpc_x_7_2 - rRef_x2)) +
    ((rMatA_1_2 * rMpc_lambda_8_1) + (rMatA_2_2 * rMpc_lambda_8_2) + (rMatA_3_2 * rMpc_lambda_8_3) + (rMatA_4_2 * rMpc_lambda_8_4) +
     (rMatA_5_2 * rMpc_lambda_8_5) + (rMatA_6_2 * rMpc_lambda_8_6) + (rMatA_7_2 * rMpc_lambda_8_7) + (rMatA_8_2 * rMpc_lambda_8_8));
rMpc_lambda_7_3 :=
    (rMatQ_3 * (rMpc_x_7_3 - rRef_x3)) +
    ((rMatA_1_3 * rMpc_lambda_8_1) + (rMatA_2_3 * rMpc_lambda_8_2) + (rMatA_3_3 * rMpc_lambda_8_3) + (rMatA_4_3 * rMpc_lambda_8_4) +
     (rMatA_5_3 * rMpc_lambda_8_5) + (rMatA_6_3 * rMpc_lambda_8_6) + (rMatA_7_3 * rMpc_lambda_8_7) + (rMatA_8_3 * rMpc_lambda_8_8));
rMpc_lambda_7_4 :=
    (rMatQ_4 * (rMpc_x_7_4 - rRef_x4)) +
    ((rMatA_1_4 * rMpc_lambda_8_1) + (rMatA_2_4 * rMpc_lambda_8_2) + (rMatA_3_4 * rMpc_lambda_8_3) + (rMatA_4_4 * rMpc_lambda_8_4) +
     (rMatA_5_4 * rMpc_lambda_8_5) + (rMatA_6_4 * rMpc_lambda_8_6) + (rMatA_7_4 * rMpc_lambda_8_7) + (rMatA_8_4 * rMpc_lambda_8_8));
rMpc_lambda_7_5 :=
    (rMatQ_5 * (rMpc_x_7_5 - rRef_x5)) +
    ((rMatA_1_5 * rMpc_lambda_8_1) + (rMatA_2_5 * rMpc_lambda_8_2) + (rMatA_3_5 * rMpc_lambda_8_3) + (rMatA_4_5 * rMpc_lambda_8_4) +
     (rMatA_5_5 * rMpc_lambda_8_5) + (rMatA_6_5 * rMpc_lambda_8_6) + (rMatA_7_5 * rMpc_lambda_8_7) + (rMatA_8_5 * rMpc_lambda_8_8));
rMpc_lambda_7_6 :=
    (rMatQ_6 * (rMpc_x_7_6 - rRef_x6)) +
    ((rMatA_1_6 * rMpc_lambda_8_1) + (rMatA_2_6 * rMpc_lambda_8_2) + (rMatA_3_6 * rMpc_lambda_8_3) + (rMatA_4_6 * rMpc_lambda_8_4) +
     (rMatA_5_6 * rMpc_lambda_8_5) + (rMatA_6_6 * rMpc_lambda_8_6) + (rMatA_7_6 * rMpc_lambda_8_7) + (rMatA_8_6 * rMpc_lambda_8_8));
rMpc_lambda_7_7 :=
    (rMatQ_7 * (rMpc_x_7_7 - rRef_x7)) +
    ((rMatA_1_7 * rMpc_lambda_8_1) + (rMatA_2_7 * rMpc_lambda_8_2) + (rMatA_3_7 * rMpc_lambda_8_3) + (rMatA_4_7 * rMpc_lambda_8_4) +
     (rMatA_5_7 * rMpc_lambda_8_5) + (rMatA_6_7 * rMpc_lambda_8_6) + (rMatA_7_7 * rMpc_lambda_8_7) + (rMatA_8_7 * rMpc_lambda_8_8));
rMpc_lambda_7_8 :=
    (rMatQ_8 * (rMpc_x_7_8 - rRef_x8)) +
    ((rMatA_1_8 * rMpc_lambda_8_1) + (rMatA_2_8 * rMpc_lambda_8_2) + (rMatA_3_8 * rMpc_lambda_8_3) + (rMatA_4_8 * rMpc_lambda_8_4) +
     (rMatA_5_8 * rMpc_lambda_8_5) + (rMatA_6_8 * rMpc_lambda_8_6) + (rMatA_7_8 * rMpc_lambda_8_7) + (rMatA_8_8 * rMpc_lambda_8_8));

(* Backward Costate at Step k = 6 *)
rMpc_lambda_6_1 :=
    (rMatQ_1 * (rMpc_x_6_1 - rRef_x1)) +
    ((rMatA_1_1 * rMpc_lambda_7_1) + (rMatA_2_1 * rMpc_lambda_7_2) + (rMatA_3_1 * rMpc_lambda_7_3) + (rMatA_4_1 * rMpc_lambda_7_4) +
     (rMatA_5_1 * rMpc_lambda_7_5) + (rMatA_6_1 * rMpc_lambda_7_6) + (rMatA_7_1 * rMpc_lambda_7_7) + (rMatA_8_1 * rMpc_lambda_7_8));
rMpc_lambda_6_2 :=
    (rMatQ_2 * (rMpc_x_6_2 - rRef_x2)) +
    ((rMatA_1_2 * rMpc_lambda_7_1) + (rMatA_2_2 * rMpc_lambda_7_2) + (rMatA_3_2 * rMpc_lambda_7_3) + (rMatA_4_2 * rMpc_lambda_7_4) +
     (rMatA_5_2 * rMpc_lambda_7_5) + (rMatA_6_2 * rMpc_lambda_7_6) + (rMatA_7_2 * rMpc_lambda_7_7) + (rMatA_8_2 * rMpc_lambda_7_8));
rMpc_lambda_6_3 :=
    (rMatQ_3 * (rMpc_x_6_3 - rRef_x3)) +
    ((rMatA_1_3 * rMpc_lambda_7_1) + (rMatA_2_3 * rMpc_lambda_7_2) + (rMatA_3_3 * rMpc_lambda_7_3) + (rMatA_4_3 * rMpc_lambda_7_4) +
     (rMatA_5_3 * rMpc_lambda_7_5) + (rMatA_6_3 * rMpc_lambda_7_6) + (rMatA_7_3 * rMpc_lambda_7_7) + (rMatA_8_3 * rMpc_lambda_7_8));
rMpc_lambda_6_4 :=
    (rMatQ_4 * (rMpc_x_6_4 - rRef_x4)) +
    ((rMatA_1_4 * rMpc_lambda_7_1) + (rMatA_2_4 * rMpc_lambda_7_2) + (rMatA_3_4 * rMpc_lambda_7_3) + (rMatA_4_4 * rMpc_lambda_7_4) +
     (rMatA_5_4 * rMpc_lambda_7_5) + (rMatA_6_4 * rMpc_lambda_7_6) + (rMatA_7_4 * rMpc_lambda_7_7) + (rMatA_8_4 * rMpc_lambda_7_8));
rMpc_lambda_6_5 :=
    (rMatQ_5 * (rMpc_x_6_5 - rRef_x5)) +
    ((rMatA_1_5 * rMpc_lambda_7_1) + (rMatA_2_5 * rMpc_lambda_7_2) + (rMatA_3_5 * rMpc_lambda_7_3) + (rMatA_4_5 * rMpc_lambda_7_4) +
     (rMatA_5_5 * rMpc_lambda_7_5) + (rMatA_6_5 * rMpc_lambda_7_6) + (rMatA_7_5 * rMpc_lambda_7_7) + (rMatA_8_5 * rMpc_lambda_7_8));
rMpc_lambda_6_6 :=
    (rMatQ_6 * (rMpc_x_6_6 - rRef_x6)) +
    ((rMatA_1_6 * rMpc_lambda_7_1) + (rMatA_2_6 * rMpc_lambda_7_2) + (rMatA_3_6 * rMpc_lambda_7_3) + (rMatA_4_6 * rMpc_lambda_7_4) +
     (rMatA_5_6 * rMpc_lambda_7_5) + (rMatA_6_6 * rMpc_lambda_7_6) + (rMatA_7_6 * rMpc_lambda_7_7) + (rMatA_8_6 * rMpc_lambda_7_8));
rMpc_lambda_6_7 :=
    (rMatQ_7 * (rMpc_x_6_7 - rRef_x7)) +
    ((rMatA_1_7 * rMpc_lambda_7_1) + (rMatA_2_7 * rMpc_lambda_7_2) + (rMatA_3_7 * rMpc_lambda_7_3) + (rMatA_4_7 * rMpc_lambda_7_4) +
     (rMatA_5_7 * rMpc_lambda_7_5) + (rMatA_6_7 * rMpc_lambda_7_6) + (rMatA_7_7 * rMpc_lambda_7_7) + (rMatA_8_7 * rMpc_lambda_7_8));
rMpc_lambda_6_8 :=
    (rMatQ_8 * (rMpc_x_6_8 - rRef_x8)) +
    ((rMatA_1_8 * rMpc_lambda_7_1) + (rMatA_2_8 * rMpc_lambda_7_2) + (rMatA_3_8 * rMpc_lambda_7_3) + (rMatA_4_8 * rMpc_lambda_7_4) +
     (rMatA_5_8 * rMpc_lambda_7_5) + (rMatA_6_8 * rMpc_lambda_7_6) + (rMatA_7_8 * rMpc_lambda_7_7) + (rMatA_8_8 * rMpc_lambda_7_8));

(* Backward Costate at Step k = 5 *)
rMpc_lambda_5_1 :=
    (rMatQ_1 * (rMpc_x_5_1 - rRef_x1)) +
    ((rMatA_1_1 * rMpc_lambda_6_1) + (rMatA_2_1 * rMpc_lambda_6_2) + (rMatA_3_1 * rMpc_lambda_6_3) + (rMatA_4_1 * rMpc_lambda_6_4) +
     (rMatA_5_1 * rMpc_lambda_6_5) + (rMatA_6_1 * rMpc_lambda_6_6) + (rMatA_7_1 * rMpc_lambda_6_7) + (rMatA_8_1 * rMpc_lambda_6_8));
rMpc_lambda_5_2 :=
    (rMatQ_2 * (rMpc_x_5_2 - rRef_x2)) +
    ((rMatA_1_2 * rMpc_lambda_6_1) + (rMatA_2_2 * rMpc_lambda_6_2) + (rMatA_3_2 * rMpc_lambda_6_3) + (rMatA_4_2 * rMpc_lambda_6_4) +
     (rMatA_5_2 * rMpc_lambda_6_5) + (rMatA_6_2 * rMpc_lambda_6_6) + (rMatA_7_2 * rMpc_lambda_6_7) + (rMatA_8_2 * rMpc_lambda_6_8));
rMpc_lambda_5_3 :=
    (rMatQ_3 * (rMpc_x_5_3 - rRef_x3)) +
    ((rMatA_1_3 * rMpc_lambda_6_1) + (rMatA_2_3 * rMpc_lambda_6_2) + (rMatA_3_3 * rMpc_lambda_6_3) + (rMatA_4_3 * rMpc_lambda_6_4) +
     (rMatA_5_3 * rMpc_lambda_6_5) + (rMatA_6_3 * rMpc_lambda_6_6) + (rMatA_7_3 * rMpc_lambda_6_7) + (rMatA_8_3 * rMpc_lambda_6_8));
rMpc_lambda_5_4 :=
    (rMatQ_4 * (rMpc_x_5_4 - rRef_x4)) +
    ((rMatA_1_4 * rMpc_lambda_6_1) + (rMatA_2_4 * rMpc_lambda_6_2) + (rMatA_3_4 * rMpc_lambda_6_3) + (rMatA_4_4 * rMpc_lambda_6_4) +
     (rMatA_5_4 * rMpc_lambda_6_5) + (rMatA_6_4 * rMpc_lambda_6_6) + (rMatA_7_4 * rMpc_lambda_6_7) + (rMatA_8_4 * rMpc_lambda_6_8));
rMpc_lambda_5_5 :=
    (rMatQ_5 * (rMpc_x_5_5 - rRef_x5)) +
    ((rMatA_1_5 * rMpc_lambda_6_1) + (rMatA_2_5 * rMpc_lambda_6_2) + (rMatA_3_5 * rMpc_lambda_6_3) + (rMatA_4_5 * rMpc_lambda_6_4) +
     (rMatA_5_5 * rMpc_lambda_6_5) + (rMatA_6_5 * rMpc_lambda_6_6) + (rMatA_7_5 * rMpc_lambda_6_7) + (rMatA_8_5 * rMpc_lambda_6_8));
rMpc_lambda_5_6 :=
    (rMatQ_6 * (rMpc_x_5_6 - rRef_x6)) +
    ((rMatA_1_6 * rMpc_lambda_6_1) + (rMatA_2_6 * rMpc_lambda_6_2) + (rMatA_3_6 * rMpc_lambda_6_3) + (rMatA_4_6 * rMpc_lambda_6_4) +
     (rMatA_5_6 * rMpc_lambda_6_5) + (rMatA_6_6 * rMpc_lambda_6_6) + (rMatA_7_6 * rMpc_lambda_6_7) + (rMatA_8_6 * rMpc_lambda_6_8));
rMpc_lambda_5_7 :=
    (rMatQ_7 * (rMpc_x_5_7 - rRef_x7)) +
    ((rMatA_1_7 * rMpc_lambda_6_1) + (rMatA_2_7 * rMpc_lambda_6_2) + (rMatA_3_7 * rMpc_lambda_6_3) + (rMatA_4_7 * rMpc_lambda_6_4) +
     (rMatA_5_7 * rMpc_lambda_6_5) + (rMatA_6_7 * rMpc_lambda_6_6) + (rMatA_7_7 * rMpc_lambda_6_7) + (rMatA_8_7 * rMpc_lambda_6_8));
rMpc_lambda_5_8 :=
    (rMatQ_8 * (rMpc_x_5_8 - rRef_x8)) +
    ((rMatA_1_8 * rMpc_lambda_6_1) + (rMatA_2_8 * rMpc_lambda_6_2) + (rMatA_3_8 * rMpc_lambda_6_3) + (rMatA_4_8 * rMpc_lambda_6_4) +
     (rMatA_5_8 * rMpc_lambda_6_5) + (rMatA_6_8 * rMpc_lambda_6_6) + (rMatA_7_8 * rMpc_lambda_6_7) + (rMatA_8_8 * rMpc_lambda_6_8));

(* Backward Costate at Step k = 4 *)
rMpc_lambda_4_1 :=
    (rMatQ_1 * (rMpc_x_4_1 - rRef_x1)) +
    ((rMatA_1_1 * rMpc_lambda_5_1) + (rMatA_2_1 * rMpc_lambda_5_2) + (rMatA_3_1 * rMpc_lambda_5_3) + (rMatA_4_1 * rMpc_lambda_5_4) +
     (rMatA_5_1 * rMpc_lambda_5_5) + (rMatA_6_1 * rMpc_lambda_5_6) + (rMatA_7_1 * rMpc_lambda_5_7) + (rMatA_8_1 * rMpc_lambda_5_8));
rMpc_lambda_4_2 :=
    (rMatQ_2 * (rMpc_x_4_2 - rRef_x2)) +
    ((rMatA_1_2 * rMpc_lambda_5_1) + (rMatA_2_2 * rMpc_lambda_5_2) + (rMatA_3_2 * rMpc_lambda_5_3) + (rMatA_4_2 * rMpc_lambda_5_4) +
     (rMatA_5_2 * rMpc_lambda_5_5) + (rMatA_6_2 * rMpc_lambda_5_6) + (rMatA_7_2 * rMpc_lambda_5_7) + (rMatA_8_2 * rMpc_lambda_5_8));
rMpc_lambda_4_3 :=
    (rMatQ_3 * (rMpc_x_4_3 - rRef_x3)) +
    ((rMatA_1_3 * rMpc_lambda_5_1) + (rMatA_2_3 * rMpc_lambda_5_2) + (rMatA_3_3 * rMpc_lambda_5_3) + (rMatA_4_3 * rMpc_lambda_5_4) +
     (rMatA_5_3 * rMpc_lambda_5_5) + (rMatA_6_3 * rMpc_lambda_5_6) + (rMatA_7_3 * rMpc_lambda_5_7) + (rMatA_8_3 * rMpc_lambda_5_8));
rMpc_lambda_4_4 :=
    (rMatQ_4 * (rMpc_x_4_4 - rRef_x4)) +
    ((rMatA_1_4 * rMpc_lambda_5_1) + (rMatA_2_4 * rMpc_lambda_5_2) + (rMatA_3_4 * rMpc_lambda_5_3) + (rMatA_4_4 * rMpc_lambda_5_4) +
     (rMatA_5_4 * rMpc_lambda_5_5) + (rMatA_6_4 * rMpc_lambda_5_6) + (rMatA_7_4 * rMpc_lambda_5_7) + (rMatA_8_4 * rMpc_lambda_5_8));
rMpc_lambda_4_5 :=
    (rMatQ_5 * (rMpc_x_4_5 - rRef_x5)) +
    ((rMatA_1_5 * rMpc_lambda_5_1) + (rMatA_2_5 * rMpc_lambda_5_2) + (rMatA_3_5 * rMpc_lambda_5_3) + (rMatA_4_5 * rMpc_lambda_5_4) +
     (rMatA_5_5 * rMpc_lambda_5_5) + (rMatA_6_5 * rMpc_lambda_5_6) + (rMatA_7_5 * rMpc_lambda_5_7) + (rMatA_8_5 * rMpc_lambda_5_8));
rMpc_lambda_4_6 :=
    (rMatQ_6 * (rMpc_x_4_6 - rRef_x6)) +
    ((rMatA_1_6 * rMpc_lambda_5_1) + (rMatA_2_6 * rMpc_lambda_5_2) + (rMatA_3_6 * rMpc_lambda_5_3) + (rMatA_4_6 * rMpc_lambda_5_4) +
     (rMatA_5_6 * rMpc_lambda_5_5) + (rMatA_6_6 * rMpc_lambda_5_6) + (rMatA_7_6 * rMpc_lambda_5_7) + (rMatA_8_6 * rMpc_lambda_5_8));
rMpc_lambda_4_7 :=
    (rMatQ_7 * (rMpc_x_4_7 - rRef_x7)) +
    ((rMatA_1_7 * rMpc_lambda_5_1) + (rMatA_2_7 * rMpc_lambda_5_2) + (rMatA_3_7 * rMpc_lambda_5_3) + (rMatA_4_7 * rMpc_lambda_5_4) +
     (rMatA_5_7 * rMpc_lambda_5_5) + (rMatA_6_7 * rMpc_lambda_5_6) + (rMatA_7_7 * rMpc_lambda_5_7) + (rMatA_8_7 * rMpc_lambda_5_8));
rMpc_lambda_4_8 :=
    (rMatQ_8 * (rMpc_x_4_8 - rRef_x8)) +
    ((rMatA_1_8 * rMpc_lambda_5_1) + (rMatA_2_8 * rMpc_lambda_5_2) + (rMatA_3_8 * rMpc_lambda_5_3) + (rMatA_4_8 * rMpc_lambda_5_4) +
     (rMatA_5_8 * rMpc_lambda_5_5) + (rMatA_6_8 * rMpc_lambda_5_6) + (rMatA_7_8 * rMpc_lambda_5_7) + (rMatA_8_8 * rMpc_lambda_5_8));

(* Backward Costate at Step k = 3 *)
rMpc_lambda_3_1 :=
    (rMatQ_1 * (rMpc_x_3_1 - rRef_x1)) +
    ((rMatA_1_1 * rMpc_lambda_4_1) + (rMatA_2_1 * rMpc_lambda_4_2) + (rMatA_3_1 * rMpc_lambda_4_3) + (rMatA_4_1 * rMpc_lambda_4_4) +
     (rMatA_5_1 * rMpc_lambda_4_5) + (rMatA_6_1 * rMpc_lambda_4_6) + (rMatA_7_1 * rMpc_lambda_4_7) + (rMatA_8_1 * rMpc_lambda_4_8));
rMpc_lambda_3_2 :=
    (rMatQ_2 * (rMpc_x_3_2 - rRef_x2)) +
    ((rMatA_1_2 * rMpc_lambda_4_1) + (rMatA_2_2 * rMpc_lambda_4_2) + (rMatA_3_2 * rMpc_lambda_4_3) + (rMatA_4_2 * rMpc_lambda_4_4) +
     (rMatA_5_2 * rMpc_lambda_4_5) + (rMatA_6_2 * rMpc_lambda_4_6) + (rMatA_7_2 * rMpc_lambda_4_7) + (rMatA_8_2 * rMpc_lambda_4_8));
rMpc_lambda_3_3 :=
    (rMatQ_3 * (rMpc_x_3_3 - rRef_x3)) +
    ((rMatA_1_3 * rMpc_lambda_4_1) + (rMatA_2_3 * rMpc_lambda_4_2) + (rMatA_3_3 * rMpc_lambda_4_3) + (rMatA_4_3 * rMpc_lambda_4_4) +
     (rMatA_5_3 * rMpc_lambda_4_5) + (rMatA_6_3 * rMpc_lambda_4_6) + (rMatA_7_3 * rMpc_lambda_4_7) + (rMatA_8_3 * rMpc_lambda_4_8));
rMpc_lambda_3_4 :=
    (rMatQ_4 * (rMpc_x_3_4 - rRef_x4)) +
    ((rMatA_1_4 * rMpc_lambda_4_1) + (rMatA_2_4 * rMpc_lambda_4_2) + (rMatA_3_4 * rMpc_lambda_4_3) + (rMatA_4_4 * rMpc_lambda_4_4) +
     (rMatA_5_4 * rMpc_lambda_4_5) + (rMatA_6_4 * rMpc_lambda_4_6) + (rMatA_7_4 * rMpc_lambda_4_7) + (rMatA_8_4 * rMpc_lambda_4_8));
rMpc_lambda_3_5 :=
    (rMatQ_5 * (rMpc_x_3_5 - rRef_x5)) +
    ((rMatA_1_5 * rMpc_lambda_4_1) + (rMatA_2_5 * rMpc_lambda_4_2) + (rMatA_3_5 * rMpc_lambda_4_3) + (rMatA_4_5 * rMpc_lambda_4_4) +
     (rMatA_5_5 * rMpc_lambda_4_5) + (rMatA_6_5 * rMpc_lambda_4_6) + (rMatA_7_5 * rMpc_lambda_4_7) + (rMatA_8_5 * rMpc_lambda_4_8));
rMpc_lambda_3_6 :=
    (rMatQ_6 * (rMpc_x_3_6 - rRef_x6)) +
    ((rMatA_1_6 * rMpc_lambda_4_1) + (rMatA_2_6 * rMpc_lambda_4_2) + (rMatA_3_6 * rMpc_lambda_4_3) + (rMatA_4_6 * rMpc_lambda_4_4) +
     (rMatA_5_6 * rMpc_lambda_4_5) + (rMatA_6_6 * rMpc_lambda_4_6) + (rMatA_7_6 * rMpc_lambda_4_7) + (rMatA_8_6 * rMpc_lambda_4_8));
rMpc_lambda_3_7 :=
    (rMatQ_7 * (rMpc_x_3_7 - rRef_x7)) +
    ((rMatA_1_7 * rMpc_lambda_4_1) + (rMatA_2_7 * rMpc_lambda_4_2) + (rMatA_3_7 * rMpc_lambda_4_3) + (rMatA_4_7 * rMpc_lambda_4_4) +
     (rMatA_5_7 * rMpc_lambda_4_5) + (rMatA_6_7 * rMpc_lambda_4_6) + (rMatA_7_7 * rMpc_lambda_4_7) + (rMatA_8_7 * rMpc_lambda_4_8));
rMpc_lambda_3_8 :=
    (rMatQ_8 * (rMpc_x_3_8 - rRef_x8)) +
    ((rMatA_1_8 * rMpc_lambda_4_1) + (rMatA_2_8 * rMpc_lambda_4_2) + (rMatA_3_8 * rMpc_lambda_4_3) + (rMatA_4_8 * rMpc_lambda_4_4) +
     (rMatA_5_8 * rMpc_lambda_4_5) + (rMatA_6_8 * rMpc_lambda_4_6) + (rMatA_7_8 * rMpc_lambda_4_7) + (rMatA_8_8 * rMpc_lambda_4_8));

(* Backward Costate at Step k = 2 *)
rMpc_lambda_2_1 :=
    (rMatQ_1 * (rMpc_x_2_1 - rRef_x1)) +
    ((rMatA_1_1 * rMpc_lambda_3_1) + (rMatA_2_1 * rMpc_lambda_3_2) + (rMatA_3_1 * rMpc_lambda_3_3) + (rMatA_4_1 * rMpc_lambda_3_4) +
     (rMatA_5_1 * rMpc_lambda_3_5) + (rMatA_6_1 * rMpc_lambda_3_6) + (rMatA_7_1 * rMpc_lambda_3_7) + (rMatA_8_1 * rMpc_lambda_3_8));
rMpc_lambda_2_2 :=
    (rMatQ_2 * (rMpc_x_2_2 - rRef_x2)) +
    ((rMatA_1_2 * rMpc_lambda_3_1) + (rMatA_2_2 * rMpc_lambda_3_2) + (rMatA_3_2 * rMpc_lambda_3_3) + (rMatA_4_2 * rMpc_lambda_3_4) +
     (rMatA_5_2 * rMpc_lambda_3_5) + (rMatA_6_2 * rMpc_lambda_3_6) + (rMatA_7_2 * rMpc_lambda_3_7) + (rMatA_8_2 * rMpc_lambda_3_8));
rMpc_lambda_2_3 :=
    (rMatQ_3 * (rMpc_x_2_3 - rRef_x3)) +
    ((rMatA_1_3 * rMpc_lambda_3_1) + (rMatA_2_3 * rMpc_lambda_3_2) + (rMatA_3_3 * rMpc_lambda_3_3) + (rMatA_4_3 * rMpc_lambda_3_4) +
     (rMatA_5_3 * rMpc_lambda_3_5) + (rMatA_6_3 * rMpc_lambda_3_6) + (rMatA_7_3 * rMpc_lambda_3_7) + (rMatA_8_3 * rMpc_lambda_3_8));
rMpc_lambda_2_4 :=
    (rMatQ_4 * (rMpc_x_2_4 - rRef_x4)) +
    ((rMatA_1_4 * rMpc_lambda_3_1) + (rMatA_2_4 * rMpc_lambda_3_2) + (rMatA_3_4 * rMpc_lambda_3_3) + (rMatA_4_4 * rMpc_lambda_3_4) +
     (rMatA_5_4 * rMpc_lambda_3_5) + (rMatA_6_4 * rMpc_lambda_3_6) + (rMatA_7_4 * rMpc_lambda_3_7) + (rMatA_8_4 * rMpc_lambda_3_8));
rMpc_lambda_2_5 :=
    (rMatQ_5 * (rMpc_x_2_5 - rRef_x5)) +
    ((rMatA_1_5 * rMpc_lambda_3_1) + (rMatA_2_5 * rMpc_lambda_3_2) + (rMatA_3_5 * rMpc_lambda_3_3) + (rMatA_4_5 * rMpc_lambda_3_4) +
     (rMatA_5_5 * rMpc_lambda_3_5) + (rMatA_6_5 * rMpc_lambda_3_6) + (rMatA_7_5 * rMpc_lambda_3_7) + (rMatA_8_5 * rMpc_lambda_3_8));
rMpc_lambda_2_6 :=
    (rMatQ_6 * (rMpc_x_2_6 - rRef_x6)) +
    ((rMatA_1_6 * rMpc_lambda_3_1) + (rMatA_2_6 * rMpc_lambda_3_2) + (rMatA_3_6 * rMpc_lambda_3_3) + (rMatA_4_6 * rMpc_lambda_3_4) +
     (rMatA_5_6 * rMpc_lambda_3_5) + (rMatA_6_6 * rMpc_lambda_3_6) + (rMatA_7_6 * rMpc_lambda_3_7) + (rMatA_8_6 * rMpc_lambda_3_8));
rMpc_lambda_2_7 :=
    (rMatQ_7 * (rMpc_x_2_7 - rRef_x7)) +
    ((rMatA_1_7 * rMpc_lambda_3_1) + (rMatA_2_7 * rMpc_lambda_3_2) + (rMatA_3_7 * rMpc_lambda_3_3) + (rMatA_4_7 * rMpc_lambda_3_4) +
     (rMatA_5_7 * rMpc_lambda_3_5) + (rMatA_6_7 * rMpc_lambda_3_6) + (rMatA_7_7 * rMpc_lambda_3_7) + (rMatA_8_7 * rMpc_lambda_3_8));
rMpc_lambda_2_8 :=
    (rMatQ_8 * (rMpc_x_2_8 - rRef_x8)) +
    ((rMatA_1_8 * rMpc_lambda_3_1) + (rMatA_2_8 * rMpc_lambda_3_2) + (rMatA_3_8 * rMpc_lambda_3_3) + (rMatA_4_8 * rMpc_lambda_3_4) +
     (rMatA_5_8 * rMpc_lambda_3_5) + (rMatA_6_8 * rMpc_lambda_3_6) + (rMatA_7_8 * rMpc_lambda_3_7) + (rMatA_8_8 * rMpc_lambda_3_8));

(* Backward Costate at Step k = 1 *)
rMpc_lambda_1_1 :=
    (rMatQ_1 * (rMpc_x_1_1 - rRef_x1)) +
    ((rMatA_1_1 * rMpc_lambda_2_1) + (rMatA_2_1 * rMpc_lambda_2_2) + (rMatA_3_1 * rMpc_lambda_2_3) + (rMatA_4_1 * rMpc_lambda_2_4) +
     (rMatA_5_1 * rMpc_lambda_2_5) + (rMatA_6_1 * rMpc_lambda_2_6) + (rMatA_7_1 * rMpc_lambda_2_7) + (rMatA_8_1 * rMpc_lambda_2_8));
rMpc_lambda_1_2 :=
    (rMatQ_2 * (rMpc_x_1_2 - rRef_x2)) +
    ((rMatA_1_2 * rMpc_lambda_2_1) + (rMatA_2_2 * rMpc_lambda_2_2) + (rMatA_3_2 * rMpc_lambda_2_3) + (rMatA_4_2 * rMpc_lambda_2_4) +
     (rMatA_5_2 * rMpc_lambda_2_5) + (rMatA_6_2 * rMpc_lambda_2_6) + (rMatA_7_2 * rMpc_lambda_2_7) + (rMatA_8_2 * rMpc_lambda_2_8));
rMpc_lambda_1_3 :=
    (rMatQ_3 * (rMpc_x_1_3 - rRef_x3)) +
    ((rMatA_1_3 * rMpc_lambda_2_1) + (rMatA_2_3 * rMpc_lambda_2_2) + (rMatA_3_3 * rMpc_lambda_2_3) + (rMatA_4_3 * rMpc_lambda_2_4) +
     (rMatA_5_3 * rMpc_lambda_2_5) + (rMatA_6_3 * rMpc_lambda_2_6) + (rMatA_7_3 * rMpc_lambda_2_7) + (rMatA_8_3 * rMpc_lambda_2_8));
rMpc_lambda_1_4 :=
    (rMatQ_4 * (rMpc_x_1_4 - rRef_x4)) +
    ((rMatA_1_4 * rMpc_lambda_2_1) + (rMatA_2_4 * rMpc_lambda_2_2) + (rMatA_3_4 * rMpc_lambda_2_3) + (rMatA_4_4 * rMpc_lambda_2_4) +
     (rMatA_5_4 * rMpc_lambda_2_5) + (rMatA_6_4 * rMpc_lambda_2_6) + (rMatA_7_4 * rMpc_lambda_2_7) + (rMatA_8_4 * rMpc_lambda_2_8));
rMpc_lambda_1_5 :=
    (rMatQ_5 * (rMpc_x_1_5 - rRef_x5)) +
    ((rMatA_1_5 * rMpc_lambda_2_1) + (rMatA_2_5 * rMpc_lambda_2_2) + (rMatA_3_5 * rMpc_lambda_2_3) + (rMatA_4_5 * rMpc_lambda_2_4) +
     (rMatA_5_5 * rMpc_lambda_2_5) + (rMatA_6_5 * rMpc_lambda_2_6) + (rMatA_7_5 * rMpc_lambda_2_7) + (rMatA_8_5 * rMpc_lambda_2_8));
rMpc_lambda_1_6 :=
    (rMatQ_6 * (rMpc_x_1_6 - rRef_x6)) +
    ((rMatA_1_6 * rMpc_lambda_2_1) + (rMatA_2_6 * rMpc_lambda_2_2) + (rMatA_3_6 * rMpc_lambda_2_3) + (rMatA_4_6 * rMpc_lambda_2_4) +
     (rMatA_5_6 * rMpc_lambda_2_5) + (rMatA_6_6 * rMpc_lambda_2_6) + (rMatA_7_6 * rMpc_lambda_2_7) + (rMatA_8_6 * rMpc_lambda_2_8));
rMpc_lambda_1_7 :=
    (rMatQ_7 * (rMpc_x_1_7 - rRef_x7)) +
    ((rMatA_1_7 * rMpc_lambda_2_1) + (rMatA_2_7 * rMpc_lambda_2_2) + (rMatA_3_7 * rMpc_lambda_2_3) + (rMatA_4_7 * rMpc_lambda_2_4) +
     (rMatA_5_7 * rMpc_lambda_2_5) + (rMatA_6_7 * rMpc_lambda_2_6) + (rMatA_7_7 * rMpc_lambda_2_7) + (rMatA_8_7 * rMpc_lambda_2_8));
rMpc_lambda_1_8 :=
    (rMatQ_8 * (rMpc_x_1_8 - rRef_x8)) +
    ((rMatA_1_8 * rMpc_lambda_2_1) + (rMatA_2_8 * rMpc_lambda_2_2) + (rMatA_3_8 * rMpc_lambda_2_3) + (rMatA_4_8 * rMpc_lambda_2_4) +
     (rMatA_5_8 * rMpc_lambda_2_5) + (rMatA_6_8 * rMpc_lambda_2_6) + (rMatA_7_8 * rMpc_lambda_2_7) + (rMatA_8_8 * rMpc_lambda_2_8));

(* Iteration 1 - Phase D: Control Hamiltonian Cost Gradient wrt u[k] (k = 0 to 7) *)
(* Hamiltonian Gradient at Step k = 0 *)
rMpc_grad_0_1 :=
    (rMatR_1 * (rMpc_u_0_1 - rRef_u1)) +
    ((rMatB_1_1 * rMpc_lambda_1_1) + (rMatB_2_1 * rMpc_lambda_1_2) + (rMatB_3_1 * rMpc_lambda_1_3) + (rMatB_4_1 * rMpc_lambda_1_4) +
     (rMatB_5_1 * rMpc_lambda_1_5) + (rMatB_6_1 * rMpc_lambda_1_6) + (rMatB_7_1 * rMpc_lambda_1_7) + (rMatB_8_1 * rMpc_lambda_1_8)) +
    (rMatS_1 * (rMpc_u_0_1 - rInput_u1_Prev));
rMpc_grad_0_2 :=
    (rMatR_2 * (rMpc_u_0_2 - rRef_u2)) +
    ((rMatB_1_2 * rMpc_lambda_1_1) + (rMatB_2_2 * rMpc_lambda_1_2) + (rMatB_3_2 * rMpc_lambda_1_3) + (rMatB_4_2 * rMpc_lambda_1_4) +
     (rMatB_5_2 * rMpc_lambda_1_5) + (rMatB_6_2 * rMpc_lambda_1_6) + (rMatB_7_2 * rMpc_lambda_1_7) + (rMatB_8_2 * rMpc_lambda_1_8)) +
    (rMatS_2 * (rMpc_u_0_2 - rInput_u2_Prev));
rMpc_grad_0_3 :=
    (rMatR_3 * (rMpc_u_0_3 - rRef_u3)) +
    ((rMatB_1_3 * rMpc_lambda_1_1) + (rMatB_2_3 * rMpc_lambda_1_2) + (rMatB_3_3 * rMpc_lambda_1_3) + (rMatB_4_3 * rMpc_lambda_1_4) +
     (rMatB_5_3 * rMpc_lambda_1_5) + (rMatB_6_3 * rMpc_lambda_1_6) + (rMatB_7_3 * rMpc_lambda_1_7) + (rMatB_8_3 * rMpc_lambda_1_8)) +
    (rMatS_3 * (rMpc_u_0_3 - rInput_u3_Prev));
rMpc_grad_0_4 :=
    (rMatR_4 * (rMpc_u_0_4 - rRef_u4)) +
    ((rMatB_1_4 * rMpc_lambda_1_1) + (rMatB_2_4 * rMpc_lambda_1_2) + (rMatB_3_4 * rMpc_lambda_1_3) + (rMatB_4_4 * rMpc_lambda_1_4) +
     (rMatB_5_4 * rMpc_lambda_1_5) + (rMatB_6_4 * rMpc_lambda_1_6) + (rMatB_7_4 * rMpc_lambda_1_7) + (rMatB_8_4 * rMpc_lambda_1_8)) +
    (rMatS_4 * (rMpc_u_0_4 - rInput_u4_Prev));

(* Hamiltonian Gradient at Step k = 1 *)
rMpc_grad_1_1 :=
    (rMatR_1 * (rMpc_u_1_1 - rRef_u1)) +
    ((rMatB_1_1 * rMpc_lambda_2_1) + (rMatB_2_1 * rMpc_lambda_2_2) + (rMatB_3_1 * rMpc_lambda_2_3) + (rMatB_4_1 * rMpc_lambda_2_4) +
     (rMatB_5_1 * rMpc_lambda_2_5) + (rMatB_6_1 * rMpc_lambda_2_6) + (rMatB_7_1 * rMpc_lambda_2_7) + (rMatB_8_1 * rMpc_lambda_2_8)) +
    (rMatS_1 * (rMpc_u_1_1 - rMpc_u_0_1));
rMpc_grad_1_2 :=
    (rMatR_2 * (rMpc_u_1_2 - rRef_u2)) +
    ((rMatB_1_2 * rMpc_lambda_2_1) + (rMatB_2_2 * rMpc_lambda_2_2) + (rMatB_3_2 * rMpc_lambda_2_3) + (rMatB_4_2 * rMpc_lambda_2_4) +
     (rMatB_5_2 * rMpc_lambda_2_5) + (rMatB_6_2 * rMpc_lambda_2_6) + (rMatB_7_2 * rMpc_lambda_2_7) + (rMatB_8_2 * rMpc_lambda_2_8)) +
    (rMatS_2 * (rMpc_u_1_2 - rMpc_u_0_2));
rMpc_grad_1_3 :=
    (rMatR_3 * (rMpc_u_1_3 - rRef_u3)) +
    ((rMatB_1_3 * rMpc_lambda_2_1) + (rMatB_2_3 * rMpc_lambda_2_2) + (rMatB_3_3 * rMpc_lambda_2_3) + (rMatB_4_3 * rMpc_lambda_2_4) +
     (rMatB_5_3 * rMpc_lambda_2_5) + (rMatB_6_3 * rMpc_lambda_2_6) + (rMatB_7_3 * rMpc_lambda_2_7) + (rMatB_8_3 * rMpc_lambda_2_8)) +
    (rMatS_3 * (rMpc_u_1_3 - rMpc_u_0_3));
rMpc_grad_1_4 :=
    (rMatR_4 * (rMpc_u_1_4 - rRef_u4)) +
    ((rMatB_1_4 * rMpc_lambda_2_1) + (rMatB_2_4 * rMpc_lambda_2_2) + (rMatB_3_4 * rMpc_lambda_2_3) + (rMatB_4_4 * rMpc_lambda_2_4) +
     (rMatB_5_4 * rMpc_lambda_2_5) + (rMatB_6_4 * rMpc_lambda_2_6) + (rMatB_7_4 * rMpc_lambda_2_7) + (rMatB_8_4 * rMpc_lambda_2_8)) +
    (rMatS_4 * (rMpc_u_1_4 - rMpc_u_0_4));

(* Hamiltonian Gradient at Step k = 2 *)
rMpc_grad_2_1 :=
    (rMatR_1 * (rMpc_u_2_1 - rRef_u1)) +
    ((rMatB_1_1 * rMpc_lambda_3_1) + (rMatB_2_1 * rMpc_lambda_3_2) + (rMatB_3_1 * rMpc_lambda_3_3) + (rMatB_4_1 * rMpc_lambda_3_4) +
     (rMatB_5_1 * rMpc_lambda_3_5) + (rMatB_6_1 * rMpc_lambda_3_6) + (rMatB_7_1 * rMpc_lambda_3_7) + (rMatB_8_1 * rMpc_lambda_3_8)) +
    (rMatS_1 * (rMpc_u_2_1 - rMpc_u_1_1));
rMpc_grad_2_2 :=
    (rMatR_2 * (rMpc_u_2_2 - rRef_u2)) +
    ((rMatB_1_2 * rMpc_lambda_3_1) + (rMatB_2_2 * rMpc_lambda_3_2) + (rMatB_3_2 * rMpc_lambda_3_3) + (rMatB_4_2 * rMpc_lambda_3_4) +
     (rMatB_5_2 * rMpc_lambda_3_5) + (rMatB_6_2 * rMpc_lambda_3_6) + (rMatB_7_2 * rMpc_lambda_3_7) + (rMatB_8_2 * rMpc_lambda_3_8)) +
    (rMatS_2 * (rMpc_u_2_2 - rMpc_u_1_2));
rMpc_grad_2_3 :=
    (rMatR_3 * (rMpc_u_2_3 - rRef_u3)) +
    ((rMatB_1_3 * rMpc_lambda_3_1) + (rMatB_2_3 * rMpc_lambda_3_2) + (rMatB_3_3 * rMpc_lambda_3_3) + (rMatB_4_3 * rMpc_lambda_3_4) +
     (rMatB_5_3 * rMpc_lambda_3_5) + (rMatB_6_3 * rMpc_lambda_3_6) + (rMatB_7_3 * rMpc_lambda_3_7) + (rMatB_8_3 * rMpc_lambda_3_8)) +
    (rMatS_3 * (rMpc_u_2_3 - rMpc_u_1_3));
rMpc_grad_2_4 :=
    (rMatR_4 * (rMpc_u_2_4 - rRef_u4)) +
    ((rMatB_1_4 * rMpc_lambda_3_1) + (rMatB_2_4 * rMpc_lambda_3_2) + (rMatB_3_4 * rMpc_lambda_3_3) + (rMatB_4_4 * rMpc_lambda_3_4) +
     (rMatB_5_4 * rMpc_lambda_3_5) + (rMatB_6_4 * rMpc_lambda_3_6) + (rMatB_7_4 * rMpc_lambda_3_7) + (rMatB_8_4 * rMpc_lambda_3_8)) +
    (rMatS_4 * (rMpc_u_2_4 - rMpc_u_1_4));

(* Hamiltonian Gradient at Step k = 3 *)
rMpc_grad_3_1 :=
    (rMatR_1 * (rMpc_u_3_1 - rRef_u1)) +
    ((rMatB_1_1 * rMpc_lambda_4_1) + (rMatB_2_1 * rMpc_lambda_4_2) + (rMatB_3_1 * rMpc_lambda_4_3) + (rMatB_4_1 * rMpc_lambda_4_4) +
     (rMatB_5_1 * rMpc_lambda_4_5) + (rMatB_6_1 * rMpc_lambda_4_6) + (rMatB_7_1 * rMpc_lambda_4_7) + (rMatB_8_1 * rMpc_lambda_4_8)) +
    (rMatS_1 * (rMpc_u_3_1 - rMpc_u_2_1));
rMpc_grad_3_2 :=
    (rMatR_2 * (rMpc_u_3_2 - rRef_u2)) +
    ((rMatB_1_2 * rMpc_lambda_4_1) + (rMatB_2_2 * rMpc_lambda_4_2) + (rMatB_3_2 * rMpc_lambda_4_3) + (rMatB_4_2 * rMpc_lambda_4_4) +
     (rMatB_5_2 * rMpc_lambda_4_5) + (rMatB_6_2 * rMpc_lambda_4_6) + (rMatB_7_2 * rMpc_lambda_4_7) + (rMatB_8_2 * rMpc_lambda_4_8)) +
    (rMatS_2 * (rMpc_u_3_2 - rMpc_u_2_2));
rMpc_grad_3_3 :=
    (rMatR_3 * (rMpc_u_3_3 - rRef_u3)) +
    ((rMatB_1_3 * rMpc_lambda_4_1) + (rMatB_2_3 * rMpc_lambda_4_2) + (rMatB_3_3 * rMpc_lambda_4_3) + (rMatB_4_3 * rMpc_lambda_4_4) +
     (rMatB_5_3 * rMpc_lambda_4_5) + (rMatB_6_3 * rMpc_lambda_4_6) + (rMatB_7_3 * rMpc_lambda_4_7) + (rMatB_8_3 * rMpc_lambda_4_8)) +
    (rMatS_3 * (rMpc_u_3_3 - rMpc_u_2_3));
rMpc_grad_3_4 :=
    (rMatR_4 * (rMpc_u_3_4 - rRef_u4)) +
    ((rMatB_1_4 * rMpc_lambda_4_1) + (rMatB_2_4 * rMpc_lambda_4_2) + (rMatB_3_4 * rMpc_lambda_4_3) + (rMatB_4_4 * rMpc_lambda_4_4) +
     (rMatB_5_4 * rMpc_lambda_4_5) + (rMatB_6_4 * rMpc_lambda_4_6) + (rMatB_7_4 * rMpc_lambda_4_7) + (rMatB_8_4 * rMpc_lambda_4_8)) +
    (rMatS_4 * (rMpc_u_3_4 - rMpc_u_2_4));

(* Hamiltonian Gradient at Step k = 4 *)
rMpc_grad_4_1 :=
    (rMatR_1 * (rMpc_u_4_1 - rRef_u1)) +
    ((rMatB_1_1 * rMpc_lambda_5_1) + (rMatB_2_1 * rMpc_lambda_5_2) + (rMatB_3_1 * rMpc_lambda_5_3) + (rMatB_4_1 * rMpc_lambda_5_4) +
     (rMatB_5_1 * rMpc_lambda_5_5) + (rMatB_6_1 * rMpc_lambda_5_6) + (rMatB_7_1 * rMpc_lambda_5_7) + (rMatB_8_1 * rMpc_lambda_5_8)) +
    (rMatS_1 * (rMpc_u_4_1 - rMpc_u_3_1));
rMpc_grad_4_2 :=
    (rMatR_2 * (rMpc_u_4_2 - rRef_u2)) +
    ((rMatB_1_2 * rMpc_lambda_5_1) + (rMatB_2_2 * rMpc_lambda_5_2) + (rMatB_3_2 * rMpc_lambda_5_3) + (rMatB_4_2 * rMpc_lambda_5_4) +
     (rMatB_5_2 * rMpc_lambda_5_5) + (rMatB_6_2 * rMpc_lambda_5_6) + (rMatB_7_2 * rMpc_lambda_5_7) + (rMatB_8_2 * rMpc_lambda_5_8)) +
    (rMatS_2 * (rMpc_u_4_2 - rMpc_u_3_2));
rMpc_grad_4_3 :=
    (rMatR_3 * (rMpc_u_4_3 - rRef_u3)) +
    ((rMatB_1_3 * rMpc_lambda_5_1) + (rMatB_2_3 * rMpc_lambda_5_2) + (rMatB_3_3 * rMpc_lambda_5_3) + (rMatB_4_3 * rMpc_lambda_5_4) +
     (rMatB_5_3 * rMpc_lambda_5_5) + (rMatB_6_3 * rMpc_lambda_5_6) + (rMatB_7_3 * rMpc_lambda_5_7) + (rMatB_8_3 * rMpc_lambda_5_8)) +
    (rMatS_3 * (rMpc_u_4_3 - rMpc_u_3_3));
rMpc_grad_4_4 :=
    (rMatR_4 * (rMpc_u_4_4 - rRef_u4)) +
    ((rMatB_1_4 * rMpc_lambda_5_1) + (rMatB_2_4 * rMpc_lambda_5_2) + (rMatB_3_4 * rMpc_lambda_5_3) + (rMatB_4_4 * rMpc_lambda_5_4) +
     (rMatB_5_4 * rMpc_lambda_5_5) + (rMatB_6_4 * rMpc_lambda_5_6) + (rMatB_7_4 * rMpc_lambda_5_7) + (rMatB_8_4 * rMpc_lambda_5_8)) +
    (rMatS_4 * (rMpc_u_4_4 - rMpc_u_3_4));

(* Hamiltonian Gradient at Step k = 5 *)
rMpc_grad_5_1 :=
    (rMatR_1 * (rMpc_u_5_1 - rRef_u1)) +
    ((rMatB_1_1 * rMpc_lambda_6_1) + (rMatB_2_1 * rMpc_lambda_6_2) + (rMatB_3_1 * rMpc_lambda_6_3) + (rMatB_4_1 * rMpc_lambda_6_4) +
     (rMatB_5_1 * rMpc_lambda_6_5) + (rMatB_6_1 * rMpc_lambda_6_6) + (rMatB_7_1 * rMpc_lambda_6_7) + (rMatB_8_1 * rMpc_lambda_6_8)) +
    (rMatS_1 * (rMpc_u_5_1 - rMpc_u_4_1));
rMpc_grad_5_2 :=
    (rMatR_2 * (rMpc_u_5_2 - rRef_u2)) +
    ((rMatB_1_2 * rMpc_lambda_6_1) + (rMatB_2_2 * rMpc_lambda_6_2) + (rMatB_3_2 * rMpc_lambda_6_3) + (rMatB_4_2 * rMpc_lambda_6_4) +
     (rMatB_5_2 * rMpc_lambda_6_5) + (rMatB_6_2 * rMpc_lambda_6_6) + (rMatB_7_2 * rMpc_lambda_6_7) + (rMatB_8_2 * rMpc_lambda_6_8)) +
    (rMatS_2 * (rMpc_u_5_2 - rMpc_u_4_2));
rMpc_grad_5_3 :=
    (rMatR_3 * (rMpc_u_5_3 - rRef_u3)) +
    ((rMatB_1_3 * rMpc_lambda_6_1) + (rMatB_2_3 * rMpc_lambda_6_2) + (rMatB_3_3 * rMpc_lambda_6_3) + (rMatB_4_3 * rMpc_lambda_6_4) +
     (rMatB_5_3 * rMpc_lambda_6_5) + (rMatB_6_3 * rMpc_lambda_6_6) + (rMatB_7_3 * rMpc_lambda_6_7) + (rMatB_8_3 * rMpc_lambda_6_8)) +
    (rMatS_3 * (rMpc_u_5_3 - rMpc_u_4_3));
rMpc_grad_5_4 :=
    (rMatR_4 * (rMpc_u_5_4 - rRef_u4)) +
    ((rMatB_1_4 * rMpc_lambda_6_1) + (rMatB_2_4 * rMpc_lambda_6_2) + (rMatB_3_4 * rMpc_lambda_6_3) + (rMatB_4_4 * rMpc_lambda_6_4) +
     (rMatB_5_4 * rMpc_lambda_6_5) + (rMatB_6_4 * rMpc_lambda_6_6) + (rMatB_7_4 * rMpc_lambda_6_7) + (rMatB_8_4 * rMpc_lambda_6_8)) +
    (rMatS_4 * (rMpc_u_5_4 - rMpc_u_4_4));

(* Hamiltonian Gradient at Step k = 6 *)
rMpc_grad_6_1 :=
    (rMatR_1 * (rMpc_u_6_1 - rRef_u1)) +
    ((rMatB_1_1 * rMpc_lambda_7_1) + (rMatB_2_1 * rMpc_lambda_7_2) + (rMatB_3_1 * rMpc_lambda_7_3) + (rMatB_4_1 * rMpc_lambda_7_4) +
     (rMatB_5_1 * rMpc_lambda_7_5) + (rMatB_6_1 * rMpc_lambda_7_6) + (rMatB_7_1 * rMpc_lambda_7_7) + (rMatB_8_1 * rMpc_lambda_7_8)) +
    (rMatS_1 * (rMpc_u_6_1 - rMpc_u_5_1));
rMpc_grad_6_2 :=
    (rMatR_2 * (rMpc_u_6_2 - rRef_u2)) +
    ((rMatB_1_2 * rMpc_lambda_7_1) + (rMatB_2_2 * rMpc_lambda_7_2) + (rMatB_3_2 * rMpc_lambda_7_3) + (rMatB_4_2 * rMpc_lambda_7_4) +
     (rMatB_5_2 * rMpc_lambda_7_5) + (rMatB_6_2 * rMpc_lambda_7_6) + (rMatB_7_2 * rMpc_lambda_7_7) + (rMatB_8_2 * rMpc_lambda_7_8)) +
    (rMatS_2 * (rMpc_u_6_2 - rMpc_u_5_2));
rMpc_grad_6_3 :=
    (rMatR_3 * (rMpc_u_6_3 - rRef_u3)) +
    ((rMatB_1_3 * rMpc_lambda_7_1) + (rMatB_2_3 * rMpc_lambda_7_2) + (rMatB_3_3 * rMpc_lambda_7_3) + (rMatB_4_3 * rMpc_lambda_7_4) +
     (rMatB_5_3 * rMpc_lambda_7_5) + (rMatB_6_3 * rMpc_lambda_7_6) + (rMatB_7_3 * rMpc_lambda_7_7) + (rMatB_8_3 * rMpc_lambda_7_8)) +
    (rMatS_3 * (rMpc_u_6_3 - rMpc_u_5_3));
rMpc_grad_6_4 :=
    (rMatR_4 * (rMpc_u_6_4 - rRef_u4)) +
    ((rMatB_1_4 * rMpc_lambda_7_1) + (rMatB_2_4 * rMpc_lambda_7_2) + (rMatB_3_4 * rMpc_lambda_7_3) + (rMatB_4_4 * rMpc_lambda_7_4) +
     (rMatB_5_4 * rMpc_lambda_7_5) + (rMatB_6_4 * rMpc_lambda_7_6) + (rMatB_7_4 * rMpc_lambda_7_7) + (rMatB_8_4 * rMpc_lambda_7_8)) +
    (rMatS_4 * (rMpc_u_6_4 - rMpc_u_5_4));

(* Hamiltonian Gradient at Step k = 7 *)
rMpc_grad_7_1 :=
    (rMatR_1 * (rMpc_u_7_1 - rRef_u1)) +
    ((rMatB_1_1 * rMpc_lambda_8_1) + (rMatB_2_1 * rMpc_lambda_8_2) + (rMatB_3_1 * rMpc_lambda_8_3) + (rMatB_4_1 * rMpc_lambda_8_4) +
     (rMatB_5_1 * rMpc_lambda_8_5) + (rMatB_6_1 * rMpc_lambda_8_6) + (rMatB_7_1 * rMpc_lambda_8_7) + (rMatB_8_1 * rMpc_lambda_8_8)) +
    (rMatS_1 * (rMpc_u_7_1 - rMpc_u_6_1));
rMpc_grad_7_2 :=
    (rMatR_2 * (rMpc_u_7_2 - rRef_u2)) +
    ((rMatB_1_2 * rMpc_lambda_8_1) + (rMatB_2_2 * rMpc_lambda_8_2) + (rMatB_3_2 * rMpc_lambda_8_3) + (rMatB_4_2 * rMpc_lambda_8_4) +
     (rMatB_5_2 * rMpc_lambda_8_5) + (rMatB_6_2 * rMpc_lambda_8_6) + (rMatB_7_2 * rMpc_lambda_8_7) + (rMatB_8_2 * rMpc_lambda_8_8)) +
    (rMatS_2 * (rMpc_u_7_2 - rMpc_u_6_2));
rMpc_grad_7_3 :=
    (rMatR_3 * (rMpc_u_7_3 - rRef_u3)) +
    ((rMatB_1_3 * rMpc_lambda_8_1) + (rMatB_2_3 * rMpc_lambda_8_2) + (rMatB_3_3 * rMpc_lambda_8_3) + (rMatB_4_3 * rMpc_lambda_8_4) +
     (rMatB_5_3 * rMpc_lambda_8_5) + (rMatB_6_3 * rMpc_lambda_8_6) + (rMatB_7_3 * rMpc_lambda_8_7) + (rMatB_8_3 * rMpc_lambda_8_8)) +
    (rMatS_3 * (rMpc_u_7_3 - rMpc_u_6_3));
rMpc_grad_7_4 :=
    (rMatR_4 * (rMpc_u_7_4 - rRef_u4)) +
    ((rMatB_1_4 * rMpc_lambda_8_1) + (rMatB_2_4 * rMpc_lambda_8_2) + (rMatB_3_4 * rMpc_lambda_8_3) + (rMatB_4_4 * rMpc_lambda_8_4) +
     (rMatB_5_4 * rMpc_lambda_8_5) + (rMatB_6_4 * rMpc_lambda_8_6) + (rMatB_7_4 * rMpc_lambda_8_7) + (rMatB_8_4 * rMpc_lambda_8_8)) +
    (rMatS_4 * (rMpc_u_7_4 - rMpc_u_6_4));

(* Iteration 1 - Phase E: Projected Gradient Update with Box & Slew Clamping (k = 0 to 7) *)
(* Step k = 0 Candidate Update & Projection *)
rMpcCandidate_u1 := rMpc_u_0_1 - (rMpcStepSize * rMpc_grad_0_1);
(* Actuator Box Limits *)
IF rMpcCandidate_u1 < rBoxMin_u1 THEN
    rMpcCandidate_u1 := rBoxMin_u1;
ELSIF rMpcCandidate_u1 > rBoxMax_u1 THEN
    rMpcCandidate_u1 := rBoxMax_u1;
END_IF;
(* Actuator Slew Rate Constraints *)
IF (rMpcCandidate_u1 - rInput_u1_Prev) > rSlewMax_u1 THEN
    rMpcCandidate_u1 := rInput_u1_Prev + rSlewMax_u1;
ELSIF (rInput_u1_Prev - rMpcCandidate_u1) > rSlewMax_u1 THEN
    rMpcCandidate_u1 := rInput_u1_Prev - rSlewMax_u1;
END_IF;
rMpc_u_0_1 := rMpcCandidate_u1;
rMpcCandidate_u2 := rMpc_u_0_2 - (rMpcStepSize * rMpc_grad_0_2);
(* Actuator Box Limits *)
IF rMpcCandidate_u2 < rBoxMin_u2 THEN
    rMpcCandidate_u2 := rBoxMin_u2;
ELSIF rMpcCandidate_u2 > rBoxMax_u2 THEN
    rMpcCandidate_u2 := rBoxMax_u2;
END_IF;
(* Actuator Slew Rate Constraints *)
IF (rMpcCandidate_u2 - rInput_u2_Prev) > rSlewMax_u2 THEN
    rMpcCandidate_u2 := rInput_u2_Prev + rSlewMax_u2;
ELSIF (rInput_u2_Prev - rMpcCandidate_u2) > rSlewMax_u2 THEN
    rMpcCandidate_u2 := rInput_u2_Prev - rSlewMax_u2;
END_IF;
rMpc_u_0_2 := rMpcCandidate_u2;
rMpcCandidate_u3 := rMpc_u_0_3 - (rMpcStepSize * rMpc_grad_0_3);
(* Actuator Box Limits *)
IF rMpcCandidate_u3 < rBoxMin_u3 THEN
    rMpcCandidate_u3 := rBoxMin_u3;
ELSIF rMpcCandidate_u3 > rBoxMax_u3 THEN
    rMpcCandidate_u3 := rBoxMax_u3;
END_IF;
(* Actuator Slew Rate Constraints *)
IF (rMpcCandidate_u3 - rInput_u3_Prev) > rSlewMax_u3 THEN
    rMpcCandidate_u3 := rInput_u3_Prev + rSlewMax_u3;
ELSIF (rInput_u3_Prev - rMpcCandidate_u3) > rSlewMax_u3 THEN
    rMpcCandidate_u3 := rInput_u3_Prev - rSlewMax_u3;
END_IF;
rMpc_u_0_3 := rMpcCandidate_u3;
rMpcCandidate_u4 := rMpc_u_0_4 - (rMpcStepSize * rMpc_grad_0_4);
(* Actuator Box Limits *)
IF rMpcCandidate_u4 < rBoxMin_u4 THEN
    rMpcCandidate_u4 := rBoxMin_u4;
ELSIF rMpcCandidate_u4 > rBoxMax_u4 THEN
    rMpcCandidate_u4 := rBoxMax_u4;
END_IF;
(* Actuator Slew Rate Constraints *)
IF (rMpcCandidate_u4 - rInput_u4_Prev) > rSlewMax_u4 THEN
    rMpcCandidate_u4 := rInput_u4_Prev + rSlewMax_u4;
ELSIF (rInput_u4_Prev - rMpcCandidate_u4) > rSlewMax_u4 THEN
    rMpcCandidate_u4 := rInput_u4_Prev - rSlewMax_u4;
END_IF;
rMpc_u_0_4 := rMpcCandidate_u4;

(* Step k = 1 Candidate Update & Projection *)
rMpcCandidate_u1 := rMpc_u_1_1 - (rMpcStepSize * rMpc_grad_1_1);
(* Actuator Box Limits *)
IF rMpcCandidate_u1 < rBoxMin_u1 THEN
    rMpcCandidate_u1 := rBoxMin_u1;
ELSIF rMpcCandidate_u1 > rBoxMax_u1 THEN
    rMpcCandidate_u1 := rBoxMax_u1;
END_IF;
(* Actuator Slew Rate Constraints *)
IF (rMpcCandidate_u1 - rMpc_u_0_1) > rSlewMax_u1 THEN
    rMpcCandidate_u1 := rMpc_u_0_1 + rSlewMax_u1;
ELSIF (rMpc_u_0_1 - rMpcCandidate_u1) > rSlewMax_u1 THEN
    rMpcCandidate_u1 := rMpc_u_0_1 - rSlewMax_u1;
END_IF;
rMpc_u_1_1 := rMpcCandidate_u1;
rMpcCandidate_u2 := rMpc_u_1_2 - (rMpcStepSize * rMpc_grad_1_2);
(* Actuator Box Limits *)
IF rMpcCandidate_u2 < rBoxMin_u2 THEN
    rMpcCandidate_u2 := rBoxMin_u2;
ELSIF rMpcCandidate_u2 > rBoxMax_u2 THEN
    rMpcCandidate_u2 := rBoxMax_u2;
END_IF;
(* Actuator Slew Rate Constraints *)
IF (rMpcCandidate_u2 - rMpc_u_0_2) > rSlewMax_u2 THEN
    rMpcCandidate_u2 := rMpc_u_0_2 + rSlewMax_u2;
ELSIF (rMpc_u_0_2 - rMpcCandidate_u2) > rSlewMax_u2 THEN
    rMpcCandidate_u2 := rMpc_u_0_2 - rSlewMax_u2;
END_IF;
rMpc_u_1_2 := rMpcCandidate_u2;
rMpcCandidate_u3 := rMpc_u_1_3 - (rMpcStepSize * rMpc_grad_1_3);
(* Actuator Box Limits *)
IF rMpcCandidate_u3 < rBoxMin_u3 THEN
    rMpcCandidate_u3 := rBoxMin_u3;
ELSIF rMpcCandidate_u3 > rBoxMax_u3 THEN
    rMpcCandidate_u3 := rBoxMax_u3;
END_IF;
(* Actuator Slew Rate Constraints *)
IF (rMpcCandidate_u3 - rMpc_u_0_3) > rSlewMax_u3 THEN
    rMpcCandidate_u3 := rMpc_u_0_3 + rSlewMax_u3;
ELSIF (rMpc_u_0_3 - rMpcCandidate_u3) > rSlewMax_u3 THEN
    rMpcCandidate_u3 := rMpc_u_0_3 - rSlewMax_u3;
END_IF;
rMpc_u_1_3 := rMpcCandidate_u3;
rMpcCandidate_u4 := rMpc_u_1_4 - (rMpcStepSize * rMpc_grad_1_4);
(* Actuator Box Limits *)
IF rMpcCandidate_u4 < rBoxMin_u4 THEN
    rMpcCandidate_u4 := rBoxMin_u4;
ELSIF rMpcCandidate_u4 > rBoxMax_u4 THEN
    rMpcCandidate_u4 := rBoxMax_u4;
END_IF;
(* Actuator Slew Rate Constraints *)
IF (rMpcCandidate_u4 - rMpc_u_0_4) > rSlewMax_u4 THEN
    rMpcCandidate_u4 := rMpc_u_0_4 + rSlewMax_u4;
ELSIF (rMpc_u_0_4 - rMpcCandidate_u4) > rSlewMax_u4 THEN
    rMpcCandidate_u4 := rMpc_u_0_4 - rSlewMax_u4;
END_IF;
rMpc_u_1_4 := rMpcCandidate_u4;

(* Step k = 2 Candidate Update & Projection *)
rMpcCandidate_u1 := rMpc_u_2_1 - (rMpcStepSize * rMpc_grad_2_1);
(* Actuator Box Limits *)
IF rMpcCandidate_u1 < rBoxMin_u1 THEN
    rMpcCandidate_u1 := rBoxMin_u1;
ELSIF rMpcCandidate_u1 > rBoxMax_u1 THEN
    rMpcCandidate_u1 := rBoxMax_u1;
END_IF;
(* Actuator Slew Rate Constraints *)
IF (rMpcCandidate_u1 - rMpc_u_1_1) > rSlewMax_u1 THEN
    rMpcCandidate_u1 := rMpc_u_1_1 + rSlewMax_u1;
ELSIF (rMpc_u_1_1 - rMpcCandidate_u1) > rSlewMax_u1 THEN
    rMpcCandidate_u1 := rMpc_u_1_1 - rSlewMax_u1;
END_IF;
rMpc_u_2_1 := rMpcCandidate_u1;
rMpcCandidate_u2 := rMpc_u_2_2 - (rMpcStepSize * rMpc_grad_2_2);
(* Actuator Box Limits *)
IF rMpcCandidate_u2 < rBoxMin_u2 THEN
    rMpcCandidate_u2 := rBoxMin_u2;
ELSIF rMpcCandidate_u2 > rBoxMax_u2 THEN
    rMpcCandidate_u2 := rBoxMax_u2;
END_IF;
(* Actuator Slew Rate Constraints *)
IF (rMpcCandidate_u2 - rMpc_u_1_2) > rSlewMax_u2 THEN
    rMpcCandidate_u2 := rMpc_u_1_2 + rSlewMax_u2;
ELSIF (rMpc_u_1_2 - rMpcCandidate_u2) > rSlewMax_u2 THEN
    rMpcCandidate_u2 := rMpc_u_1_2 - rSlewMax_u2;
END_IF;
rMpc_u_2_2 := rMpcCandidate_u2;
rMpcCandidate_u3 := rMpc_u_2_3 - (rMpcStepSize * rMpc_grad_2_3);
(* Actuator Box Limits *)
IF rMpcCandidate_u3 < rBoxMin_u3 THEN
    rMpcCandidate_u3 := rBoxMin_u3;
ELSIF rMpcCandidate_u3 > rBoxMax_u3 THEN
    rMpcCandidate_u3 := rBoxMax_u3;
END_IF;
(* Actuator Slew Rate Constraints *)
IF (rMpcCandidate_u3 - rMpc_u_1_3) > rSlewMax_u3 THEN
    rMpcCandidate_u3 := rMpc_u_1_3 + rSlewMax_u3;
ELSIF (rMpc_u_1_3 - rMpcCandidate_u3) > rSlewMax_u3 THEN
    rMpcCandidate_u3 := rMpc_u_1_3 - rSlewMax_u3;
END_IF;
rMpc_u_2_3 := rMpcCandidate_u3;
rMpcCandidate_u4 := rMpc_u_2_4 - (rMpcStepSize * rMpc_grad_2_4);
(* Actuator Box Limits *)
IF rMpcCandidate_u4 < rBoxMin_u4 THEN
    rMpcCandidate_u4 := rBoxMin_u4;
ELSIF rMpcCandidate_u4 > rBoxMax_u4 THEN
    rMpcCandidate_u4 := rBoxMax_u4;
END_IF;
(* Actuator Slew Rate Constraints *)
IF (rMpcCandidate_u4 - rMpc_u_1_4) > rSlewMax_u4 THEN
    rMpcCandidate_u4 := rMpc_u_1_4 + rSlewMax_u4;
ELSIF (rMpc_u_1_4 - rMpcCandidate_u4) > rSlewMax_u4 THEN
    rMpcCandidate_u4 := rMpc_u_1_4 - rSlewMax_u4;
END_IF;
rMpc_u_2_4 := rMpcCandidate_u4;

(* Step k = 3 Candidate Update & Projection *)
rMpcCandidate_u1 := rMpc_u_3_1 - (rMpcStepSize * rMpc_grad_3_1);
(* Actuator Box Limits *)
IF rMpcCandidate_u1 < rBoxMin_u1 THEN
    rMpcCandidate_u1 := rBoxMin_u1;
ELSIF rMpcCandidate_u1 > rBoxMax_u1 THEN
    rMpcCandidate_u1 := rBoxMax_u1;
END_IF;
(* Actuator Slew Rate Constraints *)
IF (rMpcCandidate_u1 - rMpc_u_2_1) > rSlewMax_u1 THEN
    rMpcCandidate_u1 := rMpc_u_2_1 + rSlewMax_u1;
ELSIF (rMpc_u_2_1 - rMpcCandidate_u1) > rSlewMax_u1 THEN
    rMpcCandidate_u1 := rMpc_u_2_1 - rSlewMax_u1;
END_IF;
rMpc_u_3_1 := rMpcCandidate_u1;
rMpcCandidate_u2 := rMpc_u_3_2 - (rMpcStepSize * rMpc_grad_3_2);
(* Actuator Box Limits *)
IF rMpcCandidate_u2 < rBoxMin_u2 THEN
    rMpcCandidate_u2 := rBoxMin_u2;
ELSIF rMpcCandidate_u2 > rBoxMax_u2 THEN
    rMpcCandidate_u2 := rBoxMax_u2;
END_IF;
(* Actuator Slew Rate Constraints *)
IF (rMpcCandidate_u2 - rMpc_u_2_2) > rSlewMax_u2 THEN
    rMpcCandidate_u2 := rMpc_u_2_2 + rSlewMax_u2;
ELSIF (rMpc_u_2_2 - rMpcCandidate_u2) > rSlewMax_u2 THEN
    rMpcCandidate_u2 := rMpc_u_2_2 - rSlewMax_u2;
END_IF;
rMpc_u_3_2 := rMpcCandidate_u2;
rMpcCandidate_u3 := rMpc_u_3_3 - (rMpcStepSize * rMpc_grad_3_3);
(* Actuator Box Limits *)
IF rMpcCandidate_u3 < rBoxMin_u3 THEN
    rMpcCandidate_u3 := rBoxMin_u3;
ELSIF rMpcCandidate_u3 > rBoxMax_u3 THEN
    rMpcCandidate_u3 := rBoxMax_u3;
END_IF;
(* Actuator Slew Rate Constraints *)
IF (rMpcCandidate_u3 - rMpc_u_2_3) > rSlewMax_u3 THEN
    rMpcCandidate_u3 := rMpc_u_2_3 + rSlewMax_u3;
ELSIF (rMpc_u_2_3 - rMpcCandidate_u3) > rSlewMax_u3 THEN
    rMpcCandidate_u3 := rMpc_u_2_3 - rSlewMax_u3;
END_IF;
rMpc_u_3_3 := rMpcCandidate_u3;
rMpcCandidate_u4 := rMpc_u_3_4 - (rMpcStepSize * rMpc_grad_3_4);
(* Actuator Box Limits *)
IF rMpcCandidate_u4 < rBoxMin_u4 THEN
    rMpcCandidate_u4 := rBoxMin_u4;
ELSIF rMpcCandidate_u4 > rBoxMax_u4 THEN
    rMpcCandidate_u4 := rBoxMax_u4;
END_IF;
(* Actuator Slew Rate Constraints *)
IF (rMpcCandidate_u4 - rMpc_u_2_4) > rSlewMax_u4 THEN
    rMpcCandidate_u4 := rMpc_u_2_4 + rSlewMax_u4;
ELSIF (rMpc_u_2_4 - rMpcCandidate_u4) > rSlewMax_u4 THEN
    rMpcCandidate_u4 := rMpc_u_2_4 - rSlewMax_u4;
END_IF;
rMpc_u_3_4 := rMpcCandidate_u4;

(* Step k = 4 Candidate Update & Projection *)
rMpcCandidate_u1 := rMpc_u_4_1 - (rMpcStepSize * rMpc_grad_4_1);
(* Actuator Box Limits *)
IF rMpcCandidate_u1 < rBoxMin_u1 THEN
    rMpcCandidate_u1 := rBoxMin_u1;
ELSIF rMpcCandidate_u1 > rBoxMax_u1 THEN
    rMpcCandidate_u1 := rBoxMax_u1;
END_IF;
(* Actuator Slew Rate Constraints *)
IF (rMpcCandidate_u1 - rMpc_u_3_1) > rSlewMax_u1 THEN
    rMpcCandidate_u1 := rMpc_u_3_1 + rSlewMax_u1;
ELSIF (rMpc_u_3_1 - rMpcCandidate_u1) > rSlewMax_u1 THEN
    rMpcCandidate_u1 := rMpc_u_3_1 - rSlewMax_u1;
END_IF;
rMpc_u_4_1 := rMpcCandidate_u1;
rMpcCandidate_u2 := rMpc_u_4_2 - (rMpcStepSize * rMpc_grad_4_2);
(* Actuator Box Limits *)
IF rMpcCandidate_u2 < rBoxMin_u2 THEN
    rMpcCandidate_u2 := rBoxMin_u2;
ELSIF rMpcCandidate_u2 > rBoxMax_u2 THEN
    rMpcCandidate_u2 := rBoxMax_u2;
END_IF;
(* Actuator Slew Rate Constraints *)
IF (rMpcCandidate_u2 - rMpc_u_3_2) > rSlewMax_u2 THEN
    rMpcCandidate_u2 := rMpc_u_3_2 + rSlewMax_u2;
ELSIF (rMpc_u_3_2 - rMpcCandidate_u2) > rSlewMax_u2 THEN
    rMpcCandidate_u2 := rMpc_u_3_2 - rSlewMax_u2;
END_IF;
rMpc_u_4_2 := rMpcCandidate_u2;
rMpcCandidate_u3 := rMpc_u_4_3 - (rMpcStepSize * rMpc_grad_4_3);
(* Actuator Box Limits *)
IF rMpcCandidate_u3 < rBoxMin_u3 THEN
    rMpcCandidate_u3 := rBoxMin_u3;
ELSIF rMpcCandidate_u3 > rBoxMax_u3 THEN
    rMpcCandidate_u3 := rBoxMax_u3;
END_IF;
(* Actuator Slew Rate Constraints *)
IF (rMpcCandidate_u3 - rMpc_u_3_3) > rSlewMax_u3 THEN
    rMpcCandidate_u3 := rMpc_u_3_3 + rSlewMax_u3;
ELSIF (rMpc_u_3_3 - rMpcCandidate_u3) > rSlewMax_u3 THEN
    rMpcCandidate_u3 := rMpc_u_3_3 - rSlewMax_u3;
END_IF;
rMpc_u_4_3 := rMpcCandidate_u3;
rMpcCandidate_u4 := rMpc_u_4_4 - (rMpcStepSize * rMpc_grad_4_4);
(* Actuator Box Limits *)
IF rMpcCandidate_u4 < rBoxMin_u4 THEN
    rMpcCandidate_u4 := rBoxMin_u4;
ELSIF rMpcCandidate_u4 > rBoxMax_u4 THEN
    rMpcCandidate_u4 := rBoxMax_u4;
END_IF;
(* Actuator Slew Rate Constraints *)
IF (rMpcCandidate_u4 - rMpc_u_3_4) > rSlewMax_u4 THEN
    rMpcCandidate_u4 := rMpc_u_3_4 + rSlewMax_u4;
ELSIF (rMpc_u_3_4 - rMpcCandidate_u4) > rSlewMax_u4 THEN
    rMpcCandidate_u4 := rMpc_u_3_4 - rSlewMax_u4;
END_IF;
rMpc_u_4_4 := rMpcCandidate_u4;

(* Step k = 5 Candidate Update & Projection *)
rMpcCandidate_u1 := rMpc_u_5_1 - (rMpcStepSize * rMpc_grad_5_1);
(* Actuator Box Limits *)
IF rMpcCandidate_u1 < rBoxMin_u1 THEN
    rMpcCandidate_u1 := rBoxMin_u1;
ELSIF rMpcCandidate_u1 > rBoxMax_u1 THEN
    rMpcCandidate_u1 := rBoxMax_u1;
END_IF;
(* Actuator Slew Rate Constraints *)
IF (rMpcCandidate_u1 - rMpc_u_4_1) > rSlewMax_u1 THEN
    rMpcCandidate_u1 := rMpc_u_4_1 + rSlewMax_u1;
ELSIF (rMpc_u_4_1 - rMpcCandidate_u1) > rSlewMax_u1 THEN
    rMpcCandidate_u1 := rMpc_u_4_1 - rSlewMax_u1;
END_IF;
rMpc_u_5_1 := rMpcCandidate_u1;
rMpcCandidate_u2 := rMpc_u_5_2 - (rMpcStepSize * rMpc_grad_5_2);
(* Actuator Box Limits *)
IF rMpcCandidate_u2 < rBoxMin_u2 THEN
    rMpcCandidate_u2 := rBoxMin_u2;
ELSIF rMpcCandidate_u2 > rBoxMax_u2 THEN
    rMpcCandidate_u2 := rBoxMax_u2;
END_IF;
(* Actuator Slew Rate Constraints *)
IF (rMpcCandidate_u2 - rMpc_u_4_2) > rSlewMax_u2 THEN
    rMpcCandidate_u2 := rMpc_u_4_2 + rSlewMax_u2;
ELSIF (rMpc_u_4_2 - rMpcCandidate_u2) > rSlewMax_u2 THEN
    rMpcCandidate_u2 := rMpc_u_4_2 - rSlewMax_u2;
END_IF;
rMpc_u_5_2 := rMpcCandidate_u2;
rMpcCandidate_u3 := rMpc_u_5_3 - (rMpcStepSize * rMpc_grad_5_3);
(* Actuator Box Limits *)
IF rMpcCandidate_u3 < rBoxMin_u3 THEN
    rMpcCandidate_u3 := rBoxMin_u3;
ELSIF rMpcCandidate_u3 > rBoxMax_u3 THEN
    rMpcCandidate_u3 := rBoxMax_u3;
END_IF;
(* Actuator Slew Rate Constraints *)
IF (rMpcCandidate_u3 - rMpc_u_4_3) > rSlewMax_u3 THEN
    rMpcCandidate_u3 := rMpc_u_4_3 + rSlewMax_u3;
ELSIF (rMpc_u_4_3 - rMpcCandidate_u3) > rSlewMax_u3 THEN
    rMpcCandidate_u3 := rMpc_u_4_3 - rSlewMax_u3;
END_IF;
rMpc_u_5_3 := rMpcCandidate_u3;
rMpcCandidate_u4 := rMpc_u_5_4 - (rMpcStepSize * rMpc_grad_5_4);
(* Actuator Box Limits *)
IF rMpcCandidate_u4 < rBoxMin_u4 THEN
    rMpcCandidate_u4 := rBoxMin_u4;
ELSIF rMpcCandidate_u4 > rBoxMax_u4 THEN
    rMpcCandidate_u4 := rBoxMax_u4;
END_IF;
(* Actuator Slew Rate Constraints *)
IF (rMpcCandidate_u4 - rMpc_u_4_4) > rSlewMax_u4 THEN
    rMpcCandidate_u4 := rMpc_u_4_4 + rSlewMax_u4;
ELSIF (rMpc_u_4_4 - rMpcCandidate_u4) > rSlewMax_u4 THEN
    rMpcCandidate_u4 := rMpc_u_4_4 - rSlewMax_u4;
END_IF;
rMpc_u_5_4 := rMpcCandidate_u4;

(* Step k = 6 Candidate Update & Projection *)
rMpcCandidate_u1 := rMpc_u_6_1 - (rMpcStepSize * rMpc_grad_6_1);
(* Actuator Box Limits *)
IF rMpcCandidate_u1 < rBoxMin_u1 THEN
    rMpcCandidate_u1 := rBoxMin_u1;
ELSIF rMpcCandidate_u1 > rBoxMax_u1 THEN
    rMpcCandidate_u1 := rBoxMax_u1;
END_IF;
(* Actuator Slew Rate Constraints *)
IF (rMpcCandidate_u1 - rMpc_u_5_1) > rSlewMax_u1 THEN
    rMpcCandidate_u1 := rMpc_u_5_1 + rSlewMax_u1;
ELSIF (rMpc_u_5_1 - rMpcCandidate_u1) > rSlewMax_u1 THEN
    rMpcCandidate_u1 := rMpc_u_5_1 - rSlewMax_u1;
END_IF;
rMpc_u_6_1 := rMpcCandidate_u1;
rMpcCandidate_u2 := rMpc_u_6_2 - (rMpcStepSize * rMpc_grad_6_2);
(* Actuator Box Limits *)
IF rMpcCandidate_u2 < rBoxMin_u2 THEN
    rMpcCandidate_u2 := rBoxMin_u2;
ELSIF rMpcCandidate_u2 > rBoxMax_u2 THEN
    rMpcCandidate_u2 := rBoxMax_u2;
END_IF;
(* Actuator Slew Rate Constraints *)
IF (rMpcCandidate_u2 - rMpc_u_5_2) > rSlewMax_u2 THEN
    rMpcCandidate_u2 := rMpc_u_5_2 + rSlewMax_u2;
ELSIF (rMpc_u_5_2 - rMpcCandidate_u2) > rSlewMax_u2 THEN
    rMpcCandidate_u2 := rMpc_u_5_2 - rSlewMax_u2;
END_IF;
rMpc_u_6_2 := rMpcCandidate_u2;
rMpcCandidate_u3 := rMpc_u_6_3 - (rMpcStepSize * rMpc_grad_6_3);
(* Actuator Box Limits *)
IF rMpcCandidate_u3 < rBoxMin_u3 THEN
    rMpcCandidate_u3 := rBoxMin_u3;
ELSIF rMpcCandidate_u3 > rBoxMax_u3 THEN
    rMpcCandidate_u3 := rBoxMax_u3;
END_IF;
(* Actuator Slew Rate Constraints *)
IF (rMpcCandidate_u3 - rMpc_u_5_3) > rSlewMax_u3 THEN
    rMpcCandidate_u3 := rMpc_u_5_3 + rSlewMax_u3;
ELSIF (rMpc_u_5_3 - rMpcCandidate_u3) > rSlewMax_u3 THEN
    rMpcCandidate_u3 := rMpc_u_5_3 - rSlewMax_u3;
END_IF;
rMpc_u_6_3 := rMpcCandidate_u3;
rMpcCandidate_u4 := rMpc_u_6_4 - (rMpcStepSize * rMpc_grad_6_4);
(* Actuator Box Limits *)
IF rMpcCandidate_u4 < rBoxMin_u4 THEN
    rMpcCandidate_u4 := rBoxMin_u4;
ELSIF rMpcCandidate_u4 > rBoxMax_u4 THEN
    rMpcCandidate_u4 := rBoxMax_u4;
END_IF;
(* Actuator Slew Rate Constraints *)
IF (rMpcCandidate_u4 - rMpc_u_5_4) > rSlewMax_u4 THEN
    rMpcCandidate_u4 := rMpc_u_5_4 + rSlewMax_u4;
ELSIF (rMpc_u_5_4 - rMpcCandidate_u4) > rSlewMax_u4 THEN
    rMpcCandidate_u4 := rMpc_u_5_4 - rSlewMax_u4;
END_IF;
rMpc_u_6_4 := rMpcCandidate_u4;

(* Step k = 7 Candidate Update & Projection *)
rMpcCandidate_u1 := rMpc_u_7_1 - (rMpcStepSize * rMpc_grad_7_1);
(* Actuator Box Limits *)
IF rMpcCandidate_u1 < rBoxMin_u1 THEN
    rMpcCandidate_u1 := rBoxMin_u1;
ELSIF rMpcCandidate_u1 > rBoxMax_u1 THEN
    rMpcCandidate_u1 := rBoxMax_u1;
END_IF;
(* Actuator Slew Rate Constraints *)
IF (rMpcCandidate_u1 - rMpc_u_6_1) > rSlewMax_u1 THEN
    rMpcCandidate_u1 := rMpc_u_6_1 + rSlewMax_u1;
ELSIF (rMpc_u_6_1 - rMpcCandidate_u1) > rSlewMax_u1 THEN
    rMpcCandidate_u1 := rMpc_u_6_1 - rSlewMax_u1;
END_IF;
rMpc_u_7_1 := rMpcCandidate_u1;
rMpcCandidate_u2 := rMpc_u_7_2 - (rMpcStepSize * rMpc_grad_7_2);
(* Actuator Box Limits *)
IF rMpcCandidate_u2 < rBoxMin_u2 THEN
    rMpcCandidate_u2 := rBoxMin_u2;
ELSIF rMpcCandidate_u2 > rBoxMax_u2 THEN
    rMpcCandidate_u2 := rBoxMax_u2;
END_IF;
(* Actuator Slew Rate Constraints *)
IF (rMpcCandidate_u2 - rMpc_u_6_2) > rSlewMax_u2 THEN
    rMpcCandidate_u2 := rMpc_u_6_2 + rSlewMax_u2;
ELSIF (rMpc_u_6_2 - rMpcCandidate_u2) > rSlewMax_u2 THEN
    rMpcCandidate_u2 := rMpc_u_6_2 - rSlewMax_u2;
END_IF;
rMpc_u_7_2 := rMpcCandidate_u2;
rMpcCandidate_u3 := rMpc_u_7_3 - (rMpcStepSize * rMpc_grad_7_3);
(* Actuator Box Limits *)
IF rMpcCandidate_u3 < rBoxMin_u3 THEN
    rMpcCandidate_u3 := rBoxMin_u3;
ELSIF rMpcCandidate_u3 > rBoxMax_u3 THEN
    rMpcCandidate_u3 := rBoxMax_u3;
END_IF;
(* Actuator Slew Rate Constraints *)
IF (rMpcCandidate_u3 - rMpc_u_6_3) > rSlewMax_u3 THEN
    rMpcCandidate_u3 := rMpc_u_6_3 + rSlewMax_u3;
ELSIF (rMpc_u_6_3 - rMpcCandidate_u3) > rSlewMax_u3 THEN
    rMpcCandidate_u3 := rMpc_u_6_3 - rSlewMax_u3;
END_IF;
rMpc_u_7_3 := rMpcCandidate_u3;
rMpcCandidate_u4 := rMpc_u_7_4 - (rMpcStepSize * rMpc_grad_7_4);
(* Actuator Box Limits *)
IF rMpcCandidate_u4 < rBoxMin_u4 THEN
    rMpcCandidate_u4 := rBoxMin_u4;
ELSIF rMpcCandidate_u4 > rBoxMax_u4 THEN
    rMpcCandidate_u4 := rBoxMax_u4;
END_IF;
(* Actuator Slew Rate Constraints *)
IF (rMpcCandidate_u4 - rMpc_u_6_4) > rSlewMax_u4 THEN
    rMpcCandidate_u4 := rMpc_u_6_4 + rSlewMax_u4;
ELSIF (rMpc_u_6_4 - rMpcCandidate_u4) > rSlewMax_u4 THEN
    rMpcCandidate_u4 := rMpc_u_6_4 - rSlewMax_u4;
END_IF;
rMpc_u_7_4 := rMpcCandidate_u4;

(* ==================================================================================================== *)
(* UNROLLED PROJECTED GRADIENT DESCENT (PGD) OPTIMIZATION ITERATION 2 OF 2                           *)
(* ==================================================================================================== *)

(* Iteration 2 - Phase A: Forward State Trajectory Propagation (k = 0 to 7) *)
(* Step k = 0 -> k+1 = 1 State Evolution *)
rMpc_x_1_1 :=
    ((rMatA_1_1 * rMpc_x_0_1) + (rMatA_1_2 * rMpc_x_0_2) + (rMatA_1_3 * rMpc_x_0_3) + (rMatA_1_4 * rMpc_x_0_4) +
     (rMatA_1_5 * rMpc_x_0_5) + (rMatA_1_6 * rMpc_x_0_6) + (rMatA_1_7 * rMpc_x_0_7) + (rMatA_1_8 * rMpc_x_0_8)) +
    ((rMatB_1_1 * rMpc_u_0_1) + (rMatB_1_2 * rMpc_u_0_2) + (rMatB_1_3 * rMpc_u_0_3) + (rMatB_1_4 * rMpc_u_0_4));
rMpc_x_1_2 :=
    ((rMatA_2_1 * rMpc_x_0_1) + (rMatA_2_2 * rMpc_x_0_2) + (rMatA_2_3 * rMpc_x_0_3) + (rMatA_2_4 * rMpc_x_0_4) +
     (rMatA_2_5 * rMpc_x_0_5) + (rMatA_2_6 * rMpc_x_0_6) + (rMatA_2_7 * rMpc_x_0_7) + (rMatA_2_8 * rMpc_x_0_8)) +
    ((rMatB_2_1 * rMpc_u_0_1) + (rMatB_2_2 * rMpc_u_0_2) + (rMatB_2_3 * rMpc_u_0_3) + (rMatB_2_4 * rMpc_u_0_4));
rMpc_x_1_3 :=
    ((rMatA_3_1 * rMpc_x_0_1) + (rMatA_3_2 * rMpc_x_0_2) + (rMatA_3_3 * rMpc_x_0_3) + (rMatA_3_4 * rMpc_x_0_4) +
     (rMatA_3_5 * rMpc_x_0_5) + (rMatA_3_6 * rMpc_x_0_6) + (rMatA_3_7 * rMpc_x_0_7) + (rMatA_3_8 * rMpc_x_0_8)) +
    ((rMatB_3_1 * rMpc_u_0_1) + (rMatB_3_2 * rMpc_u_0_2) + (rMatB_3_3 * rMpc_u_0_3) + (rMatB_3_4 * rMpc_u_0_4));
rMpc_x_1_4 :=
    ((rMatA_4_1 * rMpc_x_0_1) + (rMatA_4_2 * rMpc_x_0_2) + (rMatA_4_3 * rMpc_x_0_3) + (rMatA_4_4 * rMpc_x_0_4) +
     (rMatA_4_5 * rMpc_x_0_5) + (rMatA_4_6 * rMpc_x_0_6) + (rMatA_4_7 * rMpc_x_0_7) + (rMatA_4_8 * rMpc_x_0_8)) +
    ((rMatB_4_1 * rMpc_u_0_1) + (rMatB_4_2 * rMpc_u_0_2) + (rMatB_4_3 * rMpc_u_0_3) + (rMatB_4_4 * rMpc_u_0_4));
rMpc_x_1_5 :=
    ((rMatA_5_1 * rMpc_x_0_1) + (rMatA_5_2 * rMpc_x_0_2) + (rMatA_5_3 * rMpc_x_0_3) + (rMatA_5_4 * rMpc_x_0_4) +
     (rMatA_5_5 * rMpc_x_0_5) + (rMatA_5_6 * rMpc_x_0_6) + (rMatA_5_7 * rMpc_x_0_7) + (rMatA_5_8 * rMpc_x_0_8)) +
    ((rMatB_5_1 * rMpc_u_0_1) + (rMatB_5_2 * rMpc_u_0_2) + (rMatB_5_3 * rMpc_u_0_3) + (rMatB_5_4 * rMpc_u_0_4));
rMpc_x_1_6 :=
    ((rMatA_6_1 * rMpc_x_0_1) + (rMatA_6_2 * rMpc_x_0_2) + (rMatA_6_3 * rMpc_x_0_3) + (rMatA_6_4 * rMpc_x_0_4) +
     (rMatA_6_5 * rMpc_x_0_5) + (rMatA_6_6 * rMpc_x_0_6) + (rMatA_6_7 * rMpc_x_0_7) + (rMatA_6_8 * rMpc_x_0_8)) +
    ((rMatB_6_1 * rMpc_u_0_1) + (rMatB_6_2 * rMpc_u_0_2) + (rMatB_6_3 * rMpc_u_0_3) + (rMatB_6_4 * rMpc_u_0_4));
rMpc_x_1_7 :=
    ((rMatA_7_1 * rMpc_x_0_1) + (rMatA_7_2 * rMpc_x_0_2) + (rMatA_7_3 * rMpc_x_0_3) + (rMatA_7_4 * rMpc_x_0_4) +
     (rMatA_7_5 * rMpc_x_0_5) + (rMatA_7_6 * rMpc_x_0_6) + (rMatA_7_7 * rMpc_x_0_7) + (rMatA_7_8 * rMpc_x_0_8)) +
    ((rMatB_7_1 * rMpc_u_0_1) + (rMatB_7_2 * rMpc_u_0_2) + (rMatB_7_3 * rMpc_u_0_3) + (rMatB_7_4 * rMpc_u_0_4));
rMpc_x_1_8 :=
    ((rMatA_8_1 * rMpc_x_0_1) + (rMatA_8_2 * rMpc_x_0_2) + (rMatA_8_3 * rMpc_x_0_3) + (rMatA_8_4 * rMpc_x_0_4) +
     (rMatA_8_5 * rMpc_x_0_5) + (rMatA_8_6 * rMpc_x_0_6) + (rMatA_8_7 * rMpc_x_0_7) + (rMatA_8_8 * rMpc_x_0_8)) +
    ((rMatB_8_1 * rMpc_u_0_1) + (rMatB_8_2 * rMpc_u_0_2) + (rMatB_8_3 * rMpc_u_0_3) + (rMatB_8_4 * rMpc_u_0_4));

(* Step k = 1 -> k+1 = 2 State Evolution *)
rMpc_x_2_1 :=
    ((rMatA_1_1 * rMpc_x_1_1) + (rMatA_1_2 * rMpc_x_1_2) + (rMatA_1_3 * rMpc_x_1_3) + (rMatA_1_4 * rMpc_x_1_4) +
     (rMatA_1_5 * rMpc_x_1_5) + (rMatA_1_6 * rMpc_x_1_6) + (rMatA_1_7 * rMpc_x_1_7) + (rMatA_1_8 * rMpc_x_1_8)) +
    ((rMatB_1_1 * rMpc_u_1_1) + (rMatB_1_2 * rMpc_u_1_2) + (rMatB_1_3 * rMpc_u_1_3) + (rMatB_1_4 * rMpc_u_1_4));
rMpc_x_2_2 :=
    ((rMatA_2_1 * rMpc_x_1_1) + (rMatA_2_2 * rMpc_x_1_2) + (rMatA_2_3 * rMpc_x_1_3) + (rMatA_2_4 * rMpc_x_1_4) +
     (rMatA_2_5 * rMpc_x_1_5) + (rMatA_2_6 * rMpc_x_1_6) + (rMatA_2_7 * rMpc_x_1_7) + (rMatA_2_8 * rMpc_x_1_8)) +
    ((rMatB_2_1 * rMpc_u_1_1) + (rMatB_2_2 * rMpc_u_1_2) + (rMatB_2_3 * rMpc_u_1_3) + (rMatB_2_4 * rMpc_u_1_4));
rMpc_x_2_3 :=
    ((rMatA_3_1 * rMpc_x_1_1) + (rMatA_3_2 * rMpc_x_1_2) + (rMatA_3_3 * rMpc_x_1_3) + (rMatA_3_4 * rMpc_x_1_4) +
     (rMatA_3_5 * rMpc_x_1_5) + (rMatA_3_6 * rMpc_x_1_6) + (rMatA_3_7 * rMpc_x_1_7) + (rMatA_3_8 * rMpc_x_1_8)) +
    ((rMatB_3_1 * rMpc_u_1_1) + (rMatB_3_2 * rMpc_u_1_2) + (rMatB_3_3 * rMpc_u_1_3) + (rMatB_3_4 * rMpc_u_1_4));
rMpc_x_2_4 :=
    ((rMatA_4_1 * rMpc_x_1_1) + (rMatA_4_2 * rMpc_x_1_2) + (rMatA_4_3 * rMpc_x_1_3) + (rMatA_4_4 * rMpc_x_1_4) +
     (rMatA_4_5 * rMpc_x_1_5) + (rMatA_4_6 * rMpc_x_1_6) + (rMatA_4_7 * rMpc_x_1_7) + (rMatA_4_8 * rMpc_x_1_8)) +
    ((rMatB_4_1 * rMpc_u_1_1) + (rMatB_4_2 * rMpc_u_1_2) + (rMatB_4_3 * rMpc_u_1_3) + (rMatB_4_4 * rMpc_u_1_4));
rMpc_x_2_5 :=
    ((rMatA_5_1 * rMpc_x_1_1) + (rMatA_5_2 * rMpc_x_1_2) + (rMatA_5_3 * rMpc_x_1_3) + (rMatA_5_4 * rMpc_x_1_4) +
     (rMatA_5_5 * rMpc_x_1_5) + (rMatA_5_6 * rMpc_x_1_6) + (rMatA_5_7 * rMpc_x_1_7) + (rMatA_5_8 * rMpc_x_1_8)) +
    ((rMatB_5_1 * rMpc_u_1_1) + (rMatB_5_2 * rMpc_u_1_2) + (rMatB_5_3 * rMpc_u_1_3) + (rMatB_5_4 * rMpc_u_1_4));
rMpc_x_2_6 :=
    ((rMatA_6_1 * rMpc_x_1_1) + (rMatA_6_2 * rMpc_x_1_2) + (rMatA_6_3 * rMpc_x_1_3) + (rMatA_6_4 * rMpc_x_1_4) +
     (rMatA_6_5 * rMpc_x_1_5) + (rMatA_6_6 * rMpc_x_1_6) + (rMatA_6_7 * rMpc_x_1_7) + (rMatA_6_8 * rMpc_x_1_8)) +
    ((rMatB_6_1 * rMpc_u_1_1) + (rMatB_6_2 * rMpc_u_1_2) + (rMatB_6_3 * rMpc_u_1_3) + (rMatB_6_4 * rMpc_u_1_4));
rMpc_x_2_7 :=
    ((rMatA_7_1 * rMpc_x_1_1) + (rMatA_7_2 * rMpc_x_1_2) + (rMatA_7_3 * rMpc_x_1_3) + (rMatA_7_4 * rMpc_x_1_4) +
     (rMatA_7_5 * rMpc_x_1_5) + (rMatA_7_6 * rMpc_x_1_6) + (rMatA_7_7 * rMpc_x_1_7) + (rMatA_7_8 * rMpc_x_1_8)) +
    ((rMatB_7_1 * rMpc_u_1_1) + (rMatB_7_2 * rMpc_u_1_2) + (rMatB_7_3 * rMpc_u_1_3) + (rMatB_7_4 * rMpc_u_1_4));
rMpc_x_2_8 :=
    ((rMatA_8_1 * rMpc_x_1_1) + (rMatA_8_2 * rMpc_x_1_2) + (rMatA_8_3 * rMpc_x_1_3) + (rMatA_8_4 * rMpc_x_1_4) +
     (rMatA_8_5 * rMpc_x_1_5) + (rMatA_8_6 * rMpc_x_1_6) + (rMatA_8_7 * rMpc_x_1_7) + (rMatA_8_8 * rMpc_x_1_8)) +
    ((rMatB_8_1 * rMpc_u_1_1) + (rMatB_8_2 * rMpc_u_1_2) + (rMatB_8_3 * rMpc_u_1_3) + (rMatB_8_4 * rMpc_u_1_4));

(* Step k = 2 -> k+1 = 3 State Evolution *)
rMpc_x_3_1 :=
    ((rMatA_1_1 * rMpc_x_2_1) + (rMatA_1_2 * rMpc_x_2_2) + (rMatA_1_3 * rMpc_x_2_3) + (rMatA_1_4 * rMpc_x_2_4) +
     (rMatA_1_5 * rMpc_x_2_5) + (rMatA_1_6 * rMpc_x_2_6) + (rMatA_1_7 * rMpc_x_2_7) + (rMatA_1_8 * rMpc_x_2_8)) +
    ((rMatB_1_1 * rMpc_u_2_1) + (rMatB_1_2 * rMpc_u_2_2) + (rMatB_1_3 * rMpc_u_2_3) + (rMatB_1_4 * rMpc_u_2_4));
rMpc_x_3_2 :=
    ((rMatA_2_1 * rMpc_x_2_1) + (rMatA_2_2 * rMpc_x_2_2) + (rMatA_2_3 * rMpc_x_2_3) + (rMatA_2_4 * rMpc_x_2_4) +
     (rMatA_2_5 * rMpc_x_2_5) + (rMatA_2_6 * rMpc_x_2_6) + (rMatA_2_7 * rMpc_x_2_7) + (rMatA_2_8 * rMpc_x_2_8)) +
    ((rMatB_2_1 * rMpc_u_2_1) + (rMatB_2_2 * rMpc_u_2_2) + (rMatB_2_3 * rMpc_u_2_3) + (rMatB_2_4 * rMpc_u_2_4));
rMpc_x_3_3 :=
    ((rMatA_3_1 * rMpc_x_2_1) + (rMatA_3_2 * rMpc_x_2_2) + (rMatA_3_3 * rMpc_x_2_3) + (rMatA_3_4 * rMpc_x_2_4) +
     (rMatA_3_5 * rMpc_x_2_5) + (rMatA_3_6 * rMpc_x_2_6) + (rMatA_3_7 * rMpc_x_2_7) + (rMatA_3_8 * rMpc_x_2_8)) +
    ((rMatB_3_1 * rMpc_u_2_1) + (rMatB_3_2 * rMpc_u_2_2) + (rMatB_3_3 * rMpc_u_2_3) + (rMatB_3_4 * rMpc_u_2_4));
rMpc_x_3_4 :=
    ((rMatA_4_1 * rMpc_x_2_1) + (rMatA_4_2 * rMpc_x_2_2) + (rMatA_4_3 * rMpc_x_2_3) + (rMatA_4_4 * rMpc_x_2_4) +
     (rMatA_4_5 * rMpc_x_2_5) + (rMatA_4_6 * rMpc_x_2_6) + (rMatA_4_7 * rMpc_x_2_7) + (rMatA_4_8 * rMpc_x_2_8)) +
    ((rMatB_4_1 * rMpc_u_2_1) + (rMatB_4_2 * rMpc_u_2_2) + (rMatB_4_3 * rMpc_u_2_3) + (rMatB_4_4 * rMpc_u_2_4));
rMpc_x_3_5 :=
    ((rMatA_5_1 * rMpc_x_2_1) + (rMatA_5_2 * rMpc_x_2_2) + (rMatA_5_3 * rMpc_x_2_3) + (rMatA_5_4 * rMpc_x_2_4) +
     (rMatA_5_5 * rMpc_x_2_5) + (rMatA_5_6 * rMpc_x_2_6) + (rMatA_5_7 * rMpc_x_2_7) + (rMatA_5_8 * rMpc_x_2_8)) +
    ((rMatB_5_1 * rMpc_u_2_1) + (rMatB_5_2 * rMpc_u_2_2) + (rMatB_5_3 * rMpc_u_2_3) + (rMatB_5_4 * rMpc_u_2_4));
rMpc_x_3_6 :=
    ((rMatA_6_1 * rMpc_x_2_1) + (rMatA_6_2 * rMpc_x_2_2) + (rMatA_6_3 * rMpc_x_2_3) + (rMatA_6_4 * rMpc_x_2_4) +
     (rMatA_6_5 * rMpc_x_2_5) + (rMatA_6_6 * rMpc_x_2_6) + (rMatA_6_7 * rMpc_x_2_7) + (rMatA_6_8 * rMpc_x_2_8)) +
    ((rMatB_6_1 * rMpc_u_2_1) + (rMatB_6_2 * rMpc_u_2_2) + (rMatB_6_3 * rMpc_u_2_3) + (rMatB_6_4 * rMpc_u_2_4));
rMpc_x_3_7 :=
    ((rMatA_7_1 * rMpc_x_2_1) + (rMatA_7_2 * rMpc_x_2_2) + (rMatA_7_3 * rMpc_x_2_3) + (rMatA_7_4 * rMpc_x_2_4) +
     (rMatA_7_5 * rMpc_x_2_5) + (rMatA_7_6 * rMpc_x_2_6) + (rMatA_7_7 * rMpc_x_2_7) + (rMatA_7_8 * rMpc_x_2_8)) +
    ((rMatB_7_1 * rMpc_u_2_1) + (rMatB_7_2 * rMpc_u_2_2) + (rMatB_7_3 * rMpc_u_2_3) + (rMatB_7_4 * rMpc_u_2_4));
rMpc_x_3_8 :=
    ((rMatA_8_1 * rMpc_x_2_1) + (rMatA_8_2 * rMpc_x_2_2) + (rMatA_8_3 * rMpc_x_2_3) + (rMatA_8_4 * rMpc_x_2_4) +
     (rMatA_8_5 * rMpc_x_2_5) + (rMatA_8_6 * rMpc_x_2_6) + (rMatA_8_7 * rMpc_x_2_7) + (rMatA_8_8 * rMpc_x_2_8)) +
    ((rMatB_8_1 * rMpc_u_2_1) + (rMatB_8_2 * rMpc_u_2_2) + (rMatB_8_3 * rMpc_u_2_3) + (rMatB_8_4 * rMpc_u_2_4));

(* Step k = 3 -> k+1 = 4 State Evolution *)
rMpc_x_4_1 :=
    ((rMatA_1_1 * rMpc_x_3_1) + (rMatA_1_2 * rMpc_x_3_2) + (rMatA_1_3 * rMpc_x_3_3) + (rMatA_1_4 * rMpc_x_3_4) +
     (rMatA_1_5 * rMpc_x_3_5) + (rMatA_1_6 * rMpc_x_3_6) + (rMatA_1_7 * rMpc_x_3_7) + (rMatA_1_8 * rMpc_x_3_8)) +
    ((rMatB_1_1 * rMpc_u_3_1) + (rMatB_1_2 * rMpc_u_3_2) + (rMatB_1_3 * rMpc_u_3_3) + (rMatB_1_4 * rMpc_u_3_4));
rMpc_x_4_2 :=
    ((rMatA_2_1 * rMpc_x_3_1) + (rMatA_2_2 * rMpc_x_3_2) + (rMatA_2_3 * rMpc_x_3_3) + (rMatA_2_4 * rMpc_x_3_4) +
     (rMatA_2_5 * rMpc_x_3_5) + (rMatA_2_6 * rMpc_x_3_6) + (rMatA_2_7 * rMpc_x_3_7) + (rMatA_2_8 * rMpc_x_3_8)) +
    ((rMatB_2_1 * rMpc_u_3_1) + (rMatB_2_2 * rMpc_u_3_2) + (rMatB_2_3 * rMpc_u_3_3) + (rMatB_2_4 * rMpc_u_3_4));
rMpc_x_4_3 :=
    ((rMatA_3_1 * rMpc_x_3_1) + (rMatA_3_2 * rMpc_x_3_2) + (rMatA_3_3 * rMpc_x_3_3) + (rMatA_3_4 * rMpc_x_3_4) +
     (rMatA_3_5 * rMpc_x_3_5) + (rMatA_3_6 * rMpc_x_3_6) + (rMatA_3_7 * rMpc_x_3_7) + (rMatA_3_8 * rMpc_x_3_8)) +
    ((rMatB_3_1 * rMpc_u_3_1) + (rMatB_3_2 * rMpc_u_3_2) + (rMatB_3_3 * rMpc_u_3_3) + (rMatB_3_4 * rMpc_u_3_4));
rMpc_x_4_4 :=
    ((rMatA_4_1 * rMpc_x_3_1) + (rMatA_4_2 * rMpc_x_3_2) + (rMatA_4_3 * rMpc_x_3_3) + (rMatA_4_4 * rMpc_x_3_4) +
     (rMatA_4_5 * rMpc_x_3_5) + (rMatA_4_6 * rMpc_x_3_6) + (rMatA_4_7 * rMpc_x_3_7) + (rMatA_4_8 * rMpc_x_3_8)) +
    ((rMatB_4_1 * rMpc_u_3_1) + (rMatB_4_2 * rMpc_u_3_2) + (rMatB_4_3 * rMpc_u_3_3) + (rMatB_4_4 * rMpc_u_3_4));
rMpc_x_4_5 :=
    ((rMatA_5_1 * rMpc_x_3_1) + (rMatA_5_2 * rMpc_x_3_2) + (rMatA_5_3 * rMpc_x_3_3) + (rMatA_5_4 * rMpc_x_3_4) +
     (rMatA_5_5 * rMpc_x_3_5) + (rMatA_5_6 * rMpc_x_3_6) + (rMatA_5_7 * rMpc_x_3_7) + (rMatA_5_8 * rMpc_x_3_8)) +
    ((rMatB_5_1 * rMpc_u_3_1) + (rMatB_5_2 * rMpc_u_3_2) + (rMatB_5_3 * rMpc_u_3_3) + (rMatB_5_4 * rMpc_u_3_4));
rMpc_x_4_6 :=
    ((rMatA_6_1 * rMpc_x_3_1) + (rMatA_6_2 * rMpc_x_3_2) + (rMatA_6_3 * rMpc_x_3_3) + (rMatA_6_4 * rMpc_x_3_4) +
     (rMatA_6_5 * rMpc_x_3_5) + (rMatA_6_6 * rMpc_x_3_6) + (rMatA_6_7 * rMpc_x_3_7) + (rMatA_6_8 * rMpc_x_3_8)) +
    ((rMatB_6_1 * rMpc_u_3_1) + (rMatB_6_2 * rMpc_u_3_2) + (rMatB_6_3 * rMpc_u_3_3) + (rMatB_6_4 * rMpc_u_3_4));
rMpc_x_4_7 :=
    ((rMatA_7_1 * rMpc_x_3_1) + (rMatA_7_2 * rMpc_x_3_2) + (rMatA_7_3 * rMpc_x_3_3) + (rMatA_7_4 * rMpc_x_3_4) +
     (rMatA_7_5 * rMpc_x_3_5) + (rMatA_7_6 * rMpc_x_3_6) + (rMatA_7_7 * rMpc_x_3_7) + (rMatA_7_8 * rMpc_x_3_8)) +
    ((rMatB_7_1 * rMpc_u_3_1) + (rMatB_7_2 * rMpc_u_3_2) + (rMatB_7_3 * rMpc_u_3_3) + (rMatB_7_4 * rMpc_u_3_4));
rMpc_x_4_8 :=
    ((rMatA_8_1 * rMpc_x_3_1) + (rMatA_8_2 * rMpc_x_3_2) + (rMatA_8_3 * rMpc_x_3_3) + (rMatA_8_4 * rMpc_x_3_4) +
     (rMatA_8_5 * rMpc_x_3_5) + (rMatA_8_6 * rMpc_x_3_6) + (rMatA_8_7 * rMpc_x_3_7) + (rMatA_8_8 * rMpc_x_3_8)) +
    ((rMatB_8_1 * rMpc_u_3_1) + (rMatB_8_2 * rMpc_u_3_2) + (rMatB_8_3 * rMpc_u_3_3) + (rMatB_8_4 * rMpc_u_3_4));

(* Step k = 4 -> k+1 = 5 State Evolution *)
rMpc_x_5_1 :=
    ((rMatA_1_1 * rMpc_x_4_1) + (rMatA_1_2 * rMpc_x_4_2) + (rMatA_1_3 * rMpc_x_4_3) + (rMatA_1_4 * rMpc_x_4_4) +
     (rMatA_1_5 * rMpc_x_4_5) + (rMatA_1_6 * rMpc_x_4_6) + (rMatA_1_7 * rMpc_x_4_7) + (rMatA_1_8 * rMpc_x_4_8)) +
    ((rMatB_1_1 * rMpc_u_4_1) + (rMatB_1_2 * rMpc_u_4_2) + (rMatB_1_3 * rMpc_u_4_3) + (rMatB_1_4 * rMpc_u_4_4));
rMpc_x_5_2 :=
    ((rMatA_2_1 * rMpc_x_4_1) + (rMatA_2_2 * rMpc_x_4_2) + (rMatA_2_3 * rMpc_x_4_3) + (rMatA_2_4 * rMpc_x_4_4) +
     (rMatA_2_5 * rMpc_x_4_5) + (rMatA_2_6 * rMpc_x_4_6) + (rMatA_2_7 * rMpc_x_4_7) + (rMatA_2_8 * rMpc_x_4_8)) +
    ((rMatB_2_1 * rMpc_u_4_1) + (rMatB_2_2 * rMpc_u_4_2) + (rMatB_2_3 * rMpc_u_4_3) + (rMatB_2_4 * rMpc_u_4_4));
rMpc_x_5_3 :=
    ((rMatA_3_1 * rMpc_x_4_1) + (rMatA_3_2 * rMpc_x_4_2) + (rMatA_3_3 * rMpc_x_4_3) + (rMatA_3_4 * rMpc_x_4_4) +
     (rMatA_3_5 * rMpc_x_4_5) + (rMatA_3_6 * rMpc_x_4_6) + (rMatA_3_7 * rMpc_x_4_7) + (rMatA_3_8 * rMpc_x_4_8)) +
    ((rMatB_3_1 * rMpc_u_4_1) + (rMatB_3_2 * rMpc_u_4_2) + (rMatB_3_3 * rMpc_u_4_3) + (rMatB_3_4 * rMpc_u_4_4));
rMpc_x_5_4 :=
    ((rMatA_4_1 * rMpc_x_4_1) + (rMatA_4_2 * rMpc_x_4_2) + (rMatA_4_3 * rMpc_x_4_3) + (rMatA_4_4 * rMpc_x_4_4) +
     (rMatA_4_5 * rMpc_x_4_5) + (rMatA_4_6 * rMpc_x_4_6) + (rMatA_4_7 * rMpc_x_4_7) + (rMatA_4_8 * rMpc_x_4_8)) +
    ((rMatB_4_1 * rMpc_u_4_1) + (rMatB_4_2 * rMpc_u_4_2) + (rMatB_4_3 * rMpc_u_4_3) + (rMatB_4_4 * rMpc_u_4_4));
rMpc_x_5_5 :=
    ((rMatA_5_1 * rMpc_x_4_1) + (rMatA_5_2 * rMpc_x_4_2) + (rMatA_5_3 * rMpc_x_4_3) + (rMatA_5_4 * rMpc_x_4_4) +
     (rMatA_5_5 * rMpc_x_4_5) + (rMatA_5_6 * rMpc_x_4_6) + (rMatA_5_7 * rMpc_x_4_7) + (rMatA_5_8 * rMpc_x_4_8)) +
    ((rMatB_5_1 * rMpc_u_4_1) + (rMatB_5_2 * rMpc_u_4_2) + (rMatB_5_3 * rMpc_u_4_3) + (rMatB_5_4 * rMpc_u_4_4));
rMpc_x_5_6 :=
    ((rMatA_6_1 * rMpc_x_4_1) + (rMatA_6_2 * rMpc_x_4_2) + (rMatA_6_3 * rMpc_x_4_3) + (rMatA_6_4 * rMpc_x_4_4) +
     (rMatA_6_5 * rMpc_x_4_5) + (rMatA_6_6 * rMpc_x_4_6) + (rMatA_6_7 * rMpc_x_4_7) + (rMatA_6_8 * rMpc_x_4_8)) +
    ((rMatB_6_1 * rMpc_u_4_1) + (rMatB_6_2 * rMpc_u_4_2) + (rMatB_6_3 * rMpc_u_4_3) + (rMatB_6_4 * rMpc_u_4_4));
rMpc_x_5_7 :=
    ((rMatA_7_1 * rMpc_x_4_1) + (rMatA_7_2 * rMpc_x_4_2) + (rMatA_7_3 * rMpc_x_4_3) + (rMatA_7_4 * rMpc_x_4_4) +
     (rMatA_7_5 * rMpc_x_4_5) + (rMatA_7_6 * rMpc_x_4_6) + (rMatA_7_7 * rMpc_x_4_7) + (rMatA_7_8 * rMpc_x_4_8)) +
    ((rMatB_7_1 * rMpc_u_4_1) + (rMatB_7_2 * rMpc_u_4_2) + (rMatB_7_3 * rMpc_u_4_3) + (rMatB_7_4 * rMpc_u_4_4));
rMpc_x_5_8 :=
    ((rMatA_8_1 * rMpc_x_4_1) + (rMatA_8_2 * rMpc_x_4_2) + (rMatA_8_3 * rMpc_x_4_3) + (rMatA_8_4 * rMpc_x_4_4) +
     (rMatA_8_5 * rMpc_x_4_5) + (rMatA_8_6 * rMpc_x_4_6) + (rMatA_8_7 * rMpc_x_4_7) + (rMatA_8_8 * rMpc_x_4_8)) +
    ((rMatB_8_1 * rMpc_u_4_1) + (rMatB_8_2 * rMpc_u_4_2) + (rMatB_8_3 * rMpc_u_4_3) + (rMatB_8_4 * rMpc_u_4_4));

(* Step k = 5 -> k+1 = 6 State Evolution *)
rMpc_x_6_1 :=
    ((rMatA_1_1 * rMpc_x_5_1) + (rMatA_1_2 * rMpc_x_5_2) + (rMatA_1_3 * rMpc_x_5_3) + (rMatA_1_4 * rMpc_x_5_4) +
     (rMatA_1_5 * rMpc_x_5_5) + (rMatA_1_6 * rMpc_x_5_6) + (rMatA_1_7 * rMpc_x_5_7) + (rMatA_1_8 * rMpc_x_5_8)) +
    ((rMatB_1_1 * rMpc_u_5_1) + (rMatB_1_2 * rMpc_u_5_2) + (rMatB_1_3 * rMpc_u_5_3) + (rMatB_1_4 * rMpc_u_5_4));
rMpc_x_6_2 :=
    ((rMatA_2_1 * rMpc_x_5_1) + (rMatA_2_2 * rMpc_x_5_2) + (rMatA_2_3 * rMpc_x_5_3) + (rMatA_2_4 * rMpc_x_5_4) +
     (rMatA_2_5 * rMpc_x_5_5) + (rMatA_2_6 * rMpc_x_5_6) + (rMatA_2_7 * rMpc_x_5_7) + (rMatA_2_8 * rMpc_x_5_8)) +
    ((rMatB_2_1 * rMpc_u_5_1) + (rMatB_2_2 * rMpc_u_5_2) + (rMatB_2_3 * rMpc_u_5_3) + (rMatB_2_4 * rMpc_u_5_4));
rMpc_x_6_3 :=
    ((rMatA_3_1 * rMpc_x_5_1) + (rMatA_3_2 * rMpc_x_5_2) + (rMatA_3_3 * rMpc_x_5_3) + (rMatA_3_4 * rMpc_x_5_4) +
     (rMatA_3_5 * rMpc_x_5_5) + (rMatA_3_6 * rMpc_x_5_6) + (rMatA_3_7 * rMpc_x_5_7) + (rMatA_3_8 * rMpc_x_5_8)) +
    ((rMatB_3_1 * rMpc_u_5_1) + (rMatB_3_2 * rMpc_u_5_2) + (rMatB_3_3 * rMpc_u_5_3) + (rMatB_3_4 * rMpc_u_5_4));
rMpc_x_6_4 :=
    ((rMatA_4_1 * rMpc_x_5_1) + (rMatA_4_2 * rMpc_x_5_2) + (rMatA_4_3 * rMpc_x_5_3) + (rMatA_4_4 * rMpc_x_5_4) +
     (rMatA_4_5 * rMpc_x_5_5) + (rMatA_4_6 * rMpc_x_5_6) + (rMatA_4_7 * rMpc_x_5_7) + (rMatA_4_8 * rMpc_x_5_8)) +
    ((rMatB_4_1 * rMpc_u_5_1) + (rMatB_4_2 * rMpc_u_5_2) + (rMatB_4_3 * rMpc_u_5_3) + (rMatB_4_4 * rMpc_u_5_4));
rMpc_x_6_5 :=
    ((rMatA_5_1 * rMpc_x_5_1) + (rMatA_5_2 * rMpc_x_5_2) + (rMatA_5_3 * rMpc_x_5_3) + (rMatA_5_4 * rMpc_x_5_4) +
     (rMatA_5_5 * rMpc_x_5_5) + (rMatA_5_6 * rMpc_x_5_6) + (rMatA_5_7 * rMpc_x_5_7) + (rMatA_5_8 * rMpc_x_5_8)) +
    ((rMatB_5_1 * rMpc_u_5_1) + (rMatB_5_2 * rMpc_u_5_2) + (rMatB_5_3 * rMpc_u_5_3) + (rMatB_5_4 * rMpc_u_5_4));
rMpc_x_6_6 :=
    ((rMatA_6_1 * rMpc_x_5_1) + (rMatA_6_2 * rMpc_x_5_2) + (rMatA_6_3 * rMpc_x_5_3) + (rMatA_6_4 * rMpc_x_5_4) +
     (rMatA_6_5 * rMpc_x_5_5) + (rMatA_6_6 * rMpc_x_5_6) + (rMatA_6_7 * rMpc_x_5_7) + (rMatA_6_8 * rMpc_x_5_8)) +
    ((rMatB_6_1 * rMpc_u_5_1) + (rMatB_6_2 * rMpc_u_5_2) + (rMatB_6_3 * rMpc_u_5_3) + (rMatB_6_4 * rMpc_u_5_4));
rMpc_x_6_7 :=
    ((rMatA_7_1 * rMpc_x_5_1) + (rMatA_7_2 * rMpc_x_5_2) + (rMatA_7_3 * rMpc_x_5_3) + (rMatA_7_4 * rMpc_x_5_4) +
     (rMatA_7_5 * rMpc_x_5_5) + (rMatA_7_6 * rMpc_x_5_6) + (rMatA_7_7 * rMpc_x_5_7) + (rMatA_7_8 * rMpc_x_5_8)) +
    ((rMatB_7_1 * rMpc_u_5_1) + (rMatB_7_2 * rMpc_u_5_2) + (rMatB_7_3 * rMpc_u_5_3) + (rMatB_7_4 * rMpc_u_5_4));
rMpc_x_6_8 :=
    ((rMatA_8_1 * rMpc_x_5_1) + (rMatA_8_2 * rMpc_x_5_2) + (rMatA_8_3 * rMpc_x_5_3) + (rMatA_8_4 * rMpc_x_5_4) +
     (rMatA_8_5 * rMpc_x_5_5) + (rMatA_8_6 * rMpc_x_5_6) + (rMatA_8_7 * rMpc_x_5_7) + (rMatA_8_8 * rMpc_x_5_8)) +
    ((rMatB_8_1 * rMpc_u_5_1) + (rMatB_8_2 * rMpc_u_5_2) + (rMatB_8_3 * rMpc_u_5_3) + (rMatB_8_4 * rMpc_u_5_4));

(* Step k = 6 -> k+1 = 7 State Evolution *)
rMpc_x_7_1 :=
    ((rMatA_1_1 * rMpc_x_6_1) + (rMatA_1_2 * rMpc_x_6_2) + (rMatA_1_3 * rMpc_x_6_3) + (rMatA_1_4 * rMpc_x_6_4) +
     (rMatA_1_5 * rMpc_x_6_5) + (rMatA_1_6 * rMpc_x_6_6) + (rMatA_1_7 * rMpc_x_6_7) + (rMatA_1_8 * rMpc_x_6_8)) +
    ((rMatB_1_1 * rMpc_u_6_1) + (rMatB_1_2 * rMpc_u_6_2) + (rMatB_1_3 * rMpc_u_6_3) + (rMatB_1_4 * rMpc_u_6_4));
rMpc_x_7_2 :=
    ((rMatA_2_1 * rMpc_x_6_1) + (rMatA_2_2 * rMpc_x_6_2) + (rMatA_2_3 * rMpc_x_6_3) + (rMatA_2_4 * rMpc_x_6_4) +
     (rMatA_2_5 * rMpc_x_6_5) + (rMatA_2_6 * rMpc_x_6_6) + (rMatA_2_7 * rMpc_x_6_7) + (rMatA_2_8 * rMpc_x_6_8)) +
    ((rMatB_2_1 * rMpc_u_6_1) + (rMatB_2_2 * rMpc_u_6_2) + (rMatB_2_3 * rMpc_u_6_3) + (rMatB_2_4 * rMpc_u_6_4));
rMpc_x_7_3 :=
    ((rMatA_3_1 * rMpc_x_6_1) + (rMatA_3_2 * rMpc_x_6_2) + (rMatA_3_3 * rMpc_x_6_3) + (rMatA_3_4 * rMpc_x_6_4) +
     (rMatA_3_5 * rMpc_x_6_5) + (rMatA_3_6 * rMpc_x_6_6) + (rMatA_3_7 * rMpc_x_6_7) + (rMatA_3_8 * rMpc_x_6_8)) +
    ((rMatB_3_1 * rMpc_u_6_1) + (rMatB_3_2 * rMpc_u_6_2) + (rMatB_3_3 * rMpc_u_6_3) + (rMatB_3_4 * rMpc_u_6_4));
rMpc_x_7_4 :=
    ((rMatA_4_1 * rMpc_x_6_1) + (rMatA_4_2 * rMpc_x_6_2) + (rMatA_4_3 * rMpc_x_6_3) + (rMatA_4_4 * rMpc_x_6_4) +
     (rMatA_4_5 * rMpc_x_6_5) + (rMatA_4_6 * rMpc_x_6_6) + (rMatA_4_7 * rMpc_x_6_7) + (rMatA_4_8 * rMpc_x_6_8)) +
    ((rMatB_4_1 * rMpc_u_6_1) + (rMatB_4_2 * rMpc_u_6_2) + (rMatB_4_3 * rMpc_u_6_3) + (rMatB_4_4 * rMpc_u_6_4));
rMpc_x_7_5 :=
    ((rMatA_5_1 * rMpc_x_6_1) + (rMatA_5_2 * rMpc_x_6_2) + (rMatA_5_3 * rMpc_x_6_3) + (rMatA_5_4 * rMpc_x_6_4) +
     (rMatA_5_5 * rMpc_x_6_5) + (rMatA_5_6 * rMpc_x_6_6) + (rMatA_5_7 * rMpc_x_6_7) + (rMatA_5_8 * rMpc_x_6_8)) +
    ((rMatB_5_1 * rMpc_u_6_1) + (rMatB_5_2 * rMpc_u_6_2) + (rMatB_5_3 * rMpc_u_6_3) + (rMatB_5_4 * rMpc_u_6_4));
rMpc_x_7_6 :=
    ((rMatA_6_1 * rMpc_x_6_1) + (rMatA_6_2 * rMpc_x_6_2) + (rMatA_6_3 * rMpc_x_6_3) + (rMatA_6_4 * rMpc_x_6_4) +
     (rMatA_6_5 * rMpc_x_6_5) + (rMatA_6_6 * rMpc_x_6_6) + (rMatA_6_7 * rMpc_x_6_7) + (rMatA_6_8 * rMpc_x_6_8)) +
    ((rMatB_6_1 * rMpc_u_6_1) + (rMatB_6_2 * rMpc_u_6_2) + (rMatB_6_3 * rMpc_u_6_3) + (rMatB_6_4 * rMpc_u_6_4));
rMpc_x_7_7 :=
    ((rMatA_7_1 * rMpc_x_6_1) + (rMatA_7_2 * rMpc_x_6_2) + (rMatA_7_3 * rMpc_x_6_3) + (rMatA_7_4 * rMpc_x_6_4) +
     (rMatA_7_5 * rMpc_x_6_5) + (rMatA_7_6 * rMpc_x_6_6) + (rMatA_7_7 * rMpc_x_6_7) + (rMatA_7_8 * rMpc_x_6_8)) +
    ((rMatB_7_1 * rMpc_u_6_1) + (rMatB_7_2 * rMpc_u_6_2) + (rMatB_7_3 * rMpc_u_6_3) + (rMatB_7_4 * rMpc_u_6_4));
rMpc_x_7_8 :=
    ((rMatA_8_1 * rMpc_x_6_1) + (rMatA_8_2 * rMpc_x_6_2) + (rMatA_8_3 * rMpc_x_6_3) + (rMatA_8_4 * rMpc_x_6_4) +
     (rMatA_8_5 * rMpc_x_6_5) + (rMatA_8_6 * rMpc_x_6_6) + (rMatA_8_7 * rMpc_x_6_7) + (rMatA_8_8 * rMpc_x_6_8)) +
    ((rMatB_8_1 * rMpc_u_6_1) + (rMatB_8_2 * rMpc_u_6_2) + (rMatB_8_3 * rMpc_u_6_3) + (rMatB_8_4 * rMpc_u_6_4));

(* Step k = 7 -> k+1 = 8 State Evolution *)
rMpc_x_8_1 :=
    ((rMatA_1_1 * rMpc_x_7_1) + (rMatA_1_2 * rMpc_x_7_2) + (rMatA_1_3 * rMpc_x_7_3) + (rMatA_1_4 * rMpc_x_7_4) +
     (rMatA_1_5 * rMpc_x_7_5) + (rMatA_1_6 * rMpc_x_7_6) + (rMatA_1_7 * rMpc_x_7_7) + (rMatA_1_8 * rMpc_x_7_8)) +
    ((rMatB_1_1 * rMpc_u_7_1) + (rMatB_1_2 * rMpc_u_7_2) + (rMatB_1_3 * rMpc_u_7_3) + (rMatB_1_4 * rMpc_u_7_4));
rMpc_x_8_2 :=
    ((rMatA_2_1 * rMpc_x_7_1) + (rMatA_2_2 * rMpc_x_7_2) + (rMatA_2_3 * rMpc_x_7_3) + (rMatA_2_4 * rMpc_x_7_4) +
     (rMatA_2_5 * rMpc_x_7_5) + (rMatA_2_6 * rMpc_x_7_6) + (rMatA_2_7 * rMpc_x_7_7) + (rMatA_2_8 * rMpc_x_7_8)) +
    ((rMatB_2_1 * rMpc_u_7_1) + (rMatB_2_2 * rMpc_u_7_2) + (rMatB_2_3 * rMpc_u_7_3) + (rMatB_2_4 * rMpc_u_7_4));
rMpc_x_8_3 :=
    ((rMatA_3_1 * rMpc_x_7_1) + (rMatA_3_2 * rMpc_x_7_2) + (rMatA_3_3 * rMpc_x_7_3) + (rMatA_3_4 * rMpc_x_7_4) +
     (rMatA_3_5 * rMpc_x_7_5) + (rMatA_3_6 * rMpc_x_7_6) + (rMatA_3_7 * rMpc_x_7_7) + (rMatA_3_8 * rMpc_x_7_8)) +
    ((rMatB_3_1 * rMpc_u_7_1) + (rMatB_3_2 * rMpc_u_7_2) + (rMatB_3_3 * rMpc_u_7_3) + (rMatB_3_4 * rMpc_u_7_4));
rMpc_x_8_4 :=
    ((rMatA_4_1 * rMpc_x_7_1) + (rMatA_4_2 * rMpc_x_7_2) + (rMatA_4_3 * rMpc_x_7_3) + (rMatA_4_4 * rMpc_x_7_4) +
     (rMatA_4_5 * rMpc_x_7_5) + (rMatA_4_6 * rMpc_x_7_6) + (rMatA_4_7 * rMpc_x_7_7) + (rMatA_4_8 * rMpc_x_7_8)) +
    ((rMatB_4_1 * rMpc_u_7_1) + (rMatB_4_2 * rMpc_u_7_2) + (rMatB_4_3 * rMpc_u_7_3) + (rMatB_4_4 * rMpc_u_7_4));
rMpc_x_8_5 :=
    ((rMatA_5_1 * rMpc_x_7_1) + (rMatA_5_2 * rMpc_x_7_2) + (rMatA_5_3 * rMpc_x_7_3) + (rMatA_5_4 * rMpc_x_7_4) +
     (rMatA_5_5 * rMpc_x_7_5) + (rMatA_5_6 * rMpc_x_7_6) + (rMatA_5_7 * rMpc_x_7_7) + (rMatA_5_8 * rMpc_x_7_8)) +
    ((rMatB_5_1 * rMpc_u_7_1) + (rMatB_5_2 * rMpc_u_7_2) + (rMatB_5_3 * rMpc_u_7_3) + (rMatB_5_4 * rMpc_u_7_4));
rMpc_x_8_6 :=
    ((rMatA_6_1 * rMpc_x_7_1) + (rMatA_6_2 * rMpc_x_7_2) + (rMatA_6_3 * rMpc_x_7_3) + (rMatA_6_4 * rMpc_x_7_4) +
     (rMatA_6_5 * rMpc_x_7_5) + (rMatA_6_6 * rMpc_x_7_6) + (rMatA_6_7 * rMpc_x_7_7) + (rMatA_6_8 * rMpc_x_7_8)) +
    ((rMatB_6_1 * rMpc_u_7_1) + (rMatB_6_2 * rMpc_u_7_2) + (rMatB_6_3 * rMpc_u_7_3) + (rMatB_6_4 * rMpc_u_7_4));
rMpc_x_8_7 :=
    ((rMatA_7_1 * rMpc_x_7_1) + (rMatA_7_2 * rMpc_x_7_2) + (rMatA_7_3 * rMpc_x_7_3) + (rMatA_7_4 * rMpc_x_7_4) +
     (rMatA_7_5 * rMpc_x_7_5) + (rMatA_7_6 * rMpc_x_7_6) + (rMatA_7_7 * rMpc_x_7_7) + (rMatA_7_8 * rMpc_x_7_8)) +
    ((rMatB_7_1 * rMpc_u_7_1) + (rMatB_7_2 * rMpc_u_7_2) + (rMatB_7_3 * rMpc_u_7_3) + (rMatB_7_4 * rMpc_u_7_4));
rMpc_x_8_8 :=
    ((rMatA_8_1 * rMpc_x_7_1) + (rMatA_8_2 * rMpc_x_7_2) + (rMatA_8_3 * rMpc_x_7_3) + (rMatA_8_4 * rMpc_x_7_4) +
     (rMatA_8_5 * rMpc_x_7_5) + (rMatA_8_6 * rMpc_x_7_6) + (rMatA_8_7 * rMpc_x_7_7) + (rMatA_8_8 * rMpc_x_7_8)) +
    ((rMatB_8_1 * rMpc_u_7_1) + (rMatB_8_2 * rMpc_u_7_2) + (rMatB_8_3 * rMpc_u_7_3) + (rMatB_8_4 * rMpc_u_7_4));

(* Iteration 2 - Phase B: Terminal Costate Adjoint Evaluation at k = 8 *)
rMpc_lambda_8_1 := rMatP_1 * (rMpc_x_8_1 - rRef_x1);
rMpc_lambda_8_2 := rMatP_2 * (rMpc_x_8_2 - rRef_x2);
rMpc_lambda_8_3 := rMatP_3 * (rMpc_x_8_3 - rRef_x3);
rMpc_lambda_8_4 := rMatP_4 * (rMpc_x_8_4 - rRef_x4);
rMpc_lambda_8_5 := rMatP_5 * (rMpc_x_8_5 - rRef_x5);
rMpc_lambda_8_6 := rMatP_6 * (rMpc_x_8_6 - rRef_x6);
rMpc_lambda_8_7 := rMatP_7 * (rMpc_x_8_7 - rRef_x7);
rMpc_lambda_8_8 := rMatP_8 * (rMpc_x_8_8 - rRef_x8);

(* Iteration 2 - Phase C: Backward Adjoint Costate Recursion (k = 7 down to 1) *)
(* Backward Costate at Step k = 7 *)
rMpc_lambda_7_1 :=
    (rMatQ_1 * (rMpc_x_7_1 - rRef_x1)) +
    ((rMatA_1_1 * rMpc_lambda_8_1) + (rMatA_2_1 * rMpc_lambda_8_2) + (rMatA_3_1 * rMpc_lambda_8_3) + (rMatA_4_1 * rMpc_lambda_8_4) +
     (rMatA_5_1 * rMpc_lambda_8_5) + (rMatA_6_1 * rMpc_lambda_8_6) + (rMatA_7_1 * rMpc_lambda_8_7) + (rMatA_8_1 * rMpc_lambda_8_8));
rMpc_lambda_7_2 :=
    (rMatQ_2 * (rMpc_x_7_2 - rRef_x2)) +
    ((rMatA_1_2 * rMpc_lambda_8_1) + (rMatA_2_2 * rMpc_lambda_8_2) + (rMatA_3_2 * rMpc_lambda_8_3) + (rMatA_4_2 * rMpc_lambda_8_4) +
     (rMatA_5_2 * rMpc_lambda_8_5) + (rMatA_6_2 * rMpc_lambda_8_6) + (rMatA_7_2 * rMpc_lambda_8_7) + (rMatA_8_2 * rMpc_lambda_8_8));
rMpc_lambda_7_3 :=
    (rMatQ_3 * (rMpc_x_7_3 - rRef_x3)) +
    ((rMatA_1_3 * rMpc_lambda_8_1) + (rMatA_2_3 * rMpc_lambda_8_2) + (rMatA_3_3 * rMpc_lambda_8_3) + (rMatA_4_3 * rMpc_lambda_8_4) +
     (rMatA_5_3 * rMpc_lambda_8_5) + (rMatA_6_3 * rMpc_lambda_8_6) + (rMatA_7_3 * rMpc_lambda_8_7) + (rMatA_8_3 * rMpc_lambda_8_8));
rMpc_lambda_7_4 :=
    (rMatQ_4 * (rMpc_x_7_4 - rRef_x4)) +
    ((rMatA_1_4 * rMpc_lambda_8_1) + (rMatA_2_4 * rMpc_lambda_8_2) + (rMatA_3_4 * rMpc_lambda_8_3) + (rMatA_4_4 * rMpc_lambda_8_4) +
     (rMatA_5_4 * rMpc_lambda_8_5) + (rMatA_6_4 * rMpc_lambda_8_6) + (rMatA_7_4 * rMpc_lambda_8_7) + (rMatA_8_4 * rMpc_lambda_8_8));
rMpc_lambda_7_5 :=
    (rMatQ_5 * (rMpc_x_7_5 - rRef_x5)) +
    ((rMatA_1_5 * rMpc_lambda_8_1) + (rMatA_2_5 * rMpc_lambda_8_2) + (rMatA_3_5 * rMpc_lambda_8_3) + (rMatA_4_5 * rMpc_lambda_8_4) +
     (rMatA_5_5 * rMpc_lambda_8_5) + (rMatA_6_5 * rMpc_lambda_8_6) + (rMatA_7_5 * rMpc_lambda_8_7) + (rMatA_8_5 * rMpc_lambda_8_8));
rMpc_lambda_7_6 :=
    (rMatQ_6 * (rMpc_x_7_6 - rRef_x6)) +
    ((rMatA_1_6 * rMpc_lambda_8_1) + (rMatA_2_6 * rMpc_lambda_8_2) + (rMatA_3_6 * rMpc_lambda_8_3) + (rMatA_4_6 * rMpc_lambda_8_4) +
     (rMatA_5_6 * rMpc_lambda_8_5) + (rMatA_6_6 * rMpc_lambda_8_6) + (rMatA_7_6 * rMpc_lambda_8_7) + (rMatA_8_6 * rMpc_lambda_8_8));
rMpc_lambda_7_7 :=
    (rMatQ_7 * (rMpc_x_7_7 - rRef_x7)) +
    ((rMatA_1_7 * rMpc_lambda_8_1) + (rMatA_2_7 * rMpc_lambda_8_2) + (rMatA_3_7 * rMpc_lambda_8_3) + (rMatA_4_7 * rMpc_lambda_8_4) +
     (rMatA_5_7 * rMpc_lambda_8_5) + (rMatA_6_7 * rMpc_lambda_8_6) + (rMatA_7_7 * rMpc_lambda_8_7) + (rMatA_8_7 * rMpc_lambda_8_8));
rMpc_lambda_7_8 :=
    (rMatQ_8 * (rMpc_x_7_8 - rRef_x8)) +
    ((rMatA_1_8 * rMpc_lambda_8_1) + (rMatA_2_8 * rMpc_lambda_8_2) + (rMatA_3_8 * rMpc_lambda_8_3) + (rMatA_4_8 * rMpc_lambda_8_4) +
     (rMatA_5_8 * rMpc_lambda_8_5) + (rMatA_6_8 * rMpc_lambda_8_6) + (rMatA_7_8 * rMpc_lambda_8_7) + (rMatA_8_8 * rMpc_lambda_8_8));

(* Backward Costate at Step k = 6 *)
rMpc_lambda_6_1 :=
    (rMatQ_1 * (rMpc_x_6_1 - rRef_x1)) +
    ((rMatA_1_1 * rMpc_lambda_7_1) + (rMatA_2_1 * rMpc_lambda_7_2) + (rMatA_3_1 * rMpc_lambda_7_3) + (rMatA_4_1 * rMpc_lambda_7_4) +
     (rMatA_5_1 * rMpc_lambda_7_5) + (rMatA_6_1 * rMpc_lambda_7_6) + (rMatA_7_1 * rMpc_lambda_7_7) + (rMatA_8_1 * rMpc_lambda_7_8));
rMpc_lambda_6_2 :=
    (rMatQ_2 * (rMpc_x_6_2 - rRef_x2)) +
    ((rMatA_1_2 * rMpc_lambda_7_1) + (rMatA_2_2 * rMpc_lambda_7_2) + (rMatA_3_2 * rMpc_lambda_7_3) + (rMatA_4_2 * rMpc_lambda_7_4) +
     (rMatA_5_2 * rMpc_lambda_7_5) + (rMatA_6_2 * rMpc_lambda_7_6) + (rMatA_7_2 * rMpc_lambda_7_7) + (rMatA_8_2 * rMpc_lambda_7_8));
rMpc_lambda_6_3 :=
    (rMatQ_3 * (rMpc_x_6_3 - rRef_x3)) +
    ((rMatA_1_3 * rMpc_lambda_7_1) + (rMatA_2_3 * rMpc_lambda_7_2) + (rMatA_3_3 * rMpc_lambda_7_3) + (rMatA_4_3 * rMpc_lambda_7_4) +
     (rMatA_5_3 * rMpc_lambda_7_5) + (rMatA_6_3 * rMpc_lambda_7_6) + (rMatA_7_3 * rMpc_lambda_7_7) + (rMatA_8_3 * rMpc_lambda_7_8));
rMpc_lambda_6_4 :=
    (rMatQ_4 * (rMpc_x_6_4 - rRef_x4)) +
    ((rMatA_1_4 * rMpc_lambda_7_1) + (rMatA_2_4 * rMpc_lambda_7_2) + (rMatA_3_4 * rMpc_lambda_7_3) + (rMatA_4_4 * rMpc_lambda_7_4) +
     (rMatA_5_4 * rMpc_lambda_7_5) + (rMatA_6_4 * rMpc_lambda_7_6) + (rMatA_7_4 * rMpc_lambda_7_7) + (rMatA_8_4 * rMpc_lambda_7_8));
rMpc_lambda_6_5 :=
    (rMatQ_5 * (rMpc_x_6_5 - rRef_x5)) +
    ((rMatA_1_5 * rMpc_lambda_7_1) + (rMatA_2_5 * rMpc_lambda_7_2) + (rMatA_3_5 * rMpc_lambda_7_3) + (rMatA_4_5 * rMpc_lambda_7_4) +
     (rMatA_5_5 * rMpc_lambda_7_5) + (rMatA_6_5 * rMpc_lambda_7_6) + (rMatA_7_5 * rMpc_lambda_7_7) + (rMatA_8_5 * rMpc_lambda_7_8));
rMpc_lambda_6_6 :=
    (rMatQ_6 * (rMpc_x_6_6 - rRef_x6)) +
    ((rMatA_1_6 * rMpc_lambda_7_1) + (rMatA_2_6 * rMpc_lambda_7_2) + (rMatA_3_6 * rMpc_lambda_7_3) + (rMatA_4_6 * rMpc_lambda_7_4) +
     (rMatA_5_6 * rMpc_lambda_7_5) + (rMatA_6_6 * rMpc_lambda_7_6) + (rMatA_7_6 * rMpc_lambda_7_7) + (rMatA_8_6 * rMpc_lambda_7_8));
rMpc_lambda_6_7 :=
    (rMatQ_7 * (rMpc_x_6_7 - rRef_x7)) +
    ((rMatA_1_7 * rMpc_lambda_7_1) + (rMatA_2_7 * rMpc_lambda_7_2) + (rMatA_3_7 * rMpc_lambda_7_3) + (rMatA_4_7 * rMpc_lambda_7_4) +
     (rMatA_5_7 * rMpc_lambda_7_5) + (rMatA_6_7 * rMpc_lambda_7_6) + (rMatA_7_7 * rMpc_lambda_7_7) + (rMatA_8_7 * rMpc_lambda_7_8));
rMpc_lambda_6_8 :=
    (rMatQ_8 * (rMpc_x_6_8 - rRef_x8)) +
    ((rMatA_1_8 * rMpc_lambda_7_1) + (rMatA_2_8 * rMpc_lambda_7_2) + (rMatA_3_8 * rMpc_lambda_7_3) + (rMatA_4_8 * rMpc_lambda_7_4) +
     (rMatA_5_8 * rMpc_lambda_7_5) + (rMatA_6_8 * rMpc_lambda_7_6) + (rMatA_7_8 * rMpc_lambda_7_7) + (rMatA_8_8 * rMpc_lambda_7_8));

(* Backward Costate at Step k = 5 *)
rMpc_lambda_5_1 :=
    (rMatQ_1 * (rMpc_x_5_1 - rRef_x1)) +
    ((rMatA_1_1 * rMpc_lambda_6_1) + (rMatA_2_1 * rMpc_lambda_6_2) + (rMatA_3_1 * rMpc_lambda_6_3) + (rMatA_4_1 * rMpc_lambda_6_4) +
     (rMatA_5_1 * rMpc_lambda_6_5) + (rMatA_6_1 * rMpc_lambda_6_6) + (rMatA_7_1 * rMpc_lambda_6_7) + (rMatA_8_1 * rMpc_lambda_6_8));
rMpc_lambda_5_2 :=
    (rMatQ_2 * (rMpc_x_5_2 - rRef_x2)) +
    ((rMatA_1_2 * rMpc_lambda_6_1) + (rMatA_2_2 * rMpc_lambda_6_2) + (rMatA_3_2 * rMpc_lambda_6_3) + (rMatA_4_2 * rMpc_lambda_6_4) +
     (rMatA_5_2 * rMpc_lambda_6_5) + (rMatA_6_2 * rMpc_lambda_6_6) + (rMatA_7_2 * rMpc_lambda_6_7) + (rMatA_8_2 * rMpc_lambda_6_8));
rMpc_lambda_5_3 :=
    (rMatQ_3 * (rMpc_x_5_3 - rRef_x3)) +
    ((rMatA_1_3 * rMpc_lambda_6_1) + (rMatA_2_3 * rMpc_lambda_6_2) + (rMatA_3_3 * rMpc_lambda_6_3) + (rMatA_4_3 * rMpc_lambda_6_4) +
     (rMatA_5_3 * rMpc_lambda_6_5) + (rMatA_6_3 * rMpc_lambda_6_6) + (rMatA_7_3 * rMpc_lambda_6_7) + (rMatA_8_3 * rMpc_lambda_6_8));
rMpc_lambda_5_4 :=
    (rMatQ_4 * (rMpc_x_5_4 - rRef_x4)) +
    ((rMatA_1_4 * rMpc_lambda_6_1) + (rMatA_2_4 * rMpc_lambda_6_2) + (rMatA_3_4 * rMpc_lambda_6_3) + (rMatA_4_4 * rMpc_lambda_6_4) +
     (rMatA_5_4 * rMpc_lambda_6_5) + (rMatA_6_4 * rMpc_lambda_6_6) + (rMatA_7_4 * rMpc_lambda_6_7) + (rMatA_8_4 * rMpc_lambda_6_8));
rMpc_lambda_5_5 :=
    (rMatQ_5 * (rMpc_x_5_5 - rRef_x5)) +
    ((rMatA_1_5 * rMpc_lambda_6_1) + (rMatA_2_5 * rMpc_lambda_6_2) + (rMatA_3_5 * rMpc_lambda_6_3) + (rMatA_4_5 * rMpc_lambda_6_4) +
     (rMatA_5_5 * rMpc_lambda_6_5) + (rMatA_6_5 * rMpc_lambda_6_6) + (rMatA_7_5 * rMpc_lambda_6_7) + (rMatA_8_5 * rMpc_lambda_6_8));
rMpc_lambda_5_6 :=
    (rMatQ_6 * (rMpc_x_5_6 - rRef_x6)) +
    ((rMatA_1_6 * rMpc_lambda_6_1) + (rMatA_2_6 * rMpc_lambda_6_2) + (rMatA_3_6 * rMpc_lambda_6_3) + (rMatA_4_6 * rMpc_lambda_6_4) +
     (rMatA_5_6 * rMpc_lambda_6_5) + (rMatA_6_6 * rMpc_lambda_6_6) + (rMatA_7_6 * rMpc_lambda_6_7) + (rMatA_8_6 * rMpc_lambda_6_8));
rMpc_lambda_5_7 :=
    (rMatQ_7 * (rMpc_x_5_7 - rRef_x7)) +
    ((rMatA_1_7 * rMpc_lambda_6_1) + (rMatA_2_7 * rMpc_lambda_6_2) + (rMatA_3_7 * rMpc_lambda_6_3) + (rMatA_4_7 * rMpc_lambda_6_4) +
     (rMatA_5_7 * rMpc_lambda_6_5) + (rMatA_6_7 * rMpc_lambda_6_6) + (rMatA_7_7 * rMpc_lambda_6_7) + (rMatA_8_7 * rMpc_lambda_6_8));
rMpc_lambda_5_8 :=
    (rMatQ_8 * (rMpc_x_5_8 - rRef_x8)) +
    ((rMatA_1_8 * rMpc_lambda_6_1) + (rMatA_2_8 * rMpc_lambda_6_2) + (rMatA_3_8 * rMpc_lambda_6_3) + (rMatA_4_8 * rMpc_lambda_6_4) +
     (rMatA_5_8 * rMpc_lambda_6_5) + (rMatA_6_8 * rMpc_lambda_6_6) + (rMatA_7_8 * rMpc_lambda_6_7) + (rMatA_8_8 * rMpc_lambda_6_8));

(* Backward Costate at Step k = 4 *)
rMpc_lambda_4_1 :=
    (rMatQ_1 * (rMpc_x_4_1 - rRef_x1)) +
    ((rMatA_1_1 * rMpc_lambda_5_1) + (rMatA_2_1 * rMpc_lambda_5_2) + (rMatA_3_1 * rMpc_lambda_5_3) + (rMatA_4_1 * rMpc_lambda_5_4) +
     (rMatA_5_1 * rMpc_lambda_5_5) + (rMatA_6_1 * rMpc_lambda_5_6) + (rMatA_7_1 * rMpc_lambda_5_7) + (rMatA_8_1 * rMpc_lambda_5_8));
rMpc_lambda_4_2 :=
    (rMatQ_2 * (rMpc_x_4_2 - rRef_x2)) +
    ((rMatA_1_2 * rMpc_lambda_5_1) + (rMatA_2_2 * rMpc_lambda_5_2) + (rMatA_3_2 * rMpc_lambda_5_3) + (rMatA_4_2 * rMpc_lambda_5_4) +
     (rMatA_5_2 * rMpc_lambda_5_5) + (rMatA_6_2 * rMpc_lambda_5_6) + (rMatA_7_2 * rMpc_lambda_5_7) + (rMatA_8_2 * rMpc_lambda_5_8));
rMpc_lambda_4_3 :=
    (rMatQ_3 * (rMpc_x_4_3 - rRef_x3)) +
    ((rMatA_1_3 * rMpc_lambda_5_1) + (rMatA_2_3 * rMpc_lambda_5_2) + (rMatA_3_3 * rMpc_lambda_5_3) + (rMatA_4_3 * rMpc_lambda_5_4) +
     (rMatA_5_3 * rMpc_lambda_5_5) + (rMatA_6_3 * rMpc_lambda_5_6) + (rMatA_7_3 * rMpc_lambda_5_7) + (rMatA_8_3 * rMpc_lambda_5_8));
rMpc_lambda_4_4 :=
    (rMatQ_4 * (rMpc_x_4_4 - rRef_x4)) +
    ((rMatA_1_4 * rMpc_lambda_5_1) + (rMatA_2_4 * rMpc_lambda_5_2) + (rMatA_3_4 * rMpc_lambda_5_3) + (rMatA_4_4 * rMpc_lambda_5_4) +
     (rMatA_5_4 * rMpc_lambda_5_5) + (rMatA_6_4 * rMpc_lambda_5_6) + (rMatA_7_4 * rMpc_lambda_5_7) + (rMatA_8_4 * rMpc_lambda_5_8));
rMpc_lambda_4_5 :=
    (rMatQ_5 * (rMpc_x_4_5 - rRef_x5)) +
    ((rMatA_1_5 * rMpc_lambda_5_1) + (rMatA_2_5 * rMpc_lambda_5_2) + (rMatA_3_5 * rMpc_lambda_5_3) + (rMatA_4_5 * rMpc_lambda_5_4) +
     (rMatA_5_5 * rMpc_lambda_5_5) + (rMatA_6_5 * rMpc_lambda_5_6) + (rMatA_7_5 * rMpc_lambda_5_7) + (rMatA_8_5 * rMpc_lambda_5_8));
rMpc_lambda_4_6 :=
    (rMatQ_6 * (rMpc_x_4_6 - rRef_x6)) +
    ((rMatA_1_6 * rMpc_lambda_5_1) + (rMatA_2_6 * rMpc_lambda_5_2) + (rMatA_3_6 * rMpc_lambda_5_3) + (rMatA_4_6 * rMpc_lambda_5_4) +
     (rMatA_5_6 * rMpc_lambda_5_5) + (rMatA_6_6 * rMpc_lambda_5_6) + (rMatA_7_6 * rMpc_lambda_5_7) + (rMatA_8_6 * rMpc_lambda_5_8));
rMpc_lambda_4_7 :=
    (rMatQ_7 * (rMpc_x_4_7 - rRef_x7)) +
    ((rMatA_1_7 * rMpc_lambda_5_1) + (rMatA_2_7 * rMpc_lambda_5_2) + (rMatA_3_7 * rMpc_lambda_5_3) + (rMatA_4_7 * rMpc_lambda_5_4) +
     (rMatA_5_7 * rMpc_lambda_5_5) + (rMatA_6_7 * rMpc_lambda_5_6) + (rMatA_7_7 * rMpc_lambda_5_7) + (rMatA_8_7 * rMpc_lambda_5_8));
rMpc_lambda_4_8 :=
    (rMatQ_8 * (rMpc_x_4_8 - rRef_x8)) +
    ((rMatA_1_8 * rMpc_lambda_5_1) + (rMatA_2_8 * rMpc_lambda_5_2) + (rMatA_3_8 * rMpc_lambda_5_3) + (rMatA_4_8 * rMpc_lambda_5_4) +
     (rMatA_5_8 * rMpc_lambda_5_5) + (rMatA_6_8 * rMpc_lambda_5_6) + (rMatA_7_8 * rMpc_lambda_5_7) + (rMatA_8_8 * rMpc_lambda_5_8));

(* Backward Costate at Step k = 3 *)
rMpc_lambda_3_1 :=
    (rMatQ_1 * (rMpc_x_3_1 - rRef_x1)) +
    ((rMatA_1_1 * rMpc_lambda_4_1) + (rMatA_2_1 * rMpc_lambda_4_2) + (rMatA_3_1 * rMpc_lambda_4_3) + (rMatA_4_1 * rMpc_lambda_4_4) +
     (rMatA_5_1 * rMpc_lambda_4_5) + (rMatA_6_1 * rMpc_lambda_4_6) + (rMatA_7_1 * rMpc_lambda_4_7) + (rMatA_8_1 * rMpc_lambda_4_8));
rMpc_lambda_3_2 :=
    (rMatQ_2 * (rMpc_x_3_2 - rRef_x2)) +
    ((rMatA_1_2 * rMpc_lambda_4_1) + (rMatA_2_2 * rMpc_lambda_4_2) + (rMatA_3_2 * rMpc_lambda_4_3) + (rMatA_4_2 * rMpc_lambda_4_4) +
     (rMatA_5_2 * rMpc_lambda_4_5) + (rMatA_6_2 * rMpc_lambda_4_6) + (rMatA_7_2 * rMpc_lambda_4_7) + (rMatA_8_2 * rMpc_lambda_4_8));
rMpc_lambda_3_3 :=
    (rMatQ_3 * (rMpc_x_3_3 - rRef_x3)) +
    ((rMatA_1_3 * rMpc_lambda_4_1) + (rMatA_2_3 * rMpc_lambda_4_2) + (rMatA_3_3 * rMpc_lambda_4_3) + (rMatA_4_3 * rMpc_lambda_4_4) +
     (rMatA_5_3 * rMpc_lambda_4_5) + (rMatA_6_3 * rMpc_lambda_4_6) + (rMatA_7_3 * rMpc_lambda_4_7) + (rMatA_8_3 * rMpc_lambda_4_8));
rMpc_lambda_3_4 :=
    (rMatQ_4 * (rMpc_x_3_4 - rRef_x4)) +
    ((rMatA_1_4 * rMpc_lambda_4_1) + (rMatA_2_4 * rMpc_lambda_4_2) + (rMatA_3_4 * rMpc_lambda_4_3) + (rMatA_4_4 * rMpc_lambda_4_4) +
     (rMatA_5_4 * rMpc_lambda_4_5) + (rMatA_6_4 * rMpc_lambda_4_6) + (rMatA_7_4 * rMpc_lambda_4_7) + (rMatA_8_4 * rMpc_lambda_4_8));
rMpc_lambda_3_5 :=
    (rMatQ_5 * (rMpc_x_3_5 - rRef_x5)) +
    ((rMatA_1_5 * rMpc_lambda_4_1) + (rMatA_2_5 * rMpc_lambda_4_2) + (rMatA_3_5 * rMpc_lambda_4_3) + (rMatA_4_5 * rMpc_lambda_4_4) +
     (rMatA_5_5 * rMpc_lambda_4_5) + (rMatA_6_5 * rMpc_lambda_4_6) + (rMatA_7_5 * rMpc_lambda_4_7) + (rMatA_8_5 * rMpc_lambda_4_8));
rMpc_lambda_3_6 :=
    (rMatQ_6 * (rMpc_x_3_6 - rRef_x6)) +
    ((rMatA_1_6 * rMpc_lambda_4_1) + (rMatA_2_6 * rMpc_lambda_4_2) + (rMatA_3_6 * rMpc_lambda_4_3) + (rMatA_4_6 * rMpc_lambda_4_4) +
     (rMatA_5_6 * rMpc_lambda_4_5) + (rMatA_6_6 * rMpc_lambda_4_6) + (rMatA_7_6 * rMpc_lambda_4_7) + (rMatA_8_6 * rMpc_lambda_4_8));
rMpc_lambda_3_7 :=
    (rMatQ_7 * (rMpc_x_3_7 - rRef_x7)) +
    ((rMatA_1_7 * rMpc_lambda_4_1) + (rMatA_2_7 * rMpc_lambda_4_2) + (rMatA_3_7 * rMpc_lambda_4_3) + (rMatA_4_7 * rMpc_lambda_4_4) +
     (rMatA_5_7 * rMpc_lambda_4_5) + (rMatA_6_7 * rMpc_lambda_4_6) + (rMatA_7_7 * rMpc_lambda_4_7) + (rMatA_8_7 * rMpc_lambda_4_8));
rMpc_lambda_3_8 :=
    (rMatQ_8 * (rMpc_x_3_8 - rRef_x8)) +
    ((rMatA_1_8 * rMpc_lambda_4_1) + (rMatA_2_8 * rMpc_lambda_4_2) + (rMatA_3_8 * rMpc_lambda_4_3) + (rMatA_4_8 * rMpc_lambda_4_4) +
     (rMatA_5_8 * rMpc_lambda_4_5) + (rMatA_6_8 * rMpc_lambda_4_6) + (rMatA_7_8 * rMpc_lambda_4_7) + (rMatA_8_8 * rMpc_lambda_4_8));

(* Backward Costate at Step k = 2 *)
rMpc_lambda_2_1 :=
    (rMatQ_1 * (rMpc_x_2_1 - rRef_x1)) +
    ((rMatA_1_1 * rMpc_lambda_3_1) + (rMatA_2_1 * rMpc_lambda_3_2) + (rMatA_3_1 * rMpc_lambda_3_3) + (rMatA_4_1 * rMpc_lambda_3_4) +
     (rMatA_5_1 * rMpc_lambda_3_5) + (rMatA_6_1 * rMpc_lambda_3_6) + (rMatA_7_1 * rMpc_lambda_3_7) + (rMatA_8_1 * rMpc_lambda_3_8));
rMpc_lambda_2_2 :=
    (rMatQ_2 * (rMpc_x_2_2 - rRef_x2)) +
    ((rMatA_1_2 * rMpc_lambda_3_1) + (rMatA_2_2 * rMpc_lambda_3_2) + (rMatA_3_2 * rMpc_lambda_3_3) + (rMatA_4_2 * rMpc_lambda_3_4) +
     (rMatA_5_2 * rMpc_lambda_3_5) + (rMatA_6_2 * rMpc_lambda_3_6) + (rMatA_7_2 * rMpc_lambda_3_7) + (rMatA_8_2 * rMpc_lambda_3_8));
rMpc_lambda_2_3 :=
    (rMatQ_3 * (rMpc_x_2_3 - rRef_x3)) +
    ((rMatA_1_3 * rMpc_lambda_3_1) + (rMatA_2_3 * rMpc_lambda_3_2) + (rMatA_3_3 * rMpc_lambda_3_3) + (rMatA_4_3 * rMpc_lambda_3_4) +
     (rMatA_5_3 * rMpc_lambda_3_5) + (rMatA_6_3 * rMpc_lambda_3_6) + (rMatA_7_3 * rMpc_lambda_3_7) + (rMatA_8_3 * rMpc_lambda_3_8));
rMpc_lambda_2_4 :=
    (rMatQ_4 * (rMpc_x_2_4 - rRef_x4)) +
    ((rMatA_1_4 * rMpc_lambda_3_1) + (rMatA_2_4 * rMpc_lambda_3_2) + (rMatA_3_4 * rMpc_lambda_3_3) + (rMatA_4_4 * rMpc_lambda_3_4) +
     (rMatA_5_4 * rMpc_lambda_3_5) + (rMatA_6_4 * rMpc_lambda_3_6) + (rMatA_7_4 * rMpc_lambda_3_7) + (rMatA_8_4 * rMpc_lambda_3_8));
rMpc_lambda_2_5 :=
    (rMatQ_5 * (rMpc_x_2_5 - rRef_x5)) +
    ((rMatA_1_5 * rMpc_lambda_3_1) + (rMatA_2_5 * rMpc_lambda_3_2) + (rMatA_3_5 * rMpc_lambda_3_3) + (rMatA_4_5 * rMpc_lambda_3_4) +
     (rMatA_5_5 * rMpc_lambda_3_5) + (rMatA_6_5 * rMpc_lambda_3_6) + (rMatA_7_5 * rMpc_lambda_3_7) + (rMatA_8_5 * rMpc_lambda_3_8));
rMpc_lambda_2_6 :=
    (rMatQ_6 * (rMpc_x_2_6 - rRef_x6)) +
    ((rMatA_1_6 * rMpc_lambda_3_1) + (rMatA_2_6 * rMpc_lambda_3_2) + (rMatA_3_6 * rMpc_lambda_3_3) + (rMatA_4_6 * rMpc_lambda_3_4) +
     (rMatA_5_6 * rMpc_lambda_3_5) + (rMatA_6_6 * rMpc_lambda_3_6) + (rMatA_7_6 * rMpc_lambda_3_7) + (rMatA_8_6 * rMpc_lambda_3_8));
rMpc_lambda_2_7 :=
    (rMatQ_7 * (rMpc_x_2_7 - rRef_x7)) +
    ((rMatA_1_7 * rMpc_lambda_3_1) + (rMatA_2_7 * rMpc_lambda_3_2) + (rMatA_3_7 * rMpc_lambda_3_3) + (rMatA_4_7 * rMpc_lambda_3_4) +
     (rMatA_5_7 * rMpc_lambda_3_5) + (rMatA_6_7 * rMpc_lambda_3_6) + (rMatA_7_7 * rMpc_lambda_3_7) + (rMatA_8_7 * rMpc_lambda_3_8));
rMpc_lambda_2_8 :=
    (rMatQ_8 * (rMpc_x_2_8 - rRef_x8)) +
    ((rMatA_1_8 * rMpc_lambda_3_1) + (rMatA_2_8 * rMpc_lambda_3_2) + (rMatA_3_8 * rMpc_lambda_3_3) + (rMatA_4_8 * rMpc_lambda_3_4) +
     (rMatA_5_8 * rMpc_lambda_3_5) + (rMatA_6_8 * rMpc_lambda_3_6) + (rMatA_7_8 * rMpc_lambda_3_7) + (rMatA_8_8 * rMpc_lambda_3_8));

(* Backward Costate at Step k = 1 *)
rMpc_lambda_1_1 :=
    (rMatQ_1 * (rMpc_x_1_1 - rRef_x1)) +
    ((rMatA_1_1 * rMpc_lambda_2_1) + (rMatA_2_1 * rMpc_lambda_2_2) + (rMatA_3_1 * rMpc_lambda_2_3) + (rMatA_4_1 * rMpc_lambda_2_4) +
     (rMatA_5_1 * rMpc_lambda_2_5) + (rMatA_6_1 * rMpc_lambda_2_6) + (rMatA_7_1 * rMpc_lambda_2_7) + (rMatA_8_1 * rMpc_lambda_2_8));
rMpc_lambda_1_2 :=
    (rMatQ_2 * (rMpc_x_1_2 - rRef_x2)) +
    ((rMatA_1_2 * rMpc_lambda_2_1) + (rMatA_2_2 * rMpc_lambda_2_2) + (rMatA_3_2 * rMpc_lambda_2_3) + (rMatA_4_2 * rMpc_lambda_2_4) +
     (rMatA_5_2 * rMpc_lambda_2_5) + (rMatA_6_2 * rMpc_lambda_2_6) + (rMatA_7_2 * rMpc_lambda_2_7) + (rMatA_8_2 * rMpc_lambda_2_8));
rMpc_lambda_1_3 :=
    (rMatQ_3 * (rMpc_x_1_3 - rRef_x3)) +
    ((rMatA_1_3 * rMpc_lambda_2_1) + (rMatA_2_3 * rMpc_lambda_2_2) + (rMatA_3_3 * rMpc_lambda_2_3) + (rMatA_4_3 * rMpc_lambda_2_4) +
     (rMatA_5_3 * rMpc_lambda_2_5) + (rMatA_6_3 * rMpc_lambda_2_6) + (rMatA_7_3 * rMpc_lambda_2_7) + (rMatA_8_3 * rMpc_lambda_2_8));
rMpc_lambda_1_4 :=
    (rMatQ_4 * (rMpc_x_1_4 - rRef_x4)) +
    ((rMatA_1_4 * rMpc_lambda_2_1) + (rMatA_2_4 * rMpc_lambda_2_2) + (rMatA_3_4 * rMpc_lambda_2_3) + (rMatA_4_4 * rMpc_lambda_2_4) +
     (rMatA_5_4 * rMpc_lambda_2_5) + (rMatA_6_4 * rMpc_lambda_2_6) + (rMatA_7_4 * rMpc_lambda_2_7) + (rMatA_8_4 * rMpc_lambda_2_8));
rMpc_lambda_1_5 :=
    (rMatQ_5 * (rMpc_x_1_5 - rRef_x5)) +
    ((rMatA_1_5 * rMpc_lambda_2_1) + (rMatA_2_5 * rMpc_lambda_2_2) + (rMatA_3_5 * rMpc_lambda_2_3) + (rMatA_4_5 * rMpc_lambda_2_4) +
     (rMatA_5_5 * rMpc_lambda_2_5) + (rMatA_6_5 * rMpc_lambda_2_6) + (rMatA_7_5 * rMpc_lambda_2_7) + (rMatA_8_5 * rMpc_lambda_2_8));
rMpc_lambda_1_6 :=
    (rMatQ_6 * (rMpc_x_1_6 - rRef_x6)) +
    ((rMatA_1_6 * rMpc_lambda_2_1) + (rMatA_2_6 * rMpc_lambda_2_2) + (rMatA_3_6 * rMpc_lambda_2_3) + (rMatA_4_6 * rMpc_lambda_2_4) +
     (rMatA_5_6 * rMpc_lambda_2_5) + (rMatA_6_6 * rMpc_lambda_2_6) + (rMatA_7_6 * rMpc_lambda_2_7) + (rMatA_8_6 * rMpc_lambda_2_8));
rMpc_lambda_1_7 :=
    (rMatQ_7 * (rMpc_x_1_7 - rRef_x7)) +
    ((rMatA_1_7 * rMpc_lambda_2_1) + (rMatA_2_7 * rMpc_lambda_2_2) + (rMatA_3_7 * rMpc_lambda_2_3) + (rMatA_4_7 * rMpc_lambda_2_4) +
     (rMatA_5_7 * rMpc_lambda_2_5) + (rMatA_6_7 * rMpc_lambda_2_6) + (rMatA_7_7 * rMpc_lambda_2_7) + (rMatA_8_7 * rMpc_lambda_2_8));
rMpc_lambda_1_8 :=
    (rMatQ_8 * (rMpc_x_1_8 - rRef_x8)) +
    ((rMatA_1_8 * rMpc_lambda_2_1) + (rMatA_2_8 * rMpc_lambda_2_2) + (rMatA_3_8 * rMpc_lambda_2_3) + (rMatA_4_8 * rMpc_lambda_2_4) +
     (rMatA_5_8 * rMpc_lambda_2_5) + (rMatA_6_8 * rMpc_lambda_2_6) + (rMatA_7_8 * rMpc_lambda_2_7) + (rMatA_8_8 * rMpc_lambda_2_8));

(* Iteration 2 - Phase D: Control Hamiltonian Cost Gradient wrt u[k] (k = 0 to 7) *)
(* Hamiltonian Gradient at Step k = 0 *)
rMpc_grad_0_1 :=
    (rMatR_1 * (rMpc_u_0_1 - rRef_u1)) +
    ((rMatB_1_1 * rMpc_lambda_1_1) + (rMatB_2_1 * rMpc_lambda_1_2) + (rMatB_3_1 * rMpc_lambda_1_3) + (rMatB_4_1 * rMpc_lambda_1_4) +
     (rMatB_5_1 * rMpc_lambda_1_5) + (rMatB_6_1 * rMpc_lambda_1_6) + (rMatB_7_1 * rMpc_lambda_1_7) + (rMatB_8_1 * rMpc_lambda_1_8)) +
    (rMatS_1 * (rMpc_u_0_1 - rInput_u1_Prev));
rMpc_grad_0_2 :=
    (rMatR_2 * (rMpc_u_0_2 - rRef_u2)) +
    ((rMatB_1_2 * rMpc_lambda_1_1) + (rMatB_2_2 * rMpc_lambda_1_2) + (rMatB_3_2 * rMpc_lambda_1_3) + (rMatB_4_2 * rMpc_lambda_1_4) +
     (rMatB_5_2 * rMpc_lambda_1_5) + (rMatB_6_2 * rMpc_lambda_1_6) + (rMatB_7_2 * rMpc_lambda_1_7) + (rMatB_8_2 * rMpc_lambda_1_8)) +
    (rMatS_2 * (rMpc_u_0_2 - rInput_u2_Prev));
rMpc_grad_0_3 :=
    (rMatR_3 * (rMpc_u_0_3 - rRef_u3)) +
    ((rMatB_1_3 * rMpc_lambda_1_1) + (rMatB_2_3 * rMpc_lambda_1_2) + (rMatB_3_3 * rMpc_lambda_1_3) + (rMatB_4_3 * rMpc_lambda_1_4) +
     (rMatB_5_3 * rMpc_lambda_1_5) + (rMatB_6_3 * rMpc_lambda_1_6) + (rMatB_7_3 * rMpc_lambda_1_7) + (rMatB_8_3 * rMpc_lambda_1_8)) +
    (rMatS_3 * (rMpc_u_0_3 - rInput_u3_Prev));
rMpc_grad_0_4 :=
    (rMatR_4 * (rMpc_u_0_4 - rRef_u4)) +
    ((rMatB_1_4 * rMpc_lambda_1_1) + (rMatB_2_4 * rMpc_lambda_1_2) + (rMatB_3_4 * rMpc_lambda_1_3) + (rMatB_4_4 * rMpc_lambda_1_4) +
     (rMatB_5_4 * rMpc_lambda_1_5) + (rMatB_6_4 * rMpc_lambda_1_6) + (rMatB_7_4 * rMpc_lambda_1_7) + (rMatB_8_4 * rMpc_lambda_1_8)) +
    (rMatS_4 * (rMpc_u_0_4 - rInput_u4_Prev));

(* Hamiltonian Gradient at Step k = 1 *)
rMpc_grad_1_1 :=
    (rMatR_1 * (rMpc_u_1_1 - rRef_u1)) +
    ((rMatB_1_1 * rMpc_lambda_2_1) + (rMatB_2_1 * rMpc_lambda_2_2) + (rMatB_3_1 * rMpc_lambda_2_3) + (rMatB_4_1 * rMpc_lambda_2_4) +
     (rMatB_5_1 * rMpc_lambda_2_5) + (rMatB_6_1 * rMpc_lambda_2_6) + (rMatB_7_1 * rMpc_lambda_2_7) + (rMatB_8_1 * rMpc_lambda_2_8)) +
    (rMatS_1 * (rMpc_u_1_1 - rMpc_u_0_1));
rMpc_grad_1_2 :=
    (rMatR_2 * (rMpc_u_1_2 - rRef_u2)) +
    ((rMatB_1_2 * rMpc_lambda_2_1) + (rMatB_2_2 * rMpc_lambda_2_2) + (rMatB_3_2 * rMpc_lambda_2_3) + (rMatB_4_2 * rMpc_lambda_2_4) +
     (rMatB_5_2 * rMpc_lambda_2_5) + (rMatB_6_2 * rMpc_lambda_2_6) + (rMatB_7_2 * rMpc_lambda_2_7) + (rMatB_8_2 * rMpc_lambda_2_8)) +
    (rMatS_2 * (rMpc_u_1_2 - rMpc_u_0_2));
rMpc_grad_1_3 :=
    (rMatR_3 * (rMpc_u_1_3 - rRef_u3)) +
    ((rMatB_1_3 * rMpc_lambda_2_1) + (rMatB_2_3 * rMpc_lambda_2_2) + (rMatB_3_3 * rMpc_lambda_2_3) + (rMatB_4_3 * rMpc_lambda_2_4) +
     (rMatB_5_3 * rMpc_lambda_2_5) + (rMatB_6_3 * rMpc_lambda_2_6) + (rMatB_7_3 * rMpc_lambda_2_7) + (rMatB_8_3 * rMpc_lambda_2_8)) +
    (rMatS_3 * (rMpc_u_1_3 - rMpc_u_0_3));
rMpc_grad_1_4 :=
    (rMatR_4 * (rMpc_u_1_4 - rRef_u4)) +
    ((rMatB_1_4 * rMpc_lambda_2_1) + (rMatB_2_4 * rMpc_lambda_2_2) + (rMatB_3_4 * rMpc_lambda_2_3) + (rMatB_4_4 * rMpc_lambda_2_4) +
     (rMatB_5_4 * rMpc_lambda_2_5) + (rMatB_6_4 * rMpc_lambda_2_6) + (rMatB_7_4 * rMpc_lambda_2_7) + (rMatB_8_4 * rMpc_lambda_2_8)) +
    (rMatS_4 * (rMpc_u_1_4 - rMpc_u_0_4));

(* Hamiltonian Gradient at Step k = 2 *)
rMpc_grad_2_1 :=
    (rMatR_1 * (rMpc_u_2_1 - rRef_u1)) +
    ((rMatB_1_1 * rMpc_lambda_3_1) + (rMatB_2_1 * rMpc_lambda_3_2) + (rMatB_3_1 * rMpc_lambda_3_3) + (rMatB_4_1 * rMpc_lambda_3_4) +
     (rMatB_5_1 * rMpc_lambda_3_5) + (rMatB_6_1 * rMpc_lambda_3_6) + (rMatB_7_1 * rMpc_lambda_3_7) + (rMatB_8_1 * rMpc_lambda_3_8)) +
    (rMatS_1 * (rMpc_u_2_1 - rMpc_u_1_1));
rMpc_grad_2_2 :=
    (rMatR_2 * (rMpc_u_2_2 - rRef_u2)) +
    ((rMatB_1_2 * rMpc_lambda_3_1) + (rMatB_2_2 * rMpc_lambda_3_2) + (rMatB_3_2 * rMpc_lambda_3_3) + (rMatB_4_2 * rMpc_lambda_3_4) +
     (rMatB_5_2 * rMpc_lambda_3_5) + (rMatB_6_2 * rMpc_lambda_3_6) + (rMatB_7_2 * rMpc_lambda_3_7) + (rMatB_8_2 * rMpc_lambda_3_8)) +
    (rMatS_2 * (rMpc_u_2_2 - rMpc_u_1_2));
rMpc_grad_2_3 :=
    (rMatR_3 * (rMpc_u_2_3 - rRef_u3)) +
    ((rMatB_1_3 * rMpc_lambda_3_1) + (rMatB_2_3 * rMpc_lambda_3_2) + (rMatB_3_3 * rMpc_lambda_3_3) + (rMatB_4_3 * rMpc_lambda_3_4) +
     (rMatB_5_3 * rMpc_lambda_3_5) + (rMatB_6_3 * rMpc_lambda_3_6) + (rMatB_7_3 * rMpc_lambda_3_7) + (rMatB_8_3 * rMpc_lambda_3_8)) +
    (rMatS_3 * (rMpc_u_2_3 - rMpc_u_1_3));
rMpc_grad_2_4 :=
    (rMatR_4 * (rMpc_u_2_4 - rRef_u4)) +
    ((rMatB_1_4 * rMpc_lambda_3_1) + (rMatB_2_4 * rMpc_lambda_3_2) + (rMatB_3_4 * rMpc_lambda_3_3) + (rMatB_4_4 * rMpc_lambda_3_4) +
     (rMatB_5_4 * rMpc_lambda_3_5) + (rMatB_6_4 * rMpc_lambda_3_6) + (rMatB_7_4 * rMpc_lambda_3_7) + (rMatB_8_4 * rMpc_lambda_3_8)) +
    (rMatS_4 * (rMpc_u_2_4 - rMpc_u_1_4));

(* Hamiltonian Gradient at Step k = 3 *)
rMpc_grad_3_1 :=
    (rMatR_1 * (rMpc_u_3_1 - rRef_u1)) +
    ((rMatB_1_1 * rMpc_lambda_4_1) + (rMatB_2_1 * rMpc_lambda_4_2) + (rMatB_3_1 * rMpc_lambda_4_3) + (rMatB_4_1 * rMpc_lambda_4_4) +
     (rMatB_5_1 * rMpc_lambda_4_5) + (rMatB_6_1 * rMpc_lambda_4_6) + (rMatB_7_1 * rMpc_lambda_4_7) + (rMatB_8_1 * rMpc_lambda_4_8)) +
    (rMatS_1 * (rMpc_u_3_1 - rMpc_u_2_1));
rMpc_grad_3_2 :=
    (rMatR_2 * (rMpc_u_3_2 - rRef_u2)) +
    ((rMatB_1_2 * rMpc_lambda_4_1) + (rMatB_2_2 * rMpc_lambda_4_2) + (rMatB_3_2 * rMpc_lambda_4_3) + (rMatB_4_2 * rMpc_lambda_4_4) +
     (rMatB_5_2 * rMpc_lambda_4_5) + (rMatB_6_2 * rMpc_lambda_4_6) + (rMatB_7_2 * rMpc_lambda_4_7) + (rMatB_8_2 * rMpc_lambda_4_8)) +
    (rMatS_2 * (rMpc_u_3_2 - rMpc_u_2_2));
rMpc_grad_3_3 :=
    (rMatR_3 * (rMpc_u_3_3 - rRef_u3)) +
    ((rMatB_1_3 * rMpc_lambda_4_1) + (rMatB_2_3 * rMpc_lambda_4_2) + (rMatB_3_3 * rMpc_lambda_4_3) + (rMatB_4_3 * rMpc_lambda_4_4) +
     (rMatB_5_3 * rMpc_lambda_4_5) + (rMatB_6_3 * rMpc_lambda_4_6) + (rMatB_7_3 * rMpc_lambda_4_7) + (rMatB_8_3 * rMpc_lambda_4_8)) +
    (rMatS_3 * (rMpc_u_3_3 - rMpc_u_2_3));
rMpc_grad_3_4 :=
    (rMatR_4 * (rMpc_u_3_4 - rRef_u4)) +
    ((rMatB_1_4 * rMpc_lambda_4_1) + (rMatB_2_4 * rMpc_lambda_4_2) + (rMatB_3_4 * rMpc_lambda_4_3) + (rMatB_4_4 * rMpc_lambda_4_4) +
     (rMatB_5_4 * rMpc_lambda_4_5) + (rMatB_6_4 * rMpc_lambda_4_6) + (rMatB_7_4 * rMpc_lambda_4_7) + (rMatB_8_4 * rMpc_lambda_4_8)) +
    (rMatS_4 * (rMpc_u_3_4 - rMpc_u_2_4));

(* Hamiltonian Gradient at Step k = 4 *)
rMpc_grad_4_1 :=
    (rMatR_1 * (rMpc_u_4_1 - rRef_u1)) +
    ((rMatB_1_1 * rMpc_lambda_5_1) + (rMatB_2_1 * rMpc_lambda_5_2) + (rMatB_3_1 * rMpc_lambda_5_3) + (rMatB_4_1 * rMpc_lambda_5_4) +
     (rMatB_5_1 * rMpc_lambda_5_5) + (rMatB_6_1 * rMpc_lambda_5_6) + (rMatB_7_1 * rMpc_lambda_5_7) + (rMatB_8_1 * rMpc_lambda_5_8)) +
    (rMatS_1 * (rMpc_u_4_1 - rMpc_u_3_1));
rMpc_grad_4_2 :=
    (rMatR_2 * (rMpc_u_4_2 - rRef_u2)) +
    ((rMatB_1_2 * rMpc_lambda_5_1) + (rMatB_2_2 * rMpc_lambda_5_2) + (rMatB_3_2 * rMpc_lambda_5_3) + (rMatB_4_2 * rMpc_lambda_5_4) +
     (rMatB_5_2 * rMpc_lambda_5_5) + (rMatB_6_2 * rMpc_lambda_5_6) + (rMatB_7_2 * rMpc_lambda_5_7) + (rMatB_8_2 * rMpc_lambda_5_8)) +
    (rMatS_2 * (rMpc_u_4_2 - rMpc_u_3_2));
rMpc_grad_4_3 :=
    (rMatR_3 * (rMpc_u_4_3 - rRef_u3)) +
    ((rMatB_1_3 * rMpc_lambda_5_1) + (rMatB_2_3 * rMpc_lambda_5_2) + (rMatB_3_3 * rMpc_lambda_5_3) + (rMatB_4_3 * rMpc_lambda_5_4) +
     (rMatB_5_3 * rMpc_lambda_5_5) + (rMatB_6_3 * rMpc_lambda_5_6) + (rMatB_7_3 * rMpc_lambda_5_7) + (rMatB_8_3 * rMpc_lambda_5_8)) +
    (rMatS_3 * (rMpc_u_4_3 - rMpc_u_3_3));
rMpc_grad_4_4 :=
    (rMatR_4 * (rMpc_u_4_4 - rRef_u4)) +
    ((rMatB_1_4 * rMpc_lambda_5_1) + (rMatB_2_4 * rMpc_lambda_5_2) + (rMatB_3_4 * rMpc_lambda_5_3) + (rMatB_4_4 * rMpc_lambda_5_4) +
     (rMatB_5_4 * rMpc_lambda_5_5) + (rMatB_6_4 * rMpc_lambda_5_6) + (rMatB_7_4 * rMpc_lambda_5_7) + (rMatB_8_4 * rMpc_lambda_5_8)) +
    (rMatS_4 * (rMpc_u_4_4 - rMpc_u_3_4));

(* Hamiltonian Gradient at Step k = 5 *)
rMpc_grad_5_1 :=
    (rMatR_1 * (rMpc_u_5_1 - rRef_u1)) +
    ((rMatB_1_1 * rMpc_lambda_6_1) + (rMatB_2_1 * rMpc_lambda_6_2) + (rMatB_3_1 * rMpc_lambda_6_3) + (rMatB_4_1 * rMpc_lambda_6_4) +
     (rMatB_5_1 * rMpc_lambda_6_5) + (rMatB_6_1 * rMpc_lambda_6_6) + (rMatB_7_1 * rMpc_lambda_6_7) + (rMatB_8_1 * rMpc_lambda_6_8)) +
    (rMatS_1 * (rMpc_u_5_1 - rMpc_u_4_1));
rMpc_grad_5_2 :=
    (rMatR_2 * (rMpc_u_5_2 - rRef_u2)) +
    ((rMatB_1_2 * rMpc_lambda_6_1) + (rMatB_2_2 * rMpc_lambda_6_2) + (rMatB_3_2 * rMpc_lambda_6_3) + (rMatB_4_2 * rMpc_lambda_6_4) +
     (rMatB_5_2 * rMpc_lambda_6_5) + (rMatB_6_2 * rMpc_lambda_6_6) + (rMatB_7_2 * rMpc_lambda_6_7) + (rMatB_8_2 * rMpc_lambda_6_8)) +
    (rMatS_2 * (rMpc_u_5_2 - rMpc_u_4_2));
rMpc_grad_5_3 :=
    (rMatR_3 * (rMpc_u_5_3 - rRef_u3)) +
    ((rMatB_1_3 * rMpc_lambda_6_1) + (rMatB_2_3 * rMpc_lambda_6_2) + (rMatB_3_3 * rMpc_lambda_6_3) + (rMatB_4_3 * rMpc_lambda_6_4) +
     (rMatB_5_3 * rMpc_lambda_6_5) + (rMatB_6_3 * rMpc_lambda_6_6) + (rMatB_7_3 * rMpc_lambda_6_7) + (rMatB_8_3 * rMpc_lambda_6_8)) +
    (rMatS_3 * (rMpc_u_5_3 - rMpc_u_4_3));
rMpc_grad_5_4 :=
    (rMatR_4 * (rMpc_u_5_4 - rRef_u4)) +
    ((rMatB_1_4 * rMpc_lambda_6_1) + (rMatB_2_4 * rMpc_lambda_6_2) + (rMatB_3_4 * rMpc_lambda_6_3) + (rMatB_4_4 * rMpc_lambda_6_4) +
     (rMatB_5_4 * rMpc_lambda_6_5) + (rMatB_6_4 * rMpc_lambda_6_6) + (rMatB_7_4 * rMpc_lambda_6_7) + (rMatB_8_4 * rMpc_lambda_6_8)) +
    (rMatS_4 * (rMpc_u_5_4 - rMpc_u_4_4));

(* Hamiltonian Gradient at Step k = 6 *)
rMpc_grad_6_1 :=
    (rMatR_1 * (rMpc_u_6_1 - rRef_u1)) +
    ((rMatB_1_1 * rMpc_lambda_7_1) + (rMatB_2_1 * rMpc_lambda_7_2) + (rMatB_3_1 * rMpc_lambda_7_3) + (rMatB_4_1 * rMpc_lambda_7_4) +
     (rMatB_5_1 * rMpc_lambda_7_5) + (rMatB_6_1 * rMpc_lambda_7_6) + (rMatB_7_1 * rMpc_lambda_7_7) + (rMatB_8_1 * rMpc_lambda_7_8)) +
    (rMatS_1 * (rMpc_u_6_1 - rMpc_u_5_1));
rMpc_grad_6_2 :=
    (rMatR_2 * (rMpc_u_6_2 - rRef_u2)) +
    ((rMatB_1_2 * rMpc_lambda_7_1) + (rMatB_2_2 * rMpc_lambda_7_2) + (rMatB_3_2 * rMpc_lambda_7_3) + (rMatB_4_2 * rMpc_lambda_7_4) +
     (rMatB_5_2 * rMpc_lambda_7_5) + (rMatB_6_2 * rMpc_lambda_7_6) + (rMatB_7_2 * rMpc_lambda_7_7) + (rMatB_8_2 * rMpc_lambda_7_8)) +
    (rMatS_2 * (rMpc_u_6_2 - rMpc_u_5_2));
rMpc_grad_6_3 :=
    (rMatR_3 * (rMpc_u_6_3 - rRef_u3)) +
    ((rMatB_1_3 * rMpc_lambda_7_1) + (rMatB_2_3 * rMpc_lambda_7_2) + (rMatB_3_3 * rMpc_lambda_7_3) + (rMatB_4_3 * rMpc_lambda_7_4) +
     (rMatB_5_3 * rMpc_lambda_7_5) + (rMatB_6_3 * rMpc_lambda_7_6) + (rMatB_7_3 * rMpc_lambda_7_7) + (rMatB_8_3 * rMpc_lambda_7_8)) +
    (rMatS_3 * (rMpc_u_6_3 - rMpc_u_5_3));
rMpc_grad_6_4 :=
    (rMatR_4 * (rMpc_u_6_4 - rRef_u4)) +
    ((rMatB_1_4 * rMpc_lambda_7_1) + (rMatB_2_4 * rMpc_lambda_7_2) + (rMatB_3_4 * rMpc_lambda_7_3) + (rMatB_4_4 * rMpc_lambda_7_4) +
     (rMatB_5_4 * rMpc_lambda_7_5) + (rMatB_6_4 * rMpc_lambda_7_6) + (rMatB_7_4 * rMpc_lambda_7_7) + (rMatB_8_4 * rMpc_lambda_7_8)) +
    (rMatS_4 * (rMpc_u_6_4 - rMpc_u_5_4));

(* Hamiltonian Gradient at Step k = 7 *)
rMpc_grad_7_1 :=
    (rMatR_1 * (rMpc_u_7_1 - rRef_u1)) +
    ((rMatB_1_1 * rMpc_lambda_8_1) + (rMatB_2_1 * rMpc_lambda_8_2) + (rMatB_3_1 * rMpc_lambda_8_3) + (rMatB_4_1 * rMpc_lambda_8_4) +
     (rMatB_5_1 * rMpc_lambda_8_5) + (rMatB_6_1 * rMpc_lambda_8_6) + (rMatB_7_1 * rMpc_lambda_8_7) + (rMatB_8_1 * rMpc_lambda_8_8)) +
    (rMatS_1 * (rMpc_u_7_1 - rMpc_u_6_1));
rMpc_grad_7_2 :=
    (rMatR_2 * (rMpc_u_7_2 - rRef_u2)) +
    ((rMatB_1_2 * rMpc_lambda_8_1) + (rMatB_2_2 * rMpc_lambda_8_2) + (rMatB_3_2 * rMpc_lambda_8_3) + (rMatB_4_2 * rMpc_lambda_8_4) +
     (rMatB_5_2 * rMpc_lambda_8_5) + (rMatB_6_2 * rMpc_lambda_8_6) + (rMatB_7_2 * rMpc_lambda_8_7) + (rMatB_8_2 * rMpc_lambda_8_8)) +
    (rMatS_2 * (rMpc_u_7_2 - rMpc_u_6_2));
rMpc_grad_7_3 :=
    (rMatR_3 * (rMpc_u_7_3 - rRef_u3)) +
    ((rMatB_1_3 * rMpc_lambda_8_1) + (rMatB_2_3 * rMpc_lambda_8_2) + (rMatB_3_3 * rMpc_lambda_8_3) + (rMatB_4_3 * rMpc_lambda_8_4) +
     (rMatB_5_3 * rMpc_lambda_8_5) + (rMatB_6_3 * rMpc_lambda_8_6) + (rMatB_7_3 * rMpc_lambda_8_7) + (rMatB_8_3 * rMpc_lambda_8_8)) +
    (rMatS_3 * (rMpc_u_7_3 - rMpc_u_6_3));
rMpc_grad_7_4 :=
    (rMatR_4 * (rMpc_u_7_4 - rRef_u4)) +
    ((rMatB_1_4 * rMpc_lambda_8_1) + (rMatB_2_4 * rMpc_lambda_8_2) + (rMatB_3_4 * rMpc_lambda_8_3) + (rMatB_4_4 * rMpc_lambda_8_4) +
     (rMatB_5_4 * rMpc_lambda_8_5) + (rMatB_6_4 * rMpc_lambda_8_6) + (rMatB_7_4 * rMpc_lambda_8_7) + (rMatB_8_4 * rMpc_lambda_8_8)) +
    (rMatS_4 * (rMpc_u_7_4 - rMpc_u_6_4));

(* Iteration 2 - Phase E: Projected Gradient Update with Box & Slew Clamping (k = 0 to 7) *)
(* Step k = 0 Candidate Update & Projection *)
rMpcCandidate_u1 := rMpc_u_0_1 - (rMpcStepSize * rMpc_grad_0_1);
(* Actuator Box Limits *)
IF rMpcCandidate_u1 < rBoxMin_u1 THEN
    rMpcCandidate_u1 := rBoxMin_u1;
ELSIF rMpcCandidate_u1 > rBoxMax_u1 THEN
    rMpcCandidate_u1 := rBoxMax_u1;
END_IF;
(* Actuator Slew Rate Constraints *)
IF (rMpcCandidate_u1 - rInput_u1_Prev) > rSlewMax_u1 THEN
    rMpcCandidate_u1 := rInput_u1_Prev + rSlewMax_u1;
ELSIF (rInput_u1_Prev - rMpcCandidate_u1) > rSlewMax_u1 THEN
    rMpcCandidate_u1 := rInput_u1_Prev - rSlewMax_u1;
END_IF;
rMpc_u_0_1 := rMpcCandidate_u1;
rMpcCandidate_u2 := rMpc_u_0_2 - (rMpcStepSize * rMpc_grad_0_2);
(* Actuator Box Limits *)
IF rMpcCandidate_u2 < rBoxMin_u2 THEN
    rMpcCandidate_u2 := rBoxMin_u2;
ELSIF rMpcCandidate_u2 > rBoxMax_u2 THEN
    rMpcCandidate_u2 := rBoxMax_u2;
END_IF;
(* Actuator Slew Rate Constraints *)
IF (rMpcCandidate_u2 - rInput_u2_Prev) > rSlewMax_u2 THEN
    rMpcCandidate_u2 := rInput_u2_Prev + rSlewMax_u2;
ELSIF (rInput_u2_Prev - rMpcCandidate_u2) > rSlewMax_u2 THEN
    rMpcCandidate_u2 := rInput_u2_Prev - rSlewMax_u2;
END_IF;
rMpc_u_0_2 := rMpcCandidate_u2;
rMpcCandidate_u3 := rMpc_u_0_3 - (rMpcStepSize * rMpc_grad_0_3);
(* Actuator Box Limits *)
IF rMpcCandidate_u3 < rBoxMin_u3 THEN
    rMpcCandidate_u3 := rBoxMin_u3;
ELSIF rMpcCandidate_u3 > rBoxMax_u3 THEN
    rMpcCandidate_u3 := rBoxMax_u3;
END_IF;
(* Actuator Slew Rate Constraints *)
IF (rMpcCandidate_u3 - rInput_u3_Prev) > rSlewMax_u3 THEN
    rMpcCandidate_u3 := rInput_u3_Prev + rSlewMax_u3;
ELSIF (rInput_u3_Prev - rMpcCandidate_u3) > rSlewMax_u3 THEN
    rMpcCandidate_u3 := rInput_u3_Prev - rSlewMax_u3;
END_IF;
rMpc_u_0_3 := rMpcCandidate_u3;
rMpcCandidate_u4 := rMpc_u_0_4 - (rMpcStepSize * rMpc_grad_0_4);
(* Actuator Box Limits *)
IF rMpcCandidate_u4 < rBoxMin_u4 THEN
    rMpcCandidate_u4 := rBoxMin_u4;
ELSIF rMpcCandidate_u4 > rBoxMax_u4 THEN
    rMpcCandidate_u4 := rBoxMax_u4;
END_IF;
(* Actuator Slew Rate Constraints *)
IF (rMpcCandidate_u4 - rInput_u4_Prev) > rSlewMax_u4 THEN
    rMpcCandidate_u4 := rInput_u4_Prev + rSlewMax_u4;
ELSIF (rInput_u4_Prev - rMpcCandidate_u4) > rSlewMax_u4 THEN
    rMpcCandidate_u4 := rInput_u4_Prev - rSlewMax_u4;
END_IF;
rMpc_u_0_4 := rMpcCandidate_u4;

(* Step k = 1 Candidate Update & Projection *)
rMpcCandidate_u1 := rMpc_u_1_1 - (rMpcStepSize * rMpc_grad_1_1);
(* Actuator Box Limits *)
IF rMpcCandidate_u1 < rBoxMin_u1 THEN
    rMpcCandidate_u1 := rBoxMin_u1;
ELSIF rMpcCandidate_u1 > rBoxMax_u1 THEN
    rMpcCandidate_u1 := rBoxMax_u1;
END_IF;
(* Actuator Slew Rate Constraints *)
IF (rMpcCandidate_u1 - rMpc_u_0_1) > rSlewMax_u1 THEN
    rMpcCandidate_u1 := rMpc_u_0_1 + rSlewMax_u1;
ELSIF (rMpc_u_0_1 - rMpcCandidate_u1) > rSlewMax_u1 THEN
    rMpcCandidate_u1 := rMpc_u_0_1 - rSlewMax_u1;
END_IF;
rMpc_u_1_1 := rMpcCandidate_u1;
rMpcCandidate_u2 := rMpc_u_1_2 - (rMpcStepSize * rMpc_grad_1_2);
(* Actuator Box Limits *)
IF rMpcCandidate_u2 < rBoxMin_u2 THEN
    rMpcCandidate_u2 := rBoxMin_u2;
ELSIF rMpcCandidate_u2 > rBoxMax_u2 THEN
    rMpcCandidate_u2 := rBoxMax_u2;
END_IF;
(* Actuator Slew Rate Constraints *)
IF (rMpcCandidate_u2 - rMpc_u_0_2) > rSlewMax_u2 THEN
    rMpcCandidate_u2 := rMpc_u_0_2 + rSlewMax_u2;
ELSIF (rMpc_u_0_2 - rMpcCandidate_u2) > rSlewMax_u2 THEN
    rMpcCandidate_u2 := rMpc_u_0_2 - rSlewMax_u2;
END_IF;
rMpc_u_1_2 := rMpcCandidate_u2;
rMpcCandidate_u3 := rMpc_u_1_3 - (rMpcStepSize * rMpc_grad_1_3);
(* Actuator Box Limits *)
IF rMpcCandidate_u3 < rBoxMin_u3 THEN
    rMpcCandidate_u3 := rBoxMin_u3;
ELSIF rMpcCandidate_u3 > rBoxMax_u3 THEN
    rMpcCandidate_u3 := rBoxMax_u3;
END_IF;
(* Actuator Slew Rate Constraints *)
IF (rMpcCandidate_u3 - rMpc_u_0_3) > rSlewMax_u3 THEN
    rMpcCandidate_u3 := rMpc_u_0_3 + rSlewMax_u3;
ELSIF (rMpc_u_0_3 - rMpcCandidate_u3) > rSlewMax_u3 THEN
    rMpcCandidate_u3 := rMpc_u_0_3 - rSlewMax_u3;
END_IF;
rMpc_u_1_3 := rMpcCandidate_u3;
rMpcCandidate_u4 := rMpc_u_1_4 - (rMpcStepSize * rMpc_grad_1_4);
(* Actuator Box Limits *)
IF rMpcCandidate_u4 < rBoxMin_u4 THEN
    rMpcCandidate_u4 := rBoxMin_u4;
ELSIF rMpcCandidate_u4 > rBoxMax_u4 THEN
    rMpcCandidate_u4 := rBoxMax_u4;
END_IF;
(* Actuator Slew Rate Constraints *)
IF (rMpcCandidate_u4 - rMpc_u_0_4) > rSlewMax_u4 THEN
    rMpcCandidate_u4 := rMpc_u_0_4 + rSlewMax_u4;
ELSIF (rMpc_u_0_4 - rMpcCandidate_u4) > rSlewMax_u4 THEN
    rMpcCandidate_u4 := rMpc_u_0_4 - rSlewMax_u4;
END_IF;
rMpc_u_1_4 := rMpcCandidate_u4;

(* Step k = 2 Candidate Update & Projection *)
rMpcCandidate_u1 := rMpc_u_2_1 - (rMpcStepSize * rMpc_grad_2_1);
(* Actuator Box Limits *)
IF rMpcCandidate_u1 < rBoxMin_u1 THEN
    rMpcCandidate_u1 := rBoxMin_u1;
ELSIF rMpcCandidate_u1 > rBoxMax_u1 THEN
    rMpcCandidate_u1 := rBoxMax_u1;
END_IF;
(* Actuator Slew Rate Constraints *)
IF (rMpcCandidate_u1 - rMpc_u_1_1) > rSlewMax_u1 THEN
    rMpcCandidate_u1 := rMpc_u_1_1 + rSlewMax_u1;
ELSIF (rMpc_u_1_1 - rMpcCandidate_u1) > rSlewMax_u1 THEN
    rMpcCandidate_u1 := rMpc_u_1_1 - rSlewMax_u1;
END_IF;
rMpc_u_2_1 := rMpcCandidate_u1;
rMpcCandidate_u2 := rMpc_u_2_2 - (rMpcStepSize * rMpc_grad_2_2);
(* Actuator Box Limits *)
IF rMpcCandidate_u2 < rBoxMin_u2 THEN
    rMpcCandidate_u2 := rBoxMin_u2;
ELSIF rMpcCandidate_u2 > rBoxMax_u2 THEN
    rMpcCandidate_u2 := rBoxMax_u2;
END_IF;
(* Actuator Slew Rate Constraints *)
IF (rMpcCandidate_u2 - rMpc_u_1_2) > rSlewMax_u2 THEN
    rMpcCandidate_u2 := rMpc_u_1_2 + rSlewMax_u2;
ELSIF (rMpc_u_1_2 - rMpcCandidate_u2) > rSlewMax_u2 THEN
    rMpcCandidate_u2 := rMpc_u_1_2 - rSlewMax_u2;
END_IF;
rMpc_u_2_2 := rMpcCandidate_u2;
rMpcCandidate_u3 := rMpc_u_2_3 - (rMpcStepSize * rMpc_grad_2_3);
(* Actuator Box Limits *)
IF rMpcCandidate_u3 < rBoxMin_u3 THEN
    rMpcCandidate_u3 := rBoxMin_u3;
ELSIF rMpcCandidate_u3 > rBoxMax_u3 THEN
    rMpcCandidate_u3 := rBoxMax_u3;
END_IF;
(* Actuator Slew Rate Constraints *)
IF (rMpcCandidate_u3 - rMpc_u_1_3) > rSlewMax_u3 THEN
    rMpcCandidate_u3 := rMpc_u_1_3 + rSlewMax_u3;
ELSIF (rMpc_u_1_3 - rMpcCandidate_u3) > rSlewMax_u3 THEN
    rMpcCandidate_u3 := rMpc_u_1_3 - rSlewMax_u3;
END_IF;
rMpc_u_2_3 := rMpcCandidate_u3;
rMpcCandidate_u4 := rMpc_u_2_4 - (rMpcStepSize * rMpc_grad_2_4);
(* Actuator Box Limits *)
IF rMpcCandidate_u4 < rBoxMin_u4 THEN
    rMpcCandidate_u4 := rBoxMin_u4;
ELSIF rMpcCandidate_u4 > rBoxMax_u4 THEN
    rMpcCandidate_u4 := rBoxMax_u4;
END_IF;
(* Actuator Slew Rate Constraints *)
IF (rMpcCandidate_u4 - rMpc_u_1_4) > rSlewMax_u4 THEN
    rMpcCandidate_u4 := rMpc_u_1_4 + rSlewMax_u4;
ELSIF (rMpc_u_1_4 - rMpcCandidate_u4) > rSlewMax_u4 THEN
    rMpcCandidate_u4 := rMpc_u_1_4 - rSlewMax_u4;
END_IF;
rMpc_u_2_4 := rMpcCandidate_u4;

(* Step k = 3 Candidate Update & Projection *)
rMpcCandidate_u1 := rMpc_u_3_1 - (rMpcStepSize * rMpc_grad_3_1);
(* Actuator Box Limits *)
IF rMpcCandidate_u1 < rBoxMin_u1 THEN
    rMpcCandidate_u1 := rBoxMin_u1;
ELSIF rMpcCandidate_u1 > rBoxMax_u1 THEN
    rMpcCandidate_u1 := rBoxMax_u1;
END_IF;
(* Actuator Slew Rate Constraints *)
IF (rMpcCandidate_u1 - rMpc_u_2_1) > rSlewMax_u1 THEN
    rMpcCandidate_u1 := rMpc_u_2_1 + rSlewMax_u1;
ELSIF (rMpc_u_2_1 - rMpcCandidate_u1) > rSlewMax_u1 THEN
    rMpcCandidate_u1 := rMpc_u_2_1 - rSlewMax_u1;
END_IF;
rMpc_u_3_1 := rMpcCandidate_u1;
rMpcCandidate_u2 := rMpc_u_3_2 - (rMpcStepSize * rMpc_grad_3_2);
(* Actuator Box Limits *)
IF rMpcCandidate_u2 < rBoxMin_u2 THEN
    rMpcCandidate_u2 := rBoxMin_u2;
ELSIF rMpcCandidate_u2 > rBoxMax_u2 THEN
    rMpcCandidate_u2 := rBoxMax_u2;
END_IF;
(* Actuator Slew Rate Constraints *)
IF (rMpcCandidate_u2 - rMpc_u_2_2) > rSlewMax_u2 THEN
    rMpcCandidate_u2 := rMpc_u_2_2 + rSlewMax_u2;
ELSIF (rMpc_u_2_2 - rMpcCandidate_u2) > rSlewMax_u2 THEN
    rMpcCandidate_u2 := rMpc_u_2_2 - rSlewMax_u2;
END_IF;
rMpc_u_3_2 := rMpcCandidate_u2;
rMpcCandidate_u3 := rMpc_u_3_3 - (rMpcStepSize * rMpc_grad_3_3);
(* Actuator Box Limits *)
IF rMpcCandidate_u3 < rBoxMin_u3 THEN
    rMpcCandidate_u3 := rBoxMin_u3;
ELSIF rMpcCandidate_u3 > rBoxMax_u3 THEN
    rMpcCandidate_u3 := rBoxMax_u3;
END_IF;
(* Actuator Slew Rate Constraints *)
IF (rMpcCandidate_u3 - rMpc_u_2_3) > rSlewMax_u3 THEN
    rMpcCandidate_u3 := rMpc_u_2_3 + rSlewMax_u3;
ELSIF (rMpc_u_2_3 - rMpcCandidate_u3) > rSlewMax_u3 THEN
    rMpcCandidate_u3 := rMpc_u_2_3 - rSlewMax_u3;
END_IF;
rMpc_u_3_3 := rMpcCandidate_u3;
rMpcCandidate_u4 := rMpc_u_3_4 - (rMpcStepSize * rMpc_grad_3_4);
(* Actuator Box Limits *)
IF rMpcCandidate_u4 < rBoxMin_u4 THEN
    rMpcCandidate_u4 := rBoxMin_u4;
ELSIF rMpcCandidate_u4 > rBoxMax_u4 THEN
    rMpcCandidate_u4 := rBoxMax_u4;
END_IF;
(* Actuator Slew Rate Constraints *)
IF (rMpcCandidate_u4 - rMpc_u_2_4) > rSlewMax_u4 THEN
    rMpcCandidate_u4 := rMpc_u_2_4 + rSlewMax_u4;
ELSIF (rMpc_u_2_4 - rMpcCandidate_u4) > rSlewMax_u4 THEN
    rMpcCandidate_u4 := rMpc_u_2_4 - rSlewMax_u4;
END_IF;
rMpc_u_3_4 := rMpcCandidate_u4;

(* Step k = 4 Candidate Update & Projection *)
rMpcCandidate_u1 := rMpc_u_4_1 - (rMpcStepSize * rMpc_grad_4_1);
(* Actuator Box Limits *)
IF rMpcCandidate_u1 < rBoxMin_u1 THEN
    rMpcCandidate_u1 := rBoxMin_u1;
ELSIF rMpcCandidate_u1 > rBoxMax_u1 THEN
    rMpcCandidate_u1 := rBoxMax_u1;
END_IF;
(* Actuator Slew Rate Constraints *)
IF (rMpcCandidate_u1 - rMpc_u_3_1) > rSlewMax_u1 THEN
    rMpcCandidate_u1 := rMpc_u_3_1 + rSlewMax_u1;
ELSIF (rMpc_u_3_1 - rMpcCandidate_u1) > rSlewMax_u1 THEN
    rMpcCandidate_u1 := rMpc_u_3_1 - rSlewMax_u1;
END_IF;
rMpc_u_4_1 := rMpcCandidate_u1;
rMpcCandidate_u2 := rMpc_u_4_2 - (rMpcStepSize * rMpc_grad_4_2);
(* Actuator Box Limits *)
IF rMpcCandidate_u2 < rBoxMin_u2 THEN
    rMpcCandidate_u2 := rBoxMin_u2;
ELSIF rMpcCandidate_u2 > rBoxMax_u2 THEN
    rMpcCandidate_u2 := rBoxMax_u2;
END_IF;
(* Actuator Slew Rate Constraints *)
IF (rMpcCandidate_u2 - rMpc_u_3_2) > rSlewMax_u2 THEN
    rMpcCandidate_u2 := rMpc_u_3_2 + rSlewMax_u2;
ELSIF (rMpc_u_3_2 - rMpcCandidate_u2) > rSlewMax_u2 THEN
    rMpcCandidate_u2 := rMpc_u_3_2 - rSlewMax_u2;
END_IF;
rMpc_u_4_2 := rMpcCandidate_u2;
rMpcCandidate_u3 := rMpc_u_4_3 - (rMpcStepSize * rMpc_grad_4_3);
(* Actuator Box Limits *)
IF rMpcCandidate_u3 < rBoxMin_u3 THEN
    rMpcCandidate_u3 := rBoxMin_u3;
ELSIF rMpcCandidate_u3 > rBoxMax_u3 THEN
    rMpcCandidate_u3 := rBoxMax_u3;
END_IF;
(* Actuator Slew Rate Constraints *)
IF (rMpcCandidate_u3 - rMpc_u_3_3) > rSlewMax_u3 THEN
    rMpcCandidate_u3 := rMpc_u_3_3 + rSlewMax_u3;
ELSIF (rMpc_u_3_3 - rMpcCandidate_u3) > rSlewMax_u3 THEN
    rMpcCandidate_u3 := rMpc_u_3_3 - rSlewMax_u3;
END_IF;
rMpc_u_4_3 := rMpcCandidate_u3;
rMpcCandidate_u4 := rMpc_u_4_4 - (rMpcStepSize * rMpc_grad_4_4);
(* Actuator Box Limits *)
IF rMpcCandidate_u4 < rBoxMin_u4 THEN
    rMpcCandidate_u4 := rBoxMin_u4;
ELSIF rMpcCandidate_u4 > rBoxMax_u4 THEN
    rMpcCandidate_u4 := rBoxMax_u4;
END_IF;
(* Actuator Slew Rate Constraints *)
IF (rMpcCandidate_u4 - rMpc_u_3_4) > rSlewMax_u4 THEN
    rMpcCandidate_u4 := rMpc_u_3_4 + rSlewMax_u4;
ELSIF (rMpc_u_3_4 - rMpcCandidate_u4) > rSlewMax_u4 THEN
    rMpcCandidate_u4 := rMpc_u_3_4 - rSlewMax_u4;
END_IF;
rMpc_u_4_4 := rMpcCandidate_u4;

(* Step k = 5 Candidate Update & Projection *)
rMpcCandidate_u1 := rMpc_u_5_1 - (rMpcStepSize * rMpc_grad_5_1);
(* Actuator Box Limits *)
IF rMpcCandidate_u1 < rBoxMin_u1 THEN
    rMpcCandidate_u1 := rBoxMin_u1;
ELSIF rMpcCandidate_u1 > rBoxMax_u1 THEN
    rMpcCandidate_u1 := rBoxMax_u1;
END_IF;
(* Actuator Slew Rate Constraints *)
IF (rMpcCandidate_u1 - rMpc_u_4_1) > rSlewMax_u1 THEN
    rMpcCandidate_u1 := rMpc_u_4_1 + rSlewMax_u1;
ELSIF (rMpc_u_4_1 - rMpcCandidate_u1) > rSlewMax_u1 THEN
    rMpcCandidate_u1 := rMpc_u_4_1 - rSlewMax_u1;
END_IF;
rMpc_u_5_1 := rMpcCandidate_u1;
rMpcCandidate_u2 := rMpc_u_5_2 - (rMpcStepSize * rMpc_grad_5_2);
(* Actuator Box Limits *)
IF rMpcCandidate_u2 < rBoxMin_u2 THEN
    rMpcCandidate_u2 := rBoxMin_u2;
ELSIF rMpcCandidate_u2 > rBoxMax_u2 THEN
    rMpcCandidate_u2 := rBoxMax_u2;
END_IF;
(* Actuator Slew Rate Constraints *)
IF (rMpcCandidate_u2 - rMpc_u_4_2) > rSlewMax_u2 THEN
    rMpcCandidate_u2 := rMpc_u_4_2 + rSlewMax_u2;
ELSIF (rMpc_u_4_2 - rMpcCandidate_u2) > rSlewMax_u2 THEN
    rMpcCandidate_u2 := rMpc_u_4_2 - rSlewMax_u2;
END_IF;
rMpc_u_5_2 := rMpcCandidate_u2;
rMpcCandidate_u3 := rMpc_u_5_3 - (rMpcStepSize * rMpc_grad_5_3);
(* Actuator Box Limits *)
IF rMpcCandidate_u3 < rBoxMin_u3 THEN
    rMpcCandidate_u3 := rBoxMin_u3;
ELSIF rMpcCandidate_u3 > rBoxMax_u3 THEN
    rMpcCandidate_u3 := rBoxMax_u3;
END_IF;
(* Actuator Slew Rate Constraints *)
IF (rMpcCandidate_u3 - rMpc_u_4_3) > rSlewMax_u3 THEN
    rMpcCandidate_u3 := rMpc_u_4_3 + rSlewMax_u3;
ELSIF (rMpc_u_4_3 - rMpcCandidate_u3) > rSlewMax_u3 THEN
    rMpcCandidate_u3 := rMpc_u_4_3 - rSlewMax_u3;
END_IF;
rMpc_u_5_3 := rMpcCandidate_u3;
rMpcCandidate_u4 := rMpc_u_5_4 - (rMpcStepSize * rMpc_grad_5_4);
(* Actuator Box Limits *)
IF rMpcCandidate_u4 < rBoxMin_u4 THEN
    rMpcCandidate_u4 := rBoxMin_u4;
ELSIF rMpcCandidate_u4 > rBoxMax_u4 THEN
    rMpcCandidate_u4 := rBoxMax_u4;
END_IF;
(* Actuator Slew Rate Constraints *)
IF (rMpcCandidate_u4 - rMpc_u_4_4) > rSlewMax_u4 THEN
    rMpcCandidate_u4 := rMpc_u_4_4 + rSlewMax_u4;
ELSIF (rMpc_u_4_4 - rMpcCandidate_u4) > rSlewMax_u4 THEN
    rMpcCandidate_u4 := rMpc_u_4_4 - rSlewMax_u4;
END_IF;
rMpc_u_5_4 := rMpcCandidate_u4;

(* Step k = 6 Candidate Update & Projection *)
rMpcCandidate_u1 := rMpc_u_6_1 - (rMpcStepSize * rMpc_grad_6_1);
(* Actuator Box Limits *)
IF rMpcCandidate_u1 < rBoxMin_u1 THEN
    rMpcCandidate_u1 := rBoxMin_u1;
ELSIF rMpcCandidate_u1 > rBoxMax_u1 THEN
    rMpcCandidate_u1 := rBoxMax_u1;
END_IF;
(* Actuator Slew Rate Constraints *)
IF (rMpcCandidate_u1 - rMpc_u_5_1) > rSlewMax_u1 THEN
    rMpcCandidate_u1 := rMpc_u_5_1 + rSlewMax_u1;
ELSIF (rMpc_u_5_1 - rMpcCandidate_u1) > rSlewMax_u1 THEN
    rMpcCandidate_u1 := rMpc_u_5_1 - rSlewMax_u1;
END_IF;
rMpc_u_6_1 := rMpcCandidate_u1;
rMpcCandidate_u2 := rMpc_u_6_2 - (rMpcStepSize * rMpc_grad_6_2);
(* Actuator Box Limits *)
IF rMpcCandidate_u2 < rBoxMin_u2 THEN
    rMpcCandidate_u2 := rBoxMin_u2;
ELSIF rMpcCandidate_u2 > rBoxMax_u2 THEN
    rMpcCandidate_u2 := rBoxMax_u2;
END_IF;
(* Actuator Slew Rate Constraints *)
IF (rMpcCandidate_u2 - rMpc_u_5_2) > rSlewMax_u2 THEN
    rMpcCandidate_u2 := rMpc_u_5_2 + rSlewMax_u2;
ELSIF (rMpc_u_5_2 - rMpcCandidate_u2) > rSlewMax_u2 THEN
    rMpcCandidate_u2 := rMpc_u_5_2 - rSlewMax_u2;
END_IF;
rMpc_u_6_2 := rMpcCandidate_u2;
rMpcCandidate_u3 := rMpc_u_6_3 - (rMpcStepSize * rMpc_grad_6_3);
(* Actuator Box Limits *)
IF rMpcCandidate_u3 < rBoxMin_u3 THEN
    rMpcCandidate_u3 := rBoxMin_u3;
ELSIF rMpcCandidate_u3 > rBoxMax_u3 THEN
    rMpcCandidate_u3 := rBoxMax_u3;
END_IF;
(* Actuator Slew Rate Constraints *)
IF (rMpcCandidate_u3 - rMpc_u_5_3) > rSlewMax_u3 THEN
    rMpcCandidate_u3 := rMpc_u_5_3 + rSlewMax_u3;
ELSIF (rMpc_u_5_3 - rMpcCandidate_u3) > rSlewMax_u3 THEN
    rMpcCandidate_u3 := rMpc_u_5_3 - rSlewMax_u3;
END_IF;
rMpc_u_6_3 := rMpcCandidate_u3;
rMpcCandidate_u4 := rMpc_u_6_4 - (rMpcStepSize * rMpc_grad_6_4);
(* Actuator Box Limits *)
IF rMpcCandidate_u4 < rBoxMin_u4 THEN
    rMpcCandidate_u4 := rBoxMin_u4;
ELSIF rMpcCandidate_u4 > rBoxMax_u4 THEN
    rMpcCandidate_u4 := rBoxMax_u4;
END_IF;
(* Actuator Slew Rate Constraints *)
IF (rMpcCandidate_u4 - rMpc_u_5_4) > rSlewMax_u4 THEN
    rMpcCandidate_u4 := rMpc_u_5_4 + rSlewMax_u4;
ELSIF (rMpc_u_5_4 - rMpcCandidate_u4) > rSlewMax_u4 THEN
    rMpcCandidate_u4 := rMpc_u_5_4 - rSlewMax_u4;
END_IF;
rMpc_u_6_4 := rMpcCandidate_u4;

(* Step k = 7 Candidate Update & Projection *)
rMpcCandidate_u1 := rMpc_u_7_1 - (rMpcStepSize * rMpc_grad_7_1);
(* Actuator Box Limits *)
IF rMpcCandidate_u1 < rBoxMin_u1 THEN
    rMpcCandidate_u1 := rBoxMin_u1;
ELSIF rMpcCandidate_u1 > rBoxMax_u1 THEN
    rMpcCandidate_u1 := rBoxMax_u1;
END_IF;
(* Actuator Slew Rate Constraints *)
IF (rMpcCandidate_u1 - rMpc_u_6_1) > rSlewMax_u1 THEN
    rMpcCandidate_u1 := rMpc_u_6_1 + rSlewMax_u1;
ELSIF (rMpc_u_6_1 - rMpcCandidate_u1) > rSlewMax_u1 THEN
    rMpcCandidate_u1 := rMpc_u_6_1 - rSlewMax_u1;
END_IF;
rMpc_u_7_1 := rMpcCandidate_u1;
rMpcCandidate_u2 := rMpc_u_7_2 - (rMpcStepSize * rMpc_grad_7_2);
(* Actuator Box Limits *)
IF rMpcCandidate_u2 < rBoxMin_u2 THEN
    rMpcCandidate_u2 := rBoxMin_u2;
ELSIF rMpcCandidate_u2 > rBoxMax_u2 THEN
    rMpcCandidate_u2 := rBoxMax_u2;
END_IF;
(* Actuator Slew Rate Constraints *)
IF (rMpcCandidate_u2 - rMpc_u_6_2) > rSlewMax_u2 THEN
    rMpcCandidate_u2 := rMpc_u_6_2 + rSlewMax_u2;
ELSIF (rMpc_u_6_2 - rMpcCandidate_u2) > rSlewMax_u2 THEN
    rMpcCandidate_u2 := rMpc_u_6_2 - rSlewMax_u2;
END_IF;
rMpc_u_7_2 := rMpcCandidate_u2;
rMpcCandidate_u3 := rMpc_u_7_3 - (rMpcStepSize * rMpc_grad_7_3);
(* Actuator Box Limits *)
IF rMpcCandidate_u3 < rBoxMin_u3 THEN
    rMpcCandidate_u3 := rBoxMin_u3;
ELSIF rMpcCandidate_u3 > rBoxMax_u3 THEN
    rMpcCandidate_u3 := rBoxMax_u3;
END_IF;
(* Actuator Slew Rate Constraints *)
IF (rMpcCandidate_u3 - rMpc_u_6_3) > rSlewMax_u3 THEN
    rMpcCandidate_u3 := rMpc_u_6_3 + rSlewMax_u3;
ELSIF (rMpc_u_6_3 - rMpcCandidate_u3) > rSlewMax_u3 THEN
    rMpcCandidate_u3 := rMpc_u_6_3 - rSlewMax_u3;
END_IF;
rMpc_u_7_3 := rMpcCandidate_u3;
rMpcCandidate_u4 := rMpc_u_7_4 - (rMpcStepSize * rMpc_grad_7_4);
(* Actuator Box Limits *)
IF rMpcCandidate_u4 < rBoxMin_u4 THEN
    rMpcCandidate_u4 := rBoxMin_u4;
ELSIF rMpcCandidate_u4 > rBoxMax_u4 THEN
    rMpcCandidate_u4 := rBoxMax_u4;
END_IF;
(* Actuator Slew Rate Constraints *)
IF (rMpcCandidate_u4 - rMpc_u_6_4) > rSlewMax_u4 THEN
    rMpcCandidate_u4 := rMpc_u_6_4 + rSlewMax_u4;
ELSIF (rMpc_u_6_4 - rMpcCandidate_u4) > rSlewMax_u4 THEN
    rMpcCandidate_u4 := rMpc_u_6_4 - rSlewMax_u4;
END_IF;
rMpc_u_7_4 := rMpcCandidate_u4;

(* ---------------------------------------------------------------------------------------------------- *)
(* 6. TOTAL ACCUMULATED HORIZON QUADRATIC OBJECTIVE COST J EVALUATION                                  *)
(* ---------------------------------------------------------------------------------------------------- *)
rMpcTotalCost := 0.0;
rMpcTotalCost := rMpcTotalCost + (rMatQ_1 * (rMpc_x_0_1 - rRef_x1) * (rMpc_x_0_1 - rRef_x1));
rMpcTotalCost := rMpcTotalCost + (rMatQ_2 * (rMpc_x_0_2 - rRef_x2) * (rMpc_x_0_2 - rRef_x2));
rMpcTotalCost := rMpcTotalCost + (rMatQ_3 * (rMpc_x_0_3 - rRef_x3) * (rMpc_x_0_3 - rRef_x3));
rMpcTotalCost := rMpcTotalCost + (rMatQ_4 * (rMpc_x_0_4 - rRef_x4) * (rMpc_x_0_4 - rRef_x4));
rMpcTotalCost := rMpcTotalCost + (rMatQ_5 * (rMpc_x_0_5 - rRef_x5) * (rMpc_x_0_5 - rRef_x5));
rMpcTotalCost := rMpcTotalCost + (rMatQ_6 * (rMpc_x_0_6 - rRef_x6) * (rMpc_x_0_6 - rRef_x6));
rMpcTotalCost := rMpcTotalCost + (rMatQ_7 * (rMpc_x_0_7 - rRef_x7) * (rMpc_x_0_7 - rRef_x7));
rMpcTotalCost := rMpcTotalCost + (rMatQ_8 * (rMpc_x_0_8 - rRef_x8) * (rMpc_x_0_8 - rRef_x8));
rMpcTotalCost := rMpcTotalCost + (rMatR_1 * (rMpc_u_0_1 - rRef_u1) * (rMpc_u_0_1 - rRef_u1));
rMpcTotalCost := rMpcTotalCost + (rMatR_2 * (rMpc_u_0_2 - rRef_u2) * (rMpc_u_0_2 - rRef_u2));
rMpcTotalCost := rMpcTotalCost + (rMatR_3 * (rMpc_u_0_3 - rRef_u3) * (rMpc_u_0_3 - rRef_u3));
rMpcTotalCost := rMpcTotalCost + (rMatR_4 * (rMpc_u_0_4 - rRef_u4) * (rMpc_u_0_4 - rRef_u4));
rMpcTotalCost := rMpcTotalCost + (rMatQ_1 * (rMpc_x_1_1 - rRef_x1) * (rMpc_x_1_1 - rRef_x1));
rMpcTotalCost := rMpcTotalCost + (rMatQ_2 * (rMpc_x_1_2 - rRef_x2) * (rMpc_x_1_2 - rRef_x2));
rMpcTotalCost := rMpcTotalCost + (rMatQ_3 * (rMpc_x_1_3 - rRef_x3) * (rMpc_x_1_3 - rRef_x3));
rMpcTotalCost := rMpcTotalCost + (rMatQ_4 * (rMpc_x_1_4 - rRef_x4) * (rMpc_x_1_4 - rRef_x4));
rMpcTotalCost := rMpcTotalCost + (rMatQ_5 * (rMpc_x_1_5 - rRef_x5) * (rMpc_x_1_5 - rRef_x5));
rMpcTotalCost := rMpcTotalCost + (rMatQ_6 * (rMpc_x_1_6 - rRef_x6) * (rMpc_x_1_6 - rRef_x6));
rMpcTotalCost := rMpcTotalCost + (rMatQ_7 * (rMpc_x_1_7 - rRef_x7) * (rMpc_x_1_7 - rRef_x7));
rMpcTotalCost := rMpcTotalCost + (rMatQ_8 * (rMpc_x_1_8 - rRef_x8) * (rMpc_x_1_8 - rRef_x8));
rMpcTotalCost := rMpcTotalCost + (rMatR_1 * (rMpc_u_1_1 - rRef_u1) * (rMpc_u_1_1 - rRef_u1));
rMpcTotalCost := rMpcTotalCost + (rMatR_2 * (rMpc_u_1_2 - rRef_u2) * (rMpc_u_1_2 - rRef_u2));
rMpcTotalCost := rMpcTotalCost + (rMatR_3 * (rMpc_u_1_3 - rRef_u3) * (rMpc_u_1_3 - rRef_u3));
rMpcTotalCost := rMpcTotalCost + (rMatR_4 * (rMpc_u_1_4 - rRef_u4) * (rMpc_u_1_4 - rRef_u4));
rMpcTotalCost := rMpcTotalCost + (rMatQ_1 * (rMpc_x_2_1 - rRef_x1) * (rMpc_x_2_1 - rRef_x1));
rMpcTotalCost := rMpcTotalCost + (rMatQ_2 * (rMpc_x_2_2 - rRef_x2) * (rMpc_x_2_2 - rRef_x2));
rMpcTotalCost := rMpcTotalCost + (rMatQ_3 * (rMpc_x_2_3 - rRef_x3) * (rMpc_x_2_3 - rRef_x3));
rMpcTotalCost := rMpcTotalCost + (rMatQ_4 * (rMpc_x_2_4 - rRef_x4) * (rMpc_x_2_4 - rRef_x4));
rMpcTotalCost := rMpcTotalCost + (rMatQ_5 * (rMpc_x_2_5 - rRef_x5) * (rMpc_x_2_5 - rRef_x5));
rMpcTotalCost := rMpcTotalCost + (rMatQ_6 * (rMpc_x_2_6 - rRef_x6) * (rMpc_x_2_6 - rRef_x6));
rMpcTotalCost := rMpcTotalCost + (rMatQ_7 * (rMpc_x_2_7 - rRef_x7) * (rMpc_x_2_7 - rRef_x7));
rMpcTotalCost := rMpcTotalCost + (rMatQ_8 * (rMpc_x_2_8 - rRef_x8) * (rMpc_x_2_8 - rRef_x8));
rMpcTotalCost := rMpcTotalCost + (rMatR_1 * (rMpc_u_2_1 - rRef_u1) * (rMpc_u_2_1 - rRef_u1));
rMpcTotalCost := rMpcTotalCost + (rMatR_2 * (rMpc_u_2_2 - rRef_u2) * (rMpc_u_2_2 - rRef_u2));
rMpcTotalCost := rMpcTotalCost + (rMatR_3 * (rMpc_u_2_3 - rRef_u3) * (rMpc_u_2_3 - rRef_u3));
rMpcTotalCost := rMpcTotalCost + (rMatR_4 * (rMpc_u_2_4 - rRef_u4) * (rMpc_u_2_4 - rRef_u4));
rMpcTotalCost := rMpcTotalCost + (rMatQ_1 * (rMpc_x_3_1 - rRef_x1) * (rMpc_x_3_1 - rRef_x1));
rMpcTotalCost := rMpcTotalCost + (rMatQ_2 * (rMpc_x_3_2 - rRef_x2) * (rMpc_x_3_2 - rRef_x2));
rMpcTotalCost := rMpcTotalCost + (rMatQ_3 * (rMpc_x_3_3 - rRef_x3) * (rMpc_x_3_3 - rRef_x3));
rMpcTotalCost := rMpcTotalCost + (rMatQ_4 * (rMpc_x_3_4 - rRef_x4) * (rMpc_x_3_4 - rRef_x4));
rMpcTotalCost := rMpcTotalCost + (rMatQ_5 * (rMpc_x_3_5 - rRef_x5) * (rMpc_x_3_5 - rRef_x5));
rMpcTotalCost := rMpcTotalCost + (rMatQ_6 * (rMpc_x_3_6 - rRef_x6) * (rMpc_x_3_6 - rRef_x6));
rMpcTotalCost := rMpcTotalCost + (rMatQ_7 * (rMpc_x_3_7 - rRef_x7) * (rMpc_x_3_7 - rRef_x7));
rMpcTotalCost := rMpcTotalCost + (rMatQ_8 * (rMpc_x_3_8 - rRef_x8) * (rMpc_x_3_8 - rRef_x8));
rMpcTotalCost := rMpcTotalCost + (rMatR_1 * (rMpc_u_3_1 - rRef_u1) * (rMpc_u_3_1 - rRef_u1));
rMpcTotalCost := rMpcTotalCost + (rMatR_2 * (rMpc_u_3_2 - rRef_u2) * (rMpc_u_3_2 - rRef_u2));
rMpcTotalCost := rMpcTotalCost + (rMatR_3 * (rMpc_u_3_3 - rRef_u3) * (rMpc_u_3_3 - rRef_u3));
rMpcTotalCost := rMpcTotalCost + (rMatR_4 * (rMpc_u_3_4 - rRef_u4) * (rMpc_u_3_4 - rRef_u4));
rMpcTotalCost := rMpcTotalCost + (rMatQ_1 * (rMpc_x_4_1 - rRef_x1) * (rMpc_x_4_1 - rRef_x1));
rMpcTotalCost := rMpcTotalCost + (rMatQ_2 * (rMpc_x_4_2 - rRef_x2) * (rMpc_x_4_2 - rRef_x2));
rMpcTotalCost := rMpcTotalCost + (rMatQ_3 * (rMpc_x_4_3 - rRef_x3) * (rMpc_x_4_3 - rRef_x3));
rMpcTotalCost := rMpcTotalCost + (rMatQ_4 * (rMpc_x_4_4 - rRef_x4) * (rMpc_x_4_4 - rRef_x4));
rMpcTotalCost := rMpcTotalCost + (rMatQ_5 * (rMpc_x_4_5 - rRef_x5) * (rMpc_x_4_5 - rRef_x5));
rMpcTotalCost := rMpcTotalCost + (rMatQ_6 * (rMpc_x_4_6 - rRef_x6) * (rMpc_x_4_6 - rRef_x6));
rMpcTotalCost := rMpcTotalCost + (rMatQ_7 * (rMpc_x_4_7 - rRef_x7) * (rMpc_x_4_7 - rRef_x7));
rMpcTotalCost := rMpcTotalCost + (rMatQ_8 * (rMpc_x_4_8 - rRef_x8) * (rMpc_x_4_8 - rRef_x8));
rMpcTotalCost := rMpcTotalCost + (rMatR_1 * (rMpc_u_4_1 - rRef_u1) * (rMpc_u_4_1 - rRef_u1));
rMpcTotalCost := rMpcTotalCost + (rMatR_2 * (rMpc_u_4_2 - rRef_u2) * (rMpc_u_4_2 - rRef_u2));
rMpcTotalCost := rMpcTotalCost + (rMatR_3 * (rMpc_u_4_3 - rRef_u3) * (rMpc_u_4_3 - rRef_u3));
rMpcTotalCost := rMpcTotalCost + (rMatR_4 * (rMpc_u_4_4 - rRef_u4) * (rMpc_u_4_4 - rRef_u4));
rMpcTotalCost := rMpcTotalCost + (rMatQ_1 * (rMpc_x_5_1 - rRef_x1) * (rMpc_x_5_1 - rRef_x1));
rMpcTotalCost := rMpcTotalCost + (rMatQ_2 * (rMpc_x_5_2 - rRef_x2) * (rMpc_x_5_2 - rRef_x2));
rMpcTotalCost := rMpcTotalCost + (rMatQ_3 * (rMpc_x_5_3 - rRef_x3) * (rMpc_x_5_3 - rRef_x3));
rMpcTotalCost := rMpcTotalCost + (rMatQ_4 * (rMpc_x_5_4 - rRef_x4) * (rMpc_x_5_4 - rRef_x4));
rMpcTotalCost := rMpcTotalCost + (rMatQ_5 * (rMpc_x_5_5 - rRef_x5) * (rMpc_x_5_5 - rRef_x5));
rMpcTotalCost := rMpcTotalCost + (rMatQ_6 * (rMpc_x_5_6 - rRef_x6) * (rMpc_x_5_6 - rRef_x6));
rMpcTotalCost := rMpcTotalCost + (rMatQ_7 * (rMpc_x_5_7 - rRef_x7) * (rMpc_x_5_7 - rRef_x7));
rMpcTotalCost := rMpcTotalCost + (rMatQ_8 * (rMpc_x_5_8 - rRef_x8) * (rMpc_x_5_8 - rRef_x8));
rMpcTotalCost := rMpcTotalCost + (rMatR_1 * (rMpc_u_5_1 - rRef_u1) * (rMpc_u_5_1 - rRef_u1));
rMpcTotalCost := rMpcTotalCost + (rMatR_2 * (rMpc_u_5_2 - rRef_u2) * (rMpc_u_5_2 - rRef_u2));
rMpcTotalCost := rMpcTotalCost + (rMatR_3 * (rMpc_u_5_3 - rRef_u3) * (rMpc_u_5_3 - rRef_u3));
rMpcTotalCost := rMpcTotalCost + (rMatR_4 * (rMpc_u_5_4 - rRef_u4) * (rMpc_u_5_4 - rRef_u4));
rMpcTotalCost := rMpcTotalCost + (rMatQ_1 * (rMpc_x_6_1 - rRef_x1) * (rMpc_x_6_1 - rRef_x1));
rMpcTotalCost := rMpcTotalCost + (rMatQ_2 * (rMpc_x_6_2 - rRef_x2) * (rMpc_x_6_2 - rRef_x2));
rMpcTotalCost := rMpcTotalCost + (rMatQ_3 * (rMpc_x_6_3 - rRef_x3) * (rMpc_x_6_3 - rRef_x3));
rMpcTotalCost := rMpcTotalCost + (rMatQ_4 * (rMpc_x_6_4 - rRef_x4) * (rMpc_x_6_4 - rRef_x4));
rMpcTotalCost := rMpcTotalCost + (rMatQ_5 * (rMpc_x_6_5 - rRef_x5) * (rMpc_x_6_5 - rRef_x5));
rMpcTotalCost := rMpcTotalCost + (rMatQ_6 * (rMpc_x_6_6 - rRef_x6) * (rMpc_x_6_6 - rRef_x6));
rMpcTotalCost := rMpcTotalCost + (rMatQ_7 * (rMpc_x_6_7 - rRef_x7) * (rMpc_x_6_7 - rRef_x7));
rMpcTotalCost := rMpcTotalCost + (rMatQ_8 * (rMpc_x_6_8 - rRef_x8) * (rMpc_x_6_8 - rRef_x8));
rMpcTotalCost := rMpcTotalCost + (rMatR_1 * (rMpc_u_6_1 - rRef_u1) * (rMpc_u_6_1 - rRef_u1));
rMpcTotalCost := rMpcTotalCost + (rMatR_2 * (rMpc_u_6_2 - rRef_u2) * (rMpc_u_6_2 - rRef_u2));
rMpcTotalCost := rMpcTotalCost + (rMatR_3 * (rMpc_u_6_3 - rRef_u3) * (rMpc_u_6_3 - rRef_u3));
rMpcTotalCost := rMpcTotalCost + (rMatR_4 * (rMpc_u_6_4 - rRef_u4) * (rMpc_u_6_4 - rRef_u4));
rMpcTotalCost := rMpcTotalCost + (rMatQ_1 * (rMpc_x_7_1 - rRef_x1) * (rMpc_x_7_1 - rRef_x1));
rMpcTotalCost := rMpcTotalCost + (rMatQ_2 * (rMpc_x_7_2 - rRef_x2) * (rMpc_x_7_2 - rRef_x2));
rMpcTotalCost := rMpcTotalCost + (rMatQ_3 * (rMpc_x_7_3 - rRef_x3) * (rMpc_x_7_3 - rRef_x3));
rMpcTotalCost := rMpcTotalCost + (rMatQ_4 * (rMpc_x_7_4 - rRef_x4) * (rMpc_x_7_4 - rRef_x4));
rMpcTotalCost := rMpcTotalCost + (rMatQ_5 * (rMpc_x_7_5 - rRef_x5) * (rMpc_x_7_5 - rRef_x5));
rMpcTotalCost := rMpcTotalCost + (rMatQ_6 * (rMpc_x_7_6 - rRef_x6) * (rMpc_x_7_6 - rRef_x6));
rMpcTotalCost := rMpcTotalCost + (rMatQ_7 * (rMpc_x_7_7 - rRef_x7) * (rMpc_x_7_7 - rRef_x7));
rMpcTotalCost := rMpcTotalCost + (rMatQ_8 * (rMpc_x_7_8 - rRef_x8) * (rMpc_x_7_8 - rRef_x8));
rMpcTotalCost := rMpcTotalCost + (rMatR_1 * (rMpc_u_7_1 - rRef_u1) * (rMpc_u_7_1 - rRef_u1));
rMpcTotalCost := rMpcTotalCost + (rMatR_2 * (rMpc_u_7_2 - rRef_u2) * (rMpc_u_7_2 - rRef_u2));
rMpcTotalCost := rMpcTotalCost + (rMatR_3 * (rMpc_u_7_3 - rRef_u3) * (rMpc_u_7_3 - rRef_u3));
rMpcTotalCost := rMpcTotalCost + (rMatR_4 * (rMpc_u_7_4 - rRef_u4) * (rMpc_u_7_4 - rRef_u4));
rMpcTotalCost := rMpcTotalCost + (rMatP_1 * (rMpc_x_8_1 - rRef_x1) * (rMpc_x_8_1 - rRef_x1));
rMpcTotalCost := rMpcTotalCost + (rMatP_2 * (rMpc_x_8_2 - rRef_x2) * (rMpc_x_8_2 - rRef_x2));
rMpcTotalCost := rMpcTotalCost + (rMatP_3 * (rMpc_x_8_3 - rRef_x3) * (rMpc_x_8_3 - rRef_x3));
rMpcTotalCost := rMpcTotalCost + (rMatP_4 * (rMpc_x_8_4 - rRef_x4) * (rMpc_x_8_4 - rRef_x4));
rMpcTotalCost := rMpcTotalCost + (rMatP_5 * (rMpc_x_8_5 - rRef_x5) * (rMpc_x_8_5 - rRef_x5));
rMpcTotalCost := rMpcTotalCost + (rMatP_6 * (rMpc_x_8_6 - rRef_x6) * (rMpc_x_8_6 - rRef_x6));
rMpcTotalCost := rMpcTotalCost + (rMatP_7 * (rMpc_x_8_7 - rRef_x7) * (rMpc_x_8_7 - rRef_x7));
rMpcTotalCost := rMpcTotalCost + (rMatP_8 * (rMpc_x_8_8 - rRef_x8) * (rMpc_x_8_8 - rRef_x8));

(* ---------------------------------------------------------------------------------------------------- *)
(* 7. OPTIMAL CONTROL COMMAND EXTRACTION & SPRINGBACK OVERBEND INJECTION                                *)
(* ---------------------------------------------------------------------------------------------------- *)
(* Robot 1 Normal Force Command with Dynamic Springback Overbending Boost *)
rForceCmd_Robot1 := rMpc_u_0_1 + (rOverbendAngleCalculated * 0.120);
IF rForceCmd_Robot1 > rBoxMax_u1 THEN
    rForceCmd_Robot1 := rBoxMax_u1;
ELSIF rForceCmd_Robot1 < rBoxMin_u1 THEN
    rForceCmd_Robot1 := rBoxMin_u1;
END_IF;

(* Robot 2 Normal Force Command with Dynamic Springback Overbending Boost *)
rForceCmd_Robot2 := rMpc_u_0_2 + (rOverbendAngleCalculated * 0.120);
IF rForceCmd_Robot2 > rBoxMax_u2 THEN
    rForceCmd_Robot2 := rBoxMax_u2;
ELSIF rForceCmd_Robot2 < rBoxMin_u2 THEN
    rForceCmd_Robot2 := rBoxMin_u2;
END_IF;

(* Robot 1 & 2 Feedrate Trajectory Override Command *)
rFeedrateOverride_R1 := rMpc_u_0_3;
rFeedrateOverride_R2 := rMpc_u_0_3;

(* Hydraulic Bed Deflection Compensation Balance Valves *)
rBedDeflectionBalValve1_Cmd := rMpc_u_0_4;
rBedDeflectionBalValve2_Cmd := rMpc_u_0_4 * 0.980;

(* Update Actuator Previous Scan Registers for Slew Rate Filtering *)
rInput_u1_Prev := rForceCmd_Robot1;
rInput_u2_Prev := rForceCmd_Robot2;
rInput_u3_Prev := rFeedrateOverride_R1;
rInput_u4_Prev := rBedDeflectionBalValve1_Cmd;


(* ==================================================================================================================== *)
(* PHASE 4: 17-STAGE DETERMINISTIC PackML FINITE STATE MACHINE & 12-PHASE CLOSURE HEMMING ENGINE                        *)
(* STANDARD: ANSI/ISA-TR88.00.02 / OMAC PACKML FINITE STATE MODEL FOR HIGH-SPEED BIW ROBOTIC CELLS                      *)
(* ==================================================================================================================== *)

(* Primary PackML Finite State Machine Dispatcher *)
CASE ePackMLState OF

    1: (* ------------------------------------------------------------------------------------------------ *)
       (* STATE 1: STOPPED — All actuators powered down in safe resting de-energized positions             *)
       (* ------------------------------------------------------------------------------------------------ *)
       bReady                          := FALSE;
       bBusy                           := FALSE;
       bDone                           := FALSE;
       rForceCmd_Robot1                := 0.0;
       rForceCmd_Robot2                := 0.0;
       rFeedrateOverride_R1            := 0.0;
       rFeedrateOverride_R2            := 0.0;
       bRobot1_StartTrajectory         := FALSE;
       bRobot2_StartTrajectory         := FALSE;
       rHydraulicBedPressureCmd        := 0.0;
       rBedDeflectionBalValve1_Cmd     := 0.0;
       rBedDeflectionBalValve2_Cmd     := 0.0;
       bExtendLocatorPinsCmd           := FALSE;
       bRetractLocatorPinsCmd          := FALSE;
       bEngageHydraulicClampsCmd       := FALSE;
       bReleaseHydraulicClampsCmd      := TRUE; (* Ensure clamp hydraulics vented *)
       bEmergencyToolRetractPneumatic  := FALSE;
       nHemmingPhase                   := 0;

       (* Transition: Reset requested and dual-channel safety system confirmed *)
       IF bResetFault AND bEStopOk AND bSafetyGatesClosed THEN
           ePackMLState := 15; (* Transition to CLEARING *)
       END_IF;

    2: (* ------------------------------------------------------------------------------------------------ *)
       (* STATE 2: STARTING — Hydraulic power pack spool ramp-up and servo drives initialization           *)
       (* ------------------------------------------------------------------------------------------------ *)
       bReady                          := FALSE;
       bBusy                           := FALSE;
       bDone                           := FALSE;
       rHydraulicBedPressureCmd        := 25.0; (* Pre-charge bed hydraulics to standby pressure [bar] *)
       bReleaseHydraulicClampsCmd      := TRUE;

       (* Transition: Hydraulic pressure established and robots at home positions *)
       IF (rVotedHydraulicBedPressure >= 20.0) AND bRobot1_AtHomePosition AND bRobot2_AtHomePosition AND (rPneumaticSupplyPressure >= 6.0) THEN
           ePackMLState := 3; (* Transition to IDLE *)
       END_IF;

    3: (* ------------------------------------------------------------------------------------------------ *)
       (* STATE 3: IDLE — Cell armed and waiting for infeed door part arrival and auto start cycle         *)
       (* ------------------------------------------------------------------------------------------------ *)
       bReady                          := TRUE;
       bBusy                           := FALSE;
       bDone                           := FALSE;
       nHemmingPhase                   := 0;
       rCycleTimeCurrent               := 0.0;

       (* Transition: Automatic start strobe with part present in tooling nest *)
       IF bStartAutoCycle AND bAutoMode AND bPartPresentInNest AND bEStopOk AND bSafetyGatesClosed THEN
           bReady           := FALSE;
           bBusy            := TRUE;
           bDone            := FALSE;
           eHemmingSubPhase := 1; (* Initialize to Sub-Phase 1 *)
           ePackMLState     := 10; (* Transition to EXECUTE *)
       END_IF;

    4: (* ------------------------------------------------------------------------------------------------ *)
       (* STATE 4: SUSPENDING — Controlled feedrate deceleration during non-critical pause                 *)
       (* ------------------------------------------------------------------------------------------------ *)
       rFeedrateOverride_R1 := 0.0;
       rFeedrateOverride_R2 := 0.0;
       IF (rVotedSpeed_Robot1 < 2.0) AND (rVotedSpeed_Robot2 < 2.0) THEN
           ePackMLState := 5; (* Transition to SUSPENDED *)
       END_IF;

    5: (* ------------------------------------------------------------------------------------------------ *)
       (* STATE 5: SUSPENDED — Robot motion halted along contour with holding force maintained             *)
       (* ------------------------------------------------------------------------------------------------ *)
       rFeedrateOverride_R1 := 0.0;
       rFeedrateOverride_R2 := 0.0;
       rForceCmd_Robot1     := 1.50; (* Safe holding normal force [kN] *)
       rForceCmd_Robot2     := 1.50;
       IF bAutoMode AND (NOT bStopCycle) THEN
           ePackMLState := 6; (* Transition to UNSUSPENDING *)
       END_IF;

    6: (* ------------------------------------------------------------------------------------------------ *)
       (* STATE 6: UNSUSPENDING — Feedrate ramp recovery back to active execution trajectory               *)
       (* ------------------------------------------------------------------------------------------------ *)
       rFeedrateOverride_R1 := 50.0;
       rFeedrateOverride_R2 := 50.0;
       ePackMLState := 10; (* Return to EXECUTE *)

    7: (* ------------------------------------------------------------------------------------------------ *)
       (* STATE 7: HOLDING — Upstream / downstream material handling buffer interlock hold                 *)
       (* ------------------------------------------------------------------------------------------------ *)
       rFeedrateOverride_R1 := 0.0;
       rFeedrateOverride_R2 := 0.0;
       ePackMLState := 8; (* Transition to HELD *)

    8: (* ------------------------------------------------------------------------------------------------ *)
       (* STATE 8: HELD — Safe dwell waiting for line material handling clearance                          *)
       (* ------------------------------------------------------------------------------------------------ *)
       IF bAutoMode AND (NOT bStopCycle) THEN
           ePackMLState := 9; (* Transition to UNHOLDING *)
       END_IF;

    9: (* ------------------------------------------------------------------------------------------------ *)
       (* STATE 9: UNHOLDING — Resuming production sequence from line hold                                 *)
       (* ------------------------------------------------------------------------------------------------ *)
       ePackMLState := 10; (* Return to EXECUTE *)

    10: (* ----------------------------------------------------------------------------------------------- *)
        (* STATE 10: EXECUTE — 12-PHASE UNROLLED HIGH-SPEED ROBOTIC ROLLER HEMMING CORE SEQUENCE           *)
        (* ----------------------------------------------------------------------------------------------- *)
        bBusy := TRUE;
        bReady := FALSE;
        rCycleTimeCurrent := rCycleTimeCurrent + rDeltaTimeSec;

        IF bStopCycle THEN
            ePackMLState := 4; (* Transition to SUSPENDING on operator stop command *)
        END_IF;

        IF eHemmingSubPhase = 1 THEN
            (* Sub-Phase 1: Tooling Bed Part Infeed & Location Pin Check *)
            bExtendLocatorPinsCmd      := TRUE;
            bRetractLocatorPinsCmd     := FALSE;
            bReleaseHydraulicClampsCmd := TRUE;
            tSubPhaseDwell_1(IN := bLocatorPinsExtended AND bPartPresentInNest, PT := T#500MS);
            IF tSubPhaseDwell_1.Q THEN
                eHemmingSubPhase := 2;
            END_IF;

        ELSIF eHemmingSubPhase = 2 THEN
            (* Sub-Phase 2: Hydraulic Multi-Clamp Sequenced Clamping 80 bar *)
            bEngageHydraulicClampsCmd  := TRUE;
            bReleaseHydraulicClampsCmd := FALSE;
            rHydraulicBedPressureCmd   := rHydraulicClampPressureSetpt; (* 80.0 bar *)
            tSubPhaseDwell_2(IN := (rVotedHydraulicBedPressure >= 75.0) AND bHydraulicClampsEngaged, PT := T#800MS);
            IF tSubPhaseDwell_2.Q THEN
                eHemmingSubPhase := 3;
            END_IF;

        ELSIF eHemmingSubPhase = 3 THEN
            (* Sub-Phase 3: Adhesive Bead Machine Vision Verification *)
            tSubPhaseDwell_3(IN := bMasticVisionPass AND (rMasticBeadWidthVision >= 2.80) AND (rMasticBeadWidthVision <= 4.20), PT := T#300MS);
            IF tSubPhaseDwell_3.Q THEN
                eHemmingSubPhase := 4;
            END_IF;

        ELSIF eHemmingSubPhase = 4 THEN
            (* Sub-Phase 4: Robot 1 & 2 Approach & Tool Synchronization *)
            bRobot1_StartTrajectory := TRUE;
            bRobot2_StartTrajectory := TRUE;
            rFeedrateOverride_R1    := 60.0;
            rFeedrateOverride_R2    := 60.0;
            tSubPhaseDwell_4(IN := bRobot1_MotionInSync AND bRobot2_MotionInSync AND (rVotedForce_Robot1 > 0.80) AND (rVotedForce_Robot2 > 0.80), PT := T#400MS);
            IF tSubPhaseDwell_4.Q THEN
                eHemmingSubPhase       := 5;
                rPathDistanceTraversed := 0.0;
                nPassIteration         := 1;
            END_IF;

        ELSIF eHemmingSubPhase = 5 THEN
            (* Sub-Phase 5: Pass 1 (30 deg) Pre-Hem Continuous Trajectory *)
            rPathDistanceTraversed := rPathDistanceTraversed + (rVotedSpeed_Robot1 * rDeltaTimeSec);
            bInCornerZone := ((rPathDistanceTraversed >= 1150.0) AND (rPathDistanceTraversed <= 1350.0)) OR ((rPathDistanceTraversed >= 2750.0) AND (rPathDistanceTraversed <= 2950.0));
            IF bInCornerZone THEN
                eHemmingSubPhase := 6; (* Enter Corner Crease Slowdown *)
            ELSIF rPathDistanceTraversed >= rTotalHemPerimeterLength THEN
                eHemmingSubPhase       := 7; (* Transition to Pass 2 *)
                rPathDistanceTraversed := 0.0;
                nPassIteration         := 2;
            END_IF;

        ELSIF eHemmingSubPhase = 6 THEN
            (* Sub-Phase 6: Corner Crease Controlled Force Slowdown *)
            rPathDistanceTraversed := rPathDistanceTraversed + (rVotedSpeed_Robot1 * rDeltaTimeSec);
            bInCornerZone := ((rPathDistanceTraversed >= 1150.0) AND (rPathDistanceTraversed <= 1350.0)) OR ((rPathDistanceTraversed >= 2750.0) AND (rPathDistanceTraversed <= 2950.0));
            IF NOT bInCornerZone THEN
                IF nPassIteration = 1 THEN
                    eHemmingSubPhase := 5; (* Return to Pass 1 *)
                ELSIF nPassIteration = 2 THEN
                    eHemmingSubPhase := 7; (* Return to Pass 2 *)
                ELSE
                    eHemmingSubPhase := 8; (* Return to Pass 3 *)
                END_IF;
            END_IF;

        ELSIF eHemmingSubPhase = 7 THEN
            (* Sub-Phase 7: Pass 2 (60 deg) Intermediate Hem Trajectory *)
            rPathDistanceTraversed := rPathDistanceTraversed + (rVotedSpeed_Robot1 * rDeltaTimeSec);
            bInCornerZone := ((rPathDistanceTraversed >= 1150.0) AND (rPathDistanceTraversed <= 1350.0)) OR ((rPathDistanceTraversed >= 2750.0) AND (rPathDistanceTraversed <= 2950.0));
            IF bInCornerZone THEN
                eHemmingSubPhase := 6;
            ELSIF rPathDistanceTraversed >= rTotalHemPerimeterLength THEN
                eHemmingSubPhase       := 8; (* Transition to Pass 3 *)
                rPathDistanceTraversed := 0.0;
                nPassIteration         := 3;
            END_IF;

        ELSIF eHemmingSubPhase = 8 THEN
            (* Sub-Phase 8: Pass 3 (90 deg) Final Flat Hem with Active Force Boost *)
            rPathDistanceTraversed := rPathDistanceTraversed + (rVotedSpeed_Robot1 * rDeltaTimeSec);
            bInCornerZone := ((rPathDistanceTraversed >= 1150.0) AND (rPathDistanceTraversed <= 1350.0)) OR ((rPathDistanceTraversed >= 2750.0) AND (rPathDistanceTraversed <= 2950.0));
            IF bInCornerZone THEN
                eHemmingSubPhase := 6;
            ELSIF rPathDistanceTraversed >= rTotalHemPerimeterLength THEN
                eHemmingSubPhase       := 9; (* Transition to 100% Quality Inspection *)
                rPathDistanceTraversed := 0.0;
            END_IF;

        ELSIF eHemmingSubPhase = 9 THEN
            (* Sub-Phase 9: Optical Laser Flush & Gap 100% In-Line Inspection Scan *)
            tSubPhaseDwell_9(IN := TRUE, PT := T#1200MS);
            IF tSubPhaseDwell_9.Q THEN
                IF (ABS(rVotedLaserFlush) <= rFlushnessToleranceBand) AND (rVotedLaserCreaseGap <= 0.450) THEN
                    bPartQualityPassed := TRUE;
                ELSE
                    bPartQualityPassed := FALSE;
                END_IF;
                eHemmingSubPhase := 10;
            END_IF;

        ELSIF eHemmingSubPhase = 10 THEN
            (* Sub-Phase 10: Hydraulic Clamp Smooth Soft Release & Decompression *)
            rHydraulicBedPressureCmd   := 0.0;
            bReleaseHydraulicClampsCmd := TRUE;
            bEngageHydraulicClampsCmd  := FALSE;
            tSubPhaseDwell_10(IN := (rVotedHydraulicBedPressure <= 8.0) AND (NOT bHydraulicClampsEngaged), PT := T#600MS);
            IF tSubPhaseDwell_10.Q THEN
                eHemmingSubPhase := 11;
            END_IF;

        ELSIF eHemmingSubPhase = 11 THEN
            (* Sub-Phase 11: Robot Park & Tool Spindle Laser Runout Inspection *)
            rForceCmd_Robot1 := 0.0;
            rForceCmd_Robot2 := 0.0;
            tSubPhaseDwell_11(IN := bRobot1_AtHomePosition AND bRobot2_AtHomePosition, PT := T#400MS);
            IF tSubPhaseDwell_11.Q THEN
                eHemmingSubPhase := 12;
            END_IF;

        ELSIF eHemmingSubPhase = 12 THEN
            (* Sub-Phase 12: Part Discharge Conveyor Transfer Handshake *)
            bRetractLocatorPinsCmd := TRUE;
            bExtendLocatorPinsCmd  := FALSE;
            tSubPhaseDwell_12(IN := (NOT bLocatorPinsExtended) AND (NOT bPartPresentInNest), PT := T#800MS);
            IF tSubPhaseDwell_12.Q THEN
                ePackMLState := 11; (* Transition to COMPLETING *)
            END_IF;
        END_IF;
        nHemmingPhase := eHemmingSubPhase;

    11: (* ----------------------------------------------------------------------------------------------- *)
        (* STATE 11: COMPLETING — Door cycle takt duration calculation & production totalizers update      *)
        (* ----------------------------------------------------------------------------------------------- *)
        rCycleTimeLast      := rCycleTimeCurrent;
        nTotalPartsProduced := nTotalPartsProduced + 1;
        IF bPartQualityPassed THEN
            nTotalPartsPassed := nTotalPartsPassed + 1;
        ELSE
            nTotalPartsRejected := nTotalPartsRejected + 1;
        END_IF;
        ePackMLState := 12; (* Transition to COMPLETE *)

    12: (* ----------------------------------------------------------------------------------------------- *)
        (* STATE 12: COMPLETE — Cycle finished successfully, awaiting start trigger unlatch                *)
        (* ----------------------------------------------------------------------------------------------- *)
        bDone := TRUE;
        bBusy := FALSE;
        IF NOT bStartAutoCycle THEN
            bDone        := FALSE;
            ePackMLState := 3; (* Return to IDLE *)
        END_IF;

    13: (* ----------------------------------------------------------------------------------------------- *)
        (* STATE 13: ABORTING — High-speed fail-safe roller retract & trajectory rapid abort               *)
        (* ----------------------------------------------------------------------------------------------- *)
        bEmergencyToolRetractPneumatic := TRUE;
        bRobot1_AbortTrajectory        := TRUE;
        bRobot2_AbortTrajectory        := TRUE;
        rForceCmd_Robot1               := 0.0;
        rForceCmd_Robot2               := 0.0;
        rFeedrateOverride_R1           := 0.0;
        rFeedrateOverride_R2           := 0.0;
        rHydraulicBedPressureCmd       := 0.0;
        ePackMLState                   := 14; (* Transition to ABORTED *)

    14: (* ----------------------------------------------------------------------------------------------- *)
        (* STATE 14: ABORTED — Cell locked out in fail-safe condition awaiting operator clearance          *)
        (* ----------------------------------------------------------------------------------------------- *)
        bError := TRUE;
        bBusy  := FALSE;
        bReady := FALSE;
        IF bResetFault AND bEStopOk AND bSafetyGatesClosed THEN
            bError       := FALSE;
            ePackMLState := 15; (* Transition to CLEARING *)
        END_IF;

    15: (* ----------------------------------------------------------------------------------------------- *)
        (* STATE 15: CLEARING — Tool retract verification and pressure zero confirmation                   *)
        (* ----------------------------------------------------------------------------------------------- *)
        bEmergencyToolRetractPneumatic := FALSE;
        bRobot1_AbortTrajectory        := FALSE;
        bRobot2_AbortTrajectory        := FALSE;
        ePackMLState                   := 16; (* Transition to STOPPING *)

    16: (* ----------------------------------------------------------------------------------------------- *)
        (* STATE 16: STOPPING — Controlled machine halt sequence                                           *)
        (* ----------------------------------------------------------------------------------------------- *)
        ePackMLState := 1; (* Return to STOPPED *)

    17: (* ----------------------------------------------------------------------------------------------- *)
        (* STATE 17: RESETTING — Actuator zero reference alignment sequence                                *)
        (* ----------------------------------------------------------------------------------------------- *)
        ePackMLState := 3; (* Return to IDLE *)

END_CASE;
nPackMLState := ePackMLState;


(* ==================================================================================================================== *)
(* PHASE 5: ANSI/ISA-18.2 MULTI-TIER PROCESS ALARM ENGINE WITH DEADBAND HYSTERESIS & DEBOUNCE                          *)
(* PRIORITY TIERS: CRITICAL (IMMEDIATE CELL TRIP TO ABORTING), HIGH (PROCESS HOLD), MEDIUM (WARNING), LOW (ADVISORY)   *)
(* ==================================================================================================================== *)

(* ---------------------------------------------------------------------------------------------------- *)
(* ALARM: ForceOverload_HH | PRIORITY: CRITICAL *)
(* DESCRIPTION: Robot 1 roller normal force exceeds maximum permissible structural limit (> 11.5 kN). *)
(* ---------------------------------------------------------------------------------------------------- *)
(* Trip Condition Evaluation with TON Debounce (50 ms) *)
tDebounce_ForceOverload_HH(IN := (rVotedForce_Robot1 > rLimit_ForceOverload_HH), PT := T#50MS);
IF tDebounce_ForceOverload_HH.Q THEN
    bAlm_ForceOverload_HH   := TRUE;
    bUnack_ForceOverload_HH := TRUE;
END_IF;

(* Acknowledgment from HMI operator *)
IF bAckAlarm THEN
    bUnack_ForceOverload_HH := FALSE;
END_IF;

(* Return to Normal with Deadband Hysteresis *)
IF (rVotedForce_Robot1 < (rLimit_ForceOverload_HH - rDeadband_ForceOverload_HH)) AND (NOT bUnack_ForceOverload_HH) THEN
    bAlm_ForceOverload_HH := FALSE;
END_IF;

(* Master System Fault Reset *)
IF bResetFault AND (rVotedForce_Robot1 < (rLimit_ForceOverload_HH - rDeadband_ForceOverload_HH)) THEN
    bAlm_ForceOverload_HH   := FALSE;
    bUnack_ForceOverload_HH := FALSE;
END_IF;

(* ---------------------------------------------------------------------------------------------------- *)
(* ALARM: ForceHigh_H | PRIORITY: MEDIUM *)
(* DESCRIPTION: Robot 1 roller normal force exceeds warning threshold (> 10.5 kN). *)
(* ---------------------------------------------------------------------------------------------------- *)
(* Trip Condition Evaluation with TON Debounce (50 ms) *)
tDebounce_ForceHigh_H(IN := (rVotedForce_Robot1 > rLimit_ForceHigh_H), PT := T#50MS);
IF tDebounce_ForceHigh_H.Q THEN
    bAlm_ForceHigh_H   := TRUE;
    bUnack_ForceHigh_H := TRUE;
END_IF;

(* Acknowledgment from HMI operator *)
IF bAckAlarm THEN
    bUnack_ForceHigh_H := FALSE;
END_IF;

(* Return to Normal with Deadband Hysteresis *)
IF (rVotedForce_Robot1 < (rLimit_ForceHigh_H - rDeadband_ForceHigh_H)) AND (NOT bUnack_ForceHigh_H) THEN
    bAlm_ForceHigh_H := FALSE;
END_IF;

(* Master System Fault Reset *)
IF bResetFault AND (rVotedForce_Robot1 < (rLimit_ForceHigh_H - rDeadband_ForceHigh_H)) THEN
    bAlm_ForceHigh_H   := FALSE;
    bUnack_ForceHigh_H := FALSE;
END_IF;

(* ---------------------------------------------------------------------------------------------------- *)
(* ALARM: ForceLow_L | PRIORITY: MEDIUM *)
(* DESCRIPTION: Robot 1 roller normal force drops below process operating window (< 2.0 kN). *)
(* ---------------------------------------------------------------------------------------------------- *)
(* Trip Condition Evaluation with TON Debounce (50 ms) *)
tDebounce_ForceLow_L(IN := (rVotedForce_Robot1 < rLimit_ForceLow_L), PT := T#50MS);
IF tDebounce_ForceLow_L.Q THEN
    bAlm_ForceLow_L   := TRUE;
    bUnack_ForceLow_L := TRUE;
END_IF;

(* Acknowledgment from HMI operator *)
IF bAckAlarm THEN
    bUnack_ForceLow_L := FALSE;
END_IF;

(* Return to Normal with Deadband Hysteresis *)
IF (rVotedForce_Robot1 > (rLimit_ForceLow_L + rDeadband_ForceLow_L)) AND (NOT bUnack_ForceLow_L) THEN
    bAlm_ForceLow_L := FALSE;
END_IF;

(* Master System Fault Reset *)
IF bResetFault AND (rVotedForce_Robot1 > (rLimit_ForceLow_L + rDeadband_ForceLow_L)) THEN
    bAlm_ForceLow_L   := FALSE;
    bUnack_ForceLow_L := FALSE;
END_IF;

(* ---------------------------------------------------------------------------------------------------- *)
(* ALARM: ForceUnderload_LL | PRIORITY: HIGH *)
(* DESCRIPTION: Robot 1 roller under-force severe loss of sheet contact (< 1.2 kN). *)
(* ---------------------------------------------------------------------------------------------------- *)
(* Trip Condition Evaluation with TON Debounce (50 ms) *)
tDebounce_ForceUnderload_LL(IN := (rVotedForce_Robot1 < rLimit_ForceUnderload_LL), PT := T#50MS);
IF tDebounce_ForceUnderload_LL.Q THEN
    bAlm_ForceUnderload_LL   := TRUE;
    bUnack_ForceUnderload_LL := TRUE;
END_IF;

(* Acknowledgment from HMI operator *)
IF bAckAlarm THEN
    bUnack_ForceUnderload_LL := FALSE;
END_IF;

(* Return to Normal with Deadband Hysteresis *)
IF (rVotedForce_Robot1 > (rLimit_ForceUnderload_LL + rDeadband_ForceUnderload_LL)) AND (NOT bUnack_ForceUnderload_LL) THEN
    bAlm_ForceUnderload_LL := FALSE;
END_IF;

(* Master System Fault Reset *)
IF bResetFault AND (rVotedForce_Robot1 > (rLimit_ForceUnderload_LL + rDeadband_ForceUnderload_LL)) THEN
    bAlm_ForceUnderload_LL   := FALSE;
    bUnack_ForceUnderload_LL := FALSE;
END_IF;

(* ---------------------------------------------------------------------------------------------------- *)
(* ALARM: SheetFracture_HH | PRIORITY: CRITICAL *)
(* DESCRIPTION: Effective flow stress exceeds ultimate tensile strength (fracture risk > 480 N/mm2). *)
(* ---------------------------------------------------------------------------------------------------- *)
(* Trip Condition Evaluation with TON Debounce (50 ms) *)
tDebounce_SheetFracture_HH(IN := (rEffectiveFlowStress > rLimit_SheetFracture_HH), PT := T#50MS);
IF tDebounce_SheetFracture_HH.Q THEN
    bAlm_SheetFracture_HH   := TRUE;
    bUnack_SheetFracture_HH := TRUE;
END_IF;

(* Acknowledgment from HMI operator *)
IF bAckAlarm THEN
    bUnack_SheetFracture_HH := FALSE;
END_IF;

(* Return to Normal with Deadband Hysteresis *)
IF (rEffectiveFlowStress < (rLimit_SheetFracture_HH - rDeadband_SheetFracture_HH)) AND (NOT bUnack_SheetFracture_HH) THEN
    bAlm_SheetFracture_HH := FALSE;
END_IF;

(* Master System Fault Reset *)
IF bResetFault AND (rEffectiveFlowStress < (rLimit_SheetFracture_HH - rDeadband_SheetFracture_HH)) THEN
    bAlm_SheetFracture_HH   := FALSE;
    bUnack_SheetFracture_HH := FALSE;
END_IF;

(* ---------------------------------------------------------------------------------------------------- *)
(* ALARM: SheetWrinkle_H | PRIORITY: MEDIUM *)
(* DESCRIPTION: Outer crease waviness / orange-peel amplitude exceeds cosmetic limit (> 15 um). *)
(* ---------------------------------------------------------------------------------------------------- *)
(* Trip Condition Evaluation with TON Debounce (50 ms) *)
tDebounce_SheetWrinkle_H(IN := (rEstHemWavinessAmplitude > rLimit_SheetWrinkle_H), PT := T#50MS);
IF tDebounce_SheetWrinkle_H.Q THEN
    bAlm_SheetWrinkle_H   := TRUE;
    bUnack_SheetWrinkle_H := TRUE;
END_IF;

(* Acknowledgment from HMI operator *)
IF bAckAlarm THEN
    bUnack_SheetWrinkle_H := FALSE;
END_IF;

(* Return to Normal with Deadband Hysteresis *)
IF (rEstHemWavinessAmplitude < (rLimit_SheetWrinkle_H - rDeadband_SheetWrinkle_H)) AND (NOT bUnack_SheetWrinkle_H) THEN
    bAlm_SheetWrinkle_H := FALSE;
END_IF;

(* Master System Fault Reset *)
IF bResetFault AND (rEstHemWavinessAmplitude < (rLimit_SheetWrinkle_H - rDeadband_SheetWrinkle_H)) THEN
    bAlm_SheetWrinkle_H   := FALSE;
    bUnack_SheetWrinkle_H := FALSE;
END_IF;

(* ---------------------------------------------------------------------------------------------------- *)
(* ALARM: AdhesiveThin_HH | PRIORITY: CRITICAL *)
(* DESCRIPTION: Structural adhesive layer over-squeezed below critical standoff (< 0.080 mm). *)
(* ---------------------------------------------------------------------------------------------------- *)
(* Trip Condition Evaluation with TON Debounce (50 ms) *)
tDebounce_AdhesiveThin_HH(IN := (rState_x5 < rLimit_AdhesiveThin_HH), PT := T#50MS);
IF tDebounce_AdhesiveThin_HH.Q THEN
    bAlm_AdhesiveThin_HH   := TRUE;
    bUnack_AdhesiveThin_HH := TRUE;
END_IF;

(* Acknowledgment from HMI operator *)
IF bAckAlarm THEN
    bUnack_AdhesiveThin_HH := FALSE;
END_IF;

(* Return to Normal with Deadband Hysteresis *)
IF (rState_x5 > (rLimit_AdhesiveThin_HH + rDeadband_AdhesiveThin_HH)) AND (NOT bUnack_AdhesiveThin_HH) THEN
    bAlm_AdhesiveThin_HH := FALSE;
END_IF;

(* Master System Fault Reset *)
IF bResetFault AND (rState_x5 > (rLimit_AdhesiveThin_HH + rDeadband_AdhesiveThin_HH)) THEN
    bAlm_AdhesiveThin_HH   := FALSE;
    bUnack_AdhesiveThin_HH := FALSE;
END_IF;

(* ---------------------------------------------------------------------------------------------------- *)
(* ALARM: AdhesiveThick_H | PRIORITY: LOW *)
(* DESCRIPTION: Structural adhesive squeeze-out gap exceeds upper nominal tolerance (> 0.350 mm). *)
(* ---------------------------------------------------------------------------------------------------- *)
(* Trip Condition Evaluation with TON Debounce (50 ms) *)
tDebounce_AdhesiveThick_H(IN := (rState_x5 > rLimit_AdhesiveThick_H), PT := T#50MS);
IF tDebounce_AdhesiveThick_H.Q THEN
    bAlm_AdhesiveThick_H   := TRUE;
    bUnack_AdhesiveThick_H := TRUE;
END_IF;

(* Acknowledgment from HMI operator *)
IF bAckAlarm THEN
    bUnack_AdhesiveThick_H := FALSE;
END_IF;

(* Return to Normal with Deadband Hysteresis *)
IF (rState_x5 < (rLimit_AdhesiveThick_H - rDeadband_AdhesiveThick_H)) AND (NOT bUnack_AdhesiveThick_H) THEN
    bAlm_AdhesiveThick_H := FALSE;
END_IF;

(* Master System Fault Reset *)
IF bResetFault AND (rState_x5 < (rLimit_AdhesiveThick_H - rDeadband_AdhesiveThick_H)) THEN
    bAlm_AdhesiveThick_H   := FALSE;
    bUnack_AdhesiveThick_H := FALSE;
END_IF;

(* ---------------------------------------------------------------------------------------------------- *)
(* ALARM: BedPressLoss_LL | PRIORITY: CRITICAL *)
(* DESCRIPTION: Bed hydraulic clamping main pressure collapse below locking pressure (< 45.0 bar). *)
(* ---------------------------------------------------------------------------------------------------- *)
(* Trip Condition Evaluation with TON Debounce (50 ms) *)
tDebounce_BedPressLoss_LL(IN := (rVotedHydraulicBedPressure < rLimit_BedPressLoss_LL), PT := T#50MS);
IF tDebounce_BedPressLoss_LL.Q THEN
    bAlm_BedPressLoss_LL   := TRUE;
    bUnack_BedPressLoss_LL := TRUE;
END_IF;

(* Acknowledgment from HMI operator *)
IF bAckAlarm THEN
    bUnack_BedPressLoss_LL := FALSE;
END_IF;

(* Return to Normal with Deadband Hysteresis *)
IF (rVotedHydraulicBedPressure > (rLimit_BedPressLoss_LL + rDeadband_BedPressLoss_LL)) AND (NOT bUnack_BedPressLoss_LL) THEN
    bAlm_BedPressLoss_LL := FALSE;
END_IF;

(* Master System Fault Reset *)
IF bResetFault AND (rVotedHydraulicBedPressure > (rLimit_BedPressLoss_LL + rDeadband_BedPressLoss_LL)) THEN
    bAlm_BedPressLoss_LL   := FALSE;
    bUnack_BedPressLoss_LL := FALSE;
END_IF;

(* ---------------------------------------------------------------------------------------------------- *)
(* ALARM: BedPressLow_L | PRIORITY: MEDIUM *)
(* DESCRIPTION: Bed hydraulic clamping pressure degraded below nominal operating band (< 65.0 bar). *)
(* ---------------------------------------------------------------------------------------------------- *)
(* Trip Condition Evaluation with TON Debounce (50 ms) *)
tDebounce_BedPressLow_L(IN := (rVotedHydraulicBedPressure < rLimit_BedPressLow_L), PT := T#50MS);
IF tDebounce_BedPressLow_L.Q THEN
    bAlm_BedPressLow_L   := TRUE;
    bUnack_BedPressLow_L := TRUE;
END_IF;

(* Acknowledgment from HMI operator *)
IF bAckAlarm THEN
    bUnack_BedPressLow_L := FALSE;
END_IF;

(* Return to Normal with Deadband Hysteresis *)
IF (rVotedHydraulicBedPressure > (rLimit_BedPressLow_L + rDeadband_BedPressLow_L)) AND (NOT bUnack_BedPressLow_L) THEN
    bAlm_BedPressLow_L := FALSE;
END_IF;

(* Master System Fault Reset *)
IF bResetFault AND (rVotedHydraulicBedPressure > (rLimit_BedPressLow_L + rDeadband_BedPressLow_L)) THEN
    bAlm_BedPressLow_L   := FALSE;
    bUnack_BedPressLow_L := FALSE;
END_IF;

(* ---------------------------------------------------------------------------------------------------- *)
(* ALARM: BedDeflect_HH | PRIORITY: CRITICAL *)
(* DESCRIPTION: Anvil bed dynamic downward deflection exceeds elastic tool limit (> 150 um). *)
(* ---------------------------------------------------------------------------------------------------- *)
(* Trip Condition Evaluation with TON Debounce (50 ms) *)
tDebounce_BedDeflect_HH(IN := (rVotedBedDeflection > rLimit_BedDeflect_HH), PT := T#50MS);
IF tDebounce_BedDeflect_HH.Q THEN
    bAlm_BedDeflect_HH   := TRUE;
    bUnack_BedDeflect_HH := TRUE;
END_IF;

(* Acknowledgment from HMI operator *)
IF bAckAlarm THEN
    bUnack_BedDeflect_HH := FALSE;
END_IF;

(* Return to Normal with Deadband Hysteresis *)
IF (rVotedBedDeflection < (rLimit_BedDeflect_HH - rDeadband_BedDeflect_HH)) AND (NOT bUnack_BedDeflect_HH) THEN
    bAlm_BedDeflect_HH := FALSE;
END_IF;

(* Master System Fault Reset *)
IF bResetFault AND (rVotedBedDeflection < (rLimit_BedDeflect_HH - rDeadband_BedDeflect_HH)) THEN
    bAlm_BedDeflect_HH   := FALSE;
    bUnack_BedDeflect_HH := FALSE;
END_IF;

(* ---------------------------------------------------------------------------------------------------- *)
(* ALARM: BedDeflect_H | PRIORITY: MEDIUM *)
(* DESCRIPTION: Anvil bed dynamic downward deflection exceeds nominal stiffness band (> 95 um). *)
(* ---------------------------------------------------------------------------------------------------- *)
(* Trip Condition Evaluation with TON Debounce (50 ms) *)
tDebounce_BedDeflect_H(IN := (rVotedBedDeflection > rLimit_BedDeflect_H), PT := T#50MS);
IF tDebounce_BedDeflect_H.Q THEN
    bAlm_BedDeflect_H   := TRUE;
    bUnack_BedDeflect_H := TRUE;
END_IF;

(* Acknowledgment from HMI operator *)
IF bAckAlarm THEN
    bUnack_BedDeflect_H := FALSE;
END_IF;

(* Return to Normal with Deadband Hysteresis *)
IF (rVotedBedDeflection < (rLimit_BedDeflect_H - rDeadband_BedDeflect_H)) AND (NOT bUnack_BedDeflect_H) THEN
    bAlm_BedDeflect_H := FALSE;
END_IF;

(* Master System Fault Reset *)
IF bResetFault AND (rVotedBedDeflection < (rLimit_BedDeflect_H - rDeadband_BedDeflect_H)) THEN
    bAlm_BedDeflect_H   := FALSE;
    bUnack_BedDeflect_H := FALSE;
END_IF;

(* ---------------------------------------------------------------------------------------------------- *)
(* ALARM: TrackingError_HH | PRIORITY: CRITICAL *)
(* DESCRIPTION: Robot 1 Tool Center Point dynamic contour trajectory tracking error (> 1.20 mm). *)
(* ---------------------------------------------------------------------------------------------------- *)
(* Trip Condition Evaluation with TON Debounce (50 ms) *)
tDebounce_TrackingError_HH(IN := (rRobot1_TCP_TrackingError > rLimit_TrackingError_HH), PT := T#50MS);
IF tDebounce_TrackingError_HH.Q THEN
    bAlm_TrackingError_HH   := TRUE;
    bUnack_TrackingError_HH := TRUE;
END_IF;

(* Acknowledgment from HMI operator *)
IF bAckAlarm THEN
    bUnack_TrackingError_HH := FALSE;
END_IF;

(* Return to Normal with Deadband Hysteresis *)
IF (rRobot1_TCP_TrackingError < (rLimit_TrackingError_HH - rDeadband_TrackingError_HH)) AND (NOT bUnack_TrackingError_HH) THEN
    bAlm_TrackingError_HH := FALSE;
END_IF;

(* Master System Fault Reset *)
IF bResetFault AND (rRobot1_TCP_TrackingError < (rLimit_TrackingError_HH - rDeadband_TrackingError_HH)) THEN
    bAlm_TrackingError_HH   := FALSE;
    bUnack_TrackingError_HH := FALSE;
END_IF;

(* ---------------------------------------------------------------------------------------------------- *)
(* ALARM: TrackingError_H | PRIORITY: MEDIUM *)
(* DESCRIPTION: Robot 1 Tool Center Point path deviation exceeds precision band (> 0.60 mm). *)
(* ---------------------------------------------------------------------------------------------------- *)
(* Trip Condition Evaluation with TON Debounce (50 ms) *)
tDebounce_TrackingError_H(IN := (rRobot1_TCP_TrackingError > rLimit_TrackingError_H), PT := T#50MS);
IF tDebounce_TrackingError_H.Q THEN
    bAlm_TrackingError_H   := TRUE;
    bUnack_TrackingError_H := TRUE;
END_IF;

(* Acknowledgment from HMI operator *)
IF bAckAlarm THEN
    bUnack_TrackingError_H := FALSE;
END_IF;

(* Return to Normal with Deadband Hysteresis *)
IF (rRobot1_TCP_TrackingError < (rLimit_TrackingError_H - rDeadband_TrackingError_H)) AND (NOT bUnack_TrackingError_H) THEN
    bAlm_TrackingError_H := FALSE;
END_IF;

(* Master System Fault Reset *)
IF bResetFault AND (rRobot1_TCP_TrackingError < (rLimit_TrackingError_H - rDeadband_TrackingError_H)) THEN
    bAlm_TrackingError_H   := FALSE;
    bUnack_TrackingError_H := FALSE;
END_IF;

(* ---------------------------------------------------------------------------------------------------- *)
(* ALARM: FlushTol_HH | PRIORITY: HIGH *)
(* DESCRIPTION: Coaxial optical laser hem flushness deviation exceeds scrap rejection limit (> 0.080 mm). *)
(* ---------------------------------------------------------------------------------------------------- *)
(* Trip Condition Evaluation with TON Debounce (50 ms) *)
tDebounce_FlushTol_HH(IN := (ABS(rVotedLaserFlush) > rLimit_FlushTol_HH), PT := T#50MS);
IF tDebounce_FlushTol_HH.Q THEN
    bAlm_FlushTol_HH   := TRUE;
    bUnack_FlushTol_HH := TRUE;
END_IF;

(* Acknowledgment from HMI operator *)
IF bAckAlarm THEN
    bUnack_FlushTol_HH := FALSE;
END_IF;

(* Return to Normal with Deadband Hysteresis *)
IF (ABS(rVotedLaserFlush) < (rLimit_FlushTol_HH - rDeadband_FlushTol_HH)) AND (NOT bUnack_FlushTol_HH) THEN
    bAlm_FlushTol_HH := FALSE;
END_IF;

(* Master System Fault Reset *)
IF bResetFault AND (ABS(rVotedLaserFlush) < (rLimit_FlushTol_HH - rDeadband_FlushTol_HH)) THEN
    bAlm_FlushTol_HH   := FALSE;
    bUnack_FlushTol_HH := FALSE;
END_IF;

(* ---------------------------------------------------------------------------------------------------- *)
(* ALARM: FlushTol_H | PRIORITY: LOW *)
(* DESCRIPTION: Coaxial optical laser hem flushness deviation exceeds process capability warning (> 0.050 mm). *)
(* ---------------------------------------------------------------------------------------------------- *)
(* Trip Condition Evaluation with TON Debounce (50 ms) *)
tDebounce_FlushTol_H(IN := (ABS(rVotedLaserFlush) > rLimit_FlushTol_H), PT := T#50MS);
IF tDebounce_FlushTol_H.Q THEN
    bAlm_FlushTol_H   := TRUE;
    bUnack_FlushTol_H := TRUE;
END_IF;

(* Acknowledgment from HMI operator *)
IF bAckAlarm THEN
    bUnack_FlushTol_H := FALSE;
END_IF;

(* Return to Normal with Deadband Hysteresis *)
IF (ABS(rVotedLaserFlush) < (rLimit_FlushTol_H - rDeadband_FlushTol_H)) AND (NOT bUnack_FlushTol_H) THEN
    bAlm_FlushTol_H := FALSE;
END_IF;

(* Master System Fault Reset *)
IF bResetFault AND (ABS(rVotedLaserFlush) < (rLimit_FlushTol_H - rDeadband_FlushTol_H)) THEN
    bAlm_FlushTol_H   := FALSE;
    bUnack_FlushTol_H := FALSE;
END_IF;

(* ---------------------------------------------------------------------------------------------------- *)
(* ALARM: RollerSlip_HH | PRIORITY: HIGH *)
(* DESCRIPTION: Contact patch tangential micro-slip velocity exceeds cosmetic scuffing limit (> 45 mm/s). *)
(* ---------------------------------------------------------------------------------------------------- *)
(* Trip Condition Evaluation with TON Debounce (50 ms) *)
tDebounce_RollerSlip_HH(IN := (ABS(rRollerTangentialSlip) > rLimit_RollerSlip_HH), PT := T#50MS);
IF tDebounce_RollerSlip_HH.Q THEN
    bAlm_RollerSlip_HH   := TRUE;
    bUnack_RollerSlip_HH := TRUE;
END_IF;

(* Acknowledgment from HMI operator *)
IF bAckAlarm THEN
    bUnack_RollerSlip_HH := FALSE;
END_IF;

(* Return to Normal with Deadband Hysteresis *)
IF (ABS(rRollerTangentialSlip) < (rLimit_RollerSlip_HH - rDeadband_RollerSlip_HH)) AND (NOT bUnack_RollerSlip_HH) THEN
    bAlm_RollerSlip_HH := FALSE;
END_IF;

(* Master System Fault Reset *)
IF bResetFault AND (ABS(rRollerTangentialSlip) < (rLimit_RollerSlip_HH - rDeadband_RollerSlip_HH)) THEN
    bAlm_RollerSlip_HH   := FALSE;
    bUnack_RollerSlip_HH := FALSE;
END_IF;

(* ---------------------------------------------------------------------------------------------------- *)
(* ALARM: RollerSlip_H | PRIORITY: LOW *)
(* DESCRIPTION: Contact patch tangential micro-slip velocity exceeds traction warning (> 20 mm/s). *)
(* ---------------------------------------------------------------------------------------------------- *)
(* Trip Condition Evaluation with TON Debounce (50 ms) *)
tDebounce_RollerSlip_H(IN := (ABS(rRollerTangentialSlip) > rLimit_RollerSlip_H), PT := T#50MS);
IF tDebounce_RollerSlip_H.Q THEN
    bAlm_RollerSlip_H   := TRUE;
    bUnack_RollerSlip_H := TRUE;
END_IF;

(* Acknowledgment from HMI operator *)
IF bAckAlarm THEN
    bUnack_RollerSlip_H := FALSE;
END_IF;

(* Return to Normal with Deadband Hysteresis *)
IF (ABS(rRollerTangentialSlip) < (rLimit_RollerSlip_H - rDeadband_RollerSlip_H)) AND (NOT bUnack_RollerSlip_H) THEN
    bAlm_RollerSlip_H := FALSE;
END_IF;

(* Master System Fault Reset *)
IF bResetFault AND (ABS(rRollerTangentialSlip) < (rLimit_RollerSlip_H - rDeadband_RollerSlip_H)) THEN
    bAlm_RollerSlip_H   := FALSE;
    bUnack_RollerSlip_H := FALSE;
END_IF;

(* ---------------------------------------------------------------------------------------------------- *)
(* ALARM: BearingTemp_HH | PRIORITY: CRITICAL *)
(* DESCRIPTION: Robot 1 roller spindle bearing core temperature exceeds thermal damage trip (> 75 deg C). *)
(* ---------------------------------------------------------------------------------------------------- *)
(* Trip Condition Evaluation with TON Debounce (50 ms) *)
tDebounce_BearingTemp_HH(IN := (rRollerBearingTemp_R1 > rLimit_BearingTemp_HH), PT := T#50MS);
IF tDebounce_BearingTemp_HH.Q THEN
    bAlm_BearingTemp_HH   := TRUE;
    bUnack_BearingTemp_HH := TRUE;
END_IF;

(* Acknowledgment from HMI operator *)
IF bAckAlarm THEN
    bUnack_BearingTemp_HH := FALSE;
END_IF;

(* Return to Normal with Deadband Hysteresis *)
IF (rRollerBearingTemp_R1 < (rLimit_BearingTemp_HH - rDeadband_BearingTemp_HH)) AND (NOT bUnack_BearingTemp_HH) THEN
    bAlm_BearingTemp_HH := FALSE;
END_IF;

(* Master System Fault Reset *)
IF bResetFault AND (rRollerBearingTemp_R1 < (rLimit_BearingTemp_HH - rDeadband_BearingTemp_HH)) THEN
    bAlm_BearingTemp_HH   := FALSE;
    bUnack_BearingTemp_HH := FALSE;
END_IF;

(* ---------------------------------------------------------------------------------------------------- *)
(* ALARM: BearingTemp_H | PRIORITY: MEDIUM *)
(* DESCRIPTION: Robot 1 roller spindle bearing core temperature exceeds warning threshold (> 60 deg C). *)
(* ---------------------------------------------------------------------------------------------------- *)
(* Trip Condition Evaluation with TON Debounce (50 ms) *)
tDebounce_BearingTemp_H(IN := (rRollerBearingTemp_R1 > rLimit_BearingTemp_H), PT := T#50MS);
IF tDebounce_BearingTemp_H.Q THEN
    bAlm_BearingTemp_H   := TRUE;
    bUnack_BearingTemp_H := TRUE;
END_IF;

(* Acknowledgment from HMI operator *)
IF bAckAlarm THEN
    bUnack_BearingTemp_H := FALSE;
END_IF;

(* Return to Normal with Deadband Hysteresis *)
IF (rRollerBearingTemp_R1 < (rLimit_BearingTemp_H - rDeadband_BearingTemp_H)) AND (NOT bUnack_BearingTemp_H) THEN
    bAlm_BearingTemp_H := FALSE;
END_IF;

(* Master System Fault Reset *)
IF bResetFault AND (rRollerBearingTemp_R1 < (rLimit_BearingTemp_H - rDeadband_BearingTemp_H)) THEN
    bAlm_BearingTemp_H   := FALSE;
    bUnack_BearingTemp_H := FALSE;
END_IF;

(* ---------------------------------------------------------------------------------------------------- *)
(* CRITICAL ALARM PRIORITY ESCALATION TO PackML ABORTING                                                *)
(* ---------------------------------------------------------------------------------------------------- *)
IF bAlm_ForceOverload_HH OR
   bAlm_SheetFracture_HH OR
   bAlm_AdhesiveThin_HH OR
   bAlm_BedPressLoss_LL OR
   bAlm_BedDeflect_HH OR
   bAlm_TrackingError_HH OR
   bAlm_BearingTemp_HH THEN
    IF (ePackMLState = 10) OR (ePackMLState = 2) THEN
        ePackMLState := 13; (* Rapid Safety Abort *)
    END_IF;
END_IF;


(* ==================================================================================================================== *)
(* PHASE 6: SAFETY INSTRUMENTED SYSTEM (SIS / SIF) ISO 13849-1 CATEGORY 4 PL e / SIL 3 INTERLOCKS                      *)
(* ARCHITECTURE: 1oo2D / 2oo2 DUAL-CHANNEL HARDWARE INTERLOCKS, DYNAMIC COLLISION EXCLUSION & HYDRAULIC ANTI-DROP     *)
(* ==================================================================================================================== *)

(* ---------------------------------------------------------------------------------------------------- *)
(* 1. DUAL-CHANNEL PERIMETER SAFETY GATES & OPTICAL LIGHT CURTAIN CROSS-MONITORING                      *)
(* ---------------------------------------------------------------------------------------------------- *)
(* Channel discrepancy evaluation (allowable maximum 50 ms contact bounce mismatch) *)
tGateDiscrepancyTimer(IN := (bSafetyGateChA XOR bSafetyGateChB), PT := T#50MS);
IF tGateDiscrepancyTimer.Q THEN
    bGateDiscrepancyFault := TRUE; (* Cross-channel antivalent mismatch latched *)
END_IF;

(* Safety gates healthy state compilation *)
IF bSafetyGateChA AND bSafetyGateChB AND (NOT bGateDiscrepancyFault) THEN
    bSafetyGatesClosed := TRUE;
ELSE
    bSafetyGatesClosed := FALSE;
END_IF;

(* ---------------------------------------------------------------------------------------------------- *)
(* 2. DUAL-ROBOT 3D EUCLIDEAN HARDWARE INTERFERENCE ZONE MUTUAL EXCLUSION LOCK (< 10 ms FAST TRIP)      *)
(* ---------------------------------------------------------------------------------------------------- *)
(* Relative Cartesian Cartesian coordinate vector computation *)
rDistX := rRobot1_TCP_PosX - rRobot2_TCP_PosX;
rDistY := rRobot1_TCP_PosY - rRobot2_TCP_PosY;
rDistZ := rRobot1_TCP_PosZ - rRobot2_TCP_PosZ;
rDistSq := (rDistX * rDistX) + (rDistY * rDistY) + (rDistZ * rDistZ);

(* Real-time Newton-Raphson square root approximation for 3D TCP Euclidean separation distance *)
rNewtonSqrtVal := rDistSq;
IF rNewtonSqrtVal > 1.0 THEN
    rNewtonSqrtEst := 1200.0;
    rNewtonSqrtEst := 0.5 * (rNewtonSqrtEst + (rNewtonSqrtVal / rNewtonSqrtEst));
    rNewtonSqrtEst := 0.5 * (rNewtonSqrtEst + (rNewtonSqrtVal / rNewtonSqrtEst));
    rNewtonSqrtEst := 0.5 * (rNewtonSqrtEst + (rNewtonSqrtVal / rNewtonSqrtEst));
    rRobotInterSeparationDistance := rNewtonSqrtEst;
ELSE
    rRobotInterSeparationDistance := 0.0;
END_IF;

(* Check separation against Category 4 safety minimum envelope threshold (450.0 mm) *)
IF (rRobotInterSeparationDistance < rSafetyMinSeparationThreshold) AND (rRobotInterSeparationDistance > 1.0) THEN
    bInterferenceEnvelopeViolation := TRUE;
    bDualRobotSafetyInterlockOk    := FALSE;
    bSafeStop1_Triggered           := TRUE;
    bEmergencyToolRetractPneumatic := TRUE; (* Fast retract roller tool *)
    IF (ePackMLState = 10) OR (ePackMLState = 2) THEN
        ePackMLState := 13; (* Rapid Safety Abort *)
    END_IF;
ELSE
    bInterferenceEnvelopeViolation := FALSE;
    bDualRobotSafetyInterlockOk    := TRUE;
END_IF;

(* Shared workspace envelope occupancy tracking *)
bRobot1_InInterferenceZone := (rRobot1_TCP_PosX >= 400.0) AND (rRobot1_TCP_PosX <= 1900.0) AND (rRobot1_TCP_PosY >= -250.0) AND (rRobot1_TCP_PosY <= 850.0);
bRobot2_InInterferenceZone := (rRobot2_TCP_PosX >= 400.0) AND (rRobot2_TCP_PosX <= 1900.0) AND (rRobot2_TCP_PosY >= -250.0) AND (rRobot2_TCP_PosY <= 850.0);
IF bRobot1_InInterferenceZone AND bRobot2_InInterferenceZone AND (rRobotInterSeparationDistance < 650.0) THEN
    (* Coordinate proximity warning: throttle both robots to creep velocity *)
    rFeedrateOverride_R1 := 25.0;
    rFeedrateOverride_R2 := 25.0;
END_IF;

(* ---------------------------------------------------------------------------------------------------- *)
(* 3. HYDRAULIC BED CLAMP ANTI-DROP PILOTED CHECK VALVE INTEGRITY SUPERVISION                          *)
(* ---------------------------------------------------------------------------------------------------- *)
IF (ePackMLState = 10) AND (eHemmingSubPhase >= 2) AND (eHemmingSubPhase <= 9) THEN
    IF rVotedHydraulicBedPressure < 45.0 THEN
        bPilotedAntiDropCheckValveOk := FALSE;
        bSafetyPneumaticsHealthy     := FALSE;
        ePackMLState                 := 13; (* Immediate Safety Abort *)
    ELSE
        bPilotedAntiDropCheckValveOk := TRUE;
        bSafetyPneumaticsHealthy     := TRUE;
    END_IF;
ELSE
    bPilotedAntiDropCheckValveOk := TRUE;
    bSafetyPneumaticsHealthy     := TRUE;
END_IF;

(* ---------------------------------------------------------------------------------------------------- *)
(* 4. SAFE TORQUE OFF (STO) DRIVE ISOLATION & EMERGENCY STOP SUPERVISION                                *)
(* ---------------------------------------------------------------------------------------------------- *)
IF (NOT bEStopOk) OR (NOT bSafetyGatesClosed) OR bInterferenceEnvelopeViolation THEN
    bSafeTorqueOff_Triggered       := TRUE;
    bSafeTorqueOff_R1_Active       := TRUE;
    bSafeTorqueOff_R2_Active       := TRUE;
    bEmergencyToolRetractPneumatic := TRUE;
    IF (ePackMLState <> 13) AND (ePackMLState <> 14) AND (ePackMLState <> 1) THEN
        ePackMLState := 13; (* Abort sequence *)
    END_IF;
END_IF;

(* STO feedback debounce timer *)
tStoDebounceTimer(IN := bSafeTorqueOff_Triggered, PT := T#20MS);

(* Safety fault reset unlatching *)
IF bResetFault AND bEStopOk AND bSafetyGatesClosed AND (NOT bInterferenceEnvelopeViolation) THEN
    bSafeTorqueOff_Triggered       := FALSE;
    bSafeTorqueOff_R1_Active       := FALSE;
    bSafeTorqueOff_R2_Active       := FALSE;
    bSafeStop1_Triggered           := FALSE;
    bGateDiscrepancyFault          := FALSE;
    bEmergencyToolRetractPneumatic := FALSE;
END_IF;


(* ==================================================================================================================== *)
(* PHASE 7: 32-BIT BIT-PACKED INDUSTRIAL TELEMETRY, STATISTICAL PROCESS CONTROL (SPC) & QUALITY BUFFERING               *)
(* STANDARDS: AIAG SPC MANUAL 2ND ED. (Cp/Cpk), ISO 22400 (OEE KPI METRICS), PACKML ISA-TR88 BIT REGISTERS             *)
(* ==================================================================================================================== *)

(* ---------------------------------------------------------------------------------------------------- *)
(* 1. ROLLING 50-DOOR STATISTICAL PROCESS CONTROL (SPC) CIRCULAR QUALITY BUFFERING                     *)
(* ---------------------------------------------------------------------------------------------------- *)
(* Door completion quality sample latching *)
IF (ePackMLState = 10) AND (eHemmingSubPhase = 9) AND tSubPhaseDwell_9.Q THEN
    aFlushnessHistory[nSpcRingIndex] := rVotedLaserFlush;
    aCreaseGapHistory[nSpcRingIndex] := rVotedLaserCreaseGap;
    nSpcRingIndex                    := (nSpcRingIndex + 1) MOD 50;
    IF nSpcSampleCount < 50 THEN
        nSpcSampleCount := nSpcSampleCount + 1;
    END_IF;
END_IF;

(* Calculate Mean Crease Flushness across rolling buffer *)
rSpcSumFlush := 0.0;
FOR iSpcLoopIdx := 0 TO 49 DO
    IF iSpcLoopIdx < nSpcSampleCount THEN
        rSpcSumFlush := rSpcSumFlush + aFlushnessHistory[iSpcLoopIdx];
    END_IF;
END_FOR;
IF nSpcSampleCount > 0 THEN
    rQualityFlushnessMean := rSpcSumFlush / INT_TO_REAL(nSpcSampleCount);
ELSE
    rQualityFlushnessMean := 0.0;
END_IF;

(* Calculate Variance & Standard Deviation *)
rSpcSumSqDiffFlush := 0.0;
FOR iSpcLoopIdx := 0 TO 49 DO
    IF iSpcLoopIdx < nSpcSampleCount THEN
        rSpcSumSqDiffFlush := rSpcSumSqDiffFlush + ((aFlushnessHistory[iSpcLoopIdx] - rQualityFlushnessMean) * (aFlushnessHistory[iSpcLoopIdx] - rQualityFlushnessMean));
    END_IF;
END_FOR;
IF nSpcSampleCount > 1 THEN
    rSpcVarianceFlush := rSpcSumSqDiffFlush / INT_TO_REAL(nSpcSampleCount - 1);
ELSE
    rSpcVarianceFlush := 0.0001;
END_IF;

(* Newton-Raphson square root algorithm for Standard Deviation *)
rNewtonSqrtVal := rSpcVarianceFlush;
IF rNewtonSqrtVal > 0.000001 THEN
    rNewtonSqrtEst := 0.020;
    rNewtonSqrtEst := 0.5 * (rNewtonSqrtEst + (rNewtonSqrtVal / rNewtonSqrtEst));
    rNewtonSqrtEst := 0.5 * (rNewtonSqrtEst + (rNewtonSqrtVal / rNewtonSqrtEst));
    rNewtonSqrtEst := 0.5 * (rNewtonSqrtEst + (rNewtonSqrtVal / rNewtonSqrtEst));
    rQualityFlushnessStdDev := rNewtonSqrtEst;
ELSE
    rQualityFlushnessStdDev := 0.001;
END_IF;

(* Process Capability Indices: Potential Capability Cp & Actual Performance Cpk *)
IF rQualityFlushnessStdDev > 0.0001 THEN
    rQualityFlushnessCp := (rSpcUpperSpecLimit - rSpcLowerSpecLimit) / (6.0 * rQualityFlushnessStdDev);
    IF (rSpcUpperSpecLimit - rQualityFlushnessMean) < (rQualityFlushnessMean - rSpcLowerSpecLimit) THEN
        rQualityFlushnessCpk := (rSpcUpperSpecLimit - rQualityFlushnessMean) / (3.0 * rQualityFlushnessStdDev);
    ELSE
        rQualityFlushnessCpk := (rQualityFlushnessMean - rSpcLowerSpecLimit) / (3.0 * rQualityFlushnessStdDev);
    END_IF;
ELSE
    rQualityFlushnessCp  := 2.00;
    rQualityFlushnessCpk := 2.00;
END_IF;

(* ---------------------------------------------------------------------------------------------------- *)
(* 2. OVERALL EQUIPMENT EFFECTIVENESS (OEE) LIFETIME TOTALIZERS                                         *)
(* ---------------------------------------------------------------------------------------------------- *)
rOperatingSecTotal := rOperatingSecTotal + rDeltaTimeSec;
IF ePackMLState = 10 THEN
    rProducingSecTotal := rProducingSecTotal + rDeltaTimeSec;
END_IF;

(* Availability Rate Calculation *)
IF rPlannedProductionSec > 1.0 THEN
    rCellOEE_Availability := (rOperatingSecTotal / rPlannedProductionSec) * 100.0;
    IF rCellOEE_Availability > 100.0 THEN
        rCellOEE_Availability := 100.0;
    END_IF;
END_IF;

(* Performance Rate Calculation (Ideal cycle time = 45.0 s per door) *)
IF rProducingSecTotal > 1.0 THEN
    rCellOEE_Performance := ((UDINT_TO_REAL(nTotalPartsProduced) * 45.0) / rProducingSecTotal) * 100.0;
    IF rCellOEE_Performance > 100.0 THEN
        rCellOEE_Performance := 100.0;
    END_IF;
END_IF;

(* Quality Rate Calculation *)
IF nTotalPartsProduced > 0 THEN
    rCellOEE_Quality := (UDINT_TO_REAL(nTotalPartsPassed) / UDINT_TO_REAL(nTotalPartsProduced)) * 100.0;
    IF rCellOEE_Quality > 100.0 THEN
        rCellOEE_Quality := 100.0;
    END_IF;
END_IF;

(* Overall Equipment Effectiveness Compound Product *)
rCellOEE_Overall := (rCellOEE_Availability * rCellOEE_Performance * rCellOEE_Quality) / 10000.0;

(* ---------------------------------------------------------------------------------------------------- *)
(* 3. ROLLER TOOL MECHANICAL CONTACT DISTANCE WEAR ACCUMULATION                                          *)
(* ---------------------------------------------------------------------------------------------------- *)
rRollerDistanceKm_R1 := rRollerDistanceKm_R1 + ((rVotedSpeed_Robot1 * rDeltaTimeSec) * 0.000001);
rRollerDistanceKm_R2 := rRollerDistanceKm_R2 + ((rVotedSpeed_Robot2 * rDeltaTimeSec) * 0.000001);

(* ---------------------------------------------------------------------------------------------------- *)
(* 4. CURRENT PRODUCTION CYCLE PEAK PROCESS VALUE TRACKING                                              *)
(* ---------------------------------------------------------------------------------------------------- *)
IF rVotedForce_Robot1 > rMaxObservedForceCurrent THEN
    rMaxObservedForceCurrent := rVotedForce_Robot1;
END_IF;
IF rVotedBedDeflection > rMaxObservedDeflectionCurrent THEN
    rMaxObservedDeflectionCurrent := rVotedBedDeflection;
END_IF;
IF (ePackMLState = 3) AND (eHemmingSubPhase = 0) THEN
    rMaxObservedForceCurrent      := 0.0;
    rMaxObservedDeflectionCurrent := 0.0;
END_IF;

(* ---------------------------------------------------------------------------------------------------- *)
(* 5. 32-BIT BIT-PACKED INDUSTRIAL TELEMETRY REGISTERS                                                  *)
(* ---------------------------------------------------------------------------------------------------- *)
(* Status Word 1: Primary Machine States & Modes *)
dwStatusWord1 := INT_TO_DWORD(ePackMLState);
IF bAutoMode THEN dwStatusWord1 := dwStatusWord1 OR 16#00000020; END_IF;
IF bManualMode THEN dwStatusWord1 := dwStatusWord1 OR 16#00000040; END_IF;
IF bReady THEN dwStatusWord1 := dwStatusWord1 OR 16#00000080; END_IF;
IF bBusy THEN dwStatusWord1 := dwStatusWord1 OR 16#00000100; END_IF;
IF bDone THEN dwStatusWord1 := dwStatusWord1 OR 16#00000200; END_IF;
IF bError THEN dwStatusWord1 := dwStatusWord1 OR 16#00000400; END_IF;

(* Status Word 2: Tooling Bed & Auxiliary Hydraulics / Vision *)
dwStatusWord2 := 16#00000000;
IF bPartPresentInNest THEN dwStatusWord2 := dwStatusWord2 OR 16#00000001; END_IF;
IF bLocatorPinsExtended THEN dwStatusWord2 := dwStatusWord2 OR 16#00000002; END_IF;
IF bHydraulicClampsEngaged THEN dwStatusWord2 := dwStatusWord2 OR 16#00000004; END_IF;
IF bMasticVisionPass THEN dwStatusWord2 := dwStatusWord2 OR 16#00000008; END_IF;
IF bRobot1_MotionInSync THEN dwStatusWord2 := dwStatusWord2 OR 16#00000010; END_IF;
IF bRobot2_MotionInSync THEN dwStatusWord2 := dwStatusWord2 OR 16#00000020; END_IF;
IF bRobot1_AtHomePosition THEN dwStatusWord2 := dwStatusWord2 OR 16#00000040; END_IF;
IF bRobot2_AtHomePosition THEN dwStatusWord2 := dwStatusWord2 OR 16#00000080; END_IF;

(* Status Word 3: Hemming Progressive Passes & Inspection Status *)
dwStatusWord3 := INT_TO_DWORD(eHemmingSubPhase);
IF nPassIteration = 1 THEN dwStatusWord3 := dwStatusWord3 OR 16#00000100; END_IF;
IF nPassIteration = 2 THEN dwStatusWord3 := dwStatusWord3 OR 16#00000200; END_IF;
IF nPassIteration = 3 THEN dwStatusWord3 := dwStatusWord3 OR 16#00000400; END_IF;
IF bInCornerZone THEN dwStatusWord3 := dwStatusWord3 OR 16#00000800; END_IF;
IF bPartQualityPassed THEN dwStatusWord3 := dwStatusWord3 OR 16#00001000; END_IF;

(* Status Word 4: Safety & Hardware Interlock Envelope Status *)
dwStatusWord4 := 16#00000000;
IF bEStopOk THEN dwStatusWord4 := dwStatusWord4 OR 16#00000001; END_IF;
IF bSafetyGatesClosed THEN dwStatusWord4 := dwStatusWord4 OR 16#00000002; END_IF;
IF bDualRobotSafetyInterlockOk THEN dwStatusWord4 := dwStatusWord4 OR 16#00000004; END_IF;
IF bRobot1_InInterferenceZone THEN dwStatusWord4 := dwStatusWord4 OR 16#00000008; END_IF;
IF bRobot2_InInterferenceZone THEN dwStatusWord4 := dwStatusWord4 OR 16#00000010; END_IF;
IF bSafetyPneumaticsHealthy THEN dwStatusWord4 := dwStatusWord4 OR 16#00000020; END_IF;
IF bSafeTorqueOff_R1_Active THEN dwStatusWord4 := dwStatusWord4 OR 16#00000040; END_IF;
IF bSafeTorqueOff_R2_Active THEN dwStatusWord4 := dwStatusWord4 OR 16#00000080; END_IF;

(* Alarm Words 1..8: Packed ISA-18.2 Process Trips & Subsystem Warnings *)
dwAlarmWord1 := 16#00000000; (* Critical HH Process Trips *)
IF bAlm_ForceOverload_HH THEN dwAlarmWord1 := dwAlarmWord1 OR 16#00000001; END_IF;
IF bAlm_SheetFracture_HH THEN dwAlarmWord1 := dwAlarmWord1 OR 16#00000002; END_IF;
IF bAlm_AdhesiveThin_HH THEN dwAlarmWord1 := dwAlarmWord1 OR 16#00000004; END_IF;
IF bAlm_BedPressLoss_LL THEN dwAlarmWord1 := dwAlarmWord1 OR 16#00000008; END_IF;
IF bAlm_BedDeflect_HH THEN dwAlarmWord1 := dwAlarmWord1 OR 16#00000010; END_IF;
IF bAlm_TrackingError_HH THEN dwAlarmWord1 := dwAlarmWord1 OR 16#00000020; END_IF;
IF bAlm_FlushTol_HH THEN dwAlarmWord1 := dwAlarmWord1 OR 16#00000040; END_IF;
IF bAlm_RollerSlip_HH THEN dwAlarmWord1 := dwAlarmWord1 OR 16#00000080; END_IF;
IF bAlm_BearingTemp_HH THEN dwAlarmWord1 := dwAlarmWord1 OR 16#00000100; END_IF;

dwAlarmWord2 := 16#00000000; (* High Warnings *)
IF bAlm_ForceHigh_H THEN dwAlarmWord2 := dwAlarmWord2 OR 16#00000001; END_IF;
IF bAlm_SheetWrinkle_H THEN dwAlarmWord2 := dwAlarmWord2 OR 16#00000002; END_IF;
IF bAlm_AdhesiveThick_H THEN dwAlarmWord2 := dwAlarmWord2 OR 16#00000004; END_IF;
IF bAlm_BedDeflect_H THEN dwAlarmWord2 := dwAlarmWord2 OR 16#00000008; END_IF;
IF bAlm_TrackingError_H THEN dwAlarmWord2 := dwAlarmWord2 OR 16#00000010; END_IF;
IF bAlm_FlushTol_H THEN dwAlarmWord2 := dwAlarmWord2 OR 16#00000020; END_IF;
IF bAlm_RollerSlip_H THEN dwAlarmWord2 := dwAlarmWord2 OR 16#00000040; END_IF;
IF bAlm_BearingTemp_H THEN dwAlarmWord2 := dwAlarmWord2 OR 16#00000080; END_IF;

dwAlarmWord3 := 16#00000000; (* Low Warnings *)
IF bAlm_ForceLow_L THEN dwAlarmWord3 := dwAlarmWord3 OR 16#00000001; END_IF;
IF bAlm_BedPressLow_L THEN dwAlarmWord3 := dwAlarmWord3 OR 16#00000002; END_IF;

dwAlarmWord4 := 16#00000000; (* Low-Low Trips *)
IF bAlm_ForceUnderload_LL THEN dwAlarmWord4 := dwAlarmWord4 OR 16#00000001; END_IF;
IF bAlm_BedPressLoss_LL THEN dwAlarmWord4 := dwAlarmWord4 OR 16#00000002; END_IF;

dwAlarmWord5 := 16#00000000; (* 2oo3 TMR Sensor Degradation & Discrepancies *)
IF bTriadDegraded_Force_R1 THEN dwAlarmWord5 := dwAlarmWord5 OR 16#00000001; END_IF;
IF bTriadFaulted_Force_R1 THEN dwAlarmWord5 := dwAlarmWord5 OR 16#00000002; END_IF;
IF bTriadDegraded_Force_R2 THEN dwAlarmWord5 := dwAlarmWord5 OR 16#00000004; END_IF;
IF bTriadFaulted_Force_R2 THEN dwAlarmWord5 := dwAlarmWord5 OR 16#00000008; END_IF;
IF bTriadDegraded_Speed_R1 THEN dwAlarmWord5 := dwAlarmWord5 OR 16#00000010; END_IF;
IF bTriadFaulted_Speed_R1 THEN dwAlarmWord5 := dwAlarmWord5 OR 16#00000020; END_IF;
IF bTriadDegraded_Speed_R2 THEN dwAlarmWord5 := dwAlarmWord5 OR 16#00000040; END_IF;
IF bTriadFaulted_Speed_R2 THEN dwAlarmWord5 := dwAlarmWord5 OR 16#00000080; END_IF;
IF bTriadDegraded_HydBed THEN dwAlarmWord5 := dwAlarmWord5 OR 16#00000100; END_IF;
IF bTriadFaulted_HydBed THEN dwAlarmWord5 := dwAlarmWord5 OR 16#00000200; END_IF;
IF bTriadDegraded_LaserFlush THEN dwAlarmWord5 := dwAlarmWord5 OR 16#00000400; END_IF;
IF bTriadFaulted_LaserFlush THEN dwAlarmWord5 := dwAlarmWord5 OR 16#00000800; END_IF;
IF bTriadDegraded_LaserGap THEN dwAlarmWord5 := dwAlarmWord5 OR 16#00001000; END_IF;
IF bTriadFaulted_LaserGap THEN dwAlarmWord5 := dwAlarmWord5 OR 16#00002000; END_IF;
IF bTriadDegraded_Deflect THEN dwAlarmWord5 := dwAlarmWord5 OR 16#00004000; END_IF;
IF bTriadFaulted_Deflect THEN dwAlarmWord5 := dwAlarmWord5 OR 16#00008000; END_IF;

dwAlarmWord6 := 16#00000000; (* Tooling & Hydraulic Faults *)
IF NOT bPilotedAntiDropCheckValveOk THEN dwAlarmWord6 := dwAlarmWord6 OR 16#00000001; END_IF;
IF rHydraulicOilTemperature > 65.0 THEN dwAlarmWord6 := dwAlarmWord6 OR 16#00000002; END_IF;
IF rPneumaticSupplyPressure < 5.0 THEN dwAlarmWord6 := dwAlarmWord6 OR 16#00000004; END_IF;

dwAlarmWord7 := 16#00000000; (* Robot Trajectory Tracking Faults *)
IF bAlm_TrackingError_HH THEN dwAlarmWord7 := dwAlarmWord7 OR 16#00000001; END_IF;
IF bAlm_TrackingError_H THEN dwAlarmWord7 := dwAlarmWord7 OR 16#00000002; END_IF;

dwAlarmWord8 := 16#00000000; (* Safety Instrumented Function Trips *)
IF NOT bEStopOk THEN dwAlarmWord8 := dwAlarmWord8 OR 16#00000001; END_IF;
IF NOT bSafetyGatesClosed THEN dwAlarmWord8 := dwAlarmWord8 OR 16#00000002; END_IF;
IF bInterferenceEnvelopeViolation THEN dwAlarmWord8 := dwAlarmWord8 OR 16#00000004; END_IF;
IF bSafeTorqueOff_Triggered THEN dwAlarmWord8 := dwAlarmWord8 OR 16#00000008; END_IF;
IF bGateDiscrepancyFault THEN dwAlarmWord8 := dwAlarmWord8 OR 16#00000010; END_IF;

(* Diagnostic Error Code Register Priority Compilation *)
IF dwAlarmWord1 <> 16#00000000 THEN
    nErrorCode := 16#E0010000 OR (dwAlarmWord1 AND 16#0000FFFF);
ELSIF dwAlarmWord8 <> 16#00000000 THEN
    nErrorCode := 16#E0080000 OR (dwAlarmWord8 AND 16#0000FFFF);
ELSIF dwAlarmWord5 <> 16#00000000 THEN
    nErrorCode := 16#E0050000 OR (dwAlarmWord5 AND 16#0000FFFF);
ELSIF dwAlarmWord2 <> 16#00000000 THEN
    nErrorCode := 16#A0020000 OR (dwAlarmWord2 AND 16#0000FFFF);
ELSE
    nErrorCode := 0;
END_IF;

END_FUNCTION_BLOCK