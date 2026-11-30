# scratch/hemming/make_p1.py
"""
Generates scratch/hemming/hemming_p1_vars.py with complete, strongly typed declarations.
"""

def build_p1_generator():
    code = '''# scratch/hemming/hemming_p1_vars.py
"""
P1: Header and Variable Declarations for FB_Automotive_BIW_RollerHemming_DoorClosure
Provides:
- Header documentation with full physics, metallurgy, rheology, and tooling parameters.
- VAR_INPUT: Strongly typed inputs with bracketed SI units.
- VAR_OUTPUT: Strongly typed outputs with bracketed SI units.
- VAR: State matrices, MPC horizon arrays, TMR triads, FSM variables, ISA-18.2 alarms, SIF interlocks, SPC arrays.
"""

def generate_p1():
    lines = []
    lines.append("FUNCTION_BLOCK FB_Automotive_BIW_RollerHemming_DoorClosure")
    lines.append("(* ==================================================================================================================== *)")
    lines.append("(* CYBER-PHYSICAL AUTOMATION ENGINE: AUTOMOTIVE BODY-IN-WHITE (BIW) HIGH-SPEED ROBOTIC ROLLER HEMMING & CLOSURE CELL    *)")
    lines.append("(* DOMAIN: COMMERCIAL AUTOMOTIVE & COMMERCIAL VEHICLE MANUFACTURING — BODY SHOP CLOSURES HANG-ON ASSEMBLY             *)")
    lines.append("(* SYSTEM: DUAL 6-AXIS ROBOTIC ROLLER HEMMING CELL FOR PASSENGER CAR DOOR / TAILGATE / HOOD OUTER-TO-INNER PANELS     *)")
    lines.append("(* SHEET METALS: DUAL-PHASE STEEL (DP600/DP800, ts=0.70..1.20 mm) AND AUTOMOTIVE ALUMINUM ALLOY (AA6016-T4, ts=1.1 mm)  *)")
    lines.append("(* KINEMATICS & PROCESS: 3-PASS PROGRESSIVE ROLLER HEMMING (PASS 1: 30 deg PRE-HEM, PASS 2: 60 deg INTERMEDIATE,      *)")
    lines.append("(*                       PASS 3: 90 deg FINAL FLAT/ROPE HEM), 1.5 kN TO 12.0 kN DYNAMIC NORMAL FORCE CLOSED LOOP       *)")
    lines.append("(* ANVIL TOOLING: HYDRAULIC ACTIVE PRE-CLAMPING BED (80 bar) WITH MULTI-POINT ELASTIC COMPLIANCE & DEFLECTION REJECTION *)")
    lines.append("(* ADHESIVE BEAD: STRUCTURAL EPOXY / MASTIC VISCOUS SQUEEZE-OUT REGULATION (0.20 mm TARGET STANDOFF HEIGHT)           *)")
    lines.append("(* QUALITY INSPECTION: 100% IN-LINE COAXIAL OPTICAL LASER TRIANGULATION CREASE FLUSH & GAP OBSERVER (+/- 0.05 mm)    *)")
    lines.append("(* SAFETY INTERLOCKS: ISO 13849-1 CATEGORY 4 PL e DUAL-ROBOT INTERFERENCE ENVELOPE & HYDRAULIC ANTI-DROP PROTECTION   *)")
    lines.append("(* ==================================================================================================================== *)")
    lines.append("")

    # VAR_INPUT
    lines.append("VAR_INPUT")
    lines.append("    (* ==================== SYSTEM SUPERVISORY & EXECUTION COMMANDS ==================== *)")
    lines.append("    bEnable                         : BOOL := FALSE;    (* Master function block execution enable [-] *)")
    lines.append("    bStartAutoCycle                 : BOOL := FALSE;    (* Automatic roller hemming sequence start trigger [-] *)")
    lines.append("    bStopCycle                      : BOOL := FALSE;    (* Controlled cycle sequence stop request [-] *)")
    lines.append("    bResetFault                     : BOOL := FALSE;    (* Master fault acknowledgment and system reset [-] *)")
    lines.append("    bAutoMode                       : BOOL := FALSE;    (* Production fully automatic mode active status [-] *)")
    lines.append("    bManualMode                     : BOOL := FALSE;    (* Manual diagnostic and maintenance mode select [-] *)")
    lines.append("    bEStopOk                        : BOOL := FALSE;    (* Dual-channel hardware Emergency Stop healthy status [-] *)")
    lines.append("    bSafetyGatesClosed              : BOOL := FALSE;    (* Perimeter safety light curtain & enclosure interlock healthy [-] *)")
    lines.append("    bAckAlarm                       : BOOL := FALSE;    (* HMI operator alarm acknowledgment push-button [-] *)")
    lines.append("    tTaskCycleTime                  : TIME := T#10MS;   (* Deterministic PLC task execution scan cycle time [ms] *)")
    lines.append("")
    lines.append("    (* ==================== RECIPE & METALLURGICAL PROCESS SETPOINTS ==================== *)")
    lines.append("    nRecipeId                       : DINT := 1;        (* Production closure assembly recipe identification number [-] *)")
    lines.append("    rSheetThicknessOuter            : REAL := 0.75;     (* Nominal outer skin panel sheet thickness [mm] *)")
    lines.append("    rSheetThicknessInner            : REAL := 0.85;     (* Nominal inner structural reinforcement sheet thickness [mm] *)")
    lines.append("    rOuterFlangeHeight              : REAL := 9.50;     (* Initial upstanding outer flange hem length [mm] *)")
    lines.append("    rOuterFlangeAngleNominal        : REAL := 90.0;     (* Initial outer sheet stamped flange bend angle [deg] *)")
    lines.append("    rMaterialYieldStress            : REAL := 320.0;    (* Sheet material initial plastic yield strength sigma_y [N/mm2] *)")
    lines.append("    rMaterialYoungsModulus          : REAL := 210000.0; (* Sheet material Young elastic modulus E [N/mm2] *)")
    lines.append("    rMaterialAnisotropy_r0          : REAL := 1.75;     (* Hill\\'48 Lankford plastic strain ratio at 0 deg r0 [-] *)")
    lines.append("    rMaterialAnisotropy_r45         : REAL := 1.25;     (* Hill\\'48 Lankford plastic strain ratio at 45 deg r45 [-] *)")
    lines.append("    rMaterialAnisotropy_r90         : REAL := 2.10;     (* Hill\\'48 Lankford plastic strain ratio at 90 deg r90 [-] *)")
    lines.append("    rMaterialHardening_K            : REAL := 650.0;    (* Ludwik-Hollomon strain hardening strength coefficient K [N/mm2] *)")
    lines.append("    rMaterialHardening_n            : REAL := 0.220;    (* Ludwik-Hollomon strain hardening exponent n [-] *)")
    lines.append("    rTargetHemCreaseRadius          : REAL := 1.25;     (* Target final folded crease outer corner radius [mm] *)")
    lines.append("    rTargetHemFlushness             : REAL := 0.00;     (* Target exterior hem surface flushness deviation [mm] *)")
    lines.append("    rFlushnessToleranceBand         : REAL := 0.050;    (* Critical quality flushness allowable profile band (+/-) [mm] *)")
    lines.append("    rTargetMasticGapThickness       : REAL := 0.200;    (* Nominal cured structural adhesive bead layer standoff [mm] *)")
    lines.append("    rMaxMasticSqueezeTolerance      : REAL := 0.120;    (* Maximum allowable squeeze-out adhesive layer compression [mm] *)")
    lines.append("")
    lines.append("    (* ==================== 3-PASS PROGRESSIVE HEMMING FORCE & SPEED SETPOINTS ==================== *)")
    lines.append("    rForceSetpt_Pass1_PreHem        : REAL := 3.20;     (* Pass 1 (30 deg) pre-hem roller normal force setpoint [kN] *)")
    lines.append("    rForceSetpt_Pass2_Intermediate  : REAL := 5.80;     (* Pass 2 (60 deg) intermediate roller normal force setpoint [kN] *)")
    lines.append("    rForceSetpt_Pass3_FinalFlat     : REAL := 9.50;     (* Pass 3 (90 deg) final flat hem roller normal force setpoint [kN] *)")
    lines.append("    rForceBoostCornerTransition     : REAL := 1.80;     (* Additional dynamic force boost on tight door corner contours [kN] *)")
    lines.append("    rVelocitySetpt_Pass1_Straight   : REAL := 400.0;    (* Pass 1 straight section nominal tool feedrate [mm/s] *)")
    lines.append("    rVelocitySetpt_Pass2_Straight   : REAL := 450.0;    (* Pass 2 straight section nominal tool feedrate [mm/s] *)")
    lines.append("    rVelocitySetpt_Pass3_Straight   : REAL := 500.0;    (* Pass 3 straight section nominal tool feedrate [mm/s] *)")
    lines.append("    rVelocitySetpt_CornerRadius     : REAL := 180.0;    (* Corner crease contour reduced tool feedrate [mm/s] *)")
    lines.append("    rHydraulicClampPressureSetpt    : REAL := 80.0;     (* Hemming tooling bed hydraulic clamping circuit pressure [bar] *)")
    lines.append("")
    lines.append("    (* ==================== SENSOR TRIAD 1: ROBOT 1 ROLLER NORMAL FORCE (2oo3 TMR) ==================== *)")
    lines.append("    rForce_R1_LoadCell_ChA          : REAL := 0.0;      (* Robot 1 roller tool piezo load cell normal force ChA [kN] *)")
    lines.append("    rForce_R1_LoadCell_ChB          : REAL := 0.0;      (* Robot 1 roller tool piezo load cell normal force ChB [kN] *)")
    lines.append("    rForce_R1_LoadCell_ChC          : REAL := 0.0;      (* Robot 1 roller tool piezo load cell normal force ChC [kN] *)")
    lines.append("")
    lines.append("    (* ==================== SENSOR TRIAD 2: ROBOT 2 ROLLER NORMAL FORCE (2oo3 TMR) ==================== *)")
    lines.append("    rForce_R2_LoadCell_ChA          : REAL := 0.0;      (* Robot 2 roller tool piezo load cell normal force ChA [kN] *)")
    lines.append("    rForce_R2_LoadCell_ChB          : REAL := 0.0;      (* Robot 2 roller tool piezo load cell normal force ChB [kN] *)")
    lines.append("    rForce_R2_LoadCell_ChC          : REAL := 0.0;      (* Robot 2 roller tool piezo load cell normal force ChC [kN] *)")
    lines.append("")
    lines.append("    (* ==================== SENSOR TRIAD 3: ROBOT 1 ROLLER TANGENTIAL VELOCITY (2oo3 TMR) ==================== *)")
    lines.append("    rSpeed_R1_Roller_ChA            : REAL := 0.0;      (* Robot 1 roller wheel optical encoder tangential velocity ChA [mm/s] *)")
    lines.append("    rSpeed_R1_Roller_ChB            : REAL := 0.0;      (* Robot 1 roller wheel optical encoder tangential velocity ChB [mm/s] *)")
    lines.append("    rSpeed_R1_Roller_ChC            : REAL := 0.0;      (* Robot 1 roller wheel optical encoder tangential velocity ChC [mm/s] *)")
    lines.append("")
    lines.append("    (* ==================== SENSOR TRIAD 4: ROBOT 2 ROLLER TANGENTIAL VELOCITY (2oo3 TMR) ==================== *)")
    lines.append("    rSpeed_R2_Roller_ChA            : REAL := 0.0;      (* Robot 2 roller wheel optical encoder tangential velocity ChA [mm/s] *)")
    lines.append("    rSpeed_R2_Roller_ChB            : REAL := 0.0;      (* Robot 2 roller wheel optical encoder tangential velocity ChB [mm/s] *)")
    lines.append("    rSpeed_R2_Roller_ChC            : REAL := 0.0;      (* Robot 2 roller wheel optical encoder tangential velocity ChC [mm/s] *)")
    lines.append("")
    lines.append("    (* ==================== SENSOR TRIAD 5: TOOLING BED HYDRAULIC PRESSURE (2oo3 TMR) ==================== *)")
    lines.append("    rPress_HydraulicBed_ChA         : REAL := 0.0;      (* Tooling bed hydraulic clamping main pressure ChA [bar] *)")
    lines.append("    rPress_HydraulicBed_ChB         : REAL := 0.0;      (* Tooling bed hydraulic clamping main pressure ChB [bar] *)")
    lines.append("    rPress_HydraulicBed_ChC         : REAL := 0.0;      (* Tooling bed hydraulic clamping main pressure ChC [bar] *)")
    lines.append("")
    lines.append("    (* ==================== SENSOR TRIAD 6: COAXIAL OPTICAL LASER FLUSH SENSORS (2oo3 TMR) ==================== *)")
    lines.append("    rLaser_Flush_ChA                : REAL := 0.0;      (* Coaxial optical triangulation laser head flushness ChA [mm] *)")
    lines.append("    rLaser_Flush_ChB                : REAL := 0.0;      (* Coaxial optical triangulation laser head flushness ChB [mm] *)")
    lines.append("    rLaser_Flush_ChC                : REAL := 0.0;      (* Coaxial optical triangulation laser head flushness ChC [mm] *)")
    lines.append("    rLaser_CreaseGap_ChA            : REAL := 0.0;      (* Coaxial optical triangulation laser crease edge gap ChA [mm] *)")
    lines.append("    rLaser_CreaseGap_ChB            : REAL := 0.0;      (* Coaxial optical triangulation laser crease edge gap ChB [mm] *)")
    lines.append("    rLaser_CreaseGap_ChC            : REAL := 0.0;      (* Coaxial optical triangulation laser crease edge gap ChC [mm] *)")
    lines.append("")
    lines.append("    (* ==================== SENSOR TRIAD 7: BED ANVIL ELASTIC DEFLECTION LVDTs (2oo3 TMR) ==================== *)")
    lines.append("    rDeflect_BedAnvil_ChA           : REAL := 0.0;      (* Hemming anvil bed multi-point structural deflection LVDT ChA [um] *)")
    lines.append("    rDeflect_BedAnvil_ChB           : REAL := 0.0;      (* Hemming anvil bed multi-point structural deflection LVDT ChB [um] *)")
    lines.append("    rDeflect_BedAnvil_ChC           : REAL := 0.0;      (* Hemming anvil bed multi-point structural deflection LVDT ChC [um] *)")
    lines.append("")
    lines.append("    (* ==================== ROBOT MOTION CONTROLLER STATUS FEEDBACK ==================== *)")
    lines.append("    rRobot1_TCP_PosX                : REAL := 0.0;      (* Robot 1 Tool Center Point Cartesian X position [mm] *)")
    lines.append("    rRobot1_TCP_PosY                : REAL := 0.0;      (* Robot 1 Tool Center Point Cartesian Y position [mm] *)")
    lines.append("    rRobot1_TCP_PosZ                : REAL := 0.0;      (* Robot 1 Tool Center Point Cartesian Z position [mm] *)")
    lines.append("    rRobot1_TCP_PathVelocity        : REAL := 0.0;      (* Robot 1 Tool Center Point actual trajectory path speed [mm/s] *)")
    lines.append("    rRobot1_TCP_TrackingError       : REAL := 0.0;      (* Robot 1 Tool Center Point dynamic contour tracking error [mm] *)")
    lines.append("    rRobot2_TCP_PosX                : REAL := 0.0;      (* Robot 2 Tool Center Point Cartesian X position [mm] *)")
    lines.append("    rRobot2_TCP_PosY                : REAL := 0.0;      (* Robot 2 Tool Center Point Cartesian Y position [mm] *)")
    lines.append("    rRobot2_TCP_PosZ                : REAL := 0.0;      (* Robot 2 Tool Center Point Cartesian Z position [mm] *)")
    lines.append("    rRobot2_TCP_PathVelocity        : REAL := 0.0;      (* Robot 2 Tool Center Point actual trajectory path speed [mm/s] *)")
    lines.append("    rRobot2_TCP_TrackingError       : REAL := 0.0;      (* Robot 2 Tool Center Point dynamic contour tracking error [mm] *)")
    lines.append("    bRobot1_MotionInSync            : BOOL := FALSE;    (* Robot 1 interpolation interpolator synchronized [-] *)")
    lines.append("    bRobot2_MotionInSync            : BOOL := FALSE;    (* Robot 2 interpolation interpolator synchronized [-] *)")
    lines.append("    bRobot1_AtHomePosition          : BOOL := TRUE;     (* Robot 1 park/home maintenance position confirmed [-] *)")
    lines.append("    bRobot2_AtHomePosition          : BOOL := TRUE;     (* Robot 2 park/home maintenance position confirmed [-] *)")
    lines.append("")
    lines.append("    (* ==================== TOOLING & AUXILIARY HYDRAULICS / PNEUMATICS FEEDBACK ==================== *)")
    lines.append("    bPartPresentInNest              : BOOL := FALSE;    (* Door assembly presence optical diffuse proximity switch confirmed [-] *)")
    lines.append("    bLocatorPinsExtended            : BOOL := FALSE;    (* Anvil nest 4x pneumatic precision location pins extended [-] *)")
    lines.append("    bHydraulicClampsEngaged         : BOOL := FALSE;    (* Bed 16-point hydraulic swing clamp proximity switches engaged [-] *)")
    lines.append("    rHydraulicOilTemperature        : REAL := 42.5;     (* Hydraulic power unit reservoir fluid temperature [deg C] *)")
    lines.append("    rPneumaticSupplyPressure        : REAL := 6.50;     (* Tool rapid-retract safety pneumatic circuit supply pressure [bar] *)")
    lines.append("    bMasticVisionPass               : BOOL := FALSE;    (* In-line machine vision adhesive bead continuity & volume PASS [-] *)")
    lines.append("    rMasticBeadWidthVision          : REAL := 3.50;     (* Machine vision inspected applied adhesive bead width [mm] *)")
    lines.append("    rMasticTemperature              : REAL := 38.0;     (* Dispensed structural adhesive bead core temperature [deg C] *)")
    lines.append("    rRollerBearingTemp_R1           : REAL := 45.0;     (* Robot 1 roller tool spindle bearing embedded PT100 temperature [deg C] *)")
    lines.append("    rRollerBearingTemp_R2           : REAL := 44.5;     (* Robot 2 roller tool spindle bearing embedded PT100 temperature [deg C] *)")
    lines.append("END_VAR")
    lines.append("")

    # VAR_OUTPUT
    lines.append("VAR_OUTPUT")
    lines.append("    (* ==================== SYSTEM GENERAL & STATE STATUS ==================== *)")
    lines.append("    bReady                          : BOOL := FALSE;    (* Hemming cell fully initialized and ready for automatic cycle [-] *)")
    lines.append("    bBusy                           : BOOL := FALSE;    (* Roller hemming cycle actively executing [-] *)")
    lines.append("    bDone                           : BOOL := FALSE;    (* Door closure hemming cycle complete and inspected [-] *)")
    lines.append("    bError                          : BOOL := FALSE;    (* Critical process, motion or safety fault active [-] *)")
    lines.append("    nErrorCode                      : UDINT := 0;       (* Encoded diagnostic fault identifier register [-] *)")
    lines.append("    nPackMLState                    : INT := 1;         (* Current PackML primary finite state machine enumeration [-] *)")
    lines.append("    nHemmingPhase                   : INT := 0;         (* Current unrolled execution hemming process phase (1..12) [-] *)")
    lines.append("    rCycleTimeCurrent               : REAL := 0.0;      (* Elapsed processing duration for current door assembly [s] *)")
    lines.append("    rCycleTimeLast                  : REAL := 0.0;      (* Final takt cycle duration of previous completed door [s] *)")
    lines.append("")
    lines.append("    (* ==================== ROBOT FORCE & SPEED ACTUATION COMMANDS ==================== *)")
    lines.append("    rForceCmd_Robot1                : REAL := 0.0;      (* Robot 1 servo roller dynamic normal force command [kN] *)")
    lines.append("    rForceCmd_Robot2                : REAL := 0.0;      (* Robot 2 servo roller dynamic normal force command [kN] *)")
    lines.append("    rFeedrateOverride_R1            : REAL := 100.0;    (* Robot 1 trajectory interpolator feedrate override scaling [%] *)")
    lines.append("    rFeedrateOverride_R2            : REAL := 100.0;    (* Robot 2 trajectory interpolator feedrate override scaling [%] *)")
    lines.append("    bRobot1_StartTrajectory         : BOOL := FALSE;    (* Robot 1 trajectory execution trigger strobe [-] *)")
    lines.append("    bRobot2_StartTrajectory         : BOOL := FALSE;    (* Robot 2 trajectory execution trigger strobe [-] *)")
    lines.append("    bRobot1_AbortTrajectory         : BOOL := FALSE;    (* Robot 1 trajectory rapid abort command [-] *)")
    lines.append("    bRobot2_AbortTrajectory         : BOOL := FALSE;    (* Robot 2 trajectory rapid abort command [-] *)")
    lines.append("")
    lines.append("    (* ==================== HYDRAULIC & PNEUMATIC TOOLING CONTROL COMMANDS ==================== *)")
    lines.append("    rHydraulicBedPressureCmd        : REAL := 0.0;      (* Tooling bed hydraulic proportional pressure control command [bar] *)")
    lines.append("    rBedDeflectionBalValve1_Cmd     : REAL := 0.0;      (* Hydraulic bed active deflection compensation balance valve 1 command [bar] *)")
    lines.append("    rBedDeflectionBalValve2_Cmd     : REAL := 0.0;      (* Hydraulic bed active deflection compensation balance valve 2 command [bar] *)")
    lines.append("    bExtendLocatorPinsCmd           : BOOL := FALSE;    (* Anvil nest 4x pneumatic location pins extend solenoid [-] *)")
    lines.append("    bRetractLocatorPinsCmd          : BOOL := FALSE;    (* Anvil nest 4x pneumatic location pins retract solenoid [-] *)")
    lines.append("    bEngageHydraulicClampsCmd       : BOOL := FALSE;    (* Tooling bed 16-point hydraulic swing clamp directional valve [-] *)")
    lines.append("    bReleaseHydraulicClampsCmd      : BOOL := FALSE;    (* Tooling bed 16-point hydraulic clamp decompression release valve [-] *)")
    lines.append("    bEmergencyToolRetractPneumatic  : BOOL := FALSE;    (* Fail-safe high-speed pneumatic cylinder roller retract command [-] *)")
    lines.append("")
    lines.append("    (* ==================== VOTED SENSOR PROCESS VALUES (2oo3 TMR) ==================== *)")
    lines.append("    rVotedForce_Robot1              : REAL := 0.0;      (* TMR voted active normal roller force for Robot 1 [kN] *)")
    lines.append("    rVotedForce_Robot2              : REAL := 0.0;      (* TMR voted active normal roller force for Robot 2 [kN] *)")
    lines.append("    rVotedSpeed_Robot1              : REAL := 0.0;      (* TMR voted roller wheel tangential velocity for Robot 1 [mm/s] *)")
    lines.append("    rVotedSpeed_Robot2              : REAL := 0.0;      (* TMR voted roller wheel tangential velocity for Robot 2 [mm/s] *)")
    lines.append("    rVotedHydraulicBedPressure      : REAL := 0.0;      (* TMR voted hemming tooling bed hydraulic clamping pressure [bar] *)")
    lines.append("    rVotedLaserFlush                : REAL := 0.0;      (* TMR voted coaxial optical triangulation crease flushness [mm] *)")
    lines.append("    rVotedLaserCreaseGap            : REAL := 0.0;      (* TMR voted coaxial optical triangulation crease edge gap [mm] *)")
    lines.append("    rVotedBedDeflection             : REAL := 0.0;      (* TMR voted hemming bed anvil structural deflection [um] *)")
    lines.append("")
    lines.append("    (* ==================== CYBER-PHYSICAL OBSERVER ESTIMATED STATES ==================== *)")
    lines.append("    rEstSheetBendingMoment          : REAL := 0.0;      (* Observer estimated dynamic sheet bending moment Mb [Nm] *)")
    lines.append("    rEstSpringbackAngularError      : REAL := 0.0;      (* Observer estimated outer panel residual springback angle [deg] *)")
    lines.append("    rEstRollerContactSlipVelocity   : REAL := 0.0;      (* Observer estimated contact patch micro-slip velocity [mm/s] *)")
    lines.append("    rEstMasticSqueezeThickness      : REAL := 0.200;    (* Observer estimated structural adhesive layer thickness [mm] *)")
    lines.append("    rEstAnvilBedDeflection          : REAL := 0.0;      (* Observer estimated dynamic bed structural compliance deflection [um] *)")
    lines.append("    rEstRobotTCPTrackingError       : REAL := 0.0;      (* Observer estimated robot mechanical compliance path error [mm] *)")
    lines.append("    rEstHemWavinessAmplitude        : REAL := 0.0;      (* Observer estimated outer crease orange-peel waviness Wa [um] *)")
    lines.append("    rSpringbackOverbendAngleCmd     : REAL := 0.0;      (* Calculated dynamic over-bending angle compensation [deg] *)")
    lines.append("")
    lines.append("    (* ==================== QUALITY & STATISTICAL PROCESS CONTROL (SPC) ==================== *)")
    lines.append("    bPartQualityPassed              : BOOL := FALSE;    (* 100% in-line dimensional & cosmetic inspection PASS flag [-] *)")
    lines.append("    rQualityFlushnessMean           : REAL := 0.0;      (* Rolling 50-door historical mean hem crease flushness [mm] *)")
    lines.append("    rQualityFlushnessStdDev         : REAL := 0.0;      (* Rolling 50-door historical standard deviation of flushness [mm] *)")
    lines.append("    rQualityFlushnessCp             : REAL := 0.0;      (* Process potential capability index Cp for crease flushness [-] *)")
    lines.append("    rQualityFlushnessCpk            : REAL := 0.0;      (* Process actual capability index Cpk for crease flushness [-] *)")
    lines.append("    rMaxObservedDeflectionCurrent   : REAL := 0.0;      (* Peak anvil tooling deflection observed during current cycle [um] *)")
    lines.append("    rMaxObservedForceCurrent        : REAL := 0.0;      (* Peak normal force observed during current cycle [kN] *)")
    lines.append("    nTotalPartsProduced             : UDINT := 0;       (* Lifetime total door closure panels processed totalizer [-] *)")
    lines.append("    nTotalPartsPassed               : UDINT := 0;       (* Lifetime conforming door closure panels passed totalizer [-] *)")
    lines.append("    nTotalPartsRejected             : UDINT := 0;       (* Lifetime rejected door closure panels totalizer [-] *)")
    lines.append("    rCellOEE_Availability           : REAL := 100.0;    (* Hemming cell rolling operational Availability percentage [%] *)")
    lines.append("    rCellOEE_Performance            : REAL := 100.0;    (* Hemming cell rolling operational Performance percentage [%] *)")
    lines.append("    rCellOEE_Quality                : REAL := 100.0;    (* Hemming cell rolling operational Quality rate percentage [%] *)")
    lines.append("    rCellOEE_Overall                : REAL := 100.0;    (* Hemming cell rolling Overall Equipment Effectiveness (OEE) [%] *)")
    lines.append("")
    lines.append("    (* ==================== SAFETY & INTERFERENCE ZONE STATUS ==================== *)")
    lines.append("    bDualRobotSafetyInterlockOk     : BOOL := FALSE;    (* ISO 13849-1 Cat 4 mutual exclusion hardware interference OK [-] *)")
    lines.append("    bRobot1_InInterferenceZone      : BOOL := FALSE;    (* Robot 1 Tool Center Point inside shared envelope zone [-] *)")
    lines.append("    bRobot2_InInterferenceZone      : BOOL := FALSE;    (* Robot 2 Tool Center Point inside shared envelope zone [-] *)")
    lines.append("    bSafetyPneumaticsHealthy        : BOOL := FALSE;    (* Anti-drop piloted check valves & retract pressure healthy [-] *)")
    lines.append("    bSafeTorqueOff_R1_Active        : BOOL := FALSE;    (* Robot 1 Safe Torque Off (STO) active status [-] *)")
    lines.append("    bSafeTorqueOff_R2_Active        : BOOL := FALSE;    (* Robot 2 Safe Torque Off (STO) active status [-] *)")
    lines.append("")
    lines.append("    (* ==================== 32-BIT BIT-PACKED STATUS & ALARM WORDS ==================== *)")
    lines.append("    dwStatusWord1                   : DWORD := 16#00000000; (* Machine primary operational & mode status word [-] *)")
    lines.append("    dwStatusWord2                   : DWORD := 16#00000000; (* Tooling, clamping & actuator engagement status word [-] *)")
    lines.append("    dwStatusWord3                   : DWORD := 16#00000000; (* Hemming process pass progress & inspection status word [-] *)")
    lines.append("    dwStatusWord4                   : DWORD := 16#00000000; (* Safety interlock, STO & subsystem health status word [-] *)")
    lines.append("    dwAlarmWord1                    : DWORD := 16#00000000; (* ISA-18.2 Critical High-High process trip alarm word [-] *)")
    lines.append("    dwAlarmWord2                    : DWORD := 16#00000000; (* ISA-18.2 Warning High process trip alarm word [-] *)")
    lines.append("    dwAlarmWord3                    : DWORD := 16#00000000; (* ISA-18.2 Warning Low process trip alarm word [-] *)")
    lines.append("    dwAlarmWord4                    : DWORD := 16#00000000; (* ISA-18.2 Critical Low-Low process trip alarm word [-] *)")
    lines.append("    dwAlarmWord5                    : DWORD := 16#00000000; (* 2oo3 TMR Sensor discrepancy & hardware fault word [-] *)")
    lines.append("    dwAlarmWord6                    : DWORD := 16#00000000; (* Tooling, hydraulics & pneumatic hardware fault word [-] *)")
    lines.append("    dwAlarmWord7                    : DWORD := 16#00000000; (* Robot motion trajectory tracking fault word [-] *)")
    lines.append("    dwAlarmWord8                    : DWORD := 16#00000000; (* Safety instrumented function SIF trip & interlock word [-] *)")
    lines.append("END_VAR")
    lines.append("")

    # VAR (Internal variables)
    lines.append("VAR")
    lines.append("    (* ==================== TIME & DETERMINISTIC LOOP MONITORING ==================== *)")
    lines.append("    tCycleTimer                     : TON;              (* Master door processing cycle stopwatch timer *)")
    lines.append("    tPhaseTimer                     : TON;              (* Individual hemming phase dwell stopwatch timer *)")
    lines.append("    tClampSettleTimer               : TON;              (* Hydraulic clamp pressure build and stabilization timer *)")
    lines.append("    tLaserScanTimer                 : TON;              (* 100% optical inspection profile scanning timer *)")
    lines.append("    tSoftDecompressTimer            : TON;              (* Hydraulic clamp smooth decompression ramp timer *)")
    lines.append("    tToolInspectionTimer            : TON;              (* Post-cycle roller surface runout inspection timer *)")
    lines.append("    tBlinkTimer                     : TON;              (* Alarm annunciator HMI 2 Hz flashing beacon timer *)")
    lines.append("    bBlinkPulse                     : BOOL := FALSE;    (* Alarm annunciator 2 Hz flashing pulse flag [-] *)")
    lines.append("    rDeltaTimeSec                   : REAL := 0.010;    (* Discretized scan period delta t [s] *)")
    lines.append("")

    # Triad Difference and Tolerance variables
    lines.append("    (* ==================== 2oo3 TMR SENSOR DISCREPANCY & INTERMEDIATE VARIABLES ==================== *)")
    triads = [
        ("Force_R1", "kN", "0.250"),
        ("Force_R2", "kN", "0.250"),
        ("Speed_R1", "mm/s", "15.0"),
        ("Speed_R2", "mm/s", "15.0"),
        ("HydBed", "bar", "4.0"),
        ("LaserFlush", "mm", "0.025"),
        ("LaserGap", "mm", "0.035"),
        ("Deflect", "um", "8.0"),
    ]
    for tr, unit, tol in triads:
        lines.append(f"    rTol_{tr}                 : REAL := {tol};     (* Discrepancy allowable tolerance band [{unit}] *)")
        lines.append(f"    rDiff_{tr}_AB             : REAL := 0.0;      (* Channel A vs Channel B deviation [{unit}] *)")
        lines.append(f"    rDiff_{tr}_BC             : REAL := 0.0;      (* Channel B vs Channel C deviation [{unit}] *)")
        lines.append(f"    rDiff_{tr}_CA             : REAL := 0.0;      (* Channel C vs Channel A deviation [{unit}] *)")
        lines.append(f"    tDiscTimer_{tr}_AB        : TON;              (* Discrepancy persistent timer between ChA and ChB *)")
        lines.append(f"    tDiscTimer_{tr}_BC        : TON;              (* Discrepancy persistent timer between ChB and ChC *)")
        lines.append(f"    tDiscTimer_{tr}_CA        : TON;              (* Discrepancy persistent timer between ChC and ChA *)")
        lines.append(f"    bFault_{tr}_ChA           : BOOL := FALSE;    (* Sensor ChA degraded or failed flag [-] *)")
        lines.append(f"    bFault_{tr}_ChB           : BOOL := FALSE;    (* Sensor ChB degraded or failed flag [-] *)")
        lines.append(f"    bFault_{tr}_ChC           : BOOL := FALSE;    (* Sensor ChC degraded or failed flag [-] *)")
        lines.append(f"    bTriadDegraded_{tr}       : BOOL := FALSE;    (* Triad degraded from Triplex (2oo3) to Duplex (1oo2) [-] *)")
        lines.append(f"    bTriadFaulted_{tr}        : BOOL := FALSE;    (* Triad critically failed - fail-safe trip required [-] *)")
        lines.append(f"    rVotedPrev_{tr}           : REAL := 0.0;      (* Previous scan voted value for slew rate check [{unit}] *)")
        lines.append(f"    rSlewRate_{tr}            : REAL := 0.0;      (* Instantaneous signal rate of change [{unit}/s] *)")
        lines.append("")

    # State Space Matrices & Vectors
    lines.append("    (* ==================== 8x8 DISCRETE STATE-SPACE OBSERVER MATRICES & VECTORS ==================== *)")
    lines.append("    (* State Vector x[1..8]: *)")
    lines.append("    (* x1 = Normal force Fn [kN], x2 = Bending moment Mb [Nm], x3 = Springback angle dTheta [deg], *)")
    lines.append("    (* x4 = Contact slip velocity v_slip [mm/s], x5 = Mastic glue thickness h_glue [mm], *)")
    lines.append("    (* x6 = Bed anvil deflection dz_bed [um], x7 = Robot TCP tracking error de_tcp [mm], *)")
    lines.append("    (* x8 = Crease waviness Wa [um] *)")
    for i in range(1, 9):
        lines.append(f"    rState_x{i}                     : REAL := 0.0;      (* State x{i} current active estimate *)")
        lines.append(f"    rStateNext_x{i}                 : REAL := 0.0;      (* State x{i} next time-step propagation *)")
        lines.append(f"    rResid_y{i}                     : REAL := 0.0;      (* Observer innovation residual y{i} *)")
        lines.append(f"    rMeas_y{i}                      : REAL := 0.0;      (* Sensor measurement y{i} for observer *)")
        lines.append(f"    rPred_y{i}                      : REAL := 0.0;      (* State observer predicted output y{i} *)")
    lines.append("")

    # Matrix A (8x8)
    lines.append("    (* Discrete State Transition Matrix A (8x8) *)")
    for r in range(1, 9):
        for c in range(1, 9):
            val = "0.9850" if r == c else "0.0050" if abs(r - c) == 1 else "0.0000"
            lines.append(f"    rMatA_{r}_{c}                   : REAL := {val};    (* Matrix A[{r},{c}] transition weight *)")
    lines.append("")

    # Matrix B (8x4)
    lines.append("    (* Discrete Input Coupling Matrix B (8x4) *)")
    for r in range(1, 9):
        for c in range(1, 5):
            val = "0.1500" if r == c else "0.0200" if (r <= 4 and c <= 2) else "0.0000"
            lines.append(f"    rMatB_{r}_{c}                   : REAL := {val};    (* Matrix B[{r},{c}] input gain *)")
    lines.append("")

    # Matrix C (8x8)
    lines.append("    (* Discrete Measurement Matrix C (8x8) *)")
    for r in range(1, 9):
        for c in range(1, 9):
            val = "1.0000" if r == c else "0.0000"
            lines.append(f"    rMatC_{r}_{c}                   : REAL := {val};    (* Matrix C[{r},{c}] output map *)")
    lines.append("")

    # Matrix L (8x8) Kalman Observer Gains
    lines.append("    (* Discrete Kalman Observer Gain Matrix L (8x8) *)")
    for r in range(1, 9):
        for c in range(1, 9):
            val = "0.2500" if r == c else "0.0150" if abs(r - c) == 1 else "0.0000"
            lines.append(f"    rMatL_{r}_{c}                   : REAL := {val};    (* Kalman Gain L[{r},{c}] *)")
    lines.append("")

    # Control Input Vectors
    lines.append("    (* Control Input Vector u[1..4] *)")
    lines.append("    rInput_u1                       : REAL := 0.0;      (* Input u1: Robot 1 servo force actuator [kN] *)")
    lines.append("    rInput_u2                       : REAL := 0.0;      (* Input u2: Robot 2 servo force actuator [kN] *)")
    lines.append("    rInput_u3                       : REAL := 100.0;    (* Input u3: Robot trajectory feedrate override [%] *)")
    lines.append("    rInput_u4                       : REAL := 80.0;     (* Input u4: Bed hydraulic balance proportional valve [bar] *)")
    lines.append("    rInput_u1_Prev                  : REAL := 0.0;      (* Previous scan u1 for slew limiting [kN] *)")
    lines.append("    rInput_u2_Prev                  : REAL := 0.0;      (* Previous scan u2 for slew limiting [kN] *)")
    lines.append("    rInput_u3_Prev                  : REAL := 100.0;    (* Previous scan u3 for slew limiting [%] *)")
    lines.append("    rInput_u4_Prev                  : REAL := 80.0;     (* Previous scan u4 for slew limiting [bar] *)")
    lines.append("")

    # MPC Horizon N=8 variables
    lines.append("    (* ==================== MODEL PREDICTIVE CONTROL (MPC) HORIZON N=8 STORAGE ==================== *)")
    lines.append("    N_HORIZON                       : INT := 10;        (* Model Predictive Control prediction horizon steps [-] *)")
    for k in range(9):
        for i in range(1, 9):
            lines.append(f"    rMpc_x_{k}_{i}                 : REAL := 0.0;      (* MPC predicted state x{i} at step k={k} *)")
    for k in range(8):
        for m in range(1, 5):
            lines.append(f"    rMpc_u_{k}_{m}                 : REAL := 0.0;      (* MPC control candidate u{m} at step k={k} *)")
    for k in range(9):
        for i in range(1, 9):
            lines.append(f"    rMpc_lambda_{k}_{i}            : REAL := 0.0;      (* MPC adjoint costate lambda_{i} at step k={k} *)")
    for k in range(8):
        for m in range(1, 5):
            lines.append(f"    rMpc_grad_{k}_{m}              : REAL := 0.0;      (* MPC cost gradient wrt u{m} at step k={k} *)")
    lines.append("    rMpcTotalCost                   : REAL := 0.0;      (* Accumulated quadratic performance cost over horizon N=8 *)")
    lines.append("    rMpcStepSize                    : REAL := 0.0035;   (* Projected gradient descent step size alpha *)")
    lines.append("")

    # MPC Weight Matrices & Reference Targets
    lines.append("    (* MPC Diagonal Cost Penalty Matrices Q, R, P, S *)")
    q_weights = ["15.0", "8.0", "25.0", "12.0", "30.0", "10.0", "20.0", "18.0"]
    p_weights = ["45.0", "25.0", "80.0", "35.0", "90.0", "30.0", "60.0", "50.0"]
    for i in range(1, 9):
        lines.append(f"    rMatQ_{i}                       : REAL := {q_weights[i-1]};    (* State penalty Q[{i},{i}] *)")
        lines.append(f"    rMatP_{i}                       : REAL := {p_weights[i-1]};    (* Terminal penalty P[{i},{i}] *)")
        lines.append(f"    rRef_x{i}                       : REAL := 0.0;      (* Target reference setpoint for state x{i} *)")
    r_weights = ["2.50", "2.50", "0.50", "1.20"]
    s_weights = ["5.00", "5.00", "1.50", "3.00"]
    for m in range(1, 5):
        lines.append(f"    rMatR_{m}                       : REAL := {r_weights[m-1]};    (* Control effort penalty R[{m},{m}] *)")
        lines.append(f"    rMatS_{m}                       : REAL := {s_weights[m-1]};    (* Slew rate variation penalty S[{m},{m}] *)")
        lines.append(f"    rRef_u{m}                       : REAL := 0.0;      (* Target reference setpoint for input u{m} *)")
        lines.append(f"    rBoxMin_u{m}                    : REAL := 0.0;      (* Actuator lower box constraint for u{m} *)")
        lines.append(f"    rBoxMax_u{m}                    : REAL := 0.0;      (* Actuator upper box constraint for u{m} *)")
        lines.append(f"    rSlewMax_u{m}                   : REAL := 0.0;      (* Maximum allowable rate of change for u{m} *)")
        lines.append(f"    rMpcCandidate_u{m}              : REAL := 0.0;      (* PGD iteration candidate value for u{m} *)")
    lines.append("")

    # First-Principles Metallurgical & Rheological Intermediate Variables
    lines.append("    (* ==================== FIRST-PRINCIPLES CYBER-PHYSICAL INTERMEDIATE VARIABLES ==================== *)")
    lines.append("    rTrueStrainOuter                : REAL := 0.0;      (* True plastic strain at outermost flange crease fiber [-] *)")
    lines.append("    rHillYieldFactor                : REAL := 1.0;      (* Hill\\'48 planar anisotropy equivalent yield stress factor [-] *)")
    lines.append("    rFlowStressLudwik               : REAL := 0.0;      (* Ludwik-Hollomon constitutive flow stress sigma_flow [N/mm2] *)")
    lines.append("    rEffectiveFlowStress            : REAL := 0.0;      (* Anisotropic effective flow stress sigma_eff [N/mm2] *)")
    lines.append("    rBendingMomentPlastic           : REAL := 0.0;      (* Plastic bending moment capacity per unit hem width [Nm] *)")
    lines.append("    rSpringbackRatioKs              : REAL := 1.0;      (* Elastic springback recovery ratio Ks [-] *)")
    lines.append("    rCalculatedSpringbackDeg        : REAL := 0.0;      (* Theoretical elastic angular recovery angle [deg] *)")
    lines.append("    rOverbendAngleCalculated        : REAL := 0.0;      (* Feedforward compensation overbend angle [deg] *)")
    lines.append("    rMasticViscosityDynamic         : REAL := 125.0;    (* Temperature-dependent structural mastic dynamic viscosity [Pa*s] *)")
    lines.append("    rViscousPressurePeak            : REAL := 0.0;      (* Hydrodynamic Reynolds squeeze pressure peak [bar] *)")
    lines.append("    rMasticSqueezeRate              : REAL := 0.0;      (* Instantaneous squeeze-out layer compression rate [mm/s] *)")
    lines.append("    rHertzContactWidth              : REAL := 0.0;      (* Elastic-plastic roller contact patch half-width a_H [mm] *)")
    lines.append("    rRollerTangentialSlip           : REAL := 0.0;      (* Roller contact patch micro-slip velocity [mm/s] *)")
    lines.append("    rShearForceRoller               : REAL := 0.0;      (* Coulomb friction contact patch tangential shear force [N] *)")
    lines.append("    rAnvilBedElasticCompliance      : REAL := 0.0;      (* Multi-point bed structural compliance deflection [um] *)")
    lines.append("    rRobotComplianceDeflection      : REAL := 0.0;      (* 6-axis robot mechanical arm joint compliance deflection [mm] *)")
    lines.append("")

    # PackML FSM variables
    lines.append("    (* ==================== DETERMINISTIC PackML FSM STATE MANAGEMENT ==================== *)")
    lines.append("    ePackMLState                    : INT := 1;         (* PackML primary machine state register *)")
    lines.append("    eHemmingSubPhase                : INT := 0;         (* Execute state sequential hemming process phase *)")
    lines.append("    bSubPhaseComplete               : BOOL := FALSE;    (* Active sub-phase step completion strobe *)")
    lines.append("    nPassIteration                  : INT := 1;         (* Hemming progressive pass counter (1=30, 2=60, 3=90) *)")
    lines.append("    rPathDistanceTraversed          : REAL := 0.0;      (* Hem line linear contour distance traversed [mm] *)")
    lines.append("    rTotalHemPerimeterLength        : REAL := 3850.0;   (* Total perimeter hem contour length of passenger door [mm] *)")
    lines.append("    bInCornerZone                   : BOOL := FALSE;    (* Tool center point traversing tight radius corner geometry *)")
    lines.append("    rCornerDecelFactor              : REAL := 1.0;      (* Dynamic corner feedrate deceleration ratio *)")
    for sp in range(1, 13):
        lines.append(f"    tSubPhaseDwell_{sp}             : TON;              (* Dwell and timeout monitor for Execution Sub-Phase {sp} *)")
    lines.append("")

    # ISA-18.2 Process Alarms
    lines.append("    (* ==================== ANSI/ISA-18.2 MULTI-TIER PROCESS ALARM INSTANCES ==================== *)")
    alarm_configs = [
        ("ForceOverload_HH", "11.5", "0.20", "kN"),
        ("ForceHigh_H", "10.5", "0.20", "kN"),
        ("ForceLow_L", "2.0", "0.15", "kN"),
        ("ForceUnderload_LL", "1.2", "0.15", "kN"),
        ("SheetFracture_HH", "480.0", "10.0", "N/mm2"),
        ("SheetWrinkle_H", "15.0", "1.0", "um"),
        ("AdhesiveThin_HH", "0.080", "0.010", "mm"),
        ("AdhesiveThick_H", "0.350", "0.020", "mm"),
        ("BedPressLoss_LL", "45.0", "2.0", "bar"),
        ("BedPressLow_L", "65.0", "2.0", "bar"),
        ("BedDeflect_HH", "150.0", "5.0", "um"),
        ("BedDeflect_H", "95.0", "5.0", "um"),
        ("TrackingError_HH", "1.20", "0.05", "mm"),
        ("TrackingError_H", "0.60", "0.05", "mm"),
        ("FlushTol_HH", "0.080", "0.005", "mm"),
        ("FlushTol_H", "0.050", "0.005", "mm"),
        ("RollerSlip_HH", "45.0", "2.0", "mm/s"),
        ("RollerSlip_H", "20.0", "2.0", "mm/s"),
        ("BearingTemp_HH", "75.0", "2.0", "deg C"),
        ("BearingTemp_H", "60.0", "2.0", "deg C"),
    ]
    for alm, lim, db, unit in alarm_configs:
        lines.append(f"    bAlm_{alm}             : BOOL := FALSE;    (* Alarm active latched status: {alm} *)")
        lines.append(f"    bUnack_{alm}           : BOOL := FALSE;    (* Alarm unacknowledged state: {alm} *)")
        lines.append(f"    tDebounce_{alm}        : TON;              (* Debounce delay timer for {alm} *)")
        lines.append(f"    rLimit_{alm}           : REAL := {lim};    (* Alarm trip limit setpoint [{unit}] *)")
        lines.append(f"    rDeadband_{alm}        : REAL := {db};     (* Alarm trip recovery deadband [{unit}] *)")
    lines.append("")

    # ISO 13849-1 Cat 4 PL e Safety
    lines.append("    (* ==================== ISO 13849-1 CAT 4 PL e SAFETY INTERLOCK VARIABLES ==================== *)")
    lines.append("    bSafetyGateChA                  : BOOL := FALSE;    (* Safety gate dual-channel contact Channel A *)")
    lines.append("    bSafetyGateChB                  : BOOL := FALSE;    (* Safety gate dual-channel contact Channel B *)")
    lines.append("    tGateDiscrepancyTimer           : TON;              (* Safety gate contact discrepancy monitoring timer *)")
    lines.append("    bGateDiscrepancyFault           : BOOL := FALSE;    (* Safety gate cross-channel discrepancy error *)")
    lines.append("    rDistX                          : REAL := 0.0;      (* Relative X distance between robot tool centers [mm] *)")
    lines.append("    rDistY                          : REAL := 0.0;      (* Relative Y distance between robot tool centers [mm] *)")
    lines.append("    rDistZ                          : REAL := 0.0;      (* Relative Z distance between robot tool centers [mm] *)")
    lines.append("    rDistSq                         : REAL := 0.0;      (* Squared Euclidean distance between robot tool centers [mm2] *)")
    lines.append("    rRobotInterSeparationDistance   : REAL := 1500.0;   (* Calculated 3D Euclidean distance between TCPs [mm] *)")
    lines.append("    rSafetyMinSeparationThreshold   : REAL := 450.0;    (* Minimum allowable dynamic robot separation envelope [mm] *)")
    lines.append("    bInterferenceEnvelopeViolation  : BOOL := FALSE;    (* Hardware collision envelope breach detection *)")
    lines.append("    bSafeStop1_Triggered            : BOOL := FALSE;    (* Safe Stop 1 (SS1) category 4 active *)")
    lines.append("    bSafeTorqueOff_Triggered        : BOOL := FALSE;    (* Safe Torque Off (STO) drive isolate active *)")
    lines.append("    bPilotedAntiDropCheckValveOk    : BOOL := TRUE;     (* Hydraulic clamp rod lock anti-drop valve healthy *)")
    lines.append("    tStoDebounceTimer               : TON;              (* STO drive response debounce timer *)")
    lines.append("    bFastToolRetractActive          : BOOL := FALSE;    (* Pneumatic fast retract solenoid active *)")
    lines.append("    tFastRetractTimer               : TON;              (* Pneumatic retract feedback verification timer *)")
    lines.append("")

    # SPC Rolling Buffer
    lines.append("    (* ==================== STATISTICAL PROCESS CONTROL (SPC) ROLLING BUFFER ==================== *)")
    lines.append("    aFlushnessHistory               : ARRAY[0..49] OF REAL; (* Rolling 50-door crease flushness buffer [mm] *)")
    lines.append("    aCreaseGapHistory               : ARRAY[0..49] OF REAL; (* Rolling 50-door crease gap buffer [mm] *)")
    lines.append("    nSpcRingIndex                   : INT := 0;         (* Circular buffer ring pointer (0..49) *)")
    lines.append("    nSpcSampleCount                 : INT := 0;         (* Total accumulated valid inspection samples (up to 50) *)")
    lines.append("    rSpcSumFlush                    : REAL := 0.0;      (* Sum of flushness samples for mean calculation *)")
    lines.append("    rSpcSumSqDiffFlush              : REAL := 0.0;      (* Sum of squared deviations for standard deviation *)")
    lines.append("    rSpcVarianceFlush               : REAL := 0.0;      (* Variance of flushness deviations [mm2] *)")
    lines.append("    rSpcUpperSpecLimit              : REAL := 0.050;    (* Upper Specification Limit (USL) [mm] *)")
    lines.append("    rSpcLowerSpecLimit              : REAL := -0.050;   (* Lower Specification Limit (LSL) [mm] *)")
    lines.append("    iSpcLoopIdx                     : INT := 0;         (* Index variable for SPC statistical calculation loop *)")
    lines.append("    rNewtonSqrtVal                  : REAL := 0.0;      (* Input value for Newton-Raphson square root algorithm *)")
    lines.append("    rNewtonSqrtEst                  : REAL := 0.0;      (* Current estimate for Newton-Raphson square root *)")
    lines.append("    rNewtonSqrtPrev                 : REAL := 0.0;      (* Previous estimate for Newton-Raphson convergence *)")
    lines.append("    rRollerDistanceKm_R1            : REAL := 0.0;      (* Total cumulative roller contact distance Robot 1 [km] *)")
    lines.append("    rRollerDistanceKm_R2            : REAL := 0.0;      (* Total cumulative roller contact distance Robot 2 [km] *)")
    lines.append("    rOperatingSecTotal              : REAL := 0.0;      (* Total lifetime cell power-on operating duration [s] *)")
    lines.append("    rProducingSecTotal              : REAL := 0.0;      (* Total lifetime cell active producing execution duration [s] *)")
    lines.append("    rPlannedProductionSec           : REAL := 28800.0;  (* Shift planned gross production duration (8 hr) [s] *)")
    lines.append("END_VAR")
    lines.append("")

    return "\\n".join(lines)

if __name__ == "__main__":
    content = generate_p1()
    print(f"Generated Phase 1 length: {len(content)} characters")
'''
    with open("scratch/hemming/hemming_p1_vars.py", "w", encoding="utf-8") as f:
        f.write(code)
    print("Updated scratch/hemming/hemming_p1_vars.py successfully.")

if __name__ == "__main__":
    build_p1_generator()
